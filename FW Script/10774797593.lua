local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer
	local connections = {}
	local generations = {}
	local lastNotify = {}
	local lastFire = {}
	local buttonDebounce = {}
	local toggles = {}
	local GameData = {}
	local RemoteSchema = {}
	local remotes = {}
	local unloaded = false

	local function resolve(root, ...)
		local current = root
		for _, piece in ipairs({ ... }) do
			if typeof(current) ~= "Instance" then
				return nil
			end
			current = current:FindFirstChild(piece)
			if not current then
				return nil
			end
		end
		return current
	end

	local function notifyOnce(key, title, content, duration)
		local now = os.clock()
		if lastNotify[key] and now - lastNotify[key] < 5 then
			return
		end
		lastNotify[key] = now
		Gui:Notify({ Title = title, Content = content, Duration = duration or 4 })
	end

	local function fmtInt(value)
		local num = tonumber(value)
		if not num then
			return tostring(value)
		end
		if math.abs(num) >= 1e15 then
			return string.format("%.3e", num)
		end
		local formatted = string.format("%.0f", num)
		while true do
			local replaced
			formatted, replaced = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
			if replaced == 0 then
				break
			end
		end
		return formatted
	end

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false, nil
		end
		local args = table.pack(...)
		local results = table.pack(pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end
			remote:FireServer(table.unpack(args, 1, args.n))
			return true
		end))
		if not results[1] then
			return false, nil
		end
		return true, results[2], results[3], results[4]
	end

	local function callRemote(key, ...)
		local schema = RemoteSchema[key]
		if not schema then
			return false
		end
		if not schema.automate then
			notifyOnce("noauto" .. key, "Not automated", schema.path .. " is verified but automation is disabled for it", 4)
			return false
		end
		local remote = remotes[key]
		if not remote then
			notifyOnce("missing" .. key, "Remote missing", schema.path .. " was not found in the game tree", 4)
			return false
		end
		local now = os.clock()
		local gate = schema.minInterval or 0.1
		local last = lastFire[key] or 0
		if now - last < gate then
			return false
		end
		lastFire[key] = now
		local okResult, resultOne, resultTwo, resultThree = fire(remote, ...)
		if not okResult then
			notifyOnce("fail" .. key, "Remote error", schema.path .. " failed: " .. tostring(resultOne), 4)
			return false
		end
		return true, resultOne, resultTwo, resultThree
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generations[name] = (generations[name] or 0) + 1
		local myGen = generations[name]
		task.spawn(function()
			while myGen == generations[name] and not unloaded do
				local okWait, waitTime = pcall(intervalFn)
				if not okWait or type(waitTime) ~= "number" or waitTime < 0.1 then
					waitTime = 0.1
				end
				task.wait(waitTime)
				if myGen ~= generations[name] or unloaded then
					break
				end
				if not isActive() then
					break
				end
				pcall(fn)
			end
		end)
	end

	local function getCharacter()
		local character = LocalPlayer.Character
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
	GameData.Config = {
		OfflineProduct = 3728476463,
		OfflineCapSeconds = 86400,
		OfflineRate = 0.15,
		StartMass = 1,
		StartSpeed = 10,
		MaxWalkSpeed = 300,
		IncomeBase = 1.875,
		IncomeExp = 0.95,
		TrainTick = 0.2,
		FriendBonus = 0.1,
		GuideFeeds = 3,
		TutorialGrowth = 2,
		PlayBoost = 2,
		NpcGate = 0.85,
		NpcGateText = "You're not fast enough for this yet...",
		MoneyPass = 2066618548,
		HoleCurve = { Start = 0.5, Burst = 0.6, BurstTau = 0.7, Soft = 1, Slope = 0.1, Bends = { { 5, 0.15 }, { 12, 0.03 } } },
		WalkCurve = { { 10, 25 }, { 100, 34 }, { 1000, 46 }, { 10000, 64 }, { 100000, 88 }, { 1000000, 118 }, { 10000000, 145 }, { 100000000, 168 }, { 1000000000, 190 }, { 10000000000, 210 }, { 100000000000, 230 }, { 1000000000000, 250 }, { 10000000000000, 270 }, { 100000000000000, 300 } },
		EventKinds = { "Cash", "Speed", "Luck", "Mass", "PassXP", "Hatch" },
		HubArea = { Name = "Safe Zone" },
		ZoneLadder = { Inserted = 7, Shift = 684 },
		HubDecor = { "CubeTreeTall", "CubeTreeWide", "Bush", "Rock" },
	}
	GameData.Formulas = {}
	function GameData.Formulas.income(mass, _, extra)
		return mass <= GameData.Config.StartMass and 0 or GameData.Config.IncomeBase * math.max(mass, 0) ^ GameData.Config.IncomeExp * (extra or 1)
	end
	function GameData.Formulas.walkSpeed(speed)
		local curve = GameData.Config.WalkCurve
		local minMass = curve[1][1]
		local logMass = math.log10(math.max(speed, minMass))
		for index = 2, #curve do
			local upperMass = math.log10(curve[index][1])
			if logMass > upperMass then
				continue
			end
			local lowerMass = math.log10(curve[index - 1][1])
			local lowerSpeed = curve[index - 1][2]
			return lowerSpeed + (curve[index][2] - lowerSpeed) * (logMass - lowerMass) / (upperMass - lowerMass)
		end
		return math.min(GameData.Config.MaxWalkSpeed, curve[#curve][2])
	end
	function GameData.Formulas.supernovaNeed(count)
		return GameData.Supernova.First * GameData.Supernova.Step ^ math.max(count, 0)
	end
	function GameData.Formulas.supernovaCash(count)
		return 1 + GameData.Supernova.CashBonus * math.max(count, 0)
	end
	function GameData.Formulas.cashMultiplier(player)
		if not player then
			return 1
		end
		local vipPart = (not player:GetAttribute("Vip") and 1 or GameData.Vip.CashMultiplier)
		local doublePart = (player:GetAttribute("DoubleMoney") and 2 or 1)
		local friendPart = (1 + GameData.Config.FriendBonus * (tonumber(player:GetAttribute("Friends")) or 0))
		local eventValue = GameData.Formulas.eventValue("Cash")
		local novaPart = GameData.Formulas.supernovaCash(tonumber(player:GetAttribute("Supernovas")) or 0)
		local moonPart = (1 + (tonumber(player:GetAttribute("MoonCash")) or 0))
		local groupPart = (player:GetAttribute("InGroup") ~= true and 1 or 1 + GameData.Group.Bonus)
		return vipPart * doublePart * friendPart * eventValue * novaPart * moonPart * groupPart
	end
	function GameData.Formulas.eventValue(kind)
		local value = Workspace:GetAttribute("Event" .. kind)
		local ends = Workspace:GetAttribute("Event" .. kind .. "Ends")
		if type(value) ~= "number" or value <= 1 or type(ends) ~= "number" or Workspace:GetServerTimeNow() >= ends then
			return 1
		end
		return value
	end
	function GameData.Formulas.millGain(player, level)
		local tiers = GameData.Treadmill.Tiers
		local tier = tiers[level or (player and tonumber(player:GetAttribute("MillLevel")) or 1)] or tiers[1]
		local limitedId = GameData.Formulas.limitedMill(player)
		if not limitedId then
			return tier.Gain
		end
		local limited = GameData.Limited[limitedId]
		return math.max(tier.Gain, limited.Gain or 0)
	end
	function GameData.Formulas.limitedMill(player)
		if not player then
			return nil
		end
		for _, id in ipairs(GameData.LimitedOrder) do
			local attrValue = tonumber(player:GetAttribute("Limited" .. id)) or 0
			if attrValue > 0 and GameData.Limited[id].Model then
				return id
			end
		end
		return nil
	end
	function GameData.Formulas.trailMultiplier(player)
		if not player then
			return 1
		end
		local trailId = player:GetAttribute("Trail")
		local trail = GameData.Formulas.trailById(trailId)
		local trailPart = (not trail and 1 or trail.Multiplier)
		local vipPart = (not player:GetAttribute("Vip") and 1 or GameData.Vip.GainMultiplier)
		local boostPart = 2 ^ (player:GetAttribute("SpeedBoostTier") or 0)
		local eventPart = GameData.Formulas.eventValue("Speed")
		local moonPart = (1 + (tonumber(player:GetAttribute("MoonSpeed")) or 0))
		local skinPart = (math.max(0, tonumber(player:GetAttribute("SkinSpeed")) or 0) + 1)
		return trailPart * vipPart * boostPart * eventPart * moonPart * skinPart
	end
	function GameData.Formulas.trailById(id)
		for _, trail in ipairs(GameData.Trails) do
			if trail.Id == id then
				return trail
			end
		end
		return nil
	end
	function GameData.Treadmill.nextCost(level)
		local nextTier = GameData.Treadmill.Tiers[(level or 0) + 1]
		if nextTier then
			return nextTier.Price
		end
		return nil
	end
	GameData.Vip = { Gamepass = 2071182893, Model = "Vip", GainMultiplier = 2, CashMultiplier = 1.25 }
	GameData.WhiteHole = { Gamepass = 2088784633, Attribute = "WhiteHole", Multiplier = 10 }
	GameData.Group = { Id = 15059742, Bonus = 0.1, PopupAfter = 600, LikeAfter = 1200 }
	GameData.GiftProducts = { Vip = 3731762161, DoubleMoney = 3731762212, WhiteHole = 3732008495 }
	GameData.SpeedBoostProducts = { 3728481420, 3728481469, 3728481518, 3728481573, 3728481651, 3728481706, 3728481750, 3728481786, 3728481822, 3728481871, 3728481918, 3728481979 }
	GameData.ServerLuck = { Product = 3728897679, Multiplier = 2, Minutes = 30 }
	GameData.StarterPack = { Product = 3737955844, Robux = 99, Seconds = 900, Cash = { Minutes = 60, MinCash = 20000 }, Speed = { Minutes = 60, MinSpeed = 10000 }, Cores = { 1, 2, 3 } }
	GameData.TreadmillAd = { Product = 3737955826, PlacementId = 430395557092700, Every = 300, Show = 20, Seconds = 60, Cooldown = 240 }
	GameData.Treadmill = {
		TrainTick = 0.2,
		MaxLevel = 15,
		Tiers = {
			{ Tier = "Basic", Model = "Normal", Gain = 6, Price = 100 },
			{ Tier = "Golden", Model = "Golden", Gain = 15, Price = 15000 },
			{ Tier = "Dogsled", Model = "SledDog", Gain = 36, Price = 60000 },
			{ Tier = "Kraken", Model = "Kraken", Gain = 90, Price = 1000000 },
			{ Tier = "Gumball", Model = "Gumball", Gain = 240, Price = 120000000 },
			{ Tier = "Dragon", Model = "DragonLair", Gain = 300, Price = 10000000000 },
			{ Tier = "Volcano Forge", Model = "VolcanoForge", Gain = 750, Price = 1000000000000 },
			{ Tier = "Circuit Board", Model = "CircuitBoard", Gain = 1200, Price = 10000000000000 },
			{ Tier = "Fossil Dig", Model = "FossilDig", Gain = 1600, Price = 25000000000000 },
			{ Tier = "Steamworks", Model = "SteamWorks", Gain = 2000, Price = 600000000000000 },
			{ Tier = "Launch Pad", Model = "LaunchPad", Gain = 3000, Price = 7500000000000000 },
			{ Tier = "Werewolf", Model = "Werewolf", Gain = 10000, Price = 5e17 },
			{ Tier = "Haunted Mansion", Model = "HauntedMansion", Gain = 20000, Price = 2e19 },
			{ Tier = "Fairy", Model = "Fairy", Gain = 32000, Price = 1e21 },
			{ Tier = "Jackal Gate", Model = "JackalGate", Gain = 64000, Price = 4e21 },
		},
		RobuxProducts = { [2] = 3728478763, [3] = 3728478789, [4] = 3728478812, [5] = 3728478919, [6] = 3728478954, [7] = 3728478974, [8] = 3728479097, [9] = 3728479177, [10] = 3728479211, [11] = 3728479243, [12] = 3728479420, [13] = 3728479452, [14] = 3728479894, [15] = 3728480170 },
	}
	GameData.RobuxShop = {
		{ Id = "Treadmill", Kind = "Featured", Name = "Treadmill Level", Product = 0 },
		{ Id = "Vip", Kind = "Featured", Name = "VIP", Attribute = "Vip", Gamepass = 2071182893 },
		{ Id = "Cash1", Kind = "Cash", Minutes = 5, MinCash = 1000, Product = 3728480381 },
		{ Id = "Cash2", Kind = "Cash", Minutes = 15, MinCash = 3000, Product = 3728480441 },
		{ Id = "Cash3", Kind = "Cash", Minutes = 60, MinCash = 12000, Product = 3728480495 },
		{ Id = "Cash4", Kind = "Cash", Minutes = 180, MinCash = 40000, Product = 3728480542 },
		{ Id = "Cash5", Kind = "Cash", Minutes = 600, MinCash = 150000, Product = 3728480583 },
		{ Id = "Speed1", Kind = "Speed", Minutes = 5, MinSpeed = 500, Product = 3728480963 },
		{ Id = "Speed2", Kind = "Speed", Minutes = 15, MinSpeed = 1500, Product = 3728481004 },
		{ Id = "Speed3", Kind = "Speed", Minutes = 45, MinSpeed = 5000, Product = 3728481051 },
		{ Id = "Speed4", Kind = "Speed", Minutes = 120, MinSpeed = 15000, Product = 3728481110 },
		{ Id = "Speed5", Kind = "Speed", Minutes = 300, MinSpeed = 40000, Product = 3728481162 },
		{ Id = "Speed6", Kind = "Speed", Minutes = 720, MinSpeed = 100000, Product = 3728481224 },
		{ Id = "Money", Kind = "Featured", Name = "2x MONEY", Attribute = "DoubleMoney", Gamepass = 2066618548 },
		{ Id = "SpeedBoost", Kind = "Featured", Name = "2x SPEED" },
		{ Id = "ServerLuck", Kind = "Luck", Name = "2x SERVER LUCK", Product = 3728897679 },
	}
	GameData.Supernova = { First = 300000, Step = 40, CashBonus = 1, Delay = 3.9, SkipProduct = 3736474574, SkipRobux = 29, Show = { Fly = 0.6, ShrinkAt = 1.4, Pop = 3.9, Back = 4.4, End = 5, Dot = 0.6, Follow = 0.55 } }
	GameData.Trails = {
		{ Id = "Silver", Name = "Silver", Multiplier = 1.5, Price = 100 },
		{ Id = "Slime", Name = "Green", Product = 3728483071, Multiplier = 2, Price = 5000 },
		{ Id = "Ocean", Name = "Blue", Product = 3728483104, Multiplier = 2.5, Price = 25000 },
		{ Id = "Amethyst", Name = "Purple", Product = 3728483160, Multiplier = 3, Price = 400000 },
		{ Id = "Gold", Name = "Golden", Product = 3728483220, Multiplier = 3.5, Price = 30000000 },
		{ Id = "Ruby", Name = "Red", Product = 3728483268, Multiplier = 4, Price = 1500000000 },
		{ Id = "Neon", Name = "Bubblegum", Product = 3728483497, Multiplier = 5, Price = 150000000000 },
		{ Id = "Dino", Name = "Dino", Product = 3742728521, Multiplier = 6, Price = 5000000000000 },
		{ Id = "Galaxy", Name = "Galaxy", Product = 3728483301, Multiplier = 7, Price = 3e16 },
		{ Id = "Zebra", Name = "Secret", Product = 3728483382, Multiplier = 10, Price = 3e18 },
		{ Id = "Fairy", Name = "Fairy", Product = 3736214484, Multiplier = 15, Price = 2.5e20 },
		{ Id = "Pharaoh", Name = "Pharaoh", Product = 3738207321, Multiplier = 20, Price = 5e21 },
	}
	GameData.FutureTrails = { { Id = "Rainbow", Name = "Divine", Product = 3728483566, Multiplier = 14, Price = 9e16 }, { Id = "Diamond", Name = "Moonbloom", Product = 3728483663, Multiplier = 20, Price = 1.5e18 } }
	GameData.TrailRarity = { "Common", "Uncommon", "Uncommon", "Rare", "Rare", "Epic", "Epic", "Epic", "Legendary", "Legendary", "Mythic", "Mythic" }
	GameData.PrizeRarity = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }
	GameData.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }
	GameData.RarityFx = { SkipLowest = 2, AllFrom = 4, RaysTop = 2, MaxOutlines = 20, Range = 220 }
	GameData.HoleSizes = {
		{ Name = "Tiny Hole", Mass = 0, Cash = 0, Speed = 0 },
		{ Name = "Baby Hole", Mass = 25, Cash = 400, Speed = 25 },
		{ Name = "Hungry Hole", Mass = 400, Cash = 5600, Speed = 250 },
		{ Name = "Chunky Hole", Mass = 5000, Cash = 61000, Speed = 2000 },
		{ Name = "Big Hole", Mass = 50000, Cash = 550000, Speed = 10000 },
		{ Name = "Huge Hole", Mass = 500000, Cash = 4900000, Speed = 85000 },
		{ Name = "Mega Hole", Mass = 5000000, Cash = 43000000, Speed = 200000 },
		{ Name = "Giant Hole", Mass = 100000000, Cash = 750000000, Speed = 350000 },
		{ Name = "Titan Hole", Mass = 400000000, Cash = 2800000000, Speed = 600000 },
		{ Name = "Galactic Hole", Mass = 50000000000, Cash = 270000000000, Speed = 2000000 },
		{ Name = "Cosmic Hole", Mass = 5000000000000, Cash = 22000000000000, Speed = 40000000 },
		{ Name = "Supermassive Hole", Mass = 20000000000000, Cash = 81000000000000, Speed = 80000000 },
		{ Name = "Quasar Hole", Mass = 100000000000000, Cash = 370000000000000, Speed = 230000000 },
		{ Name = "Hypernova Hole", Mass = 400000000000000, Cash = 1400000000000000, Speed = 500000000 },
		{ Name = "Omega Hole", Mass = 1500000000000000, Cash = 4900000000000000, Speed = 1000000000 },
		{ Name = "Void Hole", Mass = 4000000000000000, Cash = 1.2e16, Speed = 2000000000 },
		{ Name = "Eclipse Hole", Mass = 1.2e16, Cash = 3.5e16, Speed = 3500000000 },
		{ Name = "Infinity Hole", Mass = 3.5e16, Cash = 9.8e16, Speed = 6000000000 },
	}
	GameData.LimitedOrder = { "BlackHole", "BlackHolePen", "BlackHoleMoon" }
	GameData.Limited = {
		BlackHole = { Title = "Black Hole Treadmill", Model = "BlackHole", Gain = 250000, Closed = true, Stock = 100, StartSold = 6, Exempt = 1, Prices = { { UpTo = 25, Price = 799, Product = 3735836921 }, { UpTo = 50, Price = 999, Product = 3735836980 }, { UpTo = 75, Price = 1299, Product = 3735836999 }, { UpTo = 100, Price = 1499, Product = 3735837018 } } },
		BlackHolePen = { Kind = "Skin", Title = "Black Hole Pen", Skin = "BlackHolePen", Stock = 250, StartSold = 0, Exempt = 0, Prices = { { UpTo = 50, Price = 999, Product = 3740044050 }, { UpTo = 100, Price = 1199, Product = 3740043961 }, { UpTo = 150, Price = 1399, Product = 3740044070 }, { UpTo = 200, Price = 1599, Product = 3740044086 }, { UpTo = 250, Price = 1799, Product = 3740386409 } } },
		BlackHoleMoon = { Kind = "Moon", Title = "Black Hole Moon", Moon = "EventHorizon", Perk = "+1000% ALL STATS", Stock = 250, StartSold = 0, Exempt = 0, Prices = { { UpTo = 50, Price = 999, Product = 3740462361 }, { UpTo = 100, Price = 1199, Product = 3740462496 }, { UpTo = 150, Price = 1399, Product = 3740462521 }, { UpTo = 200, Price = 1599, Product = 3740462543 }, { UpTo = 250, Price = 1799, Product = 3740462564 } } },
	}
	GameData.Zones = {
		{ Name = "Dog Park", Guardian = "Mail Carrier", Recommended = 10, GuardianSpeed = 13, Difficulty = "Easy", RewardScale = nil, Items = { { Name = "Kite", Model = "Kite", Mass = 1, Weight = 30 }, { Name = "Garden Gnome", Model = "GardenGnome", Mass = 2, Weight = 26 }, { Name = "Picnic Basket", Model = "PicnicBasket", Mass = 3, Weight = 22 }, { Name = "Fire Hydrant", Model = "FireHydrant", Mass = 4, Weight = 19 }, { Name = "Park Bench", Model = "ParkBench", Mass = 6, Weight = 15 }, { Name = "Swing Set", Model = "SwingSet", Mass = 8, Weight = 12 }, { Name = "Hot Dog Cart", Model = "HotDogCart", Mass = 10, Weight = 9 }, { Name = "Park Fountain", Model = "ParkFountain", Mass = 15, Weight = 6 } } },
		{ Name = "Frost", Guardian = "Yeti Trapper", Recommended = 700, Difficulty = "Medium", RewardScale = nil, Items = { { Name = "Hot Cocoa Mug", Model = "HotCocoaMug", Mass = 30, Weight = 30 }, { Name = "Snow Globe", Model = "SnowGlobe", Mass = 40, Weight = 26 }, { Name = "Ice Skates", Model = "IceSkates", Mass = 50, Weight = 22 }, { Name = "Penguin", Model = "Penguin", Mass = 70, Weight = 19 }, { Name = "Sled", Model = "Sled", Mass = 90, Weight = 15 }, { Name = "Snowmobile", Model = "Snowmobile", Mass = 120, Weight = 12 }, { Name = "Ice Fishing Hut", Model = "IceFishingHut", Mass = 150, Weight = 9 }, { Name = "Frozen Mammoth", Model = "FrozenMammoth", Mass = 200, Weight = 6 } } },
		{ Name = "Ocean", Guardian = "Deep-Sea Diver", Recommended = 7500, Difficulty = "Hard", RewardScale = nil, Items = { { Name = "Pirate Hat", Model = "PirateHat", Mass = 400, Weight = 30 }, { Name = "Message in a Bottle", Model = "MessageInABottle", Mass = 600, Weight = 26 }, { Name = "Life Ring", Model = "LifeRing", Mass = 800, Weight = 22 }, { Name = "Diving Helmet", Model = "DivingHelmet", Mass = 1000, Weight = 19 }, { Name = "Ship's Wheel", Model = "ShipsWheel", Mass = 1500, Weight = 15 }, { Name = "Anchor", Model = "Anchor", Mass = 2000, Weight = 12 }, { Name = "Treasure Chest", Model = "TreasureChest", Mass = 2500, Weight = 9 }, { Name = "Submarine", Model = "Submarine", Mass = 3500, Weight = 6 } } },
		{ Name = "Candy", Guardian = "Gingerbread Warden", Recommended = 60000, Difficulty = "Extra Hard", RewardScale = nil, Items = { { Name = "Wrapped Candy", Model = "WrappedCandy", Mass = 5000, Weight = 30 }, { Name = "Donut", Model = "Donut", Mass = 7000, Weight = 26 }, { Name = "Cupcake", Model = "Cupcake", Mass = 9000, Weight = 22 }, { Name = "Gingerbread Man", Model = "GingerbreadMan", Mass = 12000, Weight = 19 }, { Name = "Gumball Machine", Model = "GumballMachine", Mass = 18000, Weight = 15 }, { Name = "Ice Cream Sundae", Model = "IceCreamSundae", Mass = 25000, Weight = 12 }, { Name = "Birthday Cake", Model = "BirthdayCake", Mass = 40000, Weight = 9 }, { Name = "Gingerbread House", Model = "GingerbreadHouse", Mass = 60000, Weight = 6 } } },
		{ Name = "Lava", Guardian = "Ember Dragon", Recommended = 290000, Difficulty = "Insane", RewardScale = nil, Items = { { Name = "Magma Rock", Model = "MagmaRock", Mass = 120000, Weight = 30 }, { Name = "Lava Lamp", Model = "LavaLamp", Mass = 200000, Weight = 26 }, { Name = "Dragon Egg", Model = "DragonEgg", Mass = 300000, Weight = 22 }, { Name = "Molten Anvil", Model = "MoltenAnvil", Mass = 400000, Weight = 19 }, { Name = "Fire Totem", Model = "FireTotem", Mass = 600000, Weight = 15 }, { Name = "Lava Cauldron", Model = "LavaCauldron", Mass = 800000, Weight = 12 }, { Name = "Dragon Skull", Model = "DragonSkull", Mass = 1200000, Weight = 9 }, { Name = "Obsidian Throne", Model = "ObsidianThrone", Mass = 1500000, Weight = 6 } } },
		{ Name = "Robot", Guardian = "Robo-Warden", Recommended = 2600000, Difficulty = "Savage", RewardScale = nil, Items = { { Name = "Battery", Model = "Battery", Mass = 1200000, Weight = 30 }, { Name = "Golden Gear", Model = "GoldenGear", Mass = 2000000, Weight = 26 }, { Name = "Helper Bot", Model = "HelperBot", Mass = 3000000, Weight = 22 }, { Name = "Retro Computer", Model = "RetroComputer", Mass = 4000000, Weight = 19 }, { Name = "Robot Arm", Model = "RobotArm", Mass = 6000000, Weight = 15 }, { Name = "Arcade Cabinet", Model = "ArcadeCabinet", Mass = 8000000, Weight = 12 }, { Name = "Power Core", Model = "PowerCore", Mass = 12000000, Weight = 9 }, { Name = "Giant Mech", Model = "GiantMech", Mass = 15000000, Weight = 6 } } },
		{ Name = "Dino Jungle", Guardian = "T-Rex", Recommended = 30000000, Difficulty = "Primal", RewardScale = nil, Items = { { Name = "Amber Chunk", Model = "AmberChunk", Mass = 12000000, Weight = 30 }, { Name = "Trilobite Fossil", Model = "TrilobiteFossil", Mass = 20000000, Weight = 26 }, { Name = "Dino Egg Nest", Model = "DinoEggNest", Mass = 30000000, Weight = 22 }, { Name = "Stone Wheel", Model = "StoneWheel", Mass = 40000000, Weight = 19 }, { Name = "Baby Raptor", Model = "BabyRaptor", Mass = 60000000, Weight = 15 }, { Name = "Triceratops Skull", Model = "TriceratopsSkull", Mass = 80000000, Weight = 12 }, { Name = "Mini Volcano", Model = "MiniVolcano", Mass = 120000000, Weight = 9 }, { Name = "Ankylosaurus", Model = "Ankylosaurus", Mass = 150000000, Weight = 6 } } },
		{ Name = "Space", Guardian = "Alien Abductor", Recommended = 200000000, RewardScale = 0.05, Difficulty = "Demon", Items = { { Name = "Meteorite", Model = "Meteorite", Mass = 120000000, Weight = 30 }, { Name = "Ray Gun", Model = "RayGun", Mass = 200000000, Weight = 26 }, { Name = "Astronaut Helmet", Model = "AstronautHelmet", Mass = 300000000, Weight = 22 }, { Name = "Alien Egg", Model = "AlienEgg", Mass = 400000000, Weight = 19 }, { Name = "Moon Rover", Model = "MoonRover", Mass = 600000000, Weight = 15 }, { Name = "Rocket Ship", Model = "RocketShip", Mass = 800000000, Weight = 12 }, { Name = "Mini Sun", Model = "MiniSun", Mass = 1200000000, Weight = 9 }, { Name = "Baby Black Hole", Model = "BabyBlackHole", Mass = 1500000000, Weight = 6 } } },
		{ Name = "Spooky", Guardian = "Grim Reaper", Recommended = 1200000000, RewardScale = 0.05, Difficulty = "Impossible", Items = { { Name = "Candle", Model = "Candle", Mass = 12000000000, Weight = 30 }, { Name = "Potion Bottle", Model = "PotionBottle", Mass = 20000000000, Weight = 26 }, { Name = "Jack-o'-Lantern", Model = "JackOLantern", Mass = 30000000000, Weight = 22 }, { Name = "Spell Book", Model = "SpellBook", Mass = 40000000000, Weight = 19 }, { Name = "Witch's Cauldron", Model = "WitchsCauldron", Mass = 60000000000, Weight = 15 }, { Name = "Grandfather Clock", Model = "GrandfatherClock", Mass = 80000000000, Weight = 12 }, { Name = "Coffin", Model = "Coffin", Mass = 120000000000, Weight = 9 }, { Name = "Ghost Ship", Model = "GhostShip", Mass = 150000000000, Weight = 6 } } },
		{ Name = "Magical Forest", Guardian = "Fairy Queen", Recommended = 46000000000, RewardScale = 0.05, Difficulty = "Mythic", Items = { { Name = "Acorn Teacup", Model = "AcornTeacup", Mass = 120000000000, Weight = 30 }, { Name = "Pixie Dust Jar", Model = "PixieDustJar", Mass = 200000000000, Weight = 26 }, { Name = "Glowing Mushroom", Model = "GlowingMushroom", Mass = 300000000000, Weight = 22 }, { Name = "Fairy Lantern", Model = "FairyLantern", Mass = 400000000000, Weight = 19 }, { Name = "Golden Harp", Model = "GoldenHarp", Mass = 600000000000, Weight = 15 }, { Name = "Toadstool House", Model = "ToadstoolHouse", Mass = 800000000000, Weight = 12 }, { Name = "Unicorn", Model = "Unicorn", Mass = 1200000000000, Weight = 9 }, { Name = "Wishing Tree Sapling", Model = "WishingTreeSapling", Mass = 1500000000000, Weight = 6 } } },
		{ Name = "Pharaoh's Tomb", Guardian = "Jackal Tomb Guard", Recommended = 138000000000, RewardScale = 0.05, Difficulty = "Cursed", Items = { { Name = "Scarab Amulet", Model = "ScarabAmulet", Mass = 1200000000000, Weight = 30 }, { Name = "Golden Ankh", Model = "GoldenAnkh", Mass = 2000000000000, Weight = 26 }, { Name = "Canopic Jar", Model = "CanopicJar", Mass = 3000000000000, Weight = 22 }, { Name = "Golden Death Mask", Model = "GoldenDeathMask", Mass = 4000000000000, Weight = 19 }, { Name = "Bastet Cat Statue", Model = "BastetCatStatue", Mass = 6000000000000, Weight = 15 }, { Name = "Pharaoh's Throne", Model = "PharaohsThrone", Mass = 8000000000000, Weight = 12 }, { Name = "Sarcophagus", Model = "Sarcophagus", Mass = 12000000000000, Weight = 9 }, { Name = "Obelisk", Model = "Obelisk", Mass = 15000000000000, Weight = 6 } } },
	}
	GameData.Chase = { HeadStart = 0.6, AlertSlack = 0.15, ChaseAt = 0.6, DashAt = 10, CatchShare = 0.85, CatchPast = 20, HubMargin = 25, PaceFloor = 0.6, DeeperClose = 0.25, KeepUpGain = 26, KeepUpFactor = 8, ReAlertGrace = 5, DashRadius = 7, DashClearance = 1.5, CatchRadius = 5, StillSpeed = 2, RagdollTime = 2.5, KnockSpeed = 45, KnockUp = 26, HitsToBreak = 0, PauseAfterHit = 0.8, FastFactor = 2.5, ReturnSpeed = 150, FetchSpeed = 150, CarrySpeed = 120, Roam = { Speed = 11, PerStud = 0.45, PauseMin = 1.5, PauseMax = 4, LegMin = 25, LegMax = 110, EdgeMargin = 10, DecorClear = 3, FarPart = 0.3333333333333333 } }
	GameData.ChaseConfigExtras = { Announce = { Time = 6, OnJoinDelay = 5 } }
	GameData.Bat = { Cooldown = 1, HitDelay = 0.33, Swing = 1, Reach = 13.5, Arc = -0.3, Close = 5.5, RagdollTime = 3, KnockSpeed = 45, KnockUp = 28 }
	GameData.Item = { RespawnMin = 6, RespawnMax = 12, PromptHold = 0.3, RerollAfter = 150, DevLife = 3600, FarHalfFrom = 5, PromptDistance = 9, HoldUp = 0.7, HoldBottom = -0.3, HoldReach = 1.9, HoldOut = 1, LabelDistance = 80 }
	GameData.MassRoll = { Spread = 1.4, BigChance = 0.18, TailExp = 1, Max = 1000, SizeExp = 0.5, MaxStuds = 100, SizeMax = 30, ZoneGrowth = 0.11, Tiers = { { Name = "COLOSSAL", Min = 300 }, { Name = "GIGANTIC", Min = 50 }, { Name = "MASSIVE", Min = 10 }, { Name = "HEAVY", Min = 2 } } }
	GameData.Anim = { Spawn = 0.7, Lift = 0.25, Drop = 0.45, Place = 0.4, Feed = 1.6, Break = 0.6, Hole = 0.6, Despawn = 0.45, Fuse = 0.9, Rise = 1.2, Land = 4, LandFall = 1 }
	GameData.Grow = { Time = 1, Squeeze = 0.8, SqueezeTime = 0.14, Whirl = 7, PullWhirl = 2.5, Flare = 0.6, Big = 1, Floor = 0.3, Sparks = { 18, 60 }, Kick = { 2.5, 6.5 } }
	GameData.Hole = { DiskRadius = 2.6, HaloSize = 6, CoreFit = 0.9, GlowSize = 9, Tip = 18, Spin = 22, InnerSpin = 55 }
	GameData.HoleLooks = { "103209186069889", "109832166256582", "118258145821662", "106138509334493", "90649909867239", "111530901004904", "139929941139832", "88290846989942", "102109842332356", "104113162022674", "89908638773853", "111363260777650", "128614847828936", "74164566152669", "85017468339898", "99004659029429", "109991154674200", "79081894650570" }
	GameData.Lighting = { ClockTime = 14, Brightness = 2.6, ShadowSoftness = 0.25, Saturation = 0.15, Contrast = 0.06, Bloom = { Intensity = 0.35, Size = 22, Threshold = 1.6 }, Atmosphere = { Density = 0.22, Offset = 0.2, Haze = 0.6 }, Clouds = { Cover = 0, Density = 0.55 } }
	GameData.Skies = { "97830386257080", "94175829265852", "126863847615004", "101392760559135", "119503772605363", "94200793847356", "132485840015132", "106726284977468", "97414754392134", "89813493756105", "103162541877762", "132000987261965", "86221987875421", "94426790499443", "72827163299694", "126648027288402", "86711014698439", "134301709658082", "97102746924295", "133511303350208", "87513692272959", "75232784752281", "72726507578805", "102137331157796" }
	GameData.DifficultyNames = { "Easy", "Medium", "Hard", "Extra Hard", "Insane", "Savage", "Demon", "Impossible", "Extreme", "Brutal", "Chaotic", "Nightmare", "Mythic", "Heavenly", "Cursed", "Primal" }
	GameData.PrizeSpots = { ScatterFrom = 4, FarShare = 0.3333333333333333, Spacing = 24, EdgeMargin = 14, DecorClear = 5, ClusterRadius = 26, ClusterSpacing = 9, Seed = 1511, Count = { 8, 8, 8, 12, 12, 12, 12, 12, 12, 12, 12 } }
	GameData.FairyRings = { Zone = 10, Count = 3, Radius = 10, Reach = 2.5, Life = 40, In = 0.9, Out = 0.7, Spacing = 70, Margin = 22, ChaseBoost = 1.25, HitlessAt = 1.25, NoCatch = 0.6, Mults = { 2, 3, 4, 5, 6, 7, 8, 9, 10 }, Weights = { 40, 25, 14, 8, 5, 3, 2.2, 1.6, 1.2 }, Layout = { "RingToadA", "RingStoneA", "RingToadB", "RingStoneB", "RingToadC", "RingStoneA", "RingToadA", "RingStoneB", "RingToadB", "RingStoneA", "RingToadC", "RingStoneB" }, Pump = { Lead = 0.15, Beat = 0.32, MinBeat = 0.17, Span = 1.6, Tail = 0.3, Swell = 0.08 } }
	GameData.FairyQuest = { Zone = 10, Model = "Firefly", Title = "Firefly", Size = 6, Need = 5, EveryMin = 360, EveryMax = 600, Life = 45, Cooldown = 900, MinCash = 1000, MinSpeed = 100, Wheel = { { Id = "Cash", Label = "CASH", Cash = 10, Weight = 26, Tier = 1 }, { Id = "Speed", Label = "SPEED", Speed = 10, Weight = 24, Tier = 1 }, { Id = "Wand", Label = "FAIRY WAND", Wand = 1, Weight = 18, Tier = 2 }, { Id = "BigCash", Label = "BIG CASH", Cash = 30, Weight = 14, Tier = 2 }, { Id = "Luck", Label = "SERVER LUCK", Luck = 15, Weight = 12, Tier = 2 }, { Id = "Jackpot", Label = "JACKPOT", Cash = 60, Speed = 60, Weight = 6, Tier = 3 } }, WandMults = { 3, 4, 5, 6, 7, 8, 9, 10 }, WandWeights = { 30, 22, 16, 11, 8, 6, 4, 3 } }
	GameData.Fusion = { Zone = 6, Slots = 3, Time = 8, RevealLead = 2.4, PromptDistance = 16, UseDistance = 40, PanelDistance = 70, NoCatch = 0.8, Title = "Fusion Orb", OrbWidth = 1.25, PlateFit = 6, Mults = { 0.5, 0.75, 1, 1.25, 1.5, 2, 2.5 }, Weights = { 16, 20, 22, 18, 12, 7, 5 }, Orb = { Base = 2.5, PerDecade = 1.1, Min = 3, Max = 24 } }
	GameData.TombStones = { Zone = 11, First = 1, EveryMin = 4, EveryMax = 5, Warn = 1.2, Fall = 0.45, Lead = 0.4, MinAhead = 22, Stay = 3, Crumble = 1.1, Bump = 0.6, EdgeMargin = 4, SafeZ = -30, MaxLive = 2 }
	GameData.TombGuide = { Zone = 11, Name = "Explorer" }
	GameData.Automod = { Enabled = true, Ban = true, Message = "you were banned for suspected cheating", BanAt = 30, Decay = 0.1, Sample = 0.25, Allow = 1.25, AllowFlat = 2, BudgetSeconds = 6, BudgetFlat = 25, SpeedPoints = 2, StepCap = 12, FlyHeight = 14, FlyFall = 8, FlyGrace = 2.5, FlyPoints = 3, RayLength = 60, ChasedWindow = 1.5, SpawnGrace = 6, KnockGrace = 3, ExcuseAllow = 1, ExcuseBurst = 3, ExcusePing = 1.5, KnockFlyCap = 20, LogKeep = 30, SessionLogAt = 10, Durations = { 86400, 604800, -1 }, StealTiers = { { Share = 0.01, Chased = 10, Free = 2 }, { Share = 0.1, Chased = 5, Free = 1 } } }
	GameData.ShopConfig = { Sale = { Off = 0.25, PackTop = 3, Items = { WhiteHole = true, Vip = true } }, Offline = { Share = 0.5, MinSeconds = 120, CapSeconds = 86400, DoubleProduct = 3728476463 }, TierNames = { "Tiny", "Small", "Medium", "Big", "Huge", "Mega" } }
	GameData.WorldEvent = { Interval = 900, Duration = 150, Order = { "Gigantification", "GoldRain", "DiamondRain" }, ChristmasOrder = { "Gigantification", "GoldRain", "Snowstorm", "DiamondRain" }, ConsoleOrder = { "Gigantification", "GoldRain", "DiamondRain", "Snowstorm" }, Definitions = { Gigantification = { Name = "GIGANTIFICATION", Description = "5x SIZE LUCK", SizeLuck = 5 }, GoldRain = { Name = "GOLD RAIN", Description = "GOLD PRIZES: 3x WEIGHT", Chance = 0.15, Mutation = "Gold", Multiplier = 3 }, DiamondRain = { Name = "DIAMOND RAIN", Description = "DIAMOND PRIZES: 10x WEIGHT", Chance = 0.15, Mutation = "Diamond", Multiplier = 10 }, Snowstorm = { Name = "SNOWSTORM", Description = "FROSTED PRIZES: 5x WEIGHT", Chance = 0.15, Mutation = "Frost", Multiplier = 5, Christmas = true } } }
	GameData.Dino = { Zone = 7, ReachZone = 6, Meteor = { FirstAfter = 120, Every = 300, Jitter = 45, MinGap = 45, Warn = 6, Fall = 2.2, RiseDelay = 0.5, Life = 90, MaxLive = 600, Odds = { { Tier = "HEAVY", Chance = 70 }, { Tier = "MASSIVE", Chance = 24 }, { Tier = "GIGANTIC", Chance = 5.5 }, { Tier = "COLOSSAL", Chance = 0.5 } }, Room = 60, EdgeMargin = 12, EndMargin = 50, PadClear = 22, PadFront = 40, DecorClear = 8, FlatDecor = 1.5, FeetClear = 26, ItemClear = 8, GuardClear = 20, Tries = 400, RetryAfter = 10, CraterRadius = 18, RockSize = 7, FallHeight = 320, Slant = 0.7, ViewRange = 1100, ShakeRange = 150, Shake = 1.5, Linger = 2.5, Look = { HEAVY = 1, MASSIVE = 1.15, GIGANTIC = 1.35, COLOSSAL = 1.6 }, LabelPerStud = 8, LabelMax = 500 } }
	GameData.Christmas = {
		Start = 1796860800,
		End = 1798848000,
		Day1 = 1796947200,
		ShopClose = 1799107200,
		Doors = 14,
		Calendar = { Key = "Xmas2026", Rewards = { { Kind = "Moons", Count = 1 }, { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 15 }, { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 10, Min = 200 }, { Kind = "Boost", Boost = "Speed", Minutes = 15 }, { Kind = "Moons", Count = 1 }, { Kind = "Speed", Minutes = 10, Min = 200 }, { Kind = "Core", Tier = 3 }, { Kind = "Cash", Minutes = 15, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 30 }, { Kind = "Core", Tier = 4 }, { Kind = "Moons", Count = 1 }, { Kind = "Moon", Moon = "Rudolph" } } },
		Presents = { Chance = 0.4, PassXP = 25, BoxModel = "PresentBox", Title = "Present" },
		XmasCore = { Enabled = true, Model = "XmasCore", Loose = "XmasCoreLoose", Burst = "XmasCoreBurst", Pass = 2.6, DropAt = 0.47, Fall = 0.5, Snow = 70 },
		SnowEvent = { Key = "Xmas2026", ConvertSeconds = 6, FrostMult = 2, Present = 20, Calendar = 150, Feed = { 2, 3, 3, 4, 5, 5, 6 } },
		ForeverItems = { { Id = "Frostbite", Name = "Frostbite Moon", Price = 3000, Kind = "Moon", Moon = "Frostbite", Text = "+50% ALL" }, { Id = "IcePalace", Name = "Ice Palace Pen", Price = 4000, Kind = "Skin", Text = "+50% SPEED" }, { Id = "FrozenHole", Name = "Frozen Hole", Price = 6000, Kind = "Look", Text = "COSMETIC ONLY" }, { Id = "NorthStar", Name = "North Star Moon", Price = 10000, Kind = "Moon", Moon = "NorthStar", Text = "+100% ALL" } },
		Treats = { { Id = "Cocoa", Name = "Hot Cocoa", Price = 250, Limit = 3, Kind = "Boost", Boost = "Cash", Minutes = 30, Text = "2x CASH 30m" }, { Id = "Cookie", Name = "Gingerbread Cookie", Price = 250, Limit = 3, Kind = "Boost", Boost = "Speed", Minutes = 30, Text = "2x SPEED 30m" }, { Id = "Ornament", Name = "Lucky Ornament", Price = 400, Limit = 2, Kind = "Boost", Boost = "Luck", Minutes = 15, Text = "2x LUCK 15m" }, { Id = "Stocking", Name = "Stocking", Price = 300, Limit = 2, Kind = "Cash", Minutes = 45, Min = 200, Text = "45m OF CASH" }, { Id = "EpicCore", Name = "Epic Star Core", Price = 800, Limit = 2, Kind = "Core", Tier = 3, Text = "EPIC CORE" }, { Id = "LegendCore", Name = "Legendary Star Core", Price = 2000, Limit = 1, Kind = "Core", Tier = 4, Text = "LEGENDARY CORE" }, { Id = "MoonRoll", Name = "Christmas Moon", Price = 1200, Limit = 1, Kind = "Moons", Count = 1, Text = "1 MOON ROLL" }, { Id = "MythicCore", Name = "Mythic Star Core", Price = 5000, Limit = 1, Once = true, Kind = "Core", Tier = 5, Text = "MYTHIC CORE" } },
		FlakePacks = { { Flakes = 500, Product = 3742397960, Robux = 49 }, { Flakes = 1500, Product = 3742398024, Robux = 129, Tag = "POPULAR" }, { Flakes = 5000, Product = 3742398037, Robux = 399 }, { Flakes = 25000, Product = 3742398050, Robux = 1749, Was = 2450, Tag = "BEST VALUE" } },
	}
	GameData.Daily = {
		Days = {
			{ Speed = 0.75, MinSpeed = 150 },
			{ Cash = 2.5, MinCash = 250 },
			{ Cash = 4, MinCash = 750 },
			{ Speed = 5, MinSpeed = 750 },
			{ Cash = 6.5, MinCash = 2000 },
			{ Speed = 7.5, MinSpeed = 1500 },
			{ Cash = 15, MinCash = 5000, Speed = 15, MinSpeed = 4000, Chest = true },
		},
	}
	GameData.Playtime = {
		Resume = 600,
		Gifts = {
			{ At = 120, Cash = 0.5, MinCash = 100 },
			{ At = 300, Speed = 1, MinSpeed = 150 },
			{ At = 600, Boost = "Cash", Seconds = 180 },
			{ At = 900, Core = 1 },
			{ At = 1200, Cash = 1.5, MinCash = 400 },
			{ At = 1800, Boost = "Speed", Seconds = 180 },
			{ At = 2700, Core = 2 },
			{ At = 3600, Hidden = true, Cash = 3, MinCash = 1500, Speed = 3, MinSpeed = 1500 },
		},
	}
	function GameData.Playtime.elapsed(player)
		local start = tonumber(player:GetAttribute("PlayStart"))
		if not start then
			return 0
		end
		return math.max(0, Workspace:GetServerTimeNow() - start)
	end
	function GameData.Playtime.isClaimed(mask, index)
		return bit32.btest(mask, bit32.lshift(1, index - 1))
	end
	function GameData.Playtime.readyCount(player)
		local claimed = tonumber(player:GetAttribute("PlayClaimed")) or 0
		local elapsed = GameData.Playtime.elapsed(player)
		local count = 0
		for index, gift in ipairs(GameData.Playtime.Gifts) do
			if gift.At <= elapsed and not GameData.Playtime.isClaimed(claimed, index) then
				count += 1
			end
		end
		return count
	end
	GameData.Cosmos = {
		Tiers = {
			{ Id = "Common", Name = "Common", Crack = 120, Skip = 3736214330, Robux = 9 },
			{ Id = "Rare", Name = "Rare", Crack = 900, Skip = 3736214433, Robux = 19 },
			{ Id = "Epic", Name = "Epic", Crack = 3600, Skip = 3736214444, Robux = 49 },
			{ Id = "Legendary", Name = "Legendary", Crack = 14400, Skip = 3736214454, Robux = 99 },
			{ Id = "Mythic", Name = "Mythic", Crack = 43200, Skip = 3736214468, Robux = 199 },
		},
		CoreBuy = { { Product = 3742210894, Robux = 19 }, { Product = 3742210954, Robux = 39 }, { Product = 3742210973, Robux = 79 }, { Product = 3742210989, Robux = 149 }, { Product = 3742211002, Robux = 299 } },
		TierPerk = { 0.05, 0.1, 0.15, 0.25, 0.5 },
		PerkOrder = { "Cash", "Speed", "Mass", "Luck" },
		MaxStars = 5,
		StarStep = 0.5,
		Equip = 3,
		DupeMinutes = { 5, 15, 45, 120, 360 },
		MoonReward = { 2, 3, 5, 8, 12 },
		SetReward = { 5, 8, 12, 20, 30 },
		Orbit = { Radius = 2.1, Size = 0.55, MinSize = 2.5, Speed = 0.6, Tilt = 0.25, Lift = 1.3, LiftMin = 6 },
		MoonSlot = { Max = 5, Refund = 2, Product = 3742210864, Robux = 99, Tiers = { { Product = 3742210864, Robux = 99 }, { Product = 3742712297, Robux = 199 }, { Product = 3742712375, Robux = 349 }, { Product = 3742712384, Robux = 549 }, { Product = 3742712395, Robux = 799 } } },
	}
	GameData.Cosmos.Perks = { Cash = { Name = "Cash", Attribute = "MoonCash" }, Speed = { Name = "Speed", Attribute = "MoonSpeed" }, Luck = { Name = "Luck", Attribute = "MoonLuck" }, Mass = { Name = "Mass", Attribute = "MoonMass" } }
	GameData.Cosmos.Moons = {
		{ Id = "Rock", Name = "Rock Moon", Tier = 1, Perk = "Luck", Model = "RockMoon" },
		{ Id = "Cheese", Name = "Cheese Moon", Tier = 1, Perk = "Cash", Model = "CheeseMoon" },
		{ Id = "Snowball", Name = "Snowball Moon", Tier = 1, Perk = "Speed", Model = "SnowballMoon" },
		{ Id = "Cookie", Name = "Cookie Moon", Tier = 1, Perk = "Mass", Model = "CookieMoon" },
		{ Id = "Ice", Name = "Ice Moon", Tier = 2, Perk = "Speed", Model = "IceMoon" },
		{ Id = "Ocean", Name = "Ocean Moon", Tier = 2, Perk = "Cash", Model = "OceanMoon" },
		{ Id = "Candy", Name = "Candy Moon", Tier = 2, Perk = "Luck", Model = "CandyMoon" },
		{ Id = "Jungle", Name = "Jungle Moon", Tier = 2, Perk = "Mass", Model = "JungleMoon" },
		{ Id = "Lava", Name = "Lava Moon", Tier = 3, Perk = "Speed", Model = "LavaMoon" },
		{ Id = "Crystal", Name = "Crystal Moon", Tier = 3, Perk = "Luck", Model = "CrystalMoon" },
		{ Id = "Mech", Name = "Mech Moon", Tier = 3, Perk = "Cash", Model = "MechMoon" },
		{ Id = "Ghost", Name = "Ghost Moon", Tier = 3, Perk = "Mass", Model = "GhostMoon" },
		{ Id = "Scarab", Name = "Scarab Moon", Tier = 3, Perk = "Luck", Model = "ScarabMoon", Tomb = true },
		{ Id = "AmberMoon", Name = "Amber Moon", Tier = 3, Perk = "Cash", Model = "AmberMoon", Dino = true },
		{ Id = "RingedGas", Name = "Ringed Gas Moon", Tier = 4, Perk = "Speed", Model = "RingedGasMoon" },
		{ Id = "Aurora", Name = "Aurora Moon", Tier = 4, Perk = "Mass", Model = "AuroraMoon" },
		{ Id = "Golden", Name = "Golden Moon", Tier = 4, Perk = "Cash", Model = "GoldenMoon" },
		{ Id = "Fairy", Name = "Fairy Moon", Tier = 4, Perk = "Luck", Model = "FairyMoon" },
		{ Id = "Pyramid", Name = "Pyramid Moon", Tier = 4, Perk = "Mass", Model = "PyramidMoon", Tomb = true },
		{ Id = "Ankh", Name = "Ankh Moon", Tier = 4, Perk = "Speed", Model = "AnkhMoon", Tomb = true },
		{ Id = "DinoEggMoon", Name = "Dino Egg Moon", Tier = 4, Perk = "Speed", Model = "DinoEggMoon", Dino = true, Face = true },
		{ Id = "Galaxy", Name = "Galaxy Moon", Tier = 5, Perk = "Speed", Model = "GalaxyMoon" },
		{ Id = "Eclipse", Name = "Eclipse Moon", Tier = 5, Perk = "Luck", Model = "EclipseMoon" },
		{ Id = "BlackHole", Name = "Binary Star Moon", Tier = 5, Perk = "Cash", Model = "BinaryStarMoon" },
		{ Id = "Prism", Name = "Prism Moon", Tier = 5, Perk = "Mass", Model = "PrismMoon" },
		{ Id = "Pharaoh", Name = "Pharaoh Moon", Tier = 5, Perk = "Cash", Model = "PharaohMoon", Tomb = true },
		{ Id = "EyeOfRa", Name = "Eye of Ra Moon", Tier = 5, Perk = "Luck", Model = "EyeOfRaMoon", Tomb = true },
		{ Id = "TRexMoon", Name = "T-Rex Moon", Tier = 5, Perk = "Mass", Model = "TRexMoon", Dino = true, Face = true },
	}
	GameData.Cosmos.ShopMoons = {
		{ Id = "Sandstone", Name = "Sandstone Moon", Tier = 1, Perk = "All", Model = "SandstoneMoon" },
		{ Id = "Canopic", Name = "Canopic Moon", Tier = 1, Perk = "All", Model = "CanopicMoon" },
		{ Id = "Lapis", Name = "Lapis Moon", Tier = 2, Perk = "All", Model = "LapisMoon" },
		{ Id = "WingedSun", Name = "Winged Sun Moon", Tier = 2, Perk = "All", Model = "WingedSunMoon" },
		{ Id = "Cobra", Name = "Cobra Moon", Tier = 3, Perk = "All", Model = "CobraMoon" },
		{ Id = "Sarcophagus", Name = "Cursed Sarcophagus Moon", Tier = 4, Perk = "All", Model = "SarcophagusMoon" },
		{ Id = "Anubis", Name = "Anubis Moon", Tier = 5, Perk = "All", Model = "AnubisMoon" },
		{ Id = "RedDwarf", Name = "Red Dwarf Moon", Tier = 1, Perk = "All", Model = "RedDwarfMoon" },
		{ Id = "WhiteDwarf", Name = "White Dwarf Moon", Tier = 1, Perk = "All", Model = "WhiteDwarfMoon" },
		{ Id = "NeutronStar", Name = "Neutron Star Moon", Tier = 2, Perk = "All", Model = "NeutronStarMoon" },
		{ Id = "Magnetar", Name = "Magnetar Moon", Tier = 2, Perk = "All", Model = "MagnetarMoon" },
		{ Id = "Nebula", Name = "Nebula Moon", Tier = 3, Perk = "All", Model = "NebulaMoon" },
		{ Id = "Supernova", Name = "Supernova Moon", Tier = 4, Perk = "All", Model = "SupernovaMoon" },
		{ Id = "VoidEye", Name = "Void Eye Moon", Tier = 5, Perk = "All", Model = "VoidEyeMoon" },
	}
	GameData.Cosmos.PassMoons = {
		{ Id = "Mummy", Name = "Mummy Moon", Tier = 5, Perk = "All", Value = 0.5, Model = "MummyMoon", PassMoon = true, Face = true },
		{ Id = "Snowman", Name = "Snowman Moon", Tier = 5, Perk = "All", Value = 0.75, Model = "SnowmanMoon", PassMoon = true, Face = true },
		{ Id = "Rudolph", Name = "Rudolph Moon", Tier = 5, Perk = "All", Value = 0.5, Model = "RudolphMoon", PassMoon = true, Face = true, Tag = "CALENDAR EXCLUSIVE" },
		{ Id = "Frostbite", Name = "Frostbite Moon", Tier = 4, Perk = "All", Value = 0.5, Model = "FrostbiteMoon", PassMoon = true, Tag = "SNOW SHOP EXCLUSIVE" },
		{ Id = "NorthStar", Name = "North Star Moon", Tier = 5, Perk = "All", Value = 1, Model = "NorthStarMoon", PassMoon = true, Face = true, Tag = "SNOW SHOP EXCLUSIVE" },
	}
	GameData.Cosmos.VipMoon = { Id = "Vip", Name = "VIP Moon", Perk = "Mass", Value = 1, Model = "VipMoon", Vip = true }
	GameData.Cosmos.LimitedMoon = { Id = "EventHorizon", Name = "Black Hole Moon", Tier = 5, Perk = "All", Value = 10, Model = "EventHorizonMoon", Limited = "BlackHoleMoon" }
	GameData.Cosmos.MoonShop = { Title = "CHRISTMAS", Name = "Christmas", Tag = "New!", Line = "Shop exclusive!", Featured = "Santa", TierMult = { 2, 2.5, 3, 5, 10 }, Buys = { { Count = 1, Product = 3742210774, Robux = 49 }, { Count = 3, Product = 3742210847, Robux = 129 }, { Count = 10, Product = 3742210852, Robux = 399 }, { Count = 50, Product = 3742210858, Robux = 1749, Was = 2450 } }, OldBuys = { { Count = 1, Product = 3736665626 }, { Count = 3, Product = 3736665635 }, { Count = 10, Product = 3736665645 }, { Count = 50, Product = 3736665656 }, { Count = 1, Product = 3739283319 }, { Count = 3, Product = 3739283335 }, { Count = 10, Product = 3739283352 }, { Count = 50, Product = 3739283367 } } }
	GameData.Cosmos.Mystery = { Every = 180, FirstAfter = 90, PrivateUpTo = 3, MassMult = 1.5, BoxModel = "DarkMatterBox", BoxSize = 5, Margin = 18, FarShare = 0.5, Title = "??? Box", OddsTol = 0.1, Hype = { Chance = 0.4, Min = 5, Max = 25000 }, CoreOdds = { { 70, 23, 5, 1.9, 0.1 }, { 60, 26, 10.25, 3.5, 0.25 }, { 50, 30, 14.2, 5.5, 0.3 }, { 40, 33, 18, 8.5, 0.5 }, { 30, 34, 24, 11.25, 0.75 }, { 22, 34, 28, 15, 1 }, { 18, 32, 31, 17.5, 1.5 }, { 15, 30, 33, 20, 2 }, { 10, 20, 40, 27, 3 }, { 1, 4, 20, 50, 25 }, { 1, 4, 20, 50, 25 } }, Reveal = { Fly = 1.2, Crack = 1.5, Tick = 5.4, Hold = 0.8, BoxScale = 0.6, Push = 0.72, Show = 3.6, CorePop = 0.5, Swallow = 0.9, Core = 1.2, Silhouettes = 6, ColorThresholds = { { 1, "FFFFFF" }, { 30, "6EFF5A" }, { 300, "5AB4FF" }, { 5000, "D26EFF" }, { 50000, "FFD232" } } } }
	function GameData.Cosmos.decodeCores(encoded)
		local decoded = {}
		for tier, ready in string.gmatch(encoded or "", "(%d+):(%d+)") do
			table.insert(decoded, { Tier = tonumber(tier) or 0, Ready = tonumber(ready) or 0 })
		end
		return decoded
	end
	GameData.Cosmos.ItemRarity = { { Name = "Common", Chance = 50, Mass = 1 }, { Name = "Uncommon", Chance = 28, Mass = 1.5 }, { Name = "Rare", Chance = 14, Mass = 2.5 }, { Name = "Epic", Chance = 6.5, Mass = 4 }, { Name = "Legendary", Chance = 1.5, Mass = 8 } }
	GameData.Cosmos.Weights = { { Chance = 85, Min = 0.7, Max = 1.4 }, { Name = "HEAVY", Chance = 11, Min = 2, Max = 5 }, { Name = "MASSIVE", Chance = 3.3, Min = 10, Max = 25 }, { Name = "GIGANTIC", Chance = 0.6, Min = 50, Max = 120 }, { Name = "COLOSSAL", Chance = 0.1, Min = 300, Max = 500 } }
	GameData.Cosmos.Mutations = { { Id = "None", Chance = 88, Mass = 1 }, { Id = "Gold", Name = "GOLD", Chance = 8, Mass = 3 }, { Id = "Diamond", Name = "DIAMOND", Chance = 3, Mass = 10 }, { Id = "Void", Name = "VOID", Chance = 1, Mass = 20 } }
	GameData.Cosmos.PrizeSets = { "GoldenDogTrophy,HotAirBalloon,IceCreamTruck,MerryGoRound,KingCorgi", "CrystalIceCrown,Igloo,GiantSnowman,Yeti,AuroraIceCastle", "MermaidTrident,PearlClam,Lighthouse,Kraken,AtlantisDome", "RainbowLollipop,ChocolateFountain,CottonCandyCart,GummyBearKing,CandyVolcano", "FireCrystalGeode,FlamingSword,LavaGolem,Phoenix,FireDragon", "RobotDog,Jetpack,Hoverboard,BrainJar,TimeMachine", "CavePainting,Pterodactyl,SabertoothTiger,Stegosaurus,TRex", "UFO,CometShard,Satellite,AlienPet,NeutronStar", "HauntedMirror,CrystalBall,JackInTheBox,ReapersScythe,PumpkinCarriage", "MagicWand,EnchantedRose,FairySwing,MusicBox,MoonlightPegasus", "CrookAndFlail,EyeOfHorusIdol,RoyalBarge,Mummy,GoldenSphinx" }
	GameData.Pass = {
		Name = "Weekly Pass",
		TierXP = 240,
		TierCosts = { 40, 60, 90, 120, 160, 200, 240, 270, 275, 275, 275, 275, 275, 280, 280, 280, 285, 285, 290 },
		Premium = { Product = 3738559488, Robux = 199 },
		SkipTier = { Product = 3738559499, Robux = 25, Tiers = 1 },
		SkipTen = { Product = 3738559513, Robux = 179, Tiers = 10 },
		StealXP = 5,
		StealCap = 100,
		PremiumQuestXP = 2,
		Daily = { Count = 3, XP = 100, Always = "Play" },
		Weekly = { Count = 5, XP = 400, Always = "Play" },
		Season = { Key = "Tomb", Name = "Tomb Pass", Free = "Sands", Premium = "Pharaoh", Moon = "Mummy", Days = 7, PremiumProduct = { Product = 3738559488, Robux = 199 } },
		Track = {
			{ { Kind = "Cash", Minutes = 1, Min = 200 }, { Kind = "Moon", Moon = "Mummy" } },
			{ { Kind = "Speed", Minutes = 1, Min = 200 }, { Kind = "Cash", Minutes = 4, Min = 200 } },
			{ { Kind = "Boost", Boost = "Cash", Minutes = 3 }, { Kind = "Core", Tier = 2 } },
			{ { Kind = "Cash", Minutes = 2, Min = 200 }, { Kind = "Speed", Minutes = 4, Min = 200 } },
			{ { Kind = "Core", Tier = 1 }, { Kind = "Boost", Boost = "Speed", Minutes = 8 } },
			{ { Kind = "Speed", Minutes = 2, Min = 200 }, { Kind = "Cash", Minutes = 6, Min = 200 } },
			{ { Kind = "Boost", Boost = "Speed", Minutes = 3 }, { Kind = "Moons", Count = 1 } },
			{ { Kind = "Cash", Minutes = 3, Min = 200 }, { Kind = "Speed", Minutes = 6, Min = 200 } },
			{ { Kind = "Speed", Minutes = 3, Min = 200 }, { Kind = "Core", Tier = 3 } },
			{ { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 8, Min = 200 } },
			{ { Kind = "Cash", Minutes = 3, Min = 200 }, { Kind = "Boost", Boost = "Cash", Minutes = 15 } },
			{ { Kind = "Speed", Minutes = 4, Min = 200 }, { Kind = "Speed", Minutes = 8, Min = 200 } },
			{ { Kind = "Boost", Boost = "Cash", Minutes = 5 }, { Kind = "Core", Tier = 3 } },
			{ { Kind = "Cash", Minutes = 4, Min = 200 }, { Kind = "Moons", Count = 1 } },
			{ { Kind = "Moons", Count = 1 }, { Kind = "Speed", Minutes = 12, Min = 200 } },
			{ { Kind = "Speed", Minutes = 4, Min = 200 }, { Kind = "Cash", Minutes = 10, Min = 200 } },
			{ { Kind = "Cash", Minutes = 4, Min = 200 }, { Kind = "Core", Tier = 3 } },
			{ { Kind = "Boost", Boost = "Speed", Minutes = 5 }, { Kind = "Boost", Boost = "Speed", Minutes = 20 } },
			{ { Kind = "Core", Tier = 2 }, { Kind = "Cash", Minutes = 12, Min = 200 } },
			{ { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Core", Tier = 4 } },
			{ { Kind = "Cash", Minutes = 5, Min = 200 }, { Kind = "Moons", Count = 1 } },
			{ { Kind = "Boost", Boost = "Cash", Minutes = 8 }, { Kind = "Speed", Minutes = 12, Min = 200 } },
			{ { Kind = "Speed", Minutes = 5, Min = 200 }, { Kind = "Core", Tier = 4 } },
			{ { Kind = "Cash", Minutes = 5, Min = 200 }, { Kind = "Cash", Minutes = 15, Min = 200 } },
			{ { Kind = "Core", Tier = 3 }, { Kind = "Boost", Boost = "Cash", Minutes = 20 } },
			{ { Kind = "Speed", Minutes = 6, Min = 200 }, { Kind = "Speed", Minutes = 15, Min = 200 } },
			{ { Kind = "Boost", Boost = "Speed", Minutes = 6 }, { Kind = "Moons", Count = 1 } },
			{ { Kind = "Cash", Minutes = 6, Min = 200 }, { Kind = "Core", Tier = 4 } },
			{ { Kind = "Speed", Minutes = 6, Min = 200 }, { Kind = "Core", Tier = 5 } },
			{ { Kind = "Skin", Skin = "Sands" }, { Kind = "Skin", Skin = "Pharaoh" } },
		},
	}
	function GameData.Pass.cost(tier)
		return GameData.Pass.TierCosts[tier] or GameData.Pass.TierXP
	end
	function GameData.Pass.xpFor(tier)
		local total = 0
		for index = 1, (tier or 1) - 1 do
			total += GameData.Pass.cost(index)
		end
		return total
	end
	function GameData.Pass.tierOf(xp)
		local tier = 1
		local total = 0
		while tier < #GameData.Pass.Track do
			total += GameData.Pass.cost(tier)
			if xp < total then
				break
			end
			tier += 1
		end
		return tier
	end
	function GameData.Pass.parseSet(text)
		local set = {}
		if type(text) == "string" then
			for value in string.gmatch(text, "%d+") do
				set[tonumber(value)] = true
			end
		end
		return set
	end
	function GameData.Pass.setText(set)
		local list = {}
		for tier, owned in pairs(set) do
			if owned and tonumber(tier) then
				table.insert(list, tonumber(tier))
			end
		end
		table.sort(list)
		return table.concat(list, ",")
	end
	GameData.Pass.QuestPool = {
		Daily = {
			{ Id = "Steal", Kind = "Steal", Group = "Haul", Best = true, Choices = { 10, 15, 20 } },
			{ Id = "Escape", Kind = "Escape", Group = "Haul", Best = true, Choices = { 10, 15, 20 } },
			{ Id = "Feed", Kind = "Feed", Group = "Haul", Targets = { [1] = 10, [4] = 15, [8] = 20, [10] = 25 } },
			{ Id = "Enchant", Kind = "Enchant", MinZone = 10, Targets = { [10] = 2, [11] = 3 } },
			{ Id = "Box", Kind = "Box", Targets = { [1] = 1, [4] = 2, [8] = 2, [10] = 3 } },
			{ Id = "Core", Kind = "Core", Targets = { [1] = 1, [8] = 2 } },
			{ Id = "Train", Kind = "Train", Choices = { 600, 900 } },
			{ Id = "Play", Kind = "Play", Group = "Play", Choices = { 1200, 1500, 1800 } },
		},
		Weekly = {
			{ Id = "Steal", Kind = "Steal", Group = "Haul", Best = true, Target = 100 },
			{ Id = "Escape", Kind = "Escape", Group = "Haul", Best = true, Target = 100 },
			{ Id = "Feed", Kind = "Feed", Group = "Haul", Target = 100 },
			{ Id = "Box", Kind = "Box", Target = 10 },
			{ Id = "Core", Kind = "Core", Target = 5 },
			{ Id = "Train", Kind = "Train", Target = 3600 },
			{ Id = "Dailies", Kind = "Daily", Target = 10 },
			{ Id = "Play", Kind = "Play", Group = "Play", Target = 10800 },
		},
	}
	GameData.Attributes = {
		Mass = "Total hole mass (hole level driver)",
		Speed = "Speed stat used for zone gating",
		Cash = "Cash currency",
		Supernovas = "Supernova count (reset prestige)",
		MillLevel = "Treadmill level (1 to 15)",
		DailyStreak = "Daily rewards streak index",
		DailyReady = "True when the next daily reward is claimable",
		PlayStart = "Server time when the playtime session started",
		PlayClaimed = "Bit mask of claimed playtime gifts",
		PassSeason = "Active pass season number",
		PassXP = "Pass experience points",
		PassFree = "Comma separated claimed free pass tiers",
		PassPaid = "Comma separated claimed paid pass tiers",
		PassPremium = "True when the paid pass track is owned",
		SpeedBoostTier = "Permanent 2x speed product tier",
		PlaySpeedTier = "Free 2x speed tier granted by playtime gift 8",
		Trail = "Equipped trail id",
		SkinSpeed = "Pass skin speed bonus",
		Vip = "True when the VIP gamepass is owned",
		DoubleMoney = "True when the 2x Money gamepass is owned",
		WhiteHole = "True when the White Hole gamepass is owned",
		InGroup = "True when the player joined the group",
		Friends = "Friend count for the friend bonus",
		MoonCash = "Moon cash perk bonus",
		MoonSpeed = "Moon speed perk bonus",
		MoonMass = "Moon mass perk bonus",
		MoonLuck = "Moon luck perk bonus",
		MoonSlots = "Extra moon slots purchased",
		MoonEquip = "Equipped moon ids",
		Cores = "Encoded star core inventory (tier:ready pairs)",
		FrozenHole = "True when the Frozen Hole look is equipped",
		MoonRollHold = "Blocks moon roll inputs temporarily",
		OfflineCash = "Unclaimed offline earnings",
		OfflineSeconds = "Offline seconds counted",
		TutorialStep = "Tutorial progress step",
		Training = "True while running on the treadmill",
		DataLoaded = "True once player data is replicated",
		LifeCash = "Lifetime cash earned",
		LifePeakMass = "Lifetime peak mass",
		LifeFurthestZone = "Lifetime furthest zone index",
		LifeTotalMass = "Lifetime total mass eaten",
		LifeStolen = "Lifetime prizes stolen",
		LifePlaySeconds = "Lifetime seconds played",
		LifeCaught = "Lifetime times caught by a guardian",
		LifeBoxes = "Lifetime mystery boxes opened",
		LifeBiggestFeed = "Lifetime biggest feed mass",
		LifeBestBox = "Lifetime best box rarity",
		Fed = "Prizes fed to the hole this session",
		SettingsMusic = "Music setting state",
		SettingsSound = "Sound setting state",
		SettingsMyHole = "Show my black hole setting",
		SettingsOtherHoles = "Show other black holes setting",
		SettingsShopSeen = "Shop intro seen flag",
		SettingsPassSeen = "Pass intro seen flag",
		ChasedBy = "Guardian currently chasing the player",
		Carrying = "Prize currently carried",
	}
	GameData.SettingsKeys = { Music = "SettingsMusic", Sound = "SettingsSound", MyHole = "SettingsMyHole", OtherHoles = "SettingsOtherHoles" }
	GameData.PriorityChain = { "Claims", "Spend", "Supernova" }
	GameData.Visuals = {
		GuardianClipData = { Animations = 4, Rows = "Joint transform frames", Embedded = false },
		GuardianClipDataSleep = { Animations = 1, Rows = "Joint transform frames", Embedded = false },
		GuardianClipDataFairy = { Animations = 1, Rows = "Joint transform frames", Embedded = false },
		PrizeAnimData = { Rows = "Prize animation timelines", Embedded = false },
		PrizeAnimPose = { Rows = "Prize pose transforms", Embedded = false },
		DecorAnimData = { Rows = "Decor animation timelines", Embedded = false },
		TreadmillAnimData = { Rows = "Treadmill animation timelines", Embedded = false },
		BatSwingData = { Fps = 30, Frames = 30, Strike = 0.33, Joints = "RightShoulder quaternion frames", Embedded = false },
		Sounds = { Rows = "Sound id catalog", Embedded = false },
		FlyIcons = { Rows = "Reward fly icon catalog", Embedded = false },
		Theme = { Rows = "HUD theme, fonts, art ids", Embedded = false },
		HudModules = { Rows = "MobileUI, NpcMarker, Pad, ViewTurn", Embedded = false },
	}
	RemoteSchema.HotbarArrange = { path = "HotbarArrange", kind = "RemoteEvent", params = { { name = "hotbarTools", type = "table", values = "array of Tool instances in slot order" }, { name = "overflowTools", type = "table", values = "array of Tool instances, slots 1000 and above" } }, minInterval = 0.1, status = "partially verified", automate = false }
	RemoteSchema.ShopUpgrade = { path = "TreadmillRemotes.ShopUpgrade", kind = "RemoteEvent", params = {}, minInterval = 0.6, status = "verified", automate = true }
	RemoteSchema.Ride = { path = "BlackHole.Remotes.Ride", kind = "RemoteEvent", params = { { name = "state", type = "boolean|string", values = "true board, false stop, Boost speed boost while riding" } }, minInterval = 0.1, status = "verified", automate = true }
	RemoteSchema.AnalyticsEvent = { path = "AnalyticsEvent", kind = "RemoteEvent", params = { { name = "category", type = "string", values = "Window" }, { name = "name", type = "string", values = "window name, for example TrailsGui" } }, minInterval = 0.1, status = "verified", automate = false }
	RemoteSchema.SetSetting = { path = "UIRemotes.SetSetting", kind = "RemoteEvent", params = { { name = "key", type = "string", values = "Music, Sound, MyHole, OtherHoles, Slow, ShopSeen, PassSeen, LikeSeen, RsvpAsked" }, { name = "value", type = "boolean", values = "true or false" } }, minInterval = 0.1, status = "verified", automate = true }
	RemoteSchema.Pass = { path = "BlackHole.Remotes.Pass", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Claim, ClaimAll, Equip" }, { name = "trackOrSkin", type = "string", values = "Free or Paid for Claim, skin id or empty string for Equip" }, { name = "tier", type = "number", values = "1 to 30, only for Claim" } }, minInterval = 0.5, status = "verified", automate = true }
	RemoteSchema.Daily = { path = "BlackHole.Remotes.Daily", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Claim" } }, minInterval = 1, status = "verified", automate = true }
	RemoteSchema.Playtime = { path = "BlackHole.Remotes.Playtime", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Claim, ClaimAll" }, { name = "index", type = "number", values = "1 to 8, only for Claim" } }, minInterval = 1, status = "verified", automate = true }
	RemoteSchema.Calendar = { path = "BlackHole.Remotes.Calendar", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Open" }, { name = "door", type = "number", values = "1 to 14 advent door number" } }, minInterval = 1, status = "found in files, not in spy log", automate = true }
	RemoteSchema.Offline = { path = "BlackHole.Remotes.Offline", kind = "RemoteEvent", params = {}, minInterval = 2, status = "found in files, not in spy log", automate = true }
	RemoteSchema.Cores = { path = "BlackHole.Remotes.Cores", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Equip, EquipBest, Open, Skip, SkipAll, MoonSlot, Start" }, { name = "arg", type = "string|number|boolean", values = "moon id for Equip, core tier number for Open, tier for Start plus boolean, no arg for EquipBest, SkipAll, MoonSlot" } }, minInterval = 0.5, status = "found in files, not in spy log", automate = true }
	RemoteSchema.Supernova = { path = "BlackHole.Remotes.Supernova", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Go" } }, minInterval = 3, status = "found in files, not in spy log", automate = true }
	RemoteSchema.SaveSettings = { path = "BlackHole.Remotes.SaveSettings", kind = "RemoteEvent", params = { { name = "settings", type = "table", values = "map of setting key to boolean, keys MyHole and OtherHoles" } }, minInterval = 0.6, status = "found in files, not in spy log", automate = false }
	RemoteSchema.BugReset = { path = "BlackHole.Remotes.BugReset", kind = "RemoteEvent", params = { { name = "action", type = "string", values = "reset" } }, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.FreeBuy = { path = "BlackHole.Remotes.FreeBuy", kind = "RemoteEvent", params = { { name = "kind", type = "string", values = "Product or Pass" }, { name = "id", type = "number", values = "developer product or gamepass id" } }, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.GroupCheck = { path = "BlackHole.Remotes.GroupCheck", kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.DropHouse = { path = "ChaseRemotes.DropHouse", kind = "RemoteEvent", params = {}, minInterval = 0.3, status = "found in files, not in spy log", automate = false }
	RemoteSchema.AfkHop = { path = "AfkRemotes.Hop", kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.Snow = { path = "BlackHole.Remotes.Snow", kind = "RemoteFunction", params = { { name = "action", type = "string", values = "Hole, Buy" }, { name = "arg", type = "boolean|string", values = "frozen boolean for Hole, snow shop item id for Buy" } }, minInterval = 0.5, status = "partially verified", automate = false }
	RemoteSchema.Gift = { path = "GiftRemotes.SetGift", kind = "RemoteFunction", params = { { name = "target", type = "Instance|number", values = "player instance or user id" }, { name = "amount", type = "number", values = "gift amount, 0 in the observed cancel call" } }, minInterval = 1, status = "partially verified", automate = false }
	RemoteSchema.Fusion = { path = "BlackHole.Remotes.Fusion", kind = "RemoteFunction", params = {}, minInterval = 1, status = "unverified", automate = false }
	RemoteSchema.TombGuide = { path = "BlackHole.Remotes.TombGuide", kind = "RemoteEvent", params = {}, minInterval = 1, status = "unverified", automate = false }
	RemoteSchema.FairyGuide = { path = "BlackHole.Remotes.FairyGuide", kind = "RemoteEvent", params = {}, minInterval = 1, status = "unverified", automate = false }
	RemoteSchema.ClaimSize = { path = "BlackHole.Remotes.ClaimSize", kind = "RemoteFunction", params = {}, minInterval = 1, status = "unverified", automate = false }
	RemoteSchema.Legacy = { path = "BlackHole.Remotes.Legacy", kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.TombStone = { path = "BlackHole.Remotes.TombStone", kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.OpenShop = { path = "UIRemotes.OpenShop", kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.OpenRobux = { path = "BlackHole.Remotes.OpenRobux", kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.UpgradeResult = { path = "TreadmillRemotes.UpgradeResult", kind = "RemoteEvent", params = { { name = "mill", type = "Instance", values = "player mill model" }, { name = "success", type = "boolean", values = "true when the upgrade was applied" } }, minInterval = 0.1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.ChaseAnnounce = { path = "ChaseRemotes.Announce", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "found in files, not in spy log", automate = false }
	RemoteSchema.ChaseNotice = { path = "ChaseRemotes.Notice", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "found in files, not in spy log", automate = false }

	local function resolveWait(root, timeout, ...)
		local pieces = { ... }
		if #pieces == 0 then
			return root
		end
		local parent = resolve(root, table.unpack(pieces, 1, #pieces - 1))
		if typeof(parent) ~= "Instance" then
			return nil
		end
		return parent:WaitForChild(pieces[#pieces], timeout)
	end

	remotes.HotbarArrange = resolveWait(ReplicatedStorage, 10, "HotbarArrange")
	remotes.ShopUpgrade = resolveWait(ReplicatedStorage, 10, "TreadmillRemotes", "ShopUpgrade")
	remotes.UpgradeResult = resolveWait(ReplicatedStorage, 10, "TreadmillRemotes", "UpgradeResult")
	remotes.Ride = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Ride")
	remotes.AnalyticsEvent = resolveWait(ReplicatedStorage, 10, "AnalyticsEvent")
	remotes.SetSetting = resolveWait(ReplicatedStorage, 10, "UIRemotes", "SetSetting")
	remotes.OpenShop = resolveWait(ReplicatedStorage, 10, "UIRemotes", "OpenShop")
	remotes.Pass = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Pass")
	remotes.Daily = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Daily")
	remotes.Playtime = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Playtime")
	remotes.Calendar = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Calendar")
	remotes.Offline = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Offline")
	remotes.Cores = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Cores")
	remotes.Supernova = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Supernova")
	remotes.SaveSettings = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "SaveSettings")
	remotes.Snow = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Snow")
	remotes.Fusion = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "Fusion")
	remotes.TombGuide = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "TombGuide")
	remotes.FairyGuide = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "FairyGuide")
	remotes.TombStone = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "TombStone")
	remotes.GroupCheck = resolveWait(ReplicatedStorage, 10, "BlackHole", "Remotes", "GroupCheck")
	remotes.DropHouse = resolveWait(ReplicatedStorage, 10, "ChaseRemotes", "DropHouse")
	remotes.AfkHop = resolveWait(ReplicatedStorage, 10, "AfkRemotes", "Hop")

	local movementState = { method = "Teleport", clickDest = false, showMarker = true, usePathfinding = false, tweenSpeed = 24, arrivalDistance = 3, moveTimeout = 15, destination = nil }
	local markerPart = nil
	local scheduler = { queue = {}, current = nil, origin = nil }
	local characterController = { registrations = {}, originals = nil }

	local function ensureMarker()
		if markerPart and markerPart.Parent then
			return markerPart
		end
		markerPart = Instance.new("Part")
		markerPart.Name = "BHDestinationMarker"
		markerPart.Shape = Enum.PartType.Ball
		markerPart.Material = Enum.Material.Neon
		markerPart.Size = Vector3.new(1.4, 1.4, 1.4)
		markerPart.Anchored = true
		markerPart.CanCollide = false
		markerPart.CanQuery = false
		markerPart.CanTouch = false
		markerPart.Transparency = 0.25
		markerPart.Color = Color3.fromRGB(120, 220, 255)
		markerPart.Parent = Workspace
		return markerPart
	end

	local function setMarker(position)
		if not movementState.showMarker then
			return
		end
		local marker = ensureMarker()
		if position then
			marker.CFrame = CFrame.new(position + Vector3.new(0, 1.5, 0))
			marker.Transparency = 0.25
		else
			marker.Transparency = 1
		end
	end

	local function hideMarker()
		if markerPart and markerPart.Parent then
			markerPart.Transparency = 1
		end
	end

	local function engineTeleport(cframe)
		local character, _, rootPart = getCharacter()
		if not character or not rootPart then
			return false
		end
		rootPart.CFrame = cframe
		return true
	end

	local function isAlive()
		local character, humanoid = getCharacter()
		return character ~= nil and humanoid ~= nil and humanoid.Health > 0
	end

	local function engineStop()
		local _, humanoid, rootPart = getCharacter()
		if not humanoid or not rootPart then
			return false
		end
		humanoid:MoveTo(rootPart.Position)
		return true
	end

	local function moveTo(position, options)
		options = options or {}
		local character, humanoid, rootPart = getCharacter()
		if not character or not humanoid or not rootPart then
			return false
		end
		local lift = (humanoid.HipHeight or 2) + rootPart.Size.Y * 0.5
		local target = Vector3.new(position.X, position.Y + lift, position.Z)
		local method = options.method or movementState.method
		local arrival = options.arrival or movementState.arrivalDistance
		local timeout = options.timeout or movementState.moveTimeout
		local deadline = os.clock() + timeout
		local cancelCheck = options.cancelCheck
		local function shouldStop()
			if cancelCheck and cancelCheck() then
				return true
			end
			if os.clock() > deadline then
				return true
			end
			if not isAlive() then
				return true
			end
			return false
		end
		if method == "Teleport" then
			if not engineTeleport(CFrame.new(target)) then
				return false
			end
			hideMarker()
			return true
		end
		if method == "Tween" then
			local distance = (rootPart.Position - target).Magnitude
			local duration = math.max(distance / math.max(movementState.tweenSpeed, 1), 0.1)
			local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(target) })
			tween:Play()
			while tween.IsPlaying do
				if shouldStop() then
					tween:Cancel()
					break
				end
				if (rootPart.Position - target).Magnitude <= arrival then
					tween:Cancel()
					hideMarker()
					return true
				end
				task.wait(0.05)
			end
			local reached = (rootPart.Position - target).Magnitude <= arrival + 1
			if reached then
				hideMarker()
			end
			return reached
		end
		local reissue = 0
		while not shouldStop() do
			local _, humanoidNow, rootNow = getCharacter()
			if not humanoidNow or not rootNow then
				return false
			end
			if (rootNow.Position - target).Magnitude <= arrival then
				humanoidNow:MoveTo(rootNow.Position)
				hideMarker()
				return true
			end
			if movementState.usePathfinding then
				local okPath, path = pcall(function()
					local pathObject = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 8 })
					pathObject:ComputeAsync(rootNow.Position, target)
					return pathObject
				end)
				if okPath and path and path.Status == Enum.PathStatus.Success then
					local waypoints = path:GetWaypoints()
					for _, waypoint in ipairs(waypoints) do
						if shouldStop() then
							break
						end
						humanoidNow:MoveTo(waypoint.Position)
						reissue = os.clock()
						local waited = 0
						while waited < 1.5 and not shouldStop() do
							task.wait(0.1)
							waited += 0.1
							local _, humanoidTick, rootTick = getCharacter()
							if humanoidTick and rootTick and (rootTick.Position - waypoint.Position).Magnitude <= arrival then
								break
							end
						end
					end
				else
					humanoidNow:MoveTo(target)
					task.wait(1.5)
				end
			else
				if os.clock() - reissue >= 1.5 or reissue == 0 then
					humanoidNow:MoveTo(target)
					reissue = os.clock()
				end
				task.wait(0.15)
			end
		end
		local _, humanoidEnd, rootEnd = getCharacter()
		if humanoidEnd then
			humanoidEnd:MoveTo(rootEnd.Position)
		end
		local okTween = moveTo(position, { method = "Tween", arrival = arrival, timeout = timeout, cancelCheck = cancelCheck })
		return okTween
	end

	local function submitJob(job)
		local key = job.owner .. "|" .. tostring(job.targetKey)
		for index = #scheduler.queue, 1, -1 do
			local queued = scheduler.queue[index]
			if queued.owner .. "|" .. tostring(queued.targetKey) == key then
				table.remove(scheduler.queue, index)
			end
		end
		if job.priority >= 900 and scheduler.current and scheduler.current.owner ~= "ManualClick" and scheduler.current.owner ~= "Finish" and not scheduler.current.done then
			local current = scheduler.current
			current.cancelled = true
			if not current.requeued then
				current.requeued = true
				table.insert(scheduler.queue, { owner = current.owner, targetKey = current.targetKey, priority = current.priority, timeout = current.timeout, run = current.run, requeued = true })
			end
		end
		table.insert(scheduler.queue, job)
		table.sort(scheduler.queue, function(a, b)
			return a.priority > b.priority
		end)
	end

	local function cancelOwnerJobs(owner)
		for index = #scheduler.queue, 1, -1 do
			if scheduler.queue[index].owner == owner then
				table.remove(scheduler.queue, index)
			end
		end
		if scheduler.current and scheduler.current.owner == owner and not scheduler.current.done then
			scheduler.current.cancelled = true
		end
	end

	local function clearQueue()
		for index = #scheduler.queue, 1, -1 do
			table.remove(scheduler.queue, index)
		end
		if scheduler.current and not scheduler.current.done then
			scheduler.current.cancelled = true
		end
	end

	setLoop("MovementScheduler", function()
		return true
	end, function()
		return 0.1
	end, function()
		local current = scheduler.current
		if current then
			if current.cancelled then
				return
			end
			if os.clock() - (current.started or os.clock()) > (current.timeout or 30) then
				current.cancelled = true
			end
			return
		end
		if #scheduler.queue == 0 then
			if scheduler.origin then
				local originCFrame = scheduler.origin
				scheduler.origin = nil
				if isAlive() then
					engineTeleport(originCFrame)
				end
			end
			return
		end
		local job = table.remove(scheduler.queue, 1)
		scheduler.current = job
		job.started = os.clock()
		if not scheduler.origin and isAlive() then
			local _, _, rootPart = getCharacter()
			if rootPart then
				scheduler.origin = rootPart.CFrame
			end
		end
		task.spawn(function()
			local okResult, runResult = pcall(function()
				return job.run(function()
					return job.cancelled == true
				end)
			end)
			job.done = true
			job.result = okResult and runResult or false
			if scheduler.current == job then
				scheduler.current = nil
				if not job.cancelled then
					hideMarker()
				end
			end
		end)
	end)

	local function captureOriginals(humanoid)
		if characterController.originals then
			return
		end
		characterController.originals = {
			WalkSpeed = humanoid.WalkSpeed,
			JumpPower = humanoid.JumpPower,
			JumpHeight = humanoid.JumpHeight,
			UseJumpPower = humanoid.UseJumpPower,
		}
	end

	local function applyCharacterProps()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		captureOriginals(humanoid)
		local combined = {}
		for key, value in pairs(characterController.originals) do
			combined[key] = value
		end
		for _, registration in pairs(characterController.registrations) do
			for key, value in pairs(registration) do
				combined[key] = value
			end
		end
		pcall(function()
			humanoid.WalkSpeed = combined.WalkSpeed
			humanoid.JumpPower = combined.JumpPower
			humanoid.JumpHeight = combined.JumpHeight
			humanoid.UseJumpPower = combined.UseJumpPower
		end)
	end

	local function releaseCharacterProps(owner)
		characterController.registrations[owner] = nil
		applyCharacterProps()
	end

	local characterAddedConn = LocalPlayer.CharacterAdded:Connect(function()
		characterController.originals = nil
		task.delay(0.5, applyCharacterProps)
	end)
	table.insert(connections, characterAddedConn)

	local clickConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not movementState.clickDest or unloaded then
			return
		end
		if gameProcessed then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local ray
		if input.UserInputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local mouseLocation = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local character = LocalPlayer.Character
		if character then
			params.FilterDescendantsInstances = { character }
		end
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result then
			notifyOnce("noDest", "No valid destination", "The click did not hit the map", 2)
			return
		end
		local hitPosition = result.Position
		if hitPosition.Y < -100 or math.abs(hitPosition.X) > 10000 or math.abs(hitPosition.Z) > 10000 then
			notifyOnce("noDest", "No valid destination", "The click landed outside the map bounds", 2)
			return
		end
		movementState.destination = hitPosition
		setMarker(hitPosition)
		submitJob({
			owner = "ManualClick",
			targetKey = string.format("%.0f:%.0f", hitPosition.X, hitPosition.Z),
			priority = 900,
			timeout = movementState.moveTimeout + 5,
			run = function(cancelCheck)
				return moveTo(hitPosition, { cancelCheck = cancelCheck, timeout = movementState.moveTimeout })
			end,
		})
	end)
	table.insert(connections, clickConn)
	local moduleState = { autoDaily = false, autoPlaytime = false, autoPass = false, autoCalendar = false, autoOffline = false, autoCores = false, autoTreadmill = false, autoSupernova = false, autoProgress = false, antiAfk = false, autoBoost = false, minRarity = "Common", treadmillDelay = 1.5, claimDelay = 30 }
	local calendarAttempts = {}
	local leaderStatsConnHolder = {}
	local leaderstatsFolder = nil
	local rewardsStatusCtrl = nil
	local treadmillStatusCtrl = nil
	local nextGoalCtrl = nil
	local movementStatusCtrl = nil
	local leaderCtrl = nil
	local attrCtrl = nil
	local statisticsDirty = true
	local rarityPosition = {}
	for index, rarityName in ipairs(GameData.RarityOrder) do
		rarityPosition[rarityName] = index
	end

	local function getCash()
		local attrCash = tonumber(LocalPlayer:GetAttribute("Cash"))
		if attrCash then
			return attrCash
		end
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		if folder then
			local stat = folder:FindFirstChild("Cash")
			if stat then
				local okValue, value = pcall(function()
					return stat.Value
				end)
				if okValue and tonumber(value) then
					return tonumber(value)
				end
			end
		end
		return nil
	end

	local function getMass()
		return tonumber(LocalPlayer:GetAttribute("Mass")) or GameData.Config.StartMass
	end

	local function getMillLevel()
		return tonumber(LocalPlayer:GetAttribute("MillLevel")) or 1
	end

	local function claimDaily()
		if LocalPlayer:GetAttribute("DailyReady") ~= true then
			return false
		end
		local okResult = callRemote("Daily", "Claim")
		if okResult then
			notifyOnce("daily", "Daily reward", "Claimed the daily reward", 4)
		end
		return okResult == true
	end

	local function claimPlaytime()
		local ready = GameData.Playtime.readyCount(LocalPlayer)
		if ready <= 0 then
			return false
		end
		local okResult, resultOne, resultTwo = callRemote("Playtime", "ClaimAll")
		if okResult and resultOne == true and type(resultTwo) == "table" then
			notifyOnce("playtime", "Playtime rewards", "Claimed " .. tostring(#resultTwo) .. " playtime gift(s)", 4)
			return true
		end
		return false
	end

	local passSkip = {}
	local function claimPass()
		local xp = tonumber(LocalPlayer:GetAttribute("PassXP")) or 0
		local tier = GameData.Pass.tierOf(xp)
		local freeSet = GameData.Pass.parseSet(LocalPlayer:GetAttribute("PassFree"))
		local paidSet = GameData.Pass.parseSet(LocalPlayer:GetAttribute("PassPaid"))
		local premium = LocalPlayer:GetAttribute("PassPremium") == true
		for index = 1, tier do
			if not freeSet[index] and not passSkip["F" .. tostring(index)] then
				local okResult, resultOne = callRemote("Pass", "Claim", "Free", index)
				if okResult and resultOne ~= false then
					notifyOnce("pass", "Pass reward", "Claimed free tier " .. tostring(index), 4)
					return true
				end
				if okResult then
					passSkip["F" .. tostring(index)] = true
				end
				return false
			end
			if premium and not paidSet[index] and not passSkip["P" .. tostring(index)] then
				local okResult, resultOne = callRemote("Pass", "Claim", "Paid", index)
				if okResult and resultOne ~= false then
					notifyOnce("pass", "Pass reward", "Claimed paid tier " .. tostring(index), 4)
					return true
				end
				if okResult then
					passSkip["P" .. tostring(index)] = true
				end
				return false
			end
		end
		return false
	end

	local function claimCalendar()
		local now = Workspace:GetServerTimeNow()
		if now < GameData.Christmas.Start or now >= GameData.Christmas.End then
			return false
		end
		local door = math.clamp(math.floor((now - GameData.Christmas.Day1) / 86400) + 1, 1, GameData.Christmas.Doors)
		if calendarAttempts[door] then
			return false
		end
		local okResult = callRemote("Calendar", "Open", door)
		calendarAttempts[door] = true
		if okResult then
			notifyOnce("calendar", "Calendar reward", "Opened advent door " .. tostring(door), 4)
			return true
		end
		return false
	end

	local function claimOffline()
		local offlineCash = tonumber(LocalPlayer:GetAttribute("OfflineCash")) or 0
		if offlineCash <= 0 then
			return false
		end
		local okResult = callRemote("Offline")
		if okResult then
			notifyOnce("offline", "Offline earnings", "Collected offline cash", 4)
			return true
		end
		return false
	end

	local function openCores()
		local decoded = GameData.Cosmos.decodeCores(LocalPlayer:GetAttribute("Cores"))
		local minPosition = rarityPosition[moduleState.minRarity] or 1
		for _, entry in ipairs(decoded) do
			local tierData = GameData.Cosmos.Tiers[entry.Tier]
			if not tierData then
				continue
			end
			local tierPosition = rarityPosition[tierData.Name]
			if not tierPosition or tierPosition < minPosition or entry.Ready <= 0 then
				continue
			end
			local okResult = callRemote("Cores", "Open", entry.Tier)
			if okResult then
				notifyOnce("cores", "Star Core", "Opened a " .. tierData.Name .. " star core", 4)
				callRemote("Cores", "EquipBest")
				return true
			end
			return false
		end
		return false
	end

	local function buyTreadmill()
		local level = getMillLevel()
		if level >= GameData.Treadmill.MaxLevel then
			return false
		end
		if GameData.Formulas.limitedMill(LocalPlayer) then
			return false
		end
		local cost = GameData.Treadmill.nextCost(level)
		if not cost then
			return false
		end
		local cash = getCash()
		if cash ~= nil and cash < cost then
			return false
		end
		local okResult = callRemote("ShopUpgrade")
		if okResult then
			notifyOnce("treadmill", "Treadmill", "Bought treadmill level " .. tostring(level + 1), 4)
			return true
		end
		return false
	end

	local function doSupernova()
		local mass = getMass()
		local novas = math.floor(tonumber(LocalPlayer:GetAttribute("Supernovas")) or 0)
		local need = GameData.Formulas.supernovaNeed(math.max(0, novas))
		if mass < need then
			return false
		end
		local okResult = callRemote("Supernova", "Go")
		if okResult then
			notifyOnce("supernova", "Supernova", "Supernova " .. tostring(novas + 1) .. " performed", 5)
			return true
		end
		return false
	end

	local function isModuleActive(name)
		return moduleState[name] == true or moduleState.autoProgress == true
	end

	local function jitterInterval(baseGetter)
		return function()
			local base = baseGetter()
			return base + math.random() * base * 0.2
		end
	end

	setLoop("AutoDaily", function()
		return isModuleActive("autoDaily")
	end, jitterInterval(function()
		return math.max(moduleState.claimDelay, 10)
	end), function()
		claimDaily()
	end)
	setLoop("AutoPlaytime", function()
		return isModuleActive("autoPlaytime")
	end, jitterInterval(function()
		return math.max(moduleState.claimDelay, 10)
	end), function()
		claimPlaytime()
	end)
	setLoop("AutoPass", function()
		return isModuleActive("autoPass")
	end, jitterInterval(function()
		return math.max(moduleState.claimDelay, 1)
	end), function()
		claimPass()
	end)
	setLoop("AutoCalendar", function()
		return isModuleActive("autoCalendar")
	end, jitterInterval(function()
		return math.max(moduleState.claimDelay, 1)
	end), function()
		claimCalendar()
	end)
	setLoop("AutoOffline", function()
		return isModuleActive("autoOffline")
	end, jitterInterval(function()
		return math.max(moduleState.claimDelay, 5)
	end), function()
		claimOffline()
	end)
	setLoop("AutoCores", function()
		return isModuleActive("autoCores")
	end, jitterInterval(function()
		return 15
	end), function()
		openCores()
	end)
	setLoop("AutoTreadmill", function()
		return isModuleActive("autoTreadmill")
	end, jitterInterval(function()
		return math.max(moduleState.treadmillDelay, RemoteSchema.ShopUpgrade.minInterval)
	end), function()
		buyTreadmill()
	end)
	setLoop("AutoSupernova", function()
		return moduleState.autoSupernova == true
	end, jitterInterval(function()
		return 30
	end), function()
		doSupernova()
	end)

	local virtualUser = nil
	setLoop("AntiAfk", function()
		return moduleState.antiAfk == true
	end, function()
		return 60
	end, function()
		if not virtualUser then
			local okService, service = pcall(function()
				return game:GetService("VirtualUser")
			end)
			if okService then
				virtualUser = service
			end
		end
		if virtualUser then
			pcall(function()
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end
	end)

	local upgradeResultConn = remotes.UpgradeResult and remotes.UpgradeResult:IsA("RemoteEvent") and remotes.UpgradeResult.OnClientEvent:Connect(function(_, success)
		if success == true then
			notifyOnce("upgradeOk", "Treadmill", "Server confirmed the treadmill upgrade", 3)
		else
			notifyOnce("upgradeFail", "Treadmill", "Server rejected the treadmill upgrade", 3)
		end
		statisticsDirty = true
	end)
	if upgradeResultConn then
		table.insert(connections, upgradeResultConn)
	end

	local function hookStatListeners(folder)
		for _, conn in ipairs(leaderStatsConnHolder) do
			conn:Disconnect()
		end
		leaderStatsConnHolder = {}
		local function markDirty()
			statisticsDirty = true
		end
		table.insert(leaderStatsConnHolder, folder.ChildAdded:Connect(markDirty))
		table.insert(leaderStatsConnHolder, folder.ChildRemoved:Connect(markDirty))
		for _, child in ipairs(folder:GetChildren()) do
			table.insert(leaderStatsConnHolder, child.Changed:Connect(markDirty))
		end
	end

	leaderstatsFolder = LocalPlayer:FindFirstChild("leaderstats")
	if leaderstatsFolder then
		hookStatListeners(leaderstatsFolder)
	end
	local leaderstatsWatcherConn = LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			leaderstatsFolder = child
			hookStatListeners(child)
			statisticsDirty = true
		end
	end)
	table.insert(connections, leaderstatsWatcherConn)
	local attributeConn = LocalPlayer.AttributeChanged:Connect(function()
		statisticsDirty = true
	end)
	table.insert(connections, attributeConn)

	local function describeValue(value)
		local valueType = type(value)
		if valueType == "number" then
			return fmtInt(value)
		end
		if valueType == "table" then
			return "table"
		end
		if typeof(value) == "Instance" then
			return "Instance"
		end
		if valueType == "boolean" then
			return tostring(value)
		end
		return tostring(value)
	end

	local function buildLeaderText()
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		if not folder or #folder:GetChildren() == 0 then
			return "No data"
		end
		local lines = {}
		local children = folder:GetChildren()
		table.sort(children, function(a, b)
			return a.Name < b.Name
		end)
		for _, child in ipairs(children) do
			local value
			local okValue = pcall(function()
				value = child.Value
			end)
			if not okValue then
				value = nil
			end
			table.insert(lines, child.Name .. ": " .. describeValue(value))
		end
		return table.concat(lines, "\n")
	end

	local function buildAttrText()
		local attributes = LocalPlayer:GetAttributes()
		local names = {}
		for name in pairs(attributes) do
			table.insert(names, name)
		end
		if #names == 0 then
			return "No data"
		end
		table.sort(names, function(a, b)
			return a < b
		end)
		local lines = {}
		for _, name in ipairs(names) do
			table.insert(lines, name .. ": " .. describeValue(attributes[name]))
		end
		return table.concat(lines, "\n")
	end

	setLoop("StatisticsRefresh", function()
		return true
	end, function()
		return 0.75
	end, function()
		if unloaded then
			return
		end
		if statisticsDirty then
			statisticsDirty = false
			leaderCtrl:SetContent(buildLeaderText())
			attrCtrl:SetContent(buildAttrText())
		end
		if rewardsStatusCtrl then
			rewardsStatusCtrl:SetContent(table.concat({
				"Auto Daily: " .. tostring(moduleState.autoDaily or moduleState.autoProgress),
				"Auto Playtime: " .. tostring(moduleState.autoPlaytime or moduleState.autoProgress),
				"Auto Pass: " .. tostring(moduleState.autoPass or moduleState.autoProgress),
				"Auto Calendar: " .. tostring(moduleState.autoCalendar or moduleState.autoProgress),
				"Auto Offline: " .. tostring(moduleState.autoOffline or moduleState.autoProgress),
				"Auto Cores: " .. tostring(moduleState.autoCores or moduleState.autoProgress),
				"Daily ready: " .. tostring(LocalPlayer:GetAttribute("DailyReady") == true),
				"Playtime gifts ready: " .. tostring(GameData.Playtime.readyCount(LocalPlayer)),
				"Offline cash: " .. fmtInt(tonumber(LocalPlayer:GetAttribute("OfflineCash")) or 0),
			}, "\n"))
		end
			if treadmillStatusCtrl then
				local level = getMillLevel()
				local currentTier = GameData.Treadmill.Tiers[level]
				local nextTier = GameData.Treadmill.Tiers[level + 1]
				treadmillStatusCtrl:SetContent(table.concat({
					"Level: " .. tostring(level) .. " / " .. tostring(GameData.Treadmill.MaxLevel),
					"Current: " .. (currentTier and currentTier.Tier or "None"),
					"Gain: " .. fmtInt(currentTier and currentTier.Gain or 0),
					"Next: " .. (nextTier and nextTier.Tier or "Max level"),
					"Next cost: " .. (nextTier and fmtInt(nextTier.Price) or "None"),
					"Cash: " .. (getCash() ~= nil and fmtInt(getCash()) or "unknown"),
					"Limited mill: " .. tostring(GameData.Formulas.limitedMill(LocalPlayer) or "none"),
				}, "\n"))
			end
			if nextGoalCtrl then
				local level = getMillLevel()
				local nextTier = GameData.Treadmill.Tiers[level + 1]
				local cash = getCash()
				local novas = math.floor(tonumber(LocalPlayer:GetAttribute("Supernovas")) or 0)
				local need = GameData.Formulas.supernovaNeed(math.max(0, novas))
				local mass = getMass()
				nextGoalCtrl:SetContent(table.concat({
					"Next treadmill: " .. (nextTier and nextTier.Tier or "max level reached"),
					"  Cost: " .. (nextTier and fmtInt(nextTier.Price) or "0"),
					"  Cash: " .. (cash ~= nil and fmtInt(cash) or "unknown"),
					"  Remaining: " .. (nextTier and cash ~= nil and fmtInt(math.max(nextTier.Price - cash, 0)) or "unknown"),
					"Next supernova: " .. tostring(novas + 1),
					"  Need mass: " .. fmtInt(need),
					"  Mass: " .. fmtInt(mass),
					"  Remaining: " .. fmtInt(math.max(need - mass, 0)),
				}, "\n"))
			end
			if movementStatusCtrl then
				movementStatusCtrl:SetContent(table.concat({
					"Method: " .. movementState.method,
					"Pathfinding: " .. tostring(movementState.usePathfinding),
					"Click Destination: " .. tostring(movementState.clickDest),
					"Destination: " .. (movementState.destination and string.format("%.0f, %.0f, %.0f", movementState.destination.X, movementState.destination.Y, movementState.destination.Z) or "none"),
					"Queued jobs: " .. tostring(#scheduler.queue),
					"Server anti cheat: " .. (GameData.Automod.Enabled and "active (bans for speed and fly)" or "off"),
				}, "\n"))
			end
	end)
	local automatedKeys = { "Daily", "Playtime", "Pass", "Calendar", "Offline", "Cores", "Supernova", "ShopUpgrade", "SetSetting", "Ride" }
	local foundCount = 0
	local missingNames = {}
	for _, key in ipairs(automatedKeys) do
		if remotes[key] then
			foundCount += 1
		else
			table.insert(missingNames, RemoteSchema[key].path)
		end
	end
	if #missingNames > 3 then
		missingNames = { missingNames[1], missingNames[2], missingNames[3] }
	end
	Gui:Notify({
		Title = "Startup health check",
		Content = tostring(foundCount) .. " of " .. tostring(#automatedKeys) .. " automation remotes found" .. (#missingNames > 0 and (". Missing: " .. table.concat(missingNames, ", ")) or ""),
		Duration = 6,
	})

	local tabs = {}

	local statsTab = Window:CreateTab({ Name = "Statistics" })
	statsTab:CreateSection({ Name = "Live Data", Description = "Read-only view of leaderstats and player attributes, refreshed every 0.75 seconds" })
	local _, _, _, statsLeaderCtrl = statsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
	local _, _, _, statsAttrCtrl = statsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
	leaderCtrl = statsLeaderCtrl
	attrCtrl = statsAttrCtrl

	local rewardsTab = Window:CreateTab({ Name = "Rewards" })
	rewardsTab:CreateSection({ Name = "Auto Claims", Description = "Remote-only claim loops, verified against the game files, no character movement" })
	toggles.autoDaily = rewardsTab:CreateToggle({ Name = "Auto Daily", Description = "Claims the daily reward when the DailyReady attribute is true", Flag = "BH_AutoDaily", CurrentValue = false, Callback = function(state)
		moduleState.autoDaily = state
	end })
	toggles.autoPlaytime = rewardsTab:CreateToggle({ Name = "Auto Playtime", Description = "Claims all ready playtime gifts computed from PlayStart and PlayClaimed", Flag = "BH_AutoPlaytime", CurrentValue = false, Callback = function(state)
		moduleState.autoPlaytime = state
	end })
	toggles.autoPass = rewardsTab:CreateToggle({ Name = "Auto Pass", Description = "Claims one unclaimed pass tier per tick, free track first, paid track only when PassPremium is true", Flag = "BH_AutoPass", CurrentValue = false, Callback = function(state)
		moduleState.autoPass = state
	end })
	toggles.autoCalendar = rewardsTab:CreateToggle({ Name = "Auto Calendar", Description = "Opens the current advent calendar door once per session while the Christmas event is active", Flag = "BH_AutoCalendar", CurrentValue = false, Callback = function(state)
		moduleState.autoCalendar = state
	end })
	toggles.autoOffline = rewardsTab:CreateToggle({ Name = "Auto Offline Collect", Description = "Collects offline earnings when the OfflineCash attribute is above zero", Flag = "BH_AutoOffline", CurrentValue = false, Callback = function(state)
		moduleState.autoOffline = state
	end })
	rewardsTab:CreateSlider({ Name = "Claim Loop Delay", Description = "Base delay between claim attempts in seconds, a small jitter is added on top", Range = { 10, 120 }, Increment = 1, CurrentValue = 30, Suffix = "s", Flag = "BH_ClaimDelay", Callback = function(value)
		moduleState.claimDelay = value
	end })
	rewardsTab:CreateSection({ Name = "Status", Description = "Live claim state panel" })
	local _, _, _, rewardsCtrl = rewardsTab:CreateParagraph({ Title = "Rewards Status", Content = "No data" })
	rewardsStatusCtrl = rewardsCtrl

	local progressTab = Window:CreateTab({ Name = "Progress" })
	progressTab:CreateSection({ Name = "Master Automation", Description = "Enables the same action modules as the individual toggles, jobs are deduplicated so nothing fires twice" })
	toggles.autoProgress = progressTab:CreateToggle({ Name = "Auto Progress", Description = "Runs the verified chain: claim rewards, then buy the next treadmill when affordable. Does not run Supernova unless Auto Supernova is also on", Flag = "BH_AutoProgress", CurrentValue = false, Callback = function(state)
		moduleState.autoProgress = state
	end })
	progressTab:CreateSection({ Name = "Supernova", Description = "Supernova resets your mass and multiplies future cash, the game is built around it" })
	toggles.autoSupernova = progressTab:CreateToggle({ Name = "Auto Supernova", Description = "Warning: resets mass to StartMass when the next supernova requirement is met, leave off unless you want automatic resets", Flag = "BH_AutoSupernova", CurrentValue = false, Callback = function(state)
		moduleState.autoSupernova = state
	end })
	progressTab:CreateButton({ Name = "Supernova Now", Description = "Asks for confirmation, then fires the verified Supernova Go remote when the mass requirement is met", Interact = "GO", Callback = function()
		if buttonDebounce.supernova and os.clock() - buttonDebounce.supernova < 2 then
			return
		end
		buttonDebounce.supernova = os.clock()
		Gui:ConfirmationAction({
			Title = "Supernova",
			Message = "This resets your mass and starts the next supernova cycle. Continue?",
			ConfirmText = "Supernova",
			CancelText = "Cancel",
			OnConfirm = function()
				doSupernova()
			end,
			OnCancel = function()
				notifyOnce("supernovaCancel", "Supernova", "Cancelled", 3)
			end,
		})
	end })
	progressTab:CreateSection({ Name = "Next Goal", Description = "Next unmet requirement computed from GameData formulas, never hardcoded" })
	local _, _, _, goalCtrl = progressTab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
	nextGoalCtrl = goalCtrl

	local trainingTab = Window:CreateTab({ Name = "Training" })
	trainingTab:CreateSection({ Name = "Treadmill", Description = "Treadmill upgrades are bought with cash through the verified ShopUpgrade remote" })
	toggles.autoTreadmill = trainingTab:CreateToggle({ Name = "Auto Treadmill Upgrade", Description = "Buys the next treadmill level when MillLevel is below 15, no limited mill is equipped, and cash covers the next price", Flag = "BH_AutoTreadmill", CurrentValue = false, Callback = function(state)
		moduleState.autoTreadmill = state
	end })
	trainingTab:CreateSlider({ Name = "Upgrade Loop Delay", Description = "Base delay between upgrade attempts, the server gate of 0.6 seconds always applies on top", Range = { 0.6, 5 }, Increment = 0.1, CurrentValue = 1.5, Suffix = "s", Flag = "BH_TreadmillDelay", Callback = function(value)
		moduleState.treadmillDelay = value
	end })
	trainingTab:CreateSection({ Name = "Ride", Description = "Ride remotes are verified, but the server expects you to be on your treadmill" })
	trainingTab:CreateButton({ Name = "Start Ride", Description = "Fires Ride(true), stand on your treadmill first or the server ignores it", Interact = "RIDE", Callback = function()
		callRemote("Ride", true)
	end })
	trainingTab:CreateButton({ Name = "Stop Ride", Description = "Fires Ride(false) to get off the treadmill", Interact = "STOP", Callback = function()
		callRemote("Ride", false)
	end })
	trainingTab:CreateSection({ Name = "Status", Description = "Live treadmill panel" })
	local _, _, _, treadmillCtrl = trainingTab:CreateParagraph({ Title = "Treadmill", Content = "No data" })
	treadmillStatusCtrl = treadmillCtrl

	local teleportTab = Window:CreateTab({ Name = "Teleport" })
	teleportTab:CreateSection({ Name = "Movement", Description = "All character movement goes through one MovementEngine and one scheduler, the server monitors movement speed and flying" })
	teleportTab:CreateDropdown({ Name = "Movement Method", Description = "Teleport moves instantly, Tween glides, Click To Move walks with Humanoid MoveTo", Options = { "Teleport", "Tween", "Click To Move" }, CurrentOption = { "Teleport" }, MultipleOptions = false, Flag = "BH_MoveMethod", Callback = function(option)
		if type(option) == "table" then
			for optionName in pairs(option) do
				movementState.method = optionName
			end
		else
			movementState.method = tostring(option)
		end
	end })
	toggles.clickDest = teleportTab:CreateToggle({ Name = "Click Destination", Description = "Warning: while ON the next screen click or tap becomes a movement job, the server anti cheat may flag repeated long teleports", Flag = "BH_ClickDest", CurrentValue = false, Callback = function(state)
		movementState.clickDest = state
		if not state then
			cancelOwnerJobs("ManualClick")
			hideMarker()
		end
	end })
	teleportTab:CreateToggle({ Name = "Show Destination Marker", Description = "Shows a small neon marker at the chosen destination", Flag = "BH_ShowMarker", CurrentValue = true, Callback = function(state)
		movementState.showMarker = state
		if not state and markerPart then
			markerPart.Transparency = 1
		end
	end })
	teleportTab:CreateToggle({ Name = "Use Pathfinding", Description = "Only affects the Click To Move method, follows PathfindingService waypoints", Flag = "BH_Pathfinding", CurrentValue = false, Callback = function(state)
		movementState.usePathfinding = state
	end })
	teleportTab:CreateSlider({ Name = "Tween Speed", Description = "Tween travel speed in studs per second", Range = { 8, 60 }, Increment = 1, CurrentValue = 24, Suffix = " studs/s", Flag = "BH_TweenSpeed", Callback = function(value)
		movementState.tweenSpeed = value
	end })
	teleportTab:CreateSlider({ Name = "Arrival Distance", Description = "Distance at which a walk or tween counts as arrived", Range = { 1, 10 }, Increment = 0.5, CurrentValue = 3, Suffix = " studs", Flag = "BH_Arrival", Callback = function(value)
		movementState.arrivalDistance = value
	end })
	teleportTab:CreateSlider({ Name = "Move Timeout", Description = "Seconds before a movement job gives up and falls back to Tween", Range = { 5, 60 }, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = "BH_MoveTimeout", Callback = function(value)
		movementState.moveTimeout = value
	end })
	teleportTab:CreateButton({ Name = "Move To Selected", Description = "Moves to the last selected target or clicked destination using the selected method", Interact = "MOVE", Callback = function()
		if not movementState.destination then
			notifyOnce("moveNone", "Move To Selected", "No destination selected yet, use Click Destination first", 4)
			return
		end
		submitJob({
			owner = "ManualMove",
			targetKey = string.format("%.0f:%.0f", movementState.destination.X, movementState.destination.Z),
			priority = 500,
			timeout = movementState.moveTimeout + 5,
			run = function(cancelCheck)
				return moveTo(movementState.destination, { cancelCheck = cancelCheck, timeout = movementState.moveTimeout })
			end,
		})
	end })
	teleportTab:CreateButton({ Name = "Cancel Movement", Description = "Cancels the manual click job and the current manual movement only", Interact = "CANCEL", Callback = function()
		cancelOwnerJobs("ManualClick")
		cancelOwnerJobs("ManualMove")
		engineStop()
		hideMarker()
	end })
	teleportTab:CreateSection({ Name = "Status", Description = "Live movement panel" })
	local _, _, _, movementCtrl = teleportTab:CreateParagraph({ Title = "Movement", Content = "No data" })
	movementStatusCtrl = movementCtrl

	local utilsTab = Window:CreateTab({ Name = "Utils" })
	utilsTab:CreateSection({ Name = "Control", Description = "Stop every automation and clear the scheduler queue" })
	utilsTab:CreateButton({ Name = "Stop All Automation", Description = "Turns off every automation toggle including Auto Progress, bumps all loop generations, clears queued movement jobs and restores character properties", Interact = "STOP ALL", Callback = function()
		for _, obj in pairs(toggles) do
			pcall(function()
				obj:Set(false)
			end)
		end
		for name in pairs(generations) do
			generations[name] += 1
		end
		clearQueue()
		for owner in pairs(characterController.registrations) do
			releaseCharacterProps(owner)
		end
		hideMarker()
		notifyOnce("stopAll", "Automation", "All automation stopped", 4)
	end })
	toggles.antiAfk = utilsTab:CreateToggle({ Name = "Anti AFK", Description = "Uses the executor VirtualUser inside pcall every 60 seconds so Roblox does not kick for idling", Flag = "BH_AntiAfk", CurrentValue = false, Callback = function(state)
		moduleState.antiAfk = state
	end })
	utilsTab:CreateSection({ Name = "Game Settings", Description = "Verified SetSetting remotes, the same keys the in game settings window sends" })
	local settingsConfig = {
		{ key = "Music", name = "Music", attr = "SettingsMusic", description = "Mirrors the in game Music toggle through SetSetting" },
		{ key = "Sound", name = "Sound Effects", attr = "SettingsSound", description = "Mirrors the in game Sound Effects toggle through SetSetting" },
		{ key = "MyHole", name = "Show My Black Hole", attr = "SettingsMyHole", description = "Mirrors the in game My Black Hole toggle through SetSetting" },
		{ key = "OtherHoles", name = "Show Other Black Holes", attr = "SettingsOtherHoles", description = "Mirrors the in game Other Black Holes toggle through SetSetting" },
	}
	for _, setting in ipairs(settingsConfig) do
		local currentValue = LocalPlayer:GetAttribute(setting.attr)
		if currentValue == nil then
			currentValue = true
		end
		utilsTab:CreateToggle({ Name = setting.name, Description = setting.description, Flag = "BH_Setting_" .. setting.key, CurrentValue = currentValue == true, Callback = function(state)
			callRemote("SetSetting", setting.key, state == true)
		end })
	end

	local experimentalTab = Window:CreateTab({ Name = "Experimental" })
	experimentalTab:CreateSection({ Name = "Warning", Description = "These features may be rejected or rate limited by the server, read the descriptions" })
	experimentalTab:CreateParagraph({ Title = "Server Rules", Content = table.concat({
		"Automod is enabled in the files: banned for suspected cheating.",
		"Ban threshold 30 points, speed 2 points per sample, fly 3 points.",
		"Fly above 14 studs and speed above 1.25x of the game budget are scored.",
		"Movement features here can be flagged, use Teleport and Click Destination carefully.",
		"No purchase remote is automated: Robux products and gamepasses stay manual.",
	}, "\n") })
	toggles.autoCores = experimentalTab:CreateToggle({ Name = "Auto Cores", Description = "Opens ready star cores from the Cores attribute, one per tick, then equips the best moons", Flag = "BH_AutoCores", CurrentValue = false, Callback = function(state)
		moduleState.autoCores = state
	end })
	experimentalTab:CreateDropdown({ Name = "Minimum Rarity", Description = "Auto Cores only opens cores whose tier rarity is at or above this position in the game rarity order", Options = GameData.RarityOrder, CurrentOption = { "Common" }, MultipleOptions = false, Flag = "BH_MinRarity", Callback = function(option)
		if type(option) == "table" then
			for optionName in pairs(option) do
				moduleState.minRarity = optionName
			end
		else
			moduleState.minRarity = tostring(option)
		end
	end })
	experimentalTab:CreateToggle({ Name = "Auto Boost", Description = "Unverified: needs more data, the ride boost availability rule is not in the provided files, so this control fires nothing", Flag = "BH_AutoBoost", CurrentValue = false, Callback = function(state)
		moduleState.autoBoost = state
		if state then
			notifyOnce("unverified", "Unverified: needs more data", "Ride boost availability is not in the provided files", 5)
			task.delay(0.1, function()
				pcall(function()
					toggles.autoBoost:Set(false)
				end)
			end)
		end
	end })

	tabs.Statistics = statsTab
	tabs.Rewards = rewardsTab
	tabs.Progress = progressTab
	tabs.Training = trainingTab
	tabs.Teleport = teleportTab
	tabs.Utils = utilsTab
	tabs.Experimental = experimentalTab

	statisticsDirty = true

	local function unload()
		unloaded = true
		for name in pairs(generations) do
			generations[name] += 1
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		for _, conn in ipairs(leaderStatsConnHolder) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		clearQueue()
		characterController.registrations = {}
		applyCharacterProps()
		if markerPart then
			pcall(function()
				markerPart:Destroy()
			end)
			markerPart = nil
		end
	end

	return { Tabs = tabs, Unload = unload }
end

return Framework