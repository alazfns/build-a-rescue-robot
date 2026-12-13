-- RetentionService: oyuncuyu ilk oturumda (en az ~10 dk) döngüde tutan sistemler.
--  1) Çaylak görev zinciri: her an görünür tek bir "sıradaki hedef", küçük ödüller, sonda Keşif Dronu.
--  2) Isınma: oyunda kaldıkça eğitim XP'si ve görev parası artar (çıkınca sıfırlanır).
--  3) Seri: görev bitince kısa sürede yenisini başlatana ek para.
--  4) Acil çağrı: belirli aralıklarla 90 sn'lik 2x para penceresi.
-- Bütün kararlar sunucuda; oturum verileri bellekte, zincir ilerlemesi kayıtta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)

local RetentionService = {}
RetentionService.OnChanged = function() end
RetentionService.OnNotify = function() end
RetentionService.OnReward = function() end -- (player, gained) kutlama kartı
RetentionService.GivePet = function() end -- (player, petId)
RetentionService.GetTotalStars = function()
	return 0
end
RetentionService.GetRobotLevel = function()
	return 1
end
RetentionService.GetGiftMinutes = function()
	return 0
end -- alınmış en büyük oyun-süresi hediyesinin dakikası

local session = {}
local analytics = game:GetService("AnalyticsService")
local live = not game:GetService("RunService"):IsStudio() and game.PlaceId ~= 0
local function metric(method, ...)
	if live then task.spawn(pcall, method, analytics, ...) end
end

function RetentionService.FirstPurchase(player, data)
	if data.FirstPurchaseLogged then return end
	data.FirstPurchaseLogged = true
	metric(analytics.LogCustomEvent, player, "FirstPartPurchase", 1)
end

local function now()
	return os.clock()
end

function RetentionService.PlayerAdded(player)
	local record = { active = 0, combo = 0, lastEnd = -1e9, lastEndComplete = false, nextEvent = now() + Config.EventFirst, eventUntil = 0 }
	session[player] = record
	local data = DataService.Get(player)
	if not data.FirstVisitLogged then
		data.FirstVisitLogged = true
		metric(analytics.LogOnboardingFunnelStepEvent, player, 1, "Joined")
		for _, minutes in ipairs({ 2, 5, 10 }) do
			task.delay(minutes * 60, function()
				if session[player] == record then
					metric(analytics.LogCustomEvent, player, "FirstSessionMinute" .. minutes, 1)
				end
			end)
		end
	end
end

-- Yalnız Studio testi: oturumu saniye kadar ileri sarar
function RetentionService.DebugAge(player, seconds)
	local s = session[player]
	if s then
		s.active = s.active + seconds
		s.nextEvent = s.nextEvent - seconds
	end
end

function RetentionService.PlayerRemoving(player)
	session[player] = nil
end

---------------------------------------------------------------- ısınma + seri + acil çağrı
function RetentionService.ActiveSecond(player)
	local s = session[player]
	if s then s.active = s.active + 1 end
end

function RetentionService.Warmup(player)
	local s = session[player]
	if not s then
		return 0
	end
	local minutes = s.active / 60
	return math.min(Config.WarmupMax, math.floor(minutes / Config.WarmupStepMinutes) * Config.WarmupPerStep)
end

function RetentionService.EventActive(player)
	local s = session[player]
	return s ~= nil and now() < s.eventUntil
end

-- Görev başlarken çağrılır: seriyi günceller, çarpanı hesaplar
function RetentionService.CashMult(player)
	local s = session[player]
	if not s then
		return 1, {}
	end
	if s.lastEndComplete and now() - s.lastEnd <= Config.ComboWindow then
		s.combo = math.min(Config.ComboMax, s.combo + 1)
	else
		s.combo = 0
	end
	s.lastEndComplete = false
	local warm = RetentionService.Warmup(player)
	local combo = s.combo * Config.ComboPer
	local event = RetentionService.EventActive(player)
	if event then
		s.eventUntil = 0 -- pencere bu görevde kullanıldı
	end
	local mult = (1 + warm + combo) * (event and Config.EventMult or 1)
	return mult, { warm = warm, combo = s.combo, event = event }
end

function RetentionService.MissionEnded(player, reason)
	local s = session[player]
	if s then
		s.lastEnd = now()
		s.lastEndComplete = (reason == "complete")
		if not s.lastEndComplete then
			s.combo = 0
		end
	end
