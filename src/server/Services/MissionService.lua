-- MissionService: görev başlatma (seviyeli), kurtarma, enkaz temizleme, teslim, batarya, bitiş.
-- Bütün ödül, mesafe, görüş hattı ve güç kararları sunucuda verilir.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local BaseService = require(script.Parent.BaseService)
local Ares = require(script.Parent.Ares)
local WorldService = require(script.Parent.WorldService)
local RobotService = require(script.Parent.RobotService)
local Security = require(script.Parent.Security)
local ProgressService = require(script.Parent.ProgressService)

local MissionService = {}

MissionService.OnChanged = function() end
MissionService.OnNotify = function() end
MissionService.OnEnded = function() end
MissionService.ModifyStats = function() end -- (player, stats) pet bonusları
MissionService.CashMult = function()
	return 1, {}
end -- (player) -> çarpan, ayrıntı (ısınma/seri/acil çağrı)
MissionService.OnStarted = function() end -- (player, run)
MissionService.OnRescueDelivered = function() end -- (player, count)
MissionService.OnDebrisCleared = function() end -- (player)
MissionService.OnDig = function() end -- (player): one call for every successful excavation
MissionService.OnCompleted = function() end -- (player, run, elapsed) -> yıldız sonucu

local runs = {}
local selected = {}
local departures = {}
local teleports = {}

function MissionService.HasSelection(player)
	return selected[player] ~= nil
end

MissionService.BuildVehicle = function() end

function MissionService.Boarded(player)
	return departures[player] ~= nil
end

local slotsUsed = {}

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
	local token = {}
	teleports[player] = token
	pcall(function()
		player:RequestStreamAroundAsync(cf.Position, 5)
	end)
	if teleports[player] ~= token or player.Character ~= char or not hrp.Parent then return end
	hrp.Anchored = true
	char:PivotTo(cf)
	task.delay(0.6, function()
		if teleports[player] == token and hrp.Parent then
			teleports[player] = nil
			hrp.Anchored = false
		end
	end)
end

local function returnToBase(player, character, reason)
	RobotService.Dismount(character)
	if reason == "left" then return end
	if reason == "lost" then
		player:SetAttribute("RespawnAtBase", true)
	else
		MissionService.Teleport(player, BaseService.ParkingExit(player) or WorldService.HomeCFrame)
	end
	MissionService.BuildVehicle(player)
end

function MissionService.CancelDeparture(player, reason)
	local trip = departures[player]
	if not trip and not selected[player] then return end
	selected[player], departures[player] = nil, nil
	if trip then
		returnToBase(player, trip.character, reason)
	elseif reason == "returned" then
		MissionService.Teleport(player, BaseService.ParkingExit(player) or WorldService.HomeCFrame)
	end
	if reason ~= "left" then MissionService.OnChanged(player) end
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
		level = run.spec.level,
		endTime = run.endTime,
		duration = run.stats.Duration,
		delivered = run.delivered,
		total = run.total,
		carrying = #run.carrying,
		capacity = run.stats.Capacity,
		range = run.stats.Range,
		climb = run.stats.Climb,
		power = run.stats.Power,
		earned = run.earned,
		completed = run.completed,
		cashMult = run.cashMult,
	}
end

-- Garajda hız + tırmanma (eğitim seviyeleri dahil)
function MissionService.ApplyHubStats(player)
	if runs[player] or not departures[player] then return end
	local data = DataService.Get(player)
	local _, hum = getParts(player)
	if data and hum then
		local s = Config.GetStats(data.Equipped, data.Stats, data.Tanks.Equipped)
		RobotService.ApplySpeed(hum, s.Speed * s.GroundMult)
		RobotService.ApplyClimb(hum, s.Climb)
		RobotService.ApplyHandling(hum, s.Turn, s.Accel)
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

-- Görüş hattı: arada duvar/tepe/enkaz varsa kurtarılamaz
local function hasLineOfSight(char, hrp, target)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, target }
	local origin = hrp.Position + Vector3.new(0, 1.5, 0)
	local goal = target:GetPivot().Position
	local hit = workspace:Raycast(origin, goal - origin, params)
	return hit == nil
end

