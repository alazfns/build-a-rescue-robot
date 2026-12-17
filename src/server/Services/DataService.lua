-- DataService: oyuncu verisini yükler, doğrular, kaydeder.
-- UpdateAsync + oturum kilidi + tekrar deneme. Yükleme başarısızsa kayıt KAPALI kalır,
-- böylece boş veri gerçek verinin üstüne asla yazılmaz.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local DataService = {}
DataService.OnSaveDisabled = function() end

local suffix = RunService:IsStudio() and "_Studio" or ""
local profileStore, orderedStore
pcall(function()
	profileStore = DataStoreService:GetDataStore(Config.ProfileStore .. suffix)
end)
pcall(function()
	orderedStore = DataStoreService:GetOrderedDataStore(Config.LeaderboardStore .. suffix)
end)

-- v5: her liderlik panosu kendi OrderedDataStore'unda (tam sayı değer)
local boardStores = {}
for key, b in pairs(Config.Boards) do
	pcall(function()
		boardStores[key] = DataStoreService:GetOrderedDataStore(b.Store .. suffix)
	end)
end

function DataService.BoardStore(key)
	return boardStores[key]
end

function DataService.BoardValues(data)
	return {
		cash = math.floor(data.Cash),
		power = math.floor(data.Power),
		rebirths = math.floor(data.Rebirths),
		rescued = math.floor(data.TotalRescued),
		playtime = math.floor(data.TotalPlaytime / 60),
	}
