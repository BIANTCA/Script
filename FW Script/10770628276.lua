local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local connections = {}
	local statConnections = {}
	local generations = {}
	local lastFire = {}
	local missingNotified = {}
	local notifyThrottle = {}
	local resolvedRemotes = {}
	local automationToggles = {}
	local schedulerQueue = {}
	local jobKeys = {}
	local currentJob = nil
	local originPosition = nil
	local activeTween = nil
	local markerPart = nil
	local characterRegistrations = {}
	local originalWalkSpeed = nil
	local leaderstatsFolder = nil
	local statsDirty = true
	local lastChestPickup = 0
	local leaderstatsController = nil
	local attributesController = nil
	local farmStatusController = nil
	local nextGoalController = nil
	local worldController = nil

	local state = {
		running = true,
		constructed = false,
		master = false,
		flags = {AutoLoot = false, AutoChest = false, AutoUnlock = false, AutoAbilities = false},
		lootDelay = 0.25,
		minimumRarity = "Basic",
		selectedAbility = "HappyChef",
		abilitySelection = {},
		money = nil,
		loot = nil,
		cashMult = nil,
		chestPrice = nil,
		forceOpen = false,
		collected = {},
		totalCount = 0,
		lastBoat = nil,
		movementMethod = "Teleport",
		clickDestination = false,
		showMarker = true,
		usePathfinding = false,
		tweenSpeed = 60,
		arrivalDistance = 4,
		moveTimeout = 12,
		selectedTarget = "Home Plot",
		traderThreshold = 1.3,
		employeeDesired = {},
		muteMusic = false,
		antiAfk = false,
		walkSpeedEnabled = false,
		walkSpeedValue = 16,
	}

	local GameData = {}
	GameData.Helper = {
		LootLifetime = 120,
		oreMultActivationCount = 5,
		MONEY_UI_UNLOCK_AT = 50,
		GREETER_MULT = 1.5,
		TRADER_DEFAULT = 1.3,
		TRADER_MIN = 0.6,
		TRADER_MAX = 1.5,
	}
	GameData.CashColors = {
		cashColorYes = Color3.fromRGB(143, 255, 95),
		cashColorNo = Color3.fromRGB(255, 107, 107),
		cashColorLoot = Color3.fromRGB(220, 255, 199),
	}
	GameData.Gamepasses = {
		GAMEPASS_DOUBLELOOT = 2032454370,
		GAMEPASS_AUTOMONEY = 2032442379,
		GAMEPASS_AUTOLOOT = 2032640355,
		GAMEPASS_FISHTRADER = 2058360112,
		GAMEPASS_SOUSCHEF = 2061376793,
		GAMEPASS_GREETER = 2058492091,
	}
	GameData.Employees = {
		Cashier = {key = "Cashier", pass = "GAMEPASS_AUTOMONEY", attr = "GP_AutoMoney", card = "AutoMoney", name = "Cashier", desc = "Collects money for you"},
		DeckHand = {key = "DeckHand", pass = "GAMEPASS_AUTOLOOT", attr = "GP_AutoLoot", card = "AutoLoot", name = "Deck Hand", desc = "Collects fish for you"},
		Manager = {key = "Manager", pass = "GAMEPASS_DOUBLELOOT", attr = "GP_DoubleLoot", card = "DoubleLoot", name = "Manager", desc = "Twice as many fish per catch"},
		FishTrader = {key = "FishTrader", pass = "GAMEPASS_FISHTRADER", attr = "GP_FishTrader", card = "FishTrader", name = "Fish Trader", desc = "Deposits fish at target price"},
		SousChef = {key = "SousChef", pass = "GAMEPASS_SOUSCHEF", attr = "GP_SousChef", card = "SousChef", name = "Sous Chef", desc = "Doubles your chef skill"},
		Greeter = {key = "Greeter", pass = "GAMEPASS_GREETER", attr = "GP_Greeter", card = "Greeter", name = "Greeter", desc = "Customers spend 1.5x more"},
	}
	GameData.EmployeeOrder = {"Cashier", "DeckHand", "Manager", "FishTrader", "SousChef", "Greeter"}
	GameData.RarityOrder = {"Basic", "Rare", "Epic", "Legendary", "Mythic", "Secret"}
	GameData.RarityColors = {
		Color3.fromRGB(198, 182, 163),
		Color3.fromRGB(84, 154, 239),
		Color3.fromRGB(191, 94, 204),
		Color3.fromRGB(230, 162, 27),
		Color3.fromRGB(249, 68, 68),
		Color3.fromRGB(0, 242, 255),
	}
	GameData.BoatNames = {"Basic Boat", "Rare Boat", "Epic Boat", "Legendary Boat", "Mythic Boat", "Secret Boat"}
	GameData.ChestLootTables = {
		Chest1 = {Unit4 = 75, Unit5 = 20, Unit6 = 5},
		Chest2 = {Unit7 = 75, Unit8 = 20, Unit9 = 5},
		Chest3 = {Unit10 = 75, Unit11 = 20, Unit12 = 5},
		Chest4 = {Unit13 = 65, Unit14 = 25, Unit15 = 8, Unit16 = 2},
		Chest5 = {Unit17 = 65, Unit18 = 25, Unit19 = 8, Unit20 = 2},
		Chest6 = {Unit21 = 65, Unit22 = 25, Unit23 = 8, Unit24 = 2},
	}
	GameData.NumberSuffixes = {"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No"}
	GameData.SuffixIndex = {[""] = 0, K = 1, M = 2, B = 3, T = 4, Qa = 5, Qi = 6, Sx = 7, Sp = 8, Oc = 9, No = 10}
	GameData.Boat = {
		QUEUE_MAX = 3,
		QUEUE_TIME = 115,
		SPEED = 24,
		LEAVE_SPEED = 9,
		LEAVE_TIME = 26,
		ROLL_TIME = 2.2,
		REVEAL_HOLD = 0.7,
		SILHOUETTE_SWAP = 0.45,
		SILHOUETTE_COLOR = Color3.new(1, 1, 1),
		SILHOUETTE_MATERIAL = Enum.Material.ForceField,
		SILHOUETTE_TRANSPARENCY = 0,
		HIRE_LEAVE_DELAY = 3.5,
		WATER_Y = -1.5,
		DOCK_EDGE_Z = 62.9,
		DOCK_TOP_Y = 0.3,
		LADDER_X = 226,
		STEP_OFF_X = 230,
		BERTH_X = 228,
		QUEUE_GAP = 8,
		SPINE_X = 244,
		FEET = 4.03,
	}
	GameData.Kitchen = {
		BELT_SPEED = 6,
		BELT_X = 126,
		R = 1.8,
		Z0 = -35,
		Z1 = 32,
		AISLE_X = 114,
		SEAT_X = 115.2,
		WALK_SPEED = 9,
		MAX_SEATS = 12,
		CHEF_X = 133,
		CHEF_Z = -6,
		CHEF_SPEED = 10,
		CHEF_PLACE_TIME = 2.4,
		DROP_AHEAD = 4.5,
		EAT_TIME = 2.4,
		CHECKOUT_X = 117.6,
		CHECKOUT_Z = 43.7,
		PAY_PAUSE = 1,
		POT_CAP = 25,
		DISH_X = 120.3,
		DISH_Y = 4.2,
		SPAWN_GAP_MIN = 3,
		SPAWN_GAP_MAX = 8,
		WANT_MIN = 1,
		WANT_MAX = 3,
		LOOKAHEAD = 60,
		DISPATCH_GAP = 2.5,
		MAX_PLATES = 6,
	}
	GameData.Kitchen.SEG = GameData.Kitchen.Z1 - GameData.Kitchen.Z0
	GameData.Kitchen.TURN = math.pi * GameData.Kitchen.R
	GameData.Kitchen.LOOP = 2 * GameData.Kitchen.SEG + 2 * GameData.Kitchen.TURN
	GameData.Kitchen.FRONT_LANE = GameData.Kitchen.BELT_X - GameData.Kitchen.R
	GameData.Kitchen.CHEF_S = GameData.Kitchen.CHEF_Z - GameData.Kitchen.Z0
	GameData.DayCycle = {
		EPOCH = 1767225600,
		DAY_LENGTH = 960,
		START_HOUR = 6,
		CLOCK_STEP = 10,
		BASE_SATURATION = 0.5,
		DAY_NAMES = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"},
		DAY_FULL_NAMES = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"},
	}
	GameData.LightingKeyframes = {
		{hour = 0, clock = 0.5, brightness = 0.9, exposure = 0, ccBright = 0.06, stars = 3000, ambient = Color3.fromRGB(122, 126, 165), outdoor = Color3.fromRGB(128, 134, 175), shift = Color3.fromRGB(50, 60, 100), tint = Color3.fromRGB(214, 222, 255), atmos = Color3.fromRGB(70, 80, 125), decay = Color3.fromRGB(45, 50, 95)},
		{hour = 5, clock = 5, brightness = 0.9, exposure = 0.1, sat = 0.35, ccBright = 0.05, stars = 1500, ambient = Color3.fromRGB(126, 127, 160), outdoor = Color3.fromRGB(130, 132, 166), shift = Color3.fromRGB(55, 60, 95), tint = Color3.fromRGB(218, 222, 250), atmos = Color3.fromRGB(85, 88, 125), decay = Color3.fromRGB(60, 60, 100)},
		{hour = 6.5, clock = 6.8, brightness = 1.25, exposure = 0, sat = 0.25, ccBright = 0.03, stars = 0, ambient = Color3.fromRGB(146, 136, 140), outdoor = Color3.fromRGB(144, 134, 138), shift = Color3.fromRGB(75, 66, 58), tint = Color3.fromRGB(246, 238, 232), atmos = Color3.fromRGB(225, 200, 186), decay = Color3.fromRGB(170, 140, 145)},
		{hour = 9, clock = 10, brightness = 1.75, exposure = 0, ccBright = 0.06, stars = 0, ambient = Color3.fromRGB(145, 134, 139), outdoor = Color3.fromRGB(138, 132, 140), shift = Color3.fromRGB(85, 79, 67), tint = Color3.fromRGB(255, 248, 240), atmos = Color3.fromRGB(249, 226, 204), decay = Color3.fromRGB(196, 150, 160)},
		{hour = 16, clock = 14.5, brightness = 1.75, exposure = 0, ccBright = 0.06, stars = 0, ambient = Color3.fromRGB(145, 134, 139), outdoor = Color3.fromRGB(138, 132, 140), shift = Color3.fromRGB(85, 79, 67), tint = Color3.fromRGB(255, 248, 240), atmos = Color3.fromRGB(249, 226, 204), decay = Color3.fromRGB(196, 150, 160)},
		{hour = 18.3, clock = 17.3, brightness = 1.25, exposure = 0, sat = 0.25, ccBright = 0.03, stars = 0, ambient = Color3.fromRGB(150, 134, 132), outdoor = Color3.fromRGB(150, 132, 130), shift = Color3.fromRGB(85, 66, 52), tint = Color3.fromRGB(248, 234, 222), atmos = Color3.fromRGB(235, 190, 160), decay = Color3.fromRGB(165, 115, 125)},
		{hour = 20, clock = 19.6, brightness = 1, exposure = 0.15, sat = 0.35, ccBright = 0.05, stars = 1500, ambient = Color3.fromRGB(132, 126, 158), outdoor = Color3.fromRGB(136, 130, 165), shift = Color3.fromRGB(62, 58, 95), tint = Color3.fromRGB(215, 212, 245), atmos = Color3.fromRGB(95, 90, 135), decay = Color3.fromRGB(60, 56, 100)},
		{hour = 21.5, clock = 23.5, brightness = 0.9, exposure = 0, ccBright = 0.06, stars = 3000, ambient = Color3.fromRGB(122, 126, 165), outdoor = Color3.fromRGB(128, 134, 175), shift = Color3.fromRGB(50, 60, 100), tint = Color3.fromRGB(214, 222, 255), atmos = Color3.fromRGB(70, 80, 125), decay = Color3.fromRGB(45, 50, 95)},
		{hour = 24, clock = 24.5, brightness = 0.9, exposure = 0, ccBright = 0.06, stars = 3000, ambient = Color3.fromRGB(122, 126, 165), outdoor = Color3.fromRGB(128, 134, 175), shift = Color3.fromRGB(50, 60, 100), tint = Color3.fromRGB(214, 222, 255), atmos = Color3.fromRGB(70, 80, 125), decay = Color3.fromRGB(45, 50, 95)},
	}
	GameData.Events = {
		NightFishing = {id = "NightFishing", name = "Night Fishing", kind = "guaranteed", start = 21, finish = 29, days = "all", desc = "10% chance of 2 fish per catch", doubleFish = 0.1, overriddenBy = "MidnightSwarm"},
		MarketOpen = {id = "MarketOpen", name = "Market Open", kind = "guaranteed", start = 8, finish = 10, days = "weekdays", desc = "Fish value at least 1.2x", marketFloor = 1.2, overriddenBy = "HighDemand"},
		Lunch = {id = "Lunch", name = "Lunch", kind = "guaranteed", start = 12, finish = 14, days = "weekdays", desc = "Customers spend 20% more", spend = 1.2},
		Dinner = {id = "Dinner", name = "Dinner", kind = "guaranteed", start = 17, finish = 21, days = "all", desc = "Customers spend 20% more", spend = 1.2, overriddenBy = "DinnerRush"},
		HighDemand = {id = "HighDemand", name = "High Demand", kind = "chance", start = 8, finish = 10, days = "weekdays", desc = "Fish value 1.6x - 1.8x", marketMin = 1.6, marketMax = 1.8},
		DinnerRush = {id = "DinnerRush", name = "Dinner Rush", kind = "chance", start = 17, finish = 21, days = "all", desc = "Customers spend 50% more", spend = 1.5},
		MidnightSwarm = {id = "MidnightSwarm", name = "Midnight Swarm", kind = "chance", start = 23, finish = 27, days = "all", desc = "50% chance of 2 fish per catch", doubleFish = 0.5},
	}
	GameData.EventOrder = {"NightFishing", "MarketOpen", "Lunch", "Dinner", "HighDemand", "DinnerRush", "MidnightSwarm"}
	GameData.Abilities = {
		HappyChef = {id = "HappyChef", name = "Happy Chef", desc = "2x chef skill for 1 min", duration = 60, cooldown = 3600, productId = 3728442840},
		FishingBait = {id = "FishingBait", name = "Throw Bait", desc = "2x faster fishing for 1 min", duration = 60, cooldown = 3600, productId = 3728442872},
		HAPPY_CHEF_MULT = 2,
	}
	GameData.AbilityOrder = {"HappyChef", "FishingBait"}
	GameData.EventIcons = {
		NightFishing = "rbxassetid://130872216454015",
		MarketOpen = "rbxassetid://134523847350480",
		Lunch = "rbxassetid://71191825421879",
		Dinner = "rbxassetid://105880007925936",
		HighDemand = "rbxassetid://111227225607473",
		DinnerRush = "rbxassetid://78112731714203",
		MidnightSwarm = "rbxassetid://113643601641215",
		HappyChef = "rbxassetid://110726132991640",
		FishingBait = "rbxassetid://122947552272107",
	}
	GameData.Fish = {
		{name = "Sardine", len = 3.6, h = 1.2, shape = "slim", slice = "Slab", body = Color3.fromHex("6F8FAF"), belly = Color3.fromHex("E6EEF2"), fin = Color3.fromHex("5A7491"), flesh = Color3.fromHex("C99E98")},
		{name = "Mackerel", len = 3.7, h = 1.25, shape = "slim", slice = "Slab", body = Color3.fromHex("3E7F7A"), belly = Color3.fromHex("E8EEE6"), fin = Color3.fromHex("2F5F5C"), flesh = Color3.fromHex("D9A3A0"), stripes = Color3.fromHex("1F3D3A")},
		{name = "Trout", len = 3.8, h = 1.35, shape = "slim", slice = "Slab", body = Color3.fromHex("8A9A5B"), belly = Color3.fromHex("F0C2B4"), fin = Color3.fromHex("6B7845"), flesh = Color3.fromHex("F2A07B")},
		{name = "Salmon", len = 4, h = 1.5, shape = "slim", slice = "Slab", body = Color3.fromHex("A9B4BE"), belly = Color3.fromHex("F4C7B8"), fin = Color3.fromHex("7E8A96"), flesh = Color3.fromHex("F28C5A")},
		{name = "Yellowtail", len = 4.1, h = 1.45, shape = "slim", slice = "Slab", body = Color3.fromHex("6E88A3"), belly = Color3.fromHex("F1F0E6"), fin = Color3.fromHex("E8C341"), flesh = Color3.fromHex("F3D2C1"), stripes = Color3.fromHex("E8C341")},
		{name = "Flounder", len = 3.9, h = 0.7, shape = "flat", slice = "Slab", body = Color3.fromHex("9C7B5E"), belly = Color3.fromHex("EFE6D8"), fin = Color3.fromHex("7D624B"), flesh = Color3.fromHex("F6E9E2")},
		{name = "Octopus", len = 3.4, h = 2, shape = "round", slice = "Strip", body = Color3.fromHex("D9707A"), belly = Color3.fromHex("F4C6BE"), fin = Color3.fromHex("B44F5E"), flesh = Color3.fromHex("F3E3DC")},
		{name = "Tuna", len = 4.6, h = 1.8, shape = "slim", slice = "Slab", body = Color3.fromHex("2E3F66"), belly = Color3.fromHex("D9DEE6"), fin = Color3.fromHex("E8C341"), flesh = Color3.fromHex("C8343F")},
		{name = "Red Snapper", len = 4, h = 2, shape = "round", slice = "Steak", body = Color3.fromHex("D9544F"), belly = Color3.fromHex("F6D2C8"), fin = Color3.fromHex("B5403C"), flesh = Color3.fromHex("F4C7C3")},
		{name = "Eel", len = 4.6, h = 0.8, shape = "long", slice = "Strip", body = Color3.fromHex("6B5A3A"), belly = Color3.fromHex("C9B98A"), fin = Color3.fromHex("524428"), flesh = Color3.fromHex("8C5A3C")},
		{name = "Pufferfish", len = 3.4, h = 2.6, shape = "ball", slice = "Steak", body = Color3.fromHex("D8B55E"), belly = Color3.fromHex("F6EFD9"), fin = Color3.fromHex("B8954A"), flesh = Color3.fromHex("F7F3EE")},
		{name = "Lionfish", len = 4, h = 1.9, shape = "round", slice = "Slab", body = Color3.fromHex("D2604A"), belly = Color3.fromHex("F6E6DC"), fin = Color3.fromHex("F3E2D6"), flesh = Color3.fromHex("F6E4DE"), stripes = Color3.fromHex("F7EFE8")},
		{name = "Swordfish", len = 5.2, h = 1.6, shape = "slim", slice = "Steak", bill = true, body = Color3.fromHex("5B4F78"), belly = Color3.fromHex("DDDBE8"), fin = Color3.fromHex("463C5E"), flesh = Color3.fromHex("F1D6C8")},
		{name = "Sea Urchin", len = 2.4, h = 2, shape = "ball", slice = "Steak", body = Color3.fromHex("5A2C6E"), belly = Color3.fromHex("7A4590"), fin = Color3.fromHex("E7A6D8"), flesh = Color3.fromHex("E8A040")},
		{name = "Oarfish", len = 5.6, h = 0.9, shape = "long", slice = "Strip", body = Color3.fromHex("C8CED6"), belly = Color3.fromHex("EEF1F4"), fin = Color3.fromHex("D2483E"), flesh = Color3.fromHex("E8D8E8")},
		{name = "Coelacanth", len = 5, h = 1.9, shape = "round", slice = "Steak", spots = true, body = Color3.fromHex("4F6A8A"), belly = Color3.fromHex("8EA3B8"), fin = Color3.fromHex("3D5470"), flesh = Color3.fromHex("D9C6B8")},
		{name = "Crystal Carp", len = 4.4, h = 1.9, shape = "round", slice = "Slab", body = Color3.fromHex("9FE3EA"), belly = Color3.fromHex("E4FAFC"), fin = Color3.fromHex("74CBD6"), flesh = Color3.fromHex("BFF3F5"), glow = Color3.fromHex("B9F6FF")},
		{name = "Ghost Fish", len = 4.4, h = 1.5, shape = "slim", slice = "Slab", body = Color3.fromHex("CFC7EE"), belly = Color3.fromHex("F1EEFB"), fin = Color3.fromHex("B6AAE6"), flesh = Color3.fromHex("E6E0FA"), glow = Color3.fromHex("D9D1FF")},
		{name = "Moonfish", len = 4.2, h = 3, shape = "disc", slice = "Steak", body = Color3.fromHex("C9CDD8"), belly = Color3.fromHex("EEF0F5"), fin = Color3.fromHex("A9AEBD"), flesh = Color3.fromHex("E9E9F2"), glow = Color3.fromHex("FFF4C2")},
		{name = "Dragon Koi", len = 5.4, h = 1.6, shape = "long", slice = "Strip", horns = true, body = Color3.fromHex("D9452F"), belly = Color3.fromHex("F2C14E"), fin = Color3.fromHex("F2C14E"), flesh = Color3.fromHex("F06A4A"), glow = Color3.fromHex("FFC85A")},
		{name = "Cosmic Ray", len = 4.8, h = 0.9, shape = "ray", slice = "Slab", body = Color3.fromHex("2C3A73"), belly = Color3.fromHex("B8C3EE"), fin = Color3.fromHex("22305F"), flesh = Color3.fromHex("3A4E9A"), glow = Color3.fromHex("FFF2A8")},
		{name = "Rainbow Fish", len = 4.4, h = 2.2, shape = "round", slice = "Steak", rainbow = true, body = Color3.fromHex("6FC4C9"), belly = Color3.fromHex("F5A6C8"), fin = Color3.fromHex("B49AE6"), flesh = Color3.fromHex("F5A6C8")},
		{name = "Angelfish", len = 4.6, h = 3.2, shape = "disc", slice = "Slab", body = Color3.fromHex("F4EFE2"), belly = Color3.fromHex("E9CF7A"), fin = Color3.fromHex("57B8B5"), flesh = Color3.fromHex("F7E9B0"), glow = Color3.fromHex("FFE7A0")},
		{name = "Golden Koi", len = 5.8, h = 1.8, shape = "slim", slice = "Slab", body = Color3.fromHex("E8B83A"), belly = Color3.fromHex("FBF3DF"), fin = Color3.fromHex("F3D27A"), flesh = Color3.fromHex("F2C14E"), glow = Color3.fromHex("FFD970")},
	}
	GameData.Eggs = {
		{name = "Basic Egg", shell = Color3.fromHex("F2E8D5"), spots = Color3.fromHex("C9B89A"), band = Color3.fromHex("9C8A6E")},
		{name = "Shiny Egg", shell = Color3.fromHex("BFE8DF"), spots = Color3.fromHex("6FC4B5"), band = Color3.fromHex("3FA7A3")},
		{name = "Rare Egg", shell = Color3.fromHex("B9D3F2"), spots = Color3.fromHex("6D96D6"), band = Color3.fromHex("2C6E8F")},
		{name = "Epic Egg", shell = Color3.fromHex("D7C3F0"), spots = Color3.fromHex("9B73D6"), band = Color3.fromHex("6E4CB0")},
		{name = "Legendary Egg", shell = Color3.fromHex("F6DE9A"), spots = Color3.fromHex("E2B44C"), band = Color3.fromHex("C8473B"), glow = Color3.fromHex("FFE08A")},
		{name = "Mythic Egg", shell = Color3.fromHex("F7C6D9"), spots = Color3.fromHex("E68FA5"), band = Color3.fromHex("8E5BD6"), glow = Color3.fromHex("FFC2E6")},
	}
	GameData.StyleColors = {
		walnut = Color3.fromHex("3A2A20"), walnutTop = Color3.fromHex("4B3829"), walnutBottom = Color3.fromHex("2C2018"), walnutDeep = Color3.fromHex("2B1F18"),
		brass = Color3.fromHex("C2A062"), brassLight = Color3.fromHex("E6CB8A"), brassDark = Color3.fromHex("8C6E3C"),
		washi = Color3.fromHex("F3E8D3"), washiDim = Color3.fromHex("E3D5BA"), ink = Color3.fromHex("2B2420"),
		vermilion = Color3.fromHex("C4553D"), vermilionDark = Color3.fromHex("8E3526"), gold = Color3.fromHex("E3C27E"),
		matcha = Color3.fromHex("7E9157"), salmon = Color3.fromHex("F2A385"), hinoki = Color3.fromHex("E6D2AE"),
		cream = Color3.fromHex("F3E8D3"), paper = Color3.fromHex("F8EFDE"), wood = Color3.fromHex("3A2A20"),
		coral = Color3.fromHex("C4553D"), leaf = Color3.fromHex("7E9157"), teal = Color3.fromHex("5C9C96"),
	}
	GameData.Textures = {
		bubble = "rbxassetid://80991771517640", sparkle = "rbxassetid://92926452908092", softdot = "rbxassetid://106749044939102",
		waves = "rbxassetid://111910866455341", fishIcon = "rbxassetid://79849902253197", sliceIcon = "rbxassetid://130857530706159",
		grain = "rbxassetid://86977393251366", washi = "rbxassetid://120212318208218", slats = "rbxassetid://125306491509455",
		planks = "rbxassetid://103894275901461", shoji = "rbxassetid://83791419780573", tatami = "rbxassetid://98941146814037",
	}
	GameData.Fonts = {Font = "rbxassetid://113086061264643", TitleFont = "rbxassetid://113086061264643"}
	GameData.Paths = {
		RemoteEvents = {"ReplicatedStorage", "RemoteEvents"},
		HelperModule = {"ReplicatedStorage", "HelperModule"},
		BigNumberModule = {"ReplicatedStorage", "BigNumberModule"},
		BoatConfig = {"ReplicatedStorage", "BoatConfig"},
		BoatModels = {"ReplicatedStorage", "BoatModels"},
		FishermanModels = {"ReplicatedStorage", "FishermanModels"},
		LootModels = {"ReplicatedStorage", "LootModels"},
		SushiNPCs = {"ReplicatedStorage", "SushiNPCs"},
		SushiChef = {"ReplicatedStorage", "SushiChef"},
		KitchenConfig = {"ReplicatedStorage", "KitchenConfig"},
		DayCycle = {"ReplicatedStorage", "DayCycle"},
		DayEvents = {"ReplicatedStorage", "DayEvents"},
		FishData = {"ReplicatedStorage", "FishData"},
		SushiStyle = {"ReplicatedStorage", "SushiStyle"},
		Music = {"ReplicatedStorage", "Music"},
		Audio = {"ReplicatedStorage", "Audio"},
		ChestImages = {"ReplicatedStorage", "ChestImages"},
		Plots = {"Workspace", "Plots"},
		Harbour = {"Workspace", "Harbour"},
		HarbourMarkers = {"Workspace", "Harbour", "Markers"},
	}
	GameData.Attributes = {
		Player = {"holdingChest", "NetWorthLog", "musicMuted", "TraderThreshold", "CurrentCount", "KitchenBusy", "KitchenRateLog", "KitchenRemainingLog", "OnboardStep", "Ability_HappyChef_End", "Ability_HappyChef_Ready", "Ability_FishingBait_End", "Ability_FishingBait_Ready", "EMP_Cashier", "EMP_DeckHand", "EMP_Manager", "EMP_FishTrader", "EMP_SousChef", "EMP_Greeter", "GP_AutoMoney", "GP_AutoLoot", "GP_DoubleLoot", "GP_FishTrader", "GP_SousChef", "GP_Greeter"},
		Workspace = {"ActiveEvents", "FishPrice", "FishPriceHistory", "FishPriceNext", "FishPriceMin", "FishPriceMax", "FishPriceEvent", "DebugKitchenBusy", "DayCycleOffset", "DayCycleHour"},
		Instance = {"OwnerUserId", "LootTier", "ChestTier", "Tier", "Owner", "Docked", "Leaving", "LeaveT", "LeaveS", "S0", "T0", "STarget", "ExpiresAt", "Next", "TopY", "HalfWidth", "Length", "Shoulder", "Neck", "Hip", "Hand", "RodTip", "SpokeX", "Scale", "Group", "BaseT", "BaseCollide", "Shown", "Asset", "FadeRoof", "FadeFull", "SeaX", "RowLen", "CamCFrame", "CamFOV", "Row1", "Row2", "Row3", "Row4", "Row5", "Row6", "Row7", "Row8", "Row9"},
	}
	GameData.Tags = {"NightLight"}
	GameData.CollisionGroups = {"Loot", "Chests"}
	GameData.Scan = {
		LootBox = Vector3.new(5, 15, 5),
		ChestDebounce = 0.9,
		TraderRange = 16,
		BoatPanelRange = 40,
	}
	GameData.Market = {FishPriceMin = 0.5, FishPriceMax = 1.5, HighDemandTag = "HighDemand"}
	GameData.Collection = {TotalUnits = 24, UnitPattern = "Unit%d"}
	GameData.AudioNames = {"AddCurrency", "RemoveCurrency", "LootPickup", "ChestPickup", "ChestAnimEnd", "BoatHorn1", "PoolSplash", "CustomerArrive", "CustomerEat", "Checkout", "ChefChop", "Ambience", "EventChance", "AbilityActivate"}
	GameData.Targets = {"Home Plot", "Collect Pad", "Upgrade Pad", "Deposit Pad", "Group Reward Pad", "Trough", "Fish Trader", "Market Board", "Ferry Dock", "Gamepass Board"}
	GameData.Inferred = {DefaultWalkSpeed = 16, StandOffset = 3}

	local bnNormalize
	bnNormalize = function(b)
		if b.m == 0 or b.m ~= b.m or b.m == math.huge or b.m == -math.huge then
			return {m = 0, e = 0}
		end
		if b.m < 0 then
			local r = bnNormalize({m = -b.m, e = b.e})
			r.m = -r.m
			return r
		end
		while b.m >= 10 do
			b.m = b.m / 10
			b.e = b.e + 1
		end
		while b.m > 0 and b.m < 1 do
			b.m = b.m * 10
			b.e = b.e - 1
		end
		return b
	end

	GameData.BigNumber = {
		zero = function()
			return {m = 0, e = 0}
		end,
		new = function(m, e)
			return bnNormalize({m = m, e = e})
		end,
		fromNumber = function(n)
			if not n or n == 0 then
				return {m = 0, e = 0}
			end
			local exponent = math.floor(math.log10(math.abs(n)))
			return bnNormalize({m = n / 10 ^ exponent, e = exponent})
		end,
		toNumber = function(b)
			if not b or b.m == 0 then
				return 0
			end
			if b.e > 14 then
				return math.huge
			end
			if b.e < -14 then
				return 0
			end
			return b.m * 10 ^ b.e
		end,
		add = function(a, b)
			local x = {m = a.m, e = a.e}
			local y = {m = b.m, e = b.e}
			if x.m == 0 then
				return y
			end
			if y.m == 0 then
				return x
			end
			local diff = x.e - y.e
			if diff > 20 then
				return x
			end
			if diff < -20 then
				return y
			end
			if diff > 0 then
				y.m = y.m / 10 ^ diff
				y.e = x.e
			elseif diff < 0 then
				x.m = x.m / 10 ^ (-diff)
				x.e = y.e
			end
			return bnNormalize({m = x.m + y.m, e = x.e})
		end,
		subtract = function(a, b)
			return GameData.BigNumber.add(a, {m = -b.m, e = b.e})
		end,
		multiply = function(a, b)
			if a.m == 0 or b.m == 0 then
				return {m = 0, e = 0}
			end
			return bnNormalize({m = a.m * b.m, e = a.e + b.e})
		end,
		power = function(a, n)
			if a.m == 0 then
				return {m = 0, e = 0}
			end
			return bnNormalize({m = a.m ^ n, e = a.e * n})
		end,
		multiplyByScalar = function(a, s)
			return bnNormalize({m = a.m * s, e = a.e})
		end,
		round = function(a)
			if a.m == 0 then
				return {m = a.m, e = a.e}
			end
			local b = bnNormalize({m = a.m, e = a.e})
			if b.e >= 15 then
				return b
			end
			if b.e <= -16 then
				return {m = 0, e = 0}
			end
			return bnNormalize({m = math.round(b.m * 10 ^ b.e), e = 0})
		end,
		equals = function(a, b)
			return a.m == b.m and a.e == b.e
		end,
		greaterThan = function(a, b)
			if a.m >= 0 and b.m < 0 then
				return true
			end
			if a.m < 0 and b.m >= 0 then
				return false
			end
			if a.m >= 0 then
				if a.e == b.e then
					return a.m > b.m
				end
				return a.e > b.e
			end
			if a.e == b.e then
				return a.m < b.m
			end
			return a.e < b.e
		end,
		lessThan = function(a, b)
			return GameData.BigNumber.greaterThan(b, a)
		end,
		canAfford = function(money, cost)
			return not GameData.BigNumber.lessThan(money, cost)
		end,
		isZero = function(a)
			return a.m == 0
		end,
		copy = function(a)
			return {m = a.m, e = a.e}
		end,
		toScientificString = function(a)
			return string.format("%.4fe%d", a.m, a.e)
		end,
	}

	GameData.Formulas = {
		formatNumberBigNumber = function(bn, decimals)
			local d = decimals or 1
			if not bn or bn.m == 0 then
				return "0"
			end
			if bn.e < 3 then
				local v = bn.m * 10 ^ bn.e
				local f = 10 ^ d
				v = math.floor(v * f + 0.5) / f
				if v % 1 == 0 then
					v = math.floor(v)
				end
				return tostring(v)
			end
			local suffix = GameData.NumberSuffixes[math.floor(bn.e / 3) + 1]
			if not suffix then
				return string.format("%.2fe%d", bn.m, bn.e)
			end
			local v = bn.m * 10 ^ (bn.e % 3)
			local f = 10 ^ d
			v = math.floor(v * f + 0.5) / f
			if v % 1 == 0 then
				v = math.floor(v)
			end
			return tostring(v) .. suffix
		end,
		formatPriceNumberBigNumber = function(bn, decimals)
			return "$" .. GameData.Formulas.formatNumberBigNumber(bn, decimals)
		end,
		formatPriceNumber = function(n)
			if not n or n <= 0 then
				return "$0"
			end
			local group = math.clamp(math.floor(math.floor(math.log10(n)) / 3), 0, #GameData.NumberSuffixes - 1)
			local v = math.floor(n / 10 ^ (group * 3) * 10 + 0.5) / 10
			if v % 1 == 0 then
				v = math.floor(v)
			end
			return "$" .. tostring(v) .. GameData.NumberSuffixes[group + 1]
		end,
		formatNumberCommas = function(n)
			if not tonumber(n) then
				return tostring(n)
			end
			local rounded = math.round(n)
			local sign = ""
			if rounded < 0 then
				rounded = math.abs(rounded)
				sign = "-"
			end
			return sign .. tostring(rounded):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		end,
		isBiggerThanFormatted = function(a, b)
			local na, sa = 0, 0
			if a then
				local num, suffix = a:gsub("%$", ""):match("([%d%.]+)(%a*)")
				na = tonumber(num) or 0
				sa = GameData.SuffixIndex[suffix or ""] or 0
			end
			local nb, sb = 0, 0
			if b then
				local num, suffix = b:gsub("%$", ""):match("([%d%.]+)(%a*)")
				nb = tonumber(num) or 0
				sb = GameData.SuffixIndex[suffix or ""] or 0
			end
			if sa == sb then
				return nb < na
			end
			return sb < sa
		end,
		getRarityColor = function(tier)
			return GameData.RarityColors[tier] or GameData.RarityColors[1]
		end,
		beltPoint = function(s)
			local K = GameData.Kitchen
			local u = s % K.LOOP
			if u < K.SEG then
				return K.BELT_X + K.R, K.Z0 + u
			end
			local v = u - K.SEG
			if v < K.TURN then
				local a = v / K.R
				return K.BELT_X + K.R * math.cos(a), K.Z1 + K.R * math.sin(a)
			end
			local w = v - K.TURN
			if w < K.SEG then
				return K.FRONT_LANE, K.Z1 - w
			end
			local a = math.pi + (w - K.SEG) / K.R
			return K.BELT_X + K.R * math.cos(a), K.Z0 + K.R * math.sin(a)
		end,
		frontS = function(z)
			local K = GameData.Kitchen
			return K.SEG + K.TURN + (K.Z1 - math.clamp(z, K.Z0, K.Z1))
		end,
		travelTo = function(z)
			local K = GameData.Kitchen
			return (GameData.Formulas.frontS(z) - K.CHEF_S) / K.BELT_SPEED
		end,
		walkInTime = function(zDoor, zSeat)
			local K = GameData.Kitchen
			local points = {
				Vector2.new(95, zDoor),
				Vector2.new(103, zDoor),
				Vector2.new(112, zDoor),
				Vector2.new(K.AISLE_X, zDoor),
				Vector2.new(K.AISLE_X, zSeat),
				Vector2.new(K.SEAT_X, zSeat),
			}
			local total = 0
			for i = 2, #points do
				total = total + (points[i] - points[i - 1]).Magnitude
			end
			return total / K.WALK_SPEED
		end,
		toCheckoutTime = function(z)
			local K = GameData.Kitchen
			return (math.abs(K.CHECKOUT_Z - z) + math.abs(K.CHECKOUT_X - K.AISLE_X) + 0.5) / K.WALK_SPEED
		end,
		dayState = function(now)
			local D = GameData.DayCycle
			local t = now or Workspace:GetServerTimeNow()
			if RunService:IsStudio() then
				t = t + (Workspace:GetAttribute("DayCycleOffset") or 0)
			end
			local total = (t - D.EPOCH) / D.DAY_LENGTH + D.START_HOUR / 24
			local days = math.floor(total)
			local fraction = total - days
			local hour = fraction * 24
			if RunService:IsStudio() and Workspace:GetAttribute("DayCycleHour") then
				hour = Workspace:GetAttribute("DayCycleHour") % 24
				fraction = hour / 24
			end
			local day = days % 7 + 1
			return {
				day = day,
				dayName = D.DAY_NAMES[day],
				dayFullName = D.DAY_FULL_NAMES[day],
				hour = hour,
				h = math.floor(hour),
				m = math.floor(hour % 1 * 60),
				totalDays = days,
				fraction = fraction,
			}
		end,
		dayFormat = function(st)
			local s = st or GameData.Formulas.dayState()
			return string.format("%s %02d:%02d", s.dayName, s.h, math.floor(s.m / GameData.DayCycle.CLOCK_STEP) * GameData.DayCycle.CLOCK_STEP)
		end,
		secondsUntilHour = function(hour, st)
			local s = st or GameData.Formulas.dayState()
			return (hour - s.hour) % 24 / 24 * GameData.DayCycle.DAY_LENGTH
		end,
		isNight = function(st)
			local s = st or GameData.Formulas.dayState()
			return s.hour >= 20 or s.hour < 5.5
		end,
		isWeekday = function(day)
			return day % 7 < 5
		end,
		runsOn = function(ev, day)
			if ev.days == "all" then
				return true
			end
			if ev.days == "weekdays" then
				return GameData.Formulas.isWeekday(day)
			end
			return false
		end,
		candidatesAt = function(st)
			local s = st or GameData.Formulas.dayState()
			local list = {}
			for offset = 0, 1 do
				local day = s.totalDays - offset
				local hour = s.hour + offset * 24
				for _, id in ipairs(GameData.EventOrder) do
					local ev = GameData.Events[id]
					if GameData.Formulas.runsOn(ev, day) and ev.start <= hour and hour < ev.finish then
						table.insert(list, {event = ev, day = day})
					end
				end
			end
			return list
		end,
		effectsOf = function(list)
			local effects = {doubleFish = 0, spend = 1, marketFloor = nil, marketMin = nil, marketMax = nil, ids = {}}
			for _, entry in ipairs(list) do
				local ev = entry.event or entry
				effects.ids[ev.id] = true
				effects.doubleFish = math.max(effects.doubleFish, ev.doubleFish or 0)
				effects.spend = math.max(effects.spend, ev.spend or 1)
				if ev.marketFloor then
					effects.marketFloor = math.max(effects.marketFloor or 0, ev.marketFloor)
				end
				if ev.marketMin then
					effects.marketMin = ev.marketMin
					effects.marketMax = ev.marketMax
				end
			end
			return effects
		end,
		publishedActive = function()
			local list = {}
			for id in string.gmatch(Workspace:GetAttribute("ActiveEvents") or "", "[^,]+") do
				if GameData.Events[id] then
					table.insert(list, GameData.Events[id])
				end
			end
			return list
		end,
		formatHours = function(ev)
			local function f(hour)
				local h24 = hour % 24
				local hh = math.floor(h24)
				local mm = math.floor((h24 - hh) * 60 + 0.5)
				local ampm = hh < 12 and "am" or "pm"
				local h12 = hh % 12
				if h12 == 0 then
					h12 = 12
				end
				if mm > 0 then
					return string.format("%d:%02d%s", h12, mm, ampm)
				end
				return string.format("%d%s", h12, ampm)
			end
			return f(ev.start) .. " - " .. f(ev.finish)
		end,
		abilityActive = function(id)
			return (LocalPlayer:GetAttribute("Ability_" .. id .. "_End") or 0) > Workspace:GetServerTimeNow()
		end,
	}

	local RemoteSchema = {
		LootPickup = {path = {"RemoteEvents", "LootPickup"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "tiers", type = "table"}, {name = "fromTrough", type = "boolean"}}, minInterval = 0.1, status = "partially verified"},
		UseAbility = {path = {"RemoteEvents", "UseAbility"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "abilityId", type = "string", values = {"HappyChef", "FishingBait"}}}, minInterval = 1, status = "partially verified"},
		ChestPickup = {path = {"RemoteEvents", "ChestPickup"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "chestName", type = "string", values = {"Chest1", "Chest2", "Chest3", "Chest4", "Chest5", "Chest6"}}}, minInterval = 0.9, status = "verified"},
		UnlockChest = {path = {"RemoteEvents", "UnlockChest"}, kind = "RemoteEvent", direction = "C2S", params = {}, minInterval = 1, status = "verified"},
		DiscardChest = {path = {"RemoteEvents", "DiscardChest"}, kind = "RemoteEvent", direction = "C2S", params = {}, minInterval = 1, status = "verified"},
		PromptBuyCurrency = {path = {"RemoteEvents", "PromptBuyCurrency"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "index", type = "number", values = {1, 2, 3}}}, minInterval = 2, status = "verified"},
		PromptBuyMoneyMult = {path = {"RemoteEvents", "PromptBuyMoneyMult"}, kind = "RemoteEvent", direction = "C2S", params = {}, minInterval = 2, status = "verified"},
		EmployeeToggle = {path = {"RemoteEvents", "EmployeeToggle"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "key", type = "string", values = {"Cashier", "DeckHand", "Manager", "FishTrader", "SousChef", "Greeter"}}, {name = "enabled", type = "boolean"}}, minInterval = 0.2, status = "verified"},
		TraderThreshold = {path = {"RemoteEvents", "TraderThreshold"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "value", type = "number", values = {0.6, 1.5}}}, minInterval = 0.2, status = "verified"},
		TeleportHome = {path = {"RemoteEvents", "TeleportHome"}, kind = "RemoteEvent", direction = "C2S", params = {}, minInterval = 2, status = "verified"},
		ToggleMusicMuted = {path = {"RemoteEvents", "ToggleMusicMuted"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "muted", type = "boolean"}}, minInterval = 0.2, status = "verified"},
		UpdateCurrencyEvent = {path = {"RemoteEvents", "UpdateCurrencyEvent"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "old", type = "table"}, {name = "new", type = "table"}, {name = "cashMult", type = "number"}}, minInterval = 0, status = "signal"},
		UpdateLootEvent = {path = {"RemoteEvents", "UpdateLootEvent"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "total", type = "table"}, {name = "gain", type = "table"}, {name = "count", type = "number"}, {name = "gradient", type = "ColorSequence"}}, minInterval = 0, status = "signal"},
		UpdateChestUnlockCost = {path = {"RemoteEvents", "UpdateChestUnlockCost"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "price", type = "number"}, {name = "forceOpen", type = "boolean"}}, minInterval = 0, status = "signal"},
		UpdateCollection = {path = {"RemoteEvents", "UpdateCollection"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "collected", type = "table"}, {name = "newTier", type = "number"}}, minInterval = 0, status = "signal"},
		UpdateTotalCount = {path = {"RemoteEvents", "UpdateTotalCount"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "count", type = "number"}}, minInterval = 0, status = "signal"},
		BoatEvent = {path = {"RemoteEvents", "BoatEvent"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "kind", type = "string"}, {name = "plotName", type = "string"}, {name = "boatName", type = "string"}, {name = "resultTier", type = "number"}}, minInterval = 0, status = "signal"},
		UpdateChestGui = {path = {"RemoteEvents", "UpdateChestGui"}, kind = "RemoteEvent", direction = "S2C", params = {}, minInterval = 0, status = "signal"},
		ChestOpenAnimation = {path = {"RemoteEvents", "ChestOpenAnimation"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "tier", type = "number"}}, minInterval = 0, status = "signal"},
		UpdateMoneyMultInfo = {path = {"RemoteEvents", "UpdateMoneyMultInfo"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "currentMult", type = "number"}, {name = "multText", type = "any"}, {name = "priceText", type = "any"}}, minInterval = 0, status = "signal"},
		UpdatePaidMoneyButtons = {path = {"RemoteEvents", "UpdatePaidMoneyButtons"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "amounts", type = "table"}}, minInterval = 0, status = "signal"},
		CantAffordEffect = {path = {"RemoteEvents", "CantAffordEffect"}, kind = "RemoteEvent", direction = "S2C", params = {}, minInterval = 0, status = "signal"},
		MessageFeedEvent = {path = {"RemoteEvents", "MessageFeedEvent"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "text", type = "string"}, {name = "color", type = "Color3"}}, minInterval = 0, status = "signal"},
		ShowHelpTextLocal = {path = {"RemoteEvents", "ShowHelpTextLocal"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "text", type = "string"}}, minInterval = 0, status = "signal"},
		KitchenEvent = {path = {"RemoteEvents", "KitchenEvent"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "payload", type = "table"}}, minInterval = 0, status = "signal"},
		showGuideArrowLocal = {path = {"RemoteEvents", "showGuideArrowLocal"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "target", type = "Instance"}}, minInterval = 0, status = "signal"},
		PlaySellSound = {path = {"RemoteEvents", "PlaySellSound"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "part", type = "Instance"}}, minInterval = 0, status = "signal"},
		ChangeSongLocal = {path = {"RemoteEvents", "ChangeSongLocal"}, kind = "RemoteEvent", direction = "S2C", params = {{name = "area", type = "string"}}, minInterval = 0, status = "signal"},
		StopSongLocal = {path = {"RemoteEvents", "StopSongLocal"}, kind = "RemoteEvent", direction = "S2C", params = {}, minInterval = 0, status = "signal"},
		GameAnalyticsError = {path = {"GameAnalyticsError"}, kind = "RemoteEvent", direction = "C2S", params = {{name = "message", type = "string"}, {name = "stack", type = "string"}, {name = "scriptFullName", type = "string"}}, minInterval = 0, status = "unverified"},
		PostieSent = {path = {"PostieSent"}, kind = "RemoteEvent", direction = "Both", params = {{name = "name", type = "string"}, {name = "guid", type = "string"}}, minInterval = 0, status = "unverified"},
		PostieReceived = {path = {"PostieReceived"}, kind = "RemoteEvent", direction = "Both", params = {{name = "guid", type = "string"}, {name = "ok", type = "boolean"}}, minInterval = 0, status = "unverified"},
	}

	local function resolve(root, ...)
		local current = root
		for _, name in ipairs({...}) do
			if not current then
				return nil
			end
			current = current:FindFirstChild(name)
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false
		end
		if remote:IsA("RemoteFunction") then
			local ok, result = pcall(remote.InvokeServer, remote, ...)
			return ok, result
		end
		local ok, result = pcall(remote.FireServer, remote, ...)
		return ok, result
	end

	local function getCharacter()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local rootPart = char:FindFirstChild("HumanoidRootPart")
		if humanoid and rootPart and humanoid.Health > 0 then
			return char, humanoid, rootPart
		end
		return nil
	end

	local function notifyThrottled(key, title, content, cooldown)
		local now = os.clock()
		if now - (notifyThrottle[key] or 0) < (cooldown or 4) then
			return
		end
		notifyThrottle[key] = now
		Gui:Notify({Title = title, Content = content, Duration = 3})
	end

	local function notifyMissing(name)
		if missingNotified[name] then
			return
		end
		missingNotified[name] = true
		Gui:Notify({Title = "Remote Missing", Content = name .. " was not found. Action skipped.", Duration = 4})
	end

	local function fireByName(name, ...)
		local entry = RemoteSchema[name]
		if not entry or entry.status == "unverified" or entry.direction ~= "C2S" then
			return false
		end
		local remote = resolvedRemotes[name]
		if not remote then
			notifyMissing(name)
			return false
		end
		local now = os.clock()
		if now - (lastFire[name] or 0) < entry.minInterval then
			return false
		end
		local ok, result = fire(remote, ...)
		if ok then
			lastFire[name] = now
		end
		return ok, result
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generations[name] = (generations[name] or 0) + 1
		local myGeneration = generations[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generations[name] == myGeneration and state.running do
				local interval = typeof(intervalFn) == "function" and intervalFn() or intervalFn
				task.wait(math.max(0.05, interval or 0.1))
				if generations[name] ~= myGeneration or not state.running then
					break
				end
				pcall(fn)
			end
		end)
	end

	local function getPlot()
		local plots = resolve(Workspace, "Plots")
		if not plots then
			return nil
		end
		for _, plot in ipairs(plots:GetChildren()) do
			if plot:IsA("Model") and plot:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
				return plot
			end
		end
		return nil
	end

	local function rarityIndex(name)
		for index, rarity in ipairs(GameData.RarityOrder) do
			if rarity == name then
				return index
			end
		end
		return nil
	end

	local function rarityAtLeast(name, minimum)
		local a = rarityIndex(name)
		local b = rarityIndex(minimum)
		if not a or not b then
			return false
		end
		return a >= b
	end

	local function cancelTween()
		if activeTween then
			pcall(function()
				activeTween:Cancel()
			end)
			pcall(function()
				activeTween:Destroy()
			end)
			activeTween = nil
		end
	end

	local moveTo
	moveTo = function(position, token)
		local char, humanoid, rootPart = getCharacter()
		if not char then
			return false
		end
		token = token or {}
		local method = state.movementMethod
		local function arrived()
			local _, _, root = getCharacter()
			return root ~= nil and (root.Position - position).Magnitude <= state.arrivalDistance
		end
		if method == "Teleport" then
			rootPart.CFrame = CFrame.new(position)
			task.wait(0.1)
			return arrived()
		end
		if method == "Tween" then
			cancelTween()
			local distance = (rootPart.Position - position).Magnitude
			local duration = math.max(0.1, distance / math.max(1, state.tweenSpeed))
			local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
			activeTween = tween
			tween:Play()
			local start = os.clock()
			while os.clock() - start < duration + 0.2 do
				if token.cancelled or not getCharacter() then
					cancelTween()
					return false
				end
				if arrived() then
					break
				end
				task.wait(0.05)
			end
			cancelTween()
			return arrived()
		end
		local deadline = os.clock() + state.moveTimeout
		local waypoints = nil
		if state.usePathfinding then
			local ok, path = pcall(function()
				local computed = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
				computed:ComputeAsync(rootPart.Position, position)
				return computed
			end)
			if ok and path and path.Status == Enum.PathStatus.Success then
				waypoints = path:GetWaypoints()
			end
		end
		local function walkTo(target)
			local _, hum, root = getCharacter()
			if not hum then
				return false
			end
			local reached = false
			local finishConn = hum.MoveToFinished:Connect(function(result)
				if result then
					reached = true
				end
			end)
			local lastIssue = 0
			while os.clock() < deadline do
				local _, hum2, root2 = getCharacter()
				if not hum2 or token.cancelled then
					finishConn:Disconnect()
					return false
				end
				if reached or (root2.Position - target).Magnitude <= state.arrivalDistance then
					finishConn:Disconnect()
					return true
				end
				if os.clock() - lastIssue >= 1.5 then
					hum2:MoveTo(target)
					lastIssue = os.clock()
				end
				task.wait(0.1)
			end
			finishConn:Disconnect()
			return false
		end
		local walked = true
		if waypoints then
			for _, waypoint in ipairs(waypoints) do
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
				if not walkTo(waypoint.Position) then
					walked = false
					break
				end
			end
		else
			walked = walkTo(position)
		end
		if walked and arrived() then
			return true
		end
		if token.cancelled or not getCharacter() then
			return false
		end
		local savedMethod = state.movementMethod
		state.movementMethod = "Tween"
		local fallback = moveTo(position, token)
		state.movementMethod = savedMethod
		return fallback
	end

	local function jobKey(job)
		return job.owner .. "|" .. (job.targetKey or "none")
	end

	local function submitJob(job)
		local key = jobKey(job)
		if jobKeys[key] then
			return
		end
		if job.owner == "ManualClick" then
			for i = #schedulerQueue, 1, -1 do
				if schedulerQueue[i].owner == "ManualClick" then
					jobKeys[jobKey(schedulerQueue[i])] = nil
					table.remove(schedulerQueue, i)
				end
			end
			if currentJob and currentJob.owner ~= "ManualClick" then
				currentJob.token.cancelled = true
				currentJob.requeueOnce = true
			end
		end
		job.token = {cancelled = false}
		job.submittedAt = os.clock()
		jobKeys[key] = true
		table.insert(schedulerQueue, job)
	end

	local function showMarker(position)
		if not state.showMarker then
			return
		end
		if not markerPart then
			markerPart = Instance.new("Part")
			markerPart.Name = "SushiDestinationMarker"
			markerPart.Anchored = true
			markerPart.CanCollide = false
			markerPart.CanQuery = false
			markerPart.CanTouch = false
			markerPart.Shape = Enum.PartType.Ball
			markerPart.Size = Vector3.new(1, 1, 1)
			markerPart.Material = Enum.Material.Neon
			markerPart.Color = Color3.fromRGB(0, 150, 170)
			markerPart.Parent = Workspace
		end
		markerPart.Position = position
		markerPart.Transparency = 0
	end

	local function hideMarker()
		if markerPart then
			markerPart.Transparency = 1
		end
	end

	local function getTargetPosition(name)
		if name == "Ferry Dock" then
			local part = resolve(Workspace, "Harbour", "Markers", "FerryDock")
			return part and part.Position
		end
		local plot = getPlot()
		if not plot then
			return nil
		end
		if name == "Home Plot" then
			local part = resolve(plot, "Restaurant", "Markers", "PlotFrame")
			return part and part.Position
		end
		if name == "Collect Pad" then
			local part = resolve(plot, "Sell", "CollectButton", "Button")
			return part and part.Position
		end
		if name == "Upgrade Pad" then
			local part = resolve(plot, "Sell", "UpgradeButton", "Button")
			return part and part.Position
		end
		if name == "Deposit Pad" then
			local part = resolve(plot, "Sell", "DepositButton", "Button")
			return part and part.Position
		end
		if name == "Group Reward Pad" then
			local part = resolve(plot, "GroupReward", "CollectButton", "Button")
			return part and part.Position
		end
		if name == "Trough" then
			local part = plot:FindFirstChild("TroughPart")
			return part and part.Position
		end
		if name == "Fish Trader" then
			local part = resolve(plot, "Employees", "FishTrader", "Head")
			return part and part.Position
		end
		if name == "Market Board" then
			local part = plot:FindFirstChild("MarketBoard", true)
			if part and part:IsA("BasePart") then
				return part.Position
			end
			return nil
		end
		if name == "Gamepass Board" then
			local part = plot:FindFirstChild("GamePassBoard")
			return part and part.Position
		end
		return nil
	end

	local function scanAndFireLoot()
		local char, _, rootPart = getCharacter()
		if not char then
			return
		end
		local overlap = OverlapParams.new()
		overlap.CollisionGroup = "Loot"
		local seen = {}
		for _, part in ipairs(Workspace:GetPartBoundsInBox(CFrame.new(rootPart.Position), GameData.Scan.LootBox, overlap)) do
			seen[part] = true
		end
		local troughFlag = false
		if LocalPlayer:GetAttribute("EMP_DeckHand") then
			local plot = getPlot()
			local trough = plot and plot:FindFirstChild("TroughPart")
			if trough and trough:IsA("BasePart") then
				local troughParts = Workspace:GetPartBoundsInBox(trough.CFrame, trough.Size, overlap)
				troughFlag = #troughParts > 0
				for _, part in ipairs(troughParts) do
					seen[part] = true
				end
			end
		end
		local tiers = {}
		for part in pairs(seen) do
			local tier = part:GetAttribute("LootTier")
			if tier then
				table.insert(tiers, tier)
				local target = part.Parent and part.Parent:IsA("Model") and part.Parent or part
				target:Destroy()
			end
		end
		if #tiers > 0 then
			fireByName("LootPickup", tiers, troughFlag)
		end
	end

	local function scanAndFireChest()
		if os.clock() - lastChestPickup < GameData.Scan.ChestDebounce then
			return
		end
		local char, _, rootPart = getCharacter()
		if not char then
			return
		end
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") then
				return
			end
		end
		local overlap = OverlapParams.new()
		overlap.CollisionGroup = "Chests"
		for _, part in ipairs(Workspace:GetPartBoundsInBox(CFrame.new(rootPart.Position), GameData.Scan.LootBox, overlap)) do
			local tier = part:GetAttribute("ChestTier")
			if tier then
				local rarityName = GameData.RarityOrder[tier]
				if rarityName and rarityAtLeast(rarityName, state.minimumRarity) then
					local target = part.Parent and part.Parent:IsA("Model") and part.Parent or part
					target:Destroy()
					local ok = fireByName("ChestPickup", "Chest" .. tier)
					if ok then
						lastChestPickup = os.clock()
					end
					return
				end
			end
		end
	end

	local function useSelectedAbility()
		local id = state.selectedAbility
		if not GameData.Abilities[id] then
			return
		end
		local netLog = LocalPlayer:GetAttribute("NetWorthLog") or 0
		if netLog < math.log10(GameData.Helper.MONEY_UI_UNLOCK_AT) - 1e-9 then
			return
		end
		local ready = LocalPlayer:GetAttribute("Ability_" .. id .. "_Ready") or 0
		if ready <= Workspace:GetServerTimeNow() then
			fireByName("UseAbility", id)
		end
	end

	local function tryUnlockChest()
		if not LocalPlayer:GetAttribute("holdingChest") then
			return
		end
		if not state.chestPrice or not state.money then
			return
		end
		local cost = GameData.BigNumber.fromNumber(state.chestPrice)
		if GameData.BigNumber.canAfford(state.money, cost) then
			fireByName("UnlockChest")
		end
	end

	local moduleFunctions = {
		AutoLoot = scanAndFireLoot,
		AutoChest = scanAndFireChest,
		AutoAbilities = useSelectedAbility,
		AutoUnlock = tryUnlockChest,
	}

	local function refreshModule(name)
		local active = state.flags[name] or state.master
		local intervalFn
		if name == "AutoLoot" then
			intervalFn = function()
				return math.max(RemoteSchema.LootPickup.minInterval, state.lootDelay)
			end
		elseif name == "AutoChest" then
			intervalFn = function()
				return math.max(RemoteSchema.ChestPickup.minInterval, state.lootDelay)
			end
		else
			intervalFn = function()
				return 1
			end
		end
		setLoop(name, active, intervalFn, moduleFunctions[name])
	end

	local function applyEmployee(key, desired)
		local employee = GameData.Employees[key]
		if not employee then
			return
		end
		if LocalPlayer:GetAttribute(employee.attr) ~= true then
			notifyThrottled("emp_" .. key, "Requirement Not Met", employee.name .. " gamepass is not owned.", 6)
			return
		end
		local current = LocalPlayer:GetAttribute("EMP_" .. key) ~= false
		if current ~= desired then
			fireByName("EmployeeToggle", key, desired)
		end
	end

	local function formatStatValue(value)
		local valueType = typeof(value)
		if valueType == "number" then
			if value == math.floor(value) and math.abs(value) < 1e15 then
				return GameData.Formulas.formatNumberCommas(value)
			end
			return tostring(value)
		end
		if valueType == "table" then
			if type(value.m) == "number" and type(value.e) == "number" then
				return GameData.Formulas.formatNumberBigNumber(value)
			end
			return "table"
		end
		if valueType == "Instance" then
			return "Instance"
		end
		return tostring(value)
	end

	local function attachLeaderstats(folder)
		if leaderstatsFolder == folder then
			return
		end
		leaderstatsFolder = folder
		for _, conn in ipairs(statConnections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		statConnections = {}
		statsDirty = true
		if folder then
			statConnections[#statConnections + 1] = folder.ChildAdded:Connect(function(child)
				statsDirty = true
				if child:IsA("ValueBase") then
					statConnections[#statConnections + 1] = child.Changed:Connect(function()
						statsDirty = true
					end)
				end
			end)
			statConnections[#statConnections + 1] = folder.ChildRemoved:Connect(function()
				statsDirty = true
			end)
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("ValueBase") then
					statConnections[#statConnections + 1] = child.Changed:Connect(function()
						statsDirty = true
					end)
				end
			end
		end
	end

	local function rebuildStatistics()
		if not leaderstatsController or not attributesController then
			return
		end
		local lines = {}
		if leaderstatsFolder then
			for _, child in ipairs(leaderstatsFolder:GetChildren()) do
				local valueText = child.ClassName
				if child:IsA("ValueBase") then
					valueText = formatStatValue(child.Value)
				end
				lines[#lines + 1] = {name = child.Name, text = child.Name .. ": " .. valueText}
			end
		end
		table.sort(lines, function(a, b)
			return a.name < b.name
		end)
		local content = {}
		for _, line in ipairs(lines) do
			content[#content + 1] = line.text
		end
		leaderstatsController:SetContent(#content > 0 and table.concat(content, "\n") or "No data")
		local attributes = LocalPlayer:GetAttributes()
		local names = {}
		for name in pairs(attributes) do
			names[#names + 1] = name
		end
		table.sort(names)
		local attrLines = {}
		for _, name in ipairs(names) do
			attrLines[#attrLines + 1] = name .. ": " .. formatStatValue(attributes[name])
		end
		attributesController:SetContent(#attrLines > 0 and table.concat(attrLines, "\n") or "No data")
	end

	local function computeNextGoal()
		local money = state.money or GameData.BigNumber.zero()
		local moneyNumber = GameData.BigNumber.toNumber(money)
		local holding = LocalPlayer:GetAttribute("holdingChest")
		if holding and state.chestPrice then
			local remaining = math.max(0, state.chestPrice - moneyNumber)
			return "Unlock " .. tostring(holding)
				.. "\nCost: " .. GameData.Formulas.formatPriceNumber(state.chestPrice)
				.. "\nCurrent: " .. GameData.Formulas.formatPriceNumber(moneyNumber)
				.. "\nRemaining: " .. GameData.Formulas.formatPriceNumber(remaining)
		end
		local gate = GameData.Helper.MONEY_UI_UNLOCK_AT
		local netLog = LocalPlayer:GetAttribute("NetWorthLog") or 0
		if netLog < math.log10(gate) - 1e-9 then
			local remaining = GameData.BigNumber.subtract(GameData.BigNumber.fromNumber(gate), money)
			return "Unlock Money UI"
				.. "\nRequired: " .. tostring(gate)
				.. "\nCurrent: " .. GameData.Formulas.formatNumberBigNumber(money)
				.. "\nRemaining: " .. GameData.Formulas.formatNumberBigNumber(remaining)
		end
		local collectedCount = 0
		for _ in pairs(state.collected) do
			collectedCount = collectedCount + 1
		end
		if collectedCount < GameData.Collection.TotalUnits then
			local nextUnit = nil
			for tier = 1, GameData.Collection.TotalUnits do
				if not state.collected[tier] then
					nextUnit = tier
					break
				end
			end
			return "Complete Collection"
				.. "\nCollected: " .. collectedCount .. " / " .. GameData.Collection.TotalUnits
				.. (nextUnit and ("\nNext missing: Unit" .. nextUnit) or "")
		end
		return "All known goals met\nCollection: " .. collectedCount .. " / " .. GameData.Collection.TotalUnits
	end

	local foundCount = 0
	local missingNames = {}
	for name, entry in pairs(RemoteSchema) do
		local remote = resolve(ReplicatedStorage, table.unpack(entry.path))
		resolvedRemotes[name] = remote
		if remote then
			foundCount = foundCount + 1
		else
			table.insert(missingNames, name)
		end
	end

	local statisticsTab = Window:CreateTab("Statistics", 10723434711)
	local _, _, _, leaderstatsCtrl = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	leaderstatsController = leaderstatsCtrl
	local _, _, _, attributesCtrl = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
	attributesController = attributesCtrl

	local farmTab = Window:CreateTab("Auto Farm", 79849902253197)
	local masterToggle = farmTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Master chain: loot, chest pickup, chest unlock, abilities. Uses the same modules as the individual toggles.",
		Flag = "SUSHI_Master",
		CurrentValue = false,
		Callback = function(value)
			state.master = value
			for name in pairs(moduleFunctions) do
				refreshModule(name)
			end
		end,
	})
	automationToggles[#automationToggles + 1] = masterToggle

	farmTab:CreateSection({Name = "Loot", Description = "LootPickup verified from LootPickupScript"})
	local autoLootToggle = farmTab:CreateToggle({
		Name = "Auto Loot",
		Description = "Scans the Loot collision group around you and fires LootPickup with real LootTier values.",
		Flag = "SUSHI_AutoLoot",
		CurrentValue = false,
		Callback = function(value)
			state.flags.AutoLoot = value
			refreshModule("AutoLoot")
		end,
	})
	automationToggles[#automationToggles + 1] = autoLootToggle
	farmTab:CreateSlider({
		Name = "Loot Scan Delay",
		Description = "Seconds between loot scans. Never below the 0.1s remote minimum.",
		Range = {0.1, 2},
		Increment = 0.05,
		CurrentValue = 0.25,
		Suffix = "s",
		Flag = "SUSHI_LootDelay",
		Callback = function(value)
			state.lootDelay = value
		end,
	})

	farmTab:CreateSection({Name = "Chests", Description = "ChestPickup, UnlockChest, DiscardChest"})
	local autoChestToggle = farmTab:CreateToggle({
		Name = "Auto Chest Pickup",
		Description = "Picks up nearby chests matching the rarity filter. Skipped while a Tool is equipped.",
		Flag = "SUSHI_AutoChest",
		CurrentValue = false,
		Callback = function(value)
			state.flags.AutoChest = value
			refreshModule("AutoChest")
		end,
	})
	automationToggles[#automationToggles + 1] = autoChestToggle
	farmTab:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Chest rarity filter from BoatConfig.RARITY. Applied before ChestPickup is fired.",
		Options = GameData.RarityOrder,
		CurrentOption = "Basic",
		Flag = "SUSHI_MinRarity",
		Callback = function(option)
			state.minimumRarity = option
		end,
	})
	local autoUnlockToggle = farmTab:CreateToggle({
		Name = "Auto Unlock Chest",
		Description = "Fires UnlockChest only while holding a chest and the known price is affordable.",
		Flag = "SUSHI_AutoUnlock",
		CurrentValue = false,
		Callback = function(value)
			state.flags.AutoUnlock = value
			refreshModule("AutoUnlock")
		end,
	})
	automationToggles[#automationToggles + 1] = autoUnlockToggle
	farmTab:CreateButton({
		Name = "Unlock Chest Now",
		Description = "Spends money to unlock the held chest. Server price validation is unverified.",
		Interact = "Unlock",
		Callback = function()
			if not LocalPlayer:GetAttribute("holdingChest") then
				Gui:Notify({Title = "No Chest", Content = "You are not holding a chest.", Duration = 3})
				return
			end
			Gui:ConfirmationAction({
				Title = "Unlock Chest",
				Message = "Spend money to unlock the held chest?",
				ConfirmText = "Unlock",
				CancelText = "Cancel",
				OnConfirm = function()
					fireByName("UnlockChest")
				end,
			})
		end,
	})
	farmTab:CreateButton({
		Name = "Discard Chest",
		Description = "Destroys the held chest. This cannot be undone.",
		Interact = "Discard",
		Callback = function()
			if not LocalPlayer:GetAttribute("holdingChest") then
				Gui:Notify({Title = "No Chest", Content = "You are not holding a chest.", Duration = 3})
				return
			end
			Gui:ConfirmationAction({
				Title = "Discard Chest",
				Message = "Discard the held chest permanently?",
				ConfirmText = "Discard",
				CancelText = "Cancel",
				OnConfirm = function()
					fireByName("DiscardChest")
				end,
			})
		end,
	})

	farmTab:CreateSection({Name = "Abilities", Description = "UseAbility gated by Ability_Ready attributes"})
	farmTab:CreateDropdown({
		Name = "Selected Ability",
		Description = "Ability id from DayEvents.ABILITIES. Cooldown 3600s, duration 60s.",
		Options = GameData.AbilityOrder,
		CurrentOption = "HappyChef",
		Flag = "SUSHI_Ability",
		Callback = function(option)
			state.selectedAbility = option
		end,
	})
	local autoAbilitiesToggle = farmTab:CreateToggle({
		Name = "Auto Abilities",
		Description = "Fires UseAbility for the selected ability when Ability_<id>_Ready has passed.",
		Flag = "SUSHI_AutoAbilities",
		CurrentValue = false,
		Callback = function(value)
			state.flags.AutoAbilities = value
			refreshModule("AutoAbilities")
		end,
	})
	automationToggles[#automationToggles + 1] = autoAbilitiesToggle
	farmTab:CreateButton({
		Name = "Use Happy Chef",
		Description = "2x chef skill for 60s. Requires the Ready attribute to have passed.",
		Interact = "Use",
		Callback = function()
			local ready = LocalPlayer:GetAttribute("Ability_HappyChef_Ready") or 0
			if ready > Workspace:GetServerTimeNow() then
				Gui:Notify({Title = "On Cooldown", Content = "Happy Chef is not ready yet.", Duration = 3})
				return
			end
			fireByName("UseAbility", "HappyChef")
		end,
	})
	farmTab:CreateButton({
		Name = "Use Fishing Bait",
		Description = "2x faster fishing for 60s. Requires the Ready attribute to have passed.",
		Interact = "Use",
		Callback = function()
			local ready = LocalPlayer:GetAttribute("Ability_FishingBait_Ready") or 0
			if ready > Workspace:GetServerTimeNow() then
				Gui:Notify({Title = "On Cooldown", Content = "Throw Bait is not ready yet.", Duration = 3})
				return
			end
			fireByName("UseAbility", "FishingBait")
		end,
	})

	farmTab:CreateSection({Name = "Status", Description = "Live farm state"})
	local _, _, _, farmCtrl = farmTab:CreateParagraph({Title = "Farm Status", Content = "No data"})
	farmStatusController = farmCtrl

	local employeesTab = Window:CreateTab("Employees", 110726132991640)
	employeesTab:CreateSection({Name = "Employee Toggles", Description = "EmployeeToggle requires the matching gamepass attribute"})
	for _, key in ipairs(GameData.EmployeeOrder) do
		local employee = GameData.Employees[key]
		local owned = LocalPlayer:GetAttribute(employee.attr) == true
		local initialValue = owned and (LocalPlayer:GetAttribute("EMP_" .. key) ~= false)
		state.employeeDesired[key] = initialValue
		employeesTab:CreateToggle({
			Name = employee.name,
			Description = employee.desc .. ". Pass id: " .. tostring(GameData.Gamepasses[employee.pass]),
			Flag = "SUSHI_Emp_" .. key,
			CurrentValue = initialValue,
			Callback = function(value)
				state.employeeDesired[key] = value
				if state.constructed then
					applyEmployee(key, value)
				end
			end,
		})
	end
	employeesTab:CreateSection({Name = "Fish Trader", Description = "TraderThreshold verified 0.6 to 1.5"})
	employeesTab:CreateSlider({
		Name = "Trader Threshold",
		Description = "Target deposit price. Applied only within 16 studs of the Fish Trader.",
		Range = {GameData.Helper.TRADER_MIN, GameData.Helper.TRADER_MAX},
		Increment = 0.1,
		CurrentValue = GameData.Helper.TRADER_DEFAULT,
		Suffix = "x",
		Flag = "SUSHI_TraderThreshold",
		Callback = function(value)
			state.traderThreshold = math.round(value * 10) / 10
		end,
	})
	employeesTab:CreateButton({
		Name = "Apply Trader Threshold",
		Description = "Fires TraderThreshold after the proximity check from EmployeeClient.",
		Interact = "Apply",
		Callback = function()
			local plot = getPlot()
			local head = plot and resolve(plot, "Employees", "FishTrader", "Head")
			local _, _, rootPart = getCharacter()
			if head and rootPart and (rootPart.Position - head.Position).Magnitude <= GameData.Scan.TraderRange then
				LocalPlayer:SetAttribute("TraderThreshold", state.traderThreshold)
				fireByName("TraderThreshold", state.traderThreshold)
			else
				Gui:Notify({Title = "Too Far", Content = "Move within 16 studs of the Fish Trader.", Duration = 3})
			end
		end,
	})

	local progressTab = Window:CreateTab("Rebirth and Progress", 134523847350480)
	local _, _, _, goalCtrl = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	nextGoalController = goalCtrl
	local _, _, _, worldCtrl = progressTab:CreateParagraph({Title = "World Clock", Content = "No data"})
	worldController = worldCtrl
	progressTab:CreateParagraph({
		Title = "Progression Notes",
		Content = "No rebirth mechanic exists in the provided files. Gates: Money UI at NetWorthLog >= log10(50), collection of 24 units, chest tiers 1 to 6. Row1 to Row9 unlock requirements are server side and unverified.",
	})

	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	teleportTab:CreateSection({Name = "Targets", Description = "Locations resolved from verified file paths"})
	teleportTab:CreateDropdown({
		Name = "Target",
		Description = "Verified plot and harbour locations. Selection only, movement runs from the button.",
		Options = GameData.Targets,
		CurrentOption = "Home Plot",
		Flag = "SUSHI_Target",
		Callback = function(option)
			state.selectedTarget = option
		end,
	})
	teleportTab:CreateDropdown({
		Name = "Movement Method",
		Description = "Teleport is instant, Tween glides, Click To Move walks with Humanoid:MoveTo.",
		Options = {"Teleport", "Tween", "Click To Move"},
		CurrentOption = "Teleport",
		Flag = "SUSHI_MoveMethod",
		Callback = function(option)
			state.movementMethod = option
		end,
	})
	local clickDestinationToggle = teleportTab:CreateToggle({
		Name = "Click Destination",
		Description = "When ON, the next world click or tap moves the character there. UI clicks are ignored.",
		Flag = "SUSHI_ClickDest",
		CurrentValue = false,
		Callback = function(value)
			state.clickDestination = value
			if not value then
				for i = #schedulerQueue, 1, -1 do
					if schedulerQueue[i].owner == "ManualClick" then
						jobKeys[jobKey(schedulerQueue[i])] = nil
						table.remove(schedulerQueue, i)
					end
				end
				hideMarker()
			end
		end,
	})
	automationToggles[#automationToggles + 1] = clickDestinationToggle
	teleportTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Shows a small neon marker at the click destination.",
		Flag = "SUSHI_ShowMarker",
		CurrentValue = true,
		Callback = function(value)
			state.showMarker = value
			if not value then
				hideMarker()
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Follows PathfindingService waypoints when the method is Click To Move.",
		Flag = "SUSHI_Pathfinding",
		CurrentValue = false,
		Callback = function(value)
			state.usePathfinding = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Studs per second for the Tween method.",
		Range = {10, 200},
		Increment = 5,
		CurrentValue = 60,
		Suffix = " sps",
		Flag = "SUSHI_TweenSpeed",
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance in studs considered as arrived.",
		Range = {1, 20},
		Increment = 1,
		CurrentValue = 4,
		Suffix = " studs",
		Flag = "SUSHI_ArrivalDist",
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Seconds before walking falls back to Tween.",
		Range = {3, 60},
		Increment = 1,
		CurrentValue = 12,
		Suffix = "s",
		Flag = "SUSHI_MoveTimeout",
		Callback = function(value)
			state.moveTimeout = value
		end,
	})
	teleportTab:CreateButton({
		Name = "Move To Selected",
		Description = "Submits a movement job to the selected target using the selected method.",
		Interact = "Move",
		Callback = function()
			local position = getTargetPosition(state.selectedTarget)
			if not position then
				Gui:Notify({Title = "Target Missing", Content = state.selectedTarget .. " could not be resolved.", Duration = 3})
				return
			end
			local destination = position + Vector3.new(0, GameData.Inferred.StandOffset, 0)
			submitJob({
				owner = "ManualMove",
				priority = 80,
				targetKey = state.selectedTarget,
				run = function(token)
					return moveTo(destination, token)
				end,
			})
		end,
	})
	teleportTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels only manual click and manual move jobs.",
		Interact = "Cancel",
		Callback = function()
			for i = #schedulerQueue, 1, -1 do
				local owner = schedulerQueue[i].owner
				if owner == "ManualClick" or owner == "ManualMove" then
					jobKeys[jobKey(schedulerQueue[i])] = nil
					table.remove(schedulerQueue, i)
				end
			end
			if currentJob and (currentJob.owner == "ManualClick" or currentJob.owner == "ManualMove") then
				currentJob.token.cancelled = true
			end
			hideMarker()
		end,
	})
	teleportTab:CreateButton({
		Name = "Teleport Home (Server)",
		Description = "Fires the verified TeleportHome remote. The server performs the teleport.",
		Interact = "Home",
		Callback = function()
			fireByName("TeleportHome")
		end,
	})

	local utilsTab = Window:CreateTab("Utils", 10723407389)
	utilsTab:CreateSection({Name = "Controls", Description = "Framework utilities"})
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns off every automation toggle, bumps loop generations and clears the movement queue.",
		Interact = "Stop All",
		Callback = function()
			for _, toggle in ipairs(automationToggles) do
				toggle.Set(false)
			end
			for name in pairs(moduleFunctions) do
				state.flags[name] = false
				setLoop(name, false, 0.1, moduleFunctions[name])
			end
			for i = #schedulerQueue, 1, -1 do
				jobKeys[jobKey(schedulerQueue[i])] = nil
				table.remove(schedulerQueue, i)
			end
			if currentJob then
				currentJob.token.cancelled = true
			end
			characterRegistrations = {}
			hideMarker()
			Gui:Notify({Title = "Stopped", Content = "All automation stopped.", Duration = 3})
		end,
	})
	local antiAfkToggle = utilsTab:CreateToggle({
		Name = "Anti AFK",
		Description = "Uses VirtualUser on Idled when available to prevent the 20 minute kick.",
		Flag = "SUSHI_AntiAfk",
		CurrentValue = false,
		Callback = function(value)
			state.antiAfk = value
		end,
	})
	automationToggles[#automationToggles + 1] = antiAfkToggle
	state.muteMusic = LocalPlayer:GetAttribute("musicMuted") or false
	utilsTab:CreateToggle({
		Name = "Mute Music",
		Description = "Mirrors MuteMusicScript: sets musicMuted locally and fires ToggleMusicMuted.",
		Flag = "SUSHI_MuteMusic",
		CurrentValue = state.muteMusic,
		Callback = function(value)
			state.muteMusic = value
			if state.constructed then
				LocalPlayer:SetAttribute("musicMuted", value)
				fireByName("ToggleMusicMuted", value)
			end
		end,
	})
	local walkSpeedToggle = utilsTab:CreateToggle({
		Name = "WalkSpeed Modifier",
		Description = "Applies the slider value through the shared CharacterController. Original speed is restored.",
		Flag = "SUSHI_WalkSpeedOn",
		CurrentValue = false,
		Callback = function(value)
			state.walkSpeedEnabled = value
			if value then
				characterRegistrations.WalkSpeed = state.walkSpeedValue
			else
				characterRegistrations.WalkSpeed = nil
			end
		end,
	})
	automationToggles[#automationToggles + 1] = walkSpeedToggle
	utilsTab:CreateSlider({
		Name = "WalkSpeed Value",
		Description = "Default Roblox WalkSpeed is 16 (inferred, not defined in the game files).",
		Range = {16, 200},
		Increment = 1,
		CurrentValue = 16,
		Flag = "SUSHI_WalkSpeed",
		Callback = function(value)
			state.walkSpeedValue = value
			if state.walkSpeedEnabled then
				characterRegistrations.WalkSpeed = value
			end
		end,
	})

	local experimentalTab = Window:CreateTab("Experimental", 105880007925936)
	experimentalTab:CreateSection({Name = "Purchase Prompts", Description = "Warning: these open real purchase prompts. Server validation is unverified."})
	for index = 1, 3 do
		experimentalTab:CreateButton({
			Name = "Buy Cash Offer " .. index,
			Description = "Fires PromptBuyCurrency(" .. index .. "). Opens a purchase prompt. May desync or be rejected.",
			Interact = "Prompt",
			Callback = function()
				Gui:ConfirmationAction({
					Title = "Purchase Prompt",
					Message = "Open the cash purchase prompt for offer " .. index .. "?",
					ConfirmText = "Open",
					CancelText = "Cancel",
					OnConfirm = function()
						fireByName("PromptBuyCurrency", index)
					end,
				})
			end,
		})
	end
	experimentalTab:CreateButton({
		Name = "Buy Money Multiplier",
		Description = "Fires PromptBuyMoneyMult(). Opens a purchase prompt. May desync or be rejected.",
		Interact = "Prompt",
		Callback = function()
			Gui:ConfirmationAction({
				Title = "Purchase Prompt",
				Message = "Open the money multiplier purchase prompt?",
				ConfirmText = "Open",
				CancelText = "Cancel",
				OnConfirm = function()
					fireByName("PromptBuyMoneyMult")
				end,
			})
		end,
	})

	local signalHandlers = {
		UpdateCurrencyEvent = function(_, new, cashMult)
			if type(new) == "table" then
				state.money = new
			end
			state.cashMult = cashMult
			statsDirty = true
		end,
		UpdateLootEvent = function(total)
			if type(total) == "table" then
				state.loot = total
			end
		end,
		UpdateChestUnlockCost = function(price, forceOpen)
			state.chestPrice = price
			state.forceOpen = forceOpen and true or false
		end,
		UpdateCollection = function(collected, newTier)
			if type(collected) == "table" then
				local set = {}
				for _, tier in ipairs(collected) do
					set[tier] = true
				end
				state.collected = set
			end
			if type(newTier) == "number" and newTier > 1 then
				Gui:Notify({Title = "New Unit", Content = "Unit" .. newTier .. " added to the collection.", Duration = 3})
			end
		end,
		UpdateTotalCount = function(count)
			if type(count) == "number" then
				state.totalCount = count
			end
		end,
		BoatEvent = function(kind, plotName, boatName, resultTier)
			if kind == "hired" then
				local plot = getPlot()
				if plot and plot.Name == plotName then
					state.lastBoat = {boat = boatName, result = resultTier}
				end
			end
		end,
	}
	for name, handler in pairs(signalHandlers) do
		local remote = resolvedRemotes[name]
		if remote and remote:IsA("RemoteEvent") then
			connections[#connections + 1] = remote.OnClientEvent:Connect(function(...)
				local ok = pcall(handler, ...)
				return ok
			end)
		end
	end

	connections[#connections + 1] = LocalPlayer.AttributeChanged:Connect(function()
		statsDirty = true
	end)
	connections[#connections + 1] = LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			attachLeaderstats(child)
		end
	end)
	connections[#connections + 1] = LocalPlayer.CharacterAdded:Connect(function()
		hideMarker()
		statsDirty = true
	end)
	connections[#connections + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not state.clickDestination or gameProcessed then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local ray
		if input.UserInputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local mousePos = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
		end
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local char = LocalPlayer.Character
		rayParams.FilterDescendantsInstances = char and {char} or {}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, rayParams)
		if not result then
			notifyThrottled("nodest", "No Destination", "No valid destination under the pointer.", 4)
			return
		end
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return
		end
		local lift = humanoid.HipHeight + rootPart.Size.Y / 2
		local position = result.Position + Vector3.new(0, lift, 0)
		showMarker(position)
		submitJob({
			owner = "ManualClick",
			priority = 90,
			targetKey = math.floor(position.X) .. "," .. math.floor(position.Z),
			run = function(token)
				local ok = moveTo(position, token)
				hideMarker()
				return ok
			end,
		})
	end)

	local virtualUser = nil
	pcall(function()
		virtualUser = game:GetService("VirtualUser")
	end)
	connections[#connections + 1] = LocalPlayer.Idled:Connect(function()
		if state.antiAfk and virtualUser then
			pcall(function()
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end
	end)

	local initialStats = LocalPlayer:FindFirstChild("leaderstats")
	if not initialStats then
		local ok, result = pcall(function()
			return LocalPlayer:WaitForChild("leaderstats", 5)
		end)
		if ok then
			initialStats = result
		end
	end
	attachLeaderstats(initialStats)

	setLoop("StatisticsRefresh", true, function()
		return 0.5
	end, function()
		if statsDirty then
			statsDirty = false
			rebuildStatistics()
		end
	end)

	setLoop("MovementScheduler", true, function()
		return 0.1
	end, function()
		if currentJob then
			return
		end
		if #schedulerQueue == 0 then
			if originPosition then
				local target = originPosition
				originPosition = nil
				moveTo(target, {})
			end
			return
		end
		table.sort(schedulerQueue, function(a, b)
			if a.priority == b.priority then
				return a.submittedAt < b.submittedAt
			end
			return a.priority > b.priority
		end)
		local job = table.remove(schedulerQueue, 1)
		jobKeys[jobKey(job)] = nil
		if not originPosition then
			local _, _, rootPart = getCharacter()
			if rootPart then
				originPosition = rootPart.Position
			end
		end
		currentJob = job
		pcall(job.run, job.token)
		currentJob = nil
		if job.token.cancelled and job.requeueOnce and not job.requeued then
			job.requeued = true
			job.token = {cancelled = false}
			jobKeys[jobKey(job)] = true
			table.insert(schedulerQueue, job)
		end
		if not getCharacter() then
			originPosition = nil
		end
	end)

	setLoop("CharacterController", true, function()
		return 0.25
	end, function()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local desired = nil
		for _, value in pairs(characterRegistrations) do
			if not desired or value > desired then
				desired = value
			end
		end
		if desired then
			if originalWalkSpeed == nil then
				originalWalkSpeed = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= desired then
				humanoid.WalkSpeed = desired
			end
		elseif originalWalkSpeed then
			if humanoid.WalkSpeed ~= originalWalkSpeed then
				humanoid.WalkSpeed = originalWalkSpeed
			end
			originalWalkSpeed = nil
		end
	end)

	setLoop("FarmStatus", true, function()
		return 0.5
	end, function()
		if not farmStatusController then
			return
		end
		local money = state.money and GameData.Formulas.formatNumberBigNumber(state.money) or "0"
		local loot = state.loot and GameData.Formulas.formatNumberBigNumber(state.loot) or "0"
		local collectedCount = 0
		for _ in pairs(state.collected) do
			collectedCount = collectedCount + 1
		end
		local holding = LocalPlayer:GetAttribute("holdingChest") or "None"
		local price = state.chestPrice and GameData.Formulas.formatPriceNumber(state.chestPrice) or "Unknown"
		local lines = {
			"Money: " .. money,
			"Fish: " .. loot,
			"Holding: " .. tostring(holding),
			"Unlock Price: " .. price,
			"Collection: " .. collectedCount .. " / " .. GameData.Collection.TotalUnits,
			"Total Collected: " .. GameData.Formulas.formatNumberCommas(state.totalCount),
		}
		if state.lastBoat then
			lines[#lines + 1] = "Last Boat: " .. tostring(state.lastBoat.boat) .. " -> Unit" .. tostring(state.lastBoat.result)
		end
		for _, id in ipairs(GameData.AbilityOrder) do
			if GameData.Formulas.abilityActive(id) then
				lines[#lines + 1] = GameData.Abilities[id].name .. ": Active"
			end
		end
		local running = {}
		for name, active in pairs(state.flags) do
			if active or state.master then
				running[#running + 1] = name
			end
		end
		lines[#lines + 1] = "Running: " .. (#running > 0 and table.concat(running, ", ") or "None")
		farmStatusController:SetContent(table.concat(lines, "\n"))
	end)

	setLoop("ProgressStatus", true, function()
		return 1
	end, function()
		if nextGoalController then
			nextGoalController:SetContent(computeNextGoal())
		end
		if worldController then
			local st = GameData.Formulas.dayState()
			local lines = {"Time: " .. GameData.Formulas.dayFormat(st)}
			lines[#lines + 1] = "Night: " .. (GameData.Formulas.isNight(st) and "Yes" or "No")
			local price = Workspace:GetAttribute("FishPrice")
			if price then
				lines[#lines + 1] = "Fish Price: " .. string.format("%.1fx", price)
			end
			local nextUpdate = Workspace:GetAttribute("FishPriceNext")
			if nextUpdate then
				lines[#lines + 1] = "Market update in: " .. math.ceil(nextUpdate) .. "s"
			end
			local active = GameData.Formulas.publishedActive()
			local names = {}
			for _, ev in ipairs(active) do
				names[#names + 1] = ev.name
			end
			lines[#lines + 1] = "Active Events: " .. (#names > 0 and table.concat(names, ", ") or "None")
			local effects = GameData.Formulas.effectsOf(active)
			lines[#lines + 1] = "Spend Mult: " .. string.format("%.1fx", effects.spend)
			lines[#lines + 1] = "Double Fish: " .. math.floor(effects.doubleFish * 100) .. "%"
			local candidates = GameData.Formulas.candidatesAt(st)
			local upcoming = nil
			for _, id in ipairs(GameData.EventOrder) do
				local ev = GameData.Events[id]
				if GameData.Formulas.runsOn(ev, st.totalDays) and ev.start > st.hour then
					upcoming = ev
					break
				end
			end
			if upcoming then
				local seconds = GameData.Formulas.secondsUntilHour(upcoming.start, st)
				lines[#lines + 1] = "Next today: " .. upcoming.name .. " in " .. math.floor(seconds / 60) .. "m " .. math.floor(seconds % 60) .. "s"
			elseif #candidates == 0 then
				lines[#lines + 1] = "Next today: None"
			end
			worldController:SetContent(table.concat(lines, "\n"))
		end
	end)

	state.constructed = true
	for key, desired in pairs(state.employeeDesired) do
		applyEmployee(key, desired)
	end
	if state.muteMusic ~= (LocalPlayer:GetAttribute("musicMuted") or false) then
		LocalPlayer:SetAttribute("musicMuted", state.muteMusic)
		fireByName("ToggleMusicMuted", state.muteMusic)
	end
	for name in pairs(moduleFunctions) do
		refreshModule(name)
	end

	local missingText = ""
	if #missingNames > 0 then
		missingText = ": " .. table.concat(missingNames, ", ", 1, math.min(3, #missingNames))
	end
	Gui:Notify({
		Title = "Remote Check",
		Content = foundCount .. " remotes found, " .. #missingNames .. " missing" .. missingText,
		Duration = 5,
	})

	local Tabs = {statisticsTab, farmTab, employeesTab, progressTab, teleportTab, utilsTab, experimentalTab}

	local function Unload()
		state.running = false
		for name in pairs(generations) do
			generations[name] = generations[name] + 1
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		connections = {}
		for _, conn in ipairs(statConnections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		statConnections = {}
		if currentJob then
			currentJob.token.cancelled = true
		end
		for i = #schedulerQueue, 1, -1 do
			jobKeys[jobKey(schedulerQueue[i])] = nil
			table.remove(schedulerQueue, i)
		end
		cancelTween()
		local _, humanoid = getCharacter()
		if humanoid and originalWalkSpeed then
			humanoid.WalkSpeed = originalWalkSpeed
		end
		characterRegistrations = {}
		if markerPart then
			markerPart:Destroy()
			markerPart = nil
		end
	end

	return {Tabs = Tabs, Unload = Unload}
end

return Framework