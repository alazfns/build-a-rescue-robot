-- RewardService: robot seviyesi ödülleri, görev yıldızları, günlük görevler, kozmetik ve pet'ler.
-- Bütün kararlar sunucuda. İstemci yalnız istek gönderir.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)

local RewardService = {}
RewardService.OnChanged = function() end
RewardService.OnNotify = function() end
RewardService.OnMilestone = function() end -- (player, list) kutlama penceresi
RewardService.OnLook = function() end -- (player) görünüş değişti, robotu yeniden kur
RewardService.HasPass = function()
	return false
end

local function questHour()
	return math.floor(os.time() / 3600)
end

---------------------------------------------------------------- ortak ödül verme
local function giveCosmetic(data, id, gained)
	if id and Config.Cosmetics[id] and not data.Cosmetics.Owned[id] then
		data.Cosmetics.Owned[id] = true
		table.insert(gained, { kind = "cosmetic", id = id })
	end
end

local function givePet(data, id, gained)
	if id and Config.Pets[id] and not data.Pets.Owned[id] then
		data.Pets.Owned[id] = true
		if #data.Pets.Equipped < RewardService.PetSlots(data) then
			table.insert(data.Pets.Equipped, id)
		end
		table.insert(gained, { kind = "pet", id = id })
	end
end

local function grant(data, reward, gained)
	if reward.Cash then
		data.Cash = data.Cash + reward.Cash
		table.insert(gained, { kind = "cash", amount = reward.Cash })
	end
	giveCosmetic(data, reward.Cosmetic, gained)
	giveCosmetic(data, reward.Cosmetic2, gained)
	givePet(data, reward.Pet, gained)
	if reward.Title and not data.Titles[reward.Title] then
		data.Titles[reward.Title] = true
		table.insert(gained, { kind = "title", id = reward.Title })
	end
	if reward.PetSlot and data.Pets.Slots < 2 then
		data.Pets.Slots = 2
		table.insert(gained, { kind = "petslot" })
	end
end

function RewardService.GrantPet(player, id)
	local data = DataService.Get(player)
	if data then
		givePet(data, id, {})
	end
end

function RewardService.PetSlots(data)
	return data.Pets.Slots
end

-- Robot seviyesi her yükseldiğinde çağrılır; atlanan her seviyenin ödülü ayrı verilir
function RewardService.CheckMilestones(player)
	local data = DataService.Get(player)
	if not data then
		return
	end
	local robotLevel = Config.RobotLevel(data.Stats)
	local list = {}
	while data.MilestoneLevel < robotLevel do
		data.MilestoneLevel = data.MilestoneLevel + 1
		local gained = {}
		grant(data, Config.MilestoneReward(data.MilestoneLevel), gained)
		table.insert(list, { level = data.MilestoneLevel, gained = gained })
	end
	if #list > 0 then
		RewardService.OnMilestone(player, list)
		RewardService.OnLook(player)
		RewardService.OnChanged(player)
		task.spawn(DataService.Save, player, false)
	end
end

