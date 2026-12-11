-- LeaderboardService: en çok robot kurtaranlar.
-- OrderedDataStore okunamazsa sunucu içi listeye düşer ve bunu açıkça belirtir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local LeaderboardService = {}

local DataService
local cache = { global = false, entries = {}, updated = 0 }
local nameCache = {}

local function nameFor(userId)
	if nameCache[userId] then
		return nameCache[userId]
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and name then
		nameCache[userId] = name
		return name
	end
	return "Player " .. tostring(userId)
end

local function serverEntries()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local data = DataService.Get(player)
		if data then
			table.insert(list, { name = player.Name, value = data.TotalRescued })
		end
	end
	table.sort(list, function(a, b)
		return a.value > b.value
	end)
	return list
end

function LeaderboardService.Refresh()
	local store = DataService.GetOrderedStore()
	local ok, page = false, nil
	if store then
		ok, page = pcall(function()
			return store:GetSortedAsync(false, 10):GetCurrentPage()
		end)
	end
	if ok and type(page) == "table" then
		local entries = {}
		for rank, item in ipairs(page) do
			local userId = tonumber(item.key)
			entries[rank] = {
				name = userId and nameFor(userId) or tostring(item.key),
				value = tonumber(item.value) or 0,
			}
		end
		cache = { global = true, entries = entries, updated = os.time() }
	else
		cache = { global = false, entries = serverEntries(), updated = os.time() }
	end
end

function LeaderboardService.Get()
	if not cache.global then
		-- sunucu içi liste her istekte tazelenir, ucuz
		cache.entries = serverEntries()
	end
	return cache
end

function LeaderboardService.Start(dataService)
	DataService = dataService
	task.spawn(function()
		while true do
			LeaderboardService.Refresh()
			task.wait(Config.LeaderboardRefresh)
		end
	end)
end

return LeaderboardService
