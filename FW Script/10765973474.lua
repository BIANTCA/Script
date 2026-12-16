local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local PathfindingService = game:GetService("PathfindingService")
    local Workspace = game:GetService("Workspace")
    local localPlayer = Players.LocalPlayer

    local connections = {}
    local statConnections = {}
    local generation = {}
    local toggleObjects = {}
    local remoteCache = {}
    local lastFire = {}
    local lastNotify = {}
    local unloaded = false
    local constructing = true
    local idleConn = nil
    local statsFolder = nil
    local statDirty = true
    local leaderParagraph = nil
    local attributeParagraph = nil
    local nextGoalParagraph = nil
    local statusParagraph = nil
    local markerPart = nil
    local trainingActive = false
    local trainFiredAt = 0
    local fightActive = false
    local cycleStart = os.clock()
    local currentActivity = "None"

    local GameData = {
        Flags = {
            DEBUG = false,
            UPDATE_VERSION = "2.0",
            CODE_VERSION = "1",
            CURRENT_SEASON = "Season_1",
            WEEKEND_EVENT_STRENGTH_ENABLED = false,
            WEEKEND_EVENT_WINS_ENABLED = false,
            TELEPORT_TOPBAR_ENABLED = true,
            LIMITED_STARTER_PACK_ENABLED = true,
            TERRAIN_WATER_LOADING_ENABLED = false,
            WEEKEND_EVENT_STRENGTH_MULTIPLIER = 20,
            WEEKEND_EVENT_WINS_MULTIPLIER = 20,
        },
        RuntimeValues = {
            RESOURCE_VERSION = {"Version"},
        },
        Cooldowns = {
            CONTEST_DURATION = 120,
            CONTEST_PREPARE_TIME = 5,
            OFFLINE_MIN_TIME = 0,
            OFFLINE_MAX_TIME = 86400,
            TIME_TOLERANCE = 5,
            SYSTEM_NOTIFICATION_DURATION = 300,
            ONLINE_BOOST_ADD_CD = 60,
            ONLINE_BOOST_MAX = 100,
            LEADERBOARD_UPDATE_INTERVAL = 300,
            MAX_IDLED_TIME = 1020,
            VOID_CRAFT_TIME = 18000,
            TITAN_CRAFT_TIME = 172800,
            CHEST_OPEN_COOLDOWN = 86400,
            TOKEN_RESET_TIME = 1800,
            EVENT_RESET_TIME = 1500,
            EVENT_TRAIN_MAX = 1500,
            FREE_CRATE_TIME = 600,
            ONLINE_STARTER_PACK_TIME = 2100,
            ONLINE_ADVANCED_PACK_TIME = 3300,
            ONLINE_QUEST_TIME = 960,
            SPINNING_WHEEL_TIME = 86400,
            SPINNING_WHEEL_ROTATION_TIME = 2,
            VIP_REWARD_COOLDOWN = 86400,
            HIT_COOL_DOWN_DEAFULT = 0.35,
            HIT_COOL_DOWN_DEBOUNCE = 0.2,
            HIT_COOL_DOWN_DEFAULT_GREAT_SWORD = 0.6,
            FEED_FRUIT_COOLDOWN = 0.5,
            RANDOM_POTION_BUY_COOLDOWN = 720,
        },
        OnlineRewardTimes = {30, 120, 300, 420, 600, 900, 1200, 1800, 2700, 3600, 5400, 7200},
        ContestState = {PREPARE = 1, IN_CONTEST = 2},
        Limits = {
            MAX_PET_LEVEL = 1000,
            INDEX_PET_EQUIP_PROGRESS_FIRST = 30,
            INDEX_PET_EQUIP_PROGRESS = 40,
            DEFAULT_MAX_STORED_PETS_AMOUNT = 100,
            DEFAULT_MAX_EQUIPPED_PETS_AMOUNT = 3,
            GAMEPASS_ADD_PETS_EQUIP_AMOUNT = 3,
            GAMEPASS_VIP_ADD_PETS_EQUIP_AMOUNT = 2,
            DEFAULT_MAX_EQUIPPED_ITEMS_AMOUNT = 6,
            GAMEPASS_ADD_ITEMS_EQUIP_AMOUNT = 5,
            ITEMS_MERGE_AMOUNT = 3,
            DEFAULT_MAX_TITAN_SLOTS = 3,
            MAX_INT = 2147483647,
            MAX_RANDOM_POTION_BUY_NUM = 4,
            RANDOM_POTION_PRICE = 10,
            DEFAULT_JUMP_HEIGHT = 12,
            DUNGEON_TOKENS_DAILY_MAX = 5000,
            CHRISTMAS_TOKENS_DAILY_MAX = 50000,
            DUNGEON_PLAYER_DEFAULT_HEALTH = 30,
            HATACH_CHANCE_TO_CHAT = 5,
            TRAIN_DISTANCE = 50,
            TRADE_PROXIMITY_DISTANCE = 8,
        },
        FightDistance = {NORMAL_FIGHT = 6000, TOWER_FIGHT = 1500},
        DetectRange = {
            ENEMY = 20, ATTACK_INDICATOR = 50, DUMMY = 8, BOSS = 0, TOLERANCE = 200, CUP = 10,
            OPEN_EGG = 20, WEAPON_SHOP = 15, DIAMOND = 15, TELEPORT = 20, CRATE = 15,
            TOWER_SHOP = 20, FRUIT_SHOP = 20, CHRISTMAS_SHOP = 20, FUSE = 20, CHEST = 15,
        },
        BattleDetect = {HIT_RANGE = 8, HIT_ANGLE = 45},
        RoadGeometry = {
            ROAD_LEFT_POS_X = 1770,
            ROAD_RIGHT_POS_X = 1854,
            ROAD_START_POS_Z = 618.336,
            ROAD_PART_LENGTH = 1000,
            ROAD_PART_WIDTH = 62,
            ROAD_PART_HEIGHT = 6.5,
        },
        Race = {
            RACE_MIN_SPEED = 60,
            RACE_BOAT_BOW_PITCH_DEGREES = 8,
            RACE_START_BURST_DURATION = 1.5,
            RACE_START_BURST_MULTIPLIER = 1.8,
            RACE_START_FOV_DEFAULT = 70,
            RACE_START_FOV_TIGHT = 62,
            RACE_START_FOV_EXPLODE = 95,
            RACE_START_FOV_BATTLE = 80,
            RACE_START_FOV_TIGHT_DURATION = 0.2,
            RACE_START_FOV_EXPLODE_DURATION = 0.1,
            RACE_START_FOV_BATTLE_DURATION = 0.25,
            RACE_START_SHAKE_STRENGTH = 1.8,
            RACE_START_SHAKE_FREQUENCY = 5,
            RACE_START_SHAKE_DURATION = 0.45,
        },
        TrainSway = {
            TRAIN_SWAY_AMPLITUDE = 0.18,
            TRAIN_SWAY_ANGULAR_SPEED = 2.1,
            TRAIN_SWAY_ROLL_RAD = 0.03490658503988659,
            TRAIN_SWAY_PHASE_STEP = 0.07,
        },
        TradeTime = {LOGIN_WAIT_TIME = 10, REQUEST_COOLDOWN = 15, CONFIRM_COOLDOWN = 5},
        TradeType = {PET = "Pet", DIAMOND = "Diamond", GREAT_SWORD = "GreatSword", GAMEPASS = "Gamepass"},
        CrystalLevels = {Crystal_1 = 1, Crystal_2 = 5, Crystal_3 = 10},
        DummyChance = {Strength = 100, Strength_Big = 10, Diamond = 2},
        DummyValue = {Strength = 5, Strength_Big = 10, Diamond = 1},
        TowerLimitCount = {Fruit_002 = 20, Fruit_003 = 10, Fruit_004 = 5, BerriesQueen = 1, AlmightyPumpkin = 1, Kraken = 1},
        BadgeId = {
            WELCOME = 3903321308228340,
            WORLD_1 = 4468422012464160,
            WORLD_2 = 1826995868383382,
            WORLD_3 = 1169870335791720,
            WORLD_4 = 2435384010893845,
        },
        SpinningWheelChance = {350, 250, 350, 49, 1},
        ChestDailyChance = {40, 32, 18, 9, 1},
        AnimalLevelNames = {
            [0] = "1\239\184\143\226\131\163 Baby",
            [1] = "2\239\184\143\226\131\163 Small",
            [2] = "3\239\184\143\226\131\163 Big",
            [3] = "4\239\184\143\226\131\163 Large",
            [4] = "5\239\184\143\226\131\163 Huge",
            [5] = "6\239\184\143\226\131\163 Giant",
            [6] = "7\239\184\143\226\131\163 Mega",
            [7] = "8\239\184\143\226\131\163 Ultra",
            [8] = "9\239\184\143\226\131\163 Colossal",
        },
        AnimalLevelMoveSpeedAdd = {[0] = 0, [1] = 5, [2] = 10, [3] = 15, [4] = 20, [5] = 25, [6] = 30, [7] = 35, [8] = 40},
        PetBoostEvolutionMultiplier = {[0] = 1, [1] = 1.5, [2] = 2, [3] = 2.5},
        PetBoostSizeMultiplier = {[0] = 1, [1] = 1.5, [2] = 2, [3] = 2.5},
        PetIndexSortOrder = {WORLD1 = 10, WORLD2 = 11, WORLD3 = 12, WORLD4 = 13, WORLD5 = 14, WORLD6 = 15, REWARD = 17, EVENT = 18, LIMITED = 20, SEASON = 21},
        PetIndexSortName = {WORLD1 = "World 1", WORLD2 = "World 2", WORLD3 = "World 3", WORLD4 = "World 4", WORLD5 = "World 5", WORLD6 = "World 6", REWARD = "Reward", LIMITED = "Limited", EVENT = "Event", SEASON = "Season"},
        EvolutionName = {[0] = "Normal", [1] = "Golden ", [2] = "Rainbow ", [3] = "Void "},
        SizeName = {[0] = "Baby", [1] = "Big", [2] = "Huge", [3] = "Titan"},
        PrincessId = {
            SNOW_WHITE = "Princess_SnowWhite",
            MULAN = "Princess_Mulan",
            JASMINE = "Princess_Jasmine",
            DIANA = "Princess_Diana",
            GRACE = "Princess_Grace",
            ANNA = "Princess_Anna",
            ELSA = "Princess_Elsa",
        },
        Currency = {
            CURRENCY_ROBUX = "Robux",
            CURRENCY_WINS = "Wins",
            CURRENCY_DIAMOND = "Diamond",
            CURRENCY_REBIRTH = "Rebirth",
            CURRENCY_TOWER_TOKEN = "TowerTokens",
            CURRENCY_CHRISTMAS_TOKEN = "ChristmasTokens",
            CURRENCY_FRUIT_TOKEN = "FruitTokens",
            CURRENCY_JURASSIC_TOKEN = "JurassicToken",
        },
        PotionList = {"Potion_DoubleWins", "Potion_SuperLucky", "Potion_Golden", "Potion_Rainbow", "Potion_DoubleStrength"},
        PotionId = {
            DOUBLE_WINS = "Potion_DoubleWins",
            DOUBLE_STRENGTH = "Potion_DoubleStrength",
            SUPER_LUCKY = "Potion_SuperLucky",
            GOLDEN = "Potion_Golden",
            RAINBOW = "Potion_Rainbow",
        },
        PotionLastTime = {Potion_DoubleWins = 900, Potion_SuperLucky = 900, Potion_Golden = 900, Potion_Rainbow = 900, Potion_DoubleStrength = 900},
        RarityOrder = {"Common", "Rare", "Epic", "Legendary", "Mythical", "Secret"},
        RarityName = {COMMON = "Common", RARE = "Rare", EPIC = "Epic", LEGENDARY = "Legendary", MYTHICAL = "Mythical", SECRET = "Secret", LIMITED = "Limited", EXCLUSIVE = "Exclusive"},
        FruitId = {FRUIT_001 = "Fruit_001", FRUIT_002 = "Fruit_002", FRUIT_003 = "Fruit_003", FRUIT_004 = "Fruit_004"},
        SuperRebirthUpgradeId = {HATCH_LUCK = "HatchLuck", PET_STORAGE = "PetStorage", PET_EQUIP = "PetEquip", DIAMONDS = "Diamonds"},
        UpgradeId = {
            START_SPEED = "Upgrade_StartSpeed",
            TOP_SPEED = "Upgrade_TopSpeed",
            ACC = "Upgrade_Acc",
            DIAMOND_NUM = "Upgrade_Diamond_Num",
            DIAMOND_CHANCE = "Upgrade_Diamond_Chance",
            LUCK = "Upgrade_Luck",
            WINS = "Upgrade_Wins",
            STRENGTH = "Upgrade_Strength",
        },
        GamepassId = {
            VIP = "VIP", MAGNET = "Magnet", DOUBLE_WINS = "DoubleWins", DOUBLE_STRENGTH = "DoubleStrength",
            DOUBLE_DIAMONDS = "DoubleDiamonds", TRIPLE_HATCH = "TripleHatch", FAST_HATCH = "FastHatch",
            ADD_PET_EQUIP = "AddPetEquip", ADD_ITEM_EQUIP = "AddItemEquip", ADD_HERO_INVENTORY = "AddHeroInventory",
            EASY_CRAFT = "EasyCraft", SUPER_LUCK = "SuperLuck", MEGA_LUCK = "MegaLuck", INSTANT_VOID = "InstantVoid",
            TELEPORT = "Teleport", AUTO_REBIRTH = "AutoRebirth", MAGIC_EGGS = "MagicEggs", SECRET_HUNTER = "SecretHunter",
            AUTO_CLICK = "OpClick", DOUBLE_TOWER_TOKEN = "DoubleTowerToken", AUTO_OPEN_CRATE = "AutoOpenCrate",
            SKIP_CRATE_ANIMATION = "SkipCrateAnimation", DOUBLE_SPEED = "DoubleSpeed",
        },
        ItemId = {
            MOVE_SPEED = "Item_MoveSpeed", WIN = "Item_Win", STRENGTH = "Item_Strength", LUCK = "Item_Luck",
            STRENGTH_ADVANCED = "Item_Strength_Advanced", DAMAGE_ADVANCED = "Item_Damage_Advanced",
            SWING_SPEED = "Item_SwingSpeed", DAMAGE_CRIT = "Item_Damage_Crit", EGG_DISCOUNT = "Item_EggDiscount",
            STRENGTH_CRIT = "Item_Strength_Crit", MOVE_SPEED_ADVANCED = "Item_MoveSpeed_Advanced",
            DIAMOND_CHANCE = "Item_Diamond_Chance", SPEED = "Item_Speed", ACC = "Item_Acc", START_SPEED = "Item_StartSpeed",
        },
        PurchaseType = {
            GAMEPASS = "GamePass", WEAPON = "Weapon", TRAIL = "Trail", HATCH = "Hatch",
            SKIP_VOID_TIME = "SkipVoidTime", PACK = "Pack", DIAMOND = "Diamond", WINS = "Wins",
        },
        PurchaseId = {
            STARTER_PACK = "StarterPack", ADVANCED_PACK = "AdvancedPack", POTION_BUNDLE = "PotionBundle",
            GAMEPASS_BUNDLE = "GamepassBundle", GAMEPASS_BUNDLE_1 = "GamepassBundle1", GAMEPASS_BUNDLE_2 = "GamepassBundle2",
            SKIP_VOID_TIME = "SkipVoidTime", SKIP_TITAN_TIME = "SkipTitanTime", SKIP_BOSS_TIME = "SkipBossTime",
            WPN_30020 = "WPN_30020", MAGMA = "Magma", UGC_PUMPKINHAT = "UGC_PumpkinHat", UGC_2 = "UGC_2",
            UGC_WIZARD_HAT = "UGC_WizardHat", AUTO_REBIRTH = "AutoRebirth", SKIP_REBIRTH = "SkipRebirth",
            SKIP_REBIRTH_FIRST_TIME = "SkipRebirth_FirstTime", SEASON_1 = "Season_1", SEASON_2 = "Season_2",
            SEASON_SKIP_LEVEL = "Season_SkipLevel", SEASON_UNLOCK_ALL = "Season_UnlockAll", SEASON_RESTART = "Season_Restart",
            SKIP_ONLINE_REWARDS = "SkipOnlineRewards", EVENT_PACK_LARGE = "EventPackLarge", EVENT_PACK_SMALL = "EventPackSmall",
            ONLINE_QUEST = "OnlineQuest", LIMITED_STARTER_PACK = "LimitedStarterPack", LIMITED_ADVANCED_PACK = "LimitedAdvancedPack",
            LIMITED_CHRISTMAS_PACK = "LimitedChristmasPack", LIMITED_SQUID_PACK = "LimitedSquidPack",
            OFFLINE_DOUBLE = "OfflineDouble", LIMITED_DAILY_POTION_BUNDLE = "LimitedDailyPotionBundle",
        },
        Ugc = {UGC_2_COUNT_MAX = 500, UGC_2_TASK1_PLAY_TIME_MAX = 28800, UGC_2_TASK2_PROGRESS_MAX = 30, UGC_2_TASK3_PROGRESS_MAX = 300},
        UgcId = {UGC_PUMPKINHAT = "UGC_PumpkinHat", UGC_2 = "UGC_2", UGC_WIZARD_HAT = "UGC_WizardHat", UGC_PUMPKIN_HEAD = "UGC_PumpkinHead", UGC_BAT_WINGS = "UGC_BatWings"},
        UgcTaskType = {NORMAL = "Normal", PLAY_TIME = "PlayTime", LOGIN = "Login"},
        UgcLimits = {UGC_PROGRESS_MAX = {UGC_WizardHat = {40}}, UGC_COUNT_MAX = {UGC_WizardHat = 1000}},
        AchievementId = {
            LUCK_1 = "Luck_1", LUCK_2 = "Luck_2", LUCK_3 = "Luck_3", DAMAGE_1 = "Damage_1", DAMAGE_2 = "Damage_2",
            DAMAGE_3 = "Damage_3", POWER_1 = "Power_1", POWER_2 = "Power_2", POWER_3 = "Power_3", EQUIP_1 = "Equip_1",
            EQUIP_2 = "Equip_2", EQUIP_3 = "Equip_3", INVENTORY_1 = "Inventory_1", INVENTORY_2 = "Inventory_2",
            INVENTORY_3 = "Inventory_3", WINS_1 = "Wins_1", WINS_2 = "Wins_2", WINS_3 = "Wins_3",
        },
        SeasonTaskType = {DAILY = "Daily", WEEKLY = "Weekly"},
        SeasonTaskId = {
            DAILY_COMPLETE_RACE = "DailyCompleteRace",
            DAILY_HATCH_EPIC_PETS = "DailyHatchEpicPets",
            DAILY_CRAFT_GOLDEN_PETS = "DailyCraftGoldenPets",
            WEEKLY_COMPLETE_RACE = "WeeklyCompleteRace",
            WEEKLY_HATCH_LEGENDARY_PETS = "WeeklyHatchLegendaryPets",
            WEEKLY_CRAFT_VOLD_PETS = "WeeklyCraftVoldPets",
        },
        EventRewardId = {STARTER_PACK = "StarterPack", ADVANCED_PACK = "AdvancedPack"},
        SettingsId = {
            CURRENT_WORLD_TRAIN = "CurrentWorldTrain",
            CURRENT_WORLD_SMASH = "CurrentWorldSmash",
            MUSIC = "Music",
            TRADE = "Trade",
            AUTO_REBIRTH = "AutoRebirth",
            GLOBAL_MESSAGE = "GlobalMessage",
        },
        AreaName = {
            Area_1 = "Area_1",
            Area_2 = "Area_2",
            Area_Jurassic = "Area_Jurassic",
            Shiny_Machine_Located_Area = "Area_1",
            Rainbow_Machine_Located_Area = "Area_2",
            Void_Machine_Located_Area = "Area_3",
            TITAN_MACHINE_LOCATED_AREA = "Area_Jurassic",
            TRAIL_MACHINE_LOCATED_AREA = "Area_1",
            DUNGEON = "Area_Dungeon",
            CHRISTMAS = "Area_Christmas",
            FRUIT = "Area_Fruit",
        },
        ProximityHighlight = {
            NAME = "ProximityHighlight",
            FILL_TRANSPARENCY = 0.6,
            OUTLINE_TRANSPARENCY = 0,
            DEPTH_MODE = "Occluded",
            MODEL_NAMES = {ItemShop = true, TrailMachine = true, ShinyMachine = true, RainbowMachine = true, SpinWheel = true, SpinningWheel = true, PetIndex = true, HareEventMachine = true, EngineUpgradeShop = true},
            PARENT_FOLDER_NAMES = {Items = true, VendingMachines = true, DogBase = true, PartnerBase = true, Treadmills = true},
            BLACKLIST_MODEL_NAMES = {GiftBox = true},
            BLACKLIST_PROMPT_NAMES = {TradePrompt = true},
            BLACKLIST_ANCESTOR_NAMES = {Leaderboards = true},
            BLACKLIST_CHILD_NAMES = {HorseCenter = true},
        },
        LeaderboardBlackList = {3923835339},
        HatchEvolutionChances = {
            GoldenPotion = 10,
            MagicEggsGolden = 10,
            RainbowPotion = 10,
            MagicEggsRainbow = 10,
        },
        HatchLuckBonus = {
            SuperLuck = 0.5,
            MegaLuck = 2,
            VIP = 0.5,
            LimitedSeason = 0.5,
            PotionSuperLucky = 0.5,
            SecretHunterSecretLuck = 100,
            PercentChanceCapThreshold = 10,
        },
        TrainMultipliers = {
            VIP = 1.2,
            DoubleStrengthGamepass = 2,
            DoubleStrengthPotion = 2,
            LimitedSeason = 1.5,
            TutorialDouble = 2,
            RebirthBoostDivisor = 100,
        },
        WinsMultipliers = {
            DoubleWinsGamepass = 2,
            DoubleWinsPotion = 2,
            VIPAdd = 0.2,
            DoubleWinsAdd = 1,
            PotionAdd = 1,
            TutorialDouble = 2,
        },
        MovementMultipliers = {
            DoubleSpeedLobbyWalk = 1.5,
            VIPFightSpeedAdd = 0.2,
        },
        Goals = {
            {Name = "Trade system unlock", Stat = "Rebirth", Target = 3, Source = "GameDataUtil.IsTradeSystemLocked"},
        },
        PlayerDataTemplate = {
            Tutorial_Is_Raced = false, Tutorial_Is_Trained = false, Tutorial_Is_Fed = false,
            Tutorial_Is_ItemEquipped = false, Tutorial_EndMessageShown = false, TutorialVersion = 0,
            Strength = 1, RangedStrength = 0, Rebirths = 0, Diamonds = 0, RobuxSpent = 0,
            JurassicTokens = 0, OfflineWins = 0, OfflineStartTime = 0, NewestArea = "Area_1",
            PlayerLocation = "Area_1", TotalWins = 0, TotalStrength = 1, PlayTime = 0, EnemyKills = 0,
            HatchNum = 0, LapsCompleted = 0, AutoTrain = false, AutoFight = false,
            DailyChestLastOpenTime = 0, GroupChestLastOpenTime = 0, GroupChestIsClaimed = false,
            GroupJoinPromptSucceeded = false, BossSummonTime = 0, StarterPackTaskDown = false,
            AdvancedPackTask1Down = false, AdvancedPackTask2Down = false, OnlineQuestTaskDown = false,
            OnlineQuestKeepTime = 0, OnlineRewardsKeepTime = 0, ItemCrateKey = 0, Halloween_Task = false,
            UGC_WizardHat_Task = false, ContinueLoginDays = 1, VipRewardLastClaimTime = 0, SeasonXp = 0,
            ChristmasTokens = 0, TowerTokens = 0, TowerLevel = 1, DungeonTokens = 0, FruitTokens = 0,
            EventRewardAmount = 0, EventTrainAmount = 0, EventKeepTime = 0, SuperRebirths = 0,
            SuperRebirthTokens = 0,
            DEFAULT_AREA = "Area_1",
            DEFAULT_HORSE = "Dog_101",
            DEFAULT_BOAT = "Boat_101",
            DEFAULT_WEAPON = "WPN_101",
            DEFAULT_TREADMILL = "Treadmill_1_1",
            DEFAULT_HORSES = {Dog_101 = {HorseID = "Dog_101", Equipped = true, Level = 0, Exp = 0}},
            DEFAULT_BOATS = {Boat_101 = {BoatID = "Boat_101", Equipped = true}},
            DEFAULT_WEAPONS = {WPN_101 = {WeaponID = "WPN_101", Equipped = true}},
            DEFAULT_SETTINGS = {Music = true, Trade = false, AutoRebirth = false, GlobalMessage = true},
            DailyRewardSlots = 7,
            HareDailyRewardSlots = 7,
            HalloweenDailyRewardSlots = 7,
            LongDailyRewardSlots = 15,
            ChristmasDailyRewardSlots = 15,
            OnlineRewardsClaimLogSlots = 12,
            QuestProgressKeys = {"Defeat", "Distance", "Strength"},
            StartAreasUnlocked = {"Area_1"},
        },
        Treadmills = {},
        WinGates = {},
        Locations = {},
        Areas = {
            Area_1 = {Path = {"Areas", "Area_1"}, StartsUnlocked = true, ReplicatedWorldPath = {"Worlds", "Area_1"}},
            Area_2 = {Path = {"Areas", "Area_2"}, StartsUnlocked = false, ReplicatedWorldPath = {"Worlds", "Area_2"}},
            Area_Jurassic = {Path = {"Areas", "Area_Jurassic"}, StartsUnlocked = false},
        },
        Area1Roads = {Prefix = "Road_", Count = 172},
        Area1Folders = {"AreaSpawnPoint", "NPC", "PurchaseBoards", "RootPart", "Roads", "Decors", "Environment", "Eggs", "FightParts", "Items", "Treadmills", "VendingMachines", "WinGates"},
        FightParts = {"FightActivePart", "FightFinishPart", "FightSpawnPart", "FightStartPart"},
        AreaItems = {"EngineUpgradeShop", "GroupChest", "ItemShop", "PetIndex", "Portal", "ShinyMachine"},
        VendingMachines = {"Partner_R_1", "Partner_R_2", "Partner_R_3", "Partner_R_4", "RoyalWave", "Thruster32", "Thruster37", "VikingShip"},
        Eggs = {Egg_1_1 = {Path = {"Areas", "Area_1", "Eggs", "Egg_1_1"}, ModelNames = {"Azure_Egg", "Basic Egg"}}, EggStand = {Path = {"Areas", "Area_1", "Eggs", "Egg Stand"}, ModelNames = {"Azure_Egg", "Horned Basic Egg", "Vined Basic Egg"}}},
        WorkspaceRoots = {"Areas", "Princeses", "Leaderboards", "Pets", "TrailScene", "Tutorial", "Version", "SpawnLocation", "Terrain", "TempSounds", "Catalog_Imports", "Camera"},
        Leaderboards = {Containers = {"DancingPlayers", "Leaderboard"}, DancingPlayersBoards = {"Strength", "Rebirth", "Playtime", "Wins"}},
        KnitRuntime = {
            ServicesPath = {"Packages", "_Index", "sleitnick_knit@1.5.1", "knit", "Services"},
            ControllersPath = "StarterPlayer.StarterPlayerScripts.Controllers",
            ExcludedControllers = {
                "ChristmasDailyRewardGuiController", "ChristmasShopGuiController", "DiamondBuyGuiController",
                "DungeonShopGuiController", "FruitShopGuiController", "HatGuiController", "HareDailyRewardGuiController",
                "HalloweenDailyRewardGuiController", "HorseGuiController", "JurassicShopGuiController",
                "LimitedChristmasPackGuiController", "LimitedPackDetailGuiController", "LimitedPackListGuiController",
                "LimitedSquidPackGuiController", "PrincessUpgradeGuiController", "UgcDetailGuiController",
                "UgcListGuiController", "VipGuiController", "WeaponShopGuiController",
            },
            ServiceNames = {
                "EngineService", "FightService", "SpinningWheelService", "TutorialService", "DailyRewardService",
                "TrainService", "AutoService", "PrincessService", "OnlineRewardService", "TrailService",
                "EggHatchService", "PetService", "SettingsService", "CodesService", "PotionService",
                "AchievementService", "BoatService", "RebirthService",
            },
        },
        SpyObserved = {
            TutorialSteps = {"Upgrade_Engine_101", "Unlock_Partner_1", "Core_HatchFirstEgg", "Unlock_Boat_102"},
            Codes = {"NEW", "BOAT"},
            EngineIds = {"Engine_101"},
            BoatIds = {"Boat_102"},
            PartnerIds = {"Partner_1"},
            EggIds = {"Egg_1_1"},
            TrailIds = {"White"},
            AchievementIds = {"Achieve_Wins_1", "Achieve_Princess_1"},
            TreadmillIds = {"Treadmill_1_1"},
            AreaIds = {"Area_1"},
            WinGateIds = {"WinGate_1", "WinGate_2", "WinGate_3", "WinGate_4", "WinGate_5", "WinGate_6", "WinGate_7"},
            OnlineRewardIndexes = {1, 2, 3, 4},
            DailyRewardIndexes = {1},
        },
        Attributes = {
            ItemJson = "string",
            NextFreeCrateAt = "number",
            Strength = "number",
        },
        Leaderstats = {Rebirth = "\226\153\187\239\184\143Rebirth", Power = "\226\154\161\239\184\143Power", Wins = "\240\159\143\134Wins"},
        ProgressChain = {
            {Id = "Train", Step = "Earn Strength", Mode = "MovementDependent"},
            {Id = "Fight", Step = "Earn Wins", Mode = "RemoteOnly"},
            {Id = "Spend", Step = "Spend Wins", Mode = "Blocked", Reason = "Price data not provided"},
            {Id = "Unlock", Step = "Unlock Areas And Treadmills", Mode = "Blocked", Reason = "Requirement data not provided"},
            {Id = "Rebirth", Step = "Rebirth", Mode = "Blocked", Reason = "Requirement data not provided"},
        },
        Inferred = {
            GetWinsEventArguments = "gate name then character X, Y and gate Z position",
            OnlineRewardUnlockRule = "reward index unlocks after OnlineRewardTimes seconds of session time",
            IsTrainingAttributeOnLocalCharacter = true,
            TreadmillStandPart = "MainModel.Conveyor",
            TreadmillVipGate = "Treadmill_VIP needs VIP",
            AchievementIdPrefix = "Achieve_",
            PartnerIdPattern = "Partner_N",
            EngineIdPattern = "Engine_NNN",
            BoatIdPattern = "Boat_NNN",
        },
        Formulas = {},
    }

    local Formulas = GameData.Formulas
    Formulas.IsTradeSystemLocked = function(rebirths)
        return rebirths < 3
    end
    Formulas.CalculateSuperRebirthBaseBoost = function(value)
        return value * 0.2
    end
    Formulas.CalculateSuperRebirtRequired = function(value)
        return value + 30
    end
    Formulas.CalculateTitanAccelerateSeconds = function(minutes)
        return minutes * 60
    end
    Formulas.CalculateTowerDistanceDamage = function(level)
        if level >= 1 then
            return 1.25 ^ (level - 1) * 500
        end
        return nil
    end
    Formulas.CalculateTowerBallDamage = function(level)
        local distanceDamage = Formulas.CalculateTowerDistanceDamage(level)
        if distanceDamage then
            return distanceDamage * 0.05
        end
        return nil
    end
    Formulas.CalculateTowerTokenAmount = function(towerLevel, distance, hasDoubleToken, dianaSkill)
        local amount = (10 + (towerLevel or 1)) * ((distance or GameData.FightDistance.TOWER_FIGHT) / GameData.FightDistance.TOWER_FIGHT)
        if hasDoubleToken then
            amount = amount * 2
        end
        if dianaSkill then
            amount = amount * (1 + dianaSkill)
        end
        return math.round(amount)
    end
    Formulas.CalculateCurrentAreaDistance = function(positionZ, startZ, finishZ, fightDistance)
        local progress = -(positionZ - startZ) / math.abs(finishZ - startZ)
        return math.floor(math.clamp(progress, 0, 1) * fightDistance)
    end
    Formulas.CalculateTotalDistance = function(currentAreaDistance, worldIndex)
        return currentAreaDistance + (worldIndex - 1) * 6000
    end
    Formulas.CalculateHatchPrice = function(price, discountPercents)
        local value = price
        for _, percent in ipairs(discountPercents or {}) do
            value = value * (1 - percent / 100)
        end
        local rounded = math.ceil(value)
        if rounded > 1000 then
            local digits = string.len(tostring(rounded))
            rounded = math.floor(rounded / 10 ^ (digits - 2)) * 10 ^ (digits - 2)
        end
        return math.ceil(rounded)
    end
    Formulas.CalculateStartSpeedPercent = function(itemBoostPercentSum, upgradeValue)
        local value = 0.1 + ((itemBoostPercentSum / 100) * 0.1 + upgradeValue)
        return value > 1 and 1 or value
    end
    Formulas.CalculatePlayerHitCoolDown = function(hasDoubleSmashSpeed)
        local add = hasDoubleSmashSpeed and 100 or 0
        return 1 / (1 / GameData.Cooldowns.HIT_COOL_DOWN_DEAFULT * (add / 100 + 1))
    end
    Formulas.OnlineBoostMultiplier = function(onlineSeconds)
        local steps = math.floor((onlineSeconds or 0) / GameData.Cooldowns.ONLINE_BOOST_ADD_CD)
        return math.min(steps, GameData.Cooldowns.ONLINE_BOOST_MAX) / 100 + 1
    end
    Formulas.CalculateExtraDiamondDropChance = function(boostSum)
        return math.clamp(boostSum, 0, 1)
    end
    Formulas.PetEquipFromIndex = function(indexCount, baseAmount)
        if GameData.Limits.INDEX_PET_EQUIP_PROGRESS_FIRST <= indexCount then
            return baseAmount + 1 + math.floor((indexCount - GameData.Limits.INDEX_PET_EQUIP_PROGRESS_FIRST) / GameData.Limits.INDEX_PET_EQUIP_PROGRESS)
        end
        return baseAmount
    end
    Formulas.LobbyWalkSpeedMultiplier = function(hasDoubleSpeed)
        return hasDoubleSpeed and GameData.MovementMultipliers.DoubleSpeedLobbyWalk or 1
    end

    for index = 1, 12 do
        local id = "Treadmill_1_" .. index
        GameData.Treadmills[id] = {
            Path = {"Areas", "Area_1", "Treadmills", id},
            StandPath = {"MainModel", "Conveyor"},
            StartsOwned = id == "Treadmill_1_1",
            RequirementKnown = false,
        }
    end
    GameData.Treadmills.Treadmill_VIP = {
        Path = {"Areas", "Area_1", "Treadmills", "Treadmill_VIP"},
        StartsOwned = false,
        RequirementKnown = false,
    }
    for index = 1, 16 do
        local id = "WinGate_" .. index
        GameData.WinGates[id] = {Path = {"Areas", "Area_1", "WinGates", id}}
    end
    GameData.Locations["Area Spawn Point"] = {Path = {"Areas", "Area_1", "AreaSpawnPoint"}}
    GameData.Locations["World Spawn Point"] = {Path = {"Areas", "AreaSpawnPoint"}}
    GameData.Locations["Spawn Location"] = {Path = {"SpawnLocation"}}
    for _, name in ipairs(GameData.FightParts) do
        GameData.Locations[name] = {Path = {"Areas", "Area_1", "FightParts", name}}
    end
    for id, entry in pairs(GameData.Treadmills) do
        GameData.Locations[id] = {Path = entry.Path}
    end
    for _, name in ipairs(GameData.AreaItems) do
        GameData.Locations[name] = {Path = {"Areas", "Area_1", "Items", name}}
    end
    for _, name in ipairs(GameData.VendingMachines) do
        GameData.Locations[name] = {Path = {"Areas", "Area_1", "VendingMachines", name}}
    end
    for id, entry in pairs(GameData.Eggs) do
        GameData.Locations[id] = {Path = entry.Path}
    end
    for id, entry in pairs(GameData.WinGates) do
        GameData.Locations[id] = {Path = entry.Path}
    end

    local function schema(service, folder, name, kind, params, status, minInterval)
        return {
            path = "ReplicatedStorage.Packages._Index.sleitnick_knit@1.5.1.knit.Services." .. service .. "." .. folder .. "." .. name,
            segments = {"Packages", "_Index", "sleitnick_knit@1.5.1", "knit", "Services", service, folder, name},
            service = service,
            name = name,
            kind = kind,
            params = params,
            minInterval = minInterval or 0.1,
            status = status,
        }
    end

    local RemoteSchema = {
        UnlockEngine = schema("EngineService", "RE", "UnlockEngine", "RemoteEvent", {{name = "engineId", type = "string", values = "Engine_101"}, {name = "currency", type = "string", values = "Wins"}}, "unverified"),
        UpgradeEngine = schema("EngineService", "RE", "UpgradeEngine", "RemoteEvent", {{name = "engineId", type = "string", values = "Engine_101"}}, "unverified"),
        JoinContest = schema("FightService", "RE", "JoinContest", "RemoteEvent", {{name = "areaId", type = "string", values = "Area_1"}}, "verified"),
        QuitContestEvent = schema("FightService", "RE", "QuitContestEvent", "RemoteEvent", {{name = "areaId", type = "string", values = "Area_1"}}, "verified"),
        GetWinsEvent = schema("FightService", "RE", "GetWinsEvent", "RemoteEvent", {{name = "winGateId", type = "string", values = "WinGate_1 to WinGate_7"}, {name = "positionX", type = "number", values = "free"}, {name = "positionY", type = "number", values = "free"}, {name = "positionZ", type = "number", values = "free"}}, "partially verified"),
        StartSpin = schema("SpinningWheelService", "RF", "StartSpin", "RemoteFunction", {}, "verified"),
        CompleteTutorialStep = schema("TutorialService", "RE", "CompleteTutorialStep", "RemoteEvent", {{name = "stepId", type = "string", values = "Upgrade_Engine_101, Unlock_Partner_1, Core_HatchFirstEgg, Unlock_Boat_102"}}, "partially verified"),
        CompleteTutorialEndMessage = schema("TutorialService", "RE", "CompleteTutorialEndMessage", "RemoteEvent", {}, "verified"),
        ClaimDailyReward = schema("DailyRewardService", "RE", "ClaimDailyReward", "RemoteEvent", {{name = "dayIndex", type = "number", values = "1 to 7"}}, "verified"),
        StartTrainEvent = schema("TrainService", "RE", "StartTrainEvent", "RemoteEvent", {{name = "treadmillId", type = "string", values = "Treadmill_1_1"}}, "verified"),
        RunTrain = schema("TrainService", "RE", "RunTrain", "RemoteEvent", {{name = "treadmillId", type = "string", values = "Treadmill_1_1"}}, "verified"),
        StopTrainEvent = schema("TrainService", "RE", "StopTrainEvent", "RemoteEvent", {}, "verified"),
        AutoTrainStart = schema("AutoService", "RE", "AutoTrainStart", "RemoteEvent", {{name = "treadmillId", type = "string", values = "Treadmill_1_1"}}, "verified"),
        AutoTrainStop = schema("AutoService", "RE", "AutoTrainStop", "RemoteEvent", {{name = "player", type = "Instance", values = "LocalPlayer"}}, "verified"),
        AutoFightStart = schema("AutoService", "RE", "AutoFightStart", "RemoteEvent", {{name = "areaId", type = "string", values = "Area_1"}}, "verified"),
        AutoFightStop = schema("AutoService", "RE", "AutoFightStop", "RemoteEvent", {}, "verified"),
        UnlockPrincess = schema("PrincessService", "RE", "UnlockPrincess", "RemoteEvent", {{name = "partnerId", type = "string", values = "Partner_1"}}, "unverified"),
        ClaimOnlineReward = schema("OnlineRewardService", "RE", "ClaimOnlineReward", "RemoteEvent", {{name = "rewardIndex", type = "number", values = "1 to 12"}}, "verified"),
        BuyTrailEvent = schema("TrailService", "RE", "BuyTrailEvent", "RemoteEvent", {{name = "trailId", type = "string", values = "White"}}, "unverified"),
        Hatch = schema("EggHatchService", "RE", "Hatch", "RemoteEvent", {{name = "eggId", type = "string", values = "Egg_1_1"}, {name = "amount", type = "number", values = "1"}}, "partially verified"),
        EquipBestPets = schema("PetService", "RE", "EquipBestPets", "RemoteEvent", {}, "verified"),
        UnequipAllPets = schema("PetService", "RE", "UnequipAllPets", "RemoteEvent", {}, "verified"),
        EnlargeAllPets = schema("PetService", "RE", "EnlargeAllPets", "RemoteEvent", {}, "verified"),
        ChangeSetting = schema("SettingsService", "RE", "ChangeSetting", "RemoteEvent", {{name = "settingId", type = "string", values = "Music, GlobalMessage"}, {name = "enabled", type = "boolean", values = "true or false"}}, "verified"),
        RedeemItem = schema("CodesService", "RF", "RedeemItem", "RemoteFunction", {{name = "code", type = "string", values = "NEW, BOAT"}}, "verified"),
        UsePotion = schema("PotionService", "RE", "UsePotion", "RemoteEvent", {{name = "potionId", type = "string", values = "Potion_DoubleWins, Potion_Golden"}}, "verified"),
        ClaimAchievementEvent = schema("AchievementService", "RE", "ClaimAchievementEvent", "RemoteEvent", {{name = "achievementId", type = "string", values = "Achieve_Wins_1, Achieve_Princess_1"}}, "partially verified"),
        UnlockBoatEvent = schema("BoatService", "RE", "UnlockBoatEvent", "RemoteEvent", {{name = "boatId", type = "string", values = "Boat_102"}}, "unverified"),
        Rebirth = schema("RebirthService", "RF", "Rebirth", "RemoteFunction", {}, "partially verified"),
    }

    local State = {
        MovementMethod = "Teleport",
        ClickDestination = false,
        ShowMarker = true,
        UsePathfinding = false,
        TweenSpeed = GameData.Race.RACE_MIN_SPEED,
        LoopDelay = 1,
        ArrivalDistance = 6,
        MoveTimeout = 15,
        SelectedLocation = "Area Spawn Point",
        SelectedTreadmill = "Treadmill_1_1",
        SelectedArea = "Area_1",
        SelectedDailyReward = 1,
        SelectedOnlineReward = 1,
        SelectedPotion = GameData.PotionList[1],
        CodeText = "",
        AutoProgress = false,
        AutoTrain = false,
        AutoFight = false,
        TrainPhase = 120,
        FightPhase = GameData.Cooldowns.CONTEST_DURATION + GameData.Cooldowns.CONTEST_PREPARE_TIME,
        WalkSpeedEnabled = false,
        WalkSpeedValue = 32,
        JumpHeightEnabled = false,
        JumpHeightValue = 50,
    }

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        local myGeneration = generation[name]
        if not isActive or unloaded then
            return
        end
        task.spawn(function()
            while not unloaded and generation[name] == myGeneration do
                pcall(fn)
                local interval = 0.1
                local okInterval, value = pcall(intervalFn)
                if okInterval and type(value) == "number" then
                    interval = value
                end
                task.wait(math.max(interval, 0.05) + math.random() * 0.03)
            end
        end)
    end

    local function resolve(root, ...)
        local node = root
        for _, segment in ipairs({...}) do
            if typeof(node) ~= "Instance" then
                return nil
            end
            node = node:FindFirstChild(segment)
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
        local packed = table.pack(...)
        return pcall(function()
            if remote:IsA("RemoteFunction") then
                return remote:InvokeServer(table.unpack(packed, 1, packed.n))
            end
            if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
                remote:FireServer(table.unpack(packed, 1, packed.n))
                return true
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
        if not humanoid or not rootPart or humanoid.Health <= 0 then
            return nil
        end
        return character, humanoid, rootPart
    end

    local function notify(title, content, duration)
        pcall(function()
            Gui:Notify({Title = title, Content = content, Duration = duration or 3})
        end)
    end

    local function notifyThrottled(key, title, content, seconds)
        local now = os.clock()
        if lastNotify[key] and now - lastNotify[key] < (seconds or 4) then
            return
        end
        lastNotify[key] = now
        notify(title, content)
    end

    local function getRemote(key)
        local cached = remoteCache[key]
        if cached and cached.Parent then
            return cached
        end
        local entry = RemoteSchema[key]
        if not entry then
            return nil
        end
        local found = resolve(ReplicatedStorage, table.unpack(entry.segments))
        remoteCache[key] = found
        return found
    end

    local function notifyUnverified(key)
        local entry = RemoteSchema[key]
        notifyThrottled("unverified_" .. key, entry and entry.name or key, "Unverified: needs more data", 3)
    end

    local function callRemote(key, ...)
        local entry = RemoteSchema[key]
        if not entry then
            return false, nil
        end
        if entry.status ~= "verified" then
            notifyUnverified(key)
            return false, nil
        end
        local remote = getRemote(key)
        if not remote then
            notifyThrottled("missing_" .. key, "Missing remote", entry.name, 6)
            return false, nil
        end
        local now = os.clock()
        local last = lastFire[key]
        if last and now - last < entry.minInterval then
            task.wait(entry.minInterval - (now - last))
        end
        lastFire[key] = os.clock()
        return fire(remote, ...)
    end

    local function intervalFor(sliderValue, ...)
        local floorValue = 0.1
        for _, key in ipairs({...}) do
            local entry = RemoteSchema[key]
            if entry and entry.minInterval > floorValue then
                floorValue = entry.minInterval
            end
        end
        return math.max(sliderValue, floorValue)
    end

    local function debounced(name, fn)
        local busy = false
        return function(...)
            if busy then
                return
            end
            busy = true
            local packed = table.pack(...)
            task.spawn(function()
                pcall(fn, table.unpack(packed, 1, packed.n))
                busy = false
            end)
        end
    end

    local function formatNumber(value)
        if type(value) ~= "number" then
            return tostring(value)
        end
        if value ~= value or value == math.huge or value == -math.huge then
            return tostring(value)
        end
        local negative = value < 0
        local rounded = math.floor(math.abs(value) * 1000 + 0.5) / 1000
        local whole = math.floor(rounded)
        local fraction = rounded - whole
        local text = string.format("%.0f", whole)
        local grouped = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        grouped = grouped:gsub("^,", "")
        if fraction > 0 then
            local fractionText = string.format("%.3f", fraction):sub(2):gsub("0+$", "")
            grouped = grouped .. fractionText
        end
        return (negative and "-" or "") .. grouped
    end

    local function valueToText(value)
        local kind = typeof(value)
        if kind == "number" then
            return formatNumber(value)
        end
        if kind == "string" or kind == "boolean" then
            return tostring(value)
        end
        return kind
    end

    local function getTopPosition(node)
        if typeof(node) ~= "Instance" then
            return nil
        end
        if node:IsA("BasePart") then
            return node.Position + Vector3.new(0, node.Size.Y / 2, 0)
        end
        if node:IsA("Model") then
            local ok, boxCFrame, boxSize = pcall(function()
                return node:GetBoundingBox()
            end)
            if ok and boxCFrame then
                return boxCFrame.Position + Vector3.new(0, boxSize.Y / 2, 0)
            end
        end
        return nil
    end

    local function getStandOffset()
        local _, humanoid, rootPart = getCharacter()
        if not humanoid then
            return nil
        end
        return humanoid.HipHeight + rootPart.Size.Y / 2
    end

    local function getLocationPosition(label)
        local entry = GameData.Locations[label]
        if not entry then
            return nil
        end
        local node = resolve(Workspace, table.unpack(entry.Path))
        local top = getTopPosition(node)
        local offset = getStandOffset()
        if not top or not offset then
            return nil
        end
        return top + Vector3.new(0, offset, 0)
    end

    local function getTreadmillPosition(treadmillId)
        local entry = GameData.Treadmills[treadmillId]
        if not entry then
            return nil
        end
        local node = resolve(Workspace, table.unpack(entry.Path))
        if not node then
            return nil
        end
        local standNode = resolve(node, table.unpack(entry.StandPath or {})) or node
        local top = getTopPosition(standNode)
        local offset = getStandOffset()
        if not top or not offset then
            return nil
        end
        return top + Vector3.new(0, offset, 0)
    end

    local movementState = {tween = nil}

    local function cancelTween()
        local tween = movementState.tween
        movementState.tween = nil
        if tween then
            pcall(function()
                tween:Cancel()
            end)
            pcall(function()
                tween:Destroy()
            end)
        end
    end

    local function tweenTo(position, options)
        local _, _, rootPart = getCharacter()
        if not rootPart then
            return false
        end
        local distance = (rootPart.Position - position).Magnitude
        local duration = math.max(distance / math.max(State.TweenSpeed, 1), 0.05)
        local goal = options.cframe or (CFrame.new(position) * rootPart.CFrame.Rotation)
        cancelTween()
        local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = goal})
        movementState.tween = tween
        local finished = false
        local completedConnection = tween.Completed:Connect(function()
            finished = true
        end)
        tween:Play()
        local deadline = os.clock() + math.max(options.timeout or State.MoveTimeout, duration + 2)
        while not finished and os.clock() < deadline do
            if options.isCancelled() or not getCharacter() then
                break
            end
            task.wait(0.03)
        end
        completedConnection:Disconnect()
        cancelTween()
        local _, _, currentRoot = getCharacter()
        if not currentRoot then
            return false
        end
        return (currentRoot.Position - position).Magnitude <= math.max(options.arrival or State.ArrivalDistance, 3)
    end

    local function walkTo(position, options)
        local _, humanoid, rootPart = getCharacter()
        if not rootPart then
            return false
        end
        local arrival = math.max(options.arrival or State.ArrivalDistance, 2)
        local timeout = options.timeout or State.MoveTimeout
        local deadline = os.clock() + timeout
        local function flatDistance(point)
            local _, _, currentRoot = getCharacter()
            if not currentRoot then
                return math.huge
            end
            local delta = currentRoot.Position - point
            return Vector3.new(delta.X, 0, delta.Z).Magnitude
        end
        local function stepTo(point, limit)
            local reissueAt = 0
            local stepDeadline = math.min(deadline, os.clock() + limit)
            while os.clock() < stepDeadline do
                if options.isCancelled() or not getCharacter() then
                    return false
                end
                if os.clock() >= reissueAt then
                    humanoid:MoveTo(point)
                    reissueAt = os.clock() + 1.5
                end
                if flatDistance(point) <= arrival then
                    return true
                end
                task.wait(0.1)
            end
            return false
        end
        local reached = false
        if State.UsePathfinding then
            local path = PathfindingService:CreatePath()
            local computed = pcall(function()
                path:ComputeAsync(rootPart.Position, position)
            end)
            if computed and path.Status == Enum.PathStatus.Success then
                reached = true
                for _, waypoint in ipairs(path:GetWaypoints()) do
                    if waypoint.Action == Enum.PathWaypointAction.Jump then
                        humanoid.Jump = true
                    end
                    if not stepTo(waypoint.Position, 4) then
                        reached = false
                        break
                    end
                end
            end
        else
            reached = stepTo(position, timeout)
        end
        local _, currentHumanoid, currentRoot = getCharacter()
        if currentHumanoid and currentRoot then
            pcall(function()
                currentHumanoid:MoveTo(currentRoot.Position)
            end)
        end
        if reached or flatDistance(position) <= arrival then
            return true
        end
        if options.isCancelled() then
            return false
        end
        return tweenTo(position, options)
    end

    local function moveTo(position, options)
        options = options or {}
        local externalCancel = options.isCancelled or function()
            return false
        end
        options.isCancelled = function()
            return unloaded or externalCancel()
        end
        local _, _, rootPart = getCharacter()
        if not rootPart then
            return false
        end
        local method = options.method or State.MovementMethod
        if method == "Teleport" then
            rootPart.CFrame = options.cframe or (CFrame.new(position) * rootPart.CFrame.Rotation)
            rootPart.AssemblyLinearVelocity = Vector3.zero
            return true
        end
        if method == "Tween" then
            return tweenTo(position, options)
        end
        return walkTo(position, options)
    end

    local scheduler = {
        queue = {},
        current = nil,
        lastOwner = nil,
        origin = nil,
        holders = {},
        busy = false,
        pendingRestore = false,
    }

    local function chainPriority(id)
        for index, step in ipairs(GameData.ProgressChain) do
            if step.Id == id then
                return (#GameData.ProgressChain - index + 1) * 10
            end
        end
        return 1
    end

    local PRIORITY_MANUAL_CLICK = 1000
    local PRIORITY_MANUAL_MOVE = 900

    local function removeJobsByOwner(owner)
        for index = #scheduler.queue, 1, -1 do
            if scheduler.queue[index].owner == owner then
                table.remove(scheduler.queue, index)
            end
        end
    end

    local function cancelCurrentIfOwner(owner)
        local job = scheduler.current
        if job and job.owner == owner then
            job.cancelled = true
        end
    end

    local function submitJob(job)
        if scheduler.current and scheduler.current.owner == job.owner and scheduler.current.target == job.target then
            return false
        end
        for _, queued in ipairs(scheduler.queue) do
            if queued.owner == job.owner and queued.target == job.target then
                return false
            end
        end
        if job.owner == "ManualClick" or job.owner == "ManualMove" then
            removeJobsByOwner(job.owner)
        end
        table.insert(scheduler.queue, job)
        local running = scheduler.current
        if running and running.priority < job.priority then
            running.cancelled = true
            running.preempted = true
        end
        return true
    end

    local function pickJob()
        local best = nil
        for _, job in ipairs(scheduler.queue) do
            if not best or job.priority > best.priority then
                best = job
            end
        end
        if not best then
            return nil
        end
        local chosen = nil
        for _, job in ipairs(scheduler.queue) do
            if job.priority == best.priority and job.owner ~= scheduler.lastOwner then
                chosen = job
                break
            end
        end
        chosen = chosen or best
        for index, job in ipairs(scheduler.queue) do
            if job == chosen then
                table.remove(scheduler.queue, index)
                break
            end
        end
        scheduler.lastOwner = chosen.owner
        return chosen
    end

    local function runJob(job)
        local deadline = os.clock() + job.timeout
        local context = {
            isCancelled = function()
                return job.cancelled or unloaded or os.clock() > deadline or not getCharacter()
            end,
        }
        local ok, result = pcall(job.run, context)
        if ok and result and job.keepsPosition then
            scheduler.origin = nil
        end
        if job.preempted and not job.requeued then
            job.requeued = true
            job.cancelled = false
            job.preempted = false
            table.insert(scheduler.queue, job)
        end
    end

    local function restoreOrigin()
        local origin = scheduler.origin
        scheduler.origin = nil
        scheduler.pendingRestore = false
        if origin and getCharacter() then
            moveTo(origin.Position, {cframe = origin, isCancelled = function()
                return unloaded
            end})
        end
    end

    local function schedulerTick()
        if scheduler.current then
            return
        end
        local job = pickJob()
        if not job then
            if scheduler.busy then
                scheduler.busy = false
                scheduler.pendingRestore = scheduler.origin ~= nil
            end
            if scheduler.pendingRestore and next(scheduler.holders) == nil then
                restoreOrigin()
            end
            return
        end
        if not scheduler.busy then
            scheduler.busy = true
            local _, _, rootPart = getCharacter()
            if rootPart and not scheduler.origin then
                scheduler.origin = rootPart.CFrame
            end
        end
        scheduler.current = job
        runJob(job)
        scheduler.current = nil
    end

    local characterController = {requests = {}, originals = {}}

    local function registerProperty(owner, property, value)
        characterController.requests[property] = characterController.requests[property] or {}
        characterController.requests[property][owner] = value
    end

    local function unregisterProperty(owner, property)
        local owners = characterController.requests[property]
        if owners then
            owners[owner] = nil
        end
    end

    local function applyCharacterProperties()
        local _, humanoid = getCharacter()
        if not humanoid then
            return
        end
        for _, property in ipairs({"WalkSpeed", "JumpHeight"}) do
            local best = nil
            for _, value in pairs(characterController.requests[property] or {}) do
                best = best and math.max(best, value) or value
            end
            if best ~= nil then
                if characterController.originals[property] == nil then
                    characterController.originals[property] = humanoid[property]
                end
                if humanoid[property] ~= best then
                    humanoid[property] = best
                end
            elseif characterController.originals[property] ~= nil then
                humanoid[property] = characterController.originals[property]
                characterController.originals[property] = nil
            end
        end
    end

    local function clearCharacterRequests()
        characterController.requests = {}
        applyCharacterProperties()
    end

    local function getMarker()
        if markerPart and markerPart.Parent ~= nil then
            return markerPart
        end
        if not markerPart then
            markerPart = Instance.new("Part")
            markerPart.Name = "DestinationMarker"
            markerPart.Shape = Enum.PartType.Ball
            markerPart.Size = Vector3.new(1.4, 1.4, 1.4)
            markerPart.Anchored = true
            markerPart.CanCollide = false
            markerPart.CanQuery = false
            markerPart.CanTouch = false
            markerPart.Material = Enum.Material.Neon
            markerPart.Color = Color3.fromRGB(0, 150, 170)
            markerPart.Transparency = 0.2
        end
        return markerPart
    end

    local function showMarker(position)
        if not State.ShowMarker then
            return
        end
        local marker = getMarker()
        marker.Position = position
        marker.Parent = Workspace
    end

    local function hideMarker()
        if markerPart then
            markerPart.Parent = nil
        end
    end

    local function submitManualMove(owner, priority, position)
        showMarker(position)
        return submitJob({
            owner = owner,
            target = "destination",
            priority = priority,
            timeout = State.MoveTimeout + 15,
            keepsPosition = true,
            run = function(context)
                local ok = moveTo(position, {isCancelled = context.isCancelled})
                hideMarker()
                return ok
            end,
        })
    end

    GameData.Goals[1].IsUnmet = Formulas.IsTradeSystemLocked

    local function updateStatus()
        if not statusParagraph then
            return
        end
        local currentJob = scheduler.current
        statusParagraph:SetContent(table.concat({
            "Activity: " .. currentActivity,
            "Training Active: " .. tostring(trainingActive),
            "Fight Active: " .. tostring(fightActive),
            "Queued Jobs: " .. tostring(#scheduler.queue),
            "Current Job: " .. (currentJob and currentJob.owner or "None"),
            "Movement Method: " .. State.MovementMethod,
        }, "\n"))
    end

    local function desiredActivity()
        local wantTrain = State.AutoTrain or State.AutoProgress
        local wantFight = State.AutoFight or State.AutoProgress
        if wantTrain and wantFight then
            local cycle = State.TrainPhase + State.FightPhase
            local position = (os.clock() - cycleStart) % cycle
            return position < State.TrainPhase and "Train" or "Fight"
        end
        if wantTrain then
            return "Train"
        end
        if wantFight then
            return "Fight"
        end
        return "None"
    end

    local function stopTraining()
        if trainingActive or scheduler.holders.AutoTrain then
            callRemote("StopTrainEvent")
            callRemote("AutoTrainStop", localPlayer)
        end
        trainingActive = false
        scheduler.holders.AutoTrain = nil
        removeJobsByOwner("AutoTrain")
        cancelCurrentIfOwner("AutoTrain")
    end

    local transitionBusy = false

    local function transitionTo(newActivity)
        if transitionBusy or newActivity == currentActivity then
            return
        end
        transitionBusy = true
        local previous = currentActivity
        currentActivity = newActivity
        pcall(function()
            if previous == "Train" then
                stopTraining()
            end
            if previous == "Fight" then
                callRemote("AutoFightStop")
                fightActive = false
            end
            if newActivity == "Fight" then
                local area = GameData.Areas[State.SelectedArea]
                if area and area.StartsUnlocked then
                    callRemote("AutoFightStart", State.SelectedArea)
                    fightActive = true
                else
                    notifyThrottled("area_unverified", "Auto Fight", "Unverified: needs more data", 6)
                end
            end
        end)
        transitionBusy = false
    end

    local function maintainTrain()
        local treadmillId = State.SelectedTreadmill
        local entry = GameData.Treadmills[treadmillId]
        if not entry or not entry.StartsOwned then
            notifyThrottled("treadmill_unverified", "Auto Train", "Unverified: needs more data", 6)
            return
        end
        local character = getCharacter()
        if not character then
            trainingActive = false
            return
        end
        local attribute = character:GetAttribute("IsTraining")
        if attribute == true then
            trainingActive = true
            scheduler.holders.AutoTrain = true
            return
        end
        if trainingActive and (attribute == nil or os.clock() - trainFiredAt < 6) then
            return
        end
        local position = getTreadmillPosition(treadmillId)
        if not position then
            notifyThrottled("treadmill_missing", "Auto Train", "Treadmill not found in workspace", 6)
            return
        end
        trainingActive = false
        submitJob({
            owner = "AutoTrain",
            target = treadmillId,
            priority = chainPriority("Train"),
            timeout = State.MoveTimeout + 15,
            run = function(context)
                if not moveTo(position, {isCancelled = context.isCancelled}) or context.isCancelled() then
                    return false
                end
                callRemote("StartTrainEvent", treadmillId)
                callRemote("AutoTrainStart", treadmillId)
                callRemote("RunTrain", treadmillId)
                trainingActive = true
                trainFiredAt = os.clock()
                scheduler.holders.AutoTrain = true
                return true
            end,
        })
    end

    local function maintainFight()
        if fightActive then
            return
        end
        local area = GameData.Areas[State.SelectedArea]
        if area and area.StartsUnlocked then
            callRemote("AutoFightStart", State.SelectedArea)
            fightActive = true
        end
    end

    local function activityTick()
        transitionTo(desiredActivity())
        if currentActivity == "Train" then
            maintainTrain()
        elseif currentActivity == "Fight" then
            maintainFight()
        end
        updateStatus()
    end

    local activityLoopRunning = false

    local function refreshActivityLoop()
        local wantAny = State.AutoTrain or State.AutoFight or State.AutoProgress
        setLoop("ActivityController", wantAny, function()
            return intervalFor(State.LoopDelay, "StartTrainEvent", "AutoFightStart")
        end, activityTick)
        if wantAny then
            if not activityLoopRunning then
                activityLoopRunning = true
                cycleStart = os.clock()
            end
        else
            activityLoopRunning = false
            task.spawn(function()
                for _ = 1, 20 do
                    transitionTo("None")
                    if currentActivity == "None" and not transitionBusy then
                        break
                    end
                    task.wait(0.25)
                end
                updateStatus()
            end)
        end
    end

    local function findStatValue(items, key)
        for _, item in ipairs(items) do
            if type(item.Value) == "number" and string.find(item.Name, key, 1, true) then
                return item.Value
            end
        end
        return nil
    end

    local function computeNextGoal(items)
        for _, goal in ipairs(GameData.Goals) do
            local current = findStatValue(items, goal.Stat)
            if current ~= nil then
                local unmet = current < goal.Target
                if goal.IsUnmet then
                    unmet = goal.IsUnmet(current)
                end
                if unmet then
                    return table.concat({
                        "Goal: " .. goal.Name,
                        "Current: " .. formatNumber(current),
                        "Required: " .. formatNumber(goal.Target),
                        "Remaining: " .. formatNumber(goal.Target - current),
                    }, "\n")
                end
            end
        end
        return "No verified goal remaining. Rebirth and area requirements need more data."
    end

    local function sortedLines(entries)
        table.sort(entries, function(left, right)
            return left.Name < right.Name
        end)
        local lines = {}
        for _, entry in ipairs(entries) do
            lines[#lines + 1] = entry.Name .. ": " .. valueToText(entry.Value)
        end
        return lines
    end

    local function rebuildStatistics()
        local statEntries = {}
        local folder = localPlayer:FindFirstChild("leaderstats")
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                local ok, value = pcall(function()
                    return child.Value
                end)
                if ok then
                    statEntries[#statEntries + 1] = {Name = child.Name, Value = value}
                end
            end
        end
        local attributeEntries = {}
        for name, value in pairs(localPlayer:GetAttributes()) do
            attributeEntries[#attributeEntries + 1] = {Name = name, Value = value}
        end
        local statLines = sortedLines(statEntries)
        local attributeLines = sortedLines(attributeEntries)
        if leaderParagraph then
            leaderParagraph:SetContent(#statLines > 0 and table.concat(statLines, "\n") or "No data")
        end
        if attributeParagraph then
            attributeParagraph:SetContent(#attributeLines > 0 and table.concat(attributeLines, "\n") or "No data")
        end
        if nextGoalParagraph then
            nextGoalParagraph:SetContent(computeNextGoal(statEntries))
        end
    end

    local function markDirty()
        statDirty = true
    end

    local function statisticsTick()
        if statDirty then
            statDirty = false
            rebuildStatistics()
        end
    end

    local function bindLeaderstats(folder)
        if folder == statsFolder then
            return
        end
        for _, statConnection in ipairs(statConnections) do
            pcall(function()
                statConnection:Disconnect()
            end)
        end
        statConnections = {}
        statsFolder = folder
        local function watch(child)
            if child:IsA("ValueBase") then
                statConnections[#statConnections + 1] = child.Changed:Connect(markDirty)
            end
        end
        for _, child in ipairs(folder:GetChildren()) do
            watch(child)
        end
        statConnections[#statConnections + 1] = folder.ChildAdded:Connect(function(child)
            watch(child)
            markDirty()
        end)
        statConnections[#statConnections + 1] = folder.ChildRemoved:Connect(markDirty)
        markDirty()
    end

    local function startCoreLoops()
        setLoop("MovementScheduler", true, function()
            return 0.1
        end, schedulerTick)
        setLoop("CharacterController", true, function()
            return 0.25
        end, applyCharacterProperties)
        setLoop("StatisticsRefresh", true, function()
            return 0.75
        end, statisticsTick)
    end

    local function setAntiAfk(state)
        if idleConn then
            idleConn:Disconnect()
            idleConn = nil
        end
        if state then
            idleConn = localPlayer.Idled:Connect(function()
                pcall(function()
                    local virtualUser = game:GetService("VirtualUser")
                    virtualUser:CaptureController()
                    virtualUser:ClickButton2(Vector2.new())
                end)
            end)
        end
    end

    local function stopAll()
        for _, toggle in ipairs(toggleObjects) do
            pcall(function()
                toggle.Set(false)
            end)
        end
        scheduler.queue = {}
        if scheduler.current then
            scheduler.current.cancelled = true
        end
        clearCharacterRequests()
        hideMarker()
        for name in pairs(generation) do
            generation[name] = generation[name] + 1
        end
        startCoreLoops()
        task.spawn(function()
            for _ = 1, 20 do
                transitionTo("None")
                if currentActivity == "None" and not transitionBusy then
                    break
                end
                task.wait(0.25)
            end
            updateStatus()
        end)
    end

    local function unload()
        unloaded = true
        for name in pairs(generation) do
            generation[name] = generation[name] + 1
        end
        scheduler.queue = {}
        if scheduler.current then
            scheduler.current.cancelled = true
        end
        cancelTween()
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        for _, statConnection in ipairs(statConnections) do
            pcall(function()
                statConnection:Disconnect()
            end)
        end
        if idleConn then
            pcall(function()
                idleConn:Disconnect()
            end)
            idleConn = nil
        end
        clearCharacterRequests()
        if markerPart then
            markerPart:Destroy()
            markerPart = nil
        end
        if trainingActive then
            task.spawn(function()
                local stopTrain = getRemote("StopTrainEvent")
                if stopTrain then
                    fire(stopTrain)
                end
                local stopAuto = getRemote("AutoTrainStop")
                if stopAuto then
                    fire(stopAuto, localPlayer)
                end
            end)
        end
        if fightActive then
            task.spawn(function()
                local stopFight = getRemote("AutoFightStop")
                if stopFight then
                    fire(stopFight)
                end
            end)
        end
    end

    for key in pairs(RemoteSchema) do
        getRemote(key)
    end

    local function healthCheck()
        local keys = {}
        for key in pairs(RemoteSchema) do
            keys[#keys + 1] = key
        end
        table.sort(keys)
        local found = 0
        local missing = {}
        for _, key in ipairs(keys) do
            if getRemote(key) then
                found += 1
            else
                missing[#missing + 1] = RemoteSchema[key].name
            end
        end
        local text = string.format("Remotes found: %d, missing: %d", found, #missing)
        if #missing > 0 then
            local names = {}
            for index = 1, math.min(3, #missing) do
                names[index] = missing[index]
            end
            text = text .. " (" .. table.concat(names, ", ") .. ")"
        end
        notify("Startup Check", text, 5)
    end

    connections[#connections + 1] = localPlayer.CharacterAdded:Connect(function()
        trainingActive = false
        scheduler.holders = {}
        scheduler.origin = nil
        scheduler.pendingRestore = false
        characterController.originals = {}
        cancelTween()
        markDirty()
    end)

    connections[#connections + 1] = localPlayer.AttributeChanged:Connect(markDirty)

    connections[#connections + 1] = localPlayer.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then
            bindLeaderstats(child)
        end
    end)

    task.spawn(function()
        local folder = localPlayer:WaitForChild("leaderstats", 10)
        if folder and not unloaded then
            bindLeaderstats(folder)
        end
    end)

    connections[#connections + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or unloaded or not State.ClickDestination then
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
        local limit = 100000
        if not result
            or result.Position.Y < Workspace.FallenPartsDestroyHeight + 10
            or math.abs(result.Position.X) > limit
            or math.abs(result.Position.Z) > limit then
            notifyThrottled("no_destination", "Click Destination", "No valid destination", 4)
            return
        end
        local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
        submitManualMove("ManualClick", PRIORITY_MANUAL_CLICK, destination)
    end)

    startCoreLoops()
    healthCheck()

    local tabs = {}

    local function newTab(name)
        local tab = Window:CreateTab(name, 4483362458)
        tabs[name] = tab
        return tab
    end

    local function addToggle(tab, config)
        local object = tab:CreateToggle(config)
        toggleObjects[#toggleObjects + 1] = object
        return object
    end

    local function confirmThen(title, message, confirmText, action)
        Gui:ConfirmationAction({
            Title = title,
            Message = message,
            ConfirmText = confirmText,
            CancelText = "Cancel",
            OnConfirm = function()
                task.spawn(action)
            end,
        })
    end

    local statisticsTab = newTab("Statistics")
    local _, _, _, leaderController = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
    leaderParagraph = leaderController
    local _, _, _, attributeController = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
    attributeParagraph = attributeController

    local treadmillOptions = {}
    for index = 1, 12 do
        treadmillOptions[#treadmillOptions + 1] = "Treadmill_1_" .. index
    end
    treadmillOptions[#treadmillOptions + 1] = "Treadmill_VIP"

    local farmTab = newTab("Auto Farm")
    farmTab:CreateSection({Name = "Automation", Description = "Train and fight loops"})
    addToggle(farmTab, {
        Name = "Auto Progress",
        Description = "Master switch: cycles training and fighting using the phase lengths below.",
        Flag = "TW_AutoProgress",
        CurrentValue = false,
        Callback = function(state)
            State.AutoProgress = state
            refreshActivityLoop()
        end,
    })
    addToggle(farmTab, {
        Name = "Auto Train",
        Description = "Moves to the selected treadmill and starts server side auto training.",
        Flag = "TW_AutoTrain",
        CurrentValue = false,
        Callback = function(state)
            State.AutoTrain = state
            refreshActivityLoop()
        end,
    })
    addToggle(farmTab, {
        Name = "Auto Fight",
        Description = "Starts server side auto fight in the selected area.",
        Flag = "TW_AutoFight",
        CurrentValue = false,
        Callback = function(state)
            State.AutoFight = state
            refreshActivityLoop()
        end,
    })
    farmTab:CreateSection({Name = "Targets", Description = "Treadmill and area choices"})
    farmTab:CreateDropdown({
        Name = "Treadmill",
        Description = "Only Treadmill_1_1 is verified as owned at start; others need more data.",
        Options = treadmillOptions,
        CurrentOption = "Treadmill_1_1",
        Flag = "TW_Treadmill",
        Callback = function(option)
            State.SelectedTreadmill = option
        end,
    })
    farmTab:CreateDropdown({
        Name = "Fight Area",
        Description = "Only Area_1 is verified as unlocked at start; others need more data.",
        Options = {"Area_1", "Area_2", "Area_Jurassic"},
        CurrentOption = "Area_1",
        Flag = "TW_FightArea",
        Callback = function(option)
            State.SelectedArea = option
        end,
    })
    farmTab:CreateSection({Name = "Timing", Description = "Loop delay and phase lengths"})
    farmTab:CreateSlider({
        Name = "Loop Delay",
        Description = "Seconds between automation checks. Never below the remote minimum interval.",
        Range = {0.5, 10},
        Increment = 0.5,
        CurrentValue = 1,
        Suffix = "s",
        Flag = "TW_LoopDelay",
        Callback = function(value)
            State.LoopDelay = value
        end,
    })
    farmTab:CreateSlider({
        Name = "Train Phase",
        Description = "Seconds spent training per cycle when train and fight both run.",
        Range = {30, 600},
        Increment = 10,
        CurrentValue = State.TrainPhase,
        Suffix = "s",
        Flag = "TW_TrainPhase",
        Callback = function(value)
            State.TrainPhase = value
        end,
    })
    farmTab:CreateSlider({
        Name = "Fight Phase",
        Description = "Seconds spent fighting per cycle. Default is contest duration plus prepare time.",
        Range = {30, 600},
        Increment = 5,
        CurrentValue = State.FightPhase,
        Suffix = "s",
        Flag = "TW_FightPhase",
        Callback = function(value)
            State.FightPhase = value
        end,
    })
    farmTab:CreateSection({Name = "Contest", Description = "Manual contest actions"})
    farmTab:CreateButton({
        Name = "Join Contest",
        Description = "Joins the contest in the selected area once.",
        Interact = "Join",
        Callback = debounced("JoinContest", function()
            local area = GameData.Areas[State.SelectedArea]
            if area and area.StartsUnlocked then
                callRemote("JoinContest", State.SelectedArea)
            else
                notifyThrottled("join_unverified", "Join Contest", "Unverified: needs more data", 4)
            end
        end),
    })
    farmTab:CreateButton({
        Name = "Quit Contest",
        Description = "Quits the contest in the selected area once.",
        Interact = "Quit",
        Callback = debounced("QuitContest", function()
            local area = GameData.Areas[State.SelectedArea]
            if area and area.StartsUnlocked then
                callRemote("QuitContestEvent", State.SelectedArea)
            else
                notifyThrottled("quit_unverified", "Quit Contest", "Unverified: needs more data", 4)
            end
        end),
    })
    farmTab:CreateSection({Name = "Status", Description = "Live automation state"})
    local _, _, _, statusController = farmTab:CreateParagraph({Title = "Automation Status", Content = "No data"})
    statusParagraph = statusController

    local progressTab = newTab("Rebirth and Progress")
    local _, _, _, goalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
    nextGoalParagraph = goalController
    progressTab:CreateButton({
        Name = "Rebirth",
        Description = "Rebirth requirement data was not provided, so this only reports its status.",
        Interact = "Check",
        Callback = function()
            notifyUnverified("Rebirth")
        end,
    })

    local rewardsTab = newTab("Rewards")
    rewardsTab:CreateSection({Name = "Daily Reward", Description = "Claim one daily slot"})
    rewardsTab:CreateDropdown({
        Name = "Daily Slot",
        Description = "Daily reward slot from 1 to 7.",
        Options = {"1", "2", "3", "4", "5", "6", "7"},
        CurrentOption = "1",
        Flag = "TW_DailySlot",
        Callback = function(option)
            State.SelectedDailyReward = tonumber(option) or 1
        end,
    })
    rewardsTab:CreateButton({
        Name = "Claim Daily Reward",
        Description = "Claims the selected daily slot. The server rejects it if it is not ready.",
        Interact = "Claim",
        Callback = debounced("ClaimDaily", function()
            callRemote("ClaimDailyReward", State.SelectedDailyReward)
        end),
    })
    rewardsTab:CreateSection({Name = "Online Reward", Description = "Claim one online slot"})
    local onlineOptions = {}
    for index = 1, #GameData.OnlineRewardTimes do
        onlineOptions[index] = tostring(index)
    end
    rewardsTab:CreateDropdown({
        Name = "Online Slot",
        Description = "Online reward slot from 1 to 12.",
        Options = onlineOptions,
        CurrentOption = "1",
        Flag = "TW_OnlineSlot",
        Callback = function(option)
            State.SelectedOnlineReward = tonumber(option) or 1
        end,
    })
    rewardsTab:CreateButton({
        Name = "Claim Online Reward",
        Description = "Claims the selected online slot. The server rejects it if it is not ready.",
        Interact = "Claim",
        Callback = debounced("ClaimOnline", function()
            callRemote("ClaimOnlineReward", State.SelectedOnlineReward)
        end),
    })
    rewardsTab:CreateSection({Name = "Spinning Wheel", Description = "One spin request"})
    rewardsTab:CreateButton({
        Name = "Spin Wheel",
        Description = "Requests one spin. The server rejects it if the wheel is on cooldown.",
        Interact = "Spin",
        Callback = debounced("StartSpin", function()
            local ok = callRemote("StartSpin")
            if ok then
                notifyThrottled("spin_sent", "Spinning Wheel", "Spin requested", 3)
            end
        end),
    })
    rewardsTab:CreateSection({Name = "Codes", Description = "Redeem codes"})
    rewardsTab:CreateInput({
        Name = "Code",
        Description = "Type a code to redeem.",
        PlaceholderText = "Enter code",
        CurrentValue = "",
        Flag = "TW_CodeText",
        Callback = function(text)
            State.CodeText = text
        end,
    })
    rewardsTab:CreateButton({
        Name = "Redeem Code",
        Description = "Redeems the typed code.",
        Interact = "Redeem",
        Callback = debounced("RedeemCode", function()
            if State.CodeText == "" then
                notifyThrottled("code_empty", "Codes", "Enter a code first", 3)
                return
            end
            local ok, result = callRemote("RedeemItem", State.CodeText)
            if ok then
                local kind = type(result)
                if kind == "string" or kind == "boolean" or kind == "number" then
                    notify("Codes", tostring(result), 3)
                else
                    notify("Codes", "Request sent", 3)
                end
            end
        end),
    })
    rewardsTab:CreateButton({
        Name = "Redeem Seen Codes",
        Description = "Redeems the codes seen in the captured remote log.",
        Interact = "Redeem",
        Callback = debounced("RedeemSeen", function()
            for _, code in ipairs(GameData.SpyObserved.Codes) do
                local ok, result = callRemote("RedeemItem", code)
                if ok then
                    local kind = type(result)
                    local text = (kind == "string" or kind == "boolean" or kind == "number") and tostring(result) or "Request sent"
                    notify("Code " .. code, text, 3)
                end
            end
        end),
    })
    rewardsTab:CreateSection({Name = "Potions", Description = "Use one potion"})
    rewardsTab:CreateDropdown({
        Name = "Potion",
        Description = "Potion to use.",
        Options = GameData.PotionList,
        CurrentOption = GameData.PotionList[1],
        Flag = "TW_Potion",
        Callback = function(option)
            State.SelectedPotion = option
        end,
    })
    rewardsTab:CreateButton({
        Name = "Use Potion",
        Description = "Uses the selected potion after confirmation.",
        Interact = "Use",
        Callback = function()
            local potionId = State.SelectedPotion
            confirmThen("Use Potion", "Use " .. potionId .. " now?", "Use", function()
                callRemote("UsePotion", potionId)
            end)
        end,
    })

    local shopTab = newTab("Shop and Eggs")
    shopTab:CreateSection({Name = "Pets", Description = "Verified pet actions"})
    shopTab:CreateButton({
        Name = "Equip Best Pets",
        Description = "Asks the server to equip the best pets.",
        Interact = "Equip",
        Callback = debounced("EquipBestPets", function()
            callRemote("EquipBestPets")
        end),
    })
    shopTab:CreateButton({
        Name = "Unequip All Pets",
        Description = "Unequips every pet after confirmation.",
        Interact = "Unequip",
        Callback = function()
            confirmThen("Unequip All Pets", "Unequip every equipped pet?", "Unequip", function()
                callRemote("UnequipAllPets")
            end)
        end,
    })
    shopTab:CreateButton({
        Name = "Enlarge All Pets",
        Description = "Enlarges every eligible pet after confirmation. This may be irreversible.",
        Interact = "Enlarge",
        Callback = function()
            confirmThen("Enlarge All Pets", "Enlarge all eligible pets? This may be irreversible.", "Enlarge", function()
                callRemote("EnlargeAllPets")
            end)
        end,
    })
    shopTab:CreateSection({Name = "Needs More Data", Description = "Prices and requirements were not provided"})
    local notifyOnlyButtons = {
        {Name = "Hatch Egg", Key = "Hatch"},
        {Name = "Buy Trail", Key = "BuyTrailEvent"},
        {Name = "Unlock Engine", Key = "UnlockEngine"},
        {Name = "Upgrade Engine", Key = "UpgradeEngine"},
        {Name = "Unlock Partner", Key = "UnlockPrincess"},
        {Name = "Unlock Boat", Key = "UnlockBoatEvent"},
    }
    for _, item in ipairs(notifyOnlyButtons) do
        shopTab:CreateButton({
            Name = item.Name,
            Description = "Price or requirement data was not provided, so this only reports its status.",
            Interact = "Check",
            Callback = function()
                notifyUnverified(item.Key)
            end,
        })
    end

    local teleportTab = newTab("Teleport")
    local locationOptions = {}
    for label in pairs(GameData.Locations) do
        locationOptions[#locationOptions + 1] = label
    end
    table.sort(locationOptions)
    teleportTab:CreateSection({Name = "Movement", Description = "Method and tuning"})
    teleportTab:CreateDropdown({
        Name = "Movement Method",
        Description = "How every movement job travels: instant, tween or walking.",
        Options = {"Teleport", "Tween", "Click To Move"},
        CurrentOption = "Teleport",
        Flag = "TW_MoveMethod",
        Callback = function(option)
            State.MovementMethod = option
        end,
    })
    teleportTab:CreateToggle({
        Name = "Use Pathfinding",
        Description = "Uses pathfinding waypoints when the method is Click To Move.",
        Flag = "TW_UsePathfinding",
        CurrentValue = false,
        Callback = function(state)
            State.UsePathfinding = state
        end,
    })
    teleportTab:CreateSlider({
        Name = "Tween Speed",
        Description = "Studs per second for the Tween method.",
        Range = {20, 300},
        Increment = 5,
        CurrentValue = State.TweenSpeed,
        Flag = "TW_TweenSpeed",
        Callback = function(value)
            State.TweenSpeed = value
        end,
    })
    teleportTab:CreateSlider({
        Name = "Arrival Distance",
        Description = "Studs from the destination that count as arrived.",
        Range = {2, 20},
        Increment = 1,
        CurrentValue = State.ArrivalDistance,
        Flag = "TW_ArrivalDistance",
        Callback = function(value)
            State.ArrivalDistance = value
        end,
    })
    teleportTab:CreateSlider({
        Name = "Move Timeout",
        Description = "Seconds before a movement attempt gives up.",
        Range = {3, 60},
        Increment = 1,
        CurrentValue = State.MoveTimeout,
        Suffix = "s",
        Flag = "TW_MoveTimeout",
        Callback = function(value)
            State.MoveTimeout = value
        end,
    })
    teleportTab:CreateSection({Name = "Click Destination", Description = "Click or tap to move"})
    addToggle(teleportTab, {
        Name = "Click Destination",
        Description = "When ON the next screen click or tap sets a destination. Off by default.",
        Flag = "TW_ClickDestination",
        CurrentValue = false,
        Callback = function(state)
            State.ClickDestination = state
            if not state then
                removeJobsByOwner("ManualClick")
                cancelCurrentIfOwner("ManualClick")
                hideMarker()
            end
        end,
    })
    teleportTab:CreateToggle({
        Name = "Show Destination Marker",
        Description = "Shows a neon marker at the destination while moving.",
        Flag = "TW_ShowMarker",
        CurrentValue = true,
        Callback = function(state)
            State.ShowMarker = state
            if not state then
                hideMarker()
            end
        end,
    })
    teleportTab:CreateSection({Name = "Targets", Description = "Known locations"})
    teleportTab:CreateDropdown({
        Name = "Teleport Target",
        Description = "Location from the workspace paths found in the game files.",
        Options = locationOptions,
        CurrentOption = "Area Spawn Point",
        Flag = "TW_TeleportTarget",
        Callback = function(option)
            State.SelectedLocation = option
        end,
    })
    teleportTab:CreateButton({
        Name = "Move To Selected",
        Description = "Moves to the selected target using the selected movement method.",
        Interact = "Move",
        Callback = debounced("MoveToSelected", function()
            local position = getLocationPosition(State.SelectedLocation)
            if not position then
                notifyThrottled("location_missing", "Teleport", "Target not found in workspace", 4)
                return
            end
            submitManualMove("ManualMove", PRIORITY_MANUAL_MOVE, position)
        end),
    })
    teleportTab:CreateButton({
        Name = "Cancel Movement",
        Description = "Cancels the manual click job and the current manual movement.",
        Interact = "Cancel",
        Callback = function()
            removeJobsByOwner("ManualClick")
            removeJobsByOwner("ManualMove")
            cancelCurrentIfOwner("ManualClick")
            cancelCurrentIfOwner("ManualMove")
            hideMarker()
        end,
    })

    local utilsTab = newTab("Utils")
    utilsTab:CreateSection({Name = "General", Description = "Safety and control"})
    addToggle(utilsTab, {
        Name = "Anti AFK",
        Description = "Prevents the idle kick by simulating input when the game reports idle.",
        Flag = "TW_AntiAfk",
        CurrentValue = false,
        Callback = function(state)
            setAntiAfk(state)
        end,
    })
    utilsTab:CreateButton({
        Name = "Stop All Automation",
        Description = "Turns off every automation toggle and clears queued movement jobs.",
        Interact = "Stop",
        Callback = function()
            stopAll()
        end,
    })
    utilsTab:CreateSection({Name = "Game Settings", Description = "Mirrors in game settings"})
    local settingToggles = {
        {Name = "Music", Id = GameData.SettingsId.MUSIC, Default = true, Flag = "TW_SettingMusic"},
        {Name = "Global Message", Id = GameData.SettingsId.GLOBAL_MESSAGE, Default = true, Flag = "TW_SettingGlobalMessage"},
    }
    for _, item in ipairs(settingToggles) do
        utilsTab:CreateToggle({
            Name = item.Name,
            Description = "Sends the " .. item.Id .. " setting to the server when you change it.",
            Flag = item.Flag,
            CurrentValue = item.Default,
            Callback = function(state)
                if constructing then
                    return
                end
                task.spawn(function()
                    callRemote("ChangeSetting", item.Id, state)
                end)
            end,
        })
    end

    local experimentalTab = newTab("Experimental")
    experimentalTab:CreateSection({Name = "Character", Description = "May desync or be reset by the server"})
    addToggle(experimentalTab, {
        Name = "Walk Speed",
        Description = "Warning: the server may overwrite walk speed and cause rubber banding.",
        Flag = "TW_WalkSpeedEnabled",
        CurrentValue = false,
        Callback = function(state)
            State.WalkSpeedEnabled = state
            if state then
                registerProperty("WalkSpeed", "WalkSpeed", State.WalkSpeedValue)
            else
                unregisterProperty("WalkSpeed", "WalkSpeed")
            end
        end,
    })
    experimentalTab:CreateSlider({
        Name = "Walk Speed Value",
        Description = "Walk speed applied while the toggle is ON.",
        Range = {16, 200},
        Increment = 2,
        CurrentValue = State.WalkSpeedValue,
        Flag = "TW_WalkSpeedValue",
        Callback = function(value)
            State.WalkSpeedValue = value
            if State.WalkSpeedEnabled then
                registerProperty("WalkSpeed", "WalkSpeed", value)
            end
        end,
    })
    addToggle(experimentalTab, {
        Name = "Jump Height",
        Description = "Warning: the server may overwrite jump height.",
        Flag = "TW_JumpHeightEnabled",
        CurrentValue = false,
        Callback = function(state)
            State.JumpHeightEnabled = state
            if state then
                registerProperty("JumpHeight", "JumpHeight", State.JumpHeightValue)
            else
                unregisterProperty("JumpHeight", "JumpHeight")
            end
        end,
    })
    experimentalTab:CreateSlider({
        Name = "Jump Height Value",
        Description = "Jump height applied while the toggle is ON. The game default is the minimum.",
        Range = {GameData.Limits.DEFAULT_JUMP_HEIGHT, 100},
        Increment = 1,
        CurrentValue = State.JumpHeightValue,
        Flag = "TW_JumpHeightValue",
        Callback = function(value)
            State.JumpHeightValue = value
            if State.JumpHeightEnabled then
                registerProperty("JumpHeight", "JumpHeight", value)
            end
        end,
    })
    experimentalTab:CreateSection({Name = "Needs More Data", Description = "Argument meaning or state was not verified"})
    local experimentalNotify = {
        {Name = "Collect Win Gate", Key = "GetWinsEvent"},
        {Name = "Claim Achievement", Key = "ClaimAchievementEvent"},
        {Name = "Complete Tutorial Step", Key = "CompleteTutorialStep"},
    }
    for _, item in ipairs(experimentalNotify) do
        experimentalTab:CreateButton({
            Name = item.Name,
            Description = "Warning: argument meaning is only partly verified, so this only reports its status.",
            Interact = "Check",
            Callback = function()
                notifyUnverified(item.Key)
            end,
        })
    end

    task.defer(function()
        constructing = false
    end)

    return {Tabs = tabs, Unload = unload}
end

return Framework