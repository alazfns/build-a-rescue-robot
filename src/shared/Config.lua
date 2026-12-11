-- Config: oyunun bütün denge değerleri tek yerde.
-- Sunucu ve istemci ikisi de okur; para/ödül kararını yalnız sunucu verir.

local Config = {}

Config.Version = "0.2.0"
Config.StartingCash = 350
Config.MaxPlayers = 8

Config.Slots = { "Drive", "Motor", "Tool", "Battery", "Utility" }

Config.DefaultEquipped = {
	Drive = "road_wheels",
	Motor = "basic_motor",
	Tool = "rescue_claw",
	Battery = "power_cell",
	Utility = "no_utility",
}

-- Hareket çarpanları: GroundMult düz zemin, RubbleMult enkaz, WaterMult sığ su.
-- ClimbBonus: tırmanma açısına ek derece. PowerBonus: enkaz temizleme gücüne ek. Floats: derin suya girebilir.
Config.Parts = {
	-- Drive
	road_wheels = {
		Slot = "Drive", Order = 1, Price = 0, Name = "Road Wheels",
		GroundMult = 1.0, RubbleMult = 0.55, WaterMult = 0.6, ClimbBonus = 0,
		Desc = { en = "Balanced all-round movement.", tr = "Dengeli hareket." },
	},
	crawler_tracks = {
		Slot = "Drive", Order = 2, Price = 450, Name = "Crawler Tracks",
		GroundMult = 0.95, RubbleMult = 0.95, WaterMult = 0.5, ClimbBonus = 10,
		Desc = { en = "Grip on rubble, climbs steep piles.", tr = "Enkazda tutunur, dik tepelere tırmanır." },
	},
	amphibious_floats = {
		Slot = "Drive", Order = 3, Price = 750, Name = "Amphibious Floats",
		GroundMult = 0.9, RubbleMult = 0.5, WaterMult = 1.0, ClimbBonus = -4, Floats = true,
		Desc = { en = "Crosses deep water.", tr = "Derin sudan geçer." },
	},

	-- Motor
	basic_motor = {
		Slot = "Motor", Order = 1, Price = 0, Name = "Basic Motor", Speed = 18,
		Desc = { en = "Reliable starter motor.", tr = "Güvenilir başlangıç motoru." },
	},
	turbo_motor = {
		Slot = "Motor", Order = 2, Price = 600, Name = "Turbo Motor", Speed = 26,
		Desc = { en = "Faster rescues.", tr = "Daha hızlı kurtarma." },
	},
	ion_motor = {
		Slot = "Motor", Order = 3, Price = 1600, Name = "Ion Motor", Speed = 34,
		Desc = { en = "Top speed technology.", tr = "En yüksek hız teknolojisi." },
	},

	-- Tool
	rescue_claw = {
		Slot = "Tool", Order = 1, Price = 0, Name = "Rescue Claw", Range = 9, Capacity = 1, PowerBonus = 0,
		Desc = { en = "Grabs one robot up close.", tr = "Yakından bir robot tutar." },
	},
	magnetic_arm = {
		Slot = "Tool", Order = 2, Price = 500, Name = "Magnetic Arm", Range = 16, Capacity = 1, PowerBonus = 1,
		Desc = { en = "Pulls robots from far away.", tr = "Robotları uzaktan çeker." },
	},
	heavy_crane = {
		Slot = "Tool", Order = 3, Price = 1150, Name = "Heavy Crane", Range = 12, Capacity = 2, PowerBonus = 2,
		Desc = { en = "Carries two robots, lifts heavy debris.", tr = "İki robot taşır, ağır enkazı kaldırır." },
	},

	-- Battery
	power_cell = {
		Slot = "Battery", Order = 1, Price = 0, Name = "Power Cell", Duration = 95,
		Desc = { en = "Basic mission time.", tr = "Temel görev süresi." },
	},
	lithium_pack = {
		Slot = "Battery", Order = 2, Price = 400, Name = "Lithium Pack", Duration = 125,
		Desc = { en = "Longer missions.", tr = "Daha uzun görev." },
	},
	fusion_core = {
		Slot = "Battery", Order = 3, Price = 1300, Name = "Fusion Core", Duration = 175,
		Desc = { en = "Massive power reserve.", tr = "Dev enerji deposu." },
	},

	-- Utility
	no_utility = {
		Slot = "Utility", Order = 1, Price = 0, Name = "No Utility",
		Desc = { en = "Standard chassis.", tr = "Standart şasi." },
	},
	impact_shield = {
		Slot = "Utility", Order = 2, Price = 350, Name = "Impact Shield", RubbleReduction = 0.5,
		Desc = { en = "Less slowdown on rubble.", tr = "Enkazda daha az yavaşlama." },
	},
	rescue_scanner = {
		Slot = "Utility", Order = 3, Price = 800, Name = "Rescue Scanner", RangeBonus = 4,
		Desc = { en = "+4 studs rescue range.", tr = "+4 stud kurtarma menzili." },
	},
}

