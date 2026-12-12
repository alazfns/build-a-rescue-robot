local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Strings = require(game.ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Strings"))
local locale = game:GetService("LocalizationService").RobloxLocaleId:lower():sub(1, 2)
local function label(key, ...)
	return Strings.Get(locale, key, ...)
end

local gui = Instance.new("ScreenGui")
gui.Name = "RescuePreferences"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function rounded(box)
	local corners = Instance.new("UICorner")
	corners.CornerRadius = UDim.new(0, 9)
	corners.Parent = box
end

local button = Instance.new("TextButton")
button.Name = "GraphicsMode"
button.Position = UDim2.fromOffset(8, 4)
button.Size = UDim2.fromOffset(122, 44)
button.BackgroundColor3 = Color3.fromRGB(27, 37, 57)
button.TextColor3 = Color3.fromRGB(240, 244, 255)
button.TextSize = 13
button.Font = Enum.Font.GothamBold
button.Parent = gui
rounded(button)

local modes = { "auto", "low", "high" }
local index = 1
local lean = Input.TouchEnabled
local bloom = Lighting:WaitForChild("Bloom", 5) or Lighting:FindFirstChildOfClass("BloomEffect")
local function apply()
	local mode = modes[index]
	local reduced = mode == "low" or (mode == "auto" and lean)
	Lighting.GlobalShadows = not reduced
	if bloom then bloom.Enabled = not reduced end
	button.Text = label("graphics") .. " · " .. label(mode)
end
apply()

local seconds, frames, slowWindows, fastWindows = 0, 0, 0, 0
button.Activated:Connect(function()
	index = index % #modes + 1
	seconds, frames, slowWindows, fastWindows = 0, 0, 0, 0
	apply()
end)

RunService.RenderStepped:Connect(function(dt)
	if index ~= 1 or dt > 0.5 then return end
	seconds, frames = seconds + dt, frames + 1
	if seconds < 2 then return end
	local fps = frames / seconds
	slowWindows = fps < 48 and slowWindows + 1 or 0
	fastWindows = fps >= 58 and fastWindows + 1 or 0
	if not lean and slowWindows >= 2 then
		lean = true
		apply()
	elseif lean and not Input.TouchEnabled and fastWindows >= 8 then
		lean = false
		fastWindows = 0
		apply()
	end
	seconds, frames = 0, 0
end)

local event = Instance.new("Frame")
event.Name = "CommunityProgress"
event.Position = UDim2.fromOffset(8, 52)
event.Size = UDim2.fromOffset(160, 30)
event.BackgroundColor3 = button.BackgroundColor3
event.Parent = gui
rounded(event)
local fill = Instance.new("Frame")
fill.BorderSizePixel = 0
fill.BackgroundColor3 = Color3.fromRGB(37, 123, 103)
fill.Parent = event
rounded(fill)
local caption = Instance.new("TextLabel")
caption.Size = UDim2.fromScale(1, 1)
caption.BackgroundTransparency = 1
caption.TextColor3 = button.TextColor3
caption.Font = button.Font
caption.TextSize = 13
caption.Parent = event
local function updateEvent()
	local goal = workspace:GetAttribute("RescueGoal") or 0
	local count = workspace:GetAttribute("RescueCount") or 0
	event.Visible = goal > 0
	if goal > 0 then
		fill.Size = UDim2.fromScale(math.clamp(count / goal, 0, 1), 1)
		caption.Text = label("community_goal", count, goal)
	end
end
workspace:GetAttributeChangedSignal("RescueCount"):Connect(updateEvent)
workspace:GetAttributeChangedSignal("RescueGoal"):Connect(updateEvent)
updateEvent()
