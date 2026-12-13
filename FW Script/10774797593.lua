local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local player = Players.LocalPlayer

	local connections = {}
	local generation = {}
	local unloaded = false

	local GameData = {}
	GameData.Inferred = {
		Note = "Nothing is inferred; every automation reads only verified values.",
	}
	GameData.Config = { OfflineProduct = 3728476463, OfflineCapSeconds = 86400, OfflineRate = 0.15, StartMass = 1, IncomeBase = 1.875, IncomeExp = 0.95, HoleCurve = { Start = 0.5, Burst = 0.6, BurstTau = 0.7, Soft = 1, Slope = 0.1, Bends = { { 5, 0.15 }, { 12, 0.03 } } }, StartSpeed = 10, WalkCurve = { { 10, 25 }, { 100, 34 }, { 1000, 46 }, { 10000, 64 }, { 100000, 88 }, { 1000000, 118 }, { 10000000, 145 }, { 100000000, 168 }, { 1000000000, 190 }, { 10000000000, 210 }, { 100000000000, 230 }, { 1000000000000, 250 }, { 10000000000000, 270 }, { 100000000000000, 300 } }, MaxWalkSpeed = 300, TrainTick = 0.2, Treadmills = { { Tier = "Basic", Model = "Normal", Gain = 6, Price = 100 }, { Tier = "Golden", Model = "Golden", Gain = 15, Price = 15000 }, { Tier = "Dogsled", Model = "SledDog", Gain = 36, Price = 60000 }, { Tier = "Kraken", Model = "Kraken", Gain = 90, Price = 1000000 }, { Tier = "Gumball", Model = "Gumball", Gain = 240, Price = 120000000 }, { Tier = "Dragon", Model = "DragonLair", Gain = 300, Price = 10000000000 }, { Tier = "Volcano Forge", Model = "VolcanoForge", Gain = 750, Price = 1000000000000 }, { Tier = "Circuit Board", Model = "CircuitBoard", Gain = 1200, Price = 10000000000000 }, { Tier = "Fossil Dig", Model = "FossilDig", Gain = 1600, Price = 25000000000000 }, { Tier = "Steamworks", Model = "SteamWorks", Gain = 2000, Price = 600000000000000 }, { Tier = "Launch Pad", Model = "LaunchPad", Gain = 3000, Price = 7500000000000000 }, { Tier = "Werewolf", Model = "Werewolf", Gain = 10000, Price = 5e17 }, { Tier = "Haunted Mansion", Model = "HauntedMansion", Gain = 20000, Price = 2e19 }, { Tier = "Fairy", Model = "Fairy", Gain = 32000, Price = 1e21 }, { Tier = "Jackal Gate", Model = "JackalGate", Gain = 64000, Price = 4e21 } }, TreadmillProducts = { [2] = 3728478763, [3] = 3728478789, [4] = 3728478812, [5] = 3728478919, [6] = 3728478954, [7] = 3728478974, [8] = 3728479097, [9] = 3728479177, [10] = 3728479211, [11] = 3728479243, [12] = 3728479420, [13] = 3728479452, [14] = 3728479894, [15] = 3728480170 }, TreadmillProduct = 0, Vip = { Gamepass = 2071182893, Model = "Vip", GainMultiplier = 2, CashMultiplier = 1.25 }, Limited = { BlackHole = { Title = "Black Hole Treadmill", Model = "BlackHole", Gain = 250000, Closed = true, Stock = 100, StartSold = 6, Exempt = 1, Image = "rbxassetid://101288783206932", Uncounted = { [1389285291] = true }, Prices = { { UpTo = 25, Price = 799, Product = 3735836921 }, { UpTo = 50, Price = 999, Product = 3735836980 }, { UpTo = 75, Price = 1299, Product = 3735836999 }, { UpTo = 100, Price = 1499, Product = 3735837018 } } }, BlackHolePen = { Kind = "Skin", Title = "Black Hole Pen", Skin = "BlackHolePen", Info = "<font color=\'#7cff3c\'>2500%</font> speed while equipped!", Stock = 250, StartSold = 0, Exempt = 0, Image = "rbxassetid://109222222716131", Uncounted = { [1389285291] = true }, Prices = { { UpTo = 50, Price = 999, Product = 3740044050 }, { UpTo = 100, Price = 1199, Product = 3740043961 }, { UpTo = 150, Price = 1399, Product = 3740044070 }, { UpTo = 200, Price = 1599, Product = 3740044086 }, { UpTo = 250, Price = 1799, Product = 3740386409 } } }, BlackHoleMoon = { Kind = "Moon", Title = "Black Hole Moon", Moon = "EventHorizon", Info = "<font color=\'#ff6edc\'>+1000%</font> to everything! No slot needed!", Perk = "+1000% ALL STATS", Stock = 250, StartSold = 0, Exempt = 0, Image = "", Uncounted = { [1389285291] = true }, Prices = { { UpTo = 50, Price = 999, Product = 3740462361 }, { UpTo = 100, Price = 1199, Product = 3740462496 }, { UpTo = 150, Price = 1399, Product = 3740462521 }, { UpTo = 200, Price = 1599, Product = 3740462543 }, { UpTo = 250, Price = 1799, Product = 3740462564 } } } }, LimitedOrder = { "BlackHole", "BlackHolePen", "BlackHoleMoon" }, LimitedChainSpot = "LimitedSpotBlackHolePen", Trails = { { Id = "Silver", Name = "Silver", Multiplier = 1.5, Price = 100, Image = "rbxassetid://127548322396918", Color = Color3.fromRGB(206, 210, 218) }, { Id = "Slime", Name = "Green", Product = 3728483071, Multiplier = 2, Price = 5000, Image = "rbxassetid://83802998424832", Color = Color3.fromRGB(70, 222, 50) }, { Id = "Ocean", Name = "Blue", Product = 3728483104, Multiplier = 2.5, Price = 25000, Image = "rbxassetid://122202315871149", Color = Color3.fromRGB(40, 170, 255) }, { Id = "Amethyst", Name = "Purple", Product = 3728483160, Multiplier = 3, Price = 400000, Image = "rbxassetid://121677419006621", Color = Color3.fromRGB(160, 70, 255) }, { Id = "Gold", Name = "Golden", Product = 3728483220, Multiplier = 3.5, Price = 30000000, Image = "rbxassetid://78040891818808", Color = Color3.fromRGB(255, 206, 40) }, { Id = "Ruby", Name = "Red", Product = 3728483268, Multiplier = 4, Price = 1500000000, Image = "rbxassetid://104111647018550", Color = Color3.fromRGB(232, 36, 36) }, { Id = "Neon", Name = "Bubblegum", Product = 3728483497, Multiplier = 5, Price = 150000000000, Image = "rbxassetid://135367821793599", Color = Color3.fromRGB(255, 60, 220) }, { Id = "Dino", Name = "Dino", Product = 3742728521, Multiplier = 6, Price = 5000000000000, Image = "rbxassetid://101237729910599", Texture = "rbxassetid://126839285329031", TextureLength = 5.6, Color = Color3.fromRGB(255, 140, 30), Colors = { Color3.fromRGB(255, 140, 30), Color3.fromRGB(255, 200, 90), Color3.fromRGB(90, 35, 10), Color3.fromRGB(230, 100, 20) } }, { Id = "Galaxy", Name = "Galaxy", Product = 3728483301, Multiplier = 7, Price = 3e16, Image = "rbxassetid://116037125309180", Texture = "rbxassetid://88650052397537", TextureLength = 8.2, Color = Color3.fromRGB(110, 60, 230), Colors = { Color3.fromRGB(40, 30, 140), Color3.fromRGB(150, 60, 255), Color3.fromRGB(255, 90, 220), Color3.fromRGB(70, 150, 255) } }, { Id = "Zebra", Name = "Secret", Product = 3728483382, Multiplier = 10, Price = 3e18, Image = "rbxassetid://94625832647571", Texture = "rbxassetid://102925684358511", TextureLength = 5.6, Color = Color3.fromRGB(240, 240, 240), Colors = { Color3.new(1, 1, 1), Color3.fromRGB(20, 20, 24), Color3.new(1, 1, 1), Color3.fromRGB(20, 20, 24), Color3.new(1, 1, 1) } }, { Id = "Fairy", Name = "Fairy", Product = 3736214484, Multiplier = 15, Price = 2.5e20, Image = "rbxassetid://131622996521113", Texture = "rbxassetid://134462799699895", TextureLength = 8.2, Color = Color3.fromRGB(255, 130, 225), Colors = { Color3.fromRGB(255, 120, 220), Color3.fromRGB(190, 140, 255), Color3.fromRGB(130, 240, 220), Color3.fromRGB(140, 200, 255) } }, { Id = "Pharaoh", Name = "Pharaoh", Product = 3738207321, Multiplier = 20, Price = 5e21, Image = "rbxassetid://121388132019586", Texture = "rbxassetid://101521446555162", TextureLength = 12.5, Color = Color3.fromRGB(255, 196, 40), Colors = { Color3.fromRGB(255, 200, 40), Color3.fromRGB(60, 200, 200), Color3.fromRGB(255, 225, 110), Color3.fromRGB(30, 150, 160) } } }, FutureTrails = { { Id = "Rainbow", Name = "Divine", Product = 3728483566, Multiplier = 14, Price = 9e16, Image = "rbxassetid://115191055795792", Color = Color3.fromRGB(255, 160, 40), Colors = { Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 200, 40), Color3.fromRGB(70, 220, 70), Color3.fromRGB(60, 140, 255), Color3.fromRGB(170, 70, 255) } }, { Id = "Diamond", Name = "Moonbloom", Product = 3728483663, Multiplier = 20, Price = 1.5e18, Image = "rbxassetid://139683621875705", Color = Color3.fromRGB(130, 240, 255) } }, RobuxShop = { { Id = "Treadmill", Kind = "Featured", Name = "Treadmill Level", Info = "Your treadmill goes up one level", Product = 0 }, { Id = "Vip", Kind = "Featured", Attribute = "Vip", Name = "VIP", Info = "SPECIAL TREADMILL! +1.25x CASH!", Image = "rbxassetid://130454298941331", Gamepass = 2071182893 }, { Id = "Cash1", Kind = "Cash", Minutes = 5, MinCash = 1000, Product = 3728480381, Image = "rbxassetid://100068071635722" }, { Id = "Cash2", Kind = "Cash", Minutes = 15, MinCash = 3000, Product = 3728480441, Image = "rbxassetid://134854840020128" }, { Id = "Cash3", Kind = "Cash", Minutes = 60, MinCash = 12000, Product = 3728480495, Image = "rbxassetid://132867736602600" }, { Id = "Cash4", Kind = "Cash", Minutes = 180, MinCash = 40000, Product = 3728480542, Image = "rbxassetid://93031533288013" }, { Id = "Cash5", Kind = "Cash", Minutes = 600, MinCash = 150000, Product = 3728480583, Image = "rbxassetid://113571386219881" }, { Id = "Speed1", Kind = "Speed", Minutes = 5, MinSpeed = 500, Product = 3728480963, Image = "rbxassetid://134270002278094" }, { Id = "Speed2", Kind = "Speed", Minutes = 15, MinSpeed = 1500, Product = 3728481004, Image = "rbxassetid://132982051908132" }, { Id = "Speed3", Kind = "Speed", Minutes = 45, MinSpeed = 5000, Product = 3728481051, Image = "rbxassetid://103337271744985" }, { Id = "Speed4", Kind = "Speed", Minutes = 120, MinSpeed = 15000, Product = 3728481110, Image = "rbxassetid://81636471208125" }, { Id = "Speed5", Kind = "Speed", Minutes = 300, MinSpeed = 40000, Product = 3728481162, Image = "rbxassetid://127884045115994" }, { Id = "Speed6", Kind = "Speed", Minutes = 720, MinSpeed = 100000, Product = 3728481224, Image = "rbxassetid://78112866620339" }, { Id = "Money", Kind = "Featured", Name = "2x MONEY", Info = "Double cash income", Attribute = "DoubleMoney", Image = "rbxassetid://134309581722266", Gamepass = 2066618548 }, { Id = "SpeedBoost", Kind = "Featured", Name = "2x SPEED", Info = "Permanent speed gain multiplier", Image = "rbxassetid://93915504219643" }, { Id = "ServerLuck", Kind = "Luck", Name = "2x SERVER LUCK", Info = "Bigger prizes for the whole server for 30 min", Product = 3728897679, Image = "rbxassetid://80726300003461" } }, MoneyPass = 2066618548, GiftProducts = { Vip = 3731762161, DoubleMoney = 3731762212, WhiteHole = 3732008495 }, SpeedBoostProducts = { 3728481420, 3728481469, 3728481518, 3728481573, 3728481651, 3728481706, 3728481750, 3728481786, 3728481822, 3728481871, 3728481918, 3728481979 }, FriendBonus = 0.1, FriendImage = "rbxassetid://101675954727665", Group = { Id = 15059742, Bonus = 0.1, Image = "rbxthumb://type=GroupIcon&id=15059742&w=150&h=150", PopupAfter = 600, LikeAfter = 1200 }, EventKinds = { "Cash", "Speed", "Luck", "Mass", "PassXP", "Hatch" }, Supernova = { First = 300000, Step = 40, CashBonus = 1, Image = "rbxassetid://140687178977769", Delay = 3.9, SkipProduct = 3736474574, SkipRobux = 29, Arrow = "rbxassetid://139835689107557", Color = Color3.fromRGB(232, 44, 52), Show = { Fly = 0.6, ShrinkAt = 1.4, Pop = 3.9, Back = 4.4, End = 5, Dot = 0.6, Follow = 0.55 } }, WhiteHole = { Gamepass = 2088784633, Attribute = "WhiteHole", Multiplier = 10, Image = "rbxassetid://84157279526021", Look = { Disk = "rbxassetid://95421468666586", DiskInner = "rbxassetid://99993238901864", Halo = "rbxassetid://126762074509989", Glow = "rbxassetid://137227533120341" }, Tint = { Disk = 0.5, DiskInner = 0.18, Halo = 0.45, Glow = 0.35 }, Pearl = { Color3.fromRGB(250, 252, 255), Color3.fromRGB(232, 237, 248), Color3.fromRGB(212, 218, 238) }, PearlTint = 0.12, Core = Color3.fromRGB(120, 124, 138), Bright = 0.72, Turn = 2.4, Quick = 0.6, Trickle = 4 }, PlayBoost = 2, ServerLuck = { Product = 3728897679, Multiplier = 2, Minutes = 30, Image = "rbxassetid://80726300003461" }, StarterPack = { Product = 3737955844, Robux = 99, Seconds = 900, Image = "rbxassetid://113571386219881", ButtonImage = "rbxassetid://110369726300467", Cash = { Minutes = 60, MinCash = 20000 }, Speed = { Minutes = 60, MinSpeed = 10000 }, Cores = { 1, 2, 3 }, Color = Color3.fromRGB(255, 160, 20) }, TreadmillAd = { Product = 3737955826, PlacementId = 430395557092700, Every = 300, Show = 20, Seconds = 60, Cooldown = 240 }, HoleSizes = { { Name = "Tiny Hole", Mass = 0, Image = "rbxassetid://115769303200349", Color = Color3.fromRGB(255, 214, 40) }, { Name = "Baby Hole", Mass = 25, Cash = 400, Speed = 25, Image = "rbxassetid://105532640078938", Color = Color3.fromRGB(255, 140, 30) }, { Name = "Hungry Hole", Mass = 400, Cash = 5600, Speed = 250, Image = "rbxassetid://105605586871677", Color = Color3.fromRGB(255, 60, 50) }, { Name = "Chunky Hole", Mass = 5000, Cash = 61000, Speed = 2000, Image = "rbxassetid://90881049967758", Color = Color3.fromRGB(255, 70, 160) }, { Name = "Big Hole", Mass = 50000, Cash = 550000, Speed = 10000, Image = "rbxassetid://109350589052976", Color = Color3.fromRGB(240, 70, 255) }, { Name = "Huge Hole", Mass = 500000, Cash = 4900000, Speed = 85000, Image = "rbxassetid://120339912795810", Color = Color3.fromRGB(170, 80, 255) }, { Name = "Mega Hole", Mass = 5000000, Cash = 43000000, Speed = 200000, Image = "rbxassetid://114127040310710", Color = Color3.fromRGB(100, 90, 255) }, { Name = "Giant Hole", Mass = 100000000, Cash = 750000000, Speed = 350000, Image = "rbxassetid://120299607019220", Color = Color3.fromRGB(50, 130, 255) }, { Name = "Titan Hole", Mass = 400000000, Cash = 2800000000, Speed = 600000, Image = "rbxassetid://129350718658405", Color = Color3.fromRGB(40, 200, 255) }, { Name = "Galactic Hole", Mass = 50000000000, Cash = 270000000000, Speed = 2000000, Image = "rbxassetid://108968499264946", Color = Color3.fromRGB(40, 230, 190) }, { Name = "Cosmic Hole", Mass = 5000000000000, Cash = 22000000000000, Speed = 40000000, Image = "rbxassetid://96026148824412", Color = Color3.fromRGB(60, 230, 90) }, { Name = "Supermassive Hole", Mass = 20000000000000, Cash = 81000000000000, Speed = 80000000, Image = "rbxassetid://104429243370888", Color = Color3.fromRGB(170, 240, 40) }, { Name = "Quasar Hole", Mass = 100000000000000, Cash = 370000000000000, Speed = 230000000, Image = "rbxassetid://125203113160467", Color = Color3.fromRGB(70, 170, 255) }, { Name = "Hypernova Hole", Mass = 400000000000000, Cash = 1400000000000000, Speed = 500000000, Image = "rbxassetid://89166174749298", Color = Color3.fromRGB(255, 170, 40) }, { Name = "Omega Hole", Mass = 1500000000000000, Cash = 4900000000000000, Speed = 1000000000, Image = "rbxassetid://100731171382593", Color = Color3.fromRGB(190, 90, 255) }, { Name = "Void Hole", Mass = 4000000000000000, Cash = 1.2e16, Speed = 2000000000, Image = "rbxassetid://89686761856126", Color = Color3.fromRGB(200, 220, 255) }, { Name = "Eclipse Hole", Mass = 1.2e16, Cash = 3.5e16, Speed = 3500000000, Image = "rbxassetid://107192873624365", Color = Color3.fromRGB(255, 100, 55) }, { Name = "Infinity Hole", Mass = 3.5e16, Cash = 9.8e16, Speed = 6000000000, Image = "rbxassetid://71638339011499", Color = Color3.fromRGB(255, 85, 190) } }, TrailRarity = { { Name = "Common", Color = Color3.fromRGB(235, 235, 240) }, { Name = "Uncommon", Color = Color3.fromRGB(90, 235, 60) }, { Name = "Uncommon", Color = Color3.fromRGB(90, 235, 60) }, { Name = "Rare", Color = Color3.fromRGB(60, 170, 255) }, { Name = "Rare", Color = Color3.fromRGB(60, 170, 255) }, { Name = "Epic", Color = Color3.fromRGB(205, 80, 255) }, { Name = "Epic", Color = Color3.fromRGB(205, 80, 255) }, { Name = "Epic", Color = Color3.fromRGB(205, 80, 255) }, { Name = "Legendary", Color = Color3.fromRGB(255, 70, 60) }, { Name = "Legendary", Color = Color3.fromRGB(255, 70, 60) }, { Name = "Mythic", Color = Color3.fromRGB(255, 220, 40) }, { Name = "Mythic", Color = Color3.fromRGB(255, 220, 40) } }, PrizeRarity = { { Name = "Common", Color = Color3.fromRGB(235, 235, 240) }, { Name = "Uncommon", Color = Color3.fromRGB(90, 235, 60) }, { Name = "Rare", Color = Color3.fromRGB(60, 170, 255) }, { Name = "Epic", Color = Color3.fromRGB(205, 80, 255) }, { Name = "Legendary", Color = Color3.fromRGB(255, 70, 60) }, { Name = "Mythic", Color = Color3.fromRGB(255, 220, 40) } }, Chase = { HeadStart = 0.6, AlertSlack = 0.15, ChaseAt = 0.6, DashAt = 10, CatchShare = 0.85, CatchPast = 20, HubMargin = 25, PaceFloor = 0.6, DeeperClose = 0.25, KeepUpGain = 26, KeepUpFactor = 8, ReAlertGrace = 5, DashRadius = 7, DashClearance = 1.5, CatchRadius = 5, StillSpeed = 2, RagdollTime = 2.5, KnockSpeed = 45, KnockUp = 26, HitsToBreak = 0, PauseAfterHit = 0.8, FastFactor = 2.5, ReturnSpeed = 150, FetchSpeed = 150, CarrySpeed = 120, Roam = { Speed = 11, PerStud = 0.45, PauseMin = 1.5, PauseMax = 4, LegMin = 25, LegMax = 110, EdgeMargin = 10, DecorClear = 3, FarPart = 0.3333333333333333 } }, PrizeSpots = { ScatterFrom = 4, FarShare = 0.3333333333333333, Spacing = 24, EdgeMargin = 14, DecorClear = 5, ClusterRadius = 26, ClusterSpacing = 9, Seed = 1511, Count = { 8, 8, 8, 12, 12, 12, 12, 12, 12, 12, 12 } }, Bat = { Cooldown = 1, HitDelay = 0.33, Swing = 1, Reach = 13.5, Arc = -0.3, Close = 5.5, RagdollTime = 3, KnockSpeed = 45, KnockUp = 28 }, Item = { RespawnMin = 6, RespawnMax = 12, PromptHold = 0.3, RerollAfter = 150, DevLife = 3600, FarHalfFrom = 5, PromptDistance = 9, HoldUp = 0.7, HoldBottom = -0.3, HoldReach = 1.9, HoldOut = 1, LabelDistance = 80 }, MassRoll = { Spread = 1.4, BigChance = 0.18, TailExp = 1, Max = 1000, SizeExp = 0.5, MaxStuds = 100, SizeMax = 30, ZoneGrowth = 0.11, Tiers = { { Name = "COLOSSAL", Min = 300, Color = Color3.fromRGB(255, 70, 70) }, { Name = "GIGANTIC", Min = 50, Color = Color3.fromRGB(255, 150, 40) }, { Name = "MASSIVE", Min = 10, Color = Color3.fromRGB(196, 110, 255) }, { Name = "HEAVY", Min = 2, Color = Color3.fromRGB(80, 190, 255) } } }, GuideFeeds = 3, TutorialGrowth = 2, HubArea = { Name = "Safe Zone", Emoji = "\240\159\152\140" }, Zones = { { Name = "Dog Park", Emoji = "\240\159\152\132", Guardian = "Mail Carrier", Recommended = 10, GuardianSpeed = 13, Difficulty = "Easy", Color = Color3.fromRGB(120, 204, 84), Lenient = { HeadStart = 2, Gap = 6, StillSpeed = 2 }, Items = { { Name = "Kite", Model = "Kite", Mass = 1, Weight = 30 }, { Name = "Garden Gnome", Model = "GardenGnome", Mass = 2, Weight = 26 }, { Name = "Picnic Basket", Model = "PicnicBasket", Mass = 3, Weight = 22 }, { Name = "Fire Hydrant", Model = "FireHydrant", Mass = 4, Weight = 19 }, { Name = "Park Bench", Model = "ParkBench", Mass = 6, Weight = 15 }, { Name = "Swing Set", Model = "SwingSet", Mass = 8, Weight = 12 }, { Name = "Hot Dog Cart", Model = "HotDogCart", Mass = 10, Weight = 9 }, { Name = "Park Fountain", Model = "ParkFountain", Mass = 15, Weight = 6 } } }, { Name = "Frost", Emoji = "\240\159\153\130", Guardian = "Yeti Trapper", Recommended = 700, Difficulty = "Medium", Color = Color3.fromRGB(150, 205, 245), Items = { { Name = "Hot Cocoa Mug", Model = "HotCocoaMug", Mass = 30, Weight = 30 }, { Name = "Snow Globe", Model = "SnowGlobe", Mass = 40, Weight = 26 }, { Name = "Ice Skates", Model = "IceSkates", Mass = 50, Weight = 22 }, { Name = "Penguin", Model = "Penguin", Mass = 70, Weight = 19 }, { Name = "Sled", Model = "Sled", Mass = 90, Weight = 15 }, { Name = "Snowmobile", Model = "Snowmobile", Mass = 120, Weight = 12 }, { Name = "Ice Fishing Hut", Model = "IceFishingHut", Mass = 150, Weight = 9 }, { Name = "Frozen Mammoth", Model = "FrozenMammoth", Mass = 200, Weight = 6 } } }, { Name = "Ocean", Emoji = "\240\159\152\144", Guardian = "Deep-Sea Diver", Recommended = 7500, Difficulty = "Hard", Color = Color3.fromRGB(70, 160, 255), Items = { { Name = "Pirate Hat", Model = "PirateHat", Mass = 400, Weight = 30 }, { Name = "Message in a Bottle", Model = "MessageInABottle", Mass = 600, Weight = 26 }, { Name = "Life Ring", Model = "LifeRing", Mass = 800, Weight = 22 }, { Name = "Diving Helmet", Model = "DivingHelmet", Mass = 1000, Weight = 19 }, { Name = "Ship\'s Wheel", Model = "ShipsWheel", Mass = 1500, Weight = 15 }, { Name = "Anchor", Model = "Anchor", Mass = 2000, Weight = 12 }, { Name = "Treasure Chest", Model = "TreasureChest", Mass = 2500, Weight = 9 }, { Name = "Submarine", Model = "Submarine", Mass = 3500, Weight = 6 } } }, { Name = "Candy", Emoji = "\240\159\152\159", Guardian = "Gingerbread Warden", Recommended = 60000, Difficulty = "Extra Hard", Color = Color3.fromRGB(250, 150, 206), Items = { { Name = "Wrapped Candy", Model = "WrappedCandy", Mass = 5000, Weight = 30 }, { Name = "Donut", Model = "Donut", Mass = 7000, Weight = 26 }, { Name = "Cupcake", Model = "Cupcake", Mass = 9000, Weight = 22 }, { Name = "Gingerbread Man", Model = "GingerbreadMan", Mass = 12000, Weight = 19 }, { Name = "Gumball Machine", Model = "GumballMachine", Mass = 18000, Weight = 15 }, { Name = "Ice Cream Sundae", Model = "IceCreamSundae", Mass = 25000, Weight = 12 }, { Name = "Birthday Cake", Model = "BirthdayCake", Mass = 40000, Weight = 9 }, { Name = "Gingerbread House", Model = "GingerbreadHouse", Mass = 60000, Weight = 6 } } }, { Name = "Lava", Emoji = "\240\159\152\173", Guardian = "Ember Dragon", Recommended = 290000, Difficulty = "Insane", Color = Color3.fromRGB(255, 120, 60), Items = { { Name = "Magma Rock", Model = "MagmaRock", Mass = 120000, Weight = 30 }, { Name = "Lava Lamp", Model = "LavaLamp", Mass = 200000, Weight = 26 }, { Name = "Dragon Egg", Model = "DragonEgg", Mass = 300000, Weight = 22 }, { Name = "Molten Anvil", Model = "MoltenAnvil", Mass = 400000, Weight = 19 }, { Name = "Fire Totem", Model = "FireTotem", Mass = 600000, Weight = 15 }, { Name = "Lava Cauldron", Model = "LavaCauldron", Mass = 800000, Weight = 12 }, { Name = "Dragon Skull", Model = "DragonSkull", Mass = 1200000, Weight = 9 }, { Name = "Obsidian Throne", Model = "ObsidianThrone", Mass = 1500000, Weight = 6 } } }, { Name = "Robot", Emoji = "\240\159\152\160", Guardian = "Robo-Warden", Recommended = 2600000, Difficulty = "Savage", Color = Color3.fromRGB(170, 186, 204), Items = { { Name = "Battery", Model = "Battery", Mass = 1200000, Weight = 30 }, { Name = "Golden Gear", Model = "GoldenGear", Mass = 2000000, Weight = 26 }, { Name = "Helper Bot", Model = "HelperBot", Mass = 3000000, Weight = 22 }, { Name = "Retro Computer", Model = "RetroComputer", Mass = 4000000, Weight = 19 }, { Name = "Robot Arm", Model = "RobotArm", Mass = 6000000, Weight = 15 }, { Name = "Arcade Cabinet", Model = "ArcadeCabinet", Mass = 8000000, Weight = 12 }, { Name = "Power Core", Model = "PowerCore", Mass = 12000000, Weight = 9 }, { Name = "Giant Mech", Model = "GiantMech", Mass = 15000000, Weight = 6 } } }, { Name = "Dino Jungle", Emoji = "\240\159\166\150", Guardian = "T-Rex", Recommended = 30000000, Difficulty = "Primal", Color = Color3.fromRGB(40, 180, 140), Items = { { Name = "Amber Chunk", Model = "AmberChunk", Mass = 12000000, Weight = 30 }, { Name = "Trilobite Fossil", Model = "TrilobiteFossil", Mass = 20000000, Weight = 26 }, { Name = "Dino Egg Nest", Model = "DinoEggNest", Mass = 30000000, Weight = 22 }, { Name = "Stone Wheel", Model = "StoneWheel", Mass = 40000000, Weight = 19 }, { Name = "Baby Raptor", Model = "BabyRaptor", Mass = 60000000, Weight = 15 }, { Name = "Triceratops Skull", Model = "TriceratopsSkull", Mass = 80000000, Weight = 12 }, { Name = "Mini Volcano", Model = "MiniVolcano", Mass = 120000000, Weight = 9 }, { Name = "Ankylosaurus", Model = "Ankylosaurus", Mass = 150000000, Weight = 6 } } }, { Name = "Space", Emoji = "\240\159\152\136", Guardian = "Alien Abductor", Recommended = 200000000, RewardScale = 0.05, Difficulty = "Demon", Color = Color3.fromRGB(160, 130, 255), Items = { { Name = "Meteorite", Model = "Meteorite", Mass = 120000000, Weight = 30 }, { Name = "Ray Gun", Model = "RayGun", Mass = 200000000, Weight = 26 }, { Name = "Astronaut Helmet", Model = "AstronautHelmet", Mass = 300000000, Weight = 22 }, { Name = "Alien Egg", Model = "AlienEgg", Mass = 400000000, Weight = 19 }, { Name = "Moon Rover", Model = "MoonRover", Mass = 600000000, Weight = 15 }, { Name = "Rocket Ship", Model = "RocketShip", Mass = 800000000, Weight = 12 }, { Name = "Mini Sun", Model = "MiniSun", Mass = 1200000000, Weight = 9 }, { Name = "Baby Black Hole", Model = "BabyBlackHole", Mass = 1500000000, Weight = 6 } } }, { Name = "Spooky", Emoji = "\240\159\146\128", Guardian = "Grim Reaper", Recommended = 1200000000, RewardScale = 0.05, Difficulty = "Impossible", Color = Color3.fromRGB(185, 140, 255), Items = { { Name = "Candle", Model = "Candle", Mass = 12000000000, Weight = 30 }, { Name = "Potion Bottle", Model = "PotionBottle", Mass = 20000000000, Weight = 26 }, { Name = "Jack-o\'-Lantern", Model = "JackOLantern", Mass = 30000000000, Weight = 22 }, { Name = "Spell Book", Model = "SpellBook", Mass = 40000000000, Weight = 19 }, { Name = "Witch\'s Cauldron", Model = "WitchsCauldron", Mass = 60000000000, Weight = 15 }, { Name = "Grandfather Clock", Model = "GrandfatherClock", Mass = 80000000000, Weight = 12 }, { Name = "Coffin", Model = "Coffin", Mass = 120000000000, Weight = 9 }, { Name = "Ghost Ship", Model = "GhostShip", Mass = 150000000000, Weight = 6 } } }, { Name = "Magical Forest", Emoji = "\240\159\167\154", Guardian = "Fairy Queen", Recommended = 46000000000, RewardScale = 0.05, Difficulty = "Mythic", Color = Color3.fromRGB(255, 150, 220), Items = { { Name = "Acorn Teacup", Model = "AcornTeacup", Mass = 120000000000, Weight = 30 }, { Name = "Pixie Dust Jar", Model = "PixieDustJar", Mass = 200000000000, Weight = 26 }, { Name = "Glowing Mushroom", Model = "GlowingMushroom", Mass = 300000000000, Weight = 22 }, { Name = "Fairy Lantern", Model = "FairyLantern", Mass = 400000000000, Weight = 19 }, { Name = "Golden Harp", Model = "GoldenHarp", Mass = 600000000000, Weight = 15 }, { Name = "Toadstool House", Model = "ToadstoolHouse", Mass = 800000000000, Weight = 12 }, { Name = "Unicorn", Model = "Unicorn", Mass = 1200000000000, Weight = 9 }, { Name = "Wishing Tree Sapling", Model = "WishingTreeSapling", Mass = 1500000000000, Weight = 6 } } }, { Name = "Pharaoh\'s Tomb", Emoji = "\240\159\143\186", Guardian = "Jackal Tomb Guard", Recommended = 138000000000, RewardScale = 0.05, Difficulty = "Cursed", Color = Color3.fromRGB(255, 196, 70), Items = { { Name = "Scarab Amulet", Model = "ScarabAmulet", Mass = 1200000000000, Weight = 30 }, { Name = "Golden Ankh", Model = "GoldenAnkh", Mass = 2000000000000, Weight = 26 }, { Name = "Canopic Jar", Model = "CanopicJar", Mass = 3000000000000, Weight = 22 }, { Name = "Golden Death Mask", Model = "GoldenDeathMask", Mass = 4000000000000, Weight = 19 }, { Name = "Bastet Cat Statue", Model = "BastetCatStatue", Mass = 6000000000000, Weight = 15 }, { Name = "Pharaoh\'s Throne", Model = "PharaohsThrone", Mass = 8000000000000, Weight = 12 }, { Name = "Sarcophagus", Model = "Sarcophagus", Mass = 12000000000000, Weight = 9 }, { Name = "Obelisk", Model = "Obelisk", Mass = 15000000000000, Weight = 6 } } } }, ZoneLadder = { Inserted = 7, Shift = 684 }, FairyRings = { Zone = 10, Count = 3, Radius = 10, Reach = 2.5, Life = 40, In = 0.9, Out = 0.7, Spacing = 70, Margin = 22, ChaseBoost = 1.25, HitlessAt = 1.25, NoCatch = 0.6, Mults = { 2, 3, 4, 5, 6, 7, 8, 9, 10 }, Weights = { 40, 25, 14, 8, 5, 3, 2.2, 1.6, 1.2 }, Color = Color3.fromRGB(255, 120, 210), Layout = { "RingToadA", "RingStoneA", "RingToadB", "RingStoneB", "RingToadC", "RingStoneA", "RingToadA", "RingStoneB", "RingToadB", "RingStoneA", "RingToadC", "RingStoneB" }, Pump = { Lead = 0.15, Beat = 0.32, MinBeat = 0.17, Span = 1.6, Tail = 0.3, Swell = 0.08 } }, FairyQuest = { Zone = 10, Model = "Firefly", Title = "Firefly", Size = 6, Need = 5, EveryMin = 360, EveryMax = 600, Life = 45, Cooldown = 900, MinCash = 1000, MinSpeed = 100, Color = Color3.fromRGB(214, 255, 110), Wheel = { { Id = "Cash", Label = "CASH", Cash = 10, Weight = 26, Tier = 1, Color = Color3.fromRGB(110, 220, 80) }, { Id = "Speed", Label = "SPEED", Speed = 10, Weight = 24, Tier = 1, Color = Color3.fromRGB(90, 190, 255) }, { Id = "Wand", Label = "FAIRY WAND", Wand = 1, Weight = 18, Tier = 2, Color = Color3.fromRGB(255, 120, 210) }, { Id = "BigCash", Label = "BIG CASH", Cash = 30, Weight = 14, Tier = 2, Color = Color3.fromRGB(255, 206, 60) }, { Id = "Luck", Label = "SERVER LUCK", Luck = 15, Weight = 12, Tier = 2, Color = Color3.fromRGB(80, 220, 150) }, { Id = "Jackpot", Label = "JACKPOT", Cash = 60, Speed = 60, Weight = 6, Tier = 3, Color = Color3.fromRGB(190, 120, 255) } }, WandMults = { 3, 4, 5, 6, 7, 8, 9, 10 }, WandWeights = { 30, 22, 16, 11, 8, 6, 4, 3 } }, Fusion = { Zone = 6, Slots = 3, Time = 8, RevealLead = 2.4, PromptDistance = 16, UseDistance = 40, PanelDistance = 70, NoCatch = 0.8, Title = "Fusion Orb", OrbWidth = 1.25, PlateFit = 6, Mults = { 0.5, 0.75, 1, 1.25, 1.5, 2, 2.5 }, Weights = { 16, 20, 22, 18, 12, 7, 5 }, Color = Color3.fromRGB(80, 230, 255), Orb = { Base = 2.5, PerDecade = 1.1, Min = 3, Max = 24 } }, TombStones = { Zone = 11, First = 1, EveryMin = 4, EveryMax = 5, Warn = 1.2, Fall = 0.45, Lead = 0.4, MinAhead = 22, Stay = 3, Crumble = 1.1, Bump = 0.6, EdgeMargin = 4, SafeZ = -30, MaxLive = 2 }, NpcGate = 0.85, NpcGateText = "You\'re not fast enough for this yet...", TombGuide = { Zone = 11, Name = "Explorer" }, Automod = { Enabled = true, Ban = true, Message = "you were banned for suspected cheating", BanAt = 30, Decay = 0.1, Sample = 0.25, Allow = 1.25, AllowFlat = 2, BudgetSeconds = 6, BudgetFlat = 25, SpeedPoints = 2, StepCap = 12, FlyHeight = 14, FlyFall = 8, FlyGrace = 2.5, FlyPoints = 3, RayLength = 60, ChasedWindow = 1.5, SpawnGrace = 6, KnockGrace = 3, ExcuseAllow = 1, ExcuseBurst = 3, ExcusePing = 1.5, KnockFlyCap = 20, LogKeep = 30, SessionLogAt = 10, Durations = { 86400, 604800, -1 }, Exempt = { [1389285291] = true }, StealTiers = { { Share = 0.01, Chased = 10, Free = 2 }, { Share = 0.1, Chased = 5, Free = 1 } } } }

	GameData.Pass = { Name = "Weekly Pass", Image = "rbxassetid://84287404303005", ImageMissing = false, LockImage = "rbxassetid://73255064270669", TierXP = 240, TierCosts = { 40, 60, 90, 120, 160, 200, 240, 270, 275, 275, 275, 275, 275, 280, 280, 280, 285, 285, 290 }, Premium = { Product = 3738559488, Robux = 199 }, SkipTier = { Product = 3738559499, Robux = 25, Tiers = 1 }, SkipTen = { Product = 3738559513, Robux = 179, Tiers = 10 }, StealXP = 5, StealCap = 100, Skins = { Sands = { Name = "Golden Sands", Model = "Sands", Speed = 0.25, Color = Color3.fromRGB(240, 190, 90) }, Pharaoh = { Name = "Pharaoh", Model = "Pharaoh", Speed = 1, Color = Color3.fromRGB(60, 200, 190) }, CandyCane = { Name = "Candy Cane", Model = "CandyCane", Speed = 0.25, Color = Color3.fromRGB(230, 64, 76) }, Gingerbread = { Name = "Gingerbread", Model = "Gingerbread", Speed = 1, Color = Color3.fromRGB(196, 122, 62) }, BlackHolePen = { Name = "Black Hole", Model = "BlackHolePen", Speed = 24, Limited = "BlackHolePen", Color = Color3.fromRGB(150, 64, 240) }, IcePalace = { Name = "Ice Palace", Model = "IcePalace", Speed = 0.5, Shop = "Snow Shop", Color = Color3.fromRGB(120, 200, 255) } }, SkinOrder = { "BlackHolePen", "Sands", "Pharaoh", "CandyCane", "Gingerbread", "IcePalace" }, Daily = { Count = 3, XP = 100, Always = "Play" }, Weekly = { Count = 5, XP = 400, Always = "Play" }, PremiumQuestXP = 2, QuestPool = { Daily = { { Id = "Steal", Kind = "Steal", Group = "Haul", Best = true, Text = "Steal %s prize%p from %z (your best zone)", Choices = { 10, 15, 20 } }, { Id = "Escape", Kind = "Escape", Group = "Haul", Best = true, Text = "Bring %s prize%p from %z (your best zone) home while chased", Choices = { 10, 15, 20 } }, { Id = "Feed", Kind = "Feed", Group = "Haul", Text = "Feed %s prize%p to your hole", Targets = { [1] = 10, [4] = 15, [8] = 20, [10] = 25 } }, { Id = "Enchant", Kind = "Enchant", MinZone = 10, Text = "Bring %s enchanted prize%p home", Targets = { [10] = 2, [11] = 3 } }, { Id = "Box", Kind = "Box", Text = "Open %s ??? Box%e", Targets = { [1] = 1, [4] = 2, [8] = 2, [10] = 3 } }, { Id = "Core", Kind = "Core", Text = "Open %s Star Core%p", Targets = { [1] = 1, [8] = 2 } }, { Id = "Train", Kind = "Train", Text = "Run on your treadmill for %s", Choices = { 600, 900 } }, { Id = "Play", Kind = "Play", Group = "Play", Text = "Play for %s", Choices = { 1200, 1500, 1800 } } }, Weekly = { { Id = "Steal", Kind = "Steal", Group = "Haul", Best = true, Target = 100, Text = "Steal %s prizes from %z (your best zone)" }, { Id = "Escape", Kind = "Escape", Group = "Haul", Best = true, Target = 100, Text = "Bring %s prizes from %z (your best zone) home while chased" }, { Id = "Feed", Kind = "Feed", Group = "Haul", Target = 100, Text = "Feed %s prizes to your hole" }, { Id = "Box", Kind = "Box", Target = 10, Text = "Open %s ??? Boxes" }, { Id = "Core", Kind = "Core", Target = 5, Text = "Open %s Star Cores" }, { Id = "Train", Kind = "Train", Target = 3600, Text = "Run on your treadmill for %s" }, { Id = "Dailies", Kind = "Daily", Target = 10, Text = "Finish %s daily quests" }, { Id = "Play", Kind = "Play", Group = "Play", Target = 10800, Text = "Play for %s" } } }, Seasons = { { Key = "Tomb", Name = "Tomb Pass", Free = "Sands", Premium = "Pharaoh", Moon = "Mummy", Color = Color3.fromRGB(38, 76, 172), PremiumColor = Color3.fromRGB(255, 198, 64), PremiumProduct = { Product = 3738559488, Robux = 199 }, Button = "rbxassetid://84287404303005", Look = { Body = Color3.fromRGB(168, 126, 78), Glyphs = { Image = "rbxassetid://78758314326781", Transparency = 0.8, Tile = 220, Color = Color3.fromRGB(96, 66, 36) }, Frieze = { Image = "rbxassetid://133601534257754", Aspect = 1.656, Height = 38 }, Sun = { Image = "rbxassetid://114777056438750", Width = 236, Height = 59 }, Cartouche = { Image = "rbxassetid://111624516586776", Aspect = 2.27 }, Dark = Color3.fromRGB(38, 76, 172), Free = Color3.fromRGB(36, 150, 160), Tab = Color3.fromRGB(150, 110, 64), TabOn = Color3.fromRGB(38, 76, 172), Row = Color3.fromRGB(132, 94, 54), Bar = Color3.fromRGB(84, 58, 32), BarFill = Color3.fromRGB(58, 190, 182) } }, { Key = "Xmas", Name = "Christmas Pass", Title = "Christmas Pass", Days = 14, TierCosts = { 40, 60, 90, 120, 160, 200, 240, 270, 320, 320, 320, 330, 330, 330, 340, 340, 340, 350, 350, 350, 350, 360, 360, 360, 360, 370, 370, 370, 370 }, Free = "CandyCane", Premium = "Gingerbread", Moon = "Snowman", PremiumProduct = { Product = 3742787845, Robux = 199 } } }, Days = 7, Tracks = { { { { Kind = "Cash", Minutes = 1, Min = 200 }, { Kind = "Moon" } }, { { Kind = "Speed", Minutes = 1, Min = 200 }, { Kind = "Cash", Minutes = 4, Min = 200 } }, { { Kind = "Boost", Boost = "Cash", Minutes = 3 }, { Kind = "Core", Tier = 2 } }, { { Kind = "Cash", Minutes = 2, Min = 200 }, { Kind = "Speed", Minutes = 4, Min = 200 } }, { { Kind = "Core", Tier = 1 }, { Kind = "Boost", Boost = "Speed", Minutes = 8 } }, { { Kind = "Speed", Minutes = 2, Min = 200 }, { Kind = "Cash", Minutes = 6, Min = 200 } }, { { Kind = "Boost", Boost = "Speed", Minutes = 3 }, { Kind = "Moons", Count = 1 } }, { { Kind = "Cash", Minutes = 3, Min = 200 }, { Kind = "Speed", Minutes = 6, Min = 200 } }, { { Kind = "Speed", Minutes = 4, Min = 200 }, { Kind = "Core", Tier = 3 } }, { { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 10, Min = 200 } }, { { Kind = "Cash", Minutes = 4, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 15 } }, { { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Speed", Minutes = 12, Min = 200 } }, { { Kind = "Boost", Boost = "Cash", Minutes = 10 }, { Kind = "Core", Tier = 3 } }, { { Kind = "Cash", Minutes = 5, Min = 200 }, { Kind = "Moons", Count = 1 } }, { { Kind = "Core", Tier = 2 }, { Kind = "Speed", Minutes = 15, Min = 200 } }, { { Kind = "Speed", Minutes = 6, Min = 200 }, { Kind = "Cash", Minutes = 15, Min = 200 } }, { { Kind = "Cash", Minutes = 6, Min = 200 }, { Kind = "Core", Tier = 4 } }, { { Kind = "Boost", Boost = "Speed", Minutes = 5 }, { Kind = "Boost", Boost = "Speed", Minutes = 20 } }, { { Kind = "Speed", Minutes = 6, Min = 200 }, { Kind = "Core", Tier = 4 } }, { { Kind = "Skin" }, { Kind = "Skin" } } }, { { { Kind = "Cash", Minutes = 1, Min = 200 }, { Kind = "Moon" } }, { { Kind = "Speed", Minutes = 1, Min = 200 }, { Kind = "Cash", Minutes = 4, Min = 200 } }, { { Kind = "Boost", Boost = "Cash", Minutes = 3 }, { Kind = "Core", Tier = 2 } }, { { Kind = "Cash", Minutes = 2, Min = 200 }, { Kind = "Speed", Minutes = 4, Min = 200 } }, { { Kind = "Core", Tier = 1 }, { Kind = "Boost", Boost = "Speed", Minutes = 8 } }, { { Kind = "Speed", Minutes = 2, Min = 200 }, { Kind = "Cash", Minutes = 6, Min = 200 } }, { { Kind = "Boost", Boost = "Speed", Minutes = 3 }, { Kind = "Moons", Count = 1 } }, { { Kind = "Cash", Minutes = 3, Min = 200 }, { Kind = "Speed", Minutes = 6, Min = 200 } }, { { Kind = "Speed", Minutes = 3, Min = 200 }, { Kind = "Core", Tier = 3 } }, { { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 8, Min = 200 } }, { { Kind = "Cash", Minutes = 3, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 15 } }, { { Kind = "Speed", Minutes = 4, Min = 200 }, { Kind = "Speed", Minutes = 8, Min = 200 } }, { { Kind = "Boost", Boost = "Cash", Minutes = 5 }, { Kind = "Core", Tier = 3 } }, { { Kind = "Cash", Minutes = 4, Min = 200 }, { Kind = "Moons", Count = 1 } }, { { Kind = "Moons", Count = 1 }, { Kind = "Speed", Minutes = 12, Min = 200 } }, { { Kind = "Speed", Minutes = 4, Min = 200 }, { Kind = "Cash", Minutes = 10, Min = 200 } }, { { Kind = "Cash", Minutes = 4, Min = 200 }, { Kind = "Core", Tier = 3 } }, { { Kind = "Boost", Boost = "Speed", Minutes = 5 }, { Kind = "Boost", Boost = "Speed", Minutes = 20 } }, { { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 12, Min = 200 } }, { { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Core", Tier = 4 } }, { { Kind = "Cash", Minutes = 5, Min = 200 }, { Kind = "Moons", Count = 1 } }, { { Kind = "Boost", Boost = "Cash", Minutes = 8 }, { Kind = "Speed", Minutes = 12, Min = 200 } }, { { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Core", Tier = 4 } }, { { Kind = "Cash", Minutes = 5, Min = 200 }, { Kind = "Cash", Minutes = 15, Min = 200 } }, { { Kind = "Core", Tier = 3 }, { Kind = "Boost", Boost = "Cash", Minutes = 20 } }, { { Kind = "Speed", Minutes = 6, Min = 200 }, { Kind = "Speed", Minutes = 15, Min = 200 } }, { { Kind = "Boost", Boost = "Speed", Minutes = 6 }, { Kind = "Moons", Count = 1 } }, { { Kind = "Cash", Minutes = 6, Min = 200 }, { Kind = "Core", Tier = 4 } }, { { Kind = "Speed", Minutes = 6, Min = 200 }, { Kind = "Core", Tier = 5 } }, { { Kind = "Skin" }, { Kind = "Skin" } } } } }
	GameData.Daily = { Days = { { Speed = 0.75, MinSpeed = 150, Image = "" }, { Cash = 2.5, MinCash = 250, Image = "" }, { Cash = 4, MinCash = 750, Image = "" }, { Speed = 5, MinSpeed = 750, Image = "" }, { Cash = 6.5, MinCash = 2000, Image = "" }, { Speed = 7.5, MinSpeed = 1500, Image = "" }, { Cash = 15, MinCash = 5000, Speed = 15, MinSpeed = 4000, Chest = true, Image = "", Image2 = "" } } }
	GameData.Playtime = { Resume = 600, Gifts = { { At = 120, Cash = 0.5, MinCash = 100 }, { At = 300, Speed = 1, MinSpeed = 150 }, { At = 600, Boost = "Cash", Seconds = 180 }, { At = 900, Core = 1 }, { At = 1200, Cash = 1.5, MinCash = 400 }, { At = 1800, Boost = "Speed", Seconds = 180 }, { At = 2700, Core = 2 }, { At = 3600, Hidden = true, Cash = 3, MinCash = 1500, Speed = 3, MinSpeed = 1500 } } }
	GameData.Dino = { Zone = 7, Meteor = { FirstAfter = 120, Every = 300, Jitter = 45, MinGap = 45, Warn = 6, Fall = 2.2, RiseDelay = 0.5, Life = 90, MaxLive = 600, Odds = { { Tier = "HEAVY", Chance = 70 }, { Tier = "MASSIVE", Chance = 24 }, { Tier = "GIGANTIC", Chance = 5.5 }, { Tier = "COLOSSAL", Chance = 0.5 } }, Room = 60, EdgeMargin = 12, EndMargin = 50, PadClear = 22, PadFront = 40, DecorClear = 8, FlatDecor = 1.5, FeetClear = 26, ItemClear = 8, GuardClear = 20, Tries = 400, RetryAfter = 10, CraterRadius = 18, RockSize = 7, FallHeight = 320, Slant = 0.7, ViewRange = 1100, ShakeRange = 150, Shake = 1.5, Linger = 2.5, Look = { HEAVY = 1, MASSIVE = 1.15, GIGANTIC = 1.35, COLOSSAL = 1.6 }, LabelPerStud = 8, LabelMax = 500 } }
	GameData.WorldEvent = { Interval = 900, Duration = 150, Order = { "Gigantification", "GoldRain", "DiamondRain" }, ChristmasOrder = { "Gigantification", "GoldRain", "Snowstorm", "DiamondRain" }, ConsoleOrder = { "Gigantification", "GoldRain", "DiamondRain", "Snowstorm" }, Definitions = { Gigantification = { Name = "GIGANTIFICATION", Image = "rbxassetid://92058701124642", Description = "5x SIZE LUCK", SizeLuck = 5, Color = Color3.fromRGB(185, 95, 255) }, GoldRain = { Name = "GOLD RAIN", Image = "rbxassetid://138977620501366", Description = "GOLD PRIZES: 3x WEIGHT", Chance = 0.15, Mutation = "Gold", Multiplier = 3, Color = Color3.fromRGB(255, 210, 55) }, DiamondRain = { Name = "DIAMOND RAIN", Image = "rbxassetid://95533708980408", Description = "DIAMOND PRIZES: 10x WEIGHT", Chance = 0.15, Mutation = "Diamond", Multiplier = 10, Color = Color3.fromRGB(90, 225, 255) }, Snowstorm = { Name = "SNOWSTORM", Description = "FROSTED PRIZES: 5x WEIGHT", Chance = 0.15, Mutation = "Frost", Multiplier = 5, Christmas = true } } }
	GameData.Christmas = { Start = DateTime.fromUniversalTime(2026, 12, 10, 0, 0, 0).UnixTimestamp, End = DateTime.fromUniversalTime(2027, 1, 2, 0, 0, 0).UnixTimestamp, Day1 = DateTime.fromUniversalTime(2026, 12, 11, 0, 0, 0).UnixTimestamp, Doors = 14, Calendar = { Key = "Xmas2026", Rewards = { { Kind = "Moons", Count = 1 }, { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 15 }, { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 10, Min = 200 }, { Kind = "Boost", Boost = "Speed", Minutes = 15 }, { Kind = "Moons", Count = 1 }, { Kind = "Speed", Minutes = 10, Min = 200 }, { Kind = "Core", Tier = 3 }, { Kind = "Cash", Minutes = 15, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 30 }, { Kind = "Core", Tier = 4 }, { Kind = "Moons", Count = 1 }, { Kind = "Moon", Moon = "Rudolph" } } }, Presents = { Chance = 0.4, PassXP = 25, BoxModel = "PresentBox", Title = "Present", Prizes = { { Name = "Teddy Bear", Model = "TeddyBear", Size = 7 }, { Name = "Toy Train", Model = "ToyTrain", Size = 9 }, { Name = "Rocking Horse", Model = "RockingHorse", Size = 9 }, { Name = "Nutcracker Soldier", Model = "NutcrackerSoldier", Size = 9 }, { Name = "Santa\'s Sleigh", Model = "SantasSleigh", Size = 12 } }, Sleigh = { Model = "SantaSleigh", Height = 55, Speed = 70, Far = 700, MaxSleighs = 3 } }, Snowstorm = { Color = Color3.fromRGB(170, 225, 255) }, Hub = { Folder = "ChristmasDecor", Grow = 0.9, Shrink = 0.6, Stagger = 0.12, Pieces = { { Model = "ChristmasTree", Yaw = 0, Pos = { 0, 0, 88 } }, { Model = "PresentPile", Yaw = 25, Pos = { -12, 0, 97 } }, { Model = "PresentPile", Yaw = -150, Pos = { 12, 0, 80 } }, { Model = "SnowShop", Yaw = 0, Ring = 32, Pos = { 0, 0, 60 }, Solid = { { 4.7, -0.3, 16.4, 12.5, 15.6 }, { -8.7, 0.2, 8.4, 1.2, 12.7 } } }, { Model = "CandyCaneLamp", Yaw = -90, Pos = { -36, 0, 28 } }, { Model = "CandyCaneLamp", Yaw = 90, Pos = { 36, 0, 28 } }, { Model = "CandyCaneLamp", Yaw = -90, Pos = { -36, 0, 54 } }, { Model = "CandyCaneLamp", Yaw = 90, Pos = { 36, 0, 54 } }, { Model = "CandyCaneLamp", Yaw = -90, Pos = { -36, 0, 80 } }, { Model = "CandyCaneLamp", Yaw = 90, Pos = { 36, 0, 80 } }, { Model = "CandyCaneLamp", Yaw = -90, Pos = { -36, 0, 98 } }, { Model = "CandyCaneLamp", Yaw = 90, Pos = { 36, 0, 98 } }, { Model = "Snowman", Yaw = -30, Pos = { -124, 0, 22 } }, { Model = "Snowman", Yaw = 30, Pos = { 124, 0, 22 } }, { Model = "SnowPile", Yaw = 0, Pos = { -128, 0, 9 } }, { Model = "SnowPile", Yaw = 90, Pos = { -130, 0, 100 } }, { Model = "SnowPile", Yaw = -90, Pos = { 130, 0, 100 } }, { Model = "SnowPile", Yaw = 20, Pos = { -124, 0, 176 } }, { Model = "SnowPile", Yaw = -20, Pos = { 124, 0, 176 } }, { Model = "SnowPile", Yaw = 10, Pos = { -100, 0, 196 } }, { Model = "SnowPile", Yaw = -40, Pos = { -50, 0, 198 } }, { Model = "SnowPile", Yaw = 90, Pos = { 0, 0, 196 } }, { Model = "SnowPile", Yaw = 40, Pos = { 50, 0, 198 } }, { Model = "SnowPile", Yaw = -10, Pos = { 100, 0, 196 } }, { Model = "Garland", Yaw = 0, Hang = true, Pos = { -100, 31, 212 } }, { Model = "Garland", Yaw = 0, Hang = true, Pos = { -50, 31, 212 } }, { Model = "Garland", Yaw = 0, Hang = true, Pos = { 0, 31, 212 } }, { Model = "Garland", Yaw = 0, Hang = true, Pos = { 50, 31, 212 } }, { Model = "Garland", Yaw = 0, Hang = true, Pos = { 100, 31, 212 } }, { Model = "Garland", Yaw = -90, Hang = true, Pos = { -137, 31, 60 } }, { Model = "Garland", Yaw = -90, Hang = true, Pos = { -137, 31, 150 } }, { Model = "Garland", Yaw = 90, Hang = true, Pos = { 137, 31, 60 } }, { Model = "Garland", Yaw = 90, Hang = true, Pos = { 137, 31, 150 } } }, Twinkle = { Period = 1.6, Dim = 0.35 } }, Snow = { Height = 45, Size = 170, Rate = 70, MinQuality = 4, Area = { MinX = -150, MaxX = 150, MinZ = -10, MaxZ = 225 } }, Ground = { Fade = 2.5, Hub = Color3.fromRGB(232, 240, 248), Pens = Color3.fromRGB(248, 251, 255) }, Hats = { Model = "SantaHat", Width = 1.7, Sit = 0.72, Tilt = 14, Grow = 0.8 }, Images = { PassButton = "rbxassetid://123630704753266", CalendarButton = "rbxassetid://112000220073845", CalendarDoor = "rbxassetid://95754435015651", CalendarHeader = "rbxassetid://79771056541841", Snowstorm = "rbxassetid://97864731846033", PassFrieze = "rbxassetid://103531875652553", PassPattern = "rbxassetid://115895261702677", PassEmblem = "rbxassetid://132554446512133", PassBadge = "rbxassetid://112430533741764", CardRibbonH = "rbxassetid://77610606075047", CardRibbonV = "rbxassetid://131407849212969", CardKnot = "rbxassetid://97355952790045", CardBow = "rbxassetid://118667183708156", CalendarRibbon = "rbxassetid://134765449646562", CalendarBow = "rbxassetid://135102435217524", CalendarFlake = "rbxassetid://94521837051137", CalendarSnowCap = "rbxassetid://110661182504930", CalendarHollyL = "rbxassetid://87764677170578", CalendarHollyR = "rbxassetid://118221140797763", CalendarSparkle = "rbxassetid://94551304353406", Snowflake = "rbxassetid://74808057657026", SnowButton = "rbxassetid://106355911894333", SkyFlyover = "rbxassetid://123806305829958", SkyLights = "rbxassetid://138874701771659", Pack1 = "rbxassetid://115409942240715", Pack2 = "rbxassetid://75774750408766", Pack3 = "rbxassetid://130336053623071", Pack4 = "rbxassetid://129499998120634", TreatCocoa = "rbxassetid://110404497185077", TreatCookie = "rbxassetid://122746527664663", TreatOrnament = "rbxassetid://116929782781520", TreatStocking = "rbxassetid://138523395105509", TreatMoonRoll = "rbxassetid://91934666774573", TreatEpicCore = "rbxassetid://116897809660616", TreatLegendCore = "rbxassetid://128133161341197", TreatMythicCore = "rbxassetid://125933783280112", SnowFrozenHole = "rbxassetid://131225141168434" }, XmasCore = { Enabled = true, Model = "XmasCore", Loose = "XmasCoreLoose", Burst = "XmasCoreBurst", Pass = 2.6, DropAt = 0.47, Fall = 0.5, Snow = 70, Start = Color3.fromRGB(200, 30, 42), Night = Color3.fromRGB(10, 16, 40) }, Flakes = { Key = "Xmas2026", ConvertSeconds = 6, FrostMult = 2, Present = 20, Calendar = 150, ShopClose = DateTime.fromUniversalTime(2027, 1, 5, 0, 0, 0).UnixTimestamp, Feed = { 2, 3, 3, 4, 5, 5, 6, 7, 7, 7, 8 }, Drift = { Value = 4, Every = 40, Jitter = 10, Idle = 30, Side = 22, Fall = 2.2, Life = 28, Reach = 7.5, Ahead = { 30, 80 } }, Forever = { { Id = "Frostbite", Name = "Frostbite Moon", Price = 3000, Kind = "Moon", Moon = "Frostbite", Text = "+50% ALL" }, { Id = "IcePalace", Name = "Ice Palace Pen", Price = 4000, Kind = "Skin", Skin = "IcePalace", Text = "+50% SPEED" }, { Id = "FrozenHole", Name = "Frozen Hole", Price = 6000, Kind = "Look", Text = "COSMETIC ONLY" }, { Id = "NorthStar", Name = "North Star Moon", Price = 10000, Kind = "Moon", Moon = "NorthStar", Text = "+100% ALL" } }, Treats = { { Id = "Cocoa", Name = "Hot Cocoa", Price = 250, Limit = 3, Text = "2x CASH 30m", Reward = { Kind = "Boost", Boost = "Cash", Minutes = 30 } }, { Id = "Cookie", Name = "Gingerbread Cookie", Price = 250, Limit = 3, Text = "2x SPEED 30m", Reward = { Kind = "Boost", Boost = "Speed", Minutes = 30 } }, { Id = "Ornament", Name = "Lucky Ornament", Price = 400, Limit = 2, Text = "2x LUCK 15m", Reward = { Kind = "Boost", Boost = "Luck", Minutes = 15 } }, { Id = "Stocking", Name = "Stocking", Price = 300, Limit = 2, Text = "45m OF CASH", Reward = { Kind = "Cash", Minutes = 45, Min = 200 } }, { Id = "EpicCore", Name = "Epic Star Core", Price = 800, Limit = 2, Text = "EPIC CORE", Reward = { Kind = "Core", Tier = 3 } }, { Id = "LegendCore", Name = "Legendary Star Core", Price = 2000, Limit = 1, Text = "LEGENDARY CORE", Reward = { Kind = "Core", Tier = 4 } }, { Id = "MoonRoll", Name = "Christmas Moon", Price = 1200, Limit = 1, Text = "1 MOON ROLL", Reward = { Kind = "Moons", Count = 1 } }, { Id = "MythicCore", Name = "Mythic Star Core", Price = 5000, Limit = 1, Once = true, Text = "ONCE PER EVENT", Reward = { Kind = "Core", Tier = 5 } } }, Packs = { { Flakes = 500, Product = 3742397960, Robux = 49, Color = Color3.fromRGB(60, 140, 215) }, { Flakes = 1500, Product = 3742398024, Robux = 129, Tag = "POPULAR", Color = Color3.fromRGB(40, 160, 150) }, { Flakes = 5000, Product = 3742398037, Robux = 399, Color = Color3.fromRGB(120, 70, 200) }, { Flakes = 25000, Product = 3742398050, Robux = 1749, Was = 2450, Tag = "BEST VALUE", Color = Color3.fromRGB(215, 150, 30) } }, Board = { Store = "BH_Snowflakes_Xmas2026", Rows = 8, Write = 90, Read = 90 }, FrozenHole = { Turn = 1.2, Color = Color3.fromRGB(120, 200, 255), Tint = { Disk = 0.55, DiskInner = 0.4, Halo = 0.65, Glow = 0.6 } } }, Sky = { Every = 900, Offset = 450, Rotation = { "Flyover", "Lights" }, Events = { Flyover = { Name = "SANTA\'S FLYOVER", Seconds = 60, Height = 70, Parcel = 60, Description = "A PRESENT FOR EVERYONE IN THE LANE!", Side = { 8, 18 }, Trail = { Value = 1, PerPlayer = 40, Side = 20, Fall = 2.4, Life = 15, Reach = 7, Gap = { 0.1, 0.4 } }, Color = Color3.fromRGB(230, 50, 60) }, Lights = { Name = "NORTHERN LIGHTS", Seconds = 120, Mult = 3, Description = "3x SNOWFLAKES!", Color = Color3.fromRGB(90, 240, 170) } } } }
	GameData.Cosmos = { Tiers = { { Id = "Common", Name = "Common", Crack = 120, Skip = 3736214330, Robux = 9, Color = Color3.fromRGB(235, 235, 240) }, { Id = "Rare", Name = "Rare", Crack = 900, Skip = 3736214433, Robux = 19, Color = Color3.fromRGB(60, 170, 255) }, { Id = "Epic", Name = "Epic", Crack = 3600, Skip = 3736214444, Robux = 49, Color = Color3.fromRGB(205, 80, 255) }, { Id = "Legendary", Name = "Legendary", Crack = 14400, Skip = 3736214454, Robux = 99, Color = Color3.fromRGB(255, 70, 60) }, { Id = "Mythic", Name = "Mythic", Crack = 43200, Skip = 3736214468, Robux = 199, Color = Color3.fromRGB(255, 220, 40) } }, CoreBuy = { { Product = 3742210894, Robux = 19 }, { Product = 3742210954, Robux = 39 }, { Product = 3742210973, Robux = 79 }, { Product = 3742210989, Robux = 149 }, { Product = 3742211002, Robux = 299 } }, TierPerk = { 0.05, 0.1, 0.15, 0.25, 0.5 }, Perks = { Cash = { Name = "Cash", Attribute = "MoonCash", Color = Color3.fromRGB(110, 255, 60) }, Speed = { Name = "Speed", Attribute = "MoonSpeed", Color = Color3.fromRGB(150, 220, 255) }, Luck = { Name = "Luck", Attribute = "MoonLuck", Color = Color3.fromRGB(80, 230, 150) }, Mass = { Name = "Mass", Attribute = "MoonMass", Color = Color3.fromRGB(255, 160, 70) } }, PerkOrder = { "Cash", "Speed", "Mass", "Luck" }, Moons = { { Id = "Rock", Name = "Rock Moon", Tier = 1, Perk = "Luck", Model = "RockMoon" }, { Id = "Cheese", Name = "Cheese Moon", Tier = 1, Perk = "Cash", Model = "CheeseMoon" }, { Id = "Snowball", Name = "Snowball Moon", Tier = 1, Perk = "Speed", Model = "SnowballMoon" }, { Id = "Cookie", Name = "Cookie Moon", Tier = 1, Perk = "Mass", Model = "CookieMoon" }, { Id = "Ice", Name = "Ice Moon", Tier = 2, Perk = "Speed", Model = "IceMoon" }, { Id = "Ocean", Name = "Ocean Moon", Tier = 2, Perk = "Cash", Model = "OceanMoon" }, { Id = "Candy", Name = "Candy Moon", Tier = 2, Perk = "Luck", Model = "CandyMoon" }, { Id = "Jungle", Name = "Jungle Moon", Tier = 2, Perk = "Mass", Model = "JungleMoon" }, { Id = "Lava", Name = "Lava Moon", Tier = 3, Perk = "Speed", Model = "LavaMoon" }, { Id = "Crystal", Name = "Crystal Moon", Tier = 3, Perk = "Luck", Model = "CrystalMoon" }, { Id = "Mech", Name = "Mech Moon", Tier = 3, Perk = "Cash", Model = "MechMoon" }, { Id = "Ghost", Name = "Ghost Moon", Tier = 3, Perk = "Mass", Model = "GhostMoon" }, { Id = "Scarab", Name = "Scarab Moon", Tier = 3, Perk = "Luck", Model = "ScarabMoon", Tomb = true }, { Id = "AmberMoon", Name = "Amber Moon", Tier = 3, Perk = "Cash", Model = "AmberMoon", Dino = true }, { Id = "RingedGas", Name = "Ringed Gas Moon", Tier = 4, Perk = "Speed", Model = "RingedGasMoon" }, { Id = "Aurora", Name = "Aurora Moon", Tier = 4, Perk = "Mass", Model = "AuroraMoon" }, { Id = "Golden", Name = "Golden Moon", Tier = 4, Perk = "Cash", Model = "GoldenMoon" }, { Id = "Fairy", Name = "Fairy Moon", Tier = 4, Perk = "Luck", Model = "FairyMoon" }, { Id = "Pyramid", Name = "Pyramid Moon", Tier = 4, Perk = "Mass", Model = "PyramidMoon", Tomb = true }, { Id = "Ankh", Name = "Ankh Moon", Tier = 4, Perk = "Speed", Model = "AnkhMoon", Tomb = true }, { Id = "DinoEggMoon", Name = "Dino Egg Moon", Tier = 4, Perk = "Speed", Model = "DinoEggMoon", Dino = true, Face = true }, { Id = "Galaxy", Name = "Galaxy Moon", Tier = 5, Perk = "Speed", Model = "GalaxyMoon" }, { Id = "Eclipse", Name = "Eclipse Moon", Tier = 5, Perk = "Luck", Model = "EclipseMoon" }, { Id = "BlackHole", Name = "Binary Star Moon", Tier = 5, Perk = "Cash", Model = "BinaryStarMoon" }, { Id = "Prism", Name = "Prism Moon", Tier = 5, Perk = "Mass", Model = "PrismMoon" }, { Id = "Pharaoh", Name = "Pharaoh Moon", Tier = 5, Perk = "Cash", Model = "PharaohMoon", Tomb = true }, { Id = "EyeOfRa", Name = "Eye of Ra Moon", Tier = 5, Perk = "Luck", Model = "EyeOfRaMoon", Tomb = true }, { Id = "TRexMoon", Name = "T-Rex Moon", Tier = 5, Perk = "Mass", Model = "TRexMoon", Dino = true, Face = true } }, VipMoon = { Id = "Vip", Name = "VIP Moon", Perk = "Mass", Value = 1, Model = "VipMoon", Vip = true, Color = Color3.fromRGB(170, 70, 230) }, LimitedMoon = { Id = "EventHorizon", Name = "Black Hole Moon", Tier = 5, Perk = "All", Value = 10, Model = "EventHorizonMoon", Limited = "BlackHoleMoon", Color = Color3.fromRGB(255, 84, 214) }, MaxStars = 5, StarStep = 0.5, Equip = 3, MoonSlot = { Max = 5, Refund = 2, Product = 3742210864, Robux = 99, Tiers = { { Product = 3742210864, Robux = 99 }, { Product = 3742712297, Robux = 199 }, { Product = 3742712375, Robux = 349 }, { Product = 3742712384, Robux = 549 }, { Product = 3742712395, Robux = 799 } } }, DupeMinutes = { 5, 15, 45, 120, 360 }, Orbit = { Radius = 2.1, Size = 0.55, MinSize = 2.5, Speed = 0.6, Tilt = 0.25, Lift = 1.3, LiftMin = 6 }, MoonReward = { 2, 3, 5, 8, 12 }, SetReward = { 5, 8, 12, 20, 30 }, Mystery = { Every = 180, FirstAfter = 90, PrivateUpTo = 3, MassMult = 1.5, BoxModel = "DarkMatterBox", BoxSize = 5, Margin = 18, FarShare = 0.5, Title = "??? Box", OddsTol = 0.1, Prizes = { { { Name = "Golden Dog Trophy", Model = "GoldenDogTrophy", Size = 8 }, { Name = "Hot Air Balloon", Model = "HotAirBalloon", Size = 14 }, { Name = "Ice Cream Truck", Model = "IceCreamTruck", Size = 11 }, { Name = "Merry-Go-Round", Model = "MerryGoRound", Size = 10 }, { Name = "Crowned King Corgi", Model = "KingCorgi", Size = 8 } }, { { Name = "Crystal Ice Crown", Model = "CrystalIceCrown", Size = 7 }, { Name = "Igloo", Model = "Igloo", Size = 12 }, { Name = "Giant Snowman", Model = "GiantSnowman", Size = 11 }, { Name = "Yeti", Model = "Yeti", Size = 11 }, { Name = "Aurora Ice Castle", Model = "AuroraIceCastle", Size = 14 } }, { { Name = "Mermaid\'s Trident", Model = "MermaidTrident", Size = 13 }, { Name = "Giant Pearl Clam", Model = "PearlClam", Size = 8 }, { Name = "Lighthouse", Model = "Lighthouse", Size = 11 }, { Name = "Kraken", Model = "Kraken", Size = 10 }, { Name = "Atlantis Dome", Model = "AtlantisDome", Size = 11 } }, { { Name = "Rainbow Lollipop", Model = "RainbowLollipop", Size = 11 }, { Name = "Chocolate Fountain", Model = "ChocolateFountain", Size = 9 }, { Name = "Cotton Candy Cart", Model = "CottonCandyCart", Size = 8 }, { Name = "Gummy Bear King", Model = "GummyBearKing", Size = 9 }, { Name = "Candy Volcano", Model = "CandyVolcano", Size = 11 } }, { { Name = "Fire Crystal Geode", Model = "FireCrystalGeode", Size = 8 }, { Name = "Flaming Sword", Model = "FlamingSword", Size = 11 }, { Name = "Lava Golem", Model = "LavaGolem", Size = 8 }, { Name = "Phoenix", Model = "Phoenix", Size = 10 }, { Name = "Fire Dragon", Model = "FireDragon", Size = 11 } }, { { Name = "Robot Dog", Model = "RobotDog", Size = 8 }, { Name = "Jetpack", Model = "Jetpack", Size = 7 }, { Name = "Hoverboard", Model = "Hoverboard", Size = 8 }, { Name = "Robot Brain Jar", Model = "BrainJar", Size = 7 }, { Name = "Time Machine", Model = "TimeMachine", Size = 9 } }, { { Name = "Cave Painting", Model = "CavePainting", Size = 8 }, { Name = "Pterodactyl", Model = "Pterodactyl", Size = 11 }, { Name = "Sabertooth Tiger", Model = "SabertoothTiger", Size = 9 }, { Name = "Stegosaurus", Model = "Stegosaurus", Size = 11 }, { Name = "T-Rex", Model = "TRex", Size = 12 } }, { { Name = "UFO", Model = "UFO", Size = 11 }, { Name = "Comet Shard", Model = "CometShard", Size = 10 }, { Name = "Satellite", Model = "Satellite", Size = 9 }, { Name = "Alien Pet", Model = "AlienPet", Size = 5 }, { Name = "Neutron Star", Model = "NeutronStar", Size = 12 } }, { { Name = "Haunted Mirror", Model = "HauntedMirror", Size = 10 }, { Name = "Crystal Ball", Model = "CrystalBall", Size = 7 }, { Name = "Haunted Jack-in-the-Box", Model = "JackInTheBox", Size = 8 }, { Name = "Reaper\'s Scythe", Model = "ReapersScythe", Size = 10 }, { Name = "Pumpkin Carriage", Model = "PumpkinCarriage", Size = 8 } }, { { Name = "Magic Wand", Model = "MagicWand", Size = 10 }, { Name = "Enchanted Rose", Model = "EnchantedRose", Size = 7 }, { Name = "Fairy Swing", Model = "FairySwing", Size = 8 }, { Name = "Enchanted Music Box", Model = "MusicBox", Size = 6 }, { Name = "Moonlight Pegasus", Model = "MoonlightPegasus", Size = 9 } }, { { Name = "Crook & Flail", Model = "CrookAndFlail", Size = 7 }, { Name = "Eye of Horus Idol", Model = "EyeOfHorusIdol", Size = 9 }, { Name = "Royal Barge", Model = "RoyalBarge", Size = 11 }, { Name = "Mummy", Model = "Mummy", Size = 8 }, { Name = "Golden Sphinx", Model = "GoldenSphinx", Size = 11 } } }, ItemRarity = { { Name = "Common", Chance = 50, Mass = 1, Color = Color3.fromRGB(235, 235, 240) }, { Name = "Uncommon", Chance = 28, Mass = 1.5, Color = Color3.fromRGB(90, 235, 60) }, { Name = "Rare", Chance = 14, Mass = 2.5, Color = Color3.fromRGB(60, 170, 255) }, { Name = "Epic", Chance = 6.5, Mass = 4, Color = Color3.fromRGB(205, 80, 255) }, { Name = "Legendary", Chance = 1.5, Mass = 8, Color = Color3.fromRGB(255, 70, 60) } }, Weights = { { Chance = 85, Min = 0.7, Max = 1.4 }, { Name = "HEAVY", Chance = 11, Min = 2, Max = 5 }, { Name = "MASSIVE", Chance = 3.3, Min = 10, Max = 25 }, { Name = "GIGANTIC", Chance = 0.6, Min = 50, Max = 120 }, { Name = "COLOSSAL", Chance = 0.1, Min = 300, Max = 500 } }, Mutations = { { Id = "None", Chance = 88, Mass = 1 }, { Id = "Gold", Name = "GOLD", Chance = 8, Mass = 3, Color = Color3.fromRGB(255, 210, 55) }, { Id = "Diamond", Name = "DIAMOND", Chance = 3, Mass = 10, Color = Color3.fromRGB(90, 225, 255) }, { Id = "Void", Name = "VOID", Chance = 1, Mass = 20, Color = Color3.fromRGB(190, 70, 255), Dark = Color3.fromRGB(28, 14, 44) } }, Hype = { Chance = 0.4, Min = 5, Max = 25000 }, CoreOdds = { { 70, 23, 5, 1.9, 0.1 }, { 60, 26, 10.25, 3.5, 0.25 }, { 50, 30, 14.2, 5.5, 0.3 }, { 40, 33, 18, 8.5, 0.5 }, { 30, 34, 24, 11.25, 0.75 }, { 22, 34, 28, 15, 1 }, { 18, 32, 31, 17.5, 1.5 }, { 15, 30, 33, 20, 2 }, { 10, 20, 40, 27, 3 }, { 1, 4, 20, 50, 25 }, { 1, 4, 20, 50, 25 } }, Reveal = { Fly = 1.2, Crack = 1.5, Tick = 5.4, Hold = 0.8, BoxScale = 0.6, Push = 0.72, Show = 3.6, CorePop = 0.5, Swallow = 0.9, Core = 1.2, Silhouettes = 6, Colors = { { 1, Color3.fromRGB(255, 255, 255) }, { 30, Color3.fromRGB(110, 255, 90) }, { 300, Color3.fromRGB(90, 180, 255) }, { 5000, Color3.fromRGB(210, 110, 255) }, { 50000, Color3.fromRGB(255, 210, 50) } } } }, CoreReveal = { Intro = 0.6, Pause = 0.3, Settle = 0.45, Tease = 0.95, Fall = 0.4, Lock = 0.75, WindUp = 0.6, TeaseShare = 0.72, Step = { 0.95, 1.1, 1.3, 1.6 } }, MoonOdds = { { 65, 30, 4, 0.9, 0.1 }, { 40, 40, 17, 2.75, 0.25 }, { 15, 30, 40, 13, 2 }, { 5, 15, 30, 40, 10 }, { 0, 5, 15, 50, 30 } }, ShownMoonOdds = { Jitter = 0.15, Boost = { 1, 1.5, 2, 2.5, 3 } }, Observatory = { Slots = 3, SlotPass = 2100971856, SlotPassRobux = 149, FastPass = 2099160769, FastPassRobux = 199, FastMult = 0.5, SkipAll = 3736649701, SkipAllRobux = 199, Scale = 0.85, RingSize = 34, RingOut = 0.8, Reach = 8 }, ShopMoons = { { Id = "Bauble", Name = "Bauble Moon", Tier = 1, Perk = "All", Model = "BaubleMoon", Shop = true, Chance = 39 }, { Id = "CandyCane", Name = "Candy Cane Moon", Tier = 1, Perk = "All", Model = "CandyCaneMoon", Shop = true, Chance = 24 }, { Id = "Gingerbread", Name = "Gingerbread Moon", Tier = 2, Perk = "All", Model = "GingerbreadMoon", Shop = true, Chance = 18, Face = true }, { Id = "SnowGlobe", Name = "Snow Globe Moon", Tier = 2, Perk = "All", Model = "SnowGlobeMoon", Shop = true, Chance = 11 }, { Id = "Present", Name = "Present Moon", Tier = 3, Perk = "All", Model = "PresentMoon", Shop = true, Chance = 6.5, Face = true }, { Id = "Nutcracker", Name = "Nutcracker Moon", Tier = 4, Perk = "All", Model = "NutcrackerMoon", Shop = true, Chance = 0.5, Face = true }, { Id = "Santa", Name = "Santa Moon", Tier = 5, Perk = "All", Model = "SantaMoon", Shop = true, Chance = 1, Face = true, Base = 6 }, { Id = "Sandstone", Name = "Sandstone Moon", Tier = 1, Perk = "All", Model = "SandstoneMoon", Shop = true, Chance = 39, Retired = true }, { Id = "Canopic", Name = "Canopic Moon", Tier = 1, Perk = "All", Model = "CanopicMoon", Shop = true, Chance = 24, Retired = true }, { Id = "Lapis", Name = "Lapis Moon", Tier = 2, Perk = "All", Model = "LapisMoon", Shop = true, Chance = 18, Retired = true }, { Id = "WingedSun", Name = "Winged Sun Moon", Tier = 2, Perk = "All", Model = "WingedSunMoon", Shop = true, Chance = 11, Face = true, Retired = true }, { Id = "Cobra", Name = "Cobra Moon", Tier = 3, Perk = "All", Model = "CobraMoon", Shop = true, Chance = 6.5, Face = true, Retired = true }, { Id = "Sarcophagus", Name = "Cursed Sarcophagus Moon", Tier = 4, Perk = "All", Model = "SarcophagusMoon", Shop = true, Chance = 0.5, Face = true, Retired = true }, { Id = "Anubis", Name = "Anubis Moon", Tier = 5, Perk = "All", Model = "AnubisMoon", Shop = true, Chance = 1, Face = true, Base = 6, Retired = true }, { Id = "RedDwarf", Name = "Red Dwarf Moon", Tier = 1, Perk = "All", Model = "RedDwarfMoon", Shop = true, Chance = 39, Retired = true }, { Id = "WhiteDwarf", Name = "White Dwarf Moon", Tier = 1, Perk = "All", Model = "WhiteDwarfMoon", Shop = true, Chance = 24, Retired = true }, { Id = "NeutronStar", Name = "Neutron Star Moon", Tier = 2, Perk = "All", Model = "NeutronStarMoon", Shop = true, Chance = 18, Retired = true }, { Id = "Magnetar", Name = "Magnetar Moon", Tier = 2, Perk = "All", Model = "MagnetarMoon", Shop = true, Chance = 11, Retired = true }, { Id = "Nebula", Name = "Nebula Moon", Tier = 3, Perk = "All", Model = "NebulaMoon", Shop = true, Chance = 6.5, Retired = true }, { Id = "Supernova", Name = "Supernova Moon", Tier = 4, Perk = "All", Model = "SupernovaMoon", Shop = true, Chance = 0.5, Retired = true }, { Id = "VoidEye", Name = "Void Eye Moon", Tier = 5, Perk = "All", Model = "VoidEyeMoon", Shop = true, Chance = 1, Face = true, Retired = true, Base = 6 } }, MoonShop = { Title = "CHRISTMAS", Name = "Christmas", Tag = "New!", Line = "Shop exclusive!", Featured = "Santa", TierMult = { 2, 2.5, 3, 5, 10 }, Buys = { { Count = 1, Product = 3742210774, Robux = 49 }, { Count = 3, Product = 3742210847, Robux = 129 }, { Count = 10, Product = 3742210852, Robux = 399 }, { Count = 50, Product = 3742210858, Robux = 1749, Was = 2450 } }, OldBuys = { { Count = 1, Product = 3736665626 }, { Count = 3, Product = 3736665635 }, { Count = 10, Product = 3736665645 }, { Count = 50, Product = 3736665656 }, { Count = 1, Product = 3739283319 }, { Count = 3, Product = 3739283335 }, { Count = 10, Product = 3739283352 }, { Count = 50, Product = 3739283367 } } }, PassMoons = { { Id = "Mummy", Name = "Mummy Moon", Tier = 5, Perk = "All", Value = 0.5, Model = "MummyMoon", PassMoon = true, Face = true }, { Id = "Snowman", Name = "Snowman Moon", Tier = 5, Perk = "All", Value = 0.75, Model = "SnowmanMoon", PassMoon = true, Face = true }, { Id = "Rudolph", Name = "Rudolph Moon", Tier = 5, Perk = "All", Value = 0.5, Model = "RudolphMoon", PassMoon = true, Face = true, Tag = "CALENDAR EXCLUSIVE" }, { Id = "Frostbite", Name = "Frostbite Moon", Tier = 4, Perk = "All", Value = 0.5, Model = "FrostbiteMoon", PassMoon = true, Tag = "SNOW SHOP EXCLUSIVE" }, { Id = "NorthStar", Name = "North Star Moon", Tier = 5, Perk = "All", Value = 1, Model = "NorthStarMoon", PassMoon = true, Face = true, Tag = "SNOW SHOP EXCLUSIVE" } }, AllPerk = { Name = "All", Color = Color3.fromRGB(255, 210, 60) } }
	GameData.Shop = {
		Sale = {
			Off = 0.25,
			PackTop = 3,
			Items = { WhiteHole = true, Vip = true, Speed6 = true, Speed5 = true, Speed4 = true, Cash5 = true, Cash4 = true, Cash3 = true },
		},
		Offline = { Share = 0.5, MinSeconds = 120, CapSeconds = 86400, DoubleProduct = 3728476463 },
		TierNames = { "Tiny", "Small", "Medium", "Big", "Huge", "Mega" },
		PassIds = { DoubleMoney = 2066618548, Vip = 2071182893, WhiteHole = 2088784633 },
	}
	GameData.Treadmill = { Tiers = {}, MaxLevel = 0, TrainTick = GameData.Config.TrainTick }
	for _, entry in ipairs(GameData.Config.Treadmills) do
		table.insert(GameData.Treadmill.Tiers, {
			model = entry.Model,
			name = entry.Tier .. " Treadmill",
			gain = entry.Gain,
			cost = entry.Price,
		})
	end
	GameData.Treadmill.MaxLevel = #GameData.Treadmill.Tiers
	GameData.RarityOrder = {}
	for _, entry in ipairs(GameData.Config.PrizeRarity) do
		table.insert(GameData.RarityOrder, entry.Name)
	end
	GameData.Attributes = {
		Currency = "Cash", Mass = "Mass", Speed = "Speed", TreadmillLevel = "MillLevel", Pen = "Pen", Training = "Training",
		Supernovas = "Supernovas", DailyReady = "DailyReady", DailyStreak = "DailyStreak", PlayStart = "PlayStart",
		PlayClaimed = "PlayClaimed", PassSeason = "PassSeason", PassXP = "PassXP", PassFree = "PassFree",
		PassPaid = "PassPaid", PassPremium = "PassPremium", Vip = "Vip", DoubleMoney = "DoubleMoney", WhiteHole = "WhiteHole",
		Trail = "Trail", SpeedBoostTier = "SpeedBoostTier", SkinSpeed = "SkinSpeed", Friends = "Friends", InGroup = "InGroup",
		MoonCash = "MoonCash", MoonSpeed = "MoonSpeed", MoonMass = "MoonMass", MoonLuck = "MoonLuck",
		Carrying = "Carrying", RagdollUntil = "RagdollUntil", CashPerSec = "CashPerSec", Zone = "Zone",
	}
	GameData.Paths = { Pens = { "Map", "Hub", "Pens" }, PenSlab = "Treadmill", PenIndexAttribute = "Index" }

	local Formulas = {}
	GameData.Formulas = Formulas

	function Formulas.event(kind)
		local value = workspace:GetAttribute("Event" .. kind)
		local ends = workspace:GetAttribute("Event" .. kind .. "Ends")
		if type(value) ~= "number" or value <= 1 or type(ends) ~= "number" or workspace:GetServerTimeNow() >= ends then
			return 1
		end
		return value
	end

	function Formulas.supernovaNeed(count)
		return GameData.Config.Supernova.First * GameData.Config.Supernova.Step ^ math.max(count, 0)
	end

	function Formulas.supernovaCash(count)
		return 1 + GameData.Config.Supernova.CashBonus * math.max(count, 0)
	end

	function Formulas.income(mass, multiplier)
		local config = GameData.Config
		if mass <= config.StartMass then
			return 0
		end
		return config.IncomeBase * math.max(mass, 0) ^ config.IncomeExp * (multiplier or 1)
	end

	function Formulas.walkSpeed(speed)
		local curve = GameData.Config.WalkCurve
		local logSpeed = math.log10(math.max(speed, curve[1][1]))
		for index = 2, #curve do
			local upper = math.log10(curve[index][1])
			if logSpeed <= upper then
				local lower = math.log10(curve[index - 1][1])
				local lowValue = curve[index - 1][2]
				return lowValue + (curve[index][2] - lowValue) * (logSpeed - lower) / (upper - lower)
			end
		end
		return math.min(GameData.Config.MaxWalkSpeed, curve[#curve][2])
	end

	function Formulas.cashMultiplier(target)
		local config = GameData.Config
		local vip = target:GetAttribute("Vip") and config.Vip.CashMultiplier or 1
		local double = target:GetAttribute("DoubleMoney") and 2 or 1
		local friends = 1 + config.FriendBonus * (tonumber(target:GetAttribute("Friends")) or 0)
		local supernova = Formulas.supernovaCash(tonumber(target:GetAttribute("Supernovas")) or 0)
		local moon = 1 + (tonumber(target:GetAttribute("MoonCash")) or 0)
		local group = target:GetAttribute("InGroup") == true and 1 + config.Group.Bonus or 1
		return vip * double * friends * Formulas.event("Cash") * supernova * moon * group
	end

	function Formulas.trainingMultiplier(target)
		local config = GameData.Config
		local trailMultiplier = 1
		local trailId = target:GetAttribute("Trail")
		for _, trail in ipairs(config.Trails) do
			if trail.Id == trailId then
				trailMultiplier = trail.Multiplier
			end
		end
		local vip = target:GetAttribute("Vip") and config.Vip.GainMultiplier or 1
		local base = trailMultiplier * vip * 2 ^ (target:GetAttribute("SpeedBoostTier") or 0) * Formulas.event("Speed")
			* (1 + (tonumber(target:GetAttribute("MoonSpeed")) or 0))
		return base * (math.max(0, tonumber(target:GetAttribute("SkinSpeed")) or 0) + 1)
	end

	function Formulas.nextTreadmill(level)
		return GameData.Treadmill.Tiers[(level or 0) + 1]
	end

	function Formulas.limitedMill(target)
		local config = GameData.Config
		for _, name in ipairs(config.LimitedOrder) do
			if (tonumber(target:GetAttribute("Limited" .. name)) or 0) > 0 and config.Limited[name].Model then
				return name
			end
		end
		return nil
	end

	function Formulas.parseSet(text)
		local set = {}
		if type(text) == "string" then
			for number in text:gmatch("%d+") do
				set[tonumber(number)] = true
			end
		end
		return set
	end

	function Formulas.passSeason(id)
		if type(id) ~= "number" or not GameData.Pass.Seasons[id] then
			return nil
		end
		local theme = GameData.Pass.Seasons[id]
		return { Id = id, Theme = theme, Track = GameData.Pass.Tracks[id], Costs = theme.TierCosts or GameData.Pass.TierCosts }
	end

	function Formulas.passTier(season, xp)
		local tier, total = 1, 0
		while tier < #season.Track do
			total = total + (season.Costs[tier] or GameData.Pass.TierXP)
			if xp < total then
				break
			end
			tier = tier + 1
		end
		return tier
	end

	function Formulas.passXpFor(season, tier)
		local total = 0
		for index = 1, tier - 1 do
			total = total + (season.Costs[index] or GameData.Pass.TierXP)
		end
		return total
	end

	function Formulas.playtimeElapsed(target)
		local start = tonumber(target:GetAttribute("PlayStart"))
		if not start then
			return 0
		end
		return math.max(0, workspace:GetServerTimeNow() - start)
	end

	function Formulas.playtimeClaimed(mask, index)
		return bit32.btest(mask, bit32.lshift(1, index - 1))
	end

	function Formulas.playtimeReady(target)
		local mask = tonumber(target:GetAttribute("PlayClaimed")) or 0
		local elapsed = Formulas.playtimeElapsed(target)
		local count, nextAt = 0, nil
		for index, gift in ipairs(GameData.Playtime.Gifts) do
			if not Formulas.playtimeClaimed(mask, index) then
				if gift.At <= elapsed then
					count = count + 1
				elseif not nextAt or gift.At < nextAt then
					nextAt = gift.At
				end
			end
		end
		return count, nextAt, elapsed
	end

	function Formulas.dailyNextIndex(streak)
		return streak % #GameData.Daily.Days + 1
	end

	local RemoteSchema = {
		ShopUpgrade = {
			path = { "TreadmillRemotes", "ShopUpgrade" }, kind = "RemoteEvent", params = {}, minInterval = 0.6, status = "verified",
		},
		Ride = {
			path = { "BlackHole", "Remotes", "Ride" }, kind = "RemoteEvent", minInterval = 0.5, status = "verified",
			params = { { name = "state", type = "boolean|string", values = { true, false, "Boost" } } },
		},
		Pass = {
			path = { "BlackHole", "Remotes", "Pass" }, kind = "RemoteFunction", minInterval = 0.5, status = "verified",
			params = {
				{ name = "action", type = "string", values = { "Claim", "ClaimAll" } },
				{ name = "track", type = "string", values = { "Free", "Paid" } },
				{ name = "tier", type = "number" },
			},
		},
		Daily = {
			path = { "BlackHole", "Remotes", "Daily" }, kind = "RemoteFunction", minInterval = 1, status = "verified",
			params = { { name = "action", type = "string", values = { "Claim" } } },
		},
		Playtime = {
			path = { "BlackHole", "Remotes", "Playtime" }, kind = "RemoteFunction", minInterval = 1, status = "partially verified",
			params = { { name = "action", type = "string", values = { "ClaimAll", "Claim" } } },
		},
		Supernova = {
			path = { "BlackHole", "Remotes", "Supernova" }, kind = "RemoteFunction", minInterval = 2, status = "verified",
			params = { { name = "action", type = "string", values = { "Go" } } },
		},
		SetSetting = {
			path = { "UIRemotes", "SetSetting" }, kind = "RemoteEvent", minInterval = 0.1, status = "verified",
			params = { { name = "key", type = "string" }, { name = "value", type = "boolean" } },
		},
		HotbarArrange = {
			path = { "HotbarArrange" }, kind = "RemoteEvent", minInterval = 0.6, status = "unverified",
			params = { { name = "slots", type = "table" }, { name = "extraSlots", type = "table" } },
		},
		AnalyticsEvent = {
			path = { "AnalyticsEvent" }, kind = "RemoteEvent", minInterval = 0.1, status = "verified",
			params = { { name = "kind", type = "string" }, { name = "name", type = "string" } },
		},
		UpgradeResult = {
			path = { "TreadmillRemotes", "UpgradeResult" }, kind = "RemoteEvent", minInterval = 0.1, status = "verified",
			params = { { name = "pen", type = "number" }, { name = "success", type = "boolean" } },
		},
	}

	local Remotes = {}
	local notifiedMissing = {}
	local lastNotify = {}
	local movementState = { tween = nil, marker = nil, origin = nil }

	local state = {
		moveMethod = "Teleport",
		tweenSpeed = 80,
		arrivalDistance = 4,
		moveTimeout = 15,
		usePathfinding = false,
		showMarker = true,
		clickDestination = false,
		returnToOrigin = false,
		moveTarget = "My Treadmill",
		actionDelay = 1,
		walkSpeedOverride = false,
		walkSpeedValue = 100,
		autoProgress = false,
		flags = {},
	}

	local function resolve(root, ...)
		local current = root
		for _, name in ipairs({ ... }) do
			if not current then
				return nil
			end
			current = current:FindFirstChild(name)
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false, nil
		end
		local arguments = table.pack(...)
		local ok, result = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			remote:FireServer(table.unpack(arguments, 1, arguments.n))
			return true
		end)
		return ok, result
	end

	local function getCharacter()
		local character = player.Character
		if not character then
			return nil, nil, nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart or humanoid.Health <= 0 then
			return nil, nil, nil
		end
		return character, humanoid, rootPart
	end

	local function notifyOnce(key, title, content)
		if notifiedMissing[key] then
			return
		end
		notifiedMissing[key] = true
		pcall(function()
			Gui:Notify({ Title = title, Content = content, Duration = 4 })
		end)
	end

	local function notifyThrottled(key, interval, title, content)
		local now = os.clock()
		if lastNotify[key] and now - lastNotify[key] < interval then
			return
		end
		lastNotify[key] = now
		pcall(function()
			Gui:Notify({ Title = title, Content = content, Duration = 3 })
		end)
	end

	local function getRemote(key)
		local remote = Remotes[key]
		if remote and remote.Parent then
			return remote
		end
		local entry = RemoteSchema[key]
		if entry then
			remote = resolve(ReplicatedStorage, table.unpack(entry.path))
			if remote then
				Remotes[key] = remote
				return remote
			end
		end
		notifyOnce("missing_" .. key, "Missing remote", key .. " was not found")
		return nil
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive or unloaded then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				pcall(fn)
				local interval = 0.1
				local okInterval, value = pcall(intervalFn)
				if okInterval and type(value) == "number" then
					interval = value
				end
				task.wait(math.max(interval, 0.05) + math.random() * 0.05)
			end
		end)
	end

	local function intervalFor(key)
		local entry = RemoteSchema[key]
		local minimum = entry and entry.minInterval or 0.1
		return function()
			return math.max(state.actionDelay, minimum)
		end
	end

	local function attributeNumber(name)
		return tonumber(player:GetAttribute(name)) or 0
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
		local text
		if value == math.floor(value) then
			text = string.format("%d", value)
		else
			text = string.format("%.2f", value)
		end
		local sign, integer, rest = text:match("^(-?)(%d+)(.*)$")
		if not integer then
			return text
		end
		integer = integer:reverse():gsub("(%d%d%d)", "%1,"):reverse()
		if integer:sub(1, 1) == "," then
			integer = integer:sub(2)
		end
		return sign .. integer .. rest
	end

	local movement = { jobs = {}, current = nil, busy = false, sequence = 0, served = {}, controllerRequests = {}, controllerOriginal = nil }

	local function newToken()
		return { cancelled = false, deadline = nil }
	end

	local function tokenStopped(token)
		if unloaded or not token or token.cancelled then
			return true
		end
		if token.deadline and os.clock() > token.deadline then
			return true
		end
		local _, _, rootPart = getCharacter()
		return rootPart == nil
	end

	local function cancelTween()
		local tween = movementState.tween
		movementState.tween = nil
		if tween then
			pcall(function()
				tween:Cancel()
				tween:Destroy()
			end)
		end
	end

	local function ensureMarker()
		if movementState.marker and movementState.marker.Parent then
			return movementState.marker
		end
		local marker = Instance.new("Part")
		marker.Name = "DestinationMarker"
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.5, 1.5, 1.5)
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(0, 255, 200)
		marker.Transparency = 1
		marker.Parent = workspace
		movementState.marker = marker
		return marker
	end

	local function showMarker(position)
		if not state.showMarker then
			return
		end
		local marker = ensureMarker()
		marker.Position = position
		marker.Transparency = 0.2
	end

	local function hideMarker()
		if movementState.marker then
			movementState.marker.Transparency = 1
		end
	end

	local function tweenTo(position, token, timeout)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		cancelTween()
		local distance = (rootPart.Position - position).Magnitude
		local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
		movementState.tween = tween
		local finished = false
		local completedConnection = tween.Completed:Connect(function()
			finished = true
		end)
		local limit = os.clock() + math.max(timeout, duration + 1)
		tween:Play()
		while not finished and not tokenStopped(token) and os.clock() < limit do
			task.wait(0.05)
		end
		completedConnection:Disconnect()
		if movementState.tween == tween then
			cancelTween()
		end
		return finished
	end

	local function walkTo(position, token, timeout)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return false
		end
		local deadline = os.clock() + timeout
		local waypoints
		if state.usePathfinding then
			local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
			local okPath = pcall(function()
				path:ComputeAsync(rootPart.Position, position)
			end)
			if okPath and path.Status == Enum.PathStatus.Success then
				waypoints = path:GetWaypoints()
			end
		end
		waypoints = waypoints or { { Position = position, Action = Enum.PathWaypointAction.Walk } }
		local reached = false
		local finishedConnection = humanoid.MoveToFinished:Connect(function(didReach)
			reached = didReach
		end)
		local success = true
		for _, waypoint in ipairs(waypoints) do
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				humanoid.Jump = true
			end
			local lastIssue = 0
			reached = false
			while true do
				local _, currentHumanoid, currentRoot = getCharacter()
				if not currentRoot or tokenStopped(token) or os.clock() > deadline then
					success = false
					break
				end
				if reached or (currentRoot.Position - waypoint.Position).Magnitude <= state.arrivalDistance then
					break
				end
				if os.clock() - lastIssue >= 1.5 then
					lastIssue = os.clock()
					currentHumanoid:MoveTo(waypoint.Position)
				end
				task.wait(0.1)
			end
			if not success then
				break
			end
		end
		finishedConnection:Disconnect()
		local _, stopHumanoid, stopRoot = getCharacter()
		if stopHumanoid and stopRoot and not success then
			stopHumanoid:MoveTo(stopRoot.Position)
		end
		return success
	end

	local function moveTo(position, options)
		options = options or {}
		local token = options.token or newToken()
		local timeout = options.timeout or state.moveTimeout
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		if state.moveMethod == "Teleport" then
			rootPart.CFrame = CFrame.new(position)
			return true
		end
		if state.moveMethod == "Tween" then
			return tweenTo(position, token, timeout)
		end
		if walkTo(position, token, timeout) then
			return true
		end
		if tokenStopped(token) then
			return false
		end
		return tweenTo(position, token, timeout)
	end

	local function submitJob(owner, key, priority, run, timeout)
		for _, job in ipairs(movement.jobs) do
			if job.owner == owner and job.key == key then
				return false
			end
		end
		if movement.current and movement.current.owner == owner and movement.current.key == key then
			return false
		end
		movement.sequence = movement.sequence + 1
		table.insert(movement.jobs, {
			owner = owner, key = key, priority = priority, run = run, timeout = timeout or 25,
			token = newToken(), requeued = false, sequence = movement.sequence,
		})
		return true
	end

	local function removeJobs(owner)
		for index = #movement.jobs, 1, -1 do
			if movement.jobs[index].owner == owner then
				table.remove(movement.jobs, index)
			end
		end
		if movement.current and movement.current.owner == owner then
			movement.current.token.cancelled = true
			movement.current.requeue = false
		end
	end

	local function pickJob()
		local best, bestIndex = nil, nil
		for index, job in ipairs(movement.jobs) do
			local better = false
			if not best or job.priority > best.priority then
				better = true
			elseif job.priority == best.priority then
				local served = movement.served[job.owner] or 0
				local bestServed = movement.served[best.owner] or 0
				better = served < bestServed or (served == bestServed and job.sequence < best.sequence)
			end
			if better then
				best, bestIndex = job, index
			end
		end
		if bestIndex then
			table.remove(movement.jobs, bestIndex)
		end
		return best
	end

	local function schedulerTick()
		local job = pickJob()
		if not job then
			if movement.busy then
				movement.busy = false
				local origin = movementState.origin
				movementState.origin = nil
				if state.returnToOrigin and origin then
					local returnToken = newToken()
					returnToken.deadline = os.clock() + state.moveTimeout
					moveTo(origin, { token = returnToken })
				end
			end
			return
		end
		if not movement.busy then
			movement.busy = true
			local _, _, rootPart = getCharacter()
			movementState.origin = rootPart and rootPart.Position or nil
		end
		movement.current = job
		movement.served[job.owner] = (movement.served[job.owner] or 0) + 1
		job.token.deadline = os.clock() + job.timeout
		pcall(job.run, job.token)
		movement.current = nil
		cancelTween()
		if job.token.cancelled and job.requeue and not job.requeued then
			job.requeued = true
			job.requeue = false
			job.token = newToken()
			table.insert(movement.jobs, job)
		end
	end

	local function releaseController()
		if movement.controllerOriginal then
			local _, humanoid = getCharacter()
			if humanoid then
				humanoid.WalkSpeed = movement.controllerOriginal
			end
			movement.controllerOriginal = nil
		end
	end

	local function controllerTick()
		local request = movement.controllerRequests.WalkSpeed
		local _, humanoid = getCharacter()
		if not humanoid then
			movement.controllerOriginal = nil
			return
		end
		if request then
			if not movement.controllerOriginal then
				movement.controllerOriginal = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= request then
				humanoid.WalkSpeed = request
			end
		else
			releaseController()
		end
	end

	local statistics = { folder = nil, dirty = true, listeners = {} }
	local function markDirty()
		statistics.dirty = true
	end

	local function disconnectStatListeners()
		for _, connection in ipairs(statistics.listeners) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		statistics.listeners = {}
	end

	local function bindStat(child)
		if child:IsA("ValueBase") then
			table.insert(statistics.listeners, child.Changed:Connect(markDirty))
		end
	end

	local function rebuildStatListeners(folder)
		disconnectStatListeners()
		statistics.folder = folder
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				bindStat(child)
			end
			table.insert(statistics.listeners, folder.ChildAdded:Connect(function(child)
				bindStat(child)
				markDirty()
			end))
			table.insert(statistics.listeners, folder.ChildRemoved:Connect(markDirty))
		end
		markDirty()
	end

	local function findSlab()
		local pens = resolve(workspace, table.unpack(GameData.Paths.Pens))
		local penIndex = player:GetAttribute(GameData.Attributes.Pen)
		if not pens or penIndex == nil then
			return nil
		end
		for _, pen in ipairs(pens:GetChildren()) do
			if pen:GetAttribute(GameData.Paths.PenIndexAttribute) == penIndex then
				local slab = pen:FindFirstChild(GameData.Paths.PenSlab)
				if slab and slab:IsA("BasePart") then
					return slab
				end
			end
		end
		return nil
	end

	local function slabPosition(slab)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid or not rootPart then
			return nil
		end
		return slab.CFrame:PointToWorldSpace(Vector3.new(0, slab.Size.Y / 2 + humanoid.HipHeight + rootPart.Size.Y / 2, 0))
	end

	local function trainJob(token)
		local slab = findSlab()
		if not slab then
			return
		end
		local target = slabPosition(slab)
		if not target or not moveTo(target, { token = token }) then
			return
		end
		local startedAt = os.clock()
		while not tokenStopped(token) and os.clock() - startedAt < 4 do
			if attributeNumber(GameData.Attributes.Training) > 0 then
				break
			end
			task.wait(0.2)
		end
	end

	local function destinationJob(position)
		return function(token)
			moveTo(position, { token = token })
			hideMarker()
		end
	end

	local actions = {}

	function actions.upgrade()
		local level = attributeNumber(GameData.Attributes.TreadmillLevel)
		if level >= GameData.Treadmill.MaxLevel or Formulas.limitedMill(player) then
			return
		end
		local nextTier = Formulas.nextTreadmill(level)
		if not nextTier or attributeNumber(GameData.Attributes.Currency) < nextTier.cost then
			return
		end
		local remote = getRemote("ShopUpgrade")
		if remote then
			fire(remote)
		end
	end

	function actions.daily()
		if player:GetAttribute(GameData.Attributes.DailyReady) ~= true then
			return
		end
		local remote = getRemote("Daily")
		if remote then
			fire(remote, "Claim")
		end
	end

	function actions.playtime()
		if Formulas.playtimeReady(player) <= 0 then
			return
		end
		local remote = getRemote("Playtime")
		if remote then
			fire(remote, "ClaimAll")
		end
	end

	function actions.pass()
		local season = Formulas.passSeason(player:GetAttribute(GameData.Attributes.PassSeason))
		if not season then
			return
		end
		local remote = getRemote("Pass")
		if not remote then
			return
		end
		local tier = Formulas.passTier(season, attributeNumber(GameData.Attributes.PassXP))
		local freeSet = Formulas.parseSet(player:GetAttribute(GameData.Attributes.PassFree))
		for index = 1, tier do
			if not freeSet[index] then
				fire(remote, "Claim", "Free", index)
				return
			end
		end
		if player:GetAttribute(GameData.Attributes.PassPremium) == true then
			local paidSet = Formulas.parseSet(player:GetAttribute(GameData.Attributes.PassPaid))
			for index = 1, tier do
				if not paidSet[index] then
					fire(remote, "Claim", "Paid", index)
					return
				end
			end
		end
	end

	function actions.train()
		if attributeNumber(GameData.Attributes.TreadmillLevel) < 1 or attributeNumber(GameData.Attributes.Training) > 0 then
			return
		end
		if findSlab() then
			submitJob("AutoTrain", "slab", 10, trainJob, 25)
		end
	end

	function actions.supernova()
		local need = Formulas.supernovaNeed(math.floor(attributeNumber(GameData.Attributes.Supernovas)))
		if attributeNumber(GameData.Attributes.Mass) < need then
			return
		end
		local remote = getRemote("Supernova")
		if remote then
			local ok = fire(remote, "Go")
			if ok then
				notifyThrottled("supernova", 10, "Supernova", "Supernova requested")
			end
		end
	end

	local featureOrder = { "upgrade", "daily", "playtime", "pass", "train" }
	local featureRemote = { upgrade = "ShopUpgrade", daily = "Daily", playtime = "Playtime", pass = "Pass", train = nil, supernova = "Supernova" }
	local featureOwn = {}

	local function refreshFeature(name)
		local active = (featureOwn[name] == true) or (state.autoProgress and name ~= "supernova")
		local remoteKey = featureRemote[name]
		local intervalFn = remoteKey and intervalFor(remoteKey) or function()
			return math.max(state.actionDelay, 0.5)
		end
		setLoop("Feature_" .. name, active, intervalFn, actions[name])
	end

	local function refreshAllFeatures()
		for _, name in ipairs(featureOrder) do
			refreshFeature(name)
		end
		refreshFeature("supernova")
	end

	local function startCoreLoops()
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerTick)
		setLoop("CharacterController", true, function()
			return 0.25
		end, controllerTick)
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, function()
			if statistics.dirty and statistics.update then
				statistics.dirty = false
				statistics.update()
			end
		end)
		setLoop("NextGoalRefresh", true, function()
			return 1
		end, function()
			if statistics.nextGoal then
				statistics.nextGoal()
			end
		end)
	end

	local function describeValue(value)
		local kind = type(value)
		if kind == "number" then
			return formatNumber(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local function sortedLines(lines)
		table.sort(lines, function(a, b)
			return a.name:lower() < b.name:lower()
		end)
		local out = {}
		for _, line in ipairs(lines) do
			table.insert(out, line.name .. ": " .. line.text)
		end
		return #out > 0 and table.concat(out, "\n") or "No data"
	end

	local statisticsTab = Window:CreateTab("Statistics", 4483362458)
	statisticsTab:CreateSection({ Name = "Live Statistics", Description = "Read-only values refreshed about once per second" })
	local _, _, _, leaderstatsParagraph = statisticsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
	local _, _, _, attributesParagraph = statisticsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })

	statistics.update = function()
		local lines = {}
		if statistics.folder then
			for _, child in ipairs(statistics.folder:GetChildren()) do
				if child:IsA("ValueBase") then
					table.insert(lines, { name = child.Name, text = describeValue(child.Value) })
				end
			end
		end
		leaderstatsParagraph:SetContent(sortedLines(lines))
		local attributeLines = {}
		for name, value in pairs(player:GetAttributes()) do
			table.insert(attributeLines, { name = name, text = describeValue(value) })
		end
		attributesParagraph:SetContent(sortedLines(attributeLines))
	end

	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	local automationToggles = {}

	local function makeFeatureToggle(tab, name, description, flag, feature)
		local toggle = tab:CreateToggle({
			Name = name, Description = description, Flag = flag, CurrentValue = false,
			Callback = function(value)
				featureOwn[feature] = value and true or false
				if not value and feature == "train" then
					removeJobs("AutoTrain")
				end
				refreshFeature(feature)
			end,
		})
		table.insert(automationToggles, toggle)
		return toggle
	end

	farmTab:CreateSection({ Name = "Master", Description = "Follows claim, upgrade, then train" })
	local masterToggle = farmTab:CreateToggle({
		Name = "Auto Progress", Flag = "bhm_AutoProgress", CurrentValue = false,
		Description = "Runs every automation below in game order: claim rewards, buy the next treadmill, then train on it",
		Callback = function(value)
			state.autoProgress = value and true or false
			if not value then
				removeJobs("AutoTrain")
			end
			refreshAllFeatures()
		end,
	})
	table.insert(automationToggles, masterToggle)
	farmTab:CreateSection({ Name = "Rewards", Description = "Remote-only claims" })
	makeFeatureToggle(farmTab, "Auto Claim Daily", "Claims the daily reward when the DailyReady attribute is true", "bhm_AutoDaily", "daily")
	makeFeatureToggle(farmTab, "Auto Claim Playtime", "Claims playtime gifts once their time threshold from the game data is reached", "bhm_AutoPlaytime", "playtime")
	makeFeatureToggle(farmTab, "Auto Claim Pass", "Claims every unlocked free tier, and paid tiers when the premium pass is owned", "bhm_AutoPass", "pass")
	farmTab:CreateSection({ Name = "Treadmill", Description = "Upgrade is remote-only, training moves the character" })
	makeFeatureToggle(farmTab, "Auto Upgrade Treadmill", "Buys the next treadmill level when Cash covers its price from the game data", "bhm_AutoUpgrade", "upgrade")
	makeFeatureToggle(farmTab, "Auto Train", "Moves onto your own treadmill slab so the game starts the run by itself", "bhm_AutoTrain", "train")
	farmTab:CreateSlider({
		Name = "Action Delay", Description = "Seconds between automation ticks; never below the minimum interval of each remote",
		Range = { 0.5, 10 }, Increment = 0.1, CurrentValue = 1, Suffix = "s", Flag = "bhm_ActionDelay",
		Callback = function(value)
			state.actionDelay = value
		end,
	})

	progressTab:CreateSection({ Name = "Next Goal", Description = "Computed from the game data formulas" })
	local _, _, _, nextGoalParagraph = progressTab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
	statistics.nextGoal = function()
		local lines = {}
		local level = attributeNumber(GameData.Attributes.TreadmillLevel)
		local cash = attributeNumber(GameData.Attributes.Currency)
		local nextTier = Formulas.nextTreadmill(level)
		if nextTier and level < GameData.Treadmill.MaxLevel then
			table.insert(lines, nextTier.name .. ": cost " .. formatNumber(nextTier.cost) .. ", Cash " .. formatNumber(cash)
				.. ", remaining " .. formatNumber(math.max(0, nextTier.cost - cash)))
		else
			table.insert(lines, "Treadmill: maximum level reached")
		end
		local count = math.floor(attributeNumber(GameData.Attributes.Supernovas))
		local need = Formulas.supernovaNeed(count)
		local mass = attributeNumber(GameData.Attributes.Mass)
		table.insert(lines, "Supernova " .. (count + 1) .. ": Mass " .. formatNumber(mass) .. " of " .. formatNumber(need)
			.. ", remaining " .. formatNumber(math.max(0, need - mass)))
		local season = Formulas.passSeason(player:GetAttribute(GameData.Attributes.PassSeason))
		if season then
			local xp = attributeNumber(GameData.Attributes.PassXP)
			local tier = Formulas.passTier(season, xp)
			if tier < #season.Track then
				local target = Formulas.passXpFor(season, tier + 1)
				table.insert(lines, "Pass tier " .. (tier + 1) .. ": XP " .. formatNumber(xp) .. " of " .. formatNumber(target)
					.. ", remaining " .. formatNumber(math.max(0, target - xp)))
			else
				table.insert(lines, "Pass: final tier reached")
			end
		end
		local ready, nextAt, elapsed = Formulas.playtimeReady(player)
		if nextAt then
			table.insert(lines, "Playtime gift: " .. formatNumber(elapsed) .. "s of " .. formatNumber(nextAt) .. "s, ready now " .. ready)
		else
			table.insert(lines, "Playtime gifts ready now: " .. ready)
		end
		nextGoalParagraph:SetContent(table.concat(lines, "\n"))
	end

	progressTab:CreateSection({ Name = "Supernova", Description = "Prestige action found in the game files" })
	local supernovaDebounce = false
	progressTab:CreateButton({
		Name = "Supernova Now", Interact = "Supernova",
		Description = "Asks the server to go supernova; the server decides if your Mass is enough. Resets progress",
		Callback = function()
			if supernovaDebounce then
				return
			end
			Gui:ConfirmationAction({
				Title = "Supernova", Message = "Go supernova now? This is a prestige reset.", ConfirmText = "Go", CancelText = "Cancel",
				OnConfirm = function()
					supernovaDebounce = true
					actions.supernova()
					task.delay(2, function()
						supernovaDebounce = false
					end)
				end,
			})
		end,
	})

	teleportTab:CreateSection({ Name = "Movement", Description = "All movement goes through one scheduler" })
	teleportTab:CreateDropdown({
		Name = "Movement Method", Description = "How the character travels: instant, glide, or walking",
		Options = { "Teleport", "Tween", "Click To Move" }, CurrentOption = "Teleport", Flag = "bhm_MoveMethod",
		Callback = function(option)
			if type(option) == "string" then
				state.moveMethod = option
			end
		end,
	})
	teleportTab:CreateDropdown({
		Name = "Movement Target", Description = "Verified destination used by Move To Selected",
		Options = { "My Treadmill" }, CurrentOption = "My Treadmill", Flag = "bhm_MoveTarget",
		Callback = function(option)
			if type(option) == "string" then
				state.moveTarget = option
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Click Destination", Description = "When on, the next click or tap on the world sets a destination", Flag = "bhm_ClickDestination", CurrentValue = false,
		Callback = function(value)
			state.clickDestination = value and true or false
			if not value then
				removeJobs("ManualClick")
				hideMarker()
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Show Destination Marker", Description = "Shows a glowing marker at the clicked destination", Flag = "bhm_ShowMarker", CurrentValue = true,
		Callback = function(value)
			state.showMarker = value and true or false
			if not value then
				hideMarker()
			end
		end,
	})
	teleportTab:CreateToggle({
		Name = "Use Pathfinding", Description = "Walking follows pathfinding waypoints instead of a straight line", Flag = "bhm_UsePathfinding", CurrentValue = false,
		Callback = function(value)
			state.usePathfinding = value and true or false
		end,
	})
	teleportTab:CreateToggle({
		Name = "Return To Origin After Jobs", Description = "After all queued movement jobs finish, go back to where the first job started", Flag = "bhm_ReturnOrigin", CurrentValue = false,
		Callback = function(value)
			state.returnToOrigin = value and true or false
		end,
	})
	teleportTab:CreateSlider({
		Name = "Tween Speed", Description = "Studs per second while gliding", Range = { 10, 300 }, Increment = 5, CurrentValue = 80, Suffix = " st/s", Flag = "bhm_TweenSpeed",
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Arrival Distance", Description = "How close counts as arrived when walking", Range = { 1, 15 }, Increment = 1, CurrentValue = 4, Suffix = " st", Flag = "bhm_ArrivalDistance",
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})
	teleportTab:CreateSlider({
		Name = "Move Timeout", Description = "Seconds before a movement attempt is abandoned", Range = { 3, 60 }, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = "bhm_MoveTimeout",
		Callback = function(value)
			state.moveTimeout = value
		end,
	})
	teleportTab:CreateButton({
		Name = "Move To Selected", Interact = "Move",
		Description = "Moves to the selected target with the selected method",
		Callback = function()
			local slab = findSlab()
			local position = slab and slabPosition(slab)
			if not position then
				notifyThrottled("notarget", 3, "Move", "Target not available")
				return
			end
			submitJob("ManualMove", state.moveTarget, 90, destinationJob(position), 30)
		end,
	})
	teleportTab:CreateButton({
		Name = "Cancel Movement", Interact = "Cancel",
		Description = "Cancels the manual click job and the current manual movement only",
		Callback = function()
			removeJobs("ManualClick")
			removeJobs("ManualMove")
			hideMarker()
		end,
	})

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not state.clickDestination or unloaded then
			return
		end
		local inputType = input.UserInputType
		if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = workspace.CurrentCamera
		local character, humanoid, rootPart = getCharacter()
		if not camera or not character then
			return
		end
		local ray
		if inputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local mouse = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, ensureMarker() }
		local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or result.Position.Y <= workspace.FallenPartsDestroyHeight then
			notifyThrottled("novalid", 4, "Click Destination", "No valid destination")
			return
		end
		local position = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		removeJobs("ManualClick")
		showMarker(result.Position)
		local current = movement.current
		if current and current.owner ~= "ManualClick" then
			current.token.cancelled = true
			current.requeue = true
		end
		submitJob("ManualClick", "destination", 100, destinationJob(position), 30)
	end))

	utilsTab:CreateSection({ Name = "Utilities", Description = "General helpers" })
	local idleConnection = nil
	local antiAfkToggle = utilsTab:CreateToggle({
		Name = "Anti AFK", Description = "Prevents the idle kick by simulating input when Roblox reports idling", Flag = "bhm_AntiAfk", CurrentValue = false,
		Callback = function(value)
			if idleConnection then
				pcall(function()
					idleConnection:Disconnect()
				end)
				idleConnection = nil
			end
			if value then
				pcall(function()
					local virtualUser = game:GetService("VirtualUser")
					idleConnection = player.Idled:Connect(function()
						pcall(function()
							virtualUser:CaptureController()
							virtualUser:ClickButton2(Vector2.new())
						end)
					end)
				end)
			end
		end,
	})
	table.insert(automationToggles, antiAfkToggle)

	local function stopAll()
		for _, toggle in ipairs(automationToggles) do
			pcall(function()
				toggle:Set(false)
			end)
		end
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		movement.jobs = {}
		if movement.current then
			movement.current.token.cancelled = true
			movement.current.requeue = false
		end
		movement.controllerRequests = {}
		hideMarker()
		startCoreLoops()
	end

	utilsTab:CreateButton({
		Name = "Stop All Automation", Interact = "Stop",
		Description = "Turns off every automation, clears queued movement and releases character overrides",
		Callback = stopAll,
	})

	experimentalTab:CreateSection({ Name = "Experimental", Description = "May be rejected or desync with the server" })
	local walkToggle = experimentalTab:CreateToggle({
		Name = "Walk Speed Override", Flag = "bhm_WalkOverride", CurrentValue = false,
		Description = "Warning: the game runs an anti cheat; speeds above its walk curve can get flagged",
		Callback = function(value)
			state.walkSpeedOverride = value and true or false
			movement.controllerRequests.WalkSpeed = value and state.walkSpeedValue or nil
		end,
	})
	table.insert(automationToggles, walkToggle)
	experimentalTab:CreateSlider({
		Name = "Walk Speed Value", Description = "Requested WalkSpeed; the game's maximum walk speed is 300",
		Range = { 16, GameData.Config.MaxWalkSpeed }, Increment = 1, CurrentValue = 100, Flag = "bhm_WalkValue",
		Callback = function(value)
			state.walkSpeedValue = value
			if state.walkSpeedOverride then
				movement.controllerRequests.WalkSpeed = value
			end
		end,
	})
	local supernovaToggle
	supernovaToggle = experimentalTab:CreateToggle({
		Name = "Auto Supernova", Flag = "bhm_AutoSupernova", CurrentValue = false,
		Description = "Warning: repeatedly asks for the prestige reset once Mass reaches the requirement. Not part of Auto Progress",
		Callback = function(value)
			featureOwn.supernova = value and true or false
			refreshFeature("supernova")
		end,
	})
	table.insert(automationToggles, supernovaToggle)

	table.insert(connections, player.AttributeChanged:Connect(markDirty))
	table.insert(connections, player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			rebuildStatListeners(child)
		end
	end))
	table.insert(connections, player.ChildRemoved:Connect(function(child)
		if child == statistics.folder then
			rebuildStatListeners(nil)
		end
	end))
	task.spawn(function()
		local folder = player:WaitForChild("leaderstats", 5)
		if folder and not unloaded and statistics.folder ~= folder then
			rebuildStatListeners(folder)
		end
	end)

	local upgradeRemote = getRemote("UpgradeResult")
	if upgradeRemote then
		table.insert(connections, upgradeRemote.OnClientEvent:Connect(markDirty))
	end

	local foundCount, missing = 0, {}
	local total = 0
	for key, entry in pairs(RemoteSchema) do
		total = total + 1
		local remote = resolve(ReplicatedStorage, table.unpack(entry.path))
		if remote then
			Remotes[key] = remote
			foundCount = foundCount + 1
		else
			table.insert(missing, key)
		end
	end
	table.sort(missing)
	local missingText = ""
	for index = 1, math.min(3, #missing) do
		missingText = missingText .. (index > 1 and ", " or "") .. missing[index]
	end
	Gui:Notify({
		Title = "Startup Check",
		Content = foundCount .. " of " .. total .. " remotes found" .. (#missing > 0 and (", missing: " .. missingText) or ""),
		Duration = 4,
	})

	startCoreLoops()
	refreshAllFeatures()

	local function Unload()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		connections = {}
		if idleConnection then
			pcall(function()
				idleConnection:Disconnect()
			end)
		end
		disconnectStatListeners()
		movement.jobs = {}
		movement.controllerRequests = {}
		releaseController()
		cancelTween()
		if movementState.marker then
			pcall(function()
				movementState.marker:Destroy()
			end)
			movementState.marker = nil
		end
	end

	return {
		Tabs = { statisticsTab, farmTab, progressTab, teleportTab, utilsTab, experimentalTab },
		Unload = Unload,
	}
end

return Framework