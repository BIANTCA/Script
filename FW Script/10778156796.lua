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

local Handle = {
	Tabs = {},
	Tab = nil,
	Unload = function() end
}

local Cleanups = {}
local unloaded = false
local guardKey = "RakeThrowFrameworkUnload"

local function onCleanup(callback)
	table.insert(Cleanups, callback)
end

local function track(connection)
	onCleanup(function()
		pcall(function()
			connection:Disconnect()
		end)
	end)
	return connection
end

local function runCleanups()
	for index = #Cleanups, 1, -1 do
		pcall(Cleanups[index])
	end
	table.clear(Cleanups)
end

local function guardEnvironment()
	local environment = nil
	if typeof(getgenv) == "function" then
		local ok, result = pcall(getgenv)
		if ok and type(result) == "table" then
			environment = result
		end
	end
	if not environment then
		environment = _G
	end
	return environment
end

local function releasePreviousRun()
	local environment = guardEnvironment()
	local previous = environment[guardKey]
	if type(previous) == "function" then
		pcall(previous)
	end
	environment[guardKey] = nil
end

local function unload()
	if unloaded then
		return
	end
	unloaded = true
	runCleanups()
	pcall(function()
		local environment = guardEnvironment()
		if environment[guardKey] == Handle.Unload then
			environment[guardKey] = nil
		end
	end)
end

Handle.Unload = unload
pcall(releasePreviousRun)
pcall(function()
	guardEnvironment()[guardKey] = unload
end)

local FarmState = {
	flags = {
		AutoProgress = false,
		AutoThrow = false,
		MaxPower = true,
		TeleportToZone = true,
		AutoTrain = false,
		AutoGymUpgrade = false,
		AutoPenTier = false,
		AutoRake = false,
		AutoSkill = false,
		AutoPlaceBest = false,
		AutoSell = false,
		AutoClaim = false,
		AntiAfk = false,
		ClickDestination = false,
		ShowMarker = true,
		UsePathfinding = true
	},
	selections = {
		MovementMethod = "Click To Move",
		MinRarity = "Common",
		Destination = "Throw Zone",
		Code = ""
	},
	numbers = {
		ThrowInterval = 1,
		ManualPower = 1,
		RevealDelay = 10.5,
		FlightMargin = 1,
		TrainSeconds = 30,
		TweenMultiplier = 1,
		ArrivalDistance = 4,
		MoveTimeout = 15
	},
	AnimSkip = {
		autoSkip = false,
		otherThrows = false,
		otherAnimals = false,
		shake = false,
		flashes = false,
		weather = false,
		rumble = false
	},
	status = {
		throw = "Idle",
		train = "Idle",
		gym = "Idle",
		economy = "Idle",
		animation = "Idle",
		movement = "Idle"
	},
	current = "Idle"
}

local runtime = {
	throwCount = 0,
	throwFailures = 0,
	throwPausedUntil = 0,
	lastThrowEnd = 0,
	trainCapped = 0,
	lastGymTry = 0,
	statsDirty = true,
	notified = {}
}

