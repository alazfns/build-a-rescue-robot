-- Security: istek hız sınırı ve istemci verisi doğrulama.
-- İstemciden gelen her şey güvenilmez kabul edilir.

local Security = {}

local lastRequest = {} -- [player] = { [action] = os.clock() }
local strikes = {}     -- [player] = şüpheli işlem sayısı (yalnız kayıt, ceza yok)

function Security.Allow(player, action, interval)
	local now = os.clock()
	local byPlayer = lastRequest[player]
	if not byPlayer then
		byPlayer = {}
		lastRequest[player] = byPlayer
	end
	local last = byPlayer[action]
	if last and now - last < interval then
		return false
	end
	byPlayer[action] = now
	return true
end

function Security.IsShortString(v, maxLen)
	return type(v) == "string" and #v > 0 and #v <= (maxLen or 64)
end

function Security.IsFiniteInt(value, min, max)
	return type(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value == math.floor(value)
		and value >= min
		and value <= max
end

function Security.IsValidVisitUserId(value, isStudio)
	if value == nil then
		return true
	end
	if isStudio and Security.IsFiniteInt(value, -1000, -1) then
		return true
	end
	return Security.IsFiniteInt(value, 1, 2 ^ 53)
end

function Security.Flag(player, reason)
	strikes[player] = (strikes[player] or 0) + 1
	if strikes[player] <= 5 or strikes[player] % 20 == 0 then
		warn(string.format("[Security] %s (%d): %s", player.Name, player.UserId, reason))
	end
end

function Security.Cleanup(player)
	lastRequest[player] = nil
	strikes[player] = nil
end

return Security
