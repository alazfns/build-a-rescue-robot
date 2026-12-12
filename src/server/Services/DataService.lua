-- DataService: oyuncu verisini yükler, doğrular, kaydeder.
-- UpdateAsync + oturum kilidi + tekrar deneme. Yükleme başarısızsa kayıt KAPALI kalır,
-- böylece boş veri gerçek verinin üstüne asla yazılmaz.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local DataService = {}

local suffix = RunService:IsStudio() and "_Studio" or ""
local profileStore, orderedStore
pcall(function()
	profileStore = DataStoreService:GetDataStore(Config.ProfileStore .. suffix)
end)
pcall(function()
	orderedStore = DataStoreService:GetOrderedDataStore(Config.LeaderboardStore .. suffix)
end)

local profiles = {} -- [player] = { data, canSave, lastPushedRescued }

local function deepCopy(t)
	if type(t) ~= "table" then
		return t
	end
	local out = {}
	for k, v in pairs(t) do
		out[k] = deepCopy(v)
	end
	return out
end

local function defaultData()
	local owned = {}
	for _, id in pairs(Config.DefaultEquipped) do
		owned[id] = true
	end
	local unlocked = {}
	local levels = {}
	for id, m in pairs(Config.Missions) do
		if m.StartUnlocked then
			unlocked[id] = true
			levels[id] = 1
		else
			levels[id] = 0
		end
	end
	return {
		Stats = Config.DefaultStats(),
		MissionLevels = levels, -- açılmış en yüksek görev seviyesi (0 = kilitli)
		Daily = { Day = 0, Streak = 0 },
		-- v3
		MilestoneLevel = 1,                 -- ödülü verilmiş en yüksek robot seviyesi
		Stars = {},                          -- [görev] = { L1 = bitmask, ... }
		Quests = { Day = 0, List = {}, Chest = false },
		Cosmetics = { Owned = { paint_default = true, claw_default = true, petskin_default = true }, Paint = "paint_default", Claw = "claw_default", PetSkin = "petskin_default" },
		Pets = { Owned = {}, Equipped = {}, Slots = 1 },
		Titles = {},
		BoostUntil = 0,
		Receipts = {},                       -- işlenmiş Robux fişleri (son 50)
		-- v4
		Starter = { Step = 1, Progress = 0 }, -- Çaylak görev zinciri (Step > #Config.Starter = bitti)
		Version = Config.DataVersion,
		Cash = Config.StartingCash,
		Xp = 0,
		TotalRescued = 0,
		RareRescued = 0,
		MissionsCompleted = 0,
		Owned = owned,
		Equipped = deepCopy(Config.DefaultEquipped),
		Unlocked = unlocked,
		Completed = {},
		BestTimes = {},
	}
end

local function safeNumber(v, default)
	v = tonumber(v)
	if v == nil or v ~= v or v == math.huge or v == -math.huge then
		return default
	end
	return math.max(0, math.floor(v))
end

-- Eksik alanları doldurur, bozuk/uydurma değerleri temizler, eski sürümü taşır.
local function reconcile(raw)
	local base = defaultData()
	if type(raw) ~= "table" then
		return base
	end
	local data = base
	data.Cash = safeNumber(raw.Cash, base.Cash)
	data.Xp = safeNumber(raw.Xp, 0)
	data.TotalRescued = safeNumber(raw.TotalRescued, 0)
	data.RareRescued = safeNumber(raw.RareRescued, 0)
	data.FirstPurchaseLogged = raw.FirstPurchaseLogged == true
	-- Mevcut kayıtlar ilk oturum hunisine yeni oyuncu olarak girmez.
	data.FirstVisitLogged = true
	data.MissionsCompleted = safeNumber(raw.MissionsCompleted, 0)

	if type(raw.Owned) == "table" then
		for id, v in pairs(raw.Owned) do
			if v == true and Config.Parts[id] then
				data.Owned[id] = true
			end
		end
	end
	if type(raw.Equipped) == "table" then
		for _, slot in ipairs(Config.Slots) do
			local id = raw.Equipped[slot]
			local part = Config.Parts[id]
			if part and part.Slot == slot and data.Owned[id] then
				data.Equipped[slot] = id
			end
		end
	end
	if type(raw.Unlocked) == "table" then
		for id, v in pairs(raw.Unlocked) do
			if v == true and Config.Missions[id] then
				data.Unlocked[id] = true
			end
		end
	end
	if type(raw.Completed) == "table" then
		for id, v in pairs(raw.Completed) do
			if v == true and Config.Missions[id] then
				data.Completed[id] = true
			end
		end
	end
	if type(raw.BestTimes) == "table" then
		for id, v in pairs(raw.BestTimes) do
			if Config.Missions[id] and tonumber(v) then
				data.BestTimes[id] = tonumber(v)
			end
		end
	end
	-- v2: robot seviyeleri
	if type(raw.Stats) == "table" then
		for _, name in ipairs(Config.StatOrder) do
			local s = raw.Stats[name]
			if type(s) == "table" then
				data.Stats[name].Level = math.clamp(safeNumber(s.Level, 1), 1, Config.Stats[name].Max)
				data.Stats[name].Xp = safeNumber(s.Xp, 0)
			end
		end
	end
	-- v2: görev seviyeleri (v1'de açık olan görev seviye 1 sayılır)
	for id in pairs(Config.Missions) do
		if data.Unlocked[id] then
			data.MissionLevels[id] = math.max(data.MissionLevels[id] or 0, 1)
		end
	end
	if type(raw.MissionLevels) == "table" then
		for id, v in pairs(raw.MissionLevels) do
			if Config.Missions[id] then
				data.MissionLevels[id] = math.clamp(safeNumber(v, 0), data.MissionLevels[id] or 0, Config.MaxMissionLevel)
			end
		end
	end
	if type(raw.Daily) == "table" then
		data.Daily.Day = safeNumber(raw.Daily.Day, 0)
		data.Daily.Streak = math.clamp(safeNumber(raw.Daily.Streak, 0), 0, #Config.DailyRewards)
	end
	-- v3
	data.MilestoneLevel = math.max(1, safeNumber(raw.MilestoneLevel, 1))
	if type(raw.Stars) == "table" then
		for id, levels in pairs(raw.Stars) do
			if Config.Missions[id] and type(levels) == "table" then
				data.Stars[id] = {}
				for k, mask in pairs(levels) do
					if type(k) == "string" and string.match(k, "^L%d+$") then
						data.Stars[id][k] = math.clamp(safeNumber(mask, 0), 0, 7)
					end
				end
			end
		end
	end
	if type(raw.Quests) == "table" and type(raw.Quests.List) == "table" then
		data.Quests.Day = safeNumber(raw.Quests.Day, 0)
		data.Quests.Chest = raw.Quests.Chest == true
		for i, q in ipairs(raw.Quests.List) do
			if i <= 3 and type(q) == "table" and Config.Quests[q.Id] then
				table.insert(data.Quests.List, { Id = q.Id, Progress = safeNumber(q.Progress, 0) })
			end
		end
	end
	if type(raw.Cosmetics) == "table" then
		if type(raw.Cosmetics.Owned) == "table" then
			for id, v in pairs(raw.Cosmetics.Owned) do
				if v == true and Config.Cosmetics[id] then
					data.Cosmetics.Owned[id] = true
				end
			end
		end
		for _, slot in ipairs({ "Paint", "Claw", "PetSkin" }) do
			local id = raw.Cosmetics[slot]
			if Config.Cosmetics[id] and Config.Cosmetics[id].Kind == slot and data.Cosmetics.Owned[id] then
				data.Cosmetics[slot] = id
			end
		end
	end
	if type(raw.Pets) == "table" then
		data.Pets.Slots = math.clamp(safeNumber(raw.Pets.Slots, 1), 1, 3)
		if type(raw.Pets.Owned) == "table" then
			for id, v in pairs(raw.Pets.Owned) do
				if v == true and Config.Pets[id] then
					data.Pets.Owned[id] = true
				end
			end
		end
		if type(raw.Pets.Equipped) == "table" then
			for _, id in ipairs(raw.Pets.Equipped) do
				if data.Pets.Owned[id] and #data.Pets.Equipped < data.Pets.Slots and not table.find(data.Pets.Equipped, id) then
					table.insert(data.Pets.Equipped, id)
				end
			end
		end
	end
	if type(raw.Titles) == "table" then
		for id, v in pairs(raw.Titles) do
			if v == true and Config.Titles[id] then
				data.Titles[id] = true
			end
		end
	end
	data.BoostUntil = safeNumber(raw.BoostUntil, 0)
	if type(raw.Receipts) == "table" then
		for _, r in ipairs(raw.Receipts) do
			if type(r) == "string" and #data.Receipts < 50 then
				table.insert(data.Receipts, r)
			end
		end
	end
	-- v4: eski oyuncular (en az bir görev bitirmiş) zinciri atlar
	if type(raw.Starter) == "table" then
		data.Starter.Step = math.clamp(safeNumber(raw.Starter.Step, 1), 1, #Config.Starter + 1)
		data.Starter.Progress = safeNumber(raw.Starter.Progress, 0)
	elseif data.MissionsCompleted > 0 then
		data.Starter.Step = #Config.Starter + 1
	end
	data.Version = Config.DataVersion
	return data
end

local function keyFor(player)
	return "u_" .. player.UserId
end

local function lockIsForeign(lock)
	return type(lock) == "table"
		and lock.JobId ~= game.JobId
		and (os.time() - (tonumber(lock.Time) or 0)) < Config.SessionLockTimeout
end

-- Dönüş: "ok", data | "locked" | "error"
local function tryLoad(player)
	if not profileStore then
		return "error"
	end
	local loaded, locked
	local ok = pcall(function()
		profileStore:UpdateAsync(keyFor(player), function(old)
			locked = false
			old = type(old) == "table" and old or {}
			if lockIsForeign(old.Lock) then
				locked = true
				return nil -- iptal: başka sunucu kullanıyor
			end
			old.Lock = { JobId = game.JobId, Time = os.time() }
			loaded = old.Data
			return old
		end)
	end)
	if not ok then
		return "error"
	end
	if locked then
		return "locked"
	end
	return "ok", loaded
end

function DataService.Load(player)
	local status, raw
	for attempt = 1, 5 do
		status, raw = tryLoad(player)
		if status == "ok" then
			break
		end
		-- Studio'da API erişimi kapalıysa beklemek boşuna: hemen kayıtsız moda geç
		if status == "error" and RunService:IsStudio() then
			break
		end
		if not player.Parent then
			return nil
		end
		task.wait(status == "locked" and 4 or math.min(2 ^ (attempt - 1), 8))
	end

	if not player.Parent then
		return nil
	end

	local profile
	if status == "ok" then
		profile = { data = reconcile(raw), canSave = true, lastPushedRescued = -1 }
	elseif status == "locked" then
		player:Kick("Your data is still open in another server. Please rejoin in a minute.")
		return nil
	else
		-- DataStore erişilemiyor (ör. Studio'da API kapalı): oyna ama kaydetme.
		profile = { data = defaultData(), canSave = false, lastPushedRescued = -1 }
		warn("[DataService] Veri yüklenemedi, kayıt kapalı: " .. player.Name)
	end
	profiles[player] = profile
	return profile
end

function DataService.Get(player)
	local p = profiles[player]
	return p and p.data
end

function DataService.CanSave(player)
	local p = profiles[player]
	return p ~= nil and p.canSave
end

function DataService.GetOrderedStore()
	return orderedStore
end

function DataService.Save(player, release)
	local p = profiles[player]
	if not p or not p.canSave or not profileStore then
		return false
	end
	local snapshot = deepCopy(p.data)
	local saved = false
	for attempt = 1, 3 do
		local ok, err = pcall(function()
			profileStore:UpdateAsync(keyFor(player), function(old)
				old = type(old) == "table" and old or {}
				if lockIsForeign(old.Lock) then
					return nil -- kilit başkasında, üstüne yazma
				end
				old.Data = snapshot
				if release then
					old.Lock = nil
				else
					old.Lock = { JobId = game.JobId, Time = os.time() }
				end
				return old
			end)
		end)
		if ok then
			saved = true
			break
		end
		warn("[DataService] Kayıt hatası (" .. attempt .. "): " .. tostring(err))
		task.wait(2 ^ (attempt - 1))
	end

	-- Global sıralama: yalnız değer değiştiyse yaz
	if saved and orderedStore and p.lastPushedRescued ~= snapshot.TotalRescued then
		local ok = pcall(function()
			orderedStore:SetAsync(tostring(player.UserId), snapshot.TotalRescued)
		end)
		if ok then
			p.lastPushedRescued = snapshot.TotalRescued
		end
	end
	return saved
end

function DataService.Release(player)
	DataService.Save(player, true)
	profiles[player] = nil
end

function DataService.Start()
	task.spawn(function()
		while true do
			task.wait(Config.AutosaveInterval)
			for _, player in ipairs(Players:GetPlayers()) do
				if profiles[player] then
					task.spawn(DataService.Save, player, false)
				end
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player in pairs(profiles) do
			pending = pending + 1
			task.spawn(function()
				DataService.Save(player, true)
				pending = pending - 1
			end)
		end
		local t = os.clock()
		while pending > 0 and os.clock() - t < 25 do
			task.wait(0.2)
		end
	end)
end

return DataService
