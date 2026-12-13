-- ShopService: Robux gamepass'leri ve Developer Product'lar.
-- Config.GamePasses / Config.Products içindeki Id 0 ise ürün kapalıdır (mağazada görünmez).
-- Gerçek ID'ler Creator Dashboard'da ürün açıldıktan sonra Config'e yazılır; burada uydurma ID yok.
-- ProcessReceipt: aynı fiş iki kez işlenmez (oyuncu kaydındaki Receipts listesi).
-- Robux ile rastgele ödül satılmaz.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)

local ShopService = {}
ShopService.OnChanged = function() end
ShopService.OnNotify = function() end
ShopService.OnLook = function() end
ShopService.OnBattery = function() end -- (player) -> true/false; görevde batarya doldurur

local passCache = {} -- [player] = { key = true }
local processingPurchase = {} -- [player] = true

local function passKeyById(id)
	for key, p in pairs(Config.GamePasses) do
		if p.Id ~= 0 and p.Id == id then
			return key
		end
	end
	return nil
end

local function productById(id, products)
	for key, p in pairs(products) do
		if p.Id ~= 0 and p.Id == id then
			return key, p
		end
	end
	return nil
end

function ShopService.HasPass(player, key)
	local c = passCache[player]
	return c ~= nil and c[key] == true
end

function ShopService.PassList(player)
	local out = {}
	for key in pairs(Config.GamePasses) do
		out[key] = ShopService.HasPass(player, key)
	end
	return out
end

-- İstemcinin göstereceği, açık (Id > 0) ürünler
function ShopService.Catalog(player)
	if not DataService.CanSave(player) then return { passes = {}, products = {} } end
	local passes, products = {}, {}
	for key, p in pairs(Config.GamePasses) do
		if p.Id ~= 0 then
			table.insert(passes, key)
		end
	end
	for key, p in pairs(Config.Products) do
		if p.Id ~= 0 then
			table.insert(products, key)
		end
	end
	return { passes = passes, products = products }
end

ShopService.OnPass = function() end -- (player, key) VIP/MVP ayrıcalıklarını uygula (ProgressService)
ShopService.OnTank = function() end -- (player, tankId) Robux tankı

local function applyPass(player, key)
	local data = DataService.Get(player)
	if (key == "vip" or key == "mvp") and data then
		data.Titles.vip = true
		data.Cosmetics.Owned.paint_gold = true
	end
	ShopService.OnPass(player, key)
end

function ShopService.PlayerAdded(player)
	passCache[player] = {}
	for key, p in pairs(Config.GamePasses) do
		if p.Id ~= 0 then
			local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, p.Id)
			if ok and owns then
				passCache[player][key] = true
				applyPass(player, key)
			end
		end
	end
end

-- Yalnız Studio testi: pass sahipliğini taklit eder (canlı oyunda çağrılmaz, RRDebug üzerinden)
function ShopService.DebugGrant(player, key)
	if game:GetService("RunService"):IsStudio() and Config.GamePasses[key] and passCache[player] then
		passCache[player][key] = true
		applyPass(player, key)
	end
end

function ShopService.PlayerRemoving(player)
	passCache[player] = nil
end

local function grantProduct(data, product, purchaseTime)
	if product.Kind == "cash" then
		data.Cash = data.Cash + product.Cash
	elseif product.Kind == "boost" then
		data.BoostUntil = math.max(data.BoostUntil, purchaseTime) + product.Minutes * 60
	elseif product.Kind == "cosmetic" then
		data.Cosmetics.Owned[product.Cosmetic] = true
	elseif product.Kind == "tank" and Config.Tanks[product.Tank] then
		data.Tanks.Owned[product.Tank] = true
	end
end

function ShopService.Start(marketplace, players, products)
	marketplace = marketplace or MarketplaceService
	players = players or Players
	products = products or Config.Products
	marketplace.ProcessReceipt = function(info)
		local player = players:GetPlayerByUserId(info.PlayerId)
		while player and processingPurchase[player] do
			task.wait()
		end
		local data = player and DataService.Get(player)
		if not data or not DataService.CanSave(player) then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		if not info.PurchaseId or info.PurchaseId == "" then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local receiptId = tostring(info.PurchaseId)
		if table.find(data.Receipts, receiptId) then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		local key, product = productById(info.ProductId, products)
		if not product then
			warn("[Shop] bilinmeyen ürün " .. tostring(info.ProductId))
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local purchaseTime = os.time()
		local function applyPurchase(target)
			grantProduct(target, product, purchaseTime)
			table.insert(target.Receipts, receiptId)
		end
		-- Yazma başarısız olursa fiş ve ödül kayıt kopyasında kalır, Roblox tekrar dener.
		processingPurchase[player] = true
		local ok, saved = pcall(DataService.Save, player, false, applyPurchase)
		processingPurchase[player] = nil
		if not ok or not saved then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		if product.Kind == "tank" then
			ShopService.OnTank(player, product.Tank)
		elseif product.Kind == "battery" then
			-- görevde değilse para iadesi yok; o yüzden istemci yalnız görevdeyken gösterir
			ShopService.OnBattery(player)
		end
		ShopService.OnNotify(player, "purchase_ok", { product.Name.en })
		ShopService.OnLook(player)
		ShopService.OnChanged(player)
		print("[Shop] " .. player.Name .. " aldı: " .. key)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	marketplace.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		local key = passKeyById(passId)
		if key and passCache[player] then
			passCache[player][key] = true
			applyPass(player, key)
			ShopService.OnNotify(player, "purchase_ok", { Config.GamePasses[key].Name.en })
			ShopService.OnLook(player)
			ShopService.OnChanged(player)
		end
	end)
end

return ShopService