local generations = {}
local Live = {}
local GameData = {}
GameData.Inferred = {}
GameData.Gym = {
	TICK_SECONDS = 1,
	MIN_GAIN_SECONDS = 0.25,
	START_COOLDOWN = 0.5,
	START_HOLD_SECONDS = 0.2,
	LEVEL_XP_BASE = 32.5,
	LEVEL_ZONE_COST = 6.5,
	LEVEL_PACE = {0.15, 0.08, 0.3, 0.36, 0.42, 0.5, 0.22, 0.35, 0.23, 0.22, 0.22, 0.22, 0.22, 0.22},
	BOOST_OFFER_MIN_SECONDS = 6,
	BOOST_OFFER_MAX_SECONDS = 10,
	BOOST_SECONDS = 1.5,
	BOOST_CHAIN_DELAY = 0.6,
	BOOST_CHAIN_CHANCES = {0.35, 0.3, 0.25, 0.2, 0.15},
	BOOST_WINDOW_SECONDS = 3,
	BOOST_CLAIM_GRACE = 0.4,
	LIFT_ANIMATION_ID = "rbxassetid://119813205681115",
	ANIMATION_ID = "rbxassetid://136591037476498",
	TIERS = {
		{name = "Twig", price = 0, strengthPerTick = 2},
		{name = "Garden", price = 30, strengthPerTick = 4},
		{name = "Pinecone", price = 6500, strengthPerTick = 8},
		{name = "Antler", price = 25000, strengthPerTick = 16},
		{name = "Acacia", price = 700000, strengthPerTick = 32},
		{name = "Bone", price = 11000000, strengthPerTick = 64},
		{name = "Bamboo", price = 140000000, strengthPerTick = 128},
		{name = "Jade", price = 950000000, strengthPerTick = 256},
		{name = "Obsidian", price = 11000000000, strengthPerTick = 512},
		{name = "Magma", price = 200000000000, strengthPerTick = 1024},
		{name = "Icicle", price = 1700000000000, strengthPerTick = 2048},
		{name = "Glacier", price = 16000000000000, strengthPerTick = 4096},
		{name = "Boomerang", price = 250000000000000, strengthPerTick = 8192},
		{name = "Opal", price = 5500000000000000, strengthPerTick = 16384},
		{name = "Fern", price = 1.6e+16, strengthPerTick = 32768},
		{name = "Amber", price = 3.5e+17, strengthPerTick = 65536},
		{name = "Chain", price = 3.5e+18, strengthPerTick = 131072},
		{name = "Soulfire", price = 5e+19, strengthPerTick = 262144},
		{name = "Coral", price = 4.5e+20, strengthPerTick = 524288},
		{name = "Trident", price = 7.5e+21, strengthPerTick = 1048576},
		{name = "Cloud", price = 6e+22, strengthPerTick = 2097152},
		{name = "Tempest", price = 1.1e+24, strengthPerTick = 4194304},
	},
}
GameData.Zones = {
	LIST = {
		{name = "Meadow"},
		{name = "Spruce Forest"},
		{name = "Savanna"},
		{name = "Lost Jungle"},
		{name = "Volcano"},
		{name = "Frozen Peaks"},
		{name = "Outback"},
		{name = "Primeval Swamp"},
		{name = "Underworld"},
		{name = "Abyss"},
		{name = "Sky Realm"},
	},
}
GameData.Pens = {
	SIGN_BUY_REACH = 45,
	PEN_TIERS = {
		{name = "Spruce Forest", price = 8000, capacity = 12},
		{name = "Savanna", price = 2500000, capacity = 14},
		{name = "Lost Jungle", price = 600000000, capacity = 16},
		{name = "Volcano", price = 60000000000, capacity = 18},
		{name = "Frozen Peaks", price = 6500000000000, capacity = 20},
		{name = "Underworld", price = 2e+19, capacity = 22},
		{name = "Meadow", price = 0, capacity = 10},
	},
}
GameData.Rakes = {
	BRIDGE_REACH = 0.07,
	RAKES = {
		{name = "Twig Rake", zone = 1, reach = 0.07, luck = 1, price = 0},
		{name = "Garden Rake", zone = 1, reach = 0.6, luck = 1.05, price = 150},
		{name = "Pinecone Rake", zone = 2, reach = 0.33, luck = 1.1, price = 6500},
		{name = "Antler Rake", zone = 2, reach = 0.6, luck = 1.2, price = 45000},
		{name = "Acacia Rake", zone = 3, reach = 0.33, luck = 1.3, price = 1000000},
		{name = "Bone Rake", zone = 3, reach = 0.6, luck = 1.4, price = 17000000},
		{name = "Bamboo Rake", zone = 4, reach = 0.2, luck = 1.5, price = 140000000},
		{name = "Vine Rake", zone = 4, reach = 0.33, luck = 1.6, price = 250000000},
		{name = "Jade Rake", zone = 4, reach = 0.6, luck = 1.75, price = 1500000000},
		{name = "Fossil Rake", zone = 5, reach = 0.2, luck = 1.9, price = 17000000000},
		{name = "Obsidian Rake", zone = 5, reach = 0.33, luck = 2.05, price = 45000000000},
		{name = "Magma Rake", zone = 5, reach = 0.6, luck = 2.25, price = 250000000000},
		{name = "Icicle Rake", zone = 6, reach = 0.33, luck = 2.45, price = 1900000000000},
		{name = "Glacier Rake", zone = 6, reach = 0.6, luck = 2.7, price = 30000000000000},
		{name = "Boomerang Rake", zone = 7, reach = 0.33, luck = 2.95, price = 300000000000000},
		{name = "Opal Rake", zone = 7, reach = 0.6, luck = 3.25, price = 6500000000000000},
		{name = "Fern Rake", zone = 8, reach = 0.33, luck = 3.55, price = 1.9e+16},
		{name = "Amber Rake", zone = 8, reach = 0.6, luck = 3.9, price = 4.2e+17},
		{name = "Chain Rake", zone = 9, reach = 0.33, luck = 4.3, price = 9e+18},
		{name = "Soulfire Rake", zone = 9, reach = 0.6, luck = 4.7, price = 1.2e+20},
		{name = "Coral Rake", zone = 10, reach = 0.33, luck = 5.15, price = 1.5e+21},
		{name = "Trident Rake", zone = 10, reach = 0.6, luck = 5.6, price = 1.9e+22},
		{name = "Cloud Rake", zone = 11, reach = 0.33, luck = 6.1, price = 2.5e+23},
		{name = "Tempest Rake", zone = 11, reach = 0.6, luck = 6.6, price = 3e+24},
	},
}
GameData.Skills = {
	ROOT_ID = "Seedling",
	SKILLS = {
		{ id = "Training I", requires = "Seedling", effect = "TrainingSpeed", amount = 0.1, price = 75 },
		{ id = "Training II", requires = "Training I", effect = "TrainingSpeed", amount = 0.1, price = 6500 },
		{ id = "Training III", requires = "Training II", effect = "TrainingSpeed", amount = 0.1, price = 1000000 },
		{ id = "Training IV", requires = "Training III", effect = "TrainingSpeed", amount = 0.1, price = 140000000 },
		{ id = "Training V", requires = "Training IV", effect = "TrainingSpeed", amount = 0.1, price = 25000000000 },
		{ id = "Training VI", requires = "Training V", effect = "TrainingSpeed", amount = 0.1, price = 4000000000000 },
		{ id = "Training VII", requires = "Training VI", effect = "TrainingSpeed", amount = 0.1, price = 450000000000000 },
		{ id = "Training VIII", requires = "Training VII", effect = "TrainingSpeed", amount = 0.1, price = 4e+16 },
		{ id = "Training IX", requires = "Training VIII", effect = "TrainingSpeed", amount = 0.1, price = 1.5e+21 },
		{ id = "Training X", requires = "Training IX", effect = "TrainingSpeed", amount = 0.1, price = 1.5e+23 },
		{ id = "Power Throw I", requires = "Seedling", effect = "MeterBonus", amount = 0.1, price = 1500 },
		{ id = "Power Throw II", requires = "Power Throw I", effect = "MeterBonus", amount = 0.1, price = 45000 },
		{ id = "Power Throw III", requires = "Power Throw II", effect = "MeterBonus", amount = 0.1, price = 11000000 },
		{ id = "Power Throw IV", requires = "Power Throw III", effect = "MeterBonus", amount = 0.1, price = 1000000000 },
		{ id = "Power Throw V", requires = "Power Throw IV", effect = "MeterBonus", amount = 0.1, price = 200000000000 },
		{ id = "Power Throw VI", requires = "Power Throw V", effect = "MeterBonus", amount = 0.1, price = 35000000000000 },
		{ id = "Power Throw VII", requires = "Power Throw VI", effect = "MeterBonus", amount = 0.1, price = 800000000000000 },
		{ id = "Power Throw VIII", requires = "Power Throw VII", effect = "MeterBonus", amount = 0.1, price = 1.5e+17 },
		{ id = "Power Throw IX", requires = "Power Throw VIII", effect = "MeterBonus", amount = 0.1, price = 5e+21 },
		{ id = "Power Throw X", requires = "Power Throw IX", effect = "MeterBonus", amount = 0.1, price = 5e+23 },
		{ id = "Lucky Clover I", requires = "Seedling", effect = "Luck", amount = 0.05, price = 700 },
		{ id = "Lucky Clover II", requires = "Lucky Clover I", effect = "Luck", amount = 0.05, price = 45000 },
		{ id = "Lucky Clover III", requires = "Lucky Clover II", effect = "Luck", amount = 0.05, price = 8500000 },
		{ id = "Lucky Clover IV", requires = "Lucky Clover III", effect = "Luck", amount = 0.05, price = 650000000 },
		{ id = "Lucky Clover V", requires = "Lucky Clover IV", effect = "Luck", amount = 0.05, price = 200000000000 },
		{ id = "Lucky Clover VI", requires = "Lucky Clover V", effect = "Luck", amount = 0.05, price = 13000000000000 },
		{ id = "Lucky Clover VII", requires = "Lucky Clover VI", effect = "Luck", amount = 0.05, price = 1400000000000000 },
		{ id = "Lucky Clover VIII", requires = "Lucky Clover VII", effect = "Luck", amount = 0.05, price = 3.8e+17 },
		{ id = "Lucky Clover IX", requires = "Lucky Clover VIII", effect = "Luck", amount = 0.05, price = 1e+22 },
		{ id = "Lucky Clover X", requires = "Lucky Clover IX", effect = "Luck", amount = 0.05, price = 1e+24 },
		{ id = "Good Feed I", requires = "Seedling", effect = "Income", amount = 0.1, price = 300 },
		{ id = "Good Feed II", requires = "Good Feed I", effect = "Income", amount = 0.1, price = 8000 },
		{ id = "Good Feed III", requires = "Good Feed II", effect = "Income", amount = 0.1, price = 1000000 },
		{ id = "Good Feed IV", requires = "Good Feed III", effect = "Income", amount = 0.1, price = 140000000 },
		{ id = "Good Feed V", requires = "Good Feed IV", effect = "Income", amount = 0.1, price = 30000000000 },
		{ id = "Good Feed VI", requires = "Good Feed V", effect = "Income", amount = 0.1, price = 4500000000000 },
		{ id = "Good Feed VII", requires = "Good Feed VI", effect = "Income", amount = 0.1, price = 600000000000000 },
		{ id = "Good Feed VIII", requires = "Good Feed VII", effect = "Income", amount = 0.1, price = 6.5e+16 },
		{ id = "Good Feed IX", requires = "Good Feed VIII", effect = "Income", amount = 0.1, price = 2.5e+21 },
		{ id = "Good Feed X", requires = "Good Feed IX", effect = "Income", amount = 0.1, price = 2.5e+23 },
		{ id = "Haul I", requires = "Power Throw II", effect = "RakeCapacity", amount = 1, price = 45000 },
		{ id = "Haul II", requires = "Haul I", effect = "RakeCapacity", amount = 1, price = 11000000 },
		{ id = "Haul III", requires = "Haul II", effect = "RakeCapacity", amount = 1, price = 1300000000 },
		{ id = "Haul IV", requires = "Haul III", effect = "RakeCapacity", amount = 1, price = 300000000000 },
		{ id = "Haul V", requires = "Haul IV", effect = "RakeCapacity", amount = 1, price = 65000000000000 },
		{ id = "Haul VI", requires = "Haul V", effect = "RakeCapacity", amount = 1, price = 2500000000000000 },
		{ id = "Wide I", requires = "Power Throw II", effect = "RakeWidth", amount = 1, price = 100000 },
		{ id = "Wide II", requires = "Wide I", effect = "RakeWidth", amount = 1, price = 2500000 },
		{ id = "Wide III", requires = "Wide II", effect = "RakeWidth", amount = 1, price = 750000000 },
		{ id = "Wide IV", requires = "Wide III", effect = "RakeWidth", amount = 1, price = 200000000000 },
		{ id = "Wide V", requires = "Wide IV", effect = "RakeWidth", amount = 1, price = 20000000000000 },
		{ id = "Wide VI", requires = "Wide V", effect = "RakeWidth", amount = 1, price = 3300000000000000 },
		{ id = "Grip I", requires = "Wide II", effect = "RakeGrip", amount = 0.25, price = 17000000 },
		{ id = "Grip II", requires = "Grip I", effect = "RakeGrip", amount = 0.25, price = 4000000000 },
		{ id = "Grip III", requires = "Grip II", effect = "RakeGrip", amount = 0.25, price = 70000000000000 },
		{ id = "Grip IV", requires = "Grip III", effect = "RakeGrip", amount = 0.25, price = 4300000000000000 },
		{ id = "Quick Pull I", requires = "Wide II", effect = "SteerSpeed", amount = 0.12, price = 40000000 },
		{ id = "Quick Pull II", requires = "Quick Pull I", effect = "SteerSpeed", amount = 0.12, price = 500000000000 },
		{ id = "Quick Pull III", requires = "Quick Pull II", effect = "SteerSpeed", amount = 0.12, price = 75000000000000 },
		{ id = "Quick Pull IV", requires = "Quick Pull III", effect = "SteerSpeed", amount = 0.12, price = 7500000000000000 },
		{ id = "Clover Field I", requires = "Lucky Clover I", effect = "CloverRate", amount = 1, price = 8000 },
		{ id = "Clover Field II", requires = "Clover Field I", effect = "CloverRate", amount = 1, price = 2500000 },
		{ id = "Clover Field III", requires = "Clover Field II", effect = "CloverRate", amount = 1, price = 350000000 },
		{ id = "Clover Field IV", requires = "Clover Field III", effect = "CloverRate", amount = 1, price = 60000000000 },
		{ id = "Clover Field V", requires = "Clover Field IV", effect = "CloverRate", amount = 1, price = 12000000000000 },
		{ id = "Clover Trio I", requires = "Clover Field II", effect = "CloverTriple", amount = 1, price = 17000000 },
		{ id = "Clover Trio II", requires = "Clover Trio I", effect = "CloverTriple", amount = 1, price = 4000000000 },
		{ id = "Clover Trio III", requires = "Clover Trio II", effect = "CloverTriple", amount = 1, price = 500000000000 },
		{ id = "Twin I", requires = "Lucky Clover II", effect = "EggSplit", amount = 0.03, price = 100000 },
		{ id = "Twin II", requires = "Twin I", effect = "EggSplit", amount = 0.03, price = 17000000 },
		{ id = "Twin III", requires = "Twin II", effect = "EggSplit", amount = 0.03, price = 4000000000 },
		{ id = "Twin IV", requires = "Twin III", effect = "EggSplit", amount = 0.03, price = 300000000000 },
		{ id = "Twin V", requires = "Twin IV", effect = "EggSplit", amount = 0.03, price = 65000000000000 },
		{ id = "Twin VI", requires = "Twin V", effect = "EggSplit", amount = 0.03, price = 5700000000000000 },
		{ id = "Twin VII", requires = "Twin VI", effect = "EggSplit", amount = 0.03, price = 9e+17 },
		{ id = "Second Wind I", requires = "Training II", effect = "BoostSeconds", amount = 0.25, price = 25000 },
		{ id = "Second Wind II", requires = "Second Wind I", effect = "BoostSeconds", amount = 0.25, price = 140000 },
		{ id = "Hot Streak I", requires = "Training IV", effect = "ChainChance", amount = 0.03, price = 1600000000 },
		{ id = "Hot Streak II", requires = "Hot Streak I", effect = "ChainChance", amount = 0.03, price = 4000000000 },
		{ id = "Deep Roots I", requires = "Lucky Clover II", effect = "DepthLuck", amount = 0.1, price = 45000 },
		{ id = "Deep Roots II", requires = "Deep Roots I", effect = "DepthLuck", amount = 0.1, price = 140000 },
		{ id = "Keen Eye I", requires = "Lucky Clover III", effect = "Aim", amount = 0.02, price = 17000000 },
		{ id = "Keen Eye II", requires = "Keen Eye I", effect = "Aim", amount = 0.02, price = 30000000 },
		{ id = "Second Look I", requires = "Lucky Clover V", effect = "SecondRoll", amount = 0.05, price = 450000000000 },
		{ id = "Second Look II", requires = "Second Look I", effect = "SecondRoll", amount = 0.05, price = 650000000000 },
		{ id = "Haggler I", requires = "Good Feed IV", effect = "SellPrice", amount = 0.1, price = 140000000 },
		{ id = "Hot Streak III", requires = "Hot Streak II", effect = "ChainChance", amount = 0.03, price = 1900000000000000 },
		{ id = "Keen Eye III", requires = "Keen Eye II", effect = "Aim", amount = 0.02, price = 1e+16 },
		{ id = "Haggler II", requires = "Haggler I", effect = "SellPrice", amount = 0.1, price = 4000000000 },
		{ id = "Haggler III", requires = "Haggler II", effect = "SellPrice", amount = 0.1, price = 1000000000000000 },
		{ id = "Hot Streak IV", requires = "Hot Streak III", effect = "ChainChance", amount = 0.03, price = 6e+17 },
		{ id = "Storm Chaser I", requires = "Lucky Clover VI", effect = "WeatherChance", amount = 0.1, price = 2.4e+17 },
		{ id = "Big Backpack I", requires = "Good Feed VI", effect = "BackpackSpace", amount = 25, price = 1e+17 },
	},
}
GameData.Release = {
	ENABLED = true,
	FIRST_ZONE = 10,
	FIRST_GYM_TIER = "Coral",
	SKILLS = {"Training IX", "Training X", "Good Feed IX", "Good Feed X", "Power Throw IX", "Power Throw X", "Lucky Clover IX", "Lucky Clover X"},
}
GameData.Creatures = {
	WORLD_COUNT = 1,
	SELL_SECONDS = 20,
	BACKPACK_CAPACITY = 250,
	INDEX_ZONE_INCOME = {0.02, 0.02, 0.02, 0.03, 0.03, 0.03, 0.05, 0.05, 0.05, 0.05, 0.05},
	INCOME_TICK_SECONDS = 1,
	ROLL_FALLOFF = 1.7,
	ROLL_ODDS_FLOOR = 0.25,
	ROLL_MISSING_FLOOR = 0.05,
	REPEAT_PENALTIES = {200, 2.5},
	ROLL_DEPTH_PULL = 0.6,
	LUCK_RUNGS_PER_DOUBLING = 1,
	PASSED_ZONE_DEPTH = 0.5,
	EXTRA_EGG_LUCK = 0.5,
	RARITIES = {
		{name = "Common", odds = 2},
		{name = "Uncommon", odds = 6},
		{name = "Rare", odds = 20},
		{name = "Epic", odds = 75},
		{name = "Legendary", odds = 300},
		{name = "Mythic", odds = 1500},
	},
	CREATURES = {
		{kind = "Bunny", rarity = "Common", zone = 1, income = 1},
		{kind = "Chicken", rarity = "Common", zone = 1, income = 2},
		{kind = "Muscovy Duck", rarity = "Common", zone = 1, income = 3},
		{kind = "Goat", rarity = "Uncommon", zone = 1, income = 4},
		{kind = "Turtle", rarity = "Uncommon", zone = 1, income = 5},
		{kind = "Cow", rarity = "Rare", zone = 1, income = 8},
		{kind = "Pony", rarity = "Rare", zone = 1, income = 12},
		{kind = "Bull", rarity = "Epic", zone = 1, income = 15},
		{kind = "Horse", rarity = "Legendary", zone = 1, income = 18},
		{kind = "Unicorn", rarity = "Mythic", zone = 1, income = 25},
		{kind = "Snail", rarity = "Common", zone = 2, income = 40},
		{kind = "Frog", rarity = "Common", zone = 2, income = 80},
		{kind = "Bat", rarity = "Common", zone = 2, income = 120},
		{kind = "Owl", rarity = "Uncommon", zone = 2, income = 160},
		{kind = "Badger", rarity = "Uncommon", zone = 2, income = 200},
		{kind = "Tanuki", rarity = "Rare", zone = 2, income = 320},
		{kind = "Wolf", rarity = "Epic", zone = 2, income = 480},
		{kind = "Bear", rarity = "Legendary", zone = 2, income = 720},
		{kind = "Fenrir", rarity = "Mythic", zone = 2, income = 1000},
		{kind = "Jackal", rarity = "Common", zone = 3, income = 1500},
		{kind = "Aardvark", rarity = "Common", zone = 3, income = 3000},
		{kind = "Ostrich", rarity = "Common", zone = 3, income = 4500},
		{kind = "Zebra", rarity = "Uncommon", zone = 3, income = 6000},
		{kind = "Hyena", rarity = "Uncommon", zone = 3, income = 7500},
		{kind = "Giraffee", rarity = "Rare", zone = 3, income = 12000},
		{kind = "Crocodile", rarity = "Rare", zone = 3, income = 18000},
		{kind = "Elephant", rarity = "Epic", zone = 3, income = 22500},
		{kind = "Lion", rarity = "Legendary", zone = 3, income = 27000},
		{kind = "SPHINX", rarity = "Mythic", zone = 3, income = 37500},
		{kind = "Parrot", rarity = "Common", zone = 4, income = 60000},
		{kind = "Lizard", rarity = "Common", zone = 4, income = 120000},
		{kind = "Capybara", rarity = "Common", zone = 4, income = 180000},
		{kind = "Anteater", rarity = "Uncommon", zone = 4, income = 240000},
		{kind = "Binturong", rarity = "Uncommon", zone = 4, income = 300000},
		{kind = "Fossa", rarity = "Rare", zone = 4, income = 480000},
		{kind = "Cobra", rarity = "Rare", zone = 4, income = 720000},
		{kind = "Gorilla", rarity = "Epic", zone = 4, income = 900000},
		{kind = "Tiger", rarity = "Legendary", zone = 4, income = 1080000},
		{kind = "Shadow Panther", rarity = "Mythic", zone = 4, income = 1500000},
		{kind = "MICRORAPTOR", rarity = "Common", zone = 5, income = 2500000},
		{kind = "DIMETRODON", rarity = "Common", zone = 5, income = 5000000},
		{kind = "Gallimimus", rarity = "Common", zone = 5, income = 7500000},
		{kind = "Velicoraptor", rarity = "Uncommon", zone = 5, income = 10000000},
		{kind = "PTERODACTYL", rarity = "Uncommon", zone = 5, income = 12500000},
		{kind = "STEGOSAURUS", rarity = "Rare", zone = 5, income = 20000000},
		{kind = "Ankylosaurus", rarity = "Rare", zone = 5, income = 30000000},
		{kind = "Triceratops", rarity = "Epic", zone = 5, income = 37500000},
		{kind = "T-Rex", rarity = "Legendary", zone = 5, income = 45000000},
		{kind = "CLASSICDRAGON", rarity = "Mythic", zone = 5, income = 62500000},
		{kind = "Albatross", rarity = "Common", zone = 6, income = 100000000},
		{kind = "Llama", rarity = "Common", zone = 6, income = 200000000},
		{kind = "Yak", rarity = "Common", zone = 6, income = 300000000},
		{kind = "Aurora Fox", rarity = "Uncommon", zone = 6, income = 400000000},
		{kind = "Blizzard Owl", rarity = "Uncommon", zone = 6, income = 500000000},
		{kind = "Polar Bear", rarity = "Rare", zone = 6, income = 800000000},
		{kind = "SABER_TOOTHED_TIGER", rarity = "Rare", zone = 6, income = 1200000000},
		{kind = "Mamoth", rarity = "Epic", zone = 6, income = 1500000000},
		{kind = "Cryo Yeti King", rarity = "Legendary", zone = 6, income = 1800000000},
		{kind = "Glacier Wyrm", rarity = "Mythic", zone = 6, income = 2500000000},
		{kind = "Quokka", rarity = "Common", zone = 7, income = 4000000000},
		{kind = "Kookaburra", rarity = "Common", zone = 7, income = 8000000000},
		{kind = "Koala", rarity = "Common", zone = 7, income = 12000000000},
		{kind = "Emu", rarity = "Uncommon", zone = 7, income = 16000000000},
		{kind = "Snake", rarity = "Uncommon", zone = 7, income = 20000000000},
		{kind = "Dingo", rarity = "Rare", zone = 7, income = 32000000000},
		{kind = "Cassowary", rarity = "Epic", zone = 7, income = 48000000000},
		{kind = "Kangaroo", rarity = "Legendary", zone = 7, income = 72000000000},
		{kind = "Bunyip", rarity = "Mythic", zone = 7, income = 100000000000},
		{kind = "PREHISTORIC_MOTH", rarity = "Common", zone = 8, income = 160000000000},
		{kind = "PREHISTORIC_DRAGONFLY", rarity = "Common", zone = 8, income = 320000000000},
		{kind = "YI_QI", rarity = "Common", zone = 8, income = 480000000000},
		{kind = "ARCHAEOPTERYX", rarity = "Uncommon", zone = 8, income = 640000000000},
		{kind = "ARGENTAVIS", rarity = "Uncommon", zone = 8, income = 800000000000},
		{kind = "PTERANODON", rarity = "Rare", zone = 8, income = 1280000000000},
		{kind = "AZHDARCHID", rarity = "Rare", zone = 8, income = 1920000000000},
		{kind = "QUETZALCOATLUS", rarity = "Epic", zone = 8, income = 2400000000000},
		{kind = "Brachiosaurus", rarity = "Legendary", zone = 8, income = 2880000000000},
		{kind = "Spinosaurus", rarity = "Mythic", zone = 8, income = 4000000000000},
		{kind = "WINGED_IMP", rarity = "Common", zone = 9, income = 6400000000000},
		{kind = "GARGOYLE_BAT", rarity = "Common", zone = 9, income = 12800000000000},
		{kind = "COCKATRICE", rarity = "Common", zone = 9, income = 19200000000000},
		{kind = "Chupacabra", rarity = "Uncommon", zone = 9, income = 25600000000000},
		{kind = "MINOTAUR", rarity = "Uncommon", zone = 9, income = 32000000000000},
		{kind = "Lindworm", rarity = "Rare", zone = 9, income = 51200000000000},
		{kind = "MANTICORE", rarity = "Rare", zone = 9, income = 76800000000000},
		{kind = "CHIMERA", rarity = "Epic", zone = 9, income = 96000000000000},
		{kind = "CERBERUS", rarity = "Legendary", zone = 9, income = 115200000000000},
		{kind = "HYDRA", rarity = "Mythic", zone = 9, income = 160000000000000},
		{kind = "Crab", rarity = "Common", zone = 10, income = 256000000000000},
		{kind = "Seahorse", rarity = "Common", zone = 10, income = 512000000000000},
		{kind = "Pufferfish", rarity = "Common", zone = 10, income = 768000000000000},
		{kind = "Jellyfish", rarity = "Uncommon", zone = 10, income = 1024000000000000},
		{kind = "Stingray", rarity = "Uncommon", zone = 10, income = 1280000000000000},
		{kind = "Swordfish", rarity = "Rare", zone = 10, income = 2048000000000000},
		{kind = "Goblin Shark", rarity = "Rare", zone = 10, income = 3072000000000000},
		{kind = "Whale", rarity = "Epic", zone = 10, income = 3840000000000000},
		{kind = "MEGALODON", rarity = "Legendary", zone = 10, income = 4608000000000000},
		{kind = "KRAKEN", rarity = "Mythic", zone = 10, income = 6400000000000000},
		{kind = "Pigeon", rarity = "Common", zone = 11, income = 1.024e+16},
		{kind = "Secretary Bird", rarity = "Common", zone = 11, income = 2.048e+16},
		{kind = "Shoebill", rarity = "Common", zone = 11, income = 3.072e+16},
		{kind = "HARPY", rarity = "Uncommon", zone = 11, income = 4.096e+16},
		{kind = "STYMPHALIAN_BIRD", rarity = "Uncommon", zone = 11, income = 5.12e+16},
		{kind = "GRIFFIN", rarity = "Rare", zone = 11, income = 8.192e+16},
		{kind = "PEGASUS", rarity = "Rare", zone = 11, income = 1.2288e+17},
		{kind = "ROC", rarity = "Epic", zone = 11, income = 1.536e+17},
		{kind = "THUNDERBIRD", rarity = "Legendary", zone = 11, income = 1.8432e+17},
		{kind = "FIRE_PHOENIX", rarity = "Mythic", zone = 11, income = 2.56e+17},
		{kind = "Moss Golem", rarity = "Common", zone = 1, income = 1, held = true},
		{kind = "Vine Ent", rarity = "Common", zone = 1, income = 1, held = true},
		{kind = "Bloom Mantis", rarity = "Uncommon", zone = 1, income = 3, held = true},
		{kind = "Magma Crab", rarity = "Common", zone = 1, income = 1, held = true},
		{kind = "Pyro Salamander", rarity = "Uncommon", zone = 1, income = 3, held = true},
		{kind = "Geo Tortoise", rarity = "Uncommon", zone = 1, income = 3, held = true},
		{kind = "Quarry Golem", rarity = "Uncommon", zone = 1, income = 3, held = true},
		{kind = "Sand Sphinx", rarity = "Rare", zone = 1, income = 10, held = true},
		{kind = "Prismatic Beetle", rarity = "Rare", zone = 1, income = 10, held = true},
		{kind = "Plague Rat King", rarity = "Uncommon", zone = 2, income = 3.9, held = true},
		{kind = "Eclipse Bat", rarity = "Rare", zone = 2, income = 13, held = true},
		{kind = "Rift Hound", percent = 1.25, rarity = "Mythic", zone = 2, income = 13, held = true},
		{kind = "Thorn Basilisk", rarity = "Rare", zone = 2, income = 13, held = true},
		{kind = "Ember Drake", rarity = "Epic", zone = 2, income = 52, held = true},
		{kind = "Lava Imp Lord", rarity = "Epic", zone = 2, income = 52, held = true},
		{kind = "Radiant Stag", rarity = "Legendary", zone = 3, income = 240, held = true},
		{kind = "Frost Mammoth", percent = 1.5, rarity = "Mythic", zone = 3, income = 64, held = true},
		{kind = "Inferno Lion", rarity = "Epic", zone = 3, income = 64, held = true},
		{kind = "Aero Griffon", percent = 2, rarity = "Mythic", zone = 3, income = 64, held = true},
		{kind = "Neon Specter", rarity = "Legendary", zone = 3, income = 240, held = true},
		{kind = "Echo Wraith", rarity = "Epic", zone = 4, income = 76, held = true},
		{kind = "Ruin Guardian", rarity = "Legendary", zone = 4, income = 285, held = true},
		{kind = "Obsidian Golem", rarity = "Legendary", zone = 4, income = 285, held = true},
		{kind = "Amethyst Colossus", rarity = "Legendary", zone = 4, income = 285, held = true},
		{kind = "Crystal Wyvern", rarity = "Mythic", zone = 4, income = 1140, held = true},
		{kind = "Celestial Stag", rarity = "Legendary", zone = 4, income = 285, held = true},
		{kind = "Thunder Roc", percent = 3, rarity = "Mythic", zone = 4, income = 285, held = true},
		{kind = "Lunar Alpha", rarity = "Mythic", zone = 4, income = 1140, held = true},
		{kind = "Storm Serpent", percent = 5, rarity = "Mythic", zone = 5, income = 330, held = true},
		{kind = "Titan Scorpion", rarity = "Mythic", zone = 5, income = 1320, held = true},
		{kind = "Bone Titan", rarity = "Legendary", zone = 5, income = 330, held = true},
		{kind = "Toxic Hydra", rarity = "Mythic", zone = 5, income = 1320, held = true},
		{kind = "Verdant Winglord", rarity = "Mythic", zone = 5, income = 1320, held = true},
		{kind = "Magma Behemoth", rarity = "Mythic", zone = 5, income = 1320, held = true},
		{kind = "Solar Phoenix", percent = 10, rarity = "Mythic", zone = 5, income = 1320, held = true},
		{kind = "Royal Pegasus", percent = 2, rarity = "Mythic", zone = 3, income = 64, held = true},
		{kind = "Holly Basilisk", percent = 1.5, rarity = "Mythic", zone = 2, income = 13, held = true},
		{kind = "Gingerbread Titan", percent = 2.5, rarity = "Mythic", zone = 3, income = 64, held = true},
		{kind = "Tinsel Wyvern", percent = 4, rarity = "Mythic", zone = 4, income = 285, held = true},
		{kind = "Yule Chimera", percent = 12, rarity = "Mythic", zone = 5, income = 330, held = true},
		{kind = "Gingerbread Leviathan", percent = 20, rarity = "Mythic", zone = 9, income = 5e+19, held = true},
		{kind = "Necro Dragon", rarity = "Mythic", zone = 6, income = 1500, held = true},
		{kind = "Void Reaper", rarity = "Mythic", zone = 6, income = 1500, held = true},
		{kind = "Chaos Chimera", rarity = "Mythic", zone = 6, income = 1500, held = true},
		{kind = "Omega Behemoth", rarity = "Mythic", zone = 6, income = 1500, held = true},
	},
}
GameData.RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"}
GameData.Mutations = {
	MUTATIONS = {
		{name = "Gold", chance = 0.13, multiplier = 1.5},
		{name = "Diamond", chance = 0.04, multiplier = 3},
		{name = "Emerald", chance = 0.02, multiplier = 5},
		{name = "Ruby", chance = 0.01, multiplier = 10},
		{name = "Rainbow", chance = 0.005, multiplier = 20},
	},
	SIZES = {
		{name = "Chunky", chance = 0.15, multiplier = 2.1, scale = 1.4},
		{name = "Hefty", chance = 0.035, multiplier = 4.3, scale = 1.8},
		{name = "Jumbo", chance = 0.0097, multiplier = 8.9, scale = 2.2},
		{name = "Whopping", chance = 0.0031, multiplier = 18.5, scale = 2.7},
		{name = "Mammoth", chance = 0.0012, multiplier = 38.4, scale = 3.2},
		{name = "Towering", chance = 0.0005, multiplier = 79.8, scale = 3.8},
		{name = "Behemoth", chance = 0.0002, multiplier = 165.5, scale = 4.4},
		{name = "Goliath", chance = 8e-05, multiplier = 343.3, scale = 5},
		{name = "Leviathan", chance = 5e-05, multiplier = 712.3, scale = 6},
	},
}
GameData.Daily = {
	DAY_SECONDS = 86400,
	RESTRICTED_MINUTES_PER_THROW = 10,
	REWARDS = {
		{kind = "Animal", mutation = "Gold"},
		{kind = "Egg", egg = "Glacier"},
		{kind = "Animal", mutation = "Gold"},
		{kind = "LuckyThrows", amount = 2},
		{kind = "Egg", egg = "Glacier"},
		{kind = "LuckyThrows", amount = 3},
		{kind = "Egg", egg = "Rainbow"},
	},
	ANIMAL_RARITIES = {
		{rarity = "Common", chance = 0.4},
		{rarity = "Uncommon", chance = 0.3},
		{rarity = "Rare", chance = 0.2},
		{rarity = "Epic", chance = 0.08},
		{rarity = "Legendary", chance = 0.02},
	},
}
GameData.PlaytimeGifts = {
	CLAIM_GRACE_SECONDS = 1,
	DAY_GRACE_SECONDS = 1,
	RESTRICTED_LUCKY_MINUTES = 10,
	GIFTS = {
		{minutes = 1, kind = "Money", amount = 2},
		{minutes = 3, kind = "Strength", amount = 2},
		{minutes = 5, kind = "Money", amount = 5},
		{minutes = 10, kind = "LuckyThrow", amount = 1},
		{minutes = 15, kind = "Money", amount = 10},
		{minutes = 20, kind = "Strength", amount = 5},
		{minutes = 30, kind = "Egg", amount = 1, egg = "Glacier"},
	},
}
GameData.Codes = {
	MAX_LENGTH = 30,
	MAX_REWARDS = 4,
	MISS_LIMIT = 5,
	MISS_WINDOW_SECONDS = 60,
	WAITING_ATTRIBUTE = "CodeWaiting",
	REPLY_SECONDS = 5,
	MAX = {LuckyThrows = 10, Money = 60, Strength = 60, Egg = 1, Animal = 1},
	RESULTS = {Redeemed = "Code redeemed: %s!", Invalid = "That code doesn't exist", Expired = "That code has expired", Used = "You already redeemed that code", Tutorial = "Finish the tutorial first!", Slow = "Too many tries, wait a minute"},
	CODES = {
		{code = "RELEASE", rewards = {{kind = "LuckyThrows", amount = 3}}, expires = 1796256000},
		{code = "OUTBACK", rewards = {{kind = "Egg", amount = 1, egg = "Glacier"}}, expires = 1796256000},
		{code = "RAINBOW", rewards = {{kind = "Egg", amount = 1, egg = "Rainbow"}}, expires = 1796601600},
		{code = "SATURDAY", rewards = {{kind = "LuckyThrows", amount = 2}}, expires = 0},
		{code = "MERRYXMAS", rewards = {{kind = "Egg", amount = 1, egg = "Snow"}}, expires = 0, winter = true},
		{code = "FROZEN", rewards = {{kind = "LuckyThrows", amount = 3}, {kind = "Money", amount = 15}}, expires = 0, winter = true},
		{code = "TEST", rewards = {{kind = "LuckyThrows", amount = 3}, {kind = "Money", amount = 5}, {kind = "Animal", amount = 1, mutation = "Gold"}}, expires = 0, studioOnly = true},
	},
}
GameData.Eggs = {
	RESTRICTED_ATTRIBUTE = "RandomItemsRestricted",
	TOOL_ATTRIBUTE = "EggKey",
	THROW_COOLDOWN_SECONDS = 1.5,
	TOSS_STUDS = 16,
	HATCH_ROOM_STUDS = 40,
	EGGS = {
		{key = "Winter", name = "Winter Egg", winter = true, hatches = {{kind = "Holly Basilisk", chance = 0.5}, {kind = "Gingerbread Titan", chance = 0.3}, {kind = "Tinsel Wyvern", chance = 0.15}, {kind = "Yule Chimera", chance = 0.05}}},
		{key = "Glacier", name = "Glacier Egg", hatches = {{kind = "Rift Hound", chance = 0.4}, {kind = "Frost Mammoth", chance = 0.28}, {kind = "Aero Griffon", chance = 0.17}, {kind = "Thunder Roc", chance = 0.1}, {kind = "Storm Serpent", chance = 0.04}, {kind = "Solar Phoenix", chance = 0.01}}},
	},
	ZONE_EGGS = {
		{key = "Snow", name = "Snow Egg", weather = "Glacial", rarities = {{rarity = "Common", chance = 0.25}, {rarity = "Uncommon", chance = 0.25}, {rarity = "Rare", chance = 0.25}, {rarity = "Epic", chance = 0.15}, {rarity = "Legendary", chance = 0.08}, {rarity = "Mythic", chance = 0.02}}},
		{key = "Rainbow", name = "Rainbow Egg", weather = nil, rarities = {{rarity = "Mythic", chance = 1}}},
	},
}
GameData.Throwing = {
	REFERENCE_BASE_DISTANCE = 18,
	REFERENCE_STUDS_PER_LEVEL = 5,
	REFERENCE_METER_BONUS = 20,
	CAP_MIN = 0.02,
	CAP_STEP = 0.05,
	REFERENCE_ZONE_STARTS = {5, 173, 341, 509, 677, 845, 1037, 1253, 1493, 1757, 2045, 2381, 2765, 3245},
	REFERENCE_FALLBACK_SCALE = 3.57,
	MIN_DISTANCE = 35,
	BAR_SPEED = 0.9,
	PERFECT_ZONE = 0.08,
	GREAT_FROM = 0.72,
	GOOD_FROM = 0.45,
	START_COOLDOWN = 1,
	MIN_THROW_SECONDS = 0.3,
	RELEASE_SECONDS = 0.5,
	RESULT_TIMEOUT_SECONDS = 3,
	TIMEOUT_SECONDS = 60,
	EXIT_DISTANCE = 4,
	THROW_SLOTS = 5,
	EDGE_MARGIN = 4,
	FLIGHT_BASE_SECONDS = 1.2,
	FLIGHT_SECONDS_PER_STUD = 0.0015,
	FLIGHT_MAX_SECONDS = 6.5,
	FLIGHT_NEAR_STUDS = 600,
	FLIGHT_FAR_POWER = 0.6,
	WINDUP_ANIMATION_ID = "rbxassetid://73483859764670",
	THROW_ANIMATION_ID = "rbxassetid://92526319555282",
	STRIKE_ANIMATION_ID = "rbxassetid://125412610108029",
	REEL_ANIMATION_ID = "rbxassetid://77148354714921",
	ANIMATION_ID = "rbxassetid://130808864087710",
}
GameData.ThrowEvents = {
	ENABLED = true,
	EVENTS = {
		{name = "Bounce", chance = 0.05, luck = 1.5},
		{name = "Fetch", chance = 0.016666666666666666, luck = 3},
		{name = "Sleigh", chance = 0.04, luck = 2, winter = true},
	},
}
GameData.Pickups = {
	MIN_DRAG_STUDS = 80,
	MAX_REPORT = 64,
	GOLD_CHANCE = 0.12,
	GREEN_LUCK = 0.1,
	GOLD_LUCK = 0.5,
	MAX_LUCK = 2,
	BASE_WIDTH = 4,
	WIDTH_STEP = 1.5,
	RADIUS = 2,
	PAIR_CHANCE = 0.32,
}
GameData.Offline = {
	MINUTES_PER_HOUR = 2,
	MAX_SECONDS = 86400,
	MIN_SECONDS = 300,
	DOUBLE_PRICE = 40,
}
GameData.Tutorial = {
	ENABLED = true,
	STRENGTH_GOAL = 20,
	GYM_TIER_GOAL = 2,
	RAKE_LESSON_TIER = 2,
	BEGINNER_MIN_RARITY = "Uncommon",
	BEGINNER_MUTATION = "Gold",
	BEGINNER_MUTATION_THROW = 3,
	BEGINNER_MAX_ZONE = 1,
}
GameData.Defaults = {coins = 0, strength = 0, trained = 0, gymTier = 1, penTier = 1, rakes = {1}, rake = 1, throwCap = 1, settings = {music = 1, sfx = 1, otherAnimals = true, otherThrows = true, shake = true, rumble = true, flashes = true, autoSkip = false, weather = true, autoReconnect = true, hatchAlerts = true}}
GameData.Net = { MAX_CALLS_PER_SECOND = 5, HOLD_REPORT_SECONDS = 0.25 }
GameData.Settings = {
	SAVED = {"otherAnimals", "otherThrows", "shake", "flashes", "weather", "rumble", "autoSkip", "autoReconnect", "hatchAlerts"},
}
GameData.Paths = {
	Remotes = "Remotes",
	ThrowZone = "ThrowZone",
	Pens = "Pens",
	PenOwnerLabel = { "LabelAnchor", "OwnerGui", "OwnerName" },
	Gym = "Gym",
	GymHitbox = "Hitbox",
	GymPad = "PadHitbox",
	SellStand = { "SellStand", "SellSpot" },
	SkillStand = { "SkillStand", "SkillSpot" },
	Zones = "Zones",
	ZoneFloor = "Floor",
	DataController = { "Client", "Controllers", "DataController" },
	ActivityController = { "Client", "Controllers", "ActivityController" },
	ClientSettings = { "Client", "Util", "Settings" },
	LogicRelease = { "Shared", "Logic", "Release" }
}

