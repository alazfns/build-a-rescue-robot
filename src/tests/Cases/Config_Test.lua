-- Config_Test: Config.lua'daki sayıların ve formüllerin sözleşmesi.
-- Beklenen değerler Config'teki yorumlardan ve README/PLAN'daki kurallardan alındı, koddan değil.
-- Config'e yeni robot, tank, kozmetik ya da ödül eklenince bu testler çalıştırılır (TEST.md "Birim testleri").
return function(t)
	local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
	local expect = t.expect

	local function keys(tbl)
		local out = {}
		for k in pairs(tbl) do
			table.insert(out, k)
		end
		table.sort(out)
		return out
	end

	---------------------------------------------------------------- nadirlik
	-- Yedi nadirliğin çıkma olasılıkları toplamı 1'dir.
	t.test("rarity chances sum to 1", function()
		local sum = 0
		for _, r in pairs(Config.Rarities) do
			sum = sum + r.Chance
		end
		expect.near(sum, 1, 1e-6)
	end)

	-- Nadirlik sırası 1..7, boşluksuz ve tekrarsız.
	t.test("rarity orders are 1..N without gaps", function()
		local seen, n = {}, 0
		for _, r in pairs(Config.Rarities) do
			n = n + 1
			expect.falsy(seen[r.Order])
			seen[r.Order] = true
		end
		for i = 1, n do
			expect.truthy(seen[i], "missing rarity order " .. i)
		end
	end)

	-- Daha nadir robot daha çok gelir getirir ve görevde daha çok çarpar.
	t.test("rarer means more income and mission mult", function()
		local list = {}
		for id, r in pairs(Config.Rarities) do
			table.insert(list, { id = id, r = r })
		end
		table.sort(list, function(a, b)
			return a.r.Order < b.r.Order
		end)
		local bad = {}
		for i = 2, #list do
			local a, b = list[i - 1].r, list[i].r
			if not (b.Income > a.Income and b.MissionMult > a.MissionMult and b.Chance < a.Chance) then
				table.insert(bad, list[i].id)
			end
		end
		expect.empty(bad, "rarity not strictly better than previous")
	end)

	---------------------------------------------------------------- robotlar (Index)
	-- BotOrder ile Bots aynı robotları içerir, her robotun nadirliği tanımlı.
	t.test("BotOrder and Bots match, rarities valid", function()
		local bad, inOrder = {}, {}
		for _, id in ipairs(Config.BotOrder) do
			inOrder[id] = true
			local b = Config.Bots[id]
			if not b then
				table.insert(bad, id .. ":missing")
			elseif not Config.Rarities[b.Rarity] then
				table.insert(bad, id .. ":rarity " .. tostring(b.Rarity))
			end
		end
		for id in pairs(Config.Bots) do
			if not inOrder[id] then
				table.insert(bad, id .. ":not in BotOrder")
			end
		end
		expect.empty(bad, "bot list problems")
	end)

	-- Her nadirlikte en az bir robot var (yoksa kurtarma zarı boşa düşer).
	t.test("every rarity has at least one bot", function()
		local bad = {}
		for _, id in ipairs(keys(Config.Rarities)) do
			if #Config.BotsOfRarity(id) == 0 then
				table.insert(bad, id)
			end
		end
		expect.empty(bad, "rarity without bots")
	end)

	-- Robot geliri = BaseIncome x nadirlik geliri; bilinmeyen robot 0.
	t.test("BotIncome follows rarity, unknown bot gives 0", function()
		local b = Config.Bots[Config.BotOrder[1]]
		expect.near(Config.BotIncome(Config.BotOrder[1]), Config.BaseIncome * Config.Rarities[b.Rarity].Income)
		expect.equal(Config.BotIncome("no_such_bot"), 0)
	end)

	---------------------------------------------------------------- tanklar
	-- TankOrder ile Tanks aynı tankları içerir.
	t.test("TankOrder and Tanks match", function()
		local bad, inOrder = {}, {}
		for _, id in ipairs(Config.TankOrder) do
			inOrder[id] = true
			if not Config.Tanks[id] then
				table.insert(bad, id .. ":missing")
			end
		end
		for id in pairs(Config.Tanks) do
			if not inOrder[id] then
				table.insert(bad, id .. ":not in TankOrder")
			end
		end
		expect.empty(bad, "tank list problems")
	end)

	-- Kural (Config yorumu): Robux tankı bedava tanklardan güçlü değildir.
	t.test("robux tank is not stronger than the best free tank", function()
		local best = { Speed = 0, PowerMult = 0, Capacity = 0, Durability = 0, RescueSpeed = math.huge }
		for _, tk in pairs(Config.Tanks) do
			if not tk.Robux then
				best.Speed = math.max(best.Speed, tk.Speed)
				best.PowerMult = math.max(best.PowerMult, tk.PowerMult)
				best.Capacity = math.max(best.Capacity, tk.Capacity)
				best.Durability = math.max(best.Durability, tk.Durability)
				best.RescueSpeed = math.min(best.RescueSpeed, tk.RescueSpeed)
			end
		end
		local bad = {}
		for id, tk in pairs(Config.Tanks) do
			if tk.Robux then
				for _, k in ipairs({ "Speed", "PowerMult", "Capacity", "Durability" }) do
					if tk[k] > best[k] then
						table.insert(bad, id .. "." .. k)
					end
				end
				if tk.RescueSpeed < best.RescueSpeed then
					table.insert(bad, id .. ".RescueSpeed")
				end
				if not Config.Products[tk.Robux] then
					table.insert(bad, id .. ": product " .. tk.Robux .. " missing")
				end
			end
		end
		expect.empty(bad, "robux tank beats free tanks")
	end)

	-- Bedava tankların fiyatı ve rebirth şartı sırayla artar (azalmaz).
	t.test("free tanks get pricier along TankOrder", function()
		local bad, lastPrice, lastRb = {}, -1, -1
		for _, id in ipairs(Config.TankOrder) do
			local tk = Config.Tanks[id]
			if not tk.Robux then
				if tk.Price < lastPrice or tk.Rebirths < lastRb then
					table.insert(bad, id)
				end
				lastPrice, lastRb = tk.Price, tk.Rebirths
			end
		end
		expect.empty(bad, "tank out of order")
	end)

	---------------------------------------------------------------- rebirth ve güç
	-- İlk rebirth RebirthBase'e mal olur; maliyet her rebirth'te kesin artar.
	t.test("rebirth cost starts at base and strictly increases", function()
		expect.equal(Config.RebirthCost(0), Config.RebirthBase)
		for i = 1, 30 do
			expect.truthy(Config.RebirthCost(i) > Config.RebirthCost(i - 1), "cost not increasing at " .. i)
		end
	end)

	-- Rebirth çarpanı 0 rebirth'te 1, sonra artar; nil 0 sayılır.
	t.test("rebirth mult is 1 at zero and grows", function()
		expect.equal(Config.RebirthMult(0), 1)
		expect.equal(Config.RebirthMult(nil), 1)
		expect.truthy(Config.RebirthMult(5) > Config.RebirthMult(4))
	end)

	-- Config yorumu: 1.000 güç +%75, 1.000.000 güç +%150; eksi ya da nil güç çarpanı 1.
	t.test("power cash mult matches documented points", function()
		expect.near(Config.PowerCashMult(1000), 1.75, 0.001)
		expect.near(Config.PowerCashMult(1000000), 2.5, 0.001)
		expect.equal(Config.PowerCashMult(-50), 1)
		expect.equal(Config.PowerCashMult(nil), 1)
	end)

	-- Hiç rebirth yokken en az bir tezgâh açık; açık tezgâh sayısı rebirth'le azalmaz.
	t.test("benches unlock monotonically", function()
		expect.truthy(#Config.BenchesUnlockedAt(0) >= 1)
		for i = 1, 20 do
			expect.truthy(#Config.BenchesUnlockedAt(i) >= #Config.BenchesUnlockedAt(i - 1))
		end
	end)

	---------------------------------------------------------------- kozmetik, kutular
	-- Config yorumu: "Crate = kutudan çıkabilir". Kutudan çıkan her şeyin nadirliğinin o kutuda olasılığı > 0 olmalı.
	t.test("every crate cosmetic can actually drop", function()
		local bad = {}
		for id, c in pairs(Config.Cosmetics) do
			if c.Crate then
				local odds = (c.Kind == "Effect") and Config.EffectCrateOdds or Config.SkinCrateOdds
				if not odds[c.Rarity] or odds[c.Rarity] <= 0 then
					table.insert(bad, id .. "(" .. tostring(c.Rarity) .. ")")
				end
			end
		end
		table.sort(bad)
		expect.empty(bad, "crate item with zero drop chance")
	end)

	-- Kutu olasılıklarındaki nadirlikler tanımlı; her nadirliğin kopya parası var.
	t.test("crate odds and duplicate cash use valid rarities", function()
		local bad = {}
		for _, odds in ipairs({ Config.SkinCrateOdds, Config.EffectCrateOdds, Config.DuplicateCash }) do
			for r in pairs(odds) do
				if not Config.Rarities[r] then
					table.insert(bad, r)
				end
			end
		end
		for r in pairs(Config.Rarities) do
			if not Config.DuplicateCash[r] then
				table.insert(bad, "DuplicateCash." .. r)
			end
		end
		expect.empty(bad, "bad rarity ids")
	end)

	-- Gold ile satılan skinler ve ürünlerdeki kozmetikler gerçekten var.
	t.test("referenced cosmetics exist", function()
		local bad = {}
		for id in pairs(Config.SkinPrices) do
			if not Config.Cosmetics[id] then
				table.insert(bad, "SkinPrices." .. id)
			end
		end
		for id, p in pairs(Config.Products) do
			if p.Cosmetic and not Config.Cosmetics[p.Cosmetic] then
				table.insert(bad, "Products." .. id)
			end
			if p.Tank and not Config.Tanks[p.Tank] then
				table.insert(bad, "Products." .. id .. ".Tank")
			end
		end
		for id, p in pairs(Config.Premium) do
			if not Config.GamePasses[id] then
				table.insert(bad, "Premium." .. id .. " has no game pass")
			end
			if not Config.Cosmetics[p.Skin] then
				table.insert(bad, "Premium." .. id .. ".Skin")
			end
			if not Config.Cosmetics[p.Effect] then
				table.insert(bad, "Premium." .. id .. ".Effect")
			end
		end
		for _, b in ipairs(Config.Benches) do
			if b.Pass and not Config.GamePasses[b.Pass] then
				table.insert(bad, "Bench pass " .. b.Pass)
			end
		end
		expect.empty(bad, "dangling references")
	end)

	-- Robux ürünü olarak rastgele kutu satılmaz (proje kuralı: loot box yok).
	t.test("no product sells a random crate", function()
		local bad = {}
		for id, p in pairs(Config.Products) do
			if p.Kind == "crate" or string.find(id, "crate", 1, true) then
				table.insert(bad, id)
			end
		end
		expect.empty(bad, "crate sold for robux")
	end)

	---------------------------------------------------------------- ödüller
	-- Config yorumu: 4x3 ızgara (12 ödül), 120 dakika; dakikalar kesin artar.
	t.test("playtime rewards are 12, ascending, ending at 120 min", function()
		local list = Config.PlaytimeRewards
		expect.equal(#list, 12)
		for i = 2, #list do
			expect.truthy(list[i].Minutes > list[i - 1].Minutes, "minutes not ascending at " .. i)
		end
		expect.equal(list[#list].Minutes, 120)
	end)

	-- Haftalık giriş 7 gün; 7. günün kozmetiği var.
	t.test("weekly rewards are 7 days with a real day-7 cosmetic", function()
		expect.equal(#Config.WeeklyRewards, 7)
		local last = Config.WeeklyRewards[7]
		expect.truthy(last.Cosmetic and Config.Cosmetics[last.Cosmetic], "day 7 cosmetic missing")
	end)

	-- Ödül türleri, ProgressService'in tanıdığı türlerden biri.
	t.test("reward kinds are known", function()
		local known = { cash = true, power = true, boost_power = true, boost_cash = true, skin_crate = true,
			effect_crate = true, special_crate = true, bot_crate = true, weekly_special = true }
		local bad = {}
		for i, r in ipairs(Config.PlaytimeRewards) do
			if not known[r.Kind] then
				table.insert(bad, "playtime " .. i .. ":" .. tostring(r.Kind))
			end
		end
		for i, r in ipairs(Config.WeeklyRewards) do
			if not known[r.Kind] then
				table.insert(bad, "weekly " .. i .. ":" .. tostring(r.Kind))
			end
		end
		expect.empty(bad, "unknown reward kind")
	end)

	-- Ödül ölçeği 0 rebirth'te 1.
	t.test("reward scale is 1 at zero rebirths", function()
		expect.equal(Config.RewardScale(0), 1)
		expect.equal(Config.RewardScale(nil), 1)
	end)

	---------------------------------------------------------------- üs
	-- Bütün yer kaynakları (başlangıç + Gold + rebirth + en iyi premium) üst sınırı aşmaz.
	t.test("base slots never exceed the max", function()
		local bestPrem = 0
		for _, p in pairs(Config.Premium) do
			bestPrem = math.max(bestPrem, p.Slots)
		end
		local total = Config.BaseStartSlots + #Config.SlotPrices + #Config.RebirthSlots + bestPrem
		expect.truthy(total <= Config.BaseMaxSlots, "total slots " .. total .. " > max " .. Config.BaseMaxSlots)
	end)

	-- 8 arsa: 2 sıra x 4 sütun.
	t.test("plot grid is 8 plots", function()
		expect.equal(#Config.PlotRows * #Config.PlotCols, 8)
	end)
end