---------------------------------------------------------------- Robot seviyeleri (AFK eğitim)
-- Her özellik garajdaki kendi istasyonunda, robot üstünde beklerken XP toplar.
-- Eğitim hızı: o özelliğe bağlı parçanın kademesi + kurtarılan robot (işçi) bonusu.
Config.StatOrder = { "Engine", "Battery", "Suspension", "Power" }
Config.Stats = {
	Engine = { Max = 25, PartSlot = "Motor", Station = "dyno", Color = Color3.fromRGB(255, 120, 60) },
	Battery = { Max = 25, PartSlot = "Battery", Station = "charger", Color = Color3.fromRGB(255, 210, 60) },
	Suspension = { Max = 15, PartSlot = "Drive", Station = "shaker", Color = Color3.fromRGB(70, 200, 255) },
	Power = { Max = 10, PartSlot = "Tool", Station = "press", Color = Color3.fromRGB(235, 80, 90) },
}
Config.EngineSpeedPerLevel = 0.04   -- +%4 hız
Config.BatterySecondsPerLevel = 5   -- +5 sn
Config.ClimbPerLevel = 3            -- +3 derece
Config.BaseClimb = 32               -- başlangıç tırmanma açısı
Config.MaxClimb = 80

function Config.XpToNext(level)
	return math.floor(30 * (1.25 ^ (level - 1)))
end

function Config.WorkerBonus(totalRescued)
	-- her kurtarılan robot eğitimi %1 hızlandırır, en fazla %100
	return math.min(tonumber(totalRescued) or 0, 100) * 0.01
end

function Config.TrainRate(statName, equipped, totalRescued)
	local def = Config.Stats[statName]
	local part = def and Config.Parts[equipped[def.PartSlot]]
	local tier = part and part.Order or 1
	return (1 + 0.5 * (tier - 1)) * (1 + Config.WorkerBonus(totalRescued))
end

function Config.DefaultStats()
	local s = {}
	for _, name in ipairs(Config.StatOrder) do
		s[name] = { Level = 1, Xp = 0 }
	end
	return s
end

