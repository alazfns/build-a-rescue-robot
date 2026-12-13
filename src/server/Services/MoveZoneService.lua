-- Yaya hareketini sunucu konumuna göre ayarla. Araç ve görev hareketine dokunma.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local MissionService = require(script.Parent.MissionService)

local MoveZoneService = {}
local settings = Config.MoveZones
local jumping = Enum.HumanoidStateType.Jumping

local function contains(position)
	for _, zone in pairs(settings.Zones) do
		local min, max = zone.Min, zone.Max
		if position.X >= min.X and position.X <= max.X
			and position.Y >= min.Y and position.Y <= max.Y
			and position.Z >= min.Z and position.Z <= max.Z then
			return true
		end
	end
	return false
end

function MoveZoneService.Update(player)
	local character = player.Character
	if not character or character:GetAttribute("Driving") or MissionService.GetRun(player) then
		return
	end
	local human = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not human or not root or human.Health <= 0 then
		return
	end

	local inZone = contains(root.Position)
	local canJump = not (inZone and settings.DisableJump)
	local speed = inZone and settings.WalkSpeed or settings.NormalWalkSpeed
	local jumpPower = canJump and StarterPlayer.CharacterJumpPower or 0
	local jumpHeight = canJump and StarterPlayer.CharacterJumpHeight or 0
	if human.WalkSpeed ~= speed then human.WalkSpeed = speed end
	if human.JumpPower ~= jumpPower then human.JumpPower = jumpPower end
	if human.JumpHeight ~= jumpHeight then human.JumpHeight = jumpHeight end
	if human:GetStateEnabled(jumping) ~= canJump then human:SetStateEnabled(jumping, canJump) end
	if character:GetAttribute("InMoveZone") ~= inZone then
		character:SetAttribute("InMoveZone", inZone)
	end
end

function MoveZoneService.Start()
	task.spawn(function()
		while true do
			task.wait(0.1)
			for _, player in ipairs(Players:GetPlayers()) do
				MoveZoneService.Update(player)
			end
		end
	end)
end

return MoveZoneService
