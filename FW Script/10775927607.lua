local Framework = {}

function Framework.AddScript(Window, Gui)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local GameData = {}

GameData.STUDS_PER_METER = 4
GameData.WALK_SPEED = 40
GameData.INTRO_CUTSCENE = true
GameData.INTRO_THROWER = 98595501
GameData.TREADMILL_TICK = 0.5
GameData.TREADMILL_POWER = 10
GameData.BEGINNER_BOOST = 3
GameData.WORLD1_BOOST = 2
GameData.TRAINING_BONUS_FIRST = 3
GameData.TRAINING_BONUS_MOST = 2
GameData.TRAINING_BONUS_LIFE = 3
GameData.BIT_SPAN = 50
GameData.FRIEND_BOOST = 0.1
GameData.GROUP_BOOST = 0.1
GameData.POTION_SECONDS = 300
GameData.EVENT_EVERY = 1200
GameData.EVENT_ROLL = 6
GameData.EVENT_SECONDS = 300
GameData.STARTER_ROUND = 600
GameData.DAILY_V2 = true
GameData.MAX_EQUIPPED_PETS = 3
GameData.MAX_PETS = 150
GameData.EXTRA_EQUIPS = 3
GameData.EXTRA_STORAGE = 100
GameData.HATCH_RANGE = 14
GameData.HATCH_COOLDOWN = 1.5
GameData.MILESTONE_REBIRTHS = 5
GameData.MILESTONE_PET = "RebirthPhoenix"
GameData.LUCKY_RARITY = 3
GameData.FUSE_COUNT = 3
GameData.LAUNCH_ZONE_DEPTH = 16
GameData.LAUNCH_LINE_Z = 8
GameData.LAUNCH_HALF_WIDTH = 70
GameData.CHARGE_CYCLE = 1.4
GameData.THROW_WINDUP = 0.5
GameData.AUTO_GRADE = 3
GameData.MIN_THROW_METERS = 5
GameData.FIRST_THROW_WINS = 500
GameData.WINDUP_TIME = 0.55
GameData.PULL_MIN = 4
GameData.PULL_MAX = 12
GameData.RAMP_START = 10
GameData.RAMP_END = 16
GameData.RAMP_HEIGHT = 4
GameData.BASE_METERS = 3
GameData.SKID_ALLOWANCE = 10
GameData.TRACK_WIDTH = 160
GameData.TRACK_END_METERS = 1000
GameData.WORLD_GOAL_METERS = GameData.TRACK_END_METERS
GameData.LAST_LANDING_METERS = GameData.TRACK_END_METERS - 3
GameData.LOOP_START_METERS = 5
GameData.GATE_HEIGHT = 36
GameData.GATE_BEYOND = 60
GameData.ZONE_METERS = 50
GameData.LEVEL_POWER = 20
GameData.LEVEL_GROWTH = 1.25
GameData.FIRST_REBIRTH_POWER = 2000
GameData.REBIRTH_POWER_GROWTH = 8
GameData.QUEST_REFRESH_HOURS = 12
GameData.QUEST_SPECIAL_CHANCE = 0.125
GameData.QUEST_BONUS_BASE = 100000
GameData.THROW_RELEASE = 0.87
GameData.AURA_ROLL_PRICE = 200
GameData.AURA_ROLL_COOLDOWN = 1
GameData.AURA_ANNOUNCE = 10000
GameData.TRAINING_BONUS_EVERY = { 4, 7 }
GameData.RunPlan = {RADIUS = 1.1, RELEASE = Vector3.new(1.1, 6.2, -1.3), HIT_HEIGHT = 3.2}
local function rgb(red, green, blue)
	return Color3.fromRGB(red, green, blue)
end
GameData.TREADMILLS = {
		{
			["boost"] = 1,
			["rebirths"] = 0,
			["color"] = Color3.fromRGB(90, 190, 255)
		},
		{
			["boost"] = 3,
			["rebirths"] = 1,
			["color"] = Color3.fromRGB(90, 220, 110)
		},
		{
			["boost"] = 10,
			["rebirths"] = 2,
			["color"] = Color3.fromRGB(255, 205, 60)
		},
		{
			["boost"] = 25,
			["rebirths"] = 3,
			["color"] = Color3.fromRGB(255, 150, 50)
		},
		{
			["boost"] = 60,
			["rebirths"] = 4,
			["color"] = Color3.fromRGB(255, 80, 80)
		},
		{
			["boost"] = 100,
			["rebirths"] = 0,
			["robux"] = 99,
			["pass"] = 2079746457,
			["theme"] = "gold",
			["name"] = "Golden Training",
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["boost"] = 250,
			["rebirths"] = 0,
			["robux"] = 249,
			["pass"] = 2078786431,
			["theme"] = "cosmic",
			["name"] = "Cosmic Training",
			["color"] = Color3.fromRGB(150, 110, 255)
		},
		{
			["boost"] = 1000,
			["rebirths"] = 0,
			["robux"] = 599,
			["pass"] = 2078360441,
			["theme"] = "hacker",
			["name"] = "Hacker Training",
			["color"] = Color3.fromRGB(60, 215, 110)
		},
		{
			["boost"] = 150,
			["rebirths"] = 0,
			["world"] = 2,
			["color"] = Color3.fromRGB(255, 214, 120)
		},
		{
			["boost"] = 400,
			["rebirths"] = 6,
			["world"] = 2,
			["color"] = Color3.fromRGB(90, 200, 230)
		},
		{
			["boost"] = 1000,
			["rebirths"] = 7,
			["world"] = 2,
			["color"] = Color3.fromRGB(120, 120, 140)
		},
		{
			["boost"] = 2500,
			["rebirths"] = 8,
			["world"] = 2,
			["color"] = Color3.fromRGB(170, 120, 80)
		},
		{
			["boost"] = 6000,
			["rebirths"] = 9,
			["world"] = 2,
			["color"] = Color3.fromRGB(255, 200, 60)
		},
		{
			["boost"] = 10000,
			["rebirths"] = 0,
			["world"] = 2,
			["robux"] = 99,
			["passOf"] = 6,
			["theme"] = "gold",
			["name"] = "Golden Training",
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["boost"] = 25000,
			["rebirths"] = 0,
			["world"] = 2,
			["robux"] = 249,
			["passOf"] = 7,
			["theme"] = "cosmic",
			["name"] = "Cosmic Training",
			["color"] = Color3.fromRGB(150, 110, 255)
		},
		{
			["boost"] = 100000,
			["rebirths"] = 0,
			["world"] = 2,
			["robux"] = 599,
			["passOf"] = 8,
			["theme"] = "hacker",
			["name"] = "Hacker Training",
			["color"] = Color3.fromRGB(60, 215, 110)
		},
		{
			["boost"] = 15000,
			["rebirths"] = 0,
			["world"] = 3,
			["color"] = Color3.fromRGB(190, 220, 110)
		},
		{
			["boost"] = 40000,
			["rebirths"] = 11,
			["world"] = 3,
			["color"] = Color3.fromRGB(190, 140, 90)
		},
		{
			["boost"] = 100000,
			["rebirths"] = 12,
			["world"] = 3,
			["color"] = Color3.fromRGB(255, 150, 60)
		},
		{
			["boost"] = 250000,
			["rebirths"] = 13,
			["world"] = 3,
			["color"] = Color3.fromRGB(170, 176, 150)
		},
		{
			["boost"] = 600000,
			["rebirths"] = 14,
			["world"] = 3,
			["color"] = Color3.fromRGB(255, 205, 60)
		},
		{
			["boost"] = 1000000,
			["rebirths"] = 0,
			["world"] = 3,
			["robux"] = 99,
			["passOf"] = 6,
			["theme"] = "gold",
			["name"] = "Golden Training",
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["boost"] = 2500000,
			["rebirths"] = 0,
			["world"] = 3,
			["robux"] = 249,
			["passOf"] = 7,
			["theme"] = "cosmic",
			["name"] = "Cosmic Training",
			["color"] = Color3.fromRGB(150, 110, 255)
		},
		{
			["boost"] = 10000000,
			["rebirths"] = 0,
			["world"] = 3,
			["robux"] = 599,
			["passOf"] = 8,
			["theme"] = "hacker",
			["name"] = "Hacker Training",
			["color"] = Color3.fromRGB(60, 215, 110)
		},
		{
			["boost"] = 1500000,
			["rebirths"] = 0,
			["world"] = 4,
			["color"] = Color3.fromRGB(240, 80, 70)
		},
		{
			["boost"] = 4000000,
			["rebirths"] = 16,
			["world"] = 4,
			["color"] = Color3.fromRGB(70, 160, 255)
		},
		{
			["boost"] = 10000000,
			["rebirths"] = 17,
			["world"] = 4,
			["color"] = Color3.fromRGB(90, 200, 110)
		},
		{
			["boost"] = 25000000,
			["rebirths"] = 18,
			["world"] = 4,
			["color"] = Color3.fromRGB(120, 210, 230)
		},
		{
			["boost"] = 60000000,
			["rebirths"] = 19,
			["world"] = 4,
			["color"] = Color3.fromRGB(255, 205, 60)
		},
		{
			["boost"] = 100000000,
			["rebirths"] = 0,
			["world"] = 4,
			["robux"] = 99,
			["passOf"] = 6,
			["theme"] = "gold",
			["name"] = "Golden Training",
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["boost"] = 250000000,
			["rebirths"] = 0,
			["world"] = 4,
			["robux"] = 249,
			["passOf"] = 7,
			["theme"] = "cosmic",
			["name"] = "Cosmic Training",
			["color"] = Color3.fromRGB(150, 110, 255)
		},
		{
			["boost"] = 1000000000,
			["rebirths"] = 0,
			["world"] = 4,
			["robux"] = 599,
			["passOf"] = 8,
			["theme"] = "hacker",
			["name"] = "Hacker Training",
			["color"] = Color3.fromRGB(60, 215, 110)
		},
		{
			["boost"] = 150000000,
			["rebirths"] = 0,
			["world"] = 5,
			["color"] = Color3.fromRGB(255, 190, 190)
		},
		{
			["boost"] = 400000000,
			["rebirths"] = 21,
			["world"] = 5,
			["color"] = Color3.fromRGB(90, 200, 140)
		},
		{
			["boost"] = 1000000000,
			["rebirths"] = 22,
			["world"] = 5,
			["color"] = Color3.fromRGB(120, 220, 255)
		},
		{
			["boost"] = 2500000000,
			["rebirths"] = 23,
			["world"] = 5,
			["color"] = Color3.fromRGB(230, 235, 245)
		},
		{
			["boost"] = 6000000000,
			["rebirths"] = 24,
			["world"] = 5,
			["color"] = Color3.fromRGB(255, 210, 80)
		},
		{
			["boost"] = 10000000000,
			["rebirths"] = 0,
			["world"] = 5,
			["robux"] = 99,
			["passOf"] = 6,
			["theme"] = "gold",
			["name"] = "Golden Training",
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["boost"] = 25000000000,
			["rebirths"] = 0,
			["world"] = 5,
			["robux"] = 249,
			["passOf"] = 7,
			["theme"] = "cosmic",
			["name"] = "Cosmic Training",
			["color"] = Color3.fromRGB(150, 110, 255)
		},
		{
			["boost"] = 100000000000,
			["rebirths"] = 0,
			["world"] = 5,
			["robux"] = 599,
			["passOf"] = 8,
			["theme"] = "hacker",
			["name"] = "Hacker Training",
			["color"] = Color3.fromRGB(60, 215, 110)
		}
	}
GameData.TRAINING_BONUSES = {
		{
			["times"] = 2,
			["weight"] = 40,
			["tier"] = "green",
			["colors"] = { Color3.fromRGB(120, 235, 90), Color3.fromRGB(40, 175, 60) }
		},
		{
			["times"] = 5,
			["weight"] = 25,
			["tier"] = "blue",
			["colors"] = { Color3.fromRGB(110, 205, 255), Color3.fromRGB(30, 120, 245) }
		},
		{
			["times"] = 10,
			["weight"] = 15,
			["tier"] = "purple",
			["colors"] = { Color3.fromRGB(200, 140, 255), Color3.fromRGB(125, 60, 230) }
		},
		{
			["times"] = 15,
			["weight"] = 9,
			["tier"] = "pink",
			["colors"] = { Color3.fromRGB(255, 150, 215), Color3.fromRGB(235, 65, 160) }
		},
		{
			["times"] = 25,
			["weight"] = 6,
			["tier"] = "orange",
			["colors"] = { Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 125, 30) }
		},
		{
			["times"] = 50,
			["weight"] = 3.5,
			["tier"] = "red",
			["product"] = "bonus50",
			["colors"] = { Color3.fromRGB(255, 120, 110), Color3.fromRGB(215, 30, 45) }
		},
		{
			["times"] = 100,
			["weight"] = 1.5,
			["tier"] = "rainbow",
			["product"] = "bonus100",
			["colors"] = {
				Color3.fromRGB(255, 70, 90),
				Color3.fromRGB(255, 160, 40),
				Color3.fromRGB(255, 230, 60),
				Color3.fromRGB(80, 220, 90),
				Color3.fromRGB(60, 180, 255),
				Color3.fromRGB(170, 90, 255)
			}
		}
	}
GameData.CARTS = {
		{
			["key"] = "Pebble",
			["name"] = "Pebble",
			["price"] = 0,
			["power"] = 1,
			["style"] = {}
		},
		{
			["key"] = "Sandstone",
			["name"] = "Sandstone",
			["price"] = 250,
			["power"] = 2,
			["style"] = {}
		},
		{
			["key"] = "CopperRock",
			["name"] = "Copper Rock",
			["price"] = 750,
			["power"] = 5,
			["style"] = {}
		},
		{
			["key"] = "IceRock",
			["name"] = "Ice Rock",
			["price"] = 2000,
			["power"] = 7,
			["style"] = {}
		},
		{
			["key"] = "LavaRock",
			["name"] = "Lava Rock",
			["price"] = 4500,
			["power"] = 10,
			["style"] = {}
		},
		{
			["key"] = "EmeraldGeode",
			["name"] = "Emerald Geode",
			["price"] = 9000,
			["power"] = 15,
			["style"] = {}
		},
		{
			["key"] = "GoldNugget",
			["name"] = "Gold Nugget",
			["price"] = 16000,
			["power"] = 20,
			["style"] = {}
		},
		{
			["key"] = "Amethyst",
			["name"] = "Amethyst",
			["price"] = 28000,
			["power"] = 30,
			["style"] = {}
		},
		{
			["key"] = "Meteorite",
			["name"] = "Meteorite",
			["price"] = 45000,
			["power"] = 40,
			["style"] = {}
		},
		{
			["key"] = "GalaxyRock",
			["name"] = "Galaxy Rock",
			["price"] = 70000,
			["power"] = 50,
			["style"] = {}
		},
		{
			["key"] = "DiamondRock",
			["name"] = "Diamond Rock",
			["price"] = 110000,
			["power"] = 65,
			["style"] = {}
		},
		{
			["key"] = "RainbowRock",
			["name"] = "Rainbow Rock",
			["price"] = 170000,
			["power"] = 80,
			["style"] = {}
		},
		{
			["key"] = "VoidRock",
			["name"] = "Void Rock",
			["price"] = 260000,
			["power"] = 100,
			["style"] = {}
		},
		{
			["key"] = "ThunderRock",
			["name"] = "Thunder Rock",
			["price"] = 0,
			["power"] = 500,
			["better"] = 1,
			["wins"] = 2,
			["pass"] = "thunderRock",
			["special"] = true,
			["style"] = {
				["size"] = 6.3,
				["sparks"] = Color3.fromRGB(255, 226, 90),
				["glow"] = Color3.fromRGB(255, 226, 90)
			}
		},
		{
			["key"] = "BeachPebble",
			["name"] = "Beach Pebble",
			["price"] = 40000,
			["power"] = 130,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "CoralRock",
			["name"] = "Coral Rock",
			["price"] = 80000,
			["power"] = 170,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "BarnacleStone",
			["name"] = "Barnacle Stone",
			["price"] = 150000,
			["power"] = 220,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "Cannonball",
			["name"] = "Cannonball",
			["price"] = 260000,
			["power"] = 280,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "AnchorStone",
			["name"] = "Anchor Stone",
			["price"] = 420000,
			["power"] = 350,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "PearlRock",
			["name"] = "Pearl Rock",
			["price"] = 650000,
			["power"] = 440,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "SeaGlass",
			["name"] = "Sea Glass",
			["price"] = 900000,
			["power"] = 540,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "DoubloonRock",
			["name"] = "Doubloon Rock",
			["price"] = 1200000,
			["power"] = 660,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "SkullStone",
			["name"] = "Skull Stone",
			["price"] = 1600000,
			["power"] = 800,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "TreasureRock",
			["name"] = "Treasure Rock",
			["price"] = 2100000,
			["power"] = 960,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "KrakenStone",
			["name"] = "Kraken Stone",
			["price"] = 2700000,
			["power"] = 1150,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "BlackPearl",
			["name"] = "Black Pearl",
			["price"] = 3400000,
			["power"] = 1400,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "CaptainsCrown",
			["name"] = "Captain\'s Crown",
			["price"] = 4200000,
			["power"] = 1700,
			["world"] = 2,
			["style"] = {}
		},
		{
			["key"] = "MossyRock",
			["name"] = "Mossy Rock",
			["price"] = 5000000,
			["power"] = 2200,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "MudStone",
			["name"] = "Mud Stone",
			["price"] = 9000000,
			["power"] = 2700,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "BambooRock",
			["name"] = "Bamboo Rock",
			["price"] = 15000000,
			["power"] = 3300,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "VineRock",
			["name"] = "Vine Rock",
			["price"] = 23000000,
			["power"] = 4000,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "CoconutRock",
			["name"] = "Coconut Rock",
			["price"] = 33000000,
			["power"] = 4900,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "JadeStone",
			["name"] = "Jade Stone",
			["price"] = 46000000,
			["power"] = 6000,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "TikiRock",
			["name"] = "Tiki Rock",
			["price"] = 62000000,
			["power"] = 7300,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "AmberRock",
			["name"] = "Amber",
			["price"] = 82000000,
			["power"] = 8800,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "OrchidStone",
			["name"] = "Orchid Stone",
			["price"] = 105000000,
			["power"] = 10500,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "TigersEye",
			["name"] = "Tiger\'s Eye",
			["price"] = 135000000,
			["power"] = 12500,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "EmeraldIdol",
			["name"] = "Emerald Idol",
			["price"] = 170000000,
			["power"] = 15000,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "SunStone",
			["name"] = "Sun Stone",
			["price"] = 215000000,
			["power"] = 18000,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "JungleCrown",
			["name"] = "Jungle Crown",
			["price"] = 270000000,
			["power"] = 22000,
			["world"] = 3,
			["style"] = {}
		},
		{
			["key"] = "ClayRock",
			["name"] = "Clay Rock",
			["price"] = 200000000,
			["power"] = 28000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "BouncyRock",
			["name"] = "Bouncy Rock",
			["price"] = 350000000,
			["power"] = 34000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "MarbleRock",
			["name"] = "Marble",
			["price"] = 600000000,
			["power"] = 42000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "BrickRock",
			["name"] = "Brick Rock",
			["price"] = 1100000000,
			["power"] = 51000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "DiceRock",
			["name"] = "Dice Rock",
			["price"] = 2200000000,
			["power"] = 62000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "YoyoStone",
			["name"] = "Yo-Yo Stone",
			["price"] = 4000000000,
			["power"] = 76000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "CrayonRock",
			["name"] = "Crayon Rock",
			["price"] = 7000000000,
			["power"] = 93000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "DuckyRock",
			["name"] = "Ducky Rock",
			["price"] = 12000000000,
			["power"] = 112000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "TeddyRock",
			["name"] = "Teddy Rock",
			["price"] = 20000000000,
			["power"] = 135000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "WindUpRock",
			["name"] = "Wind-Up Rock",
			["price"] = 34000000000,
			["power"] = 160000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "RobotRock",
			["name"] = "Robot Rock",
			["price"] = 56000000000,
			["power"] = 190000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "RocketRock",
			["name"] = "Rocket Rock",
			["price"] = 88000000000,
			["power"] = 230000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "ToyCrown",
			["name"] = "Toy Crown",
			["price"] = 130000000000,
			["power"] = 280000,
			["world"] = 4,
			["style"] = {}
		},
		{
			["key"] = "SeaStone",
			["name"] = "Sea Stone",
			["price"] = 8000000000,
			["power"] = 360000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "KelpRock",
			["name"] = "Kelp Rock",
			["price"] = 20000000000,
			["power"] = 440000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "BubbleRock",
			["name"] = "Bubble Rock",
			["price"] = 40000000000,
			["power"] = 540000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "ClamRock",
			["name"] = "Clam Rock",
			["price"] = 77000000000,
			["power"] = 660000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "UrchinRock",
			["name"] = "Urchin Rock",
			["price"] = 190000000000,
			["power"] = 800000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "MarbleChunk",
			["name"] = "Marble Chunk",
			["price"] = 350000000000,
			["power"] = 980000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "AquaCrystal",
			["name"] = "Aqua Crystal",
			["price"] = 600000000000,
			["power"] = 1200000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "GlowStone",
			["name"] = "Glow Stone",
			["price"] = 1000000000000,
			["power"] = 1450000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "RuneStone",
			["name"] = "Rune Stone",
			["price"] = 1500000000000,
			["power"] = 1750000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "TridentRock",
			["name"] = "Trident Rock",
			["price"] = 2300000000000,
			["power"] = 2100000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "AbyssStone",
			["name"] = "Abyss Stone",
			["price"] = 4000000000000,
			["power"] = 2500000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "PoseidonOrb",
			["name"] = "Poseidon\'s Orb",
			["price"] = 6300000000000,
			["power"] = 3000000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "AtlantisCrown",
			["name"] = "Atlantis Crown",
			["price"] = 9200000000000,
			["power"] = 3600000,
			["world"] = 5,
			["style"] = {}
		},
		{
			["key"] = "DiamondKing",
			["name"] = "Diamond King",
			["price"] = 0,
			["power"] = 1500,
			["better"] = 3,
			["wins"] = 3,
			["pass"] = "diamondKing",
			["special"] = true,
			["style"] = {
				["size"] = 6,
				["sparks"] = Color3.fromRGB(225, 245, 255)
			}
		},
		{
			["key"] = "BlackHole",
			["name"] = "Black Hole",
			["price"] = 0,
			["power"] = 5000,
			["better"] = 10,
			["wins"] = 5,
			["pass"] = "blackHole",
			["special"] = true,
			["style"] = {
				["size"] = 8.4,
				["sparks"] = Color3.fromRGB(255, 176, 60),
				["glow"] = Color3.fromRGB(255, 150, 40)
			}
		}
	}
