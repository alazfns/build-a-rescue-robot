-- Profil kilidini ve gerçekten kaydedilen veriyi bellek içi bir depoyla sına.
return function(t)
	local config = require(game.ReplicatedStorage.Shared.Config)
	local modules = Instance.new("Folder")
	modules.Parent = script
	for _, name in ipairs({ "DataService", "BaseService", "RobotService" }) do
		local module = game.ServerScriptService.Server.Services[name]:Clone()
		module.Parent = modules
	end
	local dataService = require(modules.DataService)
	local bases = require(modules.BaseService)
	local expect = t.expect
	-- Test arsaları gerçek oyuncuların çalışma alanına eklenmez.
	local sandbox = Instance.new("Folder")
	bases.Build(sandbox)
	local function stand(player,index)
		local plot = sandbox.Bases.Plot1
		local pad = plot:FindFirstChild("Pad" .. index,true)
		player.Character.HumanoidRootPart.Position = pad.Position + Vector3.new(0,3,0)
	end
	local function visit(player)
		player.DisplayName = "Test"
		player.Character = Instance.new("Model")
		local root = Instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.Parent = player.Character
		bases.PlayerAdded(player)
	end
	local function load(raw)
		local player = { UserId = 1, Parent = true, Name = "Test" }
		local store = { value = { Data = raw } }
		function store:UpdateAsync(_, transform)
			self.value = transform(table.clone(self.value))
			return self.value
		end
		return player, dataService.Load(player, store, {}).data, store
	end

	t.test("Mars keys and rescue milestones survive an in-memory save", function()
		local player, data, store = load()
		data.MarsKeys = 3
		data.Challenges = { day = {period=20000,count=8}, week = {period=2857,count=35} }
		dataService.Release(player)
		local restored = dataService.Load(player,store,{}).data
		expect.equal(restored.MarsKeys,3)
		expect.equal(restored.Challenges.day.count,8)
		expect.equal(restored.Challenges.week.count,35)
		expect.equal(restored.Challenges.week.period,2857)
	end)

	t.test("fresh players get eight free slots and cannot use locked floors", function()
		local player, data = load()
		data.Bots.bolt = 2
		expect.equal(data.Base.Floors, 1)
		expect.equal(bases.Slots(player), 8)
		visit(player)
		expect.falsy(bases.Place(player, "bolt", 8).ok)
		stand(player,8)
		expect.truthy(bases.Place(player, "bolt", 8).ok)
		expect.falsy(bases.Place(player, "bolt", 9).ok)
		expect.falsy(bases.Place(player, "bolt", 26).ok)
		expect.equal(bases.Income(player), config.BotIncome("bolt"))
		bases.PlayerRemoving(player)
	end)

	t.test("legacy purchased slots and placements keep their indices", function()
		local player, data = load({
			Bots = { bolt = 2 }, Base = { SlotsBought = 4, Bank = 75, Placed = { ["1"] = "bolt", ["8"] = "bolt" } },
		})
		expect.equal(data.Base.SlotsBought, 4)
		expect.equal(bases.Slots(player), 8)
		expect.equal(data.Base.Placed["8"], "bolt")
		expect.equal(data.Base.Bank, 75)
	end)

	t.test("old capacity above eight includes rebirth and premium bonuses", function()
		for _, raw in ipairs({
			{ Rebirths = 3, Base = { SlotsBought = 4 } },
			{ Cosmetics = { Owned = { paint_mvp = true } }, Base = { SlotsBought = 1 } },
			{ Base = { Slots = 9 } },
		}) do
			local player, data = load(raw)
			expect.equal(data.Base.Floors, 2)
			expect.equal(bases.Slots(player), 16)
			expect.equal(data.Cash, config.StartingCash)
		end
	end)

	t.test("legacy placements unlock floor two without duplicating inventory", function()
		local player, data = load({ Bots = { bolt = 2 }, Base = {
			Placed = { [9] = "bolt", ["16"] = "bolt", ["17"] = "bolt" },
		} })
		expect.equal(bases.Slots(player), 16)
		expect.equal(data.Base.Placed["9"], "bolt")
		expect.equal(data.Base.Placed["16"], "bolt")
		expect.falsy(data.Base.Placed["17"])
		expect.falsy(bases.Place(player, "bolt", 1).ok)
	end)

	t.test("floor purchases are sequential, affordable, and charged once", function()
		local player, data = load()
		local cost2, cost3 = config.BaseFloors[2].Price, config.BaseFloors[3].Price
		data.Cash = cost2 - 1
		expect.equal(bases.UnlockFloor(player, 2).msg, "floor_funds")
		expect.equal(data.Cash, cost2 - 1)
		data.Cash = cost2 + cost3
		expect.falsy(bases.UnlockFloor(player, 3).ok)
		data.Rebirths = 1
		expect.equal(bases.UnlockFloor(player,2).msg,"floor_rebirths")
		expect.equal(data.Cash,cost2+cost3)
		data.Rebirths = 2
		expect.truthy(bases.UnlockFloor(player, 2).ok)
		expect.falsy(bases.UnlockFloor(player, 2).ok)
		expect.equal(data.Cash, cost3)
		expect.equal(bases.Slots(player), 16)
		data.Rebirths = 3
		expect.equal(bases.UnlockFloor(player,3).msg,"floor_rebirths")
		data.Rebirths = 4
		expect.truthy(bases.UnlockFloor(player, 3).ok)
		expect.equal(bases.Slots(player), 26)
		expect.falsy(bases.UnlockFloor(player, 4).ok)
		expect.equal(data.Cash, 0)
	end)

	t.test("all three floors survive save and reload and pay until removal", function()
		local player, data, store = load({ Base = { Floors = 3 }, Bots = { bolt = 3 } })
		visit(player)
		for _, i in ipairs({ 1, 9, 26 }) do
			stand(player,i)
			expect.truthy(bases.Place(player, "bolt", i).ok)
		end
		expect.falsy(bases.Place(player, "bolt", 27).ok)
		dataService.Release(player)
		local saved = dataService.Load(player, store, {}).data
		expect.equal(saved.Base.Floors, 3)
		expect.equal(saved.Base.Placed["26"], "bolt")
		expect.equal(bases.Income(player), 3 * config.BotIncome("bolt"))
		expect.falsy(bases.Remove(player,9).ok)
		stand(player,9)
		expect.truthy(bases.Remove(player, 9).ok)
		expect.equal(bases.Income(player), 2 * config.BotIncome("bolt"))
	end)

	t.test("new saves cannot grant floors through locked or excess placements", function()
		local player, data = load({ Bots = { bolt = 1 }, Base = {
			Floors = 1, Placed = { ["1"] = "bolt", ["2"] = "bolt", ["9"] = "bolt" },
		} })
		expect.equal(bases.Slots(player), 8)
		expect.equal(data.Base.Placed["1"], "bolt")
		expect.falsy(data.Base.Placed["2"])
		expect.falsy(data.Base.Placed["9"])
	end)
	modules:Destroy()
end