GameData.Animations = {
	Throw = {
		Windup = GameData.Throwing.WINDUP_ANIMATION_ID,
		Throw = GameData.Throwing.THROW_ANIMATION_ID,
		Strike = GameData.Throwing.STRIKE_ANIMATION_ID,
		Reel = GameData.Throwing.REEL_ANIMATION_ID,
		Idle = GameData.Throwing.ANIMATION_ID
	},
	Gym = {
		Lift = GameData.Gym.LIFT_ANIMATION_ID,
		Idle = GameData.Gym.ANIMATION_ID
	},
	Categories = {
		{ key = "autoSkip", title = "Skip Landing Animations", target = true, description = "Turns on the game's own auto skip so the unroll and clover tally after a throw are hurried" },
		{ key = "otherThrows", title = "Hide Other Throws", target = false, description = "Turns off the game's setting that shows other players' throws" },
		{ key = "otherAnimals", title = "Hide Other Animals", target = false, description = "Turns off the game's setting that shows other players' animals" },
		{ key = "shake", title = "Disable Screen Shake", target = false, description = "Turns off the game's camera shake setting" },
		{ key = "flashes", title = "Disable Flashes", target = false, description = "Turns off the game's flash effects setting" },
		{ key = "weather", title = "Disable Weather Effects", target = false, description = "Turns off the game's weather visuals setting" },
		{ key = "rumble", title = "Disable Rumble", target = false, description = "Turns off the game's controller rumble setting" }
	}
}

