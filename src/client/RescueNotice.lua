-- Tek bildirim alanı, en fazla iki satır. Dokunma hedeflerini kapatmaz.
local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local tween = game:GetService("TweenService")
local gui = Instance.new("ScreenGui")
gui.Name,gui.ResetOnSpawn,gui.DisplayOrder = "RescueNotices",false,55
gui.Parent = pg
local rail = Instance.new("Frame")
rail.BackgroundTransparency = 1
rail.Size = UDim2.new(0.30,0,0,60)
rail.AnchorPoint = Vector2.new(1,1)
rail.Position = UDim2.new(1,-12,0.5,-42)
rail.Parent = gui
local bounds = Instance.new("UISizeConstraint",rail)
bounds.MaxSize = Vector2.new(260,60)
local list = Instance.new("UIListLayout",rail)
list.VerticalAlignment = Enum.VerticalAlignment.Bottom
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Padding = UDim.new(0,4)
local rows,serial = {},0
local function remove(label)
	local index = table.find(rows,label)
	if index then table.remove(rows,index) end
	label:Destroy()
end
return function(message, tint)
	if not message or message == "" then return end
	for _,label in ipairs(rows) do
		if label.Text == message then return end
	end
	if #rows >= 2 then remove(rows[1]) end
	serial = serial+1
	local label = Instance.new("TextLabel")
	label.LayoutOrder = serial
	label.Size = UDim2.new(1,0,0,28)
	label.BackgroundColor3 = Color3.fromRGB(13,26,49)
	label.BackgroundTransparency = 0.19
	label.TextColor3 = Color3.fromRGB(245,251,255)
	label.Font = Enum.Font.GothamBold
	label.TextScaled,label.TextWrapped = true,true
	label.Text = message
	Instance.new("UICorner",label).CornerRadius = UDim.new(0,9)
	local pad = Instance.new("UIPadding",label)
	pad.PaddingLeft,pad.PaddingRight = UDim.new(0,9),UDim.new(0,7)
	pad.PaddingTop,pad.PaddingBottom = UDim.new(0,3),UDim.new(0,3)
	Instance.new("UITextSizeConstraint",label).MaxTextSize = 13
	local line = Instance.new("UIStroke",label)
	line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	line.Color,line.Transparency = tint or Color3.fromRGB(68,223,234),0.3
	label.Parent = rail
	table.insert(rows,label)
	task.delay(2.7,function()
		if not label.Parent then return end
		tween:Create(label,TweenInfo.new(0.28),{TextTransparency=1,BackgroundTransparency=1}):Play()
		tween:Create(line,TweenInfo.new(0.28),{Transparency=1}):Play()
		task.wait(0.3)
		if label.Parent then remove(label) end
	end)
end
