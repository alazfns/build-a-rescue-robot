-- Config: oyunun bütün denge değerleri tek yerde.
-- Sunucu ve istemci ikisi de okur; para/ödül kararını yalnız sunucu verir.

local Config = {}

Config.Version = "1.2.0"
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

---------------------------------------------------------------- AFK ödülleri
Config.WorkerCashPerRobot = 1      -- oyundayken dakikada robot başı para
Config.WorkerCap = 60              -- en fazla 60 işçi sayılır
Config.Gifts = { -- oyunda kalma hediyeleri (dakika, para). İlk dakikalarda sık, sonra seyrek.
	{ Minutes = 2, Cash = 50 },
	{ Minutes = 5, Cash = 100 },
	{ Minutes = 10, Cash = 250 },
	{ Minutes = 15, Cash = 250 },
	{ Minutes = 20, Cash = 300 },
	{ Minutes = 30, Cash = 500 },
	{ Minutes = 45, Cash = 800 },
	{ Minutes = 60, Cash = 1500 },
}

---------------------------------------------------------------- v1.1: oyunda tutma (ilk 10 dakika)
-- Çaylak görev zinciri: sırayla açılır, her adım küçük ödül, sonuncusu büyük.
-- Tahmini süre: 1-3 ilk görev (~3 dk), 4 eğitim (~1 dk), 5 parça, 6 SV2 görevi (~3 dk), 7-9 (~2 dk), 10: 10. dakika hediyesi.
Config.Starter = {
	{ Id = "start", Goal = 1, Cash = 50, Text = { en = "Start a mission (MISSIONS)", tr = "Bir görev başlat (GÖREVLER)" } },
	{ Id = "rescue", Goal = 3, Cash = 75, Text = { en = "Rescue 3 robots", tr = "3 robot kurtar" } },
	{ Id = "complete", Goal = 1, Cash = 100, Text = { en = "Complete a mission", tr = "Bir görevi bitir" } },
	{ Id = "train", Goal = 1, Cash = 100, Text = { en = "Level up at a TRAINING YARD station", tr = "EĞİTİM ALANI'nda bir istasyonda seviye atla" } },
	{ Id = "buy", Goal = 1, Cash = 50, Text = { en = "Buy a new part in GARAGE", tr = "GARAJ'dan yeni bir parça al" } },
	{ Id = "level2", Goal = 1, Cash = 200, Text = { en = "Complete a mission at LV 2", tr = "Bir görevi SV 2'de bitir" } },
	{ Id = "stars", Goal = 5, Cash = 150, Text = { en = "Collect 5 stars", tr = "5 yıldız topla" } },
	{ Id = "debris", Goal = 1, Cash = 150, Text = { en = "Clear a debris pile", tr = "Bir enkazı kaldır" } },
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
Config.DailyRewards = { 200, 250, 400, 600, 800, 1000, 2000 }
Config.Community = { Interval = 480, Duration = 240, Goal = 30, BasePay = 200, PerRobot = 15 }
Config.Rarity = {
	{ Id = "legend", Chance = 0.005, Mult = 20, Color = Color3.fromRGB(193, 126, 255) },
	{ Id = "gold", Chance = 0.03, Mult = 5, Color = Color3.fromRGB(255, 200, 60) },
}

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
	train = { Goal = 600, Reward = 300, Text = { en = "Train for 10 minutes", tr = "10 dakika eğit" } },
	rescue = { Goal = 5, Reward = 300, Text = { en = "Rescue 5 robots", tr = "5 robot kurtar" } },
	debris = { Goal = 2, Reward = 250, Text = { en = "Clear 2 debris", tr = "2 enkaz kaldır" } },
	stars = { Goal = 3, Reward = 400, Text = { en = "Earn 3 stars", tr = "3 yıldız kazan" } },
	missions = { Goal = 2, Reward = 350, Text = { en = "Complete 2 missions", tr = "2 görev bitir" } },
}
Config.QuestOrder = { "train", "rescue", "debris", "stars", "missions" }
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
	training2x = { Id = 0, Order = 1, Name = { en = "2x Training", tr = "2x Eğitim" }, Desc = { en = "All training stations twice as fast, forever", tr = "Bütün istasyonlar kalıcı 2 kat hızlı" } },
	vip = { Id = 0, Order = 2, Name = { en = "VIP", tr = "VIP" }, Desc = { en = "2x daily reward, VIP title, gold paint", tr = "2x günlük ödül, VIP unvanı, altın boya" } },
	petslot = { Id = 0, Order = 3, Name = { en = "+1 Pet Slot", tr = "+1 Pet Yuvası" }, Desc = { en = "Equip one more drone", tr = "Bir dron daha tak" } },
	autogift = { Id = 0, Order = 4, Name = { en = "Auto Gifts", tr = "Otomatik Hediye" }, Desc = { en = "Playtime gifts are claimed for you", tr = "Oyunda kalma hediyeleri kendiliğinden alınır" } },
}
Config.Products = {
	boost30 = { Id = 0, Order = 1, Kind = "boost", Minutes = 30, Name = { en = "3x Training (30 min)", tr = "3x Eğitim (30 dk)" } },
	cash_small = { Id = 0, Order = 2, Kind = "cash", Cash = 2500, Name = { en = "$2,500", tr = "$2.500" } },
	cash_big = { Id = 0, Order = 3, Kind = "cash", Cash = 12000, Name = { en = "$12,000", tr = "$12.000" } },
	battery = { Id = 0, Order = 4, Kind = "battery", Name = { en = "Battery Refill (in mission)", tr = "Batarya Doldur (görevde)" } },
	paint_gold = { Id = 0, Order = 5, Kind = "cosmetic", Cosmetic = "paint_gold", Name = { en = "Gold Paint", tr = "Altın Boya" } },
	petskin_gold = { Id = 0, Order = 6, Kind = "cosmetic", Cosmetic = "petskin_gold", Name = { en = "Gold Drone Skin", tr = "Altın Dron Kaplaması" } },
}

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
Config.DataVersion = 4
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
		Range = tool.Range + (utility.RangeBonus or 0) + (lv("Grip") - 1),
		Capacity = tool.Capacity + gripCapacity(lv("Grip")),
		Duration = battery.Duration + Config.BatterySecondsPerLevel * (lv("Battery") - 1),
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
