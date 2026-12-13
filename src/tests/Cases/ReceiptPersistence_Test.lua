-- Kayıt ve Robux fişi aynı profil yazımında tamamlanır.
return function(t)
	local services = game:GetService("ServerScriptService").Server.Services
	local dataModule = services.DataService:Clone()
	local shopModule = services.ShopService:Clone()
	dataModule.Parent = script
	shopModule.Parent = script
	local DataService = require(dataModule)
	local ShopService = require(shopModule)
	local expect = t.expect
	local decision = Enum.ProductPurchaseDecision

	local function mockStore()
		local store = { calls = 0, value = {} }
		function store:UpdateAsync(_, transform)
			self.calls = self.calls + 1
			if self.unavailable then
				error("mock store unavailable")
			end
			local updated = transform(table.clone(self.value))
			if self.conflict then
				-- İlk callback yazmayı hazırlar, son callback yabancı kilide takılır.
				updated = transform(self.conflict)
			end
			if updated then
				self.value = updated
			end
			return updated
		end
		return store
	end

	local function foreignProfile()
		return { Lock = { JobId = game.JobId .. "_other", Time = math.huge } }
	end

	local function mockMarketplace(player)
		local marketplace = { PromptGamePassPurchaseFinished = { Connect = function() end } }
		local players = { GetPlayerByUserId = function() return player end }
		local products = { cash = { Id = 1, Kind = "cash", Cash = 10, Name = { en = "Test cash" } } }
		ShopService.Start(marketplace, players, products)
		return marketplace
	end

	-- İptal son callback'te gelse de kayıt tamamlanmaz, tekrar ve pano yazımı yapılmaz.
	t.test("foreign lock cancels save without retrying or writing boards", function()
		local player = { UserId = 1, Name = "Test", Parent = true }
		local store = mockStore()
		local boardWrites = 0
		local boards = { cash = { SetAsync = function() boardWrites = boardWrites + 1 end } }
		DataService.Load(player, store, boards)
		store.conflict = foreignProfile()

		expect.equal(DataService.Save(player, false), false)
		expect.equal(store.calls, 2) -- yükleme ve tek kayıt denemesi
		expect.equal(boardWrites, 0)
		expect.equal(store.value.Data, nil)
	end)

	-- Başarısız kayıt eski fişleri ve bakiyeyi korur. Yeniden teslim ürünü bir kez verir.
	t.test("failed receipt save defers the purchase and a retry grants it once", function()
		local player = { UserId = 2, Name = "Test", Parent = true }
		local store = mockStore()
		local data = DataService.Load(player, store, {}).data
		for i = 1, 50 do
			data.Receipts[i] = "old_" .. i
		end
		local cash = data.Cash
		local marketplace = mockMarketplace(player)
		local receipt = { PlayerId = 2, ProductId = 1, PurchaseId = "test_receipt" }
		store.conflict = foreignProfile()

		expect.equal(marketplace.ProcessReceipt(receipt), decision.NotProcessedYet)
		expect.equal(data.Cash, cash)
		expect.equal(#data.Receipts, 50)
		expect.equal(data.Receipts[1], "old_1")
		expect.equal(data.Receipts[50], "old_50")

		store.conflict = nil
		expect.equal(DataService.CanSave(player), false)
		store.value.Lock = nil
		store.value.Data = data
		data = DataService.Load(player, store, {}).data
		expect.equal(marketplace.ProcessReceipt(receipt), decision.PurchaseGranted)
		expect.equal(marketplace.ProcessReceipt(receipt), decision.PurchaseGranted)
		expect.equal(data.Cash, cash + 10)
		expect.equal(store.value.Data.Cash, cash + 10)
		expect.equal(store.value.Data.Receipts[51], "test_receipt")
		expect.equal(store.calls, 4) -- iki yükleme ve iki yazma
	end)

	-- Studio'da kayıt kapalıysa teslim ertelenir.
	t.test("T18 disabled saving hides catalog and defers receipt", function()
		local player = { UserId = 3, Name = "Test", Parent = true }
		local store = mockStore()
		store.unavailable = true
		local data = DataService.Load(player, store, {}).data
		local cash = data.Cash
		local marketplace = mockMarketplace(player)

		expect.equal(marketplace.ProcessReceipt({ PlayerId = 3, ProductId = 1, PurchaseId = "studio_receipt" }), decision.NotProcessedYet)
		expect.equal(data.Cash, cash)
		expect.equal(#data.Receipts, 0)
		expect.equal(#ShopService.Catalog(player).products, 0)
		expect.equal(store.calls, 1) -- yalnız başarısız yükleme
	end)

	t.test("T19 oldest receipt survives 51 later grants and reload", function()
		local player = { UserId = 4, Name = "Test", Parent = true }
		local store = mockStore()
		local cash = DataService.Load(player, store, {}).data.Cash
		local market = mockMarketplace(player)
		for n = 1, 52 do
			expect.equal(market.ProcessReceipt({PlayerId = 4, ProductId = 1, PurchaseId = "id"..n}), decision.PurchaseGranted)
		end
		DataService.Release(player)
		local data = DataService.Load(player, store, {}).data
		expect.equal(market.ProcessReceipt({PlayerId = 4, ProductId = 1, PurchaseId = "id1"}), decision.PurchaseGranted)
		expect.equal(data.Cash, cash + 520)
		expect.equal(#data.Receipts, 52)
	end)

	t.test("T20 legacy saves load and stale sessions cannot write after takeover", function()
		local a = { UserId = 5, Name = "A", Parent = true }
		local b = { UserId = 5, Name = "B", Parent = true }
		local store = mockStore()
		store.value.Data = { Cash = 99, Version = 5 }
		expect.equal(DataService.Load(a, store, {}).data.Cash, 99)
		store.value.Lock.Time = 0
		DataService.Load(b, store, {}).data.Cash = 333
		expect.equal(DataService.Save(b, true), true)
		expect.equal(DataService.Save(a, false), false)
		expect.equal(store.value.Data.Cash, 333)
		expect.equal(store.value.Revision, 1)
	end)

	t.test("T20 unexpected revision or unverified return disables writes", function()
		for _, mode in ipairs({"stale", "unverified"}) do
			local player = { UserId = 6, Name = "Test", Parent = true }
			local store = mockStore()
			DataService.Load(player, store, {})
			if mode == "stale" then
				store.value.Revision = 3
			else
				local update = store.UpdateAsync
				function store:UpdateAsync(key, transform)
					update(self, key, transform)
					return {}
				end
			end
			expect.equal(DataService.Save(player, false), false)
			expect.equal(DataService.CanSave(player), false)
		end
	end)

	t.test("T30 response loss after commit retries the same receipt once", function()
		local player = { UserId = 7, Name = "Test", Parent = true }
		local store = mockStore()
		local data = DataService.Load(player, store, {}).data
		local cash = data.Cash
		local update = store.UpdateAsync
		function store:UpdateAsync(key, transform)
			local value = update(self, key, transform)
			if self.calls == 2 then error("mock response lost") end
			return value
		end
		local market = mockMarketplace(player)
		expect.equal(market.ProcessReceipt({PlayerId = 7, ProductId = 1, PurchaseId = "lost"}), decision.PurchaseGranted)
		expect.equal(store.calls, 3)
		expect.equal(store.value.Revision, 1)
		expect.equal(data.Cash, cash + 10)
		expect.equal(store.value.Data.Cash, cash + 10)
	end)

	t.test("T30 eight profiles handle 30 simulated minutes and final release", function()
		for i = 1, 8 do
			local player = { UserId = 100+i, Name = "Load", Parent = true }
			local store = mockStore()
			local data = DataService.Load(player, store, {}).data
			for n = 1, 60 do
				data.TotalRescued = n
				expect.equal(DataService.Save(player, false), true)
			end
			DataService.Release(player)
			expect.equal(store.value.Data.TotalRescued, 60)
			expect.equal(store.value.Revision, 61)
			expect.equal(store.value.Lock, nil)
		end
	end)

	shopModule:Destroy()
	dataModule:Destroy()
end
