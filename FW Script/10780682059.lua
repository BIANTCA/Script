local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local PathfindingService = game:GetService("PathfindingService")
    local Workspace = game:GetService("Workspace")
    local localPlayer = Players.LocalPlayer

    local TabIcon = 4483362458
    local FlagPrefix = "PSN_"
    local IdleGrace = 3

    local connections = {}
    local statConnections = {}
    local generation = {}
    local toggleObjects = {}
    local noticeSent = {}
    local actionLast = {}
    local fireLast = {}
    local remotes = {}
    local modules = {}
    local unloaded = false
    local idleConn = nil
    local markerPart = nil
    local scanResult = {name = nil, at = 0}
    local tapOffer = {id = nil, at = 0, duration = 4}
    local statistics = {dirty = true, folder = nil}
    local paragraphs = {}

    local GameData = {
        PlaceId = 110625588612107,
        Currency = "Cash",
        RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Transcendant", "Apex", "Divine", "Celestial", "Eternal"},
        RarityHeight = {Common = 2.4, Uncommon = 2.7, Rare = 3, Epic = 3.4, Legendary = 3.8, Mythic = 4.2, Secret = 4.6, Transcendant = 5, Apex = 5.4, Divine = 5.8, Celestial = 6.3, Eternal = 7},
        Range = {
            Origin = Vector3.new(0, 0, 1150),
            LaneHalfWidth = 70,
            Deck = {Depth = 175, Back = 4, HalfWidth = 225},
            SpawnBack = 40,
            Stations = {-48, -24, 0, 24, 48},
            EyeHeight = 7,
            LaneStart = 50,
            ZoneLength = 180,
            MaxDistance = 3470,
            TargetScale = 2.2,
            FlyHeight = 9,
            Cooldown = 0.7,
            HitTolerance = 9,
            StartDice = 1,
            AutoSellSeconds = 30,
            Training = {PadBack = 60, Radius = 7, PowerPerSecond = 0.1, TickSeconds = 1, Pads = {}},
            Beam = {Start = 50, Speed = 95, Curve = 1.55},
            Slots = 8,
            SafeBack = 80,
            MisprintMean = 60,
            ReleaseSlack = 0.35,
            Grace = 0.3,
            RevealSeconds = 3.6,
            Rows = {0.16666666666666666, 0.5, 0.8333333333333334},
            Paths = {0},
            PickRange = 12,
            ScannerRadius = 9,
            PathWidth = 26,
            HitRadius = 10,
            Spawn = {Min = 3.4, Max = 5.5, DoorInset = 5, EndInset = 5, SideInset = 4, ViewDistance = 520},
            Speed = {Common = 9, Uncommon = 10, Rare = 12, Epic = 14, Legendary = 17, Mythic = 19, Secret = 20, Transcendant = 21, Apex = 22, Divine = 23, Celestial = 24, Eternal = 25},
            PathSway = {Amp = {3, 2.5, 4}, Wave = {96, 80, 130}},
            Alive = {Lane = 13, Drift = 5, Edge = 22, Door = 2.5, BandMax = 18, Jitter = 0.06, PassClear = 10, Near = 24, Sway = {0.8, 2.6}, Wave = {110, 230}},
            EntryStuds = 18,
            RowSpeed = {10, 10, 10},
            Target = {Square = 14, Keep = 4, Slack = 10},
            Scan = {Seconds = 600, ShowTimerAt = 0, StartDist = 80, MinDist = 55, MinSpeed = 165, CrossSeconds = 3, MaxSpeed = 500, FlyBrake = 4, FlyMin = 15, ManualShare = 0.5, ManualSpeed = 165, SideSpeed = 70, LineBack = 3, StepBack = 9},
            ShopKiosk = {X = -102, Dist = -7, Face = Vector3.new(0, 0, -1)},
            SellStall = {X = 102, Dist = -6, Face = Vector3.new(0, 0, -1)},
            RowMargin = 22
        },
        Zones = {
            {Theme = "Critters", Collection = "Meadow", Name = "Meadow", Blurb = "Farm animals & starter pets"},
            {Theme = "Insect", Collection = "WhisperingWoods", Name = "Whispering Woods", Blurb = "Woodland animals & forest spirits"},
            {Theme = "Critters", Collection = "Savannah", Name = "Savannah", Blurb = "Large wildlife & mighty land animals"},
            {Theme = "Insect", Collection = "Jungle", Name = "Jungle", Blurb = "Exotic wildlife & ancient jungle beasts"},
            {Theme = "Elemental", Collection = "LostDunes", Name = "Lost Dunes", Blurb = "Desert animals, guardians & sand monsters"},
            {Theme = "Elemental", Collection = "FrostbitePeaks", Name = "Frostbite Peaks", Blurb = "Arctic animals & ice age creatures"},
            {Theme = "Monster", Collection = "MurkyMarsh", Name = "Murky Marsh", Blurb = "Strange amphibians & swamp monsters"},
            {Theme = "Aquatic", Collection = "CoralCoast", Name = "Coral Coast", Blurb = "Colourful sea creatures"},
            {Theme = "Aquatic", Collection = "TheAbyss", Name = "The Abyss", Blurb = "Deep sea monsters & glowing creatures"},
            {Theme = "Dino", Collection = "PrehistoricValley", Name = "Prehistoric Valley", Blurb = "Dinosaurs & prehistoric beasts"},
            {Theme = "Elemental", Collection = "CrystalCaverns", Name = "Crystal Caverns", Blurb = "Gemstone creatures & cave beasts"},
            {Theme = "Monster", Collection = "HollowNight", Name = "Hollow Night", Blurb = "Supernatural monsters & legendary undead"},
            {Theme = "Elemental", Collection = "Inferno", Name = "Inferno", Blurb = "Fire beasts, lava monsters & dragons"},
            {Theme = "Mythical", Collection = "Skylands", Name = "Skylands", Blurb = "Flying animals & cloud creatures"},
            {Theme = "Robot", Collection = "CyberCity", Name = "Cyber City", Blurb = "Robots & cybernetic beasts"},
            {Theme = "Mythical", Collection = "DragonsDominion", Name = "Dragon's Dominion", Blurb = "Knights, mythical beasts & dragons"},
            {Theme = "Mythical", Collection = "CelestialRealm", Name = "Celestial Realm", Blurb = "Divine creatures & ancient gods"},
            {Theme = "Mythical", Collection = "TheUnknown", Name = "The Unknown", Blurb = "???"}
        },
        ZoneRanges = {0, 3, 550, 2500, 12000, 41000, 165000, 620000, 2000000, 8000000, 32000000, 160000000, 620000000, 2500000000, 12000000000, 60000000000, 280000000000, 2000000000000, 6000000000000},
        ZoneRangesV2 = {0, 3, 550, 2500, 12000, 41000, 165000, 620000, 2000000, 8000000, 32000000, 160000000, 620000000, 2500000000, 12000000000, 60000000000, 280000000000, 700000000000, 2100000000000},
        ZoneRangesV1 = {0, 40, 900, 5300, 50000, 180000, 625000, 2100000, 6700000, 21000000, 67000000, 210000000, 670000000, 2100000000, 6700000000, 18000000000, 44000000000, 133000000000, 735000000000},
        Scanner = {
            Version = 2,
            MaxCards = 8,
            MaxUpgrades = 8,
            Qualities = {Standard = {Faces = {1, 2, 3, 4, 5, 6}}, Gold = {Faces = {2, 3, 4, 5, 6}}, Rainbow = {Faces = {3, 4, 5, 6}}, Diamond = {Faces = {4, 5, 6}}, Galaxy = {Faces = {5, 6}}},
            QualityOrder = {"Galaxy", "Diamond", "Rainbow", "Gold", "Standard"},
            Upgradable = {"Gold", "Rainbow", "Diamond", "Galaxy"},
            LegacyTier = {1, 3, 5, 7, 9, 10, 13, 19},
            Faces = {1, 2, 3, 4, 5, 6},
            LuckCurve = {Knee = 30, Top = 200, TopLuck = 129600, Knee2 = 37301.989395743054, Top2 = 1000},
            Rarities = {"Common", "Common", "Common", "Common", "Uncommon", "Uncommon", "Uncommon", "Uncommon", "Rare", "Rare", "Rare", "Rare", "Epic", "Epic", "Epic", "Legendary", "Legendary", "Legendary", "Mythic", "Mythic", "Mythic", "Secret", "Secret", "Secret"},
            Tiers = {
                {Name = "Starter Scanner", Look = 1, Cards = {Rainbow = 0, Gold = 0, Standard = 1}},
                {Name = "Gilded Scanner", Cost = 30, Look = 1, Cards = {Rainbow = 0, Gold = 1, Standard = 0}},
                {Name = "Laser Scanner", Cost = 2000, Look = 2, Cards = {Rainbow = 0, Gold = 1, Standard = 1}},
                {Name = "Pulse Scanner", Cost = 25000, Look = 2, Cards = {Rainbow = 0, Gold = 2, Standard = 0}},
                {Name = "Holo Scanner", Cost = 300000, Look = 3, Cards = {Rainbow = 0, Gold = 2, Standard = 1}},
                {Name = "Sonic Scanner", Cost = 1500000, Look = 3, Cards = {Rainbow = 0, Gold = 3, Standard = 0}},
                {Name = "Prism Scanner", Cost = 20000000, Look = 4, Cards = {Rainbow = 0, Gold = 3, Standard = 1}},
                {Name = "Plasma Scanner", Cost = 300000000, Look = 4, Cards = {Rainbow = 0, Gold = 4, Standard = 0}},
                {Name = "Quantum Scanner", Cost = 3000000000, Look = 5, Cards = {Rainbow = 0, Gold = 4, Standard = 1}},
                {Name = "Nebula Scanner", Cost = 40000000000, Look = 6, Cards = {Rainbow = 0, Gold = 5, Standard = 0}},
                {Name = "Comet Scanner", Cost = 500000000000, Look = 6, Cards = {Rainbow = 0, Gold = 5, Standard = 1}},
                {Name = "Nova Scanner", Cost = 6000000000000, Look = 6, Cards = {Rainbow = 0, Gold = 6, Standard = 0}},
                {Name = "Starforge Scanner", Cost = 75000000000000, Look = 7, Cards = {Rainbow = 0, Gold = 6, Standard = 1}},
                {Name = "Eclipse Scanner", Cost = 750000000000000, Look = 7, Cards = {Rainbow = 0, Gold = 7, Standard = 0}},
                {Name = "Galaxy Scanner", Cost = 6000000000000000, Look = 7, Cards = {Rainbow = 0, Gold = 7, Standard = 1}},
                {Name = "Sunburst Scanner", Cost = 4e16, Look = 7, Cards = {Rainbow = 0, Gold = 8, Standard = 0}},
                {Name = "Aurora Scanner", Cost = 3e17, Look = 8, Rainbow = true, Cards = {Rainbow = 1, Gold = 7, Standard = 0}},
                {Name = "Spectrum Scanner", Cost = 1.5e18, Look = 8, Rainbow = true, Cards = {Rainbow = 2, Gold = 6, Standard = 0}},
                {Name = "Omega Scanner", Cost = 6e18, Look = 8, Rainbow = true, Cards = {Rainbow = 3, Gold = 5, Standard = 0}},
                {Name = "Celestial Scanner", Cost = 2e19, Look = 8, Rainbow = true, Cards = {Rainbow = 4, Gold = 4, Standard = 0}},
                {Name = "Infinity Scanner", Cost = 3e20, Look = 8, Rainbow = true, Cards = {Rainbow = 5, Gold = 3, Standard = 0}},
                {Name = "Paradox Scanner", Cost = 6e20, Look = 8, Rainbow = true, Cards = {Rainbow = 6, Gold = 2, Standard = 0}},
                {Name = "Eternity Scanner", Cost = 1.2e21, Look = 8, Rainbow = true, Cards = {Rainbow = 7, Gold = 1, Standard = 0}},
                {Name = "Genesis Scanner", Cost = 2.5e21, Look = 8, Rainbow = true, Cards = {Rainbow = 8, Gold = 0, Standard = 0}}
            }
        },
        PetSlots = {
            {Count = 6},
            {Count = 7, Cost = 60000},
            {Count = 8, Cost = 3000000},
            {Count = 9, Cost = 100000000},
            {Count = 10, Cost = 2000000000},
            {Count = 11, Cost = 50000000000},
            {Count = 12, Cost = 600000000000},
            {Count = 13, Cost = 7500000000000},
            {Count = 14, Cost = 100000000000000},
            {Count = 15, Cost = 1000000000000000},
            {Count = 16, Cost = 1e17}
        },
        Trainer = {
            {Name = "Cardboard Dummy", Range = 1, Power = 1, Cost = 1},
            {Name = "Straw Dummy", Range = 3, Power = 3, Cost = 500},
            {Name = "Wooden Dummy", Range = 10, Power = 10, Cost = 15000},
            {Name = "Tin Dummy", Range = 25, Power = 25, Cost = 250000},
            {Name = "Brass Dummy", Range = 100, Power = 100, Cost = 4000000},
            {Name = "Pirate Dummy", Range = 250, Power = 250, Cost = 60000000},
            {Name = "Viking Dummy", Range = 700, Power = 700, Cost = 250000000},
            {Name = "Farmer Dummy", Range = 2000, Power = 2000, Cost = 1000000000},
            {Name = "Robot Dummy", Range = 4500, Power = 4500, Cost = 8000000000},
            {Name = "Ice Dummy", Range = 10000, Power = 10000, Cost = 65000000000},
            {Name = "Candy Dummy", Range = 40000, Power = 40000, Cost = 500000000000},
            {Name = "Coral Dummy", Range = 88000, Power = 88000, Cost = 4000000000000},
            {Name = "Jungle Dummy", Range = 192000, Power = 192000, Cost = 35000000000000},
            {Name = "Lava Dummy", Range = 605000, Power = 605000, Cost = 275000000000000},
            {Name = "Electric Dummy", Range = 2200000, Power = 2200000, Cost = 2200000000000000},
            {Name = "Crystal Dummy", Range = 8800000, Power = 8800000, Cost = 1.8e16},
            {Name = "Gold Dummy", Range = 16000000, Power = 16000000, Cost = 1.5e17},
            {Name = "Rainbow Dummy", Range = 25000000, Power = 25000000, Cost = 9e17},
            {Name = "Galaxy Dummy", Range = 30000000, Power = 30000000, Cost = 3e18},
            {Name = "Comet Dummy", Range = 35000000, Power = 35000000, Cost = 9e18},
            {Name = "Phantom Dummy", Range = 42000000, Power = 42000000, Cost = 2.5e19},
            {Name = "Shadow Dummy", Range = 50000000, Power = 50000000, Cost = 7.5e19},
            {Name = "Celestial Dummy", Range = 65000000, Power = 65000000, Cost = 2e20},
            {Name = "Aurora Dummy", Range = 85000000, Power = 85000000, Cost = 5e20}
        },
        TrainerFromV1 = {1, 3, 4, 6, 8, 10, 11, 14, 16, 19},
        TrainerFromV2 = {1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 22, 23},
        Pets = {
            IncomeStart = 2,
            ZoneGrowth = 4.08,
            SameRarityStep = 1.35,
            DebutBonus = 1.3,
            RarityJump = {Uncommon = 1.8, Rare = 2, Epic = 2.2, Legendary = 2.4, Mythic = 2.5, Secret = 2.5, Transcendant = 2.5, Apex = 2.5, Divine = 2, Celestial = 2.2, Eternal = 3},
            SlotWeights = {30, 24, 18, 12, 8, 5, 2.4, 0.6},
            PrintCurve = {{1, 5}, {0.5, 30}, {0.25, 120}, {0.1, 900}, {0.05, 3600}, {0.02, 10800}, {0.01, 21600}},
            PrintMinSeconds = 2,
            PrintMaxSeconds = 21600,
            JackpotTail = 0.06,
            RareSighting = {FirstMinutes = 3, LastMinutes = 12, SecondShare = 4},
            Shapes = {"Block", "Ball", "Cylinder"},
            Collections = {
                Meadow = {{"Chicken", "Chicken", "Common", "Walk"}, {"Bunny", "Bunny", "Common", "Hop"}, {"Pig", "Pig", "Common", "Walk"}, {"Sheep", "Sheep", "Uncommon", "Walk"}, {"Dog", "Dog", "Uncommon", "Walk"}, {"Cow", "Cow", "Uncommon", "Walk"}, {"Bull", "Bull", "Rare", "Walk"}, {"Unicorn", "Unicorn", "Epic", "Walk"}},
                WhisperingWoods = {{"Squirrel", "Squirrel", "Common", "Walk"}, {"Fox", "Fox", "Common", "Walk"}, {"Owl", "Owl", "Uncommon", "Fly"}, {"Deer", "Deer", "Uncommon", "Walk"}, {"Raccoon", "Raccoon", "Uncommon", "Walk"}, {"Boar", "Boar", "Rare", "Walk"}, {"ForestBear", "Forest Bear", "Rare", "Slow"}, {"Treant", "Treant", "Epic", "Slow"}},
                Savannah = {{"Meerkat", "Meerkat", "Common", "Walk"}, {"Aardvark", "Aardvark", "Uncommon", "Walk"}, {"Hyena", "Hyena", "Uncommon", "Walk"}, {"Rhino", "Rhino", "Rare", "Slow"}, {"Giraffe", "Giraffe", "Rare", "Slow"}, {"Cheetah", "Cheetah", "Epic", "Walk"}, {"Elephant", "Elephant", "Epic", "Slow"}, {"SunmaneGuardian", "Sunmane Guardian", "Legendary", "Walk"}},
                Jungle = {{"Monkey", "Monkey", "Uncommon", "Walk"}, {"Capybara", "Capybara", "Uncommon", "Walk"}, {"Toucan", "Toucan", "Rare", "Fly"}, {"Orangutan", "Orangutan", "Rare", "Walk"}, {"Jaguar", "Jaguar", "Epic", "Walk"}, {"TempleGuardian", "Temple Guardian", "Epic", "Slow"}, {"CanopyColossus", "Canopy Colossus", "Legendary", "Slow"}, {"JungleHydra", "Jungle Hydra", "Legendary", "Slow"}},
                LostDunes = {{"FennecFox", "Fennec Fox", "Uncommon", "Walk"}, {"Camel", "Camel", "Uncommon", "Walk"}, {"Sidewinder", "Sidewinder", "Rare", "Walk"}, {"DesertTortoise", "Desert Tortoise", "Rare", "Slow"}, {"Mummy", "Mummy", "Epic", "Slow"}, {"Scorpion", "Scorpion", "Epic", "Walk"}, {"ThornyDevil", "Thorny Devil", "Legendary", "Walk"}, {"PharaohsBeast", "Pharaoh's Beast", "Mythic", "Slow"}},
                FrostbitePeaks = {{"Penguin", "Penguin", "Uncommon", "Walk"}, {"ArcticFox", "Arctic Fox", "Rare", "Walk"}, {"Seal", "Seal", "Rare", "Slow"}, {"Mammoth", "Mammoth", "Epic", "Slow"}, {"PolarBear", "Polar Bear", "Epic", "Slow"}, {"GlacierGolem", "Glacier Golem", "Legendary", "Slow"}, {"Yeti", "Yeti", "Legendary", "Slow"}, {"FrostWyrm", "Frost Wyrm", "Mythic", "Walk"}},
                MurkyMarsh = {{"Frog", "Frog", "Rare", "Hop"}, {"BlackCat", "Black Cat", "Rare", "Walk"}, {"Salamander", "Salamander", "Epic", "Walk"}, {"Alligator", "Alligator", "Epic", "Slow"}, {"Anaconda", "Anaconda", "Legendary", "Walk"}, {"SwampTroll", "Swamp Troll", "Legendary", "Slow"}, {"Basilisk", "Basilisk", "Mythic", "Walk"}, {"BogBehemoth", "Bog Behemoth", "Mythic", "Slow"}},
                CoralCoast = {{"Crab", "Crab", "Rare", "Walk"}, {"SeaTurtle", "Sea Turtle", "Epic", "Slow"}, {"SeaHorse", "Sea Horse", "Epic", "Fly"}, {"Orca", "Orca", "Legendary", "Fly"}, {"Dolphin", "Dolphin", "Legendary", "Fly"}, {"SunkenKnight", "Sunken Knight", "Mythic", "Walk"}, {"GreatWhiteShark", "Great White Shark", "Mythic", "Fly"}, {"TidalEmperor", "Tidal Emperor", "Secret", "Walk"}},
                TheAbyss = {{"GulperEel", "Gulper Eel", "Epic", "Fly"}, {"MantaRay", "Manta Ray", "Epic", "Fly"}, {"LionFish", "Lion Fish", "Legendary", "Fly"}, {"GoblinShark", "Goblin Shark", "Legendary", "Fly"}, {"Anglerfish", "Anglerfish", "Mythic", "Fly"}, {"DeepSeaReaper", "Deep-Sea Reaper", "Mythic", "Fly"}, {"Kraken", "Kraken", "Secret", "Slow"}, {"AbyssLeviathan", "Abyss Leviathan", "Secret", "Fly"}},
                PrehistoricValley = {{"Triceratops", "Triceratops", "Epic", "Slow"}, {"Raptor", "Raptor", "Legendary", "Walk"}, {"Stegosaurus", "Stegosaurus", "Legendary", "Slow"}, {"Ankylosaurus", "Ankylosaurus", "Mythic", "Slow"}, {"Pterodactyl", "Pterodactyl", "Mythic", "Fly"}, {"Therizinosaurus", "Therizinosaurus", "Secret", "Walk"}, {"TRex", "T-Rex", "Secret", "Walk"}, {"Spinosaurus", "Spinosaurus", "Transcendant", "Walk"}},
                CrystalCaverns = {{"CaveBat", "Cave Bat", "Legendary", "Fly"}, {"Mole", "Mole", "Legendary", "Walk"}, {"CrystalGecko", "Crystal Gecko", "Mythic", "Walk"}, {"GemstoneSpider", "Gemstone Spider", "Mythic", "Walk"}, {"CrystalGolem", "Crystal Golem", "Secret", "Slow"}, {"GeodeTortoise", "Geode Tortoise", "Secret", "Slow"}, {"PrismaticJellyfish", "Prismatic Jellyfish", "Transcendant", "Fly"}, {"DiamondColossus", "Diamond Colossus", "Transcendant", "Slow"}},
                HollowNight = {{"Ghost", "Ghost", "Legendary", "Fly"}, {"PhantomJester", "Phantom Jester", "Mythic", "Fly"}, {"Werewolf", "Werewolf", "Mythic", "Walk"}, {"Vampire", "Vampire", "Secret", "Walk"}, {"Banshee", "Banshee", "Secret", "Fly"}, {"Reaper", "Reaper", "Transcendant", "Fly"}, {"DreadKnight", "Dread Knight", "Apex", "Slow"}, {"NightmareQueen", "Nightmare Queen", "Apex", "Walk"}},
                Inferno = {{"FireBeetle", "Fire Beetle", "Mythic", "Walk"}, {"EmberElemental", "Ember Elemental", "Mythic", "Fly"}, {"SkeletonSoldier", "Skeleton Soldier", "Secret", "Walk"}, {"MagmaBoar", "Magma Boar", "Secret", "Walk"}, {"BoneCrocodile", "Bone Crocodile", "Transcendant", "Slow"}, {"VolcanicCamel", "Volcanic Camel", "Transcendant", "Walk"}, {"DemonPrince", "Demon Prince", "Apex", "Walk"}, {"MoltenBehemoth", "Molten Behemoth", "Apex", "Slow"}},
                Skylands = {{"MountainGoat", "Mountain Goat", "Mythic", "Walk"}, {"Griffin", "Griffin", "Secret", "Fly"}, {"Pegasus", "Pegasus", "Secret", "Walk"}, {"Thunderbird", "Thunderbird", "Transcendant", "Fly"}, {"CloudWhale", "Cloud Whale", "Transcendant", "Fly"}, {"Phoenix", "Phoenix", "Apex", "Fly"}, {"StormSerpent", "Storm Serpent", "Apex", "Fly"}, {"SkyEmperor", "Sky Emperor", "Divine", "Fly"}},
                CyberCity = {{"RoboHamster", "Robo Hamster", "Secret", "Walk"}, {"WindUpToy", "Wind-up Toy", "Secret", "Walk"}, {"SecurityDrone", "Security Drone", "Transcendant", "Fly"}, {"CircuitPanther", "Circuit Panther", "Transcendant", "Walk"}, {"MechaGorilla", "Mecha Gorilla", "Apex", "Slow"}, {"CyberRaptor", "Cyber Raptor", "Apex", "Walk"}, {"OverclockedTitan", "Overclocked Titan", "Divine", "Slow"}, {"Omega01", "Omega-01", "Divine", "Walk"}},
                DragonsDominion = {{"Viking", "Viking", "Secret", "Walk"}, {"RockDrake", "Rock Drake", "Transcendant", "Walk"}, {"Hatchling", "Hatchling", "Transcendant", "Walk"}, {"Hydra", "Hydra", "Apex", "Slow"}, {"BoneDragon", "Bone Dragon", "Apex", "Walk"}, {"DragonRider", "Dragon Rider", "Divine", "Walk"}, {"DragonEmperor", "Dragon Emperor", "Divine", "Slow"}, {"WorldDragon", "World Dragon", "Celestial", "Fly"}},
                CelestialRealm = {{"SolarButterfly", "Solar Butterfly", "Transcendant", "Fly"}, {"MoonMoth", "Moon Moth", "Transcendant", "Fly"}, {"CometFox", "Comet Fox", "Apex", "Walk"}, {"CelestialMinotaur", "Celestial Minotaur", "Apex", "Slow"}, {"AstralArcher", "Astral Archer", "Divine", "Walk"}, {"SolarTitan", "Solar Titan", "Divine", "Slow"}, {"EclipseGuardian", "Eclipse Guardian", "Celestial", "Walk"}, {"DivineArchitect", "Divine Architect", "Celestial", "Fly"}},
                TheUnknown = {{"Voidling", "Voidling", "Transcendant", "Fly"}, {"VoidSlime", "Void Slime", "Apex", "Hop"}, {"NebulaBeast", "Nebula Beast", "Apex", "Walk"}, {"RiftStalker", "Rift Stalker", "Divine", "Walk"}, {"PlanetEater", "Planet Eater", "Divine", "Slow"}, {"VoidColossus", "Void Colossus", "Celestial", "Slow"}, {"AlienLeader", "Alien Leader", "Celestial", "Walk"}, {"TheCreator", "The Creator", "Eternal", "Fly"}}
            }
        },
        Economy = {IncomeTickSeconds = 1, Fusion = {Bonus = 1.5}, Sell = {SecondsOfIncome = 600, ConfirmAbove = 50000, SpoolShare = 0.1}, Offline = {Enabled = true, MaxSeconds = 10800, Percent = 0.1, MinSeconds = 60}},
        Gamepasses = {
            Cash2x = {Id = 2104662679, Name = "x2 Cash", Text = "Your pets earn double cash forever", CashMult = 2, SuggestedRobux = 149},
            Vacuum2x = {Id = 2108975399, Name = "x2 Scan Range", Text = "Permanent x2 scan range training", VacuumPower = 2, Order = 1, SuggestedRobux = 99},
            Vacuum4x = {Id = 2109557138, Name = "x4 Scan Range", Text = "Permanent x4 scan range training", VacuumPower = 4, Order = 2, Requires = "Vacuum2x", SuggestedRobux = 299}
        },
        Streak = {
            UtcOffset = -18000,
            AfterTutorial = 60,
            Cooldown = 86400,
            Window = 172800,
            Days = {
                {{Kind = "Cash", Minutes = 10, Floor = 500}},
                {{Kind = "Lucky", Amount = 3}},
                {{Kind = "Glitched", Amount = 1}},
                {{Kind = "Cash", Minutes = 30, Floor = 1500}},
                {{Kind = "Lucky", Amount = 2}, {Kind = "Boost", Key = "Training2x", Amount = 1}},
                {{Kind = "Boost", Key = "Cash2x", Amount = 1}},
                {{Kind = "Rainbow", Amount = 1}}
            },
            Big = {[3] = true, [7] = true}
        },
        Advent = {
            Event = "Christmas",
            Days = 28,
            Day1 = 1796446800,
            EndsAt = 1798909200,
            UtcOffset = -18000,
            Pool = {
                {Kind = "Cash", Min = 5, Max = 10, Floor = 100, Weight = 31},
                {Kind = "Lucky", Amount = 1, Weight = 25},
                {Kind = "Boost", Key = "Cash2x", Amount = 1, Weight = 15},
                {Kind = "Boost", Key = "Training2x", Amount = 1, Weight = 10},
                {Kind = "Range", Amount = 0.1, Weight = 15},
                {Kind = "Card", Quality = "Rainbow", Amount = 1, Weight = 3},
                {Kind = "Card", Quality = "Diamond", Amount = 1, Weight = 1}
            },
            Special = {[21] = {{Kind = "Printer", Amount = 1}}, [28] = {{Kind = "Lucky", Amount = 5}, {Kind = "Cash", Amount = 15, Floor = 2500}}},
            Square = {Id = "Advent", Need = 15, Printer = 1}
        },
        Quests = {
            DayOffset = 18000,
            Species = {Need = 6, Slots = 3},
            Rarity = {Need = 5},
            Mutation = {Need = 5},
            Luck = {MutationShare = 0.5, NeedMin = 5, NeedMax = 8},
            Train = {Minutes = 10},
            Rewards = {{Kind = "Cash", Minutes = 10, Floor = 500, Name = "Cash Bag"}, {Kind = "Boost", Key = "Training2x", Amount = 1, Name = "2x Training"}, {Kind = "Glitched", Name = "Glitched Printer", Desc = "Place it in your pen!"}}
        },
        Base = {
            BaseCount = 6,
            Layout = {Width = 56, Depth = 80, Gap = 8, FrontDist = -75},
            Print = {StartWidth = 0, StartDepth = 0, MaxWidth = 0, MaxDepth = 0, MinWidth = 0, MinDepth = 0},
            Pet = {StartWidth = 56, StartDepth = 56, MaxWidth = 56, MaxDepth = 96, MinWidth = 24, MinDepth = 30},
            FloorTop = 0,
            FloorThickness = 1,
            FenceHeight = 5,
            FenceThickness = 1,
            PostSpacing = 8,
            EntranceHalfWidth = 7,
            Spawn = {X = 28, Z = -14},
            GateHalfWidth = 7,
            GateHeight = 12,
            Doors = {Print = {X = -35, HalfWidth = 4}, Pet = {X = 35, HalfWidth = 4}},
            DoorHeight = 9,
            PathLength = 20
        },
        PetConfig = {
            StartMaxOut = 6,
            PlaceCooldown = 0.25,
            EdgeMargin = 1,
            FrontClear = 8,
            FrontHeightShare = 0.1,
            FrontMaxShare = 0.25,
            Radius = 2,
            SpacingMaxScale = 3.2,
            MaxLongestSide = 120,
            RoundMin = 9,
            RoundMax = 16,
            MaxWalkShare = 0.8,
            Speeds = {Walk = 3, Hop = 3.5, Fly = 4, Slow = 1.75},
            WalkShare = 0.75,
            RoamJitter = 3,
            TopPace = 1.6,
            TurnRate = 3.5,
            StrideMin = 5,
            StrideMax = 14,
            FarDistance = 300
        },
        AbuseModes = {
            Mutation = {Id = "Mutation", Title = "100% MUTATIONS", Words = "every print is a mutation"},
            Huge = {Id = "Huge", Title = "HUGE PRINTS", Words = "every print is Huge or bigger"},
            Gold = {Id = "Gold", Title = "GOLDEN PRESENTS", Words = "every Santa's Sleigh present is Gold"}
        },
        BoostKeys = {"Cash2x", "Training2x"},
        AttributeNames = {"AdventOpened", "AdventReady", "BaseIndex", "BestScanIncome", "BoostItem_Cash2x", "BoostItem_Training2x", "BoostLeft_Cash2x", "BoostLeft_Training2x", "Card_Diamond", "Card_Galaxy", "Card_Gold", "Card_Rainbow", "Cash", "EventReward_Christmas", "FavoriteAsk", "FriendBoost", "Income", "IndexCashBoost", "IndexRangeBoost", "LauncherDice", "LuckyOn", "LuckyPrints", "MusicVolume", "NormalSize", "Pass_Cash2x", "Pass_Vacuum2x", "Pass_Vacuum4x", "PetCount", "PetLevel", "PetMax", "PetsOut", "PetsPrinted", "Printers_Glitched", "Printers_Rainbow", "QuestsReady", "RewardClaimed", "RewardGroup", "RewardInvite", "ScanRange", "ScanZone", "ScannerOwned", "ScannerTier", "SfxVolume", "ShowMyPets", "ShowOtherPets", "StarterOfferEndsAt", "StreakCount", "StreakReady", "TapBoostUntil", "TrainerLevel", "Training", "TutorialDone"},
        WorkspacePaths = {Bases = "Workspace.Map.Bases", BasePrefix = "Base", RangeVisuals = "Workspace.RangeVisuals", AbuseAttribute = "Abuse<Id>Until", HubShops = "Workspace.HubShops"},
        Tags = {"WalkInZone"},
        WalkInWindows = {"ScannerShop", "SellWindow", "AdventWindow"},
        Locations = {
            ["Scanner Shop"] = {Kind = "RangeWorld", X = -102, Z = -7},
            ["Sell Stall"] = {Kind = "RangeWorld", X = 102, Z = -6},
            ["Range Origin"] = {Kind = "RangeWorld", X = 0, Z = 0},
            ["My Base"] = {Kind = "Base"}
        },
        Inferred = {
            ScanStandZ = -12,
            StandHeight = 3,
            MapLimit = 6000,
            TrainerCurrency = "Cash",
            Locations = {["Scan Deck"] = {Kind = "RangeWorld", X = 0, Z = -12}}
        }
    }

    for index, zone in ipairs(GameData.Zones) do
        zone.Start = GameData.Range.LaneStart + (index - 1) * GameData.Range.ZoneLength
        zone.Length = GameData.Range.ZoneLength
        zone.Unlock = index
    end

    GameData.RarityIndex = {}
    for index, name in ipairs(GameData.RarityOrder) do
        GameData.RarityIndex[name] = index
    end

    GameData.SpeciesRarity = {}
    for _, rows in pairs(GameData.Pets.Collections) do
        for _, row in ipairs(rows) do
            GameData.SpeciesRarity[row[1]] = row[3]
        end
    end

    function GameData.RowRange(zone, row)
        local ranges = GameData.ZoneRanges
        local base = ranges[zone] or 0
        local nextValue = ranges[zone + 1] or ranges[zone] or 0
        return base + (nextValue - base) * ((row or 1) - 1) / #GameData.Range.Rows
    end

    function GameData.OpenRow(range)
        local value = tonumber(range) or 0
        if value ~= value then
            value = 0
        end
        local openZone = 1
        local openRow = 1
        for zone = 1, #GameData.Zones do
            for row = 1, #GameData.Range.Rows do
                if GameData.RowRange(zone, row) <= value then
                    openZone = zone
                    openRow = row
                end
            end
        end
        return openZone, openRow
    end

    function GameData.RowReach(zone, row)
        local entry = GameData.Zones[zone]
        return entry.Start + entry.Length * GameData.Range.Rows[row] + GameData.Range.RowMargin
    end

    function GameData.ReachFromRange(range)
        return GameData.RowReach(GameData.OpenRow(range))
    end

    function GameData.ZoneFrontRow(zone)
        local entry = GameData.Zones[zone]
        if not entry then
            return math.huge
        end
        return entry.Start + entry.Length * GameData.Range.Rows[1]
    end

    function GameData.ZoneOfReach(reach)
        local result = 1
        for zone = 1, #GameData.Zones do
            if GameData.ZoneFrontRow(zone) <= (reach or 0) + 0.5 then
                result = zone
            end
        end
        return result
    end

    function GameData.MaxReach(zone)
        local entry = GameData.Zones[math.clamp(zone, 1, #GameData.Zones)]
        return entry.Start + entry.Length
    end

    function GameData.BeamDistance(seconds)
        local beam = GameData.Range.Beam
        return beam.Start + beam.Speed * math.max(seconds, 0) ^ beam.Curve
    end

    function GameData.HoldFor(distance)
        local beam = GameData.Range.Beam
        return (math.max(distance - beam.Start, 0) / beam.Speed) ^ (1 / beam.Curve)
    end

    function GameData.ScanSpeedFor(distance)
        local scan = GameData.Range.Scan
        local raw = ((distance or 0) - scan.StartDist) / scan.CrossSeconds
        return math.clamp(raw, scan.MinSpeed, scan.MaxSpeed)
    end

    function GameData.Graded(luck)
        local curve = GameData.Scanner.LuckCurve
        local value = tonumber(luck) or 1
        if value <= curve.Knee then
            return value
        end
        local exponent = math.log(curve.Top / curve.Knee) / math.log(curve.TopLuck / curve.Knee)
        local graded = curve.Knee * (math.min(value, curve.Knee2) / curve.Knee) ^ exponent
        if value <= curve.Knee2 then
            return graded
        end
        local exponent2 = math.log(curve.Top2 / graded) / math.log(curve.TopLuck / curve.Knee2)
        return graded * (value / curve.Knee2) ^ exponent2
    end

    function GameData.ScannerRarityOf(value)
        local list = GameData.Scanner.Rarities
        return list[math.clamp(math.floor(tonumber(value) or 1), 1, #list)]
    end

    function GameData.CardsFor(tier)
        local data = GameData.Scanner.Tiers[math.clamp(math.floor(tonumber(tier) or 1), 1, #GameData.Scanner.Tiers)]
        local cards = {}
        for _, quality in ipairs(GameData.Scanner.QualityOrder) do
            for _ = 1, data.Cards[quality] or 0 do
                table.insert(cards, quality)
            end
        end
        return cards
    end

    function GameData.DiceFor(tier)
        return #GameData.CardsFor(tier)
    end

    function GameData.MaxLuck(tier)
        return 6 ^ GameData.DiceFor(tier)
    end

    function GameData.NextZoneRange(range)
        for index, value in ipairs(GameData.ZoneRanges) do
            if value > range then
                return index, value
            end
        end
        return nil, nil
    end

    local function computeIncomes()
        local pets = GameData.Pets
        local incomes = {}
        local baseByOrder = {}
        local running = pets.IncomeStart
        for order, name in ipairs(GameData.RarityOrder) do
            if order > 1 then
                running = running * (pets.RarityJump[name] or 1)
            end
            baseByOrder[order] = running
        end
        local seen = {}
        for zoneIndex, zone in ipairs(GameData.Zones) do
            local rows = pets.Collections[zone.Collection]
            local previousOrder = nil
            local current = nil
            for slot, row in ipairs(rows) do
                local order = GameData.RarityIndex[row[3]]
                if slot == 1 then
                    current = baseByOrder[order] * pets.ZoneGrowth ^ (zoneIndex - 1)
                elseif order == previousOrder then
                    current = current * pets.SameRarityStep
                else
                    local factor = 1
                    for step = previousOrder + 1, order do
                        factor = factor * (pets.RarityJump[GameData.RarityOrder[step]] or 1)
                    end
                    current = current * factor
                end
                if slot == #rows and not seen[order] then
                    current = current * pets.DebutBonus
                end
                previousOrder = order
                if current < 100 then
                    incomes[row[1]] = math.floor(current + 0.5)
                else
                    local unit = 10 ^ (math.floor(math.log10(current)) - 1)
                    incomes[row[1]] = math.floor(current / unit + 0.5) * unit
                end
            end
            for _, row in ipairs(rows) do
                seen[GameData.RarityIndex[row[3]]] = true
            end
        end
        return incomes
    end

    GameData.Pets.Income = computeIncomes()

    local function schema(path, kind, params, minInterval, status)
        return {path = path, kind = kind, params = params, minInterval = minInterval, status = status}
    end

    local RemoteSchema = {
        Range = schema("ReplicatedStorage.Remotes.Range", "RemoteEvent", {
            {name = "action", type = "string", values = {"ScanStart", "ScanEnd", "Animals", "Travel"}},
            {name = "x", type = "number"},
            {name = "dist", type = "number"},
            {name = "serverTime", type = "number"},
            {name = "animalId", type = "number"}
        }, 0.1, "verified"),
        Scanner = schema("ReplicatedStorage.Remotes.Scanner", "RemoteFunction", {
            {name = "action", type = "string", values = {"Buy", "Equip"}},
            {name = "tier", type = "number"}
        }, 0.1, "verified"),
        Sell = schema("ReplicatedStorage.Remotes.Sell", "RemoteFunction", {
            {name = "action", type = "string", values = {"List", "Sell"}},
            {name = "ids", type = "table"}
        }, 0.1, "verified"),
        Streak = schema("ReplicatedStorage.Remotes.Streak", "RemoteFunction", {
            {name = "action", type = "string", values = {"State", "Claim"}}
        }, 0.1, "verified"),
        Advent = schema("ReplicatedStorage.Remotes.Advent", "RemoteFunction", {
            {name = "action", type = "string", values = {"State", "Open"}}
        }, 0.1, "verified"),
        Pets = schema("ReplicatedStorage.Remotes.Pets", "RemoteEvent", {
            {name = "action", type = "string", values = {"Sync", "PlaceBest", "PanelPickUp"}},
            {name = "petId", type = "string"}
        }, 0.1, "verified"),
        TapBoost = schema("ReplicatedStorage.Remotes.TapBoost", "RemoteEvent", {
            {name = "action", type = "string", values = {"Tap"}},
            {name = "offerId", type = "number"}
        }, 0.1, "verified"),
        Boost = schema("ReplicatedStorage.Remotes.Boost", "RemoteEvent", {
            {name = "action", type = "string", values = {"Use", "LuckyToggle"}},
            {name = "key", type = "string", values = GameData.BoostKeys}
        }, 0.1, "verified"),
        Rewards = schema("ReplicatedStorage.Remotes.Rewards", "RemoteFunction", {
            {name = "action", type = "string", values = {"Check", "Claim"}}
        }, 0.1, "verified"),
        Inventory = schema("ReplicatedStorage.Remotes.Inventory", "RemoteEvent", {
            {name = "action", type = "string", values = {"SetHotbar"}},
            {name = "hotbar", type = "table"}
        }, 0.1, "verified"),
        Place = schema("ReplicatedStorage.Remotes.Place", "RemoteEvent", {
            {name = "position", type = "Vector3"}
        }, 0.25, "verified"),
        Tutorial = schema("ReplicatedStorage.Remotes.Tutorial", "RemoteEvent", {
            {name = "action", type = "string", values = {"Done", "Skip"}}
        }, 0.1, "verified"),
        IndexReward = schema("ReplicatedStorage.Remotes.IndexReward", "RemoteFunction", {
            {name = "action", type = "string", values = {"List", "Equip", "Unequip", "Claim"}},
            {name = "id", type = "unknown"}
        }, 0.1, "partially verified"),
        Quests = schema("ReplicatedStorage.Remotes.Quests", "RemoteFunction", {
            {name = "action", type = "string", values = {"State", "Claim", "Reroll", "Skip", "Odds"}},
            {name = "questId", type = "unknown"}
        }, 0.1, "partially verified"),
        Offline = schema("ReplicatedStorage.Remotes.Offline", "RemoteEvent", {
            {name = "action", type = "string", values = {"Claim", "Double", "Get"}}
        }, 0.1, "found in files, not in spy log"),
        Settings = schema("ReplicatedStorage.Remotes.Settings", "RemoteEvent", {
            {name = "action", type = "string", values = {"Set"}},
            {name = "name", type = "string"},
            {name = "value", type = "number"}
        }, 0.1, "found in files, not in spy log"),
        Favorite = schema("ReplicatedStorage.Remotes.Favorite", "RemoteEvent", {
            {name = "action", type = "string", values = {"Already", "Asked", "Done"}}
        }, 0.1, "found in files, not in spy log"),
        Gift = schema("ReplicatedStorage.Remotes.Gift", "RemoteFunction", {
            {name = "action", type = "string", values = {"Choose", "TestGift"}},
            {name = "userId", type = "number"},
            {name = "key", type = "string"}
        }, 0.1, "unverified"),
        Glitch = schema("ReplicatedStorage.Remotes.Glitch", "RemoteEvent", {
            {name = "action", type = "string", values = {"Seen"}}
        }, 0.1, "found in files, not in spy log"),
        Admin = schema("ReplicatedStorage.Remotes.Admin", "RemoteFunction", {
            {name = "action", type = "string", values = {"Run"}},
            {name = "command", type = "string"}
        }, 0.1, "unverified")
    }

    local function notify(title, content)
        pcall(function()
            Gui:Notify({Title = title, Content = content, Duration = 4})
        end)
    end

    local function notifyOnce(key, title, content)
        if noticeSent[key] then
            return
        end
        noticeSent[key] = true
        notify(title, content)
    end

    local function gate(name, seconds)
        local now = os.clock()
        if actionLast[name] and now - actionLast[name] < seconds then
            return false
        end
        actionLast[name] = now
        return true
    end

    local function attr(name)
        return localPlayer:GetAttribute(name)
    end

    local function formatNumber(value)
        if type(value) ~= "number" then
            return tostring(value)
        end
        if value ~= value then
            return "NaN"
        end
        if value == math.huge or value == -math.huge then
            return value > 0 and "inf" or "-inf"
        end
        local text
        if math.floor(value) == value then
            text = string.format("%.0f", value)
        else
            text = string.format("%.2f", value)
        end
        local sign, whole, fraction = string.match(text, "^(-?)(%d+)(.*)$")
        if not whole then
            return text
        end
        local reversed = string.reverse(whole)
        reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
        reversed = string.gsub(reversed, ",$", "")
        return sign .. string.reverse(reversed) .. fraction
    end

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
        if remote:IsA("RemoteFunction") then
            return pcall(function()
                return remote:InvokeServer(table.unpack(args, 1, args.n))
            end)
        elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            return pcall(function()
                remote:FireServer(table.unpack(args, 1, args.n))
            end)
        end
        return false, nil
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

    local function callRemote(name, action, ...)
        local entry = RemoteSchema[name]
        if not entry then
            return false, nil
        end
        local remote = remotes[name]
        if not remote then
            notifyOnce("missing:" .. name, "Missing Remote", name .. " was not found in ReplicatedStorage.Remotes")
            return false, nil
        end
        if entry.status ~= "verified" then
            notifyOnce("unverified:" .. name, "Unverified", "Unverified: needs more data")
            return false, nil
        end
        local allowed = entry.params[1] and entry.params[1].values
        if action ~= nil and allowed then
            local found = false
            for _, value in ipairs(allowed) do
                if value == action then
                    found = true
                    break
                end
            end
            if not found then
                return false, nil
            end
        end
        local last = fireLast[name]
        if last then
            local remaining = entry.minInterval - (os.clock() - last)
            if remaining > 0 then
                task.wait(remaining)
            end
        end
        fireLast[name] = os.clock()
        if action == nil then
            return fire(remote, ...)
        end
        return fire(remote, action, ...)
    end

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        local myGeneration = generation[name]
        if not isActive then
            return
        end
        task.spawn(function()
            while not unloaded and generation[name] == myGeneration do
                local ok = pcall(fn)
                if not ok then
                    task.wait(0.5)
                end
                local interval = 0.1
                local okInterval, value = pcall(intervalFn)
                if okInterval and type(value) == "number" then
                    interval = value
                end
                task.wait(math.max(interval, 0.05) + math.random() * 0.05)
            end
        end)
    end

    local function loopInterval(delay, remoteName)
        local minimum = 0.1
        if remoteName and RemoteSchema[remoteName] then
            minimum = RemoteSchema[remoteName].minInterval
        end
        return math.max(delay, minimum)
    end

    local function firstOption(value)
        if type(value) == "table" then
            for key, entry in pairs(value) do
                if type(key) == "string" and entry == true then
                    return key
                end
                if type(entry) == "string" then
                    return entry
                end
            end
            return nil
        end
        return value
    end

    local function setObject(object, value)
        if type(object) ~= "table" then
            return
        end
        pcall(function()
            object.Set(value)
        end)
        local okState, current = pcall(function()
            return object.State
        end)
        if okState and current ~= value then
            pcall(function()
                object:Set(value)
            end)
        end
    end

    local function setParagraph(controller, text)
        if controller == nil then
            return
        end
        local ok = pcall(function()
            controller:SetContent(text)
        end)
        if not ok then
            pcall(function()
                controller.SetContent(text)
            end)
        end
    end

    local state = {
        movementMethod = "Teleport",
        tweenSpeed = 120,
        arrivalDistance = 4,
        moveTimeout = 12,
        usePathfinding = false,
        showMarker = true,
        clickDestination = false,
        teleportTarget = "Scanner Shop",
        scanMinOrder = 1,
        sellKeepOrder = 1,
        scanDelay = 1,
        sellDelay = 15,
        progressDelay = 2,
        walkSpeed = 16
    }

    local PRIORITY = {ManualClick = 90, MoveToSelected = 70, AutoScan = 50}
    local movement = {tween = nil, token = 0}
    local scheduler = {queue = {}, current = nil, origin = nil, lastServed = {}, idleSince = nil, counter = 0}
    local controller = {requests = {}, original = nil}

    local function cancelTween()
        if movement.tween then
            local tween = movement.tween
            movement.tween = nil
            pcall(function()
                tween:Cancel()
                tween:Destroy()
            end)
        end
    end

    local function ensureMarker()
        if markerPart and markerPart.Parent then
            return markerPart
        end
        local part = Instance.new("Part")
        part.Name = "DestinationMarker"
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(1.5, 1.5, 1.5)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(0, 225, 255)
        part.Transparency = 1
        part.Parent = Workspace
        markerPart = part
        return part
    end

    local function showMarker(position)
        if not state.showMarker then
            return
        end
        local part = ensureMarker()
        part.Position = position
        part.Transparency = 0.3
    end

    local function hideMarker()
        if markerPart and markerPart.Parent then
            markerPart.Transparency = 1
        end
    end

    local function tweenTo(rootPart, position, aborted)
        cancelTween()
        local distance = (rootPart.Position - position).Magnitude
        local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
        local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
        movement.tween = tween
        tween:Play()
        local startedAt = os.clock()
        while tween.PlaybackState == Enum.PlaybackState.Playing do
            if aborted() or os.clock() - startedAt > duration + 2 then
                break
            end
            task.wait(0.05)
        end
        local finished = not aborted()
        cancelTween()
        if not finished then
            return false
        end
        local _, _, currentRoot = getCharacter()
        return currentRoot ~= nil and (currentRoot.Position - position).Magnitude <= math.max(state.arrivalDistance, 3)
    end

    local function moveTo(position, options)
        options = options or {}
        local _, humanoid, rootPart = getCharacter()
        if not rootPart then
            return false
        end
        movement.token = movement.token + 1
        local token = movement.token
        local method = options.method or state.movementMethod
        local arrival = options.arrival or state.arrivalDistance
        local timeout = options.timeout or state.moveTimeout
        local function aborted()
            if unloaded or movement.token ~= token or not getCharacter() then
                return true
            end
            if options.cancelled and options.cancelled() then
                return true
            end
            return false
        end
        local function arrived()
            local _, _, currentRoot = getCharacter()
            return currentRoot ~= nil and (currentRoot.Position - position).Magnitude <= arrival
        end
        local success = false
        if method == "Teleport" then
            rootPart.CFrame = CFrame.new(position)
            success = true
        elseif method == "Tween" then
            success = tweenTo(rootPart, position, aborted)
        else
            local waypoints = nil
            if state.usePathfinding then
                local path = PathfindingService:CreatePath({AgentCanJump = false})
                local okPath = pcall(function()
                    path:ComputeAsync(rootPart.Position, position)
                end)
                if okPath and path.Status == Enum.PathStatus.Success then
                    waypoints = path:GetWaypoints()
                end
            end
            local index = 1
            local lastIssue = 0
            local deadline = os.clock() + timeout
            while not aborted() and os.clock() < deadline do
                if arrived() then
                    success = true
                    break
                end
                local _, currentHumanoid, currentRoot = getCharacter()
                if not currentRoot then
                    break
                end
                local target = position
                if waypoints and waypoints[index] then
                    target = waypoints[index].Position
                    if (currentRoot.Position - target).Magnitude < 4 and index < #waypoints then
                        index = index + 1
                        target = waypoints[index].Position
                        lastIssue = 0
                    end
                end
                if os.clock() - lastIssue >= 1.5 then
                    lastIssue = os.clock()
                    currentHumanoid:MoveTo(target)
                end
                task.wait(0.1)
            end
            local _, stopHumanoid, stopRoot = getCharacter()
            if stopHumanoid and stopRoot then
                stopHumanoid:MoveTo(stopRoot.Position)
            end
            if not success and not aborted() then
                local _, _, fallbackRoot = getCharacter()
                if fallbackRoot then
                    success = tweenTo(fallbackRoot, position, aborted)
                end
            end
        end
        return success
    end

    local function schedulerRemoveOwner(owner)
        for index = #scheduler.queue, 1, -1 do
            if scheduler.queue[index].owner == owner then
                table.remove(scheduler.queue, index)
            end
        end
        local current = scheduler.current
        if current and current.owner == owner then
            current.cancel = true
            current.noRequeue = true
        end
    end

    local function schedulerSubmit(job)
        if job.owner == "ManualClick" then
            schedulerRemoveOwner("ManualClick")
        end
        job.key = job.owner .. ":" .. tostring(job.target or "")
        local current = scheduler.current
        if current and current.key == job.key and not current.cancel then
            return false
        end
        for _, queued in ipairs(scheduler.queue) do
            if queued.key == job.key then
                return false
            end
        end
        scheduler.counter = scheduler.counter + 1
        job.sequence = scheduler.counter
        job.requeues = 0
        table.insert(scheduler.queue, job)
        if current and current.priority < job.priority then
            current.cancel = true
        end
        return true
    end

    local function schedulerPick()
        local bestIndex = nil
        for index, job in ipairs(scheduler.queue) do
            if not bestIndex then
                bestIndex = index
            else
                local best = scheduler.queue[bestIndex]
                if job.priority > best.priority then
                    bestIndex = index
                elseif job.priority == best.priority then
                    local servedJob = scheduler.lastServed[job.owner] or 0
                    local servedBest = scheduler.lastServed[best.owner] or 0
                    if servedJob < servedBest or (servedJob == servedBest and job.sequence < best.sequence) then
                        bestIndex = index
                    end
                end
            end
        end
        if bestIndex then
            return table.remove(scheduler.queue, bestIndex)
        end
        return nil
    end

    local function schedulerTick()
        local job = schedulerPick()
        if not job then
            if scheduler.origin then
                if not scheduler.idleSince then
                    scheduler.idleSince = os.clock()
                elseif os.clock() - scheduler.idleSince >= IdleGrace then
                    local origin = scheduler.origin
                    scheduler.origin = nil
                    scheduler.idleSince = nil
                    moveTo(origin, {cancelled = function()
                        return unloaded
                    end})
                end
            end
            return
        end
        scheduler.idleSince = nil
        if not scheduler.origin then
            local _, _, rootPart = getCharacter()
            if rootPart then
                scheduler.origin = rootPart.Position
            end
        end
        job.cancel = false
        job.deadline = os.clock() + (job.timeout or 30)
        scheduler.current = job
        scheduler.lastServed[job.owner] = os.clock()
        local function cancelled()
            return unloaded or job.cancel or os.clock() > job.deadline or not getCharacter()
        end
        pcall(job.run, cancelled)
        scheduler.current = nil
        if job.cancel and not job.noRequeue and job.requeues < 1 and not unloaded then
            job.requeues = job.requeues + 1
            job.cancel = false
            table.insert(scheduler.queue, job)
        end
    end

    local function schedulerClear()
        table.clear(scheduler.queue)
        if scheduler.current then
            scheduler.current.cancel = true
            scheduler.current.noRequeue = true
        end
    end

    local function controllerApply()
        local _, humanoid = getCharacter()
        if not humanoid then
            return
        end
        local desired = nil
        for _, value in pairs(controller.requests) do
            if not desired or value > desired then
                desired = value
            end
        end
        if desired then
            if not controller.original then
                controller.original = humanoid.WalkSpeed
            end
            if humanoid.WalkSpeed ~= desired then
                humanoid.WalkSpeed = desired
            end
        elseif controller.original then
            humanoid.WalkSpeed = controller.original
            controller.original = nil
        end
    end

    local function locationPosition(name)
        local entry = GameData.Locations[name] or GameData.Inferred.Locations[name]
        if not entry then
            return nil
        end
        if entry.Kind == "RangeWorld" then
            return GameData.Range.Origin + Vector3.new(entry.X, GameData.Inferred.StandHeight, entry.Z)
        end
        if entry.Kind == "Base" then
            local baseIndex = attr("BaseIndex")
            if baseIndex == nil then
                return nil
            end
            local base = resolve(Workspace, "Map", "Bases", GameData.WorkspacePaths.BasePrefix .. tostring(baseIndex))
            if base and base.PrimaryPart then
                return base.PrimaryPart.Position + Vector3.new(0, GameData.Inferred.StandHeight, 0)
            end
        end
        return nil
    end

    local function locationNames()
        local names = {}
        for name in pairs(GameData.Locations) do
            table.insert(names, name)
        end
        for name in pairs(GameData.Inferred.Locations) do
            table.insert(names, name)
        end
        table.sort(names)
        return names
    end

    local function loadClientModules()
        if typeof(require) ~= "function" then
            return
        end
        local scripts = localPlayer:FindFirstChild("PlayerScripts")
        local targetsModule = resolve(scripts, "ClientModules", "RangeTargets")
        if targetsModule then
            local ok, result = pcall(require, targetsModule)
            if ok and type(result) == "table" then
                modules.RangeTargets = result
            end
        end
        local configModule = resolve(ReplicatedStorage, "Shared", "RangeConfig")
        if configModule then
            local ok, result = pcall(require, configModule)
            if ok and type(result) == "table" then
                modules.RangeConfig = result
            end
        end
    end

    local function insideDeck(position)
        local relative = position - GameData.Range.Origin
        local deck = GameData.Range.Deck
        return math.abs(relative.X) <= deck.HalfWidth + 10 and relative.Z >= -deck.Depth - 10 and relative.Z <= deck.Back + 10
    end

    local function pickScanTarget()
        local targets = modules.RangeTargets
        local config = modules.RangeConfig
        if not targets or not config then
            return nil
        end
        local now = Workspace:GetServerTimeNow()
        local reach = config.ReachFromRange(tonumber(attr("ScanRange")) or 0)
        local zone = config.ZoneOfReach(reach)
        local bestId = nil
        local bestOrder = nil
        local bestRelative = nil
        for _, entry in ipairs(targets.All()) do
            local data = entry.Data
            if type(data) == "table" and data.Species and not data.Present and data.Id ~= nil then
                local rarity = GameData.SpeciesRarity[data.Species]
                local order = rarity and GameData.RarityIndex[rarity]
                if order and order >= state.scanMinOrder and config.Reachable(data, zone, reach) and data.T0 <= now and now <= config.AnimalEnd(data) then
                    local position = config.AnimalPos(data, now)
                    local relative = position - config.Origin
                    if math.abs(relative.X) <= config.LaneHalfWidth and (not bestOrder or order > bestOrder) then
                        bestId = data.Id
                        bestOrder = order
                        bestRelative = relative
                    end
                end
            end
        end
        if not bestId then
            return nil
        end
        return bestId, bestRelative.X, bestRelative.Z
    end

    local function currentOffset(animalId)
        local targets = modules.RangeTargets
        local config = modules.RangeConfig
        if not targets or not config then
            return nil
        end
        local entry = targets.Get(animalId)
        if not entry or type(entry.Data) ~= "table" then
            return nil
        end
        local position = config.AnimalPos(entry.Data, Workspace:GetServerTimeNow())
        local relative = position - config.Origin
        return relative.X, relative.Z
    end

    local function runScanJob(cancelled)
        local _, _, rootPart = getCharacter()
        if not rootPart then
            return
        end
        local animalId = pickScanTarget()
        if not animalId then
            return
        end
        if not insideDeck(rootPart.Position) then
            local stand = GameData.Range.Origin + Vector3.new(0, GameData.Inferred.StandHeight, GameData.Inferred.ScanStandZ)
            if not moveTo(stand, {cancelled = cancelled}) then
                return
            end
        end
        if cancelled() then
            return
        end
        local startedAt = os.clock()
        local okStart = callRemote("Range", "ScanStart")
        if not okStart then
            return
        end
        task.wait(GameData.Range.Grace + 0.05)
        if cancelled() then
            return
        end
        local offsetX, offsetZ = currentOffset(animalId)
        if not offsetX then
            local newId, newX, newZ = pickScanTarget()
            if not newId then
                return
            end
            animalId, offsetX, offsetZ = newId, newX, newZ
        end
        callRemote("Range", "ScanEnd", offsetX, offsetZ, Workspace:GetServerTimeNow(), animalId)
        local waitUntil = os.clock() + GameData.Range.RevealSeconds + 1
        while os.clock() < waitUntil and not cancelled() do
            if scanResult.at >= startedAt then
                break
            end
            task.wait(0.1)
        end
        task.wait(GameData.Range.Cooldown)
    end

    local actions = {}

    function actions.Streak()
        if attr("StreakReady") ~= true or not gate("Streak", 5) then
            return false
        end
        local ok = callRemote("Streak", "Claim")
        return ok
    end

    function actions.Advent()
        if attr("AdventReady") ~= true or not gate("Advent", 5) then
            return false
        end
        local ok = callRemote("Advent", "Open")
        return ok
    end

    function actions.Reward()
        if attr("RewardGroup") ~= true or attr("RewardClaimed") == true or not gate("Reward", 10) then
            return false
        end
        local ok = callRemote("Rewards", "Claim")
        return ok
    end

    function actions.TapBoost()
        if not tapOffer.id or os.clock() - tapOffer.at > tapOffer.duration then
            tapOffer.id = nil
            return false
        end
        local offerId = tapOffer.id
        tapOffer.id = nil
        local ok = callRemote("TapBoost", "Tap", offerId)
        return ok
    end

    function actions.Boosts()
        for _, key in ipairs(GameData.BoostKeys) do
            local owned = tonumber(attr("BoostItem_" .. key)) or 0
            local left = tonumber(attr("BoostLeft_" .. key)) or 0
            if owned > 0 and left <= 0 and gate("Boost:" .. key, 3) then
                local ok = callRemote("Boost", "Use", key)
                return ok
            end
        end
        return false
    end

    function actions.BuyScanner()
        local owned = tonumber(attr("ScannerOwned")) or tonumber(attr("ScannerTier")) or 1
        local nextTier = owned + 1
        local data = GameData.Scanner.Tiers[nextTier]
        if not data or not data.Cost then
            return false
        end
        local cash = tonumber(attr(GameData.Currency)) or 0
        if cash < data.Cost or not gate("BuyScanner", 1.5) then
            return false
        end
        local ok, result = callRemote("Scanner", "Buy", nextTier)
        return ok and result ~= false
    end

    function actions.EquipScanner()
        local owned = tonumber(attr("ScannerOwned")) or 1
        local equipped = tonumber(attr("ScannerTier")) or 1
        if owned <= equipped or not gate("EquipScanner", 3) then
            return false
        end
        local ok = callRemote("Scanner", "Equip", owned)
        return ok
    end

    function actions.Pets()
        local out = tonumber(attr("PetsOut")) or 0
        local maximum = tonumber(attr("PetMax")) or GameData.PetConfig.StartMaxOut
        if out >= maximum or not gate("PlaceBest", 5) then
            return false
        end
        local ok = callRemote("Pets", "PlaceBest")
        return ok
    end

    function actions.Sell()
        if state.sellKeepOrder <= 1 or not gate("Sell", 3) then
            return false
        end
        local ok, list = callRemote("Sell", "List")
        if not ok or type(list) ~= "table" then
            return false
        end
        local ids = {}
        for _, entry in ipairs(list) do
            if type(entry) == "table" and entry.Id ~= nil and not entry.Favorite then
                local order = GameData.RarityIndex[entry.Rarity]
                if order and order < state.sellKeepOrder then
                    table.insert(ids, entry.Id)
                end
            end
        end
        if #ids == 0 then
            return false
        end
        local okSell = callRemote("Sell", "Sell", ids)
        return okSell
    end

    function actions.Scan()
        if not modules.RangeTargets or not modules.RangeConfig then
            notifyOnce("scanmodules", "Auto Scan", "Game range modules could not be loaded")
            return false
        end
        return schedulerSubmit({owner = "AutoScan", priority = PRIORITY.AutoScan, target = "deck", timeout = 25, run = runScanJob})
    end

    local ProgressChain = {"Streak", "Advent", "Reward", "TapBoost", "Boosts", "Scan", "Pets", "Sell", "BuyScanner", "EquipScanner"}
    local PurchaseActions = {BuyScanner = true}

    local function progressTick()
        for _, name in ipairs(ProgressChain) do
            local okAction, acted = pcall(actions[name])
            if okAction and acted and PurchaseActions[name] then
                break
            end
        end
    end

    local function markDirty()
        statistics.dirty = true
    end

    local function clearStatConnections()
        for _, connection in ipairs(statConnections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(statConnections)
    end

    local function hookStat(child)
        if child:IsA("ValueBase") then
            table.insert(statConnections, child.Changed:Connect(markDirty))
        end
    end

    local function rebuildStatListeners()
        local folder = localPlayer:FindFirstChild("leaderstats")
        if folder == statistics.folder then
            return
        end
        clearStatConnections()
        statistics.folder = folder
        markDirty()
        if not folder then
            return
        end
        for _, child in ipairs(folder:GetChildren()) do
            hookStat(child)
        end
        table.insert(statConnections, folder.ChildAdded:Connect(function(child)
            hookStat(child)
            markDirty()
        end))
        table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
    end

    local function valueText(value)
        local kind = type(value)
        if kind == "number" then
            return formatNumber(value)
        elseif kind == "string" or kind == "boolean" then
            return tostring(value)
        end
        return typeof(value)
    end

    local function buildLeaderstatsText()
        local folder = localPlayer:FindFirstChild("leaderstats")
        if not folder then
            return "No data"
        end
        local entries = {}
        for _, child in ipairs(folder:GetChildren()) do
            local text = child.ClassName
            if child:IsA("ValueBase") then
                local ok, raw = pcall(function()
                    return child.Value
                end)
                if ok then
                    text = valueText(raw)
                end
            end
            table.insert(entries, {name = child.Name, line = child.Name .. ": " .. text})
        end
        if #entries == 0 then
            return "No data"
        end
        table.sort(entries, function(a, b)
            return a.name < b.name
        end)
        local lines = {}
        for _, entry in ipairs(entries) do
            table.insert(lines, entry.line)
        end
        return table.concat(lines, "\n")
    end

    local function buildAttributesText()
        local attributes = localPlayer:GetAttributes()
        local entries = {}
        for name, value in pairs(attributes) do
            table.insert(entries, {name = name, line = name .. ": " .. valueText(value)})
        end
        if #entries == 0 then
            return "No data"
        end
        table.sort(entries, function(a, b)
            return a.name < b.name
        end)
        local lines = {}
        for _, entry in ipairs(entries) do
            table.insert(lines, entry.line)
        end
        return table.concat(lines, "\n")
    end

    local function buildGoalText()
        local cash = tonumber(attr(GameData.Currency)) or 0
        local lines = {}
        local owned = tonumber(attr("ScannerOwned")) or tonumber(attr("ScannerTier")) or 1
        local nextScanner = GameData.Scanner.Tiers[owned + 1]
        if nextScanner and nextScanner.Cost then
            table.insert(lines, "Scanner: " .. nextScanner.Name .. " costs " .. formatNumber(nextScanner.Cost) .. ", have " .. formatNumber(cash) .. ", remaining " .. formatNumber(math.max(nextScanner.Cost - cash, 0)))
        else
            table.insert(lines, "Scanner: all tiers owned")
        end
        local range = tonumber(attr("ScanRange")) or 0
        local zoneIndex, threshold = GameData.NextZoneRange(range)
        if zoneIndex then
            local zone = GameData.Zones[zoneIndex]
            table.insert(lines, "Zone: " .. (zone and zone.Name or "?") .. " needs range " .. formatNumber(threshold) .. ", have " .. formatNumber(range) .. ", remaining " .. formatNumber(threshold - range))
        else
            table.insert(lines, "Zone: all zone ranges reached")
        end
        local petMax = tonumber(attr("PetMax")) or GameData.PetConfig.StartMaxOut
        local nextSlot = nil
        for _, entry in ipairs(GameData.PetSlots) do
            if entry.Count == petMax + 1 then
                nextSlot = entry
            end
        end
        if nextSlot and nextSlot.Cost then
            table.insert(lines, "Pet slot " .. nextSlot.Count .. " costs " .. formatNumber(nextSlot.Cost) .. ", have " .. formatNumber(cash) .. ", remaining " .. formatNumber(math.max(nextSlot.Cost - cash, 0)))
        else
            table.insert(lines, "Pet slots: maximum reached")
        end
        local trainerLevel = tonumber(attr("TrainerLevel")) or 1
        local nextTrainer = GameData.Trainer[trainerLevel + 1]
        if nextTrainer then
            table.insert(lines, "Trainer: " .. nextTrainer.Name .. " costs " .. formatNumber(nextTrainer.Cost) .. ", have " .. formatNumber(cash) .. ", remaining " .. formatNumber(math.max(nextTrainer.Cost - cash, 0)))
        else
            table.insert(lines, "Trainer: maximum level")
        end
        return table.concat(lines, "\n")
    end

    local function registerToggle(object)
        table.insert(toggleObjects, object)
        return object
    end

    local function debounced(key, fn)
        return function()
            if not gate("button:" .. key, 0.6) then
                return
            end
            local ok = pcall(fn)
            if not ok then
                notify("Error", key .. " failed")
            end
        end
    end

    local function confirm(title, message, fn)
        pcall(function()
            Gui:ConfirmationAction({Title = title, Message = message, ConfirmText = "Confirm", CancelText = "Cancel", OnConfirm = fn, OnCancel = function() end})
        end)
    end

    local rarityOptions = {}
    for _, name in ipairs(GameData.RarityOrder) do
        table.insert(rarityOptions, name)
    end

    local function resolveRemotes()
        local folder = resolve(ReplicatedStorage, "Remotes")
        if not folder then
            folder = ReplicatedStorage:WaitForChild("Remotes", 10)
        end
        local found = 0
        local missing = {}
        for name in pairs(RemoteSchema) do
            local remote = folder and folder:FindFirstChild(name)
            if remote and (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") or remote:IsA("UnreliableRemoteEvent")) then
                remotes[name] = remote
                found = found + 1
            else
                table.insert(missing, name)
            end
        end
        table.sort(missing)
        local total = found + #missing
        local text = found .. " of " .. total .. " remotes found."
        if #missing > 0 then
            local names = {}
            for index = 1, math.min(3, #missing) do
                table.insert(names, missing[index])
            end
            text = text .. " Missing: " .. table.concat(names, ", ")
        end
        notify("Startup Check", text)
    end

    local function connectSignals()
        local rangeRemote = remotes.Range
        if rangeRemote and rangeRemote:IsA("RemoteEvent") then
            table.insert(connections, rangeRemote.OnClientEvent:Connect(function(eventName)
                if eventName == "Reveal" or eventName == "Missed" or eventName == "Misprint" or eventName == "Denied" then
                    scanResult.name = eventName
                    scanResult.at = os.clock()
                end
            end))
        end
        local tapRemote = remotes.TapBoost
        if tapRemote and tapRemote:IsA("RemoteEvent") then
            table.insert(connections, tapRemote.OnClientEvent:Connect(function(eventName, offerId, duration)
                if eventName == "Offer" and type(offerId) == "number" then
                    tapOffer.id = offerId
                    tapOffer.at = os.clock()
                    tapOffer.duration = tonumber(duration) or 4
                elseif eventName == "Hide" then
                    tapOffer.id = nil
                end
            end))
        end
    end

    local function onInputBegan(input, processed)
        if processed or not state.clickDestination then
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
        if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight or result.Position.Magnitude > GameData.Inferred.MapLimit + GameData.Range.Origin.Z then
            if gate("noDestination", 3) then
                notify("Click Destination", "No valid destination")
            end
            return
        end
        local lift = humanoid.HipHeight + rootPart.Size.Y / 2
        local destination = result.Position + Vector3.new(0, lift, 0)
        showMarker(destination)
        schedulerSubmit({owner = "ManualClick", priority = PRIORITY.ManualClick, target = "click", timeout = state.moveTimeout + 8, run = function(cancelled)
            moveTo(destination, {cancelled = cancelled})
            hideMarker()
        end})
    end

    local function cancelManualMovement()
        schedulerRemoveOwner("ManualClick")
        schedulerRemoveOwner("MoveToSelected")
        local current = scheduler.current
        if current and (current.owner == "ManualClick" or current.owner == "MoveToSelected") then
            movement.token = movement.token + 1
        end
        hideMarker()
    end

    loadClientModules()
    resolveRemotes()
    connectSignals()

    localPlayer:WaitForChild("leaderstats", 5)
    rebuildStatListeners()
    table.insert(connections, localPlayer.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then
            rebuildStatListeners()
        end
    end))
    table.insert(connections, localPlayer.AttributeChanged:Connect(markDirty))
    table.insert(connections, localPlayer.CharacterAdded:Connect(function()
        scheduler.origin = nil
        scheduler.idleSince = nil
        controller.original = nil
        cancelTween()
        hideMarker()
    end))
    table.insert(connections, UserInputService.InputBegan:Connect(onInputBegan))

    local statisticsTab = Window:CreateTab("Statistics", TabIcon)
    local farmTab = Window:CreateTab("Auto Farm", TabIcon)
    local progressTab = Window:CreateTab("Rebirth and Progress", TabIcon)
    local shopTab = Window:CreateTab("Shop and Pets", TabIcon)
    local teleportTab = Window:CreateTab("Teleport", TabIcon)
    local utilsTab = Window:CreateTab("Utils", TabIcon)
    local experimentalTab = Window:CreateTab("Experimental", TabIcon)

    statisticsTab:CreateSection({Name = "Live Data", Description = "Read-only view of leaderstats and player attributes"})
    local _, _, _, leaderController = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
    local _, _, _, attributeController = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
    paragraphs.leaderstats = leaderController
    paragraphs.attributes = attributeController

    setLoop("StatisticsRefresh", true, function()
        return 0.75
    end, function()
        if not statistics.dirty then
            return
        end
        statistics.dirty = false
        setParagraph(paragraphs.leaderstats, buildLeaderstatsText())
        setParagraph(paragraphs.attributes, buildAttributesText())
    end)

    setLoop("MovementScheduler", true, function()
        return 0.1
    end, schedulerTick)

    setLoop("CharacterController", true, function()
        return 0.25
    end, controllerApply)

    farmTab:CreateSection({Name = "Scanning", Description = "Scans animals in the lane from the scan deck"})
    farmTab:CreateDropdown({
        Name = "Minimum Rarity",
        Description = "Auto Scan only targets animals at or above this rarity. Unknown rarity is skipped.",
        Options = rarityOptions,
        CurrentOption = rarityOptions[1],
        MultipleOptions = false,
        Flag = FlagPrefix .. "ScanMinRarity",
        Callback = function(option)
            local name = firstOption(option)
            if name and GameData.RarityIndex[name] then
                state.scanMinOrder = GameData.RarityIndex[name]
            end
        end
    })
    farmTab:CreateSlider({
        Name = "Scan Delay",
        Description = "Seconds between scan jobs. Never below the game scan cooldown.",
        Range = {GameData.Range.Cooldown, 10},
        Increment = 0.1,
        CurrentValue = 1,
        Suffix = "s",
        Flag = FlagPrefix .. "ScanDelay",
        Callback = function(value)
            state.scanDelay = value
        end
    })
    local autoScan = registerToggle(farmTab:CreateToggle({
        Name = "Auto Scan",
        Description = "Moves to the scan deck, starts a scan and ends it on the best animal. Server validation is unverified, so it may be rejected.",
        Flag = FlagPrefix .. "AutoScan",
        CurrentValue = false,
        Callback = function(enabled)
            if not enabled then
                schedulerRemoveOwner("AutoScan")
            end
            setLoop("AutoScan", enabled, function()
                return math.max(state.scanDelay, GameData.Range.Cooldown)
            end, actions.Scan)
        end
    }))
    farmTab:CreateSection({Name = "Boosts", Description = "Remote-only boost helpers"})
    local autoTap = registerToggle(farmTab:CreateToggle({
        Name = "Auto Tap Boost",
        Description = "Taps the tap boost offer when the server shows one.",
        Flag = FlagPrefix .. "AutoTap",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoTap", enabled, function()
                return loopInterval(0.25, "TapBoost")
            end, actions.TapBoost)
        end
    }))
    local autoBoosts = registerToggle(farmTab:CreateToggle({
        Name = "Auto Use Boosts",
        Description = "Uses owned Cash2x and Training2x boosts when none is active.",
        Flag = FlagPrefix .. "AutoBoosts",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoBoosts", enabled, function()
                return loopInterval(3, "Boost")
            end, actions.Boosts)
        end
    }))

    progressTab:CreateSection({Name = "Master", Description = "Follows the full progress chain"})
    progressTab:CreateSlider({
        Name = "Progress Delay",
        Description = "Seconds between Auto Progress ticks. At most one purchase per tick.",
        Range = {1, 10},
        Increment = 0.5,
        CurrentValue = 2,
        Suffix = "s",
        Flag = FlagPrefix .. "ProgressDelay",
        Callback = function(value)
            state.progressDelay = value
        end
    })
    local autoProgress = registerToggle(progressTab:CreateToggle({
        Name = "Auto Progress",
        Description = "Claims rewards, uses boosts, scans, places pets, sells below the keep rarity, buys and equips scanners in that order.",
        Flag = FlagPrefix .. "AutoProgress",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoProgress", enabled, function()
                return state.progressDelay
            end, progressTick)
        end
    }))
    progressTab:CreateSection({Name = "Individual", Description = "Each automation can also run on its own"})
    local autoStreak = registerToggle(progressTab:CreateToggle({
        Name = "Auto Claim Streak",
        Description = "Claims the daily streak when StreakReady is true.",
        Flag = FlagPrefix .. "AutoStreak",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoStreak", enabled, function()
                return loopInterval(5, "Streak")
            end, actions.Streak)
        end
    }))
    local autoAdvent = registerToggle(progressTab:CreateToggle({
        Name = "Auto Open Advent",
        Description = "Opens the advent present when AdventReady is true.",
        Flag = FlagPrefix .. "AutoAdvent",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoAdvent", enabled, function()
                return loopInterval(5, "Advent")
            end, actions.Advent)
        end
    }))
    local autoReward = registerToggle(progressTab:CreateToggle({
        Name = "Auto Claim Group Reward",
        Description = "Claims the group reward when RewardGroup is true and it is not claimed yet.",
        Flag = FlagPrefix .. "AutoReward",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoReward", enabled, function()
                return loopInterval(10, "Rewards")
            end, actions.Reward)
        end
    }))
    local autoBuyScanner = registerToggle(progressTab:CreateToggle({
        Name = "Auto Buy Scanner",
        Description = "Buys the next scanner tier when cash covers its cost from game data.",
        Flag = FlagPrefix .. "AutoBuyScanner",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoBuyScanner", enabled, function()
                return loopInterval(2, "Scanner")
            end, actions.BuyScanner)
        end
    }))
    local autoEquipScanner = registerToggle(progressTab:CreateToggle({
        Name = "Auto Equip Best Scanner",
        Description = "Equips the highest owned scanner tier.",
        Flag = FlagPrefix .. "AutoEquipScanner",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoEquipScanner", enabled, function()
                return loopInterval(3, "Scanner")
            end, actions.EquipScanner)
        end
    }))
    progressTab:CreateSection({Name = "Next Goal", Description = "Computed from game data and live attributes"})
    local _, _, _, goalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
    paragraphs.goal = goalController
    setLoop("NextGoal", true, function()
        return 1
    end, function()
        setParagraph(paragraphs.goal, buildGoalText())
    end)

    shopTab:CreateSection({Name = "Pets", Description = "Pet placement helpers"})
    local autoPets = registerToggle(shopTab:CreateToggle({
        Name = "Auto Place Best Pets",
        Description = "Places the best pets when PetsOut is below PetMax.",
        Flag = FlagPrefix .. "AutoPets",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoPets", enabled, function()
                return loopInterval(5, "Pets")
            end, actions.Pets)
        end
    }))
    shopTab:CreateButton({
        Name = "Place Best Pets",
        Description = "Asks the server to place your best pets now.",
        Interact = "Place",
        Callback = debounced("PlaceBest", function()
            callRemote("Pets", "PlaceBest")
        end)
    })
    shopTab:CreateButton({
        Name = "Sync Pets",
        Description = "Requests a pet state sync from the server.",
        Interact = "Sync",
        Callback = debounced("SyncPets", function()
            callRemote("Pets", "Sync")
        end)
    })
    shopTab:CreateSection({Name = "Selling", Description = "Only unplaced, non-favorite entries returned by the sell list are sold"})
    shopTab:CreateDropdown({
        Name = "Minimum Rarity",
        Description = "Entries at or above this rarity are kept. Entries below it are sold. Lowest rarity sells nothing. Unknown rarity is skipped.",
        Options = rarityOptions,
        CurrentOption = rarityOptions[1],
        MultipleOptions = false,
        Flag = FlagPrefix .. "SellKeepRarity",
        Callback = function(option)
            local name = firstOption(option)
            if name and GameData.RarityIndex[name] then
                state.sellKeepOrder = GameData.RarityIndex[name]
            end
        end
    })
    shopTab:CreateSlider({
        Name = "Sell Delay",
        Description = "Seconds between auto sell passes.",
        Range = {5, 120},
        Increment = 1,
        CurrentValue = 15,
        Suffix = "s",
        Flag = FlagPrefix .. "SellDelay",
        Callback = function(value)
            state.sellDelay = value
        end
    })
    local autoSell = registerToggle(shopTab:CreateToggle({
        Name = "Auto Sell",
        Description = "Sells entries below the keep rarity. Does nothing while the keep rarity is the lowest.",
        Flag = FlagPrefix .. "AutoSell",
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoSell", enabled, function()
                return loopInterval(state.sellDelay, "Sell")
            end, actions.Sell)
        end
    }))
    shopTab:CreateButton({
        Name = "Sell Now",
        Description = "Sells entries below the keep rarity once. This is irreversible.",
        Interact = "Sell",
        Callback = function()
            confirm("Sell Pets", "Sell all non-favorite entries below the selected keep rarity?", debounced("SellNow", function()
                actions.Sell()
            end))
        end
    })
    shopTab:CreateSection({Name = "Scanner", Description = "Scanner shop helpers"})
    shopTab:CreateButton({
        Name = "Buy Next Scanner",
        Description = "Buys the next scanner tier if cash covers its cost.",
        Interact = "Buy",
        Callback = function()
            confirm("Buy Scanner", "Spend cash on the next scanner tier?", debounced("BuyScannerNow", function()
                actions.BuyScanner()
            end))
        end
    })
    shopTab:CreateButton({
        Name = "Equip Best Scanner",
        Description = "Equips the highest owned scanner tier.",
        Interact = "Equip",
        Callback = debounced("EquipScannerNow", function()
            actions.EquipScanner()
        end)
    })
    shopTab:CreateButton({
        Name = "Toggle Lucky Print",
        Description = "Sends the lucky print toggle used by the game boost bar.",
        Interact = "Toggle",
        Callback = debounced("LuckyToggle", function()
            callRemote("Boost", "LuckyToggle")
        end)
    })

    teleportTab:CreateSection({Name = "Movement", Description = "All movement goes through the movement engine"})
    teleportTab:CreateDropdown({
        Name = "Movement Method",
        Description = "How the character moves to a destination.",
        Options = {"Teleport", "Tween", "Click To Move"},
        CurrentOption = "Teleport",
        MultipleOptions = false,
        Flag = FlagPrefix .. "MoveMethod",
        Callback = function(option)
            local name = firstOption(option)
            if name == "Teleport" or name == "Tween" or name == "Click To Move" then
                state.movementMethod = name
            end
        end
    })
    teleportTab:CreateDropdown({
        Name = "Teleport Target",
        Description = "Verified or derived location used by Move To Selected.",
        Options = locationNames(),
        CurrentOption = "Scanner Shop",
        MultipleOptions = false,
        Flag = FlagPrefix .. "MoveTarget",
        Callback = function(option)
            local name = firstOption(option)
            if name then
                state.teleportTarget = name
            end
        end
    })
    teleportTab:CreateToggle({
        Name = "Click Destination",
        Description = "When on, the next click or tap sets a destination. Off by default so game clicks are never hijacked.",
        Flag = FlagPrefix .. "ClickDestination",
        CurrentValue = false,
        Callback = function(enabled)
            state.clickDestination = enabled
            if not enabled then
                schedulerRemoveOwner("ManualClick")
                hideMarker()
            end
        end
    })
    teleportTab:CreateToggle({
        Name = "Show Destination Marker",
        Description = "Shows a small marker at the clicked destination.",
        Flag = FlagPrefix .. "ShowMarker",
        CurrentValue = true,
        Callback = function(enabled)
            state.showMarker = enabled
            if not enabled then
                hideMarker()
            end
        end
    })
    teleportTab:CreateToggle({
        Name = "Use Pathfinding",
        Description = "Uses pathfinding waypoints for the Click To Move method only.",
        Flag = FlagPrefix .. "UsePathfinding",
        CurrentValue = false,
        Callback = function(enabled)
            state.usePathfinding = enabled
        end
    })
    teleportTab:CreateSlider({
        Name = "Tween Speed",
        Description = "Studs per second for the Tween method. Limits follow the game scan speed range.",
        Range = {GameData.Range.Scan.MinSpeed, GameData.Range.Scan.MaxSpeed},
        Increment = 5,
        CurrentValue = 165,
        Suffix = " studs/s",
        Flag = FlagPrefix .. "TweenSpeed",
        Callback = function(value)
            state.tweenSpeed = value
        end
    })
    teleportTab:CreateSlider({
        Name = "Arrival Distance",
        Description = "How close counts as arrived.",
        Range = {2, 20},
        Increment = 1,
        CurrentValue = 4,
        Suffix = " studs",
        Flag = FlagPrefix .. "ArrivalDistance",
        Callback = function(value)
            state.arrivalDistance = value
        end
    })
    teleportTab:CreateSlider({
        Name = "Move Timeout",
        Description = "Seconds before a Click To Move attempt falls back to Tween.",
        Range = {3, 30},
        Increment = 1,
        CurrentValue = 12,
        Suffix = "s",
        Flag = FlagPrefix .. "MoveTimeout",
        Callback = function(value)
            state.moveTimeout = value
        end
    })
    teleportTab:CreateButton({
        Name = "Move To Selected",
        Description = "Moves to the selected target with the selected movement method as a normal movement job.",
        Interact = "Move",
        Callback = debounced("MoveToSelected", function()
            local position = locationPosition(state.teleportTarget)
            if not position then
                notify("Teleport", "Target position is not available")
                return
            end
            showMarker(position)
            schedulerSubmit({owner = "MoveToSelected", priority = PRIORITY.MoveToSelected, target = state.teleportTarget, timeout = state.moveTimeout + 8, run = function(cancelled)
                moveTo(position, {cancelled = cancelled})
                hideMarker()
            end})
        end)
    })
    teleportTab:CreateButton({
        Name = "Cancel Movement",
        Description = "Cancels only manual click and Move To Selected movement.",
        Interact = "Cancel",
        Callback = cancelManualMovement
    })

    utilsTab:CreateSection({Name = "Utility", Description = "Quality of life tools"})
    local antiAfk = registerToggle(utilsTab:CreateToggle({
        Name = "Anti AFK",
        Description = "Prevents the idle kick using VirtualUser when the executor provides it.",
        Flag = FlagPrefix .. "AntiAfk",
        CurrentValue = false,
        Callback = function(enabled)
            if idleConn then
                pcall(function()
                    idleConn:Disconnect()
                end)
                idleConn = nil
            end
            if enabled then
                local okService, virtualUser = pcall(function()
                    return game:GetService("VirtualUser")
                end)
                if okService and virtualUser then
                    idleConn = localPlayer.Idled:Connect(function()
                        pcall(function()
                            virtualUser:CaptureController()
                            virtualUser:ClickButton2(Vector2.new(0, 0))
                        end)
                    end)
                else
                    notifyOnce("novirtualuser", "Anti AFK", "VirtualUser is not available")
                end
            end
        end
    }))
    utilsTab:CreateSlider({
        Name = "Walk Speed",
        Description = "Walk speed applied by the character controller while the toggle is on.",
        Range = {16, 120},
        Increment = 1,
        CurrentValue = 16,
        Suffix = "",
        Flag = FlagPrefix .. "WalkSpeedValue",
        Callback = function(value)
            state.walkSpeed = value
            if controller.requests.WalkSpeed then
                controller.requests.WalkSpeed = value
            end
        end
    })
    local walkSpeedToggle = registerToggle(utilsTab:CreateToggle({
        Name = "Walk Speed Override",
        Description = "Registers the Walk Speed value with the character controller. The original speed is restored when off.",
        Flag = FlagPrefix .. "WalkSpeedToggle",
        CurrentValue = false,
        Callback = function(enabled)
            if enabled then
                controller.requests.WalkSpeed = state.walkSpeed
            else
                controller.requests.WalkSpeed = nil
            end
        end
    }))
    utilsTab:CreateButton({
        Name = "Stop All Automation",
        Description = "Turns off every automation toggle, clears movement jobs and releases character overrides.",
        Interact = "Stop",
        Callback = function()
            for _, object in ipairs(toggleObjects) do
                setObject(object, false)
            end
            for name in pairs(generation) do
                if name ~= "StatisticsRefresh" and name ~= "MovementScheduler" and name ~= "CharacterController" and name ~= "NextGoal" then
                    generation[name] = generation[name] + 1
                end
            end
            schedulerClear()
            table.clear(controller.requests)
            hideMarker()
            notify("Automation", "All automation stopped")
        end
    })

    experimentalTab:CreateSection({Name = "Unverified", Description = "Warning: these rely on remotes whose parameters are not fully verified, so they only notify"})
    local function unverifiedToggle(name, description, flag)
        return registerToggle(experimentalTab:CreateToggle({
            Name = name,
            Description = description,
            Flag = FlagPrefix .. flag,
            CurrentValue = false,
            Callback = function(enabled)
                if enabled then
                    notify(name, "Unverified: needs more data")
                end
            end
        }))
    end
    unverifiedToggle("Auto Claim Quests", "Warning: quest claim id is unresolved in the files. Notify only.", "AutoQuests")
    unverifiedToggle("Auto Claim Index Rewards", "Warning: index reward ids and return layout are unresolved. Notify only.", "AutoIndex")
    unverifiedToggle("Auto Upgrade Trainer", "Warning: no remote for trainer upgrades was found. Notify only.", "AutoTrainer")
    unverifiedToggle("Auto Buy Pet Slot", "Warning: no remote for pet slot upgrades was found. Notify only.", "AutoPetSlot")
    unverifiedToggle("Auto Training", "Warning: training is driven by the Training attribute and no remote was found. Notify only.", "AutoTraining")

    return {
        Tabs = {statisticsTab, farmTab, progressTab, shopTab, teleportTab, utilsTab, experimentalTab},
        Unload = function()
            unloaded = true
            for name in pairs(generation) do
                generation[name] = generation[name] + 1
            end
            for _, connection in ipairs(connections) do
                pcall(function()
                    connection:Disconnect()
                end)
            end
            table.clear(connections)
            clearStatConnections()
            if idleConn then
                pcall(function()
                    idleConn:Disconnect()
                end)
                idleConn = nil
            end
            schedulerClear()
            movement.token = movement.token + 1
            cancelTween()
            table.clear(controller.requests)
            controllerApply()
            if markerPart then
                pcall(function()
                    markerPart:Destroy()
                end)
                markerPart = nil
            end
        end
    }
end

return Framework