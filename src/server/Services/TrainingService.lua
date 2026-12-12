-- TrainingService: AFK eğitim istasyonları (robot istasyonun üstünde durdukça o özellik XP toplar).
-- v2.0: eski "oturum hediyeleri", "işçi robot maaşı" ve "günlük para serisi" kaldırıldı.
--  * Oturum hediyeleri → günlük oynama süresi ödülleri (ProgressService, gün boyu kalıcı).
--  * İşçi robot maaşı → robot üssü pasif geliri (BaseService).
--  * Günlük para serisi → haftalık giriş ödülleri (ProgressService).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local WorldService = require(script.Parent.WorldService)
local MissionService = require(script.Parent.MissionService)

local TrainingService = {}
TrainingService.OnChanged = function() end
TrainingService.OnNotify = function() end
TrainingService.OnTraining = function() end
TrainingService.OnLevelUp = function() end
TrainingService.GetMult = function()
	return 1
end
TrainingService.OnTrainTick = function() end -- (player) günlük görev sayacı

local training = {}

function TrainingService.PlayerAdded()
end

function TrainingService.PlayerRemoving(player)
	training[player] = nil
end

local function tickPlayer(player)
	local data = DataService.Get(player)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not data or not hrp or not hum or hum.Health <= 0 then
		return
	end

	local stat = (not MissionService.GetRun(player)) and WorldService.StationAt(hrp.Position) or nil
	if not stat then
		if training[player] then
			training[player] = nil
			TrainingService.OnTraining(player, nil)
		end
		return
	end
	training[player] = stat
	local st = data.Stats[stat]
	local def = Config.Stats[stat]
	local rate = Config.TrainRate(stat, data.Equipped, data.TotalRescued, TrainingService.GetMult(player))
	TrainingService.OnTrainTick(player)
	local leveled = false
	if st.Level < def.Max then
		st.Xp = st.Xp + rate
		local need = Config.XpToNext(st.Level)
		if st.Xp >= need then
			st.Xp = st.Xp - need
			st.Level = st.Level + 1
			leveled = true
			if st.Level >= def.Max then
				st.Xp = 0
			end
		end
	end
	TrainingService.OnTraining(player, {
		stat = stat,
		level = st.Level,
		max = def.Max,
		xp = st.Xp,
		need = Config.XpToNext(st.Level),
		rate = rate,
	})
	if leveled then
		TrainingService.OnNotify(player, "level_up", { stat, st.Level })
		MissionService.ApplyHubStats(player)
		TrainingService.OnLevelUp(player, stat)
		TrainingService.OnChanged(player)
	end
end

function TrainingService.Start()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local ok, err = pcall(tickPlayer, player)
				if not ok then
					warn("[Training] " .. tostring(err))
				end
			end
		end
	end)
end

return TrainingService
