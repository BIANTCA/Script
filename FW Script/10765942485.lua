local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local HttpService = game:GetService("HttpService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer
	local gui = Gui or Window

	local ActionDelay = 1
	local PostMoveDelay = 1
	local ManualPriority = 1000
	local FlagPrefix = "CD_"

	local cleanups = {}
	local connections = {}
	local generation = {}
	local toggleObjects = {}
	local sequencerQueue = {}
	local unloaded = false

	local envOk, env = pcall(function()
		if typeof(getgenv) == "function" then
			return getgenv()
		end
		return nil
	end)
	if not envOk or type(env) ~= "table" then
		env = _G
	end

	local Handle = {
		Tabs = {},
		Tab = nil,
		Unload = function() end,
	}

	Handle.Unload = function()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		table.clear(sequencerQueue)
		for index = #cleanups, 1, -1 do
			pcall(cleanups[index])
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(cleanups)
		table.clear(connections)
		pcall(function()
			if env.CannonDistrictFrameworkUnload == Handle.Unload then
				env.CannonDistrictFrameworkUnload = nil
			end
		end)
	end

	pcall(function()
		if type(env.CannonDistrictFrameworkUnload) == "function" then
			env.CannonDistrictFrameworkUnload()
		end
		env.CannonDistrictFrameworkUnload = Handle.Unload
	end)

	local function onCleanup(restoreFunction)
		table.insert(cleanups, restoreFunction)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	local function setLoop(name, isActive, intervalFunction, bodyFunction)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				local active = true
				if isActive then
					local activeOk, activeResult = pcall(isActive)
					active = activeOk and activeResult == true
				end
				if active then
					pcall(bodyFunction)
				end
				local interval = 0.5
				local intervalOk, intervalValue = pcall(intervalFunction)
				if intervalOk and type(intervalValue) == "number" then
					interval = intervalValue
				end
				task.wait(math.max(0.05, interval))
			end
		end)
	end

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({ ... }) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(tostring(name))
		end
		return node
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

	local FarmState = {
		Flags = {},
		Selections = {
			MovementMethod = "Click To Move",
			Egg = "Best Affordable",
			MinimumRarity = "Common",
			TeleportTarget = "Scoop Spot",
		},
		Numbers = {
			ScoopSeconds = 20,
			TrainSeconds = 20,
			MinPowder = 1,
			ForgeInterval = 1,
			HatchDelay = 1,
			TweenSpeedMultiplier = 1,
			ArrivalDistance = 4,
			MoveTimeout = 15,
		},
		AnimSkip = { Hatch = false, Popups = false, SuperCharge = false },
		Options = { ClickDestination = false, ShowMarker = true, UsePathfinding = false },
		CurrentAction = "None",
		Stats = {
			Hatches = 0,
			Shots = 0,
			ForgeUpgrades = 0,
			BallsBought = 0,
			Crafts = 0,
			Skipped = 0,
			LastSkipped = "None",
			LastJob = "None",
		},
	}

	local MasterChain = {
		AutoScoop = true,
		AutoTrain = true,
		AutoFire = true,
		AutoCraft = true,
		AutoBuyBall = true,
		AutoUpgradeForge = true,
		AutoEquipBest = true,
		AutoEvolve = true,
		AutoClaimIndex = true,
		AutoHatch = true,
		AutoDaily = true,
		AutoHelper = true,
	}

	local function isOn(flagName)
		if FarmState.Flags[flagName] == true then
			return true
		end
		return FarmState.Flags.AutoProgress == true and MasterChain[flagName] == true
	end

	local GameData = {
		Constants = {},
		Tutorial = {},
		Layout = {},
		Regions = {},
		Regions2 = {},
		Regions3 = {},
		Regions4 = {},
		Worlds = {},
		WorldReleaseAt = {},
		Events = {},
		SuperCharge = {},
		PortalFinale = {},
		Balls = {},
		ForgePrices = {},
		Forge = {},
		Eggs = {},
		Rarities = {},
		RarityOrder = {},
		Evolutions = {},
		DailyRewards = {},
		PetLimits = {},
		Products = {},
		IndexRewards = {},
		FirstSessionScoops = {},
		CannonCraft = {},
		CannonSkins = {},
		Christmas = {},
		Paths = {},
		PlayerAttributes = {},
		Chain = {},
		Inferred = {},
	}

	local function buildGameData()
		GameData.Constants = {
			PlotCount = 6,
			PlotSpacing = 34,
			StationRadius = 9,
			ScoopInterval = 0.62,
			ForgeInterval = 0.62,
			MaxStat = 1e63,
			HatchAnimationSeconds = 3.9,
			BallHeight = 4.3,
			FirstBuildingZ = -36,
			BuildingSpacing = 18,
			RegionGap = 24,
			WorldOffsetX = 2000,
			WorldTravelDelay = 6.5,
			EndPortalScale = 1.5,
			BallSpeed = 120,
			EndHold = 2.35,
			World2HPScale = 150000000000,
			World2CashScale = 100000000,
			World3HPScale = 150000000000,
			World3CashScale = 100000000,
			World4HPScale = 225000000000,
			World4CashScale = 100000000,
		}
		GameData.Tutorial = {
			Plot = 1,
			Scoop = 2,
			Fire = 3,
			Train = 4,
			ScoopMore = 5,
			FireMore = 6,
			Forge = 7,
			Showcase = 8,
			Done = 100,
			FirstPowder = 5,
			TrainScoop = 10,
			SecondPowder = 100,
		}
		GameData.Layout = {
			Cannon = Vector3.new(0, 0, 0),
			Pile = Vector3.new(-8.5, 0, 2),
			Forge = Vector3.new(7, 0, 0.65),
			Spawn = Vector3.new(0, 3, 13),
			OwnerMarker = Vector3.new(0, 14.15, 5),
			BarrelPivot = Vector3.new(0, 4.3, 0.2),
			Muzzle = 5.2,
			Fence = -9,
			LaneStart = -10,
			LaneEnd = 0,
		}
		GameData.Regions = {
			{ id = "Grass", name = "Grass District", count = 18 },
			{ id = "Desert", name = "Desert Dunes", count = 27 },
			{ id = "Beach", name = "Palm Beach", count = 28 },
			{ id = "Snow", name = "Frost Valley", count = 29 },
			{ id = "Mountain", name = "Rocky Mountains", count = 30 },
			{ id = "Flower", name = "Flower Fields", count = 31 },
			{ id = "Candy", name = "Candyland", count = 32 },
			{ id = "Volcano", name = "Volcano", count = 33 },
		}
		GameData.Regions2 = {
			{ id = "Jungle", name = "Jungle Ruins" },
			{ id = "Mushroom", name = "Mushroom Grove" },
			{ id = "Pirate", name = "Pirate Cove" },
			{ id = "Coral", name = "Coral Kingdom" },
			{ id = "Royal", name = "Royal Kingdom" },
			{ id = "Clockwork", name = "Clockwork City" },
			{ id = "Sky", name = "Sky Kingdom" },
			{ id = "Celestial", name = "Celestial Empire" },
		}
		GameData.Regions3 = {
			{ id = "Pumpkin", name = "Pumpkin Patch" },
			{ id = "Bamboo", name = "Bamboo Basin" },
			{ id = "WildWest", name = "Wild West" },
			{ id = "Dino", name = "Dino Valley" },
			{ id = "Toy", name = "Toy Town" },
			{ id = "Crystal", name = "Crystal Caverns" },
			{ id = "Neon", name = "Neon City" },
			{ id = "Haunted", name = "Haunted Highlands" },
		}
		GameData.Regions4 = {
			{ id = "Moon", name = "Moon Base" },
			{ id = "Asteroid", name = "Asteroid Mines" },
			{ id = "Mars", name = "Mars Colony" },
			{ id = "AlienGarden", name = "Alien Gardens" },
			{ id = "Shipyard", name = "Orbital Shipyard" },
			{ id = "Ringworld", name = "Ringworld" },
			{ id = "DarkMatter", name = "Dark Matter Lab" },
			{ id = "BlackHole", name = "Black Hole Core" },
		}
		GameData.Worlds = {
			{ id = 1, name = "World 1", subtitle = "Grass District to Volcano" },
			{ id = 2, name = "World 2", subtitle = "Jungle Ruins to Celestial Empire" },
			{ id = 3, name = "World 3", subtitle = "Pumpkin Patch to Haunted Highlands" },
			{ id = 4, name = "World 4", subtitle = "Moon Base to Black Hole Core" },
		}
		GameData.WorldReleaseAt = { 0, 1795370400, 1795971600, 1797181200 }
		GameData.Events = {
			World2EventId = "8417356640556286730",
			World2EventPromptDelay = 180,
			December6AdminAbuseAt = 1796576400,
			CannonUpdateAt = 1796576400,
			AdminAbuseAt = 1797181200,
			December20AdminAbuseAt = 1797786000,
			EventReminderId = "4397352768678003300",
			NextEventReminderId = "7976551566689829519",
			EventReminderTitle = "Admin Abuse",
			EventReminderDelay = 180,
		}
		GameData.SuperCharge = { Odds = 20, Mult = 5, Intro = 7.4, GuaranteedFollowUpShot = 6 }
		GameData.PortalFinale = {
			BallIn = 1.8,
			Charge = 6.8,
			Rise = 9.6,
			Hover = 10.6,
			Arrive = 16.8,
			Fade = 17.4,
			Travel = 17.8,
			FlyHeight = 110,
		}

		local world2PriceScale = 7500000000
		local world3PriceScale = 7500000000
		local world4PriceScale = 7500000000

		local balls = {
			{ id = "Iron", name = "Iron Ball", mult = 1, price = 0, model = "BallIron" },
			{ id = "Copper", name = "Copper Ball", mult = 2, price = 600, model = "BallCopper" },
			{ id = "Striped", name = "Striped Ball", mult = 3, price = 3000, model = "BallStriped" },
			{ id = "Spiky", name = "Spiky Ball", mult = 5, price = 18000, model = "BallSpiky" },
			{ id = "Emerald", name = "Emerald Ball", mult = 8, price = 125000, model = "BallEmerald" },
			{ id = "Magma", name = "Magma Ball", mult = 12, price = 900000, model = "BallMagma" },
			{ id = "Frost", name = "Frost Ball", mult = 18, price = 7500000, model = "BallFrost" },
			{ id = "Galaxy", name = "Galaxy Ball", mult = 30, price = 90000000, model = "BallGalaxy" },
			{ id = "Solar", name = "Solar Ball", mult = 48, price = 1200000000, model = "BallSolar" },
			{ id = "Prism", name = "Prism Ball", mult = 75, price = 90000000000, model = "BallPrism" },
			{ id = "VineBall", world = 2, name = "Vine Ball", mult = 110, price = 15000000000000, model = "BallVine" },
			{ id = "SporeBall", world = 2, name = "Spore Ball", mult = 150, price = 225000000000000, model = "BallSpore" },
			{ id = "DoubloonBall", world = 2, name = "Doubloon Ball", mult = 225, price = 2000000000000000, model = "BallDoubloon" },
			{ id = "PearlBall", world = 2, name = "Pearl Ball", mult = 375, price = 1.5e16, model = "BallPearl" },
			{ id = "RoyalBall", world = 2, name = "Royal Ball", mult = 600, price = 1.25e17, model = "BallRoyal" },
			{ id = "CogBall", world = 2, name = "Cog Ball", mult = 900, price = 5e17, model = "BallCog" },
			{ id = "CloudBall", world = 2, name = "Cloud Ball", mult = 1350, price = 2e18, model = "BallCloud" },
			{ id = "CometBall", world = 2, name = "Comet Ball", mult = 2250, price = 1.5e19, model = "BallComet" },
			{ id = "NebulaBall", world = 2, name = "Nebula Ball", mult = 3600, price = 2.5e20, model = "BallNebula" },
			{ id = "CelestialBall", world = 2, name = "Celestial Ball", mult = 5625, price = 1e21, model = "BallCelestial" },
		}
		local worldThreeBalls = {
			{ "Pumpkin", "Jack-o'-Blast Ball" },
			{ "Bamboo", "Jade Lantern Ball" },
			{ "Outlaw", "Sheriff Ball" },
			{ "Fossil", "Amber Fossil Ball" },
			{ "Toybox", "Toy Brick Ball" },
			{ "Quartz", "Crystal Halo Ball" },
			{ "Neon", "Neon Circuit Ball" },
			{ "Wraith", "Wraith Skull Ball" },
			{ "Phantom", "Phantom Flame Ball" },
			{ "Eclipse", "Solar Eclipse Ball" },
		}
		for index, entry in ipairs(worldThreeBalls) do
			local source = balls[index + 10]
			table.insert(balls, {
				id = entry[1] .. "Ball",
				world = 3,
				name = entry[2],
				model = "Ball" .. entry[1],
				mult = source.mult * 75,
				price = source.price * world3PriceScale,
			})
		end
		local worldFourBalls = {
			{ "Crater", "Lunar Crater Ball" },
			{ "Meteor", "Copper Meteor Ball" },
			{ "Mars", "Mars Dome Ball" },
			{ "Seedpod", "Alien Seedpod Ball" },
			{ "Rocket", "Rocket Booster Ball" },
			{ "Ring", "Ringworld Ball" },
			{ "Quantum", "Dark Matter Ball" },
			{ "Pulsar", "Pulsar Ball" },
			{ "Supernova", "Supernova Ball" },
			{ "Singularity", "Black Hole Ball" },
		}
		for index, entry in ipairs(worldFourBalls) do
			local source = balls[index + 20]
			table.insert(balls, {
				id = entry[1] .. "Ball",
				world = 4,
				name = entry[2],
				model = "Ball" .. entry[1],
				mult = source.mult * 75,
				price = source.price * world4PriceScale,
			})
		end
		for tier, ball in ipairs(balls) do
			ball.tier = tier
		end
		GameData.Balls = balls

		local baseForgePrices = {
			100, 750, 5000, 35000, 250000, 900000, 3500000, 14000000, 55000000, 200000000,
			850000000, 3500000000, 14000000000, 60000000000, 240000000000,
		}
		local forgePrices = {}
		for _, price in ipairs(baseForgePrices) do
			table.insert(forgePrices, price)
		end
		for _, price in ipairs(baseForgePrices) do
			table.insert(forgePrices, price * world2PriceScale)
		end
		for _, price in ipairs(baseForgePrices) do
			table.insert(forgePrices, price * world2PriceScale * world3PriceScale)
		end
		for _, price in ipairs(baseForgePrices) do
			table.insert(forgePrices, price * world2PriceScale * world3PriceScale * world4PriceScale)
		end
		GameData.ForgePrices = forgePrices
		GameData.Forge = {
			World1ForgeMax = 15,
			World2ForgeMax = 30,
			World3ForgeMax = 45,
			World2PriceScale = world2PriceScale,
			World3PriceScale = world3PriceScale,
			World4PriceScale = world4PriceScale,
			World2GainScale = 200000000,
			World3GainScale = 400000000,
			World4GainScale = 13500000000,
		}

		GameData.Rarities = {
			Common = { order = 1 },
			Uncommon = { order = 2 },
			Rare = { order = 3 },
			Epic = { order = 4 },
			Legendary = { order = 5 },
			Mythic = { order = 6 },
			Limited = { order = 7 },
		}
		GameData.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Limited" }

		GameData.Eggs = {
			{
				id = "Forest", name = "Forest Egg", model = "ForestEgg", price = 250,
				boosts = { 1.5, 2, 3, 4, 5, 16 },
				pool = {
					{ "Chicken", "Common", 35 }, { "Cat", "Common", 30 }, { "Bunny", "Uncommon", 18 },
					{ "Crab", "Uncommon", 13 }, { "Fox", "Rare", 3 }, { "Unicorn", "Epic", 1 },
				},
			},
			{
				id = "Blossom", name = "Blossom Egg", model = "BlossomEgg", price = 30000,
				boosts = { 4, 5, 7, 9, 12, 36 },
				pool = {
					{ "Sheep", "Common", 35 }, { "Penguin", "Common", 30 }, { "RedPanda", "Uncommon", 18 },
					{ "Turtle", "Uncommon", 13 }, { "Peacock", "Rare", 3 }, { "Kitsune", "Epic", 1 },
				},
			},
			{
				id = "Crystal", name = "Crystal Egg", model = "CrystalEgg", price = 15000000,
				boosts = { 10, 13, 16, 20, 28, 80 },
				pool = {
					{ "Panda", "Common", 35 }, { "ArcticWolf", "Common", 30 }, { "GrizzlyBear", "Uncommon", 18 },
					{ "Bull", "Uncommon", 13 }, { "Rhino", "Rare", 3 }, { "CrystalPhoenix", "Epic", 1 },
				},
			},
			{
				id = "Magma", name = "Magma Egg", model = "MagmaEgg", price = 12000000000,
				boosts = { 24, 28, 36, 44, 60, 180 },
				pool = {
					{ "Raptor", "Common", 35 }, { "Mammoth", "Common", 30 }, { "Pegasus", "Uncommon", 18 },
					{ "Stingray", "Uncommon", 13 }, { "Wyvern", "Rare", 3 }, { "RuneGolem", "Epic", 1 },
				},
			},
			{
				id = "Galaxy", name = "Galaxy Egg", model = "GalaxyEgg", robux = 49, reclaimRobux = 19,
				productId = 3733303604, tripleRobux = 119, tripleProductId = 3733307890,
				boosts = { 45, 55, 95, 115, 220, 450 },
				pool = {
					{ "Bronto", "Rare", 40 }, { "StormGriffin", "Rare", 35 }, { "CrystalWyvern", "Epic", 12 },
					{ "StarbornPhoenix", "Epic", 6 }, { "Leviathan", "Legendary", 5 }, { "GalacticTitan", "Mythic", 2 },
				},
			},
			{
				id = "Singularity", name = "Singularity Egg", model = "SingularityEgg", robux = 149, reclaimRobux = 79,
				productId = 3733303686, tripleRobux = 249, tripleProductId = 3733307945,
				boosts = { 105, 130, 220, 270, 500, 850 },
				pool = {
					{ "Yeti", "Rare", 40 }, { "Kraken", "Rare", 35 }, { "Hydra", "Epic", 12 },
					{ "Cerberus", "Epic", 6 }, { "ObsidianGolem", "Legendary", 5 }, { "NovaGuardian", "Mythic", 2 },
				},
			},
		}
		for _, egg in ipairs(GameData.Eggs) do
			local total = 0
			local topOrder = 0
			for _, entry in ipairs(egg.pool) do
				total = total + entry[3]
				local rarityEntry = GameData.Rarities[entry[2]]
				if rarityEntry and rarityEntry.order > topOrder then
					topOrder = rarityEntry.order
				end
			end
			egg.total = total
			egg.topRarityOrder = topOrder
		end

		GameData.Evolutions = { "Enchanted", "Ascended", "Transcended" }
		GameData.DailyRewards = {
			{ kind = "CashBoost", seconds = 600, name = "2x Cash 10m" },
			{ kind = "Pet", pet = "Fox:2" },
			{ kind = "ScoopBoost", seconds = 300, name = "2x Scoops 5m" },
			{ kind = "CashBoost", seconds = 600, name = "2x Cash 10m" },
			{ kind = "Pet", pet = "Kraken:2" },
			{ kind = "ScoopBoost", seconds = 300, name = "2x Scoops 5m" },
			{ kind = "Cannon", cannon = "Blaze", name = "Blaze Cannon" },
		}
		GameData.PetLimits = { BaseEquipped = 3, MaxEquipped = 6, MaxPets = 500, EvolutionCopies = 5, DailyCooldown = 86400 }
		GameData.Products = {
			PetSlotProducts = {
				{ productId = 3715725686, robux = 89 },
				{ productId = 3715725741, robux = 149 },
				{ productId = 3715725800, robux = 229 },
			},
			DoubleCashPass = { passId = 2002568572, robux = 199 },
			TripleHatchPass = { passId = 2003330556, robux = 39 },
			OfflineDouble = { productId = 3735660115, price = 19 },
		}
		GameData.IndexRewards = {
			Start = { pet = "Chicken", scoops = 100 },
			Anchor = { egg = "Singularity", scoops = 200000000 },
			ScoopPercentPerPet = 1,
		}
		GameData.FirstSessionScoops = { waitSeconds = 900, boostSeconds = 1200 }
		GameData.CannonCraft = {
			Tiers = {
				{ skin = "Silver", cost = 50, world = 1 },
				{ skin = "Gold", cost = 100, world = 1 },
				{ skin = "Ruby", cost = 200, world = 2 },
				{ skin = "Blaze", cost = 300, world = 2 },
				{ skin = "Frost", cost = 400, world = 3 },
				{ skin = "Nuclear", cost = 500, world = 3 },
				{ skin = "Clockbreaker", cost = 500, world = 4 },
				{ skin = "Stormbell", cost = 500, world = 4 },
			},
			Bands = 12,
			DropOdds = 10,
			HitTime = 0.34,
			CompleteTime = 0.62,
			UnclassifiedCaps = { 150, 500, 900, 1000 },
		}
		GameData.CannonSkins = {
			Order = { "Basic", "Gold", "Blaze", "Plasma", "Galactic", "Divine" },
			Skins = {
				Basic = { Sale = "Default", Multiplier = 1, Robux = 0 },
				Silver = { Sale = "Craft", Multiplier = 1.15, Robux = 0 },
				Gold = { Sale = "Shop", Multiplier = 1.3, Robux = 49 },
				Ruby = { Sale = "Craft", Multiplier = 1.45, Robux = 0 },
				Blaze = { Sale = "Shop", Multiplier = 1.6, Robux = 99 },
				Frost = { Sale = "Craft", Multiplier = 1.8, Robux = 0 },
				Nuclear = { Sale = "Craft", Multiplier = 2, Robux = 0 },
				Plasma = { Sale = "Shop", Multiplier = 2.25, Robux = 149 },
				Galactic = { Sale = "Display", Multiplier = 3, Robux = 349 },
				Divine = { Sale = "Display", Multiplier = 5, Robux = 799 },
				Cookie = { Sale = "Gingerbread", Multiplier = 4, Gingerbread = 10000, Robux = 0 },
				Clockbreaker = { Sale = "Craft", Multiplier = 2.2, Robux = 0 },
				Stormbell = { Sale = "Craft", Multiplier = 2.4, Robux = 0 },
				RoyalFlush = { Sale = "Display", Multiplier = 3, Robux = 199 },
				UFO = { Sale = "Display", Multiplier = 6, Robux = 449 },
				EventHorizon = { Sale = "Display", Multiplier = 4, Robux = 299 },
				Phoenix = { Sale = "Display", Multiplier = 5, Robux = 399 },
				Prism = { Sale = "Display", Multiplier = 3.5, Robux = 249 },
				VoidFracture = { Sale = "Display", Multiplier = 7, Robux = 549 },
			},
		}
		GameData.Christmas = {
			Enabled = true,
			EndsAt = 1798761600,
			Wait = 900,
			Duration = 180,
			Period = 1080,
			DropOdds = 20,
			DropMin = 1,
			DropMax = 5,
			MaxBalance = 1000000000,
			EggId = "Christmas",
			CookieCannon = { skin = "Cookie", cost = 10000 },
			Helper = { hire = 200, extend = 200, seconds = 300, maxSeconds = 3600 },
			Twins = {
				["Corner Market"] = "GingerCottage",
				["Garden Cafe"] = "GingerBakery",
				["Town Clock"] = "GingerClockHouse",
				["Brick Atelier"] = "GingerTownhouse",
				["Bay Window Hotel"] = "GingerInn",
				["Grass District Hall"] = "GingerHall",
			},
			Houses = { "GingerCottage", "GingerBakery", "GingerClockHouse", "GingerTownhouse", "GingerInn", "GingerHall" },
		}
		GameData.Paths = {
			ShotRemote = "ReplicatedStorage.CannonballPower.Shot",
			CannonJoinProgressRemote = "ReplicatedStorage.CannonJoinProgress",
			PetTemplateRequestRemote = "ReplicatedStorage.CannonballPower.PetTemplateRequest",
			Plots = "Workspace.GrassDistrict.Plots.<PlotIndex>",
			ScoopSpot = "Workspace.GrassDistrict.Plots.<PlotIndex>.ScoopSpot",
			ForgeSpot = "Workspace.GrassDistrict.Plots.<PlotIndex>.ForgeSpot",
			FirePrompt = "Workspace.GrassDistrict.Plots.<PlotIndex>.CannonAnchor.Fire",
			CraftPrompt = "Workspace.GrassDistrict.Plots.<PlotIndex>.CannonWorkshop.CraftPad.ApplyCannonScrap",
			BallPrompt = "Workspace.GrassDistrict.Hub.Balls.<BallId>.BallAnchor.Ball",
			WorldPortalPrompt = "Workspace.GrassDistrict.Scenery.World2Portal.PortalPromptAnchor.WorldPortal",
			HatchRevealGui = "PlayerGui.CannonFX.HatchReveal",
			PopupGuis = "PlayerGui.CannonFX.GameplayPopup, ShotCashTotal, CanAffordBanner",
			SuperChargeGui = "PlayerGui.CannonFX.SuperChargeScreen",
			SantaHelpers = "Workspace.SantaHelpers.1",
		}
		GameData.PlayerAttributes = {
			"AcquisitionSource", "AcquisitionSourceStatus", "Ball", "Balls", "Cannon", "CannonCraft", "Cash",
			"CashBoostResumeAt", "CashBoostUntil", "DailyDay", "DailyLast", "DailyLoaded", "DailyRewardLegacyClaims",
			"DailyRewardReclaims", "DailyUnlockAt", "DailyUnlocked", "DoubleCashOwned", "EffectsVolumePercent",
			"Equipped", "EquippedPets", "FirstEverSession", "FirstScoopsEligible", "FirstScoopsReadyAt",
			"FirstTrainingOfferFeatured", "FriendBoostPercent", "FurthestShot", "Gingerbread", "HasHatchedPetEgg",
			"HasHatchedShopEgg", "HasPaidCannon", "IndexClaimed", "IndexFound", "IntroFinished", "IntroPlaying",
			"JoinControlsReady", "MusicVolumePercent", "OfflineChecked", "OfflineDoubleBusy", "OfflineExitHornReady",
			"OfflineScoopPending", "OwnedCannons", "PetMult", "PetSlotProductId", "PetSlots", "Pets", "PlaytimeBase",
			"PlaytimeJoined", "PlotIndex", "Powder", "PurchaseReclaimFirstSeen", "PurchaseReclaimUnlockAt", "RobuxSpent",
			"ScoopBoostResumeAt", "ScoopBoostUntil", "ScoopSize", "SelectedCannon", "ShotActive", "StarterPopupPending",
			"StarterPopupUnlocked", "StarterPurchased", "StarterReminderSeen", "Station", "TrainingBoostLevel",
			"TripleHatchOwned", "TutorialBannerDone", "TutorialStep", "WorkshopGuideReady", "World", "World1Completed",
			"World2Completed", "World2PortalSeen", "World2ScoopPacks", "World3Completed", "World3Packs",
			"World3PortalSeen", "World4Packs", "World4PortalSeen", "WorldUnlocked",
		}
		GameData.Chain = {
			"ClaimDaily", "ClaimIndex", "EvolvePets", "EquipBest", "UpgradeForge", "BuyBall", "HatchEgg",
			"CraftCannon", "Fire", { "Scoop", "Train" },
		}
		GameData.Inferred = {
			StationEntry = "Station attribute is set by the server after the character stands within Constants.StationRadius of ScoopSpot or ForgeSpot",
			HatchProximity = "HatchEgg may require standing near an egg stand; the egg stand path is not in the provided files",
			DailyGate = "ClaimDaily argument is DailyDay + 1 and requires DailyLast + DailyCooldown to have elapsed",
			StationExit = "Jumping while Station is Scoop or Forge exits the station",
		}
	end

	GameData.roundSignificant = function(value)
		if value < 100 then
			return math.floor(value + 0.5)
		end
		local magnitude = 10 ^ (math.floor(math.log10(value)) - 1)
		return math.floor(value / magnitude + 0.5) * magnitude
	end

	GameData.worldOneBuildingCash = function(buildingIndex)
		return GameData.roundSignificant(1.55 ^ (buildingIndex - 1) * 5)
	end

	GameData.forgeGain = function(level)
		local forge = GameData.Forge
		if level <= forge.World1ForgeMax then
			return 2 ^ level
		elseif level <= forge.World2ForgeMax then
			return forge.World2GainScale * 2 ^ (level - forge.World1ForgeMax)
		elseif level <= forge.World3ForgeMax then
			return forge.World2GainScale * forge.World3GainScale * 2 ^ (level - forge.World2ForgeMax)
		end
		return forge.World2GainScale * forge.World3GainScale * forge.World4GainScale * 2 ^ (level - forge.World3ForgeMax)
	end

	GameData.forgeUnlocked = function(level, worldUnlocked)
		return math.ceil(level / GameData.Forge.World1ForgeMax) <= worldUnlocked
	end

	GameData.tutorialAllowsFire = function(step)
		local tutorial = GameData.Tutorial
		if step == tutorial.Fire or step == tutorial.FireMore then
			return true
		end
		return tutorial.Forge <= step
	end

	GameData.petKey = function(petId, stage)
		if stage > 0 then
			return petId .. ":" .. stage
		end
		return petId
	end

	GameData.findPet = function(petId)
		for _, egg in ipairs(GameData.Eggs) do
			for index, entry in ipairs(egg.pool) do
				if entry[1] == petId then
					return egg, index, entry
				end
			end
		end
		return nil
	end

	GameData.petBonus = function(petKey)
		local petId, stageText = string.match(petKey, "^([^:]+):?(%d*)$")
		local egg, index = GameData.findPet(petId)
		if not egg then
			return 0
		end
		local stage = tonumber(stageText) or 0
		return egg.boosts[index] * 3 ^ stage - 1
	end

	GameData.petMultiplier = function(petKeys)
		local multiplier = 1
		for _, petKey in ipairs(petKeys) do
			multiplier = multiplier + GameData.petBonus(petKey)
		end
		return multiplier
	end

	local gameDataOk, gameDataError = pcall(buildGameData)

	local RemoteSchema = {
		UpgradeForge = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "UpgradeForge",
			params = { { name = "action", type = "string", values = { "UpgradeForge" } }, { name = "forgeLevel", type = "number" } },
			minInterval = 0.5, status = "verified",
		},
		HatchEgg = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "HatchEgg",
			params = { { name = "action", type = "string", values = { "HatchEgg" } }, { name = "eggId", type = "string" }, { name = "count", type = "number", values = { 1 } } },
			minInterval = 1, status = "partially verified",
		},
		FinishHatch = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "FinishHatch",
			params = { { name = "action", type = "string", values = { "FinishHatch" } }, { name = "count", type = "number", values = { 1 } } },
			minInterval = 1, status = "partially verified",
		},
		EquipBest = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "EquipBest",
			params = { { name = "action", type = "string", values = { "EquipBest" } } },
			minInterval = 2, status = "verified",
		},
		EvolveAllPets = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "EvolveAllPets",
			params = { { name = "action", type = "string", values = { "EvolveAllPets" } } },
			minInterval = 2, status = "verified",
		},
		ClaimIndex = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "ClaimIndex",
			params = { { name = "action", type = "string", values = { "ClaimIndex" } } },
			minInterval = 2, status = "verified",
		},
		ClaimDaily = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "ClaimDaily",
			params = { { name = "action", type = "string", values = { "ClaimDaily" } }, { name = "day", type = "number" } },
			minInterval = 5, status = "partially verified",
		},
		HelperBuy = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "HelperBuy",
			params = { { name = "action", type = "string", values = { "HelperBuy" } } },
			minInterval = 0.35, status = "verified",
		},
		WorldTravel = {
			path = "ReplicatedStorage.CannonballPower.Shot", kind = "RemoteEvent", action = "WorldTravel",
			params = {},
			minInterval = 1, status = "unverified",
		},
	}

	local remoteCache = {}
	local lastFired = {}
	local serverEvents = {}
	local notifyTimes = {}

	local function notify(title, content, duration)
		pcall(function()
			gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
		end)
	end

	local function notifyThrottled(key, title, content, interval)
		local now = os.clock()
		if notifyTimes[key] and now - notifyTimes[key] < (interval or 10) then
			return
		end
		notifyTimes[key] = now
		notify(title, content)
	end

	local function getRemote(path)
		local cached = remoteCache[path]
		if cached and cached.Parent then
			return cached
		end
		local parts = string.split(path, ".")
		local serviceOk, node = pcall(function()
			return game:GetService(parts[1])
		end)
		if not serviceOk then
			return nil
		end
		for index = 2, #parts do
			if not node then
				return nil
			end
			node = node:FindFirstChild(parts[index])
		end
		remoteCache[path] = node
		return node
	end

	local function fire(remote, ...)
		if not remote then
			return false, "missing"
		end
		local args = { ... }
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args))
			end
			remote:FireServer(table.unpack(args))
			return true
		end)
	end

	local function validateArguments(schema, args)
		if #args ~= #schema.params then
			return false
		end
		for index, parameter in ipairs(schema.params) do
			local value = args[index]
			if type(value) ~= parameter.type then
				return false
			end
			if parameter.values then
				local allowed = false
				for _, candidate in ipairs(parameter.values) do
					if candidate == value then
						allowed = true
					end
				end
				if not allowed then
					return false
				end
			end
		end
		return true
	end

	local function gateFire(schemaKey, ...)
		local schema = RemoteSchema[schemaKey]
		if not schema or schema.status == "unverified" then
			notifyThrottled("unverified_" .. tostring(schemaKey), "Unverified", "Unverified: needs more data", 15)
			return false, "unverified"
		end
		local args = { schema.action, ... }
		if not validateArguments(schema, args) then
			return false, "arguments"
		end
		local remote = getRemote(schema.path)
		if not remote then
			notifyThrottled("missing_" .. schema.path, "Remote Missing", schema.path, 20)
			return false, "missing"
		end
		local pathKey = "path:" .. schema.path
		local now = os.clock()
		local waitTime = math.max(
			(lastFired[schemaKey] or 0) + schema.minInterval - now,
			(lastFired[pathKey] or 0) + 0.1 - now
		)
		if waitTime > 0 then
			task.wait(math.min(waitTime, 2))
		end
		lastFired[schemaKey] = os.clock()
		lastFired[pathKey] = os.clock()
		return fire(remote, table.unpack(args))
	end

	local function attribute(name)
		return LocalPlayer:GetAttribute(name)
	end

	local function numberAttribute(name)
		return tonumber(attribute(name)) or 0
	end

	local function decodeJson(name)
		local raw = attribute(name)
		if type(raw) ~= "string" or raw == "" then
			return {}
		end
		local decodeOk, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if decodeOk and type(decoded) == "table" then
			return decoded
		end
		return {}
	end

	local function getPlot()
		local plotIndex = attribute("PlotIndex")
		if not plotIndex then
			return nil
		end
		return resolve(Workspace, "GrassDistrict", "Plots", tostring(plotIndex))
	end

	local function positionOf(instance)
		if typeof(instance) ~= "Instance" then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position
		end
		if instance:IsA("Attachment") then
			return instance.WorldPosition
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position
		end
		return nil
	end

	local function promptPosition(prompt)
		return positionOf(prompt.Parent)
	end

	local function waitFor(predicate, timeout, job)
		local deadline = os.clock() + timeout
		while os.clock() < deadline do
			if unloaded or (job and job.cancelled) then
				return false
			end
			local predicateOk, result = pcall(predicate)
			if predicateOk and result then
				return true
			end
			task.wait(0.1)
		end
		return false
	end

	local function shouldStop(job)
		if unloaded then
			return true
		end
		if job and job.cancelled then
			return true
		end
		if not getCharacter() then
			return true
		end
		return false
	end

	local function waitInterruptible(seconds, job)
		local untilTime = os.clock() + seconds
		while os.clock() < untilTime do
			if shouldStop(job) then
				return false
			end
			task.wait(0.05)
		end
		return true
	end

	local sequencerState = { busy = false, current = nil, origin = nil, lastMoveDelayEnd = 0, counter = 0 }
	local movement = { tween = nil, marker = nil }
	local CharacterController = {}

	CharacterController.requestJump = function()
		local _, humanoid = getCharacter()
		if humanoid then
			humanoid.Jump = true
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end

	local function currentSpeed()
		local _, humanoid = getCharacter()
		if not humanoid then
			return 1
		end
		if humanoid.WalkSpeed <= 0 then
			return 1
		end
		return humanoid.WalkSpeed
	end

	local function cancelTween()
		local tween = movement.tween
		movement.tween = nil
		if tween then
			pcall(function()
				tween:Cancel()
				tween:Destroy()
			end)
		end
	end

	local function showMarker(position)
		if not FarmState.Options.ShowMarker then
			return
		end
		local marker = movement.marker
		if not marker or not marker.Parent then
			marker = Instance.new("Part")
			marker.Name = "CannonDistrictMarker"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Color = Color3.fromRGB(0, 170, 190)
			marker.Parent = Workspace
			movement.marker = marker
		end
		marker.CFrame = CFrame.new(position)
		marker.Transparency = 0.2
	end

	local function hideMarker()
		if movement.marker then
			movement.marker.Transparency = 1
		end
	end

	onCleanup(function()
		cancelTween()
		if movement.marker then
			movement.marker:Destroy()
			movement.marker = nil
		end
	end)

	local function leaveStation(job)
		local station = attribute("Station")
		if station ~= "Scoop" and station ~= "Forge" then
			return
		end
		local deadline = os.clock() + 3
		while os.clock() < deadline and not shouldStop(job) do
			CharacterController.requestJump()
			task.wait(0.35)
			local current = attribute("Station")
			if current ~= "Scoop" and current ~= "Forge" then
				return
			end
		end
	end

	local function flatDistance(first, second)
		local delta = first - second
		return Vector3.new(delta.X, 0, delta.Z).Magnitude
	end

	local function walkTo(position, arrival, job)
		local _, humanoid = getCharacter()
		if not humanoid then
			return false
		end
		local deadline = os.clock() + FarmState.Numbers.MoveTimeout
		local finished = false
		local finishedConnection = humanoid.MoveToFinished:Connect(function()
			finished = true
		end)
		local function atPosition(target, tolerance)
			local _, _, root = getCharacter()
			if not root then
				return false
			end
			return flatDistance(root.Position, target) <= tolerance and math.abs(root.Position.Y - target.Y) <= math.max(tolerance, 6)
		end
		local waypoints = nil
		if FarmState.Options.UsePathfinding then
			local _, _, startRoot = getCharacter()
			local path = PathfindingService:CreatePath()
			local pathOk = pcall(function()
				path:ComputeAsync(startRoot.Position, position)
			end)
			if pathOk and path.Status == Enum.PathStatus.Success then
				waypoints = path:GetWaypoints()
			end
		end
		if waypoints then
			for _, waypoint in ipairs(waypoints) do
				if shouldStop(job) or os.clock() > deadline then
					break
				end
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
				humanoid:MoveTo(waypoint.Position)
				local waypointDeadline = os.clock() + 3
				while os.clock() < waypointDeadline and not shouldStop(job) and not atPosition(waypoint.Position, 3) do
					task.wait(0.1)
				end
			end
		else
			local lastIssue = 0
			while os.clock() < deadline and not shouldStop(job) and not atPosition(position, arrival) do
				if os.clock() - lastIssue > 1.5 or finished then
					lastIssue = os.clock()
					finished = false
					humanoid:MoveTo(position)
				end
				task.wait(0.1)
			end
		end
		finishedConnection:Disconnect()
		local reached = atPosition(position, arrival)
		if not reached then
			local _, _, root = getCharacter()
			if root then
				humanoid:MoveTo(root.Position)
			end
		end
		return reached
	end

	local function tweenTo(position, job)
		local _, _, startRoot = getCharacter()
		if not startRoot then
			return false
		end
		local initialSpeed = currentSpeed() * FarmState.Numbers.TweenSpeedMultiplier
		local guardDeadline = os.clock() + (startRoot.Position - position).Magnitude / initialSpeed * 2 + 5
		while true do
			if shouldStop(job) or os.clock() > guardDeadline then
				cancelTween()
				return false
			end
			local _, _, root = getCharacter()
			if not root then
				return false
			end
			local offset = position - root.Position
			local remaining = offset.Magnitude
			if remaining < 0.5 then
				cancelTween()
				return true
			end
			local speed = currentSpeed() * FarmState.Numbers.TweenSpeedMultiplier
			local stepTime = math.min(1, remaining / speed)
			local stepTarget = position
			if remaining / speed > 1 then
				stepTarget = root.Position + offset.Unit * speed * stepTime
			end
			cancelTween()
			local tween = TweenService:Create(root, TweenInfo.new(stepTime, Enum.EasingStyle.Linear), { CFrame = CFrame.new(stepTarget) })
			movement.tween = tween
			tween:Play()
			local stepDeadline = os.clock() + stepTime + 1
			while tween.PlaybackState == Enum.PlaybackState.Playing or tween.PlaybackState == Enum.PlaybackState.Begin do
				if shouldStop(job) or os.clock() > stepDeadline then
					cancelTween()
					return false
				end
				task.wait(0.03)
			end
		end
	end

	local function teleportTo(position)
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		root.CFrame = CFrame.new(position)
		root.AssemblyLinearVelocity = Vector3.zero
		return true
	end

	local function finishDelayedMove(job)
		waitInterruptible(PostMoveDelay, job)
		sequencerState.lastMoveDelayEnd = os.clock()
	end

	local function moveTo(position, options)
		options = options or {}
		local job = options.job
		local method = options.method or FarmState.Selections.MovementMethod
		if not getCharacter() then
			return false
		end
		leaveStation(job)
		if not getCharacter() then
			return false
		end
		showMarker(position)
		local arrival = options.arrival or FarmState.Numbers.ArrivalDistance
		local reached = false
		if method == "Click To Move" then
			reached = walkTo(position, arrival, job)
			if not reached and not shouldStop(job) then
				reached = tweenTo(position, job)
				if reached then
					finishDelayedMove(job)
				end
			end
		elseif method == "Tween" then
			reached = tweenTo(position, job)
			if reached then
				finishDelayedMove(job)
			end
		else
			reached = teleportTo(position)
			if reached then
				finishDelayedMove(job)
			end
		end
		hideMarker()
		return reached
	end

	local function standingTarget(position)
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			return position + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
		end
		return position + Vector3.new(0, 3, 0)
	end

	local function submitJob(job)
		sequencerState.counter = sequencerState.counter + 1
		job.seq = sequencerState.counter
		for index = #sequencerQueue, 1, -1 do
			local queued = sequencerQueue[index]
			if queued.owner == job.owner and (job.priority >= ManualPriority or queued.target == job.target) then
				table.remove(sequencerQueue, index)
			end
		end
		local current = sequencerState.current
		if current and current.owner == job.owner and current.target == job.target and job.priority < ManualPriority then
			return false
		end
		if job.priority >= ManualPriority and current and current.priority < ManualPriority then
			current.cancelled = true
			if not current.requeued then
				sequencerState.counter = sequencerState.counter + 1
				table.insert(sequencerQueue, {
					owner = current.owner,
					priority = current.priority,
					target = current.target,
					run = current.run,
					timeout = current.timeout,
					requeued = true,
					seq = sequencerState.counter,
				})
			end
		end
		table.insert(sequencerQueue, job)
		table.sort(sequencerQueue, function(first, second)
			if first.priority ~= second.priority then
				return first.priority > second.priority
			end
			return first.seq < second.seq
		end)
		return true
	end

	local function removeJobsByOwner(owner)
		for index = #sequencerQueue, 1, -1 do
			if sequencerQueue[index].owner == owner then
				table.remove(sequencerQueue, index)
			end
		end
		local current = sequencerState.current
		if current and current.owner == owner then
			current.cancelled = true
		end
	end

	local function runJob(job)
		sequencerState.current = job
		job.cancelled = false
		local finished = false
		local succeeded = false
		task.spawn(function()
			local runOk, result = pcall(job.run, job)
			succeeded = runOk and result ~= false
			finished = true
		end)
		local deadline = os.clock() + (job.timeout or 60)
		while not finished and not unloaded do
			if os.clock() > deadline then
				job.cancelled = true
				break
			end
			task.wait(0.05)
		end
		if job.cancelled then
			local grace = os.clock() + 2
			while not finished and os.clock() < grace and not unloaded do
				task.wait(0.05)
			end
		end
		sequencerState.current = nil
		FarmState.Stats.LastJob = job.owner .. (succeeded and " ok" or " failed")
	end

	local function movementDependentOn()
		return isOn("AutoScoop") or isOn("AutoTrain") or isOn("AutoFire") or isOn("AutoCraft") or isOn("AutoBuyBall")
	end

	local function sequencerStep()
		if sequencerState.busy then
			return
		end
		local job = table.remove(sequencerQueue, 1)
		if not job then
			return
		end
		sequencerState.busy = true
		if job.priority < ManualPriority and not sequencerState.origin then
			local _, _, root = getCharacter()
			if root then
				sequencerState.origin = root.CFrame
			end
		end
		FarmState.CurrentAction = job.owner
		runJob(job)
		if not unloaded and os.clock() - sequencerState.lastMoveDelayEnd > 0.25 then
			waitInterruptible(ActionDelay, nil)
		end
		sequencerState.busy = false
		FarmState.CurrentAction = "None"
		if sequencerState.origin and #sequencerQueue == 0 and not movementDependentOn() then
			local origin = sequencerState.origin
			sequencerState.origin = nil
			sequencerState.busy = true
			moveTo(origin.Position, { method = "Teleport" })
			sequencerState.busy = false
		end
	end

	local function approachPrompt(prompt, job)
		local position = promptPosition(prompt)
		if not position then
			return false
		end
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		local reach = math.max(2, prompt.MaxActivationDistance - 2)
		if (root.Position - position).Magnitude <= reach then
			return true
		end
		local target = Vector3.new(position.X, root.Position.Y, position.Z)
		moveTo(target, { job = job, arrival = math.max(1.5, reach - 1) })
		local _, _, newRoot = getCharacter()
		return newRoot ~= nil and (newRoot.Position - position).Magnitude <= reach + 1
	end

	local function triggerPrompt(prompt)
		if typeof(fireproximityprompt) ~= "function" then
			notifyThrottled("noprompt", "Executor", "fireproximityprompt is not available", 30)
			return false
		end
		return pcall(function()
			fireproximityprompt(prompt)
		end)
	end

	local function holdStation(stationName, spotName, seconds, job)
		local plot = getPlot()
		local spot = plot and plot:FindFirstChild(spotName)
		if not spot or not spot:IsA("BasePart") then
			return false
		end
		if attribute("Station") ~= stationName then
			local entered = false
			for _ = 1, 2 do
				moveTo(standingTarget(spot.Position + Vector3.new(0, spot.Size.Y / 2, 0)), { job = job, arrival = 3 })
				entered = waitFor(function()
					return attribute("Station") == stationName
				end, 3, job)
				if entered then
					break
				end
			end
			if not entered then
				return false
			end
		end
		waitInterruptible(seconds, job)
		return true
	end

	local ballBlacklist = {}

	local function ownedBall(ballId)
		for _, owned in ipairs(decodeJson("Balls")) do
			if owned == ballId then
				return true
			end
		end
		return false
	end

	local function currentBallMultiplier()
		local currentId = attribute("Ball")
		for _, ball in ipairs(GameData.Balls) do
			if ball.id == currentId then
				return ball.mult
			end
		end
		return 0
	end

	local function pickBall()
		local currentCash = numberAttribute("Cash")
		local worldUnlocked = math.max(1, numberAttribute("WorldUnlocked"))
		local multiplier = currentBallMultiplier()
		local best = nil
		for _, ball in ipairs(GameData.Balls) do
			local blocked = ballBlacklist[ball.id] and ballBlacklist[ball.id] > os.clock()
			if ball.price > 0 and ball.price <= currentCash and (ball.world or 1) <= worldUnlocked
				and ball.mult > multiplier and not ownedBall(ball.id) and not blocked then
				if not best or ball.mult > best.mult then
					best = ball
				end
			end
		end
		return best
	end

	local function ballPrompt(ballId)
		return resolve(Workspace, "GrassDistrict", "Hub", "Balls", ballId, "BallAnchor", "Ball")
	end

	local function firePrompt(plot)
		local prompt = resolve(plot, "CannonAnchor", "Fire")
		if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
			return prompt
		end
		return nil
	end

	local function craftPrompt(plot)
		local prompt = resolve(plot, "CannonWorkshop", "CraftPad", "ApplyCannonScrap")
		if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
			return prompt
		end
		return nil
	end

	local ChainActions = {}

	table.insert(ChainActions, {
		name = "Fire",
		flag = "AutoFire",
		timeout = function()
			return 70
		end,
		canRun = function()
			local plot = getPlot()
			if not plot or attribute("ShotActive") == true then
				return false
			end
			if not GameData.tutorialAllowsFire(numberAttribute("TutorialStep")) then
				return false
			end
			return numberAttribute("Powder") >= FarmState.Numbers.MinPowder and firePrompt(plot) ~= nil
		end,
		run = function(job)
			local plot = getPlot()
			local prompt = plot and firePrompt(plot)
			if not prompt or not approachPrompt(prompt, job) then
				return false
			end
			for _ = 1, 2 do
				triggerPrompt(prompt)
				local started = waitFor(function()
					return attribute("ShotActive") == true
				end, 3, job)
				if started then
					waitFor(function()
						return attribute("ShotActive") ~= true
					end, 40, job)
					FarmState.Stats.Shots = FarmState.Stats.Shots + 1
					return true
				end
			end
			return false
		end,
	})

	table.insert(ChainActions, {
		name = "Craft",
		flag = "AutoCraft",
		timeout = function()
			return 120
		end,
		canRun = function()
			local plot = getPlot()
			if not plot then
				return false
			end
			local data = decodeJson("CannonCraft")
			if (tonumber(data.balance) or 0) < 1 then
				return false
			end
			if (tonumber(data.world) or 1) > math.max(1, numberAttribute("WorldUnlocked")) then
				return false
			end
			return craftPrompt(plot) ~= nil
		end,
		run = function(job)
			local plot = getPlot()
			local prompt = plot and craftPrompt(plot)
			if not prompt or not approachPrompt(prompt, job) then
				return false
			end
			local limit = os.clock() + 100
			while os.clock() < limit and not shouldStop(job) do
				local data = decodeJson("CannonCraft")
				if (tonumber(data.balance) or 0) < 1 then
					break
				end
				triggerPrompt(prompt)
				FarmState.Stats.Crafts = FarmState.Stats.Crafts + 1
				waitInterruptible(GameData.CannonCraft.CompleteTime + 0.15, job)
			end
			return true
		end,
	})

	table.insert(ChainActions, {
		name = "BuyBall",
		flag = "AutoBuyBall",
		timeout = function()
			return 60
		end,
		canRun = function()
			local ball = pickBall()
			return ball ~= nil and ballPrompt(ball.id) ~= nil
		end,
		run = function(job)
			local ball = pickBall()
			local prompt = ball and ballPrompt(ball.id)
			if not prompt or not approachPrompt(prompt, job) then
				return false
			end
			triggerPrompt(prompt)
			local bought = waitFor(function()
				return ownedBall(ball.id)
			end, 4, job)
			if bought then
				FarmState.Stats.BallsBought = FarmState.Stats.BallsBought + 1
				return true
			end
			ballBlacklist[ball.id] = os.clock() + 60
			notifyThrottled("ballfail", "Ball Purchase", "Purchase of " .. ball.name .. " was not confirmed", 30)
			return false
		end,
	})

	table.insert(ChainActions, {
		name = "Scoop",
		flag = "AutoScoop",
		timeout = function()
			return FarmState.Numbers.ScoopSeconds + 40
		end,
		canRun = function()
			return getPlot() ~= nil
		end,
		run = function(job)
			return holdStation("Scoop", "ScoopSpot", FarmState.Numbers.ScoopSeconds, job)
		end,
	})

	table.insert(ChainActions, {
		name = "Train",
		flag = "AutoTrain",
		timeout = function()
			return FarmState.Numbers.TrainSeconds + 40
		end,
		canRun = function()
			return getPlot() ~= nil
		end,
		run = function(job)
			return holdStation("Forge", "ForgeSpot", FarmState.Numbers.TrainSeconds, job)
		end,
	})

	local priorityOfAction = {}
	for index, entry in ipairs(GameData.Chain) do
		local basePriority = 100 - index * 5
		if type(entry) == "table" then
			for _, name in ipairs(entry) do
				priorityOfAction[name] = basePriority
			end
		else
			priorityOfAction[entry] = basePriority
		end
	end

	local roundRobin = {}

	local function orchestratorStep()
		if sequencerState.busy or #sequencerQueue > 0 then
			return
		end
		local groups = {}
		local priorities = {}
		for _, action in ipairs(ChainActions) do
			local priority = priorityOfAction[action.name] or 1
			if not groups[priority] then
				groups[priority] = {}
				table.insert(priorities, priority)
			end
			table.insert(groups[priority], action)
		end
		table.sort(priorities, function(first, second)
			return first > second
		end)
		for _, priority in ipairs(priorities) do
			local group = groups[priority]
			local start = roundRobin[priority] or 0
			for offset = 1, #group do
				local index = (start + offset - 1) % #group + 1
				local action = group[index]
				if isOn(action.flag) then
					local canOk, canResult = pcall(action.canRun)
					if canOk and canResult then
						roundRobin[priority] = index
						submitJob({
							owner = action.name,
							priority = priority,
							target = action.name,
							timeout = action.timeout(),
							run = action.run,
						})
						return
					end
				end
			end
		end
	end

	local function countList(name)
		return #decodeJson(name)
	end

	local function petCounts()
		local counts = {}
		for _, key in ipairs(decodeJson("Pets")) do
			counts[key] = (counts[key] or 0) + 1
		end
		return counts
	end

	local function canEvolve()
		local limits = GameData.PetLimits
		for key, count in pairs(petCounts()) do
			local stage = tonumber(string.match(key, ":(%d+)$")) or 0
			if count >= limits.EvolutionCopies and stage < #GameData.Evolutions then
				return true
			end
		end
		return false
	end

	local function eggAllowed(egg)
		if not egg.price or egg.robux then
			return false
		end
		if (egg.world or 1) > math.max(1, numberAttribute("WorldUnlocked")) then
			return false
		end
		local minimumOrder = GameData.Rarities[FarmState.Selections.MinimumRarity]
		if not minimumOrder or not egg.topRarityOrder or egg.topRarityOrder < minimumOrder.order then
			return false
		end
		return true
	end

	local function pickEgg()
		local currentCash = numberAttribute("Cash")
		local selection = FarmState.Selections.Egg
		local best = nil
		for _, egg in ipairs(GameData.Eggs) do
			if eggAllowed(egg) and egg.price <= currentCash then
				if selection == "Best Affordable" then
					if not best or egg.price > best.price then
						best = egg
					end
				elseif selection == egg.id then
					best = egg
				end
			end
		end
		return best
	end

	local remoteState = {
		hatchFailures = 0,
		hatchPausedUntil = 0,
		dailyFailures = 0,
		dailyPausedUntil = 0,
		lastEquip = 0,
		lastHelper = 0,
		lastEvolve = 0,
		lastIndex = 0,
	}

	local RemoteActions = {}

	table.insert(RemoteActions, {
		name = "UpgradeForge",
		flag = "AutoUpgradeForge",
		interval = function()
			return FarmState.Numbers.ForgeInterval
		end,
		canRun = function()
			local plot = getPlot()
			if not plot then
				return false
			end
			local level = tonumber(plot:GetAttribute("ForgeLevel")) or 0
			local price = GameData.ForgePrices[level + 1]
			if not price or numberAttribute("Cash") < price then
				return false
			end
			return GameData.forgeUnlocked(level + 1, math.max(1, numberAttribute("WorldUnlocked")))
		end,
		run = function()
			local plot = getPlot()
			local level = tonumber(plot:GetAttribute("ForgeLevel")) or 0
			local fired = gateFire("UpgradeForge", level)
			if fired then
				local upgraded = waitFor(function()
					return (tonumber(plot:GetAttribute("ForgeLevel")) or 0) > level
				end, 3, nil)
				if upgraded then
					FarmState.Stats.ForgeUpgrades = FarmState.Stats.ForgeUpgrades + 1
				end
			end
		end,
	})

	table.insert(RemoteActions, {
		name = "EquipBest",
		flag = "AutoEquipBest",
		interval = function()
			return 2
		end,
		canRun = function()
			local owned = countList("Pets")
			local equipped = countList("EquippedPets")
			local slots = math.min(numberAttribute("PetSlots"), GameData.PetLimits.MaxEquipped)
			return equipped < math.min(owned, slots) and os.clock() - remoteState.lastEquip > 5
		end,
		run = function()
			remoteState.lastEquip = os.clock()
			gateFire("EquipBest")
		end,
	})

	table.insert(RemoteActions, {
		name = "EvolvePets",
		flag = "AutoEvolve",
		interval = function()
			return 3
		end,
		canRun = function()
			return canEvolve() and os.clock() - remoteState.lastEvolve > 8
		end,
		run = function()
			remoteState.lastEvolve = os.clock()
			gateFire("EvolveAllPets")
		end,
	})

	table.insert(RemoteActions, {
		name = "ClaimIndex",
		flag = "AutoClaimIndex",
		interval = function()
			return 3
		end,
		canRun = function()
			return countList("IndexFound") > countList("IndexClaimed") and os.clock() - remoteState.lastIndex > 6
		end,
		run = function()
			remoteState.lastIndex = os.clock()
			gateFire("ClaimIndex")
		end,
	})

	table.insert(RemoteActions, {
		name = "ClaimDaily",
		flag = "AutoDaily",
		interval = function()
			return 5
		end,
		canRun = function()
			if os.clock() < remoteState.dailyPausedUntil or attribute("DailyLoaded") ~= true then
				return false
			end
			local day = numberAttribute("DailyDay") + 1
			if day > #GameData.DailyRewards then
				return false
			end
			local last = numberAttribute("DailyLast")
			return last <= 0 or Workspace:GetServerTimeNow() >= last + GameData.PetLimits.DailyCooldown
		end,
		run = function()
			local day = numberAttribute("DailyDay") + 1
			gateFire("ClaimDaily", day)
			local claimed = waitFor(function()
				return numberAttribute("DailyDay") >= day
			end, 4, nil)
			if claimed then
				remoteState.dailyFailures = 0
			else
				remoteState.dailyFailures = remoteState.dailyFailures + 1
				if remoteState.dailyFailures >= 3 then
					remoteState.dailyPausedUntil = os.clock() + 600
					remoteState.dailyFailures = 0
					notifyThrottled("dailypause", "Daily Reward", "Claim was not confirmed three times, pausing for 10 minutes", 60)
				end
			end
		end,
	})

	table.insert(RemoteActions, {
		name = "HelperBuy",
		flag = "AutoHelper",
		interval = function()
			return 5
		end,
		canRun = function()
			local christmas = GameData.Christmas
			if not christmas.Enabled or Workspace:GetServerTimeNow() >= christmas.EndsAt then
				return false
			end
			return numberAttribute("Gingerbread") >= christmas.Helper.hire and os.clock() - remoteState.lastHelper > christmas.Helper.seconds - 20
		end,
		run = function()
			remoteState.lastHelper = os.clock()
			gateFire("HelperBuy")
		end,
	})

	table.insert(RemoteActions, {
		name = "HatchEgg",
		flag = "AutoHatch",
		interval = function()
			return FarmState.Numbers.HatchDelay
		end,
		canRun = function()
			if os.clock() < remoteState.hatchPausedUntil then
				return false
			end
			if countList("Pets") >= GameData.PetLimits.MaxPets then
				return false
			end
			return pickEgg() ~= nil
		end,
		run = function()
			local egg = pickEgg()
			if not egg then
				return
			end
			local started = os.clock()
			local before = attribute("Pets")
			local fired = gateFire("HatchEgg", egg.id, 1)
			local previewed = fired and waitFor(function()
				local event = serverEvents.HatchPreview
				return event ~= nil and event.time >= started
			end, 6, nil)
			local granted = false
			if previewed then
				waitInterruptible(GameData.Constants.HatchAnimationSeconds + 0.1, nil)
				gateFire("FinishHatch", 1)
				granted = waitFor(function()
					return attribute("Pets") ~= before
				end, 6, nil)
			end
			if granted then
				remoteState.hatchFailures = 0
				FarmState.Stats.Hatches = FarmState.Stats.Hatches + 1
			else
				remoteState.hatchFailures = remoteState.hatchFailures + 1
				if remoteState.hatchFailures >= 3 then
					remoteState.hatchFailures = 0
					remoteState.hatchPausedUntil = os.clock() + 60
					notifyThrottled("hatchpause", "Hatching", "Three hatches were not confirmed. The server may require standing at an egg stand. Pausing for 60 seconds", 30)
				end
			end
		end,
	})

	local function startRemoteLoops()
		for _, action in ipairs(RemoteActions) do
			setLoop("Remote_" .. action.name, function()
				return isOn(action.flag)
			end, action.interval, function()
				if action.canRun() then
					action.run()
				end
			end)
		end
	end

	local animationState = { records = { Hatch = {}, Popups = {}, SuperCharge = {} } }

	local function hideInstance(category, instance)
		local records = animationState.records[category]
		if records[instance] == nil then
			if instance:IsA("GuiObject") then
				records[instance] = { property = "Visible", value = instance.Visible }
			elseif instance:IsA("LayerCollector") then
				records[instance] = { property = "Enabled", value = instance.Enabled }
			elseif instance:IsA("BasePart") then
				records[instance] = { property = "Transparency", value = instance.Transparency }
			else
				return
			end
			if records[instance].value == true or records[instance].property == "Transparency" then
				FarmState.Stats.Skipped = FarmState.Stats.Skipped + 1
				FarmState.Stats.LastSkipped = category
			end
		end
		local record = records[instance]
		if record.property == "Transparency" then
			instance.Transparency = 1
		else
			instance[record.property] = false
		end
	end

	local function restoreCategory(category)
		local records = animationState.records[category]
		for instance, record in pairs(records) do
			pcall(function()
				if instance.Parent then
					instance[record.property] = record.value
				end
			end)
			records[instance] = nil
		end
	end

	local function categoryTargets(category)
		local targets = {}
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		local effects = playerGui and playerGui:FindFirstChild("CannonFX")
		if category == "Hatch" then
			local reveal = effects and effects:FindFirstChild("HatchReveal")
			if reveal then
				table.insert(targets, reveal)
			end
			local camera = Workspace.CurrentCamera
			for _, egg in ipairs(GameData.Eggs) do
				local model = camera and camera:FindFirstChild(egg.model)
				if model then
					for _, descendant in ipairs(model:GetDescendants()) do
						if descendant:IsA("BasePart") then
							table.insert(targets, descendant)
						end
					end
				end
			end
		elseif category == "Popups" and effects then
			for _, name in ipairs({ "GameplayPopup", "ShotCashTotal", "CanAffordBanner" }) do
				local target = effects:FindFirstChild(name)
				if target then
					table.insert(targets, target)
				end
			end
		elseif category == "SuperCharge" and effects then
			local target = effects:FindFirstChild("SuperChargeScreen")
			if target then
				table.insert(targets, target)
			end
		end
		return targets
	end

	local function animationStep()
		for category, records in pairs(animationState.records) do
			if FarmState.AnimSkip[category] then
				for _, target in ipairs(categoryTargets(category)) do
					pcall(hideInstance, category, target)
				end
			elseif next(records) ~= nil then
				restoreCategory(category)
			end
		end
	end

	onCleanup(function()
		for category in pairs(animationState.records) do
			restoreCategory(category)
		end
	end)

	local statistics = {
		dirty = true,
		folder = nil,
		statConnections = {},
		leaderParagraph = nil,
		attributeParagraph = nil,
	}

	local function markDirty()
		statistics.dirty = true
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value then
			return "nan"
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local sign = value < 0 and "-" or ""
		local absolute = math.abs(value)
		local whole = math.floor(absolute)
		local fraction = absolute - whole
		local text = tostring(whole)
		local reversed = string.reverse(text)
		reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
		text = string.reverse(reversed)
		text = string.gsub(text, "^,", "")
		if fraction > 0 then
			local fractionText = string.format("%.3f", fraction)
			fractionText = string.sub(fractionText, 2)
			fractionText = string.gsub(fractionText, "0+$", "")
			fractionText = string.gsub(fractionText, "%.$", "")
			text = text .. fractionText
		end
		return sign .. text
	end

	local function formatValue(value)
		local valueType = typeof(value)
		if valueType == "number" then
			return formatNumber(value)
		elseif valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return valueType
	end

	local function bindLeaderstats()
		for _, connection in ipairs(statistics.statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(statistics.statConnections)
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		statistics.folder = folder
		if not folder then
			return
		end
		local function bindStat(stat)
			if stat:IsA("ValueBase") then
				table.insert(statistics.statConnections, stat.Changed:Connect(markDirty))
			end
		end
		for _, stat in ipairs(folder:GetChildren()) do
			bindStat(stat)
		end
		table.insert(statistics.statConnections, folder.ChildAdded:Connect(function(child)
			bindStat(child)
			markDirty()
		end))
		table.insert(statistics.statConnections, folder.ChildRemoved:Connect(markDirty))
	end

	onCleanup(function()
		for _, connection in ipairs(statistics.statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(statistics.statConnections)
	end)

	local function statisticsStep()
		if LocalPlayer:FindFirstChild("leaderstats") ~= statistics.folder then
			bindLeaderstats()
			markDirty()
		end
		if not statistics.dirty then
			return
		end
		statistics.dirty = false
		local leaderLines = {}
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		if folder then
			for _, stat in ipairs(folder:GetChildren()) do
				if stat:IsA("ValueBase") then
					table.insert(leaderLines, { stat.Name, formatValue(stat.Value) })
				end
			end
		end
		table.sort(leaderLines, function(first, second)
			return first[1] < second[1]
		end)
		local attributeLines = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeLines, { name, formatValue(value) })
		end
		table.sort(attributeLines, function(first, second)
			return first[1] < second[1]
		end)
		local function render(lines)
			if #lines == 0 then
				return "No data"
			end
			local rendered = {}
			for _, line in ipairs(lines) do
				table.insert(rendered, line[1] .. ": " .. line[2])
			end
			return table.concat(rendered, "\n")
		end
		if statistics.leaderParagraph then
			statistics.leaderParagraph:SetContent(render(leaderLines))
		end
		if statistics.attributeParagraph then
			statistics.attributeParagraph:SetContent(render(attributeLines))
		end
	end

	local panels = { farm = nil, goal = nil, animation = nil }

	local function farmStatusText()
		local active = {}
		for flagName in pairs(MasterChain) do
			if isOn(flagName) then
				table.insert(active, flagName)
			end
		end
		table.sort(active)
		local activeText = #active > 0 and table.concat(active, ", ") or "None"
		return "Action: " .. FarmState.CurrentAction
			.. "\nQueue: " .. #sequencerQueue
			.. "\nLast job: " .. FarmState.Stats.LastJob
			.. "\nStation: " .. tostring(attribute("Station") or "None")
			.. "\nPowder: " .. formatNumber(numberAttribute("Powder"))
			.. "\nShots: " .. FarmState.Stats.Shots
			.. "\nForge upgrades: " .. FarmState.Stats.ForgeUpgrades
			.. "\nBalls bought: " .. FarmState.Stats.BallsBought
			.. "\nHatches: " .. FarmState.Stats.Hatches
			.. "\nActive: " .. activeText
	end

	local function goalText()
		local lines = {}
		local currentCash = numberAttribute("Cash")
		local plot = getPlot()
		local level = plot and (tonumber(plot:GetAttribute("ForgeLevel")) or 0) or 0
		local price = GameData.ForgePrices[level + 1]
		if price then
			local unlocked = GameData.forgeUnlocked(level + 1, math.max(1, numberAttribute("WorldUnlocked")))
			table.insert(lines, "Forge level " .. (level + 1) .. ": " .. formatNumber(currentCash) .. " / " .. formatNumber(price)
				.. " (remaining " .. formatNumber(math.max(0, price - currentCash)) .. ")" .. (unlocked and "" or " - needs next world"))
		else
			table.insert(lines, "Forge: maxed")
		end
		local nextBall = nil
		local multiplier = currentBallMultiplier()
		for _, ball in ipairs(GameData.Balls) do
			if ball.mult > multiplier and (not nextBall or ball.price < nextBall.price) and not ownedBall(ball.id) then
				nextBall = ball
			end
		end
		if nextBall then
			table.insert(lines, nextBall.name .. ": " .. formatNumber(currentCash) .. " / " .. formatNumber(nextBall.price)
				.. " (remaining " .. formatNumber(math.max(0, nextBall.price - currentCash)) .. ")")
		end
		local nextEgg = nil
		for _, egg in ipairs(GameData.Eggs) do
			if egg.price and not egg.robux and egg.price > currentCash and (not nextEgg or egg.price < nextEgg.price) then
				nextEgg = egg
			end
		end
		if nextEgg then
			table.insert(lines, nextEgg.name .. ": " .. formatNumber(currentCash) .. " / " .. formatNumber(nextEgg.price)
				.. " (remaining " .. formatNumber(nextEgg.price - currentCash) .. ")")
		end
		local data = decodeJson("CannonCraft")
		if data.skin and data.cost then
			table.insert(lines, "Craft " .. tostring(data.skin) .. ": applied " .. formatNumber(tonumber(data.applied) or 0)
				.. " / " .. formatNumber(tonumber(data.cost) or 0) .. ", scrap " .. formatNumber(tonumber(data.balance) or 0))
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function animationText()
		local active = {}
		for category, state in pairs(FarmState.AnimSkip) do
			if state then
				table.insert(active, category)
			end
		end
		table.sort(active)
		return "Active skips: " .. (#active > 0 and table.concat(active, ", ") or "None")
			.. "\nSequences hidden: " .. FarmState.Stats.Skipped
			.. "\nLast category: " .. FarmState.Stats.LastSkipped
	end

	local function panelStep()
		if panels.farm then
			panels.farm:SetContent(farmStatusText())
		end
		if panels.goal then
			panels.goal:SetContent(goalText())
		end
		if panels.animation then
			panels.animation:SetContent(animationText())
		end
	end

	local function stopAllLoops()
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
	end

	local function startCoreLoops()
		setLoop("StatisticsRefresh", nil, function()
			return 0.75
		end, statisticsStep)
		setLoop("PanelRefresh", nil, function()
			return 0.6
		end, panelStep)
		setLoop("FarmOrchestrator", nil, function()
			return 0.3
		end, orchestratorStep)
		setLoop("ActionSequencer", nil, function()
			return 0.1
		end, sequencerStep)
		setLoop("AnimationSkip", nil, function()
			return 0.2
		end, animationStep)
		startRemoteLoops()
	end

	local function stopAllAutomation()
		for _, object in ipairs(toggleObjects) do
			pcall(object.Set, false)
		end
		for flagName in pairs(FarmState.Flags) do
			FarmState.Flags[flagName] = false
		end
		table.clear(sequencerQueue)
		if sequencerState.current then
			sequencerState.current.cancelled = true
		end
		stopAllLoops()
		startCoreLoops()
		notify("Automation", "All automation stopped")
	end

	local teleportTargetNames = { "Scoop Spot", "Forge Spot", "Cannon", "Craft Pad", "Ball Hub", "World Portal" }

	local function teleportTargetPosition(name)
		local plot = getPlot()
		local grass = Workspace:FindFirstChild("GrassDistrict")
		local instance = nil
		if name == "Scoop Spot" then
			instance = plot and plot:FindFirstChild("ScoopSpot")
		elseif name == "Forge Spot" then
			instance = plot and plot:FindFirstChild("ForgeSpot")
		elseif name == "Cannon" then
			instance = resolve(plot, "CannonAnchor")
		elseif name == "Craft Pad" then
			instance = resolve(plot, "CannonWorkshop", "CraftPad")
		elseif name == "Ball Hub" then
			local balls = resolve(grass, "Hub", "Balls")
			local first = balls and balls:GetChildren()[1]
			instance = first and first:FindFirstChild("BallAnchor")
		elseif name == "World Portal" then
			instance = resolve(grass, "Scenery", "World2Portal", "PortalPromptAnchor")
		end
		local position = positionOf(instance)
		if not position then
			return nil
		end
		return standingTarget(position)
	end

	local function setupRemoteListener()
		task.spawn(function()
			local shot = nil
			local deadline = os.clock() + 30
			while not shot and os.clock() < deadline and not unloaded do
				shot = getRemote(GameData.Paths.ShotRemote)
				if not shot then
					task.wait(1)
				end
			end
			if shot and not unloaded then
				track(shot.OnClientEvent:Connect(function(action, ...)
					serverEvents[tostring(action)] = { time = os.clock(), args = { ... } }
				end))
			end
		end)
	end

	local function setupClickDestination()
		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed or not FarmState.Options.ClickDestination then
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
			local ray = nil
			if inputType == Enum.UserInputType.Touch then
				ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
			else
				local location = UserInputService:GetMouseLocation()
				ray = camera:ViewportPointToRay(location.X, location.Y)
			end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local character = LocalPlayer.Character
			params.FilterDescendantsInstances = character and { character } or {}
			local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not result or result.Position.Y < -50 then
				notifyThrottled("nodestination", "Click Destination", "No valid destination", 4)
				return
			end
			local destination = standingTarget(result.Position)
			submitJob({
				owner = "ManualClick",
				priority = ManualPriority,
				target = "click",
				timeout = FarmState.Numbers.MoveTimeout + 20,
				run = function(job)
					return moveTo(destination, { job = job })
				end,
			})
		end))
	end

	local function setupAntiAfk()
		local serviceOk, virtualUser = pcall(function()
			return game:GetService("VirtualUser")
		end)
		if not serviceOk or not virtualUser then
			return
		end
		track(LocalPlayer.Idled:Connect(function()
			if FarmState.Flags.AntiAfk == true then
				pcall(function()
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end
		end))
	end

	local function addTab(name, description)
		local tab = gui:CreateTab({ Name = name, Description = description })
		table.insert(Handle.Tabs, tab)
		if not Handle.Tab then
			Handle.Tab = tab
		end
		return tab
	end

	local function addToggle(tab, name, description, flagName, defaultValue)
		local object = tab:CreateToggle({
			Name = name,
			Description = description,
			Flag = FlagPrefix .. flagName,
			CurrentValue = defaultValue or false,
			Callback = function(state)
				FarmState.Flags[flagName] = state == true
			end,
		})
		table.insert(toggleObjects, object)
		return object
	end

	local function addOptionToggle(tab, name, description, optionName, defaultValue)
		local object = tab:CreateToggle({
			Name = name,
			Description = description,
			Flag = FlagPrefix .. optionName,
			CurrentValue = defaultValue,
			Callback = function(state)
				FarmState.Options[optionName] = state == true
			end,
		})
		table.insert(toggleObjects, object)
		return object
	end

	local function addSlider(tab, name, description, key, range, increment, default, suffix)
		return tab:CreateSlider({
			Name = name,
			Description = description,
			Range = range,
			Increment = increment,
			CurrentValue = default,
			Suffix = suffix or "",
			Flag = FlagPrefix .. key,
			Callback = function(value)
				FarmState.Numbers[key] = value
			end,
		})
	end

	local function addDropdown(tab, name, description, key, options, default)
		return tab:CreateDropdown({
			Name = name,
			Description = description,
			Options = options,
			CurrentOption = default,
			MultipleOptions = false,
			Flag = FlagPrefix .. key,
			Callback = function(option)
				if type(option) == "table" then
					option = option[1]
				end
				FarmState.Selections[key] = option
			end,
		})
	end

	local function addParagraph(tab, title, content)
		local _, _, _, controller = tab:CreateParagraph({ Title = title, Content = content })
		return controller
	end

	local function eggOptions()
		local options = { "Best Affordable" }
		for _, egg in ipairs(GameData.Eggs) do
			if egg.price and not egg.robux then
				table.insert(options, egg.id)
			end
		end
		return options
	end

	local function buildStatisticsTab()
		local tab = addTab("Statistics", "Live leaderstats and player attributes")
		tab:CreateSection({ Name = "Live", Description = "Read only" })
		statistics.leaderParagraph = addParagraph(tab, "Leaderstats", "No data")
		statistics.attributeParagraph = addParagraph(tab, "Player Attributes", "No data")
	end

	local function buildFarmTab()
		local tab = addTab("Auto Farm", "Scoop, train and fire the cannon")
		tab:CreateSection({ Name = "Master", Description = "Follows the full progression chain" })
		addToggle(tab, "Auto Progress", "Enables every verified automation in the game order. Individual toggles still work independently", "AutoProgress", false)
		tab:CreateSection({ Name = "Cycle", Description = "Scoop, train, fire, craft" })
		addToggle(tab, "Auto Scoop", "Stands on your ScoopSpot to gather gunpowder. Verified from Rules and the spy log", "AutoScoop", false)
		addToggle(tab, "Auto Train", "Stands on your ForgeSpot to raise Scoop Size. Verified from Rules and the spy log", "AutoTrain", false)
		addToggle(tab, "Auto Fire", "Triggers the Fire prompt on your cannon when you hold enough gunpowder", "AutoFire", false)
		addToggle(tab, "Auto Craft Cannon", "Applies scrap at your CraftPad when you have scrap. Uses the game prompt, not a raw remote", "AutoCraft", false)
		addSlider(tab, "Scoop Seconds", "How long each scoop visit lasts", "ScoopSeconds", { 5, 120 }, 1, 20, "s")
		addSlider(tab, "Train Seconds", "How long each training visit lasts", "TrainSeconds", { 5, 120 }, 1, 20, "s")
		addSlider(tab, "Minimum Powder To Fire", "Auto Fire waits until you hold at least this much gunpowder", "MinPowder", { 1, 1000 }, 1, 1, "")
		tab:CreateSection({ Name = "Status", Description = "Live" })
		panels.farm = addParagraph(tab, "Farm Status", "No data")
		tab:CreateButton({
			Name = "Fire Now",
			Description = "Submits one manual fire job to the sequencer",
			Interact = "Fire",
			Callback = function()
				local fireAction = ChainActions[1]
				submitJob({
					owner = "FireNow",
					priority = ManualPriority,
					target = "fire",
					timeout = 70,
					run = function(job)
						if not fireAction.canRun() then
							notifyThrottled("firenow", "Fire", "Nothing to fire or the cannon is busy", 4)
							return false
						end
						return fireAction.run(job)
					end,
				})
			end,
		})
	end

	local function buildShopTab()
		local tab = addTab("Shop and Eggs", "Forge, balls, pets and index")
		tab:CreateSection({ Name = "Upgrades", Description = "Cash spending" })
		addToggle(tab, "Auto Upgrade Forge", "Buys the next forge level when affordable and unlocked. Remote UpgradeForge verified in the client script", "AutoUpgradeForge", false)
		addToggle(tab, "Auto Buy Ball", "Buys the best affordable unowned cannonball through its shop prompt", "AutoBuyBall", false)
		addSlider(tab, "Forge Upgrade Interval", "Seconds between forge upgrade checks. The remote minimum interval still applies", "ForgeInterval", { 0.5, 10 }, 0.5, 1, "s")
		tab:CreateSection({ Name = "Pets", Description = "Equip, evolve, index" })
		addToggle(tab, "Auto Equip Best", "Fires EquipBest when free pet slots exist. Verified in PetInventory and the spy log", "AutoEquipBest", false)
		addToggle(tab, "Auto Evolve Pets", "Fires EvolveAllPets when five matching pets exist. Verified in PetInventory and the spy log", "AutoEvolve", false)
		addToggle(tab, "Auto Claim Index", "Fires ClaimIndex when unclaimed index entries exist. Verified in PetIndex and the spy log", "AutoClaimIndex", false)
	end

	local function buildProgressTab()
		local tab = addTab("Progress", "Next goals and chain order")
		tab:CreateSection({ Name = "Goals", Description = "Computed from game formulas" })
		panels.goal = addParagraph(tab, "Next Goal", "No data")
		local order = {}
		for _, entry in ipairs(GameData.Chain) do
			if type(entry) == "table" then
				table.insert(order, table.concat(entry, " / "))
			else
				table.insert(order, entry)
			end
		end
		addParagraph(tab, "Chain Order", table.concat(order, " > "))
	end

	local function buildAnimationsTab()
		local tab = addTab("Animations", "Hide visual sequences")
		tab:CreateSection({ Name = "Skips", Description = "Hide Visuals method only" })
		local function addSkip(name, description, category)
			local object = tab:CreateToggle({
				Name = name,
				Description = description,
				Flag = FlagPrefix .. "Skip" .. category,
				CurrentValue = false,
				Callback = function(state)
					FarmState.AnimSkip[category] = state == true
				end,
			})
			table.insert(toggleObjects, object)
			return object
		end
		local skipObjects = {
			addSkip("Skip Hatch Animation", "Hides CannonFX.HatchReveal and the egg model on the camera. FinishHatch is still sent after Rules.HatchAnimationSeconds because the server timer is unknown", "Hatch"),
			addSkip("Hide Reward Popups", "Hides CannonFX GameplayPopup, ShotCashTotal and CanAffordBanner. Found in the spy log paths. Visual only", "Popups"),
			addSkip("Hide Super Charge Screen", "Hides CannonFX.SuperChargeScreen. Found in the spy log paths. The shot itself is server timed and is not skipped", "SuperCharge"),
		}
		panels.animation = addParagraph(tab, "Animation Status", "No data")
		tab:CreateButton({
			Name = "Restore Animations",
			Description = "Turns every skip off and restores the original GUI values",
			Interact = "Restore",
			Callback = function()
				for _, object in ipairs(skipObjects) do
					pcall(object.Set, false)
				end
				for category in pairs(FarmState.AnimSkip) do
					FarmState.AnimSkip[category] = false
				end
			end,
		})
	end

	local function buildTeleportTab()
		local tab = addTab("Teleport", "Movement and destinations")
		tab:CreateSection({ Name = "Movement", Description = "Used by every automation" })
		addDropdown(tab, "Movement Method", "Click To Move walks, Teleport is instant, Tween glides at your current speed", "MovementMethod", { "Click To Move", "Teleport", "Tween" }, "Click To Move")
		addOptionToggle(tab, "Click Destination", "When ON, the next click or tap sets a destination. OFF keeps normal game clicks", "ClickDestination", false)
		addOptionToggle(tab, "Show Destination Marker", "Shows a small marker at the current destination", "ShowMarker", true)
		addOptionToggle(tab, "Use Pathfinding", "Click To Move follows pathfinding waypoints", "UsePathfinding", false)
		addSlider(tab, "Tween Speed Multiplier", "Multiplies your current walk speed for Tween moves", "TweenSpeedMultiplier", { 0.25, 4 }, 0.05, 1, "x")
		addSlider(tab, "Arrival Distance", "How close counts as arrived for Click To Move", "ArrivalDistance", { 1, 20 }, 0.5, 4, " studs")
		addSlider(tab, "Move Timeout", "Seconds before a walking move gives up", "MoveTimeout", { 3, 60 }, 1, 15, "s")
		tab:CreateSection({ Name = "Targets", Description = "Verified locations" })
		addDropdown(tab, "Teleport Target", "Destination for Move To Selected", "TeleportTarget", teleportTargetNames, "Scoop Spot")
		tab:CreateButton({
			Name = "Move To Selected",
			Description = "Submits a manual movement job to the selected target",
			Interact = "Move",
			Callback = function()
				local name = FarmState.Selections.TeleportTarget
				local destination = teleportTargetPosition(name)
				if not destination then
					notifyThrottled("notarget", "Teleport", "Target not found: " .. tostring(name), 4)
					return
				end
				submitJob({
					owner = "MoveToSelected",
					priority = ManualPriority,
					target = name,
					timeout = FarmState.Numbers.MoveTimeout + 20,
					run = function(job)
						return moveTo(destination, { job = job })
					end,
				})
			end,
		})
		tab:CreateButton({
			Name = "Cancel Movement",
			Description = "Cancels the manual click job and the current manual movement only",
			Interact = "Cancel",
			Callback = function()
				removeJobsByOwner("ManualClick")
				removeJobsByOwner("MoveToSelected")
				cancelTween()
				hideMarker()
			end,
		})
	end

	local function buildExperimentalTab()
		local tab = addTab("Experimental", "Partially verified features, may be rejected by the server")
		tab:CreateSection({ Name = "Hatching", Description = "Warning: HatchEgg is known only from the spy log" })
		addToggle(tab, "Auto Hatch", "Warning: arguments come from the spy log only. The server may require an egg stand. Pauses after three unconfirmed hatches", "AutoHatch", false)
		addDropdown(tab, "Egg To Hatch", "Best Affordable picks the most expensive cash egg you can pay for", "Egg", eggOptions(), "Best Affordable")
		addDropdown(tab, "Minimum Rarity", "Only eggs whose best pet rarity is at least this high are hatched", "MinimumRarity", GameData.RarityOrder, "Common")
		addSlider(tab, "Hatch Delay", "Seconds between hatch checks. The remote minimum interval still applies", "HatchDelay", { 1, 10 }, 0.5, 1, "s")
		tab:CreateSection({ Name = "Rewards", Description = "Warning: claim conditions are partly inferred" })
		addToggle(tab, "Auto Claim Daily", "Warning: ClaimDaily was seen only for day 1 in the spy log. Pauses after three unconfirmed claims", "AutoDaily", false)
		addToggle(tab, "Auto Santa Helper", "Fires HelperBuy when you hold the Gingerbread hire cost during the event. Verified in SantaHelper and the spy log", "AutoHelper", false)
		tab:CreateButton({
			Name = "Travel To Next World",
			Description = "Unverified: the world travel remote is not in the provided files or the spy log",
			Interact = "Travel",
			Callback = function()
				gateFire("WorldTravel")
			end,
		})
	end

	local function buildUtilsTab()
		local tab = addTab("Utils", "Utilities")
		tab:CreateSection({ Name = "Safety", Description = "Control the framework" })
		addToggle(tab, "Anti AFK", "Prevents the idle kick using VirtualUser when the executor supports it", "AntiAfk", false)
		tab:CreateButton({
			Name = "Stop All Automation",
			Description = "Turns every automation off, clears queued jobs and flags",
			Interact = "Stop",
			Callback = stopAllAutomation,
		})
		tab:CreateButton({
			Name = "Unload Framework",
			Description = "Removes every connection, marker and restores changed GUI values",
			Interact = "Unload",
			Callback = function()
				gui:ConfirmationAction({
					Title = "Unload Framework",
					Message = "Stop everything and unload this framework?",
					ConfirmText = "Unload",
					CancelText = "Cancel",
					OnConfirm = function()
						Handle.Unload()
					end,
				})
			end,
		})
	end

	local function healthCheck()
		local seenPaths = {}
		local found = 0
		local total = 0
		local missing = {}
		for key, schema in pairs(RemoteSchema) do
			if not seenPaths[schema.path] then
				seenPaths[schema.path] = true
				total = total + 1
				if getRemote(schema.path) then
					found = found + 1
				else
					table.insert(missing, key)
				end
			end
		end
		table.sort(missing)
		local names = {}
		for index = 1, math.min(3, #missing) do
			table.insert(names, missing[index])
		end
		notify("Startup Check", "Remotes found: " .. found .. " of " .. total .. (#names > 0 and (". Missing: " .. table.concat(names, ", ")) or ""), 5)
	end

	local function setup()
		buildStatisticsTab()
		buildFarmTab()
		buildShopTab()
		buildProgressTab()
		buildAnimationsTab()
		buildTeleportTab()
		buildExperimentalTab()
		buildUtilsTab()
		setupRemoteListener()
		setupClickDestination()
		setupAntiAfk()
		startCoreLoops()
		task.spawn(function()
			task.wait(2)
			if not unloaded then
				healthCheck()
			end
		end)
	end

	local setupOk, setupError = pcall(setup)
	if not gameDataOk then
		notify("GameData Error", tostring(gameDataError), 6)
	end
	if not setupOk then
		notify("Setup Error", tostring(setupError), 6)
	end

	return Handle
end

return Framework