GameData.Priority = { "earn", "spend", "unlock" }

GameData.Inferred.RevealDelaySeconds = 10.5
GameData.Inferred.FlightMarginSeconds = 1
GameData.Inferred.EarnStreakLimit = 3
GameData.Inferred.TrainSeconds = 30
GameData.Inferred.FailurePauseSeconds = 30
GameData.Inferred.ActionDelay = 1
GameData.Inferred.PostMoveDelay = 1
GameData.Inferred.TrainStartWait = 3
GameData.Inferred.ThrowStartWait = 4
GameData.Inferred.PlaceBestRefresh = 15
GameData.Inferred.SellAfterPlaceSeconds = 2
GameData.Inferred.MaxSellsPerTick = 3

local Formulas = {}

function Formulas.tierAt(list, index)
	local position = math.clamp(math.floor(index), 1, #list)
	return list[position]
end

function Formulas.tierNext(list, index)
	return list[math.floor(index) + 1]
end

function Formulas.cap(value)
	if type(value) ~= "number" or value ~= value then
		return nil
	end
	return math.clamp(value, GameData.Throwing.CAP_MIN, 1)
end

function Formulas.flightSeconds(distance)
	local config = GameData.Throwing
	local near = config.FLIGHT_NEAR_STUDS
	local effective = math.max(distance, 0)
	if near < effective then
		effective = near * (effective / near) ^ config.FLIGHT_FAR_POWER
	end
	local seconds = config.FLIGHT_BASE_SECONDS + config.FLIGHT_SECONDS_PER_STUD * effective
	return math.min(seconds, config.FLIGHT_MAX_SECONDS)
end

function Formulas.rarityIndex(name)
	for index, rarity in ipairs(GameData.RarityOrder) do
		if rarity == name then
			return index
		end
	end
	return nil
end

function Formulas.creatureInfo(kind)
	for _, creature in ipairs(GameData.Creatures.CREATURES) do
		if creature.kind == kind then
			return creature
		end
	end
	return nil
end

function Formulas.isExclusive(kind)
	local info = Formulas.creatureInfo(kind)
	if not info then
		return false
	end
	return info.percent ~= nil or info.fixed == true
end

function Formulas.isPlaced(creature)
	return creature.placed ~= false
end

function Formulas.skillById(id)
	for _, skill in ipairs(GameData.Skills.SKILLS) do
		if skill.id == id then
			return skill
		end
	end
	return nil
end

function Formulas.skillLevel(owned, id)
	if id == GameData.Skills.ROOT_ID then
		return 1
	end
	local skill = Formulas.skillById(id)
	if not skill then
		return 0
	end
	local value = math.floor(owned[id] or 0)
	return math.clamp(value, 0, 1)
end

function Formulas.skillBonus(owned, effect)
	local total = 0
	for _, skill in ipairs(GameData.Skills.SKILLS) do
		if skill.effect == effect then
			total = total + skill.amount * Formulas.skillLevel(owned, skill.id)
		end
	end
	return total
end

function Formulas.skillReleased(id, released)
	if released then
		return true
	end
	for _, name in ipairs(GameData.Release.SKILLS) do
		if name == id then
			return false
		end
	end
	return true
end

function Formulas.nextSkillPrice(owned, skill, released)
	if not Formulas.skillReleased(skill.id, released) then
		return nil
	end
	if skill.requires ~= nil and Formulas.skillLevel(owned, skill.requires) < 1 then
		return nil
	end
	if Formulas.skillLevel(owned, skill.id) >= 1 then
		return nil
	end
	return skill.price
end

function Formulas.backpackHeld(creatures)
	local held = 0
	for _, creature in ipairs(creatures) do
		if not Formulas.isPlaced(creature) and not Formulas.isExclusive(creature.kind) then
			held = held + 1
		end
	end
	return held
end

function Formulas.backpackCapacity(owned)
	return GameData.Creatures.BACKPACK_CAPACITY + Formulas.skillBonus(owned, "BackpackSpace")
end

function Formulas.indexZoneComplete(discovered, zone)
	local total = 0
	for _, creature in ipairs(GameData.Creatures.CREATURES) do
		if creature.zone == zone and not creature.held then
			total = total + 1
			if not discovered[creature.kind] then
				return false
			end
		end
	end
	return total > 0
end

function Formulas.canClaimZone(discovered, claimed, zone)
	local income = GameData.Creatures.INDEX_ZONE_INCOME[zone] or 0
	if income > 0 and table.find(claimed, zone) == nil then
		return Formulas.indexZoneComplete(discovered, zone)
	end
	return false
end

function Formulas.dailyClaimable(data, now)
	if not data.tutorialDone then
		return false
	end
	return (data.dailyLast or 0) < math.floor(now / GameData.Daily.DAY_SECONDS)
end

function Formulas.giftReady(data, index, now)
	local gift = GameData.PlaytimeGifts.GIFTS[index]
	local start = data.giftStart or 0
	local claimed = data.giftClaimed or {}
	if not gift or start <= 0 or claimed[tostring(index)] == true then
		return false
	end
	return math.max(now - start, 0) >= gift.minutes * 60
end

function Formulas.rakeExists(index, released)
	local rake = GameData.Rakes.RAKES[index]
	if not rake then
		return false
	end
	return rake.zone < GameData.Release.FIRST_ZONE or released == true
end

function Formulas.gymTierLimit(released)
	if released then
		return #GameData.Gym.TIERS
	end
	for index, tier in ipairs(GameData.Gym.TIERS) do
		if tier.name == GameData.Release.FIRST_GYM_TIER then
			return index - 1
		end
	end
	return #GameData.Gym.TIERS
end

function Formulas.penTierLimit(released)
	if released then
		return #GameData.Pens.PEN_TIERS
	end
	return math.min(GameData.Release.FIRST_ZONE - 1, #GameData.Pens.PEN_TIERS)
end

function Formulas.commas(value)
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

local RemoteSchema = {}

local function define(name, kind, direction, params, minInterval, status, source)
	RemoteSchema[name] = {
		path = "ReplicatedStorage.Remotes." .. name,
		kind = kind,
		direction = direction,
		params = params,
		minInterval = minInterval or 0.1,
		status = status,
		source = source
	}
end

local VERIFIED = "verified"
local PARTIAL = "partially verified"
local UNVERIFIED = "unverified"
local FILES_ONLY = "found in files, not in spy log"

define("Throw", "RemoteEvent", "Client to Server", { { name = "power", type = "number", values = "0 to 1" }, { name = "cap", type = "number", values = "0.02 to 1" } }, GameData.Throwing.START_COOLDOWN, VERIFIED, "ThrowController line 33208")
define("RakeThrown", "RemoteEvent", "Server to Client", { { name = "userId", type = "number" }, { name = "distance", type = "number" }, { name = "throwId", type = "number" }, { name = "trail", type = "number" }, { name = "rake", type = "number" } }, 0.1, VERIFIED, "ThrowController onRakeThrown")
define("RakeHome", "RemoteEvent", "Client to Server", { { name = "throwId", type = "number" }, { name = "sweptIds", type = "table", values = "sorted list" }, { name = "otherIds", type = "table", values = "sorted list" } }, 0.1, VERIFIED, "DragController reportSwept")
define("RakeField", "RemoteEvent", "Server to Client", { { name = "throwId", type = "number" }, { name = "creatures", type = "table", values = "id, kind, rarity, zone" }, { name = "count", type = "number" } }, 0.1, VERIFIED, "DragController")
define("RakeCaught", "RemoteEvent", "Client to Server", { { name = "throwId", type = "number" } }, 0.1, VERIFIED, "DragController")
define("StopLifting", "RemoteEvent", "Client to Server", {}, 0.5, VERIFIED, "GymController")
define("GymCapped", "RemoteEvent", "Server to Client", {}, 0.1, FILES_ONLY, "GymController")
define("PlaceBest", "RemoteEvent", "Client to Server", {}, 2, VERIFIED, "PenController")
define("SellAll", "RemoteEvent", "Client to Server", {}, 1, VERIFIED, "SellController")
define("SellCreature", "RemoteEvent", "Client to Server", { { name = "id", type = "string" } }, 0.25, FILES_ONLY, "SellController line 23525")
define("BuySkill", "RemoteEvent", "Client to Server", { { name = "skillId", type = "string" } }, 0.5, VERIFIED, "SkillTreeController line 28196")
define("BuyRake", "RemoteEvent", "Client to Server", { { name = "tier", type = "number" } }, 0.5, VERIFIED, "RakeShopController")
define("EquipRake", "RemoteEvent", "Client to Server", { { name = "tier", type = "number" } }, 0.5, FILES_ONLY, "RakeShopController")
define("BuyPenTier", "RemoteEvent", "Client to Server", {}, 1, FILES_ONLY, "PenController line 20017")
define("ClaimDaily", "RemoteEvent", "Client to Server", {}, 2, VERIFIED, "DailyController")
define("ClaimPlaytimeGift", "RemoteEvent", "Client to Server", { { name = "index", type = "number" } }, 1, VERIFIED, "GiftsController")
define("ClaimOffline", "RemoteEvent", "Client to Server", {}, 2, FILES_ONLY, "OfflineClaim")
define("ClaimIndexZone", "RemoteEvent", "Client to Server", { { name = "zoneIndex", type = "number" } }, 1, FILES_ONLY, "IndexController line 15392")
define("RedeemCode", "RemoteEvent", "Client to Server", { { name = "code", type = "string", values = "max 30 characters" } }, 3, FILES_ONLY, "CodesController line 5350")
define("SetSetting", "RemoteEvent", "Client to Server", { { name = "name", type = "string" }, { name = "value", type = "boolean or number" } }, 0.2, FILES_ONLY, "SettingsController")
define("PlaceCreature", "RemoteEvent", "Client to Server", { { name = "id", type = "string" }, { name = "position", type = "Vector3" } }, 0.25, UNVERIFIED, "PenController line 4093")
define("HoldCreature", "RemoteEvent", "Client to Server", { { name = "kind", type = "string or nil" } }, 0.25, UNVERIFIED, "PenController")
define("PickUpCreature", "RemoteEvent", "Client to Server", { { name = "id", type = "string" } }, 0.25, UNVERIFIED, "PenController")
define("ClaimBoost", "RemoteEvent", "Client to Server", { { name = "offerId", type = "number" } }, 0.5, UNVERIFIED, "BoostController line 4620")
define("ThrowEgg", "RemoteEvent", "Client to Server", { { name = "eggKey", type = "string" } }, 1.5, UNVERIFIED, "EggController line 12206")
define("SetThrowCap", "RemoteEvent", "Client to Server", { { name = "cap", type = "number" } }, 0.6, FILES_ONLY, "ThrowCapController")

local function remoteUsable(name)
	local schema = RemoteSchema[name]
	return schema ~= nil and schema.status ~= UNVERIFIED
end

local function notify(title, content)
	local payload = { Title = title, Content = content, Duration = 4 }
	local ok = pcall(function()
		Gui:Notify(payload)
	end)
	if not ok then
		pcall(function()
			Window:Notify(payload)
		end)
	end
end

local function notifyOnce(key, title, content)
	if not runtime.notified[key] then
		runtime.notified[key] = true
		notify(title, content)
	end
end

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

local function resolvePath(root, path)
	if type(path) == "string" then
		return resolve(root, path)
	end
	return resolve(root, table.unpack(path))
end

local function getCharacter()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if character and humanoid and rootPart and humanoid.Health > 0 then
		return character, humanoid, rootPart
	end
	return nil
end

local function setLoop(name, isActive, intervalFn, fn)
	generations[name] = (generations[name] or 0) + 1
	local current = generations[name]
	if unloaded or not isActive() then
		return
	end
	task.spawn(function()
		while not unloaded and generations[name] == current and isActive() do
			pcall(fn)
			task.wait(intervalFn())
		end
	end)
end

onCleanup(function()
	for name in pairs(generations) do
		generations[name] = generations[name] + 1
	end
end)

local function liveModule(key, path)
	local cached = Live[key]
	if cached then
		return cached
	end
	local node = resolvePath(ReplicatedStorage, path)
	if node and node:IsA("ModuleScript") then
		local ok, result = pcall(require, node)
		if ok and type(result) == "table" then
			Live[key] = result
			return result
		end
	end
	return nil
end

local function dataGet(key)
	local controller = liveModule("Data", GameData.Paths.DataController)
	if controller and type(controller.get) == "function" then
		local ok, value = pcall(controller.get, key)
		if ok then
			return value
		end
	end
	return nil
end

local function currentActivity()
	local controller = liveModule("Activity", GameData.Paths.ActivityController)
	if controller and type(controller.get) == "function" then
		local ok, value = pcall(controller.get)
		if ok then
			return value
		end
	end
	return nil
end

local function isReleased()
	local release = liveModule("Release", GameData.Paths.LogicRelease)
	if release and type(release.now) == "function" then
		local ok, value = pcall(release.now)
		if ok then
			return value == true
		end
	end
	return false
end

local function serverNow()
	return Workspace:GetServerTimeNow()
end

local function waitUntil(predicate, timeout, epochCheck)
	local startedAt = os.clock()
	while not unloaded and os.clock() - startedAt < timeout do
		if epochCheck and not epochCheck() then
			return false
		end
		if predicate() then
			return true
		end
		task.wait(0.05)
	end
	return predicate()
end
local RemoteGate = {
	lastFire = {},
	window = {},
	folder = nil,
	allowUnloaded = false
}

function RemoteGate.get(name)
	if not RemoteGate.folder or not RemoteGate.folder.Parent then
		RemoteGate.folder = ReplicatedStorage:FindFirstChild(GameData.Paths.Remotes)
	end
	return RemoteGate.folder and RemoteGate.folder:FindFirstChild(name)
end

function RemoteGate.canFire(name)
	local schema = RemoteSchema[name]
	if not schema or schema.status == UNVERIFIED then
		return false
	end
	local now = os.clock()
	if now - (RemoteGate.lastFire[name] or -math.huge) < schema.minInterval then
		return false
	end
	local window = RemoteGate.window
	while #window > 0 and now - window[1] > 1 do
		table.remove(window, 1)
	end
	return #window < GameData.Net.MAX_CALLS_PER_SECOND - 1
end

function RemoteGate.fire(name, ...)
	if unloaded and not RemoteGate.allowUnloaded then
		return false
	end
	if not RemoteGate.canFire(name) then
		return false
	end
	local remote = RemoteGate.get(name)
	if not remote then
		notifyOnce("missing" .. name, "Remote Missing", RemoteSchema[name].path .. " was not found")
		return false
	end
	local arguments = table.pack(...)
	local ok = pcall(function()
		remote:FireServer(table.unpack(arguments, 1, arguments.n))
	end)
	if ok then
		local now = os.clock()
		RemoteGate.lastFire[name] = now
		table.insert(RemoteGate.window, now)
	end
	return ok
end

function RemoteGate.fireWait(name, timeout, ...)
	local startedAt = os.clock()
	while not unloaded and os.clock() - startedAt < timeout do
		if RemoteGate.canFire(name) then
			return RemoteGate.fire(name, ...)
		end
		task.wait(0.05)
	end
	return false
end

local CharacterController = {
	requests = {},
	original = nil,
	humanoid = nil
}

function CharacterController.apply()
	local _, humanoid = getCharacter()
	if not humanoid then
		return
	end
	if not CharacterController.original or CharacterController.humanoid ~= humanoid then
		CharacterController.humanoid = humanoid
		CharacterController.original = { AutoRotate = humanoid.AutoRotate }
	end
	local merged = {}
	for _, properties in pairs(CharacterController.requests) do
		for property, value in pairs(properties) do
			merged[property] = value
		end
	end
	for property, original in pairs(CharacterController.original) do
		local wanted = merged[property]
		if wanted == nil then
			wanted = original
		end
		if humanoid[property] ~= wanted then
			humanoid[property] = wanted
		end
	end
end

function CharacterController.set(owner, property, value)
	CharacterController.requests[owner] = CharacterController.requests[owner] or {}
	CharacterController.requests[owner][property] = value
	CharacterController.apply()
end

function CharacterController.clear(owner)
	CharacterController.requests[owner] = nil
	CharacterController.apply()
end

onCleanup(function()
	CharacterController.requests = {}
	CharacterController.apply()
end)

local ActionSequencer = {
	queue = {},
	current = nil,
	running = false,
	origin = nil,
	served = {},
	counter = 0,
	epoch = 0,
	lastSettleAt = 0,
	keepPosition = false,
	priorities = { emergency = 300, manual = 200, chain = 100 }
}

local MovementEngine = {
	tween = nil,
	marker = nil,
	markerHideAt = 0,
	noDestinationAt = 0
}

function MovementEngine.stand(position)
	local _, humanoid, rootPart = getCharacter()
	if not rootPart then
		return position
	end
	return position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
end

function MovementEngine.cancelTween()
	if MovementEngine.tween then
		pcall(function()
			MovementEngine.tween:Cancel()
		end)
		MovementEngine.tween = nil
	end
end

function MovementEngine.hideMarker()
	if MovementEngine.marker then
		MovementEngine.marker.Transparency = 1
	end
end

function MovementEngine.showMarker(position)
	if not FarmState.flags.ShowMarker or unloaded then
		return
	end
	if not MovementEngine.marker or not MovementEngine.marker.Parent then
		local part = Instance.new("Part")
		part.Name = "RakeThrowDestinationMarker"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1.5, 1.5, 1.5)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(0, 255, 120)
		part.Parent = Workspace
		MovementEngine.marker = part
	end
	MovementEngine.marker.Position = position
	MovementEngine.marker.Transparency = 0.2
	MovementEngine.markerHideAt = os.clock() + 6
end

function MovementEngine.teleport(position)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	rootPart.CFrame = CFrame.new(position) * (rootPart.CFrame - rootPart.CFrame.Position)
	return true
end

function MovementEngine.tweenTo(position, epoch, deadline)
	local _, humanoid, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	local distance = (rootPart.Position - position).Magnitude
	local speed = math.max(1, humanoid.WalkSpeed * FarmState.numbers.TweenMultiplier)
	local duration = math.max(0.05, distance / speed)
	local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) * (rootPart.CFrame - rootPart.CFrame.Position) })
	MovementEngine.tween = tween
	local finished = false
	local connection = tween.Completed:Connect(function()
		finished = true
	end)
	tween:Play()
	while not unloaded and not finished and epoch == ActionSequencer.epoch and os.clock() < deadline do
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		task.wait()
	end
	connection:Disconnect()
	MovementEngine.cancelTween()
	return finished