GameData.PRODUCTS = {
		{
			["key"] = "power10K",
			["name"] = "Mini Pack",
			["id"] = 3730428667,
			["minutes"] = 5,
			["robux"] = 11,
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["key"] = "power100K",
			["name"] = "Medium Pack",
			["id"] = 3730428674,
			["minutes"] = 30,
			["robux"] = 39,
			["color"] = Color3.fromRGB(255, 80, 80)
		},
		{
			["key"] = "power1M",
			["name"] = "Massive Pack",
			["id"] = 3730428682,
			["minutes"] = 120,
			["robux"] = 99,
			["rainbow"] = true
		},
		{
			["key"] = "skipRebirth",
			["id"] = 3730428690,
			["robux"] = 39
		},
		{
			["key"] = "offlineX5",
			["id"] = 3730428695,
			["robux"] = 9
		},
		{
			["key"] = "bonus50",
			["name"] = "x50 Power Bonus",
			["id"] = 3733153085,
			["robux"] = 9,
			["bonusTimes"] = 50
		},
		{
			["key"] = "bonus100",
			["name"] = "x100 Power Bonus",
			["id"] = 3733153106,
			["robux"] = 29,
			["bonusTimes"] = 100
		}
	}
GameData.OFFLINE = {
		["rate"] = 0.2,
		["throwsPerMinute"] = 1,
		["maxHours"] = 24,
		["minMinutes"] = 5,
		["x5"] = 5
	}
GameData.PASSES = {
		{
			["key"] = "doubleWins",
			["name"] = "2x Wins",
			["id"] = 2079884397,
			["robux"] = 99
		},
		{
			["key"] = "autoLaunch",
			["name"] = "Auto Launch",
			["id"] = 2079422431,
			["robux"] = 19
		},
		{
			["key"] = "discoTrail",
			["name"] = "Disco Trail",
			["id"] = 2079116443,
			["robux"] = 149
		},
		{
			["key"] = "blackFridayTrail",
			["name"] = "Black Friday Trail",
			["id"] = 2078618431,
			["robux"] = 259
		},
		{
			["key"] = "hatch8",
			["name"] = "+8 Eggs",
			["id"] = 2079482430,
			["robux"] = 99
		},
		{
			["key"] = "hatch16",
			["name"] = "+16 Eggs",
			["id"] = 2079524448,
			["robux"] = 249
		},
		{
			["key"] = "equip3",
			["name"] = "+3 Pet Equips",
			["id"] = 2079056442,
			["robux"] = 199
		},
		{
			["key"] = "storage100",
			["name"] = "+100 Pet Storage",
			["id"] = 2078816438,
			["robux"] = 99
		},
		{
			["key"] = "autoRebirth",
			["name"] = "Auto Rebirth",
			["id"] = 2079698428,
			["robux"] = 59
		},
		{
			["key"] = "luckyRolls",
			["name"] = "Lucky Rolls",
			["id"] = 2080178438,
			["robux"] = 99,
			["auraLuck"] = 2
		},
		{
			["key"] = "superLuckyRolls",
			["name"] = "Super Lucky Rolls",
			["id"] = 2079008431,
			["robux"] = 299,
			["auraLuck"] = 3
		},
		{
			["key"] = "thunderRock",
			["name"] = "Thunder Rock",
			["id"] = 2079374439,
			["robux"] = 199
		},
		{
			["key"] = "diamondKing",
			["name"] = "Diamond King",
			["id"] = 2089343671,
			["robux"] = 599
		},
		{
			["key"] = "blackHole",
			["name"] = "Black Hole",
			["id"] = 2088275679,
			["robux"] = 1199
		}
	}
GameData.BADGES = {
		["welcome"] = 3993866062429684,
		["supporter"] = 595903281394520,
		["worlds"] = {
			[2] = 729736679962514,
			[3] = 3098035277192494,
			[4] = 4352568882725618,
			[5] = 640577774845940
		}
	}
GameData.GROUP = {
		["id"] = 572380287,
		["name"] = "Versatile gaming"
	}
GameData.POWER_BOOSTS = {
		{
			["power"] = 2,
			["id"] = 3730428705,
			["robux"] = 9,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(130, 215, 50)
		},
		{
			["power"] = 4,
			["id"] = 3730428714,
			["robux"] = 19,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(40, 200, 180)
		},
		{
			["power"] = 8,
			["id"] = 3730428719,
			["robux"] = 49,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(60, 140, 255)
		},
		{
			["power"] = 16,
			["id"] = 3730428727,
			["robux"] = 149,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(150, 85, 245)
		},
		{
			["power"] = 32,
			["id"] = 3730428735,
			["robux"] = 249,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(240, 80, 175)
		},
		{
			["power"] = 64,
			["id"] = 3730428740,
			["robux"] = 399,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(255, 135, 30)
		},
		{
			["power"] = 128,
			["id"] = 3730428751,
			["robux"] = 599,
			["rainbow"] = false,
			["color"] = Color3.fromRGB(230, 50, 60)
		},
		{
			["power"] = 256,
			["id"] = 3730428761,
			["robux"] = 999,
			["rainbow"] = true,
			["color"] = Color3.fromRGB(255, 195, 40)
		}
	}
GameData.TRAILS = {
		{
			["name"] = "Dust Trail",
			["look"] = "dust",
			["boost"] = 1.2,
			["price"] = 2000,
			["colors"] = { Color3.fromRGB(232, 206, 160), Color3.fromRGB(170, 136, 96) }
		},
		{
			["name"] = "Leaf Storm Trail",
			["look"] = "leaves",
			["boost"] = 1.3,
			["price"] = 8000,
			["colors"] = { Color3.fromRGB(150, 225, 90), Color3.fromRGB(60, 150, 55) }
		},
		{
			["name"] = "Cannon Smoke Trail",
			["look"] = "cannon",
			["boost"] = 1.4,
			["price"] = 700000,
			["colors"] = { Color3.fromRGB(205, 205, 210), Color3.fromRGB(95, 95, 105) }
		},
		{
			["name"] = "Pirate Gold Trail",
			["look"] = "piratecoins",
			["boost"] = 1.5,
			["price"] = 5000000,
			["colors"] = { Color3.fromRGB(255, 225, 110), Color3.fromRGB(215, 145, 25) }
		},
		{
			["name"] = "Jungle Vine Trail",
			["look"] = "vines",
			["boost"] = 1.6,
			["price"] = 80000000,
			["colors"] = { Color3.fromRGB(120, 205, 75), Color3.fromRGB(40, 115, 45) }
		},
		{
			["name"] = "Firefly Trail",
			["look"] = "fireflies",
			["boost"] = 1.7,
			["price"] = 150000000,
			["colors"] = { Color3.fromRGB(225, 255, 130), Color3.fromRGB(30, 90, 70) }
		},
		{
			["name"] = "Toy Confetti Trail",
			["look"] = "confetti",
			["boost"] = 1.8,
			["price"] = 6000000000,
			["colors"] = { Color3.fromRGB(255, 120, 150), Color3.fromRGB(110, 170, 255) }
		},
		{
			["name"] = "Toy Rocket Trail",
			["look"] = "rocket",
			["boost"] = 1.9,
			["price"] = 40000000000,
			["colors"] = { Color3.fromRGB(255, 200, 80), Color3.fromRGB(225, 60, 50) }
		},
		{
			["name"] = "Disco Trail",
			["look"] = "disco",
			["boost"] = 2,
			["pass"] = "discoTrail",
			["rainbow"] = true,
			["colors"] = { Color3.fromRGB(255, 120, 200), Color3.fromRGB(120, 200, 255) }
		},
		{
			["name"] = "Black Friday Trail",
			["look"] = "blackfriday",
			["boost"] = 3,
			["pass"] = "blackFridayTrail",
			["colors"] = { Color3.fromRGB(150, 120, 50), Color3.fromRGB(28, 22, 34) }
		},
		{
			["name"] = "Lucky Clover Trail",
			["look"] = "clover",
			["boost"] = 1.5,
			["daily"] = true,
			["colors"] = { Color3.fromRGB(140, 235, 110), Color3.fromRGB(45, 165, 60) }
		},
		{
			["name"] = "Bubble Stream Trail",
			["look"] = "bubbles",
			["boost"] = 2,
			["price"] = 700000000000,
			["colors"] = { Color3.fromRGB(165, 235, 255), Color3.fromRGB(50, 160, 225) }
		},
		{
			["name"] = "Abyss Glow Trail",
			["look"] = "abyss",
			["boost"] = 2.1,
			["price"] = 4000000000000,
			["colors"] = { Color3.fromRGB(110, 230, 255), Color3.fromRGB(70, 40, 150) }
		}
	}
GameData.POTIONS = {
		{
			["key"] = "Power",
			["name"] = "Power Potion",
			["boost"] = 2,
			["what"] = "POWER",
			["color"] = Color3.fromRGB(70, 175, 255),
			["product"] = {
				["id"] = 3730428767,
				["robux"] = 29,
				["count"] = 3
			}
		},
		{
			["key"] = "Wins",
			["name"] = "Wins Potion",
			["boost"] = 2,
			["what"] = "WINS",
			["color"] = Color3.fromRGB(255, 200, 40),
			["product"] = {
				["id"] = 3730428772,
				["robux"] = 39,
				["count"] = 3
			}
		},
		{
			["key"] = "Luck",
			["name"] = "Luck Potion",
			["boost"] = 2,
			["what"] = "LUCK",
			["color"] = Color3.fromRGB(90, 225, 70),
			["product"] = {
				["id"] = 3730428779,
				["robux"] = 29,
				["count"] = 3
			}
		}
	}
GameData.DAILY_CHEST = {
		["world"] = 1,
		["spot"] = Vector3.new(-26, 0, 72),
		["facing"] = Vector3.new(0.8, 0, 0.6),
		["reach"] = 7,
		["hours"] = 24,
		["sessionMinutes"] = 5,
		["powerMinutes"] = 10,
		["launches"] = 12,
		["winsMeters"] = 170,
		["potions"] = 1
	}
GameData.AFK_REJOIN = {
		["idleSeconds"] = 1140,
		["freshSeconds"] = 300
	}
GameData.EVENTS = {
		{
			["key"] = "power",
			["name"] = "2x POWER",
			["weight"] = 35,
			["boosts"] = {
				["Power"] = 2
			},
			["color"] = Color3.fromRGB(70, 175, 255)
		},
		{
			["key"] = "wins",
			["name"] = "2x WINS",
			["weight"] = 35,
			["boosts"] = {
				["Wins"] = 2
			},
			["color"] = Color3.fromRGB(255, 200, 40)
		},
		{
			["key"] = "luck",
			["name"] = "2x LUCK",
			["weight"] = 25,
			["boosts"] = {
				["Luck"] = 2
			},
			["color"] = Color3.fromRGB(90, 225, 70)
		},
		{
			["key"] = "all",
			["name"] = "2x EVERYTHING",
			["weight"] = 5,
			["boosts"] = {
				["Power"] = 2,
				["Wins"] = 2,
				["Luck"] = 2
			},
			["color"] = Color3.fromRGB(180, 105, 255)
		}
	}
GameData.STARTER_PACK = {
		["key"] = "starterPack",
		["name"] = "Starter Pack",
		["id"] = 3730428788,
		["robux"] = 4,
		["was"] = 49,
		["pet"] = "TurboPup",
		["minutes"] = 3,
		["potions"] = 1,
		["rebirths"] = 0,
		["owned"] = "StarterLite",
		["used"] = "LiteUsed",
		["ends"] = "StarterEnds",
		["picture"] = "starterPack"
	}
GameData.MEGA_PACK = {
		["key"] = "megaPack",
		["name"] = "Mega Pack",
		["id"] = 3730428793,
		["robux"] = 29,
		["was"] = 249,
		["pet"] = "StarterUnicat",
		["minutes"] = 15,
		["potions"] = 2,
		["rebirths"] = 1,
		["owned"] = "StarterPack",
		["used"] = "MegaUsed",
		["ends"] = "MegaEnds",
		["picture"] = "megaPack"
	}
