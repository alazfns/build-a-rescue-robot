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

return ReleaseFlags
