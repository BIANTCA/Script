local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local GameData = {
	Rarities = {
		{name = "Common", colour = {170,170,176}},
		{name = "Uncommon", colour = {84,200,76}},
		{name = "Rare", colour = {60,130,240}},
		{name = "Epic", colour = {170,80,230}},
		{name = "Legendary", colour = {255,190,40}},
		{name = "Mythic", colour = {230,50,60}},
		{name = "Godly", colour = {255,240,190}},
		{name = "Secret", colour = {28,28,34}},
		{name = "Celestial", colour = {100,225,255}},
		{name = "Transcendent", colour = {255,64,200}, gradient = "Rainbow"},
		{name = "Eternal", colour = {255,140,20}, gradient = "Flame"},
		{name = "Omega", colour = {255,255,255}, gradient = "Eclipse"},
		{name = "Infinity", colour = {90,50,255}, gradient = "Starfield", unlocksAt = 1794070800},
		{name = "Divine", colour = {255,175,160}, gradient = "Dawn"},
		{name = "Dimensional", colour = {0,214,186}, gradient = "Rift"},
		{name = "Primordial", colour = {122,160,46}, gradient = "Amber"}
	},
	RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Godly", "Secret", "Celestial", "Transcendent", "Eternal", "Omega", "Infinity", "Divine", "Dimensional", "Primordial"},
	LimitedRarity = 17,
	LimitedRarityName = "Limited",
	Units = {
		["RookieLumberjack"] = {name = "Rookie Lumberjack", rarity = 1, rollOdds = 3, productId = 3722877896},
		["BeaverBuddy"] = {name = "Beaver Buddy", rarity = 1, rollOdds = 5, productId = 3722878042},
		["HandSawHank"] = {name = "Hand-Saw Hank", rarity = 1, rollOdds = 6, productId = 3722878171},
		["TinCanSawbot"] = {name = "Tin Can Sawbot", rarity = 1, rollOdds = 14, productId = 3722878537},
		["DrillBeak"] = {name = "Drill-Beak", rarity = 1, rollOdds = 11, productId = 3722878403},
		["ChopChicken"] = {name = "Chop-Chicken", rarity = 1, rollOdds = 8, productId = 3722878302},
		["AxeSquirrel"] = {name = "Axe Squirrel", rarity = 1, rollOdds = 18, productId = 3722878646},
		["ToolboxRaccoon"] = {name = "Toolbox Raccoon", rarity = 1, rollOdds = 23, productId = 3722878718},
		["MiniForklift"] = {name = "Mini Forklift", rarity = 2, rollOdds = 90, productId = 3722879076},
		["ChainsawKid"] = {name = "Chainsaw Kid", rarity = 2, rollOdds = 30, productId = 3722878818},
		["BeaverForeman"] = {name = "Beaver Foreman", rarity = 2, rollOdds = 45, productId = 3722878909},
		["StumpWalker"] = {name = "Stump Walker", rarity = 2, rollOdds = 105, productId = 3722879148},
		["AxeJuggler"] = {name = "Axe Juggler", rarity = 2, rollOdds = 67, productId = 3722879003},
		["FlyingSquirrelPilot"] = {name = "Flying Squirrel Pilot", rarity = 2, rollOdds = 130, productId = 3722879246},
		["LogRoller"] = {name = "Log Roller", rarity = 2, rollOdds = 170, productId = 3722879320},
		["WoodpeckerSquad"] = {name = "Woodpecker Squad", rarity = 2, rollOdds = 220, productId = 3722879451},
		["BearLumberjack"] = {name = "Bear Lumberjack", rarity = 3, rollOdds = 240, productId = 3722879547},
		["HelicopterLumberjack"] = {name = "Helicopter Lumberjack", rarity = 3, rollOdds = 384, productId = 3722879635},
		["ChainsawSkateboarder"] = {name = "Chainsaw Skateboarder", rarity = 3, rollOdds = 600, productId = 3722879724},
		["AxeCannonEngineer"] = {name = "Axe Cannon Engineer", rarity = 3, rollOdds = 960, productId = 3722879853},
		["BeaverBulldozer"] = {name = "Beaver Bulldozer", rarity = 3, rollOdds = 1320, productId = 3722879933},
		["SawDroneController"] = {name = "Saw Drone Controller", rarity = 3, rollOdds = 2400, productId = 3722880034},
		["CircularSawThrower"] = {name = "Circular Saw Thrower", rarity = 3, rollOdds = 3100, productId = 3722880152},
		["FourArmWoodbot"] = {name = "Four-Arm Woodbot", rarity = 3, rollOdds = 4000, productId = 3722880234},
		["ChainsawTricycle"] = {name = "Chainsaw Tricycle", rarity = 4, rollOdds = 5000, productId = 3722880331},
		["DroneLumberjack"] = {name = "Lumberjack on a Drone", rarity = 4, rollOdds = 5600, productId = 3722880727},
		["WoodpeckerJet"] = {name = "Woodpecker Jet", rarity = 4, rollOdds = 6400, productId = 3722880874},
		["WalkingSawmill"] = {name = "Walking Sawmill", rarity = 4, rollOdds = 7200, productId = 3722881036},
		["BeaverExcavator"] = {name = "Mega Beaver Excavator", rarity = 4, rollOdds = 8000, productId = 3722881399},
		["SawbladeDiscoball"] = {name = "Sawblade Discoball", rarity = 4, rollOdds = 8800, productId = 3722881454},
		["JetpackChopper"] = {name = "Jetpack Chopper", rarity = 4, rollOdds = 20000, productId = 3722881591},
		["AxeBoomerangMaster"] = {name = "Axe Boomerang Master", rarity = 4, rollOdds = 26000, productId = 3722881704},
		["LumberjackKing"] = {name = "Lumberjack King", rarity = 5, rollOdds = 60000, productId = 3722881795},
		["CaptainChopbeard"] = {name = "Captain Chopbeard", rarity = 5, rollOdds = 70000, productId = 3722881911},
		["Lumbercrab"] = {name = "The Lumbercrab", rarity = 5, rollOdds = 82000, productId = 3722882006},
		["RocketAxeRider"] = {name = "Rocket Axe Rider", rarity = 5, rollOdds = 96000, productId = 3722882150},
		["UfoHarvester"] = {name = "UFO Tree Harvester", rarity = 5, rollOdds = 112000, productId = 3722882279},
		["TimberGolem"] = {name = "The Timber Golem", rarity = 5, rollOdds = 120000, productId = 3722882365},
		["BeaverBattleTank"] = {name = "Beaver Battle Tank", rarity = 5, rollOdds = 125000, productId = 3722882491},
		["SpiderSawmill"] = {name = "Spider-Sawmill", rarity = 5, rollOdds = 156000, productId = 3722882610},
		["CloudCutter"] = {name = "Cloud-Cutter", rarity = 6, rollOdds = 1200000, productId = 3722882702},
		["SawbladeSamurai"] = {name = "Sawblade Samurai", rarity = 6, rollOdds = 1550000, productId = 3722882838},
		["AxeMagician"] = {name = "The Axe Magician", rarity = 6, rollOdds = 2000000, productId = 3722882928},
		["MechaWoodpecker"] = {name = "Mecha Woodpecker Prime", rarity = 6, rollOdds = 2600000, productId = 3722883046},
		["Lumbertron9000"] = {name = "Lumbertron 9000", rarity = 6, rollOdds = 3400000, productId = 3722883156},
		["BeaverBattalion"] = {name = "The Beaver Battalion", rarity = 6, rollOdds = 4500000, productId = 3722883245},
		["AxeCyclone"] = {name = "Axe Cyclone", rarity = 6, rollOdds = 5900000, productId = 3722883376},
		["TurboBeaverExpress"] = {name = "Turbo Beaver Express", rarity = 6, rollOdds = 7700000, productId = 3722883465},
		["ThunderChopper"] = {name = "Thunder Chopper", rarity = 7, rollOdds = 10000000, productId = 3722883565},
		["TreeEraser"] = {name = "The Tree Eraser", rarity = 7, rollOdds = 13000000, productId = 3722883710},
		["BeaverOverlord"] = {name = "Beaver Overlord", rarity = 7, rollOdds = 17000000, productId = 3722883816},
		["TimeCutter"] = {name = "The Time-Cutter", rarity = 7, rollOdds = 22000000, productId = 3722883968},
		["FlyingFortress"] = {name = "The Flying Fortress", rarity = 7, rollOdds = 28000000, productId = 3722884065},
		["PlanetarySawmill"] = {name = "Planetary Sawmill", rarity = 7, rollOdds = 37000000, productId = 3722884158},
		["InfiniteAxe"] = {name = "The Infinite Axe", rarity = 7, rollOdds = 42000000, productId = 3722884275},
		["SawbladeSeraph"] = {name = "Sawblade Seraph", rarity = 7, rollOdds = 46000000, productId = 3722884360},
		["TreesWorstNightmare"] = {name = "The Tree\'s Worst Nightmare", rarity = 8, rollOdds = 50000000, productId = 3722884417},
		["BeaverExe"] = {name = "Beaver.exe", rarity = 8, rollOdds = 65000000, productId = 3722884530},
		["UnemployedLumberjack"] = {name = "The Unemployed Lumberjack", rarity = 8, rollOdds = 85000000, productId = 3722884670},
		["PaperCutTitan"] = {name = "Paper-Cut Titan", rarity = 8, rollOdds = 110000000, productId = 3722884786},
		["TheAdmin"] = {name = "The Admin", rarity = 8, rollOdds = 145000000, productId = 3722884880},
		["InfiniteStack"] = {name = "The Infinite Stack", rarity = 8, rollOdds = 190000000, productId = 3722885015},
		["InvisibleSteve"] = {name = "Invisible Steve", rarity = 8, rollOdds = 250000000, productId = 3722885136},
		["Error404"] = {name = "Error 404: Axe Not Found", rarity = 8, rollOdds = 320000000, productId = 3722885268},
		["Starpecker"] = {name = "Starpecker", rarity = 9, rollOdds = 416000000, productId = 3722885377},
		["NightShift"] = {name = "The Night Shift", rarity = 9, rollOdds = 541000000, productId = 3722885491},
		["BlackHoleBeaver"] = {name = "Black Hole Beaver", rarity = 9, rollOdds = 703000000, productId = 3722885605},
		["BigDipper"] = {name = "The Big Dipper", rarity = 9, rollOdds = 914000000, productId = 3722885749},
		["SunSaw"] = {name = "The Sun Saw", rarity = 9, rollOdds = 1190000000, productId = 3722886188},
		["OrbitalStrike"] = {name = "Orbital Strike Operator", rarity = 9, rollOdds = 1540000000, productId = 3722886308},
		["SkyWhale"] = {name = "Sky Whale Logging Co.", rarity = 9, rollOdds = 2000000000, productId = 3722886397},
		["AuroraWyrm"] = {name = "Aurora Wyrm", rarity = 9, rollOdds = 2600000000, productId = 3722886480},
		["UnicornDriller"] = {name = "Unicorn Driller", rarity = 10, rollOdds = 3400000000, productId = 3722886590},
		["KarateHand"] = {name = "The Karate Hand", rarity = 10, rollOdds = 4400000000, productId = 3722886646},
		["PrismSplitter"] = {name = "Prism Splitter", rarity = 10, rollOdds = 5700000000, productId = 3722886741},
		["TitanBeaver"] = {name = "Titan Beaver", rarity = 10, rollOdds = 7400000000, productId = 3722886876},
		["Tesseract"] = {name = "The Tesseract", rarity = 10, rollOdds = 9700000000, productId = 3722887041},
		["PortalCrew"] = {name = "The Portal Crew", rarity = 10, rollOdds = 12600000000, productId = 3722887172},
		["PlaidKaiju"] = {name = "Plaid Kaiju", rarity = 10, rollOdds = 16400000000, productId = 3722887244},
		["PaulBunyan"] = {name = "Paul Bunyan & Babe", rarity = 10, rollOdds = 21300000000, productId = 3722887331},
		["PhoenixPecker"] = {name = "Phoenix Pecker", rarity = 11, rollOdds = 27700000000, productId = 3724799486},
		["ForgeBeaver"] = {name = "Forge Beaver", rarity = 11, rollOdds = 36000000000, productId = 3724800058},
		["LanternLumberjack"] = {name = "Lantern Lumberjack", rarity = 11, rollOdds = 46800000000, productId = 3724800293},
		["EmberGliders"] = {name = "Ember Glider Squadron", rarity = 11, rollOdds = 60800000000, productId = 3724800740},
		["BlazeRider"] = {name = "Blaze Rider", rarity = 11, rollOdds = 79100000000, productId = 3724801541},
		["AfterburnerAce"] = {name = "Afterburner Ace", rarity = 11, rollOdds = 103000000000, productId = 3724801862},
		["ClockworkKnight"] = {name = "Clockwork Knight", rarity = 11, rollOdds = 134000000000, productId = 3724802149},
		["DragonRider"] = {name = "Dragon Rider", rarity = 11, rollOdds = 174000000000, productId = 3724802465},
		["CometSquirrel"] = {name = "Comet Squirrel", rarity = 12, rollOdds = 226000000000, productId = 3724802701},
		["EclipsePecker"] = {name = "Eclipse Pecker", rarity = 12, rollOdds = 294000000000, productId = 3724803053},
		["LastLumberjack"] = {name = "The Last Lumberjack", rarity = 12, rollOdds = 382000000000, productId = 3724803400},
		["HaloDrones"] = {name = "Halo Drone Fleet", rarity = 12, rollOdds = 496000000000, productId = 3724803659},
		["BeaverOmega"] = {name = "Beaver Omega", rarity = 12, rollOdds = 645000000000, productId = 3724803961},
		["EclipseWyrm"] = {name = "Eclipse Wyrm", rarity = 12, rollOdds = 839000000000, productId = 3724804193},
		["FinalBoss"] = {name = "The Final Boss", rarity = 12, rollOdds = 1090000000000, productId = 3724804486},
		["OmegaCarrier"] = {name = "Omega Carrier", rarity = 12, rollOdds = 1420000000000, productId = 3724804682},
		["WormholeSquirrel"] = {name = "Wormhole Squirrel", rarity = 13, rollOdds = 1850000000000, productId = 3727294082},
		["MirrorJack"] = {name = "Mirror Jack", rarity = 13, rollOdds = 2400000000000, productId = 3727294294},
		["InfinityChainsaw"] = {name = "Infinity Chainsaw", rarity = 13, rollOdds = 3120000000000, productId = 3727294495},
		["FractalWoodbot"] = {name = "Fractal Woodbot", rarity = 13, rollOdds = 4060000000000, productId = 3727294750},
		["MobiusBeaver"] = {name = "M\195\182bius Beaver", rarity = 13, rollOdds = 5270000000000, productId = 3727294921},
		["Ouroboros"] = {name = "Ouroboros", rarity = 13, rollOdds = 6860000000000, productId = 3727295043},
		["TimeLoopLumberjack"] = {name = "Time-Loop Lumberjack", rarity = 13, rollOdds = 8910000000000, productId = 3727293823},
		["InfinityExpress"] = {name = "Infinity Express", rarity = 13, rollOdds = 11600000000000, productId = 3727295236},
		["CherubBeaver"] = {name = "Cherub Beaver", rarity = 14, rollOdds = 15100000000000, productId = 3730649811},
		["HaloSquirrel"] = {name = "Halo Squirrel", rarity = 14, rollOdds = 19600000000000, productId = 3730649931},
		["ChoirOfChoppers"] = {name = "Choir of Choppers", rarity = 14, rollOdds = 25500000000000, productId = 3730650116},
		["TrumpetHerald"] = {name = "Trumpet Herald", rarity = 14, rollOdds = 33100000000000, productId = 3730650233},
		["HarpSawAngel"] = {name = "Harp-Saw Angel", rarity = 14, rollOdds = 43100000000000, productId = 3730650352},
		["PegasusRanger"] = {name = "Pegasus Ranger", rarity = 14, rollOdds = 56000000000000, productId = 3730650474},
		["CloudChariot"] = {name = "Cloud Chariot", rarity = 14, rollOdds = 72800000000000, productId = 3730650612},
		["SkyWarden"] = {name = "The Sky Warden", rarity = 14, rollOdds = 94600000000000, productId = 3730650758},
		["RiftRabbit"] = {name = "Rift Rabbit", rarity = 15, rollOdds = 123000000000000, productId = 3734731045},
		["PixelJack"] = {name = "Pixel Jack", rarity = 15, rollOdds = 160000000000000, productId = 3734731283},
		["UpsideDownJack"] = {name = "The Upside-Down Lumberjack", rarity = 15, rollOdds = 208000000000000, productId = 3734731411},
		["RealityTailor"] = {name = "The Reality Tailor", rarity = 15, rollOdds = 270000000000000, productId = 3734731556},
		["DoorToElsewhere"] = {name = "The Door to Elsewhere", rarity = 15, rollOdds = 351000000000000, productId = 3734731676},
		["VoidAngler"] = {name = "Void Angler", rarity = 15, rollOdds = 457000000000000, productId = 3734731799},
		["RiftHydra"] = {name = "The Rift Hydra", rarity = 15, rollOdds = 594000000000000, productId = 3734731913},
		["KnightBetweenWorlds"] = {name = "The Knight Between Worlds", rarity = 15, rollOdds = 772000000000000, productId = 3734732089},
		["DinoHatchling"] = {name = "Dino Hatchling", rarity = 16, rollOdds = 1000000000000000, productId = 3734732217},
		["SabreSawCat"] = {name = "Sabre-Saw Cat", rarity = 16, rollOdds = 1300000000000000, productId = 3734732420},
		["FirstWheel"] = {name = "The First Wheel", rarity = 16, rollOdds = 1700000000000000, productId = 3734732579},
		["Megalodon"] = {name = "Megalodon", rarity = 16, rollOdds = 2200000000000000, productId = 3734732737},
		["VenusChomper"] = {name = "Venus Chomper", rarity = 16, rollOdds = 2870000000000000, productId = 3734732890},
		["PteroLift"] = {name = "Ptero Lift", rarity = 16, rollOdds = 3720000000000000, productId = 3734733052},
		["BrachioSaw"] = {name = "Brachio-Saw", rarity = 16, rollOdds = 4840000000000000, productId = 3734733227},
		["WorldTurtle"] = {name = "The World Turtle", rarity = 16, rollOdds = 6290000000000000, productId = 3734733379}
	},
	UnitOrder = {"RookieLumberjack", "BeaverBuddy", "HandSawHank", "TinCanSawbot", "DrillBeak", "ChopChicken", "AxeSquirrel", "ToolboxRaccoon", "MiniForklift", "ChainsawKid", "BeaverForeman", "StumpWalker", "AxeJuggler", "FlyingSquirrelPilot", "LogRoller", "WoodpeckerSquad", "BearLumberjack", "HelicopterLumberjack", "ChainsawSkateboarder", "AxeCannonEngineer", "BeaverBulldozer", "SawDroneController", "CircularSawThrower", "FourArmWoodbot", "ChainsawTricycle", "DroneLumberjack", "WoodpeckerJet", "WalkingSawmill", "BeaverExcavator", "SawbladeDiscoball", "JetpackChopper", "AxeBoomerangMaster", "LumberjackKing", "CaptainChopbeard", "Lumbercrab", "RocketAxeRider", "UfoHarvester", "TimberGolem", "BeaverBattleTank", "SpiderSawmill", "CloudCutter", "SawbladeSamurai", "AxeMagician", "MechaWoodpecker", "Lumbertron9000", "BeaverBattalion", "AxeCyclone", "TurboBeaverExpress", "ThunderChopper", "TreeEraser", "BeaverOverlord", "TimeCutter", "FlyingFortress", "PlanetarySawmill", "InfiniteAxe", "SawbladeSeraph", "TreesWorstNightmare", "BeaverExe", "UnemployedLumberjack", "PaperCutTitan", "TheAdmin", "InfiniteStack", "InvisibleSteve", "Error404", "Starpecker", "NightShift", "BlackHoleBeaver", "BigDipper", "SunSaw", "OrbitalStrike", "SkyWhale", "AuroraWyrm", "UnicornDriller", "KarateHand", "PrismSplitter", "TitanBeaver", "Tesseract", "PortalCrew", "PlaidKaiju", "PaulBunyan", "PhoenixPecker", "ForgeBeaver", "LanternLumberjack", "EmberGliders", "BlazeRider", "AfterburnerAce", "ClockworkKnight", "DragonRider", "CometSquirrel", "EclipsePecker", "LastLumberjack", "HaloDrones", "BeaverOmega", "EclipseWyrm", "FinalBoss", "OmegaCarrier", "WormholeSquirrel", "MirrorJack", "InfinityChainsaw", "FractalWoodbot", "MobiusBeaver", "Ouroboros", "TimeLoopLumberjack", "InfinityExpress", "CherubBeaver", "HaloSquirrel", "ChoirOfChoppers", "TrumpetHerald", "HarpSawAngel", "PegasusRanger", "CloudChariot", "SkyWarden", "RiftRabbit", "PixelJack", "UpsideDownJack", "RealityTailor", "DoorToElsewhere", "VoidAngler", "RiftHydra", "KnightBetweenWorlds", "DinoHatchling", "SabreSawCat", "FirstWheel", "Megalodon", "VenusChomper", "PteroLift", "BrachioSaw", "WorldTurtle"},
	Tuning = {
		["RARITY_POWER_STEP"] = 8,
		["RARITY_PRICE_STEP"] = 32,
		["RARITY_CLIMB"] = {["dps"] = 0.5, ["speed"] = 0.875, ["capacity"] = 0.5, ["price"] = 0.5},
		["SILHOUETTE_MIN_CHANCE"] = 0.005,
		["RARE_ROLL_CHANCE"] = 0.02,
		["STARTING_CASH"] = 1000,
		["LOYALTY_HOURS"] = {["Hour1"] = 1, ["Hour10"] = 10, ["Hour24"] = 24, ["Day3"] = 72, ["Day7"] = 168},
		["LOYALTY_FRIEND_MINUTES"] = {["Friends30m"] = 30, ["Friends3h"] = 180, ["Friends10h"] = 600},
		["LOYALTY_ADMIN_ABUSE_MINUTES"] = 30,
		["SWING_SECONDS"] = 1,
		["LOGS_PER_DAMAGE"] = 0.1,
		["REST_SECONDS"] = 0.3,
		["ROLL_SECONDS"] = 3,
		["AUTO_SPEED_STEP"] = 0.2,
		["AUTO_ROLL_PAUSE_SECONDS"] = 1,
		["PLAYER_WALK_SPEED"] = 24,
		["PLOT_SIDES"] = 6,
		["SPOTS_PER_SIDE"] = 8,
		["WIDE_SPOTS_PER_SIDE"] = 4,
		["WIDEN_FROM_TIER"] = 13,
		["STARTING_SIDES"] = 1,
		["STARTING_SPOTS"] = 0,
		["TREE_TIERS"] = 22,
		["FALL_SECONDS"] = 3,
		["TREE_TIP_SECONDS"] = 1.3,
		["TREE_BOUNCE_SECONDS"] = 0.35,
		["TREE_SINK_SECONDS"] = 1,
		["TREE_GROW_SECONDS"] = 2.5,
		["LOG_VARIANT_CHANCE"] = 0.25,
		["LOG_STACKS"] = 2,
		["LOG_STACK_ACROSS"] = 3,
		["LOG_STACK_LAYERS"] = 8,
		["LOGS_SHOWN"] = 48,
		["SELL_FLY_SECONDS"] = 0.35,
		["SELL_HANG_SECONDS"] = 0.1,
		["SELL_FEED_INTERVAL"] = 0.08,
		["SELL_FEED_MAX_SPREAD"] = 1.2,
		["SELL_FEED_SECONDS"] = 0.25,
		["PLACE_FLIGHT_SECONDS"] = 0.5,
		["MULTIPLIER_STEP"] = 0.1,
		["LUCK_STEP"] = 1,
		["LUCK_CURVE_BASE"] = 1.5,
		["LUCK_KNEE"] = 23,
		["LUCK_PAST_KNEE"] = 0.5,
		["FRIEND_BOOST_STEP"] = 0.5,
		["FRIEND_BOOST_MAX_FRIENDS"] = 5,
		["INDEX_LUCK_UNITS"] = 5,
		["INDEX_LUCK_STEP"] = 0.05,
		["STARTING_ROLL_SPOTS"] = 1,
		["UNIT_MAX_LEVEL"] = 10,
		["UNIT_UPGRADE_STEP"] = 0.2,
		["UNIT_SALE_SHARE"] = 0.25,
		["FUSE_COPIES"] = 4,
		["GIANT_POWER"] = 6,
		["GIANT_SCALE"] = 1.5,
		["GIANT_PRICE"] = 3,
		["FUSE_SIDES"] = 3,
		["FUSE_SECONDS"] = {60, 120, 180, 300, 600, 900, 1350, 2025, 3038, 4556, 6834, 10252, 15377, 23066, 34599, 51899},
		["DOUBLE_CASH"] = 2,
		["DOUBLE_OFFLINE_SHARE"] = 0.5,
		["FASTER_ROLLS"] = 2,
		["OFFLINE_BOOST"] = 5,
		["CASH_PACK_MINUTES"] = {10, 30, 120, 360, 1440},
		["STARTER_PACK_CASH"] = 25000,
		["STARTER_PACK_UNIT"] = "ChainsawTricycle",
		["STARTER_PACK_MUTATIONS"] = {"Frosted", "Spore"},
		["SERVER_LUCK_SECONDS"] = 1200,
		["LIMITED_CHEST_ODDS"] = {["WindUpLumberjack"] = 0.35, ["LumberPanda"] = 0.25, ["HamsterWheelSaw"] = 0.18, ["TinyArmsRex"] = 0.11, ["AxeBallerina"] = 0.06, ["ChainsawElephant"] = 0.035, ["PedalMech"] = 0.015},
		["LIMITED_CHEST_COUNTS"] = {1, 3, 10},
		["STOCK_COPIES"] = 500,
		["NUTCRACKER_COPIES"] = 200,
		["FAVORITE_PROMPT_SECONDS"] = 600,
		["ADMIN_ABUSE_SPIN_SECONDS"] = 900,
		["ADMIN_WHEEL_SALES_STOP_SECONDS"] = 300,
		["ADMIN_WHEEL_GROW_SECONDS"] = 4,
		["ADMIN_WHEEL_SINK_SECONDS"] = 1.5,
		["ADMIN_WHEEL_CUTSCENE_HOLD"] = 1,
		["ADMIN_ABUSE_COUNTDOWN_SECONDS"] = 86400,
		["SERVER_EVENT_GAP_SECONDS"] = 900,
		["SERVER_EVENT_SECONDS"] = 300,
		["SERVER_EVENT_CASH"] = 2,
		["SERVER_EVENT_LUCK"] = 2,
		["SERVER_EVENT_LOGS"] = 2,
		["WEEKEND_STARTS"] = 144000,
		["WEEKEND_SECONDS"] = 230400,
		["WEEKEND_LOGS"] = 2,
		["ALIEN_CREW_SECONDS"] = 1800,
		["HARVEST_PLANTS"] = 68,
		["HARVEST_FIRST_PLANTS"] = 2,
		["HARVEST_PLANT_GAP_SECONDS"] = 4,
		["HARVEST_PLANT_JITTER_SECONDS"] = 1.5,
		["PLANT_GROW_SECONDS"] = 1.5,
		["PLANT_POP_REACH"] = 50,
		["PLANT_POP_FULL_VOLUME"] = 10,
		["ADMIN_ABUSE_PLANT_SECONDS"] = 15,
		["ADMIN_ABUSE_CASH_SECONDS"] = 15,
		["ADMIN_ABUSE_PLANTS_WAITING"] = 30,
		["ADMIN_ABUSE_CASH_WAITING"] = 30,
		["ADMIN_ABUSE_CASH_MINUTES"] = 0.5,
		["ADMIN_ABUSE_BATCH_EACH"] = 5,
		["TIMBER_TAP_START_SECONDS"] = 4,
		["TIMBER_TAP_MAX_SECONDS"] = 6,
		["TIMBER_TAP_CHOP_SECONDS"] = 0.3,
		["TIMBER_TAP_SPEEDUP_CHOPS"] = 150,
		["TIMBER_TAP_MAX_DRAIN"] = 5,
		["TIMBER_TAP_BARE_START"] = 4,
		["TIMBER_TAP_BRANCH_CHANCE"] = 0.6,
		["TIMBER_TAP_BARE_AFTER_BRANCH"] = 0.55,
		["TIMBER_TAP_CHOPS_PER_TREE"] = 25,
		["TIMBER_TAP_CHOP_EARNINGS_SECONDS"] = 2,
		["TIMBER_TAP_LIMITS"] = {["perSecond"] = 14, ["perFiveSeconds"] = 11, ["evenChops"] = 40, ["evenSpread"] = 0.01, ["switchChops"] = (1 / 0), ["switchCost"] = 0.015, ["clockDrift"] = 0.5},
		["TIMBER_TAP_ENTRY_MINUTES"] = 30,
		["TIMBER_TAP_ENTRY_ACCOUNT_DAYS"] = 7,
		["TIMBER_TAP_FLAG_RUNS"] = 3,
		["FUSE_SLOT_PRICES"] = {100000000000, 2000000000000000},
		["FUSE_MAX_SLOTS"] = 3
	},
	RaritySpeed = {10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 21, 23, 25, 27, 29, 31},
	Upgrades = {
		["expandPlot"] = {["soldAt"] = "ExpandBoard", ["order"] = 1, ["label"] = "Expand Plot", ["maxLevel"] = 5, ["baseCost"] = 5026.507568359375, ["costGrowth"] = 87.96388244628906},
		["widenSides"] = {["soldAt"] = "ExpandBoard", ["order"] = 2, ["label"] = "Widen Sides", ["maxLevel"] = 6, ["baseCost"] = 1.5407021574586368e19, ["costGrowth"] = 12},
		["rollLuck"] = {["soldAt"] = "RollBoard", ["order"] = 1, ["label"] = "Increase Luck", ["maxLevel"] = (1 / 0), ["baseCost"] = 250, ["costGrowth"] = 2},
		["rollSpots"] = {["soldAt"] = "RollBoard", ["order"] = 2, ["label"] = "Increase Roll Spots", ["maxLevel"] = 4, ["baseCost"] = 800, ["costGrowth"] = 10},
		["tree"] = {["soldAt"] = "TreeBoard", ["order"] = 1, ["label"] = "Upgrade Tree", ["maxLevel"] = 21, ["baseCost"] = 1000, ["costGrowth"] = 12},
		["crewDps"] = {["soldAt"] = "CrewBoard", ["order"] = 1, ["label"] = "Crew DPS", ["maxLevel"] = 100, ["baseCost"] = 150, ["costGrowth"] = 2.5},
		["crewSpeed"] = {["soldAt"] = "CrewBoard", ["order"] = 2, ["label"] = "Crew Speed", ["maxLevel"] = 10, ["baseCost"] = 120, ["costGrowth"] = 16},
		["crewCapacity"] = {["soldAt"] = "CrewBoard", ["order"] = 3, ["label"] = "Crew Capacity", ["maxLevel"] = 100, ["baseCost"] = 120, ["costGrowth"] = 2.5},
		["autoRoll"] = {["soldAt"] = "AutoLever", ["order"] = 1, ["label"] = "Auto Roll", ["maxLevel"] = 1, ["costGrowth"] = 1, ["baseCost"] = 40000000},
		["autoSpeed"] = {["soldAt"] = "AutoLever", ["order"] = 2, ["label"] = "Auto Speed", ["maxLevel"] = 10, ["costGrowth"] = 8, ["baseCost"] = 40000000}
	},
	UpgradeIds = {"expandPlot", "widenSides", "rollLuck", "rollSpots", "tree", "crewDps", "crewSpeed", "crewCapacity", "autoRoll", "autoSpeed"},
	Mutations = {
		{
			["id"] = "Frosted",
			["name"] = "Frosted",
			["tree"] = 2,
			["multiplier"] = 1.5,
			["price"] = 25,
			["icon"] = "rbxassetid://98239012368388",
			["cyclic"] = false,
			["reflectance"] = 0,
			["colour"] = {160,220,255},
			["palette"] = {{70,110,160}, {130,180,225}, {200,232,250}, {248,252,255}}
		},
		{
			["id"] = "Spore",
			["name"] = "Spore",
			["tree"] = 7,
			["multiplier"] = 1.75,
			["price"] = 500,
			["icon"] = "rbxassetid://118717512232131",
			["cyclic"] = false,
			["reflectance"] = 0,
			["colour"] = {240,80,70},
			["palette"] = {{110,25,30}, {185,40,40}, {225,75,60}, {245,235,215}}
		},
		{
			["id"] = "Candy",
			["name"] = "Candy",
			["tree"] = 8,
			["multiplier"] = 2,
			["price"] = 1000,
			["icon"] = "rbxassetid://108077359190449",
			["cyclic"] = true,
			["reflectance"] = 0,
			["colour"] = {255,130,200},
			["palette"] = {{255,105,170}, {255,248,250}, {110,215,195}, {255,190,80}}
		},
		{
			["id"] = "Crystal",
			["name"] = "Crystal",
			["tree"] = 9,
			["multiplier"] = 2.25,
			["price"] = 5000,
			["icon"] = "rbxassetid://103504726734389",
			["cyclic"] = false,
			["reflectance"] = 0.25,
			["colour"] = {120,200,255},
			["palette"] = {{45,60,150}, {80,130,230}, {140,205,255}, {225,245,255}}
		},
		{
			["id"] = "Molten",
			["name"] = "Molten",
			["tree"] = 10,
			["multiplier"] = 2.5,
			["price"] = 15000,
			["icon"] = "rbxassetid://134067765258389",
			["cyclic"] = false,
			["reflectance"] = 0,
			["colour"] = {255,130,40},
			["palette"] = {{25,20,20}, {70,45,35}, {230,90,20}, {255,190,50}}
		},
		{
			["id"] = "Golden",
			["name"] = "Golden",
			["tree"] = 11,
			["multiplier"] = 3,
			["price"] = 50000,
			["icon"] = "rbxassetid://100098297204781",
			["cyclic"] = false,
			["reflectance"] = 0.2,
			["colour"] = {255,210,60},
			["palette"] = {{165,105,10}, {225,160,20}, {255,205,45}, {255,238,130}}
		},
		{
			["id"] = "Cosmic",
			["name"] = "Cosmic",
			["tree"] = 12,
			["multiplier"] = 4,
			["price"] = 500000,
			["icon"] = "rbxassetid://117945463442254",
			["cyclic"] = false,
			["reflectance"] = 0,
			["colour"] = {190,130,255},
			["palette"] = {{15,10,40}, {50,25,110}, {120,60,200}, {225,180,255}}
		},
		{
			["id"] = "Elder",
			["name"] = "Elder",
			["tree"] = 13,
			["multiplier"] = 5,
			["price"] = 5000000,
			["icon"] = "rbxassetid://130574748746086",
			["cyclic"] = false,
			["reflectance"] = 0,
			["colour"] = {140,215,100},
			["palette"] = {{55,45,35}, {70,110,55}, {120,170,80}, {225,200,120}}
		},
		{
			["id"] = "SixtySeven",
			["name"] = "67",
			["tree"] = 0,
			["multiplier"] = 6.7,
			["price"] = 0,
			["icon"] = "rbxassetid://100125519099033",
			["cyclic"] = false,
			["reflectance"] = 0.05,
			["adminOnly"] = true,
			["colour"] = {235,235,240},
			["palette"] = {{18,18,20}, {70,70,76}, {165,165,172}, {248,248,250}}
		},
		{
			["id"] = "Admin",
			["name"] = "ADMIN",
			["tree"] = 0,
			["multiplier"] = 10,
			["price"] = 0,
			["icon"] = "rbxassetid://84499234081634",
			["cyclic"] = false,
			["reflectance"] = 0.1,
			["adminOnly"] = true,
			["colour"] = {255,59,59},
			["palette"] = {{20,20,20}, {95,12,12}, {200,30,30}, {255,95,85}}
		}
	},
	MutationAttribute = "Mutation",
	MutationCountAttributePattern = "Mutation_%s",
	ProductIds = {
		["units"] = {["RookieLumberjack"] = 3722877896, ["BeaverBuddy"] = 3722878042, ["HandSawHank"] = 3722878171, ["ChopChicken"] = 3722878302, ["DrillBeak"] = 3722878403, ["TinCanSawbot"] = 3722878537, ["AxeSquirrel"] = 3722878646, ["ToolboxRaccoon"] = 3722878718, ["ChainsawKid"] = 3722878818, ["BeaverForeman"] = 3722878909, ["AxeJuggler"] = 3722879003, ["MiniForklift"] = 3722879076, ["StumpWalker"] = 3722879148, ["FlyingSquirrelPilot"] = 3722879246, ["LogRoller"] = 3722879320, ["WoodpeckerSquad"] = 3722879451, ["BearLumberjack"] = 3722879547, ["HelicopterLumberjack"] = 3722879635, ["ChainsawSkateboarder"] = 3722879724, ["AxeCannonEngineer"] = 3722879853, ["BeaverBulldozer"] = 3722879933, ["SawDroneController"] = 3722880034, ["CircularSawThrower"] = 3722880152, ["FourArmWoodbot"] = 3722880234, ["ChainsawTricycle"] = 3722880331, ["DroneLumberjack"] = 3722880727, ["WoodpeckerJet"] = 3722880874, ["WalkingSawmill"] = 3722881036, ["BeaverExcavator"] = 3722881399, ["SawbladeDiscoball"] = 3722881454, ["JetpackChopper"] = 3722881591, ["AxeBoomerangMaster"] = 3722881704, ["LumberjackKing"] = 3722881795, ["CaptainChopbeard"] = 3722881911, ["Lumbercrab"] = 3722882006, ["RocketAxeRider"] = 3722882150, ["UfoHarvester"] = 3722882279, ["TimberGolem"] = 3722882365, ["BeaverBattleTank"] = 3722882491, ["SpiderSawmill"] = 3722882610, ["CloudCutter"] = 3722882702, ["SawbladeSamurai"] = 3722882838, ["AxeMagician"] = 3722882928, ["MechaWoodpecker"] = 3722883046, ["Lumbertron9000"] = 3722883156, ["BeaverBattalion"] = 3722883245, ["AxeCyclone"] = 3722883376, ["TurboBeaverExpress"] = 3722883465, ["ThunderChopper"] = 3722883565, ["TreeEraser"] = 3722883710, ["BeaverOverlord"] = 3722883816, ["TimeCutter"] = 3722883968, ["FlyingFortress"] = 3722884065, ["PlanetarySawmill"] = 3722884158, ["InfiniteAxe"] = 3722884275, ["SawbladeSeraph"] = 3722884360, ["TreesWorstNightmare"] = 3722884417, ["BeaverExe"] = 3722884530, ["UnemployedLumberjack"] = 3722884670, ["PaperCutTitan"] = 3722884786, ["TheAdmin"] = 3722884880, ["InfiniteStack"] = 3722885015, ["InvisibleSteve"] = 3722885136, ["Error404"] = 3722885268, ["Starpecker"] = 3722885377, ["NightShift"] = 3722885491, ["BlackHoleBeaver"] = 3722885605, ["BigDipper"] = 3722885749, ["SunSaw"] = 3722886188, ["OrbitalStrike"] = 3722886308, ["SkyWhale"] = 3722886397, ["AuroraWyrm"] = 3722886480, ["UnicornDriller"] = 3722886590, ["KarateHand"] = 3722886646, ["PrismSplitter"] = 3722886741, ["TitanBeaver"] = 3722886876, ["Tesseract"] = 3722887041, ["PortalCrew"] = 3722887172, ["PlaidKaiju"] = 3722887244, ["PaulBunyan"] = 3722887331, ["PhoenixPecker"] = 3724799486, ["ForgeBeaver"] = 3724800058, ["LanternLumberjack"] = 3724800293, ["EmberGliders"] = 3724800740, ["BlazeRider"] = 3724801541, ["AfterburnerAce"] = 3724801862, ["ClockworkKnight"] = 3724802149, ["DragonRider"] = 3724802465, ["CometSquirrel"] = 3724802701, ["EclipsePecker"] = 3724803053, ["LastLumberjack"] = 3724803400, ["HaloDrones"] = 3724803659, ["BeaverOmega"] = 3724803961, ["EclipseWyrm"] = 3724804193, ["FinalBoss"] = 3724804486, ["OmegaCarrier"] = 3724804682, ["WormholeSquirrel"] = 3727294082, ["MirrorJack"] = 3727294294, ["InfinityChainsaw"] = 3727294495, ["FractalWoodbot"] = 3727294750, ["MobiusBeaver"] = 3727294921, ["Ouroboros"] = 3727295043, ["TimeLoopLumberjack"] = 3727293823, ["InfinityExpress"] = 3727295236, ["CherubBeaver"] = 3730649811, ["HaloSquirrel"] = 3730649931, ["ChoirOfChoppers"] = 3730650116, ["TrumpetHerald"] = 3730650233, ["HarpSawAngel"] = 3730650352, ["PegasusRanger"] = 3730650474, ["CloudChariot"] = 3730650612, ["SkyWarden"] = 3730650758, ["RiftRabbit"] = 3734731045, ["PixelJack"] = 3734731283, ["UpsideDownJack"] = 3734731411, ["RealityTailor"] = 3734731556, ["DoorToElsewhere"] = 3734731676, ["VoidAngler"] = 3734731799, ["RiftHydra"] = 3734731913, ["KnightBetweenWorlds"] = 3734732089, ["DinoHatchling"] = 3734732217, ["SabreSawCat"] = 3734732420, ["FirstWheel"] = 3734732579, ["Megalodon"] = 3734732737, ["VenusChomper"] = 3734732890, ["PteroLift"] = 3734733052, ["BrachioSaw"] = 3734733227, ["WorldTurtle"] = 3734733379},
		["spots"] = {{["from"] = 0, ["product"] = 3722887594}, {["from"] = 8, ["product"] = 3722887676}, {["from"] = 16, ["product"] = 3722887747}, {["from"] = 24, ["product"] = 3722887830}, {["from"] = 32, ["product"] = 3722887973}, {["from"] = 40, ["product"] = 3722888048}},
		["unitLevels"] = {{["from"] = 1, ["product"] = 3722888302}, {["from"] = 4, ["product"] = 3722888400}, {["from"] = 7, ["product"] = 3722888475}},
		["upgrades"] = {["expandPlot"] = {{["from"] = 0, ["product"] = 3722888645}, {["from"] = 1, ["product"] = 3722888698}, {["from"] = 2, ["product"] = 3722888849}, {["from"] = 3, ["product"] = 3722888942}, {["from"] = 4, ["product"] = 3722889018}}, ["widenSides"] = {{["from"] = 0, ["product"] = 3734786003}, {["from"] = 1, ["product"] = 3734786106}, {["from"] = 2, ["product"] = 3734786196}, {["from"] = 3, ["product"] = 3734786280}, {["from"] = 4, ["product"] = 3734786383}, {["from"] = 5, ["product"] = 3734786480}}, ["rollLuck"] = {{["from"] = 0, ["product"] = 3722889264}, {["from"] = 20, ["product"] = 3722889327}}, ["rollSpots"] = {{["from"] = 0, ["product"] = 3722889423}, {["from"] = 1, ["product"] = 3722889486}, {["from"] = 2, ["product"] = 3722889562}, {["from"] = 3, ["product"] = 3722889628}}, ["tree"] = {{["from"] = 0, ["product"] = 3722889787}, {["from"] = 1, ["product"] = 3722889839}, {["from"] = 2, ["product"] = 3722889885}, {["from"] = 3, ["product"] = 3722889936}, {["from"] = 4, ["product"] = 3722889997}, {["from"] = 5, ["product"] = 3722890050}, {["from"] = 6, ["product"] = 3722890119}, {["from"] = 7, ["product"] = 3722890152}, {["from"] = 8, ["product"] = 3722890168}, {["from"] = 9, ["product"] = 3722890198}, {["from"] = 10, ["product"] = 3722890275}, {["from"] = 11, ["product"] = 3722890312}, {["from"] = 12, ["product"] = 3724805283}, {["from"] = 13, ["product"] = 3724805469}, {["from"] = 14, ["product"] = 3724805714}, {["from"] = 15, ["product"] = 3724806080}, {["from"] = 16, ["product"] = 3724806196}, {["from"] = 17, ["product"] = 3730649652}, {["from"] = 18, ["product"] = 3734546318}, {["from"] = 19, ["product"] = 3734546471}, {["from"] = 20, ["product"] = 3734546597}}, ["crewDps"] = {{["from"] = 0, ["product"] = 3722890861}, {["from"] = 25, ["product"] = 3736101330}}, ["crewSpeed"] = {{["from"] = 0, ["product"] = 3722891016}}, ["crewCapacity"] = {{["from"] = 0, ["product"] = 3722891190}, {["from"] = 25, ["product"] = 3736101369}}, ["autoRoll"] = {{["from"] = 0, ["product"] = 3722891362}}, ["autoSpeed"] = {{["from"] = 0, ["product"] = 3722891274}}},
		["fuseSlots"] = {{["from"] = 1, ["product"] = 3734764056}, {["from"] = 2, ["product"] = 3734764148}},
		["mutations"] = {["Frosted"] = 3722891551, ["Spore"] = 3722891635, ["Candy"] = 3722891719, ["Crystal"] = 3722891848, ["Molten"] = 3722891984, ["Golden"] = 3722892087, ["Cosmic"] = 3722892244, ["Elder"] = 3722892345}
	},
	Products = {
		["offline5x"] = 3722892454,
		["skipAllOnline"] = 3722892518,
		["starter"] = 3722894193,
		["starterRestricted"] = 3722894273,
		["halloween"] = 3723338675,
		["limitedEdition"] = 3726651631,
		["lumberBaron"] = 3731714192,
		["puppetTheatre"] = 3736947131,
		["nutcracker"] = 3738139540,
		["eventShop"] = 3735162686,
		["fusionSkips"] = {3722892593, 3722892661, 3722892701, 3722892775, 3722892842, 3722892898, 3722892937, 3722892971, 3722893035, 3722893100, 3724806359, 3724806560, 3727295539, 3730650897, 3734733497, 3734733605},
		["spins"] = {["one"] = 3722893172, ["five"] = 3722893244},
		["adminWheelSpins"] = {["one"] = 3727295946, ["five"] = 3727296184},
		["perks"] = {["autoCollect"] = 3722893406, ["autoBuy"] = 3722893488, ["fasterRolls"] = 3722893533, ["doubleCash"] = 3722893603, ["doubleOffline"] = 3722893666},
		["cashPacks"] = {3722893759, 3722893830, 3722893890, 3722893961, 3722894073},
		["luckyRolls"] = {["one"] = 3722894408, ["five"] = 3722894462},
		["serverLuck"] = {["x2"] = 3722894508, ["x3"] = 3722894550, ["x5"] = 3722894604},
		["chests"] = {["one"] = 3722894694, ["three"] = 3722894737, ["ten"] = 3722894778},
		["ads"] = {["cash"] = 3733043588, ["offline"] = 3733043665},
		["gifts"] = {["autoCollect"] = 3722894856, ["autoBuy"] = 3722894940, ["fasterRolls"] = 3722895010, ["doubleCash"] = 3722895055, ["doubleOffline"] = 3722895093, ["starter"] = 3722895480, ["halloween"] = 3723338747, ["eventShop"] = 3735162821, ["cashPacks"] = {3722895196, 3722895259, 3722895313, 3722895370, 3722895415}}
	},
	Attr = {
		["cash"] = "Cash",
		["fallCurrency"] = "FallCurrency",
		["carriedLogs"] = "CarriedLogs",
		["tutorialStep"] = "TutorialStep",
		["dataLoaded"] = "DataLoaded",
		["earnRate"] = "EarnRate",
		["friendsHere"] = "FriendsHere",
		["paidRandomItemsRestricted"] = "PaidRandomItemsRestricted",
		["paidItemTradingAllowed"] = "PaidItemTradingAllowed",
		["tradeStatus"] = "TradeStatus",
		["tradeUnlocksAt"] = "TradeUnlocksAt",
		["tradeRequests"] = "TradeRequests",
		["tradeBlocked"] = "TradeBlocked",
		["tradeAsks"] = "TradeAsks",
		["tradeHistory"] = "TradeHistory",
		["receivedAt"] = "ReceivedAt",
		["perkPrefix"] = "Perk_",
		["luckyRolls"] = "LuckyRolls",
		["extraSpins"] = "ExtraSpins",
		["rainbowPrompt"] = "Rainbow",
		["goldPrompt"] = "GoldPrompt",
		["starterBought"] = "StarterBought",
		["bestUnit"] = "BestUnit",
		["bestUnitPower"] = "BestUnitPower",
		["serverLuck"] = "ServerLuck",
		["serverLuckUntil"] = "ServerLuckUntil",
		["testStockLeft"] = "TestStockLeft",
		["testTradeOpen"] = "TestTradeOpen",
		["testStore"] = "TestStore",
		["testTradeCrashAt"] = "TestTradeCrashAt",
		["testFriends"] = "TestFriends",
		["testTradePolicyOff"] = "TestTradePolicyOff",
		["adminAbuseStartsAt"] = "AdminAbuseStartsAt",
		["adminAbuseEndsAt"] = "AdminAbuseEndsAt",
		["adminAbuseLuck"] = "AdminAbuseLuck",
		["adminAbuseCash"] = "AdminAbuseCash",
		["adminAbuseWheel"] = "AdminAbuseWheel",
		["adminAbuseInvasion"] = "AdminAbuseInvasion",
		["adminAbuseScript"] = "AdminAbuseScript",
		["adminChopAt"] = "AdminChopAt",
		["adminAbuseSpinAt"] = "AdminAbuseSpinAt",
		["adminWheelSpins"] = "AdminWheelSpins",
		["adminWheelPaid"] = "AdminWheelPaid",
		["sinkAt"] = "SinkAt",
		["testAdminAbuseIn"] = "TestAdminAbuseIn",
		["testAdminLine"] = "TestAdminLine",
		["serverEventId"] = "ServerEventId",
		["serverEventStartsAt"] = "ServerEventStartsAt",
		["serverEventEndsAt"] = "ServerEventEndsAt",
		["testServerEvent"] = "TestServerEvent",
		["weekendStartsAt"] = "WeekendStartsAt",
		["weekendEndsAt"] = "WeekendEndsAt",
		["weekendLogs"] = "WeekendLogs",
		["testWeekendIn"] = "TestWeekendIn",
		["harvestSeed"] = "HarvestSeed",
		["harvestPicked"] = "HarvestPicked",
		["mapPlants"] = "MapPlants",
		["mapCash"] = "MapCash",
		["skipTutorial"] = "SkipTutorial",
		["freshData"] = "FreshData",
		["leaderboardEntries"] = "Entries",
		["owner"] = "OwnerUserId",
		["collectedLogs"] = "CollectedLogs",
		["autoCollectOn"] = "AutoCollectOn",
		["pileSoldAt"] = "PileSoldAt",
		["treeTier"] = "TreeTier",
		["rolling"] = "Rolling",
		["rollIsAuto"] = "RollIsAuto",
		["autoRolling"] = "AutoRolling",
		["spotsBought"] = "SpotsBought",
		["fuseType"] = "FuseType",
		["fuseDoneAt"] = "FuseDoneAt",
		["fuseSlots"] = "FuseSlots",
		["fusions"] = "Fusions",
		["spotsOwned"] = "SpotsOwned",
		["wideSpot"] = "WideSpot",
		["padlocked"] = "Padlocked",
		["fitWidth"] = "FitWidth",
		["fitHeight"] = "FitHeight",
		["sideIndex"] = "SideIndex",
		["spotIndex"] = "SpotIndex",
		["occupant"] = "Occupant",
		["active"] = "Active",
		["rarity"] = "Rarity",
		["unitId"] = "UnitId",
		["restored"] = "Restored",
		["stored"] = "Stored",
		["hotbar"] = "Hotbar",
		["cameFrom"] = "CameFrom",
		["inventoryOpened"] = "InventoryOpened",
		["arcadeOpeningSeen"] = "ArcadeOpeningSeen",
		["autoEquip"] = "AutoEquip",
		["unitType"] = "UnitType",
		["chopStyle"] = "ChopStyle",
		["gait"] = "Gait",
		["reach"] = "Reach",
		["phase"] = "Phase",
		["burst"] = "Burst",
		["chopOffset"] = "ChopOffset",
		["carryOffset"] = "CarryOffset",
		["arc"] = "Arc",
		["bounce"] = "Bounce",
		["grounded"] = "Grounded",
		["turns"] = "Turns",
		["stopToChop"] = "StopToChop",
		["tumble"] = "Tumble",
		["swerve"] = "Swerve",
		["shot"] = "Shot",
		["tilt"] = "Tilt",
		["whirl"] = "Whirl",
		["hold"] = "Hold",
		["portal"] = "Portal",
		["roll"] = "Roll",
		["loop"] = "Loop",
		["ahead"] = "Ahead",
		["tip"] = "Tip",
		["stroke"] = "Stroke",
		["steady"] = "Steady",
		["flap"] = "Flap",
		["spread"] = "Spread",
		["wave"] = "Wave",
		["clockwork"] = "Clockwork",
		["state"] = "State",
		["walkFrom"] = "WalkFrom",
		["walkTo"] = "WalkTo",
		["walkAt"] = "WalkAt",
		["walkTimes"] = "WalkTimes",
		["ringRest"] = "RingRest",
		["slideFrom"] = "SlideFrom",
		["slideTo"] = "SlideTo",
		["slideAt"] = "SlideAt",
		["ringSlideUntil"] = "RingSlideUntil",
		["haste"] = "Haste",
		["dropAt"] = "DropAt",
		["placedAt"] = "PlacedAt",
		["placedFrom"] = "PlacedFrom",
		["placedScale"] = "PlacedScale",
		["tier"] = "Tier",
		["growAt"] = "GrowAt",
		["trunkRadius"] = "TrunkRadius",
		["crownBase"] = "CrownBase",
		["logBark"] = "LogBark",
		["logGrain"] = "LogGrain",
		["logRing"] = "LogRing",
		["logPith"] = "LogPith",
		["hp"] = "Hp",
		["maxHp"] = "MaxHp"
	},
	World = {
		["SPOT_PLATFORM"] = "Platform",
		["SPOT_TRIM"] = "Trim",
		["COPY_STAND"] = "CopyStand",
		["PEDESTAL_UNIT"] = "Unit",
		["PLOT_PATHS"] = {"Root", "TreeSite", "Ground", "Sides", "Base.CollectArea.Pad", "Base.AutoCollectSign.Panel.Face.Toggle.Label", "Base.AutoCollectSign.Panel.Face.Hint", "Base.AutoCollectSign.ClickDetector", "Base.AdSign.Panel.Face.Watch.Label", "Base.AdSign.Panel.Face.Hint", "Base.SellPoint.Pad", "Base.SellPoint.Pad.LogDrop", "Base.SellPoint.Pad.LogIntake", "Base.SellPoint.Pad.CardAnchor", "Base.SellPoint.LabelAnchor.SellLabel.Title", "Base.SellPoint.LabelAnchor.SellLabel.Price", "Base.SellPoint.LabelAnchor.SellLabel.Boosts", "Base.RollMachine.Machine", "Base.RollMachine.Lever.Arm", "Base.RollMachine.Lever.Hub", "Base.RollMachine.AutoLever.Arm", "Base.RollMachine.AutoLever.Hub", "Base.RollMachine.AutoLever.Pad", "Base.RollMachine.RollSpots", "Base.UpgradeBoards.ExpandBoard.Panel", "Base.UpgradeBoards.RollBoard.Panel", "Base.UpgradeBoards.TreeBoard.Panel", "Base.UpgradeBoards.CrewBoard.Panel", "Base.FuseMachine.Pad", "Base.FuseMachine.Orb.Core", "Base.FuseMachine.Sap.GiantStand", "Base.FuseMachine.RuneRing", "Base.FuseMachine.LabelAnchor.FuseLabel.Title", "Base.FuseMachine.LabelAnchor.FuseLabel.Time", "Base.Spawn", "Base.Mailbox.Pad", "Base.Mailbox.Pad.CardAnchor", "Base.Pedestal.Spot", "Base.PlantSpots", "Base.NameAnchor.NameTag.Ring.Avatar", "Base.NameAnchor.NameTag.PlayerName"},
		["TREE_PATHS"] = {"Root.FallHinge", "Stump", "Top.Trunk", "Top.Canopy"},
		["UNIT_PATHS"] = {"Root", "CarriedLogs"},
		["UNIT_CHAT_TAG"] = "UnitChat",
		["UNIT_CHAT_LINES"] = "ChatLines",
		["CHOP_JOINT"] = "ChopJoint",
		["SPIN_JOINT"] = "SpinJoint",
		["BODY_JOINT"] = "BodyJoint",
		["STEP_JOINT"] = "StepJoint",
		["WHEEL_JOINT"] = "WheelJoint",
		["ARM_JOINT"] = "ArmJoint",
		["POSE_JOINT"] = "PoseJoint",
		["FLAP_JOINT"] = "FlapJoint",
		["DIRT_EMITTER"] = "Dirt",
		["CRUNCH_EMITTER"] = "Crunch",
		["LOGS"] = {["folder"] = "Logs", ["plain"] = "Plain"},
		["PLOTS_FOLDER"] = "Plots",
		["TREE_NAME"] = "Tree",
		["UNITS_FOLDER"] = "Units",
		["PILE_FOLDER"] = "Pile",
		["ROLLED_FOLDER"] = "Rolled",
		["FUSE_STANDING_FOLDER"] = "Standing",
		["SPIN_SEGMENT_ATTRIBUTE"] = "SpinSegment",
		["ADMIN_WHEEL_NAME"] = "AdminAbuseSpin",
		["PROMPT_DISTANCE"] = {["plant"] = 8, ["cash"] = 8, ["rollSpot"] = 8, ["pad"] = 9, ["machine"] = 10},
		["CARD_ANCHOR"] = "CardAnchor",
		["CARD_REACH"] = 14,
		["REACH_SLACK"] = 6,
		["AUTO_COLLECT_SIGN_REACH"] = 14,
		["UFO_MODEL"] = "Ufo",
		["UFO_PATHS"] = {"Root.Beam", "Barrel.Turret", "Lens.BeamFrom", "Hit.Point"},
		["GOLDEN_SPROUT_MODEL"] = "GoldenSprout",
		["GOLDEN_SPROUT_PATHS"] = {"Pad"},
		["CASH_STACK_MODEL"] = "CashStack",
		["CASH_STACK_PATHS"] = {"Pad"},
		["MAP_GROUND_PATHS"] = {"Island", "Roots", "Hub.Stump"},
		["BOARD_REACH"] = 30,
		["AD_SIGN_REACH"] = 30
	},
	Rewards = {
		["LUCKY_ROLL_ODDS"] = 10,
		["REWARD_MIN_EARN_RATE"] = 2,
		["DAY_SECONDS"] = 86400,
		["ONLINE_START_ATTRIBUTE"] = "OnlineStart",
		["DAILY_STREAK_ATTRIBUTE"] = "DailyStreak",
		["DAILY_READY_ATTRIBUTE"] = "DailyReady",
		["OFFLINE_CASH_ATTRIBUTE"] = "OfflineCash",
		["ONLINE_REWARDS"] = {{["minutes"] = 2, ["reward"] = {["kind"] = "Cash", ["minutes"] = 2}}, {["minutes"] = 7, ["reward"] = {["kind"] = "Unit", ["above"] = 0}}, {["minutes"] = 17, ["reward"] = {["kind"] = "Cash", ["minutes"] = 5}}, {["minutes"] = 27, ["reward"] = {["kind"] = "Cash", ["minutes"] = 10}}, {["minutes"] = 42, ["reward"] = {["kind"] = "Unit", ["above"] = 1, ["oneLessFrom"] = 11}}, {["minutes"] = 57, ["reward"] = {["kind"] = "Cash", ["minutes"] = 20}}, {["minutes"] = 117, ["reward"] = {["kind"] = "Unit", ["above"] = 2, ["oneLessFrom"] = 8, ["minutes"] = 45}}},
		["DAILY_REWARDS"] = {{["kind"] = "Cash", ["minutes"] = 5}, {["kind"] = "Unit", ["above"] = 0}, {["kind"] = "Cash", ["minutes"] = 15}, {["kind"] = "Unit", ["above"] = 1}, {["kind"] = "Cash", ["minutes"] = 30}, {["kind"] = "LuckyRoll"}, {["kind"] = "Unit", ["above"] = 2}}
	},
	Spin = {
		["SPIN_SECONDS"] = 6,
		["SPIN_TURNS"] = 5,
		["SPIN_SPREAD_DEGREES"] = 15,
		["SPIN_READY_ATTRIBUTE"] = "SpinReady",
		["FIRST_SPIN_SECONDS"] = 600,
		["SPIN_OPENS_ATTRIBUTE"] = "SpinOpensAt",
		["SPIN_READY_NOTICE"] = "Free spin ready!",
		["DAILY_SPIN_ATTR"] = {["from"] = "DailySpinFrom", ["to"] = "DailySpinTo", ["at"] = "DailySpinAt"},
		["ADMIN_SPIN_ATTR"] = {["from"] = "AdminSpinFrom", ["to"] = "AdminSpinTo", ["at"] = "AdminSpinAt"},
		["SPIN_PRIZES"] = {{["chance"] = 30, ["reward"] = {["kind"] = "Cash", ["minutes"] = 5}}, {["chance"] = 12, ["reward"] = {["kind"] = "Unit", ["above"] = 0}}, {["chance"] = 20, ["reward"] = {["kind"] = "Cash", ["minutes"] = 15}}, {["chance"] = 7, ["reward"] = {["kind"] = "Seeds", ["falls"] = 3}}, {["chance"] = 10, ["reward"] = {["kind"] = "Cash", ["minutes"] = 30}}, {["chance"] = 5, ["reward"] = {["kind"] = "Unit", ["above"] = 1}}, {["chance"] = 15, ["reward"] = {["kind"] = "Seeds", ["falls"] = 1}}, {["chance"] = 1, ["reward"] = {["kind"] = "LuckyRoll"}}},
		["SEGMENT_DEGREES"] = 45
	},
	Loyalty = {
		Rewards = {
	{
		["id"] = "Favorite",
		["unit"] = "StarSapling",
		["task"] = "Like and favourite the game",
		["hint"] = "Like & favourite",
		["plaque"] = "LIKE + FAV"
	},
	{
		["id"] = "Hour1",
		["unit"] = "CuckooChopper",
		["task"] = "Play for 1 hour",
		["hint"] = "Play 1 hour",
		["plaque"] = "1 HOUR",
		["seconds"] = 3600
	},
	{
		["id"] = "Hour10",
		["unit"] = "LumberHound",
		["task"] = "Play for 10 hours",
		["hint"] = "Play 10 hours",
		["plaque"] = "10 HOURS",
		["seconds"] = 36000
	},
	{
		["id"] = "Hour24",
		["unit"] = "RoundTheClockDuo",
		["task"] = "Play for 24 hours",
		["hint"] = "Play 24 hours",
		["plaque"] = "24 HOURS",
		["seconds"] = 86400
	},
	{
		["id"] = "AdminAbuse",
		["unit"] = "FrontRowFan",
		["task"] = "Play 30 minutes in Admin Abuse events",
		["hint"] = "30 min in Admin Abuse",
		["plaque"] = "30 MIN AA",
		["eventSeconds"] = 1800
	},
	{
		["id"] = "Day3",
		["unit"] = "Camper",
		["task"] = "Play for 3 days",
		["hint"] = "Play 3 days",
		["plaque"] = "3 DAYS",
		["seconds"] = 259200
	},
	{
		["id"] = "Day7",
		["unit"] = "OakGuardian",
		["task"] = "Play for 7 days",
		["hint"] = "Play 7 days",
		["plaque"] = "7 DAYS",
		["seconds"] = 604800
	},
	{
		["id"] = "Friends30m",
		["unit"] = "BuddySaw",
		["task"] = "Play 30 minutes with a friend",
		["hint"] = "30 min with a friend",
		["plaque"] = "FRIEND 30 MIN",
		["friendSeconds"] = 1800
	},
	{
		["id"] = "Friends3h",
		["unit"] = "TotemPals",
		["task"] = "Play 3 hours with a friend",
		["hint"] = "3 hours with a friend",
		["plaque"] = "FRIEND 3 HOURS",
		["friendSeconds"] = 10800
	},
	{
		["id"] = "Friends10h",
		["unit"] = "FriendshipMech",
		["task"] = "Play 10 hours with a friend",
		["hint"] = "10 hours with a friend",
		["plaque"] = "FRIEND 10 HOURS",
		["friendSeconds"] = 36000
	}
},
		["LOYALTY_START_ATTRIBUTE"] = "LoyaltyStart",
		["LOYALTY_EVENT_SECONDS_ATTRIBUTE"] = "LoyaltyEventSeconds",
		["LOYALTY_EVENT_EARNED_ATTRIBUTE"] = "LoyaltyEventEarned",
		["LOYALTY_FRIEND_SECONDS_ATTRIBUTE"] = "LoyaltyFriendSeconds",
		["FAVORITE_CHECKS"] = {"Inventory", "Prompt"}
	},
	Perks = {
		Ids = {"autoCollect", "autoBuy", "fasterRolls", "doubleCash", "doubleOffline"},
		Names = {autoCollect = "Auto Collect", autoBuy = "Auto Buy", fasterRolls = "Faster Rolls", doubleCash = "2x Cash", doubleOffline = "2x Offline Cash"},
		CashPerks = {doubleCash = true, doubleOffline = true},
		AttributePrefix = "Perk_"
	},
	TreeNames = {
	"Oak",
	"Pine",
	"Cherry Blossom",
	"Maple",
	"Redwood",
	"Palm",
	"Giant Mushroom",
	"Candy Tree",
	"Crystal Tree",
	"Lava Tree",
	"Golden Tree",
	"Cosmic Tree",
	"World Tree",
	"Storm Tree",
	"Clockwork Tree",
	"Dragon Tree",
	"Glitch Tree",
	"Radiant Tree",
	"Angel Tree",
	"Rift Tree",
	"Titan\'s Hand",
	"Ruin Tree"
},
	Tutorial = {
		Steps = {"roll", "buyUnit", "buySpot", "place", "collect", "sell"},
		FirstRollRarity = 1,
		TutorialSpots = 1,
		FirstTripHaste = 2
	},
	Codes = {
		ConfigKey = "codes",
		MaxLength = 40
	},
	RemoteNames = {
		ClientToServer = {"Roll", "GatherPlant", "GatherMapPickup", "BuyRolled", "PlaceUnit", "RemoveUnit", "BuySpot", "PickUpLogs", "SellLogs", "BuyUpgrade", "StartAutoRoll", "SetPadlock", "StopAutoRoll", "UpgradeUnit", "MaxUnit", "SetAutoEquip", "SellUnits", "SetHotbar", "InventoryOpened", "Teleport", "ScreenView", "ClaimOfflineEarnings", "WatchOfflineAd", "WatchCashAd", "OfflineOffers", "ClaimOnlineReward", "ClaimDailyReward", "SpinWheel", "SpinAdminWheel", "ChangeSetting", "BuyMutation", "BuyProduct", "ApplyMutation", "FuseUnits", "ClaimFusion", "BuyFuseSlot", "RedeemCode", "FavoritePromptShown", "AnswerFavorite", "FollowPromptDone", "ArcadeOpeningSeen", "ClaimLoyalty", "AutoRejoin", "AutoRejoinCancelled", "AutoRejoinReturned", "RequestTrade", "AnswerTrade", "SetTradeBlocked", "SetTradeRequests", "TradeOffer", "TradeReady", "TradeConfirm", "TradeCancel", "RobloxBlocked", "TimberTapStart", "TimberTapChops"},
		ServerToClient = {"TreeFell", "TreeUpgraded", "Notice", "CashEarned", "Spent", "ChestOpened", "FavoritePrompt", "FollowPrompt", "AutoRejoinFailed", "AdFinished", "CodeResult", "AdminLine", "TradeRequested", "TradeRequestEnded", "TradeChanged", "TimberTapRun", "TimberTapPieces", "TimberTapEnded"}
	},
	HubPaths = {
		ShopPad = {"Map", "Hub", "ShopPad", "Pad"},
		LoyaltyPad = {"Map", "Hub", "LoyaltyStand", "Pad"},
		ArcadePad = {"Map", "Hub", "Arcade", "Pad"},
		DailySpinPad = {"Map", "Hub", "DailySpin", "Pad"},
		HubSpawn = {"SpawnLocation"}
	},
	UnitAttributes = {level = "Level", giant = "Giant", mutation = "Mutation", unitType = "UnitType", unitId = "UnitId", rarity = "Rarity"},
	TierLogValues = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 18, 21, 24, 29, 34, 39, 49, 69, 99},
	PlantSeeds = {1, 1, 2, 4, 8, 15, 30, 65, 130, 250, 500, 1000, 2000, 4000, 8000, 16000, 33000, 65000, 130000, 260000, 520000, 1050000},
	Observed = {HotbarSlots = 6, TeleportDestinations = {"Hub", "Base"}, ScreenViewValues = {"InCutscene", ""}},
	Inferred = {ApproachMargin = 2, ServerDistanceValidation = "unknown"},
	}

	GameData.RarityTuning = {}
	for index, speed in ipairs(GameData.RaritySpeed) do
		local step = index - 1
		GameData.RarityTuning[index] = {dps = 10 * 8 ^ step, speed = speed, capacity = 5 * 8 ^ step, price = 25 * 32 ^ step}
	end

	GameData.getSpotPrice = function(bought)
		return math.floor(100 * 1.75 ^ bought)
	end
	GameData.getUpgradeCost = function(id, level)
		local upgrade = GameData.Upgrades[id]
		return math.floor(upgrade.baseCost * upgrade.costGrowth ^ level)
	end
	GameData.getUnitUpgradeCost = function(price, level)
		return math.max(10, math.floor(price * 0.5 * 1.6 ^ level))
	end
	GameData.getTierLogValue = function(tier)
		return 5 * GameData.TierLogValues[math.clamp(tier, 1, #GameData.TierLogValues)]
	end
	GameData.getAutoRollSeconds = function(level)
		return 3 - 0.2 * level
	end
	GameData.getTreeHp = function(tier)
		return 6000 * 8 ^ (tier - 1)
	end
	GameData.getRewardCashAt = function(earnRate, minutes)
		return math.floor(math.max(earnRate, 2) * minutes * 60)
	end

	local unitTuningCache = {}
	GameData.getUnitTuning = function(unitId)
		local unit = GameData.Units[unitId]
		if not unit then
			return nil
		end
		if unitTuningCache[unitId] then
			return unitTuningCache[unitId]
		end
		local base = GameData.RarityTuning[unit.rarity]
		if not base then
			return nil
		end
		local previous = GameData.RarityTuning[unit.rarity - 1] or base
		local nextTier = GameData.RarityTuning[unit.rarity + 1]
		local siblings = {}
		for _, id in ipairs(GameData.UnitOrder) do
			if GameData.Units[id].rarity == unit.rarity then
				table.insert(siblings, id)
			end
		end
		table.sort(siblings, function(a, b)
			return (GameData.Units[a].rollOdds or math.huge) < (GameData.Units[b].rollOdds or math.huge)
		end)
		local position = table.find(siblings, unitId) or 0
		local fraction = #siblings <= 1 and 0 or (position - 1) / (#siblings - 1)
		local result = {}
		for _, key in ipairs({"dps", "speed", "capacity", "price"}) do
			local upper = nextTier and nextTier[key] or (base[key] * base[key] / previous[key])
			result[key] = base[key] * (upper / base[key]) ^ (fraction * GameData.Tuning.RARITY_CLIMB[key])
		end
		result.price = math.round(result.price)
		unitTuningCache[unitId] = result
		return result
	end
	GameData.getUnitUpgradePrice = function(unitId, level, giant)
		local tuning = GameData.getUnitTuning(unitId)
		local price = (tuning and tuning.price or 0) * (giant == true and GameData.Tuning.GIANT_PRICE or 1)
		return GameData.getUnitUpgradeCost(price, math.max(level - 1, 0))
	end

	local RemoteSchema = {
		Roll = {path = "ReplicatedStorage.Remotes.Roll", kind = "RemoteEvent", params = {}, minInterval = GameData.Tuning.ROLL_SECONDS, status = "verified"},
		BuyRolled = {path = "ReplicatedStorage.Remotes.BuyRolled", kind = "RemoteEvent", params = {{name = "spotIndex", type = "number", values = "SpotIndex of roll spot"}}, minInterval = 0.1, status = "verified"},
		PlaceUnit = {path = "ReplicatedStorage.Remotes.PlaceUnit", kind = "RemoteEvent", params = {{name = "sideName", type = "string", values = "Side model name"}, {name = "spotIndex", type = "number", values = "SpotIndex"}}, minInterval = 0.1, status = "verified"},
		BuySpot = {path = "ReplicatedStorage.Remotes.BuySpot", kind = "RemoteEvent", params = {{name = "sideName", type = "string", values = "Side model name"}, {name = "spotIndex", type = "number", values = "SpotIndex"}}, minInterval = 0.1, status = "verified"},
		PickUpLogs = {path = "ReplicatedStorage.Remotes.PickUpLogs", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
		SellLogs = {path = "ReplicatedStorage.Remotes.SellLogs", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
		BuyUpgrade = {path = "ReplicatedStorage.Remotes.BuyUpgrade", kind = "RemoteEvent", params = {{name = "upgradeId", type = "string", values = GameData.UpgradeIds}}, minInterval = 0.1, status = "verified"},
		UpgradeUnit = {path = "ReplicatedStorage.Remotes.UpgradeUnit", kind = "RemoteEvent", params = {{name = "unitId", type = "string", values = "UnitId attribute"}}, minInterval = 0.1, status = "verified"},
		SetHotbar = {path = "ReplicatedStorage.Remotes.SetHotbar", kind = "RemoteEvent", params = {{name = "slots", type = "table", values = "six strings"}}, minInterval = 0.1, status = "verified"},
		Teleport = {path = "ReplicatedStorage.Remotes.Teleport", kind = "RemoteEvent", params = {{name = "destination", type = "string", values = GameData.Observed.TeleportDestinations}}, minInterval = 0.5, status = "verified"},
		BuyMutation = {path = "ReplicatedStorage.Remotes.BuyMutation", kind = "RemoteEvent", params = {{name = "mutationId", type = "string", values = "Mutations id"}}, minInterval = 0.1, status = "verified"},
		ApplyMutation = {path = "ReplicatedStorage.Remotes.ApplyMutation", kind = "RemoteEvent", params = {{name = "unitId", type = "string", values = "UnitId"}, {name = "mutationId", type = "string", values = "Mutations id"}}, minInterval = 0.1, status = "verified"},
		ClaimDailyReward = {path = "ReplicatedStorage.Remotes.ClaimDailyReward", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
		ClaimOnlineReward = {path = "ReplicatedStorage.Remotes.ClaimOnlineReward", kind = "RemoteEvent", params = {{name = "index", type = "number", values = "zero based"}}, minInterval = 0.1, status = "verified"},
		ClaimLoyalty = {path = "ReplicatedStorage.Remotes.ClaimLoyalty", kind = "RemoteEvent", params = {{name = "rewardId", type = "string", values = "Loyalty Rewards id"}}, minInterval = 0.1, status = "partially verified"},
		StartAutoRoll = {path = "ReplicatedStorage.Remotes.StartAutoRoll", kind = "RemoteEvent", params = {{name = "rarities", type = "table", values = "rarity indices"}, {name = "newOnly", type = "boolean", values = "true or false"}}, minInterval = 1, status = "verified"},
		StopAutoRoll = {path = "ReplicatedStorage.Remotes.StopAutoRoll", kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified"},
		SetAutoEquip = {path = "ReplicatedStorage.Remotes.SetAutoEquip", kind = "RemoteEvent", params = {{name = "enabled", type = "boolean", values = "true or false"}}, minInterval = 0.5, status = "verified"},
		SpinWheel = {path = "ReplicatedStorage.Remotes.SpinWheel", kind = "RemoteEvent", params = {}, minInterval = 1, status = "partially verified"},
		GatherMapPickup = {path = "ReplicatedStorage.Remotes.GatherMapPickup", kind = "RemoteEvent", params = {{name = "kind", type = "string", values = "Plant or Cash"}, {name = "pickupId", type = "unknown", values = "unknown"}}, minInterval = 0.1, status = "unverified"},
		FuseUnits = {path = "ReplicatedStorage.Remotes.FuseUnits", kind = "RemoteEvent", params = {{name = "unitType", type = "unknown", values = "unknown"}}, minInterval = 0.1, status = "unverified"}
	}

	local State = {
		movementMethod = "Click To Move",
		movementTarget = "Collect Pad",
		clickDestination = false,
		showMarker = true,
		usePathfinding = false,
		arrivalDistance = 4,
		moveTimeout = 10,
		minRarityBuy = 1,
		minRarityPlace = 1,
		autoRollRarities = {},
		autoRollNewOnly = false,
		upgradeSelection = {},
		mutationChoice = "Frosted",
		mutationStock = 1,
		walkSpeed = 24,
		antiAfk = false,
		master = false,
		progressDelay = 1.5,
		on = {},
		delays = {},
		notified = {},
		notifiedAt = {},
		purchaseAt = 0,
		statDirty = true,
		statConnections = {},
		leaderFolder = nil,
		plot = nil,
		marker = nil,
		goalText = "No data"
	}

	local Generations = {}
	local Connections = {}
	local ToggleObjects = {}
	local Remotes = {}
	local lastSent = {}
	local unloaded = false

	local function track(connection)
		table.insert(Connections, connection)
		return connection
	end

	local function notifyOnce(key, title, content)
		if State.notified[key] then
			return
		end
		State.notified[key] = true
		Gui:Notify({Title = title, Content = content, Duration = 4})
	end

	local function notifyThrottled(key, interval, title, content)
		local now = os.clock()
		if State.notifiedAt[key] and now - State.notifiedAt[key] < interval then
			return
		end
		State.notifiedAt[key] = now
		Gui:Notify({Title = title, Content = content, Duration = 3})
	end

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
			if not node then
				return nil
			end
		end
		return node
	end

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false, "missing"
		end
		local args = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end
			remote:FireServer(table.unpack(args, 1, args.n))
			return true
		end)
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if humanoid and rootPart and humanoid.Health > 0 then
			return character, humanoid, rootPart
		end
		return nil
	end

	local function send(name, ...)
		local schema = RemoteSchema[name]
		if not schema then
			return false
		end
		if schema.status == "unverified" then
			notifyOnce("unverified:" .. name, "Unverified", "Unverified: needs more data")
			return false
		end
		local remote = Remotes[name]
		if not remote then
			notifyOnce("missing:" .. name, "Missing Remote", name .. " was not found")
			return false
		end
		local now = os.clock()
		if lastSent[name] and now - lastSent[name] < schema.minInterval then
			return false
		end
		lastSent[name] = now
		local ok = fire(remote, ...)
		return ok
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value then
			return "nan"
		end
		if math.abs(value) == math.huge then
			return value > 0 and "inf" or "-inf"
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local text
		if value == math.floor(value) then
			text = string.format("%.0f", value)
		else
			text = string.format("%.2f", value)
		end
		local sign, whole, rest = string.match(text, "^(%-?)(%d+)(.*)$")
		local reversed = string.reverse(whole)
		reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
		whole = string.reverse(reversed)
		if string.sub(whole, 1, 1) == "," then
			whole = string.sub(whole, 2)
		end
		return sign .. whole .. rest
	end

	local function setLoop(name, isActive, intervalFn, fn)
		Generations[name] = (Generations[name] or 0) + 1
		local generation = Generations[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while Generations[name] == generation and not unloaded do
				pcall(fn)
				local wait = intervalFn()
				task.wait(wait + math.random() * 0.05)
			end
		end)
	end

	local function readNumber(instance, attribute)
		local value = instance and instance:GetAttribute(attribute)
		return type(value) == "number" and value or 0
	end

	local function getCash()
		return readNumber(LocalPlayer, GameData.Attr.cash)
	end

	local function getPlot()
		local cached = State.plot
		if cached and cached.Parent then
			return cached
		end
		local folder = Workspace:FindFirstChild(GameData.World.PLOTS_FOLDER)
		if not folder then
			return nil
		end
		for _, plot in ipairs(folder:GetChildren()) do
			if plot:GetAttribute(GameData.Attr.owner) == LocalPlayer.UserId then
				State.plot = plot
				return plot
			end
		end
		return nil
	end

	local function standPosition(instance)
		if not instance then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position + Vector3.new(0, instance.Size.Y / 2, 0)
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position
		end
		return nil
	end

	local function purchaseReady()
		return os.clock() - State.purchaseAt >= 0.3
	end

	local function markPurchase()
		State.purchaseAt = os.clock()
	end

	local function rarityOfUnit(unitType, rarityAttribute)
		if type(rarityAttribute) == "number" then
			return rarityAttribute
		end
		local unit = GameData.Units[unitType]
		return unit and unit.rarity or nil
	end

	local function isOverGround(plot, position)
		local ground = resolve(plot, "Ground")
		if not ground then
			return false
		end
		for _, part in ipairs(ground:GetChildren()) do
			if part:IsA("BasePart") then
				local relative = part.CFrame:PointToObjectSpace(position)
				if math.abs(relative.X) <= part.Size.X / 2 and math.abs(relative.Z) <= part.Size.Z / 2 then
					return true
				end
			end
		end
		return false
	end

	local CharacterController = {registrations = {}, original = {}}

	function CharacterController.apply()
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return
		end
		local speedValue = nil
		local anchorValue = false
		for _, properties in pairs(CharacterController.registrations) do
			if properties.WalkSpeed and (not speedValue or properties.WalkSpeed > speedValue) then
				speedValue = properties.WalkSpeed
			end
			if properties.Anchored then
				anchorValue = true
			end
		end
		local original = CharacterController.original
		if speedValue then
			if original.WalkSpeed == nil then
				original.WalkSpeed = humanoid.WalkSpeed
			end
			humanoid.WalkSpeed = speedValue
		elseif original.WalkSpeed ~= nil then
			humanoid.WalkSpeed = original.WalkSpeed
			original.WalkSpeed = nil
		end
		if anchorValue then
			if original.Anchored == nil then
				original.Anchored = rootPart.Anchored
			end
			rootPart.Anchored = true
		elseif original.Anchored ~= nil then
			rootPart.Anchored = original.Anchored
			original.Anchored = nil
		end
	end

	function CharacterController.set(owner, property, value)
		local entry = CharacterController.registrations[owner] or {}
		entry[property] = value
		CharacterController.registrations[owner] = entry
		CharacterController.apply()
	end

	function CharacterController.clear(owner)
		CharacterController.registrations[owner] = nil
		CharacterController.apply()
	end

	local Engine = {tween = nil}

	function Engine.cancelTween()
		local tween = Engine.tween
		Engine.tween = nil
		if tween then
			pcall(function()
				tween:Cancel()
				tween:Destroy()
			end)
		end
		CharacterController.clear("MovementEngine")
	end

	function Engine.tweenTo(target, ctx)
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		Engine.cancelTween()
		local distance = (rootPart.Position - target).Magnitude
		local duration = math.max(distance / math.max(humanoid.WalkSpeed, 1), 0.05)
		CharacterController.set("MovementEngine", "Anchored", true)
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(target) * rootPart.CFrame.Rotation})
		Engine.tween = tween
		local finished = false
		local finalState = nil
		local connection = tween.Completed:Connect(function(playbackState)
			finished = true
			finalState = playbackState
		end)
		tween:Play()
		local deadline = os.clock() + duration + 1
		while not finished do
			if unloaded or not getCharacter() or (ctx and ctx.stopped()) or os.clock() > deadline then
				break
			end
			task.wait(0.03)
		end
		connection:Disconnect()
		local success = finished and finalState == Enum.PlaybackState.Completed
		Engine.cancelTween()
		return success
	end

	function Engine.walkTo(target, within, ctx)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return false
		end
		local deadline = os.clock() + State.moveTimeout
		local function stopped()
			return unloaded or not getCharacter() or (ctx and ctx.stopped()) or os.clock() > deadline
		end
		local function arrived()
			local _, _, currentRoot = getCharacter()
			return currentRoot ~= nil and (currentRoot.Position - target).Magnitude <= within
		end
		local waypoints = nil
		if State.usePathfinding then
			local path = PathfindingService:CreatePath()
			local ok = pcall(function()
				path:ComputeAsync(rootPart.Position, target)
			end)
			if ok and path.Status == Enum.PathStatus.Success then
				waypoints = path:GetWaypoints()
			end
		end
		local finished = false
		local connection = humanoid.MoveToFinished:Connect(function()
			finished = true
		end)
		if waypoints then
			for _, waypoint in ipairs(waypoints) do
				if stopped() or arrived() then
					break
				end
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
				finished = false
				humanoid:MoveTo(waypoint.Position)
				local legEnd = os.clock() + 3
				local lastIssue = os.clock()
				while not finished and not stopped() and os.clock() < legEnd do
					if os.clock() - lastIssue >= 1.5 then
						humanoid:MoveTo(waypoint.Position)
						lastIssue = os.clock()
					end
					task.wait(0.05)
				end
			end
		else
			local lastIssue = 0
			while not stopped() and not arrived() do
				if finished or os.clock() - lastIssue >= 1.5 then
					finished = false
					humanoid:MoveTo(target)
					lastIssue = os.clock()
				end
				task.wait(0.05)
			end
		end
		connection:Disconnect()
		local result = arrived()
		local _, currentHumanoid, currentRoot = getCharacter()
		if currentHumanoid and currentRoot then
			currentHumanoid:MoveTo(currentRoot.Position)
		end
		return result
	end

	function Engine.settle(ctx)
		local deadline = os.clock() + 1
		while os.clock() < deadline do
			if unloaded or not getCharacter() or (ctx and ctx.stopped()) then
				return
			end
			task.wait(0.05)
		end
	end

	function Engine.moveTo(position, options)
		options = options or {}
		local ctx = options.ctx
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		local target = position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		local within = options.within or State.arrivalDistance
		local method = options.method or State.movementMethod
		if (rootPart.Position - target).Magnitude <= within then
			return true
		end
		if method == "Teleport" then
			rootPart.CFrame = CFrame.new(target) * rootPart.CFrame.Rotation
			rootPart.AssemblyLinearVelocity = Vector3.zero
			Engine.settle(ctx)
			return true
		end
		if method == "Tween" then
			local tweened = Engine.tweenTo(target, ctx)
			Engine.settle(ctx)
			return tweened
		end
		if Engine.walkTo(target, within, ctx) then
			return true
		end
		if unloaded or not getCharacter() or (ctx and ctx.stopped()) then
			return false
		end
		local fallback = Engine.tweenTo(target, ctx)
		Engine.settle(ctx)
		return fallback
	end

	local Scheduler = {queue = {}, running = nil, served = {}, counter = 0, origin = nil}

	function Scheduler.submit(job)
		job.id = job.owner .. ":" .. job.key
		job.finished = false
		if Scheduler.running and Scheduler.running.id == job.id then
			return nil
		end
		for index = #Scheduler.queue, 1, -1 do
			local queued = Scheduler.queue[index]
			if queued.id == job.id or (job.owner == "ManualClick" and queued.owner == "ManualClick") then
				if queued.id == job.id and job.owner ~= "ManualClick" then
					return nil
				end
				queued.finished = true
				table.remove(Scheduler.queue, index)
			end
		end
		table.insert(Scheduler.queue, job)
		local running = Scheduler.running
		if running and job.priority > running.priority and running.ctx then
			running.ctx.cancel()
		end
		return job
	end

	function Scheduler.removeOwner(owner)
		for index = #Scheduler.queue, 1, -1 do
			if Scheduler.queue[index].owner == owner then
				Scheduler.queue[index].finished = true
				table.remove(Scheduler.queue, index)
			end
		end
		local running = Scheduler.running
		if running and running.owner == owner and running.ctx then
			running.ctx.cancel()
		end
	end

	function Scheduler.clear()
		for _, queued in ipairs(Scheduler.queue) do
			queued.finished = true
		end
		Scheduler.queue = {}
		local running = Scheduler.running
		if running and running.ctx then
			running.ctx.cancel()
		end
	end

	function Scheduler.pick()
		local best = nil
		local bestIndex = nil
		for index, job in ipairs(Scheduler.queue) do
			if not best or job.priority > best.priority or (job.priority == best.priority and (Scheduler.served[job.owner] or 0) < (Scheduler.served[best.owner] or 0)) then
				best = job
				bestIndex = index
			end
		end
		if bestIndex then
			table.remove(Scheduler.queue, bestIndex)
		end
		return best
	end

	function Scheduler.makeContext(timeout)
		local ctx = {cancelled = false, deadline = os.clock() + timeout}
		function ctx.cancel()
			ctx.cancelled = true
		end
		function ctx.stopped()
			return ctx.cancelled or unloaded or os.clock() > ctx.deadline or getCharacter() == nil
		end
		return ctx
	end

	function Scheduler.restoreOrigin()
		local origin = Scheduler.origin
		Scheduler.origin = nil
		if origin and getCharacter() then
			Engine.moveTo(origin, {ctx = Scheduler.makeContext(15), within = State.arrivalDistance})
		end
	end

	function Scheduler.step()
		local job = Scheduler.pick()
		if not job then
			if Scheduler.origin then
				Scheduler.restoreOrigin()
			end
			return
		end
		if not Scheduler.origin then
			local _, humanoid, rootPart = getCharacter()
			if rootPart then
				Scheduler.origin = rootPart.Position - Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
			end
		end
		local ctx = Scheduler.makeContext(job.timeout or 25)
		job.ctx = ctx
		Scheduler.running = job
		pcall(job.run, ctx)
		Scheduler.running = nil
		job.finished = true
		Scheduler.counter = Scheduler.counter + 1
		Scheduler.served[job.owner] = Scheduler.counter
		if ctx.cancelled and not job.requeued and not unloaded and getCharacter() then
			job.requeued = true
			job.finished = false
			table.insert(Scheduler.queue, job)
		end
		if job.keepPosition then
			Scheduler.origin = nil
		end
	end

	local TutorialPriority = {}
	for index, step in ipairs(GameData.Tutorial.Steps) do
		TutorialPriority[step] = index * 10
	end
	local JobPriority = {
		SellLogs = TutorialPriority.sell,
		PickUpLogs = TutorialPriority.collect,
		PlaceUnit = TutorialPriority.place,
		UpgradeUnit = TutorialPriority.place - 5,
		BuySpot = TutorialPriority.buySpot,
		BuyRolled = TutorialPriority.buyUnit,
		Roll = TutorialPriority.roll,
		MoveToSelected = 500,
		ManualClick = 1000
	}

	local function submitJob(owner, key, run, keepPosition)
		return Scheduler.submit({owner = owner, key = key, priority = JobPriority[owner], run = run, keepPosition = keepPosition})
	end

	local function approach(instance, promptDistance, ctx)
		local position = standPosition(instance)
		local _, _, rootPart = getCharacter()
		if not position or not rootPart then
			return false
		end
		local limit = math.max(promptDistance - GameData.Inferred.ApproachMargin, 2)
		if (rootPart.Position - position).Magnitude <= limit then
			return true
		end
		return Engine.moveTo(position, {ctx = ctx, within = limit})
	end

	local function ensureBase(ctx, plot)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		if isOverGround(plot, rootPart.Position) then
			return true
		end
		send("Teleport", "Base")
		local deadline = os.clock() + 4
		while os.clock() < deadline and not ctx.stopped() do
			task.wait(0.2)
			local _, _, currentRoot = getCharacter()
			if currentRoot and isOverGround(plot, currentRoot.Position) then
				return true
			end
		end
		return false
	end

	local function getUnitTools()
		local tools = {}
		local containers = {LocalPlayer:FindFirstChildOfClass("Backpack"), LocalPlayer.Character}
		for _, container in ipairs(containers) do
			for _, child in ipairs(container and container:GetChildren() or {}) do
				if child:IsA("Tool") and child:GetAttribute(GameData.Attr.unitId) ~= nil and child:GetAttribute(GameData.Attr.stored) ~= true and child:GetAttribute(GameData.Attr.restored) ~= true then
					table.insert(tools, child)
				end
			end
		end
		return tools
	end

	local function toolScore(tool)
		local unitType = tool:GetAttribute(GameData.Attr.unitType)
		local rarity = rarityOfUnit(unitType, tool:GetAttribute(GameData.Attr.rarity)) or 0
		local unit = GameData.Units[unitType]
		return rarity, unit and unit.rollOdds or 0
	end

	local function getSpots(plot, requireActive)
		local spots = {}
		local sides = resolve(plot, "Sides")
		if not sides then
			return spots
		end
		local allowedSides = GameData.Tuning.STARTING_SIDES + readNumber(LocalPlayer, "Upgrade_expandPlot")
		for _, side in ipairs(sides:GetChildren()) do
			local sideIndex = side:GetAttribute(GameData.Attr.sideIndex)
			if side:IsA("Model") and type(sideIndex) == "number" and sideIndex <= allowedSides then
				for _, spot in ipairs(side:GetChildren()) do
					local spotIndex = spot:GetAttribute(GameData.Attr.spotIndex)
					if spot:IsA("BasePart") and type(spotIndex) == "number" then
						table.insert(spots, {side = side, part = spot, sideIndex = sideIndex, spotIndex = spotIndex, active = spot:GetAttribute(GameData.Attr.active) == true, occupied = spot:GetAttribute(GameData.Attr.occupant) ~= nil})
					end
				end
			end
		end
		table.sort(spots, function(a, b)
			if a.sideIndex ~= b.sideIndex then
				return a.sideIndex < b.sideIndex
			end
			return a.spotIndex < b.spotIndex
		end)
		return spots
	end

	local function waitUntil(ctx, seconds, condition)
		local deadline = os.clock() + seconds
		while os.clock() < deadline and not ctx.stopped() do
			if condition() then
				return true
			end
			task.wait(0.1)
		end
		return condition()
	end

	local Modules = {}

	Modules.AutoRoll = {interval = 1, remote = "Roll", tick = function()
		local plot = getPlot()
		if not plot or plot:GetAttribute(GameData.Attr.rolling) == true or plot:GetAttribute(GameData.Attr.autoRolling) == true then
			return
		end
		local machine = resolve(plot, "Base", "RollMachine", "Machine")
		if not machine then
			return
		end
		return submitJob("Roll", "machine", function(ctx)
			if not ensureBase(ctx, plot) or not approach(machine, GameData.World.PROMPT_DISTANCE.machine, ctx) then
				return
			end
			if plot:GetAttribute(GameData.Attr.rolling) == true then
				return
			end
			if send("Roll") then
				task.wait(0.5)
				waitUntil(ctx, GameData.Tuning.ROLL_SECONDS + 3, function()
					return plot:GetAttribute(GameData.Attr.rolling) ~= true
				end)
			end
		end)
	end}

	Modules.AutoPickUp = {interval = 1, remote = "PickUpLogs", tick = function()
		local plot = getPlot()
		if not plot or readNumber(plot, GameData.Attr.collectedLogs) <= 0 or plot:GetAttribute(GameData.Attr.autoCollectOn) == true then
			return
		end
		local pad = resolve(plot, "Base", "CollectArea", "Pad")
		if not pad then
			return
		end
		return submitJob("PickUpLogs", "pad", function(ctx)
			if not ensureBase(ctx, plot) or not approach(pad, GameData.World.PROMPT_DISTANCE.pad, ctx) then
				return
			end
			if readNumber(plot, GameData.Attr.collectedLogs) > 0 then
				send("PickUpLogs")
			end
		end)
	end}

	Modules.AutoSell = {interval = 1, remote = "SellLogs", tick = function()
		local plot = getPlot()
		if not plot or readNumber(LocalPlayer, GameData.Attr.carriedLogs) <= 0 and readNumber(plot, GameData.Attr.carriedLogs) <= 0 then
			return
		end
		local pad = resolve(plot, "Base", "SellPoint", "Pad")
		if not pad then
			return
		end
		return submitJob("SellLogs", "pad", function(ctx)
			if not ensureBase(ctx, plot) or not approach(pad, GameData.World.PROMPT_DISTANCE.pad, ctx) then
				return
			end
			send("SellLogs")
		end)
	end}

	Modules.AutoBuyRolled = {interval = 0.5, remote = "BuyRolled", tick = function()
		local plot = getPlot()
		local spotsFolder = plot and resolve(plot, "Base", "RollMachine", "RollSpots")
		if not spotsFolder or not purchaseReady() then
			return
		end
		local bestPart, bestRarity = nil, 0
		for _, part in ipairs(spotsFolder:GetChildren()) do
			local unitType = part:GetAttribute(GameData.Attr.unitType)
			local spotIndex = part:GetAttribute(GameData.Attr.spotIndex)
			local unit = type(unitType) == "string" and GameData.Units[unitType]
			if part:IsA("BasePart") and unit and type(spotIndex) == "number" and unit.rarity >= State.minRarityBuy then
				local tuning = GameData.getUnitTuning(unitType)
				if tuning and tuning.price <= getCash() and unit.rarity > bestRarity then
					bestPart, bestRarity = part, unit.rarity
				end
			end
		end
		if not bestPart then
			return
		end
		local spotIndex = bestPart:GetAttribute(GameData.Attr.spotIndex)
		return submitJob("BuyRolled", "spot" .. spotIndex, function(ctx)
			if not ensureBase(ctx, plot) or not approach(bestPart, GameData.World.PROMPT_DISTANCE.rollSpot, ctx) then
				return
			end
			local unitType = bestPart:GetAttribute(GameData.Attr.unitType)
			local tuning = type(unitType) == "string" and GameData.getUnitTuning(unitType)
			if tuning and tuning.price <= getCash() and purchaseReady() then
				markPurchase()
				send("BuyRolled", spotIndex)
			end
		end)
	end}

	Modules.AutoBuySpot = {interval = 1, remote = "BuySpot", tick = function()
		local plot = getPlot()
		if not plot or not purchaseReady() then
			return
		end
		if GameData.getSpotPrice(readNumber(plot, GameData.Attr.spotsBought)) > getCash() then
			return
		end
		local target = nil
		for _, spot in ipairs(getSpots(plot, false)) do
			if not spot.active then
				target = spot
				break
			end
		end
		if not target then
			return
		end
		return submitJob("BuySpot", target.side.Name .. target.spotIndex, function(ctx)
			if not ensureBase(ctx, plot) or not approach(target.part, GameData.World.CARD_REACH, ctx) then
				return
			end
			if target.part:GetAttribute(GameData.Attr.active) ~= true and GameData.getSpotPrice(readNumber(plot, GameData.Attr.spotsBought)) <= getCash() and purchaseReady() then
				markPurchase()
				send("BuySpot", target.side.Name, target.spotIndex)
			end
		end)
	end}

	Modules.AutoPlace = {interval = 1, remote = "PlaceUnit", tick = function()
		local plot = getPlot()
		if not plot then
			return
		end
		local target = nil
		for _, spot in ipairs(getSpots(plot, true)) do
			if spot.active and not spot.occupied then
				target = spot
				break
			end
		end
		if not target then
			return
		end
		local bestTool, bestRarity, bestOdds = nil, 0, 0
		for _, tool in ipairs(getUnitTools()) do
			local rarity, odds = toolScore(tool)
			if rarity >= State.minRarityPlace and (rarity > bestRarity or (rarity == bestRarity and odds > bestOdds)) then
				bestTool, bestRarity, bestOdds = tool, rarity, odds
			end
		end
		if not bestTool then
			return
		end
		local unitId = bestTool:GetAttribute(GameData.Attr.unitId)
		return submitJob("PlaceUnit", target.side.Name .. target.spotIndex, function(ctx)
			if not ensureBase(ctx, plot) or not approach(target.part, GameData.World.CARD_REACH, ctx) then
				return
			end
			if target.part:GetAttribute(GameData.Attr.occupant) ~= nil or not bestTool.Parent then
				return
			end
			local slots = {unitId}
			for slot = 2, GameData.Observed.HotbarSlots do
				slots[slot] = ""
			end
			send("SetHotbar", slots)
			task.wait(0.2)
			local _, humanoid = getCharacter()
			if humanoid then
				humanoid:EquipTool(bestTool)
			end
			if waitUntil(ctx, 2, function()
				return bestTool.Parent == LocalPlayer.Character
			end) then
				send("PlaceUnit", target.side.Name, target.spotIndex)
				task.wait(GameData.Tuning.PLACE_FLIGHT_SECONDS + 0.2)
			end
		end)
	end}

	Modules.AutoUpgradeUnits = {interval = 1, remote = "UpgradeUnit", tick = function()
		local plot = getPlot()
		local units = plot and resolve(plot, GameData.World.UNITS_FOLDER)
		if not units then
			return
		end
		local bestUnit, bestCost = nil, math.huge
		for _, unit in ipairs(units:GetChildren()) do
			local unitId = unit:GetAttribute(GameData.Attr.unitId)
			local unitType = unit:GetAttribute(GameData.Attr.unitType)
			local level = readNumber(unit, GameData.UnitAttributes.level)
			if type(unitId) == "string" and type(unitType) == "string" and level < GameData.Tuning.UNIT_MAX_LEVEL then
				local cost = GameData.getUnitUpgradePrice(unitType, level, unit:GetAttribute(GameData.UnitAttributes.giant))
				if cost <= getCash() and cost < bestCost then
					bestUnit, bestCost = unit, cost
				end
			end
		end
		if not bestUnit then
			return
		end
		local unitId = bestUnit:GetAttribute(GameData.Attr.unitId)
		return submitJob("UpgradeUnit", unitId, function(ctx)
			if not ensureBase(ctx, plot) or not approach(bestUnit, GameData.World.CARD_REACH, ctx) then
				return
			end
			send("UpgradeUnit", unitId)
		end)
	end}

	local function upgradeAvailable(id)
		local upgrade = GameData.Upgrades[id]
		local level = readNumber(LocalPlayer, "Upgrade_" .. id)
		if not upgrade or level >= upgrade.maxLevel then
			return false
		end
		if id == "autoRoll" then
			return readNumber(LocalPlayer, "Upgrade_rollSpots") >= GameData.Upgrades.rollSpots.maxLevel
		end
		if id == "autoSpeed" then
			return readNumber(LocalPlayer, "Upgrade_autoRoll") > 0
		end
		if id == "widenSides" then
			local plotSpots = GameData.Tuning.PLOT_SIDES * GameData.Tuning.SPOTS_PER_SIDE
			return readNumber(LocalPlayer, "Upgrade_expandPlot") >= GameData.Upgrades.expandPlot.maxLevel and readNumber(LocalPlayer, GameData.Attr.spotsOwned) >= plotSpots and 1 + readNumber(LocalPlayer, "Upgrade_tree") >= GameData.Tuning.WIDEN_FROM_TIER
		end
		return true
	end

	Modules.AutoBuyUpgrades = {interval = 1, remote = "BuyUpgrade", tick = function()
		if not purchaseReady() then
			return
		end
		local bestId, bestCost = nil, math.huge
		for id in pairs(State.upgradeSelection) do
			if upgradeAvailable(id) then
				local cost = GameData.getUpgradeCost(id, readNumber(LocalPlayer, "Upgrade_" .. id))
				if cost <= getCash() and cost < bestCost then
					bestId, bestCost = id, cost
				end
			end
		end
		if bestId then
			markPurchase()
			send("BuyUpgrade", bestId)
		end
	end}

	Modules.AutoBuyMutation = {interval = 1, remote = "BuyMutation", tick = function()
		if not purchaseReady() then
			return
		end
		for _, mutation in ipairs(GameData.Mutations) do
			if mutation.id == State.mutationChoice and not mutation.adminOnly then
				local owned = readNumber(LocalPlayer, string.format(GameData.MutationCountAttributePattern, mutation.id))
				if owned < State.mutationStock and mutation.price <= getCash() then
					markPurchase()
					send("BuyMutation", mutation.id)
				end
			end
		end
	end}

	Modules.AutoClaimDaily = {interval = 3, remote = "ClaimDailyReward", tick = function()
		if LocalPlayer:GetAttribute(GameData.Rewards.DAILY_READY_ATTRIBUTE) == true then
			send("ClaimDailyReward")
		end
	end}

	Modules.AutoClaimOnline = {interval = 3, remote = "ClaimOnlineReward", tick = function()
		local startedAt = LocalPlayer:GetAttribute(GameData.Rewards.ONLINE_START_ATTRIBUTE)
		if type(startedAt) ~= "number" then
			return
		end
		local seconds = math.max(0, Workspace:GetServerTimeNow() - startedAt)
		for index, reward in ipairs(GameData.Rewards.ONLINE_REWARDS) do
			if LocalPlayer:GetAttribute("OnlineClaimed_" .. index) ~= true and seconds >= reward.minutes * 60 then
				send("ClaimOnlineReward", index - 1)
				return
			end
		end
	end}

	Modules.AutoClaimLoyalty = {interval = 5, remote = "ClaimLoyalty", tick = function()
		local startedAt = LocalPlayer:GetAttribute(GameData.Loyalty.LOYALTY_START_ATTRIBUTE)
		local seconds = type(startedAt) == "number" and math.max(0, Workspace:GetServerTimeNow() - startedAt) or 0
		local friendSeconds = readNumber(LocalPlayer, GameData.Loyalty.LOYALTY_FRIEND_SECONDS_ATTRIBUTE)
		for _, reward in ipairs(GameData.Loyalty.Rewards) do
			local claimed = LocalPlayer:GetAttribute("LoyaltyClaimed_" .. reward.id) == true
			local ready = (reward.seconds and seconds >= reward.seconds) or (reward.friendSeconds and friendSeconds >= reward.friendSeconds)
			if not claimed and ready then
				send("ClaimLoyalty", reward.id)
				return
			end
		end
	end}

	Modules.AutoSpin = {interval = 5, remote = "SpinWheel", tick = function()
		if LocalPlayer:GetAttribute(GameData.Spin.SPIN_READY_ATTRIBUTE) == true then
			send("SpinWheel")
		end
	end}

	Modules.ServerAutoRoll = {interval = 2, remote = "StartAutoRoll", tick = function()
		local plot = getPlot()
		if not plot or plot:GetAttribute(GameData.Attr.autoRolling) == true then
			return
		end
		if readNumber(LocalPlayer, "Upgrade_autoRoll") <= 0 then
			notifyOnce("noAutoRoll", "Server Auto Roll", "Buy the Auto Roll upgrade first")
			return
		end
		local list = {}
		for index in pairs(State.autoRollRarities) do
			table.insert(list, index)
		end
		table.sort(list)
		if #list > 0 then
			send("StartAutoRoll", list, State.autoRollNewOnly)
		end
	end}

	local ChainSet = {AutoRoll = true, AutoPickUp = true, AutoSell = true, AutoBuyRolled = true, AutoBuySpot = true, AutoPlace = true}
	local MasterSet = {AutoBuyUpgrades = true, AutoClaimDaily = true, AutoClaimOnline = true, AutoClaimLoyalty = true}

	local function refreshLoop(name)
		local module = Modules[name]
		local active
		if ChainSet[name] then
			active = State.on[name] == true and not State.master
		else
			active = (State.on[name] == true) or (State.master and MasterSet[name] == true)
		end
		local minimum = RemoteSchema[module.remote].minInterval
		setLoop(name, active, function()
			local interval = math.max(State.delays[name] or module.interval, minimum)
			if State.master then
				interval = math.max(interval, 3)
			end
			return interval
		end, module.tick)
	end

	local function awaitJob(job, alive)
		local deadline = os.clock() + 60
		while not job.finished and alive() and os.clock() < deadline do
			task.wait(0.1)
		end
	end

	local function progressCycle()
		local generation = Generations.AutoProgress
		local function alive()
			return State.master and Generations.AutoProgress == generation and not unloaded
		end
		local function pause(seconds)
			local deadline = os.clock() + seconds
			while os.clock() < deadline and alive() do
				task.wait(0.1)
			end
		end
		local steps = {"AutoPickUp", "AutoSell", "AutoRoll", "AutoBuyRolled", "Place"}
		local acted = false
		for _, step in ipairs(steps) do
			if not alive() then
				return
			end
			local job
			if step == "Place" then
				job = Modules.AutoPlace.tick()
				if not job then
					job = Modules.AutoBuySpot.tick()
				end
			else
				job = Modules[step].tick()
			end
			if job then
				acted = true
				awaitJob(job, alive)
				pause(State.progressDelay)
			elseif step == "AutoBuyRolled" then
				break
			end
		end
		if not acted then
			pause(3)
		end
	end

	local function refreshAllLoops()
		for name in pairs(Modules) do
			refreshLoop(name)
		end
		setLoop("AutoProgress", State.master, function()
			return State.progressDelay
		end, progressCycle)
	end

	setLoop("MovementScheduler", true, function()
		return 0.1
	end, Scheduler.step)

	local function hideMarker()
		if State.marker then
			State.marker.Transparency = 1
		end
	end

	local function showMarker(position)
		if not State.showMarker then
			return
		end
		if not State.marker then
			local marker = Instance.new("Part")
			marker.Name = "DestinationMarker"
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(0, 150, 170)
			marker.Parent = Workspace
			State.marker = marker
		end
		State.marker.Position = position + Vector3.new(0, 1, 0)
		State.marker.Transparency = 0.2
	end

	local function submitMove(owner, position)
		local keep = owner == "ManualClick"
		submitJob(owner, "destination", function(ctx)
			showMarker(position)
			Engine.moveTo(position, {ctx = ctx, within = State.arrivalDistance})
			hideMarker()
		end, keep)
	end

	track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not State.clickDestination then
			return
		end
		local inputType = input.UserInputType
		if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local ray
		if inputType == Enum.UserInputType.MouseButton1 then
			local mouse = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
		else
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {LocalPlayer.Character or Instance.new("Folder")}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 5 or result.Position.Magnitude > 100000 then
			notifyThrottled("noDestination", 4, "Click Destination", "No valid destination")
			return
		end
		submitMove("ManualClick", result.Position)
	end))

	local MovementTargets = {
		["Collect Pad"] = {"Base", "CollectArea", "Pad"},
		["Sell Pad"] = {"Base", "SellPoint", "Pad"},
		["Roll Machine"] = {"Base", "RollMachine", "Machine"},
		["Auto Lever"] = {"Base", "RollMachine", "AutoLever", "Pad"},
		["Fuse Machine"] = {"Base", "FuseMachine", "Pad"},
		["Mailbox"] = {"Base", "Mailbox", "Pad"},
		["Plot Spawn"] = {"Base", "Spawn"},
		["Hub Shop Pad"] = GameData.HubPaths.ShopPad,
		["Hub Loyalty Pad"] = GameData.HubPaths.LoyaltyPad,
		["Hub Arcade Pad"] = GameData.HubPaths.ArcadePad,
		["Hub Daily Spin Pad"] = GameData.HubPaths.DailySpinPad,
		["Hub Spawn"] = GameData.HubPaths.HubSpawn
	}
	local MovementTargetNames = {"Collect Pad", "Sell Pad", "Roll Machine", "Auto Lever", "Fuse Machine", "Mailbox", "Plot Spawn", "Hub Shop Pad", "Hub Loyalty Pad", "Hub Arcade Pad", "Hub Daily Spin Pad", "Hub Spawn"}

	local function resolveMovementTarget()
		local path = MovementTargets[State.movementTarget]
		if not path then
			return nil
		end
		local root = path[1] == "Base" and getPlot() or Workspace
		return resolve(root, table.unpack(path))
	end

	local function sortedLines(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.name .. ": " .. entry.value)
		end
		return #lines > 0 and table.concat(lines, "\n") or "No data"
	end

	local function displayValue(value)
		local valueType = type(value)
		if valueType == "number" then
			return formatNumber(value)
		end
		if valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local StatisticsParagraphs = {}

	local function rebuildStatistics()
		local leaderEntries = {}
		local folder = State.leaderFolder
		if folder and folder.Parent then
			for _, child in ipairs(folder:GetChildren()) do
				local value = child:IsA("ValueBase") and child.Value or child.ClassName
				table.insert(leaderEntries, {name = child.Name, value = displayValue(value)})
			end
		end
		local attributeEntries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeEntries, {name = name, value = displayValue(value)})
		end
		if StatisticsParagraphs.leaderstats then
			StatisticsParagraphs.leaderstats:SetContent(sortedLines(leaderEntries))
		end
		if StatisticsParagraphs.attributes then
			StatisticsParagraphs.attributes:SetContent(sortedLines(attributeEntries))
		end
	end

	local function hookStat(child)
		if child:IsA("ValueBase") then
			table.insert(State.statConnections, child.Changed:Connect(function()
				State.statDirty = true
			end))
		end
	end

	local function rebuildStatListeners(folder)
		for _, connection in ipairs(State.statConnections) do
			connection:Disconnect()
		end
		State.statConnections = {}
		State.leaderFolder = folder
		State.statDirty = true
		if not folder then
			return
		end
		table.insert(State.statConnections, folder.ChildAdded:Connect(function(child)
			hookStat(child)
			State.statDirty = true
		end))
		table.insert(State.statConnections, folder.ChildRemoved:Connect(function()
			State.statDirty = true
		end))
		for _, child in ipairs(folder:GetChildren()) do
			hookStat(child)
		end
	end

	track(LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" and child ~= State.leaderFolder then
			rebuildStatListeners(child)
		end
	end))
	track(LocalPlayer.AttributeChanged:Connect(function()
		State.statDirty = true
	end))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and folder ~= State.leaderFolder then
			rebuildStatListeners(folder)
		end
	end)

	local function computeNextGoal()
		local cash = getCash()
		local bestLabel, bestCost = nil, math.huge
		local plot = getPlot()
		if plot then
			for _, spot in ipairs(getSpots(plot, false)) do
				if not spot.active then
					bestLabel = "Buy Spot " .. spot.side.Name .. " #" .. spot.spotIndex
					bestCost = GameData.getSpotPrice(readNumber(plot, GameData.Attr.spotsBought))
					break
				end
			end
		end
		for _, id in ipairs(GameData.UpgradeIds) do
			if upgradeAvailable(id) then
				local level = readNumber(LocalPlayer, "Upgrade_" .. id)
				local cost = GameData.getUpgradeCost(id, level)
				if cost < bestCost then
					bestLabel = GameData.Upgrades[id].label .. " (Level " .. level .. ")"
					bestCost = cost
				end
			end
		end
		if not bestLabel then
			return "No data"
		end
		return string.format("Next: %s\nCost: %s\nCash: %s\nRemaining: %s", bestLabel, formatNumber(bestCost), formatNumber(cash), formatNumber(math.max(bestCost - cash, 0)))
	end

	local ProgressParagraphs = {}

	setLoop("StatisticsRefresh", true, function()
		return 0.75
	end, function()
		if State.statDirty then
			State.statDirty = false
			rebuildStatistics()
		end
	end)

	setLoop("ProgressRefresh", true, function()
		return 1
	end, function()
		State.goalText = computeNextGoal()
		if ProgressParagraphs.goal then
			ProgressParagraphs.goal:SetContent(State.goalText)
		end
	end)

	track(LocalPlayer.CharacterAdded:Connect(function()
		CharacterController.original = {}
		task.wait(0.5)
		CharacterController.apply()
	end))

	track(LocalPlayer.Idled:Connect(function()
		if State.antiAfk then
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))

	local remoteFolder = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 5)
	local foundCount, missingNames = 0, {}
	for name in pairs(RemoteSchema) do
		local remote = remoteFolder and remoteFolder:FindFirstChild(name)
		if remote then
			Remotes[name] = remote
			foundCount = foundCount + 1
		else
			table.insert(missingNames, name)
		end
	end
	table.sort(missingNames)
	local shownMissing = {}
	for index = 1, math.min(3, #missingNames) do
		shownMissing[index] = missingNames[index]
	end
	Gui:Notify({Title = "Remote Check", Content = string.format("Found %d, missing %d%s", foundCount, #missingNames, #shownMissing > 0 and (": " .. table.concat(shownMissing, ", ")) or ""), Duration = 5})

	local Icons = {main = 4483362458}

	local function syncDropdown(dropdown)
		dropdown:Set(dropdown.State())
	end

	local function addToggle(tab, label, description, flag, key, onChange)
		local object = tab:CreateToggle({
			Name = label,
			Description = description,
			Flag = "LJ_" .. flag,
			CurrentValue = false,
			Callback = function(state)
				State.on[key] = state
				if Modules[key] then
					refreshLoop(key)
				end
				if onChange then
					onChange(state)
				end
			end
		})
		ToggleObjects[key] = object
		return object
	end

	local function addDelay(tab, label, description, key, defaultValue, maximum)
		tab:CreateSlider({
			Name = label,
			Description = description,
			Range = {0.1, maximum or 10},
			Increment = 0.1,
			CurrentValue = defaultValue,
			Suffix = "s",
			Flag = "LJ_Delay" .. key,
			Callback = function(value)
				State.delays[key] = value
				if Modules[key] and (State.on[key] or State.master) then
					refreshLoop(key)
				end
			end
		})
	end

	local function addRarityDropdown(tab, flag, stateKey, description)
		local dropdown = tab:CreateDropdown({
			Name = "Minimum Rarity",
			Description = description,
			Options = GameData.RarityOrder,
			CurrentOption = GameData.RarityOrder[1],
			MultipleOptions = false,
			Flag = "LJ_" .. flag,
			Callback = function(option)
				State[stateKey] = table.find(GameData.RarityOrder, option) or 1
			end
		})
		syncDropdown(dropdown)
	end

	local Tabs = {}

	Tabs.Statistics = Window:CreateTab("Statistics", Icons.main)
	do
		local _, _, _, leaderController = Tabs.Statistics:CreateParagraph({Title = "Leaderstats", Content = "No data"})
		local _, _, _, attributeController = Tabs.Statistics:CreateParagraph({Title = "Player Attributes", Content = "No data"})
		StatisticsParagraphs.leaderstats = leaderController
		StatisticsParagraphs.attributes = attributeController
		State.statDirty = true
	end

	Tabs.AutoFarm = Window:CreateTab("Auto Farm", Icons.main)
	do
		local tab = Tabs.AutoFarm
		tab:CreateSection({Name = "Log Loop", Description = "Roll, collect and sell"})
		addToggle(tab, "Auto Roll", "Walks to your roll machine and rolls (movement job)", "AutoRoll", "AutoRoll")
		addDelay(tab, "Roll Check Delay", "Seconds between roll checks", "AutoRoll", 1)
		addToggle(tab, "Auto Pick Up Logs", "Collects logs from the collect pad (movement job)", "AutoPickUp", "AutoPickUp")
		addDelay(tab, "Pick Up Check Delay", "Seconds between pick up checks", "AutoPickUp", 1)
		addToggle(tab, "Auto Sell Logs", "Sells carried logs at the sell pad (movement job)", "AutoSell", "AutoSell")
		addDelay(tab, "Sell Check Delay", "Seconds between sell checks", "AutoSell", 1)
		tab:CreateSection({Name = "Rolled Units", Description = "Buy rolled units by rarity"})
		addToggle(tab, "Auto Buy Rolled", "Buys affordable rolled units at or above the minimum rarity (movement job)", "AutoBuyRolled", "AutoBuyRolled")
		addRarityDropdown(tab, "MinRarityBuy", "minRarityBuy", "Rolled units below this rarity are skipped before buying")
		addDelay(tab, "Buy Rolled Delay", "Seconds between rolled unit checks", "AutoBuyRolled", 0.5)
		tab:CreateSection({Name = "Server Auto Roll", Description = "Uses the game's auto roll lever upgrade"})
		addToggle(tab, "Server Auto Roll", "Starts the game's own auto roll with the selected rarities (needs Auto Roll upgrade)", "ServerAutoRoll", "ServerAutoRoll", function(state)
			if not state then
				send("StopAutoRoll")
			end
		end)
		local rollDropdown = tab:CreateDropdown({
			Name = "Auto Roll Rarities",
			Description = "Rarities the game's auto roll keeps",
			Options = GameData.RarityOrder,
			CurrentOption = GameData.RarityOrder[1],
			MultipleOptions = true,
			Flag = "LJ_AutoRollRarities",
			Callback = function(selection)
				local indices = {}
				for name in pairs(selection) do
					local index = table.find(GameData.RarityOrder, name)
					if index then
						indices[index] = true
					end
				end
				State.autoRollRarities = indices
			end
		})
		syncDropdown(rollDropdown)
		tab:CreateToggle({
			Name = "New Units Only",
			Description = "Auto roll only keeps units you do not own yet",
			Flag = "LJ_AutoRollNewOnly",
			CurrentValue = false,
			Callback = function(state)
				State.autoRollNewOnly = state
			end
		})
	end

	Tabs.Units = Window:CreateTab("Units", Icons.main)
	do
		local tab = Tabs.Units
		tab:CreateSection({Name = "Placement", Description = "Spots and units"})
		addToggle(tab, "Auto Buy Spots", "Buys the next unlocked spot when affordable (movement job)", "AutoBuySpot", "AutoBuySpot")
		addDelay(tab, "Buy Spot Delay", "Seconds between spot checks", "AutoBuySpot", 1)
		addToggle(tab, "Auto Place Best Units", "Equips the best owned unit and places it on a free spot (movement job)", "AutoPlace", "AutoPlace")
		addRarityDropdown(tab, "MinRarityPlace", "minRarityPlace", "Owned units below this rarity are never placed")
		addDelay(tab, "Place Delay", "Seconds between placement checks", "AutoPlace", 1)
		tab:CreateSection({Name = "Upgrades", Description = "Placed unit levels"})
		addToggle(tab, "Auto Upgrade Units", "Upgrades the cheapest placed unit below the maximum level (movement job)", "AutoUpgradeUnits", "AutoUpgradeUnits")
		addDelay(tab, "Upgrade Unit Delay", "Seconds between unit upgrade checks", "AutoUpgradeUnits", 1)
		tab:CreateSection({Name = "Inventory", Description = "Game side equip"})
		tab:CreateToggle({
			Name = "Auto Equip Best",
			Description = "Switches the game's own auto equip best setting",
			Flag = "LJ_AutoEquipBest",
			CurrentValue = false,
			Callback = function(state)
				send("SetAutoEquip", state)
			end
		})
	end

	Tabs.Shop = Window:CreateTab("Upgrades and Shop", Icons.main)
	do
		local tab = Tabs.Shop
		tab:CreateSection({Name = "Board Upgrades", Description = "Cash upgrades"})
		addToggle(tab, "Auto Buy Upgrades", "Buys the cheapest affordable selected upgrade", "AutoBuyUpgrades", "AutoBuyUpgrades")
		local upgradeDropdown = tab:CreateDropdown({
			Name = "Upgrades To Buy",
			Description = "Upgrade ids the loop may buy",
			Options = GameData.UpgradeIds,
			CurrentOption = GameData.UpgradeIds[1],
			MultipleOptions = true,
			Flag = "LJ_UpgradeSelection",
			Callback = function(selection)
				State.upgradeSelection = selection
			end
		})
		if next(upgradeDropdown.State()) == nil then
			upgradeDropdown:Set({expandPlot = true, rollLuck = true, rollSpots = true, tree = true, crewDps = true, crewSpeed = true, crewCapacity = true})
		else
			syncDropdown(upgradeDropdown)
		end
		addDelay(tab, "Upgrade Delay", "Seconds between upgrade purchases", "AutoBuyUpgrades", 1)
		tab:CreateSection({Name = "Mutations", Description = "Buy mutation stock"})
		local mutationNames = {}
		for _, mutation in ipairs(GameData.Mutations) do
			if not mutation.adminOnly then
				table.insert(mutationNames, mutation.id)
			end
		end
		local mutationDropdown = tab:CreateDropdown({
			Name = "Mutation",
			Description = "Mutation to keep in stock",
			Options = mutationNames,
			CurrentOption = mutationNames[1],
			MultipleOptions = false,
			Flag = "LJ_MutationChoice",
			Callback = function(option)
				State.mutationChoice = option
			end
		})
		syncDropdown(mutationDropdown)
		tab:CreateSlider({
			Name = "Mutation Stock",
			Description = "Stop buying when you own this many",
			Range = {1, 50},
			Increment = 1,
			CurrentValue = 1,
			Flag = "LJ_MutationStock",
			Callback = function(value)
				State.mutationStock = value
			end
		})
		addToggle(tab, "Auto Buy Mutation", "Buys the selected mutation up to the stock limit", "AutoBuyMutation", "AutoBuyMutation")
	end

	Tabs.Rewards = Window:CreateTab("Rewards", Icons.main)
	do
		local tab = Tabs.Rewards
		tab:CreateSection({Name = "Claims", Description = "Time based rewards"})
		addToggle(tab, "Auto Claim Daily", "Claims the daily reward when the game marks it ready", "AutoClaimDaily", "AutoClaimDaily")
		addToggle(tab, "Auto Claim Online", "Claims online rewards once their minutes have passed", "AutoClaimOnline", "AutoClaimOnline")
		addToggle(tab, "Auto Claim Loyalty", "Claims loyalty rewards whose time requirement is met", "AutoClaimLoyalty", "AutoClaimLoyalty")
	end

	Tabs.Progress = Window:CreateTab("Progress", Icons.main)
	do
		local tab = Tabs.Progress
		tab:CreateSection({Name = "Master", Description = "Follows the game order"})
		ToggleObjects.Master = tab:CreateToggle({
			Name = "Auto Progress",
			Description = "Cycle: pick up logs, sell, roll, buy result if affordable, place best, repeat. Chain toggles pause while this is on",
			Flag = "LJ_AutoProgress",
			CurrentValue = false,
			Callback = function(state)
				State.master = state
				refreshAllLoops()
			end
		})
		tab:CreateSlider({
			Name = "Progress Step Delay",
			Description = "Seconds to wait between Auto Progress steps",
			Range = {0.5, 10},
			Increment = 0.5,
			CurrentValue = 1.5,
			Suffix = "s",
			Flag = "LJ_ProgressDelay",
			Callback = function(value)
				State.progressDelay = value
			end
		})
		local _, _, _, goalController = tab:CreateParagraph({Title = "Next Goal", Content = "No data"})
		ProgressParagraphs.goal = goalController
	end

	Tabs.Teleport = Window:CreateTab("Teleport", Icons.main)
	do
		local tab = Tabs.Teleport
		tab:CreateSection({Name = "Movement", Description = "How the character moves"})
		local methodDropdown = tab:CreateDropdown({
			Name = "Movement Method",
			Description = "Used by every movement job. Tween uses your current walk speed. Teleport and Tween wait 1 second after each move",
			Options = {"Teleport", "Tween", "Click To Move"},
			CurrentOption = "Click To Move",
			MultipleOptions = false,
			Flag = "LJ_MovementMethod",
			Callback = function(option)
				State.movementMethod = option
			end
		})
		syncDropdown(methodDropdown)
		tab:CreateToggle({
			Name = "Click Destination",
			Description = "The next click or tap sets a destination",
			Flag = "LJ_ClickDestination",
			CurrentValue = false,
			Callback = function(state)
				State.clickDestination = state
				if not state then
					Scheduler.removeOwner("ManualClick")
					hideMarker()
				end
			end
		})
		tab:CreateToggle({
			Name = "Show Destination Marker",
			Description = "Shows a marker at the destination",
			Flag = "LJ_ShowMarker",
			CurrentValue = true,
			Callback = function(state)
				State.showMarker = state
				if not state then
					hideMarker()
				end
			end
		})
		tab:CreateToggle({
			Name = "Use Pathfinding",
			Description = "Click To Move follows pathfinding waypoints",
			Flag = "LJ_UsePathfinding",
			CurrentValue = false,
			Callback = function(state)
				State.usePathfinding = state
			end
		})
		tab:CreateSlider({
			Name = "Arrival Distance",
			Description = "Studs from the destination that count as arrived",
			Range = {2, 20},
			Increment = 1,
			CurrentValue = 4,
			Flag = "LJ_ArrivalDistance",
			Callback = function(value)
				State.arrivalDistance = value
			end
		})
		tab:CreateSlider({
			Name = "Move Timeout",
			Description = "Seconds before Click To Move falls back to Tween",
			Range = {3, 30},
			Increment = 1,
			CurrentValue = 10,
			Flag = "LJ_MoveTimeout",
			Callback = function(value)
				State.moveTimeout = value
			end
		})
		tab:CreateSection({Name = "Targets", Description = "Verified map locations"})
		local targetDropdown = tab:CreateDropdown({
			Name = "Movement Target",
			Description = "Location used by Move To Selected",
			Options = MovementTargetNames,
			CurrentOption = "Collect Pad",
			MultipleOptions = false,
			Flag = "LJ_MovementTarget",
			Callback = function(option)
				State.movementTarget = option
			end
		})
		syncDropdown(targetDropdown)
		tab:CreateButton({
			Name = "Move To Selected",
			Description = "Moves to the selected target with the selected method",
			Interact = "Move",
			Callback = function()
				local target = resolveMovementTarget()
				local position = standPosition(target)
				if not position then
					notifyThrottled("noTarget", 3, "Move", "Target not found")
					return
				end
				submitMove("MoveToSelected", position)
			end
		})
		tab:CreateButton({
			Name = "Cancel Movement",
			Description = "Cancels the manual click and manual move jobs",
			Interact = "Cancel",
			Callback = function()
				Scheduler.removeOwner("ManualClick")
				Scheduler.removeOwner("MoveToSelected")
				hideMarker()
			end
		})
		tab:CreateSection({Name = "Game Teleport", Description = "Uses the game's Teleport remote"})
		tab:CreateButton({
			Name = "Teleport To Hub",
			Description = "Fires the game's Teleport remote for the hub",
			Interact = "Hub",
			Callback = function()
				send("Teleport", "Hub")
			end
		})
		tab:CreateButton({
			Name = "Teleport To Base",
			Description = "Fires the game's Teleport remote for your base",
			Interact = "Base",
			Callback = function()
				send("Teleport", "Base")
			end
		})
	end

	Tabs.Utils = Window:CreateTab("Utils", Icons.main)
	do
		local tab = Tabs.Utils
		tab:CreateSection({Name = "Utility", Description = "Safety and character"})
		tab:CreateToggle({
			Name = "Anti AFK",
			Description = "Prevents the idle kick",
			Flag = "LJ_AntiAfk",
			CurrentValue = false,
			Callback = function(state)
				State.antiAfk = state
			end
		})
		tab:CreateSlider({
			Name = "Walk Speed",
			Description = "Value used by the Walk Speed toggle",
			Range = {16, 120},
			Increment = 1,
			CurrentValue = GameData.Tuning.PLAYER_WALK_SPEED,
			Flag = "LJ_WalkSpeed",
			Callback = function(value)
				State.walkSpeed = value
				if State.on.WalkSpeed then
					CharacterController.set("WalkSpeed", "WalkSpeed", value)
				end
			end
		})
		addToggle(tab, "Walk Speed Override", "Applies the Walk Speed value through the character controller", "WalkSpeedOverride", "WalkSpeed", function(state)
			if state then
				CharacterController.set("WalkSpeed", "WalkSpeed", State.walkSpeed)
			else
				CharacterController.clear("WalkSpeed")
			end
		end)
		tab:CreateButton({
			Name = "Stop All Automation",
			Description = "Turns every automation off and clears queued movement",
			Interact = "Stop",
			Callback = function()
				for _, object in pairs(ToggleObjects) do
					object.Set(false)
				end
				State.master = false
				for name in pairs(Generations) do
					if Modules[name] then
						Generations[name] = Generations[name] + 1
					end
				end
				Scheduler.clear()
				Engine.cancelTween()
				CharacterController.registrations = {}
				CharacterController.apply()
				hideMarker()
			end
		})
	end

	Tabs.Experimental = Window:CreateTab("Experimental", Icons.main)
	do
		local tab = Tabs.Experimental
		tab:CreateSection({Name = "Warning", Description = "Server checks for these are not in the files"})
		addToggle(tab, "Auto Spin", "May be rejected: spin pad distance is not verified", "AutoSpin", "AutoSpin")
		tab:CreateButton({
			Name = "Apply Mutation To Strongest Unit",
			Description = "Uses one owned mutation on your best unit. Cannot be undone",
			Interact = "Apply",
			Callback = function()
				local bestTool, bestRarity, bestOdds = nil, 0, 0
				for _, tool in ipairs(getUnitTools()) do
					local rarity, odds = toolScore(tool)
					if tool:GetAttribute(GameData.UnitAttributes.mutation) == nil and (rarity > bestRarity or (rarity == bestRarity and odds > bestOdds)) then
						bestTool, bestRarity, bestOdds = tool, rarity, odds
					end
				end
				local owned = readNumber(LocalPlayer, string.format(GameData.MutationCountAttributePattern, State.mutationChoice))
				if not bestTool or owned <= 0 then
					notifyThrottled("noMutationTarget", 3, "Mutation", "No unit or no stock for " .. State.mutationChoice)
					return
				end
				Gui:ConfirmationAction({
					Title = "Apply Mutation",
					Message = "Apply " .. State.mutationChoice .. " to " .. tostring(bestTool:GetAttribute(GameData.Attr.unitType)) .. "?",
					ConfirmText = "Apply",
					CancelText = "Cancel",
					OnConfirm = function()
						send("ApplyMutation", bestTool:GetAttribute(GameData.Attr.unitId), State.mutationChoice)
					end
				})
			end
		})
		tab:CreateButton({
			Name = "Gather Map Pickups",
			Description = "Unverified: pickup ids are not in the files",
			Interact = "Gather",
			Callback = function()
				send("GatherMapPickup", "Cash", 0)
			end
		})
		tab:CreateButton({
			Name = "Fuse Units",
			Description = "Unverified: fuse argument is not in the files",
			Interact = "Fuse",
			Callback = function()
				send("FuseUnits", "")
			end
		})
	end

	refreshAllLoops()

	local function unload()
		unloaded = true
		for name in pairs(Generations) do
			Generations[name] = Generations[name] + 1
		end
		Scheduler.clear()
		Engine.cancelTween()
		CharacterController.registrations = {}
		CharacterController.apply()
		for _, connection in ipairs(Connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		for _, connection in ipairs(State.statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		State.statConnections = {}
		if State.marker then
			State.marker:Destroy()
			State.marker = nil
		end
	end

	return {Tabs = Tabs, Unload = unload}
end

return Framework