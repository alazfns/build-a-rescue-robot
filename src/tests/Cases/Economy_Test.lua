return function(t)
	local shared = game.ReplicatedStorage.Shared
	local config = require(shared.Config)
	local module = game.ServerScriptService.Server.Services.ReleaseFlags:Clone()
	local flags = require(module)
	local eq = t.expect.equal
	flags.Configure({MarsOpenWorld=true})
	local catalogs = flags.GetMarsCatalogs()
	local e, p, r = catalogs.Economy, catalogs.Planets, catalogs.Robots

	t.test("M2 old mode and other flags keep v2 prices", function()
		flags.Configure({MarsShop=true, MarsV6Writes=true})
		eq(flags.GetMarsCatalogs(), nil)
		eq(config.Tanks.scout.Price, 2500)
		eq(config.RebirthCost(0), 500)
		eq(config.LevelFromXp(40), 2)
		eq(config.BotIncome("glitch"), 37.5)
		eq(e.Tanks.scout.Price, 900)
		eq(e.Tanks.scout.Rescues, 14)
		eq(e.OfflineRate, 0)
		eq(#r.BotOrder, 21)
		eq(#r.Order, 7)
		for _, key in ipairs(config.TankOrder) do t.expect.truthy(e.Tanks[key]) end
	end)

	t.test("T09 duplicates and archive boundaries", function()
		local album, rng = {}, Random.new(38)
		for _, key in ipairs(r.Order) do
			for i = 1, 3 do
				local id = r.Pick(key, album, rng)
				eq(album[id], nil)
				eq(r.Bots[id].Rarity, key)
				album[id] = true
			end
			eq(album[r.Pick(key, album, rng)], true)
		end
		eq(r.ArchiveId(500, album), nil)
		album.glitch = nil
		eq(r.ArchiveId(499, album), nil)
		eq(r.ArchiveId(500, album), "glitch")
		eq(r.ArchiveId(501, album), nil)
		eq(album.glitch, nil)
	end)

	t.test("T10 one million draws and every boundary", function()
		local expected = {500,260,140,68,24,6,2}
		local counts, upper, mean = {}, 0, 0
		for i, key in ipairs(r.Order) do
			counts[key] = 0
			eq(r.TierAt(upper + 1), key)
			upper = upper + expected[i]
			eq(r.TierAt(upper), key)
			mean = mean + expected[i] * r.Tiers[key].Gold
		end
		eq(upper,1000)
		eq(mean,76260)
		for seed = 1, 10 do
			local rng = Random.new(seed)
			for i = 1, 100000 do
				local key = r.TierAt(rng:NextInteger(1,1000))
				counts[key] = counts[key] + 1
			end
			task.wait()
		end
		for i, key in ipairs(r.Order) do
			local n = expected[i] * 1000
			t.expect.truthy(math.abs(counts[key]-n) <= 5*math.sqrt(n*(1-expected[i]/1000)),key)
		end
		print("M2 Secret",counts.secret)
	end)

	t.test("T13 three gates and stale confirmation", function()
		for i, cost in ipairs({1440,2646,4356}) do
			local n = ({40,70,110})[i]
			local function quote(points, cash, markers, trial, current)
				return p.Quote("mars", current or i-1, i-1, points, cash, markers, trial)
			end
			eq(quote(n-1,cost,i,true),nil)
			eq(quote(n,cost-1,i,true),nil)
			eq(quote(n,cost,i-1,true),nil)
			eq(quote(n,cost,i,false),nil)
			eq(quote(n,cost,i,true),cost)
			eq(quote(n,cost,i,true,i),nil)
		end
		eq(e.Payout(60,1),63)
		eq(e.Percent(100),250)
	end)

	t.test("M2 planet totals and launch prices", function()
		local total = 0
		local costs = {2530,3250,4060,4960,5950,7030,8200,9460,10810}
		eq(#p.Order,10)
		for i, id in ipairs(p.Order) do
			local world = p.ById[id]
			eq(world.LaunchPrice,costs[i])
			for _, stage in ipairs(world.Stages) do total = total + stage.Rescues end
		end
		eq(total,3550)
		eq(p.ById.galaxy.Stages[3].Price,21609)
	end)

	t.test("T16 levels and exact thresholds", function()
		local levels = {1,2,4,5,10}
		for i, xp in ipairs({79,80,439,440,1440}) do eq(e.LevelFromXp(xp),levels[i]) end
		eq(e.XpAtLevel(25),7440)
	end)

	t.test("T17 overflow and T12 remaining credit", function()
		local cash, points = e.Credit(59990,60)
		eq(cash,60000)
		eq(points,50)
		cash, points = e.Credit(80000,60)
		eq(cash,80000)
		eq(points,60)
		eq(e.ProductionCents(20,40,1200),800)
		eq(e.ProductionCents(20,400,400),400)
	end)
	module:Destroy()
end
