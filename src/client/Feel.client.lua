-- Feel: oyun hissi için kamera sarsıntısı (12 Aralık 2026, Claude).
-- Kütüphane: Sleitnick/RbxCameraShaker (MIT), src/shared/Vendor/CameraShaker.
-- Yalnız istemcide, yalnız kamerayı oynatır; oyun durumuna dokunmaz.
--
-- Ne zaman sarsılır:
--   * Görev başarıyla bitti (MissionEnded, reason = "complete"): kısa, hafif.
--   * Enkaz temizlendi (debris_cleared): çok hafif.
--   * Epik ve üstü robot kurtarıldı (x_bot): nadirlik arttıkça güçlü.
--   * Rebirth yapıldı (leaderstats.Rebirths arttı): en güçlü.
-- Kapatma: sistemde "hareketi azalt" açıksa sarsıntı yok. Performans modunda (telefon) yarı güç.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CameraShaker = require(Shared:WaitForChild("Vendor"):WaitForChild("CameraShaker"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local SCALE = UserInputService.TouchEnabled and 0.6 or 1

local function reducedMotion()
	local ok, v = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return ok and v == true
end

-- Sarsıntı varsayılan kameranın hemen ardından eklenir (Camera + 1).
-- Varsayılan kamera bir sonraki karede yeni açısını mevcut CFrame'den hesapladığı için,
-- eklenen sarsıntı o çalışmadan önce (Camera - 1) geri alınır. Geri alınmazsa birikir:
-- Studio ölçümünde kamera rebirth sarsıntısından sonra 77° kaymış kalmıştı (12 Aralık).
local applied = CFrame.identity
RunService:BindToRenderStep("FeelUnshake", Enum.RenderPriority.Camera.Value - 1, function()
	local cam = workspace.CurrentCamera
	if cam and applied ~= CFrame.identity then
		cam.CFrame = cam.CFrame * applied:Inverse()
	end
	applied = CFrame.identity
end)
local shaker = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(shakeCf)
	local cam = workspace.CurrentCamera
	if cam then
		cam.CFrame = cam.CFrame * shakeCf
		applied = shakeCf
	end
end)
shaker:Start()

-- magnitude, roughness, fadeIn, fadeOut
local function shake(mag, rough, fadeIn, fadeOut)
	if reducedMotion() then
		return
	end
	shaker:ShakeOnce(mag * SCALE, rough, fadeIn, fadeOut)
end

-- Test kancası (Studio'da execute_luau ile): player:SetAttribute("FeelTest", "rebirth")
local PRESET = {
	complete = function()
		shake(1.6, 8, 0.05, 0.5)
	end,
	debris = function()
		shake(0.8, 10, 0.03, 0.3)
	end,
	rebirth = function()
		shake(4, 9, 0.1, 1.4)
	end,
}
local RARE = { epic = 1.5, legendary = 2.4, mythic = 3.2, secret = 4.2 }
local function rarityShake(rarity)
	local mag = RARE[rarity]
	if mag then
		shake(mag, 7, 0.08, 0.9)
	end
end

Remotes:WaitForChild("MissionEnded").OnClientEvent:Connect(function(s)
	if type(s) == "table" and s.reason == "complete" then
		PRESET.complete()
	end
end)

Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(key, args)
	if key == "debris_cleared" then
		PRESET.debris()
	elseif key == "x_bot" and type(args) == "table" then
		local def = Config.Bots[args[1]]
		rarityShake(args[2] or (def and def.Rarity))
	end
end)

task.spawn(function()
	local ls = player:WaitForChild("leaderstats", 60)
	local rb = ls and ls:WaitForChild("Rebirths", 60)
	if not rb then
		return
	end
	-- Kayıt yüklenince değer 0'dan gerçek sayıya atlar; bu ilk atlama rebirth değildir.
	-- Bu yüzden ilk 8 saniyedeki artışlar sarsıntı yapmaz.
	local armedAt = os.clock() + 8
	local last = rb.Value
	rb.Changed:Connect(function(v)
		if v > last and os.clock() >= armedAt then
			PRESET.rebirth()
		end
		last = v
	end)
end)

player:GetAttributeChangedSignal("FeelTest"):Connect(function()
	if not RunService:IsStudio() then
		return
	end
	local v = player:GetAttribute("FeelTest")
	if PRESET[v] then
		PRESET[v]()
	elseif RARE[v] then
		rarityShake(v)
	end
end)
