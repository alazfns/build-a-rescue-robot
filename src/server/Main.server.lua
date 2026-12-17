-- Main (sunucu): servisleri başlatır, remote'ları kurar, istekleri doğrular.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Services = script.Parent:WaitForChild("Services")
local ReleaseFlags = require(Services.ReleaseFlags)
ReleaseFlags.Configure(Config.ReleaseFlags)

local DataService = require(Services.DataService)
local WorldService = require(Services.WorldService)
local RobotService = require(Services.RobotService)
local MissionService = require(Services.MissionService)
local MoveZoneService = require(Services.MoveZoneService)
local LeaderboardService = require(Services.LeaderboardService)
local Security = require(Services.Security)
local TrainingService = require(Services.TrainingService)
local RewardService = require(Services.RewardService)
local ShopService = require(Services.ShopService)
local RetentionService = require(Services.RetentionService)
local ProgressService = require(Services.ProgressService)
local BaseService = require(Services.BaseService)

-- Dünya: oyuncular doğmadan önce kurulur
WorldService.SetupCollision()
-- Işık ve atmosfer default.project.json üzerinden iki derlemeye de eklenir.
WorldService.BuildHub()
BaseService.Build()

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
		robot = Config.GetStats(data.Equipped, data.Stats, data.Tanks.Equipped),
		missionLevels = data.MissionLevels,
		major = ProgressService.State(player),
		rewards = RewardService.State(player),
		retention = RetentionService.State(player),
		passes = ShopService.PassList(player),
		catalog = ShopService.Catalog(player),
		saveEnabled = DataService.CanSave(player),
		run = MissionService.Summary(player),
		boarded = MissionService.Boarded(player),
		selectedMission = MissionService.HasSelection(player),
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
		if ls:FindFirstChild("Rebirths") and state.major then
			ls.Rebirths.Value = state.major.rebirths
		end
	end
end

DataService.OnSaveDisabled = pushState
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
local function rebuildRobot(player)
	local data = DataService.Get(player)
	local char = player.Character
	if not data or not char then return end
	local look = RewardService.Look(player)
	if char:GetAttribute("Driving") and char:FindFirstChild("HumanoidRootPart") then
		RobotService.Build(char, data.Equipped, data.Stats, look)
		MissionService.ApplyHubStats(player)
	elseif not char:GetAttribute("Driving") then
		BaseService.ParkVehicle(player, look)
	end
end

MissionService.BuildVehicle = rebuildRobot

TrainingService.OnLevelUp = function(player, stat)
	if stat == "Grip" and not MissionService.GetRun(player) then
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
local keyRoll = Random.new()
MissionService.OnDig = function(player)
	local data = DataService.Get(player)
	if not data then return end
	RewardService.Progress(player,"dig",1)
	RetentionService.Event(player,"dig")
	if keyRoll:NextInteger(1,200) == 1 then
		data.MarsKeys = data.MarsKeys + 1
		player:SetAttribute("MarsKeys",data.MarsKeys)
		notify(player,"key_found",{data.MarsKeys})
	end
end
MissionService.OnRescueDelivered = function(player, count)
	local data = DataService.Get(player)
	if data then
		local tank = Config.Tanks[data.Tanks.Equipped] or Config.Tanks.starter
		data.Power = data.Power + math.floor(count * 25 * tank.PowerMult * Config.RebirthMult(data.Rebirths))
	end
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
RetentionService.GetGiftMinutes = ProgressService.ClaimedMinutes
-- Görev Gold'u: ısınma/seri/acil çağrı × VIP/MVP × x2 Gold boost × güç bonusu
MissionService.CashMult = function(player)
	local mult, info = RetentionService.CashMult(player)
	return mult * ProgressService.MissionMult(player), info
end
MissionService.OnStarted = function(player)
	RetentionService.Event(player, "start")
end
TrainingService.OnTrainTick = function(player)
	RewardService.Progress(player, "train", 1)
end

-- v2.0 bağlantıları
ProgressService.OnChanged = pushState
ProgressService.OnNotify = notify
ProgressService.OnLook = rebuildRobot
ProgressService.HasPass = ShopService.HasPass
ProgressService.InMission = function(player)
	return MissionService.GetRun(player) ~= nil
end
ProgressService.OnActive = function(player)
	RetentionService.ActiveSecond(player)
	BaseService.Accrue(player)
	TrainingService.Drive(player)
