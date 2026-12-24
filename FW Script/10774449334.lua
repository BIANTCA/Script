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
	local Camera = Workspace.CurrentCamera

	local ActionDelay = 1
	local PostMoveDelay = 1
	local InvokeTimeout = 5
	local JobTimeout = 60
	local StallTimeout = 8
	local BlacklistTime = 30
	local MaxStepAttempts = 2

	local Handle = {}
	Handle.Tabs = {}
	Handle.Unloaded = false

	local cleanupList = {}
	local connections = {}
	local generation = {}
	local flagPrefix = "RFC_"

	local function onCleanup(fn)
		table.insert(cleanupList, fn)
	end

	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local sharedEnv = (typeof(getgenv) == "function" and getgenv()) or _G
	if sharedEnv and sharedEnv.RFC_FRAMEWORK_UNLOAD then
		pcall(sharedEnv.RFC_FRAMEWORK_UNLOAD)
	end
	sharedEnv.RFC_FRAMEWORK_UNLOAD = function()
		Handle.Unload()
	end

	local FarmState = {
		flags = {},
		selections = {},
		numbers = {
			TweenSpeed = 1,
			ArrivalDistance = 4,
			MoveTimeout = 10,
		},
		AnimSkip = {},
		status = "Idle",
		currentAction = "None",
	}

	local GameData = {}
	local RemoteSchema = {}

	local notifyOnce = {}
	local function notify(text, key)
		if key then
			if notifyOnce[key] then
				return
			end
			notifyOnce[key] = true
		end
		pcall(function()
			Gui:Notify({ Title = "Rawr Football Center", Content = tostring(text), Duration = 4 })
		end)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local gen = generation[name]
		task.spawn(function()
			while not Handle.Unloaded and generation[name] == gen do
				if isActive() then
					local ok, err = pcall(fn)
					if not ok and not Handle.Unloaded then
						FarmState.status = "Loop error in " .. name .. ": " .. tostring(err)
					end
				end
				local waitTime = 1
				local okI, res = pcall(intervalFn)
				if okI and type(res) == "number" then
					waitTime = math.max(0.05, res)
				end
				task.wait(waitTime)
			end
		end)
	end

	local function resolve(root, ...)
		local node = root
		for _, seg in ipairs({ ... }) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(seg)
		end
		return node
	end

	local RemoteGate = {}
	do
		local lastFire = {}
		function RemoteGate.allowed(path)
			local schema = RemoteSchema[path]
			local now = os.clock()
			local gap = schema and schema.minInterval or 0.1
			local last = lastFire[path] or 0
			if now - last >= gap then
				return true, 0
			end
			return false, gap - (now - last)
		end
		function RemoteGate.mark(path)
			lastFire[path] = os.clock()
		end
		function RemoteGate.waitReady(path, token, deadline)
			local budget = deadline or (os.clock() + JobTimeout)
			while os.clock() < budget do
				if token and token.cancelled then
					return false, "cancelled"
				end
				local ok, remaining = RemoteGate.allowed(path)
				if ok then
					return true, nil
				end
				local step = math.min(0.1, math.max(0.05, remaining))
				task.wait(step)
			end
			return false, "timeout"
		end
	end

	local function fire(path, ...)
		local remote = RemoteSchema[path] and RemoteSchema[path].instance
		if not remote then
			notify("Remote not found: " .. path, "miss_" .. path)
			return false, nil
		end
		local ok, remaining = RemoteGate.allowed(path)
		if not ok then
			return false, "rate"
		end
		RemoteGate.mark(path)
		local result
		local kind = RemoteSchema[path].kind
		if kind == "RemoteFunction" then
			local invokeDone = Instance.new("BindableEvent")
			local response
			local args = table.pack(...)
			task.spawn(function()
				local okI, res = pcall(function()
					return remote:InvokeServer(table.unpack(args, 1, args.n))
				end)
				if okI then
					response = { ok = true, value = res }
				else
					response = { ok = false, value = res }
				end
				invokeDone:Fire()
			end)
			local waited = 0
			while response == nil and waited < InvokeTimeout do
				invokeDone.Event:Wait()
				waited = waited + InvokeTimeout
			end
			invokeDone:Destroy()
			if response == nil then
				return false, "timeout"
			end
			result = response
			return result.ok, result.value
		else
			local fireArgs = table.pack(...)
			local okF, err = pcall(function()
				remote:FireServer(table.unpack(fireArgs, 1, fireArgs.n))
			end)
			if not okF then
				return false, err
			end
			return true, nil
		end
	end

	local function fireWhenReady(path, token, ...)
		local okReady = RemoteGate.waitReady(path, token)
		if not okReady then
			return false, "rate"
		end
		return fire(path, ...)
	end

	local function getCharacter()
		local char = LocalPlayer.Character
		if not char then
			return nil, nil, nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			return char, humanoid, root
		end
		return nil, nil, nil
	end

	local PetState = { pets = {}, maxPets = 50, maxEquipped = 3, discovered = {} }

	local function getAttr(name)
		return LocalPlayer:GetAttribute(name)
	end

	local function getCoins()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		if not leaderstats then
			return 0
		end
		local coins = leaderstats:FindFirstChild("Coins 💰")
		if coins then
			return tonumber(coins.Value) or 0
		end
		return 0
	end

	local function getPowerNumber()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		if not leaderstats then
			return 0
		end
		local power = leaderstats:FindFirstChild("Power ⚡")
		if power then
			return tonumber(power.Value) or 0
		end
		return 0
	end

	local function bigToNumber(t)
		if typeof(t) == "table" and t.m ~= nil then
			return t.m * 10 ^ t.e
		end
		return tonumber(t) or 0
	end

	local function formatBig(t)
		if typeof(t) == "table" and t.m ~= nil then
			return tostring(t.m) .. "e" .. tostring(t.e)
		end
		return tostring(t)
	end

	local function thousands(n)
		local s = tostring(math.floor(n))
		local out = s:reverse():gsub("(%d%d%d)", "%1,")
		local res = out:gsub(",+$", "")
		return res:reverse()
	end
	GameData.UpgradeInfo = {
		Currencies = { "Coins 💰", "Power ⚡" },
	}

	GameData.RarityOrder = {
		"Common", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine", "Ascendant", "Ethereal",
	}

	GameData.Training = {
		Pads = {
			["01_Backyard_Rookie"] = { order = 1, mult = 1 },
			["02_Desert_Camp"] = { order = 2, mult = 5 },
			["03_Frozen_Field"] = { order = 3, mult = 15 },
			["04_Urban_Pro"] = { order = 4, mult = 30 },
			["05_Sky_Allstar"] = { order = 5, mult = 40, productId = 3732087876, name = "Heavenly Training Zone" },
			["06_Volcano_Champion"] = { order = 6, mult = 60, productId = 3732087880, name = "Volcano Training Zone" },
			["07_Cyber_Legend"] = { order = 7, mult = 100, productId = 3732087884, name = "Admin Training Zone" },
		},
		WorldFactor = {
			MainZone = 1, Space = 30, Cyber = 900, Frozen = 27000, Winter = 810000,
			Gemstone = 24300000, Volcano = 729000000, Fruit = 21870000000,
		},
		RebirthsByWorld = {
			MainZone = { 0, 2, 4, 6 },
			Space = { 0, 12, 15, 17 },
			Cyber = { 0, 22, 24, 26 },
			Frozen = { 0, 30, 32, 34 },
			Winter = { 0, 38, 40, 42 },
			Gemstone = { 0, 46, 48, 50 },
			Volcano = { 0, 53, 55, 57 },
			Fruit = { 0, 61, 63, 65 },
		},
		Kick = { interval = 1, firstKick = 0.6, flight = 0.62, throughAt = 0.72, boomChance = 0.2 },
		GrantDelay = 1.87064,
		PopupTravel = 0.8,
		TrainingPadsFolder = "Workspace.TrainingPads",
	}

	GameData.Worlds = {
		WORLDS = {
			{ id = "MainZone", name = "Stadium", scale = 1000000 },
			{ id = "Space", name = "Space", scale = 80000000000 },
			{ id = "Cyber", name = "Cyber", scale = 1000000000000000 },
			{ id = "Frozen", name = "Frozen", scale = 1e19 },
			{ id = "Winter", name = "Winter", scale = 1e23 },
			{ id = "Gemstone", name = "Gemstone", scale = 1e27 },
			{ id = "Volcano", name = "Volcano", scale = 1e31 },
			{ id = "Fruit", name = "Fruit", scale = 1e35 },
		},
		FIRST = "MainZone",
		FIRST_START = 10,
	}

	GameData.Rebirth = {
		BOOST_PER = 1,
		START_POWER = { m = 0, e = 0 },
		SkipProducts = {
			{ minRebirths = 0, productId = 3732087214 },
			{ minRebirths = 10, productId = 3732087222 },
			{ minRebirths = 30, productId = 3732087225 },
			{ minRebirths = 50, productId = 3732087228 },
			{ minRebirths = 70, productId = 3732087235 },
			{ minRebirths = 90, productId = 3732087321 },
			{ minRebirths = 110, productId = 3732087323 },
			{ minRebirths = 130, productId = 3732087328 },
			{ minRebirths = 150, productId = 3732087331 },
			{ minRebirths = 200, productId = 3732087335 },
		},
	}

	GameData.Level = {
		FIRST_STEP = 5,
		GROWTH = {
			{ below = 10, rate = 1.82 },
			{ below = 100, rate = 1.15 },
			{ below = math.huge, rate = 1.06 },
		},
		FIRST_CAP = 10,
	}

	GameData.PetMeta = {
		BASE_MAX_PETS = 50,
		STORAGE_GAMEPASS_BONUS = 100,
		BASE_MAX_EQUIPPED = 3,
		EQUIP_GAMEPASS_BONUS = 3,
		EQUIP6_GAMEPASS_BONUS = 6,
		INDEX_POWER_PER_PET = 0.01,
		HATCH_TIME = 3.2,
		FAST_HATCH_TIME = 1.6,
		LUCK_GAMEPASS = 4,
		LUCK2_GAMEPASS = 2,
		EGG_RANGE = 12,
		Variants = {
			Gold = { prefix = "Golden ", mult = 3 },
			Rainbow = { prefix = "Rainbow ", mult = 6 },
			Void = { prefix = "Void ", mult = 12 },
		},
		MAGIC_VOID_CHANCE = 0.005,
		MAGIC_RAINBOW_CHANCE = 0.025,
		MAGIC_GOLD_CHANCE = 0.1,
		FUSION_MAX_INPUT = 5,
		FUSION_CHANCE_PER_PET = 0.2,
	}

	GameData.Gamepasses = {
		{ key = "FastHatch", attribute = "FastHatchGamepass", name = "Fast Hatch", id = 2089204832 },
		{ key = "Luck4x", attribute = "4xLuckGamepass", name = "4x Luck", id = 2089540729 },
		{ key = "Luck2x", attribute = "2xLuckGamepass", name = "2x Luck", id = 2088190828 },
		{ key = "MoreStorage", attribute = "MoreStorageGamepass", name = "+100 Storage", id = 2089372809 },
		{ key = "Plus3Equip", attribute = "Plus3EquipGamepass", name = "+3 Equip", id = 2089558848 },
		{ key = "Plus6Equip", attribute = "Plus6EquipGamepass", name = "+6 Equip", id = 2088364827 },
		{ key = "TripleHatch", attribute = "TripleHatchGamepass", name = "Triple Hatch", id = 2088058908 },
		{ key = "AutoHatch", attribute = "AutoHatchGamepass", name = "Auto Hatch", id = 2089978819 },
		{ key = "MagicEggs", attribute = "MagicEggsGamepass", name = "Magic Eggs", id = 2088202807 },
		{ key = "Coins2x", attribute = "2xCoinsGamepass", name = "2x Coins", id = 2088148856 },
		{ key = "Power2x", attribute = "2xPowerGamepass", name = "2x Power", id = 2089276771 },
		{ key = "Training2x", attribute = "2xTrainingGamepass", name = "2x Training", id = 2088136769 },
		{ key = "AutoRebirth", attribute = "AutoRebirthGamepass", name = "Auto Rebirth", id = 2098655330 },
		{ key = "AllGamepasses", attribute = "AllGamepassesOwned", name = "All Gamepasses Bundle", id = 2128233740 },
	}

	GameData.Shop = {
		Potions = {
			Coins = { name = "Coin Potion", productId = 3732171029 },
			Power = { name = "Power Potion", productId = 3732171034 },
			Luck = { name = "Luck Potion", productId = 3732171037 },
		},
		POTION_SECONDS = 240,
	}

	GameData.ServerPower = {
		Tiers = {
			{ multiplier = 2, minutes = 30, productId = 3732171287 },
			{ multiplier = 3, minutes = 45, productId = 3732171291 },
			{ multiplier = 4, minutes = 60, productId = 3732171293 },
			{ multiplier = 5, minutes = 90, productId = 3732171295 },
			{ multiplier = 6, minutes = 120, productId = 3732171303 },
			{ multiplier = 8, minutes = 150, productId = 3732171307 },
			{ multiplier = 10, minutes = 180, productId = 3732171311 },
		},
	}

	GameData.Weather = {
		WEATHER_ATTRIBUTE = "Weather",
		UNTIL_ATTRIBUTE = "WeatherUntil",
		NATURAL_INTERVAL = 1800,
		NATURAL_DURATION = 300,
		NaturalWeights = { Rain = 25, Snow = 25, Storm = 25, Sand = 25 },
		RAIN_FREE_SPIN_CHANCE = 0.5,
		SNOW_BONUS_EGGS = 2,
		STORM_DUPLICATE_CHANCE = 0.1,
		SAND_CHARGE_CAP = 500,
		SAND_MAX_POWER = 2.3,
	}

	GameData.Rewards = {
		DAILY_GAP = 86400,
		DAILY_GRACE = 259200,
		DAILY_SKIP_PRODUCT = 3732660568,
		DAILY_CLAIM_ALL_PRODUCT = 3732660655,
		TIMED_CLAIM_ALL_PRODUCT = 3732660659,
		FREE_SPIN_MINUTES = 15,
		SPIN_PRODUCTS = { one = 3732660666, ten = 3732660670, giftOne = 3732660671, giftTen = 3732660674 },
		Timed = {
			{ minutes = 3, reward = { type = "coins", throws = 1, min = 300 } },
			{ minutes = 7, reward = { type = "power", share = 0.1, min = 100 } },
			{ minutes = 11, reward = { type = "potion", potions = { "Power" }, count = 1 } },
			{ minutes = 15, reward = { type = "potion", potions = { "Luck" }, count = 1 } },
			{ minutes = 20, reward = { type = "coins", throws = 2, min = 500 } },
			{ minutes = 30, reward = { type = "potion", potions = { "Coins" }, count = 1 } },
			{ minutes = 45, reward = { type = "power", share = 0.2, min = 250 } },
			{ minutes = 60, reward = { type = "potion", potions = { "Luck" }, count = 2 } },
			{ minutes = 120, reward = { type = "egg", egg = "Shop_DiscoEgg", count = 1, name = "Disco Egg" } },
		},
	}

	GameData.Progression = {
		Tutorial = {
			steps = { "Train", "Shoot", "Hatch", "Football", "Train" },
			stateSource = "TutorialStep",
			completionSignal = "TutorialComplete",
			permission = "d",
		},
	}

	GameData.Animations = {
		TrainingKick = {
			category = "Training",
			animationId = "rbxassetid://130262754318384",
			serverDriven = true,
			interval = 1,
		},
		Hatch = {
			category = "Hatch",
			hatchTime = 3.2,
			fastHatchTime = 1.6,
			serverDriven = true,
		},
		Intro = {
			category = "Cutscene",
			attribute = "IntroState",
			skipValue = "skip",
		},
		Transition = {
			category = "Transition",
			guiPath = "PlayerGui.Transition",
		},
	}

	GameData.Inferred = {
		KickPowerBase = "assumed 1 power unit per kick times pad mult times world factor",
		ChargeWindow = "assumed 85 to 99 percent release window matches the game's own auto throw loop",
	}
