-- Config: oyunun bütün denge değerleri tek yerde.
-- Sunucu ve istemci ikisi de okur; para/ödül kararını yalnız sunucu verir.

local Config = {}

Config.Version = "2.0.0"
Config.StartingCash = 350
Config.MaxPlayers = 8
Config.CameraZoom = { Min = 8, Max = 14 }

-- Yaya hareketi için dünya koordinatlarında sınır kutuları.
Config.MoveZones = {
	WalkSpeed = 28,
	NormalWalkSpeed = 16,
	DisableJump = false,
	Zones = {
		Spawn = { Min = Vector3.new(-42, -2, -51), Max = Vector3.new(42, 26, 14) },
		Bases = { Min = Vector3.new(-267, -2, 88), Max = Vector3.new(267, 50, 322) },
	},
}

function Config.InZone(position, zone)
	local min, max = zone.Min, zone.Max
	return position.X >= min.X and position.X <= max.X
		and position.Y >= min.Y and position.Y <= max.Y
		and position.Z >= min.Z and position.Z <= max.Z
end

-- Mars anahtarları farklı yayın adımlarını kontrol eder. Sunucu açılışta bunları okur.
Config.ReleaseFlags = {
	MarsOpenWorld = false,
	MarsV6Writes = false,
	MarsShop = false,
	MarsOfflineExperiment = false,
}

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

---------------------------------------------------------------- Robot seviyeleri (Mars sürüşü)
-- Görevde hareket etmek robot özelliklerini geliştirir.
-- Eğitim hızı: o özelliğe bağlı parçanın kademesi + kurtarılan robot (işçi) bonusu.
Config.StatOrder = { "Engine", "Handling", "Grip", "Battery", "Suspension", "Power" }
Config.Stats = {
	Engine = { Max = 25, PartSlot = "Motor", Station = "dyno", Color = Color3.fromRGB(255, 120, 60) },
	Handling = { Max = 15, PartSlot = "Drive", Station = "slalom", Color = Color3.fromRGB(170, 120, 255) },
	Grip = { Max = 10, PartSlot = "Tool", Station = "crane", Color = Color3.fromRGB(70, 225, 125) },
	Battery = { Max = 25, PartSlot = "Battery", Station = "charger", Color = Color3.fromRGB(255, 210, 60) },
	Suspension = { Max = 15, PartSlot = "Drive", Station = "shaker", Color = Color3.fromRGB(70, 200, 255) },
	Power = { Max = 10, PartSlot = "Tool", Station = "press", Color = Color3.fromRGB(235, 80, 90) },
}
Config.EngineSpeedPerLevel = 0.04   -- +%4 hız
Config.BatterySecondsPerLevel = 5   -- +5 sn
Config.ClimbPerLevel = 3            -- +3 derece
Config.BaseClimb = 32               -- başlangıç tırmanma açısı
Config.MaxClimb = 80
Config.BaseTurn = 120               -- derece/sn
Config.TurnPerLevel = 15
Config.BaseAccel = 1.2              -- tam hıza çıkış süresi (sn)
Config.AccelPerLevel = 0.065
Config.MinAccel = 0.3
Config.GripCapacityAt = { 5, 10 }   -- bu Grip seviyelerinde +1 kapasite

function Config.XpToNext(level)
	return math.floor(30 * (1.25 ^ (level - 1)))
end

function Config.WorkerBonus(totalRescued)
	-- her kurtarılan robot eğitimi %1 hızlandırır, en fazla %100
	return math.min(tonumber(totalRescued) or 0, 100) * 0.01
end

function Config.TrainRate(statName, equipped, totalRescued, extraMult)
	local def = Config.Stats[statName]
	local part = def and Config.Parts[equipped[def.PartSlot]]
	local tier = part and part.Order or 1
	return (1 + 0.5 * (tier - 1)) * (1 + Config.WorkerBonus(totalRescued)) * (extraMult or 1)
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

-- v2.0: eski oturum hediyeleri (Config.Gifts) ve işçi robot maaşı kaldırıldı.
-- Yerlerine: Config.PlaytimeRewards (günlük oynama süresi) ve robot üssü geliri (Config.BaseIncome).

---------------------------------------------------------------- v1.1: oyunda tutma (ilk 10 dakika)
-- Çaylak görev zinciri: sırayla açılır, her adım küçük ödül, sonuncusu büyük.
-- Tahmini süre: 1-3 ilk görev (~3 dk), 4 eğitim (~1 dk), 5 parça, 6 SV2 görevi (~3 dk), 7-9 (~2 dk), 10: 10. dakika hediyesi.
Config.Starter = {
	{ Id = "start", Goal = 1, Cash = 50, Text = { en = "Drive your vehicle to Mars", tr = "Aracını sürerek Mars’a git" } },
	{ Id = "rescue", Goal = 3, Cash = 75, Text = { en = "Rescue 3 robots", tr = "3 robot kurtar" } },
	{ Id = "complete", Goal = 1, Cash = 100, Text = { en = "Complete a mission", tr = "Bir görevi bitir" } },
	{ Id = "train", Goal = 1, Cash = 100, Text = { en = "Level up by driving on Mars", tr = "Mars’ta sürüşle seviye atla" } },
	{ Id = "buy", Goal = 1, Cash = 50, Text = { en = "Buy a new part in GARAGE", tr = "GARAJ'dan yeni bir parça al" } },
	{ Id = "level2", Goal = 1, Cash = 200, Text = { en = "Complete a mission at LV 2", tr = "Bir görevi SV 2'de bitir" } },
	{ Id = "stars", Goal = 5, Cash = 150, Text = { en = "Collect 5 stars", tr = "5 yıldız topla" } },
	{ Id = "dig", Goal = 1, Cash = 150, Text = { en = "Excavate a site", tr = "Bir kazı yap" } },
	{ Id = "robot3", Goal = 3, Cash = 150, Text = { en = "Reach Robot LV 3", tr = "Robotu SV 3'e çıkar" } },
	{ Id = "gift10", Goal = 1, Cash = 300, Pet = "scout", Text = { en = "Claim the 10-minute gift", tr = "10. dakika hediyesini al" } },
}
-- Isınma: oyunda kaldıkça eğitim XP'si ve görev parası artar, çıkınca sıfırlanır.
Config.WarmupStepMinutes = 3
Config.WarmupPerStep = 0.1
Config.WarmupMax = 0.5
-- Seri: görev bitince 45 sn içinde yenisini başlatırsan +%5 (en çok 5 seri = +%25)
Config.ComboWindow = 45
Config.ComboPer = 0.05
Config.ComboMax = 5
-- Acil çağrı: oturumda 2,5. dakikada, sonra her 4 dakikada bir; 90 sn içinde görev başlatana 2x para
Config.EventFirst = 150
Config.EventEvery = 240
Config.EventWindow = 90
Config.EventMult = 2
Config.Community = { Interval = 480, Duration = 240, Goal = 30, BasePay = 200, PerRobot = 15 }

