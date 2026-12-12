-- TrainingService: oyuncuyu oyunda tutan AFK sistemleri.
--  * Eğitim istasyonları: robot istasyonun üstünde durdukça o özellik XP toplar, seviye atlar.
--  * İşçi robotlar: kurtarılan her robot oyundayken dakikada para getirir (üst sınırlı).
--  * Oyunda kalma hediyeleri: oturumun 5/10/20/30/45/60. dakikasında.
--  * Günlük giriş serisi: 7 günlük döngü, gün kaçarsa seri baştan.
-- Pasif gelir aktif görev kazancının belirgin altında tutulur.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local WorldService = require(script.Parent.WorldService)
local MissionService = require(script.Parent.MissionService)

local TrainingService = {}
TrainingService.OnChanged = function() end
TrainingService.OnNotify = function() end
TrainingService.OnTraining = function() end
TrainingService.OnLevelUp = function() end
TrainingService.GetMult = function()
	return 1
end
TrainingService.OnTrainTick = function() end -- (player) günlük görev sayacı
TrainingService.HasAutoGift = function()
	return false
end
TrainingService.DailyMult = function()
	return 1
end

local sessionStart = {}
local giftsClaimed = {}
local lastWorkerPay = {}
local training = {}

local function today()
	return math.floor(os.time() / 86400)
end

function TrainingService.PlayerAdded(player)
	sessionStart[player] = os.clock()
	giftsClaimed[player] = 0
	lastWorkerPay[player] = os.clock()
end

function TrainingService.PlayerRemoving(player)
	sessionStart[player] = nil
	giftsClaimed[player] = nil
	lastWorkerPay[player] = nil
	training[player] = nil
end

function TrainingService.GiftInfo(player)
	local start = sessionStart[player]
	if not start then
		return nil
	end
	local idx = (giftsClaimed[player] or 0) + 1
	local g = Config.Gifts[idx]
	if not g then
		return nil
	end
	return { index = idx, cash = g.Cash, remaining = math.max(0, g.Minutes * 60 - (os.clock() - start)) }
end

function TrainingService.GiftMinutes(player)
	local idx = giftsClaimed[player] or 0
	local g = Config.Gifts[idx]
	return g and g.Minutes or 0
end

function TrainingService.ClaimGift(player)
	local info = TrainingService.GiftInfo(player)
	local data = DataService.Get(player)
	if not info or not data then
		return { ok = false, msg = "no_gift" }
	end
	if info.remaining > 0.5 then
		return { ok = false, msg = "gift_not_ready" }
	end
	giftsClaimed[player] = info.index
	data.Cash = data.Cash + info.cash
	TrainingService.OnChanged(player)
	return { ok = true, msg = "gift_claimed", args = { info.cash } }
end

local function nextStreak(data)
	local t = today()
	if data.Daily.Day == t then
		return nil
	end
	if data.Daily.Day == t - 1 then
		return (data.Daily.Streak % #Config.DailyRewards) + 1
	end
	return 1
end

function TrainingService.DailyInfo(player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	local streak = nextStreak(data)
	return {
		available = streak ~= nil,
		day = streak or data.Daily.Streak,
		cash = streak and Config.DailyRewards[streak] * TrainingService.DailyMult(player) or 0,
	}
end

function TrainingService.ClaimDaily(player)
	local data = DataService.Get(player)
	if not data then
		return { ok = false }
	end
	local streak = nextStreak(data)
	if not streak then
		return { ok = false, msg = "daily_claimed" }
	end
	local cash = Config.DailyRewards[streak] * TrainingService.DailyMult(player)
	data.Daily.Day = today()
	data.Daily.Streak = streak
	if streak == #Config.DailyRewards then
		data.Cosmetics.Owned.petskin_dawn = true
	end
	data.Cash = data.Cash + cash
	TrainingService.OnChanged(player)
	task.spawn(DataService.Save, player, false)
	return { ok = true, msg = "daily_got", args = { streak, cash } }
end

local function tickPlayer(player)
	local data = DataService.Get(player)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not data or not hrp or not hum or hum.Health <= 0 then
		return
	end

	-- İşçi robotlar
	if os.clock() - (lastWorkerPay[player] or os.clock()) >= 60 then
		lastWorkerPay[player] = os.clock()
		local pay = math.min(data.TotalRescued, Config.WorkerCap) * Config.WorkerCashPerRobot
		if pay > 0 then
			data.Cash = data.Cash + pay
			TrainingService.OnNotify(player, "worker_pay", { pay })
			TrainingService.OnChanged(player)
		end
	end

	-- Otomatik hediye (gamepass)
	if TrainingService.HasAutoGift(player) then
		local g = TrainingService.GiftInfo(player)
		if g and g.remaining <= 0 then
			local res = TrainingService.ClaimGift(player)
			if res.ok then
				TrainingService.OnNotify(player, res.msg, res.args)
			end
		end
	end

	-- Eğitim istasyonu
	local stat = (not MissionService.GetRun(player)) and WorldService.StationAt(hrp.Position) or nil
	if not stat then
		if training[player] then
			training[player] = nil
			TrainingService.OnTraining(player, nil)
		end
		return
	end
	training[player] = stat
	local st = data.Stats[stat]
	local def = Config.Stats[stat]
	local rate = Config.TrainRate(stat, data.Equipped, data.TotalRescued, TrainingService.GetMult(player))
	TrainingService.OnTrainTick(player)
	local leveled = false
	if st.Level < def.Max then
		st.Xp = st.Xp + rate
		local need = Config.XpToNext(st.Level)
		if st.Xp >= need then
			st.Xp = st.Xp - need
			st.Level = st.Level + 1
			leveled = true
			if st.Level >= def.Max then
				st.Xp = 0
			end
		end
	end
	TrainingService.OnTraining(player, {
		stat = stat,
		level = st.Level,
		max = def.Max,
		xp = st.Xp,
		need = Config.XpToNext(st.Level),
		rate = rate,
	})
	if leveled then
		TrainingService.OnNotify(player, "level_up", { stat, st.Level })
		MissionService.ApplyHubStats(player)
		TrainingService.OnLevelUp(player, stat)
		TrainingService.OnChanged(player)
	end
end

function TrainingService.Start()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(tickPlayer, player)
				if not ok then
					warn("[Training] " .. tostring(err))
				end
			end
		end
	end)
end

return TrainingService
