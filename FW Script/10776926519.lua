local Framework = {}

function Framework.AddScript(Window, Gui)
	local Svc = {}
	Svc.Players = game:GetService("Players")
	Svc.ReplicatedStorage = game:GetService("ReplicatedStorage")
	Svc.Workspace = game:GetService("Workspace")
	Svc.RunService = game:GetService("RunService")
	Svc.UserInputService = game:GetService("UserInputService")
	Svc.TweenService = game:GetService("TweenService")
	Svc.PathfindingService = game:GetService("PathfindingService")

	local Move = {
		ActionDelay = 1,
		PostMoveDelay = 1,
		InvokeTimeout = 5,
		JobTimeout = 60,
		StallTimeout = 8,
		BlacklistTime = 30,
		MaxStepAttempts = 2
	}

	local GuardKey = "HeroThrowFrameworkInstance"
	local shuttingDown = false
	local connections = {}
	local cleanups = {}
	local generations = {}
	local notifyTimes = {}
	local notifySent = {}
	local toggleRegistry = {}
	local defaultOnToggles = {}
	local paragraphs = {}

	local FarmState = {
		flags = {},
		selections = { MovementMethod = "Click To Move", MinRarity = "Common", TargetFood = "Apple", TeleportTarget = "Plot" },
		numbers = { tweenSpeed = 1, arrivalDistance = 4, moveTimeout = 12 },
		animSkip = {},
		tutorialPaused = false,
		tutorialAttempts = 0,
		throwBlockedUntil = 0,
		freeHeroAttempts = 0,
		inGroup = nil,
		lastNotice = "None",
		currentAction = "Idle",
		status = "Idle",
		perfectThrows = 0
	}

	local StatsState = { dirty = true, leaderstats = nil, statConnections = {} }
	local PlotState = { plotsFolder = nil, plot = nil }
	local PlotPoll = { folderResolved = false }
	local HookState = { installed = false, original = nil }

	local GameData = {}

	GameData.Throw = {
		TOP = 64,
		EDGE = 40,
		HALF = 44,
		FREE = 22,
		BIOME_LEN = 192,
		OLD_LEN = 96,
		STEP = 4,
		FLOOR0 = 52,
		SEG_LEN = 96,
		STAGES = 3,
		STRENGTH_OVER = 330000,
		STRENGTH_START = 10,
		COOLDOWN = 2.5,
		METER_SPEED = 0.7,
		PERFECT = 0.92,
		PERFECT_BONUS = 1.2,
		METER_SPREAD = 0.125,
		GOOD_POWER = 0.9,
		GOAL_PERFECT_FROM = 4,
		LUCK_SHOW = 10,
		LUCK_CAP = 90,
		Zone = { xMax = 47, zMin = 31, zMax = 40.5 }
	}

	local biomeList = {
		{ key = "NewYork", name = "New York" },
		{ key = "Gotham", name = "Gotham" },
		{ key = "Joker", name = "Joker Carnival" },
		{ key = "Amazon", name = "Amazon Island" },
		{ key = "Jungle", name = "Wakanda Jungle" },
		{ key = "Atlantis", name = "Atlantis" },
		{ key = "Ice", name = "Ice Fortress" },
		{ key = "Asgard", name = "Asgard" },
		{ key = "Space", name = "Cosmic Station" },
		{ key = "Avengers", name = "Avengers Tower" },
		{ key = "Multiverse", name = "Multiverse" },
		{ key = "XMansion", name = "X-Mansion" },
		{ key = "Titans", name = "Titans Tower" },
		{ key = "SpeedForce", name = "Speed Force" },
		{ key = "NegativeZone", name = "Negative Zone" },
		{ key = "Infinity", name = "Infinity Throne" },
		{ key = "Doomstadt", name = "Doomstadt" },
		{ key = "Doomwood", name = "Doomwood Forest" }
	}
	GameData.Biomes = biomeList
	GameData.BiomeStrength = {
		10, 150, 550, 1150, 2000, 2850, 3650, 6650, 8975, 14175,
		21675, 35300, 57800, 97350, 170700, 312000, 424500, 560850, 788000
	}
	GameData.BiomeGain = {
		5, 5, 5, 5, 5, 5, 5, 5, 5, 7,
		8, 9, 10, 12, 14, 16, 18, 20, 25
	}
	GameData.BiomeSegs = { 2, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10 }

	local function buildBiomeStarts()
		local starts = {}
		local lens = {}
		local z = GameData.Throw.EDGE
		for i = 1, #biomeList do
			starts[i] = z
			lens[i] = GameData.BiomeSegs[i] * GameData.Throw.SEG_LEN
			z = z + lens[i]
		end
		starts[#biomeList + 1] = z
		return starts, lens
	end
	GameData.BiomeStart, GameData.BiomeLens = buildBiomeStarts()

	function GameData.biomeAt(z)
		local n = #biomeList
		local i = 1
		while i < n and GameData.BiomeStart[i + 1] <= z do
			i = i + 1
		end
		return i, biomeList[i]
	end

	function GameData.floorY(biomeIndex)
		return GameData.Throw.FLOOR0 - GameData.Throw.STEP * (biomeIndex - 1)
	end

	function GameData.nextStrength(strength)
		for i = 1, #GameData.BiomeStrength do
			if (strength or 0) < GameData.BiomeStrength[i] then
				return GameData.BiomeStrength[i], biomeList[i]
			end
		end
		return nil, nil
	end

	local foodList = {
		{ key = "Carrot", name = "Carrot", price = 0, luck = 1, rarity = 1 },
		{ key = "Apple", name = "Apple", price = 100, luck = 1.2, rarity = 1 },
		{ key = "Banana", name = "Banana", price = 1200, luck = 1.4, rarity = 1 },
		{ key = "Toast", name = "Toast", price = 4000, luck = 1.6, rarity = 1 },
		{ key = "Croissant", name = "Croissant", price = 7000, luck = 1.8, rarity = 2 },
		{ key = "Chocolate", name = "Chocolate", price = 15000, luck = 2.1, rarity = 2 },
		{ key = "Mushroom", name = "Mushroom", price = 25000000, luck = 2.4, rarity = 2 },
		{ key = "Bacon", name = "Bacon", price = 160000000, luck = 2.7, rarity = 2 },
		{ key = "Burger", name = "Burger", price = 75000000000, luck = 3.1, rarity = 3 },
		{ key = "Shank", name = "Shank", price = 560000000000, luck = 3.5, rarity = 3 },
		{ key = "Fillet", name = "Fillet", price = 22000000000000, luck = 4, rarity = 3 },
		{ key = "Steak", name = "Steak", price = 220000000000000, luck = 4.6, rarity = 3 },
		{ key = "RoyalSteak", name = "Royal Steak", price = 1.1e16, luck = 5.3, rarity = 3 },
		{ key = "GoldenApple", name = "Golden Apple", price = 1.5e18, luck = 6, rarity = 4 },
		{ key = "CrystalMelon", name = "Crystal Melon", price = 2.5e19, luck = 7, rarity = 4 },
		{ key = "EmberBacon", name = "Ember Bacon", price = 7.9e20, luck = 8, rarity = 4 },
		{ key = "LavaSteak", name = "Lava Steak", price = 1.2e22, luck = 9, rarity = 4 },
		{ key = "ElderStrawberry", name = "Elder Strawberry", price = 2.2e24, luck = 10, rarity = 5 },
		{ key = "PhoenixFillet", name = "Phoenix Fillet", price = 1.1e25, luck = 11, rarity = 5 },
		{ key = "StarJelly", name = "Star Jelly", price = 1e27, luck = 12, rarity = 5 },
		{ key = "DragonsApple", name = "Dragon's Apple", price = 1.1e28, luck = 13, rarity = 5 },
		{ key = "StarlightDonut", name = "Starlight Donut", price = 1.9e30, luck = 14, rarity = 5 },
		{ key = "Glowshroom", name = "Glowshroom", price = 5.3e31, luck = 15, rarity = 6 },
		{ key = "SundaeTower", name = "Sundae Tower", price = 2.6e33, luck = 16, rarity = 6 },
		{ key = "GoldenCorn", name = "Golden Corn", price = 1.9e35, luck = 17, rarity = 6 },
		{ key = "RoastTurkey", name = "Roast Turkey", price = 2.3e36, luck = 18, rarity = 6 },
		{ key = "CaramelApple", name = "Caramel Apple", price = 3.5e38, luck = 19, rarity = 7 },
		{ key = "CandyCorn", name = "Candy Corn", price = 5e39, luck = 20, rarity = 7 },
		{ key = "HotCider", name = "Hot Cider", price = 5.5e41, luck = 21, rarity = 7 },
		{ key = "GoldenPumpkin", name = "Golden Pumpkin", price = 2.8e42, luck = 22, rarity = 7 },
		{ key = "GhostChowder", name = "Ghost Chowder", price = 1.4e44, luck = 23, rarity = 7 },
		{ key = "CalamariRings", name = "Calamari Rings", price = 1.2e45, luck = 25, rarity = 8 },
		{ key = "PhantomLobster", name = "Phantom Lobster", price = 1.3e47, luck = 26, rarity = 8 },
		{ key = "ToxicDonut", name = "Toxic Donut", price = 1.1e48, luck = 28, rarity = 8 },
		{ key = "MutantMelon", name = "Mutant Melon", price = 2e50, luck = 30, rarity = 8 }
	}
	GameData.Foods = foodList
	GameData.FoodByKey = {}
	for i, food in ipairs(foodList) do
		food.order = i
		GameData.FoodByKey[food.key] = food
	end

	GameData.Economy = {
		FREE_FOOD = "Carrot",
		FOOD_V = 2,
		ECON_V = 5,
		BIG_UPDATE_V = 2,
		RESET_GIFT_LUCKY = 3,
		SLOTS = { 10, 12, 14, 16, 18, 20, 22 },
		EXPAND_PRICE = { 500, 39000000, 66000000000, 4.5e16, 3.5e22, 1.4e28 },
		SELL_SECONDS = 25,
		TRAIN_CLICK = 0.3,
		TRAIN_AUTO = 0.6,
		PUNCH_XP = 2,
		TUTORIAL_TRAIN_MULT = 3,
		STARTER_FULL_BIOME = 3,
		STARTER_FADE_STRENGTH = 1150,
		PUNCHES_NEW = 1.5,
		MAX_PUNCHES = 20,
		TRAIN_START_GROW = 0.0454,
		TRAIN_END_PUNCHES = 5,
		BAG_STEP = 8,
		BAG_MAX = 35,
		INDEX_MONEY_SECONDS = 600,
		INDEX_LEVELS = 1,
		LUCK_CAP = 90
	}
	GameData.Economy.PunchesLate = {
		[11] = 1.3, [12] = 0.95, [13] = 0.81, [14] = 0.61, [15] = 0.42,
		[16] = 0.66, [17] = 0.68, [18] = 0.59
	}

	function GameData.Economy.owns(player, foodKey)
		if foodKey == GameData.Economy.FREE_FOOD then
			return true
		end
		return (player:GetAttribute("Stock_" .. foodKey) or 0) > 0
	end

	function GameData.Economy.xpPerPunch(trainLevel, bagLevel)
		return GameData.Economy.PUNCH_XP * GameData.Economy.BAG_STEP ^ math.clamp(bagLevel or 0, 0, GameData.Economy.BAG_MAX)
	end

	function GameData.Economy.sellValue(income)
		return math.max(1, math.floor((income or 0) * GameData.Economy.SELL_SECONDS))
	end

	local bagNames = {
		"Street Bag", "Taxi Bag", "Gargoyle Bag", "Bat Bag", "Clown Bag", "Joker Bag",
		"Lasso Bag", "Amazon Bag", "Panther Bag", "Vibranium Bag", "Coral Bag", "Trident Bag",
		"Frost Bag", "Crystal Bag", "Rune Bag", "Thunder Bag", "Meteor Bag", "Cosmic Bag",
		"Shield Bag", "Arc Bag", "Portal Bag", "Infinity Bag", "Mutant Bag", "Cerebro Bag",
		"Titan Bag", "Starbolt Bag", "Bolt Bag", "Speed Force Bag", "Zone Bag", "Doom Bag",
		"Gem Bag", "Sovereign Bag", "Latveria Bag", "Doombot Bag", "Moss Bag", "Witch Bag"
	}
	GameData.Bags = {
		PRICES = {
			0, 1200, 2500, 6000, 15000, 29000000, 140000000, 32000000000, 68000000000, 8600000000000,
			500000000000000, 9500000000000000, 2e16, 7.2e18, 3.3e19, 1.2e21, 2.1e22, 2.7e24,
			1.8e25, 1.2e27, 1.7e28, 1.9e30, 4.8e31, 1.1e33, 6.4e34, 1.1e36, 1.1e37, 1.1e39,
			3.4e40, 6e41, 6.7e42, 1e44, 2.2e45, 7.8e46, 1.5e48, 1.3e50
		},
		PRICE_SECONDS = { 1500, 8000 },
		FIRST_PRICE = 25,
		MAX = 35,
		TIERS = {}
	}
	for tier = 0, GameData.Bags.MAX do
		GameData.Bags.TIERS[tier] = {
			level = tier,
			biome = tier // 2 + 1,
			step = tier % 2,
			name = bagNames[tier + 1],
			price = GameData.Bags.PRICES[tier + 1],
			mult = GameData.Economy.BAG_STEP ^ tier
		}
	end

	function GameData.short(value)
		local suffixes = {
			"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc",
			"Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg"
		}
		local v = value or 0
		local i = 1
		while math.abs(v) >= 1000 and i < #suffixes do
			v = v / 1000
			i = i + 1
		end
		if v >= 100 then
			return string.format("%d", math.floor(v)) .. suffixes[i]
		end
		local text = string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
		return text .. suffixes[i]
	end

	function GameData.commas(value)
		local v = math.floor(value or 0)
		local text = tostring(v):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return text
	end

	GameData.Inferred = {}

	GameData.Meter = {
		gui = "HeroThrowGui",
		path = { "Meter", "Body", "Marker", "TextLabel" },
		perfectScore = "+20",
		perfect = 0.92,
		maxPower = 1,
		speed = 0.7
	}

	GameData.RarityOrder = {
		"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret",
		"Divine", "Celestial", "Eternal", "Cosmic", "Supreme", "Sovereign", "Omega", "Primordial"
	}
	GameData.Rarity = {
		{ key = "Common", name = "Common", mult = 1, weight = 60 },
		{ key = "Uncommon", name = "Uncommon", mult = 2.5, weight = 25 },
		{ key = "Rare", name = "Rare", mult = 6, weight = 10 },
		{ key = "Epic", name = "Epic", mult = 15, weight = 4 },
		{ key = "Legendary", name = "Legendary", mult = 40, weight = 1 },
		{ key = "Mythic", name = "Mythic", mult = 100, weight = 0.25 },
		{ key = "Secret", name = "Secret", mult = 250, weight = 0.06 },
		{ key = "Divine", name = "Divine", mult = 600, weight = 0.015 },
		{ key = "Celestial", name = "Celestial", mult = 1500, weight = 0.004 },
		{ key = "Eternal", name = "Eternal", mult = 3600, weight = 0.001 },
		{ key = "Cosmic", name = "Cosmic", mult = 9000, weight = 0.00025 },
		{ key = "Supreme", name = "Supreme", mult = 22000, weight = 0.00006 },
		{ key = "Sovereign", name = "Sovereign", mult = 55000, weight = 0.000015 },
		{ key = "Omega", name = "Omega", mult = 135000, weight = 3.8e-6 },
		{ key = "Primordial", name = "Primordial", mult = 330000, weight = 1e-6 }
	}
	GameData.RarityPos = {}
	for i, entry in ipairs(GameData.Rarity) do
		GameData.RarityPos[entry.key] = i
	end

	local function heroList(flat)
		local result = {}
		for i = 1, #flat, 2 do
			table.insert(result, { name = flat[i], rarity = flat[i + 1] })
		end
		return result
	end

	GameData.Roster = {
		ORDER = {
			"NewYork", "Gotham", "Joker", "Amazon", "Jungle", "Atlantis", "Ice", "Asgard",
			"Space", "Avengers", "Multiverse", "XMansion", "Titans", "SpeedForce",
			"NegativeZone", "Infinity", "Doomstadt", "Doomwood"
		},
		BASE_INCOME = {
			3, 590, 120000, 23000000, 4400000000, 870000000000, 170000000000000, 3.3e16,
			6.5e18, 1.3e21, 2.5e23, 4.9e25, 9.6e27, 1.9e30, 3.7e32, 7.2e34, 1.4e37, 2.7e39
		},
		RENAMED = {
			["Pinguin"] = "Penguin", ["Amazone"] = "Artemis", ["Atlanter"] = "Aqualad",
			["Einherjer"] = "Valkyrie", ["Amazon Warrior"] = "Artemis", ["Atlantean"] = "Aqualad",
			["Einherjar"] = "Valkyrie", ["Spider-Gwen"] = "Black Cat", ["Miles Morales"] = "Venom",
			["Batgirl"] = "Catwoman", ["Dora Milaje"] = "Okoye"
		},
		HEROES = {
			NewYork = heroList({ "Shocker", 1, "Rhino", 1, "Vulture", 1, "Black Cat", 2, "Green Goblin", 2, "Daredevil", 2, "Spider-Man", 3, "Venom", 4 }),
			Gotham = heroList({ "Penguin", 1, "Riddler", 1, "Robin", 2, "Catwoman", 2, "Two-Face", 2, "Nightwing", 3, "Bane", 3, "Batman", 4 }),
			Joker = heroList({ "Mad Hatter", 1, "Killer Croc", 2, "Clayface", 2, "Deadshot", 2, "Harley Quinn", 3, "Scarecrow", 3, "Joker", 4, "The Batman Who Laughs", 4 }),
			Amazon = heroList({ "Steve Trevor", 2, "Artemis", 2, "Nubia", 2, "Wonder Girl", 3, "Cheetah", 3, "Hippolyta", 4, "Ares", 4, "Wonder Woman", 5 }),
			Jungle = heroList({ "Okoye", 2, "Nakia", 2, "Klaue", 3, "M'Baku", 3, "Shuri", 4, "White Wolf", 4, "Killmonger", 5, "Black Panther", 5 }),
			Atlantis = heroList({ "Aqualad", 2, "Black Manta", 3, "Ocean Master", 3, "King Shark", 4, "Tiger Shark", 4, "Mera", 5, "Aquaman", 5, "Namor", 6 }),
			Ice = heroList({ "Krypto", 3, "Bizarro", 3, "Supergirl", 4, "Superboy", 4, "Lex Luthor", 5, "General Zod", 5, "Superman", 6, "Doomsday", 6 }),
			Asgard = heroList({ "Valkyrie", 3, "Heimdall", 4, "Sif", 4, "Loki", 5, "Thor", 5, "Hela", 6, "Odin", 6, "Surtur", 7 }),
			Space = heroList({ "Rocket", 4, "Groot", 4, "Star-Lord", 5, "Gamora", 5, "Captain Marvel", 6, "Silver Surfer", 6, "Green Lantern", 7, "Adam Warlock", 7 }),
			Avengers = heroList({ "Hawkeye", 4, "Black Widow", 5, "Captain America", 5, "Iron Man", 6, "Hulk", 6, "Scarlet Witch", 7, "Ultron", 7, "Thanos", 8 }),
			Multiverse = heroList({ "Deadpool", 5, "Wolverine", 5, "Doctor Strange", 6, "Magneto", 6, "Darkseid", 7, "Dormammu", 7, "Galactus", 8, "Dark Phoenix", 8 }),
			XMansion = heroList({ "Iceman", 6, "Beast", 6, "Rogue", 7, "Gambit", 7, "Storm", 8, "Cyclops", 8, "Professor X", 9, "Apocalypse", 9 }),
			Titans = heroList({ "Beast Boy", 7, "Blue Beetle", 7, "Starfire", 8, "Cyborg", 8, "Raven", 9, "Deathstroke", 9, "Trigon", 10, "Black Adam", 10 }),
			SpeedForce = heroList({ "Kid Flash", 8, "Reverse-Flash", 8, "Zoom", 9, "Martian Manhunter", 9, "The Flash", 10, "Shazam", 10, "Doctor Fate", 11, "Doctor Manhattan", 11 }),
			NegativeZone = heroList({ "Human Torch", 9, "The Thing", 9, "Invisible Woman", 10, "Mister Fantastic", 10, "Doctor Doom", 11, "Kang", 11, "Ego", 12, "Knull", 12 }),
			Infinity = heroList({ "Mephisto", 10, "Gorr", 10, "Anti-Monitor", 11, "Arishem", 11, "The Beyonder", 12, "Eternity", 12, "Living Tribunal", 13, "One Above All", 13 }),
			Doomstadt = heroList({ "Doombot", 11, "Boris", 11, "Sentinel", 12, "Kristoff Vernard", 12, "Dreadknight", 13, "Master Mold", 13, "Doombot Titan", 14, "Molecule Man", 14 }),
			Doomwood = heroList({ "Amber Witch", 12, "Violet Witch", 12, "Verdant Witch", 13, "Abomination", 13, "Crimson Witch", 14, "Maestro", 14, "Masked Sorcerer", 15, "Void", 15 }),
			Doom = heroList({ "Doom 2099", 6, "Infamous Iron Man", 7, "Juggernaut Doom", 8, "Sorcerer Supreme Doom", 9, "Doomactus", 10, "God Emperor Doom", 11 }),
			Limited = heroList({ "Doomsday Doom", 15 })
		},
		EGG_SETS = {
			{ key = "Doom", name = "Doom Egg", k = 15 },
			{ key = "Limited", name = "Limited", k = 18 }
		},
		LUCK_PULL = { 0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6, 6.5, 7 },
		STAGE_PULL = {
			{ 1, 0.35, 0.15, 0.08, 0.05 },
			{ 0.3, 3, 0.8, 0.4, 0.3 },
			{ 0.08, 0.6, 6, 6, 2.5 }
		}
	}

	function GameData.Roster.find(heroName)
		local name = GameData.Roster.RENAMED[heroName] or heroName
		for biomeIndex, biomeKey in ipairs(GameData.Roster.ORDER) do
			for _, hero in ipairs(GameData.Roster.HEROES[biomeKey]) do
				if hero.name == name then
					return hero, biomeKey, biomeIndex
				end
			end
		end
		for _, set in ipairs(GameData.Roster.EGG_SETS) do
			for _, hero in ipairs(GameData.Roster.HEROES[set.key]) do
				if hero.name == name then
					return hero, set.key, set.k
				end
			end
		end
		return nil, nil, nil
	end

	function GameData.Roster.income(biomeIndex, rarityIndex)
		return math.floor(GameData.Roster.BASE_INCOME[biomeIndex] * GameData.Rarity[rarityIndex].mult + 0.5)
	end

	GameData.Mutations = {
		{ key = "Gold", weight = 13, mult = 1.5 },
		{ key = "Diamond", weight = 4, mult = 3 },
		{ key = "Emerald", weight = 2, mult = 5 },
		{ key = "Ruby", weight = 1, mult = 10 },
		{ key = "Rainbow", weight = 0.5, mult = 20 },
		{ key = "Doom", weight = 0.1, mult = 50, untilT = 1798174800 }
	}
	GameData.Sizes = {
		{ name = "Normal", scale = 1, weight = 80 },
		{ name = "BIG", scale = 1.5, weight = 15 },
		{ name = "BIG", scale = 2.25, weight = 3.5 },
		{ name = "Huge", scale = 3.375, weight = 0.975 },
		{ name = "Huge", scale = 5.0625, weight = 0.315 },
		{ name = "Huge", scale = 7.59375, weight = 0.126 },
		{ name = "TITANIC", scale = 11.390625, weight = 0.0504 },
		{ name = "Monstrous", scale = 17.0859375, weight = 0.02016 },
		{ name = "Cosmic", scale = 25.62890625, weight = 0.008064 },
		{ name = "INFINITE", scale = 38.443359375, weight = 0.005376 }
	}
	GameData.SizeIncomeExp = 1.8

	GameData.Products = {
		GROUP_ID = 6679899,
		FREE_HERO = "Nightwing",
		BOOST_SECONDS = 900,
		HATCH_SECONDS = 10,
		PEN_EGGS = 10,
		PLAY_GIFTS = {
			{ min = 1, kind = "money", amount = 500, name = "$500" },
			{ min = 2, kind = "strength", levels = 1, name = "+5 Strength" },
			{ min = 4, kind = "money", amount = 5000, name = "$5K" },
			{ min = 6, kind = "strength", levels = 2, name = "+10 Strength" },
			{ min = 8, kind = "money", amount = 50000, name = "$50K" },
			{ min = 10, kind = "strength", levels = 3, name = "+15 Strength" },
			{ min = 13, kind = "money", amount = 1000000, name = "$1M" },
			{ min = 16, kind = "strength", levels = 4, name = "+20 Strength" },
			{ min = 20, kind = "money", amount = 50000000, name = "$50M" },
			{ min = 25, kind = "luck", count = 3, name = "3 Lucky Throws" },
			{ min = 30, kind = "money", amount = 500000000, name = "$500M" },
			{ min = 40, kind = "strength", levels = 7, name = "+35 Strength" },
			{ min = 50, kind = "money", amount = 50000000000, name = "$50B" },
			{ min = 60, kind = "egg", count = 1, name = "Hero Egg" }
		},
		EGGS = {
			Hero = { name = "Hero Egg", chance = 89, mut = false, heroes = { { name = "Batman", chance = 39 }, { name = "Black Panther", chance = 24 }, { name = "Aquaman", chance = 18 }, { name = "Superman", chance = 12 }, { name = "Thor", chance = 6.5 }, { name = "Silver Surfer", chance = 0.5 } } },
			Golden = { name = "Golden Egg", chance = 10, mutRolls = 4, heroes = { { name = "Superman", chance = 40, pct = 350 }, { name = "Thor", chance = 35, pct = 550 }, { name = "Odin", chance = 18, pct = 900 }, { name = "Silver Surfer", chance = 7, pct = 1200 } } },
			Doom = { name = "Doom Egg", mutRolls = 4, heroes = { { name = "Doom 2099", chance = 39, pct = 600 }, { name = "Infamous Iron Man", chance = 24, pct = 700 }, { name = "Juggernaut Doom", chance = 18, pct = 850 }, { name = "Sorcerer Supreme Doom", chance = 12, pct = 1000 }, { name = "Doomactus", chance = 6.5, pct = 1300 }, { name = "God Emperor Doom", chance = 0.5, pct = 1500 } } },
			Rainbow = { name = "Rainbow Egg", chance = 1, mutRolls = 8, mut = "Rainbow", heroes = { { name = "Thor", chance = 40, pct = 550 }, { name = "Odin", chance = 40, pct = 900 }, { name = "Silver Surfer", chance = 20, pct = 1200 } } },
			Diamond = { name = "Diamond Egg", mutRolls = 5, heroes = { { name = "Superman", chance = 25, pct = 350 }, { name = "Thor", chance = 35, pct = 550 }, { name = "Odin", chance = 28, pct = 900 }, { name = "Silver Surfer", chance = 12, pct = 1200 } } },
			Emerald = { name = "Emerald Egg", mutRolls = 6, heroes = { { name = "Thor", chance = 35, pct = 550 }, { name = "Odin", chance = 40, pct = 900 }, { name = "Silver Surfer", chance = 25, pct = 1200 } } },
			Ruby = { name = "Ruby Egg", mutRolls = 8, heroes = { { name = "Thor", chance = 15, pct = 550 }, { name = "Odin", chance = 40, pct = 900 }, { name = "Silver Surfer", chance = 45, pct = 1200 } } }
		},
		EGG_BUY_ORDER = { "Egg50", "Egg10", "Egg3", "Egg1" },
		DOOM_BUY_ORDER = { "DoomEgg1", "DoomEgg3", "DoomEgg10", "DoomEgg50" },
		TRAIN_LADDER = { "TrainX2", "TrainX4", "TrainX8", "TrainX16", "TrainX32", "TrainX64", "TrainX128", "TrainX256" },
		TRAIN_PRICES = { 9, 18, 27, 36, 45, 54, 576, 1152 },
		LIMITED = { key = "LimitedDoom", hero = "Doomsday Doom", stock = 250, pct = 2000, size = 1, pen = "Doom" },
		Items = {
			Egg50 = { kind = "egg", count = 50, price = 1799, was = 2450, id = 3732922114, label = "50 Eggs", rainbow = true },
			Egg10 = { kind = "egg", count = 10, price = 399, id = 3732921863, label = "10 Eggs" },
			Egg3 = { kind = "egg", count = 3, price = 129, id = 3732921829, label = "3 Eggs" },
			Egg1 = { kind = "egg", count = 1, price = 49, id = 3732921779, label = "1 Egg" },
			DoomEgg1 = { kind = "doomEgg", count = 1, price = 49, id = 3749633141, label = "1 Egg" },
			DoomEgg3 = { kind = "doomEgg", count = 3, price = 129, id = 3749633440, label = "3 Eggs" },
			DoomEgg10 = { kind = "doomEgg", count = 10, price = 399, id = 3749633460, label = "10 Eggs" },
			DoomEgg50 = { kind = "doomEgg", count = 50, price = 1799, id = 3749633486, label = "50 Eggs", rainbow = true },
			LimitedDoom = { kind = "limited", name = "Limited Doomsday Doom", price = 999, id = 3749633496 },
			StarterPack = { kind = "starter", name = "Starter Pack", price = 19, worth = 93, luck = 5, id = 3733674903 },
			ProPack = { kind = "pack", name = "Pro Pack", price = 119, id = 3743472596, flag = "ProBought", luck = 5, cash = "Cash2", eggs = { { variant = "Diamond", count = 2, fallback = "Golden" } }, boosts = { Money = 900, Strength = 900 } },
			GodPack = { kind = "pack", name = "God Pack", price = 389, id = 3743472713, flag = "GodBought", luck = 10, cash = "Cash3", eggs = { { variant = "Emerald", count = 2, fallback = "Golden" }, { variant = "Ruby", count = 1, fallback = "Rainbow" } }, boosts = { Money = 900, Strength = 900 } },
			ServerMoney = { kind = "serverBoost", name = "x2 Money for EVERYONE", price = 99, seconds = 900, id = 3733674994 },
			DailyPass = { kind = "dailyPass", name = "Superhero Pass", price = 99, id = 3749611135 },
			DailyMissed = { kind = "dailyMissed", name = "Missed Day", price = 27, id = 3749611204 },
			RainbowEgg1 = { kind = "rainbowEgg", count = 1, price = 49, id = 3732922164, label = "Buy x1" },
			RainbowEgg3 = { kind = "rainbowEgg", count = 3, price = 129, id = 3732922209, label = "Buy x3" },
			RainbowEgg10 = { kind = "rainbowEgg", count = 10, price = 349, id = 3749633512, label = "Buy x10" },
			HeroPack1 = { kind = "heroPack", round = 1, name = "Hero Pack 1", price = 75, id = 3749633538 },
			HeroPack2 = { kind = "heroPack", round = 2, name = "Hero Pack 2", price = 150, id = 3749633551 },
			HeroPack3 = { kind = "heroPack", round = 3, name = "Hero Pack 3", price = 250, id = 3749633565 },
			HeroPack4 = { kind = "heroPack", round = 4, name = "Hero Pack 4", price = 350, id = 3749633588 },
			HeroPack5 = { kind = "heroPack", round = 5, name = "Hero Pack 5", price = 500, id = 3749633616 },
			Money2x = { kind = "pass", name = "x2 Money", text = "Double money from every hero!", price = 90, id = 2094452979 },
			Train2x = { kind = "pass", name = "x2 Training Strength", text = "Double strength on every level up!", price = 135, id = 2092724989 },
			AutoClick = { kind = "pass", name = "Auto Clicker", text = "3 punches a second!", rate = 3, price = 79, id = 2093870974 },
			AutoClickOP = { kind = "pass", name = "OP Auto Clicker", text = "5 punches a second!", rate = 5, price = 249, id = 2093216959 },
			LuckX3 = { kind = "pass", name = "x3 Luck", text = "x3 luck on every throw!", luck = 3, price = 149, id = 2120529719 },
			BoostMoney = { kind = "boost", stat = "Money", name = "Money Boost", text = "x2 money for 15 minutes!", price = 49, id = 0 },
			BoostStrength = { kind = "boost", stat = "Strength", name = "Strength Boost", text = "x2 strength per level up for 15 minutes!", price = 19, id = 3732923622 },
			BoostStr5 = { kind = "boost", stat = "Strength", name = "x2 Training", text = "x2 strength per level up for 5 minutes!", seconds = 300, price = 9, id = 3733674977 },
			Cash1 = { kind = "money", mult = 1, price = 9, id = 3732923416 },
			Cash2 = { kind = "money", mult = 6, price = 39, id = 3732923424, tag = "Good Value" },
			Cash3 = { kind = "money", mult = 12, price = 69, id = 3732923432, tag = "Great Value" },
			Cash4 = { kind = "money", mult = 36, price = 179, id = 3732923476, tag = "Most Value" },
			Str1 = { kind = "strength", pct = 0.005, minLevels = 1, price = 9, id = 3732923481 },
			Str2 = { kind = "strength", pct = 0.018, minLevels = 3, price = 29, id = 3732923490, tag = "Good Value" },
			Str3 = { kind = "strength", pct = 0.055, minLevels = 8, price = 79, id = 3732923524, tag = "Most Value" },
			Luck1x = { kind = "luck", count = 1, price = 9, id = 3732923532 },
			Luck1 = { kind = "luck", count = 3, price = 22, id = 3732923537, tag = "Good Value" },
			Luck2 = { kind = "luck", count = 10, price = 79, id = 3732923569, tag = "Better Value" },
			Luck3 = { kind = "luck", count = 35, price = 149, id = 3732923579, tag = "Great Value" },
			Luck4 = { kind = "luck", count = 60, price = 229, id = 3732923585, tag = "Most Value" },
			Offline2x = { kind = "offline2x", name = "x2 Offline Money", price = 19, id = 3732923627 }
		}
	}
	for i = 1, 8 do
		local mult = 2 ^ i
		local key = "TrainX" .. mult
		GameData.Products.TRAIN_LADDER_IDS = GameData.Products.TRAIN_LADDER_IDS or {}
		GameData.Products.Items[key] = {
			kind = "trainTier", tier = i, mult = mult,
			name = string.format("x%d Strength", mult),
			price = GameData.Products.TRAIN_PRICES[i], id = 0
		}
	end
	GameData.Products.TRAIN_LADDER_IDS = {
		TrainX2 = 3733819606, TrainX4 = 3733819682, TrainX8 = 3733819690, TrainX16 = 3733819698,
		TrainX32 = 3733819704, TrainX64 = 3733819711, TrainX128 = 3733819717, TrainX256 = 3733819727
	}

	GameData.Daily = {
		DAY = 86400,
		LEN = 14,
		START = 1797915600,
		ROUND_BASE = 100,
		PASS = "DailyPass",
		MISSED = "DailyMissed",
		TITLE = "Daily Superhero Rewards"
	}

	GameData.Tutorial = {
		Steps = {
			{ step = 1, title = "Go to the throw zone", action = "move" },
			{ step = 2, title = "Place your hero", action = "place" },
			{ step = 3, title = "Buy a punching bag", action = "bag" },
			{ step = 4, title = "Step on the circle", action = "train" },
			{ step = 5, title = "Press STOP", action = "stop" },
			{ step = 6, title = "Buy new food", action = "food" },
			{ step = 7, title = "Go to the throw zone", action = "move" }
		}
	}

	GameData.Animations = {
		Reveal = {
			category = "Reveal",
			control = "SkipHint label plus any button or Space input",
			file = "Players.PlayerScripts.HeroThrowClient",
			serverRule = "client side only, server has already replied to the throw invoke"
		}
	}

	local RemoteSchema = {}

	local function defineRemote(name, path, kind, direction, params, minInterval, status, source)
		RemoteSchema[name] = {
			name = name,
			path = path,
			kind = kind,
			direction = direction,
			params = params,
			minInterval = minInterval,
			status = status,
			source = source,
			instance = nil,
			lastFire = nil
		}
	end

	defineRemote("Hide", "ReplicatedStorage.HeroRemotes.Hide", "event", "C>S", { { "hidden", "boolean", { true, false } } }, 1, "verified", "HeroHideThrowers")
	defineRemote("Pref", "ReplicatedStorage.HeroRemotes.Pref", "event", "C>S", { { "key", "string", { "Hotbar", "Trail", "AutoClick" } }, { "value", "any" } }, 1, "partially verified", "HeroIndexClient, HeroSettingsClient, HeroTrainingClient")
	defineRemote("TrainStop", "ReplicatedStorage.HeroRemotes.TrainStop", "event", "C>S", {}, 0.4, "verified", "HeroTrainingClient, HeroNextClient")
	defineRemote("TrainBoost", "ReplicatedStorage.HeroRemotes.TrainBoost", "event", "C>S", {}, 12, "verified", "HeroTrainingClient")
	defineRemote("BagBuy", "ReplicatedStorage.HeroRemotes.BagBuy", "event", "C>S", {}, 2, "verified", "HeroNextClient")
	defineRemote("Track", "ReplicatedStorage.HeroRemotes.Track", "event", "C>S", { { "event", "string", { "ShopOpened" } } }, 5, "partially verified", "HeroShopWindow, HeroTutorialClient")
	defineRemote("PowerGiftTake", "ReplicatedStorage.HeroRemotes.PowerGiftTake", "event", "C>S", {}, 5, "verified", "HeroPowerClient")
	defineRemote("AfkRejoin", "ReplicatedStorage.HeroRemotes.AfkRejoin", "event", "C>S", {}, 5, "found in files, not in spy log", "HeroAfkClient")
	defineRemote("HeroIdle", "ReplicatedStorage.HeroRemotes.HeroIdle", "event", "C>S", {}, 5, "found in files, not in spy log", "HeroAnimClient")
	defineRemote("DailyPen", "ReplicatedStorage.HeroRemotes.DailyPen", "event", "C>S", { { "penKey", "string" } }, 2, "found in files, not in spy log", "HeroDailyClient")
	defineRemote("Setting", "ReplicatedStorage.HeroRemotes.Setting", "event", "C>S", { { "key", "string" }, { "value", "boolean" } }, 1, "found in files, not in spy log", "HeroSettingsClient")
	defineRemote("NotifyReward", "ReplicatedStorage.HeroRemotes.NotifyReward", "event", "C>S", { { "arg1", "number" } }, 10, "unverified", "HeroAdminAbuseClient")
	defineRemote("CashClaim", "ReplicatedStorage.HeroRemotes.CashClaim", "event", "C>S", {}, 5, "found in files, not in spy log", "HeroRewardsClient")
	defineRemote("Notice", "ReplicatedStorage.HeroRemotes.Notice", "event", "S>C", { { "text", "string" }, { "kind", "string", { "broke" } } }, 1, "verified", "HeroShopClient")
	defineRemote("Offer", "ReplicatedStorage.HeroRemotes.Offer", "event", "S>C", { { "kind", "string", { "money" } }, { "amount", "number" } }, 1, "verified", "HeroRobuxShop")
	defineRemote("LiveNews", "ReplicatedStorage.HeroRemotes.LiveNews", "event", "S>C", { { "arg1", "any" }, { "arg2", "any" } }, 1, "unverified", "HeroLiveClient")
	defineRemote("Hatched", "ReplicatedStorage.HeroRemotes.Hatched", "event", "S>C", { { "arg1", "any" } }, 1, "unverified", "HeroRobuxShop")
	defineRemote("Throw", "ReplicatedStorage.HeroRemotes.Throw", "function", "C>S", { { "lucky", "number" }, { "strengthPick", "number or nil" }, { "useLucky", "boolean" } }, 2.5, "found in files, not in spy log", "HeroThrowClient")
	defineRemote("Buy", "ReplicatedStorage.HeroRemotes.Buy", "function", "C>S", { { "itemKey", "string" }, { "arg2", "nil" }, { "arg3", "nil" }, { "source", "string" } }, 5, "found in files, not in spy log", "HeroDailyClient, HeroOffersClient, HeroThrowClient")
	defineRemote("Shop", "ReplicatedStorage.HeroRemotes.Shop", "function", "C>S", { { "action", "string", { "buy", "select", "sellList", "expand" } }, { "key", "string or table" }, { "count", "number" } }, 2, "found in files, not in spy log", "HeroShopClient")
	defineRemote("Heroes", "ReplicatedStorage.HeroRemotes.Heroes", "function", "C>S", { { "action", "string", { "list", "best", "equip", "unequip" } }, { "id", "any" } }, 5, "found in files, not in spy log", "HeroListClient")
	defineRemote("Place", "ReplicatedStorage.HeroRemotes.Place", "function", "C>S", { { "tool", "Instance" }, { "position", "Vector3" } }, 1, "found in files, not in spy log", "HeroHotbar")
	defineRemote("OpenDailyDay", "ReplicatedStorage.HeroRemotes.OpenDailyDay", "function", "C>S", { { "day", "number" } }, 2, "found in files, not in spy log", "HeroDailyClient")
	defineRemote("DailyPick", "ReplicatedStorage.HeroRemotes.DailyPick", "function", "C>S", { { "day", "number" } }, 2, "found in files, not in spy log", "HeroDailyClient")
	defineRemote("OpenDoomDoor", "ReplicatedStorage.HeroRemotes.OpenDoomDoor", "function", "C>S", { { "door", "number" } }, 5, "found in files, not in spy log", "HeroDoomsdayClient")
	defineRemote("ClaimIndex", "ReplicatedStorage.HeroRemotes.ClaimIndex", "function", "C>S", { { "biomeKey", "string" } }, 5, "found in files, not in spy log", "HeroIndexClient")
	defineRemote("RedeemCode", "ReplicatedStorage.HeroRemotes.RedeemCode", "function", "C>S", { { "code", "string" } }, 5, "found in files, not in spy log", "HeroSettingsClient")
	defineRemote("ClaimFree", "ReplicatedStorage.HeroRemotes.ClaimFree", "function", "C>S", {}, 5, "found in files, not in spy log", "HeroRewardsClient")
	defineRemote("ClaimPlay", "ReplicatedStorage.HeroRemotes.ClaimPlay", "function", "C>S", { { "giftIndex", "number" } }, 5, "found in files, not in spy log", "HeroRewardsClient")
	defineRemote("ClaimDaily", "ReplicatedStorage.HeroRemotes.ClaimDaily", "function", "C>S", {}, 5, "found in files, not in spy log", "HeroRewardsClient")
	defineRemote("ShopWeek", "ReplicatedStorage.HeroRemotes.ShopWeek", "function", "C>S", { { "arg1", "any" }, { "arg2", "any" } }, 5, "unverified", "HeroShopWindow")
	defineRemote("GiftTargets", "ReplicatedStorage.HeroRemotes.GiftTargets", "function", "C>S", { { "eligible", "boolean" } }, 5, "found in files, not in spy log", "HeroShopWindow")

	local function notify(text, key)
		local useKey = key or text
		local now = os.clock()
		local last = notifyTimes[useKey]
		if last ~= nil and now - last < 5 then
			return
		end
		notifyTimes[useKey] = now
		pcall(function()
			Gui:Notify(text)
		end)
	end

	local function notifyOnce(text, key)
		local useKey = key or text
		if notifySent[useKey] == true then
			return
		end
		notifySent[useKey] = true
		notify(text, useKey)
	end

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generations[name] = (generations[name] or 0) + 1
		local gen = generations[name]
		task.spawn(function()
			local lastErrorNotify = 0
			while generations[name] == gen and shuttingDown ~= true do
				local active = false
				local okActive, resultActive = pcall(isActive)
				if okActive and resultActive == true then
					active = true
				end
				local delay = 0.5
				if active then
					local interval = 0.5
					local okInterval, resultInterval = pcall(intervalFn)
					if okInterval and type(resultInterval) == "number" then
						interval = resultInterval
					end
					if interval < 0.05 then
						interval = 0.05
					end
					delay = interval
				end
				if delay > 0 then
					task.wait(delay)
				end
				if generations[name] ~= gen or shuttingDown == true then
					break
				end
				if active then
					local ok, err = pcall(fn)
					if not ok then
						if os.clock() - lastErrorNotify > 60 then
							lastErrorNotify = os.clock()
							notify("Loop " .. name .. " error: " .. tostring(err), "loop:" .. name)
						end
					end
				end
			end
		end)
	end

	local function resolve(root, timeout, ...)
		local current = root
		local count = select("#", ...)
		for i = 1, count do
			if current == nil then
				return nil
			end
			local childName = select(i, ...)
			local child = current:FindFirstChild(childName)
			if child == nil and timeout ~= nil and timeout > 0 then
				local ok, waited = pcall(function()
					return current:WaitForChild(childName, timeout)
				end)
				if ok then
					child = waited
				end
			end
			if child == nil then
				return nil
			end
			current = child
		end
		return current
	end

	local function getCharacter()
		local player = Svc.Players.LocalPlayer
		if player == nil then
			return nil, nil, nil
		end
		local char = player.Character
		if char == nil then
			return nil, nil, nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if humanoid == nil or root == nil or humanoid.Health <= 0 then
			return nil, nil, nil
		end
		return char, humanoid, root
	end

	local ChainActions = {
		Tutorial = true,
		Throw = true,
		BestPlace = true,
		PlaceHeroes = true,
		BagBuy = true,
		BuyFood = true,
		SelectFood = true,
		Expand = true,
		SellHeroes = true,
		EquipBest = true,
		ClaimIndex = true,
		ClaimRewards = true,
		Train = true
	}

	local function isEnabled(actionName)
		if FarmState.flags[actionName] == true then
			return true
		end
		if FarmState.flags.AutoProgress == true and ChainActions[actionName] == true then
			return true
		end
		return false
	end

	local Handle = {}
	Handle.Tabs = {}

	local Sequencer = { queue = {} }
	local Movement = {}
	local CharController = {}
	local AnimSkip = {}
	local Stats = {}
	local Actions = {}

	function Handle.Unload()
		if shuttingDown == true then
			return
		end
		shuttingDown = true
		for name in pairs(generations) do
			generations[name] = (generations[name] or 0) + 1
		end
		if Sequencer.running ~= nil then
			Sequencer.running.cancelled = true
		end
		Sequencer.queue = {}
		Sequencer.originPosition = nil
		Sequencer.originRestorePending = false
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		for _, fn in ipairs(cleanups) do
			pcall(fn)
		end
		table.clear(cleanups)
		if HookState.installed == true and HookState.original ~= nil then
			pcall(function()
				if type(hookmetamethod) == "function" then
					hookmetamethod(game, "__namecall", HookState.original)
				end
			end)
			HookState.installed = false
			HookState.original = nil
		end
		Sequencer.running = nil
		FarmState.currentAction = "Idle"
	end

	local function storeGuardCleanup()
		local ok, env = pcall(function()
			if type(getgenv) == "function" then
				return getgenv()
			end
			return nil
		end)
		if ok and type(env) == "table" then
			pcall(function()
				rawset(env, GuardKey, Handle.Unload)
			end)
		end
		pcall(function()
			rawset(_G, GuardKey, Handle.Unload)
		end)
	end

	do
		local previousCleanup = nil
		local okEnv, env = pcall(function()
			if type(getgenv) == "function" then
				return getgenv()
			end
			return nil
		end)
		if okEnv and type(env) == "table" then
			local stored = rawget(env, GuardKey)
			if type(stored) == "function" then
				previousCleanup = stored
			end
		end
		if previousCleanup == nil then
			pcall(function()
				local stored = rawget(_G, GuardKey)
				if type(stored) == "function" then
					previousCleanup = stored
				end
			end)
		end
		if type(previousCleanup) == "function" then
			pcall(previousCleanup)
		end
	end

	local function fireRemote(name, ...)
		local schema = RemoteSchema[name]
		if schema == nil then
			return false, nil, nil, nil
		end
		if schema.status == "unverified" then
			return false, "unverified"
		end
		if schema.instance == nil then
			notifyOnce(name .. " remote is missing, this action is unavailable.", "remote:" .. name)
			return false, "missing"
		end
		local now = os.clock()
		if schema.lastFire ~= nil and now - schema.lastFire < schema.minInterval then
			return false, "rate"
		end
		if schema.guard ~= nil then
			local okGuard, allowed = pcall(schema.guard, ...)
			if okGuard and allowed == false then
				return false, "blocked"
			end
		end
		schema.lastFire = now
		if schema.kind == "function" then
			local box = { done = false }
			local args = table.pack(...)
			task.spawn(function()
				local okInvoke, a, b, c = pcall(schema.instance.InvokeServer, schema.instance, table.unpack(args, 1, args.n))
				box.done = true
				box.ok = okInvoke
				box.a = a
				box.b = b
				box.c = c
			end)
			local start = os.clock()
			while box.done ~= true and os.clock() - start < Move.InvokeTimeout do
				if shuttingDown == true then
					return false, "shutdown"
				end
				task.wait(0.05)
			end
			if box.done ~= true then
				return false, "timeout"
			end
			if box.ok ~= true then
				return false, "error"
			end
			return true, box.a, box.b, box.c
		end
		local okFire = pcall(schema.instance.FireServer, schema.instance, ...)
		if okFire ~= true then
			return false, "error"
		end
		return true, nil, nil, nil
	end

	RemoteSchema.Pref.guard = function(key, value)
		if key == "AutoClick" then
			return value == 0 or value == 1
		end
		return false
	end

	task.spawn(function()
		local folder = resolve(Svc.ReplicatedStorage, 10, "HeroRemotes")
		local total = 0
		local found = 0
		local missing = {}
		if folder ~= nil then
			for name, schema in pairs(RemoteSchema) do
				schema.instance = folder:FindFirstChild(name)
			end
		end
		for name, schema in pairs(RemoteSchema) do
			total = total + 1
			if schema.instance ~= nil then
				found = found + 1
			else
				table.insert(missing, name)
			end
		end
		table.sort(missing)
		local text = "Remotes resolved: " .. found .. "/" .. total
		if #missing > 0 then
			text = text .. ". Missing: " .. table.concat(missing, ", ", 1, math.min(#missing, 3))
		end
		notify(text, "health")
		local noticeInstance = RemoteSchema.Notice.instance
		if noticeInstance ~= nil then
			track(noticeInstance.OnClientEvent:Connect(function(textArg, kindArg)
				if type(textArg) == "string" then
					FarmState.lastNotice = textArg .. " (" .. tostring(kindArg) .. ")"
				end
			end))
		end
	end)

	local function installPerfectThrowHook()
		if HookState.installed == true then
			return true
		end
		local okCheck, hasHook = pcall(function()
			return type(hookmetamethod) == "function"
		end)
		if okCheck ~= true or hasHook ~= true then
			return false
		end
		local activeOriginal = nil
		local okInstall, original = pcall(function()
			return hookmetamethod(game, "__namecall", function(self, ...)
				if FarmState.flags.autoPerfectThrow == true then
					local throwInstance = RemoteSchema.Throw.instance
					if throwInstance ~= nil and self == throwInstance then
						local method = nil
						local okMethod, currentMethod = pcall(function()
							if type(getnamecallmethod) == "function" then
								return getnamecallmethod()
							end
							return nil
						end)
						if okMethod == true then
							method = currentMethod
						end
						if method == nil or method == "InvokeServer" then
							local args = table.pack(...)
							if args.n >= 1 and type(args[1]) == "number" and args[1] < GameData.Meter.maxPower then
								args[1] = GameData.Meter.maxPower
								FarmState.perfectThrows = FarmState.perfectThrows + 1
								if activeOriginal ~= nil then
									return activeOriginal(self, table.unpack(args, 1, args.n))
								end
							end
						end
					end
				end
				if activeOriginal ~= nil then
					return activeOriginal(self, ...)
				end
				return nil
			end)
		end)
		if okInstall == true and type(original) == "function" then
			HookState.original = original
			activeOriginal = original
			HookState.installed = true
			notifyOnce("Auto Perfect Throw hook active: every throw is sent with maximum power.", "hookok")
			return true
		end
		return false
	end

	task.spawn(function()
		installPerfectThrowHook()
	end)

	function Stats.attachLeaderstats(leaderstats)
		if StatsState.leaderstats == leaderstats then
			return
		end
		for _, connection in ipairs(StatsState.statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(StatsState.statConnections)
		StatsState.leaderstats = leaderstats
		if leaderstats == nil then
			return
		end
		local function watchStat(stat)
			table.insert(StatsState.statConnections, track(stat.Changed:Connect(function()
				StatsState.dirty = true
			end)))
		end
		for _, stat in ipairs(leaderstats:GetChildren()) do
			watchStat(stat)
		end
		table.insert(StatsState.statConnections, track(leaderstats.ChildAdded:Connect(function(child)
			StatsState.dirty = true
			watchStat(child)
		end)))
		table.insert(StatsState.statConnections, track(leaderstats.ChildRemoved:Connect(function()
			StatsState.dirty = true
		end)))
		StatsState.dirty = true
	end

	local function startStatisticsListeners()
		local player = Svc.Players.LocalPlayer
		local okAttr, attrConn = pcall(function()
			return player.AttributeChanged:Connect(function()
				StatsState.dirty = true
			end)
		end)
		if okAttr and attrConn ~= nil then
			track(attrConn)
		end
		task.spawn(function()
			local leaderstats = resolve(player, 15, "leaderstats")
			if leaderstats ~= nil then
				Stats.attachLeaderstats(leaderstats)
			end
		end)
		track(player.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				Stats.attachLeaderstats(child)
			end
		end))
		task.spawn(function()
			while shuttingDown ~= true do
				task.wait(5)
				StatsState.dirty = true
			end
		end)
	end
	startStatisticsListeners()

	local function formatStatValue(value)
		if type(value) == "number" then
			if math.floor(value) == value and math.abs(value) < 1e15 then
				return GameData.commas(value)
			end
			return tostring(value)
		end
		if type(value) == "table" then
			return "table"
		end
		if typeof(value) == "Instance" then
			return value.ClassName
		end
		return tostring(value)
	end

	setLoop("StatisticsRefresh", function()
		return true
	end, function()
		return 0.75
	end, function()
		if StatsState.dirty ~= true then
			return
		end
		StatsState.dirty = false
		local player = Svc.Players.LocalPlayer
		local leaderLines = {}
		local attrLines = {}
		local leaderstats = StatsState.leaderstats or player:FindFirstChild("leaderstats")
		if leaderstats ~= nil then
			local children = leaderstats:GetChildren()
			table.sort(children, function(a, b)
				return a.Name < b.Name
			end)
			for _, stat in ipairs(children) do
				local ok, value = pcall(function()
					return stat.Value
				end)
				if ok then
					table.insert(leaderLines, stat.Name .. ": " .. formatStatValue(value))
				end
			end
		end
		local okAttrs, attributes = pcall(function()
			return player:GetAttributes()
		end)
		if okAttrs and type(attributes) == "table" then
			local keys = {}
			for key in pairs(attributes) do
				table.insert(keys, key)
			end
			table.sort(keys)
			for _, key in ipairs(keys) do
				table.insert(attrLines, key .. ": " .. formatStatValue(attributes[key]))
			end
		end
		local leaderText = "No data"
		if #leaderLines > 0 then
			leaderText = table.concat(leaderLines, "\n")
		end
		local attrText = "No data"
		if #attrLines > 0 then
			attrText = table.concat(attrLines, "\n")
		end
		if paragraphs.Leaderstats ~= nil then
			pcall(function()
				paragraphs.Leaderstats.SetContent(leaderText)
			end)
		end
		if paragraphs.Attributes ~= nil then
			pcall(function()
				paragraphs.Attributes.SetContent(attrText)
			end)
		end
	end)

	function CharController.isHeld()
		local player = Svc.Players.LocalPlayer
		return player:GetAttribute("HudMode") ~= nil
	end

	function CharController.waitWhileHeld(job, limit)
		local start = os.clock()
		while CharController.isHeld() do
			if job ~= nil and job.cancelled == true then
				return false
			end
			if shuttingDown == true then
				return false
			end
			if os.clock() - start > (limit or 60) then
				return false
			end
			task.wait(0.25)
		end
		return true
	end

	do
		local player = Svc.Players.LocalPlayer
		track(player.CharacterAdded:Connect(function()
			FarmState.currentAction = "Respawn"
		end))
	end

	local activeTween = nil

	local function isCancelled(job)
		if shuttingDown == true then
			return true
		end
		if getCharacter() == nil then
			return true
		end
		if job ~= nil and job.cancelled == true then
			return true
		end
		return false
	end

	local function raiseFor(humanoid, root, position)
		local hip = humanoid.HipHeight or 2
		local half = root.Size.Y / 2
		return Vector3.new(position.X, position.Y + hip + half, position.Z)
	end

	local function currentSpeed(humanoid)
		local speed = humanoid.WalkSpeed
		if type(speed) ~= "number" or speed <= 0 then
			return 1
		end
		return speed
	end

	local function waitPostMove(job)
		local start = os.clock()
		while os.clock() - start < Move.PostMoveDelay do
			if isCancelled(job) then
				return false
			end
			task.wait(0.05)
		end
		if job ~= nil then
			job.postMoveDelayDone = true
		end
		return true
	end

	local function cancelActiveTween()
		if activeTween ~= nil then
			pcall(function()
				activeTween:Cancel()
			end)
			pcall(function()
				activeTween:Destroy()
			end)
			activeTween = nil
		end
	end
	onCleanup(cancelActiveTween)

	local function moveTween(position, job)
		local char, humanoid, root = getCharacter()
		if char == nil then
			return false
		end
		cancelActiveTween()
		local speed = currentSpeed(humanoid)
		local mult = FarmState.numbers.tweenSpeed or 1
		if type(mult) ~= "number" or mult <= 0 then
			mult = 1
		end
		local target = raiseFor(humanoid, root, position)
		local distance = (target - root.Position).Magnitude
		local duration = distance / (speed * mult)
		if duration < 0.05 then
			duration = 0.05
		end
		local info = TweenInfo.new(duration, Enum.EasingStyle.Linear)
		local tween = Svc.TweenService:Create(root, info, { CFrame = CFrame.new(target) })
		activeTween = tween
		local completed = false
		local connection = tween.Completed:Connect(function()
			completed = true
		end)
		tween:Play()
		local start = os.clock()
		local lastSpeedRead = os.clock()
		local lastSpeed = speed
		while completed ~= true do
			if isCancelled(job) then
				break
			end
			local elapsed = os.clock() - start
			if os.clock() - lastSpeedRead > 1 then
				lastSpeedRead = os.clock()
				local char2, humanoid2 = getCharacter()
				if char2 ~= nil then
					local freshSpeed = currentSpeed(humanoid2)
					if math.abs(freshSpeed - lastSpeed) > lastSpeed * 0.25 then
						lastSpeed = freshSpeed
						local remaining = (target - root.Position).Magnitude
						local freshDuration = remaining / (freshSpeed * mult)
						if freshDuration < 0.05 then
							freshDuration = 0.05
						end
						cancelActiveTween()
						local info2 = TweenInfo.new(freshDuration, Enum.EasingStyle.Linear)
						local tween2 = Svc.TweenService:Create(root, info2, { CFrame = CFrame.new(target) })
						activeTween = tween2
						local connection2 = tween2.Completed:Connect(function()
							completed = true
						end)
						tween2:Play()
						connection:Disconnect()
						connection = connection2
					end
				end
			end
			if elapsed > duration + 10 then
				break
			end
			task.wait(0.05)
		end
		connection:Disconnect()
		cancelActiveTween()
		if completed == true then
			return waitPostMove(job)
		end
		return false
	end

	local function moveWithMoveTo(position, job, arrival, timeout)
		local char, humanoid, root = getCharacter()
		if char == nil then
			return false
		end
		local start = os.clock()
		local reissue = -2
		local result = false
		while true do
			if isCancelled(job) then
				break
			end
			local char2, humanoid2, root2 = getCharacter()
			if char2 == nil then
				break
			end
			local flat = Vector3.new(position.X, root2.Position.Y, position.Z)
			local distance = (flat - root2.Position).Magnitude
			if distance <= arrival + 0.5 then
				result = true
				break
			end
			if os.clock() - start > timeout then
				break
			end
			if os.clock() - reissue > 1.5 then
				reissue = os.clock()
				pcall(function()
					humanoid2:MoveTo(position)
				end)
			end
			task.wait(0.1)
		end
		pcall(function()
			local char3, humanoid3 = getCharacter()
			if char3 ~= nil then
				humanoid3:MoveTo(root.Position)
			end
		end)
		return result
	end

	local function moveWithPathfinding(position, job, arrival, timeout)
		local char, humanoid, root = getCharacter()
		if char == nil then
			return false
		end
		local okPath, path = pcall(function()
			local p = Svc.PathfindingService:CreatePath({ AgentRadius = 4, AgentHeight = 6, AgentCanJump = true })
			p:ComputeAsync(root.Position, position)
			return p
		end)
		if okPath ~= true or path == nil or path.Status ~= Enum.PathStatus.Success then
			return moveWithMoveTo(position, job, arrival, timeout)
		end
		local okWaypoints, waypoints = pcall(function()
			return path:GetWaypoints()
		end)
		if okWaypoints ~= true or type(waypoints) ~= "table" then
			return moveWithMoveTo(position, job, arrival, timeout)
		end
		local start = os.clock()
		for _, waypoint in ipairs(waypoints) do
			if isCancelled(job) or os.clock() - start > timeout then
				return false
			end
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				pcall(function()
					local char2, humanoid2 = getCharacter()
					if char2 ~= nil then
						humanoid2.Jump = true
					end
				end)
			end
			local reached = moveWithMoveTo(waypoint.Position, job, 3, math.max(3, timeout / math.max(1, #waypoints)))
			if reached ~= true then
				return moveWithMoveTo(position, job, arrival, timeout)
			end
		end
		local char3, humanoid3, root3 = getCharacter()
		if char3 == nil then
			return false
		end
		local flat = Vector3.new(position.X, root3.Position.Y, position.Z)
		return (flat - root3.Position).Magnitude <= arrival + 1
	end

	function Movement.moveTo(position, job)
		if typeof(position) ~= "Vector3" then
			return false
		end
		if CharController.waitWhileHeld(job, 45) ~= true then
			return false
		end
		local char, humanoid, root = getCharacter()
		if char == nil then
			return false
		end
		local method = FarmState.selections.MovementMethod or "Click To Move"
		local arrival = FarmState.numbers.arrivalDistance or 4
		local timeout = FarmState.numbers.moveTimeout or 12
		if method == "Teleport" then
			if isCancelled(job) then
				return false
			end
			local char2, humanoid2, root2 = getCharacter()
			if char2 == nil then
				return false
			end
			root2.CFrame = CFrame.new(raiseFor(humanoid2, root2, position))
			return waitPostMove(job)
		end
		if method == "Tween" then
			return moveTween(position, job)
		end
		local usePath = FarmState.flags.usePathfinding == true
		local result
		if usePath then
			result = moveWithPathfinding(position, job, arrival, timeout)
		else
			result = moveWithMoveTo(position, job, arrival, timeout)
		end
		if result ~= true then
			if isCancelled(job) then
				return false
			end
			local fallback = moveTween(position, job)
			return fallback
		end
		return true
	end

	function Movement.moveToSelectedTarget(job)
		local target = FarmState.selections.TeleportTarget or "Plot"
		local position = nil
		if target == "Plot" then
			local plot = PlotState.plot
			if plot ~= nil then
				local origin = plot:GetAttribute("Origin")
				if typeof(origin) == "Vector3" then
					position = Vector3.new(origin.X, GameData.Throw.TOP, origin.Z - 4)
				end
			end
			if position == nil then
				notifyOnce("Plot not found yet.", "plotmissing")
				return false
			end
		elseif target == "Throw Zone" then
			position = Vector3.new(0, GameData.Throw.TOP, GameData.Throw.Zone.zMin + 2.5)
		else
			local biomeIndex = nil
			for i, biome in ipairs(GameData.Biomes) do
				if biome.name == target or biome.key == target then
					biomeIndex = i
				end
			end
			if biomeIndex == nil then
				return false
			end
			position = Vector3.new(0, GameData.floorY(biomeIndex), GameData.BiomeStart[biomeIndex] + 12)
		end
		return Movement.moveTo(position, job)
	end

	local DestinationMarker = nil

	local function ensureMarker()
		if DestinationMarker ~= nil then
			return DestinationMarker
		end
		local ok, part = pcall(function()
			local marker = Instance.new("Part")
			marker.Name = "HTDestinationMarker"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(255, 170, 40)
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.6, 1.6, 1.6)
			marker.Transparency = 1
			marker.Parent = Svc.Workspace
			return marker
		end)
		if ok then
			DestinationMarker = part
		end
		return DestinationMarker
	end

	local function showMarker(position)
		if FarmState.flags.showMarker == false then
			return
		end
		local marker = ensureMarker()
		if marker ~= nil and typeof(position) == "Vector3" then
			pcall(function()
				marker.CFrame = CFrame.new(position + Vector3.new(0, 1.2, 0))
				marker.Transparency = 0.2
			end)
		end
	end

	local function hideMarker()
		if DestinationMarker ~= nil then
			pcall(function()
				DestinationMarker.Transparency = 1
			end)
		end
	end
	onCleanup(function()
		if DestinationMarker ~= nil then
			pcall(function()
				DestinationMarker:Destroy()
			end)
			DestinationMarker = nil
		end
	end)

	local suppressClickUntil = 0

	local function isManualJob(job)
		return job ~= nil and (job.owner == "ManualClick" or job.owner == "MoveToSelected")
	end

	local function removePendingManualJobs()
		local kept = {}
		for _, job in ipairs(Sequencer.queue) do
			if isManualJob(job) then
				job.cancelled = true
			else
				table.insert(kept, job)
			end
		end
		Sequencer.queue = kept
	end

	function Sequencer.submit(owner, target, priority, run, movesCharacter, wantsRequeue)
		if shuttingDown == true then
			return nil
		end
		for _, job in ipairs(Sequencer.queue) do
			if job.owner == owner and job.target == target then
				return nil
			end
		end
		if Sequencer.running ~= nil and Sequencer.running.owner == owner and Sequencer.running.target == target then
			return nil
		end
		if movesCharacter == true and owner ~= "OriginReturn" and Sequencer.originPosition == nil then
			local char, humanoid, root = getCharacter()
			if char ~= nil then
				Sequencer.originPosition = Vector3.new(
					root.Position.X,
					root.Position.Y - (humanoid.HipHeight or 2) - root.Size.Y / 2,
					root.Position.Z
				)
			end
		end
		local job = {
			owner = owner,
			target = target,
			priority = priority,
			submitted = os.clock(),
			run = run,
			movesCharacter = movesCharacter == true,
			cancelled = false,
			wantsRequeue = wantsRequeue == true,
			postMoveDelayDone = false,
			timedOut = false
		}
		table.insert(Sequencer.queue, job)
		return job
	end

	function Sequencer.preemptForManual()
		local job = Sequencer.running
		if job ~= nil and isManualJob(job) ~= true and job.requeued ~= true then
			job.cancelled = true
			job.wantsRequeue = true
		end
	end

	function Sequencer.stopAllMovementJobs()
		local job = Sequencer.running
		if job ~= nil then
			job.cancelled = true
			job.wantsRequeue = false
		end
		Sequencer.queue = {}
	end

	local function effectivePriority(job)
		local now = os.clock()
		if job.priority >= 50 then
			return job.priority
		end
		local aged = job.priority + (now - job.submitted) * 0.5
		if aged > 39.5 then
			aged = 39.5
		end
		return aged
	end

	setLoop("ActionSequencer", function()
		return true
	end, function()
		return 0.1
	end, function()
		if Sequencer.running ~= nil then
			local job = Sequencer.running
			if os.clock() - (job.startedAt or os.clock()) > Move.JobTimeout and job.timedOut ~= true then
				job.timedOut = true
				job.cancelled = true
				job.wantsRequeue = false
				notify("Action " .. job.owner .. " timed out and was cancelled.", "timeout:" .. job.owner)
			end
			return
		end
		if Sequencer.cooldownUntil ~= nil and os.clock() < Sequencer.cooldownUntil then
			return
		end
		Sequencer.cooldownUntil = nil
		if #Sequencer.queue == 0 then
			return
		end
		local bestIndex = 1
		local bestPriority = effectivePriority(Sequencer.queue[1])
		for i = 2, #Sequencer.queue do
			local candidate = effectivePriority(Sequencer.queue[i])
			if candidate > bestPriority then
				bestPriority = candidate
				bestIndex = i
			end
		end
		local job = table.remove(Sequencer.queue, bestIndex)
		if job.cancelled == true then
			return
		end
		Sequencer.running = job
		job.startedAt = os.clock()
		FarmState.currentAction = job.owner
		task.spawn(function()
			local ok, err = pcall(job.run, job)
			if ok ~= true then
				notify("Action " .. job.owner .. " failed: " .. tostring(err), "fail:" .. job.owner)
			end
			Sequencer.running = nil
			if job.owner == "OriginReturn" then
				Sequencer.originPosition = nil
				Sequencer.originRestorePending = false
			end
			if job.wantsRequeue == true and job.requeued ~= true and shuttingDown ~= true then
				job.requeued = true
				job.cancelled = false
				job.wantsRequeue = false
				job.submitted = os.clock()
				table.insert(Sequencer.queue, job)
			end
			if job.postMoveDelayDone ~= true and shuttingDown ~= true then
				Sequencer.cooldownUntil = os.clock() + Move.ActionDelay
			end
			if isManualJob(job) == true then
				hideMarker()
			end
		end)
	end)

	local function submitManualClick(position)
		removePendingManualJobs()
		Sequencer.preemptForManual()
		local job = Sequencer.submit("ManualClick", "manual", 50, function(clickJob)
			local arrived = Movement.moveTo(position, clickJob)
			if arrived ~= true and clickJob.cancelled ~= true then
				notify("Manual movement did not reach the destination.", "manualmove")
			end
		end, true, false)
		if job ~= nil then
			showMarker(position)
		end
	end

	do
		local clickActive = function()
			return FarmState.flags.clickDestination == true
		end
		track(Svc.UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if clickActive() ~= true then
				return
			end
			if gameProcessed == true then
				return
			end
			if os.clock() < suppressClickUntil then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local okMouse, mouseLocation = pcall(function()
				return Svc.UserInputService:GetMouseLocation()
			end)
			if okMouse ~= true or typeof(mouseLocation) ~= "Vector2" then
				return
			end
			local camera = Svc.Workspace.CurrentCamera
			if camera == nil then
				return
			end
			local okRay, ray = pcall(function()
				return camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
			end)
			if okRay ~= true or ray == nil then
				return
			end
			local char = Svc.Players.LocalPlayer.Character
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = char ~= nil and { char } or {}
			local okCast, result = pcall(function()
				return Svc.Workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
			end)
			if okCast ~= true or result == nil then
				notify("No valid destination.", "nodestination")
				return
			end
			local hit = result.Position
			if math.abs(hit.X) > 400 or hit.Y < 0 or math.abs(hit.Z) > 4200 then
				notify("No valid destination.", "nodestination")
				return
			end
			local char2, humanoid2, root2 = getCharacter()
			if char2 == nil then
				return
			end
			local raised = Vector3.new(hit.X, hit.Y, hit.Z)
			submitManualClick(raised)
		end))
		track(Svc.UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if clickActive() ~= true then
				return
			end
			if processedByUI == true then
				return
			end
			if os.clock() < suppressClickUntil then
				return
			end
			local camera = Svc.Workspace.CurrentCamera
			if camera == nil then
				return
			end
			local char = Svc.Players.LocalPlayer.Character
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = char ~= nil and { char } or {}
			local okCast, result = pcall(function()
				local direction = (Vector3.new(position.X, position.Y, position.Z) - camera.CFrame.Position).Unit * 1000
				return Svc.Workspace:Raycast(camera.CFrame.Position, direction, raycastParams)
			end)
			if okCast ~= true or result == nil then
				notify("No valid destination.", "nodestination")
				return
			end
			local hit = result.Position
			if math.abs(hit.X) > 400 or hit.Y < 0 or math.abs(hit.Z) > 4200 then
				notify("No valid destination.", "nodestination")
				return
			end
			submitManualClick(Vector3.new(hit.X, hit.Y, hit.Z))
		end))
	end

	do
		task.spawn(function()
			local plots = resolve(Svc.Workspace, 15, "HeroMap", "Plots")
			if plots ~= nil then
				PlotState.plotsFolder = plots
				PlotPoll.folderResolved = true
			end
		end)
	end

	local function refreshPlot()
		if PlotState.plotsFolder == nil then
			if PlotPoll.folderResolved ~= true then
				local plots = resolve(Svc.Workspace, 0, "HeroMap", "Plots")
				if plots ~= nil then
					PlotState.plotsFolder = plots
					PlotPoll.folderResolved = true
				end
			end
			if PlotState.plotsFolder == nil then
				return nil
			end
		end
		if PlotState.plot ~= nil and PlotState.plot.Parent == PlotState.plotsFolder then
			return PlotState.plot
		end
		local player = Svc.Players.LocalPlayer
		for _, plot in ipairs(PlotState.plotsFolder:GetChildren()) do
			if plot:GetAttribute("OwnerId") == player.UserId then
				PlotState.plot = plot
				notifyOnce("Your plot was found: " .. plot.Name, "plotfound")
				return plot
			end
		end
		return nil
	end

	local function getPlotOrigin(plot)
		if plot == nil then
			return nil
		end
		local origin = plot:GetAttribute("Origin")
		if typeof(origin) == "Vector3" then
			return origin
		end
		return nil
	end

	local function plotPenHasSpace(plot, isEgg)
		local heroesFolder = plot:FindFirstChild("Heroes")
		local eggsFolder = plot:FindFirstChild("Eggs")
		if isEgg then
			local count = eggsFolder ~= nil and #eggsFolder:GetChildren() or 0
			return count < GameData.Products.PEN_EGGS
		end
		local slots = plot:GetAttribute("Slots") or 10
		local count = heroesFolder ~= nil and #heroesFolder:GetChildren() or 0
		return count < slots
	end

	local function backpackHeroTools()
		local player = Svc.Players.LocalPlayer
		local backpack = player:FindFirstChild("Backpack")
		local result = {}
		if backpack == nil then
			return result
		end
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") and (item:GetAttribute("HeroId") ~= nil or item:GetAttribute("EggId") ~= nil) then
				table.insert(result, item)
			end
		end
		return result
	end

	local function waitForAttribute(job, readFn, timeout)
		local start = os.clock()
		while os.clock() - start < (timeout or 8) do
			if job ~= nil and job.cancelled == true then
				return false
			end
			if shuttingDown == true then
				return false
			end
			if readFn() == true then
				return true
			end
			task.wait(0.2)
		end
		return false
	end

	local function placeBackpackBest(job)
		local plot = refreshPlot()
		local origin = getPlotOrigin(plot)
		if plot == nil or origin == nil then
			return 0
		end
		local char, humanoid = getCharacter()
		if char == nil then
			return 0
		end
		local tools = backpackHeroTools()
		if #tools == 0 then
			return 0
		end
		local heroes = {}
		local eggs = {}
		for _, tool in ipairs(tools) do
			if tool:GetAttribute("EggId") ~= nil then
				table.insert(eggs, tool)
			else
				table.insert(heroes, tool)
			end
		end
		table.sort(heroes, function(a, b)
			local heroA = GameData.Roster.find(a.Name)
			local heroB = GameData.Roster.find(b.Name)
			local rarityA = heroA ~= nil and heroA.rarity or 0
			local rarityB = heroB ~= nil and heroB.rarity or 0
			return rarityA > rarityB
		end)
		local ordered = {}
		for _, tool in ipairs(heroes) do
			table.insert(ordered, tool)
		end
		for _, tool in ipairs(eggs) do
			table.insert(ordered, tool)
		end
		local depth = plot:GetAttribute("Depth") or 48
		local maxRowZ = math.max(8, depth - 8)
		local placed = 0
		for _, tool in ipairs(ordered) do
			if job ~= nil and job.cancelled == true then
				break
			end
			if shuttingDown == true then
				break
			end
			local isEgg = tool:GetAttribute("EggId") ~= nil
			if plotPenHasSpace(plot, isEgg) then
				local char2, humanoid2 = getCharacter()
				if char2 == nil then
					break
				end
				local offsetX = ((placed % 5) - 2) * 8
				local rowZ = 8 + (placed // 5) * 8
				if rowZ > maxRowZ then
					rowZ = maxRowZ
				end
				local placeTarget = Vector3.new(origin.X + offsetX, GameData.Throw.TOP, origin.Z - rowZ)
				pcall(function()
					humanoid2:EquipTool(tool)
				end)
				task.wait(0.3)
				local ok = fireRemote("Place", tool, placeTarget)
				if ok == true then
					placed = placed + 1
					task.wait(1.1)
				else
					pcall(function()
						humanoid2:UnequipTools()
					end)
					break
				end
			else
				break
			end
		end
		if placed > 0 then
			notify(placed .. " heroes or eggs placed in the pen.", "place")
		end
		return placed
	end

	function Actions.Tutorial(job)
		local player = Svc.Players.LocalPlayer
		local stepValue = player:GetAttribute("Tutorial")
		if type(stepValue) ~= "number" then
			return
		end
		local step = math.floor(stepValue)
		FarmState.currentAction = "Tutorial step " .. tostring(step)
		if step == 1 or step == 7 then
			local zoneTarget = Vector3.new(0, GameData.Throw.TOP, GameData.Throw.Zone.zMin + 2.5)
			local moved = Movement.moveTo(zoneTarget, job)
			if moved ~= true then
				return
			end
			waitForAttribute(job, function()
				return player:GetAttribute("Tutorial") ~= stepValue
			end, 30)
		elseif step == 2 then
			local plot = refreshPlot()
			local origin = getPlotOrigin(plot)
			if origin == nil then
				return
			end
			local tools = backpackHeroTools()
			if #tools == 0 then
				return
			end
			local tool = tools[1]
			local isEgg = tool:GetAttribute("EggId") ~= nil
			if plotPenHasSpace(plot, isEgg) ~= true then
				return
			end
			local char, humanoid = getCharacter()
			if char == nil then
				return
			end
			pcall(function()
				humanoid:EquipTool(tool)
			end)
			task.wait(0.3)
			local placeTarget = Vector3.new(origin.X, GameData.Throw.TOP, origin.Z - 14)
			local okPlace = fireRemote("Place", tool, placeTarget)
			if okPlace ~= true then
				pcall(function()
					humanoid:UnequipTools()
				end)
			end
			waitForAttribute(job, function()
				return player:GetAttribute("Tutorial") ~= stepValue
			end, 10)
		elseif step == 3 then
			fireRemote("BagBuy")
			waitForAttribute(job, function()
				return player:GetAttribute("Tutorial") ~= stepValue
			end, 10)
		elseif step == 4 then
			local plot = refreshPlot()
			local training = plot ~= nil and plot:GetAttribute("Training") or nil
			if typeof(training) ~= "Vector3" then
				return
			end
			local spot = Vector3.new(training.X, GameData.Throw.TOP, training.Z - 3.2)
			local moved = Movement.moveTo(spot, job)
			if moved ~= true then
				return
			end
			waitForAttribute(job, function()
				return player:GetAttribute("TrainSpot") ~= nil
			end, 10)
			waitForAttribute(job, function()
				return player:GetAttribute("Tutorial") ~= stepValue
			end, 20)
		elseif step == 5 then
			fireRemote("TrainStop")
			waitForAttribute(job, function()
				return player:GetAttribute("Tutorial") ~= stepValue
			end, 10)
		elseif step == 6 then
			local money = tonumber(player:GetAttribute("Money")) or 0
			local target = nil
			for _, food in ipairs(GameData.Foods) do
				if food.price > 0 and GameData.Economy.owns(player, food.key) ~= true and money >= food.price then
					target = food
					break
				end
			end
			if target == nil then
				FarmState.tutorialAttempts = FarmState.tutorialAttempts + 1
				if FarmState.tutorialAttempts >= Move.MaxStepAttempts then
					FarmState.tutorialPaused = true
					notify("Tutorial paused: not enough money for the next food. Turn Auto Tutorial off and on to retry.", "tutfood")
				end
				return
			end
			local ok = fireRemote("Shop", "buy", target.key, 1)
			if ok == true then
				waitForAttribute(job, function()
					return player:GetAttribute("Tutorial") ~= stepValue
				end, 10)
			else
				FarmState.tutorialAttempts = FarmState.tutorialAttempts + 1
				if FarmState.tutorialAttempts >= Move.MaxStepAttempts then
					FarmState.tutorialPaused = true
					notify("Tutorial paused after repeated failed steps.", "tutfail")
				end
			end
		else
			notifyOnce("Tutorial step " .. tostring(step) .. " is not automated.", "tutstep")
		end
	end

	function Actions.Throw(job)
		local player = Svc.Players.LocalPlayer
		if os.clock() < FarmState.throwBlockedUntil then
			return
		end
		local zoneTarget = Vector3.new(0, GameData.Throw.TOP, GameData.Throw.Zone.zMin + 2.5)
		FarmState.currentAction = "Moving to throw zone"
		local moved = Movement.moveTo(zoneTarget, job)
		if moved ~= true then
			return
		end
		local started = waitForAttribute(job, function()
			return player:GetAttribute("HudMode") ~= nil
		end, 10)
		if started ~= true then
			FarmState.throwBlockedUntil = os.clock() + 30
			notifyOnce("The throw sequence did not start; retrying later.", "throwblocked")
			return
		end
		FarmState.currentAction = "Throwing"
		waitForAttribute(job, function()
			return player:GetAttribute("HudMode") == nil
		end, 90)
		if isEnabled("BestPlace") == true and job.cancelled ~= true then
			FarmState.currentAction = "Placing caught heroes"
			placeBackpackBest(job)
		end
	end

	function Actions.PlaceHeroes(job)
		placeBackpackBest(job)
	end

	function Actions.BagBuy(job)
		local player = Svc.Players.LocalPlayer
		local bagLevel = tonumber(player:GetAttribute("BagLevel")) or 0
		if bagLevel >= GameData.Bags.MAX then
			return
		end
		local nextTier = GameData.Bags.TIERS[bagLevel + 1]
		local money = tonumber(player:GetAttribute("Money")) or 0
		if nextTier == nil or money < nextTier.price then
			return
		end
		local plot = refreshPlot()
		local origin = getPlotOrigin(plot)
		if origin == nil then
			return
		end
		FarmState.currentAction = "Buying bag"
		local standPosition = Vector3.new(origin.X, GameData.Throw.TOP, origin.Z - 4)
		local bagUpgrade = plot:FindFirstChild("BagUpgrade")
		if bagUpgrade ~= nil then
			local disc = bagUpgrade:FindFirstChild("Disc")
			if disc ~= nil and disc:IsA("BasePart") then
				standPosition = Vector3.new(disc.Position.X, GameData.Throw.TOP, disc.Position.Z + 3)
			end
		end
		local moved = Movement.moveTo(standPosition, job)
		if moved ~= true and job.cancelled == true then
			return
		end
		fireRemote("BagBuy")
		waitForAttribute(job, function()
			return (tonumber(player:GetAttribute("BagLevel")) or 0) > bagLevel
		end, 6)
		if (tonumber(player:GetAttribute("BagLevel")) or 0) > bagLevel then
			notify("Bag purchased: " .. GameData.Bags.TIERS[bagLevel + 1].name, "bagbuy")
		end
	end

	function Actions.Train(job)
		local player = Svc.Players.LocalPlayer
		if player:GetAttribute("TrainSpot") ~= nil then
			return
		end
		local plot = refreshPlot()
		local training = plot ~= nil and plot:GetAttribute("Training") or nil
		if typeof(training) ~= "Vector3" then
			return
		end
		FarmState.currentAction = "Moving to training spot"
		local spot = Vector3.new(training.X, GameData.Throw.TOP, training.Z - 3.2)
		local moved = Movement.moveTo(spot, job)
		if moved ~= true then
			return
		end
		waitForAttribute(job, function()
			return player:GetAttribute("TrainSpot") ~= nil
		end, 10)
		FarmState.currentAction = "Training"
	end

	local ChainOrder = { "PlaceHeroes", "Throw", "BagBuy", "Train" }

	setLoop("FarmOrchestrator", function()
		return true
	end, function()
		return 0.3
	end, function()
		if shuttingDown == true then
			return
		end
		local player = Svc.Players.LocalPlayer
		local tutorialPending = isEnabled("Tutorial") == true
			and FarmState.tutorialPaused ~= true
			and type(player:GetAttribute("Tutorial")) == "number"
		if tutorialPending then
			if Sequencer.running == nil or Sequencer.running.owner ~= "Tutorial" then
				local queued = false
				for _, job in ipairs(Sequencer.queue) do
					if job.owner == "Tutorial" then
						queued = true
					end
				end
				if queued ~= true then
					Sequencer.submit("Tutorial", "tutorial", 40, Actions.Tutorial, true, false)
				end
			end
			return
		end
		for _, actionName in ipairs(ChainOrder) do
			if isEnabled(actionName) == true then
				local action = Actions[actionName]
				if action ~= nil then
					local canRun = true
					if actionName == "Train" and player:GetAttribute("TrainSpot") ~= nil then
						canRun = false
					end
					if actionName == "Throw" and os.clock() < FarmState.throwBlockedUntil then
						canRun = false
					end
					if actionName == "PlaceHeroes" and #backpackHeroTools() == 0 then
						canRun = false
					end
					if actionName == "BagBuy" then
						local bagLevel = tonumber(player:GetAttribute("BagLevel")) or 0
						local nextTier = GameData.Bags.TIERS[bagLevel + 1]
						local money = tonumber(player:GetAttribute("Money")) or 0
						if nextTier == nil or money < nextTier.price then
							canRun = false
						end
					end
					if canRun == true and CharController.isHeld() ~= true then
						local priorities = { PlaceHeroes = 26, Throw = 24, BagBuy = 22, Train = 15 }
						Sequencer.submit(actionName, "chain", priorities[actionName] or 20, action, true, true)
					end
				end
			end
		end
		local movingEnabled = FarmState.flags.Train == true
			or FarmState.flags.Throw == true
			or FarmState.flags.BagBuy == true
			or FarmState.flags.Tutorial == true
			or FarmState.flags.AutoProgress == true
			or FarmState.flags.clickDestination == true
		if Sequencer.originPosition ~= nil
			and Sequencer.originRestorePending ~= true
			and #Sequencer.queue == 0
			and Sequencer.running == nil
			and movingEnabled ~= true
			and CharController.isHeld() ~= true then
			Sequencer.originRestorePending = true
			local origin = Sequencer.originPosition
			Sequencer.submit("OriginReturn", "origin", 5, function(job)
				Movement.moveTo(origin, job)
			end, true, false)
		end
	end)

	setLoop("ClaimRewards", function()
		return isEnabled("ClaimRewards")
	end, function()
		return 5 + math.random() * 0.5
	end, function()
		local player = Svc.Players.LocalPlayer
		if player:GetAttribute("DailyReady") == true then
			local ok, okFlag, message = fireRemote("ClaimDaily")
			if ok == true then
				notify("Daily reward claimed: " .. tostring(message), "claimdaily")
			end
			return
		end
		local playStart = player:GetAttribute("PlayStart")
		if type(playStart) == "number" then
			local elapsed = Svc.Workspace:GetServerTimeNow() - playStart
			for index, gift in ipairs(GameData.Products.PLAY_GIFTS) do
				if player:GetAttribute("PlayGot_" .. tostring(index)) ~= true and elapsed >= gift.min * 60 then
					local okPlay = fireRemote("ClaimPlay", index)
					if okPlay == true then
						notify("Play gift claimed: " .. gift.name, "claimplay" .. tostring(index))
					end
					return
				end
			end
		end
		local cashPile = tonumber(player:GetAttribute("CashPile")) or 0
		if cashPile > 0 and player:GetAttribute("OfflineDoubled") == true then
			local okCash = fireRemote("CashClaim")
			if okCash == true then
				notify("Offline cash pile claimed.", "cashclaim")
			end
			return
		end
		if FarmState.inGroup == nil then
			task.spawn(function()
				local ok, inGroup = pcall(function()
					return player:IsInGroup(GameData.Products.GROUP_ID)
				end)
				if ok and type(inGroup) == "boolean" then
					FarmState.inGroup = inGroup
				else
					FarmState.inGroup = false
				end
			end)
			return
		end
		if FarmState.inGroup == true and player:GetAttribute("FreeHeroClaimed") ~= true and FarmState.freeHeroAttempts < Move.MaxStepAttempts then
			local okFree = fireRemote("ClaimFree")
			if okFree == true then
				FarmState.freeHeroAttempts = 0
				notify("Free group hero claimed.", "claimfree")
			else
				FarmState.freeHeroAttempts = FarmState.freeHeroAttempts + 1
			end
		end
	end)

	setLoop("BuyFood", function()
		return isEnabled("BuyFood")
	end, function()
		return 10 + math.random() * 0.5
	end, function()
		local player = Svc.Players.LocalPlayer
		local targetName = FarmState.selections.TargetFood
		local target = GameData.FoodByKey[targetName]
		if target == nil then
			return
		end
		if GameData.Economy.owns(player, target.key) then
			return
		end
		local money = tonumber(player:GetAttribute("Money")) or 0
		if money < target.price then
			return
		end
		local ok = fireRemote("Shop", "buy", target.key, 1)
		if ok == true then
			notify("Bought food: " .. target.name, "buyfood")
		end
	end)

	setLoop("SelectFood", function()
		return isEnabled("SelectFood")
	end, function()
		return 10 + math.random() * 0.5
	end, function()
		local player = Svc.Players.LocalPlayer
		local current = player:GetAttribute("Food")
		local bestKey = GameData.Economy.FREE_FOOD
		local bestLuck = 1
		for _, food in ipairs(GameData.Foods) do
			if GameData.Economy.owns(player, food.key) and food.luck >= bestLuck then
				bestLuck = food.luck
				bestKey = food.key
			end
		end
		if current ~= bestKey then
			local ok = fireRemote("Shop", "select", bestKey)
			if ok == true then
				notify("Food selected: " .. (GameData.FoodByKey[bestKey] ~= nil and GameData.FoodByKey[bestKey].name or bestKey), "selectfood")
			end
		end
	end)

	setLoop("Expand", function()
		return isEnabled("Expand")
	end, function()
		return 15 + math.random() * 0.5
	end, function()
		local plot = refreshPlot()
		if plot == nil then
			return
		end
		local slots = tonumber(plot:GetAttribute("Slots")) or 10
		if slots < 10 or slots >= 22 or slots % 2 ~= 0 then
			return
		end
		local priceIndex = (slots - 10) / 2 + 1
		local price = GameData.Economy.EXPAND_PRICE[priceIndex]
		if price == nil then
			return
		end
		local player = Svc.Players.LocalPlayer
		local money = tonumber(player:GetAttribute("Money")) or 0
		if money < price then
			return
		end
		local ok = fireRemote("Shop", "expand")
		if ok == true then
			notify("Pen expanded to " .. tostring(slots + 2) .. " slots.", "expand")
		end
	end)

	setLoop("SellHeroes", function()
		return isEnabled("SellHeroes")
	end, function()
		return 15 + math.random() * 0.5
	end, function()
		local minRarityPos = GameData.RarityPos[FarmState.selections.MinRarity or "Common"] or 1
		if minRarityPos <= 1 then
			return
		end
		local plot = refreshPlot()
		if plot == nil then
			return
		end
		local heroesFolder = plot:FindFirstChild("Heroes")
		if heroesFolder == nil then
			return
		end
		local sellList = {}
		for _, heroModel in ipairs(heroesFolder:GetChildren()) do
			local hero = GameData.Roster.find(heroModel.Name)
			if hero ~= nil and hero.rarity < minRarityPos then
				table.insert(sellList, heroModel)
			end
		end
		if #sellList == 0 then
			return
		end
		local ok, okFlag, message = fireRemote("Shop", "sellList", sellList)
		if ok == true then
			notify("Sold " .. #sellList .. " heroes below " .. FarmState.selections.MinRarity .. ".", "sell")
		end
	end)

	setLoop("EquipBest", function()
		return isEnabled("EquipBest")
	end, function()
		return 30 + math.random()
	end, function()
		fireRemote("Heroes", "best")
	end)

	setLoop("ClaimIndex", function()
		return isEnabled("ClaimIndex")
	end, function()
		return 10 + math.random() * 0.5
	end, function()
		local player = Svc.Players.LocalPlayer
		local indexFolder = player:FindFirstChild("Index")
		if indexFolder == nil then
			return
		end
		for _, biomeKey in ipairs(GameData.Roster.ORDER) do
			if player:GetAttribute("IndexClaimed_" .. biomeKey) ~= true then
				local complete = true
				for _, hero in ipairs(GameData.Roster.HEROES[biomeKey]) do
					local entry = indexFolder:FindFirstChild(hero.name)
					if entry == nil or entry.Value ~= true then
						complete = false
						break
					end
				end
				if complete == true then
					local ok, okFlag, message = fireRemote("ClaimIndex", biomeKey)
					if ok == true then
						notify("Index reward claimed for " .. biomeKey .. ": " .. tostring(message), "indexclaim" .. biomeKey)
					end
					return
				end
			end
		end
	end)

	setLoop("TrainBoost", function()
		return isEnabled("Train")
	end, function()
		return 15 + math.random()
	end, function()
		local player = Svc.Players.LocalPlayer
		if player:GetAttribute("TrainSpot") == nil then
			return
		end
		if FarmState.flags.autoTrainBoost == true then
			fireRemote("TrainBoost")
		end
		local hasAutoClick = player:GetAttribute("Pass_AutoClick") == true or player:GetAttribute("Pass_AutoClickOP") == true
		if hasAutoClick == true and player:GetAttribute("Pref_AutoClick") ~= 1 then
			fireRemote("Pref", "AutoClick", 1)
		end
	end)

	do
		local player = Svc.Players.LocalPlayer
		local okIdle, idleConnection = pcall(function()
			return player.Idled:Connect(function()
				if FarmState.flags.antiAFK ~= true then
					return
				end
				local okVirtualUser, VirtualUser = pcall(function()
					return VirtualUser
				end)
				if okVirtualUser ~= true or VirtualUser == nil then
					return
				end
				if type(VirtualUser.CaptureController) ~= "function" then
					return
				end
				suppressClickUntil = os.clock() + 2
				pcall(function()
					VirtualUser:CaptureController()
				end)
				if type(VirtualUser.ClickButton) == "function" then
					pcall(function()
						VirtualUser:ClickButton(0, 0)
					end)
				end
			end)
		end)
		if okIdle and idleConnection ~= nil then
			track(idleConnection)
		end
	end

	do
		local skipQueue = {}
		local skippedCount = 0
		local gameGui = Svc.Players.LocalPlayer:FindFirstChild("PlayerGui")

		local function queueSkip()
			table.insert(skipQueue, os.clock())
		end

		local function connectGui(gui)
			track(gui.DescendantAdded:Connect(function(descendant)
				if descendant:IsA("TextLabel") and descendant.Name == "SkipHint" then
					queueSkip()
				end
			end))
		end

		if gameGui ~= nil then
			connectGui(gameGui)
			for _, descendant in ipairs(gameGui:GetDescendants()) do
				if descendant:IsA("TextLabel") and descendant.Name == "SkipHint" then
					queueSkip()
				end
			end
		else
			task.spawn(function()
				local waited = resolve(Svc.Players.LocalPlayer, 15, "PlayerGui")
				if waited ~= nil then
					connectGui(waited)
				end
			end)
		end

		setLoop("AnimationSkip", function()
			return FarmState.animSkip.Reveal == true
		end, function()
			return 0.2
		end, function()
			local processed = 0
			while #skipQueue > 0 and processed < 3 do
				table.remove(skipQueue, 1)
				processed = processed + 1
				local okVirtualUser, VirtualUser = pcall(function()
					return VirtualUser
				end)
				if okVirtualUser == true and VirtualUser ~= nil and type(VirtualUser.CaptureController) == "function" then
					suppressClickUntil = os.clock() + 1
					pcall(function()
						VirtualUser:CaptureController()
					end)
					if type(VirtualUser.ClickButton) == "function" then
						pcall(function()
							VirtualUser:ClickButton(0, 0)
						end)
					end
					AnimSkip.skippedCount = (AnimSkip.skippedCount or 0) + 1
					AnimSkip.lastCategory = "Reveal"
				else
					notifyOnce("Skip needs VirtualUser, which this executor does not expose.", "vu")
					break
				end
			end
		end)
	end

	do
		local meterLabel = nil
		local lastClickAt = 0
		setLoop("PerfectThrowWatch", function()
			return FarmState.flags.autoPerfectThrow == true and HookState.installed ~= true
		end, function()
			return 0.05
		end, function()
			if meterLabel == nil or meterLabel.Parent == nil then
				local playerGui = Svc.Players.LocalPlayer:FindFirstChild("PlayerGui")
				if playerGui == nil then
					return
				end
				local throwGui = playerGui:FindFirstChild(GameData.Meter.gui)
				if throwGui == nil then
					return
				end
				meterLabel = resolve(throwGui, 0, GameData.Meter.path[1], GameData.Meter.path[2], GameData.Meter.path[3], GameData.Meter.path[4])
				return
			end
			local okText, text = pcall(function()
				return meterLabel.Text
			end)
			if okText ~= true or text ~= GameData.Meter.perfectScore then
				return
			end
			local now = os.clock()
			if now - lastClickAt < 2 then
				return
			end
			lastClickAt = now
			local okVirtualUser, VirtualUser = pcall(function()
				return VirtualUser
			end)
			if okVirtualUser ~= true or VirtualUser == nil or type(VirtualUser.CaptureController) ~= "function" then
				notifyOnce("Auto Perfect Throw needs VirtualUser for the fallback click on this executor.", "perfvu")
				return
			end
			suppressClickUntil = os.clock() + 1
			pcall(function()
				VirtualUser:CaptureController()
			end)
			if type(VirtualUser.ClickButton) == "function" then
				pcall(function()
					VirtualUser:ClickButton(0, 0)
				end)
			end
			FarmState.perfectThrows = FarmState.perfectThrows + 1
		end)
	end

	local tabApiLabel = nil

	local function createTab(name)
		local attempts = {
			{ label = "CreateTab with Name", fn = function()
				return Window:CreateTab({ Name = name })
			end },
			{ label = "CreateTab with Title", fn = function()
				return Window:CreateTab({ Title = name })
			end },
			{ label = "CreateTab string", fn = function()
				return Window:CreateTab(name)
			end },
			{ label = "AddTab with Title", fn = function()
				return Window:AddTab({ Title = name })
			end },
			{ label = "AddTab with Name", fn = function()
				return Window:AddTab({ Name = name })
			end },
			{ label = "AddTab string", fn = function()
				return Window:AddTab(name)
			end },
			{ label = "MakeTab with Name", fn = function()
				return Window:MakeTab({ Name = name })
			end },
			{ label = "NewTab with Name", fn = function()
				return Window:NewTab({ Name = name })
			end }
		}
		for _, attempt in ipairs(attempts) do
			local ok, tab = pcall(attempt.fn)
			if ok and tab ~= nil then
				if tabApiLabel == nil then
					tabApiLabel = attempt.label
				end
				table.insert(Handle.Tabs, tab)
				return tab
			end
		end
		return nil
	end

	local function normalizeDropdownValue(value)
		if type(value) == "table" then
			for key, flag in pairs(value) do
				if flag == true then
					return key
				end
			end
			return nil
		end
		return value
	end

	local function addSection(tab, name, description)
		if tab == nil then
			return
		end
		pcall(function()
			tab:CreateSection({ Name = name, Description = description })
		end)
	end

	local function makeToggle(tab, config)
		if tab == nil then
			return nil
		end
		local ok, object = pcall(function()
			return tab:CreateToggle({
				Name = config.name,
				Description = config.description,
				Flag = config.flag,
				CurrentValue = config.current == true,
				Callback = config.callback
			})
		end)
		if ok and object ~= nil then
			if config.stopAll == true then
				table.insert(toggleRegistry, { object = object })
			end
			if config.defaultOn == true then
				table.insert(defaultOnToggles, object)
			end
			return object
		end
		return nil
	end

	local function makeDropdown(tab, config)
		if tab == nil then
			return nil
		end
		local ok, object = pcall(function()
			return tab:CreateDropdown({
				Name = config.name,
				Description = config.description,
				Options = config.options,
				CurrentOption = config.current,
				Flag = config.flag,
				Callback = config.callback
			})
		end)
		if ok and object ~= nil then
			return object
		end
		return nil
	end

	local function makeSlider(tab, config)
		if tab == nil then
			return nil
		end
		local ok, object = pcall(function()
			return tab:CreateSlider({
				Name = config.name,
				Description = config.description,
				Range = config.range,
				Increment = config.increment,
				CurrentValue = config.current,
				Suffix = config.suffix,
				Flag = config.flag,
				Callback = config.callback
			})
		end)
		if ok and object ~= nil then
			return object
		end
		return nil
	end

	local function makeButton(tab, config)
		if tab == nil then
			return nil
		end
		local ok, object = pcall(function()
			return tab:CreateButton({
				Name = config.name,
				Description = config.description,
				Interact = config.interact,
				Callback = config.callback
			})
		end)
		if ok and object ~= nil then
			return object
		end
		return nil
	end

	local function makeParagraph(tab, title, content)
		if tab == nil then
			return nil
		end
		local ok, frame, titleLabel, contentLabel, controller = pcall(function()
			return tab:CreateParagraph({ Title = title, Content = content })
		end)
		if ok and controller ~= nil then
			return controller
		end
		return nil
	end

	local function buildStatisticsTab()
		local tab = createTab("Statistics")
		if tab == nil then
			return
		end
		addSection(tab, "Live Statistics", "Read only view of your leaderstats and player attributes.")
		local leaderController = makeParagraph(tab, "Leaderstats", "No data")
		if leaderController ~= nil then
			paragraphs.Leaderstats = leaderController
		end
		local attrController = makeParagraph(tab, "Player Attributes", "No data")
		if attrController ~= nil then
			paragraphs.Attributes = attrController
		end
	end

	local function buildAutoFarmTab()
		local tab = createTab("Auto Farm")
		if tab == nil then
			return
		end
		addSection(tab, "Master Control", "The master follows the full chain: tutorial, place, throw, bags, food, train, claims.")
		makeToggle(tab, {
			name = "Auto Progress",
			description = "Runs the whole progress chain end to end. Individual toggles keep working on their own when this is off.",
			flag = "HT_AutoProgress",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.AutoProgress = state == true
			end
		})
		addSection(tab, "Automation", "Each action checks live state and requirements before it acts.")
		makeToggle(tab, {
			name = "Auto Train",
			description = "Walks to your plot training circle and stands there while the server punching loop runs. Also enables the game AutoClick setting when you own that gamepass.",
			flag = "HT_AutoTrain",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.Train = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Train Boost",
			description = "Fires the game TrainBoost remote about every 15 seconds while standing on the training spot. Server cooldowns still apply.",
			flag = "HT_AutoBoost",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.autoTrainBoost = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Throw",
			description = "Walks into the throw zone so the game runs its own throw and catch sequence, then repeats when it ends.",
			flag = "HT_AutoThrow",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.Throw = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Perfect Throw",
			description = "Sends every throw with maximum power (1.0), the exact value the game itself sends for a lucky throw, so each throw lands in the perfect zone for the +20 bonus. Uses a namecall hook on the game's own Throw call when your executor supports it, otherwise it clicks at the moment the meter shows +20.",
			flag = "HT_AutoPerfectThrow",
			current = true,
			stopAll = true,
			defaultOn = true,
			callback = function(state)
				FarmState.flags.autoPerfectThrow = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Best Place",
			description = "Right after each throw sequence ends, places the caught heroes into your pen best first: highest rarity heroes first, then eggs. Placement positions spread across the pen using the game's own pen bounds.",
			flag = "HT_AutoBestPlace",
			current = true,
			stopAll = true,
			defaultOn = true,
			callback = function(state)
				FarmState.flags.BestPlace = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Place Heroes",
			description = "Equips hero and egg tools from the backpack and places them in your pen best first with the game Place remote. Stops when the pen is full.",
			flag = "HT_AutoPlace",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.PlaceHeroes = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Bag Buy",
			description = "Buys the next punching bag with money when you can afford it, standing at your plot first.",
			flag = "HT_AutoBag",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.BagBuy = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Sell Heroes",
			description = "Sells placed heroes below the Minimum Rarity through the game sell list. With Minimum Rarity at Common nothing is sold.",
			flag = "HT_AutoSell",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.SellHeroes = state == true
			end
		})
		makeDropdown(tab, {
			name = "Minimum Rarity",
			description = "Heroes at or above this rarity are kept. Only used before a sell is fired. Unknown heroes are skipped.",
			options = GameData.RarityOrder,
			current = "Common",
			flag = "HT_MinRarity",
			callback = function(value)
				local option = normalizeDropdownValue(value)
				if option ~= nil and GameData.RarityPos[option] ~= nil then
					FarmState.selections.MinRarity = option
				end
			end
		})
		makeToggle(tab, {
			name = "Auto Equip Best",
			description = "Uses the game equip best action about every 30 seconds.",
			flag = "HT_AutoEquipBest",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.EquipBest = state == true
			end
		})
		local statusController = makeParagraph(tab, "Farm Status", "Idle")
		if statusController ~= nil then
			paragraphs.FarmStatus = statusController
		end
	end

	local function buildProgressTab()
		local tab = createTab("Progress")
		if tab == nil then
			return
		end
		addSection(tab, "Next Goal", "Computed live from the game data tables: what to reach for next.")
		local goalController = makeParagraph(tab, "Next Goal", "No data")
		if goalController ~= nil then
			paragraphs.NextGoal = goalController
		end
	end

	local function buildShopTab()
		local tab = createTab("Shop and Eggs")
		if tab == nil then
			return
		end
		addSection(tab, "Food", "Buys and selects food with in game money through the game shop remote.")
		local foodNames = {}
		local foodByName = {}
		for _, food in ipairs(GameData.Foods) do
			table.insert(foodNames, food.name)
			foodByName[food.name] = food
		end
		makeToggle(tab, {
			name = "Auto Buy Food",
			description = "Buys the selected target food with money when you do not own it and can afford it.",
			flag = "HT_AutoBuyFood",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.BuyFood = state == true
			end
		})
		makeDropdown(tab, {
			name = "Target Food",
			description = "The food Auto Buy Food tries to own. Prices come from the game economy table.",
			options = foodNames,
			current = "Apple",
			flag = "HT_TargetFood",
			callback = function(value)
				local option = normalizeDropdownValue(value)
				if option ~= nil and foodByName[option] ~= nil then
					FarmState.selections.TargetFood = foodByName[option].key
				end
			end
		})
		makeToggle(tab, {
			name = "Auto Select Best Food",
			description = "Selects the highest luck food you own so every throw uses it.",
			flag = "HT_AutoSelectFood",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.SelectFood = state == true
			end
		})
		makeToggle(tab, {
			name = "Auto Expand Pen",
			description = "Buys one more hero slot with money when the next expand price is affordable.",
			flag = "HT_AutoExpand",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.Expand = state == true
			end
		})
		local foodController = makeParagraph(tab, "Food Status", "No data")
		if foodController ~= nil then
			paragraphs.FoodStatus = foodController
		end
		local eggController = makeParagraph(tab, "Egg Status", "No data")
		if eggController ~= nil then
			paragraphs.EggStatus = eggController
		end
	end

	local function buildProgressSkipTab()
		local tab = createTab("Progress Skip")
		if tab == nil then
			return
		end
		addSection(tab, "Tutorial", "The tutorial is completed step by step the normal way, in order.")
		makeToggle(tab, {
			name = "Auto Tutorial",
			description = "Performs the current tutorial step in order by normal completion: walk to the throw zone, place a hero, buy the bag, stand on the circle, press STOP, buy food. The food step spends money, so this starts off.",
			flag = "HT_AutoTutorial",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.Tutorial = state == true
				if state ~= true then
					FarmState.tutorialPaused = false
					FarmState.tutorialAttempts = 0
				end
			end
		})
		makeButton(tab, {
			name = "Skip Tutorial",
			description = "Not available: the game does not offer this skip.",
			interact = "Skip",
			callback = function()
				notifyOnce("Not available: the game does not offer this skip.", "skiptutorial")
			end
		})
		addSection(tab, "Free Rewards", "Claims only rewards the game itself marks as earned and ready.")
		makeToggle(tab, {
			name = "Auto Claim Free Rewards",
			description = "Claims the daily reward when DailyReady is true, play gifts when their play time is reached, the offline cash pile when you own x2 Offline Money, and the free group hero when you are in the group. All read live state first.",
			flag = "HT_AutoClaimRewards",
			current = true,
			stopAll = true,
			defaultOn = true,
			callback = function(state)
				FarmState.flags.ClaimRewards = state == true
				if state ~= true then
					FarmState.freeHeroAttempts = 0
				end
			end
		})
		local progressController = makeParagraph(tab, "Progress Status", "No data")
		if progressController ~= nil then
			paragraphs.ProgressStatus = progressController
		end
	end

	local function buildAnimationsTab()
		local tab = createTab("Animations")
		if tab == nil then
			return
		end
		addSection(tab, "Reveal Sequences", "Uses only the game's own skip control; nothing is destroyed or disabled.")
		local revealToggle
		revealToggle = makeToggle(tab, {
			name = "Skip Reveal Cutscenes",
			description = "Presses the game's own skip control (the SkipHint label in HeroThrowClient) with a simulated button tap. The server has already replied to the throw, so it does not wait for this sequence. Needs VirtualUser from your executor.",
			flag = "HT_SkipReveal",
			current = false,
			callback = function(state)
				FarmState.animSkip.Reveal = state == true
			end
		})
		local animController = makeParagraph(tab, "Animation Status", "No data")
		if animController ~= nil then
			paragraphs.AnimationStatus = animController
		end
		makeButton(tab, {
			name = "Restore Animations",
			description = "Turns every skip toggle off. No game values were changed, so nothing else needs restoring.",
			interact = "Restore",
			callback = function()
				if revealToggle ~= nil then
					pcall(function()
						revealToggle:Set(false)
					end)
				end
			end
		})
	end

	local function buildTeleportTab()
		local tab = createTab("Teleport")
		if tab == nil then
			return
		end
		addSection(tab, "Movement Method", "How every framework movement travels, including farm actions.")
		makeDropdown(tab, {
			name = "Movement Method",
			description = "Click To Move walks with Humanoid MoveTo, Teleport moves instantly, Tween glides. The default is Click To Move.",
			options = { "Click To Move", "Teleport", "Tween" },
			current = "Click To Move",
			flag = "HT_MovementMethod",
			callback = function(value)
				local option = normalizeDropdownValue(value)
				if option == "Click To Move" or option == "Teleport" or option == "Tween" then
					FarmState.selections.MovementMethod = option
				end
			end
		})
		makeToggle(tab, {
			name = "Click Destination",
			description = "When on, your next screen click or tap becomes a destination and the character moves there with the selected method. Always off after a reload.",
			current = false,
			callback = function(state)
				FarmState.flags.clickDestination = state == true
				if state ~= true then
					removePendingManualJobs()
					local job = Sequencer.running
					if job ~= nil and isManualJob(job) then
						job.cancelled = true
						job.wantsRequeue = false
					end
					hideMarker()
				end
			end
		})
		makeToggle(tab, {
			name = "Show Destination Marker",
			description = "Shows a small marker at the clicked destination until the movement finishes.",
			flag = "HT_ShowMarker",
			current = true,
			callback = function(state)
				FarmState.flags.showMarker = state == true
				if state ~= true then
					hideMarker()
				end
			end
		})
		makeToggle(tab, {
			name = "Use Pathfinding",
			description = "Click To Move follows PathfindingService waypoints when on. Affects Click To Move only.",
			flag = "HT_UsePathfinding",
			current = false,
			callback = function(state)
				FarmState.flags.usePathfinding = state == true
			end
		})
		addSection(tab, "Movement Tuning", "Speed is always read live from your character, these only scale it.")
		makeSlider(tab, {
			name = "Tween Speed Multiplier",
			description = "Multiplies your current walk speed for tween movement.",
			range = { 0.25, 4 },
			increment = 0.05,
			current = 1,
			suffix = "x",
			flag = "HT_TweenSpeed",
			callback = function(value)
				if type(value) == "number" and value > 0 then
					FarmState.numbers.tweenSpeed = value
				end
			end
		})
		makeSlider(tab, {
			name = "Arrival Distance",
			description = "How close the character must get before a move counts as arrived.",
			range = { 2, 25 },
			increment = 1,
			current = 4,
			suffix = " studs",
			flag = "HT_ArrivalDistance",
			callback = function(value)
				if type(value) == "number" and value >= 1 then
					FarmState.numbers.arrivalDistance = value
				end
			end
		})
		makeSlider(tab, {
			name = "Move Timeout",
			description = "Seconds before a Click To Move attempt falls back to a tween.",
			range = { 5, 120 },
			increment = 1,
			current = 12,
			suffix = "s",
			flag = "HT_MoveTimeout",
			callback = function(value)
				if type(value) == "number" and value >= 3 then
					FarmState.numbers.moveTimeout = value
				end
			end
		})
		addSection(tab, "Go To", "Verified locations from the game files: your plot origin, the throw zone and every biome start.")
		local targets = { "Plot", "Throw Zone" }
		for _, biome in ipairs(GameData.Biomes) do
			table.insert(targets, biome.name)
		end
		makeDropdown(tab, {
			name = "Teleport Target",
			description = "The destination used by Move To Selected. Biome positions come from the biome start table.",
			options = targets,
			current = "Plot",
			flag = "HT_TeleportTarget",
			callback = function(value)
				local option = normalizeDropdownValue(value)
				if option ~= nil then
					local valid = option == "Plot" or option == "Throw Zone"
					for _, biome in ipairs(GameData.Biomes) do
						if biome.name == option then
							valid = true
						end
					end
					if valid == true then
						FarmState.selections.TeleportTarget = option
					end
				end
			end
		})
		makeButton(tab, {
			name = "Move To Selected",
			description = "Submits a manual movement job to the selected target with the selected method.",
			interact = "Move",
			callback = function()
				removePendingManualJobs()
				Sequencer.preemptForManual()
				Sequencer.submit("MoveToSelected", "manual", 50, function(job)
					Movement.moveToSelectedTarget(job)
				end, true, false)
			end
		})
		makeButton(tab, {
			name = "Cancel Movement",
			description = "Cancels pending and running manual movements only. Farm actions are untouched.",
			interact = "Cancel",
			callback = function()
				removePendingManualJobs()
				local job = Sequencer.running
				if job ~= nil and isManualJob(job) then
					job.cancelled = true
					job.wantsRequeue = false
				end
				hideMarker()
			end
		})
	end

	local function buildUtilsTab()
		local tab = createTab("Utils")
		if tab == nil then
			return
		end
		addSection(tab, "Control", "Stops every automation but keeps the framework loaded.")
		makeButton(tab, {
			name = "Stop All Automation",
			description = "Turns every automation toggle off including the master and the Progress Skip toggles, clears the action queue and stops the current movement. Animation skips are not changed. You can turn things on again afterwards.",
			interact = "Stop All",
			callback = function()
				for _, entry in ipairs(toggleRegistry) do
					pcall(function()
						entry.object:Set(false)
					end)
				end
				for key in pairs(FarmState.flags) do
					if key ~= "showMarker" and key ~= "usePathfinding" and key ~= "clickDestination" then
						FarmState.flags[key] = false
					end
				end
				FarmState.tutorialPaused = false
				FarmState.tutorialAttempts = 0
				Sequencer.stopAllMovementJobs()
				hideMarker()
				notify("All automation stopped.", "stopall")
			end
		})
		makeToggle(tab, {
			name = "Anti AFK",
			description = "Captures the controller when Roblox marks you idle so the game does not treat you as away. Uses VirtualUser when your executor exposes it.",
			flag = "HT_AntiAFK",
			current = false,
			stopAll = true,
			callback = function(state)
				FarmState.flags.antiAFK = state == true
			end
		})
	end

	setLoop("StatusRefresh", function()
		return true
	end, function()
		return 1
	end, function()
		local player = Svc.Players.LocalPlayer
		if paragraphs.FarmStatus ~= nil then
			local running = {}
			local names = { "AutoProgress", "Train", "Throw", "BestPlace", "PlaceHeroes", "BagBuy", "SellHeroes", "EquipBest", "BuyFood", "SelectFood", "Expand", "Tutorial", "ClaimRewards", "autoPerfectThrow", "antiAFK" }
			for _, name in ipairs(names) do
				if FarmState.flags[name] == true then
					table.insert(running, name)
				end
			end
			local runningText = "None"
			if #running > 0 then
				runningText = table.concat(running, ", ")
			end
			local trainSpot = player:GetAttribute("TrainSpot")
			local hudMode = player:GetAttribute("HudMode")
			local text = "Current action: " .. FarmState.currentAction
				.. "\nEnabled: " .. runningText
				.. "\nTrainSpot: " .. (trainSpot ~= nil and tostring(trainSpot) or "None")
				.. "\nHudMode: " .. (hudMode ~= nil and tostring(hudMode) or "None")
				.. "\nPerfect throws: " .. tostring(FarmState.perfectThrows or 0)
				.. "\nLast notice: " .. FarmState.lastNotice
			pcall(function()
				paragraphs.FarmStatus.SetContent(text)
			end)
		end
		if paragraphs.NextGoal ~= nil then
			local money = tonumber(player:GetAttribute("Money")) or 0
			local strength = tonumber(player:GetAttribute("Strength")) or 0
			local bagLevel = tonumber(player:GetAttribute("BagLevel")) or 0
			local lines = {}
			table.insert(lines, "Money: " .. GameData.short(money))
			if bagLevel >= GameData.Bags.MAX then
				table.insert(lines, "Bag: MAX level reached")
			else
				local tier = GameData.Bags.TIERS[bagLevel + 1]
				table.insert(lines, "Bag: " .. tier.name .. " costs " .. GameData.short(tier.price) .. " (" .. GameData.short(math.max(0, tier.price - money)) .. " more)")
			end
			local nextStrengthValue, nextBiome = GameData.nextStrength(strength)
			if nextStrengthValue ~= nil then
				table.insert(lines, "Biome: " .. nextBiome.name .. " at " .. GameData.short(nextStrengthValue) .. " strength (" .. GameData.short(math.max(0, nextStrengthValue - strength)) .. " more)")
			else
				table.insert(lines, "Biome: MAX reached")
			end
			local currentFood = player:GetAttribute("Food")
			local foodEntry = GameData.FoodByKey[currentFood]
			if foodEntry ~= nil then
				table.insert(lines, "Food: " .. foodEntry.name .. " (" .. tostring(foodEntry.luck) .. "x luck)")
			else
				table.insert(lines, "Food: " .. tostring(currentFood))
			end
			for _, food in ipairs(GameData.Foods) do
				if GameData.Economy.owns(player, food.key) ~= true then
					table.insert(lines, "Next food: " .. food.name .. " costs " .. GameData.short(food.price))
					break
				end
			end
			pcall(function()
				paragraphs.NextGoal.SetContent(table.concat(lines, "\n"))
			end)
		end
		if paragraphs.ProgressStatus ~= nil then
			local tutorialValue = player:GetAttribute("Tutorial")
			local tutorialText = "Complete"
			if FarmState.tutorialPaused == true then
				tutorialText = "Paused"
			elseif type(tutorialValue) == "number" then
				local stepData = nil
				for _, step in ipairs(GameData.Tutorial.Steps) do
					if step.step == tutorialValue then
						stepData = step
					end
				end
				if stepData ~= nil then
					tutorialText = "Step " .. tostring(tutorialValue) .. "/6: " .. stepData.title
				else
					tutorialText = "Step " .. tostring(tutorialValue)
				end
			end
			local dailyText = "Waiting"
			if player:GetAttribute("DailyReady") == true then
				dailyText = "Ready to claim"
			end
			local playStart = player:GetAttribute("PlayStart")
			local claimed = 0
			local nextGiftText = "All claimed"
			if type(playStart) == "number" then
				local elapsed = Svc.Workspace:GetServerTimeNow() - playStart
				for index, gift in ipairs(GameData.Products.PLAY_GIFTS) do
					if player:GetAttribute("PlayGot_" .. tostring(index)) == true then
						claimed = claimed + 1
					elseif nextGiftText == "All claimed" then
						local remaining = gift.min * 60 - elapsed
						if remaining <= 0 then
							nextGiftText = gift.name .. " ready"
						else
							nextGiftText = gift.name .. " in " .. tostring(math.ceil(remaining / 60)) .. " min"
						end
					end
				end
			end
			local groupText = "Not checked"
			if FarmState.inGroup == true then
				groupText = "In group"
			elseif FarmState.inGroup == false then
				groupText = "Not in group"
			end
			local text = "Tutorial: " .. tutorialText
				.. "\nDaily reward: " .. dailyText
				.. "\nPlay gifts: " .. tostring(claimed) .. "/" .. tostring(#GameData.Products.PLAY_GIFTS) .. ", next: " .. nextGiftText
				.. "\nGroup: " .. groupText
			pcall(function()
				paragraphs.ProgressStatus.SetContent(text)
			end)
		end
		if paragraphs.AnimationStatus ~= nil then
			local activeSkips = "None"
			if FarmState.animSkip.Reveal == true then
				activeSkips = "Reveal"
			end
			local lastCategory = AnimSkip.lastCategory or "None"
			local text = "Active skips: " .. activeSkips
				.. "\nSkipped sequences: " .. tostring(AnimSkip.skippedCount or 0)
				.. "\nLast category: " .. lastCategory
			pcall(function()
				paragraphs.AnimationStatus.SetContent(text)
			end)
		end
		if paragraphs.FoodStatus ~= nil then
			local currentFood = player:GetAttribute("Food")
			local owned = 0
			local bestLuck = 1
			local bestName = "Carrot"
			for _, food in ipairs(GameData.Foods) do
				if GameData.Economy.owns(player, food.key) then
					owned = owned + 1
					if food.luck >= bestLuck then
						bestLuck = food.luck
						bestName = food.name
					end
				end
			end
			local foodEntry = GameData.FoodByKey[currentFood]
			local text = "Current food: " .. (foodEntry ~= nil and foodEntry.name or tostring(currentFood))
				.. "\nOwned foods: " .. tostring(owned)
				.. "\nBest owned: " .. bestName .. " (" .. tostring(bestLuck) .. "x luck)"
			pcall(function()
				paragraphs.FoodStatus.SetContent(text)
			end)
		end
		if paragraphs.EggStatus ~= nil then
			local plot = refreshPlot()
			local heroesCount = 0
			local slots = 10
			local eggsCount = 0
			if plot ~= nil then
				local heroesFolder = plot:FindFirstChild("Heroes")
				if heroesFolder ~= nil then
					heroesCount = #heroesFolder:GetChildren()
				end
				local eggsFolder = plot:FindFirstChild("Eggs")
				if eggsFolder ~= nil then
					eggsCount = #eggsFolder:GetChildren()
				end
				slots = tonumber(plot:GetAttribute("Slots")) or 10
			end
			local text = "Heroes placed: " .. tostring(heroesCount) .. " / " .. tostring(slots)
				.. "\nEggs hatching: " .. tostring(eggsCount) .. " (each hatches in " .. tostring(GameData.Products.HATCH_SECONDS) .. "s)"
			pcall(function()
				paragraphs.EggStatus.SetContent(text)
			end)
		end
	end)

	local buildSteps = {
		buildStatisticsTab,
		buildAutoFarmTab,
		buildProgressTab,
		buildShopTab,
		buildProgressSkipTab,
		buildAnimationsTab,
		buildTeleportTab,
		buildUtilsTab
	}
	for _, buildStep in ipairs(buildSteps) do
		local ok, err = pcall(buildStep)
		if ok ~= true then
			notify("Tab build error: " .. tostring(err), "tabbuild")
		end
	end

	Handle.Tab = Handle.Tabs[1]

	for _, object in ipairs(defaultOnToggles) do
		pcall(function()
			object:Set(true)
		end)
	end

	if tabApiLabel ~= nil then
		notify("Loaded with " .. tostring(#Handle.Tabs) .. " tabs. BulbGui tab call used: " .. tabApiLabel, "tabapi")
	else
		notify("No tabs could be created because the exact BulbGui tab creation call was not provided and no common signature matched.", "tabfail")
	end

	storeGuardCleanup()

	return Handle
end

return Framework