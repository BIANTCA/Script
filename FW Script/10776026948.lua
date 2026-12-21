local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local LocalPlayer = Players.LocalPlayer

	local ActionDelay = 1
	local PostMoveDelay = 1
	local FlagPrefix = "SH_"
	local GuardKey = "SmashHammerFramework"
	local PriorityChain = 1
	local PriorityManual = 2

	local Handle = {Tabs = {}, Tab = nil}
	local connections = {}
	local cleanups = {}
	local generation = {}
	local unloaded = false
	local genv = nil

	local function onCleanup(restore)
		table.insert(cleanups, restore)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	Handle.Unload = function()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for index = #cleanups, 1, -1 do
			pcall(cleanups[index])
		end
		cleanups = {}
		for _, connection in ipairs(connections) do
			pcall(function() connection:Disconnect() end)
		end
		connections = {}
		if genv and genv[GuardKey] == Handle.Unload then
			genv[GuardKey] = nil
		end
	end

	pcall(function()
		if typeof(getgenv) == "function" then
			genv = getgenv()
		end
	end)
	if not genv then
		genv = _G
	end
	if type(genv[GuardKey]) == "function" then
		pcall(genv[GuardKey])
	end
	genv[GuardKey] = Handle.Unload

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				local active = true
				if isActive then
					local okActive, result = pcall(isActive)
					active = okActive and result
				end
				if active then
					pcall(fn)
				end
				local waitTime = 0.25
				if intervalFn then
					local okInterval, value = pcall(intervalFn)
					if okInterval and type(value) == "number" then
						waitTime = value
					end
				end
				task.wait(math.max(waitTime, 0.03))
			end
		end)
	end

	local function resolve(root, ...)
		local node = root
		for _, childName in ipairs({...}) do
			if not node then
				return nil
			end
			node = node:FindFirstChild(childName)
		end
		return node
	end

	local function getCharacter()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			return char, humanoid, root
		end
		return nil
	end

	local Notifier = Gui or Window
	local notifiedKeys = {}

	local function notify(title, content, duration)
		pcall(function()
			Notifier:Notify({Title = title, Content = content, Duration = duration or 3})
		end)
	end

	local function notifyOnce(key, title, content)
		if notifiedKeys[key] then
			return
		end
		notifiedKeys[key] = true
		notify(title, content)
	end

	local function formatThousands(value)
		if value ~= value then
			return "nan"
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local text = string.format("%.2f", value)
		text = text:gsub("%.?0+$", "")
		local sign, integer, fraction = text:match("^(-?)(%d+)(%.?%d*)$")
		if not integer then
			return text
		end
		integer = integer:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return sign .. integer .. fraction
	end

	local function formatValue(value)
		local kind = typeof(value)
		if kind == "number" then
			return formatThousands(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		if kind == "Instance" then
			return value.ClassName
		end
		return kind
	end

	local FarmState = {
		flags = {ShowMarker = true, ReturnOrigin = true},
		chainFlags = {},
		selections = {
			MovementMethod = "Click To Move",
			TrainTarget = "Best Available",
			TeleportTarget = "Smash Tape",
			MinRarity = "Common",
			Egg = nil,
			HatchCount = 1,
			WorldTravel = 1
		},
		numbers = {
			SmashInterval = 20,
			SwingDelay = 0.35,
			HatchDelay = 1.5,
			RebirthMargin = 0,
			TweenSpeed = 1,
			ArrivalDistance = 4,
			MoveTimeout = 20,
			WalkSpeedValue = 33
		},
		AnimSkip = {Hatch = false, Popup = false, Shake = false, OthersFX = false},
		status = {},
		currentAction = "Idle"
	}

	local ChainMembers = {"AutoRepBoost", "AutoRebirth", "AutoBuyHammer", "AutoSmash", "AutoClaim", "AutoEquipPets", "AutoEquipAura", "AutoTrain"}

	local PlayerState = {}
	local lastFired = {}
	local missingNotified = {}
	local remoteCache = {}
	local automationToggles = {}
	local animationToggles = {}
	local pendingRepBoosts = {}
	local benchCache = {}
	local benchDirty = true
	local lastBenchScan = 0
	local benchBlacklist = {}
	local queue = {}
	local running = nil
	local sequencer = {busy = false, origin = nil, parked = false, idleSince = os.clock()}
	local smashState = {lastFinished = -100, lastFire = -100}
	local equipState = {petSignature = -1}
	local animState = {
		applied = {Popup = false, Shake = false, OthersFX = false},
		originals = {},
		skipped = 0,
		last = "None",
		queue = {},
		taps = setmetatable({}, {__mode = "k"}),
		lastTap = 0
	}
	local movement = {tween = nil, marker = nil}
	local clickState = {lastNotify = 0}
	local characterOriginals = setmetatable({}, {__mode = "k"})
	local statsState = {dirty = true, connections = {}, folder = nil}
	local paragraphs = {}
	local DirectActions = {}
	local ActionList = {}
	local dataControllerCache = nil

	local GameData = {}

	local function station(id, name, multiplier, rebirths, world)
		return {Id = id, Name = name, Multiplier = multiplier, Rebirths = rebirths, World = world}
	end

	local function pet(name, bonus, rarity, world)
		return {Name = name, Bonus = bonus, Rarity = rarity, World = world}
	end

	local function egg(id, name, world, currency, price, pets, extra)
		local entry = {Id = id, Name = name, World = world, Currency = currency, Price = price, Pets = pets}
		if extra then
			for key, value in pairs(extra) do
				entry[key] = value
			end
		end
		return entry
	end

	local function aura(id, name, style, bonus, price, world, extra)
		local entry = {Id = id, Name = name, Style = style, Bonus = bonus, Price = price, World = world}
		if extra then
			for key, value in pairs(extra) do
				entry[key] = value
			end
		end
		return entry
	end

	local function fillGameData()
		GameData.Training = {
			BasePower = 1,
			Cooldown = 0.3,
			BenchRepTime = 0.6,
			Stations = {
				station(1, "Zone 1", 1, 0),
				station(2, "Zone 2", 2, 1),
				station(3, "Zone 3", 4, 3),
				station(10, "Zone 4", 6, 5),
				station(4, "Zone 5", 10, 8),
				station(5, "Zone 6", 16, 11),
				station(9, "Zone 7", 25, 14),
				{Id = 6, Name = "VIP Dojo", Elite = 5, Gamepass = "EliteStation1"},
				{Id = 7, Name = "VIP Gold Vault", Elite = 10, Gamepass = "EliteStation2"},
				{Id = 8, Name = "VIP Olympus", Elite = 20, Gamepass = "EliteStation3"},
				station(11, "Gingerbread Yard", 150, 15, 2),
				station(12, "Gumball Gym", 250, 17, 2),
				station(13, "Cookie Bakery", 400, 21, 2),
				station(14, "Donut Shop", 680, 24, 2),
				station(15, "Chocolate Factory", 1100, 28, 2),
				station(16, "Ice Cream Parlour", 1700, 32, 2),
				station(17, "Gummy Bear Arena", 2800, 38, 2),
				station(21, "Horse Corral", 18000, 39, 3),
				station(22, "Blacksmith Yard", 28000, 42, 3),
				station(23, "Saloon Gym", 45000, 45, 3),
				station(24, "Railroad Depot", 75000, 48, 3),
				station(25, "Gold Mine", 120000, 52, 3),
				station(26, "Sheriff's Jailhouse", 200000, 56, 3),
				station(27, "Rodeo Arena", 320000, 62, 3),
				station(31, "Fern Nursery", 2000000, 65, 4),
				station(32, "Raptor Pen", 3400000, 69, 4),
				station(33, "Tar Pit Gym", 5800000, 73, 4),
				station(34, "Fossil Dig", 9800000, 77, 4),
				station(35, "Amber Mine", 16700000, 81, 4),
				station(36, "Stego Stables", 28000000, 86, 4),
				station(37, "Volcano Forge", 48000000, 91, 4),
				station(38, "Ancient Temple", 82000000, 96, 4),
				station(39, "Meteor Crash", 140000000, 100, 4)
			},
			ById = {},
			RepBoost = {
				Show = 10,
				Pause = 5,
				Choices = {
					{Mult = 1.5, Weight = 20},
					{Mult = 2, Weight = 20},
					{Mult = 3, Weight = 16},
					{Mult = 5, Weight = 13},
					{Mult = 10, Weight = 11},
					{Mult = 25, Weight = 10},
					{Mult = 100, Weight = 10, Paid = "RepBoost100"}
				}
			}
		}
		for _, row in ipairs(GameData.Training.Stations) do
			GameData.Training.ById[row.Id] = row
		end

		GameData.Level = {Base = 0.0215, Exponent = 3.55, Growth = 1.015, PowerPerLevel = 0.1}

		GameData.Rebirth = {
			FirstLevels = {10, 25, 50, 100},
			FirstJump = 30,
			JumpStep = 5,
			JumpCap = 90,
			World4Jump = {From = 66, Jump = 70},
			World1Boost = {From = 3, To = 15, Extra = 0.075},
			WorldUnlocks = {[2] = 0, [3] = 0, [4] = 0},
			RewardWorldAt = {[2] = 15, [3] = 39, [4] = 65},
			Milestones = {},
			World4Live = true,
			WinsPerRebirth = 0.75,
			KeepsOnRebirth = "Wins, hammers and pets",
			ResetsOnRebirth = "Power and Level"
		}

		GameData.Smash = {
			Cooldown = 3,
			ImpactDelay = 0.47,
			LaneLength = 3200,
			ZoneLen = 400,
			ZonePower = {1000, 20000, 300000, 3000000, 20000000, 250000000, 2500000000, 15000000000},
			Worlds = {
				{LogA = 0, LogB = 1, WinsScale = 5, WinsExtra = 0.2239, WinsP0 = 1000},
				{LogA = 8.39, LogB = 1.537, WinsScale = 1195700, WinsExtra = 0.8725, WinsP0 = 224},
				{LogA = 23.39, LogB = 1.537, WinsScale = 8.6932e17, WinsExtra = 0.8626, WinsP0 = 224},
				{LogA = 37.4088, LogB = 1.86373, WinsScale = 3.7063e29, WinsExtra = 0.8626, WinsP0 = 224, Zones = 12}
			},
			Tiers = {
				{Min = 0, Name = "Tiny Tap"},
				{Min = 60, Name = "Solid Hit"},
				{Min = 200, Name = "Big Crack"},
				{Min = 400, Name = "Ground Breaker"},
				{Min = 1200, Name = "EARTH SHATTER"},
				{Min = 2000, Name = "CATACLYSM"},
				{Min = 2800, Name = "WORLD ENDER"}
			},
			WinsExponent = 1 / 3,
			EarlyBoost = {Extra = 34, From = 30, Full = 65, Until = 300},
			Rare = {
				{Name = "SHOCKWAVE", Chance = 100, Wins = 3, BonusZones = 1, Pre = 6, SlowMo = 0.3, SlowBack = 1, Extra = 2.2, RollEnd = 1.6, Holds = {}},
				{Name = "SKYREND", Chance = 1000, Wins = 5, BonusZones = 2, Pre = 10.2, RollEnd = 3.8, Holds = {2.15}},
				{Name = "MAGMAQUAKE", Chance = 1500, Wins = 7, BonusZones = 3, Pre = 14.4, RollEnd = 3.2, Holds = {1.35, 2.4}},
				{Name = "SUPERNOVA", Chance = 2500, Wins = 10, BonusZones = 4, Pre = 13.8, SlowMo = 0.3, SlowBack = 1, Extra = 2.2, RollEnd = 4.8, Holds = {1.55, 2.8, 3.75}}
			},
			RollSlow = 2,
			FakeHold = 0.5,
			Pity = {
				{Key = "PitySmashes", After = 50, Mult = 5, Rares = {[3] = true, [4] = true}},
				{Key = "PitySkyrend", After = 25, Mult = 3.5, Rares = {[2] = true}}
			},
			ExplodeDistance = 2400,
			ExplodeZones = 3,
			ExplodeAllReach = 10.5
		}

		GameData.Economy = {
			VIPMultiplier = 1.2,
			PassMultiplier = 2,
			BoostMultiplier = 2,
			LuckMultiplier = 2,
			JoinLuck = {{Until = 5, Multiplier = 5}, {Until = 15, Multiplier = 3.5}, {Until = 75, Multiplier = 2}},
			DailyCooldown = 72000,
			DailyStreakWindow = 172800,
			Daily = {
				{Kind = "Wins", Amount = 6, Title = "WINS"},
				{Kind = "PowerBoost", Minutes = 10, Title = "2X POWER 10 MIN"},
				{Kind = "LuckBoost", Minutes = 15, Title = "2X LUCK 15 MIN"},
				{Kind = "WinsBoost", Minutes = 15, Title = "2X WINS 15 MIN"},
				{Kind = "Egg", Egg = "Frost", Title = "FROST EGG"},
				{Kind = "PowerBoost", Minutes = 30, Title = "2X POWER 30 MIN"},
				{Kind = "Pet", Pet = "StarPup", Title = "STAR PUP", Limited = true}
			},
			Friend = {PerFriend = 0.1, Max = 5},
			FreePotion = {Every = 1800, Minutes = 10},
			Group = {GroupId = 150931983, PowerBonus = 0.1, PotionWins = 0.5, PotionMinutes = 10, Cooldown = 86400},
			WorldEggs = {
				[2] = {Starter = "Gummy", Crystal = "Bakery", Frost = "Chocolate"},
				[3] = {Starter = "Cactus", Crystal = "Cowboy", Frost = "Train"},
				[4] = {Starter = "Bone", Crystal = "Amber", Frost = "IceAge"}
			},
			Playtime = {
				{Minutes = 5, Kind = "Wins", Amount = 3},
				{Minutes = 10, Kind = "Egg", Egg = "Starter"},
				{Minutes = 15, Kind = "LuckBoost", Boost = 10},
				{Minutes = 20, Kind = "PowerBoost", Boost = 10},
				{Minutes = 25, Kind = "Egg", Egg = "Crystal"},
				{Minutes = 30, Kind = "WinsBoost", Boost = 15},
				{Minutes = 45, Kind = "Power", Swings = 1500},
				{Minutes = 60, Kind = "Egg", Egg = "Frost"}
			}
		}

		GameData.Hammers = {
			{Id = 1, Name = "Wooden Hammer", Price = 0, Multiplier = 1},
			{Id = 2, Name = "Stone Hammer", Price = 20, Multiplier = 1.5},
			{Id = 3, Name = "Iron Hammer", Price = 120, Multiplier = 4},
			{Id = 4, Name = "Gold Hammer", Price = 900, Multiplier = 11},
			{Id = 5, Name = "Emerald Hammer", Price = 7500, Multiplier = 30},
			{Id = 6, Name = "Ruby Hammer", Price = 70000, Multiplier = 85},
			{Id = 7, Name = "Diamond Hammer", Price = 500000, Multiplier = 240},
			{Id = 8, Name = "Frost Hammer", Price = 4000000, Multiplier = 650},
			{Id = 9, Name = "Magma Hammer", Price = 22000000, Multiplier = 1800},
			{Id = 10, Name = "Futuristic Hammer", Price = 150000000, Multiplier = 5000},
			{Id = 11, Name = "Galactic Hammer", Price = 0, Multiplier = 20000, Relative = 4, Gamepass = "GalacticHammer"},
			{Id = 12, Name = "Shatterfall", Price = 0, Multiplier = 1500, Limited = "Shatterfall", Relative = 12},
			{Id = 13, Name = "Candy Cane Mallet", Price = 900000000, Multiplier = 12500, World = 2, Prev = 10},
			{Id = 14, Name = "Lollipop Smasher", Price = 22000000000, Multiplier = 220000, World = 2},
			{Id = 15, Name = "Gumdrop Hammer", Price = 2000000000000, Multiplier = 4000000, World = 2},
			{Id = 16, Name = "Cupcake Crusher", Price = 2500000000000, Multiplier = 70000000, World = 2},
			{Id = 17, Name = "Donut Destroyer", Price = 35000000000000, Multiplier = 1250000000, World = 2},
			{Id = 18, Name = "Jawbreaker", Price = 2000000000000000, Multiplier = 22000000000, World = 2},
			{Id = 19, Name = "Ice Cream Hammer", Price = 7e16, Multiplier = 400000000000, World = 2},
			{Id = 20, Name = "Gumball Machine", Price = 6e17, Multiplier = 7000000000000, World = 2},
			{Id = 21, Name = "Sour Blast", Price = 9e18, Multiplier = 125000000000000, World = 2},
			{Id = 22, Name = "Royal Candy Scepter", Price = 3.5e20, Multiplier = 2200000000000000, World = 2},
			{Id = 23, Name = "Ranch Dinner Bell", Price = 5e21, Multiplier = 5500000000000000, World = 3, Prev = 22},
			{Id = 24, Name = "Branding Iron Maul", Price = 2.2e22, Multiplier = 1e17, World = 3},
			{Id = 25, Name = "Oil Lantern", Price = 2.5e24, Multiplier = 2e18, World = 3},
			{Id = 26, Name = "Cactus Fruit Maul", Price = 6e24, Multiplier = 3.75e19, World = 3},
			{Id = 27, Name = "Oak Keg", Price = 7.5e25, Multiplier = 7e20, World = 3},
			{Id = 28, Name = "Sheriff's Gavel", Price = 2.5e27, Multiplier = 1.3e22, World = 3},
			{Id = 29, Name = "Dynamite Smasher", Price = 2e29, Multiplier = 2.5e23, World = 3},
			{Id = 30, Name = "Gold Nugget", Price = 9e29, Multiplier = 4.7e24, World = 3},
			{Id = 31, Name = "Bull Skull", Price = 1e32, Multiplier = 8.9e25, World = 3},
			{Id = 32, Name = "Thruster Sledge", Price = 1.5e32, Multiplier = 1.65e27, World = 3}
		}
		local worldFourHammers = {
			{33, "Stone Maul", 1.2e34}, {34, "Big Vertebra", 2e34}, {35, "Amber Mace", 1.5e35},
			{36, "Twin Ammonite", 3.5e36}, {37, "Mammoth Tusk", 7e36}, {38, "Triceratops Horn", 2.5e37},
			{39, "Ankylo Tail Club", 1.2e38}, {40, "Raptor Claw", 2.5e39}, {41, "Double Flytrap", 1.5e40},
			{42, "Dino Egg", 3.5e41}, {43, "Glacier", 5e41}, {44, "Sabertooth Fang", 5e42},
			{45, "Spino Sail", 1.2e44}, {46, "Meteor Strike", 1.5e44}, {47, "Golden Rex", 3e44}
		}
		for index, row in ipairs(worldFourHammers) do
			table.insert(GameData.Hammers, {
				Id = row[1],
				Name = row[2],
				Price = row[3],
				Multiplier = 11.2 ^ math.min(index - 1, 12) * 4.1e27 * 2 ^ math.max(0, index - 13),
				World = 4,
				Prev = index == 1 and 32 or nil
			})
		end
		GameData.HammerById = {}
		for _, row in ipairs(GameData.Hammers) do
			GameData.HammerById[row.Id] = row
		end

		GameData.RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Cosmic", "Secret", "Godly", "Multiversal"}

		GameData.Pets = {
			MaxEquipped = 3,
			MaxStorage = 100,
			SlotPasses = {"PetSlot1", "PetSlot2", "PetSlot3"},
			FuseMax = 6,
			NextVariant = {Normal = "Gold", Gold = "Diamond"},
			VariantMult = {Gold = 2.5, Diamond = 5.5},
			HatchCounts = {1, 3, 8},
			Exclusives = {{Id = "StarPup", From = "Day 7 Reward"}, {Id = "PrismCat", From = "Starter Pack"}, {Id = "TitanDragon", From = "Titan Pack"}},
			IndexBonus = {Normal = {Stat = "Power", Per = 0.1}, Gold = {Stat = "Wins", Per = 0.1}, Diamond = {Stat = "Luck", Per = 0.1}},
			List = {
				Dog = pet("Dog", 0.25, "Common"), Cat = pet("Cat", 0.5, "Common"), Bunny = pet("Bunny", 0.75, "Uncommon"),
				Fox = pet("Fox", 1, "Uncommon"), Lion = pet("Lion", 1.25, "Rare"), StarPup = pet("Star Pup", 10, "Legendary"),
				PrismCat = pet("Prism Cat", 5, "Epic"), TitanDragon = pet("Titan Dragon", 10, "Mythic"),
				FrostPenguin = pet("Slime Blob", 1.5, "Uncommon"), CrystalDeer = pet("Goo Frog", 1.9, "Rare"),
				IceWolf = pet("Sludge Snail", 2.25, "Rare"), PrismOwl = pet("Toxic Bat", 2.6, "Epic"),
				DiamondDragon = pet("Slime King", 3, "Legendary"), GoldenGriffin = pet("Static Hound", 9, "Legendary"),
				RoyalUnicorn = pet("Bug Moth", 9.75, "Legendary"), Phoenix = pet("Crash Reaper", 10.5, "Mythic"),
				CrownedDragon = pet("Malware Hydra", 11.25, "Mythic"), CosmicKitsune = pet("Overlord.exe", 12, "Cosmic"),
				NebulaWolf = pet("Cherub Cub", 18, "Mythic"), StarlightStag = pet("Radiant Stag", 19.5, "Mythic"),
				GalaxyWhale = pet("Seraph Lion", 21, "Cosmic"), CometFox = pet("Aurora Dragon", 22, "Cosmic"),
				VoidSerpent = pet("Divine Phoenix", 23.5, "Secret"), SnowBunny = pet("Snow Bunny", 2.5, "Rare"),
				IcePenguin = pet("Ice Penguin", 3.1, "Rare"), FrostFox = pet("Frost Fox", 3.75, "Epic"),
				GlacierBear = pet("Glacier Bear", 4.4, "Epic"), BlizzardYeti = pet("Blizzard Yeti", 5, "Legendary"),
				GumdropChick = pet("Gumdrop Chick", 5, "Rare", 2), JellyBeanMouse = pet("Jelly Bean Mouse", 5.75, "Rare", 2),
				GummyOctopus = pet("Gummy Octopus", 6.5, "Epic", 2), LicoriceTurtle = pet("Licorice Turtle", 7.25, "Epic", 2),
				GummyAxolotl = pet("Gummy Axolotl", 8, "Legendary", 2), CookieHamster = pet("Cookie Hamster", 8, "Epic", 2),
				CupcakePig = pet("Cupcake Pig", 8.5, "Epic", 2), DonutSeal = pet("Donut Seal", 9, "Legendary", 2),
				MacaronHedgehog = pet("Macaron Hedgehog", 9.5, "Legendary", 2), LayerCakeElephant = pet("Layer Cake Elephant", 10, "Legendary", 2),
				ChocoMonkey = pet("Choco Monkey", 9, "Epic", 2), CocoaKoala = pet("Cocoa Koala", 9.9, "Epic", 2),
				FudgeBeaver = pet("Fudge Beaver", 10.75, "Legendary", 2), ChocoMintManta = pet("Choco Mint Manta", 11.6, "Legendary", 2),
				LimeSliceTurtle = pet("Lime Slice Turtle", 13, "Legendary", 2), JoltJellyJellyfish = pet("Jolt Jelly Jellyfish", 14.5, "Mythic", 2),
				SourSupernovaDragon = pet("Sour Supernova Dragon", 16, "Mythic", 2), AcidDropHydra = pet("Acid Drop Hydra", 17.5, "Cosmic", 2),
				SourWormSerpent = pet("Sour Worm Serpent", 19, "Godly", 2), ChocolateFountainSwan = pet("Chocolate Fountain Swan", 12.5, "Legendary", 2),
				CelestialTitan = pet("Eternal Archon", 25, "Godly"), CactusBunny = pet("Cactus Bunny", 12, "Rare", 3),
				PrickleHedgehog = pet("Prickle Hedgehog", 12.75, "Rare", 3), HornedLizard = pet("Horned Lizard", 13.5, "Epic", 3),
				CactusRoadrunner = pet("Cactus Roadrunner", 14.25, "Epic", 3), DesertBloomDragon = pet("Desert Bloom Dragon", 15, "Legendary", 3),
				CowboyPup = pet("Cowboy Pup", 14, "Epic", 3), SheriffCat = pet("Sheriff Cat", 14.75, "Epic", 3),
				RodeoCalf = pet("Rodeo Calf", 15.5, "Legendary", 3), BuckingBison = pet("Bucking Bison", 16.25, "Legendary", 3),
				EagleMarshal = pet("Eagle Marshal", 17, "Legendary", 3), CoalMole = pet("Coal Mole", 16, "Epic", 3),
				ConductorPenguin = pet("Conductor Penguin", 16.75, "Epic", 3), SteamPiglet = pet("Steam Piglet", 17.5, "Legendary", 3),
				IronHorse = pet("Iron Horse", 18.25, "Legendary", 3), LocomotiveDragon = pet("Locomotive Dragon", 19, "Legendary", 3),
				GhostCoyote = pet("Ghost Coyote", 18, "Legendary", 3), PhantomBanditBat = pet("Phantom Bandit Bat", 19.75, "Mythic", 3),
				SpectralStallion = pet("Spectral Stallion", 21.5, "Mythic", 3), WraithRattler = pet("Wraith Rattler", 23.25, "Cosmic", 3),
				PhantomOutlawDragon = pet("Phantom Outlaw Dragon", 25, "Godly", 3), LoopSerpent = pet("Loop Serpent", 25, "Mythic", 3),
				ChronoWolf = pet("Chrono Wolf", 27, "Mythic", 3), InfinityGolem = pet("Infinity Golem", 29, "Cosmic", 3),
				InfinityScorpion = pet("Infinity Scorpion", 31, "Cosmic", 3), EndlessHydra = pet("Endless Hydra", 33, "Secret", 3),
				InfinityDragon = pet("Infinity Dragon", 35, "Godly", 3), OmniverseDevourer = pet("Omniverse Devourer", 100, "Multiversal", 3),
				GenesisSovereign = pet("Genesis Sovereign", 100, "Multiversal"), SkullLizard = pet("Skull Lizard", 20, "Rare", 4),
				BoneHatchling = pet("Bone Hatchling", 20.75, "Rare", 4), SkeletonRaptor = pet("Skeleton Raptor", 21.5, "Epic", 4),
				BonePterodactyl = pet("Bone Pterodactyl", 22.25, "Epic", 4), BoneKingRex = pet("Bone King Rex", 23, "Legendary", 4),
				AmberBeetle = pet("Amber Beetle", 22, "Epic", 4), ResinDragonfly = pet("Resin Dragonfly", 22.75, "Epic", 4),
				HoneyAnkylo = pet("Honey Ankylo", 23.5, "Legendary", 4), AmberTrilobite = pet("Amber Trilobite", 24.25, "Legendary", 4),
				AmberParasaur = pet("Amber Parasaur", 25, "Legendary", 4), BogFrog = pet("Bog Frog", 24, "Epic", 4),
				MossSnail = pet("Moss Snail", 24.75, "Epic", 4), SwampCroc = pet("Swamp Croc", 25.5, "Legendary", 4),
				LilyLongneck = pet("Lily Long-neck", 26.25, "Legendary", 4), SwampSpino = pet("Swamp Spino", 27, "Legendary", 4),
				Dodo = pet("Dodo", 26, "Epic", 4), WoollyRhino = pet("Woolly Rhino", 26.75, "Epic", 4),
				Glyptodon = pet("Glyptodon", 27.5, "Legendary", 4), WoollyMammoth = pet("Woolly Mammoth", 28.25, "Legendary", 4),
				SabertoothTiger = pet("Sabertooth Tiger", 29, "Legendary", 4), GildedRaptor = pet("Gilded Raptor", 30, "Legendary", 4),
				TreasureTrike = pet("Treasure Trike", 32.5, "Mythic", 4), JewelStego = pet("Jewel Stego", 35, "Mythic", 4),
				GoldenDilo = pet("Golden Dilo", 37.5, "Cosmic", 4), MidasRex = pet("Midas Rex", 42, "Godly", 4)
			}
		}

		GameData.Eggs = {
			egg("Starter", "Basic", nil, "Wins", 1200, {{"Dog", 30}, {"Cat", 25}, {"Bunny", 20}, {"Fox", 20}, {"Lion", 5}}),
			egg("Crystal", "Slime", nil, "Wins", 150000, {{"FrostPenguin", 45}, {"CrystalDeer", 30}, {"IceWolf", 17.5}, {"PrismOwl", 5}, {"DiamondDragon", 2.5}}),
			egg("Frost", "Frost", nil, "Wins", 4000000, {{"SnowBunny", 40}, {"IcePenguin", 32}, {"FrostFox", 16}, {"GlacierBear", 9}, {"BlizzardYeti", 3}}),
			egg("Gummy", "Gummy", 2, "Wins", 15000000000, {{"GumdropChick", 40}, {"JellyBeanMouse", 30}, {"GummyOctopus", 18}, {"LicoriceTurtle", 10}, {"GummyAxolotl", 2}}),
			egg("Bakery", "Bakery", 2, "Wins", 400000000000000, {{"CookieHamster", 40}, {"CupcakePig", 30}, {"DonutSeal", 18}, {"MacaronHedgehog", 10}, {"LayerCakeElephant", 2}}),
			egg("Chocolate", "Chocolate", 2, "Wins", 1.5e18, {{"ChocoMonkey", 40}, {"CocoaKoala", 30}, {"FudgeBeaver", 19}, {"ChocoMintManta", 10}, {"ChocolateFountainSwan", 1}}),
			egg("Sour", "Sour Blast", 2, "Robux", nil, {{"LimeSliceTurtle", 45}, {"JoltJellyJellyfish", 30}, {"SourSupernovaDragon", 17}, {"AcidDropHydra", 7}, {"SourWormSerpent", 1}}, {Product = "SourEgg", Products = {[1] = "SourEgg", [3] = "SourEgg3", [8] = "SourEgg8"}, Tag = "ULTRA OP"}),
			egg("Royal", "Corrupted", nil, "Robux", nil, {{"GoldenGriffin", 45}, {"RoyalUnicorn", 35}, {"Phoenix", 12}, {"CrownedDragon", 5.5}, {"CosmicKitsune", 2.5}}, {Product = "RoyalEgg", Products = {[1] = "RoyalEgg", [3] = "RoyalEgg3", [8] = "RoyalEgg8"}, Tag = "SUPER OP"}),
			egg("Cosmic", "Divine", nil, "Robux", nil, {{"NebulaWolf", 39.999}, {"StarlightStag", 30}, {"GalaxyWhale", 18}, {"CometFox", 8}, {"VoidSerpent", 3}, {"CelestialTitan", 1}, {"GenesisSovereign", 0.001}}, {Product = "CosmicEgg", Products = {[1] = "CosmicEgg", [3] = "CosmicEgg3", [8] = "CosmicEgg8"}, Tag = "ULTRA OP"}),
			egg("Cactus", "Cactus", 3, "Wins", 2.2e22, {{"CactusBunny", 40}, {"PrickleHedgehog", 30}, {"HornedLizard", 18}, {"CactusRoadrunner", 10}, {"DesertBloomDragon", 2}}),
			egg("Cowboy", "Cowboy", 3, "Wins", 6e26, {{"CowboyPup", 40}, {"SheriffCat", 30}, {"RodeoCalf", 18}, {"BuckingBison", 10}, {"EagleMarshal", 2}}),
			egg("Train", "Steam Train", 3, "Wins", 2e30, {{"CoalMole", 40}, {"ConductorPenguin", 30}, {"SteamPiglet", 19}, {"IronHorse", 10}, {"LocomotiveDragon", 1}}),
			egg("Phantom", "Phantom Outlaw", 3, "Robux", nil, {{"GhostCoyote", 45}, {"PhantomBanditBat", 30}, {"SpectralStallion", 17}, {"WraithRattler", 7}, {"PhantomOutlawDragon", 1}}, {Product = "PhantomEgg", Products = {[1] = "PhantomEgg", [3] = "PhantomEgg3", [8] = "PhantomEgg8"}, Tag = "ULTRA OP"}),
			egg("Eternal", "Eternal", 3, "Robux", nil, {{"LoopSerpent", 39.999}, {"ChronoWolf", 30}, {"InfinityGolem", 18}, {"InfinityScorpion", 8}, {"EndlessHydra", 3}, {"InfinityDragon", 1}, {"OmniverseDevourer", 0.001}}, {Product = "EternalEgg", Products = {[1] = "EternalEgg", [3] = "EternalEgg3", [8] = "EternalEgg8"}, Tag = "ETERNAL OP"}),
			egg("Bone", "Bone", 4, "Wins", 4e34, {{"SkullLizard", 40}, {"BoneHatchling", 30}, {"SkeletonRaptor", 18}, {"BonePterodactyl", 10}, {"BoneKingRex", 2}}),
			egg("Amber", "Amber", 4, "Wins", 2.2e39, {{"AmberBeetle", 40}, {"ResinDragonfly", 30}, {"HoneyAnkylo", 18}, {"AmberTrilobite", 10}, {"AmberParasaur", 2}}),
			egg("Swamp", "Swamp", 4, "Wins", 1.2e41, {{"BogFrog", 40}, {"MossSnail", 30}, {"SwampCroc", 19}, {"LilyLongneck", 10}, {"SwampSpino", 1}}),
			egg("IceAge", "Ice Age", 4, "Wins", 6e42, {{"Dodo", 40}, {"WoollyRhino", 30}, {"Glyptodon", 19}, {"WoollyMammoth", 10}, {"SabertoothTiger", 1}}),
			egg("GoldenRex", "Golden Rex", 4, "Robux", nil, {{"GildedRaptor", 45}, {"TreasureTrike", 30}, {"JewelStego", 17}, {"GoldenDilo", 7}, {"MidasRex", 1}}, {Product = "GoldenRexEgg", Products = {[1] = "GoldenRexEgg", [3] = "GoldenRexEgg3", [8] = "GoldenRexEgg8"}, Tag = "ULTRA OP"})
		}
		GameData.EggById = {}
		for _, row in ipairs(GameData.Eggs) do
			GameData.EggById[row.Id] = row
		end

		GameData.Auras = {
			aura(1, "Fire Aura", "Fire", 0.5, 15000),
			aura(2, "Frost Aura", "Frost", 1, 300000),
			aura(3, "Storm Aura", "Storm", 1.5, 8000000),
			aura(4, "Prism Aura", "Prism", 2, 60000000),
			aura(6, "Black Hole Aura", "BlackHole", 4, nil, nil, {Gamepass = "BlackHoleAura"}),
			aura(7, "Divine Aura", "Divine", 3, nil, nil, {AddOn = true, Gamepass = "DivineAura"}),
			aura(9, "Sprinkle Storm Aura", "Sprinkles", 2.5, 90000000000, 2),
			aura(8, "Cotton Candy Aura", "CottonCandy", 3, 250000000000000, 2),
			aura(10, "Gummy Bear Aura", "GummyOrbit", 3.5, 2e17, 2),
			aura(11, "Sour Electric Aura", "SourElectric", 4.5, 6e19, 2),
			aura(12, "Sandstorm Aura", "Sandstorm", 5.5, 2e23, 3),
			aura(13, "Dynamite Aura", "Dynamite", 6.5, 6e26, 3),
			aura(14, "Rattlesnake Aura", "Rattlesnake", 7.5, 2e29, 3),
			aura(15, "Liquid Gold Aura", "LiquidGold", 9, 1e32, 3),
			aura(16, "Jungle Overgrowth Aura", "Jungle", 10.5, 1.2e35, 4),
			aura(17, "Ice Age Blizzard Aura", "Blizzard", 12, 3e37, 4),
			aura(18, "Tar Pit Aura", "TarPit", 13.5, 7e40, 4),
			aura(19, "Raptor Stampede Aura", "RaptorStampede", 15, 2.5e43, 4),
			aura(20, "Meteor Shower Aura", "MeteorShower", 17, 1.2e44, 4)
		}

		GameData.Monetization = {
			Gamepasses = {
				DoublePower = {Id = 2104588273, Price = 59, Name = "2x Power"},
				DoubleWins = {Id = 2105056275, Price = 59, Name = "2x Wins"},
				DoubleLuck = {Id = 2104078284, Price = 59, Name = "2x Luck"},
				AutoSmash = {Id = 2110479535, Price = 99, Name = "Auto Smash"},
				VIP = {Id = 2104612274, Price = 249, OldPrice = 499, Name = "VIP"},
				EliteStation1 = {Id = 2103958289, Price = 399, Name = "VIP Dojo"},
				EliteStation2 = {Id = 2105686272, Price = 799, Name = "VIP Gold Vault"},
				EliteStation3 = {Id = 2104972274, Price = 1799, Name = "VIP Olympus"},
				BlackHoleAura = {Id = 2104990282, Price = 349, Name = "Black Hole Aura"},
				DivineAura = {Id = 2105080282, Price = 699, Name = "Divine Aura"},
				PetSlot1 = {Id = 2103898285, Price = 99, Name = "+1 Pet Slot"},
				PetSlot2 = {Id = 2104054289, Price = 99, Name = "+1 Pet Slot II"},
				PetSlot3 = {Id = 2104072275, Price = 99, Name = "+1 Pet Slot III"},
				GalacticHammer = {Id = 2104864286, Price = 399, Name = "Galactic Hammer"},
				Shatterfall = {Id = 2107192254, Price = 1299, Name = "Shatterfall", Hammer = 12, Stock = 5000},
				StarterPack = {Id = 2104882301, Price = 99, OldPrice = 199, Name = "Starter Pack", Contents = {Pet = "PrismCat", Rebirths = 2, Wins = 75000, PowerBoost = 30}},
				TitanPack = {Id = 2104426293, Price = 599, OldPrice = 1499, Name = "Titan Pack", Contents = {Pet = "TitanDragon", Rebirths = 5, Wins = 25000000, PowerBoost = 60, WinsBoost = 60}}
			},
			Gifts = {
				StarterPack = {Id = 3742752714, Icon = 88464702895457},
				TitanPack = {Id = 3742752837, Icon = 86849642006624},
				DoubleWins = {Id = 3742752861, Icon = 71785085923169},
				DoubleLuck = {Id = 3742752895, Icon = 96786350987280},
				DoublePower = {Id = 3742753021, Icon = 113532559074998},
				AutoSmash = {Id = 3742753051, Icon = 73578784771525},
				EliteStation1 = {Id = 3742753077, Icon = 115430528594094},
				EliteStation2 = {Id = 3742753179, Icon = 112721341817849},
				EliteStation3 = {Id = 3742753204, Icon = 96129828399925},
				GalacticHammer = {Id = 3742753229, Icon = 78216953492385}
			},
			GiftOrder = {"StarterPack", "TitanPack", "DoubleWins", "DoubleLuck", "DoublePower", "AutoSmash", "EliteStation1", "EliteStation2", "EliteStation3", "GalacticHammer"},
			Products = {
				PowerBoost = {Id = 0, Name = "2x Power Boost (15 min)", Minutes = 15, Boost = "Power"},
				WinsBoost = {Id = 0, Name = "2x Wins Boost (15 min)", Minutes = 15, Boost = "Wins"},
				SkipRebirth = {Id = 3737918571, Price = 59, Name = "Skip Rebirth"},
				RepBoost100 = {Id = 3743374893, Price = 19, Name = "x100 Rep Boost", RepBoost = 100},
				StarterBundle = {Id = 0, Name = "Starter Bundle", Bundle = true},
				RoyalEgg = {Id = 3737932609, Price = 99, Egg = "Royal", Count = 1},
				RoyalEgg3 = {Id = 3737932727, Price = 279, Egg = "Royal", Count = 3},
				RoyalEgg8 = {Id = 3737932847, Price = 699, Egg = "Royal", Count = 8},
				SourEgg = {Id = 3739776361, Price = 99, Egg = "Sour", Count = 1},
				SourEgg3 = {Id = 3739776677, Price = 279, Egg = "Sour", Count = 3},
				SourEgg8 = {Id = 3739777077, Price = 699, Egg = "Sour", Count = 8},
				PhantomEgg = {Id = 3739775254, Price = 99, Egg = "Phantom", Count = 1},
				PhantomEgg3 = {Id = 3739775591, Price = 279, Egg = "Phantom", Count = 3},
				PhantomEgg8 = {Id = 3739776022, Price = 699, Egg = "Phantom", Count = 8},
				GoldenRexEgg = {Id = 3748191802, Price = 99, Egg = "GoldenRex", Count = 1},
				GoldenRexEgg3 = {Id = 3748210682, Price = 279, Egg = "GoldenRex", Count = 3},
				GoldenRexEgg8 = {Id = 3748191815, Price = 699, Egg = "GoldenRex", Count = 8},
				EternalEgg = {Id = 3739777586, Price = 199, Egg = "Eternal", Count = 1},
				EternalEgg3 = {Id = 3739777841, Price = 549, Egg = "Eternal", Count = 3},
				EternalEgg8 = {Id = 3739778176, Price = 1399, Egg = "Eternal", Count = 8},
				CosmicEgg = {Id = 3737918747, Price = 199, Egg = "Cosmic", Count = 1},
				CosmicEgg3 = {Id = 3737932330, Price = 549, Egg = "Cosmic", Count = 3},
				CosmicEgg8 = {Id = 3737932478, Price = 1399, Egg = "Cosmic", Count = 8},
				Power1M = {Id = 3737933162, Price = 99, Power = 1000000},
				Power10M = {Id = 3737933325, Price = 199, Power = 10000000},
				Power100M = {Id = 3737933494, Price = 499, Power = 100000000}
			}
		}

		GameData.Worlds = {
			{Id = 1, Image = "125854397288263"},
			{Id = 2, Image = "129295624378545"},
			{Id = 3, Image = "81528392643030"},
			{Id = 4, Image = "70496983668055"},
			{Id = 5, Image = "", ComingSoon = true}
		}

		GameData.Sounds = {
			Click = {Id = "116080744084010", Volume = 0.5, Gap = 0.05}, Open = {Id = "113397864512278", Volume = 0.5},
			RepPopIn = {Id = "9117183621", Volume = 0.6, Gap = 0.1}, RepPop = {Id = "9117847794", Volume = 0.85, Start = 0.14, Gap = 0.1},
			Error = {Id = "133524165818565", Volume = 0.5}, Swing = {Id = "98173851396400", Volume = 0.5, Gap = 0.1},
			TrainHit = {Id = "115163143171771", Volume = 0.45, Gap = 0.08}, Impact = {Id = "114313645477368", Volume = 0.9, Gap = 0.2},
			Crack = {Id = "9114224354", Volume = 0.8, Gap = 0.3}, Glass = {Id = "rbxasset://sounds/glassbreak.wav", Volume = 0.5, Gap = 0.3, Speed = 0.7},
			Debris = {Id = "rbxasset://sounds/collide.wav", Volume = 0.4, Gap = 0.3}, Win = {Id = "85343009717356", Volume = 0.35},
			Purchase = {Id = "10066947742", Volume = 0.7}, LevelUp = {Id = "rbxasset://sounds/victory.wav", Volume = 0.5, Gap = 0.5, Speed = 1.2},
			Rebirth = {Id = "rbxasset://sounds/HalloweenThunder.wav", Volume = 0.8}, Hatch = {Id = "132078503796732", Volume = 0.6},
			Reward = {Id = "rbxasset://sounds/victory.wav", Volume = 0.6}, RareRiser = {Id = "101937236820642", Volume = 0.7},
			RareSlam = {Id = "1837830050", Volume = 1}, RareCharge = {Id = "9125980435", Volume = 0.55, Gap = 0.15},
			BreakSkyrend = {Id = "9126082657", Volume = 0.8}, BreakMagmaquake = {Id = "9125366799", Volume = 0.8},
			BreakMagmaquakeB = {Id = "9114086859", Volume = 0.7, Speed = 2}, BreakSupernova = {Id = "134785366676981", Volume = 0.8},
			PulseZap = {Id = "92090867642655", Volume = 0.6, Start = 1}, RareSlowMo = {Id = "112446252251908", Volume = 0.9},
			RareStorm = {Id = "9126099928", Volume = 0.8}, RareTear = {Id = "9120028291", Volume = 0.9},
			RareSting = {Id = "9047103672", Volume = 0.7}, ZoneBoomBig = {Id = "139210252225248", Volume = 1},
			ZoneBoom = {Id = "132651739299445", Volume = 0.8, Gap = 0.1}, Deadlift = {Id = "9119342064", Volume = 0.5, Gap = 0.3},
			EggCrack = {Id = "71152049711215", Volume = 0.7}, MeteorBreak = {Id = "9118612665", Volume = 0.9},
			OrbWarp = {Id = "96643104586269", Volume = 0.8}, PortalLight = {Id = "9125784769", Volume = 0.8},
			MagmaRumble = {Id = "9113222322", Volume = 0.8}, MagmaGround = {Id = "9114221559", Volume = 0.9},
			MagmaSplash = {Id = "9120314645", Volume = 0.9, Speed = 1.15}, MagmaBubble = {Id = "9120003207", Volume = 0.9, Speed = 0.7},
			MagmaBurst = {Id = "9114438917", Volume = 1}, MagmaBurstB = {Id = "9120314397", Volume = 0.8, Speed = 0.8},
			TitanStomp = {Id = "9118633923", Volume = 1, Gap = 0.3, Speed = 0.8}, MagmaErupt = {Id = "9114438917", Volume = 0.45, Gap = 0.15, Speed = 1.3},
			NovaSwirl = {Id = "9120731967", Volume = 0.8}, NovaForm = {Id = "9125584335", Volume = 0.9, Speed = 0.8},
			NovaShatter = {Id = "9118763010", Volume = 1}
		}

		GameData.Zones = {
			MapNames = {"NewMap", "World2Map", "World3Map", "World4Map"},
			WorldThresholds = {[2] = 4500, [3] = 7500, [4] = 10500},
			SmashHalf = 74,
			TrainingAreaName = "TrainingArea",
			BenchIdAttribute = "benchId",
			BenchStationAttribute = "benchStation",
			BenchBarAttribute = "barOf",
			BenchRadius = 3.4,
			BenchVerticalLimit = 7,
			TapePath = {"SmashLane", "SmashTape"},
			LaneFloorName = "LaneFloor"
		}

		GameData.Portal = {
			Stages = {
				{Stage = "PortalStage", Hits = "MeteorHits", Carry = "CarryingStone", Smash = "Smash", Grab = "Grab", Place = "Place", Required = 1000000000000, Hint = "RETURN WITH 1 TRILLION POWER", World = 1},
				{Stage = "Portal2Stage", Hits = "JawHits", Carry = "CarryingOrb", Smash = "Smash2", Grab = "Grab2", Place = "Place2", Required = 1e27, Hint = "RETURN WITH 1 OCTILLION POWER", World = 2},
				{Stage = "Portal3Stage", Hits = "NuggetHits", Carry = "CarryingGold", Smash = "Smash3", Grab = "Grab3", Place = "Place3", Required = 1e42, Hint = "RETURN WITH 1 TREDECILLION POWER", World = 3},
				{Stage = "Portal4Stage", Hits = "EggHits", Carry = "CarryingGreen", Required = 1e60, World = 4}
			}
		}

		GameData.Settings = {
			Toggles = {"Music", "SFX", "Shake", "OthersFX", "AutoTrain", "BuyPopups"},
			GamepassGated = {"AutoSmash"},
			Numbers = {MusicVolume = {Min = 0, Max = 100, Default = 50}}
		}

		GameData.Attributes = {
			"Aura", "Bench", "BenchSince", "CarryingGold", "CarryingGreen", "CarryingOrb", "CarryingStone", "EggHits", "Hammer",
			"IntroPast", "JawHits", "Level", "Loaded", "LoadingWorld", "MeteorHits", "NuggetHits", "Pets", "Portal2Stage",
			"Portal3Stage", "Portal4Stage", "PortalLit", "PortalStage", "RandomRestricted", "Rebirths", "SmashClip", "Training", "World"
		}

		GameData.Tutorial = {"TRAIN", "SMASH", "BUY"}

		GameData.Animations = {
			Hatch = {Category = "Hatch", Gui = "HatchUI", Button = "Tap", Method = "Fast Forward", Server = "client-trusted, rewards granted at HatchEgg", File = "EggController", EndSignal = "HatchUI removed"},
			Popup = {Category = "Popup", Setting = "BuyPopups", Method = "Game Setting", Server = "client-trusted", File = "BuyNotify pump, SettingsController"},
			Shake = {Category = "Effect", Setting = "Shake", Method = "Game Setting", Server = "client-trusted", File = "SettingsController"},
			OthersFX = {Category = "Effect", Setting = "OthersFX", Method = "Game Setting", Server = "client-trusted", File = "SettingsController"}
		}

		GameData.Inferred = {
			AuraCurrency = "Wins",
			SettingEnabledValue = true,
			SmashCinematicAttribute = "SmashClip",
			SmashCinematicSkippable = false,
			DeleteManyKeys = "Pet U ids",
			EquipBestIgnoresEquippedCap = false
		}

		local training = GameData.Training
		local rebirth = GameData.Rebirth
		local levelData = GameData.Level
		local smash = GameData.Smash

		function rebirth.WorldLive(world)
			if world ~= 4 then
				return true
			end
			return rebirth.World4Live == true
		end

		function training.BestMultiplier(rebirths)
			local best = 1
			for _, row in ipairs(training.Stations) do
				if row.Multiplier and row.Rebirths <= rebirths and best < row.Multiplier and rebirth.WorldLive(row.World or 1) then
					best = row.Multiplier
				end
			end
			return best
		end

		function training.GetMultiplier(row, rebirths)
			if row.Elite then
				return row.Elite * training.BestMultiplier(rebirths)
			end
			return row.Multiplier
		end

		function GameData.PowerForLevel(level)
			local steps = math.max(level - 1, 0)
			local value = math.ceil(levelData.Base * steps ^ levelData.Exponent * levelData.Growth ^ steps)
			if steps <= 3 then
				value = math.max(value, steps)
			end
			return value
		end

		function GameData.LevelFromPower(power)
			if power < GameData.PowerForLevel(2) then
				return 1
			end
			local high = 4
			local low = 2
			while GameData.PowerForLevel(high) <= power and high < 1000000 do
				low = high
				high = high * 2
			end
			while high - low > 1 do
				local middle = (low + high) // 2
				if GameData.PowerForLevel(middle) <= power then
					low = middle
				else
					high = middle
				end
			end
			return low
		end

		function GameData.PowerMultiplier(level)
			return 1 + levelData.PowerPerLevel * (math.max(level, 1) - 1)
		end

		local function rebirthBaseLevel(count)
			local first = rebirth.FirstLevels
			local firstCount = #first
			if count <= firstCount then
				return first[math.max(count, 1)]
			end
			local level = first[firstCount]
			local jump = rebirth.FirstJump
			for step = 1, count - firstCount do
				local added = jump
				if step + firstCount >= rebirth.World4Jump.From then
					added = rebirth.World4Jump.Jump or jump
				end
				level = level + added
				if step % 2 == 0 then
					jump = math.min(jump + rebirth.JumpStep, rebirth.JumpCap)
				end
			end
			return level
		end

		function rebirth.LevelFor(count)
			local level = rebirthBaseLevel(count)
			local boost = rebirth.World1Boost
			if boost.From <= count and count <= boost.To then
				level = math.floor(level * (1 + boost.Extra) + 0.5)
			end
			return level
		end

		function rebirth.GetRequirement(count)
			return {Level = rebirth.LevelFor(count + 1)}
		end

		function rebirth.GetMultiplier(count)
			return 1 + count
		end

		function rebirth.GetWinsMultiplier(count)
			return 1 + rebirth.WinsPerRebirth * count
		end

		function smash.World(world)
			return smash.Worlds[world] or smash.Worlds[1]
		end

		function smash.ZonesOf(world)
			return smash.World(world).Zones or #smash.ZonePower
		end

		function smash.LaneLengthOf(world)
			return smash.ZonesOf(world) * smash.ZoneLen
		end

		local function baseReach(power, world)
			local zonePower = smash.ZonePower
			local count = #zonePower
			local info = smash.World(world)
			local value = math.max(power, 0)
			local reach = value <= 0 and 0 or 10 ^ ((math.log10(value) - info.LogA) / info.LogB)
			if reach <= zonePower[1] then
				return (reach / zonePower[1]) ^ 0.5
			end
			for index = 2, count do
				if reach <= zonePower[index] then
					return (index - 1) + math.log(reach / zonePower[index - 1]) / math.log(zonePower[index] / zonePower[index - 1])
				end
			end
			return count + math.log(reach / zonePower[count]) / math.log(zonePower[count] / zonePower[count - 1])
		end

		local function powerAtReach(reach)
			local zonePower = smash.ZonePower
			local count = #zonePower
			if reach <= 1 then
				return zonePower[1] * reach ^ 2
			end
			if reach <= count then
				local whole = math.floor(reach)
				if count <= whole then
					return zonePower[count]
				end
				return zonePower[whole] * (zonePower[whole + 1] / zonePower[whole]) ^ (reach - whole)
			end
			return zonePower[count] * (zonePower[count] / zonePower[count - 1]) ^ (reach - count)
		end

		function smash.BaseWins(power, world)
			local reach = baseReach(power, world)
			local value = powerAtReach(math.min(reach, smash.ExplodeAllReach))
			if (world or 1) == 1 then
				local early = smash.EarlyBoost
				local added = 0
				if value > 0 and value < early.Until then
					if value < early.From then
						added = early.Extra * value / early.From
					elseif value <= early.Full then
						added = early.Extra
					else
						added = early.Extra * (early.Until - value) / (early.Until - early.Full)
					end
				end
				value = value + added
			end
			local info = smash.World(world)
			local extra = 1
			if info.WinsExtra then
				extra = (math.max(value, info.WinsP0) / info.WinsP0) ^ info.WinsExtra
			end
			return value ^ smash.WinsExponent * info.WinsScale * extra * 1.000000001
		end

		function smash.GetWins(power, multiplier, world)
			return math.max(1, math.floor(smash.BaseWins(power, world) * multiplier))
		end

		function smash.GetTier(distance)
			local tier = 1
			for index, row in ipairs(smash.Tiers) do
				if row.Min <= distance then
					tier = index
				end
			end
			return tier
		end

		function GameData.Economy.JoinLuckAt(seconds)
			for _, row in ipairs(GameData.Economy.JoinLuck) do
				if seconds < row.Until * 60 then
					return row.Multiplier
				end
			end
			return 1
		end

		function GameData.Economy.EggFor(eggId, world)
			local mapping = GameData.Economy.WorldEggs[world or 1]
			if mapping then
				return mapping[eggId] or eggId
			end
			return eggId
		end

		function GameData.Economy.ScaleWins(multiplier, rebirths)
			local rewardAt = rebirth.RewardWorldAt
			local world = 1
			if rebirth.WorldLive(4) and rewardAt[4] <= rebirths then
				world = 4
			elseif rewardAt[3] <= rebirths then
				world = 3
			elseif rewardAt[2] <= rebirths then
				world = 2
			end
			local power = GameData.PowerForLevel(rebirth.GetRequirement(rebirths).Level)
			return math.max(1, math.floor(multiplier * smash.BaseWins(power, world) * rebirth.GetWinsMultiplier(rebirths)))
		end

		local function ownsHammer(hammer, owned, passes)
			if hammer.Gamepass then
				return passes ~= nil and passes[hammer.Gamepass] == true
			end
			return owned ~= nil and owned[tostring(hammer.Id)] == true
		end

		function GameData.BestHammerBase(owned, passes)
			local best = 1
			for _, hammer in ipairs(GameData.Hammers) do
				if not hammer.Relative and best < hammer.Multiplier and ownsHammer(hammer, owned, passes) then
					best = hammer.Multiplier
				end
			end
			return best
		end

		function GameData.HammerMultiplier(id, owned, passes)
			local hammer = GameData.HammerById[id] or GameData.Hammers[1]
			if hammer.Relative then
				return hammer.Relative * GameData.BestHammerBase(owned, passes)
			end
			return hammer.Multiplier
		end

		function GameData.BestHammerMultiplier(owned, passes)
			local best = 1
			for _, hammer in ipairs(GameData.Hammers) do
				if ownsHammer(hammer, owned, passes) then
					best = math.max(best, GameData.HammerMultiplier(hammer.Id, owned, passes))
				end
			end
			return best
		end

		function GameData.Pets.SlotsFor(passes)
			local slots = GameData.Pets.MaxEquipped
			for _, key in ipairs(GameData.Pets.SlotPasses) do
				if passes and passes[key] then
					slots = slots + 1
				end
			end
			return slots
		end

		function GameData.Pets.BonusOf(entry)
			local info = GameData.Pets.List[entry.Id]
			if not info then
				return 0
			end
			return info.Bonus * (GameData.Pets.VariantMult[entry.V or ""] or 1)
		end
	end

	local function param(name, valueType, values)
		return {name = name, type = valueType, values = values}
	end

	local function schema(kind, params, minInterval, status)
		return {
			kind = kind,
			params = params,
			minInterval = minInterval,
			status = status,
			canFire = status == "verified" or status == "found in files, not in spy log"
		}
	end

	local RemoteSchema = {
		EnterBench = schema("RemoteEvent", {param("benchId", "number")}, 0.6, "verified"),
		LeaveBench = schema("RemoteEvent", {}, 0.5, "verified"),
		Train = schema("RemoteEvent", {}, 0.32, "verified"),
		Smash = schema("RemoteEvent", {}, 3.2, "verified"),
		Rebirth = schema("RemoteEvent", {}, 2, "verified"),
		RepBoostTap = schema("RemoteEvent", {param("id", "number")}, 0.3, "verified"),
		BuyHammer = schema("RemoteEvent", {param("hammerId", "number")}, 0.5, "verified"),
		HatchEgg = schema("RemoteEvent", {param("eggId", "string"), param("count", "number", {1, 3, 8})}, 1, "verified"),
		PetAction = schema("RemoteEvent", {param("action", "string", {"EquipBest", "Equip", "Unequip"}), param("arg", "number")}, 1, "verified"),
		IndexSeen = schema("RemoteEvent", {param("key", "string")}, 1, "verified"),
		GetData = schema("RemoteFunction", {}, 2, "found in files, not in spy log"),
		SetSetting = schema("RemoteEvent", {param("key", "string"), param("value", "boolean")}, 0.3, "found in files, not in spy log"),
		EquipHammer = schema("RemoteEvent", {param("hammerId", "number")}, 0.5, "found in files, not in spy log"),
		BuyLimited = schema("RemoteEvent", {param("hammerId", "number")}, 1, "found in files, not in spy log"),
		BuyAura = schema("RemoteEvent", {param("auraId", "number")}, 0.5, "found in files, not in spy log"),
		EquipAura = schema("RemoteEvent", {param("auraId", "number")}, 0.5, "found in files, not in spy log"),
		ClaimDaily = schema("RemoteEvent", {}, 2, "found in files, not in spy log"),
		ClaimPlaytime = schema("RemoteEvent", {param("index", "number")}, 1, "found in files, not in spy log"),
		ClaimFreePotion = schema("RemoteEvent", {}, 2, "found in files, not in spy log"),
		ClaimGroup = schema("RemoteEvent", {}, 5, "found in files, not in spy log"),
		FusePets = schema("RemoteEvent", {param("petId", "string"), param("variant", "string"), param("count", "number")}, 1, "found in files, not in spy log"),
		IntroSeen = schema("RemoteEvent", {}, 5, "found in files, not in spy log"),
		ItsTimeSeen = schema("RemoteEvent", {param("world", "number")}, 5, "found in files, not in spy log"),
		PortalAction = schema("RemoteEvent", {param("code", "string")}, 1, "partially verified"),
		WorldTravel = schema("RemoteEvent", {param("worldId", "number", {1, 2, 3, 4})}, 3, "found in files, not in spy log"),
		WorldLoaded = schema("RemoteEvent", {param("worldId", "number")}, 5, "found in files, not in spy log"),
		GiftTargets = schema("RemoteFunction", {param("giftKey", "string")}, 2, "partially verified"),
		GiftRequest = schema("RemoteEvent", {param("giftKey", "string"), param("userId", "number")}, 2, "partially verified")
	}
	for name, entry in pairs(RemoteSchema) do
		entry.path = "ReplicatedStorage.Remotes." .. name
	end

	local function getRemote(name)
		local cached = remoteCache[name]
		if cached and cached.Parent then
			return cached
		end
		local folder = resolve(ReplicatedStorage, "Remotes")
		local found = folder and folder:FindFirstChild(name)
		remoteCache[name] = found
		return found
	end

	local function gateReady(name)
		local entry = RemoteSchema[name]
		if not entry then
			return false
		end
		return os.clock() - (lastFired[name] or -100) >= entry.minInterval
	end

	local function fire(name, ...)
		local entry = RemoteSchema[name]
		if not entry or not entry.canFire then
			notifyOnce("unverified_" .. name, "Unverified", "Unverified: needs more data (" .. name .. ")")
			return false, "unverified"
		end
		if not gateReady(name) then
			return false, "rate"
		end
		local remote = getRemote(name)
		if not remote then
			if not missingNotified[name] then
				missingNotified[name] = true
				notify("Missing Remote", name .. " was not found in ReplicatedStorage.Remotes")
			end
			return false, "missing"
		end
		lastFired[name] = os.clock()
		local args = table.pack(...)
		return pcall(function()
			if entry.kind == "RemoteFunction" then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end
			remote:FireServer(table.unpack(args, 1, args.n))
			return true
		end)
	end

	local function isEnabled(name)
		return FarmState.flags[name] == true or FarmState.chainFlags[name] == true
	end

	local function getRebirths()
		return tonumber(LocalPlayer:GetAttribute("Rebirths")) or tonumber(PlayerState.Rebirths) or 0
	end

	local function getLevel()
		return tonumber(LocalPlayer:GetAttribute("Level")) or tonumber(PlayerState.Level) or 1
	end

	local function getWorld()
		return tonumber(LocalPlayer:GetAttribute("World")) or 1
	end

	local function getPower()
		return tonumber(PlayerState.Power) or 0
	end

	local function getWins()
		return tonumber(PlayerState.Wins)
	end

	local function isCarrying()
		return LocalPlayer:GetAttribute("CarryingStone") or LocalPlayer:GetAttribute("CarryingOrb") or LocalPlayer:GetAttribute("CarryingGold")
	end

	local function petCount()
		if type(PlayerState.Pets) == "table" then
			return #PlayerState.Pets
		end
		return 0
	end

	local function petSpace(count)
		return petCount() + count <= GameData.Pets.MaxStorage
	end

	local function worldOpen(world)
		world = world or 1
		if world <= 1 then
			return true
		end
		local rebirths = getRebirths()
		local unlocks = GameData.Rebirth.WorldUnlocks
		local portalOne = (LocalPlayer:GetAttribute("PortalStage") or PlayerState.PortalStage or 0) >= 2
		local portalTwo = (LocalPlayer:GetAttribute("Portal2Stage") or PlayerState.Portal2Stage or 0) >= 2
		local portalThree = (LocalPlayer:GetAttribute("Portal3Stage") or PlayerState.Portal3Stage or 0) >= 2
		if world == 2 then
			return portalOne and (unlocks[2] or 0) <= rebirths
		end
		if world == 3 then
			return portalOne and portalTwo and (unlocks[3] or 0) <= rebirths
		end
		if world == 4 then
			return GameData.Rebirth.WorldLive(4) and portalOne and portalTwo and portalThree and rebirths >= (unlocks[4] or 65)
		end
		return false
	end

	local function rarityIndex(name)
		return table.find(GameData.RarityOrder, name)
	end

	local function petsBelowRarity()
		local list = {}
		local minIndex = rarityIndex(FarmState.selections.MinRarity)
		if not minIndex or type(PlayerState.Pets) ~= "table" then
			return list
		end
		for _, entry in ipairs(PlayerState.Pets) do
			local info = GameData.Pets.List[entry.Id]
			local index = info and rarityIndex(info.Rarity)
			if index and index < minIndex and not entry.E then
				table.insert(list, entry.U)
			end
		end
		return list
	end

	local function nextHammer()
		local wins = getWins()
		if not wins then
			return nil
		end
		local owned = type(PlayerState.OwnedHammers) == "table" and PlayerState.OwnedHammers or {}
		for _, hammer in ipairs(GameData.Hammers) do
			if hammer.Price and not hammer.Gamepass and not hammer.Limited and not owned[tostring(hammer.Id)] then
				local previous = hammer.Prev or hammer.Id - 1
				if (hammer.Id == 1 or owned[tostring(previous)]) and worldOpen(hammer.World) and wins >= hammer.Price then
					return hammer
				end
			end
		end
		return nil
	end

	local function nextUnownedHammer()
		local owned = type(PlayerState.OwnedHammers) == "table" and PlayerState.OwnedHammers or {}
		for _, hammer in ipairs(GameData.Hammers) do
			if hammer.Price and not hammer.Gamepass and not hammer.Limited and not owned[tostring(hammer.Id)] then
				return hammer
			end
		end
		return nil
	end

	local function stationUnlocked(row)
		if row.Elite then
			return type(PlayerState.Passes) == "table" and PlayerState.Passes[row.Gamepass] == true
		end
		return getRebirths() >= row.Rebirths and GameData.Rebirth.WorldLive(row.World or 1)
	end

	local function scanBenches()
		local found = {}
		for _, mapName in ipairs(GameData.Zones.MapNames) do
			local map = workspace:FindFirstChild(mapName)
			local area = map and map:FindFirstChild(GameData.Zones.TrainingAreaName)
			if area then
				for _, inst in ipairs(area:GetDescendants()) do
					local benchId = inst:GetAttribute(GameData.Zones.BenchIdAttribute)
					if benchId then
						found[benchId] = {Id = benchId, Seat = inst, Station = inst:GetAttribute(GameData.Zones.BenchStationAttribute), Map = mapName}
					end
				end
			end
		end
		benchCache = found
		benchDirty = false
		lastBenchScan = os.clock()
	end

	local function getBenches()
		if benchDirty or (next(benchCache) == nil and os.clock() - lastBenchScan > 3) then
			pcall(scanBenches)
		end
		return benchCache
	end

	local function chooseBench()
		local target = FarmState.selections.TrainTarget
		local currentBench = LocalPlayer:GetAttribute("Bench")
		local rebirths = getRebirths()
		local world = getWorld()
		local bestBench = nil
		local bestMultiplier = nil
		for _, bench in pairs(getBenches()) do
			local blocked = benchBlacklist[bench.Id] and benchBlacklist[bench.Id] > os.clock()
			local row = GameData.Training.ById[bench.Station]
			if bench.Seat and bench.Seat.Parent and row and not blocked and (row.World or 1) == world and stationUnlocked(row) then
				if target == "Best Available" or row.Name == target then
					local multiplier = GameData.Training.GetMultiplier(row, rebirths)
					if not bestMultiplier or multiplier > bestMultiplier or (multiplier == bestMultiplier and bench.Id == currentBench) then
						bestBench = bench
						bestMultiplier = multiplier
					end
				end
			end
		end
		return bestBench, bestMultiplier
	end

	local function getTape()
		local map = workspace:FindFirstChild(GameData.Zones.MapNames[getWorld()] or GameData.Zones.MapNames[1])
		return resolve(map, GameData.Zones.TapePath[1], GameData.Zones.TapePath[2])
	end

	local function onTape(tape, position)
		local relative = tape.CFrame:PointToObjectSpace(position)
		return math.abs(relative.X) <= math.min(GameData.Zones.SmashHalf, tape.Size.X / 2)
			and math.abs(relative.Z) <= tape.Size.Z / 2 + 1
			and relative.Y > -2
			and relative.Y < 10
	end

	local function horizontalDistance(first, second)
		return Vector3.new(first.X - second.X, 0, first.Z - second.Z).Magnitude
	end

	local function waitInterruptible(seconds, isCancelled)
		local untilTime = os.clock() + seconds
		while os.clock() < untilTime do
			if unloaded or not getCharacter() or (isCancelled and isCancelled()) then
				return false
			end
			task.wait(0.05)
		end
		return true
	end

	local function releaseMovement()
		if movement.tween then
			pcall(function()
				movement.tween:Cancel()
				movement.tween:Destroy()
			end)
			movement.tween = nil
		end
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			pcall(function() humanoid:MoveTo(root.Position) end)
		end
	end

	local function ensureMarker()
		if movement.marker and movement.marker.Parent then
			return movement.marker
		end
		local marker = Instance.new("Part")
		marker.Name = "SmashHammerMarker"
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.4, 1.4, 1.4)
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(0, 200, 220)
		marker.Transparency = 1
		marker.Parent = workspace
		movement.marker = marker
		return marker
	end

	local function showMarker(position)
		if not FarmState.flags.ShowMarker then
			return
		end
		local marker = ensureMarker()
		marker.Position = position
		marker.Transparency = 0.25
	end

	local function hideMarker()
		if movement.marker then
			movement.marker.Transparency = 1
		end
	end

	onCleanup(function()
		if movement.tween then
			pcall(function() movement.tween:Cancel() end)
		end
		if movement.marker then
			pcall(function() movement.marker:Destroy() end)
			movement.marker = nil
		end
	end)

	local function walkTo(position, arrival, timeout, isCancelled)
		local _, humanoid, root = getCharacter()
		if not root then
			return false
		end
		local deadline = os.clock() + timeout
		local reached = false
		local finishedConnection = humanoid.MoveToFinished:Connect(function(done)
			reached = done
		end)
		local points = {}
		if FarmState.flags.UsePathfinding then
			local okPath, path = pcall(function()
				local created = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
				created:ComputeAsync(root.Position, position)
				return created
			end)
			if okPath and path and path.Status == Enum.PathStatus.Success then
				points = path:GetWaypoints()
			end
		end
		local result = false
		local index = 1
		local lastIssue = -100
		local lastAim = nil
		while os.clock() < deadline and not unloaded do
			local _, currentHumanoid, currentRoot = getCharacter()
			if not currentRoot or (isCancelled and isCancelled()) then
				break
			end
			if horizontalDistance(currentRoot.Position, position) <= arrival and math.abs(currentRoot.Position.Y - position.Y) < 12 then
				result = true
				break
			end
			local aim = position
			if #points > 0 then
				local waypoint = points[math.min(index, #points)]
				aim = waypoint.Position
				if horizontalDistance(currentRoot.Position, aim) < 3 and index < #points then
					index = index + 1
				end
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					currentHumanoid.Jump = true
				end
			end
			if aim ~= lastAim or os.clock() - lastIssue >= 1.5 then
				currentHumanoid:MoveTo(aim)
				lastIssue = os.clock()
				lastAim = aim
			end
			task.wait(0.1)
		end
		finishedConnection:Disconnect()
		if not result and not reached then
			releaseMovement()
		end
		return result
	end

	local function tweenTo(position, arrival, timeout, isCancelled)
		local deadline = os.clock() + timeout
		while os.clock() < deadline and not unloaded do
			local _, humanoid, root = getCharacter()
			if not root or (isCancelled and isCancelled()) then
				return false
			end
			local offset = position - root.Position
			local distance = offset.Magnitude
			if distance <= math.max(arrival, 0.75) then
				return true
			end
			local speed = math.max(humanoid.WalkSpeed, 1) * FarmState.numbers.TweenSpeed
			local stepDistance = math.min(distance, speed)
			local goal = root.Position + offset.Unit * stepDistance
			local tween = TweenService:Create(root, TweenInfo.new(stepDistance / speed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(goal) * root.CFrame.Rotation})
			movement.tween = tween
			local finished = false
			local completedConnection = tween.Completed:Connect(function()
				finished = true
			end)
			tween:Play()
			while not finished and os.clock() < deadline do
				if unloaded or not getCharacter() or (isCancelled and isCancelled()) then
					break
				end
				task.wait(0.03)
			end
			completedConnection:Disconnect()
			pcall(function()
				tween:Cancel()
				tween:Destroy()
			end)
			movement.tween = nil
			if not finished then
				return false
			end
		end
		return false
	end

	local function moveTo(position, options)
		options = options or {}
		local isCancelled = options.isCancelled
		local method = FarmState.selections.MovementMethod
		local arrival = options.arrival or FarmState.numbers.ArrivalDistance
		local timeout = options.timeout or FarmState.numbers.MoveTimeout
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		local reached = false
		local delayed = false
		if method == "Teleport" then
			root.CFrame = CFrame.new(position) * root.CFrame.Rotation
			reached = true
			delayed = true
		elseif method == "Tween" then
			reached = tweenTo(position, arrival, timeout * 3, isCancelled)
			delayed = reached
		else
			reached = walkTo(position, arrival, timeout, isCancelled)
			if not reached and not (isCancelled and isCancelled()) then
				reached = tweenTo(position, arrival, timeout * 3, isCancelled)
				delayed = reached
			end
		end
		if delayed then
			waitInterruptible(PostMoveDelay, isCancelled)
		end
		if options.job then
			options.job.lastWasMove = delayed
		end
		return reached
	end

	local function jobCancelled(job)
		return unloaded or job.cancelled or os.clock() > job.deadline or generation.ActionSequencer ~= job.generation or not getCharacter()
	end

	local function fireInJob(job, name, ...)
		local entry = RemoteSchema[name]
		local untilTime = os.clock() + (entry and entry.minInterval or 0) + 1
		while not gateReady(name) and os.clock() < untilTime do
			if jobCancelled(job) then
				return false
			end
			task.wait(0.05)
		end
		job.lastWasMove = false
		local ok = fire(name, ...)
		return ok
	end

	local function submitJob(job)
		if unloaded then
			return false
		end
		if running and running.owner == job.owner and running.key == job.key and not running.cancelled then
			return false
		end
		for _, queued in ipairs(queue) do
			if queued.owner == job.owner and queued.key == job.key then
				return false
			end
		end
		if job.priority == PriorityManual then
			for index = #queue, 1, -1 do
				if queue[index].priority == PriorityManual then
					table.remove(queue, index)
				end
			end
			if running and running.priority == PriorityManual then
				running.cancelled = true
			elseif running and running.priority < PriorityManual then
				running.cancelled = true
				if (running.requeues or 0) < 1 then
					table.insert(queue, {
						owner = running.owner,
						key = running.key,
						priority = running.priority,
						run = running.run,
						timeout = running.timeout,
						requeues = (running.requeues or 0) + 1
					})
				end
			end
		end
		table.insert(queue, job)
		return true
	end

	local function popJob()
		local bestIndex = nil
		for index, queued in ipairs(queue) do
			if not bestIndex or queued.priority > queue[bestIndex].priority then
				bestIndex = index
			end
		end
		if bestIndex then
			return table.remove(queue, bestIndex)
		end
		return nil
	end

	local function cancelManual()
		for index = #queue, 1, -1 do
			if queue[index].priority == PriorityManual then
				table.remove(queue, index)
			end
		end
		if running and running.priority == PriorityManual then
			running.cancelled = true
		end
		releaseMovement()
		hideMarker()
	end

	local function restoreOrigin()
		if not FarmState.flags.ReturnOrigin or sequencer.parked or LocalPlayer:GetAttribute("Bench") or not sequencer.origin then
			return
		end
		local _, _, root = getCharacter()
		if not root or horizontalDistance(root.Position, sequencer.origin) < 8 then
			return
		end
		moveTo(sequencer.origin, {isCancelled = function() return #queue > 0 end})
	end

	local function sequencerStep()
		if running then
			return
		end
		local job = popJob()
		if not job then
			if sequencer.busy and os.clock() - sequencer.idleSince >= 1.5 then
				sequencer.busy = false
				restoreOrigin()
			end
			return
		end
		if not sequencer.busy then
			sequencer.busy = true
			sequencer.parked = false
			local _, _, root = getCharacter()
			sequencer.origin = root and root.Position or nil
		end
		job.cancelled = false
		job.lastWasMove = false
		job.generation = generation.ActionSequencer
		job.deadline = os.clock() + (job.timeout or 60)
		running = job
		FarmState.currentAction = job.owner
		pcall(job.run, job)
		local ended = jobCancelled(job)
		running = nil
		FarmState.currentAction = "Idle"
		if job.park then
			sequencer.parked = true
		end
		if ended then
			releaseMovement()
			hideMarker()
		end
		sequencer.idleSince = os.clock()
		if not job.lastWasMove then
			waitInterruptible(ActionDelay)
		end
		sequencer.idleSince = os.clock()
	end

	onCleanup(function()
		queue = {}
		if running then
			running.cancelled = true
		end
	end)

	local function smashJob(job)
		local function cancelled()
			return jobCancelled(job)
		end
		if LocalPlayer:GetAttribute("Bench") then
			fireInJob(job, "LeaveBench")
			local limit = os.clock() + 3
			while LocalPlayer:GetAttribute("Bench") and os.clock() < limit and not cancelled() do
				task.wait(0.1)
			end
			if LocalPlayer:GetAttribute("Bench") then
				return
			end
		end
		local tape = getTape()
		if not tape then
			notifyOnce("tape_missing", "Smash", "Smash tape was not found in the current map")
			return
		end
		local _, humanoid, root = getCharacter()
		if not root then
			return
		end
		if not onTape(tape, root.Position) then
			local lift = tape.Size.Y / 2 + humanoid.HipHeight + root.Size.Y / 2
			if not moveTo(tape.Position + Vector3.new(0, lift, 0), {job = job, isCancelled = cancelled, arrival = 3}) then
				return
			end
		end
		local _, _, rootNow = getCharacter()
		if cancelled() or not rootNow or not onTape(tape, rootNow.Position) then
			return
		end
		if not fireInJob(job, "Smash") then
			return
		end
		smashState.lastFire = os.clock()
		local startLimit = os.clock() + 5
		while not LocalPlayer:GetAttribute("SmashClip") and os.clock() < startLimit and not cancelled() do
			task.wait(0.1)
		end
		local endLimit = os.clock() + 30
		while LocalPlayer:GetAttribute("SmashClip") and os.clock() < endLimit and not cancelled() do
			task.wait(0.1)
		end
		smashState.lastFinished = os.clock()
	end

	local function trainJob(job)
		local function cancelled()
			return jobCancelled(job)
		end
		local bench = chooseBench()
		if not bench then
			return
		end
		local current = LocalPlayer:GetAttribute("Bench")
		if current == bench.Id then
			job.park = true
			return
		end
		if current then
			fireInJob(job, "LeaveBench")
			local limit = os.clock() + 3
			while LocalPlayer:GetAttribute("Bench") and os.clock() < limit and not cancelled() do
				task.wait(0.1)
			end
			if LocalPlayer:GetAttribute("Bench") then
				return
			end
		end
		local _, _, root = getCharacter()
		if not root then
			return
		end
		local seatPosition = bench.Seat.Position
		if horizontalDistance(root.Position, seatPosition) > 2.5 then
			local target = Vector3.new(seatPosition.X, seatPosition.Y + 3, seatPosition.Z)
			if not moveTo(target, {job = job, isCancelled = cancelled, arrival = 2}) then
				return
			end
		end
		for _ = 1, 2 do
			if cancelled() then
				return
			end
			fireInJob(job, "EnterBench", bench.Id)
			local limit = os.clock() + 4
			while LocalPlayer:GetAttribute("Bench") ~= bench.Id and os.clock() < limit and not cancelled() do
				task.wait(0.1)
			end
			if LocalPlayer:GetAttribute("Bench") == bench.Id then
				job.park = true
				return
			end
		end
		benchBlacklist[bench.Id] = os.clock() + 60
		notifyOnce("bench_rejected_" .. bench.Id, "Training", "Bench " .. bench.Id .. " did not accept entry, trying another")
	end

	local function addCharacterAction(name, priority, timeout, canRun, run)
		table.insert(ActionList, {name = name, priority = priority, timeout = timeout, resources = {"character"}, canRun = canRun, run = run, lastSubmitted = 0})
	end

	local function addDirectAction(name, interval, canRun, run)
		table.insert(DirectActions, {name = name, interval = interval, resources = {}, canRun = canRun, run = run, last = 0})
	end

	addCharacterAction("AutoSmash", 20, 75, function()
		return getCharacter() ~= nil
			and not LocalPlayer:GetAttribute("SmashClip")
			and not isCarrying()
			and os.clock() - smashState.lastFinished >= FarmState.numbers.SmashInterval
			and os.clock() - smashState.lastFire >= GameData.Smash.Cooldown + 0.2
			and getTape() ~= nil
	end, smashJob)

	addCharacterAction("AutoTrain", 10, 45, function()
		if not getCharacter() or LocalPlayer:GetAttribute("SmashClip") or isCarrying() then
			return false
		end
		local bench = chooseBench()
		return bench ~= nil and LocalPlayer:GetAttribute("Bench") ~= bench.Id
	end, trainJob)

	local function orchestratorStep()
		if not getCharacter() then
			return
		end
		table.sort(ActionList, function(first, second)
			if first.priority ~= second.priority then
				return first.priority > second.priority
			end
			return first.lastSubmitted < second.lastSubmitted
		end)
		for _, action in ipairs(ActionList) do
			if isEnabled(action.name) then
				local okCan, can = pcall(action.canRun)
				if okCan and can then
					local submitted = submitJob({owner = action.name, key = action.name, priority = PriorityChain, run = action.run, timeout = action.timeout})
					if submitted then
						action.lastSubmitted = os.clock()
					end
				end
			end
		end
	end

	addDirectAction("AutoRepBoost", function() return RemoteSchema.RepBoostTap.minInterval end, function()
		local now = os.clock()
		for _, entry in ipairs(pendingRepBoosts) do
			if now >= entry.tapAt then
				return gateReady("RepBoostTap")
			end
		end
		return false
	end, function()
		local now = os.clock()
		for index, entry in ipairs(pendingRepBoosts) do
			if now >= entry.tapAt then
				table.remove(pendingRepBoosts, index)
				fire("RepBoostTap", entry.Id)
				return
			end
		end
	end)

	addDirectAction("AutoRebirth", function() return 1.5 end, function()
		if PlayerState.Rebirths == nil and LocalPlayer:GetAttribute("Rebirths") == nil then
			return false
		end
		local required = GameData.Rebirth.GetRequirement(getRebirths()).Level + FarmState.numbers.RebirthMargin
		return getLevel() >= required and gateReady("Rebirth")
	end, function()
		fire("Rebirth")
	end)

	addDirectAction("AutoBuyHammer", function() return 1 end, function()
		return nextHammer() ~= nil and gateReady("BuyHammer")
	end, function()
		local hammer = nextHammer()
		if hammer then
			fire("BuyHammer", hammer.Id)
		end
	end)

	local function nextClaim()
		local serverNow = workspace:GetServerTimeNow()
		local potion = PlayerState.FreePotion
		if type(potion) == "table" and potion.Waiting == true then
			return "ClaimFreePotion"
		end
		local daily = PlayerState.Daily
		local lastClaim = type(daily) == "table" and daily.Last or 0
		if lastClaim + GameData.Economy.DailyCooldown - serverNow <= 0 and petSpace(1) then
			return "ClaimDaily"
		end
		local joinTime = PlayerState.JoinTime
		if joinTime then
			local claimed = type(PlayerState.PlaytimeClaimed) == "table" and PlayerState.PlaytimeClaimed or {}
			for index, reward in ipairs(GameData.Economy.Playtime) do
				local done = claimed[index] or claimed[tostring(index)]
				if not done and joinTime + reward.Minutes * 60 - serverNow <= 0 and (reward.Kind ~= "Egg" or petSpace(1)) then
					return "ClaimPlaytime", index
				end
			end
		end
		return nil
	end

	addDirectAction("AutoClaim", function() return 1.5 end, function()
		local name = nextClaim()
		return name ~= nil and gateReady(name)
	end, function()
		local name, index = nextClaim()
		if name == "ClaimPlaytime" then
			fire(name, index)
		elseif name then
			fire(name)
		end
	end)

	local function selectedEgg()
		local id = FarmState.selections.Egg
		return id and GameData.EggById[id] or nil
	end

	addDirectAction("AutoHatch", function()
		return math.max(FarmState.numbers.HatchDelay, RemoteSchema.HatchEgg.minInterval)
	end, function()
		local row = selectedEgg()
		local wins = getWins()
		local count = FarmState.selections.HatchCount
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		return row ~= nil
			and wins ~= nil
			and row.Currency == "Wins"
			and row.Price ~= nil
			and worldOpen(row.World)
			and wins >= row.Price * count
			and petSpace(count)
			and not (playerGui and playerGui:FindFirstChild("HatchUI"))
			and gateReady("HatchEgg")
	end, function()
		local row = selectedEgg()
		if row then
			fire("HatchEgg", row.Id, FarmState.selections.HatchCount)
		end
	end)

	addDirectAction("AutoEquipPets", function() return 3 end, function()
		return petCount() > 0 and petCount() ~= equipState.petSignature and gateReady("PetAction")
	end, function()
		equipState.petSignature = petCount()
		fire("PetAction", "EquipBest")
	end)

	local function ownsAura(row)
		if row.Gamepass then
			return type(PlayerState.Passes) == "table" and PlayerState.Passes[row.Gamepass] == true
		end
		return type(PlayerState.OwnedAuras) == "table" and PlayerState.OwnedAuras[tostring(row.Id)] == true
	end

	local function bestOwnedAura()
		local best = nil
		for _, row in ipairs(GameData.Auras) do
			if not row.AddOn and ownsAura(row) and (not best or row.Bonus > best.Bonus) then
				best = row
			end
		end
		return best
	end

	local function equippedAura()
		return tonumber(LocalPlayer:GetAttribute("Aura")) or tonumber(PlayerState.EquippedAura) or 0
	end

	addDirectAction("AutoEquipAura", function() return 3 end, function()
		local best = bestOwnedAura()
		return best ~= nil and equippedAura() ~= best.Id and gateReady("EquipAura")
	end, function()
		local best = bestOwnedAura()
		if best then
			fire("EquipAura", best.Id)
		end
	end)

	addDirectAction("AutoSwing", function()
		return math.max(FarmState.numbers.SwingDelay, GameData.Training.Cooldown + 0.02)
	end, function()
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		return getCharacter() ~= nil
			and not LocalPlayer:GetAttribute("Bench")
			and not LocalPlayer:GetAttribute("SmashClip")
			and not isCarrying()
			and not (playerGui and playerGui:FindFirstChild("HatchUI"))
			and os.clock() - smashState.lastFire >= GameData.Smash.Cooldown + 0.2
			and gateReady("Train")
	end, function()
		fire("Train")
	end)

	local function directFireStep()
		for _, action in ipairs(DirectActions) do
			if isEnabled(action.name) and os.clock() - action.last >= action.interval() then
				local okCan, can = pcall(action.canRun)
				if okCan and can then
					action.last = os.clock()
					pcall(action.run)
				end
			end
		end
	end

	local SettingCategories = {Popup = "BuyPopups", Shake = "Shake", OthersFX = "OthersFX"}

	local function getDataController()
		if dataControllerCache then
			return dataControllerCache
		end
		local module = resolve(LocalPlayer, "PlayerScripts", "ClientControllers", "DataController")
		if not module then
			return nil
		end
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then
			dataControllerCache = result
		end
		return dataControllerCache
	end

	local function currentSetting(key)
		local settings = nil
		local dataController = getDataController()
		if dataController and type(dataController.State) == "table" then
			settings = dataController.State.Settings
		end
		settings = settings or PlayerState.Settings
		local value = type(settings) == "table" and settings[key] or nil
		if value == nil then
			value = GameData.Inferred.SettingEnabledValue
		end
		return value
	end

	local function applyGameSetting(key, value)
		local ok = fire("SetSetting", key, value)
		if not ok then
			return false
		end
		pcall(function()
			local dataController = getDataController()
			if dataController and type(dataController.State) == "table" and type(dataController.State.Settings) == "table" then
				dataController.State.Settings[key] = value
				dataController.Set("Settings", dataController.State.Settings)
			end
		end)
		return true
	end

	onCleanup(function()
		task.spawn(function()
			for category, key in pairs(SettingCategories) do
				if animState.applied[category] then
					for _ = 1, 8 do
						if applyGameSetting(key, animState.originals[category]) then
							break
						end
						task.wait(0.4)
					end
				end
			end
		end)
	end)

	local function tapHatch(ui)
		local tapButton = ui:FindFirstChild(GameData.Animations.Hatch.Button)
		if not tapButton then
			return false
		end
		if typeof(getconnections) == "function" then
			local okList, list = pcall(getconnections, tapButton.Activated)
			if okList and type(list) == "table" and #list > 0 then
				for _, info in ipairs(list) do
					pcall(function() info:Fire() end)
				end
				return true
			end
		end
		return pcall(function()
			local manager = game:GetService("VirtualInputManager")
			manager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
			task.wait(0.03)
			manager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
	end

	local function animationStep()
		for category, key in pairs(SettingCategories) do
			local want = FarmState.AnimSkip[category] == true
			if want ~= animState.applied[category] then
				if want then
					if animState.originals[category] == nil then
						animState.originals[category] = currentSetting(key)
					end
					if applyGameSetting(key, false) then
						animState.applied[category] = true
						animState.skipped = animState.skipped + 1
						animState.last = GameData.Animations[category].Category
					end
				elseif applyGameSetting(key, animState.originals[category]) then
					animState.applied[category] = false
					animState.originals[category] = nil
				end
			end
		end
		local handled = 0
		for index = #animState.queue, 1, -1 do
			local ui = animState.queue[index]
			if not ui.Parent then
				table.remove(animState.queue, index)
			elseif FarmState.AnimSkip.Hatch and handled < 3 and os.clock() - animState.lastTap >= 0.12 then
				local taps = animState.taps[ui] or 0
				if taps < 25 then
					if taps == 0 then
						animState.skipped = animState.skipped + 1
						animState.last = GameData.Animations.Hatch.Category
					end
					if tapHatch(ui) then
						animState.taps[ui] = taps + 1
						animState.lastTap = os.clock()
					else
						notifyOnce("hatch_skip_unavailable", "Animations", "Unverified: needs more data (no tap method available)")
						animState.taps[ui] = 25
					end
					handled = handled + 1
				end
			end
		end
	end

	local function applyCharacterProperties()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local wantSpeed = FarmState.flags.WalkSpeedOverride and FarmState.numbers.WalkSpeedValue or nil
		local locked = LocalPlayer:GetAttribute("SmashClip") or LocalPlayer:GetAttribute("Bench")
		if wantSpeed and not locked then
			if characterOriginals[humanoid] == nil then
				characterOriginals[humanoid] = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= wantSpeed then
				humanoid.WalkSpeed = wantSpeed
			end
		elseif not wantSpeed and characterOriginals[humanoid] ~= nil then
			humanoid.WalkSpeed = characterOriginals[humanoid]
			characterOriginals[humanoid] = nil
		end
	end

	onCleanup(function()
		local _, humanoid = getCharacter()
		if humanoid and characterOriginals[humanoid] ~= nil then
			humanoid.WalkSpeed = characterOriginals[humanoid]
			characterOriginals[humanoid] = nil
		end
	end)

	local function animationText()
		local active = {}
		for category, enabled in pairs(FarmState.AnimSkip) do
			if enabled then
				table.insert(active, category)
			end
		end
		table.sort(active)
		return "Active skips: " .. (#active > 0 and table.concat(active, ", ") or "none") .. "\nSequences skipped: " .. animState.skipped .. "\nLast category skipped: " .. animState.last
	end

	local function rebuildStatistics()
		local leaderLines = {}
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("ValueBase") then
					local okValue, value = pcall(function() return child.Value end)
					if okValue then
						table.insert(leaderLines, {child.Name, formatValue(value)})
					end
				end
			end
		end
		table.sort(leaderLines, function(first, second) return first[1]:lower() < second[1]:lower() end)
		local leaderText = {}
		for _, row in ipairs(leaderLines) do
			table.insert(leaderText, row[1] .. ": " .. row[2])
		end
		local attributeLines = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeLines, {name, formatValue(value)})
		end
		table.sort(attributeLines, function(first, second) return first[1]:lower() < second[1]:lower() end)
		local attributeText = {}
		for _, row in ipairs(attributeLines) do
			table.insert(attributeText, row[1] .. ": " .. row[2])
		end
		if paragraphs.Leaderstats then
			paragraphs.Leaderstats:SetContent(#leaderText > 0 and table.concat(leaderText, "\n") or "No data")
		end
		if paragraphs.Attributes then
			paragraphs.Attributes:SetContent(#attributeText > 0 and table.concat(attributeText, "\n") or "No data")
		end
	end

	local function disconnectStatistics()
		for _, connection in ipairs(statsState.connections) do
			pcall(function() connection:Disconnect() end)
		end
		statsState.connections = {}
	end

	local function attachStat(child)
		if child:IsA("ValueBase") then
			table.insert(statsState.connections, child.Changed:Connect(function()
				statsState.dirty = true
			end))
		end
	end

	local function bindLeaderstats(folder)
		if statsState.folder == folder then
			return
		end
		disconnectStatistics()
		statsState.folder = folder
		for _, child in ipairs(folder:GetChildren()) do
			attachStat(child)
		end
		table.insert(statsState.connections, folder.ChildAdded:Connect(function(child)
			attachStat(child)
			statsState.dirty = true
		end))
		table.insert(statsState.connections, folder.ChildRemoved:Connect(function()
			statsState.dirty = true
		end))
		statsState.dirty = true
	end

	onCleanup(disconnectStatistics)

	local function connectRemote(name, handler)
		task.spawn(function()
			local folder = ReplicatedStorage:WaitForChild("Remotes", 15)
			local remote = folder and folder:WaitForChild(name, 10)
			if remote and not unloaded then
				track(remote.OnClientEvent:Connect(handler))
			end
		end)
	end

	local function startState()
		connectRemote("DataUpdate", function(delta)
			if type(delta) == "table" then
				for key, value in pairs(delta) do
					PlayerState[key] = value
				end
				statsState.dirty = true
			end
		end)
		connectRemote("TrainResult", function(_, power, total)
			if type(power) == "number" then
				PlayerState.Power = power
			end
			if type(total) == "number" then
				PlayerState.TotalPower = total
			end
		end)
		connectRemote("RepBoost", function(kind, payload)
			if kind == "Show" and type(payload) == "table" and type(payload.Id) == "number" then
				local paid = false
				for _, choice in ipairs(GameData.Training.RepBoost.Choices) do
					if choice.Mult == payload.Mult and choice.Paid then
						paid = true
					end
				end
				if not paid then
					table.insert(pendingRepBoosts, {Id = payload.Id, tapAt = os.clock() + 0.4, expires = os.clock() + (tonumber(payload.Life) or 10)})
				end
			elseif kind == "Taken" or kind == "Hide" then
				for index = #pendingRepBoosts, 1, -1 do
					if pendingRepBoosts[index].Id == payload then
						table.remove(pendingRepBoosts, index)
					end
				end
			end
		end)
		task.spawn(function()
			local folder = ReplicatedStorage:WaitForChild("Remotes", 15)
			if not folder then
				return
			end
			for _ = 1, 5 do
				if unloaded then
					return
				end
				local ok, data = fire("GetData")
				if ok and type(data) == "table" then
					for key, value in pairs(data) do
						if PlayerState[key] == nil then
							PlayerState[key] = value
						end
					end
					statsState.dirty = true
					return
				end
				task.wait(2.2)
			end
		end)
	end

	local function startListeners()
		track(LocalPlayer.AttributeChanged:Connect(function()
			statsState.dirty = true
		end))
		track(LocalPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				bindLeaderstats(child)
			end
		end))
		task.spawn(function()
			local folder = LocalPlayer:WaitForChild("leaderstats", 30)
			if folder and not unloaded then
				bindLeaderstats(folder)
			end
		end)
		track(workspace.ChildAdded:Connect(function(child)
			if table.find(GameData.Zones.MapNames, child.Name) then
				benchDirty = true
			end
		end))
		track(LocalPlayer:GetAttributeChangedSignal("World"):Connect(function()
			benchDirty = true
		end))
		track(LocalPlayer.CharacterAdded:Connect(function()
			benchBlacklist = {}
			benchDirty = true
		end))
		track(UserInputService.InputBegan:Connect(handleClickDestination))
		task.spawn(function()
			local playerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
			if not playerGui or unloaded then
				return
			end
			for _, child in ipairs(playerGui:GetChildren()) do
				if child.Name == GameData.Animations.Hatch.Gui then
					table.insert(animState.queue, child)
				end
			end
			track(playerGui.ChildAdded:Connect(function(child)
				if child.Name == GameData.Animations.Hatch.Gui then
					table.insert(animState.queue, child)
				end
			end))
		end)
		pcall(function()
			local virtualUser = game:GetService("VirtualUser")
			track(LocalPlayer.Idled:Connect(function()
				if FarmState.flags.AntiAFK then
					pcall(function()
						virtualUser:CaptureController()
						virtualUser:ClickButton2(Vector2.new())
					end)
				end
			end))
		end)
	end

	local function housekeepingStep()
		local now = os.clock()
		for index = #pendingRepBoosts, 1, -1 do
			if pendingRepBoosts[index].expires < now then
				table.remove(pendingRepBoosts, index)
			end
		end
		if not FarmState.flags.ClickDestination then
			for index = #queue, 1, -1 do
				if queue[index].owner == "ManualClick" then
					table.remove(queue, index)
				end
			end
			if running and running.owner == "ManualClick" then
				running.cancelled = true
			end
		end
		for benchId, untilTime in pairs(benchBlacklist) do
			if untilTime < now then
				benchBlacklist[benchId] = nil
			end
		end
	end

	local function refreshPanels()
		local updates = {
			FarmStatus = farmText,
			TrainingStatus = trainingText,
			ShopStatus = shopText,
			NextGoal = nextGoalText,
			PortalInfo = portalText,
			AnimationStatus = animationText,
			RarityPreview = rarityText
		}
		for key, builder in pairs(updates) do
			local controller = paragraphs[key]
			if controller then
				local ok, text = pcall(builder)
				if ok and type(text) == "string" and text ~= "" then
					controller:SetContent(text)
				end
			end
		end
	end

	local function startLoops()
		setLoop("FarmOrchestrator", nil, function() return 0.3 end, orchestratorStep)
		setLoop("ActionSequencer", nil, function() return 0.1 end, sequencerStep)
		setLoop("DirectFire", nil, function() return 0.15 end, directFireStep)
		setLoop("AnimationSkip", nil, function() return 0.2 end, animationStep)
		setLoop("CharacterController", nil, function() return 0.25 end, applyCharacterProperties)
		setLoop("Housekeeping", nil, function() return 0.5 end, housekeepingStep)
		setLoop("StatusPanels", nil, function() return 1 end, refreshPanels)
		setLoop("StatisticsRefresh", function() return statsState.dirty end, function() return 0.75 end, function()
			statsState.dirty = false
			rebuildStatistics()
		end)
	end

	local function stopAll()
		for _, toggle in ipairs(automationToggles) do
			pcall(function() toggle:Set(false) end)
		end
		FarmState.flags = {ShowMarker = FarmState.flags.ShowMarker, ReturnOrigin = FarmState.flags.ReturnOrigin, AntiAFK = FarmState.flags.AntiAFK, ClickDestination = FarmState.flags.ClickDestination, UsePathfinding = FarmState.flags.UsePathfinding, WalkSpeedOverride = FarmState.flags.WalkSpeedOverride}
		FarmState.chainFlags = {}
		queue = {}
		pendingRepBoosts = {}
		if running then
			running.cancelled = true
		end
		releaseMovement()
		hideMarker()
		startLoops()
	end

	local buttonTimes = {}

	local function debounced(name, fn)
		return function()
			if os.clock() - (buttonTimes[name] or 0) < 0.7 then
				return
			end
			buttonTimes[name] = os.clock()
			local ok, err = pcall(fn)
			if not ok then
				notify("Error", tostring(err))
			end
		end
	end

	local function submitRemoteJob(owner, run)
		return submitJob({owner = owner, key = owner, priority = PriorityChain, timeout = 20, run = run})
	end

	local function stationNames()
		local names = {}
		for _, row in ipairs(GameData.Training.Stations) do
			table.insert(names, row.Name)
		end
		return names
	end

	local function buildTabs()
		local TabHost = Window or Gui

		local function newTab(name, expanded)
			local tab = TabHost:CreateTab({Name = name, Expanded = expanded})
			table.insert(Handle.Tabs, tab)
			if not Handle.Tab then
				Handle.Tab = tab
			end
			return tab
		end

		local function addSection(tab, name, description)
			tab:CreateSection({Name = name, Description = description, Expanded = true})
		end

		local function addToggle(tab, config)
			local object = tab:CreateToggle({
				Name = config.Name,
				Description = config.Description,
				Flag = FlagPrefix .. config.Flag,
				CurrentValue = config.Default or false,
				Callback = function(state)
					config.Apply(state)
				end
			})
			if config.Automation then
				table.insert(automationToggles, object)
			end
			return object
		end

		local function addFlagToggle(tab, name, description, flagKey, automation, default)
			return addToggle(tab, {
				Name = name,
				Description = description,
				Flag = flagKey,
				Default = default,
				Automation = automation,
				Apply = function(state)
					FarmState.flags[flagKey] = state and true or nil
					if default and not state then
						FarmState.flags[flagKey] = false
					end
				end
			})
		end

		local function addSlider(tab, name, description, flag, minValue, maxValue, increment, default, suffix, store)
			return tab:CreateSlider({
				Name = name,
				Description = description,
				Flag = FlagPrefix .. flag,
				Range = {minValue, maxValue},
				Increment = increment,
				CurrentValue = default,
				Suffix = suffix or "",
				Callback = function(value)
					store(value)
				end
			})
		end

		local function addDropdown(tab, name, description, flag, options, default, apply)
			local object = tab:CreateDropdown({
				Name = name,
				Description = description,
				Flag = FlagPrefix .. flag,
				Options = options,
				CurrentOption = default,
				MultipleOptions = false,
				Callback = function(option)
					apply(option)
				end
			})
			local okState, initial = pcall(function() return object.State() end)
			if okState and type(initial) == "string" then
				pcall(apply, initial)
			end
			return object
		end

		local function addParagraph(tab, key, title, content)
			local _, _, _, controller = tab:CreateParagraph({Title = title, Content = content})
			paragraphs[key] = controller
			return controller
		end

		local function addUnverified(tab, name, description)
			tab:CreateButton({
				Name = name,
				Description = description,
				Interact = "Check",
				Callback = debounced(name, function()
					notify("Unverified", "Unverified: needs more data")
				end)
			})
		end

		local statsTab = newTab("Statistics", true)
		addSection(statsTab, "Live Stats", "Read-only")
		addParagraph(statsTab, "Leaderstats", "Leaderstats", "No data")
		addParagraph(statsTab, "Attributes", "Player Attributes", "No data")

		local farmTab = newTab("Auto Farm", true)
		addSection(farmTab, "Master", "Follows the earn, spend, unlock, rebirth chain")
		local masterToggle = farmTab:CreateToggle({
			Name = "Auto Progress",
			Description = "Enables smash, train, rep boost, hammer, reward, pet, aura and rebirth actions together in game order",
			Flag = FlagPrefix .. "AutoProgress",
			CurrentValue = false,
			Callback = function(state)
				for _, name in ipairs(ChainMembers) do
					FarmState.chainFlags[name] = state and true or nil
				end
			end
		})
		table.insert(automationToggles, masterToggle)
		addSection(farmTab, "Automations", "Each toggle only sets its flag")
		addFlagToggle(farmTab, "Auto Smash", "Walks to the smash tape and fires Smash, then waits for the cinematic to finish (ActionController smash)", "AutoSmash", true)
		addFlagToggle(farmTab, "Auto Train On Bench", "Moves to the best unlocked bench and fires EnterBench (ActionController scan)", "AutoTrain", true)
		addFlagToggle(farmTab, "Auto Swing", "Fires Train while off bench, no movement (ActionController swing)", "AutoSwing", true)
		addFlagToggle(farmTab, "Auto Rep Boost", "Taps free Rep Boost popups only, never the paid x100 (RepBoostController)", "AutoRepBoost", true)
		addSection(farmTab, "Timing", "Intervals")
		addSlider(farmTab, "Smash Interval", "Seconds between finished smashes and the next one", "SmashInterval", 4, 120, 1, 20, "s", function(value)
			FarmState.numbers.SmashInterval = value
		end)
		addSlider(farmTab, "Swing Delay", "Seconds between Train fires, never below the game cooldown", "SwingDelay", 0.32, 2, 0.01, 0.35, "s", function(value)
			FarmState.numbers.SwingDelay = value
		end)
		local trainOptions = {"Best Available"}
		for _, name in ipairs(stationNames()) do
			table.insert(trainOptions, name)
		end
		addDropdown(farmTab, "Train Target", "Bench zone to use, only unlocked zones of the current world are chosen", "TrainTarget", trainOptions, "Best Available", function(option)
			FarmState.selections.TrainTarget = option
		end)
		addParagraph(farmTab, "FarmStatus", "Farm Status", "No data")
		addParagraph(farmTab, "TrainingStatus", "Training Status", "No data")

		local progressTab = newTab("Rebirth and Progress", false)
		addSection(progressTab, "Progress", "Rebirth, hammers and rewards")
		addFlagToggle(progressTab, "Auto Rebirth", "Fires Rebirth when the level requirement from RebirthConfig is met. Resets Power and Level, keeps Wins, hammers and pets", "AutoRebirth", true)
		addSlider(progressTab, "Rebirth Level Margin", "Extra levels above the requirement before rebirthing", "RebirthMargin", 0, 20, 1, 0, "", function(value)
			FarmState.numbers.RebirthMargin = value
		end)
		addFlagToggle(progressTab, "Auto Buy Hammer", "Buys the next hammer in order when Wins and world requirements are met (BuyNotify affordable)", "AutoBuyHammer", true)
		addFlagToggle(progressTab, "Auto Claim Rewards", "Claims free potion, daily and playtime rewards when ready and pet storage has room", "AutoClaim", true)
		progressTab:CreateButton({
			Name = "Rebirth Now",
			Description = "Submits a rebirth job after confirmation. Requires the level from GameData",
			Interact = "Rebirth",
			Callback = debounced("RebirthNow", function()
				Notifier:ConfirmationAction({
					Title = "Rebirth",
					Message = "Reset Power and Level and rebirth now?",
					ConfirmText = "Rebirth",
					CancelText = "Cancel",
					OnConfirm = function()
						submitRemoteJob("ManualRebirth", function(job)
							if getLevel() >= GameData.Rebirth.GetRequirement(getRebirths()).Level then
								fireInJob(job, "Rebirth")
							else
								notify("Rebirth", "Level requirement not met")
							end
						end)
					end
				})
			end)
		})
		progressTab:CreateButton({
			Name = "Buy Next Hammer",
			Description = "Submits a job that buys the next affordable hammer",
			Interact = "Buy",
			Callback = debounced("BuyNextHammer", function()
				submitRemoteJob("ManualBuyHammer", function(job)
					local hammer = nextHammer()
					if hammer then
						fireInJob(job, "BuyHammer", hammer.Id)
					else
						notify("Hammer", "No affordable hammer right now")
					end
				end)
			end)
		})
		progressTab:CreateButton({
			Name = "Claim Available Rewards",
			Description = "Submits a job that claims one ready reward",
			Interact = "Claim",
			Callback = debounced("ClaimNow", function()
				submitRemoteJob("ManualClaim", function(job)
					local name, index = nextClaim()
					if name == "ClaimPlaytime" then
						fireInJob(job, name, index)
					elseif name then
						fireInJob(job, name)
					else
						notify("Rewards", "Nothing ready to claim")
					end
				end)
			end)
		})
		addParagraph(progressTab, "NextGoal", "Next Goal", "No data")
		addParagraph(progressTab, "PortalInfo", "World Gates", "No data")

		local shopTab = newTab("Shop and Eggs", false)
		addSection(shopTab, "Eggs", "Only Wins eggs are hatched")
		local eggOptions = {}
		local eggLabelToId = {}
		for _, row in ipairs(GameData.Eggs) do
			if row.Currency == "Wins" then
				local label = row.Name .. " [" .. row.Id .. "]"
				table.insert(eggOptions, label)
				eggLabelToId[label] = row.Id
			end
		end
		addDropdown(shopTab, "Egg", "Egg to hatch, price from PetConfig", "Egg", eggOptions, eggOptions[1], function(option)
			FarmState.selections.Egg = eggLabelToId[option]
		end)
		addDropdown(shopTab, "Hatch Count", "Eggs per hatch from PetConfig HatchCounts", "HatchCount", {"1", "3", "8"}, "1", function(option)
			FarmState.selections.HatchCount = tonumber(option) or 1
		end)
		addFlagToggle(shopTab, "Auto Hatch", "Hatches the selected egg when Wins, world and storage allow. A hatch screen needs the Animations skip or a manual tap", "AutoHatch", true)
		addSlider(shopTab, "Hatch Delay", "Seconds between hatch attempts", "HatchDelay", 1, 10, 0.5, 1.5, "s", function(value)
			FarmState.numbers.HatchDelay = value
		end)
		addSection(shopTab, "Pets and Auras", "Equip rules")
		addFlagToggle(shopTab, "Auto Equip Best Pets", "Fires PetAction EquipBest when the pet count changes", "AutoEquipPets", true)
		addFlagToggle(shopTab, "Auto Equip Best Aura", "Equips the highest owned aura bonus", "AutoEquipAura", true)
		addDropdown(shopTab, "Minimum Rarity", "Pets below this rarity count as delete candidates, compared by RarityOrder position", "MinRarity", GameData.RarityOrder, GameData.RarityOrder[1], function(option)
			FarmState.selections.MinRarity = option
		end)
		shopTab:CreateButton({
			Name = "Equip Best Pets Now",
			Description = "Submits a job that fires PetAction EquipBest",
			Interact = "Equip",
			Callback = debounced("EquipBestNow", function()
				submitRemoteJob("ManualEquipBest", function(job)
					fireInJob(job, "PetAction", "EquipBest")
				end)
			end)
		})
		addParagraph(shopTab, "ShopStatus", "Shop Status", "No data")
		addParagraph(shopTab, "RarityPreview", "Delete Preview", "No data")

		local animationTab = newTab("Animations", false)
		addSection(animationTab, "Skips", "Only verified methods")
		local function addAnimToggle(name, description, key)
			local object = addToggle(animationTab, {
				Name = name,
				Description = description,
				Flag = "Anim" .. key,
				Default = false,
				Apply = function(state)
					FarmState.AnimSkip[key] = state and true or false
				end
			})
			table.insert(animationToggles, object)
		end
		addAnimToggle("Skip Hatch Animation", "Fast Forward by tapping HatchUI Tap (EggController). Rewards are granted at HatchEgg, the server does not wait. Needs getconnections or key input", "Hatch")
		addAnimToggle("Skip Buy And Rebirth Pop-ups", "Game Setting BuyPopups = false (BuyNotify pump, SettingsController). Original value restored when turned off", "Popup")
		addAnimToggle("Skip Camera Shake", "Game Setting Shake = false (SettingsController). Original value restored when turned off", "Shake")
		addAnimToggle("Skip Other Players Effects", "Game Setting OthersFX = false (SettingsController). Original value restored when turned off", "OthersFX")
		animationTab:CreateButton({
			Name = "Restore Animations",
			Description = "Turns every skip off and restores the original game settings",
			Interact = "Restore",
			Callback = debounced("RestoreAnimations", function()
				for _, object in ipairs(animationToggles) do
					pcall(function() object:Set(false) end)
				end
			end)
		})
		addParagraph(animationTab, "AnimationStatus", "Animation Status", "No data")

		local teleportTab = newTab("Teleport", false)
		addSection(teleportTab, "Movement", "All movement runs through one engine")
		addDropdown(teleportTab, "Movement Method", "Click To Move walks, Teleport is instant, Tween glides. Speed follows the live WalkSpeed", "MovementMethod", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(option)
			FarmState.selections.MovementMethod = option
		end)
		addToggle(teleportTab, {
			Name = "Click Destination",
			Description = "Next screen click or tap moves the character there. Off by default so game clicks stay normal",
			Flag = "ClickDestination",
			Default = false,
			Apply = function(state)
				FarmState.flags.ClickDestination = state and true or nil
			end
		})
		addToggle(teleportTab, {
			Name = "Show Destination Marker",
			Description = "Shows a marker at the destination until the movement finishes",
			Flag = "ShowMarker",
			Default = true,
			Apply = function(state)
				FarmState.flags.ShowMarker = state and true or false
			end
		})
		addToggle(teleportTab, {
			Name = "Use Pathfinding",
			Description = "Click To Move follows PathfindingService waypoints",
			Flag = "UsePathfinding",
			Default = false,
			Apply = function(state)
				FarmState.flags.UsePathfinding = state and true or nil
			end
		})
		addSlider(teleportTab, "Tween Speed Multiplier", "Multiplies the current WalkSpeed for Tween moves", "TweenSpeed", 0.25, 4, 0.05, 1, "x", function(value)
			FarmState.numbers.TweenSpeed = value
		end)
		addSlider(teleportTab, "Arrival Distance", "Studs from the target that count as arrived", "ArrivalDistance", 1, 15, 0.5, 4, "", function(value)
			FarmState.numbers.ArrivalDistance = value
		end)
		addSlider(teleportTab, "Move Timeout", "Seconds before a walk falls back to Tween", "MoveTimeout", 5, 60, 1, 20, "s", function(value)
			FarmState.numbers.MoveTimeout = value
		end)
		addSection(teleportTab, "Targets", "Verified locations only")
		local teleportOptions = {"Smash Tape", "Best Training Bench"}
		for _, name in ipairs(stationNames()) do
			table.insert(teleportOptions, name)
		end
		addDropdown(teleportTab, "Teleport Target", "Smash tape or a training bench found in the loaded map", "TeleportTarget", teleportOptions, "Smash Tape", function(option)
			FarmState.selections.TeleportTarget = option
		end)
		teleportTab:CreateButton({
			Name = "Move To Selected",
			Description = "Submits a manual movement job to the selected target",
			Interact = "Move",
			Callback = debounced("MoveSelected", function()
				local position = resolveTeleportTarget(FarmState.selections.TeleportTarget)
				if position then
					submitMoveJob("MoveToSelected", FarmState.selections.TeleportTarget, position)
				else
					notify("Teleport", "Target not found in the loaded map")
				end
			end)
		})
		teleportTab:CreateButton({
			Name = "Cancel Movement",
			Description = "Cancels only the manual movement job and the current manual movement",
			Interact = "Cancel",
			Callback = debounced("CancelMovement", cancelManual)
		})
		addSection(teleportTab, "Worlds", "WorldTravel parameters verified, server rules unverified")
		addDropdown(teleportTab, "World", "World id from WorldsConfig", "WorldTravel", {"World 1", "World 2", "World 3", "World 4"}, "World 1", function(option)
			FarmState.selections.WorldTravel = tonumber(option:match("%d+")) or 1
		end)
		teleportTab:CreateButton({
			Name = "Travel To World",
			Description = "Fires WorldTravel after confirmation when the world requirement is met",
			Interact = "Travel",
			Callback = debounced("TravelWorld", function()
				local world = FarmState.selections.WorldTravel
				if not worldOpen(world) then
					notify("World", "World " .. world .. " is not unlocked")
					return
				end
				Notifier:ConfirmationAction({
					Title = "Travel",
					Message = "Travel to world " .. world .. "?",
					ConfirmText = "Travel",
					CancelText = "Cancel",
					OnConfirm = function()
						submitRemoteJob("ManualTravel", function(job)
							fireInJob(job, "WorldTravel", world)
						end)
					end
				})
			end)
		})

		local utilsTab = newTab("Utils", false)
		addSection(utilsTab, "Control", "Safety and utilities")
		utilsTab:CreateButton({
			Name = "Stop All Automation",
			Description = "Turns every automation off, clears queued jobs and restarts the loops. Animation skips are not changed",
			Interact = "Stop",
			Callback = debounced("StopAll", stopAll)
		})
		addToggle(utilsTab, {
			Name = "Anti AFK",
			Description = "Prevents the idle kick using VirtualUser when available",
			Flag = "AntiAFK",
			Default = false,
			Apply = function(state)
				FarmState.flags.AntiAFK = state and true or nil
			end
		})
		addToggle(utilsTab, {
			Name = "Return To Origin",
			Description = "After the queue is idle the character returns to where the first job started",
			Flag = "ReturnOrigin",
			Default = true,
			Apply = function(state)
				FarmState.flags.ReturnOrigin = state and true or false
			end
		})
		addToggle(utilsTab, {
			Name = "WalkSpeed Override",
			Description = "Applies the slider speed while not benched or smashing. Original speed is restored when off",
			Flag = "WalkSpeedOverride",
			Default = false,
			Apply = function(state)
				FarmState.flags.WalkSpeedOverride = state and true or nil
			end
		})
		addSlider(utilsTab, "WalkSpeed Value", "Speed used by the override", "WalkSpeedValue", 16, 120, 1, 33, "", function(value)
			FarmState.numbers.WalkSpeedValue = value
		end)

		local experimentalTab = newTab("Experimental", false)
		addSection(experimentalTab, "Unverified", "Warning: parameters or server rules are not fully verified")
		addUnverified(experimentalTab, "Delete Pets Below Rarity", "Warning: PetAction DeleteMany key shape is not verified, so nothing is fired")
		addUnverified(experimentalTab, "Portal Quest Helper", "Warning: PortalAction needs distance and stage rules that are not verified, so nothing is fired")
		addUnverified(experimentalTab, "Fuse Pets", "Warning: failed fuses destroy pets and the owned count rule is not verified, so nothing is fired")
	end

	local function startHealthCheck()
		task.spawn(function()
			local folder = ReplicatedStorage:WaitForChild("Remotes", 15)
			local found = 0
			local missing = {}
			local total = 0
			for name in pairs(RemoteSchema) do
				total = total + 1
				if folder and folder:FindFirstChild(name) then
					found = found + 1
				else
					table.insert(missing, name)
				end
			end
			table.sort(missing)
			local text = found .. " of " .. total .. " remotes found"
			if #missing > 0 then
				text = text .. ". Missing: " .. table.concat(missing, ", ", 1, math.min(3, #missing))
			end
			notify("Startup Check", text, 5)
		end)
	end

	local startupErrors = {}

	local function runStep(name, step)
		local ok, err = pcall(step)
		if not ok then
			table.insert(startupErrors, name .. ": " .. tostring(err))
		end
	end

	runStep("GameData", fillGameData)
	runStep("State", startState)
	runStep("Listeners", startListeners)
	runStep("Loops", startLoops)
	runStep("Tabs", buildTabs)
	runStep("Health", startHealthCheck)
	if #startupErrors > 0 then
		notify("Setup Error", startupErrors[1], 6)
	end

	return Handle
end

return Framework