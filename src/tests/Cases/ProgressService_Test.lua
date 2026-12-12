-- ProgressService_Test: robot zarı (RollBot). Tohumlu Random ile tekrarlanabilir.
-- Sözleşme (ProgressService yorumu): nadirlik Config.Rarities olasılıklarıyla seçilir, minRarity altı elenir.
return function(t)
	local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
	local ProgressService = require(game:GetService("ServerScriptService").Server.Services.ProgressService)
	local expect = t.expect
	local N = 20000

	-- Zorlanan nadirlik aynen döner ve robot o nadirlikten olur.
	t.test("forced rarity is respected", function()
		local r = Random.new(1)
		for _, rar in ipairs(Config.RarityOrder) do
			local id, got = ProgressService.RollBot(r, rar)
			expect.equal(got, rar)
			expect.equal(Config.Bots[id].Rarity, rar)
		end
	end)

	-- Kutu alt sınırı (rare) altında robot hiç çıkmaz.
	t.test("min rarity filters lower tiers", function()
		local r = Random.new(2)
		local minOrder = Config.Rarities[Config.BotCrateMinRarity].Order
		for _ = 1, 3000 do
			local id, got = ProgressService.RollBot(r, nil, Config.BotCrateMinRarity)
			expect.truthy(Config.Rarities[got].Order >= minOrder, "got " .. got)
			expect.equal(Config.Bots[id].Rarity, got)
		end
	end)

	-- 20.000 zarda Sıradan oranı Chance'e yakın (±%2), Gizli çok seyrek.
	t.test("distribution follows Chance", function()
		local r = Random.new(3)
		local count = {}
		for _ = 1, N do
			local _, got = ProgressService.RollBot(r)
			count[got] = (count[got] or 0) + 1
		end
		expect.near((count.common or 0) / N, Config.Rarities.common.Chance, 0.02)
		expect.near((count.rare or 0) / N, Config.Rarities.rare.Chance, 0.02)
		expect.truthy((count.secret or 0) / N < 0.003, "secret too common: " .. tostring(count.secret))
	end)
end