function Config.RobotLevel(stats)
	local total = 0
	for _, name in ipairs(Config.StatOrder) do
		total = total + ((stats and stats[name] and stats[name].Level) or 1)
	end
	return total - (#Config.StatOrder - 1)
end

---------------------------------------------------------------- AFK ödülleri
Config.WorkerCashPerRobot = 1      -- oyundayken dakikada robot başı para
Config.WorkerCap = 60              -- en fazla 60 işçi sayılır
Config.Gifts = { -- oyunda kalma hediyeleri (dakika, para)
	{ Minutes = 5, Cash = 100 },
	{ Minutes = 10, Cash = 200 },
	{ Minutes = 20, Cash = 400 },
	{ Minutes = 30, Cash = 650 },
	{ Minutes = 45, Cash = 1000 },
	{ Minutes = 60, Cash = 1600 },
}
Config.DailyRewards = { 150, 250, 400, 600, 800, 1000, 2000 }

---------------------------------------------------------------- Görevler
Config.MissionOrder = { "rubble_run", "flood_zone" }
Config.MaxMissionLevel = 10

Config.Missions = {
	rubble_run = {
		Id = "rubble_run", Order = 1, Name = "RUBBLE RUN", Hazard = "Rubble",
		BaseRobots = 3, MaxRobots = 7, RewardPerRobot = 150, CompletionBonus = 200,
		XpPerRobot = 10, XpBonus = 30, Unlocks = "flood_zone", StartUnlocked = true,
		Hard = { "plateau", "room" },
		Desc = { en = "A damaged robot factory. Rubble piles and collapsed rooms.", tr = "Hasarlı robot fabrikası. Enkaz tepeleri ve çökmüş odalar." },
	},
	flood_zone = {
		Id = "flood_zone", Order = 2, Name = "FLOOD ZONE", Hazard = "Water",
		BaseRobots = 4, MaxRobots = 8, RewardPerRobot = 230, CompletionBonus = 320,
		XpPerRobot = 15, XpBonus = 45, StartUnlocked = false,
		Hard = { "island", "room", "plateau" },
		Desc = { en = "Flooded streets. Deep water needs floats.", tr = "Su basmış sokaklar. Derin su için yüzdürücü gerekir." },
	},
}

-- Seviyeye göre görev: robot sayısı, zor robotlar, gereksinimler, ödül
function Config.MissionSpec(missionId, level)
	local m = Config.Missions[missionId]
	level = math.clamp(math.floor(tonumber(level) or 1), 1, Config.MaxMissionLevel)
	local robots = math.min(m.MaxRobots, m.BaseRobots + math.floor((level - 1) / 2))
	local hardCount = math.min(robots - 1, 1 + math.floor(level / 2))
	local types = {}
	for i = 1, robots do
		local hardIndex = i - (robots - hardCount)
		if hardIndex >= 1 then
			types[i] = m.Hard[(hardIndex - 1) % #m.Hard + 1]
		else
			types[i] = "open"
		end
	end
	local mult = 1 + 0.3 * (level - 1)
	local needs = { slope = nil, power = nil, floats = false }
	for _, t in ipairs(types) do
		if t == "plateau" then
			needs.slope = math.min(70, 30 + 4 * (level - 1))
		elseif t == "room" then
			needs.power = math.max(1, math.ceil(level / 2))
		elseif t == "island" then
			needs.floats = true
		end
	end
	return {
		missionId = missionId,
		level = level,
		robots = robots,
		types = types,
		slope = needs.slope,
		power = needs.power,
		floats = needs.floats,
		reward = math.floor(m.RewardPerRobot * mult),
		bonus = math.floor(m.CompletionBonus * mult),
		xpPerRobot = math.floor(m.XpPerRobot * mult),
		xpBonus = math.floor(m.XpBonus * mult),
	}
end

-- Görev alanı ayarları
Config.ArenaHalf = 130
Config.ArenaSpacing = 360
Config.ArenaBaseX = 1400
Config.RescueTolerance = 4
Config.DeliverRadius = 16
Config.ClearRadius = 16
Config.EndDelayAfterComplete = 4

-- Kayıt
Config.ProfileStore = "RescueRobot_Profile_v1"
Config.LeaderboardStore = "RescueRobot_Rescued_v1"
Config.DataVersion = 2
Config.AutosaveInterval = 120
Config.SessionLockTimeout = 120
Config.LeaderboardRefresh = 60

-- Güvenlik
Config.RequestInterval = 0.25

function Config.LevelFromXp(xp)
	xp = math.max(0, tonumber(xp) or 0)
	return 1 + math.floor(math.sqrt(xp / 40))
end

function Config.GetStats(equipped, statLevels)
	local function lv(name)
		local s = statLevels and statLevels[name]
		return (s and s.Level) or 1
	end
	local drive = Config.Parts[equipped.Drive] or Config.Parts.road_wheels
	local motor = Config.Parts[equipped.Motor] or Config.Parts.basic_motor
	local tool = Config.Parts[equipped.Tool] or Config.Parts.rescue_claw
	local battery = Config.Parts[equipped.Battery] or Config.Parts.power_cell
	local utility = Config.Parts[equipped.Utility] or Config.Parts.no_utility
	local speed = motor.Speed * (1 + Config.EngineSpeedPerLevel * (lv("Engine") - 1))
	return {
		Speed = math.floor(speed * 10 + 0.5) / 10,
		GroundMult = drive.GroundMult or 1,
		RubbleMult = drive.RubbleMult or 1,
		WaterMult = drive.WaterMult or 1,
		RubbleReduction = utility.RubbleReduction or 0,
		Range = tool.Range + (utility.RangeBonus or 0),
		Capacity = tool.Capacity,
		Duration = battery.Duration + Config.BatterySecondsPerLevel * (lv("Battery") - 1),
		Climb = math.min(Config.MaxClimb, Config.BaseClimb + Config.ClimbPerLevel * (lv("Suspension") - 1) + (drive.ClimbBonus or 0)),
		Power = lv("Power") + (tool.PowerBonus or 0),
		Floats = drive.Floats == true,
	}
end

function Config.PartsForSlot(slot)
	local list = {}
	for id, part in pairs(Config.Parts) do
		if part.Slot == slot then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		return Config.Parts[a].Order < Config.Parts[b].Order
	end)
	return list
end

return Config
