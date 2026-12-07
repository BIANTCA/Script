local Framework = {}
local PREFIX = "RS_"
local _controller = nil

function Framework.AddScript(Window, Gui)
    if _controller then return _controller end

    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualUser = game:GetService("VirtualUser")
    local LocalPlayer = Players.LocalPlayer

    local connections = {}
    local generation = {}
    local toggles = {}
    local state = {
        SelectedEgg = "Egg1",
        HatchAmount = 1,
        PlaytimeIndex = 0,
        StatisticsDirty = true,
        CurrentLeaderstats = nil,
    }

    local loopDelay = 1.0
    local walkSpeed, jumpPower = 16, 50
    local movementReady, movementTouched = false, false

    local GameData = {
        Abbreviations = {
            Suffixes = {
                "K", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N",
                "De", "UDe", "DDe", "TDe", "QdDe", "QnDe", "SxDe", "SpDe", "ODe", "NDe",
                "Vg", "UVg", "DVg", "TVg", "QdVg", "QnVg", "SxVg", "SpVg", "OVg", "NVg",
                "Tg", "UTg", "DTg", "TTg", "QdTg", "QnTg", "SxTg", "SpTg", "OTg", "NTg",
                "qg", "Uqg", "Dqg", "Tqg", "Qdqg", "Qnqg", "Sxqg", "Spqg", "Oqg", "Nqg",
                "Qg", "UQg", "DQg", "TQg", "QdQg", "QnQg", "SxQg", "SpQg", "OQg", "NQg",
                "sg", "Usg", "Dsg", "Tsg", "Qdsg", "Qnsg", "Sxsg", "Spsg", "Osg", "Nsg",
                "Sg", "USg", "DSg", "TSg", "QdSg", "QnSg", "SxSg", "SpSg", "OSg", "NSg",
                "Og", "UOg", "DOg", "TOg", "QdOg", "QnOg", "SxOg", "SpOg", "OOg", "NOg",
                "Ng", "UNg", "DNg", "TNg", "QdNg", "QnNg", "SxNg", "SpNg", "ONg", "NNg",
                "Ce",
            },
        },
        Clans = {
            CreateCost = 250000,
            CreateMinRebirths = 10,
            MaxMembers = 20,
            Points = {Rebirths = 1, BossKills = 25, MaxPerPlayerWeek = 50000},
            WeeklyRewards = {{1, 500000}, {3, 300000}, {10, 150000}},
            Emblems = {"clan_flame", "clan_skull", "clan_star", "clan_crown", "clan_lightning", "clan_snowflake", "clan_moon", "clan_scythe"},
            EmblemColors = {
                clan_flame = Color3.fromRGB(255, 120, 50),
                clan_skull = Color3.fromRGB(200, 200, 210),
                clan_star = Color3.fromRGB(255, 210, 60),
                clan_crown = Color3.fromRGB(255, 190, 40),
                clan_lightning = Color3.fromRGB(120, 200, 255),
                clan_snowflake = Color3.fromRGB(170, 230, 255),
                clan_moon = Color3.fromRGB(180, 140, 255),
                clan_scythe = Color3.fromRGB(120, 255, 170),
            },
            EmblemGlyph = {
                clan_flame = "\240\159\148\165",
                clan_skull = "\240\159\146\128",
                clan_star = "\226\173\144",
                clan_crown = "\240\159\145\145",
                clan_lightning = "\226\154\161",
                clan_snowflake = "\226\157\132\239\184\143",
                clan_moon = "\240\159\140\153",
                clan_scythe = "\226\154\148\239\184\143",
            },
            EmblemStyles = {
                {Id = "Gold", Name = "Gold", Colors = {Color3.fromRGB(255, 240, 120), Color3.fromRGB(255, 150, 0)}},
                {Id = "Rainbow", Name = "Rainbow", Rainbow = true},
                {Id = "Galaxy", Name = "Galaxy", Colors = {Color3.fromRGB(110, 210, 255), Color3.fromRGB(150, 60, 255), Color3.fromRGB(255, 90, 210)}},
            },
            TagColors = {
                {Id = "Gold", Name = "Gold", Colors = {Color3.fromRGB(255, 245, 150), Color3.fromRGB(255, 170, 0)}},
                {Id = "Ice", Name = "Ice", Colors = {Color3.fromRGB(235, 250, 255), Color3.fromRGB(90, 190, 255)}},
                {Id = "Lava", Name = "Lava", Colors = {Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 60, 20)}},
                {Id = "Toxic", Name = "Toxic", Colors = {Color3.fromRGB(220, 255, 120), Color3.fromRGB(40, 200, 60)}},
                {Id = "Galaxy", Name = "Galaxy", Colors = {Color3.fromRGB(120, 220, 255), Color3.fromRGB(170, 80, 255), Color3.fromRGB(255, 100, 220)}},
                {Id = "Rainbow", Name = "Rainbow", Rainbow = true},
            },
        },
        Eggs = {
            Egg1 = {Name = "Animal Egg", Cost = 250, Rebirths = 0, Order = 1},
            Egg2 = {Name = "Farm Egg", Cost = 1000, Rebirths = 0, Order = 2},
            Egg3 = {Name = "Grave Egg", Cost = 2500, Rebirths = 0, Order = 3},
            Egg4 = {Name = "Dump Egg", Cost = 10000, Rebirths = 25, Order = 4},
            Egg5 = {Name = "Central Ground Egg", Cost = 25000, Rebirths = 25, Order = 5},
            DesertEgg = {Name = "Desert Egg", Cost = 50000, Rebirths = 2500, World = "Area5", Order = 6},
            OceanEgg = {Name = "Ocean Egg", Cost = 120000, Rebirths = 10000, World = "Area6", Order = 7},
            SpaceEgg = {Name = "Space Egg", Cost = 300000, Rebirths = 40000, World = "Area7", Order = 8},
        },
        GemWeights = {
            {Rarity = "Huge", Chance = 2},
            {Rarity = "Mythic", Chance = 10},
            {Rarity = "Legendary", Chance = 20},
            {Rarity = "Epic", Chance = 50},
            {Rarity = "Rare", Chance = 100},
            {Rarity = "Uncommon", Chance = 300},
            {Rarity = "Common", Chance = 600},
        },
        RobuxWeights = {
            {Rarity = "Mythic", Chance = 10},
            {Rarity = "Legendary", Chance = 20},
            {Rarity = "Epic", Chance = 50},
            {Rarity = "Rare", Chance = 100},
            {Rarity = "Uncommon", Chance = 300},
            {Rarity = "Common", Chance = 600},
        },
        MaxHatchAmount = 3,
        HugeChance = 0.1,
        HugePets = {"HugeReindeerPet", "HugePhoenixChickPet", "HugePrismOwlPet", "HugeStormEaglePet", "HugeSlimeKingPet", "HugeKingLionPet"},
        LimitedPeriodHours = 168,
        LimitedAnchorDay = 4,
        LimitedRotation = {"RoyalEgg", "WinterEgg", "CrystalEgg", "ToxicEgg", "StormEgg", "LavaEgg"},
        LimitedEggs = {
            WinterEgg = {Name = "Winter Egg", Cost = 750000},
            LavaEgg = {Name = "Lava Egg", Cost = 2000000},
            CrystalEgg = {Name = "Crystal Egg", Cost = 2500000},
            StormEgg = {Name = "Storm Egg", Cost = 1250000},
            ToxicEgg = {Name = "Toxic Egg", Cost = 1500000},
            RoyalEgg = {Name = "Royal Egg", Cost = 3000000},
        },
        Events = {
            Winter = {
                Season = 2026,
                Start = {2026, 12, 1},
                End = {2027, 1, 7},
                Quest = {Kills = 10, PlayMinutes = 120},
                Reward = {Pet = "DiamondBunny", Badge = 488083576148172, GemsIfOwned = 500000},
            },
        },
        Gamepasses = {
            TripleHatch = {Id = 842801060, BuyId = 2104234728, Name = "3 Open Eggs"},
            FastSwing = {Id = 1572553603, Name = "Fast Swing"},
            Strength2x = {Id = 1574828903, Name = "2x Strength"},
            Speed2x = {Id = 1574059198, Name = "2x Speed", WalkSpeed = 24},
            Equip2 = {Id = 1572895500, Name = "+2 Equip Pets", ExtraEquip = 2},
            AutoRebirth = {Id = 1574277213, Name = "Auto Rebirth"},
            Gems2x = {Id = 1574727224, Name = "2x Gems"},
            Storage50 = {Id = 1573393527, Name = "+50 Pet Storage", ExtraStorage = 50},
            Storage100 = {Id = 1572597671, Name = "+100 Pet Storage", ExtraStorage = 100},
            VIP = {Id = 2088224801, Name = "VIP", Strength = 1.5, Gems = 1.5},
            AutoHatch = {Id = 2088062786, Name = "Auto Hatch"},
            Lucky = {Id = 2088836787, Name = "Lucky", Luck = 0.25},
            SuperLucky = {Id = 2089004768, Name = "Super Lucky", Luck = 0.6},
            MagicEggs = {Id = 2088452768, Name = "Magic Eggs", HugeMult = 2},
            Equip4 = {Id = 2088596805, Name = "+4 Equip Pets", ExtraEquip = 4},
            Storage250 = {Id = 2088590756, Name = "+250 Pet Storage", ExtraStorage = 250},
        },
        Gifts = {
            Products = {[4] = 3738183820, [6] = 3738183856, [8] = 3738183892, [9] = 3738183930, [12] = 3738183954, [17] = 3738184000, [10] = 0, [320] = 0, [79] = 0, [99] = 0, [149] = 0, [199] = 0, [249] = 0, [299] = 0, [349] = 0, [399] = 0, [499] = 0},
            PassPrices = {
                FastSwing = 4, Speed2x = 4, Lucky = 6, Gems2x = 6, Strength2x = 6, Equip2 = 6, Storage100 = 6,
                AutoHatch = 8, Equip4 = 8, Storage50 = 8, Storage250 = 8, MagicEggs = 9, SuperLucky = 9,
                AutoRebirth = 9, VIP = 12, TripleHatch = 17,
            },
        },
        Leaderboards = {
            Stores = {
                Strength = "WS_Board_TotalStrength_v4log",
                Rebirth = "WS_Board_Rebirths_v3",
                Kills = "WS_Board_Kills_v3",
                Playtime = "WS_Board_Playtime_v3",
            },
            Sanity = {
                MaxRebirths = 3000000, MaxGems = 100000000000000, MaxKills = 5000000,
                MaxStrength = 1e30, MaxTotalStrength = 1e60, MaxPlaytime = 32000000,
            },
            WeeksBack = 4,
            WeeklyStats = {
                WeeklyStrength = {Base = "Strength", Prefix = "WS_Weekly_Strength_", Counter = "StrengthGained", Label = "Strength", Encoded = true, Max = 1e60},
                WeeklyRebirth = {Base = "Rebirth", Prefix = "WS_Weekly_Rebirths_", Counter = "Rebirths", Label = "Rebirths", Max = 1000000},
                WeeklyKills = {Base = "Kills", Prefix = "WS_Weekly_Kills_", Counter = "Kills", Label = "Kills", Max = 1000000},
            },
            WeeklyRewards = {
                WeeklyStrength = {{Rank = 1, Gems = 1000000}, {Rank = 3, Gems = 600000}, {Rank = 10, Gems = 300000}, {Rank = 25, Gems = 150000}, {Rank = 50, Gems = 75000}},
                WeeklyRebirth = {{Rank = 1, Gems = 1000000}, {Rank = 3, Gems = 600000}, {Rank = 10, Gems = 300000}, {Rank = 25, Gems = 150000}, {Rank = 50, Gems = 75000}},
            },
        },
        Offers = {
            PopupDelay = 90,
            PopupGap = 600,
            Order = {"StarterPack", "WeekendBundle", "LimitedEgg"},
            StarterPack = {Product = 3731064227, Title = "Starter Pack", Window = "NewPlayer", Once = true, Hero = {Pet = "PegasusPet"}},
            WeekendBundle = {Product = 3731064262, Title = "Weekend Bundle", Window = "Weekend", Hero = {Image = "rbxassetid://17559426063"}},
            LimitedEgg = {Free = true, Title = "New Limited Egg!", Window = "LimitedEgg"},
        },
        Products = {
            [3450493465] = {Name = "Gem Bundle", Kind = "Gems", Amount = 500, Scaled = true, Order = 1},
            [3450492901] = {Name = "Gem Pouch", Kind = "Gems", Amount = 2500, Scaled = true, Order = 2},
            [3450493756] = {Name = "Gem Bag", Kind = "Gems", Amount = 15000, Scaled = true, Order = 3},
            [3450492868] = {Name = "Gem Chest", Kind = "Gems", Amount = 45000, Scaled = true, Order = 4},
            [3450493696] = {Name = "Gem Vault", Kind = "Gems", Amount = 160000, Scaled = true, Order = 5},
            [3450492286] = {Name = "Animal Egg", Kind = "Egg", Egg = "Egg1", Amount = 1},
            [3450492507] = {Name = "Farm Egg", Kind = "Egg", Egg = "Egg2", Amount = 1},
            [3450492598] = {Name = "Grave Egg", Kind = "Egg", Egg = "Egg3", Amount = 1},
            [1836723800] = {Name = "Grave Egg", Kind = "Egg", Egg = "Egg3", Amount = 1},
            [3450493881] = {Name = "Dump Egg", Kind = "Egg", Egg = "Egg4", Amount = 1},
            [1855385189] = {Name = "Dump Egg", Kind = "Egg", Egg = "Egg4", Amount = 1},
            [3450492391] = {Name = "Central Ground Egg", Kind = "Egg", Egg = "Egg5", Amount = 1},
            [3738186388] = {Name = "Desert Egg", Kind = "Egg", Egg = "DesertEgg", Amount = 1},
            [3738186508] = {Name = "Ocean Egg", Kind = "Egg", Egg = "OceanEgg", Amount = 1},
            [3738186542] = {Name = "Space Egg", Kind = "Egg", Egg = "SpaceEgg", Amount = 1},
            [3450492455] = {Name = "Dragon Egg", Kind = "Egg", Egg = "DragonEgg", Amount = 1},
            [3450493367] = {Name = "2 Dragon Eggs", Kind = "Egg", Egg = "DragonEgg", Amount = 2},
            [3450493558] = {Name = "3 Dragon Eggs", Kind = "Egg", Egg = "DragonEgg", Amount = 3},
            [3450497890] = {Name = "10 Dragon Eggs", Kind = "Egg", Egg = "DragonEgg", Amount = 10},
            [3450500712] = {Name = "Celestial Egg", Kind = "Egg", Egg = "GodEgg", Amount = 1},
            [3450503811] = {Name = "2 Celestial Eggs", Kind = "Egg", Egg = "GodEgg", Amount = 2},
            [3450500645] = {Name = "3 Celestial Eggs", Kind = "Egg", Egg = "GodEgg", Amount = 3},
            [3450500572] = {Name = "10 Celestial Eggs", Kind = "Egg", Egg = "GodEgg", Amount = 10},
            [3450493824] = {Name = "Astra Dominus Hydra", Kind = "Pet", Egg = "HydraDominusAstra"},
            [3450493938] = {Name = "Loffy Pet", Kind = "Pet", Egg = "LoffyPet"},
            [3450493980] = {Name = "Pegasus Pet", Kind = "Pet", Egg = "Pegasus"},
            [3450492718] = {Name = "+1 Spin", Kind = "Spins", Amount = 1},
            [3450492761] = {Name = "+10 Spins", Kind = "Spins", Amount = 10},
            [3450493650] = {Name = "+50 Spins", Kind = "Spins", Amount = 50},
            [3450492814] = {Name = "+100 Spins", Kind = "Spins", Amount = 100},
            [3731064298] = {Name = "Strength Potion", Kind = "Potion", Boost = "Strength2x", Minutes = 30},
            [3731064339] = {Name = "Gem Potion", Kind = "Potion", Boost = "Gems2x", Minutes = 30},
            [3731064373] = {Name = "Luck Potion", Kind = "Potion", Boost = "Luck2x", Minutes = 30},
            [3731064413] = {Name = "Server Luck", Kind = "ServerLuck", Minutes = 15},
            [3731064458] = {Name = "Galaxy Wolf", Kind = "Pet", Egg = "ExclusivePet1"},
            [3450492660] = {Name = "Police Egg refund", Kind = "Refund", Gems = 50000, Message = "Police Egg was removed - you got 50K Gems instead!"},
        },
        Quests = {
            GemScale = {1, 2, 4, 8, 16, 32, 64},
            Icons = {
                Swings = "rbxassetid://17558969696",
                Rebirths = "rbxassetid://17558660756",
                Hatches = "rbxassetid://17558828533",
                Kills = "rbxassetid://17559470302",
                PlayMinutes = "rbxassetid://17784584380",
                Fusions = "rbxassetid://17571170389",
                Enchants = "rbxassetid://17571170389",
                SecretChests = "rbxassetid://17559426063",
                IndexCount = "rbxassetid://17571170389",
            },
            Daily = {Count = 3, Gems = 2500, Pool = {
                {Id = "d_swing", Stat = "Swings", Goal = 1000, Text = "Swing %d times"},
                {Id = "d_rebirth", Stat = "Rebirths", Goal = 5, Text = "Rebirth %d times"},
                {Id = "d_hatch", Stat = "Hatches", Goal = 30, Text = "Hatch %d pets"},
                {Id = "d_kill", Stat = "Kills", Goal = 3, Text = "Defeat %d players"},
                {Id = "d_play", Stat = "PlayMinutes", Goal = 20, Text = "Play %d minutes"},
                {Id = "d_fuse", Stat = "Fusions", Goal = 1, Text = "Fuse %d pet at the Pet Lab"},
                {Id = "d_enchant", Stat = "Enchants", Goal = 2, Text = "Enchant %d pets"},
            }},
            Weekly = {Count = 3, Gems = 20000, Pool = {
                {Id = "w_swing", Stat = "Swings", Goal = 15000, Text = "Swing %d times"},
                {Id = "w_rebirth", Stat = "Rebirths", Goal = 50, Text = "Rebirth %d times"},
                {Id = "w_hatch", Stat = "Hatches", Goal = 300, Text = "Hatch %d pets"},
                {Id = "w_kill", Stat = "Kills", Goal = 25, Text = "Defeat %d players"},
                {Id = "w_play", Stat = "PlayMinutes", Goal = 180, Text = "Play %d minutes"},
                {Id = "w_fuse", Stat = "Fusions", Goal = 5, Text = "Fuse %d pet at the Pet Lab"},
                {Id = "w_secret", Stat = "SecretChests", Goal = 1, Text = "Open %d Secret Chest"},
            }},
        },
        Rewards = {
            Playtime = {
                {Seconds = 120, Type = "Stat", Reward = "Strength", Amount = 250},
                {Seconds = 300, Type = "Stat", Reward = "Gems", Amount = 250},
                {Seconds = 600, Type = "Stat", Reward = "Gems", Amount = 1000},
                {Seconds = 900, Type = "Stat", Reward = "Gems", Amount = 3000},
                {Seconds = 1800, Type = "Pet", Name = "BlueDominusPet"},
                {Seconds = 3600, Type = "Stat", Reward = "Gems", Amount = 10000},
                {Seconds = 5400, Type = "Stat", Reward = "Gems", Amount = 25000},
                {Seconds = 7200, Type = "Pet", Name = "PhoenixPet"},
            },
            ChestGems = 250,
            GroupChestGems = 500,
            GroupId = 34327520,
            GroupPet = "GroupMookPet",
            QuestPet = "HydraDominus",
            Quest = {Kills = 5, Minutes = 30},
            Wheel = {FreeSpinSeconds = 1800, Prizes = {
                {Prize = "2.5K_Gems", Chance = 20, Type = "Gems", Amount = 2500},
                {Prize = "2.5K_Strength", Chance = 20, Type = "Strength", Amount = 2500},
                {Prize = "2XGems", Chance = 20, Type = "BoostGems", Duration = 5},
                {Prize = "2XStrength", Chance = 20, Type = "BoostStrength", Duration = 5},
                {Prize = "HugePet", Chance = 1, Type = "Pet", Pet = "RichCatPet"},
                {Prize = "1K_Gems", Chance = 20, Type = "Gems", Amount = 1000},
            }},
        },
        Season = {
            XP = {PlayMinutes = 6, DailyQuests = 150, WeeklyQuests = 600, Rebirths = 10, Hatches = 2},
            DailyCap = {Rebirths = 200, Hatches = 200},
            Leaderboard = {
                Top = 50,
                Grace = 900,
                Rewards = {{1, 3000000}, {3, 2000000}, {10, 1000000}, {25, 500000}, {50, 250000}},
            },
            GiftSeasonProduct = 3738184048,
            Seasons = {
                S2 = {
                    Id = "S2", Name = "Winter Pass", Number = 1,
                    Starts = 1796083200, Ends = 1799366400, XPPerTier = 600,
                    Product = 3738182412, SkipProduct = 3738182572, SkipTiers = 10,
                    PremiumPlusProduct = 3738182458, PlusTiers = 10,
                },
            },
        },
        Secrets = {
            Area5 = {Name = "Scarab Tomb", Pet = "GoldenScarabPet", PetChance = 0.1, Gems = 20000, Cooldown = 14400},
            Area6 = {Name = "Mermaid Grotto", Pet = "MermaidCatPet", PetChance = 0.1, Gems = 50000, Cooldown = 14400},
            Area7 = {Name = "Moon Vault", Pet = "MoonBunnyPet", PetChance = 0.1, Gems = 120000, Cooldown = 14400},
        },
        Store = {
            ServerLuck = 3731064413,
            DailyDeals = {
                {Key = "DealPotions", Product = 3738182136, Price = 99, Title = "Potion Pack", Hero = "rbxassetid://17590235508"},
                {Key = "DealGems", Product = 3738182167, Price = 99, Title = "Gem Stash", Hero = "rbxassetid://17559426063"},
                {Key = "DealSpins", Product = 3738182194, Price = 99, Title = "Lucky Spins", Hero = "rbxassetid://17590236649"},
                {Key = "DealPower", Product = 3738182219, Price = 99, Title = "Power Hour", Hero = "rbxassetid://17590235508"},
            },
            BossRevive = {Product = 3738182244, Price = 29, Title = "Boss Revive"},
            ClanEmblemPack = {Product = 3738182270, Price = 149, Title = "Clan Emblem Styles"},
            ClanTagColors = {Product = 3738182291, Price = 99, Title = "Tag Colours"},
            RainbowToken = {Product = 3738182313, Price = 149, Title = "Rainbow Token"},
            EnchantReroll = {Product = 3738182347, Price = 49, Title = "Enchant Reroll"},
            LimitedEgg10 = {Product = 3738182370, Price = 249, Title = "10 Limited Eggs"},
        },
    }
    GameData.Inferred = {}

    local RemoteSchema = {
        Tutorial = {path = {"ReplicatedStorage", "Tutorial"}, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified"},
        AutoFarm = {path = {"ReplicatedStorage", "AutoFarm"}, kind = "RemoteEvent", params = {{name = "enabled", type = "boolean"}}, minInterval = 0.5, status = "verified"},
        DailyStreak = {path = {"ReplicatedStorage", "DailyEvents", "DailyStreak"}, kind = "RemoteEvent", params = {{name = "index", type = "number"}}, minInterval = 1, status = "verified"},
        DailyChest = {path = {"ReplicatedStorage", "DailyEvents", "DailyChest"}, kind = "RemoteEvent", params = {}, minInterval = 1, status = "verified"},
        HatchPet = {path = {"ReplicatedStorage", "HatchPet"}, kind = "RemoteEvent", params = {{name = "eggId", type = "string"}, {name = "amount", type = "number"}, {name = "flag", type = "boolean"}}, minInterval = 0.7, status = "partially verified"},
        PlaytimeRewards = {path = {"ReplicatedStorage", "PlaytimeRewards"}, kind = "RemoteEvent", params = {{name = "index", type = "number"}}, minInterval = 1, status = "verified"},
        RebirthPlayer = {path = {"ReplicatedStorage", "RebirthPlayer"}, kind = "RemoteEvent", params = {{name = "flag", type = "boolean"}}, minInterval = 5, status = "partially verified"},
    }

    local remotes = {}

    local function resolve(root, ...)
        local cur = root
        for _, name in ipairs({...}) do
            cur = cur and cur:FindFirstChild(name)
            if not cur then return nil end
        end
        return cur
    end

    local function pick(opt)
        if type(opt) == "table" then return opt[1] or next(opt) end
        return opt
    end

    local function fire(remote, ...)
        if not remote then return false, "missing remote" end
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            return pcall(remote.FireServer, remote, ...)
        elseif remote:IsA("RemoteFunction") then
            return pcall(remote.InvokeServer, remote, ...)
        end
        return false, "wrong type"
    end

    local function setLoop(name, active, interval, fn)
        generation[name] = (generation[name] or 0) + 1
        if not active then return end
        local mine = generation[name]
        local function alive() return generation[name] == mine end
        task.spawn(function()
            while alive() do
                local ok, err = pcall(fn, alive)
                if not ok then warn("[" .. PREFIX .. name .. "] " .. tostring(err)) end
                local waitTime = type(interval) == "function" and interval() or interval
                task.wait(waitTime)
            end
        end)
    end

    local AUTOMATION_LOOPS = {
        "AutoHatch", "AutoPlaytimeRewards", "AutoDailyStreak", "AutoDailyChest", "AutoRebirth",
    }

    local function setToggle(t, v)
        if t then pcall(t.Set, v) end
    end

    local function remoteMissing(key, label, toggleKey, active)
        if not active then return false end
        if remotes[key] then return false end
        Gui:Notify({Title = label, Content = "Remote missing: " .. key, Duration = 4})
        task.defer(function() setToggle(toggles[toggleKey], false) end)
        return true
    end

    for key, schema in pairs(RemoteSchema) do
        remotes[key] = resolve(ReplicatedStorage, table.unpack(schema.path, 2))
    end

    local missingCount, missingNames = 0, {}
    for key, r in pairs(remotes) do
        if not r then
            missingCount += 1
            if #missingNames < 3 then table.insert(missingNames, key) end
        end
    end
    local totalCount = 0
    for _ in pairs(RemoteSchema) do totalCount += 1 end
    task.defer(function()
        Gui:Notify({
            Title = "Remote Status",
            Content = string.format("Found %d/%d remotes", totalCount - missingCount, totalCount)
                .. (#missingNames > 0 and (" | Missing: " .. table.concat(missingNames, ", ")) or ""),
            Duration = 5,
        })
    end)

    local function readStat(name)
        local ls = state.CurrentLeaderstats
        if not ls then return nil end
        local v = ls:FindFirstChild(name)
        if v and v:IsA("ValueBase") and typeof(v.Value) == "number" then return v.Value end
        return nil
    end

    local function plainCommas(n)
        if typeof(n) ~= "number" then return tostring(n) end
        if n ~= n or math.abs(n) == math.huge then return tostring(n) end
        local neg = n < 0
        local str = string.format("%.0f", math.abs(n))
        local formatted = str:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        formatted = formatted:gsub("^,", "")
        return (neg and "-" or "") .. formatted
    end

    local eggInfo

    local function updateEggInfo()
        if not eggInfo then return end
        local egg = GameData.Eggs[state.SelectedEgg]
        if not egg then
            eggInfo:SetContent("Unknown egg: " .. tostring(state.SelectedEgg))
            return
        end
        local rebirths = readStat("Rebirths")
        local gems = readStat("Gems")
        local unlocked = "unknown"
        if rebirths then unlocked = (rebirths >= egg.Rebirths) and "yes" or "no" end
        local afford = "unknown"
        if gems then afford = (gems >= egg.Cost * state.HatchAmount) and "yes" or "no" end
        eggInfo:SetContent(string.format(
            "Egg: %s (%s)\nCost: %s Gems\nRequires: %s Rebirths\nUnlocked: %s\nAffordable: %s\nPer Hatch: %d",
            egg.Name, state.SelectedEgg, plainCommas(egg.Cost), plainCommas(egg.Rebirths),
            unlocked, afford, state.HatchAmount))
    end

    local function attachLeaderstats(folder)
        if state.CurrentLeaderstats == folder then return end
        state.CurrentLeaderstats = folder
        state.StatisticsDirty = true
        if not folder then return end
        local function hookStat(v)
            if v:IsA("ValueBase") then
                table.insert(connections, v.Changed:Connect(function() state.StatisticsDirty = true end))
            end
        end
        for _, child in ipairs(folder:GetChildren()) do hookStat(child) end
        table.insert(connections, folder.ChildAdded:Connect(function(c)
            state.StatisticsDirty = true
            hookStat(c)
        end))
        table.insert(connections, folder.ChildRemoved:Connect(function()
            state.StatisticsDirty = true
        end))
    end
    table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then attachLeaderstats(child) end
    end))
    table.insert(connections, LocalPlayer.AttributeChanged:Connect(function()
        state.StatisticsDirty = true
    end))
    local existingLS = LocalPlayer:FindFirstChild("leaderstats")
    if existingLS then attachLeaderstats(existingLS) end

    local function applyMovement()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = walkSpeed
            hum.UseJumpPower = true
            hum.JumpPower = jumpPower
        end
    end

    table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        if movementTouched then applyMovement() end
    end))

    local Tabs = {}
    local statisticsTab = Window:CreateTab("Statistics", 4483362458)
    local autoFarmTab = Window:CreateTab("Auto Farm", 4483362458)
    local eggsTab = Window:CreateTab("Eggs & Pets", 4483362458)
    local rewardsTab = Window:CreateTab("Rewards", 4483362458)
    local rebirthTab = Window:CreateTab("Rebirth & Progress", 4483362458)
    local utilsTab = Window:CreateTab("Utils", 4483362458)
    Tabs.Statistics = statisticsTab
    Tabs.AutoFarm = autoFarmTab
    Tabs.Eggs = eggsTab
    Tabs.Rewards = rewardsTab
    Tabs.Rebirth = rebirthTab
    Tabs.Utils = utilsTab

    statisticsTab:CreateSection("Live Statistics")
    local _, _, _, statsCtrl = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
    local _, _, _, attrsCtrl = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})

    local _, _, _, nextGoalCtrl = rebirthTab:CreateParagraph({Title = "Next Goal", Content = "No data"})

    setLoop("StatisticsRefresh", true, 0.75, function()
        if not state.StatisticsDirty then return end
        state.StatisticsDirty = false

        local folder = state.CurrentLeaderstats
        local lines = {}
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                if child:IsA("ValueBase") then
                    local ok, val = pcall(function() return child.Value end)
                    if ok and val ~= nil then
                        table.insert(lines, {name = child.Name, value = val})
                    end
                end
            end
        end
        table.sort(lines, function(a, b) return a.name < b.name end)
        if #lines == 0 then
            statsCtrl:SetContent("No data")
        else
            local parts = {}
            for _, l in ipairs(lines) do
                local v = l.value
                if typeof(v) == "number" then v = plainCommas(v) else v = tostring(v) end
                table.insert(parts, l.name .. ": " .. v)
            end
            statsCtrl:SetContent(table.concat(parts, "\n"))
        end

        local attrList = {}
        for k, v in pairs(LocalPlayer:GetAttributes()) do
            local vs = (typeof(v) == "table" or typeof(v) == "Instance") and typeof(v) or tostring(v)
            table.insert(attrList, {name = tostring(k), value = vs})
        end
        table.sort(attrList, function(a, b) return a.name < b.name end)
        if #attrList == 0 then
            attrsCtrl:SetContent("No data")
        else
            local parts = {}
            for _, l in ipairs(attrList) do table.insert(parts, l.name .. ": " .. l.value) end
            attrsCtrl:SetContent(table.concat(parts, "\n"))
        end

        local rebirths = readStat("Rebirths") or 0
        local best = nil
        for _, egg in pairs(GameData.Eggs) do
            if egg.Rebirths > rebirths and (not best or egg.Rebirths < best.Rebirths) then
                best = egg
            end
        end
        if best then
            nextGoalCtrl:SetContent(string.format(
                "Current Rebirths: %s\nNext Egg: %s\nRequires: %s Rebirths (%s remaining)\nCost: %s Gems",
                plainCommas(rebirths), best.Name, plainCommas(best.Rebirths),
                plainCommas(best.Rebirths - rebirths), plainCommas(best.Cost)))
        else
            nextGoalCtrl:SetContent(string.format(
                "Current Rebirths: %s\nAll known eggs unlocked by rebirths", plainCommas(rebirths)))
        end

        updateEggInfo()
    end)

    autoFarmTab:CreateSection("Settings")
    autoFarmTab:CreateSlider({
        Name = "Loop Delay",
        Description = "Base delay used by every auto loop",
        Range = {1, 50},
        Increment = 1,
        CurrentValue = 10,
        Suffix = "x0.1s",
        Flag = PREFIX .. "LoopDelay",
        Callback = function(v) loopDelay = v * 0.1 end,
    })

    autoFarmTab:CreateSection("Farming")
    toggles.AutoFarm = autoFarmTab:CreateToggle({
        Name = "Auto Farm",
        Description = "Enables the server-side auto farm flag",
        Flag = PREFIX .. "AutoFarm",
        CurrentValue = false,
        Callback = function(v)
            if remoteMissing("AutoFarm", "Auto Farm", "AutoFarm", v) then return end
            fire(remotes.AutoFarm, v)
        end,
    })

    eggsTab:CreateSection("Hatch Settings")

    local eggList = {}
    for id, egg in pairs(GameData.Eggs) do
        table.insert(eggList, {id = id, name = egg.Name, order = egg.Order or 999})
    end
    table.sort(eggList, function(a, b) return a.order < b.order end)

    local eggOptions = {}
    for _, e in ipairs(eggList) do
        table.insert(eggOptions, e.id .. " - " .. e.name)
    end

    local function eggOptionToId(opt)
        opt = pick(opt)
        if type(opt) ~= "string" then return "Egg1" end
        return opt:match("^(%S+)%s") or "Egg1"
    end

    local eggDropdown = eggsTab:CreateDropdown({
        Name = "Egg",
        Description = "Target egg to hatch",
        Options = eggOptions,
        CurrentOption = eggOptions[1],
        MultipleOptions = false,
        Flag = PREFIX .. "EggSelect",
        Callback = function(opt)
            state.SelectedEgg = eggOptionToId(opt)
            updateEggInfo()
        end,
    })
    state.SelectedEgg = eggOptionToId(eggDropdown.State())

    eggsTab:CreateSlider({
        Name = "Hatch Amount",
        Description = "Eggs per HatchPet call (more than 1 may need the 3 Open Eggs pass)",
        Range = {1, GameData.MaxHatchAmount},
        Increment = 1,
        CurrentValue = 1,
        Flag = PREFIX .. "HatchAmount",
        Callback = function(v)
            state.HatchAmount = v
            updateEggInfo()
        end,
    })

    local _, _, _, eggInfoCtrl = eggsTab:CreateParagraph({Title = "Egg Info", Content = "Loading..."})
    eggInfo = eggInfoCtrl
    updateEggInfo()

    eggsTab:CreateSection("Auto Hatch")
    toggles.AutoHatch = eggsTab:CreateToggle({
        Name = "Auto Hatch",
        Description = "Calls HatchPet(egg, amount, true) on interval",
        Flag = PREFIX .. "AutoHatch",
        CurrentValue = false,
        Callback = function(v)
            if remoteMissing("HatchPet", "Auto Hatch", "AutoHatch", v) then return end
            setLoop("AutoHatch", v, function() return math.max(0.7, loopDelay * 2) end, function()
                fire(remotes.HatchPet, state.SelectedEgg, state.HatchAmount, true)
            end)
        end,
    })

    eggsTab:CreateButton({
        Name = "Hatch Once",
        Description = "Sends a single HatchPet call for the selected egg",
        Interact = "Hatch",
        Callback = function()
            if not remotes.HatchPet then
                Gui:Notify({Title = "Hatch", Content = "Remote missing: HatchPet", Duration = 3})
                return
            end
            fire(remotes.HatchPet, state.SelectedEgg, state.HatchAmount, true)
            Gui:Notify({Title = "Hatch", Content = "Sent HatchPet " .. state.SelectedEgg, Duration = 2})
        end,
    })

    eggsTab:CreateToggle({
        Name = "Auto Equip Pets",
        Description = "Not automated - pet UUID source is not verified",
        Flag = PREFIX .. "AutoEquip",
        CurrentValue = false,
        Callback = function(v)
            if v then Gui:Notify({Title = "Auto Equip Pets", Content = "Unverified: needs more data", Duration = 4}) end
        end,
    })

    rewardsTab:CreateSection("Daily & Playtime")
    toggles.AutoPlaytime = rewardsTab:CreateToggle({
        Name = "Auto Playtime Rewards",
        Description = "Cycles PlaytimeRewards(1..8) on interval",
        Flag = PREFIX .. "AutoPlaytime",
        CurrentValue = false,
        Callback = function(v)
            if remoteMissing("PlaytimeRewards", "Auto Playtime", "AutoPlaytime", v) then return end
            setLoop("AutoPlaytimeRewards", v, function() return math.max(1, loopDelay * 10) end, function()
                state.PlaytimeIndex = state.PlaytimeIndex % 8 + 1
                fire(remotes.PlaytimeRewards, state.PlaytimeIndex)
            end)
        end,
    })

    toggles.AutoDailyStreak = rewardsTab:CreateToggle({
        Name = "Auto Daily Streak",
        Description = "Claims daily login streak on interval",
        Flag = PREFIX .. "AutoStreak",
        CurrentValue = false,
        Callback = function(v)
            if remoteMissing("DailyStreak", "Auto Daily Streak", "AutoDailyStreak", v) then return end
            setLoop("AutoDailyStreak", v, function() return math.max(1, loopDelay * 60) end, function()
                fire(remotes.DailyStreak, 1)
            end)
        end,
    })

    toggles.AutoDailyChest = rewardsTab:CreateToggle({
        Name = "Auto Daily Chest",
        Description = "Claims daily chest on interval",
        Flag = PREFIX .. "AutoDailyChest",
        CurrentValue = false,
        Callback = function(v)
            if remoteMissing("DailyChest", "Auto Daily Chest", "AutoDailyChest", v) then return end
            setLoop("AutoDailyChest", v, function() return math.max(1, loopDelay * 60) end, function()
                fire(remotes.DailyChest)
            end)
        end,
    })

    rewardsTab:CreateToggle({
        Name = "Auto Spin Wheel",
        Description = "Not automated - SpinWheel parameters are unverified",
        Flag = PREFIX .. "AutoSpin",
        CurrentValue = false,
        Callback = function(v)
            if v then Gui:Notify({Title = "Auto Spin Wheel", Content = "Unverified: needs more data", Duration = 4}) end
        end,
    })

    rewardsTab:CreateSection("Claim Now")
    rewardsTab:CreateButton({
        Name = "Claim All Playtime Rewards",
        Interact = "Claim",
        Callback = function()
            if not remotes.PlaytimeRewards then
                Gui:Notify({Title = "Playtime", Content = "Remote missing: PlaytimeRewards", Duration = 3})
                return
            end
            task.spawn(function()
                for i = 1, 8 do
                    fire(remotes.PlaytimeRewards, i)
                    task.wait(0.25)
                end
            end)
            Gui:Notify({Title = "Playtime", Content = "Sent PlaytimeRewards 1-8", Duration = 2})
        end,
    })
    rewardsTab:CreateButton({
        Name = "Claim Daily Streak",
        Interact = "Claim",
        Callback = function()
            if not remotes.DailyStreak then
                Gui:Notify({Title = "Daily Streak", Content = "Remote missing: DailyStreak", Duration = 3})
                return
            end
            fire(remotes.DailyStreak, 1)
            Gui:Notify({Title = "Daily Streak", Content = "Sent DailyStreak", Duration = 2})
        end,
    })
    rewardsTab:CreateButton({
        Name = "Claim Daily Chest",
        Interact = "Claim",
        Callback = function()
            if not remotes.DailyChest then
                Gui:Notify({Title = "Daily Chest", Content = "Remote missing: DailyChest", Duration = 3})
                return
            end
            fire(remotes.DailyChest)
            Gui:Notify({Title = "Daily Chest", Content = "Sent DailyChest", Duration = 2})
        end,
    })

    rebirthTab:CreateSection("Rebirth")
    toggles.AutoRebirth = rebirthTab:CreateToggle({
        Name = "Auto Rebirth",
        Description = "Fires RebirthPlayer(false) on interval; server rejects if ineligible",
        Flag = PREFIX .. "AutoRebirth",
        CurrentValue = false,
        Callback = function(v)
            if remoteMissing("RebirthPlayer", "Auto Rebirth", "AutoRebirth", v) then return end
            setLoop("AutoRebirth", v, function() return math.max(5, loopDelay * 30) end, function()
                fire(remotes.RebirthPlayer, false)
            end)
        end,
    })

    local rebirthDebounce = false
    rebirthTab:CreateButton({
        Name = "Force Rebirth",
        Description = "Attempts a single rebirth immediately",
        Interact = "Rebirth Now",
        Callback = function()
            if rebirthDebounce then return end
            rebirthDebounce = true
            task.delay(3, function() rebirthDebounce = false end)
            Gui:ConfirmationAction({
                Title = "Force Rebirth",
                Message = "Send one rebirth attempt now?",
                ConfirmText = "Confirm",
                CancelText = "Cancel",
                OnConfirm = function()
                    if not remotes.RebirthPlayer then
                        Gui:Notify({Title = "Force Rebirth", Content = "Remote missing", Duration = 4})
                        return
                    end
                    fire(remotes.RebirthPlayer, false)
                end,
            })
        end,
    })

    utilsTab:CreateSection("Automation Control")
    toggles.Master = utilsTab:CreateToggle({
        Name = "Auto Progress",
        Description = "Enables Auto Farm, Auto Hatch and Auto Rebirth",
        Flag = PREFIX .. "Master",
        CurrentValue = false,
        Callback = function(v)
            setToggle(toggles.AutoFarm, v)
            setToggle(toggles.AutoHatch, v)
            setToggle(toggles.AutoRebirth, v)
            Gui:Notify({Title = "Auto Progress", Content = v and "Enabled" or "Disabled", Duration = 3})
        end,
    })

    utilsTab:CreateButton({
        Name = "Stop All Automation",
        Description = "Turns off every automation toggle and stops their loops",
        Interact = "Stop All",
        Callback = function()
            for _, toggle in pairs(toggles) do
                setToggle(toggle, false)
            end
            for _, name in ipairs(AUTOMATION_LOOPS) do
                generation[name] = (generation[name] or 0) + 1
            end
            Gui:Notify({Title = "Automation", Content = "All automation stopped", Duration = 3})
        end,
    })

    utilsTab:CreateSection("Movement")
    utilsTab:CreateSlider({
        Name = "WalkSpeed",
        Range = {16, 200},
        Increment = 1,
        CurrentValue = 16,
        Flag = PREFIX .. "WalkSpeed",
        Callback = function(v)
            walkSpeed = v
            if movementReady then
                movementTouched = true
                applyMovement()
            end
        end,
    })
    utilsTab:CreateSlider({
        Name = "JumpPower",
        Range = {50, 200},
        Increment = 1,
        CurrentValue = 50,
        Flag = PREFIX .. "JumpPower",
        Callback = function(v)
            jumpPower = v
            if movementReady then
                movementTouched = true
                applyMovement()
            end
        end,
    })
    movementReady = true
    if walkSpeed ~= 16 or jumpPower ~= 50 then
        movementTouched = true
        applyMovement()
    end

    utilsTab:CreateSection("Tools")
    local afkConn
    utilsTab:CreateToggle({
        Name = "Anti-AFK",
        Description = "Prevents idle kick",
        Flag = PREFIX .. "AntiAFK",
        CurrentValue = true,
        Callback = function(v)
            if v then
                if not afkConn then
                    afkConn = LocalPlayer.Idled:Connect(function()
                        VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                        task.wait(1)
                        VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                    end)
                end
            elseif afkConn then
                afkConn:Disconnect()
                afkConn = nil
            end
        end,
    })
    utilsTab:CreateButton({
        Name = "Refresh Egg Info",
        Interact = "Refresh",
        Callback = function()
            updateEggInfo()
            Gui:Notify({Title = "Egg", Content = "Info refreshed", Duration = 2})
        end,
    })
    utilsTab:CreateButton({
        Name = "Print Debug Info",
        Interact = "Print",
        Callback = function()
            print("=== DEBUG INFO ===")
            local names = {}
            for key in pairs(RemoteSchema) do table.insert(names, key) end
            table.sort(names)
            for _, key in ipairs(names) do
                print(key .. ":", remotes[key] and "Found" or "Missing", "|", RemoteSchema[key].status)
            end
            print("Leaderstats:", state.CurrentLeaderstats and "Found" or "Missing")
            for _, name in ipairs({"Rebirths", "Strength", "Gems", "Kills"}) do
                local v = readStat(name)
                print(name .. ":", v and plainCommas(v) or "unreadable")
            end
            print("Selected Egg:", state.SelectedEgg)
            print("Hatch Amount:", state.HatchAmount)
            print("Loop Delay:", loopDelay)
            print("Playtime Index:", state.PlaytimeIndex)
            for _, name in ipairs(AUTOMATION_LOOPS) do
                print("Loop " .. name .. " generation:", generation[name] or 0)
            end
            print("==================")
            Gui:Notify({Title = "Debug", Content = "Printed to F9 Console", Duration = 2})
        end,
    })

    utilsTab:CreateSection("State")
    local _, _, _, sessionCtrl = utilsTab:CreateParagraph({Title = "Session", Content = "Loading"})
    setLoop("SessionInfo", true, 2, function()
        sessionCtrl:SetContent(string.format("Rebirths: %s\nStrength: %s\nGems: %s",
            plainCommas(readStat("Rebirths") or 0),
            plainCommas(readStat("Strength") or 0),
            plainCommas(readStat("Gems") or 0)))
    end)

    _controller = {
        Tabs = Tabs,
        Unload = function()
            for name in pairs(generation) do
                generation[name] = (generation[name] or 0) + 1
            end
            for _, conn in ipairs(connections) do
                pcall(function() conn:Disconnect() end)
            end
            table.clear(connections)
            if afkConn then
                pcall(function() afkConn:Disconnect() end)
                afkConn = nil
            end
            _controller = nil
        end,
    }
    return _controller
end

return Framework