GameData.Eggs = {
    ["MainZone_Egg1"] = {
        world = "MainZone",
        model = "Egg1",
        order = 1,
        price = 100,
        pets = {
            { name = "Huddle", displayName = "Huddle", rarity = "Common", weight = 560, mult = 9 },
            { name = "Chirp", displayName = "Chirp", rarity = "Rare", weight = 300, mult = 12 },
            { name = "BlitzBun", displayName = "Blitz Bun", rarity = "Epic", weight = 110, mult = 16 },
            { name = "Scramble", displayName = "Scramble", rarity = "Legendary", weight = 25, mult = 24 },
            { name = "Tackle", displayName = "Tackle", rarity = "Mythic", weight = 5, mult = 36 },
        },
    },
    ["MainZone_Egg2"] = {
        world = "MainZone",
        model = "Egg2",
        order = 2,
        price = 5000,
        pets = {
            { name = "Snap", displayName = "Snap", rarity = "Common", weight = 560, mult = 27 },
            { name = "Rush", displayName = "Rush", rarity = "Rare", weight = 300, mult = 36 },
            { name = "Skyback", displayName = "Skyback", rarity = "Epic", weight = 110, mult = 48 },
            { name = "Hardline", displayName = "Hardline", rarity = "Legendary", weight = 25, mult = 72 },
            { name = "Gridiron", displayName = "Gridiron", rarity = "Mythic", weight = 5, mult = 110 },
        },
    },
    ["MainZone_Egg3"] = {
        world = "MainZone",
        model = "Egg3",
        order = 3,
        price = 250000,
        pets = {
            { name = "TouchdownRex", displayName = "Touchdown Rex", rarity = "Rare", weight = 65000, mult = 81 },
            { name = "Ironhorn", displayName = "Ironhorn", rarity = "Epic", weight = 28000, mult = 110 },
            { name = "Sunwing", displayName = "Sunwing", rarity = "Legendary", weight = 6499, mult = 140 },
            { name = "PolarBlitz", displayName = "Polar Blitz", rarity = "Mythic", weight = 500, mult = 220 },
            { name = "CrownDrake", displayName = "Crown Drake", rarity = "Secret", weight = 1, mult = 1900 },
        },
    },
    ["MainZone_Egg4"] = {
        world = "MainZone",
        model = "Egg4",
        order = 4,
        products = {
            [1] = 3732087447,
            [3] = 3732087451,
        },
        pets = {
            { name = "Letterman", displayName = "Letterman", rarity = "Rare", weight = 650000, mult = 240 },
            { name = "Showtime", displayName = "Showtime", rarity = "Epic", weight = 280000, mult = 320 },
            { name = "Playbook", displayName = "Playbook", rarity = "Legendary", weight = 64999, mult = 430 },
            { name = "Spotlight", displayName = "Spotlight", rarity = "Mythic", weight = 5000, mult = 650 },
            { name = "Encore", displayName = "Encore", rarity = "Divine", weight = 1, mult = 7800 },
        },
    },
    ["Space_Egg1"] = {
        world = "Space",
        model = "Egg1",
        order = 5,
        price = 80000000000,
        pets = {
            { name = "OrbitPup", displayName = "Orbit Pup", rarity = "Common", weight = 560, mult = 320 },
            { name = "CraterBun", displayName = "Crater Bun", rarity = "Rare", weight = 300, mult = 430 },
            { name = "LunarChick", displayName = "Lunar Chick", rarity = "Epic", weight = 110, mult = 580 },
            { name = "RoverRaccoon", displayName = "Rover Raccoon", rarity = "Legendary", weight = 25, mult = 860 },
            { name = "PebbleTortoise", displayName = "Pebble Tortoise", rarity = "Mythic", weight = 5, mult = 1300 },
        },
    },
    ["Space_Egg2"] = {
        world = "Space",
        model = "Egg2",
        order = 6,
        price = 4000000000000,
        pets = {
            { name = "DustFennec", displayName = "Dust Fennec", rarity = "Common", weight = 560, mult = 970 },
            { name = "CopperPangolin", displayName = "Copper Pangolin", rarity = "Rare", weight = 300, mult = 1300 },
            { name = "DuneGecko", displayName = "Dune Gecko", rarity = "Epic", weight = 110, mult = 1700 },
            { name = "ScoutMeerkat", displayName = "Scout Meerkat", rarity = "Legendary", weight = 25, mult = 2600 },
            { name = "QuarryRam", displayName = "Quarry Ram", rarity = "Mythic", weight = 5, mult = 3900 },
        },
    },
    ["Space_Egg3"] = {
        world = "Space",
        model = "Egg3",
        order = 7,
        price = 200000000000000,
        pets = {
            { name = "HelionLion", displayName = "Helion Lion", rarity = "Rare", weight = 65000, mult = 2900 },
            { name = "CoronaGriffin", displayName = "Corona Griffin", rarity = "Epic", weight = 28000, mult = 3900 },
            { name = "EclipseWolf", displayName = "Eclipse Wolf", rarity = "Legendary", weight = 6499, mult = 5200 },
            { name = "NovaDrake", displayName = "Nova Drake", rarity = "Mythic", weight = 500, mult = 7800 },
            { name = "CometKirin", displayName = "Comet Kirin", rarity = "Secret", weight = 1, mult = 70000 },
        },
    },
    ["Space_Egg4"] = {
        world = "Space",
        model = "Egg4",
        order = 8,
        products = {
            [1] = 3732087453,
            [3] = 3732087456,
        },
        pets = {
            { name = "PorterPanda", displayName = "Porter Panda", rarity = "Rare", weight = 650000, mult = 8700 },
            { name = "VelvetBat", displayName = "Velvet Bat", rarity = "Epic", weight = 280000, mult = 12000 },
            { name = "AstroOtter", displayName = "Astro Otter", rarity = "Legendary", weight = 64999, mult = 16000 },
            { name = "PearlAxolotl", displayName = "Pearl Axolotl", rarity = "Mythic", weight = 5000, mult = 23000 },
            { name = "CosmoOrca", displayName = "Cosmo Orca", rarity = "Divine", weight = 1, mult = 280000 },
        },
    },
    ["Cyber_Egg1"] = {
        world = "Cyber",
        model = "Egg1",
        order = 9,
        price = 5000000000000000,
        pets = {
            { name = "MetroPigeon", displayName = "Metro Pigeon", rarity = "Common", weight = 560, mult = 12000 },
            { name = "BubbleBunny", displayName = "Bubble Bunny", rarity = "Rare", weight = 300, mult = 16000 },
            { name = "ByteHamster", displayName = "Byte Hamster", rarity = "Epic", weight = 110, mult = 21000 },
            { name = "PixelCorgi", displayName = "Pixel Corgi", rarity = "Legendary", weight = 25, mult = 31000 },
            { name = "SignalShiba", displayName = "Signal Shiba", rarity = "Mythic", weight = 5, mult = 47000 },
        },
    },
    ["Cyber_Egg2"] = {
        world = "Cyber",
        model = "Egg2",
        order = 10,
        price = 2.75e17,
        pets = {
            { name = "JoystickFerret", displayName = "Joystick Ferret", rarity = "Common", weight = 560, mult = 35000 },
            { name = "RhythmBat", displayName = "Rhythm Bat", rarity = "Rare", weight = 300, mult = 47000 },
            { name = "TokenTanuki", displayName = "Token Tanuki", rarity = "Epic", weight = 110, mult = 62000 },
            { name = "ComboGecko", displayName = "Combo Gecko", rarity = "Legendary", weight = 25, mult = 93000 },
            { name = "PrismPeacock", displayName = "Prism Peacock", rarity = "Mythic", weight = 5, mult = 140000 },
        },
    },
    ["Cyber_Egg3"] = {
        world = "Cyber",
        model = "Egg3",
        order = 11,
        price = 1.5e19,
        pets = {
            { name = "AuroraLynx", displayName = "Aurora Lynx", rarity = "Rare", weight = 65000, mult = 100000 },
            { name = "CircuitKirin", displayName = "Circuit Kirin", rarity = "Epic", weight = 28000, mult = 140000 },
            { name = "NeonGriffin", displayName = "Neon Griffin", rarity = "Legendary", weight = 6499, mult = 190000 },
            { name = "HoloDragon", displayName = "Holo Dragon", rarity = "Mythic", weight = 500, mult = 280000 },
            { name = "VoltTiger", displayName = "Volt Tiger", rarity = "Secret", weight = 1, mult = 2500000 },
        },
    },
    ["Cyber_Egg4"] = {
        world = "Cyber",
        model = "Egg4",
        order = 12,
        products = {
            [1] = 3732087564,
            [3] = 3732087566,
        },
        pets = {
            { name = "VelvetChinchilla", displayName = "Velvet Chinchilla", rarity = "Rare", weight = 650000, mult = 310000 },
            { name = "MochiCapybara", displayName = "Mochi Capybara", rarity = "Epic", weight = 280000, mult = 420000 },
            { name = "GlitchMoth", displayName = "Glitch Moth", rarity = "Legendary", weight = 64999, mult = 560000 },
            { name = "SatinSeal", displayName = "Satin Seal", rarity = "Mythic", weight = 5000, mult = 840000 },
            { name = "DiscoPoodle", displayName = "Disco Poodle", rarity = "Divine", weight = 1, mult = 10000000 },
        },
    },
    ["Frozen_Egg1"] = {
        world = "Frozen",
        model = "Egg1",
        order = 13,
        price = 4e19,
        pets = {
            { name = "PowderBunny", displayName = "Powder Bunny", rarity = "Common", weight = 560, mult = 420000 },
            { name = "TundraPup", displayName = "Tundra Pup", rarity = "Rare", weight = 300, mult = 560000 },
            { name = "PebblePenguin", displayName = "Pebble Penguin", rarity = "Epic", weight = 110, mult = 750000 },
            { name = "SnowcapBear", displayName = "Snowcap Bear", rarity = "Legendary", weight = 25, mult = 1100000 },
            { name = "FrostyLemming", displayName = "Frosty Lemming", rarity = "Mythic", weight = 5, mult = 1700000 },
        },
    },
    ["Frozen_Egg2"] = {
        world = "Frozen",
        model = "Egg2",
        order = 14,
        price = 2.4e21,
        pets = {
            { name = "ShardFox", displayName = "Shard Fox", rarity = "Common", weight = 560, mult = 1300000 },
            { name = "IcefinSeal", displayName = "Icefin Seal", rarity = "Rare", weight = 300, mult = 1700000 },
            { name = "CavernBat", displayName = "Cavern Bat", rarity = "Epic", weight = 110, mult = 2200000 },
            { name = "Tusklet", displayName = "Tusklet", rarity = "Legendary", weight = 25, mult = 3400000 },
            { name = "CrystalAxolotl", displayName = "Crystal Axolotl", rarity = "Mythic", weight = 5, mult = 5000000 },
        },
    },
    ["Frozen_Egg3"] = {
        world = "Frozen",
        model = "Egg3",
        order = 15,
        price = 1.4e23,
        pets = {
            { name = "SnowveilOwl", displayName = "Snowveil Owl", rarity = "Rare", weight = 65000, mult = 3800000 },
            { name = "RimeStag", displayName = "Rime Stag", rarity = "Epic", weight = 28000, mult = 5000000 },
            { name = "GlacierSaber", displayName = "Glacier Saber", rarity = "Legendary", weight = 6499, mult = 6700000 },
            { name = "FrostmaneLion", displayName = "Frostmane Lion", rarity = "Mythic", weight = 500, mult = 10000000 },
            { name = "BorealDragon", displayName = "Boreal Dragon", rarity = "Secret", weight = 1, mult = 91000000 },
        },
    },
    ["Frozen_Egg4"] = {
        world = "Frozen",
        model = "Egg4",
        order = 16,
        products = {
            [1] = 3732087570,
            [3] = 3732087575,
        },
        pets = {
            { name = "OpalPuffin", displayName = "Opal Puffin", rarity = "Rare", weight = 650000, mult = 11000000 },
            { name = "VelvetErmine", displayName = "Velvet Ermine", rarity = "Epic", weight = 280000, mult = 15000000 },
            { name = "AuroraAlpaca", displayName = "Aurora Alpaca", rarity = "Legendary", weight = 64999, mult = 20000000 },
            { name = "SolsticeKirin", displayName = "Solstice Kirin", rarity = "Mythic", weight = 5000, mult = 30000000 },
            { name = "MoonlitMoth", displayName = "Moonlit Moth", rarity = "Divine", weight = 1, mult = 360000000 },
        },
    },
    ["Winter_Egg1"] = {
        world = "Winter",
        model = "Egg1",
        order = 17,
        price = 3.4e23,
        pets = {
            { name = "MittenMouse", displayName = "Mitten Mouse", rarity = "Common", weight = 560, mult = 15000000 },
            { name = "ScarfKitty", displayName = "Scarf Kitty", rarity = "Rare", weight = 300, mult = 20000000 },
            { name = "SlipperFerret", displayName = "Slipper Ferret", rarity = "Epic", weight = 110, mult = 27000000 },
            { name = "PatchworkLamb", displayName = "Patchwork Lamb", rarity = "Legendary", weight = 25, mult = 40000000 },
            { name = "HearthCorgi", displayName = "Hearth Corgi", rarity = "Mythic", weight = 5, mult = 60000000 },
        },
    },
    ["Winter_Egg2"] = {
        world = "Winter",
        model = "Egg2",
        order = 18,
        price = 2.2e25,
        pets = {
            { name = "EarmuffPenguin", displayName = "Earmuff Penguin", rarity = "Common", weight = 560, mult = 45000000 },
            { name = "PufferSeal", displayName = "Puffer Seal", rarity = "Rare", weight = 300, mult = 60000000 },
            { name = "SnowbootRedPanda", displayName = "Snowboot Red Panda", rarity = "Epic", weight = 110, mult = 81000000 },
            { name = "FlurryFox", displayName = "Flurry Fox", rarity = "Legendary", weight = 25, mult = 120000000 },
            { name = "PolarBear", displayName = "Polar Bear", rarity = "Mythic", weight = 5, mult = 180000000 },
        },
    },
    ["Winter_Egg3"] = {
        world = "Winter",
        model = "Egg3",
        order = 19,
        price = 1.4e27,
        pets = {
            { name = "BiscuitBeaver", displayName = "Biscuit Beaver", rarity = "Rare", weight = 65000, mult = 140000000 },
            { name = "CocoaTortoise", displayName = "Cocoa Tortoise", rarity = "Epic", weight = 28000, mult = 180000000 },
            { name = "CinnamonBat", displayName = "Cinnamon Bat", rarity = "Legendary", weight = 6499, mult = 240000000 },
            { name = "ToastyHedgehog", displayName = "Toasty Hedgehog", rarity = "Mythic", weight = 500, mult = 360000000 },
            { name = "WaffleBadger", displayName = "Waffle Badger", rarity = "Secret", weight = 1, mult = 3300000000 },
        },
    },
    ["Winter_Egg4"] = {
        world = "Winter",
        model = "Egg4",
        order = 20,
        products = {
            [1] = 3737132007,
            [3] = 3737132049,
        },
        pets = {
            { name = "LanternOwl", displayName = "Lantern Owl", rarity = "Rare", weight = 650000, mult = 410000000 },
            { name = "QuiltLynx", displayName = "Quilt Lynx", rarity = "Epic", weight = 280000, mult = 540000000 },
            { name = "NordicMuskOx", displayName = "Nordic Musk Ox", rarity = "Legendary", weight = 64999, mult = 730000000 },
            { name = "ChaletReindeer", displayName = "Chalet Reindeer", rarity = "Mythic", weight = 5000, mult = 1100000000 },
            { name = "HearthlightDragon", displayName = "Hearthlight Dragon", rarity = "Divine", weight = 1, mult = 13000000000 },
        },
    },
    ["Gemstone_Egg1"] = {
        world = "Gemstone",
        model = "Egg1",
        order = 21,
        price = 2.9e27,
        pets = {
            { name = "CitrineKitty", displayName = "Citrine Kitty", rarity = "Common", weight = 560, mult = 560000000 },
            { name = "QuartzMole", displayName = "Quartz Mole", rarity = "Rare", weight = 300, mult = 750000000 },
            { name = "PeridotFrog", displayName = "Peridot Frog", rarity = "Epic", weight = 110, mult = 1000000000 },
            { name = "AmberSnail", displayName = "Amber Snail", rarity = "Legendary", weight = 25, mult = 1500000000 },
            { name = "TourmalineFinch", displayName = "Tourmaline Finch", rarity = "Mythic", weight = 5, mult = 2200000000 },
        },
    },
    ["Gemstone_Egg2"] = {
        world = "Gemstone",
        model = "Egg2",
        order = 22,
        price = 2e29,
        pets = {
            { name = "SapphireGecko", displayName = "Sapphire Gecko", rarity = "Common", weight = 560, mult = 1700000000 },
            { name = "AmethystBat", displayName = "Amethyst Bat", rarity = "Rare", weight = 300, mult = 2200000000 },
            { name = "AquamarineCrab", displayName = "Aquamarine Crab", rarity = "Epic", weight = 110, mult = 3000000000 },
            { name = "FluoriteRam", displayName = "Fluorite Ram", rarity = "Legendary", weight = 25, mult = 4500000000 },
            { name = "MoonstoneSeal", displayName = "Moonstone Seal", rarity = "Mythic", weight = 5, mult = 6700000000 },
        },
    },
    ["Gemstone_Egg3"] = {
        world = "Gemstone",
        model = "Egg3",
        order = 23,
        price = 1.4e31,
        pets = {
            { name = "GarnetBoar", displayName = "Garnet Boar", rarity = "Rare", weight = 65000, mult = 5000000000 },
            { name = "JasperPangolin", displayName = "Jasper Pangolin", rarity = "Epic", weight = 28000, mult = 6700000000 },
            { name = "RubyTiger", displayName = "Ruby Tiger", rarity = "Legendary", weight = 6499, mult = 9000000000 },
            { name = "OnyxRhino", displayName = "Onyx Rhino", rarity = "Mythic", weight = 500, mult = 13000000000 },
            { name = "SpinelScorpion", displayName = "Spinel Scorpion", rarity = "Secret", weight = 1, mult = 120000000000 },
        },
    },
    ["Gemstone_Egg4"] = {
        world = "Gemstone",
        model = "Egg4",
        order = 24,
        products = {
            [1] = 3739979164,
            [3] = 3739979178,
        },
        pets = {
            { name = "OpalPeacock", displayName = "Opal Peacock", rarity = "Rare", weight = 650000, mult = 15000000000 },
            { name = "DiamondStag", displayName = "Diamond Stag", rarity = "Epic", weight = 280000, mult = 20000000000 },
            { name = "LabradoriteWolf", displayName = "Labradorite Wolf", rarity = "Legendary", weight = 64999, mult = 27000000000 },
            { name = "AlexandriteKirin", displayName = "Alexandrite Kirin", rarity = "Mythic", weight = 5000, mult = 40000000000 },
            { name = "CrownPrismDragon", displayName = "Crown Prism Dragon", rarity = "Divine", weight = 1, mult = 480000000000 },
        },
    },
    ["Volcano_Egg1"] = {
        world = "Volcano",
        model = "Egg1",
        order = 25,
        price = 2.5e31,
        pets = {
            { name = "EmberKitten", displayName = "Ember Kitten", rarity = "Common", weight = 560, mult = 20000000000 },
            { name = "PumiceChinchilla", displayName = "Pumice Chinchilla", rarity = "Rare", weight = 300, mult = 27000000000 },
            { name = "MagmaNewt", displayName = "Magma Newt", rarity = "Epic", weight = 110, mult = 36000000000 },
            { name = "AshSparrow", displayName = "Ash Sparrow", rarity = "Legendary", weight = 25, mult = 53000000000 },
            { name = "CoalBeetle", displayName = "Coal Beetle", rarity = "Mythic", weight = 5, mult = 80000000000 },
        },
    },
    ["Volcano_Egg2"] = {
        world = "Volcano",
        model = "Egg2",
        order = 26,
        price = 1.9e33,
        pets = {
            { name = "SootBat", displayName = "Soot Bat", rarity = "Common", weight = 560, mult = 60000000000 },
            { name = "CinderMole", displayName = "Cinder Mole", rarity = "Rare", weight = 300, mult = 80000000000 },
            { name = "EmberFennec", displayName = "Ember Fennec", rarity = "Epic", weight = 110, mult = 110000000000 },
            { name = "MagmaSpider", displayName = "Magma Spider", rarity = "Legendary", weight = 25, mult = 160000000000 },
            { name = "BasaltArmadillo", displayName = "Basalt Armadillo", rarity = "Mythic", weight = 5, mult = 240000000000 },
        },
    },
    ["Volcano_Egg3"] = {
        world = "Volcano",
        model = "Egg3",
        order = 27,
        price = 1.4e35,
        pets = {
            { name = "ScoriaBoar", displayName = "Scoria Boar", rarity = "Rare", weight = 65000, mult = 180000000000 },
            { name = "FurnaceFalcon", displayName = "Furnace Falcon", rarity = "Epic", weight = 28000, mult = 240000000000 },
            { name = "ObsidianIbex", displayName = "Obsidian Ibex", rarity = "Legendary", weight = 6499, mult = 320000000000 },
            { name = "LavaPangolin", displayName = "Lava Pangolin", rarity = "Mythic", weight = 500, mult = 480000000000 },
            { name = "CalderaRex", displayName = "Caldera Rex", rarity = "Secret", weight = 1, mult = 4300000000000 },
        },
    },
    ["Volcano_Egg4"] = {
        world = "Volcano",
        model = "Egg4",
        order = 28,
        products = {
            [1] = 3743864448,
            [3] = 3743864469,
        },
        pets = {
            { name = "KilnTanuki", displayName = "Kiln Tanuki", rarity = "Rare", weight = 650000, mult = 540000000000 },
            { name = "CobaltMoth", displayName = "Cobalt Moth", rarity = "Epic", weight = 280000, mult = 720000000000 },
            { name = "ForgeBison", displayName = "Forge Bison", rarity = "Legendary", weight = 64999, mult = 960000000000 },
            { name = "BlazemaneLion", displayName = "Blazemane Lion", rarity = "Mythic", weight = 5000, mult = 1400000000000 },
            { name = "RiftWyvern", displayName = "Rift Wyvern", rarity = "Divine", weight = 1, mult = 17000000000000 },
        },
    },
    ["Fruit_Egg1"] = {
        world = "Fruit",
        model = "Egg1",
        order = 29,
        price = 2.2e35,
        pets = {
            { name = "MangoCapybara", displayName = "Mango Capybara", rarity = "Common", weight = 560, mult = 720000000000 },
            { name = "LimeGecko", displayName = "Lime Gecko", rarity = "Rare", weight = 300, mult = 960000000000 },
            { name = "GuavaParrot", displayName = "Guava Parrot", rarity = "Epic", weight = 110, mult = 1300000000000 },
            { name = "BananaMonkey", displayName = "Banana Monkey", rarity = "Legendary", weight = 25, mult = 1900000000000 },
            { name = "PapayaTapir", displayName = "Papaya Tapir", rarity = "Mythic", weight = 5, mult = 2900000000000 },
        },
    },
    ["Fruit_Egg2"] = {
        world = "Fruit",
        model = "Egg2",
        order = 30,
        price = 1.8e37,
        pets = {
            { name = "CoconutSloth", displayName = "Coconut Sloth", rarity = "Common", weight = 560, mult = 2200000000000 },
            { name = "MelonToucan", displayName = "Melon Toucan", rarity = "Rare", weight = 300, mult = 2900000000000 },
            { name = "PineapplePorcupine", displayName = "Pineapple Porcupine", rarity = "Epic", weight = 110, mult = 3800000000000 },
            { name = "PassionfruitFrog", displayName = "Passionfruit Frog", rarity = "Legendary", weight = 25, mult = 5800000000000 },
            { name = "LycheeFlyingFox", displayName = "Lychee Flying Fox", rarity = "Mythic", weight = 5, mult = 8600000000000 },
        },
    },
    ["Fruit_Egg3"] = {
        world = "Fruit",
        model = "Egg3",
        order = 31,
        price = 1.4e39,
        pets = {
            { name = "RambutanOrangutan", displayName = "Rambutan Orangutan", rarity = "Rare", weight = 65000, mult = 6500000000000 },
            { name = "MangosteenPanther", displayName = "Mangosteen Panther", rarity = "Epic", weight = 28000, mult = 8600000000000 },
            { name = "SalakCobra", displayName = "Salak Cobra", rarity = "Legendary", weight = 6499, mult = 12000000000000 },
            { name = "DurianRhino", displayName = "Durian Rhino", rarity = "Mythic", weight = 500, mult = 17000000000000 },
            { name = "StarfruitHornbill", displayName = "Starfruit Hornbill", rarity = "Secret", weight = 1, mult = 150000000000000 },
        },
    },
    ["Fruit_Egg4"] = {
        world = "Fruit",
        model = "Egg4",
        order = 32,
        products = {
            [1] = 3747916382,
            [3] = 3747916396,
        },
        pets = {
            { name = "CarambolaCub", displayName = "Carambola Cub", rarity = "Rare", weight = 650000, mult = 19000000000000 },
            { name = "PitayaMantis", displayName = "Pitaya Mantis", rarity = "Epic", weight = 280000, mult = 26000000000000 },
            { name = "RambutanLion", displayName = "Rambutan Lion", rarity = "Legendary", weight = 64999, mult = 35000000000000 },
            { name = "CoconutGriffin", displayName = "Coconut Griffin", rarity = "Mythic", weight = 5000, mult = 52000000000000 },
            { name = "DragonfruitDrake", displayName = "Dragonfruit Drake", rarity = "Divine", weight = 1, mult = 620000000000000 },
        },
    },
    ["Chase_Chase"] = {
        world = "Chase",
        model = "Chase",
        order = 97,
        hidden = true,
        price = 0,
        pets = {
            { name = "Overdrive", displayName = "Overdrive", rarity = "Ascendant", weight = 5000000, mult = 5 },
            { name = "Seraphine", displayName = "Seraphine", rarity = "Ascendant", weight = 10000000, mult = 10 },
            { name = "CarnivalJester", displayName = "Carnival Jester", rarity = "Ascendant", weight = 15000000, mult = 15 },
            { name = "Shogun", displayName = "Shogun", rarity = "Ethereal", weight = 25000000, mult = 2 },
            { name = "Stardrift", displayName = "Stardrift", rarity = "Ethereal", weight = 50000000, mult = 3 },
        },
    },
}