end
ProgressService.BaseState = BaseService.State
BaseService.OnChanged = pushState
BaseService.OnNotify = notify
BaseService.GoldMult = ProgressService.GoldMult
BaseService.Teleport = function(player, cf)
	if not MissionService.GetRun(player) then
		MissionService.Teleport(player, cf)
	end
end
ShopService.OnPass = function(player)
	ProgressService.ApplyPremium(player)
	BaseService.Refresh(player)
end
ShopService.OnTank = ProgressService.GrantTank

local function onCharacter(player, char)
	local hum = char:WaitForChild("Humanoid", 10)
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not hrp or char ~= player.Character then
		return
	end
	local function clearCarry()
		char:SetAttribute("CarriedBot", nil)
	end
	hum.Died:Connect(clearCarry)
	char:GetAttributeChangedSignal("Driving"):Connect(function()
		if char:GetAttribute("Driving") then clearCarry() end
	end)
	if not char:GetAttribute("Driving") then
		local home = player:GetAttribute("RespawnAtBase") and BaseService.ParkingExit(player)
		player:SetAttribute("RespawnAtBase", nil)
		char:PivotTo(home or WorldService.HomeCFrame)
		MoveZoneService.Update(player)
		rebuildRobot(player)
	end
end

-- İstek işleyicileri: her biri {ok, msg, args} döner
local handlers = {}

function handlers.GetState(player)
	return { ok = true, state = buildState(player) }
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

function handlers.BoardVehicle(player, chassis)
	local ok, msg = MissionService.Board(player, chassis)
	return { ok = ok, msg = msg }
end

---------------------------------------------------------------- v2.0 istekleri
function handlers.Rebirth(player)
	local result = ProgressService.Rebirth(player)
	if result.ok then
		RewardService.Progress(player,"rebirth",1)
		pushState(player)
	end
	return result
end

function handlers.BuyTank(player, id)
	if not Security.IsShortString(id, 40) then
		return { ok = false }
	end
	return ProgressService.BuyTank(player, id)
end

function handlers.EquipTank(player, id)
	if not Security.IsShortString(id, 40) then
		return { ok = false }
	end
	return ProgressService.EquipTank(player, id)
end

function handlers.BuySkin(player, id)
	if not Security.IsShortString(id, 40) then
		return { ok = false }
	end
	return ProgressService.BuySkin(player, id)
end

function handlers.CarryBot(player, id)
	if id ~= nil and not Security.IsShortString(id, 40) then return { ok = false } end
	return { ok = BaseService.Carry(player, id) }
end