end

function MovementEngine.computePath(from, to)
	local ok, waypoints = pcall(function()
		local path = PathfindingService:CreatePath({ AgentCanJump = true })
		path:ComputeAsync(from, to)
		if path.Status == Enum.PathStatus.Success then
			return path:GetWaypoints()
		end
		return nil
	end)
	if ok then
		return waypoints
	end
	return nil
end

function MovementEngine.flatDistance(first, second)
	return math.sqrt((first.X - second.X) ^ 2 + (first.Z - second.Z) ^ 2)
end

function MovementEngine.walk(position, epoch, deadline, arrival)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	CharacterController.set("Movement", "AutoRotate", true)
	local goals = {}
	if FarmState.flags.UsePathfinding then
		local waypoints = MovementEngine.computePath(rootPart.Position, position)
		if waypoints then
			for index = 2, #waypoints do
				table.insert(goals, waypoints[index])
			end
		end
	end
	table.insert(goals, { Position = position, Action = Enum.PathWaypointAction.Walk })
	for _, waypoint in ipairs(goals) do
		local stepStart = os.clock()
		local lastPosition = rootPart.Position
		local lastCheck = os.clock()
		while not unloaded and epoch == ActionSequencer.epoch and os.clock() < deadline do
			local _, humanoid, currentRoot = getCharacter()
			if currentRoot ~= rootPart or not humanoid then
				CharacterController.clear("Movement")
				return false
			end
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				humanoid.Jump = true
			end
			humanoid:MoveTo(waypoint.Position)
			local limit = waypoint.Position == position and arrival or 3
			if MovementEngine.flatDistance(rootPart.Position, waypoint.Position) <= limit then
				break
			end
			if os.clock() - lastCheck >= 1 then
				if (rootPart.Position - lastPosition).Magnitude < 0.5 then
					humanoid.Jump = true
				end
				lastPosition = rootPart.Position
				lastCheck = os.clock()
			end
			if os.clock() - stepStart > 8 then
				break
			end
			task.wait(0.1)
		end
		if unloaded or epoch ~= ActionSequencer.epoch or os.clock() >= deadline then
			break
		end
	end
	local reached = false
	local _, finalHumanoid, finalRoot = getCharacter()
	if finalHumanoid and finalRoot then
		reached = MovementEngine.flatDistance(finalRoot.Position, position) <= arrival + 1
		finalHumanoid:MoveTo(finalRoot.Position)
	end
	CharacterController.clear("Movement")
	return reached
end

function MovementEngine.moveTo(position, options)
	options = options or {}
	local method = options.method or FarmState.selections.MovementMethod
	local epoch = options.epoch or ActionSequencer.epoch
	local arrival = options.arrival or FarmState.numbers.ArrivalDistance
	local deadline = os.clock() + (options.timeout or FarmState.numbers.MoveTimeout)
	if typeof(position) ~= "Vector3" or not getCharacter() then
		return false
	end
	FarmState.status.movement = "Moving by " .. method
	local reached = false
	if method == "Teleport" then
		reached = MovementEngine.teleport(position)
	elseif method == "Tween" then
		reached = MovementEngine.tweenTo(position, epoch, deadline)
	else
		reached = MovementEngine.walk(position, epoch, deadline, arrival)
	end
	if reached and method ~= "Click To Move" and epoch == ActionSequencer.epoch then
		task.wait(GameData.Inferred.PostMoveDelay)
		ActionSequencer.lastSettleAt = os.clock()
	end
	FarmState.status.movement = "Idle"
	return reached and epoch == ActionSequencer.epoch
end

function MovementEngine.restore(cframe)
	local _, _, rootPart = getCharacter()
	if rootPart and not unloaded then
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		rootPart.CFrame = cframe
		return true
	end
	return false
end

function MovementEngine.cancel()
	ActionSequencer.epoch = ActionSequencer.epoch + 1
	table.clear(ActionSequencer.queue)
	MovementEngine.cancelTween()
	local _, humanoid, rootPart = getCharacter()
	if humanoid and rootPart then
		pcall(function()
			humanoid:MoveTo(rootPart.Position)
		end)
	end
	CharacterController.clear("Movement")
	MovementEngine.hideMarker()
	FarmState.status.movement = "Idle"
end

function MovementEngine.clickDestination(input, processed)
	if processed or unloaded or not FarmState.flags.ClickDestination then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local character, humanoid, rootPart = getCharacter()
	local camera = Workspace.CurrentCamera
	if not character or not camera then
		return
	end
	local ray
	if input.UserInputType == Enum.UserInputType.Touch then
		ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
	else
		local location = UserInputService:GetMouseLocation()
		ray = camera:ViewportPointToRay(location.X, location.Y)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if not result then
		if os.clock() - MovementEngine.noDestinationAt > 2 then
			MovementEngine.noDestinationAt = os.clock()
			notify("Click Destination", "No destination under the cursor")
		end
		return
	end
	local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
	MovementEngine.showMarker(destination)
	ActionSequencer.submit({
		owner = "ManualClick",
		priority = ActionSequencer.priorities.manual,
		target = "click",
		keepPosition = true,
		timeout = FarmState.numbers.MoveTimeout + 5,
		run = function(epoch)
			MovementEngine.moveTo(destination, { epoch = epoch })
			MovementEngine.hideMarker()
		end
	})
end

function ActionSequencer.hasOwner(owner)
	if ActionSequencer.current and ActionSequencer.current.owner == owner then
		return true
	end
	for _, job in ipairs(ActionSequencer.queue) do
		if job.owner == owner then
			return true
		end
	end
	return false
end

function ActionSequencer.pick()
	local best = nil
	for _, job in ipairs(ActionSequencer.queue) do
		if not best or job.priority > best.priority or (job.priority == best.priority and (ActionSequencer.served[job.owner] or 0) < (ActionSequencer.served[best.owner] or 0)) then
			best = job
		end
	end
	return best
end

function ActionSequencer.movementDependentOn()
	local flags = FarmState.flags
	return flags.AutoThrow or flags.AutoTrain or flags.AutoGymUpgrade or flags.AutoProgress
end

function ActionSequencer.worker()
	local restore = true
	local _, _, rootPart = getCharacter()
	ActionSequencer.origin = rootPart and rootPart.CFrame or nil
	while not unloaded do
		local job = ActionSequencer.pick()
		if not job then
			break
		end
		for index, queued in ipairs(ActionSequencer.queue) do
			if queued == job then
				table.remove(ActionSequencer.queue, index)
				break
			end
		end
		ActionSequencer.counter = ActionSequencer.counter + 1
		ActionSequencer.served[job.owner] = ActionSequencer.counter
		ActionSequencer.current = job
		FarmState.current = job.owner
		if job.keepPosition then
			restore = false
		end
		local epoch = ActionSequencer.epoch
		local finished = false
		task.spawn(function()
			pcall(job.run, epoch)
			finished = true
		end)
		local limit = os.clock() + (job.timeout or 30)
		while not unloaded and not finished and os.clock() < limit and epoch == ActionSequencer.epoch do
			task.wait(0.05)
		end
		if not finished and epoch == ActionSequencer.epoch then
			ActionSequencer.epoch = ActionSequencer.epoch + 1
		end
		ActionSequencer.current = nil
		FarmState.current = "Idle"
		local remaining = GameData.Inferred.ActionDelay - (os.clock() - ActionSequencer.lastSettleAt)
		if remaining > 0 then
			task.wait(remaining)
		end
		ActionSequencer.lastSettleAt = 0
	end
	if restore and not ActionSequencer.movementDependentOn() and ActionSequencer.origin and not unloaded then
		MovementEngine.restore(ActionSequencer.origin)
	end
	ActionSequencer.origin = nil
	ActionSequencer.running = false
	if #ActionSequencer.queue > 0 and not unloaded then
		ActionSequencer.start()
	end
end

function ActionSequencer.start()
	if ActionSequencer.running or unloaded then
		return
	end
	ActionSequencer.running = true
	task.spawn(function()
		local ok = pcall(ActionSequencer.worker)
		if not ok then
			ActionSequencer.running = false
			ActionSequencer.current = nil
		end
	end)
end

function ActionSequencer.submit(job)
	if unloaded then
		return false
	end
	local key = job.owner .. "|" .. tostring(job.target or "")
	for index = #ActionSequencer.queue, 1, -1 do
		local queued = ActionSequencer.queue[index]
		if queued.key == key then
			table.remove(ActionSequencer.queue, index)
		end
	end
	job.key = key
	table.insert(ActionSequencer.queue, job)
	ActionSequencer.start()
	return true
end

onCleanup(function()
	ActionSequencer.epoch = ActionSequencer.epoch + 1
	table.clear(ActionSequencer.queue)
	MovementEngine.cancelTween()
	if MovementEngine.marker then
		MovementEngine.marker:Destroy()
		MovementEngine.marker = nil
	end
end)

track(UserInputService.InputBegan:Connect(MovementEngine.clickDestination))
track(RunService.Heartbeat:Connect(function()
	if MovementEngine.marker and MovementEngine.marker.Transparency < 1 and os.clock() > MovementEngine.markerHideAt then
		MovementEngine.hideMarker()
	end
end))
track(player.CharacterAdded:Connect(function()
	ActionSequencer.epoch = ActionSequencer.epoch + 1
	CharacterController.original = nil
	CharacterController.humanoid = nil
	runtime.ownPen = nil
	runtime.statsDirty = true
end))

local ThrowTracker = {
	connected = false,
	ownCount = 0,
	lastId = nil,
	thrown = {},
	fields = {}
}

