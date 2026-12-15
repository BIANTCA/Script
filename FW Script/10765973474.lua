local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local LocalPlayer = Players.LocalPlayer

	local KNIT_BASE = { "Packages", "_Index", "sleitnick_knit@1.5.1", "knit", "Services" }

	local State = {
		movementMethod = "Teleport",
		clickDestinationEnabled = false,
		showDestinationMarker = true,
		usePathfinding = false,
		tweenSpeed = 60,
		arrivalDistance = 4,
		moveTimeout = 10,
		autoWinEnabled = false,
		autoWinDelay = 1,
		autoWinGate = "WinGate_1",
		autoProgressEnabled = false,
		selectedAchievement = "Luck_1",
		selectedPotion = "Potion_DoubleWins",
		selectedCode = "",
		selectedSetting = "Music",
		settingValue = true,
		selectedMoveGate = "WinGate_1",
		selectedTutorialStep = "Upgrade_Engine_101",
		selectedArea = "Area_1",
	}

	local GameData = {
		WinGates = {
			WinGate_1 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -390.78851318359375) },
			WinGate_2 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -1378.50537109375) },
			WinGate_3 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -3393.8740234375) },
			WinGate_4 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -5377.77734375) },
			WinGate_5 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -8380.6298828125) },
			WinGate_6 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -11382.2421875) },
			WinGate_7 = { Position = Vector3.new(1821.460205078125, 779.4498291015625, -16380.1328125) },
		},
		WinGateOrder = { "WinGate_1", "WinGate_2", "WinGate_3", "WinGate_4", "WinGate_5", "WinGate_6", "WinGate_7" },
		RarityOrder = { "Common", "Rare", "Epic", "Legendary", "Mythical", "Secret" },
		RarityColors = {
			Common = Color3.fromRGB(200, 200, 200),
			Rare = Color3.fromRGB(106, 217, 108),
			Epic = Color3.fromRGB(59, 177, 252),
			Legendary = Color3.fromRGB(233, 82, 175),
			Mythical = Color3.fromRGB(255, 204, 0),
			Secret = Color3.fromRGB(170, 0, 255),
		},
		Currencies = {
			WINS = "Wins",
			DIAMOND = "Diamond",
			REBIRTH = "Rebirth",
			TOWER_TOKEN = "TowerTokens",
			CHRISTMAS_TOKEN = "ChristmasTokens",
			FRUIT_TOKEN = "FruitTokens",
			JURASSIC_TOKEN = "JurassicToken",
			ROBUX = "Robux",
		},
		Gamepasses = {
			VIP = "VIP", MAGNET = "Magnet", DOUBLE_WINS = "DoubleWins", DOUBLE_STRENGTH = "DoubleStrength",
			DOUBLE_DIAMONDS = "DoubleDiamonds", TRIPLE_HATCH = "TripleHatch", FAST_HATCH = "FastHatch",
			ADD_PET_EQUIP = "AddPetEquip", ADD_ITEM_EQUIP = "AddItemEquip", ADD_HERO_INVENTORY = "AddHeroInventory",
			EASY_CRAFT = "EasyCraft", SUPER_LUCK = "SuperLuck", MEGA_LUCK = "MegaLuck", INSTANT_VOID = "InstantVoid",
			TELEPORT = "Teleport", AUTO_REBIRTH = "AutoRebirth", MAGIC_EGGS = "MagicEggs", SECRET_HUNTER = "SecretHunter",
			AUTO_CLICK = "OpClick", DOUBLE_TOWER_TOKEN = "DoubleTowerToken", AUTO_OPEN_CRATE = "AutoOpenCrate",
			SKIP_CRATE_ANIMATION = "SkipCrateAnimation", DOUBLE_SPEED = "DoubleSpeed",
		},
		Items = {
			MOVE_SPEED = "Item_MoveSpeed", WIN = "Item_Win", STRENGTH = "Item_Strength", LUCK = "Item_Luck",
			STRENGTH_ADVANCED = "Item_Strength_Advanced", DAMAGE_ADVANCED = "Item_Damage_Advanced",
			SWING_SPEED = "Item_SwingSpeed", DAMAGE_CRIT = "Item_Damage_Crit", EGG_DISCOUNT = "Item_EggDiscount",
			STRENGTH_CRIT = "Item_Strength_Crit", MOVE_SPEED_ADVANCED = "Item_MoveSpeed_Advanced",
			DIAMOND_CHANCE = "Item_Diamond_Chance", SPEED = "Item_Speed", ACC = "Item_Acc", START_SPEED = "Item_StartSpeed",
		},
		Upgrades = {
			START_SPEED = "Upgrade_StartSpeed", TOP_SPEED = "Upgrade_TopSpeed", ACC = "Upgrade_Acc",
			DIAMOND_NUM = "Upgrade_Diamond_Num", DIAMOND_CHANCE = "Upgrade_Diamond_Chance",
			LUCK = "Upgrade_Luck", WINS = "Upgrade_Wins", STRENGTH = "Upgrade_Strength",
		},
		Potions = {
			Potion_DoubleWins = { LastTime = 900 },
			Potion_DoubleStrength = { LastTime = 900 },
			Potion_SuperLucky = { LastTime = 900 },
			Potion_Golden = { LastTime = 900 },
			Potion_Rainbow = { LastTime = 900 },
		},
		PotionOrder = { "Potion_DoubleWins", "Potion_DoubleStrength", "Potion_SuperLucky", "Potion_Golden", "Potion_Rainbow" },
		Settings = {
			CurrentWorldTrain = "CurrentWorldTrain",
			CurrentWorldSmash = "CurrentWorldSmash",
			Music = "Music",
			Trade = "Trade",
			AutoRebirth = "AutoRebirth",
			GlobalMessage = "GlobalMessage",
		},
		SettingsOrder = { "Music", "GlobalMessage", "Trade", "AutoRebirth", "CurrentWorldTrain", "CurrentWorldSmash" },
		Areas = {
			Area_1 = "Area_1", Area_2 = "Area_2", Area_Jurassic = "Area_Jurassic",
			Area_Dungeon = "Area_Dungeon", Area_Christmas = "Area_Christmas", Area_Fruit = "Area_Fruit",
		},
		AreaOrder = { "Area_1", "Area_2", "Area_Jurassic", "Area_Dungeon", "Area_Christmas", "Area_Fruit" },
		Princesses = {
			SNOW_WHITE = "Princess_SnowWhite", MULAN = "Princess_Mulan", JASMINE = "Princess_Jasmine",
			DIANA = "Princess_Diana", GRACE = "Princess_Grace", ANNA = "Princess_Anna", ELSA = "Princess_Elsa",
		},
		Achievements = {
			Luck_1 = true, Luck_2 = true, Luck_3 = true,
			Damage_1 = true, Damage_2 = true, Damage_3 = true,
			Power_1 = true, Power_2 = true, Power_3 = true,
			Equip_1 = true, Equip_2 = true, Equip_3 = true,
			Inventory_1 = true, Inventory_2 = true, Inventory_3 = true,
			Wins_1 = true, Wins_2 = true, Wins_3 = true,
		},
		AchievementOrder = {
			"Luck_1", "Luck_2", "Luck_3",
			"Damage_1", "Damage_2", "Damage_3",
			"Power_1", "Power_2", "Power_3",
			"Equip_1", "Equip_2", "Equip_3",
			"Inventory_1", "Inventory_2", "Inventory_3",
			"Wins_1", "Wins_2", "Wins_3",
		},
		TutorialSteps = { "Upgrade_Engine_101", "Unlock_Partner_1", "Core_HatchFirstEgg", "Unlock_Boat_102" },
		OnlineRewards = { 30, 120, 300, 420, 600, 900, 1200, 1800, 2700, 3600, 5400, 7200 },
		Cooldowns = {
			ContestDuration = 120, ContestPrepareTime = 5, SpinningWheelTime = 86400,
			SpinningWheelRotationTime = 2, FreeCrateTime = 600, OnlineStarterPackTime = 2100,
			OnlineAdvancedPackTime = 3300, OnlineQuestTime = 960, VIPRewardCooldown = 86400,
			ChestOpenCooldown = 86400, TokenResetTime = 1800, EventResetTime = 1500,
			EventTrainMax = 1500, MaxIdledTime = 1020, HitCoolDownDefault = 0.35,
			HitCoolDownDebounce = 0.2, HitCoolDownDefaultGreatSword = 0.6, FeedFruitCooldown = 0.5,
			RandomPotionBuyCooldown = 720, RandomPotionPrice = 10, OfflineMinTime = 0, OfflineMaxTime = 86400,
			LeaderboardUpdateInterval = 300, TimeTolerance = 5, OnlineBoostAddCd = 60, OnlineBoostMax = 100,
			SystemNotificationDuration = 300,
		},
		Limits = {
			MaxPetLevel = 1000, DefaultMaxStoredPetsAmount = 100, DefaultMaxEquippedPetsAmount = 3,
			GamepassAddPetsEquipAmount = 3, GamepassVipAddPetsEquipAmount = 2, DefaultMaxEquippedItemsAmount = 6,
			GamepassAddItemsEquipAmount = 5, ItemsMergeAmount = 3, DefaultMaxTitanSlots = 3,
			IndexPetEquipProgressFirst = 30, IndexPetEquipProgress = 40, VoidCraftTime = 18000,
			TitanCraftTime = 172800, DungeonTokensDailyMax = 5000, ChristmasTokensDailyMax = 50000,
			DungeonPlayerDefaultHealth = 30, RandomPotionBuyNum = 4, MaxInt = 2147483647,
		},
		Codes = { "NEW", "BOAT" },
		Inferred = {},
	}

	local RemoteSchema = {
		UnlockEngine = { service = "EngineService", category = "RE", name = "UnlockEngine", kind = "RemoteEvent",
			params = { { name = "engineId", type = "string", values = { "Engine_101" } }, { name = "currency", type = "string", values = { "Wins" } } },
			minInterval = 0.1, status = "partially verified" },
		UpgradeEngine = { service = "EngineService", category = "RE", name = "UpgradeEngine", kind = "RemoteEvent",
			params = { { name = "engineId", type = "string", values = { "Engine_101" } } },
			minInterval = 0.1, status = "partially verified" },
		JoinContest = { service = "FightService", category = "RE", name = "JoinContest", kind = "RemoteEvent",
			params = { { name = "areaId", type = "string", values = GameData.AreaOrder } },
			minInterval = 0.1, status = "partially verified" },
		QuitContestEvent = { service = "FightService", category = "RE", name = "QuitContestEvent", kind = "RemoteEvent",
			params = { { name = "areaId", type = "string", values = GameData.AreaOrder } },
			minInterval = 0.1, status = "partially verified" },
		GetWinsEvent = { service = "FightService", category = "RE", name = "GetWinsEvent", kind = "RemoteEvent",
			params = { { name = "winGateId", type = "string", values = GameData.WinGateOrder },
				{ name = "posX", type = "number", values = {} }, { name = "posY", type = "number", values = {} }, { name = "posZ", type = "number", values = {} } },
			minInterval = 0.1, status = "partially verified" },
		StartSpin = { service = "SpinningWheelService", category = "RF", name = "StartSpin", kind = "RemoteFunction",
			params = {}, minInterval = 0.5, status = "partially verified" },
		CompleteTutorialStep = { service = "TutorialService", category = "RE", name = "CompleteTutorialStep", kind = "RemoteEvent",
			params = { { name = "stepId", type = "string", values = GameData.TutorialSteps } },
			minInterval = 0.1, status = "partially verified" },
		CompleteTutorialEndMessage = { service = "TutorialService", category = "RE", name = "CompleteTutorialEndMessage", kind = "RemoteEvent",
			params = {}, minInterval = 0.5, status = "partially verified" },
		ClaimDailyReward = { service = "DailyRewardService", category = "RE", name = "ClaimDailyReward", kind = "RemoteEvent",
			params = { { name = "dayIndex", type = "number", values = { 1 } } },
			minInterval = 1, status = "partially verified" },
		StartTrainEvent = { service = "TrainService", category = "RE", name = "StartTrainEvent", kind = "RemoteEvent",
			params = { { name = "treadmillId", type = "string", values = { "Treadmill_1_1" } } },
			minInterval = 0.1, status = "partially verified" },
		RunTrain = { service = "TrainService", category = "RE", name = "RunTrain", kind = "RemoteEvent",
			params = { { name = "treadmillId", type = "string", values = { "Treadmill_1_1" } } },
			minInterval = 0.1, status = "partially verified" },
		StopTrainEvent = { service = "TrainService", category = "RE", name = "StopTrainEvent", kind = "RemoteEvent",
			params = {}, minInterval = 0.1, status = "partially verified" },
		AutoTrainStart = { service = "AutoService", category = "RE", name = "AutoTrainStart", kind = "RemoteEvent",
			params = { { name = "treadmillId", type = "string", values = { "Treadmill_1_1" } } },
			minInterval = 0.1, status = "partially verified" },
		AutoTrainStop = { service = "AutoService", category = "RE", name = "AutoTrainStop", kind = "RemoteEvent",
			params = { { name = "player", type = "Instance", values = {} } },
			minInterval = 0.1, status = "partially verified" },
		AutoFightStart = { service = "AutoService", category = "RE", name = "AutoFightStart", kind = "RemoteEvent",
			params = { { name = "areaId", type = "string", values = GameData.AreaOrder } },
			minInterval = 0.1, status = "partially verified" },
		AutoFightStop = { service = "AutoService", category = "RE", name = "AutoFightStop", kind = "RemoteEvent",
			params = {}, minInterval = 0.1, status = "partially verified" },
		UnlockPrincess = { service = "PrincessService", category = "RE", name = "UnlockPrincess", kind = "RemoteEvent",
			params = { { name = "partnerId", type = "string", values = { "Partner_1" } } },
			minInterval = 0.1, status = "partially verified" },
		ClaimOnlineReward = { service = "OnlineRewardService", category = "RE", name = "ClaimOnlineReward", kind = "RemoteEvent",
			params = { { name = "tierIndex", type = "number", values = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 } } },
			minInterval = 1, status = "partially verified" },
		BuyTrailEvent = { service = "TrailService", category = "RE", name = "BuyTrailEvent", kind = "RemoteEvent",
			params = { { name = "trailId", type = "string", values = { "White" } } },
			minInterval = 0.1, status = "partially verified" },
		Hatch = { service = "EggHatchService", category = "RE", name = "Hatch", kind = "RemoteEvent",
			params = { { name = "eggId", type = "string", values = { "Egg_1_1" } }, { name = "quantity", type = "number", values = { 1 } } },
			minInterval = 0.1, status = "partially verified" },
		EquipBestPets = { service = "PetService", category = "RE", name = "EquipBestPets", kind = "RemoteEvent",
			params = {}, minInterval = 0.5, status = "partially verified" },
		UnequipAllPets = { service = "PetService", category = "RE", name = "UnequipAllPets", kind = "RemoteEvent",
			params = {}, minInterval = 0.5, status = "partially verified" },
		EnlargeAllPets = { service = "PetService", category = "RE", name = "EnlargeAllPets", kind = "RemoteEvent",
			params = {}, minInterval = 0.5, status = "partially verified" },
		ChangeSetting = { service = "SettingsService", category = "RE", name = "ChangeSetting", kind = "RemoteEvent",
			params = { { name = "settingName", type = "string", values = GameData.SettingsOrder }, { name = "value", type = "boolean", values = { true, false } } },
			minInterval = 0.1, status = "partially verified" },
		RedeemItem = { service = "CodesService", category = "RF", name = "RedeemItem", kind = "RemoteFunction",
			params = { { name = "code", type = "string", values = GameData.Codes } },
			minInterval = 1, status = "partially verified" },
		UsePotion = { service = "PotionService", category = "RE", name = "UsePotion", kind = "RemoteEvent",
			params = { { name = "potionId", type = "string", values = GameData.PotionOrder } },
			minInterval = 0.5, status = "partially verified" },
		ClaimAchievementEvent = { service = "AchievementService", category = "RE", name = "ClaimAchievementEvent", kind = "RemoteEvent",
			params = { { name = "achievementId", type = "string", values = GameData.AchievementOrder } },
			minInterval = 0.5, status = "partially verified" },
		UnlockBoatEvent = { service = "BoatService", category = "RE", name = "UnlockBoatEvent", kind = "RemoteEvent",
			params = { { name = "boatId", type = "string", values = { "Boat_102" } } },
			minInterval = 0.1, status = "partially verified" },
		Rebirth = { service = "RebirthService", category = "RF", name = "Rebirth", kind = "RemoteFunction",
			params = {}, minInterval = 2, status = "partially verified" },
	}

	local Remotes = {}
	local missingRemotes = {}

	local function resolveRemote(schema)
		local node = ReplicatedStorage
		for _, part in ipairs(KNIT_BASE) do
			node = node:FindFirstChild(part)
			if not node then
				return nil
			end
		end
		local service = node:FindFirstChild(schema.service)
		if not service then
			return nil
		end
		local category = service:FindFirstChild(schema.category)
		if not category then
			return nil
		end
		return category:FindFirstChild(schema.name)
	end

	for schemaName, schema in pairs(RemoteSchema) do
		local remote = resolveRemote(schema)
		if remote then
			Remotes[schemaName] = remote
		else
			table.insert(missingRemotes, schemaName)
		end
	end

	local function notify(title, content)
		if Gui and Gui.Notify then
			pcall(function()
				Gui:Notify({ Title = title, Content = content, Duration = 4 })
			end)
		end
	end

	local warnedMissing = {}
	local lastFireTime = {}

	local function fire(schemaName, ...)
		local schema = RemoteSchema[schemaName]
		if not schema then
			return false, "unknown schema"
		end
		local remote = Remotes[schemaName]
		if not remote then
			if not warnedMissing[schemaName] then
				warnedMissing[schemaName] = true
				notify("Missing Remote", schemaName .. " is not available.")
			end
			return false, "remote missing"
		end
		local now = tick()
		if lastFireTime[schemaName] and now - lastFireTime[schemaName] < schema.minInterval then
			return false, "rate limited"
		end
		lastFireTime[schemaName] = now
		local args = { ... }
		local ok, result = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args))
			elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(args))
				return true
			end
			return false
		end)
		return ok, result
	end

	do
		local foundCount = 0
		for _ in pairs(Remotes) do
			foundCount = foundCount + 1
		end
		local sampleMissing = ""
		for i = 1, math.min(3, #missingRemotes) do
			sampleMissing = sampleMissing .. (i > 1 and ", " or "") .. missingRemotes[i]
		end
		notify("Remote Health Check", string.format("%d/%d remotes resolved. Missing: %s", foundCount, foundCount + #missingRemotes, sampleMissing == "" and "none" or sampleMissing))
	end

	local connections = {}
	local generations = {}
	local jobs = {}
	local schedulerBusy = false
	local originPosition = nil
	local activeTween = nil
	local destinationMarker = nil
	local currentJob = nil
	local cancelCurrentMove = false
	local lastClickNotify = 0

	local function track(conn)
		table.insert(connections, conn)
		return conn
	end

	local function getCharacter()
		local char = LocalPlayer.Character
		if not char then
			return nil, nil, nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return nil, nil, nil
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return nil, nil, nil
		end
		return char, humanoid, root
	end

	local loopErrorAt = {}
	local function notifyLoopError(name, err)
		if not loopErrorAt[name] or tick() - loopErrorAt[name] > 5 then
			loopErrorAt[name] = tick()
			notify("Loop Error", name .. ": " .. tostring(err))
		end
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generations[name] = (generations[name] or 0) + 1
		local myGen = generations[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generations[name] == myGen do
				local ok, err = pcall(fn)
				if not ok then
					notifyLoopError(name, err)
				end
				if generations[name] ~= myGen then
					break
				end
				local waitTime = intervalFn and intervalFn() or 1
				task.wait(math.max(0.05, waitTime))
			end
		end)
	end

	local function cancelTween()
		if activeTween then
			pcall(function()
				activeTween:Cancel()
				activeTween:Destroy()
			end)
			activeTween = nil
		end
	end

	local function getOrCreateMarker()
		if destinationMarker and destinationMarker.Parent then
			return destinationMarker
		end
		local marker = Instance.new("Part")
		marker.Name = "BulbGuiDestinationMarker"
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(0, 255, 100)
		marker.Size = Vector3.new(2, 2, 2)
		marker.Transparency = 0.3
		marker.Parent = workspace
		destinationMarker = marker
		return marker
	end

	local function showMarker(pos)
		if not State.showDestinationMarker then
			return
		end
		local marker = getOrCreateMarker()
		marker.Position = pos
		marker.Transparency = 0.3
	end

	local function hideMarker()
		if destinationMarker then
			destinationMarker.Transparency = 1
		end
	end

	local function destroyMarker()
		if destinationMarker then
			pcall(function()
				destinationMarker:Destroy()
			end)
			destinationMarker = nil
		end
	end

	local function moveTeleport(targetPos)
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		cancelTween()
		root.CFrame = CFrame.new(targetPos)
		return true
	end

	local function moveTween(targetPos)
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		cancelTween()
		local distance = (root.Position - targetPos).Magnitude
		local duration = math.max(0.1, distance / math.max(1, State.tweenSpeed))
		local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		local tween = TweenService:Create(root, tweenInfo, { CFrame = CFrame.new(targetPos) })
		activeTween = tween
		local finished = false
		tween.Completed:Connect(function()
			finished = true
		end)
		tween:Play()
		local startTime = tick()
		while not finished and tick() - startTime < duration + State.moveTimeout do
			task.wait(0.1)
			if cancelCurrentMove then
				cancelTween()
				return false
			end
			if not activeTween then
				return false
			end
			if not root or not root.Parent then
				cancelTween()
				return false
			end
		end
		cancelTween()
		return finished
	end

	local function moveClickToMove(targetPos)
		local _, humanoid, root = getCharacter()
		if not humanoid or not root then
			return false
		end
		if State.usePathfinding then
			local path = PathfindingService:CreatePath({
				AgentRadius = 2,
				AgentHeight = 5,
				AgentCanJump = true,
			})
			local ok = pcall(function()
				path:ComputeAsync(root.Position, targetPos)
			end)
			if not ok or path.Status ~= Enum.PathStatus.Success then
				return false
			end
			local waypoints = path:GetWaypoints()
			for i = 2, #waypoints do
				if cancelCurrentMove then
					humanoid:MoveTo(root.Position)
					return false
				end
				if not root or not root.Parent then
					return false
				end
				local wp = waypoints[i]
				if wp.Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
				humanoid:MoveTo(wp.Position)
				local startTime = tick()
				local reached = false
				local conn = humanoid.MoveToFinished:Connect(function()
					reached = true
				end)
				while not reached and tick() - startTime < State.moveTimeout do
					task.wait(0.1)
					if cancelCurrentMove then
						conn:Disconnect()
						humanoid:MoveTo(root.Position)
						return false
					end
					if not root or not root.Parent then
						conn:Disconnect()
						return false
					end
				end
				conn:Disconnect()
				if not reached then
					return false
				end
			end
			return true
		else
			local startTime = tick()
			local reached = false
			local conn = humanoid.MoveToFinished:Connect(function()
				reached = true
			end)
			humanoid:MoveTo(targetPos)
			while not reached and tick() - startTime < State.moveTimeout do
				task.wait(0.1)
				if cancelCurrentMove then
					conn:Disconnect()
					humanoid:MoveTo(root.Position)
					return false
				end
				if not root or not root.Parent then
					conn:Disconnect()
					return false
				end
			end
			conn:Disconnect()
			return reached
		end
	end

	local function moveTo(targetPos)
		local method = State.movementMethod
		if method == "Teleport" then
			return moveTeleport(targetPos)
		elseif method == "Tween" then
			return moveTween(targetPos)
		elseif method == "Click To Move" then
			local ok = moveClickToMove(targetPos)
			if not ok and not cancelCurrentMove then
				ok = moveTween(targetPos)
			end
			return ok
		end
		return false
	end

	local function enqueueJob(owner, priority, jobSpec)
		for _, job in ipairs(jobs) do
			if job.owner == owner and job.target == jobSpec.target then
				return false
			end
		end
		table.insert(jobs, {
			owner = owner, priority = priority, run = jobSpec.run,
			target = jobSpec.target, submittedAt = tick(), requeued = false,
		})
		table.sort(jobs, function(a, b)
			if a.priority == b.priority then
				return a.submittedAt < b.submittedAt
			end
			return a.priority < b.priority
		end)
		return true
	end

	local function removeJobs(owner)
		for i = #jobs, 1, -1 do
			if jobs[i].owner == owner then
				table.remove(jobs, i)
			end
		end
	end

	local function preemptForManualClick()
		if not schedulerBusy or not currentJob then
			return
		end
		if currentJob.owner == "ManualClick" or currentJob.owner == "ManualMove" then
			return
		end
		if currentJob.owner == "Finish" then
			return
		end
		cancelCurrentMove = true
		if not currentJob.requeued then
			currentJob.requeued = true
			table.insert(jobs, currentJob)
			table.sort(jobs, function(a, b)
				if a.priority == b.priority then
					return a.submittedAt < b.submittedAt
				end
				return a.priority < b.priority
			end)
		end
		task.delay(0.3, function()
			cancelCurrentMove = false
		end)
	end

	setLoop("MovementScheduler", true, function()
		return 0.1
	end, function()
		if #jobs == 0 then
			if schedulerBusy then
				schedulerBusy = false
				if originPosition then
					local _, _, root = getCharacter()
					if root then
						pcall(function()
							root.CFrame = CFrame.new(originPosition)
						end)
					end
					originPosition = nil
				end
			end
			return
		end
		if not schedulerBusy then
			schedulerBusy = true
			local _, _, root = getCharacter()
			if root then
				originPosition = root.Position
			end
		end
		local job = jobs[1]
		if not job then
			return
		end
		table.remove(jobs, 1)
		currentJob = job
		local ok, err = pcall(job.run)
		currentJob = nil
		if not ok then
			notify("Job Error", tostring(err))
		end
	end)

	track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not State.clickDestinationEnabled then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local ray
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local mousePos = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
		else
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local char = LocalPlayer.Character
		params.FilterDescendantsInstances = char and { char } or {}
		local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result then
			if tick() - lastClickNotify > 5 then
				lastClickNotify = tick()
				notify("Click Destination", "No valid destination")
			end
			return
		end
		local _, humanoid, root = getCharacter()
		if not root or not humanoid then
			return
		end
		local hipHeight = humanoid.HipHeight or 2
		local rootSize = root.Size.Y or 2
		local targetPos = result.Position + Vector3.new(0, hipHeight + rootSize / 2, 0)
		showMarker(targetPos)
		removeJobs("ManualClick")
		preemptForManualClick()
		enqueueJob("ManualClick", 0, {
			target = tostring(targetPos),
			run = function()
				moveTo(targetPos)
				hideMarker()
			end,
		})
	end))

	local statsDirty = true
	local statsConnections = {}

	local function formatValue(v)
		local t = typeof(v)
		if t == "number" then
			local intPart = math.floor(v)
			local s = tostring(intPart)
			local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
			if v ~= intPart then
				formatted = formatted .. "." .. tostring(v - intPart):sub(3)
			end
			return formatted
		elseif t == "string" or t == "boolean" then
			return tostring(v)
		elseif t == "Instance" then
			return v.Name
		else
			return t
		end
	end

	local function rebuildStatListeners()
		for _, c in ipairs(statsConnections) do
			pcall(function()
				c:Disconnect()
			end)
		end
		statsConnections = {}
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		if leaderstats then
			table.insert(statsConnections, leaderstats.ChildAdded:Connect(function()
				statsDirty = true
			end))
			table.insert(statsConnections, leaderstats.ChildRemoved:Connect(function()
				statsDirty = true
			end))
			for _, child in ipairs(leaderstats:GetChildren()) do
				if child:IsA("ValueBase") then
					table.insert(statsConnections, child.Changed:Connect(function()
						statsDirty = true
					end))
				end
			end
		end
		table.insert(statsConnections, LocalPlayer.AttributeChanged:Connect(function()
			statsDirty = true
		end))
		table.insert(statsConnections, LocalPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				rebuildStatListeners()
			end
		end))
	end

	rebuildStatListeners()

	local function buildLeaderstatsText()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		if not leaderstats then
			return "No data"
		end
		local lines = {}
		for _, child in ipairs(leaderstats:GetChildren()) do
			if child:IsA("ValueBase") then
				table.insert(lines, { name = child.Name, value = child.Value })
			end
		end
		if #lines == 0 then
			return "No data"
		end
		table.sort(lines, function(a, b)
			return a.name < b.name
		end)
		local out = {}
		for _, entry in ipairs(lines) do
			table.insert(out, entry.name .. ": " .. formatValue(entry.value))
		end
		return table.concat(out, "\n")
	end

	local function buildAttributesText()
		local attrs = LocalPlayer:GetAttributes()
		local names = {}
		for name in pairs(attrs) do
			table.insert(names, name)
		end
		if #names == 0 then
			return "No data"
		end
		table.sort(names)
		local out = {}
		for _, name in ipairs(names) do
			table.insert(out, name .. ": " .. formatValue(attrs[name]))
		end
		return table.concat(out, "\n")
	end

	local statisticsTab = Window:CreateTab("Statistics", "rbxassetid://10723407367")
	statisticsTab:CreateSection({ Name = "Live Player State", Description = "Read-only view of local player state. Updates automatically." })
	local leaderstatsParagraph = statisticsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
	local attributesParagraph = statisticsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })

	setLoop("StatisticsRefresh", true, function()
		return 0.75
	end, function()
		if not statsDirty then
			return
		end
		statsDirty = false
		local ok, text = pcall(buildLeaderstatsText)
		leaderstatsParagraph:SetContent(ok and text or "No data")
		local ok2, text2 = pcall(buildAttributesText)
		attributesParagraph:SetContent(ok2 and text2 or "No data")
	end)

	local tabs = { Statistics = statisticsTab }

	local autoWinTab = Window:CreateTab("Auto Win", "rbxassetid://10723407367")
	autoWinTab:CreateSection({ Name = "Win Gate Automation", Description = "Teleports to a win gate and fires GetWinsEvent. Based on spy log verified values." })
	autoWinTab:CreateDropdown({
		Name = "Win Gate",
		Description = "Select which win gate to farm.",
		Options = GameData.WinGateOrder,
		CurrentOption = { State.autoWinGate },
		MultipleOptions = false,
		Flag = "RAW_winGate",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.autoWinGate = k; break end
			else
				State.autoWinGate = option
			end
		end,
	})
	autoWinTab:CreateSlider({
		Name = "Loop Delay",
		Description = "Seconds between win gate cycles.",
		Range = { 0.5, 10 },
		Increment = 0.5,
		CurrentValue = 1,
		Suffix = "s",
		Flag = "RAW_winDelay",
		Callback = function(value)
			State.autoWinDelay = value
		end,
	})

	local autoWinToggle
	autoWinToggle = autoWinTab:CreateToggle({
		Name = "Auto Win",
		Description = "Teleport to the selected win gate and fire GetWinsEvent repeatedly. Movement goes through the scheduler.",
		Flag = "RAW_autoWin",
		CurrentValue = false,
		Callback = function(state)
			State.autoWinEnabled = state
			if state then
				setLoop("AutoWin", true, function()
					local minInterval = RemoteSchema.GetWinsEvent and RemoteSchema.GetWinsEvent.minInterval or 0.1
					return math.max(minInterval, State.autoWinDelay)
				end, function()
					if not State.autoWinEnabled then
						return
					end
					local gateName = State.autoWinGate
					local gate = GameData.WinGates[gateName]
					if not gate or not Remotes.GetWinsEvent then
						return
					end
					local _, _, root = getCharacter()
					if not root then
						return
					end
					enqueueJob("AutoWin", 5, {
						target = gateName,
						run = function()
							local _, _, innerRoot = getCharacter()
							if not innerRoot then
								return
							end
							local moved = true
							if (innerRoot.Position - gate.Position).Magnitude > State.arrivalDistance then
								moved = moveTo(gate.Position)
							end
							if not moved then
								return
							end
							task.wait(0.2)
							fire("GetWinsEvent", gateName, gate.Position.X, gate.Position.Y, gate.Position.Z)
						end,
					})
				end)
			else
				setLoop("AutoWin", false)
				removeJobs("AutoWin")
			end
		end,
	})

	tabs.AutoWin = autoWinTab

	local rewardsTab = Window:CreateTab("Rewards", "rbxassetid://10723407367")
	rewardsTab:CreateSection({ Name = "Daily and Online Rewards", Description = "One-shot claim actions. Server may reject if not ready. Online tiers 5-12 come from Constants.ONLINE_REWARDS_TIME and were not observed in the spy log." })
	rewardsTab:CreateButton({
		Name = "Claim Daily Reward (Day 1)",
		Description = "Fires ClaimDailyReward with argument 1.",
		Interact = "Claim",
		Callback = function()
			local ok = fire("ClaimDailyReward", 1)
			notify("Daily Reward", ok and "Sent." or "Failed.")
		end,
	})
	for i = 1, #GameData.OnlineRewards do
		local tier = i
		local status = tier <= 4 and "Spy log verified." or "From Constants, not in spy log."
		rewardsTab:CreateButton({
			Name = "Claim Online Reward (Tier " .. tier .. ")",
			Description = "Fires ClaimOnlineReward with tierIndex " .. tier .. ". " .. status,
			Interact = "Claim",
			Callback = function()
				local ok = fire("ClaimOnlineReward", tier)
				notify("Online Reward " .. tier, ok and "Sent." or "Failed.")
			end,
		})
	end

	rewardsTab:CreateSection({ Name = "Achievements", Description = "Claim achievement rewards. Achievement IDs sourced from Constants.ACHIEVEMENT_ID. Only Luck_1 and Princess_1 were observed in spy log (Princess_1 is not in Constants)." })
	rewardsTab:CreateDropdown({
		Name = "Achievement",
		Description = "Select an achievement to claim.",
		Options = GameData.AchievementOrder,
		CurrentOption = { State.selectedAchievement },
		MultipleOptions = false,
		Flag = "RAW_achievement",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.selectedAchievement = k; break end
			else
				State.selectedAchievement = option
			end
		end,
	})
	rewardsTab:CreateButton({
		Name = "Claim Selected Achievement",
		Description = "Fires ClaimAchievementEvent with selected achievement id.",
		Interact = "Claim",
		Callback = function()
			local ok = fire("ClaimAchievementEvent", State.selectedAchievement)
			notify("Achievement", ok and "Sent." or "Failed.")
		end,
	})

	rewardsTab:CreateSection({ Name = "Codes", Description = "Redeem known codes via CodesService.RF.RedeemItem." })
	rewardsTab:CreateInput({
		Name = "Code",
		Description = "Code to redeem. Known working: NEW, BOAT.",
		PlaceholderText = "Enter code",
		CurrentValue = "",
		RemoveTextAfterFocusLost = false,
		Flag = "RAW_code",
		Callback = function(text)
			State.selectedCode = text
		end,
	})
	rewardsTab:CreateButton({
		Name = "Redeem Code",
		Description = "Calls RedeemItem with the entered code.",
		Interact = "Redeem",
		Callback = function()
			if State.selectedCode == "" then
				notify("Codes", "Enter a code first.")
				return
			end
			local ok, result = fire("RedeemItem", State.selectedCode)
			notify("Codes", ok and ("Result: " .. tostring(result)) or "Failed.")
		end,
	})

	tabs.Rewards = rewardsTab

	local petsTab = Window:CreateTab("Pets", "rbxassetid://10668518494")
	petsTab:CreateSection({ Name = "Pet Operations", Description = "Client-side pet management actions verified from spy log. Rarity order from Constants.RARITY is available for reference only; equip best is a server-side operation and no client rarity filter is applied here." })
	petsTab:CreateButton({
		Name = "Equip Best Pets",
		Description = "Fires EquipBestPets.",
		Interact = "Equip",
		Callback = function()
			local ok = fire("EquipBestPets")
			notify("Pets", ok and "Sent." or "Failed.")
		end,
	})
	petsTab:CreateButton({
		Name = "Unequip All Pets",
		Description = "Fires UnequipAllPets.",
		Interact = "Unequip",
		Callback = function()
			local ok = fire("UnequipAllPets")
			notify("Pets", ok and "Sent." or "Failed.")
		end,
	})
	petsTab:CreateButton({
		Name = "Enlarge All Pets",
		Description = "Fires EnlargeAllPets.",
		Interact = "Enlarge",
		Callback = function()
			local ok = fire("EnlargeAllPets")
			notify("Pets", ok and "Sent." or "Failed.")
		end,
	})
	petsTab:CreateButton({
		Name = "Hatch Egg_1_1 x1",
		Description = "Fires Hatch with argument Egg_1_1 and quantity 1.",
		Interact = "Hatch",
		Callback = function()
			local ok = fire("Hatch", "Egg_1_1", 1)
			notify("Hatch", ok and "Sent." or "Failed.")
		end,
	})
	petsTab:CreateButton({
		Name = "Hatch Egg_1_1 x10",
		Description = "Fires Hatch with argument Egg_1_1 and quantity 10. Server may cap or reject.",
		Interact = "Hatch 10",
		Callback = function()
			local ok = fire("Hatch", "Egg_1_1", 10)
			notify("Hatch", ok and "Sent." or "Failed.")
		end,
	})

	tabs.Pets = petsTab

	local movementTab = Window:CreateTab("Movement", "rbxassetid://10670424328")
	movementTab:CreateSection({ Name = "Movement Configuration", Description = "Controls how the character moves to destinations." })
	movementTab:CreateDropdown({
		Name = "Movement Method",
		Description = "How the character moves to destinations.",
		Options = { "Teleport", "Tween", "Click To Move" },
		CurrentOption = { State.movementMethod },
		MultipleOptions = false,
		Flag = "RAW_movementMethod",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.movementMethod = k; break end
			else
				State.movementMethod = option
			end
		end,
	})
	movementTab:CreateToggle({
		Name = "Click Destination",
		Description = "When ON, clicks/taps set a destination and the character moves there. Default OFF.",
		Flag = "RAW_clickDest",
		CurrentValue = false,
		Callback = function(state)
			State.clickDestinationEnabled = state
			if not state then
				removeJobs("ManualClick")
			end
		end,
	})
	movementTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Displays a neon marker at the destination.",
		Flag = "RAW_showMarker",
		CurrentValue = true,
		Callback = function(state)
			State.showDestinationMarker = state
			if not state then
				hideMarker()
			end
		end,
	})
	movementTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Use PathfindingService for Click To Move method.",
		Flag = "RAW_usePathfinding",
		CurrentValue = false,
		Callback = function(state)
			State.usePathfinding = state
		end,
	})
	movementTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Studs per second when using Tween method.",
		Range = { 10, 500 },
		Increment = 10,
		CurrentValue = 60,
		Suffix = " studs/s",
		Flag = "RAW_tweenSpeed",
		Callback = function(value)
			State.tweenSpeed = value
		end,
	})
	movementTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance in studs considered as arrived.",
		Range = { 1, 20 },
		Increment = 1,
		CurrentValue = 4,
		Suffix = " studs",
		Flag = "RAW_arrivalDistance",
		Callback = function(value)
			State.arrivalDistance = value
		end,
	})
	movementTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Seconds before a stuck movement is cancelled.",
		Range = { 1, 60 },
		Increment = 1,
		CurrentValue = 10,
		Suffix = "s",
		Flag = "RAW_moveTimeout",
		Callback = function(value)
			State.moveTimeout = value
		end,
	})

	movementTab:CreateSection({ Name = "Direct Movement", Description = "Move to known verified positions." })
	movementTab:CreateDropdown({
		Name = "Target Win Gate",
		Description = "Select which win gate to move to.",
		Options = GameData.WinGateOrder,
		CurrentOption = { State.selectedMoveGate },
		MultipleOptions = false,
		Flag = "RAW_moveGate",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.selectedMoveGate = k; break end
			else
				State.selectedMoveGate = option
			end
		end,
	})
	movementTab:CreateButton({
		Name = "Move To Selected",
		Description = "Submits a movement job to the selected win gate.",
		Interact = "Move",
		Callback = function()
			local gate = GameData.WinGates[State.selectedMoveGate]
			if not gate then
				notify("Movement", "Unknown win gate.")
				return
			end
			showMarker(gate.Position)
			enqueueJob("ManualMove", 1, {
				target = State.selectedMoveGate,
				run = function()
					moveTo(gate.Position)
					hideMarker()
				end,
			})
		end,
	})
	movementTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels manual movement jobs and stops active tweens.",
		Interact = "Cancel",
		Callback = function()
			removeJobs("ManualClick")
			removeJobs("ManualMove")
			cancelTween()
			hideMarker()
		end,
	})
	tabs.Movement = movementTab

	local settingsTab = Window:CreateTab("Settings", "rbxassetid://10723407367")
	settingsTab:CreateSection({ Name = "Game Settings", Description = "Toggles that call SettingsService.ChangeSetting. Setting names sourced from Constants.SETTINGS_ID." })
	settingsTab:CreateDropdown({
		Name = "Setting",
		Description = "Select which setting to change.",
		Options = GameData.SettingsOrder,
		CurrentOption = { State.selectedSetting },
		MultipleOptions = false,
		Flag = "RAW_setting",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.selectedSetting = k; break end
			else
				State.selectedSetting = option
			end
		end,
	})
	settingsTab:CreateToggle({
		Name = "Setting Value",
		Description = "Boolean value to send for the selected setting.",
		Flag = "RAW_settingValue",
		CurrentValue = true,
		Callback = function(state)
			State.settingValue = state
		end,
	})
	settingsTab:CreateButton({
		Name = "Apply Setting",
		Description = "Fires ChangeSetting with the selected setting name and value.",
		Interact = "Apply",
		Callback = function()
			local ok = fire("ChangeSetting", State.selectedSetting, State.settingValue)
			notify("Settings", ok and "Sent." or "Failed.")
		end,
	})

	settingsTab:CreateSection({ Name = "Potions", Description = "Use verified potions. Potion IDs and last-time values sourced from Constants.POTION_ID and Constants.POTION_LAST_TIME." })
	settingsTab:CreateDropdown({
		Name = "Potion",
		Description = "Select which potion to use.",
		Options = GameData.PotionOrder,
		CurrentOption = { State.selectedPotion },
		MultipleOptions = false,
		Flag = "RAW_potion",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.selectedPotion = k; break end
			else
				State.selectedPotion = option
			end
		end,
	})
	settingsTab:CreateButton({
		Name = "Use Selected Potion",
		Description = "Fires UsePotion with the selected potion id.",
		Interact = "Use",
		Callback = function()
			local ok = fire("UsePotion", State.selectedPotion)
			notify("Potion", ok and "Sent." or "Failed.")
		end,
	})
	tabs.Settings = settingsTab

	local rebirthTab = Window:CreateTab("Rebirth and Progress", "rbxassetid://10723407367")
	rebirthTab:CreateSection({ Name = "Rebirth", Description = "Rebirth actions and progress tracking." })
	rebirthTab:CreateButton({
		Name = "Rebirth",
		Description = "Calls RebirthService.RF.Rebirth. Server validates cost and requirements.",
		Interact = "Rebirth",
		Callback = function()
			local ok, result = fire("Rebirth")
			notify("Rebirth", ok and ("Result: " .. tostring(result)) or "Failed.")
		end,
	})
	rebirthTab:CreateSection({ Name = "Progression", Description = "Master automation toggle and progress summary." })
	local nextGoalParagraph = rebirthTab:CreateParagraph({
		Title = "Next Goal",
		Content = "Reading current state...",
	})

	local autoProgressToggle
	autoProgressToggle = rebirthTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Master toggle. Enables the verified automation chain (currently Auto Win).",
		Flag = "RAW_autoProgress",
		CurrentValue = false,
		Callback = function(state)
			State.autoProgressEnabled = state
			if autoWinToggle then
				pcall(function()
					autoWinToggle:Set(state)
				end)
			end
		end,
	})

	setLoop("NextGoal", true, function()
		return 1
	end, function()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		local lines = {}
		if leaderstats then
			for _, stat in ipairs(leaderstats:GetChildren()) do
				if stat:IsA("ValueBase") then
					table.insert(lines, stat.Name .. ": " .. formatValue(stat.Value))
				end
			end
		end
		if #lines == 0 then
			nextGoalParagraph:SetContent("No data")
		else
			table.sort(lines)
			table.insert(lines, "")
			table.insert(lines, "Cost formulas not in provided files.")
			table.insert(lines, "Rebirth and unlock milestones cannot be computed.")
			nextGoalParagraph:SetContent(table.concat(lines, "\n"))
		end
	end)

	tabs.Rebirth = rebirthTab

	local utilsTab = Window:CreateTab("Utils", "rbxassetid://10723407367")
	utilsTab:CreateSection({ Name = "Global Controls", Description = "Master controls for all automations." })
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns off every automation toggle and clears pending jobs.",
		Interact = "Stop All",
		Callback = function()
			if autoWinToggle then
				pcall(function() autoWinToggle:Set(false) end)
			end
			if autoProgressToggle then
				pcall(function() autoProgressToggle:Set(false) end)
			end
			State.autoWinEnabled = false
			State.autoProgressEnabled = false
			for name, _ in pairs(generations) do
				if name ~= "StatisticsRefresh" and name ~= "MovementScheduler" and name ~= "NextGoal" then
					setLoop(name, false)
				end
			end
			for i = #jobs, 1, -1 do
				table.remove(jobs, i)
			end
			cancelTween()
			hideMarker()
			notify("Utils", "All automation stopped.")
		end,
	})
	tabs.Utils = utilsTab

	local experimentalTab = Window:CreateTab("Experimental", "rbxassetid://10723407367")
	experimentalTab:CreateSection({ Name = "Partially Verified Remotes", Description = "Remotes with partially verified parameters only from spy log. Server requirements unknown. May be rejected." })

	experimentalTab:CreateDropdown({
		Name = "Area",
		Description = "Select which area to use for contest and fight actions. Areas from Constants.AREA_NAME.",
		Options = GameData.AreaOrder,
		CurrentOption = { State.selectedArea },
		MultipleOptions = false,
		Flag = "RAW_area",
		Callback = function(option)
			if type(option) == "table" then
				for k in pairs(option) do State.selectedArea = k; break end
			else
				State.selectedArea = option
			end
		end,
	})
	experimentalTab:CreateButton({ Name = "Join Contest", Description = "Fires JoinContest with selected area. May require proximity.", Interact = "Join", Callback = function()
		local ok = fire("JoinContest", State.selectedArea)
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Quit Contest", Description = "Fires QuitContestEvent with selected area.", Interact = "Quit", Callback = function()
		local ok = fire("QuitContestEvent", State.selectedArea)
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Auto Fight Start", Description = "Fires AutoFightStart with selected area.", Interact = "Start", Callback = function()
		local ok = fire("AutoFightStart", State.selectedArea)
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Auto Fight Stop", Description = "Fires AutoFightStop.", Interact = "Stop", Callback = function()
		local ok = fire("AutoFightStop")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Auto Train Treadmill_1_1", Description = "Fires AutoTrainStart with Treadmill_1_1.", Interact = "Start", Callback = function()
		local ok = fire("AutoTrainStart", "Treadmill_1_1")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Auto Train Stop", Description = "Fires AutoTrainStop with LocalPlayer.", Interact = "Stop", Callback = function()
		local ok = fire("AutoTrainStop", LocalPlayer)
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Start Train Treadmill_1_1", Description = "Fires StartTrainEvent with Treadmill_1_1.", Interact = "Start", Callback = function()
		local ok = fire("StartTrainEvent", "Treadmill_1_1")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Run Train Treadmill_1_1", Description = "Fires RunTrain with Treadmill_1_1.", Interact = "Run", Callback = function()
		local ok = fire("RunTrain", "Treadmill_1_1")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Stop Train", Description = "Fires StopTrainEvent.", Interact = "Stop", Callback = function()
		local ok = fire("StopTrainEvent")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Start Spin", Description = "Invokes StartSpin on SpinningWheelService. Cooldown per Constants: 86400s.", Interact = "Spin", Callback = function()
		local ok = fire("StartSpin")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Unlock Boat_102", Description = "Fires UnlockBoatEvent with Boat_102.", Interact = "Unlock", Callback = function()
		local ok = fire("UnlockBoatEvent", "Boat_102")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Unlock Partner_1", Description = "Fires UnlockPrincess with Partner_1.", Interact = "Unlock", Callback = function()
		local ok = fire("UnlockPrincess", "Partner_1")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Buy Trail White", Description = "Fires BuyTrailEvent with White.", Interact = "Buy", Callback = function()
		local ok = fire("BuyTrailEvent", "White")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Upgrade Engine_101", Description = "Fires UpgradeEngine with Engine_101.", Interact = "Upgrade", Callback = function()
		local ok = fire("UpgradeEngine", "Engine_101")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Unlock Engine_101", Description = "Fires UnlockEngine with Engine_101 and Wins.", Interact = "Unlock", Callback = function()
		local ok = fire("UnlockEngine", "Engine_101", "Wins")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })

	experimentalTab:CreateSection({ Name = "Tutorial Remotes", Description = "Tutorial steps from spy log and Constants.TutorialConfig." })
	experimentalTab:CreateButton({ Name = "Complete Tutorial Step Upgrade_Engine_101", Description = "Fires CompleteTutorialStep with Upgrade_Engine_101.", Interact = "Send", Callback = function()
		local ok = fire("CompleteTutorialStep", "Upgrade_Engine_101")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Complete Tutorial Step Unlock_Partner_1", Description = "Fires CompleteTutorialStep with Unlock_Partner_1.", Interact = "Send", Callback = function()
		local ok = fire("CompleteTutorialStep", "Unlock_Partner_1")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Complete Tutorial Step Core_HatchFirstEgg", Description = "Fires CompleteTutorialStep with Core_HatchFirstEgg.", Interact = "Send", Callback = function()
		local ok = fire("CompleteTutorialStep", "Core_HatchFirstEgg")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Complete Tutorial Step Unlock_Boat_102", Description = "Fires CompleteTutorialStep with Unlock_Boat_102.", Interact = "Send", Callback = function()
		local ok = fire("CompleteTutorialStep", "Unlock_Boat_102")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	experimentalTab:CreateButton({ Name = "Complete Tutorial End Message", Description = "Fires CompleteTutorialEndMessage.", Interact = "Send", Callback = function()
		local ok = fire("CompleteTutorialEndMessage")
		notify("Experimental", ok and "Sent." or "Failed.")
	end })
	tabs.Experimental = experimentalTab

	local function unload()
		for name, _ in pairs(generations) do
			generations[name] = (generations[name] or 0) + 1
		end
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		connections = {}
		for _, conn in ipairs(statsConnections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		statsConnections = {}
		cancelTween()
		destroyMarker()
		for i = #jobs, 1, -1 do
			table.remove(jobs, i)
		end
		schedulerBusy = false
		originPosition = nil
		currentJob = nil
		cancelCurrentMove = false
	end

	return { Tabs = tabs, Unload = unload }
end

return Framework