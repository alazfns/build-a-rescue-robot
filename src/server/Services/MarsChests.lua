-- Spawn hangarındaki kilitli sandıklar. Ödül ve oran aynı tablodan gelir.
local Data = require(script.Parent.DataService)
local Progress = require(script.Parent.ProgressService)
local rng = Random.new()
local crates = {
	{"Kızıl Kum", 1, Color3.fromRGB(246,99,51), {
		{60,"1.200 para",Kind="cash",Amount=1200}, {30,"600 güç",Kind="power",Amount=600}, {10,"Boya",Kind="skin_crate"}}},
	{"Kutup Işığı", 2, Color3.fromRGB(46,224,199), {
		{45,"30 dk x2",Kind="boost_cash",Amount=30}, {35,"Efekt",Kind="effect_crate"}, {20,"Robot",Kind="bot_crate"}}},
	{"Phobos", 3, Color3.fromRGB(185,120,255), {
		{55,"Robot",Kind="bot_crate"}, {30,"Boya",Kind="skin_crate"}, {15,"Özel paket",Kind="special_crate"}}},
}
local function block(parent,name,cf,size,color,lit)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Color = name,true,size,cf,color
	p.Material = lit and Enum.Material.Neon or Enum.Material.Metal
	p.CollisionGroup = "Solid"
	p.Parent = parent
	return p
end

return function(notify,pushState)
	local cooldown = setmetatable({}, {__mode="k"})
	for i, crate in ipairs(crates) do
		local cf = CFrame.new((i-2)*20,2.2,-32)
		local body = block(workspace.Hub,crate[1],cf,Vector3.new(7,4,5),Color3.fromRGB(26,39,72))
		block(body,"Lid",cf*CFrame.new(0,2,0),Vector3.new(7.4,1.1,5.4),crate[3])
		for _,x in ipairs({-2.4,2.4}) do
			block(body,"Band",cf*CFrame.new(x,0.25,0),Vector3.new(0.42,4.6,5.5),crate[3])
		end
		block(body,"Lock",cf*CFrame.new(0,1,2.65),Vector3.new(1.4,1.4,0.55),Color3.fromRGB(255,195,51),true)
		local bb = Instance.new("BillboardGui")
		bb.Size,bb.StudsOffset,bb.MaxDistance = UDim2.fromOffset(182,92),Vector3.new(0,5.6,0),28
		bb.Parent = body
		local label = Instance.new("TextLabel")
		label.Size,label.BackgroundColor3,label.BackgroundTransparency = UDim2.fromScale(1,1),body.Color,0.12
		label.TextColor3,label.TextSize,label.Font = crate[3],15,Enum.Font.GothamBold
		local lines = {crate[1].."  •  "..crate[2].." 🔑"}
		for _,r in ipairs(crate[4]) do table.insert(lines, "%"..r[1].."   "..r[2]) end
		label.Text = table.concat(lines,"\n")
		label.Parent = bb
		Instance.new("UICorner",label)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name,prompt.ObjectText,prompt.ActionText = "MarsChest",crate[1],"Aç • "..crate[2].." 🔑"
		prompt.MaxActivationDistance,prompt.HoldDuration,prompt.RequiresLineOfSight = 10,0.65,false
		prompt.Parent = body
		prompt.Triggered:Connect(function(player)
			local char,data = player.Character,Data.Get(player)
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not data or not root or not hum or hum.Health <= 0 or (root.Position-body.Position).Magnitude > 12 then return end
			if (cooldown[player] or 0) > os.clock() then return end
			cooldown[player] = os.clock()+1
			if data.MarsKeys < crate[2] then
				notify(player,"key_short",{data.MarsKeys,crate[2]})
				return
			end
			local roll = rng:NextInteger(1,100)
			for _,r in ipairs(crate[4]) do
				roll = roll-r[1]
				if roll <= 0 then
					data.MarsKeys = data.MarsKeys-crate[2]
					player:SetAttribute("MarsKeys",data.MarsKeys)
					Progress.Grant(player,r)
					pushState(player)
					return
				end
			end
		end)
	end
end
