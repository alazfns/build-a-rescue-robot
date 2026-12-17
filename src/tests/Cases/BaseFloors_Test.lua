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
		Instance.new("Humanoid", player.Character)
		bases.PlayerAdded(player)
	end
	local function load(raw, userId)
		local player = { UserId = userId or 1, Parent = true, Name = "Test" }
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

	t.test("fractional bank balance survives release and reload", function()
		local player, data, store = load({
			Bots = { bolt = 1 }, Base = { Floors = 1, Bank = 1234, Placed = { ["1"] = "bolt" } },
		})
		visit(player)
		bases.Accrue(player)
		local balance = data.Base.Bank
		bases.PlayerRemoving(player)
		dataService.Release(player)
		player.Character:Destroy()
		local restored = dataService.Load(player, store, {}).data
		dataService.Release(player)
		expect.equal(balance, 1234 + config.BotIncome("bolt"))
		expect.equal(restored.Base.Bank, balance)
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

	t.test("visiting another stand cannot change either inventory, bank survives rejoin", function()
		local owner, data, store = load()
		local guest, other = load(nil, 2)
		visit(owner)
		visit(guest)
		data.Bots.bolt, other.Bots.bolt = 1, 1
		stand(owner, 1)
		expect.truthy(bases.Place(owner, "bolt", 1).ok)
		stand(guest, 1)
		expect.falsy(bases.Remove(guest, 1).ok)
		stand(guest, 2)
		expect.falsy(bases.Place(guest, "bolt", 2).ok)
		expect.equal(other.Base.Placed["2"], nil)
		expect.equal(data.Base.Placed["1"], "bolt")
		data.Base.Bank = 1234
		bases.PlayerRemoving(owner)
		dataService.Release(owner)
		local saved = dataService.Load(owner, store, {}).data
		expect.equal(saved.Base.Bank, 1234)
		expect.equal(saved.Base.Placed["1"], "bolt")
		bases.PlayerRemoving(guest)
		dataService.Release(guest)
		dataService.Release(owner)
		owner.Character:Destroy()
		guest.Character:Destroy()
	end)

	t.test("stand actions stop on boarding or death even at the pad", function()
		local player, data = load()
		visit(player)
		data.Bots.bolt = 2
		stand(player, 1)
		expect.truthy(bases.Place(player, "bolt", 1).ok)
		for _, state in ipairs({"driving", "dead"}) do
			player.Character:SetAttribute("Driving", state == "driving")
			if state == "dead" then player.Character.Humanoid.Health = 0 end
			stand(player, 1)
			expect.falsy(bases.Remove(player, 1).ok)
			stand(player, 2)
			expect.falsy(bases.Place(player, "bolt", 2).ok)
			expect.equal(data.Base.Placed["1"], "bolt")
			expect.equal(data.Base.Placed["2"], nil)
		end
		bases.PlayerRemoving(player)
		dataService.Release(player)
		player.Character:Destroy()
	end)

	t.test("only a spare owned robot can be carried and a stand accepts it once", function()
		local player, data = load()
		visit(player)
		local plot = sandbox.Bases.Plot1
		data.Bots.bolt = 1
		expect.falsy(bases.Carry(player,"unknown"))
		expect.falsy(bases.Carry(player,"nova"))
		player.Character:SetAttribute("Driving",true)
		expect.falsy(bases.Carry(player,"bolt"))
		player.Character:SetAttribute("Driving",nil)
		expect.truthy(bases.Carry(player,"bolt"))
		expect.equal(player.Character:GetAttribute("CarriedBot"),"bolt")
		expect.truthy(bases.Carry(player,nil))
		expect.equal(player.Character:GetAttribute("CarriedBot"),nil)
		expect.truthy(bases.Carry(player,"bolt"))
		player.Character.HumanoidRootPart.Position = plot.Pad1.Position + Vector3.new(0,20,0)
		expect.equal(bases.Place(player,"bolt",9).msg,"base_slot_locked")
		stand(player,1)
		expect.truthy(bases.Place(player,"bolt",1).ok)
		expect.equal(plot.Pad1:GetAttribute("Occupant"),"bolt")
		expect.equal(player.Character:GetAttribute("CarriedBot"),nil)
		expect.falsy(bases.Carry(player,"bolt"))
		expect.equal(bases.Place(player,"bolt",1).msg,"base_pad_occupied")
		expect.truthy(bases.Remove(player,1).ok)
		expect.equal(plot.Pad1:GetAttribute("Occupant"),nil)
		bases.PlayerRemoving(player)
		player.Character:Destroy()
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
		local plot = sandbox.Bases.Plot1
		for i=1,26 do
			local pad = plot:FindFirstChild("Pad"..i,true)
			expect.equal(pad.RobotSlotPrompt:GetAttribute("Slot"),i)
			expect.falsy(pad.CanCollide)
		end
		expect.falsy(plot.Entry2.CanCollide)
		expect.falsy(plot.Entry3.CanCollide)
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
