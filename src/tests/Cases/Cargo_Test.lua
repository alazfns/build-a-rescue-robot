return function(t)
	local robot = require(game.ServerScriptService.Server.Services.RobotService)
	local config = require(game.ReplicatedStorage.Shared.Config)
	t.test("cargo pads stay distinct through the maximum crane and Grip upgrade", function()
		local equipment = table.clone(config.DefaultEquipped)
		equipment.Tool = "heavy_crane"
		local stats = config.DefaultStats()
		stats.Grip.Level = 10
		local maximum = config.GetStats(equipment, stats, "omega").Capacity
		t.expect.equal(maximum, 6)
		for capacity = 1, maximum do
			for i = 1, capacity do
				local x, z = robot.CargoSlot(i, capacity)
				for j = 1, i - 1 do
					local otherX, otherZ = robot.CargoSlot(j, capacity)
					t.expect.truthy(math.abs(x - otherX) >= 2.1 or math.abs(z - otherZ) >= 2.1)
				end
			end
		end
		local model = robot.BuildParked(CFrame.new(), equipment, stats, {tank = "omega"})
		local pads = 0
		for _, part in ipairs(model:GetChildren()) do
			if part.Name == "CargoPad" then
				pads = pads + 1
				local x, z = robot.CargoSlot(pads, maximum)
				t.expect.truthy((part.Position - Vector3.new(x, 4.18, z)).Magnitude < 0.01)
			end
		end
		model:Destroy()
		t.expect.equal(pads, maximum)
	end)
end
