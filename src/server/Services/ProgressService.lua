-- ProgressService (v2.0 Major Update)
--  * Güç (Power): yalnız GÜÇ TEZGÂHLARI'nda kazanılır; görev Gold'una çarpan verir.
--  * Rebirth: güç sıfırlanır, kalıcı güç çarpanı + yeni tezgâhlar. Tank/skin/robot/premium kalır.
--  * Günlük oynama süresi ödülleri (12 ödül / 120 dk, her gün sıfırlanır, çıkıp girince kaybolmaz).
--  * Haftalık giriş ödülleri (7 gün; gün kaçarsa seri baştan).
--  * Tanklar, skin/efekt mağazası, kutular (skin / efekt / robot), Robot Index ödülleri, VIP/MVP.
-- Bütün ekonomik kararlar burada, sunucuda verilir. İstemci yalnız istek atar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)

local ProgressService = {}
ProgressService.OnChanged = function() end
ProgressService.OnNotify = function() end
ProgressService.OnLook = function() end      -- robot görünüşü değişti
ProgressService.OnBench = function() end     -- (player, info|nil) tezgâh HUD'u
ProgressService.HasPass = function()
	return false
end
ProgressService.InMission = function()
	return false
end
ProgressService.BenchAt = function()
	return nil
end
ProgressService.BaseState = function()
	return {}
end

local rng = Random.new()
local onBench = {}
local charge = {}
local previous = {}
ProgressService.OnActive = function() end

function ProgressService.Charge(player, index)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or char:GetAttribute("Driving") or ProgressService.InMission(player) then return end
	if ProgressService.BenchAt(root.Position) ~= index then return end
	if not ProgressService.BenchUnlocked(player, index) then
		local def = Config.Benches[index]
		ProgressService.OnNotify(player, def.Pass and "bench_premium" or "bench_locked", {def.Rebirths})
		return
	end
	charge[player] = { index = index, remaining = 10, character = char }
end

local function today()
	return math.floor(os.time() / 86400)
end

---------------------------------------------------------------- premium / çarpanlar
function ProgressService.Premium(player)
	if ProgressService.HasPass(player, "mvp") then
		return "mvp"
	elseif ProgressService.HasPass(player, "vip") then
		return "vip"
	end
	return nil
end

-- Gold çarpanı: VIP/MVP + aktif x2 Gold boost
function ProgressService.GoldMult(player)
	local data = DataService.Get(player)
	local mult = 1
	local p = ProgressService.Premium(player)
	if p then
		mult = mult * Config.Premium[p].CashMult
	end
	if data and data.Boosts.Cash > os.time() then
		mult = mult * 2
	end
	return mult
end

-- Görev ödemesine giden toplam çarpan (güç bonusu dahil)
function ProgressService.MissionMult(player)
	local data = DataService.Get(player)
	if not data then
		return 1
	end
	return ProgressService.GoldMult(player) * Config.PowerCashMult(data.Power)
end

function ProgressService.PowerRate(player, benchIndex)
	local data = DataService.Get(player)
	local bench = Config.Benches[benchIndex]
	if not data or not bench then
		return 0
	end
	local tank = Config.Tanks[data.Tanks.Equipped] or Config.Tanks.starter
	local rate = bench.Power * Config.RebirthMult(data.Rebirths) * tank.PowerMult
	if data.Boosts.Power > os.time() then
		rate = rate * 2
	end
	return rate
end

function ProgressService.BenchUnlocked(player, index)
	local data = DataService.Get(player)
	local bench = Config.Benches[index]
	if not data or not bench then
		return false
	end
	if bench.Pass then
		return ProgressService.HasPass(player, bench.Pass)
	end
	return data.Rebirths >= bench.Rebirths
end

-- Premium kozmetiklerini ve etiketini uygula (oturum başında ve satın alınca)
function ProgressService.ApplyPremium(player)
	local data = DataService.Get(player)
	if not data then
		return
	end
	local p = ProgressService.Premium(player)
	player:SetAttribute("Premium", p)
	if ProgressService.HasPass(player, "vip") or p == "mvp" then
		local v = Config.Premium.vip
		data.Cosmetics.Owned[v.Skin] = true
		data.Cosmetics.Owned[v.Effect] = true
		data.Titles.vip = true
	end
	if p == "mvp" then
		local m = Config.Premium.mvp
		data.Cosmetics.Owned[m.Skin] = true
		data.Cosmetics.Owned[m.Effect] = true
	end
