local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local localPlayer = Players.LocalPlayer

	local PREFIX = "FBK_"
	local connections = {}
	local generation = {}
	local toggleObjects = {}
	local notifyStamp = {}
	local lastFired = {}
	local recentKeys = {}
	local remotes = {}
	local unloaded = false
	local lastSpend = 0
	local idleConn = nil
	local inputConn = nil
	local statsConns = {}
	local statsFolder = nil
	local marker = nil
	local charRequests = {}
	local charOriginal = {}
	local scheduler = {queue = {}, busy = false, origin = nil, lastOwner = nil, current = nil}
	local moveHandle = {tween = nil}

	local state = {
		movementMethod = "Teleport",
		tweenSpeed = 80,
		arrivalDistance = 4,
		moveTimeout = 8,
		usePathfinding = false,
		showMarker = true,
		clickDestination = false,
		returnToOrigin = true,
		actionDelay = 1,
		kickUpDelay = 0.25,
		walkSpeed = 24,
		footballWorld = "Auto",
		teleportTarget = nil,
		ownedFootballs = {},
		ownedBoots = {},
		equippedBoots = nil,
		equippedFootball = nil,
		ownershipLoaded = {Footballs = false, Boots = false},
		statsDirty = true,
	}

	local GameData = {}
	GameData.Items = {["Footballs"] = {["Amber"] = {["Cost"] = 26000000000000, ["DisplayName"] = "Amber", ["Order"] = 4, ["Power"] = 9e+21, ["World"] = 5}, ["AmericanFootball"] = {["Cost"] = 130, ["DisplayName"] = "American", ["Order"] = 5, ["Power"] = 100, ["World"] = 1}, ["Aurora"] = {["Cost"] = 1100000000000, ["DisplayName"] = "Aurora", ["Order"] = 9, ["Power"] = 3e+19, ["World"] = 4}, ["Baseball"] = {["Cost"] = 650000, ["DisplayName"] = "Baseball", ["Order"] = 3, ["Power"] = 1000000, ["World"] = 2}, ["Basketball"] = {["Cost"] = 7, ["DisplayName"] = "Basketball", ["Order"] = 3, ["Power"] = 10, ["World"] = 1}, ["BeachBall"] = {["Cost"] = 1, ["DisplayName"] = "Beach Ball", ["Order"] = 2, ["Power"] = 3, ["World"] = 1}, ["BlackHole"] = {["Cost"] = 40000000, ["DisplayName"] = "Black Hole", ["Order"] = 10, ["Power"] = 9000000000, ["World"] = 2}, ["Blizzard"] = {["Cost"] = 2300000000000, ["DisplayName"] = "Blizzard", ["Order"] = 10, ["Power"] = 9e+19, ["World"] = 4}, ["Blue"] = {["Cost"] = 1, ["DisplayName"] = "Blue", ["Order"] = 2, ["Power"] = 3, ["World"] = 1}, ["Bomb"] = {["Cost"] = 20000000, ["DisplayName"] = "Cartoon Bomb", ["Order"] = 8, ["Power"] = 300000000, ["World"] = 2}, ["BowlingBall"] = {["Cost"] = 20, ["DisplayName"] = "Bowling Ball", ["Order"] = 4, ["Power"] = 30, ["World"] = 1}, ["Cannonball"] = {["Cost"] = 2000000000000000, ["DisplayName"] = "Cannonball", ["Order"] = 1, ["Power"] = 2e+25, ["World"] = 6}, ["Classic"] = {["Cost"] = 0, ["DisplayName"] = "Classic", ["Order"] = 1, ["Power"] = 1, ["World"] = 1}, ["Coconut"] = {["Cost"] = 312000000, ["DisplayName"] = "Coconut", ["Order"] = 3, ["Power"] = 250000000000, ["World"] = 3}, ["Comet"] = {["Cost"] = 12000000, ["DisplayName"] = "Comet", ["Order"] = 8, ["Power"] = 600000000, ["World"] = 2}, ["CrystalBall"] = {["Cost"] = 10000, ["DisplayName"] = "Crystal Ball", ["Order"] = 8, ["Power"] = 3000, ["World"] = 1}, ["DinoEgg"] = {["Cost"] = 8400000000000, ["DisplayName"] = "Dino Egg", ["Order"] = 1, ["Power"] = 3e+20, ["World"] = 5}, ["DiscoBall"] = {["Cost"] = 10000000, ["DisplayName"] = "Disco Ball", ["Order"] = 7, ["Power"] = 100000000, ["World"] = 2}, ["Dodgeball"] = {["Cost"] = 150000, ["DisplayName"] = "Dodgeball", ["Order"] = 1, ["Power"] = 100000, ["World"] = 2}, ["DragonEgg"] = {["Cost"] = 6.4e+16, ["DisplayName"] = "Dragon Egg", ["Order"] = 9, ["Power"] = 1.3e+29, ["World"] = 6}, ["DragonEye"] = {["Cost"] = 1.3e+17, ["DisplayName"] = "Dragon Eye", ["Order"] = 10, ["Power"] = 4e+29, ["World"] = 6}, ["Earth"] = {["Cost"] = 1300000, ["DisplayName"] = "Earth", ["Order"] = 3, ["Power"] = 2000000, ["World"] = 2}, ["EightBall"] = {["Cost"] = 300000, ["DisplayName"] = "Pool 8-Ball", ["Order"] = 2, ["Power"] = 300000, ["World"] = 2}, ["Eyeball"] = {["Cost"] = 5000000, ["DisplayName"] = "Eyeball", ["Order"] = 6, ["Power"] = 30000000, ["World"] = 2}, ["Fishbowl"] = {["Cost"] = 1820000000, ["DisplayName"] = "Fishbowl", ["Order"] = 7, ["Power"] = 25000000000000, ["World"] = 3}, ["Fossil"] = {["Cost"] = 18000000000000, ["DisplayName"] = "Fossil", ["Order"] = 3, ["Power"] = 3e+21, ["World"] = 5}, ["GalaxyOrb"] = {["BestBallMultiplier"] = 12, ["DisplayName"] = "Galaxy Ball", ["Order"] = 11, ["RobuxOnly"] = true, ["World"] = 1}, ["GiantPearl"] = {["Cost"] = 2880000000, ["DisplayName"] = "Giant Pearl", ["Order"] = 8, ["Power"] = 75000000000000, ["World"] = 3}, ["Gift"] = {["Cost"] = 75000000000, ["DisplayName"] = "Gift", ["Order"] = 3, ["Power"] = 4e+16, ["World"] = 4}, ["Golden"] = {["Cost"] = 55000, ["DisplayName"] = "Golden", ["Order"] = 10, ["Power"] = 30000, ["World"] = 1}, ["HotCocoa"] = {["Cost"] = 46000000000, ["DisplayName"] = "Hot Cocoa", ["Order"] = 2, ["Power"] = 1.2e+16, ["World"] = 4}, ["IceCrystal"] = {["Cost"] = 440000000000, ["DisplayName"] = "Ice Crystal", ["Order"] = 7, ["Power"] = 4e+18, ["World"] = 4}, ["JungleBall"] = {["Cost"] = 11000000000000, ["DisplayName"] = "Jungle", ["Order"] = 2, ["Power"] = 9e+20, ["World"] = 5}, ["Jupiter"] = {["Cost"] = 3000000, ["DisplayName"] = "Jupiter", ["Order"] = 5, ["Power"] = 20000000, ["World"] = 2}, ["KingRex"] = {["Cost"] = 550000000000000, ["DisplayName"] = "King Rex", ["Order"] = 10, ["Power"] = 6e+24, ["World"] = 5}, ["KnightHelmet"] = {["Cost"] = 2600000000000000, ["DisplayName"] = "Knight Helmet", ["Order"] = 2, ["Power"] = 6e+25, ["World"] = 6}, ["LavaBall"] = {["Cost"] = 1350, ["DisplayName"] = "Lava Ball", ["Order"] = 7, ["Power"] = 1000, ["World"] = 1}, ["MagicOrb"] = {["Cost"] = 1e+16, ["DisplayName"] = "Magic Orb", ["Order"] = 5, ["Power"] = 1.3e+27, ["World"] = 6}, ["Mars"] = {["Cost"] = 800000, ["DisplayName"] = "Mars", ["Order"] = 2, ["Power"] = 600000, ["World"] = 2}, ["Meteor"] = {["Cost"] = 7600000, ["DisplayName"] = "Meteor", ["Order"] = 7, ["Power"] = 200000000, ["World"] = 2}, ["Moon"] = {["Cost"] = 600000, ["DisplayName"] = "Moon", ["Order"] = 1, ["Power"] = 200000, ["World"] = 2}, ["NeonCore"] = {["Cost"] = 100000000, ["DisplayName"] = "Neon Core", ["Order"] = 10, ["Power"] = 3000000000, ["World"] = 2}, ["Neptune"] = {["Cost"] = 1900000, ["DisplayName"] = "Neptune", ["Order"] = 4, ["Power"] = 6000000, ["World"] = 2}, ["Penguin"] = {["Cost"] = 175000000000, ["DisplayName"] = "Penguin", ["Order"] = 5, ["Power"] = 4e+17, ["World"] = 4}, ["Pineapple"] = {["Cost"] = 456000000, ["DisplayName"] = "Pineapple", ["Order"] = 4, ["Power"] = 750000000000, ["World"] = 3}, ["PirateTreasure"] = {["Cost"] = 4560000000, ["DisplayName"] = "Pirate Treasure", ["Order"] = 9, ["Power"] = 300000000000000, ["World"] = 3}, ["PlasmaOrb"] = {["Cost"] = 40000000, ["DisplayName"] = "Plasma Orb", ["Order"] = 9, ["Power"] = 1000000000, ["World"] = 2}, ["Potion"] = {["Cost"] = 4300000000000000, ["DisplayName"] = "Potion", ["Order"] = 3, ["Power"] = 2e+26, ["World"] = 6}, ["Pterodactyl"] = {["Cost"] = 105000000000000, ["DisplayName"] = "Pterodactyl", ["Order"] = 7, ["Power"] = 2e+23, ["World"] = 5}, ["Pufferfish"] = {["Cost"] = 1150000000, ["DisplayName"] = "Pufferfish", ["Order"] = 6, ["Power"] = 7500000000000, ["World"] = 3}, ["Purple"] = {["Cost"] = 30, ["DisplayName"] = "Purple", ["Order"] = 4, ["Power"] = 30, ["World"] = 1}, ["Raptor"] = {["Cost"] = 165000000000000, ["DisplayName"] = "Raptor", ["Order"] = 8, ["Power"] = 6e+23, ["World"] = 5}, ["Red"] = {["Cost"] = 1, ["DisplayName"] = "Red", ["Order"] = 2, ["Power"] = 3, ["World"] = 1}, ["RoyalCrown"] = {["Cost"] = 6200000000000000, ["DisplayName"] = "Royal Crown", ["Order"] = 4, ["Power"] = 6e+26, ["World"] = 6}, ["Ruby"] = {["Cost"] = 4e+16, ["DisplayName"] = "Enchanted Ruby", ["Order"] = 8, ["Power"] = 4e+28, ["World"] = 6}, ["Saturn"] = {["Cost"] = 4800000, ["DisplayName"] = "Saturn", ["Order"] = 6, ["Power"] = 60000000, ["World"] = 2}, ["Seashell"] = {["Cost"] = 144000000, ["DisplayName"] = "Seashell", ["Order"] = 1, ["Power"] = 25000000000, ["World"] = 3}, ["ShadowBall"] = {["Cost"] = 40000, ["DisplayName"] = "Shadow Ball", ["Order"] = 9, ["Power"] = 10000, ["World"] = 1}, ["SlimeBall"] = {["Cost"] = 600, ["DisplayName"] = "Slime Ball", ["Order"] = 6, ["Power"] = 300, ["World"] = 1}, ["SnowGlobe"] = {["Cost"] = 275000000000, ["DisplayName"] = "Snow Globe", ["Order"] = 6, ["Power"] = 1.2e+18, ["World"] = 4}, ["Snowball"] = {["Cost"] = 35000000000, ["DisplayName"] = "Snowball", ["Order"] = 1, ["Power"] = 4000000000000000, ["World"] = 4}, ["Snowman"] = {["Cost"] = 110000000000, ["DisplayName"] = "Snowman", ["Order"] = 4, ["Power"] = 1.2e+17, ["World"] = 4}, ["Spinosaurus"] = {["Cost"] = 265000000000000, ["DisplayName"] = "Spinosaurus", ["Order"] = 9, ["Power"] = 2e+24, ["World"] = 5}, ["Starfish"] = {["Cost"] = 192000000, ["DisplayName"] = "Starfish", ["Order"] = 2, ["Power"] = 75000000000, ["World"] = 3}, ["Stegosaurus"] = {["Cost"] = 66000000000000, ["DisplayName"] = "Stegosaurus", ["Order"] = 6, ["Power"] = 6e+22, ["World"] = 5}, ["Sun"] = {["Cost"] = 19000000, ["DisplayName"] = "Sun", ["Order"] = 9, ["Power"] = 2000000000, ["World"] = 2}, ["Tennis"] = {["Cost"] = 300, ["DisplayName"] = "Tennis Ball", ["Order"] = 6, ["Power"] = 300, ["World"] = 1}, ["Triceratops"] = {["Cost"] = 42000000000000, ["DisplayName"] = "Triceratops", ["Order"] = 5, ["Power"] = 2e+22, ["World"] = 5}, ["Tsunami"] = {["Cost"] = 9600000000, ["DisplayName"] = "Tsunami", ["Order"] = 10, ["Power"] = 900000000000000, ["World"] = 3}, ["Unicorn"] = {["Cost"] = 2.5e+16, ["DisplayName"] = "Unicorn", ["Order"] = 7, ["Power"] = 1.3e+28, ["World"] = 6}, ["Volleyball"] = {["Cost"] = 1000, ["DisplayName"] = "Volleyball", ["Order"] = 7, ["Power"] = 1000, ["World"] = 1}, ["Watermelon"] = {["Cost"] = 720000000, ["DisplayName"] = "Watermelon", ["Order"] = 5, ["Power"] = 2500000000000, ["World"] = 3}, ["WizardHat"] = {["Cost"] = 1.6e+16, ["DisplayName"] = "Wizard Hat", ["Order"] = 6, ["Power"] = 4e+27, ["World"] = 6}, ["Yeti"] = {["Cost"] = 690000000000, ["DisplayName"] = "Yeti", ["Order"] = 8, ["Power"] = 9e+18, ["World"] = 4}}, ["Boots"] = {["Basic"] = {["Cost"] = 700, ["DisplayName"] = "Basic Boots", ["Image"] = "rbxassetid://112497319439817", ["Order"] = 2, ["PowerMultiplier"] = 1.2, ["RobuxKey"] = "BootsBasic", ["RobuxPrice"] = 5}, ["Cosmic"] = {["Cost"] = 70000000000000, ["DisplayName"] = "Cosmic Boots", ["Image"] = "rbxassetid://102332847774998", ["Order"] = 10, ["PowerMultiplier"] = 35, ["RobuxKey"] = "BootsCosmic", ["RobuxPrice"] = 480}, ["Electric"] = {["Cost"] = 2000000000, ["DisplayName"] = "Electric Boots", ["Image"] = "rbxassetid://76849325158052", ["Order"] = 8, ["PowerMultiplier"] = 12, ["RobuxKey"] = "BootsElectric", ["RobuxPrice"] = 200}, ["Flame"] = {["Cost"] = 150000000, ["DisplayName"] = "Flame Boots", ["Image"] = "rbxassetid://84904408981888", ["Order"] = 7, ["PowerMultiplier"] = 8, ["RobuxKey"] = "BootsFlame", ["RobuxPrice"] = 96}, ["Golden"] = {["Cost"] = 8000000, ["DisplayName"] = "Golden Boots", ["Image"] = "rbxassetid://86803646738268", ["Order"] = 6, ["PowerMultiplier"] = 5, ["RobuxKey"] = "BootsGolden", ["RobuxPrice"] = 64}, ["Grass"] = {["Cost"] = 2000, ["DisplayName"] = "Grass Boots", ["Image"] = "rbxassetid://115611426196378", ["Order"] = 3, ["PowerMultiplier"] = 1.5, ["RobuxKey"] = "BootsGrass", ["RobuxPrice"] = 9}, ["Lucky"] = {["Cost"] = 1.7e+16, ["DisplayName"] = "Lucky Boots", ["Image"] = "rbxassetid://86257009864851", ["Order"] = 11, ["PowerMultiplier"] = 50, ["RobuxKey"] = "BootsLucky", ["RobuxPrice"] = 720}, ["None"] = {["Cost"] = 0, ["DisplayName"] = "No Boots", ["Order"] = 1, ["PowerMultiplier"] = 1}, ["Pro"] = {["Cost"] = 600000, ["DisplayName"] = "Pro Boots", ["Image"] = "rbxassetid://81821962890793", ["Order"] = 5, ["PowerMultiplier"] = 3, ["RobuxKey"] = "BootsPro", ["RobuxPrice"] = 40}, ["Shadow"] = {["Cost"] = 300000000000, ["DisplayName"] = "Shadow Boots", ["Image"] = "rbxassetid://78144704108102", ["Order"] = 9, ["PowerMultiplier"] = 20, ["RobuxKey"] = "BootsShadow", ["RobuxPrice"] = 320}, ["Speed"] = {["BossDrop"] = true, ["DisplayName"] = "Speed's Boots", ["Image"] = "rbxassetid://104599907519357", ["Order"] = 13, ["PowerMultiplier"] = 6}, ["Striker"] = {["Cost"] = 6500, ["DisplayName"] = "Striker Boots", ["Image"] = "rbxassetid://93638147487854", ["Order"] = 4, ["PowerMultiplier"] = 2, ["RobuxKey"] = "BootsStriker", ["RobuxPrice"] = 24}, ["Ultimate"] = {["DisplayName"] = "Ultimate Boots", ["Image"] = "rbxassetid://99580695757164", ["Order"] = 12, ["PowerMultiplier"] = 100, ["RobuxKey"] = "BootsUltimate", ["RobuxOnly"] = true, ["RobuxPrice"] = 799}}}
	GameData.Coaches = {["Order"] = {"PrimeMessi", "PrimeRonaldo", "Messi", "Ronaldo", "IShowSpeed", "Pele", "Maradona", "DavidBeckham", "RonaldoNazario", "LimitedCoach", "Mbappe", "Haaland", "ViniciusJr", "Neymar", "LamineYamal", "Zlatan", "JudeBellingham", "Dembele", "DesireDoue", "Olise", "Pedri", "Salah", "Raphinha", "ManuelNeuer", "HarryKane", "ColePalmer", "Max", "Tom", "Jake", "Ben", "Alex", "Ryan", "Andrew", "Luke", "James", "Oliver", "Sam", "Leo", "Finn", "Ethan", "Noah", "Oscar"}, ["Rarities"] = {["Common"] = {["B"] = 100, ["G"] = 235, ["R"] = 85}, ["Epic"] = {["B"] = 255, ["G"] = 90, ["R"] = 190}, ["GOAT"] = {["B"] = 255, ["G"] = 230, ["R"] = 40}, ["Legend"] = {["B"] = 25, ["G"] = 125, ["R"] = 255}, ["Legendary"] = {["B"] = 45, ["G"] = 195, ["R"] = 255}, ["Mythic"] = {["B"] = 95, ["G"] = 65, ["R"] = 255}, ["PRIME"] = {["B"] = 210, ["G"] = 50, ["R"] = 255}, ["Rare"] = {["B"] = 255, ["G"] = 155, ["R"] = 65}}, ["Bonuses"] = {["Common"] = {["Captain"] = {0.75, 0.12}, ["Trainer"] = {1, 0}}, ["Epic"] = {["Captain"] = {2.25, 0.3}, ["Trainer"] = {3, 0}}, ["GOAT"] = {["Captain"] = {18, 2.5}, ["Trainer"] = {25, 0}}, ["Legend"] = {["Captain"] = {10, 1.25}, ["Trainer"] = {13, 0}}, ["Legendary"] = {["Captain"] = {3.75, 0.5}, ["Trainer"] = {5, 0}}, ["Mythic"] = {["Captain"] = {6, 0.75}, ["Trainer"] = {8, 0}}, ["PRIME"] = {["Captain"] = {26, 7}, ["Trainer"] = {35, 0}}, ["Rare"] = {["Captain"] = {1.25, 0.2}, ["Trainer"] = {1.75, 0}}}, ["Items"] = {["Alex"] = {["DisplayName"] = "Coach Alex", ["PowerBonus"] = 1.75, ["Rarity"] = "Rare", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Andrew"] = {["DisplayName"] = "Coach Andrew", ["PowerBonus"] = 1.75, ["Rarity"] = "Rare", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Ben"] = {["DisplayName"] = "Coach Ben", ["PowerBonus"] = 0.75, ["Rarity"] = "Common", ["Role"] = "Captain", ["WinsBonus"] = 0.12}, ["ColePalmer"] = {["DisplayName"] = "Cole Palmer", ["PowerBonus"] = 3, ["Rarity"] = "Epic", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["DavidBeckham"] = {["DisplayName"] = "David Beckham", ["PowerBonus"] = 10, ["Rarity"] = "Legend", ["Role"] = "Captain", ["WinsBonus"] = 1.25}, ["Dembele"] = {["DisplayName"] = "Dembele", ["PowerBonus"] = 5, ["Rarity"] = "Legendary", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["DesireDoue"] = {["DisplayName"] = "Desire Doue", ["PowerBonus"] = 5, ["Rarity"] = "Legendary", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Ethan"] = {["DisplayName"] = "Coach Ethan", ["PowerBonus"] = 1.25, ["Rarity"] = "Rare", ["Role"] = "Captain", ["WinsBonus"] = 0.2}, ["Finn"] = {["DisplayName"] = "Coach Finn", ["PowerBonus"] = 1, ["Rarity"] = "Common", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Haaland"] = {["DisplayName"] = "Haaland", ["PowerBonus"] = 8, ["Rarity"] = "Mythic", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["HarryKane"] = {["DisplayName"] = "Harry Kane", ["PowerBonus"] = 2.25, ["Rarity"] = "Epic", ["Role"] = "Captain", ["WinsBonus"] = 0.3}, ["IShowSpeed"] = {["DisplayName"] = "Speed", ["Exclusive"] = "Boss", ["PowerBonus"] = 24, ["Rarity"] = "GOAT", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Jake"] = {["DisplayName"] = "Coach Jake", ["PowerBonus"] = 1, ["Rarity"] = "Common", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["James"] = {["DisplayName"] = "Coach James", ["PowerBonus"] = 1.75, ["Rarity"] = "Rare", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["JudeBellingham"] = {["DisplayName"] = "Jude Bellingham", ["PowerBonus"] = 3.75, ["Rarity"] = "Legendary", ["Role"] = "Captain", ["WinsBonus"] = 0.5}, ["LamineYamal"] = {["DisplayName"] = "Lamine Yamal", ["PowerBonus"] = 6, ["Rarity"] = "Mythic", ["Role"] = "Captain", ["WinsBonus"] = 0.75}, ["Leo"] = {["DisplayName"] = "Coach Leo", ["PowerBonus"] = 0.75, ["Rarity"] = "Common", ["Role"] = "Captain", ["WinsBonus"] = 0.12}, ["LimitedCoach"] = {["DisplayName"] = "Phantom", ["Exclusive"] = "Daily", ["PowerBonus"] = 13, ["Rarity"] = "Legend", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Luke"] = {["DisplayName"] = "Coach Luke", ["PowerBonus"] = 1.25, ["Rarity"] = "Rare", ["Role"] = "Captain", ["WinsBonus"] = 0.2}, ["ManuelNeuer"] = {["DisplayName"] = "Manuel Neuer", ["PowerBonus"] = 2.25, ["Rarity"] = "Epic", ["Role"] = "Captain", ["WinsBonus"] = 0.3}, ["Maradona"] = {["DisplayName"] = "Maradona", ["PowerBonus"] = 13, ["Rarity"] = "Legend", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Max"] = {["DisplayName"] = "Coach Max", ["PowerBonus"] = 1, ["Rarity"] = "Common", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Mbappe"] = {["DisplayName"] = "Mbappe", ["PowerBonus"] = 8, ["Rarity"] = "Mythic", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Messi"] = {["DisplayName"] = "Messi", ["PowerBonus"] = 25, ["Rarity"] = "GOAT", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Neymar"] = {["DisplayName"] = "Neymar", ["PowerBonus"] = 6, ["Rarity"] = "Mythic", ["Role"] = "Captain", ["WinsBonus"] = 0.75}, ["Noah"] = {["DisplayName"] = "Coach Noah", ["PowerBonus"] = 1.75, ["Rarity"] = "Rare", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Olise"] = {["DisplayName"] = "Olise", ["PowerBonus"] = 5, ["Rarity"] = "Legendary", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Oliver"] = {["DisplayName"] = "Coach Oliver", ["PowerBonus"] = 1.25, ["Rarity"] = "Rare", ["Role"] = "Captain", ["WinsBonus"] = 0.2}, ["Oscar"] = {["DisplayName"] = "Coach Oscar", ["PowerBonus"] = 1.25, ["Rarity"] = "Rare", ["Role"] = "Captain", ["WinsBonus"] = 0.2}, ["Pedri"] = {["DisplayName"] = "Pedri", ["PowerBonus"] = 3, ["Rarity"] = "Epic", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Pele"] = {["DisplayName"] = "Pele", ["PowerBonus"] = 10, ["Rarity"] = "Legend", ["Role"] = "Captain", ["WinsBonus"] = 1.25}, ["PrimeMessi"] = {["DisplayName"] = "Prime Messi", ["PowerBonus"] = 35, ["Rarity"] = "PRIME", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["PrimeRonaldo"] = {["DisplayName"] = "Prime Ronaldo", ["PowerBonus"] = 26, ["Rarity"] = "PRIME", ["Role"] = "Captain", ["WinsBonus"] = 7}, ["Raphinha"] = {["DisplayName"] = "Raphinha", ["PowerBonus"] = 2.25, ["Rarity"] = "Epic", ["Role"] = "Captain", ["WinsBonus"] = 0.3}, ["Ronaldo"] = {["DisplayName"] = "Ronaldo", ["PowerBonus"] = 18, ["Rarity"] = "GOAT", ["Role"] = "Captain", ["WinsBonus"] = 2.5}, ["RonaldoNazario"] = {["DisplayName"] = "Ronaldo Nazario", ["PowerBonus"] = 13, ["Rarity"] = "Legend", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Ryan"] = {["DisplayName"] = "Coach Ryan", ["PowerBonus"] = 1.25, ["Rarity"] = "Rare", ["Role"] = "Captain", ["WinsBonus"] = 0.2}, ["Salah"] = {["DisplayName"] = "Salah", ["PowerBonus"] = 3, ["Rarity"] = "Epic", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Sam"] = {["DisplayName"] = "Coach Sam", ["PowerBonus"] = 1, ["Rarity"] = "Common", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Tom"] = {["DisplayName"] = "Coach Tom", ["PowerBonus"] = 0.75, ["Rarity"] = "Common", ["Role"] = "Captain", ["WinsBonus"] = 0.12}, ["ViniciusJr"] = {["DisplayName"] = "Vinicius Jr", ["PowerBonus"] = 8, ["Rarity"] = "Mythic", ["Role"] = "Trainer", ["WinsBonus"] = 0}, ["Zlatan"] = {["DisplayName"] = "Zlatan", ["PowerBonus"] = 3.75, ["Rarity"] = "Legendary", ["Role"] = "Captain", ["WinsBonus"] = 0.5}}}
	GameData.BallUnlock = {["Worlds"] = {{"Classic", "BeachBall", "Basketball", "BowlingBall", "AmericanFootball", "SlimeBall", "LavaBall", "CrystalBall", "ShadowBall", "Golden"}, {"Moon", "Mars", "Earth", "Neptune", "Jupiter", "Saturn", "Meteor", "Comet", "Sun", "BlackHole"}, {"Seashell", "Starfish", "Coconut", "Pineapple", "Watermelon", "Pufferfish", "Fishbowl", "GiantPearl", "PirateTreasure", "Tsunami"}, {"Snowball", "HotCocoa", "Gift", "Snowman", "Penguin", "SnowGlobe", "IceCrystal", "Yeti", "Aurora", "Blizzard"}, {"DinoEgg", "JungleBall", "Fossil", "Amber", "Triceratops", "Stegosaurus", "Pterodactyl", "Raptor", "Spinosaurus", "KingRex"}, {"Cannonball", "KnightHelmet", "Potion", "RoyalCrown", "MagicOrb", "WizardHat", "Unicorn", "Ruby", "DragonEgg", "DragonEye"}}, ["StepPrice"] = {["Amber"] = 25, ["AmericanFootball"] = 15, ["Aurora"] = 39, ["BlackHole"] = 59, ["Blizzard"] = 59, ["Cannonball"] = 25, ["Coconut"] = 25, ["Comet"] = 25, ["CrystalBall"] = 49, ["DinoEgg"] = 25, ["DragonEgg"] = 39, ["DragonEye"] = 59, ["Earth"] = 25, ["Fishbowl"] = 25, ["Fossil"] = 25, ["GiantPearl"] = 25, ["Gift"] = 25, ["Golden"] = 25, ["HotCocoa"] = 25, ["IceCrystal"] = 25, ["JungleBall"] = 25, ["Jupiter"] = 25, ["KingRex"] = 59, ["KnightHelmet"] = 25, ["LavaBall"] = 15, ["MagicOrb"] = 25, ["Mars"] = 25, ["Meteor"] = 25, ["Moon"] = 25, ["Neptune"] = 25, ["Penguin"] = 25, ["Pineapple"] = 25, ["PirateTreasure"] = 39, ["Potion"] = 25, ["Pterodactyl"] = 25, ["Pufferfish"] = 25, ["Raptor"] = 25, ["RoyalCrown"] = 25, ["Ruby"] = 25, ["Saturn"] = 25, ["Seashell"] = 25, ["ShadowBall"] = 49, ["SlimeBall"] = 15, ["SnowGlobe"] = 25, ["Snowball"] = 25, ["Snowman"] = 25, ["Spinosaurus"] = 39, ["Starfish"] = 25, ["Stegosaurus"] = 25, ["Sun"] = 39, ["Triceratops"] = 25, ["Tsunami"] = 59, ["Unicorn"] = 25, ["Watermelon"] = 25, ["WizardHat"] = 25, ["Yeti"] = 25}, ["Tiers"] = {{["Price"] = 15, ["ProductId"] = 3730942636}, {["Price"] = 25, ["ProductId"] = 3730942677}, {["Price"] = 35, ["ProductId"] = 3730942690}, {["Price"] = 49, ["ProductId"] = 3730942703}, {["Price"] = 59, ["ProductId"] = 3730942743}, {["Price"] = 79, ["ProductId"] = 3730942755}, {["Price"] = 99, ["ProductId"] = 3730942764}, {["Price"] = 129, ["ProductId"] = 3730942775}, {["Price"] = 159, ["ProductId"] = 3730942806}, {["Price"] = 199, ["ProductId"] = 3730942815}, {["Price"] = 249, ["ProductId"] = 3730942823}, {["Price"] = 299, ["ProductId"] = 3730942833}}}
	GameData.DailyRewards = {["DaySeconds"] = 86400, ["Rewards"] = {{["Claims"] = 4, ["Kind"] = "Wins", ["Minimum"] = 10}, {["Kind"] = "CoachRoll"}, {["Kind"] = "LuckBoost", ["Seconds"] = 600}, {["Kind"] = "Power", ["Minimum"] = 100, ["Seconds"] = 300}, {["Kind"] = "WinsBoost", ["Seconds"] = 1800}, {["Claims"] = 8, ["Kind"] = "Wins", ["Minimum"] = 25}, {["CoachId"] = "LimitedCoach", ["Kind"] = "ExclusiveCoach"}}}
	GameData.PlaytimeRewards = {["DaySeconds"] = 86400, ["MaxSeconds"] = 5400, ["Rewards"] = {{["At"] = 120, ["Kind"] = "Power", ["Minimum"] = 50, ["Seconds"] = 60}, {["At"] = 300, ["Claims"] = 2, ["Kind"] = "Wins", ["Minimum"] = 5}, {["At"] = 600, ["Kind"] = "CoachRoll"}, {["At"] = 900, ["Kind"] = "LuckBoost", ["Seconds"] = 300}, {["At"] = 1200, ["Claims"] = 4, ["Kind"] = "Wins", ["Minimum"] = 10}, {["At"] = 1500, ["Kind"] = "Power", ["Minimum"] = 100, ["Seconds"] = 120}, {["At"] = 1800, ["Kind"] = "WinsBoost", ["Seconds"] = 300}, {["At"] = 2400, ["Kind"] = "CoachRoll", ["MinRarity"] = "Epic"}, {["At"] = 3000, ["Kind"] = "Power", ["Minimum"] = 200, ["Seconds"] = 240}, {["At"] = 3600, ["Claims"] = 6, ["Kind"] = "Wins", ["Minimum"] = 25}, {["At"] = 4500, ["Kind"] = "PowerBoost", ["Seconds"] = 600}, {["At"] = 5400, ["Kind"] = "CoachRoll", ["MinRarity"] = "Legendary"}}, ["SkipTiers"] = {{["Below"] = 600, ["Product"] = "PlaytimeSkip1"}, {["Below"] = 1800, ["Product"] = "PlaytimeSkip2"}, {["Product"] = "PlaytimeSkip3"}}}
	GameData.CoachVending = {["RarityWeights"] = {["Common"] = 7.2, ["Epic"] = 2, ["GOAT"] = 0.05, ["Legend"] = 0.1, ["Legendary"] = 1, ["Mythic"] = 0.3, ["Rare"] = 3.4}, ["RarityRank"] = {["Common"] = 1, ["Epic"] = 3, ["GOAT"] = 7, ["Legend"] = 6, ["Legendary"] = 4, ["Mythic"] = 5, ["Rare"] = 2}, ["LuckMultiplier"] = 2, ["LuckMinRarity"] = "Epic", ["RollIntervals"] = {0.08, 0.08, 0.1, 0.12, 0.14, 0.18, 0.23, 0.3, 0.4, 0.55, 0.75, 0.95}, ["FinalGrowDuration"] = 0.6, ["IntroDuration"] = 1.12, ["FastRollDuration"] = 0.8, ["DisplayScale"] = 0.55, ["CarouselSpeed"] = 0.45, ["RenderDistance"] = 45, ["LegacyResults"] = {["World1"] = {["Ben"] = true, ["Ryan"] = true, ["Luke"] = true, ["Oliver"] = true}}}
	GameData.Boss = {["Ambience"] = {["Atmosphere"] = {["Color"] = {["B"] = 150, ["G"] = 195, ["R"] = 255}, ["Decay"] = {["B"] = 110, ["G"] = 130, ["R"] = 200}, ["Density"] = 0.22, ["Glare"] = 0.2, ["Haze"] = 1.2, ["Offset"] = 0.3}, ["ColorCorrection"] = {["Brightness"] = 0.04, ["Contrast"] = 0.1, ["Saturation"] = 0.2, ["TintColor"] = {["B"] = 235, ["G"] = 245, ["R"] = 255}}, ["Embers"] = {["Color"] = {["B"] = 90, ["G"] = 210, ["R"] = 255}, ["Rate"] = 10}, ["FadeTime"] = 2, ["Lighting"] = {["Ambient"] = {["B"] = 125, ["G"] = 140, ["R"] = 175}, ["Brightness"] = 3, ["ClockTime"] = 17.2, ["ColorShift_Top"] = {["B"] = 130, ["G"] = 190, ["R"] = 255}, ["ExposureCompensation"] = 0.2, ["OutdoorAmbient"] = {["B"] = 120, ["G"] = 140, ["R"] = 185}}, ["Sky"] = "BossSky"}, ["Animations"] = {["Bark"] = "", ["Dash"] = "", ["DashStance"] = "", ["Downed"] = "", ["Escape"] = "", ["HealFloat"] = "", ["Hit"] = "", ["Idle"] = "", ["Intro"] = "", ["MinionWalk"] = "", ["Shockwave"] = "", ["SlamFall"] = "", ["SlamJump"] = "", ["SlamLand"] = "", ["Walk"] = ""}, ["ArenaName"] = "BossArena", ["AttackDamage"] = {["Barrage"] = 25, ["Dash"] = 30, ["LaneBlast"] = 30, ["Minion"] = 10, ["Shockwave"] = 20, ["Slam"] = 35}, ["Bark"] = {["MaxAlive"] = 8, ["MaxMinions"] = 6, ["MinMinions"] = 2, ["PlayersPerExtraMinion"] = 3, ["Recover"] = 1, ["Windup"] = 0.8}, ["Barrage"] = {["EnragedWaves"] = 4, ["Gap"] = 0.7, ["Kick"] = 0.6, ["Radius"] = 7, ["RandomDrops"] = 3, ["Recover"] = 0.6, ["Spread"] = 3, ["Waves"] = 3, ["Windup"] = 1.1}, ["BossHealthPerPlayer"] = 102000, ["BossModelName"] = "IShowSpeed Boss", ["BossScale"] = 3, ["Countdown"] = 600, ["DamageFlashColor"] = {["B"] = 40, ["G"] = 40, ["R"] = 255}, ["DamagePerDecade"] = 1.6, ["Dash"] = {["MaxLength"] = 110, ["MinLength"] = 30, ["Recover"] = 0.5, ["Speed"] = 125, ["Width"] = 15, ["Windup"] = 1}, ["DeathPauseLimit"] = 30, ["DeathProducts"] = {["Revive"] = "BossRevive", ["WinNow"] = "BossWinNow"}, ["DeathTime"] = 6, ["DefaultIdleAnimation"] = "rbxassetid://180435571", ["DefaultWalkAnimation"] = "rbxassetid://180426354", ["Defeat"] = {["Duration"] = 3.6, ["SinkDelay"] = 1.3, ["SinkTime"] = 2, ["Subtitle"] = "%s defeated!", ["Title"] = "VICTORY!"}, ["DisplayName"] = "SPEED", ["DomeColor"] = {["B"] = 50, ["G"] = 200, ["R"] = 255}, ["DownedDamageMultiplier"] = 1.5, ["EmptyArrivalRetry"] = 120, ["EnrageBelow"] = 0.25, ["EnrageRestScale"] = 0.5, ["EnrageWindupScale"] = 0.75, ["FightTimeLimit"] = 180, ["FirstCountdown"] = 600, ["Heal"] = {["CrystalBaseHits"] = 3, ["CrystalHitsPerExtraPlayer"] = 2, ["CrystalMaxHits"] = 30, ["DownedTime"] = 6, ["Duration"] = 15, ["FloatHeight"] = 16, ["FlyTime"] = 1.2, ["HealPerCrystalPerSecond"] = 0.006, ["Thresholds"] = {0.6, 0.3}}, ["HitInvulnerability"] = 0.6, ["Images"] = {["SkipIcon"] = ""}, ["Intro"] = {["Breather"] = 1, ["Depth"] = 22, ["DomeBreakAt"] = 4.6, ["Duration"] = 6, ["RiseDelay"] = 0.5, ["RiseTime"] = 2.6, ["Subtitle"] = "HAS ARRIVED!", ["TitleAt"] = 2.8}, ["JoinWindow"] = 30, ["KickBurst"] = 10, ["KickDamage"] = 1275, ["KickInterval"] = 0.4, ["KickRange"] = 60, ["KickRefill"] = 5, ["KickStrengthPerDecade"] = 1.6, ["KnockedModelName"] = "IShowSpeed Boss (Knocked)", ["LaneBlast"] = {["EnragedLanes"] = 6, ["Gap"] = 1.1, ["Lanes"] = 4, ["Recover"] = 0.8, ["Waves"] = 2, ["Width"] = 11, ["Windup"] = 1.4}, ["LateJoinWindow"] = 30, ["MaxDamageTaken"] = 5, ["MaxKickStrength"] = 1.25, ["MinDamageTaken"] = 0.25, ["MinKickStrength"] = 0.1, ["Minion"] = {["Hits"] = 2, ["Lifetime"] = 25, ["Scale"] = 1, ["Speed"] = 17, ["TouchCooldown"] = 1, ["TouchRadius"] = 3.5}, ["MoveWeights"] = {["Bark"] = 1.6, ["Barrage"] = 1.2, ["Dash"] = 1.2, ["LaneBlast"] = 1, ["Shockwave"] = 1, ["Slam"] = 1.2}, ["NameColor"] = {["B"] = 45, ["G"] = 92, ["R"] = 255}, ["PeakPowerMemory"] = 600, ["PlayerMaxHealth"] = 100, ["RebirthDamage"] = {["Floor"] = 0.7, ["From"] = 8, ["To"] = 30}, ["RecommendedPower"] = 1000000, ["RegenDelay"] = 6, ["RegenPerSecond"] = 2, ["RespawnInvulnerability"] = 1.5, ["RestTime"] = 0.45, ["ResultsDuration"] = 8, ["ReviveInvulnerability"] = 2, ["Rewards"] = {["BootsChance"] = 0.35, ["BootsId"] = "Speed", ["CoachChance"] = 0.02, ["CoachId"] = "IShowSpeed", ["ConsolationFraction"] = 0.25, ["MinContribution"] = 0.25, ["MinHits"] = 5, ["WinNowGivesBoots"] = true, ["WinsMultiplier"] = 10}, ["Shockwave"] = {["Gap"] = 0.9, ["Height"] = 2.5, ["Rings"] = 2, ["Speed"] = 38, ["StartRadius"] = 6, ["Thickness"] = 3, ["Windup"] = 1.3}, ["SkipHiddenBelow"] = 10, ["SkipQueueDelay"] = 60, ["Slam"] = {["Fall"] = 0.3, ["FollowSharpness"] = 6, ["Height"] = 30, ["Lock"] = 0.6, ["Radius"] = 16, ["Recover"] = 0.9, ["Rise"] = 0.55, ["Track"] = 0.6}, ["VortexColor"] = {["B"] = 255, ["G"] = 70, ["R"] = 190}, ["WalkMaxTime"] = 1.4, ["WalkSpeed"] = 22, ["WarnDamageTakenAbove"] = 1.8}
	GameData.CoachConfig = {["BaseEquipped"] = 3, ["FollowDistance"] = 4, ["FollowResponse"] = 10, ["GroundInterval"] = 0.1, ["IdleAnimationId"] = "rbxassetid://180435571", ["MaxEquipped"] = 12, ["MaxInventory"] = 20, ["MaxSlotTier"] = 3, ["RenderDistance"] = 180, ["Scale"] = 0.5, ["Spacing"] = 2.5, ["TeleportDistance"] = 60, ["WalkAnimationId"] = "rbxassetid://180426354"}
	GameData.Training = {["KickUpInterval"] = 0.25, ["SquatPowerPerSecond"] = 6, ["SquatRewardInterval"] = 0.5}
	GameData.Tutorial = {["FirstChargeTravelTime"] = 0.85, ["Football"] = "BeachBall", ["FootballCost"] = 1, ["NextWallDamage"] = 30, ["PanDuration"] = 1.5, ["RebirthHintDuration"] = 10, ["RebirthReminderDuration"] = 15, ["TrainingPower"] = 50, ["TrainingRack"] = "Grass", ["TypeCharacterInterval"] = 0.03}
	GameData.AdBoost = {["ClosedRetry"] = 90, ["Enabled"] = true, ["FailedRetry"] = 30, ["Icon"] = "rbxassetid://117395234484843", ["OfferDelay"] = 2, ["ProductId"] = 3740146123, ["Recheck"] = 20, ["Seconds"] = 25, ["Speed"] = 2}
	GameData.LimitedOffer = {["DisplayName"] = "Galaxy Ball", ["Image"] = "rbxassetid://98540572421780", ["Item"] = "GalaxyOrb", ["Key"] = "GalaxyBall", ["ProductId"] = 3731818393, ["Stock"] = 500, ["Tagline"] = "Always 1200% Better"}
	GameData.FirstMinutes = {["BuyBallHelp"] = {["Enabled"] = true, ["StepOnPad"] = true}}
	GameData.PrimeCoaches = {["Repeatable"] = false, ["Coaches"] = {["PrimeMessi"] = {["ProductId"] = 3732387472, ["DisplayName"] = "Prime Messi"}, ["PrimeRonaldo"] = {["ProductId"] = 3732387507, ["DisplayName"] = "Prime Ronaldo"}}}
	GameData.WorldLock = {["ModelName"] = "WorldPortalBigChains", ["PortalName"] = "WorldPortalBig", ["KickRange"] = 45, ["KickDamagePerPower"] = 2.5}
	GameData.UpdateLog = {["Upcoming"] = {["Tab"] = "Coming Soon", ["Title"] = "WORLD 7", ["Release"] = {["Weekday"] = 7, ["HourUTC"] = 15}}, ["Entries"] = {{["Colors"] = {{["B"] = 255, ["G"] = 170, ["R"] = 230}, {["B"] = 180, ["G"] = 40, ["R"] = 110}}, ["Id"] = "World6", ["Lines"] = {"  New World: Fantasy Castle", "  10 New Balls", "  6 New Kick Lanes", "  New Rare Kick: Catapult", "  New Rare Kick: Dragon's Fury", "  Dragon Flight into World 6"}, ["Reward"] = {["Boosts"] = {["Power"] = 480, ["Wins"] = 480}, ["Text"] = "2x Power + 2x Wins (8 min)"}, ["Subtitle"] = "Fantasy Castle", ["Tab"] = "World 6", ["Title"] = "WORLD 6"}, {["Colors"] = {{["B"] = 90, ["G"] = 240, ["R"] = 170}, {["B"] = 60, ["G"] = 140, ["R"] = 30}}, ["Id"] = "World5", ["Lines"] = {"  New World: Dino Jungle", "  10 New Balls", "  6 New Kick Lanes", "  New Rare Kick: Rex Chomp", "  New Rare Kick: Eruption", "  Vine Swing into World 5"}, ["Reward"] = {["Boosts"] = {["Power"] = 480, ["Wins"] = 480}, ["Text"] = "2x Power + 2x Wins (8 min)"}, ["Subtitle"] = "Dino Jungle", ["Tab"] = "World 5", ["Title"] = "WORLD 5"}, {["Colors"] = {{["B"] = 255, ["G"] = 210, ["R"] = 130}, {["B"] = 215, ["G"] = 110, ["R"] = 40}}, ["Id"] = "World4", ["Lines"] = {"  New World: Winter Wonderland", "  10 New Balls", "  6 New Kick Lanes", "  New Rare Kick: Yeti Smash", "  New Rare Kick: Avalanche", "  Sled Ride into World 4"}, ["Reward"] = {["Boosts"] = {["Power"] = 900, ["Wins"] = 900}, ["Text"] = "2x Power + 2x Wins (15 min)"}, ["Subtitle"] = "Winter Wonderland", ["Tab"] = "World 4", ["Title"] = "WORLD 4"}, {["Colors"] = {{["B"] = 215, ["G"] = 230, ["R"] = 90}, {["B"] = 185, ["G"] = 150, ["R"] = 20}}, ["Id"] = "World3", ["Lines"] = {"  New World: Tropical Beach", "  10 New Balls", "  6 New Kick Lanes", "  New Rare Kick: Thunderbolt", "  New Rare Kick: Tidal Wave", "  Surf Ride into World 3"}, ["Subtitle"] = "Tropical Beach", ["Tab"] = "World 3", ["Title"] = "WORLD 3"}, {["Colors"] = {{["B"] = 60, ["G"] = 120, ["R"] = 255}, {["B"] = 150, ["G"] = 40, ["R"] = 150}}, ["Id"] = "World2", ["Lines"] = {"  New World: Volcanic Cosmos", "  New Balls", "  6 New Kick Lanes", "  New Rare Kick: Meteor Strike", "  New Rare Kick: Galaxy Breaker"}, ["Subtitle"] = "Volcanic Cosmos", ["Tab"] = "World 2", ["Title"] = "WORLD 2"}}}
	GameData.ProductIds = {["AdTrainSpeedProductId"] = 3740146123, ["AutoRebirthGamePassId"] = 2004519351, ["AutoRebirthGiftProductId"] = 3716551405, ["BallUnlockTier10ProductId"] = 3730942815, ["BallUnlockTier11ProductId"] = 3730942823, ["BallUnlockTier12ProductId"] = 3730942833, ["BallUnlockTier1ProductId"] = 3730942636, ["BallUnlockTier2ProductId"] = 3730942677, ["BallUnlockTier3ProductId"] = 3730942690, ["BallUnlockTier4ProductId"] = 3730942703, ["BallUnlockTier5ProductId"] = 3730942743, ["BallUnlockTier6ProductId"] = 3730942755, ["BallUnlockTier7ProductId"] = 3730942764, ["BallUnlockTier8ProductId"] = 3730942775, ["BallUnlockTier9ProductId"] = 3730942806, ["BootsBasicProductId"] = 3716550013, ["BootsCosmicProductId"] = 3716549962, ["BootsElectricProductId"] = 3716549980, ["BootsFlameProductId"] = 3716549987, ["BootsGoldenProductId"] = 3716549991, ["BootsGrassProductId"] = 3716550006, ["BootsLuckyProductId"] = 3716549956, ["BootsProProductId"] = 3716549995, ["BootsShadowProductId"] = 3716549972, ["BootsStrikerProductId"] = 3716550003, ["BootsUltimateProductId"] = 3716549944, ["BossReviveProductId"] = 3718547852, ["BossWinNowProductId"] = 3718547854, ["CoachOfferCommonProductId"] = 3720029304, ["CoachOfferEpicProductId"] = 3720029318, ["CoachOfferGOATProductId"] = 3720029337, ["CoachOfferLegendProductId"] = 3720029329, ["CoachOfferLegendaryProductId"] = 3720029322, ["CoachOfferMythicProductId"] = 3720029325, ["CoachOfferRareProductId"] = 3720029310, ["CoachSlots12ProductId"] = 3716539506, ["CoachSlots6ProductId"] = 3716539416, ["CoachSlots9ProductId"] = 3716539456, ["DiamondRackGamePassId"] = 2007021286, ["DiamondRackGiftProductId"] = 3716551398, ["FastRollGamePassId"] = 2098376174, ["FastRollGiftProductId"] = 3737576531, ["GalaxyRackGamePassId"] = 2006223281, ["GalaxyRackGiftProductId"] = 3716551382, ["GalaxyRackW2GiftProductId"] = 3731885317, ["GalaxyRackW2ProductId"] = 3731885272, ["GalaxyRackW3GiftProductId"] = 3734772467, ["GalaxyRackW3ProductId"] = 3734772462, ["GalaxyRackW4GiftProductId"] = 3737338219, ["GalaxyRackW4ProductId"] = 3737338207, ["GalaxyRackW5GiftProductId"] = 3739189537, ["GalaxyRackW5ProductId"] = 3739189526, ["GalaxyRackW6GiftProductId"] = 3742560065, ["GalaxyRackW6ProductId"] = 3742560008, ["GoldRackGamePassId"] = 2005443326, ["GoldRackGiftProductId"] = 3716551442, ["InfernoRackGamePassId"] = 2005269308, ["InfernoRackGiftProductId"] = 3716551390, ["InfernoRackW2GiftProductId"] = 3731885297, ["InfernoRackW2ProductId"] = 3731885203, ["InfernoRackW3GiftProductId"] = 3734772457, ["InfernoRackW3ProductId"] = 3734772451, ["InfernoRackW4GiftProductId"] = 3737338201, ["InfernoRackW4ProductId"] = 3737338193, ["InfernoRackW5GiftProductId"] = 3739189518, ["InfernoRackW5ProductId"] = 3739189480, ["InfernoRackW6GiftProductId"] = 3742559983, ["InfernoRackW6ProductId"] = 3742559791, ["LimitedOfferProductId"] = 3731818393, ["NextCoachSlotProductId"] = 3716539416, ["NextPowerMultiplierProductId"] = 3716550092, ["OfflineReward2xProductId"] = 3716550219, ["OfflineReward5xProductId"] = 3716550037, ["PlaytimeSkip1ProductId"] = 3735255554, ["PlaytimeSkip2ProductId"] = 3735255566, ["PlaytimeSkip3ProductId"] = 3735255581, ["PotionPower10mGiftProductId"] = 3716551564, ["PotionPower10mProductId"] = 3716551559, ["PotionPower1hGiftProductId"] = 3716551595, ["PotionPower1hProductId"] = 3716551588, ["PotionPower30mGiftProductId"] = 3716551579, ["PotionPower30mProductId"] = 3716551569, ["PotionWins10mGiftProductId"] = 3716551619, ["PotionWins10mProductId"] = 3716551611, ["PotionWins1hGiftProductId"] = 3716551652, ["PotionWins1hProductId"] = 3716551645, ["PotionWins30mGiftProductId"] = 3716551636, ["PotionWins30mProductId"] = 3716551624, ["Power1ProductId"] = 3737102580, ["Power1W2ProductId"] = 3737102595, ["Power2ProductId"] = 3737102582, ["Power2W2ProductId"] = 3737102601, ["Power3ProductId"] = 3737102585, ["Power3W2ProductId"] = 3737102605, ["Power4ProductId"] = 3737102589, ["Power4W2ProductId"] = 3737102608, ["PowerMultiplier128GiftProductId"] = 3716551489, ["PowerMultiplier128ProductId"] = 3716550042, ["PowerMultiplier16GiftProductId"] = 3716551503, ["PowerMultiplier16ProductId"] = 3716550072, ["PowerMultiplier1_5GiftProductId"] = 3716551528, ["PowerMultiplier1_5ProductId"] = 3716550098, ["PowerMultiplier2GiftProductId"] = 3716551522, ["PowerMultiplier2ProductId"] = 3716550092, ["PowerMultiplier32GiftProductId"] = 3716551497, ["PowerMultiplier32ProductId"] = 3716550062, ["PowerMultiplier4GiftProductId"] = 3716551516, ["PowerMultiplier4ProductId"] = 3716550087, ["PowerMultiplier64GiftProductId"] = 3716551493, ["PowerMultiplier64ProductId"] = 3716550052, ["PowerMultiplier8GiftProductId"] = 3716551511, ["PowerMultiplier8ProductId"] = 3716550082, ["PrimeMessiProductId"] = 3732387472, ["PrimeRonaldoProductId"] = 3732387507, ["RebirthNowProductId"] = 3716550165, ["RunSpeedGamePassId"] = 2006697341, ["RunSpeedGiftProductId"] = 3716551432, ["SkipBossTimerProductId"] = 3718204875, ["SkipLevelProductId"] = 3716550159, ["StarterPackGamePassId"] = 2005917376, ["StarterPackGiftProductId"] = 3716549817, ["VIPGamePassId"] = 2005263344, ["VIPGiftProductId"] = 3716551416, ["Wins10xProductId"] = 3716550174}
	GameData.Workspace = {["Worlds"] = {["World1"] = {["Children"] = {"AFK", "Balls", "BootsShop", "Claims", "CoachIndexBook", "Environment", "FreeGiftChest", "GoalKeeper", "KickLanes", "SoccerGoal", "UltimateBootsStand", "VendingMachine", "Walls", "WorldPortal", "WorldPortalBig", "WorldPortalBigChains", "Zones", "shotcam", "shotpoint"}, ["Balls"] = {"AmericanFootball", "Basketball", "BeachBall", "BowlingBall", "Classic", "CrystalBall", "Golden", "LavaBall", "ShadowBall", "SlimeBall"}, ["KickLanes"] = {"Grass", "Hacker", "Ice", "Sakura", "Space", "VIPGold"}, ["AFK"] = {"Basic_Stage01", "Basic_Stage02", "Basic_Stage03", "Basic_Stage04", "Basic_Stage05", "Basic_Stage06", "Basic_Stage07", "Basic_Stage08", "Basic_Stage09", "Basic_Stage10", "Basic_Stage11", "Basic_Stage12", "Basic_Stage13", "Basic_Stage14", "Gold_Stage01", "Gold_Stage02", "Gold_Stage03", "Gold_Stage04", "Gold_Stage05", "Gold_Stage06", "Gold_Stage07", "Gold_Stage08", "Gold_Stage09", "Gold_Stage10", "Gold_Stage11", "Gold_Stage12", "Gold_Stage13", "Gold_Stage14", "label"}, ["Zones"] = {"PowerKick", "Walls"}, ["Walls"] = {}, ["Claims"] = {"Claim1", "Claim10", "Claim10x10", "Claim11", "Claim11x10", "Claim12", "Claim12x10", "Claim13", "Claim13x10", "Claim14", "Claim14x10", "Claim15", "Claim15x10", "Claim16", "Claim16x10", "Claim17", "Claim17x10", "Claim1x10", "Claim2", "Claim2x10", "Claim3", "Claim3x10", "Claim4", "Claim4x10", "Claim5", "Claim5x10", "Claim6", "Claim6x10", "Claim7", "Claim7x10", "Claim8", "Claim8x10", "Claim9", "Claim9x10"}}, ["World2"] = {["Children"] = {"AFK", "Balls", "BootsShop", "Claims", "Environment", "FreeGiftChest", "GoalKeeper", "KickLanes", "SoccerGoal", "UltimateBootsStand", "Walls", "WorldPortal", "WorldPortalBig", "WorldPortalBigChains", "Zones"}, ["Balls"] = {"BlackHole", "Comet", "Earth", "Jupiter", "Mars", "Meteor", "Moon", "Neptune", "Saturn", "Sun"}, ["KickLanes"] = {"BlackHole", "Mars", "Moon", "Neptune", "Saturn", "Sun"}, ["AFK"] = {"Basic_Stage01", "Basic_Stage02", "Basic_Stage03", "Basic_Stage04", "Basic_Stage05", "Basic_Stage06", "Basic_Stage07", "Basic_Stage08", "Basic_Stage09", "Basic_Stage10", "Basic_Stage11", "Basic_Stage12", "Basic_Stage13", "Basic_Stage14", "Gold_Stage01", "Gold_Stage02", "Gold_Stage03", "Gold_Stage04", "Gold_Stage05", "Gold_Stage06", "Gold_Stage07", "Gold_Stage08", "Gold_Stage09", "Gold_Stage10", "Gold_Stage11", "Gold_Stage12", "Gold_Stage13", "Gold_Stage14"}, ["Zones"] = {}, ["Walls"] = {}, ["Claims"] = {"Claim1", "Claim10", "Claim10x10", "Claim11", "Claim11x10", "Claim12", "Claim12x10", "Claim13", "Claim13x10", "Claim14", "Claim14x10", "Claim15", "Claim15x10", "Claim1x10", "Claim2", "Claim2x10", "Claim3", "Claim3x10", "Claim4", "Claim4x10", "Claim5", "Claim5x10", "Claim6", "Claim6x10", "Claim7", "Claim7x10", "Claim8", "Claim8x10", "Claim9", "Claim9x10"}}, ["World3"] = {["Children"] = {"AFK", "Balls", "BootsShop", "Claims", "Environment", "FreeGiftChest", "GoalKeeper", "KickLanes", "SoccerGoal", "UltimateBootsStand", "Walls", "WorldPortal", "WorldPortalBig", "WorldPortalBigChains", "Zones"}, ["Balls"] = {"Coconut", "Fishbowl", "GiantPearl", "Pineapple", "PirateTreasure", "Pufferfish", "Seashell", "Starfish", "Tsunami", "Watermelon"}, ["KickLanes"] = {"DeepSea", "Lifeguard", "Sandy", "Sunset", "Tiki", "Whirlpool"}, ["AFK"] = {"Basic_Stage01", "Basic_Stage02", "Basic_Stage03", "Basic_Stage04", "Basic_Stage05", "Basic_Stage06", "Basic_Stage07", "Basic_Stage08", "Basic_Stage09", "Basic_Stage10", "Basic_Stage11", "Basic_Stage12", "Basic_Stage13", "Basic_Stage14", "Gold_Stage01", "Gold_Stage02", "Gold_Stage03", "Gold_Stage04", "Gold_Stage05", "Gold_Stage06", "Gold_Stage07", "Gold_Stage08", "Gold_Stage09", "Gold_Stage10", "Gold_Stage11", "Gold_Stage12", "Gold_Stage13", "Gold_Stage14"}, ["Zones"] = {}, ["Walls"] = {}, ["Claims"] = {"Claim1", "Claim10", "Claim10x10", "Claim11", "Claim11x10", "Claim12", "Claim12x10", "Claim13", "Claim13x10", "Claim14", "Claim14x10", "Claim15", "Claim15x10", "Claim1x10", "Claim2", "Claim2x10", "Claim3", "Claim3x10", "Claim4", "Claim4x10", "Claim5", "Claim5x10", "Claim6", "Claim6x10", "Claim7", "Claim7x10", "Claim8", "Claim8x10", "Claim9", "Claim9x10"}}, ["World4"] = {["Children"] = {"AFK", "Balls", "BootsShop", "Claims", "Environment", "FreeGiftChest", "GoalKeeper", "KickLanes", "SoccerGoal", "UltimateBootsStand", "Walls", "WorldPortal", "WorldPortalBig", "WorldPortalBigChains", "Zones"}, ["Balls"] = {"Aurora", "Blizzard", "Gift", "HotCocoa", "IceCrystal", "Penguin", "SnowGlobe", "Snowball", "Snowman", "Yeti"}, ["KickLanes"] = {"Aurora", "FrostCrystal", "Gingerbread", "IceRink", "NorthPole", "Snowy"}, ["AFK"] = {"Basic_Stage01", "Basic_Stage02", "Basic_Stage03", "Basic_Stage04", "Basic_Stage05", "Basic_Stage06", "Basic_Stage07", "Basic_Stage08", "Basic_Stage09", "Basic_Stage10", "Basic_Stage11", "Basic_Stage12", "Basic_Stage13", "Basic_Stage14", "Gold_Stage01", "Gold_Stage02", "Gold_Stage03", "Gold_Stage04", "Gold_Stage05", "Gold_Stage06", "Gold_Stage07", "Gold_Stage08", "Gold_Stage09", "Gold_Stage10", "Gold_Stage11", "Gold_Stage12", "Gold_Stage13", "Gold_Stage14"}, ["Zones"] = {}, ["Walls"] = {}, ["Claims"] = {"Claim1", "Claim10", "Claim10x10", "Claim11", "Claim11x10", "Claim12", "Claim12x10", "Claim13", "Claim13x10", "Claim14", "Claim14x10", "Claim15", "Claim15x10", "Claim1x10", "Claim2", "Claim2x10", "Claim3", "Claim3x10", "Claim4", "Claim4x10", "Claim5", "Claim5x10", "Claim6", "Claim6x10", "Claim7", "Claim7x10", "Claim8", "Claim8x10", "Claim9", "Claim9x10"}}, ["World5"] = {["Children"] = {"AFK", "Balls", "BootsShop", "Claims", "Environment", "FreeGiftChest", "GoalKeeper", "KickLanes", "SoccerGoal", "UltimateBootsStand", "Walls", "WorldPortal", "WorldPortalBig", "WorldPortalBigChains", "Zones"}, ["Balls"] = {"Amber", "DinoEgg", "Fossil", "JungleBall", "KingRex", "Pterodactyl", "Raptor", "Spinosaurus", "Stegosaurus", "Triceratops"}, ["KickLanes"] = {"Amber", "DinoNest", "FossilDig", "Jungle", "TRex", "Volcano"}, ["AFK"] = {"Basic_Stage01", "Basic_Stage02", "Basic_Stage03", "Basic_Stage04", "Basic_Stage05", "Basic_Stage06", "Basic_Stage07", "Basic_Stage08", "Basic_Stage09", "Basic_Stage10", "Basic_Stage11", "Basic_Stage12", "Basic_Stage13", "Basic_Stage14", "Gold_Stage01", "Gold_Stage02", "Gold_Stage03", "Gold_Stage04", "Gold_Stage05", "Gold_Stage06", "Gold_Stage07", "Gold_Stage08", "Gold_Stage09", "Gold_Stage10", "Gold_Stage11", "Gold_Stage12", "Gold_Stage13", "Gold_Stage14"}, ["Zones"] = {}, ["Walls"] = {}, ["Claims"] = {"Claim1", "Claim10", "Claim10x10", "Claim11", "Claim11x10", "Claim12", "Claim12x10", "Claim13", "Claim13x10", "Claim14", "Claim14x10", "Claim15", "Claim15x10", "Claim1x10", "Claim2", "Claim2x10", "Claim3", "Claim3x10", "Claim4", "Claim4x10", "Claim5", "Claim5x10", "Claim6", "Claim6x10", "Claim7", "Claim7x10", "Claim8", "Claim8x10", "Claim9", "Claim9x10"}}, ["World6"] = {["Children"] = {"AFK", "Balls", "BootsShop", "Claims", "Environment", "FreeGiftChest", "GoalKeeper", "KickLanes", "SoccerGoal", "UltimateBootsStand", "Walls", "WorldPortal", "WorldPortalBig", "WorldPortalBigChains", "Zones"}, ["Balls"] = {"Cannonball", "DragonEgg", "DragonEye", "KnightHelmet", "MagicOrb", "Potion", "RoyalCrown", "Ruby", "Unicorn", "WizardHat"}, ["KickLanes"] = {"DragonLair", "Drawbridge", "FairyGarden", "JoustingList", "RoyalCarpet", "WizardTower"}, ["AFK"] = {"Basic_Stage01", "Basic_Stage02", "Basic_Stage03", "Basic_Stage04", "Basic_Stage05", "Basic_Stage06", "Basic_Stage07", "Basic_Stage08", "Basic_Stage09", "Basic_Stage10", "Basic_Stage11", "Basic_Stage12", "Basic_Stage13", "Basic_Stage14", "Gold_Stage01", "Gold_Stage02", "Gold_Stage03", "Gold_Stage04", "Gold_Stage05", "Gold_Stage06", "Gold_Stage07", "Gold_Stage08", "Gold_Stage09", "Gold_Stage10", "Gold_Stage11", "Gold_Stage12", "Gold_Stage13", "Gold_Stage14"}, ["Zones"] = {}, ["Walls"] = {}, ["Claims"] = {"Claim1", "Claim10", "Claim10x10", "Claim11", "Claim11x10", "Claim12", "Claim12x10", "Claim13", "Claim13x10", "Claim14", "Claim14x10", "Claim15", "Claim15x10", "Claim1x10", "Claim2", "Claim2x10", "Claim3", "Claim3x10", "Claim4", "Claim4x10", "Claim5", "Claim5x10", "Claim6", "Claim6x10", "Claim7", "Claim7x10", "Claim8", "Claim8x10", "Claim9", "Claim9x10"}}}, ["ClientWalls"] = {["World1"] = {"Amethyst", "Brick", "Bronze", "Crystal", "Diamond", "Emerald", "Gold", "Iron", "Obsidian", "Prismatic", "Ruby", "Sapphire", "Steel", "Stone", "Titanium", "Wood"}}}
	GameData.RarityOrder = {"Common", "Rare", "Epic", "Legendary", "Mythic", "Legend", "GOAT"}
	GameData.TeleportTargets = {["World 1 Spawn"] = {"Worlds", "World1", "Environment", "SpawnLocation"}, ["World 1 Boots Shop"] = {"Worlds", "World1", "BootsShop"}, ["World 1 Free Gift Chest"] = {"Worlds", "World1", "FreeGiftChest"}, ["World 1 Portal"] = {"Worlds", "World1", "WorldPortal"}, ["World 1 Ultimate Boots Stand"] = {"Worlds", "World1", "UltimateBootsStand"}, ["World 1 Pad AmericanFootball"] = {"Worlds", "World1", "Balls", "AmericanFootball", "Button"}, ["World 1 Pad Basketball"] = {"Worlds", "World1", "Balls", "Basketball", "Button"}, ["World 1 Pad BeachBall"] = {"Worlds", "World1", "Balls", "BeachBall", "Button"}, ["World 1 Pad BowlingBall"] = {"Worlds", "World1", "Balls", "BowlingBall", "Button"}, ["World 1 Pad Classic"] = {"Worlds", "World1", "Balls", "Classic", "Button"}, ["World 1 Pad CrystalBall"] = {"Worlds", "World1", "Balls", "CrystalBall", "Button"}, ["World 1 Pad Golden"] = {"Worlds", "World1", "Balls", "Golden", "Button"}, ["World 1 Pad LavaBall"] = {"Worlds", "World1", "Balls", "LavaBall", "Button"}, ["World 1 Pad ShadowBall"] = {"Worlds", "World1", "Balls", "ShadowBall", "Button"}, ["World 1 Pad SlimeBall"] = {"Worlds", "World1", "Balls", "SlimeBall", "Button"}, ["World 2 Boots Shop"] = {"Worlds", "World2", "BootsShop"}, ["World 2 Free Gift Chest"] = {"Worlds", "World2", "FreeGiftChest"}, ["World 2 Portal"] = {"Worlds", "World2", "WorldPortal"}, ["World 2 Ultimate Boots Stand"] = {"Worlds", "World2", "UltimateBootsStand"}, ["World 3 Boots Shop"] = {"Worlds", "World3", "BootsShop"}, ["World 3 Free Gift Chest"] = {"Worlds", "World3", "FreeGiftChest"}, ["World 3 Portal"] = {"Worlds", "World3", "WorldPortal"}, ["World 3 Ultimate Boots Stand"] = {"Worlds", "World3", "UltimateBootsStand"}, ["World 4 Boots Shop"] = {"Worlds", "World4", "BootsShop"}, ["World 4 Free Gift Chest"] = {"Worlds", "World4", "FreeGiftChest"}, ["World 4 Portal"] = {"Worlds", "World4", "WorldPortal"}, ["World 4 Ultimate Boots Stand"] = {"Worlds", "World4", "UltimateBootsStand"}, ["World 5 Boots Shop"] = {"Worlds", "World5", "BootsShop"}, ["World 5 Free Gift Chest"] = {"Worlds", "World5", "FreeGiftChest"}, ["World 5 Portal"] = {"Worlds", "World5", "WorldPortal"}, ["World 5 Ultimate Boots Stand"] = {"Worlds", "World5", "UltimateBootsStand"}, ["World 6 Boots Shop"] = {"Worlds", "World6", "BootsShop"}, ["World 6 Free Gift Chest"] = {"Worlds", "World6", "FreeGiftChest"}, ["World 6 Portal"] = {"Worlds", "World6", "WorldPortal"}, ["World 6 Ultimate Boots Stand"] = {"Worlds", "World6", "UltimateBootsStand"}}

	GameData.DailyRewards.State = function(claims, lastDay, serverTime)
		local rewardCount = #GameData.DailyRewards.Rewards
		local dayIndex = serverTime / GameData.DailyRewards.DaySeconds
		local ready = lastDay < math.floor(dayIndex)
		local modulo = claims % rewardCount
		local claimed = modulo
		if modulo == 0 and claims > 0 and not ready then
			claimed = rewardCount
		end
		return {
			Day = claims % rewardCount + 1,
			Claimed = claimed,
			Ready = ready,
			NextAt = (lastDay + 1) * GameData.DailyRewards.DaySeconds,
		}
	end

	GameData.DailyRewards.RoundReward = function(amount)
		local value = math.floor(tonumber(amount) or 0)
		if value < 10 then
			return value
		end
		local scale = 1
		while value / scale >= 1000 do
			scale = scale * 1000
		end
		local step = (value / scale >= 10 and 5 or 0.5) * scale
		step = math.max(1, step)
		return math.ceil(value / step) * step
	end

	GameData.DailyRewards.WinsAmount = function(baseWins, claims, minimum)
		return GameData.DailyRewards.RoundReward(math.max(minimum or 1, math.floor(baseWins * claims)))
	end

	GameData.DailyRewards.PowerAmount = function(multiplier, seconds, powerPerSecond, rewardInterval, minimum)
		local perReward = math.round(powerPerSecond * rewardInterval * multiplier)
		return math.max(minimum or 1000, perReward * math.floor(seconds / rewardInterval))
	end

	GameData.PlaytimeRewards.IsClaimed = function(mask, index)
		return math.floor(mask / (2 ^ (index - 1))) % 2 == 1
	end

	GameData.PlaytimeRewards.CanSkip = function(reward)
		return reward ~= nil and reward.Kind ~= "CoachRoll" and reward.Kind ~= "ExclusiveCoach"
	end

	GameData.PlaytimeRewards.WinsAmount = function(baseWins, claims, minimum)
		return math.max(minimum or 1, math.floor(baseWins * claims))
	end

	GameData.CoachConfig.NormalizeSlotTier = function(tier)
		if type(tier) ~= "number" or tier ~= tier or math.abs(tier) == math.huge then
			return 0
		end
		return math.clamp(math.floor(tier), 0, GameData.CoachConfig.MaxSlotTier)
	end

	GameData.CoachConfig.GetEquipLimit = function(tier)
		return GameData.CoachConfig.BaseEquipped + GameData.CoachConfig.NormalizeSlotTier(tier) * 3
	end

	GameData.Items.Get = function(category, name)
		local group = GameData.Items[category]
		if type(group) ~= "table" then
			return nil
		end
		return group[name]
	end

	GameData.WorldLock.Requirements = function(portalModel)
		return tonumber(portalModel:GetAttribute("RequiredWins")) or 0, tonumber(portalModel:GetAttribute("RequiredPower")) or 0
	end

	GameData.WorldLock.MaxHealth = function(portalModel)
		return math.max(0, tonumber(portalModel:GetAttribute("MaxHealth")) or 0)
	end

	GameData.ProgressPriority = {"Daily", "UpdateLog", "Playtime", "AutoWin", "KickUp", "Boots", "Footballs", "Coaches", "Rebirth"}

	GameData.Inferred = {
		PadArrivalHold = 0.6,
		FootballTargetPolicy = "NextOrderInSelectedWorld",
		AutoRebirthRequiresCanRebirthAttribute = true,
	}

	local RemoteSchema = {
		TutorialAction = {
			path = "ReplicatedStorage.Remotes.TutorialAction", kind = "RemoteEvent", minInterval = 0.5, status = "partially verified",
			params = {{name = "action", type = "string", values = {"IntroDone", "RebirthHintShown", "Ready"}}},
			actions = {IntroDone = {}, RebirthHintShown = {}, Ready = {}},
		},
		RunState = {
			path = "ReplicatedStorage.Remotes.RunState", kind = "RemoteEvent", minInterval = 0.1, status = "partially verified",
			params = {{name = "action", type = "string", values = {"PreparePower", "UsePowerKick", "PowerFinished", "PowerVisualFinished", "NormalKick", "AutoKickFinished", "CancelPower", "RequestWalls", "RequestState", "PromptSkipLevel"}}},
			actions = {PreparePower = {}, UsePowerKick = {"number"}, PowerFinished = {"number"}, PowerVisualFinished = {"number"}, NormalKick = {"table"}, AutoKickFinished = {"table"}, CancelPower = {}, RequestWalls = {}, RequestState = {}, PromptSkipLevel = {}},
		},
		EquipmentAction = {
			path = "ReplicatedStorage.Remotes.EquipmentAction", kind = "RemoteEvent", minInterval = 0.5, status = "verified",
			params = {{name = "action", type = "string", values = {"ActivatePad", "Purchase", "Equip", "EquipBest", "Unequip", "Delete", "AddSlot", "RequestState"}}},
			actions = {ActivatePad = {"string", "string", "Instance"}, Purchase = {"string", "string"}, Equip = {"string", "string"}, EquipBest = {"string"}, Unequip = {"string", "string", "number"}, Delete = {"string", "string", "string"}, AddSlot = {"string"}, RequestState = {"string"}},
		},
		AnalyticsEvent = {
			path = "ReplicatedStorage.Remotes.AnalyticsEvent", kind = "RemoteEvent", minInterval = 0.1, status = "unverified",
			params = {{name = "category", type = "string", values = {"Menu"}}, {name = "menuName", type = "string"}},
			actions = {},
		},
		DailyRewardAction = {
			path = "ReplicatedStorage.Remotes.DailyRewardAction", kind = "RemoteEvent", minInterval = 1, status = "verified",
			params = {{name = "action", type = "string", values = {"Shown", "Claim"}}},
			actions = {Shown = {}, Claim = {"number", "number"}},
		},
		KickUp = {
			path = "ReplicatedStorage.Remotes.KickUp", kind = "RemoteEvent", minInterval = GameData.Training.KickUpInterval, status = "partially verified",
			params = {{name = "screenPosition", type = "Vector2"}},
			actions = {},
		},
		UpdateLogAction = {
			path = "ReplicatedStorage.Remotes.UpdateLogAction", kind = "RemoteEvent", minInterval = 1, status = "verified",
			params = {{name = "action", type = "string", values = {"Claim"}}},
			actions = {Claim = {}},
		},
		PlaytimeRewardAction = {
			path = "ReplicatedStorage.Remotes.PlaytimeRewardAction", kind = "RemoteEvent", minInterval = 0.5, status = "verified",
			params = {{name = "action", type = "string", values = {"Claim"}}},
			actions = {Claim = {"number", "number"}},
		},
		RebirthAction = {
			path = "ReplicatedStorage.Remotes.RebirthAction", kind = "RemoteEvent", minInterval = 2, status = "verified",
			params = {},
			actions = {},
		},
		UpdateSetting = {
			path = "ReplicatedStorage.Remotes.UpdateSetting", kind = "RemoteEvent", minInterval = 0.5, status = "partially verified",
			params = {{name = "setting", type = "string", values = {"AutoWin", "CoachVisibility", "FastRoll"}}, {name = "value", type = "boolean"}},
			actions = {},
		},
		AFKAction = {
			path = "ReplicatedStorage.Remotes.AFKAction", kind = "RemoteEvent", minInterval = 0.5, status = "partially verified",
			params = {{name = "action", type = "string", values = {"Idle", "Active", "LeaveLane", "ClaimBonus", "ClaimCommunity"}}},
			actions = {Idle = {"number"}, Active = {}, LeaveLane = {}},
		},
		FreeGiftAction = {
			path = "ReplicatedStorage.Remotes.FreeGiftAction", kind = "RemoteEvent", minInterval = 1, status = "partially verified",
			params = {{name = "action", type = "string", values = {"Claim"}}},
			actions = {Claim = {}},
		},
		BossAction = {
			path = "ReplicatedStorage.Remotes.BossAction", kind = "RemoteEvent", minInterval = 1, status = "unverified",
			params = {{name = "action", type = "string", values = {"Join", "GiveUp", "PromptDeathProduct"}}},
			actions = {},
		},
		CoachVendingAction = {
			path = "ReplicatedStorage.Remotes.CoachVendingAction", kind = "RemoteEvent", minInterval = 1, status = "unverified",
			params = {{name = "action", type = "string", values = {"RequestState"}}},
			actions = {},
		},
		OfflineReward = {
			path = "ReplicatedStorage.Remotes.OfflineReward", kind = "RemoteEvent", minInterval = 1, status = "unverified",
			params = {{name = "action", type = "string", values = {"Claim", "ShowAd"}}},
			actions = {},
		},
		WorldAction = {
			path = "ReplicatedStorage.Remotes.WorldAction", kind = "RemoteEvent", minInterval = 1, status = "unverified",
			params = {{name = "action", type = "string", values = {"Select", "PortalReached"}}},
			actions = {},
		},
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

	local function notifyOnce(key, title, content, cooldown)
		local now = os.clock()
		if notifyStamp[key] and now - notifyStamp[key] < (cooldown or 6) then
			return
		end
		notifyStamp[key] = now
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = 3})
		end)
	end

	local function track(connection)
		connections[#connections + 1] = connection
		return connection
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while not unloaded and generation[name] == myGeneration do
				pcall(fn)
				local waitTime = 0.1
				local okInterval, value = pcall(intervalFn)
				if okInterval and type(value) == "number" then
					waitTime = value
				end
				task.wait(math.max(waitTime, 0.05) + math.random() * 0.05)
			end
		end)
	end

	local function floorInterval(remoteName, getter)
		return function()
			local schema = RemoteSchema[remoteName]
			local floorValue = schema and schema.minInterval or 0.1
			return math.max(getter(), floorValue)
		end
	end

	local function schemaAllows(remoteName, ...)
		local schema = RemoteSchema[remoteName]
		if not schema or schema.status == "unverified" then
			return false
		end
		local first = select(1, ...)
		local expected = schema.params[1]
		if expected and expected.values and type(first) == "string" then
			if not table.find(expected.values, first) then
				return false
			end
			local signature = schema.actions[first]
			if signature then
				local count = select("#", ...) - 1
				if count < #signature then
					return false
				end
				for index, typeName in ipairs(signature) do
					local value = select(index + 1, ...)
					if typeof(value) ~= typeName then
						return false
					end
				end
			end
		end
		return true
	end

	local function send(remoteName, ...)
		local remote = remotes[remoteName]
		if not remote then
			notifyOnce("missing_" .. remoteName, "Missing Remote", remoteName .. " was not found", 10)
			return false
		end
		if not schemaAllows(remoteName, ...) then
			return false
		end
		local schema = RemoteSchema[remoteName]
		local now = os.clock()
		if lastFired[remoteName] and now - lastFired[remoteName] < schema.minInterval then
			return false
		end
		lastFired[remoteName] = now
		local ok = fire(remote, ...)
		return ok
	end

	local function once(key, window)
		local now = os.clock()
		if recentKeys[key] and now - recentKeys[key] < window then
			return false
		end
		recentKeys[key] = now
		return true
	end

	local function spendGate()
		local now = os.clock()
		if now - lastSpend < 0.5 then
			return false
		end
		lastSpend = now
		return true
	end

	local function attribute(name)
		return localPlayer:GetAttribute(name)
	end

	local function dataReady()
		return attribute("DataLoaded") == true and attribute("TutorialActive") ~= true
	end

	local function getWins()
		local stats = localPlayer:FindFirstChild("leaderstats")
		local wins = stats and stats:FindFirstChild("Wins")
		if wins and type(wins.Value) == "number" then
			return wins.Value
		end
		return 0
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value then
			return "nan"
		end
		if value == math.floor(value) and math.abs(value) < 1e15 then
			local text = string.format("%.0f", value)
			local sign, digits = string.match(text, "^(-?)(%d+)$")
			if not digits then
				return text
			end
			local reversed = string.reverse(digits)
			reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
			digits = string.reverse(reversed)
			if string.sub(digits, 1, 1) == "," then
				digits = string.sub(digits, 2)
			end
			return sign .. digits
		end
		return tostring(value)
	end

	local function safeText(value)
		local kind = typeof(value)
		if kind == "number" then
			return formatNumber(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return kind
	end

	local function positionOf(instance)
		if typeof(instance) ~= "Instance" then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position
		end
		if instance:IsA("Model") then
			local ok, pivot = pcall(function()
				return instance:GetPivot().Position
			end)
			if ok then
				return pivot
			end
		end
		local part = instance:FindFirstChildWhichIsA("BasePart", true)
		if part then
			return part.Position
		end
		return nil
	end

	local function setMarker(position)
		if not marker or not marker.Parent then
			marker = Instance.new("Part")
			marker.Name = "DestinationMarker"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.2, 1.2, 1.2)
			marker.Color = Color3.fromRGB(80, 220, 255)
			marker.Transparency = 1
			marker.Parent = Workspace
		end
		if position then
			marker.Position = position
			marker.Transparency = 0.2
		else
			marker.Transparency = 1
		end
	end

	local function stopMovement()
		if moveHandle.tween then
			pcall(function()
				moveHandle.tween:Cancel()
				moveHandle.tween:Destroy()
			end)
			moveHandle.tween = nil
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
	end

	local function shouldStop(job)
		if unloaded or not getCharacter() then
			return true
		end
		if job then
			if job.cancelled or os.clock() > job.deadline then
				return true
			end
		end
		return false
	end

	local function horizontalDistance(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	local function moveTeleport(position)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		rootPart.CFrame = CFrame.new(position)
		rootPart.AssemblyLinearVelocity = Vector3.zero
		return true
	end

	local function moveTween(position, job)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		stopMovement()
		local distance = (rootPart.Position - position).Magnitude
		local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
		moveHandle.tween = tween
		local finished = false
		local completedConn = tween.Completed:Connect(function()
			finished = true
		end)
		tween:Play()
		local started = os.clock()
		while not finished and not shouldStop(job) and os.clock() - started < duration + 1 do
			task.wait(0.05)
		end
		completedConn:Disconnect()
		local arrived = finished and getCharacter() ~= nil
		stopMovement()
		return arrived
	end

	local function moveWalk(position, job)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid or not rootPart then
			return false
		end
		local started = os.clock()
		local timeout = state.moveTimeout
		local lastIssue = 0
		local waypoints = nil
		local waypointIndex = 1
		if state.usePathfinding then
			local path = PathfindingService:CreatePath()
			local okPath = pcall(function()
				path:ComputeAsync(rootPart.Position, position)
			end)
			if okPath and path.Status == Enum.PathStatus.Success then
				waypoints = path:GetWaypoints()
			end
		end
		while not shouldStop(job) and os.clock() - started < timeout do
			local _, currentHumanoid, currentRoot = getCharacter()
			if not currentHumanoid or not currentRoot then
				return false
			end
			if horizontalDistance(currentRoot.Position, position) <= state.arrivalDistance then
				stopMovement()
				return true
			end
			if os.clock() - lastIssue >= 1.5 then
				lastIssue = os.clock()
				local target = position
				if waypoints and waypoints[waypointIndex] then
					target = waypoints[waypointIndex].Position
					if horizontalDistance(currentRoot.Position, target) <= 3 and waypoints[waypointIndex + 1] then
						waypointIndex = waypointIndex + 1
						target = waypoints[waypointIndex].Position
					end
				end
				currentHumanoid:MoveTo(target)
			end
			task.wait(0.1)
		end
		stopMovement()
		local _, _, finalRoot = getCharacter()
		if finalRoot and horizontalDistance(finalRoot.Position, position) <= state.arrivalDistance then
			return true
		end
		return false
	end

	local function moveTo(position, options)
		options = options or {}
		local job = options.job
		local method = options.method or state.movementMethod
		if typeof(position) ~= "Vector3" or not getCharacter() then
			return false
		end
		local result = false
		if method == "Teleport" then
			result = moveTeleport(position)
		elseif method == "Tween" then
			result = moveTween(position, job)
		else
			result = moveWalk(position, job)
			if not result and not shouldStop(job) then
				result = moveTween(position, job)
			end
		end
		return result
	end

	local function removeJobsOf(owner)
		for index = #scheduler.queue, 1, -1 do
			if scheduler.queue[index].owner == owner then
				table.remove(scheduler.queue, index)
			end
		end
		if scheduler.current and scheduler.current.owner == owner then
			scheduler.current.cancelled = true
		end
	end

	local function submitJob(owner, priority, targetKey, run, timeout)
		if scheduler.current and scheduler.current.owner == owner and scheduler.current.targetKey == targetKey and not scheduler.current.cancelled then
			return false
		end
		for _, queued in ipairs(scheduler.queue) do
			if queued.owner == owner and queued.targetKey == targetKey then
				return false
			end
		end
		if owner == "ManualClick" then
			for index = #scheduler.queue, 1, -1 do
				if scheduler.queue[index].owner == "ManualClick" then
					table.remove(scheduler.queue, index)
				end
			end
			local current = scheduler.current
			if current and current.owner ~= "ManualClick" then
				current.cancelled = true
				if not current.requeued then
					table.insert(scheduler.queue, {
						owner = current.owner, priority = current.priority, targetKey = current.targetKey,
						run = current.run, timeout = current.timeout, requeued = true,
					})
				end
			end
		end
		table.insert(scheduler.queue, {owner = owner, priority = priority, targetKey = targetKey, run = run, timeout = timeout or 20})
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
		for _, job in ipairs(scheduler.queue) do
			if job.priority == best.priority and job.owner ~= scheduler.lastOwner then
				best = job
				break
			end
		end
		table.remove(scheduler.queue, table.find(scheduler.queue, best))
		return best
	end

	local function schedulerStep()
		if scheduler.busy then
			return
		end
		local job = pickJob()
		if not job then
			return
		end
		scheduler.busy = true
		local _, _, rootPart = getCharacter()
		if not scheduler.origin and rootPart then
			scheduler.origin = rootPart.CFrame
		end
		job.deadline = os.clock() + job.timeout
		job.cancelled = false
		scheduler.current = job
		scheduler.lastOwner = job.owner
		pcall(job.run, job)
		scheduler.current = nil
		stopMovement()
		if #scheduler.queue == 0 then
			if state.returnToOrigin and scheduler.origin and getCharacter() then
				moveTo(scheduler.origin.Position, {method = "Teleport"})
			end
			scheduler.origin = nil
			setMarker(nil)
		end
		scheduler.busy = false
	end

	local function clearScheduler()
		table.clear(scheduler.queue)
		if scheduler.current then
			scheduler.current.cancelled = true
		end
		setMarker(nil)
	end

	local function charController(featureName, walkSpeed)
		charRequests[featureName] = walkSpeed
	end

	local function charStep()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local wanted = nil
		for _, value in pairs(charRequests) do
			if wanted == nil or value > wanted then
				wanted = value
			end
		end
		if wanted then
			if charOriginal[humanoid] == nil then
				charOriginal[humanoid] = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= wanted then
				humanoid.WalkSpeed = wanted
			end
		elseif charOriginal[humanoid] ~= nil then
			humanoid.WalkSpeed = charOriginal[humanoid]
			charOriginal[humanoid] = nil
		end
	end

	local function restoreCharacter()
		table.clear(charRequests)
		local _, humanoid = getCharacter()
		if humanoid and charOriginal[humanoid] ~= nil then
			humanoid.WalkSpeed = charOriginal[humanoid]
		end
		table.clear(charOriginal)
	end

	local function resolveRemotes()
		local folder = nil
		pcall(function()
			folder = ReplicatedStorage:WaitForChild("Remotes", 10)
		end)
		local found = 0
		local missing = {}
		for name, schema in pairs(RemoteSchema) do
			local remote = folder and folder:FindFirstChild(name)
			if remote and (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") or remote:IsA("RemoteFunction")) then
				remotes[name] = remote
				found = found + 1
			else
				table.insert(missing, name)
			end
		end
		table.sort(missing)
		local names = {}
		for index = 1, math.min(3, #missing) do
			names[index] = missing[index]
		end
		local total = found + #missing
		local text = found .. " of " .. total .. " remotes found"
		if #missing > 0 then
			text = text .. ". Missing: " .. table.concat(names, ", ")
		end
		return text
	end

	local function readEquipmentState(action, category, owned, equipped)
		if action ~= "State" or type(owned) ~= "table" then
			return
		end
		if category == "Boots" then
			state.ownedBoots = owned
			state.equippedBoots = equipped
			state.ownershipLoaded.Boots = true
		elseif category == "Footballs" then
			state.ownedFootballs = owned
			state.equippedFootball = equipped
			state.ownershipLoaded.Footballs = true
		end
	end

	local function requestOwnership()
		send("EquipmentAction", "RequestState", "Boots")
		task.wait(0.55)
		send("EquipmentAction", "RequestState", "Footballs")
	end

	local function nextBoots()
		local best = nil
		for name, def in pairs(GameData.Items.Boots) do
			if type(def) == "table" and def.Cost and def.Cost > 0 and not def.RobuxOnly and not def.BossDrop and not state.ownedBoots[name] then
				if not best or def.Order < best.def.Order then
					best = {name = name, def = def}
				end
			end
		end
		return best
	end

	local function bestOwnedBoots()
		local best = nil
		for name, owned in pairs(state.ownedBoots) do
			local def = GameData.Items.Boots[name]
			if owned == true and def and (not best or def.PowerMultiplier > best.def.PowerMultiplier) then
				best = {name = name, def = def}
			end
		end
		return best
	end

	local function selectedWorldNumber()
		if state.footballWorld ~= "Auto" then
			return tonumber(state.footballWorld) or 1
		end
		return tonumber(attribute("SelectedWorld")) or 1
	end

	local function bestOwnedFootballOrder(world)
		local best = 0
		for name, owned in pairs(state.ownedFootballs) do
			local def = GameData.Items.Footballs[name]
			if owned == true and def and def.World == world and (def.Order or 0) > best then
				best = def.Order or 0
			end
		end
		return best
	end

	local function nextFootball()
		local world = selectedWorldNumber()
		if world > (tonumber(attribute("HighestWorld")) or 1) then
			return nil
		end
		local owned = bestOwnedFootballOrder(world)
		local best = nil
		for name, def in pairs(GameData.Items.Footballs) do
			if type(def) == "table" and def.World == world and def.Cost and not def.RobuxOnly and not state.ownedFootballs[name] and (def.Order or 0) > owned then
				if not best or def.Order < best.def.Order or (def.Order == best.def.Order and def.Cost < best.def.Cost) then
					best = {name = name, def = def, world = world}
				end
			end
		end
		return best
	end

	local function findPad(world, name)
		return resolve(Workspace, "Worlds", "World" .. world, "Balls", name, "Button")
	end

	local actions = {}

	function actions.AutoWin(enabled)
		if not dataReady() or attribute("AutoWinUnlocked") ~= true then
			return false
		end
		if attribute("AutoWinEnabled") == enabled then
			return true
		end
		return send("UpdateSetting", "AutoWin", enabled)
	end

	function actions.KickUp()
		if not dataReady() then
			return
		end
		if attribute("InAFKTraining") == true or attribute("InBossFight") == true then
			return
		end
		if attribute("InPowerKickZone") == true or attribute("InWallZone") == true then
			return
		end
		local position = UserInputService:GetMouseLocation()
		send("KickUp", Vector2.new(position.X, position.Y))
	end

	function actions.Daily()
		if not dataReady() then
			return
		end
		local claims = attribute("DailyClaims")
		local lastDay = attribute("DailyLastClaimDay")
		if type(claims) ~= "number" or type(lastDay) ~= "number" then
			return
		end
		local info = GameData.DailyRewards.State(claims, lastDay, Workspace:GetServerTimeNow())
		if not info.Ready then
			return
		end
		if once("daily_shown", 30) then
			send("DailyRewardAction", "Shown")
			task.wait(1.05)
		end
		if once("daily_claim_" .. info.Day .. "_" .. claims, 5) then
			send("DailyRewardAction", "Claim", info.Day, claims)
		end
	end

	function actions.UpdateLog()
		if not dataReady() or attribute("UpdateRewardClaimed") == true then
			return
		end
		if once("updatelog_claim", 8) then
			send("UpdateLogAction", "Claim")
		end
	end

	function actions.Playtime()
		if not dataReady() then
			return
		end
		local today = math.floor(Workspace:GetServerTimeNow() / GameData.PlaytimeRewards.DaySeconds)
		if attribute("PlaytimeRewardDay") ~= today then
			return
		end
		local seconds = attribute("PlaytimeRewardSeconds") or 0
		local mask = attribute("PlaytimeRewardClaimed") or 0
		for index, reward in ipairs(GameData.PlaytimeRewards.Rewards) do
			if reward.At <= seconds and not GameData.PlaytimeRewards.IsClaimed(mask, index) then
				if once("playtime_" .. index .. "_" .. today, 4) then
					send("PlaytimeRewardAction", "Claim", index, today)
				end
				return
			end
		end
	end

	function actions.FreeGift()
		if not dataReady() or attribute("FreeGiftClaimed") == true then
			return false
		end
		if once("freegift_claim", 8) then
			return send("FreeGiftAction", "Claim")
		end
		return false
	end

	function actions.Boots()
		if not dataReady() or not state.ownershipLoaded.Boots then
			return
		end
		local target = nextBoots()
		if target and getWins() >= target.def.Cost and spendGate() then
			send("EquipmentAction", "Purchase", "Boots", target.name)
			task.wait(0.6)
			send("EquipmentAction", "RequestState", "Boots")
		end
	end

	function actions.EquipBoots()
		if not dataReady() or not state.ownershipLoaded.Boots then
			return
		end
		local best = bestOwnedBoots()
		if best and state.equippedBoots ~= best.name and once("equip_boots_" .. best.name, 4) then
			send("EquipmentAction", "Equip", "Boots", best.name)
			task.wait(0.6)
			send("EquipmentAction", "RequestState", "Boots")
		end
	end

	function actions.Footballs()
		if not dataReady() or not state.ownershipLoaded.Footballs then
			return
		end
		local target = nextFootball()
		if not target or getWins() < target.def.Cost then
			return
		end
		local pad = findPad(target.world, target.name)
		if not pad then
			return
		end
		local targetKey = "Footballs_" .. target.name
		submitJob("Footballs", 10, targetKey, function(job)
			local position = positionOf(pad)
			if not position then
				return
			end
			if not moveTo(position + Vector3.new(0, 3, 0), {job = job}) then
				return
			end
			local held = 0
			while held < GameData.Inferred.PadArrivalHold and not shouldStop(job) do
				task.wait(0.1)
				held = held + 0.1
			end
			if shouldStop(job) or not spendGate() then
				return
			end
			send("EquipmentAction", "ActivatePad", "Footballs", target.name, pad)
			task.wait(0.7)
			send("EquipmentAction", "RequestState", "Footballs")
		end, 15)
	end

	function actions.Coaches()
		if not dataReady() then
			return
		end
		local inventory = attribute("CoachInventoryCount") or 0
		if inventory <= 0 then
			return
		end
		if once("equipbest_coaches", 20) then
			send("EquipmentAction", "EquipBest", "Coaches")
		end
	end

	function actions.Rebirth()
		if not dataReady() or attribute("CanRebirth") ~= true then
			return
		end
		if spendGate() then
			send("RebirthAction")
		end
	end

	local function nextGoalText()
		local lines = {}
		local wins = getWins()
		local boots = nextBoots()
		if boots then
			local remaining = math.max(0, boots.def.Cost - wins)
			table.insert(lines, "Boots: " .. boots.def.DisplayName .. " costs " .. formatNumber(boots.def.Cost) .. " Wins, current " .. formatNumber(wins) .. ", remaining " .. formatNumber(remaining))
		else
			table.insert(lines, "Boots: no purchasable boots left")
		end
		local football = nextFootball()
		if football then
			local remaining = math.max(0, football.def.Cost - wins)
			table.insert(lines, "Football: " .. football.def.DisplayName .. " costs " .. formatNumber(football.def.Cost) .. " Wins, current " .. formatNumber(wins) .. ", remaining " .. formatNumber(remaining))
		else
			table.insert(lines, "Football: no purchasable football in the selected world")
		end
		local level = attribute("Level")
		local maxLevel = attribute("MaxLevel")
		if attribute("CanRebirth") == true then
			table.insert(lines, "Rebirth: requirement met")
		elseif type(level) == "number" and type(maxLevel) == "number" then
			table.insert(lines, "Rebirth: level " .. formatNumber(level) .. " of " .. formatNumber(maxLevel) .. ", remaining " .. formatNumber(math.max(0, maxLevel - level)))
		else
			table.insert(lines, "Rebirth: No data")
		end
		local highest = tonumber(attribute("HighestWorld")) or 1
		local nextWorld = highest + 1
		local lockModel = resolve(Workspace, "Worlds", "World" .. highest, GameData.WorldLock.ModelName)
		if lockModel then
			local requiredWins, requiredPower = GameData.WorldLock.Requirements(lockModel)
			local power = tonumber(attribute("KickPower")) or 0
			table.insert(lines, "World " .. nextWorld .. ": needs " .. formatNumber(requiredWins) .. " Wins (remaining " .. formatNumber(math.max(0, requiredWins - wins)) .. ") and " .. formatNumber(requiredPower) .. " Power (remaining " .. formatNumber(math.max(0, requiredPower - power)) .. ")")
		else
			table.insert(lines, "World " .. nextWorld .. ": No data")
		end
		return table.concat(lines, "\n")
	end

	local function sortedLines(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			lines[#lines + 1] = entry.name .. ": " .. entry.value
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local leaderController = nil
	local attributeController = nil
	local goalController = nil
	local goalTick = 0

	local function rebuildStatistics()
		if leaderController then
			local entries = {}
			local folder = localPlayer:FindFirstChild("leaderstats")
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					local value = nil
					pcall(function()
						value = child.Value
					end)
					entries[#entries + 1] = {name = child.Name, value = safeText(value)}
				end
			end
			pcall(function()
				leaderController:SetContent(sortedLines(entries))
			end)
		end
		if attributeController then
			local entries = {}
			for key, value in pairs(localPlayer:GetAttributes()) do
				entries[#entries + 1] = {name = key, value = safeText(value)}
			end
			pcall(function()
				attributeController:SetContent(sortedLines(entries))
			end)
		end
	end

	local function bindStatistics()
		for _, connection in ipairs(statsConns) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(statsConns)
		statsFolder = localPlayer:FindFirstChild("leaderstats")
		local function markDirty()
			state.statsDirty = true
		end
		if statsFolder then
			local function watch(stat)
				pcall(function()
					statsConns[#statsConns + 1] = stat.Changed:Connect(markDirty)
				end)
			end
			for _, stat in ipairs(statsFolder:GetChildren()) do
				watch(stat)
			end
			statsConns[#statsConns + 1] = statsFolder.ChildAdded:Connect(function(stat)
				watch(stat)
				markDirty()
			end)
			statsConns[#statsConns + 1] = statsFolder.ChildRemoved:Connect(markDirty)
		end
		markDirty()
	end

	local function statisticsStep()
		if statsFolder ~= localPlayer:FindFirstChild("leaderstats") then
			bindStatistics()
		end
		if state.statsDirty then
			state.statsDirty = false
			rebuildStatistics()
		end
		if goalController and os.clock() - goalTick >= 1 then
			goalTick = os.clock()
			pcall(function()
				goalController:SetContent(nextGoalText())
			end)
		end
	end

	local function registerToggle(object)
		toggleObjects[#toggleObjects + 1] = object
		return object
	end

	local function notifyOnlyCallback(label)
		return function(value)
			if value then
				notifyOnce("unverified_" .. label, "Unverified", "Unverified: needs more data", 8)
			end
		end
	end

	local function actionDelay()
		return state.actionDelay
	end

	local function tickOf(actionName, enabledFlag)
		return function()
			if enabledFlag then
				actions[actionName]()
			end
		end
	end

	local masterActive = false
	local includeRebirth = false

	local function masterStep()
		for _, step in ipairs(GameData.ProgressPriority) do
			if unloaded or not masterActive then
				return
			end
			if step == "AutoWin" then
				actions.AutoWin(true)
			elseif step == "Rebirth" then
				if includeRebirth then
					actions.Rebirth()
				end
			else
				actions[step]()
			end
		end
	end

	local function clickToWorld(input)
		local camera = Workspace.CurrentCamera
		if not camera then
			return nil
		end
		local ray = nil
		if input.UserInputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local location = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(location.X, location.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local character = localPlayer.Character
		params.FilterDescendantsInstances = character and {character} or {}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result then
			return nil
		end
		local _, humanoid, rootPart = getCharacter()
		if not humanoid or not rootPart then
			return nil
		end
		local lift = humanoid.HipHeight + rootPart.Size.Y / 2
		return result.Position + Vector3.new(0, lift, 0)
	end

	local function onClick(input, gameProcessed)
		if gameProcessed or not state.clickDestination then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local position = clickToWorld(input)
		if not position or math.abs(position.X) > 20000 or math.abs(position.Z) > 20000 or position.Y < -500 then
			notifyOnce("no_destination", "Movement", "No valid destination", 4)
			return
		end
		if state.showMarker then
			setMarker(position)
		end
		submitJob("ManualClick", 100, "ManualClick", function(job)
			moveTo(position, {job = job})
			setMarker(nil)
		end, state.moveTimeout + 5)
	end

	local function startupHealthCheck()
		notifyOnce("health_check", "Remote Check", resolveRemotes(), 1)
	end

	local function buildTargetList()
		local names = {}
		for name in pairs(GameData.TeleportTargets) do
			names[#names + 1] = name
		end
		table.sort(names)
		return names
	end

	local function currentTargetPosition()
		local path = GameData.TeleportTargets[state.teleportTarget]
		if not path then
			return nil
		end
		return positionOf(resolve(Workspace, table.unpack(path)))
	end

	startupHealthCheck()
	track(localPlayer.AttributeChanged:Connect(function()
		state.statsDirty = true
	end))
	track(localPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			state.statsDirty = true
		end
	end))
	if remotes.EquipmentAction then
		track(remotes.EquipmentAction.OnClientEvent:Connect(function(action, category, owned, equipped)
			pcall(readEquipmentState, action, category, owned, equipped)
		end))
	end
	inputConn = track(UserInputService.InputBegan:Connect(onClick))
	pcall(function()
		idleConn = track(localPlayer.Idled:Connect(function()
			if not toggleObjects.antiAfk then
				return
			end
			local virtualUser = nil
			pcall(function()
				virtualUser = game:GetService("VirtualUser")
			end)
			if virtualUser then
				pcall(function()
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end
		end))
	end)

	local statisticsTab = Window:CreateTab("Statistics", 4483362458)
	statisticsTab:CreateSection({Name = "Live Data", Description = "Read only live values from leaderstats and player attributes."})
	local _, _, _, leaderCtl = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	local _, _, _, attributeCtl = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
	leaderController = leaderCtl
	attributeController = attributeCtl
	bindStatistics()
	setLoop("StatisticsRefresh", true, function()
		return 0.7
	end, statisticsStep)

	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	farmTab:CreateSection({Name = "Training", Description = "Power and wins automation using verified remotes."})
	registerToggle(farmTab:CreateToggle({
		Name = "Auto Win",
		Description = "Turns on the game's own AutoWin setting through UpdateSetting. Needs AutoWinUnlocked.",
		Flag = PREFIX .. "AutoWin",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoWin", value, floorInterval("UpdateSetting", function()
				return 3
			end), function()
				actions.AutoWin(true)
			end)
			if not value then
				task.spawn(function()
					actions.AutoWin(false)
				end)
			end
		end,
	}))
	registerToggle(farmTab:CreateToggle({
		Name = "Auto Kick Up",
		Description = "Sends training taps through the KickUp remote while training is allowed.",
		Flag = PREFIX .. "KickUp",
		CurrentValue = false,
		Callback = function(value)
			setLoop("KickUp", value, floorInterval("KickUp", function()
				return state.kickUpDelay
			end), actions.KickUp)
		end,
	}))
	farmTab:CreateSlider({
		Name = "Kick Up Delay",
		Description = "Seconds between training taps. The game minimum is 0.25.",
		Range = {0.25, 2},
		Increment = 0.05,
		CurrentValue = 0.25,
		Suffix = "s",
		Flag = PREFIX .. "KickUpDelay",
		Callback = function(value)
			state.kickUpDelay = value
		end,
	})
	farmTab:CreateSection({Name = "Timing", Description = "Shared delay for reward and shop loops."})
	farmTab:CreateSlider({
		Name = "Action Delay",
		Description = "Seconds between checks for rewards, shop and rebirth loops.",
		Range = {0.5, 10},
		Increment = 0.5,
		CurrentValue = 1,
		Suffix = "s",
		Flag = PREFIX .. "ActionDelay",
		Callback = function(value)
			state.actionDelay = value
		end,
	})

	local rewardsTab = Window:CreateTab("Rewards", 4483362458)
	rewardsTab:CreateSection({Name = "Automatic Claims", Description = "Claims rewards only when the game attributes say they are ready."})
	registerToggle(rewardsTab:CreateToggle({
		Name = "Auto Daily Reward",
		Description = "Claims the daily reward when DailyLastClaimDay allows it.",
		Flag = PREFIX .. "Daily",
		CurrentValue = false,
		Callback = function(value)
			setLoop("Daily", value, floorInterval("DailyRewardAction", actionDelay), actions.Daily)
		end,
	}))
	registerToggle(rewardsTab:CreateToggle({
		Name = "Auto Playtime Rewards",
		Description = "Claims each playtime reward once its time requirement is reached.",
		Flag = PREFIX .. "Playtime",
		CurrentValue = false,
		Callback = function(value)
			setLoop("Playtime", value, floorInterval("PlaytimeRewardAction", actionDelay), actions.Playtime)
		end,
	}))
	registerToggle(rewardsTab:CreateToggle({
		Name = "Auto Update Reward",
		Description = "Claims the update log reward while UpdateRewardClaimed is not true.",
		Flag = PREFIX .. "UpdateLog",
		CurrentValue = false,
		Callback = function(value)
			setLoop("UpdateLog", value, floorInterval("UpdateLogAction", actionDelay), actions.UpdateLog)
		end,
	}))
	rewardsTab:CreateSection({Name = "Manual Claims", Description = "One shot claim buttons."})
	local giftBusy = false
	rewardsTab:CreateButton({
		Name = "Claim Free Gift",
		Description = "Sends one FreeGiftAction Claim when FreeGiftClaimed is not true.",
		Interact = "Claim",
		Callback = function()
			if giftBusy then
				return
			end
			giftBusy = true
			if not actions.FreeGift() then
				notifyOnce("gift_not_ready", "Free Gift", "Not available right now", 4)
			end
			task.delay(1, function()
				giftBusy = false
			end)
		end,
	})

	local shopTab = Window:CreateTab("Shop and Equipment", 4483362458)
	shopTab:CreateSection({Name = "Boots", Description = "Boots are bought with Wins using the game's own costs."})
	registerToggle(shopTab:CreateToggle({
		Name = "Auto Buy Boots",
		Description = "Buys the next boots in order when Wins cover the cost. Skips Robux only and boss drops.",
		Flag = PREFIX .. "BuyBoots",
		CurrentValue = false,
		Callback = function(value)
			setLoop("Boots", value, floorInterval("EquipmentAction", actionDelay), actions.Boots)
		end,
	}))
	registerToggle(shopTab:CreateToggle({
		Name = "Auto Equip Best Boots",
		Description = "Equips the owned boots with the highest PowerMultiplier.",
		Flag = PREFIX .. "EquipBoots",
		CurrentValue = false,
		Callback = function(value)
			setLoop("EquipBoots", value, floorInterval("EquipmentAction", actionDelay), actions.EquipBoots)
		end,
	}))
	shopTab:CreateSection({Name = "Footballs", Description = "Footballs are bought by standing on their pad. This moves the character through the scheduler."})
	local worldOptions = {"Auto", "1", "2", "3", "4", "5", "6"}
	shopTab:CreateDropdown({
		Name = "Football World",
		Description = "World used when picking the next football. Auto follows SelectedWorld.",
		Options = worldOptions,
		CurrentOption = "Auto",
		Flag = PREFIX .. "FootballWorld",
		Callback = function(option)
			if type(option) == "string" then
				state.footballWorld = option
			end
		end,
	})
	registerToggle(shopTab:CreateToggle({
		Name = "Auto Buy Footballs",
		Description = "Walks to the next football pad of the selected world and activates it when affordable.",
		Flag = PREFIX .. "BuyFootballs",
		CurrentValue = false,
		Callback = function(value)
			if not value then
				removeJobsOf("Footballs")
			end
			setLoop("Footballs", value, floorInterval("EquipmentAction", actionDelay), actions.Footballs)
		end,
	}))
	shopTab:CreateSection({Name = "Coaches", Description = "Coach equipment through the verified EquipBest action."})
	registerToggle(shopTab:CreateToggle({
		Name = "Auto Equip Best Coaches",
		Description = "Sends EquipBest for Coaches when the inventory is not empty. Runs at most every 20 seconds.",
		Flag = PREFIX .. "EquipCoaches",
		CurrentValue = false,
		Callback = function(value)
			setLoop("Coaches", value, floorInterval("EquipmentAction", actionDelay), actions.Coaches)
		end,
	}))
	shopTab:CreateButton({
		Name = "Refresh Ownership",
		Description = "Requests the boots and football ownership state from the server.",
		Interact = "Refresh",
		Callback = function()
			task.spawn(requestOwnership)
		end,
	})

	local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
	progressTab:CreateSection({Name = "Next Goal", Description = "Computed from live state and the game's own requirements."})
	local _, _, _, goalCtl = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	goalController = goalCtl
	progressTab:CreateSection({Name = "Rebirth", Description = "Rebirth resets progress. Only runs when CanRebirth is true."})
	registerToggle(progressTab:CreateToggle({
		Name = "Auto Rebirth",
		Description = "Rebirths whenever the game reports CanRebirth. This resets progress.",
		Flag = PREFIX .. "AutoRebirth",
		CurrentValue = false,
		Callback = function(value)
			setLoop("Rebirth", value, floorInterval("RebirthAction", actionDelay), actions.Rebirth)
		end,
	}))
	progressTab:CreateButton({
		Name = "Rebirth Now",
		Description = "Sends one rebirth request after confirmation. Requires CanRebirth.",
		Interact = "Rebirth",
		Callback = function()
			if attribute("CanRebirth") ~= true then
				notifyOnce("rebirth_locked", "Rebirth", "Rebirth requirement not met", 4)
				return
			end
			Gui:ConfirmationAction({
				Title = "Rebirth",
				Message = "Rebirthing resets your progress. Continue?",
				ConfirmText = "Rebirth",
				CancelText = "Cancel",
				OnConfirm = function()
					send("RebirthAction")
				end,
			})
		end,
	})
	progressTab:CreateSection({Name = "Auto Progress", Description = "Runs the full chain: claim, train, buy, equip, rebirth."})
	progressTab:CreateToggle({
		Name = "Include Rebirth In Auto Progress",
		Description = "When on, the master toggle also rebirths when allowed. Default off.",
		Flag = PREFIX .. "IncludeRebirth",
		CurrentValue = false,
		Callback = function(value)
			includeRebirth = value and true or false
		end,
	})
	registerToggle(progressTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Follows the game order: rewards, auto win, training, boots, footballs, coaches, rebirth.",
		Flag = PREFIX .. "AutoProgress",
		CurrentValue = false,
		Callback = function(value)
			masterActive = value and true or false
			if not value then
				removeJobsOf("Footballs")
			end
			setLoop("AutoProgress", value, floorInterval("EquipmentAction", actionDelay), masterStep)
		end,
	}))

	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	teleportTab:CreateSection({Name = "Movement", Description = "All character movement goes through one engine and scheduler."})
	teleportTab:CreateDropdown({
		Name = "Movement Method",
		Description = "How the character reaches a destination.",
		Options = {"Teleport", "Tween", "Click To Move"},
		CurrentOption = "Teleport",
		Flag = PREFIX .. "MoveMethod",
		Callback = function(option)
			if type(option) == "string" then
				state.movementMethod = option
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Click Destination",
		Description = "When on, the next screen click or tap sets a destination. Off by default.",
		Flag = PREFIX .. "ClickDestination",
		CurrentValue = false,
		Callback = function(value)
			state.clickDestination = value and true or false
			if not value then
				removeJobsOf("ManualClick")
				setMarker(nil)
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Shows a marker at the clicked destination.",
		Flag = PREFIX .. "ShowMarker",
		CurrentValue = true,
		Callback = function(value)
			state.showMarker = value and true or false
			if not value then
				setMarker(nil)
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Click To Move follows PathfindingService waypoints.",
		Flag = PREFIX .. "UsePathfinding",
		CurrentValue = false,
		Callback = function(value)
			state.usePathfinding = value and true or false
		end,
	})
	teleportTab:CreateToggle({
		Name = "Return To Origin",
		Description = "After all movement jobs finish, return to where the scheduler started.",
		Flag = PREFIX .. "ReturnOrigin",
		CurrentValue = true,
		Callback = function(value)
			state.returnToOrigin = value and true or false
		end,
	})
	teleportTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Studs per second for the Tween method.",
		Range = {10, 300},
		Increment = 5,
		CurrentValue = 80,
		Suffix = " st/s",
		Flag = PREFIX .. "TweenSpeed",
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "Horizontal distance that counts as arrived.",
		Range = {1, 20},
		Increment = 1,
		CurrentValue = 4,
		Suffix = " st",
		Flag = PREFIX .. "ArrivalDistance",
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Seconds before Click To Move gives up and falls back to Tween.",
		Range = {2, 30},
		Increment = 1,
		CurrentValue = 8,
		Suffix = "s",
		Flag = PREFIX .. "MoveTimeout",
		Callback = function(value)
			state.moveTimeout = value
		end,
	})
	teleportTab:CreateSection({Name = "Targets", Description = "Verified workspace locations from the game files."})
	local targetOptions = buildTargetList()
	state.teleportTarget = targetOptions[1]
	teleportTab:CreateDropdown({
		Name = "Teleport Target",
		Description = "Destination used by the Move To Selected button.",
		Options = targetOptions,
		CurrentOption = targetOptions[1],
		Flag = PREFIX .. "TeleportTarget",
		Callback = function(option)
			if type(option) == "string" then
				state.teleportTarget = option
			end
		end,
	})
	teleportTab:CreateButton({
		Name = "Move To Selected",
		Description = "Submits a movement job to the selected target using the selected method.",
		Interact = "Move",
		Callback = function()
			local target = state.teleportTarget
			local position = currentTargetPosition()
			if not position then
				notifyOnce("target_missing", "Teleport", "Target is not loaded in the workspace", 4)
				return
			end
			submitJob("ManualTarget", 90, "Target_" .. tostring(target), function(job)
				moveTo(position + Vector3.new(0, 3, 0), {job = job})
			end, state.moveTimeout + 10)
		end,
	})
	teleportTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels the manual click job, the manual target job and the current manual movement.",
		Interact = "Cancel",
		Callback = function()
			removeJobsOf("ManualClick")
			removeJobsOf("ManualTarget")
			if scheduler.current and (scheduler.current.owner == "ManualClick" or scheduler.current.owner == "ManualTarget") then
				scheduler.current.cancelled = true
			end
			setMarker(nil)
		end,
	})

	local utilsTab = Window:CreateTab("Utils", 4483362458)
	utilsTab:CreateSection({Name = "Utilities", Description = "Safety and housekeeping controls."})
	toggleObjects.antiAfk = false
	registerToggle(utilsTab:CreateToggle({
		Name = "Anti AFK",
		Description = "Uses VirtualUser on the Idled event so the client does not idle out.",
		Flag = PREFIX .. "AntiAfk",
		CurrentValue = false,
		Callback = function(value)
			toggleObjects.antiAfk = value and true or false
		end,
	}))
	utilsTab:CreateButton({
		Name = "Leave AFK Lane",
		Description = "Sends LeaveLane only while KickLane is true and AFKRack is set.",
		Interact = "Leave",
		Callback = function()
			if attribute("KickLane") == true and type(attribute("AFKRack")) == "string" then
				send("AFKAction", "LeaveLane")
			else
				notifyOnce("not_in_lane", "AFK Lane", "You are not in an AFK lane", 4)
			end
		end,
	})
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns every automation off, clears queued movement and releases character changes.",
		Interact = "Stop",
		Callback = function()
			for _, object in ipairs(toggleObjects) do
				pcall(function()
					object:Set(false)
				end)
			end
			for name in pairs(generation) do
				if name ~= "StatisticsRefresh" and name ~= "MovementScheduler" and name ~= "CharacterController" then
					generation[name] = generation[name] + 1
				end
			end
			masterActive = false
			clearScheduler()
			restoreCharacter()
			notifyOnce("stopped_all", "Automation", "All automation stopped", 2)
		end,
	})

	local experimentalTab = Window:CreateTab("Experimental", 4483362458)
	experimentalTab:CreateSection({Name = "Warning", Description = "Features here may desync or be rejected by the server."})
	registerToggle(experimentalTab:CreateToggle({
		Name = "Walk Speed Override",
		Description = "May be rejected or cause rubber banding. Uses the shared character controller.",
		Flag = PREFIX .. "WalkOverride",
		CurrentValue = false,
		Callback = function(value)
			if value then
				charController("WalkOverride", state.walkSpeed or 24)
			else
				charController("WalkOverride", nil)
			end
		end,
	}))
	experimentalTab:CreateSlider({
		Name = "Walk Speed",
		Description = "Requested walk speed while the override is on.",
		Range = {16, 60},
		Increment = 1,
		CurrentValue = 24,
		Suffix = "",
		Flag = PREFIX .. "WalkSpeed",
		Callback = function(value)
			state.walkSpeed = value
			if charRequests.WalkOverride then
				charRequests.WalkOverride = value
			end
		end,
	})
	registerToggle(experimentalTab:CreateToggle({
		Name = "Auto Power Kick",
		Description = "Unverified: needs the server run version handshake. Notify only.",
		Flag = PREFIX .. "AutoPowerKick",
		CurrentValue = false,
		Callback = notifyOnlyCallback("power_kick"),
	}))
	registerToggle(experimentalTab:CreateToggle({
		Name = "Auto Join Boss",
		Description = "Unverified: boss event timing is not in the spy log. Notify only.",
		Flag = PREFIX .. "AutoBoss",
		CurrentValue = false,
		Callback = notifyOnlyCallback("boss"),
	}))
	registerToggle(experimentalTab:CreateToggle({
		Name = "Auto Coach Roll",
		Description = "Unverified: vending roll arguments are not in the spy log. Notify only.",
		Flag = PREFIX .. "AutoCoachRoll",
		CurrentValue = false,
		Callback = notifyOnlyCallback("coach_roll"),
	}))

	setLoop("MovementScheduler", true, function()
		return 0.15
	end, schedulerStep)
	setLoop("CharacterController", true, function()
		return 0.25
	end, charStep)
	task.spawn(function()
		task.wait(1)
		if not unloaded then
			requestOwnership()
		end
	end)

	local function Unload()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		masterActive = false
		clearScheduler()
		stopMovement()
		restoreCharacter()
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		for _, connection in ipairs(statsConns) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(statsConns)
		idleConn = nil
		inputConn = nil
		if marker then
			pcall(function()
				marker:Destroy()
			end)
			marker = nil
		end
	end

	return {
		Tabs = {statisticsTab, farmTab, rewardsTab, shopTab, progressTab, teleportTab, utilsTab, experimentalTab},
		Unload = Unload,
	}
end

return Framework