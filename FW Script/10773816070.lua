local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local PathfindingService = game:GetService("PathfindingService")
	local player = Players.LocalPlayer

	local GameData = {}

	GameData.Economy = { PowerEvery = 10, PowerHits = 2, HitsPerSecond = 5.5, InventoryMax = 250, FriendBoostPer = 0.1, FriendBoostMax = 0.5, StrengthDoublesMax = 8, StartCash = 0, BagMax = 180, PenMax = 7 }
	GameData.Offline = { Rate = 0.3, MinSeconds = 300, MaxSeconds = 14400 }
	GameData.PetSettings = { PerLine = 30, MaxTier = 180, SellSeconds = 60, IndexCashSeconds = 30, BeltScale = 0.8, CarryScale = 0.75, MutationEventChance = 0.01 }

	GameData.Mutations = {
		{ Index = 1, Key = "Gold", Name = "Golden", Folder = "GoldAnimals", Size = 1.5, Event = "GoldenHour" },
		{ Index = 2, Key = "Ruby", Name = "Ruby", Folder = "RubyAnimals", Size = 1.8, Event = "PetRain" },
		{ Index = 3, Key = "Emerald", Name = "Emerald", Folder = "EmeraldAnimals", Size = 2.05, Event = "LuckyWind" },
		{ Index = 4, Key = "Diamond", Name = "Diamond", Folder = "DiamondAnimals", Size = 2.25, Event = "NightTraining" },
		{ Index = 5, Key = "Rainbow", Name = "Rainbow", Folder = "RainbowAnimals", Size = 2.4, Event = "RainbowHour" }
	}

	GameData.Rarities = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6, Secret = 7, Golden = 8, Ruby = 9, Emerald = 10, Diamond = 11, Rainbow = 12 }

	GameData.BasePets = {
		{ "Chicken", "Chicken", "Common", 1, 0, 25 },
		{ "Bunny", "Bunny", "Common", 2.5, 10, 45 },
		{ "Frog", "Frog", "Common", 6, 50, 80 },
		{ "Cat", "Cat", "Common", 15, 200, 150 },
		{ "Goat", "Goat", "Common", 40, 750, 260 },
		{ "Capybara", "Capybara", "Uncommon", 100, 2500, 470 },
		{ "GoldenRetriver", "Golden Retriever", "Uncommon", 250, 7500, 850 },
		{ "Llama", "Llama", "Uncommon", 600, 20000, 1500 },
		{ "Kangaroo", "Kangaroo", "Uncommon", 1500, 50000, 2800 },
		{ "Wolf", "Wolf", "Uncommon", 4000, 120000, 5000 },
		{ "Bear", "Bear", "Rare", 10000, 300000, 9000 },
		{ "Tiger", "Tiger", "Rare", 25000, 750000, 16000 },
		{ "Lion", "Lion", "Rare", 60000, 2000000, 29000 },
		{ "Gorilla", "Gorilla", "Rare", 150000, 5000000, 52000 },
		{ "Elephant", "Elephant", "Rare", 400000, 12000000, 94000 },
		{ "SABER_TOOTHED_TIGER", "Saber-toothed Tiger", "Epic", 1000000, 30000000, 170000 },
		{ "Mamoth", "Mammoth", "Epic", 2500000, 75000000, 300000 },
		{ "Velicoraptor", "Velociraptor", "Epic", 6000000, 200000000, 550000 },
		{ "STEGOSAURUS", "Stegosaurus", "Epic", 15000000, 500000000, 980000 },
		{ "Triceratops", "Triceratops", "Epic", 40000000, 1200000000, 1800000 },
		{ "Unicorn", "Unicorn", "Legendary", 100000000, 3000000000, 3200000 },
		{ "MINOTAUR", "Minotaur", "Legendary", 250000000, 7500000000, 5700000 },
		{ "Spinosaurus", "Spinosaurus", "Legendary", 600000000, 20000000000, 10000000 },
		{ "T-Rex", "T-Rex", "Legendary", 1500000000, 50000000000, 19000000 },
		{ "Kitsune", "Kitsune", "Mythic", 4000000000, 120000000000, 33000000 },
		{ "GRIFFIN", "Griffin", "Mythic", 10000000000, 300000000000, 60000000 },
		{ "CLASSICDRAGON", "Classic Dragon", "Mythic", 25000000000, 750000000000, 110000000 },
		{ "CERBERUS", "Cerberus", "Secret", 60000000000, 2000000000000, 200000000 },
		{ "HYDRA", "Hydra", "Secret", 150000000000, 5000000000000, 350000000 },
		{ "FIREPHOENIX", "Fire Phoenix", "Secret", 400000000000, 12000000000000, 630000000 }
	}

	GameData.LimitedPets = {
		["Koala"] = { Name = "Koala", Rarity = "Rare", Bonus = 1.5 },
		["Polar Bear"] = { Name = "Polar Bear", Rarity = "Epic", Bonus = 2 },
		["PEGASUS"] = { Name = "Pegasus", Rarity = "Legendary", Bonus = 3 },
		["QILIN"] = { Name = "Qilin", Rarity = "Mythic", Bonus = 4.5 },
		["MANTICORE"] = { Name = "Manticore", Rarity = "Secret", Bonus = 6 }
	}

	local incomeSteps = { 1, 2.5, 6, 15, 40 }
	local strengthSteps = { 3, 7.5, 20, 50, 120 }

	local function threeDigits(value)
		return tonumber(string.format("%.3g", value)) or value
	end

	GameData.Tiers = {}
	for mutation = 0, #GameData.Mutations do
		local mutationInfo = GameData.Mutations[mutation]
		for base, row in ipairs(GameData.BasePets) do
			local tier = mutation * #GameData.BasePets + base
			local entry = { Tier = tier, Key = row[1], Name = row[2], Rarity = row[3], Income = row[4], Strength = row[5], IndexStrength = row[6], Mutation = mutation, Base = base }
			if mutationInfo then
				entry.Name = mutationInfo.Name .. " " .. row[2]
				entry.Rarity = mutationInfo.Name
				entry.Income = threeDigits(incomeSteps[(tier - 1) % 5 + 1] * 100 ^ ((tier - 1) // 5))
				entry.Strength = threeDigits(strengthSteps[(tier - 11) % 5 + 1] * 10 ^ ((tier - 11) // 5 * 2 + 5))
				entry.IndexStrength = threeDigits(GameData.BasePets[30][6] * 1.8 ^ (tier - 30))
			end
			GameData.Tiers[tier] = entry
		end
	end

	local bagRows = {
		{ 1, 0, "Basic" }, { 2, 200, "Basic" }, { 3.5, 2000, "Steel" }, { 6, 15000, "Steel" }, { 10, 75000, "Gold" },
		{ 16, 400000, "Gold" }, { 25, 2000000, "Diamond" }, { 40, 7500000, "Diamond" }, { 65, 25000000, "Emerald" }, { 100, 75000000, "Emerald" },
		{ 200, 250000000, "Fire" }, { 350, 800000000, "Fire" }, { 700, 2500000000, "Ice" }, { 1300, 8000000000, "Ice" }, { 2500, 25000000000, "Ocean" },
		{ 5000, 80000000000, "Ocean" }, { 9000, 250000000000, "Lightning" }, { 17000, 800000000000, "Lightning" }, { 32000, 2500000000000, "Forest" }, { 60000, 8000000000000, "Forest" },
		{ 120000, 25000000000000, "Heaven" }, { 220000, 80000000000000, "Heaven" }, { 420000, 250000000000000, "Hell" }, { 800000, 800000000000000, "Hell" }, { 1500000, 2500000000000000, "Skull" },
		{ 3000000, 8000000000000000, "Skull" }, { 5500000, 2.5e16, "Hacker" }, { 10000000, 8e16, "Hacker" }, { 20000000, 2.5e17, "Noob" }, { 40000000, 8e17, "Noob" }
	}
	GameData.Bag = {}
	for level, row in ipairs(bagRows) do
		GameData.Bag[level] = { Rate = row[1], Cost = row[2], Look = row[3] }
	end
	for level = 31, 180 do
		local step = level - 30
		local scale = incomeSteps[(step - 1) % 5 + 1] * 100 ^ ((step - 1) // 5)
		GameData.Bag[level] = { Rate = threeDigits(100000000000 * scale), Cost = threeDigits(2e18 * scale), Look = GameData.Bag[(level - 1) % 30 + 1].Look }
	end

	GameData.BagRobux = { { From = 2, To = 6, Price = 19 }, { From = 7, To = 12, Price = 49 }, { From = 13, To = 18, Price = 99 }, { From = 19, To = 24, Price = 199 }, { From = 25, To = 180, Price = 349 } }

	GameData.Pen = {
		{ Cap = 8, Cost = 0, Size = { 36, 28 } }, { Cap = 10, Cost = 500000, Size = { 40, 32 } }, { Cap = 12, Cost = 60000000, Size = { 44, 36 } },
		{ Cap = 14, Cost = 6000000000, Size = { 48, 40 } }, { Cap = 16, Cost = 600000000000, Size = { 50, 44 } },
		{ Cap = 18, Cost = 60000000000000, Size = { 53, 48 } }, { Cap = 20, Cost = 5000000000000000, Size = { 56, 52 } }
	}

	GameData.Trails = {
		{ Id = "Grey", Rarity = "Common", Mult = 1.5, Cost = 100000, Robux = 15 },
		{ Id = "Green", Rarity = "Uncommon", Mult = 2, Cost = 4000000, Robux = 29 },
		{ Id = "Blue", Rarity = "Rare", Mult = 2.5, Cost = 150000000, Robux = 49 },
		{ Id = "Purple", Rarity = "Epic", Mult = 3, Cost = 5000000000, Robux = 79 },
		{ Id = "Gold", Rarity = "Legendary", Mult = 3.5, Cost = 150000000000, Robux = 129 },
		{ Id = "Red", Rarity = "Mythic", Mult = 4, Cost = 4000000000000, Robux = 199 },
		{ Id = "Galaxy", Rarity = "Galaxy", Mult = 5, Cost = 120000000000000, Robux = 299 },
		{ Id = "Secret", Rarity = "Secret", Mult = 6, Cost = 4000000000000000, Robux = 449 },
		{ Id = "Eternal", Rarity = "Eternal", Mult = 8, Cost = 4e16, Robux = 699 },
		{ Id = "Divine", Rarity = "Divine", Mult = 10, Cost = 1.5e17, Robux = 999 }
	}

	GameData.Gear = {
		{ Id = "Slap", Name = "Slap", Cost = 500, Kind = "Melee", Slot = "Weapon", Range = 7, Cooldown = 1.5, Knock = 32 },
		{ Id = "Trap", Name = "Trap", Cost = 1000, Kind = "Trap", Slot = "Trap", Freeze = 4, Cooldown = 0.6 },
		{ Id = "SpeedCoil", Name = "Speed Coil", Cost = 2500, Kind = "Passive", Slot = "Coil", Speed = 1.4 },
		{ Id = "JumpCoil", Name = "Jump Coil", Cost = 10000, Kind = "Passive", Slot = "Coil", Jump = 2 },
		{ Id = "Bat", Name = "Bat", Cost = 50000, Kind = "Melee", Slot = "Weapon", Range = 9, Cooldown = 2.5, Knock = 48 },
		{ Id = "IronSlap", Name = "Iron Slap", Cost = 5000000, Kind = "Melee", Slot = "Weapon", Range = 8, Cooldown = 1, Knock = 58 },
		{ Id = "WebSlinger", Name = "Web Slinger", Cost = 500000000, Kind = "Ranged", Slot = "Weapon", Range = 60, Cooldown = 4, Slow = 0.45, SlowTime = 3 },
		{ Id = "FreezeRay", Name = "Freeze Ray", Cost = 50000000000, Kind = "Ranged", Slot = "Weapon", Range = 70, Cooldown = 8, Freeze = 2 }
	}
	GameData.GearRules = { Slots = { "Weapon", "Coil", "Trap" }, TrapRange = 14, TrapStock = 3, TrapMaxPlaced = 3, TrapLife = 90, TrapRadius = 2.6, HitImmunity = 3, LagTolerance = 3 }
	GameData.SafeZones = {
		{ Min = { -80, -50, -73 }, Max = { 16, 200, 47 } },
		{ Min = { -80, -50, 67 }, Max = { 16, 200, 187 } }
	}

	GameData.Belt = {
		Length = 500, Speed = 6, SpawnIntervalMany = 2.5, SpawnIntervalFew = 4, MaxOnBelt = 30,
		Offsets = { { -2, 12 }, { -1, 22 }, { 0, 26 }, { 1, 20 }, { 2, 12 }, { 3, 6 }, { 4, 2 } },
		MaxSameInRow = 2, ShowcaseChance = 0.012, ShowcaseGap = 150, ShowcaseAbove = { 5, 10 }, LowChance = 0.12, LowBelow = { 3, 6 },
		BigPetEvery = 300, HugePetEvery = 900, AnnounceAhead = 30, PickupRange = 10, LagTolerance = 4, CarryTimeout = 45, GrabShield = 1.5
	}

	GameData.Events = {
		Period = 900,
		Duration = 300,
		List = {
			{ Id = "NightTraining", Name = "Night Training", Weight = 25, Strength = 2, Mutation = "Diamond" },
			{ Id = "GoldenHour", Name = "Golden Hour", Weight = 25, Cash = 2, Mutation = "Gold" },
			{ Id = "LuckyWind", Name = "Lucky Wind", Weight = 20, Luck = 1, Mutation = "Emerald" },
			{ Id = "PetRain", Name = "Pet Rain", Weight = 20, Spawn = 2, Mutation = "Ruby" },
			{ Id = "RainbowHour", Name = "Rainbow Hour", Weight = 10, Cash = 2, Strength = 2, Mutation = "Rainbow" }
		},
		Special = {
			{ Id = "AdminAbuse", Name = "Admin Abuse", Weight = 0, Cash = 3, Strength = 3, Luck = 2, Spawn = 3, Showcase = 8, Mutation = "Next", MutationChance = 0.04 }
		},
		Seasonal = {
			{ Id = "ChristmasMagic", Name = "Christmas Magic", Weight = 0, Cash = 2, Strength = 2, Season = "Christmas", Slot = 3, Length = 900 }
		}
	}

	GameData.Season = { Season = "Christmas", CandyStripe = "rbxassetid://125647627335058", StringLights = "rbxassetid://88545740071056", Snowflake = "rbxassetid://89060558498802" }

	GameData.Passes = {
		AutoMerge = { Id = 2063179322, Price = 199 },
		DoubleCash = { Id = 2060528478, Price = 249 }
	}

	GameData.Products = {
		DoubleStrength1 = { Id = 3725090299, Price = 3, Step = 1 }, DoubleStrength2 = { Id = 3725090739, Price = 9, Step = 2 },
		DoubleStrength3 = { Id = 3725090783, Price = 24, Step = 3 }, DoubleStrength4 = { Id = 3725090812, Price = 39, Step = 4 },
		DoubleStrength5 = { Id = 3725090843, Price = 79, Step = 5 }, DoubleStrength6 = { Id = 3725090873, Price = 129, Step = 6 },
		DoubleStrength7 = { Id = 3725090924, Price = 199, Step = 7 }, DoubleStrength8 = { Id = 3725090965, Price = 299, Step = 8 },
		BagSkip1 = { Id = 3725091004, Price = 19 }, BagSkip2 = { Id = 3725091041, Price = 49 }, BagSkip3 = { Id = 3725091086, Price = 99 },
		BagSkip4 = { Id = 3725091126, Price = 199 }, BagSkip5 = { Id = 3725091174, Price = 349 },
		StrengthPack1 = { Id = 3725091216, Price = 29, Seconds = 900 }, StrengthPack2 = { Id = 3725091250, Price = 79, Seconds = 3600 },
		StrengthPack3 = { Id = 3725091289, Price = 199, Seconds = 14400 }, StrengthPack4 = { Id = 3725091311, Price = 449, Seconds = 43200 },
		StrengthPack5 = { Id = 3725091338, Price = 999, Seconds = 172800 },
		CashPack1 = { Id = 3725091384, Price = 29, Seconds = 900 }, CashPack2 = { Id = 3725091422, Price = 79, Seconds = 3600 },
		CashPack3 = { Id = 3725091462, Price = 199, Seconds = 14400 }, CashPack4 = { Id = 3725091492, Price = 449, Seconds = 43200 },
		CashPack5 = { Id = 3725091539, Price = 999, Seconds = 172800 },
		TrailGrey = { Id = 3725091585, Price = 15 }, TrailGreen = { Id = 3725091632, Price = 29 }, TrailBlue = { Id = 3725091676, Price = 49 },
		TrailPurple = { Id = 3725091724, Price = 79 }, TrailGold = { Id = 3725091777, Price = 129 }, TrailRed = { Id = 3725091821, Price = 199 },
		TrailGalaxy = { Id = 3725091866, Price = 299 }, TrailSecret = { Id = 3725091913, Price = 449 }, TrailEternal = { Id = 3725091966, Price = 699 },
		TrailDivine = { Id = 3725091991, Price = 999 },
		Egg1 = { Id = 3725092013, Price = 99, Count = 1 }, Egg3 = { Id = 3725092043, Price = 249, Count = 3 },
		Egg10 = { Id = 3725092081, Price = 799, Count = 10 }, Egg50 = { Id = 3725092101, Price = 3499, Count = 50 },
		GiftAutoMerge = { Id = 3725092122, Price = 199, Pass = "AutoMerge" }, GiftDoubleCash = { Id = 3725092178, Price = 249, Pass = "DoubleCash" }
	}
	GameData.Giftable = { Pass = true, DoubleStrength = true, StrengthPack = true, CashPack = true, Trail = true }

	GameData.Egg = {
		Name = "Mystic Egg", Model = "Legendary", Ends = 1794600000, AutoMergeAfter = 60,
		Pets = { { Key = "Koala", Chance = 50 }, { Key = "Polar Bear", Chance = 30 }, { Key = "PEGASUS", Chance = 14 }, { Key = "QILIN", Chance = 5 }, { Key = "MANTICORE", Chance = 1 } }
	}

	GameData.Rewards = {
		GroupId = 703622840, FreeGiftStrength = 5000, UpdateEventId = "7740179275770364467", UpdateName = "Admin Abuse", UpdateKind = "Event",
		UpdateStart = { year = 2026, month = 12, day = 5, hour = 15, min = 0, sec = 35 },
		UpdateEnd = { year = 2026, month = 12, day = 5, hour = 17, min = 0, sec = 35 },
		UpdateAbuse = true, UpdateHost = 3836066679, UpdatePicture = "rbxassetid://128273530653711", FollowStrength = 5000,
		FreePetTier = 10, FreePetSeconds = 180, OfflineRate = 0.3, OfflineMin = 300, OfflineMax = 14400
	}

	GameData.Tutorial = {
		Steps = {
			{ Id = "Pickup", Target = "Pet", Reward = 20 }, { Id = "Place", Target = "DropZone", Reward = 30 },
			{ Id = "Pickup2", Target = "Pet", Reward = 20 }, { Id = "Place2", Target = "DropZone", Reward = 30 },
			{ Id = "Lift", Target = "Twin", Reward = 20 }, { Id = "Merge", Target = "Twin", Reward = 30 },
			{ Id = "Train", Target = "BagMat", Reward = 50 }, { Id = "Upgrade", Target = "BagButton", Reward = 0 }
		},
		TrainSeconds = 10, RewardCash = 500, ChickenEvery = 12, ChickenAhead = 30
	}

	GameData.Afk = { IdleMinutes = 18, WarnSeconds = 60 }
	GameData.Admin = { Admins = { [3836066679] = "ProsNec", [956402906] = "ElouraXD" }, Topic = "MP_Admin_1", AbuseMinutes = 10, EventMinutes = 5, JoinOfferSeconds = 600, LogSize = 200 }
	GameData.Net = { FloodCalls = 300, FloodWindow = 5, MaxTextLength = 2000, MaxTableEntries = 600, DefaultEventCalls = 10, DefaultEventWindow = 1, DefaultInvokeCalls = 5, DefaultInvokeWindow = 2 }
	GameData.Leaderboards = { "Money", "Strength", "Merges" }
	GameData.NumberSuffixes = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg", "Uvg", "Dvg", "Tvg", "Qavg", "Qivg", "Sxvg", "Spvg", "Ocvg", "Novg", "Tg", "Utg", "Dtg", "Ttg" }
	GameData.PlayerAttributes = { "Cash", "Strength", "Income", "PunchGain", "PlotIndex", "Carrying", "HoldingTier", "HoldingLimited", "Training", "TrainBoostOffer", "TrainBoostUntil", "LiftTier", "Perk_AutoMerge", "FriendBoost", "DataLoaded", "IntroPlaying", "PerfMode" }
	GameData.Workspace = { Plots = "Plots", PlotPrefix = "Plot", PlotPets = "PlotPets", Conveyor = "Conveyor", BagMat = "BagMat", DropZone = "DropZone", BagButton = "BagButton", BagSign = "BagSign", PenSign = "PenSign", PenFloor = "PenFloor", ClientBelt = "ClientBelt", BeltModelPrefix = "Belt_" }
	GameData.WorkspaceAttributes = { "EventId", "EventEnds", "EventNextId", "EventNextStarts", "AdminBoost", "AdminBoostEnds" }
	GameData.Priority = { "FreeClaims", "EquipBest", "Purchase", "TrainBoost", "Collect", "Merge", "Train" }

	GameData.Inferred = {
		BeltForUserIdIsOwner = true,
		BeltEndMargin = 6,
		ServerLimitsUseNetDefaults = true
	}

	function GameData.PetWeight(tier)
		return 2 ^ (tier - 1)
	end

	function GameData.IncomeOf(tier, limited)
		local info = limited and GameData.LimitedPets[limited]
		return GameData.Tiers[tier].Income * (info and info.Bonus or 1)
	end

	function GameData.SellValueOf(tier, limited)
		return GameData.IncomeOf(tier, limited) * GameData.PetSettings.SellSeconds
	end

	function GameData.IndexCash(tier)
		return GameData.Tiers[tier].Income * GameData.PetSettings.IndexCashSeconds
	end

	function GameData.PlotSize(tier)
		local base = (tier - 1) % GameData.PetSettings.PerLine + 1
		local mutation = GameData.Mutations[(tier - 1) // GameData.PetSettings.PerLine]
		return (3 + 0.3 * (base - 1)) * (mutation and mutation.Size or 1)
	end

	function GameData.Reach(tier)
		return GameData.PlotSize(tier) * 0.4 + 1.8
	end

	function GameData.CarryMultiplier(strength, tier)
		local needed = GameData.Tiers[tier].Strength
		if needed <= 0 then
			return 0.9
		end
		return math.clamp(math.log(math.max(strength / needed, 1), 2) * 0.1 + 0.6, 0.6, 0.9)
	end

	function GameData.BagSkipFor(level)
		return "BagSkip" .. (level <= 6 and 1 or (level <= 12 and 2 or (level <= 18 and 3 or (level <= 24 and 4 or 5))))
	end

	function GameData.InSafeZone(position)
		for _, zone in ipairs(GameData.SafeZones) do
			if position.X >= zone.Min[1] and position.X <= zone.Max[1] and position.Z >= zone.Min[3] and position.Z <= zone.Max[3] then
				return true
			end
		end
		return false
	end

	function GameData.EventForSlot(slot)
		local roll = (slot * 2654435761 + 97) % 4294967296 % 10000 / 10000 * 100
		local total = 0
		for _, event in ipairs(GameData.Events.List) do
			total = total + event.Weight
			if roll < total then
				return event
			end
		end
		return GameData.Events.List[1]
	end

	local RemoteSchema = {}

	local function define(name, kind, status, minInterval, params, usable)
		RemoteSchema[name] = { path = "ReplicatedStorage.Remotes." .. name, kind = kind, status = status, minInterval = minInterval, params = params, usable = usable }
	end

	local seen = "verified"
	local filesOnly = "found in files, not in spy log"

	define("PickupPet", "RemoteEvent", seen, 0.5, { { name = "beltId", type = "number" } }, true)
	define("LiftPlotPet", "RemoteEvent", seen, 0.5, { { name = "petId", type = "number" } }, true)
	define("MergePet", "RemoteEvent", seen, 0.5, { { name = "targetPetId", type = "number" } }, true)
	define("DropCarry", "RemoteEvent", seen, 0.5, {}, true)
	define("TrainBoost", "RemoteEvent", seen, 1, {}, true)
	define("UpgradeBag", "RemoteEvent", seen, 1, {}, true)
	define("ClaimIndex", "RemoteEvent", seen, 0.3, { { name = "tier", type = "number" } }, true)
	define("ClaimAllIndex", "RemoteEvent", seen, 2, {}, true)
	define("EquipBest", "RemoteEvent", seen, 2, {}, true)
	define("ClaimFreePet", "RemoteEvent", seen, 2, {}, true)
	define("BuyTrail", "RemoteEvent", seen, 1, { { name = "trailId", type = "string" } }, true)
	define("Punch", "RemoteEvent", seen, 0.1, { { name = "hits", type = "number", values = "1..10" } }, false)
	define("BuyProduct", "RemoteEvent", seen, 1, { { name = "productKey", type = "string" }, { name = "giftUserId", type = "number?" } }, false)
	define("UpgradePen", "RemoteEvent", filesOnly, 1, {}, true)
	define("EquipTrail", "RemoteEvent", filesOnly, 1, { { name = "trailId", type = "string", values = "trail id or empty" } }, true)
	define("SellPets", "RemoteEvent", filesOnly, 1, { { name = "petIds", type = "table" } }, true)
	define("EquipPet", "RemoteEvent", filesOnly, 0.5, { { name = "petId", type = "number" } }, true)
	define("UnequipPet", "RemoteEvent", filesOnly, 0.5, { { name = "petId", type = "number" } }, true)
	define("BuyGear", "RemoteEvent", filesOnly, 1, { { name = "gearId", type = "string" } }, true)
	define("EquipGear", "RemoteEvent", filesOnly, 1, { { name = "gearId", type = "string" } }, true)
	define("SetAutoBuy", "RemoteEvent", filesOnly, 1, { { name = "gearId", type = "string", values = "Trap" }, { name = "enabled", type = "boolean" } }, true)
	define("ClaimFreeGift", "RemoteEvent", filesOnly, 5, {}, true)
	define("RedeemCode", "RemoteEvent", filesOnly, 3, { { name = "code", type = "string" } }, true)
	define("GoHome", "RemoteEvent", filesOnly, 2, {}, true)
	define("TutorialStep", "RemoteEvent", filesOnly, 2, { { name = "action", type = "string", values = "skip" } }, true)
	define("UseTool", "RemoteEvent", filesOnly, 1, { { name = "gearId", type = "string" }, { name = "targetUserId", type = "number?" }, { name = "position", type = "Vector3?" } }, false)
	define("AfkTeleport", "RemoteEvent", filesOnly, 60, {}, false)
	define("IntroDone", "RemoteEvent", filesOnly, 5, {}, false)
	define("SaveSettings", "RemoteEvent", filesOnly, 1, { { name = "settings", type = "table" } }, false)
	define("AdminJoin", "RemoteEvent", filesOnly, 5, { { name = "jobId", type = "string" } }, false)
	define("ReportLike", "RemoteEvent", filesOnly, 5, {}, false)
	define("ReportFavorite", "RemoteEvent", filesOnly, 5, { { name = "success", type = "boolean" } }, false)
	define("ReportGroupJoin", "RemoteEvent", filesOnly, 5, {}, false)
	define("ReportRsvp", "RemoteEvent", filesOnly, 5, { { name = "eventId", type = "string" }, { name = "going", type = "boolean" } }, false)
	define("PutDownPet", "RemoteEvent", "unverified", 1, {}, false)
	define("StateChanged", "RemoteEvent", seen, 0, { { name = "key", type = "string" }, { name = "value", type = "any" }, { name = "entry", type = "table?" } }, false)
	define("BeltSpawned", "RemoteEvent", seen, 0, { { name = "entry", type = "table" } }, false)
	define("BeltRemoved", "RemoteEvent", seen, 0, { { name = "beltId", type = "number" }, { name = "reason", type = "string" }, { name = "userId", type = "number?" } }, false)
	define("Notify", "RemoteEvent", seen, 0, { { name = "kind", type = "string" }, { name = "message", type = "string" } }, false)
	define("Effect", "RemoteEvent", seen, 0, { { name = "effect", type = "string" } }, false)
	define("Announce", "RemoteEvent", filesOnly, 0, { { name = "first", type = "any" }, { name = "second", type = "any" } }, false)
	define("AdminMsg", "RemoteEvent", "unverified", 0, {}, false)
	define("AdminFx", "RemoteEvent", "unverified", 0, {}, false)
	define("GetState", "RemoteFunction", filesOnly, 1, {}, true)
	define("GetBelt", "RemoteFunction", filesOnly, 2, {}, true)

	local generation = {}
	local connections = {}
	local toggles = {}
	local enabled = {}
	local lastFired = {}
	local notified = {}
	local remotes = {}
	local belt = {}
	local settings = { delay = 1, minTier = 1, sellTier = 0, spendPercent = 100, gear = "Slap", code = "", pet = nil, mode = "Click To Move", speed = 16, hold = 3, minRarity = "Common" }
	local data = {}
	local freePetStamp = os.clock()
	local moving = false
	local purchaseBlockedUntil = 0
	local statsDirty = true
	local unloaded = false
	local idleConn = nil
	local statsConnections = {}
	local petLookup = {}
	local moveEpoch = 0
	local naturalSpeed = nil
	local appliedSpeed = nil
	local settingFrames = {}
	local mergeSkip = {}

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

	local function notify(title, content)
		pcall(function()
			Gui:Notify({ Title = title, Content = content, Duration = 4 })
		end)
	end

	local function notifyOnce(key, title, content)
		if not notified[key] then
			notified[key] = true
			notify(title, content)
		end
	end

	local function send(name, ...)
		local schema = RemoteSchema[name]
		if unloaded or not schema or not schema.usable then
			return false, nil
		end
		local remote = remotes[name]
		if not remote then
			notifyOnce("missing" .. name, "Remote Missing", name .. " was not found")
			return false, nil
		end
		local now = os.clock()
		if now - (lastFired[name] or -math.huge) < schema.minInterval then
			return false, nil
		end
		lastFired[name] = now
		return fire(remote, ...)
	end

	local remoteFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
	local missing = {}
	local found = 0
	for name in pairs(RemoteSchema) do
		local remote = remoteFolder and remoteFolder:WaitForChild(name, 1)
		if remote then
			remotes[name] = remote
			found = found + 1
		else
			table.insert(missing, name)
		end
	end
	table.sort(missing)

	local function getCharacter()
		local char = player.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		local rootPart = char and char:FindFirstChild("HumanoidRootPart")
		if humanoid and rootPart and humanoid.Health > 0 then
			return char, humanoid, rootPart
		end
		return nil
	end

	local function toNumber(value)
		if type(value) == "number" then
			return value
		end
		local sign, layer, exponent
		if type(value) == "string" then
			local text = value:gsub("[%s,_]", "")
			local first, second = text:match("^([^;]+);([^;]+)$")
			if not first then
				return tonumber(text) or 0
			end
			sign = text:sub(1, 1) == "-" and -1 or 1
			layer = math.abs(tonumber(first) or 0)
			exponent = tonumber(second) or 0
		elseif type(value) == "table" and type(value.Exp) == "number" then
			sign, layer, exponent = value.Sign, value.Layer, value.Exp
		else
			return 0
		end
		if layer == 0 then
			return sign * exponent
		elseif layer == 1 then
			return sign * 10 ^ exponent
		end
		return sign * math.huge
	end

	local function attributeNumber(name)
		return toNumber(player:GetAttribute(name))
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

	local function applyFreePet(value)
		if type(value) == "table" then
			freePetStamp = os.clock()
		end
	end

	local function refreshState()
		local ok, result = send("GetState")
		if ok and type(result) == "table" then
			for key, value in pairs(result) do
				data[key] = value
			end
			applyFreePet(result.FreePet)
		end
	end

	local function refreshBelt()
		local ok, result = send("GetBelt")
		if ok and type(result) == "table" then
			table.clear(belt)
			for _, entry in ipairs(result) do
				if type(entry) == "table" and entry.Id then
					belt[entry.Id] = entry
				end
			end
		end
	end

	local function listen(name, handler)
		if remotes[name] then
			table.insert(connections, remotes[name].OnClientEvent:Connect(handler))
		end
	end

	listen("StateChanged", function(key, value, entry)
		if key == "PetSet" then
			data.Pets = data.Pets or {}
			data.Pets[value] = entry
		elseif type(key) == "string" then
			data[key] = value
			if key == "FreePet" then
				applyFreePet(value)
			end
		end
	end)
	listen("BeltSpawned", function(entry)
		if type(entry) == "table" and entry.Id then
			belt[entry.Id] = entry
		end
	end)
	listen("BeltRemoved", function(beltId)
		belt[beltId] = nil
	end)

	local function myPlot()
		local index = player:GetAttribute("PlotIndex")
		if not index then
			return nil
		end
		return resolve(Workspace, GameData.Workspace.Plots, GameData.Workspace.PlotPrefix .. tostring(index))
	end

	local function plotPosition(name)
		local plot = myPlot()
		local target = plot and plot:FindFirstChild(name, true)
		if not target then
			return nil
		end
		if target:IsA("BasePart") then
			return target.Position
		end
		if target:IsA("Model") then
			return target:GetPivot().Position
		end
		return nil
	end

	local function teleport(position)
		local _, _, rootPart = getCharacter()
		if not rootPart or not position then
			return false
		end
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		rootPart.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
		return true
	end

	local function waitFor(predicate, timeout)
		local started = os.clock()
		while not unloaded and os.clock() - started < timeout do
			if predicate() then
				return true
			end
			task.wait(0.1)
		end
		return predicate()
	end

	local function flatDistance(first, second)
		return math.sqrt((first.X - second.X) ^ 2 + (first.Z - second.Z) ^ 2)
	end

	local function applySpeed(humanoid)
		if humanoid.WalkSpeed ~= appliedSpeed then
			naturalSpeed = humanoid.WalkSpeed
		end
		appliedSpeed = settings.speed
		humanoid.WalkSpeed = appliedSpeed
	end

	local function restoreSpeed()
		local _, humanoid = getCharacter()
		if humanoid and appliedSpeed and humanoid.WalkSpeed == appliedSpeed then
			humanoid.WalkSpeed = naturalSpeed
		end
		appliedSpeed = nil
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

	local function nextWaypoint(waypoints, position)
		local nearest = 1
		for index, waypoint in ipairs(waypoints or {}) do
			if flatDistance(position, waypoint.Position) < flatDistance(position, waypoints[nearest].Position) then
				nearest = index
			end
		end
		return nearest + 1
	end

	local function tweenStep(rootPart, goal, elapsed)
		local offset = goal - rootPart.Position
		local travel = settings.speed * elapsed
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		if offset.Magnitude <= travel then
			rootPart.CFrame = CFrame.new(goal)
		else
			rootPart.CFrame = CFrame.new(rootPart.Position + offset.Unit * travel)
		end
	end

	local function moveTo(getPosition, range, interact, extraTime)
		local epoch = moveEpoch
		local _, _, rootPart = getCharacter()
		local position = getPosition()
		if not rootPart or not position then
			return false
		end
		local limit = os.clock() + flatDistance(rootPart.Position, position) / settings.speed + (extraTime or 0) + 10
		local waypoints = nil
		if settings.mode == "Click To Move" then
			waypoints = computePath(rootPart.Position, position)
		end
		local waypointIndex = 2
		local pathGoal = position
		local pathAt = os.clock()
		local checkedAt = os.clock()
		local checkedPosition = rootPart.Position
		local elapsed = 0.03
		local reached = false
		while not unloaded and epoch == moveEpoch and os.clock() < limit do
			local _, humanoid, currentRoot = getCharacter()
			position = getPosition()
			if currentRoot ~= rootPart or not position then
				break
			end
			if settings.mode == "Teleport" then
				teleport(position)
			elseif settings.mode == "Tween" then
				tweenStep(rootPart, position + Vector3.new(0, 3, 0), elapsed)
			else
				applySpeed(humanoid)
				if os.clock() - pathAt >= 1.5 and flatDistance(pathGoal, position) > 10 and flatDistance(rootPart.Position, position) > 15 then
					pathGoal = position
					pathAt = os.clock()
					waypoints = computePath(rootPart.Position, position)
					waypointIndex = nextWaypoint(waypoints, rootPart.Position)
				end
				local goal = position
				if waypoints and flatDistance(rootPart.Position, position) > 15 then
					while waypoints[waypointIndex] and flatDistance(rootPart.Position, waypoints[waypointIndex].Position) < 4 do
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
				humanoid:MoveTo(goal)
				if os.clock() - checkedAt >= 1 then
					if flatDistance(rootPart.Position, position) > range and flatDistance(rootPart.Position, checkedPosition) < 1 then
						humanoid.Jump = true
					end
					checkedAt = os.clock()
					checkedPosition = rootPart.Position
				end
			end
			local inRange = flatDistance(rootPart.Position, position) <= range
			if interact then
				interact(inRange)
			elseif inRange then
				reached = true
				break
			end
			elapsed = task.wait() or 0.03
		end
		restoreSpeed()
		return reached
	end

	local function withMovement(action, stay)
		if moving then
			return
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return
		end
		moving = true
		local origin = rootPart.CFrame
		pcall(action)
		local _, _, currentRoot = getCharacter()
		if not stay and settings.mode == "Teleport" and currentRoot == rootPart and not unloaded then
			currentRoot.CFrame = origin
		end
		moving = false
	end

	local function goToPlot(name, range)
		return moveTo(function()
			return plotPosition(name)
		end, range)
	end

	local function isCarrying()
		return player:GetAttribute("Carrying") ~= nil
	end

	local function isHolding()
		return player:GetAttribute("HoldingTier") ~= nil
	end

	local function inventoryCount()
		local count = 0
		for _, pet in pairs(data.Pets or {}) do
			if not pet.P then
				count = count + 1
			end
		end
		return count
	end

	local function beltPosition(entry)
		local conveyor = resolve(Workspace, GameData.Workspace.Conveyor)
		if not conveyor then
			return nil
		end
		local start = conveyor:GetAttribute("Start")
		local direction = conveyor:GetAttribute("Direction")
		local length = conveyor:GetAttribute("Length") or GameData.Belt.Length
		if not start or not direction then
			return nil
		end
		local travelled = (Workspace:GetServerTimeNow() - entry.SpawnTime) * GameData.Belt.Speed
		if travelled < 0 or travelled > length - GameData.Inferred.BeltEndMargin then
			return nil
		end
		return start + direction * travelled
	end

	local function stillReachable(entry)
		local position = beltPosition(entry)
		local _, _, rootPart = getCharacter()
		if not position or not rootPart then
			return false
		end
		local travelTime = 0
		if settings.mode ~= "Teleport" then
			travelTime = flatDistance(rootPart.Position, position) / settings.speed
		end
		local travelled = (Workspace:GetServerTimeNow() - entry.SpawnTime + travelTime + settings.hold) * GameData.Belt.Speed
		local conveyor = resolve(Workspace, GameData.Workspace.Conveyor)
		local length = conveyor and conveyor:GetAttribute("Length") or GameData.Belt.Length
		return travelled <= length - GameData.Inferred.BeltEndMargin
	end

	local function bestBeltPet(skipped)
		local strength = attributeNumber("Strength")
		local best = nil
		for _, entry in pairs(belt) do
			local info = GameData.Tiers[entry.Tier]
			local mine = entry.ForUserId == nil or entry.ForUserId == player.UserId
			if info and mine and entry.Tier >= settings.minTier and GameData.Rarities[info.Rarity] >= GameData.Rarities[settings.minRarity] and strength >= info.Strength and not (skipped and skipped[entry.Id]) and stillReachable(entry) then
				if not best or entry.Tier > best.Tier then
					best = entry
				end
			end
		end
		return best
	end

	local function deliver()
		if goToPlot(GameData.Workspace.DropZone, 3) then
			waitFor(function()
				return not isCarrying()
			end, 4)
		end
	end

	local function placedPosition(folder)
		local from = folder:GetAttribute("From")
		local to = folder:GetAttribute("To")
		local startTime = folder:GetAttribute("MoveStart")
		local endTime = folder:GetAttribute("MoveEnd")
		if not (from and to and startTime and endTime) then
			return nil
		end
		local now = Workspace:GetServerTimeNow()
		if now <= startTime then
			return from
		end
		if now >= endTime or endTime <= startTime then
			return to
		end
		return from:Lerp(to, (now - startTime) / (endTime - startTime))
	end

	local function myPlacedPets()
		local result = {}
		local folder = resolve(Workspace, GameData.Workspace.PlotPets)
		if not folder then
			return result
		end
		for _, pet in ipairs(folder:GetChildren()) do
			local tier = pet:GetAttribute("Tier")
			if pet:GetAttribute("Owner") == player.UserId and type(tier) == "number" then
				table.insert(result, { folder = pet, id = pet:GetAttribute("Id"), tier = tier, limited = pet:GetAttribute("Limited"), blocked = (pet:GetAttribute("LiftBlock") or 0) > Workspace:GetServerTimeNow() })
			end
		end
		return result
	end

	local function sameKind(first, second)
		local firstLimited = first.limited and GameData.LimitedPets[first.limited]
		local secondLimited = second.limited and GameData.LimitedPets[second.limited]
		return first.tier == second.tier and firstLimited == secondLimited
	end

	local function goToPet(pet)
		return moveTo(function()
			return pet.folder.Parent and placedPosition(pet.folder) or nil
		end, 2)
	end

	local function heldPet()
		return { tier = player:GetAttribute("HoldingTier"), limited = player:GetAttribute("HoldingLimited") }
	end

	local function mergeAllowed(pet)
		return pet.tier < GameData.PetSettings.MaxTier and os.clock() >= (mergeSkip[pet.id] or 0)
	end

	local function findPair()
		local pets = myPlacedPets()
		for i = 1, #pets do
			for j = 1, #pets do
				local first, second = pets[i], pets[j]
				if i ~= j and not first.blocked and mergeAllowed(first) and mergeAllowed(second) and sameKind(first, second) then
					return first, second
				end
			end
		end
		return nil
	end

	local function mergePending()
		if not (enabled.Merge or enabled.Master) or player:GetAttribute("Perk_AutoMerge") == true then
			return false
		end
		return isHolding() or findPair() ~= nil
	end

	local function finishMerge(target)
		task.wait(0.3)
		send("MergePet", target.id)
		return waitFor(function()
			return not isHolding()
		end, 2)
	end

	local function mergeStep()
		if player:GetAttribute("Perk_AutoMerge") == true then
			notifyOnce("automerge", "Auto Merge", "Your game pass already merges pets")
			return
		end
		if moving or isCarrying() then
			return
		end
		if isHolding() then
			local held = heldPet()
			for _, pet in ipairs(myPlacedPets()) do
				if mergeAllowed(pet) and sameKind(held, pet) then
					withMovement(function()
						if not goToPet(pet) or not finishMerge(pet) then
							mergeSkip[pet.id] = os.clock() + 15
						end
					end)
					return
				end
			end
			send("DropCarry")
			return
		end
		local first, second = findPair()
		if not first then
			return
		end
		withMovement(function()
			local merged = false
			if goToPet(first) then
				task.wait(0.3)
				send("LiftPlotPet", first.id)
				if waitFor(isHolding, 2) and sameKind(heldPet(), second) and goToPet(second) then
					merged = finishMerge(second)
				end
			end
			if not merged and not isHolding() then
				mergeSkip[first.id] = os.clock() + 15
			end
		end)
	end

	local function mergeWanted()
		return (enabled.Merge or enabled.Master) and player:GetAttribute("Perk_AutoMerge") ~= true
	end

	local function dropStray()
		if isHolding() and not mergeWanted() then
			send("DropCarry")
		end
	end

	local function findPrompt(beltId)
		local model = resolve(Workspace, GameData.Workspace.ClientBelt, GameData.Workspace.BeltModelPrefix .. tostring(beltId))
		return model and model:FindFirstChildWhichIsA("ProximityPrompt", true)
	end

	local function pickupPrompt(beltId)
		local prompt = nil
		local originalHold = nil
		local startedAt = nil

		local function release()
			if prompt and originalHold then
				pcall(function()
					prompt:InputHoldEnd()
					prompt.HoldDuration = originalHold
				end)
			end
			prompt = nil
			originalHold = nil
			startedAt = nil
		end

		local function press(inRange)
			if not inRange then
				release()
				return
			end
			if not startedAt then
				startedAt = os.clock()
				prompt = findPrompt(beltId)
				if prompt then
					pcall(function()
						originalHold = prompt.HoldDuration
						prompt.HoldDuration = settings.hold
						prompt:InputHoldBegin()
					end)
				end
			elseif os.clock() - startedAt >= settings.hold + 0.5 then
				send("PickupPet", beltId)
				release()
			end
		end

		return press, release
	end

	local function chase(target)
		local press, release = pickupPrompt(target.Id)
		moveTo(function()
			if not belt[target.Id] or isCarrying() or mergePending() then
				return nil
			end
			dropStray()
			return beltPosition(target)
		end, GameData.Belt.PickupRange - 3, function(inRange)
			press(inRange and not isHolding())
		end, GameData.Belt.Length / GameData.Belt.Speed)
		release()
	end

	local function inventoryFull()
		return inventoryCount() >= GameData.Economy.InventoryMax
	end

	local function collectStep()
		if moving then
			return
		end
		if isCarrying() then
			withMovement(deliver, true)
			return
		end
		if mergePending() then
			return
		end
		dropStray()
		if inventoryFull() then
			notifyOnce("inventory", "Inventory Full", "Sell pets to keep collecting")
			return
		end
		local target = bestBeltPet()
		if not target then
			return
		end
		withMovement(function()
			local epoch = moveEpoch
			local skipped = {}
			while target do
				chase(target)
				if epoch ~= moveEpoch or unloaded then
					return
				end
				if waitFor(isCarrying, 0.7) then
					deliver()
					return
				end
				if mergePending() or epoch ~= moveEpoch or not getCharacter() then
					return
				end
				skipped[target.Id] = true
				target = bestBeltPet(skipped)
			end
			goToPlot(GameData.Workspace.DropZone, 3)
		end, true)
	end

	local function collectWaiting()
		if not (enabled.Collect or enabled.Master) or inventoryFull() or mergePending() then
			return false
		end
		return bestBeltPet() ~= nil
	end

	local function trainStep()
		if moving or isCarrying() or collectWaiting() or player:GetAttribute("Training") == true then
			return
		end
		if isHolding() then
			dropStray()
			return
		end
		withMovement(function()
			moveTo(function()
				if collectWaiting() then
					return nil
				end
				dropStray()
				return plotPosition(GameData.Workspace.BagMat)
			end, 1.5)
		end, true)
	end

	local function boostStep()
		local offer = player:GetAttribute("TrainBoostOffer")
		if player:GetAttribute("Training") == true and offer and Workspace:GetServerTimeNow() < offer then
			send("TrainBoost")
		end
	end

	local function affordable(cost)
		return cost <= attributeNumber("Cash") * settings.spendPercent / 100
	end

	local function purchase(name, ...)
		if os.clock() < purchaseBlockedUntil then
			return false
		end
		local ok = send(name, ...)
		if ok then
			purchaseBlockedUntil = os.clock() + 1.5
		end
		return ok
	end

	local function upgradeBagStep()
		local nextBag = data.BagLevel and GameData.Bag[data.BagLevel + 1]
		if nextBag and affordable(nextBag.Cost) then
			return purchase("UpgradeBag")
		end
		return false
	end

	local function upgradePenStep()
		local nextPen = data.PenLevel and GameData.Pen[data.PenLevel + 1]
		if nextPen and affordable(nextPen.Cost) then
			return purchase("UpgradePen")
		end
		return false
	end

	local function nextTrail()
		local trails = data.Trails
		if type(trails) ~= "table" or type(trails.Owned) ~= "table" then
			return nil
		end
		for _, trail in ipairs(GameData.Trails) do
			if not trails.Owned[trail.Id] then
				return trail
			end
		end
		return nil
	end

	local function trailStep()
		local trails = data.Trails
		if type(trails) ~= "table" or type(trails.Owned) ~= "table" then
			return false
		end
		local best = nil
		for _, trail in ipairs(GameData.Trails) do
			if trails.Owned[trail.Id] then
				best = trail
			end
		end
		if best and trails.Equipped ~= best.Id then
			send("EquipTrail", best.Id)
		end
		local target = nextTrail()
		if target and affordable(target.Cost) then
			return purchase("BuyTrail", target.Id)
		end
		return false
	end

	local function freePetStep()
		local freePet = data.FreePet
		if type(freePet) == "table" and not freePet.Claimed and (freePet.Played or 0) + os.clock() - freePetStamp >= GameData.Rewards.FreePetSeconds then
			send("ClaimFreePet")
		end
	end

	local function unclaimedTiers()
		local result = {}
		local index = data.Index
		if type(index) ~= "table" or type(index.Discovered) ~= "table" then
			return result
		end
		local claimed = index.Claimed or {}
		for tier = 1, GameData.PetSettings.MaxTier do
			local key = tostring(tier)
			if index.Discovered[key] and not claimed[key] then
				table.insert(result, tier)
			end
		end
		return result
	end

	local function indexStep()
		local tiers = unclaimedTiers()
		if #tiers == 1 then
			send("ClaimIndex", tiers[1])
		elseif #tiers > 1 then
			send("ClaimAllIndex")
		end
	end

	local function giftStep()
		local rewards = data.Rewards
		if type(rewards) == "table" and not rewards.FreeGift and rewards.Like and rewards.Favorite then
			send("ClaimFreeGift")
		end
	end

	local function sellableIds()
		local ids = {}
		for id, pet in pairs(data.Pets or {}) do
			if not pet.P and not pet.L and pet.T <= settings.sellTier and #ids < GameData.Net.MaxTableEntries then
				table.insert(ids, id)
			end
		end
		return ids
	end

	local function sellStep()
		local ids = sellableIds()
		if #ids > 0 then
			send("SellPets", ids)
		end
	end

	local function equipBestStep()
		if inventoryCount() > 0 then
			send("EquipBest")
		end
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local current = generation[name]
		if not isActive() then
			return
		end
		task.spawn(function()
			while not unloaded and generation[name] == current and isActive() do
				pcall(fn)
				task.wait(intervalFn())
			end
		end)
	end

	local function interval(floor)
		return function()
			return math.max(settings.delay, floor) + math.random() * 0.15
		end
	end

	local automations = {
		Collect = { floor = 0.5, step = collectStep },
		Merge = { floor = 1, step = mergeStep },
		Train = { floor = 1, step = trainStep },
		TrainBoost = { floor = 1, step = boostStep },
		UpgradeBag = { floor = 1.5, step = upgradeBagStep },
		UpgradePen = { floor = 1.5, step = upgradePenStep },
		Trail = { floor = 1.5, step = trailStep },
		FreePet = { floor = 2, step = freePetStep },
		Index = { floor = 3, step = indexStep },
		Gift = { floor = 5, step = giftStep },
		EquipBest = { floor = 5, step = equipBestStep },
		Sell = { floor = 3, step = sellStep }
	}

	local function setAutomation(name, state)
		enabled[name] = state and true or false
		if not state then
			moveEpoch = moveEpoch + 1
		end
		setLoop(name, function()
			return enabled[name]
		end, interval(automations[name].floor), automations[name].step)
	end

	local function manual(name)
		return enabled[name] == true
	end

	local function masterStep()
		if not manual("FreePet") then
			freePetStep()
		end
		if not manual("Index") then
			indexStep()
		end
		if not manual("Gift") then
			giftStep()
		end
		if not manual("EquipBest") then
			equipBestStep()
		end
		local bought = false
		if not manual("UpgradeBag") then
			bought = upgradeBagStep()
		end
		if not bought and not manual("UpgradePen") then
			bought = upgradePenStep()
		end
		if not bought and not manual("Trail") then
			trailStep()
		end
		if not manual("TrainBoost") then
			boostStep()
		end
		if not manual("Collect") and (isCarrying() or (not isHolding() and not mergePending() and bestBeltPet())) then
			collectStep()
		elseif not manual("Merge") and player:GetAttribute("Perk_AutoMerge") ~= true then
			mergeStep()
		end
		if not manual("Train") then
			trainStep()
		end
	end

	local function setMaster(state)
		enabled.Master = state and true or false
		if not state then
			moveEpoch = moveEpoch + 1
		end
		setLoop("Master", function()
			return enabled.Master
		end, interval(1), masterStep)
	end

	local buttonBusy = {}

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
		pcall(function()
			Gui:ConfirmationAction({
				Title = title,
				Message = message,
				ConfirmText = "Confirm",
				CancelText = "Cancel",
				OnConfirm = function()
					task.spawn(action)
				end
			})
		end)
	end

	local function paragraph(tab, title)
		local _, _, _, controller = tab:CreateParagraph({ Title = title, Content = "No data" })
		return controller
	end

	local function createSetting(kind, config)
		local create = Gui["CreateSettings" .. kind]
		local element = nil
		if type(create) == "function" then
			element = create(Gui, config)
		else
			local tab = Window:CreateTab("Settings", 4483362458)
			element = tab["Create" .. kind](tab, config)
		end
		pcall(function()
			table.insert(settingFrames, typeof(element) == "Instance" and element or element.Frame)
		end)
		return element
	end

	createSetting("Section", { Name = "Pet Punch Movement", Description = "How automation moves", Expanded = true })
	local modeDropdown = createSetting("Dropdown", { Name = "Movement Mode", Description = "Used by collect, merge, train and move buttons", Options = { "Click To Move", "Tween", "Teleport" }, CurrentOption = "Click To Move", Flag = "PPS_MoveMode", Callback = function(option)
		settings.mode = option
	end })
	settings.mode = modeDropdown.State() or "Click To Move"
	createSetting("Slider", { Name = "Movement Speed", Description = "Speed for Click To Move and Tween", Range = { 16, 100 }, Increment = 1, CurrentValue = 16, Flag = "PPS_MoveSpeed", Callback = function(value)
		settings.speed = value
	end })
	createSetting("Slider", { Name = "Pickup Hold", Description = "How long the Pick up prompt is held", Range = { 0, 5 }, Increment = 0.5, CurrentValue = 3, Suffix = "s", Flag = "PPS_Hold", Callback = function(value)
		settings.hold = value
	end })
	pcall(function()
		Gui:EndSection({ Parent = Gui.SettingsContent })
	end)

	local statisticsTab = Window:CreateTab("Statistics", 4483362458)
	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	local trainingTab = Window:CreateTab("Training", 4483362458)
	local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
	local shopTab = Window:CreateTab("Shop and Eggs", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	local leaderParagraph = paragraph(statisticsTab, "Leaderstats")
	local attributeParagraph = paragraph(statisticsTab, "Player Attributes")

	local function addToggle(tab, name, title, description, callback)
		toggles[name] = tab:CreateToggle({ Name = title, Description = description, Flag = "PPS_" .. name, CurrentValue = false, Callback = callback })
	end

	local function addAutomation(tab, name, title, description)
		addToggle(tab, name, title, description, function(state)
			setAutomation(name, state)
		end)
	end

	farmTab:CreateSection({ Name = "Master", Description = "Full progression" })
	addToggle(farmTab, "Master", "Auto Progress", "Claim, buy, collect, merge and train in order. Moves your character", setMaster)
	farmTab:CreateSection({ Name = "Pets", Description = "Collect and manage" })
	local rarityOptions = {}
	for name, order in pairs(GameData.Rarities) do
		rarityOptions[order] = name
	end
	local rarityDropdown = farmTab:CreateDropdown({ Name = "Minimum Rarity", Description = "Auto collect ignores belt pets below this rarity", Options = rarityOptions, CurrentOption = "Common", Flag = "PPS_MinRarity", Callback = function(option)
		settings.minRarity = option
	end })
	settings.minRarity = rarityDropdown.State() or "Common"
	farmTab:CreateSlider({ Name = "Minimum Pet Tier", Description = "Ignore belt pets below this tier", Range = { 1, 180 }, Increment = 1, CurrentValue = 1, Flag = "PPS_MinTier", Callback = function(value)
		settings.minTier = value
	end })
	addAutomation(farmTab, "Collect", "Auto Collect Pets", "Follows your best belt pet, holds Pick up, then returns to base. Auto Merge goes first")
	addAutomation(farmTab, "Merge", "Auto Merge Pets", "Moves between twin pets in your pen")
	addAutomation(farmTab, "EquipBest", "Auto Equip Best", "Places your best inventory pets")
	addAutomation(farmTab, "Sell", "Auto Sell", "Sells non limited inventory pets up to the sell tier")
	farmTab:CreateSlider({ Name = "Loop Delay", Description = "Delay between automation steps", Range = { 0.5, 10 }, Increment = 0.5, CurrentValue = 1, Suffix = "s", Flag = "PPS_Delay", Callback = function(value)
		settings.delay = value
	end })
	farmTab:CreateSlider({ Name = "Sell Up To Tier", Description = "0 sells nothing", Range = { 0, 180 }, Increment = 1, CurrentValue = 0, Flag = "PPS_SellTier", Callback = function(value)
		settings.sellTier = value
	end })

	trainingTab:CreateSection({ Name = "Bag", Description = "Strength" })
	addAutomation(trainingTab, "Train", "Auto Train", "Keeps you on your bag mat when no pet is waiting to be collected")
	addAutomation(trainingTab, "TrainBoost", "Auto Train Boost", "Claims the x2 speed offer while training")
	local trainingStatus = paragraph(trainingTab, "Training Status")

	progressTab:CreateSection({ Name = "Upgrades", Description = "Cash spending", Expanded = true })
	addAutomation(progressTab, "UpgradeBag", "Auto Upgrade Bag", "Buys the next bag level with cash")
	addAutomation(progressTab, "UpgradePen", "Auto Upgrade Pen", "Buys the next pen size with cash")
	addAutomation(progressTab, "Trail", "Auto Trails", "Buys and equips the next trail with cash")
	progressTab:CreateSlider({ Name = "Spend Limit", Description = "Largest share of cash one purchase may use", Range = { 10, 100 }, Increment = 5, CurrentValue = 100, Suffix = "%", Flag = "PPS_Spend", Callback = function(value)
		settings.spendPercent = value
	end })
	progressTab:CreateSection({ Name = "Claims", Description = "Free rewards", Expanded = true })
	addAutomation(progressTab, "FreePet", "Auto Claim Free Pet", "Claims after the required play time")
	addAutomation(progressTab, "Index", "Auto Claim Index", "Claims discovered pets")
	addAutomation(progressTab, "Gift", "Auto Claim Free Gift", "Only after you have liked and favorited the game yourself")
	local goalParagraph = paragraph(progressTab, "Next Goal")

	shopTab:CreateSection({ Name = "Gear", Description = "Cash shop" })
	local gearOptions = {}
	for _, gear in ipairs(GameData.Gear) do
		table.insert(gearOptions, gear.Id)
	end
	local gearDropdown = shopTab:CreateDropdown({ Name = "Gear", Description = "Select gear", Options = gearOptions, CurrentOption = "Slap", Flag = "PPS_Gear", Callback = function(option)
		settings.gear = option
	end })
	settings.gear = gearDropdown.State() or "Slap"

	local function selectedGear()
		for _, gear in ipairs(GameData.Gear) do
			if gear.Id == settings.gear then
				return gear
			end
		end
		return nil
	end

	local function ownsGear(id)
		return type(data.Gear) == "table" and type(data.Gear.Owned) == "table" and data.Gear.Owned[id] == true
	end

	shopTab:CreateButton({ Name = "Buy Gear", Description = "Buys the selected gear with cash", Interact = "Buy", Callback = debounced("buyGear", function()
		local gear = selectedGear()
		if not gear then
			return
		end
		if gear.Id ~= "Trap" and ownsGear(gear.Id) then
			notify("Shop", "Already owned")
		elseif attributeNumber("Cash") < gear.Cost then
			notify("Shop", "Need " .. commas(gear.Cost) .. " cash")
		else
			confirm("Buy Gear", "Buy " .. gear.Name .. " for " .. commas(gear.Cost) .. " cash?", function()
				purchase("BuyGear", gear.Id)
			end)
		end
	end) })
	shopTab:CreateButton({ Name = "Equip Gear", Description = "Equips the selected owned gear", Interact = "Equip", Callback = debounced("equipGear", function()
		if ownsGear(settings.gear) then
			send("EquipGear", settings.gear)
		else
			notify("Shop", "Gear is not owned")
		end
	end) })
	shopTab:CreateButton({ Name = "Trap Auto Buy", Description = "Switches the in game trap restock setting", Interact = "Switch", Callback = debounced("trapAuto", function()
		if type(data.Gear) ~= "table" then
			notify("Shop", "Gear data not loaded")
			return
		end
		local current = type(data.Gear.AutoBuy) == "table" and data.Gear.AutoBuy.Trap == true
		send("SetAutoBuy", "Trap", not current)
		notify("Shop", "Trap auto buy " .. (current and "off" or "on"))
	end) })

	shopTab:CreateSection({ Name = "Pet Control", Description = "Equip and sell" })
	local petDropdown = shopTab:CreateDropdown({ Name = "Owned Pet", Description = "Select a pet from your data", Options = { "None" }, CurrentOption = "None", Callback = function(option)
		settings.pet = petLookup[option]
	end })

	local function refreshPetOptions()
		local options = {}
		table.clear(petLookup)
		for id, pet in pairs(data.Pets or {}) do
			local info = GameData.Tiers[pet.T]
			if info then
				local label = "#" .. tostring(id) .. " " .. (pet.L or info.Name) .. (pet.P and " [Placed]" or " [Inventory]")
				petLookup[label] = id
				table.insert(options, label)
			end
		end
		table.sort(options)
		if #options == 0 then
			options = { "None" }
		end
		petDropdown:Refresh(options, true)
		settings.pet = petLookup[petDropdown.State()]
	end

	shopTab:CreateButton({ Name = "Refresh Pets", Description = "Reloads your pet list", Interact = "Refresh", Callback = debounced("refreshPets", function()
		refreshState()
		refreshPetOptions()
	end) })
	shopTab:CreateButton({ Name = "Equip Pet", Description = "Places the selected pet", Interact = "Equip", Callback = debounced("equipPet", function()
		if settings.pet then
			send("EquipPet", settings.pet)
		end
	end) })
	shopTab:CreateButton({ Name = "Unequip Pet", Description = "Moves the selected pet to inventory", Interact = "Unequip", Callback = debounced("unequipPet", function()
		if settings.pet then
			send("UnequipPet", settings.pet)
		end
	end) })
	shopTab:CreateButton({ Name = "Sell Now", Description = "Sells non limited inventory pets up to the sell tier", Interact = "Sell", Callback = debounced("sellNow", function()
		local count = #sellableIds()
		if count == 0 then
			notify("Sell", "Nothing matches the sell tier")
			return
		end
		confirm("Sell Pets", "Sell " .. count .. " inventory pets? This cannot be undone.", sellStep)
	end) })

	local eggLines = {}
	for _, pet in ipairs(GameData.Egg.Pets) do
		table.insert(eggLines, pet.Key .. ": " .. pet.Chance .. "%")
	end
	shopTab:CreateParagraph({ Title = "Mystic Egg Odds (Robux, not automated)", Content = table.concat(eggLines, "\n") })

	teleportTab:CreateButton({ Name = "Go Home", Description = "Uses the game's own home request", Interact = "Go", Callback = debounced("goHome", function()
		send("GoHome")
	end) })
	teleportTab:CreateButton({ Name = "Bag Mat", Description = "Move to your training mat", Interact = "Go", Callback = debounced("goMat", function()
		withMovement(function()
			goToPlot(GameData.Workspace.BagMat, 3)
		end, true)
	end) })
	teleportTab:CreateButton({ Name = "Drop Zone", Description = "Move to your pet drop zone", Interact = "Go", Callback = debounced("goDrop", function()
		withMovement(function()
			goToPlot(GameData.Workspace.DropZone, 3)
		end, true)
	end) })

	local statusParagraph = paragraph(utilsTab, "Automation Status")

	utilsTab:CreateToggle({ Name = "Anti AFK", Description = "Prevents the Roblox idle kick. The game may still rejoin you after 18 idle minutes", Flag = "PPS_AntiAfk", CurrentValue = false, Callback = function(state)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if state then
			idleConn = player.Idled:Connect(function()
				pcall(function()
					local virtualUser = game:GetService("VirtualUser")
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end)
		end
	end })
	utilsTab:CreateButton({ Name = "Stop All Automation", Description = "Turns every automation off", Interact = "Stop", Callback = function()
		for name, toggle in pairs(toggles) do
			toggle.Set(false)
			generation[name] = (generation[name] or 0) + 1
		end
		notify("Automation", "All automation stopped")
	end })

	experimentalTab:CreateInput({ Name = "Code", Description = "Type a code, then press Redeem", PlaceholderText = "Code", CurrentValue = "", RemoveTextAfterFocusLost = false, Callback = function(text)
		settings.code = text
	end })
	experimentalTab:CreateButton({ Name = "Redeem Code", Description = "Warning: the server decides whether the code is valid", Interact = "Redeem", Callback = debounced("redeem", function()
		if settings.code ~= "" then
			send("RedeemCode", settings.code)
		end
	end) })
	experimentalTab:CreateButton({ Name = "Skip Tutorial", Description = "Warning: may forfeit tutorial rewards", Interact = "Skip", Callback = debounced("skipTutorial", function()
		confirm("Skip Tutorial", "Skip the tutorial? Remaining rewards may be lost.", function()
			send("TutorialStep", "skip")
		end)
	end) })

	local function formatValue(value)
		local kind = typeof(value)
		if kind == "table" or kind == "Instance" then
			return kind
		end
		if kind == "number" then
			return commas(value)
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

	local function markDirty()
		statsDirty = true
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
		leaderParagraph:SetContent(sortedText(stats))
		attributeParagraph:SetContent(sortedText(attributes))
	end

	local function goalLine(label, current, required)
		return label .. ": " .. commas(current) .. " / " .. commas(required) .. " (remaining " .. commas(math.max(0, required - current)) .. ")"
	end

	local function refreshPanels()
		local cash = attributeNumber("Cash")
		local strength = attributeNumber("Strength")
		local goals = {}
		local nextBag = data.BagLevel and GameData.Bag[data.BagLevel + 1]
		if nextBag then
			table.insert(goals, { 1, goalLine("Bag level " .. (data.BagLevel + 1), cash, nextBag.Cost) })
		end
		local nextPen = data.PenLevel and GameData.Pen[data.PenLevel + 1]
		if nextPen then
			table.insert(goals, { 2, goalLine("Pen level " .. (data.PenLevel + 1), cash, nextPen.Cost) })
		end
		local trail = nextTrail()
		if trail then
			table.insert(goals, { 3, goalLine(trail.Id .. " trail", cash, trail.Cost) })
		end
		for _, info in ipairs(GameData.Tiers) do
			if info.Strength > strength then
				table.insert(goals, { 4, goalLine("Lift " .. info.Name, strength, info.Strength) })
				break
			end
		end
		table.sort(goals, function(first, second)
			return first[1] < second[1]
		end)
		local lines = {}
		for _, goal in ipairs(goals) do
			table.insert(lines, goal[2])
		end
		goalParagraph:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")

		trainingStatus:SetContent("Training: " .. tostring(player:GetAttribute("Training") == true) .. "\nStrength: " .. commas(strength) .. "\nPer hit: " .. commas(attributeNumber("PunchGain")))

		local running = {}
		for name, state in pairs(enabled) do
			if state then
				table.insert(running, name)
			end
		end
		table.sort(running)
		local target = bestBeltPet()
		local eventId = Workspace:GetAttribute("EventId")
		statusParagraph:SetContent("Movement: " .. settings.mode .. "\nRunning: " .. (#running > 0 and table.concat(running, ", ") or "None") .. "\nTarget: " .. (target and GameData.Tiers[target.Tier].Name or "None") .. "\nEvent: " .. (eventId and eventId ~= "" and eventId or "None"))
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
	setLoop("StateSync", alive, function()
		return 5
	end, refreshState)
	setLoop("BeltSync", alive, function()
		return 15
	end, refreshBelt)

	local missingText = ""
	if #missing > 0 then
		missingText = ": " .. table.concat(missing, ", ", 1, math.min(3, #missing))
	end
	notify("Remote Check", found .. " found, " .. #missing .. " missing" .. missingText)

	local function unload()
		unloaded = true
		moveEpoch = moveEpoch + 1
		restoreSpeed()
		for _, element in ipairs(settingFrames) do
			pcall(function()
				element:Destroy()
			end)
		end
		table.clear(settingFrames)
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for name in pairs(enabled) do
			enabled[name] = false
		end
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		clearStatsConnections()
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
	end

	return {
		Tabs = { statisticsTab, farmTab, trainingTab, progressTab, shopTab, teleportTab, utilsTab, experimentalTab },
		Unload = unload
	}
end

return Framework