---------------------------------------------------------------- v0.3: ödüller
-- Robot seviyesi kilometre taşları. Listede olmayan seviyede SV x $100 verilir.
Config.Milestones = {
	[3] = { Cash = 500, Cosmetic = "paint_red" },
	[5] = { Pet = "spark", Cash = 300 },
	[8] = { Cash = 1500, Title = "rescuer" },
	[10] = { Cash = 3000, Cosmetic = "claw_chrome", Cosmetic2 = "paint_blue" },
	[12] = { Cosmetic = "petskin_neon" },
	[15] = { PetSlot = true },
	[20] = { Cash = 5000, Cosmetic = "paint_neon" },
	[25] = { Cosmetic = "claw_gold" },
	[30] = { Cash = 10000, Title = "legend" },
}
function Config.MilestoneReward(level)
	return Config.Milestones[level] or { Cash = level * 100 }
end

Config.Titles = {
	rescuer = { en = "Rescuer", tr = "Kurtarıcı" },
	legend = { en = "Legendary Rescuer", tr = "Efsane Kurtarıcı" },
	vip = { en = "VIP", tr = "VIP" },
}

-- Kozmetikler. Kind: Paint (gövde), Claw (alet), PetSkin. Source bilgi amaçlı.
Config.Cosmetics = {
	paint_legend = { Kind = "Paint", Order = 20, Color = Color3.fromRGB(171, 95, 230), Material = Enum.Material.Metal, Source = "rescue", Name = { en = "Amethyst", tr = "Ametist" } },
	petskin_dawn = { Kind = "PetSkin", Order = 20, Color = Color3.fromRGB(255, 157, 95), Material = Enum.Material.Neon, Source = "daily", Name = { en = "Dawn", tr = "Şafak" } },
	paint_default = { Kind = "Paint", Order = 1, Color = Color3.fromRGB(255, 146, 38), Source = "default", Name = { en = "Rescue Orange", tr = "Kurtarma Turuncusu" } },
	paint_red = { Kind = "Paint", Order = 2, Color = Color3.fromRGB(220, 50, 50), Source = "milestone", Name = { en = "Fire Red", tr = "Ateş Kırmızısı" } },
	paint_blue = { Kind = "Paint", Order = 3, Color = Color3.fromRGB(40, 120, 235), Source = "milestone", Name = { en = "Ocean Blue", tr = "Okyanus Mavisi" } },
	paint_mint = { Kind = "Paint", Order = 4, Color = Color3.fromRGB(80, 220, 170), Source = "chest", Name = { en = "Mint", tr = "Nane" } },
	paint_camo = { Kind = "Paint", Order = 5, Color = Color3.fromRGB(90, 110, 60), Material = Enum.Material.Fabric, Source = "stars", Name = { en = "Field Camo", tr = "Arazi Kamuflaj" } },
	paint_black = { Kind = "Paint", Order = 6, Color = Color3.fromRGB(28, 30, 36), Material = Enum.Material.Metal, Source = "stars", Name = { en = "Stealth Black", tr = "Gizli Siyah" } },
	paint_neon = { Kind = "Paint", Order = 7, Color = Color3.fromRGB(80, 255, 120), Material = Enum.Material.Neon, Source = "milestone", Name = { en = "Neon", tr = "Neon" } },
	paint_galaxy = { Kind = "Paint", Order = 8, Color = Color3.fromRGB(110, 60, 200), Material = Enum.Material.Glass, Source = "stars", Name = { en = "Galaxy", tr = "Galaksi" } },
	paint_gold = { Kind = "Paint", Order = 9, Color = Color3.fromRGB(255, 200, 60), Material = Enum.Material.Foil, Source = "robux", Name = { en = "Gold Plated", tr = "Altın Kaplama" } },
	claw_default = { Kind = "Claw", Order = 1, Color = Color3.fromRGB(255, 204, 52), Source = "default", Name = { en = "Standard", tr = "Standart" } },
	claw_chrome = { Kind = "Claw", Order = 2, Color = Color3.fromRGB(200, 210, 225), Material = Enum.Material.Foil, Source = "milestone", Name = { en = "Chrome", tr = "Krom" } },
	claw_gold = { Kind = "Claw", Order = 3, Color = Color3.fromRGB(255, 200, 60), Material = Enum.Material.Foil, Source = "milestone", Name = { en = "Gold", tr = "Altın" } },
	petskin_default = { Kind = "PetSkin", Order = 1, Color = Color3.fromRGB(235, 238, 245), Source = "default", Name = { en = "Classic", tr = "Klasik" } },
	petskin_bubble = { Kind = "PetSkin", Order = 2, Color = Color3.fromRGB(255, 150, 200), Source = "chest", Name = { en = "Bubblegum", tr = "Sakız" } },
	petskin_neon = { Kind = "PetSkin", Order = 3, Color = Color3.fromRGB(70, 200, 255), Material = Enum.Material.Neon, Source = "milestone", Name = { en = "Neon", tr = "Neon" } },
	petskin_gold = { Kind = "PetSkin", Order = 4, Color = Color3.fromRGB(255, 200, 60), Material = Enum.Material.Foil, Source = "robux", Name = { en = "Gold", tr = "Altın" } },
}
Config.StarUnlocks = { { Stars = 10, Cosmetic = "paint_camo" }, { Stars = 25, Cosmetic = "paint_black" }, { Stars = 50, Cosmetic = "paint_galaxy" } }
Config.ChestCosmetics = { "paint_mint", "petskin_bubble" }