local function connectSignals()
	if ThrowTracker.connected then
		return true
	end
	local thrownRemote = RemoteGate.get("RakeThrown")
	local fieldRemote = RemoteGate.get("RakeField")
	if not thrownRemote or not fieldRemote then
		return false
	end
	ThrowTracker.connected = true
	track(thrownRemote.OnClientEvent:Connect(function(userId, distance, throwId)
		if userId == player.UserId and type(distance) == "number" and type(throwId) == "number" then
			ThrowTracker.ownCount = ThrowTracker.ownCount + 1
			ThrowTracker.lastId = throwId
			ThrowTracker.thrown[throwId] = { distance = distance, at = os.clock() }
		end
	end))
	track(fieldRemote.OnClientEvent:Connect(function(throwId, creatures)
		if type(throwId) == "number" then
			ThrowTracker.fields[throwId] = { creatures = creatures, at = os.clock() }
		end
	end))
	local cappedRemote = RemoteGate.get("GymCapped")
	if cappedRemote then
		track(cappedRemote.OnClientEvent:Connect(function()
			runtime.trainCapped = os.clock()
		end))
	end
	return true
end

local function findOwnPen()
	local pens = Workspace:FindFirstChild(GameData.Paths.Pens)
	if not pens then
		return nil
	end
	if runtime.ownPen and runtime.ownPen.Parent == pens then
		return runtime.ownPen
	end
	runtime.ownPen = nil
	for _, pen in ipairs(pens:GetChildren()) do
		local label = resolvePath(pen, GameData.Paths.PenOwnerLabel)
		if label and label:IsA("TextLabel") then
			local text = label.Text
			if string.find(text, player.DisplayName, 1, true) or string.find(text, player.Name, 1, true) then
				runtime.ownPen = pen
				return pen
			end
		end
	end
	return nil
end

local function throwHudVisible()
	local gui = player:FindFirstChild("PlayerGui")
	local hud = gui and gui:FindFirstChild("Hud")
	local throwFrame = hud and hud:FindFirstChild("Throw")
	return throwFrame ~= nil and throwFrame:IsA("GuiObject") and throwFrame.Visible
end

local function isThrowing()
	local activity = currentActivity()
	if activity ~= nil then
		return activity == "Throwing"
	end
	return throwHudVisible()
end

local function sleepFor(seconds, alive)
	local startedAt = os.clock()
	while not unloaded and os.clock() - startedAt < seconds do
		if alive and not alive() then
			return false
		end
		task.wait(0.05)
	end
	return not unloaded
end

local function registerThrowFailure(reason)
	runtime.throwFailures = runtime.throwFailures + 1
	FarmState.status.throw = reason
	runtime.lastThrowEnd = os.clock()
	if runtime.throwFailures >= 3 then
		runtime.throwFailures = 0
		runtime.throwPausedUntil = os.clock() + GameData.Inferred.FailurePauseSeconds
		notify("Auto Throw", "Three throws failed in a row. Pausing for " .. tostring(GameData.Inferred.FailurePauseSeconds) .. " seconds")
	end
end