local function validate(player, missionId, level)
	local data = DataService.Get(player)
	if not data then
		return false, "no_character"
	end
	local mission = Config.Missions[missionId]
	local maxLevel = mission and (data.MissionLevels[missionId] or 0) or 0
	level = math.floor(tonumber(level) or 1)
	if not mission or maxLevel < 1 then
		return false, "mission_locked"
	end
	if level < 1 or level > maxLevel then
		return false, "level_locked"
	end
	if runs[player] then
		return false, "already_in_mission"
	end
	local char = getParts(player)
	if not char then
		return false, "no_character"
	end
	return true
end

function MissionService.Select(player, missionId, level)
	local ok, msg = validate(player, missionId, level)
	if not ok then return false, msg end
	if departures[player] then return false, "already_in_mission" end
	local _, _, root = getParts(player)
	if not Config.InZone(root.Position, Config.MoveZones.Zones.Spawn) then
		return false, "select_in_garage"
	end
	if not BaseService.ParkingExit(player) then return false, "visit_none" end
	selected[player] = { mission = missionId, level = level }
	MissionService.OnChanged(player)
	return true, "mission_selected"
end

function MissionService.Board(player, chassis)
	local char, _, root = getParts(player)
	if not char then return false, "no_character" end
	if departures[player] or runs[player] then return false, "already_in_mission" end
	local cf = BaseService.BoardPosition(player, chassis, root.Position)
	if not cf then return false, "use_own_vehicle" end
	local data = DataService.Get(player)
	local missionId = "rubble_run"
	local level = data and math.max(1, data.MissionLevels[missionId] or 1) or 1
	local choice = { mission = missionId, level = level }
	local ok, msg = validate(player, choice.mission, choice.level)
	if not ok then return false, msg end
	selected[player] = nil
	BaseService.RemoveVehicle(player)
	teleports[player] = nil
	root.Anchored = false
	char:PivotTo(cf)
	root.AssemblyLinearVelocity = Vector3.zero
	departures[player] = { character = char, start = root.Position, mission = choice.mission, level = choice.level }
	RobotService.HideCharacter(char)
	MissionService.BuildVehicle(player)
	MissionService.OnChanged(player)
	return true, "boarded"
end