-- Pet'ler (dron). Bonuslar küçük tutulur.
Config.Pets = {
	scout = { Order = 1, Price = 0, Guide = true, Name = { en = "Scout Drone", tr = "Keşif Dronu" }, Desc = { en = "Draws a path to the nearest SOS robot", tr = "En yakın SOS robotuna yol çizer" } },
	spark = { Order = 2, Price = 2500, TrainBonus = 0.05, Name = { en = "Spark Drone", tr = "Kıvılcım Dronu" }, Desc = { en = "+5% training speed", tr = "+%5 eğitim hızı" } },
	magnet = { Order = 3, Price = 4000, RangeBonus = 2, Name = { en = "Magnet Drone", tr = "Mıknatıs Dronu" }, Desc = { en = "+2 rescue range", tr = "+2 kurtarma menzili" } },
}
Config.PetOrder = { "scout", "spark", "magnet" }

-- Günlük görevler (her gün 3 tane)
Config.Quests = {
	train = { Goal = 600, Reward = 300, Text = { en = "Drive on Mars for 10 minutes", tr = "Mars’ta 10 dakika sür" } },
	rescue = { Goal = 5, Reward = 300, Text = { en = "Rescue 5 robots", tr = "5 robot kurtar" } },
	dig = { Goal = 4, Reward = 250, Text = { en = "Excavate 4 sites", tr = "4 kazı yap" } },
	rebirth = { Goal = 1, Reward = 800, Text = { en = "Rebirth once", tr = "1 kez yeniden doğ" } },
	stars = { Goal = 3, Reward = 400, Text = { en = "Earn 3 stars", tr = "3 yıldız kazan" } },
	missions = { Goal = 2, Reward = 350, Text = { en = "Complete 2 missions", tr = "2 görev bitir" } },
}
Config.QuestOrder = { "train", "rescue", "dig", "stars", "missions", "rebirth" }
Config.ChestCash = { 400, 900 }
Config.ChestCosmeticChance = 0.2

-- Yıldızlar: 1 bitir, 2 süre, 3 seviyeye özel iş
function Config.StarSpec(spec)
	local par = 45 + 12 * spec.robots
	local special
	if spec.level >= 8 and spec.level % 2 == 1 then
		special = "carry3"
	elseif spec.level >= 4 and spec.level % 2 == 0 then
		special = "carry2"
	elseif spec.level >= 4 then
		special = "battery30"
	else
		special = "battery40"
	end
	return { par = par, special = special, cash = 100 * spec.level }
end

---------------------------------------------------------------- v0.3: Robux
-- ID 0 = kapalı, mağazada görünmez. Gerçek ID'ler Creator Dashboard'da ürün açılınca yazılır.
Config.GamePasses = {
	training2x = { Id = 0, Order = 1, Name = { en = "2x Training", tr = "2x Eğitim" }, Desc = { en = "Double driving XP, forever", tr = "Kalıcı 2 kat sürüş XP’si" } },
	vip = { Id = 0, Order = 2, Name = { en = "VIP", tr = "VIP" }, Desc = { en = "[VIP] tag, x1.25 Gold, VIP skin and sparkle", tr = "[VIP] etiketi, x1,25 Gold, VIP skin ve pırıltı" } },
	mvp = { Id = 0, Order = 3, Name = { en = "MVP", tr = "MVP" }, Desc = { en = "Everything in VIP, [MVP] tag, x1.5 Gold, MVP skin and aura", tr = "VIP'in hepsi, [MVP] etiketi, x1,5 Gold, MVP skin ve aura" } },
	petslot = { Id = 0, Order = 5, Name = { en = "+1 Pet Slot", tr = "+1 Pet Yuvası" }, Desc = { en = "Equip one more drone", tr = "Bir dron daha tak" } },
	autogift = { Id = 0, Order = 6, Name = { en = "Auto Gifts", tr = "Otomatik Hediye" }, Desc = { en = "Playtime rewards are claimed for you", tr = "Oynama süresi ödülleri kendiliğinden alınır" } },
}
Config.Products = {
	boost30 = { Id = 0, Order = 1, Kind = "boost", Minutes = 30, Name = { en = "3x Training (30 min)", tr = "3x Eğitim (30 dk)" } },
	cash_small = { Id = 0, Order = 2, Kind = "cash", Cash = 2500, Name = { en = "$2,500", tr = "$2.500" } },
	cash_big = { Id = 0, Order = 3, Kind = "cash", Cash = 12000, Name = { en = "$12,000", tr = "$12.000" } },
	battery = { Id = 0, Order = 4, Kind = "battery", Name = { en = "Battery Refill (in mission)", tr = "Batarya Doldur (görevde)" } },
	paint_gold = { Id = 0, Order = 5, Kind = "cosmetic", Cosmetic = "paint_gold", Name = { en = "Gold Paint", tr = "Altın Boya" } },
	petskin_gold = { Id = 0, Order = 6, Kind = "cosmetic", Cosmetic = "petskin_gold", Name = { en = "Gold Drone Skin", tr = "Altın Dron Kaplaması" } },
	tank_legendary = { Id = 0, Order = 7, Kind = "tank", Tank = "legendary", Name = { en = "Legendary Tank", tr = "Efsane Tank" } },
}