local function runThrowCycle(epoch)
	local function alive()
		return not unloaded and ActionSequencer.epoch == epoch
	end
	local status = FarmState.status
	if not connectSignals() then
		registerThrowFailure("Throw remotes not found")
		return
	end
	local zone = Workspace:FindFirstChild(GameData.Paths.ThrowZone)
	if not zone or not zone:IsA("BasePart") then
		registerThrowFailure("Throw zone not found")
		return
	end
	local creatures = dataGet("creatures")
	local owned = dataGet("skills") or {}
	if type(creatures) == "table" and Formulas.backpackCapacity(owned) - Formulas.backpackHeld(creatures) <= 0 then
		status.throw = "Backpack full"
		runtime.lastThrowEnd = os.clock()
		return
	end
	if currentActivity() == "Lifting" then
		RemoteGate.fireWait("StopLifting", 2)
	end
	if not isThrowing() then
		status.throw = "Moving to throw zone"
		local method = FarmState.flags.TeleportToZone and "Teleport" or FarmState.selections.MovementMethod
		MovementEngine.moveTo(zone.Position + Vector3.new(0, 3, 0), { method = method, epoch = epoch })
	end
	if not alive() then
		return
	end
	status.throw = "Waiting for throwing activity"
	if not waitUntil(isThrowing, GameData.Inferred.ThrowStartWait, alive) then
		if alive() then
			registerThrowFailure("Throwing activity not started")
		end
		return
	end
	local before = ThrowTracker.ownCount
	local power = FarmState.flags.MaxPower and 1 or FarmState.numbers.ManualPower
	local cap = Formulas.cap(dataGet("throwCap")) or 1
	status.throw = "Throwing"
	if not RemoteGate.fireWait("Throw", 3, power, cap) then
		registerThrowFailure("Throw was not sent")
		return
	end
	local resultWait = GameData.Throwing.RESULT_TIMEOUT_SECONDS + 1
	if not waitUntil(function()
		return ThrowTracker.ownCount > before
	end, resultWait, alive) then
		if alive() then
			registerThrowFailure("No throw result from the server")
		end
		return
	end
	local throwId = ThrowTracker.lastId
	local info = ThrowTracker.thrown[throwId]
	status.throw = "Rake in flight"
	local flight = Formulas.flightSeconds(info.distance) + FarmState.numbers.FlightMargin
	if not sleepFor(flight - (os.clock() - info.at), alive) then
		return
	end
	if not RemoteGate.fireWait("RakeHome", 3, throwId, {}, {}) then
		registerThrowFailure("Rake home report was not sent")
		return
	end
	status.throw = "Waiting for catch"
	if not waitUntil(function()
		return ThrowTracker.fields[throwId] ~= nil
	end, 4, alive) then
		if alive() then
			registerThrowFailure("No catch result from the server")
		end
		return
	end
	local field = ThrowTracker.fields[throwId]
	status.throw = "Revealing"
	local revealWait = FarmState.numbers.RevealDelay - (os.clock() - field.at)
	if revealWait > 0 and not sleepFor(revealWait, alive) then
		return
	end
	local throwsBefore = dataGet("throws")
	if not RemoteGate.fireWait("RakeCaught", 3, throwId) then
		registerThrowFailure("Catch confirmation was not sent")
		return
	end
	local confirmed = true
	if type(throwsBefore) == "number" then
		confirmed = waitUntil(function()
			local now = dataGet("throws")
			return type(now) == "number" and now > throwsBefore
		end, 4, alive)
	end
	ThrowTracker.thrown[throwId] = nil
	ThrowTracker.fields[throwId] = nil
	runtime.lastThrowEnd = os.clock()
	if confirmed then
		runtime.throwFailures = 0
		runtime.throwCount = runtime.throwCount + 1
		local names = {}
		for _, creature in ipairs(field.creatures or {}) do
			table.insert(names, tostring(creature.kind))
		end
		status.throw = "Caught " .. (#names > 0 and table.concat(names, ", ") or "nothing") .. " at " .. Formulas.commas(math.floor(info.distance)) .. " studs"
	else
		registerThrowFailure("Catch was not confirmed")
	end
end

local function runTrainCycle(epoch)
	local function alive()
		return not unloaded and ActionSequencer.epoch == epoch
	end
	local status = FarmState.status
	connectSignals()
	local pen = findOwnPen()
	local hitbox = pen and resolve(pen, GameData.Paths.Gym, GameData.Paths.GymHitbox)
	if not hitbox or not hitbox:IsA("BasePart") then
		status.train = "Own pen gym not found"
		runtime.trainCapped = os.clock() - 50
		return
	end
	if currentActivity() ~= "Lifting" then
		status.train = "Moving to gym"
		MovementEngine.moveTo(MovementEngine.stand(hitbox.Position), { epoch = epoch })
	end
	if not alive() then
		return
	end
	status.train = "Waiting for lifting activity"
	if not waitUntil(function()
		return currentActivity() == "Lifting"
	end, GameData.Inferred.TrainStartWait, alive) then
		status.train = "Lifting did not start"
		runtime.trainCapped = os.clock() - 50
		return
	end
	status.train = "Training"
	local cappedAt = runtime.trainCapped
	sleepFor(FarmState.numbers.TrainSeconds, function()
		return alive() and runtime.trainCapped == cappedAt
	end)
	RemoteGate.fireWait("StopLifting", 2)
	if runtime.trainCapped ~= cappedAt then
		status.train = "Strength capped for this tier"
	else
		status.train = "Training done"
	end
end

local function runGymUpgradeCycle(epoch)
	local function alive()
		return not unloaded and ActionSequencer.epoch == epoch
	end
	local status = FarmState.status
	local pen = findOwnPen()
	local pad = pen and resolve(pen, GameData.Paths.Gym, GameData.Paths.GymPad)
	if not pad or not pad:IsA("BasePart") then
		status.gym = "Gym upgrade pad not found"
		return
	end
	local tierBefore = dataGet("gymTier") or 1
	if currentActivity() == "Lifting" then
		RemoteGate.fireWait("StopLifting", 2)
	end
	status.gym = "Moving to upgrade pad"
	MovementEngine.moveTo(MovementEngine.stand(pad.Position), { epoch = epoch })
	if not alive() then
		return
	end
	local upgraded = waitUntil(function()
		return (dataGet("gymTier") or tierBefore) > tierBefore
	end, 4, alive)
	if upgraded then
		runtime.trainCapped = 0
		status.gym = "Upgraded to tier " .. tostring(dataGet("gymTier"))
	else
		status.gym = "Upgrade was not confirmed"
	end
end

local Economy = {
	lastTry = {},
	sold = {},
	placedAt = -math.huge,
	placedHeld = -1
}

function Economy.due(key, interval)
	local now = os.clock()
	if now - (Economy.lastTry[key] or -math.huge) >= interval then
		Economy.lastTry[key] = now
		return true
	end
	return false
end

function Economy.snapshot()
	local snap = {
		coins = dataGet("coins"),
		gymTier = dataGet("gymTier"),
		penTier = dataGet("penTier"),
		rakes = dataGet("rakes"),
		rake = dataGet("rake"),
		skills = dataGet("skills"),
		creatures = dataGet("creatures"),
		discovered = dataGet("discovered"),
		indexZones = dataGet("indexZones"),
		tutorialDone = dataGet("tutorialDone"),
		dailyLast = dataGet("dailyLast"),
		giftStart = dataGet("giftStart"),
		giftClaimed = dataGet("giftClaimed"),
		offline = dataGet("offline")
	}
	snap.hasData = type(snap.coins) == "number"
	snap.coins = snap.coins or 0
	snap.gymTier = snap.gymTier or 1
	snap.penTier = snap.penTier or 1
	snap.rakes = snap.rakes or { 1 }
	snap.rake = snap.rake or 1
	snap.skills = snap.skills or {}
	snap.creatures = snap.creatures or {}
	snap.discovered = snap.discovered or {}
	snap.indexZones = snap.indexZones or {}
	return snap
end

function Economy.stepClaims(snap, released)
	local now = serverNow()
	if Formulas.dailyClaimable(snap, now) and Economy.due("daily", 5) then
		RemoteGate.fire("ClaimDaily")
	end
	for index = 1, #GameData.PlaytimeGifts.GIFTS do
		if Formulas.giftReady(snap, index, now) and Economy.due("gift" .. index, 5) then
			RemoteGate.fire("ClaimPlaytimeGift", index)
			break
		end
	end
	if (snap.offline or 0) > 0 and Economy.due("offline", 30) then
		RemoteGate.fire("ClaimOffline")
	end
	local zoneLimit = released and #GameData.Zones.LIST or math.min(GameData.Release.FIRST_ZONE - 1, #GameData.Zones.LIST)
	for zone = 1, zoneLimit do
		if Formulas.canClaimZone(snap.discovered, snap.indexZones, zone) and Economy.due("index" .. zone, 5) then
			RemoteGate.fire("ClaimIndexZone", zone)
			break
		end
	end
end

function Economy.stepPlaceBest(snap)
	local held = Formulas.backpackHeld(snap.creatures)
	local now = os.clock()
	if held > 0 and (held ~= Economy.placedHeld or now - Economy.placedAt >= GameData.Inferred.PlaceBestRefresh) then
		if RemoteGate.fire("PlaceBest") then
			Economy.placedHeld = held
			Economy.placedAt = now
		end
	end
end

function Economy.sellBelow(snap, limit)
	local minIndex = Formulas.rarityIndex(FarmState.selections.MinRarity)
	if not minIndex or minIndex <= 1 then
		return 0
	end
	local sent = 0
	local now = os.clock()
	for _, creature in ipairs(snap.creatures) do
		if sent >= limit then
			break
		end
		if type(creature.id) == "string" and not Formulas.isPlaced(creature) and not Formulas.isExclusive(creature.kind) and now - (Economy.sold[creature.id] or -math.huge) > 5 then
			local rarity = creature.rarity
			if not rarity then
				local info = Formulas.creatureInfo(creature.kind)
				rarity = info and info.rarity
			end
			local index = rarity and Formulas.rarityIndex(rarity)
			if index and index < minIndex and RemoteGate.fire("SellCreature", creature.id) then
				Economy.sold[creature.id] = now
				sent = sent + 1
			end
		end
	end
	return sent
end

function Economy.stepSell(snap)
	local waitAfterPlace = GameData.Inferred.SellAfterPlaceSeconds
	if (FarmState.flags.AutoPlaceBest or FarmState.flags.AutoProgress) and os.clock() - Economy.placedAt < waitAfterPlace then
		return
	end
	Economy.sellBelow(snap, GameData.Inferred.MaxSellsPerTick)
end

function Economy.stepPenTier(snap, released)
	local nextTier = Formulas.tierNext(GameData.Pens.PEN_TIERS, snap.penTier)
	if nextTier and snap.penTier < Formulas.penTierLimit(released) and snap.coins >= nextTier.price and Economy.due("pen", 5) then
		RemoteGate.fire("BuyPenTier")
	end
end

function Economy.stepRake(snap, released)
	local bestOwned = 1
	for _, index in ipairs(snap.rakes) do
		if type(index) == "number" and index > bestOwned then
			bestOwned = index
		end
	end
	for index, rake in ipairs(GameData.Rakes.RAKES) do
		if table.find(snap.rakes, index) == nil and Formulas.rakeExists(index, released) then
			if snap.coins >= rake.price and Economy.due("buyRake", 3) then
				RemoteGate.fire("BuyRake", index)
			end
			break
		end
	end
	if snap.rake ~= bestOwned and Economy.due("equipRake", 5) then
		RemoteGate.fire("EquipRake", bestOwned)
	end
end

function Economy.stepSkill(snap, released)
	local best = nil
	for _, skill in ipairs(GameData.Skills.SKILLS) do
		local price = Formulas.nextSkillPrice(snap.skills, skill, released)
		if price and snap.coins >= price and (not best or price < best.price) then
			best = skill
		end
	end
	if best and Economy.due("skill", 1) then
		RemoteGate.fire("BuySkill", best.id)
	end
end

local Orchestrator = {
	earnStreak = 0,
	served = {}
}

local progressCovered = {
	AutoThrow = true,
	AutoTrain = true,
	AutoGymUpgrade = true,
	AutoPenTier = true,
	AutoRake = true,
	AutoSkill = true,
	AutoPlaceBest = true,
	AutoClaim = true
}

local function flagOn(name)
	return FarmState.flags[name] == true or (FarmState.flags.AutoProgress == true and progressCovered[name] == true)
end

function Orchestrator.throwReady()
	local now = os.clock()
	return flagOn("AutoThrow") and now >= runtime.throwPausedUntil and now - runtime.lastThrowEnd >= FarmState.numbers.ThrowInterval
end

function Orchestrator.trainReady()
	return flagOn("AutoTrain") and os.clock() - runtime.trainCapped > 60
end

function Orchestrator.gymReady(snap, released)
	if not flagOn("AutoGymUpgrade") or not snap.hasData then
		return false
	end
	local nextTier = Formulas.tierNext(GameData.Gym.TIERS, snap.gymTier)
	return nextTier ~= nil and snap.gymTier < Formulas.gymTierLimit(released) and snap.coins >= nextTier.price and os.clock() - runtime.lastGymTry >= 10
end

function Orchestrator.throwJob()
	return {
		owner = "AutoThrow",
		priority = ActionSequencer.priorities.chain,
		target = "cycle",
		timeout = 45,
		run = function(epoch)
			runThrowCycle(epoch)
		end
	}
end

function Orchestrator.trainJob()
	return {
		owner = "AutoTrain",
		priority = ActionSequencer.priorities.chain,
		target = "cycle",
		timeout = FarmState.numbers.TrainSeconds + 30,
		run = function(epoch)
			runTrainCycle(epoch)
		end
	}
end

function Orchestrator.gymJob()
	runtime.lastGymTry = os.clock()
	return {
		owner = "AutoGymUpgrade",
		priority = ActionSequencer.priorities.chain,
		target = "cycle",
		timeout = 30,
		run = function(epoch)
			runGymUpgradeCycle(epoch)
		end
	}
end

function Orchestrator.choose(candidates)
	local best = nil
	for _, candidate in ipairs(candidates) do
		if not best or (Orchestrator.served[candidate.owner] or 0) < (Orchestrator.served[best.owner] or 0) then
			best = candidate
		end
	end
	return best
end

function Orchestrator.submitChain(snap, released)
	if #ActionSequencer.queue > 0 or ActionSequencer.current ~= nil then
		return
	end
	local ready = { earn = {}, spend = {}, unlock = {} }
	if Orchestrator.throwReady() then
		table.insert(ready.earn, { owner = "AutoThrow", make = Orchestrator.throwJob })
	end
	if Orchestrator.trainReady() then
		table.insert(ready.earn, { owner = "AutoTrain", make = Orchestrator.trainJob })
	end
	if Orchestrator.gymReady(snap, released) then
		table.insert(ready.spend, { owner = "AutoGymUpgrade", make = Orchestrator.gymJob })
	end
	local picked = nil
	local pickedCategory = nil
	if Orchestrator.earnStreak >= GameData.Inferred.EarnStreakLimit and #ready.spend > 0 then
		picked = Orchestrator.choose(ready.spend)
		pickedCategory = "spend"
	else
		for _, category in ipairs(GameData.Priority) do
			if #ready[category] > 0 then
				picked = Orchestrator.choose(ready[category])
				pickedCategory = category
				break
			end
		end
	end
	if not picked then
		return
	end
	Orchestrator.served[picked.owner] = (Orchestrator.served[picked.owner] or 0) + 1
	Orchestrator.earnStreak = pickedCategory == "earn" and Orchestrator.earnStreak + 1 or 0
	ActionSequencer.submit(picked.make())
end

function Orchestrator.tick()
	if unloaded then
		return
	end
	connectSignals()
	local snap = Economy.snapshot()
	local released = isReleased()
	if snap.hasData then
		if flagOn("AutoClaim") then
			Economy.stepClaims(snap, released)
		end
		if flagOn("AutoPlaceBest") then
			Economy.stepPlaceBest(snap)
		end
		if FarmState.flags.AutoSell then
			Economy.stepSell(snap)
		end
		if flagOn("AutoPenTier") then
			Economy.stepPenTier(snap, released)
		end
		if flagOn("AutoRake") then
			Economy.stepRake(snap, released)
		end
		if flagOn("AutoSkill") then
			Economy.stepSkill(snap, released)
		end
	end
	Orchestrator.submitChain(snap, released)
	FarmState.status.economy = snap.hasData and ("Coins " .. Formulas.commas(snap.coins)) or "No data"
end

local AnimationSkipEngine = {
	original = {},
	applied = {},
	pendingRemote = {}
}

function AnimationSkipEngine.settings()
	return liveModule("Settings", GameData.Paths.ClientSettings)
end

function AnimationSkipEngine.write(settings, key, value)
	pcall(settings.set, key, value)
	AnimationSkipEngine.pendingRemote[key] = value
end

function AnimationSkipEngine.flush()
	for key, value in pairs(AnimationSkipEngine.pendingRemote) do
		if RemoteGate.fire("SetSetting", key, value) then
			AnimationSkipEngine.pendingRemote[key] = nil
		end
		break
	end
end

function AnimationSkipEngine.step()
	local settings = AnimationSkipEngine.settings()
	if not settings or type(settings.get) ~= "function" or type(settings.set) ~= "function" then
		FarmState.status.animation = "Game settings module not found"
		return
	end
	local activeCount = 0
	for _, category in ipairs(GameData.Animations.Categories) do
		local key = category.key
		local desired = FarmState.AnimSkip[key] == true
		if desired and not AnimationSkipEngine.applied[key] then
			local current = settings.get(key)
			if type(current) == "boolean" then
				AnimationSkipEngine.original[key] = current
				AnimationSkipEngine.applied[key] = true
				if current ~= category.target then
					AnimationSkipEngine.write(settings, key, category.target)
				end
			end
		elseif not desired and AnimationSkipEngine.applied[key] then
			AnimationSkipEngine.applied[key] = nil
			local original = AnimationSkipEngine.original[key]
			AnimationSkipEngine.original[key] = nil
			if type(original) == "boolean" and settings.get(key) ~= original then
				AnimationSkipEngine.write(settings, key, original)
			end
		end
		if AnimationSkipEngine.applied[key] then
			activeCount = activeCount + 1
		end
	end
	AnimationSkipEngine.flush()
	FarmState.status.animation = activeCount > 0 and (tostring(activeCount) .. " game settings changed") or "All animations at original settings"
end

function AnimationSkipEngine.restoreAll()
	local settings = AnimationSkipEngine.settings()
	if not settings then
		return
	end
	RemoteGate.allowUnloaded = true
	for key, original in pairs(AnimationSkipEngine.original) do
		if type(original) == "boolean" then
			pcall(settings.set, key, original)
			RemoteGate.lastFire.SetSetting = nil
			RemoteGate.fire("SetSetting", key, original)
		end
	end
	RemoteGate.allowUnloaded = false
	table.clear(AnimationSkipEngine.original)
	table.clear(AnimationSkipEngine.applied)
end

onCleanup(AnimationSkipEngine.restoreAll)

track(player.Idled:Connect(function()
	if not FarmState.flags.AntiAfk then
		return
	end
	pcall(function()
		local virtualUser = game:GetService("VirtualUser")
		virtualUser:CaptureController()
		virtualUser:ClickButton2(Vector2.new(0, 0))
	end)
end))
local function firstOption(value)
	if type(value) == "table" then
		return value[1]
	end
	return value
end

local function numberValue(value, fallback)
	local number = tonumber(value)
	if number == nil or number ~= number then
		return fallback
	end
	return number
end

local function makeParagraph(tab, title, description)
	local ok, first, _, third, fourth = pcall(function()
		return tab:CreateParagraph({ Title = title, Content = "No data", Description = description })
	end)
	local function setText(text)
		pcall(function()
			if typeof(third) == "Instance" and third:IsA("TextLabel") then
				third.Text = text
			elseif type(fourth) == "table" then
				if type(fourth.SetContent) == "function" then
					fourth.SetContent(fourth, text)
				elseif type(fourth.Set) == "function" then
					fourth.Set(fourth, nil, text)
				end
			elseif type(first) == "table" and type(first.Set) == "function" then
				first.Set(first, text)
			end
		end)
	end
	return setText, ok
end

local function addToggle(tab, name, description, flag, key, group)
	local control = tab:CreateToggle({
		Name = name,
		Description = description,
		Flag = "RTK_" .. flag,
		CurrentValue = group[key] == true,
		Callback = function(value)
			group[key] = value == true
		end
	})
	return control
end

local function addSlider(tab, name, description, flag, range, increment, suffix, key)
	return tab:CreateSlider({
		Name = name,
		Description = description,
		Flag = "RTK_" .. flag,
		Range = range,
		Increment = increment,
		Suffix = suffix,
		CurrentValue = FarmState.numbers[key],
		Callback = function(value)
			FarmState.numbers[key] = numberValue(value, FarmState.numbers[key])
		end
	})
end

local function rarityNames()
	local names = {}
	for _, name in ipairs(GameData.RarityOrder) do
		table.insert(names, name)
	end
	return names
end

local function destinationOptions()
	local options = { "Throw Zone", "Own Gym", "Gym Upgrade Pad", "Sell Stand", "Skill Stand" }
	for index = 1, #GameData.Zones.LIST do
		table.insert(options, "Zone " .. index .. " " .. GameData.Zones.LIST[index].name)
	end
	return options
end

local function destinationPosition(name)
	if name == "Throw Zone" then
		local zone = Workspace:FindFirstChild(GameData.Paths.ThrowZone)
		return zone and zone:IsA("BasePart") and zone.Position + Vector3.new(0, 3, 0) or nil
	elseif name == "Own Gym" or name == "Gym Upgrade Pad" then
		local pen = findOwnPen()
		local key = name == "Own Gym" and GameData.Paths.GymHitbox or GameData.Paths.GymPad
		local part = pen and resolve(pen, GameData.Paths.Gym, key)
		return part and part:IsA("BasePart") and MovementEngine.stand(part.Position) or nil
	elseif name == "Sell Stand" or name == "Skill Stand" then
		local path = name == "Sell Stand" and GameData.Paths.SellStand or GameData.Paths.SkillStand
		local part = resolvePath(Workspace, path)
		return part and part:IsA("BasePart") and MovementEngine.stand(part.Position) or nil
	end
	local index = tonumber(string.match(name, "^Zone (%d+)"))
	if index then
		local zones = Workspace:FindFirstChild(GameData.Paths.Zones)
		local floor = zones and resolve(zones, "Zone" .. index, GameData.Paths.ZoneFloor)
		return floor and floor:IsA("BasePart") and MovementEngine.stand(floor.Position + Vector3.new(0, floor.Size.Y / 2, 0)) or nil
	end
	return nil
end

local function sortedPairsText(entries)
	table.sort(entries, function(first, second)
		return string.lower(first.name) < string.lower(second.name)
	end)
	local lines = {}
	for _, entry in ipairs(entries) do
		table.insert(lines, entry.name .. ": " .. entry.text)
	end
	return table.concat(lines, "\n")
end

local function valueText(value)
	if type(value) == "number" then
		return Formulas.commas(value)
	end
	return tostring(value)
end

local function collectStatistics()
	local leaders = {}
	local folder = player:FindFirstChild("leaderstats")
	if folder then
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("ValueBase") then
				table.insert(leaders, { name = child.Name, text = valueText(child.Value) })
			end
		end
	end
	local attributes = {}
	for name, value in pairs(player:GetAttributes()) do
		table.insert(attributes, { name = name, text = valueText(value) })
	end
	local leaderText = #leaders > 0 and sortedPairsText(leaders) or "No data"
	local attributeText = #attributes > 0 and sortedPairsText(attributes) or "No data"
	return leaderText, attributeText
end

local function nextGoalText()
	local snap = Economy.snapshot()
	if not snap.hasData then
		return "No data"
	end
	local released = isReleased()
	local lines = {}
	local gymNext = Formulas.tierNext(GameData.Gym.TIERS, snap.gymTier)
	if gymNext and snap.gymTier < Formulas.gymTierLimit(released) then
		table.insert(lines, "Gym tier " .. tostring(gymNext.name) .. ": " .. Formulas.commas(gymNext.price) .. " coins")
	end
	local penNext = Formulas.tierNext(GameData.Pens.PEN_TIERS, snap.penTier)
	if penNext and snap.penTier < Formulas.penTierLimit(released) then
		table.insert(lines, "Pen tier " .. tostring(penNext.name) .. ": " .. Formulas.commas(penNext.price) .. " coins")
	end
	for index, rake in ipairs(GameData.Rakes.RAKES) do
		if table.find(snap.rakes, index) == nil and Formulas.rakeExists(index, released) then
			table.insert(lines, "Rake " .. tostring(rake.name) .. ": " .. Formulas.commas(rake.price) .. " coins")
			break
		end
	end
	local cheapest = nil
	for _, skill in ipairs(GameData.Skills.SKILLS) do
		local price = Formulas.nextSkillPrice(snap.skills, skill, released)
		if price and (not cheapest or price < cheapest.price) then
			cheapest = { id = skill.id, price = price }
		end
	end
	if cheapest then
		table.insert(lines, "Skill " .. cheapest.id .. ": " .. Formulas.commas(cheapest.price) .. " coins")
	end
	if #lines == 0 then
		return "Everything available is owned"
	end
	table.insert(lines, 1, "Coins: " .. Formulas.commas(snap.coins))
	return table.concat(lines, "\n")
end

local function stopAll()
	for key in pairs(FarmState.flags) do
		if key ~= "MaxPower" and key ~= "TeleportToZone" and key ~= "ShowMarker" and key ~= "UsePathfinding" then
			FarmState.flags[key] = false
		end
	end
	MovementEngine.cancel()
	for _, toggle in pairs(Live.Toggles or {}) do
		pcall(function()
			toggle.Set(false)
		end)
	end
	pcall(function()
		RemoteGate.fire("StopLifting")
	end)
end

Live.Toggles = {}

local function trackedToggle(tab, name, description, flag, key, group)
	local control = addToggle(tab, name, description, flag, key, group)
	Live.Toggles[flag] = control
	return control
end

local function buildStatistics(tab)
	tab:CreateSection("Live Statistics")
	local setLeaders = makeParagraph(tab, "Leaderstats", "Live values from the leaderstats folder, sorted alphabetically")
	local setAttributes = makeParagraph(tab, "Player Attributes", "Live attributes set on your player, sorted alphabetically")
	local watched = {}
	local function watch(instance)
		if watched[instance] then
			return
		end
		watched[instance] = true
		if instance:IsA("ValueBase") then
			track(instance.Changed:Connect(function()
				runtime.statsDirty = true
			end))
		end
	end
	local function watchFolder()
		local folder = player:FindFirstChild("leaderstats")
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				watch(child)
			end
			if not watched[folder] then
				watched[folder] = true
				track(folder.ChildAdded:Connect(function(child)
					watch(child)
					runtime.statsDirty = true
				end))
				track(folder.ChildRemoved:Connect(function()
					runtime.statsDirty = true
				end))
			end
		end
	end
	track(player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			watchFolder()
			runtime.statsDirty = true
		end
	end))
	track(player.AttributeChanged:Connect(function()
		runtime.statsDirty = true
	end))
	watchFolder()
	setLoop("Statistics", function()
		return not unloaded
	end, function()
		return 0.75
	end, function()
		if not runtime.statsDirty then
			return
		end
		runtime.statsDirty = false
		watchFolder()
		local leaders, attributes = collectStatistics()
		setLeaders(leaders)
		setAttributes(attributes)
	end)
end