end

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
		Cosmetics = { Owned = { paint_default = true, claw_default = true, petskin_default = true, fx_none = true }, Paint = "paint_default", Claw = "claw_default", PetSkin = "petskin_default", Effect = "fx_none" },
		Pets = { Owned = {}, Equipped = {}, Slots = 1 },
		Titles = {},
		BoostUntil = 0,
		Receipts = {},                       -- kalıcı işlenmiş Robux fişleri
		-- v4
		Starter = { Step = 1, Progress = 0 }, -- Çaylak görev zinciri (Step > #Config.Starter = bitti)
		-- v5 (Major Update)
		Power = 0,
		Rebirths = 0,
		MarsKeys = 0,
		Challenges = {},
		Tanks = { Owned = { starter = true }, Equipped = "starter" },
		Bots = {},                                  -- [botId] = kurtarılan adet
		Base = { Placed = {}, Floors = 1, Bank = 0, LastSeen = 0 }, -- Placed: ["1"] = botId
		IndexClaimed = {},                          -- ["25"] = true
		Playtime = { Day = 0, Seconds = 0, Claimed = {} }, -- bugünkü oynama süresi ve alınan ödüller ["1"]=true
		TotalPlaytime = 0,                          -- saniye
		Boosts = { Power = 0, Cash = 0 },           -- bitiş zamanı (os.time)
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

local LIMIT = { Cash = 1e15, Power = 1e15, Rebirths = 100, TotalRescued = 1e8, Xp = 1e15, TotalPlaytime = 1e9, Bank = 1e15, Bots = 1e6, Seconds = 86400 }

local function boundedNumber(v, default, limit)
	v = tonumber(v)
	if v == nil or v ~= v or v == math.huge or v == -math.huge then
		return default
	end
	return math.min(limit or math.huge, math.max(0, v))
end

local function safeNumber(v, default, limit)
	return math.floor(boundedNumber(v, default, limit))
end

-- Yalnız eski kayıtlar: 4 başlangıç yeri, satın alınanlar, Rebirth ve kalıcı premium ödülleri.
local function legacyCapacity(base, data)
	local slots = 4 + safeNumber(base.SlotsBought, 0, 12)
	for _, threshold in ipairs({ 3, 6, 10 }) do
		if data.Rebirths >= threshold then slots = slots + 1 end
	end
	local owned = data.Cosmetics.Owned
	if owned[Config.Premium.mvp.Skin] then
		slots = slots + 4
	elseif owned[Config.Premium.vip.Skin] or data.Titles.vip then
		slots = slots + 2
	end
	return math.max(slots, safeNumber(base.Slots, 0, 16))
end

-- Eksik alanları doldurur, bozuk/uydurma değerleri temizler, eski sürümü taşır.
local function reconcile(raw)
	local base = defaultData()
	if type(raw) ~= "table" then
		return base
	end
	local data = base
	data.Cash = safeNumber(raw.Cash, base.Cash, LIMIT.Cash)
	data.Xp = safeNumber(raw.Xp, 0, LIMIT.Xp)
	data.TotalRescued = safeNumber(raw.TotalRescued, 0, LIMIT.TotalRescued)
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
		data.Daily.Streak = math.clamp(safeNumber(raw.Daily.Streak, 0), 0, #Config.WeeklyRewards)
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
		for _, slot in ipairs({ "Paint", "Claw", "PetSkin", "Effect" }) do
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
			if type(r) == "string" then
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
	-- v5: güç, rebirth, tanklar, robotlar, üs, ödüller
	data.Power = safeNumber(raw.Power, 0, LIMIT.Power)
	data.Rebirths = safeNumber(raw.Rebirths, 0, LIMIT.Rebirths)
	data.MarsKeys = safeNumber(raw.MarsKeys, 0, 1000000)
	if type(raw.Challenges) == "table" then
		for _,key in ipairs({"day","week"}) do
			local row = raw.Challenges[key]
			if type(row) == "table" then
				data.Challenges[key] = {period=safeNumber(row.period,0), count=safeNumber(row.count,0,1000)}
			end
		end
	end
	data.TotalPlaytime = safeNumber(raw.TotalPlaytime, 0, LIMIT.TotalPlaytime)
	if type(raw.Tanks) == "table" then
		if type(raw.Tanks.Owned) == "table" then
			for id, v in pairs(raw.Tanks.Owned) do
				if v == true and Config.Tanks[id] then
					data.Tanks.Owned[id] = true
				end
			end
		end
		if data.Tanks.Owned[raw.Tanks.Equipped] then
			data.Tanks.Equipped = raw.Tanks.Equipped
		end
	end
	if type(raw.Bots) == "table" then
		for id, n in pairs(raw.Bots) do
			if Config.Bots[id] then
				data.Bots[id] = safeNumber(n, 0, LIMIT.Bots)
			end
		end
	elseif (tonumber(raw.Version) or 0) < 5 and data.TotalRescued > 0 then
		-- Veri geçişi: eski oyuncunun kurtardığı robotlar envantere Sıradan robot olarak girer (en çok 8),
		-- üssü boş başlamasın diye ilk 4'ü yerleştirilir.
		local commons = Config.BotsOfRarity("common")
		local give = math.min(data.TotalRescued, 8)
		for i = 1, give do
			local id = commons[(i - 1) % #commons + 1]
			data.Bots[id] = (data.Bots[id] or 0) + 1
			if i <= 4 then
				data.Base.Placed[tostring(i)] = id
			end
		end
	end
	if type(raw.Base) == "table" then
		local old = raw.Base
		local legacy = old.Floors == nil
		local floors = math.max(1, safeNumber(old.Floors, 1, #Config.BaseFloors))
		if legacy then
			floors = legacyCapacity(old, data) > Config.BaseFloors[1].Slots and 2 or 1
		end
		-- Önceki satın alma bilgisini koru, yeni kapasite hesabında tekrar ekleme.
		if old.SlotsBought ~= nil then
			data.Base.SlotsBought = safeNumber(old.SlotsBought, 0, 12)
		end
		-- Tahsilat yalnız tam Gold alır, kalan kesir sonraki oturuma taşınır.
		data.Base.Bank = boundedNumber(old.Bank, 0, LIMIT.Bank)
		data.Base.LastSeen = safeNumber(old.LastSeen, 0)
		if type(old.Placed) == "table" then
			local used = {}
			-- Eski 1..16 indekslerini aynen taşı. Yeni kayıtta kilitli kattan robot kabul etme.
			local limit = legacy and 16 or Config.BaseCapacity(floors)
			for i = 1, limit do
				local key = tostring(i)
				local id = old.Placed[key] or old.Placed[i]
				if Config.Bots[id] and (used[id] or 0) < (data.Bots[id] or 0) then
					used[id] = (used[id] or 0) + 1
					data.Base.Placed[key] = id
					if legacy and i > Config.BaseFloors[1].Slots then floors = 2 end
				end
			end
		end
		data.Base.Floors = floors
	end
	if type(raw.IndexClaimed) == "table" then
		for _, r in ipairs(Config.IndexRewards) do
			if raw.IndexClaimed[tostring(r.Pct)] == true then
				data.IndexClaimed[tostring(r.Pct)] = true
			end
		end
	end
	if type(raw.Playtime) == "table" then
		data.Playtime.Day = safeNumber(raw.Playtime.Day, 0)
		data.Playtime.Seconds = safeNumber(raw.Playtime.Seconds, 0, LIMIT.Seconds)
		if type(raw.Playtime.Claimed) == "table" then
			for i = 1, #Config.PlaytimeRewards do
				if raw.Playtime.Claimed[tostring(i)] == true then
					data.Playtime.Claimed[tostring(i)] = true
				end
			end
		end
	end
	if type(raw.Boosts) == "table" then
		data.Boosts.Power = safeNumber(raw.Boosts.Power, 0)
		data.Boosts.Cash = safeNumber(raw.Boosts.Cash, 0)
	end
	data.Version = Config.DataVersion
	return data
end

local function keyFor(player)
	return "u_" .. player.UserId
end

-- Dönüş: "ok", data | "locked" | "error"
local function tryLoad(player, store, token)
	if not store then return "error" end
	local locked = false
	local ok, result = pcall(function()
		return store:UpdateAsync(keyFor(player), function(old)
			old = type(old) == "table" and old or {}
			local lock = old.Lock
			locked = type(lock) == "table" and lock.Token ~= token
				and (os.time() - (tonumber(lock.Time) or 0)) < Config.SessionLockTimeout
			if locked then return nil end
			old.Lock = { JobId = game.JobId, Token = token, Time = os.time() }
			old.Revision = tonumber(old.Revision) or 0
			return old
		end)
	end)
	if not ok then return "error" end
	if locked then return "locked" end
	if type(result) ~= "table" or type(result.Lock) ~= "table" or result.Lock.Token ~= token
		or result.Lock.JobId ~= game.JobId or type(result.Revision) ~= "number" then
		return "error"
	end
	return "ok", result.Data, result.Revision
end

function DataService.Load(player, store, boards)
	store = store or profileStore
	local token = HttpService:GenerateGUID(false)
	local status, raw, revision
	for attempt = 1, 5 do
		status, raw, revision = tryLoad(player, store, token)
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
		profile = { data = reconcile(raw), canSave = true, lastPushedRescued = -1, store = store, boards = boards or boardStores, token = token, revision = revision }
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

-- applyPurchase önce kayıt kopyasına, yazma başarılı olursa oturum verisine uygulanır.
function DataService.Save(player, release, applyPurchase)
	local p = profiles[player]
	if not p or not p.canSave then
		return false
	end
	-- Otomatik kayıt ve çıkış kaydı, fiş işlenirken eski bir kopya yazmasın.
	while p.saving do
		task.wait()
	end
	if profiles[player] ~= p or not p.canSave then
		return false
	end
	p.saving = true
	local snapshot = deepCopy(p.data)
	if applyPurchase then
		local ok = pcall(applyPurchase, snapshot)
		if not ok then p.saving = false return false end
	end
	local operation = HttpService:GenerateGUID(false)
	local nextRevision = p.revision + 1
	local saved = false
	for attempt = 1, 3 do
		local wrote = false
		local ok, result = pcall(function()
			return p.store:UpdateAsync(keyFor(player), function(old)
				old = type(old) == "table" and old or {}
				-- UpdateAsync çakışma halinde callback'i yeniden çağırabilir.
				if old.LastWrite == operation and old.Revision == nextRevision
					and ((release and old.Lock == nil) or (not release and type(old.Lock) == "table" and old.Lock.Token == p.token)) then
					wrote = true
					return old
				end
				wrote = type(old.Lock) == "table" and old.Lock.Token == p.token
					and old.Lock.JobId == game.JobId and old.Revision == p.revision
				if not wrote then
					return nil -- kilit başkasında, üstüne yazma
				end
				old.Data = snapshot
				old.Revision = nextRevision
				old.LastWrite = operation
				if release then
					old.Lock = nil
				else
					old.Lock = { JobId = game.JobId, Token = p.token, Time = os.time() }
				end
				return old
			end)
		end)
		if ok then
			local lock = type(result) == "table" and result.Lock
			local owner = type(lock) == "table" and lock.Token == p.token and lock.JobId == game.JobId
			saved = wrote and type(result) == "table" and result.LastWrite == operation
				and result.Revision == nextRevision and ((release and lock == nil) or (not release and owner))
			break
		end
		warn("[DataService] Kayıt hatası (" .. attempt .. "): " .. tostring(result))
		if attempt < 3 then task.wait(2 ^ (attempt - 1)) end
	end

	-- Global liderlik panoları: yalnız değer değiştiyse yaz (5 OrderedDataStore)
	if not saved then
		p.canSave = false
		pcall(DataService.OnSaveDisabled, player)
	else
		p.revision = nextRevision
		if release then p.canSave = false end
		if applyPurchase then
			applyPurchase(p.data)
		end
		p.lastBoard = p.lastBoard or {}
		for key, value in pairs(DataService.BoardValues(snapshot)) do
			local store = p.boards[key]
			if store and p.lastBoard[key] ~= value then
				local ok = pcall(function()
					store:SetAsync(tostring(player.UserId), value)
				end)
				if ok then
					p.lastBoard[key] = value
				end
			end
		end
	end
	p.saving = false
	return saved
end

function DataService.Release(player)
	DataService.Save(player, true)
	profiles[player] = nil
end

function DataService.Start()
	task.spawn(function()
		while true do
			task.wait(math.min(Config.AutosaveInterval, Config.SessionLockTimeout / 2))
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
