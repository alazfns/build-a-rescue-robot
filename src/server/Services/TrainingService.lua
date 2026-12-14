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
	-- Her sürüş saniyesinde yalnız en düşük seviyeli bir özellik ilerler.
	local target
	for _, stat in ipairs(Config.StatOrder) do
		local st = data.Stats[stat]
		if st.Level < Config.Stats[stat].Max and (not target or st.Level < data.Stats[target].Level) then
			target = stat
		end
	end
	if not target then return end
	local st = data.Stats[target]
	st.Xp = st.Xp + Config.TrainRate(target, data.Equipped, data.TotalRescued, mult)
	local need = Config.XpToNext(st.Level)
	if st.Xp >= need then
		st.Xp = st.Xp - need
		st.Level = st.Level + 1
		if st.Level >= Config.Stats[target].Max then st.Xp = 0 end
		TrainingService.OnLevelUp(player, target)
		TrainingService.OnNotify(player, "drive_level", { Config.RobotLevel(data.Stats) })
		TrainingService.OnChanged(player)
	end
end

return TrainingService
