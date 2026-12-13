local E = require(script.Parent.EconomyConfig)
local P = { Order = {"mars","moon","frost","ember","spores","factory","orbit","prism","void","galaxy"}, ById = {} }
local base, growth = {40,70,110}, {5,10,15}

for index, id in ipairs(P.Order) do
	local w = index - 1
	local planet = {Id=id, Index=index, Stages={}, NextId=P.Order[index+1]}
	local total = 0
	for stage = 1, 3 do
		local count = base[stage] + growth[stage] * w
		local r = 3 * w + stage - 1
		planet.Stages[stage] = {Rebirths=r, Rescues=count, Price=E.Payout(36 * count, r), Markers=stage}
		total = total + count
	end
	if planet.NextId then
		planet.LaunchPrice = E.Payout(10 * total, 3 * index)
	end
	P.ById[id] = planet
end

-- Beklenen R isteğin ait olduğu aşamayı sabitler. Ödeme ve sıfırlama sunucuya ait.
function P.Quote(id, currentR, expectedR, points, cash, markers, trialPassed)
	local planet = P.ById[id]
	if not planet or currentR ~= expectedR or not trialPassed then return nil end
	local row = planet.Stages[currentR - (planet.Index - 1) * 3 + 1]
	if row and points >= row.Rescues and cash >= row.Price and markers >= row.Markers then
		return row.Price
	end
	return nil
end

return P
