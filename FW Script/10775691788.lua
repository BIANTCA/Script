local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local player = Players.LocalPlayer

	local GameData = {}
	GameData.Inferred = {}
	GameData.Config = {}
	GameData.Eggs = {}
	GameData.Weekly = {}
	GameData.WinterPass = {}
	GameData.Daily = {}
	GameData.Advent = {}
	GameData.Forever = {}
	GameData.PlayGifts = {}
	GameData.Quests = {}
	GameData.LuckyCatch = {}
	GameData.Mecha = {}
	GameData.LiveOps = {}
	GameData.RainbowEgg = {}
	GameData.Settings = {}
	GameData.Supporter = {}
	GameData.LiftLevels = {}
	GameData.LikeRules = {}
	GameData.HatchFeed = {}
	GameData.Misc = {}
	GameData.Config.Zones = {
	{
		["id"] = "town",
		["name"] = "Egg Town",
		["rarity"] = "Common",
		["from"] = 0,
		["to"] = 100
	},
	{
		["id"] = "skyline",
		["name"] = "The Skyline",
		["rarity"] = "Uncommon",
		["from"] = 100,
		["to"] = 1000
	},
	{
		["id"] = "clouds",
		["name"] = "Cloud Kingdom",
		["rarity"] = "Rare",
		["from"] = 1000,
		["to"] = 20000
	},
	{
		["id"] = "space",
		["name"] = "Edge of Space",
		["rarity"] = "Epic",
		["from"] = 20000,
		["to"] = 1000000
	},
	{
		["id"] = "moon",
		["name"] = "The Moon",
		["rarity"] = "Legendary",
		["from"] = 1000000,
		["to"] = 1000000000
	},
	{
		["id"] = "sun",
		["name"] = "The Sun",
		["rarity"] = "Mythic",
		["from"] = 1000000000,
		["to"] = 10000000000000
	},
	{
		["id"] = "universe",
		["name"] = "The Universe",
		["rarity"] = "Cosmic",
		["from"] = 10000000000000,
		["to"] = 1e27
	},
	{
		["id"] = "multiverse",
		["name"] = "The Multiverse",
		["rarity"] = "Multiversal",
		["from"] = 1e27,
		["to"] = 1e36
	},
	{
		["id"] = "glitch",
		["name"] = "The Glitch",
		["rarity"] = "Glitched",
		["from"] = 1e36,
		["to"] = 1e45
	},
	{
		["id"] = "crimson",
		["name"] = "The Crimson Verse",
		["rarity"] = "Crimson",
		["from"] = 1e45,
		["to"] = 1e54
	},
	{
		["id"] = "first",
		["name"] = "The First Egg",
		["rarity"] = "Divine",
		["from"] = 1e54,
		["to"] = 1e63
	},
	{
		["id"] = "shell",
		["name"] = "The Cracked Shell",
		["rarity"] = "Divine",
		["from"] = 1e63,
		["to"] = 1e72
	},
	{
		["id"] = "yolk",
		["name"] = "The Golden Yolk",
		["rarity"] = "Divine",
		["from"] = 1e72,
		["to"] = 1e81
	},
	{
		["id"] = "nest",
		["name"] = "The World Nest",
		["rarity"] = "Divine",
		["from"] = 1e81,
		["to"] = 1e90
	},
	{
		["id"] = "hen",
		["name"] = "The Great Hen",
		["rarity"] = "Divine",
		["from"] = 1e90,
		["to"] = 1e99
	}
}
	GameData.Config.RarityOrder = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Cosmic",
	"Multiversal",
	"Glitched",
	"Crimson",
	"Divine"
}
	GameData.Config.PetRarities = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Cosmic",
	"Secret",
	"Eternal",
	"Divine"
}
	GameData.Config.Rarities = {
	["Common"] = {
		["order"] = 1,
		["hatch"] = 8,
		["petSize"] = 2.5,
		["color"] = Color3.fromRGB(200, 204, 214)
	},
	["Uncommon"] = {
		["order"] = 2,
		["hatch"] = 15,
		["petSize"] = 3.65,
		["color"] = Color3.fromRGB(110, 220, 120)
	},
	["Rare"] = {
		["order"] = 3,
		["hatch"] = 30,
		["petSize"] = 5.8,
		["color"] = Color3.fromRGB(70, 150, 255)
	},
	["Epic"] = {
		["order"] = 4,
		["hatch"] = 60,
		["petSize"] = 6.3,
		["color"] = Color3.fromRGB(180, 90, 255)
	},
	["Legendary"] = {
		["order"] = 5,
		["hatch"] = 120,
		["petSize"] = 9.7,
		["color"] = Color3.fromRGB(255, 190, 40)
	},
	["Mythic"] = {
		["order"] = 6,
		["hatch"] = 240,
		["petSize"] = 11,
		["color"] = Color3.fromRGB(255, 96, 60)
	},
	["Cosmic"] = {
		["order"] = 7,
		["hatch"] = 480,
		["petSize"] = 12.8,
		["color"] = Color3.fromRGB(120, 230, 255)
	},
	["Multiversal"] = {
		["order"] = 8,
		["hatch"] = 900,
		["petSize"] = 14.6,
		["color"] = Color3.fromRGB(255, 120, 240)
	},
	["Glitched"] = {
		["order"] = 9,
		["hatch"] = 1800,
		["petSize"] = 17,
		["color"] = Color3.fromRGB(40, 255, 140)
	},
	["Crimson"] = {
		["order"] = 10,
		["hatch"] = 3600,
		["petSize"] = 18.1,
		["color"] = Color3.fromRGB(230, 30, 50)
	},
	["Divine"] = {
		["order"] = 11,
		["hatch"] = 7200,
		["petSize"] = 19.7,
		["color"] = Color3.fromRGB(255, 232, 140)
	}
}
	GameData.Config.Mutations = {
	{
		["id"] = "gold",
		["name"] = "Gold",
		["mult"] = 2,
		["weight"] = 60,
		["reflect"] = 0.3,
		["color"] = Color3.fromRGB(255, 200, 50)
	},
	{
		["id"] = "diamond",
		["name"] = "Diamond",
		["mult"] = 3,
		["weight"] = 18,
		["reflect"] = 0.45,
		["color"] = Color3.fromRGB(120, 225, 255)
	},
	{
		["id"] = "rainbow",
		["name"] = "Rainbow",
		["mult"] = 8,
		["weight"] = 5,
		["rainbow"] = true,
		["color"] = Color3.fromRGB(255, 130, 220)
	},
	{
		["id"] = "darkmatter",
		["name"] = "Dark Matter",
		["mult"] = 20,
		["weight"] = 1.4,
		["reflect"] = 0.1,
		["color"] = Color3.fromRGB(130, 70, 230)
	}
}
	GameData.Config.Benches = {
	{
		["name"] = "Plank Bar",
		["gain"] = 60,
		["cost"] = 0,
		["color"] = Color3.fromRGB(214, 160, 100)
	},
	{
		["name"] = "Stone Bar",
		["gain"] = 200,
		["cost"] = 0,
		["color"] = Color3.fromRGB(190, 194, 204)
	},
	{
		["name"] = "Steel Bar",
		["gain"] = 600,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 120, 40)
	},
	{
		["name"] = "Lucky Block Bar",
		["gain"] = 2000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 176, 40)
	},
	{
		["name"] = "Racing Bar",
		["gain"] = 6000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(236, 60, 60)
	},
	{
		["name"] = "Donut Bar",
		["gain"] = 20000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 140, 200)
	},
	{
		["name"] = "Diamond Bar",
		["gain"] = 350000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(120, 210, 255)
	},
	{
		["name"] = "Inferno Bar",
		["gain"] = 2000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 110, 30)
	},
	{
		["name"] = "Earth Bar",
		["gain"] = 14000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(90, 190, 255)
	},
	{
		["name"] = "Magic Portal Bar",
		["gain"] = 70000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(200, 100, 255)
	},
	{
		["name"] = "Black Hole Bar",
		["gain"] = 300000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 150, 40)
	},
	{
		["name"] = "Divine Bar",
		["gain"] = 1500000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 236, 160)
	},
	{
		["name"] = "Seraph Bar",
		["gain"] = 2300000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(225, 240, 255)
	},
	{
		["name"] = "Neon Glitch Bar",
		["gain"] = 3500000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 70, 200)
	},
	{
		["name"] = "Ion Bar",
		["gain"] = 5300000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(80, 225, 255)
	},
	{
		["name"] = "Arcforge Bar",
		["gain"] = 8000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(240, 170, 80)
	},
	{
		["name"] = "Thornwrath Bar",
		["gain"] = 12000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(120, 225, 90)
	},
	{
		["name"] = "Oni Bar",
		["gain"] = 22000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 70, 70)
	},
	{
		["name"] = "Reaver Bar",
		["gain"] = 54000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(170, 110, 255)
	},
	{
		["name"] = "Xenoshell Bar",
		["gain"] = 110000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(110, 255, 200)
	},
	{
		["name"] = "Chroma Bar",
		["gain"] = 340000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 120, 230)
	},
	{
		["name"] = "Singularity Bar",
		["gain"] = 1400000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(200, 90, 255)
	},
	{
		["name"] = "Sovereign Bar",
		["gain"] = 6400000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 225, 140)
	},
	{
		["name"] = "Dragonfire Bar",
		["gain"] = 16000000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(255, 130, 40)
	},
	{
		["name"] = "Chaosbringer Bar",
		["gain"] = 81000000000000,
		["cost"] = 0,
		["color"] = Color3.fromRGB(150, 100, 255)
	}
}
	GameData.Config.NEW_BARS = {
	{
		["after"] = "Donut Bar",
		["name"] = "Moonstone Bar",
		["gain"] = 50000,
		["key"] = 30,
		["color"] = Color3.fromRGB(190, 200, 255)
	},
	{
		["after"] = "Moonstone Bar",
		["name"] = "Crystal Bar",
		["gain"] = 130000,
		["key"] = 31,
		["color"] = Color3.fromRGB(180, 120, 255)
	},
	{
		["after"] = "Diamond Bar",
		["name"] = "Solar Flare Bar",
		["gain"] = 850000,
		["key"] = 32,
		["color"] = Color3.fromRGB(255, 200, 60)
	},
	{
		["after"] = "Inferno Bar",
		["name"] = "Meteor Bar",
		["gain"] = 5300000,
		["key"] = 33,
		["color"] = Color3.fromRGB(255, 80, 60)
	},
	{
		["after"] = "Earth Bar",
		["name"] = "Ringed Planet Bar",
		["gain"] = 32000000,
		["key"] = 34,
		["color"] = Color3.fromRGB(240, 200, 130)
	},
	{
		["after"] = "Magic Portal Bar",
		["name"] = "Supernova Bar",
		["gain"] = 150000000,
		["key"] = 35,
		["color"] = Color3.fromRGB(255, 90, 170)
	},
	{
		["after"] = "Black Hole Bar",
		["name"] = "Halo Bar",
		["gain"] = 700000000,
		["key"] = 36,
		["color"] = Color3.fromRGB(255, 200, 90)
	}
}
	GameData.Config.Curl = {
	["OUT"] = 9.4,
	["ACROSS"] = -19,
	["ON"] = 4.3,
	["OFF"] = 7.5,
	["ANIM"] = "rbxassetid://123503560632606",
	["ANIM_LEN"] = 1.05,
	["ANIM_MAX"] = 9,
	["BOOST_MULT"] = 2,
	["BOOST_LEN"] = 1.5,
	["BUBBLE_LIFE"] = 4,
	["AURA_2X"] = 3,
	["STALL_OUT"] = 1,
	["STALL_ACROSS"] = 19,
	["BUBBLE_GAP"] = { 4, 6 }
}
	GameData.Config.Bench = {
	["OUT"] = 9,
	["ACROSS"] = 20,
	["PAD_Y"] = 1.75,
	["LIE"] = Vector3.new(0, 0.55, 0.35),
	["BAR_REST"] = Vector3.new(0, 3.75, 2.75),
	["BAR_UP"] = Vector3.new(0, 4.25, 1.3),
	["BAR_DOWN"] = Vector3.new(0, 3, 1.2),
	["GRIP"] = 1.15,
	["TICK"] = 0.95,
	["REP_GAP"] = 0.2,
	["REP_TIME"] = 0.34
}
	GameData.Config.Toss = {
	["SHORT_MAX"] = 1.2,
	["SHORT_POW"] = 1.3,
	["FLOOR_M"] = 6,
	["METER_LEVELS"] = 4,
	["METER_ZONE"] = 0.12,
	["PERFECT_NEED"] = 0.75,
	["TOP_HEIGHT"] = 1.2,
	["TOP_FRAMES"] = 0.6,
	["LUCK_TOP"] = 3,
	["PERFECT_LUCK"] = 1.25,
	["LUCKY_MULT"] = 100,
	["LUCKY_ROLLS"] = 100,
	["TOP_MUT_LUCK"] = 2.5,
	["FALL"] = 1.2,
	["REVEAL_MIN"] = 6.5,
	["THROW"] = 0.82,
	["NEAR_MISS"] = 0.2,
	["SUPER_AFTER"] = 15,
	["OLD_M"] = 0,
	["METER"] = {
		["BASE"] = 0.55,
		["TOP"] = 2.6,
		["DEAD"] = 0.35,
		["GRACE"] = 0.45,
		["LOCK_HOLD"] = 0.5
	},
	["RATINGS"] = {
		{
			["min"] = 0.92,
			["name"] = "PERFECT!",
			["color"] = Color3.fromRGB(120, 255, 120)
		},
		{
			["min"] = 0.72,
			["name"] = "GREAT!",
			["color"] = Color3.fromRGB(70, 240, 185)
		},
		{
			["min"] = 0.45,
			["name"] = "GOOD",
			["color"] = Color3.fromRGB(255, 220, 80)
		},
		{
			["min"] = 0,
			["name"] = "BAD",
			["color"] = Color3.fromRGB(255, 90, 90)
		}
	},
	["TOP_WINDOW"] = { 0.01, 0.03 },
	["CLIMB"] = { 1.3, 6 }
}
	GameData.Config.REBIRTH_POWER = {
	1,
	1.2,
	2.1,
	3.5,
	6.6,
	12.6,
	71,
	190,
	500,
	1280,
	3300
}
	GameData.Config.STRENGTH_NEED = {
	1200,
	26000,
	110000,
	1000000,
	17000000,
	600000000,
	20000000000,
	330000000000,
	3700000000000,
	38000000000000,
	230000000000000,
	2000000000000000,
	2.9e16,
	9.4e17,
	3.8e18
}
	GameData.Config.LEVELS_PER_ZONE = {
	3,
	3,
	3,
	6,
	21,
	36,
	27,
	27,
	36,
	30,
	45,
	99,
	228,
	306,
	249
}
	GameData.Config.StrengthBoost = {
	["productIds"] = {
		3730607737,
		3730607744,
		3730607749,
		3730607759,
		3730607761,
		3730607768,
		3730607773,
		3730607780
	}
}
	GameData.Config.WeightClasses = {
	{
		["name"] = "COLOSSAL",
		["chance"] = 0.005,
		["min"] = 2.4,
		["max"] = 3,
		["color"] = Color3.fromRGB(255, 80, 200)
	},
	{
		["name"] = "HUGE",
		["chance"] = 0.045,
		["min"] = 1.8,
		["max"] = 2.4,
		["color"] = Color3.fromRGB(255, 190, 40)
	},
	{
		["name"] = "BIG",
		["chance"] = 0.15,
		["min"] = 1.3,
		["max"] = 1.8,
		["color"] = Color3.fromRGB(110, 230, 255)
	},
	{
		["name"] = "",
		["chance"] = 1,
		["min"] = 0.8,
		["max"] = 1.3,
		["color"] = Color3.fromRGB(255, 255, 255)
	}
}
	GameData.Config.GiantClasses = {
	{
		["name"] = "BEHEMOTH",
		["chance"] = 1e-6,
		["min"] = 3.3,
		["max"] = 3.59,
		["size"] = { 20, 28 },
		["color"] = Color3.fromRGB(170, 80, 255),
		["span"] = {
			["SIZE_SOFT"] = 280,
			["SIZE_MAX"] = 480,
			["FLOOR"] = { 200, 360, 170 },
			["TALL"] = { 320, 520, 220 }
		}
	},
	{
		["name"] = "TITANIC",
		["chance"] = 0.00125,
		["min"] = 3.1,
		["max"] = 3.29,
		["size"] = { 10, 17 },
		["bands"] = {
			{ 0.983, 0, 0.34 },
			{ 0.017, 0.37, 1 }
		},
		["spread"] = { 0.6, 1 },
		["color"] = Color3.fromRGB(255, 130, 40),
		["span"] = {
			["SIZE_SOFT"] = 160,
			["SIZE_MAX"] = 300,
			["FLOOR"] = { 120, 240, 120 },
			["TALL"] = { 200, 330, 150 }
		}
	}
}
	GameData.Config.Fuse = {
	["INPUT"] = 3,
	["PRICE_SECONDS"] = 180,
	["ONE_MUT"] = 2,
	["MANY_MUT"] = 3,
	["BIAS"] = 0.6
}
	GameData.Config.LuckBands = {
	{
		["from"] = 1,
		["to"] = 2,
		["chance"] = 0.882,
		["color"] = Color3.fromRGB(255, 255, 255)
	},
	{
		["from"] = 2,
		["to"] = 6,
		["chance"] = 0.1,
		["color"] = Color3.fromRGB(80, 240, 90)
	},
	{
		["from"] = 6,
		["to"] = 30,
		["chance"] = 0.016,
		["color"] = Color3.fromRGB(70, 165, 255)
	},
	{
		["from"] = 30,
		["to"] = 150,
		["chance"] = 0.0018,
		["color"] = Color3.fromRGB(195, 100, 255)
	},
	{
		["from"] = 150,
		["to"] = 750,
		["chance"] = 0.00018,
		["color"] = Color3.fromRGB(255, 200, 40)
	},
	{
		["from"] = 750,
		["to"] = 3750,
		["chance"] = 0.00002,
		["color"] = Color3.fromRGB(255, 60, 78)
	}
}
	GameData.Config.LuckDirector = {
	["DRY_MIN"] = 45,
	["DRY_MAX"] = 100,
	["DRY_LUCK"] = 1.5,
	["DRY_MIN_N"] = 2,
	["DRY_FORCE_N"] = 7,
	["BEGIN_TOSSES"] = 15,
	["BEGIN_LUCK"] = 2,
	["BEGIN_BIG_AT"] = 6,
	["BEGIN_GOLD_AT"] = 12,
	["AWAY"] = 14400,
	["HOT_STEP"] = 0.15,
	["HOT_MAX"] = 0.45,
	["WARM_STEP"] = 0.05,
	["WARM_EVERY"] = 600,
	["WARM_MAX"] = 0.3,
	["CAP"] = 3,
	["WALL_START"] = 480,
	["WALL_EVERY"] = 240,
	["WALL_STEP"] = 0.1,
	["WALL_MAX"] = 0.4,
	["WALL_FADE"] = 60,
	["DAY_GAP"] = 72000,
	["REPEAT_DIV"] = { 200, 2.5, 1.9 },
	["BIG"] = { 1.3, 1.8 },
	["COLOSSAL"] = { 2.4, 3 }
}
	GameData.Config.SecondEggLuck = {
	["egg"] = 2
}
	GameData.Config.RankTiers = {
	{
		["upTo"] = 3,
		["tier"] = "gold",
		["top"] = Color3.fromRGB(255, 250, 205),
		["color"] = Color3.fromRGB(255, 190, 40)
	},
	{
		["upTo"] = 6,
		["tier"] = "silver",
		["top"] = Color3.fromRGB(250, 252, 255),
		["color"] = Color3.fromRGB(176, 190, 214)
	},
	{
		["upTo"] = 10,
		["tier"] = "bronze",
		["top"] = Color3.fromRGB(255, 226, 196),
		["color"] = Color3.fromRGB(214, 128, 62)
	},
	{
		["upTo"] = 100,
		["tier"] = "plain",
		["top"] = Color3.fromRGB(255, 255, 255),
		["color"] = Color3.fromRGB(225, 225, 232)
	}
}
	GameData.Config.LuckPass = {
	["LuckyPass"] = 5,
	["MegaLucky"] = 20
}
	GameData.Config.StayLucky = {
	["ON"] = true,
	["DELAY"] = 0.8,
	["WAIT"] = 8,
	["ARM"] = 0.8,
	["MEGA_W"] = 0.645,
	["LUCKY_W"] = 0.335
}
	GameData.Config.AbuseKeep = {
	["ON"] = true,
	["POLL"] = 0.5,
	["DELAY"] = 1.2,
	["WAIT"] = 8,
	["SETTLE"] = 0.4,
	["ARM"] = 0.8,
	["WITHIN"] = 1800
}
	GameData.Config.PetKg = {
	["HayfieldChick"] = 0.8,
	["CloverBunny"] = 2.5,
	["MudsnoutPiglet"] = 8,
	["BrambleFox"] = 9,
	["OrchardGoose"] = 11,
	["StonehornRam"] = 60,
	["RooftopPigeon"] = 0.5,
	["AlleyRat"] = 0.6,
	["MaskedRaccoon"] = 8,
	["RustwingHawk"] = 12,
	["NeonRazorMantis"] = 35,
	["SkylineGargoyle"] = 450,
	["SkydropFinch"] = 0.3,
	["CottoncloudLamb"] = 22,
	["NimbusOwl"] = 30,
	["NimbusGriffin"] = 380,
	["SkycoilSerpent"] = 420,
	["IcewingBat"] = 3,
	["AuroraLynx"] = 35,
	["LightningKirin"] = 420,
	["BlizzardWyvern"] = 1800,
	["TempestSovereign"] = 9000,
	["MoonjackHare"] = 6,
	["SilverdustMoth"] = 8,
	["MoonscarScorpion"] = 70,
	["NightsilverFenrir"] = 650,
	["CrescentChimera"] = 1400,
	["EclipseWarden"] = 8000,
	["CoalSalamander"] = 18,
	["FurnaceBasilisk"] = 700,
	["GoldmaneLion"] = 300,
	["MagmaHydra"] = 5500,
	["PhoenixImperator"] = 7000,
	["StarlightJelly"] = 15,
	["NebulaOctopus"] = 60,
	["SaturnStag"] = 520,
	["QuasarChimera"] = 2400,
	["SupernovaDragon"] = 18000,
	["CelestialLeviathan"] = 26000,
	["GalacticArchitect"] = 75000,
	["MirrorWolf"] = 95,
	["ParadoxOwl"] = 900,
	["InvertedColossus"] = 40000,
	["FractureCrownDragon"] = 52000,
	["ParadoxMonarch"] = 110000,
	["PixelbiteFox"] = 12,
	["MissingMaterialGolem"] = 21000,
	["LagspikeWasp"] = 400,
	["BluescreenLeviathan"] = 48000,
	["RenderfaultHydra"] = 64000,
	["TheException"] = 240000,
	["BloodhornMinotaur"] = 1300,
	["AshfangCerberus"] = 1900,
	["ManticoreOfThorns"] = 3600,
	["CinderReaper"] = 7500,
	["GoldenNineTailedFox"] = 6000,
	["AureateLeviathan"] = 180000,
	["AureliaSkyPhoenix"] = 40000,
	["GoldenSkyGuardian"] = 120000,
	["CelestialStagOfManyEyes"] = 400000,
	["EmberclawGuardian"] = 9000,
	["GoldenScorpionGuardian"] = 14000,
	["EmbermawLanternfish"] = 30000,
	["AmberEyedScorpionGuardian"] = 60000,
	["MoltenStoneGuardian"] = 500000,
	["AmberwingSprite"] = 800,
	["GoldenGlider"] = 1200,
	["GoldenMammothGuardian"] = 220000,
	["InfernoLeviathan"] = 520000,
	["VineheartSloth"] = 2500,
	["EmeraldEyedEarthwarden"] = 90000,
	["GaiasNightwing"] = 35000,
	["VerdantWorldwarden"] = 650000,
	["AzureSkywarden"] = 1800,
	["RegalStarfeather"] = 5200,
	["StarlightGryphon"] = 70000,
	["ThunderRooster"] = 800000,
	["GrumpyRainFrog"] = 1.2,
	["SpaceWaterBear"] = 40,
	["SunburntLobster"] = 9,
	["MaybeCat"] = 5,
	["KillerClownfish"] = 6,
	["BloodhourWidow"] = 90,
	["GoldenHamster"] = 3,
	["MagmaPangolin"] = 300,
	["UnbotheredCapybara"] = 65,
	["AmberRex"] = 8000,
	["Leshy"] = 400,
	["MoonjumpCow"] = 700,
	["TheVisitor"] = 30,
	["GoldDripEagle"] = 14,
	["IslandTurtle"] = 2500,
	["RedEyedMoth"] = 60,
	["ImmortalSnail"] = 2500,
	["DiscoHog"] = 4800,
	["GymGorilla"] = 9000,
	["EndlessJaws"] = 90000,
	["AuroraYeti"] = 250000,
	["Longneck"] = 1000000,
	["NeonCyberJackal"] = 140,
	["NeonSaberTiger"] = 1100,
	["CrystalhornRhino"] = 3200,
	["AzureSkybladeGriffin"] = 4500,
	["CrimsonMechadragon"] = 60000,
	["ScarfPenguin"] = 120,
	["GlacierBear"] = 3500,
	["FrostNarwhal"] = 1600,
	["FrostPegasus"] = 4500,
	["YetiKing"] = 60000,
	["JingleDeer"] = 650,
	["CrystalDragon"] = 3000
}
	GameData.Config.PetNames = {
	["HayfieldChick"] = "Chick",
	["CloverBunny"] = "Bunny",
	["MudsnoutPiglet"] = "Piglet",
	["BrambleFox"] = "Fox",
	["OrchardGoose"] = "Goose",
	["StonehornRam"] = "Ram",
	["RooftopPigeon"] = "Pigeon",
	["AlleyRat"] = "Rat",
	["MaskedRaccoon"] = "Raccoon",
	["RustwingHawk"] = "Hawk",
	["NeonRazorMantis"] = "Mantis",
	["SkylineGargoyle"] = "Gargoyle",
	["SkydropFinch"] = "Finch",
	["CottoncloudLamb"] = "Lamb",
	["NimbusGriffin"] = "Griffin",
	["SkycoilSerpent"] = "Serpent",
	["IcewingBat"] = "Ice Bat",
	["LightningKirin"] = "Kirin",
	["BlizzardWyvern"] = "Wyvern",
	["TempestSovereign"] = "Tempest",
	["MoonjackHare"] = "Moon Hare",
	["SilverdustMoth"] = "Moth",
	["MoonscarScorpion"] = "Scorpion",
	["NightsilverFenrir"] = "Fenrir",
	["CrescentChimera"] = "Chimera",
	["EclipseWarden"] = "Warden",
	["CoalSalamander"] = "Salamander",
	["FurnaceBasilisk"] = "Basilisk",
	["GoldmaneLion"] = "Lion",
	["PhoenixImperator"] = "Phoenix",
	["StarlightJelly"] = "Star Jelly",
	["NebulaOctopus"] = "Octopus",
	["QuasarChimera"] = "Quasar",
	["SupernovaDragon"] = "Nova Dragon",
	["CelestialLeviathan"] = "Leviathan",
	["GalacticArchitect"] = "Architect",
	["InvertedColossus"] = "Colossus",
	["FractureCrownDragon"] = "Void Dragon",
	["ParadoxMonarch"] = "Monarch",
	["PixelbiteFox"] = "Pixel Fox",
	["MissingMaterialGolem"] = "Glitch Golem",
	["LagspikeWasp"] = "Lag Wasp",
	["BluescreenLeviathan"] = "Bluescreen",
	["RenderfaultHydra"] = "Glitch Hydra",
	["TheException"] = "Exception",
	["BloodhornMinotaur"] = "Minotaur",
	["AshfangCerberus"] = "Cerberus",
	["ManticoreOfThorns"] = "Manticore",
	["CinderReaper"] = "Reaper",
	["GoldenNineTailedFox"] = "Gold Fox",
	["AureateLeviathan"] = "Gold Whale",
	["AureliaSkyPhoenix"] = "Gold Phoenix",
	["GoldenSkyGuardian"] = "Sky Guardian",
	["CelestialStagOfManyEyes"] = "Eye Stag",
	["EmberclawGuardian"] = "Emberclaw",
	["GoldenScorpionGuardian"] = "Gold Scorpion",
	["EmbermawLanternfish"] = "Lanternfish",
	["AmberEyedScorpionGuardian"] = "Amber Eye",
	["MoltenStoneGuardian"] = "Molten Golem",
	["AmberwingSprite"] = "Amber Sprite",
	["GoldenGlider"] = "Gold Glider",
	["GoldenMammothGuardian"] = "Gold Mammoth",
	["InfernoLeviathan"] = "Inferno",
	["VineheartSloth"] = "Vine Sloth",
	["EmeraldEyedEarthwarden"] = "Earthwarden",
	["GaiasNightwing"] = "Leafwing",
	["VerdantWorldwarden"] = "Worldwarden",
	["AzureSkywarden"] = "Skywarden",
	["RegalStarfeather"] = "Starfeather",
	["StarlightGryphon"] = "Star Gryphon",
	["ThunderRooster"] = "Rooster",
	["GrumpyRainFrog"] = "Rain Frog",
	["SpaceWaterBear"] = "Water Bear",
	["SunburntLobster"] = "Lobster",
	["KillerClownfish"] = "Clownfish",
	["BloodhourWidow"] = "Widow",
	["GoldenHamster"] = "Hamster",
	["MagmaPangolin"] = "Pangolin",
	["UnbotheredCapybara"] = "Capybara",
	["MoonjumpCow"] = "Moon Cow",
	["TheVisitor"] = "Visitor",
	["GoldDripEagle"] = "Gold Eagle",
	["IslandTurtle"] = "Turtle",
	["RedEyedMoth"] = "Mothman",
	["ImmortalSnail"] = "Immortal Snail",
	["DiscoHog"] = "Disco Hog",
	["GymGorilla"] = "Gym Gorilla",
	["EndlessJaws"] = "Endless Jaws",
	["AuroraYeti"] = "Aurora Yeti",
	["Longneck"] = "Longneck",
	["ScarfPenguin"] = "Scarf Penguin",
	["GlacierBear"] = "Glacier Bear",
	["FrostNarwhal"] = "Frost Narwhal",
	["FrostPegasus"] = "Frost Pegasus",
	["YetiKing"] = "Yeti King",
	["JingleDeer"] = "Jingle Deer",
	["CrystalDragon"] = "Medallion"
}
	GameData.Config.RarityIncome = {
	["Common"] = 1,
	["Uncommon"] = 2.5,
	["Rare"] = 6,
	["Epic"] = 15,
	["Legendary"] = 40,
	["Mythic"] = 100,
	["Cosmic"] = 300,
	["Secret"] = 2500,
	["Eternal"] = 12000,
	["Divine"] = 60000
}
	GameData.Config.X2_GAINS = {
	["Seraph Bar"] = 3000000000,
	["Neon Glitch Bar"] = 6000000000,
	["Ion Bar"] = 12000000000,
	["Arcforge Bar"] = 42000000000,
	["Thornwrath Bar"] = 150000000000,
	["Oni Bar"] = 410000000000,
	["Reaver Bar"] = 1100000000000,
	["Xenoshell Bar"] = 3100000000000,
	["Chroma Bar"] = 6200000000000,
	["Singularity Bar"] = 12500000000000,
	["Sovereign Bar"] = 52000000000000,
	["Dragonfire Bar"] = 130000000000000,
	["Chaosbringer Bar"] = 660000000000000,
	["Prism Bar"] = 1.2e16,
	["Aurora Bar"] = 2.4e17,
	["Opal Bar"] = 1.2e19,
	["Dawnbreaker Bar"] = 5.7e20
}
	GameData.Config.FLAT_GAINS = {
	["Ion Bar"] = 14000000000,
	["Arcforge Bar"] = 50000000000,
	["Thornwrath Bar"] = 200000000000,
	["Oni Bar"] = 700000000000,
	["Reaver Bar"] = 2400000000000,
	["Xenoshell Bar"] = 8000000000000,
	["Chroma Bar"] = 24000000000000,
	["Singularity Bar"] = 70000000000000,
	["Sovereign Bar"] = 240000000000000,
	["Dragonfire Bar"] = 500000000000000,
	["Chaosbringer Bar"] = 1000000000000000
}
	GameData.Config.BenchRobux = {
	[2] = {
		["productId"] = 3730733498,
		["price"] = 5
	},
	[3] = {
		["productId"] = 3730731777,
		["price"] = 9
	},
	[4] = {
		["productId"] = 3730731790,
		["price"] = 15
	},
	[5] = {
		["productId"] = 3730731805,
		["price"] = 19
	},
	[6] = {
		["productId"] = 3730731819,
		["price"] = 29
	},
	[7] = {
		["productId"] = 3730733489,
		["price"] = 59
	},
	[8] = {
		["productId"] = 3730733511,
		["price"] = 79
	},
	[9] = {
		["productId"] = 3730733523,
		["price"] = 99
	},
	[10] = {
		["productId"] = 3730733531,
		["price"] = 149
	},
	[11] = {
		["productId"] = 3730733550,
		["price"] = 249
	},
	[12] = {
		["productId"] = 3730733567,
		["price"] = 399
	},
	[13] = {
		["productId"] = 3734300518,
		["price"] = 449
	},
	[14] = {
		["productId"] = 3734300572,
		["price"] = 499
	},
	[15] = {
		["productId"] = 3734300588,
		["price"] = 549
	},
	[16] = {
		["productId"] = 3734300609,
		["price"] = 599
	},
	[17] = {
		["productId"] = 3734300629,
		["price"] = 649
	},
	[18] = {
		["productId"] = 3734300646,
		["price"] = 699
	},
	[19] = {
		["productId"] = 3734300662,
		["price"] = 749
	},
	[20] = {
		["productId"] = 3734300714,
		["price"] = 799
	},
	[21] = {
		["productId"] = 3734300908,
		["price"] = 849
	},
	[22] = {
		["productId"] = 3734300755,
		["price"] = 899
	},
	[23] = {
		["productId"] = 3734300769,
		["price"] = 949
	},
	[24] = {
		["productId"] = 3734300787,
		["price"] = 999
	},
	[25] = {
		["productId"] = 3734300804,
		["price"] = 1099
	},
	[30] = {
		["productId"] = 3737416431,
		["price"] = 39
	},
	[31] = {
		["productId"] = 3737416455,
		["price"] = 49
	},
	[32] = {
		["productId"] = 3737416459,
		["price"] = 69
	},
	[33] = {
		["productId"] = 3737416465,
		["price"] = 89
	},
	[34] = {
		["productId"] = 3737416468,
		["price"] = 119
	},
	[35] = {
		["productId"] = 3737416472,
		["price"] = 199
	},
	[36] = {
		["productId"] = 3737416476,
		["price"] = 299
	}
}
	GameData.Config.Blizzard = {
	["ON"] = true,
	["STUDIO"] = false,
	["START"] = 1796563800,
	["DAYS"] = 25.4375,
	["CHANCE"] = 0.1,
	["MULT"] = 2,
	["FROST"] = "rbxassetid://79106737637093",
	["ICON"] = "rbxassetid://117861641983967",
	["COLOR"] = Color3.fromRGB(150, 225, 255)
}
	GameData.Config.PACK_LEVEL_CAP = {
	[3730607809] = 10,
	[3730607812] = 30,
	[3730607815] = 100,
	[3730607823] = 200,
	[3737303784] = 250,
	[3730607826] = 400,
	[3730607830] = 800
}
	GameData.Config.ARENA_BAR_KEYS = {
	[19] = { 49, 55 },
	[20] = { 56, 61 },
	[21] = { 62, 67 }
}
	GameData.Config.ARENA16_PETS = {
	{ "ImmortalSnail", "Mythic" },
	{ "DiscoHog", "Cosmic" },
	{ "GymGorilla", "Cosmic" },
	{ "EndlessJaws", "Secret" },
	{ "AuroraYeti", "Eternal" },
	{ "Longneck", "Divine" }
}
	GameData.Config.ARENA17_PETS = {
	{ "AnvilCrab", "Mythic" },
	{ "MoltenDucky", "Cosmic" },
	{ "Bellowfish", "Cosmic" },
	{ "KettleGolem", "Secret" },
	{ "ChainWyrm", "Eternal" },
	{ "TitanSmith", "Divine" }
}
	GameData.Config.ARENA18_PETS = {
	{ "EarthGolem", "Mythic" },
	{ "MarsGolem", "Cosmic" },
	{ "NeptuneGolem", "Cosmic" },
	{ "SaturnGolem", "Secret" },
	{ "JupiterGolem", "Eternal" },
	{ "SunGolem", "Divine" }
}
	GameData.Config.ARENA19_PETS = {
	{ "CogBeetle", "Mythic" },
	{ "SpringHare", "Cosmic" },
	{ "PendulumOwl", "Cosmic" },
	{ "OrreryTurtle", "Secret" },
	{ "ChimeSerpent", "Eternal" },
	{ "ChronosDrake", "Divine" }
}
	GameData.Config.ARENA20_PETS = {
	{ "GlowcapFrog", "Mythic" },
	{ "PetalwingFox", "Cosmic" },
	{ "LotusAxolotl", "Cosmic" },
	{ "Bloomphant", "Secret" },
	{ "SunpetalLion", "Eternal" },
	{ "StarPeacock", "Divine" }
}
	GameData.Config.ARENA21_PETS = {
	{ "Mirrordillo", "Mythic" },
	{ "ShardCat", "Cosmic" },
	{ "Prismeleon", "Cosmic" },
	{ "GlassSwan", "Secret" },
	{ "MirrorSphinx", "Eternal" },
	{ "PrismUnicorn", "Divine" }
}
	GameData.Config.PACE_H = { 38000, 44000, 24000 }
	GameData.Config.PACE_LOW = {
	16000,
	13000,
	15500,
	18500,
	22000,
	26000,
	30000,
	34000,
	37000
}
	GameData.Config.OLD_TALL = {
	99,
	200,
	225,
	250,
	262,
	274,
	286
}
	GameData.Config.GROW_WEIGHT = {
	["BIG"] = 1.25,
	["HUGE"] = 1.5,
	["COLOSSAL"] = 2,
	["TITANIC"] = 2.5,
	["BEHEMOTH"] = 3
}
	GameData.Config.RARE_PAY = {
	["from"] = 100,
	["k"] = 0.125
}
	GameData.Config.PetSpan = {
	["SIZE_SOFT"] = 110,
	["SIZE_MAX"] = 160,
	["FLOOR"] = { 56, 110, 70 },
	["TALL"] = { 120, 190, 90 }
}
	GameData.Config.PetBody = {
	["BlizzardWyvern"] = 1.8,
	["NimbusGriffin"] = 1.6,
	["SkycoilSerpent"] = 1.4,
	["LightningKirin"] = 1.3,
	["MagmaHydra"] = 1.4,
	["FurnaceBasilisk"] = 1.5,
	["QuasarChimera"] = 1.25,
	["AshfangCerberus"] = 1.25,
	["BloodhornMinotaur"] = 1.25,
	["YetiKing"] = 1.6
}
	GameData.Config.RealSize = {
	["SkydropFinch"] = 4.3,
	["HayfieldChick"] = 4.3,
	["AlleyRat"] = 4.8,
	["RooftopPigeon"] = 5,
	["IcewingBat"] = 5,
	["CloverBunny"] = 5.6,
	["OrchardGoose"] = 6.6,
	["MaskedRaccoon"] = 7,
	["MudsnoutPiglet"] = 7.2,
	["BrambleFox"] = 7.4,
	["CottoncloudLamb"] = 7.8,
	["AuroraLynx"] = 8.3,
	["StonehornRam"] = 9.4,
	["GoldmaneLion"] = 10.8
}
	GameData.Config.STRENGTH_TIER_SHARE = {
	2,
	2,
	2,
	3,
	3,
	4,
	4,
	4
}
	GameData.Config.LUCK_FIRST = { 6, 9 }
	GameData.Config.LikeGoal = {
	["goal"] = 20000,
	["likes"] = 9777
}
	GameData.Config.Constants = {
		["EGG_SLOTS"] = 12,
		["ReviveProductId"] = 0,
		["TUTORIAL"] = true,
		["SMOOTH"] = false,
		["SEVEN_BARS"] = true,
		["LINEAR"] = 1500,
		["SQUEEZE"] = 0.25,
		["PACE_LIVE"] = true,
		["PACE_FROM"] = 16,
		["PACE_BEND"] = 0.5,
		["PACE_KICK"] = 0.45,
		["GRAVITY"] = 0.3,
		["FIRST_SPEED"] = 0.3,
		["Y_MIN"] = -3.37,
		["Y_MAX"] = 5.27,
		["WARP_POWER"] = 0.35,
		["WARP_HIGH_FROM"] = 10000,
		["SKY_LIMIT"] = 1e300,
		["WARP_TOP_FROM"] = 1e63,
		["WARP_HIGH_POWER"] = 0.488,
		["HOLD_M"] = 2.18,
		["LINE_M"] = 5.34,
		["APPROACH_RATE"] = 1000000000,
		["APPROACH_SPEED"] = 1000000000,
		["FALL_RATE"] = 1.2,
		["FALL_EASE"] = 1,
		["HEAVY_FROM"] = 0.5,
		["ARENAS_17_18_LIVE"] = true,
		["ARENAS_19_22_LIVE"] = true,
		["HEIGHT_V"] = 2,
		["REBIRTHS"] = false,
		["MUT_GOLDEN"] = 5,
		["TRIPLE_EXTRA"] = 2,
		["LUCK_SKEW"] = 1.6,
		["LUCK_ICON"] = "rbxassetid://98374835187908",
		["LUCKY_FLOOR"] = 1000,
		["LUCKY_FLOOR_TRIES"] = 200,
		["SHORT_FROM"] = 7,
		["SHORT_TO"] = 15,
		["SHORT_MIN"] = 0.4,
		["SHORT_FALL_MIN"] = 0.8,
		["LAST_PET_EGG"] = 1,
		["JACKPOT_CHANCE"] = 0.05,
		["LUCK_CURVE"] = 0.5,
		["LUCK_ROLL_POWER"] = 0.6,
		["LUCK_TOP_MAX"] = 0.3333333333333333,
		["LUCK_TOP_MAX_LUCKY"] = 0.6666666666666666,
		["GROW_STEP"] = 0.5,
		["GROW_MAX"] = 43200,
		["AutoGiantMult"] = 1,
		["SIZE_CASH"] = 1.8,
		["PET_LOOK"] = 1.1,
		["ZONE_LOOK"] = 0.02,
		["HAND_MAX"] = 18,
		["LIFT_HANDS"] = 1.5,
		["LIFT_TUCK"] = 0.12,
		["LIFT_LOW"] = -0.4,
		["START_STRENGTH"] = 2,
		["ARENA_CAP"] = true,
		["THROW_SPARE"] = 0.25,
		["JUMP_REACH"] = 9,
		["FLAT_MIDDLE"] = true,
		["STRENGTH_TIER_CAP"] = 3,
		["STRENGTH_UNIT"] = 500,
		["STRENGTH_START_SHOWN"] = 10,
		["BAR_LEAD"] = 1,
		["BAR_LEVEL_LOCK"] = true,
		["SUB_MARGIN"] = 0.01,
		["FROZEN"] = 100,
		["MUT_SET"] = 6,
		["MUT_LUCK_POWER"] = 0.5,
		["LUCKY_MIN"] = 20,
	}
	GameData.Eggs.List = {
		[1] = { id = "plain", name = "Plain Egg", model = "EggPlain", color = Color3.fromRGB(250, 244, 230), height = 0, pets = { { Name = "HayfieldChick", Rarity = "Common" }, { Name = "CloverBunny", Rarity = "Common" }, { Name = "MudsnoutPiglet", Rarity = "Common" }, { Name = "BrambleFox", Rarity = "Uncommon" }, { Name = "OrchardGoose", Rarity = "Uncommon" }, { Name = "StonehornRam", Rarity = "Uncommon" } } },
		[2] = { id = "robin", name = "Robin Egg", model = "EggRobin", color = Color3.fromRGB(120, 205, 225), height = 100, pets = { { Name = "RooftopPigeon", Rarity = "Common" }, { Name = "AlleyRat", Rarity = "Common" }, { Name = "MaskedRaccoon", Rarity = "Uncommon" }, { Name = "RustwingHawk", Rarity = "Rare" }, { Name = "NeonRazorMantis", Rarity = "Epic" }, { Name = "SkylineGargoyle", Rarity = "Legendary" } } },
		[3] = { id = "sapphire", name = "Sapphire Egg", model = "EggSapphire", color = Color3.fromRGB(56, 118, 255), height = 1000, pets = { { Name = "SkydropFinch", Rarity = "Common" }, { Name = "CottoncloudLamb", Rarity = "Uncommon" }, { Name = "NimbusOwl", Rarity = "Rare" }, { Name = "NimbusGriffin", Rarity = "Epic" }, { Name = "SkycoilSerpent", Rarity = "Epic" }, { Name = "GrumpyRainFrog", Rarity = "Legendary" } } },
		[4] = { id = "thunder", name = "Thunder Egg", model = "EggThunder", color = Color3.fromRGB(255, 236, 84), height = 20000, pets = { { Name = "IcewingBat", Rarity = "Uncommon" }, { Name = "AuroraLynx", Rarity = "Rare" }, { Name = "LightningKirin", Rarity = "Epic" }, { Name = "BlizzardWyvern", Rarity = "Epic" }, { Name = "TempestSovereign", Rarity = "Mythic" }, { Name = "SpaceWaterBear", Rarity = "Mythic" } } },
		[5] = { id = "lunar", name = "Lunar Egg", model = "EggLunar", color = Color3.fromRGB(214, 216, 228), height = 1000000, pets = { { Name = "MoonjackHare", Rarity = "Rare" }, { Name = "SilverdustMoth", Rarity = "Epic" }, { Name = "MoonscarScorpion", Rarity = "Epic" }, { Name = "NightsilverFenrir", Rarity = "Legendary" }, { Name = "CrescentChimera", Rarity = "Legendary" }, { Name = "EclipseWarden", Rarity = "Mythic" }, { Name = "BloodhourWidow", Rarity = "Mythic" } } },
		[6] = { id = "golden", name = "Solar Egg", model = "EggSolar", color = Color3.fromRGB(255, 200, 40), height = 1000000000, pets = { { Name = "CoalSalamander", Rarity = "Rare" }, { Name = "FurnaceBasilisk", Rarity = "Epic" }, { Name = "GoldmaneLion", Rarity = "Epic" }, { Name = "MagmaHydra", Rarity = "Legendary" }, { Name = "PhoenixImperator", Rarity = "Mythic" }, { Name = "SunburntLobster", Rarity = "Mythic" } } },
		[7] = { id = "galaxy", name = "Galaxy Egg", model = "EggGalaxy", color = Color3.fromRGB(120, 80, 220), height = 10000000000000, pets = { { Name = "StarlightJelly", Rarity = "Rare" }, { Name = "NebulaOctopus", Rarity = "Epic" }, { Name = "SaturnStag", Rarity = "Legendary" }, { Name = "QuasarChimera", Rarity = "Legendary" }, { Name = "SupernovaDragon", Rarity = "Mythic" }, { Name = "CelestialLeviathan", Rarity = "Mythic" }, { Name = "GalacticArchitect", Rarity = "Cosmic" }, { Name = "MoonjumpCow", Rarity = "Cosmic" }, { Name = "TheVisitor", Rarity = "Cosmic" } } },
		[8] = { id = "void", name = "Void Egg", model = "EggVoid", color = Color3.fromRGB(200, 70, 255), height = 1e27, pets = { { Name = "MirrorWolf", Rarity = "Epic" }, { Name = "ParadoxOwl", Rarity = "Legendary" }, { Name = "InvertedColossus", Rarity = "Mythic" }, { Name = "FractureCrownDragon", Rarity = "Mythic" }, { Name = "ParadoxMonarch", Rarity = "Cosmic" }, { Name = "MaybeCat", Rarity = "Cosmic" } } },
		[9] = { id = "glitch", name = "Glitch Egg", model = "EggGlitch", color = Color3.fromRGB(20, 255, 130), height = 1e36, pets = { { Name = "PixelbiteFox", Rarity = "Epic" }, { Name = "MissingMaterialGolem", Rarity = "Legendary" }, { Name = "LagspikeWasp", Rarity = "Legendary" }, { Name = "BluescreenLeviathan", Rarity = "Mythic" }, { Name = "RenderfaultHydra", Rarity = "Mythic" }, { Name = "TheException", Rarity = "Cosmic" } } },
		[10] = { id = "crimson", name = "Crimson Egg", model = "EggCrimson", color = Color3.fromRGB(255, 40, 60), height = 1e45, pets = { { Name = "BloodhornMinotaur", Rarity = "Legendary" }, { Name = "AshfangCerberus", Rarity = "Legendary" }, { Name = "ManticoreOfThorns", Rarity = "Mythic" }, { Name = "CinderReaper", Rarity = "Mythic" }, { Name = "KillerClownfish", Rarity = "Mythic" }, { Name = "RedEyedMoth", Rarity = "Cosmic" } } },
		[11] = { id = "first", name = "The First Egg", model = "EggFirst", color = Color3.fromRGB(255, 236, 170), height = 1e54, pets = { { Name = "GoldenNineTailedFox", Rarity = "Mythic" }, { Name = "AureateLeviathan", Rarity = "Cosmic" }, { Name = "AureliaSkyPhoenix", Rarity = "Secret" }, { Name = "GoldenSkyGuardian", Rarity = "Eternal" }, { Name = "CelestialStagOfManyEyes", Rarity = "Divine" }, { Name = "GoldenHamster", Rarity = "Cosmic" } } },
		[12] = { id = "shell", name = "Cracked Shell Egg", model = "EggCrackedShell", color = Color3.fromRGB(245, 232, 205), height = 1e63, pets = { { Name = "EmberclawGuardian", Rarity = "Mythic" }, { Name = "GoldenScorpionGuardian", Rarity = "Cosmic" }, { Name = "EmbermawLanternfish", Rarity = "Secret" }, { Name = "AmberEyedScorpionGuardian", Rarity = "Eternal" }, { Name = "MoltenStoneGuardian", Rarity = "Divine" }, { Name = "MagmaPangolin", Rarity = "Cosmic" } } },
		[13] = { id = "yolk", name = "Golden Yolk Egg", model = "EggGoldenYolk", color = Color3.fromRGB(255, 186, 40), height = 1e72, pets = { { Name = "AmberwingSprite", Rarity = "Mythic" }, { Name = "GoldenGlider", Rarity = "Cosmic" }, { Name = "GoldenMammothGuardian", Rarity = "Secret" }, { Name = "InfernoLeviathan", Rarity = "Divine" }, { Name = "UnbotheredCapybara", Rarity = "Cosmic" }, { Name = "AmberRex", Rarity = "Eternal" } } },
		[14] = { id = "nest", name = "World Nest Egg", model = "EggWorldNest", color = Color3.fromRGB(60, 44, 130), height = 1e81, pets = { { Name = "VineheartSloth", Rarity = "Mythic" }, { Name = "EmeraldEyedEarthwarden", Rarity = "Cosmic" }, { Name = "GaiasNightwing", Rarity = "Secret" }, { Name = "VerdantWorldwarden", Rarity = "Divine" }, { Name = "Leshy", Rarity = "Eternal" }, { Name = "IslandTurtle", Rarity = "Cosmic" } } },
		[15] = { id = "hen", name = "Great Hen Egg", model = "EggGreatHen", color = Color3.fromRGB(255, 226, 170), height = 1e90, pets = { { Name = "AzureSkywarden", Rarity = "Mythic" }, { Name = "RegalStarfeather", Rarity = "Cosmic" }, { Name = "StarlightGryphon", Rarity = "Secret" }, { Name = "ThunderRooster", Rarity = "Divine" }, { Name = "GoldDripEagle", Rarity = "Cosmic" } } },
	}
	GameData.Weekly.STEPS = {
		{
			["t"] = 0,
			["Luck"] = 2,
			["Triple"] = 2,
			["Presents"] = 2
		},
		{
			["t"] = 120,
			["Cash"] = 2
		},
		{
			["t"] = 240,
			["Lift"] = 2
		},
		{
			["t"] = 360,
			["Luck"] = 3
		},
		{
			["t"] = 540,
			["Cash"] = 4
		},
		{
			["t"] = 600,
			["Triple"] = 1
		},
		{
			["t"] = 720,
			["Luck"] = 5
		},
		{
			["t"] = 840,
			["Lift"] = 4
		},
		{
			["t"] = 1080,
			["Cash"] = 8
		},
		{
			["t"] = 1200,
			["Luck"] = 8
		},
		{
			["t"] = 1260,
			["Lift"] = 8
		},
		{
			["t"] = 1500,
			["Luck"] = 10,
			["Cash"] = 10,
			["Lift"] = 10
		},
		{
			["t"] = 1620,
			["Cash"] = 16
		}
	}
	GameData.Weekly.WEEK = {
		["id"] = "2026-12-06",
		["countAt"] = 1796558400,
		["at"] = 1796562000,
		["ends"] = 1796563800
	}
	GameData.Weekly.GIFTS = { 480, 960, 1440 }
	GameData.Weekly.GRACE = 120
	GameData.Weekly.FINAL = 1790
	GameData.Weekly.HUSH = 1770
	GameData.Weekly.LINE_SECONDS = 5
	GameData.Weekly.ON = true
	GameData.Weekly.LEN = 1800
	GameData.Weekly.LEAD = 3600
	GameData.Weekly.AUTO_LAUNCH = 1796563800
	GameData.Weekly.AUTO_NEW_FOR = 604800
	GameData.Weekly.VOTE = {
	["on"] = false,
	["open"] = 1320,
	["close"] = 1440,
	["result"] = 8,
	["lead"] = 10,
	["title"] = "VOTE FOR ARENA 23",
	["choices"] = {
		{
			["name"] = "The Crystal Caverns",
			["short"] = "CRYSTAL",
			["color"] = "FF6FD8"
		},
		{
			["name"] = "The Dream Nebula",
			["short"] = "NEBULA",
			["color"] = "8A5CFF"
		},
		{
			["name"] = "The Molten Core",
			["short"] = "MOLTEN",
			["color"] = "FF5A1F"
		},
		{
			["name"] = "The Frozen Throne",
			["short"] = "FROZEN",
			["color"] = "1FA8FF"
		}
	}
}
	GameData.Weekly.MUSIC = {
	["id"] = 140349625136896,
	["name"] = "Coffee Shop Jazz Hour",
	["loud"] = 120
}
	GameData.Weekly.SOON = {
	["before"] = "AT THE EVENT: YOU PICK ARENA 23",
	["after"] = "ARENA 23: YOUR PICK IS COMING"
}
	GameData.Weekly.LINES = {
	{
		["t"] = -3600,
		["text"] = "admin abuse in 1 hour, get ready",
		["step"] = true
	},
	{
		["t"] = -2700,
		["text"] = "yo its the yeti king, boosts coming soon"
	},
	{
		["t"] = -2400,
		["text"] = "free gifts in the show, be here for them",
		["step"] = true
	},
	{
		["t"] = -1800,
		["text"] = "30 mins till admin abuse, tell ur friends",
		["step"] = true
	},
	{
		["t"] = -1200,
		["text"] = "theres 2 code drops in the show too",
		["step"] = true
	},
	{
		["t"] = -900,
		["text"] = "15 mins till admin abuse",
		["step"] = true
	},
	{
		["t"] = -600,
		["text"] = "10 mins, the blizzard comes after",
		["step"] = true
	},
	{
		["t"] = -300,
		["text"] = "5 mins, go warm up ur arm lol",
		["step"] = true
	},
	{
		["t"] = -60,
		["text"] = "1 min left, everyone ready??",
		["step"] = true
	},
	{
		["t"] = -30,
		["text"] = "boosts, free gifts, then the blizzard",
		["step"] = true
	},
	{
		["t"] = -10,
		["text"] = "10 sec... here we go",
		["step"] = true
	},
	{
		["t"] = 0,
		["text"] = "ADMIN ABUSE IS ON. x2 LUCK for everyone",
		["step"] = true
	},
	{
		["t"] = 13,
		["text"] = "and TRIPLE TOSS for the next 10 mins",
		["step"] = true
	},
	{
		["t"] = 27,
		["text"] = "plus 2X PRESENTS the whole show",
		["step"] = true
	},
	{
		["t"] = 41,
		["text"] = "hii everyone, ur boosts show up top"
	},
	{
		["t"] = 55,
		["text"] = "the blizzard is coming btw, stay tuned"
	},
	{
		["t"] = 69,
		["text"] = "tap presents in the sky, each doubles your luck",
		["step"] = true
	},
	{
		["t"] = 83,
		["text"] = "presents count double at my booth rn",
		["step"] = true
	},
	{
		["t"] = 98,
		["text"] = "who wants cash?? type me",
		["step"] = true
	},
	{
		["t"] = 110,
		["text"] = "x2 CASH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 120,
		["text"] = "x2 CASH on, ur pets earn double now",
		["step"] = true
	},
	{
		["t"] = 134,
		["text"] = "omg so many of u here"
	},
	{
		["t"] = 148,
		["text"] = "throw by hand, auto toss doesnt get the luck"
	},
	{
		["t"] = 162,
		["text"] = "what pet are u hunting? tell chat"
	},
	{
		["t"] = 176,
		["text"] = "this is in every server at once btw"
	},
	{
		["t"] = 190,
		["text"] = "is it cold in here or is it just me"
	},
	{
		["t"] = 204,
		["text"] = "who wants to throw higher",
		["step"] = true
	},
	{
		["t"] = 218,
		["text"] = "hmm... should i"
	},
	{
		["t"] = 230,
		["text"] = "x2 STRENGTH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 240,
		["text"] = "x2 STRENGTH on, every lift counts double",
		["step"] = true
	},
	{
		["t"] = 254,
		["text"] = "more strength = higher tosses"
	},
	{
		["t"] = 268,
		["text"] = "whos the strongest in this server? lol"
	},
	{
		["t"] = 282,
		["text"] = "triple toss still on, keep throwing",
		["step"] = true
	},
	{
		["t"] = 290,
		["text"] = "code drop in 10 sec, first 1000 get it",
		["step"] = true
	},
	{
		["t"] = 300,
		["text"] = "code is up! check the top, type it in settings",
		["step"] = true
	},
	{
		["t"] = 310,
		["text"] = "first 1000 players get a super lucky toss",
		["step"] = true
	},
	{
		["t"] = 324,
		["text"] = "more luck? yeah?",
		["step"] = true
	},
	{
		["t"] = 338,
		["text"] = "should i make it x3? say yes in chat",
		["step"] = true
	},
	{
		["t"] = 350,
		["text"] = "x3 LUCK in 10 sec",
		["step"] = true
	},
	{
		["t"] = 360,
		["text"] = "x3 LUCK for everyone",
		["step"] = true
	},
	{
		["t"] = 374,
		["text"] = "x3 luck, x2 cash, x2 strength. go go go",
		["step"] = true
	},
	{
		["t"] = 388,
		["text"] = "anyone get a gold pet? tell chat"
	},
	{
		["t"] = 402,
		["text"] = "free gift when the blizzard clock hits 22:00",
		["step"] = true
	},
	{
		["t"] = 420,
		["text"] = "gift drops in 1 min, stay active",
		["step"] = true
	},
	{
		["t"] = 434,
		["text"] = "toss or lift so u dont miss it",
		["step"] = true
	},
	{
		["t"] = 448,
		["text"] = "on auto? move around so u get the gift",
		["step"] = true
	},
	{
		["t"] = 462,
		["text"] = "who wants a free super lucky toss",
		["step"] = true
	},
	{
		["t"] = 470,
		["text"] = "gift in 10 sec, keep playing",
		["step"] = true
	},
	{
		["t"] = 480,
		["text"] = "+1 super lucky toss for everyone active",
		["step"] = true
	},
	{
		["t"] = 494,
		["text"] = "its urs to keep, use it whenever",
		["step"] = true
	},
	{
		["t"] = 508,
		["text"] = "who wants even more cash",
		["step"] = true
	},
	{
		["t"] = 520,
		["text"] = "hmm x4? ok ok fine",
		["step"] = true
	},
	{
		["t"] = 530,
		["text"] = "x4 CASH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 540,
		["text"] = "x4 CASH, ur pets earn 4x now",
		["step"] = true
	},
	{
		["t"] = 555,
		["text"] = "triple toss ends in 45 sec",
		["step"] = true
	},
	{
		["t"] = 570,
		["text"] = "last chance for triple toss!!",
		["step"] = true
	},
	{
		["t"] = 585,
		["text"] = "anyone get 3 good pets in one toss?",
		["step"] = true
	},
	{
		["t"] = 600,
		["text"] = "triple toss is over, x5 luck is next",
		["step"] = true
	},
	{
		["t"] = 614,
		["text"] = "dw the luck keeps going up",
		["step"] = true
	},
	{
		["t"] = 628,
		["text"] = "whats ur best pet? tell chat"
	},
	{
		["t"] = 642,
		["text"] = "i like snow, presents and luck. mostly luck"
	},
	{
		["t"] = 656,
		["text"] = "2x presents = more presents in the sky",
		["step"] = true
	},
	{
		["t"] = 670,
		["text"] = "who wants a luck upgrade",
		["step"] = true
	},
	{
		["t"] = 684,
		["text"] = "type luck in chat if u want it",
		["step"] = true
	},
	{
		["t"] = 698,
		["text"] = "im thinking... x5?",
		["step"] = true
	},
	{
		["t"] = 710,
		["text"] = "x5 LUCK in 10 sec",
		["step"] = true
	},
	{
		["t"] = 720,
		["text"] = "x5 LUCK on, go find some rares",
		["step"] = true
	},
	{
		["t"] = 734,
		["text"] = "rainbow pets where u hiding"
	},
	{
		["t"] = 748,
		["text"] = "auto toss misses the boost luck, throw by hand"
	},
	{
		["t"] = 762,
		["text"] = "who made it to the aurora? i love it there"
	},
	{
		["t"] = 776,
		["text"] = "x5 luck, x4 cash, x2 strength rn",
		["step"] = true
	},
	{
		["t"] = 790,
		["text"] = "stay with me it only gets bigger",
		["step"] = true
	},
	{
		["t"] = 804,
		["text"] = "who wants to throw even higher",
		["step"] = true
	},
	{
		["t"] = 818,
		["text"] = "get ready to lift...",
		["step"] = true
	},
	{
		["t"] = 830,
		["text"] = "x4 STRENGTH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 840,
		["text"] = "x4 STRENGTH, lift lift lift",
		["step"] = true
	},
	{
		["t"] = 854,
		["text"] = "who can hit a perfect toss right now"
	},
	{
		["t"] = 868,
		["text"] = "u guys having fun? type yeah"
	},
	{
		["t"] = 882,
		["text"] = "next gift when the blizzard clock hits 14:00",
		["step"] = true
	},
	{
		["t"] = 900,
		["text"] = "gift 2 drops in 1 min, stay active",
		["step"] = true
	},
	{
		["t"] = 914,
		["text"] = "keep tossing or lifting to get it",
		["step"] = true
	},
	{
		["t"] = 928,
		["text"] = "i can hear the blizzard coming..."
	},
	{
		["t"] = 942,
		["text"] = "who wants another super lucky toss",
		["step"] = true
	},
	{
		["t"] = 950,
		["text"] = "10 sec, dont go anywhere",
		["step"] = true
	},
	{
		["t"] = 960,
		["text"] = "gift 2! +1 super lucky toss for u",
		["step"] = true
	},
	{
		["t"] = 974,
		["text"] = "tap 100x LUCK top right to use it",
		["step"] = true
	},
	{
		["t"] = 988,
		["text"] = "anyone hatch something rare? tell chat"
	},
	{
		["t"] = 1002,
		["text"] = "the blizzard comes when the clock hits 0"
	},
	{
		["t"] = 1010,
		["text"] = "another code in 10 sec, be quick",
		["step"] = true
	},
	{
		["t"] = 1020,
		["text"] = "code is up! type it in settings, first 1000 only",
		["step"] = true
	},
	{
		["t"] = 1030,
		["text"] = "who wants way more cash",
		["step"] = true
	},
	{
		["t"] = 1044,
		["text"] = "should i double it? yeah i think so",
		["step"] = true
	},
	{
		["t"] = 1057,
		["text"] = "code = 15 mins of ur pet cash, go type it",
		["step"] = true
	},
	{
		["t"] = 1070,
		["text"] = "x8 CASH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 1080,
		["text"] = "x8 CASH, ur pens are going crazy",
		["step"] = true
	},
	{
		["t"] = 1094,
		["text"] = "each friend in ur server = +10% cash"
	},
	{
		["t"] = 1108,
		["text"] = "ice cold and rich lol"
	},
	{
		["t"] = 1122,
		["text"] = "x5 luck, x8 cash, x4 strength",
		["step"] = true
	},
	{
		["t"] = 1140,
		["text"] = "code ends in 1 min, settings, quick",
		["step"] = true
	},
	{
		["t"] = 1150,
		["text"] = "ready for a big luck jump?",
		["step"] = true
	},
	{
		["t"] = 1164,
		["text"] = "x6? x7? nah... bigger",
		["step"] = true
	},
	{
		["t"] = 1190,
		["text"] = "x8 LUCK in 10 sec",
		["step"] = true
	},
	{
		["t"] = 1200,
		["text"] = "x8 LUCK. now we\'re talking",
		["step"] = true
	},
	{
		["t"] = 1214,
		["text"] = "x8 luck, throw by hand to use it",
		["step"] = true
	},
	{
		["t"] = 1228,
		["text"] = "make a wish and throw it high"
	},
	{
		["t"] = 1238,
		["text"] = "who wants to throw way higher",
		["step"] = true
	},
	{
		["t"] = 1250,
		["text"] = "x8 STRENGTH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 1260,
		["text"] = "x8 STRENGTH, weights feel like nothing",
		["step"] = true
	},
	{
		["t"] = 1274,
		["text"] = "x8 luck, x8 cash, x8 strength. huge",
		["step"] = true
	},
	{
		["t"] = 1288,
		["text"] = "x8 luck still on, aim for a huge pet",
		["step"] = true
	},
	{
		["t"] = 1300,
		["text"] = "lift between tosses, x8 strength rn",
		["step"] = true
	},
	{
		["t"] = 1310,
		["text"] = "anyone reach the mirror realm yet?"
	},
	{
		["t"] = 1320,
		["text"] = "2 mins till the last gift, keep tossing",
		["step"] = true
	},
	{
		["t"] = 1334,
		["text"] = "having fun? hit the like button"
	},
	{
		["t"] = 1348,
		["text"] = "last gift when the blizzard clock hits 6:00",
		["step"] = true
	},
	{
		["t"] = 1362,
		["text"] = "whats ur highest throw? tell chat"
	},
	{
		["t"] = 1380,
		["text"] = "1 min till the last gift",
		["step"] = true
	},
	{
		["t"] = 1394,
		["text"] = "lifting counts too, not just tossing",
		["step"] = true
	},
	{
		["t"] = 1410,
		["text"] = "30 sec till the last gift",
		["step"] = true
	},
	{
		["t"] = 1425,
		["text"] = "15 sec, keep tossing for the last gift",
		["step"] = true
	},
	{
		["t"] = 1440,
		["text"] = "gift 3! +1 super lucky toss for u",
		["step"] = true
	},
	{
		["t"] = 1454,
		["text"] = "last gift done, under 6 mins till blizzard",
		["step"] = true
	},
	{
		["t"] = 1466,
		["text"] = "ok... time for something big",
		["step"] = true
	},
	{
		["t"] = 1478,
		["text"] = "everything at once. ready?",
		["step"] = true
	},
	{
		["t"] = 1490,
		["text"] = "EVERYTHING x10 in 10 sec",
		["step"] = true
	},
	{
		["t"] = 1500,
		["text"] = "EVERYTHING x10. luck, cash AND strength",
		["step"] = true
	},
	{
		["t"] = 1514,
		["text"] = "x10 luck, throw by hand rn",
		["step"] = true
	},
	{
		["t"] = 1528,
		["text"] = "x10 cash, ur pets are printing money",
		["step"] = true
	},
	{
		["t"] = 1542,
		["text"] = "x10 strength, lift between tosses",
		["step"] = true
	},
	{
		["t"] = 1560,
		["text"] = "4 mins till the blizzard",
		["step"] = true
	},
	{
		["t"] = 1574,
		["text"] = "who hatched their best pet ever? tell chat"
	},
	{
		["t"] = 1596,
		["text"] = "x10 cash? hmm i can do better",
		["step"] = true
	},
	{
		["t"] = 1610,
		["text"] = "x16 CASH in 10 sec",
		["step"] = true
	},
	{
		["t"] = 1620,
		["text"] = "x16 CASH, biggest cash boost all show",
		["step"] = true
	},
	{
		["t"] = 1634,
		["text"] = "all boosts end when the blizzard hits",
		["step"] = true
	},
	{
		["t"] = 1648,
		["text"] = "so use them now, throw throw throw",
		["step"] = true
	},
	{
		["t"] = 1662,
		["text"] = "x10 luck, x16 cash, x10 strength",
		["step"] = true
	},
	{
		["t"] = 1680,
		["text"] = "2 mins of boosts left, keep throwing",
		["step"] = true
	},
	{
		["t"] = 1694,
		["text"] = "staying for the blizzard? type yes"
	},
	{
		["t"] = 1708,
		["text"] = "blizzard is almost ready..."
	},
	{
		["t"] = 1722,
		["text"] = "who\'s ready for frozen eggs? type me"
	},
	{
		["t"] = 1740,
		["text"] = "1 min till the blizzard",
		["step"] = true
	},
	{
		["t"] = 1754,
		["text"] = "blizzard storms every 30 min, brrr",
		["step"] = true
	},
	{
		["t"] = 1770,
		["text"] = "30 sec till the blizzard, get ready",
		["step"] = true
	},
	{
		["t"] = 1778,
		["text"] = "here it comes"
	},
	{
		["t"] = 1805,
		["text"] = "THE BLIZZARD IS HERE"
	},
	{
		["t"] = 1812,
		["text"] = "type brrr if ur cold lol"
	},
	{
		["t"] = 1820,
		["text"] = "storm on! for 5 mins, 2 in 5 eggs freeze",
		["step"] = true
	},
	{
		["t"] = 1840,
		["text"] = "frozen pets earn x2, go freeze some",
		["step"] = true
	},
	{
		["t"] = 1860,
		["text"] = "blizzard lasts till january 1",
		["step"] = true
	},
	{
		["t"] = 1880,
		["text"] = "gg, see u next sunday, same time",
		["step"] = true
	}
}
	GameData.WinterPass.NAME = "THE WINTER PASS"
	GameData.WinterPass.CURRENCY = "SNOWBALLS"
	GameData.WinterPass.PASS_NAME = "YETI PASS"
	GameData.WinterPass.SACK_NAME = "YETI\'S SACK"
	GameData.WinterPass.SEASON = 1
	GameData.WinterPass.END = 1798761600
	GameData.WinterPass.GRACE = 259200
	GameData.WinterPass.WEEK_EPOCH = 1796563800
	GameData.WinterPass.WEEK = 604800
	GameData.WinterPass.WEEKS = 4
	GameData.WinterPass.DAILY_EACH = 15
	GameData.WinterPass.DAILY_ALL = 30
	GameData.WinterPass.DAILY_SLOTS = 3
	GameData.WinterPass.FROZEN_CATCH = 2
	GameData.WinterPass.SACK_COST = 100
	GameData.WinterPass.ALT = 14400
	GameData.WinterPass.PAGE = 5
	GameData.WinterPass.MAX_BALLS = 10000000
	GameData.WinterPass.SNOW_WORTH = 0.03
	GameData.WinterPass.SACK_OPENS = { 1, 3, 10 }
	do
		local v_u_4 = {}
		for index, mutation in ipairs(GameData.Config.Mutations) do
			v_u_4[mutation.id] = index
		end
		local v_u_3 = { TASK_PAY = GameData.WinterPass.TASK_PAY }
		GameData.WinterPass.YETI = {
	["productId"] = 3740428625,
	["price"] = 399
}
		GameData.WinterPass.KINDS = {
	["balls"] = true,
	["cash"] = true,
	["strength"] = true,
	["lucky"] = true,
	["frost"] = true,
	["egg"] = true,
	["rainbow"] = true,
	["lift"] = true,
	["frozen"] = true,
	["frostpet"] = true,
	["sack"] = true
}
		GameData.WinterPass.PET_KINDS = {
	["egg"] = true,
	["frozen"] = true,
	["frostpet"] = true
}
		GameData.WinterPass.ROWS = {
	["free"] = true,
	["yeti"] = true
}
		GameData.WinterPass.TASK_PAY = {
	10,
	15,
	20,
	25,
	30,
	40,
	60
}
		GameData.WinterPass.WEEKLY = {
	{
		["stat"] = "toss",
		["need"] = 500,
		["text"] = "Toss 500 eggs",
		["reward"] = {
			["kind"] = "sack",
			["n"] = 3
		}
	},
	{
		["stat"] = "frozen",
		["need"] = 40,
		["text"] = "Get 40 FROZEN pets by hand",
		["reward"] = {
			["kind"] = "sack",
			["n"] = 3
		}
	},
	{
		["stat"] = "present",
		["need"] = 500,
		["text"] = "Tap 500 presents in the sky",
		["reward"] = {
			["kind"] = "sack",
			["n"] = 3
		}
	},
	{
		["stat"] = "perfect",
		["need"] = 30,
		["text"] = "Toss 30 PERFECTS by hand",
		["reward"] = {
			["kind"] = "sack",
			["n"] = 3
		}
	}
}
		GameData.WinterPass.TASKS = {
	{
		["id"] = "toss",
		["stat"] = "toss",
		["name"] = "TOSS EGGS",
		["text"] = "Toss %s eggs",
		["tiers"] = {
			25,
			100,
			250,
			500,
			1000,
			2000,
			3500
		},
		["pay"] = v_u_3.TASK_PAY
	},
	{
		["id"] = "lift",
		["stat"] = "lift",
		["name"] = "LIFT",
		["text"] = "Lift %s times",
		["tiers"] = {
			500,
			2000,
			5000,
			10000,
			20000,
			35000,
			60000
		},
		["pay"] = v_u_3.TASK_PAY
	},
	{
		["id"] = "big",
		["stat"] = "big",
		["name"] = "BIG PETS",
		["text"] = "Get %s BIG pets by hand",
		["tiers"] = {
			5,
			15,
			35,
			70,
			120,
			200,
			300
		},
		["pay"] = v_u_3.TASK_PAY
	},
	{
		["id"] = "perfect",
		["stat"] = "perfect",
		["name"] = "PERFECTS",
		["text"] = "Toss %s PERFECTS by hand",
		["tiers"] = {
			3,
			10,
			25,
			50,
			90,
			150,
			250
		},
		["pay"] = v_u_3.TASK_PAY
	},
	{
		["id"] = "frozen",
		["stat"] = "frozen",
		["name"] = "FROZEN PETS",
		["text"] = "Get %s FROZEN pets by hand",
		["tiers"] = {
			2,
			6,
			15,
			30,
			55,
			90,
			140
		},
		["pay"] = v_u_3.TASK_PAY
	},
	{
		["id"] = "present",
		["stat"] = "present",
		["name"] = "PRESENTS",
		["text"] = "Tap %s presents in the sky",
		["tiers"] = {
			20,
			60,
			150,
			300,
			550,
			900,
			1400
		},
		["pay"] = v_u_3.TASK_PAY
	}
}
		GameData.WinterPass.STEPS = {
	{
		["at"] = 600,
		["free"] = {
			["kind"] = "balls",
			["n"] = 25
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 50
		}
	},
	{
		["at"] = 1200,
		["free"] = {
			["kind"] = "cash",
			["seconds"] = 600,
			["floor"] = 50
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		["at"] = 1800,
		["free"] = {
			["kind"] = "balls",
			["n"] = 30
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 60
		}
	},
	{
		["at"] = 2700,
		["free"] = {
			["kind"] = "lucky",
			["n"] = 1
		},
		["yeti"] = {
			["kind"] = "cash",
			["seconds"] = 1800,
			["floor"] = 150
		}
	},
	{
		["at"] = 3600,
		["free"] = {
			["kind"] = "balls",
			["n"] = 40
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 80
		}
	},
	{
		["at"] = 7500,
		["free"] = {
			["kind"] = "strength",
			["lifts"] = 300,
			["set"] = 25000
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 3
		}
	},
	{
		["at"] = 11700,
		["free"] = {
			["kind"] = "balls",
			["n"] = 40
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 100
		}
	},
	{
		["at"] = 15600,
		["free"] = {
			["kind"] = "cash",
			["seconds"] = 1800,
			["floor"] = 150
		},
		["yeti"] = {
			["kind"] = "lift",
			["seconds"] = 600
		}
	},
	{
		["at"] = 19500,
		["free"] = {
			["kind"] = "balls",
			["n"] = 50
		},
		["yeti"] = {
			["kind"] = "strength",
			["lifts"] = 600,
			["set"] = 50000
		}
	},
	{
		["at"] = 23700,
		["free"] = {
			["kind"] = "rainbow",
			["n"] = 1,
			["random"] = true
		},
		["yeti"] = {
			["kind"] = "frost",
			["n"] = 1,
			["random"] = true,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["random"] = true,
				["mut"] = v_u_4.rainbow or nil
			}
		}
	},
	{
		["at"] = 27600,
		["free"] = {
			["kind"] = "balls",
			["n"] = 50
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 100
		}
	},
	{
		["at"] = 31800,
		["free"] = {
			["kind"] = "lucky",
			["n"] = 1
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 3
		}
	},
	{
		["at"] = 35700,
		["free"] = {
			["kind"] = "balls",
			["n"] = 50
		},
		["yeti"] = {
			["kind"] = "cash",
			["seconds"] = 3600,
			["floor"] = 300
		}
	},
	{
		["at"] = 39600,
		["free"] = {
			["kind"] = "cash",
			["seconds"] = 3600,
			["floor"] = 300
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 120
		}
	},
	{
		["at"] = 43800,
		["free"] = {
			["kind"] = "balls",
			["n"] = 60
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 3
		}
	},
	{
		["at"] = 47700,
		["free"] = {
			["kind"] = "strength",
			["lifts"] = 600,
			["set"] = 50000
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 120
		}
	},
	{
		["at"] = 51600,
		["free"] = {
			["kind"] = "balls",
			["n"] = 60
		},
		["yeti"] = {
			["kind"] = "frozen",
			["random"] = true
		}
	},
	{
		["at"] = 55800,
		["free"] = {
			["kind"] = "lucky",
			["n"] = 2
		},
		["yeti"] = {
			["kind"] = "cash",
			["seconds"] = 7200,
			["floor"] = 600
		}
	},
	{
		["at"] = 59700,
		["free"] = {
			["kind"] = "balls",
			["n"] = 60
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 150
		}
	},
	{
		["at"] = 63900,
		["free"] = {
			["kind"] = "rainbow",
			["n"] = 1,
			["random"] = true
		},
		["yeti"] = {
			["kind"] = "rainbow",
			["n"] = 2,
			["random"] = true
		}
	},
	{
		["at"] = 67800,
		["free"] = {
			["kind"] = "balls",
			["n"] = 60
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 4
		}
	},
	{
		["at"] = 71700,
		["free"] = {
			["kind"] = "cash",
			["seconds"] = 5400,
			["floor"] = 450
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 150
		}
	},
	{
		["at"] = 75900,
		["free"] = {
			["kind"] = "balls",
			["n"] = 70
		},
		["yeti"] = {
			["kind"] = "strength",
			["lifts"] = 1200,
			["set"] = 100000
		}
	},
	{
		["at"] = 79800,
		["free"] = {
			["kind"] = "lucky",
			["n"] = 2
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 150
		}
	},
	{
		["at"] = 83700,
		["free"] = {
			["kind"] = "balls",
			["n"] = 70
		},
		["yeti"] = {
			["kind"] = "frost",
			["n"] = 1,
			["random"] = true,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["random"] = true,
				["mut"] = v_u_4.rainbow or nil
			}
		}
	},
	{
		["at"] = 87900,
		["free"] = {
			["kind"] = "frozen",
			["random"] = true
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 150
		}
	},
	{
		["at"] = 91800,
		["free"] = {
			["kind"] = "balls",
			["n"] = 70
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 5
		}
	},
	{
		["at"] = 96000,
		["free"] = {
			["kind"] = "cash",
			["seconds"] = 7200,
			["floor"] = 600
		},
		["yeti"] = {
			["kind"] = "cash",
			["seconds"] = 14400,
			["floor"] = 1200
		}
	},
	{
		["at"] = 99900,
		["free"] = {
			["kind"] = "balls",
			["n"] = 80
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 200
		}
	},
	{
		["at"] = 103800,
		["free"] = {
			["kind"] = "rainbow",
			["n"] = 1,
			["random"] = true
		},
		["yeti"] = {
			["kind"] = "rainbow",
			["n"] = 2,
			["random"] = true
		}
	},
	{
		["at"] = 108000,
		["free"] = {
			["kind"] = "balls",
			["n"] = 80
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 5
		}
	},
	{
		["at"] = 111900,
		["free"] = {
			["kind"] = "strength",
			["lifts"] = 1500,
			["set"] = 250000
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 200
		}
	},
	{
		["at"] = 115800,
		["free"] = {
			["kind"] = "balls",
			["n"] = 80
		},
		["yeti"] = {
			["kind"] = "cash",
			["seconds"] = 21600,
			["floor"] = 1800
		}
	},
	{
		["at"] = 120000,
		["free"] = {
			["kind"] = "lucky",
			["n"] = 3
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 200
		}
	},
	{
		["at"] = 123900,
		["free"] = {
			["kind"] = "balls",
			["n"] = 90
		},
		["yeti"] = {
			["kind"] = "lucky",
			["n"] = 6
		}
	},
	{
		["at"] = 128100,
		["free"] = {
			["kind"] = "cash",
			["seconds"] = 10800,
			["floor"] = 900
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 250
		}
	},
	{
		["at"] = 132000,
		["free"] = {
			["kind"] = "balls",
			["n"] = 100
		},
		["yeti"] = {
			["kind"] = "strength",
			["lifts"] = 2000,
			["set"] = 500000
		}
	},
	{
		["at"] = 135900,
		["free"] = {
			["kind"] = "lucky",
			["n"] = 3
		},
		["yeti"] = {
			["kind"] = "balls",
			["n"] = 300
		}
	},
	{
		["at"] = 140100,
		["free"] = {
			["kind"] = "balls",
			["n"] = 150
		},
		["yeti"] = {
			["kind"] = "frost",
			["n"] = 1,
			["random"] = true,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["random"] = true,
				["mut"] = v_u_4.rainbow or nil
			}
		}
	},
	{
		["at"] = 144000,
		["free"] = {
			["kind"] = "rainbow",
			["n"] = 2,
			["random"] = true
		},
		["yeti"] = {
			["kind"] = "frostpet",
			["pet"] = "FrostNarwhal",
			["mut"] = v_u_4.gold or nil
		}
	}
}
		GameData.WinterPass.SACK = {
	{
		["weight"] = 30,
		["reward"] = {
			["kind"] = "cash",
			["seconds"] = 60,
			["floor"] = 5
		}
	},
	{
		["weight"] = 15,
		["reward"] = {
			["kind"] = "lift",
			["seconds"] = 300
		}
	},
	{
		["weight"] = 20,
		["reward"] = {
			["kind"] = "cash",
			["seconds"] = 180,
			["floor"] = 15
		}
	},
	{
		["weight"] = 10,
		["reward"] = {
			["kind"] = "strength",
			["lifts"] = 300,
			["set"] = 25000
		}
	},
	{
		["weight"] = 8,
		["reward"] = {
			["kind"] = "cash",
			["seconds"] = 600,
			["floor"] = 50
		}
	},
	{
		["weight"] = 15,
		["reward"] = {
			["kind"] = "lucky",
			["n"] = 1
		}
	},
	{
		["weight"] = 1.5,
		["reward"] = {
			["kind"] = "rainbow",
			["n"] = 1,
			["random"] = true
		}
	},
	{
		["weight"] = 0.5,
		["reward"] = {
			["kind"] = "frost",
			["n"] = 1,
			["random"] = true,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["random"] = true,
				["mut"] = v_u_4.rainbow or nil
			}
		}
	}
}
	end
	GameData.Daily.Days = {
		{
			{
				["kind"] = "cash",
				["seconds"] = 1800,
				["floor"] = 150,
				["first"] = true
			}
		},
		{
			{
				["kind"] = "strength",
				["set"] = 50000,
				["lifts"] = 600
			}
		},
		{
			{
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "gold"
			}
		},
		{
			{
				["kind"] = "cash",
				["seconds"] = 5400,
				["floor"] = 15000
			}
		},
		{
			{
				["kind"] = "strength",
				["set"] = 500000,
				["lifts"] = 1500
			}
		},
		{
			{
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "diamond"
			}
		},
		{
			{
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "darkmatter"
			},
			{
				["kind"] = "cash",
				["seconds"] = 14400,
				["floor"] = 60000
			}
		}
	}
	GameData.Daily.Starter = {
		["off"] = true,
		["productId"] = 3730954173,
		["price"] = 19,
		["worth"] = 199,
		["seconds"] = 1800,
		["rewards"] = {
			{
				["kind"] = "cash",
				["seconds"] = 21600,
				["floor"] = 150000
			},
			{
				["kind"] = "strength",
				["set"] = 2500000,
				["times"] = 3
			},
			{
				["kind"] = "egg",
				["mut"] = "rainbow",
				["zone"] = 3
			}
		}
	}
	GameData.Daily.FLOOR = 43200
	GameData.Advent.Gold = {
	{
		{
			["kind"] = "lucky",
			["n"] = 1
		},
		{
			["kind"] = "cash",
			["seconds"] = 3600,
			["floor"] = 300
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 1
		}
	},
	{
		{
			["kind"] = "cash",
			["seconds"] = 7200,
			["floor"] = 600
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "frost",
			["n"] = 1,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "rainbow"
			}
		}
	},
	{
		{
			["kind"] = "cash",
			["seconds"] = 7200,
			["floor"] = 600
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "cash",
			["seconds"] = 10800,
			["floor"] = 900
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "frost",
			["n"] = 1,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "rainbow"
			}
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "cash",
			["seconds"] = 14400,
			["floor"] = 1200
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		},
		{
			["kind"] = "cash",
			["seconds"] = 7200,
			["floor"] = 600
		}
	},
	{
		{
			["kind"] = "frost",
			["n"] = 1,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "rainbow"
			}
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "cash",
			["seconds"] = 21600,
			["floor"] = 1800
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "frost",
			["n"] = 1,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "rainbow"
			}
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		}
	},
	{
		{
			["kind"] = "cash",
			["seconds"] = 28800,
			["floor"] = 2400
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 3
		}
	},
	{
		{
			["kind"] = "lucky",
			["n"] = 2
		},
		{
			["kind"] = "cash",
			["seconds"] = 14400,
			["floor"] = 1200
		}
	},
	{
		{
			["kind"] = "frost",
			["n"] = 1,
			["fallback"] = {
				["kind"] = "egg",
				["ahead"] = 1,
				["mut"] = "rainbow"
			}
		},
		{
			["kind"] = "lucky",
			["n"] = 3
		},
		{
			["kind"] = "cash",
			["seconds"] = 43200,
			["floor"] = 3600
		}
	}
}
	GameData.Advent.GOLD_ALT = 14400
	GameData.Forever.MEGA = {
	[249] = 5,
	[499] = 10,
	[799] = 25
}
	GameData.Forever.CHESTS = {
	{
		["at"] = 3,
		["rewards"] = {
			{
				["kind"] = "lucky",
				["n"] = 10
			}
		}
	},
	{
		["at"] = 6,
		["rewards"] = {
			{
				["kind"] = "frost",
				["n"] = 1
			}
		}
	},
	{
		["at"] = 10,
		["rewards"] = {
			{
				["kind"] = "frostPet",
				["id"] = "YetiKing"
			}
		}
	}
}
	GameData.Forever.MEGA_SPIN = 1.2
	GameData.Forever.MEGA_FIXED = 3
	GameData.Forever.BAR = 10
	GameData.PlayGifts.List = {
		{
			["at"] = 1,
			["rewards"] = {
				{
					["kind"] = "cash",
					["seconds"] = 60,
					["floor"] = 20
				}
			}
		},
		{
			["at"] = 3,
			["rewards"] = {
				{
					["kind"] = "strength",
					["lifts"] = 60
				}
			}
		},
		{
			["at"] = 5,
			["rewards"] = {
				{
					["kind"] = "cash",
					["seconds"] = 120,
					["floor"] = 40
				}
			}
		},
		{
			["at"] = 8,
			["rewards"] = {
				{
					["kind"] = "lucky",
					["n"] = 1
				}
			}
		},
		{
			["at"] = 12,
			["rewards"] = {
				{
					["kind"] = "strength",
					["lifts"] = 100
				}
			}
		},
		{
			["at"] = 16,
			["rewards"] = {
				{
					["kind"] = "cash",
					["seconds"] = 180,
					["floor"] = 60
				}
			}
		},
		{
			["at"] = 20,
			["rewards"] = {
				{
					["kind"] = "strength",
					["lifts"] = 150
				}
			}
		},
		{
			["at"] = 25,
			["rewards"] = {
				{
					["kind"] = "cash",
					["seconds"] = 240,
					["floor"] = 80
				}
			}
		},
		{
			["at"] = 30,
			["rewards"] = {
				{
					["kind"] = "egg",
					["ahead"] = 0,
					["mut"] = "gold"
				}
			}
		},
		{
			["at"] = 45,
			["rewards"] = {
				{
					["kind"] = "cash",
					["seconds"] = 420,
					["floor"] = 140
				}
			}
		},
		{
			["at"] = 60,
			["big"] = true,
			["rewards"] = {
				{
					["kind"] = "egg",
					["ahead"] = 1,
					["mut"] = "diamond"
				},
				{
					["kind"] = "lucky",
					["n"] = 2
				}
			}
		}
	}
	GameData.LuckyCatch.LONG = {
	["pov"] = 2.5,
	["share"] = 0.35,
	["hold"] = 0.5,
	["beats"] = 2,
	["pause"] = 0.5,
	["zoom"] = 1.5,
	["more"] = 1.5,
	["lo"] = 20,
	["hi"] = 10000,
	["show"] = 2.5,
	["look"] = 1.4,
	["rings"] = { 3, 8 }
}
	GameData.LuckyCatch.SIZE = {
	["lead"] = 0.3,
	["grow"] = 0.4,
	["hold"] = 0.6
}
	GameData.LuckyCatch.HUSH = {
	0.1,
	0.16,
	0.2,
	0.3,
	0.4,
	0.5,
	0.5
}
	GameData.LuckyCatch.CADENCE = {
	["MAX_FORCED"] = 4,
	["ABSORB"] = 90,
	["LUCKY_GAP"] = { 240, 360 },
	["SUPER_PITY"] = { 420, 720 },
	["MEGA_GAP"] = { 1500, 2100 },
	["FIRST_LUCKY"] = { 2, 3 },
	["HOOK"] = { 4, 6 },
	["HOOK_S"] = { 120, 240 },
	["FIRST_ULTRA_S"] = { 2100, 2700 }
}
	GameData.LuckyCatch.STREAK = {
	["mult"] = 1.5,
	["tosses"] = 3
}
	GameData.LuckyCatch.FORCE = {
	["size"] = 1,
	["mut"] = 1,
	["spread"] = 1.5,
	["weight"] = 0.25
}
	GameData.LuckyCatch.CAP = {
	["class"] = "HUGE",
	["at"] = 1
}
	GameData.LuckyCatch.NAME_FILL = { 0.35, 0.6, 1.2 }
	GameData.RainbowEgg.WEIGHT = { 3.1, 3.29 }
	GameData.RainbowEgg.look = {
	["model"] = "EggPrism",
	["bands"] = {
		"h0",
		"h1",
		"h2",
		"h3",
		"h4",
		"h5"
	}
}
	GameData.RainbowEgg.Root = {
	["kind"] = "rainbow",
	["name"] = "Rainbow Egg",
	["tagline"] = "Hatches a random Rainbow Giant animal!",
	["buys"] = {
		{
			["n"] = 1,
			["productId"] = 3733223519,
			["price"] = 69,
			["testId"] = 3737658674,
			["testPrice"] = 79
		},
		{
			["n"] = 3,
			["productId"] = 3733223568,
			["price"] = 169,
			["testId"] = 3737658678,
			["testPrice"] = 199
		},
		{
			["n"] = 10,
			["productId"] = 3737658645,
			["price"] = 499,
			["testId"] = 3737658693,
			["testPrice"] = 649
		},
		{
			["n"] = 25,
			["productId"] = 3739649059,
			["price"] = 1199,
			["hidden"] = true
		},
		{
			["n"] = 50,
			["productId"] = 3739750000,
			["price"] = 2099
		}
	},
	["STEP"] = 0.9,
	["MUT"] = 0
}
	GameData.Settings.Root = {
	["Music"] = {
		["Category"] = "General",
		["Frame"] = "Music",
		["Type"] = "Slider",
		["Default"] = 50,
		["Minimum"] = 0,
		["Maximum"] = 100,
		["Step"] = 1
	},
	["SFX"] = {
		["Category"] = "General",
		["Frame"] = "SFX",
		["Type"] = "Slider",
		["Default"] = 100,
		["Minimum"] = 0,
		["Maximum"] = 100,
		["Step"] = 1
	},
	["ShowMyPets"] = {
		["Category"] = "General",
		["Frame"] = "MyPets",
		["Type"] = "Switcher",
		["Default"] = true
	},
	["ShowOtherPets"] = {
		["Category"] = "General",
		["Frame"] = "OtherPets",
		["Type"] = "Switcher",
		["Default"] = true
	},
	["ShowMyFlag"] = {
		["Category"] = "General",
		["Frame"] = "MyFlag",
		["Type"] = "Switcher",
		["Default"] = true
	},
	["TradeRequests"] = {
		["Category"] = "General",
		["Frame"] = "TradeRequests",
		["Type"] = "Toggle",
		["Default"] = "Everyone",
		["Options"] = { "Everyone", "Friends", "Off" }
	},
	["LowGraphics"] = {
		["Category"] = "General",
		["Frame"] = "LowGraphics",
		["Type"] = "Switcher",
		["Default"] = false
	},
	["SkipWeakHatch"] = {
		["Category"] = "General",
		["Frame"] = "SkipWeakHatch",
		["Type"] = "Pick",
		["Default"] = "Off",
		["Options"] = {
			"Off",
			"Common",
			"Uncommon",
			"Rare",
			"Epic",
			"Legendary",
			"Mythic",
			"Cosmic",
			"Secret",
			"Eternal",
			"Divine",
			"Odds1K",
			"Odds10K",
			"Odds100K",
			"Odds1M",
			"Odds10M",
			"Odds100M",
			"Odds1B"
		}
	},
	["UseLuckyPass"] = {
		["Category"] = "General",
		["Frame"] = "LuckyPass",
		["Type"] = "Switcher",
		["Default"] = true
	},
	["UseMegaLucky"] = {
		["Category"] = "General",
		["Frame"] = "MegaLucky",
		["Type"] = "Switcher",
		["Default"] = true
	},
	["UseOvercharge"] = {
		["Category"] = "General",
		["Frame"] = "Overcharge",
		["Type"] = "Switcher",
		["Default"] = true
	}
}
	GameData.Mecha.byPet = {}
	GameData.Mecha.Root = {
	["name"] = "Mecha Egg",
	["ends"] = 1796083200,
	["pets"] = {
		{
			["pet"] = "NeonCyberJackal",
			["name"] = "Neon Cyber Jackal",
			["rarity"] = "Legendary",
			["chance"] = 50,
			["ofBest"] = 1.1,
			["premium"] = true
		},
		{
			["pet"] = "CrystalhornRhino",
			["name"] = "Crystalhorn Rhino",
			["rarity"] = "Mythic",
			["chance"] = 30,
			["ofBest"] = 1.75,
			["premium"] = true
		},
		{
			["pet"] = "NeonSaberTiger",
			["name"] = "Neon Saber Tiger",
			["rarity"] = "Cosmic",
			["chance"] = 14,
			["ofBest"] = 3,
			["premium"] = true
		},
		{
			["pet"] = "AzureSkybladeGriffin",
			["name"] = "Azure Skyblade Griffin",
			["rarity"] = "Secret",
			["chance"] = 5,
			["ofBest"] = 5.5,
			["premium"] = true
		},
		{
			["pet"] = "CrimsonMechadragon",
			["name"] = "Crimson Mechadragon",
			["rarity"] = "Divine",
			["chance"] = 1,
			["ofBest"] = 12,
			["premium"] = true
		}
	},
	["buys"] = {
		{
			["n"] = 1,
			["productId"] = 3732468488,
			["price"] = 79
		},
		{
			["n"] = 3,
			["productId"] = 3732468603,
			["price"] = 199
		},
		{
			["n"] = 10,
			["productId"] = 3732468648,
			["price"] = 599
		},
		{
			["n"] = 25,
			["productId"] = 3732468661,
			["price"] = 1399
		}
	},
	["SHOWN"] = 4
}
	GameData.LiveOps.Root = {
	["MAX_BYTES"] = 900,
	["BANNER_COLORS"] = {
		"yellow",
		"red",
		"green",
		"blue",
		"purple"
	},
	["PERF_NAMES"] = {
		[0] = "OFF",
		[1] = "PHONES",
		[2] = "EVERYONE"
	},
	["EVENTS"] = { "presents", "frost" },
	["EVENT_LABELS"] = {
		["presents"] = "Presents in the Sky",
		["frost"] = "Frost Egg sale"
	},
	["GIFTS"] = {
		["lucky"] = {
			1,
			3,
			5,
			10,
			25
		},
		["cash"] = {
			10,
			30,
			60,
			180
		}
	},
	["GIFT_HOURS"] = {
		1,
		3,
		6,
		12,
		24,
		48
	},
	["BOOST_KINDS"] = {
		["Luck"] = true,
		["Cash"] = true,
		["Lift"] = true,
		["All"] = true
	},
	["BOOST_MULTS"] = {
		2,
		3,
		5,
		10
	},
	["BOOST_MINUTES"] = {
		15,
		30,
		60,
		120
	},
	["MAX_SCHEDULE"] = 3,
	["MAX_QUEUE"] = 4,
	["MAX_LIST"] = 12,
	["ITEM_KINDS"] = {
		["bar"] = "number",
		["pen"] = "number",
		["trail"] = "id"
	}
}
	GameData.LiftLevels.STREAK_MILESTONES = {
	5,
	10,
	25,
	50
}
	GameData.LiftLevels.COMBO_STOPS = {
	2,
	5,
	10,
	25,
	50
}
	GameData.LiftLevels.COMBO_COLOURS = {
	Color3.fromRGB(255, 244, 140),
	Color3.fromRGB(255, 212, 50),
	Color3.fromRGB(255, 148, 30),
	Color3.fromRGB(255, 74, 50),
	Color3.fromRGB(255, 60, 165)
}
	GameData.LikeRules.SOUND = {
	["id"] = 113397864512278,
	["volume"] = 0.35,
	["pitch"] = { 1.25, 1.45 }
}
	GameData.LikeRules.BUSY = {
	"run",
	"tossHatch",
	"hatching",
	"lifting",
	"liftScreen",
	"levelUp",
	"teaching",
	"leading",
	"menuOpen",
	"bagOpen",
	"barCard",
	"moment",
	"hudAway",
	"robloxMenu"
}
	GameData.LikeRules.Root = {
	["GREEN"] = "#8CFF3C"
}
	GameData.HatchFeed.OWNER_IDS = {
	[4148083173] = true
}

	GameData.Remotes = {
		Path = "ReplicatedStorage.Remotes",
		Names = { "Act", "Fx", "Data", "Note" }
	}
	GameData.Workspace = { Map = "Map", Plots = "Plots", Slots = "Slots", Hub = "Hub", Kiosks = "Kiosks", FastTrack = "FastTrack", Boards = "Boards", Row = "Row", TossFx = "TossFx" }
	GameData.PlotAttributes = { "Owner" }
	GameData.SlotAttributes = { "Egg", "State", "ToBag", "ReadyAt", "Ready" }
	GameData.PlayerAttributes = { "Benching", "Tossing", "TossReady", "FriendBoost", "DoubleCash", "AdCashAt", "GiftT0", "GiftGot" }
	GameData.WorkspaceAttributes = { "ReplayMode", "AdventTestNow", "AbuseTestStart", "AbuseTestSpeed", "AutoLaunchAt" }
	GameData.Tags = { "TossPet", "TossIncubating", "TossRainbow", "TossTrailFx", "TossRainbowTint", "PetRig", "BonePet", "PetTextureWant" }
	GameData.DataKeys = { "Cash", "Rebirth", "ZoneBest", "Best", "Tutorial", "DailyQuest", "Daily", "Advent", "Xmas", "AutoToss", "AutoLucky", "AutoSell", "AutoTossPass", "LuckyThrows", "Tosses", "Boost", "Trail", "GroupGift", "Eggs", "Kinds", "Weights", "Size", "Grip", "Lamp", "Luck", "Funnel", "Starter", "NotifAsked", "FavAskedAt" }
	GameData.Upgrades = { Names = { "Size", "Grip", "Boost", "Lamp", "Luck" }, Bench = "Bench" }
	GameData.TossFarm = { Modules = { "Toss", "ThrowMeter", "State" }, MeterDead = GameData.Config.Toss.METER.DEAD, PerfectFloor = 0.985, ClearScan = 45, ClearSteps = 8, GroundWait = 2, MeterOpenWait = 1, RunWait = 25 }
	GameData.Cooldowns = { EquipBest = 5, Hatch = 0.15, Advent = 2, Daily = 2, Xmas = 3, PlayGift = 3, IndexClaim = 0.25, SellMany = 1, Upgrade = 0.5, Rebirth = 2 }
	GameData.Formulas = {}
	GameData.Priority = { "FreeClaims", "Hatch", "EquipBest", "IndexClaim", "Upgrade", "Rebirth" }
	GameData.Inferred.SpyStartPositions = {
		Vector3.new(41.5, 3.14999819, -20.9999657),
		Vector3.new(31.0001488, 3.14999819, -24.4086514),
		Vector3.new(43.4856071, 3.14999914, -23.155117),
		Vector3.new(42.4504356, 3.14999962, -25.2789593)
	}
	GameData.Inferred.ThrowObserved = { frameRange = { 0.026728550111996015, 0.03872750788934522 }, tRange = { 1.024013462010771, 1.1504597691819072 } }

	local petRarityIndex = {}
	for index, name in ipairs(GameData.Config.PetRarities) do
		petRarityIndex[name] = index
	end
	GameData.PetRarityIndex = petRarityIndex
	GameData.AutoSellMax = #GameData.Config.PetRarities

	function GameData.Formulas.zoneCap(rebirth)
		local zones = GameData.Config.Zones
		return zones[math.clamp((tonumber(rebirth) or 0) + 1, 1, #zones)].to
	end

	function GameData.Formulas.maxRebirth()
		return #GameData.Config.Zones - 1
	end

	function GameData.Formulas.zoneAt(height)
		local zones = GameData.Config.Zones
		local found = 1
		for index, zone in ipairs(zones) do
			if (tonumber(height) or 0) >= zone.from then
				found = index
			end
		end
		return found
	end

	local RemoteSchema = {}

	local function define(action, kind, status, minInterval, params, usable)
		RemoteSchema[action] = { path = GameData.Remotes.Path .. ".Act", kind = kind, action = action, params = params, minInterval = minInterval, status = status, usable = usable }
	end

	local verified = "verified"
	local partial = "partially verified"
	local unverified = "unverified"
	local filesOnly = "found in files, not in spy log"

	define("collectAll", "RemoteEvent", unverified, 1, {}, false)
	define("replay", "RemoteEvent", partial, 1, { { name = "payload", type = "table", values = "u:list, c:number, s:list" } }, false)
	define("start", "RemoteEvent", partial, 1, { { name = "cframe", type = "CFrame" } }, false)
	define("throw", "RemoteEvent", partial, 1, { { name = "payload", type = "table", values = "t:number, lucky:boolean, frame:number, oc:boolean" } }, false)
	define("tutorial", "RemoteEvent", verified, 1, { { name = "step", type = "string", values = "shown|thrown|pet|placed|lifted|done|skip" } }, false)
	define("bench", "RemoteEvent", partial, 0.5, { { name = "state", type = "boolean|table", values = "true|false|{off=true,dir=Vector3}" } }, false)
	define("curlBoost", "RemoteEvent", partial, 0.2, { { name = "bubbleId", type = "number" } }, false)
	define("track", "RemoteEvent", verified, 0.1, { { name = "topic", type = "string" }, { name = "event", type = "string" } }, false)
	define("asked", "RemoteEvent", verified, 1, { { name = "topic", type = "string" } }, false)
	define("menu", "RemoteEvent", verified, 0.1, { { name = "frameName", type = "string" } }, false)
	define("trail", "RemoteEvent", partial, 1.5, { { name = "payload", type = "table", values = "id:string, robux:boolean?" } }, false)
	define("advent", "RemoteEvent", verified, 2, {}, true)
	define("hold", "RemoteEvent", partial, 0.2, { { name = "itemId", type = "number?" } }, false)
	define("dailyQuest", "RemoteEvent", verified, 0.5, { { name = "payload", type = "table", values = "cmd:string(claim|reroll), i:number, on:number, id:any" } }, true)
	define("favorite", "RemoteEvent", partial, 0.3, { { name = "payload", type = "table", values = "line:number | id:number" } }, false)
	define("sellMany", "RemoteEvent", partial, 1, { { name = "payload", type = "table", values = "ids:list, lines:list" } }, false)
	define("equipBest", "RemoteEvent", verified, 5, {}, true)
	define("unlock", "RemoteEvent", verified, 1, {}, true)
	define("upgrade", "RemoteEvent", verified, 0.5, { { name = "name", type = "string", values = "Size|Grip|Boost|Lamp|Luck|Bench" } }, true)
	define("present", "RemoteEvent", partial, 0.2, { { name = "tossId", type = "number" }, { name = "index", type = "number" } }, false)
	define("indexClaim", "RemoteEvent", verified, 0.25, { { name = "target", type = "table|string", values = "{zone:number}|all" } }, true)
	define("cashPageClosed", "RemoteEvent", verified, 1, { { name = "page", type = "string", values = "page|shop" } }, false)
	define("daily", "RemoteEvent", filesOnly, 2, {}, true)
	define("hatch", "RemoteEvent", filesOnly, 0.15, { { name = "slot", type = "number" } }, true)
	define("skip", "RemoteEvent", filesOnly, 1, { { name = "slot", type = "number" } }, false)
	define("growAll", "RemoteEvent", filesOnly, 2, {}, false)
	define("equip", "RemoteEvent", filesOnly, 0.5, { { name = "petId", type = "number" } }, false)
	define("unequip", "RemoteEvent", filesOnly, 0.5, { { name = "line", type = "number" } }, false)
	define("sell", "RemoteEvent", filesOnly, 1, { { name = "line", type = "number" } }, false)
	define("rebirth", "RemoteEvent", filesOnly, 2, {}, true)
	define("autoToss", "RemoteEvent", filesOnly, 1, { { name = "enabled", type = "boolean" } }, true)
	define("autoLucky", "RemoteEvent", filesOnly, 1, { { name = "enabled", type = "boolean" } }, true)
	define("autoSell", "RemoteEvent", filesOnly, 1, { { name = "rarityIndex", type = "number", values = "0.." .. tostring(GameData.AutoSellMax) } }, true)
	define("autoHold", "RemoteEvent", filesOnly, 1, {}, false)
	define("playGift", "RemoteEvent", filesOnly, 3, { { name = "which", type = "number|string", values = "all|list index" } }, true)
	define("xmasClaim", "RemoteEvent", filesOnly, 3, { { name = "trackId", type = "number|string" } }, true)
	define("forever", "RemoteEvent", filesOnly, 3, { { name = "cmd", type = "string", values = "claim|buy|sync" } }, false)
	define("winter", "RemoteEvent", filesOnly, 1.2, { { name = "payload", type = "table", values = "cmd:string" } }, false)
	define("offline", "RemoteEvent", filesOnly, 2, { { name = "cmd", type = "string", values = "claim|x10" } }, true)
	define("mail", "RemoteEvent", filesOnly, 1, { { name = "cmd", type = "string", values = "ready|ok" } }, false)
	define("home", "RemoteEvent", filesOnly, 2, {}, true)
	define("code", "RemoteEvent", filesOnly, 3, { { name = "code", type = "string" } }, true)
	define("setting", "RemoteEvent", filesOnly, 1, { { name = "pair", type = "table", values = "{key, value}" } }, false)
	define("penSkin", "RemoteEvent", filesOnly, 1, { { name = "skin", type = "string" } }, false)
	define("gift", "RemoteEvent", filesOnly, 1, { { name = "flag", type = "boolean" } }, false)
	define("adCash", "RemoteEvent", filesOnly, 1, {}, false)
	define("move", "RemoteEvent", filesOnly, 0.3, { { name = "payload", type = "table", values = "id:number, at:number" } }, false)
	define("trade", "RemoteEvent", filesOnly, 0.3, { { name = "payload", type = "table" } }, false)
	define("power", "RemoteEvent", filesOnly, 0.3, { { name = "value", type = "number" } }, false)
	define("tripleToss", "RemoteEvent", filesOnly, 1, { { name = "enabled", type = "boolean" } }, false)
	define("vote", "RemoteEvent", filesOnly, 1, { { name = "choice", type = "number" } }, false)
	define("admin", "RemoteEvent", filesOnly, 1, { { name = "payload", type = "table" } }, false)

	local generation = {}
	local connections = {}
	local statsConnections = {}
	local toggles = {}
	local enabled = {}
	local lastFired = {}
	local notified = {}
	local remotes = {}
	local live = {}
	local unloaded = false
	local statsDirty = true
	local idleConn = nil
	local inputConn = nil
	local activeTween = nil
	local markerPart = nil
	local markerHideAt = 0
	local noDestinationAt = 0
	local moveEpoch = 0

	local state = {
		data = nil,
		delay = 1,
		minRarity = GameData.Config.PetRarities[1],
		upgradeChoice = "All",
		moveTarget = "My Plot",
		code = "",
		walkSpeed = 0,
		desiredAutoToss = false,
		desiredAutoLucky = false,
		desiredAutoSell = false,
		masterRebirth = false,
		tossSpot = GameData.Inferred.SpyStartPositions[1],
		tossDelay = 0.6,
		aimThreshold = 0.985,
		bypassBag = false,
		stayOnPad = true,
		faceClear = true,
		previousAutoPerfect = nil,
		manualShot = false,
		tossStatus = "Idle",
		tossCount = 0
	}

	local movement = {
		method = "Teleport",
		clickEnabled = false,
		marker = true,
		pathfinding = true,
		tweenSpeed = 80,
		arrival = 4,
		timeout = 15
	}

	local scheduler = { queue = {}, current = nil, busy = false, origin = nil, served = {}, counter = 0 }
	local controller = { requests = {}, original = nil, humanoid = nil }
	local buttonBusy = {}

	local function resolve(root, ...)
		local current = root
		for _, name in ipairs({ ... }) do
			if not current then
				return nil
			end
			current = current:FindFirstChild(name)
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false, nil
		end
		local arguments = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			remote:FireServer(table.unpack(arguments, 1, arguments.n))
			return true
		end)
	end

	local function getCharacter()
		local char = player.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		local rootPart = char and char:FindFirstChild("HumanoidRootPart")
		if char and humanoid and rootPart and humanoid.Health > 0 then
			return char, humanoid, rootPart
		end
		return nil
	end

	local function notify(title, content)
		local payload = { Title = title, Content = content, Duration = 4 }
		local ok = pcall(function()
			Window:Notify(payload)
		end)
		if not ok then
			pcall(function()
				Gui:Notify(payload)
			end)
		end
	end

	local function notifyOnce(key, title, content)
		if not notified[key] then
			notified[key] = true
			notify(title, content)
		end
	end

	local function notifyUnverified()
		notify("Unverified", "Unverified: needs more data")
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local current = generation[name]
		if unloaded or not isActive() then
			return
		end
		task.spawn(function()
			while not unloaded and generation[name] == current and isActive() do
				pcall(fn)
				task.wait(intervalFn())
			end
		end)
	end

	local function bumpAll()
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
	end

	local actRemote = nil
	local remoteFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
	local found = 0
	local missingNames = {}
	for _, name in ipairs(GameData.Remotes.Names) do
		local remote = remoteFolder and remoteFolder:WaitForChild(name, 2)
		if remote then
			remotes[name] = remote
			found = found + 1
		else
			table.insert(missingNames, name)
		end
	end
	actRemote = remotes.Act

	local function send(action, ...)
		local schema = RemoteSchema[action]
		if unloaded or not schema then
			return false, nil
		end
		if not schema.usable then
			notifyUnverified()
			return false, nil
		end
		if not actRemote then
			notifyOnce("missingAct", "Remote Missing", "ReplicatedStorage.Remotes.Act was not found")
			return false, nil
		end
		local now = os.clock()
		if now - (lastFired[action] or -math.huge) < schema.minInterval then
			return false, nil
		end
		lastFired[action] = now
		return fire(actRemote, action, ...)
	end

	local function requireLive(...)
		local ok, result = pcall(function()
			local node = ReplicatedStorage
			for _, name in ipairs({ ... }) do
				node = node:WaitForChild(name, 5)
			end
			return require(node)
		end)
		if ok and type(result) == "table" then
			return result
		end
		return nil
	end

	live.Config = requireLive("Shared", "Config")
	live.Daily = requireLive("Shared", "Daily")
	live.Advent = requireLive("Shared", "Advent")
	live.PlayGifts = requireLive("Shared", "PlayGifts")
	live.Quests = requireLive("Shared", "Quests")
	live.Presents = requireLive("Shared", "Presents")

	local client = {}

	local function requireClient(name)
		local ok, result = pcall(function()
			local scripts = player:WaitForChild("PlayerScripts", 5)
			local folder = scripts and scripts:WaitForChild("TossClient", 5)
			local moduleScript = folder and folder:WaitForChild(name, 5)
			return require(moduleScript)
		end)
		if ok and type(result) == "table" then
			return result
		end
		return nil
	end

	client.Toss = requireClient("Toss")
	client.ThrowMeter = requireClient("ThrowMeter")
	client.State = requireClient("State")

	local function liveCall(module, name, ...)
		local target = live[module]
		local fn = target and target[name]
		if type(fn) ~= "function" then
			return false, nil
		end
		local arguments = table.pack(...)
		local ok, first, second = pcall(fn, table.unpack(arguments, 1, arguments.n))
		if ok then
			return true, first, second
		end
		return false, nil
	end

	local function numberOf(value)
		return tonumber(value) or 0
	end

	local function commas(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value or math.abs(value) >= 1e15 then
			return string.format("%.3g", value)
		end
		local text = value == math.floor(value) and string.format("%.0f", value) or string.format("%.2f", value)
		local count
		repeat
			text, count = text:gsub("^(%-?%d+)(%d%d%d)", "%1,%2")
		until count == 0
		return text
	end

	local function currentData()
		return state.data
	end

	local function teaching(data)
		local ok, result = liveCall("Config", "teaching", data)
		return ok and result == true
	end

	local function deviceOffset()
		local ok, result = pcall(function()
			return os.time() - os.time(os.date("!*t"))
		end)
		return ok and result or 0
	end

	local function serverNow()
		return Workspace:GetServerTimeNow()
	end

	local function flatDistance(first, second)
		return math.sqrt((first.X - second.X) ^ 2 + (first.Z - second.Z) ^ 2)
	end

	local function markDirty()
		statsDirty = true
	end

	if remotes.Data then
		table.insert(connections, remotes.Data.OnClientEvent:Connect(function(payload)
			if type(payload) == "table" then
				state.data = payload
			end
		end))
	end

	local function applyController()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		if not controller.original or controller.humanoid ~= humanoid then
			controller.humanoid = humanoid
			controller.original = { WalkSpeed = humanoid.WalkSpeed, AutoRotate = humanoid.AutoRotate }
		end
		local merged = {}
		for _, properties in pairs(controller.requests) do
			for property, value in pairs(properties) do
				merged[property] = value
			end
		end
		for property, original in pairs(controller.original) do
			local wanted = merged[property]
			if wanted == nil then
				wanted = original
			end
			if humanoid[property] ~= wanted then
				humanoid[property] = wanted
			end
		end
	end

	local function controllerSet(owner, property, value)
		controller.requests[owner] = controller.requests[owner] or {}
		controller.requests[owner][property] = value
		applyController()
	end

	local function controllerClear(owner)
		controller.requests[owner] = nil
		applyController()
	end

	local function computePath(from, to)
		local ok, points = pcall(function()
			local path = PathfindingService:CreatePath({ AgentCanJump = true })
			path:ComputeAsync(from, to)
			if path.Status == Enum.PathStatus.Success then
				return path:GetWaypoints()
			end
			return nil
		end)
		return ok and points or nil
	end

	local function cancelTween()
		if activeTween then
			pcall(function()
				activeTween:Cancel()
			end)
			activeTween = nil
		end
	end

	local function teleportTo(position)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		rootPart.CFrame = CFrame.new(position)
		return true
	end

	local function tweenTo(position, epoch, deadline)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		local distance = (rootPart.Position - position).Magnitude
		local duration = math.max(0.05, distance / math.max(1, movement.tweenSpeed))
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
		activeTween = tween
		local finished = false
		local connection = tween.Completed:Connect(function()
			finished = true
		end)
		tween:Play()
		while not unloaded and not finished and epoch == moveEpoch and os.clock() < deadline do
			rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			task.wait()
		end
		connection:Disconnect()
		cancelTween()
		return finished
	end

	local function walkTo(position, epoch, deadline, arrival)
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		controllerSet("Movement", "AutoRotate", true)
		local waypoints = nil
		if movement.pathfinding then
			waypoints = computePath(rootPart.Position, position)
		end
		local goals = {}
		if waypoints then
			for index = 2, #waypoints do
				table.insert(goals, waypoints[index])
			end
		end
		table.insert(goals, { Position = position, Action = Enum.PathWaypointAction.Walk })
		local reached = false
		for _, waypoint in ipairs(goals) do
			local stepStart = os.clock()
			local lastPosition = rootPart.Position
			local lastCheck = os.clock()
			while not unloaded and epoch == moveEpoch and os.clock() < deadline do
				local _, currentHumanoid, currentRoot = getCharacter()
				if currentRoot ~= rootPart or not currentHumanoid then
					return false
				end
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					currentHumanoid.Jump = true
				end
				currentHumanoid:MoveTo(waypoint.Position)
				if flatDistance(rootPart.Position, waypoint.Position) <= (waypoint.Position == position and arrival or 3) then
					break
				end
				if os.clock() - lastCheck >= 1 then
					if (rootPart.Position - lastPosition).Magnitude < 0.5 then
						currentHumanoid.Jump = true
					end
					lastPosition = rootPart.Position
					lastCheck = os.clock()
				end
				if os.clock() - stepStart > 8 then
					break
				end
				task.wait(0.1)
			end
			if unloaded or epoch ~= moveEpoch or os.clock() >= deadline then
				break
			end
		end
		local _, finalHumanoid, finalRoot = getCharacter()
		if finalHumanoid and finalRoot then
			reached = flatDistance(finalRoot.Position, position) <= arrival + 1
			finalHumanoid:MoveTo(finalRoot.Position)
		end
		controllerClear("Movement")
		return reached
	end

	local function moveTo(position, options)
		options = options or {}
		local method = options.method or movement.method
		local epoch = options.epoch or moveEpoch
		local arrival = options.arrival or movement.arrival
		local deadline = os.clock() + (options.timeout or movement.timeout)
		if typeof(position) ~= "Vector3" or not getCharacter() then
			return false
		end
		local reached = false
		if method == "Teleport" then
			reached = teleportTo(position)
		elseif method == "Tween" then
			reached = tweenTo(position, epoch, deadline)
		else
			reached = walkTo(position, epoch, deadline, arrival)
		end
		return reached and epoch == moveEpoch
	end

	local function showMarker(position)
		if not movement.marker or unloaded then
			return
		end
		if not markerPart or not markerPart.Parent then
			markerPart = Instance.new("Part")
			markerPart.Name = "TEG_DestinationMarker"
			markerPart.Shape = Enum.PartType.Ball
			markerPart.Size = Vector3.new(1.5, 1.5, 1.5)
			markerPart.Anchored = true
			markerPart.CanCollide = false
			markerPart.CanQuery = false
			markerPart.CanTouch = false
			markerPart.Material = Enum.Material.Neon
			markerPart.Color = Color3.fromRGB(255, 200, 40)
			markerPart.Parent = Workspace
		end
		markerPart.Position = position
		markerPart.Transparency = 0.2
		markerHideAt = os.clock() + 6
	end

	local function hideMarker()
		if markerPart then
			markerPart.Transparency = 1
		end
	end

	local function nextJob()
		local best = nil
		for _, job in ipairs(scheduler.queue) do
			if not best or job.priority > best.priority or (job.priority == best.priority and (scheduler.served[job.owner] or 0) < (scheduler.served[best.owner] or 0)) then
				best = job
			end
		end
		return best
	end

	local function schedulerLoop()
		if scheduler.busy then
			return
		end
		scheduler.busy = true
		task.spawn(function()
			local restore = true
			local _, _, rootPart = getCharacter()
			scheduler.origin = rootPart and rootPart.CFrame or nil
			while not unloaded do
				local job = nextJob()
				if not job then
					break
				end
				for index, queued in ipairs(scheduler.queue) do
					if queued == job then
						table.remove(scheduler.queue, index)
						break
					end
				end
				scheduler.counter = scheduler.counter + 1
				scheduler.served[job.owner] = scheduler.counter
				scheduler.current = job
				if job.keepPosition then
					restore = false
				end
				local epoch = moveEpoch
				local finished = false
				task.spawn(function()
					pcall(job.run, epoch)
					finished = true
				end)
				local limit = os.clock() + (job.timeout or 30)
				while not unloaded and not finished and os.clock() < limit and epoch == moveEpoch do
					task.wait(0.05)
				end
				if not finished then
					moveEpoch = moveEpoch + 1
				end
				scheduler.current = nil
			end
			local _, _, currentRoot = getCharacter()
			if restore and scheduler.origin and currentRoot and not unloaded then
				pcall(function()
					currentRoot.CFrame = scheduler.origin
				end)
			end
			scheduler.origin = nil
			scheduler.busy = false
			if #scheduler.queue > 0 and not unloaded then
				schedulerLoop()
			end
		end)
	end

	local function schedule(job)
		if unloaded then
			return
		end
		local key = job.owner .. "|" .. tostring(job.target or "")
		for index = #scheduler.queue, 1, -1 do
			local queued = scheduler.queue[index]
			if queued.key == key or (job.owner == "ManualClick" and queued.owner == "ManualClick") then
				table.remove(scheduler.queue, index)
			end
		end
		job.key = key
		table.insert(scheduler.queue, job)
		schedulerLoop()
	end

	local function cancelMovement()
		moveEpoch = moveEpoch + 1
		table.clear(scheduler.queue)
		cancelTween()
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
		controllerClear("Movement")
		hideMarker()
	end

	local function positionOf(instance)
		if not instance then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position
		end
		local part = instance:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position or nil
	end

	local function myPlot()
		local plots = resolve(Workspace, GameData.Workspace.Plots)
		if not plots then
			return nil
		end
		for _, plot in ipairs(plots:GetChildren()) do
			local owner = plot:GetAttribute("Owner")
			if owner == player.UserId or owner == player.Name or tostring(owner) == tostring(player.UserId) then
				return plot
			end
		end
		return nil
	end

	local function mySlots()
		local result = {}
		local plot = myPlot()
		if not plot then
			return result
		end
		for _, descendant in ipairs(plot:GetDescendants()) do
			if descendant:IsA("Model") and descendant:GetAttribute("ReadyAt") ~= nil then
				local slotNumber = tonumber(descendant:GetAttribute("N")) or tonumber(descendant.Name:match("%d+"))
				if slotNumber then
					table.insert(result, { n = slotNumber, model = descendant })
				end
			end
		end
		table.sort(result, function(first, second)
			return first.n < second.n
		end)
		return result
	end

	local function kioskNames()
		local names = {}
		local hub = resolve(Workspace, GameData.Workspace.Hub)
		local kiosks = hub and hub:FindFirstChild(GameData.Workspace.Kiosks)
		if kiosks then
			for _, kiosk in ipairs(kiosks:GetChildren()) do
				table.insert(names, "Kiosk " .. kiosk.Name)
			end
		end
		table.sort(names)
		return names
	end

	local function targetOptions()
		local options = { "My Plot" }
		for _, slot in ipairs(mySlots()) do
			table.insert(options, "Slot " .. tostring(slot.n))
		end
		for _, name in ipairs(kioskNames()) do
			table.insert(options, name)
		end
		return options
	end

	local function targetPosition(label)
		if label == "My Plot" then
			return positionOf(myPlot())
		end
		local slotNumber = tonumber(label:match("^Slot (%d+)$"))
		if slotNumber then
			for _, slot in ipairs(mySlots()) do
				if slot.n == slotNumber then
					return positionOf(slot.model)
				end
			end
			return nil
		end
		local kioskName = label:match("^Kiosk (.+)$")
		if kioskName then
			return positionOf(resolve(Workspace, GameData.Workspace.Hub, GameData.Workspace.Kiosks, kioskName))
		end
		return nil
	end

	local function standPosition(position)
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return position
		end
		return position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
	end

	local function clickDestination(input, processed)
		if processed or unloaded or not movement.clickEnabled then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local char, humanoid, rootPart = getCharacter()
		local camera = Workspace.CurrentCamera
		if not char or not camera then
			return
		end
		local screen = input.UserInputType == Enum.UserInputType.Touch and Vector2.new(input.Position.X, input.Position.Y) or UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(screen.X, screen.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result then
			if os.clock() - noDestinationAt > 2 then
				noDestinationAt = os.clock()
				notify("Click Destination", "No destination under the cursor")
			end
			return
		end
		local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		showMarker(destination)
		schedule({
			owner = "ManualClick",
			priority = 100,
			target = tostring(destination),
			keepPosition = true,
			timeout = movement.timeout + 5,
			run = function(epoch)
				moveTo(destination, { epoch = epoch })
				hideMarker()
			end
		})
	end

	inputConn = UserInputService.InputBegan:Connect(clickDestination)
	table.insert(connections, inputConn)

	table.insert(connections, RunService.Heartbeat:Connect(function()
		if markerPart and markerPart.Transparency < 1 and os.clock() > markerHideAt then
			hideMarker()
		end
	end))

	table.insert(connections, player.CharacterAdded:Connect(function()
		moveEpoch = moveEpoch + 1
		controller.original = nil
		controller.humanoid = nil
		table.clear(scheduler.queue)
		markDirty()
		task.defer(function()
			if not unloaded then
				task.wait(0.5)
				applyController()
			end
		end)
	end))

	local function isOn(name)
		return enabled[name] == true
	end

	local function dataNumber(key)
		local data = currentData()
		return data and tonumber(data[key]) or 0
	end

	local function upgradeCostOf(name, data)
		local config = live.Config
		local entry = config and config.Upgrades and config.Upgrades[name]
		if not entry or type(entry.cost) ~= "function" then
			return nil, nil
		end
		local level = tonumber(data[name]) or 0
		local maxLevel = tonumber(entry.max) or math.huge
		if level >= maxLevel then
			return nil, level
		end
		local ok, cost = pcall(entry.cost, level, data)
		return ok and tonumber(cost) or nil, level
	end

	local function nextUpgradeName(data)
		local names = GameData.Upgrades.Names
		if state.upgradeChoice ~= "All" then
			names = { state.upgradeChoice }
		end
		local bestName, bestCost = nil, nil
		for _, name in ipairs(names) do
			local cost = upgradeCostOf(name, data)
			if cost and cost <= numberOf(data.Cash) and (not bestCost or cost < bestCost) then
				bestName, bestCost = name, cost
			end
		end
		return bestName
	end

	local function rebirthReady(data)
		local config = live.Config
		if not config or type(config.zoneCap) ~= "function" or type(config.rebirthCost) ~= "function" then
			return false
		end
		local rebirth = tonumber(data.Rebirth) or 0
		if rebirth >= GameData.Formulas.maxRebirth() then
			return false
		end
		local okCap, cap = pcall(config.zoneCap, rebirth)
		local okCost, cost = pcall(config.rebirthCost, rebirth)
		if not okCap or not okCost then
			return false
		end
		return numberOf(data.ZoneBest) >= cap * 0.9985 and numberOf(data.Cash) >= cost
	end

	local function stepFreeClaims()
		local data = currentData()
		if not data or teaching(data) then
			return false
		end
		local now = math.floor(serverNow())
		local okTz, dailyTz = liveCall("Daily", "tzOf", data, deviceOffset())
		local okState, _, ready = liveCall("Daily", "state", data, now, okTz and dailyTz or deviceOffset())
		if okState and ready == true then
			send("daily")
		end
		local okNow, adventNow = liveCall("Advent", "now")
		local okAdventTz, adventTz = liveCall("Advent", "tzOf", data, deviceOffset())
		if okNow then
			for day = 1, #GameData.Advent.Gold do
				local okDay, result = liveCall("Advent", "state", data, day, adventNow, okAdventTz and adventTz or deviceOffset())
				if okDay and result == "ready" then
					send("advent")
					break
				end
			end
		end
		local okReady, readyList = liveCall("PlayGifts", "ready", data, tonumber(player:GetAttribute("GiftGot")) or 0)
		if okReady and type(readyList) == "table" and #readyList > 0 then
			send("playGift", "all")
		end
		local presents = live.Presents
		if presents and type(presents.TRACK) == "table" and type(presents.claimable) == "function" then
			local ids = {}
			for id in pairs(presents.TRACK) do
				table.insert(ids, id)
			end
			table.sort(ids, function(first, second)
				return tostring(first) < tostring(second)
			end)
			for _, id in ipairs(ids) do
				local okClaim, claimable = pcall(presents.claimable, data, id, serverNow())
				if okClaim and claimable == true then
					send("xmasClaim", id)
					break
				end
			end
		end
		return true
	end

	local function stepDailyQuests()
		local data = currentData()
		local quests = live.Quests
		if not data or not quests or type(quests.canClaim) ~= "function" then
			return false
		end
		local board = data.DailyQuest
		if type(board) ~= "table" or type(board.Ids) ~= "table" or board.V ~= quests.V then
			return false
		end
		for index = 1, tonumber(quests.SLOTS) or #board.Ids do
			local okClaim, claimable = pcall(quests.canClaim, board, index)
			if okClaim and claimable == true then
				send("dailyQuest", { cmd = "claim", i = index, on = board.On, id = board.Ids[index] })
				return true
			end
		end
		return false
	end

	local function stepHatch()
		local data = currentData()
		if data and teaching(data) then
			return false
		end
		local now = serverNow()
		for _, slot in ipairs(mySlots()) do
			local readyAt = tonumber(slot.model:GetAttribute("ReadyAt"))
			if readyAt and readyAt <= now and slot.model:GetAttribute("State") ~= "empty" then
				if send("hatch", slot.n) then
					return true
				end
			end
		end
		return false
	end

	local function stepEquipBest()
		local data = currentData()
		if data and not teaching(data) then
			return send("equipBest")
		end
		return false
	end

	local function stepIndexClaim()
		local data = currentData()
		if data and not teaching(data) then
			return send("indexClaim", "all")
		end
		return false
	end

	local function stepUpgrade()
		local data = currentData()
		if not data or teaching(data) then
			return false
		end
		local name = nextUpgradeName(data)
		if name then
			return send("upgrade", name)
		end
		return false
	end

	local function stepBench()
		local data = currentData()
		local config = live.Config
		if not data or teaching(data) or not config or type(config.Benches) ~= "table" then
			return false
		end
		local level = tonumber(data.Bench) or 0
		local nextBench = config.Benches[level + 1]
		if not nextBench then
			return false
		end
		if type(config.barLocked) == "function" then
			local okLock, locked = pcall(config.barLocked, data, level + 1)
			if okLock and locked then
				return false
			end
		end
		if numberOf(data.Cash) >= numberOf(nextBench.cost) then
			return send("upgrade", GameData.Upgrades.Bench)
		end
		return false
	end

	local function stepRebirth()
		local data = currentData()
		if data and not teaching(data) and rebirthReady(data) then
			return send("rebirth")
		end
		return false
	end

	local function stepAutoSell()
		local data = currentData()
		if not data or tonumber(data.AutoTossPass) ~= 1 then
			return false
		end
		local order = state.minRarity and GameData.PetRarityIndex[state.minRarity]
		if not order then
			return false
		end
		return send("autoSell", math.max(0, math.min(order - 1, GameData.AutoSellMax)))
	end

	local function applyPassToggle(action, key, desired)
		local data = currentData()
		if not data or tonumber(data.AutoTossPass) ~= 1 then
			notify("Pass Required", "Auto toss pass not detected in your data")
			return false
		end
		return send(action, desired)
	end

	local function manualOn(name)
		return enabled[name] == true
	end

	local masterSteps = {
		{ key = "FreeClaims", run = stepFreeClaims, single = false },
		{ key = "DailyQuests", run = stepDailyQuests, single = false },
		{ key = "Hatch", run = stepHatch, single = false },
		{ key = "EquipBest", run = stepEquipBest, single = false },
		{ key = "IndexClaim", run = stepIndexClaim, single = false },
		{ key = "Upgrade", run = stepUpgrade, single = true },
		{ key = "Bench", run = stepBench, single = true },
		{ key = "Rebirth", run = stepRebirth, single = true }
	}

	local function masterStep()
		local spent = false
		for _, step in ipairs(masterSteps) do
			if not manualOn(step.key) then
				if step.single then
					if not spent then
						if step.key ~= "Rebirth" or state.masterRebirth then
							if step.run() then
								spent = true
							end
						end
					end
				else
					step.run()
				end
			end
		end
	end

	local function intervalFor(floor)
		return function()
			return math.max(state.delay, floor) + math.random() * 0.1
		end
	end

	local function setAutoPerfect(value)
		local gameState = client.State
		if not gameState then
			return
		end
		if value then
			if state.previousAutoPerfect == nil then
				state.previousAutoPerfect = gameState.autoPerfect == true
			end
			gameState.autoPerfect = true
		elseif state.previousAutoPerfect ~= nil then
			gameState.autoPerfect = state.previousAutoPerfect
			state.previousAutoPerfect = nil
		end
	end

	local function nearPad()
		local _, _, rootPart = getCharacter()
		if not rootPart or not state.tossSpot then
			return false
		end
		return flatDistance(rootPart.Position, state.tossSpot) <= math.max(movement.arrival, 6) and math.abs(rootPart.Position.Y - state.tossSpot.Y) < 8
	end

	local function goToPad()
		local spot = state.tossSpot
		if not spot then
			return false
		end
		if nearPad() then
			return true
		end
		local finished = false
		schedule({
			owner = "TossPad",
			priority = 80,
			target = "pad",
			keepPosition = true,
			timeout = movement.timeout + 5,
			run = function(epoch)
				moveTo(spot, { epoch = epoch })
				finished = true
			end
		})
		local startedAt = os.clock()
		while not unloaded and not finished and os.clock() - startedAt < movement.timeout + 8 do
			task.wait(0.1)
		end
		return finished and nearPad()
	end

	local function clearDirection(rootPart, char)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, Workspace:FindFirstChild(GameData.Workspace.TossFx) }
		local base = Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z)
		base = base.Magnitude > 0.01 and base.Unit or Vector3.new(0, 0, -1)
		local bestDirection, bestDistance = base, -1
		for step = 0, GameData.TossFarm.ClearSteps - 1 do
			local angle = math.ceil(step / 2) * (step % 2 == 0 and -1 or 1) * math.pi / 4
			local direction = CFrame.Angles(0, angle, 0) * base
			local result = Workspace:Raycast(rootPart.Position + Vector3.new(0, 2, 0), direction * GameData.TossFarm.ClearScan + Vector3.new(0, 10, 0), params)
			local distance = result and result.Distance or 999
			if distance >= GameData.TossFarm.ClearScan then
				return direction
			end
			if distance > bestDistance then
				bestDirection, bestDistance = direction, distance
			end
		end
		return bestDirection
	end

	local function waitGrounded(humanoid)
		local startedAt = os.clock()
		while not unloaded and os.clock() - startedAt < GameData.TossFarm.GroundWait do
			if humanoid.FloorMaterial ~= Enum.Material.Air then
				return true
			end
			task.wait(0.05)
		end
		return humanoid.FloorMaterial ~= Enum.Material.Air
	end

	local function aimMeter()
		local meter = client.ThrowMeter
		local openedAt = nil
		local waitStart = os.clock()
		while not unloaded and (enabled.TossFarm or state.manualShot) and os.clock() - waitStart < GameData.TossFarm.MeterOpenWait do
			if meter.isOpen() then
				openedAt = os.clock()
				break
			end
			task.wait()
		end
		if not openedAt then
			return false
		end
		local config = live.Config
		while not unloaded and (enabled.TossFarm or state.manualShot) and meter.isOpen() and os.clock() - openedAt < 8 do
			local elapsed = os.clock() - openedAt
			if elapsed > GameData.TossFarm.MeterDead then
				local value = 1
				if config and type(config.meterAt) == "function" then
					local okMeter, result = pcall(config.meterAt, elapsed)
					value = okMeter and tonumber(result) or 0
				end
				if value >= state.aimThreshold then
					meter.stopNow()
					return true
				end
			end
			task.wait()
		end
		return not meter.isOpen()
	end

	local function waitRunEnd()
		local gameState = client.State
		local startedAt = os.clock()
		while not unloaded and os.clock() - startedAt < GameData.TossFarm.RunWait do
			if not (gameState.tossing() or player:GetAttribute("Tossing") == true) then
				return true
			end
			task.wait(0.2)
		end
		return false
	end

	local function tossStep()
		if not (client.Toss and client.ThrowMeter and client.State) then
			state.tossStatus = "Game toss modules not found"
			notifyOnce("tossModules", "Auto Toss Farm", "Game toss modules not found")
			return
		end
		local data = currentData()
		if data and teaching(data) then
			state.tossStatus = "Tutorial active"
			return
		end
		if client.State.tossing() or player:GetAttribute("Tossing") == true then
			state.tossStatus = "Waiting for current toss"
			return
		end
		local char, humanoid, rootPart = getCharacter()
		if not char then
			state.tossStatus = "Waiting for character"
			return
		end
		if state.stayOnPad and not nearPad() then
			state.tossStatus = "Moving to pad"
			goToPad()
			char, humanoid, rootPart = getCharacter()
			if not char then
				return
			end
		end
		waitGrounded(humanoid)
		if not client.Toss.canStart() then
			state.tossStatus = "Cannot start a toss yet"
			return
		end
		if state.faceClear then
			local direction = clearDirection(rootPart, char)
			rootPart.CFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + direction)
		end
		state.tossStatus = "Aiming"
		local started = client.Toss.begin(state.bypassBag)
		if not started then
			state.tossStatus = "Toss did not start"
			return
		end
		if not aimMeter() then
			state.tossStatus = "Meter did not open"
			return
		end
		state.tossStatus = "Shooting"
		if waitRunEnd() then
			state.tossCount = state.tossCount + 1
			state.tossStatus = "Done"
		else
			state.tossStatus = "Toss timed out"
		end
	end

	local function stepAutoToss()
		tossStep()
	end

	local loopSpecs = {
		FreeClaims = { floor = 2, step = stepFreeClaims },
		DailyQuests = { floor = 1, step = stepDailyQuests },
		Hatch = { floor = 0.5, step = stepHatch },
		EquipBest = { floor = 5, step = stepEquipBest },
		IndexClaim = { floor = 2, step = stepIndexClaim },
		Upgrade = { floor = 1, step = stepUpgrade },
		Bench = { floor = 1, step = stepBench },
		Rebirth = { floor = 2, step = stepRebirth },
		AutoSell = { floor = 5, step = stepAutoSell },
		Master = { floor = 1, step = masterStep },
		TossFarm = { floor = 0.3, step = stepAutoToss }
	}

	local function setAutomation(name, value)
		enabled[name] = value and true or false
		if name == "TossFarm" then
			setAutoPerfect(value and true or false)
		end
		local spec = loopSpecs[name]
		local intervalFn = intervalFor(spec.floor)
		if name == "TossFarm" then
			intervalFn = function()
				return math.max(state.tossDelay, spec.floor)
			end
		end
		setLoop(name, function()
			return enabled[name] == true
		end, intervalFn, spec.step)
	end

	local function debounced(name, action)
		return function()
			if buttonBusy[name] then
				return
			end
			buttonBusy[name] = true
			task.spawn(function()
				pcall(action)
				task.wait(0.6)
				buttonBusy[name] = false
			end)
		end
	end

	local function confirm(title, message, action)
		local payload = {
			Title = title,
			Message = message,
			ConfirmText = "Confirm",
			CancelText = "Cancel",
			OnConfirm = function()
				task.spawn(action)
			end,
			OnCancel = function() end
		}
		local ok = pcall(function()
			Window:ConfirmationAction(payload)
		end)
		if not ok then
			pcall(function()
				Gui:ConfirmationAction(payload)
			end)
		end
	end

	local function section(tab, name, description)
		local ok = pcall(function()
			tab:CreateSection(name)
		end)
		if not ok then
			pcall(function()
				tab:CreateSection({ Name = name, Description = description, Expanded = true })
			end)
		end
	end

	local function paragraph(tab, title, description)
		local first, _, third, fourth = tab:CreateParagraph({ Title = title, Content = "No data", Description = description })
		local handle = { label = nil, controller = nil }
		if typeof(third) == "Instance" then
			handle.label = third
		end
		if type(fourth) == "table" then
			handle.controller = fourth
		elseif type(first) == "table" then
			handle.controller = first
		end
		return handle
	end

	local function setParagraph(target, text)
		if not target then
			return
		end
		if target.label and target.label.Parent then
			target.label.Text = text
			return
		end
		local controllerObject = target.controller
		if controllerObject then
			if controllerObject.SetContent then
				pcall(controllerObject.SetContent, controllerObject, text)
			elseif controllerObject.Set then
				pcall(controllerObject.Set, controllerObject, nil, text)
			end
		end
	end

	local statisticsTab = Window:CreateTab("Statistics", 4483362458)
	local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
	local rewardsTab = Window:CreateTab("Rewards", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	local leaderParagraph = paragraph(statisticsTab, "Leaderstats", "Live leaderstats values")
	local attributeParagraph = paragraph(statisticsTab, "Player Attributes", "Live player attributes")

	local function addToggle(tab, name, title, description, callback)
		toggles[name] = tab:CreateToggle({ Name = title, Description = description, Flag = "TEG_" .. name, CurrentValue = false, Callback = callback })
	end

	local function addAutomation(tab, name, title, description)
		addToggle(tab, name, title, description, function(value)
			setAutomation(name, value)
		end)
	end

	section(progressTab, "Master", "Combined progression")
	addToggle(progressTab, "Master", "Auto Progress", "Runs claims, hatching, equip best, index, one upgrade or rebirth per tick. Skips any step whose own toggle is on", function(value)
		setAutomation("Master", value)
	end)
	progressTab:CreateToggle({ Name = "Master Includes Rebirth", Description = "Lets Auto Progress also rebirth when the zone ceiling is reached", Flag = "TEG_MasterRebirth", CurrentValue = false, Callback = function(value)
		state.masterRebirth = value and true or false
	end })
	progressTab:CreateSlider({ Name = "Loop Delay", Description = "Minimum delay between automation steps", Range = { 0.5, 10 }, Increment = 0.5, CurrentValue = 1, Suffix = "s", Flag = "TEG_Delay", Callback = function(value)
		state.delay = value
	end })
	section(progressTab, "Upgrades", "Cash spending")
	local upgradeOptions = { "All" }
	for _, name in ipairs(GameData.Upgrades.Names) do
		table.insert(upgradeOptions, name)
	end
	progressTab:CreateDropdown({ Name = "Upgrade Choice", Description = "Which upgrade Auto Upgrade buys. All buys the cheapest affordable", Options = upgradeOptions, CurrentOption = "All", Flag = "TEG_UpgradeChoice", Callback = function(option)
		state.upgradeChoice = option
	end })
	addAutomation(progressTab, "Upgrade", "Auto Upgrade", "Buys one affordable upgrade per tick using the game's own cost formula")
	addAutomation(progressTab, "Bench", "Auto Bench Upgrade", "Buys the next bench bar when unlocked and affordable")
	section(progressTab, "Rebirth", "Zone progression")
	addAutomation(progressTab, "Rebirth", "Auto Rebirth", "Rebirths when the zone ceiling is reached and the cost is affordable")
	progressTab:CreateButton({ Name = "Rebirth Now", Description = "Sends one rebirth request after confirmation", Interact = "Rebirth", Callback = debounced("rebirthNow", function()
		local data = currentData()
		if not data then
			notify("Rebirth", "No data")
			return
		end
		if not rebirthReady(data) then
			notify("Rebirth", "Not ready yet")
			return
		end
		confirm("Rebirth", "Rebirth now? Your zone progress resets.", function()
			send("rebirth")
		end)
	end) })
	local goalParagraph = paragraph(progressTab, "Next Goal", "Computed from game formulas")

	section(rewardsTab, "Claims", "Free rewards and passes")
	addAutomation(rewardsTab, "FreeClaims", "Auto Free Claims", "Claims daily, advent, playtime gifts and Xmas presents when ready")
	addAutomation(rewardsTab, "DailyQuests", "Auto Daily Quests", "Claims finished daily quests")
	addAutomation(rewardsTab, "Hatch", "Auto Hatch", "Hatches eggs in your pen when their timer is done")
	addAutomation(rewardsTab, "EquipBest", "Auto Equip Best", "Equips your best pets")
	addAutomation(rewardsTab, "IndexClaim", "Auto Index Claim", "Claims all index rewards")
	section(rewardsTab, "Pass Features", "Needs the auto toss pass")
	rewardsTab:CreateToggle({ Name = "Auto Toss", Description = "Asks the server to toss for you. Requires the auto toss pass", Flag = "TEG_AutoToss", CurrentValue = false, Callback = function(value)
		state.desiredAutoToss = value and true or false
		if value then
			applyPassToggle("autoToss", "AutoToss", true)
		else
			send("autoToss", false)
		end
	end })
	rewardsTab:CreateToggle({ Name = "Auto Lucky", Description = "Asks the server to use lucky throws automatically. Requires the auto toss pass", Flag = "TEG_AutoLucky", CurrentValue = false, Callback = function(value)
		state.desiredAutoLucky = value and true or false
		if value then
			applyPassToggle("autoLucky", "AutoLucky", true)
		else
			send("autoLucky", false)
		end
	end })
	local rarityOptions = {}
	for _, name in ipairs(GameData.Config.PetRarities) do
		table.insert(rarityOptions, name)
	end
	rewardsTab:CreateDropdown({ Name = "Minimum Rarity", Description = "Auto Sell keeps pets at or above this rarity. Common sells nothing", Options = rarityOptions, CurrentOption = GameData.Config.PetRarities[1], Flag = "TEG_MinRarity", Callback = function(option)
		state.minRarity = option
	end })
	addAutomation(rewardsTab, "AutoSell", "Auto Sell", "Sets the server auto sell threshold from Minimum Rarity. Requires the auto toss pass")
	section(rewardsTab, "Actions", "One time requests")
	rewardsTab:CreateButton({ Name = "Claim Offline Reward", Description = "Sends the offline claim request", Interact = "Claim", Callback = debounced("offlineClaim", function()
		send("offline", "claim")
	end) })
	rewardsTab:CreateButton({ Name = "Stop Benching", Description = "Tells the server you stopped benching", Interact = "Stop", Callback = debounced("stopBench", function()
		if actRemote then
			fire(actRemote, "bench", false)
		end
	end) })
	rewardsTab:CreateButton({ Name = "Unlock Next", Description = "Sends the unlock request after confirmation", Interact = "Unlock", Callback = debounced("unlock", function()
		confirm("Unlock", "Send the unlock request? It may spend cash.", function()
			send("unlock")
		end)
	end) })

	section(teleportTab, "Movement", "How every movement is performed")
	teleportTab:CreateDropdown({ Name = "Movement Method", Description = "Teleport jumps, Tween glides, Click To Move walks", Options = { "Teleport", "Tween", "Click To Move" }, CurrentOption = "Teleport", Flag = "TEG_MoveMethod", Callback = function(option)
		movement.method = option
	end })
	teleportTab:CreateToggle({ Name = "Click Destination", Description = "Click or tap the world to move there", Flag = "TEG_ClickDestination", CurrentValue = false, Callback = function(value)
		movement.clickEnabled = value and true or false
	end })
	teleportTab:CreateToggle({ Name = "Show Destination Marker", Description = "Shows a marker at the click destination", Flag = "TEG_ShowMarker", CurrentValue = true, Callback = function(value)
		movement.marker = value and true or false
		if not value then
			hideMarker()
		end
	end })
	teleportTab:CreateToggle({ Name = "Use Pathfinding", Description = "Click To Move follows computed paths around obstacles", Flag = "TEG_UsePathfinding", CurrentValue = true, Callback = function(value)
		movement.pathfinding = value and true or false
	end })
	teleportTab:CreateSlider({ Name = "Tween Speed", Description = "Studs per second while tweening", Range = { 16, 300 }, Increment = 2, CurrentValue = 80, Flag = "TEG_TweenSpeed", Callback = function(value)
		movement.tweenSpeed = value
	end })
	teleportTab:CreateSlider({ Name = "Arrival Distance", Description = "How close counts as arrived", Range = { 1, 20 }, Increment = 1, CurrentValue = 4, Flag = "TEG_ArrivalDistance", Callback = function(value)
		movement.arrival = value
	end })
	teleportTab:CreateSlider({ Name = "Move Timeout", Description = "Seconds before a movement gives up", Range = { 3, 60 }, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = "TEG_MoveTimeout", Callback = function(value)
		movement.timeout = value
	end })
	section(teleportTab, "Destinations", "Fixed places")
	local targetDropdown = teleportTab:CreateDropdown({ Name = "Destination", Description = "Plot, egg slot or hub kiosk", Options = { "My Plot" }, CurrentOption = "My Plot", Flag = "TEG_Destination", Callback = function(option)
		state.moveTarget = option
	end })
	teleportTab:CreateButton({ Name = "Refresh Destinations", Description = "Reloads plot, slot and kiosk targets", Interact = "Refresh", Callback = debounced("refreshTargets", function()
		local options = targetOptions()
		targetDropdown:Refresh(options, true)
		notify("Destinations", tostring(#options) .. " found")
	end) })
	teleportTab:CreateButton({ Name = "Move To Selected", Description = "Moves to the selected destination using the chosen method", Interact = "Move", Callback = debounced("moveSelected", function()
		local label = state.moveTarget
		local position = label and targetPosition(label)
		if not position then
			notify("Move", "Destination not found")
			return
		end
		local destination = standPosition(position)
		showMarker(destination)
		schedule({
			owner = "MoveSelected",
			priority = 50,
			target = label,
			keepPosition = true,
			timeout = movement.timeout + 5,
			run = function(epoch)
				moveTo(destination, { epoch = epoch })
				hideMarker()
			end
		})
	end) })
	teleportTab:CreateButton({ Name = "Cancel Movement", Description = "Stops the current movement and clears queued ones", Interact = "Cancel", Callback = function()
		cancelMovement()
	end })
	teleportTab:CreateButton({ Name = "Go Home", Description = "Uses the game's own home request", Interact = "Go", Callback = debounced("goHome", function()
		send("home")
	end) })

	local shootingTab = Window:CreateTab("Shooting", 4483362458)
	section(shootingTab, "Auto Shooting Farm", "Teleports to the pad, aims and shoots")
	addAutomation(shootingTab, "TossFarm", "Auto Shooting Farm", "Moves to the shooting pad, aims the meter at its peak and shoots again and again")
	shootingTab:CreateToggle({ Name = "Stay On Pad", Description = "Moves back to the pad before every shot", Flag = "TEG_StayOnPad", CurrentValue = true, Callback = function(value)
		state.stayOnPad = value and true or false
	end })
	shootingTab:CreateToggle({ Name = "Face Clear Direction", Description = "Turns your character toward open space before shooting", Flag = "TEG_FaceClear", CurrentValue = true, Callback = function(value)
		state.faceClear = value and true or false
	end })
	shootingTab:CreateToggle({ Name = "Shoot When Bag Full", Description = "Skips the full bag prompt and shoots anyway", Flag = "TEG_BypassBag", CurrentValue = false, Callback = function(value)
		state.bypassBag = value and true or false
	end })
	shootingTab:CreateSlider({ Name = "Aim Threshold", Description = "Meter level where the shot is released", Range = { 0.75, 1 }, Increment = 0.005, CurrentValue = 0.985, Flag = "TEG_AimThreshold", Callback = function(value)
		state.aimThreshold = value
	end })
	shootingTab:CreateSlider({ Name = "Shot Delay", Description = "Delay between shooting attempts", Range = { 0.3, 5 }, Increment = 0.1, CurrentValue = 0.6, Suffix = "s", Flag = "TEG_ShotDelay", Callback = function(value)
		state.tossDelay = value
	end })
	section(shootingTab, "Pad", "Where shooting happens")
	shootingTab:CreateButton({ Name = "Set Pad To My Position", Description = "Saves your current position as the shooting pad", Interact = "Save", Callback = debounced("setPad", function()
		local _, _, rootPart = getCharacter()
		if rootPart then
			state.tossSpot = rootPart.Position
			notify("Shooting Pad", "Saved your position")
		end
	end) })
	shootingTab:CreateButton({ Name = "Teleport To Pad", Description = "Moves to the shooting pad using the chosen movement method", Interact = "Go", Callback = debounced("goPad", function()
		task.spawn(goToPad)
	end) })
	shootingTab:CreateButton({ Name = "Shoot Once", Description = "Aims and shoots a single time", Interact = "Shoot", Callback = debounced("shootOnce", function()
		state.manualShot = true
		pcall(tossStep)
		state.manualShot = false
	end) })
	local shootingStatus = paragraph(shootingTab, "Shooting Status", "Live shooting state")

	local statusParagraph = paragraph(utilsTab, "Automation Status", "Running automations and movement")
	utilsTab:CreateToggle({ Name = "Anti AFK", Description = "Prevents the Roblox idle kick", Flag = "TEG_AntiAfk", CurrentValue = false, Callback = function(value)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if value and not unloaded then
			idleConn = player.Idled:Connect(function()
				pcall(function()
					local virtualUser = game:GetService("VirtualUser")
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end)
		end
	end })
	utilsTab:CreateButton({ Name = "Stop All Automation", Description = "Turns every automation off and cancels movement", Interact = "Stop", Callback = function()
		for name, toggle in pairs(toggles) do
			pcall(function()
				toggle.Set(false)
			end)
			enabled[name] = false
			generation[name] = (generation[name] or 0) + 1
		end
		setAutoPerfect(false)
		cancelMovement()
		notify("Automation", "All automation stopped")
	end })

	section(experimentalTab, "Codes", "Server validated")
	experimentalTab:CreateInput({ Name = "Code", Description = "Type a code, then press Redeem", PlaceholderText = "Code", CurrentValue = "", RemoveTextAfterFocusLost = false, Callback = function(text)
		state.code = tostring(text or "")
	end })
	experimentalTab:CreateButton({ Name = "Redeem Code", Description = "The server decides whether the code is valid", Interact = "Redeem", Callback = debounced("redeem", function()
		if state.code ~= "" then
			send("code", state.code)
		else
			notify("Code", "Type a code first")
		end
	end) })
	section(experimentalTab, "Unverified", "Needs more data")
	for _, spec in ipairs({
		{ "Collect All", "Collect request", "collectAll" },
		{ "Sell Many", "Bulk sell request", "sellMany" },
		{ "Grow All", "Grow request", "growAll" },
		{ "Manual Toss", "Throw request", "throw" }
	}) do
		experimentalTab:CreateButton({ Name = spec[1], Description = spec[2] .. ". Unverified: needs more data", Interact = "Info", Callback = debounced("info" .. spec[3], function()
			send(spec[3])
		end) })
	end

	local function formatValue(value)
		local kind = typeof(value)
		if kind == "number" then
			return commas(value)
		end
		if kind == "table" or kind == "Instance" then
			return kind
		end
		return tostring(value)
	end

	local function sortedText(entries)
		local names = {}
		for name in pairs(entries) do
			table.insert(names, name)
		end
		table.sort(names)
		local output = {}
		for _, name in ipairs(names) do
			table.insert(output, name .. ": " .. entries[name])
		end
		return #output > 0 and table.concat(output, "\n") or "No data"
	end

	local function clearStatsConnections()
		for _, connection in ipairs(statsConnections) do
			connection:Disconnect()
		end
		table.clear(statsConnections)
	end

	local function watchLeaderstats(folder)
		clearStatsConnections()
		local function watch(stat)
			if stat:IsA("ValueBase") then
				table.insert(statsConnections, stat.Changed:Connect(markDirty))
			end
		end
		for _, stat in ipairs(folder:GetChildren()) do
			watch(stat)
		end
		table.insert(statsConnections, folder.ChildAdded:Connect(function(stat)
			watch(stat)
			markDirty()
		end))
		table.insert(statsConnections, folder.ChildRemoved:Connect(markDirty))
		markDirty()
	end

	table.insert(connections, player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			watchLeaderstats(child)
		end
	end))
	table.insert(connections, player.AttributeChanged:Connect(markDirty))
	task.spawn(function()
		local folder = player:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			watchLeaderstats(folder)
		end
	end)

	local function refreshStatistics()
		if not statsDirty then
			return
		end
		statsDirty = false
		local stats = {}
		local folder = player:FindFirstChild("leaderstats")
		if folder then
			for _, stat in ipairs(folder:GetChildren()) do
				if stat:IsA("ValueBase") then
					stats[stat.Name] = formatValue(stat.Value)
				end
			end
		end
		local attributes = {}
		for name, value in pairs(player:GetAttributes()) do
			attributes[name] = formatValue(value)
		end
		setParagraph(leaderParagraph, sortedText(stats))
		setParagraph(attributeParagraph, sortedText(attributes))
	end

	local function goalLine(label, current, required)
		return label .. ": " .. commas(current) .. " / " .. commas(required) .. " (remaining " .. commas(math.max(0, required - current)) .. ")"
	end

	local function refreshPanels()
		local data = currentData()
		local lines = {}
		if data then
			local cash = numberOf(data.Cash)
			local rebirth = tonumber(data.Rebirth) or 0
			local maxRebirth = GameData.Formulas.maxRebirth()
			if rebirth < maxRebirth then
				local cap = GameData.Formulas.zoneCap(rebirth)
				local config = live.Config
				if config and type(config.zoneCap) == "function" then
					local okCap, liveCap = pcall(config.zoneCap, rebirth)
					cap = okCap and tonumber(liveCap) or cap
				end
				table.insert(lines, goalLine("Zone ceiling for rebirth " .. (rebirth + 1), numberOf(data.ZoneBest), cap))
				if config and type(config.rebirthCost) == "function" then
					local okCost, cost = pcall(config.rebirthCost, rebirth)
					if okCost and tonumber(cost) then
						table.insert(lines, goalLine("Rebirth cost", cash, tonumber(cost)))
					end
				end
			else
				table.insert(lines, "Final zone reached")
			end
			for _, name in ipairs(GameData.Upgrades.Names) do
				local cost, level = upgradeCostOf(name, data)
				if cost then
					table.insert(lines, goalLine(name .. " level " .. tostring((level or 0) + 1), cash, cost))
				end
			end
			local config = live.Config
			if config and type(config.Benches) == "table" then
				local nextBench = config.Benches[(tonumber(data.Bench) or 0) + 1]
				if nextBench then
					table.insert(lines, goalLine("Bench bar " .. tostring((tonumber(data.Bench) or 0) + 1), cash, numberOf(nextBench.cost)))
				end
			end
		end
		setParagraph(goalParagraph, #lines > 0 and table.concat(lines, "\n") or "No data")
		local running = {}
		for name, value in pairs(enabled) do
			if value then
				table.insert(running, name)
			end
		end
		table.sort(running)
		local current = scheduler.current and scheduler.current.owner or "Idle"
		local spot = state.tossSpot
		setParagraph(shootingStatus, "State: " .. state.tossStatus .. "\nShots: " .. tostring(state.tossCount) .. "\nPad: " .. (spot and string.format("%.1f, %.1f, %.1f", spot.X, spot.Y, spot.Z) or "Not set"))
		setParagraph(statusParagraph, "Movement: " .. movement.method .. "\nJob: " .. current .. "\nQueued: " .. tostring(#scheduler.queue) .. "\nRunning: " .. (#running > 0 and table.concat(running, ", ") or "None"))
	end

	local function alive()
		return not unloaded
	end

	setLoop("StatisticsRefresh", alive, function()
		return 0.75
	end, refreshStatistics)
	setLoop("PanelRefresh", alive, function()
		return 1
	end, refreshPanels)

	local missingText = ""
	if #missingNames > 0 then
		missingText = ": " .. table.concat(missingNames, ", ", 1, math.min(3, #missingNames))
	end
	notify("Remote Check", tostring(found) .. " found, " .. tostring(#missingNames) .. " missing" .. missingText)

	local function unload()
		unloaded = true
		moveEpoch = moveEpoch + 1
		bumpAll()
		for name in pairs(enabled) do
			enabled[name] = false
		end
		setAutoPerfect(false)
		cancelTween()
		table.clear(scheduler.queue)
		controller.requests = {}
		applyController()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		clearStatsConnections()
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if markerPart then
			markerPart:Destroy()
			markerPart = nil
		end
	end

	return {
		Tabs = { statisticsTab, shootingTab, progressTab, rewardsTab, teleportTab, utilsTab, experimentalTab },
		Unload = unload
	}
end

return Framework