end

-- Eğitim XP çarpanına eklenir
function RetentionService.TrainMult(player)
	return 1 + RetentionService.Warmup(player)
end

---------------------------------------------------------------- çaylak görev zinciri
local function starterStep(data)
	return Config.Starter[data.Starter.Step]
end

local function advance(player, data)
	local step = starterStep(data)
	if not step then
		return
	end
	local gained = {}
	data.Cash = data.Cash + step.Cash
	table.insert(gained, { kind = "cash", amount = step.Cash })
	if step.Pet then
		RetentionService.GivePet(player, step.Pet)
		table.insert(gained, { kind = "pet", id = step.Pet })
	end
	metric(analytics.LogOnboardingFunnelStepEvent, player, data.Starter.Step + 1, step.Id)
	data.Starter.Step = data.Starter.Step + 1
	data.Starter.Progress = 0
	if data.Starter.Step > #Config.Starter then
		RetentionService.OnReward(player, { starterDone = true, gained = gained })
	else
		RetentionService.OnNotify(player, "starter_step", { step.Cash })
	end
	RetentionService.Check(player) -- sıradaki adım zaten tamamsa (ör. yıldız) hemen geç
	RetentionService.OnChanged(player)
end

-- Sayaçlı olaylar: start, rescue, complete, train, buy, level2, debris, gift10
function RetentionService.Event(player, id, amount)
	local data = DataService.Get(player)
	if not data then
		return
	end
	local step = starterStep(data)
	if not step or step.Id ~= id then
		return
	end
	data.Starter.Progress = data.Starter.Progress + (amount or 1)
	if data.Starter.Progress >= step.Goal then
		advance(player, data)
	else
		RetentionService.OnChanged(player)
	end
end

-- Duruma bağlı adımlar (yıldız sayısı, robot seviyesi)
function RetentionService.Check(player)
	local data = DataService.Get(player)
	local step = data and starterStep(data)
	if not step then
		return
	end
	local value = nil
	if step.Id == "stars" then
		value = RetentionService.GetTotalStars(player)
	elseif step.Id == "robot3" then
		value = RetentionService.GetRobotLevel(player)
	elseif step.Id == "gift10" then
		value = (RetentionService.GetGiftMinutes(player) >= 10) and 1 or 0
	end
	if value then
		data.Starter.Progress = math.min(value, step.Goal)
		if value >= step.Goal then
			advance(player, data)
		end
	end
end

---------------------------------------------------------------- durum + saat
function RetentionService.State(player)
	local data = DataService.Get(player)
	local s = session[player]
	if not data or not s then
		return nil
	end
	local step = starterStep(data)
	return {
		starter = step and { index = data.Starter.Step, total = #Config.Starter, id = step.Id, progress = math.min(data.Starter.Progress, step.Goal), goal = step.Goal, cash = step.Cash, pet = step.Pet } or nil,
		warmup = RetentionService.Warmup(player),
		active = s.active,
		nextWarmup = (RetentionService.Warmup(player) < Config.WarmupMax) and (Config.WarmupStepMinutes * 60 - (s.active % (Config.WarmupStepMinutes * 60))) or nil,
		combo = s.combo,
		comboLeft = s.lastEndComplete and math.max(0, Config.ComboWindow - (now() - s.lastEnd)) or 0,
		eventLeft = math.max(0, s.eventUntil - now()),
		nextEvent = math.max(0, s.nextEvent - now()),
	}
end

function RetentionService.Start(getPlayers)
	task.spawn(function()
		local lastWarm = {}
		while true do
			task.wait(1)
			for _, player in ipairs(getPlayers()) do
				local s = session[player]
				if s then
					if now() >= s.nextEvent then
						s.nextEvent = now() + Config.EventEvery
						s.eventUntil = now() + Config.EventWindow
						RetentionService.OnNotify(player, "event_start", { Config.EventWindow })
						RetentionService.OnChanged(player)
					end
					local w = RetentionService.Warmup(player)
					if lastWarm[player] and w > lastWarm[player] then
						RetentionService.OnNotify(player, "warmup_up", { math.floor(w * 100 + 0.5) })
						RetentionService.OnChanged(player)
					end
					lastWarm[player] = w
					RetentionService.Check(player)
				end
			end
		end
	end)
end

return RetentionService
