-- Main (sunucu): servisleri başlatır, remote'ları kurar, istekleri doğrular.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Services = script.Parent:WaitForChild("Services")
local DataService = require(Services.DataService)
local WorldService = require(Services.WorldService)
local RobotService = require(Services.RobotService)
local MissionService = require(Services.MissionService)
local LeaderboardService = require(Services.LeaderboardService)
local Security = require(Services.Security)

-- Dünya: oyuncular doğmadan önce kurulur
WorldService.SetupLighting()
WorldService.BuildHub()

-- Remote'lar
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local stateEvent = Instance.new("RemoteEvent")
stateEvent.Name = "State"
stateEvent.Parent = remotes
local notifyEvent = Instance.new("RemoteEvent")
notifyEvent.Name = "Notify"
notifyEvent.Parent = remotes
local endedEvent = Instance.new("RemoteEvent")
endedEvent.Name = "MissionEnded"
endedEvent.Parent = remotes
local request = Instance.new("RemoteFunction")
request.Name = "Request"
request.Parent = remotes
remotes.Parent = ReplicatedStorage

local function notify(player, key, args)
	if player.Parent then
		notifyEvent:FireClient(player, key, args or {})
	end
end

local function buildState(player)
	local data = DataService.Get(player)
	if not data then
		return nil
	end
	return {
		cash = data.Cash,
		xp = data.Xp,
		level = Config.LevelFromXp(data.Xp),
		totalRescued = data.TotalRescued,
		missionsCompleted = data.MissionsCompleted,
		owned = data.Owned,
		equipped = data.Equipped,
		unlocked = data.Unlocked,
		completed = data.Completed,
		bestTimes = data.BestTimes,
		saveEnabled = DataService.CanSave(player),
		run = MissionService.Summary(player),
	}
end

local function pushState(player)
	if not player.Parent then
		return
	end
	local state = buildState(player)
	if not state then
		return
	end
	stateEvent:FireClient(player, state)
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Cash.Value = state.cash
		ls.Rescued.Value = state.totalRescued
	end
end

MissionService.OnChanged = pushState
MissionService.OnNotify = notify
MissionService.OnEnded = function(player, summary)
	if player.Parent then
		endedEvent:FireClient(player, summary)
	end
end

local function rebuildRobot(player)
	local data = DataService.Get(player)
	local char = player.Character
	if data and char and char:FindFirstChild("HumanoidRootPart") then
		RobotService.Build(char, data.Equipped)
		MissionService.ApplyHubSpeed(player)
	end
end

local function onCharacter(player, char)
	local hum = char:WaitForChild("Humanoid", 10)
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not hrp then
		return
	end
	RobotService.SetupHumanoid(hum)
	RobotService.HideCharacter(char)
	rebuildRobot(player)
end

-- İstek işleyicileri: her biri {ok, msg, args} döner
local handlers = {}

function handlers.GetState(player)
	return { ok = true, state = buildState(player) }
end

function handlers.GetLeaderboard(player)
	local board = LeaderboardService.Get()
	return { ok = true, board = { global = board.global, entries = board.entries } }
end

function handlers.Buy(player, partId)
	if not Security.IsShortString(partId, 40) then
		return { ok = false }
	end
	local part = Config.Parts[partId]
	if not part then
		Security.Flag(player, "bilinmeyen parça: " .. partId)
		return { ok = false }
	end
	local data = DataService.Get(player)
	if not data then
		return { ok = false }
	end
	if data.Owned[partId] then
		return { ok = false, msg = "already_owned" }
	end
	if data.Cash < part.Price then
		return { ok = false, msg = "not_enough_cash" }
	end
	data.Cash = data.Cash - part.Price
	data.Owned[partId] = true
	pushState(player)
	return { ok = true, msg = "bought", args = { part.Name } }
end

function handlers.Equip(player, partId)
	if not Security.IsShortString(partId, 40) then
		return { ok = false }
	end
	local part = Config.Parts[partId]
	local data = DataService.Get(player)
	if not part or not data then
		return { ok = false }
	end
	if not data.Owned[partId] then
		return { ok = false, msg = "not_owned" }
	end
	if MissionService.GetRun(player) then
		return { ok = false, msg = "cant_in_mission" }
	end
	data.Equipped[part.Slot] = partId
	rebuildRobot(player)
	pushState(player)
	return { ok = true, msg = "equipped_toast", args = { part.Name } }
end

function handlers.StartMission(player, missionId)
	if not Security.IsShortString(missionId, 40) then
		return { ok = false }
	end
	local ok, msg, args = MissionService.Start(player, missionId)
	return { ok = ok, msg = msg, args = args }
end

function handlers.ReturnToGarage(player)
	MissionService.End(player, "returned")
	return { ok = true }
end

request.OnServerInvoke = function(player, action, arg)
	if not Security.IsShortString(action, 32) then
		return { ok = false }
	end
	local handler = handlers[action]
	if not handler then
		Security.Flag(player, "bilinmeyen istek: " .. action)
		return { ok = false }
	end
	if not Security.Allow(player, action, (action == "GetLeaderboard") and 2 or Config.RequestInterval) then
		return { ok = false, msg = "slow_down" }
	end
	if not DataService.Get(player) then
		return { ok = false, msg = "loading" }
	end
	local ok, result = pcall(handler, player, arg)
	if not ok then
		warn("[Request] " .. action .. " hatası: " .. tostring(result))
		return { ok = false }
	end
	return result
end

local function onPlayerAdded(player)
	player.CameraMinZoomDistance = 14
	player.CameraMaxZoomDistance = 60

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Parent = ls
	local rescued = Instance.new("IntValue")
	rescued.Name = "Rescued"
	rescued.Parent = ls
	ls.Parent = player

	local profile = DataService.Load(player)
	if not profile or not player.Parent then
		return
	end

	player.CharacterAdded:Connect(function(char)
		onCharacter(player, char)
	end)
	player.CharacterAppearanceLoaded:Connect(function()
		-- boy/ölçek değişince robotu zemine yeniden oturt
		rebuildRobot(player)
	end)
	if player.Character then
		task.spawn(onCharacter, player, player.Character)
	end
	pushState(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

Players.PlayerRemoving:Connect(function(player)
	Security.Cleanup(player)
	DataService.Release(player)
end)

DataService.Start()
LeaderboardService.Start(DataService)
MissionService.Start_Loop()

print("[Build a Rescue Robot] v" .. Config.Version .. " sunucu hazır")