GameData.PLAYTIME_REWARDS = {
	{
		["minutes"] = 1,
		["kind"] = "power",
		["amount"] = 2
	},
	{
		["minutes"] = 2,
		["kind"] = "wins",
		["amount"] = 35
	},
	{
		["minutes"] = 4,
		["kind"] = "egg",
		["amount"] = 1
	},
	{
		["minutes"] = 6,
		["kind"] = "potion",
		["potion"] = "Power",
		["amount"] = 1
	},
	{
		["minutes"] = 9,
		["kind"] = "wins",
		["amount"] = 100
	},
	{
		["minutes"] = 12,
		["kind"] = "dice",
		["dice"] = "auraGold",
		["amount"] = 1
	},
	{
		["minutes"] = 15,
		["kind"] = "potion",
		["potion"] = "Wins",
		["amount"] = 1
	},
	{
		["minutes"] = 20,
		["kind"] = "egg",
		["amount"] = 2
	},
	{
		["minutes"] = 25,
		["kind"] = "potion",
		["potion"] = "Luck",
		["amount"] = 1
	},
	{
		["minutes"] = 35,
		["kind"] = "dice",
		["dice"] = "auraGold",
		["amount"] = 1
	},
	{
		["minutes"] = 45,
		["kind"] = "power",
		["amount"] = 10
	},
	{
		["minutes"] = 120,
		["kind"] = "egg",
		["exclusive"] = true
	}
}
GameData.DAILY_REWARDS = {
	{
		["kind"] = "potion",
		["potion"] = "Power",
		["amount"] = 1
	},
	{
		["kind"] = "pet",
		["pet"] = "LuckyCat"
	},
	{
		["kind"] = "potion",
		["potion"] = "Wins",
		["amount"] = 1
	},
	{
		["kind"] = "potion",
		["potion"] = "Luck",
		["amount"] = 2
	},
	{
		["kind"] = "potion",
		["potion"] = "Power",
		["amount"] = 3
	},
	{
		["kind"] = "potion",
		["potion"] = "Wins",
		["amount"] = 3
	},
	{
		["kind"] = "pet",
		["pet"] = "WeeklyLion"
	}
}
GameData.PET_RARITIES = {
	{
		["name"] = "Common",
		["color"] = Color3.fromRGB(215, 215, 225)
	},
	{
		["name"] = "Uncommon",
		["color"] = Color3.fromRGB(90, 225, 70)
	},
	{
		["name"] = "Rare",
		["color"] = Color3.fromRGB(70, 170, 255)
	},
	{
		["name"] = "Epic",
		["color"] = Color3.fromRGB(190, 90, 255)
	},
	{
		["name"] = "HUGE",
		["color"] = Color3.fromRGB(255, 200, 40)
	},
	{
		["name"] = "TITANIC",
		["color"] = Color3.fromRGB(255, 70, 150)
	}
}
GameData.EGGS = {
	{
		["key"] = "BasicEgg",
		["name"] = "Basic",
		["slot"] = 5,
		["price"] = 250,
		["design"] = 1,
		["color"] = Color3.fromRGB(235, 235, 245),
		["pets"] = {
			{
				["key"] = "Dog",
				["name"] = "Dog",
				["chance"] = 50,
				["boost"] = 1
			},
			{
				["key"] = "Cat",
				["name"] = "Cat",
				["chance"] = 30,
				["boost"] = 1.5
			},
			{
				["key"] = "Bunny",
				["name"] = "Bunny",
				["chance"] = 15,
				["boost"] = 2
			},
			{
				["key"] = "Panda",
				["name"] = "Panda",
				["chance"] = 4,
				["boost"] = 3
			},
			{
				["key"] = "HugeCorgi",
				["name"] = "Huge Corgi",
				["chance"] = 1,
				["boost"] = 10,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "ForestEgg",
		["name"] = "Forest",
		["slot"] = 4,
		["price"] = 1200,
		["design"] = 2,
		["color"] = Color3.fromRGB(110, 230, 90),
		["pets"] = {
			{
				["key"] = "Fox",
				["name"] = "Fox",
				["chance"] = 50,
				["boost"] = 2
			},
			{
				["key"] = "Owl",
				["name"] = "Owl",
				["chance"] = 30,
				["boost"] = 3
			},
			{
				["key"] = "Deer",
				["name"] = "Deer",
				["chance"] = 15,
				["boost"] = 4
			},
			{
				["key"] = "Wolf",
				["name"] = "Wolf",
				["chance"] = 4,
				["boost"] = 6
			},
			{
				["key"] = "HugeBear",
				["name"] = "Huge Bear",
				["chance"] = 1,
				["boost"] = 20,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "FarmEgg",
		["name"] = "Farm",
		["slot"] = 2,
		["price"] = 5000,
		["design"] = 3,
		["color"] = Color3.fromRGB(255, 190, 90),
		["pets"] = {
			{
				["key"] = "Chick",
				["name"] = "Chick",
				["chance"] = 50,
				["boost"] = 3
			},
			{
				["key"] = "Pig",
				["name"] = "Pig",
				["chance"] = 30,
				["boost"] = 5
			},
			{
				["key"] = "Cow",
				["name"] = "Cow",
				["chance"] = 15,
				["boost"] = 7
			},
			{
				["key"] = "Sheep",
				["name"] = "Sheep",
				["chance"] = 4,
				["boost"] = 10
			},
			{
				["key"] = "HugeUnicorn",
				["name"] = "Huge Unicorn",
				["chance"] = 1,
				["boost"] = 35,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "OceanEgg",
		["name"] = "Ocean",
		["slot"] = 1,
		["price"] = 15000,
		["design"] = 5,
		["color"] = Color3.fromRGB(80, 180, 255),
		["pets"] = {
			{
				["key"] = "Clownfish",
				["name"] = "Clownfish",
				["chance"] = 50,
				["boost"] = 5
			},
			{
				["key"] = "Penguin",
				["name"] = "Penguin",
				["chance"] = 30,
				["boost"] = 8
			},
			{
				["key"] = "Seal",
				["name"] = "Seal",
				["chance"] = 15,
				["boost"] = 12
			},
			{
				["key"] = "Octopus",
				["name"] = "Octopus",
				["chance"] = 4,
				["boost"] = 18
			},
			{
				["key"] = "HugeShark",
				["name"] = "Huge Shark",
				["chance"] = 1,
				["boost"] = 60,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "CrystalEgg",
		["name"] = "Crystal",
		["slot"] = 3,
		["price"] = 0,
		["design"] = 12,
		["robux"] = {
			["single"] = {
				["id"] = 3730428798,
				["robux"] = 29
			},
			["triple"] = {
				["id"] = 3730428807,
				["robux"] = 67
			}
		},
		["color"] = Color3.fromRGB(255, 70, 200),
		["pets"] = {
			{
				["key"] = "AmethystCat",
				["name"] = "Amethyst Cat",
				["chance"] = 50,
				["boost"] = 1,
				["factor"] = 1.6,
				["premium"] = true
			},
			{
				["key"] = "RubyFox",
				["name"] = "Ruby Fox",
				["chance"] = 30,
				["boost"] = 1,
				["factor"] = 2,
				["premium"] = true
			},
			{
				["key"] = "SapphireBunny",
				["name"] = "Sapphire Bunny",
				["chance"] = 15,
				["boost"] = 1,
				["factor"] = 2.5,
				["premium"] = true
			},
			{
				["key"] = "EmeraldDino",
				["name"] = "Emerald Dino",
				["chance"] = 4,
				["boost"] = 1,
				["factor"] = 3.2,
				["premium"] = true
			},
			{
				["key"] = "HugeGalaxyDragon",
				["name"] = "Huge Galaxy Dragon",
				["chance"] = 1,
				["boost"] = 1,
				["factor"] = 4.5,
				["premium"] = true,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "DinoEgg",
		["name"] = "Dino",
		["slot"] = 7,
		["price"] = 0,
		["special"] = true,
		["design"] = 24,
		["robux"] = {
			["single"] = {
				["id"] = 3730428816,
				["robux"] = 99
			},
			["triple"] = {
				["id"] = 3730428821,
				["robux"] = 279
			},
			["octo"] = {
				["id"] = 3730428832,
				["robux"] = 699
			}
		},
		["color"] = Color3.fromRGB(140, 225, 70),
		["pets"] = {
			{
				["key"] = "BabyRex",
				["name"] = "Baby Rex",
				["chance"] = 50,
				["boost"] = 1,
				["factor"] = 2,
				["premium"] = true
			},
			{
				["key"] = "Triceratops",
				["name"] = "Triceratops",
				["chance"] = 30,
				["boost"] = 1,
				["factor"] = 3,
				["premium"] = true
			},
			{
				["key"] = "Stegosaurus",
				["name"] = "Stegosaurus",
				["chance"] = 14.5,
				["boost"] = 1,
				["factor"] = 5,
				["premium"] = true
			},
			{
				["key"] = "Pterodactyl",
				["name"] = "Pterodactyl",
				["chance"] = 5,
				["boost"] = 1,
				["factor"] = 9,
				["premium"] = true
			},
			{
				["key"] = "HugeLavaRex",
				["name"] = "Huge Lava Rex",
				["chance"] = 0.5,
				["boost"] = 1,
				["factor"] = 20,
				["premium"] = true,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "ShellEgg",
		["name"] = "Shell",
		["slot"] = 15,
		["price"] = 30000,
		["design"] = 31,
		["world"] = 2,
		["color"] = Color3.fromRGB(255, 190, 170),
		["pets"] = {
			{
				["key"] = "Crab",
				["name"] = "Crab",
				["chance"] = 50,
				["boost"] = 15
			},
			{
				["key"] = "Seagull",
				["name"] = "Seagull",
				["chance"] = 30,
				["boost"] = 22
			},
			{
				["key"] = "Starfish",
				["name"] = "Starfish",
				["chance"] = 15,
				["boost"] = 30
			},
			{
				["key"] = "SeaTurtle",
				["name"] = "Sea Turtle",
				["chance"] = 4,
				["boost"] = 45
			},
			{
				["key"] = "HugePirateCrab",
				["name"] = "Huge Pirate Crab",
				["chance"] = 1,
				["boost"] = 150,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "BarrelEgg",
		["name"] = "Barrel",
		["slot"] = 14,
		["price"] = 100000,
		["design"] = 32,
		["world"] = 2,
		["color"] = Color3.fromRGB(200, 140, 90),
		["pets"] = {
			{
				["key"] = "ShipRat",
				["name"] = "Ship Rat",
				["chance"] = 50,
				["boost"] = 25
			},
			{
				["key"] = "PirateParrot",
				["name"] = "Pirate Parrot",
				["chance"] = 30,
				["boost"] = 35
			},
			{
				["key"] = "Pufferfish",
				["name"] = "Pufferfish",
				["chance"] = 15,
				["boost"] = 50
			},
			{
				["key"] = "PirateMonkey",
				["name"] = "Pirate Monkey",
				["chance"] = 4,
				["boost"] = 75
			},
			{
				["key"] = "HugeSeaDog",
				["name"] = "Huge Sea Dog",
				["chance"] = 1,
				["boost"] = 250,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "AnchorEgg",
		["name"] = "Anchor",
		["slot"] = 12,
		["price"] = 300000,
		["design"] = 33,
		["world"] = 2,
		["color"] = Color3.fromRGB(90, 190, 240),
		["pets"] = {
			{
				["key"] = "Jellyfish",
				["name"] = "Jellyfish",
				["chance"] = 50,
				["boost"] = 40
			},
			{
				["key"] = "Dolphin",
				["name"] = "Dolphin",
				["chance"] = 30,
				["boost"] = 60
			},
			{
				["key"] = "Swordfish",
				["name"] = "Swordfish",
				["chance"] = 15,
				["boost"] = 80
			},
			{
				["key"] = "PirateCat",
				["name"] = "Pirate Cat",
				["chance"] = 4,
				["boost"] = 120
			},
			{
				["key"] = "HugeWhale",
				["name"] = "Huge Whale",
				["chance"] = 1,
				["boost"] = 400,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "TreasureEgg",
		["name"] = "Treasure",
		["slot"] = 11,
		["price"] = 750000,
		["design"] = 34,
		["world"] = 2,
		["color"] = Color3.fromRGB(255, 205, 60),
		["pets"] = {
			{
				["key"] = "GoldCrab",
				["name"] = "Gold Crab",
				["chance"] = 50,
				["boost"] = 60
			},
			{
				["key"] = "ChestMimic",
				["name"] = "Chest Mimic",
				["chance"] = 30,
				["boost"] = 90
			},
			{
				["key"] = "SkeletonParrot",
				["name"] = "Skeleton Parrot",
				["chance"] = 15,
				["boost"] = 125
			},
			{
				["key"] = "GhostPirate",
				["name"] = "Ghost Pirate",
				["chance"] = 4,
				["boost"] = 180
			},
			{
				["key"] = "HugeKraken",
				["name"] = "Huge Kraken",
				["chance"] = 1,
				["boost"] = 600,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "CaptainEgg",
		["name"] = "Captain",
		["slot"] = 13,
		["price"] = 0,
		["design"] = 35,
		["world"] = 2,
		["robux"] = {
			["single"] = {
				["id"] = 3730428844,
				["robux"] = 29
			},
			["triple"] = {
				["id"] = 3730428848,
				["robux"] = 67
			}
		},
		["color"] = Color3.fromRGB(255, 90, 90),
		["pets"] = {
			{
				["key"] = "PearlDolphin",
				["name"] = "Pearl Dolphin",
				["chance"] = 50,
				["boost"] = 1,
				["factor"] = 1.6,
				["premium"] = true
			},
			{
				["key"] = "GoldenParrot",
				["name"] = "Golden Parrot",
				["chance"] = 30,
				["boost"] = 1,
				["factor"] = 2,
				["premium"] = true
			},
			{
				["key"] = "CaptainCat",
				["name"] = "Captain Cat",
				["chance"] = 15,
				["boost"] = 1,
				["factor"] = 2.5,
				["premium"] = true
			},
			{
				["key"] = "GhostShark",
				["name"] = "Ghost Shark",
				["chance"] = 4,
				["boost"] = 1,
				["factor"] = 3.2,
				["premium"] = true
			},
			{
				["key"] = "HugeGoldenKraken",
				["name"] = "Huge Golden Kraken",
				["chance"] = 1,
				["boost"] = 1,
				["factor"] = 4.5,
				["premium"] = true,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "JungleEgg",
		["name"] = "Jungle",
		["slot"] = 25,
		["price"] = 1000000,
		["design"] = 4,
		["world"] = 3,
		["color"] = Color3.fromRGB(90, 220, 90),
		["pets"] = {
			{
				["key"] = "Frog",
				["name"] = "Frog",
				["chance"] = 50,
				["boost"] = 150
			},
			{
				["key"] = "Monkey",
				["name"] = "Monkey",
				["chance"] = 30,
				["boost"] = 220
			},
			{
				["key"] = "Parrot",
				["name"] = "Parrot",
				["chance"] = 15,
				["boost"] = 300
			},
			{
				["key"] = "Tiger",
				["name"] = "Tiger",
				["chance"] = 4,
				["boost"] = 450
			},
			{
				["key"] = "HugeLion",
				["name"] = "Huge Lion",
				["chance"] = 1,
				["boost"] = 1500,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "BambooEgg",
		["name"] = "Bamboo",
		["slot"] = 24,
		["price"] = 3000000,
		["design"] = 36,
		["world"] = 3,
		["color"] = Color3.fromRGB(190, 230, 110),
		["pets"] = {
			{
				["key"] = "RedPanda",
				["name"] = "Red Panda",
				["chance"] = 50,
				["boost"] = 250
			},
			{
				["key"] = "Toucan",
				["name"] = "Toucan",
				["chance"] = 30,
				["boost"] = 350
			},
			{
				["key"] = "Sloth",
				["name"] = "Sloth",
				["chance"] = 15,
				["boost"] = 500
			},
			{
				["key"] = "Chameleon",
				["name"] = "Chameleon",
				["chance"] = 4,
				["boost"] = 750
			},
			{
				["key"] = "HugeGorilla",
				["name"] = "Huge Gorilla",
				["chance"] = 1,
				["boost"] = 2500,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "TikiEgg",
		["name"] = "Tiki",
		["slot"] = 22,
		["price"] = 9000000,
		["design"] = 37,
		["world"] = 3,
		["color"] = Color3.fromRGB(255, 150, 70),
		["pets"] = {
			{
				["key"] = "Capybara",
				["name"] = "Capybara",
				["chance"] = 50,
				["boost"] = 400
			},
			{
				["key"] = "Jaguar",
				["name"] = "Jaguar",
				["chance"] = 30,
				["boost"] = 600
			},
			{
				["key"] = "Macaw",
				["name"] = "Macaw",
				["chance"] = 15,
				["boost"] = 800
			},
			{
				["key"] = "TikiSpirit",
				["name"] = "Tiki Spirit",
				["chance"] = 4,
				["boost"] = 1200
			},
			{
				["key"] = "HugeTikiGolem",
				["name"] = "Huge Tiki Golem",
				["chance"] = 1,
				["boost"] = 4000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "TempleEgg",
		["name"] = "Temple",
		["slot"] = 21,
		["price"] = 22000000,
		["design"] = 38,
		["world"] = 3,
		["color"] = Color3.fromRGB(190, 190, 160),
		["pets"] = {
			{
				["key"] = "StoneSnake",
				["name"] = "Stone Snake",
				["chance"] = 50,
				["boost"] = 600
			},
			{
				["key"] = "GoldMonkey",
				["name"] = "Gold Monkey",
				["chance"] = 30,
				["boost"] = 900
			},
			{
				["key"] = "JadeTiger",
				["name"] = "Jade Tiger",
				["chance"] = 15,
				["boost"] = 1250
			},
			{
				["key"] = "TempleGuardian",
				["name"] = "Temple Guardian",
				["chance"] = 4,
				["boost"] = 1800
			},
			{
				["key"] = "HugeJungleDragon",
				["name"] = "Huge Jungle Dragon",
				["chance"] = 1,
				["boost"] = 6000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "IdolEgg",
		["name"] = "Idol",
		["slot"] = 23,
		["price"] = 0,
		["design"] = 39,
		["world"] = 3,
		["robux"] = {
			["single"] = {
				["id"] = 3730428854,
				["robux"] = 29
			},
			["triple"] = {
				["id"] = 3730428863,
				["robux"] = 67
			}
		},
		["color"] = Color3.fromRGB(255, 205, 60),
		["pets"] = {
			{
				["key"] = "EmeraldFrog",
				["name"] = "Emerald Frog",
				["chance"] = 50,
				["boost"] = 1,
				["factor"] = 1.6,
				["premium"] = true
			},
			{
				["key"] = "GoldenToucan",
				["name"] = "Golden Toucan",
				["chance"] = 30,
				["boost"] = 1,
				["factor"] = 2,
				["premium"] = true
			},
			{
				["key"] = "JadePanther",
				["name"] = "Jade Panther",
				["chance"] = 15,
				["boost"] = 1,
				["factor"] = 2.5,
				["premium"] = true
			},
			{
				["key"] = "SunJaguar",
				["name"] = "Sun Jaguar",
				["chance"] = 4,
				["boost"] = 1,
				["factor"] = 3.2,
				["premium"] = true
			},
			{
				["key"] = "HugeGoldenIdol",
				["name"] = "Huge Golden Idol",
				["chance"] = 1,
				["boost"] = 1,
				["factor"] = 4.5,
				["premium"] = true,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "BlockEgg",
		["name"] = "Block",
		["slot"] = 35,
		["price"] = 30000000,
		["design"] = 40,
		["world"] = 4,
		["color"] = Color3.fromRGB(255, 110, 90),
		["pets"] = {
			{
				["key"] = "TeddyBear",
				["name"] = "Teddy Bear",
				["chance"] = 50,
				["boost"] = 7500
			},
			{
				["key"] = "RubberDuck",
				["name"] = "Rubber Duck",
				["chance"] = 30,
				["boost"] = 11000
			},
			{
				["key"] = "ToyCar",
				["name"] = "Toy Car",
				["chance"] = 15,
				["boost"] = 15000
			},
			{
				["key"] = "SockMonkey",
				["name"] = "Sock Monkey",
				["chance"] = 4,
				["boost"] = 22500
			},
			{
				["key"] = "HugeTeddy",
				["name"] = "Huge Teddy",
				["chance"] = 1,
				["boost"] = 75000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "PlushEgg",
		["name"] = "Plush",
		["slot"] = 34,
		["price"] = 170000000,
		["design"] = 41,
		["world"] = 4,
		["color"] = Color3.fromRGB(255, 170, 210),
		["pets"] = {
			{
				["key"] = "PlushBunny",
				["name"] = "Plush Bunny",
				["chance"] = 50,
				["boost"] = 12500
			},
			{
				["key"] = "PlushElephant",
				["name"] = "Plush Elephant",
				["chance"] = 30,
				["boost"] = 17500
			},
			{
				["key"] = "PlushUnicorn",
				["name"] = "Plush Unicorn",
				["chance"] = 15,
				["boost"] = 25000
			},
			{
				["key"] = "PlushDragon",
				["name"] = "Plush Dragon",
				["chance"] = 4,
				["boost"] = 37500
			},
			{
				["key"] = "HugePlushDino",
				["name"] = "Huge Plush Dino",
				["chance"] = 1,
				["boost"] = 125000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "WindUpEgg",
		["name"] = "Wind-Up",
		["slot"] = 32,
		["price"] = 600000000,
		["design"] = 42,
		["world"] = 4,
		["color"] = Color3.fromRGB(120, 200, 235),
		["pets"] = {
			{
				["key"] = "WindUpMouse",
				["name"] = "Wind-Up Mouse",
				["chance"] = 50,
				["boost"] = 20000
			},
			{
				["key"] = "TinRobot",
				["name"] = "Tin Robot",
				["chance"] = 30,
				["boost"] = 30000
			},
			{
				["key"] = "ToySoldier",
				["name"] = "Toy Soldier",
				["chance"] = 15,
				["boost"] = 40000
			},
			{
				["key"] = "JackInTheBox",
				["name"] = "Jack-in-the-Box",
				["chance"] = 4,
				["boost"] = 60000
			},
			{
				["key"] = "HugeTinRobot",
				["name"] = "Huge Tin Robot",
				["chance"] = 1,
				["boost"] = 200000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "ArcadeEgg",
		["name"] = "Arcade",
		["slot"] = 31,
		["price"] = 1500000000,
		["design"] = 43,
		["world"] = 4,
		["color"] = Color3.fromRGB(170, 110, 255),
		["pets"] = {
			{
				["key"] = "PixelSlime",
				["name"] = "Pixel Slime",
				["chance"] = 50,
				["boost"] = 30000
			},
			{
				["key"] = "PixelCat",
				["name"] = "Pixel Cat",
				["chance"] = 30,
				["boost"] = 45000
			},
			{
				["key"] = "GameBot",
				["name"] = "Game Bot",
				["chance"] = 15,
				["boost"] = 62500
			},
			{
				["key"] = "ArcadeGhost",
				["name"] = "Arcade Ghost",
				["chance"] = 4,
				["boost"] = 90000
			},
			{
				["key"] = "HugeArcadeDragon",
				["name"] = "Huge Arcade Dragon",
				["chance"] = 1,
				["boost"] = 300000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "ToyBoxEgg",
		["name"] = "Toy Box",
		["slot"] = 33,
		["price"] = 0,
		["design"] = 44,
		["world"] = 4,
		["robux"] = {
			["single"] = {
				["id"] = 3730716620,
				["robux"] = 29
			},
			["triple"] = {
				["id"] = 3730716629,
				["robux"] = 67
			}
		},
		["color"] = Color3.fromRGB(255, 205, 60),
		["pets"] = {
			{
				["key"] = "GoldenTeddy",
				["name"] = "Golden Teddy",
				["chance"] = 50,
				["boost"] = 1,
				["factor"] = 1.6,
				["premium"] = true
			},
			{
				["key"] = "RainbowDuck",
				["name"] = "Rainbow Duck",
				["chance"] = 30,
				["boost"] = 1,
				["factor"] = 2,
				["premium"] = true
			},
			{
				["key"] = "DiamondRobot",
				["name"] = "Diamond Robot",
				["chance"] = 15,
				["boost"] = 1,
				["factor"] = 2.5,
				["premium"] = true
			},
			{
				["key"] = "RoyalNutcracker",
				["name"] = "Royal Nutcracker",
				["chance"] = 4,
				["boost"] = 1,
				["factor"] = 3.2,
				["premium"] = true
			},
			{
				["key"] = "HugeToyKing",
				["name"] = "Huge Toy King",
				["chance"] = 1,
				["boost"] = 1,
				["factor"] = 4.5,
				["premium"] = true,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "BubbleEgg",
		["name"] = "Bubble",
		["slot"] = 45,
		["price"] = 2000000000,
		["design"] = 45,
		["world"] = 5,
		["color"] = Color3.fromRGB(150, 225, 255),
		["pets"] = {
			{
				["key"] = "Seahorse",
				["name"] = "Seahorse",
				["chance"] = 50,
				["boost"] = 375000
			},
			{
				["key"] = "Shrimp",
				["name"] = "Shrimp",
				["chance"] = 30,
				["boost"] = 550000
			},
			{
				["key"] = "HermitCrab",
				["name"] = "Hermit Crab",
				["chance"] = 15,
				["boost"] = 750000
			},
			{
				["key"] = "SeaOtter",
				["name"] = "Sea Otter",
				["chance"] = 4,
				["boost"] = 1125000
			},
			{
				["key"] = "HugeMantaRay",
				["name"] = "Huge Manta Ray",
				["chance"] = 1,
				["boost"] = 3750000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "ReefEgg",
		["name"] = "Reef",
		["slot"] = 44,
		["price"] = 12000000000,
		["design"] = 46,
		["world"] = 5,
		["color"] = Color3.fromRGB(255, 140, 150),
		["pets"] = {
			{
				["key"] = "Axolotl",
				["name"] = "Axolotl",
				["chance"] = 50,
				["boost"] = 625000
			},
			{
				["key"] = "Lobster",
				["name"] = "Lobster",
				["chance"] = 30,
				["boost"] = 875000
			},
			{
				["key"] = "Stingray",
				["name"] = "Stingray",
				["chance"] = 15,
				["boost"] = 1250000
			},
			{
				["key"] = "Orca",
				["name"] = "Orca",
				["chance"] = 4,
				["boost"] = 1875000
			},
			{
				["key"] = "HugeNarwhal",
				["name"] = "Huge Narwhal",
				["chance"] = 1,
				["boost"] = 6250000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "AbyssEgg",
		["name"] = "Abyss",
		["slot"] = 42,
		["price"] = 45000000000,
		["design"] = 47,
		["world"] = 5,
		["color"] = Color3.fromRGB(90, 100, 220),
		["pets"] = {
			{
				["key"] = "Anglerfish",
				["name"] = "Anglerfish",
				["chance"] = 50,
				["boost"] = 1000000
			},
			{
				["key"] = "GlowSquid",
				["name"] = "Glow Squid",
				["chance"] = 30,
				["boost"] = 1500000
			},
			{
				["key"] = "ElectricEel",
				["name"] = "Electric Eel",
				["chance"] = 15,
				["boost"] = 2000000
			},
			{
				["key"] = "AbyssShark",
				["name"] = "Abyss Shark",
				["chance"] = 4,
				["boost"] = 3000000
			},
			{
				["key"] = "HugeLeviathan",
				["name"] = "Huge Leviathan",
				["chance"] = 1,
				["boost"] = 10000000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "TridentEgg",
		["name"] = "Trident",
		["slot"] = 41,
		["price"] = 110000000000,
		["design"] = 48,
		["world"] = 5,
		["color"] = Color3.fromRGB(70, 220, 200),
		["pets"] = {
			{
				["key"] = "MerCat",
				["name"] = "Mer-Cat",
				["chance"] = 50,
				["boost"] = 1500000
			},
			{
				["key"] = "CoralGolem",
				["name"] = "Coral Golem",
				["chance"] = 30,
				["boost"] = 2250000
			},
			{
				["key"] = "Hippocampus",
				["name"] = "Hippocampus",
				["chance"] = 15,
				["boost"] = 3125000
			},
			{
				["key"] = "AtlantisGuard",
				["name"] = "Atlantis Guard",
				["chance"] = 4,
				["boost"] = 4500000
			},
			{
				["key"] = "HugeSeaSerpent",
				["name"] = "Huge Sea Serpent",
				["chance"] = 1,
				["boost"] = 15000000,
				["huge"] = true
			}
		}
	},
	{
		["key"] = "PoseidonEgg",
		["name"] = "Poseidon",
		["slot"] = 43,
		["price"] = 0,
		["design"] = 49,
		["world"] = 5,
		["robux"] = {
			["single"] = {
				["id"] = 3730716642,
				["robux"] = 29
			},
			["triple"] = {
				["id"] = 3730716652,
				["robux"] = 67
			}
		},
		["color"] = Color3.fromRGB(255, 215, 90),
		["pets"] = {
			{
				["key"] = "PearlSeahorse",
				["name"] = "Pearl Seahorse",
				["chance"] = 50,
				["boost"] = 1,
				["factor"] = 1.6,
				["premium"] = true
			},
			{
				["key"] = "GoldenAxolotl",
				["name"] = "Golden Axolotl",
				["chance"] = 30,
				["boost"] = 1,
				["factor"] = 2,
				["premium"] = true
			},
			{
				["key"] = "CrystalOrca",
				["name"] = "Crystal Orca",
				["chance"] = 15,
				["boost"] = 1,
				["factor"] = 2.5,
				["premium"] = true
			},
			{
				["key"] = "StormSerpent",
				["name"] = "Storm Serpent",
				["chance"] = 4,
				["boost"] = 1,
				["factor"] = 3.2,
				["premium"] = true
			},
			{
				["key"] = "HugePoseidon",
				["name"] = "Huge Poseidon",
				["chance"] = 1,
				["boost"] = 1,
				["factor"] = 4.5,
				["premium"] = true,
				["huge"] = true
			}
		}
	}
}
GameData.EXCLUSIVE_PETS = {
	{
		["key"] = "TurboPup",
		["name"] = "Turbo Pup",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 1.1,
		["least"] = 10,
		["premium"] = true,
		["rarity"] = 3
	},
	{
		["key"] = "StarterUnicat",
		["name"] = "Rainbow Unicat",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 2,
		["premium"] = true,
		["rarity"] = 4
	},
	{
		["key"] = "LuckyCat",
		["name"] = "Lucky Cat",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 1.7,
		["premium"] = true,
		["rarity"] = 4
	},
	{
		["key"] = "WeeklyLion",
		["name"] = "Golden Week Lion",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 3,
		["premium"] = true,
		["rarity"] = 4,
		["winsBoost"] = 2
	},
	{
		["key"] = "RebirthPhoenix",
		["name"] = "Rebirth Phoenix",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 1.5,
		["premium"] = true,
		["rarity"] = 4
	},
	{
		["key"] = "EmperorDragon",
		["name"] = "Golden Emperor Dragon",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 7,
		["premium"] = true,
		["rarity"] = 4,
		["limited"] = true,
		["label"] = "LIMITED",
		["winsBoost"] = 2
	},
	{
		["key"] = "ThunderWolf",
		["name"] = "Thunder Wolf",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 10,
		["premium"] = true,
		["rarity"] = 4,
		["limited"] = true,
		["label"] = "LIMITED",
		["winsBoost"] = 3
	}
}
GameData.LIMITED_PET = {
	["key"] = "ThunderWolf",
	["id"] = 3732881129,
	["robux"] = 499,
	["was"] = 1499,
	["stock"] = 1000
}
GameData.RETIRED_LIMITED_PET = {
	["key"] = "EmperorDragon",
	["id"] = 3730428870,
	["robux"] = 299
}
GameData.THUNDER_WOLF = {
	["key"] = "ThunderWolf",
	["product"] = "limitedPet"
}
GameData.LIMITED_DISPLAY = {
	["world"] = 1,
	["spot"] = Vector3.new(-20.5, 0, 96.2),
	["facing"] = Vector3.new(20, 0, -15),
	["petScale"] = 2,
	["petHeight"] = 8.9,
	["reach"] = 12
}
GameData.MILESTONE_INDEX = {
	0.25,
	0.5,
	0.75,
	1
}
GameData.RETIRED_PETS = {
	{
		["key"] = "MilestoneDragon",
		["name"] = "Milestone Dragon",
		["chance"] = 100,
		["boost"] = 1,
		["factor"] = 2,
		["premium"] = true,
		["rarity"] = 4
	}
}
GameData.FUSE_TIERS = {
	{
		["name"] = "Big",
		["times"] = 2,
		["scale"] = 1.3,
		["color"] = Color3.fromRGB(255, 195, 40)
	},
	{
		["name"] = "Giant",
		["times"] = 6,
		["scale"] = 1.65,
		["color"] = Color3.fromRGB(255, 85, 205)
	}
}
GameData.THROW_GRADES = {
	{
		["key"] = "bad",
		["name"] = "BAD",
		["text"] = "Bad Throw!",
		["share"] = 0.25,
		["distance"] = 0.4,
		["color"] = Color3.fromRGB(255, 72, 72)
	},
	{
		["key"] = "good",
		["name"] = "GOOD",
		["text"] = "Good Throw!",
		["share"] = 0.22,
		["distance"] = 0.55,
		["color"] = Color3.fromRGB(255, 150, 45)
	},
	{
		["key"] = "nice",
		["name"] = "NICE",
		["text"] = "Nice Throw!",
		["share"] = 0.18,
		["distance"] = 0.7,
		["color"] = Color3.fromRGB(255, 215, 50)
	},
	{
		["key"] = "amazing",
		["name"] = "AMAZING",
		["text"] = "Amazing Throw!",
		["share"] = 0.15,
		["distance"] = 0.85,
		["color"] = Color3.fromRGB(150, 235, 70)
	},
	{
		["key"] = "perfect",
		["name"] = "PERFECT",
		["text"] = "Perfect Throw!",
		["share"] = 0.178,
		["distance"] = 1,
		["color"] = Color3.fromRGB(60, 225, 90)
	},
	{
		["key"] = "thunder",
		["name"] = "THUNDER",
		["text"] = "THUNDER THROW!",
		["share"] = 0.022,
		["distance"] = 1.6,
		["thunder"] = true,
		["color"] = Color3.fromRGB(120, 225, 255)
	}
}
GameData.THUNDER = {
	["windup"] = 1.7,
	["hover"] = 3.5
}
GameData.ZONES = {
	{
		["name"] = "Meadow",
		["icon"] = "\240\159\140\188",
		["meters"] = 0,
		["title"] = Color3.fromRGB(255, 225, 70)
	},
	{
		["name"] = "Forest",
		["icon"] = "\240\159\140\178",
		["meters"] = 50,
		["title"] = Color3.fromRGB(120, 230, 110)
	},
	{
		["name"] = "Farm",
		["icon"] = "\240\159\140\190",
		["meters"] = 100,
		["title"] = Color3.fromRGB(255, 200, 80)
	},
	{
		["name"] = "River",
		["icon"] = "\240\159\140\138",
		["meters"] = 150,
		["title"] = Color3.fromRGB(110, 200, 255)
	},
	{
		["name"] = "Swamp",
		["icon"] = "\240\159\144\184",
		["meters"] = 200,
		["title"] = Color3.fromRGB(160, 220, 90)
	},
	{
		["name"] = "Jungle",
		["icon"] = "\240\159\140\180",
		["meters"] = 250,
		["title"] = Color3.fromRGB(90, 230, 120)
	},
	{
		["name"] = "Forgotten Temple",
		["icon"] = "\240\159\151\191",
		["meters"] = 300,
		["title"] = Color3.fromRGB(230, 190, 120)
	},
	{
		["name"] = "Beach",
		["icon"] = "\240\159\143\150\239\184\143",
		["meters"] = 350,
		["title"] = Color3.fromRGB(255, 220, 140)
	},
	{
		["name"] = "Desert",
		["icon"] = "\240\159\140\181",
		["meters"] = 400,
		["title"] = Color3.fromRGB(255, 185, 90)
	},
	{
		["name"] = "Pyramids",
		["icon"] = "\240\159\148\186",
		["meters"] = 450,
		["title"] = Color3.fromRGB(255, 210, 110)
	},
	{
		["name"] = "Canyon",
		["icon"] = "\240\159\143\156\239\184\143",
		["meters"] = 500,
		["title"] = Color3.fromRGB(255, 140, 90)
	},
	{
		["name"] = "Tundra",
		["icon"] = "\240\159\140\168\239\184\143",
		["meters"] = 550,
		["title"] = Color3.fromRGB(200, 230, 255)
	},
	{
		["name"] = "Glacier",
		["icon"] = "\240\159\167\138",
		["meters"] = 600,
		["title"] = Color3.fromRGB(140, 220, 255)
	},
	{
		["name"] = "Mushroom Grove",
		["icon"] = "\240\159\141\132",
		["meters"] = 650,
		["title"] = Color3.fromRGB(255, 120, 160)
	},
	{
		["name"] = "Crystal Caverns",
		["icon"] = "\240\159\146\142",
		["meters"] = 700,
		["title"] = Color3.fromRGB(190, 140, 255)
	},
	{
		["name"] = "Haunted Graveyard",
		["icon"] = "\240\159\145\187",
		["meters"] = 750,
		["title"] = Color3.fromRGB(180, 160, 230)
	},
	{
		["name"] = "Volcano",
		["icon"] = "\240\159\140\139",
		["meters"] = 800,
		["title"] = Color3.fromRGB(255, 110, 60)
	},
	{
		["name"] = "Candy Land",
		["icon"] = "\240\159\141\173",
		["meters"] = 850,
		["title"] = Color3.fromRGB(255, 140, 210)
	},
	{
		["name"] = "Cloud Kingdom",
		["icon"] = "\226\152\129\239\184\143",
		["meters"] = 900,
		["title"] = Color3.fromRGB(220, 240, 255)
	},
	{
		["name"] = "Galaxy",
		["icon"] = "\240\159\140\140",
		["meters"] = 950,
		["title"] = Color3.fromRGB(200, 130, 255)
	}
}
GameData.PIRATE_ZONES = {
	{
		["name"] = "Sandy Shore",
		["icon"] = "\240\159\143\157\239\184\143",
		["meters"] = 0,
		["title"] = Color3.fromRGB(255, 226, 130)
	},
	{
		["name"] = "Palm Beach",
		["icon"] = "\240\159\140\180",
		["meters"] = 50,
		["title"] = Color3.fromRGB(120, 235, 120)
	},
	{
		["name"] = "Fishing Docks",
		["icon"] = "\240\159\142\163",
		["meters"] = 100,
		["title"] = Color3.fromRGB(130, 215, 255)
	},
	{
		["name"] = "Pirate Port",
		["icon"] = "\226\154\147",
		["meters"] = 150,
		["title"] = Color3.fromRGB(255, 200, 120)
	},
	{
		["name"] = "Shipwreck Bay",
		["icon"] = "\240\159\154\162",
		["meters"] = 200,
		["title"] = Color3.fromRGB(150, 230, 230)
	},
	{
		["name"] = "Tide Pools",
		["icon"] = "\240\159\166\128",
		["meters"] = 250,
		["title"] = Color3.fromRGB(140, 235, 220)
	},
	{
		["name"] = "Smugglers Cave",
		["icon"] = "\240\159\149\175\239\184\143",
		["meters"] = 300,
		["title"] = Color3.fromRGB(255, 190, 110)
	},
	{
		["name"] = "Cannon Fort",
		["icon"] = "\240\159\143\176",
		["meters"] = 350,
		["title"] = Color3.fromRGB(255, 140, 110)
	},
	{
		["name"] = "Barrel Yard",
		["icon"] = "\240\159\155\162\239\184\143",
		["meters"] = 400,
		["title"] = Color3.fromRGB(255, 190, 110)
	},
	{
		["name"] = "Skull Rock",
		["icon"] = "\240\159\146\128",
		["meters"] = 450,
		["title"] = Color3.fromRGB(235, 235, 225)
	},
	{
		["name"] = "Mermaid Lagoon",
		["icon"] = "\240\159\167\156",
		["meters"] = 500,
		["title"] = Color3.fromRGB(120, 240, 220)
	},
	{
		["name"] = "Parrot Grove",
		["icon"] = "\240\159\166\156",
		["meters"] = 550,
		["title"] = Color3.fromRGB(255, 120, 90)
	},
	{
		["name"] = "Kraken Deep",
		["icon"] = "\240\159\144\153",
		["meters"] = 600,
		["title"] = Color3.fromRGB(200, 130, 230)
	},
	{
		["name"] = "Ghost Ship",
		["icon"] = "\240\159\145\187",
		["meters"] = 650,
		["title"] = Color3.fromRGB(170, 255, 210)
	},
	{
		["name"] = "Lighthouse Point",
		["icon"] = "\240\159\151\188",
		["meters"] = 700,
		["title"] = Color3.fromRGB(255, 130, 120)
	},
	{
		["name"] = "Stormy Sea",
		["icon"] = "\226\155\136\239\184\143",
		["meters"] = 750,
		["title"] = Color3.fromRGB(160, 200, 255)
	},
	{
		["name"] = "Sunken City",
		["icon"] = "\240\159\143\155\239\184\143",
		["meters"] = 800,
		["title"] = Color3.fromRGB(150, 240, 230)
	},
	{
		["name"] = "Coral Reef",
		["icon"] = "\240\159\170\184",
		["meters"] = 850,
		["title"] = Color3.fromRGB(255, 150, 170)
	},
	{
		["name"] = "Treasure Island",
		["icon"] = "\240\159\146\176",
		["meters"] = 900,
		["title"] = Color3.fromRGB(255, 214, 70)
	},
	{
		["name"] = "Captain\'s Vault",
		["icon"] = "\240\159\145\145",
		["meters"] = 950,
		["title"] = Color3.fromRGB(255, 214, 90)
	}
}
GameData.JUNGLE_ZONES = {
	{
		["name"] = "Jungle Edge",
		["icon"] = "\240\159\140\191",
		["meters"] = 0,
		["title"] = Color3.fromRGB(190, 255, 120)
	},
	{
		["name"] = "Bamboo Grove",
		["icon"] = "\240\159\142\139",
		["meters"] = 50,
		["title"] = Color3.fromRGB(214, 255, 130)
	},
	{
		["name"] = "Vine Valley",
		["icon"] = "\240\159\140\177",
		["meters"] = 100,
		["title"] = Color3.fromRGB(120, 240, 140)
	},
	{
		["name"] = "Monkey Village",
		["icon"] = "\240\159\144\146",
		["meters"] = 150,
		["title"] = Color3.fromRGB(255, 220, 110)
	},
	{
		["name"] = "River Rapids",
		["icon"] = "\240\159\140\138",
		["meters"] = 200,
		["title"] = Color3.fromRGB(130, 220, 255)
	},
	{
		["name"] = "Giant Flowers",
		["icon"] = "\240\159\140\186",
		["meters"] = 250,
		["title"] = Color3.fromRGB(255, 150, 210)
	},
	{
		["name"] = "Mossy Ruins",
		["icon"] = "\240\159\143\155\239\184\143",
		["meters"] = 300,
		["title"] = Color3.fromRGB(200, 230, 190)
	},
	{
		["name"] = "Tiki Camp",
		["icon"] = "\240\159\151\191",
		["meters"] = 350,
		["title"] = Color3.fromRGB(255, 170, 80)
	},
	{
		["name"] = "Waterfall Cliffs",
		["icon"] = "\240\159\146\166",
		["meters"] = 400,
		["title"] = Color3.fromRGB(160, 235, 255)
	},
	{
		["name"] = "Snake Temple",
		["icon"] = "\240\159\144\141",
		["meters"] = 450,
		["title"] = Color3.fromRGB(130, 255, 170)
	},
	{
		["name"] = "Parrot Canopy",
		["icon"] = "\240\159\166\156",
		["meters"] = 500,
		["title"] = Color3.fromRGB(255, 110, 110)
	},
	{
		["name"] = "Mushroom Hollow",
		["icon"] = "\240\159\141\132",
		["meters"] = 550,
		["title"] = Color3.fromRGB(255, 180, 100)
	},
	{
		["name"] = "Tiger Rock",
		["icon"] = "\240\159\144\175",
		["meters"] = 600,
		["title"] = Color3.fromRGB(255, 170, 70)
	},
	{
		["name"] = "Mud Marsh",
		["icon"] = "\240\159\166\155",
		["meters"] = 650,
		["title"] = Color3.fromRGB(220, 196, 140)
	},
	{
		["name"] = "Glowing Grotto",
		["icon"] = "\226\156\168",
		["meters"] = 700,
		["title"] = Color3.fromRGB(120, 255, 240)
	},
	{
		["name"] = "Rope Bridges",
		["icon"] = "\240\159\170\162",
		["meters"] = 750,
		["title"] = Color3.fromRGB(255, 230, 160)
	},
	{
		["name"] = "Gorilla Peak",
		["icon"] = "\240\159\166\141",
		["meters"] = 800,
		["title"] = Color3.fromRGB(224, 228, 236)
	},
	{
		["name"] = "Sun Temple",
		["icon"] = "\226\152\128\239\184\143",
		["meters"] = 850,
		["title"] = Color3.fromRGB(255, 225, 90)
	},
	{
		["name"] = "Golden Idol",
		["icon"] = "\240\159\143\134",
		["meters"] = 900,
		["title"] = Color3.fromRGB(255, 210, 70)
	},
	{
		["name"] = "Lost City",
		["icon"] = "\240\159\143\175",
		["meters"] = 950,
		["title"] = Color3.fromRGB(255, 240, 170)
	}
}
GameData.TOY_ZONES = {
	{
		["name"] = "Block Garden",
		["icon"] = "\240\159\167\177",
		["meters"] = 0,
		["title"] = Color3.fromRGB(255, 120, 90)
	},
	{
		["name"] = "Teddy Picnic",
		["icon"] = "\240\159\167\184",
		["meters"] = 50,
		["title"] = Color3.fromRGB(255, 190, 130)
	},
	{
		["name"] = "Train Town",
		["icon"] = "\240\159\154\130",
		["meters"] = 100,
		["title"] = Color3.fromRGB(120, 220, 130)
	},
	{
		["name"] = "Race Track",
		["icon"] = "\240\159\143\142\239\184\143",
		["meters"] = 150,
		["title"] = Color3.fromRGB(255, 90, 90)
	},
	{
		["name"] = "Doll House",
		["icon"] = "\240\159\143\160",
		["meters"] = 200,
		["title"] = Color3.fromRGB(255, 160, 210)
	},
	{
		["name"] = "Ball Pit",
		["icon"] = "\226\154\189",
		["meters"] = 250,
		["title"] = Color3.fromRGB(110, 200, 255)
	},
	{
		["name"] = "Marble Run",
		["icon"] = "\240\159\148\174",
		["meters"] = 300,
		["title"] = Color3.fromRGB(190, 140, 255)
	},
	{
		["name"] = "Soldier Fort",
		["icon"] = "\240\159\146\130",
		["meters"] = 350,
		["title"] = Color3.fromRGB(150, 230, 120)
	},
	{
		["name"] = "Duck Pond",
		["icon"] = "\240\159\166\134",
		["meters"] = 400,
		["title"] = Color3.fromRGB(255, 225, 80)
	},
	{
		["name"] = "Dice Valley",
		["icon"] = "\240\159\142\178",
		["meters"] = 450,
		["title"] = Color3.fromRGB(240, 240, 250)
	},
	{
		["name"] = "Puzzle Plains",
		["icon"] = "\240\159\167\169",
		["meters"] = 500,
		["title"] = Color3.fromRGB(120, 235, 160)
	},
	{
		["name"] = "Robot Factory",
		["icon"] = "\240\159\164\150",
		["meters"] = 550,
		["title"] = Color3.fromRGB(150, 220, 240)
	},
	{
		["name"] = "Crayon Canyon",
		["icon"] = "\240\159\150\141\239\184\143",
		["meters"] = 600,
		["title"] = Color3.fromRGB(255, 150, 70)
	},
	{
		["name"] = "Dino Playground",
		["icon"] = "\240\159\166\150",
		["meters"] = 650,
		["title"] = Color3.fromRGB(140, 235, 110)
	},
	{
		["name"] = "Balloon Fair",
		["icon"] = "\240\159\142\136",
		["meters"] = 700,
		["title"] = Color3.fromRGB(255, 110, 130)
	},
	{
		["name"] = "Music Box",
		["icon"] = "\240\159\142\181",
		["meters"] = 750,
		["title"] = Color3.fromRGB(255, 190, 230)
	},
	{
		["name"] = "Arcade Alley",
		["icon"] = "\240\159\149\185\239\184\143",
		["meters"] = 800,
		["title"] = Color3.fromRGB(200, 120, 255)
	},
	{
		["name"] = "Rocket Room",
		["icon"] = "\240\159\154\128",
		["meters"] = 850,
		["title"] = Color3.fromRGB(130, 190, 255)
	},
	{
		["name"] = "Brick Castle",
		["icon"] = "\240\159\143\176",
		["meters"] = 900,
		["title"] = Color3.fromRGB(255, 205, 80)
	},
	{
		["name"] = "Toymaker\'s Workshop",
		["icon"] = "\240\159\142\129",
		["meters"] = 950,
		["title"] = Color3.fromRGB(255, 220, 110)
	}
}
GameData.ATLANTIS_ZONES = {
	{
		["name"] = "Coral Gate",
		["icon"] = "\240\159\144\154",
		["meters"] = 0,
		["title"] = Color3.fromRGB(255, 170, 180)
	},
	{
		["name"] = "Kelp Forest",
		["icon"] = "\240\159\140\191",
		["meters"] = 50,
		["title"] = Color3.fromRGB(110, 235, 150)
	},
	{
		["name"] = "Bubble Fields",
		["icon"] = "\240\159\146\167",
		["meters"] = 100,
		["title"] = Color3.fromRGB(150, 225, 255)
	},
	{
		["name"] = "Reef Market",
		["icon"] = "\240\159\144\160",
		["meters"] = 150,
		["title"] = Color3.fromRGB(255, 200, 110)
	},
	{
		["name"] = "Dolphin Bay",
		["icon"] = "\240\159\144\172",
		["meters"] = 200,
		["title"] = Color3.fromRGB(120, 210, 255)
	},
	{
		["name"] = "Marble Plaza",
		["icon"] = "\240\159\143\155\239\184\143",
		["meters"] = 250,
		["title"] = Color3.fromRGB(235, 240, 250)
	},
	{
		["name"] = "Jellyfish Garden",
		["icon"] = "\240\159\142\144",
		["meters"] = 300,
		["title"] = Color3.fromRGB(230, 150, 255)
	},
	{
		["name"] = "Turtle Bay",
		["icon"] = "\240\159\144\162",
		["meters"] = 350,
		["title"] = Color3.fromRGB(130, 230, 170)
	},
	{
		["name"] = "Pearl Beds",
		["icon"] = "\226\154\170",
		["meters"] = 400,
		["title"] = Color3.fromRGB(240, 240, 255)
	},
	{
		["name"] = "Sunken Library",
		["icon"] = "\240\159\147\154",
		["meters"] = 450,
		["title"] = Color3.fromRGB(255, 200, 140)
	},
	{
		["name"] = "Whale Bones",
		["icon"] = "\240\159\144\179",
		["meters"] = 500,
		["title"] = Color3.fromRGB(200, 225, 240)
	},
	{
		["name"] = "Lava Vents",
		["icon"] = "\240\159\140\139",
		["meters"] = 550,
		["title"] = Color3.fromRGB(255, 130, 80)
	},
	{
		["name"] = "Crystal Trench",
		["icon"] = "\240\159\146\142",
		["meters"] = 600,
		["title"] = Color3.fromRGB(120, 240, 255)
	},
	{
		["name"] = "Glow Abyss",
		["icon"] = "\240\159\148\166",
		["meters"] = 650,
		["title"] = Color3.fromRGB(120, 255, 200)
	},
	{
		["name"] = "Shark Arena",
		["icon"] = "\240\159\166\136",
		["meters"] = 700,
		["title"] = Color3.fromRGB(150, 190, 230)
	},
	{
		["name"] = "Royal Gardens",
		["icon"] = "\240\159\140\186",
		["meters"] = 750,
		["title"] = Color3.fromRGB(255, 150, 200)
	},
	{
		["name"] = "Trident Forge",
		["icon"] = "\240\159\148\177",
		["meters"] = 800,
		["title"] = Color3.fromRGB(255, 200, 90)
	},
	{
		["name"] = "Frozen Deep",
		["icon"] = "\226\157\132\239\184\143",
		["meters"] = 850,
		["title"] = Color3.fromRGB(190, 235, 255)
	},
	{
		["name"] = "Poseidon\'s Temple",
		["icon"] = "\226\154\161",
		["meters"] = 900,
		["title"] = Color3.fromRGB(255, 235, 130)
	},
	{
		["name"] = "Throne of Atlantis",
		["icon"] = "\240\159\145\145",
		["meters"] = 950,
		["title"] = Color3.fromRGB(255, 215, 90)
	}
}
GameData.WORLDS = {
	{
		["name"] = "World 1",
		["title"] = "Rock Valley",
		["icon"] = "\240\159\170\168",
		["built"] = true,
		["x"] = 0,
		["perSqrt"] = 1.2,
		["exponent"] = 0.33,
		["winsPerMeter"] = 54,
		["minMeters"] = 11,
		["baseMeters"] = 3,
		["hub"] = "hub",
		["zones"] = GameData.ZONES,
		["color"] = Color3.fromRGB(130, 220, 80)
	},
	{
		["name"] = "World 2",
		["title"] = "Pirate Cove",
		["icon"] = "\240\159\143\180\226\128\141\226\152\160\239\184\143",
		["goal"] = "Reach 5 Rebirths",
		["rebirths"] = 5,
		["built"] = true,
		["x"] = 4000,
		["perSqrt"] = 1.4,
		["exponent"] = 0.2,
		["winsPerMeter"] = 1350,
		["minMeters"] = 15,
		["baseMeters"] = 3,
		["hub"] = "piratehub",
		["zones"] = GameData.PIRATE_ZONES,
		["color"] = Color3.fromRGB(255, 185, 60)
	},
	{
		["name"] = "World 3",
		["title"] = "Lost Jungle",
		["icon"] = "\240\159\140\180",
		["goal"] = "Reach 10 Rebirths",
		["rebirths"] = 10,
		["built"] = true,
		["x"] = 8000,
		["perSqrt"] = 0.18,
		["exponent"] = 0.2,
		["winsPerMeter"] = 33750,
		["minMeters"] = 15,
		["baseMeters"] = 3,
		["hub"] = "junglehub",
		["zones"] = GameData.JUNGLE_ZONES,
		["color"] = Color3.fromRGB(110, 215, 70)
	},
	{
		["name"] = "World 4",
		["title"] = "Toy World",
		["icon"] = "\240\159\167\184",
		["goal"] = "Reach 15 Rebirths",
		["rebirths"] = 15,
		["built"] = true,
		["x"] = 12000,
		["perSqrt"] = 0.038,
		["exponent"] = 0.18,
		["winsPerMeter"] = 1125000,
		["minMeters"] = 15,
		["baseMeters"] = 3,
		["hub"] = "toyhub",
		["zones"] = GameData.TOY_ZONES,
		["color"] = Color3.fromRGB(255, 110, 100)
	},
	{
		["name"] = "World 5",
		["title"] = "Atlantis",
		["icon"] = "\240\159\148\177",
		["goal"] = "Reach 20 Rebirths",
		["rebirths"] = 20,
		["built"] = true,
		["x"] = 16000,
		["perSqrt"] = 0.017,
		["exponent"] = 0.16,
		["winsPerMeter"] = 42300000,
		["minMeters"] = 15,
		["baseMeters"] = 3,
		["hub"] = "atlantishub",
		["zones"] = GameData.ATLANTIS_ZONES,
		["color"] = Color3.fromRGB(70, 200, 235)
	}
}
GameData.REBIRTH_STEPS = {
	{
		["from"] = 5,
		["power"] = 3000000000,
		["growth"] = 18
	},
	{
		["from"] = 10,
		["power"] = 600000000000000,
		["growth"] = 12
	},
	{
		["from"] = 15,
		["power"] = 3.15e20,
		["growth"] = 8.81
	},
	{
		["from"] = 20,
		["power"] = 5.4e25,
		["growth"] = 8.81
	}
}
GameData.ANIMATIONS = {
	["throw"] = "rbxassetid://86393251361142",
	["hold"] = "rbxassetid://70440449294104"
}
GameData.AURA_TIERS = {
	{
		["name"] = "Common",
		["color"] = Color3.fromRGB(215, 215, 225)
	},
	{
		["name"] = "Uncommon",
		["color"] = Color3.fromRGB(90, 225, 70)
	},
	{
		["name"] = "Rare",
		["color"] = Color3.fromRGB(70, 170, 255)
	},
	{
		["name"] = "Epic",
		["color"] = Color3.fromRGB(190, 90, 255)
	},
	{
		["name"] = "Legendary",
		["color"] = Color3.fromRGB(255, 195, 40)
	},
	{
		["name"] = "Mythic",
		["color"] = Color3.fromRGB(255, 70, 150)
	},
	{
		["name"] = "Divine",
		["rainbow"] = true,
		["color"] = Color3.fromRGB(255, 255, 255)
	}
}
GameData.AURAS = {
	{
		["key"] = "Dust",
		["name"] = "Dust",
		["chance"] = 2,
		["tier"] = 1,
		["power"] = 1.05,
		["fx"] = "dust",
		["colors"] = { Color3.fromRGB(225, 205, 175), rgb(165, 145, 125) }
	},
	{
		["key"] = "Breeze",
		["name"] = "Breeze",
		["chance"] = 3,
		["tier"] = 1,
		["power"] = 1.08,
		["fx"] = "breeze",
		["colors"] = { Color3.fromRGB(225, 252, 255), rgb(140, 215, 240) }
	},
	{
		["key"] = "Moss",
		["name"] = "Moss",
		["chance"] = 4,
		["tier"] = 1,
		["power"] = 1.1,
		["fx"] = "moss",
		["colors"] = { Color3.fromRGB(150, 220, 95), rgb(70, 150, 60) }
	},
	{
		["key"] = "Sparkle",
		["name"] = "Sparkle",
		["chance"] = 6,
		["tier"] = 2,
		["power"] = 1.12,
		["wins"] = 1.02,
		["fx"] = "sparkle",
		["colors"] = { Color3.fromRGB(255, 250, 200), rgb(255, 215, 110) }
	},
	{
		["key"] = "Dewdrop",
		["name"] = "Dewdrop",
		["chance"] = 10,
		["tier"] = 2,
		["power"] = 1.15,
		["fx"] = "dewdrop",
		["colors"] = { Color3.fromRGB(160, 235, 255), rgb(70, 165, 255) }
	},
	{
		["key"] = "Frostbite",
		["name"] = "Frostbite",
		["chance"] = 15,
		["tier"] = 2,
		["power"] = 1.2,
		["wins"] = 1.05,
		["fx"] = "frost",
		["colors"] = { Color3.fromRGB(220, 248, 255), rgb(110, 185, 255) }
	},
	{
		["key"] = "GravelStorm",
		["name"] = "Gravel Storm",
		["chance"] = 25,
		["tier"] = 3,
		["power"] = 1.25,
		["fx"] = "gravel",
		["colors"] = { Color3.fromRGB(215, 195, 170), rgb(130, 115, 130) }
	},
	{
		["key"] = "LuckyLeaf",
		["name"] = "Lucky Leaf",
		["chance"] = 40,
		["tier"] = 3,
		["power"] = 1.3,
		["wins"] = 1.1,
		["fx"] = "leaf",
		["colors"] = { Color3.fromRGB(130, 255, 120), rgb(30, 185, 80) }
	},
	{
		["key"] = "Meteor",
		["name"] = "Meteor",
		["chance"] = 75,
		["tier"] = 3,
		["power"] = 1.4,
		["wins"] = 1.15,
		["fx"] = "meteor",
		["colors"] = { Color3.fromRGB(255, 225, 150), rgb(190, 120, 255) }
	},
	{
		["key"] = "Thunderclap",
		["name"] = "Thunderclap",
		["chance"] = 150,
		["tier"] = 4,
		["power"] = 1.6,
		["fx"] = "thunder",
		["colors"] = { Color3.fromRGB(255, 250, 140), rgb(110, 175, 255) }
	},
	{
		["key"] = "Quartz",
		["name"] = "Quartz",
		["chance"] = 300,
		["tier"] = 4,
		["power"] = 1.8,
		["wins"] = 1.2,
		["fx"] = "quartz",
		["colors"] = { Color3.fromRGB(255, 235, 250), rgb(215, 170, 255) }
	},
	{
		["key"] = "Sakura",
		["name"] = "Sakura",
		["chance"] = 750,
		["tier"] = 4,
		["power"] = 2,
		["fx"] = "sakura",
		["colors"] = { Color3.fromRGB(255, 200, 225), rgb(255, 120, 185) }
	},
	{
		["key"] = "Tsunami",
		["name"] = "Tsunami",
		["chance"] = 2000,
		["tier"] = 5,
		["power"] = 2.5,
		["wins"] = 1.3,
		["fx"] = "tsunami",
		["colors"] = { Color3.fromRGB(110, 230, 255), rgb(25, 105, 230) }
	},
	{
		["key"] = "Stardust",
		["name"] = "Stardust",
		["chance"] = 5000,
		["tier"] = 5,
		["power"] = 3,
		["wins"] = 1.3,
		["fx"] = "stardust",
		["colors"] = { Color3.fromRGB(255, 240, 175), rgb(175, 135, 255) }
	},
	{
		["key"] = "Sunflare",
		["name"] = "Sunflare",
		["chance"] = 12000,
		["tier"] = 5,
		["power"] = 3.5,
		["wins"] = 1.5,
		["fx"] = "sunflare",
		["colors"] = { Color3.fromRGB(255, 250, 150), rgb(255, 175, 60) }
	},
	{
		["key"] = "NorthernLights",
		["name"] = "Northern Lights",
		["chance"] = 30000,
		["tier"] = 6,
		["power"] = 4.5,
		["wins"] = 1.8,
		["fx"] = "aurora",
		["colors"] = { Color3.fromRGB(90, 255, 175), Color3.fromRGB(80, 165, 255), rgb(195, 110, 255) }
	},
	{
		["key"] = "BloodMoon",
		["name"] = "Blood Moon",
		["chance"] = 80000,
		["tier"] = 6,
		["power"] = 6,
		["wins"] = 2,
		["fx"] = "bloodmoon",
		["colors"] = { Color3.fromRGB(255, 105, 105), rgb(165, 20, 55) }
	},
	{
		["key"] = "Kaleidoscope",
		["name"] = "Kaleidoscope",
		["chance"] = 200000,
		["tier"] = 7,
		["power"] = 8,
		["wins"] = 3,
		["fx"] = "kaleidoscope",
		["colors"] = {
			Color3.fromRGB(255, 95, 95),
			Color3.fromRGB(255, 220, 70),
			Color3.fromRGB(90, 230, 120),
			Color3.fromRGB(80, 170, 255),
			rgb(210, 110, 255)
		}
	},
	{
		["key"] = "Colossus",
		["name"] = "Colossus",
		["chance"] = 500000,
		["tier"] = 7,
		["power"] = 10,
		["wins"] = 4,
		["fx"] = "colossus",
		["colors"] = { Color3.fromRGB(255, 225, 120), rgb(175, 150, 205) }
	},
	{
		["key"] = "BigBang",
		["name"] = "Big Bang",
		["chance"] = 1000000,
		["tier"] = 7,
		["power"] = 15,
		["wins"] = 6,
		["fx"] = "bigbang",
		["colors"] = {
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(255, 125, 220),
			Color3.fromRGB(120, 205, 255),
			rgb(255, 230, 120)
		}
	}
}
GameData.AURA_DICE = {
	{
		["key"] = "auraGold",
		["name"] = "Gold",
		["luck"] = 100,
		["id"] = 3730428877,
		["robux"] = 19,
		["color"] = Color3.fromRGB(255, 205, 50)
	},
	{
		["key"] = "auraDiamond",
		["name"] = "Diamond",
		["luck"] = 1000,
		["id"] = 3730428886,
		["robux"] = 99,
		["color"] = Color3.fromRGB(70, 215, 255)
	},
	{
		["key"] = "auraCosmic",
		["name"] = "Cosmic",
		["luck"] = 10000,
		["id"] = 3730428891,
		["robux"] = 399,
		["color"] = Color3.fromRGB(170, 90, 255)
	}
}
GameData.SETTINGS = {
	["MusicVolume"] = {
		["default"] = 50,
		["min"] = 0,
		["max"] = 100
	},
	["EffectsVolume"] = {
		["default"] = 100,
		["min"] = 0,
		["max"] = 100
	},
	["PerfMode"] = {
		["default"] = 0,
		["min"] = 0,
		["max"] = 1
	}
}
GameData.PETS = {}
for eggIndex, egg in ipairs(GameData.EGGS) do
	for petIndex, pet in ipairs(egg.pets) do
		pet.egg = eggIndex
		pet.rarity = petIndex
		GameData.PETS[pet.key] = pet
	end
end
for _, pet in ipairs(GameData.RETIRED_PETS) do
	GameData.PETS[pet.key] = pet
end
for _, pet in ipairs(GameData.EXCLUSIVE_PETS) do
	GameData.PETS[pet.key] = pet
end
GameData.QUEST_POTIONS = {"Power", "Wins", "Luck"}
GameData.RarityOrder = {}
for index, rarity in ipairs(GameData.PET_RARITIES) do
	GameData.RarityOrder[index] = rarity.name
end
GameData.AuraRarityOrder = {}
for index, tier in ipairs(GameData.AURA_TIERS) do
	GameData.AuraRarityOrder[index] = tier.name
end
GameData.Inferred = {
	TrainingStandRole = "Stand",
	EggStandOffset = Vector3.new(0, 3, 6),
	TrainingStandLift = 3,
	ThrowStripLift = 3.5,
}
function GameData.worldOf(entry)
	return entry.world or 1
end
function GameData.indicesIn(list, world)
	local result = {}
	for index, entry in ipairs(list) do
		if GameData.worldOf(entry) == world then
			table.insert(result, index)
		end
	end
	return result
end
function GameData.treadmillOpen(index, rebirths, passes)
	local treadmill = GameData.TREADMILLS[index]
	if not treadmill then
		return false
	end
	if not treadmill.robux then
		return treadmill.rebirths <= rebirths
	end
	local bit = bit32.lshift(1, (treadmill.passOf or index) - 1)
	return bit32.btest(passes, bit)
end
function GameData.hasBit(value, position)
	return math.floor(value / 2 ^ (position - 1)) % 2 == 1
end
function GameData.bitSlot(base, position)
	local slot = math.ceil(position / GameData.BIT_SPAN)
	if slot > 1 then
		return base .. slot, position - (slot - 1) * GameData.BIT_SPAN
	end
	return base, position
end
function GameData.hasEntry(getAttribute, base, position)
	local name, bitPosition = GameData.bitSlot(base, position)
	return GameData.hasBit(getAttribute(name) or 0, bitPosition)
end
function GameData.ownsCart(first, index, second, third)
	if 2 * GameData.BIT_SPAN < index then
		return GameData.hasBit(third or 0, index - 2 * GameData.BIT_SPAN)
	elseif GameData.BIT_SPAN < index then
		return GameData.hasBit(second or 0, index - GameData.BIT_SPAN)
	end
	return GameData.hasBit(first, index)
end
function GameData.multiHatch(ownsPass)
	return ownsPass("hatch16") and 16 or (ownsPass("hatch8") and 8 or 3)
end
function GameData.petLimits(ownsPass)
	return GameData.MAX_EQUIPPED_PETS + (ownsPass("equip3") and GameData.EXTRA_EQUIPS or 0), GameData.MAX_PETS + (ownsPass("storage100") and GameData.EXTRA_STORAGE or 0)
end
function GameData.powerForLevel(level)
	if level <= 1 then
		return 0
	end
	local growth = GameData.LEVEL_GROWTH
	return math.floor(GameData.LEVEL_POWER * (growth ^ (level - 1) - 1) / (growth - 1))
end
function GameData.levelFor(power)
	local growth = GameData.LEVEL_GROWTH
	local ratio = 1 + math.max(power, 0) * (growth - 1) / GameData.LEVEL_POWER
	local level = math.floor(math.log(ratio) / math.log(growth)) + 1
	while level > 1 and power < GameData.powerForLevel(level) do
		level = level - 1
	end
	while GameData.powerForLevel(level + 1) <= power do
		level = level + 1
	end
	local base = GameData.powerForLevel(level)
	return level, power - base, GameData.powerForLevel(level + 1) - base
end
function GameData.rebirthPower(rebirths)
	local power = GameData.FIRST_REBIRTH_POWER * GameData.REBIRTH_POWER_GROWTH ^ rebirths
	for _, step in ipairs(GameData.REBIRTH_STEPS) do
		if step.from <= rebirths then
			power = step.power * step.growth ^ (rebirths - step.from)
		end
	end
	return power
end
function GameData.rebirthLevel(rebirths)
	local power = GameData.rebirthPower(rebirths)
	local level = GameData.levelFor(power)
	if GameData.powerForLevel(level) < power then
		level = level + 1
	end
	return level
end
function GameData.world(index)
	local world = GameData.WORLDS[index or 1]
	if world and world.built then
		return world
	end
	return GameData.WORLDS[1]
end
function GameData.isLastWorld(index)
	return GameData.WORLDS[(index or 1) + 1] == nil
end
function GameData.worldsOpen(rebirths)
	local open = 1
	for index, world in ipairs(GameData.WORLDS) do
		if index > 1 then
			if not world.built or rebirths < (world.rebirths or 0) then
				break
			end
			open = index
		end
	end
	return open
end
function GameData.worldOffset(index)
	return Vector3.new(GameData.world(index).x or 0, 0, 0)
end
function GameData.worldAt(position)
	local best, bestDistance = 1, math.huge
	for index, world in ipairs(GameData.WORLDS) do
		if world.built then
			local distance = math.abs(position.X - (world.x or 0))
			if distance < bestDistance then
				best, bestDistance = index, distance
			end
		end
	end
	return best
end
function GameData.inLaunchZone(position, margin)
	local pad = margin or 0
	local offsetX = position.X - GameData.worldOffset(GameData.worldAt(position)).X
	return math.abs(offsetX) <= GameData.TRACK_WIDTH / 2 + pad and position.Z >= -pad and position.Z <= GameData.LAUNCH_ZONE_DEPTH + pad and position.Y < 12 + pad
end
function GameData.gradeAt(charge)
	local total = 0
	for index, grade in ipairs(GameData.THROW_GRADES) do
		total = total + grade.share
		if charge < total then
			return index
		end
	end
	return #GameData.THROW_GRADES
end
function GameData.chargeAt(elapsed)
	local wave = 2 * (math.max(elapsed, 0) / GameData.CHARGE_CYCLE % 1) - 1
	return 1 - math.abs(wave)
end
function GameData.zonesOf(index)
	return GameData.world(index).zones or GameData.ZONES
end
function GameData.metersFor(power, bonus, worldIndex)
	local world = GameData.world(worldIndex)
	local base = world.baseMeters or GameData.BASE_METERS
	local scaled
	if world.exponent then
		scaled = math.max(power, 0) ^ world.exponent
	else
		scaled = math.sqrt(math.max(power, 0))
	end
	local meters = base + (world.perSqrt or 1) * scaled
	local minimum = world.minMeters
	if minimum and meters < 2 * minimum then
		meters = minimum + (meters - base) * minimum / (2 * minimum - base)
	end
	meters = meters * (1 + (bonus or 0))
	if GameData.isLastWorld(worldIndex) then
		return meters
	end
	return math.min(meters, GameData.TRACK_END_METERS)
end
function GameData.winsFor(meters, worldIndex)
	return math.floor(meters * (GameData.world(worldIndex).winsPerMeter or 1))
end
function GameData.bestBoost(rebirths, passes, worldIndex)
	local best = 1
	for index, treadmill in ipairs(GameData.TREADMILLS) do
		if GameData.worldOf(treadmill) <= (worldIndex or 1) and GameData.treadmillOpen(index, rebirths, passes or 0) then
			best = math.max(best, treadmill.boost)
		end
	end
	return best
end
function GameData.eggOpen(egg, now)
	return egg.limitedUntil == nil or now < egg.limitedUntil
end
function GameData.winsEgg(world, position)
	local count = 0
	for index, egg in ipairs(GameData.EGGS) do
		if GameData.worldOf(egg) == world and not (egg.robux or egg.limitedUntil) then
			count = count + 1
			if count == position then
				return index
			end
		end
	end
	return nil
end
function GameData.bestWinsEgg(world)
	for current = world, 1, -1 do
		local bestPrice, bestIndex = -1, nil
		for index, egg in ipairs(GameData.EGGS) do
			if GameData.worldOf(egg) == current and not (egg.robux or egg.limitedUntil or bestPrice >= egg.price) then
				bestPrice = egg.price
				bestIndex = index
			end
		end
		if not bestIndex then
			break
		end
		return bestIndex
	end
	return nil
end
function GameData.hatchWeight(pet, luck)
	if (pet.rarity or 1) >= GameData.LUCKY_RARITY then
		return pet.chance * (luck or 1)
	end
	return pet.chance
end
function GameData.hatchChance(egg, pet, luck)
	local total = 0
	for _, entry in ipairs(egg.pets) do
		total = total + GameData.hatchWeight(entry, luck)
	end
	if total <= 0 then
		return 0
	end
	return GameData.hatchWeight(pet, luck) / total * 100
end
function GameData.auraChances(luck)
	local factor = math.max(luck or 1, 1)
	local count = #GameData.AURAS
	local chances = table.create(count, 0)
	local remaining = 1
	for index = count, 2, -1 do
		local share = remaining * math.min(1, factor / GameData.AURAS[index].chance)
		chances[index] = share
		remaining = remaining - share
	end
	chances[1] = math.max(remaining, 0)
	return chances
end
function GameData.auraBoosts(index)
	local aura = GameData.AURAS[index or 0]
	if aura then
		return aura.power, aura.wins or 1
	end
	return 1, 1
end
function GameData.questBatch(batch)
	if batch < GameData.QUEST_BONUS_BASE then
		return GameData.QUEST_CHAPTERS[batch]
	end
	local cycle = (batch - GameData.QUEST_BONUS_BASE) // 100
	local world = batch % 100
	if not GameData.WORLDS[world] then
		return nil
	end
	local rng = Random.new(cycle * 7919 + world * 104729 + 31337)
	rng:NextNumber()
	local bestEgg = GameData.bestWinsEgg(world)
	local quests = {}
	local builders = {
		function(reward)
			local amounts = {350, 500, 650}
			return {kind = "meters", world = world, amount = amounts[rng:NextInteger(1, #amounts)], reward = reward}
		end,
		function(reward)
			local amounts = {10, 15, 20}
			return {kind = "launches", amount = amounts[rng:NextInteger(1, #amounts)], reward = reward}
		end,
		function(reward)
			local amounts = {10, 15, 20}
			return {kind = "hatch", amount = amounts[rng:NextInteger(1, #amounts)], reward = reward}
		end,
		function(reward)
			local amounts = {3, 5}
			return {kind = "egg", egg = bestEgg, amount = amounts[rng:NextInteger(1, #amounts)], reward = reward}
		end,
	}
	while #quests < 3 do
		local reward
		if #quests == 1 then
			reward = {kind = "egg", best = true, world = world, count = rng:NextInteger(1, 2)}
		else
			local amount = rng:NextInteger(1, 3)
			reward = {kind = "potion", potion = GameData.QUEST_POTIONS[rng:NextInteger(1, #GameData.QUEST_POTIONS)], amount = amount}
		end
		local builder = table.remove(builders, rng:NextInteger(1, #builders))
		table.insert(quests, builder(reward))
	end
	if rng:NextNumber() < GameData.QUEST_SPECIAL_CHANCE then
		local function premium()
			return {kind = "egg", premium = true, count = 1, world = world}
		end
		local specials = {
			{kind = "meters", world = world, amount = 900, special = true, reward = premium()},
			{kind = "launches", amount = 40, special = true, reward = premium()},
			{kind = "hatch", amount = 40, special = true, reward = premium()},
			{kind = "egg", egg = bestEgg, amount = 10, special = true, reward = premium()},
		}
		quests[3] = specials[rng:NextInteger(1, #specials)]
	end
	return {name = "Bonus Quests", world = world, bonus = true, quests = quests}
end
function GameData.questProgress(quest, getAttribute, stored)
	local amount = quest.amount or 1
	if quest.kind == "carts" then
		stored = 0
		for index, cart in ipairs(GameData.CARTS) do
			if GameData.worldOf(cart) >= (quest.world or 1) and GameData.hasEntry(getAttribute, "OwnedCarts", index) then
				stored = stored + 1
			end
		end
	elseif quest.kind == "rebirths" then
		stored = getAttribute("Rebirths") or 0
	end
	return math.min(stored, amount), amount, amount <= stored
end
function GameData.topRebirths(world)
	local top = 0
	for _, treadmill in ipairs(GameData.TREADMILLS) do
		if GameData.worldOf(treadmill) == world and not treadmill.robux then
			top = math.max(top, treadmill.rebirths)
		end
	end
	return top
end

GameData.QUEST_CHAPTERS = {
	{
		["name"] = "Getting Started",
		["world"] = 1,
		["quests"] = {
			{
				["kind"] = "meters",
				["world"] = 1,
				["amount"] = 100,
				["reward"] = {
					["kind"] = "potion",
					["potion"] = "Power",
					["amount"] = 1
				}
			},
			{
				["kind"] = "hatch",
				["amount"] = 5,
				["reward"] = {
					["kind"] = "egg",
					["best"] = true,
					["world"] = 1,
					["count"] = 1
				}
			},
			{
				["kind"] = "carts",
				["world"] = 1,
				["amount"] = 4,
				["reward"] = {
					["kind"] = "potion",
					["potion"] = "Wins",
					["amount"] = 1
				}
			}
		}
	},
	{
		["name"] = "Getting Stronger",
		["world"] = 1,
		["quests"] = {
			{
				["kind"] = "rebirths",
				["amount"] = 2,
				["reward"] = {
					["kind"] = "potion",
					["potion"] = "Power",
					["amount"] = 2
				}
			},
			{
				["kind"] = "egg",
				["amount"] = 3,
				["egg"] = GameData.winsEgg(1, 2),
				["reward"] = {
					["kind"] = "egg",
					["best"] = true,
					["world"] = 1,
					["count"] = 1
				}
			},
			{
				["kind"] = "meters",
				["world"] = 1,
				["amount"] = 350,
				["reward"] = {
					["kind"] = "potion",
					["potion"] = "Luck",
					["amount"] = 1
				}
			}
		}
	},
	{
		["name"] = "Rock Master",
		["world"] = 1,
		["quests"] = {
			{
				["kind"] = "carts",
				["world"] = 1,
				["amount"] = 7,
				["reward"] = {
					["kind"] = "egg",
					["best"] = true,
					["world"] = 1,
					["count"] = 2
				}
			},
			{
				["kind"] = "rebirths",
				["amount"] = GameData.topRebirths(1),
				["reward"] = {
					["kind"] = "potion",
					["potion"] = "Wins",
					["amount"] = 2
				}
			},
			{
				["kind"] = "meters",
				["world"] = 1,
				["amount"] = 900,
				["special"] = true,
				["reward"] = {
					["kind"] = "egg",
					["premium"] = true,
					["world"] = 1,
					["count"] = 1
				}
			}
		}
	}
}
local Remotes = {}
local RemoteSchema = {}
local function defineRemote(name, direction, params, minInterval, status)
	RemoteSchema[name] = {
		path = "ReplicatedStorage.RemoteEvents." .. name,
		kind = "RemoteEvent",
		direction = direction,
		params = params,
		minInterval = minInterval,
		status = status,
	}
end
local function param(name, paramType, values)
	return {name = name, type = paramType, values = values}
end
defineRemote("Analytics", "Client>Server", {param("topic", "string", {"egg", "rebirth", "shop", "prompt"}), param("value", "any")}, 0.5, "partially verified")
defineRemote("LeaveTreadmill", "Client>Server", {}, 0.5, "verified")
defineRemote("BeginThrow", "Client>Server", {param("grade", "number", {1, 2, 3, 4, 5, 6})}, 1, "partially verified")
defineRemote("AutoLaunch", "Client>Server", {param("enabled", "boolean")}, 1, "verified")
defineRemote("Rebirth", "Client>Server", {}, 2, "verified")
defineRemote("AutoRebirth", "Client>Server", {param("enabled", "boolean")}, 1, "verified")
defineRemote("Hatch", "Client>Server", {param("eggIndex", "number"), param("count", "number")}, 1.5, "verified")
defineRemote("PetAction", "Client>Server", {param("action", "string", {"equipBest", "fuseAll", "equip", "unequip", "lock", "unlock", "delete", "fuse", "autoDelete"}), param("petKey", "string")}, 1, "partially verified")
defineRemote("EquipCart", "Client>Server", {param("cartIndex", "number")}, 0.5, "verified")
defineRemote("BuyCart", "Client>Server", {param("cartIndex", "number")}, 0.5, "verified")
defineRemote("Travel", "Client>Server", {param("worldIndex", "number")}, 3, "partially verified")
defineRemote("TrailAction", "Client>Server", {param("action", "string", {"buy", "equip", "unequip"}), param("trailIndex", "number")}, 0.5, "verified")
defineRemote("UsePotion", "Client>Server", {param("potionKey", "string", {"Power", "Wins", "Luck"})}, 1, "verified")
defineRemote("ClaimReward", "Client>Server", {param("kind", "string", {"playtime", "daily"}), param("slot", "number")}, 0.5, "verified")
defineRemote("DevBuy", "Client>Server", {param("productId", "number")}, 1, "partially verified")
defineRemote("Afforded", "Client>Server", {param("kind", "string", {"cart", "egg", "trail"}), param("index", "number")}, 0.1, "verified")
defineRemote("Onboarding", "Client>Server", {}, 0.1, "unverified")
defineRemote("Quest", "Client>Server", {param("action", "string", {"claim"}), param("slot", "number", {1, 2, 3})}, 0.5, "verified")
defineRemote("Group", "Client>Server", {param("action", "string", {"joined"})}, 1, "unverified")
defineRemote("AfkRejoin", "Client>Server", {param("state", "table")}, 1, "partially verified")
defineRemote("Aura", "Client>Server", {param("action", "string", {"roll", "equip", "unequip", "die"}), param("argument", "number|string")}, 1, "verified")
defineRemote("TrainingBonus", "Client>Server", {param("action", "string", {"claim", "buy", "cancel"}), param("id", "number")}, 0.1, "verified")
defineRemote("Offline", "Client>Server", {param("action", "string", {"claim"})}, 1, "verified")
defineRemote("Settings", "Client>Server", {param("name", "string"), param("value", "any")}, 0.5, "partially verified")
defineRemote("Eject", "Client>Server", {}, 0.1, "unverified")
defineRemote("Notify", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("RunStarted", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("RunFinished", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("Rebirthed", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("CartShop", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("Purchased", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("Hatched", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("Rewarded", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("Fused", "Server>Client", {}, 0.1, "found in files, not in spy log")
defineRemote("ChestOpened", "Server>Client", {}, 0.1, "found in files, not in spy log")

local connections = {}
local generation = {}
local lastFire = {}
local notifyTimes = {}
local toggleObjects = {}
local unloaded = false

local state = {
	ready = false,
	master = false,
	toggles = {},
	movementMethod = "Teleport",
	tweenSpeed = 100,
	arrivalDistance = 4,
	moveTimeout = 8,
	usePathfinding = false,
	showMarker = true,
	clickDestination = false,
	returnOrigin = true,
	moveTarget = "Throw Strip",
	throwGrade = 5,
	throwDelay = 1,
	trainSeconds = 20,
	trainPad = "Best Available",
	targetEgg = "Best Affordable",
	hatchDelay = 2,
	claimDelay = 5,
	cartDelay = 3,
	rebirthDelay = 5,
	auraDelay = 3,
	auraReserve = 0,
	petsDelay = 15,
	trailsDelay = 5,
	minPetRarity = 1,
	minAuraRarity = 1,
	skipMoveThrow = false,
	skipMoveHatch = false,
	walkSpeed = 40,
	selectedWorld = 1,
	selectedPotion = "Power",
	lastSpend = 0,
	dirty = true,
	bonusClaimed = {},
	trainBlock = {},
	lastHatched = 0,
	serverThrowOn = false,
	idleHooked = false,
}

local function notifyOnce(key, title, content, cooldown)
	local now = os.clock()
	if notifyTimes[key] and now - notifyTimes[key] < (cooldown or 30) then
		return
	end
	notifyTimes[key] = now
	pcall(function()
		Gui:Notify({Title = title, Content = content, Duration = 4})
	end)
end

local function track(connection)
	connections[#connections + 1] = connection
	return connection
end

local function resolve(root, ...)
	local current = root
	for _, name in ipairs({...}) do
		if typeof(current) ~= "Instance" then
			return nil
		end
		current = current:FindFirstChild(name)
	end
	return current
end

local function fire(remote, ...)
	if typeof(remote) ~= "Instance" then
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
	local character = LocalPlayer.Character
	if not character then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart or humanoid.Health <= 0 then
		return nil, nil, nil
	end
	return character, humanoid, rootPart
end

local function attr(name)
	return LocalPlayer:GetAttribute(name)
end

local function passOwned(key)
	return attr("Pass" .. key) == true
end

local function fireRemote(name, ...)
	if unloaded then
		return false
	end
	local schema = RemoteSchema[name]
	if not schema or schema.status == "unverified" then
		notifyOnce("unverified_" .. name, "Unverified", "Unverified: needs more data")
		return false
	end
	local remote = Remotes[name]
	if not remote then
		notifyOnce("missing_" .. name, "Missing Remote", name .. " was not found")
		return false
	end
	local remaining = schema.minInterval - (os.clock() - (lastFire[name] or 0))
	if remaining > 0 then
		if remaining > 2 then
			return false
		end
		task.wait(remaining)
	end
	lastFire[name] = os.clock()
	local ok = fire(remote, ...)
	return ok
end

local function setLoop(name, isActive, intervalFn, fn)
	generation[name] = (generation[name] or 0) + 1
	local current = generation[name]
	if not isActive or unloaded then
		return
	end
	task.spawn(function()
		while generation[name] == current and not unloaded do
			pcall(fn)
			local interval = 0.2
			local ok, value = pcall(intervalFn)
			if ok and type(value) == "number" then
				interval = value
			end
			task.wait(math.max(0.05, interval) + math.random() * 0.05)
		end
	end)
end

local function rate(remoteName, value)
	return math.max(value, RemoteSchema[remoteName].minInterval)
end

local function spendGate()
	local now = os.clock()
	if now - state.lastSpend < 0.25 then
		return false
	end
	state.lastSpend = now
	return true
end

local function waitUntil(job, predicate, timeout)
	local deadline = os.clock() + timeout
	while os.clock() < deadline do
		if unloaded or (job and job.cancelled) then
			return false
		end
		local ok, result = pcall(predicate)
		if ok and result then
			return true
		end
		task.wait(0.1)
	end
	return false
end

local function formatNumber(value)
	if type(value) ~= "number" then
		return tostring(value)
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return tostring(value)
	end
	if math.abs(value) >= 1e15 then
		return string.format("%.3e", value)
	end
	local whole = value == math.floor(value)
	local text = whole and string.format("%d", value) or string.format("%.3f", value)
	local sign, integer, rest = string.match(text, "^(-?)(%d+)(.*)$")
	if not integer then
		return text
	end
	integer = string.reverse((string.gsub(string.reverse(integer), "(%d%d%d)", "%1,")))
	integer = string.gsub(integer, "^,", "")
	return sign .. integer .. rest
end

local function describeValue(value)
	local kind = type(value)
	if kind == "number" then
		return formatNumber(value)
	elseif kind == "string" or kind == "boolean" then
		return tostring(value)
	end
	return typeof(value)
end

local function resolveRemotes()
	local folder = ReplicatedStorage:WaitForChild("RemoteEvents", 10)
	local found, missing = 0, {}
	for name in pairs(RemoteSchema) do
		local remote = folder and folder:FindFirstChild(name)
		if remote then
			Remotes[name] = remote
			found = found + 1
		else
			table.insert(missing, name)
		end
	end
	table.sort(missing)
	return found, missing
end
local remotesFound, remotesMissing = resolveRemotes()

local function worldLobby(world)
	local map = Workspace:FindFirstChild("Map")
	if not map then
		return nil
	end
	if world ~= 1 then
		map = map:FindFirstChild("World" .. world)
	end
	return map and map:FindFirstChild("Lobby")
end

local function findTrainingStand(index)
	local treadmill = GameData.TREADMILLS[index]
	if not treadmill then
		return nil
	end
	local world = GameData.worldOf(treadmill)
	local area = resolve(worldLobby(world), "TrainingArea")
	if not area then
		return nil
	end
	local slots = GameData.indicesIn(GameData.TREADMILLS, world)
	for _, model in ipairs(area:GetChildren()) do
		local slot = model:GetAttribute("Slot")
		if model:IsA("Model") and type(slot) == "number" and slots[slot] == index then
			for _, descendant in ipairs(model:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant:GetAttribute("Role") == GameData.Inferred.TrainingStandRole then
					return descendant
				end
			end
		end
	end
	return nil
end

local function findEggStand(eggIndex)
	local egg = GameData.EGGS[eggIndex]
	if not egg then
		return nil
	end
	local area = resolve(worldLobby(GameData.worldOf(egg)), "EggArea")
	if not area then
		return nil
	end
	for _, model in ipairs(area:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("Slot") == egg.slot then
			return model
		end
	end
	return nil
end

local function findThrowStrip(world)
	return resolve(worldLobby(world), "ThrowStrip", "Strip")
end

local engine = {tween = nil, marker = nil}

local function ensureMarker()
	if engine.marker and engine.marker.Parent then
		return engine.marker
	end
	local marker = Instance.new("Part")
	marker.Name = "DestinationMarker"
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.Material = Enum.Material.Neon
	marker.Shape = Enum.PartType.Ball
	marker.Size = Vector3.new(1.5, 1.5, 1.5)
	marker.Color = Color3.fromRGB(80, 220, 255)
	marker.Transparency = 1
	marker.Parent = Workspace
	engine.marker = marker
	return marker
end

local function showMarker(position)
	if not state.showMarker then
		return
	end
	local marker = ensureMarker()
	marker.Position = position
	marker.Transparency = 0.2
end

local function hideMarker()
	if engine.marker and engine.marker.Parent then
		engine.marker.Transparency = 1
	end
end

function engine.release()
	if engine.tween then
		pcall(function()
			engine.tween:Cancel()
			engine.tween:Destroy()
		end)
		engine.tween = nil
	end
	local _, humanoid, rootPart = getCharacter()
	if humanoid and rootPart then
		pcall(function()
			humanoid:MoveTo(rootPart.Position)
		end)
	end
end

local function flatDistance(a, b)
	return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude
end

local function hasArrived(position)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	return flatDistance(rootPart.Position, position) <= state.arrivalDistance and math.abs(rootPart.Position.Y - position.Y) < 10
end

local function teleportTo(position, job, faceNegativeZ)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	if faceNegativeZ then
		rootPart.CFrame = CFrame.lookAt(position, position - Vector3.new(0, 0, 1))
	else
		rootPart.CFrame = CFrame.new(position)
	end
	rootPart.AssemblyLinearVelocity = Vector3.zero
	return true
end

local function tweenTo(position, job)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	if engine.tween then
		pcall(function()
			engine.tween:Cancel()
			engine.tween:Destroy()
		end)
		engine.tween = nil
	end
	local distance = (rootPart.Position - position).Magnitude
	local duration = math.max(0.05, distance / math.max(state.tweenSpeed, 1))
	local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
	engine.tween = tween
	local finished = false
	local completedConnection = tween.Completed:Connect(function()
		finished = true
	end)
	tween:Play()
	local deadline = os.clock() + duration + 2
	while not finished and os.clock() < deadline do
		if unloaded or (job and job.cancelled) or not getCharacter() then
			break
		end
		task.wait(0.03)
	end
	completedConnection:Disconnect()
	if engine.tween == tween then
		engine.release()
	end
	return finished and not (job and job.cancelled)
end

local function walkTo(position, job)
	local _, humanoid, rootPart = getCharacter()
	if not humanoid then
		return false
	end
	local deadline = os.clock() + state.moveTimeout
	local waypoints = nil
	if state.usePathfinding then
		local path = PathfindingService:CreatePath()
		local ok = pcall(function()
			path:ComputeAsync(rootPart.Position, position)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			waypoints = path:GetWaypoints()
		end
	end
	local lastIssue = 0
	local waypointIndex = 1
	while os.clock() < deadline do
		if unloaded or (job and job.cancelled) then
			engine.release()
			return false
		end
		local _, currentHumanoid, currentRoot = getCharacter()
		if not currentHumanoid then
			return false
		end
		if hasArrived(position) then
			engine.release()
			return true
		end
		local target = position
		if waypoints and waypoints[waypointIndex] then
			local waypoint = waypoints[waypointIndex]
			target = waypoint.Position
			if flatDistance(currentRoot.Position, target) < 3 then
				waypointIndex = waypointIndex + 1
				lastIssue = 0
			elseif waypoint.Action == Enum.PathWaypointAction.Jump then
				currentHumanoid.Jump = true
			end
		end
		if os.clock() - lastIssue >= 1.5 or waypoints then
			lastIssue = os.clock()
			currentHumanoid:MoveTo(target)
		end
		task.wait(0.1)
	end
	engine.release()
	return tweenTo(position, job)
end

local function moveTo(position, job, faceNegativeZ)
	local method = state.movementMethod
	local ok, result = pcall(function()
		if method == "Teleport" then
			return teleportTo(position, job, faceNegativeZ)
		elseif method == "Tween" then
			return tweenTo(position, job)
		end
		return walkTo(position, job)
	end)
	if ok then
		return result == true
	end
	return false
end

local scheduler = {queue = {}, current = nil, busy = false, wasBusy = false, origin = nil, idleSince = os.clock(), served = {}}

local function jobKey(owner, target)
	return owner .. ":" .. tostring(target)
end

local function submitJob(job)
	job.key = job.key or jobKey(job.owner, "")
	job.submitted = os.clock()
	job.cancelled = false
	if scheduler.current and scheduler.current.key == job.key and not scheduler.current.cancelled then
		return false
	end
	for _, queued in ipairs(scheduler.queue) do
		if queued.key == job.key then
			return false
		end
	end
	if job.owner == "ManualClick" then
		for index = #scheduler.queue, 1, -1 do
			if scheduler.queue[index].owner == "ManualClick" then
				table.remove(scheduler.queue, index)
			end
		end
	end
	if job.priority >= 100 and scheduler.current and scheduler.current.owner ~= job.owner then
		local running = scheduler.current
		running.cancelled = true
		if not running.requeued and not running.finished then
			table.insert(scheduler.queue, {
				owner = running.owner, key = running.key, priority = running.priority, timeout = running.timeout,
				run = running.run, cleanup = running.cleanup, requeued = true, submitted = os.clock(), cancelled = false,
			})
		end
	end
	table.insert(scheduler.queue, job)
	return true
end

local function removeJobsByOwner(owner)
	for index = #scheduler.queue, 1, -1 do
		if scheduler.queue[index].owner == owner then
			table.remove(scheduler.queue, index)
		end
	end
	if scheduler.current and scheduler.current.owner == owner then
		scheduler.current.cancelled = true
	end
end

local function pickJob()
	local bestIndex, bestScore, bestServed = nil, -math.huge, math.huge
	local now = os.clock()
	for index, job in ipairs(scheduler.queue) do
		local score = job.priority + math.min((now - job.submitted) / 10, 15)
		local served = scheduler.served[job.owner] or 0
		if score > bestScore + 0.001 or (math.abs(score - bestScore) <= 0.001 and served < bestServed) then
			bestIndex, bestScore, bestServed = index, score, served
		end
	end
	if bestIndex then
		return table.remove(scheduler.queue, bestIndex)
	end
	return nil
end

local function runJob(job)
	scheduler.busy = true
	scheduler.current = job
	scheduler.served[job.owner] = os.clock()
	local finished = false
	local thread = task.spawn(function()
		pcall(job.run, job)
		finished = true
	end)
	local deadline = os.clock() + job.timeout
	while not finished and not job.cancelled and os.clock() < deadline and not unloaded do
		if not getCharacter() then
			break
		end
		task.wait(0.05)
	end
	if not finished then
		job.cancelled = true
		pcall(task.cancel, thread)
	end
	engine.release()
	if job.cleanup then
		pcall(job.cleanup, job)
	end
	job.finished = true
	scheduler.current = nil
	scheduler.busy = false
	scheduler.idleSince = os.clock()
end

local function schedulerTick()
	if scheduler.busy then
		return
	end
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return
	end
	local job = pickJob()
	if not job then
		if scheduler.wasBusy and os.clock() - scheduler.idleSince >= 4 then
			scheduler.wasBusy = false
			local origin = scheduler.origin
			scheduler.origin = nil
			if origin and state.returnOrigin and attr("Activity") == nil then
				moveTo(origin.Position, nil, false)
			end
		end
		return
	end
	if not scheduler.wasBusy then
		scheduler.origin = rootPart.CFrame
		scheduler.wasBusy = true
	end
	runJob(job)
end

local controller = {registrations = {}, humanoid = nil, originalWalkSpeed = nil}

function controller.register(feature, properties)
	controller.registrations[feature] = properties
end

function controller.unregister(feature)
	controller.registrations[feature] = nil
end

function controller.restore()
	local _, humanoid = getCharacter()
	if humanoid and controller.humanoid == humanoid and controller.originalWalkSpeed ~= nil then
		humanoid.WalkSpeed = controller.originalWalkSpeed
	end
	controller.originalWalkSpeed = nil
end

function controller.apply()
	local _, humanoid = getCharacter()
	if not humanoid then
		return
	end
	if controller.humanoid ~= humanoid then
		controller.humanoid = humanoid
		controller.originalWalkSpeed = nil
	end
	local desired = nil
	for _, properties in pairs(controller.registrations) do
		if properties.WalkSpeed then
			desired = math.max(desired or 0, properties.WalkSpeed)
		end
	end
	if desired then
		if controller.originalWalkSpeed == nil then
			controller.originalWalkSpeed = humanoid.WalkSpeed
		end
		humanoid.WalkSpeed = desired
	elseif controller.originalWalkSpeed ~= nil then
		humanoid.WalkSpeed = controller.originalWalkSpeed
		controller.originalWalkSpeed = nil
	end
end

local function startInfrastructure()
	setLoop("MovementScheduler", true, function() return 0.1 end, schedulerTick)
	setLoop("CharacterController", true, function() return 0.25 end, controller.apply)
end

local modules = {}
local ProgressChain = {"Claim", "Bonus", "Throw", "Train", "Carts", "Hatch", "Trails", "Pets", "Rebirth"}

local function enabled(name)
	local inChain = false
	for _, entry in ipairs(ProgressChain) do
		if entry == name then
			inChain = true
		end
	end
	return state.toggles[name] == true or (state.master and inChain)
end

local function refreshModule(name)
	local definition = modules[name]
	if not definition or not definition.tick then
		return
	end
	setLoop(name, enabled(name), definition.interval, definition.tick)
end

local function dataReady()
	return attr("DataLoaded") == true and attr("IntroPlaying") ~= true
end

local function currentWorld()
	return attr("World") or 1
end

local function ownedCart(index)
	return GameData.ownsCart(attr("OwnedCarts") or 1, index, attr("OwnedCarts2"), attr("OwnedCarts3"))
end

local function petStorageFree()
	local counted = 0
	local raw = attr("Pets") or "{}"
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(decoded) == "table" then
		for _, amount in pairs(decoded) do
			counted = counted + (type(amount) == "number" and amount or 0)
		end
	end
	local _, maximum = GameData.petLimits(passOwned)
	return maximum - counted
end

local function eggQualifies(egg)
	for _, pet in ipairs(egg.pets) do
		if (pet.rarity or 0) >= state.minPetRarity then
			return true
		end
	end
	return false
end

local function pickHatch()
	local wins = attr("Wins") or 0
	local world = currentWorld()
	local worlds = attr("Worlds") or 1
	local chosen = nil
	if state.targetEgg ~= "Best Affordable" then
		for index, egg in ipairs(GameData.EGGS) do
			if egg.key == state.targetEgg then
				chosen = index
			end
		end
	else
		local bestPrice = -1
		for index, egg in ipairs(GameData.EGGS) do
			if not egg.robux and not egg.special and GameData.worldOf(egg) == world and egg.price <= wins and egg.price > bestPrice and eggQualifies(egg) then
				bestPrice = egg.price
				chosen = index
			end
		end
	end
	if not chosen then
		return nil, nil, "No egg available"
	end
	local egg = GameData.EGGS[chosen]
	if egg.robux then
		return nil, nil, "Robux egg"
	end
	if GameData.worldOf(egg) > worlds or GameData.worldOf(egg) ~= world then
		return nil, nil, "Egg is in another world"
	end
	if not eggQualifies(egg) then
		return nil, nil, "Below minimum rarity"
	end
	local count = math.min(GameData.multiHatch(passOwned), math.floor(wins / egg.price), petStorageFree())
	if count < 1 then
		return nil, nil, "Cannot afford or storage full"
	end
	return chosen, count, nil
end

local function hatchJob(job)
	local eggIndex, count = job.eggIndex, job.count
	if not state.skipMoveHatch then
		local stand = findEggStand(eggIndex)
		if not stand then
			notifyOnce("nostand", "Egg Stand", "Egg stand not found in the current world")
			return
		end
		local target = stand:GetPivot().Position + GameData.Inferred.EggStandOffset
		if not moveTo(target, job, false) then
			return
		end
	end
	if not waitUntil(job, function() return attr("Activity") == nil end, 5) then
		return
	end
	local before = state.lastHatched
	if fireRemote("Hatch", eggIndex, count) then
		waitUntil(job, function() return state.lastHatched > before end, 4)
		task.wait(GameData.HATCH_COOLDOWN)
	end
end

local function hatchTick()
	if not dataReady() then
		return
	end
	local eggIndex, count, reason = pickHatch()
	if not eggIndex then
		if reason == "Egg is in another world" or reason == "Robux egg" then
			notifyOnce("hatchreason", "Auto Hatch", reason)
		end
		return
	end
	if not spendGate() then
		return
	end
	if state.skipMoveHatch then
		hatchJob({eggIndex = eggIndex, count = count, cancelled = false})
		return
	end
	submitJob({owner = "Hatch", key = jobKey("Hatch", eggIndex), priority = 20, timeout = 20, eggIndex = eggIndex, count = count, run = hatchJob})
end

local function throwJob(job)
	local world = currentWorld()
	local grade = state.throwGrade
	if attr("Activity") == "Launch" then
		waitUntil(job, function() return attr("Activity") ~= "Launch" end, 20)
	end
	if not state.skipMoveThrow then
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return
		end
		if not GameData.inLaunchZone(rootPart.Position) then
			local strip = findThrowStrip(world)
			if not strip then
				notifyOnce("nostrip", "Auto Throw", "Throw strip not found in the current world")
				return
			end
			local target = strip.Position + Vector3.new(0, GameData.Inferred.ThrowStripLift, 0)
			if not moveTo(target, job, true) then
				return
			end
		end
		local _, _, afterRoot = getCharacter()
		if not afterRoot or not GameData.inLaunchZone(afterRoot.Position) then
			notifyOnce("nozone", "Auto Throw", "Character is not inside the launch zone")
			return
		end
	end
	if attr("Activity") ~= nil then
		return
	end
	if fireRemote("BeginThrow", grade) then
		waitUntil(job, function() return attr("Activity") == "Launch" end, 3)
		waitUntil(job, function() return attr("Activity") ~= "Launch" end, 25)
	end
end

local function throwTick()
	if not dataReady() or attr("AutoLaunch") == true then
		return
	end
	if state.skipMoveThrow then
		local _, _, rootPart = getCharacter()
		if rootPart and attr("Activity") == nil and GameData.inLaunchZone(rootPart.Position) then
			fireRemote("BeginThrow", state.throwGrade)
		end
		return
	end
	submitJob({owner = "Throw", key = jobKey("Throw", currentWorld()), priority = 30, timeout = 45, run = throwJob})
end

local function trainPadIndex()
	local rebirths = attr("Rebirths") or 0
	local passes = attr("TreadmillPasses") or 0
	local world = currentWorld()
	local now = os.clock()
	if state.trainPad ~= "Best Available" then
		local index = tonumber(string.match(state.trainPad, "^#(%d+)"))
		if index and GameData.treadmillOpen(index, rebirths, passes) and GameData.worldOf(GameData.TREADMILLS[index]) == world then
			return index
		end
		return nil
	end
	local bestIndex, bestBoost = nil, -1
	for index, treadmill in ipairs(GameData.TREADMILLS) do
		if GameData.worldOf(treadmill) == world and GameData.treadmillOpen(index, rebirths, passes) and treadmill.boost > bestBoost and (state.trainBlock[index] or 0) < now then
			bestIndex, bestBoost = index, treadmill.boost
		end
	end
	return bestIndex
end

local function leaveTreadmill()
	if attr("Activity") == "Treadmill" then
		fireRemote("LeaveTreadmill")
	end
end

local function trainJob(job)
	local index = job.padIndex
	local stand = findTrainingStand(index)
	if not stand then
		state.trainBlock[index] = os.clock() + 60
		notifyOnce("nostand_train", "Auto Train", "Training stand not found")
		return
	end
	if attr("Activity") ~= nil then
		leaveTreadmill()
		waitUntil(job, function() return attr("Activity") == nil end, 3)
	end
	local target = stand.Position + Vector3.new(0, stand.Size.Y / 2 + GameData.Inferred.TrainingStandLift, 0)
	if not moveTo(target, job, false) then
		return
	end
	if not waitUntil(job, function() return attr("Activity") == "Treadmill" end, 6) then
		state.trainBlock[index] = os.clock() + 60
		notifyOnce("train_fail", "Auto Train", "Could not start training on this pad")
		return
	end
	local started = os.clock()
	waitUntil(job, function() return os.clock() - started >= state.trainSeconds end, state.trainSeconds + 1)
end

local function trainTick()
	if not dataReady() or attr("Activity") == "Launch" then
		return
	end
	local index = trainPadIndex()
	if not index then
		notifyOnce("nopad", "Auto Train", "No open training pad in this world")
		return
	end
	submitJob({owner = "Train", key = jobKey("Train", index), priority = 30, timeout = state.trainSeconds + 20, padIndex = index, run = trainJob, cleanup = leaveTreadmill})
end

local function claimTick()
	if not dataReady() then
		return
	end
	if attr("TutorialDone") == true and (attr("Today") or 0) > (attr("DailyLast") or 0) then
		fireRemote("ClaimReward", "daily")
	end
	local started = attr("SessionStart")
	if type(started) == "number" then
		local elapsed = Workspace:GetServerTimeNow() - started
		local claimed = attr("PlaytimeClaimed") or 0
		for slot, reward in ipairs(GameData.PLAYTIME_REWARDS) do
			if not GameData.hasBit(claimed, slot) and reward.minutes * 60 <= elapsed then
				fireRemote("ClaimReward", "playtime", slot)
				break
			end
		end
	end
	local batch = attr("QuestBatch")
	if type(batch) == "number" and batch > 0 then
		local definition = GameData.questBatch(batch)
		local claimedMask = attr("QuestClaimed")
		claimedMask = type(claimedMask) == "number" and claimedMask or 0
		if definition then
			for slot, quest in ipairs(definition.quests) do
				local stored = attr("Quest" .. slot)
				stored = type(stored) == "number" and stored or 0
				local _, _, complete = GameData.questProgress(quest, attr, stored)
				if complete and not GameData.hasBit(claimedMask, slot) then
					fireRemote("Quest", "claim", slot)
					break
				end
			end
		end
	end
	if type(attr("OfflinePower")) == "number" then
		fireRemote("Offline", "claim")
	end
end

local function cartsTick()
	if not dataReady() then
		return
	end
	local wins = attr("Wins") or 0
	local worlds = attr("Worlds") or 1
	local bestBuy, bestPower = nil, -1
	for index, cart in ipairs(GameData.CARTS) do
		if not cart.pass and not ownedCart(index) and GameData.worldOf(cart) <= worlds and cart.price <= wins and (cart.power or 0) > bestPower then
			bestBuy, bestPower = index, cart.power or 0
		end
	end
	if bestBuy and spendGate() then
		fireRemote("BuyCart", bestBuy)
		return
	end
	local bestOwned, ownedPower = nil, -1
	for index, cart in ipairs(GameData.CARTS) do
		if not cart.pass and ownedCart(index) and (cart.power or 0) > ownedPower then
			bestOwned, ownedPower = index, cart.power or 0
		end
	end
	if bestOwned and (attr("EquippedCart") or 1) ~= bestOwned then
		fireRemote("EquipCart", bestOwned)
	end
end

local function rebirthReady()
	local level = GameData.levelFor(attr("Power") or 0)
	return level >= GameData.rebirthLevel(attr("Rebirths") or 0)
end

local function rebirthTick()
	if dataReady() and rebirthReady() and spendGate() then
		fireRemote("Rebirth")
	end
end

local function trailsTick()
	if not dataReady() then
		return
	end
	local wins = attr("Wins") or 0
	local ownedMask = attr("OwnedTrails") or 0
	local bestBuy, buyBoost = nil, -1
	local bestOwned, ownedBoost = nil, -1
	for index, trail in ipairs(GameData.TRAILS) do
		local owned
		if trail.pass then
			owned = passOwned(trail.pass)
		else
			owned = GameData.hasBit(ownedMask, index)
		end
		if owned and trail.boost > ownedBoost then
			bestOwned, ownedBoost = index, trail.boost
		elseif not owned and trail.price and not trail.pass and not trail.daily and trail.price <= wins and trail.boost > buyBoost then
			bestBuy, buyBoost = index, trail.boost
		end
	end
	if bestBuy and spendGate() then
		fireRemote("TrailAction", "buy", bestBuy)
		return
	end
	if bestOwned and (attr("EquippedTrail") or 0) ~= bestOwned then
		fireRemote("TrailAction", "equip", bestOwned)
	end
end

local function petsTick()
	if dataReady() then
		fireRemote("PetAction", "equipBest")
	end
end

local function auraRollTick()
	if dataReady() and (attr("Wins") or 0) >= GameData.AURA_ROLL_PRICE + state.auraReserve and spendGate() then
		fireRemote("Aura", "roll")
	end
end

local function auraEquipTick()
	if not dataReady() then
		return
	end
	local owned = attr("OwnedAuras") or 0
	local bestIndex, bestPower = nil, -1
	for index, aura in ipairs(GameData.AURAS) do
		if GameData.hasBit(owned, index) and aura.tier >= state.minAuraRarity and aura.power > bestPower then
			bestIndex, bestPower = index, aura.power
		end
	end
	if bestIndex and (attr("EquippedAura") or 0) ~= bestIndex then
		fireRemote("Aura", "equip", bestIndex)
	end
end

local function serverThrowTick()
	if not dataReady() then
		return
	end
	if not passOwned("autoLaunch") then
		notifyOnce("nopass_launch", "Server Auto Throw", "Requires the Auto Launch pass")
		return
	end
	if attr("AutoLaunch") ~= true then
		fireRemote("AutoLaunch", true)
	end
end

local function defineModule(name, tick, intervalFn)
	modules[name] = {tick = tick, interval = intervalFn}
end
defineModule("Claim", claimTick, function() return rate("ClaimReward", state.claimDelay) end)
defineModule("Throw", throwTick, function() return rate("BeginThrow", state.throwDelay) end)
defineModule("Train", trainTick, function() return 1 end)
defineModule("Carts", cartsTick, function() return rate("BuyCart", state.cartDelay) end)
defineModule("Hatch", hatchTick, function() return rate("Hatch", state.hatchDelay) end)
defineModule("Trails", trailsTick, function() return rate("TrailAction", state.trailsDelay) end)
defineModule("Pets", petsTick, function() return rate("PetAction", state.petsDelay) end)
defineModule("Rebirth", rebirthTick, function() return rate("Rebirth", state.rebirthDelay) end)
defineModule("AuraRoll", auraRollTick, function() return rate("Aura", math.max(state.auraDelay, GameData.AURA_ROLL_COOLDOWN)) end)
defineModule("AuraEquip", auraEquipTick, function() return rate("Aura", 3) end)
defineModule("ServerThrow", serverThrowTick, function() return 3 end)

local bonusTiers = {}
for _, tier in ipairs(GameData.TRAINING_BONUSES) do
	bonusTiers[tier.times] = tier
end
if Remotes.TrainingBonus then
	track(Remotes.TrainingBonus.OnClientEvent:Connect(function(kind, id, times)
		if kind ~= "spawn" or type(id) ~= "number" or type(times) ~= "number" then
			return
		end
		if not enabled("Bonus") or attr("Activity") ~= "Treadmill" or state.bonusClaimed[id] then
			return
		end
		local tier = bonusTiers[times]
		if not tier or tier.product then
			return
		end
		state.bonusClaimed[id] = true
		task.spawn(function()
			task.wait(0.15 + math.random() * 0.2)
			fireRemote("TrainingBonus", "claim", id)
		end)
	end))
end
if Remotes.Hatched then
	track(Remotes.Hatched.OnClientEvent:Connect(function()
		state.lastHatched = os.clock()
	end))
end

local statistics = {folder = nil, folderConnections = {}}
local leaderstatsParagraph, attributesParagraph, goalParagraph

local function disconnectFolder()
	for _, connection in ipairs(statistics.folderConnections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(statistics.folderConnections)
end

local function connectStat(child)
	if child:IsA("ValueBase") then
		table.insert(statistics.folderConnections, child.Changed:Connect(function()
			state.dirty = true
		end))
	end
end

local function rebuildStatListeners()
	local folder = LocalPlayer:FindFirstChild("leaderstats")
	if folder == statistics.folder then
		return
	end
	disconnectFolder()
	statistics.folder = folder
	state.dirty = true
	if not folder then
		return
	end
	table.insert(statistics.folderConnections, folder.ChildAdded:Connect(function(child)
		connectStat(child)
		state.dirty = true
	end))
	table.insert(statistics.folderConnections, folder.ChildRemoved:Connect(function()
		state.dirty = true
	end))
	for _, child in ipairs(folder:GetChildren()) do
		connectStat(child)
	end
end

local function renderLeaderstats()
	local folder = statistics.folder
	if not folder then
		return "No data"
	end
	local lines = {}
	for _, child in ipairs(folder:GetChildren()) do
		local value = child:IsA("ValueBase") and child.Value or nil
		table.insert(lines, {name = child.Name, text = child.Name .. ": " .. describeValue(value)})
	end
	if #lines == 0 then
		return "No data"
	end
	table.sort(lines, function(a, b) return a.name < b.name end)
	local out = {}
	for _, line in ipairs(lines) do
		table.insert(out, line.text)
	end
	return table.concat(out, "\n")
end

local function renderAttributes()
	local lines = {}
	for name, value in pairs(LocalPlayer:GetAttributes()) do
		table.insert(lines, {name = name, text = name .. ": " .. describeValue(value)})
	end
	if #lines == 0 then
		return "No data"
	end
	table.sort(lines, function(a, b) return a.name < b.name end)
	local out = {}
	for _, line in ipairs(lines) do
		table.insert(out, line.text)
	end
	return table.concat(out, "\n")
end

local function statisticsTick()
	rebuildStatListeners()
	if not state.dirty then
		return
	end
	state.dirty = false
	if leaderstatsParagraph then
		leaderstatsParagraph:SetContent(renderLeaderstats())
	end
	if attributesParagraph then
		attributesParagraph:SetContent(renderAttributes())
	end
end

local function nextGoalText()
	local lines = {}
	local rebirths = attr("Rebirths") or 0
	local power = attr("Power") or 0
	local wins = attr("Wins") or 0
	local worlds = attr("Worlds") or 1
	local requiredLevel = GameData.rebirthLevel(rebirths)
	local level = GameData.levelFor(power)
	local neededPower = GameData.powerForLevel(requiredLevel)
	table.insert(lines, "Rebirth " .. formatNumber(rebirths + 1) .. ": level " .. formatNumber(level) .. " / " .. formatNumber(requiredLevel) .. ", power left " .. formatNumber(math.max(0, neededPower - power)))
	for index, treadmill in ipairs(GameData.TREADMILLS) do
		if not treadmill.robux and treadmill.rebirths > rebirths then
			table.insert(lines, "Treadmill #" .. index .. " (x" .. formatNumber(treadmill.boost) .. "): rebirths " .. formatNumber(rebirths) .. " / " .. formatNumber(treadmill.rebirths) .. ", left " .. formatNumber(treadmill.rebirths - rebirths))
			break
		end
	end
	local nextWorld = GameData.WORLDS[worlds + 1]
	if nextWorld and nextWorld.built then
		local needed = nextWorld.rebirths or 0
		table.insert(lines, nextWorld.name .. ": rebirths " .. formatNumber(rebirths) .. " / " .. formatNumber(needed) .. ", left " .. formatNumber(math.max(0, needed - rebirths)))
	end
	local cheapest, cheapestPrice = nil, math.huge
	for index, cart in ipairs(GameData.CARTS) do
		if not cart.pass and not ownedCart(index) and GameData.worldOf(cart) <= worlds and cart.price < cheapestPrice then
			cheapest, cheapestPrice = index, cart.price
		end
	end
	if cheapest then
		local cart = GameData.CARTS[cheapest]
		table.insert(lines, "Rock " .. cart.name .. ": wins " .. formatNumber(wins) .. " / " .. formatNumber(cart.price) .. ", left " .. formatNumber(math.max(0, cart.price - wins)))
	end
	local eggIndex = pickHatch()
	local targetEgg = nil
	if state.targetEgg ~= "Best Affordable" then
		for index, egg in ipairs(GameData.EGGS) do
			if egg.key == state.targetEgg then
				targetEgg = egg
			end
		end
	elseif eggIndex then
		targetEgg = GameData.EGGS[eggIndex]
	end
	if targetEgg and targetEgg.price then
		table.insert(lines, "Egg " .. targetEgg.name .. ": wins " .. formatNumber(wins) .. " / " .. formatNumber(targetEgg.price) .. ", left " .. formatNumber(math.max(0, targetEgg.price - wins)))
	end
	return table.concat(lines, "\n")
end

local function goalTick()
	if goalParagraph then
		goalParagraph:SetContent(nextGoalText())
	end
end

local clickState = {lastNotify = 0}

local function submitMoveJob(owner, priority, position, faceNegativeZ)
	submitJob({
		owner = owner, key = jobKey(owner, ""), priority = priority, timeout = state.moveTimeout + 15,
		run = function(job)
			showMarker(position)
			moveTo(position, job, faceNegativeZ)
		end,
		cleanup = hideMarker,
	})
end

local function onClickInput(input, gameProcessed)
	if not state.clickDestination or gameProcessed then
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local ray
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local location = UserInputService:GetMouseLocation()
		ray = camera:ViewportPointToRay(location.X, location.Y)
	elseif input.UserInputType == Enum.UserInputType.Touch then
		ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
	else
		return
	end
	local character, humanoid, rootPart = getCharacter()
	if not character then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	local valid = result ~= nil and math.abs(result.Position.X) < 100000 and result.Position.Y > -500
	if not valid then
		if os.clock() - clickState.lastNotify > 4 then
			clickState.lastNotify = os.clock()
			notifyOnce("novalid", "Click Destination", "No valid destination", 4)
		end
		return
	end
	local lift = humanoid.HipHeight + rootPart.Size.Y / 2
	submitMoveJob("ManualClick", 100, result.Position + Vector3.new(0, lift, 0), false)
end
track(UserInputService.InputBegan:Connect(onClickInput))

if LocalPlayer.Idled then
	track(LocalPlayer.Idled:Connect(function()
		if state.toggles.AntiAfk then
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))
end
track(LocalPlayer.AttributeChanged:Connect(function()
	state.dirty = true
end))
track(LocalPlayer.ChildAdded:Connect(function()
	rebuildStatListeners()
end))

local function addToggle(tab, name, description, flag, key, onChange)
	local object = tab:CreateToggle({
		Name = name,
		Description = description,
		Flag = flag,
		CurrentValue = false,
		Callback = function(value)
			state.toggles[key] = value == true
			if onChange and onChange(value == true) == false then
				state.toggles[key] = false
			end
			refreshModule(key)
		end,
	})
	toggleObjects[key] = object
	return object
end

local function addPlainToggle(tab, name, description, flag, default, apply)
	return tab:CreateToggle({
		Name = name,
		Description = description,
		Flag = flag,
		CurrentValue = default,
		Callback = function(value)
			apply(value == true)
		end,
	})
end

local function addSlider(tab, name, description, flag, range, increment, default, suffix, apply)
	return tab:CreateSlider({
		Name = name,
		Description = description,
		Range = range,
		Increment = increment,
		CurrentValue = default,
		Suffix = suffix,
		Flag = flag,
		Callback = function(value)
			apply(value)
		end,
	})
end

local function addDropdown(tab, name, description, flag, options, default, apply)
	local object = tab:CreateDropdown({
		Name = name,
		Description = description,
		Options = options,
		CurrentOption = default,
		MultipleOptions = false,
		Flag = flag,
		Callback = function(option)
			if type(option) == "string" then
				apply(option)
			end
		end,
	})
	local current = object.State()
	if type(current) == "string" then
		apply(current)
	end
	return object
end

local function addButton(tab, name, description, label, callback)
	local busy = false
	return tab:CreateButton({
		Name = name,
		Description = description,
		Interact = label,
		Callback = function()
			if busy then
				return
			end
			busy = true
			pcall(callback)
			task.delay(0.5, function()
				busy = false
			end)
		end,
	})
end

local function positionOf(list, value)
	for index, entry in ipairs(list) do
		if entry == value then
			return index
		end
	end
	return 1
end

local eggOptions = {"Best Affordable"}
local eggKeyByLabel = {}
for _, egg in ipairs(GameData.EGGS) do
	if not egg.robux and not egg.special then
		local label = egg.name .. " (World " .. GameData.worldOf(egg) .. ", " .. formatNumber(egg.price) .. " Wins)"
		table.insert(eggOptions, label)
		eggKeyByLabel[label] = egg.key
	end
end
local padOptions = {"Best Available"}
for index, treadmill in ipairs(GameData.TREADMILLS) do
	if not treadmill.robux then
		table.insert(padOptions, "#" .. index .. " x" .. formatNumber(treadmill.boost) .. " (World " .. GameData.worldOf(treadmill) .. ", " .. treadmill.rebirths .. " Rebirths)")
	end
end
local gradeOptions = {}
for _, grade in ipairs(GameData.THROW_GRADES) do
	table.insert(gradeOptions, grade.name)
end
local worldOptions = {}
for index, world in ipairs(GameData.WORLDS) do
	if world.built then
		table.insert(worldOptions, index .. " - " .. world.title)
	end
end

local statsTab = Window:CreateTab("Statistics", 4483362458)
local farmTab = Window:CreateTab("Auto Farm", 4483362458)
local trainTab = Window:CreateTab("Training", 4483362458)
local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
local shopTab = Window:CreateTab("Shop and Eggs", 4483362458)
local teleportTab = Window:CreateTab("Teleport", 4483362458)
local utilsTab = Window:CreateTab("Utils", 4483362458)
local experimentalTab = Window:CreateTab("Experimental", 4483362458)
local tabs = {statsTab, farmTab, trainTab, progressTab, shopTab, teleportTab, utilsTab, experimentalTab}

statsTab:CreateSection({Name = "Live Statistics", Description = "Read-only live values from the game."})
local _, _, _, leaderController = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
leaderstatsParagraph = leaderController
local _, _, _, attributesController = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
attributesParagraph = attributesController

farmTab:CreateSection({Name = "Throwing", Description = "Throws rocks from the launch zone to earn Wins."})
local masterToggle
masterToggle = farmTab:CreateToggle({
	Name = "Auto Progress",
	Description = "Runs the full chain: claim, train, throw, buy rocks, hatch, trails, pets, rebirth. Rebirth resets progress.",
	Flag = "rks_autoProgress",
	CurrentValue = false,
	Callback = function(value)
		local function apply()
			state.master = value == true
			for _, name in ipairs(ProgressChain) do
				refreshModule(name)
			end
		end
		if value and state.ready then
			Gui:ConfirmationAction({
				Title = "Auto Progress",
				Message = "This also runs Auto Rebirth, which resets progress when ready. Continue?",
				ConfirmText = "Enable",
				CancelText = "Cancel",
				OnConfirm = apply,
				OnCancel = function()
					masterToggle:Set(false)
				end,
			})
		else
			apply()
		end
	end,
})
addToggle(farmTab, "Auto Throw", "Moves to the launch zone and throws. Needs the movement scheduler.", "rks_autoThrow", "Throw")
addDropdown(farmTab, "Throw Grade", "Grade sent with each throw. Server validation is not verified.", "rks_throwGrade", gradeOptions, "PERFECT", function(option)
	state.throwGrade = positionOf(gradeOptions, option)
end)
addSlider(farmTab, "Throw Delay", "Seconds between throw jobs.", "rks_throwDelay", {0.5, 10}, 0.5, 1, "s", function(value)
	state.throwDelay = value
end)
addToggle(farmTab, "Server Auto Throw (Pass)", "Uses the game's Auto Launch. Needs the Auto Launch pass.", "rks_serverThrow", "ServerThrow", function(value)
	if not value and state.serverThrowOn then
		fireRemote("AutoLaunch", false)
	end
	state.serverThrowOn = value
end)

trainTab:CreateSection({Name = "Treadmill", Description = "Charges Power by standing on an unlocked treadmill."})
addToggle(trainTab, "Auto Train", "Moves to the selected treadmill stand and trains for the set time, then leaves.", "rks_autoTrain", "Train")
addDropdown(trainTab, "Training Pad", "Pad to use. Best Available picks the highest unlocked boost in the current world.", "rks_trainPad", padOptions, "Best Available", function(option)
	state.trainPad = option
end)
addSlider(trainTab, "Train Duration", "Seconds spent on the treadmill per session.", "rks_trainSeconds", {5, 120}, 5, 20, "s", function(value)
	state.trainSeconds = value
end)
addToggle(trainTab, "Auto Claim Training Bonus", "Claims free bonus bubbles while training. Paid bubbles are skipped.", "rks_autoBonus", "Bonus")
addButton(trainTab, "Leave Treadmill", "Leaves the treadmill if currently training.", "Leave", leaveTreadmill)

progressTab:CreateSection({Name = "Progress", Description = "Rebirth, rewards and rock purchases."})
goalParagraph = select(4, progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"}))
addToggle(progressTab, "Auto Rebirth", "Rebirths when the level requirement is met. Resets progress.", "rks_autoRebirth", "Rebirth", function(value)
	if value and state.ready then
		Gui:ConfirmationAction({
			Title = "Auto Rebirth",
			Message = "Auto Rebirth resets progress each time the requirement is met. Continue?",
			ConfirmText = "Enable",
			CancelText = "Cancel",
			OnConfirm = function()
				state.toggles.Rebirth = true
				refreshModule("Rebirth")
			end,
			OnCancel = function()
				toggleObjects.Rebirth:Set(false)
			end,
		})
		return false
	end
end)
addSlider(progressTab, "Rebirth Delay", "Seconds between rebirth checks.", "rks_rebirthDelay", {2, 60}, 1, 5, "s", function(value)
	state.rebirthDelay = value
end)
addButton(progressTab, "Rebirth Now", "Rebirths once if the level requirement is met.", "Rebirth", function()
	if not rebirthReady() then
		Gui:Notify({Title = "Rebirth", Content = "Requirement not met yet.", Duration = 3})
		return
	end
	Gui:ConfirmationAction({
		Title = "Rebirth",
		Message = "Rebirth now? This resets progress.",
		ConfirmText = "Rebirth",
		CancelText = "Cancel",
		OnConfirm = function()
			fireRemote("Rebirth")
		end,
	})
end)
addToggle(progressTab, "Auto Claim Rewards", "Claims daily, playtime, quest and offline rewards when ready.", "rks_autoClaim", "Claim")
addSlider(progressTab, "Claim Delay", "Seconds between reward checks.", "rks_claimDelay", {2, 60}, 1, 5, "s", function(value)
	state.claimDelay = value
end)
addToggle(progressTab, "Auto Buy Rocks", "Buys the strongest affordable rock and equips the strongest owned rock.", "rks_autoCarts", "Carts")
addSlider(progressTab, "Rock Delay", "Seconds between rock purchase checks.", "rks_cartDelay", {1, 30}, 1, 3, "s", function(value)
	state.cartDelay = value
end)

shopTab:CreateSection({Name = "Eggs", Description = "Hatches eggs near the egg stand."})
addToggle(shopTab, "Auto Hatch", "Moves to the egg stand and hatches the selected egg.", "rks_autoHatch", "Hatch")
addDropdown(shopTab, "Target Egg", "Egg to hatch. Best Affordable uses the current world.", "rks_targetEgg", eggOptions, "Best Affordable", function(option)
	state.targetEgg = eggKeyByLabel[option] or "Best Affordable"
end)
addDropdown(shopTab, "Minimum Rarity (Pets)", "Skips eggs with no pet at or above this rarity.", "rks_minPetRarity", GameData.RarityOrder, GameData.RarityOrder[1], function(option)
	state.minPetRarity = positionOf(GameData.RarityOrder, option)
end)
addSlider(shopTab, "Hatch Delay", "Seconds between hatch jobs. The game cooldown is 1.5s.", "rks_hatchDelay", {1.5, 20}, 0.5, 2, "s", function(value)
	state.hatchDelay = value
end)
addToggle(shopTab, "Auto Equip Best Pets", "Equips the best pets on an interval.", "rks_autoPets", "Pets")
addSlider(shopTab, "Pet Equip Delay", "Seconds between equip-best requests.", "rks_petsDelay", {5, 120}, 5, 15, "s", function(value)
	state.petsDelay = value
end)
shopTab:CreateSection({Name = "Auras and Trails", Description = "Aura rolls cost Wins. Trails are bought with Wins."})
addToggle(shopTab, "Auto Roll Aura", "Rolls auras while Wins cover the roll price plus the reserve.", "rks_autoAuraRoll", "AuraRoll")
addSlider(shopTab, "Aura Roll Delay", "Seconds between rolls.", "rks_auraDelay", {1, 30}, 1, 3, "s", function(value)
	state.auraDelay = value
end)
addSlider(shopTab, "Wins Reserve", "Wins kept untouched before rolling.", "rks_auraReserve", {0, 1000000}, 1000, 0, "", function(value)
	state.auraReserve = value
end)
addToggle(shopTab, "Auto Equip Best Aura", "Equips the strongest owned aura at or above the minimum rarity.", "rks_autoAuraEquip", "AuraEquip")
addDropdown(shopTab, "Minimum Rarity (Auras)", "Only auras at or above this tier are equipped.", "rks_minAuraRarity", GameData.AuraRarityOrder, GameData.AuraRarityOrder[1], function(option)
	state.minAuraRarity = positionOf(GameData.AuraRarityOrder, option)
end)
addToggle(shopTab, "Auto Buy Trails", "Buys the best affordable trail and equips the best owned trail.", "rks_autoTrails", "Trails")
addSlider(shopTab, "Trail Delay", "Seconds between trail checks.", "rks_trailsDelay", {2, 60}, 1, 5, "s", function(value)
	state.trailsDelay = value
end)
shopTab:CreateSection({Name = "Potions", Description = "Uses a potion you already own."})
local potionOptions = {}
for _, potion in ipairs(GameData.POTIONS) do
	table.insert(potionOptions, potion.key)
end
addDropdown(shopTab, "Potion", "Potion to use with the button below.", "rks_potion", potionOptions, potionOptions[1], function(option)
	state.selectedPotion = option
end)
addButton(shopTab, "Use Potion", "Uses one selected potion if you own at least one.", "Use", function()
	if (attr("Potion" .. state.selectedPotion) or 0) < 1 then
		Gui:Notify({Title = "Potion", Content = "You have none of that potion.", Duration = 3})
		return
	end
	fireRemote("UsePotion", state.selectedPotion)
end)

teleportTab:CreateSection({Name = "Movement", Description = "All movement uses one engine and one job queue."})
addDropdown(teleportTab, "Movement Method", "How the character moves for every job.", "rks_moveMethod", {"Teleport", "Tween", "Click To Move"}, "Teleport", function(option)
	state.movementMethod = option
end)
addPlainToggle(teleportTab, "Click Destination", "When ON, the next screen click or tap sets a destination.", "rks_clickDest", false, function(value)
	state.clickDestination = value
	if not value then
		removeJobsByOwner("ManualClick")
		hideMarker()
	end
end)
addPlainToggle(teleportTab, "Show Destination Marker", "Shows a marker at the destination.", "rks_showMarker", true, function(value)
	state.showMarker = value
	if not value then
		hideMarker()
	end
end)
addPlainToggle(teleportTab, "Use Pathfinding", "Uses pathfinding for the Click To Move method.", "rks_pathfinding", false, function(value)
	state.usePathfinding = value
end)
addPlainToggle(teleportTab, "Return To Origin", "Returns to the start position after all jobs have been idle for a few seconds.", "rks_returnOrigin", true, function(value)
	state.returnOrigin = value
end)
addSlider(teleportTab, "Tween Speed", "Studs per second for the Tween method.", "rks_tweenSpeed", {20, 300}, 5, 100, " st/s", function(value)
	state.tweenSpeed = value
end)
addSlider(teleportTab, "Arrival Distance", "How close counts as arrived.", "rks_arrival", {2, 15}, 1, 4, " st", function(value)
	state.arrivalDistance = value
end)
addSlider(teleportTab, "Move Timeout", "Seconds before walking falls back to a tween.", "rks_moveTimeout", {3, 30}, 1, 8, "s", function(value)
	state.moveTimeout = value
end)
addDropdown(teleportTab, "Move Target", "Verified places to move to.", "rks_moveTarget", {"Throw Strip", "Best Training Stand", "Selected Egg Stand"}, "Throw Strip", function(option)
	state.moveTarget = option
end)
addButton(teleportTab, "Move To Selected", "Moves to the selected target with the selected method.", "Move", function()
	local position, face = nil, false
	if state.moveTarget == "Throw Strip" then
		local strip = findThrowStrip(currentWorld())
		position = strip and strip.Position + Vector3.new(0, GameData.Inferred.ThrowStripLift, 0)
		face = true
	elseif state.moveTarget == "Best Training Stand" then
		local index = trainPadIndex()
		local stand = index and findTrainingStand(index)
		position = stand and stand.Position + Vector3.new(0, stand.Size.Y / 2 + GameData.Inferred.TrainingStandLift, 0)
	else
		local eggIndex = pickHatch()
		local stand = eggIndex and findEggStand(eggIndex)
		position = stand and stand:GetPivot().Position + GameData.Inferred.EggStandOffset
	end
	if not position then
		Gui:Notify({Title = "Move", Content = "Target not found in this world.", Duration = 3})
		return
	end
	submitMoveJob("ManualTarget", 90, position, face)
end)
addButton(teleportTab, "Cancel Movement", "Cancels the manual click job and the current manual movement.", "Cancel", function()
	removeJobsByOwner("ManualClick")
	removeJobsByOwner("ManualTarget")
	hideMarker()
end)
addDropdown(teleportTab, "World", "World to travel to. It must already be unlocked.", "rks_world", worldOptions, worldOptions[1], function(option)
	state.selectedWorld = tonumber(string.match(option, "^(%d+)")) or 1
end)
addButton(teleportTab, "Travel To World", "Travels to the selected world. Your character respawns.", "Travel", function()
	if state.selectedWorld > (attr("Worlds") or 1) then
		Gui:Notify({Title = "Travel", Content = "That world is still locked.", Duration = 3})
		return
	end
	Gui:ConfirmationAction({
		Title = "Travel",
		Message = "Travel to world " .. state.selectedWorld .. "?",
		ConfirmText = "Travel",
		CancelText = "Cancel",
		OnConfirm = function()
			fireRemote("Travel", state.selectedWorld)
		end,
	})
end)

local function stopAll()
	for _, object in pairs(toggleObjects) do
		pcall(function() object:Set(false) end)
	end
	pcall(function() masterToggle:Set(false) end)
	state.master = false
	for name in pairs(generation) do
		generation[name] = generation[name] + 1
	end
	table.clear(scheduler.queue)
	if scheduler.current then
		scheduler.current.cancelled = true
	end
	table.clear(controller.registrations)
	controller.restore()
	startInfrastructure()
	setLoop("StatisticsRefresh", true, function() return 0.75 end, statisticsTick)
	setLoop("NextGoal", true, function() return 1 end, goalTick)
end

utilsTab:CreateSection({Name = "Utilities", Description = "General switches."})
addToggle(utilsTab, "Anti AFK", "Prevents the idle kick and the game's AFK rejoin.", "rks_antiAfk", "AntiAfk")
addButton(utilsTab, "Stop All Automation", "Turns off every automation, clears queued jobs and releases the character.", "Stop", stopAll)

experimentalTab:CreateSection({Name = "Warning", Description = "These may desync or be rejected by the server."})
addPlainToggle(experimentalTab, "Throw Without Moving", "Warning: throws only if already in the launch zone. Server behaviour unverified.", "rks_skipMoveThrow", false, function(value)
	state.skipMoveThrow = value
end)
addPlainToggle(experimentalTab, "Hatch Without Moving", "Warning: fires Hatch without moving. The server may reject it out of range.", "rks_skipMoveHatch", false, function(value)
	state.skipMoveHatch = value
end)
addToggle(experimentalTab, "Walk Speed Override", "Warning: overrides WalkSpeed locally. The game sets it to 40.", "rks_walkOverride", "WalkSpeed", function(value)
	if value then
		controller.register("WalkSpeed", {WalkSpeed = state.walkSpeed})
	else
		controller.unregister("WalkSpeed")
	end
end)
addSlider(experimentalTab, "Walk Speed", "Desired WalkSpeed.", "rks_walkSpeed", {16, 120}, 1, GameData.WALK_SPEED, "", function(value)
	state.walkSpeed = value
	if state.toggles.WalkSpeed then
		controller.register("WalkSpeed", {WalkSpeed = value})
	end
end)
addButton(experimentalTab, "Group Reward", "Unverified: the Group remote has no known server logic.", "Check", function()
	Gui:Notify({Title = "Unverified", Content = "Unverified: needs more data", Duration = 3})
end)
addButton(experimentalTab, "Eject Run", "Unverified: the Eject remote has no call sites in the files.", "Check", function()
	Gui:Notify({Title = "Unverified", Content = "Unverified: needs more data", Duration = 3})
end)

startInfrastructure()
setLoop("StatisticsRefresh", true, function() return 0.75 end, statisticsTick)
setLoop("NextGoal", true, function() return 1 end, goalTick)
state.ready = true

local summary = "Remotes found: " .. remotesFound .. " of " .. (remotesFound + #remotesMissing)
if #remotesMissing > 0 then
	local names = {}
	for index = 1, math.min(3, #remotesMissing) do
		names[index] = remotesMissing[index]
	end
	summary = summary .. ". Missing: " .. table.concat(names, ", ")
end
Gui:Notify({Title = "Startup Check", Content = summary, Duration = 5})

local function Unload()
	unloaded = true
	for name in pairs(generation) do
		generation[name] = generation[name] + 1
	end
	for _, connection in ipairs(connections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(connections)
	disconnectFolder()
	table.clear(scheduler.queue)
	if scheduler.current then
		scheduler.current.cancelled = true
	end
	engine.release()
	controller.restore()
	table.clear(controller.registrations)
	if engine.marker then
		pcall(function() engine.marker:Destroy() end)
		engine.marker = nil
	end
end

return {Tabs = tabs, Unload = Unload}
end

return Framework