function MissionService.Start(player, missionId, level, forcedRarity)
	local valid, msg = validate(player, missionId, level)
	if not valid then return false, msg end
	local mission = Config.Missions[missionId]
	local data = DataService.Get(player)
	local char, hum = getParts(player)
	local slot = allocSlot()
	if not slot then
		return false, "slow_down"
	end

	local spec = Config.MissionSpec(missionId, level)
	local origin = Vector3.new(Config.ArenaBaseX + slot * Config.ArenaSpacing, 0, 0)
	local arena = WorldService.BuildArena(missionId, origin, player, spec)
	local stats = Config.GetStats(data.Equipped, data.Stats, data.Tanks.Equipped)
	MissionService.ModifyStats(player, stats)

	local run = {
		missionId = missionId,
		mission = mission,
		spec = spec,
		arena = arena,
		slot = slot,
		stats = stats,
		robots = {},
		carrying = {},
		delivered = 0,
		forcedRarity = forcedRarity,
		total = missionId == "rubble_run" and Ares.Limit or #arena.spots,
		earned = 0,
		startClock = os.clock(),
		endTime = workspace:GetServerTimeNow() + stats.Duration,
		ended = false,
		completed = false,
		connections = {},
		ignoreMoveUntil = os.clock() + 2,
	}
	selected[player] = nil
	BaseService.RemoveVehicle(player)
	runs[player] = run
	run.character = char
	RobotService.HideCharacter(char)
	MissionService.BuildVehicle(player)
	run.cashMult, run.multInfo = MissionService.CashMult(player)

	for i, spot in ipairs(arena.spots) do
		local r = {id=i, state="waiting", kind=spot.kind, site=spot}
		run.robots[i] = r
		if spot.kind ~= "dig" then
			r.botId, r.rarityId = ProgressService.RollBot(arena.rng, i == 1 and forcedRarity or nil)
			r.rarity = Config.Rarities[r.rarityId]
			r.model, r.body = WorldService.MakeStrandedRobot(arena.folder, spot.position, arena.rng, i)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = "Rescue"
			prompt.ObjectText = "SOS Robot"
			prompt.HoldDuration = 0.35 * (stats.RescueSpeed or 1)
			prompt.MaxActivationDistance = stats.Range
			prompt.RequiresLineOfSight = true
			prompt:SetAttribute("ActionKey", "p_rescue")
			prompt:SetAttribute("ObjectKey", "p_sos")
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.Parent = r.body
			r.body:SetAttribute("SOSOwner", player.UserId)
			r.body:AddTag("RescueNavigation")
			r.prompt = prompt
			table.insert(run.connections, prompt.Triggered:Connect(function(who)
				if who == player then MissionService.Rescue(player, i) end
			end))
		end
	end

	for _, d in ipairs(arena.debris) do
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Clear Debris"
		prompt.ObjectText = "Needs Power " .. d.power
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0.8
		prompt.MaxActivationDistance = Config.ClearRadius
		prompt.RequiresLineOfSight = false
		prompt:SetAttribute("ActionKey", "p_clear")
		prompt:SetAttribute("ObjectKey", "need_power_req")
		prompt:SetAttribute("ObjectArg", d.power)
		prompt.Parent = d.model.PrimaryPart
		d.prompt = prompt
		table.insert(run.connections, prompt.Triggered:Connect(function(who)
			if who == player then
				MissionService.ClearDebris(player, d)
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
	dp:SetAttribute("ActionKey", "p_deliver")
	dp:SetAttribute("ObjectKey", "p_safe")
	dp.Parent = arena.deliverPoint
	arena.deliverPoint:SetAttribute("SafeOwner", player.UserId)
	arena.deliverPoint:AddTag("RescueNavigation")
	run.deliverPrompt = dp
	table.insert(run.connections, dp.Triggered:Connect(function(who)
		if who == player then
			MissionService.Deliver(player)
		end
	end))

	table.insert(run.connections, hum.Died:Connect(function()
		MissionService.End(player, "lost")
	end))

	RobotService.ApplyClimb(hum, stats.Climb)
	RobotService.ApplyHandling(hum, stats.Turn, stats.Accel)
	MissionService.Teleport(player, arena.spawnCFrame)
	if run.ended then return false, "no_character" end
	MissionService.OnNotify(player, "mission_started", { mission.Name .. " LV " .. spec.level })
	MissionService.OnStarted(player, run)
	MissionService.OnChanged(player)
	return true
end

-- Robux ürünü: görevdeki bataryayı doldurur. Görevde değilse false.
function MissionService.RefillBattery(player)
	local run = runs[player]
	if not run or run.ended or run.completed then
		return false
	end
	run.endTime = workspace:GetServerTimeNow() + run.stats.Duration
	MissionService.OnChanged(player)
	return true
end

function MissionService.ClearDebris(player, d)
	local run = runs[player]
	if not run or run.ended or d.cleared then
		return
	end
	local char, _, hrp = getParts(player)
	if not char then
		return
	end
	if flatDistance(hrp.Position, d.position) > Config.ClearRadius + Config.RescueTolerance then
		MissionService.OnNotify(player, "too_far")
		return
	end
	if run.stats.Power < d.power then
		MissionService.OnNotify(player, "need_power", { d.power, run.stats.Power })
		return
	end
	d.cleared = true
	if d.prompt then
		d.prompt:Destroy()
	end
	WorldService.BreakDebris(d.model)
	MissionService.OnNotify(player, "debris_cleared")
	MissionService.OnDebrisCleared(player)
end

-- Uzak adaylarda devre dışı bir istem bile bırakma. Sunucu yalnız en yakın
-- izin kuvvetini iletir, hedef kimliği ve kesin mesafe run içinde kalır.
local function scan(player, run, hrp)
	local nearest, distance = nil, math.huge
	if Ares.CanDig(run) and #run.carrying < run.stats.Capacity then
		for _, r in ipairs(run.robots) do
			if r.state == "waiting" then
				local d = (r.site.position - hrp.Position).Magnitude
				if d < distance then nearest, distance = r, d end
			end
		end
	end
	local strength = nearest and (distance <= 28 and 3 or distance <= 66 and 2 or 1) or 0
	if run.strength ~= strength then
		run.strength = strength
		player:SetAttribute("MarsSignal", strength)
	end
	local target = distance <= Ares.Reach and nearest or nil
	if target == run.target then return end
	if run.target and run.target.prompt then
		run.target.prompt:Destroy()
		run.target.prompt = nil
	end
	run.target = target
	if not target then return end

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Excavate"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = Ares.Reach
	prompt.RequiresLineOfSight = false
	prompt.UIOffset = Vector2.new(0,-65)
	prompt:SetAttribute("ActionKey","p_dig")
	prompt.Triggered:Connect(function(who)
		if who == player and runs[player] == run and run.target == target then
			MissionService.Dig(player,target.id)
		end
	end)
	target.prompt = prompt
	prompt.Parent = target.site.marker.PrimaryPart
end

function MissionService.Dig(player, id)
	local run = runs[player]
	if not run or not Ares.CanDig(run) then return false end
	local r = run.robots[id]
	if not r or r.kind ~= "dig" or r.state ~= "waiting" then return end
	local char, _, hrp = getParts(player)
	if not char then return end
	if #run.carrying >= run.stats.Capacity then
		MissionService.OnNotify(player, "full")
		return
	end
	if (hrp.Position - r.site.position).Magnitude > Ares.Reach then
		MissionService.OnNotify(player, "too_far")
		return
	end

	-- Selection is server-side and happens only after a valid excavation.
	if not hasLineOfSight(char,hrp,r.site.marker) then
		MissionService.OnNotify(player,"blocked")
		return
	end
	local botId, rarityId = ProgressService.RollBot(run.arena.rng,run.forcedRarity)
	run.forcedRarity = nil
	local rarity = Config.Rarities[rarityId]
	local model, body = WorldService.MakeStrandedRobot(run.arena.folder, r.site.position, run.arena.rng, id, botId)
	r.state = "carried"
	r.botId, r.rarityId, r.rarity = botId, rarityId, rarity
	r.model, r.body = model, body
	if r.prompt then r.prompt:Destroy(); r.prompt = nil end
	if r.site.marker then r.site.marker:Destroy() end
	body:SetAttribute("SOSOwner", nil)
	table.insert(run.carrying, id)
	local offset = RobotService.CargoOffset(char, #run.carrying, run.stats.Capacity)
	setModelAnchored(model, true)
	model:PivotTo(hrp.CFrame * offset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = "CargoWeld"
	weld.Part0 = hrp
	weld.Part1 = body
	weld.Parent = body
	r.weld = weld
	setModelAnchored(model, false)
	setLabel(r, "ON BOARD", Color3.fromRGB(255, 204, 52))
	r.quote = math.floor(run.spec.reward * run.cashMult * rarity.MissionMult)
	run.deliverPrompt.Enabled = true
	MissionService.OnNotify(player, "pickup", { botId, r.quote })
	MissionService.OnDig(player)
	scan(player,run,hrp)
	MissionService.OnChanged(player)
	return true
end

function MissionService.Rescue(player, id)
	local run = runs[player]
	if not run or run.ended then
		return
	end
	local r = run.robots[id]
	if not r or r.kind == "dig" or r.state ~= "waiting" then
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
	if not hasLineOfSight(char, hrp, r.model) then
		MissionService.OnNotify(player, "blocked")
		return
	end

	r.state = "carried"
	r.body:SetAttribute("SOSOwner", nil)
	-- Seçilen robotun gerçek gövdesi yalnız başarılı kurtarmadan sonra görünür.
	local old = r.model
	r.model, r.body = WorldService.MakeStrandedRobot(run.arena.folder, r.body.Position, run.arena.rng, id, r.botId)
	old:Destroy()
	table.insert(run.carrying, id)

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
	r.quote = math.floor(run.spec.reward * run.cashMult * r.rarity.MissionMult)
	MissionService.OnNotify(player, "pickup", { r.botId, r.quote })
	MissionService.OnChanged(player)
end

local function complete(player, run)
	local data = DataService.Get(player)
	local mission = run.mission
	local spec = run.spec
	run.completed = true
	run.bonusPaid = math.floor(spec.bonus * (run.cashMult or 1))
	data.Cash = data.Cash + run.bonusPaid
	data.Xp = data.Xp + spec.xpBonus
	data.MissionsCompleted = data.MissionsCompleted + 1
	data.Completed[mission.Id] = true
	local elapsed = math.floor((os.clock() - run.startClock) * 10) / 10
	if not data.BestTimes[mission.Id] or elapsed < data.BestTimes[mission.Id] then
		data.BestTimes[mission.Id] = elapsed
	end
	run.elapsed = elapsed
	run.stars = MissionService.OnCompleted(player, run, elapsed)
	-- bir sonraki seviye + sonraki görev
	local unlocked = {}
	if spec.level >= (data.MissionLevels[mission.Id] or 0) and spec.level < Config.MaxMissionLevel then
		data.MissionLevels[mission.Id] = spec.level + 1
		table.insert(unlocked, mission.Name .. " LV " .. (spec.level + 1))
	end
	if mission.Unlocks and (data.MissionLevels[mission.Unlocks] or 0) < 1 then
		data.MissionLevels[mission.Unlocks] = 1
		data.Unlocked[mission.Unlocks] = true
		table.insert(unlocked, Config.Missions[mission.Unlocks].Name)
	end
	if #unlocked > 0 then
		run.unlocked = table.concat(unlocked, ", ")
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
	local spec = run.spec
	local batch = 0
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
			local col = (run.delivered - 1) % 6
			local row = math.floor((run.delivered - 1) / 6)
			r.model:PivotTo(CFrame.new(run.arena.padCenter + Vector3.new(-12.5 + col * 5, 1.3, 3 - row * 4)))
			setLabel(r, "SAVED!", Color3.fromRGB(70, 225, 125))

			local rarity = r.rarity or Config.Rarities.common
			local pay = r.quote
			-- kurtarılan robot envantere girer (Robot Index + üs)
			local isNew = ProgressService.AddBot(player, r.botId)
			MissionService.OnNotify(player, "x_bot", { r.botId, r.rarityId, isNew })
			if rarity.Order >= 3 then
				data.RareRescued = data.RareRescued + 1
			end
			if rarity.Order >= 5 then
				data.Cosmetics.Owned.paint_legend = true -- v1.2: ilk efsanevi+ kurtarma Ametist boyasını açar
			end
			if rarity.Announce then
				for _, member in ipairs(game.Players:GetPlayers()) do
					MissionService.OnNotify(member, "x_rare", { player.DisplayName, r.botId, r.rarityId })
				end
			end
			data.Cash = data.Cash + pay
			data.Xp = data.Xp + spec.xpPerRobot
			data.TotalRescued = data.TotalRescued + 1
			run.earned = run.earned + pay
			batch = batch + 1
			MissionService.OnNotify(player, "delivered", { pay })
		end
	end
	run.carrying = {}
	run.deliverPrompt.Enabled = false
	run.maxBatch = math.max(run.maxBatch or 0, batch)
	if batch > 0 then
		MissionService.OnRescueDelivered(player, batch)
	end

	if run.delivered >= run.total then
		complete(player, run)
	end
	MissionService.OnChanged(player)
end

function MissionService.End(player, reason)
	local run = runs[player]
	if not run or run.ended then
		return
	end
	run.ended = true
	player:SetAttribute("MarsSignal",nil)
	runs[player] = nil
	for _, c in ipairs(run.connections) do
		c:Disconnect()
	end
	run.arena.folder:Destroy()
	slotsUsed[run.slot] = nil

	returnToBase(player, run.character, reason)
	if reason == "left" then return end

	MissionService.OnEnded(player, {
		reason = reason,
		missionName = run.mission.Name .. " LV " .. run.spec.level,
		earned = run.earned,
		bonus = run.completed and (run.bonusPaid or run.spec.bonus) or 0,
		cashMult = run.cashMult,
		multInfo = run.multInfo,
		unlocked = run.unlocked,
		stars = run.stars,
		elapsed = run.elapsed,
	})
	MissionService.OnChanged(player)
end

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
	if run.missionId == "rubble_run" then scan(player,run,hrp) end
	local zone = WorldService.ZoneAt(run.arena, hrp.Position)
	local mult = s.GroundMult
	if zone == "Rubble" then
		mult = s.RubbleMult + (1 - s.RubbleMult) * s.RubbleReduction
	elseif zone == "Water" or zone == "Deep" then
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
		for player, trip in pairs(departures) do
			local char, _, root = getParts(player)
			if char ~= trip.character then
				MissionService.CancelDeparture(player, "lost")
			elseif flatDistance(root.Position, trip.start) >= 2 then
				departures[player] = nil
				task.spawn(function()
					local ok, reason = MissionService.Start(player, trip.mission, trip.level)
					if not ok and trip.character:GetAttribute("Driving") and not runs[player] then
						returnToBase(player, trip.character, "returned")
						MissionService.OnNotify(player, reason)
						MissionService.OnChanged(player)
					end
				end)
			end
		end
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
		teleports[player] = nil
		MissionService.CancelDeparture(player, "left")
		MissionService.End(player, "left")
	end)
end

return MissionService
