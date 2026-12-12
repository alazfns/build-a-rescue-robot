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
local TrainingService = require(Services.TrainingService)
local RewardService = require(Services.RewardService)
local ShopService = require(Services.ShopService)
local RetentionService = require(Services.RetentionService)

-- Dünya: oyuncular doğmadan önce kurulur
WorldService.SetupCollision()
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
local trainingEvent = Instance.new("RemoteEvent")
trainingEvent.Name = "Training"
trainingEvent.Parent = remotes
local milestoneEvent = Instance.new("RemoteEvent")
milestoneEvent.Name = "Milestone"
milestoneEvent.Parent = remotes
local request = Instance.new("RemoteFunction")
request.Name = "Request"
request.Parent = remotes
remotes.Parent = ReplicatedStorage

local function notify(player, key, args)
	if player.Parent then
		notifyEvent:FireClient(player, key, args or {})
	end
end

local Community = require(Services.CommunityService)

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
		rareRescued = data.RareRescued,
		missionsCompleted = data.MissionsCompleted,
		owned = data.Owned,
		equipped = data.Equipped,
		unlocked = data.Unlocked,
		completed = data.Completed,
		bestTimes = data.BestTimes,
		stats = data.Stats,
		robotLevel = Config.RobotLevel(data.Stats),
		robot = Config.GetStats(data.Equipped, data.Stats),
		missionLevels = data.MissionLevels,
		gift = TrainingService.GiftInfo(player),
		daily = TrainingService.DailyInfo(player),
		workerPay = math.min(data.TotalRescued, Config.WorkerCap) * Config.WorkerCashPerRobot,
		rewards = RewardService.State(player),
		retention = RetentionService.State(player),
		passes = ShopService.PassList(player),
		catalog = ShopService.Catalog(),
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
	RetentionService.MissionEnded(player, summary and summary.reason)
	if player.Parent then
		endedEvent:FireClient(player, summary)
	end
end

TrainingService.OnChanged = pushState
TrainingService.OnNotify = notify
TrainingService.OnTraining = function(player, info)
	if player.Parent then
		trainingEvent:FireClient(player, info)
	end
end

local function rebuildRobot(player)
	local data = DataService.Get(player)
	local char = player.Character
	if data and char and char:FindFirstChild("HumanoidRootPart") then
		RobotService.Build(char, data.Equipped, data.Stats, RewardService.Look(player))
		MissionService.ApplyHubStats(player)
	end
end

TrainingService.OnLevelUp = function(player, stat)
	if stat == "Grip" then
		rebuildRobot(player)
	end
	RewardService.CheckMilestones(player)
	RetentionService.Event(player, "train")
end

-- v0.3 bağlantıları
RewardService.OnChanged = pushState
RewardService.OnNotify = notify
RewardService.OnLook = rebuildRobot
RewardService.OnMilestone = function(player, list)
	if player.Parent then
		milestoneEvent:FireClient(player, list)
	end
end
RewardService.HasPass = ShopService.HasPass
ShopService.OnChanged = pushState
ShopService.OnNotify = notify
ShopService.OnLook = rebuildRobot
ShopService.OnBattery = function(player)
	return MissionService.RefillBattery(player)
end
MissionService.ModifyStats = function(player, stats)
	stats.Range = stats.Range + RewardService.RangeBonus(player)
end
MissionService.OnRescueDelivered = function(player, count)
	Community.Deliver(player, count)
	RewardService.Progress(player, "rescue", count)
	RetentionService.Event(player, "rescue", count)
end
MissionService.OnDebrisCleared = function(player)
	RewardService.Progress(player, "debris", 1)
	RetentionService.Event(player, "debris")
end
MissionService.OnCompleted = function(player, run, elapsed)
	RewardService.Progress(player, "missions", 1)
	local stars = RewardService.AwardStars(player, run, elapsed)
	RetentionService.Event(player, "complete")
	if run.spec.level >= 2 then
		RetentionService.Event(player, "level2")
	end
	return stars
end
TrainingService.GetMult = function(player)
	return RewardService.TrainMult(player) * RetentionService.TrainMult(player) * Community.TrainingMultiplier()
end
-- oyunda tutma (RetentionService)
RetentionService.OnChanged = pushState
RetentionService.OnNotify = notify
RetentionService.OnReward = function(player, item)
	if player.Parent then
		milestoneEvent:FireClient(player, { item })
	end
end
RetentionService.GivePet = function(player, id)
	RewardService.GrantPet(player, id)
	rebuildRobot(player)
end
RetentionService.GetTotalStars = function(player)
	local d = DataService.Get(player)
	return d and RewardService.TotalStars(d) or 0
end
RetentionService.GetRobotLevel = function(player)
	local d = DataService.Get(player)
	return d and Config.RobotLevel(d.Stats) or 1
end
RetentionService.GetGiftMinutes = TrainingService.GiftMinutes
MissionService.CashMult = RetentionService.CashMult
MissionService.OnStarted = function(player)
	RetentionService.Event(player, "start")
end
TrainingService.OnTrainTick = function(player)
	RewardService.Progress(player, "train", 1)
end
TrainingService.HasAutoGift = function(player)
	return ShopService.HasPass(player, "autogift")
end
TrainingService.DailyMult = function(player)
	return ShopService.HasPass(player, "vip") and 2 or 1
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
	RetentionService.FirstPurchase(player, data)
	RetentionService.Event(player, "buy")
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

