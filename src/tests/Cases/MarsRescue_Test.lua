return function(t)
	local shared = game.ReplicatedStorage.Shared
	local tanks = require(shared.TankModels)
	local config = require(shared.Config)
	local world = require(game.ServerScriptService.Server.Services.WorldService)

	t.test("excavator keeps all drive variants and alternate tools", function()
		for _, drive in ipairs({"road_wheels", "amphibious_floats", "crawler_tracks"}) do
			for _, tool in ipairs({"rescue_claw", "heavy_crane", "magnetic_arm"}) do
				local names = {}
				tanks.Build("starter", { drive = drive, tool = tool }, function(name, size, _, y)
					t.expect.truthy(size.Magnitude > 0 and y >= 0)
					names[name] = (names[name] or 0) + 1
					return name
				end)
				t.expect.equal(names.Chassis, 1)
				t.expect.equal(names.Visor, 1)
				t.expect.equal(names.Tooth or 0, tool == "rescue_claw" and 5 or 0)
				t.expect.equal(names.Boom or 0, tool == "rescue_claw" and 1 or 0)
			end
		end
	end)

	t.test("parked vehicles have no driving collision or shared prompt", function()
		local robots = require(game.ServerScriptService.Server.Services.RobotService)
		local cf = CFrame.new(-22, 0.5, 24)
		for _, id in ipairs(config.TankOrder) do
			local model = robots.BuildParked(cf, config.DefaultEquipped, config.DefaultStats(), { tank = id })
			t.expect.truthy(model:FindFirstChild("Chassis"), id)
			t.expect.falsy(model:FindFirstChild("Hull"), id)
			t.expect.falsy(model:FindFirstChildWhichIsA("ProximityPrompt", true), id)
			for _, part in ipairs(model:GetChildren()) do
				t.expect.truthy(part.Anchored and not part.CanCollide, id)
			end
			model:Destroy()
		end
	end)

	t.test("missions are selected in the garage and parked vehicles are in the base zone", function()
		local zones = config.MoveZones.Zones
		t.expect.truthy(config.InZone(Vector3.new(0, 5, -10), zones.Spawn))
		for _, x in ipairs(config.PlotCols) do
			for i, row in ipairs(config.PlotRows) do
				local side = i == 1 and 1 or -1
				local position = Vector3.new(x - side * 22, 4, row + side * 24)
				t.expect.truthy(config.InZone(position, zones.Bases))
				t.expect.falsy(config.InZone(position, zones.Spawn))
			end
		end
	end)

	t.test("SOS has no rarity or model hints", function()
		local parent = Instance.new("Folder")
		for i = 1, 7 do
			local model, body = world.MakeStrandedRobot(parent, Vector3.zero, Random.new(i), i)
			t.expect.equal(body.Tag.Label.Text, "SOS!")
			t.expect.falsy(model:GetAttribute("RescueRarity"))
			t.expect.falsy(model:GetAttribute("RescueBot"))
			t.expect.falsy(model:FindFirstChildWhichIsA("Beam", true))
			t.expect.equal(body.Color, parent.StrandedRobot1.Body.Color)
		end
		parent:Destroy()
	end)

	t.test("eight plots leave room for the boulevard and side streets", function()
		t.expect.equal(#config.PlotCols * #config.PlotRows, 8)
		local gap = math.abs(config.PlotRows[1] - config.PlotRows[2]) - 62
		t.expect.truthy(gap >= 60 and gap <= 70)
		for i, x in ipairs(config.PlotCols) do
			for j = i + 1, #config.PlotCols do
				t.expect.truthy(math.abs(x - config.PlotCols[j]) >= 116)
			end
		end
		t.expect.equal(config.OfflineRate, 0)
	end)
end