end

---------------------------------------------------------------- ödül dağıtımı
local function weightedPick(odds, pool)
	-- odds: {rarity = ağırlık}; pool(rarity) -> o nadirlikteki adaylar listesi
	local total = 0
	local options = {}
	for rarity, w in pairs(odds) do
		local list = pool(rarity)
		if w > 0 and #list > 0 then
			total = total + w
			table.insert(options, { rarity = rarity, w = w, list = list })
		end
	end
	if total <= 0 then
		return nil
	end
	table.sort(options, function(a, b)
		return Config.Rarities[a.rarity].Order < Config.Rarities[b.rarity].Order
	end)
	local roll = rng:NextNumber() * total
	for _, o in ipairs(options) do
		if roll < o.w then
			return o.list[rng:NextInteger(1, #o.list)], o.rarity
		end
		roll = roll - o.w
	end
	local last = options[#options]
	return last.list[1], last.rarity
end

local function cosmeticPool(kind)
	return function(rarity)
		local list = {}
		for id, c in pairs(Config.Cosmetics) do
			if c.Kind == kind and c.Crate and c.Rarity == rarity then
				table.insert(list, id)
			end
		end
		table.sort(list)
		return list
	end
end

-- Robot seçimi: nadirlik Config.Rarities ihtimalleriyle, minRarity altı elenir (kutular için).
function ProgressService.RollBot(random, forcedRarity, minRarity)
	random = random or rng
	local rarity = forcedRarity
	if not rarity then
		local minOrder = minRarity and Config.Rarities[minRarity].Order or 1
		local total = 0
		for _, r in ipairs(Config.RarityOrder) do
			if Config.Rarities[r].Order >= minOrder then
				total = total + Config.Rarities[r].Chance
			end
		end
		local roll = random:NextNumber() * total
		rarity = Config.RarityOrder[#Config.RarityOrder]
		for _, r in ipairs(Config.RarityOrder) do
			local def = Config.Rarities[r]
			if def.Order >= minOrder then
				if roll < def.Chance then
					rarity = r
					break
				end
				roll = roll - def.Chance
			end
		end
	end
	local list = Config.BotsOfRarity(rarity)
	return list[random:NextInteger(1, #list)], rarity
end

-- Kurtarılan robotu envantere ekler. Dönüş: yeni keşif mi?
function ProgressService.AddBot(player, botId)
	local data = DataService.Get(player)
	if not data or not Config.Bots[botId] then
		return false
	end
	local isNew = (data.Bots[botId] or 0) == 0
	data.Bots[botId] = (data.Bots[botId] or 0) + 1
	return isNew
end

local function giveCrate(player, data, kind)
	if kind == "bot" then
		local botId, rarity = ProgressService.RollBot(nil, nil, Config.BotCrateMinRarity)
		ProgressService.AddBot(player, botId)
		ProgressService.OnNotify(player, "x_crate", { "bot", botId, rarity, 0 })
		return
	end
	local odds = kind == "effect" and Config.EffectCrateOdds or Config.SkinCrateOdds
	local id, rarity = weightedPick(odds, cosmeticPool(kind == "effect" and "Effect" or "Paint"))
	if not id then
		return
	end
	local dup = 0
	if data.Cosmetics.Owned[id] then
		dup = Config.DuplicateCash[rarity] or 500
		data.Cash = data.Cash + dup
	else
		data.Cosmetics.Owned[id] = true
	end
	ProgressService.OnNotify(player, "x_crate", { kind, id, rarity, dup })
end

-- def: { Kind, Amount, Cosmetic? } (PlaytimeRewards / WeeklyRewards satırı)
function ProgressService.Grant(player, def)
	local data = DataService.Get(player)
	if not data then
		return
	end
	local scale = Config.RewardScale(data.Rebirths)
	local kind = def.Kind
	if kind == "cash" then
		local cash = math.floor(def.Amount * scale)
		data.Cash = data.Cash + cash
		ProgressService.OnNotify(player, "cash_got", { cash })
	elseif kind == "power" then
		local power = math.floor(def.Amount * Config.RebirthMult(data.Rebirths))
		data.Power = data.Power + power
		ProgressService.OnNotify(player, "power_got", { power })
	elseif kind == "boost_power" then
		data.Boosts.Power = math.max(data.Boosts.Power, os.time()) + def.Amount * 60
		ProgressService.OnNotify(player, "boost_power_on", { def.Amount })
	elseif kind == "boost_cash" then
		data.Boosts.Cash = math.max(data.Boosts.Cash, os.time()) + def.Amount * 60
		ProgressService.OnNotify(player, "boost_cash_on", { def.Amount })
	elseif kind == "skin_crate" then
		giveCrate(player, data, "skin")
	elseif kind == "effect_crate" then
		giveCrate(player, data, "effect")
	elseif kind == "bot_crate" then
		giveCrate(player, data, "bot")
	elseif kind == "special_crate" then
		local sc = Config.SpecialCrate
		data.Cash = data.Cash + math.floor(sc.Cash * scale)
		data.Power = data.Power + math.floor(sc.Power * Config.RebirthMult(data.Rebirths))
		giveCrate(player, data, "bot")
	elseif kind == "weekly_special" then
		data.Cash = data.Cash + math.floor(def.Amount * scale)
		data.Cosmetics.Owned[def.Cosmetic] = true
		data.Cosmetics.Owned.petskin_dawn = true -- v1.2'deki 7. gün dron kaplaması korunur
		ProgressService.OnNotify(player, "x_crate", { "skin", def.Cosmetic, Config.Cosmetics[def.Cosmetic].Rarity, 0 })
	end
end

---------------------------------------------------------------- günlük oynama süresi
local function rollPlaytimeDay(data)
	local t = today()
	if data.Playtime.Day ~= t then
		data.Playtime.Day = t
		data.Playtime.Seconds = 0
		data.Playtime.Claimed = {}
	end
end

function ProgressService.ClaimPlaytime(player, index)
	local data = DataService.Get(player)
	index = math.floor(tonumber(index) or 0)
	local def = Config.PlaytimeRewards[index]
	if not data or not def then
		return { ok = false }
	end
	rollPlaytimeDay(data)
	if data.Playtime.Claimed[tostring(index)] then
		return { ok = false, msg = "playtime_taken" }
	end
	if data.Playtime.Seconds < def.Minutes * 60 then
		return { ok = false, msg = "playtime_not_ready" }
	end
	data.Playtime.Claimed[tostring(index)] = true
	ProgressService.Grant(player, def)
	ProgressService.OnChanged(player)
	return { ok = true, msg = "playtime_claimed" }
end

-- "En büyük alınmış dakika" (Çaylak zincirindeki "10. dakika ödülünü al" adımı bunu okur)
function ProgressService.ClaimedMinutes(player)
	local data = DataService.Get(player)
	local best = 0
	if data then
		for i, def in ipairs(Config.PlaytimeRewards) do
			if data.Playtime.Claimed[tostring(i)] then
				best = math.max(best, def.Minutes)
			end
		end
	end
	return best
end

-- Otomatik Hediye gamepass'i: hazır olanları kendiliğinden alır
local function autoClaim(player, data)
	for i, def in ipairs(Config.PlaytimeRewards) do
		if not data.Playtime.Claimed[tostring(i)] and data.Playtime.Seconds >= def.Minutes * 60 then
			ProgressService.ClaimPlaytime(player, i)
		end
	end
end

---------------------------------------------------------------- haftalık giriş
local function nextStreak(data)
	local t = today()
	if data.Daily.Day == t then
		return nil
	end
	if data.Daily.Day == t - 1 then
		return (data.Daily.Streak % #Config.WeeklyRewards) + 1
	end
	return 1
end

function ProgressService.WeeklyInfo(data)
	local streak = nextStreak(data)
	return { available = streak ~= nil, day = streak or math.max(1, data.Daily.Streak), streak = data.Daily.Streak }
end

function ProgressService.ClaimWeekly(player)
	local data = DataService.Get(player)
	if not data then
		return { ok = false }
	end
	local streak = nextStreak(data)
	if not streak then
		return { ok = false, msg = "weekly_done" }
	end
	data.Daily.Day = today()
	data.Daily.Streak = streak
	local def = Config.WeeklyRewards[streak]
	if ProgressService.HasPass(player, "vip") or ProgressService.HasPass(player, "mvp") then
		-- VIP ayrıcalığı (v0.3'ten): Gold ödülü iki kat
		if def.Kind == "cash" then
			def = { Kind = "cash", Amount = def.Amount * 2 }
		end
	end
	ProgressService.Grant(player, def)
	ProgressService.OnChanged(player)
	task.spawn(DataService.Save, player, false)
	return { ok = true, msg = "weekly_claimed", args = { streak } }
end

---------------------------------------------------------------- Rebirth
function ProgressService.Rebirth(player)
	local data = DataService.Get(player)
	if not data then
		return { ok = false }
	end
	if ProgressService.InMission(player) then
		return { ok = false, msg = "rebirth_in_mission" }
	end
	local cost = Config.RebirthCost(data.Rebirths)
	if data.Power < cost then
		return { ok = false, msg = "rebirth_need", args = { tostring(cost) } }
	end
	charge[player] = nil
	onBench[player] = nil
	ProgressService.OnBench(player, nil)
	data.Power = 0
	data.Rebirths = data.Rebirths + 1
	data.Cosmetics.Owned.fx_rebirth = true
	ProgressService.OnLook(player)
	ProgressService.OnChanged(player)
	task.spawn(DataService.Save, player, false)
	return { ok = true, msg = "rebirth_done", args = { data.Rebirths, tostring(Config.RebirthMult(data.Rebirths)) } }
end

---------------------------------------------------------------- tanklar ve kozmetik
function ProgressService.BuyTank(player, id)
	local data = DataService.Get(player)
	local tank = Config.Tanks[id]
	if not data or not tank then
		return { ok = false }
	end
	if data.Tanks.Owned[id] then
		return { ok = false, msg = "already_owned" }
	end
	if tank.Robux then
		return { ok = false, msg = "tank_robux_only" }
	end
	if data.Rebirths < (tank.Rebirths or 0) then
		return { ok = false, msg = "tank_need_rebirth", args = { tank.Rebirths } }
	end
	if data.Cash < tank.Price then
		return { ok = false, msg = "not_enough_cash" }
	end
	data.Cash = data.Cash - tank.Price
	data.Tanks.Owned[id] = true
	data.Tanks.Equipped = id
	ProgressService.OnLook(player)
	ProgressService.OnChanged(player)
	return { ok = true, msg = "tank_bought", args = { tank.Name.en } }
end

function ProgressService.EquipTank(player, id)
	local data = DataService.Get(player)
	if not data or not Config.Tanks[id] then
		return { ok = false }
	end
	if not data.Tanks.Owned[id] then
		return { ok = false, msg = "not_owned" }
	end
	if ProgressService.InMission(player) then
		return { ok = false, msg = "cant_in_mission" }
	end
	data.Tanks.Equipped = id
	ProgressService.OnLook(player)
	ProgressService.OnChanged(player)
	return { ok = true, msg = "tank_equipped" }
end

function ProgressService.BuySkin(player, id)
	local data = DataService.Get(player)
	local price = Config.SkinPrices[id]
	if not data or not Config.Cosmetics[id] then
		return { ok = false }
	end
	if not price then
		return { ok = false, msg = "not_for_sale" }
	end
	if data.Cosmetics.Owned[id] then
		return { ok = false, msg = "already_owned" }
	end
	if data.Cash < price then
		return { ok = false, msg = "not_enough_cash" }
	end
	data.Cash = data.Cash - price
	data.Cosmetics.Owned[id] = true
	ProgressService.OnChanged(player)
	return { ok = true, msg = "skin_bought" }
end

-- Robux ile alınan tank (ShopService ürün işleyicisi çağırır)
function ProgressService.GrantTank(player, id)
	local data = DataService.Get(player)
	if data and Config.Tanks[id] then
		data.Tanks.Owned[id] = true
	end
end

---------------------------------------------------------------- Robot Index
function ProgressService.IndexPercent(data)
	local found = 0
	for _, id in ipairs(Config.BotOrder) do
		if (data.Bots[id] or 0) > 0 then
			found = found + 1
		end
	end
	return math.floor(found / #Config.BotOrder * 100 + 1e-6), found
end

function ProgressService.ClaimIndex(player, pct)
	local data = DataService.Get(player)
	pct = math.floor(tonumber(pct) or 0)
	if not data then
		return { ok = false }
	end
	local reward
	for _, r in ipairs(Config.IndexRewards) do
		if r.Pct == pct then
			reward = r
		end
	end
	if not reward then
		return { ok = false }
	end
	if data.IndexClaimed[tostring(pct)] then
		return { ok = false, msg = "already_owned" }
	end
	if ProgressService.IndexPercent(data) < pct then
		return { ok = false, msg = "index_not_ready" }
	end
	data.IndexClaimed[tostring(pct)] = true
	data.Cash = data.Cash + (reward.Cash or 0)
	if reward.Cosmetic then
		data.Cosmetics.Owned[reward.Cosmetic] = true
	end
	if reward.Title then
		data.Titles[reward.Title] = true
	end
	ProgressService.OnLook(player)
	ProgressService.OnChanged(player)
	return { ok = true, msg = "index_claimed", args = { pct } }
end

---------------------------------------------------------------- saniyelik döngü
local lastBenchSend = {}
local function tick(player)
	local data = DataService.Get(player)
	if not data then
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then
		previous[player], charge[player] = nil, nil
		return
	end
	local pos = Vector3.new(root.Position.X, 0, root.Position.Z)
	local distance = previous[player] and (pos - previous[player]).Magnitude or 0
	previous[player] = pos
	local session = charge[player]
	local bench = session and ProgressService.BenchAt(root.Position)
	if session and (char ~= session.character or char:GetAttribute("Driving") or bench ~= session.index or session.remaining <= 0 or not ProgressService.BenchUnlocked(player, bench)) then
		charge[player], bench = nil, nil
	end
	if not bench and onBench[player] then
		onBench[player] = nil
		ProgressService.OnBench(player, nil)
		ProgressService.OnChanged(player)
	end
	local moving = distance >= 1 and distance <= 100 and not root.Anchored
	if not moving and not bench then return end
	ProgressService.OnActive(player, moving)
	rollPlaytimeDay(data)
	data.Playtime.Seconds = data.Playtime.Seconds + 1
	data.TotalPlaytime = data.TotalPlaytime + 1
	if ProgressService.HasPass(player, "autogift") then
		autoClaim(player, data)
	else
		for index, reward in ipairs(Config.PlaytimeRewards) do
			if data.Playtime.Seconds == reward.Minutes * 60 and not data.Playtime.Claimed[tostring(index)] then
				ProgressService.OnChanged(player)
				break
			end
		end
	end

	if data.Playtime.Seconds % 2 == 0 then
		player:SetAttribute("ActiveSeconds", data.Playtime.Seconds)
		player:SetAttribute("ActiveBank", math.floor(data.Base.Bank))
	end
	if not bench then return end
	session.remaining = session.remaining - 1
	local changed = onBench[player] ~= bench
	onBench[player] = bench
	local gain = ProgressService.PowerRate(player, bench)
	data.Power = data.Power + gain
	if changed or os.clock() - (lastBenchSend[player] or 0) >= 1.9 then
		lastBenchSend[player] = os.clock()
		ProgressService.OnBench(player, { bench = bench, gain = gain, power = data.Power })
	end
end

function ProgressService.PlayerRemoving(player)
	charge[player], previous[player] = nil, nil
	lastBenchSend[player] = nil
	onBench[player] = nil
end

function ProgressService.Start()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(tick, player)
				if not ok then
					warn("[Progress] " .. tostring(err))
				end
			end

		end
	end)
end

---------------------------------------------------------------- istemciye giden durum
function ProgressService.State(player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	rollPlaytimeDay(data)
	local claimed = {}
	for i = 1, #Config.PlaytimeRewards do
		claimed[i] = data.Playtime.Claimed[tostring(i)] == true
	end
	local now = os.time()
	local base = ProgressService.BaseState(player) or {}
	return {
		power = math.floor(data.Power),
		rebirths = data.Rebirths,
		rebirthCost = Config.RebirthCost(data.Rebirths),
		rebirthMult = Config.RebirthMult(data.Rebirths),
		nextRebirthMult = Config.RebirthMult(data.Rebirths + 1),
		powerCashMult = Config.PowerCashMult(data.Power),
		tank = data.Tanks.Equipped,
		tanks = data.Tanks.Owned,
		bots = data.Bots,
		placed = data.Base.Placed,
		slots = base.slots or Config.BaseStartSlots,
		slotsBought = data.Base.SlotsBought,
		bank = math.floor(data.Base.Bank),
		income = base.income or 0,
		plot = base.plot or 0,
		indexClaimed = data.IndexClaimed,
		playtime = { seconds = data.Playtime.Seconds, claimed = claimed },
		weekly = ProgressService.WeeklyInfo(data),
		boosts = { power = math.max(0, data.Boosts.Power - now), cash = math.max(0, data.Boosts.Cash - now) },
		premium = ProgressService.Premium(player),
		goldMult = ProgressService.GoldMult(player),
	}
end

return ProgressService
