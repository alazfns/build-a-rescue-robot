-- Mars sürüş XP’si yalnız sunucunun ölçtüğü aktif görev saniyelerinde verilir.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local MissionService = require(script.Parent.MissionService)

local TrainingService = {}
TrainingService.OnChanged = function() end
TrainingService.OnNotify = function() end
TrainingService.OnLevelUp = function() end
TrainingService.GetMult = function()
	return 1
end
TrainingService.OnTrainTick = function() end -- (player) günlük görev sayacı

function TrainingService.Drive(player)
	local data = DataService.Get(player)
	local run = MissionService.GetRun(player)
	if not data or not run or run.completed or run.ended then return end
	TrainingService.OnTrainTick(player)
	local mult = TrainingService.GetMult(player)
	local changed = false
	for _, stat in ipairs(Config.StatOrder) do
		local st, def = data.Stats[stat], Config.Stats[stat]
		if st.Level < def.Max then
			local rate = Config.TrainRate(stat, data.Equipped, data.TotalRescued, mult)
			st.Xp = st.Xp + rate
			local need = Config.XpToNext(st.Level)
			if st.Xp >= need then
				st.Xp = st.Xp - need
				st.Level = st.Level + 1
				if st.Level >= def.Max then st.Xp = 0 end
				TrainingService.OnLevelUp(player, stat)
				changed = true
			end
		end
	end
	if changed then
		TrainingService.OnNotify(player, "drive_level", { Config.RobotLevel(data.Stats) })
		TrainingService.OnChanged(player)
	end
end

return TrainingService
