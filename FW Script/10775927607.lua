local Framework = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 30)
local connections = {}
local generation = {}
local state = {
autoHatch = false,
autoBuyCart = false,
autoRebirth = false,
autoClaimPlaytime = false,
autoClaimDaily = false,
autoClaimQuest = false,
autoTrainingBonus = false,
autoAuraRoll = false,
autoEquipBest = false,
autoThrow = false,
autoProgress = false,
selectedEgg = 1,
selectedCart = 1,
hatchCount = 1,
minRarity = 1,
movementMethod = "Teleport",
clickDestination = false,
showMarker = true,
usePathfinding = false,
tweenSpeed = 50,
arrivalDistance = 4,
moveTimeout = 15,
attackRange = 12,
mobTimeout = 20,
healthTrigger = 20,
finishAction = "None",
resumeAfterFinish = true,
resumeHealth = 100,
startingStage = 1,
loopLastStage = false,
targetPriority = "Nearest",
destination = nil,
manualJobActive = false,
currentJob = nil,
originPosition = nil,
schedulerBusy = false,
healthFlag = false,
statsDirty = true,
walkSpeed = 16,
jumpPower = 50,
jumpHeight = 7.2
}
local remotes = {}
local resolvedCount = 0
local missingCount = 0
local missingNames = {}
local GameData = {
Carts = {},
Eggs = {},
Pets = {},
Treadmills = {},
Trails = {},
Auras = {},
AuraDice = {},
Worlds = {},
Potions = {},
Products = {},
Passes = {},
PowerBoosts = {},
DailyRewards = {},
PlaytimeRewards = {},
ThrowGrades = {},
QuestChapters = {},
FuseTiers = {},
PetRarities = {},
AuraTiers = {},
Zones = {},
RarityOrder = {},
Inferred = {},
Formulas = {}
}
local RemoteSchema = {}
GameData.PetRarities = {
{index = 1, name = "Common", color = Color3.fromRGB(215, 215, 225)},
{index = 2, name = "Uncommon", color = Color3.fromRGB(90, 225, 70)},
{index = 3, name = "Rare", color = Color3.fromRGB(70, 170, 255)},
{index = 4, name = "Epic", color = Color3.fromRGB(190, 90, 255)},
{index = 5, name = "HUGE", color = Color3.fromRGB(255, 200, 40)},
{index = 6, name = "TITANIC", color = Color3.fromRGB(255, 70, 150)}
}
GameData.RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "HUGE", "TITANIC"}
GameData.AuraTiers = {
{index = 1, name = "Common", color = Color3.fromRGB(215, 215, 225)},
{index = 2, name = "Uncommon", color = Color3.fromRGB(90, 225, 70)},
{index = 3, name = "Rare", color = Color3.fromRGB(70, 170, 255)},
{index = 4, name = "Epic", color = Color3.fromRGB(190, 90, 255)},
{index = 5, name = "Legendary", color = Color3.fromRGB(255, 195, 40)},
{index = 6, name = "Mythic", color = Color3.fromRGB(255, 70, 150)},
{index = 7, name = "Divine", rainbow = true}
}
GameData.Carts = {
{index = 1, key = "Pebble", name = "Pebble", price = 0, power = 1, world = 1},
{index = 2, key = "Sandstone", name = "Sandstone", price = 250, power = 2, world = 1},
{index = 3, key = "CopperRock", name = "Copper Rock", price = 750, power = 5, world = 1},
{index = 4, key = "IceRock", name = "Ice Rock", price = 2000, power = 7, world = 1},
{index = 5, key = "LavaRock", name = "Lava Rock", price = 4500, power = 10, world = 1},
{index = 6, key = "EmeraldGeode", name = "Emerald Geode", price = 9000, power = 15, world = 1},
{index = 7, key = "GoldNugget", name = "Gold Nugget", price = 16000, power = 20, world = 1},
{index = 8, key = "Amethyst", name = "Amethyst", price = 28000, power = 30, world = 1},
{index = 9, key = "Meteorite", name = "Meteorite", price = 45000, power = 40, world = 1},
{index = 10, key = "GalaxyRock", name = "Galaxy Rock", price = 70000, power = 50, world = 1},
{index = 11, key = "DiamondRock", name = "Diamond Rock", price = 110000, power = 65, world = 1},
{index = 12, key = "RainbowRock", name = "Rainbow Rock", price = 170000, power = 80, world = 1},
{index = 13, key = "VoidRock", name = "Void Rock", price = 260000, power = 100, world = 1},
{index = 14, key = "ThunderRock", name = "Thunder Rock", price = 0, power = 500, world = 1, pass = "thunderRock", special = true, better = 1, wins = 2},
{index = 15, key = "BeachPebble", name = "Beach Pebble", price = 40000, power = 130, world = 2},
{index = 16, key = "CoralRock", name = "Coral Rock", price = 80000, power = 170, world = 2},
{index = 17, key = "BarnacleStone", name = "Barnacle Stone", price = 150000, power = 220, world = 2},
{index = 18, key = "Cannonball", name = "Cannonball", price = 260000, power = 280, world = 2},
{index = 19, key = "AnchorStone", name = "Anchor Stone", price = 420000, power = 350, world = 2},
{index = 20, key = "PearlRock", name = "Pearl Rock", price = 650000, power = 440, world = 2},
{index = 21, key = "SeaGlass", name = "Sea Glass", price = 900000, power = 540, world = 2},
{index = 22, key = "DoubloonRock", name = "Doubloon Rock", price = 1200000, power = 660, world = 2},
{index = 23, key = "SkullStone", name = "Skull Stone", price = 1600000, power = 800, world = 2},
{index = 24, key = "TreasureRock", name = "Treasure Rock", price = 2100000, power = 960, world = 2},
{index = 25, key = "KrakenStone", name = "Kraken Stone", price = 2700000, power = 1150, world = 2},
{index = 26, key = "BlackPearl", name = "Black Pearl", price = 3400000, power = 1400, world = 2},
{index = 27, key = "CaptainsCrown", name = "Captain's Crown", price = 4200000, power = 1700, world = 2},
{index = 28, key = "MossyRock", name = "Mossy Rock", price = 5000000, power = 2200, world = 3},
{index = 29, key = "MudStone", name = "Mud Stone", price = 9000000, power = 2700, world = 3},
{index = 30, key = "BambooRock", name = "Bamboo Rock", price = 15000000, power = 3300, world = 3},
{index = 31, key = "VineRock", name = "Vine Rock", price = 23000000, power = 4000, world = 3},
{index = 32, key = "CoconutRock", name = "Coconut Rock", price = 33000000, power = 4900, world = 3},
{index = 33, key = "JadeStone", name = "Jade Stone", price = 46000000, power = 6000, world = 3},
{index = 34, key = "TikiRock", name = "Tiki Rock", price = 62000000, power = 7300, world = 3},
{index = 35, key = "AmberRock", name = "Amber", price = 82000000, power = 8800, world = 3},
{index = 36, key = "OrchidStone", name = "Orchid Stone", price = 105000000, power = 10500, world = 3},
{index = 37, key = "TigersEye", name = "Tiger's Eye", price = 135000000, power = 12500, world = 3},
{index = 38, key = "EmeraldIdol", name = "Emerald Idol", price = 170000000, power = 15000, world = 3},
{index = 39, key = "SunStone", name = "Sun Stone", price = 215000000, power = 18000, world = 3},
{index = 40, key = "JungleCrown", name = "Jungle Crown", price = 270000000, power = 22000, world = 3},
{index = 41, key = "ClayRock", name = "Clay Rock", price = 200000000, power = 28000, world = 4},
{index = 42, key = "BouncyRock", name = "Bouncy Rock", price = 350000000, power = 34000, world = 4},
{index = 43, key = "MarbleRock", name = "Marble", price = 600000000, power = 42000, world = 4},
{index = 44, key = "BrickRock", name = "Brick Rock", price = 1100000000, power = 51000, world = 4},
{index = 45, key = "DiceRock", name = "Dice Rock", price = 2200000000, power = 62000, world = 4},
{index = 46, key = "YoyoStone", name = "Yo-Yo Stone", price = 4000000000, power = 76000, world = 4},
{index = 47, key = "CrayonRock", name = "Crayon Rock", price = 7000000000, power = 93000, world = 4},
{index = 48, key = "DuckyRock", name = "Ducky Rock", price = 12000000000, power = 112000, world = 4},
{index = 49, key = "TeddyRock", name = "Teddy Rock", price = 20000000000, power = 135000, world = 4},
{index = 50, key = "WindUpRock", name = "Wind-Up Rock", price = 34000000000, power = 160000, world = 4},
{index = 51, key = "RobotRock", name = "Robot Rock", price = 56000000000, power = 190000, world = 4},
{index = 52, key = "RocketRock", name = "Rocket Rock", price = 88000000000, power = 230000, world = 4},
{index = 53, key = "ToyCrown", name = "Toy Crown", price = 130000000000, power = 280000, world = 4},
{index = 54, key = "SeaStone", name = "Sea Stone", price = 8000000000, power = 360000, world = 5},
{index = 55, key = "KelpRock", name = "Kelp Rock", price = 20000000000, power = 440000, world = 5},
{index = 56, key = "BubbleRock", name = "Bubble Rock", price = 40000000000, power = 540000, world = 5},
{index = 57, key = "ClamRock", name = "Clam Rock", price = 77000000000, power = 660000, world = 5},
{index = 58, key = "UrchinRock", name = "Urchin Rock", price = 190000000000, power = 800000, world = 5},
{index = 59, key = "MarbleChunk", name = "Marble Chunk", price = 350000000000, power = 980000, world = 5},
{index = 60, key = "AquaCrystal", name = "Aqua Crystal", price = 600000000000, power = 1200000, world = 5},
{index = 61, key = "GlowStone", name = "Glow Stone", price = 1000000000000, power = 1450000, world = 5},
{index = 62, key = "RuneStone", name = "Rune Stone", price = 1500000000000, power = 1750000, world = 5},
{index = 63, key = "TridentRock", name = "Trident Rock", price = 2300000000000, power = 2100000, world = 5},
{index = 64, key = "AbyssStone", name = "Abyss Stone", price = 4000000000000, power = 2500000, world = 5},
{index = 65, key = "PoseidonOrb", name = "Poseidon's Orb", price = 6300000000000, power = 3000000, world = 5},
{index = 66, key = "AtlantisCrown", name = "Atlantis Crown", price = 9200000000000, power = 3600000, world = 5},
{index = 67, key = "DiamondKing", name = "Diamond King", price = 0, power = 1500, world = 1, pass = "diamondKing", special = true, better = 3, wins = 3},
{index = 68, key = "BlackHole", name = "Black Hole", price = 0, power = 5000, world = 1, pass = "blackHole", special = true, better = 10, wins = 5}
}
GameData.Eggs = {
{index = 1, key = "BasicEgg", name = "Basic", slot = 5, price = 250, world = 1},
{index = 2, key = "ForestEgg", name = "Forest", slot = 4, price = 1200, world = 1},
{index = 3, key = "FarmEgg", name = "Farm", slot = 2, price = 5000, world = 1},
{index = 4, key = "OceanEgg", name = "Ocean", slot = 1, price = 15000, world = 1},
{index = 5, key = "CrystalEgg", name = "Crystal", slot = 3, price = 0, world = 1, robux = true},
{index = 6, key = "DinoEgg", name = "Dino", slot = 7, price = 0, world = 1, robux = true, special = true},
{index = 7, key = "ShellEgg", name = "Shell", slot = 15, price = 30000, world = 2},
{index = 8, key = "BarrelEgg", name = "Barrel", slot = 14, price = 100000, world = 2},
{index = 9, key = "AnchorEgg", name = "Anchor", slot = 12, price = 300000, world = 2},
{index = 10, key = "TreasureEgg", name = "Treasure", slot = 11, price = 750000, world = 2},
{index = 11, key = "CaptainEgg", name = "Captain", slot = 13, price = 0, world = 2, robux = true},
{index = 12, key = "JungleEgg", name = "Jungle", slot = 25, price = 1000000, world = 3},
{index = 13, key = "BambooEgg", name = "Bamboo", slot = 24, price = 3000000, world = 3},
{index = 14, key = "TikiEgg", name = "Tiki", slot = 22, price = 9000000, world = 3},
{index = 15, key = "TempleEgg", name = "Temple", slot = 21, price = 22000000, world = 3},
{index = 16, key = "IdolEgg", name = "Idol", slot = 23, price = 0, world = 3, robux = true},
{index = 17, key = "BlockEgg", name = "Block", slot = 35, price = 30000000, world = 4},
{index = 18, key = "PlushEgg", name = "Plush", slot = 34, price = 170000000, world = 4},
{index = 19, key = "WindUpEgg", name = "Wind-Up", slot = 32, price = 600000000, world = 4},
{index = 20, key = "ArcadeEgg", name = "Arcade", slot = 31, price = 1500000000, world = 4},
{index = 21, key = "ToyBoxEgg", name = "Toy Box", slot = 33, price = 0, world = 4, robux = true},
{index = 22, key = "BubbleEgg", name = "Bubble", slot = 45, price = 2000000000, world = 5},
{index = 23, key = "ReefEgg", name = "Reef", slot = 44, price = 12000000000, world = 5},
{index = 24, key = "AbyssEgg", name = "Abyss", slot = 42, price = 45000000000, world = 5},
{index = 25, key = "TridentEgg", name = "Trident", slot = 41, price = 110000000000, world = 5},
{index = 26, key = "PoseidonEgg", name = "Poseidon", slot = 43, price = 0, world = 5, robux = true}
}
GameData.Treadmills = {
{index = 1, boost = 1, rebirths = 0, world = 1},
{index = 2, boost = 3, rebirths = 1, world = 1},
{index = 3, boost = 10, rebirths = 2, world = 1},
{index = 4, boost = 25, rebirths = 3, world = 1},
{index = 5, boost = 60, rebirths = 4, world = 1},
{index = 6, boost = 100, rebirths = 0, world = 1, robux = 99, pass = 2079746457, name = "Golden Training"},
{index = 7, boost = 250, rebirths = 0, world = 1, robux = 249, pass = 2078786431, name = "Cosmic Training"},
{index = 8, boost = 1000, rebirths = 0, world = 1, robux = 599, pass = 2078360441, name = "Hacker Training"},
{index = 9, boost = 150, rebirths = 0, world = 2},
{index = 10, boost = 400, rebirths = 6, world = 2},
{index = 11, boost = 1000, rebirths = 7, world = 2},
{index = 12, boost = 2500, rebirths = 8, world = 2},
{index = 13, boost = 6000, rebirths = 9, world = 2},
{index = 14, boost = 10000, rebirths = 0, world = 2, robux = 99, passOf = 6, name = "Golden Training"},
{index = 15, boost = 25000, rebirths = 0, world = 2, robux = 249, passOf = 7, name = "Cosmic Training"},
{index = 16, boost = 100000, rebirths = 0, world = 2, robux = 599, passOf = 8, name = "Hacker Training"},
{index = 17, boost = 15000, rebirths = 0, world = 3},
{index = 18, boost = 40000, rebirths = 11, world = 3},
{index = 19, boost = 100000, rebirths = 12, world = 3},
{index = 20, boost = 250000, rebirths = 13, world = 3},
{index = 21, boost = 600000, rebirths = 14, world = 3},
{index = 22, boost = 1000000, rebirths = 0, world = 3, robux = 99, passOf = 6, name = "Golden Training"},
{index = 23, boost = 2500000, rebirths = 0, world = 3, robux = 249, passOf = 7, name = "Cosmic Training"},
{index = 24, boost = 10000000, rebirths = 0, world = 3, robux = 599, passOf = 8, name = "Hacker Training"},
{index = 25, boost = 1500000, rebirths = 0, world = 4},
{index = 26, boost = 4000000, rebirths = 16, world = 4},
{index = 27, boost = 10000000, rebirths = 17, world = 4},
{index = 28, boost = 25000000, rebirths = 18, world = 4},
{index = 29, boost = 60000000, rebirths = 19, world = 4},
{index = 30, boost = 100000000, rebux = 99, world = 4, robux = 99, passOf = 6, name = "Golden Training"},
{index = 31, boost = 250000000, rebirths = 0, world = 4, robux = 249, passOf = 7, name = "Cosmic Training"},
{index = 32, boost = 1000000000, rebirths = 0, world = 4, robux = 599, passOf = 8, name = "Hacker Training"},
{index = 33, boost = 150000000, rebirths = 0, world = 5},
{index = 34, boost = 400000000, rebirths = 21, world = 5},
{index = 35, boost = 1000000000, rebirths = 22, world = 5},
{index = 36, boost = 2500000000, rebirths = 23, world = 5},
{index = 37, boost = 6000000000, rebirths = 24, world = 5},
{index = 38, boost = 10000000000, rebirths = 0, world = 5, robux = 99, passOf = 6, name = "Golden Training"},
{index = 39, boost = 25000000000, rebirths = 0, world = 5, robux = 249, passOf = 7, name = "Cosmic Training"},
{index = 40, boost = 100000000000, rebirths = 0, world = 5, robux = 599, passOf = 8, name = "Hacker Training"}
}
GameData.Trails = {
{index = 1, name = "Dust Trail", boost = 1.2, price = 2000},
{index = 2, name = "Leaf Storm Trail", boost = 1.3, price = 8000},
{index = 3, name = "Cannon Smoke Trail", boost = 1.4, price = 700000},
{index = 4, name = "Pirate Gold Trail", boost = 1.5, price = 5000000},
{index = 5, name = "Jungle Vine Trail", boost = 1.6, price = 80000000},
{index = 6, name = "Firefly Trail", boost = 1.7, price = 150000000},
{index = 7, name = "Toy Confetti Trail", boost = 1.8, price = 6000000000},
{index = 8, name = "Toy Rocket Trail", boost = 1.9, price = 40000000000},
{index = 9, name = "Disco Trail", boost = 2, pass = "discoTrail"},
{index = 10, name = "Black Friday Trail", boost = 3, pass = "blackFridayTrail"},
{index = 11, name = "Lucky Clover Trail", boost = 1.5, daily = true},
{index = 12, name = "Bubble Stream Trail", boost = 2, price = 700000000000},
{index = 13, name = "Abyss Glow Trail", boost = 2.1, price = 4000000000000}
}
GameData.Auras = {
{index = 1, key = "Dust", name = "Dust", chance = 2, tier = 1, power = 1.05},
{index = 2, key = "Breeze", name = "Breeze", chance = 3, tier = 1, power = 1.08},
{index = 3, key = "Moss", name = "Moss", chance = 4, tier = 1, power = 1.1},
{index = 4, key = "Sparkle", name = "Sparkle", chance = 6, tier = 2, power = 1.12, wins = 1.02},
{index = 5, key = "Dewdrop", name = "Dewdrop", chance = 10, tier = 2, power = 1.15},
{index = 6, key = "Frostbite", name = "Frostbite", chance = 15, tier = 2, power = 1.2, wins = 1.05},
{index = 7, key = "GravelStorm", name = "Gravel Storm", chance = 25, tier = 3, power = 1.25},
{index = 8, key = "LuckyLeaf", name = "Lucky Leaf", chance = 40, tier = 3, power = 1.3, wins = 1.1},
{index = 9, key = "Meteor", name = "Meteor", chance = 75, tier = 3, power = 1.4, wins = 1.15},
{index = 10, key = "Thunderclap", name = "Thunderclap", chance = 150, tier = 4, power = 1.6},
{index = 11, key = "Quartz", name = "Quartz", chance = 300, tier = 4, power = 1.8, wins = 1.2},
{index = 12, key = "Sakura", name = "Sakura", chance = 750, tier = 4, power = 2},
{index = 13, key = "Tsunami", name = "Tsunami", chance = 2000, tier = 5, power = 2.5, wins = 1.3},
{index = 14, key = "Stardust", name = "Stardust", chance = 5000, tier = 5, power = 3, wins = 1.3},
{index = 15, key = "Sunflare", name = "Sunflare", chance = 12000, tier = 5, power = 3.5, wins = 1.5},
{index = 16, key = "NorthernLights", name = "Northern Lights", chance = 30000, tier = 6, power = 4.5, wins = 1.8},
{index = 17, key = "BloodMoon", name = "Blood Moon", chance = 80000, tier = 6, power = 6, wins = 2},
{index = 18, key = "Kaleidoscope", name = "Kaleidoscope", chance = 200000, tier = 7, power = 8, wins = 3},
{index = 19, key = "Colossus", name = "Colossus", chance = 500000, tier = 7, power = 10, wins = 4},
{index = 20, key = "BigBang", name = "Big Bang", chance = 1000000, tier = 7, power = 15, wins = 6}
}
GameData.AuraDice = {
{key = "auraGold", name = "Gold", luck = 100, id = 3730428877, robux = 19},
{key = "auraDiamond", name = "Diamond", luck = 1000, id = 3730428886, robux = 99},
{key = "auraCosmic", name = "Cosmic", luck = 10000, id = 3730428891, robux = 399}
}
GameData.Worlds = {
{index = 1, name = "World 1", title = "Rock Valley", rebirths = 0, built = true},
{index = 2, name = "World 2", title = "Pirate Cove", rebirths = 5, built = true},
{index = 3, name = "World 3", title = "Lost Jungle", rebirths = 10, built = true},
{index = 4, name = "World 4", title = "Toy World", rebirths = 15, built = true},
{index = 5, name = "World 5", title = "Atlantis", rebirths = 20, built = true}
}
GameData.Potions = {
{key = "Power", name = "Power Potion", boost = 2, productId = 3730428767, robux = 29, count = 3},
{key = "Wins", name = "Wins Potion", boost = 2, productId = 3730428772, robux = 39, count = 3},
{key = "Luck", name = "Luck Potion", boost = 2, productId = 3730428779, robux = 29, count = 3}
}
GameData.Products = {
{key = "power10K", name = "Mini Pack", id = 3730428667, minutes = 5, robux = 11},
{key = "power100K", name = "Medium Pack", id = 3730428674, minutes = 30, robux = 39},
{key = "power1M", name = "Massive Pack", id = 3730428682, minutes = 120, robux = 99},
{key = "skipRebirth", name = "Skip Rebirth", id = 3730428690, robux = 39},
{key = "offlineX5", name = "Offline x5", id = 3730428695, robux = 9},
{key = "bonus50", name = "x50 Power Bonus", id = 3733153085, robux = 9},
{key = "bonus100", name = "x100 Power Bonus", id = 3733153106, robux = 29}
}
GameData.Passes = {
{key = "doubleWins", name = "2x Wins", id = 2079884397, robux = 99},
{key = "autoLaunch", name = "Auto Launch", id = 2079422431, robux = 19},
{key = "discoTrail", name = "Disco Trail", id = 2079116443, robux = 149},
{key = "blackFridayTrail", name = "Black Friday Trail", id = 2078618431, robux = 259},
{key = "hatch8", name = "+8 Eggs", id = 2079482430, robux = 99},
{key = "hatch16", name = "+16 Eggs", id = 2079524448, robux = 249},
{key = "equip3", name = "+3 Pet Equips", id = 2079056442, robux = 199},
{key = "storage100", name = "+100 Pet Storage", id = 2078816438, robux = 99},
{key = "autoRebirth", name = "Auto Rebirth", id = 2079698428, robux = 59},
{key = "luckyRolls", name = "Lucky Rolls", id = 2080178438, robux = 99},
{key = "superLuckyRolls", name = "Super Lucky Rolls", id = 2079008431, robux = 299},
{key = "thunderRock", name = "Thunder Rock", id = 2079374439, robux = 199},
{key = "diamondKing", name = "Diamond King", id = 2089343671, robux = 599},
{key = "blackHole", name = "Black Hole", id = 2088275679, robux = 1199}
}
GameData.PowerBoosts = {
{tier = 1, power = 2, id = 3730428705, robux = 9},
{tier = 2, power = 4, id = 3730428714, robux = 19},
{tier = 3, power = 8, id = 3730428719, robux = 49},
{tier = 4, power = 16, id = 3730428727, robux = 149},
{tier = 5, power = 32, id = 3730428735, robux = 249},
{tier = 6, power = 64, id = 3730428740, robux = 399},
{tier = 7, power = 128, id = 3730428751, robux = 599},
{tier = 8, power = 256, id = 3730428761, robux = 999}
}
GameData.DailyRewards = {
{day = 1, kind = "potion", potion = "Power", amount = 1},
{day = 2, kind = "pet", pet = "LuckyCat"},
{day = 3, kind = "potion", potion = "Wins", amount = 1},
{day = 4, kind = "potion", potion = "Luck", amount = 2},
{day = 5, kind = "potion", potion = "Power", amount = 3},
{day = 6, kind = "potion", potion = "Wins", amount = 3},
{day = 7, kind = "pet", pet = "WeeklyLion"}
}
GameData.PlaytimeRewards = {
{slot = 1, minutes = 1, kind = "power", amount = 2},
{slot = 2, minutes = 2, kind = "wins", amount = 35},
{slot = 3, minutes = 4, kind = "egg", amount = 1},
{slot = 4, minutes = 6, kind = "potion", potion = "Power", amount = 1},
{slot = 5, minutes = 9, kind = "wins", amount = 100},
{slot = 6, minutes = 12, kind = "dice", dice = "auraGold", amount = 1},
{slot = 7, minutes = 15, kind = "potion", potion = "Wins", amount = 1},
{slot = 8, minutes = 20, kind = "egg", amount = 2},
{slot = 9, minutes = 25, kind = "potion", potion = "Luck", amount = 1},
{slot = 10, minutes = 35, kind = "dice", dice = "auraGold", amount = 1},
{slot = 11, minutes = 45, kind = "power", amount = 10},
{slot = 12, minutes = 120, kind = "egg", exclusive = true}
}
GameData.ThrowGrades = {
{index = 1, key = "bad", name = "BAD", share = 0.25},
{index = 2, key = "good", name = "GOOD", share = 0.22},
{index = 3, key = "nice", name = "NICE", share = 0.18},
{index = 4, key = "amazing", name = "AMAZING", share = 0.15},
{index = 5, key = "perfect", name = "PERFECT", share = 0.178},
{index = 6, key = "thunder", name = "THUNDER", share = 0.022}
}
GameData.FuseTiers = {
{tier = 1, name = "Big", times = 2, scale = 1.3},
{tier = 2, name = "Giant", times = 6, scale = 1.65}
}
GameData.Formulas = {
LEVEL_POWER = 20,
LEVEL_GROWTH = 1.25,
FIRST_REBIRTH_POWER = 2000,
REBIRTH_POWER_GROWTH = 8,
FUSE_COUNT = 3,
MAX_EQUIPPED_PETS = 3,
MAX_PETS = 150,
EXTRA_EQUIPS = 3,
EXTRA_STORAGE = 100,
AURA_ROLL_PRICE = 200,
STUDS_PER_METER = 4,
TREADMILL_POWER = 10,
TREADMILL_TICK = 0.5,
HATCH_RANGE = 14,
CHARGE_CYCLE = 1.4,
POTION_SECONDS = 300,
QUEST_REFRESH_HOURS = 12,
OFFLINE_MAX_HOURS = 24,
OFFLINE_X5 = 5
}
GameData.Formulas.powerForLevel = function(level)
if level <= 1 then return 0 end
local g = GameData.Formulas.LEVEL_GROWTH
return math.floor(GameData.Formulas.LEVEL_POWER * (g ^ (level - 1) - 1) / (g - 1))
end
GameData.Formulas.levelFor = function(power)
local g = GameData.Formulas.LEVEL_GROWTH
local v = 1 + math.max(power, 0) * (g - 1) / GameData.Formulas.LEVEL_POWER
local level = math.floor(math.log(v) / math.log(g)) + 1
while level > 1 and power < GameData.Formulas.powerForLevel(level) do
level = level - 1
end
while GameData.Formulas.powerForLevel(level + 1) <= power do
level = level + 1
end
return level
end
GameData.Formulas.rebirthPower = function(rebirths)
local p = GameData.Formulas.FIRST_REBIRTH_POWER * GameData.Formulas.REBIRTH_POWER_GROWTH ^ rebirths
local steps = {
{from = 5, power = 3000000000, growth = 18},
{from = 10, power = 600000000000000, growth = 12},
{from = 15, power = 3.15e20, growth = 8.81},
{from = 20, power = 5.4e25, growth = 8.81}
}
for _, step in ipairs(steps) do
if rebirths >= step.from then
p = step.power * step.growth ^ (rebirths - step.from)
end
end
return p
end
GameData.Formulas.rebirthLevel = function(rebirths)
local power = GameData.Formulas.rebirthPower(rebirths)
local level = GameData.Formulas.levelFor(power)
if GameData.Formulas.powerForLevel(level) < power then
level = level + 1
end
return level
end
GameData.Formulas.petLimits = function(ownsEquip3, ownsStorage100)
local equips = GameData.Formulas.MAX_EQUIPPED_PETS
local storage = GameData.Formulas.MAX_PETS
if ownsEquip3 then equips = equips + GameData.Formulas.EXTRA_EQUIPS end
if ownsStorage100 then storage = storage + GameData.Formulas.EXTRA_STORAGE end
return equips, storage
end
GameData.Formulas.treadmillOpen = function(treadmillIndex, playerRebirths, playerPasses)
local t = GameData.Treadmills[treadmillIndex]
if not t then return false end
if not t.robux then
return t.rebirths <= (playerRebirths or 0)
end
local passOf = t.passOf or treadmillIndex
local bit = 2 ^ (passOf - 1)
return bit32 and bit32.btest(playerPasses or 0, bit) or false
end
GameData.Formulas.hasBit = function(value, bit)
local v = value / 2 ^ (bit - 1)
return math.floor(v) % 2 == 1
end
GameData.Formulas.ownsCart = function(owned1, index, owned2, owned3)
local BIT_SPAN = 50
if 2 * BIT_SPAN < index then
return GameData.Formulas.hasBit(owned3 or 0, index - 2 * BIT_SPAN)
elseif BIT_SPAN < index then
return GameData.Formulas.hasBit(owned2 or 0, index - BIT_SPAN)
else
return GameData.Formulas.hasBit(owned1 or 0, index)
end
end
RemoteSchema = {
{path = "ReplicatedStorage.RemoteEvents.Analytics", kind = "RemoteEvent", params = {{name = "event", type = "string"}, {name = "value", type = "number", optional = true}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.LeaveTreadmill", kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Hatch", kind = "RemoteEvent", params = {{name = "eggIndex", type = "number"}, {name = "count", type = "number"}}, minInterval = 1.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.BuyCart", kind = "RemoteEvent", params = {{name = "cartIndex", type = "number"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.TrainingBonus", kind = "RemoteEvent", params = {{name = "action", type = "string"}, {name = "id", type = "number"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Rebirth", kind = "RemoteEvent", params = {}, minInterval = 1, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.ClaimReward", kind = "RemoteEvent", params = {{name = "type", type = "string"}, {name = "slot", type = "number", optional = true}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.BeginThrow", kind = "RemoteEvent", params = {{name = "grade", type = "number"}}, minInterval = 1.4, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Afforded", kind = "RemoteEvent", params = {{name = "kind", type = "string"}, {name = "index", type = "number"}}, minInterval = 0.1, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Quest", kind = "RemoteEvent", params = {{name = "action", type = "string"}, {name = "slot", type = "number"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Aura", kind = "RemoteEvent", params = {{name = "action", type = "string"}, {name = "index", type = "number", optional = true}}, minInterval = 1, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.PetAction", kind = "RemoteEvent", params = {{name = "action", type = "string"}, {name = "petKey", type = "string", optional = true}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.EquipCart", kind = "RemoteEvent", params = {{name = "cartIndex", type = "number"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.TrailAction", kind = "RemoteEvent", params = {{name = "action", type = "string"}, {name = "index", type = "number", optional = true}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.UsePotion", kind = "RemoteEvent", params = {{name = "potionKey", type = "string"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.AutoLaunch", kind = "RemoteEvent", params = {{name = "state", type = "boolean"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.AutoRebirth", kind = "RemoteEvent", params = {{name = "state", type = "boolean"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Travel", kind = "RemoteEvent", params = {{name = "worldIndex", type = "number"}}, minInterval = 2, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.AfkRejoin", kind = "RemoteEvent", params = {{name = "data", type = "table"}}, minInterval = 1, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Group", kind = "RemoteEvent", params = {{name = "action", type = "string"}}, minInterval = 12, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Offline", kind = "RemoteEvent", params = {{name = "action", type = "string"}}, minInterval = 1, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.Settings", kind = "RemoteEvent", params = {{name = "key", type = "string"}, {name = "value", type = "number"}}, minInterval = 0.5, status = "verified"},
{path = "ReplicatedStorage.RemoteEvents.RunStarted", kind = "RemoteEvent", params = {{name = "player", type = "Instance"}, {name = "run", type = "table"}, {name = "trail", type = "number", optional = true}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.RunFinished", kind = "RemoteEvent", params = {{name = "reward", type = "table"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.Rebirthed", kind = "RemoteEvent", params = {{name = "player", type = "Instance"}, {name = "rebirths", type = "number"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.Hatched", kind = "RemoteEvent", params = {{name = "eggIndex", type = "number"}, {name = "pets", type = "table"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.Purchased", kind = "RemoteEvent", params = {{name = "productKey", type = "string"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.Rewarded", kind = "RemoteEvent", params = {{name = "message", type = "string"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.Fused", kind = "RemoteEvent", params = {{name = "player", type = "Instance"}, {name = "petKey", type = "string"}, {name = "count", type = "number", optional = true}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.ChestOpened", kind = "RemoteEvent", params = {{name = "reward", type = "table"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.Notify", kind = "RemoteEvent", params = {{name = "message", type = "string"}, {name = "color", type = "Color3", optional = true}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.CartShop", kind = "RemoteEvent", params = {{name = "action", type = "string"}, {name = "index", type = "number"}}, minInterval = 0, status = "found in files, not in spy log"},
{path = "ReplicatedStorage.RemoteEvents.DevBuy", kind = "RemoteEvent", params = {{name = "productKey", type = "string"}}, minInterval = 1, status = "found in files, not in spy log"}
}
local function resolve(root, ...)
local current = root
for _, name in ipairs({...}) do
if not current then return nil end
if typeof(name) == "number" then
current = current:FindFirstChildWhichIsA(name)
else
local found = current:FindFirstChild(name)
if not found then
local ok, result = pcall(function()
return current:WaitForChild(name, 5)
end)
if ok then
current = result
else
return nil
end
else
current = found
end
end
end
return current
end
local function fire(remote, ...)
if not remote then return false end
local ok, result = pcall(function()
local className = remote.ClassName
if className == "RemoteEvent" or className == "UnreliableRemoteEvent" then
remote:FireServer(...)
return true
elseif className == "RemoteFunction" then
return remote:InvokeServer(...)
end
return false
end)
return ok, result
end
local function getCharacter()
local char = LocalPlayer.Character
if not char then return nil, nil, nil end
local humanoid = char:FindFirstChildOfClass("Humanoid")
local rootPart = char:FindFirstChild("HumanoidRootPart")
if not humanoid or not rootPart then return nil, nil, nil end
if humanoid.Health <= 0 then return nil, nil, nil end
return char, humanoid, rootPart
end
local function getAttribute(name)
return LocalPlayer:GetAttribute(name)
end
local function formatNumber(n)
if type(n) ~= "number" then return tostring(n) end
local formatted = tostring(math.floor(n))
local k
while true do
formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
if k == 0 then break end
end
return formatted
end
local function setLoop(name, isActive, intervalFn, fn)
generation[name] = (generation[name] or 0) + 1
local gen = generation[name]
task.spawn(function()
while isActive() and generation[name] == gen do
local ok, err = pcall(fn)
if not ok then
warn("[Loop " .. name .. "] " .. tostring(err))
end
local interval = intervalFn()
task.wait(math.max(interval, 0.1))
end
end)
end
local function stopLoop(name)
generation[name] = (generation[name] or 0) + 1
end
local function stopAllLoops()
for name in pairs(generation) do
generation[name] = generation[name] + 1
end
end
local function resolveRemotes()
local remoteFolder = resolve(ReplicatedStorage, "RemoteEvents")
if not remoteFolder then
resolvedCount = 0
missingCount = #RemoteSchema
for _, schema in ipairs(RemoteSchema) do
table.insert(missingNames, schema.path)
end
return
end
for _, schema in ipairs(RemoteSchema) do
local parts = string.split(schema.path, ".")
local remoteName = parts[#parts]
local remote = remoteFolder:FindFirstChild(remoteName)
if not remote then
local ok, found = pcall(function()
return remoteFolder:WaitForChild(remoteName, 0.5)
end)
if ok then remote = found end
end
if remote then
remotes[remoteName] = remote
resolvedCount = resolvedCount + 1
else
missingCount = missingCount + 1
if #missingNames < 3 then
table.insert(missingNames, remoteName)
end
end
end
end
local function getPlayerAttr(name)
local v = LocalPlayer:GetAttribute(name)
return v
end
local function getOwnedCarts()
return getPlayerAttr("OwnedCarts") or 0, getPlayerAttr("OwnedCarts2") or 0, getPlayerAttr("OwnedCarts3") or 0
end
local function getEquippedCart()
return getPlayerAttr("EquippedCart") or 1
end
local function getWorlds()
return getPlayerAttr("Worlds") or 1
end
local function getWorld()
return getPlayerAttr("World") or 1
end
local function getRebirths()
return getPlayerAttr("Rebirths") or 0
end
local function getPower()
return getPlayerAttr("Power") or 0
end
local function getWins()
return getPlayerAttr("Wins") or 0
end
local function getActivity()
return getPlayerAttr("Activity")
end
local function getDataLoaded()
return getPlayerAttr("DataLoaded") == true
end
local function getEquippedAura()
return getPlayerAttr("EquippedAura") or 0
end
local function getOwnedAuras()
return getPlayerAttr("OwnedAuras") or 0
end
local function getEquippedTrail()
return getPlayerAttr("EquippedTrail") or 0
end
local function getOwnedTrails()
return getPlayerAttr("OwnedTrails") or 0
end
local function getQuestBatch()
return getPlayerAttr("QuestBatch") or 0
end
local function getQuestClaimed()
return getPlayerAttr("QuestClaimed") or 0
end
local function getPlaytimeClaimed()
return getPlayerAttr("PlaytimeClaimed") or 0
end
local function getDailyStreak()
return getPlayerAttr("DailyStreak") or 0
end
local function getDailyLast()
return getPlayerAttr("DailyLast") or 0
end
local function getToday()
return getPlayerAttr("Today") or 0
end
local function getTutorialDone()
return getPlayerAttr("TutorialDone") == true
end
local function getSessionStart()
return getPlayerAttr("SessionStart") or 0
end
local function getAutoLaunch()
return getPlayerAttr("AutoLaunch") == true
end
local function getAutoRebirth()
return getPlayerAttr("AutoRebirth") == true
end
local function ownsPass(key)
return getPlayerAttr("Pass" .. key) == true
end
local function nextBuyableCart()
local owned1, owned2, owned3 = getOwnedCarts()
local currentWorld = getWorlds()
local wins = getWins()
local bestAffordable = nil
for _, cart in ipairs(GameData.Carts) do
if cart.special or cart.pass then continue end
if cart.world > currentWorld then continue end
if GameData.Formulas.ownsCart(owned1, cart.index, owned2, owned3) then continue end
if cart.price > wins then continue end
if not bestAffordable or cart.index > bestAffordable.index then
bestAffordable = cart
end
end
return bestAffordable
end
local function nextRebirthLevel()
local rebirths = getRebirths()
return GameData.Formulas.rebirthLevel(rebirths)
end
local function canRebirth()
local power = getPower()
local requiredLevel = nextRebirthLevel()
local currentLevel = GameData.Formulas.levelFor(power)
return currentLevel >= requiredLevel
end
local function nextWorldRequirement()
local worlds = getWorlds()
local rebirths = getRebirths()
for _, world in ipairs(GameData.Worlds) do
if world.index <= worlds then continue end
if world.rebirths > rebirths then
return world
end
end
return nil
end
local function nextPlaytimeReward()
local claimed = getPlaytimeClaimed()
local sessionStart = getSessionStart()
if sessionStart <= 0 then return nil end
local serverTime = Workspace:GetServerTimeNow()
local sessionElapsed = serverTime - sessionStart
if sessionElapsed < 0 then return nil end
for _, reward in ipairs(GameData.PlaytimeRewards) do
if GameData.Formulas.hasBit(claimed, reward.slot) then continue end
if reward.minutes * 60 <= sessionElapsed then
return reward
end
end
return nil
end
local function nextQuestSlot()
local batch = getQuestBatch()
local claimed = getQuestClaimed()
if batch == 0 then return nil end
for slot = 1, 3 do
if not GameData.Formulas.hasBit(claimed, slot) then
return slot
end
end
return nil
end
local function canDailyClaim()
if not getTutorialDone() then return false end
local today = getToday()
local dailyLast = getDailyLast()
return today > dailyLast
end
local function bestHatchableEgg()
local wins = getWins()
local worlds = getWorlds()
local bestEgg = nil
for _, egg in ipairs(GameData.Eggs) do
if egg.robux then continue end
if egg.world > worlds then continue end
if egg.price > wins then continue end
if not bestEgg or egg.index > bestEgg.index then
bestEgg = egg
end
end
return bestEgg
end
local function getMultiHatchCount()
if ownsPass("hatch16") then return 16 end
if ownsPass("hatch8") then return 8 end
return 3
end
function Framework.AddScript(Window, Gui)
resolveRemotes()
local foundMsg = "Remotes: " .. resolvedCount .. " found"
if missingCount > 0 then
foundMsg = foundMsg .. ", " .. missingCount .. " missing"
if #missingNames > 0 then
foundMsg = foundMsg .. " (" .. table.concat(missingNames, ", ") .. ")"
end
end
Gui:Notify({Title = "Startup", Content = foundMsg, Duration = 5})
local automationToggles = {}
local function registerToggle(name, toggleObj)
automationToggles[name] = toggleObj
end
local function stopAllAutomation()
for name, toggle in pairs(automationToggles) do
if toggle.Set then
toggle.Set(false)
end
end
stopAllLoops()
state.healthFlag = false
state.destination = nil
state.manualJobActive = false
state.currentJob = nil
Gui:Notify({Title = "Stopped", Content = "All automation stopped", Duration = 3})
end
local statsTab = Window:CreateTab("Statistics", "rbxassetid://107268393318902")
statsTab:CreateSection({Name = "Live Status", Description = "Real-time player data"})
local leaderstatsFrame, leaderstatsTitle, leaderstatsContent, leaderstatsController = statsTab:CreateParagraph({Title = "Leaderstats", Content = "Loading..."})
local attributesFrame, attributesTitle, attributesContent, attributesController = statsTab:CreateParagraph({Title = "Player Attributes", Content = "Loading..."})
local function updateLeaderstats()
local ls = LocalPlayer:FindFirstChild("leaderstats")
if not ls then
leaderstatsController.SetContent("No leaderstats folder found")
return
end
local lines = {}
local children = ls:GetChildren()
table.sort(children, function(a, b) return a.Name < b.Name end)
for _, child in ipairs(children) do
local value = child.Value
if type(value) == "number" then
table.insert(lines, child.Name .. ": " .. formatNumber(value))
else
table.insert(lines, child.Name .. ": " .. tostring(value))
end
end
if #lines == 0 then
leaderstatsController.SetContent("No data")
else
leaderstatsController.SetContent(table.concat(lines, "\n"))
end
end
local function updateAttributes()
local attrs = LocalPlayer:GetAttributes()
local lines = {}
local keys = {}
for k in pairs(attrs) do
table.insert(keys, k)
end
table.sort(keys)
for _, k in ipairs(keys) do
local v = attrs[k]
local display
if type(v) == "number" then
display = formatNumber(v)
elseif type(v) == "table" then
display = "table"
elseif type(v) == "Instance" then
display = "Instance"
else
display = tostring(v)
end
table.insert(lines, k .. ": " .. display)
end
if #lines == 0 then
attributesController.SetContent("No data")
else
attributesController.SetContent(table.concat(lines, "\n"))
end
end
setLoop("StatisticsRefresh", function() return true end, function() return 0.75 end, function()
if state.statsDirty then
state.statsDirty = false
updateLeaderstats()
updateAttributes()
end
end)
local lsConn = LocalPlayer.ChildAdded:Connect(function(child)
if child.Name == "leaderstats" then
state.statsDirty = true
end
end)
table.insert(connections, lsConn)
local attrConn = LocalPlayer.AttributeChanged:Connect(function()
state.statsDirty = true
end)
table.insert(connections, attrConn)
state.statsDirty = true
local progressTab = Window:CreateTab("Auto Progress", "rbxassetid://99886881713233")
progressTab:CreateSection({Name = "Master Control", Description = "Follows the full progression chain"})
local nextGoalFrame, nextGoalTitle, nextGoalContent, nextGoalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
setLoop("NextGoalRefresh", function() return true end, function() return 1 end, function()
local lines = {}
local rebirths = getRebirths()
local power = getPower()
local wins = getWins()
local worlds = getWorlds()
local currentLevel = GameData.Formulas.levelFor(power)
local reqLevel = nextRebirthLevel()
if currentLevel < reqLevel then
local reqPower = GameData.Formulas.powerForLevel(reqLevel)
table.insert(lines, "Rebirth " .. (rebirths + 1) .. ": Level " .. reqLevel)
table.insert(lines, "Power: " .. formatNumber(power) .. " / " .. formatNumber(reqPower))
else
local nextWorld = nextWorldRequirement()
if nextWorld then
table.insert(lines, nextWorld.name .. ": " .. nextWorld.rebirths .. " Rebirths")
table.insert(lines, "Current: " .. rebirths .. " Rebirths")
else
local bestCart = nextBuyableCart()
if bestCart then
table.insert(lines, "Buy " .. bestCart.name)
table.insert(lines, "Cost: " .. formatNumber(bestCart.price) .. " Wins")
table.insert(lines, "Have: " .. formatNumber(wins) .. " Wins")
else
local bestEgg = bestHatchableEgg()
if bestEgg then
table.insert(lines, "Hatch " .. bestEgg.name .. " Egg")
table.insert(lines, "Cost: " .. formatNumber(bestEgg.price) .. " Wins")
else
table.insert(lines, "All immediate goals met")
end
end
end
end
if #lines == 0 then
nextGoalController.SetContent("No data")
else
nextGoalController.SetContent(table.concat(lines, "\n"))
end
end)
progressTab:CreateSection({Name = "Automations", Description = "Individual automation controls"})
local autoProgressToggle = progressTab:CreateToggle({
Name = "Auto Progress",
Description = "Master toggle: follows earn > spend > unlock > rebirth chain",
Flag = "rocksmash_autoProgress",
CurrentValue = false,
Callback = function(active)
state.autoProgress = active
if active then
Gui:Notify({Title = "Auto Progress", Content = "Started", Duration = 2})
else
Gui:Notify({Title = "Auto Progress", Content = "Stopped", Duration = 2})
end
end
})
registerToggle("autoProgress", autoProgressToggle)
local autoHatchToggle = progressTab:CreateToggle({
Name = "Auto Hatch",
Description = "Automatically hatches the best affordable egg",
Flag = "rocksmash_autoHatch",
CurrentValue = false,
Callback = function(active)
state.autoHatch = active
if active then
setLoop("AutoHatch", function() return state.autoHatch end, function() return 2 end, function()
if getActivity() == "Launch" then return end
if not getDataLoaded() then return end
local egg = bestHatchableEgg()
if not egg then return end
local count = getMultiHatchCount()
local wins = getWins()
local affordable = math.floor(wins / egg.price)
if affordable <= 0 then return end
count = math.min(count, affordable)
local petsJson = getPlayerAttr("Pets") or "{}"
local ok, pets = pcall(HttpService.JSONDecode, HttpService, petsJson)
if ok and type(pets) == "table" then
local totalPets = 0
for _, c in pairs(pets) do
if type(c) == "number" then totalPets = totalPets + c end
end
local _, maxPets = GameData.Formulas.petLimits(ownsPass("equip3"), ownsPass("storage100"))
local room = maxPets - totalPets
if room <= 0 then return end
count = math.min(count, room)
end
if count <= 0 then return end
fire(remotes.Hatch, egg.index, count)
end)
end
end
})
registerToggle("autoHatch", autoHatchToggle)
local autoBuyCartToggle = progressTab:CreateToggle({
Name = "Auto Buy Carts",
Description = "Automatically buys the next affordable rock",
Flag = "rocksmash_autoBuyCart",
CurrentValue = false,
Callback = function(active)
state.autoBuyCart = active
if active then
setLoop("AutoBuyCart", function() return state.autoBuyCart end, function() return 1.5 end, function()
if getActivity() == "Launch" then return end
if not getDataLoaded() then return end
local cart = nextBuyableCart()
if not cart then return end
fire(remotes.BuyCart, cart.index)
end)
end
end
})
registerToggle("autoBuyCart", autoBuyCartToggle)
local autoRebirthToggle = progressTab:CreateToggle({
Name = "Auto Rebirth",
Description = "Automatically rebirths when level requirement is met",
Flag = "rocksmash_autoRebirth",
CurrentValue = false,
Callback = function(active)
state.autoRebirth = active
if active then
setLoop("AutoRebirth", function() return state.autoRebirth end, function() return 2 end, function()
if getActivity() == "Launch" then return end
if not getDataLoaded() then return end
if not canRebirth() then return end
fire(remotes.Rebirth)
end)
end
end
})
registerToggle("autoRebirth", autoRebirthToggle)
local autoClaimPlaytimeToggle = progressTab:CreateToggle({
Name = "Auto Claim Playtime",
Description = "Automatically claims playtime rewards when ready",
Flag = "rocksmash_autoClaimPlaytime",
CurrentValue = false,
Callback = function(active)
state.autoClaimPlaytime = active
if active then
setLoop("AutoClaimPlaytime", function() return state.autoClaimPlaytime end, function() return 5 end, function()
if not getDataLoaded() then return end
local reward = nextPlaytimeReward()
if not reward then return end
fire(remotes.ClaimReward, "playtime", reward.slot)
end)
end
end
})
registerToggle("autoClaimPlaytime", autoClaimPlaytimeToggle)
local autoClaimDailyToggle = progressTab:CreateToggle({
Name = "Auto Claim Daily",
Description = "Automatically claims daily reward when ready",
Flag = "rocksmash_autoClaimDaily",
CurrentValue = false,
Callback = function(active)
state.autoClaimDaily = active
if active then
setLoop("AutoClaimDaily", function() return state.autoClaimDaily end, function() return 10 end, function()
if not getDataLoaded() then return end
if not canDailyClaim() then return end
fire(remotes.ClaimReward, "daily")
end)
end
end
})
registerToggle("autoClaimDaily", autoClaimDailyToggle)
local autoClaimQuestToggle = progressTab:CreateToggle({
Name = "Auto Claim Quests",
Description = "Automatically claims completed quests",
Flag = "rocksmash_autoClaimQuest",
CurrentValue = false,
Callback = function(active)
state.autoClaimQuest = active
if active then
setLoop("AutoClaimQuest", function() return state.autoClaimQuest end, function() return 3 end, function()
if not getDataLoaded() then return end
local slot = nextQuestSlot()
if not slot then return end
fire(remotes.Quest, "claim", slot)
end)
end
end
})
registerToggle("autoClaimQuest", autoClaimQuestToggle)
local autoTrainingBonusToggle = progressTab:CreateToggle({
Name = "Auto Training Bonus",
Description = "Automatically claims training bonuses on treadmills",
Flag = "rocksmash_autoTrainingBonus",
CurrentValue = false,
Callback = function(active)
state.autoTrainingBonus = active
end
})
registerToggle("autoTrainingBonus", autoTrainingBonusToggle)
local autoAuraRollToggle = progressTab:CreateToggle({
Name = "Auto Aura Roll",
Description = "Automatically rolls auras when wins are available",
Flag = "rocksmash_autoAuraRoll",
CurrentValue = false,
Callback = function(active)
state.autoAuraRoll = active
if active then
setLoop("AutoAuraRoll", function() return state.autoAuraRoll end, function() return 2 end, function()
if getActivity() == "Launch" then return end
if not getDataLoaded() then return end
local wins = getWins()
if wins < GameData.Formulas.AURA_ROLL_PRICE then return end
fire(remotes.Aura, "roll")
end)
end
end
})
registerToggle("autoAuraRoll", autoAuraRollToggle)
local autoEquipBestToggle = progressTab:CreateToggle({
Name = "Auto Equip Best Pets",
Description = "Automatically equips the best pets",
Flag = "rocksmash_autoEquipBest",
CurrentValue = false,
Callback = function(active)
state.autoEquipBest = active
if active then
setLoop("AutoEquipBest", function() return state.autoEquipBest end, function() return 10 end, function()
if not getDataLoaded() then return end
fire(remotes.PetAction, "equipBest")
end)
end
end
})
registerToggle("autoEquipBest", autoEquipBestToggle)
local shopTab = Window:CreateTab("Shop and Eggs", "rbxassetid://87222046222893")
shopTab:CreateSection({Name = "Egg Selection", Description = "Choose which egg to hatch"})
local eggOptions = {}
for _, egg in ipairs(GameData.Eggs) do
if not egg.robux then
table.insert(eggOptions, egg.index .. " - " .. egg.name .. " (" .. formatNumber(egg.price) .. ")")
end
end
shopTab:CreateDropdown({
Name = "Target Egg",
Description = "Select egg for manual hatch",
Options = eggOptions,
CurrentOption = eggOptions[1] or "",
Flag = "rocksmash_targetEgg",
Callback = function(option)
if type(option) == "string" then
local idx = tonumber(string.match(option, "^(%d+)"))
if idx then state.selectedEgg = idx end
end
end
})
shopTab:CreateSlider({
Name = "Hatch Count",
Description = "Number of eggs to hatch per click",
Range = {1, 16},
Increment = 1,
CurrentValue = 1,
Flag = "rocksmash_hatchCount",
Callback = function(value)
state.hatchCount = value
end
})
shopTab:CreateButton({
Name = "Hatch Selected Egg",
Description = "Manually hatch the selected egg",
Interact = "ButtonText",
Callback = function()
if not remotes.Hatch then
Gui:Notify({Title = "Error", Content = "Hatch remote missing", Duration = 3})
return
end
local egg = GameData.Eggs[state.selectedEgg]
if not egg then
Gui:Notify({Title = "Error", Content = "Invalid egg selection", Duration = 3})
return
end
if egg.robux then
Gui:Notify({Title = "Error", Content = "Cannot hatch Robux egg", Duration = 3})
return
end
local wins = getWins()
if wins < egg.price * state.hatchCount then
Gui:Notify({Title = "Error", Content = "Not enough wins", Duration = 3})
return
end
fire(remotes.Hatch, egg.index, state.hatchCount)
Gui:Notify({Title = "Hatching", Content = egg.name .. " x" .. state.hatchCount, Duration = 2})
end
})
shopTab:CreateSection({Name = "Cart Shop", Description = "Buy rocks manually"})
local cartOptions = {}
for _, cart in ipairs(GameData.Carts) do
if not cart.special and not cart.pass then
table.insert(cartOptions, cart.index .. " - " .. cart.name .. " (" .. formatNumber(cart.price) .. ")")
end
end
shopTab:CreateDropdown({
Name = "Target Cart",
Description = "Select cart to buy",
Options = cartOptions,
CurrentOption = cartOptions[1] or "",
Flag = "rocksmash_targetCart",
Callback = function(option)
if type(option) == "string" then
local idx = tonumber(string.match(option, "^(%d+)"))
if idx then state.selectedCart = idx end
end
end
})
shopTab:CreateButton({
Name = "Buy Selected Cart",
Description = "Manually buy the selected rock",
Interact = "ButtonText",
Callback = function()
if not remotes.BuyCart then
Gui:Notify({Title = "Error", Content = "BuyCart remote missing", Duration = 3})
return
end
local cart = GameData.Carts[state.selectedCart]
if not cart then
Gui:Notify({Title = "Error", Content = "Invalid cart selection", Duration = 3})
return
end
if cart.special or cart.pass then
Gui:Notify({Title = "Error", Content = "Cannot buy special cart", Duration = 3})
return
end
local wins = getWins()
if wins < cart.price then
Gui:Notify({Title = "Error", Content = "Not enough wins", Duration = 3})
return
end
fire(remotes.BuyCart, cart.index)
Gui:Notify({Title = "Buying", Content = cart.name, Duration = 2})
end
})
shopTab:CreateSection({Name = "Aura Rolling", Description = "Roll auras for wins"})
shopTab:CreateButton({
Name = "Roll Aura",
Description = "Spend 200 wins to roll for an aura",
Interact = "ButtonText",
Callback = function()
if not remotes.Aura then
Gui:Notify({Title = "Error", Content = "Aura remote missing", Duration = 3})
return
end
local wins = getWins()
if wins < GameData.Formulas.AURA_ROLL_PRICE then
Gui:Notify({Title = "Error", Content = "Need 200 wins", Duration = 3})
return
end
fire(remotes.Aura, "roll")
end
})
local rebirthTab = Window:CreateTab("Rebirth and Progress", "rbxassetid://99886881713233")
rebirthTab:CreateSection({Name = "Rebirth", Description = "Manual rebirth controls"})
rebirthTab:CreateButton({
Name = "Rebirth Now",
Description = "Manually rebirth if requirement is met",
Interact = "ButtonText",
Callback = function()
if not remotes.Rebirth then
Gui:Notify({Title = "Error", Content = "Rebirth remote missing", Duration = 3})
return
end
if not canRebirth() then
Gui:Notify({Title = "Error", Content = "Level requirement not met", Duration = 3})
return
end
Gui:ConfirmationAction({
Title = "Confirm Rebirth",
Message = "This will reset your level and power. Continue?",
ConfirmText = "Rebirth",
CancelText = "Cancel",
OnConfirm = function()
fire(remotes.Rebirth)
Gui:Notify({Title = "Rebirth", Content = "Rebirth initiated", Duration = 3})
end,
OnCancel = function() end
})
end
})
rebirthTab:CreateSection({Name = "World Travel", Description = "Travel between worlds"})
local worldOptions = {}
for _, world in ipairs(GameData.Worlds) do
table.insert(worldOptions, world.index .. " - " .. world.name .. " (" .. world.title .. ")")
end
rebirthTab:CreateDropdown({
Name = "Target World",
Description = "Select world to travel to",
Options = worldOptions,
CurrentOption = worldOptions[1] or "",
Flag = "rocksmash_targetWorld",
Callback = function() end
})
rebirthTab:CreateButton({
Name = "Travel to World",
Description = "Travel to the selected world",
Interact = "ButtonText",
Callback = function()
if not remotes.Travel then
Gui:Notify({Title = "Error", Content = "Travel remote missing", Duration = 3})
return
end
Gui:Notify({Title = "Travel", Content = "Use portal in-game to travel", Duration = 3})
end
})
rebirthTab:CreateSection({Name = "Status", Description = "Current progression data"})
rebirthTab:CreateParagraph({Title = "Progression Info", Content = "Rebirths: " .. getRebirths() .. "\nPower: " .. formatNumber(getPower()) .. "\nWins: " .. formatNumber(getWins()) .. "\nWorlds: " .. getWorlds()})
local utilsTab = Window:CreateTab("Utils", "rbxassetid://126727318152083")
utilsTab:CreateSection({Name = "Controls", Description = "Utility controls"})
utilsTab:CreateButton({
Name = "Stop All Automation",
Description = "Stops every running automation loop",
Interact = "ButtonText",
Callback = function()
stopAllAutomation()
end
})
utilsTab:CreateButton({
Name = "Leave Treadmill",
Description = "Get off the current training treadmill",
Interact = "ButtonText",
Callback = function()
if not remotes.LeaveTreadmill then
Gui:Notify({Title = "Error", Content = "LeaveTreadmill remote missing", Duration = 3})
return
end
if getActivity() ~= "Treadmill" then
Gui:Notify({Title = "Info", Content = "Not on a treadmill", Duration = 2})
return
end
fire(remotes.LeaveTreadmill)
Gui:Notify({Title = "Treadmill", Content = "Left treadmill", Duration = 2})
end
})
utilsTab:CreateButton({
Name = "Claim Offline Rewards",
Description = "Claim offline power and wins",
Interact = "ButtonText",
Callback = function()
if not remotes.Offline then
Gui:Notify({Title = "Error", Content = "Offline remote missing", Duration = 3})
return
end
local offlinePower = getPlayerAttr("OfflinePower")
if type(offlinePower) ~= "number" then
Gui:Notify({Title = "Info", Content = "No offline rewards available", Duration = 2})
return
end
fire(remotes.Offline, "claim")
Gui:Notify({Title = "Offline", Content = "Claimed offline rewards", Duration = 2})
end
})
utilsTab:CreateSection({Name = "Settings", Description = "Game settings"})
utilsTab:CreateToggle({
Name = "Auto Launch",
Description = "Automatically throw rocks when in launch zone",
Flag = "rocksmash_autoLaunch",
CurrentValue = getAutoLaunch(),
Callback = function(active)
if not remotes.AutoLaunch then
Gui:Notify({Title = "Error", Content = "AutoLaunch remote missing", Duration = 3})
return
end
if not ownsPass("autoLaunch") then
Gui:Notify({Title = "Error", Content = "Need Auto Launch gamepass", Duration = 3})
return
end
fire(remotes.AutoLaunch, active)
end
})
utilsTab:CreateToggle({
Name = "Auto Rebirth (Game)",
Description = "Enable the game's built-in auto rebirth",
Flag = "rocksmash_autoRebirthGame",
CurrentValue = getAutoRebirth(),
Callback = function(active)
if not remotes.AutoRebirth then
Gui:Notify({Title = "Error", Content = "AutoRebirth remote missing", Duration = 3})
return
end
if not ownsPass("autoRebirth") then
Gui:Notify({Title = "Error", Content = "Need Auto Rebirth gamepass", Duration = 3})
return
end
fire(remotes.AutoRebirth, active)
end
})
local experimentalTab = Window:CreateTab("Experimental", "rbxassetid://123721452649728")
experimentalTab:CreateSection({Name = "Warning", Description = "These features may desync or be server-rejected"})
experimentalTab:CreateParagraph({Title = "Disclaimer", Content = "Use at your own risk. These features send remotes that may not be fully validated by the server."})
experimentalTab:CreateButton({
Name = "Send AFK Rejoin Data",
Description = "Sends AFK rejoin data to server",
Interact = "ButtonText",
Callback = function()
if not remotes.AfkRejoin then
Gui:Notify({Title = "Error", Content = "AfkRejoin remote missing", Duration = 3})
return
end
fire(remotes.AfkRejoin, {autoHatch = false, autoRoll = false})
Gui:Notify({Title = "Sent", Content = "AFK rejoin data sent", Duration = 2})
end
})
experimentalTab:CreateButton({
Name = "Join Group",
Description = "Sends group join notification",
Interact = "ButtonText",
Callback = function()
if not remotes.Group then
Gui:Notify({Title = "Error", Content = "Group remote missing", Duration = 3})
return
end
fire(remotes.Group, "joined")
Gui:Notify({Title = "Sent", Content = "Group join sent", Duration = 2})
end
})
return {
Tabs = {statsTab, progressTab, shopTab, rebirthTab, utilsTab, experimentalTab},
Unload = function()
stopAllLoops()
for _, conn in ipairs(connections) do
pcall(function() conn:Disconnect() end)
end
connections = {}
for name in pairs(automationToggles) do
automationToggles[name] = nil
end
end
}
end
return Framework