---------------------------------------------------------------- Görevler
Config.MissionOrder = { "rubble_run", "flood_zone" }
Config.MaxMissionLevel = 10

Config.Missions = {
	rubble_run = {
		Id = "rubble_run", Order = 1, Name = "MARS • ARES", Hazard = "Rubble",
		BaseRobots = 3, MaxRobots = 7, RewardPerRobot = 150, CompletionBonus = 200,
		XpPerRobot = 10, XpBonus = 30, Unlocks = "flood_zone", StartUnlocked = true,
		Hard = { "plateau", "room" },
		Desc = { en = "Ares crater. Search the rubble around the Mars station.", tr = "Ares krateri. Mars istasyonunun çevresindeki enkazı ara." },
	},
	flood_zone = {
		Id = "flood_zone", Order = 2, Name = "MARS • VALLES", Hazard = "Water",
		BaseRobots = 4, MaxRobots = 8, RewardPerRobot = 230, CompletionBonus = 320,
		XpPerRobot = 15, XpBonus = 45, StartUnlocked = false,
		Hard = { "island", "room", "plateau" },
		Desc = { en = "Valles ice melt. Equip floats for deep water.", tr = "Valles buzulları eridi. Derin su için yüzdürücü gerekir." },
	},
}

-- Seviyeye göre görev: robot sayısı, zor robotlar, gereksinimler, ödül
function Config.MissionSpec(missionId, level)
	local m = Config.Missions[missionId]
	level = math.clamp(math.floor(tonumber(level) or 1), 1, Config.MaxMissionLevel)
	local robots = math.min(m.MaxRobots, m.BaseRobots + math.floor((level - 1) / 2))
	-- SV4+ açık alanda en az 2 robot kalır (ikili durur, maşa kapasitesi işe yarar)
	local minOpen = (level >= 4) and 2 or 1
	local hardCount = math.min(robots - minOpen, 1 + math.floor(level / 2))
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
	local recBattery = 95 + 10 * (level - 1)
	local recCapacity = (level >= 8 and 3) or (level >= 4 and 2) or 1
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
		pairs = level >= 4, -- açık alandaki robotlar ikişer ikişer durur
		recBattery = recBattery,
		recCapacity = recCapacity,
		reward = math.floor(m.RewardPerRobot * mult),
		bonus = math.floor(m.CompletionBonus * mult),
		xpPerRobot = math.floor(m.XpPerRobot * mult),
		xpBonus = math.floor(m.XpBonus * mult),
	}
end

-- Görev alanı ayarları
Config.ArenaHalf = 130 -- Su Baskını
Config.AresHalf = 210
Config.ArenaSpacing = 560
Config.ArenaBaseX = 1400
Config.RescueTolerance = 4
Config.DeliverRadius = 16
Config.ClearRadius = 16
Config.EndDelayAfterComplete = 4

---------------------------------------------------------------- v2.0 MAJOR UPDATE
-- Bütün yeni denge değerleri burada. Oyun içi para = "Gold" ($). "Tank" = oyuncunun kurtarma aracı.

-- Nadirlikler: robot bulma ihtimali, üs geliri çarpanı, görev ödemesi çarpanı.
Config.RarityOrder = { "common", "uncommon", "rare", "epic", "legendary", "mythic", "secret" }
Config.Rarities = {
	common = { Order = 1, Chance = 0.50, Income = 1, MissionMult = 1, Color = Color3.fromRGB(200, 205, 215), Name = { en = "Common", tr = "Sıradan" } },
	uncommon = { Order = 2, Chance = 0.25, Income = 2, MissionMult = 1.25, Color = Color3.fromRGB(90, 220, 120), Name = { en = "Uncommon", tr = "Yaygın Olmayan" } },
	rare = { Order = 3, Chance = 0.15, Income = 4, MissionMult = 1.5, Color = Color3.fromRGB(70, 160, 255), Name = { en = "Rare", tr = "Nadir" } },
	epic = { Order = 4, Chance = 0.07, Income = 8, MissionMult = 2, Color = Color3.fromRGB(175, 100, 255), Name = { en = "Epic", tr = "Epik" } },
	legendary = { Order = 5, Chance = 0.025, Income = 20, MissionMult = 4, Color = Color3.fromRGB(255, 190, 50), Name = { en = "Legendary", tr = "Efsanevi" }, Announce = true },
	mythic = { Order = 6, Chance = 0.0045, Income = 50, MissionMult = 8, Color = Color3.fromRGB(255, 70, 110), Name = { en = "Mythic", tr = "Mitik" }, Announce = true },
	secret = { Order = 7, Chance = 0.0005, Income = 75, MissionMult = 20, Color = Color3.fromRGB(20, 255, 230), Name = { en = "Secret", tr = "Gizli" }, Announce = true },
}

