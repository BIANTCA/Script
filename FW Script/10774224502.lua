local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local HttpService = game:GetService("HttpService")
	local LocalPlayer = Players.LocalPlayer

	local ActionDelay = 1
	local PostMoveDelay = 1

	local GameData = {}
	local gate
	local sendOnce
	local sellUnitsAboveRarity
	local alive = true

	local cleanups = {}
	local connections = {}
	local statConnections = {}
	local generation = {}
	local toggleObjects = {}
	local lastFire = {}
	local remoteCache = {}
	local warnOnce = {}
	local ownedUnits = {}
	local plotCache = {}
	local travelState = { arrived = false }
	local throwState = {
		id = nil,
		entered = false,
		launched = false,
		returned = false,
		rated = false,
		rollSeek = false,
		revealSeek = false,
		resultSeen = false,
		prepareReturn = false,
		sent = {},
		receipt = nil,
		timing = nil,
		phase = "Idle",
		lastReveal = nil,
		landingZone = nil,
		landingStage = nil,
		lastJob = 0,
	}
	local towerState = { data = nil, roster = nil, auto = false }
	local trainingState = { id = nil, covered = false, reps = 0, bonusRep = nil, bonusDue = 0, stopping = false, startedAt = 0, pauseUntil = 0, rotating = false }
	local movement = { cancelled = false, tween = nil, marker = nil, manualJob = nil }
	local sequencer = { queue = {}, running = false, current = nil }
	local characterState = { humanoid = nil, base = nil, modified = false }
	local FarmState = {
		flags = {},
		numbers = {},
		selections = {},
		AnimSkip = {},
		status = "Idle",
		action = "None",
	}

	local Handle = {}
	Handle.Tabs = {}
	Handle.Tab = nil

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(connection)
		if connection then
			table.insert(connections, connection)
		end
		return connection
	end

	local function notify(text)
		if type(Gui) ~= "table" then
			return
		end
		pcall(function()
			Gui:Notify({
				Title = GameData.GameName or "TAD",
				Content = tostring(text),
				Duration = 3,
			})
		end)
	end

	local function notifyOnce(key, text)
		if warnOnce[key] then
			return
		end
		warnOnce[key] = true
		notify(text)
	end

	local function copyList(list)
		local result = {}
		for _, value in ipairs(list) do
			table.insert(result, value)
		end
		return result
	end

	Handle.Unload = function()
		alive = false
		for name in pairs(generation) do
			generation[name] = (generation[name] or 0) + 1
		end
		if gate ~= nil then
			if trainingState.id ~= nil then
				local trainingId = trainingState.id
				pcall(function()
					gate("Training", "Stop", trainingId)
				end)
				task.delay(0.6, function()
					pcall(function()
						gate("Training", "StopCovered", trainingId)
					end)
				end)
			end
			if throwState.id ~= nil and not throwState.returned then
				pcall(function()
					gate("Throw", "Cancel", throwState.id)
				end)
			end
			if FarmState.flags.AutoTower or towerState.data ~= nil then
				pcall(function()
					gate("Tower", "Stop")
				end)
			end
			if FarmState.flags.GameAutoThrow then
				pcall(function()
					gate("AutoThrow", "Stop")
				end)
			end
		end
		for _, fn in ipairs(cleanups) do
			pcall(fn)
		end
		table.clear(cleanups)
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		for _, connection in ipairs(statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(statConnections)
		table.clear(sequencer.queue)
		sequencer.running = false
		sequencer.current = nil
		if movement.tween then
			pcall(function()
				movement.tween:Cancel()
				movement.tween:Destroy()
			end)
			movement.tween = nil
		end
		if movement.marker then
			pcall(function()
				movement.marker:Destroy()
			end)
			movement.marker = nil
		end
		movement.manualJob = nil
		movement.cancelled = true
		for name in pairs(FarmState.flags) do
			FarmState.flags[name] = false
		end
	end

	local globalEnv = nil
	local envOk, envValue = pcall(function()
		return getgenv()
	end)
	if envOk and type(envValue) == "table" then
		globalEnv = envValue
	end
	if globalEnv == nil then
		globalEnv = _G
	end
	local previous = globalEnv["TAD_Framework"]
	if type(previous) == "table" and type(previous.Unload) == "function" then
		pcall(function()
			previous.Unload()
		end)
	end
	globalEnv["TAD_Framework"] = Handle

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local current = generation[name]
		task.spawn(function()
			while generation[name] == current do
				local interval = 1
				if type(intervalFn) == "function" then
					local ok, value = pcall(intervalFn)
					if ok and type(value) == "number" then
						interval = value
					end
				end
				if interval ~= interval or interval < 0.05 then
					interval = 0.05
				end
				task.wait(interval)
				if generation[name] ~= current then
					break
				end
				if isActive and not isActive() then
					continue
				end
				local ok, err = pcall(fn)
				if not ok then
					notifyOnce("loop:" .. tostring(name), "Loop " .. tostring(name) .. " failed: " .. tostring(err))
				end
			end
		end)
	end

	local function waitUntil(condition, timeout)
		local deadline = os.clock() + timeout
		while alive and os.clock() < deadline do
			if condition() then
				return true
			end
			task.wait(0.05)
		end
		return alive and condition()
	end

	local function waitServerTime(target, cap)
		local deadline = os.clock() + cap
		while alive and Workspace:GetServerTimeNow() < target and os.clock() < deadline do
			task.wait(0.05)
		end
	end

	local function worldRoot()
		if LocalPlayer:GetAttribute("CurrentWorldId") == 2 then
			return Workspace:FindFirstChild("World 2 Lobby")
		end
		return Workspace
	end

	local function findThrowArea()
		local root = worldRoot()
		if root == nil then
			root = Workspace
		end
		local area = root:FindFirstChild(GameData.Throw.AreaName)
		if area ~= nil and area:IsA("BasePart") then
			return area
		end
		area = Workspace:FindFirstChild(GameData.Throw.AreaName)
		if area ~= nil and area:IsA("BasePart") then
			return area
		end
		return nil
	end

	local function fire(remote, ...)
		if remote == nil then
			return false, nil
		end
		local args = table.pack(...)
		local ok, result = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end
			if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(args, 1, args.n))
				return true
			end
			return nil
		end)
		if not ok then
			return false, nil
		end
		return true, result
	end

	local function getCharacter()
		local char = LocalPlayer and LocalPlayer.Character
		if char == nil then
			return nil, nil, nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if humanoid == nil or root == nil then
			return nil, nil, nil
		end
		if humanoid.Health <= 0 then
			return nil, nil, nil
		end
		return char, humanoid, root
	end

	local function formatValue(value)
		if type(value) == "number" then
			local ok, formatted = pcall(function()
				local text = tostring(math.floor(value))
				local reversed = text:reverse()
				reversed = reversed:gsub("(%d%d%d)", "%1,")
				reversed = reversed:gsub("^,", "")
				return reversed:reverse()
			end)
			if ok and type(formatted) == "string" then
				return formatted
			end
			return tostring(value)
		end
		if type(value) == "string" then
			return value
		end
		if type(value) == "boolean" then
			return tostring(value)
		end
		if type(value) == "table" then
			return "table"
		end
		return typeof(value)
	end

	local function ownsPlot(plot)
		local userId = LocalPlayer.UserId
		local name = LocalPlayer.Name
		local displayName = LocalPlayer.DisplayName
		for _, value in pairs(plot:GetAttributes()) do
			if value == userId or value == name or value == displayName then
				return true
			end
		end
		for _, child in ipairs(plot:GetChildren()) do
			if child:IsA("ObjectValue") then
				if child.Value == LocalPlayer then
					return true
				end
			elseif child:IsA("StringValue") or child:IsA("IntValue") or child:IsA("NumberValue") then
				local value = child.Value
				if value == userId or value == name or value == displayName then
					return true
				end
			end
		end
		return false
	end

	local function findOwned(name, className)
		local cached = plotCache[name]
		if cached ~= nil and cached.Parent ~= nil then
			return cached
		end
		local candidates = {}
		for _, descendant in ipairs(Workspace:GetDescendants()) do
			if descendant.Name == name and (className == nil or descendant:IsA(className)) then
				table.insert(candidates, descendant)
			end
		end
		if #candidates == 0 then
			return nil
		end
		for _, candidate in ipairs(candidates) do
			local top = candidate
			while top.Parent ~= nil and top.Parent ~= Workspace do
				top = top.Parent
			end
			if top ~= candidate and ownsPlot(top) then
				plotCache[name] = candidate
				return candidate
			end
		end
		local _, _, root = getCharacter()
		if root == nil then
			return candidates[1]
		end
		local best = nil
		local bestDistance = math.huge
		for _, candidate in ipairs(candidates) do
			local position = nil
			if candidate:IsA("BasePart") then
				position = candidate.Position
			elseif candidate:IsA("Model") then
				local ok, pivot = pcall(function()
					return candidate:GetPivot().Position
				end)
				if ok then
					position = pivot
				end
			end
			if position ~= nil then
				local distance = (position - root.Position).Magnitude
				if distance < bestDistance then
					bestDistance = distance
					best = candidate
				end
			end
		end
		return best or candidates[1]
	end

	GameData.GameName = "Throw Anime Dice"
	GameData.Plots = { Count = 5 }
	GameData.PlayerData = { StartingCash = 0, StartingEquipLimit = 8 }
	GameData.Products = {
		LuckyThrow = 3728521500,
		OfflineDouble = 3728586858,
		OfflineDoubleDisplayPrice = 40,
	}
	GameData.Balance = {
		BasePower = 18,
		MaxPower = 9703,
		MaxLevel = 1938,
		SellSeconds = 20,
		BarXP = { 1, 2, 6, 10, 16, 32, 64, 128, 256, 512 },
		BarPrices = { 1, 50, 500, 9000, 50000, 450000, 6000000, 38000000, 320000000, 2000000000, 15000000000, 90000000000, 680000000000, 4200000000000, 28000000000000, 170000000000000, 1200000000000000, 7000000000000000, 5e16, 3e17, 2e18, 1.2e19, 8e19, 5e20, 3e21, 1.8e22, 1.2e23, 7e23, 3e24, 3e26, 6e27, 6e28, 5e29, 2.5e30, 9e31, 1.8e33, 1.8e34, 2.2e36, 4.5e37, 4.5e38, 1.5e41, 6e42, 6e43, 2.2e44, 6e44, 2.4e45 },
		Lengths = { 168, 168, 168, 168, 168, 192, 216, 240, 264, 288, 336, 384, 480, 840, 1080, 1080, 1728, 1728 },
		Pace = { 0.15, 0.08, 0.3, 0.36, 0.42, 0.5, 0.62, 0.75, 0.9, 1, 1, 1, 1, 1, 1.6, 38.4, 54, 2000, 2000 },
		ZonePowerTargets = {
			PirateZone = 100,
			SoulZone = 280,
			SlayerZone = 500,
			FairyZone = 677,
			DragonZone = 845,
			PunchZone = 1037,
			ChainsawZone = 1253,
			SorcererZone = 1469,
			GrailZone = 1733,
		},
	}
	GameData.Incomes = {
		{ 1, 2, 3, 5, 8, 12, 18, 25 },
		{ 40, 80, 120, 200, 320, 480, 720, 1000 },
		{ 1500, 3000, 4500, 7500, 12000, 18000, 27000, 38000 },
		{ 60000, 120000, 180000, 300000, 480000, 720000, 1100000, 1500000 },
		{ 2500000, 5000000, 7500000, 12000000, 20000000, 30000000, 45000000, 62000000 },
		{ 100000000, 200000000, 300000000, 500000000, 800000000, 1200000000, 1800000000, 2500000000 },
		{ 4000000000, 8000000000, 12000000000, 20000000000, 32000000000, 48000000000, 72000000000, 100000000000 },
		{ 150000000000, 300000000000, 450000000000, 750000000000, 1200000000000, 1800000000000, 2700000000000, 3800000000000 },
		{ 6000000000000, 12000000000000, 18000000000000, 30000000000000, 48000000000000, 72000000000000, 110000000000000, 150000000000000 },
		{ 250000000000000, 500000000000000, 750000000000000, 1200000000000000, 2000000000000000, 3000000000000000, 4500000000000000, 6200000000000000 },
		{ 1e16, 2e16, 3e16, 5e16, 8e16, 1.2e17, 1.8e17, 2.5e17 },
		{ 4e17, 8e17, 1.2e18, 2e18, 3.2e18, 4.8e18, 7.2e18, 1e19 },
		{ 1.5e19, 3e19, 4.5e19, 7.5e19, 1.2e20, 1.8e20, 2.7e20, 3.8e20 },
		{ 2.5e23, 5e23, 1e24, 2e24, 4e24, 8e24, 1.6e25, 3.2e25 },
		{ 2.5e28, 5e28, 1e29, 2e29, 4e29, 8e29, 1.6e30, 3.2e30 },
		{ 2e33, 4e33, 8e33, 1.6e34, 3.2e34, 6.4e34, 1.28e35, 2.56e35 },
		{ 2e38, 4e38, 8e38, 1.6e39, 3.2e39, 6.4e39, 1.28e40, 2.56e40, 5.12e40, 1.024e41, 2.048e41, 4.096e41 },
		{ 4.096e41, 4.096e41, 4.096e41, 4.096e41, 4.096e41, 4.096e41, 4.096e41, 4.096e41 },
	}
	GameData.Titan = {
		FirstBarTier = 53,
		MaxBarTier = 58,
		PreviousMaxLevel = 1938,
		MaxLevel = 2284,
		MaxPower = 11433,
		Length = 1728,
		BarXPGrowth = 1.277,
		FinalLevelXP = 8900000000000000,
		BarPrices = { 1.44e47, 2.16e47, 3.24e47, 4.88e47, 7.32e47, 1.1e48 },
	}
	GameData.PostTitan = {
		MapEnabled = true,
		MaxBarTier = 73,
		MaxLevel = 3322,
		MaxPower = 16623,
		XPKnots = { { 11433, 1 }, { 11720, 2.1 }, { 13158, 5.05 }, { 14888, 9.5 }, { 16623, 15.3 } },
	}
	GameData.Training = {
		ModelName = "PowerUpgradeBar",
		AnimationId = "rbxassetid://130814232704934",
		RepSeconds = 0.5,
		XPPerRep = 1,
		PowerPerLevel = 5,
		BonusInterval = 5,
		BonusWindow = 2.5,
		TransitionTime = 0.5,
		TransitionTimeout = 12,
		UpgradeBasePrice = 1,
		UpgradePriceGrowth = 2.5,
		UpgradeDistance = 6,
		XPRepsStart = 20,
		XPRepsEnd = 38,
		XPEarlyRepsBoost = 20,
		XPStarterMultiplier = 0.025,
		XPEarlyMultiplier = 0.12,
		XPEarlyLevel = 30,
		XPSecondMultiplier = 0.55,
		XPSecondLevel = 60,
		XPEarlyBlendEndLevel = 100,
		XPLateMultiplier = 2.1,
		XPLateBlendStartLevel = 30,
		XPLateBlendEndLevel = 100,
		AutosaveInterval = 30,
		LeaseSeconds = 120,
		DataStoreName = "TrainingProgress_v1",
	}
	GameData.Throw = {
		AreaName = "ThrowArea",
		BoundaryName = "ThrowLaneBarrier",
		DiceFolderName = "Dice",
		DiceName = "Dice",
		StartingStrength = 0,
		BaseDistance = 0,
		DistancePerStrength = 1,
		MaxDistance = 16619,
		WindupTime = 0.42,
		AnimationId = "rbxassetid://110291033690660",
		AnimationFPS = 60,
		AnimationHoldFrame = 1,
		AnimationReleaseFrame = 64,
		AnimationReleaseTimeout = 8,
		AnimationStartDelay = 0.6533333333333333,
		MeterPeriod = 0.9615384615384615,
		MeterSpeedBias = 0.3,
		TimingLatencyAllowance = 0.25,
		ReleaseTime = 0.16,
		MinFlightTime = 0.688259109311741,
		MaxFlightTime = 4.858299595141701,
		ResultHoldTime = 0.5,
		TransitionTime = 0.5,
		TransitionTimeout = 12,
		SpinSpeedMultiplier = 1.15,
		ArcHeightRatio = 0.084,
		MinArcHeight = 2.8,
		MaxArcHeight = 44.8,
		EntryToThrowDelay = 1,
	}
	GameData.PowerSelection = {
		MinSelection = 18,
		MaxStrength = 16623,
		BasePower = 18,
	}
	GameData.RarityOrder = {
		"Common",
		"Uncommon",
		"Rare",
		"Epic",
		"Legendary",
		"Mythic",
		"Divine",
		"Cosmic",
		"Inferno",
		"Celestial",
		"Eternal",
		"Spectral",
		"Primordial",
	}
	GameData.Zones = {
		{ id = "NinjaZone", name = "Ninja", order = 1 },
		{ id = "PirateZone", name = "Pirate", order = 2 },
		{ id = "SoulZone", name = "Soul", order = 3 },
		{ id = "SlayerZone", name = "Slayer", order = 4 },
		{ id = "FairyZone", name = "Fairy", order = 5 },
		{ id = "DragonZone", name = "Dragon", order = 6 },
		{ id = "PunchZone", name = "Punch", order = 7 },
		{ id = "ChainsawZone", name = "Chainsaw", order = 8 },
		{ id = "SorcererZone", name = "Sorcerer", order = 9 },
		{ id = "GrailZone", name = "Grail", order = 10 },
		{ id = "GhoulZone", name = "Ghoul", order = 11 },
		{ id = "StandZone", name = "Stand", order = 12 },
		{ id = "EclipseZone", name = "Eclipse", order = 13 },
		{ id = "StrikerZone", name = "Striker", order = 14 },
		{ id = "SinZone", name = "Sin", order = 15 },
		{ id = "ShadowZone", name = "Shadow", order = 16 },
		{ id = "GrimoireZone", name = "Grimoire", order = 17 },
		{ id = "DanZone", name = "Dan", order = 18 },
		{ id = "TitanZone", name = "Titan", order = 19 },
		{ id = "HunterZone", name = "Hunter", order = 20 },
		{ id = "FireZone", name = "Fire", order = 21 },
		{ id = "HeroZone", name = "Hero", order = 22 },
	}
	GameData.Tower = {
		Version = 7,
		TeamSize = 4,
		EnemiesPerFloor = 1,
		AttackSeconds = 1.75,
		CounterAttackDelay = 0.78,
		CardRetreatDelay = 0.26,
		ReplacementStartSeconds = 1.04,
		CardExitSeconds = 0.1,
		CardEnterSeconds = 0.12,
		ReplacementPauseSeconds = 1.25,
		AttackPresentationSeconds = 1.14,
		MinFloorSeconds = 0.5,
		MaxFloor = 120,
		MaxItems = 1000000,
		Towers = {
			{ id = "Ninja", name = "Ninja Tower", difficulty = "Easy", zone = "NinjaZone", entryZone = "NinjaZone", targetZone = "PirateZone", progressionZones = { "NinjaZone", "PirateZone" }, rank = 1 },
			{ id = "Pirate", name = "Pirate Tower", difficulty = "Medium", zone = "SoulZone", entryZone = "SoulZone", targetZone = "FairyZone", progressionZones = { "SoulZone", "SlayerZone", "FairyZone" }, rank = 2 },
			{ id = "Soul", name = "Soul Tower", difficulty = "Medium", zone = "DragonZone", entryZone = "DragonZone", targetZone = "PunchZone", progressionZones = { "DragonZone", "PunchZone" }, rank = 3 },
			{ id = "Slayer", name = "Slayer Tower", difficulty = "Medium", zone = "ChainsawZone", entryZone = "ChainsawZone", targetZone = "GrailZone", progressionZones = { "ChainsawZone", "SorcererZone", "GrailZone" }, rank = 4 },
			{ id = "Fairy", name = "Fairy Tower", difficulty = "Hard", zone = "GhoulZone", entryZone = "GhoulZone", targetZone = "StandZone", progressionZones = { "GhoulZone", "StandZone" }, rank = 5 },
			{ id = "Dragon", name = "Dragon Tower", difficulty = "Hard", zone = "EclipseZone", entryZone = "EclipseZone", targetZone = "SinZone", progressionZones = { "EclipseZone", "StrikerZone", "SinZone" }, rank = 6 },
			{ id = "Punch", name = "Punch Tower", difficulty = "Hard", zone = "ShadowZone", entryZone = "ShadowZone", targetZone = "GrimoireZone", progressionZones = { "ShadowZone", "GrimoireZone" }, rank = 7 },
			{ id = "Chainsaw", name = "Chainsaw Tower", difficulty = "Extreme", zone = "DanZone", entryZone = "DanZone", targetZone = "TitanZone", progressionZones = { "DanZone", "TitanZone" }, rank = 8 },
			{ id = "Sorcerer", name = "Sorcerer Tower", difficulty = "Extreme", zone = "HunterZone", entryZone = "HunterZone", targetZone = "HeroZone", progressionZones = { "HunterZone", "FireZone", "HeroZone" }, rank = 9 },
		},
		EnemyMultipliers = {
			Dragon = { health = 2, damage = 1.25 },
			Punch = { health = 2, damage = 1.25 },
			Chainsaw = { health = 2, damage = 1.25 },
			Sorcerer = { health = 2, damage = 1.25 },
		},
	}
	GameData.Dice = {
		{ id = "dice_01", name = "Classic", price = "Free" },
		{ id = "dice_02", name = "Bronze", price = "$10" },
		{ id = "dice_21", name = "Bamboo", price = "$150" },
		{ id = "dice_22", name = "Sandstorm", price = "$500" },
		{ id = "dice_23", name = "Honeycomb", price = "$5K" },
		{ id = "dice_24", name = "Coral", price = "$25K" },
		{ id = "dice_25", name = "Autumn", price = "$500K" },
		{ id = "dice_26", name = "Candy", price = "$12M" },
		{ id = "dice_27", name = "Mercury", price = "$60M" },
		{ id = "dice_03", name = "Golden", price = "$650M" },
		{ id = "dice_05", name = "Emerald", price = "$3.2B" },
		{ id = "dice_28", name = "Ruby", price = "$30B" },
		{ id = "dice_04", name = "Sapphire", price = "$150B" },
		{ id = "dice_29", name = "Ocean", price = "$1.3T" },
		{ id = "dice_30", name = "Sakura", price = "$6.8T" },
		{ id = "dice_06", name = "Frost", price = "$57T" },
		{ id = "dice_13", name = "Diamond", price = "$1.5Qa" },
		{ id = "dice_31", name = "Steampunk", price = "$50Qa" },
		{ id = "dice_08", name = "Venom", price = "$120Qa" },
		{ id = "dice_12", name = "Obsidian", price = "$4Qi" },
		{ id = "dice_09", name = "Thunder", price = "$18Qi" },
		{ id = "dice_32", name = "Runic", price = "$120Qi" },
		{ id = "dice_11", name = "Arcane", price = "$700Qi" },
		{ id = "dice_33", name = "Spirit", price = "$4Sx" },
		{ id = "dice_34", name = "Dream", price = "$27Sx" },
		{ id = "dice_07", name = "Inferno", price = "$450Sx" },
		{ id = "dice_10", name = "Dragon", price = "$1.4Sp" },
		{ id = "dice_35", name = "Aurora", price = "$3.5Sp" },
		{ id = "dice_36", name = "Vortex", price = "$2.5Oc" },
		{ id = "dice_37", name = "Phoenix", price = "$28Oc" },
		{ id = "dice_38", name = "Solar", price = "$250Oc" },
		{ id = "dice_39", name = "Meteor", price = "$750No" },
		{ id = "dice_40", name = "Abyss", price = "$8.5Dc" },
		{ id = "dice_41", name = "Eclipse", price = "$75Dc" },
		{ id = "dice_16", name = "Celestial", price = "$18Ud" },
		{ id = "dice_14", name = "Prismatic", price = "$200Ud" },
		{ id = "dice_17", name = "Galaxy", price = "$1.8Dd" },
		{ id = "dice_15", name = "Glitch", price = "$1.2Td" },
		{ id = "dice_18", name = "Chronos", price = "$20Td" },
		{ id = "dice_19", name = "Eternity", price = "$400Td" },
		{ id = "dice_20", name = "Infinity", price = "$9Qad" },
		{ id = "dice_42", name = "Singularity", price = "" },
		{ id = "dice_43", name = "Supernova", price = "" },
		{ id = "dice_44", name = "Empyrean", price = "" },
		{ id = "dice_45", name = "Genesis", price = "" },
		{ id = "dice_46", name = "Nebula", price = "" },
		{ id = "dice_47", name = "BloodMoon", price = "" },
		{ id = "dice_48", name = "Seraph", price = "" },
		{ id = "dice_49", name = "Antimatter", price = "" },
	}
	GameData.PenUpgrade = {
		MaxCapacity = 20,
		CapacityStep = 2,
		SignName = "PenUpgradeSign",
		FenceNames = {
			{ tier = 20, name = "FenceTier03Diamond" },
			{ tier = 16, name = "FenceTier02Gold" },
			{ tier = 12, name = "FenceTier01Timber" },
		},
	}
	GameData.Drops = {
		FaceWeights = { 45, 25, 15, 9, 5, 1 },
		EdgeOpacity = 0.32,
		EdgeWidth = 0.24,
		MaxMisses = 8,
	}
	GameData.Animations = {
		Roll = {
			category = "Reveal",
			completionRemote = "ThrowEvent",
			completionArgument = "SkipRoll",
			source = "Players.dodol159.PlayerScripts.Client.ThrowController requestSkip",
		},
		Reveal = {
			category = "Reveal",
			completionRemote = "ThrowEvent",
			completionArgument = "Skip",
			source = "Players.dodol159.PlayerScripts.Client.ThrowController requestSkip",
		},
	}
	GameData.Throwing = {
		AreaName = "ThrowArea",
		PadName = "ThrowArea",
		PadPath = "Workspace.ThrowArea",
		ZoneMathPath = "ReplicatedStorage.Shared.ZoneMath",
		MaxPower = 16623,
		MinPower = 18,
		MinInterval = 1,
		Cooldown = 1,
		Targets = {
			{ action = "RequestEntry", args = 0 },
			{ action = "EnterCovered", args = 1 },
			{ action = "Throw", args = 2 },
			{ action = "Released", args = 1 },
			{ action = "ResultShown", args = 1 },
			{ action = "Skip", args = 1 },
			{ action = "ReturnCovered", args = 1 },
			{ action = "ReturnArrived", args = 1 },
		},
		Pads = {},
	}
	GameData.Inferred = {
		PadRequirementSource = "ZonePowerTargets from ReferenceBalance only covers PirateZone to GrailZone, other zones have no verified power requirement",
		PenUpgradeCall = "PenUpgradeEvent is fired as FireServer(signModel, equipLimit) from PenUpgradeController, verified in the client files",
		WorldTwoZones = "World 2 zone list is generated at runtime from WorldTwo (Dive, Tomb, Market, Steel, Veil) and PostTitanContent (Hunter, Fire, Hero), only the zone ids are captured here",
		ThrowAreaRoot = "In World 2 the ThrowArea lives under the 'World 2 Lobby' model, WorldTwo.root decides between that folder and Workspace",
	}
	GameData.WorldTwo = {
		Lobby = "World 2 Lobby",
		Zones = { "DiveZone", "TombZone", "MarketZone", "SteelZone", "VeilZone" },
	}
	GameData.LiveZones = nil

	for _, zone in ipairs(GameData.Zones) do
		local requirement = GameData.Balance.ZonePowerTargets[zone.id]
		table.insert(GameData.Throwing.Pads, {
			zoneId = zone.id,
			name = zone.name,
			order = zone.order,
			minPower = requirement,
			requirementVerified = requirement ~= nil,
		})
	end
	for _, zoneId in ipairs(GameData.WorldTwo.Zones) do
		table.insert(GameData.Throwing.Pads, {
			zoneId = zoneId,
			name = (zoneId:gsub("Zone$", "")),
			order = #GameData.Throwing.Pads + 1,
			minPower = nil,
			requirementVerified = false,
		})
	end

	local RemoteSchema = {
		Throw = { path = "ThrowEvent", kind = "RemoteEvent", minInterval = 0.3, status = "verified", params = {
			{ name = "action", type = "string", values = { "RequestEntry", "EnterCovered", "Throw", "Released", "ResultShown", "Skip", "SkipRoll", "ReturnCovered", "ReturnArrived", "Cancel", "ThrowAgain", "UseLucky", "StudioRestartThrow", "Sync" } },
			{ name = "throwId", type = "number" },
			{ name = "pressedAt", type = "number" },
		} },
		HudTravel = { path = "HudTravelEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "destination", type = "string", values = { "Throw" } },
		} },
		PlayerData = { path = "PlayerDataEvent", kind = "RemoteEvent", minInterval = 0.5, status = "verified", params = {
			{ name = "action", type = "string", values = { "EquipBest", "SetUnitEquipped", "MarkUnitsSeen", "SetThrowPower", "OnlineIncome" } },
			{ name = "value", type = "any" },
			{ name = "sequence", type = "number" },
		} },
		Notification = { path = "NotificationEvent", kind = "RemoteEvent", minInterval = 0.2, status = "verified", params = {
			{ name = "message", type = "string" },
			{ name = "clickable", type = "boolean" },
			{ name = "actionId", type = "string" },
		} },
		UnitBackpack = { path = "UnitBackpackEvent", kind = "RemoteEvent", minInterval = 0.5, status = "verified", params = {
			{ name = "action", type = "string", values = { "AutoPlace", "Hold", "Select", "Place" } },
			{ name = "receipt", type = "string" },
			{ name = "x", type = "number" },
			{ name = "y", type = "number" },
			{ name = "z", type = "number" },
		} },
		UnitSell = { path = "UnitSellEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "SellAll", "SellFromUnits" } },
			{ name = "unitName", type = "string" },
			{ name = "saleId", type = "string" },
			{ name = "unitNames", type = "table" },
		} },
		UnitMerge = { path = "UnitMergeEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "Merge" } },
			{ name = "receipts", type = "table" },
			{ name = "attempt", type = "number" },
		} },
		UnitGrade = { path = "UnitGradeEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "Roll", "Settings" } },
			{ name = "unitName", type = "string" },
			{ name = "payload", type = "table" },
		} },
		Training = { path = "TrainingEvent", kind = "RemoteEvent", minInterval = 0.4, status = "verified", params = {
			{ name = "action", type = "string", values = { "Covered", "Bonus", "Cancel", "Stop", "StopCovered", "Sync" } },
			{ name = "trainingId", type = "number" },
			{ name = "rep", type = "number" },
		} },
		TrainingUpgrade = { path = "TrainingUpgradeEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "bar", type = "Instance" },
			{ name = "tier", type = "number" },
		} },
		UpgradeSuggestion = { path = "UpgradeSuggestionEvent", kind = "RemoteEvent", minInterval = 2, status = "verified", params = {
			{ name = "kind", type = "string", values = { "Bar", "Dice", "Base" } },
			{ name = "target", type = "any" },
		} },
		Tower = { path = "TowerEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "Snapshot", "Start", "Stop", "Auto", "Trait", "TraitSettings", "Claim", "Buy", "Potion" } },
			{ name = "towerId", type = "string" },
			{ name = "payload", type = "any" },
		} },
		DiceShop = { path = "DiceShopEvent", kind = "RemoteEvent", minInterval = 1.5, status = "verified", params = {
			{ name = "diceId", type = "string" },
		} },
		AutoThrow = { path = "AutoThrowEvent", kind = "RemoteEvent", minInterval = 1.5, status = "verified", params = {
			{ name = "action", type = "string", values = { "Start", "Stop", "Target", "Pause", "Purchase", "ClaimThrows" } },
			{ name = "value", type = "any" },
		} },
		AnalyticsView = { path = "AnalyticsViewEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "view", type = "string" },
			{ name = "target", type = "any" },
		} },
		IndexClaim = { path = "IndexClaimEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "ClaimOne", "ClaimAll" } },
			{ name = "unitId", type = "string" },
		} },
		DailyReward = { path = "DailyRewardEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "Claim" } },
			{ name = "claims", type = "table" },
		} },
		PenUpgrade = { path = "PenUpgradeEvent", kind = "RemoteEvent", minInterval = 2, status = "verified", params = {
			{ name = "signModel", type = "Instance" },
			{ name = "equipLimit", type = "number" },
		} },
		PlayerSettings = { path = "PlayerSettingsEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "key", type = "string" },
			{ name = "value", type = "any" },
		} },
		Shop = { path = "ShopEvent", kind = "RemoteEvent", minInterval = 1.5, status = "verified", params = {
			{ name = "action", type = "string" },
			{ name = "value", type = "any" },
		} },
		ShopCommerce = { path = "ShopCommerceEvent", kind = "RemoteEvent", minInterval = 1.5, status = "verified", params = {
			{ name = "action", type = "string", values = { "Purchase" } },
			{ name = "productId", type = "string" },
		} },
		SpecialDice = { path = "SpecialDiceEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string", values = { "Finished" } },
			{ name = "openingId", type = "string" },
		} },
		MergeBox = { path = "MergeBoxEvent", kind = "RemoteEvent", minInterval = 1, status = "verified", params = {
			{ name = "action", type = "string" },
			{ name = "value", type = "any" },
		} },
		CodeRedeem = { path = "CodeRedeemEvent", kind = "RemoteEvent", minInterval = 3, status = "verified", params = {
			{ name = "action", type = "string", values = { "Redeem" } },
			{ name = "code", type = "string" },
		} },
		WinterShop = { path = "WinterShopEvent", kind = "RemoteEvent", minInterval = 1.5, status = "verified", params = {
			{ name = "action", type = "string", values = { "Lucky", "Boost" } },
			{ name = "value", type = "any" },
		} },
		LuckyThrow = { path = "LuckyThrowEvent", kind = "RemoteEvent", minInterval = 2, status = "verified", params = {
			{ name = "action", type = "string", values = { "Purchase" } },
		} },
	}

	local function resolveRemotes()
		local found = 0
		local missingNames = {}
		for key, schema in pairs(RemoteSchema) do
			local remote = ReplicatedStorage:FindFirstChild(schema.path)
			if remote ~= nil and (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") or remote:IsA("UnreliableRemoteEvent")) then
				remoteCache[key] = remote
				found = found + 1
			else
				table.insert(missingNames, schema.path)
			end
		end
		return found, missingNames
	end

	gate = function(key, ...)
		local schema = RemoteSchema[key]
		if schema == nil then
			return false, nil
		end
		local remote = remoteCache[key]
		if remote == nil then
			return false, nil
		end
		local first = ...
		local limitKey = key
		if type(first) == "string" then
			limitKey = key .. ":" .. first
		end
		local now = os.clock()
		local minInterval = schema.minInterval or 0.1
		if lastFire[limitKey] ~= nil and (now - lastFire[limitKey]) < minInterval then
			return false, nil
		end
		lastFire[limitKey] = now
		return fire(remote, ...)
	end

	sendOnce = function(name, ...)
		local id = throwState.id
		if id == nil then
			return false
		end
		local key = tostring(id) .. ":" .. name
		if throwState.sent[key] then
			return false
		end
		throwState.sent[key] = true
		local ok = gate("Throw", name, id, ...)
		if not ok then
			throwState.sent[key] = nil
		end
		return ok
	end

	local function currentPower()
		local value = LocalPlayer and LocalPlayer:GetAttribute("ThrowStrength")
		if type(value) == "number" then
			return value
		end
		return GameData.Throw.StartingStrength
	end

	local function bestPad()
		local power = currentPower()
		local best = nil
		for _, pad in ipairs(GameData.Throwing.Pads) do
			if pad.minPower ~= nil and pad.minPower <= power then
				best = pad
			end
		end
		if best == nil then
			best = GameData.Throwing.Pads[1]
		end
		return best
	end

	local function rarityRank(name)
		for index, value in ipairs(GameData.RarityOrder) do
			if value == name then
				return index
			end
		end
		return nil
	end

	local function inThrowArea(area, root, humanoid)
		if area == nil or not area:IsA("BasePart") then
			return false
		end
		if root == nil or humanoid == nil then
			return false
		end
		local localPosition = area.CFrame:PointToObjectSpace(root.Position)
		local half = area.Size / 2
		if math.abs(localPosition.X) > half.X then
			return false
		end
		if math.abs(localPosition.Z) > half.Z then
			return false
		end
		if localPosition.Y < -half.Y - 1 then
			return false
		end
		local jumpAllowance = 8
		if humanoid.UseJumpPower then
			jumpAllowance = humanoid.JumpPower ^ 2 / (math.max(Workspace.Gravity, 1) * 2)
		else
			jumpAllowance = humanoid.JumpHeight
		end
		local legHeight = 0
		if humanoid.RigType == Enum.HumanoidRigType.R6 then
			local leg = root.Parent and root.Parent:FindFirstChild("Left Leg")
			if leg ~= nil and leg:IsA("BasePart") then
				legHeight = leg.Size.Y
			end
		end
		local verticalAllowance = humanoid.HipHeight + root.Size.Y / 2 + legHeight + math.max(8, jumpAllowance) + 0.5
		if localPosition.Y > half.Y + verticalAllowance then
			return false
		end
		return true
	end

	local function findTrainingBar()
		return findOwned(GameData.Training.ModelName, "Model")
	end

	local function ownedReceipts()
		local receipts = {}
		local folder = LocalPlayer and LocalPlayer:FindFirstChild("Units")
		if folder == nil then
			return receipts
		end
		for _, child in ipairs(folder:GetChildren()) do
			local receipt = child:GetAttribute("UnitReceipt")
			if typeof(receipt) == "string" then
				table.insert(receipts, receipt)
			end
		end
		return receipts
	end

	local function towerRoster()
		local entries = {}
		if type(towerState.roster) == "table" then
			for _, entry in ipairs(towerState.roster) do
				if type(entry) == "table" and typeof(entry.receipt) == "string" then
					table.insert(entries, entry)
				end
			end
		end
		table.sort(entries, function(left, right)
			return (tonumber(left.damage) or 0) > (tonumber(right.damage) or 0)
		end)
		local receipts = {}
		for index = 1, math.min(GameData.Tower.TeamSize, #entries) do
			table.insert(receipts, entries[index].receipt)
		end
		if #receipts == 0 then
			local fallback = ownedReceipts()
			for index = 1, math.min(GameData.Tower.TeamSize, #fallback) do
				table.insert(receipts, fallback[index])
			end
		end
		return receipts
	end

	local function waitMoveFinished(humanoid, timeout)
		local done = false
		local reached = false
		local connection = humanoid.MoveToFinished:Connect(function(result)
			reached = result
			done = true
		end)
		local deadline = os.clock() + timeout
		while not done and os.clock() < deadline do
			if movement.cancelled then
				break
			end
			task.wait(0.05)
		end
		connection:Disconnect()
		return done and reached
	end

	local function moveTo(position, options)
		options = options or {}
		local method = options.method
		if method == nil then
			method = FarmState.selections.MovementMethod or "Click To Move"
		end
		if options.force ~= nil then
			method = options.force
		end
		local char, humanoid, root = getCharacter()
		if char == nil or root == nil or typeof(position) ~= "Vector3" then
			return false
		end
		local arriveDistance = FarmState.numbers.ArrivalDistance or 6
		local timeout = FarmState.numbers.MoveTimeout or 15
		local arrived = false
		if method == "Teleport" then
			root.CFrame = CFrame.new(position)
			arrived = true
		elseif method == "Tween" then
			local speed = math.max(1, humanoid.WalkSpeed or 1)
			speed = speed * (FarmState.numbers.TweenSpeedMultiplier or 1)
			local distance = (root.Position - position).Magnitude
			local duration = math.max(0.05, distance / speed)
			if movement.tween ~= nil then
				pcall(function()
					movement.tween:Cancel()
					movement.tween:Destroy()
				end)
			end
			local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
			movement.tween = tween
			tween:Play()
			local started = os.clock()
			while tween.PlaybackState == Enum.PlaybackState.Playing and (os.clock() - started) < timeout do
				if movement.cancelled or getCharacter() == nil then
					tween:Cancel()
					break
				end
				task.wait(0.05)
			end
			arrived = (root.Position - position).Magnitude <= math.max(arriveDistance, 3)
		else
			local deadline = os.clock() + timeout
			local path = nil
			if FarmState.flags.UsePathfinding then
				local created = PathfindingService:CreatePath({
					AgentRadius = 2,
					AgentHeight = 5,
					AgentCanJump = true,
					AgentCanClimb = true,
					WaypointSpacing = 6,
				})
				pcall(function()
					created:ComputeAsync(root.Position, position)
				end)
				if created.Status == Enum.PathStatus.Success then
					path = created
				end
			end
			if path ~= nil then
				for _, waypoint in ipairs(path:GetWaypoints()) do
					if waypoint.Action == Enum.PathWaypointAction.Jump then
						humanoid.Jump = true
					end
					humanoid:MoveTo(waypoint.Position)
					local reached = waitMoveFinished(humanoid, 3)
					if not reached then
						break
					end
					if movement.cancelled then
						break
					end
				end
			else
				humanoid:MoveTo(position)
			end
			local nextIssue = 0
			while (root.Position - position).Magnitude > arriveDistance and os.clock() < deadline do
				if movement.cancelled or getCharacter() == nil then
					break
				end
				if os.clock() >= nextIssue then
					humanoid:MoveTo(position)
					nextIssue = os.clock() + 1.5
				end
				task.wait(0.1)
			end
			arrived = (root.Position - position).Magnitude <= arriveDistance
			if not arrived and not movement.cancelled and getCharacter() ~= nil then
				return moveTo(position, { force = "Tween" })
			end
		end
		if arrived and (method == "Teleport" or method == "Tween") then
			local waited = 0
			while waited < PostMoveDelay do
				if movement.cancelled or getCharacter() == nil then
					break
				end
				task.wait(0.1)
				waited = waited + 0.1
			end
		end
		return arrived
	end

	local function travelToThrow()
		if remoteCache.HudTravel == nil then
			return false
		end
		travelState.arrived = false
		local sent = gate("HudTravel", "Throw")
		if not sent then
			return false
		end
		if not waitUntil(function()
			return travelState.arrived
		end, 4) then
			return false
		end
		task.wait(0.5)
		return true
	end

	local function submitJob(job)
		table.insert(sequencer.queue, job)
	end

	local function removeJobs(owner)
		for index = #sequencer.queue, 1, -1 do
			if sequencer.queue[index].owner == owner then
				table.remove(sequencer.queue, index)
			end
		end
	end

	local function clearQueue()
		table.clear(sequencer.queue)
	end

	local actions = {}
	local actionIndex = 0

	local function registerAction(action)
		table.insert(actions, action)
	end

	setLoop("ActionSequencer", function()
		return true
	end, function()
		return 0.1
	end, function()
		if sequencer.running then
			return
		end
		if #sequencer.queue == 0 then
			return
		end
		table.sort(sequencer.queue, function(left, right)
			return (left.priority or 2) < (right.priority or 2)
		end)
		local job = table.remove(sequencer.queue, 1)
		sequencer.running = true
		sequencer.current = job
		FarmState.action = tostring(job.owner)
		FarmState.status = "Running"
		local ok, err = pcall(job.run)
		if not ok then
			notifyOnce("job:" .. tostring(job.owner), "Action " .. tostring(job.owner) .. " failed: " .. tostring(err))
		end
		sequencer.running = false
		sequencer.current = nil
		FarmState.status = "Idle"
		FarmState.action = "None"
		if not job.urgent then
			task.wait(ActionDelay)
		end
	end)

	setLoop("FarmOrchestrator", function()
		return true
	end, function()
		return 0.35
	end, function()
		if sequencer.running then
			return
		end
		if #actions == 0 then
			return
		end
		actionIndex = actionIndex + 1
		if actionIndex > #actions then
			actionIndex = 1
		end
		for offset = 1, #actions do
			local index = ((actionIndex + offset - 2) % #actions) + 1
			local action = actions[index]
			if FarmState.flags[action.name] then
				local ok, canRun = pcall(action.canRun)
				if ok and canRun then
					local busy = false
					for _, job in ipairs(sequencer.queue) do
						if job.owner == action.name then
							busy = true
							break
						end
					end
					if sequencer.current ~= nil and sequencer.current.owner == action.name then
						busy = true
					end
					if not busy then
						submitJob({
							owner = action.name,
							priority = action.priority or 2,
							run = action.run,
						})
					end
				end
			end
		end
	end)

	onCleanup(function()
		local humanoid = characterState.humanoid
		if characterState.modified and humanoid ~= nil and humanoid.Parent ~= nil and characterState.base ~= nil then
			humanoid.WalkSpeed = characterState.base
		end
		characterState.humanoid = nil
		characterState.base = nil
		characterState.modified = false
	end)

	local function applyWalkSpeed()
		local _, humanoid = getCharacter()
		if humanoid == nil then
			return
		end
		local multiplier = FarmState.numbers.WalkSpeedMultiplier or 1
		if characterState.humanoid ~= humanoid then
			characterState.humanoid = humanoid
			characterState.base = humanoid.WalkSpeed
			characterState.modified = false
		end
		if multiplier == 1 then
			if characterState.modified then
				humanoid.WalkSpeed = characterState.base
				characterState.modified = false
			end
			return
		end
		if not characterState.modified then
			characterState.base = humanoid.WalkSpeed
			characterState.modified = true
		end
		humanoid.WalkSpeed = characterState.base * multiplier
	end

	setLoop("CharacterController", function()
		return true
	end, function()
		return 0.5
	end, function()
		applyWalkSpeed()
	end)

	local setThrowPowerSequence = 0

	local function resetThrowFlags()
		throwState.rollSeek = false
		throwState.revealSeek = false
		throwState.resultSeen = false
		throwState.prepareReturn = false
		throwState.sent = {}
	end

	local function runReveal()
		local timing = throwState.timing
		local skipRoll = FarmState.AnimSkip.SkipRoll
		local skipReveal = FarmState.AnimSkip.SkipReveal
		if type(timing) == "table" and type(timing.startAt) == "number" then
			local last = timing.lastStep or 0
			if skipRoll and not throwState.resultSeen then
				waitServerTime(timing.startAt - last + 0.3, 12)
				if not throwState.rollSeek and not throwState.resultSeen then
					sendOnce("SkipRoll")
					waitUntil(function()
						return throwState.rollSeek
					end, 3)
				end
			end
			if skipReveal then
				waitServerTime(timing.startAt, 12)
				if not throwState.revealSeek and not throwState.resultSeen then
					sendOnce("Skip")
					waitUntil(function()
						return throwState.revealSeek
					end, 3)
				end
				task.wait(0.5)
			else
				waitServerTime(timing.startAt + last + 3.8, 25)
			end
		else
			task.wait(8)
		end
		if not throwState.resultSeen then
			sendOnce("ResultShown")
			waitUntil(function()
				return throwState.resultSeen
			end, 3)
		end
		if not throwState.prepareReturn then
			waitUntil(function()
				return throwState.prepareReturn
			end, 2)
		end
		if not throwState.prepareReturn then
			sendOnce("Skip")
			waitUntil(function()
				return throwState.prepareReturn
			end, 3)
		end
	end

	local function performThrowJob()
		throwState.lastJob = os.clock()
		throwState.phase = "Travel"
		local char, humanoid, root = getCharacter()
		if char == nil then
			throwState.phase = "Idle"
			return false
		end
		local area = findThrowArea()
		if area == nil then
			notifyOnce("throw:area", "Throw area not found")
			throwState.phase = "Idle"
			return false
		end
		if not inThrowArea(area, root, humanoid) then
			local traveled = false
			if FarmState.flags.TeleportToThrowPad then
				traveled = travelToThrow()
			end
			if not traveled then
				moveTo(area.Position, { force = FarmState.flags.TeleportToThrowPad and "Teleport" or nil })
			end
			local deadline = os.clock() + 6
			while alive and os.clock() < deadline do
				char, humanoid, root = getCharacter()
				if char == nil then
					throwState.phase = "Idle"
					return false
				end
				if inThrowArea(area, root, humanoid) then
					break
				end
				moveTo(area.Position, { force = FarmState.flags.TeleportToThrowPad and "Teleport" or nil })
				task.wait(0.25)
			end
		end
		char = getCharacter()
		if char == nil then
			throwState.phase = "Idle"
			return false
		end
		if typeof(LocalPlayer:GetAttribute("EquippedDiceId")) ~= "string" then
			notifyOnce("throw:dice", "EquippedDiceId attribute missing, continuing anyway")
		end
		if LocalPlayer:GetAttribute("TrainingActive") == true or char:GetAttribute("ThrowHidden") == true then
			throwState.phase = "Idle"
			return false
		end
		if FarmState.flags.MaxPowerThrow then
			local maxPower = currentPower()
			setThrowPowerSequence = setThrowPowerSequence + 1
			gate("PlayerData", "SetThrowPower", { power = maxPower, useMaximum = true }, setThrowPowerSequence)
		end
		throwState.id = nil
		throwState.entered = false
		throwState.launched = false
		throwState.returned = false
		throwState.receipt = nil
		throwState.timing = nil
		resetThrowFlags()
		throwState.phase = "Entry"
		if not gate("Throw", "RequestEntry") then
			throwState.phase = "Idle"
			return false
		end
		local entered = waitUntil(function()
			return throwState.entered and throwState.id ~= nil
		end, 10)
		if not entered then
			throwState.phase = "Idle"
			return false
		end
		sendOnce("EnterCovered")
		throwState.phase = "Windup"
		task.wait(GameData.Throw.EntryToThrowDelay)
		if throwState.id == nil then
			throwState.phase = "Idle"
			return false
		end
		throwState.phase = "Throw"
		local thrown = sendOnce("Throw", Workspace:GetServerTimeNow())
		if not thrown then
			task.wait(0.4)
			thrown = sendOnce("Throw", Workspace:GetServerTimeNow())
		end
		if not thrown then
			throwState.phase = "Idle"
			return false
		end
		local launched = waitUntil(function()
			return throwState.launched
		end, 12)
		if not launched then
			throwState.phase = "Idle"
			return false
		end
		local receipt = throwState.receipt
		throwState.phase = "Reveal"
		runReveal()
		throwState.phase = "Return"
		waitUntil(function()
			return throwState.returned
		end, 25)
		waitUntil(function()
			return throwState.id == nil
		end, 4)
		if throwState.returned and FarmState.flags.AutoPlaceUnits and receipt ~= nil then
			gate("UnitBackpack", "AutoPlace", receipt)
		end
		throwState.phase = "Idle"
		return throwState.returned
	end

	local function performTrainingJob()
		if LocalPlayer:GetAttribute("TrainingActive") == true then
			return false
		end
		local bar = findTrainingBar()
		if bar == nil then
			return false
		end
		local char, humanoid, root = getCharacter()
		if char == nil then
			return false
		end
		local grip = bar:FindFirstChild("ActivePullUpBar", true)
		local target = root.Position
		if grip ~= nil then
			local part = grip:FindFirstChild("TrainingGrip")
			if part ~= nil and part:IsA("BasePart") then
				target = part.Position
			end
		end
		local area = bar:FindFirstChild("Area", true)
		if area ~= nil and area:IsA("BasePart") then
			target = area.Position
		end
		local trainingMethod = FarmState.selections.MovementMethod == "Teleport" and "Teleport" or nil
		moveTo(target, { force = trainingMethod })
		local entered = waitUntil(function()
			return trainingState.id ~= nil
		end, 8)
		if not entered then
			return false
		end
		local covered = gate("Training", "Covered", trainingState.id)
		if not covered then
			return false
		end
		trainingState.covered = true
		return true
	end

	local function performTowerJob()
		local towerId = FarmState.selections.Tower
		if typeof(towerId) ~= "string" then
			return false
		end
		local roster = towerRoster()
		if #roster == 0 then
			notifyOnce("tower:roster", "No owned unit receipts found for the tower roster")
			return false
		end
		local started = gate("Tower", "Start", towerId, roster)
		if not started then
			return false
		end
		gate("Tower", "Auto", true)
		return true
	end

	registerAction({
		name = "AutoTrain",
		priority = 3,
		canRun = function()
			if remoteCache.Training == nil then
				return false
			end
			if getCharacter() == nil then
				return false
			end
			if LocalPlayer:GetAttribute("TrainingActive") == true then
				return false
			end
			if os.clock() < trainingState.pauseUntil then
				return false
			end
			return true
		end,
		run = function()
			return performTrainingJob()
		end,
	})

	registerAction({
		name = "AutoThrow",
		priority = 2,
		canRun = function()
			if remoteCache.Throw == nil then
				return false
			end
			if getCharacter() == nil then
				return false
			end
			if LocalPlayer:GetAttribute("TrainingActive") == true then
				return false
			end
			if throwState.id ~= nil and not throwState.returned then
				return false
			end
			local interval = FarmState.numbers.ThrowInterval or GameData.Throwing.MinInterval
			if os.clock() - throwState.lastJob < interval then
				return false
			end
			return true
		end,
		run = function()
			return performThrowJob()
		end,
	})

	registerAction({
		name = "AutoTower",
		priority = 4,
		canRun = function()
			if remoteCache.Tower == nil then
				return false
			end
			if getCharacter() == nil then
				return false
			end
			if towerState.data ~= nil and towerState.data.run ~= nil then
				return false
			end
			return true
		end,
		run = function()
			return performTowerJob()
		end,
	})

	local function setupListeners()
		local throwRemote = remoteCache.Throw
		if throwRemote ~= nil then
			track(throwRemote.OnClientEvent:Connect(function(action, first, second)
				if action == "Enter" then
					throwState.id = first
					throwState.entered = true
					resetThrowFlags()
				elseif action == "Rated" then
					throwState.rated = true
				elseif action == "Launch" then
					throwState.launched = true
					if type(second) == "table" then
						local reveal = second.reveal
						if type(reveal) == "table" then
							throwState.lastReveal = reveal
						end
						if typeof(second.receiptId) == "string" then
							throwState.receipt = second.receiptId
							if type(reveal) == "table" then
								ownedUnits[second.receiptId] = {
									rarity = reveal.rarity,
									unitId = reveal.unitId,
									strength = second.strength,
									income = reveal.incomePerSecond,
								}
							end
						end
						throwState.landingZone = second.landingZone
						throwState.landingStage = second.landingStage
						local lastStep = 0
						if type(second.rollSteps) == "table" then
							for _, step in ipairs(second.rollSteps) do
								if type(step) == "table" and type(step.startAt) == "number" and step.startAt > lastStep then
									lastStep = step.startAt
								end
							end
						end
						throwState.timing = {
							releaseAt = second.releaseAt,
							duration = second.duration,
							startAt = type(reveal) == "table" and reveal.startAt or nil,
							lastStep = lastStep,
						}
					end
					sendOnce("Released")
				elseif action == "RollSeek" then
					throwState.rollSeek = true
				elseif action == "RevealSeek" then
					throwState.revealSeek = true
				elseif action == "ResultSeen" then
					throwState.resultSeen = true
				elseif action == "PrepareReturn" then
					throwState.prepareReturn = true
					sendOnce("ReturnCovered")
				elseif action == "Return" then
					throwState.returned = true
					if FarmState.flags.AutoReturnConfirm then
						sendOnce("ReturnArrived")
					end
				elseif action == "End" then
					throwState.id = nil
					throwState.entered = false
					throwState.launched = false
				end
			end))
		end
		local travelRemote = remoteCache.HudTravel
		if travelRemote ~= nil then
			track(travelRemote.OnClientEvent:Connect(function(action)
				if action == "Arrived" then
					travelState.arrived = true
				end
			end))
		end
		local trainingRemote = remoteCache.Training
		if trainingRemote ~= nil then
			track(trainingRemote.OnClientEvent:Connect(function(action, first, second)
				if action == "Enter" then
					trainingState.id = first
					trainingState.covered = false
					trainingState.stopping = false
					trainingState.bonusRep = nil
					trainingState.startedAt = os.clock()
					trainingState.rotating = false
				elseif action == "Start" then
					trainingState.covered = true
					trainingState.reps = trainingState.reps + 1
				elseif action == "Bonus" then
					if typeof(first) == "number" and typeof(second) == "number" then
						trainingState.bonusRep = first
						trainingState.bonusDue = second
					end
				elseif action == "BonusClaimed" then
					trainingState.bonusRep = nil
				elseif action == "Stopping" then
					trainingState.stopping = true
					if trainingState.id ~= nil then
						gate("Training", "StopCovered", trainingState.id)
					end
				elseif action == "End" then
					trainingState.id = nil
					trainingState.covered = false
					trainingState.stopping = false
					trainingState.bonusRep = nil
					trainingState.rotating = false
				end
			end))
		end
		local towerRemote = remoteCache.Tower
		if towerRemote ~= nil then
			track(towerRemote.OnClientEvent:Connect(function(action, payload)
				if action == "State" and type(payload) == "table" then
					towerState.data = payload.data
					towerState.roster = payload.roster
					towerState.auto = payload.auto
				end
			end))
		end
	end

	setLoop("TrainingBonus", function()
		return FarmState.flags.AutoTrain and trainingState.covered and trainingState.id ~= nil and trainingState.bonusRep ~= nil
	end, function()
		return 0.1
	end, function()
		if trainingState.id == nil or trainingState.bonusRep == nil then
			return
		end
		if Workspace:GetServerTimeNow() >= (trainingState.bonusDue or 0) then
			trainingState.bonusRep = nil
			return
		end
		local ok = gate("Training", "Bonus", trainingState.id, trainingState.bonusRep)
		if ok then
			trainingState.bonusRep = nil
		end
	end)

	setLoop("TrainingRotation", function()
		return FarmState.flags.AutoTrain and trainingState.id ~= nil and not trainingState.rotating
	end, function()
		return 1
	end, function()
		if not (FarmState.flags.AutoThrow or FarmState.flags.AutoTower) then
			return
		end
		local duration = FarmState.numbers.TrainDuration or 60
		if os.clock() - trainingState.startedAt < duration then
			return
		end
		trainingState.rotating = true
		trainingState.pauseUntil = os.clock() + (FarmState.numbers.ThrowWindow or 60)
		gate("Training", "Stop", trainingState.id)
	end)

	local function createTab(name)
		if type(Window) ~= "table" then
			return nil
		end
		local tab = nil
		local ok, result = pcall(function()
			return Window:CreateTab({ Name = name })
		end)
		if ok and result ~= nil then
			tab = result
		end
		if tab == nil then
			local okAlt, alt = pcall(function()
				return Window:AddTab(name)
			end)
			if okAlt and alt ~= nil then
				tab = alt
			end
		end
		if tab ~= nil then
			table.insert(Handle.Tabs, tab)
			if Handle.Tab == nil then
				Handle.Tab = tab
			end
		end
		return tab
	end

	local function makeToggle(tab, options)
		local object = tab:CreateToggle(options)
		table.insert(toggleObjects, object)
		return object
	end

	local function makeDropdown(tab, options, onChange)
		local object = tab:CreateDropdown(options)
		local ok, value = pcall(function()
			return object.State()
		end)
		if ok and value ~= nil then
			pcall(onChange, value)
		end
		return object
	end

	local paragraphs = {}
	local statisticsDirty = true
	local leaderstatsFolder = nil

	local function bindStat(child)
		if child:IsA("StringValue") or child:IsA("NumberValue") or child:IsA("IntValue") or child:IsA("BoolValue") then
			table.insert(statConnections, child:GetPropertyChangedSignal("Value"):Connect(function()
				statisticsDirty = true
			end))
		end
	end

	local function setupStatistics()
		task.spawn(function()
			local folder = LocalPlayer:WaitForChild("leaderstats", 30)
			if folder == nil then
				return
			end
			leaderstatsFolder = folder
			table.insert(statConnections, folder.ChildAdded:Connect(function(child)
				bindStat(child)
				statisticsDirty = true
			end))
			table.insert(statConnections, folder.ChildRemoved:Connect(function()
				statisticsDirty = true
			end))
			for _, child in ipairs(folder:GetChildren()) do
				bindStat(child)
			end
			statisticsDirty = true
		end)
		table.insert(statConnections, LocalPlayer.AttributeChanged:Connect(function()
			statisticsDirty = true
		end))
	end

	setLoop("StatisticsRefresh", function()
		return true
	end, function()
		return 0.75
	end, function()
		if not statisticsDirty then
			return
		end
		statisticsDirty = false
		if paragraphs.Leaderstats ~= nil then
			local lines = {}
			if leaderstatsFolder ~= nil then
				local children = leaderstatsFolder:GetChildren()
				table.sort(children, function(left, right)
					return left.Name < right.Name
				end)
				for _, child in ipairs(children) do
					local okValue, value = pcall(function()
						return child.Value
					end)
					if not okValue then
						value = nil
					end
					table.insert(lines, child.Name .. ": " .. formatValue(value))
				end
			end
			if #lines == 0 then
				paragraphs.Leaderstats:SetContent("No data")
			else
				paragraphs.Leaderstats:SetContent(table.concat(lines, "\n"))
			end
		end
		if paragraphs.Attributes ~= nil then
			local attributes = LocalPlayer:GetAttributes()
			local names = {}
			for name in pairs(attributes) do
				table.insert(names, name)
			end
			table.sort(names, function(left, right)
				return left < right
			end)
			local lines = {}
			for _, name in ipairs(names) do
				table.insert(lines, name .. ": " .. formatValue(attributes[name]))
			end
			if #lines == 0 then
				paragraphs.Attributes:SetContent("No data")
			else
				paragraphs.Attributes:SetContent(table.concat(lines, "\n"))
			end
		end
	end)

	local function setupClickDestination()
		local connection = UserInputService.InputBegan:Connect(function(input, processed)
			if not FarmState.flags.ClickDestination then
				return
			end
			if processed then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local camera = Workspace.CurrentCamera
			if camera == nil then
				return
			end
			local ray = nil
			if input.UserInputType == Enum.UserInputType.Touch then
				ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
			else
				local location = UserInputService:GetMouseLocation()
				ray = camera:ViewportPointToRay(location.X, location.Y)
			end
			if ray == nil then
				return
			end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { LocalPlayer.Character }
			local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if result == nil then
				notifyOnce("click:novalid", "No valid destination")
				return
			end
			local char, humanoid, root = getCharacter()
			if char == nil then
				return
			end
			local position = result.Position + Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2 + 0.5, 0)
			if FarmState.flags.ShowDestinationMarker then
				if movement.marker == nil then
					local marker = Instance.new("Part")
					marker.Name = "TADestinationMarker"
					marker.Anchored = true
					marker.CanCollide = false
					marker.CanTouch = false
					marker.CanQuery = false
					marker.Material = Enum.Material.Neon
					marker.Color = Color3.fromRGB(80, 220, 255)
					marker.Shape = Enum.PartType.Ball
					marker.Size = Vector3.new(1.5, 1.5, 1.5)
					marker.Transparency = 0.35
					marker.Parent = Workspace
					movement.marker = marker
				end
				movement.marker.CFrame = CFrame.new(position)
				movement.marker.Transparency = 0.35
			end
			movement.manualJob = {
				owner = "ManualClick",
				priority = 1,
				run = function()
					local moved = moveTo(position)
					if movement.marker ~= nil then
						movement.marker.Transparency = 1
					end
					return moved
				end,
			}
			submitJob(movement.manualJob)
		end)
		track(connection)
	end

	local function setup()
		local found, missingNames = resolveRemotes()
		setupListeners()
		setupStatistics()
		setupClickDestination()
		if remoteCache.Tower ~= nil then
			gate("Tower", "Snapshot")
		end
		local summary = "Remotes resolved: " .. tostring(found) .. " found, " .. tostring(#missingNames) .. " missing"
		if #missingNames > 0 then
			local names = {}
			for index = 1, math.min(3, #missingNames) do
				table.insert(names, missingNames[index])
			end
			summary = summary .. " (" .. table.concat(names, ", ") .. ")"
		end
		notify(summary)
	end

	local setupOk, setupErr = pcall(setup)
	if not setupOk then
		notify("Setup failed: " .. tostring(setupErr))
	end

	local statsTab = createTab("Statistics")
	if statsTab ~= nil then
		local _, _, _, leaderParagraph = statsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
		local _, _, _, attributeParagraph = statsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
		paragraphs.Leaderstats = leaderParagraph
		paragraphs.Attributes = attributeParagraph
	end

	local farmTab = createTab("Auto Farm")
	local farmStatus = nil
	if farmTab ~= nil then
		farmTab:CreateSection({ Name = "Automation", Description = "Master chain and individual automations for Throw Anime Dice." })
		makeToggle(farmTab, {
			Name = "Auto Progress",
			Description = "Master chain. Runs training, throwing and tower steps in the game order.",
			Flag = "TAD.AutoProgress",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.AutoProgress = state
				if state then
					FarmState.flags.AutoTrain = true
					FarmState.flags.AutoThrow = true
					FarmState.flags.AutoTower = true
				else
					FarmState.flags.AutoTrain = false
					FarmState.flags.AutoThrow = false
					FarmState.flags.AutoTower = false
					removeJobs("AutoTrain")
					removeJobs("AutoThrow")
					removeJobs("AutoTower")
				end
			end,
		})
		makeToggle(farmTab, {
			Name = "Auto Tower",
			Description = "Starts the selected tower run with the strongest roster units and enables server auto mode.",
			Flag = "TAD.AutoTower",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.AutoTower = state
				if not state then
					gate("Tower", "Stop")
					removeJobs("AutoTower")
				end
			end,
		})
		makeDropdown(farmTab, {
			Name = "Minimum Rarity",
			Description = "Units below this rarity are skipped by the sell action.",
			Options = copyList(GameData.RarityOrder),
			CurrentOption = GameData.RarityOrder[1],
			Flag = "TAD.MinRarity",
			Callback = function(option)
				FarmState.selections.MinRarity = option
			end,
		}, function(option)
			FarmState.selections.MinRarity = option
		end)
		farmTab:CreateButton({
			Name = "Equip Best Units",
			Description = "Sends the EquipBest request to the player data remote.",
			Interact = "Equip Best",
			Callback = function()
				gate("PlayerData", "EquipBest")
			end,
		})
		farmTab:CreateButton({
			Name = "Sell Units Above Rarity",
			Description = "Sells every owned unit at or above the minimum rarity through the unit sell remote.",
			Interact = "Sell Units",
			Callback = function()
				if type(Gui) == "table" and Gui.ConfirmationAction then
					Gui:ConfirmationAction({
						Title = "Sell units",
						Message = "Sell every owned unit at or above the selected rarity?",
						ConfirmText = "Sell",
						CancelText = "Cancel",
						OnConfirm = function()
							sellUnitsAboveRarity()
						end,
						OnCancel = function() end,
					})
				else
					sellUnitsAboveRarity()
				end
			end,
		})
		farmTab:CreateButton({
			Name = "Sell All Units",
			Description = "Sends SellAll to the unit sell remote, exactly like the game sell button.",
			Interact = "Sell All",
			Callback = function()
				local function sellAll()
					gate("UnitSell", "SellAll")
				end
				if type(Gui) == "table" and Gui.ConfirmationAction then
					Gui:ConfirmationAction({
						Title = "Sell all",
						Message = "Sell all units using the game SellAll request?",
						ConfirmText = "Sell",
						CancelText = "Cancel",
						OnConfirm = sellAll,
						OnCancel = function() end,
					})
				else
					sellAll()
				end
			end,
		})
		local _, _, _, farmParagraph = farmTab:CreateParagraph({ Title = "Farm Status", Content = "Idle" })
		farmStatus = farmParagraph
	end

	local throwTab = createTab("Throwing")
	local throwStatus = nil
	if throwTab ~= nil then
		throwTab:CreateSection({ Name = "Throw Loop", Description = "Flow verified from the remote log: entry, throw, reveal, return." })
		makeToggle(throwTab, {
			Name = "Auto Throw",
			Description = "Runs the full throw loop: travel to the throw area, request entry, throw, finish the reveal and return.",
			Flag = "TAD.AutoThrow",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.AutoThrow = state
				if not state then
					removeJobs("AutoThrow")
				end
			end,
		})
		makeToggle(throwTab, {
			Name = "Max Power Throw",
			Description = "Sends SetThrowPower before every throw. The payload is not present in the captured log, so it is off by default.",
			Flag = "TAD.MaxPowerThrow",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.MaxPowerThrow = state
			end,
		})
		makeToggle(throwTab, {
			Name = "Teleport To Throw Pad",
			Description = "Uses the game travel remote (HudTravelEvent Throw) and falls back to a direct teleport.",
			Flag = "TAD.TeleportToThrowPad",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.TeleportToThrowPad = state
			end,
		})
		makeToggle(throwTab, {
			Name = "Auto Return Confirm",
			Description = "Confirms the server return with ReturnArrived when the throw lane returns the dice.",
			Flag = "TAD.AutoReturnConfirm",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.AutoReturnConfirm = state
			end,
		})
		makeToggle(throwTab, {
			Name = "Auto Place Units",
			Description = "Sends AutoPlace with the unit receipt after every finished throw.",
			Flag = "TAD.AutoPlaceUnits",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.AutoPlaceUnits = state
			end,
		})
		local padOptions = { "Best Available" }
		for _, pad in ipairs(GameData.Throwing.Pads) do
			table.insert(padOptions, pad.name)
		end
		makeDropdown(throwTab, {
			Name = "Throw Pad",
			Description = "Zone shown in the status. Best Available uses the highest zone whose verified power target is reached.",
			Options = padOptions,
			CurrentOption = "Best Available",
			Flag = "TAD.ThrowPad",
			Callback = function(option)
				FarmState.selections.ThrowPad = option
			end,
		}, function(option)
			FarmState.selections.ThrowPad = option
		end)
		throwTab:CreateSlider({
			Name = "Throw Interval",
			Description = "Minimum seconds between two throw jobs.",
			Range = { 1, 20 },
			Increment = 0.5,
			CurrentValue = 3,
			Suffix = "s",
			Flag = "TAD.ThrowInterval",
			Callback = function(value)
				FarmState.numbers.ThrowInterval = value
			end,
		})
		throwTab:CreateButton({
			Name = "Throw Now",
			Description = "Submits one throw job at manual priority.",
			Interact = "Throw",
			Callback = function()
				submitJob({
					owner = "ManualThrow",
					priority = 1,
					run = function()
						return performThrowJob()
					end,
				})
			end,
		})
		throwTab:CreateButton({
			Name = "Go To Throw Pad",
			Description = "Submits only the travel to the throw area.",
			Interact = "Go",
			Callback = function()
				submitJob({
					owner = "ManualMove",
					priority = 1,
					run = function()
						if travelToThrow() then
							return true
						end
						local area = findThrowArea()
						if area == nil then
							return false
						end
						return moveTo(area.Position, { force = FarmState.flags.TeleportToThrowPad and "Teleport" or nil })
					end,
				})
			end,
		})
		local _, _, _, throwParagraph = throwTab:CreateParagraph({ Title = "Throw Status", Content = "Idle" })
		throwStatus = throwParagraph
	end

	local towerTab = createTab("Tower")
	local towerStatus = nil
	if towerTab ~= nil then
		towerTab:CreateSection({ Name = "Tower Runs", Description = "Server driven tower floors from TowerConfig." })
		local towerOptions = {}
		for _, tower in ipairs(GameData.Tower.Towers) do
			table.insert(towerOptions, tower.name)
		end
		local function selectTower(option)
			for _, tower in ipairs(GameData.Tower.Towers) do
				if tower.name == option then
					FarmState.selections.Tower = tower.id
					return
				end
			end
			FarmState.selections.Tower = option
		end
		makeDropdown(towerTab, {
			Name = "Tower",
			Description = "Tower used by the auto tower action.",
			Options = towerOptions,
			CurrentOption = towerOptions[1],
			Flag = "TAD.Tower",
			Callback = selectTower,
		}, selectTower)
		towerTab:CreateButton({
			Name = "Start Tower Run",
			Description = "Starts the selected tower with the strongest roster units.",
			Interact = "Start",
			Callback = function()
				submitJob({
					owner = "ManualTower",
					priority = 1,
					run = function()
						return performTowerJob()
					end,
				})
			end,
		})
		towerTab:CreateButton({
			Name = "Stop Tower Run",
			Description = "Stops the running tower and clears the auto flag.",
			Interact = "Stop",
			Callback = function()
				gate("Tower", "Stop")
				gate("Tower", "Auto", false)
			end,
		})
		towerTab:CreateButton({
			Name = "Reroll Trait",
			Description = "Sends the trait reroll request with the first roster receipt. Needs Trait Rerolls.",
			Interact = "Reroll",
			Callback = function()
				local receipts = towerRoster()
				if #receipts == 0 then
					notify("No owned unit receipt available for the trait reroll")
					return
				end
				gate("Tower", "Trait", receipts[1])
			end,
		})
		local _, _, _, towerParagraph = towerTab:CreateParagraph({ Title = "Tower Status", Content = "Idle" })
		towerStatus = towerParagraph
	end

	local trainingTab = createTab("Training")
	local trainingStatus = nil
	if trainingTab ~= nil then
		trainingTab:CreateSection({ Name = "Training", Description = "Training bar loop and upgrade requests." })
		makeToggle(trainingTab, {
			Name = "Auto Train",
			Description = "Moves to your training bar, covers the prompt and claims the server bonus windows.",
			Flag = "TAD.AutoTrain",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.AutoTrain = state
				if not state then
					removeJobs("AutoTrain")
					if trainingState.id ~= nil then
						gate("Training", "Stop", trainingState.id)
					end
				end
			end,
		})
		trainingTab:CreateSlider({
			Name = "Train Duration",
			Description = "Seconds spent on the bar before handing over to throwing or tower when those are enabled.",
			Range = { 10, 600 },
			Increment = 5,
			CurrentValue = 60,
			Suffix = "s",
			Flag = "TAD.TrainDuration",
			Callback = function(value)
				FarmState.numbers.TrainDuration = value
			end,
		})
		trainingTab:CreateSlider({
			Name = "Throw Window",
			Description = "Seconds the training stays paused so throwing and tower can run.",
			Range = { 10, 600 },
			Increment = 5,
			CurrentValue = 60,
			Suffix = "s",
			Flag = "TAD.ThrowWindow",
			Callback = function(value)
				FarmState.numbers.ThrowWindow = value
			end,
		})
		trainingTab:CreateButton({
			Name = "Upgrade Bar",
			Description = "Sends the training upgrade request with the bar model and the current tier, like TrainingUpgradeController.",
			Interact = "Upgrade",
			Callback = function()
				if LocalPlayer:GetAttribute("TrainingActive") == true then
					notify("Cannot upgrade the bar while training is active")
					return
				end
				local bar = findTrainingBar()
				if bar == nil then
					notify("Training bar not found")
					return
				end
				if bar:GetAttribute("TrainingUpgradePending") == true then
					notify("A training upgrade is already pending")
					return
				end
				local tier = LocalPlayer:GetAttribute("TrainingUpgradeTier")
				if typeof(tier) ~= "number" then
					notify("Training upgrade tier is not available")
					return
				end
				local cash = LocalPlayer:GetAttribute("Cash")
				local price = LocalPlayer:GetAttribute("TrainingUpgradePrice")
				if typeof(cash) == "number" and typeof(price) == "number" and cash < price then
					notify("Not enough money for this upgrade")
					return
				end
				gate("TrainingUpgrade", bar, tier)
			end,
		})
		trainingTab:CreateButton({
			Name = "Suggest Bar Upgrade",
			Description = "Sends the UpgradeSuggestionEvent used by the upgrade hint system (kind Bar).",
			Interact = "Suggest",
			Callback = function()
				gate("UpgradeSuggestion", "Bar", LocalPlayer:GetAttribute("TrainingUpgradeTier"))
			end,
		})
		local _, _, _, trainingParagraph = trainingTab:CreateParagraph({ Title = "Training Status", Content = "Idle" })
		trainingStatus = trainingParagraph
	end

	local progressTab = createTab("Progress")
	if progressTab ~= nil then
		progressTab:CreateSection({ Name = "Next Goal", Description = "Next unmet requirement computed from the balance tables." })
		local _, _, _, goalParagraph = progressTab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
		paragraphs.NextGoal = goalParagraph
		progressTab:CreateButton({
			Name = "Claim Index Rewards",
			Description = "Claims every pending index reward.",
			Interact = "Claim",
			Callback = function()
				gate("IndexClaim", "ClaimAll")
			end,
		})
		progressTab:CreateButton({
			Name = "Claim Daily Reward",
			Description = "Claims the daily reward state.",
			Interact = "Claim",
			Callback = function()
				gate("DailyReward", "Claim", {})
			end,
		})
	end

	local shopTab = createTab("Shop and Dice")
	if shopTab ~= nil then
		shopTab:CreateSection({ Name = "Dice Shop", Description = "Dice catalog captured from DiceCatalog." })
		local diceOptions = {}
		for _, entry in ipairs(GameData.Dice) do
			table.insert(diceOptions, entry.name)
		end
		makeDropdown(shopTab, {
			Name = "Dice",
			Description = "Dice to request from the dice shop remote.",
			Options = diceOptions,
			CurrentOption = diceOptions[1],
			Flag = "TAD.Dice",
			Callback = function(option)
				FarmState.selections.Dice = option
			end,
		}, function(option)
			FarmState.selections.Dice = option
		end)
		makeDropdown(shopTab, {
			Name = "Minimum Rarity",
			Description = "Shared rarity floor used by the sell and auto equip rules.",
			Options = copyList(GameData.RarityOrder),
			CurrentOption = GameData.RarityOrder[1],
			Flag = "TAD.MinRarityShop",
			Callback = function(option)
				FarmState.selections.MinRarity = option
			end,
		}, function(option)
			FarmState.selections.MinRarity = option
		end)
		shopTab:CreateButton({
			Name = "Buy Dice",
			Description = "Sends the dice id to the dice shop remote.",
			Interact = "Buy",
			Callback = function()
				local name = FarmState.selections.Dice
				for _, entry in ipairs(GameData.Dice) do
					if entry.name == name then
						gate("DiceShop", entry.id)
						return
					end
				end
				notify("Selected dice is not in the catalog")
			end,
		})
	end

	local animationTab = createTab("Animations")
	if animationTab ~= nil then
		animationTab:CreateSection({ Name = "Animation Skip", Description = "Skip methods verified in the remote log." })
		local skipToggles = {}
		table.insert(skipToggles, makeToggle(animationTab, {
			Name = "Skip Roll Animation",
			Description = "Sends SkipRoll when the roll starts. The server answers RollSeek.",
			Flag = "TAD.SkipRoll",
			CurrentValue = false,
			Callback = function(state)
				FarmState.AnimSkip.SkipRoll = state
			end,
		}))
		table.insert(skipToggles, makeToggle(animationTab, {
			Name = "Skip Reveal Animation",
			Description = "Sends Skip when the reveal starts. The server answers RevealSeek.",
			Flag = "TAD.SkipReveal",
			CurrentValue = false,
			Callback = function(state)
				FarmState.AnimSkip.SkipReveal = state
			end,
		}))
		local _, _, _, animationParagraph = animationTab:CreateParagraph({ Title = "Animation Status", Content = "No skips active" })
		paragraphs.Animation = animationParagraph
		animationTab:CreateButton({
			Name = "Restore Animations",
			Description = "Turns every skip toggle off.",
			Interact = "Restore",
			Callback = function()
				for _, object in ipairs(skipToggles) do
					object.Set(false)
				end
			end,
		})
	end

	local teleportTab = createTab("Teleport")
	if teleportTab ~= nil then
		teleportTab:CreateSection({ Name = "Movement", Description = "Movement engine options." })
		makeDropdown(teleportTab, {
			Name = "Movement Method",
			Description = "How the character reaches a destination.",
			Options = { "Click To Move", "Teleport", "Tween" },
			CurrentOption = "Click To Move",
			Flag = "TAD.MovementMethod",
			Callback = function(option)
				FarmState.selections.MovementMethod = option
			end,
		}, function(option)
			FarmState.selections.MovementMethod = option
		end)
		makeToggle(teleportTab, {
			Name = "Click Destination",
			Description = "A click on the world sets a destination for the character.",
			Flag = "TAD.ClickDestination",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.ClickDestination = state
				if not state then
					movement.manualJob = nil
					removeJobs("ManualClick")
				end
			end,
		})
		makeToggle(teleportTab, {
			Name = "Show Destination Marker",
			Description = "Shows a marker part at the click destination.",
			Flag = "TAD.ShowDestinationMarker",
			CurrentValue = true,
			Callback = function(state)
				FarmState.flags.ShowDestinationMarker = state
				if not state and movement.marker ~= nil then
					movement.marker.Transparency = 1
				end
			end,
		})
		makeToggle(teleportTab, {
			Name = "Use Pathfinding",
			Description = "Uses pathfinding waypoints for the click to move method.",
			Flag = "TAD.UsePathfinding",
			CurrentValue = false,
			Callback = function(state)
				FarmState.flags.UsePathfinding = state
			end,
		})
		teleportTab:CreateSlider({
			Name = "Tween Speed Multiplier",
			Description = "Multiplies the current walk speed for tween moves.",
			Range = { 0.25, 4 },
			Increment = 0.05,
			CurrentValue = 1,
			Suffix = "x",
			Flag = "TAD.TweenSpeedMultiplier",
			Callback = function(value)
				FarmState.numbers.TweenSpeedMultiplier = value
			end,
		})
		teleportTab:CreateSlider({
			Name = "Arrival Distance",
			Description = "Distance in studs that counts as arrived.",
			Range = { 1, 50 },
			Increment = 1,
			CurrentValue = 6,
			Suffix = " studs",
			Flag = "TAD.ArrivalDistance",
			Callback = function(value)
				FarmState.numbers.ArrivalDistance = value
			end,
		})
		teleportTab:CreateSlider({
			Name = "Move Timeout",
			Description = "Seconds before a movement is abandoned.",
			Range = { 1, 60 },
			Increment = 1,
			CurrentValue = 15,
			Suffix = "s",
			Flag = "TAD.MoveTimeout",
			Callback = function(value)
				FarmState.numbers.MoveTimeout = value
			end,
		})
		teleportTab:CreateSlider({
			Name = "Walk Speed Multiplier",
			Description = "Scales the character walk speed through the character controller.",
			Range = { 0.5, 3 },
			Increment = 0.1,
			CurrentValue = 1,
			Suffix = "x",
			Flag = "TAD.WalkSpeedMultiplier",
			Callback = function(value)
				FarmState.numbers.WalkSpeedMultiplier = value
			end,
		})
		local targetOptions = { "Throw Area" }
		for _, zone in ipairs(GameData.Zones) do
			table.insert(targetOptions, zone.name)
		end
		for _, zoneId in ipairs(GameData.WorldTwo.Zones) do
			table.insert(targetOptions, (zoneId:gsub("Zone$", "")))
		end
		makeDropdown(teleportTab, {
			Name = "Teleport Target",
			Description = "Destination used by the move to selected button.",
			Options = targetOptions,
			CurrentOption = "Throw Area",
			Flag = "TAD.TeleportTarget",
			Callback = function(option)
				FarmState.selections.TeleportTarget = option
			end,
		}, function(option)
			FarmState.selections.TeleportTarget = option
		end)
		teleportTab:CreateButton({
			Name = "Move To Selected",
			Description = "Submits a movement job for the selected target.",
			Interact = "Move",
			Callback = function()
				local target = FarmState.selections.TeleportTarget
				local position = nil
				if target == "Throw Area" then
					submitJob({
						owner = "ManualMove",
						priority = 1,
						run = function()
							if travelToThrow() then
								return true
							end
							local area = findThrowArea()
							if area == nil then
								return false
							end
							return moveTo(area.Position)
						end,
					})
					return
				end
				local zoneId = nil
				for _, zone in ipairs(GameData.Zones) do
					if zone.name == target then
						zoneId = zone.id
						break
					end
				end
				if zoneId == nil then
					for _, zone in ipairs(GameData.WorldTwo.Zones) do
						if zone == target or (zone:gsub("Zone$", "")) == target then
							zoneId = zone
							break
						end
					end
				end
				if zoneId ~= nil then
					local found = nil
					for _, descendant in ipairs(Workspace:GetDescendants()) do
						if descendant.Name == zoneId then
							found = descendant
							break
						end
					end
					if found ~= nil then
						if found:IsA("BasePart") then
							position = found.Position
						elseif found:IsA("Model") and found.PrimaryPart ~= nil then
							position = found.PrimaryPart.Position
						end
					end
				end
				if position == nil then
					notify("Target position is not available")
					return
				end
				submitJob({
					owner = "ManualMove",
					priority = 1,
					run = function()
						return moveTo(position)
					end,
				})
			end,
		})
		teleportTab:CreateButton({
			Name = "Cancel Movement",
			Description = "Cancels the pending manual click job and stops the current manual move.",
			Interact = "Cancel",
			Callback = function()
				movement.manualJob = nil
				removeJobs("ManualClick")
				removeJobs("ManualMove")
				movement.cancelled = true
				task.delay(0.2, function()
					movement.cancelled = false
				end)
			end,
		})
	end

	local utilsTab = createTab("Utils")
	if utilsTab ~= nil then
		utilsTab:CreateSection({ Name = "Utilities", Description = "Global controls." })
		utilsTab:CreateButton({
			Name = "Stop All Automation",
			Description = "Turns every automation off and clears the job queue.",
			Interact = "Stop All",
			Callback = function()
				for _, object in ipairs(toggleObjects) do
					object.Set(false)
				end
				FarmState.flags.AutoProgress = false
				FarmState.flags.AutoTrain = false
				FarmState.flags.AutoThrow = false
				FarmState.flags.AutoTower = false
				clearQueue()
				movement.cancelled = true
				task.delay(0.2, function()
					movement.cancelled = false
				end)
				notify("All automation stopped")
			end,
		})
		local _, _, _, utilsParagraph = utilsTab:CreateParagraph({ Title = "Utils Status", Content = "Ready" })
		paragraphs.Utils = utilsParagraph
	end

	local experimentalTab = createTab("Experimental")
	if experimentalTab ~= nil then
		experimentalTab:CreateSection({ Name = "Experimental", Description = "Features that may be rejected by the server or need the game pass." })
		local gameAutoThrowToggle
		gameAutoThrowToggle = makeToggle(experimentalTab, {
			Name = "Game Auto Throw",
			Description = "Uses the game auto throw remote. Requires the AutoThrowUnlocked attribute to be true.",
			Flag = "TAD.GameAutoThrow",
			CurrentValue = false,
			Callback = function(state)
				if state and LocalPlayer:GetAttribute("AutoThrowUnlocked") ~= true then
					FarmState.flags.GameAutoThrow = false
					if gameAutoThrowToggle ~= nil then
						gameAutoThrowToggle.Set(false)
					end
					notify("Auto throw is not unlocked on this account")
					return
				end
				FarmState.flags.GameAutoThrow = state
				if state then
					gate("AutoThrow", "Start")
				else
					gate("AutoThrow", "Stop")
				end
			end,
		})
		local zoneOptions = {}
		for _, zone in ipairs(GameData.Zones) do
			table.insert(zoneOptions, zone.id)
		end
		for _, zoneId in ipairs(GameData.WorldTwo.Zones) do
			table.insert(zoneOptions, zoneId)
		end
		makeDropdown(experimentalTab, {
			Name = "Auto Throw Target",
			Description = "Zone id sent to the game auto throw remote.",
			Options = zoneOptions,
			CurrentOption = zoneOptions[1],
			Flag = "TAD.AutoThrowTarget",
			Callback = function(option)
				FarmState.selections.AutoThrowTarget = option
			end,
		}, function(option)
			FarmState.selections.AutoThrowTarget = option
		end)
		experimentalTab:CreateButton({
			Name = "Set Auto Throw Target",
			Description = "Sends the target zone to the game auto throw remote.",
			Interact = "Set Target",
			Callback = function()
				gate("AutoThrow", "Target", FarmState.selections.AutoThrowTarget)
			end,
		})
		experimentalTab:CreateButton({
			Name = "Upgrade Pen Capacity",
			Description = "Sends PenUpgradeEvent with the PenUpgradeSign model of your plot and the current EquipLimit.",
			Interact = "Upgrade Pen",
			Callback = function()
				if LocalPlayer:GetAttribute("PenUpgradeAvailable") ~= true then
					notify("Pen upgrade is not available right now")
					return
				end
				local equipLimit = LocalPlayer:GetAttribute("EquipLimit")
				if typeof(equipLimit) ~= "number" then
					notify("EquipLimit attribute is not available")
					return
				end
				local sign = findOwned(GameData.PenUpgrade.SignName, "Model")
				if sign == nil then
					notify("PenUpgradeSign model not found on this plot")
					return
				end
				gate("PenUpgrade", sign, equipLimit)
			end,
		})
	end

	sellUnitsAboveRarity = function()
		local minimum = FarmState.selections.MinRarity or GameData.RarityOrder[1]
		local threshold = rarityRank(minimum)
		if threshold == nil then
			return
		end
		local folder = LocalPlayer:FindFirstChild("Units")
		if folder == nil then
			notify("No unit folder found")
			return
		end
		local char, humanoid = getCharacter()
		if char == nil or humanoid == nil then
			notify("Can't sell a unit right now!")
			return
		end
		if char:GetAttribute("SpawnPending") == true or char:GetAttribute("ThrowHidden") == true then
			notify("Can't sell a unit right now!")
			return
		end
		if LocalPlayer:GetAttribute("TrainingActive") == true then
			notify("Can't sell a unit right now!")
			return
		end
		local records = {}
		for _, child in ipairs(folder:GetChildren()) do
			if not child:IsA("Folder") then
				continue
			end
			if child:GetAttribute("LocalSalePending") == true or child:GetAttribute("SalePending") == true then
				continue
			end
			local receipt = child:GetAttribute("UnitReceipt")
			if typeof(receipt) ~= "string" then
				continue
			end
			local record = ownedUnits[receipt]
			if record == nil then
				continue
			end
			local rank = rarityRank(record.rarity)
			if rank == nil or rank < threshold then
				continue
			end
			if child:GetAttribute("Equipped") == true then
				continue
			end
			table.insert(records, child)
		end
		if #records == 0 then
			notify("No sellable unit at or above " .. tostring(minimum))
			return
		end
		local names = {}
		for _, record in ipairs(records) do
			table.insert(names, record.Name)
		end
		local saleId = HttpService:GenerateGUID(false)
		for _, record in ipairs(records) do
			record:SetAttribute("LocalSalePending", true)
		end
		local sent = gate("UnitSell", "SellFromUnits", nil, saleId, names)
		if sent then
			notify("Selling " .. tostring(#records) .. " unit folders")
			task.delay(20, function()
				for _, record in ipairs(records) do
					if record.Parent ~= nil and record:GetAttribute("LocalSalePending") == true then
						record:SetAttribute("LocalSalePending", nil)
					end
				end
			end)
		else
			for _, record in ipairs(records) do
				record:SetAttribute("LocalSalePending", nil)
			end
			notify("Sell request was not sent")
		end
	end

	setLoop("StatusRefresh", function()
		return true
	end, function()
		return 0.6
	end, function()
		if farmStatus ~= nil then
			farmStatus:SetContent("State: " .. tostring(FarmState.status) .. "\nAction: " .. tostring(FarmState.action) .. "\nAuto Progress: " .. tostring(FarmState.flags.AutoProgress == true) .. "\nAuto Train: " .. tostring(FarmState.flags.AutoTrain == true) .. "\nAuto Throw: " .. tostring(FarmState.flags.AutoThrow == true) .. "\nAuto Tower: " .. tostring(FarmState.flags.AutoTower == true))
		end
		if throwStatus ~= nil then
			local pad = FarmState.selections.ThrowPad or "Best Available"
			if pad == "Best Available" then
				local resolved = bestPad()
				if resolved ~= nil then
					pad = resolved.name
				end
			end
			local requirement = nil
			for _, padEntry in ipairs(GameData.Throwing.Pads) do
				if padEntry.name == pad then
					requirement = padEntry.minPower
				end
			end
			local reveal = throwState.lastReveal
			local revealText = "None"
			if type(reveal) == "table" then
				revealText = tostring(reveal.displayName) .. " (" .. tostring(reveal.rarity) .. ")"
			end
			throwStatus:SetContent("Phase: " .. tostring(throwState.phase) .. "\nPad: " .. tostring(pad) .. "\nRequired power: " .. tostring(requirement) .. "\nLanded zone: " .. tostring(throwState.landingZone) .. " stage " .. tostring(throwState.landingStage) .. "\nThrow id: " .. tostring(throwState.id) .. "\nPower: " .. tostring(currentPower()) .. "\nLast drop: " .. revealText .. "\nReturned: " .. tostring(throwState.returned))
		end
		if towerStatus ~= nil then
			local data = towerState.data
			local floor = 0
			local best = 0
			if type(data) == "table" then
				if type(data.run) == "table" then
					floor = data.run.floor or 0
				end
				if type(data.best) == "table" then
					for _, value in pairs(data.best) do
						if type(value) == "number" and value > best then
							best = value
						end
					end
				end
			end
			local rosterCount = 0
			if type(towerState.roster) == "table" then
				rosterCount = #towerState.roster
			end
			towerStatus:SetContent("Roster: " .. tostring(rosterCount) .. "\nTower: " .. tostring(FarmState.selections.Tower) .. "\nFloor: " .. tostring(floor) .. "\nBest floor: " .. tostring(best) .. "\nAuto: " .. tostring(towerState.auto == true))
		end
		if trainingStatus ~= nil then
			trainingStatus:SetContent("Training id: " .. tostring(trainingState.id) .. "\nCovered: " .. tostring(trainingState.covered == true) .. "\nReps: " .. tostring(trainingState.reps) .. "\nBonus window: " .. tostring(trainingState.bonusRep ~= nil) .. "\nLevel: " .. tostring(LocalPlayer:GetAttribute("TrainingLevel")) .. "\nTier: " .. tostring(LocalPlayer:GetAttribute("TrainingUpgradeTier")))
		end
		if paragraphs.NextGoal ~= nil then
			local tier = LocalPlayer:GetAttribute("TrainingUpgradeTier")
			local cash = LocalPlayer:GetAttribute("Cash")
			local power = currentPower()
			local lines = {}
			if type(tier) == "number" then
				local price = GameData.Balance.BarPrices[tier + 1]
				if type(price) == "number" then
					local remaining = math.max(0, price - (type(cash) == "number" and cash or 0))
					table.insert(lines, "Next bar tier: " .. tostring(tier + 1) .. " price " .. formatValue(price) .. " cash " .. formatValue(cash) .. " remaining " .. formatValue(remaining))
				end
			end
			local nextZone = nil
			for _, pad in ipairs(GameData.Throwing.Pads) do
				if pad.minPower ~= nil and pad.minPower > power then
					nextZone = pad
					break
				end
			end
			if nextZone ~= nil then
				table.insert(lines, "Next zone: " .. nextZone.name .. " power " .. tostring(nextZone.minPower) .. " current " .. tostring(power) .. " remaining " .. tostring(nextZone.minPower - power))
			end
			if #lines == 0 then
				lines = { "No verified requirement reached" }
			end
			paragraphs.NextGoal:SetContent(table.concat(lines, "\n"))
		end
		if paragraphs.Animation ~= nil then
			local active = {}
			for name, value in pairs(FarmState.AnimSkip) do
				if value == true then
					table.insert(active, name)
				end
			end
			table.sort(active)
			if #active == 0 then
				paragraphs.Animation:SetContent("No skips active")
			else
				paragraphs.Animation:SetContent("Active skips: " .. table.concat(active, ", "))
			end
		end
		if paragraphs.Utils ~= nil then
			local remoteCount = 0
			for _ in pairs(remoteCache) do
				remoteCount = remoteCount + 1
			end
			local loopCount = 0
			for _ in pairs(generation) do
				loopCount = loopCount + 1
			end
			paragraphs.Utils:SetContent("Remotes resolved: " .. tostring(remoteCount) .. "\nGeneration loops: " .. tostring(loopCount))
		end
	end)

	return Handle
end

return Framework