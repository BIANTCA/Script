local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local CollectionService = game:GetService("CollectionService")
	local LocalPlayer = Players.LocalPlayer

	local ActionDelay = 1
	local PostMoveDelay = 1
	local MaxAutoElements = 100
	local FlagPrefix = "EH_"
	local Priority = {Emergency = 100, Manual = 80, Chain = 50, Auto = 20}

	local Handle = {Tabs = {}, Tab = nil}
	local Core = {unloaded = false, cleanups = {}, connections = {}, generation = {}, loopDefs = {}, notified = {}}

	local function onCleanup(fn)
		Core.cleanups[#Core.cleanups + 1] = fn
	end

	local function track(connection)
		Core.connections[#Core.connections + 1] = connection
		return connection
	end

	function Handle.Unload()
		if Core.unloaded then
			return
		end
		Core.unloaded = true
		for name in pairs(Core.generation) do
			Core.generation[name] = Core.generation[name] + 1
		end
		for index = #Core.cleanups, 1, -1 do
			pcall(Core.cleanups[index])
		end
		for _, connection in ipairs(Core.connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		Core.cleanups = {}
		Core.connections = {}
	end

	local globalEnv = nil
	pcall(function()
		if typeof(getgenv) == "function" then
			globalEnv = getgenv()
		end
	end)
	if not globalEnv then
		globalEnv = _G
	end
	local guardKey = "EggHarvestFrameworkHandle"
	local previousHandle = globalEnv[guardKey]
	if type(previousHandle) == "table" and type(previousHandle.Unload) == "function" then
		pcall(previousHandle.Unload)
	end
	globalEnv[guardKey] = Handle
	onCleanup(function()
		if globalEnv[guardKey] == Handle then
			globalEnv[guardKey] = nil
		end
	end)

	local GameData = {}
	GameData.Currencies = {
		Cash = {Attribute = "Cash", DisplayName = "Cash", Start = 0},
		Eggs = {Attribute = "Eggs", DisplayName = "Eggs", Start = 0},
		Mushrooms = {Attribute = "Mushrooms", DisplayName = "Mushrooms", Start = 0, Icon = "rbxassetid://93055797338053", KeepOnRebirth = true},
		Coconuts = {Attribute = "Coconuts", DisplayName = "Coconuts", Start = 0, Icon = "rbxassetid://88833799814548", KeepOnRebirth = true},
		Ginger = {Attribute = "Ginger", DisplayName = "Ginger", Start = 0, Icon = "rbxassetid://104170667857160", KeepOnRebirth = true}
	}
	GameData.Eggs = {ZoneTag = "EggZone", MaxEggs = 17, UnlockEggs = 5, CollectRadius = 4, SpawnMargin = 2, MinSpacing = 2.5, GoldenChance = 0.05, GoldenMultiplier = 10}
	GameData.Fountain = {
		ZoneTag = "FountainZone",
		ZoneAttribute = "Fountain",
		SpinningAttribute = "Spinning",
		SpinsAttribute = "FountainSpins",
		ItemAttributePrefix = "Item_",
		Model = "Brunnen",
		Axle = "Welle",
		Crank = "Kurbel",
		HandleRight = Vector3.new(-6.15, -1.05, 0),
		HandleLeft = Vector3.new(-6.6, -1.05, 0),
		StandPoint = Vector3.new(-7.9, 0, 0),
		Boost = {Multiplier = 2, Turns = 3, Interval = 4, FirstDelay = 2, ClickTime = 1.8, MinGap = 2, Attribute = "FountainBoosting"}
	}
	GameData.Boards = {
		{Id = "Cash", Model = "CashUpgradeBoard", Gui = "CashUpgradeBoardGui", Currency = "Cash", Upgrades = {"MoreCash", "FasterCash", "WalkSpeed"}},
		{Id = "Egg", Model = "EggUpgradeBoard", Gui = "EggUpgradeBoardGui", Currency = "Eggs", Unlock = "Eggs", Upgrades = {"EggValue", "EggSpeed", "EggCashBoost"}},
		{Id = "Fountain", Model = "FountainUpgradeBoard", Gui = "FountainUpgradeBoardGui", Currency = "Cash", Upgrades = {"MoreItems", "FasterSpin", "MoreLuck"}},
		{Id = "Title", Model = "TitleUpgradeBoard", Gui = "TitleUpgradeBoardGui", Currency = "Cash", Unlock = "Titles", Upgrades = {"TitleLuck", "RollSpeed"}},
		{Id = "JungleTitle", Model = "JungleTitleUpgradeBoard", Gui = "JungleTitleUpgradeBoardGui", Currency = "Cash", Upgrades = {"TitleLuck2", "RollSpeed2"}},
		{Id = "Mushroom", Model = "MushroomUpgradeBoard", Gui = "MushroomUpgradeBoardGui", Currency = "Mushrooms", Unlock = "Mushrooms", KeepOnRebirth = true, Upgrades = {"MushroomCash"}},
		{Id = "MushroomFarm", Model = "MoshroomUpgradeBoard", Gui = "MushroomFarmBoardGui", Currency = "Mushrooms", Upgrades = {"MorePots", "FasterGrowth", "MoreMushrooms"}},
		{Id = "Coconut", Model = "CoconutUpgradeBoard", Gui = "CoconutBoardGui", Currency = "Coconuts", Upgrades = {"CoconutValue", "CoconutSpawn", "CoconutTier"}},
		{Id = "Ginger", Model = "GingerbreadUpgradeBoard", Gui = "GingerUpgradeBoardGui", Currency = "Ginger", KeepOnRebirth = true, Upgrades = {"GingerWorkers", "GingerSpeed", "GingerAmount"}}
	}
	GameData.Upgrades = {
		{Id = "MoreCash", DisplayName = "More Cash", MaxLevel = 99, BaseCost = 100, CostGrowth = 1.15, FirstCosts = {25, 50, 75, 100, 125, 150, 175, 200, 225}},
		{Id = "FasterCash", DisplayName = "Faster Cash", MaxLevel = 16, BaseCost = 500, CostGrowth = 1.55},
		{Id = "WalkSpeed", DisplayName = "Walk Speed", MaxLevel = 5, BaseCost = 500, CostGrowth = 2.2},
		{Id = "EggValue", DisplayName = "Egg Value", MaxLevel = 28, BaseCost = 10, CostGrowth = 1.305},
		{Id = "EggSpeed", DisplayName = "Egg Speed", MaxLevel = 12, BaseCost = 20, CostGrowth = 1.42},
		{Id = "EggCashBoost", DisplayName = "Cash Boost", MaxLevel = 30, BaseCost = 50, CostGrowth = 1.22},
		{Id = "MoreItems", DisplayName = "More Items", MaxLevel = 9, BaseCost = 25000, CostGrowth = 1.85},
		{Id = "FasterSpin", DisplayName = "Faster Spin", MaxLevel = 10, BaseCost = 20000, CostGrowth = 1.7},
		{Id = "MoreLuck", DisplayName = "More Luck", MaxLevel = 20, BaseCost = 30000, CostGrowth = 1.38},
		{Id = "TitleLuck", DisplayName = "Title Luck", MaxLevel = 12, BaseCost = 5000000, CostGrowth = 1.55},
		{Id = "RollSpeed", DisplayName = "Roll Speed", MaxLevel = 12, BaseCost = 3000000, CostGrowth = 1.5},
		{Id = "TitleLuck2", DisplayName = "Title Luck II", MaxLevel = 12, BaseCost = 500000000000, CostGrowth = 1.6},
		{Id = "RollSpeed2", DisplayName = "Roll Speed II", MaxLevel = 10, BaseCost = 300000000000, CostGrowth = 1.6},
		{Id = "MushroomCash", DisplayName = "More Cash", MaxLevel = 10, BaseCost = 1, CostGrowth = 1.25},
		{Id = "MorePots", DisplayName = "More Pots", MaxLevel = 23, BaseCost = 6, CostGrowth = 1.55, FirstCosts = {5}},
		{Id = "FasterGrowth", DisplayName = "Faster Growth", MaxLevel = 20, BaseCost = 10, CostGrowth = 1.7},
		{Id = "MoreMushrooms", DisplayName = "More Mushrooms", MaxLevel = 25, BaseCost = 8, CostGrowth = 1.6, FirstCosts = {1, 3}},
		{Id = "CoconutValue", DisplayName = "More Value", MaxLevel = 25, BaseCost = 10, CostGrowth = 1.8},
		{Id = "CoconutSpawn", DisplayName = "Faster Spawn", MaxLevel = 15, BaseCost = 40, CostGrowth = 2.2},
		{Id = "CoconutTier", DisplayName = "Coconut Tier", MaxLevel = 4, BaseCost = 25000, CostGrowth = 30, FirstCosts = {25000, 15000000, 500000000, 10000000000}},
		{Id = "GingerWorkers", DisplayName = "More Workers", MaxLevel = 41, BaseCost = 10, CostGrowth = 1.32},
		{Id = "GingerSpeed", DisplayName = "Faster Baker", MaxLevel = 15, BaseCost = 80, CostGrowth = 1.78},
		{Id = "GingerAmount", DisplayName = "More Ginger", MaxLevel = 49, BaseCost = 20, CostGrowth = 1.21}
	}
	GameData.Unlocks = {
		{Id = "Eggs", DisplayName = "EGGS", Attribute = "Unlocked_Eggs", Stairs = "Eggs"},
		{Id = "Titles", DisplayName = "TITLES", Attribute = "Unlocked_Titles", Stairs = "Titles"},
		{Id = "Mushrooms", DisplayName = "MUSHROOMS", Currency = "Cash", Cost = 10000000000000, Attribute = "Unlocked_Mushrooms", Board = "Mushroom", Gui = "MushroomUnlockGui", KeepOnRebirth = true}
	}
	GameData.Tree = {Id = 1, Model = "UpgradeTree", AttributePrefix = "Tree_", RootId = "Root", Name = "Upgrade Tree"}
	GameData.Tree2 = {Id = 2, Model = "UpgradeTree2", RootId = "T2M1", Name = "Upgrade Tree II"}
	GameData.Tree3 = {Id = 3, Model = "UpgradeTree3", RootId = "T3Root", Name = "Upgrade Tree III"}
	GameData.TreeNodes = {
		{Id = "Root", Name = "More Cash I", Effect = "x1.5 Cash", Currency = "Cash", Cost = 150000, Multiply = {Cash = 1.5}},
		{Id = "A1", Requires = "Root", Name = "More Cash II", Effect = "x1.5 Cash", Currency = "Cash", Cost = 10000000, Multiply = {Cash = 1.5}},
		{Id = "A2", Requires = "A1", Name = "2x Cash", Effect = "x2 Cash", Currency = "Cash", Cost = 50000000, Multiply = {Cash = 2}},
		{Id = "A3", Requires = "A2", Name = "Money Multiplier", Effect = "x3 Cash", Currency = "Cash", Cost = 200000000, Multiply = {Cash = 3}},
		{Id = "A4", Requires = "A3", Name = "More Eggs I", Effect = "+3 Max Eggs", Currency = "Eggs", Cost = 10000, Add = {MaxEggs = 3}},
		{Id = "A5", Requires = "A4", Name = "More Eggs II", Effect = "+5 Max Eggs", Currency = "Eggs", Cost = 40000, Add = {MaxEggs = 5}},
		{Id = "B1", Requires = "Root", Name = "Fountain Luck", Effect = "x1.5 Fountain Luck", Currency = "Cash", Cost = 1500000, Multiply = {Luck = 1.5}},
		{Id = "B2", Requires = "B1", Name = "Extra Item", Effect = "+1 Item per Spin", Currency = "Cash", Cost = 5000000, Add = {ItemsPerSpin = 1}},
		{Id = "B3", Requires = "B2", Name = "Better Luck", Effect = "x2 Fountain Luck", Currency = "Cash", Cost = 20000000, Multiply = {Luck = 2}},
		{Id = "B4", Requires = "B3", Name = "Extra Items", Effect = "+2 Items per Spin", Currency = "Cash", Cost = 70000000, Add = {ItemsPerSpin = 2}},
		{Id = "B5", Requires = "B4", Name = "Super Luck", Effect = "x3 Fountain Luck", Currency = "Cash", Cost = 180000000, Multiply = {Luck = 3}},
		{Id = "C1", Requires = "Root", Name = "Egg Value I", Effect = "x2 Eggs", Currency = "Eggs", Cost = 800, Multiply = {Eggs = 2}},
		{Id = "C2", Requires = "C1", Name = "Pickup Range", Effect = "+1.5 Pickup Range", Currency = "Eggs", Cost = 6000, Add = {PickupRange = 1.5}},
		{Id = "C3", Requires = "C2", Name = "Golden Chance", Effect = "+5% Golden Eggs", Currency = "Eggs", Cost = 18000, Add = {GoldenChance = 0.05}},
		{Id = "C4", Requires = "C3", Name = "Egg Multiplier", Effect = "x2 Eggs", Currency = "Eggs", Cost = 50000, Multiply = {Eggs = 2}},
		{Id = "C5", Requires = "C4", Name = "Egg Speed", Effect = "Eggs 30% faster", Currency = "Eggs", Cost = 150000, Multiply = {EggSpeed = 1.3}},
		{Id = "T2M1", Tree = 2, Name = "More Mushrooms I", Effect = "x2 Mushrooms", Currency = "Mushrooms", Cost = 20000, Multiply = {Mushrooms = 2}},
		{Id = "T2M2", Tree = 2, Requires = "T2M1", Name = "More Mushrooms II", Effect = "x1.5 Mushrooms", Currency = "Mushrooms", Cost = 75000, Multiply = {Mushrooms = 1.5}},
		{Id = "T2M3", Tree = 2, Requires = "T2M2", Name = "More Mushrooms III", Effect = "x1.5 Mushrooms", Currency = "Mushrooms", Cost = 250000, Multiply = {Mushrooms = 1.5}},
		{Id = "T2M4", Tree = 2, Requires = "T2M3", Name = "Mushroom Multiplier", Effect = "x2 Mushrooms", Currency = "Mushrooms", Cost = 1000000, Multiply = {Mushrooms = 2}},
		{Id = "T2M5", Tree = 2, Requires = "T2M4", Name = "Mushroom Kingdom", Effect = "x3 Mushrooms", Currency = "Mushrooms", Cost = 5000000, Multiply = {Mushrooms = 3}},
		{Id = "T2L1", Tree = 2, Requires = "T2M1", Name = "More Cash III", Effect = "x2 Cash", Currency = "Cash", Cost = 20000000000, Multiply = {Cash = 2}},
		{Id = "T2L2", Tree = 2, Requires = "T2L1", Name = "Fountain Luck II", Effect = "x1.5 Fountain Luck", Currency = "Mushrooms", Cost = 150000, Multiply = {Luck = 1.5}},
		{Id = "T2L3", Tree = 2, Requires = "T2L2", Name = "Cash Multiplier", Effect = "x3 Cash", Currency = "Cash", Cost = 200000000000, Multiply = {Cash = 3}},
		{Id = "T2L4", Tree = 2, Requires = "T2L3", Name = "Fountain Luck III", Effect = "x1.5 Fountain Luck", Currency = "Mushrooms", Cost = 2000000, Multiply = {Luck = 1.5}},
		{Id = "T2L5", Tree = 2, Requires = "T2L4", Name = "Cash Storm", Effect = "x5 Cash", Currency = "Cash", Cost = 2000000000000, Multiply = {Cash = 5}},
		{Id = "T2R1", Tree = 2, Requires = "T2M1", Name = "Faster Growth I", Effect = "Grow 20% faster", Currency = "Mushrooms", Cost = 30000, Multiply = {GrowSpeed = 1.2}},
		{Id = "T2R2", Tree = 2, Requires = "T2R1", Name = "Glow Chance", Effect = "+5% Glow Mushrooms", Currency = "Mushrooms", Cost = 120000, Add = {MushroomGlowChance = 0.05}},
		{Id = "T2R3", Tree = 2, Requires = "T2R2", Name = "Harvest Range", Effect = "+4 Harvest Range", Currency = "Mushrooms", Cost = 400000, Add = {HarvestRange = 4}},
		{Id = "T2R4", Tree = 2, Requires = "T2R3", Name = "Faster Growth II", Effect = "Grow 30% faster", Currency = "Mushrooms", Cost = 1500000, Multiply = {GrowSpeed = 1.3}},
		{Id = "T2R5", Tree = 2, Requires = "T2R4", Name = "Glow Value", Effect = "x2 Glow Mushrooms", Currency = "Mushrooms", Cost = 6000000, Multiply = {GlowValue = 2}},
		{Id = "T3Root", Tree = 3, Name = "Jungle Roots", Effect = "x1.5 Coconuts", Currency = "Coconuts", Cost = 10000000, Multiply = {Coconuts = 1.5}},
		{Id = "T3C1", Tree = 3, Requires = "T3Root", Name = "More Coconuts I", Effect = "x2 Coconuts", Currency = "Coconuts", Cost = 50000000, Multiply = {Coconuts = 2}},
		{Id = "T3C2", Tree = 3, Requires = "T3C1", Name = "Faster Palms", Effect = "Coconuts 25% faster", Currency = "Coconuts", Cost = 300000000, Multiply = {CoconutSpeed = 1.25}},
		{Id = "T3C3", Tree = 3, Requires = "T3C2", Name = "More Coconuts II", Effect = "x2 Coconuts", Currency = "Coconuts", Cost = 1500000000, Multiply = {Coconuts = 2}},
		{Id = "T3C4", Tree = 3, Requires = "T3C3", Name = "Coconut Storm", Effect = "x3 Coconuts", Currency = "Coconuts", Cost = 25000000000, Multiply = {Coconuts = 3}},
		{Id = "T3I1", Tree = 3, Requires = "T3Root", Name = "Extra Item II", Effect = "+1 Item per Spin", Currency = "Coconuts", Cost = 30000000, Add = {ItemsPerSpin = 1}},
		{Id = "T3I2", Tree = 3, Requires = "T3I1", Name = "Fountain Luck IV", Effect = "x1.5 Fountain Luck", Currency = "Coconuts", Cost = 400000000, Multiply = {Luck = 1.5}},
		{Id = "T3I3", Tree = 3, Requires = "T3I2", Name = "Faster Spin", Effect = "Fountains 30% faster", Currency = "Coconuts", Cost = 4000000000, Multiply = {SpinSpeed = 1.3}},
		{Id = "T3I4", Tree = 3, Requires = "T3I3", Name = "Item Rain", Effect = "+3 Items per Spin", Currency = "Coconuts", Cost = 80000000000, Add = {ItemsPerSpin = 3}},
		{Id = "T3T1", Tree = 3, Requires = "T3Root", Name = "Lucky Leaf I", Effect = "x1.5 Title Luck", Currency = "Coconuts", Cost = 60000000, Multiply = {TitleLuck = 1.5}},
		{Id = "T3T2", Tree = 3, Requires = "T3T1", Name = "Lucky Leaf II", Effect = "x1.5 Title Luck", Currency = "Coconuts", Cost = 600000000, Multiply = {TitleLuck = 1.5}},
		{Id = "T3T3", Tree = 3, Requires = "T3T2", Name = "Lucky Roller", Effect = "x2 Title Luck", Currency = "Coconuts", Cost = 5000000000, Multiply = {TitleLuck = 2}},
		{Id = "T3T4", Tree = 3, Requires = "T3T3", Name = "Title Master", Effect = "x2 Title Luck", Currency = "Coconuts", Cost = 100000000000, Multiply = {TitleLuck = 2}},
		{Id = "T3M1", Tree = 3, Requires = "T3Root", Name = "More Cash IV", Effect = "x2 Cash", Currency = "Cash", Cost = 500000000000000, Multiply = {Cash = 2}},
		{Id = "T3M2", Tree = 3, Requires = "T3M1", Name = "Cash Multiplier II", Effect = "x2 Cash", Currency = "Cash", Cost = 1e+16, Multiply = {Cash = 2}},
		{Id = "T3M3", Tree = 3, Requires = "T3M2", Name = "Jungle Gold", Effect = "x3 Cash", Currency = "Cash", Cost = 2e+17, Multiply = {Cash = 3}},
		{Id = "T3M4", Tree = 3, Requires = "T3M3", Name = "Cash Tsunami", Effect = "x5 Cash", Currency = "Cash", Cost = 5e+18, Multiply = {Cash = 5}}
	}
	GameData.Staircases = {
		Main = {Id = "Main", Disabled = true, Templates = "StairSteps", FolderName = "LocalStairs", Attribute = "StairSteps", Currency = "Cash", StepCount = 21, TotalCost = 200000, CostGrowth = 1.2, Blocker = "LastStep1", ResetOnRebirth = true},
		Intro = {Id = "Intro", Templates = "IntroStairSteps", FolderName = "LocalIntroStairs", Attribute = "IntroStairSteps", CastShadow = false, Currency = "Cash", StepCount = 37, TotalCost = 5000, CostGrowth = 1.08},
		Eggs = {
			Id = "Eggs",
			Templates = "EggStairSteps",
			FolderName = "LocalEggStairs",
			Attribute = "EggStairSteps",
			Currency = "Cash",
			CastShadow = false,
			StepCount = 17,
			TotalCost = 1000,
			CostGrowth = 1.12,
			Unlock = "Eggs",
			Blocker = "EggStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Fountain = {
			Id = "Fountain",
			Templates = "FountainStairSteps",
			FolderName = "LocalFountainStairs",
			Attribute = "FountainStairSteps",
			Currency = "Cash",
			CastShadow = false,
			StepCount = 19,
			TotalCost = 25000,
			CostGrowth = 1.15,
			Blocker = "FountainStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Tree = {
			Id = "Tree",
			Templates = "TreeStairSteps",
			FolderName = "LocalTreeStairs",
			Attribute = "TreeStairSteps",
			Currency = "Cash",
			CastShadow = false,
			StepCount = 16,
			TotalCost = 100000,
			CostGrowth = 1.15,
			Blocker = "TreeStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Titles = {
			Id = "Titles",
			Templates = "TitleStairSteps",
			FolderName = "LocalTitleStairs",
			Attribute = "TitleStairSteps",
			Currency = "Cash",
			CastShadow = false,
			StepCount = 22,
			TotalCost = 5000000,
			CostGrowth = 1.12,
			Unlock = "Titles",
			Blocker = "TitleStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Boss = {
			Id = "Boss",
			Templates = "BossStairSteps",
			FolderName = "LocalBossStairs",
			Attribute = "BossStairSteps",
			Currency = "Cash",
			CastShadow = false,
			StepCount = 18,
			TotalCost = 50000000,
			CostGrowth = 1.12,
			Blocker = "BossStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Mushroom = {
			Id = "Mushroom",
			Templates = "MushroomStairSteps",
			FolderName = "LocalMushroomStairs",
			Attribute = "MushroomStairSteps",
			Currency = "Eggs",
			CastShadow = false,
			StepCount = 34,
			TotalCost = 100000,
			CostGrowth = 1.1,
			Requirements = {{Rebirths = 1}},
			Blocker = "MushroomStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		MushroomFountain = {
			Id = "MushroomFountain",
			Templates = "MushroomFountainStairSteps",
			FolderName = "LocalMushroomFountainStairs",
			Attribute = "MushroomFountainStairSteps",
			Currency = "Mushrooms",
			CastShadow = false,
			StepCount = 33,
			TotalCost = 5000,
			CostGrowth = 1.1,
			Blocker = "MushroomFountainStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		MushroomTree = {
			Id = "MushroomTree",
			Templates = "MushroomTreeStairSteps",
			FolderName = "LocalMushroomTreeStairs",
			Attribute = "MushroomTreeStairSteps",
			Currency = "Mushrooms",
			CastShadow = false,
			StepCount = 45,
			TotalCost = 15000,
			CostGrowth = 1.07,
			Blocker = "MushroomTreeStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Merchant = {
			Id = "Merchant",
			Templates = "MerchantStairSteps",
			FolderName = "LocalMerchantStairs",
			Attribute = "MerchantStairSteps",
			Currency = "Mushrooms",
			CastShadow = false,
			StepCount = 40,
			TotalCost = 100000,
			CostGrowth = 1.07,
			Blocker = "MerchantStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Special = {
			Id = "Special",
			Templates = "SpecialStairSteps",
			FolderName = "LocalSpecialStairs",
			Attribute = "SpecialStairSteps",
			Currency = "Mushrooms",
			CastShadow = false,
			StepCount = 29,
			TotalCost = 500000,
			CostGrowth = 1.1,
			Blocker = "SpecialStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		King = {
			Id = "King",
			Templates = "KingStairSteps",
			FolderName = "LocalKingStairs",
			Attribute = "KingStairSteps",
			Currency = "Mushrooms",
			CastShadow = false,
			StepCount = 20,
			TotalCost = 2000000,
			CostGrowth = 1.1,
			Blocker = "KingStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		Jungle = {
			Id = "Jungle",
			Templates = "JungleStairSteps",
			FolderName = "LocalJungleStairs",
			Attribute = "JungleStairSteps",
			Currency = "Mushrooms",
			CastShadow = false,
			StepCount = 36,
			TotalCost = 20000000,
			CostGrowth = 1.1,
			Requirements = {{Rebirths = 2}},
			Blocker = "JungleStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		CoconutFountain = {
			Id = "CoconutFountain",
			Templates = "CoconutFountainStairSteps",
			FolderName = "LocalCoconutFountainStairs",
			Attribute = "CoconutFountainStairSteps",
			Currency = "Coconuts",
			CastShadow = false,
			StepCount = 29,
			TotalCost = 500,
			CostGrowth = 1.05,
			Blocker = "CoconutFountainStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		JungleTitles = {
			Id = "JungleTitles",
			Templates = "JungleTitleStairSteps",
			FolderName = "LocalJungleTitleStairs",
			Attribute = "JungleTitleStairSteps",
			Currency = "Coconuts",
			CastShadow = false,
			StepCount = 34,
			TotalCost = 100000,
			CostGrowth = 1.05,
			Blocker = "JungleTitleStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		JungleTree = {
			Id = "JungleTree",
			Templates = "JungleTreeStairSteps",
			FolderName = "LocalJungleTreeStairs",
			Attribute = "JungleTreeStairSteps",
			Currency = "Coconuts",
			CastShadow = false,
			StepCount = 49,
			TotalCost = 5000000,
			CostGrowth = 1.05,
			Blocker = "JungleTreeStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		RuneTemple = {
			Id = "RuneTemple",
			Templates = "RuneTempleStairSteps",
			FolderName = "LocalRuneTempleStairs",
			Attribute = "RuneTempleStairSteps",
			Currency = "Coconuts",
			CastShadow = false,
			StepCount = 52,
			TotalCost = 250000000,
			CostGrowth = 1.05,
			Blocker = "RuneTempleStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		GorillaKing = {
			Id = "GorillaKing",
			Templates = "GorillaKingStairSteps",
			FolderName = "LocalGorillaKingStairs",
			Attribute = "GorillaKingStairSteps",
			Currency = "Coconuts",
			CastShadow = false,
			StepCount = 40,
			TotalCost = 1000000000,
			CostGrowth = 1.05,
			Blocker = "GorillaKingStairsBlocker",
			RescueOnTop = true,
			ResetOnRebirth = true
		},
		XmasBoss = {Id = "XmasBoss", Templates = "XmasBossStairSteps", FolderName = "LocalXmasBossStairs", Attribute = "XmasBossStairSteps", Currency = "Ginger", CastShadow = false, StepCount = 30, TotalCost = 1000000, CostGrowth = 1.05, Blocker = "XmasBossStairsBlocker"}
	}
	GameData.Rebirth = {
		Attribute = "Rebirths",
		Currency = "Cash",
		Keep = {"Titles", "Merchant Upgrades", "Special Upgrades"},
		Levels = {
			{Cost = 3800000000, RequireBoss = 1, Rewards = {Cash = 10, Eggs = 3}, Unlock = "Mushroom Village", Keep = {"Titles"}},
			{Cost = 25000000000000, RequireBoss = 1, RequireBossId = "MushroomKing", Rewards = {Cash = 5, Mushrooms = 3}, Unlock = "a New Island", KeepStairs = {"Eggs", "Fountain", "Tree", "Titles", "Boss", "Mushroom"}, SpawnPoint = "MushroomFarm"}
		}
	}
	GameData.Boss = {
		Id = "Slime",
		Name = "Slime Boss",
		ArenaModel = "BossArena",
		Stairs = "Boss",
		ArenaRadius = 46,
		TriggerRadius = 42,
		LeaveRadius = 48,
		StartDistance = 30,
		LevelAttribute = "BossLevel",
		ActiveAttribute = "BossActive",
		HealthAttribute = "BossHealth",
		MaxHealthAttribute = "BossMaxHealth",
		HeartsAttribute = "BossHearts",
		SwingAttribute = "BossSwing",
		Health = 300000000,
		RewardShare = 0.5,
		Hearts = 3,
		Duration = 150,
		CutsceneTime = 5.2,
		SwingCooldown = 0.3,
		HitRange = 12,
		InvulnerableTime = 1.5,
		HitTolerance = 0.6,
		EnrageAt = 0.5,
		RestTime = 1.8,
		RestTimeEnraged = 1.1,
		Hop = {MinDistance = 20, Length = 18, Keep = 9, Time = 0.75},
		Attacks = {
			Rain = {Weight = 2, Drops = 12, DropsEnraged = 18, Duration = 3.2, Telegraph = 0.95, Radius = 6, Spread = 22, Lead = 0.35},
			Slam = {Weight = 3, Windup = 0.6, AirTime = 0.95, AirTimeEnraged = 0.8, Radius = 12, Recover = 2.2, RecoverEnraged = 1.4},
			Wave = {Weight = 2.5, Telegraph = 1, TelegraphRadius = 9, StartRadius = 3, Speed = 34, SpeedEnraged = 42, Gap = 0.8, MaxRadius = 100, JumpHeight = 1.4, Recover = 0.9},
			Dash = {Weight = 2, Telegraph = 0.95, TelegraphEnraged = 0.7, Speed = 90, Width = 10, Overshoot = 16, MaxLength = 70, MinLength = 14, Recover = 0.9}
		}
	}
	GameData.Intro = {
		DoneAttribute = "IntroDone",
		StartCash = 5000,
		Stairs = "Intro",
		Portal = "PortalTutorial",
		VisibleGuis = {QuestTrack = true, IntroFade = true, FallFade = true},
		StartPoint = "Intro",
		FinishPoint = "Spawn",
		Cutscene = "IntroCutscene",
		CutsceneAttribute = "IntroCutscene",
		CutsceneDuration = 6.5,
		CutsceneModel = "GorillaKing",
		StreamFocus = Vector3.new(-600, 300, -230)
	}
	GameData.Tutorial = {
		StepAttribute = "TutorialStep",
		EggsAttribute = "EggsCollected",
		EggsStartAttribute = "TutorialEggStart",
		RewardPotions = {Cash = 1},
		RewardGivenAttribute = "TutorialPotionsGiven",
		Steps = {
			{Id = "BuyWayUp", Text = "Buy your Way Up", Target = {Stairs = "Intro", Model = "PortalTutorial", Part = "Portal_Flaeche"}},
			{Id = "UpgradeCash", Text = "Upgrade Cash", Target = {Board = "CashUpgradeBoard", Gui = "CashUpgradeBoardGui", Path = {"MoreCash", "BuyButton"}}},
			{Id = "CashMultiplier", Target = {Board = "CashUpgradeBoard", Gui = "CashUpgradeBoardGui", Path = {"MoreCash", "BuyButton"}}},
			{Id = "UnlockEggs", Text = "Buy your Way Up", Target = {Stairs = "Eggs"}},
			{Id = "CollectEggs", Text = "Collect 10 Eggs", Target = {EggZone = true}}
		}
	}
	GameData.Potions = {
		CountPrefix = "Potion_",
		EndPrefix = "PotionEnd_",
		BlobImage = "rbxassetid://121486849626357",
		List = {
			{Id = "TitleLuck", Name = "Title Luck Potion", ShortName = "Title Luck", Effect = "2x Title Luck", Stats = {TitleLuck = 2}, Multiplier = 2, Duration = 900, Icon = "rbxassetid://88889455687145", Gradient = {}},
			{Id = "FountainLuck", Name = "Fountain Luck Potion", ShortName = "Fountain Luck", Effect = "2x Fountain Luck", Stats = {FountainLuck = 2}, Multiplier = 2, Duration = 900, Icon = "rbxassetid://108930202195671", Gradient = {}},
			{Id = "Cash", Name = "Cash Boost Potion", ShortName = "Cash Boost", Effect = "2x Cash", Stats = {Cash = 2}, Multiplier = 2, Duration = 900, Icon = "rbxassetid://131101690465222", Gradient = {}},
			{
				Id = "AllStats",
				Name = "All Stats Boost Potion",
				ShortName = "All Stats",
				Effect = "1.5x All Stats",
				Stats = {Cash = 1.5, Eggs = 1.5, TitleLuck = 1.5, FountainLuck = 1.5},
				Multiplier = 1.5,
				Duration = 900,
				Icon = "rbxassetid://82056086463734",
				Gradient = {}
			}
		}
	}
	GameData.Merchant = {
		Model = "Traveling Merchant",
		Gui = "MerchantGui",
		Range = 10,
		RestockInterval = 300,
		MaxStock = 2,
		LevelPrefix = "Merchant_",
		StockPrefix = "MerchantStock_",
		CycleAttribute = "MerchantCycle",
		Icon = "rbxassetid://98387780624898",
		Notify = {Text = "The Merchant has new goods!", ShowTime = 8, Teleport = "Merchant"},
		RestockProductId = 3734960882,
		RestockRobux = 15,
		Rarities = {
			Common = {Order = 1, StockChance = 1, Stock = {1, 2}, ProductId = 3734960428, Robux = 25},
			Uncommon = {Order = 2, StockChance = 0.75, Stock = {1, 2}, ProductId = 3734960506, Robux = 45},
			Rare = {Order = 3, StockChance = 0.5, Stock = {1, 2}, ProductId = 3734960560, Robux = 75},
			Epic = {Order = 4, StockChance = 0.3, Stock = {1, 1}, ProductId = 3734960635, Robux = 120},
			Legendary = {Order = 5, StockChance = 0.15, Stock = {1, 1}, ProductId = 3734960702, Robux = 180},
			Mythic = {Order = 6, StockChance = 0.08, Stock = {1, 1}, ProductId = 3734960786, Robux = 320},
			Godly = {Order = 7, StockChance = 0.04, Stock = {1, 1}, ProductId = 3734960826, Robux = 460}
		},
		Items = {
			{Id = "CashBoost", Name = "Cash Boost", Description = "+20% Cash per level", Rarity = "Common", MaxLevel = 10, BaseCost = 2000000000, CostGrowth = 1.35, Icon = "rbxassetid://105400923362246"},
			{Id = "MushroomBoost", Name = "Mushroom Boost", Description = "+20% Mushrooms per level", Rarity = "Common", MaxLevel = 10, BaseCost = 1500000000, CostGrowth = 1.35, Icon = "rbxassetid://93055797338053"},
			{Id = "EggBoost", Name = "Egg Boost", Description = "+20% Eggs per level", Rarity = "Common", MaxLevel = 10, BaseCost = 1500000000, CostGrowth = 1.35, Icon = "rbxassetid://136974800938906"},
			{Id = "QuickFeet", Name = "Quick Feet", Description = "+1 Walk Speed per level", Rarity = "Common", MaxLevel = 5, BaseCost = 1000000000, CostGrowth = 1.6, Icon = "rbxassetid://14911921705"},
			{Id = "TitleLuck", Name = "Title Luck", Description = "+10% Title Luck per level", Rarity = "Uncommon", MaxLevel = 10, BaseCost = 5000000000, CostGrowth = 1.35, Icon = "rbxassetid://101771429151948"},
			{Id = "FountainLuck", Name = "Fountain Luck", Description = "+10% Fountain Luck per level", Rarity = "Uncommon", MaxLevel = 10, BaseCost = 5000000000, CostGrowth = 1.35, Icon = "rbxassetid://115400026558489"},
			{Id = "EggNest", Name = "Egg Nest", Description = "+1 Max Eggs per level", Rarity = "Uncommon", MaxLevel = 5, BaseCost = 4000000000, CostGrowth = 1.6, Icon = "rbxassetid://136974800938906", Badge = "+1"},
			{Id = "FastRoller", Name = "Fast Roller", Description = "Titles roll 5% faster per level", Rarity = "Rare", MaxLevel = 5, BaseCost = 15000000000, CostGrowth = 1.6, Icon = "rbxassetid://18330725663"},
			{Id = "QuickCrank", Name = "Quick Crank", Description = "Fountains spin 5% faster per level", Rarity = "Rare", MaxLevel = 5, BaseCost = 15000000000, CostGrowth = 1.6, Icon = "rbxassetid://82119932581766"},
			{Id = "GoldRush", Name = "Gold Rush", Description = "Golden Eggs are worth +10% per level", Rarity = "Rare", MaxLevel = 10, BaseCost = 10000000000, CostGrowth = 1.35, Icon = "rbxassetid://136974800938906"},
			{Id = "EggDuper", Name = "Egg Duper", Description = "+2% chance an egg counts twice", Rarity = "Epic", MaxLevel = 5, BaseCost = 50000000000, CostGrowth = 1.7, Icon = "rbxassetid://136974800938906", Badge = "x2"},
			{Id = "LuckyCharm", Name = "Lucky Charm", Description = "+20% Fountain and Title Luck per level", Rarity = "Legendary", MaxLevel = 5, BaseCost = 200000000000, CostGrowth = 1.8, Icon = "rbxassetid://92190657341460"},
			{Id = "VillageBlessing", Name = "Village Blessing", Description = "+50% Cash, Mushrooms and Eggs per level", Rarity = "Mythic", MaxLevel = 3, BaseCost = 1000000000000, CostGrowth = 3, Icon = "rbxassetid://114485233804320"},
			{Id = "ExtraTitleSlot", Name = "Extra Title Slot", Description = "Equip one more Title at the same time", Rarity = "Godly", MaxLevel = 1, BaseCost = 50000000000000, CostGrowth = 1, Icon = "rbxassetid://100986367144798", Badge = "+1"}
		}
	}
	GameData.RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Godly"}
	GameData.Teleport = {Cooldown = 1}
	GameData.Titles = {
		Podium = "TitlePodium",
		PodiumRadius = 6.5,
		RollCost = 1000000,
		Currency = "Cash",
		EquippedAttribute = "EquippedTitle",
		Equipped2Attribute = "EquippedTitle2",
		Equipped3Attribute = "EquippedTitle3",
		SlotAttributes = {"EquippedTitle", "EquippedTitle2", "EquippedTitle3"},
		MaxShown = 2,
		LastAttribute = "LastTitle",
		CountPrefix = "TitleCount_",
		AnywherePass = "RollAnywhere",
		IndexLuckPerTitle = 0.025,
		Sets = {
			{
				Id = "Village",
				Name = "Beginner",
				Podium = "TitlePodium",
				PodiumGui = "TitlePodiumGui",
				Index = "TitleIndex",
				IndexGui = "TitleIndexGui",
				RollCost = 1000000,
				Currency = "Cash",
				Unlock = "Titles",
				LockedText = "Buy the Title Stairs first!",
				LastAttribute = "LastTitle",
				Header = "ROLL A TITLE"
			},
			{
				Id = "Jungle",
				Name = "Jungle",
				Podium = "JungleTitlePodium",
				PodiumGui = "JungleTitlePodiumGui",
				Index = "JungleTitleIndex",
				IndexGui = "JungleTitleIndexGui",
				RollCost = 2000000000,
				Currency = "Cash",
				Stairs = "JungleTitles",
				LockedText = "Buy the Jungle Title Stairs first!",
				LastAttribute = "LastTitle_Jungle",
				Header = "ROLL A JUNGLE TITLE"
			},
			{
				Id = "Christmas",
				Name = "Christmas",
				Podium = "ChristmasTitlePodium",
				PodiumGui = "ChristmasTitlePodiumGui",
				Index = "ChristmasTitleIndex",
				IndexGui = "ChristmasTitleIndexGui",
				RollCost = 500,
				Currency = "Ginger",
				Rebirths = 1,
				LockedText = "Need 1 Rebirth!",
				LastAttribute = "LastTitle_Christmas",
				Header = "ROLL A CHRISTMAS TITLE",
				Slot = "ChristmasTitle"
			}
		}
	}
	GameData.MushroomFarm = {Model = "MushroomFarm", Currency = "Mushrooms", Stairs = "Mushroom", UnlockedAttribute = "MushroomFarmOpen", MaxPots = 24, CollectRadius = 5, GlowChance = 0.05, GlowMultiplier = 10, AutoHarvest = "AutoHarvest", AutoHarvestDelay = 0.35, SpotsFolder = "Spots", SpotPrefix = "Spot", SoilPart = "Soil", MaxVerticalGap = 12, RadiusMargin = 0.25}
	GameData.Crush = {HammerName = "CrushHammer", InZoneAttribute = "InCrushZone", HitRadius = 5, MaxHitsPerSwing = 3, SwingDuration = 0.66, HitPhase = 0.55}
	GameData.Coconuts = {Stairs = "Jungle", Currency = "Coconuts", Model = "CoconutField", MaxOnField = 20, SpawnCount = 2, MinSpacing = 5, Margin = 3, NutSize = 3, BallSize = 4, GrowPerNut = 0.55, MaxBallSize = 13, PickRange = 2.2, ThrowDepth = 7, SpawnGap = 9, AutoDelay = 0.6, BallValueAttribute = "CoconutBallValue", BallCountAttribute = "CoconutBallCount", AutoCoconut = "AutoCoconut", TierNames = {"Coconut", "Golden Coconut", "Glowing Coconut", "Mystic Coconut"}}
	GameData.Base = {
		HasPerPlayerBases = false,
		Evidence = "No base container, ownership rule or claim remote exists in the provided files; stair steps are client-local clones per player",
	}
	GameData.Interactables = {
		UnlockPrompt = {
			Class = "ProximityPrompt",
			Name = "UnlockPrompt",
			Path = "workspace[<model>].UnlockPrompt",
			Source = "Players.PlayerScripts.GoldMineClient and WorldPortalClient",
			Effect = "Enabled flag toggled by client, ActionText Upgrade shown with a Gold cost",
			Requirement = "Gold cost shown in ObjectText",
			ServerValidation = "not in files",
		},
		PortalTouch = {
			Class = "TouchInterest",
			Name = "Portal_Flaeche",
			Path = "workspace[<portal model>].Portal_Flaeche",
			Source = "Players.PlayerScripts.IntroClient, PortalClient, SpecialRoomClient, HouseDoorClient",
			Effect = "Client Touched handler starts the portal or door sequence for the local character",
			Requirement = "none found",
			ServerValidation = "not in files",
		},
	}
	GameData.Inferred = {
		StairNextStepIndex = "attribute value + 1",
		UpgradeBuyModes = {"One", "Max"},
		FountainBoostFireOffset = 0.4,
		MovementHipPadding = 0,
		MushroomRadiusTreeKey = "HarvestRange",
		CoconutFieldRule = "character inside the CoconutField bounding box plus Margin",
	}

	GameData.UnlockById = {}
	for _, entry in ipairs(GameData.Unlocks) do
		GameData.UnlockById[entry.Id] = entry
	end
	GameData.UpgradeById = {}
	for _, entry in ipairs(GameData.Upgrades) do
		GameData.UpgradeById[entry.Id] = entry
	end
	GameData.TreeNodeById = {}
	for _, entry in ipairs(GameData.TreeNodes) do
		GameData.TreeNodeById[entry.Id] = entry
	end
	GameData.RarityPosition = {}
	for index, name in ipairs(GameData.RarityOrder) do
		GameData.RarityPosition[name] = index
	end

	GameData.GetUpgradeCost = function(definition, level)
		if definition.FirstCosts and definition.FirstCosts[level + 1] then
			return definition.FirstCosts[level + 1]
		end
		local jump = definition.CostJump
		if jump and level + 1 >= jump.Level then
			return math.floor(jump.Cost * definition.CostGrowth ^ (level + 1 - jump.Level) + 0.5)
		end
		return math.floor(definition.BaseCost * definition.CostGrowth ^ level + 0.5)
	end

	GameData.BuildStairCosts = function(stair)
		local requirements = stair.Requirements or {}
		local indexes = {}
		for step = 1, stair.StepCount do
			if not requirements[step] then
				indexes[#indexes + 1] = step
			end
		end
		local weights = {}
		local weightSum = 0
		for position, step in ipairs(indexes) do
			weights[step] = stair.CostGrowth ^ (position - 1)
			weightSum = weightSum + weights[step]
		end
		local costs = {}
		local assigned = 0
		for step = 1, stair.StepCount do
			costs[step] = 0
		end
		local quantum = 10
		if #indexes > 0 and stair.TotalCost / #indexes < 25 then
			quantum = 1
		end
		for position, step in ipairs(indexes) do
			if position < #indexes then
				local raw = stair.TotalCost * weights[step] / weightSum
				local value
				if stair.TotalCost < 1000000 then
					value = math.max(quantum, math.floor(raw / quantum + 0.5) * quantum)
				elseif raw < 1000 then
					value = math.floor(raw / 10 + 0.5) * 10
				else
					local scale = 10 ^ (math.floor(math.log10(raw)) - 1)
					value = math.floor(raw / scale + 0.5) * scale
				end
				costs[step] = value
				assigned = assigned + value
			else
				costs[step] = stair.TotalCost - assigned
			end
		end
		return costs
	end

	GameData.StairCostCache = {}
	GameData.GetStairCost = function(stairId, step)
		local stair = GameData.Staircases[stairId]
		if not stair then
			return math.huge
		end
		if not GameData.StairCostCache[stairId] then
			GameData.StairCostCache[stairId] = GameData.BuildStairCosts(stair)
		end
		return GameData.StairCostCache[stairId][step] or math.huge
	end

	GameData.GetTreeBonus = function(player, key)
		local total = 0
		for _, node in ipairs(GameData.TreeNodes) do
			if node.Add and node.Add[key] and player:GetAttribute(GameData.Tree.AttributePrefix .. node.Id) == true then
				total = total + node.Add[key]
			end
		end
		return total
	end

	GameData.GetCollectRadius = function(player)
		return GameData.Eggs.CollectRadius + GameData.GetTreeBonus(player, "PickupRange")
	end

	local RemoteSchema = {
		CollectEgg = {path = "ReplicatedStorage.Remotes.CollectEgg", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "eggId", type = "number"}}, minInterval = 0.1, status = "partially verified"},
		FountainBoost = {path = "ReplicatedStorage.Remotes.FountainBoost", kind = "RemoteEvent", direction = "Client>Server", params = {}, minInterval = 2, status = "partially verified"},
		GetEggs = {path = "ReplicatedStorage.Remotes.GetEggs", kind = "RemoteFunction", direction = "Client>Server", params = {}, minInterval = 1, status = "verified"},
		PurchaseUpgrade = {path = "ReplicatedStorage.Remotes.PurchaseUpgrade", kind = "RemoteFunction", direction = "Client>Server", params = {{name = "upgradeId", type = "string"}, {name = "mode", type = "string", values = {"One", "Max"}}}, minInterval = 0.3, status = "partially verified"},
		PurchaseUnlock = {path = "ReplicatedStorage.Remotes.PurchaseUnlock", kind = "RemoteFunction", direction = "Client>Server", params = {{name = "unlockId", type = "string"}}, minInterval = 0.5, status = "partially verified"},
		PurchaseTreeNode = {path = "ReplicatedStorage.Remotes.PurchaseTreeNode", kind = "RemoteFunction", direction = "Client>Server", params = {{name = "nodeId", type = "string"}}, minInterval = 0.5, status = "verified"},
		Rebirth = {path = "ReplicatedStorage.Remotes.Rebirth", kind = "RemoteFunction", direction = "Client>Server", params = {}, minInterval = 2, status = "partially verified"},
		PurchaseStairStep = {path = "ReplicatedStorage.Remotes.PurchaseStairStep", kind = "RemoteFunction", direction = "Client>Server", params = {{name = "stepIndex", type = "number"}, {name = "stairId", type = "string"}}, minInterval = 0.3, status = "unverified"},
		EggEvent = {path = "ReplicatedStorage.Remotes.EggEvent", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "action", type = "string", values = {"Spawn", "Collect", "Clear"}}}, minInterval = 0.1, status = "verified"},
		FountainSpin = {path = "ReplicatedStorage.Remotes.FountainSpin", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "items", type = "table"}, {name = "fountainId", type = "string"}}, minInterval = 0.1, status = "verified"},
		PotionNotify = {path = "ReplicatedStorage.Remotes.PotionNotify", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "rewards", type = "table"}, {name = "source", type = "string"}}, minInterval = 0.1, status = "partially verified"},
		TutorialFireworks = {path = "ReplicatedStorage.Remotes.TutorialFireworks", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "player", type = "Instance"}}, minInterval = 0.1, status = "partially verified"},
		CoconutPick = {remoteName = "CoconutRequest", path = "ReplicatedStorage.Remotes.CoconutRequest", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Pick"}}, {name = "coconutId", type = "number"}}, minInterval = 0.1, status = "partially verified"},
		CoconutEvent = {path = "ReplicatedStorage.Remotes.CoconutEvent", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "action", type = "string", values = {"Spawn", "Gone", "Clear", "Thrown", "Auto"}}, {name = "payload", type = "table"}}, minInterval = 0.1, status = "verified"},
		CarSwing = {remoteName = "CarRequest", path = "ReplicatedStorage.Remotes.CarRequest", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Swing"}}}, minInterval = 0.66, status = "partially verified"},
		CarHit = {remoteName = "CarRequest", path = "ReplicatedStorage.Remotes.CarRequest", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Hit"}}, {name = "carIds", type = "table"}}, minInterval = 0.3, status = "partially verified"},
		CarEvent = {path = "ReplicatedStorage.Remotes.CarEvent", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "action", type = "string"}, {name = "payload", type = "table"}}, minInterval = 0.1, status = "partially verified"},
		BossStart = {remoteName = "BossRequest", path = "ReplicatedStorage.Remotes.BossRequest", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Start"}}, {name = "bossId", type = "string"}}, minInterval = 1, status = "unverified"},
		BossSwing = {remoteName = "BossRequest", path = "ReplicatedStorage.Remotes.BossRequest", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Swing"}}}, minInterval = 0.3, status = "unverified"},
		BossEvent = {path = "ReplicatedStorage.Remotes.BossEvent", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "action", type = "string"}, {name = "payload", type = "table"}}, minInterval = 0.1, status = "partially verified"},
		MushroomHarvest = {remoteName = "MushroomFarmRequest", path = "ReplicatedStorage.Remotes.MushroomFarmRequest", kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Harvest"}}, {name = "potIndex", type = "number"}}, minInterval = 0.1, status = "partially verified"},
		GetMushroomFarm = {path = "ReplicatedStorage.Remotes.GetMushroomFarm", kind = "RemoteFunction", direction = "Client>Server", params = {}, minInterval = 1, status = "verified"},
		MushroomFarmEvent = {path = "ReplicatedStorage.Remotes.MushroomFarmEvent", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "action", type = "string", values = {"Grow", "Harvest", "Remove"}}, {name = "payload", type = "table"}, {name = "flag", type = "boolean"}}, minInterval = 0.1, status = "verified"},
		RollTitle = {path = "ReplicatedStorage.Remotes.RollTitle", kind = "RemoteFunction", direction = "Client>Server", params = {{name = "setId", type = "string", values = {"Village", "Jungle", "Christmas"}}}, minInterval = 1, status = "partially verified"},
		GiftDrop = {path = "ReplicatedStorage.Remotes.GiftDrop", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "action", type = "string"}, {name = "payload", type = "table"}}, minInterval = 0.1, status = "partially verified"},
		ChatNotify = {path = "ReplicatedStorage.Remotes.ChatNotify", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "kind", type = "string"}}, minInterval = 0.1, status = "partially verified"},
		PetHelper = {path = "ReplicatedStorage.Remotes.PetHelper", kind = "RemoteEvent", direction = "Server>Client", params = {{name = "x", type = "number"}, {name = "y", type = "number"}, {name = "z", type = "number"}}, minInterval = 0.1, status = "partially verified"},
	}

	local FarmState = {
		Flags = {
			Master = false, AutoEggs = false, AutoFountain = false, AutoUpgrades = false, AutoTree = false,
			AutoUnlocks = false, AutoRebirth = false, AutoStairs = false, AutoCoconut = false, AutoMushroom = false, AutoTitle = false, AutoCrush = false, AutoBoss = false, ClickDestination = false,
			ShowMarker = true, UsePathfinding = false, ReturnToOrigin = true, RebirthConfirmed = false,
		},
		Selections = {MovementMethod = "Click To Move", UpgradeMode = "One", MoveTarget = "Egg Zone", TitleSet = "Village", UpgradeTargets = {}},
		Numbers = {TweenSpeed = 1, ArrivalDistance = 3, MoveTimeout = 15, PurchaseDelay = 1, EggDelay = 0.3, CoconutDelay = 0.3, MushroomDelay = 0.3, TitleDelay = 3, CrushDelay = 0.7, TargetCooldown = 1},
		AutoTargets = {},
		AnimSkip = {},
		Status = "Idle",
		CurrentAction = "None",
	}
	local StepInfo = {creditedAt = nil}
	local Toggles = {}

	local function setLoop(name, isActive, intervalFn, fn)
		Core.loopDefs[name] = {isActive, intervalFn, fn}
		Core.generation[name] = (Core.generation[name] or 0) + 1
		local myGeneration = Core.generation[name]
		task.spawn(function()
			while not Core.unloaded and Core.generation[name] == myGeneration do
				local active = true
				if isActive then
					local ok, result = pcall(isActive)
					active = ok and result and true or false
				end
				if active then
					local ok, err = pcall(fn)
					if not ok then
						Core.lastError = tostring(err)
					end
				end
				local delay = 0.25
				local ok, value = pcall(intervalFn)
				if ok and type(value) == "number" then
					delay = math.max(0.03, value)
				end
				task.wait(delay)
			end
		end)
	end

	local function restartLoops()
		local names = {}
		for name in pairs(Core.loopDefs) do
			names[#names + 1] = name
		end
		for _, name in ipairs(names) do
			local def = Core.loopDefs[name]
			setLoop(name, def[1], def[2], def[3])
		end
	end

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function notify(title, content)
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = 3})
		end)
	end

	local function notifyOnce(key, title, content)
		if Core.notified[key] and os.clock() - Core.notified[key] < 20 then
			return
		end
		Core.notified[key] = os.clock()
		notify(title, content)
	end

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false, nil
		end
		local args = table.pack(...)
		local ok, first, second = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(args, 1, args.n))
				return true
			end
			return nil
		end)
		return ok, first, second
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

	local function isAlive()
		return getCharacter() ~= nil
	end

	local function formatNumber(value)
		local text
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		if math.abs(value - math.floor(value + 0.5)) < 0.001 then
			text = string.format("%.0f", value)
		else
			text = string.format("%.2f", value)
		end
		local sign, whole, fraction = string.match(text, "^(-?)(%d+)(%.?%d*)$")
		if not whole then
			return text
		end
		local reversed = string.reverse(whole)
		reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
		whole = string.reverse(reversed)
		whole = string.gsub(whole, "^,", "")
		return sign .. whole .. fraction
	end

	local function formatValue(value)
		local kind = type(value)
		if kind == "number" then
			return formatNumber(value)
		elseif kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local Gate = {remotes = {}, nextAllowed = {}, folder = nil, found = 0, missing = {}}

	function Gate.resolveOne(name)
		if Gate.remotes[name] then
			return Gate.remotes[name]
		end
		if Gate.folder then
			local remote = Gate.folder:FindFirstChild(name)
			if remote then
				Gate.remotes[name] = remote
			end
		end
		return Gate.remotes[name]
	end

	function Gate.validate(schema, ...)
		local count = select("#", ...)
		if count ~= #schema.params then
			return false
		end
		for index, param in ipairs(schema.params) do
			local value = select(index, ...)
			if typeof(value) ~= param.type then
				return false
			end
			if param.values and not table.find(param.values, value) then
				return false
			end
		end
		return true
	end

	function Gate.call(name, ...)
		local schema = RemoteSchema[name]
		if not schema or schema.direction ~= "Client>Server" then
			return false
		end
		if schema.status == "unverified" then
			notifyOnce("unverified" .. name, "Unverified", "Unverified: needs more data")
			return false
		end
		local remoteName = schema.remoteName or name
		local remote = Gate.resolveOne(remoteName)
		if not remote then
			notifyOnce("missing" .. remoteName, "Remote Missing", remoteName .. " was not found")
			return false
		end
		if not Gate.validate(schema, ...) then
			return false
		end
		local now = os.clock()
		local slot = math.max(now, Gate.nextAllowed[name] or 0)
		Gate.nextAllowed[name] = slot + schema.minInterval
		if slot > now then
			task.wait(slot - now)
		end
		if Core.unloaded then
			return false
		end
		StepInfo.creditedAt = nil
		return fire(remote, ...)
	end

	local Live = {}

	function Live.currency(id)
		local definition = GameData.Currencies[id]
		if not definition then
			return 0
		end
		local value = LocalPlayer:GetAttribute(definition.Attribute)
		return type(value) == "number" and value or 0
	end

	function Live.level(upgradeId)
		local value = LocalPlayer:GetAttribute("Upgrade_" .. upgradeId)
		return type(value) == "number" and value or 0
	end

	function Live.unlocked(unlockId)
		local entry = GameData.UnlockById[unlockId]
		return entry ~= nil and LocalPlayer:GetAttribute(entry.Attribute) == true
	end

	function Live.ownsNode(nodeId)
		return LocalPlayer:GetAttribute(GameData.Tree.AttributePrefix .. nodeId) == true
	end

	function Live.rebirths()
		local value = LocalPlayer:GetAttribute(GameData.Rebirth.Attribute)
		return type(value) == "number" and value or 0
	end

	function Live.effective(flag)
		return FarmState.Flags[flag] == true or FarmState.Flags.Master == true
	end

	local Zones = {}

	function Zones.list(tag)
		local result = {}
		for _, part in ipairs(CollectionService:GetTagged(tag)) do
			if part:IsA("BasePart") then
				result[#result + 1] = part
			end
		end
		return result
	end

	function Zones.at(tag, position)
		for _, zone in ipairs(Zones.list(tag)) do
			local local3 = zone.CFrame:PointToObjectSpace(position)
			if math.abs(local3.X) <= zone.Size.X / 2 and math.abs(local3.Z) <= zone.Size.Z / 2 and local3.Y >= -1 and local3.Y <= 7 then
				return zone
			end
		end
		return nil
	end

	function Zones.center(tag)
		local zones = Zones.list(tag)
		local zone = zones[1]
		if not zone then
			return nil
		end
		local surface = (zone.CFrame * Vector3.new(0, zone.Size.Y / 2, 0)).Y
		return Vector3.new(zone.Position.X, surface, zone.Position.Z)
	end

	local Move = {tween = nil, marker = nil, token = 0}

	function Move.showMarker(position)
		pcall(function()
			if not Move.marker then
				local part = Instance.new("Part")
				part.Name = "DestinationMarker"
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.Material = Enum.Material.Neon
				part.Color = Color3.fromRGB(6, 182, 212)
				part.Size = Vector3.new(1.5, 0.2, 1.5)
				part.Parent = workspace
				Move.marker = part
				onCleanup(function()
					pcall(function()
						part:Destroy()
					end)
				end)
			end
			Move.marker.CFrame = CFrame.new(position + Vector3.new(0, 0.1, 0))
			Move.marker.Transparency = 0.2
		end)
	end

	function Move.hideMarker()
		if Move.marker then
			pcall(function()
				Move.marker.Transparency = 1
			end)
		end
	end

	function Move.release()
		Move.token = Move.token + 1
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
			Move.tween = nil
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
		Move.hideMarker()
	end
	onCleanup(Move.release)

	function Move.postDelay(stopped)
		local waited = 0
		while waited < PostMoveDelay and not stopped() do
			task.wait(0.05)
			waited = waited + 0.05
		end
		StepInfo.creditedAt = os.clock()
	end

	function Move.tweenTo(root, humanoid, destination, stopped)
		while not stopped() do
			local offset = destination - root.Position
			local distance = offset.Magnitude
			if distance <= 0.5 then
				return true
			end
			local speed = humanoid.WalkSpeed
			if speed <= 0 then
				speed = 1
			end
			speed = speed * FarmState.Numbers.TweenSpeed
			local stepTime = math.min(1, distance / speed)
			local stepPoint = root.Position + offset.Unit * math.min(distance, speed * stepTime)
			if Move.tween then
				pcall(function()
					Move.tween:Cancel()
					Move.tween:Destroy()
				end)
			end
			local tween = TweenService:Create(root, TweenInfo.new(math.max(0.03, stepTime), Enum.EasingStyle.Linear), {CFrame = CFrame.new(stepPoint)})
			Move.tween = tween
			tween:Play()
			local started = os.clock()
			while tween.PlaybackState == Enum.PlaybackState.Playing and not stopped() and os.clock() - started < stepTime + 1 do
				task.wait()
			end
			if stopped() then
				pcall(function()
					tween:Cancel()
				end)
				return false
			end
		end
		return false
	end

	function Move.walkTo(humanoid, root, destination, arrival, timeout, stopped)
		local started = os.clock()
		local lastIssue = 0
		local waypoints = nil
		local waypointIndex = 1
		if FarmState.Flags.UsePathfinding then
			pcall(function()
				local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
				path:ComputeAsync(root.Position, destination)
				if path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end)
		end
		while not stopped() do
			local flatRoot = Vector3.new(root.Position.X, 0, root.Position.Z)
			local flatGoal = Vector3.new(destination.X, 0, destination.Z)
			if (flatRoot - flatGoal).Magnitude <= arrival then
				return true
			end
			if os.clock() - started > timeout then
				return false
			end
			local goal = destination
			if waypoints and waypoints[waypointIndex] then
				goal = waypoints[waypointIndex].Position
				if (Vector3.new(root.Position.X, goal.Y, root.Position.Z) - goal).Magnitude < 3 then
					if waypoints[waypointIndex].Action == Enum.PathWaypointAction.Jump then
						humanoid.Jump = true
					end
					waypointIndex = waypointIndex + 1
					lastIssue = 0
				end
			end
			if os.clock() - lastIssue >= 1.5 or lastIssue == 0 then
				humanoid:MoveTo(goal)
				lastIssue = os.clock()
			end
			task.wait(0.1)
		end
		return false
	end

	function Move.to(position, options)
		options = options or {}
		local character, humanoid, root = getCharacter()
		if not character then
			return false
		end
		Move.token = Move.token + 1
		local token = Move.token
		local function stopped()
			if Core.unloaded or Move.token ~= token then
				return true
			end
			if options.cancelled and options.cancelled() then
				return true
			end
			local currentCharacter = getCharacter()
			return currentCharacter ~= character
		end
		local method = FarmState.Selections.MovementMethod
		local arrival = options.arrival or FarmState.Numbers.ArrivalDistance
		local timeout = options.timeout or FarmState.Numbers.MoveTimeout
		local destination = position + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
		if FarmState.Flags.ShowMarker and options.marker ~= false then
			Move.showMarker(position)
		end
		local success = false
		if method == "Teleport" then
			root.CFrame = CFrame.new(destination)
			success = true
			Move.postDelay(stopped)
		elseif method == "Tween" then
			success = Move.tweenTo(root, humanoid, destination, stopped)
			if success then
				Move.postDelay(stopped)
			end
		else
			success = Move.walkTo(humanoid, root, destination, arrival, timeout, stopped)
			if not success and not stopped() then
				success = Move.tweenTo(root, humanoid, destination, stopped)
				if success then
					Move.postDelay(stopped)
				end
			end
		end
		if Move.token == token then
			if Move.tween then
				pcall(function()
					Move.tween:Destroy()
				end)
				Move.tween = nil
			end
			Move.hideMarker()
		end
		return success
	end

	local Seq = {queue = {}, running = nil, busy = false, origin = nil, counter = 0}

	local function jobAlive(job)
		return not job.cancelled and not Core.unloaded and isAlive()
	end

	function Seq.has(owner, key)
		if Seq.running and Seq.running.owner == owner and Seq.running.key == key and not Seq.running.cancelled then
			return true
		end
		for _, job in ipairs(Seq.queue) do
			if job.owner == owner and job.key == key then
				return true
			end
		end
		return false
	end

	function Seq.removeOwner(owner)
		for index = #Seq.queue, 1, -1 do
			if Seq.queue[index].owner == owner then
				table.remove(Seq.queue, index)
			end
		end
		if Seq.running and Seq.running.owner == owner then
			Seq.running.cancelled = true
		end
	end

	function Seq.clear()
		Seq.queue = {}
		if Seq.running then
			Seq.running.cancelled = true
		end
	end

	function Seq.submit(job)
		if job.owner == "ManualClick" or job.owner == "ManualMove" then
			for index = #Seq.queue, 1, -1 do
				if Seq.queue[index].owner == job.owner then
					table.remove(Seq.queue, index)
				end
			end
		elseif Seq.has(job.owner, job.key) then
			return false
		end
		Seq.counter = Seq.counter + 1
		job.seq = Seq.counter
		job.requeues = job.requeues or 0
		job.cancelled = false
		table.insert(Seq.queue, job)
		local running = Seq.running
		if running and running.priority < job.priority and not running.cancelled then
			running.cancelled = true
			if running.requeues < 1 and running.priority < Priority.Manual then
				Seq.counter = Seq.counter + 1
				table.insert(Seq.queue, {
					owner = running.owner, key = running.key, priority = running.priority, run = running.run,
					timeout = running.timeout, requeues = running.requeues + 1, cancelled = false, seq = Seq.counter,
				})
			end
		end
		return true
	end

	function Seq.pick()
		local bestIndex = nil
		for index, job in ipairs(Seq.queue) do
			local best = bestIndex and Seq.queue[bestIndex]
			if not best or job.priority > best.priority or (job.priority == best.priority and job.seq < best.seq) then
				bestIndex = index
			end
		end
		if bestIndex then
			return table.remove(Seq.queue, bestIndex)
		end
		return nil
	end

	function Seq.waitDelay(seconds)
		local waited = 0
		while waited < seconds and not Core.unloaded and isAlive() do
			task.wait(0.05)
			waited = waited + 0.05
		end
	end

	function Seq.step()
		if Seq.busy then
			return
		end
		local job = Seq.pick()
		if not job then
			return
		end
		Seq.busy = true
		if Seq.origin == nil then
			local _, _, root = getCharacter()
			if root then
				Seq.origin = root.Position
			end
		end
		Seq.running = job
		FarmState.CurrentAction = job.owner
		StepInfo.creditedAt = nil
		local finished = false
		task.spawn(function()
			pcall(job.run, function()
				return jobAlive(job)
			end)
			finished = true
		end)
		local started = os.clock()
		while not finished and not Core.unloaded do
			if not isAlive() then
				job.cancelled = true
			end
			if os.clock() - started > (job.timeout or 30) then
				job.cancelled = true
				break
			end
			task.wait(0.05)
		end
		if job.cancelled then
			Move.release()
		end
		Seq.running = nil
		local remaining = ActionDelay
		if StepInfo.creditedAt then
			remaining = ActionDelay - (os.clock() - StepInfo.creditedAt)
		end
		if remaining > 0 then
			Seq.waitDelay(remaining)
		end
		if #Seq.queue == 0 then
			local origin = Seq.origin
			Seq.origin = nil
			local _, humanoid, root = getCharacter()
			if origin and root and humanoid and FarmState.Flags.ReturnToOrigin and (root.Position - origin).Magnitude > FarmState.Numbers.ArrivalDistance + 2 then
				Move.to(origin - Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0), {marker = false})
			end
			FarmState.CurrentAction = "None"
		end
		Seq.busy = false
	end
	onCleanup(Seq.clear)

	local Eggs = {cache = {}, requested = {}, count = 0}

	function Eggs.recount()
		local total = 0
		for _ in pairs(Eggs.cache) do
			total = total + 1
		end
		Eggs.count = total
	end

	function Eggs.onEvent(action, first, second, third)
		if action == "Spawn" and type(first) == "number" and typeof(second) == "Vector3" then
			Eggs.cache[first] = {Position = second, Golden = third == true}
		elseif action == "Collect" and type(first) == "number" then
			Eggs.cache[first] = nil
			Eggs.requested[first] = nil
		elseif action == "Clear" then
			Eggs.cache = {}
			Eggs.requested = {}
		end
		Eggs.recount()
	end

	function Eggs.canCollectNow()
		local _, _, root = getCharacter()
		if not root or not Live.unlocked("Eggs") then
			return nil
		end
		if not Zones.at(GameData.Eggs.ZoneTag, root.Position) then
			return nil
		end
		return root
	end

	function Eggs.nearest(outsideOnly)
		local _, _, root = getCharacter()
		if not root then
			return nil
		end
		local radius = GameData.GetCollectRadius(LocalPlayer)
		local bestId, bestDistance = nil, math.huge
		for id, egg in pairs(Eggs.cache) do
			local dx = egg.Position.X - root.Position.X
			local dz = egg.Position.Z - root.Position.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			local inside = distance <= radius
			if (outsideOnly and not inside) or (not outsideOnly and inside) then
				if distance < bestDistance then
					bestId, bestDistance = id, distance
				end
			end
		end
		return bestId
	end

	local Coconuts = {cache = {}, requested = {}, count = 0}

	function Coconuts.recount()
		local total = 0
		for _ in pairs(Coconuts.cache) do
			total = total + 1
		end
		Coconuts.count = total
	end

	function Coconuts.onEvent(action, payload)
		if action == "Spawn" and type(payload) == "table" and type(payload.Id) == "number" and typeof(payload.Position) == "Vector3" then
			Coconuts.cache[payload.Id] = {Position = payload.Position}
		elseif action == "Gone" and type(payload) == "number" then
			Coconuts.cache[payload] = nil
			Coconuts.requested[payload] = nil
		elseif action == "Auto" and type(payload) == "table" and type(payload.Id) == "number" then
			Coconuts.cache[payload.Id] = nil
			Coconuts.requested[payload.Id] = nil
		elseif action == "Clear" then
			Coconuts.cache = {}
			Coconuts.requested = {}
		elseif action == "Thrown" then
			Coconuts.requested = {}
		end
		Coconuts.recount()
	end

	function Coconuts.fieldOpen()
		local stair = GameData.Staircases[GameData.Coconuts.Stairs]
		local steps = stair and LocalPlayer:GetAttribute(stair.Attribute)
		return stair ~= nil and type(steps) == "number" and steps >= stair.StepCount
	end

	function Coconuts.field()
		local model = workspace:FindFirstChild(GameData.Coconuts.Model, true)
		if not model or not model:IsA("Model") then
			return nil, nil
		end
		return model:GetBoundingBox()
	end

	function Coconuts.center()
		local cframe, size = Coconuts.field()
		if not cframe then
			return nil
		end
		return Vector3.new(cframe.Position.X, cframe.Position.Y - size.Y / 2, cframe.Position.Z)
	end

	function Coconuts.radius()
		return GameData.Coconuts.PickRange + GameData.Coconuts.NutSize / 2 + 1
	end

	function Coconuts.canPick()
		if not Coconuts.fieldOpen() then
			return nil
		end
		local _, _, root = getCharacter()
		local cframe, size = Coconuts.field()
		if not root or not cframe then
			return nil
		end
		local offset = cframe:PointToObjectSpace(root.Position)
		local margin = GameData.Coconuts.Margin
		if math.abs(offset.X) <= size.X / 2 + margin and math.abs(offset.Z) <= size.Z / 2 + margin then
			return root
		end
		return nil
	end

	function Coconuts.nearest(outsideOnly)
		local _, _, root = getCharacter()
		if not root then
			return nil
		end
		local radius = Coconuts.radius()
		local bestId, bestDistance = nil, math.huge
		for id, nut in pairs(Coconuts.cache) do
			local dx = nut.Position.X - root.Position.X
			local dz = nut.Position.Z - root.Position.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			local inside = distance <= radius
			if ((outsideOnly and not inside) or (not outsideOnly and inside)) and distance < bestDistance then
				bestId, bestDistance = id, distance
			end
		end
		return bestId
	end

	local Mushrooms = {pots = {}, requested = {}, count = 0}

	function Mushrooms.recount()
		local total = 0
		for _ in pairs(Mushrooms.pots) do
			total = total + 1
		end
		Mushrooms.count = total
	end

	function Mushrooms.apply(entry)
		if type(entry) == "table" and type(entry.Index) == "number" then
			Mushrooms.pots[entry.Index] = {StartAt = entry.StartAt, ReadyAt = entry.ReadyAt, Glow = entry.Glow == true}
			Mushrooms.requested[entry.Index] = nil
		end
	end

	function Mushrooms.onEvent(action, payload)
		if (action == "Grow" or action == "Harvest") and type(payload) == "table" then
			for _, entry in ipairs(payload) do
				Mushrooms.apply(entry)
			end
		elseif action == "Remove" and type(payload) == "number" then
			for index in pairs(Mushrooms.pots) do
				if index > payload then
					Mushrooms.pots[index] = nil
				end
			end
		end
		Mushrooms.recount()
	end

	function Mushrooms.farm()
		return workspace:FindFirstChild(GameData.MushroomFarm.Model)
	end

	function Mushrooms.spot(index)
		local farm = Mushrooms.farm()
		local spots = farm and farm:FindFirstChild(GameData.MushroomFarm.SpotsFolder)
		local spot = spots and spots:FindFirstChild(GameData.MushroomFarm.SpotPrefix .. index)
		if spot and spot:IsA("BasePart") then
			return spot
		end
		return nil
	end

	function Mushrooms.center()
		local farm = Mushrooms.farm()
		local soil = farm and farm:FindFirstChild(GameData.MushroomFarm.SoilPart)
		if soil and soil:IsA("BasePart") then
			return Vector3.new(soil.Position.X, soil.Position.Y + soil.Size.Y / 2, soil.Position.Z)
		end
		return nil
	end

	function Mushrooms.radius()
		return GameData.MushroomFarm.CollectRadius + GameData.GetTreeBonus(LocalPlayer, GameData.Inferred.MushroomRadiusTreeKey) - GameData.MushroomFarm.RadiusMargin
	end

	function Mushrooms.canHarvest()
		if LocalPlayer:GetAttribute(GameData.MushroomFarm.UnlockedAttribute) ~= true then
			return nil
		end
		local _, _, root = getCharacter()
		return root
	end

	function Mushrooms.nearest(outsideOnly)
		local _, _, root = getCharacter()
		if not root then
			return nil
		end
		local now = workspace:GetServerTimeNow()
		local radius = Mushrooms.radius()
		local bestIndex, bestDistance = nil, math.huge
		for index, pot in pairs(Mushrooms.pots) do
			local spot = Mushrooms.spot(index)
			if spot and type(pot.ReadyAt) == "number" and now >= pot.ReadyAt then
				local dx = spot.Position.X - root.Position.X
				local dz = spot.Position.Z - root.Position.Z
				local distance = math.sqrt(dx * dx + dz * dz)
				local inside = distance <= radius and math.abs(spot.Position.Y - root.Position.Y) <= GameData.MushroomFarm.MaxVerticalGap
				if ((outsideOnly and not inside) or (not outsideOnly and inside)) and distance < bestDistance then
					bestIndex, bestDistance = index, distance
				end
			end
		end
		return bestIndex
	end

	local Cars = {cache = {}, count = 0}

	function Cars.recount()
		local total = 0
		for _ in pairs(Cars.cache) do
			total = total + 1
		end
		Cars.count = total
	end

	function Cars.onEvent(action, payload)
		if action == "Spawn" and type(payload) == "table" and type(payload.Id) == "number" and typeof(payload.Position) == "Vector3" then
			Cars.cache[payload.Id] = {Position = payload.Position, Tier = payload.Tier}
		elseif action == "Destroy" and type(payload) == "table" and type(payload.Id) == "number" then
			Cars.cache[payload.Id] = nil
		elseif action == "Clear" then
			Cars.cache = {}
		end
		Cars.recount()
	end

	function Cars.inZone()
		if LocalPlayer:GetAttribute(GameData.Crush.InZoneAttribute) ~= true then
			return nil
		end
		local _, _, root = getCharacter()
		return root
	end

	function Cars.inRange(root)
		local ids = {}
		for id, car in pairs(Cars.cache) do
			if (car.Position - root.Position).Magnitude <= GameData.Crush.HitRadius then
				ids[#ids + 1] = id
				if #ids >= GameData.Crush.MaxHitsPerSwing then
					break
				end
			end
		end
		return ids
	end

	function Cars.nearestOutside()
		local _, _, root = getCharacter()
		if not root then
			return nil
		end
		local bestId, bestDistance = nil, math.huge
		for id, car in pairs(Cars.cache) do
			local distance = (car.Position - root.Position).Magnitude
			if distance > GameData.Crush.HitRadius and distance < bestDistance then
				bestId, bestDistance = id, distance
			end
		end
		return bestId
	end

	function Cars.ensureHammer()
		local character, humanoid = getCharacter()
		if not character then
			return false
		end
		if character:FindFirstChild(GameData.Crush.HammerName) then
			return true
		end
		local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
		local tool = backpack and backpack:FindFirstChild(GameData.Crush.HammerName)
		if tool and humanoid then
			pcall(function()
				humanoid:EquipTool(tool)
			end)
			return character:FindFirstChild(GameData.Crush.HammerName) ~= nil
		end
		return false
	end

	local Actions = {}

	Actions[#Actions + 1] = {
		name = "EggFetch", priority = Priority.Chain, resources = "character",
		enabled = function() return Live.effective("AutoEggs") end,
		canRun = function()
			return Eggs.canCollectNow() ~= nil and Eggs.nearest(false) == nil and Eggs.nearest(true) ~= nil
		end,
		pick = function()
			local id = Eggs.nearest(true)
			return id and {key = tostring(id), id = id} or nil
		end,
		run = function(alive, target)
			local egg = target and Eggs.cache[target.id]
			if egg and alive() then
				Move.to(Vector3.new(egg.Position.X, egg.Position.Y, egg.Position.Z), {cancelled = function() return not alive() end, arrival = math.max(1, GameData.GetCollectRadius(LocalPlayer) - 1)})
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "CoconutFetch", priority = Priority.Chain, resources = "character",
		enabled = function() return Live.effective("AutoCoconut") end,
		canRun = function()
			return Coconuts.canPick() ~= nil and Coconuts.nearest(false) == nil and Coconuts.nearest(true) ~= nil
		end,
		pick = function()
			local id = Coconuts.nearest(true)
			return id and {key = tostring(id), id = id} or nil
		end,
		run = function(alive, target)
			local nut = target and Coconuts.cache[target.id]
			if nut and alive() then
				Move.to(Vector3.new(nut.Position.X, nut.Position.Y, nut.Position.Z), {cancelled = function() return not alive() end, arrival = math.max(1, Coconuts.radius() - 1)})
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "MushroomFetch", priority = Priority.Chain, resources = "character",
		enabled = function() return Live.effective("AutoMushroom") end,
		canRun = function()
			return Mushrooms.canHarvest() ~= nil and Mushrooms.nearest(false) == nil and Mushrooms.nearest(true) ~= nil
		end,
		pick = function()
			local index = Mushrooms.nearest(true)
			return index and {key = tostring(index), index = index} or nil
		end,
		run = function(alive, target)
			local spot = target and Mushrooms.spot(target.index)
			if spot and alive() then
				Move.to(spot.Position - Vector3.new(0, spot.Size.Y / 2, 0), {cancelled = function() return not alive() end, arrival = math.max(1, Mushrooms.radius() - 1)})
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "CrushFetch", priority = Priority.Chain, resources = "character",
		enabled = function() return FarmState.Flags.AutoCrush end,
		canRun = function()
			local root = Cars.inZone()
			return root ~= nil and #Cars.inRange(root) == 0 and Cars.nearestOutside() ~= nil
		end,
		pick = function()
			local id = Cars.nearestOutside()
			return id and {key = tostring(id), id = id} or nil
		end,
		run = function(alive, target)
			local car = target and Cars.cache[target.id]
			if car and alive() then
				Move.to(Vector3.new(car.Position.X, car.Position.Y, car.Position.Z), {cancelled = function() return not alive() end, arrival = math.max(1, GameData.Crush.HitRadius - 1)})
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "Rebirth", priority = Priority.Chain, resources = "character",
		enabled = function() return FarmState.Flags.AutoRebirth and FarmState.Flags.RebirthConfirmed end,
		canRun = function()
			local level = GameData.Rebirth.Levels[Live.rebirths() + 1]
			if not level or Live.currency(GameData.Rebirth.Currency) < level.Cost then
				return false
			end
			if level.RequireBoss then
				local bossId = level.RequireBossId
				local boss = GameData.Boss
				if bossId and bossId ~= boss.Id then
					return false
				end
				local value = LocalPlayer:GetAttribute(boss.LevelAttribute)
				return type(value) == "number" and value >= level.RequireBoss
			end
			return true
		end,
		pick = function() return {key = "rebirth"} end,
		run = function(alive)
			if alive() then
				local ok, result = Gate.call("Rebirth")
				if ok and result == true then
					notify("Rebirth", "Rebirth completed")
				end
			end
		end,
	}

	local Remote = {backoff = {}, boost = {spinning = false, nextAt = 0}}

	function Remote.boardUsable(board)
		if not board.Upgrades or not GameData.Currencies[board.Currency] then
			return false
		end
		if board.Unlock and not Live.unlocked(board.Unlock) then
			return false
		end
		return true
	end

	function Remote.bestUpgrade()
		local selected = FarmState.Selections.UpgradeTargets
		local anySelected = next(selected) ~= nil
		local bestId, bestCost = nil, math.huge
		for _, board in ipairs(GameData.Boards) do
			if Remote.boardUsable(board) then
				for _, upgradeId in ipairs(board.Upgrades) do
					local definition = GameData.UpgradeById[upgradeId]
					if definition and (not anySelected or selected[upgradeId]) and (Remote.backoff["u" .. upgradeId] or 0) < os.clock() then
						local level = Live.level(upgradeId)
						if level < definition.MaxLevel then
							local cost = GameData.GetUpgradeCost(definition, level)
							if cost <= Live.currency(board.Currency) and cost < bestCost then
								bestId, bestCost = upgradeId, cost
							end
						end
					end
				end
			end
		end
		return bestId
	end

	function Remote.bestTreeNode()
		local bestId, bestCost = nil, math.huge
		for _, node in ipairs(GameData.TreeNodes) do
			if not Live.ownsNode(node.Id) and (node.Requires == nil or Live.ownsNode(node.Requires)) and (Remote.backoff["t" .. node.Id] or 0) < os.clock() then
				if GameData.Currencies[node.Currency] and node.Cost <= Live.currency(node.Currency) and node.Cost < bestCost then
					bestId, bestCost = node.Id, node.Cost
				end
			end
		end
		return bestId
	end

	function Remote.bestUnlock()
		for _, entry in ipairs(GameData.Unlocks) do
			if entry.Cost and entry.Currency and not Live.unlocked(entry.Id) and (Remote.backoff["k" .. entry.Id] or 0) < os.clock() then
				if Live.currency(entry.Currency) >= entry.Cost then
					return entry.Id
				end
			end
		end
		return nil
	end

	setLoop("EggCollect", function() return Live.effective("AutoEggs") end, function()
		return math.max(FarmState.Numbers.EggDelay, RemoteSchema.CollectEgg.minInterval) + math.random() * 0.1
	end, function()
		local root = Eggs.canCollectNow()
		if not root then
			return
		end
		local radius = GameData.GetCollectRadius(LocalPlayer)
		local sent = 0
		for id, egg in pairs(Eggs.cache) do
			local dx = egg.Position.X - root.Position.X
			local dz = egg.Position.Z - root.Position.Z
			local stamp = Eggs.requested[id]
			if dx * dx + dz * dz <= radius * radius and (not stamp or os.clock() - stamp > 2) then
				Eggs.requested[id] = os.clock()
				Gate.call("CollectEgg", id)
				sent = sent + 1
				if sent >= 3 then
					return
				end
			end
		end
	end)

	setLoop("CoconutPick", function() return Live.effective("AutoCoconut") end, function()
		return math.max(FarmState.Numbers.CoconutDelay, RemoteSchema.CoconutPick.minInterval) + math.random() * 0.1
	end, function()
		local root = Coconuts.canPick()
		if not root then
			return
		end
		local radius = Coconuts.radius()
		local sent = 0
		for id, nut in pairs(Coconuts.cache) do
			local dx = nut.Position.X - root.Position.X
			local dz = nut.Position.Z - root.Position.Z
			local stamp = Coconuts.requested[id]
			if dx * dx + dz * dz <= radius * radius and (not stamp or os.clock() - stamp > 2) then
				Coconuts.requested[id] = os.clock()
				Gate.call("CoconutPick", "Pick", id)
				sent = sent + 1
				if sent >= 4 then
					return
				end
			end
		end
	end)

	setLoop("MushroomHarvest", function() return Live.effective("AutoMushroom") end, function()
		return math.max(FarmState.Numbers.MushroomDelay, RemoteSchema.MushroomHarvest.minInterval) + math.random() * 0.1
	end, function()
		local root = Mushrooms.canHarvest()
		if not root then
			return
		end
		local now = workspace:GetServerTimeNow()
		local radius = Mushrooms.radius()
		local sent = 0
		for index, pot in pairs(Mushrooms.pots) do
			local spot = Mushrooms.spot(index)
			local stamp = Mushrooms.requested[index]
			if spot and type(pot.ReadyAt) == "number" and now >= pot.ReadyAt and (not stamp or os.clock() - stamp > 1.5) then
				local dx = spot.Position.X - root.Position.X
				local dz = spot.Position.Z - root.Position.Z
				if dx * dx + dz * dz <= radius * radius and math.abs(spot.Position.Y - root.Position.Y) <= GameData.MushroomFarm.MaxVerticalGap then
					Mushrooms.requested[index] = os.clock()
					Gate.call("MushroomHarvest", "Harvest", index)
					sent = sent + 1
					if sent >= 4 then
						return
					end
				end
			end
		end
	end)

	setLoop("CrushSwing", function() return FarmState.Flags.AutoCrush end, function()
		return math.max(FarmState.Numbers.CrushDelay, RemoteSchema.CarSwing.minInterval)
	end, function()
		local root = Cars.inZone()
		if not root then
			return
		end
		if not Cars.ensureHammer() then
			notifyOnce("nohammer", "Crush", "CrushHammer was not found in the character or backpack")
			return
		end
		local ids = Cars.inRange(root)
		if #ids == 0 then
			return
		end
		Gate.call("CarSwing", "Swing")
		task.wait(GameData.Crush.SwingDuration * GameData.Crush.HitPhase)
		if FarmState.Flags.AutoCrush and Cars.inZone() then
			Gate.call("CarHit", "Hit", ids)
		end
	end)

	local function titleSetById(setId)
		for _, definition in ipairs(GameData.Titles.Sets) do
			if definition.Id == setId then
				return definition
			end
		end
		return nil
	end

	local function titleSetUnlocked(definition)
		if definition.Unlock and not Live.unlocked(definition.Unlock) then
			return false
		end
		if definition.Stairs then
			local stair = GameData.Staircases[definition.Stairs]
			local steps = stair and LocalPlayer:GetAttribute(stair.Attribute)
			if not stair or type(steps) ~= "number" or steps < stair.StepCount then
				return false
			end
		end
		if definition.Rebirths and Live.rebirths() < definition.Rebirths then
			return false
		end
		return true
	end

	setLoop("TitleRoll", function() return FarmState.Flags.AutoTitle end, function()
		return math.max(FarmState.Numbers.TitleDelay, RemoteSchema.RollTitle.minInterval)
	end, function()
		local definition = titleSetById(FarmState.Selections.TitleSet)
		if not definition or not titleSetUnlocked(definition) or Live.currency(definition.Currency) < definition.RollCost then
			return
		end
		local ok, success = Gate.call("RollTitle", definition.Id)
		if not ok or success == false then
			FarmState.Numbers.TitleDelay = math.max(FarmState.Numbers.TitleDelay, 3)
		end
	end)

	setLoop("FountainBoost", function() return Live.effective("AutoFountain") end, function() return 0.2 end, function()
		local boost = Remote.boost
		local spinning = LocalPlayer:GetAttribute(GameData.Fountain.SpinningAttribute) == true
		local now = os.clock()
		if spinning and not boost.spinning then
			boost.nextAt = now + GameData.Fountain.Boost.FirstDelay + GameData.Inferred.FountainBoostFireOffset
		end
		boost.spinning = spinning
		if spinning and now >= boost.nextAt then
			boost.nextAt = now + GameData.Fountain.Boost.Interval
			Gate.call("FountainBoost")
		end
	end)

	setLoop("BuyUpgrades", function() return Live.effective("AutoUpgrades") end, function()
		return math.max(FarmState.Numbers.PurchaseDelay, RemoteSchema.PurchaseUpgrade.minInterval)
	end, function()
		local upgradeId = Remote.bestUpgrade()
		if not upgradeId then
			return
		end
		local ok, result = Gate.call("PurchaseUpgrade", upgradeId, FarmState.Selections.UpgradeMode)
		if not ok or not result then
			Remote.backoff["u" .. upgradeId] = os.clock() + 15
		end
	end)

	setLoop("BuyTree", function() return Live.effective("AutoTree") end, function()
		return math.max(FarmState.Numbers.PurchaseDelay, RemoteSchema.PurchaseTreeNode.minInterval)
	end, function()
		local nodeId = Remote.bestTreeNode()
		if not nodeId then
			return
		end
		local ok, result = Gate.call("PurchaseTreeNode", nodeId)
		if not ok or not result then
			Remote.backoff["t" .. nodeId] = os.clock() + 60
		end
	end)

	setLoop("BuyUnlocks", function() return Live.effective("AutoUnlocks") end, function()
		return math.max(FarmState.Numbers.PurchaseDelay, RemoteSchema.PurchaseUnlock.minInterval)
	end, function()
		local unlockId = Remote.bestUnlock()
		if not unlockId then
			return
		end
		local ok, result = Gate.call("PurchaseUnlock", unlockId)
		if not ok or not result then
			Remote.backoff["k" .. unlockId] = os.clock() + 60
		end
	end)

	local Auto = {
		registry = {Proximity = {}, Touch = {}}, nextAt = {}, fails = {}, dirty = true, scopeRoot = nil,
		scopeType = "Workspace", signature = "", elements = {Proximity = {}, Touch = {}}, sections = {},
		building = false, cursor = 0, listeners = {}, scopeConnections = {}, current = "None", state = "Idle",
		note = "",
	}

	function Auto.getScope()
		if GameData.Base.HasPerPlayerBases then
			return nil, "Waiting for own base"
		end
		for _, child in ipairs(workspace:GetChildren()) do
			if child ~= LocalPlayer.Character and (child:IsA("Folder") or child:IsA("Model")) then
				local own = child:FindFirstChild(LocalPlayer.Name)
				if own and own ~= LocalPlayer.Character and not own:FindFirstChildOfClass("Humanoid") and own:GetAttribute("Owner") ~= nil then
					GameData.Inferred.Base = {Container = child:GetFullName(), Rule = "child named after the local player with an Owner attribute"}
					return own, "Own Base"
				end
			end
		end
		return workspace, "Workspace"
	end

	function Auto.excluded(instance)
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			if character and instance:IsDescendantOf(character) then
				return true
			end
		end
		return false
	end

	function Auto.register(instance)
		local kind, path, holder = nil, nil, nil
		if instance:IsA("ProximityPrompt") then
			kind, path, holder = "Proximity", instance:GetFullName(), instance
		elseif (instance:IsA("TouchTransmitter") or instance.Name == "TouchInterest") and instance.Parent and instance.Parent:IsA("BasePart") then
			kind, path, holder = "Touch", instance.Parent:GetFullName(), instance.Parent
		end
		if not kind or Auto.excluded(instance) then
			return
		end
		local entry = Auto.registry[kind][path]
		if not entry then
			entry = {instances = {}, active = true}
			Auto.registry[kind][path] = entry
		end
		if not table.find(entry.instances, holder) then
			entry.instances[#entry.instances + 1] = holder
		end
		entry.active = true
		Auto.dirty = true
	end

	function Auto.unregister(instance)
		for _, kind in ipairs({"Proximity", "Touch"}) do
			for _, entry in pairs(Auto.registry[kind]) do
				for index = #entry.instances, 1, -1 do
					local holder = entry.instances[index]
					if holder == instance or (kind == "Touch" and instance.Parent == holder and (instance:IsA("TouchTransmitter") or instance.Name == "TouchInterest")) then
						table.remove(entry.instances, index)
						Auto.dirty = true
					end
				end
				entry.active = #entry.instances > 0
			end
		end
	end

	function Auto.rescope()
		local root, scopeType = Auto.getScope()
		Auto.scopeType = scopeType
		if root == Auto.scopeRoot then
			return
		end
		for _, connection in ipairs(Auto.scopeConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		Auto.scopeConnections = {}
		Auto.registry = {Proximity = {}, Touch = {}}
		Auto.signature = ""
		Auto.scopeRoot = root
		Auto.dirty = true
		if not root then
			return
		end
		Auto.scopeConnections[#Auto.scopeConnections + 1] = root.DescendantAdded:Connect(Auto.register)
		Auto.scopeConnections[#Auto.scopeConnections + 1] = root.DescendantRemoving:Connect(Auto.unregister)
		task.spawn(function()
			local descendants = root:GetDescendants()
			for index, instance in ipairs(descendants) do
				if Core.unloaded or Auto.scopeRoot ~= root then
					return
				end
				pcall(Auto.register, instance)
				if index % 400 == 0 then
					task.wait()
				end
			end
		end)
	end
	onCleanup(function()
		for _, connection in ipairs(Auto.scopeConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
	end)

	function Auto.sortedPaths(kind)
		local paths = {}
		for path, entry in pairs(Auto.registry[kind]) do
			if entry.active then
				paths[#paths + 1] = path
			end
		end
		table.sort(paths)
		while #paths > MaxAutoElements do
			table.remove(paths)
		end
		return paths
	end

	function Auto.names(kind, paths)
		local label = kind == "Proximity" and "Proximity: " or "Touch: "
		local function parentOf(path)
			local holder = Auto.registry[kind][path].instances[1]
			if kind == "Proximity" then
				return holder and holder.Parent
			end
			return holder
		end
		local base, counts = {}, {}
		for _, path in ipairs(paths) do
			local parent = parentOf(path)
			base[path] = label .. (parent and parent.Name or "Unknown")
			counts[base[path]] = (counts[base[path]] or 0) + 1
		end
		local result, secondCounts = {}, {}
		for _, path in ipairs(paths) do
			local name = base[path]
			if counts[name] > 1 then
				local parent = parentOf(path)
				local grand = parent and parent.Parent
				name = name .. " (" .. (grand and grand.Name or "Unknown") .. ")"
			end
			result[path] = name
			secondCounts[name] = (secondCounts[name] or 0) + 1
		end
		local used = {}
		for _, path in ipairs(paths) do
			local name = result[path]
			if secondCounts[name] > 1 then
				used[name] = (used[name] or 0) + 1
				if used[name] > 1 then
					result[path] = name .. " #" .. used[name]
				end
			end
		end
		return result
	end

	function Auto.valid(kind, holder)
		if typeof(holder) ~= "Instance" or not holder.Parent or not Auto.scopeRoot or not holder:IsDescendantOf(Auto.scopeRoot) then
			return false
		end
		if kind == "Proximity" then
			return holder.Enabled
		end
		return holder.CanTouch ~= false
	end

	function Auto.position(kind, holder)
		local target = kind == "Proximity" and holder.Parent or holder
		if target:IsA("BasePart") then
			return target.Position
		elseif target:IsA("Attachment") then
			return target.WorldPosition
		elseif target:IsA("Model") then
			return target:GetPivot().Position
		end
		return nil
	end

	function Auto.interactOne(alive, kind, holder)
		local _, _, root = getCharacter()
		local position = Auto.position(kind, holder)
		if not root or not position then
			return false
		end
		local reach = 8
		if kind == "Proximity" then
			reach = math.max(1, math.min(holder.MaxActivationDistance - 1, 8))
		end
		if (root.Position - position).Magnitude > reach then
			Move.to(position, {arrival = math.max(1, reach - 1), cancelled = function() return not alive() end})
			_, _, root = getCharacter()
			if not root or not alive() then
				return false
			end
		end
		if kind == "Proximity" then
			if typeof(fireproximityprompt) ~= "function" then
				return false
			end
			local hold = holder.HoldDuration
			if hold > 0 then
				local began = pcall(function()
					holder:InputHoldBegin()
				end)
				local waited = 0
				while began and waited < hold + 0.15 and alive() do
					task.wait(0.05)
					waited = waited + 0.05
				end
				pcall(function()
					holder:InputHoldEnd()
				end)
				return began and alive()
			end
			return (pcall(fireproximityprompt, holder))
		end
		if typeof(firetouchinterest) == "function" then
			local ok = pcall(function()
				firetouchinterest(root, holder, 0)
				task.wait(0.1)
				firetouchinterest(root, holder, 1)
			end)
			return ok
		end
		notifyOnce("notouch", "Executor", "firetouchinterest is not available, moving onto the part instead")
		return Move.to(position, {cancelled = function() return not alive() end})
	end

	function Auto.pick()
		local keys = {}
		for _, kind in ipairs({"Proximity", "Touch"}) do
			for path, entry in pairs(Auto.registry[kind]) do
				local key = kind .. "|" .. path
				if entry.active and FarmState.AutoTargets[key] and (Auto.nextAt[key] or 0) <= os.clock() then
					for _, holder in ipairs(entry.instances) do
						if Auto.valid(kind, holder) then
							keys[#keys + 1] = {key = key, kind = kind, path = path, entry = entry}
							break
						end
					end
				end
			end
		end
		if #keys == 0 then
			return nil
		end
		table.sort(keys, function(a, b) return a.key < b.key end)
		Auto.cursor = Auto.cursor % #keys + 1
		return keys[Auto.cursor]
	end

	Actions[#Actions + 1] = {
		name = "AutoInteract", priority = Priority.Auto, resources = "character",
		enabled = function() return typeof(Auto.scopeRoot) == "Instance" end,
		canRun = function() return Auto.nextTarget ~= nil end,
		pick = function() return Auto.nextTarget end,
		run = function(alive, target)
			if not target then
				return
			end
			Auto.current = target.path
			Auto.state = "Interacting"
			local successCount = 0
			for index, holder in ipairs(target.entry.instances) do
				if index > 6 or not alive() then
					break
				end
				if Auto.valid(target.kind, holder) and Auto.interactOne(alive, target.kind, holder) then
					successCount = successCount + 1
				end
			end
			local cooldown = FarmState.Numbers.TargetCooldown
			if successCount > 0 then
				Auto.fails[target.key] = 0
			else
				Auto.fails[target.key] = (Auto.fails[target.key] or 0) + 1
				if Auto.fails[target.key] >= 3 then
					cooldown = math.max(cooldown, 60)
					Auto.fails[target.key] = 0
					Auto.note = "Skipped failing target: " .. target.path
				end
			end
			Auto.nextAt[target.key] = os.clock() + cooldown
			Auto.state = "Idle"
		end,
	}

	local Orchestrator = {cursor = 0}

	function Orchestrator.step()
		Auto.nextTarget = Auto.pick()
		Orchestrator.cursor = Orchestrator.cursor + 1
		local ordered = {}
		for index, action in ipairs(Actions) do
			ordered[#ordered + 1] = {action = action, order = (index + Orchestrator.cursor) % #Actions}
		end
		table.sort(ordered, function(a, b)
			if a.action.priority ~= b.action.priority then
				return a.action.priority > b.action.priority
			end
			return a.order < b.order
		end)
		for _, item in ipairs(ordered) do
			local action = item.action
			local ok, ready = pcall(function()
				return action.enabled() and action.canRun()
			end)
			if ok and ready then
				local target = action.pick()
				local key = target and target.key or ""
				if not Seq.has(action.name, key) then
					Seq.submit({
						owner = action.name, key = key, priority = action.priority, timeout = 40,
						run = function(alive)
							action.run(alive, target)
						end,
					})
				end
			end
		end
	end

	setLoop("FarmOrchestrator", nil, function() return 0.3 end, Orchestrator.step)
	setLoop("ActionSequencer", nil, function() return 0.1 end, Seq.step)
	setLoop("AutoScan", nil, function() return 1.5 end, function()
		Auto.rescope()
	end)

	local Stats = {dirty = true, leaderParagraph = nil, attributeParagraph = nil, folderConnections = {}, folder = nil}

	function Stats.bind(folder)
		for _, connection in ipairs(Stats.folderConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		Stats.folderConnections = {}
		Stats.folder = folder
		Stats.dirty = true
		local function watch(child)
			if child:IsA("ValueBase") then
				Stats.folderConnections[#Stats.folderConnections + 1] = child.Changed:Connect(function()
					Stats.dirty = true
				end)
			end
			Stats.dirty = true
		end
		Stats.folderConnections[#Stats.folderConnections + 1] = folder.ChildAdded:Connect(watch)
		Stats.folderConnections[#Stats.folderConnections + 1] = folder.ChildRemoved:Connect(function()
			Stats.dirty = true
		end)
		for _, child in ipairs(folder:GetChildren()) do
			watch(child)
		end
	end
	onCleanup(function()
		for _, connection in ipairs(Stats.folderConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
	end)

	function Stats.render()
		local leaderLines = {}
		if Stats.folder and Stats.folder.Parent then
			for _, child in ipairs(Stats.folder:GetChildren()) do
				if child:IsA("ValueBase") then
					leaderLines[#leaderLines + 1] = {child.Name, formatValue(child.Value)}
				end
			end
		end
		local attributeLines = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			attributeLines[#attributeLines + 1] = {name, formatValue(value)}
		end
		local function build(lines)
			if #lines == 0 then
				return "No data"
			end
			table.sort(lines, function(a, b) return a[1] < b[1] end)
			local out = {}
			for _, line in ipairs(lines) do
				out[#out + 1] = line[1] .. ": " .. line[2]
			end
			return table.concat(out, "\n")
		end
		if Stats.leaderParagraph then
			pcall(function()
				Stats.leaderParagraph:SetContent(build(leaderLines))
			end)
		end
		if Stats.attributeParagraph then
			pcall(function()
				Stats.attributeParagraph:SetContent(build(attributeLines))
			end)
		end
	end

	track(LocalPlayer.AttributeChanged:Connect(function()
		Stats.dirty = true
	end))
	track(LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			Stats.bind(child)
		end
	end))
	setLoop("StatisticsRefresh", nil, function() return 0.75 end, function()
		if Stats.dirty then
			Stats.dirty = false
			Stats.render()
		end
	end)

	local Goal = {}

	function Goal.compute()
		local lines = {}
		local level = GameData.Rebirth.Levels[Live.rebirths() + 1]
		if level then
			local have = Live.currency(GameData.Rebirth.Currency)
			local text = "Rebirth " .. (Live.rebirths() + 1) .. ": cost " .. formatNumber(level.Cost) .. ", have " .. formatNumber(have) .. ", remaining " .. formatNumber(math.max(0, level.Cost - have))
			if level.RequireBoss then
				local bossLevel = LocalPlayer:GetAttribute(GameData.Boss.LevelAttribute)
				text = text .. ", boss level " .. formatValue(bossLevel or 0) .. "/" .. level.RequireBoss
			end
			lines[#lines + 1] = text
		else
			lines[#lines + 1] = "Rebirth: no further level in captured data"
		end
		local nodeId = nil
		local nodeCost = math.huge
		for _, node in ipairs(GameData.TreeNodes) do
			if not Live.ownsNode(node.Id) and (node.Requires == nil or Live.ownsNode(node.Requires)) and node.Cost < nodeCost and GameData.Currencies[node.Currency] then
				nodeId, nodeCost = node.Id, node.Cost
			end
		end
		if nodeId then
			local node = GameData.TreeNodeById[nodeId]
			local have = Live.currency(node.Currency)
			lines[#lines + 1] = "Tree: " .. node.Name .. " (" .. node.Id .. ") cost " .. formatNumber(node.Cost) .. " " .. node.Currency .. ", have " .. formatNumber(have) .. ", remaining " .. formatNumber(math.max(0, node.Cost - have))
		end
		local upgradeId, upgradeCost = nil, math.huge
		for _, board in ipairs(GameData.Boards) do
			if Remote.boardUsable(board) then
				for _, id in ipairs(board.Upgrades) do
					local definition = GameData.UpgradeById[id]
					if definition and Live.level(id) < definition.MaxLevel then
						local cost = GameData.GetUpgradeCost(definition, Live.level(id))
						if cost < upgradeCost then
							upgradeId, upgradeCost = id, cost
						end
					end
				end
			end
		end
		if upgradeId then
			local definition = GameData.UpgradeById[upgradeId]
			local currencyId = GameData.Boards[1].Currency
			for _, board in ipairs(GameData.Boards) do
				if board.Upgrades and table.find(board.Upgrades, upgradeId) then
					currencyId = board.Currency
				end
			end
			local have = Live.currency(currencyId)
			lines[#lines + 1] = "Upgrade: " .. definition.DisplayName .. " level " .. Live.level(upgradeId) .. " cost " .. formatNumber(upgradeCost) .. " " .. currencyId .. ", have " .. formatNumber(have) .. ", remaining " .. formatNumber(math.max(0, upgradeCost - have))
		end
		for _, stairId in ipairs({"Intro", "Eggs", "Fountain", "Tree", "Titles", "Boss", "Mushroom", "MushroomFountain", "MushroomTree", "Merchant", "Special", "King", "Jungle", "CoconutFountain", "JungleTitles", "JungleTree", "RuneTemple", "GorillaKing", "XmasBoss"}) do
			local stair = GameData.Staircases[stairId]
			local steps = stair and LocalPlayer:GetAttribute(stair.Attribute) or 0
			if stair and type(steps) == "number" and steps < stair.StepCount then
				local nextStep = steps + 1
				local cost = GameData.GetStairCost(stairId, nextStep)
				local have = Live.currency(stair.Currency)
				local text = "Stairs " .. stairId .. " step " .. nextStep .. "/" .. stair.StepCount .. ": cost " .. formatNumber(cost) .. " " .. stair.Currency .. ", have " .. formatNumber(have) .. ", remaining " .. formatNumber(math.max(0, cost - have))
				local requirement = stair.Requirements and stair.Requirements[nextStep]
				if requirement and requirement.Rebirths then
					text = text .. ", requires " .. requirement.Rebirths .. " rebirth(s)"
				end
				lines[#lines + 1] = text
				break
			end
		end
		return table.concat(lines, "\n")
	end

	local function debounced(fn)
		local last = 0
		return function(...)
			if os.clock() - last < 0.5 then
				return
			end
			last = os.clock()
			fn(...)
		end
	end

	local function setup()
		local nextGoalParagraph, farmStatusParagraph, autoScopeParagraph
		local function addTab(name, description)
			local tab = Gui:CreateTab({Name = name, Description = description})
			Handle.Tabs[#Handle.Tabs + 1] = tab
			Handle.Tab = Handle.Tab or tab
			return tab
		end
		local function addToggle(tab, spec)
			local object = tab:CreateToggle({
				Name = spec.name, Description = spec.description, Flag = FlagPrefix .. spec.flag,
				CurrentValue = spec.default or false,
				Callback = function(state)
					state = state and true or false
					if spec.apply then
						spec.apply(state)
					end
					if spec.owner and not state then
						Seq.removeOwner(spec.owner)
					end
				end,
			})
			if spec.register then
				Toggles[spec.flag] = object
			end
			return object
		end
		local function flagToggle(tab, name, description, flagName, owner, register)
			return addToggle(tab, {
				name = name, description = description, flag = flagName, owner = owner, register = register ~= false,
				apply = function(state) FarmState.Flags[flagName] = state end,
			})
		end

		local statsTab = addTab("Statistics", "Live leaderstats and player attributes")
		statsTab:CreateSection({Name = "Live Data", Description = "Read-only values refreshed about once per second"})
		local _, _, _, leaderController = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
		local _, _, _, attributeController = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
		Stats.leaderParagraph, Stats.attributeParagraph = leaderController, attributeController
		Stats.dirty = true

		local farmTab = addTab("Auto Farm", "Egg collection and fountain boost")
		farmTab:CreateSection({Name = "Master", Description = "Follows the earn, spend, unlock chain using the same flags as the individual toggles"})
		flagToggle(farmTab, "Auto Progress", "Turns on eggs, fountain, upgrades, tree nodes and unlocks together. Rebirth stays a separate toggle", "Master", nil)
		farmTab:CreateSection({Name = "Eggs", Description = "Collects eggs inside the egg zone from the live EggEvent cache"})
		flagToggle(farmTab, "Auto Collect Eggs", "Walks to the nearest egg outside the collect radius and fires CollectEgg for eggs inside it", "AutoEggs", "EggFetch")
		farmTab:CreateSlider({
			Name = "Egg Loop Delay", Description = "Seconds between CollectEgg checks, never below the remote minimum interval",
			Range = {0.1, 2}, Increment = 0.05, CurrentValue = 0.3, Suffix = "s", Flag = FlagPrefix .. "EggDelay",
			Callback = function(value) FarmState.Numbers.EggDelay = value end,
		})
		farmTab:CreateSection({Name = "Fountain", Description = "Fires FountainBoost in the boost window while the fountain is spinning"})
		flagToggle(farmTab, "Auto Fountain Boost", "Fires FountainBoost while the Spinning attribute is true. Stand inside the fountain zone for spins to run", "AutoFountain", nil)
		farmTab:CreateSection({Name = "Coconuts", Description = "Picks coconuts inside the coconut field once the Jungle stairs are finished"})
		flagToggle(farmTab, "Auto Pick Coconuts", "Walks to the nearest coconut outside the pick radius and fires CoconutRequest Pick for coconuts inside it. The game throws the ball itself", "AutoCoconut", "CoconutFetch")
		farmTab:CreateSlider({
			Name = "Coconut Loop Delay", Description = "Seconds between coconut pick checks, never below the remote minimum interval",
			Range = {0.1, 2}, Increment = 0.05, CurrentValue = 0.3, Suffix = "s", Flag = FlagPrefix .. "CoconutDelay",
			Callback = function(value) FarmState.Numbers.CoconutDelay = value end,
		})
		farmTab:CreateSection({Name = "Mushrooms", Description = "Harvests ripe mushroom pots in the farm once the farm is open"})
		flagToggle(farmTab, "Auto Harvest Mushrooms", "Walks to ripe pots outside the harvest radius and fires MushroomFarmRequest Harvest for pots inside it", "AutoMushroom", "MushroomFetch")
		farmTab:CreateSlider({
			Name = "Mushroom Loop Delay", Description = "Seconds between harvest checks, never below the remote minimum interval",
			Range = {0.1, 2}, Increment = 0.05, CurrentValue = 0.3, Suffix = "s", Flag = FlagPrefix .. "MushroomDelay",
			Callback = function(value) FarmState.Numbers.MushroomDelay = value end,
		})
		farmTab:CreateSection({Name = "Status", Description = "Current orchestrator state"})
		local _, _, _, statusController = farmTab:CreateParagraph({Title = "Farm Status", Content = "No data"})
		farmStatusParagraph = statusController

		local shopTab = addTab("Shop and Upgrades", "Board upgrades, tree nodes and unlocks")
		shopTab:CreateSection({Name = "Upgrades", Description = "Buys the cheapest affordable selected upgrade from unlocked boards"})
		flagToggle(shopTab, "Auto Buy Upgrades", "Calls PurchaseUpgrade with the upgrade id and the selected mode when the cost is affordable", "AutoUpgrades", nil)
		local upgradeIds = {}
		for _, definition in ipairs(GameData.Upgrades) do
			upgradeIds[#upgradeIds + 1] = definition.Id
		end
		shopTab:CreateDropdown({
			Name = "Upgrade Targets", Description = "Upgrades to buy. Selecting none means every upgrade on unlocked boards",
			Options = upgradeIds, CurrentOption = upgradeIds[1], MultipleOptions = true, Flag = FlagPrefix .. "UpgradeTargets",
			Callback = function(selection)
				local copy = {}
				if type(selection) == "table" then
					for key, value in pairs(selection) do
						if value == true then
							copy[key] = true
						end
					end
				end
				FarmState.Selections.UpgradeTargets = copy
			end,
		})
		shopTab:CreateDropdown({
			Name = "Upgrade Buy Mode", Description = "One buys a single level, Max buys as many levels as the server allows",
			Options = GameData.Inferred.UpgradeBuyModes, CurrentOption = "One", Flag = FlagPrefix .. "UpgradeMode",
			Callback = function(option)
				if type(option) == "string" then
					FarmState.Selections.UpgradeMode = option
				end
			end,
		})
		shopTab:CreateSlider({
			Name = "Purchase Delay", Description = "Seconds between purchase attempts, never below the remote minimum interval",
			Range = {0.3, 10}, Increment = 0.1, CurrentValue = 1, Suffix = "s", Flag = FlagPrefix .. "PurchaseDelay",
			Callback = function(value) FarmState.Numbers.PurchaseDelay = value end,
		})
		shopTab:CreateSection({Name = "Tree and Unlocks", Description = "Tree nodes need their parent node owned; unlocks need their listed cost"})
		flagToggle(shopTab, "Auto Buy Tree Nodes", "Calls PurchaseTreeNode for the cheapest affordable node whose parent is owned", "AutoTree", nil)
		flagToggle(shopTab, "Auto Buy Unlocks", "Calls PurchaseUnlock for unlock entries that list a currency and cost", "AutoUnlocks", nil)
		shopTab:CreateSection({Name = "Titles", Description = "Rolls titles in the selected set when it is unlocked and the roll cost is affordable"})
		flagToggle(shopTab, "Auto Roll Titles", "Calls RollTitle with the selected set id. It spends the set currency every roll, so it is not part of Auto Progress", "AutoTitle", nil)
		local titleSetIds = {}
		for _, definition in ipairs(GameData.Titles.Sets) do
			titleSetIds[#titleSetIds + 1] = definition.Id
		end
		shopTab:CreateDropdown({
			Name = "Title Set", Description = "Set rolled by Auto Roll Titles: Village, Jungle or Christmas",
			Options = titleSetIds, CurrentOption = "Village", Flag = FlagPrefix .. "TitleSet",
			Callback = function(option)
				if type(option) == "string" then
					FarmState.Selections.TitleSet = option
				end
			end,
		})
		shopTab:CreateSlider({
			Name = "Title Roll Delay", Description = "Seconds between title rolls, never below the remote minimum interval",
			Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Suffix = "s", Flag = FlagPrefix .. "TitleDelay",
			Callback = function(value) FarmState.Numbers.TitleDelay = value end,
		})
		shopTab:CreateSection({Name = "Experimental", Description = "Warning: stair purchase arguments and step position are not fully verified in the files"})
		addToggle(shopTab, {
			name = "Auto Stairs", description = "Unverified: needs more data. Turning it on only sends a notification", flag = "AutoStairs", register = true,
			apply = function(state)
				FarmState.Flags.AutoStairs = false
				if state then
					notifyOnce("stairs", "Unverified", "Unverified: needs more data")
				end
			end,
		})

		local progressTab = addTab("Rebirth and Progress", "Next goal and rebirth control")
		progressTab:CreateSection({Name = "Next Goal", Description = "Computed live from GameData formulas"})
		local _, _, _, goalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
		nextGoalParagraph = goalController
		progressTab:CreateSection({Name = "Rebirth", Description = "Rebirth resets progress; it needs the listed cost and boss requirement"})
		addToggle(progressTab, {
			name = "Auto Rebirth", description = "Rebirths automatically when cost and boss requirement are met. Irreversible, asks for confirmation", flag = "AutoRebirth", register = true,
			apply = function(state)
				if not state then
					FarmState.Flags.AutoRebirth = false
					FarmState.Flags.RebirthConfirmed = false
					return
				end
				FarmState.Flags.AutoRebirth = true
				if not FarmState.Flags.RebirthConfirmed then
					pcall(function()
						Gui:ConfirmationAction({
							Title = "Auto Rebirth", Message = "Rebirth resets progress each time it runs. Enable it?",
							ConfirmText = "Enable", CancelText = "Cancel",
							OnConfirm = function() FarmState.Flags.RebirthConfirmed = true end,
							OnCancel = function()
								FarmState.Flags.AutoRebirth = false
								if Toggles.AutoRebirth then
									Toggles.AutoRebirth:Set(false)
								end
							end,
						})
					end)
				end
			end,
			owner = "Rebirth",
		})
		progressTab:CreateButton({
			Name = "Rebirth Now", Description = "Submits one rebirth job after confirmation when the requirements are met", Interact = "Rebirth",
			Callback = debounced(function()
				pcall(function()
					Gui:ConfirmationAction({
						Title = "Rebirth", Message = "Rebirth now? Progress resets.", ConfirmText = "Rebirth", CancelText = "Cancel",
						OnConfirm = function()
							local level = GameData.Rebirth.Levels[Live.rebirths() + 1]
							if not level or Live.currency(GameData.Rebirth.Currency) < level.Cost then
								notify("Rebirth", "Requirements not met")
								return
							end
							Seq.submit({owner = "ManualRebirth", key = "rebirth", priority = Priority.Manual, timeout = 20, run = function(alive)
								if alive() then
									Gate.call("Rebirth")
								end
							end})
						end,
					})
				end)
			end),
		})

		local combatTab = addTab("Combat", "Crush cars and boss fights")
		combatTab:CreateSection({Name = "Crush Cars", Description = "Warning: swing and hit arguments are seen in the spy log; server checks are not in the files"})
		flagToggle(combatTab, "Auto Crush Cars", "Needs the crush zone. Equips CrushHammer, walks to cars, fires CarRequest Swing then Hit with up to three car ids within the hit radius", "AutoCrush", "CrushFetch")
		combatTab:CreateSlider({
			Name = "Crush Loop Delay", Description = "Seconds between swings, never below the swing duration",
			Range = {0.66, 3}, Increment = 0.02, CurrentValue = 0.7, Suffix = "s", Flag = FlagPrefix .. "CrushDelay",
			Callback = function(value) FarmState.Numbers.CrushDelay = value end,
		})
		combatTab:CreateSection({Name = "Boss", Description = "Warning: arena, weapon and start rules for BossRequest are not in the files"})
		addToggle(combatTab, {
			name = "Auto Boss", description = "Unverified: needs more data. BossRequest Start with a boss id then Swing needs arena and weapon rules", flag = "AutoBoss", register = true,
			apply = function(state)
				FarmState.Flags.AutoBoss = false
				if state then
					notifyOnce("combatAutoBoss", "Unverified", "Unverified: needs more data")
				end
			end,
		})

		local teleportTab = addTab("Teleport", "Movement settings and click destination")
		teleportTab:CreateSection({Name = "Movement", Description = "All character movement goes through one engine"})
		teleportTab:CreateDropdown({
			Name = "Movement Method", Description = "Click To Move walks, Teleport is instant, Tween glides at the current walk speed",
			Options = {"Click To Move", "Teleport", "Tween"}, CurrentOption = "Click To Move", Flag = FlagPrefix .. "MoveMethod",
			Callback = function(option)
				if type(option) == "string" then
					FarmState.Selections.MovementMethod = option
				end
			end,
		})
		addToggle(teleportTab, {
			name = "Click Destination", description = "When on, the next screen click or tap sets a destination. Off by default so game clicks are never hijacked", flag = "ClickDestination", register = true,
			apply = function(state)
				FarmState.Flags.ClickDestination = state
				if not state then
					Seq.removeOwner("ManualClick")
				end
			end,
		})
		addToggle(teleportTab, {name = "Show Destination Marker", description = "Shows a marker at the destination until the movement action finishes", flag = "ShowMarker", default = true, apply = function(state) FarmState.Flags.ShowMarker = state end})
		addToggle(teleportTab, {name = "Use Pathfinding", description = "Click To Move follows PathfindingService waypoints", flag = "UsePathfinding", apply = function(state) FarmState.Flags.UsePathfinding = state end})
		addToggle(teleportTab, {name = "Return To Origin", description = "Returns to the starting position when the job queue becomes empty", flag = "ReturnToOrigin", default = true, apply = function(state) FarmState.Flags.ReturnToOrigin = state end})
		teleportTab:CreateSlider({
			Name = "Tween Speed Multiplier", Description = "Multiplies the current WalkSpeed for Tween moves",
			Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Flag = FlagPrefix .. "TweenSpeed",
			Callback = function(value) FarmState.Numbers.TweenSpeed = value end,
		})
		teleportTab:CreateSlider({
			Name = "Arrival Distance", Description = "Horizontal distance in studs that counts as arrived",
			Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Suffix = " studs", Flag = FlagPrefix .. "ArrivalDistance",
			Callback = function(value) FarmState.Numbers.ArrivalDistance = value end,
		})
		teleportTab:CreateSlider({
			Name = "Move Timeout", Description = "Seconds before Click To Move falls back to Tween",
			Range = {3, 60}, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = FlagPrefix .. "MoveTimeout",
			Callback = function(value) FarmState.Numbers.MoveTimeout = value end,
		})
		teleportTab:CreateSection({Name = "Targets", Description = "Zones come from CollectionService tags defined in the game config"})
		teleportTab:CreateDropdown({
			Name = "Move Target", Description = "Zone used by the Move To Selected button",
			Options = {"Egg Zone", "Fountain Zone", "Coconut Field", "Mushroom Farm"}, CurrentOption = "Egg Zone", Flag = FlagPrefix .. "MoveTarget",
			Callback = function(option)
				if type(option) == "string" then
					FarmState.Selections.MoveTarget = option
				end
			end,
		})
		teleportTab:CreateButton({
			Name = "Move To Selected", Description = "Submits a manual movement job to the selected zone center", Interact = "Move",
			Callback = debounced(function()
				local selected = FarmState.Selections.MoveTarget
				local center = nil
				if selected == "Coconut Field" then
					center = Coconuts.center()
				elseif selected == "Mushroom Farm" then
					center = Mushrooms.center()
				else
					center = Zones.center(selected == "Fountain Zone" and GameData.Fountain.ZoneTag or GameData.Eggs.ZoneTag)
				end
				if not center then
					notify("Teleport", "No zone found for the selected target")
					return
				end
				Seq.submit({owner = "ManualMove", key = selected, priority = Priority.Manual, timeout = 60, run = function(alive)
					Move.to(center, {cancelled = function() return not alive() end})
				end})
			end),
		})
		teleportTab:CreateButton({
			Name = "Cancel Movement", Description = "Cancels only manual movement jobs and the current manual movement", Interact = "Cancel",
			Callback = debounced(function()
				Seq.removeOwner("ManualClick")
				Seq.removeOwner("ManualMove")
				Move.release()
			end),
		})

		local autoTab = addTab("Auto", "Generated toggles for ProximityPrompts and TouchInterests in scope")
		Auto.tab = autoTab
		autoTab:CreateSection({Name = "Auto Controls", Description = "Scope status and global controls"})
		local _, _, _, scopeController = autoTab:CreateParagraph({Title = "Auto Scope", Content = "No data"})
		autoScopeParagraph = scopeController
		autoTab:CreateButton({
			Name = "Rescan Auto Targets", Description = "Forces a rescan of the scope", Interact = "Rescan",
			Callback = debounced(function()
				Auto.scopeRoot = nil
				Auto.dirty = true
				Auto.rescope()
			end),
		})
		autoTab:CreateSlider({
			Name = "Per-Target Cooldown", Description = "Minimum seconds before the same target is triggered again",
			Range = {1, 60}, Increment = 1, CurrentValue = 1, Suffix = "s", Flag = FlagPrefix .. "TargetCooldown",
			Callback = function(value) FarmState.Numbers.TargetCooldown = math.max(1, value) end,
		})
		Auto.enableAll = {Proximity = false, Touch = false}
		for _, kind in ipairs({"Proximity", "Touch"}) do
			local object = autoTab:CreateToggle({
				Name = "Enable All " .. kind, Description = "Sets every listed " .. string.lower(kind) .. " target on or off", Flag = FlagPrefix .. "EnableAll" .. kind, CurrentValue = false,
				Callback = function(state)
					Auto.enableAll[kind] = state and true or false
					for _, element in pairs(Auto.elements[kind]) do
						pcall(function()
							element.object:Set(state)
						end)
					end
				end,
			})
			Toggles["EnableAll" .. kind] = object
		end

		function Auto.rebuild()
			if Auto.building then
				Auto.dirty = true
				return
			end
			Auto.building = true
			task.spawn(function()
				pcall(function()
					for _, section in ipairs(Auto.sections) do
						pcall(function()
							section:Destroy()
						end)
					end
					Auto.sections = {}
					for _, element in pairs(Auto.elements.Proximity) do
						Toggles[element.flag] = nil
					end
					for _, element in pairs(Auto.elements.Touch) do
						Toggles[element.flag] = nil
					end
					Auto.elements = {Proximity = {}, Touch = {}}
					local left = 0
					for _, kind in ipairs({"Proximity", "Touch"}) do
						local total = 0
						for _, entry in pairs(Auto.registry[kind]) do
							if entry.active then
								total = total + 1
							end
						end
						left = left + math.max(0, total - MaxAutoElements)
						local paths = Auto.sortedPaths(kind)
						local names = Auto.names(kind, paths)
						local sectionRoot = autoTab:CreateSection({
							Name = kind == "Proximity" and "Auto Proximity" or "Auto Touch",
							Description = "One toggle per distinct full path in the current scope",
						})
						Auto.sections[#Auto.sections + 1] = sectionRoot
						local supported = (kind == "Proximity" and typeof(fireproximityprompt) == "function") or (kind == "Touch" and typeof(firetouchinterest) == "function")
						if not supported then
							autoTab:CreateParagraph({Title = "Executor", Content = "Executor does not support this"})
						end
						for index, path in ipairs(paths) do
							local key = kind .. "|" .. path
							local flag = "Auto" .. kind .. (string.gsub(path, "[^%w_]", "_"))
							local object = autoTab:CreateToggle({
								Name = names[path], Description = path, Flag = FlagPrefix .. flag, CurrentValue = Auto.enableAll[kind],
								Callback = function(state)
									state = state and true or false
									if state and not supported then
										FarmState.AutoTargets[key] = false
										notifyOnce("exec" .. kind, "Executor", "Executor does not support this")
										return
									end
									FarmState.AutoTargets[key] = state
									if not state then
										for queued = #Seq.queue, 1, -1 do
											if Seq.queue[queued].owner == "AutoInteract" and Seq.queue[queued].key == key then
												table.remove(Seq.queue, queued)
											end
										end
									end
								end,
							})
							Toggles[flag] = object
							Auto.elements[kind][path] = {object = object, flag = flag}
							if index % 10 == 0 then
								task.wait()
							end
						end
					end
					if left > 0 then
						notifyOnce("autocap", "Auto Tab", tostring(left) .. " targets were left out because of the element cap")
					end
				end)
				Auto.building = false
			end)
		end

		local utilsTab = addTab("Utils", "Utility controls")
		utilsTab:CreateSection({Name = "Automation", Description = "Global controls"})
		utilsTab:CreateButton({
			Name = "Stop All Automation", Description = "Turns every automation toggle off, clears queued jobs and restarts every loop", Interact = "Stop",
			Callback = debounced(function()
				for _, object in pairs(Toggles) do
					pcall(function()
						object:Set(false)
					end)
				end
				for name in pairs(FarmState.Flags) do
					if name ~= "ShowMarker" and name ~= "ReturnToOrigin" and name ~= "UsePathfinding" then
						FarmState.Flags[name] = false
					end
				end
				FarmState.AutoTargets = {}
				Seq.clear()
				Move.release()
				restartLoops()
				notify("Utils", "All automation stopped")
			end),
		})
		addToggle(utilsTab, {
			name = "Anti AFK", description = "Sends a virtual click when Roblox reports the player idle", flag = "AntiAfk",
			apply = function(state) Core.antiAfk = state end,
		})

		task.spawn(function()
			local folder = LocalPlayer:WaitForChild("leaderstats", 15)
			if folder then
				Stats.bind(folder)
			end
		end)

		setLoop("NextGoal", nil, function() return 1 end, function()
			if nextGoalParagraph then
				nextGoalParagraph:SetContent(Goal.compute())
			end
		end)
		setLoop("FarmStatus", nil, function() return 0.75 end, function()
			if farmStatusParagraph then
				farmStatusParagraph:SetContent(
					"Action: " .. FarmState.CurrentAction .. "\nQueued jobs: " .. #Seq.queue .. "\nEggs in cache: " .. Eggs.count .. "\nCoconuts in cache: " .. Coconuts.count .. "\nMushroom pots known: " .. Mushrooms.count .. "\nCars in cache: " .. Cars.count ..
					"\nSpinning: " .. tostring(LocalPlayer:GetAttribute(GameData.Fountain.SpinningAttribute) == true)
				)
			end
			if autoScopeParagraph then
				local counts = {Proximity = 0, Touch = 0}
				for _, kind in ipairs({"Proximity", "Touch"}) do
					for _, entry in pairs(Auto.registry[kind]) do
						if entry.active then
							counts[kind] = counts[kind] + 1
						end
					end
				end
				autoScopeParagraph:SetContent(
					"Scope: " .. (Auto.scopeRoot and Auto.scopeRoot:GetFullName() or "None") .. "\nScope type: " .. Auto.scopeType ..
					"\nProximity targets: " .. counts.Proximity .. "\nTouch targets: " .. counts.Touch ..
					"\nCurrent target: " .. Auto.current .. "\nState: " .. Auto.state .. (Auto.note ~= "" and ("\nNote: " .. Auto.note) or "")
				)
			end
		end)
		setLoop("AutoBuild", nil, function() return 1.5 end, function()
			if not Auto.dirty then
				return
			end
			Auto.dirty = false
			local parts = {}
			for _, kind in ipairs({"Proximity", "Touch"}) do
				local paths = Auto.sortedPaths(kind)
				local names = Auto.names(kind, paths)
				for _, path in ipairs(paths) do
					parts[#parts + 1] = kind .. path .. names[path]
				end
			end
			local signature = table.concat(parts, "\n")
			if signature ~= Auto.signature then
				Auto.signature = signature
				Auto.rebuild()
			end
		end)
	end

	local function startServices()
		task.spawn(function()
			Gate.folder = ReplicatedStorage:WaitForChild("Remotes", 10)
			local found, missing = 0, {}
			local checked = {}
			for name, schema in pairs(RemoteSchema) do
				local remoteName = schema.remoteName or name
				if not checked[remoteName] then
					checked[remoteName] = true
					if Gate.resolveOne(remoteName) then
						found = found + 1
					else
						missing[#missing + 1] = remoteName
					end
				end
			end
			table.sort(missing)
			local shown = {}
			for index = 1, math.min(3, #missing) do
				shown[index] = missing[index]
			end
			notify("Startup Check", "Remotes found: " .. found .. ", missing: " .. #missing .. (#shown > 0 and (" (" .. table.concat(shown, ", ") .. ")") or ""))
			local eggEvent = resolve(Gate.folder, "EggEvent")
			if eggEvent then
				track(eggEvent.OnClientEvent:Connect(Eggs.onEvent))
			end
			local mushroomEvent = resolve(Gate.folder, "MushroomFarmEvent")
			if mushroomEvent then
				track(mushroomEvent.OnClientEvent:Connect(Mushrooms.onEvent))
			end
			local carEvent = resolve(Gate.folder, "CarEvent")
			if carEvent then
				track(carEvent.OnClientEvent:Connect(Cars.onEvent))
			end
			local farmOk, _, farmList = Gate.call("GetMushroomFarm")
			if farmOk and type(farmList) == "table" then
				for _, entry in ipairs(farmList) do
					Mushrooms.apply(entry)
				end
				Mushrooms.recount()
			end
			local coconutEvent = resolve(Gate.folder, "CoconutEvent")
			if coconutEvent then
				track(coconutEvent.OnClientEvent:Connect(Coconuts.onEvent))
			end
			local ok, list = Gate.call("GetEggs")
			if ok and type(list) == "table" then
				for _, egg in ipairs(list) do
					if type(egg) == "table" and type(egg.Id) == "number" and typeof(egg.Position) == "Vector3" then
						Eggs.cache[egg.Id] = {Position = egg.Position, Golden = egg.Golden == true}
					end
				end
				Eggs.recount()
			end
		end)
		pcall(function()
			local virtualUser = game:GetService("VirtualUser")
			track(LocalPlayer.Idled:Connect(function()
				if Core.antiAfk then
					pcall(function()
						virtualUser:CaptureController()
						virtualUser:ClickButton2(Vector2.new())
					end)
				end
			end))
		end)
		track(UserInputService.InputBegan:Connect(function(input, processed)
			if processed or not FarmState.Flags.ClickDestination then
				return
			end
			local inputType = input.UserInputType
			if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
				return
			end
			local camera = workspace.CurrentCamera
			local character = getCharacter()
			if not camera or not character then
				return
			end
			local ray
			if inputType == Enum.UserInputType.Touch then
				ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
			else
				local location = UserInputService:GetMouseLocation()
				ray = camera:ViewportPointToRay(location.X, location.Y)
			end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {character}
			local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not result or result.Position.Y < workspace.FallenPartsDestroyHeight + 5 or result.Position.Magnitude > 100000 then
				notifyOnce("novalid", "Click Destination", "No valid destination")
				return
			end
			local destination = result.Position
			Seq.submit({owner = "ManualClick", key = "click", priority = Priority.Manual, timeout = 60, run = function(alive)
				Move.to(destination, {cancelled = function() return not alive() end})
			end})
		end))
	end

	local ok, err = pcall(setup)
	if not ok then
		notify("Setup Error", tostring(err))
	end
	local startOk, startErr = pcall(startServices)
	if not startOk then
		notify("Startup Error", tostring(startErr))
	end

	Handle.Tab = Handle.Tab or Handle.Tabs[1]
	return Handle
end

return Framework