function handlers.PlaceBot(player, botId, slot)
	if not Security.IsShortString(botId, 40) or not Security.IsFiniteInt(slot, 1, Config.BaseCapacity(#Config.BaseFloors)) then
		return { ok = false }
	end
	return BaseService.Place(player, botId, slot)
end

function handlers.RemoveBot(player, slot)
	if not Security.IsFiniteInt(slot, 1, Config.BaseCapacity(#Config.BaseFloors)) then
		return { ok = false }
	end
	return BaseService.Remove(player, slot)
end

function handlers.UnlockFloor(player, floor)
	if not Security.IsFiniteInt(floor, 2, #Config.BaseFloors) then
		return { ok = false }
	end
	return BaseService.UnlockFloor(player, floor)
end

function handlers.VisitBase(player, userId)
	if not Security.IsValidVisitUserId(userId, game:GetService("RunService"):IsStudio()) then
		return { ok = false }
	end
	if MissionService.GetRun(player) then
		return { ok = false, msg = "cant_in_mission" }
	end
	return BaseService.Visit(player, userId)
end

function handlers.ListBases()
	return { ok = true, bases = BaseService.List() }
end

function handlers.ClaimPlaytime(player, index)
	if not Security.IsFiniteInt(index, 1, #Config.PlaytimeRewards) then
		return { ok = false }
	end
	return ProgressService.ClaimPlaytime(player, index)
end

function handlers.ClaimWeekly(player)
	return ProgressService.ClaimWeekly(player)
end

function handlers.ClaimIndex(player, pct)
	if not Security.IsFiniteInt(pct, 1, 100) then
		return { ok = false }
	end
	return ProgressService.ClaimIndex(player, pct)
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
	MissionService.CancelDeparture(player, "returned")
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
	if not Security.Allow(player, action, (action == "ListBases") and 2 or Config.RequestInterval) then
		return { ok = false, msg = "slow_down" }
	end
	if not DataService.Get(player) then
		return { ok = false, msg = "loading" }
	end
	if MissionService.Boarded(player) and action ~= "ReturnToGarage" and action ~= "GetState" then
		return { ok = false, msg = "already_in_mission" }
	end
	local ok, result = pcall(handler, player, arg, arg2)
	if not ok then
		warn("[Request] " .. action .. " hatası: " .. tostring(result))
		return { ok = false }
	end
	return result
end

local function onPlayerAdded(player)
	player.CameraMinZoomDistance = Config.CameraZoom.Min
	player.CameraMaxZoomDistance = Config.CameraZoom.Max

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Parent = ls
	local rescued = Instance.new("IntValue")
	rescued.Name = "Rescued"
	rescued.Parent = ls
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = ls
	ls.Parent = player

	local profile = DataService.Load(player)
	if not profile or not player.Parent then
		return
	end
	player:SetAttribute("MarsKeys",profile.data.MarsKeys)
	ShopService.PlayerAdded(player)
	ProgressService.ApplyPremium(player)
	BaseService.PlayerAdded(player)
	RetentionService.PlayerAdded(player)
	RewardService.CheckMilestones(player)

	player.CharacterRemoving:Connect(function(char)
		MissionService.CancelDeparture(player, "lost")
		MissionService.End(player, "lost")
		RobotService.Dismount(char)
	end)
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
	ShopService.PlayerRemoving(player)
	RetentionService.PlayerRemoving(player)
	ProgressService.PlayerRemoving(player)
	BaseService.PlayerRemoving(player)
	DataService.Release(player)
end)

local buildChests = require(Services.MarsChests)
buildChests(notify,pushState)
task.spawn(function()
	while true do
		task.wait(3600 - os.time() % 3600 + 1)
		for _,player in ipairs(Players:GetPlayers()) do
			if DataService.Get(player) then pushState(player) end
		end
	end
end)
Community.Start(notify, pushState)
ProgressService.Start()
DataService.Start()
LeaderboardService.Start(DataService)
MissionService.Start_Loop()
MoveZoneService.Start()
ShopService.Start()
RetentionService.Start(function()
	return Players:GetPlayers()
end)

-- Yalnız Studio: komut satırından test kancası (canlı oyunda yok)
-- Kullanım (sunucu komut satırı): game.ServerStorage.RRDebug:Invoke("level", "rubble_run", 3)
if game:GetService("RunService"):IsStudio() then
	local dbg = Instance.new("BindableFunction")
	dbg.Name = "RRDebug"
	dbg.OnInvoke = function(cmd, a, b, c)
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
		elseif cmd == "rare" and Config.Rarities[a] then
			-- ilk robot verilen nadirlikte çıkar: RRDebug:Invoke("rare", "legendary")
			return MissionService.Start(pl, "rubble_run", 1, a)
		elseif cmd == "power" then
			d.Power = d.Power + a
		elseif cmd == "rebirths" then
			d.Rebirths = a
			BaseService.Refresh(pl)
		elseif cmd == "bot" and Config.Bots[a] then
			ProgressService.AddBot(pl, a)
		elseif cmd == "allbots" then
			for _, id in ipairs(Config.BotOrder) do
				ProgressService.AddBot(pl, id)
			end
		elseif cmd == "pass" then
			ShopService.DebugGrant(pl, a)
			rebuildRobot(pl)
		elseif cmd == "playtime" then
			d.Playtime.Seconds = a
		elseif cmd == "yesterday" then
			-- haftalık girişi test etmek için: son alınan günü düne çeker
			d.Daily.Day = math.floor(os.time() / 86400) - 1
		elseif cmd == "offline" then
			-- çevrim dışı kazancı test etmek için: son görülmeyi a saniye geriye al
			d.Base.LastSeen = os.time() - a
			BaseService.PlayerAdded(pl)
		elseif cmd == "call" and handlers[a] then
			-- istek işleyicisini istemciden gelmiş gibi çalıştırır: RRDebug:Invoke("call", "BuyTank", "scout")
			local res = handlers[a](pl, b, c)
			pushState(pl)
			return game:GetService("HttpService"):JSONEncode(res)
		elseif cmd == "state" then
			return game:GetService("HttpService"):JSONEncode(ProgressService.State(pl))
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
				if run.completed or run.ended then break end
				if r.state == "waiting" then
					local position = r.body and r.body.Position or r.site.position
					hrp.CFrame = CFrame.new(position + Vector3.new(0, 3, 4))
					task.wait(0.3)
					if r.kind == "dig" then
						MissionService.Dig(pl, id)
					else
						MissionService.Rescue(pl, id)
					end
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
