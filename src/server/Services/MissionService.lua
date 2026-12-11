-- MissionService: görev başlatma, kurtarma, teslim, batarya süresi, bitiş.
-- Bütün ödül ve mesafe kararları sunucuda verilir.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local WorldService = require(script.Parent.WorldService)
local RobotService = require(script.Parent.RobotService)
local Security = require(script.Parent.Security)

local MissionService = {}

-- Main tarafından bağlanır
MissionService.OnChanged = function() end
MissionService.OnNotify = function() end
MissionService.OnEnded = function() end

local runs = {}      -- [player] = run
local slotsUsed = {} -- görev alanı yuvaları

local function allocSlot()
	for i = 1, Config.MaxPlayers * 2 do
		if not slotsUsed[i] then
			slotsUsed[i] = true
			return i
		end
	end
	return nil
end

local function getParts(player)
	local char = player.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then
		return nil
	end
	return char, hum, hrp
end

local function flatDistance(a, b)
	local d = a - b
	return Vector3.new(d.X, 0, d.Z).Magnitude
end

function MissionService.Teleport(player, cf)
	local char, _, hrp = getParts(player)
	if not char then
		return
	end
	pcall(function()
		player:RequestStreamAroundAsync(cf.Position, 5)
	end)
	hrp.Anchored = true
	char:PivotTo(cf)
	task.delay(0.6, function()
		if hrp.Parent then
			hrp.Anchored = false
		end
	end)
end

function MissionService.GetRun(player)
	return runs[player]
end

function MissionService.Summary(player)
	local run = runs[player]
	if not run then
		return nil
	end
	return {
		missionId = run.missionId,
		endTime = run.endTime,
		delivered = run.delivered,
		total = run.total,
		carrying = #run.carrying,
		capacity = run.stats.Capacity,
		range = run.stats.Range,
		earned = run.earned,
		completed = run.completed,
	}
end

function MissionService.ApplyHubSpeed(player)
	if runs[player] then
		return
	end
	local data = DataService.Get(player)
	local _, hum = getParts(player)
	if data and hum then
		local s = Config.GetStats(data.Equipped)
		RobotService.ApplySpeed(hum, s.Speed * s.GroundMult)
	end
end

local function setLabel(r, text, color)
	local tag = r.body:FindFirstChild("Tag")
	local label = tag and tag:FindFirstChild("Label")
	if label then
		label.Text = text
		label.TextColor3 = color
	end
end

local function setModelAnchored(model, anchored)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			p.Anchored = anchored
			p.Massless = true
		end
	end
end

function MissionService.Start(player, missionId)
	local data = DataService.Get(player)
	if not data then
		return false, "no_character"
	end
	local mission = Config.Missions[missionId]
	if not mission or not data.Unlocked[missionId] then
		return false, "mission_locked"
	end
	if runs[player] then
		return false, "already_in_mission"
	end
	local char, hum = getParts(player)
	if not char then
		return false, "no_character"
	end
	local slot = allocSlot()
	if not slot then
		return false, "slow_down"
	end

	local origin = Vector3.new(Config.ArenaBaseX + slot * Config.ArenaSpacing, 0, 0)
	local arena = WorldService.BuildArena(missionId, origin, player)
	local stats = Config.GetStats(data.Equipped)

	local run = {
		missionId = missionId,
		mission = mission,
		arena = arena,
		slot = slot,
		stats = stats,
		robots = {},
		carrying = {},
		delivered = 0,
		total = #arena.spots,
		earned = 0,
		startClock = os.clock(),
		endTime = workspace:GetServerTimeNow() + stats.Duration,
		ended = false,
		completed = false,
		connections = {},
		ignoreMoveUntil = os.clock() + 2,
	}
	runs[player] = run

	for i, pos in ipairs(arena.spots) do
		local model, body = WorldService.MakeStrandedRobot(arena.folder, pos, arena.rng, i)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Rescue"
		prompt.ObjectText = "SOS Robot"
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0.35
		prompt.MaxActivationDistance = stats.Range
		prompt.RequiresLineOfSight = false
		prompt.Parent = body
		run.robots[i] = { id = i, model = model, body = body, prompt = prompt, state = "waiting" }
		table.insert(run.connections, prompt.Triggered:Connect(function(who)
			if who == player then
				MissionService.Rescue(player, i)
			end
		end))
	end

	local dp = Instance.new("ProximityPrompt")
	dp.ActionText = "Deliver"
	dp.ObjectText = "Safe Zone"
	dp.KeyboardKeyCode = Enum.KeyCode.E
	dp.HoldDuration = 0
	dp.MaxActivationDistance = Config.DeliverRadius
	dp.RequiresLineOfSight = false
	dp.Enabled = false
	dp.Parent = arena.deliverPoint
	run.deliverPrompt = dp
	table.insert(run.connections, dp.Triggered:Connect(function(who)
		if who == player then
			MissionService.Deliver(player)
		end
	end))

	table.insert(run.connections, hum.Died:Connect(function()
		MissionService.End(player, "lost")
	end))

	MissionService.Teleport(player, arena.spawnCFrame)
	MissionService.OnNotify(player, "mission_started", { mission.Name })
	MissionService.OnChanged(player)
	return true