---------------------------------------------------------------- günlük görevler
local goals = {day=8, week=40}
local bonuses = {day=800, week=4500}
local function ensureQuests(data)
	local day = math.floor(os.time()/86400)
	for key,period in pairs({day=day,week=math.floor((day+3)/7)}) do
		local row = data.Challenges[key]
		if not row or row.period ~= period then data.Challenges[key] = {period=period,count=0} end
	end
	local t = questHour()
	if data.Quests.Day == t and #data.Quests.List == 3 then
		return
	end
	local rng = Random.new(t * 7919 + 13)
	local pool = table.clone(Config.QuestOrder)
	local list = {}
	for _ = 1, 3 do
		local i = rng:NextInteger(1, #pool)
		table.insert(list, { Id = pool[i], Progress = 0 })
		table.remove(pool, i)
	end
	data.Quests = { Day = t, List = list, Chest = false }
end

function RewardService.Quests(player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	ensureQuests(data)
	local out = { list = {}, chest = data.Quests.Chest, done = 0, resetAt = (data.Quests.Day + 1) * 3600 }
	for _,key in ipairs({"day","week"}) do
		local row = data.Challenges[key]
		out[key] = {count=row.count, goal=goals[key], reward=bonuses[key]}
	end
	for _, q in ipairs(data.Quests.List) do
		local def = Config.Quests[q.Id]
		local p = math.min(q.Progress, def.Goal)
		if p >= def.Goal then
			out.done = out.done + 1
		end
		table.insert(out.list, { id = q.Id, progress = p, goal = def.Goal, reward = def.Reward })
	end
	return out
end

function RewardService.Progress(player, questId, amount)
	local data = DataService.Get(player)
	if not data then
		return
	end
	ensureQuests(data)
	if questId == "rescue" then
		for key,goal in pairs(goals) do
			local row = data.Challenges[key]
			if row.count < goal then
				row.count = math.min(goal,row.count+(amount or 1))
				if row.count == goal then
					data.Cash = data.Cash + bonuses[key]
					RewardService.OnNotify(player,"quest_done",{bonuses[key]})
				end
			end
		end
	end
	for _, q in ipairs(data.Quests.List) do
		if q.Id == questId then
			local def = Config.Quests[questId]
			if q.Progress < def.Goal then
				q.Progress = math.min(def.Goal, q.Progress + (amount or 1))
				if q.Progress >= def.Goal then
					data.Cash = data.Cash + def.Reward
					RewardService.OnNotify(player, "quest_done", { def.Reward })
					RewardService.OnChanged(player)
				end
			end
		end
	end
end

function RewardService.ClaimChest(player)
	local data = DataService.Get(player)
	local q = RewardService.Quests(player)
	if not data or not q then
		return { ok = false }
	end
	if data.Quests.Chest then
		return { ok = false, msg = "chest_already" }
	end
	if q.done < 3 then
		return { ok = false, msg = "chest_locked" }
	end
	data.Quests.Chest = true
	local rng = Random.new()
	local gained = {}
	-- bedava sandık: rastgele para, küçük şansla kozmetik (Robux ile satılmaz)
	grant(data, { Cash = rng:NextInteger(Config.ChestCash[1], Config.ChestCash[2]) }, gained)
	if rng:NextNumber() < Config.ChestCosmeticChance then
		giveCosmetic(data, Config.ChestCosmetics[rng:NextInteger(1, #Config.ChestCosmetics)], gained)
	end
	RewardService.OnMilestone(player, { { level = 0, gained = gained, chest = true } })
	RewardService.OnChanged(player)
	task.spawn(DataService.Save, player, false)
	return { ok = true }
end

---------------------------------------------------------------- yıldızlar
function RewardService.TotalStars(data)
	local n = 0
	for _, levels in pairs(data.Stars) do
		for _, mask in pairs(levels) do
			for b = 0, 2 do
				if bit32.band(mask, bit32.lshift(1, b)) ~= 0 then
					n = n + 1
				end
			end
		end
	end
	return n
end

-- run: MissionService koşu tablosu. Dönüş: { earned = {true,false,true}, new = 1, cash = 300 }
function RewardService.AwardStars(player, run, elapsed)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	local spec = run.spec
	local ss = Config.StarSpec(spec)
	local batteryLeft = math.max(0, run.endTime - workspace:GetServerTimeNow()) / run.stats.Duration
	local special = false
	if ss.special == "battery40" then
		special = batteryLeft >= 0.4
	elseif ss.special == "battery30" then
		special = batteryLeft >= 0.3
	elseif ss.special == "carry2" then
		special = (run.maxBatch or 0) >= 2
	elseif ss.special == "carry3" then
		special = (run.maxBatch or 0) >= 3
	end
	local earned = { true, elapsed <= ss.par, special }
	data.Stars[spec.missionId] = data.Stars[spec.missionId] or {}
	local key = "L" .. spec.level
	local mask = data.Stars[spec.missionId][key] or 0
	local before = RewardService.TotalStars(data)
	local newCount = 0
	for i, got in ipairs(earned) do
		local bit = bit32.lshift(1, i - 1)
		if got and bit32.band(mask, bit) == 0 then
			mask = bit32.bor(mask, bit)
			newCount = newCount + 1
		end
	end
	data.Stars[spec.missionId][key] = mask
	local cash = newCount * ss.cash
	data.Cash = data.Cash + cash
	local after = RewardService.TotalStars(data)
	local gained = {}
	for _, u in ipairs(Config.StarUnlocks) do
		if before < u.Stars and after >= u.Stars then
			giveCosmetic(data, u.Cosmetic, gained)
		end
	end
	if #gained > 0 then
		task.delay(Config.EndDelayAfterComplete + 1, function()
			RewardService.OnMilestone(player, { { level = 0, gained = gained, stars = after } })
		end)
	end
	local count = 0
	for _, g in ipairs(earned) do
		if g then
			count = count + 1
		end
	end
	RewardService.Progress(player, "stars", count)
	return { earned = earned, new = newCount, cash = cash, special = ss.special, par = ss.par }
end

---------------------------------------------------------------- kozmetik ve pet
function RewardService.EquipCosmetic(player, id)
	local data = DataService.Get(player)
	local c = Config.Cosmetics[id]
	if not data or not c then
		return { ok = false }
	end
	if not data.Cosmetics.Owned[id] then
		return { ok = false, msg = "not_owned" }
	end
	data.Cosmetics[c.Kind] = id
	RewardService.OnLook(player)
	RewardService.OnChanged(player)
	return { ok = true }
end

function RewardService.BuyPet(player, id)
	local data = DataService.Get(player)
	local pet = Config.Pets[id]
	if not data or not pet then
		return { ok = false }
	end
	if data.Pets.Owned[id] then
		return { ok = false, msg = "already_owned" }
	end
	if pet.Price <= 0 then
		return { ok = false, msg = "pet_milestone" }
	end
	if data.Cash < pet.Price then
		return { ok = false, msg = "not_enough_cash" }
	end
	data.Cash = data.Cash - pet.Price
	givePet(data, id, {})
	RewardService.OnLook(player)
	RewardService.OnChanged(player)
	return { ok = true, msg = "bought", args = { pet.Name.en } }
end

function RewardService.TogglePet(player, id)
	local data = DataService.Get(player)
	if not data or not Config.Pets[id] then
		return { ok = false }
	end
	if not data.Pets.Owned[id] then
		return { ok = false, msg = "not_owned" }
	end
	local idx = table.find(data.Pets.Equipped, id)
	if idx then
		table.remove(data.Pets.Equipped, idx)
	else
		if #data.Pets.Equipped >= RewardService.EffectivePetSlots(player) then
			return { ok = false, msg = "pet_slots_full" }
		end
		table.insert(data.Pets.Equipped, id)
	end
	RewardService.OnLook(player)
	RewardService.OnChanged(player)
	return { ok = true }
end

function RewardService.EffectivePetSlots(player)
	local data = DataService.Get(player)
	if not data then
		return 1
	end
	return data.Pets.Slots + (RewardService.HasPass(player, "petslot") and 1 or 0)
end

-- Eşyalardan gelen küçük bonuslar
function RewardService.TrainMult(player)
	local data = DataService.Get(player)
	if not data then
		return 1
	end
	local mult = 1
	for _, id in ipairs(data.Pets.Equipped) do
		mult = mult + (Config.Pets[id].TrainBonus or 0)
	end
	if RewardService.HasPass(player, "training2x") then
		mult = mult * 2
	end
	if data.BoostUntil > os.time() then
		mult = mult * 3
	end
	return mult
end

function RewardService.RangeBonus(player)
	local data = DataService.Get(player)
	local bonus = 0
	if data then
		for _, id in ipairs(data.Pets.Equipped) do
			bonus = bonus + (Config.Pets[id].RangeBonus or 0)
		end
	end
	return bonus
end

-- Robotun boyası ve pet bilgisi (herkes görsün diye oyuncu özniteliğine de yazılır)
function RewardService.Look(player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	local paint = Config.Cosmetics[data.Cosmetics.Paint] or Config.Cosmetics.paint_default
	local claw = Config.Cosmetics[data.Cosmetics.Claw] or Config.Cosmetics.claw_default
	player:SetAttribute("Pets", table.concat(data.Pets.Equipped, ","))
	player:SetAttribute("PetSkin", data.Cosmetics.PetSkin)
	local title = nil
	for _, id in ipairs({ "legend", "rescuer", "vip" }) do
		if data.Titles[id] then
			title = Config.Titles[id]
			break
		end
	end
	if data.Titles.collector and not data.Titles.legend then
		title = Config.Titles.collector
	end
	return {
		name = player.DisplayName,
		title = title,
		player = player,
		paint = paint.Color,
		paintId = data.Cosmetics.Paint,
		paintMaterial = paint.Material,
		claw = claw.Color,
		clawMaterial = claw.Material,
		-- v2.0
		tank = data.Tanks.Equipped,
		effect = Config.Cosmetics[data.Cosmetics.Effect],
		premium = player:GetAttribute("Premium"),
	}
end

function RewardService.State(player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	return {
		quests = RewardService.Quests(player),
		stars = data.Stars,
		totalStars = RewardService.TotalStars(data),
		milestoneLevel = data.MilestoneLevel,
		cosmetics = data.Cosmetics,
		pets = { owned = data.Pets.Owned, equipped = data.Pets.Equipped, slots = RewardService.EffectivePetSlots(player) },
		titles = data.Titles,
		boostLeft = math.max(0, data.BoostUntil - os.time()),
	}
end

return RewardService
