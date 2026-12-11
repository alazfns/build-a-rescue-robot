-- Config: oyunun bütün denge değerleri tek yerde.
-- Sunucu ve istemci ikisi de okur; para/ödül kararını yalnız sunucu verir.

local Config = {}

Config.Version = "0.1.0"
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

-- Hareket çarpanları: GroundMult düz zemin, RubbleMult enkaz, WaterMult su bölgesi.
Config.Parts = {
	-- Drive
	road_wheels = {
		Slot = "Drive", Order = 1, Price = 0, Name = "Road Wheels",
		GroundMult = 1.0, RubbleMult = 0.55, WaterMult = 0.45,
		Desc = { en = "Balanced all-round movement.", tr = "Dengeli hareket." },
	},
	crawler_tracks = {
		Slot = "Drive", Order = 2, Price = 450, Name = "Crawler Tracks",
		GroundMult = 0.95, RubbleMult = 0.95, WaterMult = 0.4,
		Desc = { en = "High grip on rubble.", tr = "Enkaz üzerinde yüksek tutunma." },
	},
	amphibious_floats = {
		Slot = "Drive", Order = 3, Price = 750, Name = "Amphibious Floats",
		GroundMult = 0.9, RubbleMult = 0.5, WaterMult = 1.0,
		Desc = { en = "Moves freely through water.", tr = "Suda rahat hareket eder." },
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
		Slot = "Tool", Order = 1, Price = 0, Name = "Rescue Claw", Range = 9, Capacity = 1,
		Desc = { en = "Grabs one robot up close.", tr = "Yakından bir robot tutar." },
	},
	magnetic_arm = {
		Slot = "Tool", Order = 2, Price = 500, Name = "Magnetic Arm", Range = 16, Capacity = 1,
		Desc = { en = "Pulls robots from far away.", tr = "Robotları uzaktan çeker." },
	},
	heavy_crane = {
		Slot = "Tool", Order = 3, Price = 1150, Name = "Heavy Crane", Range = 12, Capacity = 2,
		Desc = { en = "Carries two robots at once.", tr = "Aynı anda iki robot taşır." },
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

Config.MissionOrder = { "rubble_run", "flood_zone" }

Config.Missions = {
	rubble_run = {
		Id = "rubble_run", Order = 1, Name = "RUBBLE RUN", Hazard = "Rubble",
		RobotCount = 3, RewardPerRobot = 150, CompletionBonus = 200,
		XpPerRobot = 10, XpBonus = 30, Unlocks = "flood_zone", StartUnlocked = true,
		Desc = { en = "A damaged robot factory. Rubble slows you down.", tr = "Hasarlı robot fabrikası. Enkaz seni yavaşlatır." },
	},
	flood_zone = {
		Id = "flood_zone", Order = 2, Name = "FLOOD ZONE", Hazard = "Water",
		RobotCount = 4, RewardPerRobot = 230, CompletionBonus = 320,
		XpPerRobot = 15, XpBonus = 45, StartUnlocked = false,
		Desc = { en = "Flooded streets. Water parts help a lot.", tr = "Su basmış sokaklar. Suya uygun parçalar çok işe yarar." },
	},
}

-- Görev alanı ayarları
Config.ArenaSpacing = 320       -- oyuncu alanları arası mesafe
Config.ArenaBaseX = 1400        -- merkez alandan uzaklık
Config.RescueTolerance = 4      -- ağ gecikmesi için sunucu mesafe payı
Config.DeliverRadius = 16       -- güvenli bölge teslim mesafesi
Config.EndDelayAfterComplete = 4

-- Kayıt
Config.ProfileStore = "RescueRobot_Profile_v1"
Config.LeaderboardStore = "RescueRobot_Rescued_v1"
Config.DataVersion = 1
Config.AutosaveInterval = 120
Config.SessionLockTimeout = 120
Config.LeaderboardRefresh = 60

-- Güvenlik
Config.RequestInterval = 0.25   -- aynı oyuncudan iki istek arası en az süre

function Config.LevelFromXp(xp)
	xp = math.max(0, tonumber(xp) or 0)
	return 1 + math.floor(math.sqrt(xp / 40))
end

function Config.GetStats(equipped)
	local drive = Config.Parts[equipped.Drive] or Config.Parts.road_wheels
	local motor = Config.Parts[equipped.Motor] or Config.Parts.basic_motor
	local tool = Config.Parts[equipped.Tool] or Config.Parts.rescue_claw
	local battery = Config.Parts[equipped.Battery] or Config.Parts.power_cell
	local utility = Config.Parts[equipped.Utility] or Config.Parts.no_utility
	return {
		Speed = motor.Speed,
		GroundMult = drive.GroundMult or 1,
		RubbleMult = drive.RubbleMult or 1,
		WaterMult = drive.WaterMult or 1,
		RubbleReduction = utility.RubbleReduction or 0,
		Range = tool.Range + (utility.RangeBonus or 0),
		Capacity = tool.Capacity,
		Duration = battery.Duration,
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