-- Kurtarılabilen robotlar (Robot Index). Shape: BotModels gövde tipi. Income = BaseIncome x nadirlik.
Config.BaseIncome = 0.5 -- Sıradan robotun saniyelik Gold'u
Config.BotOrder = {
	"bolt", "tinker", "rusty", "gizmo", "sprocket", "piston",
	"medic", "scout_bot", "beacon", "volt", "drill", "frost",
	"nova", "atlas", "ember", "titan_bot", "aurora", "phantom", "nebula", "omega_core", "glitch",
}
Config.Bots = {
	bolt = { Rarity = "common", Shape = "box", Color = Color3.fromRGB(120, 210, 255), Name = { en = "Bolt", tr = "Cıvata" } },
	tinker = { Rarity = "common", Shape = "round", Color = Color3.fromRGB(255, 120, 150), Name = { en = "Tinker", tr = "Tamirci" } },
	rusty = { Rarity = "common", Shape = "tall", Color = Color3.fromRGB(190, 120, 80), Name = { en = "Rusty", tr = "Paslı" } },
	gizmo = { Rarity = "uncommon", Shape = "box", Color = Color3.fromRGB(170, 255, 140), Name = { en = "Gizmo", tr = "Aletçik" } },
	sprocket = { Rarity = "uncommon", Shape = "wheel", Color = Color3.fromRGB(255, 220, 110), Name = { en = "Sprocket", tr = "Dişli" } },
	piston = { Rarity = "uncommon", Shape = "tall", Color = Color3.fromRGB(150, 160, 255), Name = { en = "Piston", tr = "Piston" } },
	medic = { Rarity = "rare", Shape = "round", Color = Color3.fromRGB(240, 245, 255), Name = { en = "Medic", tr = "Sıhhiyeci" } },
	scout_bot = { Rarity = "rare", Shape = "spider", Color = Color3.fromRGB(80, 200, 140), Name = { en = "Scout", tr = "Keşifçi" } },
	beacon = { Rarity = "rare", Shape = "antenna", Color = Color3.fromRGB(255, 150, 60), Name = { en = "Beacon", tr = "İşaretçi" } },
	volt = { Rarity = "epic", Shape = "orb", Color = Color3.fromRGB(255, 240, 80), Name = { en = "Volt", tr = "Volt" } },
	drill = { Rarity = "epic", Shape = "drill", Color = Color3.fromRGB(230, 120, 40), Name = { en = "Drill", tr = "Matkap" } },
	frost = { Rarity = "epic", Shape = "spider", Color = Color3.fromRGB(160, 230, 255), Name = { en = "Frost", tr = "Ayaz" } },
	nova = { Rarity = "legendary", Shape = "orb", Color = Color3.fromRGB(255, 200, 60), Name = { en = "Nova", tr = "Nova" } },
	atlas = { Rarity = "legendary", Shape = "mech", Color = Color3.fromRGB(255, 170, 40), Name = { en = "Atlas", tr = "Atlas" } },
	ember = { Rarity = "legendary", Shape = "drill", Color = Color3.fromRGB(255, 90, 40), Name = { en = "Ember", tr = "Kor" } },
	titan_bot = { Rarity = "mythic", Shape = "mech", Color = Color3.fromRGB(255, 70, 110), Name = { en = "Titan", tr = "Titan" } },
	aurora = { Rarity = "mythic", Shape = "antenna", Color = Color3.fromRGB(120, 255, 200), Name = { en = "Aurora", tr = "Kutup Işığı" } },
	phantom = { Rarity = "mythic", Shape = "ghost", Color = Color3.fromRGB(200, 120, 255), Name = { en = "Phantom", tr = "Hayalet" } },
	nebula = { Rarity = "secret", Shape = "ghost", Color = Color3.fromRGB(20, 255, 230), Name = { en = "Nebula", tr = "Bulutsu" } },
	omega_core = { Rarity = "secret", Shape = "orb", Color = Color3.fromRGB(15, 15, 25), Name = { en = "Omega Core", tr = "Omega Çekirdek" } },
	glitch = { Rarity = "secret", Shape = "mech", Color = Color3.fromRGB(255, 0, 200), Name = { en = "Glitch", tr = "Hata" } },
}
function Config.BotIncome(botId)
	local b = Config.Bots[botId]
	return b and Config.BaseIncome * Config.Rarities[b.Rarity].Income or 0
end
function Config.BotsOfRarity(rarity)
	local list = {}
	for _, id in ipairs(Config.BotOrder) do
		if Config.Bots[id].Rarity == rarity then
			table.insert(list, id)
		end
	end
	return list
end

-- Robot Index tamamlama ödülleri (yüzde)
Config.IndexRewards = {
	{ Pct = 25, Cash = 5000 },
	{ Pct = 50, Cash = 25000, Cosmetic = "fx_rescue" },
	{ Pct = 75, Cash = 100000, Cosmetic = "paint_void" },
	{ Pct = 100, Cash = 500000, Title = "collector" },
}

-- Güç (Power) ve Rebirth
-- Güç süre ve giriş ödüllerinden kazanılır. Görev ödemesine çarpan verir.
Config.RebirthBase = 500
Config.RebirthGrowth = 2.2
Config.RebirthMultPer = 0.5
function Config.RebirthCost(rebirths)
	return math.floor(Config.RebirthBase * Config.RebirthGrowth ^ (rebirths or 0))
end
function Config.RebirthMult(rebirths)
	return 1 + Config.RebirthMultPer * (rebirths or 0)
end
-- Gücün görev Gold'una etkisi: 1.000 güç +%75, 1.000.000 güç +%150
function Config.PowerCashMult(power)
	return 1 + 0.25 * math.log10(1 + math.max(0, power or 0))
end

