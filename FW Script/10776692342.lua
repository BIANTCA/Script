local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local CollectionService = game:GetService("CollectionService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local RunService = game:GetService("RunService")
	local LocalPlayer = Players.LocalPlayer

	local GameData = {
		Herd = {
			Odds = {30, 22, 16, 12, 8, 6},
			Rare = {{25, 50}, {28, 60}, {30, 65}, {35, 75}, {37, 90}, {40, 100}, {45, 120}, {50, 140}, {55, 160}, {60, 185}, {70, 215}, {75, 250}, {85, 285}, {90, 330}, {100, 380}, {115, 440}, {125, 500}, {135, 560}, {145, 620}},
			SlotPositions = {1, 2, 3, 4, 5, 6, 7, 8},
			Hype = {From = 500, Delay = 10},
			MysteryRarer = 1,
			SpeedJitter = {0.9, 1.1},
			MaxSpeed = 20,
			CalmSpeed = 7,
			SpawnGap = {3, 5},
			MaxPerLane = 4,
			Lanes = 3,
			WalkScale = 2.2,
			MinHeight = 4.4,
			MaxHeight = 30,
			LeftX = 37,
			CaveDepth = 15,
			ShotCooldown = 0.3,
			KillLock = 4,
			DevKillLock = 3,
			ShotReach = 8,
			ViewBehind = 120,
			ViewAhead = 450,
			MaxStagesDrawn = 6,
			ReachSettle = 0.5,
			LaneRare = {0.5, 1, 1.5},
			RareFrom = 5,
			KillLockTimes = {
				Titanic = {1.97, 3.75, 5.87, 7.85, 10.14, 12.33, 14.61, 16.9},
				Standard = {1.97, 3.75, 5.88, 7.89, 10.21, 12.45, 14.79},
			},
			RefusalReasons = {
				Wait = "Wait a moment!",
				Gone = "It got away!",
				Yours = "You already caught that one!",
				Event = "No catches during the event!",
				Line = "Step back on the line!",
				Tutorial = "Try another animal!",
				Loading = "Still loading, try again!",
				Far = "Far",
			},
		},
		Eggs = {
			MaxEquipped = 8,
			EquipPerFarmLevel = 2,
			AreaTag = "EggArea",
			PlaceReach = 26,
			TierOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Humanoid", "Secret", "Ancient", "Divine", "Ethereal", "Cosmic", "Eternal", "Infinite", "Mystery", "Scaled", "Event"},
			StageCash = {1, 6.4, 41, 260, 1700, 11000, 69000, 440000, 2800000, 18000000, 120000000, 740000000, 4800000000, 30000000000, 190000000000, 1200000000000, 8000000000000, 51000000000000, 330000000000000},
			Position = {1, 1.5, 2.5, 4, 6, 10, 15, 25},
			MysteryTimes = 5,
			ScaledCash = 10,
			SellSeconds = 60,
			BagHolds = 1000,
			PetSpeed = 6,
			Stud = {Drop = 0.6, Icon = 0.25},
			SizeCurveStandard = {At = 30, Shows = 20},
			SizeCurveTitanic = {At = 40, Shows = 20, Even = true},
		},
		Luck = {
			Power = 0.3,
			MutationPower = 0.07,
			Sizes = {{40, 15000, "Titanic"}, {30, 2900, "Colossal"}, {20, 950, "Gigantic"}, {10, 180, "Massive"}, {5, 35, "Huge"}, {3, 10, "Large"}, {2, 4, "Big"}},
			ColossalOddsWithoutTitanic = 2500,
			Mutations = {{"Rainbow", 40}, {"Ruby", 30}, {"Gold", 20}, {"Silver", 10}},
			AnnounceOdds = 25000,
			PopupOdds = 1000,
		},
		PetMutationMultipliers = {Silver = 1.5, Gold = 3, Ruby = 5, Rainbow = 10, Frost = 15},
		LuckySnipe = {
			Attribute = "LuckySnipes",
			OffAttribute = "LuckySnipeOff",
			Key = "Q",
			Bundles = {
				{Count = 1, Price = 14, Icon = "LuckIcon.png"},
				{Count = 3, Price = 39, Badge = "Good Value", Icon = "LuckPack3Icon.png"},
				{Count = 10, Price = 119, Badge = "Great Value", Icon = "LuckPack10Icon.png"},
				{Count = 25, Price = 269, Badge = "Most Value", Icon = "LuckPack25Icon.png"},
			},
			Mutations = {{"Rainbow", 40}, {"Ruby", 30}, {"Gold", 30}},
			SizesTitanic = {{40, 3}, {30, 12}, {20, 30}, {10, 45}, {5, 10}},
			SizesStandard = {{30, 15}, {20, 30}, {10, 45}, {5, 10}},
		},
		Products = {
			Ids = {Scaled1 = 3733476771, Scaled3 = 3733476787, Scaled10 = 3733476796, RainbowShop1 = 3733476808, RainbowShop3 = 3733476819, Money1 = 3733476831, Money2 = 3733476845, Money3 = 3733476862, Money4 = 3733476876, Scope1 = 3733476886, Scope2 = 3733476899, Scope3 = 3733476909, Dice_gold = 3733476917, Dice_rainbow = 3733476929, Dice_void = 3733476943, Dice_glitch = 3733476955, Lucky1 = 3733476969, Lucky3 = 3733476980, Lucky10 = 3733476995, Lucky25 = 3740376110, OfflineX2 = 3733477007, QuestReroll = 3736555832, QuestReset = 3736555856},
			Passes = {
				{Key = "Cash", Id = 2094273964, Gift = 3739639964},
				{Key = "Scope", Id = 2092929956, Gift = 3739639604},
			},
		},
		NewPlayerDeal = {
			Key = "Deal",
			SafeKey = "DealSafe",
			Ids = {Deal = 3740820638, DealSafe = 3740826858},
			Price = 49,
			Snipes = 5,
			EggKind = "RainbowShop",
			Days = 3,
			Attribute = "DealEnds",
			Parts = {{"Lucky3", 1}, {"Lucky1", 2}, {"RainbowShop1", 1}, {"Money2", 1}},
			SafeParts = {{"Money2", 1}, {"Scope3", 1}},
		},
		Farm = {
			Prices = {[2] = 20000, [3] = 40000000, [4] = 50000000000, [5] = 30000000000000, [6] = 1e16},
			EggMargin = 2,
			FrontGap = 7,
		},
		Scope = {
			DefaultZoom = 1,
			MinZoom = 1,
			MaxZoom = 82.6,
			PointsAttribute = "ScopePoints",
			UseAttribute = "ScopeUse",
			MoveStudsPerZoom = 20,
			ViewDistance = 100,
			MinFlight = 6,
			Ladder = {{0, 1}, {25, 2.2}, {750, 7}, {3000, 11.8}, {15000, 16.6}, {50000, 21.4}, {200000, 26.2}, {750000, 31}, {2500000, 35.8}, {10000000, 40.6}, {40000000, 45.4}, {200000000, 50.2}, {750000000, 55}, {3000000000, 59.8}, {15000000000, 64.6}, {75000000000, 69.4}, {300000000000, 74.2}, {750000000000, 77.8, true}, {2000000000000, 79}, {4000000000000, 82.6, true}},
			Barrier = {Width = 80, Height = 50, BackSeconds = 0.3, LabelText = "MAX RANGE"},
			Zone = {FadeIn = 0.12, Hold = 0.05, FadeOut = 0.2, PitchDegrees = -4, Height = 8},
		},
		Config = {
			Offline = {Rate = 0.0334, Hours = 24, MinSeconds = 60, DoublePrice = 39, DoubleMinutes = 20},
			Reconnect = {IdleSeconds = 1020},
			Event = {EventId = "5739601905276027498", Multiplier = 2, Minutes = 5, KillsBeforeAsk = 2, AfterRun = 5, MaxAsks = 2, RetryAfter = 43200},
			Favorite = {FirstStage = 3, SecondStage = 10, Gap = 3600, AfterCatch = 3},
			FreeChest = {CommunityId = 943135088, Multiplier = 2, Minutes = 10},
			TrainBoost = {Attribute = "TrainBoostUntil", Multiplier = 2},
			Camera = {FieldOfView = 70},
		},
		Quests = {Attribute = "DailyQuests", UnlockStage = 5, UnlockName = "Desert", ResetHour = 8, Slots = 3},
		AdminBoosts = {
			Attribute = "AdminBoosts",
			Multipliers = {"Luck", "Training", "Money", "Mystery", "AfkStation"},
			Mixes = {"Size", "Mutation"},
			Switches = {"Rare"},
			Kinds = {"Luck", "Training", "Money", "Mystery", "AfkStation", "Rare", "Size", "Mutation"},
			RareSpawns = 2,
		},
		Attributes = {
			Money = "Money", GunId = "GunId", OwnedGuns = "OwnedGuns", DevFreeGuns = "DevFreeGuns", ReachStage = "ReachStage", FarmLevel = "FarmLevel",
			HeldPet = "HeldPet", HeldEgg = "HeldEgg", ScopePoints = "ScopePoints", ScopeUse = "ScopeUse", AfkTraining = "AfkTraining",
			AfkBoostUntil = "AfkBoostUntil", AfkTargetLevel = "AfkTargetLevel", LuckySnipes = "LuckySnipes", LuckySnipeOff = "LuckySnipeOff",
			DailyQuests = "DailyQuests", DealEnds = "DealEnds", PassCash = "PassCash", PassScope = "PassScope", TrainBoostUntil = "TrainBoostUntil",
			DataLoaded = "DataLoaded", OnScopeLine = "OnScopeLine", ScopeFacing = "ScopeFacing", HerdId = "HerdId", StartZ = "StartZ", EndZ = "EndZ", StageName = "StageName",
		},
		Tags = {GunShopPad = "GunShopPad", EggArea = "EggArea", ScopeZone = "ScopeZone", ShotTarget = "ShotTarget", SellPad = "SellPad"},
		Paths = {
			Remotes = {"Remotes"},
			Shared = {"Shared"},
			AfkTargets = {"AfkTargets"},
			GunDisplay = {"GunDisplay"},
			GunShopPad = {"Spawn", "GunShop", "GunShopPad"},
			WorkspaceStages = "Stages",
			WorkspaceFarms = "Farms",
			WorkspaceHerdView = "HerdView",
			InventoryModule = {"PlayerScripts", "Client", "Inventory"},
			ScopeReachModule = {"Shared", "ScopeReach"},
			StagePattern = "^Stage(%d+)$",
		},
		Inferred = {
			HerdPoseMatchesModelPivot = true,
		},
		GunShop = {
			PadTag = "GunShopPad",
			StartGun = 1,
			ServerReach = 20,
			Guns = {
				[1] = {Id = 1, Name = "Sidekick", Rarity = "Common", Price = 0, Blurb = "Graphite compact with an orange line", Dice = "N", Order = 1},
				[2] = {Id = 2, Name = "Bandit Six", Rarity = "Common", Price = 30, Blurb = "Walnut-gripped six-shooter", Dice = "G", Order = 2},
				[3] = {Id = 3, Name = "Thumper", Rarity = "Common", Price = 2000, Blurb = "Over-under slug gun, gold scroll", Dice = "GN", Order = 3},
				[4] = {Id = 4, Name = "Prairie Lever", Rarity = "Common", Price = 25000, Blurb = "Brass lever-action with octagon barrel", Dice = "GG", Order = 4},
				[5] = {Id = 5, Name = "Talon", Rarity = "Uncommon", Price = 300000, Blurb = "Red-dot pistol with a ported comp", Dice = "GGN", Order = 5},
				[6] = {Id = 6, Name = "Bushwhacker", Rarity = "Uncommon", Price = 1500000, Blurb = "Camo bolt-action hunting rifle", Dice = "GGG", Order = 6},
				[7] = {Id = 7, Name = "Ridgeback", Rarity = "Uncommon", Price = 20000000, Blurb = "Tan carbine with a holo sight", Dice = "GGGN", Order = 7},
				[8] = {Id = 8, Name = "Longhorn", Rarity = "Uncommon", Price = 300000000, Blurb = "Two-tone marksman on a bipod", Dice = "GGGG", Order = 8},
				[9] = {Id = 9, Name = "Riptide", Rarity = "Rare", Price = 3000000000, Blurb = "Ocean marksman with a trident muzzle", Dice = "GGGGN", Order = 9},
				[10] = {Id = 10, Name = "Glacier", Rarity = "Rare", Price = 40000000000, Blurb = "Frost sniper growing ice crystals", Dice = "GGGGG", Order = 10},
				[11] = {Id = 11, Name = "Stormcaller", Rarity = "Rare", Price = 500000000000, Blurb = "Tesla-coil sniper that crackles", Dice = "GGGGGN", Order = 11},
				[12] = {Id = 12, Name = "Venomfang", Rarity = "Epic", Price = 6000000000000, Blurb = "Serpent sniper with a venom vial", Dice = "GGGGGG", Order = 12},
				[13] = {Id = 13, Name = "Hexblade", Rarity = "Epic", Price = 75000000000000, Blurb = "Arcane rifle with a rune-cut bayonet", Dice = "GGGGGGN", Order = 13},
				[14] = {Id = 14, Name = "Overdrive", Rarity = "Epic", Price = 750000000000000, Blurb = "Neon cyber sniper with a digital optic", Dice = "GGGGGGG", Order = 14},
				[15] = {Id = 15, Name = "Magma Core", Rarity = "Legendary", Price = 6000000000000000, Blurb = "Obsidian sniper with a molten heart", Dice = "GGGGGGGN", Order = 15},
				[16] = {Id = 16, Name = "Sunspear", Rarity = "Legendary", Price = 4e16, Blurb = "White-gold sniper tipped with a spear", Dice = "GGGGGGGG", Order = 16},
				[17] = {Id = 17, Name = "Phoenix", Rarity = "Legendary", Price = 3e17, Blurb = "Ember sniper with flame feathers", Dice = "RGGGGGGG", Order = 17},
				[18] = {Id = 18, Name = "Dragonbone", Rarity = "Mythic", Price = 1.5e18, Blurb = "Bone sniper with a dragon-skull muzzle", Dice = "RRGGGGGG", Order = 18},
				[19] = {Id = 19, Name = "Void Reaper", Rarity = "Mythic", Price = 6e18, Blurb = "Scythe sniper around a void orb", Dice = "RRRGGGGG", Order = 19},
				[20] = {Id = 20, Name = "Celestial Eclipse", Rarity = "Mythic", Price = 2e19, Blurb = "Galaxy sniper wearing a solar eclipse", Dice = "RRRRGGGG", Order = 20},
				[24] = {Id = 24, Name = "Abductor", Rarity = "Cosmic", Price = 3e20, Blurb = "Alien-head stock, flying-saucer body, UFO scope", Dice = "RRRRRGGG", Order = 21},
			},
		},
		AfkStation = {
			LevelAttribute = "AfkTargetLevel",
			PointsAttribute = "ScopePoints",
			ShotSeconds = 0.5,
			Boost = {Speed = 2, Seconds = 1.5, Cooldown = 2.5, Attribute = "AfkBoostUntil"},
			DevShotSeconds = {Min = 0.1, Max = 3, Step = 0.05},
			Levels = {
				[1] = {Name = "Wood", Points = 1, Price = 1},
				[2] = {Name = "Straw", Points = 2, Price = 1500},
				[3] = {Name = "Stone", Points = 5, Price = 5000},
				[4] = {Name = "Cactus", Points = 10, Price = 15000},
				[5] = {Name = "Knight", Points = 15, Price = 60000},
				[6] = {Name = "Pirate", Points = 25, Price = 250000},
				[7] = {Name = "Gold", Points = 50, Price = 1000000},
				[8] = {Name = "Candy", Points = 100, Price = 4000000},
				[9] = {Name = "Ice", Points = 150, Price = 15000000},
				[10] = {Name = "Coral", Points = 250, Price = 60000000},
				[11] = {Name = "Electric", Points = 500, Price = 250000000},
				[12] = {Name = "Tiki", Points = 1000, Price = 1000000000},
				[13] = {Name = "Obsidian", Points = 1500, Price = 4000000000},
				[14] = {Name = "Pumpkin", Points = 2500, Price = 15000000000},
				[15] = {Name = "Fire", Points = 5000, Price = 60000000000},
				[16] = {Name = "Samurai", Points = 10000, Price = 250000000000},
				[17] = {Name = "Robot", Points = 15000, Price = 1000000000000},
				[18] = {Name = "Crystal", Points = 25000, Price = 3000000000000},
				[19] = {Name = "Toxic", Points = 50000, Price = 10000000000000},
				[20] = {Name = "Space", Points = 100000, Price = 50000000000000},
				[21] = {Name = "Dragon", Points = 150000, Price = 200000000000000},
				[22] = {Name = "Diamond", Points = 250000, Price = 1000000000000000},
				[23] = {Name = "Storm", Points = 500000, Price = 4000000000000000},
				[24] = {Name = "Sun", Points = 1000000, Price = 1.5e16},
				[25] = {Name = "Moon", Points = 1500000, Price = 5e16},
				[26] = {Name = "Galaxy", Points = 2500000, Price = 2e17},
				[27] = {Name = "Black Hole", Points = 5000000, Price = 7.5e17},
				[28] = {Name = "Rainbow", Points = 10000000, Price = 2.5e18},
				[29] = {Name = "Angel", Points = 15000000, Price = 7.5e18},
				[30] = {Name = "Eclipse", Points = 25000000, Price = 2.5e19},
				[31] = {Name = "Supernova", Points = 50000000, Price = 1e20},
				[32] = {Name = "Void", Points = 100000000, Price = 4e20},
			},
		},
		CreatureIndex = {
			{"Chick", "Chick", "Farm", "Common", "biped"},
			{"Bunny", "Bunny", "Farm", "Common", "hopper"},
			{"Pig", "Pig", "Farm", "Common", "quadruped"},
			{"Sheep", "Sheep", "Farm", "Uncommon", "quadruped"},
			{"Horse", "Horse", "Farm", "Uncommon", "quadruped"},
			{"Cow", "Cow", "Farm", "Uncommon", "quadruped"},
			{"Scarecrow", "Scarecrow", "Farm", "Rare", "biped"},
			{"Bull", "Bull", "Farm", "Rare", "quadruped"},
			{"PumpkinPig", "Pumpkin Pig", "Hidden", "Mystery", "quadruped"},
			{"ZombieCow", "Zombie Cow", "Farm", "Mystery", "quadruped"},
			{"MushroomMan", "Mushroom Man", "Forest", "Common", "biped"},
			{"Fox", "Fox", "Forest", "Common", "quadruped"},
			{"Owl", "Owl", "Forest", "Uncommon", "flyer"},
			{"Deer", "Deer", "Forest", "Uncommon", "quadruped"},
			{"Boar", "Boar", "Forest", "Uncommon", "quadruped"},
			{"Bear", "Bear", "Forest", "Rare", "quadruped"},
			{"Moose", "Moose", "Forest", "Rare", "quadruped"},
			{"ForestStag", "Forest Stag", "Forest", "Epic", "quadruped"},
			{"BeehiveBear", "Beehive Bear", "Hidden", "Mystery", "biped"},
			{"WizardOwl", "Wizard Owl", "Forest", "Mystery", "flyer"},
			{"Meerkat", "Meerkat", "Savanna", "Common", "biped"},
			{"Zebra", "Zebra", "Savanna", "Uncommon", "quadruped"},
			{"Hyena", "Hyena", "Savanna", "Uncommon", "quadruped"},
			{"Rhino", "Rhino", "Savanna", "Uncommon", "quadruped"},
			{"RhinoGuard", "Rhino Guard", "Savanna", "Rare", "biped"},
			{"Giraffe", "Giraffe", "Savanna", "Rare", "quadruped"},
			{"Lion", "Lion", "Savanna", "Epic", "quadruped"},
			{"Elephant", "Elephant", "Savanna", "Epic", "quadruped"},
			{"OstrichRider", "Ostrich Rider", "Savanna", "Mystery", "biped"},
			{"Shaman", "Shaman", "Hidden", "Mystery", "biped"},
			{"Monkey", "Monkey", "Jungle", "Uncommon", "biped"},
			{"Sloth", "Sloth", "Jungle", "Uncommon", "biped"},
			{"Tapir", "Tapir", "Jungle", "Uncommon", "quadruped"},
			{"TikiMan", "Tiki Man", "Jungle", "Rare", "biped"},
			{"Jaguar", "Jaguar", "Jungle", "Rare", "quadruped"},
			{"Gorilla", "Gorilla", "Jungle", "Epic", "quadruped"},
			{"PeacockEmperor", "Peacock Emperor", "Jungle", "Epic", "biped"},
			{"FeatheredSerpent", "Feathered Serpent", "Jungle", "Legendary", "serpent"},
			{"Flytrap", "Flytrap", "Jungle", "Mystery", "biped"},
			{"SkeletonExplorer", "Skeleton Explorer", "Hidden", "Mystery", "biped"},
			{"Fennec", "Fennec", "Desert", "Uncommon", "quadruped"},
			{"Vulture", "Vulture", "Desert", "Uncommon", "flyer"},
			{"Mummy", "Mummy", "Desert", "Rare", "biped"},
			{"Cobra", "Cobra", "Desert", "Rare", "serpent"},
			{"MummyCroc", "Mummy Croc", "Desert", "Epic", "quadruped"},
			{"Sandworm", "Sandworm", "Desert", "Epic", "serpent"},
			{"ScorpionKing", "Scorpion King", "Desert", "Legendary", "quadruped"},
			{"Anubis", "Anubis", "Desert", "Legendary", "biped"},
			{"Genie", "Genie", "Desert", "Mystery", "flyer"},
			{"Sphinx", "Sphinx", "Hidden", "Mystery", "quadruped"},
			{"Walrus", "Walrus", "Snow", "Uncommon", "swimmer"},
			{"Snowman", "Snowman", "Snow", "Rare", "hopper"},
			{"PolarBear", "Polar Bear", "Snow", "Rare", "quadruped"},
			{"Mammoth", "Mammoth", "Snow", "Epic", "quadruped"},
			{"Sabertooth", "Sabertooth", "Snow", "Epic", "quadruped"},
			{"Wendigo", "Wendigo", "Snow", "Legendary", "biped"},
			{"GlacierBear", "Glacier Bear", "Snow", "Legendary", "quadruped"},
			{"Yeti", "Yeti", "Snow", "Mythic", "biped"},
			{"Viking", "Viking", "Snow", "Mystery", "biped"},
			{"IceGolem", "Ice Golem", "Hidden", "Mystery", "biped"},
			{"Troll", "Troll", "Swamp", "Rare", "biped"},
			{"Anaconda", "Anaconda", "Swamp", "Rare", "serpent"},
			{"Crocodile", "Crocodile", "Swamp", "Epic", "quadruped"},
			{"PlagueDoctor", "Plague Doctor", "Swamp", "Epic", "biped"},
			{"Witch", "Witch", "Swamp", "Legendary", "flyer"},
			{"SwampThing", "Swamp Thing", "Swamp", "Legendary", "biped"},
			{"Basilisk", "Basilisk", "Swamp", "Mythic", "serpent"},
			{"BoneCentipede", "Bone Centipede", "Swamp", "Mythic", "serpent"},
			{"FrogPrince", "Frog Prince", "Swamp", "Mystery", "hopper"},
			{"Medusa", "Medusa", "Hidden", "Mystery", "serpent"},
			{"Dolphin", "Dolphin", "Ocean", "Rare", "swimmer"},
			{"Orca", "Orca", "Ocean", "Epic", "swimmer"},
			{"Whale", "Whale", "Ocean", "Epic", "swimmer"},
			{"CoralWhale", "Coral Whale", "Ocean", "Legendary", "swimmer"},
			{"SeaSerpent", "Sea Serpent", "Ocean", "Legendary", "serpent"},
			{"StarJelly", "Star Jelly", "Ocean", "Mythic", "flyer"},
			{"GhostPirate", "Ghost Pirate", "Ocean", "Mythic", "biped"},
			{"WorldSerpent", "World Serpent", "Ocean", "Secret", "serpent"},
			{"PirateCrab", "Pirate Crab", "Hidden", "Mystery", "quadruped"},
			{"Mermaid", "Mermaid", "Ocean", "Mystery", "swimmer"},
			{"Pufferfish", "Pufferfish", "Deep Sea", "Epic", "swimmer"},
			{"Anglerfish", "Anglerfish", "Deep Sea", "Epic", "swimmer"},
			{"Shark", "Shark", "Deep Sea", "Legendary", "swimmer"},
			{"Narwhal", "Narwhal", "Deep Sea", "Legendary", "swimmer"},
			{"SeaKing", "Sea King", "Deep Sea", "Mythic", "biped"},
			{"VoidAngler", "Void Angler", "Deep Sea", "Mythic", "swimmer"},
			{"Kraken", "Kraken", "Deep Sea", "Secret", "swimmer"},
			{"Leviathan", "Leviathan", "Deep Sea", "Secret", "serpent"},
			{"DiverSquid", "Diver Squid", "Deep Sea", "Mystery", "swimmer"},
			{"SkeletonShark", "Skeleton Shark", "Hidden", "Mystery", "swimmer"},
			{"Raptor", "Raptor", "Dino", "Epic", "biped"},
			{"Triceratops", "Triceratops", "Dino", "Legendary", "quadruped"},
			{"Stegosaurus", "Stegosaurus", "Dino", "Legendary", "quadruped"},
			{"StegoFortress", "Stego Fortress", "Dino", "Mythic", "quadruped"},
			{"BoneChief", "Bone Chief", "Dino", "Mythic", "biped"},
			{"Pterodactyl", "Pterodactyl", "Dino", "Secret", "flyer"},
			{"TRex", "T-Rex", "Dino", "Secret", "biped"},
			{"Brachiosaurus", "Brachiosaurus", "Dino", "Ancient", "quadruped"},
			{"FossilRex", "Fossil Rex", "Dino", "Mystery", "biped"},
			{"Caveman", "Caveman", "Hidden", "Mystery", "biped"},
			{"JackInTheBox", "Jack-in-the-Box", "Circus", "Legendary", "hopper"},
			{"CircusSeal", "Circus Seal", "Circus", "Legendary", "swimmer"},
			{"BoxerKangaroo", "Boxer Kangaroo", "Circus", "Mythic", "hopper"},
			{"JesterMonkey", "Jester Monkey", "Circus", "Mythic", "biped"},
			{"StrongmanGorilla", "Strongman Gorilla", "Circus", "Secret", "biped"},
			{"ClownLion", "Clown Lion", "Circus", "Secret", "quadruped"},
			{"PuppetMaster", "Puppet Master", "Circus", "Ancient", "biped"},
			{"BalloonHydra", "Balloon Hydra", "Circus", "Ancient", "quadruped"},
			{"CannonElephant", "Cannon Elephant", "Circus", "Mystery", "quadruped"},
			{"FortuneTeller", "Fortune Teller", "Hidden", "Mystery", "biped"},
			{"SkeletonHorse", "Skeleton Horse", "Spooky", "Legendary", "quadruped"},
			{"Werewolf", "Werewolf", "Spooky", "Mythic", "biped"},
			{"SkeletonKing", "Skeleton King", "Spooky", "Mythic", "biped"},
			{"HeadlessHorseman", "Headless Horseman", "Spooky", "Secret", "quadruped"},
			{"SpiderQueen", "Spider Queen", "Spooky", "Secret", "quadruped"},
			{"BoneDragon", "Bone Dragon", "Spooky", "Ancient", "biped"},
			{"ShadowRaven", "Shadow Raven", "Hidden", "Ancient", "biped"},
			{"Vampire", "Vampire", "Spooky", "Divine", "biped"},
			{"Nightmare", "Nightmare", "Spooky", "Divine", "quadruped"},
			{"Reaper", "Reaper", "Spooky", "Mystery", "flyer"},
			{"LavaBull", "Lava Bull", "Volcano", "Mythic", "quadruped"},
			{"VolcanoTurtle", "Volcano Turtle", "Volcano", "Mythic", "quadruped"},
			{"LavaTitan", "Lava Titan", "Volcano", "Secret", "biped"},
			{"FireDemon", "Fire Demon", "Volcano", "Secret", "biped"},
			{"DemonBull", "Demon Bull", "Volcano", "Ancient", "quadruped"},
			{"Hellhound", "Hellhound", "Volcano", "Ancient", "quadruped"},
			{"MagmaDragon", "Magma Dragon", "Volcano", "Divine", "quadruped"},
			{"DemonKing", "Demon King", "Volcano", "Divine", "biped"},
			{"Phoenix", "Phoenix", "Volcano", "Mystery", "flyer"},
			{"ObsidianGolem", "Obsidian Golem", "Hidden", "Mystery", "biped"},
			{"MountainRam", "Mountain Ram", "Sakura", "Mythic", "quadruped"},
			{"PaperTiger", "Paper Tiger", "Sakura", "Secret", "quadruped"},
			{"Samurai", "Samurai", "Sakura", "Secret", "biped"},
			{"LuckyCat", "Lucky Cat", "Sakura", "Ancient", "hopper"},
			{"HoardDragon", "Hoard Dragon", "Sakura", "Ancient", "quadruped"},
			{"Kirin", "Kirin", "Sakura", "Divine", "quadruped"},
			{"Kitsune", "Kitsune", "Sakura", "Divine", "quadruped"},
			{"CloudDragon", "Cloud Dragon", "Sakura", "Ethereal", "quadruped"},
			{"Oni", "Oni", "Sakura", "Mystery", "biped"},
			{"Ninja", "Ninja", "Hidden", "Mystery", "biped"},
			{"DrillMole", "Drill Mole", "Robot City", "Secret", "biped"},
			{"UfoCow", "UFO Cow", "Robot City", "Secret", "flyer"},
			{"SawMantis", "Saw Mantis", "Robot City", "Ancient", "quadruped"},
			{"RocketRhino", "Rocket Rhino", "Robot City", "Ancient", "quadruped"},
			{"MechaGorilla", "Mecha Gorilla", "Robot City", "Divine", "biped"},
			{"MechaRex", "Mecha Rex", "Robot City", "Divine", "biped"},
			{"ClockworkOwl", "Clockwork Owl", "Robot City", "Ethereal", "hopper"},
			{"LaserShark", "Laser Shark", "Robot City", "Ethereal", "swimmer"},
			{"ClockworkDragon", "Clockwork Dragon", "Hidden", "Mystery", "quadruped"},
			{"HologramDragon", "Hologram Dragon", "Robot City", "Mystery", "quadruped"},
			{"WarBoar", "War Boar", "Kingdom", "Secret", "quadruped"},
			{"Fenrir", "Fenrir", "Kingdom", "Ancient", "quadruped"},
			{"Unicorn", "Unicorn", "Kingdom", "Ancient", "quadruped"},
			{"Wyvern", "Wyvern", "Kingdom", "Divine", "flyer"},
			{"Dragon", "Dragon", "Kingdom", "Divine", "quadruped"},
			{"ChickEmperor", "Chick Emperor", "Kingdom", "Ethereal", "biped"},
			{"DragonKnight", "Dragon Knight", "Kingdom", "Ethereal", "biped"},
			{"ShadowDragon", "Shadow Dragon", "Kingdom", "Cosmic", "biped"},
			{"Wizard", "Wizard", "Hidden", "Mystery", "biped"},
			{"Gargoyle", "Gargoyle", "Kingdom", "Mystery", "flyer"},
			{"Centaur", "Centaur", "Myth", "Ancient", "quadruped"},
			{"Griffin", "Griffin", "Myth", "Ancient", "quadruped"},
			{"Minotaur", "Minotaur", "Myth", "Divine", "biped"},
			{"Cerberus", "Cerberus", "Myth", "Divine", "quadruped"},
			{"Hydra", "Hydra", "Myth", "Ethereal", "quadruped"},
			{"Pegasus", "Pegasus", "Myth", "Ethereal", "quadruped"},
			{"ThreeHeadedDragon", "Three-Headed Dragon", "Myth", "Cosmic", "quadruped"},
			{"ThunderDragon", "Thunder Dragon", "Myth", "Cosmic", "quadruped"},
			{"SixWingAngel", "Six-Wing Angel", "Myth", "Mystery", "flyer"},
			{"Atlas", "Atlas", "Hidden", "Mystery", "biped"},
			{"FloatBeast", "Float Beast", "Alien Planet", "Ancient", "flyer"},
			{"AlienHound", "Alien Hound", "Alien Planet", "Divine", "quadruped"},
			{"HammerRaptor", "Hammer Raptor", "Alien Planet", "Divine", "biped"},
			{"SixArmApe", "Six-Arm Ape", "Alien Planet", "Ethereal", "biped"},
			{"NebulaRay", "Nebula Ray", "Alien Planet", "Ethereal", "flyer"},
			{"AcidRex", "Acid Rex", "Alien Planet", "Cosmic", "biped"},
			{"PlasmaDragon", "Plasma Dragon", "Alien Planet", "Cosmic", "quadruped"},
			{"AntennaElk", "Antenna Elk", "Alien Planet", "Eternal", "quadruped"},
			{"CometDragon", "Comet Dragon", "Alien Planet", "Mystery", "flyer"},
			{"PenguinKnight", "Penguin Knight", "Subzero", "Divine", "skinned"},
			{"FrostBat", "Frost Bat", "Subzero", "Divine", "skinned"},
			{"IcebergCrab", "Iceberg Crab", "Subzero", "Ethereal", "skinned"},
			{"Owlbear", "Owlbear", "Subzero", "Ethereal", "skinned"},
			{"GlacierRhino", "Glacier Rhino", "Subzero", "Ethereal", "skinned"},
			{"GlacierBehemoth", "Glacier Behemoth", "Subzero", "Cosmic", "skinned"},
			{"FrostWolf", "Frost Wolf", "Subzero", "Cosmic", "skinned"},
			{"FrostStallion", "Frost Stallion", "Subzero", "Cosmic", "skinned"},
			{"CrystalScorpion", "Crystal Scorpion", "Subzero", "Eternal", "skinned"},
			{"BlizzardDragon", "Blizzard Dragon", "Subzero", "Eternal", "skinned"},
			{"IceWyrm", "Ice Wyrm", "Subzero", "Infinite", "skinned"},
			{"IceShark", "Ice Shark", "Subzero", "Infinite", "skinned"},
			{"FrostGiantKing", "Frost Giant King", "Subzero", "Mystery", "skinned"},
			{"TripodWalker", "Tripod Walker", "Hidden", "Ancient", "quadruped"},
			{"AlienOverlord", "Alien Overlord", "Hidden", "Divine", "flyer"},
			{"MoonMoth", "Moon Moth", "Hidden", "Divine", "flyer"},
			{"BrainSquid", "Brain Squid", "Hidden", "Ethereal", "flyer"},
			{"AlienQueen", "Alien Queen", "Hidden", "Ethereal", "biped"},
			{"EyePlanet", "Eye Planet", "Hidden", "Cosmic", "flyer"},
			{"StarKraken", "Star Kraken", "Hidden", "Cosmic", "flyer"},
			{"MirrorBeast", "Mirror Beast", "Hidden", "Eternal", "quadruped"},
			{"CrystalGiant", "Crystal Giant", "Hidden", "Mystery", "flyer"},
			{"Mimic", "Mimic", "Hidden", "Mystery", "hopper"},
			{"BlackHoleSnake", "Black Hole Snake", "Space", "Ethereal", "serpent"},
			{"SpaceWhale", "Space Whale", "Space", "Ethereal", "swimmer"},
			{"SunDragon", "Sun Dragon", "Space", "Cosmic", "biped"},
			{"VoidLeviathan", "Void Leviathan", "Space", "Cosmic", "serpent"},
			{"InfinitySerpent", "Infinity Serpent", "Space", "Eternal", "serpent"},
			{"EclipseLord", "Eclipse Lord", "Space", "Eternal", "biped"},
			{"GalaxyDragon", "Galaxy Dragon", "Space", "Mystery", "quadruped"},
			{"TimeKeeper", "Time Keeper", "Space", "Mystery", "biped"},
			{"Gecko", "Gecko", "Scaled", "Scaled", "quadruped"},
			{"Pangolin", "Pangolin", "Scaled", "Scaled", "quadruped"},
			{"FrilledLizard", "Frilled Lizard", "Scaled", "Scaled", "biped"},
			{"Ankylosaurus", "Ankylosaurus", "Scaled", "Scaled", "quadruped"},
			{"EmberPhoenix", "Ember Phoenix", "Scaled", "Scaled", "flyer"},
			{"JadeDragon", "Jade Dragon", "Scaled", "Scaled", "quadruped"},
			{"GummyBear", "Gummy Bear", "Candy", "Legendary", "biped"},
			{"GingerbreadHorse", "Gingerbread Horse", "Candy", "Legendary", "quadruped"},
			{"DonutSnake", "Donut Snake", "Candy", "Mythic", "serpent"},
			{"IceCreamYak", "Ice Cream Yak", "Candy", "Mythic", "quadruped"},
			{"CakeHippo", "Cake Hippo", "Candy", "Secret", "quadruped"},
			{"CandyKing", "Candy King", "Candy", "Secret", "biped"},
			{"CarouselBeast", "Carousel Beast", "Candy", "Ancient", "quadruped"},
			{"GumballMachine", "Gumball Machine", "Candy", "Mystery", "biped"},
			{"JellyDragon", "Jelly Dragon", "Candy", "Mystery", "quadruped"},
			{"PatchworkBear", "Patchwork Bear", "Hidden", "Divine", "biped"},
			{"WarHorse", "War Horse", "Hidden", "Secret", "quadruped"},
			{"FrostDragon", "Frost Dragon", "Hidden", "Secret", "quadruped"},
			{"Manticore", "Manticore", "Hidden", "Rare", "quadruped"},
			{"BizarreMan", "Bizarre Man", "Hidden", "Mythic", "biped"},
			{"TornadoTitan", "Tornado Titan", "Hidden", "Mythic", "flyer"},
			{"ThunderGod", "Thunder God", "Hidden", "Epic", "flyer"},
			{"StormDragon", "Storm Dragon", "Hidden", "Epic", "biped"},
			{"WingedBull", "Winged Bull", "Hidden", "Legendary", "quadruped"},
			{"Sleipnir", "Sleipnir", "Hidden", "Legendary", "quadruped"},
			{"WarMech", "War Mech", "Hidden", "Legendary", "biped"},
			{"SpiderTank", "Spider Tank", "Hidden", "Mystery", "quadruped"},
			{"MoonWolf", "Moon Wolf", "Hidden", "Common", "quadruped"},
			{"SunLion", "Sun Lion", "Hidden", "Common", "quadruped"},
			{"MoonRabbit", "Moon Rabbit", "Hidden", "Uncommon", "biped"},
			{"ConstellationBeast", "Constellation Beast", "Hidden", "Uncommon", "quadruped"},
			{"MoonBreaker", "Moon Breaker", "Hidden", "Rare", "biped"},
			{"VoidDragon", "Void Dragon", "Hidden", "Epic", "biped"},
			{"BlackHoleBeast", "Black Hole Beast", "Hidden", "Legendary", "quadruped"},
			{"ElderDragon", "Elder Dragon", "Hidden", "Legendary", "quadruped"},
			{"CreationStag", "Creation Stag", "Hidden", "Secret", "quadruped"},
			{"DragonEmperor", "Dragon Emperor", "Hidden", "Secret", "quadruped"},
			{"UniverseHolder", "Universe Holder", "Hidden", "Secret", "flyer"},
			{"CrimsonDragon", "Crimson Dragon", "Event", "Event", "biped"},
			{"FrostGolem", "Frost Golem", "Event", "Event", "skinned", "SnowGlobeOn"},
			{"BlizzardYeti", "Blizzard Yeti", "Event", "Event", "skinned", "FrostWeatherOn"},
		},
	}

	GameData.Creatures = {}
	for _, row in ipairs(GameData.CreatureIndex) do
		GameData.Creatures[row[1]] = {shown = row[2], stage = row[3], tier = row[4], rig = row[5], on = row[6]}
	end

	local RarityOrder = GameData.Eggs.TierOrder
	GameData.RarityOrder = RarityOrder
	GameData.TierRank = {}
	for rank, tier in ipairs(RarityOrder) do
		GameData.TierRank[tier] = rank
	end

	GameData.Stages = {}
	for _, step in ipairs(GameData.Scope.Ladder) do
		if not step[3] then
			table.insert(GameData.Stages, {Order = #GameData.Stages + 1, ScopePoints = step[1], Zoom = step[2]})
		end
	end

	GameData.GunOrder = {}
	for _, gun in pairs(GameData.GunShop.Guns) do
		table.insert(GameData.GunOrder, gun)
	end
	table.sort(GameData.GunOrder, function(a, b)
		return a.Order < b.Order
	end)

	GameData.PriorityChain = {"AutoShoot", "AutoEquipPets", "AutoBuyGun", "AutoEquipGun", "AutoAfkUpgrade"}

	GameData.Formulas = {
		penHolds = function(farmLevel)
			return GameData.Eggs.MaxEquipped + GameData.Eggs.EquipPerFarmLevel * (farmLevel - 1)
		end,
		sellPrice = function(cash)
			return math.max(1, math.round(cash * GameData.Eggs.SellSeconds))
		end,
		stageCash = function(stage)
			local cash = GameData.Eggs.StageCash
			if cash[stage] then
				return cash[stage]
			end
			local last = #cash
			return cash[last] * (cash[last] / cash[last - 1]) ^ (stage - last)
		end,
		slotValue = function(place, count)
			local positions = GameData.Eggs.Position
			local index = (place - 1) * (#positions - 1) / math.max(count - 1, 1) + 1
			return positions[math.round(index)]
		end,
		ownedGuns = function(text)
			local owned = {[GameData.GunShop.StartGun] = true}
			for number in string.gmatch(tostring(text or ""), "%d+") do
				owned[tonumber(number)] = true
			end
			return owned
		end,
		reachedStage = function(points)
			local reached = 1
			for index, stage in ipairs(GameData.Stages) do
				if stage.ScopePoints <= points then
					reached = index
				end
			end
			return reached
		end,
		herdPosition = function(entry, now)
			local herd = GameData.Herd
			local total = 2 * herd.LeftX + 2 * herd.CaveDepth
			local travelled = entry.Speed * math.max(0, now - entry.T0)
			if travelled >= total then
				return nil
			end
			local clamped = math.clamp(travelled, 0, total)
			local fraction = math.clamp((clamped - herd.CaveDepth) / (2 * herd.LeftX), 0, 1)
			local z = entry.Z + math.sin(fraction * math.pi) * entry.Amp * math.sin(fraction * entry.Waves * 2 * math.pi + entry.Phase)
			local x = (herd.LeftX + herd.CaveDepth) * entry.Dir * (1 - clamped * 2 / total)
			return Vector3.new(x, entry.Y, z)
		end,
	}

	local RemoteSchema = {
		HerdSpawn = {path = {"Remotes", "HerdSpawn"}, kind = "RemoteEvent", params = {{name = "entry", type = "table"}}, minInterval = 0.1, status = "verified"},
		HerdWatch = {path = {"Remotes", "HerdWatch"}, kind = "RemoteEvent", params = {{name = "stages", type = "table"}}, minInterval = 0.1, status = "verified"},
		HerdShoot = {path = {"Remotes", "HerdShoot"}, kind = "RemoteEvent", params = {{name = "herdId", type = "number"}, {name = "luckySnipe", type = "boolean"}}, minInterval = 0.35, status = "verified"},
		ShotFx = {path = {"Remotes", "ShotFx"}, kind = "RemoteEvent", params = {{name = "hitPosition", type = "Vector3"}}, minInterval = 0.35, status = "verified"},
		HerdKill = {path = {"Remotes", "HerdKill"}, kind = "RemoteEvent", params = {{name = "herdId", type = "number"}}, minInterval = 0.1, status = "verified"},
		HerdRefused = {path = {"Remotes", "HerdRefused"}, kind = "RemoteEvent", params = {{name = "herdId", type = "number"}, {name = "reason", type = "string"}}, minInterval = 0.1, status = "verified"},
		HerdList = {path = {"Remotes", "HerdList"}, kind = "RemoteFunction", params = {{name = "stage", type = "number"}}, minInterval = 1, status = "verified"},
		EggAction = {path = {"Remotes", "EggAction"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"EquipBest", "Sell", "SellAll", "HoldPet", "PlacePet"}}, {name = "argument", type = "number|Vector3|nil"}}, minInterval = 0.3, status = "partially verified"},
		GunShopBuy = {path = {"Remotes", "GunShopBuy"}, kind = "RemoteEvent", params = {{name = "gunId", type = "number"}}, minInterval = 0.5, status = "verified"},
		GunShopEquip = {path = {"Remotes", "GunShopEquip"}, kind = "RemoteEvent", params = {{name = "gunId", type = "number"}}, minInterval = 0.5, status = "partially verified"},
		AfkUpgrade = {path = {"Remotes", "AfkUpgrade"}, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "partially verified"},
		AfkBoost = {path = {"Remotes", "AfkBoost"}, kind = "RemoteEvent", params = {}, minInterval = 2.5, status = "partially verified"},
		AfkLeave = {path = {"Remotes", "AfkLeave"}, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified"},
		LuckySnipeSwitch = {path = {"Remotes", "LuckySnipeSwitch"}, kind = "RemoteEvent", params = {{name = "enabled", type = "boolean"}}, minInterval = 0.5, status = "verified"},
		RedeemCode = {path = {"Remotes", "RedeemCode"}, kind = "RemoteFunction", params = {{name = "code", type = "string"}}, minInterval = 1, status = "partially verified"},
		PlacePetAuto = {path = {"Remotes", "EggAction"}, kind = "RemoteEvent", params = {{name = "position", type = "Vector3"}}, minInterval = 0.6, status = "unverified"},
	}

	local connections = {}
	local statConnections = {}
	local generation = {}
	local toggles = {}
	local notified = {}
	local remotes = {}
	local lastFire = {}
	local herds = {}
	local recentlyShot = {}
	local targets = {}
	local unloaded = false
	local statsDirty = true
	local lastPurchase = 0
	local lastInvalidClick = 0
	local currentLeaderstats = nil
	local idleConn = nil
	local inventoryModule = nil
	local scopeReach = nil
	local scopeClient = nil
	local aimTarget = nil
	local aimExpiry = 0
	local stageRoster = {}
	local lastPadAttempt = 0
	local buyingActive = false
	local sellingActive = false
	local shootOrigin = nil
	local lastEquipBest = 0
	local marker = nil
	local activeTween = nil

	local state = {
		movementMethod = "Teleport",
		tweenSpeed = 60,
		arrivalDistance = 4,
		moveTimeout = 8,
		usePathfinding = false,
		showMarker = true,
		clickDestination = false,
		selectedTarget = nil,
		minRarityShoot = RarityOrder[1],
		minRaritySell = RarityOrder[1],
		sellThreshold = 20,
		targetPriority = "Best Value",
		aimCamera = true,
		autoFire = true,
		autoPad = true,
		shotDelay = 0.4,
		equipDelay = 6,
		sellDelay = 3,
		buyDelay = 2,
		afkDelay = 3,
		walkSpeed = 16,
	}

	local function track(connection)
		table.insert(connections, connection)
		return connection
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
			return false, nil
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
		if not humanoid or not rootPart or humanoid.Health <= 0 then
			return nil
		end
		return character, humanoid, rootPart
	end

	local function notifyOnce(key, title, content)
		if notified[key] then
			return
		end
		notified[key] = true
		Gui:Notify({Title = title, Content = content, Duration = 3})
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				pcall(fn)
				local wait = intervalFn()
				if type(wait) ~= "number" then
					wait = 1
				end
				task.wait(math.max(wait, 0.05))
			end
		end)
	end

	local function jitter()
		return math.random() * 0.05
	end

	local function rateInterval(remoteName, sliderValue)
		local schema = RemoteSchema[remoteName]
		local floor = schema and schema.minInterval or 0.1
		return math.max(sliderValue, floor) + jitter()
	end

	local function send(name, ...)
		local schema = RemoteSchema[name]
		if not schema or schema.status == "unverified" then
			notifyOnce("unverified_" .. tostring(name), "Unverified", "Unverified: needs more data")
			return false
		end
		local remote = remotes[name]
		if not remote then
			notifyOnce("missing_" .. name, "Missing Remote", name .. " was not found")
			return false
		end
		local now = os.clock()
		if now - (lastFire[name] or 0) < schema.minInterval then
			return false
		end
		lastFire[name] = now
		local ok, result = fire(remote, ...)
		if not ok then
			return false
		end
		return true, result
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value then
			return "NaN"
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local sign = value < 0 and "-" or ""
		local absolute = math.abs(value)
		if absolute < 1000 and absolute ~= math.floor(absolute) then
			return sign .. tostring(math.floor(absolute * 100 + 0.5) / 100)
		end
		local digits = tostring(math.floor(absolute + 0.5))
		local reversed = digits:reverse():gsub("(%d%d%d)", "%1,")
		local formatted = reversed:reverse()
		if formatted:sub(1, 1) == "," then
			formatted = formatted:sub(2)
		end
		return sign .. formatted
	end

	local function money()
		local value = LocalPlayer:GetAttribute(GameData.Attributes.Money)
		return type(value) == "number" and value or 0
	end

	local function positionOf(instance)
		if typeof(instance) ~= "Instance" then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position
		end
		return nil
	end

	local function getInventoryState()
		if not inventoryModule then
			local moduleScript = resolve(LocalPlayer, table.unpack(GameData.Paths.InventoryModule))
			if moduleScript and moduleScript:IsA("ModuleScript") then
				local ok, result = pcall(require, moduleScript)
				if ok and type(result) == "table" then
					inventoryModule = result
				end
			end
		end
		local inventoryState = inventoryModule and inventoryModule.state
		if type(inventoryState) == "table" and type(inventoryState.Pets) == "table" then
			return inventoryState
		end
		return nil
	end

	local remotesFolder = ReplicatedStorage:WaitForChild(GameData.Paths.Remotes[1], 10)
	local foundCount = 0
	local missingNames = {}
	for name, schema in pairs(RemoteSchema) do
		if schema.status ~= "unverified" then
			local remote = remotesFolder and remotesFolder:FindFirstChild(schema.path[2])
			if remote then
				remotes[name] = remote
				foundCount = foundCount + 1
			else
				table.insert(missingNames, name)
			end
		end
	end
	table.sort(missingNames)

	do
		local scopeModule = resolve(ReplicatedStorage, table.unpack(GameData.Paths.ScopeReachModule))
		if scopeModule then
			local ok, result = pcall(require, scopeModule)
			if ok and type(result) == "table" and type(result.canShoot) == "function" then
				scopeReach = result
			end
		end
	end

	do
		local scopeClientModule = resolve(LocalPlayer, "PlayerScripts", "Client", "Scope")
		if scopeClientModule and scopeClientModule:IsA("ModuleScript") then
			local ok, result = pcall(require, scopeClientModule)
			if ok and type(result) == "table" and type(result.isActive) == "function" then
				scopeClient = result
			end
		end
	end

	local function scopeIsActive()
		if not scopeClient then
			return false
		end
		local ok, result = pcall(scopeClient.isActive)
		return ok and result == true
	end

	local function releaseMovement()
		if activeTween then
			activeTween:Cancel()
			activeTween:Destroy()
			activeTween = nil
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			humanoid:MoveTo(rootPart.Position)
		end
	end

	local function setMarker(position)
		if not position or not state.showMarker then
			if marker then
				marker.Transparency = 1
			end
			return
		end
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "DestinationMarker"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Color = Color3.fromRGB(0, 200, 220)
			marker.Parent = Workspace
		end
		marker.Position = position
		marker.Transparency = 0.2
	end

	local function distanceTo(position)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return math.huge
		end
		return (rootPart.Position - position).Magnitude
	end

	local function moveInner(position, options)
		local method = options.method or state.movementMethod
		local isCancelled = options.isCancelled or function()
			return false
		end
		local deadline = os.clock() + (options.timeout or state.moveTimeout)
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		if method == "Teleport" then
			rootPart.CFrame = CFrame.new(position)
			return true
		end
		local function tweenTo()
			if activeTween then
				activeTween:Cancel()
				activeTween:Destroy()
				activeTween = nil
			end
			local _, _, root = getCharacter()
			if not root then
				return false
			end
			local duration = math.max((root.Position - position).Magnitude / math.max(state.tweenSpeed, 1), 0.05)
			local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
			activeTween = tween
			tween:Play()
			local started = os.clock()
			while os.clock() - started < duration + 0.3 do
				if isCancelled() or unloaded or not getCharacter() or tween.PlaybackState ~= Enum.PlaybackState.Playing then
					break
				end
				task.wait(0.03)
			end
			tween:Cancel()
			tween:Destroy()
			if activeTween == tween then
				activeTween = nil
			end
			return distanceTo(position) <= state.arrivalDistance + 1
		end
		if method == "Tween" then
			return tweenTo()
		end
		local points = {position}
		if state.usePathfinding then
			local path = PathfindingService:CreatePath()
			local okPath = pcall(function()
				path:ComputeAsync(rootPart.Position, position)
			end)
			if okPath and path.Status == Enum.PathStatus.Success then
				points = {}
				for _, waypoint in ipairs(path:GetWaypoints()) do
					table.insert(points, waypoint.Position)
				end
			end
		end
		local finished = false
		local finishedConnection = humanoid.MoveToFinished:Connect(function()
			finished = true
		end)
		local reached = false
		for index, point in ipairs(points) do
			finished = false
			humanoid:MoveTo(point)
			local lastIssue = os.clock()
			local threshold = index == #points and state.arrivalDistance or 3
			while os.clock() < deadline do
				if isCancelled() or unloaded or not getCharacter() then
					break
				end
				if distanceTo(point) <= threshold or (finished and distanceTo(point) <= threshold + 2) then
					break
				end
				if os.clock() - lastIssue >= 1.5 then
					lastIssue = os.clock()
					humanoid:MoveTo(point)
				end
				task.wait(0.1)
			end
			if distanceTo(point) > threshold + 1 then
				break
			end
			if index == #points then
				reached = true
			end
		end
		finishedConnection:Disconnect()
		if not reached and not isCancelled() and getCharacter() and not unloaded then
			releaseMovement()
			return tweenTo()
		end
		return reached
	end

	local function moveTo(position, options)
		local ok, result = pcall(moveInner, position, options or {})
		releaseMovement()
		return ok and result == true
	end

	local Priority = {ShootPad = 10, ReturnOrigin = 15, BuyGun = 20, SellPets = 25, MoveToSelected = 30, ManualClick = 100}
	local scheduler = {queue = {}, current = nil, origin = nil, lastOwner = nil, skipRestore = false}

	local function removeJobs(owner)
		for index = #scheduler.queue, 1, -1 do
			if scheduler.queue[index].owner == owner then
				table.remove(scheduler.queue, index)
			end
		end
		if scheduler.current and scheduler.current.owner == owner then
			scheduler.current.cancelled = true
		end
	end

	local function submitJob(owner, priority, key, run)
		if owner == "ManualClick" then
			removeJobs("ManualClick")
		else
			for _, queued in ipairs(scheduler.queue) do
				if queued.owner == owner and queued.key == key then
					return false
				end
			end
			if scheduler.current and scheduler.current.owner == owner and scheduler.current.key == key and not scheduler.current.cancelled then
				return false
			end
		end
		table.insert(scheduler.queue, {owner = owner, priority = priority, key = key, run = run, cancelled = false, preempted = false, requeued = false})
		local current = scheduler.current
		if current and current.priority < priority then
			current.cancelled = true
			current.preempted = true
		end
		return true
	end

	local function pickJob()
		local bestPriority = -1
		for _, job in ipairs(scheduler.queue) do
			bestPriority = math.max(bestPriority, job.priority)
		end
		local chosenIndex = nil
		for index, job in ipairs(scheduler.queue) do
			if job.priority == bestPriority then
				if not chosenIndex then
					chosenIndex = index
				end
				if job.owner ~= scheduler.lastOwner then
					chosenIndex = index
					break
				end
			end
		end
		if not chosenIndex then
			return nil
		end
		return table.remove(scheduler.queue, chosenIndex)
	end

	local function schedulerTick()
		if scheduler.current then
			return
		end
		local job = pickJob()
		if not job then
			return
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return
		end
		if scheduler.origin == nil then
			scheduler.origin = rootPart.Position
			scheduler.skipRestore = false
		end
		scheduler.current = job
		scheduler.lastOwner = job.owner
		local deadline = os.clock() + 25
		local context = {
			cancelled = function()
				return job.cancelled or unloaded or os.clock() > deadline or not getCharacter()
			end,
		}
		pcall(job.run, context)
		scheduler.current = nil
		if job.owner == "ManualClick" or job.owner == "ShootPad" or job.owner == "ReturnOrigin" then
			scheduler.skipRestore = true
		end
		if job.preempted and not job.requeued then
			job.cancelled = false
			job.preempted = false
			job.requeued = true
			table.insert(scheduler.queue, job)
		end
		if #scheduler.queue == 0 then
			local origin = scheduler.origin
			scheduler.origin = nil
			if origin and not scheduler.skipRestore and getCharacter() then
				moveTo(origin, {timeout = state.moveTimeout})
			end
		end
	end

	local controller = {registrations = {}, originalWalkSpeed = nil}

	local function applyCharacter()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local wanted = nil
		for _, registration in pairs(controller.registrations) do
			wanted = math.max(wanted or 0, registration)
		end
		if wanted then
			if controller.originalWalkSpeed == nil then
				controller.originalWalkSpeed = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= wanted then
				humanoid.WalkSpeed = wanted
			end
		elseif controller.originalWalkSpeed ~= nil then
			humanoid.WalkSpeed = controller.originalWalkSpeed
			controller.originalWalkSpeed = nil
		end
	end

	track(LocalPlayer.CharacterAdded:Connect(function()
		controller.originalWalkSpeed = nil
		if scheduler.current then
			scheduler.current.cancelled = true
		end
		setMarker(nil)
	end))

	local function addHerd(entry)
		if type(entry) ~= "table" or type(entry.Id) ~= "number" or type(entry.T0) ~= "number" or type(entry.Name) ~= "string" then
			return
		end
		herds[entry.Id] = entry
	end

	local function removeHerd(herdId)
		herds[herdId] = nil
		recentlyShot[herdId] = nil
	end

	if remotes.HerdSpawn then
		track(remotes.HerdSpawn.OnClientEvent:Connect(addHerd))
	end
	if remotes.HerdKill then
		track(remotes.HerdKill.OnClientEvent:Connect(removeHerd))
	end
	if remotes.HerdRefused then
		track(remotes.HerdRefused.OnClientEvent:Connect(removeHerd))
	end

	local function seedHerds()
		local listRemote = remotes.HerdList
		local reach = LocalPlayer:GetAttribute(GameData.Attributes.ReachStage)
		if not listRemote or type(reach) ~= "number" then
			return
		end
		for stage = 1, math.min(reach, GameData.Herd.MaxStagesDrawn) do
			local ok, result = fire(listRemote, stage)
			if ok and type(result) == "table" then
				for _, entry in ipairs(result) do
					addHerd(entry)
				end
			end
		end
	end

	local function rosterFor(stageName)
		local cached = stageRoster[stageName]
		if cached then
			return cached
		end
		local list = {}
		for index, row in ipairs(GameData.CreatureIndex) do
			if row[3] == stageName and row[4] ~= "Mystery" then
				table.insert(list, {name = row[1], rank = GameData.TierRank[row[4]] or 0, index = index})
			end
		end
		table.sort(list, function(a, b)
			if a.rank == b.rank then
				return a.index < b.index
			end
			return a.rank < b.rank
		end)
		local places = {}
		for place, item in ipairs(list) do
			places[item.name] = place
		end
		cached = {count = #list, places = places}
		stageRoster[stageName] = cached
		return cached
	end

	local function entryValue(entry)
		local info = GameData.Creatures[entry.Name]
		if not info then
			return 0
		end
		if info.tier == "Scaled" then
			return GameData.Eggs.ScaledCash
		end
		local base = GameData.Formulas.stageCash(entry.Stage)
		if info.tier == "Mystery" then
			return base * GameData.Eggs.Position[#GameData.Eggs.Position] * GameData.Eggs.MysteryTimes
		end
		local roster = rosterFor(info.stage)
		local place = roster.places[entry.Name]
		if not place then
			return base
		end
		return base * GameData.Formulas.slotValue(place, roster.count)
	end

	local function isBetter(a, b)
		if not b then
			return true
		end
		if state.targetPriority == "Nearest" then
			return a.distance < b.distance
		end
		if state.targetPriority == "Rarest First" then
			if a.rank ~= b.rank then
				return a.rank > b.rank
			end
			if a.value ~= b.value then
				return a.value > b.value
			end
			return a.distance < b.distance
		end
		if a.value ~= b.value then
			return a.value > b.value
		end
		if a.rank ~= b.rank then
			return a.rank > b.rank
		end
		return a.distance < b.distance
	end

	local function aimAt(position)
		aimTarget = position
		aimExpiry = os.clock() + 0.6
	end

	local function aimAligned(position)
		local camera = Workspace.CurrentCamera
		if not camera then
			return true
		end
		local offset = position - camera.CFrame.Position
		if offset.Magnitude < 0.01 then
			return true
		end
		return camera.CFrame.LookVector:Dot(offset.Unit) > 0.9995
	end

	RunService:BindToRenderStep("SniperAim", Enum.RenderPriority.Camera.Value + 5, function()
		if not aimTarget or os.clock() > aimExpiry then
			aimTarget = nil
			return
		end
		local camera = Workspace.CurrentCamera
		if camera then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, aimTarget)
		end
	end)

	local function isHunting()
		if scopeClient then
			return scopeIsActive()
		end
		return LocalPlayer:GetAttribute(GameData.Attributes.OnScopeLine) == true
	end

	local function nearestScopePad()
		local bestPad, bestDistance = nil, math.huge
		for _, pad in ipairs(CollectionService:GetTagged(GameData.Tags.ScopeZone)) do
			if pad:IsA("BasePart") and pad:IsDescendantOf(Workspace) then
				local distance = distanceTo(pad.Position)
				if distance < bestDistance then
					bestPad, bestDistance = pad, distance
				end
			end
		end
		return bestPad
	end

	local function padStand(pad)
		if scopeReach and type(scopeReach.lineOf) == "function" then
			local ok, position, facing = pcall(scopeReach.lineOf, pad)
			if ok and typeof(position) == "Vector3" and typeof(facing) == "Vector3" then
				return position, facing
			end
		end
		local look = pad.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local facing = flat.Magnitude > 0.001 and flat.Unit or Vector3.new(0, 0, 1)
		return (pad.CFrame * CFrame.new(0, pad.Size.Y / 2, 0)).Position, facing
	end

	local function ensureShootPad()
		if buyingActive or sellingActive or not state.autoPad or isHunting() or os.clock() - lastPadAttempt < 10 then
			return
		end
		if not getCharacter() then
			return
		end
		local pad = nearestScopePad()
		if not pad then
			notifyOnce("noscopepad", "Shooting Pad", "No shooting pad was found")
			return
		end
		lastPadAttempt = os.clock()
		submitJob("ShootPad", Priority.ShootPad, pad:GetFullName(), function(context)
			local _, _, currentRoot = getCharacter()
			if shootOrigin == nil and currentRoot and not isHunting() then
				shootOrigin = currentRoot.Position
			end
			local stand, facing = padStand(pad)
			if LocalPlayer:GetAttribute(GameData.Attributes.OnScopeLine) == true then
				local backOffset = facing * -(math.max(pad.Size.X, pad.Size.Z) / 2 + 10)
				moveTo(stand + backOffset + Vector3.new(0, 3, 0), {method = "Teleport", isCancelled = context.cancelled})
				task.wait(0.6)
			end
			if context.cancelled() then
				return
			end
			if not moveTo(stand + Vector3.new(0, 3, 0), {isCancelled = context.cancelled}) then
				return
			end
			local started = os.clock()
			while os.clock() - started < 12 and not context.cancelled() and not isHunting() do
				task.wait(0.2)
			end
		end)
	end

	local function returnToOrigin()
		local shooting = (toggles.AutoShoot and toggles.AutoShoot.State()) or (toggles.KillAll and toggles.KillAll.State())
		if shooting or not shootOrigin then
			return
		end
		removeJobs("ShootPad")
		submitJob("ReturnOrigin", Priority.ReturnOrigin, "origin", function(context)
			local destination = shootOrigin
			shootOrigin = nil
			if destination then
				moveTo(destination, {isCancelled = context.cancelled})
			end
		end)
	end

	local function shootOnce(ignoreRarity)
		if buyingActive or sellingActive then
			aimTarget = nil
			return
		end
		if not getCharacter() then
			return
		end
		if not scopeReach then
			notifyOnce("noscopereach", "Auto Shoot", "Scope range module is unavailable")
			return
		end
		if not isHunting() then
			ensureShootPad()
			return
		end
		local now = Workspace:GetServerTimeNow()
		local minRank = ignoreRarity and 1 or (GameData.TierRank[state.minRarityShoot] or 1)
		local best = nil
		for herdId, entry in pairs(herds) do
			local position = GameData.Formulas.herdPosition(entry, now)
			local shotAt = recentlyShot[herdId]
			if not position then
				herds[herdId] = nil
				recentlyShot[herdId] = nil
			elseif not (shotAt and os.clock() - shotAt < GameData.Herd.KillLock) then
				local info = GameData.Creatures[entry.Name]
				local rank = info and GameData.TierRank[info.tier]
				if rank and rank >= minRank then
					local okReach, reachable = pcall(scopeReach.canShoot, LocalPlayer, position.Z)
					if okReach and reachable then
						local candidate = {entry = entry, position = position, rank = rank, value = entryValue(entry), distance = math.abs(position.X)}
						if isBetter(candidate, best) then
							best = candidate
						end
					end
				end
			end
		end
		if not best then
			return
		end
		local target = best.entry
		if state.aimCamera or isHunting() then
			aimAt(best.position)
			local started = os.clock()
			while os.clock() - started < 0.3 and not aimAligned(best.position) do
				task.wait(0.03)
				local tracked = herds[target.Id] and GameData.Formulas.herdPosition(target, Workspace:GetServerTimeNow())
				if not tracked then
					return
				end
				best.position = tracked
				aimAt(tracked)
			end
		end
		if not state.autoFire then
			return
		end
		local finalPosition = herds[target.Id] and GameData.Formulas.herdPosition(target, Workspace:GetServerTimeNow())
		if not finalPosition then
			return
		end
		local okFinal, stillReachable = pcall(scopeReach.canShoot, LocalPlayer, finalPosition.Z)
		if not okFinal or not stillReachable then
			return
		end
		aimAt(finalPosition)
		local luckyOn = LocalPlayer:GetAttribute(GameData.LuckySnipe.OffAttribute) ~= true
		if send("ShotFx", finalPosition) and send("HerdShoot", target.Id, luckyOn) then
			recentlyShot[target.Id] = os.clock()
		end
	end

	local function nextGun()
		local owned = GameData.Formulas.ownedGuns(LocalPlayer:GetAttribute(GameData.Attributes.OwnedGuns))
		for _, gun in ipairs(GameData.GunOrder) do
			if not owned[gun.Id] then
				return gun
			end
		end
		return nil
	end

	local function gunPrice(gun)
		if LocalPlayer:GetAttribute(GameData.Attributes.DevFreeGuns) then
			return 0
		end
		return gun.Price
	end

	local function gunPadPosition()
		local pad = resolve(Workspace, table.unpack(GameData.Paths.GunShopPad))
		local position = positionOf(pad)
		if position then
			return position
		end
		for _, tagged in ipairs(CollectionService:GetTagged(GameData.GunShop.PadTag)) do
			position = positionOf(tagged)
			if position then
				return position
			end
		end
		return nil
	end

	local function bestAffordableGun()
		local owned = GameData.Formulas.ownedGuns(LocalPlayer:GetAttribute(GameData.Attributes.OwnedGuns))
		local bestOwnedOrder = 0
		for _, gun in ipairs(GameData.GunOrder) do
			if owned[gun.Id] then
				bestOwnedOrder = math.max(bestOwnedOrder, gun.Order)
			end
		end
		for index = #GameData.GunOrder, 1, -1 do
			local gun = GameData.GunOrder[index]
			if gun.Order > bestOwnedOrder and not owned[gun.Id] and money() >= gunPrice(gun) then
				return gun
			end
		end
		return nil
	end

	local function buyGunTick()
		local gun = bestAffordableGun()
		if not gun then
			if not scheduler.current or scheduler.current.owner ~= "BuyGun" then
				local queuedBuy = false
				for _, queued in ipairs(scheduler.queue) do
					if queued.owner == "BuyGun" then
						queuedBuy = true
					end
				end
				if not queuedBuy then
					buyingActive = false
				end
			end
			return
		end
		if os.clock() - lastPurchase < 0.5 then
			return
		end
		local padPosition = gunPadPosition()
		if not padPosition then
			notifyOnce("nopad", "Gun Shop", "Spawn.GunShop.GunShopPad was not found")
			return
		end
		local queued = submitJob("BuyGun", Priority.BuyGun, tostring(gun.Id), function(context)
			buyingActive = true
			pcall(function()
				if distanceTo(padPosition) > GameData.GunShop.ServerReach - 4 then
					if not moveTo(padPosition + Vector3.new(0, 3, 0), {isCancelled = context.cancelled}) then
						return
					end
				end
				if context.cancelled() then
					return
				end
				local target = bestAffordableGun()
				if not target or os.clock() - lastPurchase < 0.5 then
					return
				end
				lastPurchase = os.clock()
				send("GunShopBuy", target.Id)
				local waited = os.clock()
				while os.clock() - waited < 2.5 and not context.cancelled() do
					local owned = GameData.Formulas.ownedGuns(LocalPlayer:GetAttribute(GameData.Attributes.OwnedGuns))
					if owned[target.Id] then
						break
					end
					task.wait(0.15)
				end
				task.wait(0.3)
				send("GunShopEquip", target.Id)
				task.wait(0.6)
			end)
			buyingActive = false
			lastPadAttempt = 0
		end)
		if queued then
			buyingActive = true
		end
	end

	local function equipGunTick()
		if buyingActive or sellingActive then
			return
		end
		local owned = GameData.Formulas.ownedGuns(LocalPlayer:GetAttribute(GameData.Attributes.OwnedGuns))
		local best = nil
		for _, gun in ipairs(GameData.GunOrder) do
			if owned[gun.Id] then
				best = gun
			end
		end
		if best and LocalPlayer:GetAttribute(GameData.Attributes.GunId) ~= best.Id then
			send("GunShopEquip", best.Id)
		end
	end

	local function equipBestPets()
		if os.clock() - lastEquipBest < state.equipDelay then
			return false
		end
		local inventoryState = getInventoryState()
		if not inventoryState or type(inventoryState.MaxEquipped) ~= "number" or inventoryState.MaxEquipped <= 0 then
			return false
		end
		for _, pet in ipairs(inventoryState.Pets) do
			if pet.Equipped ~= true then
				lastEquipBest = os.clock()
				send("EggAction", "EquipBest")
				return true
			end
		end
		return false
	end

	local function equipPetsTick()
		if buyingActive or sellingActive then
			return
		end
		equipBestPets()
	end

	local function sellableList()
		local inventoryState = getInventoryState()
		if not inventoryState or type(inventoryState.MaxEquipped) ~= "number" then
			return nil, nil
		end
		local list = {}
		for _, pet in ipairs(inventoryState.Pets) do
			if pet.Equipped ~= true and pet.Limited ~= true and type(pet.Id) == "number" then
				table.insert(list, pet)
			end
		end
		return list, inventoryState
	end

	local function belowKeepRarity(pet, minRank)
		if minRank <= 1 then
			return true
		end
		local info = GameData.Creatures[pet.Animal]
		local rank = info and GameData.TierRank[info.tier]
		return rank ~= nil and rank < minRank
	end

	local function nearestSellPad()
		local bestPad, bestDistance = nil, math.huge
		for _, pad in ipairs(CollectionService:GetTagged(GameData.Tags.SellPad)) do
			if pad:IsA("BasePart") and pad:IsDescendantOf(Workspace) then
				local distance = distanceTo(pad.Position)
				if distance < bestDistance then
					bestPad, bestDistance = pad, distance
				end
			end
		end
		return bestPad
	end

	local function sellPetsTick()
		if buyingActive or sellingActive then
			return
		end
		if equipBestPets() then
			task.wait(0.6)
		end
		local list, inventoryState = sellableList()
		if not list then
			return
		end
		local equippedCount = type(inventoryState.Equipped) == "table" and #inventoryState.Equipped or 0
		if equippedCount < math.min(inventoryState.MaxEquipped, #inventoryState.Pets) then
			return
		end
		local minRank = GameData.TierRank[state.minRaritySell] or 1
		local count = 0
		for _, pet in ipairs(list) do
			if belowKeepRarity(pet, minRank) then
				count = count + 1
			end
		end
		if count == 0 or count < state.sellThreshold then
			return
		end
		local pad = nearestSellPad()
		if not pad then
			notifyOnce("nosellpad", "Sell Pad", "No sell pad was found")
			return
		end
		local queued = submitJob("SellPets", Priority.SellPets, "backpack", function(context)
			sellingActive = true
			pcall(function()
				local stand = pad.Position + Vector3.new(0, pad.Size.Y / 2 + 3, 0)
				if distanceTo(stand) > 6 then
					if not moveTo(stand, {isCancelled = context.cancelled}) then
						return
					end
				end
				task.wait(0.5)
				if context.cancelled() then
					return
				end
				local keepRank = GameData.TierRank[state.minRaritySell] or 1
				if keepRank <= 1 then
					send("EggAction", "SellAll")
					task.wait(0.8)
					return
				end
				for _ = 1, 80 do
					if context.cancelled() then
						return
					end
					local fresh = sellableList()
					local target = nil
					for _, pet in ipairs(fresh or {}) do
						if belowKeepRarity(pet, keepRank) then
							target = pet
							break
						end
					end
					if not target then
						return
					end
					send("EggAction", "Sell", target.Id)
					task.wait(0.35)
				end
			end)
			sellingActive = false
			lastPadAttempt = 0
		end)
		if queued then
			sellingActive = true
		end
	end

	local function afkLevel()
		local value = LocalPlayer:GetAttribute(GameData.AfkStation.LevelAttribute)
		return type(value) == "number" and value or 0
	end

	local function afkUpgradeTick()
		if buyingActive or sellingActive then
			return
		end
		local nextLevel = GameData.AfkStation.Levels[afkLevel() + 1]
		if not nextLevel or money() < nextLevel.Price or os.clock() - lastPurchase < 0.5 then
			return
		end
		lastPurchase = os.clock()
		send("AfkUpgrade")
	end

	local function afkBoostTick()
		if buyingActive or sellingActive then
			return
		end
		if LocalPlayer:GetAttribute(GameData.Attributes.AfkTraining) ~= true then
			return
		end
		local untilTime = LocalPlayer:GetAttribute(GameData.AfkStation.Boost.Attribute)
		if type(untilTime) == "number" and untilTime > Workspace:GetServerTimeNow() then
			return
		end
		send("AfkBoost")
	end

	local function markDirty()
		statsDirty = true
	end

	local function clearStatConnections()
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		table.clear(statConnections)
	end

	local function bindLeaderstats(folder)
		if folder == currentLeaderstats then
			return
		end
		clearStatConnections()
		currentLeaderstats = folder
		markDirty()
		if not folder then
			return
		end
		local function watch(child)
			if child:IsA("ValueBase") then
				table.insert(statConnections, child.Changed:Connect(markDirty))
			end
			markDirty()
		end
		for _, child in ipairs(folder:GetChildren()) do
			watch(child)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(watch))
		table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
	end

	local function shownValue(value)
		local valueType = type(value)
		if valueType == "number" then
			return formatNumber(value)
		end
		if valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local function sortedLines(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.text)
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function nextGoalText()
		local lines = {}
		local current = money()
		local gun = nextGun()
		if gun then
			local price = gunPrice(gun)
			table.insert(lines, string.format("Gun %s: %s / %s, remaining %s", gun.Name, formatNumber(current), formatNumber(price), formatNumber(math.max(price - current, 0))))
		end
		local afkNext = GameData.AfkStation.Levels[afkLevel() + 1]
		if afkNext then
			table.insert(lines, string.format("AFK %s: %s / %s, remaining %s", afkNext.Name, formatNumber(current), formatNumber(afkNext.Price), formatNumber(math.max(afkNext.Price - current, 0))))
		end
		local points = LocalPlayer:GetAttribute(GameData.Scope.PointsAttribute)
		if type(points) == "number" then
			local nextStage = GameData.Stages[GameData.Formulas.reachedStage(points) + 1]
			if nextStage then
				table.insert(lines, string.format("Range stage %d: %s / %s points, remaining %s", nextStage.Order, formatNumber(points), formatNumber(nextStage.ScopePoints), formatNumber(math.max(nextStage.ScopePoints - points, 0))))
			end
		end
		local farmLevel = LocalPlayer:GetAttribute(GameData.Attributes.FarmLevel)
		local farmPrice = type(farmLevel) == "number" and GameData.Farm.Prices[farmLevel + 1]
		if farmPrice then
			table.insert(lines, string.format("Farm level %d: %s / %s, remaining %s", farmLevel + 1, formatNumber(current), formatNumber(farmPrice), formatNumber(math.max(farmPrice - current, 0))))
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function stageStatusText()
		local reach = LocalPlayer:GetAttribute(GameData.Attributes.ReachStage)
		local stageName = "Unknown"
		if type(reach) == "number" then
			local stages = Workspace:FindFirstChild(GameData.Paths.WorkspaceStages)
			local stageModel = stages and stages:FindFirstChild("Stage" .. reach)
			local nameValue = stageModel and stageModel:GetAttribute(GameData.Attributes.StageName)
			stageName = type(nameValue) == "string" and nameValue or ("Stage " .. reach)
		end
		local tracked = 0
		for _ in pairs(herds) do
			tracked = tracked + 1
		end
		local active = toggles.AutoShoot and toggles.AutoShoot.State() or toggles.KillAll and toggles.KillAll.State()
		local points = LocalPlayer:GetAttribute(GameData.Scope.PointsAttribute)
		local requirement = "No data"
		if type(points) == "number" then
			local nextStage = GameData.Stages[GameData.Formulas.reachedStage(points) + 1]
			if nextStage then
				requirement = string.format("%s points for stage %d", formatNumber(nextStage.ScopePoints), nextStage.Order)
			else
				requirement = "Maximum range reached"
			end
		end
		return string.format("Stage: %s\nAnimals alive: %d of %d\nTarget: %s\nState: %s\nNext requirement: %s", stageName, tracked, tracked, state.targetPriority, active and "Attacking" or "Idle", requirement)
	end

	local tabs = {}
	tabs.Statistics = Window:CreateTab("Statistics", 4483362458)
	tabs.AutoFarm = Window:CreateTab("Auto Farm", 4483362458)
	tabs.Stages = Window:CreateTab("Stages", 4483362458)
	tabs.Shop = Window:CreateTab("Shop and Eggs", 4483362458)
	tabs.Progress = Window:CreateTab("Rebirth and Progress", 4483362458)
	tabs.Teleport = Window:CreateTab("Teleport", 4483362458)
	tabs.Utils = Window:CreateTab("Utils", 4483362458)
	tabs.Experimental = Window:CreateTab("Experimental", 4483362458)

	local function addToggle(tab, key, config)
		config.Flag = "SH_" .. key
		local object = tab:CreateToggle(config)
		toggles[key] = object
		return object
	end

	local _, _, _, leaderController = tabs.Statistics:CreateParagraph({
		Title = "Leaderstats",
		Content = "No data",
	})
	local _, _, _, attributeController = tabs.Statistics:CreateParagraph({
		Title = "Player Attributes",
		Content = "No data",
	})

	local function rebuildStatistics()
		local leaderEntries = {}
		if currentLeaderstats then
			for _, child in ipairs(currentLeaderstats:GetChildren()) do
				if child:IsA("ValueBase") then
					table.insert(leaderEntries, {name = child.Name, text = child.Name .. ": " .. shownValue(child.Value)})
				end
			end
		end
		local attributeEntries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeEntries, {name = name, text = name .. ": " .. shownValue(value)})
		end
		leaderController:SetContent(sortedLines(leaderEntries))
		attributeController:SetContent(sortedLines(attributeEntries))
	end

	tabs.AutoFarm:CreateSection({Name = "Shooting", Description = "Shoots tracked animals"})
	addToggle(tabs.AutoFarm, "AutoShoot", {
		Name = "Auto Shoot",
		Description = "Goes to the shooting pad, aims at the best target and fires, needs the movement scheduler",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoShoot", on, function()
				return rateInterval("HerdShoot", state.shotDelay)
			end, function()
				shootOnce(false)
			end)
			if on then
				task.spawn(seedHerds)
			else
				returnToOrigin()
			end
		end,
	})
	local rarityShootDropdown = tabs.AutoFarm:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Animals below this rarity are not shot",
		Options = table.clone(RarityOrder),
		CurrentOption = RarityOrder[1],
		Flag = "SH_MinRarityShoot",
		Callback = function(option)
			if type(option) == "string" then
				state.minRarityShoot = option
			end
		end,
	})
	state.minRarityShoot = rarityShootDropdown.State() or RarityOrder[1]
	local priorityDropdown = tabs.AutoFarm:CreateDropdown({
		Name = "Target Priority",
		Description = "Best Value targets the highest income, then rarity. Rarest First targets rarity. Nearest targets the closest to center",
		Options = {"Best Value", "Rarest First", "Nearest"},
		CurrentOption = "Best Value",
		Flag = "SH_TargetPriority",
		Callback = function(option)
			if type(option) == "string" then
				state.targetPriority = option
			end
		end,
	})
	state.targetPriority = priorityDropdown.State() or "Best Value"
	tabs.AutoFarm:CreateToggle({
		Name = "Auto Enter Shooting Pad",
		Description = "Moves onto the shooting pad with the selected movement method when not scoped",
		Flag = "SH_AutoPad",
		CurrentValue = true,
		Callback = function(on)
			state.autoPad = on
			if not on then
				removeJobs("ShootPad")
			end
		end,
	})
	tabs.AutoFarm:CreateButton({
		Name = "Go To Shooting Pad",
		Description = "Moves onto the nearest shooting pad once so the game scopes you in",
		Interact = "Go",
		Callback = function()
			lastPadAttempt = 0
			local previous = state.autoPad
			state.autoPad = true
			ensureShootPad()
			state.autoPad = previous
		end,
	})
	tabs.AutoFarm:CreateToggle({
		Name = "Aim Camera",
		Description = "Turns the camera onto the chosen target before firing, also while scoped",
		Flag = "SH_AimCamera",
		CurrentValue = true,
		Callback = function(on)
			state.aimCamera = on
		end,
	})
	tabs.AutoFarm:CreateToggle({
		Name = "Auto Fire After Aim",
		Description = "Fires automatically once the camera is aligned with the target",
		Flag = "SH_AutoFire",
		CurrentValue = true,
		Callback = function(on)
			state.autoFire = on
		end,
	})
	tabs.AutoFarm:CreateSlider({
		Name = "Shot Delay",
		Description = "Seconds between shots, never below the game cooldown",
		Range = {0.35, 3},
		Increment = 0.05,
		CurrentValue = 0.4,
		Suffix = "s",
		Flag = "SH_ShotDelay",
		Callback = function(value)
			state.shotDelay = value
		end,
	})
	tabs.AutoFarm:CreateButton({
		Name = "Refresh Animals",
		Description = "Requests the animal list for reached stages",
		Interact = "Refresh",
		Callback = function()
			task.spawn(seedHerds)
		end,
	})

	local _, _, _, stageController = tabs.Stages:CreateParagraph({
		Title = "Stage Status",
		Content = "No data",
	})
	tabs.Stages:CreateSection({Name = "Combat", Description = "Animals have no health, a shot catches them"})
	addToggle(tabs.Stages, "KillAll", {
		Name = "Kill All Mobs",
		Description = "Shoots every animal in range regardless of rarity, REMOTE-ONLY",
		CurrentValue = false,
		Callback = function(on)
			setLoop("KillAll", on, function()
				return rateInterval("HerdShoot", state.shotDelay)
			end, function()
				shootOnce(true)
			end)
			if on then
				task.spawn(seedHerds)
			else
				returnToOrigin()
			end
		end,
	})
	addToggle(tabs.Stages, "AutoStage", {
		Name = "Auto Stage",
		Description = "Unverified: stage entry is not defined in the files",
		CurrentValue = false,
		Callback = function(on)
			if on then
				notifyOnce("unverified_stage", "Auto Stage", "Unverified: needs more data")
			end
		end,
	})
	addToggle(tabs.Stages, "AutoAdvance", {
		Name = "Auto Advance",
		Description = "Unverified: advancing depends on Scope points, no remote found",
		CurrentValue = false,
		Callback = function(on)
			if on then
				notifyOnce("unverified_advance", "Auto Advance", "Unverified: needs more data")
			end
		end,
	})

	tabs.Shop:CreateSection({Name = "Guns", Description = "Buy and equip guns"})
	addToggle(tabs.Shop, "AutoBuyGun", {
		Name = "Auto Buy Gun",
		Description = "Buys and equips the best affordable gun at Spawn.GunShop.GunShopPad, other automations pause meanwhile",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoBuyGun", on, function()
				return rateInterval("GunShopBuy", state.buyDelay)
			end, buyGunTick)
			if not on then
				removeJobs("BuyGun")
				buyingActive = false
			end
		end,
	})
	addToggle(tabs.Shop, "AutoEquipGun", {
		Name = "Auto Equip Best Gun",
		Description = "Equips the highest owned gun, may need shop proximity",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoEquipGun", on, function()
				return rateInterval("GunShopEquip", state.equipDelay)
			end, equipGunTick)
		end,
	})
	tabs.Shop:CreateSlider({
		Name = "Buy Delay",
		Description = "Seconds between purchase checks",
		Range = {1, 30},
		Increment = 1,
		CurrentValue = 2,
		Suffix = "s",
		Flag = "SH_BuyDelay",
		Callback = function(value)
			state.buyDelay = value
		end,
	})
	tabs.Shop:CreateSection({Name = "Animals", Description = "Equip and sell animals"})
	addToggle(tabs.Shop, "AutoEquipPets", {
		Name = "Auto Equip Best Animals",
		Description = "Fires Equip Best when unequipped animals exist, paused while buying a gun",
		CurrentValue = true,
		Callback = function(on)
			setLoop("AutoEquipPets", on, function()
				return rateInterval("EggAction", state.equipDelay)
			end, equipPetsTick)
		end,
	})
	tabs.Shop:CreateSlider({
		Name = "Equip Delay",
		Description = "Seconds between equip checks",
		Range = {3, 60},
		Increment = 1,
		CurrentValue = 6,
		Suffix = "s",
		Flag = "SH_EquipDelay",
		Callback = function(value)
			state.equipDelay = value
		end,
	})
	local raritySellDropdown = tabs.Shop:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Common sells the whole backpack with Sell All, a higher rarity sells only animals below it",
		Options = table.clone(RarityOrder),
		CurrentOption = RarityOrder[1],
		Flag = "SH_MinRaritySell",
		Callback = function(option)
			if type(option) == "string" then
				state.minRaritySell = option
			end
		end,
	})
	state.minRaritySell = raritySellDropdown.State() or RarityOrder[1]
	addToggle(tabs.Shop, "AutoSellPets", {
		Name = "Auto Sell Animals",
		Description = "Equips the best animals, goes to the sell pad and sells the backpack once enough animals are waiting",
		CurrentValue = true,
		Callback = function(on)
			setLoop("AutoSellPets", on, function()
				return rateInterval("EggAction", state.sellDelay)
			end, sellPetsTick)
			if not on then
				removeJobs("SellPets")
				sellingActive = false
			end
		end,
	})
	tabs.Shop:CreateSlider({
		Name = "Sell Delay",
		Description = "Seconds between backpack checks",
		Range = {1, 30},
		Increment = 1,
		CurrentValue = 3,
		Suffix = "s",
		Flag = "SH_SellDelay",
		Callback = function(value)
			state.sellDelay = value
		end,
	})
	tabs.Shop:CreateSlider({
		Name = "Backpack Threshold",
		Description = "Sells when this many sellable animals are in the backpack",
		Range = {1, 200},
		Increment = 1,
		CurrentValue = 20,
		Suffix = " animals",
		Flag = "SH_SellThreshold",
		Callback = function(value)
			state.sellThreshold = value
		end,
	})
	tabs.Shop:CreateButton({
		Name = "Sell All Animals",
		Description = "Sells every sellable animal in the backpack",
		Interact = "Sell All",
		Callback = function()
			Gui:ConfirmationAction({
				Title = "Sell All Animals",
				Message = "Sell every sellable animal in your backpack?",
				ConfirmText = "Sell",
				CancelText = "Cancel",
				OnConfirm = function()
					send("EggAction", "SellAll")
				end,
			})
		end,
	})

	local _, _, _, goalController = tabs.Progress:CreateParagraph({
		Title = "Next Goal",
		Content = "No data",
	})
	tabs.Progress:CreateSection({Name = "Auto Progress", Description = "Follows the earn, spend, equip chain"})
	addToggle(tabs.Progress, "AutoProgress", {
		Name = "Auto Progress",
		Description = "Enables shooting, animal equip, gun buy, gun equip and AFK upgrade together",
		CurrentValue = false,
		Callback = function(on)
			for _, key in ipairs(GameData.PriorityChain) do
				local object = toggles[key]
				if object then
					object.Set(on)
				end
			end
		end,
	})
	addToggle(tabs.Progress, "LuckySnipe", {
		Name = "Lucky Snipe",
		Description = "Uses owned Lucky Snipes on shots, sends the game switch",
		CurrentValue = LocalPlayer:GetAttribute(GameData.LuckySnipe.OffAttribute) ~= true,
		Callback = function(on)
			send("LuckySnipeSwitch", on)
		end,
	})

	tabs.Teleport:CreateSection({Name = "Movement", Description = "All movement uses one engine"})
	local methodDropdown = tabs.Teleport:CreateDropdown({
		Name = "Movement Method",
		Description = "Teleport is instant, Tween glides, Click To Move walks",
		Options = {"Teleport", "Tween", "Click To Move"},
		CurrentOption = "Teleport",
		Flag = "SH_MovementMethod",
		Callback = function(option)
			if type(option) == "string" then
				state.movementMethod = option
			end
		end,
	})
	state.movementMethod = methodDropdown.State() or "Teleport"
	local targetDropdown = tabs.Teleport:CreateDropdown({
		Name = "Teleport Target",
		Description = "Verified tagged locations in the world",
		Options = {"None"},
		CurrentOption = "None",
		Callback = function(option)
			if type(option) == "string" then
				state.selectedTarget = option
			end
		end,
	})
	local function refreshTargets()
		table.clear(targets)
		local names = {}
		local function add(prefix, tag)
			local index = 0
			for _, instance in ipairs(CollectionService:GetTagged(tag)) do
				if positionOf(instance) then
					index = index + 1
					local name = prefix .. " " .. index
					targets[name] = instance
					table.insert(names, name)
				end
			end
		end
		add("Gun Shop Pad", GameData.Tags.GunShopPad)
		add("Egg Area", GameData.Tags.EggArea)
		if #names == 0 then
			names = {"None"}
		end
		targetDropdown:Refresh(names, true)
		state.selectedTarget = targetDropdown.State()
	end
	refreshTargets()
	tabs.Teleport:CreateButton({
		Name = "Refresh Targets",
		Description = "Rebuilds the target list from the world",
		Interact = "Refresh",
		Callback = refreshTargets,
	})
	addToggle(tabs.Teleport, "ClickDestination", {
		Name = "Click Destination",
		Description = "The next click or tap sets a destination, ignores UI clicks",
		CurrentValue = false,
		Callback = function(on)
			state.clickDestination = on
			if not on then
				removeJobs("ManualClick")
				setMarker(nil)
			end
		end,
	})
	addToggle(tabs.Teleport, "ShowMarker", {
		Name = "Show Destination Marker",
		Description = "Shows a marker at the click destination",
		CurrentValue = true,
		Callback = function(on)
			state.showMarker = on
			if not on then
				setMarker(nil)
			end
		end,
	})
	addToggle(tabs.Teleport, "UsePathfinding", {
		Name = "Use Pathfinding",
		Description = "Walking follows computed waypoints, only for Click To Move",
		CurrentValue = false,
		Callback = function(on)
			state.usePathfinding = on
		end,
	})
	tabs.Teleport:CreateSlider({
		Name = "Tween Speed",
		Description = "Studs per second for Tween",
		Range = {10, 300},
		Increment = 5,
		CurrentValue = 60,
		Suffix = " studs/s",
		Flag = "SH_TweenSpeed",
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})
	tabs.Teleport:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance that counts as arrived",
		Range = {2, 20},
		Increment = 1,
		CurrentValue = 4,
		Suffix = " studs",
		Flag = "SH_ArrivalDistance",
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})
	tabs.Teleport:CreateSlider({
		Name = "Move Timeout",
		Description = "Seconds before a movement gives up",
		Range = {2, 30},
		Increment = 1,
		CurrentValue = 8,
		Suffix = "s",
		Flag = "SH_MoveTimeout",
		Callback = function(value)
			state.moveTimeout = value
		end,
	})
	tabs.Teleport:CreateButton({
		Name = "Move To Selected",
		Description = "Moves to the selected target with the selected method",
		Interact = "Move",
		Callback = function()
			local instance = targets[state.selectedTarget]
			local position = positionOf(instance)
			if not position then
				notifyOnce("notarget", "Teleport", "No valid target selected")
				return
			end
			submitJob("MoveToSelected", Priority.MoveToSelected, state.selectedTarget, function(context)
				local destination = position + Vector3.new(0, 3, 0)
				setMarker(destination)
				moveTo(destination, {isCancelled = context.cancelled})
				setMarker(nil)
			end)
		end,
	})
	tabs.Teleport:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels manual click and manual target movement",
		Interact = "Cancel",
		Callback = function()
			removeJobs("ManualClick")
			removeJobs("MoveToSelected")
			setMarker(nil)
		end,
	})

	track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not state.clickDestination or gameProcessed then
			return
		end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isMouse and not isTouch then
			return
		end
		local camera = Workspace.CurrentCamera
		local character, humanoid, rootPart = getCharacter()
		if not camera or not character then
			return
		end
		local ray
		if isMouse then
			local location = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(location.X, location.Y)
		else
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 5 or result.Position.Magnitude > 100000 then
			if os.clock() - lastInvalidClick > 4 then
				lastInvalidClick = os.clock()
				Gui:Notify({Title = "Click Destination", Content = "No valid destination", Duration = 2})
			end
			return
		end
		local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		submitJob("ManualClick", Priority.ManualClick, "click", function(context)
			setMarker(destination)
			moveTo(destination, {isCancelled = context.cancelled})
			setMarker(nil)
		end)
	end))

	tabs.Utils:CreateSection({Name = "Utilities", Description = "Safety and helpers"})
	addToggle(tabs.Utils, "AntiAfk", {
		Name = "Anti AFK",
		Description = "Prevents the idle kick using VirtualUser when available",
		CurrentValue = false,
		Callback = function(on)
			if idleConn then
				idleConn:Disconnect()
				idleConn = nil
			end
			if not on then
				return
			end
			local okService, virtualUser = pcall(function()
				return game:GetService("VirtualUser")
			end)
			if not okService or typeof(virtualUser) ~= "Instance" then
				notifyOnce("novirtualuser", "Anti AFK", "VirtualUser is unavailable")
				return
			end
			idleConn = LocalPlayer.Idled:Connect(function()
				pcall(function()
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end)
		end,
	})
	addToggle(tabs.Utils, "WalkSpeed", {
		Name = "Custom Walk Speed",
		Description = "Applies the walk speed slider through the character controller",
		CurrentValue = false,
		Callback = function(on)
			controller.registrations.WalkSpeed = on and state.walkSpeed or nil
			applyCharacter()
		end,
	})
	tabs.Utils:CreateSlider({
		Name = "Walk Speed",
		Description = "Desired walk speed",
		Range = {16, 60},
		Increment = 1,
		CurrentValue = 16,
		Flag = "SH_WalkSpeed",
		Callback = function(value)
			state.walkSpeed = value
			if controller.registrations.WalkSpeed then
				controller.registrations.WalkSpeed = value
			end
		end,
	})
	local codeValue = ""
	tabs.Utils:CreateInput({
		Name = "Redeem Code",
		Description = "Type a code, then press Redeem",
		PlaceholderText = "Enter code",
		CurrentValue = "",
		Callback = function(text)
			codeValue = tostring(text)
		end,
	})
	local redeeming = false
	tabs.Utils:CreateButton({
		Name = "Redeem",
		Description = "Sends the typed code to the game",
		Interact = "Redeem",
		Callback = function()
			if redeeming or codeValue == "" then
				return
			end
			redeeming = true
			task.spawn(function()
				local ok, result = send("RedeemCode", codeValue)
				if ok then
					Gui:Notify({Title = "Redeem Code", Content = "Code sent: " .. shownValue(result), Duration = 3})
				end
				task.wait(1)
				redeeming = false
			end)
		end,
	})

	tabs.Experimental:CreateSection({Name = "Experimental", Description = "May desync or be rejected by the server"})
	addToggle(tabs.Experimental, "AutoAfkUpgrade", {
		Name = "Auto AFK Upgrade",
		Description = "Experimental: fires the upgrade when affordable, the server may require the station",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoAfkUpgrade", on, function()
				return rateInterval("AfkUpgrade", state.afkDelay)
			end, afkUpgradeTick)
		end,
	})
	addToggle(tabs.Experimental, "AutoAfkBoost", {
		Name = "Auto AFK Boost",
		Description = "Experimental: fires the boost while training at an AFK station",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoAfkBoost", on, function()
				return rateInterval("AfkBoost", GameData.AfkStation.Boost.Cooldown)
			end, afkBoostTick)
		end,
	})
	tabs.Experimental:CreateSlider({
		Name = "AFK Delay",
		Description = "Seconds between AFK upgrade checks",
		Range = {2.5, 30},
		Increment = 0.5,
		CurrentValue = 3,
		Suffix = "s",
		Flag = "SH_AfkDelay",
		Callback = function(value)
			state.afkDelay = value
		end,
	})
	addToggle(tabs.Experimental, "AutoPlaceAnimals", {
		Name = "Auto Place Animals",
		Description = "Unverified: placement validity is not defined in the files",
		CurrentValue = false,
		Callback = function(on)
			if on then
				send("PlacePetAuto", Vector3.new(0, 0, 0))
			end
		end,
	})
	tabs.Experimental:CreateButton({
		Name = "Leave AFK Station",
		Description = "Leaves the AFK station",
		Interact = "Leave",
		Callback = function()
			send("AfkLeave")
		end,
	})

	local function startCoreLoops()
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerTick)
		setLoop("CharacterController", true, function()
			return 0.25
		end, applyCharacter)
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, function()
			if statsDirty then
				statsDirty = false
				rebuildStatistics()
			end
		end)
		setLoop("ProgressRefresh", true, function()
			return 1
		end, function()
			goalController:SetContent(nextGoalText())
			stageController:SetContent(stageStatusText())
		end)
	end

	tabs.Utils:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns every automation off and clears queued movement",
		Interact = "Stop",
		Callback = function()
			for _, object in pairs(toggles) do
				pcall(object.Set, false)
			end
			for name in pairs(generation) do
				generation[name] = generation[name] + 1
			end
			table.clear(scheduler.queue)
			if scheduler.current then
				scheduler.current.cancelled = true
			end
			table.clear(controller.registrations)
			applyCharacter()
			setMarker(nil)
			buyingActive = false
			sellingActive = false
			startCoreLoops()
			returnToOrigin()
		end,
	})

	track(LocalPlayer.AttributeChanged:Connect(markDirty))
	track(LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))
	track(LocalPlayer.ChildRemoved:Connect(function(child)
		if child == currentLeaderstats then
			bindLeaderstats(nil)
		end
	end))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			bindLeaderstats(folder)
		end
	end)

	startCoreLoops()

	do
		local summary = string.format("Remotes found: %d, missing: %d", foundCount, #missingNames)
		if #missingNames > 0 then
			summary = summary .. " (" .. table.concat(missingNames, ", ", 1, math.min(3, #missingNames)) .. ")"
		end
		Gui:Notify({Title = "Startup Check", Content = summary, Duration = 4})
	end

	local function unload()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		clearStatConnections()
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		table.clear(controller.registrations)
		applyCharacter()
		table.clear(scheduler.queue)
		scheduler.current = nil
		releaseMovement()
		if marker then
			marker:Destroy()
			marker = nil
		end
		table.clear(herds)
		aimTarget = nil
		pcall(function()
			RunService:UnbindFromRenderStep("SniperAim")
		end)
	end

	return {Tabs = tabs, Unload = unload}
end

return Framework