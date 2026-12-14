-- Roblox kamera kontrolü dönüş ve duvar yakınlaşmasını yönetir.
local player = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local zoom = require(shared:WaitForChild("Config")).CameraZoom

local function apply()
	if player.CameraMinZoomDistance ~= zoom.Min then player.CameraMinZoomDistance = zoom.Min end
	if player.CameraMaxZoomDistance ~= zoom.Max then player.CameraMaxZoomDistance = zoom.Max end
end
player:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(apply)
player:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(apply)
player.CharacterAdded:Connect(apply)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(apply)
apply()

-- Kamera denetleyicisi değişirken önceki uzaklığın korunmasını engelle.
RunService:BindToRenderStep("RescueCameraLimit", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = workspace.CurrentCamera
	local character = player.Character
	if not camera or not character or camera.CameraType == Enum.CameraType.Scriptable then return end
	local subject = camera.CameraSubject
	if not subject or not subject:IsDescendantOf(character) then return end
	local cf = camera.CFrame
	local delta = cf.Position - camera.Focus.Position
	local distance = delta.Magnitude
	if distance > zoom.Max + 0.001 then
		camera.CFrame = cf - delta * ((distance - zoom.Max) / distance)
	end
end)