-- Tanklar. Speed: hız çarpanı, PowerMult: güç kazanma, Capacity: +taşıma, RescueSpeed: kurtarma
-- süresi çarpanı (küçük = hızlı), Durability: +batarya saniyesi. Robux tankı bedava tanklardan güçlü değildir.
Config.TankOrder = { "starter", "scout", "heavy", "rescue", "military", "cyber", "plasma", "titan", "omega", "legendary" }
Config.Tanks = {
	starter = { Order = 1, Price = 0, Rebirths = 0, Speed = 1.0, PowerMult = 1.0, Capacity = 0, RescueSpeed = 1.0, Durability = 0, Name = { en = "Starter Tank", tr = "Başlangıç Tankı" } },
	scout = { Order = 2, Price = 2500, Rebirths = 0, Speed = 1.15, PowerMult = 1.1, Capacity = 0, RescueSpeed = 0.85, Durability = 0, Name = { en = "Scout Tank", tr = "Keşif Tankı" } },
	heavy = { Order = 3, Price = 7500, Rebirths = 0, Speed = 0.92, PowerMult = 1.3, Capacity = 1, RescueSpeed = 1.0, Durability = 20, Name = { en = "Heavy Tank", tr = "Ağır Tank" } },
	rescue = { Order = 4, Price = 20000, Rebirths = 1, Speed = 1.05, PowerMult = 1.45, Capacity = 1, RescueSpeed = 0.6, Durability = 10, Name = { en = "Rescue Tank", tr = "Kurtarma Tankı" } },
	military = { Order = 5, Price = 60000, Rebirths = 2, Speed = 1.1, PowerMult = 1.65, Capacity = 1, RescueSpeed = 0.8, Durability = 30, Name = { en = "Military Tank", tr = "Askerî Tank" } },
	cyber = { Order = 6, Price = 150000, Rebirths = 3, Speed = 1.22, PowerMult = 1.9, Capacity = 1, RescueSpeed = 0.7, Durability = 25, Name = { en = "Cyber Tank", tr = "Siber Tank" } },
	plasma = { Order = 7, Price = 400000, Rebirths = 5, Speed = 1.2, PowerMult = 2.2, Capacity = 2, RescueSpeed = 0.65, Durability = 30, Name = { en = "Plasma Tank", tr = "Plazma Tankı" } },
	titan = { Order = 8, Price = 1000000, Rebirths = 7, Speed = 1.05, PowerMult = 2.6, Capacity = 2, RescueSpeed = 0.7, Durability = 50, Name = { en = "Titan Tank", tr = "Titan Tank" } },
	omega = { Order = 9, Price = 2500000, Rebirths = 10, Speed = 1.28, PowerMult = 3.0, Capacity = 2, RescueSpeed = 0.5, Durability = 45, Name = { en = "Omega Tank", tr = "Omega Tank" } },
	legendary = { Order = 10, Price = 0, Robux = "tank_legendary", Rebirths = 0, Speed = 1.2, PowerMult = 2.0, Capacity = 1, RescueSpeed = 0.6, Durability = 30, Name = { en = "Legendary Tank", tr = "Efsane Tank" } },
}

-- Kozmetik nadirlikleri (eski boyalar da artık "skin"). Crate = kutudan çıkabilir.
Config.CosmeticRarity = {
	paint_default = "common", paint_red = "common", paint_blue = "common", paint_mint = "uncommon",
	paint_camo = "uncommon", paint_black = "rare", paint_neon = "rare", paint_galaxy = "epic",
	paint_gold = "legendary", paint_legend = "epic",
}
local newSkins = {
	paint_diamond = { Order = 11, Color = Color3.fromRGB(185, 240, 255), Material = Enum.Material.Glass, Rarity = "legendary", Crate = true, Name = { en = "Diamond", tr = "Elmas" } },
	paint_lava = { Order = 12, Color = Color3.fromRGB(255, 80, 20), Material = Enum.Material.CrackedLava, Rarity = "epic", Crate = true, Name = { en = "Lava", tr = "Lav" } },
	paint_ice = { Order = 13, Color = Color3.fromRGB(170, 220, 255), Material = Enum.Material.Ice, Rarity = "rare", Crate = true, Name = { en = "Ice", tr = "Buz" } },
	paint_toxic = { Order = 14, Color = Color3.fromRGB(140, 255, 40), Material = Enum.Material.Neon, Rarity = "epic", Crate = true, Name = { en = "Toxic", tr = "Zehir" } },
	paint_cyber = { Order = 15, Color = Color3.fromRGB(255, 40, 200), Material = Enum.Material.Neon, Rarity = "mythic", Crate = true, Name = { en = "Cyberpunk", tr = "Siberpunk" } },
	paint_void = { Order = 16, Color = Color3.fromRGB(12, 8, 24), Material = Enum.Material.ForceField, Rarity = "secret", Name = { en = "Void", tr = "Boşluk" } },
	paint_camo2 = { Order = 17, Color = Color3.fromRGB(120, 105, 70), Material = Enum.Material.Fabric, Rarity = "common", Crate = true, Name = { en = "Desert Camo", tr = "Çöl Kamuflajı" } },
	paint_sky = { Order = 18, Color = Color3.fromRGB(120, 190, 255), Rarity = "common", Crate = true, Name = { en = "Sky", tr = "Gökyüzü" } },
	paint_rose = { Order = 19, Color = Color3.fromRGB(255, 130, 170), Rarity = "uncommon", Crate = true, Name = { en = "Rose", tr = "Gül" } },
	paint_vip = { Order = 30, Color = Color3.fromRGB(255, 205, 60), Material = Enum.Material.Foil, Rarity = "legendary", Source = "vip", Name = { en = "VIP Gold", tr = "VIP Altın" } },
	paint_mvp = { Order = 31, Color = Color3.fromRGB(80, 230, 255), Material = Enum.Material.Foil, Rarity = "mythic", Source = "mvp", Name = { en = "MVP Prism", tr = "MVP Prizma" } },
	paint_weekly = { Order = 32, Color = Color3.fromRGB(255, 120, 60), Material = Enum.Material.Neon, Rarity = "epic", Source = "weekly", Name = { en = "Sunrise Tank", tr = "Gün Doğumu Tankı" } },
}
for id, s in pairs(newSkins) do
	s.Kind = "Paint"
	s.Source = s.Source or (s.Crate and "crate" or "index")
	Config.Cosmetics[id] = s
end
for id, r in pairs(Config.CosmeticRarity) do
	if Config.Cosmetics[id] then
		Config.Cosmetics[id].Rarity = r
	end
end
Config.Cosmetics.paint_mint.Crate = true
Config.Cosmetics.paint_camo.Crate = true
Config.Cosmetics.paint_red.Crate = true