end

function MissionService.Rescue(player, id)
	local run = runs[player]
	if not run or run.ended then
		return
	end
	local r = run.robots[id]
	if not r or r.state ~= "waiting" then
		return
	end
	local char, _, hrp = getParts(player)
	if not char then
		return
	end
	if #run.carrying >= run.stats.Capacity then
		MissionService.OnNotify(player, "full")
		return
	end
	if (hrp.Position - r.body.Position).Magnitude > run.stats.Range + Config.RescueTolerance then
		Security.Flag(player, "rescue mesafesi aşıldı")
		MissionService.OnNotify(player, "too_far")
		return
	end

	r.state = "carried"
	table.insert(run.carrying, id)
	r.prompt.Enabled = false

	-- robotun üstüne bağla
	local offset = RobotService.CargoOffset(char, #run.carrying, run.stats.Capacity)
	setModelAnchored(r.model, true)
	r.model:PivotTo(hrp.CFrame * offset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = "CargoWeld"
	weld.Part0 = hrp
	weld.Part1 = r.body
	weld.Parent = r.body
	r.weld = weld
	setModelAnchored(r.model, false)
	setLabel(r, "ON BOARD", Color3.fromRGB(255, 204, 52))

	run.deliverPrompt.Enabled = true
	MissionService.OnNotify(player, "pickup")
	MissionService.OnChanged(player)
end

local function complete(player, run)
	local data = DataService.Get(player)
	local mission = run.mission
	run.completed = true
	data.Cash = data.Cash + mission.CompletionBonus
	data.Xp = data.Xp + mission.XpBonus
	data.MissionsCompleted = data.MissionsCompleted + 1
	data.Completed[mission.Id] = true
	local elapsed = math.floor((os.clock() - run.startClock) * 10) / 10
	if not data.BestTimes[mission.Id] or elapsed < data.BestTimes[mission.Id] then
		data.BestTimes[mission.Id] = elapsed
	end
	if mission.Unlocks and not data.Unlocked[mission.Unlocks] then
		data.Unlocked[mission.Unlocks] = true
		run.unlocked = Config.Missions[mission.Unlocks].Name
	end
	task.spawn(DataService.Save, player, false)
	task.delay(Config.EndDelayAfterComplete, function()
		if runs[player] == run then
			MissionService.End(player, "complete")
		end
	end)
end

function MissionService.Deliver(player)
	local run = runs[player]
	if not run or run.ended then
		return
	end
	if #run.carrying == 0 then
		MissionService.OnNotify(player, "nothing_to_deliver")
		return
	end
	local char, _, hrp = getParts(player)
	if not char then
		return
	end
	if flatDistance(hrp.Position, run.arena.padCenter) > Config.DeliverRadius + Config.RescueTolerance + 6 then
		Security.Flag(player, "teslim mesafesi aşıldı")
		MissionService.OnNotify(player, "too_far")
		return
	end

	local data = DataService.Get(player)
	local mission = run.mission
	for _, id in ipairs(run.carrying) do
		local r = run.robots[id]
		if r and r.state == "carried" then
			r.state = "delivered"
			if r.weld then
				r.weld:Destroy()
				r.weld = nil
			end
			setModelAnchored(r.model, true)
			run.delivered = run.delivered + 1
			local x = -12 + (run.delivered - 1) * 6
			r.model:PivotTo(CFrame.new(run.arena.padCenter + Vector3.new(x, 1.3, 3)))
			setLabel(r, "SAVED!", Color3.fromRGB(70, 225, 125))

			local reward = mission.RewardPerRobot
			data.Cash = data.Cash + reward
			data.Xp = data.Xp + mission.XpPerRobot
			data.TotalRescued = data.TotalRescued + 1
			run.earned = run.earned + reward
			MissionService.OnNotify(player, "delivered", { reward })
		end
	end
	run.carrying = {}
	run.deliverPrompt.Enabled = false

	if run.delivered >= run.total then
		complete(player, run)
	end
	MissionService.OnChanged(player)
end

-- reason: complete | battery | returned | lost | left
function MissionService.End(player, reason)
	local run = runs[player]
	if not run or run.ended then
		return
	end
	run.ended = true
	runs[player] = nil
	for _, c in ipairs(run.connections) do
		c:Disconnect()
	end
	-- taşınan robotlar da arena klasöründe; klasörle birlikte silinir
	run.arena.folder:Destroy()
	slotsUsed[run.slot] = nil

	if reason == "left" then
		return
	end
	if reason ~= "lost" then
		MissionService.Teleport(player, WorldService.HomeCFrame)
	end
	MissionService.ApplyHubSpeed(player)

	MissionService.OnEnded(player, {
		reason = reason,
		missionName = run.mission.Name,
		earned = run.earned,
		bonus = run.completed and run.mission.CompletionBonus or 0,
		unlocked = run.unlocked,
	})
	MissionService.OnChanged(player)
end

-- Bölgeye göre hız + batarya süresi + basit hız denetimi (ceza yok, kayıt var)
local function tickRun(player, run)
	if not run.completed and workspace:GetServerTimeNow() >= run.endTime then
		MissionService.End(player, "battery")
		return
	end
	local char, hum, hrp = getParts(player)
	if not char then
		return
	end
	local s = run.stats
	local zone = WorldService.ZoneAt(run.arena, hrp.Position)
	local mult = s.GroundMult
	if zone == "Rubble" then
		mult = s.RubbleMult + (1 - s.RubbleMult) * s.RubbleReduction
	elseif zone == "Water" then
		mult = s.WaterMult
	end
	RobotService.ApplySpeed(hum, s.Speed * mult)

	local now = os.clock()
	if now < run.ignoreMoveUntil then
		run.lastPos = nil
		return
	end
	if not run.lastPos then
		run.lastPos, run.lastTime = hrp.Position, now
	elseif now - run.lastTime >= 1 then
		local dist = flatDistance(hrp.Position, run.lastPos)
		local allowed = s.Speed * (now - run.lastTime) * 1.5 + 8
		if dist > allowed then
			Security.Flag(player, string.format("hız şüphesi %.1f > %.1f", dist, allowed))
		end
		run.lastPos, run.lastTime = hrp.Position, now
	end
end

function MissionService.Start_Loop()
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc = acc + dt
		if acc < 0.2 then
			return
		end
		acc = 0
		local list = {}
		for player, run in pairs(runs) do
			table.insert(list, { player, run })
		end
		for _, item in ipairs(list) do
			if not item[2].ended then
				tickRun(item[1], item[2])
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		MissionService.End(player, "left")
	end)
end

return MissionService
