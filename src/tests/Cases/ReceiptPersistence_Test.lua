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
		expect.equal(marketplace.ProcessReceipt(receipt), decision.PurchaseGranted)
		expect.equal(marketplace.ProcessReceipt(receipt), decision.PurchaseGranted)
		expect.equal(data.Cash, cash + 10)
		expect.equal(store.value.Data.Cash, cash + 10)
		expect.equal(store.value.Data.Receipts[50], "test_receipt")
		expect.equal(store.calls, 3) -- yükleme, başarısız kayıt, başarılı kayıt
	end)

	-- Studio'da kayıt kapalıysa ürün ve fiş oturumda tutulur.
	t.test("disabled saving still grants the receipt in memory", function()
		local player = { UserId = 3, Name = "Test", Parent = true }
		local store = mockStore()
		store.unavailable = true
		local data = DataService.Load(player, store, {}).data
		local cash = data.Cash
		local marketplace = mockMarketplace(player)

		expect.equal(marketplace.ProcessReceipt({ PlayerId = 3, ProductId = 1, PurchaseId = "studio_receipt" }), decision.PurchaseGranted)
		expect.equal(data.Cash, cash + 10)
		expect.equal(data.Receipts[1], "studio_receipt")
		expect.equal(store.calls, 1) -- yalnız başarısız yükleme
	end)

	shopModule:Destroy()
	dataModule:Destroy()
end
