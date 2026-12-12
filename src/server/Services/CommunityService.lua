-- Ortak kurtarma etkinliğinin sayaçları yalnız bu sunucuda yaşar.
local Players = game:GetService("Players")
local Data = require(script.Parent.DataService)
local Config = require(game.ReplicatedStorage.Shared.Config)
local settings = Config.Community
local Community = {}
local deadline = os.clock() + settings.Interval
local active, count, boostUntil = false, 0, 0
local shares = {}

local function broadcast()
	workspace:SetAttribute("RescueGoal", active and settings.Goal or 0)
	workspace:SetAttribute("RescueCount", count)
end

function Community.Begin()
	active, count, shares = true, 0, {}
	deadline = os.clock() + settings.Duration
	broadcast()
end

function Community.TrainingMultiplier()
	return os.clock() < boostUntil and 1.5 or 1
end

function Community.Deliver(player, amount)
	if not active or os.clock() >= deadline then return end
	count = count + amount
	shares[player.UserId] = (shares[player.UserId] or 0) + amount
	if count >= settings.Goal then
		active = false
		boostUntil = os.clock() + 600
		deadline = os.clock() + settings.Interval
		for _, member in ipairs(Players:GetPlayers()) do
			local data = Data.Get(member)
			local contribution = shares[member.UserId]
			if data and contribution then
				local reward = settings.BasePay + contribution * settings.PerRobot
				data.Cash = data.Cash + reward
				Community.Notify(member, "community_paid", {reward})
				Community.Changed(member)
			end
		end
	end
	broadcast()
end

function Community.Start(notify, changed)
	Community.Notify, Community.Changed = notify, changed
	broadcast()
	task.spawn(function()
		while true do
			task.wait(math.clamp(deadline - os.clock(), 0.2, 1))
			if os.clock() >= deadline then
				if active then
					active = false
					deadline = os.clock() + settings.Interval
					broadcast()
				else
					Community.Begin()
				end
			end
		end
	end)
end

return Community