GameData.Footballs = {
    ["Starter"] = { kind = "starter", name = "Rookie Football", bonus = 1, rarity = "Common",
         },
    ["F1"] = { kind = "coin", name = "Referee Stripes", bonus = 2, rarity = "Common",
        price = 100 },
    ["F2"] = { kind = "coin", name = "Navy Stars", bonus = 4, rarity = "Rare",
        price = 800 },
    ["F3"] = { kind = "coin", name = "Colorful Footballs", bonus = 8, rarity = "Rare",
        price = 6500 },
    ["F4"] = { kind = "coin", name = "Grass Field", bonus = 15, rarity = "Epic",
        price = 50000 },
    ["F5"] = { kind = "coin", name = "Tan Footballs", bonus = 30, rarity = "Epic",
        price = 400000 },
    ["F6"] = { kind = "coin", name = "3D Footballs", bonus = 75, rarity = "Legendary",
        price = 3500000 },
    ["F7"] = { kind = "coin", name = "Football Laces", bonus = 200, rarity = "Legendary",
        price = 25000000 },
    ["F8"] = { kind = "coin", name = "Pigskin", bonus = 500, rarity = "Mythic",
        price = 200000000 },
    ["F9"] = { kind = "coin", name = "Blue Cream Stripes", bonus = 1250, rarity = "Secret",
        price = 1500000000 },
    ["W2F1"] = { kind = "coin", name = "Full Moon", bonus = 1600, rarity = "Common",
        price = 13000000000000, worldId = "Space" },
    ["W2F2"] = { kind = "coin", name = "Constellations", bonus = 2100, rarity = "Common",
        price = 20000000000000, worldId = "Space" },
    ["W2F3"] = { kind = "coin", name = "Nebula Galaxy", bonus = 2800, rarity = "Rare",
        price = 29000000000000, worldId = "Space" },
    ["W2F4"] = { kind = "coin", name = "Shooting Stars", bonus = 3700, rarity = "Rare",
        price = 44000000000000, worldId = "Space" },
    ["W2F5"] = { kind = "coin", name = "Saturn", bonus = 4800, rarity = "Epic",
        price = 63000000000000, worldId = "Space" },
    ["W2F6"] = { kind = "coin", name = "Rockets", bonus = 6300, rarity = "Epic",
        price = 97000000000000, worldId = "Space" },
    ["W2F7"] = { kind = "coin", name = "Astronaut Cat", bonus = 8300, rarity = "Legendary",
        price = 140000000000000, worldId = "Space" },
    ["W2F8"] = { kind = "coin", name = "Solar System", bonus = 11000, rarity = "Legendary",
        price = 220000000000000, worldId = "Space" },
    ["W2F9"] = { kind = "coin", name = "Space Doodle", bonus = 14000, rarity = "Mythic",
        price = 330000000000000, worldId = "Space" },
    ["W2F10"] = { kind = "coin", name = "UFO Doodle", bonus = 19000, rarity = "Secret",
        price = 490000000000000, worldId = "Space" },
    ["W3F1"] = { kind = "coin", name = "Arcade Controllers", bonus = 22000, rarity = "Common",
        price = 9.7e16, worldId = "Cyber" },
    ["W3F2"] = { kind = "coin", name = "Holographic", bonus = 26000, rarity = "Common",
        price = 1.6e17, worldId = "Cyber" },
    ["W3F3"] = { kind = "coin", name = "Electric Lightning", bonus = 31000, rarity = "Rare",
        price = 2.7e17, worldId = "Cyber" },
    ["W3F4"] = { kind = "coin", name = "Neon Car", bonus = 36000, rarity = "Rare",
        price = 4.6e17, worldId = "Cyber" },
    ["W3F5"] = { kind = "coin", name = "Outrun Sunset", bonus = 43000, rarity = "Epic",
        price = 7.5e17, worldId = "Cyber" },
    ["W3F6"] = { kind = "coin", name = "Circuit Board", bonus = 50000, rarity = "Epic",
        price = 1.3e18, worldId = "Cyber" },
    ["W3F7"] = { kind = "coin", name = "Glitch", bonus = 59000, rarity = "Legendary",
        price = 2.1e18, worldId = "Cyber" },
    ["W3F8"] = { kind = "coin", name = "Neon Street", bonus = 70000, rarity = "Legendary",
        price = 3.6e18, worldId = "Cyber" },
    ["W3F9"] = { kind = "coin", name = "Neon City", bonus = 83000, rarity = "Mythic",
        price = 5.9e18, worldId = "Cyber" },
    ["W3F10"] = { kind = "coin", name = "Synthwave Grid", bonus = 98000, rarity = "Secret",
        price = 9.9e18, worldId = "Cyber" },
    ["W4F1"] = { kind = "coin", name = "Glacier Cave", bonus = 110000, rarity = "Common",
        price = 4.2e21, worldId = "Frozen" },
    ["W4F2"] = { kind = "coin", name = "Iceberg", bonus = 120000, rarity = "Common",
        price = 6.7e21, worldId = "Frozen" },
    ["W4F3"] = { kind = "coin", name = "Icicles", bonus = 140000, rarity = "Rare",
        price = 1.1e22, worldId = "Frozen" },
    ["W4F4"] = { kind = "coin", name = "Aurora", bonus = 160000, rarity = "Rare",
        price = 1.7e22, worldId = "Frozen" },
    ["W4F5"] = { kind = "coin", name = "Frost Crystal", bonus = 180000, rarity = "Epic",
        price = 2.6e22, worldId = "Frozen" },
    ["W4F6"] = { kind = "coin", name = "Polar Bears", bonus = 200000, rarity = "Epic",
        price = 4.6e22, worldId = "Frozen" },
    ["W4F7"] = { kind = "coin", name = "Snowflakes", bonus = 230000, rarity = "Legendary",
        price = 6.8e22, worldId = "Frozen" },
    ["W4F8"] = { kind = "coin", name = "Snowy Forest", bonus = 260000, rarity = "Legendary",
        price = 1.1e23, worldId = "Frozen" },
    ["W4F9"] = { kind = "coin", name = "Arctic Fox", bonus = 290000, rarity = "Mythic",
        price = 1.8e23, worldId = "Frozen" },
    ["W4F10"] = { kind = "coin", name = "Packed Snow", bonus = 330000, rarity = "Secret",
        price = 2.8e23, worldId = "Frozen" },
    ["W5F1"] = { kind = "coin", name = "Pine Sprigs", bonus = 370000, rarity = "Common",
        price = 4.2e25, worldId = "Winter" },
    ["W5F2"] = { kind = "coin", name = "Winter Berries", bonus = 410000, rarity = "Common",
        price = 6.7e25, worldId = "Winter" },
    ["W5F3"] = { kind = "coin", name = "Mittens", bonus = 450000, rarity = "Rare",
        price = 1.1e26, worldId = "Winter" },
    ["W5F4"] = { kind = "coin", name = "Scarves", bonus = 500000, rarity = "Rare",
        price = 1.7e26, worldId = "Winter" },
    ["W5F5"] = { kind = "coin", name = "Cable Knit", bonus = 550000, rarity = "Epic",
        price = 2.6e26, worldId = "Winter" },
    ["W5F6"] = { kind = "coin", name = "Mugs", bonus = 610000, rarity = "Epic",
        price = 4.6e26, worldId = "Winter" },
    ["W5F7"] = { kind = "coin", name = "Hot Cocoa", bonus = 670000, rarity = "Legendary",
        price = 6.8e26, worldId = "Winter" },
    ["W5F8"] = { kind = "coin", name = "Cozy Books", bonus = 740000, rarity = "Legendary",
        price = 1.1e27, worldId = "Winter" },
    ["W5F9"] = { kind = "coin", name = "Fairy Lights", bonus = 820000, rarity = "Mythic",
        price = 1.8e27, worldId = "Winter" },
    ["W5F10"] = { kind = "coin", name = "Cozy Cabin", bonus = 900000, rarity = "Secret",
        price = 2.8e27, worldId = "Winter" },
    ["W6F1"] = { kind = "coin", name = "Quartz", bonus = 980000, rarity = "Common",
        price = 4.2e29, worldId = "Gemstone" },
    ["W6F2"] = { kind = "coin", name = "Agate", bonus = 1100000, rarity = "Common",
        price = 6.7e29, worldId = "Gemstone" },
    ["W6F3"] = { kind = "coin", name = "Geode", bonus = 1200000, rarity = "Rare",
        price = 1.1e30, worldId = "Gemstone" },
    ["W6F4"] = { kind = "coin", name = "Citrine", bonus = 1300000, rarity = "Rare",
        price = 1.7e30, worldId = "Gemstone" },
    ["W6F5"] = { kind = "coin", name = "Amethyst", bonus = 1400000, rarity = "Epic",
        price = 2.6e30, worldId = "Gemstone" },
    ["W6F6"] = { kind = "coin", name = "Topaz", bonus = 1500000, rarity = "Epic",
        price = 4.6e30, worldId = "Gemstone" },
    ["W6F7"] = { kind = "coin", name = "Opal", bonus = 1600000, rarity = "Legendary",
        price = 6.8e30, worldId = "Gemstone" },
    ["W6F8"] = { kind = "coin", name = "Sapphire", bonus = 1800000, rarity = "Legendary",
        price = 1.1e31, worldId = "Gemstone" },
    ["W6F9"] = { kind = "coin", name = "Ruby", bonus = 1900000, rarity = "Mythic",
        price = 1.8e31, worldId = "Gemstone" },
    ["W6F10"] = { kind = "coin", name = "Diamond", bonus = 2100000, rarity = "Secret",
        price = 2.8e31, worldId = "Gemstone" },
    ["W7F1"] = { kind = "coin", name = "Campfire", bonus = 2300000, rarity = "Common",
        price = 4.2e33, worldId = "Volcano" },
    ["W7F2"] = { kind = "coin", name = "Embers", bonus = 2400000, rarity = "Common",
        price = 6.7e33, worldId = "Volcano" },
    ["W7F3"] = { kind = "coin", name = "Cinders", bonus = 2600000, rarity = "Rare",
        price = 1.1e34, worldId = "Volcano" },
    ["W7F4"] = { kind = "coin", name = "Scorch", bonus = 2800000, rarity = "Rare",
        price = 1.7e34, worldId = "Volcano" },
    ["W7F5"] = { kind = "coin", name = "Flames", bonus = 3000000, rarity = "Epic",
        price = 2.6e34, worldId = "Volcano" },
    ["W7F6"] = { kind = "coin", name = "Blaze", bonus = 3200000, rarity = "Epic",
        price = 4.6e34, worldId = "Volcano" },
    ["W7F7"] = { kind = "coin", name = "Lava", bonus = 3400000, rarity = "Legendary",
        price = 6.8e34, worldId = "Volcano" },
    ["W7F8"] = { kind = "coin", name = "Molten", bonus = 3600000, rarity = "Legendary",
        price = 1.1e35, worldId = "Volcano" },
    ["W7F9"] = { kind = "coin", name = "Inferno", bonus = 3900000, rarity = "Mythic",
        price = 1.8e35, worldId = "Volcano" },
    ["W7F10"] = { kind = "coin", name = "Phoenix", bonus = 4200000, rarity = "Secret",
        price = 2.8e35, worldId = "Volcano" },
    ["W8F1"] = { kind = "coin", name = "Orange", bonus = 4500000, rarity = "Common",
        price = 4.2e37, worldId = "Fruit" },
    ["W8F2"] = { kind = "coin", name = "Lemon", bonus = 4700000, rarity = "Common",
        price = 6.7e37, worldId = "Fruit" },
    ["W8F3"] = { kind = "coin", name = "Banana", bonus = 5000000, rarity = "Rare",
        price = 1.1e38, worldId = "Fruit" },
    ["W8F4"] = { kind = "coin", name = "Strawberry", bonus = 5300000, rarity = "Rare",
        price = 1.7e38, worldId = "Fruit" },
    ["W8F5"] = { kind = "coin", name = "Kiwi", bonus = 5600000, rarity = "Epic",
        price = 2.6e38, worldId = "Fruit" },
    ["W8F6"] = { kind = "coin", name = "Mango", bonus = 6000000, rarity = "Epic",
        price = 4.6e38, worldId = "Fruit" },
    ["W8F7"] = { kind = "coin", name = "Coconut", bonus = 6300000, rarity = "Legendary",
        price = 6.8e38, worldId = "Fruit" },
    ["W8F8"] = { kind = "coin", name = "Watermelon", bonus = 6700000, rarity = "Legendary",
        price = 1.1e39, worldId = "Fruit" },
    ["W8F9"] = { kind = "coin", name = "Pineapple", bonus = 7100000, rarity = "Mythic",
        price = 1.8e39, worldId = "Fruit" },
    ["W8F10"] = { kind = "coin", name = "Dragonfruit", bonus = 7600000, rarity = "Secret",
        price = 2.8e39, worldId = "Fruit" },
    ["R1"] = { kind = "robux", name = "Spade", bonus = 0, rarity = "Divine",
        productId = 3732087712, percent = 1.25 },
    ["R2"] = { kind = "robux", name = "Bubble", bonus = 0, rarity = "Ascendant",
        productId = 3732087716, percent = 3 },
    ["R3"] = { kind = "robux", name = "Glitched", bonus = 0, rarity = "Ethereal",
        productId = 3732087721, percent = 10 },
    ["Prismatic"] = { kind = "shop", name = "Prismatic Football", bonus = 1000, rarity = "Secret",
        productId = 3732614425 },
}

	RemoteSchema = {
		["Net.Training_RequestStart"] = { path = "Net.Training_RequestStart", kind = "RemoteEvent", params = { { "padName", "string" } }, minInterval = 5, status = "verified" },
		["Net.Training_Cancel"] = { path = "Net.Training_Cancel", kind = "RemoteEvent", params = { { "reason", "string?" } }, minInterval = 1, status = "verified" },
		["Net.BallLanded"] = { path = "Net.BallLanded", kind = "RemoteEvent", params = { { "shotId", "number" } }, minInterval = 1, status = "verified" },
		["Net.Football_Request"] = { path = "Net.Football_Request", kind = "RemoteFunction", params = { { "action", "string" }, { "footballId", "string?" } }, minInterval = 1, status = "verified" },
		["Net.RequestShot"] = { path = "Net.RequestShot", kind = "RemoteFunction", params = { { "chargePercent", "number" } }, minInterval = 1, status = "verified" },
		["Net.GetStudsRecord"] = { path = "Net.GetStudsRecord", kind = "RemoteFunction", params = {}, minInterval = 2, status = "verified" },
		["Net.World_Request"] = { path = "Net.World_Request", kind = "RemoteFunction", params = { { "action", "string" }, { "worldId", "string?" } }, minInterval = 3, status = "verified" },
		["Net.Pets_Request"] = { path = "Net.Pets_Request", kind = "RemoteFunction", params = { { "action", "string" }, { "arg", "any?" } }, minInterval = 1, status = "verified" },
		["Net.Egg_Hatch"] = { path = "Net.Egg_Hatch", kind = "RemoteFunction", params = { { "eggId", "string" }, { "count", "number" }, { "markedNames", "table" }, { "fast", "boolean" } }, minInterval = 1, status = "verified" },
		["Net.Rewards_Request"] = { path = "Net.Rewards_Request", kind = "RemoteFunction", params = { { "kind", "string" }, { "index", "number?" } }, minInterval = 1, status = "verified" },
		["Net.Rebirth_Request"] = { path = "Net.Rebirth_Request", kind = "RemoteFunction", params = {}, minInterval = 2, status = "verified" },
		["Net.Potion_Use"] = { path = "Net.Potion_Use", kind = "RemoteFunction", params = { { "kind", "string" } }, minInterval = 1, status = "verified" },
		["Net.RequestProfileData"] = { path = "Net.RequestProfileData", kind = "RemoteFunction", params = {}, minInterval = 10, status = "verified" },
		["Net.RequestStatsSnapshot"] = { path = "Net.RequestStatsSnapshot", kind = "RemoteFunction", params = {}, minInterval = 10, status = "verified" },
		["Net.RequestLeaderboardPage"] = { path = "Net.RequestLeaderboardPage", kind = "RemoteFunction", params = { { "boardName", "string" }, { "period", "string" }, { "opts", "table" } }, minInterval = 5, status = "verified" },
		["Net.RequestLikesBoard"] = { path = "Net.RequestLikesBoard", kind = "RemoteFunction", params = {}, minInterval = 10, status = "verified" },
		["Net.UpdateSetting"] = { path = "Net.UpdateSetting", kind = "RemoteEvent", params = { { "setting", "string" }, { "value", "boolean" } }, minInterval = 1, status = "verified" },
		["Net.AutoThrowState"] = { path = "Net.AutoThrowState", kind = "RemoteEvent", params = { { "active", "boolean" } }, minInterval = 1, status = "verified" },
		["Net.AutoRebirthState"] = { path = "Net.AutoRebirthState", kind = "RemoteEvent", params = { { "active", "boolean" } }, minInterval = 1, status = "verified" },
		["Net.Egg_Hatched"] = { path = "Net.Egg_Hatched", kind = "RemoteEvent", params = { { "eggId", "string" }, { "count", "number" } }, minInterval = 1, status = "verified" },
		["Net.Analytics_Client"] = { path = "Net.Analytics_Client", kind = "RemoteEvent", params = { { "kind", "string" }, { "payload", "table" } }, minInterval = 60, status = "verified" },
		["Net.RebirthHint_Report"] = { path = "Net.RebirthHint_Report", kind = "RemoteEvent", params = {}, minInterval = 60, status = "verified" },
	}

	local function isEnabled(actionName)
		if FarmState.flags[actionName] then
			return true
		end
		if FarmState.flags.AutoProgress then
			local chain = { Train = true, Throw = true, BuyFootball = true, Hatch = true, EquipBest = true, Rebirth = true }
			if chain[actionName] then
				return true
			end
		end
		return false
	end

	local sequencer = {}
	do
		local queue = {}
		local running = false
		local currentToken = nil

		local function clearQueued()
			for i = #queue, 1, -1 do
				local job = queue[i]
				if job.cancelled then
					table.remove(queue, i)
				end
			end
		end

		function sequencer.submit(job)
			for _, existing in ipairs(queue) do
				if existing.owner == job.owner and existing.target == job.target and not existing.cancelled then
					return
				end
			end
			job.token = { cancelled = false }
			job.submittedAt = os.clock()
			table.insert(queue, job)
			table.sort(queue, function(a, b)
				local ap = a.priority or 5
				local bp = b.priority or 5
				local aw = os.clock() - a.submittedAt
				local bw = os.clock() - b.submittedAt
				local apBoost = ap + math.min(2, aw / 10)
				local bpBoost = bp + math.min(2, bw / 10)
				if apBoost == bpBoost then
					return aw > bw
				end
				return apBoost > bpBoost
			end)
		end

		function sequencer.clear()
			for _, job in ipairs(queue) do
				job.cancelled = true
			end
			table.clear(queue)
			if currentToken then
				currentToken.cancelled = true
			end
		end

		function sequencer.removeOwner(owner)
			for i = #queue, 1, -1 do
				if queue[i].owner == owner then
					queue[i].cancelled = true
					table.remove(queue, i)
				end
			end
		end

		function sequencer.busy()
			return running or #queue > 0
		end

		local function runJob(job)
			local token = job.token
			currentToken = token
			local ok, err = pcall(job.run, token)
			currentToken = nil
			if not ok then
				FarmState.status = "Job " .. tostring(job.owner) .. " failed: " .. tostring(err)
			end
			local endAt = os.clock() + ActionDelay
			while os.clock() < endAt and not token.cancelled and not Handle.Unloaded do
				task.wait(0.1)
			end
		end

		setLoop("ActionSequencer", function()
			return true
		end, function()
			return 0.1
		end, function()
			clearQueued()
			if not running and #queue > 0 then
				local job = table.remove(queue, 1)
				if job.cancelled then
					return
				end
				running = true
				FarmState.currentAction = job.owner
				local startAt = os.clock()
				local finished = false
				local runner = task.spawn(function()
					runJob(job)
					finished = true
				end)
				while not finished and os.clock() - startAt < JobTimeout do
					if job.token.cancelled or Handle.Unloaded then
						job.token.cancelled = true
						task.cancel(runner)
						finished = true
					end
					task.wait(0.25)
				end
				if not finished then
					job.token.cancelled = true
				end
				running = false
				FarmState.currentAction = "None"
			end
		end)
	end

	local MovementEngine = {}
	do
		local marker = nil

		local function ensureMarker()
			if marker and marker.Parent then
				return marker
			end
			marker = Instance.new("Part")
			marker.Name = "RFC_DestinationMarker"
			marker.Size = Vector3.new(1.4, 0.2, 1.4)
			marker.Color = Color3.fromRGB(80, 200, 255)
			marker.Material = Enum.Material.Neon
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.CastShadow = false
			marker.Transparency = 1
			onCleanup(function()
				if marker then
					marker:Destroy()
					marker = nil
				end
			end)
			return marker
		end

		local function showMarker(position)
			if not FarmState.flags.ShowMarker then
				return
			end
			local m = ensureMarker()
			m.Position = position + Vector3.new(0, 0.15, 0)
			m.Transparency = 0
			m.Parent = Workspace
		end

		local function hideMarker()
			if marker then
				marker.Transparency = 1
				if marker.Parent then
					marker.Parent = nil
				end
			end
		end

		local function alive()
			return getCharacter() ~= nil
		end

		local function currentSpeed()
			local _, humanoid, _ = getCharacter()
			local speed = humanoid and humanoid.WalkSpeed or 16
			if speed <= 0 then
				speed = 1
			end
			return speed
		end

		local function waitInterruptible(token, seconds)
			local endAt = os.clock() + seconds
			while os.clock() < endAt do
				if Handle.Unloaded or (token and token.cancelled) then
					return false
				end
				if not alive() then
					return false
				end
				task.wait(math.min(0.1, math.max(0.03, endAt - os.clock())))
			end
			return true
		end

		local function postMoveDelay(token)
			return waitInterruptible(token, PostMoveDelay)
		end

		local function moveClickTo(position, token)
			local char, humanoid, root = getCharacter()
			if not (char and humanoid and root) then
				return false
			end
			local arrived = false
			local done = false
			local conn
			conn = track(humanoid.MoveToFinished:Connect(function(reached)
				arrived = reached
				done = true
			end))
			local startedAt = os.clock()
			local reissueAt = os.clock() + 1.5
			while not done do
				if Handle.Unloaded or (token and token.cancelled) or not alive() then
					break
				end
				if os.clock() - startedAt > FarmState.numbers.MoveTimeout then
					break
				end
				if os.clock() >= reissueAt then
					humanoid:MoveTo(position)
					reissueAt = os.clock() + math.random(1, 2)
				end
				task.wait(0.1)
			end
			if conn then
				pcall(function()
					conn:Disconnect()
				end)
			end
			if done and arrived then
				return true
			end
			if not (Handle.Unloaded or (token and token.cancelled)) and alive() then
				return MovementEngine.moveRaw(position, token, "Tween")
			end
			return false
		end

		local function moveTween(position, token)
			local char, humanoid, root = getCharacter()
			if not (char and humanoid and root) then
				return false
			end
			local speed = currentSpeed() * FarmState.numbers.TweenSpeed
			local distance = (root.Position - position).Magnitude
			if speed <= 0 then
				speed = 1
			end
			local duration = math.max(0.05, distance / speed)
			local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
			onCleanup(function()
				pcall(function()
					tween:Cancel()
					tween:Destroy()
				end)
			end)
			tween:Play()
			local startAt = os.clock()
			while os.clock() - startAt < duration do
				if Handle.Unloaded or (token and token.cancelled) or not alive() then
					pcall(function()
						tween:Cancel()
					end)
					return false
				end
				if os.clock() - startAt > 1 then
					local newSpeed = currentSpeed()
					if newSpeed > 0 then
						speed = newSpeed * FarmState.numbers.TweenSpeed
						distance = (root.Position - position).Magnitude
						duration = math.max(0.05, distance / speed)
					end
				end
				task.wait(0.1)
			end
			return true
		end

		local function moveTeleport(position, token)
			local char, humanoid, root = getCharacter()
			if not (char and humanoid and root) then
				return false
			end
			root.CFrame = CFrame.new(position)
			return true
		end

		function MovementEngine.moveRaw(position, token, methodOverride)
			local method = methodOverride or FarmState.selections.MovementMethod or "Click To Move"
			showMarker(position)
			local ok = false
			if method == "Teleport" then
				ok = moveTeleport(position, token)
				if ok then
					postMoveDelay(token)
				end
			elseif method == "Tween" then
				ok = moveTween(position, token)
				if ok then
					postMoveDelay(token)
				end
			else
				ok = moveClickTo(position, token)
			end
			hideMarker()
			return ok
		end

		function MovementEngine.moveTo(position, token)
			return MovementEngine.moveRaw(position, token, nil)
		end

		function MovementEngine.cancel()
			hideMarker()
		end
	end

	local CharacterController = {}
	do
		local registrations = {}
		local originals = {}

		function CharacterController.register(feature, property, value, restoreValue)
			registrations[feature .. "_" .. property] = { feature = feature, property = property, value = value }
			if originals[property] == nil then
				originals[property] = restoreValue
			end
			CharacterController.apply()
		end

		function CharacterController.unregister(feature)
			for key, reg in pairs(registrations) do
				if reg.feature == feature then
					registrations[key] = nil
				end
			end
			CharacterController.apply()
		end

		function CharacterController.apply()
			local _, humanoid, _ = getCharacter()
			if not humanoid then
				return
			end
			for _, reg in pairs(registrations) do
				pcall(function()
					if reg.property == "Anchored" then
						local _, _, root = getCharacter()
						if root then
							root.Anchored = reg.value
						end
					end
				end)
			end
		end

		function CharacterController.restoreAll()
			local _, humanoid, _ = getCharacter()
			if not humanoid then
				return
			end
			for property, original in pairs(originals) do
				pcall(function()
					if property == "Anchored" then
						local _, _, root = getCharacter()
						if root then
							root.Anchored = original
						end
					end
				end)
			end
		end

		onCleanup(CharacterController.restoreAll)
	end

	local function padPosition(padName)
		local padsFolder = Workspace:FindFirstChild("TrainingPads")
		if not padsFolder then
			return nil
		end
		local padModel = padsFolder:FindFirstChild(padName)
		if not padModel then
			return nil
		end
		local passPad = padModel:FindFirstChild("PassPad")
		if not passPad then
			return padModel:GetPivot().Position
		end
		local plate = passPad:FindFirstChild("plate")
		if plate and plate:IsA("BasePart") then
			return plate.Position
		end
		return passPad:GetPivot().Position
	end

	local function currentWorldId()
		local world = LocalPlayer:GetAttribute("CurrentWorld")
		if type(world) == "string" and GameData.Training.WorldFactor[world] then
			return world
		end
		return GameData.Worlds.FIRST
	end

	local function requiredRebirths(padName)
		local pad = GameData.Training.Pads[padName]
		if not pad or pad.productId then
			return 0
		end
		local byWorld = GameData.Training.RebirthsByWorld[currentWorldId()] or GameData.Training.RebirthsByWorld.MainZone
		return byWorld[pad.order] or 0
	end

	local function padUnlocked(padName)
		local pad = GameData.Training.Pads[padName]
		if not pad then
			return false
		end
		if pad.productId then
			local owned = LocalPlayer:GetAttribute("ZonesOwned")
			if type(owned) ~= "string" then
				return false
			end
			return table.find(string.split(owned, ","), padName) ~= nil
		end
		local rebirths = tonumber(getAttr("Rebirths")) or 0
		return rebirths >= requiredRebirths(padName)
	end

	local function bestPad()
		local rebirths = tonumber(getAttr("Rebirths")) or 0
		local best = nil
		for padName, pad in pairs(GameData.Training.Pads) do
			if pad.productId == nil and rebirths >= requiredRebirths(padName) then
				if not best or pad.order > best.order then
					best = pad
					best.name = padName
				end
			end
		end
		if best then
			return best.name
		end
		return "01_Backyard_Rookie"
	end

	local function atMaxLevel()
		local level = tonumber(getAttr("Level")) or 1
		local maxLevel = tonumber(getAttr("MaxLevel")) or level
		return level >= maxLevel
	end

	local Actions = {}

	local nextUnboughtFootball
	local bestEgg
	local tutorialActive

	local function tableTrue(t)
		for _, v in pairs(t) do
			if v == true then
				return true
			end
		end
		return false
	end

	Actions.Train = {
		name = "Train", priority = 5, resources = { character = true },
		canRun = function()
			return isEnabled("Train") and getAttr("IsTrainMode") ~= true and not sequencer.busy()
		end,
		run = function(token)
			local padName = FarmState.selections.TrainingPad or bestPad()
			if not padUnlocked(padName) then
				FarmState.status = "Training pad locked: " .. padName
				return
			end
			local pos = padPosition(padName)
			if not pos then
				FarmState.status = "Training pad not found: " .. padName
				return
			end
			local moved = MovementEngine.moveTo(pos + Vector3.new(0, 3, 0), token)
			if not moved then
				return
			end
			fire("Net.Training_RequestStart", padName)
			FarmState.status = "Training on " .. padName
		end,
	}

	Actions.Throw = {
		name = "Throw", priority = 6, resources = { character = true },
		canRun = function()
			return isEnabled("Throw") and getAttr("IsTrainMode") == true and getAttr("HasPower") ~= false
		end,
		run = function(token)
			local charge = 85 + math.random() * 14
			local ok, result = fireWhenReady("Net.RequestShot", token, charge)
			if not ok or typeof(result) ~= "table" then
				FarmState.status = "Shot request failed"
				return
			end
			local shotId = result.shotId
			if type(shotId) == "number" then
				task.delay(math.max(1, tonumber(result.flightTime) or 2), function()
					if not Handle.Unloaded then
						fireWhenReady("Net.BallLanded", token, shotId)
					end
				end)
			end
			FarmState.status = "Threw at " .. math.floor(charge) .. "% charge"
		end,
	}

	Actions.BuyFootball = {
		name = "BuyFootball", priority = 7, resources = { character = false },
		canRun = function()
			if not isEnabled("BuyFootball") then
				return false
			end
			return nextUnboughtFootball() ~= nil
		end,
		run = function(token)
			local ball = nextUnboughtFootball()
			if not ball then
				return
			end
			if getCoins() < (ball.price or 0) then
				FarmState.status = "Not enough coins for " .. ball.name
				return
			end
			local ok, result = fireWhenReady("Net.Football_Request", token, "buy", ball.id)
			if ok and typeof(result) == "table" then
				if result.ok then
					FarmState.status = "Bought football " .. ball.name
				elseif result.message then
					FarmState.status = tostring(result.message)
				end
			end
		end,
	}

	Actions.Hatch = {
		name = "Hatch", priority = 8, resources = { character = false },
		canRun = function()
			return isEnabled("Hatch") and #PetState.pets < PetState.maxPets
		end,
		run = function(token)
			local eggId = FarmState.selections.Egg or bestEgg()
			if not eggId then
				FarmState.status = "No affordable egg"
				return
			end
			local egg = GameData.Eggs[eggId]
			if not egg then
				return
			end
			if egg.products then
				notify("Egg " .. eggId .. " is a Robux egg, not automated", "robuxegg")
				return
			end
			if getCoins() < (egg.price or 0) then
				FarmState.status = "Not enough coins for egg " .. eggId
				return
			end
			local count = tonumber(FarmState.selections.HatchCount) or 1
			if count == 3 and getAttr("TripleHatchGamepass") ~= true then
				count = 1
			end
			local fast = getAttr("FastHatchGamepass") == true
			local ok, result = fireWhenReady("Net.Egg_Hatch", token, eggId, count, {}, fast)
			if ok and typeof(result) == "table" then
				if result.ok then
					FarmState.status = "Hatched " .. tostring(count) .. " from " .. eggId
				elseif result.message then
					FarmState.status = tostring(result.message)
				end
			end
		end,
	}

	Actions.EquipBest = {
		name = "EquipBest", priority = 9, resources = { character = false },
		canRun = function()
			if not isEnabled("EquipBest") then
				return false
			end
			return #PetState.pets > 0
		end,
		run = function(token)
			local ok, result = fireWhenReady("Net.Pets_Request", token, "equipBest")
			if ok and typeof(result) == "table" and result.ok then
				FarmState.status = "Equipped best pets"
			end
		end,
	}

	Actions.Rebirth = {
		name = "Rebirth", priority = 10, resources = { character = false },
		canRun = function()
			return isEnabled("Rebirth") and atMaxLevel()
		end,
		run = function(token)
			local ok, result = fireWhenReady("Net.Rebirth_Request", token)
			if ok and typeof(result) == "table" then
				if result.ok then
					FarmState.status = "Rebirthed"
				elseif result.reason == "notMax" then
					FarmState.status = "Need max level to rebirth"
				end
			end
		end,
	}

	Actions.Tutorial = {
		name = "Tutorial", priority = 2, resources = { character = false },
		canRun = function()
			return isEnabled("AutoTutorial") and tutorialActive()
		end,
		run = function(token)
			local step = tonumber(getAttr("TutorialStep")) or 0
			local total = #GameData.Progression.Tutorial.steps
			if step <= 0 or step > total then
				return
			end
			local need = GameData.Progression.Tutorial.steps[step]
			if need == "Train" and getAttr("IsTrainMode") ~= true then
				local padName = bestPad()
				local pos = padPosition(padName)
				if pos then
					MovementEngine.moveTo(pos + Vector3.new(0, 3, 0), token)
					fireWhenReady("Net.Training_RequestStart", token, padName)
				end
			elseif need == "Shoot" and getAttr("IsTrainMode") == true then
				local charge = 85 + math.random() * 14
				local ok, result = fireWhenReady("Net.RequestShot", token, charge)
				if ok and typeof(result) == "table" and type(result.shotId) == "number" then
					task.delay(math.max(1, tonumber(result.flightTime) or 2), function()
						if not Handle.Unloaded then
							fireWhenReady("Net.BallLanded", token, result.shotId)
						end
					end)
				end
			elseif need == "Hatch" then
				local eggId = bestEgg()
				if eggId then
					fireWhenReady("Net.Egg_Hatch", token, eggId, 1, {}, false)
				end
			elseif need == "Football" then
				local ball = nextUnboughtFootball()
				if ball then
					fireWhenReady("Net.Football_Request", token, "buy", ball.id)
				end
			end
			FarmState.status = "Tutorial step " .. step .. "/" .. total .. ": " .. need
		end,
	}

	local ActionOrder = {
		Actions.Tutorial, Actions.Train, Actions.Throw, Actions.BuyFootball,
		Actions.Hatch, Actions.EquipBest, Actions.Rebirth,
	}

	local function nextUnboughtFootballImpl()
		local owned = LocalPlayer:GetAttribute("FootballsOwned")
		local ownedSet = {}
		if type(owned) == "string" then
			for id in string.gmatch(owned, "[^,]+") do
				ownedSet[id] = true
			end
		end
		local currentWorld = currentWorldId()
		local best = nil
		for id, ball in pairs(GameData.Footballs) do
			if ball.kind == "coin" and not ownedSet[id] then
				local worldId = ball.worldId or "MainZone"
				if worldId == currentWorld and (not best or (ball.price or 0) < (best.price or 0)) then
					best = ball
					best.id = id
				end
			end
		end
		return best
	end
	nextUnboughtFootball = nextUnboughtFootballImpl

	local function bestEggImpl()
		local currentWorld = currentWorldId()
		local worldEggs = {}
		for id, egg in pairs(GameData.Eggs) do
			if egg.world == currentWorld and not egg.products and not egg.hidden then
				table.insert(worldEggs, { id = id, order = egg.order or 0, price = egg.price or 0 })
			end
		end
		table.sort(worldEggs, function(a, b)
			return a.order < b.order
		end)
		local coins = getCoins()
		for _, entry in ipairs(worldEggs) do
			if coins >= entry.price then
				return entry.id
			end
		end
		if #worldEggs > 0 then
			return worldEggs[1].id
		end
		return nil
	end
	bestEgg = bestEggImpl

	local function tutorialActiveImpl()
		local step = tonumber(getAttr("TutorialStep")) or 0
		return step > 0 and step <= #GameData.Progression.Tutorial.steps
	end
	tutorialActive = tutorialActiveImpl

	local FarmOrchestrator = {}
	do
		local roundRobin = 0
		setLoop("FarmOrchestrator", function()
			return FarmState.flags.AutoProgress or tableTrue(FarmState.flags)
		end, function()
			return 0.3
		end, function()
			if getAttr("IsTrainMode") == true and getAttr("TutorialStep") ~= nil and tutorialActive() then
				local step = tonumber(getAttr("TutorialStep")) or 0
				local need = GameData.Progression.Tutorial.steps[step]
				if need ~= "Train" then
					return
				end
			end
			roundRobin = roundRobin + 1
			local candidates = {}
			for _, action in ipairs(ActionOrder) do
				if action.canRun() then
					table.insert(candidates, action)
				end
			end
			if #candidates == 0 then
				return
			end
			local pick = candidates[(roundRobin % #candidates) + 1]
			sequencer.submit({
				owner = pick.name,
				target = pick.name,
				priority = pick.priority,
				run = pick.run,
			})
		end)
	end

	local DirectFire = {}
	do
		setLoop("TimedRewards", function()
			return FarmState.flags.AutoTimed
		end, function()
			return 5
		end, function()
			local claimed = getAttr("TimedClaimed")
			local claimedSet = {}
			if type(claimed) == "string" then
				for idx in string.gmatch(claimed, "%d+") do
					claimedSet[tonumber(idx)] = true
				end
			end
			local startAt = tonumber(getAttr("TimedStart")) or 0
			local bonus = tonumber(getAttr("TimedBonus")) or 0
			local now = Workspace:GetServerTimeNow()
			local elapsed = now - startAt + bonus
			for idx, entry in ipairs(GameData.Rewards.Timed) do
				if not claimedSet[idx] and elapsed >= entry.minutes * 60 then
					local ok, result = fire("Net.Rewards_Request", "timed", idx)
					if ok and typeof(result) == "table" and result.ok then
						FarmState.status = "Claimed timed reward " .. idx
					end
					return
				end
			end
		end)

		setLoop("DailyReward", function()
			return FarmState.flags.AutoDaily
		end, function()
			return 30
		end, function()
			local nextAt = tonumber(getAttr("DailyNextAt")) or 0
			if nextAt > 0 and Workspace:GetServerTimeNow() >= nextAt then
				local ok, result = fire("Net.Rewards_Request", "daily")
				if ok and typeof(result) == "table" and result.ok then
					FarmState.status = "Claimed daily reward"
				end
			end
		end)

		setLoop("FreeSpin", function()
			return FarmState.flags.AutoSpin
		end, function()
			return 30
		end, function()
			local nextSpin = tonumber(getAttr("NextFreeSpinAt")) or 0
			if nextSpin > 0 and Workspace:GetServerTimeNow() >= nextSpin then
				local ok, result = fire("Net.Rewards_Request", "spin")
				if ok and typeof(result) == "table" and result.ok then
					FarmState.status = "Spun the wheel"
				end
			end
		end)

		setLoop("AutoRebirthNative", function()
			return FarmState.flags.AutoRebirthNative
		end, function()
			return 5
		end, function()
			local active = getAttr("AutoRebirthActive") == true
			if not active and atMaxLevel() then
				fire("Net.AutoRebirthState", true)
			elseif active and not atMaxLevel() then
				fire("Net.AutoRebirthState", false)
			end
		end)
	end

	local function setupStatisticsTab()
		local tab = Window:CreateTab({ Name = "Statistics" })
		table.insert(Handle.Tabs, tab)
		local _, _, leaderPara = tab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
		local _, _, attrPara = tab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
		local leaderController = leaderPara
		local attrController = attrPara
		local statsDirty = true

		local function markDirty()
			statsDirty = true
		end

		task.spawn(function()
			local leaderstats = LocalPlayer:WaitForChild("leaderstats", 10)
			if leaderstats then
				track(leaderstats.ChildAdded:Connect(markDirty))
				track(leaderstats.ChildRemoved:Connect(markDirty))
				for _, child in ipairs(leaderstats:GetChildren()) do
					if child:IsA("ValueBase") then
						track(child.Changed:Connect(markDirty))
					end
				end
			end
			track(LocalPlayer.AttributeChanged:Connect(markDirty))
		end)

		setLoop("StatisticsRefresh", function()
			return true
		end, function()
			return 0.5
		end, function()
			if not statsDirty then
				return
			end
			statsDirty = false
			local leaderLines = {}
			local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
			if leaderstats then
				for _, child in ipairs(leaderstats:GetChildren()) do
					local value
					if child:IsA("ValueBase") then
						value = tonumber(child.Value) or child.Value
						if type(value) == "number" then
							value = thousands(value)
						else
							value = tostring(value)
						end
					else
						value = typeof(child)
					end
					table.insert(leaderLines, child.Name .. ": " .. value)
				end
			end
			table.sort(leaderLines)
			local leaderText = #leaderLines > 0 and table.concat(leaderLines, "\n") or "No data"
			pcall(function()
				leaderController:SetContent(leaderText)
			end)

			local attrLines = {}
			local attrs = LocalPlayer:GetAttributes()
			for name, value in pairs(attrs) do
				local text
				if type(value) == "number" then
					text = thousands(value)
				elseif type(value) == "boolean" then
					text = tostring(value)
				else
					text = tostring(value)
				end
				table.insert(attrLines, name .. ": " .. text)
			end
			table.sort(attrLines)
			local attrText = #attrLines > 0 and table.concat(attrLines, "\n") or "No data"
			pcall(function()
				attrController:SetContent(attrText)
			end)
		end)
	end

	local function setupAutoFarmTab()
		local tab = Window:CreateTab({ Name = "Auto Farm" })
		table.insert(Handle.Tabs, tab)
		local farmToggles = {}
		tab:CreateSection({ Name = "Core Automations", Description = "Master chain runs earn spend unlock rebirth in game order" })
		table.insert(farmToggles, tab:CreateToggle({
			Name = "Auto Progress",
			Description = "Runs the full chain: train, throw, buy football, hatch, equip best, rebirth",
			Flag = flagPrefix .. "AutoProgress",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.AutoProgress = state
			end,
		}))
		table.insert(farmToggles, tab:CreateToggle({
			Name = "Auto Train",
			Description = "Walks to the best unlocked training pad and starts training via Training_RequestStart",
			Flag = flagPrefix .. "Train",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.Train = state
				if not state then
					sequencer.removeOwner("Train")
				end
			end,
		}))
		table.insert(farmToggles, tab:CreateToggle({
			Name = "Auto Throw",
			Description = "Throws the ball while training using RequestShot and BallLanded at 85 to 99 percent charge",
			Flag = flagPrefix .. "Throw",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.Throw = state
				if not state then
					sequencer.removeOwner("Throw")
				end
			end,
		}))
		table.insert(farmToggles, tab:CreateToggle({
			Name = "Stop Training",
			Description = "One-shot: leaves the current training session via Training_Cancel",
			Flag = flagPrefix .. "StopTraining",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.StopTraining = state
			end,
		}))
		Handle.FarmToggles = farmToggles
		tab:CreateSection({ Name = "Selections", Description = "Dropdowns only store selection, never fire remotes" })
		local padNames = {}
		for padName in pairs(GameData.Training.Pads) do
			table.insert(padNames, padName)
		end
		table.sort(padNames)
		tab:CreateDropdown({
			Name = "Training Pad",
			Description = "Pad used by Auto Train, default is the best unlocked pad",
			Options = padNames,
			CurrentOption = padNames[1],
			Flag = flagPrefix .. "TrainingPad",
			Callback = function(option)
				FarmState.selections.TrainingPad = option
			end,
		})
		local _, _, statusPara = tab:CreateParagraph({ Title = "Farm Status", Content = "No data" })
		local statusController = statusPara
		setLoop("FarmStatus", function()
			return true
		end, function()
			return 0.5
		end, function()
			local text = "Action: " .. FarmState.currentAction .. "\nStatus: " .. FarmState.status .. "\nWorld: " .. currentWorldId()
			pcall(function()
				statusController:SetContent(text)
			end)
		end)
	end

	local function setupProgressTab()
		local tab = Window:CreateTab({ Name = "Rebirth and Progress" })
		table.insert(Handle.Tabs, tab)
		local progressToggles = {}
		tab:CreateSection({ Name = "Rebirth", Description = "Rebirth fires Rebirth_Request only at MaxLevel" })
		table.insert(progressToggles, tab:CreateToggle({
			Name = "Auto Rebirth",
			Description = "Fires Rebirth_Request when Level equals MaxLevel, normal completion",
			Flag = flagPrefix .. "Rebirth",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.Rebirth = state
			end,
		}))
		table.insert(progressToggles, tab:CreateToggle({
			Name = "Use Game Auto Rebirth",
			Description = "Toggles the game's own AutoRebirthState remote instead of manual requests",
			Flag = flagPrefix .. "AutoRebirthNative",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.AutoRebirthNative = state
			end,
		}))
		Handle.ProgressToggles = progressToggles
		local _, _, goalPara = tab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
		local goalController = goalPara
		setLoop("NextGoal", function()
			return true
		end, function()
			return 1
		end, function()
			local level = tonumber(getAttr("Level")) or 1
			local maxLevel = tonumber(getAttr("MaxLevel")) or level
			local rebirths = tonumber(getAttr("Rebirths")) or 0
			local lines = {}
			if level >= maxLevel then
				table.insert(lines, "Rebirth ready: Level " .. level .. " / " .. maxLevel)
				table.insert(lines, "Next boost after rebirth: " .. (rebirths + 1) * 100 .. "%")
			else
				table.insert(lines, "Level " .. level .. " / " .. maxLevel)
				local progress = tonumber(getAttr("LevelProgress")) or 0
				table.insert(lines, "Level progress: " .. math.floor(progress * 100) .. "%")
			end
			local padName = bestPad()
			local pad = GameData.Training.Pads[padName]
			table.insert(lines, "Best pad: " .. padName .. " at mult " .. tostring(pad.mult) .. "x")
			local ball = nextUnboughtFootball()
			if ball then
				table.insert(lines, "Next football: " .. ball.name .. " for " .. thousands(ball.price or 0) .. " coins")
				table.insert(lines, "Coins now: " .. thousands(getCoins()))
			else
				table.insert(lines, "All footballs in this world bought")
			end
			pcall(function()
				goalController:SetContent(table.concat(lines, "\n"))
			end)
		end)
	end

	local function setupShopEggsTab()
		local tab = Window:CreateTab({ Name = "Shop and Eggs" })
		table.insert(Handle.Tabs, tab)
		local shopToggles = {}
		Handle.ShopToggles = shopToggles
		tab:CreateSection({ Name = "Football Shop", Description = "Buys and equips coin footballs via Football_Request" })
		table.insert(shopToggles, tab:CreateToggle({
			Name = "Auto Buy Football",
			Description = "Buys the cheapest unbought coin football of the current world when affordable",
			Flag = flagPrefix .. "BuyFootball",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.BuyFootball = state
			end,
		}))
		local ballIds = {}
		for id, ball in pairs(GameData.Footballs) do
			if ball.kind == "coin" then
				table.insert(ballIds, id)
			end
		end
		table.sort(ballIds)
		if #ballIds > 0 then
			tab:CreateDropdown({
				Name = "Football Target",
				Description = "Selection used by manual equip, callback only stores it",
				Options = ballIds,
				CurrentOption = ballIds[1],
				Flag = flagPrefix .. "FootballTarget",
				Callback = function(option)
					FarmState.selections.Football = option
				end,
			})
		end
		tab:CreateButton({
			Name = "Equip Selected Football",
			Description = "Submits one equip job for the selected football via Football_Request equip",
			Interact = "Equip",
			Callback = function()
				sequencer.submit({
					owner = "EquipFootball",
					target = FarmState.selections.Football or "Starter",
					priority = 4,
					run = function(token)
						fireWhenReady("Net.Football_Request", token, "equip", FarmState.selections.Football or "Starter")
					end,
				})
			end,
		})
		tab:CreateSection({ Name = "Egg Hatching", Description = "Hatches eggs via Egg_Hatch with the game's own counts" })
		table.insert(shopToggles, tab:CreateToggle({
			Name = "Auto Hatch",
			Description = "Hatches the best affordable egg of the current world repeatedly",
			Flag = flagPrefix .. "Hatch",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.Hatch = state
			end,
		}))
		local eggIds = {}
		for id, egg in pairs(GameData.Eggs) do
			if not egg.products and not egg.hidden then
				table.insert(eggIds, id)
			end
		end
		table.sort(eggIds)
		if #eggIds > 0 then
			tab:CreateDropdown({
				Name = "Egg Target",
				Description = "Egg used by Auto Hatch, default is best affordable",
				Options = eggIds,
				CurrentOption = eggIds[1],
				Flag = flagPrefix .. "Egg",
				Callback = function(option)
					FarmState.selections.Egg = option
				end,
			})
		end
		tab:CreateDropdown({
			Name = "Hatch Count",
			Description = "Amount the game defines: 1 or 3, 3 requires the Triple Hatch gamepass",
			Options = { "1", "3" },
			CurrentOption = "1",
			Flag = flagPrefix .. "HatchCount",
			Callback = function(option)
				FarmState.selections.HatchCount = option
			end,
		})
		tab:CreateSection({ Name = "Pets", Description = "Pet actions via Pets_Request" })
		table.insert(shopToggles, tab:CreateToggle({
			Name = "Auto Equip Best",
			Description = "Runs equipBest after hatches via Pets_Request equipBest",
			Flag = flagPrefix .. "EquipBest",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.EquipBest = state
			end,
		}))
		tab:CreateButton({
			Name = "Unequip All Pets",
			Description = "One-shot Pets_Request unequipAll job",
			Interact = "Unequip All",
			Callback = function()
				sequencer.submit({
					owner = "UnequipAll",
					target = "pets",
					priority = 4,
					run = function(token)
						fireWhenReady("Net.Pets_Request", token, "unequipAll")
					end,
				})
			end,
		})
		tab:CreateDropdown({
			Name = "Minimum Rarity",
			Description = "Rarity filter applied before any pet remote fires, from PetConfig Rarities order",
			Options = GameData.RarityOrder,
			CurrentOption = GameData.RarityOrder[1],
			Flag = flagPrefix .. "MinRarity",
			Callback = function(option)
				FarmState.selections.MinRarity = option
			end,
		})
	end

	local function setupProgressSkipTab()
		local tab = Window:CreateTab({ Name = "Progress Skip" })
		table.insert(Handle.Tabs, tab)
		tab:CreateSection({ Name = "Tutorial", Description = "Tutorial from TutorialClient: steps Train Shoot Hatch Football Train, server driven" })
		local tutorialToggle = tab:CreateToggle({
			Name = "Auto Tutorial",
			Description = "Completes tutorial steps in order by normal completion using verified remotes",
			Flag = flagPrefix .. "AutoTutorial",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.AutoTutorial = state
			end,
		})
		local skipTutToggle = tab:CreateToggle({
			Name = "Skip Tutorial",
			Description = "Not available: the game does not offer this skip",
			Flag = flagPrefix .. "SkipTutorialNotify",
			CurrentValue = false,
			Callback = function(state)
				if state then
					notify("Not available: the game does not offer this skip", "skiptut")
					local selfToggle = skipTutToggle
					if selfToggle and selfToggle.Set then
						selfToggle.Set(false)
					end
				end
			end,
		})
		tab:CreateSection({ Name = "Rewards", Description = "Timed, daily and spin claims from RewardConfig, normal completion" })
		local timedToggle = tab:CreateToggle({
			Name = "Auto Claim Timed Rewards",
			Description = "Claims timed reward slots when their timer finished via Rewards_Request timed",
			Flag = flagPrefix .. "AutoTimed",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.AutoTimed = state
			end,
		})
		local dailyToggle = tab:CreateToggle({
			Name = "Auto Claim Daily Reward",
			Description = "Claims the daily reward when DailyNextAt passes via Rewards_Request daily",
			Flag = flagPrefix .. "AutoDaily",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.AutoDaily = state
			end,
		})
		local spinToggle = tab:CreateToggle({
			Name = "Auto Spin",
			Description = "Uses the free spin when NextFreeSpinAt passes via Rewards_Request spin",
			Flag = flagPrefix .. "AutoSpin",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.AutoSpin = state
			end,
		})
		local cooldownToggle = tab:CreateToggle({
			Name = "Auto Skip Cooldown",
			Description = "Not available: the game does not offer this skip",
			Flag = flagPrefix .. "AutoSkipCooldownNotify",
			CurrentValue = false,
			Callback = function(state)
				if state then
					notify("Not available: the game does not offer this skip", "skipcd")
					local selfToggle = cooldownToggle
					if selfToggle and selfToggle.Set then
						selfToggle.Set(false)
					end
				end
			end,
		})
		local _, _, progPara = tab:CreateParagraph({ Title = "Progress Status", Content = "No data" })
		local progController = progPara
		setLoop("ProgressStatus", function()
			return true
		end, function()
			return 1
		end, function()
			local lines = {}
			local step = tonumber(getAttr("TutorialStep")) or 0
			local total = #GameData.Progression.Tutorial.steps
			if step > 0 and step <= total then
				lines[#lines + 1] = "Tutorial step " .. step .. " / " .. total .. ": " .. GameData.Progression.Tutorial.steps[step]
			else
				lines[#lines + 1] = "Tutorial complete"
			end
			lines[#lines + 1] = "Timed claimed: " .. tostring(getAttr("TimedClaimed") or "")
			lines[#lines + 1] = "Spins: " .. tostring(getAttr("Spins") or 0)
			pcall(function()
				progController:SetContent(table.concat(lines, "\n"))
			end)
		end)
		Handle.AutoEnableToggles = { timedToggle, dailyToggle, spinToggle, tutorialToggle }
		Handle.SkipToggles = { tutorialToggle, skipTutToggle, timedToggle, dailyToggle, spinToggle, cooldownToggle }
	end

	local function setupAnimationsTab()
		local tab = Window:CreateTab({ Name = "Animations" })
		table.insert(Handle.Tabs, tab)
		tab:CreateSection({ Name = "Verified Categories", Description = "All listed sequences are server timed or server acknowledged, skips stay visual only" })
		local introToggle = tab:CreateToggle({
			Name = "Skip Intro Cutscene",
			Description = "Not available: the game only records IntroState skip itself, no client safe method",
			Flag = flagPrefix .. "SkipIntroNotify",
			CurrentValue = false,
			Callback = function(state)
				if state then
					notify("Not available: the game does not offer this skip", "skipintro")
					local selfToggle = introToggle
					if selfToggle and selfToggle.Set then
						selfToggle.Set(false)
					end
				end
			end,
		})
		local hatchToggle = tab:CreateToggle({
			Name = "Skip Hatch Animation",
			Description = "Not available: hatch length is server controlled, Fast Hatch is a gamepass",
			Flag = flagPrefix .. "SkipHatchNotify",
			CurrentValue = false,
			Callback = function(state)
				if state then
					notify("Not available: the game does not offer this skip", "skiphatch")
					local selfToggle = hatchToggle
					if selfToggle and selfToggle.Set then
						selfToggle.Set(false)
					end
				end
			end,
		})
		local trainToggle = tab:CreateToggle({
			Name = "Skip Training Kick Animation",
			Description = "Server sends Training_Kick at its own 1 second interval, skipping visuals only",
			Flag = flagPrefix .. "SkipKickNotify",
			CurrentValue = false,
			Callback = function(state)
				if state then
					notify("Not available: the game does not offer this skip", "skipkick")
					local selfToggle = trainToggle
					if selfToggle and selfToggle.Set then
						selfToggle.Set(false)
					end
				end
			end,
		})
		tab:CreateButton({
			Name = "Restore Animations",
			Description = "Turns every skip toggle off, nothing was modified",
			Interact = "Restore",
			Callback = function()
				for _, toggle in ipairs({ introToggle, hatchToggle, trainToggle }) do
					if toggle and toggle.Set then
						toggle.Set(false)
					end
				end
				notify("Animations restored")
			end,
		})
		local _, _, animPara = tab:CreateParagraph({ Title = "Animation Status", Content = "No skips active" })
		local animController = animPara
		setLoop("AnimationStatus", function()
			return true
		end, function()
			return 2
		end, function()
			pcall(function()
				animController:SetContent("Active skips: 0\nSequences skipped: 0\nLast category: none")
			end)
		end)
	end

	local function setupTeleportTab()
		local tab = Window:CreateTab({ Name = "Teleport" })
		table.insert(Handle.Tabs, tab)
		tab:CreateSection({ Name = "Movement Options", Description = "Method applies to pad walking and manual movement" })
		tab:CreateDropdown({
			Name = "Movement Method",
			Description = "Click To Move walks with MoveTo, Teleport moves instantly, Tween glides",
			Options = { "Click To Move", "Teleport", "Tween" },
			CurrentOption = "Click To Move",
			Flag = flagPrefix .. "MovementMethod",
			Callback = function(option)
				FarmState.selections.MovementMethod = option
			end,
		})
		tab:CreateToggle({
			Name = "Click Destination",
			Description = "When ON the next screen click sets a destination for the selected movement method",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.ClickDestination = state
				if not state then
					sequencer.removeOwner("ManualClick")
				end
			end,
		})
		local markerToggle = tab:CreateToggle({
			Name = "Show Destination Marker",
			Description = "Shows a small neon marker at the chosen destination while moving",
			Flag = flagPrefix .. "ShowMarker",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.ShowMarker = state
			end,
		})
		tab:CreateToggle({
			Name = "Use Pathfinding",
			Description = "Affects Click To Move only, uses PathfindingService waypoints",
			Flag = flagPrefix .. "UsePathfinding",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.UsePathfinding = state
			end,
		})
		tab:CreateSlider({
			Name = "Tween Speed Multiplier",
			Description = "Multiplies the character's current WalkSpeed during tween moves",
			Range = { 0.25, 4 },
			Increment = 0.05,
			CurrentValue = 1,
			Suffix = "x",
			Flag = flagPrefix .. "TweenSpeed",
			Callback = function(value)
				FarmState.numbers.TweenSpeed = value
			end,
		})
		tab:CreateSlider({
			Name = "Arrival Distance",
			Description = "Distance in studs treated as arrived when walking to targets",
			Range = { 2, 20 },
			Increment = 1,
			CurrentValue = 4,
			Suffix = "st",
			Flag = flagPrefix .. "ArrivalDistance",
			Callback = function(value)
				FarmState.numbers.ArrivalDistance = value
			end,
		})
		tab:CreateSlider({
			Name = "Move Timeout",
			Description = "Maximum seconds a single move may take before fallback",
			Range = { 5, 60 },
			Increment = 5,
			CurrentValue = 10,
			Suffix = "s",
			Flag = flagPrefix .. "MoveTimeout",
			Callback = function(value)
				FarmState.numbers.MoveTimeout = value
			end,
		})
		local padList = {}
		for padName in pairs(GameData.Training.Pads) do
			table.insert(padList, padName)
		end
		table.sort(padList)
		if #padList > 0 then
			tab:CreateDropdown({
				Name = "Move Target",
				Description = "Verified targets from Workspace TrainingPads",
				Options = padList,
				CurrentOption = padList[1],
				Flag = flagPrefix .. "MoveTarget",
				Callback = function(option)
					FarmState.selections.MoveTarget = option
				end,
			})
		end
		tab:CreateButton({
			Name = "Move To Selected",
			Description = "Walks, tweens or teleports to the selected training pad",
			Interact = "Move",
			Callback = function()
				local target = FarmState.selections.MoveTarget or padList[1]
				if not target then
					return
				end
				sequencer.submit({
					owner = "MoveToSelected",
					target = target,
					priority = 4,
					run = function(token)
						local pos = padPosition(target)
						if pos then
							MovementEngine.moveTo(pos + Vector3.new(0, 3, 0), token)
						end
					end,
				})
			end,
		})
		tab:CreateButton({
			Name = "Cancel Movement",
			Description = "Cancels the pending manual move job and current manual movement",
			Interact = "Cancel",
			Callback = function()
				sequencer.removeOwner("ManualClick")
				sequencer.removeOwner("MoveToSelected")
				MovementEngine.cancel()
			end,
		})
	end

	local function setupUtilsTab()
		local tab = Window:CreateTab({ Name = "Utils" })
		table.insert(Handle.Tabs, tab)
		tab:CreateSection({ Name = "Control", Description = "Stops every automation without unloading the framework" })
		tab:CreateButton({
			Name = "Stop All Automation",
			Description = "Turns every automation toggle off, clears the queue and cancels movement",
			Interact = "Stop All",
			Callback = function()
				local allToggleSets = {
					Handle.FarmToggles or {},
					Handle.ProgressToggles or {},
					Handle.ShopToggles or {},
					Handle.SkipToggles or {},
					Handle.AllToggles or {},
				}
				for _, toggleSet in ipairs(allToggleSets) do
					for _, toggle in ipairs(toggleSet) do
						if toggle and toggle.Set then
							pcall(function()
								toggle.Set(false)
							end)
						end
					end
				end
				for key in pairs(FarmState.flags) do
					if key ~= nil then
						FarmState.flags[key] = false
					end
				end
				sequencer.clear()
				sequencer.removeOwner("ManualClick")
				MovementEngine.cancel()
				notify("All automation stopped")
			end,
		})
	local antiAfkToggle = tab:CreateToggle({
		Name = "Anti AFK",
		Description = "Keeps the client active by simulating small input on the same key the game's AntiAfkClient uses",
		Flag = flagPrefix .. "AntiAFK",
		CurrentValue = false,
		Callback = function(state)
			FarmState.flags.AntiAFK = state
		end,
	})
	local autoToggles = {}
	table.insert(autoToggles, antiAfkToggle)
	Handle.AllToggles = autoToggles
		tab:CreateButton({
			Name = "Refresh Pets",
			Description = "One-shot Pets_Request get to refresh the pet list",
			Interact = "Refresh",
			Callback = function()
				sequencer.submit({
					owner = "RefreshPets",
					target = "pets",
					priority = 4,
					run = function(token)
						fireWhenReady("Net.Pets_Request", token, "get")
					end,
				})
			end,
		})
		setLoop("AntiAFKLoop", function()
			return FarmState.flags.AntiAFK
		end, function()
			return 120
		end, function()
			pcall(function()
				local vu = typeof(VirtualUser) == "table" and VirtualUser or nil
				if vu then
					vu:CaptureController()
					vu:ClickButton1(Vector2.new())
				else
					UserInputService:GetMouseLocation()
				end
			end)
		end)
	end

	local function setupRemoteResolution()
		local netFolder = ReplicatedStorage:WaitForChild("Net", 10)
		if not netFolder then
			notify("Net folder not found, remote automation disabled", "nonet")
			return
		end
		local found = 0
		local missing = {}
		for path, schema in pairs(RemoteSchema) do
			local name = string.match(path, "%.([^%.]+)$")
			local instance = netFolder:FindFirstChild(name)
			if instance then
				schema.instance = instance
				found = found + 1
			else
				table.insert(missing, name)
			end
		end
		table.sort(missing)
		local missingCount = #missing
		local summary = "Remotes found: " .. found .. " / " .. "missing: " .. missingCount
		if missingCount > 0 then
			summary = summary .. " (" .. table.concat(missing, ", ") .. ")"
		end
		notify(summary, "healthcheck")
	end

	local function setupPetStateListener()
		local netFolder = ReplicatedStorage:FindFirstChild("Net")
		if not netFolder then
			return
		end
		local petsUpdated = netFolder:FindFirstChild("Pets_Updated")
		if petsUpdated and petsUpdated:IsA("RemoteEvent") then
			track(petsUpdated.OnClientEvent:Connect(function(data)
				if typeof(data) == "table" and type(data.pets) == "table" then
					PetState.pets = data.pets
					PetState.maxPets = data.maxPets or PetState.maxPets
					PetState.maxEquipped = data.maxEquipped or PetState.maxEquipped
					PetState.discovered = data.discovered or {}
				end
			end))
		end
		task.spawn(function()
			local netF = ReplicatedStorage:WaitForChild("Net", 10)
			local petsRequest = netF and netF:FindFirstChild("Pets_Request")
			if petsRequest then
				local ok, result = pcall(function()
					return petsRequest:InvokeServer("get")
				end)
				if ok and typeof(result) == "table" and type(result.pets) == "table" then
					PetState.pets = result.pets
					PetState.maxPets = result.maxPets or PetState.maxPets
					PetState.maxEquipped = result.maxEquipped or PetState.maxEquipped
					PetState.discovered = result.discovered or {}
				end
			end
		end)
	end

	local function setupTrainingStateListener()
		task.spawn(function()
			local netFolder = ReplicatedStorage:WaitForChild("Net", 10)
			if not netFolder then
				return
			end
			local trainingKick = netFolder:FindFirstChild("Training_Kick")
			if trainingKick and trainingKick:IsA("RemoteEvent") then
				track(trainingKick.OnClientEvent:Connect(function(payload, booming)
					if type(payload) == "table" and payload.m ~= nil then
						FarmState.status = "Training kick granted " .. formatBig(payload)
					end
				end))
			end
		end)
	end

	local function setupClickDestination()
		local function submitClick(position)
			sequencer.submit({
				owner = "ManualClick",
				target = "click",
				priority = 4,
				run = function(token)
					MovementEngine.moveTo(position, token)
				end,
			})
		end

		local function toWorldPosition(screenPos, isTouch)
			local ray
			if isTouch then
				ray = Camera:ScreenPointToRay(screenPos.X, screenPos.Y)
			else
				ray = Camera:ViewportPointToRay(screenPos.X, screenPos.Y)
			end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local char = LocalPlayer.Character
			params.FilterDescendantsInstances = char and { char } or {}
			local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not result then
				return nil
			end
			local pos = result.Position
			local _, humanoid, root = getCharacter()
			local hipHeight = 0
			if humanoid then
				hipHeight = humanoid.HipHeight > 0 and humanoid.HipHeight or 2
			end
			local rootHeight = root and root.Size.Y / 2 or 1
			return pos + Vector3.new(0, hipHeight + rootHeight, 0)
		end

		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed or not FarmState.flags.ClickDestination then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local mousePos = UserInputService:GetMouseLocation()
				local pos = toWorldPosition(mousePos, false)
				if pos then
					submitClick(pos)
				else
					notify("No valid destination", "nodest")
				end
			end
		end))

		track(UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if processedByUI or not FarmState.flags.ClickDestination then
				return
			end
			submitClick(position)
		end))
	end

	function Handle.Unload()
		if Handle.Unloaded then
			return
		end
		Handle.Unloaded = true
		for name in pairs(generation) do
			generation[name] = (generation[name] or 0) + 1
		end
		sequencer.clear()
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		for _, fn in ipairs(cleanupList) do
			pcall(fn)
		end
		CharacterController.restoreAll()
	end

	local function buildAll()
		local okStats, errStats = pcall(setupStatisticsTab)
		if not okStats then
			notify("Statistics tab failed: " .. tostring(errStats))
		end
		local okFarm, errFarm = pcall(setupAutoFarmTab)
		if not okFarm then
			notify("Auto Farm tab failed: " .. tostring(errFarm))
		end
		local okProgress, errProgress = pcall(setupProgressTab)
		if not okProgress then
			notify("Progress tab failed: " .. tostring(errProgress))
		end
		local okShop, errShop = pcall(setupShopEggsTab)
		if not okShop then
			notify("Shop tab failed: " .. tostring(errShop))
		end
		local okSkip, errSkip = pcall(setupProgressSkipTab)
		if not okSkip then
			notify("Progress Skip tab failed: " .. tostring(errSkip))
		end
		local okAnim, errAnim = pcall(setupAnimationsTab)
		if not okAnim then
			notify("Animations tab failed: " .. tostring(errAnim))
		end
		local okTele, errTele = pcall(setupTeleportTab)
		if not okTele then
			notify("Teleport tab failed: " .. tostring(errTele))
		end
		local okUtils, errUtils = pcall(setupUtilsTab)
		if not okUtils then
			notify("Utils tab failed: " .. tostring(errUtils))
		end
		Handle.Tab = Handle.Tabs[1]

		for _, toggle in ipairs(Handle.AutoEnableToggles or {}) do
			if toggle and toggle.Set then
				pcall(function()
					toggle.Set(true)
				end)
			end
		end
	end

	local okRemote, errRemote = pcall(setupRemoteResolution)
	if not okRemote then
		notify("Remote resolution failed: " .. tostring(errRemote))
	end
	local okPets, errPets = pcall(setupPetStateListener)
	if not okPets then
		notify("Pet listener failed: " .. tostring(errPets))
	end
	local okTrain, errTrain = pcall(setupTrainingStateListener)
	if not okTrain then
		notify("Training listener failed: " .. tostring(errTrain))
	end
	local okClick, errClick = pcall(setupClickDestination)
	if not okClick then
		notify("Click destination failed: " .. tostring(errClick))
	end
	local okBuild, errBuild = pcall(buildAll)
	if not okBuild then
		notify("Build failed: " .. tostring(errBuild))
	end

	return Handle
end

return Framework