-- Efektler (takılıp çıkarılabilir). Fx: RobotService'in kurduğu efekt tipi.
local effects = {
	fx_none = { Order = 0, Fx = "none", Rarity = "common", Source = "default", Name = { en = "No Effect", tr = "Efekt Yok" } },
	fx_fire = { Order = 1, Fx = "fire", Rarity = "epic", Crate = true, Color = Color3.fromRGB(255, 120, 40), Name = { en = "Fire", tr = "Ateş" } },
	fx_electric = { Order = 2, Fx = "electric", Rarity = "rare", Crate = true, Color = Color3.fromRGB(120, 200, 255), Name = { en = "Electric", tr = "Elektrik" } },
	fx_neon = { Order = 3, Fx = "neon", Rarity = "rare", Crate = true, Color = Color3.fromRGB(80, 255, 160), Name = { en = "Neon Lights", tr = "Neon Işıklar" } },
	fx_trail = { Order = 4, Fx = "trail", Rarity = "rare", Crate = true, Color = Color3.fromRGB(255, 220, 90), Name = { en = "Motion Trail", tr = "Hareket İzi" } },
	fx_smoke = { Order = 5, Fx = "smoke", Rarity = "rare", Crate = true, Color = Color3.fromRGB(170, 170, 180), Name = { en = "Smoke", tr = "Duman" } },
	fx_rescue = { Order = 6, Fx = "rescue", Rarity = "epic", Source = "index", Color = Color3.fromRGB(255, 80, 80), Name = { en = "Rescue Siren", tr = "Kurtarma Sireni" } },
	fx_aura = { Order = 7, Fx = "aura", Rarity = "legendary", Crate = true, Color = Color3.fromRGB(190, 120, 255), Name = { en = "Aura", tr = "Aura" } },
	fx_rebirth = { Order = 8, Fx = "rebirth", Rarity = "mythic", Source = "rebirth", Color = Color3.fromRGB(255, 230, 120), Name = { en = "Rebirth Halo", tr = "Rebirth Halesi" } },
	fx_vip = { Order = 9, Fx = "sparkle", Rarity = "legendary", Source = "vip", Color = Color3.fromRGB(255, 205, 60), Name = { en = "VIP Sparkle", tr = "VIP Pırıltı" } },
	fx_mvp = { Order = 10, Fx = "aura_trail", Rarity = "mythic", Source = "mvp", Color = Color3.fromRGB(80, 230, 255), Name = { en = "MVP Aura", tr = "MVP Aurası" } },
}
for id, e in pairs(effects) do
	e.Kind = "Effect"
	e.Source = e.Source or "crate"
	Config.Cosmetics[id] = e
end
-- Skin mağazası: Gold ile alınabilen skinler (kutu dışında ikinci yol)
Config.SkinPrices = { paint_sky = 1500, paint_camo2 = 2500, paint_rose = 4000, paint_ice = 15000, paint_lava = 60000 }
-- Kutu açınca çıkan nadirlik ağırlıkları
Config.SkinCrateOdds = { common = 45, uncommon = 30, rare = 15, epic = 7, legendary = 2.5, mythic = 0.5 }
Config.EffectCrateOdds = { uncommon = 0, rare = 60, epic = 30, legendary = 10 } -- "nadir efekt kutusu": en az Nadir
Config.DuplicateCash = { common = 300, uncommon = 600, rare = 1500, epic = 4000, legendary = 12000, mythic = 30000, secret = 80000 }

-- Günlük oynama süresi ödülleri: 4x3 ızgara, 120 dakika, her gün sıfırlanır, çıkıp girince kaybolmaz.
-- Kind: cash, power, boost_cash, skin_crate, effect_crate, special_crate. Cash ve güç Rebirth'e göre ölçeklenir.
Config.PlaytimeRewards = {
	{ Minutes = 5, Kind = "cash", Amount = 750 },
	{ Minutes = 10, Kind = "cash", Amount = 300 },
	{ Minutes = 15, Kind = "power", Amount = 300 },
	{ Minutes = 25, Kind = "cash", Amount = 500 },
	{ Minutes = 35, Kind = "boost_cash", Amount = 10 },
	{ Minutes = 45, Kind = "boost_cash", Amount = 15 },
	{ Minutes = 60, Kind = "cash", Amount = 2000 },
	{ Minutes = 75, Kind = "skin_crate", Amount = 1 },
	{ Minutes = 90, Kind = "boost_cash", Amount = 20 },
	{ Minutes = 110, Kind = "cash", Amount = 4000 },
	{ Minutes = 130, Kind = "effect_crate", Amount = 1 },
	{ Minutes = 150, Kind = "special_crate", Amount = 1 },
}
Config.SpecialCrate = { Cash = 6000, Power = 2500, BotMinRarity = "rare" }
-- Haftalık giriş: her gün bir ödül, gün kaçarsa seri baştan. 7. gün özel tank skini + büyük Gold.
Config.WeeklyRewards = {
	{ Kind = "cash", Amount = 500 },
	{ Kind = "power", Amount = 600 },
	{ Kind = "boost_cash", Amount = 30 },
	{ Kind = "skin_crate", Amount = 1 },
	{ Kind = "boost_cash", Amount = 30 },
	{ Kind = "bot_crate", Amount = 1 },
	{ Kind = "weekly_special", Amount = 15000, Cosmetic = "paint_weekly" },
}
Config.BotCrateMinRarity = "rare"
function Config.RewardScale(rebirths)
	return 1 + 0.5 * (rebirths or 0)
end

-- VIP / MVP (Game Pass, kalıcı). MVP, VIP'in her şeyini içerir.
Config.Premium = {
	vip = { CashMult = 1.25, Tag = "[VIP]", TagColor = Color3.fromRGB(255, 205, 60), NameColor = Color3.fromRGB(255, 235, 150), Skin = "paint_vip", Effect = "fx_vip" },
	mvp = { CashMult = 1.5, Tag = "[MVP]", TagColor = Color3.fromRGB(80, 230, 255), NameColor = Color3.fromRGB(170, 245, 255), Skin = "paint_mvp", Effect = "fx_mvp" },
}

