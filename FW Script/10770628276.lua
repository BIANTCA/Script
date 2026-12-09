local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local ActionDelay = 1
	local PostMoveDelay = 1
	local FlagPrefix = "SBF_"
	local GuardKey = "SushiBoatFrameworkUnload"
	local ManualPriority = 100

	local unloadFn = nil
	local Handle = {
		Tabs = {},
		Tab = nil,
		Unload = function()
			if unloadFn then
				unloadFn()
			end
		end,
	}

	local cleanups = {}
	local connections = {}
	local generation = {}
	local unloaded = false
	local setupErrors = {}

	local function onCleanup(restoreFn)
		table.insert(cleanups, restoreFn)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	local envOk, env = pcall(function()
		return getgenv()
	end)
	if not envOk or type(env) ~= "table" then
		env = _G
	end
	if type(env[GuardKey]) == "function" then
		pcall(env[GuardKey])
	end

	local function runSetup(label, setupFn)
		local ok, err = pcall(setupFn)
		if not ok then
			table.insert(setupErrors, label .. ": " .. tostring(err))
		end
		return ok
	end

	local function notify(title, content, duration)
		local host = Gui or Window
		if host and host.Notify then
			pcall(function()
				host:Notify({ Title = title, Content = content, Duration = duration or 3 })
			end)
		end
	end

	local notifiedKeys = {}
	local function notifyOnce(key, title, content)
		if notifiedKeys[key] then
			return
		end
		notifiedKeys[key] = true
		notify(title, content)
	end

	local FarmState = {
		Flags = {},
		Selections = {},
		Numbers = {},
		Desired = {},
		Status = {},
		Action = "Idle",
	}

	local Defaults = {
		Numbers = {
			TweenSpeedMultiplier = 1,
			ArrivalDistance = 2,
			MoveTimeout = 8,
			RemoteLoopDelay = 1,
			FarmLoopDelay = 0.3,
			TraderThreshold = 1.3,
			WalkSpeedValue = 16,
			TouchDelay = 1,
		},
		Selections = {
			MovementMethod = "Click To Move",
			TeleportTarget = "Plot Trough",
			MinRarityCollect = "Basic",
			MinRarityUnlock = "Basic",
		},
		Flags = {
			ShowMarker = true,
		},
	}

	for key, value in pairs(Defaults.Numbers) do
		FarmState.Numbers[key] = value
	end
	for key, value in pairs(Defaults.Selections) do
		FarmState.Selections[key] = value
	end
	for key, value in pairs(Defaults.Flags) do
		FarmState.Flags[key] = value
	end
	FarmState.Selections.Abilities = {}

	local GameData = {}

	local function buildGameData()
		GameData.Helper = {
			LootLifetime = 120,
			oreMultActivationCount = 5,
			MONEY_UI_UNLOCK_AT = 50,
			GREETER_MULT = 1.5,
		}
		GameData.HelperColors = {
			cashColorYes = { 143, 255, 95 },
			cashColorNo = { 255, 107, 107 },
			cashColorLoot = { 220, 255, 199 },
		}
		GameData.GamePassIds = {
			GAMEPASS_DOUBLELOOT = 2032454370,
			GAMEPASS_AUTOMONEY = 2032442379,
			GAMEPASS_AUTOLOOT = 2032640355,
			GAMEPASS_FISHTRADER = 2058360112,
			GAMEPASS_SOUSCHEF = 2061376793,
			GAMEPASS_GREETER = 2058492091,
		}
		GameData.Employees = {
			{ key = "Cashier", pass = "GAMEPASS_AUTOMONEY", attr = "GP_AutoMoney", card = "AutoMoney", name = "Cashier", desc = "Collects money for you" },
			{ key = "DeckHand", pass = "GAMEPASS_AUTOLOOT", attr = "GP_AutoLoot", card = "AutoLoot", name = "Deck Hand", desc = "Collects fish for you" },
			{ key = "Manager", pass = "GAMEPASS_DOUBLELOOT", attr = "GP_DoubleLoot", card = "DoubleLoot", name = "Manager", desc = "Twice as many fish per catch" },
			{ key = "FishTrader", pass = "GAMEPASS_FISHTRADER", attr = "GP_FishTrader", card = "FishTrader", name = "Fish Trader", desc = "Deposits fish at target price" },
			{ key = "SousChef", pass = "GAMEPASS_SOUSCHEF", attr = "GP_SousChef", card = "SousChef", name = "Sous Chef", desc = "Doubles your chef skill" },
			{ key = "Greeter", pass = "GAMEPASS_GREETER", attr = "GP_Greeter", card = "Greeter", name = "Greeter", desc = "Customers spend 1.5x more" },
		}
		GameData.Trader = { TRADER_DEFAULT = 1.3, TRADER_MIN = 0.6, TRADER_MAX = 1.5, Step = 0.1 }
		GameData.RarityOrder = { "Basic", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
		GameData.RarityColors = {
			Basic = { 198, 182, 163 },
			Rare = { 84, 154, 239 },
			Epic = { 191, 94, 204 },
			Legendary = { 230, 162, 27 },
			Mythic = { 249, 68, 68 },
			Secret = { 0, 242, 255 },
		}
		GameData.Boats = {
			{ name = "Basic Boat", rarity = "Basic" },
			{ name = "Rare Boat", rarity = "Rare" },
			{ name = "Epic Boat", rarity = "Epic" },
			{ name = "Legendary Boat", rarity = "Legendary" },
			{ name = "Mythic Boat", rarity = "Mythic" },
			{ name = "Secret Boat", rarity = "Secret" },
		}
		GameData.Chests = {
			Chest1 = { tier = 1, rarity = "Basic", loot = { Unit4 = 75, Unit5 = 20, Unit6 = 5 } },
			Chest2 = { tier = 2, rarity = "Rare", loot = { Unit7 = 75, Unit8 = 20, Unit9 = 5 } },
			Chest3 = { tier = 3, rarity = "Epic", loot = { Unit10 = 75, Unit11 = 20, Unit12 = 5 } },
			Chest4 = { tier = 4, rarity = "Legendary", loot = { Unit13 = 65, Unit14 = 25, Unit15 = 8, Unit16 = 2 } },
			Chest5 = { tier = 5, rarity = "Mythic", loot = { Unit17 = 65, Unit18 = 25, Unit19 = 8, Unit20 = 2 } },
			Chest6 = { tier = 6, rarity = "Secret", loot = { Unit21 = 65, Unit22 = 25, Unit23 = 8, Unit24 = 2 } },
		}
		GameData.Collection = { TotalUnits = 24, UnitPattern = "^Unit(%d+)$", UnitPrefix = "Unit", ChestPrefix = "Chest" }
		GameData.NumberSuffixes = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No" }
		GameData.BoatConfig = {
			QUEUE_MAX = 3,
			QUEUE_TIME = 115,
			SPEED = 24,
			LEAVE_SPEED = 9,
			LEAVE_TIME = 26,
			ROLL_TIME = 2.2,
			REVEAL_HOLD = 0.7,
			SILHOUETTE_SWAP = 0.45,
			SILHOUETTE_COLOR = { 255, 255, 255 },
			SILHOUETTE_MATERIAL = "ForceField",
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
			DefaultHalfWidth = 4,
			DefaultLength = 20,
		}
		GameData.KitchenConfig = {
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
		GameData.DayCycle = {
			EPOCH = 1767225600,
			DAY_LENGTH = 960,
			START_HOUR = 6,
			CLOCK_STEP = 10,
			DAY_NAMES = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" },
			DAY_FULL_NAMES = { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" },
			BASE_SATURATION = 0.5,
			NightStartHour = 20,
			NightEndHour = 5.5,
		}
		GameData.DayEvents = {
			{ id = "NightFishing", name = "Night Fishing", kind = "guaranteed", start = 21, finish = 29, days = "all", desc = "10% chance of 2 fish per catch", doubleFish = 0.1, overriddenBy = "MidnightSwarm" },
			{ id = "MarketOpen", name = "Market Open", kind = "guaranteed", start = 8, finish = 10, days = "weekdays", desc = "Fish value at least 1.2x", marketFloor = 1.2, overriddenBy = "HighDemand" },
			{ id = "Lunch", name = "Lunch", kind = "guaranteed", start = 12, finish = 14, days = "weekdays", desc = "Customers spend 20% more", spend = 1.2 },
			{ id = "Dinner", name = "Dinner", kind = "guaranteed", start = 17, finish = 21, days = "all", desc = "Customers spend 20% more", spend = 1.2, overriddenBy = "DinnerRush" },
			{ id = "HighDemand", name = "High Demand", kind = "chance", start = 8, finish = 10, days = "weekdays", desc = "Fish value 1.6x - 1.8x", marketMin = 1.6, marketMax = 1.8 },
			{ id = "DinnerRush", name = "Dinner Rush", kind = "chance", start = 17, finish = 21, days = "all", desc = "Customers spend 50% more", spend = 1.5 },
			{ id = "MidnightSwarm", name = "Midnight Swarm", kind = "chance", start = 23, finish = 27, days = "all", desc = "50% chance of 2 fish per catch", doubleFish = 0.5 },
		}
		GameData.Abilities = {
			{ id = "HappyChef", name = "Happy Chef", desc = "2x chef skill for 1 min", duration = 60, cooldown = 3600, productId = 3728442840 },
			{ id = "FishingBait", name = "Throw Bait", desc = "2x faster fishing for 1 min", duration = 60, cooldown = 3600, productId = 3728442872 },
		}
		GameData.HappyChefMultiplier = 2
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
		GameData.Pickup = {
			LootGroup = "Loot",
			ChestGroup = "Chests",
			LootAttribute = "LootTier",
			ChestAttribute = "ChestTier",
			BoxSize = Vector3.new(5, 15, 5),
			CheckInterval = 0.05,
			ChestDebounce = 0.9,
			TroughAttribute = "EMP_DeckHand",
			ClientLootFolder = "ClientLoot",
		}
		GameData.Names = {
			PlotsFolder = "Plots",
			AssignedPlotAttribute = "assignedPlot",
			PlotOwnerAttribute = "OwnerUserId",
			AssignedPlotAttribute = "assignedPlot",
			TouchClassName = "TouchTransmitter",
			MaxTouchEntries = 80,
			PlotChildren = { "TroughPart", "GamePassBoard", "Restaurant", "Employees", "Holders", "Interior", "KitchenIceTray" },
			PlayerAttributes = { "holdingChest", "NetWorthLog", "OnboardStep", "musicMuted", "KitchenBusy", "KitchenRateLog", "KitchenRemainingLog", "TraderThreshold", "CurrentCount" },
			AbilityAttributePattern = { Ready = "Ability_%s_Ready", End = "Ability_%s_End" },
			EmployeeAttributePrefix = "EMP_",
			WorkspaceAttributes = { "ActiveEvents", "FishPrice", "FishPriceHistory", "FishPriceNext", "FishPriceMin", "FishPriceMax", "FishPriceEvent", "DayCycleOffset", "DayCycleHour", "DebugKitchenBusy" },
			BoatAttributes = { "Docked", "Leaving", "Owner", "LeaveT", "LeaveS", "S0", "T0", "STarget", "ExpiresAt", "Next", "Tier", "TopY", "HalfWidth", "Length" },
			FishPriceDefaults = { Min = 0.5, Max = 1.5 },
			RemoteFolder = "RemoteEvents",
			Audio = { "LootPickup", "ChestPickup", "AddCurrency", "RemoveCurrency", "EventChance", "AbilityActivate" },
			ModelFolders = { "BoatModels", "ChestImages", "Audio" },
			DataFolders = { "LeaderboardData" },
		}
		GameData.Targets = {
			{ name = "Plot Trough", path = { "TroughPart" } },
			{ name = "Plot Game Pass Board", path = { "GamePassBoard" } },
			{ name = "Plot Kitchen Ice Tray", path = { "Restaurant", "Interior", "KitchenIceTray" } },
			{ name = "Plot Fish Trader", path = { "Employees", "FishTrader", "Head" } },
		}
		GameData.ProgressChain = { "CollectLoot", "CollectChest", "UnlockChest", "UseAbilities", "EmployeeSync" }
		GameData.SushiStyle = {
			FontAsset = "rbxassetid://113086061264643",
			Colors = {
				walnut = "3A2A20", walnutTop = "4B3829", walnutBottom = "2C2018", walnutDeep = "2B1F18",
				brass = "C2A062", brassLight = "E6CB8A", brassDark = "8C6E3C", washi = "F3E8D3", washiDim = "E3D5BA",
				ink = "2B2420", vermilion = "C4553D", vermilionDark = "8E3526", gold = "E3C27E", matcha = "7E9157",
				salmon = "F2A385", hinoki = "E6D2AE", cream = "F3E8D3", paper = "F8EFDE", wood = "3A2A20",
				coral = "C4553D", leaf = "7E9157", teal = "5C9C96",
			},
			Textures = {
				bubble = "rbxassetid://80991771517640", sparkle = "rbxassetid://92926452908092",
				softdot = "rbxassetid://106749044939102", waves = "rbxassetid://111910866455341",
				fishIcon = "rbxassetid://79849902253197", sliceIcon = "rbxassetid://130857530706159",
				grain = "rbxassetid://86977393251366", washi = "rbxassetid://120212318208218",
				slats = "rbxassetid://125306491509455", planks = "rbxassetid://103894275901461",
				shoji = "rbxassetid://83791419780573", tatami = "rbxassetid://98941146814037",
			},
		}
		GameData.MarketBoard = { MarketBoardName = "MarketBoard", PriceHistoryAttribute = "FishPriceHistory", HighDemandColor = "FFC93C", UpColor = "9FD27A", DownColor = "E8806E" }
		GameData.FishData = {
			Fish = {
				{ name = "Sardine", len = 3.6, h = 1.2, shape = "slim", slice = "Slab", body = "6F8FAF", belly = "E6EEF2", fin = "5A7491", flesh = "C99E98" },
				{ name = "Mackerel", len = 3.7, h = 1.25, shape = "slim", slice = "Slab", body = "3E7F7A", belly = "E8EEE6", fin = "2F5F5C", flesh = "D9A3A0", stripes = "1F3D3A" },
				{ name = "Trout", len = 3.8, h = 1.35, shape = "slim", slice = "Slab", body = "8A9A5B", belly = "F0C2B4", fin = "6B7845", flesh = "F2A07B" },
				{ name = "Salmon", len = 4, h = 1.5, shape = "slim", slice = "Slab", body = "A9B4BE", belly = "F4C7B8", fin = "7E8A96", flesh = "F28C5A" },
				{ name = "Yellowtail", len = 4.1, h = 1.45, shape = "slim", slice = "Slab", body = "6E88A3", belly = "F1F0E6", fin = "E8C341", flesh = "F3D2C1", stripes = "E8C341" },
				{ name = "Flounder", len = 3.9, h = 0.7, shape = "flat", slice = "Slab", body = "9C7B5E", belly = "EFE6D8", fin = "7D624B", flesh = "F6E9E2" },
				{ name = "Octopus", len = 3.4, h = 2, shape = "round", slice = "Strip", body = "D9707A", belly = "F4C6BE", fin = "B44F5E", flesh = "F3E3DC" },
				{ name = "Tuna", len = 4.6, h = 1.8, shape = "slim", slice = "Slab", body = "2E3F66", belly = "D9DEE6", fin = "E8C341", flesh = "C8343F" },
				{ name = "Red Snapper", len = 4, h = 2, shape = "round", slice = "Steak", body = "D9544F", belly = "F6D2C8", fin = "B5403C", flesh = "F4C7C3" },
				{ name = "Eel", len = 4.6, h = 0.8, shape = "long", slice = "Strip", body = "6B5A3A", belly = "C9B98A", fin = "524428", flesh = "8C5A3C" },
				{ name = "Pufferfish", len = 3.4, h = 2.6, shape = "ball", slice = "Steak", body = "D8B55E", belly = "F6EFD9", fin = "B8954A", flesh = "F7F3EE" },
				{ name = "Lionfish", len = 4, h = 1.9, shape = "round", slice = "Slab", body = "D2604A", belly = "F6E6DC", fin = "F3E2D6", flesh = "F6E4DE", stripes = "F7EFE8" },
				{ name = "Swordfish", len = 5.2, h = 1.6, shape = "slim", slice = "Steak", bill = true, body = "5B4F78", belly = "DDDBE8", fin = "463C5E", flesh = "F1D6C8" },
				{ name = "Sea Urchin", len = 2.4, h = 2, shape = "ball", slice = "Steak", body = "5A2C6E", belly = "7A4590", fin = "E7A6D8", flesh = "E8A040" },
				{ name = "Oarfish", len = 5.6, h = 0.9, shape = "long", slice = "Strip", body = "C8CED6", belly = "EEF1F4", fin = "D2483E", flesh = "E8D8E8" },
				{ name = "Coelacanth", len = 5, h = 1.9, shape = "round", slice = "Steak", spots = true, body = "4F6A8A", belly = "8EA3B8", fin = "3D5470", flesh = "D9C6B8" },
				{ name = "Crystal Carp", len = 4.4, h = 1.9, shape = "round", slice = "Slab", body = "9FE3EA", belly = "E4FAFC", fin = "74CBD6", flesh = "BFF3F5", glow = "B9F6FF" },
				{ name = "Ghost Fish", len = 4.4, h = 1.5, shape = "slim", slice = "Slab", body = "CFC7EE", belly = "F1EEFB", fin = "B6AAE6", flesh = "E6E0FA", glow = "D9D1FF" },
				{ name = "Moonfish", len = 4.2, h = 3, shape = "disc", slice = "Steak", body = "C9CDD8", belly = "EEF0F5", fin = "A9AEBD", flesh = "E9E9F2", glow = "FFF4C2" },
				{ name = "Dragon Koi", len = 5.4, h = 1.6, shape = "long", slice = "Strip", horns = true, body = "D9452F", belly = "F2C14E", fin = "F2C14E", flesh = "F06A4A", glow = "FFC85A" },
				{ name = "Cosmic Ray", len = 4.8, h = 0.9, shape = "ray", slice = "Slab", body = "2C3A73", belly = "B8C3EE", fin = "22305F", flesh = "3A4E9A", glow = "FFF2A8" },
				{ name = "Rainbow Fish", len = 4.4, h = 2.2, shape = "round", slice = "Steak", rainbow = true, body = "6FC4C9", belly = "F5A6C8", fin = "B49AE6", flesh = "F5A6C8" },
				{ name = "Angelfish", len = 4.6, h = 3.2, shape = "disc", slice = "Slab", body = "F4EFE2", belly = "E9CF7A", fin = "57B8B5", flesh = "F7E9B0", glow = "FFE7A0" },
				{ name = "Golden Koi", len = 5.8, h = 1.8, shape = "slim", slice = "Slab", body = "E8B83A", belly = "FBF3DF", fin = "F3D27A", flesh = "F2C14E", glow = "FFD970" },
			},
			Eggs = {
				{ name = "Basic Egg", shell = "F2E8D5", spots = "C9B89A", band = "9C8A6E" },
				{ name = "Shiny Egg", shell = "BFE8DF", spots = "6FC4B5", band = "3FA7A3" },
				{ name = "Rare Egg", shell = "B9D3F2", spots = "6D96D6", band = "2C6E8F" },
				{ name = "Epic Egg", shell = "D7C3F0", spots = "9B73D6", band = "6E4CB0" },
				{ name = "Legendary Egg", shell = "F6DE9A", spots = "E2B44C", band = "C8473B", glow = "FFE08A" },
				{ name = "Mythic Egg", shell = "F7C6D9", spots = "E68FA5", band = "8E5BD6", glow = "FFC2E6" },
			},
		}
		GameData.Lighting = {
			{ hour = 0, clock = 0.5, brightness = 0.9, exposure = 0, ccBright = 0.06, stars = 3000, ambient = { 122, 126, 165 }, outdoor = { 128, 134, 175 }, shift = { 50, 60, 100 }, tint = { 214, 222, 255 }, atmos = { 70, 80, 125 }, decay = { 45, 50, 95 } },
			{ hour = 5, clock = 5, brightness = 0.9, exposure = 0.1, sat = 0.35, ccBright = 0.05, stars = 1500, ambient = { 126, 127, 160 }, outdoor = { 130, 132, 166 }, shift = { 55, 60, 95 }, tint = { 218, 222, 250 }, atmos = { 85, 88, 125 }, decay = { 60, 60, 100 } },
			{ hour = 6.5, clock = 6.8, brightness = 1.25, exposure = 0, sat = 0.25, ccBright = 0.03, stars = 0, ambient = { 146, 136, 140 }, outdoor = { 144, 134, 138 }, shift = { 75, 66, 58 }, tint = { 246, 238, 232 }, atmos = { 225, 200, 186 }, decay = { 170, 140, 145 } },
			{ hour = 9, clock = 10, brightness = 1.75, exposure = 0, ccBright = 0.06, stars = 0, ambient = { 145, 134, 139 }, outdoor = { 138, 132, 140 }, shift = { 85, 79, 67 }, tint = { 255, 248, 240 }, atmos = { 249, 226, 204 }, decay = { 196, 150, 160 } },
			{ hour = 16, clock = 14.5, brightness = 1.75, exposure = 0, ccBright = 0.06, stars = 0, ambient = { 145, 134, 139 }, outdoor = { 138, 132, 140 }, shift = { 85, 79, 67 }, tint = { 255, 248, 240 }, atmos = { 249, 226, 204 }, decay = { 196, 150, 160 } },
			{ hour = 18.3, clock = 17.3, brightness = 1.25, exposure = 0, sat = 0.25, ccBright = 0.03, stars = 0, ambient = { 150, 134, 132 }, outdoor = { 150, 132, 130 }, shift = { 85, 66, 52 }, tint = { 248, 234, 222 }, atmos = { 235, 190, 160 }, decay = { 165, 115, 125 } },
			{ hour = 20, clock = 19.6, brightness = 1, exposure = 0.15, sat = 0.35, ccBright = 0.05, stars = 1500, ambient = { 132, 126, 158 }, outdoor = { 136, 130, 165 }, shift = { 62, 58, 95 }, tint = { 215, 212, 245 }, atmos = { 95, 90, 135 }, decay = { 60, 56, 100 } },
			{ hour = 21.5, clock = 23.5, brightness = 0.9, exposure = 0, ccBright = 0.06, stars = 3000, ambient = { 122, 126, 165 }, outdoor = { 128, 134, 175 }, shift = { 50, 60, 100 }, tint = { 214, 222, 255 }, atmos = { 70, 80, 125 }, decay = { 45, 50, 95 } },
			{ hour = 24, clock = 24.5, brightness = 0.9, exposure = 0, ccBright = 0.06, stars = 3000, ambient = { 122, 126, 165 }, outdoor = { 128, 134, 175 }, shift = { 50, 60, 100 }, tint = { 214, 222, 255 }, atmos = { 70, 80, 125 }, decay = { 45, 50, 95 } },
		}
		GameData.Inferred = {
			ChestPickupWhileHolding = "Assumed a second chest cannot be picked up while holdingChest is set",
			UnitsOneToThreeSource = "No loot table in the files lists Unit1 to Unit3",
			EggRarityByName = { ["Basic Egg"] = "Basic", ["Rare Egg"] = "Rare", ["Epic Egg"] = "Epic", ["Legendary Egg"] = "Legendary", ["Mythic Egg"] = "Mythic" },
			BoatCoordinateFrame = "BoatConfig coordinates may be plot relative or world relative",
			UnlockChestCurrency = "Assumed UnlockChest spends the money shown by UpdateCurrencyEvent",
		}

		local formulas = {}
		GameData.Formulas = formulas

		function formulas.rarityIndex(tier)
			if type(tier) ~= "number" then
				return nil
			end
			return GameData.RarityOrder[tier]
				and tier
				or nil
		end

		function formulas.chestTier(chestKey)
			if type(chestKey) ~= "string" then
				return nil
			end
			return tonumber(chestKey:match("%d+"))
		end

		function formulas.bigLog(big)
			if type(big) ~= "table" or type(big.m) ~= "number" or type(big.e) ~= "number" or big.m <= 0 then
				return nil
			end
			return math.log10(big.m) + big.e
		end

		function formulas.canAfford(big, price)
			if type(price) ~= "number" then
				return false
			end
			if price <= 0 then
				return true
			end
			local moneyLog = formulas.bigLog(big)
			if not moneyLog then
				return false
			end
			return moneyLog >= math.log10(price) - 1e-9
		end

		function formulas.bigToNumber(big)
			if type(big) ~= "table" or type(big.m) ~= "number" or type(big.e) ~= "number" then
				return 0
			end
			return big.m * 10 ^ big.e
		end

		function formulas.formatBig(big, decimals)
			local digits = decimals or 1
			if type(big) ~= "table" or type(big.m) ~= "number" or type(big.e) ~= "number" or big.m == 0 then
				return "0"
			end
			local scale = 10 ^ digits
			if big.e < 3 then
				local value = math.floor(big.m * 10 ^ big.e * scale + 0.5) / scale
				if value % 1 == 0 then
					value = math.floor(value)
				end
				return tostring(value)
			end
			local suffix = GameData.NumberSuffixes[math.floor(big.e / 3) + 1]
			if not suffix then
				return string.format("%.2fe%d", big.m, big.e)
			end
			local scaled = math.floor(big.m * 10 ^ (big.e % 3) * scale + 0.5) / scale
			if scaled % 1 == 0 then
				scaled = math.floor(scaled)
			end
			return tostring(scaled) .. suffix
		end

		function formulas.formatPrice(amount)
			if type(amount) ~= "number" or amount <= 0 then
				return "$0"
			end
			local suffixes = GameData.NumberSuffixes
			local index = math.clamp(math.floor(math.floor(math.log10(amount)) / 3), 0, #suffixes - 1)
			local scaled = math.floor(amount / 10 ^ (index * 3) * 10 + 0.5) / 10
			local text = tostring(scaled)
			if scaled % 1 == 0 then
				text = tostring(math.floor(scaled))
			end
			return "$" .. text .. suffixes[index + 1]
		end

		function formulas.commas(number)
			local sign = number < 0 and "-" or ""
			local absolute = math.floor(math.abs(number) * 100 + 0.5) / 100
			local whole = math.floor(absolute)
			local fraction = absolute - whole
			local digits = string.format("%.0f", whole)
			local grouped = (digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
			if fraction > 0.004 then
				grouped = grouped .. string.format("%.2f", fraction):sub(2)
			end
			return sign .. grouped
		end

		function formulas.isWeekday(totalDays)
			return totalDays % 7 < 5
		end

		function formulas.runsOn(event, totalDays)
			if event.days == "all" then
				return true
			end
			if event.days == "weekdays" then
				return formulas.isWeekday(totalDays)
			end
			return false
		end

		function formulas.dayState(serverTime)
			local cycle = GameData.DayCycle
			local position = (serverTime - cycle.EPOCH) / cycle.DAY_LENGTH + cycle.START_HOUR / 24
			local totalDays = math.floor(position)
			local fraction = position - totalDays
			local hour = fraction * 24
			return {
				day = totalDays % 7 + 1,
				hour = hour,
				totalDays = totalDays,
				fraction = fraction,
			}
		end

		function formulas.secondsUntilHour(targetHour, state)
			return (targetHour - state.hour) % 24 / 24 * GameData.DayCycle.DAY_LENGTH
		end

		function formulas.isNight(state)
			return state.hour >= GameData.DayCycle.NightStartHour or state.hour < GameData.DayCycle.NightEndHour
		end

		function formulas.unitSource(unitNumber)
			local unitKey = GameData.Collection.UnitPrefix .. tostring(unitNumber)
			for chestKey, chest in pairs(GameData.Chests) do
				local chance = chest.loot[unitKey]
				if chance then
					return chestKey, chance, chest.rarity
				end
			end
			return nil
		end

		function formulas.kitchenDerived()
			local config = GameData.KitchenConfig
			local segment = config.Z1 - config.Z0
			local turn = math.pi * config.R
			return {
				SEG = segment,
				TURN = turn,
				LOOP = 2 * segment + 2 * turn,
				FRONT_LANE = config.BELT_X - config.R,
				CHEF_S = config.CHEF_Z - config.Z0,
			}
		end
	end

	runSetup("GameData", buildGameData)

	local RemoteSchema = {}

	local function buildRemoteSchema()
		local employeeKeys = {}
		for _, employee in ipairs(GameData.Employees) do
			table.insert(employeeKeys, employee.key)
		end
		local abilityIds = {}
		for _, ability in ipairs(GameData.Abilities) do
			table.insert(abilityIds, ability.id)
		end
		local folder = GameData.Names.RemoteFolder
		local function clientToServer(name, params, minInterval, status, automated, note)
			RemoteSchema[name] = {
				path = { folder, name },
				kind = "RemoteEvent",
				direction = "Client>Server",
				params = params,
				minInterval = minInterval,
				status = status or "verified",
				automated = automated ~= false,
				note = note,
			}
		end
		local function serverToClient(name, params)
			RemoteSchema[name] = {
				path = { folder, name },
				kind = "RemoteEvent",
				direction = "Server>Client",
				params = params,
				minInterval = 0.1,
				status = "verified",
				automated = false,
			}
		end
		clientToServer("LootPickup", { { name = "lootTiers", type = "table" }, { name = "insideTrough", type = "boolean" } }, 0.05, "verified", false, "Fired by the game pickup loop only")
		clientToServer("ChestPickup", { { name = "chestKey", type = "string" } }, 0.9, "verified", false, "Fired by the game pickup loop only")
		clientToServer("UseAbility", { { name = "abilityId", type = "string", values = abilityIds } }, 1)
		clientToServer("UnlockChest", {}, 1)
		clientToServer("DiscardChest", {}, 1)
		clientToServer("EmployeeToggle", { { name = "employeeKey", type = "string", values = employeeKeys }, { name = "enabled", type = "boolean" } }, 0.5)
		clientToServer("TraderThreshold", { { name = "threshold", type = "number", min = GameData.Trader.TRADER_MIN, max = GameData.Trader.TRADER_MAX } }, 0.5)
		clientToServer("TeleportHome", {}, 2)
		clientToServer("ToggleMusicMuted", { { name = "muted", type = "boolean" } }, 0.5, "verified", false, "Not automated")
		clientToServer("PromptBuyCurrency", { { name = "packIndex", type = "number", values = { 1, 2, 3 } } }, 1, "verified", false, "Robux prompt, never automated")
		clientToServer("PromptBuyMoneyMult", {}, 1, "verified", false, "Robux prompt, never automated")
		serverToClient("UpdateCurrencyEvent", { { name = "oldMoney", type = "table" }, { name = "newMoney", type = "table" }, { name = "multiplier", type = "number" } })
		serverToClient("UpdateChestUnlockCost", { { name = "price", type = "number" }, { name = "forceOpen", type = "boolean" } })
		serverToClient("UpdateCollection", { { name = "collectedUnits", type = "table" }, { name = "newUnit", type = "number" } })
		serverToClient("UpdateChestGui", {})
		serverToClient("ChestOpenAnimation", { { name = "duration", type = "number" }, { name = "extra", type = "any" } })
		serverToClient("UpdateMoneyMultInfo", { { name = "currentMultiplier", type = "number" }, { name = "nextMultiplier", type = "number" }, { name = "priceText", type = "string" } })
		serverToClient("UpdatePaidMoneyButtons", { { name = "amounts", type = "table" } })
		serverToClient("CantAffordEffect", {})
		serverToClient("UpdateLootEvent", { { name = "total", type = "table" }, { name = "delta", type = "table" }, { name = "count", type = "number" }, { name = "gradient", type = "ColorSequence" } })
		serverToClient("ShowHelpTextLocal", { { name = "text", type = "string" } })
		serverToClient("UpdateTotalCount", { { name = "count", type = "number" } })
		serverToClient("BoatEvent", { { name = "action", type = "any" } })
		serverToClient("PlaySellSound", { { name = "value", type = "any" } })
		serverToClient("ChangeSongLocal", { { name = "song", type = "any" } })
		serverToClient("StopSongLocal", { { name = "value", type = "any" } })
		serverToClient("showGuideArrowLocal", { { name = "target", type = "Instance" } })
		serverToClient("KitchenEvent", { { name = "payload", type = "any" } })
		serverToClient("MessageFeedEvent", { { name = "text", type = "string" }, { name = "color", type = "Color3" } })
	end

	runSetup("RemoteSchema", buildRemoteSchema)

	local Remotes = {}
	local Live = {
		money = nil,
		chestCost = nil,
		holdChangedAt = 0,
		collection = {},
		collectionKnown = false,
		abilityFired = {},
		employeeFired = {},
		traderSent = nil,
		unlockSent = nil,
		stats = nil,
	}

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({ ... }) do
			if node == nil then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false, "missing remote"
		end
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			return pcall(function()
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end)
		end
		if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
			return pcall(function()
				remote:FireServer(table.unpack(args, 1, args.n))
			end)
		end
		return false, "unsupported remote class"
	end

	local RemoteGate = { last = {} }

	function RemoteGate.validate(schema, args)
		if args.n ~= #schema.params then
			return false
		end
		for index, param in ipairs(schema.params) do
			local value = args[index]
			if param.type ~= "any" and typeof(value) ~= param.type then
				return false
			end
			if param.values then
				local found = false
				for _, allowed in ipairs(param.values) do
					if allowed == value then
						found = true
					end
				end
				if not found then
					return false
				end
			end
			if param.min and value < param.min then
				return false
			end
			if param.max and value > param.max then
				return false
			end
		end
		return true
	end

	function RemoteGate.send(name, ...)
		local schema = RemoteSchema[name]
		if not schema or schema.direction ~= "Client>Server" then
			return false, "unknown remote"
		end
		if schema.status ~= "verified" then
			notifyOnce("unverified_" .. name, "Unverified", "Unverified: needs more data")
			return false, "unverified"
		end
		local remote = Remotes[name]
		if not remote then
			notifyOnce("missing_" .. name, "Missing Remote", name .. " was not found")
			return false, "missing remote"
		end
		local args = table.pack(...)
		if not RemoteGate.validate(schema, args) then
			return false, "arguments do not match schema"
		end
		local now = os.clock()
		local slot = math.max(now, (RemoteGate.last[name] or 0) + (schema.minInterval or 0.1))
		RemoteGate.last[name] = slot
		if slot > now then
			task.wait(slot - now)
		end
		if unloaded then
			return false, "unloaded"
		end
		return fire(remote, table.unpack(args, 1, args.n))
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				local active = true
				if isActive then
					local okActive, result = pcall(isActive)
					active = okActive and result and true or false
				end
				if active then
					pcall(fn)
				end
				local delaySeconds = 0.25
				if intervalFn then
					local okInterval, result = pcall(intervalFn)
					if okInterval and type(result) == "number" then
						delaySeconds = result
					end
				end
				task.wait(math.max(delaySeconds, 0.03))
			end
		end)
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			return character, humanoid, root
		end
		return nil
	end

	local function jitter()
		return math.random() * 0.15
	end

	local function effective(action)
		if action.isEnabled then
			return action.isEnabled()
		end
		if FarmState.Flags[action.flag] then
			return true
		end
		return action.chain == true and FarmState.Flags.AutoProgress == true
	end

	local function currentSpeed(humanoid)
		local speed = humanoid.WalkSpeed
		if type(speed) ~= "number" or speed <= 0 then
			return 1
		end
		return speed
	end

	local function jobAlive(job)
		if unloaded then
			return false
		end
		if job and job.cancelled then
			return false
		end
		return getCharacter() ~= nil
	end

	local function waitInterruptible(seconds, job)
		local startedAt = os.clock()
		while os.clock() - startedAt < seconds do
			if not jobAlive(job) then
				return false
			end
			task.wait(math.min(0.05, seconds))
		end
		return true
	end

	local Marker = { part = nil }

	function Marker.show(position)
		if not FarmState.Flags.ShowMarker then
			Marker.hide()
			return
		end
		if not Marker.part or not Marker.part.Parent then
			local part = Instance.new("Part")
			part.Name = "SushiBoatDestinationMarker"
			part.Shape = Enum.PartType.Ball
			part.Size = Vector3.new(1.2, 1.2, 1.2)
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(0, 150, 170)
			part.Transparency = 1
			part.Parent = Workspace
			Marker.part = part
		end
		Marker.part.Position = position
		Marker.part.Transparency = 0.35
	end

	function Marker.hide()
		if Marker.part then
			Marker.part.Transparency = 1
		end
	end

	onCleanup(function()
		if Marker.part then
			pcall(function()
				Marker.part:Destroy()
			end)
			Marker.part = nil
		end
	end)

	local MovementEngine = { activeTween = nil }

	function MovementEngine.cancelTween()
		if MovementEngine.activeTween then
			local tween = MovementEngine.activeTween
			MovementEngine.activeTween = nil
			pcall(function()
				tween:Cancel()
				tween:Destroy()
			end)
		end
	end

	function MovementEngine.release()
		MovementEngine.cancelTween()
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			pcall(function()
				humanoid:MoveTo(root.Position)
			end)
		end
	end

	onCleanup(MovementEngine.release)

	local function postMoveWait(job)
		waitInterruptible(PostMoveDelay, job)
		if job then
			job.lastMoveDelayed = true
		end
	end

	local function flatDistance(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	function MovementEngine.teleport(position, job)
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		root.CFrame = CFrame.new(position)
		root.AssemblyLinearVelocity = Vector3.zero
		postMoveWait(job)
		return true
	end

	function MovementEngine.tween(position, job)
		local _, startHumanoid, startRoot = getCharacter()
		if not startRoot then
			return false
		end
		local startDistance = (startRoot.Position - position).Magnitude
		local startSpeed = currentSpeed(startHumanoid) * FarmState.Numbers.TweenSpeedMultiplier
		local deadline = os.clock() + (startDistance / startSpeed) * 2 + 5
		local reached = false
		while jobAlive(job) and os.clock() < deadline do
			local _, humanoid, root = getCharacter()
			if not root then
				break
			end
			local offset = position - root.Position
			local distance = offset.Magnitude
			if distance <= 1.5 then
				reached = true
				break
			end
			local speed = currentSpeed(humanoid) * FarmState.Numbers.TweenSpeedMultiplier
			local stepLength = math.min(distance, speed)
			local duration = math.max(stepLength / speed, 0.03)
			local target = root.Position + offset.Unit * stepLength
			MovementEngine.cancelTween()
			local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(target) })
			MovementEngine.activeTween = tween
			tween:Play()
			local stepStarted = os.clock()
			while os.clock() - stepStarted < duration + 0.2 and jobAlive(job) do
				if tween.PlaybackState == Enum.PlaybackState.Completed then
					break
				end
				task.wait(0.03)
			end
			MovementEngine.cancelTween()
		end
		local _, _, finalRoot = getCharacter()
		if finalRoot and (finalRoot.Position - position).Magnitude <= 1.5 then
			reached = true
		end
		if reached then
			postMoveWait(job)
		end
		return reached
	end

	function MovementEngine.walk(position, job)
		local timeout = FarmState.Numbers.MoveTimeout
		local arrival = FarmState.Numbers.ArrivalDistance
		local startedAt = os.clock()
		local waypoints = nil
		local waypointIndex = 1
		if FarmState.Flags.UsePathfinding then
			local _, _, root = getCharacter()
			if root then
				local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
				local computed = pcall(function()
					path:ComputeAsync(root.Position, position)
				end)
				if computed and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end
		end
		local lastGoal = nil
		local lastIssue = 0
		while jobAlive(job) and os.clock() - startedAt < timeout do
			local _, humanoid, root = getCharacter()
			if not root then
				return false
			end
			if flatDistance(root.Position, position) <= arrival then
				return true
			end
			local goal = position
			if waypoints then
				while waypoints[waypointIndex] and flatDistance(root.Position, waypoints[waypointIndex].Position) <= 3 do
					waypointIndex = waypointIndex + 1
				end
				local waypoint = waypoints[waypointIndex]
				if waypoint then
					goal = waypoint.Position
					if waypoint.Action == Enum.PathWaypointAction.Jump then
						humanoid.Jump = true
					end
				end
			end
			if goal ~= lastGoal or os.clock() - lastIssue >= 1.5 then
				humanoid:MoveTo(goal)
				lastGoal = goal
				lastIssue = os.clock()
			end
			task.wait(0.1)
		end
		return false
	end

	function MovementEngine.moveTo(position, options)
		local job = options and options.job or nil
		local method = FarmState.Selections.MovementMethod
		local reached = false
		if method == "Teleport" then
			reached = MovementEngine.teleport(position, job)
		elseif method == "Tween" then
			reached = MovementEngine.tween(position, job)
		else
			reached = MovementEngine.walk(position, job)
			if not reached and jobAlive(job) then
				reached = MovementEngine.tween(position, job)
			end
		end
		MovementEngine.release()
		return reached
	end

	local function standPosition(position, humanoid, root)
		return position + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
	end

	local Sequencer = {
		queue = {},
		current = nil,
		counter = 0,
		wasBusy = false,
		idleSince = nil,
		origin = nil,
		manualRan = false,
		running = false,
	}

	function Sequencer.submit(job)
		job.key = job.key or job.owner
		local current = Sequencer.current
		if current and current.key == job.key and not current.cancelled then
			return false
		end
		for _, queued in ipairs(Sequencer.queue) do
			if queued.key == job.key then
				return false
			end
		end
		Sequencer.counter = Sequencer.counter + 1
		job.order = Sequencer.counter
		job.timeout = job.timeout or 25
		table.insert(Sequencer.queue, job)
		if current and job.priority >= ManualPriority and current.priority < ManualPriority then
			current.cancelled = true
			current.preempted = true
		end
		return true
	end

	function Sequencer.removeOwner(owner)
		for index = #Sequencer.queue, 1, -1 do
			if Sequencer.queue[index].owner == owner then
				table.remove(Sequencer.queue, index)
			end
		end
		if Sequencer.current and Sequencer.current.owner == owner then
			Sequencer.current.cancelled = true
			Sequencer.current.preempted = false
		end
	end

	function Sequencer.clear()
		Sequencer.queue = {}
		if Sequencer.current then
			Sequencer.current.cancelled = true
			Sequencer.current.preempted = false
		end
	end

	local function pickNextJob()
		local bestIndex = nil
		for index, job in ipairs(Sequencer.queue) do
			local best = bestIndex and Sequencer.queue[bestIndex] or nil
			if not best or job.priority > best.priority or (job.priority == best.priority and job.order < best.order) then
				bestIndex = index
			end
		end
		if bestIndex then
			return table.remove(Sequencer.queue, bestIndex)
		end
		return nil
	end

	local function runJob(job)
		Sequencer.running = true
		Sequencer.current = job
		job.cancelled = false
		job.lastMoveDelayed = false
		FarmState.Action = job.owner
		if job.priority >= ManualPriority then
			Sequencer.manualRan = true
		end
		job.alive = function()
			return jobAlive(job)
		end
		local watchdog = task.delay(job.timeout, function()
			if Sequencer.current == job then
				job.cancelled = true
				job.preempted = false
			end
		end)
		local ok, err = pcall(job.run, job.alive, job)
		pcall(task.cancel, watchdog)
		if not ok then
			FarmState.Status.LastError = tostring(err)
		end
		MovementEngine.release()
		Sequencer.current = nil
		if job.marker then
			Marker.hide()
		end
		if job.cancelled and job.preempted and not job.requeued and not unloaded then
			job.requeued = true
			job.preempted = false
			job.cancelled = false
			table.insert(Sequencer.queue, job)
		end
		if not unloaded and not job.lastMoveDelayed then
			waitInterruptible(ActionDelay, nil)
		end
		Sequencer.running = false
	end

	local function sequencerStep()
		if Sequencer.running then
			return
		end
		if #Sequencer.queue == 0 then
			if Sequencer.wasBusy then
				Sequencer.idleSince = Sequencer.idleSince or os.clock()
				if os.clock() - Sequencer.idleSince >= 1 then
					Sequencer.wasBusy = false
					Sequencer.idleSince = nil
					local origin = Sequencer.origin
					Sequencer.origin = nil
					FarmState.Action = "Idle"
					if origin and not Sequencer.manualRan and getCharacter() then
						MovementEngine.moveTo(origin, nil)
					end
					Sequencer.manualRan = false
				end
			end
			return
		end
		Sequencer.idleSince = nil
		if not Sequencer.wasBusy then
			Sequencer.wasBusy = true
			Sequencer.manualRan = false
			local _, _, root = getCharacter()
			Sequencer.origin = root and root.Position or nil
		end
		local job = pickNextJob()
		if job then
			runJob(job)
		end
	end

	local CharacterController = { originals = setmetatable({}, { __mode = "k" }) }

	function CharacterController.apply()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local desired = FarmState.Desired.WalkSpeed
		if desired then
			if CharacterController.originals[humanoid] == nil then
				CharacterController.originals[humanoid] = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= desired then
				humanoid.WalkSpeed = desired
			end
		else
			local original = CharacterController.originals[humanoid]
			if original ~= nil then
				humanoid.WalkSpeed = original
				CharacterController.originals[humanoid] = nil
			end
		end
	end

	function CharacterController.restoreAll()
		for humanoid, original in pairs(CharacterController.originals) do
			pcall(function()
				humanoid.WalkSpeed = original
			end)
			CharacterController.originals[humanoid] = nil
		end
	end

	onCleanup(CharacterController.restoreAll)

	local Caches = {
		loot = {},
		chest = {},
		blacklist = setmetatable({}, { __mode = "k" }),
		attempts = setmetatable({}, { __mode = "k" }),
	}

	local function classifyPart(instance)
		if not instance:IsA("BasePart") then
			return
		end
		local group = instance.CollisionGroup
		if group == GameData.Pickup.LootGroup and instance:GetAttribute(GameData.Pickup.LootAttribute) ~= nil then
			Caches.loot[instance] = true
		elseif group == GameData.Pickup.ChestGroup and instance:GetAttribute(GameData.Pickup.ChestAttribute) ~= nil then
			Caches.chest[instance] = true
		end
	end

	local function nearestPart(set, origin, accept)
		local best = nil
		local bestDistance = nil
		for part in pairs(set) do
			if part.Parent == nil or not part:IsDescendantOf(Workspace) then
				set[part] = nil
			elseif accept(part) then
				local distance = (part.Position - origin).Magnitude
				if not bestDistance or distance < bestDistance then
					best = part
					bestDistance = distance
				end
			end
		end
		return best
	end

	local function countSet(set)
		local count = 0
		for _ in pairs(set) do
			count = count + 1
		end
		return count
	end

	local function acceptLoot(part)
		local blockedUntil = Caches.blacklist[part]
		if blockedUntil and blockedUntil > os.clock() then
			return false
		end
		return part:GetAttribute(GameData.Pickup.LootAttribute) ~= nil
	end

	local function minRarityIndex(selectionKey)
		return table.find(GameData.RarityOrder, FarmState.Selections[selectionKey]) or 1
	end

	local function acceptChest(part)
		local blockedUntil = Caches.blacklist[part]
		if blockedUntil and blockedUntil > os.clock() then
			return false
		end
		local tier = GameData.Formulas.rarityIndex(part:GetAttribute(GameData.Pickup.ChestAttribute))
		if not tier then
			return false
		end
		return tier >= minRarityIndex("MinRarityCollect")
	end

	local function hasTool(character)
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then
				return true
			end
		end
		return false
	end

	local function findPlot()
		local plots = Workspace:FindFirstChild(GameData.Names.PlotsFolder)
		if not plots then
			return nil
		end
		for _, plot in ipairs(plots:GetChildren()) do
			if plot:IsA("Model") and plot:GetAttribute(GameData.Names.PlotOwnerAttribute) == LocalPlayer.UserId then
				return plot
			end
		end
		return nil
	end

	local function targetPosition(targetName)
		local _, humanoid, root = getCharacter()
		if not root then
			return nil
		end
		local plot = findPlot()
		if not plot then
			return nil
		end
		for _, target in ipairs(GameData.Targets) do
			if target.name == targetName then
				local instance = resolve(plot, table.unpack(target.path))
				if instance and instance:IsA("BasePart") then
					return standPosition(instance.Position + Vector3.new(0, instance.Size.Y / 2, 0), humanoid, root)
				end
				if instance and instance:IsA("Model") then
					return standPosition(instance:GetPivot().Position, humanoid, root)
				end
			end
		end
		return nil
	end

	local function abilityReady(abilityId)
		local now = Workspace:GetServerTimeNow()
		local readyAt = LocalPlayer:GetAttribute(string.format(GameData.Names.AbilityAttributePattern.Ready, abilityId))
		local endAt = LocalPlayer:GetAttribute(string.format(GameData.Names.AbilityAttributePattern.End, abilityId))
		if type(readyAt) ~= "number" then
			readyAt = 0
		end
		if type(endAt) ~= "number" then
			endAt = 0
		end
		return readyAt <= now and endAt <= now, readyAt - now
	end

	local function chestCostFresh()
		local cost = Live.chestCost
		if cost and cost.at >= Live.holdChangedAt - 3 then
			return cost
		end
		return nil
	end

	local Actions = {}

	local function chainPriority(name)
		for index, chainName in ipairs(GameData.ProgressChain) do
			if chainName == name then
				return 60 - index * 10
			end
		end
		return 10
	end

	local function addAction(definition)
		definition.priority = chainPriority(definition.name)
		table.insert(Actions, definition)
	end

	local function pruneDisabled()
		for _, action in ipairs(Actions) do
			if not effective(action) then
				Sequencer.removeOwner(action.name)
			end
		end
	end

	local function pendingEmployees()
		local pending = {}
		local now = os.clock()
		for _, employee in ipairs(GameData.Employees) do
			local wanted = FarmState.Flags["Employee_" .. employee.key] or FarmState.Flags.AutoProgress
			local owned = LocalPlayer:GetAttribute(employee.attr) == true
			local disabled = LocalPlayer:GetAttribute(GameData.Names.EmployeeAttributePrefix .. employee.key) == false
			local recent = Live.employeeFired[employee.key] and now - Live.employeeFired[employee.key] < 5
			if wanted and owned and disabled and not recent then
				table.insert(pending, employee.key)
			end
		end
		return pending
	end

	local function traderDesired()
		local trader = GameData.Trader
		local raw = FarmState.Numbers.TraderThreshold
		return math.clamp(math.round(raw * 10) / 10, trader.TRADER_MIN, trader.TRADER_MAX)
	end

	local TouchState = { entries = {}, objects = {}, tab = nil }

	local function scanTouchParts()
		local entries = {}
		local plots = Workspace:FindFirstChild(GameData.Names.PlotsFolder)
		local plotName = LocalPlayer:GetAttribute(GameData.Names.AssignedPlotAttribute)
		local plot = nil
		if plots and type(plotName) == "string" then
			plot = plots:FindFirstChild(plotName)
		end
		if plot then
			local used = {}
			for _, descendant in ipairs(plot:GetDescendants()) do
				local part = descendant.Parent
				if descendant:IsA("TouchTransmitter") and part and part:IsA("BasePart") then
					used[part.Name] = (used[part.Name] or 0) + 1
					local title = part.Name
					if used[part.Name] > 1 then
						title = part.Name .. " " .. tostring(used[part.Name])
					end
					table.insert(entries, { title = title, part = part })
				end
			end
		end
		return entries
	end

	local function enabledTouchParts()
		local parts = {}
		for _, entry in ipairs(TouchState.entries) do
			if FarmState.Flags["Touch_" .. entry.title] and entry.part.Parent then
				table.insert(parts, entry.part)
			end
		end
		return parts
	end

	local function buildActions()
		addAction({
			name = "AutoTouch",
			flag = "AutoTouch",
			chain = false,
			direct = false,
			resources = { "Character" },
			isEnabled = function()
				for _, entry in ipairs(TouchState.entries) do
					if FarmState.Flags["Touch_" .. entry.title] then
						return true
					end
				end
				return false
			end,
			canRun = function()
				return getCharacter() ~= nil and typeof(firetouchinterest) == "function" and #enabledTouchParts() > 0
			end,
			run = function(alive)
				local _, _, root = getCharacter()
				if not root then
					return
				end
				for _, part in ipairs(enabledTouchParts()) do
					if not alive() then
						return
					end
					pcall(function()
						firetouchinterest(root, part, 0)
						firetouchinterest(root, part, 1)
					end)
				end
			end,
		})
		addAction({
			name = "CollectLoot",
			flag = "CollectLoot",
			chain = true,
			direct = false,
			resources = { "Character", "Movement" },
			canRun = function()
				local _, _, root = getCharacter()
				if not root then
					return false
				end
				return nearestPart(Caches.loot, root.Position, acceptLoot) ~= nil
			end,
			run = function(alive, job)
				local _, humanoid, root = getCharacter()
				if not root then
					return
				end
				local part = nearestPart(Caches.loot, root.Position, acceptLoot)
				if not part then
					return
				end
				local attempts = (Caches.attempts[part] or 0) + 1
				Caches.attempts[part] = attempts
				if attempts >= 4 then
					Caches.blacklist[part] = os.clock() + 30
				end
				FarmState.Status.Target = "Loot tier " .. tostring(part:GetAttribute(GameData.Pickup.LootAttribute))
				MovementEngine.moveTo(standPosition(part.Position, humanoid, root), { job = job })
			end,
		})
		addAction({
			name = "CollectChest",
			flag = "CollectChest",
			chain = true,
			direct = false,
			resources = { "Character", "Movement" },
			canRun = function()
				local character, _, root = getCharacter()
				if not root or hasTool(character) then
					return false
				end
				if LocalPlayer:GetAttribute("holdingChest") ~= nil then
					return false
				end
				return nearestPart(Caches.chest, root.Position, acceptChest) ~= nil
			end,
			run = function(alive, job)
				local _, humanoid, root = getCharacter()
				if not root then
					return
				end
				local part = nearestPart(Caches.chest, root.Position, acceptChest)
				if not part then
					return
				end
				local attempts = (Caches.attempts[part] or 0) + 1
				Caches.attempts[part] = attempts
				if attempts >= 4 then
					Caches.blacklist[part] = os.clock() + 30
				end
				local tier = part:GetAttribute(GameData.Pickup.ChestAttribute)
				FarmState.Status.Target = "Chest " .. tostring(GameData.RarityOrder[tier] or tier)
				MovementEngine.moveTo(standPosition(part.Position, humanoid, root), { job = job })
			end,
		})
		addAction({
			name = "UnlockChest",
			flag = "UnlockChest",
			chain = true,
			direct = true,
			resources = {},
			remote = "UnlockChest",
			canRun = function()
				local held = LocalPlayer:GetAttribute("holdingChest")
				if type(held) ~= "string" or held == "" then
					return false
				end
				local tier = GameData.Formulas.rarityIndex(GameData.Formulas.chestTier(held))
				if not tier or tier < minRarityIndex("MinRarityUnlock") then
					return false
				end
				local cost = chestCostFresh()
				if not cost or not Live.money then
					return false
				end
				if not GameData.Formulas.canAfford(Live.money, cost.price) then
					return false
				end
				local sent = Live.unlockSent
				if sent and sent.key == held and os.clock() - sent.at < 4 then
					return false
				end
				return true
			end,
			run = function()
				Live.unlockSent = { key = LocalPlayer:GetAttribute("holdingChest"), at = os.clock() }
				RemoteGate.send("UnlockChest")
			end,
		})
		addAction({
			name = "UseAbilities",
			flag = "UseAbilities",
			chain = true,
			direct = true,
			resources = {},
			remote = "UseAbility",
			canRun = function()
				local now = os.clock()
				for _, ability in ipairs(GameData.Abilities) do
					local recent = Live.abilityFired[ability.id] and now - Live.abilityFired[ability.id] < 5
					if FarmState.Selections.Abilities[ability.id] and not recent and abilityReady(ability.id) then
						return true
					end
				end
				return false
			end,
			run = function()
				local now = os.clock()
				for _, ability in ipairs(GameData.Abilities) do
					local recent = Live.abilityFired[ability.id] and now - Live.abilityFired[ability.id] < 5
					if FarmState.Selections.Abilities[ability.id] and not recent and abilityReady(ability.id) then
						Live.abilityFired[ability.id] = os.clock()
						RemoteGate.send("UseAbility", ability.id)
					end
				end
			end,
		})
		addAction({
			name = "EmployeeSync",
			flag = "EmployeeSync",
			chain = true,
			direct = true,
			resources = {},
			remote = "EmployeeToggle",
			isEnabled = function()
				if FarmState.Flags.AutoProgress then
					return true
				end
				for _, employee in ipairs(GameData.Employees) do
					if FarmState.Flags["Employee_" .. employee.key] then
						return true
					end
				end
				return false
			end,
			canRun = function()
				return #pendingEmployees() > 0
			end,
			run = function()
				for _, key in ipairs(pendingEmployees()) do
					Live.employeeFired[key] = os.clock()
					RemoteGate.send("EmployeeToggle", key, true)
				end
			end,
		})
		addAction({
			name = "TraderThreshold",
			flag = "TraderThreshold",
			chain = false,
			direct = true,
			resources = {},
			remote = "TraderThreshold",
			canRun = function()
				if LocalPlayer:GetAttribute("GP_FishTrader") ~= true then
					return false
				end
				local desired = traderDesired()
				local current = LocalPlayer:GetAttribute("TraderThreshold")
				if type(current) ~= "number" then
					current = GameData.Trader.TRADER_DEFAULT
				end
				if math.abs(current - desired) < 0.001 then
					return false
				end
				local sent = Live.traderSent
				if sent and sent.value == desired and os.clock() - sent.at < 10 then
					return false
				end
				return true
			end,
			run = function()
				local desired = traderDesired()
				Live.traderSent = { value = desired, at = os.clock() }
				RemoteGate.send("TraderThreshold", desired)
			end,
		})
	end

	runSetup("Actions", buildActions)

	local roundRobin = 0

	local function submitAction(action)
		if not effective(action) then
			return
		end
		local ok, runnable = pcall(action.canRun)
		if ok and runnable then
			Sequencer.submit({ owner = action.name, key = action.name, priority = action.priority, run = action.run })
		end
	end

	local function orchestratorStep()
		roundRobin = roundRobin + 1
		local candidates = {}
		for _, action in ipairs(Actions) do
			if not action.direct then
				table.insert(candidates, action)
			end
		end
		table.sort(candidates, function(a, b)
			if a.priority ~= b.priority then
				return a.priority > b.priority
			end
			return a.name < b.name
		end)
		local index = 1
		while index <= #candidates do
			local groupEnd = index
			while candidates[groupEnd + 1] and candidates[groupEnd + 1].priority == candidates[index].priority do
				groupEnd = groupEnd + 1
			end
			local size = groupEnd - index + 1
			for offset = 0, size - 1 do
				pcall(submitAction, candidates[index + (offset + roundRobin) % size])
			end
			index = groupEnd + 1
		end
	end

	local Stats = { dirty = true, folder = nil, folderConnections = {} }
	local Panels = {}

	local function markDirty()
		Stats.dirty = true
	end

	local function disconnectList(list)
		for _, connection in ipairs(list) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(list)
	end

	onCleanup(function()
		disconnectList(Stats.folderConnections)
	end)

	local function bindLeaderstats(folder)
		if Stats.folder == folder then
			return
		end
		disconnectList(Stats.folderConnections)
		Stats.folder = folder
		local function watchChild(child)
			if child:IsA("ValueBase") then
				table.insert(Stats.folderConnections, track(child.Changed:Connect(markDirty)))
			end
			markDirty()
		end
		if folder then
			table.insert(Stats.folderConnections, track(folder.ChildAdded:Connect(watchChild)))
			table.insert(Stats.folderConnections, track(folder.ChildRemoved:Connect(markDirty)))
			for _, child in ipairs(folder:GetChildren()) do
				watchChild(child)
			end
		end
		markDirty()
	end

	local function startStatistics()
		track(LocalPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				bindLeaderstats(child)
			end
		end))
		track(LocalPlayer.AttributeChanged:Connect(markDirty))
		task.spawn(function()
			local folder = LocalPlayer:WaitForChild("leaderstats", 10)
			if folder and not unloaded then
				bindLeaderstats(folder)
			end
		end)
	end

	local function formatStatValue(value)
		local valueType = typeof(value)
		if valueType == "number" then
			return GameData.Formulas.commas(value)
		end
		if valueType == "string" then
			return value
		end
		if valueType == "boolean" then
			return tostring(value)
		end
		return valueType
	end

	local function setPanel(panel, text)
		if panel and panel.controller and panel.last ~= text then
			panel.last = text
			panel.controller:SetContent(text)
		end
	end

	local function sortedLines(entries)
		table.sort(entries, function(a, b)
			return string.lower(a.name) < string.lower(b.name)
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

	local function refreshStatistics()
		if not Stats.dirty then
			return
		end
		Stats.dirty = false
		local leaderEntries = {}
		local folder = Stats.folder
		if folder and folder.Parent then
			for _, child in ipairs(folder:GetChildren()) do
				local value = child.ClassName
				if child:IsA("ValueBase") then
					value = child.Value
				end
				table.insert(leaderEntries, { name = child.Name, text = child.Name .. ": " .. formatStatValue(value) })
			end
		end
		local attributeEntries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeEntries, { name = name, text = name .. ": " .. formatStatValue(value) })
		end
		setPanel(Panels.leaderstats, sortedLines(leaderEntries))
		setPanel(Panels.attributes, sortedLines(attributeEntries))
	end

	local function formatSeconds(seconds)
		seconds = math.max(0, math.floor(seconds))
		return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
	end

	local function nextGoalText()
		local lines = {}
		local held = LocalPlayer:GetAttribute("holdingChest")
		if type(held) == "string" and held ~= "" then
			local cost = chestCostFresh()
			if cost and Live.money then
				local current = GameData.Formulas.formatBig(Live.money)
				if GameData.Formulas.canAfford(Live.money, cost.price) then
					table.insert(lines, string.format("%s unlock: price %s, current %s, remaining $0", held, GameData.Formulas.formatPrice(cost.price), current))
				else
					local remaining = cost.price - GameData.Formulas.bigToNumber(Live.money)
					table.insert(lines, string.format("%s unlock: price %s, current %s, remaining %s", held, GameData.Formulas.formatPrice(cost.price), current, GameData.Formulas.formatPrice(remaining)))
				end
			else
				table.insert(lines, held .. " unlock: waiting for price and money data")
			end
		else
			table.insert(lines, "No chest held: collect a chest from the dock")
		end
		if Live.collectionKnown then
			local nextUnit = nil
			for unitNumber = 1, GameData.Collection.TotalUnits do
				if not Live.collection[unitNumber] then
					nextUnit = unitNumber
					break
				end
			end
			if nextUnit then
				local chestKey, chance, rarity = GameData.Formulas.unitSource(nextUnit)
				if chestKey then
					table.insert(lines, string.format("Collection: next Unit%d from %s (%s) at %s%%, %d of %d found", nextUnit, chestKey, rarity, tostring(chance), countSet(Live.collection), GameData.Collection.TotalUnits))
				else
					table.insert(lines, string.format("Collection: next Unit%d has no known source, %d of %d found", nextUnit, countSet(Live.collection), GameData.Collection.TotalUnits))
				end
			else
				table.insert(lines, "Collection: all units found")
			end
		else
			table.insert(lines, "Collection: no data yet")
		end
		for _, ability in ipairs(GameData.Abilities) do
			local ready, remaining = abilityReady(ability.id)
			if ready then
				table.insert(lines, ability.name .. ": ready, remaining 0:00")
			else
				table.insert(lines, ability.name .. ": ready in " .. formatSeconds(remaining))
			end
		end
		return table.concat(lines, "\n")
	end

	local function farmStatusText()
		return string.format(
			"Action: %s\nTarget: %s\nLoot parts: %d\nChest parts: %d\nQueued jobs: %d\nLast error: %s",
			FarmState.Action,
			tostring(FarmState.Status.Target or "None"),
			countSet(Caches.loot),
			countSet(Caches.chest),
			#Sequencer.queue,
			tostring(FarmState.Status.LastError or "None")
		)
	end

	local function employeeStatusText()
		local lines = {}
		for _, employee in ipairs(GameData.Employees) do
			local owned = LocalPlayer:GetAttribute(employee.attr) == true
			local disabled = LocalPlayer:GetAttribute(GameData.Names.EmployeeAttributePrefix .. employee.key) == false
			table.insert(lines, string.format("%s: %s, %s", employee.name, owned and "Owned" or "Not owned", disabled and "Disabled" or "Enabled"))
		end
		return table.concat(lines, "\n")
	end

	local function refreshPanels()
		setPanel(Panels.nextGoal, nextGoalText())
		setPanel(Panels.farmStatus, farmStatusText())
		setPanel(Panels.employeeStatus, employeeStatusText())
		setPanel(Panels.touchStatus, string.format("Plot: %s\nTouch parts found: %d\nTouch support: %s", tostring(LocalPlayer:GetAttribute(GameData.Names.AssignedPlotAttribute) or "None"), #TouchState.entries, typeof(firetouchinterest) == "function" and "Available" or "Missing"))
	end

	local function connectSignals()
		local function connect(name, handler)
			local remote = Remotes[name]
			if remote and remote:IsA("RemoteEvent") then
				track(remote.OnClientEvent:Connect(function(...)
					pcall(handler, ...)
				end))
			end
		end
		connect("UpdateCurrencyEvent", function(_, newMoney)
			if type(newMoney) == "table" and type(newMoney.m) == "number" and type(newMoney.e) == "number" then
				Live.money = { m = newMoney.m, e = newMoney.e }
			end
		end)
		connect("UpdateChestUnlockCost", function(price)
			if type(price) == "number" then
				Live.chestCost = { price = price, at = os.clock() }
			end
		end)
		connect("UpdateCollection", function(ids)
			if type(ids) == "table" then
				Live.collection = {}
				for _, id in ipairs(ids) do
					Live.collection[id] = true
				end
				Live.collectionKnown = true
			end
		end)
	end

	local function startRemoteResolution()
		track(LocalPlayer:GetAttributeChangedSignal("holdingChest"):Connect(function()
			Live.holdChangedAt = os.clock()
		end))
		task.spawn(function()
			ReplicatedStorage:WaitForChild(GameData.Names.RemoteFolder, 10)
			for name, schema in pairs(RemoteSchema) do
				if not Remotes[name] then
					Remotes[name] = resolve(ReplicatedStorage, table.unpack(schema.path))
				end
			end
			if unloaded then
				return
			end
			local found = 0
			local missing = {}
			for name in pairs(RemoteSchema) do
				if Remotes[name] then
					found = found + 1
				else
					table.insert(missing, name)
				end
			end
			table.sort(missing)
			local text = string.format("%d found, %d missing", found, #missing)
			if #missing > 0 then
				local names = {}
				for index = 1, math.min(3, #missing) do
					table.insert(names, missing[index])
				end
				text = text .. ": " .. table.concat(names, ", ")
			end
			notify("Remote Check", text, 4)
			connectSignals()
		end)
	end

	local function startCaches()
		track(Workspace.DescendantAdded:Connect(function(instance)
			pcall(classifyPart, instance)
		end))
		task.spawn(function()
			local scanned = 0
			for _, descendant in ipairs(Workspace:GetDescendants()) do
				if unloaded then
					return
				end
				pcall(classifyPart, descendant)
				scanned = scanned + 1
				if scanned % 400 == 0 then
					task.wait()
				end
			end
		end)
	end

	local function startAntiAfk()
		track(LocalPlayer.Idled:Connect(function()
			if not FarmState.Flags.AntiAfk then
				return
			end
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end))
	end

	local lastInvalidNotify = 0

	local function startClickDestination()
		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed or not FarmState.Flags.ClickDestination then
				return
			end
			local inputType = input.UserInputType
			if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
				return
			end
			local camera = Workspace.CurrentCamera
			local character, humanoid, root = getCharacter()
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
			params.FilterDescendantsInstances = { character }
			local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 5 then
				if os.clock() - lastInvalidNotify > 4 then
					lastInvalidNotify = os.clock()
					notify("Click Destination", "No valid destination", 2)
				end
				return
			end
			local destination = standPosition(result.Position, humanoid, root)
			Sequencer.removeOwner("ManualClick")
			Sequencer.submit({
				owner = "ManualClick",
				priority = ManualPriority,
				marker = true,
				timeout = 40,
				run = function(alive, job)
					Marker.show(destination)
					MovementEngine.moveTo(destination, { job = job })
				end,
			})
		end))
	end

	local TouchEntries = {}

	local function getTouchFunction()
		local ok, touchFn = pcall(function()
			return firetouchinterest
		end)
		if ok and type(touchFn) == "function" then
			return touchFn
		end
		return nil
	end

	local function anyTouchEnabled()
		for _, entry in ipairs(TouchEntries) do
			if FarmState.Flags[entry.flagKey] then
				return true
			end
		end
		return false
	end

	local function touchStep()
		local _, _, root = getCharacter()
		if not root then
			return
		end
		local touchFn = getTouchFunction()
		if not touchFn then
			notifyOnce("no_touch", "Auto", "firetouchinterest is not available in this executor")
			return
		end
		for _, entry in ipairs(TouchEntries) do
			if FarmState.Flags[entry.flagKey] and entry.part.Parent then
				pcall(function()
					touchFn(root, entry.part, 0)
					task.wait()
					touchFn(root, entry.part, 1)
				end)
			end
		end
	end

	local AutoTouch = { entries = {}, known = {}, warned = false }

	local function touchFunction()
		local ok, fn = pcall(function()
			return firetouchinterest
		end)
		if ok and typeof(fn) == "function" then
			return fn
		end
		return nil
	end

	local function autoTouchStep()
		local fire = touchFunction()
		if not fire then
			if not AutoTouch.warned then
				AutoTouch.warned = true
				notify("Auto", "Executor does not support firetouchinterest", 4)
			end
			return
		end
		local _, _, root = getCharacter()
		if not root then
			return
		end
		for _, entry in ipairs(AutoTouch.entries) do
			if FarmState.Flags[entry.key] and entry.part.Parent then
				pcall(function()
					fire(root, entry.part, 0)
					task.wait()
					fire(root, entry.part, 1)
				end)
			end
		end
	end

	local function autoTouchActive()
		for _, entry in ipairs(AutoTouch.entries) do
			if FarmState.Flags[entry.key] then
				return true
			end
		end
		return false
	end

	local function startLoops()
		setLoop("ActionSequencer", nil, function()
			return 0.05
		end, sequencerStep)
		setLoop("FarmOrchestrator", nil, function()
			return FarmState.Numbers.FarmLoopDelay
		end, orchestratorStep)
		setLoop("CharacterController", nil, function()
			return 0.2
		end, CharacterController.apply)
		setLoop("StatisticsRefresh", nil, function()
			return 0.75
		end, refreshStatistics)
		setLoop("PanelRefresh", nil, function()
			return 1
		end, refreshPanels)
		setLoop("TouchTrigger", anyTouchEnabled, function()
			return FarmState.Numbers.TouchDelay + jitter()
		end, touchStep)
		setLoop("AutoTouch", autoTouchActive, function()
			return math.max(FarmState.Numbers.RemoteLoopDelay, 0.1) + jitter()
		end, autoTouchStep)
		for _, action in ipairs(Actions) do
			if action.direct then
				setLoop("Direct_" .. action.name, function()
					return effective(action)
				end, function()
					local schema = RemoteSchema[action.remote]
					local minimum = schema and schema.minInterval or 0.1
					return math.max(FarmState.Numbers.RemoteLoopDelay, minimum) + jitter()
				end, function()
					local ok, runnable = pcall(action.canRun)
					if ok and runnable then
						action.run(function()
							return not unloaded
						end)
					end
				end)
			end
		end
	end

	local resetters = {}
	local automationToggles = {}
	local automationFlags = {}

	local function addTab(name, description)
		local host = Window or Gui
		local tab = host:CreateTab({ Name = name, Description = description })
		table.insert(Handle.Tabs, tab)
		if not Handle.Tab then
			Handle.Tab = tab
		end
		onCleanup(function()
			if tab.Frame then
				pcall(function()
					tab.Frame:Destroy()
				end)
			end
		end)
		return tab
	end

	local function addToggle(tab, flagKey, name, description, default, isAutomation, onChange)
		local object = tab:CreateToggle({
			Name = name,
			Description = description,
			Flag = FlagPrefix .. flagKey,
			CurrentValue = default == true,
			Callback = function(state)
				FarmState.Flags[flagKey] = state == true
				if onChange then
					onChange(state)
				end
				if state ~= true then
					pruneDisabled()
				end
			end,
		})
		FarmState.Flags[flagKey] = object.State() == true
		if isAutomation then
			automationToggles[flagKey] = object
			automationFlags[flagKey] = true
		end
		table.insert(resetters, function()
			object.Set(default == true)
		end)
		return object
	end

	local function addSlider(tab, numberKey, config, onChange)
		local object = tab:CreateSlider({
			Name = config.Name,
			Description = config.Description,
			Range = config.Range,
			Increment = config.Increment,
			CurrentValue = config.Default,
			Suffix = config.Suffix or "",
			Flag = FlagPrefix .. "Num_" .. numberKey,
			Callback = function(value)
				FarmState.Numbers[numberKey] = value
				if onChange then
					onChange(value)
				end
			end,
		})
		table.insert(resetters, function()
			object:Set(config.Default)
			FarmState.Numbers[numberKey] = config.Default
			if onChange then
				onChange(config.Default)
			end
		end)
		return object
	end

	local function addDropdown(tab, selectionKey, config)
		local object = tab:CreateDropdown({
			Name = config.Name,
			Description = config.Description,
			Options = config.Options,
			CurrentOption = config.Default,
			MultipleOptions = config.Multiple == true,
			Flag = FlagPrefix .. "Sel_" .. selectionKey,
			Callback = function(value)
				FarmState.Selections[selectionKey] = value
			end,
		})
		FarmState.Selections[selectionKey] = object.State()
		table.insert(resetters, function()
			if config.Multiple then
				object:Set({})
			else
				object:Set(config.Default)
			end
		end)
		return object
	end

	local function addButton(tab, name, description, interact, callback)
		local lastPress = 0
		tab:CreateButton({
			Name = name,
			Description = description,
			Interact = interact,
			Callback = function()
				if os.clock() - lastPress < 0.5 then
					return
				end
				lastPress = os.clock()
				callback()
			end,
		})
	end

	local function addPanel(tab, title, content)
		local _, _, _, controller = tab:CreateParagraph({ Title = title, Content = content })
		return { controller = controller, last = content }
	end

	local function stopAll()
		Sequencer.clear()
		for _, object in pairs(automationToggles) do
			object.Set(false)
		end
		for flagKey in pairs(automationFlags) do
			FarmState.Flags[flagKey] = false
		end
		FarmState.Flags.AutoProgress = false
		FarmState.Desired.WalkSpeed = nil
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		Marker.hide()
		MovementEngine.release()
		FarmState.Action = "Idle"
		startLoops()
	end

	local function confirmAction(title, message, confirmText, onConfirm)
		local host = Gui or Window
		if host and host.ConfirmationAction then
			host:ConfirmationAction({
				Title = title,
				Message = message,
				ConfirmText = confirmText,
				CancelText = "Cancel",
				OnConfirm = onConfirm,
			})
		else
			onConfirm()
		end
	end

	local function submitManualJob(owner, priority, withMarker, position)
		Sequencer.removeOwner(owner)
		Sequencer.submit({
			owner = owner,
			priority = priority,
			marker = withMarker,
			timeout = 40,
			run = function(alive, job)
				Marker.show(position)
				MovementEngine.moveTo(position, { job = job })
			end,
		})
	end

	local function syncWalkSpeed()
		if FarmState.Flags.WalkSpeedOverride then
			FarmState.Desired.WalkSpeed = FarmState.Numbers.WalkSpeedValue
		else
			FarmState.Desired.WalkSpeed = nil
		end
	end

	local function rebuildTouchControls()
		for _, entry in ipairs(TouchState.entries) do
			automationToggles["Touch_" .. entry.title] = nil
			automationFlags["Touch_" .. entry.title] = nil
			FarmState.Flags["Touch_" .. entry.title] = false
		end
		for _, object in ipairs(TouchState.objects) do
			pcall(function()
				object.Frame:Destroy()
			end)
		end
		TouchState.objects = {}
		TouchState.entries = scanTouchParts()
		if not TouchState.tab then
			return
		end
		for _, entry in ipairs(TouchState.entries) do
			local object = addToggle(TouchState.tab, "Touch_" .. entry.title, entry.title, "Path: " .. entry.part:GetFullName(), false, true)
			table.insert(TouchState.objects, object)
		end
	end

	local function buildAutoTab()
		local tab = addTab("Auto", "Touch parts found in your assigned plot")
		TouchState.tab = tab
		Panels.touchStatus = addPanel(tab, "Touch Parts", "Scanning your plot")
		addButton(tab, "Rescan Plot", "Searches your assigned plot again for touch parts", "Rescan", rebuildTouchControls)
		task.spawn(function()
			local waited = 0
			while waited < 20 and not unloaded and not Workspace:FindFirstChild(GameData.Names.PlotsFolder) do
				task.wait(0.5)
				waited = waited + 0.5
			end
			while waited < 20 and not unloaded and type(LocalPlayer:GetAttribute(GameData.Names.AssignedPlotAttribute)) ~= "string" do
				task.wait(0.5)
				waited = waited + 0.5
			end
			if not unloaded then
				pcall(rebuildTouchControls)
			end
		end)
	end

	local function buildStatisticsTab()
		local tab = addTab("Statistics", "Live leaderstats and player attributes")
		Panels.leaderstats = addPanel(tab, "Leaderstats", "No data")
		Panels.attributes = addPanel(tab, "Player Attributes", "No data")
	end

	local function buildFarmTab()
		local tab = addTab("Auto Farm", "Collect loot and chests on the dock")
		addToggle(tab, "AutoProgress", "Auto Progress", "Runs every automation in the progress chain: loot, chests, chest unlock, abilities and employees", false, true)
		addToggle(tab, "CollectLoot", "Collect Loot", "Moves to the nearest fish loot so the game pickup loop collects it", false, true)
		addToggle(tab, "CollectChest", "Collect Chests", "Moves to the nearest chest at or above the minimum rarity. Skipped while a tool is equipped", false, true)
		addDropdown(tab, "MinRarityCollect", {
			Name = "Minimum Rarity",
			Description = "Chests below this rarity are ignored when collecting",
			Options = GameData.RarityOrder,
			Default = GameData.RarityOrder[1],
		})
		addSlider(tab, "FarmLoopDelay", {
			Name = "Farm Loop Delay",
			Description = "How often the orchestrator looks for new work",
			Range = { 0.2, 0.5 },
			Increment = 0.05,
			Default = 0.3,
			Suffix = "s",
		})
		Panels.farmStatus = addPanel(tab, "Farm Status", "No data")
	end

	local function buildProgressTab()
		local tab = addTab("Progress", "Next goal and timed abilities")
		Panels.nextGoal = addPanel(tab, "Next Goal", "No data")
		addToggle(tab, "UseAbilities", "Auto Use Abilities", "Uses the selected abilities whenever their cooldown is ready", false, true)
		local abilityIds = {}
		for _, ability in ipairs(GameData.Abilities) do
			table.insert(abilityIds, ability.id)
		end
		addDropdown(tab, "Abilities", {
			Name = "Abilities To Use",
			Description = "Select which abilities Auto Use Abilities may trigger",
			Options = abilityIds,
			Default = abilityIds[1],
			Multiple = true,
		})
		addSlider(tab, "RemoteLoopDelay", {
			Name = "Remote Loop Delay",
			Description = "Base delay between checks of remote only automations. Never goes below the remote minimum",
			Range = { 0.5, 10 },
			Increment = 0.5,
			Default = 1,
			Suffix = "s",
		})
	end

	local function buildEmployeesTab()
		local tab = addTab("Employees", "Employee switches and fish trader price")
		for _, employee in ipairs(GameData.Employees) do
			addToggle(tab, "Employee_" .. employee.key, "Keep " .. employee.name .. " On", employee.desc .. ". Requires the matching game pass and only switches the employee back on", false, true)
		end
		addToggle(tab, "TraderThreshold", "Auto Trader Threshold", "Sends the chosen trader price to the server. Requires the Fish Trader game pass", false, true)
		addSlider(tab, "TraderThreshold", {
			Name = "Trader Threshold",
			Description = "Target market multiplier for the Fish Trader",
			Range = { GameData.Trader.TRADER_MIN, GameData.Trader.TRADER_MAX },
			Increment = GameData.Trader.Step,
			Default = GameData.Trader.TRADER_DEFAULT,
			Suffix = "x",
		})
		Panels.employeeStatus = addPanel(tab, "Employee Status", "No data")
	end

	local function buildTeleportTab()
		local tab = addTab("Teleport", "Movement options and manual destinations")
		addDropdown(tab, "MovementMethod", {
			Name = "Movement Method",
			Description = "How the character travels: Click To Move walks, Teleport is instant, Tween glides",
			Options = { "Click To Move", "Teleport", "Tween" },
			Default = "Click To Move",
		})
		addToggle(tab, "ClickDestination", "Click Destination", "When on, the next screen click or tap sets a destination", false, true)
		addToggle(tab, "ShowMarker", "Show Destination Marker", "Shows a marker at the destination until the movement finishes", true, false)
		addToggle(tab, "UsePathfinding", "Use Pathfinding", "Follows pathfinding waypoints. Affects Click To Move only", false, false)
		addSlider(tab, "TweenSpeedMultiplier", {
			Name = "Tween Speed Multiplier",
			Description = "Multiplies your current walk speed for Tween moves",
			Range = { 0.25, 4 },
			Increment = 0.05,
			Default = 1,
			Suffix = "x",
		})
		addSlider(tab, "ArrivalDistance", {
			Name = "Arrival Distance",
			Description = "Horizontal distance that counts as arrived for Click To Move",
			Range = { 1, 6 },
			Increment = 0.5,
			Default = 2,
			Suffix = " studs",
		})
		addSlider(tab, "MoveTimeout", {
			Name = "Move Timeout",
			Description = "Seconds before Click To Move gives up and falls back to Tween",
			Range = { 2, 30 },
			Increment = 1,
			Default = 8,
			Suffix = "s",
		})
		local targetNames = {}
		for _, target in ipairs(GameData.Targets) do
			table.insert(targetNames, target.name)
		end
		addDropdown(tab, "TeleportTarget", {
			Name = "Teleport Target",
			Description = "Location inside your own plot used by Move To Selected",
			Options = targetNames,
			Default = targetNames[1],
		})
		addButton(tab, "Move To Selected", "Moves to the selected plot location using the chosen movement method", "Move", function()
			local position = targetPosition(FarmState.Selections.TeleportTarget)
			if not position then
				notify("Move To Selected", "Target not found in your plot", 3)
				return
			end
			submitManualJob("ManualMove", ManualPriority, true, position)
		end)
		addButton(tab, "Cancel Movement", "Cancels the manual click job and the current manual movement", "Cancel", function()
			Sequencer.removeOwner("ManualClick")
			Sequencer.removeOwner("ManualMove")
			Marker.hide()
			MovementEngine.release()
		end)
		addButton(tab, "Teleport Home", "Asks the server to send you home", "Go Home", function()
			Sequencer.submit({
				owner = "TeleportHome",
				priority = ManualPriority - 10,
				timeout = 10,
				run = function()
					RemoteGate.send("TeleportHome")
				end,
			})
		end)
	end

	local function buildUtilsTab()
		local tab = addTab("Utils", "Utility switches and resets")
		addToggle(tab, "AntiAfk", "Anti AFK", "Prevents the idle kick while you are away", false, false)
		addButton(tab, "Stop All Automation", "Turns off every automation, clears queued jobs and stops movement", "Stop All", stopAll)
		addButton(tab, "Reset Settings", "Restores every control in this script to its default value", "Reset", function()
			confirmAction("Reset Settings", "Restore all controls to their defaults?", "Reset", function()
				stopAll()
				for _, resetFn in ipairs(resetters) do
					pcall(resetFn)
				end
			end)
		end)
	end

	local function buildExperimentalTab()
		local tab = addTab("Experimental", "Warning: features here may desync or be rejected by the server")
		addToggle(tab, "UnlockChest", "Auto Unlock Chest", "Warning: the unlock cost is read from a server event and the server result is unverified. Fires UnlockChest when the price is affordable", false, true)
		addDropdown(tab, "MinRarityUnlock", {
			Name = "Minimum Rarity",
			Description = "Held chests below this rarity are never unlocked automatically",
			Options = GameData.RarityOrder,
			Default = GameData.RarityOrder[1],
		})
		addButton(tab, "Discard Held Chest", "Warning: permanently discards the chest you are holding", "Discard", function()
			confirmAction("Discard Chest", "Discard the chest you are holding?", "Discard", function()
				if type(LocalPlayer:GetAttribute("holdingChest")) ~= "string" then
					notify("Discard Chest", "You are not holding a chest", 3)
					return
				end
				Sequencer.submit({
					owner = "DiscardChest",
					priority = ManualPriority - 10,
					timeout = 10,
					run = function()
						RemoteGate.send("DiscardChest")
					end,
				})
			end)
		end)
		addToggle(tab, "WalkSpeedOverride", "Custom Walk Speed", "Warning: the server may reset or flag a changed walk speed. The original value is restored when turned off", false, true, syncWalkSpeed)
		addSlider(tab, "WalkSpeedValue", {
			Name = "Walk Speed",
			Description = "Walk speed applied while Custom Walk Speed is on",
			Range = { 8, 100 },
			Increment = 1,
			Default = 16,
		}, syncWalkSpeed)
	end

	local function populateAuto(tab)
		for _, entry in ipairs(TouchEntries) do
			FarmState.Flags[entry.flagKey] = false
			automationToggles[entry.flagKey] = nil
			automationFlags[entry.flagKey] = nil
			pcall(function()
				entry.object.Frame:Destroy()
			end)
		end
		table.clear(TouchEntries)
		local plotName = LocalPlayer:GetAttribute(GameData.Names.AssignedPlotAttribute)
		if type(plotName) ~= "string" or plotName == "" then
			setPanel(Panels.autoStatus, "Player attribute assignedPlot is not set")
			return
		end
		local plots = Workspace:FindFirstChild(GameData.Names.PlotsFolder)
		local plot = plots and plots:FindFirstChild(plotName)
		if not plot then
			setPanel(Panels.autoStatus, "Plot not found: Workspace." .. GameData.Names.PlotsFolder .. "." .. plotName)
			return
		end
		local found = {}
		for _, descendant in ipairs(plot:GetDescendants()) do
			if descendant.ClassName == GameData.Names.TouchClassName and descendant.Parent and descendant.Parent:IsA("BasePart") then
				table.insert(found, descendant.Parent)
			end
		end
		table.sort(found, function(a, b)
			return a:GetFullName() < b:GetFullName()
		end)
		local limit = math.min(#found, GameData.Names.MaxTouchEntries)
		for index = 1, limit do
			local part = found[index]
			local fullPath = part:GetFullName()
			local flagKey = "Touch_" .. fullPath:gsub("[^%w]", "_")
			local object = addToggle(tab, flagKey, part.Name, fullPath .. ".TouchInterest", false, true)
			table.insert(TouchEntries, { part = part, flagKey = flagKey, object = object })
		end
		setPanel(Panels.autoStatus, string.format("Plot: %s\nTouch interests found: %d\nShown: %d", plotName, #found, limit))
	end

	local function buildAutoTab()
		local tab = addTab("Auto", "Touch interests found in your assigned plot")
		Panels.autoStatus = addPanel(tab, "Auto Status", "Searching for your plot")
		addSlider(tab, "TouchDelay", {
			Name = "Touch Delay",
			Description = "Seconds between touch triggers for every enabled entry",
			Range = { 0.25, 5 },
			Increment = 0.25,
			Default = 1,
			Suffix = "s",
		})
		addButton(tab, "Rescan Plot", "Searches Workspace.Plots for touch interests again using the assignedPlot player attribute", "Rescan", function()
			task.spawn(populateAuto, tab)
		end)
		task.spawn(function()
			local waited = 0
			while not unloaded and type(LocalPlayer:GetAttribute(GameData.Names.AssignedPlotAttribute)) ~= "string" and waited < 20 do
				task.wait(0.5)
				waited = waited + 0.5
			end
			if not unloaded then
				pcall(populateAuto, tab)
			end
		end)
	end

	local function touchFullPath(instance)
		local names = {}
		local node = instance
		while node and node ~= game do
			table.insert(names, 1, node.Name)
			node = node.Parent
		end
		return table.concat(names, "/")
	end

	local function buildAutoTab()
		local tab = addTab("Auto", "Touch interests inside your assigned plot")
		local function addTouch(transmitter)
			if AutoTouch.known[transmitter] or not transmitter.Parent or not transmitter.Parent:IsA("BasePart") then
				return
			end
			AutoTouch.known[transmitter] = true
			local path = touchFullPath(transmitter)
			local key = "Touch_" .. path
			table.insert(AutoTouch.entries, { key = key, part = transmitter.Parent })
			addToggle(tab, key, transmitter.Parent.Name, path, false, true)
		end
		task.spawn(function()
			local plotName = nil
			local waited = 0
			while not unloaded and waited < 30 do
				plotName = LocalPlayer:GetAttribute("assignedPlot")
				if type(plotName) == "string" and plotName ~= "" then
					break
				end
				task.wait(0.5)
				waited = waited + 0.5
			end
			if unloaded or type(plotName) ~= "string" then
				notify("Auto", "assignedPlot attribute not found", 4)
				return
			end
			local plots = Workspace:WaitForChild(GameData.Names.PlotsFolder, 10)
			local plot = plots and plots:WaitForChild(plotName, 10)
			if not plot or unloaded then
				notify("Auto", "Plot " .. plotName .. " not found", 4)
				return
			end
			for _, descendant in ipairs(plot:GetDescendants()) do
				if descendant:IsA("TouchTransmitter") then
					pcall(addTouch, descendant)
				end
			end
			track(plot.DescendantAdded:Connect(function(descendant)
				if descendant:IsA("TouchTransmitter") then
					pcall(addTouch, descendant)
				end
			end))
		end)
	end

	local function buildTabs()
		runSetup("StatisticsTab", buildStatisticsTab)
		runSetup("FarmTab", buildFarmTab)
		runSetup("AutoTab", buildAutoTab)
		runSetup("ProgressTab", buildProgressTab)
		runSetup("AutoTab", buildAutoTab)
		runSetup("EmployeesTab", buildEmployeesTab)
		runSetup("TeleportTab", buildTeleportTab)
		runSetup("UtilsTab", buildUtilsTab)
		runSetup("AutoTab", buildAutoTab)
		runSetup("ExperimentalTab", buildExperimentalTab)
	end

	unloadFn = function()
		if unloaded then
			return
		end
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		Sequencer.clear()
		for index = #cleanups, 1, -1 do
			pcall(cleanups[index])
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		if env[GuardKey] == Handle.Unload then
			env[GuardKey] = nil
		end
	end

	runSetup("Remotes", startRemoteResolution)
	runSetup("Caches", startCaches)
	runSetup("Statistics", startStatistics)
	runSetup("AntiAfk", startAntiAfk)
	runSetup("ClickDestination", startClickDestination)
	runSetup("Tabs", buildTabs)
	runSetup("Loops", startLoops)

	if #setupErrors > 0 then
		notify("Setup Error", table.concat(setupErrors, " | "), 6)
	end

	env[GuardKey] = Handle.Unload

	return Handle
end

return Framework