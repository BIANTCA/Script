local Framework = {}

function Framework.AddScript(Window, Gui)
 local Players = game:GetService("Players")
 local ReplicatedStorage = game:GetService("ReplicatedStorage")
 local RunService = game:GetService("RunService")
 local UserInputService = game:GetService("UserInputService")
 local TweenService = game:GetService("TweenService")
 local PathfindingService = game:GetService("PathfindingService")
 local Workspace = game:GetService("Workspace")
 local LocalPlayer = Players.LocalPlayer

 local connections = {}
 local statConnections = {}
 local generation = {}
 local loopActive = {}
 local automationToggles = {}
 local notifiedAt = {}
 local lastFireClock = {}
 local remotes = {}
 local statsLeaderController = nil
 local statsAttributeController = nil
 local nextGoalController = nil
 local leaderstatsFolder = nil

 local GameData = {}
 GameData.Inferred = {}
 GameData.Areas = {
  AreaCount = 15,
  ThrowLineX = 152,
  EndX = 4040,
  CannonsPerArea = 4,
  CrackLevels = 3,
  Folders = {"Area1_Plains", "Area2_Savanna", "Area3_Desert", "Area4_Jungle", "Area5_Ocean", "Area6_Taiga", "Area7_Snow", "Area8_Mountains", "Area9_CherryGrove", "Area10_Mushroom", "Area11_Volcano", "Area12_CloudKingdom", "Area13_ParadiseIsles", "Area14_NeonCyberCity", "Area15_StarfallGalaxy"},
  Short = {"Plains", "Savanna", "Desert", "Jungle", "Ocean", "Taiga", "Snow", "Mountains", "CherryGrove", "Mushroom", "Volcano", "CloudKingdom", "ParadiseIsles", "NeonCyberCity", "StarfallGalaxy"},
  BallsPerArea = {3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4},
  CannonsInArea = {4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5},
  StartX = {152, 392, 632, 872, 1112, 1352, 1592, 1832, 2072, 2312, 2600, 2888, 3176, 3464, 3752},
  SectionLength = {80, 80, 80, 80, 80, 80, 80, 80, 80, 96, 96, 96, 96, 96, 96},
  ShaftFloors = {3, 3, 4, 4, 4, 5, 5, 5, 6, 6, 6, 6, 6, 6, 6},
  FloorCuts = {{0.15, 0.55}},
 }
 GameData.Power = {
  From = {1, 50, 250, 750, 1750, 3500, 6000, 10000, 15000, 22000, 33000, 48000, 68000, 96000, 136000},
  To = {50, 250, 750, 1750, 3500, 6000, 10000, 15000, 22000, 33000, 48000, 68000, 96000, 136000, 192000},
  Steps = {{Level = 1, Power = 1, Step = 1}, {Level = 50, Power = 50, Step = 2}, {Level = 150, Power = 250, Step = 5}},
  PerLevel = 5,
  OldMaxLevel = 38400,
  LevelOffset = 100,
  MeterMax = 0.2,
  VoidMeterMax = 0.3,
 }
 GameData.XP = {
  Base = 12,
  AreaGrowth = 1.2,
  Old = {Base = 8, AreaGrowth = 1},
  RampFrom = 1,
  RampTo = 4,
  Knots = {{1, 1}, {10, 4}, {50, 8}, {150, 12}, {350, 16}, {700, 20}, {1200, 24}, {2000, 28}, {3000, 32}, {4400, 36}, {6600, 40}, {9600, 40}, {13600, 44}, {19200, 48}, {27200, 52}, {38400, 56}},
  GainsPerSecondCap = 4,
  EarlyGrowth = 1.3,
  Shape = {{0, 8}, {1, 7}, {1.5, 2.452}, {2.5, 0.3592}, {3.5, 0.1407}, {4.5, 0.2049}, {5.5, 0.2683}, {6.5, 0.166}, {7.5, 0.2616}, {8.5, 0.2124}, {9.5, 0.1162}, {10.5, 0.2957}, {11.5, 3.406}, {12.5, 0.718}, {13, 0.718}, {13.5, 1.11}, {14, 1.11}, {14.5, 1.36}, {15, 1.36}},
  CostMult = 0.75,
  SavannaMult = 0.95,
  TrainingPassMult = 2,
  EarlyXPSteps = {{5, 9}, {10, 10}, {15, 10}, {20, 10}, {30, 10}},
 }
 GameData.Economy = {
  CannonPriceStart = 30.7,
  PriceAreaGrowth = 1.5,
  SteepCannonAreas = {13, 14, 15},
  LastAreaCannonStep = 6,
  BallPriceStart3 = 29.4,
  BallPriceStart4 = 30.7,
  BallLuckPerIndex = 0.02,
  FixedCannonPrices = {[2] = 1, [3] = 150, [4] = 500},
  FixedBallPrices = {[2] = 10, [3] = 200},
  AreaBaseGrowth = 51,
  TierSteps = {[4] = {1, 2, 6, 24}, [5] = {1, 2, 4, 8, 24}},
  SellSeconds = 60,
  CashPassMult = 2,
  OfflineRate = 1,
  OfflineCapHours = 24,
  OfflineMinSeconds = 60,
  BoostSeconds = 1,
  TrainingAdCooldown = 180,
  XPLockSum = 2.678151532710855e22,
  XPLockMaxLevel = 38500,
 }
 GameData.Plot = {
  BaseSlots = 10,
  SlotsPerUpgrade = 2,
  MaxUpgrades = 5,
  MaxAnimalsOwned = 300,
  UpgradePrices = {14000000, 38000000000, 190000000000000, 1.2e18, 5.7e21},
 }
 GameData.RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Celestial", "Demonic", "Exotic", "Cosmic", "Eternal", "Secret"}
 GameData.BallTier = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Divine", "Celestial", "Celestial", "Demonic", "Demonic", "Exotic", "Exotic", "Cosmic"}
 GameData.RarityColors = {
  Common = {Top = Color3.fromRGB(214, 218, 226), Bottom = Color3.fromRGB(133, 139, 149), Text = Color3.fromRGB(235, 244, 255)},
  Uncommon = {Top = Color3.fromRGB(142, 255, 162), Bottom = Color3.fromRGB(66, 209, 92), Text = Color3.fromRGB(81, 255, 112)},
  Rare = {Top = Color3.fromRGB(108, 233, 255), Bottom = Color3.fromRGB(24, 181, 209), Text = Color3.fromRGB(29, 221, 255)},
  Epic = {Top = Color3.fromRGB(241, 157, 255), Bottom = Color3.fromRGB(191, 85, 209), Text = Color3.fromRGB(233, 104, 255)},
  Legendary = {Top = Color3.fromRGB(255, 242, 132), Bottom = Color3.fromRGB(209, 193, 54), Text = Color3.fromRGB(255, 235, 66)},
  Mythic = {Top = Color3.fromRGB(255, 89, 89), Bottom = Color3.fromRGB(209, 0, 0), Text = Color3.fromRGB(255, 0, 0)},
  Divine = {Top = Color3.fromRGB(255, 240, 175), Bottom = Color3.fromRGB(255, 196, 40), Text = Color3.fromRGB(255, 240, 175)},
  Celestial = {Top = Color3.fromRGB(215, 240, 255), Bottom = Color3.fromRGB(120, 165, 255), Text = Color3.fromRGB(215, 240, 255)},
  Demonic = {Top = Color3.fromRGB(255, 80, 30), Bottom = Color3.fromRGB(70, 0, 12), Text = Color3.fromRGB(255, 80, 30)},
  Exotic = {Top = Color3.fromRGB(255, 60, 210), Bottom = Color3.fromRGB(0, 228, 200), Text = Color3.fromRGB(255, 60, 210)},
  Cosmic = {Top = Color3.fromRGB(110, 95, 255), Bottom = Color3.fromRGB(80, 235, 255), Text = Color3.fromRGB(110, 95, 255)},
  Eternal = {Top = Color3.fromRGB(255, 170, 60), Bottom = Color3.fromRGB(255, 70, 120), Text = Color3.fromRGB(255, 170, 60)},
  Secret = {Top = Color3.fromRGB(255, 255, 255), Bottom = Color3.fromRGB(28, 28, 40), Text = Color3.fromRGB(255, 255, 255)},
 }
 GameData.AreaAnimals = {
  {Name = "Plains", Animals = {{"Sheep", "Common"}, {"Chicken", "Common"}, {"Rabbit", "Common"}, {"Pig", "Uncommon"}, {"Cow", "Uncommon"}, {"Horse", "Rare"}, {"Fox", "Rare"}, {"Bison", "Epic"}}},
  {Name = "Savanna", Animals = {{"Meerkat", "Common"}, {"Warthog", "Common"}, {"Ostrich", "Uncommon"}, {"Zebra", "Uncommon"}, {"Hyena", "Rare"}, {"Giraffe", "Rare"}, {"Elephant", "Epic"}, {"Lion", "Epic"}}},
  {Name = "Desert", Animals = {{"Lizard", "Common"}, {"Scorpion", "Common"}, {"Jerboa", "Uncommon"}, {"Armadillo", "Uncommon"}, {"Tortoise", "Rare"}, {"Rattlesnake", "Rare"}, {"Coyote", "Epic"}, {"Camel", "Legendary"}}},
  {Name = "Jungle", Animals = {{"PoisonDartFrog", "Common"}, {"Toucan", "Uncommon"}, {"Monkey", "Uncommon"}, {"Sloth", "Rare"}, {"Chameleon", "Rare"}, {"Jaguar", "Epic"}, {"Gorilla", "Legendary"}, {"TRex", "Legendary"}}},
  {Name = "Ocean", Animals = {{"Clownfish", "Uncommon"}, {"Crab", "Uncommon"}, {"Jellyfish", "Rare"}, {"SeaTurtle", "Rare"}, {"Octopus", "Epic"}, {"Dolphin", "Epic"}, {"Shark", "Legendary"}, {"Megalodon", "Mythic"}}},
  {Name = "Taiga", Animals = {{"Squirrel", "Uncommon"}, {"Beaver", "Rare"}, {"Owl", "Rare"}, {"Lynx", "Epic"}, {"Wolf", "Epic"}, {"Moose", "Legendary"}, {"BrownBear", "Mythic"}, {"SabreTooth", "Mythic"}}},
  {Name = "Snow", Animals = {{"Penguin", "Rare"}, {"ArcticHare", "Rare"}, {"ArcticFox", "Epic"}, {"Reindeer", "Epic"}, {"Seal", "Legendary"}, {"Walrus", "Legendary"}, {"PolarBear", "Mythic"}, {"WoollyMammoth", "Divine"}}},
  {Name = "Mountains", Animals = {{"MountainGoat", "Rare"}, {"Marmot", "Epic"}, {"Llama", "Epic"}, {"Yak", "Legendary"}, {"SnowLeopard", "Legendary"}, {"GoldenEagle", "Mythic"}, {"Yeti", "Divine"}, {"Griffin", "Divine"}}},
  {Name = "Cherry Grove", Animals = {{"Koi", "Epic"}, {"RedPanda", "Epic"}, {"Tanuki", "Legendary"}, {"Crane", "Legendary"}, {"GiantPanda", "Mythic"}, {"SnowMonkey", "Mythic"}, {"Kitsune", "Divine"}, {"Dragon", "Celestial"}}},
  {Name = "Mushroom", Animals = {{"Toad", "Epic"}, {"Hedgehog", "Legendary"}, {"MushroomCow", "Legendary"}, {"GlowMoth", "Mythic"}, {"StagBeetle", "Mythic"}, {"Axolotl", "Divine"}, {"Unicorn", "Celestial"}, {"Phoenix", "Celestial"}}},
  {Name = "Volcano", Animals = {{"EmberBat", "Legendary"}, {"LavaSnail", "Legendary"}, {"AshVulture", "Mythic"}, {"MagmaTarantula", "Mythic"}, {"EmberCrocodile", "Divine"}, {"LavaTriceratops", "Divine"}, {"MagmaStegosaurus", "Celestial"}, {"Hydra", "Demonic"}}},
  {Name = "Cloud Kingdom", Animals = {{"CloudOwl", "Mythic"}, {"BalloonPuffer", "Mythic"}, {"StormRam", "Divine"}, {"Pegasus", "Divine"}, {"SkyKoi", "Celestial"}, {"WindSerpent", "Celestial"}, {"Thunderbird", "Demonic"}, {"SkyWhale", "Demonic"}}},
  {Name = "Paradise Isles", Animals = {{"Flamingo", "Divine"}, {"Macaw", "Divine"}, {"Pangolin", "Celestial"}, {"Peacock", "Celestial"}, {"Orangutan", "Demonic"}, {"KomodoDragon", "Demonic"}, {"WhiteTiger", "Exotic"}, {"IslandTurtle", "Exotic"}}},
  {Name = "Neon Cyber City", Animals = {{"ScrapBot", "Celestial"}, {"DeliveryDrone", "Celestial"}, {"SpiderBot", "Demonic"}, {"ArcadeBot", "Demonic"}, {"HoloGhost", "Exotic"}, {"CyberSamurai", "Exotic"}, {"BattleMech", "Exotic"}, {"MechaDragon", "Cosmic"}}},
  {Name = "Starfall Galaxy", Animals = {{"MoonRabbit", "Demonic"}, {"AstroPup", "Demonic"}, {"NebulaJellyfish", "Exotic"}, {"CometFox", "Exotic"}, {"MeteorRhino", "Cosmic"}, {"SaturnBull", "Cosmic"}, {"VoidPanther", "Eternal"}, {"SupernovaLion", "Eternal"}}},
 }
 GameData.Odds = {
  BaseOdds = {[4] = {55, 30, 14.5, 0.5}, [5] = {52, 27, 13, 7.5, 0.5}},
  WithinTier = {[2] = {Shares = {60, 40}, Mults = {1, 1.65}}, [3] = {Shares = {45, 33, 22}, Mults = {1, 1.3, 1.65}}},
  TierRank = {Chicken = 1, Rabbit = 2, Sheep = 3, Fox = 1, Horse = 2, ArcticHare = 1, Penguin = 2, SnowMonkey = 1, GiantPanda = 2, LavaSnail = 1, EmberBat = 2},
  FloorT4Bonus = 1.5,
  MaxRolls = 100,
  RollHardCap = 250,
  LuckPassMult = 2,
  Luck100Mult = 100,
  Luck100AutoUse = true,
  TutorialLuckMult = 2,
  TutorialLuckSeconds = 600,
  FallTapTimes = {1, 3, 5},
  FallTapLuck = 0.05,
  PityEvery = 10,
  PityLuck = 10,
  EarlyPityGaps = {2, 3, 4},
  FirstLuckFloor = {TierFromTop = 1, Size = 5, Mutation = 5},
  Staircase = {{Tier = 1, Size = 1, Mutation = 1}, {Tier = 3, Pick = 2, Size = 1, Mutation = 2}, {Tier = 3, Pick = 1, Size = 2, Mutation = 3}},
  NewAnimalAreas = 3,
  NewAnimalEvery = 3,
  NewAreaFloor = {Tier = 2},
  TutorialStopLevel = 10,
  XPCurveStop = 3,
  EggLuck = 3,
  RainbowEggMutation = 6,
  RainbowEggSizeMin = 4,
  CounterMin = 99.5,
  BroadcastMin = 1000,
  BroadcastAllMin = 10000,
  FavoritePromptOneIn = 1000,
  Callouts = {{30, "LUCKY!"}, {50, "SUPER LUCKY!"}, {100, "INSANE LUCK!"}, {500, "LEGENDARY LUCK!!"}, {5000, "GODLY LUCK!!!"}, {50000, "IMPOSSIBLE!!!"}},
  SecretLuckCap = 100,
  SecretLuckPassMult = 3,
 }
 GameData.Sizes = {
  {Name = "Normal", Chance = 59.99, Mult = 1}, {Name = "Big", Chance = 25, Mult = 2}, {Name = "Large", Chance = 10, Mult = 3},
  {Name = "Huge", Chance = 4, Mult = 5}, {Name = "Giant", Chance = 0.8, Mult = 7}, {Name = "Colossal", Chance = 0.15, Mult = 10},
  {Name = "Titanic", Chance = 0.05, Mult = 15}, {Name = "Gargantuan", Chance = 0.01, Mult = 20},
 }
 GameData.Mutations = {
  {Name = "None", Chance = 75.3, Mult = 1}, {Name = "Gold", Chance = 15, Mult = 2, Color = Color3.fromRGB(255, 200, 40)},
  {Name = "Diamond", Chance = 5.5, Mult = 3, Color = Color3.fromRGB(120, 225, 255)}, {Name = "Ruby", Chance = 2.5, Mult = 5, Color = Color3.fromRGB(230, 30, 70)},
  {Name = "Emerald", Chance = 1.1, Mult = 7, Color = Color3.fromRGB(40, 205, 95)}, {Name = "Rainbow", Chance = 0.5, Mult = 10, Color = Color3.fromRGB(255, 90, 200)},
  {Name = "Galaxy", Chance = 0.1, Mult = 15, Color = Color3.fromRGB(78, 40, 160)},
 }
 GameData.AdminMutation = {Index = 100, Name = "Admin", Mult = 50, Color = Color3.fromRGB(255, 35, 35), Color2 = Color3.fromRGB(255, 225, 0)}
 GameData.Passes = {
  Cash2x = {Id = 2088503661, Robux = 199, Gift = "GiftCash2x", Name = "x2 Cash"},
  Training2x = {Id = 2089685663, Robux = 199, Gift = "GiftTraining2x", Name = "x2 Training Power"},
  Luck2x = {Id = 2092286258, Robux = 299, Gift = "GiftLuck2x", Name = "x2 Luck"},
  SecretLuck = {Id = 2113252884, Robux = 1999, Gift = "GiftSecretLuck", Name = "Secret Luck"},
  VoidRayGun = {Id = 2118254069, Robux = 799, Gift = "GiftVoidRayGun", Name = "Void Ray Gun", Skin = "Skin_VoidRayGun"},
  LuckyCannon = {Id = 2117827997, Robux = 499, Gift = "GiftLuckyCannon", Name = "Lucky Cannon", Skin = "Skin_LuckyCannon"},
 }
 GameData.Products = {
  Luck100 = {Id = 3732540050, Robux = 9, Kind = "Luck", Throws = 1},
  LuckPack1 = {Id = 3732540083, Robux = 25, Kind = "Luck", Throws = 3},
  LuckPack2 = {Id = 3732540135, Robux = 69, Kind = "Luck", Throws = 10},
  LuckPack3 = {Id = 3732540152, Robux = 149, Kind = "Luck", Throws = 25},
  LuckPack4 = {Id = 3732540169, Robux = 499, Kind = "Luck", Throws = 100},
  CashPack1 = {Id = 3732540185, Robux = 24, Kind = "Cash", Minutes = 20},
  CashPack2 = {Id = 3732540232, Robux = 39, Kind = "Cash", Minutes = 50},
  CashPack3 = {Id = 3732540252, Robux = 79, Kind = "Cash", Minutes = 150},
  CashPack4 = {Id = 3732540264, Robux = 199, Kind = "Cash", Minutes = 600},
  PowerPack1 = {Id = 3732540282, Robux = 79, Kind = "Power", Areas = 1},
  PowerPack2 = {Id = 3732540320, Robux = 139, Kind = "Power", Areas = 2},
  PowerPack3 = {Id = 3732540333, Robux = 179, Kind = "Power", Areas = 3},
  PowerPack1B = {Id = 3741000471, Robux = 99, Kind = "Power", Areas = 1, Tier = 2},
  PowerPack2B = {Id = 3741000621, Robux = 179, Kind = "Power", Areas = 2, Tier = 2},
  PowerPack3B = {Id = 3741000645, Robux = 229, Kind = "Power", Areas = 3, Tier = 2},
  PowerPack1C = {Id = 3741000675, Robux = 149, Kind = "Power", Areas = 1, Tier = 3},
  PowerPack2C = {Id = 3741000701, Robux = 249, Kind = "Power", Areas = 2, Tier = 3},
  PowerPack3C = {Id = 3741000724, Robux = 329, Kind = "Power", Areas = 3, Tier = 3},
  GiftCash2x = {Id = 3732540386, Robux = 199, Kind = "GiftPass", Pass = "Cash2x"},
  GiftTraining2x = {Id = 3732540424, Robux = 199, Kind = "GiftPass", Pass = "Training2x"},
  GiftLuck2x = {Id = 3732651608, Robux = 299, Kind = "GiftPass", Pass = "Luck2x"},
  AbyssEgg1 = {Id = 3732580030, Robux = 99, Kind = "Egg", Egg = "Abyss", Count = 1},
  AbyssEgg3 = {Id = 3732580057, Robux = 249, Kind = "Egg", Egg = "Abyss", Count = 3},
  AbyssEgg10 = {Id = 3732580079, Robux = 799, Kind = "Egg", Egg = "Abyss", Count = 10},
  ChristmasEgg1 = {Id = 3738893989, Robux = 99, Kind = "Egg", Egg = "Christmas", Count = 1},
  ChristmasEgg3 = {Id = 3738894002, Robux = 249, Kind = "Egg", Egg = "Christmas", Count = 3},
  ChristmasEgg10 = {Id = 3738894018, Robux = 799, Kind = "Egg", Egg = "Christmas", Count = 10},
  RainbowEgg1 = {Id = 3732580098, Robux = 99, Kind = "Egg", Egg = "Rainbow", Count = 1},
  RainbowEgg3 = {Id = 3732580125, Robux = 249, Kind = "Egg", Egg = "Rainbow", Count = 3},
  OfflineX2 = {Id = 3735863717, Robux = 29, Kind = "OfflineX2"},
  FusionSkip1 = {Id = 3738483991, Robux = 9, Kind = "FusionSkip"},
  FusionSkip2 = {Id = 3738484052, Robux = 25, Kind = "FusionSkip"},
  FusionSkip3 = {Id = 3738484076, Robux = 49, Kind = "FusionSkip"},
  FusionSkip4 = {Id = 3738484095, Robux = 99, Kind = "FusionSkip"},
  GiftSecretLuck = {Id = 3741581975, Robux = 1999, Kind = "GiftPass", Pass = "SecretLuck"},
  GiftVoidRayGun = {Id = 3743043782, Robux = 799, Kind = "GiftPass", Pass = "VoidRayGun"},
  GiftLuckyCannon = {Id = 3743043793, Robux = 499, Kind = "GiftPass", Pass = "LuckyCannon"},
  TrainingAd3 = {Id = 3743014017, Robux = 5, Kind = "XBoost", Boost = "Power", Mult = 3, Seconds = 30},
  BoostCash3 = {Id = 3743364232, Robux = 49, Kind = "XBoost", Boost = "Cash", Mult = 3, Seconds = 600},
  BoostPower3 = {Id = 3743364287, Robux = 49, Kind = "XBoost", Boost = "Power", Mult = 3, Seconds = 600},
  BoostLuck3 = {Id = 3743364294, Robux = 49, Kind = "XBoost", Boost = "Luck", Mult = 3, Seconds = 600},
 }
 GameData.Skins = {Order = {"VoidRayGun", "LuckyCannon"}, VoidTrainMult = 2, LuckyCannonLuck = 1}
 GameData.BoostShopOrder = {"BoostCash3", "BoostPower3", "BoostLuck3"}
 GameData.AutoDrop = {UnlockArea = 3, BonusMin = 5, BonusMax = 10, Sweeps = 2}
 GameData.CannonTraining = {
  HitInterval = 0.36,
  DashTime = 0.12,
  SwingTime = 0.12,
  MinAngleApart = 70,
  ArcBulge = 2.5,
  HeadOffset = Vector3.new(1.4, 1.1, -4.6),
  WindUpAngle = 165,
  ImpactAngle = 55,
  BarrelKick = 7,
  CameraMinZoom = 16,
  HammerMinLength = 6.5,
  Sparks = 12,
  SwingTrailAfter = 0.04,
 }
 GameData.AssetStore = {
  Kinds = {"Animals", "Cannons", "Balls", "Menus"},
  LazyMenus = {"Shop", "Gift", "FreeGift", "LuckPassOffer", "BallShop", "Index"},
 }
 GameData.FeatureFlags = {LazyAssetsEnabled = true, Update1_5Enabled = true}
 GameData.FriendBoost = {PerFriendPct = 10, MaxFriends = 3, Attr = "FriendBoostPct"}
 GameData.Boosts = {Kinds = {"Luck", "Cash", "Power"}, Tiers = {3, 4, 8}, X2Attr = {Luck = "LuckBoost", Cash = "CashBoost", Power = "PowerBoost"}}
 GameData.CommunityGift = {RewardId = "LikeGroupGoldBigGiraffe", GroupId = 451714827, Animal = "Tortoise", Size = 2, Mutation = 6, ScaleTier = 3, ScaleMinArea = 3}
 GameData.Gifts = {
  Playtime = {
   {At = 30, Kind = "Cash", Seconds = 30}, {At = 60, Kind = "Boost", Boost = "power", Seconds = 180}, {At = 120, Kind = "Cash", Seconds = 60},
   {At = 300, Kind = "Boost", Boost = "cash", Seconds = 300}, {At = 600, Kind = "Cash", Seconds = 120}, {At = 900, Kind = "Boost", Boost = "luck", Seconds = 300},
   {At = 1200, Kind = "Cash", Seconds = 180}, {At = 1800, Kind = "Pity"},
  },
 }
 GameData.Plinko = {
  CenterX = -3000, PlaneZ = -800, TopY = 3000, FinishY = 470, Width = 140, BallSize = 11, BallElasticity = 0.8,
  CountdownSeconds = 10, IntroSeconds = 4, MaxSeconds = 240, EndLingerSeconds = 8, LateJoinSeconds = 15,
  Holes = {"Left", "Middle", "Right"},
  Prizes = {Left = {Kind = "Luck100", Count = 2}, Middle = {Kind = "Animal"}, Right = {Kind = "Pies", Count = 10}},
  AnimalName = "PlinkoPeacock",
  Sections = {"Plains", "Savanna", "Desert", "Jungle", "Ocean", "Taiga", "Snow", "Mountains", "Cherry Grove", "Mushroom", "Volcano", "Cloud Kingdom"},
 }
 GameData.PlayerAttributes = {
  "Cash", "Level", "XP", "XPNeed", "CannonPower", "PowerCap", "PowerCapView", "Passes", "Training", "Launching", "HeldAnimal",
  "EquippedBall", "AutoDropUnlocked", "AutoDropOn", "AutoDropSeen", "DataLoaded", "UIReady", "TutorialDone", "OfflinePerDay",
  "Luck100", "Luck100Off", "CannonSkin", "RevealOpen", "Pies", "ClientReady", "EggsRestricted", "FusionEggAutoHold", "FriendBoostPct",
 }
 GameData.WorldPaths = {
  Plots = {"Map", "Plots"},
  PlotOwnerAttribute = "OwnerUserId",
  PlotPrivate = "Private",
  TrainingCircle = "TrainingCircle",
  TrainingZone = "Zone",
  TrainingCannon = "TrainingCannon",
  PlotSpawn = "PlotSpawn",
  PenZone = "PenZone",
  PlotUpgradeSign = "PlotUpgradeSign",
  InRingVerticalLimit = 6,
  BalanceModule = {"Shared", "Balance"},
 ThrowUIModule = {"PlayerScripts", "UI", "ThrowUI"},
 ForcePerfectField = "ForcePerfect",
 }
 GameData.ProgressChain = {
  Order = {"Train", "Boost", "CannonUpgrade", "BallBuy", "PlotUpgrade", "EquipBall", "EquipBest"},
  Spend = {
   {name = "CannonUpgrade", flag = "autoCannon"},
   {name = "BallBuy", flag = "autoBall"},
   {name = "PlotUpgrade", flag = "autoPlot"},
  },
  MovementPriority = {AutoTrain = 20, ManualMove = 90, ManualClick = 100},
 }

 GameData.AutoDrop.UnlockPower = GameData.Power.From[GameData.AutoDrop.UnlockArea]
 GameData.RarityRank = {}
 for index, rarityName in ipairs(GameData.RarityOrder) do
  GameData.RarityRank[rarityName] = index
 end
 GameData.AnimalRarity = {}
 for _, area in ipairs(GameData.AreaAnimals) do
  for _, entry in ipairs(area.Animals) do
   GameData.AnimalRarity[entry[1]] = entry[2]
  end
 end
 function GameData.MeterCap(isVoidSkin)
  local meterMax = isVoidSkin and GameData.Power.VoidMeterMax or GameData.Power.MeterMax
  return math.floor(meterMax * 100 + 0.5)
 end
 function GameData.NextAreaIndex(power)
  for index, required in ipairs(GameData.Power.From) do
   if required > power then
    return index
   end
  end
  return nil
 end
 function GameData.PlotSlots(upgrades)
  return GameData.Plot.BaseSlots + GameData.Plot.SlotsPerUpgrade * math.clamp(upgrades, 0, GameData.Plot.MaxUpgrades)
 end
 function GameData.PlotUpgradePrice(upgradeNumber)
  local prices = GameData.Plot.UpgradePrices
  return prices[math.clamp(upgradeNumber, 1, #prices)]
 end
 function GameData.CashMultiplier(passes)
  if type(passes) == "string" and string.find("," .. passes .. ",", ",Cash2x,", 1, true) then
   return GameData.Economy.CashPassMult
  end
  return 1
 end
 function GameData.OfflinePerDay(incomePerSecond)
  local rate = (incomePerSecond or 0) * GameData.Economy.OfflineRate
  local cap = GameData.Economy.OfflineCapHours * 3600
  return rate * math.min(86400, cap)
 end

 local RemoteSchema = {
  TrainHit = {path = {"Remotes", "TrainHit"}, kind = "RemoteEvent", direction = "Client>Server", params = {}, minInterval = 0.36, status = "verified"},
  AssetRequest = {path = {"Remotes", "AssetRequest"}, kind = "RemoteEvent", direction = "Client>Server", params = {{name = "kind", type = "string", values = GameData.AssetStore.Kinds}, {name = "folderName", type = "string", values = GameData.Areas.Folders}, {name = "high", type = "boolean"}}, minInterval = 0.1, status = "verified"},
  GameRequest = {path = {"Remotes", "GameRequest"}, kind = "RemoteFunction", direction = "Client>Server", params = {{name = "action", type = "string"}}, minInterval = 0.1, status = "verified"},
  GameSync = {path = {"Remotes", "GameSync"}, kind = "RemoteEvent", direction = "Server>Client", params = {{name = "snapshot", type = "table"}}, minInterval = 0.1, status = "verified"},
  GameNotify = {path = {"Remotes", "GameNotify"}, kind = "RemoteEvent", direction = "Server>Client", params = {{name = "event", type = "string", values = {"Toast", "Banner", "Broadcast", "Train", "BoostOffer"}}, {name = "payload", type = "any"}, {name = "extra", type = "any"}}, minInterval = 0.1, status = "verified"},
  HarvestRequest = {path = {"Remotes", "HarvestRequest"}, kind = "RemoteFunction", direction = "Client>Server", params = {{name = "action", type = "string"}, {name = "argument", type = "any"}}, minInterval = 0.5, status = "partially verified"},
  ChristmasRequest = {path = {"Remotes", "ChristmasRequest"}, kind = "RemoteFunction", direction = "Client>Server", params = {{name = "action", type = "string"}, {name = "argument", type = "any"}}, minInterval = 0.5, status = "partially verified"},
  GiftsRequest = {path = {"Remotes", "GiftsRequest"}, kind = "RemoteFunction", direction = "Client>Server", params = {{name = "action", type = "any"}, {name = "argument", type = "any"}}, minInterval = 0.5, status = "unverified"},
  Plinko = {path = {"Remotes", "Plinko"}, kind = "RemoteEvent", direction = "Client>Server", params = {{name = "action", type = "string", values = {"Leave"}}}, minInterval = 0.5, status = "partially verified"},
  JoinTiming = {path = {"Remotes", "JoinTiming"}, kind = "RemoteEvent", direction = "Client>Server", params = {}, minInterval = 1, status = "unverified"},
 }
 RemoteSchema.GameRequest.actions = {
  Training = {params = {{name = "active", type = "boolean"}}, minInterval = 0.5, status = "verified"},
  AutoDropSet = {params = {{name = "enabled", type = "boolean"}}, minInterval = 1, status = "verified"},
  UpgradeCannon = {params = {}, minInterval = 1, status = "verified"},
  BuyBall = {params = {{name = "ballName", type = "string"}}, minInterval = 0.5, status = "verified"},
  EquipBall = {params = {{name = "ballName", type = "string"}}, minInterval = 0.5, status = "verified"},
  BuyPlotUpgrade = {params = {}, minInterval = 1, status = "verified"},
  EquipBest = {params = {}, minInterval = 1, status = "verified"},
  SellAll = {params = {}, minInterval = 1, status = "verified"},
  Sell = {params = {{name = "animalId", type = "any"}, {name = "isSecret", type = "boolean"}}, minInterval = 0.3, status = "verified"},
  TrainBoost = {params = {{name = "boostId", type = "any"}}, minInterval = 1, status = "verified"},
  ClaimOffline = {params = {}, minInterval = 1, status = "verified"},
  RedeemCode = {params = {{name = "code", type = "string"}}, minInterval = 2, status = "verified"},
  Snapshot = {params = {}, minInterval = 2, status = "verified"},
  SetPower = {params = {{name = "power", type = "number"}}, minInterval = 0.5, status = "verified"},
  Throw = {params = {{name = "meterValue", type = "number"}, {name = "auto", type = "boolean"}, {name = "use100", type = "boolean"}}, minInterval = 1, status = "partially verified"},
  ThrowDone = {params = {}, minInterval = 0.5, status = "partially verified"},
  Land = {params = {{name = "taps", type = "number"}}, minInterval = 0.5, status = "partially verified"},
  HatchEgg = {params = {{name = "eggName", type = "string"}, {name = "position", type = "Vector3"}}, minInterval = 1.5, status = "partially verified"},
  HoldEgg = {params = {{name = "eggName", type = "string"}}, minInterval = 0.5, status = "partially verified"},
  Hold = {params = {{name = "animalId", type = "any"}}, minInterval = 0.5, status = "partially verified"},
  Unhold = {params = {}, minInterval = 0.5, status = "partially verified"},
  PickUp = {params = {{name = "animalId", type = "any"}}, minInterval = 0.5, status = "partially verified"},
  Favourite = {params = {{name = "animalId", type = "any"}}, minInterval = 0.5, status = "partially verified"},
  Place = {params = {{name = "animalId", type = "any"}, {name = "position", type = "Vector3"}}, minInterval = 0.5, status = "partially verified"},
  ClaimIndex = {params = {{name = "key", type = "any"}}, minInterval = 0.5, status = "unverified"},
  EquipSkin = {params = {{name = "skin", type = "string"}}, minInterval = 0.5, status = "partially verified"},
  FusionStart = {params = {{name = "argument", type = "any"}}, minInterval = 1, status = "unverified"},
  FusionCollect = {params = {}, minInterval = 1, status = "partially verified"},
  FusionEggHatch = {params = {{name = "id", type = "any"}}, minInterval = 1, status = "partially verified"},
  FusionEggSkip = {params = {{name = "id", type = "any"}}, minInterval = 1, status = "partially verified"},
  EggPrompt = {params = {{name = "argument", type = "any"}}, minInterval = 1, status = "unverified"},
  SaveSettings = {params = {{name = "settings", type = "table"}}, minInterval = 1, status = "partially verified"},
  TrainingAd = {params = {}, minInterval = 1, status = "partially verified"},
 }

 local state = {
  unloaded = false,
  snapshot = nil,
  balance = nil,
  master = false,
  autoTrain = false,
  autoDrop = false,
  autoDropOwned = false,
  autoBoost = false,
  autoEquipBall = false,
  autoEquipBest = false,
  autoCannon = false,
  autoBall = false,
  autoPlot = false,
  autoSell = false,
  antiAfk = false,
  perfectDrop = true,
  perfectOwned = false,
  throwUi = nil,
  spendDelay = 2,
  equipBestDelay = 15,
  trainSession = 40,
  minimumRarity = GameData.RarityOrder[1],
  movementMethod = "Teleport",
  clickDestination = false,
  showMarker = true,
  usePathfinding = false,
  returnToOrigin = true,
  tweenSpeed = 60,
  arrivalDistance = 4,
  moveTimeout = 10,
  selectedTarget = "Training Circle",
  redeemCode = "",
  boostId = nil,
  statsDirty = true,
  lastNoDestinationAt = 0,
 }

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
  local ok, result = pcall(function()
   if remote:IsA("RemoteFunction") then
    return remote:InvokeServer(table.unpack(args, 1, args.n))
   end
   remote:FireServer(table.unpack(args, 1, args.n))
   return true
  end)
  return ok, result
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

 local function notifyOnce(key, title, content)
  local now = os.clock()
  if notifiedAt[key] and now - notifiedAt[key] < 30 then
   return
  end
  notifiedAt[key] = now
  Gui:Notify({Title = title, Content = content, Duration = 4})
 end

 local function setLoop(name, isActive, intervalFn, fn)
  generation[name] = (generation[name] or 0) + 1
  local myGeneration = generation[name]
  if not isActive then
   return
  end
  task.spawn(function()
   while generation[name] == myGeneration and not state.unloaded do
    pcall(fn)
    local okInterval, interval = pcall(intervalFn)
    if not okInterval or type(interval) ~= "number" then
     interval = 1
    end
    task.wait(math.max(interval, 0.05))
   end
  end)
 end

 local function syncLoop(name, isActive, intervalFn, fn)
  if loopActive[name] == isActive then
   return
  end
  loopActive[name] = isActive
  setLoop(name, isActive, intervalFn, fn)
 end

 local function attr(name, default)
  local value = LocalPlayer:GetAttribute(name)
  if value == nil then
   return default
  end
  return value
 end

 local function isActive(flagName)
  return state.master or state[flagName] == true
 end

 local function jitter(base, minInterval)
  return math.max(base, minInterval) + math.random() * 0.05
 end

 local function formatNumber(value)
  if type(value) ~= "number" then
   return tostring(value)
  end
  if value ~= value or value == math.huge or value == -math.huge then
   return tostring(value)
  end
  if math.abs(value) >= 1e15 then
   return string.format("%.3e", value)
  end
  local sign = value < 0 and "-" or ""
  local absolute = math.abs(value)
  local whole = math.floor(absolute)
  local fraction = absolute - whole
  local text = string.format("%.0f", whole)
  local reversed = string.gsub(string.reverse(text), "(%d%d%d)", "%1,")
  local formatted = string.gsub(string.reverse(reversed), "^,", "")
  if fraction > 0.0001 then
   formatted = formatted .. string.sub(string.format("%.2f", fraction), 2)
  end
  return sign .. formatted
 end

 local function valueToText(value)
  local valueType = type(value)
  if valueType == "number" then
   return formatNumber(value)
  elseif valueType == "string" then
   return value
  elseif valueType == "boolean" then
   return tostring(value)
  end
  return typeof(value)
 end

 local function getBalance()
  if state.balance then
   return state.balance
  end
  local moduleScript = resolve(ReplicatedStorage, table.unpack(GameData.WorldPaths.BalanceModule))
  if not moduleScript or not moduleScript:IsA("ModuleScript") then
   return nil
  end
  local ok, result = pcall(require, moduleScript)
  if ok and type(result) == "table" and type(result.Cannons) == "table" and type(result.Balls) == "table" then
   state.balance = result
   return result
  end
  return nil
 end

 local function getPlot()
  local plots = resolve(Workspace, table.unpack(GameData.WorldPaths.Plots))
  if not plots then
   return nil
  end
  for _, plot in ipairs(plots:GetChildren()) do
   if plot:GetAttribute(GameData.WorldPaths.PlotOwnerAttribute) == LocalPlayer.UserId then
    return plot
   end
  end
  return nil
 end

 local function getTrainingZone()
  local plot = getPlot()
  if not plot then
   return nil
  end
  local paths = GameData.WorldPaths
  local private = plot:FindFirstChild(paths.PlotPrivate)
  local circle = private and private:FindFirstChild(paths.TrainingCircle) or plot:FindFirstChild(paths.TrainingCircle, true)
  local zone = circle and circle:FindFirstChild(paths.TrainingZone)
  if zone and zone:IsA("BasePart") then
   return zone, circle
  end
  return nil
 end

 local function getPlotSpawn()
  local plot = getPlot()
  local spawnPart = plot and plot:FindFirstChild(GameData.WorldPaths.PlotSpawn)
  if spawnPart and spawnPart:IsA("BasePart") then
   return spawnPart
  end
  return nil
 end

 local function canFire(key, minInterval)
  local now = os.clock()
  if now - (lastFireClock[key] or 0) < minInterval then
   return false
  end
  lastFireClock[key] = now
  return true
 end

 local function fireEvent(name, ...)
  local definition = RemoteSchema[name]
  local remote = remotes[name]
  if not definition or definition.status ~= "verified" then
   notifyOnce("unverified:" .. tostring(name), "Unverified", "Unverified: needs more data")
   return false
  end
  if not remote then
   notifyOnce("missing:" .. name, "Remote Missing", name .. " was not found")
   return false
  end
  if not canFire(name, definition.minInterval) then
   return false
  end
  local ok = fire(remote, ...)
  return ok
 end

 local function request(action, ...)
  local definition = RemoteSchema.GameRequest.actions[action]
  if not definition or definition.status ~= "verified" then
   notifyOnce("unverified:" .. tostring(action), "Unverified", "Unverified: needs more data")
   return false, nil
  end
  local remote = remotes.GameRequest
  if not remote then
   notifyOnce("missing:GameRequest", "Remote Missing", "GameRequest was not found")
   return false, nil
  end
  if not canFire("GameRequest:" .. action, definition.minInterval) then
   return false, nil
  end
  local ok, result = fire(remote, action, ...)
  if ok and type(result) == "table" and result.ok == true then
   return true, result
  end
  return false, result
 end

 local function ensureSnapshot()
  if state.snapshot then
   return
  end
  local ok, result = request("Snapshot")
  if ok and type(result.snap) == "table" then
   state.snapshot = result.snap
  end
 end

 local MovementEngine = {activeTween = nil, marker = nil}

 local function flatDistance(a, b)
  return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
 end

 function MovementEngine.valid(token)
  return not token.cancelled and not state.unloaded and getCharacter() ~= nil
 end

 function MovementEngine.cancelTween()
  local tween = MovementEngine.activeTween
  MovementEngine.activeTween = nil
  if tween then
   pcall(function() tween:Cancel() end)
   pcall(function() tween:Destroy() end)
  end
 end

 function MovementEngine.teleport(position)
  local _, _, rootPart = getCharacter()
  if not rootPart then
   return false
  end
  rootPart.CFrame = CFrame.new(position)
  return true
 end

 function MovementEngine.restore(cframe)
  local _, _, rootPart = getCharacter()
  if rootPart then
   rootPart.CFrame = cframe
  end
 end

 function MovementEngine.tween(position, token)
  local _, _, rootPart = getCharacter()
  if not rootPart then
   return false
  end
  MovementEngine.cancelTween()
  local distance = (rootPart.Position - position).Magnitude
  local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
  local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
  MovementEngine.activeTween = tween
  local finished = false
  local completedConnection = tween.Completed:Connect(function()
   finished = true
  end)
  tween:Play()
  local deadline = os.clock() + duration + 2
  while not finished and os.clock() < deadline do
   if not MovementEngine.valid(token) then
    break
   end
   task.wait(0.05)
  end
  completedConnection:Disconnect()
  local success = finished and MovementEngine.valid(token)
  MovementEngine.cancelTween()
  return success
 end

 function MovementEngine.walk(position, token)
  local _, humanoid, rootPart = getCharacter()
  if not humanoid then
   return false
  end
  local deadline = os.clock() + state.moveTimeout
  local waypoints = nil
  if state.usePathfinding then
   local okPath, path = pcall(function()
    local created = PathfindingService:CreatePath()
    created:ComputeAsync(rootPart.Position, position)
    return created
   end)
   if okPath and path.Status == Enum.PathStatus.Success then
    waypoints = path:GetWaypoints()
   end
  end
  local function walkTo(point, jump)
   local lastIssue = 0
   while os.clock() < deadline do
    if not MovementEngine.valid(token) then
     return false
    end
    local _, currentHumanoid, currentRoot = getCharacter()
    if not currentHumanoid then
     return false
    end
    if jump then
     currentHumanoid.Jump = true
     jump = false
    end
    if os.clock() - lastIssue >= 1.5 then
     currentHumanoid:MoveTo(point)
     lastIssue = os.clock()
    end
    if flatDistance(currentRoot.Position, point) <= state.arrivalDistance then
     return true
    end
    task.wait(0.1)
   end
   return false
  end
  local arrived = false
  if waypoints then
   arrived = true
   for _, waypoint in ipairs(waypoints) do
    if not walkTo(waypoint.Position, waypoint.Action == Enum.PathWaypointAction.Jump) then
     arrived = false
     break
    end
   end
  else
   arrived = walkTo(position, false)
  end
  local _, stopHumanoid, stopRoot = getCharacter()
  if stopHumanoid and stopRoot then
   stopHumanoid:MoveTo(stopRoot.Position)
  end
  return arrived
 end

 function MovementEngine.moveTo(position, options)
  local token = options and options.token or {cancelled = false}
  if not MovementEngine.valid(token) then
   return false
  end
  local method = state.movementMethod
  if method == "Teleport" then
   return MovementEngine.teleport(position)
  end
  if method == "Tween" then
   return MovementEngine.tween(position, token)
  end
  if MovementEngine.walk(position, token) then
   return true
  end
  if not MovementEngine.valid(token) then
   return false
  end
  return MovementEngine.tween(position, token)
 end

 local scheduler = {queue = {}, current = nil, serial = 0, busy = false, origin = nil}

 local function submitJob(owner, priority, key, timeout, run)
  for _, job in ipairs(scheduler.queue) do
   if job.owner == owner and job.key == key then
    return false
   end
  end
  scheduler.serial = scheduler.serial + 1
  table.insert(scheduler.queue, {owner = owner, priority = priority, key = key, timeout = timeout, run = run, serial = scheduler.serial, requeues = 0})
  return true
 end

 local function removeJobs(owner)
  for index = #scheduler.queue, 1, -1 do
   if scheduler.queue[index].owner == owner then
    table.remove(scheduler.queue, index)
   end
  end
  local current = scheduler.current
  if current and current.job.owner == owner then
   current.token.cancelled = true
  end
 end

 local function clearScheduler()
  for index = #scheduler.queue, 1, -1 do
   table.remove(scheduler.queue, index)
  end
  if scheduler.current then
   scheduler.current.token.cancelled = true
  end
 end

 local function preemptFor(priority)
  local current = scheduler.current
  if current and current.job.priority < priority and not current.token.cancelled then
   current.token.cancelled = true
   if current.job.requeues < 1 then
    current.job.requeues = current.job.requeues + 1
    scheduler.serial = scheduler.serial + 1
    current.job.serial = scheduler.serial
    table.insert(scheduler.queue, current.job)
   end
  end
 end

 local function schedulerTick()
  local current = scheduler.current
  if current then
   local elapsed = os.clock() - current.startedAt
   if elapsed > current.job.timeout then
    current.token.cancelled = true
   end
   if current.token.cancelled and elapsed > current.job.timeout + 3 then
    scheduler.current = nil
   end
   return
  end
  local best, bestIndex = nil, nil
  for index, job in ipairs(scheduler.queue) do
   if not best or job.priority > best.priority or (job.priority == best.priority and job.serial < best.serial) then
    best, bestIndex = job, index
   end
  end
  if not best then
   if scheduler.busy then
    scheduler.busy = false
    local origin = scheduler.origin
    scheduler.origin = nil
    if origin and state.returnToOrigin then
     MovementEngine.restore(origin)
    end
   end
   return
  end
  if not scheduler.busy then
   local _, _, rootPart = getCharacter()
   scheduler.busy = true
   scheduler.origin = rootPart and rootPart.CFrame or nil
  end
  table.remove(scheduler.queue, bestIndex)
  local token = {cancelled = false}
  local entry = {job = best, token = token, startedAt = os.clock()}
  scheduler.current = entry
  task.spawn(function()
   pcall(best.run, token)
   MovementEngine.cancelTween()
   if scheduler.current == entry then
    scheduler.current = nil
   end
  end)
 end

 local function showMarker(position)
  if not state.showMarker then
   return
  end
  if not MovementEngine.marker then
   local part = Instance.new("Part")
   part.Name = "DestinationMarker"
   part.Shape = Enum.PartType.Ball
   part.Size = Vector3.new(1.4, 1.4, 1.4)
   part.Anchored = true
   part.CanCollide = false
   part.CanQuery = false
   part.CanTouch = false
   part.Material = Enum.Material.Neon
   part.Color = Color3.fromRGB(0, 200, 255)
   part.Transparency = 1
   part.Parent = Workspace
   MovementEngine.marker = part
  end
  MovementEngine.marker.Position = position
  MovementEngine.marker.Transparency = 0.2
 end

 local function hideMarker()
  if MovementEngine.marker then
   MovementEngine.marker.Transparency = 1
  end
 end

 local function submitManualMove(owner, priority, key, position)
  preemptFor(priority)
  removeJobs(owner)
  showMarker(position)
  submitJob(owner, priority, key, state.moveTimeout + 8, function(token)
   local arrived = MovementEngine.moveTo(position, {token = token})
   hideMarker()
   if not arrived and not token.cancelled then
    notifyOnce("moveFailed", "Movement", "Could not reach the destination")
   end
  end)
 end

 local function runTrainSession(token)
  local zone, circle = getTrainingZone()
  if not zone then
   notifyOnce("noZone", "Auto Train", "Training circle was not found on your plot")
   return false
  end
  local radius = circle:GetAttribute("Radius") or zone.Size.Y / 2
  local limit = GameData.WorldPaths.InRingVerticalLimit
  local _, _, rootPart = getCharacter()
  if not rootPart then
   return false
  end
  local offset = rootPart.Position - zone.Position
  local inside = Vector3.new(offset.X, 0, offset.Z).Magnitude < radius * 0.5 and math.abs(offset.Y) < limit
  if not inside then
   if not MovementEngine.moveTo(zone.Position + Vector3.new(0, 3, 0), {token = token}) then
    return false
   end
  end
  local arrivedAt = os.clock()
  local sessionEnd = arrivedAt + state.trainSession
  while os.clock() < sessionEnd do
   if token.cancelled or state.unloaded or not getCharacter() then
    return false
   end
   if attr("Training", false) ~= true and os.clock() - arrivedAt > 2 then
    request("Training", true)
    fireEvent("TrainHit")
   end
   task.wait(0.2)
  end
  return true
 end

 local function trainSubmitTick()
  submitJob("AutoTrain", GameData.ProgressChain.MovementPriority.AutoTrain, "TrainingCircle", state.trainSession + state.moveTimeout + 15, runTrainSession)
 end

 local function nextUnownedBall(balance, snapshot)
  local owned = {}
  for _, ballName in ipairs(snapshot.balls or {}) do
   owned[ballName] = true
  end
  for _, ball in ipairs(balance.Balls) do
   if not owned[ball.Name] and ball.Price > 0 then
    return ball
   end
  end
  return nil
 end

 local function spendCannon(balance, snapshot, cash)
  local nextCannon = balance.Cannons[(snapshot.cannon or 1) + 1]
  if not nextCannon or nextCannon.Price > cash then
   return false
  end
  if attr("Training", false) ~= true then
   notifyOnce("cannonNeedsTraining", "Auto Cannon", "Cannon upgrades run while training is active")
   return false
  end
  return (request("UpgradeCannon"))
 end

 local function spendBall(balance, snapshot, cash)
  local nextBall = nextUnownedBall(balance, snapshot)
  if not nextBall or nextBall.Price > cash then
   return false
  end
  return (request("BuyBall", nextBall.Name))
 end

 local function spendPlot()
  local plot = getPlot()
  local sign = plot and resolve(plot, GameData.WorldPaths.PlotPrivate, GameData.WorldPaths.PlotUpgradeSign)
  if not sign or sign:GetAttribute("Maxed") == true then
   return false
  end
  local price = sign:GetAttribute("Price")
  if type(price) ~= "number" or price > attr("Cash", 0) then
   return false
  end
  return (request("BuyPlotUpgrade"))
 end

 local function spendTick()
  local snapshot = state.snapshot
  if not snapshot then
   ensureSnapshot()
   return
  end
  local balance = getBalance()
  if not balance then
   notifyOnce("balanceMissing", "Auto Spend", "Unverified: needs more data")
   return
  end
  local cash = attr("Cash", 0)
  for _, step in ipairs(GameData.ProgressChain.Spend) do
   if isActive(step.flag) then
    local fired = false
    if step.name == "CannonUpgrade" then
     fired = spendCannon(balance, snapshot, cash)
    elseif step.name == "BallBuy" then
     fired = spendBall(balance, snapshot, cash)
    else
     fired = spendPlot()
    end
    if fired then
     return
    end
   end
  end
 end

 local function equipBallTick()
  local snapshot = state.snapshot
  local balance = getBalance()
  if not snapshot or not balance then
   ensureSnapshot()
   return
  end
  local bestName, bestIndex = nil, 0
  for _, ballName in ipairs(snapshot.balls or {}) do
   local index = balance.BallIndex and balance.BallIndex[ballName] or 0
   if index > bestIndex then
    bestName, bestIndex = ballName, index
   end
  end
  if bestName and attr("EquippedBall", nil) ~= bestName then
   request("EquipBall", bestName)
  end
 end

 local function equipBestTick()
  request("EquipBest")
 end

 local function boostTick()
  if state.boostId ~= nil and attr("Training", false) == true then
   local ok = request("TrainBoost", state.boostId)
   if ok then
    state.boostId = nil
   end
  end
 end

 local function autoDropTick()
  if attr("AutoDropUnlocked", false) ~= true then
   if state.autoDrop then
    notifyOnce("dropLocked", "Auto Drop", "Locked until power " .. formatNumber(GameData.AutoDrop.UnlockPower) .. " (area " .. GameData.AutoDrop.UnlockArea .. ")")
   end
   return
  end
  local desired = state.autoDrop and not isActive("autoTrain")
  local isOn = attr("AutoDropOn", false) == true
  if desired and not isOn then
   if request("AutoDropSet", true) then
    state.autoDropOwned = true
   end
  elseif not desired and isOn and state.autoDropOwned then
   if request("AutoDropSet", false) then
    state.autoDropOwned = false
   end
  end
 end

 local function rarityAllowsSell(animalName)
  local rarity = GameData.AnimalRarity[animalName]
  if not rarity then
   return false
  end
  local rank = GameData.RarityRank[rarity]
  local minimumRank = GameData.RarityRank[state.minimumRarity]
  if not rank or not minimumRank then
   return false
  end
  local balance = getBalance()
  if balance and type(balance.IsSecret) == "function" then
   local okSecret, isSecret = pcall(balance.IsSecret, animalName)
   if not okSecret or isSecret then
    return false
   end
  end
  return rank < minimumRank
 end

 local function autoSellTick()
  local snapshot = state.snapshot
  if not snapshot then
   ensureSnapshot()
   return
  end
  for _, animal in ipairs(snapshot.animals or {}) do
   if not animal.p and not animal.f and rarityAllowsSell(animal.n) then
    request("Sell", animal.i, false)
    return
   end
  end
 end

 local function getThrowUi()
  if state.throwUi then
   return state.throwUi
  end
  local moduleScript = resolve(LocalPlayer, table.unpack(GameData.WorldPaths.ThrowUIModule))
  if not moduleScript or not moduleScript:IsA("ModuleScript") then
   return nil
  end
  local ok, result = pcall(require, moduleScript)
  if ok and type(result) == "table" and type(result[GameData.WorldPaths.ForcePerfectField]) == "boolean" then
   state.throwUi = result
   return result
  end
  return nil
 end

 local function releasePerfect()
  local throwUi = state.throwUi
  if state.perfectOwned and throwUi then
   throwUi[GameData.WorldPaths.ForcePerfectField] = false
  end
  state.perfectOwned = false
 end

 local function perfectDropTick()
  local throwUi = getThrowUi()
  if not throwUi then
   notifyOnce("throwUiMissing", "Perfect Drop", "The throw meter module could not be loaded")
   return
  end
  local field = GameData.WorldPaths.ForcePerfectField
  if throwUi[field] ~= true then
   throwUi[field] = true
  end
  state.perfectOwned = true
 end

 local function applyLoops()
  syncLoop("AutoTrain", isActive("autoTrain"), function() return 1 end, trainSubmitTick)
  syncLoop("SpendChain", isActive("autoCannon") or isActive("autoBall") or isActive("autoPlot"), function() return jitter(state.spendDelay, RemoteSchema.GameRequest.actions.BuyBall.minInterval) end, spendTick)
  syncLoop("EquipBall", isActive("autoEquipBall"), function() return jitter(3, RemoteSchema.GameRequest.actions.EquipBall.minInterval) end, equipBallTick)
  syncLoop("EquipBest", isActive("autoEquipBest"), function() return jitter(state.equipBestDelay, RemoteSchema.GameRequest.actions.EquipBest.minInterval) end, equipBestTick)
  syncLoop("AutoBoost", isActive("autoBoost"), function() return jitter(1, RemoteSchema.GameRequest.actions.TrainBoost.minInterval) end, boostTick)
  syncLoop("AutoDrop", state.autoDrop, function() return jitter(2, RemoteSchema.GameRequest.actions.AutoDropSet.minInterval) end, autoDropTick)
  syncLoop("AutoSell", state.autoSell, function() return jitter(1.5, RemoteSchema.GameRequest.actions.Sell.minInterval) end, autoSellTick)
  local perfectWanted = state.perfectDrop and state.autoDrop
  syncLoop("PerfectDrop", perfectWanted, function() return 0.1 end, perfectDropTick)
  if not perfectWanted then
   releasePerfect()
  end
  if not isActive("autoTrain") then
   removeJobs("AutoTrain")
  end
 end

 local function rebuildStatistics()
  local leaderLines = {}
  if leaderstatsFolder and leaderstatsFolder.Parent then
   for _, child in ipairs(leaderstatsFolder:GetChildren()) do
    local value = child:IsA("ValueBase") and child.Value or child.ClassName
    table.insert(leaderLines, {child.Name, child.Name .. ": " .. valueToText(value)})
   end
  end
  table.sort(leaderLines, function(a, b) return string.lower(a[1]) < string.lower(b[1]) end)
  local attributeLines = {}
  for name, value in pairs(LocalPlayer:GetAttributes()) do
   table.insert(attributeLines, {name, name .. ": " .. valueToText(value)})
  end
  table.sort(attributeLines, function(a, b) return string.lower(a[1]) < string.lower(b[1]) end)
  local function join(lines)
   if #lines == 0 then
    return "No data"
   end
   local texts = {}
   for _, line in ipairs(lines) do
    table.insert(texts, line[2])
   end
   return table.concat(texts, "\n")
  end
  if statsLeaderController then
   statsLeaderController:SetContent(join(leaderLines))
  end
  if statsAttributeController then
   statsAttributeController:SetContent(join(attributeLines))
  end
 end

 local function statisticsTick()
  if state.statsDirty then
   state.statsDirty = false
   rebuildStatistics()
  end
 end

 local function markStatsDirty()
  state.statsDirty = true
 end

 local function bindLeaderstats(folder)
  for _, connection in ipairs(statConnections) do
   pcall(function() connection:Disconnect() end)
  end
  table.clear(statConnections)
  leaderstatsFolder = folder
  if folder then
   table.insert(statConnections, folder.ChildAdded:Connect(function(child)
    if child:IsA("ValueBase") then
     table.insert(statConnections, child.Changed:Connect(markStatsDirty))
    end
    markStatsDirty()
   end))
   table.insert(statConnections, folder.ChildRemoved:Connect(markStatsDirty))
   for _, child in ipairs(folder:GetChildren()) do
    if child:IsA("ValueBase") then
     table.insert(statConnections, child.Changed:Connect(markStatsDirty))
    end
   end
  end
  markStatsDirty()
 end

 local function nextGoalTick()
  if not nextGoalController then
   return
  end
  local lines = {}
  local cash = attr("Cash", 0)
  local balance = getBalance()
  local snapshot = state.snapshot
  if balance and snapshot then
   local nextCannon = balance.Cannons[(snapshot.cannon or 1) + 1]
   if nextCannon then
    table.insert(lines, string.format("Cannon %s: price %s, current %s, remaining %s", nextCannon.Name, formatNumber(nextCannon.Price), formatNumber(cash), formatNumber(math.max(nextCannon.Price - cash, 0))))
   else
    table.insert(lines, "Cannon: highest cannon owned")
   end
   local nextBall = nextUnownedBall(balance, snapshot)
   if nextBall then
    table.insert(lines, string.format("Ball %s: price %s, current %s, remaining %s", nextBall.Name, formatNumber(nextBall.Price), formatNumber(cash), formatNumber(math.max(nextBall.Price - cash, 0))))
   else
    table.insert(lines, "Ball: all balls owned")
   end
  end
  local plot = getPlot()
  local sign = plot and resolve(plot, GameData.WorldPaths.PlotPrivate, GameData.WorldPaths.PlotUpgradeSign)
  if sign then
   local price = sign:GetAttribute("Price")
   if sign:GetAttribute("Maxed") == true then
    table.insert(lines, "Plot upgrade: maxed")
   elseif type(price) == "number" then
    table.insert(lines, string.format("Plot upgrade: price %s, current %s, remaining %s", formatNumber(price), formatNumber(cash), formatNumber(math.max(price - cash, 0))))
   end
  end
  local power = attr("CannonPower", 0)
  if balance and type(balance.Power) == "function" and type(attr("Level", nil)) == "number" then
   local okPower, computed = pcall(balance.Power, attr("Level", 1))
   if okPower and type(computed) == "number" then
    power = computed
   end
  end
  local areaIndex = GameData.NextAreaIndex(power)
  if areaIndex then
   local required = GameData.Power.From[areaIndex]
   table.insert(lines, string.format("Area %s: power %s, current %s, remaining %s", GameData.AreaAnimals[areaIndex].Name, formatNumber(required), formatNumber(power), formatNumber(math.max(required - power, 0))))
  else
   table.insert(lines, "Area: all areas reachable")
  end
  nextGoalController:SetContent(table.concat(lines, "\n"))
 end

 local function startCoreLoops()
  setLoop("MovementScheduler", true, function() return 0.1 end, schedulerTick)
  setLoop("StatisticsRefresh", true, function() return 0.75 end, statisticsTick)
  setLoop("NextGoalRefresh", true, function() return 1 end, nextGoalTick)
 end

 local function unverifiedControl(actionName)
  local definition = RemoteSchema.GameRequest.actions[actionName]
  if not definition or definition.status ~= "verified" then
   notifyOnce("unverified:" .. actionName, "Unverified", "Unverified: needs more data")
  end
 end

 local function stopAll()
  for _, toggle in ipairs(automationToggles) do
   pcall(function() toggle:Set(false) end)
  end
  for name in pairs(generation) do
   generation[name] = generation[name] + 1
  end
  table.clear(loopActive)
  clearScheduler()
  hideMarker()
  applyLoops()
  startCoreLoops()
  Gui:Notify({Title = "Automation", Content = "All automation stopped", Duration = 3})
 end

 local function raycastDestination(input)
  local camera = Workspace.CurrentCamera
  if not camera then
   return nil
  end
  local ray
  if input.UserInputType == Enum.UserInputType.Touch then
   ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
  else
   local location = UserInputService:GetMouseLocation()
   ray = camera:ViewportPointToRay(location.X, location.Y)
  end
  local params = RaycastParams.new()
  params.FilterType = Enum.RaycastFilterType.Exclude
  local filter = {}
  if LocalPlayer.Character then
   table.insert(filter, LocalPlayer.Character)
  end
  params.FilterDescendantsInstances = filter
  local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
  if not result then
   return nil
  end
  if result.Position.Y < Workspace.FallenPartsDestroyHeight then
   return nil
  end
  local _, humanoid, rootPart = getCharacter()
  if not humanoid or not rootPart then
   return nil
  end
  return result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
 end

 local function handleClickInput(input, gameProcessed)
  if not state.clickDestination or gameProcessed then
   return
  end
  if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
   return
  end
  local destination = raycastDestination(input)
  if not destination then
   if os.clock() - state.lastNoDestinationAt > 4 then
    state.lastNoDestinationAt = os.clock()
    Gui:Notify({Title = "Click Destination", Content = "No valid destination", Duration = 2})
   end
   return
  end
  submitManualMove("ManualClick", GameData.ProgressChain.MovementPriority.ManualClick, "ClickTarget", destination)
 end

 local function selectedTargetPosition()
  if state.selectedTarget == "Plot Spawn" then
   local spawnPart = getPlotSpawn()
   return spawnPart and spawnPart.Position + Vector3.new(0, 3.5, 0) or nil
  end
  local zone = getTrainingZone()
  return zone and zone.Position + Vector3.new(0, 3, 0) or nil
 end

 local function resolveRemotes()
  local folder = ReplicatedStorage:WaitForChild("Remotes", 10)
  local names = {}
  for name in pairs(RemoteSchema) do
   table.insert(names, name)
  end
  table.sort(names)
  local found, missing = 0, {}
  for _, name in ipairs(names) do
   local definition = RemoteSchema[name]
   local remote = folder and resolve(ReplicatedStorage, table.unpack(definition.path)) or nil
   if remote and remote:IsA(definition.kind) then
    remotes[name] = remote
    found = found + 1
   else
    table.insert(missing, name)
   end
  end
  local content = string.format("Remotes found: %d of %d", found, #names)
  if #missing > 0 then
   local shown = {}
   for index = 1, math.min(3, #missing) do
    table.insert(shown, missing[index])
   end
   content = content .. ". Missing: " .. table.concat(shown, ", ")
  end
  Gui:Notify({Title = "Startup Check", Content = content, Duration = 5})
 end

 resolveRemotes()

 if remotes.GameSync then
  table.insert(connections, remotes.GameSync.OnClientEvent:Connect(function(snapshot)
   if type(snapshot) == "table" then
    state.snapshot = snapshot
   end
  end))
 end
 if remotes.GameNotify then
  table.insert(connections, remotes.GameNotify.OnClientEvent:Connect(function(eventName, payload)
   if eventName == "BoostOffer" and type(payload) == "table" and payload.id ~= nil then
    state.boostId = payload.id
   end
  end))
 end
 table.insert(connections, UserInputService.InputBegan:Connect(handleClickInput))
 table.insert(connections, LocalPlayer.AttributeChanged:Connect(markStatsDirty))
 table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
  if child.Name == "leaderstats" then
   bindLeaderstats(child)
  end
 end))
 bindLeaderstats(LocalPlayer:FindFirstChild("leaderstats"))

 local virtualUser = nil
 pcall(function()
  virtualUser = game:GetService("VirtualUser")
 end)
 table.insert(connections, LocalPlayer.Idled:Connect(function()
  if state.antiAfk and virtualUser then
   pcall(function()
    virtualUser:CaptureController()
    virtualUser:ClickButton2(Vector2.new())
   end)
  end
 end))

 local flagPrefix = "LNCH_"
 local tabIcon = 4483362458
 local buttonBusy = {}

 local function guarded(key, fn)
  return function()
   if buttonBusy[key] then
    return
   end
   buttonBusy[key] = true
   task.spawn(function()
    pcall(fn)
    task.wait(0.5)
    buttonBusy[key] = nil
   end)
  end
 end

 local function addAutomationToggle(tab, name, description, flag, stateKey)
  local toggle = tab:CreateToggle({
   Name = name,
   Description = description,
   Flag = flagPrefix .. flag,
   CurrentValue = false,
   Callback = function(value)
    state[stateKey] = value and true or false
    applyLoops()
   end,
  })
  table.insert(automationToggles, toggle)
  return toggle
 end

 local statsTab = Window:CreateTab("Statistics", tabIcon)
 statsTab:CreateSection({Name = "Live Data", Description = "Read-only values refreshed from your player."})
 local _, _, _, leaderController = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
 statsLeaderController = leaderController
 local _, _, _, attributeController = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
 statsAttributeController = attributeController

 local farmTab = Window:CreateTab("Auto Farm", tabIcon)
 farmTab:CreateSection({Name = "Training And Dropping", Description = "Earn power and drop animals using the game's own remotes."})
 addAutomationToggle(farmTab, "Auto Train", "Moves into your training circle and keeps training. Uses TrainHit and Training only when the game's own training is not running.", "AutoTrain", "autoTrain")
 farmTab:CreateSlider({
  Name = "Train Session Seconds",
  Description = "Length of one training session before the next one is queued.",
  Range = {10, 120},
  Increment = 5,
  CurrentValue = 40,
  Suffix = "s",
  Flag = flagPrefix .. "TrainSession",
  Callback = function(value)
   state.trainSession = value
  end,
 })
 addAutomationToggle(farmTab, "Auto Drop", "Turns on the game's Auto Drop once unlocked at power 250 (Desert). Pauses while Auto Train is active.", "AutoDrop", "autoDrop")
 farmTab:CreateToggle({
  Name = "Perfect Drop",
  Description = "While Auto Drop is on, every throw uses the full power meter (maximum bonus) instead of the random 5 to 10 bonus.",
  Flag = flagPrefix .. "PerfectDrop",
  CurrentValue = true,
  Callback = function(value)
   state.perfectDrop = value and true or false
   applyLoops()
  end,
 })
 addAutomationToggle(farmTab, "Auto Boost", "Accepts the x2 training boost offer when training is active.", "AutoBoost", "autoBoost")

 local progressTab = Window:CreateTab("Progress", tabIcon)
 progressTab:CreateSection({Name = "Progress Chain", Description = "Earn, spend, unlock. Follows the game's real purchase order."})
 local masterToggle = progressTab:CreateToggle({
  Name = "Auto Progress",
  Description = "Runs Auto Train, Auto Boost, cannon, ball and plot purchases, and equip loops together.",
  Flag = flagPrefix .. "AutoProgress",
  CurrentValue = false,
  Callback = function(value)
   state.master = value and true or false
   applyLoops()
  end,
 })
 table.insert(automationToggles, masterToggle)
 addAutomationToggle(progressTab, "Auto Upgrade Cannon", "Buys the next cannon when you can afford it and training is active.", "AutoCannon", "autoCannon")
 addAutomationToggle(progressTab, "Auto Buy Ball", "Buys the next unowned ball when you can afford it.", "AutoBall", "autoBall")
 addAutomationToggle(progressTab, "Auto Plot Upgrade", "Buys the next plot upgrade when the price is covered.", "AutoPlot", "autoPlot")
 addAutomationToggle(progressTab, "Auto Equip Best Ball", "Equips the highest luck ball you own.", "AutoEquipBall", "autoEquipBall")
 addAutomationToggle(progressTab, "Auto Equip Best Animals", "Places your best animals on your plot.", "AutoEquipBest", "autoEquipBest")
 progressTab:CreateSlider({
  Name = "Spend Loop Delay",
  Description = "Seconds between purchase checks. One purchase at most per check.",
  Range = {0.5, 10},
  Increment = 0.5,
  CurrentValue = 2,
  Suffix = "s",
  Flag = flagPrefix .. "SpendDelay",
  Callback = function(value)
   state.spendDelay = value
  end,
 })
 progressTab:CreateSlider({
  Name = "Equip Best Interval",
  Description = "Seconds between Equip Best Animals requests.",
  Range = {5, 60},
  Increment = 5,
  CurrentValue = 15,
  Suffix = "s",
  Flag = flagPrefix .. "EquipBestDelay",
  Callback = function(value)
   state.equipBestDelay = value
  end,
 })
 local _, _, _, goalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
 nextGoalController = goalController

 local teleportTab = Window:CreateTab("Teleport", tabIcon)
 teleportTab:CreateSection({Name = "Movement", Description = "All character movement goes through one scheduler."})
 teleportTab:CreateDropdown({
  Name = "Movement Method",
  Description = "How the character moves to a destination.",
  Options = {"Teleport", "Tween", "Click To Move"},
  CurrentOption = "Teleport",
  Flag = flagPrefix .. "MovementMethod",
  Callback = function(option)
   if type(option) == "string" then
    state.movementMethod = option
   end
  end,
 })
 teleportTab:CreateToggle({
  Name = "Click Destination",
  Description = "When on, your next click or tap sets a destination. Off by default so game clicks are never hijacked.",
  CurrentValue = false,
  Callback = function(value)
   state.clickDestination = value and true or false
   if not value then
    removeJobs("ManualClick")
    hideMarker()
   end
  end,
 })
 teleportTab:CreateToggle({
  Name = "Show Destination Marker",
  Description = "Shows a small marker at the chosen destination.",
  Flag = flagPrefix .. "ShowMarker",
  CurrentValue = true,
  Callback = function(value)
   state.showMarker = value and true or false
   if not value then
    hideMarker()
   end
  end,
 })
 teleportTab:CreateToggle({
  Name = "Use Pathfinding",
  Description = "Click To Move follows pathfinding waypoints instead of walking straight.",
  Flag = flagPrefix .. "UsePathfinding",
  CurrentValue = false,
  Callback = function(value)
   state.usePathfinding = value and true or false
  end,
 })
 teleportTab:CreateToggle({
  Name = "Return To Origin When Idle",
  Description = "Moves back to where you started once every queued movement job has finished.",
  Flag = flagPrefix .. "ReturnOrigin",
  CurrentValue = true,
  Callback = function(value)
   state.returnToOrigin = value and true or false
  end,
 })
 teleportTab:CreateSlider({
  Name = "Tween Speed",
  Description = "Studs per second used by the Tween method.",
  Range = {16, 200},
  Increment = 4,
  CurrentValue = 60,
  Suffix = " studs/s",
  Flag = flagPrefix .. "TweenSpeed",
  Callback = function(value)
   state.tweenSpeed = value
  end,
 })
 teleportTab:CreateSlider({
  Name = "Arrival Distance",
  Description = "How close counts as arrived when walking.",
  Range = {2, 20},
  Increment = 1,
  CurrentValue = 4,
  Suffix = " studs",
  Flag = flagPrefix .. "ArrivalDistance",
  Callback = function(value)
   state.arrivalDistance = value
  end,
 })
 teleportTab:CreateSlider({
  Name = "Move Timeout",
  Description = "Seconds before walking gives up and falls back to Tween.",
  Range = {3, 30},
  Increment = 1,
  CurrentValue = 10,
  Suffix = "s",
  Flag = flagPrefix .. "MoveTimeout",
  Callback = function(value)
   state.moveTimeout = value
  end,
 })
 teleportTab:CreateDropdown({
  Name = "Destination",
  Description = "Target used by Move To Selected.",
  Options = {"Training Circle", "Plot Spawn"},
  CurrentOption = "Training Circle",
  Flag = flagPrefix .. "Destination",
  Callback = function(option)
   if type(option) == "string" then
    state.selectedTarget = option
   end
  end,
 })
 teleportTab:CreateButton({
  Name = "Move To Selected",
  Description = "Moves to the selected destination with the selected movement method.",
  Interact = "Move",
  Callback = guarded("MoveSelected", function()
   local position = selectedTargetPosition()
   if not position then
    notifyOnce("noTarget", "Teleport", "Destination was not found")
    return
   end
   submitManualMove("ManualMove", GameData.ProgressChain.MovementPriority.ManualMove, state.selectedTarget, position)
  end),
 })
 teleportTab:CreateButton({
  Name = "Cancel Movement",
  Description = "Cancels the manual click job and the current manual movement only.",
  Interact = "Cancel",
  Callback = function()
   removeJobs("ManualClick")
   removeJobs("ManualMove")
   hideMarker()
  end,
 })

 local utilsTab = Window:CreateTab("Utils", tabIcon)
 utilsTab:CreateSection({Name = "Utilities", Description = "Safety switches and one-shot actions."})
 utilsTab:CreateButton({
  Name = "Stop All Automation",
  Description = "Turns every automation off, clears queued movement and stops all loops.",
  Interact = "Stop",
  Callback = stopAll,
 })
 utilsTab:CreateToggle({
  Name = "Anti AFK",
  Description = "Prevents the idle kick by simulating input when Roblox reports you idle.",
  Flag = flagPrefix .. "AntiAfk",
  CurrentValue = false,
  Callback = function(value)
   state.antiAfk = value and true or false
  end,
 })
 utilsTab:CreateButton({
  Name = "Claim Offline Earnings",
  Description = "Claims cash earned while you were away.",
  Interact = "Claim",
  Callback = guarded("ClaimOffline", function()
   local ok, result = request("ClaimOffline")
   if ok then
    Gui:Notify({Title = "Offline Earnings", Content = "Claimed " .. valueToText(result.amount or 0), Duration = 3})
   else
    Gui:Notify({Title = "Offline Earnings", Content = "Nothing to claim", Duration = 3})
   end
  end),
 })
 utilsTab:CreateInput({
  Name = "Redeem Code",
  Description = "Type a code, then press Redeem Code.",
  PlaceholderText = "Enter code",
  CurrentValue = "",
  Callback = function(text)
   state.redeemCode = tostring(text or "")
  end,
 })
 utilsTab:CreateButton({
  Name = "Redeem Code Now",
  Description = "Sends the typed code to the game.",
  Interact = "Redeem",
  Callback = guarded("RedeemCode", function()
   if state.redeemCode == "" then
    Gui:Notify({Title = "Redeem Code", Content = "Enter a code first", Duration = 3})
    return
   end
   local ok, result = request("RedeemCode", state.redeemCode)
   local message = type(result) == "table" and result.msg or nil
   Gui:Notify({Title = "Redeem Code", Content = message or (ok and "Redeemed" or "Rejected"), Duration = 3})
  end),
 })

 local experimentalTab = Window:CreateTab("Experimental", tabIcon)
 experimentalTab:CreateSection({Name = "Experimental", Description = "Irreversible or unverified actions. Use with care."})
 experimentalTab:CreateDropdown({
  Name = "Minimum Rarity",
  Description = "Auto Sell keeps animals at or above this rarity and sells only those below it.",
  Options = GameData.RarityOrder,
  CurrentOption = GameData.RarityOrder[1],
  Flag = flagPrefix .. "MinimumRarity",
  Callback = function(option)
   if type(option) == "string" and GameData.RarityRank[option] then
    state.minimumRarity = option
   end
  end,
 })
 local sellToggle = nil
 sellToggle = experimentalTab:CreateToggle({
  Name = "Auto Sell Below Rarity",
  Description = "WARNING: sells unplaced, unfavourited animals below Minimum Rarity. Cannot be undone.",
  CurrentValue = false,
  Callback = function(value)
   if value then
    Gui:ConfirmationAction({
     Title = "Auto Sell",
     Message = "Sell every unplaced and unfavourited animal below the Minimum Rarity? This cannot be undone.",
     ConfirmText = "Enable",
     CancelText = "Cancel",
     OnConfirm = function()
      state.autoSell = true
      applyLoops()
     end,
     OnCancel = function()
      sellToggle:Set(false)
     end,
    })
    return
   end
   state.autoSell = false
   applyLoops()
  end,
 })
 table.insert(automationToggles, sellToggle)
 experimentalTab:CreateButton({
  Name = "Sell All Animals",
  Description = "WARNING: asks the server to sell animals. Cannot be undone.",
  Interact = "Sell All",
  Callback = function()
   Gui:ConfirmationAction({
    Title = "Sell All",
    Message = "Sell all animals the server allows? This cannot be undone.",
    ConfirmText = "Sell",
    CancelText = "Cancel",
    OnConfirm = guarded("SellAll", function()
     local ok, result = request("SellAll")
     if ok then
      Gui:Notify({Title = "Sell All", Content = "Sold " .. valueToText(result.count or 0) .. " animals for " .. valueToText(result.cash or 0), Duration = 4})
     else
      Gui:Notify({Title = "Sell All", Content = type(result) == "table" and result.msg or "Rejected", Duration = 3})
     end
    end),
   })
  end,
 })
 experimentalTab:CreateButton({
  Name = "Throw Once",
  Description = "Unverified: the throw reply and flight timing are not fully known.",
  Interact = "Throw",
  Callback = function()
   unverifiedControl("Throw")
  end,
 })
 experimentalTab:CreateButton({
  Name = "Hatch Held Egg",
  Description = "Unverified: the hatch position rules are not fully known.",
  Interact = "Hatch",
  Callback = function()
   unverifiedControl("HatchEgg")
  end,
 })
 experimentalTab:CreateButton({
  Name = "Claim Index Rewards",
  Description = "Unverified: the index claim key format is not known.",
  Interact = "Claim",
  Callback = function()
   unverifiedControl("ClaimIndex")
  end,
 })

 local function unload()
  state.unloaded = true
  for name in pairs(generation) do
   generation[name] = generation[name] + 1
  end
  releasePerfect()
  if state.autoDropOwned then
   pcall(request, "AutoDropSet", false)
  end
  clearScheduler()
  MovementEngine.cancelTween()
  for _, connection in ipairs(connections) do
   pcall(function() connection:Disconnect() end)
  end
  for _, connection in ipairs(statConnections) do
   pcall(function() connection:Disconnect() end)
  end
  table.clear(connections)
  table.clear(statConnections)
  if MovementEngine.marker then
   pcall(function() MovementEngine.marker:Destroy() end)
   MovementEngine.marker = nil
  end
 end

 applyLoops()
 startCoreLoops()

 return {
  Tabs = {statsTab, farmTab, progressTab, teleportTab, utilsTab, experimentalTab},
  Unload = unload,
 }
end

return Framework