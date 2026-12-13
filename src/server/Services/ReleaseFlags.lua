-- Mars özellikleri için karar sunucudaki başlangıç ayarından alınır.
local ReleaseFlags = {}
local enabled = {}

function ReleaseFlags.Configure(defaults)
	local snapshot = {}
	for name, value in pairs(defaults or {}) do
		if value == true then
			snapshot[name] = true
		end
	end
	enabled = snapshot
end

function ReleaseFlags.IsEnabled(name)
	return enabled[name] == true
end

-- Yeni servisler bu kapıdan katalogları alır. v2.0 modunda yükleme yok.
function ReleaseFlags.GetMarsCatalogs()
	if not ReleaseFlags.IsEnabled("MarsOpenWorld") then return nil end
	local shared = game:GetService("ReplicatedStorage").Shared
	return {
		Economy = require(shared.EconomyConfig),
		Robots = require(shared.RobotCatalog),
		Planets = require(shared.PlanetCatalog),
	}
end

return ReleaseFlags
