local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local CollectionService = game:GetService("CollectionService")
	local TweenService = game:GetService("TweenService")
	local localPlayer = Players.LocalPlayer

	local connections = { general = {}, stats = {}, monsters = {} }
	local generation = {}
	local automationLoops = {}
	local toggleObjects = {}
	local notified = {}
	local resolvedRemotes = {}
	local tagCache = {}
	local monsterSet = {}
	local idleConn = nil
	local activeTween = nil
	local atomsModule = nil

	local state = {
		active = {},
		moverOwner = nil,
		homeCFrame = nil,
		transientLock = false,
		statsDirty = true,
		trackedFolder = nil,
		monsterFolder = nil,
		lastFire = {},
		lastCast = { special = 0, ultimate = 0 },
		lastPetCount = -1,
		lastClaim = 0,
		selectedEgg = "Basic",
		hatchCount = 1,
		selectedStation = "Best Unlocked",
		selectedAura = "blaze",
		selectedWorld = "2",
		selectedZone = 1,
		moveToTarget = false,
		searchRadius = 80,
		attackDelay = 0.5,
		trainDelay = 0.1,
		hatchDelay = 1,
		claimDelay = 10,
		progressDelay = 0.2,
		trainStation = 0,
		trainFired = false,
		lastTrainFire = 0,
		lastAutoTrained = 0,
		trainFiredAt = 0,
		resumeHealth = 100,
		winWorld = "Current World",
		retreatHealth = 100,
		startStage = 1,
		winPhase = "base",
		winZone = 0,
		winEnteredAt = 0,
		winSeenAt = 0,
		winFirstSeenAt = 0,
		padReturnSeconds = 3,
		winSeen = false,
		winBaseSince = 0,
		auraDelay = 15,
		lastAuraBuy = 0,
		pendingAura = "",
	}

	local tuning = {
		stationReach = 12,
		stationStandOffset = Vector3.new(0, 3, 6),
		farmDistance = 6,
		farmHeight = 1,
		transientSettle = 0.2,
		trainResync = 5,
		trainIdle = 20,
		tweenSpeed = 120,
		winRadius = 300,
		winClearGrace = 1.5,
		winEmptyTimeout = 12,
		winStageTimeout = 90,
		winPadSettle = 1.5,
		winHealWait = 20,
		auraConfirmTimeout = 10,
	}

	local progressionSpeedup = 2

	local GameData = {
		Inferred = {
			AbilityOrigin = "HumanoidRootPart.Position",
			AbilityDirection = "flat unit vector from origin toward target",
			AuraPriceCurrency = "wins",
			ReportWindowClose = "",
			ClickBubbleClaimId = "first number of ClickBubble",
			EquipCatIndex = "unknown meaning of number",
		},
		Workspace = { MonstersFolder = "Monsters", MapRoot = "MapRoot" },
		Tags = {
			TrainingStation = "TrainingStation",
			EggDisplay = "EggDisplay",
			WinsPad = "WinsPad",
			WorldsPortal = "WorldsPortal",
			FreeRewardChest = "FreeRewardChest",
			ZoneClearWall = "ZoneClearWall",
			WorldsPortalSign = "WorldsPortalSign",
			WorldsPortalZone = "WorldsPortalZone",
			WorldExitPortal = "WorldExitPortal",
			FreeRewardZone = "FreeRewardZone",
			FreeRewardChestSign = "FreeRewardChestSign",
			EggSign = "EggSign",
			PetDaisSign = "PetDaisSign",
			LeaderboardScreen = "LeaderboardScreen",
			LeaderboardTitle = "LeaderboardTitle",
			AuraShowcaseSign = "AuraShowcaseSign",
			SolarCatSign = "SolarCatSign",
		},
		Attributes = {
			AfkFreeAutoClickerOn = "AfkFreeAutoClickerOn",
			OpAutoClickerOn = "OpAutoClickerOn",
			ClickGain = "ClickGain",
			ClickMultiplier = "ClickMultiplier",
			TrainingStation = "TrainingStation",
			TrainingDummy = "TrainingDummy",
			EquippedPets = "EquippedPets",
			PaidEggsBlocked = "PaidEggsBlocked",
			EquippedAura = "EquippedAura",
			OwnedCatSkins = "OwnedCatSkins",
			EquippedCat = "EquippedCat",
			CatShowcaseSkins = "CatShowcaseSkins",
			CatIndex = "CatIndex",
			WalkSpeedMultiplier = "WalkSpeedMultiplier",
			StageClearSpeed = "StageClearSpeed",
			FriendsInServer = "FriendsInServer",
			CommunityBonus = "CommunityBonus",
			Reviving = "Reviving",
			PoisonedUntil = "PoisonedUntil",
			World = "World",
			ZoneId = "ZoneId",
			WinsPadKind = "WinsPadKind",
			EggId = "EggId",
			TargetWorld = "TargetWorld",
			SignText = "SignText",
			SignScale = "SignScale",
			BodyRadius = "BodyRadius",
			TutorialGateCFrame = "TutorialGateCFrame",
			TutorialGateSize = "TutorialGateSize",
			TutorialArenaGateCFrame = "TutorialArenaGateCFrame",
			TutorialArenaGateSize = "TutorialArenaGateSize",
			CatStage = "CatStage",
		},
		AfkRejoin = { IdleSeconds = 900, ArrivalWindow = 180, FreeAutoClickerAttribute = "AfkFreeAutoClickerOn" },
		AutoClicker = { OldOpProductId = 3729645871, FreeUnlockSeconds = 300, FreeClicksPerSecond = 2, OpClicksPerSecond = 6, OpOnAttribute = "OpAutoClickerOn" },
		Auras = { { id = "blaze", name = "Blaze Aura", multiplier = 1.5, price = 25, icon = "rbxassetid://88355085129694" }, { id = "frost", name = "Frost Aura", multiplier = 2, price = 2500, icon = "rbxassetid://71212244513434" }, { id = "toxic", name = "Toxic Aura", multiplier = 2.5, price = 50000, icon = "rbxassetid://138270884578887" }, { id = "golden", name = "Golden Aura", multiplier = 3, price = 500000, icon = "rbxassetid://132681496559901" }, { id = "cosmic", name = "Cosmic Aura", multiplier = 4, price = 2000000, icon = "rbxassetid://78804835908701" }, { id = "ultra", name = "Demonic Aura", multiplier = 4.5, price = 0, product = 3729890457, withdrawn = true, dailyRewardDay = 5, icon = "rbxassetid://98853376068370" } },
		AuraMeta = { EquippedAttribute = "EquippedAura", UltraProductId = 3729890457, ShowcaseAuraId = "ultra", ShowcasePrompt = "AuraShowcasePrompt", ShowcaseSignTag = "AuraShowcaseSign", ShowcasePaths = { { "MapRoot", "AuraShowcase" }, { "World2", "Lobby", "AuraShowcase" }, { "World3", "Lobby", "AuraShowcase" } }, AlwaysBetterFactor = 2.5, AlwaysBetterText = "ALWAYS +150% BETTER", BestPetText = "+150% YOUR BEST PET!" },
		Boosts = { Defs = { power = { kind = "power", family = "power", name = "x2 Power", multiplier = 2, icon = "rbxassetid://115727434951618" }, wins = { kind = "wins", family = "wins", name = "x2 Wins", multiplier = 2, icon = "rbxassetid://128246629198577" }, power5 = { kind = "power5", family = "power", name = "x5 Power", multiplier = 5, icon = "rbxassetid://115727434951618" }, power10 = { kind = "power10", family = "power", name = "x10 Power", multiplier = 10, icon = "rbxassetid://115727434951618" } }, Kinds = { "power", "wins", "power5", "power10" }, Families = { "power", "wins" } },
		Combat = {
			SpecialCooldown = 5,
			UltimateCooldown = 8,
			Attack = { Duration = 0.66, Cooldown = 0.5, SwipeRate = 1.5, HitDelay = 0.14666666666666667, ClawStrokes = { R = { angle = -162, bulge = 1 }, L = { angle = -12, bulge = -1 } } },
			Claw = { Multiplier = 0.5, Range = 10, CleaveAngle = 65, Cooldown = 0.5, HitAt = 0.14666666666666667 },
			CatSpeed = { StageClearSpeedAttribute = "StageClearSpeed", StageClearSpeedMultiplier = 1.12 },
			ProgressionSpeedup = 2,
			PoisonHitId = "poisonTick",
			AnchorSpinSlower = 1.1,
			Monsters = { EvilCat = { template = "EvilCat", displayName = "Evil Cat", damageWeight = 1, attackInterval = 1.2, attackRange = 4.5, walkSpeed = 16 }, Bulldog = { template = "Bulldog", displayName = "Bulldog", damageWeight = 1.6, attackInterval = 1.4, attackRange = 5, walkSpeed = 17 }, Doberman = { template = "Doberman", displayName = "Doberman", damageWeight = 1.3, attackInterval = 0.95, attackRange = 5, walkSpeed = 21 }, Rat = { template = "Rat", displayName = "Gang Rat", damageWeight = 0.8, attackInterval = 1, attackRange = 4.5, walkSpeed = 19, attackTime = 0.72 }, Crow = { template = "Crow", displayName = "Crow", damageWeight = 0.8, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 20, attackTime = 0.8 }, Vacuum = { template = "Vacuum", displayName = "Robot Vacuum", damageWeight = 1.2, attackInterval = 1.3, attackRange = 5, walkSpeed = 18, attackTime = 0.7 }, Yeti = { template = "Yeti", displayName = "Yeti", damageWeight = 2, attackInterval = 1.7, attackRange = 6.5, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55 }, Scorpion = { template = "Scorpion", displayName = "Scorpion", damageWeight = 1.5, attackInterval = 1.4, attackRange = 7, walkSpeed = 15.5, attackTime = 0.95, hitDelay = 0.45 }, Pumpkin = { template = "Pumpkin", displayName = "Pumpkin", damageWeight = 1.8, attackInterval = 1.6, attackRange = 5.5, walkSpeed = 12.5, attackTime = 0.9, hitDelay = 0.45 }, Frog = { template = "Frog", displayName = "Frog", damageWeight = 0.9, attackInterval = 1.1, attackRange = 5, walkSpeed = 18, attackTime = 0.75 }, Tanuki = { template = "Tanuki", displayName = "Tanuki", damageWeight = 1.3, attackInterval = 1.2, attackRange = 5, walkSpeed = 17, attackTime = 0.72 }, Fox = { template = "Fox", displayName = "Fox", damageWeight = 1.2, attackInterval = 0.95, attackRange = 5, walkSpeed = 21 }, Slime = { template = "Slime", displayName = "Lava Slime", damageWeight = 0.9, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 18, attackTime = 0.82, hitDelay = 0.42 }, Imp = { template = "Imp", displayName = "Fire Imp", damageWeight = 1.1, attackInterval = 1, attackRange = 5, walkSpeed = 20, attackTime = 0.72 }, Golem = { template = "Golem", displayName = "Magma Golem", damageWeight = 2, attackInterval = 1.7, attackRange = 6.5, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55 }, EvilCatBoss = { template = "EvilCatBoss", displayName = "Boss Cat", damageWeight = 2.5, attackInterval = 1.8, attackRange = 8, walkSpeed = 12, boss = true }, YetiBoss = { template = "YetiBoss", displayName = "Yeti King", damageWeight = 2.5, attackInterval = 1.9, attackRange = 11, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55, boss = true }, ScorpionBoss = { template = "ScorpionBoss", displayName = "Scorpion Queen", damageWeight = 2.5, attackInterval = 1.8, attackRange = 13, walkSpeed = 15.5, attackTime = 0.95, hitDelay = 0.45, boss = true }, VacuumBoss = { template = "VacuumBoss", displayName = "Mega Vacuum", damageWeight = 2.5, attackInterval = 1.6, attackRange = 10, walkSpeed = 17, attackTime = 0.7, boss = true }, PumpkinBoss = { template = "PumpkinBoss", displayName = "Pumpkin King", damageWeight = 2.5, attackInterval = 1.8, attackRange = 9.5, walkSpeed = 13, attackTime = 0.9, hitDelay = 0.45, boss = true }, FoxBoss = { template = "FoxBoss", displayName = "Kitsune Queen", damageWeight = 2.5, attackInterval = 1.6, attackRange = 9, walkSpeed = 16, boss = true }, GolemBoss = { template = "GolemBoss", displayName = "Magma Titan", damageWeight = 2.5, attackInterval = 1.9, attackRange = 11, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55, boss = true }, Crab = { template = "Crab", displayName = "Crab", damageWeight = 1.2, attackInterval = 1.3, attackRange = 6, walkSpeed = 16, attackTime = 0.85, hitDelay = 0.45 }, Seagull = { template = "Seagull", displayName = "Seagull", damageWeight = 0.8, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 20, attackTime = 0.8 }, CrabBoss = { template = "CrabBoss", displayName = "King Crab", damageWeight = 2.5, attackInterval = 1.8, attackRange = 12, walkSpeed = 15, attackTime = 0.85, hitDelay = 0.45, boss = true }, Octopus = { template = "Octopus", displayName = "Octopus", damageWeight = 1.8, attackInterval = 1.7, attackRange = 6.5, walkSpeed = 13.5, attackTime = 1.1, hitDelay = 0.55 }, Puffer = { template = "Puffer", displayName = "Pufferfish", damageWeight = 0.9, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 18, attackTime = 0.82, hitDelay = 0.42 }, Kraken = { template = "Kraken", displayName = "Kraken", damageWeight = 2.5, attackInterval = 1.9, attackRange = 11, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55, boss = true }, Monkey = { template = "Monkey", displayName = "Monkey", damageWeight = 0.9, attackInterval = 1, attackRange = 4.8, walkSpeed = 19, attackTime = 0.72 }, Jaguar = { template = "Jaguar", displayName = "Jaguar", damageWeight = 1.3, attackInterval = 1, attackRange = 5, walkSpeed = 21 }, JaguarBoss = { template = "JaguarBoss", displayName = "Jaguar King", damageWeight = 2.5, attackInterval = 1.6, attackRange = 9, walkSpeed = 16, boss = true }, Skeleton = { template = "Skeleton", displayName = "Skeleton Pirate", damageWeight = 1.4, attackInterval = 1.4, attackRange = 5.5, walkSpeed = 14, attackTime = 0.9, hitDelay = 0.45 }, Parrot = { template = "Parrot", displayName = "Parrot", damageWeight = 0.8, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 20, attackTime = 0.8 }, SkeletonBoss = { template = "SkeletonBoss", displayName = "Skeleton Captain", damageWeight = 2.5, attackInterval = 1.8, attackRange = 9.5, walkSpeed = 13, attackTime = 0.9, hitDelay = 0.45, boss = true }, Mole = { template = "Mole", displayName = "Drill Mole", damageWeight = 1.2, attackInterval = 1.3, attackRange = 5, walkSpeed = 18, attackTime = 0.7 }, Bat = { template = "Bat", displayName = "Bat", damageWeight = 0.8, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 20, attackTime = 0.8 }, MoleBoss = { template = "MoleBoss", displayName = "Giant Drill Mole", damageWeight = 2.5, attackInterval = 1.6, attackRange = 10, walkSpeed = 17, attackTime = 0.7, boss = true }, Spider = { template = "Spider", displayName = "Crystal Spider", damageWeight = 1.3, attackInterval = 1.2, attackRange = 6.5, walkSpeed = 17, attackTime = 0.85, hitDelay = 0.45 }, CrystalGolem = { template = "CrystalGolem", displayName = "Crystal Golem", damageWeight = 2, attackInterval = 1.7, attackRange = 6.5, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55 }, CrystalGolemBoss = { template = "CrystalGolemBoss", displayName = "Crystal Golem King", damageWeight = 2.5, attackInterval = 1.9, attackRange = 11, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55, boss = true }, Knight = { template = "Knight", displayName = "Knight", damageWeight = 1.6, attackInterval = 1.4, attackRange = 5.5, walkSpeed = 14, attackTime = 0.9, hitDelay = 0.45 }, Archer = { template = "Archer", displayName = "Archer", damageWeight = 1, attackInterval = 1.5, attackRange = 12, walkSpeed = 17, attackTime = 0.9, hitDelay = 0.55, keepAway = 10 }, DragonBoss = { template = "DragonBoss", displayName = "Dragon", damageWeight = 2.5, attackInterval = 1.7, attackRange = 10, walkSpeed = 15, boss = true }, GummyBear = { template = "GummyBear", displayName = "Gummy Bear", damageWeight = 1, attackInterval = 1.1, attackRange = 4.8, walkSpeed = 18, attackTime = 0.72 }, Cupcake = { template = "Cupcake", displayName = "Cupcake", damageWeight = 0.9, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 18, attackTime = 0.82, hitDelay = 0.42 }, GingerbreadKing = { template = "GingerbreadKing", displayName = "Gingerbread King", damageWeight = 2.5, attackInterval = 1.8, attackRange = 10, walkSpeed = 13.5, attackTime = 0.9, hitDelay = 0.45, boss = true }, Bee = { template = "Bee", displayName = "Bee", damageWeight = 0.8, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 20, attackTime = 0.8 }, Ladybug = { template = "Ladybug", displayName = "Ladybug", damageWeight = 1.2, attackInterval = 1.3, attackRange = 6, walkSpeed = 16, attackTime = 0.85, hitDelay = 0.45 }, FlytrapKing = { template = "FlytrapKing", displayName = "Flytrap King", damageWeight = 2.5, attackInterval = 1.8, attackRange = 10, walkSpeed = 13.5, attackTime = 0.9, hitDelay = 0.45, boss = true }, Raptor = { template = "Raptor", displayName = "Raptor", damageWeight = 1.1, attackInterval = 0.95, attackRange = 5, walkSpeed = 21, attackTime = 0.72 }, Pterodactyl = { template = "Pterodactyl", displayName = "Pterodactyl", damageWeight = 0.8, attackInterval = 1.1, attackRange = 4.5, walkSpeed = 20, attackTime = 0.8 }, TRex = { template = "TRex", displayName = "T-Rex", damageWeight = 2.5, attackInterval = 1.7, attackRange = 11, walkSpeed = 15, boss = true }, Warrior = { template = "Warrior", displayName = "Warrior", damageWeight = 1.6, attackInterval = 1.4, attackRange = 5.5, walkSpeed = 14, attackTime = 0.9, hitDelay = 0.45 }, GuardianLion = { template = "GuardianLion", displayName = "Guardian Lion", damageWeight = 1.5, attackInterval = 1.3, attackRange = 5, walkSpeed = 18 }, RedDragon = { template = "RedDragon", displayName = "Red Dragon", damageWeight = 2.5, attackInterval = 1.7, attackRange = 10, walkSpeed = 16, boss = true }, Cactus = { template = "Cactus", displayName = "Cactus", damageWeight = 1.4, attackInterval = 1.3, attackRange = 5, walkSpeed = 15, attackTime = 0.72 }, Bandit = { template = "Bandit", displayName = "Bandit", damageWeight = 1, attackInterval = 1.5, attackRange = 12, walkSpeed = 17, attackTime = 0.9, hitDelay = 0.55, keepAway = 10 }, RodeoBull = { template = "RodeoBull", displayName = "Rodeo Bull", damageWeight = 2.5, attackInterval = 1.7, attackRange = 10, walkSpeed = 16, boss = true }, Panda = { template = "Panda", displayName = "Panda", damageWeight = 2, attackInterval = 1.7, attackRange = 6.5, walkSpeed = 13.5, attackTime = 1.1, hitDelay = 0.55 }, Tiger = { template = "Tiger", displayName = "Tiger", damageWeight = 1.3, attackInterval = 0.95, attackRange = 5, walkSpeed = 21 }, PandaBoss = { template = "PandaBoss", displayName = "Panda King", damageWeight = 2.5, attackInterval = 1.9, attackRange = 11, walkSpeed = 13, attackTime = 1.1, hitDelay = 0.55, boss = true }, Robot = { template = "Robot", displayName = "Robot", damageWeight = 1.6, attackInterval = 1.4, attackRange = 5.5, walkSpeed = 14, attackTime = 0.9, hitDelay = 0.45 }, SpiderBot = { template = "SpiderBot", displayName = "Spider Bot", damageWeight = 1.3, attackInterval = 1.2, attackRange = 6.5, walkSpeed = 17, attackTime = 0.85, hitDelay = 0.45 }, MegaRobot = { template = "MegaRobot", displayName = "Mega Robot", damageWeight = 2.5, attackInterval = 1.6, attackRange = 11, walkSpeed = 16, attackTime = 0.7, boss = true } },
			Stages = { { recommendedPower = 10 / progressionSpeedup, monsters = { { id = "EvilCat", count = 3 } }, fightTime = 8, damageAtRecommended = 30 }, { recommendedPower = 50 / progressionSpeedup, monsters = { { id = "EvilCat", count = 2 }, { id = "Bulldog", count = 1 } } }, { recommendedPower = 500 / progressionSpeedup, monsters = { { id = "Bulldog", count = 3 }, { id = "EvilCatBoss", count = 1 } } }, { recommendedPower = 1500 / progressionSpeedup, monsters = { { id = "Crow", count = 3 }, { id = "Yeti", count = 1 } } }, { recommendedPower = 10000 / progressionSpeedup, monsters = { { id = "Yeti", count = 2 }, { id = "Bulldog", count = 2 } } }, { recommendedPower = 40000 / progressionSpeedup, monsters = { { id = "Yeti", count = 1 }, { id = "Crow", count = 2 }, { id = "YetiBoss", count = 1 } } }, { recommendedPower = 160000 / progressionSpeedup, monsters = { { id = "Rat", count = 3 }, { id = "Scorpion", count = 1 } } }, { recommendedPower = 500000 / progressionSpeedup, monsters = { { id = "Scorpion", count = 2 }, { id = "Rat", count = 2 }, { id = "Crow", count = 1 } } }, { recommendedPower = 2400000 / progressionSpeedup, monsters = { { id = "Scorpion", count = 1 }, { id = "Rat", count = 2 }, { id = "ScorpionBoss", count = 1 } } }, { recommendedPower = 15000000 / progressionSpeedup, monsters = { { id = "Rat", count = 3 }, { id = "Vacuum", count = 2 } } }, { recommendedPower = 100000000 / progressionSpeedup, monsters = { { id = "Doberman", count = 3 }, { id = "Vacuum", count = 1 }, { id = "Rat", count = 1 } } }, { recommendedPower = 600000000 / progressionSpeedup, monsters = { { id = "Doberman", count = 2 }, { id = "Rat", count = 1 }, { id = "VacuumBoss", count = 1 } } }, { recommendedPower = 3000000000 / progressionSpeedup, monsters = { { id = "Crow", count = 3 }, { id = "Pumpkin", count = 2 } } }, { recommendedPower = 10000000000 / progressionSpeedup, monsters = { { id = "Pumpkin", count = 2 }, { id = "EvilCat", count = 2 }, { id = "Doberman", count = 1 } } }, { recommendedPower = 30000000000 / progressionSpeedup, monsters = { { id = "Pumpkin", count = 1 }, { id = "Crow", count = 2 }, { id = "Doberman", count = 1 }, { id = "PumpkinBoss", count = 1 } } }, { recommendedPower = 100000000000 / progressionSpeedup, monsters = { { id = "Frog", count = 3 }, { id = "Tanuki", count = 1 } } }, { recommendedPower = 300000000000 / progressionSpeedup, monsters = { { id = "Tanuki", count = 2 }, { id = "Fox", count = 2 }, { id = "Frog", count = 1 } } }, { recommendedPower = 1000000000000 / progressionSpeedup, monsters = { { id = "Fox", count = 1 }, { id = "Frog", count = 2 }, { id = "Tanuki", count = 1 }, { id = "FoxBoss", count = 1 } } }, { recommendedPower = 2000000000000 / progressionSpeedup, monsters = { { id = "Crab", count = 3 } } }, { recommendedPower = 3000000000000 / progressionSpeedup, monsters = { { id = "Crab", count = 2 }, { id = "Seagull", count = 2 } } }, { recommendedPower = 4600000000000 / progressionSpeedup, monsters = { { id = "Seagull", count = 2 }, { id = "Crab", count = 1 }, { id = "CrabBoss", count = 1 } } }, { recommendedPower = 7600000000000 / progressionSpeedup, monsters = { { id = "Puffer", count = 3 }, { id = "Octopus", count = 1 } } }, { recommendedPower = 12800000000000 / progressionSpeedup, monsters = { { id = "Octopus", count = 2 }, { id = "Puffer", count = 2 } } }, { recommendedPower = 22000000000000 / progressionSpeedup, monsters = { { id = "Puffer", count = 2 }, { id = "Octopus", count = 1 }, { id = "Kraken", count = 1 } } }, { recommendedPower = 38000000000000 / progressionSpeedup, monsters = { { id = "Monkey", count = 3 }, { id = "Jaguar", count = 1 } } }, { recommendedPower = 70000000000000 / progressionSpeedup, monsters = { { id = "Jaguar", count = 2 }, { id = "Monkey", count = 2 } } }, { recommendedPower = 132000000000000 / progressionSpeedup, monsters = { { id = "Monkey", count = 2 }, { id = "Jaguar", count = 1 }, { id = "JaguarBoss", count = 1 } } }, { recommendedPower = 260000000000000 / progressionSpeedup, monsters = { { id = "Parrot", count = 3 }, { id = "Skeleton", count = 2 } } }, { recommendedPower = 520000000000000 / progressionSpeedup, monsters = { { id = "Skeleton", count = 3 }, { id = "Parrot", count = 2 } } }, { recommendedPower = 1100000000000000 / progressionSpeedup, monsters = { { id = "Skeleton", count = 2 }, { id = "Parrot", count = 1 }, { id = "SkeletonBoss", count = 1 } } }, { recommendedPower = 2400000000000000 / progressionSpeedup, monsters = { { id = "Bat", count = 3 }, { id = "Mole", count = 2 } } }, { recommendedPower = 5600000000000000 / progressionSpeedup, monsters = { { id = "Mole", count = 3 }, { id = "Bat", count = 2 } } }, { recommendedPower = 1.32e16 / progressionSpeedup, monsters = { { id = "Mole", count = 1 }, { id = "Bat", count = 2 }, { id = "MoleBoss", count = 1 } } }, { recommendedPower = 3.2e16 / progressionSpeedup, monsters = { { id = "Knight", count = 2 }, { id = "Archer", count = 2 } } }, { recommendedPower = 7.8e16 / progressionSpeedup, monsters = { { id = "Knight", count = 3 }, { id = "Archer", count = 1 } } }, { recommendedPower = 2e17 / progressionSpeedup, monsters = { { id = "Archer", count = 2 }, { id = "Knight", count = 1 }, { id = "DragonBoss", count = 1 } } }, { recommendedPower = 3e17 / progressionSpeedup, monsters = { { id = "Ladybug", count = 3 }, { id = "Bee", count = 1 } } }, { recommendedPower = 4.2e17 / progressionSpeedup, monsters = { { id = "Bee", count = 2 }, { id = "Ladybug", count = 2 } } }, { recommendedPower = 7.8e17 / progressionSpeedup, monsters = { { id = "Ladybug", count = 2 }, { id = "Bee", count = 1 }, { id = "FlytrapKing", count = 1 } } }, { recommendedPower = 1.1e18 / progressionSpeedup, monsters = { { id = "Cactus", count = 3 }, { id = "Bandit", count = 1 } } }, { recommendedPower = 1.6e18 / progressionSpeedup, monsters = { { id = "Bandit", count = 2 }, { id = "Cactus", count = 2 } } }, { recommendedPower = 3.2e18 / progressionSpeedup, monsters = { { id = "Bandit", count = 2 }, { id = "Cactus", count = 1 }, { id = "RodeoBull", count = 1 } } }, { recommendedPower = 4.6e18 / progressionSpeedup, monsters = { { id = "Raptor", count = 3 }, { id = "Pterodactyl", count = 1 } } }, { recommendedPower = 6.8e18 / progressionSpeedup, monsters = { { id = "Pterodactyl", count = 2 }, { id = "Raptor", count = 2 } } }, { recommendedPower = 1.4e19 / progressionSpeedup, monsters = { { id = "Raptor", count = 2 }, { id = "Pterodactyl", count = 1 }, { id = "TRex", count = 1 } } }, { recommendedPower = 2.1e19 / progressionSpeedup, monsters = { { id = "Warrior", count = 3 }, { id = "GuardianLion", count = 1 } } }, { recommendedPower = 3e19 / progressionSpeedup, monsters = { { id = "GuardianLion", count = 2 }, { id = "Warrior", count = 2 } } }, { recommendedPower = 6.4e19 / progressionSpeedup, monsters = { { id = "Warrior", count = 2 }, { id = "GuardianLion", count = 1 }, { id = "RedDragon", count = 1 } } }, { recommendedPower = 9.2e19 / progressionSpeedup, monsters = { { id = "Tiger", count = 3 }, { id = "Panda", count = 1 } } }, { recommendedPower = 1.4e20 / progressionSpeedup, monsters = { { id = "Panda", count = 2 }, { id = "Tiger", count = 2 } } }, { recommendedPower = 3.4e20 / progressionSpeedup, monsters = { { id = "Tiger", count = 2 }, { id = "Panda", count = 1 }, { id = "PandaBoss", count = 1 } } }, { recommendedPower = 5e20 / progressionSpeedup, monsters = { { id = "Robot", count = 3 }, { id = "SpiderBot", count = 1 } } }, { recommendedPower = 7.8e20 / progressionSpeedup, monsters = { { id = "SpiderBot", count = 2 }, { id = "Robot", count = 2 } } }, { recommendedPower = 2e21 / progressionSpeedup, monsters = { { id = "Robot", count = 2 }, { id = "SpiderBot", count = 1 }, { id = "MegaRobot", count = 1 } } } },
			Bosses = { EvilCatBoss = { zoneDamage = 16, firstMove = 2.5, gap = 3.2, plainImpacts = true, pattern = { { move = "leap", radius = 14, arc = 14 }, { move = "sweep", radius = 20, angle = 180 }, { move = "leap", radius = 13, arc = 12, times = 2 }, { move = "sweep", radius = 20, angle = 180 } } }, YetiBoss = { zoneDamage = 18, firstMove = 2.5, gap = 2.8, pattern = { { move = "frost", radius = 32, room = 6 }, { move = "pound", radius = 20 }, { move = "rain", count = 6, radius = 9, spread = 24 } } }, ScorpionBoss = { zoneDamage = 20, firstMove = 2.2, gap = 2.6, pattern = { { move = "strikes", count = 5, radius = 9.5, spacing = 11 }, { move = "sweep", radius = 25, angle = 180 }, { move = "burrow", radius = 17 }, { move = "strikes", count = 5, radius = 8.5, spacing = 11, rows = 3, fan = 120 } } }, VacuumBoss = { zoneDamage = 22, firstMove = 2, gap = 2.4, pattern = { { move = "charge", length = 70, width = 11, speed = 75, times = 1 }, { move = "pound", radius = 17 }, { move = "charge", length = 60, width = 11, speed = 80, times = 3 }, { move = "rain", count = 8, radius = 5, spread = 24 } } }, PumpkinBoss = { zoneDamage = 24, firstMove = 2, gap = 2.2, pattern = { { move = "cross", length = 56, width = 12, rounds = 2 }, { move = "lob", count = 4, radius = 11 }, { move = "sweep", radius = 25, angle = 180 } } }, FoxBoss = { zoneDamage = 25, firstMove = 2, gap = 2.1, plainImpacts = true, pattern = { { move = "wheel", slices = 6, radius = 26 }, { move = "blink", count = 3, radius = 12 }, { move = "sweep", radius = 25, angle = 180 } } }, GolemBoss = { zoneDamage = 25, firstMove = 2, gap = 2.1, plainImpacts = true, pattern = { { move = "pound", radius = 21 }, { move = "rain", count = 10, radius = 8, spread = 28 }, { move = "sweep", radius = 25, angle = 180 }, { move = "rain", count = 8, radius = 8.5, spread = 24 } } }, CrabBoss = { zoneDamage = 26, zoneScale = 0.93, firstMove = 2.2, gap = 2.3, plainImpacts = true, pattern = { { move = "strikes", count = 5, radius = 9, spacing = 11 }, { move = "spiral", count = 9, radius = 6, arms = 2, reach = 32, turns = 0.75, anim = "strikes" }, { move = "burrow", radius = 16 }, { move = "breath", slices = 5, angle = 160, radius = 25, anim = "sweep" } } }, Kraken = { zoneDamage = 27, zoneScale = 0.93, firstMove = 2, gap = 2.2, pattern = { { move = "lanes", lines = 5, width = 9, length = 70, waves = 2, anim = "pound" }, { move = "rain", count = 8, radius = 8, spread = 26 }, { move = "ripple", radius = 35, width = 7, waves = 2, anim = "frost" }, { move = "sweep", radius = 25, angle = 180 } } }, JaguarBoss = { zoneDamage = 28, zoneScale = 0.93, firstMove = 2, gap = 2.1, plainImpacts = true, pattern = { { move = "leap", radius = 14, arc = 14 }, { move = "fan", lines = 3, spread = 22, length = 55, width = 7, rounds = 2, anim = "sweep" }, { move = "blink", count = 2, radius = 12 }, { move = "breath", slices = 5, angle = 160, radius = 24, anim = "sweep" } } }, SkeletonBoss = { zoneDamage = 29, zoneScale = 0.93, firstMove = 2, gap = 2.1, pattern = { { move = "lanes", lines = 5, width = 9, length = 70, waves = 2, anim = "cross" }, { move = "lob", count = 5, radius = 11 }, { move = "fan", lines = 5, spread = 28, length = 55, width = 7, rounds = 2, anim = "lob" }, { move = "breath", slices = 5, angle = 160, radius = 25, anim = "sweep" } } }, MoleBoss = { zoneDamage = 30, zoneScale = 0.93, firstMove = 2, gap = 2.2, pattern = { { move = "rain", count = 8, radius = 6, spread = 26 }, { move = "charge", length = 65, width = 11, speed = 75, times = 2 }, { move = "ripple", radius = 35, width = 7, waves = 2, anim = "pound" }, { move = "spiral", count = 9, radius = 6, arms = 3, reach = 32, turns = 0.6, anim = "rain" } } }, CrystalGolemBoss = { zoneDamage = 30, zoneScale = 0.93, firstMove = 2, gap = 2, pattern = { { move = "frost", radius = 32, room = 6 }, { move = "rain", count = 10, radius = 8, spread = 28 }, { move = "pound", radius = 21 }, { move = "sweep", radius = 25, angle = 180 } } }, DragonBoss = { zoneDamage = 30, zoneScale = 0.93, firstMove = 2, gap = 2, plainImpacts = true, pattern = { { move = "breath", slices = 6, angle = 170, radius = 27, anim = "sweep" }, { move = "lob", count = 5, radius = 11 }, { move = "leap", radius = 15, arc = 18 }, { move = "spiral", count = 10, radius = 6.5, arms = 3, reach = 34, turns = 0.75, anim = "rain" } } }, GingerbreadKing = { zoneDamage = 30, zoneScale = 0.93, firstMove = 2, gap = 2.1, pattern = { { move = "sweep", radius = 25, angle = 180 }, { move = "rain", count = 8, radius = 7, spread = 26 }, { move = "lob", count = 4, radius = 11 }, { move = "cross", length = 56, width = 12, rounds = 2 } } }, FlytrapKing = { zoneDamage = 30, zoneScale = 0.93, firstMove = 2, gap = 2.1, pattern = { { move = "sweep", radius = 25, angle = 180 }, { move = "lob", count = 4, radius = 11 }, { move = "spiral", count = 9, radius = 6, arms = 3, reach = 32, turns = 0.7, anim = "rain" }, { move = "ripple", radius = 35, width = 7, waves = 2, anim = "cross" } } }, TRex = { zoneDamage = 31, zoneScale = 0.93, firstMove = 2, gap = 2.1, pattern = { { move = "charge", length = 65, width = 12, speed = 75, times = 1 }, { move = "ripple", radius = 35, width = 7, waves = 3, anim = "pound" }, { move = "rain", count = 8, radius = 8, spread = 26 }, { move = "breath", slices = 5, angle = 160, radius = 26, anim = "sweep" } } }, RedDragon = { zoneDamage = 32, zoneScale = 0.93, firstMove = 2, gap = 2, pattern = { { move = "breath", slices = 6, angle = 170, radius = 27, anim = "sweep" }, { move = "spiral", count = 10, radius = 6.5, arms = 4, reach = 34, turns = 0.8, anim = "rain" }, { move = "blink", count = 3, radius = 12 }, { move = "lob", count = 5, radius = 10 } } }, RodeoBull = { zoneDamage = 32, zoneScale = 0.93, firstMove = 2, gap = 2.1, plainImpacts = true, pattern = { { move = "charge", length = 70, width = 11, speed = 75, times = 1 }, { move = "ripple", radius = 35, width = 7, waves = 2, anim = "pound" }, { move = "charge", length = 60, width = 11, speed = 80, times = 3 }, { move = "sweep", radius = 24, angle = 180 } } }, PandaBoss = { zoneDamage = 33, zoneScale = 0.93, firstMove = 2, gap = 2, pattern = { { move = "strikes", count = 5, radius = 9, spacing = 11 }, { move = "pound", radius = 21 }, { move = "rain", count = 9, radius = 7.5, spread = 26 }, { move = "strikes", count = 4, radius = 8.5, spacing = 11, rows = 3, fan = 120 } } }, MegaRobot = { zoneDamage = 34, zoneScale = 0.93, firstMove = 2, gap = 1.9, pattern = { { move = "lanes", lines = 5, width = 9, length = 72, waves = 3, anim = "cross" }, { move = "rain", count = 10, radius = 8, spread = 28 }, { move = "fan", lines = 5, spread = 28, length = 58, width = 7, rounds = 2, anim = "cross" }, { move = "charge", length = 65, width = 13, speed = 80, times = 2 } } } },
		},
		Power = { MaxClicksPerSecond = 10, TrainingSwipeInterval = 0.4, TrainingSwipeClicks = 1.25, LevelCostQuad = 2.5, LevelCostGrowth = 1.0075, EarlyLevelCosts = { 35, 45, 56, 64 }, MaxLevel = 100000, ProgressionSpeedup = 2, Cache = { 0, 0 } },
		Rebirth = { SkipProductId = 3729178456, EarlyRequiredLevels = { 5, 15, 25 }, AdminMax = 1000 },
		TrainingStations = { Tag = "TrainingStation", DummyModel = "Dummy", DummyBody = "Body", DummyHitBox = "HitBox", List = { { requiredRebirths = 0, damageMultiplier = 1.5, theme = "wood" }, { requiredRebirths = 2, damageMultiplier = 3, theme = "painted" }, { requiredRebirths = 5, damageMultiplier = 5, theme = "stone" }, { requiredRebirths = 9, damageMultiplier = 8, theme = "iron" }, { requiredRebirths = 14, damageMultiplier = 11, theme = "ocean" }, { requiredRebirths = 20, damageMultiplier = 15, theme = "diamond" }, { requiredRebirths = 0, damageMultiplier = 25, theme = "gold", paid = true, robuxPrice = 45, gamePassId = 2079920311, arenaName = "Good Arena" }, { requiredRebirths = 0, damageMultiplier = 100, theme = "crystal", paid = true, robuxPrice = 199, gamePassId = 2079698324, arenaName = "OP Arena" }, { requiredRebirths = 0, damageMultiplier = 250, theme = "magma", paid = true, robuxPrice = 699, gamePassId = 2078336331, arenaName = "Ultra OP Arena" }, { requiredRebirths = 26, damageMultiplier = 18, theme = "sand" }, { requiredRebirths = 30, damageMultiplier = 21, theme = "coral" }, { requiredRebirths = 33, damageMultiplier = 24, theme = "tiki" }, { requiredRebirths = 36, damageMultiplier = 27, theme = "galleon" }, { requiredRebirths = 39, damageMultiplier = 30, theme = "floe" }, { requiredRebirths = 42, damageMultiplier = 33, theme = "octopus" }, { requiredRebirths = 0, damageMultiplier = 25, theme = "gold", paid = true, robuxPrice = 45, gamePassId = 2079920311 }, { requiredRebirths = 0, damageMultiplier = 100, theme = "crystal", paid = true, robuxPrice = 199, gamePassId = 2079698324 }, { requiredRebirths = 0, damageMultiplier = 250, theme = "magma", paid = true, robuxPrice = 699, gamePassId = 2078336331 }, { requiredRebirths = 43, damageMultiplier = 36, theme = "gnome" }, { requiredRebirths = 44, damageMultiplier = 39, theme = "snail" }, { requiredRebirths = 45, damageMultiplier = 42, theme = "frog" }, { requiredRebirths = 46, damageMultiplier = 45, theme = "honey" }, { requiredRebirths = 47, damageMultiplier = 48, theme = "caterpillar" }, { requiredRebirths = 48, damageMultiplier = 51, theme = "butterfly" }, { requiredRebirths = 0, damageMultiplier = 25, theme = "gold", paid = true, robuxPrice = 45, gamePassId = 2079920311 }, { requiredRebirths = 0, damageMultiplier = 100, theme = "crystal", paid = true, robuxPrice = 199, gamePassId = 2079698324 }, { requiredRebirths = 0, damageMultiplier = 250, theme = "magma", paid = true, robuxPrice = 699, gamePassId = 2078336331 } } },
		Worlds = { Ids = { 1, 2, 3 }, Released = { true, true, true }, PreviewPlaces = { 10514787497 }, Offsets = { Vector3.new(0, 0, 0), Vector3.new(-715, 0, 0), Vector3.new(-1430, 0, 0) }, LobbyPaths = { { "MapRoot" }, { "World2", "Lobby" }, { "World3", "Lobby" } }, UnlockZone = { 0, 18, 36 }, StagesPerWorld = 18, LobbyArrivalName = "LobbyArrival", LobbyArrival = CFrame.new(0, 4.5, 0), WorldAttribute = "World", LeaveLobbyZ = -62.5, EnterLobbyZ = -59, TeleportReach = 30, TeleportCooldown = 2, PortalTag = "WorldsPortal", PortalSignTag = "WorldsPortalSign", WindowName = "Worlds", PortalZoneTag = "WorldsPortalZone", WindowLeaveDistance = 2, ExitPortalTag = "WorldExitPortal", ExitTargetWorldAttribute = "TargetWorld", SignTextAttribute = "SignText", SignScaleAttribute = "SignScale" },
		Zones = { PadWins = { 1, 3, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000, 25000, 50000, 100000, 150000, 250000, 500000, 750000, 1000000, 1500000, 2000000, 3000000, 4000000, 5000000, 7500000, 10000000, 15000000, 20000000, 30000000, 40000000, 50000000, 75000000, 100000000, 150000000, 250000000, 400000000, 500000000, 750000000, 1000000000, 1500000000, 2000000000, 2500000000, 4000000000, 5000000000, 7500000000, 10000000000, 15000000000, 20000000000, 25000000000, 40000000000, 50000000000, 75000000000, 125000000000 }, ClearWallTag = "ZoneClearWall", WinsPadTag = "WinsPad", ZoneIdAttribute = "ZoneId", WinsPadKindAttribute = "WinsPadKind", WinsPadOnceProductId = 3721899616, WinsPadOnceMultiplier = 2, PackMinPadZone = 3, ZoneClearedAttributeFormat = "ZoneCleared_%d" },
		Eggs = {
			Defs = {
				Basic = { name = "Basic Egg", currency = "wins", price = 25, motion = "float" },
				Candy = { name = "Candy Egg", currency = "wins", price = 2500, motion = "float" },
				Royal = { name = "Royal Egg", currency = "robux", price = 49, motion = "float", tagline = "OVERPOWERED", products = { [1] = 3728613683, [3] = 3728613687 } },
				Cosmic = { name = "Cosmic Egg", currency = "robux", price = 99, motion = "float", tagline = "LEGENDARY", products = { [1] = 3728613694, [3] = 3728613700 } },
				Shell = { name = "Shell Egg", currency = "wins", price = 1000000, motion = "float" },
				Coral = { name = "Coral Egg", currency = "wins", price = 25000000, motion = "float" },
				Treasure = { name = "Treasure Egg", currency = "robux", price = 49, motion = "float", tagline = "OVERPOWERED", products = { [1] = 3731120596, [3] = 3731120610 } },
				Dino = { name = "Dino Egg", currency = "wins", price = 500000000, motion = "float" },
				Robot = { name = "Robot Egg", currency = "wins", price = 12500000000, motion = "float" },
				Dragon = { name = "Dragon Egg", currency = "robux", price = 99, motion = "float", tagline = "LEGENDARY", products = { [1] = 3731120613, [3] = 3731120616 } },
			},
			Pools = { Basic = { { petId = "kitty", chance = 50 }, { petId = "chick", chance = 30 }, { petId = "frog", chance = 16 }, { petId = "fox", chance = 3 }, { petId = "panda", chance = 1 } }, Candy = { { petId = "sheep", chance = 50 }, { petId = "penguin", chance = 30 }, { petId = "owl", chance = 16 }, { petId = "koala", chance = 3 }, { petId = "unicorn", chance = 1 } }, Royal = { { petId = "wolf", chance = 40 }, { petId = "bear", chance = 30 }, { petId = "lion", chance = 20 }, { petId = "elephant", chance = 8 }, { petId = "phoenix", chance = 2 } }, Cosmic = { { petId = "bat", chance = 40 }, { petId = "axolotl", chance = 30 }, { petId = "robopup", chance = 20 }, { petId = "astrocat", chance = 8 }, { petId = "cosmicdragon", chance = 2 } }, Shell = { { petId = "hermitcrab", chance = 51.4 }, { petId = "seal", chance = 34.6 }, { petId = "seaturtle", chance = 8.6 }, { petId = "flamingo", chance = 4.3 }, { petId = "dolphin", chance = 1.1 } }, Coral = { { petId = "clownfish", chance = 51.4 }, { petId = "seahorse", chance = 34.6 }, { petId = "octopet", chance = 8.6 }, { petId = "mantaray", chance = 4.3 }, { petId = "narwhal", chance = 1.1 } }, Treasure = { { petId = "parrotpet", chance = 46 }, { petId = "monkeypet", chance = 30.2 }, { petId = "toucan", chance = 13 }, { petId = "goldenturtle", chance = 9.7 }, { petId = "treasuregriffin", chance = 1.1 } }, Dino = { { petId = "stego", chance = 48.7 }, { petId = "trike", chance = 36.48 }, { petId = "ptero", chance = 9.12 }, { petId = "longneck", chance = 4.56 }, { petId = "trex", chance = 1.14 } }, Robot = { { petId = "windupmouse", chance = 48.7 }, { petId = "robobee", chance = 36.48 }, { petId = "tinrobot", chance = 9.12 }, { petId = "robogorilla", chance = 4.56 }, { petId = "roboshark", chance = 1.14 } }, Dragon = { { petId = "luckykoi", chance = 48.7 }, { petId = "liondancer", chance = 36.48 }, { petId = "monkeyking", chance = 9.12 }, { petId = "qilin", chance = 4.56 }, { petId = "goldendragon", chance = 1.14 } } },
			WorldEggOf = { [2] = { Basic = "Shell", Candy = "Coral", Royal = "Treasure" }, [3] = { Basic = "Dino", Candy = "Robot", Royal = "Treasure", Cosmic = "Dragon" } },
			TopRobuxEggs = { Cosmic = true, Dragon = true },
			DisplayTag = "EggDisplay", SignTag = "EggSign", IdAttribute = "EggId", PetDaisSignTag = "PetDaisSign", DaisPetScale = 2.1, DaisPetLift = 0.6,
			PetDaisPaths = { { "MapRoot", "Eggs", "PetDais" }, { "World2", "Lobby", "Eggs", "PetDais" }, { "World3", "Lobby", "Eggs", "PetDais" } },
			WindowDistance = 2.6, WindowLeaveDistance = 5, PedestalHalf = 3.04, HatchMaxDistance = 14,
		},
		Pets = { Defs = { kitty = { name = "Kitty", rarity = "common", multiplier = 1.5 }, chick = { name = "Chick", rarity = "uncommon", multiplier = 2 }, frog = { name = "Frog", rarity = "rare", multiplier = 4 }, fox = { name = "Fox", rarity = "epic", multiplier = 7 }, panda = { name = "Panda", rarity = "legendary", multiplier = 10 }, sheep = { name = "Sheep", rarity = "common", multiplier = 4 }, penguin = { name = "Penguin", rarity = "uncommon", multiplier = 7 }, owl = { name = "Owl", rarity = "rare", multiplier = 12, flies = true }, koala = { name = "Koala", rarity = "epic", multiplier = 16 }, unicorn = { name = "Unicorn", rarity = "legendary", multiplier = 20 }, wolf = { name = "Wolf", rarity = "rare", multiplier = 8 }, bear = { name = "Bear", rarity = "rare", multiplier = 14 }, lion = { name = "Lion", rarity = "epic", multiplier = 22 }, elephant = { name = "Elephant", rarity = "legendary", multiplier = 30 }, phoenix = { name = "Phoenix", rarity = "mythic", multiplier = 50, flies = true }, bat = { name = "Bat", rarity = "epic", multiplier = 15, flies = true }, axolotl = { name = "Axolotl", rarity = "epic", multiplier = 30 }, robopup = { name = "Robo Pup", rarity = "legendary", multiplier = 52 }, astrocat = { name = "Astro Cat", rarity = "mythic", multiplier = 80 }, cosmicdragon = { name = "Cosmic Dragon", rarity = "mythic", multiplier = 120, flies = true }, puppy = { name = "Puppy", rarity = "common", multiplier = 1.5 }, bunny = { name = "Bunny", rarity = "common", multiplier = 2 }, piglet = { name = "Piglet", rarity = "uncommon", multiplier = 4 }, mouse = { name = "Mouse", rarity = "common", multiplier = 4 }, turtle = { name = "Turtle", rarity = "uncommon", multiplier = 7 }, snake = { name = "Snake", rarity = "rare", multiplier = 12 }, tiger = { name = "Tiger", rarity = "epic", multiplier = 16 }, eagle = { name = "Eagle", rarity = "legendary", multiplier = 22, flies = true }, dino = { name = "Dino", rarity = "legendary", multiplier = 30 }, babydragon = { name = "Baby Dragon", rarity = "mythic", multiplier = 50, flies = true }, skywhale = { name = "Sky Whale", rarity = "mythic", multiplier = 2.5, flies = true }, krakenking = { name = "Kraken King", rarity = "mythic", multiplier = 2.5 }, emeralddragon = { name = "Emerald Dragon", rarity = "mythic", multiplier = 2.5, flies = true }, griffin = { name = "Griffin", rarity = "mythic", multiplier = 2.5, flies = true }, cerberus = { name = "Cerberus", rarity = "mythic", multiplier = 2.5 }, hermitcrab = { name = "Hermit Crab", rarity = "common", multiplier = 8 }, seal = { name = "Seal", rarity = "uncommon", multiplier = 11 }, seaturtle = { name = "Sea Turtle", rarity = "rare", multiplier = 15 }, flamingo = { name = "Flamingo", rarity = "epic", multiplier = 21 }, dolphin = { name = "Dolphin", rarity = "legendary", multiplier = 30, flies = true }, clownfish = { name = "Clownfish", rarity = "common", multiplier = 14, flies = true }, seahorse = { name = "Seahorse", rarity = "uncommon", multiplier = 19, flies = true }, octopet = { name = "Octopus", rarity = "rare", multiplier = 25 }, mantaray = { name = "Manta Ray", rarity = "epic", multiplier = 34, flies = true }, narwhal = { name = "Narwhal", rarity = "legendary", multiplier = 45, flies = true }, parrotpet = { name = "Parrot", rarity = "rare", multiplier = 18, flies = true }, monkeypet = { name = "Monkey", rarity = "rare", multiplier = 22 }, toucan = { name = "Toucan", rarity = "epic", multiplier = 28, flies = true }, goldenturtle = { name = "Golden Turtle", rarity = "legendary", multiplier = 38 }, treasuregriffin = { name = "Griffin", rarity = "mythic", multiplier = 90, flies = true }, stego = { name = "Stegosaurus", rarity = "common", multiplier = 14 }, trike = { name = "Triceratops", rarity = "uncommon", multiplier = 19 }, ptero = { name = "Pterodactyl", rarity = "rare", multiplier = 26, flies = true }, longneck = { name = "Long Neck", rarity = "epic", multiplier = 36 }, trex = { name = "T-Rex", rarity = "legendary", multiplier = 50 }, windupmouse = { name = "Wind-Up Mouse", rarity = "common", multiplier = 17 }, robobee = { name = "Robo Bee", rarity = "uncommon", multiplier = 23, flies = true }, tinrobot = { name = "Tin Robot", rarity = "rare", multiplier = 31 }, robogorilla = { name = "Robo Gorilla", rarity = "epic", multiplier = 44 }, roboshark = { name = "Robo Shark", rarity = "legendary", multiplier = 65, flies = true }, luckykoi = { name = "Lucky Koi", rarity = "epic", multiplier = 40, flies = true }, liondancer = { name = "Lion Dancer", rarity = "legendary", multiplier = 70 }, monkeyking = { name = "Monkey King", rarity = "legendary", multiplier = 110, flies = true }, qilin = { name = "Qilin", rarity = "mythic", multiplier = 160 }, goldendragon = { name = "Golden Dragon", rarity = "mythic", multiplier = 250, flies = true } }, MaxEquipped = 3, EquippedAttribute = "EquippedPets", PaidEggsBlockedAttribute = "PaidEggsBlocked", PackItems = { ProPack = true }, BestPetId = "emeralddragon", BestPetFactor = 2.5, PremiumPetProductId = 3729885188, PremiumPetPromptName = "BuyPremiumPet" },
		Quests = { Defs = { { id = "dPlay15", period = "daily", kind = "play", target = 900, title = "Play 15 min", reward = { kind = "boost", boost = "power", minutes = 10 } }, { id = "dEnemies80", period = "daily", kind = "enemies", target = 80, title = "Defeat 80 enemies", reward = { kind = "gift", tier = "min15" } }, { id = "dBosses6", period = "daily", kind = "bosses", target = 6, title = "Defeat 6 bosses", reward = { kind = "egg", eggId = "Candy" } }, { id = "dStages45", period = "daily", kind = "stages", target = 45, title = "Clear 45 stages", reward = { kind = "wins", factor = 1.5 } }, { id = "dEggs8", period = "daily", kind = "eggs", target = 8, title = "Open 8 eggs", reward = { kind = "boost", boost = "wins", minutes = 5 } }, { id = "dPlay45", period = "daily", kind = "play", target = 2700, title = "Play 45 min", reward = { kind = "egg", eggId = "Candy" } }, { id = "wDaily25", period = "weekly", kind = "dailyQuests", target = 25, title = "Complete 25 daily quests", reward = { kind = "egg", eggId = "Royal" } }, { id = "wTrain120", period = "weekly", kind = "trainTime", target = 7200, title = "Train 120 min in a zone", reward = { kind = "boost", boost = "power10", minutes = 10 } }, { id = "wPlay300", period = "weekly", kind = "play", target = 18000, title = "Play 300 min", reward = { kind = "gift", tier = "min60", count = 3 } }, { id = "wStages500", period = "weekly", kind = "stages", target = 500, title = "Clear 500 stages", reward = { kind = "boost", boost = "wins", minutes = 30 } } }, StreakBonusPerDay = 5, StreakMaxDays = 10, Default = { day = 0, week = 0, daily = {}, weekly = {}, claimedDaily = {}, claimedWeekly = {}, streak = 0, streakDay = 0 } },
		DailyRewards = { Days = 7, Window = "Daily", Celestial = { id = "celestial", title = "Celestial Gift", giftIcon = "rbxassetid://98313822937779", rewards = { { kind = "egg", eggId = "Candy", chance = 24 }, { kind = "boost", boost = "power", minutes = 15, chance = 24 }, { kind = "boost", boost = "wins", minutes = 15, chance = 24 }, { kind = "egg", eggId = "Royal", chance = 24 }, { kind = "egg", eggId = "Cosmic", chance = 4 } } }, FirstWeek = { { day = 1, reward = { kind = "boost", boost = "wins", minutes = 5 } }, { day = 2, reward = { kind = "gift" } }, { day = 3, reward = { kind = "egg", eggId = "Royal" } }, { day = 4, reward = { kind = "gift" } }, { day = 5, reward = { kind = "aura", aura = "ultra" } }, { day = 6, reward = { kind = "gift" } }, { day = 7, reward = { kind = "egg", eggId = "Cosmic" } } }, RepeatWeeks = { { day = 1, reward = { kind = "boost", boost = "wins", minutes = 10 } }, { day = 2, reward = { kind = "gift" } }, { day = 3, reward = { kind = "egg", eggId = "Royal" } }, { day = 4, reward = { kind = "gift" } }, { day = 5, reward = { kind = "boost", boost = "power5", minutes = 10 } }, { day = 6, reward = { kind = "gift" } }, { day = 7, reward = { kind = "egg", eggId = "Cosmic" } } }, Default = { claimed = 0, lastDay = -1 } },
		PlaytimeRewards = { Tiers = { { id = "min5", title = "Every 5 Min", interval = 300, dailyClaims = 9, giftIcon = "rbxassetid://122789237249405", rewards = { { kind = "egg", eggId = "Basic", chance = 45 }, { kind = "boost", boost = "power", minutes = 3, chance = 25 }, { kind = "boost", boost = "wins", minutes = 3, chance = 20 }, { kind = "egg", eggId = "Candy", chance = 9.5 }, { kind = "egg", eggId = "Royal", chance = 0.5 } } }, { id = "min15", title = "Every 15 Min", interval = 900, dailyClaims = 4, giftIcon = "rbxassetid://116659136236135", rewards = { { kind = "egg", eggId = "Basic", chance = 30 }, { kind = "egg", eggId = "Candy", chance = 25 }, { kind = "boost", boost = "power", minutes = 6, chance = 22 }, { kind = "boost", boost = "wins", minutes = 4, chance = 20 }, { kind = "egg", eggId = "Royal", chance = 3 } } }, { id = "min60", title = "Every 60 Min", interval = 3600, dailyClaims = 1, giftIcon = "rbxassetid://137880191067942", rewards = { { kind = "egg", eggId = "Candy", chance = 35 }, { kind = "boost", boost = "power", minutes = 12, chance = 25 }, { kind = "boost", boost = "wins", minutes = 8, chance = 25 }, { kind = "egg", eggId = "Royal", chance = 12 }, { kind = "egg", eggId = "Cosmic", chance = 3 } } } } },
		GamePasses = { PowerTiers = { { multiplier = 1.5, passId = 2078300336 }, { multiplier = 2, passId = 2079368311 }, { multiplier = 4, passId = 2079920310 }, { multiplier = 8, passId = 2079962316 }, { multiplier = 16, passId = 2078528329 }, { multiplier = 32, passId = 2079410315 }, { multiplier = 64, passId = 2078636326 }, { multiplier = 128, passId = 2078462412 }, { multiplier = 256, passId = 2079788407 } }, Ids = { petEquip1 = 2079392329, petEquip2 = 2079176334, winsPad3 = 2078342326, speed2 = 2079914325, autoRebirth = 2079290326, opAutoClicker = 2098840646 }, WinsPadMultiplier = 2, WalkSpeedAttribute = "WalkSpeedMultiplier" },
		Products = {
			SkipCat = 3730346899,
			Potions = { PowerPotion2 = { productId = 3730346901, boost = "power", minutes = 10 }, WinsPotion2 = { productId = 3730346905, boost = "wins", minutes = 10 }, PowerPotion5 = { productId = 3730346907, boost = "power5", minutes = 15 }, PowerPotion10 = { productId = 3730346912, boost = "power10", minutes = 15 } },
			PowerPacks = { { productId = 3730147426, clicks = 88, hudButton = "Product1", storeItem = "PowerPack1" }, { productId = 3730147430, clicks = 528, hudButton = "Product2", storeItem = "PowerPack2" }, { productId = 3730147437, clicks = 3168, hudButton = "Product3", storeItem = "PowerPack3" } },
			StarterPackProductId = 3730355630, ProPackProductId = 3730346914,
			StarterPack = { eggs = {}, pads = 0, pet = "penguin", power = 10000, boosts = { { "wins", 10 } } },
			ProPack = { eggs = { { "Royal", 2 }, { "Candy", 3 }, { "Candy", 3 } }, pads = 25, boosts = { { "power", 60 }, { "wins", 30 } } },
			StarterOffer = { Pads = 2, Window = "StarterOffer" },
			SolarCat = { SkinId = 124, ProductId = 3733607997, Factor = 3, Text = "+200% YOUR BEST CAT!", Prompt = "SolarCatPrompt", SignTag = "SolarCatSign" },
			Gifts = {
				StarterPack = { label = "Starter Pack", productId = 3730356292, kind = { once = "starterPack", product = 3730355630 } },
				GokuCat = { label = "Goku Cat", productId = 3734808781, kind = { once = "gokuCat", product = 3733607997 } },
				ProPack = { label = "Pro Pack", productId = 3730356293, kind = { product = 3730346914 } },
				OpPet = { label = "Emerald Dragon", productId = 3730356295, kind = { product = 3729885188 } },
				ArenaGood = { label = "Good Arena", productId = 3730356298, kind = { pass = 2079920311 } },
				ArenaOp = { label = "OP Arena", productId = 3730356299, kind = { pass = 2079698324 } },
				ArenaUltra = { label = "Ultra OP Arena", productId = 3730356300, kind = { pass = 2078336331 } },
				PetEquip1 = { label = "+1 Pet Equip", productId = 3730356301, kind = { pass = 2079392329 } },
				PetEquip2 = { label = "+2 Pet Equip", productId = 3730356305, kind = { pass = 2079176334 } },
				WinsPad3 = { label = "x2 Wins Pad", productId = 3730356307, kind = { pass = 2078342326 } },
				Speed2 = { label = "x2 Speed", productId = 3730356310, kind = { pass = 2079914325 } },
				AutoRebirth = { label = "Auto Rebirth", productId = 3730356312, kind = { pass = 2079290326 } },
				OpAutoClicker = { label = "OP AutoClicker", productId = 3730356314, kind = { pass = 2098840646 } },
				SkipCat = { label = "Skip Cat", productId = 3730356316, kind = { product = 3730346899 } },
				SkipRebirth = { label = "Skip Rebirth", productId = 3730356319, kind = { product = 3729178456 } },
				PowerPotion2 = { label = "x2 Power Potion", productId = 3730356329, kind = { product = 3730346901 } },
				WinsPotion2 = { label = "x2 Wins Potion", productId = 3730356331, kind = { product = 3730346905 } },
				PowerPotion5 = { label = "x5 Power Potion", productId = 3730356332, kind = { product = 3730346907 } },
				PowerPotion10 = { label = "x10 Power Potion", productId = 3730356333, kind = { product = 3730346912 } },
				PowerPack1 = { label = "Power Pack 1", productId = 3730356334, kind = { product = 3730147426 } },
				PowerPack2 = { label = "Power Pack 2", productId = 3730356338, kind = { product = 3730147430 } },
				PowerPack3 = { label = "Power Pack 3", productId = 3730356340, kind = { product = 3730147437 } },
			},
			GiftOrder = { "StarterPack", "ProPack", "OpPet", "ArenaGood", "ArenaOp", "ArenaUltra", "AutoRebirth", "PetEquip1", "PetEquip2", "WinsPad3", "Speed2", "PowerPotion2", "PowerPotion5", "PowerPotion10", "WinsPotion2", "PowerPack1", "PowerPack2", "PowerPack3", "OpAutoClicker", "SkipRebirth", "GokuCat" },
			MaxGiftsReceivedKept = 50, AdminGokuCatKey = "GokuCat",
			DeathOffer = { Seconds = 8, ReviveProductId = 3730500392, RevengeProductId = 3730500398, RevivingAttribute = "Reviving", Products = { revive = 3730500392, revenge = 3730500398 } },
		},
		ClickBubbles = { IntervalMin = 7, IntervalMax = 9, SurpriseChance = 0.3333333333333333, SurpriseDelay = 2, Lifetime = 6, Kinds = { "x2", "x50", "x250" }, Defs = { x2 = { kind = "x2", multiplier = 2, seconds = 3, popupsPerSecond = 2.5, popupScale = 1, totalPopup = false, chance = 1, face = "gold" }, x50 = { kind = "x50", multiplier = 50, seconds = 3, popupsPerSecond = 12, popupScale = 1, totalPopup = true, productId = 3733580418, chance = 0.15, face = "purple" }, x250 = { kind = "x250", multiplier = 250, seconds = 3, popupsPerSecond = 20, popupScale = 1.2, totalPopup = true, productId = 3733580428, chance = 0.05, face = "rainbow" } } },
		CatShowcase = { List = { { trophyPrice = 0, damageBonus = 1, rarity = "uncommon" }, { trophyPrice = 1, damageBonus = 2, rarity = "uncommon" }, { trophyPrice = 5, damageBonus = 3, rarity = "rare" }, { trophyPrice = 25, damageBonus = 5, rarity = "rare" }, { trophyPrice = 100, damageBonus = 8, rarity = "rare" }, { trophyPrice = 250, damageBonus = 15, rarity = "epic" }, { trophyPrice = 750, damageBonus = 25, rarity = "epic" }, { trophyPrice = 2000, damageBonus = 60, rarity = "epic" }, { trophyPrice = 5000, damageBonus = 150, rarity = "legendary" }, { trophyPrice = 15000, damageBonus = 500, rarity = "legendary" }, { trophyPrice = 50000, damageBonus = 1500, rarity = "legendary" }, { trophyPrice = 250000, damageBonus = 5000, rarity = "mythic" }, { trophyPrice = 1000000, damageBonus = 25000, rarity = "mythic" }, { trophyPrice = 1500000, damageBonus = 50000, rarity = "uncommon" }, { trophyPrice = 2500000, damageBonus = 80000, rarity = "uncommon" }, { trophyPrice = 4000000, damageBonus = 125000, rarity = "rare" }, { trophyPrice = 6000000, damageBonus = 200000, rarity = "rare" }, { trophyPrice = 10000000, damageBonus = 300000, rarity = "rare" }, { trophyPrice = 15000000, damageBonus = 500000, rarity = "epic" }, { trophyPrice = 25000000, damageBonus = 750000, rarity = "epic" }, { trophyPrice = 40000000, damageBonus = 1250000, rarity = "epic" }, { trophyPrice = 60000000, damageBonus = 2000000, rarity = "legendary" }, { trophyPrice = 100000000, damageBonus = 3500000, rarity = "legendary" }, { trophyPrice = 150000000, damageBonus = 8000000, rarity = "legendary" }, { trophyPrice = 250000000, damageBonus = 20000000, rarity = "mythic" }, { trophyPrice = 500000000, damageBonus = 50000000, rarity = "mythic" }, { trophyPrice = 750000000, damageBonus = 100000000, rarity = "uncommon" }, { trophyPrice = 1250000000, damageBonus = 130000000, rarity = "uncommon" }, { trophyPrice = 2000000000, damageBonus = 170000000, rarity = "rare" }, { trophyPrice = 3000000000, damageBonus = 220000000, rarity = "rare" }, { trophyPrice = 5000000000, damageBonus = 300000000, rarity = "rare" }, { trophyPrice = 7500000000, damageBonus = 400000000, rarity = "epic" }, { trophyPrice = 12500000000, damageBonus = 550000000, rarity = "epic" }, { trophyPrice = 20000000000, damageBonus = 750000000, rarity = "epic" }, { trophyPrice = 30000000000, damageBonus = 1100000000, rarity = "legendary" }, { trophyPrice = 50000000000, damageBonus = 1600000000, rarity = "legendary" }, { trophyPrice = 75000000000, damageBonus = 2500000000, rarity = "legendary" }, { trophyPrice = 125000000000, damageBonus = 5000000000, rarity = "mythic" }, { trophyPrice = 250000000000, damageBonus = 10000000000, rarity = "mythic" } }, Paths = { { "MapRoot", "CatShowcase" }, { "World2", "Lobby", "CatShowcase" }, { "World3", "Lobby", "CatShowcase" } }, CatIndexAttribute = "CatIndex", OwnedSkinsAttribute = "OwnedCatSkins", EquippedCatAttribute = "EquippedCat", ShowcaseSkinsAttribute = "CatShowcaseSkins", RetiredCats = { [3] = 4, [32] = 4, [10] = 8, [13] = 11, [5] = 6, [9] = 52, [38] = 62, [14] = 54, [45] = 30, [60] = 40, [61] = 40, [48] = 39, [41] = 40, [74] = 59, [35] = 33 }, World2Skins = { 82, 83, 77, 78, 33, 49, 79, 75, 39, 71, 37, 59, 40 }, World3Skins = { 153, 150, 155, 86, 98, 142, 191, 165, 187, 95, 172, 90, 148 } },
		Tutorial = { Steps = { GoToBattle = 0, KillEnemies = 1, GrabWinPad = 2, BuyCat = 3, UseSpecial = 4, UseUltimate = 5, GoToTraining = 6, ReachLevel = 7, OpenRebirth = 8, DoRebirth = 9, Done = 10 }, Zone = 1, Station = 1, LockedZone = 2, CatIndex = 2, ArenaLockStep = 3 },
		Settings = { Defaults = { sfx = true, sfxVolume = 1, music = true, musicVolume = 0.75, ownPets = true, otherPets = true, ownAura = true, otherAuras = true, performance = false, speed2 = true } },
		PlayerDefaults = { firstJoinTime = 0, lastJoinTime = 0, purchaseIds = {}, gamePasses = {}, autoRebirth = true, passTestMode = false, starterPackBought = false, starterOfferPads = 0, starterOfferShown = false, giftTargets = {}, giftOutbox = {}, giftInbox = {}, giftsReceived = {}, wins = 0, pendingWinsZone = 0, bestPadZone = 0, bestClearedZone = 0, currentWorld = 1, unlockedWorld = 1, announcedWorld = 1, power = 1, rebirths = 0, bestPower = 0, bestWins = 0, totalPlaytime = 0, ownedCats = {}, equippedCat = 0, pets = {}, equippedPets = {}, nextPetUid = 1, lastHatch = { serial = 0, eggId = "", petIds = {} }, ownedAuras = {}, equippedAura = "", tutorialStep = 0, introSeen = false, playtime = { day = 0, progress = {}, claimed = {} }, boosts = { power = 0, wins = 0, power5 = 0, power10 = 0 }, opAutoClicker = 0, freeAutoClickerSeconds = 0, freeAutoClickerDay = -1, clickBurst = { kind = "x2", clicks = 0 }, dailyRewards = { claimed = 0, lastDay = -1 }, funnels = { tracked = false, visits = 0, bestEnteredZone = 0 }, stats = { window = 0, day = 0, paidWindow = 0, paidDay = 0, everPaid = false }, stageFirstClears = {}, afkRejoin = { at = 0, sessionStart = 0, firstSession = false, rejoins = 0, station = 0, spotX = 0, spotZ = 0, yaw = 0, opOn = false, freeOn = false }, leaveOfferClaimedAt = 0, communityRewardClaimed = false, communityLikeAsked = false, favoritePromptShown = false },
		FreeReward = { ChestTag = "FreeRewardChest", ZoneTag = "FreeRewardZone", SignTag = "FreeRewardChestSign", GroupId = 921450075, WindowName = "CommunityRewards", WindowLeaveDistance = 2, PowerBonusPercent = 10, WinsReward = 50, BonusAttribute = "CommunityBonus", LikeWait = 6 },
		FriendBoost = { PowerBonusPercent = 10, InServerAttribute = "FriendsInServer", InviteMessage = "Invite your friends: +10% Power for each friend in your server!" },
		Leaderboards = { Stats = { "rebirths", "playtime", "wins" }, ScreenTag = "LeaderboardScreen", TitleTag = "LeaderboardTitle", Scale = 0.85, Size = 50, VisibleRows = 10 },
		RateLimit = { Capacity = 40, RefillPerSecond = 20, InitialTokens = 39 },
		Admin = { UserIds = { 10514787497, -1, -2, -3, -4, -5, -6, -7, -8, -9, -10 }, StatLimits = { level = { min = 1, max = 16000 }, power = { min = 1, max = 1e63 }, wins = { min = 0, max = 1000000000000000 }, rebirths = { min = 0, max = 1000 } }, Stats = { "level", "power", "wins", "rebirths" } },
		Enums = {
			AbilityKinds = { "attack", "special", "ultimate" },
			NotificationKinds = { "info", "success", "warning", "error", "custom" },
			NotificationDefaultDuration = 4,
			DeathOfferChoices = { "revive", "revenge", "no" },
			CommunityRewardResults = { "claimed", "notInGroup", "likeFirst", "failed" },
			BossMoves = { "leap", "pound", "rain", "sweep", "charge", "strikes", "burrow", "cross", "frost", "lob", "wheel", "blink" },
			BossZoneShapes = { "circle", "ring", "sector", "line" },
			BossZoneImpacts = { "sweep", "frost", "slam", "drop", "bomb", "beam", "quake", "none" },
			CommandArgTypes = { "string", "number", "boolean", "player" },
			SettingsKeys = { "sfx", "sfxVolume", "music", "musicVolume", "ownPets", "otherPets", "ownAura", "otherAuras", "performance", "speed2" },
		},
		NumberSuffixes = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg" },
		Flow = {
			ProgressChain = { "Claim", "EquipPets", "Aura", "Hatch", "Rebirth", "Train" },
			PlaytimeGiftIds = { "min5", "min15", "min60" },
			ReportWindows = { "Rebirth", "Daily", "Auras", "Pets", "Quests", "StarterOffer", "Egg", "Settings", "Rewards", "Worlds", "" },
		},
	}

	function GameData.Power.powerForLevel(level)
		if level <= 1 then
			return 0
		end
		local cache = GameData.Power.Cache
		local capped = math.min(math.floor(level), GameData.Power.MaxLevel)
		while #cache <= capped do
			local previousLevel = #cache - 1
			local previousPower = cache[previousLevel + 1]
			local cost = nil
			if previousLevel >= 1 then
				cost = GameData.Power.EarlyLevelCosts[previousLevel]
			end
			if cost == nil then
				cost = math.ceil(GameData.Power.LevelCostQuad * previousLevel * previousLevel * GameData.Power.LevelCostGrowth ^ previousLevel)
			end
			table.insert(cache, previousPower + cost)
		end
		return cache[capped + 1]
	end

	function GameData.Power.levelFromPower(power)
		if power <= 0 then
			return 1
		end
		local low = 1
		local high = 2
		while GameData.Power.powerForLevel(high) <= power do
			if high >= GameData.Power.MaxLevel then
				return GameData.Power.MaxLevel
			end
			low = high
			high = math.min(high * 2, GameData.Power.MaxLevel)
		end
		while high - low > 1 do
			local middle = math.floor((low + high) / 2)
			if GameData.Power.powerForLevel(middle) <= power then
				low = middle
			else
				high = middle
			end
		end
		return low
	end

	function GameData.Power.powerToNextLevel(level)
		local early = nil
		if level >= 1 then
			early = GameData.Power.EarlyLevelCosts[level]
		end
		if early ~= nil then
			return early
		end
		return math.ceil(GameData.Power.LevelCostQuad * level * level * GameData.Power.LevelCostGrowth ^ level)
	end

	function GameData.Power.clickMultiplier(baseValue, rebirths, factorC, factorD)
		return baseValue * GameData.Rebirth.multiplier(rebirths) * factorC * factorD
	end

	function GameData.Power.clickGain(clicks, baseValue, rebirths, factorC, factorD)
		return math.max(1, clicks * (baseValue * GameData.Rebirth.multiplier(rebirths) * factorC * factorD))
	end

	function GameData.Rebirth.requiredLevel(rebirths)
		if rebirths < 3 then
			return GameData.Rebirth.EarlyRequiredLevels[rebirths + 1]
		elseif rebirths <= 21 then
			return 50 + 25 * (rebirths - 3)
		elseif rebirths <= 31 then
			return 550 + 50 * (rebirths - 22)
		elseif rebirths <= 41 then
			return 1100 + 100 * (rebirths - 32)
		end
		return 2200 + 200 * (rebirths - 42)
	end

	function GameData.Rebirth.multiplier(rebirths)
		return 1 + rebirths
	end

	function GameData.GamePasses.owns(data, passId)
		if passId == nil then
			return false
		end
		return table.find(data.gamePasses or {}, passId) ~= nil
	end

	function GameData.TrainingStations.isUnlocked(definition, data)
		if definition.paid ~= true then
			return data.rebirths >= definition.requiredRebirths
		end
		return GameData.GamePasses.owns(data, definition.gamePassId)
	end

	function GameData.TrainingStations.indexFromName(name)
		local suffix = string.match(name, "_(%d+)$")
		if suffix == nil then
			return nil
		end
		return tonumber(suffix)
	end

	function GameData.TrainingStations.findHitBox(station)
		local dummy = station:FindFirstChild(GameData.TrainingStations.DummyModel)
		if dummy == nil then
			return nil
		end
		local hitBox = dummy:FindFirstChild(GameData.TrainingStations.DummyHitBox)
		if hitBox ~= nil and hitBox:IsA("BasePart") then
			return hitBox
		end
		return nil
	end

	function GameData.Worlds.worldOfZone(zone)
		if zone > 36 then
			return 3
		end
		if zone > 18 then
			return 2
		end
		return 1
	end

	function GameData.Worlds.globalZone(world, localZone)
		return (world - 1) * 18 + localZone
	end

	function GameData.Worlds.isUnlocked(world, data)
		return world <= data.unlockedWorld
	end

	function GameData.Zones.getPadWins(zone, kind)
		local base = GameData.Zones.PadWins[zone] or 0
		if kind == "paid" then
			return base * 2
		end
		return base
	end

	function GameData.Eggs.worldOf(eggId)
		for _, world in ipairs({ 2, 3 }) do
			for _, mapped in pairs(GameData.Eggs.WorldEggOf[world]) do
				if mapped == eggId then
					return world
				end
			end
		end
		return 1
	end

	function GameData.Quests.dayNumber(now)
		return math.floor(now / 86400)
	end

	function GameData.Quests.weekNumber(now)
		return math.floor((now + 259200) / 604800)
	end

	function GameData.Quests.isClaimable(questState, definition, now)
		local isDaily = definition.period == "daily"
		if isDaily and questState.day ~= GameData.Quests.dayNumber(now) then
			return false
		end
		if not isDaily and questState.week ~= GameData.Quests.weekNumber(now) then
			return false
		end
		local progressTable = isDaily and questState.daily or questState.weekly
		local claimedList = isDaily and questState.claimedDaily or questState.claimedWeekly
		local progress = progressTable[definition.kind] or 0
		return math.min(definition.target, progress) >= definition.target and table.find(claimedList, definition.id) == nil
	end

	function GameData.PlaytimeRewards.dayNumber(now)
		return math.floor(now / 86400)
	end

	function GameData.PlaytimeRewards.isGiftReady(playtimeState, tier)
		local claims = tier.dailyClaims - (playtimeState.claimed[tier.id] or 0)
		return math.max(0, claims) > 0 and (playtimeState.progress[tier.id] or 0) >= tier.interval
	end

	function GameData.DailyRewards.canClaim(rewardState, today)
		return rewardState.lastDay < today
	end

	function GameData.AutoClicker.freeUnlocked(data, today)
		local seconds = data.freeAutoClickerDay ~= today and 0 or data.freeAutoClickerSeconds
		return seconds >= GameData.AutoClicker.FreeUnlockSeconds
	end

	local function paramDef(name, valueType, values, optional)
		return { name = name, type = valueType, values = values, optional = optional }
	end

	local function idList(list, key)
		local ids = {}
		for _, entry in ipairs(list) do
			table.insert(ids, entry[key])
		end
		return ids
	end

	local eventsFolderName = "shared/network@GlobalEvents"
	local functionsFolderName = "shared/network@GlobalFunctions"
	local RemoteSchema = {}

	local function defineRemote(folderName, name, direction, params, status, minInterval)
		RemoteSchema[name] = {
			path = "ReplicatedStorage." .. folderName .. "." .. name,
			folder = folderName,
			kind = "RemoteEvent",
			direction = direction,
			params = params,
			minInterval = minInterval or 0.1,
			status = status,
		}
	end

	local verified = "verified"
	local filesOnly = "found in files, not in spy log"
	local toServer = "ClientToServer"
	local toClient = "ServerToClient"
	local abilityKinds = GameData.Enums.AbilityKinds
	local auraIds = idList(GameData.Auras, "id")
	local questIds = idList(GameData.Quests.Defs, "id")
	local winsEggIds = {}
	for eggId, definition in pairs(GameData.Eggs.Defs) do
		if definition.currency == "wins" then
			table.insert(winsEggIds, eggId)
		end
	end
	table.sort(winsEggIds, function(left, right)
		return GameData.Eggs.Defs[left].price < GameData.Eggs.Defs[right].price
	end)
	local hatchEggIds = {}
	for eggId in pairs(GameData.Eggs.Defs) do
		table.insert(hatchEggIds, eggId)
	end

	defineRemote(eventsFolderName, "RequestState", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "CatAttack", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "SwordCatAttack", toServer, { paramDef("value", "number") }, filesOnly)
	defineRemote(eventsFolderName, "UseAbility", toServer, { paramDef("abilityKind", "string", abilityKinds), paramDef("origin", "Vector3"), paramDef("direction", "Vector3"), paramDef("target", "Model", nil, true) }, verified)
	defineRemote(eventsFolderName, "Train", toServer, {}, verified, 0.1)
	defineRemote(eventsFolderName, "ClaimClickBubble", toServer, { paramDef("bubbleId", "number") }, "unverified")
	defineRemote(eventsFolderName, "RequestRebirth", toServer, {}, verified)
	defineRemote(eventsFolderName, "RequestRebirthSkip", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "SetAutoRebirth", toServer, { paramDef("enabled", "boolean") }, filesOnly)
	defineRemote(eventsFolderName, "RequestGift", toServer, { paramDef("receiver", "string"), paramDef("value", "number") }, filesOnly)
	defineRemote(eventsFolderName, "AcceptGift", toServer, { paramDef("giftId", "string") }, filesOnly)
	defineRemote(eventsFolderName, "RequestHatch", toServer, { paramDef("eggId", "string", hatchEggIds), paramDef("count", "number", { 1, 3 }) }, verified)
	defineRemote(eventsFolderName, "TogglePetEquipped", toServer, { paramDef("petUid", "number") }, filesOnly)
	defineRemote(eventsFolderName, "EquipBestPets", toServer, {}, verified)
	defineRemote(eventsFolderName, "UnequipAllPets", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "DeletePets", toServer, { paramDef("petUids", "table") }, filesOnly)
	defineRemote(eventsFolderName, "BuyAura", toServer, { paramDef("auraId", "string", auraIds) }, "partially verified")
	defineRemote(eventsFolderName, "ToggleAuraEquipped", toServer, { paramDef("auraId", "string", auraIds) }, filesOnly)
	defineRemote(eventsFolderName, "EquipCat", toServer, { paramDef("catIndex", "number") }, "unverified")
	defineRemote(eventsFolderName, "TutorialProgress", toServer, { paramDef("step", "number") }, verified)
	defineRemote(eventsFolderName, "IntroDone", toServer, { paramDef("done", "boolean") }, verified)
	defineRemote(eventsFolderName, "IntroProgress", toServer, { paramDef("step", "number") }, verified)
	defineRemote(eventsFolderName, "ReportWindow", toServer, { paramDef("windowName", "string", GameData.Flow.ReportWindows) }, verified)
	defineRemote(eventsFolderName, "ClaimPlaytimeGift", toServer, { paramDef("tierId", "string", GameData.Flow.PlaytimeGiftIds) }, verified)
	defineRemote(eventsFolderName, "ClaimDailyReward", toServer, {}, verified)
	defineRemote(eventsFolderName, "ClaimQuest", toServer, { paramDef("questId", "string", questIds) }, filesOnly)
	defineRemote(eventsFolderName, "ToggleOpAutoClicker", toServer, {}, verified)
	defineRemote(eventsFolderName, "AfkRejoin", toServer, { paramDef("enabled", "boolean") }, filesOnly)
	defineRemote(eventsFolderName, "SaveSettings", toServer, { paramDef("settings", "table") }, filesOnly)
	defineRemote(eventsFolderName, "ChooseDeathOffer", toServer, { paramDef("choice", "string", GameData.Enums.DeathOfferChoices) }, filesOnly)
	defineRemote(eventsFolderName, "ClaimLeaveOffer", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "StarterOfferSeen", toServer, {}, verified)
	defineRemote(eventsFolderName, "FavoritePromptSeen", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "FriendMade", toServer, {}, filesOnly)
	defineRemote(eventsFolderName, "RequestWorldTeleport", toServer, { paramDef("worldId", "number", GameData.Worlds.Ids) }, filesOnly, GameData.Worlds.TeleportCooldown)
	defineRemote(eventsFolderName, "AcknowledgeWorldUnlock", toServer, {}, filesOnly)

	defineRemote(eventsFolderName, "AfkRejoinNow", toClient, {}, filesOnly)
	defineRemote(eventsFolderName, "LeaderboardsUpdated", toClient, { paramDef("boards", "table") }, filesOnly)
	defineRemote(eventsFolderName, "ShowNotification", toClient, { paramDef("message", "string"), paramDef("kind", "string", GameData.Enums.NotificationKinds), paramDef("duration", "number", nil, true) }, filesOnly)
	defineRemote(eventsFolderName, "SyncPayload", toClient, { paramDef("payload", "table", nil, true) }, filesOnly)
	defineRemote(eventsFolderName, "ShowGlobalMessage", toClient, { paramDef("message", "table") }, filesOnly)
	defineRemote(eventsFolderName, "CatEquipped", toClient, { paramDef("catId", "string") }, filesOnly)
	defineRemote(eventsFolderName, "CatBuyRefused", toClient, { paramDef("reason", "string") }, filesOnly)
	defineRemote(eventsFolderName, "CatAttacked", toClient, { paramDef("target", "Model") }, filesOnly)
	defineRemote(eventsFolderName, "SwordCatAttacked", toClient, { paramDef("target", "Model"), paramDef("value", "number") }, filesOnly)
	defineRemote(eventsFolderName, "MonsterAttacked", toClient, { paramDef("monster", "Model") }, filesOnly)
	defineRemote(eventsFolderName, "MonsterHit", toClient, { paramDef("monster", "Model"), paramDef("damage", "number"), paramDef("tag", "string", nil, true) }, filesOnly)
	defineRemote(eventsFolderName, "AbilityCast", toClient, { paramDef("caster", "Model"), paramDef("abilityId", "string") }, filesOnly)
	defineRemote(eventsFolderName, "SeekPlan", toClient, { paramDef("abilityId", "string"), paramDef("plan", "table") }, filesOnly)
	defineRemote(eventsFolderName, "AbilityRefused", toClient, { paramDef("abilityKind", "string", abilityKinds), paramDef("value", "number") }, filesOnly)
	defineRemote(eventsFolderName, "CatHurt", toClient, { paramDef("damage", "number") }, filesOnly)
	defineRemote(eventsFolderName, "BossMove", toClient, { paramDef("boss", "Model"), paramDef("move", "string", GameData.Enums.BossMoves) }, filesOnly)
	defineRemote(eventsFolderName, "BossZone", toClient, { paramDef("boss", "Model"), paramDef("zone", "table") }, filesOnly)
	defineRemote(eventsFolderName, "BossTravel", toClient, { paramDef("boss", "Model"), paramDef("travel", "table") }, filesOnly)
	defineRemote(eventsFolderName, "CatHealed", toClient, { paramDef("amount", "number") }, filesOnly)
	defineRemote(eventsFolderName, "AutoTrained", toClient, { paramDef("gain", "number") }, filesOnly)
	defineRemote(eventsFolderName, "ClickBubble", toClient, { paramDef("bubbleId", "number"), paramDef("kind", "string", GameData.ClickBubbles.Kinds), paramDef("value", "number") }, filesOnly)
	defineRemote(eventsFolderName, "WinsCollected", toClient, {}, filesOnly)
	defineRemote(eventsFolderName, "Rebirthed", toClient, { paramDef("rebirths", "number") }, filesOnly)
	defineRemote(eventsFolderName, "PlaytimeGiftOpened", toClient, { paramDef("tierId", "string"), paramDef("values", "table") }, filesOnly)
	defineRemote(eventsFolderName, "DeathOffer", toClient, { paramDef("seconds", "number"), paramDef("flag", "boolean") }, filesOnly)
	defineRemote(eventsFolderName, "DeathOfferClosed", toClient, {}, filesOnly)

	defineRemote(functionsFolderName, "ExecuteCommand", toServer, { paramDef("command", "string"), paramDef("arguments", "table") }, filesOnly)
	defineRemote(functionsFolderName, "GetCommandList", toServer, {}, filesOnly)
	defineRemote(functionsFolderName, "GetEnumLists", toServer, {}, filesOnly)
	defineRemote(functionsFolderName, "GetLeaderboards", toServer, {}, filesOnly)
	defineRemote(functionsFolderName, "GetGiftTarget", toServer, { paramDef("userId", "number") }, filesOnly)
	defineRemote(functionsFolderName, "ClaimCommunityReward", toServer, {}, filesOnly)

	local function resolve(root, ...)
		local current = root
		for _, childName in ipairs({ ... }) do
			if current == nil then
				return nil
			end
			current = current:FindFirstChild(childName)
		end
		return current
	end

	local function fire(remote, ...)
		local arguments = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(arguments, 1, arguments.n))
				return true
			elseif remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			return nil
		end)
	end

	local function getCharacter()
		local character = localPlayer.Character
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

	local function notifyOnce(key, content)
		if notified[key] then
			return
		end
		notified[key] = true
		Gui:Notify({ Title = "Sword Cat", Content = content, Duration = 4 })
	end

	local function formatWithSeparators(number)
		if number ~= number or number == math.huge or number == -math.huge then
			return tostring(number)
		end
		local text
		if number == math.floor(number) then
			text = string.format("%.0f", number)
		else
			text = string.format("%.2f", number)
		end
		local sign, whole, fraction = string.match(text, "^(-?)(%d+)(.*)$")
		local reversed = string.reverse(whole)
		reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
		whole = string.gsub(string.reverse(reversed), "^,", "")
		return sign .. whole .. fraction
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration do
				pcall(fn)
				local interval = intervalFn()
				task.wait(math.max(interval, 0.05) + math.random() * 0.03)
			end
		end)
	end

	local function setAutomationLoop(name, isActive, intervalFn, fn)
		automationLoops[name] = true
		setLoop(name, isActive, intervalFn, fn)
	end

	local function matchesType(value, expected)
		if expected == "Model" then
			return typeof(value) == "Instance" and value:IsA("Model")
		end
		if expected == "table" then
			return type(value) == "table"
		end
		return typeof(value) == expected
	end

	local function validateArguments(schema, arguments)
		local params = schema.params
		if arguments.n > #params then
			return false
		end
		for index, param in ipairs(params) do
			local value = arguments[index]
			if value == nil then
				if not param.optional then
					return false
				end
			else
				if not matchesType(value, param.type) then
					return false
				end
				if param.values and not table.find(param.values, value) then
					return false
				end
			end
		end
		return true
	end

	local function callRemote(name, ...)
		local schema = RemoteSchema[name]
		if not schema or schema.status == "unverified" then
			notifyOnce(name .. "_unverified", "Unverified: needs more data")
			return false
		end
		local remote = resolvedRemotes[name]
		if not remote then
			notifyOnce(name .. "_missing", "Remote missing: " .. name)
			return false
		end
		if not validateArguments(schema, table.pack(...)) then
			return false
		end
		local now = os.clock()
		if now - (state.lastFire[name] or 0) < schema.minInterval then
			return false
		end
		state.lastFire[name] = now
		local ok = fire(remote, ...)
		return ok
	end

	local function minIntervalOf(name)
		return RemoteSchema[name].minInterval
	end

	local function resolveRemotes()
		local eventsFolder = ReplicatedStorage:WaitForChild(eventsFolderName, 5)
		local functionsFolder = ReplicatedStorage:WaitForChild(functionsFolderName, 5)
		local found, missing, missingNames = 0, 0, {}
		for name, schema in pairs(RemoteSchema) do
			local folder = schema.folder == eventsFolderName and eventsFolder or functionsFolder
			local remote = folder and folder:FindFirstChild(name)
			if remote and (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") or remote:IsA("RemoteFunction")) then
				resolvedRemotes[name] = remote
				found = found + 1
			else
				missing = missing + 1
				table.insert(missingNames, name)
			end
		end
		table.sort(missingNames)
		local shown = {}
		for index = 1, math.min(3, #missingNames) do
			table.insert(shown, missingNames[index])
		end
		local content = "Remotes found: " .. found .. ", missing: " .. missing
		if #shown > 0 then
			content = content .. " (" .. table.concat(shown, ", ") .. ")"
		end
		Gui:Notify({ Title = "Sword Cat", Content = content, Duration = 5 })
	end

	local function getPlayerData()
		if atomsModule == nil then
			local moduleScript = resolve(ReplicatedStorage, "Common", "atoms")
			if moduleScript and typeof(require) == "function" then
				local ok, loaded = pcall(require, moduleScript)
				if ok and type(loaded) == "table" then
					atomsModule = loaded
				end
			end
		end
		if atomsModule == nil or atomsModule.playerDataAtom == nil then
			return nil
		end
		local ok, data = pcall(atomsModule.playerDataAtom)
		if ok and type(data) == "table" then
			return data
		end
		return nil
	end

	local function trackTag(tag)
		local list = {}
		tagCache[tag] = list
		for _, instance in ipairs(CollectionService:GetTagged(tag)) do
			list[instance] = true
		end
		table.insert(connections.general, CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
			list[instance] = true
		end))
		table.insert(connections.general, CollectionService:GetInstanceRemovedSignal(tag):Connect(function(instance)
			list[instance] = nil
		end))
	end

	local function bindMonsterFolder()
		local folder = Workspace:FindFirstChild(GameData.Workspace.MonstersFolder)
		if folder == state.monsterFolder then
			return folder
		end
		for _, connection in ipairs(connections.monsters) do
			connection:Disconnect()
		end
		table.clear(connections.monsters)
		table.clear(monsterSet)
		state.monsterFolder = folder
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				monsterSet[child] = true
			end
			table.insert(connections.monsters, folder.ChildAdded:Connect(function(child)
				monsterSet[child] = true
			end))
			table.insert(connections.monsters, folder.ChildRemoved:Connect(function(child)
				monsterSet[child] = nil
			end))
		end
		return folder
	end

	local function pivotPosition(instance)
		if typeof(instance) ~= "Instance" or not instance:IsA("PVInstance") then
			return nil
		end
		local ok, pivot = pcall(function()
			return instance:GetPivot()
		end)
		if ok then
			return pivot.Position
		end
		return nil
	end

	local function isMonsterAlive(monster)
		local humanoid = monster:FindFirstChildOfClass("Humanoid")
		if humanoid then
			return humanoid.Health > 0
		end
		return monster.Parent ~= nil
	end

	local function findNearestMonster(origin, radius)
		if not bindMonsterFolder() then
			return nil
		end
		local best, bestPosition = nil, nil
		local bestDistance = radius
		for monster in pairs(monsterSet) do
			if monster:IsA("Model") and isMonsterAlive(monster) then
				local position = pivotPosition(monster)
				if position then
					local distance = (position - origin).Magnitude
					if distance <= bestDistance then
						best, bestPosition, bestDistance = monster, position, distance
					end
				end
			end
		end
		return best, bestPosition
	end

	local function flatDirection(fromPosition, toPosition)
		local difference = Vector3.new(toPosition.X - fromPosition.X, 0, toPosition.Z - fromPosition.Z)
		if difference.Magnitude < 0.01 then
			return nil
		end
		return difference.Unit
	end

	local function cancelTween()
		if activeTween then
			activeTween:Cancel()
			activeTween = nil
		end
	end

	local function tweenTo(rootPart, targetCFrame)
		cancelTween()
		local distance = (rootPart.Position - targetCFrame.Position).Magnitude
		local duration = math.max(0.15, distance / tuning.tweenSpeed)
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
		activeTween = tween
		tween:Play()
		tween.Completed:Wait()
		if activeTween == tween then
			activeTween = nil
		end
		rootPart.AssemblyLinearVelocity = Vector3.zero
	end

	local function acquireMover(owner)
		if state.moverOwner == owner then
			return true
		end
		if state.moverOwner ~= nil then
			return false
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		state.moverOwner = owner
		state.homeCFrame = rootPart.CFrame
		return true
	end

	local function takeMover(owner)
		if state.moverOwner ~= nil and state.moverOwner ~= owner then
			cancelTween()
			state.moverOwner = owner
			return
		end
		acquireMover(owner)
	end

	local function releaseMover(owner)
		if state.moverOwner ~= owner then
			return
		end
		cancelTween()
		state.moverOwner = nil
		local home = state.homeCFrame
		state.homeCFrame = nil
		local _, _, rootPart = getCharacter()
		if home and rootPart and not state.transientLock then
			rootPart.CFrame = home
		end
	end

	local function withTransientTeleport(destination, action)
		if state.transientLock then
			return false
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		state.transientLock = true
		local origin = rootPart.CFrame
		local result = false
		pcall(function()
			rootPart.CFrame = destination
			task.wait(tuning.transientSettle)
			result = action() == true
		end)
		local _, _, currentRoot = getCharacter()
		if currentRoot then
			currentRoot.CFrame = origin
		end
		state.transientLock = false
		return result
	end

	local function findTagged(tag, predicate)
		for instance in pairs(tagCache[tag] or {}) do
			if instance.Parent and (predicate == nil or predicate(instance)) then
				return instance
			end
		end
		return nil
	end

	local function findStation(index)
		return findTagged(GameData.TrainingStations.Tag, function(instance)
			return GameData.TrainingStations.indexFromName(instance.Name) == index
		end)
	end

	local function findEggDisplay(eggId)
		return findTagged(GameData.Eggs.DisplayTag, function(instance)
			return instance:GetAttribute(GameData.Eggs.IdAttribute) == eggId
		end)
	end

	local function chooseStation(data)
		if state.selectedStation ~= "Best Unlocked" then
			local index = tonumber(string.match(state.selectedStation, "^(%d+)"))
			local definition = index and GameData.TrainingStations.List[index]
			if definition and GameData.TrainingStations.isUnlocked(definition, data) then
				local instance = findStation(index)
				if instance then
					return index, instance
				end
			end
			return nil
		end
		local bestIndex, bestInstance, bestMultiplier = nil, nil, -1
		for index, definition in ipairs(GameData.TrainingStations.List) do
			if GameData.TrainingStations.isUnlocked(definition, data) and definition.damageMultiplier > bestMultiplier then
				local instance = findStation(index)
				if instance then
					bestIndex, bestInstance, bestMultiplier = index, instance, definition.damageMultiplier
				end
			end
		end
		return bestIndex, bestInstance
	end

	local function trainTick(owner)
		local data = getPlayerData()
		if not data or state.transientLock then
			return
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			state.trainFired = false
			state.trainFiredAt = 0
			return
		end
		local index, station = chooseStation(data)
		if not index then
			notifyOnce("noStation", "No unlocked training station found")
			return
		end
		local hitBox = GameData.TrainingStations.findHitBox(station)
		if not hitBox or not acquireMover(owner) then
			return
		end
		local isNear = (rootPart.Position - hitBox.Position).Magnitude <= tuning.stationReach
		if index ~= state.trainStation or not isNear then
			rootPart.CFrame = CFrame.new(hitBox.Position + tuning.stationStandOffset)
			state.trainStation = index
			state.trainFired = false
			return
		end
		local now = os.clock()
		local confirmed = state.lastAutoTrained > state.trainFiredAt
		local needsFire = not state.trainFired
		if state.trainFired and not confirmed and now - state.trainFiredAt > tuning.trainResync then
			needsFire = true
		end
		if state.trainFired and confirmed and now - state.lastAutoTrained > tuning.trainIdle then
			needsFire = true
		end
		if needsFire and callRemote("Train") then
			state.trainFired = true
			state.trainFiredAt = now
		end
	end

	local function resetTraining()
		state.trainStation = 0
		state.trainFired = false
		state.trainFiredAt = 0
	end

	local function rebirthReady(data)
		local requiredLevel = GameData.Rebirth.requiredLevel(data.rebirths)
		return requiredLevel ~= nil and GameData.Power.levelFromPower(data.power) >= requiredLevel
	end

	local function performRebirth()
		callRemote("ReportWindow", "Rebirth")
		task.wait(0.2)
		local ok = callRemote("RequestRebirth")
		task.wait(0.2)
		callRemote("ReportWindow", GameData.Inferred.ReportWindowClose)
		return ok
	end

	local function eggAffordable(data, eggId, count)
		local definition = GameData.Eggs.Defs[eggId]
		if not definition or definition.currency ~= "wins" then
			return false
		end
		if not GameData.Worlds.isUnlocked(GameData.Eggs.worldOf(eggId), data) then
			return false
		end
		return data.wins >= definition.price * count
	end

	local function performHatch(data, eggId, count)
		if not eggAffordable(data, eggId, count) then
			return false
		end
		local display = findEggDisplay(eggId)
		local position = display and pivotPosition(display)
		if not position then
			notifyOnce("noEgg_" .. eggId, "Egg display not found: " .. eggId)
			return false
		end
		local destination = CFrame.new(position + Vector3.new(0, 3, GameData.Eggs.PedestalHalf + GameData.Eggs.WindowDistance))
		return withTransientTeleport(destination, function()
			callRemote("ReportWindow", "Egg")
			task.wait(0.2)
			local ok = callRemote("RequestHatch", eggId, count)
			task.wait(0.2)
			return ok
		end)
	end

	local function bestAffordableEgg(data)
		local bestId = nil
		for index = #winsEggIds, 1, -1 do
			if eggAffordable(data, winsEggIds[index], state.hatchCount) then
				bestId = winsEggIds[index]
				break
			end
		end
		return bestId
	end

	local function equipPetsTick(data)
		local count = #data.pets
		if count > 0 and count ~= state.lastPetCount then
			if callRemote("EquipBestPets") then
				state.lastPetCount = count
			end
		end
	end

	local function claimDaily(data)
		local today = GameData.PlaytimeRewards.dayNumber(os.time())
		if GameData.DailyRewards.canClaim(data.dailyRewards, today) then
			callRemote("ReportWindow", GameData.DailyRewards.Window)
			task.wait(0.2)
			callRemote("ClaimDailyReward")
		end
	end

	local function claimPlaytime(data)
		local today = GameData.PlaytimeRewards.dayNumber(os.time())
		if data.playtime.day ~= today then
			return
		end
		for _, tier in ipairs(GameData.PlaytimeRewards.Tiers) do
			if GameData.PlaytimeRewards.isGiftReady(data.playtime, tier) then
				callRemote("ReportWindow", "Rewards")
				task.wait(0.2)
				callRemote("ClaimPlaytimeGift", tier.id)
				task.wait(0.2)
			end
		end
	end

	local function claimQuests(data)
		for _, definition in ipairs(GameData.Quests.Defs) do
			if GameData.Quests.isClaimable(data.quests, definition, os.time()) then
				callRemote("ReportWindow", "Quests")
				task.wait(0.2)
				callRemote("ClaimQuest", definition.id)
				task.wait(0.2)
			end
		end
	end

	local function attackTick(withMove, owner, radius)
		local _, _, rootPart = getCharacter()
		if not rootPart or state.transientLock then
			return
		end
		local monster, position = findNearestMonster(rootPart.Position, radius or state.searchRadius)
		if not monster then
			return
		end
		if withMove and acquireMover(owner or "Farm") then
			if (rootPart.Position - position).Magnitude > tuning.farmDistance + 2 then
				local away = flatDirection(position, rootPart.Position) or Vector3.new(0, 0, 1)
				local standAt = position + away * tuning.farmDistance + Vector3.new(0, tuning.farmHeight, 0)
				rootPart.CFrame = CFrame.lookAt(standAt, Vector3.new(position.X, standAt.Y, position.Z))
			end
		end
		local direction = flatDirection(rootPart.Position, position) or rootPart.CFrame.LookVector
		callRemote("UseAbility", "attack", rootPart.Position, direction, monster)
	end

	local function castTick(kind, cooldown)
		local _, _, rootPart = getCharacter()
		if not rootPart or os.clock() - state.lastCast[kind] < cooldown then
			return
		end
		local monster, position = findNearestMonster(rootPart.Position, state.searchRadius)
		if not monster then
			return
		end
		local direction = flatDirection(rootPart.Position, position) or rootPart.CFrame.LookVector
		if callRemote("UseAbility", kind, rootPart.Position, direction) then
			state.lastCast[kind] = os.clock()
		end
	end

	local function readBooleanAttribute(name)
		local value = localPlayer:GetAttribute(name)
		if type(value) == "boolean" then
			return value
		end
		local character = localPlayer.Character
		value = character and character:GetAttribute(name)
		if type(value) == "boolean" then
			return value
		end
		return nil
	end

	local function opAutoClickerTick()
		local data = getPlayerData()
		if not data then
			return
		end
		if not GameData.GamePasses.owns(data, GameData.GamePasses.Ids.opAutoClicker) then
			notifyOnce("opPass", "OP AutoClicker game pass not owned")
			return
		end
		local current = readBooleanAttribute(GameData.AutoClicker.OpOnAttribute)
		if current == nil then
			notifyOnce("opAttr", "Unverified: needs more data")
			return
		end
		if current == false then
			callRemote("ToggleOpAutoClicker")
		end
	end

	local function applyServerAutoRebirth(desired)
		local data = getPlayerData()
		if not data or not GameData.GamePasses.owns(data, GameData.GamePasses.Ids.autoRebirth) then
			return
		end
		if (data.autoRebirth ~= false) ~= desired then
			callRemote("SetAutoRebirth", desired)
		end
	end

	local function findPad(zone)
		return findTagged(GameData.Zones.WinsPadTag, function(instance)
			return instance:GetAttribute(GameData.Zones.ZoneIdAttribute) == zone and instance:GetAttribute(GameData.Zones.WinsPadKindAttribute) == "free"
		end)
	end

	local function worldStartPosition(world)
		local origin = Workspace:GetAttribute("WorldOrigin" .. world)
		if typeof(origin) ~= "Vector3" then
			origin = GameData.Worlds.Offsets[world]
		end
		return origin + Vector3.new(0, GameData.Worlds.LobbyArrival.Position.Y, GameData.Worlds.LeaveLobbyZ - 4)
	end

	local function padStandPosition(zone)
		local position = pivotPosition(findPad(zone))
		if position then
			return position + Vector3.new(0, 3, 0)
		end
		return nil
	end

	local function stageStartPosition(world, zone)
		if zone == GameData.Worlds.globalZone(world, 1) then
			return worldStartPosition(world)
		end
		return padStandPosition(zone - 1)
	end

	local function resolveWinWorld(data)
		local world = tonumber(state.winWorld) or data.currentWorld
		return math.clamp(world, 1, data.unlockedWorld)
	end

	local function goToBase()
		local _, _, rootPart = getCharacter()
		if rootPart and state.homeCFrame then
			rootPart.CFrame = state.homeCFrame
		end
		state.winPhase = "base"
		state.winBaseSince = os.clock()
	end

	local function enterStage(rootPart, world, zone)
		local startPosition = stageStartPosition(world, zone)
		local padPosition = padStandPosition(zone)
		local target = padPosition or startPosition
		if startPosition and padPosition then
			target = startPosition:Lerp(padPosition, 0.5)
		end
		if not target then
			return false
		end
		rootPart.CFrame = CFrame.new(target)
		local now = os.clock()
		state.winZone = zone
		state.winPhase = "fight"
		state.winEnteredAt = now
		state.winSeenAt = now
		state.winFirstSeenAt = now
		state.winSeen = false
		return true
	end

	local function winTick()
		local data = getPlayerData()
		local _, humanoid, rootPart = getCharacter()
		if not data or not rootPart or state.transientLock then
			return
		end
		if not acquireMover("Win") then
			notifyOnce("winBusy", "Another movement automation is active")
			return
		end
		local world = resolveWinWorld(data)
		local firstZone = GameData.Worlds.globalZone(world, math.clamp(state.startStage, 1, GameData.Worlds.StagesPerWorld))
		local lastZone = GameData.Worlds.globalZone(world, GameData.Worlds.StagesPerWorld)
		local now = os.clock()
		if state.winPhase == "base" then
			if humanoid.Health < state.resumeHealth and now - state.winBaseSince < tuning.winHealWait then
				return
			end
			if not enterStage(rootPart, world, firstZone) then
				notifyOnce("winNoStart", "Stage position not found")
			end
			return
		end
		if state.winPhase == "pad" then
			local padPosition = padStandPosition(state.winZone)
			if padPosition then
				tweenTo(rootPart, CFrame.new(padPosition))
			end
			task.wait(tuning.winPadSettle)
			goToBase()
			return
		end
		if humanoid.Health < state.retreatHealth then
			state.winPhase = "pad"
			return
		end
		local monster = findNearestMonster(rootPart.Position, tuning.winRadius)
		if monster then
			if not state.winSeen then
				state.winSeen = true
				state.winFirstSeenAt = now
			end
			state.winSeenAt = now
			attackTick(true, "Win", tuning.winRadius)
			castTick("special", GameData.Combat.SpecialCooldown)
			castTick("ultimate", GameData.Combat.UltimateCooldown)
			return
		end
		local cleared = (state.winSeen and now - state.winSeenAt > tuning.winClearGrace) or (not state.winSeen and now - state.winEnteredAt > tuning.winEmptyTimeout) or now - state.winEnteredAt > tuning.winStageTimeout
		if not cleared then
			return
		end
		local slowClear = state.winSeen and state.winSeenAt - state.winFirstSeenAt > state.padReturnSeconds
		if slowClear or state.winZone >= lastZone then
			state.winPhase = "pad"
			return
		end
		if not enterStage(rootPart, world, state.winZone + 1) then
			state.winPhase = "pad"
		end
	end

	local function nextAuraToBuy(data)
		local best = nil
		for _, definition in ipairs(GameData.Auras) do
			if definition.withdrawn ~= true and (definition.price or 0) > 0 and table.find(data.ownedAuras, definition.id) == nil and (best == nil or definition.price < best.price) then
				best = definition
			end
		end
		return best
	end

	local function auraTick(data)
		local pending = state.pendingAura
		if pending ~= "" then
			if table.find(data.ownedAuras, pending) then
				if data.equippedAura == pending or callRemote("ToggleAuraEquipped", pending) then
					state.pendingAura = ""
				end
			elseif os.clock() - state.lastAuraBuy > tuning.auraConfirmTimeout then
				state.pendingAura = ""
			end
			return false
		end
		local definition = nextAuraToBuy(data)
		if not definition or data.wins < definition.price or os.clock() - state.lastAuraBuy < state.auraDelay then
			return false
		end
		if callRemote("BuyAura", definition.id) then
			state.lastAuraBuy = os.clock()
			state.pendingAura = definition.id
			return true
		end
		return false
	end

	local progressActions = {}

	progressActions.Claim = function(data)
		local now = os.clock()
		if now - state.lastClaim >= state.claimDelay then
			state.lastClaim = now
			claimDaily(data)
			claimPlaytime(data)
			claimQuests(data)
		end
		return false
	end

	progressActions.EquipPets = function(data)
		if not state.active.AutoPets then
			equipPetsTick(data)
		end
		return false
	end

	progressActions.Aura = function(data)
		if state.active.AutoAura then
			return false
		end
		return auraTick(data)
	end

	progressActions.Hatch = function(data)
		if state.active.AutoHatch then
			return false
		end
		local eggId = bestAffordableEgg(data)
		if eggId then
			return performHatch(data, eggId, state.hatchCount)
		end
		return false
	end

	progressActions.Rebirth = function(data)
		if state.active.AutoRebirth or not rebirthReady(data) then
			return false
		end
		return performRebirth()
	end

	progressActions.Train = function()
		if not state.active.AutoTrain then
			trainTick("Train")
		end
		return false
	end

	local function progressTick()
		local data = getPlayerData()
		if not data then
			notifyOnce("noState", "Unverified: needs more data")
			return
		end
		for _, actionName in ipairs(GameData.Flow.ProgressChain) do
			local action = progressActions[actionName]
			if action and action(data) then
				break
			end
		end
	end

	local function formatStatValue(value)
		local valueType = typeof(value)
		if valueType == "number" then
			return formatWithSeparators(value)
		end
		if valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return valueType
	end

	local function sortLines(lines)
		table.sort(lines, function(left, right)
			local leftKey, rightKey = string.lower(left.name), string.lower(right.name)
			if leftKey == rightKey then
				return left.name < right.name
			end
			return leftKey < rightKey
		end)
	end

	local function joinLines(lines)
		if #lines == 0 then
			return "No data"
		end
		sortLines(lines)
		local texts = {}
		for _, line in ipairs(lines) do
			table.insert(texts, line.name .. ": " .. line.value)
		end
		return table.concat(texts, "\n")
	end

	local function buildLeaderstatsText()
		local folder = localPlayer:FindFirstChild("leaderstats")
		if not folder then
			return "No data"
		end
		local lines = {}
		for _, child in ipairs(folder:GetChildren()) do
			local text = child.ClassName
			if child:IsA("ValueBase") then
				local ok, value = pcall(function()
					return child.Value
				end)
				if ok then
					text = formatStatValue(value)
				end
			end
			table.insert(lines, { name = child.Name, value = text })
		end
		return joinLines(lines)
	end

	local function buildAttributesText()
		local lines = {}
		for name, value in pairs(localPlayer:GetAttributes()) do
			table.insert(lines, { name = name, value = formatStatValue(value) })
		end
		return joinLines(lines)
	end

	local function markStatsDirty()
		state.statsDirty = true
	end

	local function hookStat(child)
		if child:IsA("ValueBase") then
			table.insert(connections.stats, child.Changed:Connect(markStatsDirty))
		end
	end

	local function bindLeaderstats(folder)
		if folder == state.trackedFolder then
			return
		end
		for _, connection in ipairs(connections.stats) do
			connection:Disconnect()
		end
		table.clear(connections.stats)
		state.trackedFolder = folder
		table.insert(connections.stats, folder.ChildAdded:Connect(function(child)
			hookStat(child)
			markStatsDirty()
		end))
		table.insert(connections.stats, folder.ChildRemoved:Connect(markStatsDirty))
		for _, child in ipairs(folder:GetChildren()) do
			hookStat(child)
		end
		markStatsDirty()
	end

	local function buildNextGoalText()
		local data = getPlayerData()
		if not data then
			return "No data"
		end
		local lines = {}
		local requiredLevel = GameData.Rebirth.requiredLevel(data.rebirths)
		if requiredLevel then
			local currentLevel = GameData.Power.levelFromPower(data.power)
			local remaining = math.max(0, GameData.Power.powerForLevel(requiredLevel) - data.power)
			table.insert(lines, "Rebirth " .. formatWithSeparators(data.rebirths + 1) .. ": level " .. formatWithSeparators(currentLevel) .. " of " .. formatWithSeparators(requiredLevel) .. ", power remaining " .. formatWithSeparators(remaining))
		end
		local nextIndex, nextDefinition = nil, nil
		for index, definition in ipairs(GameData.TrainingStations.List) do
			if definition.paid ~= true and definition.requiredRebirths > data.rebirths and (nextDefinition == nil or definition.requiredRebirths < nextDefinition.requiredRebirths) then
				nextIndex, nextDefinition = index, definition
			end
		end
		if nextDefinition then
			table.insert(lines, "Station " .. nextIndex .. " (" .. nextDefinition.theme .. "): rebirths " .. formatWithSeparators(data.rebirths) .. " of " .. formatWithSeparators(nextDefinition.requiredRebirths) .. ", remaining " .. formatWithSeparators(nextDefinition.requiredRebirths - data.rebirths))
		end
		for _, world in ipairs(GameData.Worlds.Ids) do
			if world > data.unlockedWorld then
				local needed = GameData.Worlds.UnlockZone[world]
				table.insert(lines, "World " .. world .. ": best pad zone " .. formatWithSeparators(data.bestPadZone) .. " of " .. formatWithSeparators(needed) .. ", remaining " .. formatWithSeparators(math.max(0, needed - data.bestPadZone)))
				break
			end
		end
		local eggDefinition = GameData.Eggs.Defs[state.selectedEgg]
		if eggDefinition and eggDefinition.currency == "wins" then
			local cost = eggDefinition.price * state.hatchCount
			table.insert(lines, eggDefinition.name .. " x" .. state.hatchCount .. ": wins " .. formatWithSeparators(data.wins) .. " of " .. formatWithSeparators(cost) .. ", remaining " .. formatWithSeparators(math.max(0, cost - data.wins)))
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function stopAllAutomation()
		for _, toggle in pairs(toggleObjects) do
			toggle.Set(false)
		end
		for name in pairs(automationLoops) do
			generation[name] = (generation[name] or 0) + 1
		end
	end

	local function setAntiAfk(enabled)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if not enabled then
			return
		end
		local ok, virtualUser = pcall(function()
			return game:GetService("VirtualUser")
		end)
		if not ok or typeof(virtualUser) ~= "Instance" then
			notifyOnce("noVirtualUser", "VirtualUser is not available")
			return
		end
		idleConn = localPlayer.Idled:Connect(function()
			pcall(function()
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new(0, 0))
			end)
		end)
	end

	local function unload()
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for _, group in pairs(connections) do
			for _, connection in ipairs(group) do
				pcall(function()
					connection:Disconnect()
				end)
			end
			table.clear(group)
		end
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		cancelTween()
		state.moverOwner = nil
		state.homeCFrame = nil
		state.transientLock = false
	end

	local debounceTimes = {}
	local function debounced(key, callback)
		return function()
			local now = os.clock()
			if now - (debounceTimes[key] or 0) < 1 then
				return
			end
			debounceTimes[key] = now
			task.spawn(callback)
		end
	end

	local function teleportTo(instance, offset)
		local position = pivotPosition(instance)
		local _, _, rootPart = getCharacter()
		if not position or not rootPart then
			notifyOnce("tp_" .. tostring(instance), "Target or character unavailable")
			return
		end
		rootPart.CFrame = CFrame.new(position + offset)
	end

	resolveRemotes()
	trackTag(GameData.TrainingStations.Tag)
	trackTag(GameData.Eggs.DisplayTag)
	trackTag(GameData.Zones.WinsPadTag)
	trackTag(GameData.Worlds.PortalTag)
	trackTag(GameData.FreeReward.ChestTag)

	local rebirthedRemote = resolvedRemotes.Rebirthed
	if rebirthedRemote then
		table.insert(connections.general, rebirthedRemote.OnClientEvent:Connect(function(total)
			resetTraining()
			Gui:Notify({ Title = "Sword Cat", Content = "Rebirth complete: " .. formatStatValue(total), Duration = 3 })
			markStatsDirty()
		end))
	end

	local autoTrainedRemote = resolvedRemotes.AutoTrained
	if autoTrainedRemote then
		table.insert(connections.general, autoTrainedRemote.OnClientEvent:Connect(function()
			state.lastAutoTrained = os.clock()
		end))
	end

	table.insert(connections.general, localPlayer.AttributeChanged:Connect(markStatsDirty))
	table.insert(connections.general, localPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))
	task.spawn(function()
		local folder = localPlayer:WaitForChild("leaderstats", 10)
		if folder then
			bindLeaderstats(folder)
		end
	end)

	local iconId = 4483362458
	local function registerToggle(name, toggle)
		toggleObjects[name] = toggle
		return toggle
	end

	local function setActive(name, value)
		state.active[name] = value
	end

	local statisticsTab = Window:CreateTab("Statistics", iconId)
	local _, _, _, leaderstatsController = statisticsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
	local _, _, _, attributesController = statisticsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })

	local farmTab = Window:CreateTab("Auto Farm", iconId)
	farmTab:CreateSection({ Name = "Combat", Description = "Targets come from Workspace.Monsters" })
	registerToggle("AutoAttack", farmTab:CreateToggle({
		Name = "Auto Attack",
		Description = "Fires UseAbility attack at the nearest monster inside the search radius",
		Flag = "swc_AutoAttack",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoAttack", value)
			setAutomationLoop("AutoAttack", value, function()
				return math.max(state.attackDelay, minIntervalOf("UseAbility"), GameData.Combat.Attack.Cooldown)
			end, function()
				attackTick(state.moveToTarget, "Farm")
			end)
			if not value then
				releaseMover("Farm")
			end
		end,
	}))
	registerToggle("AutoSpecial", farmTab:CreateToggle({
		Name = "Auto Special",
		Description = "Casts the special ability when its 5 second cooldown is ready and a monster is in range",
		Flag = "swc_AutoSpecial",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoSpecial", value)
			setAutomationLoop("AutoSpecial", value, function()
				return math.max(0.25, minIntervalOf("UseAbility"))
			end, function()
				castTick("special", GameData.Combat.SpecialCooldown)
			end)
		end,
	}))
	registerToggle("AutoUltimate", farmTab:CreateToggle({
		Name = "Auto Ultimate",
		Description = "Casts the ultimate ability when its 8 second cooldown is ready and a monster is in range",
		Flag = "swc_AutoUltimate",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoUltimate", value)
			setAutomationLoop("AutoUltimate", value, function()
				return math.max(0.25, minIntervalOf("UseAbility"))
			end, function()
				castTick("ultimate", GameData.Combat.UltimateCooldown)
			end)
		end,
	}))
	farmTab:CreateToggle({
		Name = "Move To Target",
		Description = "Auto Attack teleports beside the target and returns you home when stopped",
		Flag = "swc_MoveToTarget",
		CurrentValue = false,
		Callback = function(value)
			state.moveToTarget = value
		end,
	})
	farmTab:CreateSlider({
		Name = "Search Radius",
		Description = "Maximum distance to look for monsters",
		Range = { 10, 300 },
		Increment = 5,
		CurrentValue = 80,
		Suffix = " studs",
		Flag = "swc_SearchRadius",
		Callback = function(value)
			state.searchRadius = value
		end,
	})
	farmTab:CreateSlider({
		Name = "Attack Delay",
		Description = "Seconds between attacks; never below the 0.5 second cat attack cooldown",
		Range = { 0.5, 3 },
		Increment = 0.05,
		CurrentValue = 0.5,
		Suffix = "s",
		Flag = "swc_AttackDelay",
		Callback = function(value)
			state.attackDelay = value
		end,
	})

	farmTab:CreateSection({ Name = "Auto Win", Description = "Clears stages in order and retreats to the win pad when health is low" })
	registerToggle("AutoWin", farmTab:CreateToggle({
		Name = "Auto Win",
		Description = "Teleports to the middle of each stage and kills monsters, moves to the next stage when clear; if a stage takes longer than Pad Return Time it steps on that stage win pad to return, then repeats",
		Flag = "swc_AutoWin",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoWin", value)
			state.winPhase = "base"
			state.winBaseSince = 0
			if value then
				takeMover("Win")
			end
			setAutomationLoop("AutoWin", value, function()
				return math.max(0.2, minIntervalOf("UseAbility"))
			end, winTick)
			if not value then
				releaseMover("Win")
			end
		end,
	}))
	farmTab:CreateDropdown({
		Name = "Win World",
		Description = "World whose stages are cleared; limited to your unlocked world",
		Options = { "Current World", "1", "2", "3" },
		CurrentOption = "Current World",
		Flag = "swc_WinWorld",
		Callback = function(option)
			state.winWorld = option
		end,
	})
	farmTab:CreateSlider({
		Name = "Retreat Health",
		Description = "Tween to the stage win pad and return to base when health drops below this value",
		Range = { 10, 1000 },
		Increment = 10,
		CurrentValue = 100,
		Flag = "swc_RetreatHealth",
		Callback = function(value)
			state.retreatHealth = value
		end,
	})
	farmTab:CreateSlider({
		Name = "Pad Return Time",
		Description = "If killing a stage's monsters takes longer than this, step on that stage win pad after clearing it",
		Range = { 1, 30 },
		Increment = 1,
		CurrentValue = 3,
		Suffix = "s",
		Flag = "swc_PadReturnTime",
		Callback = function(value)
			state.padReturnSeconds = value
		end,
	})
	farmTab:CreateSlider({
		Name = "Resume Health",
		Description = "After returning to base, wait until health reaches this value before the next run",
		Range = { 10, 1000 },
		Increment = 10,
		CurrentValue = 100,
		Flag = "swc_ResumeHealth",
		Callback = function(value)
			state.resumeHealth = value
		end,
	})
	farmTab:CreateSlider({
		Name = "Start Stage",
		Description = "Stage number inside the world where each run begins",
		Range = { 1, 18 },
		Increment = 1,
		CurrentValue = 1,
		Flag = "swc_StartStage",
		Callback = function(value)
			state.startStage = value
		end,
	})

	local stationOptions = { "Best Unlocked" }
	for index, definition in ipairs(GameData.TrainingStations.List) do
		table.insert(stationOptions, index .. " " .. definition.theme)
	end
	local eggOptions = {}
	for _, eggId in ipairs(winsEggIds) do
		table.insert(eggOptions, eggId)
	end
	local auraOptions = {}
	for _, definition in ipairs(GameData.Auras) do
		if definition.withdrawn ~= true then
			table.insert(auraOptions, definition.id)
		end
	end

	local trainingTab = Window:CreateTab("Training", iconId)
	trainingTab:CreateSection({ Name = "Training", Description = "Train fires only while standing at a station" })
	trainingTab:CreateDropdown({
		Name = "Station",
		Description = "Station used by Auto Train; Best Unlocked picks the highest damage multiplier you can use",
		Options = stationOptions,
		CurrentOption = "Best Unlocked",
		Flag = "swc_Station",
		Callback = function(option)
			state.selectedStation = option
		end,
	})
	registerToggle("AutoTrain", trainingTab:CreateToggle({
		Name = "Auto Train",
		Description = "Teleports to the best unlocked station, fires Train once per arrival and again after a rebirth",
		Flag = "swc_AutoTrain",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoTrain", value)
			resetTraining()
			if value then
				takeMover("Train")
			end
			setAutomationLoop("AutoTrain", value, function()
				return math.max(state.trainDelay, minIntervalOf("Train"))
			end, function()
				trainTick("Train")
			end)
			if not value then
				releaseMover("Train")
			end
		end,
	}))
	trainingTab:CreateSlider({
		Name = "Train Delay",
		Description = "Seconds between Train calls; the game allows 10 clicks per second at most",
		Range = { 0.1, 1 },
		Increment = 0.05,
		CurrentValue = 0.1,
		Suffix = "s",
		Flag = "swc_TrainDelay",
		Callback = function(value)
			state.trainDelay = value
		end,
	})
	registerToggle("OpAutoClicker", trainingTab:CreateToggle({
		Name = "OP Auto Clicker",
		Description = "Keeps the OP auto clicker on; requires the OP AutoClicker game pass",
		Flag = "swc_OpAutoClicker",
		CurrentValue = false,
		Callback = function(value)
			setActive("OpAutoClicker", value)
			setAutomationLoop("OpAutoClicker", value, function()
				return math.max(2, minIntervalOf("ToggleOpAutoClicker"))
			end, opAutoClickerTick)
		end,
	}))

	local rebirthTab = Window:CreateTab("Rebirth and Progress", iconId)
	rebirthTab:CreateSection({ Name = "Rebirth", Description = "Requirement comes from the game's rebirth formula" })
	local _, _, _, nextGoalController = rebirthTab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
	registerToggle("AutoRebirth", rebirthTab:CreateToggle({
		Name = "Auto Rebirth",
		Description = "Rebirths when your level reaches the required level",
		Flag = "swc_AutoRebirth",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoRebirth", value)
			setAutomationLoop("AutoRebirth", value, function()
				return math.max(1, state.progressDelay)
			end, function()
				local data = getPlayerData()
				if data and rebirthReady(data) then
					performRebirth()
				end
			end)
		end,
	}))
	registerToggle("ServerAutoRebirth", rebirthTab:CreateToggle({
		Name = "Server Auto Rebirth",
		Description = "Keeps the server side auto rebirth on; requires the Auto Rebirth game pass",
		Flag = "swc_ServerAutoRebirth",
		CurrentValue = false,
		Callback = function(value)
			setActive("ServerAutoRebirth", value)
			setAutomationLoop("ServerAutoRebirth", value, function()
				return 3
			end, function()
				applyServerAutoRebirth(true)
			end)
			if not value then
				task.spawn(function()
					applyServerAutoRebirth(false)
				end)
			end
		end,
	}))
	rebirthTab:CreateButton({
		Name = "Rebirth Now",
		Description = "Rebirth immediately if the level requirement is met; this resets your power",
		Interact = "Rebirth",
		Callback = debounced("rebirthNow", function()
			local data = getPlayerData()
			if not data then
				notifyOnce("noStateManual", "Unverified: needs more data")
				return
			end
			if not rebirthReady(data) then
				Gui:Notify({ Title = "Sword Cat", Content = "Rebirth requirement not met", Duration = 3 })
				return
			end
			Gui:ConfirmationAction({
				Title = "Rebirth",
				Message = "Rebirth now? Your power resets.",
				ConfirmText = "Rebirth",
				CancelText = "Cancel",
				OnConfirm = function()
					task.spawn(performRebirth)
				end,
				OnCancel = function() end,
			})
		end),
	})
	rebirthTab:CreateSection({ Name = "Progress", Description = "Claim, equip pets, hatch, rebirth, train" })
	registerToggle("AutoProgress", rebirthTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Follows the progress chain; at most one hatch or rebirth per tick",
		Flag = "swc_AutoProgress",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoProgress", value)
			resetTraining()
			if value then
				takeMover("Train")
			end
			setAutomationLoop("AutoProgress", value, function()
				return math.max(state.progressDelay, minIntervalOf("Train"))
			end, progressTick)
			if not value then
				releaseMover("Train")
			end
		end,
	}))
	rebirthTab:CreateSlider({
		Name = "Progress Delay",
		Description = "Seconds between Auto Progress and Auto Rebirth ticks",
		Range = { 0.1, 2 },
		Increment = 0.05,
		CurrentValue = 0.2,
		Suffix = "s",
		Flag = "swc_ProgressDelay",
		Callback = function(value)
			state.progressDelay = value
		end,
	})

	local shopTab = Window:CreateTab("Shop and Eggs", iconId)
	shopTab:CreateSection({ Name = "Eggs", Description = "Wins eggs only; world must be unlocked" })
	shopTab:CreateDropdown({
		Name = "Egg",
		Description = "Egg used by Auto Hatch and Hatch Once",
		Options = eggOptions,
		CurrentOption = "Basic",
		Flag = "swc_Egg",
		Callback = function(option)
			state.selectedEgg = option
		end,
	})
	shopTab:CreateDropdown({
		Name = "Hatch Count",
		Description = "Eggs per hatch; the game lists product sizes 1 and 3",
		Options = { "1", "3" },
		CurrentOption = "1",
		Flag = "swc_HatchCount",
		Callback = function(option)
			state.hatchCount = tonumber(option) or 1
		end,
	})
	registerToggle("AutoHatch", shopTab:CreateToggle({
		Name = "Auto Hatch",
		Description = "Teleports to the egg, hatches when you can afford it, then returns",
		Flag = "swc_AutoHatch",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoHatch", value)
			setAutomationLoop("AutoHatch", value, function()
				return math.max(state.hatchDelay, minIntervalOf("RequestHatch"))
			end, function()
				local data = getPlayerData()
				if data then
					performHatch(data, state.selectedEgg, state.hatchCount)
				end
			end)
		end,
	}))
	shopTab:CreateSlider({
		Name = "Hatch Delay",
		Description = "Seconds between hatch attempts",
		Range = { 1, 10 },
		Increment = 0.5,
		CurrentValue = 1,
		Suffix = "s",
		Flag = "swc_HatchDelay",
		Callback = function(value)
			state.hatchDelay = value
		end,
	})
	shopTab:CreateButton({
		Name = "Hatch Once",
		Description = "Hatch the selected egg once if affordable",
		Interact = "Hatch",
		Callback = debounced("hatchOnce", function()
			local data = getPlayerData()
			if data and not performHatch(data, state.selectedEgg, state.hatchCount) then
				Gui:Notify({ Title = "Sword Cat", Content = "Hatch not possible right now", Duration = 3 })
			end
		end),
	})
	shopTab:CreateSection({ Name = "Pets", Description = "Equip the best pets" })
	registerToggle("AutoPets", shopTab:CreateToggle({
		Name = "Auto Equip Best Pets",
		Description = "Fires EquipBestPets whenever your pet count changes",
		Flag = "swc_AutoPets",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoPets", value)
			state.lastPetCount = -1
			setAutomationLoop("AutoPets", value, function()
				return math.max(2, minIntervalOf("EquipBestPets"))
			end, function()
				local data = getPlayerData()
				if data then
					equipPetsTick(data)
				end
			end)
		end,
	}))
	shopTab:CreateButton({
		Name = "Equip Best Pets",
		Description = "Equip your best pets now",
		Interact = "Equip",
		Callback = debounced("equipBest", function()
			callRemote("EquipBestPets")
		end),
	})
	shopTab:CreateSection({ Name = "Auras", Description = "Equip an aura you already own" })
	shopTab:CreateDropdown({
		Name = "Aura",
		Description = "Aura used by Equip Selected Aura",
		Options = auraOptions,
		CurrentOption = "blaze",
		Flag = "swc_Aura",
		Callback = function(option)
			state.selectedAura = option
		end,
	})
	registerToggle("AutoAura", shopTab:CreateToggle({
		Name = "Auto Buy Aura",
		Description = "Buys the cheapest unowned aura when wins cover its price, then equips it; the price currency is assumed to be wins",
		Flag = "swc_AutoAura",
		CurrentValue = false,
		Callback = function(value)
			setActive("AutoAura", value)
			setAutomationLoop("AutoAura", value, function()
				return math.max(2, minIntervalOf("BuyAura"))
			end, function()
				local data = getPlayerData()
				if data then
					auraTick(data)
				end
			end)
		end,
	}))
	shopTab:CreateSlider({
		Name = "Aura Buy Interval",
		Description = "Minimum seconds between aura purchase attempts",
		Range = { 5, 120 },
		Increment = 5,
		CurrentValue = 15,
		Suffix = "s",
		Flag = "swc_AuraBuyInterval",
		Callback = function(value)
			state.auraDelay = value
		end,
	})
	shopTab:CreateButton({
		Name = "Equip Selected Aura",
		Description = "Equips the selected aura if you own it and it is not equipped",
		Interact = "Equip",
		Callback = debounced("equipAura", function()
			local data = getPlayerData()
			if data and table.find(data.ownedAuras, state.selectedAura) and data.equippedAura ~= state.selectedAura then
				callRemote("ToggleAuraEquipped", state.selectedAura)
			else
				Gui:Notify({ Title = "Sword Cat", Content = "Aura not owned or already equipped", Duration = 3 })
			end
		end),
	})

	local rewardsTab = Window:CreateTab("Rewards", iconId)
	rewardsTab:CreateSection({ Name = "Claims", Description = "Daily reward, playtime gifts and quests" })
	local function claimToggle(name, label, description, claimFn)
		registerToggle(name, rewardsTab:CreateToggle({
			Name = label,
			Description = description,
			Flag = "swc_" .. name,
			CurrentValue = false,
			Callback = function(value)
				setActive(name, value)
				setAutomationLoop(name, value, function()
					return state.claimDelay
				end, function()
					local data = getPlayerData()
					if data then
						claimFn(data)
					end
				end)
			end,
		}))
	end
	claimToggle("AutoDaily", "Auto Daily Reward", "Claims the daily reward when it is available", claimDaily)
	claimToggle("AutoPlaytime", "Auto Playtime Gifts", "Claims playtime gifts when their timer is complete", claimPlaytime)
	claimToggle("AutoQuests", "Auto Claim Quests", "Claims completed daily and weekly quests", claimQuests)
	rewardsTab:CreateSlider({
		Name = "Claim Delay",
		Description = "Seconds between claim checks",
		Range = { 5, 60 },
		Increment = 1,
		CurrentValue = 10,
		Suffix = "s",
		Flag = "swc_ClaimDelay",
		Callback = function(value)
			state.claimDelay = value
		end,
	})

	local teleportTab = Window:CreateTab("Teleport", iconId)
	teleportTab:CreateSection({ Name = "Locations", Description = "Positions are read from tagged objects at runtime" })
	teleportTab:CreateDropdown({
		Name = "Station Target",
		Description = "Training station used by Teleport To Station",
		Options = stationOptions,
		CurrentOption = "Best Unlocked",
		Flag = "swc_TeleportStation",
		Callback = function(option)
			state.selectedStation = option
		end,
	})
	teleportTab:CreateButton({
		Name = "Teleport To Station",
		Description = "Moves you next to the selected training station",
		Interact = "Teleport",
		Callback = debounced("tpStation", function()
			local data = getPlayerData()
			if not data then
				return
			end
			local _, station = chooseStation(data)
			local hitBox = station and GameData.TrainingStations.findHitBox(station)
			if hitBox then
				teleportTo(hitBox, tuning.stationStandOffset)
			end
		end),
	})
	teleportTab:CreateButton({
		Name = "Teleport To Egg",
		Description = "Moves you next to the egg selected in Shop and Eggs",
		Interact = "Teleport",
		Callback = debounced("tpEgg", function()
			local display = findEggDisplay(state.selectedEgg)
			if display then
				teleportTo(display, Vector3.new(0, 3, GameData.Eggs.PedestalHalf + GameData.Eggs.WindowDistance))
			end
		end),
	})
	teleportTab:CreateSlider({
		Name = "Wins Pad Zone",
		Description = "Zone number for Teleport To Wins Pad",
		Range = { 1, #GameData.Zones.PadWins },
		Increment = 1,
		CurrentValue = 1,
		Flag = "swc_WinsPadZone",
		Callback = function(value)
			state.selectedZone = value
		end,
	})
	teleportTab:CreateButton({
		Name = "Teleport To Wins Pad",
		Description = "Moves you onto the free wins pad of the selected zone",
		Interact = "Teleport",
		Callback = debounced("tpPad", function()
			local pad = findTagged(GameData.Zones.WinsPadTag, function(instance)
				return instance:GetAttribute(GameData.Zones.ZoneIdAttribute) == state.selectedZone and instance:GetAttribute(GameData.Zones.WinsPadKindAttribute) == "free"
			end)
			if pad then
				teleportTo(pad, Vector3.new(0, 3, 0))
			end
		end),
	})
	teleportTab:CreateButton({
		Name = "Teleport To Worlds Portal",
		Description = "Moves you next to the worlds portal",
		Interact = "Teleport",
		Callback = debounced("tpPortal", function()
			local portal = findTagged(GameData.Worlds.PortalTag)
			if portal then
				teleportTo(portal, Vector3.new(0, 3, 0))
			end
		end),
	})
	teleportTab:CreateButton({
		Name = "Teleport To Free Reward Chest",
		Description = "Moves you next to the free reward chest",
		Interact = "Teleport",
		Callback = debounced("tpChest", function()
			local chest = findTagged(GameData.FreeReward.ChestTag)
			if chest then
				teleportTo(chest, Vector3.new(0, 3, 0))
			end
		end),
	})

	local utilsTab = Window:CreateTab("Utils", iconId)
	utilsTab:CreateSection({ Name = "Utilities", Description = "Safety and housekeeping" })
	utilsTab:CreateToggle({
		Name = "Anti AFK",
		Description = "Sends a virtual click when Roblox marks you idle",
		Flag = "swc_AntiAfk",
		CurrentValue = false,
		Callback = setAntiAfk,
	})
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns off every automation toggle and stops their loops",
		Interact = "Stop",
		Callback = stopAllAutomation,
	})

	local experimentalTab = Window:CreateTab("Experimental", iconId)
	experimentalTab:CreateSection({ Name = "Experimental", Description = "Warning: not seen in the spy log or missing server rules" })
	experimentalTab:CreateDropdown({
		Name = "World",
		Description = "Warning: world used by Teleport To World",
		Options = { "1", "2", "3" },
		CurrentOption = "2",
		Flag = "swc_World",
		Callback = function(option)
			state.selectedWorld = option
		end,
	})
	experimentalTab:CreateButton({
		Name = "Teleport To World",
		Description = "Warning: RequestWorldTeleport was not in the spy log; needs the world unlocked and the portal nearby",
		Interact = "Teleport",
		Callback = debounced("tpWorld", function()
			local data = getPlayerData()
			local world = tonumber(state.selectedWorld)
			if not data or not world or not GameData.Worlds.isUnlocked(world, data) then
				Gui:Notify({ Title = "Sword Cat", Content = "World is not unlocked", Duration = 3 })
				return
			end
			Gui:ConfirmationAction({
				Title = "Teleport To World",
				Message = "Request a teleport to world " .. world .. "?",
				ConfirmText = "Teleport",
				CancelText = "Cancel",
				OnConfirm = function()
					task.spawn(function()
						local portal = findTagged(GameData.Worlds.PortalTag)
						local position = portal and pivotPosition(portal)
						local _, _, rootPart = getCharacter()
						if position and rootPart then
							rootPart.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
							task.wait(0.3)
						end
						callRemote("ReportWindow", GameData.Worlds.WindowName)
						task.wait(0.2)
						callRemote("RequestWorldTeleport", world)
					end)
				end,
				OnCancel = function() end,
			})
		end),
	})
	experimentalTab:CreateToggle({
		Name = "Auto Claim Click Bubble",
		Description = "Warning: the bubble id argument is not verified",
		Flag = "swc_AutoClickBubble",
		CurrentValue = false,
		Callback = function(value)
			if value then
				Gui:Notify({ Title = "Sword Cat", Content = "Unverified: needs more data", Duration = 3 })
			end
		end,
	})
	experimentalTab:CreateButton({
		Name = "Equip Cat",
		Description = "Warning: the cat index meaning is not verified",
		Interact = "Equip",
		Callback = debounced("equipCat", function()
			Gui:Notify({ Title = "Sword Cat", Content = "Unverified: needs more data", Duration = 3 })
		end),
	})

	setLoop("StatisticsRefresh", true, function()
		return 0.75
	end, function()
		if not state.statsDirty then
			return
		end
		state.statsDirty = false
		leaderstatsController:SetContent(buildLeaderstatsText())
		attributesController:SetContent(buildAttributesText())
	end)

	setLoop("NextGoalRefresh", true, function()
		return 1
	end, function()
		nextGoalController:SetContent(buildNextGoalText())
	end)

	return {
		Tabs = {
			Statistics = statisticsTab,
			AutoFarm = farmTab,
			Training = trainingTab,
			RebirthAndProgress = rebirthTab,
			ShopAndEggs = shopTab,
			Rewards = rewardsTab,
			Teleport = teleportTab,
			Utils = utilsTab,
			Experimental = experimentalTab,
		},
		Unload = unload,
	}
end

return Framework