function handlers.StartMission(player, missionId, level)
	if not Security.IsShortString(missionId, 40) or type(level) ~= "number" then
		return { ok = false }
	end
	local ok, msg, args = MissionService.Start(player, missionId, level)
	return { ok = ok, msg = msg, args = args }
end

function handlers.ClaimGift(player)
	return TrainingService.ClaimGift(player)
end

function handlers.ClaimDaily(player)
	return TrainingService.ClaimDaily(player)
end

function handlers.EquipCosmetic(player, id)
	if not Security.IsShortString(id, 40) then
		return { ok = false }
	end
	return RewardService.EquipCosmetic(player, id)
end

function handlers.BuyPet(player, id)
	if not Security.IsShortString(id, 40) then
		return { ok = false }
	end
	local res = RewardService.BuyPet(player, id)
	if res.ok then
		RewardService.CheckMilestones(player)
	end
	return res
end

function handlers.TogglePet(player, id)
	if not Security.IsShortString(id, 40) then
		return { ok = false }
	end
	return RewardService.TogglePet(player, id)
end

function handlers.ClaimChest(player)
	return RewardService.ClaimChest(player)
end

function handlers.ReturnToGarage(player)
	MissionService.End(player, "returned")
	return { ok = true }
end

request.OnServerInvoke = function(player, action, arg, arg2)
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
	local ok, result = pcall(handler, player, arg, arg2)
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

	TrainingService.PlayerAdded(player)
	local profile = DataService.Load(player)
	if not profile or not player.Parent then
		return
	end
	ShopService.PlayerAdded(player)
	RetentionService.PlayerAdded(player)
	RewardService.CheckMilestones(player)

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
	TrainingService.PlayerRemoving(player)
	ShopService.PlayerRemoving(player)
	RetentionService.PlayerRemoving(player)
	DataService.Release(player)
end)

Community.Start(notify, pushState)
DataService.Start()
LeaderboardService.Start(DataService)
MissionService.Start_Loop()
TrainingService.Start()
ShopService.Start()
RetentionService.Start(function()
	return Players:GetPlayers()
end)

-- Yalnız Studio: komut satırından test kancası (canlı oyunda yok)
-- Kullanım (sunucu komut satırı): game.ServerStorage.RRDebug:Invoke("level", "rubble_run", 3)
if game:GetService("RunService"):IsStudio() then
	local dbg = Instance.new("BindableFunction")
	dbg.Name = "RRDebug"
	dbg.OnInvoke = function(cmd, a, b)
		local pl = Players:GetPlayers()[1]
		local d = pl and DataService.Get(pl)
		if not d then
			return "no player"
		end
		if cmd == "level" then
			d.MissionLevels[a] = b
		elseif cmd == "stat" then
			d.Stats[a].Level = b
			rebuildRobot(pl)
			RewardService.CheckMilestones(pl)
		elseif cmd == "cash" then
			d.Cash = d.Cash + a
		elseif cmd == "community" then
			Community.Begin()
		elseif cmd == "rare" and (a == "gold" or a == "legend") then
			return MissionService.Start(pl, "rubble_run", 1, a)
		elseif cmd == "start" then
			local ok, msg = MissionService.Start(pl, a, b)
			return tostring(ok) .. " " .. tostring(msg)
		elseif cmd == "runstat" then
			local run = MissionService.GetRun(pl)
			if run then
				run.stats[a] = b
			end
		elseif cmd == "rescued" then
			d.TotalRescued = a
		elseif cmd == "age" then
			RetentionService.DebugAge(pl, a)
		elseif cmd == "quests" then
			-- bugünkü günlük görevlerin hepsini bitirir (sandık testi)
			local q = RewardService.Quests(pl)
			for _, item in ipairs(q.list) do
				RewardService.Progress(pl, item.id, item.goal)
			end
		elseif cmd == "finish" then
			-- robotu her SOS robotunun yanına ışınlar, gerçek Rescue/Deliver kodunu çalıştırır.
			-- a = true ise robotlar ikişer teslim edilir (kapasite izin verirse)
			local run = MissionService.GetRun(pl)
			local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if not run or not hrp then
				return "no run"
			end
			for _, deb in ipairs(run.arena.debris) do
				if not deb.cleared then
					hrp.CFrame = CFrame.new(deb.position + Vector3.new(0, 3, 6))
					task.wait(0.3)
					MissionService.ClearDebris(pl, deb)
				end
			end
			for id, r in pairs(run.robots) do
				if r.state == "waiting" then
					hrp.CFrame = CFrame.new(r.body.Position + Vector3.new(0, 3, 4))
					task.wait(0.3)
					MissionService.Rescue(pl, id)
					if #run.carrying >= run.stats.Capacity or not a then
						hrp.CFrame = CFrame.new(run.arena.padCenter + Vector3.new(0, 3, 0))
						task.wait(0.3)
						MissionService.Deliver(pl)
					end
				end
			end
			if #run.carrying > 0 then
				hrp.CFrame = CFrame.new(run.arena.padCenter + Vector3.new(0, 3, 0))
				task.wait(0.3)
				MissionService.Deliver(pl)
			end
		end
		pushState(pl)
		return "ok"
	end
	dbg.Parent = game:GetService("ServerStorage")
end

print("[Build a Rescue Robot] v" .. Config.Version .. " sunucu hazır")