-- Robot üssü (tycoon)
Config.BaseFloors = {
	{ Slots = 8, Price = 0, Rebirths = 0 },
	{ Slots = 8, Price = 2500, Rebirths = 2 },
	{ Slots = 10, Price = 7500, Rebirths = 4 },
}

-- Yuva numaraları katlar boyunca devam eder. İlk katın öncesinde 0 yuva vardır.
function Config.BaseCapacity(floors)
	local total = 0
	for i = 1, floors do
		total = total + Config.BaseFloors[i].Slots
	end
	return total
end

Config.OfflineCapHours = 2
Config.OfflineRate = 0 -- Üretim yalnız aktif oyun sırasında.
Config.BankCapHours = 4                          -- toplanmayan Gold en fazla bu kadar birikir
Config.PlotRows = { 124, 286 }
-- X, Z, genişlik ve uzunluk hem çizim hem yaya hızında ortak.
Config.SpeedLanes = {
	{0, 137.5, 10, 103},
	{-137, 205, 238, 10},
	{137, 205, 238, 10},
}
function Config.OnSpeedLane(pos)
	if pos.Y < 0 or pos.Y > 8 then return false end
	for _, lane in ipairs(Config.SpeedLanes) do
		if math.abs(pos.X-lane[1]) <= lane[3]/2 and math.abs(pos.Z-lane[2]) <= lane[4]/2 then return true end
	end
	return false
end
Config.PlotCols = { -75, 75, -225, 225 }

-- Global liderlik panoları (OrderedDataStore)
Config.BoardOrder = { "cash", "power", "rebirths", "rescued", "playtime" }
Config.Boards = {
	cash = { Store = "RR_Top_Gold_v1", Color = Color3.fromRGB(255, 205, 60), Title = { en = "TOP GOLD", tr = "EN ÇOK GOLD" } },
	power = { Store = "RR_Top_Power_v1", Color = Color3.fromRGB(255, 120, 60), Title = { en = "TOP POWER", tr = "EN ÇOK GÜÇ" } },
	rebirths = { Store = "RR_Top_Rebirths_v1", Color = Color3.fromRGB(190, 120, 255), Title = { en = "TOP REBIRTHS", tr = "EN ÇOK REBIRTH" } },
	rescued = { Store = "RescueRobot_Rescued_v1", Color = Color3.fromRGB(70, 200, 255), Title = { en = "TOP RESCUED", tr = "EN ÇOK KURTARAN" } },
	playtime = { Store = "RR_Top_Playtime_v1", Color = Color3.fromRGB(90, 220, 120), Title = { en = "TOP PLAYTIME", tr = "EN UZUN OYNAYAN" } },
}

Config.Titles.collector = { en = "Master Collector", tr = "Usta Koleksiyoncu" }

-- Kayıt
Config.ProfileStore = "RescueRobot_Profile_v1"
Config.LeaderboardStore = "RescueRobot_Rescued_v1"
Config.DataVersion = 5
Config.AutosaveInterval = 120
Config.SessionLockTimeout = 120
Config.LeaderboardRefresh = 60

-- Güvenlik
Config.RequestInterval = 0.25

function Config.LevelFromXp(xp)
	xp = math.max(0, tonumber(xp) or 0)
	return 1 + math.floor(math.sqrt(xp / 40))
end

local function gripCapacity(level)
	local n = 0
	for _, at in ipairs(Config.GripCapacityAt) do
		if level >= at then
			n = n + 1
		end
	end
	return n
end

function Config.GetStats(equipped, statLevels, tankId)
	local tank = Config.Tanks[tankId or "starter"] or Config.Tanks.starter
	local function lv(name)
		local s = statLevels and statLevels[name]
		return (s and s.Level) or 1
	end
	local drive = Config.Parts[equipped.Drive] or Config.Parts.road_wheels
	local motor = Config.Parts[equipped.Motor] or Config.Parts.basic_motor
	local tool = Config.Parts[equipped.Tool] or Config.Parts.rescue_claw
	local battery = Config.Parts[equipped.Battery] or Config.Parts.power_cell
	local utility = Config.Parts[equipped.Utility] or Config.Parts.no_utility
	local speed = motor.Speed * (1 + Config.EngineSpeedPerLevel * (lv("Engine") - 1)) * tank.Speed
	return {
		Tank = tankId or "starter",
		RescueSpeed = tank.RescueSpeed,
		PowerMult = tank.PowerMult,
		Speed = math.floor(speed * 10 + 0.5) / 10,
		GroundMult = drive.GroundMult or 1,
		RubbleMult = drive.RubbleMult or 1,
		WaterMult = drive.WaterMult or 1,
		RubbleReduction = utility.RubbleReduction or 0,
		Range = tool.Range + (utility.RangeBonus or 0) + (lv("Grip") - 1),
		Capacity = tool.Capacity + gripCapacity(lv("Grip")) + tank.Capacity,
		Duration = battery.Duration + Config.BatterySecondsPerLevel * (lv("Battery") - 1) + tank.Durability,
		Climb = math.min(Config.MaxClimb, Config.BaseClimb + Config.ClimbPerLevel * (lv("Suspension") - 1) + (drive.ClimbBonus or 0)),
		Power = lv("Power") + (tool.PowerBonus or 0),
		Floats = drive.Floats == true,
		Turn = Config.BaseTurn + Config.TurnPerLevel * (lv("Handling") - 1),
		Accel = math.max(Config.MinAccel, Config.BaseAccel - Config.AccelPerLevel * (lv("Handling") - 1)),
		ClawScale = 1 + 0.05 * (lv("Grip") - 1),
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
