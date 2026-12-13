local Config = require(script.Parent.Config)
local R = {Order=Config.RarityOrder, BotOrder=Config.BotOrder, Tiers={}, Bots={}, ArchiveInterval=500}
local weights = {500,260,140,68,24,6,2}
local gold = {60,72,90,120,180,270,420}
local cents = {2,3,5,8,12,16,20}
local total = 0
for i, key in ipairs(R.Order) do
	total = total + weights[i]
	R.Tiers[key] = {Weight=weights[i], Upper=total, Gold=gold[i], IncomeCents=cents[i], Points=2^(i-1), Ids={}}
end
assert(total == 1000)
for _, id in ipairs(R.BotOrder) do
	local bot = Config.Bots[id]
	R.Bots[id] = {Planet="mars", Rarity=bot.Rarity, Shape=bot.Shape, Color=bot.Color, Name=bot.Name}
	table.insert(R.Tiers[bot.Rarity].Ids, id)
end

function R.TierAt(ticket)
	assert(ticket >= 1 and ticket <= 1000 and ticket == math.floor(ticket))
	for _, key in ipairs(R.Order) do
		if ticket <= R.Tiers[key].Upper then return key end
	end
end

local function missing(key, album)
	local result = {}
	for _, id in ipairs(R.Tiers[key].Ids) do
		if not album[id] then table.insert(result, id) end
	end
	return result
end

function R.Pick(key, album, rng)
	local candidates = missing(key, album)
	if #candidates == 0 then candidates = R.Tiers[key].Ids end
	return candidates[rng:NextInteger(1,#candidates)]
end

-- Çizim yalnız kitap kaydıdır. Çağıran kurtarmayı tek işlemde sayar.
function R.ArchiveId(count, album)
	if count <= 0 or count % R.ArchiveInterval ~= 0 then return nil end
	for i = #R.Order, 1, -1 do
		local id = missing(R.Order[i], album)[1]
		if id then return id end
	end
	return nil
end

return R
