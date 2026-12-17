return function(t)
	local shared = game.ReplicatedStorage.Shared
	local Config = require(shared.Config)
	local Inventory = require(shared.HotbarInventory)
	local expect = t.expect
	local function bots(n)
		local owned = {}
		for i=1,n do owned[Config.BotOrder[i]] = 1 end
		return owned
	end

	local sorted = {
		"nebula","glitch","omega_core", "phantom","aurora","titan_bot",
		"atlas","ember","nova", "frost","drill","volt",
		"beacon","scout_bot","medic", "gizmo","sprocket","piston", "bolt","rusty","tinker",
	}
	for _,case in ipairs({{0,0},{1,1},{5,1},{6,2},{21,5}}) do
		t.test("sorted inventory, paging and selection with "..case[1].." types",function()
			local owned = bots(case[1])
			local bar = Inventory.new("tr")
			bar:update(owned,{})
			expect.equal(bar.pages,case[2])
			expect.equal(#bar.entries,case[1])
			local order = {}
			for _,id in ipairs(sorted) do
				if owned[id] then table.insert(order,id) end
			end
			expect.falsy(bar:turn(-1))
			for page=1,bar.pages do
				if page > 1 then
					local selected = bar.selected
					expect.truthy(bar:turn(1))
					bar:update(owned,{})
					expect.equal(bar.page,page)
					expect.equal(bar.selected,selected)
				end
				for i=1,5 do
					local expected = order[(page-1)*5+i]
					expect.equal(bar:at(i),expected)
					local previous = bar.selected
					bar:selectSlot(i)
					expect.equal(bar.selected,expected or previous)
				end
			end
			expect.falsy(bar:turn(1))
			if case[1] == 0 then
				bar:selectSlot(1)
				expect.equal(bar.selected,nil)
			else
				local last = (case[1]-1)%5+1
				bar:selectSlot(last)
				expect.equal(bar.selected,nil)
				bar:selectSlot(last)
				bar:update(owned,{["1"]=bar.selected})
				expect.equal(bar.selected,nil)
				expect.equal(bar.pages,math.ceil((case[1]-1)/5))
				if bar.pages > 0 then expect.truthy(bar:at(1)) end
			end
		end)
	end

	t.test("new pickup comes into view and placing one copy keeps the other",function()
		local bar = Inventory.new("en")
		local owned = bots(21)
		owned.tinker = 2
		bar:update(owned,{},"tinker")
		expect.equal(bar.page,5)
		expect.equal(bar:at(1),"tinker")
		bar:update(owned,{["1"]="tinker"})
		expect.equal(bar.selected,"tinker")
		expect.equal(bar.counts.tinker,1)
		expect.equal(bar.entries[1],"glitch")
		expect.equal(bar.entries[2],"nebula")
	end)
end
