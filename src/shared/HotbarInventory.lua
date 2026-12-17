-- Yuva sırası ve sayfalama, arayüzden bağımsızdır.
local Config = require(script.Parent.Config)
local Inventory = {}
Inventory.__index = Inventory
Inventory.PageSize = 5

local function sortKey(name, lang)
	if lang == "tr" then
		-- Lua'nın lower işlevi Türkçe büyük harfleri dönüştürmez.
		name = name:gsub("İ","i"):gsub("I","ı"):lower()
		return (name:gsub("ç","c~"):gsub("ğ","g~"):gsub("ı","h~"):gsub("ö","o~"):gsub("ş","s~"):gsub("ü","u~"))
	end
	return name:lower()
end

function Inventory.new(lang)
	local order, keys = table.clone(Config.BotOrder), {}
	for _,id in ipairs(order) do
		keys[id] = sortKey(Config.Bots[id].Name[lang], lang)
	end
	table.sort(order, function(a,b)
		local ra = Config.Rarities[Config.Bots[a].Rarity].Order
		local rb = Config.Rarities[Config.Bots[b].Rarity].Order
		if ra ~= rb then return ra > rb end
		if keys[a] == keys[b] then return a < b end
		return keys[a] < keys[b]
	end)
	return setmetatable({order=order, entries={}, counts={}, page=1, pages=0}, Inventory)
end

function Inventory:at(slot)
	if slot < 1 or slot > self.PageSize then return nil end
	return self.entries[(self.page-1)*self.PageSize + slot]
end

function Inventory:selectSlot(slot)
	local id = self:at(slot)
	if not id then return end
	if self.selected == id then self.selected = nil else self.selected = id end
end

function Inventory:turn(delta)
	local target = self.page + delta
	if target < 1 or target > self.pages then return false end
	self.page = target
	return true
end

function Inventory:update(bots, placed, pickup)
	local oldIndex = self.selected and table.find(self.entries, self.selected)
	local follow = oldIndex and math.ceil(oldIndex/self.PageSize) == self.page
	self.counts = table.clone(bots or {})
	for _,id in pairs(placed or {}) do
		self.counts[id] = (self.counts[id] or 0) - 1
	end
	self.entries = {}
	for _,id in ipairs(self.order) do
		if (self.counts[id] or 0) > 0 then table.insert(self.entries,id) end
	end
	self.pages = math.ceil(#self.entries/self.PageSize)
	self.page = math.min(self.page, math.max(1,self.pages))
	if pickup then self.selected = pickup end
	local index = self.selected and table.find(self.entries,self.selected)
	if not index then
		self.selected = nil
	elseif pickup or follow then
		self.page = math.ceil(index/self.PageSize)
	end
end

return Inventory