local function buildThrowing(tab)
	tab:CreateSection("Auto Throw")
	trackedToggle(tab, "Auto Throw", "Runs the full throw cycle: throw, rake home, then catch confirmation", "AutoThrow", "AutoThrow", FarmState.flags)
	trackedToggle(tab, "Max Power", "Always throws with full power 1", "MaxPower", "MaxPower", FarmState.flags)
	trackedToggle(tab, "Teleport To Throw Zone", "Moves to the throw zone with a teleport before throwing", "TeleportToZone", "TeleportToZone", FarmState.flags)
	tab:CreateSection("Timing")
	addSlider(tab, "Manual Power", "Throw power used when Max Power is off", "ManualPower", { 0.1, 1 }, 0.05, "", "ManualPower")
	addSlider(tab, "Throw Interval", "Minimum seconds between throw cycles", "ThrowInterval", { math.max(GameData.Throwing.START_COOLDOWN, RemoteSchema.Throw.minInterval), 30 }, 0.5, " s", "ThrowInterval")
	addSlider(tab, "Flight Margin", "Extra seconds to wait after the computed flight time before reporting the rake home", "FlightMargin", { 0, 5 }, 0.25, " s", "FlightMargin")
	addSlider(tab, "Reveal Delay", "Seconds to wait after the catch result before confirming the catch", "RevealDelay", { 0, 20 }, 0.5, " s", "RevealDelay")
	tab:CreateSection("Status")
	local setStatus = makeParagraph(tab, "Throw Status", "Current state of the throw cycle")
	setLoop("ThrowStatus", function()
		return not unloaded
	end, function()
		return 0.75
	end, function()
		setStatus("State: " .. FarmState.status.throw .. "\nThrows this session: " .. Formulas.commas(runtime.throwCount) .. "\nCurrent job: " .. FarmState.current)
	end)
end

local function buildTraining(tab)
	tab:CreateSection("Gym")
	trackedToggle(tab, "Auto Train", "Walks to your gym and lifts for the set time, then stops lifting", "AutoTrain", "AutoTrain", FarmState.flags)
	trackedToggle(tab, "Auto Gym Upgrade", "Steps on the gym upgrade pad when you can afford the next gym tier", "AutoGymUpgrade", "AutoGymUpgrade", FarmState.flags)
	addSlider(tab, "Train Seconds", "How long each training session lasts", "TrainSeconds", { 5, 120 }, 5, " s", "TrainSeconds")
	tab:CreateSection("Status")
	local setStatus = makeParagraph(tab, "Training Status", "Current state of training and gym upgrades")
	setLoop("TrainStatus", function()
		return not unloaded
	end, function()
		return 0.75
	end, function()
		local tier = dataGet("gymTier")
		local nextTier = type(tier) == "number" and Formulas.tierNext(GameData.Gym.TIERS, tier)
		local text = "Training: " .. FarmState.status.train .. "\nGym: " .. FarmState.status.gym
		if type(tier) == "number" then
			local current = Formulas.tierAt(GameData.Gym.TIERS, tier)
			text = text .. "\nGym tier: " .. tostring(current.name)
			if nextTier then
				text = text .. "\nNext gym price: " .. Formulas.commas(nextTier.price)
			end
		end
		setStatus(text)
	end)
end

local function buildCreatures(tab)
	tab:CreateSection("Pen")
	trackedToggle(tab, "Auto Place Best", "Fires the game's place best action whenever new animals are in your backpack", "AutoPlaceBest", "AutoPlaceBest", FarmState.flags)
	tab:CreateSection("Selling")
	local dropdown = tab:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Auto Sell sells unplaced animals below this rarity",
		Options = rarityNames(),
		CurrentOption = { FarmState.selections.MinRarity },
		MultipleOptions = false,
		Flag = "RTK_MinRarity",
		Callback = function(value)
			local name = firstOption(value)
			if Formulas.rarityIndex(name) then
				FarmState.selections.MinRarity = name
			end
		end
	})
	Live.RarityDropdown = dropdown
	trackedToggle(tab, "Auto Sell", "Sells unplaced animals that are below the minimum rarity", "AutoSell", "AutoSell", FarmState.flags)
	tab:CreateButton({
		Name = "Sell All",
		Description = "Fires the game's sell all action once after you confirm",
		Interact = "Sell",
		Callback = function()
			local function perform()
				if not RemoteGate.fire("SellAll") then
					notify("Sell All", "Could not send now, try again in a moment")
				end
			end
			local ok = pcall(function()
				Gui:ConfirmationAction({
					Title = "Sell All",
					Message = "Sell every unplaced animal that the game allows?",
					ConfirmText = "Sell",
					CancelText = "Cancel",
					OnConfirm = perform,
					OnCancel = function() end
				})
			end)
			if not ok then
				pcall(function()
					Window:ConfirmationAction({
						Title = "Sell All",
						Message = "Sell every unplaced animal that the game allows?",
						ConfirmText = "Sell",
						CancelText = "Cancel",
						OnConfirm = perform,
						OnCancel = function() end
					})
				end)
			end
		end
	})
	tab:CreateSection("Backpack")
	local setPack = makeParagraph(tab, "Backpack", "Held animals against capacity")
	setLoop("PackStatus", function()
		return not unloaded
	end, function()
		return 1
	end, function()
		local creatures = dataGet("creatures")
		local owned = dataGet("skills") or {}
		if type(creatures) ~= "table" then
			setPack("No data")
			return
		end
		setPack("Held: " .. Formulas.commas(Formulas.backpackHeld(creatures)) .. " of " .. Formulas.commas(Formulas.backpackCapacity(owned)))
	end)
end

local function buildUpgrades(tab)
	tab:CreateSection("Purchases")
	trackedToggle(tab, "Auto Pen Tier", "Buys the next pen tier when you can afford it", "AutoPenTier", "AutoPenTier", FarmState.flags)
	trackedToggle(tab, "Auto Rake", "Buys the next rake and equips the best one you own", "AutoRake", "AutoRake", FarmState.flags)
	trackedToggle(tab, "Auto Skill", "Buys the cheapest skill you can afford that is in reach", "AutoSkill", "AutoSkill", FarmState.flags)
	tab:CreateSection("Unverified")
	tab:CreateButton({
		Name = "Boost Offers",
		Description = "Unverified: needs more data",
		Interact = "Info",
		Callback = function()
			notify("Boost Offers", "Unverified: needs more data")
		end
	})
	tab:CreateButton({
		Name = "Throw Egg",
		Description = "Unverified: needs more data",
		Interact = "Info",
		Callback = function()
			notify("Throw Egg", "Unverified: needs more data")
		end
	})
end

local function buildRewards(tab)
	tab:CreateSection("Claims")
	trackedToggle(tab, "Auto Claim", "Claims daily reward, ready playtime gifts, offline earnings and complete index zones", "AutoClaim", "AutoClaim", FarmState.flags)
	tab:CreateButton({
		Name = "Claim Daily",
		Description = "Claims the daily reward if it is available",
		Interact = "Claim",
		Callback = function()
			if not Formulas.dailyClaimable(Economy.snapshot(), serverNow()) then
				notify("Claim Daily", "Not available right now")
				return
			end
			RemoteGate.fire("ClaimDaily")
		end
	})
	tab:CreateButton({
		Name = "Claim Playtime Gifts",
		Description = "Claims the first playtime gift that is ready",
		Interact = "Claim",
		Callback = function()
			local snap = Economy.snapshot()
			for index = 1, #GameData.PlaytimeGifts.GIFTS do
				if Formulas.giftReady(snap, index, serverNow()) then
					RemoteGate.fire("ClaimPlaytimeGift", index)
					return
				end
			end
			notify("Claim Playtime Gifts", "No gift is ready")
		end
	})
	tab:CreateSection("Codes")
	tab:CreateInput({
		Name = "Code",
		Description = "Code to redeem, up to " .. GameData.Codes.MAX_LENGTH .. " characters",
		PlaceholderText = "Enter code",
		RemoveTextAfterFocusLost = false,
		Flag = "RTK_Code",
		Callback = function(value)
			FarmState.selections.Code = tostring(value or "")
		end
	})
	tab:CreateButton({
		Name = "Redeem Code",
		Description = "Sends the entered code to the game",
		Interact = "Redeem",
		Callback = function()
			local code = string.sub(FarmState.selections.Code or "", 1, GameData.Codes.MAX_LENGTH)
			if code == "" then
				notify("Redeem Code", "Enter a code first")
				return
			end
			RemoteGate.fire("RedeemCode", code)
		end
	})
end

local function buildAnimations(tab)
	tab:CreateSection("Game Settings")
	local toggles = {}
	for _, category in ipairs(GameData.Animations.Categories) do
		local flag = "Anim_" .. category.key
		toggles[category.key] = tab:CreateToggle({
			Name = category.title,
			Description = category.description,
			Flag = "RTK_" .. flag,
			CurrentValue = false,
			Callback = function(value)
				FarmState.AnimSkip[category.key] = value == true
			end
		})
	end
	tab:CreateButton({
		Name = "Restore Animations",
		Description = "Turns every option off and puts your game settings back to their original values",
		Interact = "Restore",
		Callback = function()
			for key, toggle in pairs(toggles) do
				FarmState.AnimSkip[key] = false
				pcall(function()
					toggle.Set(false)
				end)
			end
		end
	})
	local setStatus = makeParagraph(tab, "Animation Status", "Current state of the animation settings")
	setLoop("AnimationStatus", function()
		return not unloaded
	end, function()
		return 1
	end, function()
		setStatus(FarmState.status.animation)
	end)
	setLoop("AnimationSkip", function()
		return not unloaded
	end, function()
		return 0.25
	end, AnimationSkipEngine.step)
end

local function buildTeleport(tab)
	tab:CreateSection("Movement")
	tab:CreateDropdown({
		Name = "Movement Method",
		Description = "How the character travels to a destination",
		Options = { "Click To Move", "Teleport", "Tween" },
		CurrentOption = { FarmState.selections.MovementMethod },
		MultipleOptions = false,
		Flag = "RTK_MovementMethod",
		Callback = function(value)
			local name = firstOption(value)
			if name == "Click To Move" or name == "Teleport" or name == "Tween" then
				FarmState.selections.MovementMethod = name
			end
		end
	})
	trackedToggle(tab, "Click Destination", "Click or tap the world to move to that point", "ClickDestination", "ClickDestination", FarmState.flags)
	tab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Shows a neon marker at the clicked destination",
		Flag = "RTK_ShowMarker",
		CurrentValue = FarmState.flags.ShowMarker,
		Callback = function(value)
			FarmState.flags.ShowMarker = value == true
		end
	})
	tab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Computes a path for Click To Move when possible",
		Flag = "RTK_UsePathfinding",
		CurrentValue = FarmState.flags.UsePathfinding,
		Callback = function(value)
			FarmState.flags.UsePathfinding = value == true
		end
	})
	addSlider(tab, "Tween Speed Multiplier", "Multiplies your walk speed to set the tween duration", "TweenMultiplier", { 0.25, 4 }, 0.05, "x", "TweenMultiplier")
	addSlider(tab, "Arrival Distance", "How close counts as arrived for Click To Move", "ArrivalDistance", { 1, 15 }, 0.5, " studs", "ArrivalDistance")
	addSlider(tab, "Move Timeout", "Maximum seconds one move may take", "MoveTimeout", { 3, 60 }, 1, " s", "MoveTimeout")
	tab:CreateSection("Destinations")
	tab:CreateDropdown({
		Name = "Destination",
		Description = "Place to travel to with Move To Selected",
		Options = destinationOptions(),
		CurrentOption = { FarmState.selections.Destination },
		MultipleOptions = false,
		Flag = "RTK_Destination",
		Callback = function(value)
			local name = firstOption(value)
			if type(name) == "string" then
				FarmState.selections.Destination = name
			end
		end
	})
	tab:CreateButton({
		Name = "Move To Selected",
		Description = "Travels to the selected destination using the chosen movement method",
		Interact = "Go",
		Callback = function()
			local name = FarmState.selections.Destination
			local position = destinationPosition(name)
			if not position then
				notify("Move To Selected", "Destination not found")
				return
			end
			ActionSequencer.submit({
				owner = "ManualMove",
				priority = ActionSequencer.priorities.manual,
				target = name,
				keepPosition = true,
				timeout = FarmState.numbers.MoveTimeout + 5,
				run = function(epoch)
					MovementEngine.moveTo(position, { epoch = epoch })
				end
			})
		end
	})
	tab:CreateButton({
		Name = "Cancel Movement",
		Description = "Stops the current move and clears queued actions",
		Interact = "Cancel",
		Callback = function()
			MovementEngine.cancel()
		end
	})
	local setStatus = makeParagraph(tab, "Movement Status", "Current movement state")
	setLoop("MovementStatus", function()
		return not unloaded
	end, function()
		return 1
	end, function()
		setStatus(FarmState.status.movement .. "\nJob: " .. FarmState.current .. "\nQueued: " .. #ActionSequencer.queue)
	end)
end

local function buildProgress(tab)
	tab:CreateSection("Auto Progress")
	trackedToggle(tab, "Auto Progress", "Turns on throwing, training, gym upgrades, purchases, placing and claims together", "AutoProgress", "AutoProgress", FarmState.flags)
	tab:CreateSection("Goals")
	local setGoal = makeParagraph(tab, "Next Goal", "Prices of the next purchases from the game data")
	local setStatus = makeParagraph(tab, "Progress Status", "Economy and automation state")
	setLoop("ProgressStatus", function()
		return not unloaded
	end, function()
		return 1
	end, function()
		setGoal(nextGoalText())
		setStatus("Economy: " .. FarmState.status.economy .. "\nJob: " .. FarmState.current)
	end)
end

local function buildUtils(tab)
	tab:CreateSection("Safety")
	trackedToggle(tab, "Anti AFK", "Prevents the idle kick by simulating input when the game reports idle", "AntiAfk", "AntiAfk", FarmState.flags)
	tab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns every automation off, cancels movement and stops lifting",
		Interact = "Stop",
		Callback = stopAll
	})
end

local function startOrchestrator()
	setLoop("Orchestrator", function()
		return not unloaded
	end, function()
		return 0.3
	end, function()
		local any = false
		for key, value in pairs(FarmState.flags) do
			if value and key ~= "MaxPower" and key ~= "TeleportToZone" and key ~= "ShowMarker" and key ~= "UsePathfinding" and key ~= "ClickDestination" and key ~= "AntiAfk" then
				any = true
				break
			end
		end
		if any then
			Orchestrator.tick()
		end
	end)
end

local function buildTab(name, builder)
	local ok, result = pcall(function()
		local tab = Window:CreateTab(name, 4483362458)
		Handle.Tabs[name] = tab
		builder(tab)
		return tab
	end)
	if not ok then
		notify("Setup Failed", name .. " could not be built")
		return nil
	end
	return result
end

local function setup()
	local order = {
		{ "Statistics", buildStatistics },
		{ "Throwing", buildThrowing },
		{ "Training", buildTraining },
		{ "Creatures", buildCreatures },
		{ "Upgrades", buildUpgrades },
		{ "Rewards", buildRewards },
		{ "Animations", buildAnimations },
		{ "Teleport", buildTeleport },
		{ "Progress", buildProgress },
		{ "Utils", buildUtils }
	}
	for _, entry in ipairs(order) do
		buildTab(entry[1], entry[2])
	end
	Handle.Tab = Handle.Tabs.Throwing or Handle.Tabs.Statistics
	local ok = pcall(connectSignals)
	if not ok then
		notify("Setup Failed", "Throw signals could not connect")
	end
	pcall(startOrchestrator)
end

local setupOk = pcall(setup)
if not setupOk then
	notify("Setup Failed", "Framework setup stopped early")
end
if not Handle.Tab then
	Handle.Tab = Handle.Tabs.Statistics
end

return Handle
end

return Framework