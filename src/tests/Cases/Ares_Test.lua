return function(t)
	local config = require(game.ReplicatedStorage.Shared.Config)
	local ares = require(game.ServerScriptService.Server.Services.Ares)
	local expect = t.expect

	t.test("Ares chooses twelve distinct, spaced sites inside the driving area", function()
		local seen = {}
		local candidates = 0
		for seed=1,100 do
			local sites = ares.Select(Random.new(seed))
			expect.equal(#sites,12)
			local near = false
			for i,p in ipairs(sites) do
				local key = p[1] .. "," .. p[2]
				if not seen[key] then
					seen[key] = true
					candidates = candidates + 1
				end
				local position = Vector2.new(p[1],p[2])
				if (position-Vector2.new(0,config.AresHalf-32)).Magnitude < 85 then near = true end
				expect.truthy(math.max(math.abs(p[1]), math.abs(p[2])) <= config.AresHalf-15)
				for j=1,i-1 do
					local other = Vector2.new(sites[j][1],sites[j][2])
					expect.truthy((position-other).Magnitude >= 48)
				end
			end
			expect.truthy(near)
		end
		expect.truthy(candidates >= 24)
		expect.truthy(config.ArenaSpacing > 2*(config.AresHalf+40))
	end)

	t.test("Ares keeps all candidate surfaces alike and scenery out of driving physics", function()
		local world = require(game.ServerScriptService.Server.Services.WorldService)
		local arena = world.BuildArena("rubble_run",Vector3.new(50000,0,0),{UserId=-12345},{level=1})
		local slopes, surfaces, blocked = 0, 0, 0
		local scenery = {Outcrop=true, SandCap=true, WheelTrack=true, Drift=true}
		for _,part in ipairs(arena.folder:GetChildren()) do
			if scenery[part.Name] and (part.CanCollide or part.CanTouch or part.CanQuery) then
				blocked = blocked + 1
			elseif part.Name == "Dune" and part:IsA("WedgePart") and part.CanCollide then
				slopes = slopes + 1
			end
		end
		for _,patch in ipairs(arena.folder.Surface:GetChildren()) do
			if patch.PrimaryPart == patch.Dust and patch.Seam and patch.Scrap and #patch:GetChildren() == 3 then
				surfaces = surfaces + 1
			end
		end
		arena.folder:Destroy()
		expect.equal(blocked,0)
		expect.equal(slopes,6)
		expect.equal(surfaces,34)
		expect.equal(#arena.spots,12)
	end)

	t.test("the fourth dig is allowed and a fifth is rejected with spare cargo room", function()
		local run = {missionId="rubble_run", delivered=0, carrying={}, stats={Capacity=2}}
		for i=1,4 do
			expect.truthy(ares.CanDig(run))
			table.insert(run.carrying,i)
			if i < 4 then
				run.delivered = run.delivered + 1
				table.remove(run.carrying)
			end
		end
		expect.truthy(#run.carrying < run.stats.Capacity)
		expect.falsy(ares.CanDig(run))
		run.carrying = {}
		run.delivered = 4
		expect.falsy(ares.CanDig(run))
	end)
end
