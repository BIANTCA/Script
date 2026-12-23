local ActionDelay = 1
local PostMoveDelay = 1
local InvokeTimeout = 5
local JobTimeout = 60
local StallTimeout = 8
local BlacklistTime = 30
local MaxStepAttempts = 2

local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local CollectionService = game:GetService("CollectionService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer
	local FlagPrefix = "KN_"

	local Handle = {Tabs = {}, Tab = nil}
	local cleanups, connections, generation = {}, {}, {}
	local unloaded = false

	local function onCleanup(restore)
		cleanups[#cleanups + 1] = restore
	end

	local function track(connection)
		connections[#connections + 1] = connection
		return connection
	end

	function Handle.Unload()
		if unloaded then
			return
		end
		unloaded = true
		for name in pairs(generation) do
			generation[name] += 1
		end
		for index = #cleanups, 1, -1 do
			pcall(cleanups[index])
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(cleanups)
		table.clear(connections)
	end

	local function getEnvironment()
		local ok, environment = pcall(function()
			return getgenv()
		end)
		if ok and type(environment) == "table" then
			return environment
		end
		return _G
	end

	local environment = getEnvironment()
	local guardKey = "KnightFrameworkInstance"
	if type(environment[guardKey]) == "table" and type(environment[guardKey].Unload) == "function" then
		pcall(environment[guardKey].Unload)
	end
	environment[guardKey] = Handle
	onCleanup(function()
		if environment[guardKey] == Handle then
			environment[guardKey] = nil
		end
	end)

	local FarmState = {
		flags = {},
		selections = {},
		numbers = {ArrivalDistance = 4, MoveTimeout = 20, TweenSpeed = 1, WalkSpeed = 24},
		AnimSkip = {},
		status = {},
		action = "Idle",
		blocked = {},
		stagePaused = false,
	}

	local Live = {
		xp = 0,
		wins = 0,
		rebirths = 0,
		levelsReset = 0,
		winsGained = 0,
		quests = nil,
		gifts = nil,
		giftsAt = 0,
		knights = nil,
		serverAutoStarted = false,
	}

	local notifyStamps = {}

	local function notify(title, content)
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = 4})
		end)
	end

	local function notifyOnce(key, title, content, cooldown)
		local now = os.clock()
		if now - (notifyStamps[key] or -1e9) < (cooldown or 30) then
			return
		end
		notifyStamps[key] = now
		notify(title, content)
	end

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
			if node == nil then
				return nil
			end
		end
		return node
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

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				if isActive == nil or isActive() then
					pcall(fn)
				end
				local interval = 0.5
				pcall(function()
					interval = intervalFn()
				end)
				task.wait(math.max(0.05, tonumber(interval) or 0.5))
			end
		end)
	end

	local function planar(a, b)
		return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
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
				return instance:GetPivot()
			end)
			if ok then
				return pivot.Position
			end
		end
		return nil
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		local text
		if value % 1 == 0 then
			text = string.format("%.0f", value)
		else
			text = string.format("%.2f", value)
		end
		local left, digits, right = string.match(text, "^([^%d]*%d)(%d*)(.-)$")
		if not left then
			return text
		end
		return left .. (digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
	end

	local GameData = {
		Configs = {},
		MobAnimData = {},
		MobAttackData = {},
		Inferred = {},
		World = {
			PerWorld = 15,
			WorldStep = 1000,
			Area = {Start = 58, Wall = 174, Step = 148, HalfWidth = 22, FloorY = 0.7},
			HitRange = 10,
			HitArc = 150,
			LockRange = 60,
			AutoAttackRange = 9,
			StopDistance = 4,
		},
		WorldUnlockStage = {[2] = 15, [3] = 30, [4] = 45},
		Rebirths = {BaseLevel = 10, LevelStep = 5, LateFrom = 2, LateLevelStep = 10, SkipPrice = 39},
		RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret"},
		RarityOrderPets = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"},
		Training = {Interval = 0.5, HereRange = 14},
		Clicks = {Cooldown = 0.2, FriendBoost = 0.1, AutoWait = 900, AutoRate = 1, OPAutoTick = 0.05, OPAutoRate = 1},
		Wins = {PadCooldown = 3, RobuxMultiplier = 2, WorldScaleFrom = 4},
		Eggs = {MultiCount = 3, PromptRange = 14},
		Tags = {WinPad = "WinPad", EnemyWall = "EnemyWall", PowerCurtain = "PowerCurtain", TrainingStation = "TrainingStation"},
		Attributes = {
			"Tutorial", "Rebirths", "World", "WorldsUnlocked", "TrainHere", "AutoClicking", "AutoClickFrom",
			"OPAutoClicker", "Hatching", "PetMultiplier", "EggHatchStacks", "ExtraPetSlots", "Setting_EnemyTarget",
		},
		Tutorial = {
			Remote = "Tutorial",
			AdvanceAction = "Advance",
			DoneActions = {"IntroDone", "RebirthDone", "WorldDone"},
			FinalStep = 5,
			Steps = {
				{Step = 1, Text = "Train at the Straw Dummy to reach Level 2!", Requirement = "Level 2", Signal = "Levels.fromXP(XP) >= 2"},
				{Step = 2, Text = "Beat the enemies in Stage 1!", Requirement = "Stage 1 cleared", Signal = "MobsClient.Level(1) left <= 0"},
				{Step = 3, Text = "Step on a Win Pad to collect your Wins!", Requirement = "Win Pad of Stage 1", Signal = "AdjustWins delta > 0 while Tutorial == 3"},
				{Step = 4, Text = "Go to the Bronze Knight and buy it!", Requirement = "Bronze owned", Signal = "KnightsUpdate contains Bronze"},
				{Step = 5, Text = "Hatch your FREE Starter Egg!", Requirement = "Starter egg", Signal = "Hatch(Starter, 1) while Tutorial == 5"},
			},
			KnightId = "Bronze",
			EggId = "Starter",
		},
		Inventory = {
			"Abilities", "AbilitySfx", "Auras", "Boosts", "BossFights", "Classes", "Clicks", "Crates", "DailyRewards",
			"Eggs", "Gifts", "Items", "Knights", "LeaveGift", "Levels", "Maps", "MobAttacks", "Mobs", "Pets", "Potions",
			"Quests", "Rebirths", "Settings", "Shop", "Stages", "Titles", "Training", "Wins", "Worlds",
			"MobAnimData", "MobAttackData", "Tutorial", "World", "Remotes",
		},
	}

	function GameData.bounds(stage)
		local area = GameData.World.Area
		local index = (stage - 1) % GameData.World.PerWorld + 1
		local wall = area.Wall + area.Step * (index - 1)
		local start = area.Start
		if index ~= 1 then
			start = wall - area.Step + 34
		end
		return start, wall
	end

	function GameData.zOf(stage)
		return -GameData.World.WorldStep * math.floor((stage - 1) / GameData.World.PerWorld)
	end

	function GameData.worldOf(stage)
		return math.floor((stage - 1) / GameData.World.PerWorld) + 1
	end

	function GameData.firstStage(world)
		return (world - 1) * GameData.World.PerWorld + 1
	end

	function GameData.rebirthRequirement(number)
		local rebirths = GameData.Rebirths
		local steps = math.max(math.floor(tonumber(number) or 1) - 1, 0)
		if steps <= rebirths.LateFrom then
			return rebirths.BaseLevel + rebirths.LevelStep * steps
		end
		return rebirths.BaseLevel + rebirths.LevelStep * rebirths.LateFrom + rebirths.LateLevelStep * (steps - rebirths.LateFrom)
	end

	function GameData.levelOf(xp)
		local levels = GameData.Configs.Levels
		if levels and type(levels.fromXP) == "function" then
			local ok, level = pcall(levels.fromXP, xp)
			if ok and type(level) == "number" then
				return level
			end
		end
		return 1
	end

	function GameData.stagePower(stage)
		local stages = GameData.Configs.Stages
		local entry = stages and stages.List and stages.List[stage]
		if entry and type(entry.RecommendedPower) == "number" then
			return entry.RecommendedPower
		end
		return nil
	end

	function GameData.rarityRank(name)
		for index, rarity in ipairs(GameData.RarityOrder) do
			if rarity == name then
				return index
			end
		end
		return nil
	end

	local function loadGameData()
		local folder = ReplicatedStorage:WaitForChild("Configs", 5)
		if folder then
			for _, module in ipairs(folder:GetChildren()) do
				if module:IsA("ModuleScript") and module.Name ~= "Shop" then
					local ok, result = pcall(require, module)
					if ok then
						GameData.Configs[module.Name] = result
					end
				end
			end
			local shop = folder:FindFirstChild("Shop")
			if shop then
				task.spawn(function()
					local ok, result = pcall(require, shop)
					if ok then
						GameData.Configs.Shop = result
					end
				end)
			end
		end
		for _, pair in ipairs({{"MobAnimData", GameData.MobAnimData}, {"MobAttackData", GameData.MobAttackData}}) do
			local container = ReplicatedStorage:FindFirstChild(pair[1])
			if container then
				for _, module in ipairs(container:GetChildren()) do
					if module:IsA("ModuleScript") then
						local ok, result = pcall(require, module)
						if ok then
							pair[2][module.Name] = result
						end
					end
				end
			end
		end
	end

	local RemoteSchema = {}

	local function schema(key, path, kind, params, minInterval, status)
		RemoteSchema[key] = {
			path = path,
			kind = kind,
			params = params,
			minInterval = math.max(0.1, minInterval),
			status = status,
			instance = nil,
		}
	end

	schema("Click", {"RemotesFolder", "Click"}, "RemoteEvent", {}, 0.2, "verified")
	schema("KnightSwing", {"KnightSwing"}, "RemoteEvent", {{name = "swingLength", type = "number"}}, 0.4, "verified")
	schema("Tutorial", {"RemotesFolder", "Tutorial"}, "RemoteFunction", {{name = "action", type = "string", values = {"Advance", "IntroDone", "RebirthDone", "WorldDone"}}, {name = "step", type = "number"}}, 0.5, "verified")
	schema("QuestKill", {"RemotesFolder", "QuestKill"}, "RemoteEvent", {}, 0.1, "verified")
	schema("MobKilled", {"RemotesFolder", "MobKilled"}, "RemoteEvent", {{name = "stage", type = "number"}, {name = "position", type = "Vector3"}}, 0.1, "verified")
	schema("BossKilled", {"RemotesFolder", "BossKilled"}, "RemoteEvent", {{name = "bossId", type = "string"}, {name = "position", type = "Vector3"}}, 0.1, "verified")
	schema("MobHit", {"RemotesFolder", "MobHit"}, "RemoteEvent", {{name = "mobId", type = "string"}}, 0.1, "verified")
	schema("KnightAction", {"RemotesFolder", "KnightAction"}, "RemoteEvent", {{name = "knightId", type = "string"}}, 1, "verified")
	schema("Hatch", {"RemotesFolder", "Hatch"}, "RemoteFunction", {{name = "eggId", type = "string"}, {name = "count", type = "number"}}, 1, "verified")
	schema("DailyReward", {"RemotesFolder", "DailyReward"}, "RemoteFunction", {{name = "action", type = "string", values = {"State", "Claim"}}}, 1, "verified")
	schema("GroupRewardClaim", {"RemotesFolder", "GroupRewardClaim"}, "RemoteFunction", {{name = "action", type = "string", values = {"State", "Claim", "Prompted"}}}, 1, "verified")
	schema("Rebirth", {"RemotesFolder", "Rebirth"}, "RemoteFunction", {}, 1, "verified")
	schema("GetTitleCounts", {"RemotesFolder", "GetTitleCounts"}, "RemoteFunction", {}, 1, "verified")
	schema("TrainHere", {"RemotesFolder", "TrainHere"}, "RemoteFunction", {{name = "active", type = "boolean"}}, 1, "verified")
	schema("ClaimQuest", {"RemotesFolder", "ClaimQuest"}, "RemoteFunction", {{name = "period", type = "string", values = {"Daily", "Weekly"}}, {name = "questId", type = "string"}}, 0.5, "verified")
	schema("GiftClaim", {"RemotesFolder", "GiftClaim"}, "RemoteFunction", {{name = "giftId", type = "string"}}, 1, "verified")
	schema("GetItemCounts", {"RemotesFolder", "GetItemCounts"}, "RemoteFunction", {}, 1, "verified")
	schema("GetPotions", {"RemotesFolder", "GetPotions"}, "RemoteFunction", {}, 1, "verified")
	schema("EggAction", {"RemotesFolder", "EggAction"}, "RemoteFunction", {{name = "action", type = "string"}, {name = "eggId", type = "string"}}, 1, "partially verified")
	schema("AuraAction", {"RemotesFolder", "AuraAction"}, "RemoteEvent", {{name = "auraName", type = "string"}, {name = "action", type = "string"}}, 1, "verified")
	schema("PetAction", {"RemotesFolder", "PetAction"}, "RemoteEvent", {{name = "action", type = "string"}, {name = "target", type = "string"}}, 1, "verified")
	schema("PotionAction", {"RemotesFolder", "PotionAction"}, "RemoteEvent", {{name = "action", type = "string"}, {name = "potionId", type = "string"}}, 1, "verified")
	schema("GetData", {"RemotesFolder", "GetData"}, "RemoteFunction", {{name = "key", type = "string"}}, 0.5, "verified")
	schema("AutoClick", {"RemotesFolder", "AutoClick"}, "RemoteFunction", {{name = "enabled", type = "boolean"}}, 1, "verified")
	schema("WorldTravel", {"RemotesFolder", "WorldTravel"}, "RemoteFunction", {{name = "worldId", type = "number"}}, 3, "verified")
	schema("GetQuests", {"RemotesFolder", "GetQuests"}, "RemoteFunction", {}, 1, "verified")
	schema("GetGifts", {"RemotesFolder", "GetGifts"}, "RemoteFunction", {}, 1, "verified")
	schema("EggAutoDelete", {"RemotesFolder", "EggAutoDelete"}, "RemoteFunction", {}, 1, "unverified")
	schema("BossFight", {"RemotesFolder", "BossFight"}, "RemoteEvent", {{name = "action", type = "string", values = {"Join", "Decline"}}}, 1, "verified")
	schema("SetSetting", {"RemotesFolder", "SetSetting"}, "RemoteEvent", {{name = "settingId", type = "string"}, {name = "value", type = "any"}}, 1, "partially verified")
	GameData.Remotes = RemoteSchema

	local remoteSummary = {found = 0, total = 0, missing = {}}

	local function resolveRemotes()
		for key, entry in pairs(RemoteSchema) do
			remoteSummary.total += 1
			entry.instance = resolve(ReplicatedStorage, table.unpack(entry.path))
			if entry.instance then
				remoteSummary.found += 1
			else
				remoteSummary.missing[#remoteSummary.missing + 1] = key
			end
		end
	end

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false
		end
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			local packed = nil
			task.spawn(function()
				packed = table.pack(pcall(function()
					return remote:InvokeServer(table.unpack(args, 1, args.n))
				end))
			end)
			local startedAt = os.clock()
			while packed == nil and os.clock() - startedAt < InvokeTimeout and not unloaded do
				task.wait(0.05)
			end
			if packed == nil or not packed[1] then
				return false
			end
			return true, packed[2], packed[3], packed[4]
		end
		local ok = pcall(function()
			remote:FireServer(table.unpack(args, 1, args.n))
		end)
		return ok
	end

	local RemoteGate = {last = {}}

	function RemoteGate.call(key, ...)
		local entry = RemoteSchema[key]
		if not entry or not entry.instance or entry.status == "unverified" then
			return false
		end
		local now = os.clock()
		if now - (RemoteGate.last[key] or -1e9) < entry.minInterval then
			return false
		end
		RemoteGate.last[key] = now
		return fire(entry.instance, ...)
	end

	local function isEnabled(name)
		local flags = FarmState.flags
		if flags[name] then
			return true
		end
		if name == "EnterStage" or name == "KillMobs" or name == "AdvanceStage" then
			if flags.AutoStage then
				return true
			end
			if name == "KillMobs" and flags.KillAll then
				return true
			end
			if name == "AdvanceStage" and flags.AutoAdvance then
				return true
			end
		end
		local chain = {Tutorial = true, Quests = true, Rewards = true, Hatch = true, Train = true, Rebirth = true, EnterStage = true, KillMobs = true, AdvanceStage = true, AutoClick = true}
		return flags.Master == true and chain[name] == true
	end

	local Priority = {emergency = 1000, manual = 800, progress = 500, chain = 100}

	local Sequencer = {queue = {}, running = nil, token = nil, origin = nil, emergency = 0, deathStamp = 0}
	local Movement = {tween = nil, marker = nil, cancelStamp = 0}
	local Controller = {requests = {}, originals = setmetatable({}, {__mode = "k"})}

	function Sequencer.hasOwner(owner)
		if Sequencer.running and Sequencer.running.owner == owner then
			return true
		end
		for _, job in ipairs(Sequencer.queue) do
			if job.owner == owner then
				return true
			end
		end
		return false
	end

	function Sequencer.submit(job)
		job.created = os.clock()
		if job.owner == "ManualClick" then
			for index = #Sequencer.queue, 1, -1 do
				if Sequencer.queue[index].owner == "ManualClick" then
					table.remove(Sequencer.queue, index)
				end
			end
		elseif Sequencer.hasOwner(job.owner) then
			return false
		end
		Sequencer.queue[#Sequencer.queue + 1] = job
		if job.priority >= Priority.emergency then
			Sequencer.emergency += 1
		end
		local running = Sequencer.running
		if running and Sequencer.token and job.priority >= Priority.manual and running.priority < job.priority then
			Sequencer.token.cancelled = true
			Sequencer.token.reason = "preempt"
		end
		return true
	end

	function Sequencer.pick()
		local bestIndex, bestScore = nil, -1
		local now = os.clock()
		for index, job in ipairs(Sequencer.queue) do
			local score = job.priority
			if job.priority < Priority.progress then
				score += math.min(90, (now - job.created) * 3)
			end
			if score > bestScore then
				bestScore = score
				bestIndex = index
			end
		end
		if bestIndex then
			return table.remove(Sequencer.queue, bestIndex)
		end
		return nil
	end

	function Sequencer.clear()
		table.clear(Sequencer.queue)
		if Sequencer.token then
			Sequencer.token.cancelled = true
			Sequencer.token.reason = "stop"
		end
	end

	onCleanup(Sequencer.clear)

	function Movement.interruptibleWait(seconds, token)
		local untilTime = os.clock() + seconds
		local emergencySeen = Sequencer.emergency
		while os.clock() < untilTime do
			if unloaded or (token and token.cancelled) or not getCharacter() then
				return false
			end
			if Sequencer.emergency ~= emergencySeen and not (token and token.job and token.job.priority >= Priority.emergency) then
				return false
			end
			task.wait(0.1)
		end
		return true
	end

	function Movement.showMarker(position)
		if not FarmState.flags.ShowMarker then
			return
		end
		if not Movement.marker or not Movement.marker.Parent then
			local marker = Instance.new("Part")
			marker.Name = "KnightDestinationMarker"
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(80, 220, 255)
			marker.Parent = Workspace
			Movement.marker = marker
		end
		Movement.marker.Position = position + Vector3.new(0, 1, 0)
		Movement.marker.Transparency = 0.2
	end

	function Movement.hideMarker()
		if Movement.marker then
			Movement.marker.Transparency = 1
		end
	end

	onCleanup(function()
		if Movement.marker then
			pcall(function()
				Movement.marker:Destroy()
			end)
			Movement.marker = nil
		end
	end)

	function Movement.cancelTween()
		if Movement.tween then
			pcall(function()
				Movement.tween:Cancel()
				Movement.tween:Destroy()
			end)
			Movement.tween = nil
		end
	end

	onCleanup(Movement.cancelTween)

	function Movement.cancel()
		Movement.cancelStamp += 1
		Movement.cancelTween()
		Movement.hideMarker()
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
	end

	local function liftOf(humanoid, rootPart)
		if humanoid.RigType == Enum.HumanoidRigType.R15 then
			return humanoid.HipHeight + rootPart.Size.Y / 2
		end
		local leg = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Left Leg")
		local legHeight = leg and leg.Size.Y or 2
		return legHeight + rootPart.Size.Y / 2
	end

	function Movement.walk(target, arrival, timeout, aborted)
		local startedAt = os.clock()
		local lastIssue, lastGoal = 0, nil
		local waypoints, index = nil, 1
		if FarmState.flags.UsePathfinding then
			pcall(function()
				local _, _, rootPart = getCharacter()
				local path = PathfindingService:CreatePath()
				path:ComputeAsync(rootPart.Position, target)
				if path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end)
		end
		local reached = false
		while os.clock() - startedAt < timeout do
			if aborted() then
				break
			end
			local _, humanoid, rootPart = getCharacter()
			if not rootPart then
				break
			end
			if planar(rootPart.Position, target) <= arrival then
				reached = true
				break
			end
			local goal = target
			if waypoints then
				while waypoints[index] and planar(rootPart.Position, waypoints[index].Position) < 3 do
					index += 1
				end
				if waypoints[index] then
					goal = waypoints[index].Position
				end
			end
			if os.clock() - lastIssue >= 1.5 or goal ~= lastGoal then
				humanoid:MoveTo(goal)
				lastIssue = os.clock()
				lastGoal = goal
				if waypoints and waypoints[index] and waypoints[index].Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
			end
			task.wait(0.1)
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
		return reached
	end

	function Movement.glide(target, aborted)
		local multiplier = FarmState.numbers.TweenSpeed or 1
		while true do
			if aborted() then
				return false
			end
			local _, humanoid, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			local offset = target - rootPart.Position
			local distance = offset.Magnitude
			if distance <= 1 then
				return true
			end
			local speed = humanoid.WalkSpeed
			if speed <= 0 then
				speed = 1
			end
			local stepLength = math.min(distance, speed * multiplier)
			local goal = rootPart.Position + offset.Unit * stepLength
			Movement.cancelTween()
			local tween = TweenService:Create(rootPart, TweenInfo.new(stepLength / (speed * multiplier), Enum.EasingStyle.Linear), {CFrame = CFrame.new(goal) * (rootPart.CFrame - rootPart.CFrame.Position)})
			Movement.tween = tween
			tween:Play()
			local startedAt = os.clock()
			while tween.PlaybackState == Enum.PlaybackState.Playing or tween.PlaybackState == Enum.PlaybackState.Begin do
				if aborted() or os.clock() - startedAt > 3 then
					break
				end
				task.wait(0.05)
			end
			Movement.cancelTween()
		end
	end

	function Movement.moveTo(position, token, options)
		options = options or {}
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return false, false
		end
		local method = FarmState.selections.Method or "Click To Move"
		local arrival = options.arrival or FarmState.numbers.ArrivalDistance or 4
		local timeout = FarmState.numbers.MoveTimeout or 20
		local stamp = Movement.cancelStamp
		local function aborted()
			return unloaded or Movement.cancelStamp ~= stamp or (token and token.cancelled) or not getCharacter()
		end
		Movement.showMarker(position)
		local lifted = position + Vector3.new(0, liftOf(humanoid, rootPart), 0)
		local reached, delayed = false, false
		if method == "Click To Move" then
			reached = Movement.walk(position, arrival, timeout, aborted)
			if not reached and not aborted() then
				method = "Tween"
			end
		end
		if method == "Tween" then
			reached = Movement.glide(lifted, aborted)
			delayed = true
		elseif method == "Teleport" then
			local _, _, currentRoot = getCharacter()
			if currentRoot then
				currentRoot.CFrame = CFrame.new(lifted) * (currentRoot.CFrame - currentRoot.CFrame.Position)
				reached = true
			end
			delayed = true
		end
		if delayed and reached then
			Movement.interruptibleWait(PostMoveDelay, token)
		end
		Movement.hideMarker()
		return reached, delayed and reached
	end

	function Controller.request(owner, value)
		Controller.requests[owner] = value
	end

	function Controller.release(owner)
		Controller.requests[owner] = nil
	end

	function Controller.apply()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local wanted = nil
		for _, value in pairs(Controller.requests) do
			wanted = value
		end
		if wanted then
			if Controller.originals[humanoid] == nil then
				Controller.originals[humanoid] = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= wanted then
				humanoid.WalkSpeed = wanted
			end
		elseif Controller.originals[humanoid] ~= nil then
			humanoid.WalkSpeed = Controller.originals[humanoid]
			Controller.originals[humanoid] = nil
		end
	end

	onCleanup(function()
		table.clear(Controller.requests)
		pcall(Controller.apply)
	end)

	local function makeContext(job, token)
		local context = {lastWasMove = false}
		local function alive()
			if unloaded or token.cancelled then
				return false
			end
			if os.clock() - token.startedAt > JobTimeout then
				token.cancelled = true
				token.reason = "timeout"
				return false
			end
			if job.movesCharacter and not getCharacter() then
				token.cancelled = true
				token.reason = "death"
				return false
			end
			return true
		end
		context.alive = alive
		function context.wait(seconds)
			local untilTime = os.clock() + seconds
			while os.clock() < untilTime do
				if not alive() then
					return false
				end
				task.wait(math.min(0.1, math.max(0.02, untilTime - os.clock())))
			end
			return alive()
		end
		function context.moveTo(position, options)
			local ok, delayed = Movement.moveTo(position, token, options)
			context.lastWasMove = delayed == true
			return ok
		end
		function context.fire(key, ...)
			context.lastWasMove = false
			return RemoteGate.call(key, ...)
		end
		return setmetatable(context, {
			__call = function()
				return alive()
			end,
		})
	end

	local Actions = {}

	local function movementActionEnabled()
		for _, action in ipairs(Actions) do
			if action.movesCharacter and isEnabled(action.name) then
				return true
			end
		end
		return false
	end

	local function sequencerStep()
		if Sequencer.running then
			return
		end
		local job = Sequencer.pick()
		if not job then
			if Sequencer.origin and not movementActionEnabled() and getCharacter() then
				local origin = Sequencer.origin
				Sequencer.origin = nil
				Sequencer.submit({
					owner = "ReturnOrigin",
					priority = Priority.chain,
					movesCharacter = true,
					run = function(alive)
						alive.moveTo(origin)
					end,
				})
			end
			return
		end
		local token = {cancelled = false, reason = nil, startedAt = os.clock(), job = job}
		Sequencer.running = job
		Sequencer.token = token
		FarmState.action = job.owner
		if job.movesCharacter and job.priority < Priority.manual and Sequencer.origin == nil and job.owner ~= "ReturnOrigin" then
			local _, _, rootPart = getCharacter()
			if rootPart then
				Sequencer.origin = rootPart.Position
			end
		elseif job.priority >= Priority.manual then
			Sequencer.origin = nil
		end
		local context = makeContext(job, token)
		local ok, failure = pcall(job.run, context)
		if not ok then
			notifyOnce("job_" .. job.owner, "Job Error", job.owner .. ": " .. tostring(failure), 20)
		end
		Sequencer.running = nil
		Sequencer.token = nil
		FarmState.action = "Idle"
		if token.reason == "preempt" and not job.requeued and job.priority < Priority.manual then
			job.requeued = true
			Sequencer.submit(job)
		end
		if token.reason == "death" then
			Sequencer.deathStamp += 1
		end
		if not context.lastWasMove and token.reason ~= "stop" and token.reason ~= "death" then
			Movement.interruptibleWait(ActionDelay, nil)
		end
	end

	local function orchestratorStep()
		if unloaded then
			return
		end
		for _, action in ipairs(Actions) do
			if isEnabled(action.name) and not Sequencer.hasOwner(action.name) then
				local okCan, can = pcall(action.canRun)
				if okCan and can then
					Sequencer.submit({
						owner = action.name,
						priority = action.priority,
						movesCharacter = action.movesCharacter,
						run = action.run,
					})
				end
			end
		end
	end

	local function submitManual(owner, movesCharacter, run)
		return Sequencer.submit({owner = owner, priority = Priority.manual, movesCharacter = movesCharacter, run = run})
	end

	local function currentWorld()
		return math.max(1, math.floor(tonumber(LocalPlayer:GetAttribute("World")) or 1))
	end

	local function currentLevel()
		return GameData.levelOf(Live.xp)
	end

	local function mobsScript()
		return resolve(LocalPlayer, "PlayerScripts", "MobsClient")
	end

	local function levelInfo(stage)
		local script = mobsScript()
		local callable = script and script:FindFirstChild("Level")
		if callable and callable:IsA("BindableFunction") then
			local ok, left, current = pcall(function()
				return callable:Invoke(stage)
			end)
			if ok then
				return left, current
			end
		end
		return nil, nil
	end

	local function wallBroken(stage)
		for _, wall in ipairs(CollectionService:GetTagged(GameData.Tags.EnemyWall)) do
			if wall:GetAttribute("Stage") == stage then
				return wall:GetAttribute("Broken") == true
			end
		end
		return nil
	end

	local function findPad(stage)
		for _, pad in ipairs(CollectionService:GetTagged(GameData.Tags.WinPad)) do
			if pad:GetAttribute("Stage") == stage and pad:GetAttribute("Robux") ~= true then
				return positionOf(pad)
			end
		end
		return nil
	end

	local Stage = {blacklist = {}, clearChecks = {}}

	function Stage.reset()
		table.clear(Stage.blacklist)
		table.clear(Stage.clearChecks)
	end

	function Stage.current()
		local _, current = levelInfo(1)
		return current
	end

	function Stage.isCleared(stage)
		local left = levelInfo(stage)
		local broken = wallBroken(stage)
		local cleared = (left ~= nil and left <= 0) or broken == true
		if cleared then
			Stage.clearChecks[stage] = (Stage.clearChecks[stage] or 0) + 1
		else
			Stage.clearChecks[stage] = 0
		end
		return (Stage.clearChecks[stage] or 0) >= 2
	end

	function Stage.targets(stage)
		local script = mobsScript()
		local callable = script and script:FindFirstChild("Targets")
		local _, _, rootPart = getCharacter()
		if not (callable and rootPart) then
			return {}
		end
		local ok, list = pcall(function()
			return callable:Invoke(rootPart.Position, 200)
		end)
		if not ok or type(list) ~= "table" then
			return {}
		end
		local first, last = GameData.bounds(stage)
		local z = GameData.zOf(stage)
		local now = os.clock()
		local out = {}
		for _, target in ipairs(list) do
			if type(target) == "table" and typeof(target.pos) == "Vector3" and type(target.uid) == "number" and target.uid >= 0 then
				local blockedUntil = Stage.blacklist[target.uid]
				if (not blockedUntil or blockedUntil < now) and target.pos.X >= first - 4 and target.pos.X <= last and math.abs(target.pos.Z - z) < 45 then
					out[#out + 1] = target
				end
			end
		end
		return out
	end

	function Stage.clear(alive, stage)
		local floorY = GameData.World.Area.FloorY
		local lastLeft, lastProgress, idleSince = nil, os.clock(), nil
		local standDistance = GameData.World.AutoAttackRange * 0.9
		while alive() do
			local left = levelInfo(stage)
			if left == nil then
				return false
			end
			if left <= 0 then
				return true
			end
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			local list = Stage.targets(stage)
			table.sort(list, function(a, b)
				return a.dist < b.dist
			end)
			local target = list[1]
			if not target then
				idleSince = idleSince or os.clock()
				if os.clock() - idleSince > 3 then
					return false
				end
				alive.wait(0.3)
			else
				idleSince = nil
				if left ~= lastLeft then
					lastLeft = left
					lastProgress = os.clock()
				end
				if planar(rootPart.Position, target.pos) > standDistance + 0.5 then
					local away = (rootPart.Position - target.pos) * Vector3.new(1, 0, 1)
					local direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(-1, 0, 0)
					alive.moveTo(Vector3.new(target.pos.X + direction.X * standDistance, floorY, target.pos.Z + direction.Z * standDistance))
				end
				if os.clock() - lastProgress > StallTimeout then
					Stage.blacklist[target.uid] = os.clock() + BlacklistTime
					lastProgress = os.clock()
					notifyOnce("stall_" .. stage, "Stage", "A mob did not take damage and was skipped for a while.", 60)
				end
				alive.wait(0.25)
			end
		end
		return false
	end

	function Stage.takePad(alive, stage)
		local floorY = GameData.World.Area.FloorY
		local _, wall = GameData.bounds(stage)
		local z = GameData.zOf(stage)
		local startedReset = Live.levelsReset
		alive.moveTo(Vector3.new(wall + 6, floorY, z))
		local padPosition = findPad(stage) or Vector3.new(wall + 11.5, floorY, z + 14.8)
		alive.moveTo(padPosition, {arrival = 1.5})
		local startedAt = os.clock()
		while alive() and Live.levelsReset == startedReset and os.clock() - startedAt < 12 do
			alive.wait(0.15)
		end
		Stage.reset()
		return Live.levelsReset ~= startedReset
	end

	function Stage.blockedReason(stage)
		local world = GameData.worldOf(stage)
		if stage >= world * GameData.World.PerWorld then
			return nil
		end
		local need = GameData.stagePower(stage + 1)
		if need == nil then
			return "Next stage requirement unknown"
		end
		if Live.xp < need then
			return "Need " .. formatNumber(need) .. " power for stage " .. (stage + 1)
		end
		return nil
	end

	local TriggerMap = {["5%"] = 5, ["10%"] = 10, ["20%"] = 20, ["30%"] = 30, ["50%"] = 50, ["70%"] = 70, ["90%"] = 90}

	local function triggerPercent()
		return TriggerMap[FarmState.selections.HealthTrigger or "20%"] or 20
	end

	local function healthLow()
		local _, humanoid = getCharacter()
		if not humanoid then
			return false
		end
		return humanoid.Health <= humanoid.MaxHealth * (1 - triggerPercent() / 100)
	end

	function Stage.proceed(alive, stage)
		local floorY = GameData.World.Area.FloorY
		local lastOfWorld = GameData.worldOf(stage) * GameData.World.PerWorld
		if stage >= lastOfWorld or healthLow() then
			Stage.takePad(alive, stage)
			if not FarmState.flags.LoopLastStage then
				FarmState.stagePaused = true
			end
			return
		end
		local waitedAt = os.clock()
		while alive() and wallBroken(stage) == false and os.clock() - waitedAt < 4 do
			alive.wait(0.2)
		end
		local nextStage = stage + 1
		local nextStart, nextWall = GameData.bounds(nextStage)
		alive.moveTo(Vector3.new((nextStart + nextWall) / 2, floorY, GameData.zOf(nextStage)))
		Stage.reset()
	end

	local function tutorialStep()
		local value = LocalPlayer:GetAttribute("Tutorial")
		if type(value) == "number" and value >= 1 and value <= GameData.Tutorial.FinalStep then
			return value
		end
		return nil
	end

	local function tutorialActive()
		return isEnabled("Tutorial") and tutorialStep() ~= nil and not FarmState.blocked.Tutorial
	end

	local function findDisplayKnight(knightId)
		for _, descendant in ipairs(Workspace:GetDescendants()) do
			if descendant.Name == "DisplayKnight" and descendant:GetAttribute("KnightId") == knightId then
				return descendant
			end
		end
		return nil
	end

	local standCache = {at = -1e9, list = {}}

	local function eggStands()
		if os.clock() - standCache.at < 3 then
			return standCache.list
		end
		local list = {}
		for _, folder in ipairs(Workspace:GetDescendants()) do
			if folder.Name == "Eggs" and folder.Parent and folder.Parent.Name == "Area3" then
				for _, stand in ipairs(folder:GetChildren()) do
					if stand:IsA("Model") and type(stand:GetAttribute("Egg")) == "string" then
						list[#list + 1] = stand
					end
				end
			end
		end
		standCache.at = os.clock()
		standCache.list = list
		return list
	end

	local function findEggStand(eggId)
		for _, stand in ipairs(eggStands()) do
			if stand:GetAttribute("Egg") == eggId then
				return stand
			end
		end
		return nil
	end

	local function standPosition(stand)
		local base = stand:FindFirstChild("Base")
		return positionOf(base) or positionOf(stand)
	end

	local function hatchOnce(alive, eggId, count)
		local ok, pets = alive.fire("Hatch", eggId, count)
		return ok and type(pets) == "table"
	end

	local Tutorial = {attempts = {}}

	local function tutorialAdvance(alive, step)
		local before = LocalPlayer:GetAttribute("Tutorial")
		local ok, result = alive.fire("Tutorial", GameData.Tutorial.AdvanceAction, step)
		local deadline = os.clock() + 3
		while alive() and os.clock() < deadline do
			if LocalPlayer:GetAttribute("Tutorial") ~= before then
				return true
			end
			alive.wait(0.2)
		end
		return ok and result == step + 1
	end

	local function tutorialRun(alive)
		local step = tutorialStep()
		if not step then
			return
		end
		local floorY = GameData.World.Area.FloorY
		if step == 1 then
			if currentLevel() < 2 then
				local ok = alive.fire("TrainHere", true)
				if ok then
					local startedAt = os.clock()
					while alive() and currentLevel() < 2 and os.clock() - startedAt < 45 do
						alive.wait(0.5)
					end
					alive.fire("TrainHere", false)
				end
			end
			if currentLevel() >= 2 then
				tutorialAdvance(alive, 1)
			end
		elseif step == 2 or step == 3 then
			if Stage.current() == nil then
				alive.moveTo(Vector3.new(52, floorY, GameData.zOf(1)))
			end
			local left = levelInfo(1)
			if left and left > 0 then
				Stage.clear(alive, 1)
			end
			if step == 2 then
				local after = levelInfo(1)
				if after ~= nil and after <= 0 then
					tutorialAdvance(alive, 2)
				end
			else
				local before = Live.winsGained
				Stage.takePad(alive, 1)
				if Live.winsGained > before then
					tutorialAdvance(alive, 3)
				end
			end
		elseif step == 4 then
			local function owned()
				for _, id in ipairs(Live.knights or {}) do
					if id == GameData.Tutorial.KnightId then
						return true
					end
				end
				return false
			end
			if not owned() then
				local knightConfig = GameData.Configs.Knights
				local cost = 1
				if knightConfig and knightConfig.List then
					for _, knight in ipairs(knightConfig.List) do
						if knight.Id == GameData.Tutorial.KnightId and type(knight.Cost) == "number" then
							cost = knight.Cost
						end
					end
				end
				if Live.wins >= cost then
					local model = findDisplayKnight(GameData.Tutorial.KnightId)
					local position = model and positionOf(model)
					if position then
						local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
						local range = prompt and prompt.MaxActivationDistance or 10
						alive.moveTo(Vector3.new(position.X, floorY, position.Z), {arrival = range * 0.6})
						alive.fire("KnightAction", GameData.Tutorial.KnightId)
						alive.wait(1.5)
					end
				end
			end
			if owned() then
				tutorialAdvance(alive, 4)
			end
		elseif step == 5 then
			local stand = findEggStand(GameData.Tutorial.EggId)
			local position = stand and standPosition(stand)
			if position then
				alive.moveTo(Vector3.new(position.X, floorY, position.Z), {arrival = GameData.Eggs.PromptRange * 0.6})
				hatchOnce(alive, GameData.Tutorial.EggId, 1)
				alive.wait(1.5)
			end
		end
		if tutorialStep() == step then
			Tutorial.attempts[step] = (Tutorial.attempts[step] or 0) + 1
			if Tutorial.attempts[step] >= MaxStepAttempts then
				FarmState.blocked.Tutorial = true
				notifyOnce("tutorial_blocked", "Progress Skip", "Tutorial step " .. step .. " did not change. Auto Tutorial paused until toggled again.", 30)
			end
		else
			Tutorial.attempts[step] = 0
		end
	end

	local Hatching = {status = "Idle"}

	local function selectedEgg()
		local eggs = GameData.Configs.Eggs
		local name = FarmState.selections.Egg
		if not (eggs and eggs.List and name) then
			return nil
		end
		for _, egg in ipairs(eggs.List) do
			if egg.Name == name and egg.Currency == "Wins" and egg.Prompt then
				return egg
			end
		end
		return nil
	end

	local function hatchCount()
		if FarmState.selections.HatchAmount == "Multi Open" then
			local eggs = GameData.Configs.Eggs
			if eggs and type(eggs.multiCount) == "function" then
				local ok, count = pcall(eggs.multiCount, LocalPlayer)
				if ok and type(count) == "number" and count >= 1 then
					return math.floor(count)
				end
			end
			return GameData.Eggs.MultiCount
		end
		return 1
	end

	local function hatchReady()
		local egg = selectedEgg()
		if not egg then
			Hatching.status = "No Wins egg selected"
			return false
		end
		local minimum = GameData.rarityRank(FarmState.selections.MinRarity or "Common") or 1
		local rank = GameData.rarityRank(egg.Rarity)
		if rank == nil or rank < minimum then
			Hatching.status = "Rarity below minimum"
			return false
		end
		if type(egg.Price) ~= "number" or Live.wins < egg.Price * hatchCount() then
			Hatching.status = "Not enough Wins"
			return false
		end
		if not findEggStand(egg.Id) then
			Hatching.status = "No stand for " .. egg.Name .. " found"
			return false
		end
		Hatching.status = "Ready"
		return true
	end

	local function rebirthState()
		local rebirths = tonumber(LocalPlayer:GetAttribute("Rebirths")) or Live.rebirths
		local required = GameData.rebirthRequirement(rebirths + 1)
		return rebirths, required, currentLevel()
	end

	Actions[#Actions + 1] = {
		name = "Tutorial",
		priority = Priority.progress,
		movesCharacter = true,
		canRun = function()
			return tutorialStep() ~= nil and not FarmState.blocked.Tutorial
		end,
		run = tutorialRun,
	}

	Actions[#Actions + 1] = {
		name = "EnterStage",
		priority = Priority.chain + 40,
		movesCharacter = true,
		canRun = function()
			if FarmState.stagePaused or tutorialActive() then
				return false
			end
			local _, _, rootPart = getCharacter()
			if not rootPart or Stage.current() ~= nil then
				return false
			end
			local first = GameData.firstStage(currentWorld())
			return rootPart.Position.X < 40 and math.abs(rootPart.Position.Z - GameData.zOf(first)) <= 80
		end,
		run = function(alive)
			local first = GameData.firstStage(currentWorld())
			alive.moveTo(Vector3.new(52, GameData.World.Area.FloorY, GameData.zOf(first)))
		end,
	}

	Actions[#Actions + 1] = {
		name = "KillMobs",
		priority = Priority.chain + 50,
		movesCharacter = true,
		canRun = function()
			if FarmState.stagePaused or tutorialActive() then
				return false
			end
			local stage = Stage.current()
			if not stage then
				return false
			end
			local left = levelInfo(stage)
			local start = tonumber(string.match(FarmState.selections.StartingStage or "", "%d+")) or 1
			return left ~= nil and left > 0 and (stage >= start or wallBroken(stage) ~= true)
		end,
		run = function(alive)
			local stage = Stage.current()
			if not stage then
				return
			end
			local cleared = Stage.clear(alive, stage)
			if cleared and isEnabled("AdvanceStage") and not FarmState.stagePaused then
				local confirmed = 0
				for _ = 1, 2 do
					local left = levelInfo(stage)
					if (left ~= nil and left <= 0) or wallBroken(stage) == true then
						confirmed += 1
					end
					alive.wait(0.25)
				end
				if confirmed >= 2 then
					Stage.proceed(alive, stage)
				end
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "AdvanceStage",
		priority = Priority.chain + 60,
		movesCharacter = true,
		canRun = function()
			if FarmState.stagePaused or tutorialActive() then
				return false
			end
			local stage = Stage.current()
			if not stage or not Stage.isCleared(stage) then
				return false
			end
			FarmState.status.advance = Stage.blockedReason(stage)
			return true
		end,
		run = function(alive)
			local stage = Stage.current()
			if stage then
				Stage.proceed(alive, stage)
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "Hatch",
		priority = Priority.chain + 30,
		movesCharacter = true,
		canRun = function()
			if tutorialActive() then
				return false
			end
			return hatchReady()
		end,
		run = function(alive)
			local egg = selectedEgg()
			local stand = egg and findEggStand(egg.Id)
			local position = stand and standPosition(stand)
			if not position then
				return
			end
			alive.moveTo(Vector3.new(position.X, GameData.World.Area.FloorY, position.Z), {arrival = GameData.Eggs.PromptRange * 0.6})
			local count = hatchCount()
			for _ = 1, 10 do
				if not alive() or Live.wins < egg.Price * count then
					break
				end
				if not hatchOnce(alive, egg.Id, count) then
					break
				end
				alive.wait(1.1)
			end
		end,
	}

	Actions[#Actions + 1] = {
		name = "Train",
		priority = Priority.chain + 20,
		movesCharacter = true,
		canRun = function()
			if tutorialActive() or LocalPlayer:GetAttribute("TrainHere") ~= nil then
				return false
			end
			local training = GameData.Configs.Training
			if not (training and type(training.bestFor) == "function") then
				return false
			end
			local ok, station = pcall(training.bestFor, LocalPlayer, currentWorld())
			return ok and station ~= nil
		end,
		run = function(alive)
			local ok, stationId, anchor = alive.fire("TrainHere", true)
			if not ok or type(stationId) ~= "string" then
				return
			end
			local startedAt = os.clock()
			while alive() and os.clock() - startedAt < 20 and LocalPlayer:GetAttribute("TrainHere") ~= nil do
				local _, _, rootPart = getCharacter()
				if rootPart and typeof(anchor) == "Vector3" and planar(rootPart.Position, anchor) > GameData.Training.HereRange then
					break
				end
				alive.wait(0.5)
			end
		end,
	}

	local ToggleRegistry, AnimRegistry = {}, {}
	local debounceStamps = {}
	local lastText = setmetatable({}, {__mode = "k"})
	local Panels = {}
	local TargetResolvers = {}
	local Controls = {}

	local function debounce(key, seconds)
		local now = os.clock()
		if now - (debounceStamps[key] or -1e9) < seconds then
			return false
		end
		debounceStamps[key] = now
		return true
	end

	local function createTab(name, description)
		local tab = nil
		pcall(function()
			tab = Window:CreateTab({Name = name, Description = description})
		end)
		if not tab then
			pcall(function()
				tab = Gui:CreateTab({Name = name, Description = description})
			end)
		end
		if tab then
			Handle.Tabs[#Handle.Tabs + 1] = tab
			if not Handle.Tab then
				Handle.Tab = tab
			end
		end
		return tab
	end

	local function addToggle(tab, key, name, description, default, extra)
		extra = extra or {}
		FarmState.flags[key] = default and true or false
		local object = nil
		pcall(function()
			object = tab:CreateToggle({
				Name = name,
				Description = description,
				Flag = (not extra.noFlag) and (FlagPrefix .. key) or nil,
				CurrentValue = default and true or false,
				Callback = function(state)
					FarmState.flags[key] = state and true or false
					if extra.onChange then
						pcall(extra.onChange, state)
					end
				end,
			})
		end)
		if object and extra.registry ~= false then
			(extra.registry or ToggleRegistry)[key] = object
		end
		return object
	end

	local function addDropdown(tab, key, name, description, options, default, onChange)
		if #options == 0 then
			options = {"None"}
			default = "None"
		end
		if not table.find(options, default) then
			default = options[1]
		end
		FarmState.selections[key] = default
		local object = nil
		pcall(function()
			object = tab:CreateDropdown({
				Name = name,
				Description = description,
				Options = options,
				CurrentOption = default,
				MultipleOptions = false,
				Flag = FlagPrefix .. key,
				Callback = function(option)
					if type(option) == "string" then
						FarmState.selections[key] = option
						if onChange then
							pcall(onChange, option)
						end
					end
				end,
			})
		end)
		if object then
			local current = nil
			pcall(function()
				current = object.State()
			end)
			if type(current) ~= "string" or not table.find(options, current) then
				current = default
			end
			pcall(function()
				object:Set(current)
			end)
		end
		return object
	end

	local function addSlider(tab, key, name, description, minimum, maximum, increment, default, suffix)
		FarmState.numbers[key] = default
		pcall(function()
			tab:CreateSlider({
				Name = name,
				Description = description,
				Range = {minimum, maximum},
				Increment = increment,
				CurrentValue = default,
				Suffix = suffix,
				Flag = FlagPrefix .. key,
				Callback = function(value)
					FarmState.numbers[key] = value
				end,
			})
		end)
	end

	local function addButton(tab, name, description, interact, callback)
		pcall(function()
			tab:CreateButton({
				Name = name,
				Description = description,
				Interact = interact,
				Callback = function()
					if debounce(name, 0.6) then
						pcall(callback)
					end
				end,
			})
		end)
	end

	local function addParagraph(tab, title)
		local controller = nil
		pcall(function()
			local _, _, _, created = tab:CreateParagraph({Title = title, Content = "No data"})
			controller = created
		end)
		return controller
	end

	local function setText(controller, text)
		if controller and lastText[controller] ~= text then
			lastText[controller] = text
			pcall(function()
				controller:SetContent(text)
			end)
		end
	end

	local function connectSignals()
		local folder = ReplicatedStorage:WaitForChild("RemotesFolder", 5)
		local function listen(name, handler)
			local remote = folder and folder:FindFirstChild(name)
			if remote and remote:IsA("RemoteEvent") then
				track(remote.OnClientEvent:Connect(handler))
			end
		end
		listen("AdjustXP", function(total)
			if type(total) == "number" then
				Live.xp = total
			end
		end)
		listen("AdjustWins", function(total, delta)
			if type(total) == "number" then
				Live.wins = total
			end
			if type(delta) == "number" and delta > 0 then
				Live.winsGained += 1
			end
		end)
		listen("AdjustRebirths", function(total)
			if type(total) == "number" then
				Live.rebirths = total
			end
		end)
		listen("LevelsReset", function()
			Live.levelsReset += 1
			Stage.reset()
		end)
		listen("QuestsChanged", function(state)
			if type(state) == "table" then
				Live.quests = state
			end
		end)
		listen("GiftsUpdate", function(state)
			if type(state) == "table" and type(state.Gifts) == "table" then
				Live.gifts = state
				Live.giftsAt = os.clock()
			end
		end)
		listen("KnightsUpdate", function(list)
			if type(list) == "table" then
				Live.knights = list
			end
		end)
		task.spawn(function()
			local getData = RemoteSchema.GetData.instance
			if getData then
				local ok, value = fire(getData, "XP")
				if ok and type(value) == "number" then
					Live.xp = value
				end
				ok, value = fire(getData, "Wins")
				if ok and type(value) == "number" then
					Live.wins = value
				end
				ok, value = fire(getData, "Rebirths")
				if ok and type(value) == "number" then
					Live.rebirths = value
				end
				ok, value = fire(getData, "Knights")
				if ok and type(value) == "table" then
					Live.knights = value
				end
			end
			local getQuests = RemoteSchema.GetQuests.instance
			if getQuests and Live.quests == nil then
				local ok, value = fire(getQuests)
				if ok and type(value) == "table" then
					Live.quests = value
				end
			end
			local getGifts = RemoteSchema.GetGifts.instance
			if getGifts and Live.gifts == nil then
				local ok, value = fire(getGifts)
				if ok and type(value) == "table" and type(value.Gifts) == "table" then
					Live.gifts = value
					Live.giftsAt = os.clock()
				end
			end
		end)
		track(LocalPlayer.CharacterAdded:Connect(function()
			Stage.reset()
		end))
	end

	local Stats = {dirty = true, folder = nil, hooks = {}}

	local function markDirty()
		Stats.dirty = true
	end

	local function dropStatHooks()
		for _, hook in ipairs(Stats.hooks) do
			pcall(function()
				hook:Disconnect()
			end)
		end
		table.clear(Stats.hooks)
	end

	onCleanup(dropStatHooks)

	local function bindLeaderstats(folder)
		dropStatHooks()
		Stats.folder = folder
		if folder then
			local function hook(child)
				if child:IsA("ValueBase") then
					Stats.hooks[#Stats.hooks + 1] = child.Changed:Connect(markDirty)
				end
			end
			for _, child in ipairs(folder:GetChildren()) do
				hook(child)
			end
			Stats.hooks[#Stats.hooks + 1] = folder.ChildAdded:Connect(function(child)
				hook(child)
				markDirty()
			end)
			Stats.hooks[#Stats.hooks + 1] = folder.ChildRemoved:Connect(markDirty)
		end
		markDirty()
	end

	local function describeValue(value)
		local kind = type(value)
		if kind == "number" then
			return formatNumber(value)
		elseif kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local function statisticsText()
		local leaderLines, attributeLines = {}, {}
		local folder = Stats.folder
		if folder and folder.Parent then
			for _, child in ipairs(folder:GetChildren()) do
				local value = child:IsA("ValueBase") and child.Value or nil
				leaderLines[#leaderLines + 1] = {child.Name, child.Name .. ": " .. describeValue(value)}
			end
		end
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			attributeLines[#attributeLines + 1] = {name, name .. ": " .. describeValue(value)}
		end
		local function join(lines)
			if #lines == 0 then
				return "No data"
			end
			table.sort(lines, function(a, b)
				return a[1] < b[1]
			end)
			local out = {}
			for _, line in ipairs(lines) do
				out[#out + 1] = line[2]
			end
			return table.concat(out, "\n")
		end
		return join(leaderLines), join(attributeLines)
	end

	local function nextGoalText()
		local lines = {}
		local rebirths, required, level = rebirthState()
		lines[#lines + 1] = "Rebirth " .. (rebirths + 1) .. ": level " .. formatNumber(level) .. " of " .. formatNumber(required) .. ", remaining " .. formatNumber(math.max(0, required - level))
		local stage = Stage.current()
		if stage then
			local nextStage = stage + 1
			if GameData.worldOf(nextStage) == GameData.worldOf(stage) then
				local need = GameData.stagePower(nextStage)
				if need then
					lines[#lines + 1] = "Stage " .. nextStage .. " power: " .. formatNumber(Live.xp) .. " of " .. formatNumber(need) .. ", remaining " .. formatNumber(math.max(0, need - Live.xp))
				end
			else
				lines[#lines + 1] = "Stage " .. stage .. " is the last stage of its world: take the Win Pad"
			end
		end
		local training = GameData.Configs.Training
		if training and training.List then
			local nearest = nil
			for _, def in ipairs(training.List) do
				if type(def.Rebirths) == "number" and def.Rebirths > rebirths and (nearest == nil or def.Rebirths < nearest.Rebirths) then
					nearest = def
				end
			end
			if nearest then
				lines[#lines + 1] = "Next dummy " .. tostring(nearest.Name) .. ": rebirths " .. rebirths .. " of " .. nearest.Rebirths .. ", remaining " .. (nearest.Rebirths - rebirths)
			end
		end
		for world = 2, 4 do
			local unlockStage = GameData.WorldUnlockStage[world]
			local unlocked = tostring(LocalPlayer:GetAttribute("WorldsUnlocked") or "")
			if unlockStage and not string.find(unlocked, tostring(world), 1, true) then
				lines[#lines + 1] = "World " .. world .. " unlocks after clearing stage " .. unlockStage
				break
			end
		end
		return table.concat(lines, "\n")
	end

	local ResumeMap = {["50%"] = 0.5, ["75%"] = 0.75, ["90%"] = 0.9, ["100%"] = 1}

	local Health = {flag = false, armed = true, humanoid = nil, connection = nil}

	local function attachHealth()
		local _, humanoid = getCharacter()
		if not humanoid or humanoid == Health.humanoid then
			return
		end
		if Health.connection then
			pcall(function()
				Health.connection:Disconnect()
			end)
		end
		Health.humanoid = humanoid
		Health.connection = humanoid.HealthChanged:Connect(function(health)
			if health <= humanoid.MaxHealth * (1 - triggerPercent() / 100) then
				Health.flag = true
			end
		end)
	end

	onCleanup(function()
		if Health.connection then
			pcall(function()
				Health.connection:Disconnect()
			end)
		end
	end)

	local function finishRun(alive)
		local world = currentWorld()
		local chosen = nil
		for stage = world * GameData.World.PerWorld, GameData.firstStage(world), -1 do
			if wallBroken(stage) == true then
				chosen = stage
				break
			end
		end
		if not chosen then
			notifyOnce("finish_none", "Auto Finish", "No verified finish: clear a stage first so its Win Pad counts.", 20)
			return
		end
		Stage.takePad(alive, chosen)
	end

	local function submitFinish()
		FarmState.stagePaused = true
		return Sequencer.submit({
			owner = "Finish",
			priority = Priority.emergency,
			movesCharacter = true,
			run = finishRun,
		})
	end

	local function healthStep()
		attachHealth()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local ratio = humanoid.Health / math.max(1, humanoid.MaxHealth)
		local threshold = 1 - triggerPercent() / 100
		if Health.armed then
			if Health.flag and ratio > threshold then
				Health.flag = false
			end
			if Health.flag and FarmState.flags.AutoFinish and FarmState.selections.FinishAction == "Win Pad" then
				Health.armed = false
				Health.flag = false
				submitFinish()
			end
		else
			local resume = FarmState.flags.ResumeAfterFinish and (ResumeMap[FarmState.selections.ResumeHealth or "100%"] or 1) or 0
			if ratio > threshold and ratio >= resume and not Sequencer.hasOwner("Finish") then
				Health.armed = true
				if FarmState.flags.ResumeAfterFinish then
					FarmState.stagePaused = false
				end
			end
		end
	end

	track(LocalPlayer.CharacterAdded:Connect(function()
		Health.flag = false
		Health.armed = true
		if FarmState.flags.ResumeAfterFinish then
			FarmState.stagePaused = false
		end
	end))

	local Anim = {
		hidden = setmetatable({}, {__mode = "k"}),
		original = setmetatable({}, {__mode = "k"}),
		skipped = 0,
		last = "None",
	}

	local AnimOrder = {"Hatch", "Popups", "Transition"}
	local AnimCategories = {
		Hatch = {label = "Skip Hatch Animation", containers = {"Hatch"}, source = "PlayerGui.Hatch (HatchSequence module)"},
		Popups = {label = "Skip Reward Popups", containers = {"GiftRoll"}, source = "PlayerGui.GiftRoll (GiftRollClient)"},
		Transition = {label = "Skip World Transition", containers = {"WorldFade"}, source = "PlayerGui.WorldFade (WorldFadeClient)"},
	}

	local function animationStep()
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		if not playerGui then
			return
		end
		for _, key in ipairs(AnimOrder) do
			local category = AnimCategories[key]
			for _, name in ipairs(category.containers) do
				local gui = playerGui:FindFirstChild(name)
				if gui and gui:IsA("LayerCollector") then
					if FarmState.AnimSkip[key] then
						if gui.Enabled then
							if Anim.original[gui] == nil then
								Anim.original[gui] = true
							end
							gui.Enabled = false
							Anim.hidden[gui] = true
							Anim.skipped += 1
							Anim.last = category.label
						end
					elseif Anim.hidden[gui] then
						gui.Enabled = Anim.original[gui] ~= false
						Anim.hidden[gui] = nil
						Anim.original[gui] = nil
					end
				end
			end
		end
	end

	onCleanup(function()
		for key in pairs(AnimCategories) do
			FarmState.AnimSkip[key] = false
		end
		pcall(animationStep)
	end)

	local function restoreAnimations()
		for _, object in pairs(AnimRegistry) do
			pcall(function()
				object:Set(false)
			end)
		end
		for key in pairs(AnimCategories) do
			FarmState.AnimSkip[key] = false
		end
		pcall(animationStep)
	end

	local function stopAll()
		for _, object in pairs(ToggleRegistry) do
			pcall(function()
				object:Set(false)
			end)
		end
		Sequencer.clear()
		Movement.cancel()
		FarmState.stagePaused = false
		table.clear(FarmState.blocked)
		Health.flag = false
		Health.armed = true
	end

	local function buildStatistics()
		local tab = createTab("Statistics", "Live leaderstats and player attributes.")
		local leaderPanel = addParagraph(tab, "Leaderstats")
		local attributePanel = addParagraph(tab, "Player Attributes")
		Panels.leader, Panels.attributes = leaderPanel, attributePanel
		task.spawn(function()
			local folder = LocalPlayer:WaitForChild("leaderstats", 30)
			if folder and not unloaded then
				bindLeaderstats(folder)
			end
		end)
		track(LocalPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" and child ~= Stats.folder then
				bindLeaderstats(child)
			end
		end))
		track(LocalPlayer.AttributeChanged:Connect(markDirty))
	end

	local function buildAutoFarm()
		local tab = createTab("Auto Farm", "Clicking and training automations.")
		addToggle(tab, "AutoClick", "Auto Click", "Fires the Click remote at the game's click cooldown (Configs.Clicks). Source: KnightCombo, Clicks.", false)
		addToggle(tab, "ServerAutoClick", "Server Auto Clicker", "Uses the game's own AutoClick remote once its free wait is over or the gamepass is owned. Source: AutoClickerClient, Clicks.", false)
		addToggle(tab, "Train", "Auto Train", "Starts the game's own TrainHere training at the best unlocked dummy and stays still. Source: AutoModesClient, Training.", false)
		Panels.farm = addParagraph(tab, "Farm Status")
	end

	local function buildRebirth()
		local tab = createTab("Rebirth and Progress", "Master automation, rebirth and next goals.")
		addToggle(tab, "Master", "Auto Progress", "Runs the whole chain in order: tutorial, claim, hatch, stages, train, rebirth. Never presses a skip button.", false)
		addToggle(tab, "Rebirth", "Auto Rebirth", "Rebirths when the level requirement from Configs.Rebirths is met. Source: RebirthClient, Rebirths.", false)
		addButton(tab, "Rebirth Now", "Rebirths once if the requirement is met. Resets your level.", "Rebirth", function()
			local rebirths, required, level = rebirthState()
			if level < required then
				notify("Rebirth", "Level " .. level .. " of " .. required .. " needed.")
				return
			end
			Gui:ConfirmationAction({
				Title = "Rebirth",
				Message = "Rebirth now? Your level resets.",
				ConfirmText = "Rebirth",
				CancelText = "Cancel",
				OnConfirm = function()
					submitManual("ManualRebirth", false, function(alive)
						alive.fire("Rebirth")
					end)
				end,
			})
		end)
		addButton(tab, "Refresh Status", "Forces a refresh of the status panels.", "Refresh", function()
			Stats.dirty = true
			Stage.reset()
		end)
		Panels.goal = addParagraph(tab, "Next Goal")
	end

	local function buildShop()
		local tab = createTab("Shop and Eggs", "Egg hatching with Wins.")
		local eggs = GameData.Configs.Eggs
		local options, default = {}, nil
		if eggs and eggs.List then
			for _, egg in ipairs(eggs.List) do
				if egg.Currency == "Wins" and egg.Prompt then
					options[#options + 1] = egg.Name
					if egg.Id == GameData.Tutorial.EggId then
						default = egg.Name
					end
				end
			end
		end
		addToggle(tab, "Hatch", "Auto Hatch", "Walks to the selected egg stand and hatches with Wins. Source: EggPromptClient, Eggs.", false)
		addDropdown(tab, "Egg", "Egg", "Wins eggs from Configs.Eggs. Robux eggs are never used.", options, default)
		addDropdown(tab, "HatchAmount", "Hatch Amount", "One egg, or the game's multi open count (Eggs.multiCount).", {"1", "Multi Open"}, "1")
		addDropdown(tab, "MinRarity", "Minimum Rarity", "Skips eggs below this rarity. Order from Items.RarityOrder.", GameData.RarityOrder, GameData.RarityOrder[1])
		Panels.hatch = addParagraph(tab, "Hatch Status")
	end

	local function buildStages()
		local tab = createTab("Stages", "Stage clearing, advancing and Win Pad finish.")
		local stageOptions = {}
		local stages = GameData.Configs.Stages
		local total = stages and stages.List and #stages.List or 0
		for index = 1, total do
			stageOptions[#stageOptions + 1] = "Stage " .. index
		end
		local function resume()
			FarmState.stagePaused = false
		end
		addToggle(tab, "AutoStage", "Auto Stage", "Enters the arena, kills all mobs and moves on at once. Low health after a clear sends you to the Win Pad of that stage. Source: AutoModesClient, MobsClient, Stages.", false, {onChange = resume})
		addToggle(tab, "KillAll", "Kill All Mobs", "Kills every mob in the current stage using the game's own auto attack range. Source: MobsClient.", false, {onChange = resume})
		addToggle(tab, "AutoAdvance", "Auto Advance", "Moves to the next stage right after the clear. If health is at or below the Health Loss Trigger, or it is the last stage of the world, it takes the Win Pad of that stage instead. Source: StageBarriersClient, AutoModesClient.", false, {onChange = resume})
		addDropdown(tab, "StartingStage", "Starting Stage", "Lowest stage that Kill All Mobs works on.", stageOptions, stageOptions[1])
		addToggle(tab, "LoopLastStage", "Loop Last Stage", "After a Win Pad finish the stage loop keeps running. When off, Auto Stage pauses after the pad until toggled again.", true, {registry = false})
		addDropdown(tab, "TargetPriority", "Target Priority", "Only Nearest is supported by the game's target data.", {"Nearest"}, "Nearest")
		addToggle(tab, "AutoFinish", "Auto Finish", "When health drops below the trigger, runs to the Win Pad of the highest cleared stage. Source: AutoModesClient takePad, Wins.", false)
		addDropdown(tab, "HealthTrigger", "Health Loss Trigger", "Health is low at or below 100 minus this percent. Used by Auto Finish and by Auto Stage after a clear (5% is the most sensitive).", {"5%", "10%", "20%", "30%", "50%", "70%", "90%"}, "20%")
		addDropdown(tab, "FinishAction", "Finish Action", "Only the Win Pad finish is verified in the files.", {"Win Pad"}, "Win Pad")
		addToggle(tab, "ResumeAfterFinish", "Resume After Finish", "Continues the stage loop once health recovers.", true, {registry = false})
		addDropdown(tab, "ResumeHealth", "Resume Health", "Health needed before the stage loop resumes.", {"50%", "75%", "90%", "100%"}, "100%")
		addButton(tab, "Finish Now", "Runs the Win Pad finish immediately.", "Finish", function()
			Health.armed = false
			submitFinish()
		end)
		Panels.stage = addParagraph(tab, "Stage Status")
	end

	local function buildProgressSkip()
		local tab = createTab("Progress Skip", "Tutorial, quests and free rewards by normal completion.")
		addToggle(tab, "Tutorial", "Auto Tutorial", "Completes tutorial steps 1 to 5 in order by normal play. Source: TutorialClient.", true, {onChange = function(state)
			if state then
				FarmState.blocked.Tutorial = false
				table.clear(Tutorial.attempts)
			end
		end})
		addToggle(tab, "Quests", "Auto Complete Quests", "Claims daily and weekly quests only when their goal is reached. Source: QuestsClient, Quests.", true)
		addToggle(tab, "Rewards", "Auto Claim Free Rewards", "Claims playtime gifts and the daily reward when the game marks them ready. Source: GiftsClient.", true)
		addButton(tab, "Skip Tutorial", "Not available: the game does not offer this skip.", "Skip", function()
			notify("Progress Skip", "Not available: the game does not offer this skip")
		end)
		addButton(tab, "Skip Stage", "Not available: the game does not offer this skip.", "Skip", function()
			notify("Progress Skip", "Not available: the game does not offer this skip")
		end)
		Panels.progress = addParagraph(tab, "Progress Status")
	end

	local function buildAnimations()
		local tab = createTab("Animations", "Hide client-only animation screens.")
		for _, key in ipairs(AnimOrder) do
			local category = AnimCategories[key]
			FarmState.AnimSkip[key] = false
			addToggle(tab, "Anim" .. key, category.label, "Hide Visuals on " .. category.source .. ". Client-only screen, the server does not wait for it.", false, {
				registry = AnimRegistry,
				onChange = function(state)
					FarmState.AnimSkip[key] = state and true or false
				end,
			})
		end
		addButton(tab, "Restore Animations", "Turns every skip off and restores the screens.", "Restore", restoreAnimations)
		Panels.animation = addParagraph(tab, "Animation Status")
	end

	local function buildTargets()
		table.clear(TargetResolvers)
		local labels = {}
		local world = currentWorld()
		local first = GameData.firstStage(world)
		local floorY = GameData.World.Area.FloorY
		for stage = first, first + GameData.World.PerWorld - 1 do
			local arena = "Stage " .. stage .. " Arena"
			labels[#labels + 1] = arena
			TargetResolvers[arena] = function()
				local startX, wallX = GameData.bounds(stage)
				return Vector3.new((startX + wallX) / 2, floorY, GameData.zOf(stage))
			end
			local pad = "Win Pad " .. stage
			labels[#labels + 1] = pad
			TargetResolvers[pad] = function()
				local _, wallX = GameData.bounds(stage)
				return findPad(stage) or Vector3.new(wallX + 11.5, floorY, GameData.zOf(stage) + 14.8)
			end
		end
		for _, stand in ipairs(eggStands()) do
			local label = "Egg Stand " .. tostring(stand:GetAttribute("Egg"))
			if not TargetResolvers[label] then
				labels[#labels + 1] = label
				TargetResolvers[label] = function()
					local position = standPosition(stand)
					return position and Vector3.new(position.X, floorY, position.Z) or nil
				end
			end
		end
		return labels
	end

	local Teleport = {dirty = true, signature = ""}

	local function validDestination(position)
		local area = GameData.World.Area
		local maxX = area.Wall + area.Step * GameData.World.PerWorld + 200
		local minZ = -GameData.World.WorldStep * 4 - 500
		return position.X > -500 and position.X < maxX + 1500 and position.Z > minZ and position.Z < 1500 and position.Y > -50
	end

	local function submitClick(screenPosition)
		if not FarmState.flags.ClickDestination then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local ray = camera:ViewportPointToRay(screenPosition.X, screenPosition.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {LocalPlayer.Character}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or not validDestination(result.Position) then
			notifyOnce("no_destination", "Destination", "No valid destination", 4)
			return
		end
		local position = result.Position
		Sequencer.submit({
			owner = "ManualClick",
			priority = Priority.manual,
			movesCharacter = true,
			run = function(alive)
				alive.moveTo(position)
			end,
		})
	end

	local function removeManualJobs()
		for index = #Sequencer.queue, 1, -1 do
			local owner = Sequencer.queue[index].owner
			if owner == "ManualClick" or owner == "MoveSelected" then
				table.remove(Sequencer.queue, index)
			end
		end
	end

	local function buildTeleport()
		local tab = createTab("Teleport", "Movement methods and destinations.")
		addDropdown(tab, "Method", "Movement Method", "How the character moves. Click To Move walks, Teleport is instant, Tween glides.", {"Click To Move", "Teleport", "Tween"}, "Click To Move")
		addToggle(tab, "ClickDestination", "Click Destination", "When on, the next click or tap sets a destination.", false, {noFlag = true, onChange = function(state)
			if not state then
				removeManualJobs()
			end
		end})
		addToggle(tab, "ShowMarker", "Show Destination Marker", "Shows a marker at the destination until the move ends.", true, {registry = false})
		addToggle(tab, "UsePathfinding", "Use Pathfinding", "Click To Move follows PathfindingService waypoints.", false, {registry = false})
		addSlider(tab, "TweenSpeed", "Tween Speed Multiplier", "Multiplies your current WalkSpeed for Tween moves.", 0.25, 4, 0.05, 1, "x")
		addSlider(tab, "ArrivalDistance", "Arrival Distance", "How close counts as arrived, in studs.", 1, 12, 0.5, 4, " studs")
		addSlider(tab, "MoveTimeout", "Move Timeout", "Seconds before a walk gives up and tweens instead.", 5, 40, 1, 20, "s")
		local labels = buildTargets()
		Controls.target = addDropdown(tab, "Target", "Destination", "Arenas and Win Pads of the current world and egg stands.", labels, labels[1])
		addButton(tab, "Move To Selected", "Moves to the selected destination using the selected method.", "Move", function()
			local resolver = TargetResolvers[FarmState.selections.Target]
			local position = resolver and resolver()
			if not position then
				notify("Teleport", "Destination not available right now.")
				return
			end
			submitManual("MoveSelected", true, function(alive)
				alive.moveTo(position)
			end)
		end)
		addButton(tab, "Cancel Movement", "Cancels the manual click job and the current manual movement.", "Cancel", function()
			removeManualJobs()
			local running = Sequencer.running
			if running and (running.owner == "ManualClick" or running.owner == "MoveSelected") and Sequencer.token then
				Sequencer.token.cancelled = true
				Sequencer.token.reason = "stop"
				Movement.cancel()
			end
		end)
		local worldOptions = {"World 1"}
		for world in pairs(GameData.WorldUnlockStage) do
			worldOptions[#worldOptions + 1] = "World " .. world
		end
		table.sort(worldOptions)
		addDropdown(tab, "World", "World", "World to travel to. It must already be unlocked.", worldOptions, worldOptions[1])
		addButton(tab, "Travel To World", "Travels to the selected unlocked world. Source: WorldFadeClient, Worlds.", "Travel", function()
			local worldId = tonumber(string.match(FarmState.selections.World or "", "%d+"))
			if not worldId then
				return
			end
			local unlocked = tostring(LocalPlayer:GetAttribute("WorldsUnlocked") or "")
			local isUnlocked = worldId == 1
			for number in string.gmatch(unlocked, "%d+") do
				if tonumber(number) == worldId then
					isUnlocked = true
				end
			end
			if not isUnlocked then
				notify("Teleport", "World " .. worldId .. " is not unlocked yet.")
				return
			end
			Gui:ConfirmationAction({
				Title = "Travel",
				Message = "Travel to world " .. worldId .. "?",
				ConfirmText = "Travel",
				CancelText = "Cancel",
				OnConfirm = function()
					submitManual("WorldTravel", false, function(alive)
						alive.fire("WorldTravel", worldId)
					end)
				end,
			})
		end)
		track(LocalPlayer:GetAttributeChangedSignal("World"):Connect(function()
			Teleport.dirty = true
		end))
		track(UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				submitClick(UserInputService:GetMouseLocation())
			end
		end))
		track(UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if not processedByUI then
				submitClick(position)
			end
		end))
	end

	local function buildUtils()
		local tab = createTab("Utils", "Utilities and cleanup.")
		addButton(tab, "Stop All Automation", "Turns every automation off, clears the queue and stops movement. Toggles can be turned on again.", "Stop", stopAll)
		addToggle(tab, "AntiAfk", "Anti AFK", "Prevents the idle kick using VirtualUser when available.", true, {registry = false})
		addToggle(tab, "WalkSpeedOn", "Custom Walk Speed", "Experimental: the server may reject or reset the speed. Restored when turned off.", false, {registry = false})
		addSlider(tab, "WalkSpeed", "Walk Speed", "Speed used while Custom Walk Speed is on.", 16, 60, 1, 24, "")
		addButton(tab, "Unload Script", "Removes the script and restores everything it changed.", "Unload", function()
			Gui:ConfirmationAction({
				Title = "Unload",
				Message = "Unload the script and restore all changes?",
				ConfirmText = "Unload",
				CancelText = "Cancel",
				OnConfirm = function()
					Handle.Unload()
				end,
			})
		end)
		track(LocalPlayer.Idled:Connect(function()
			if not FarmState.flags.AntiAfk then
				return
			end
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end))
	end

	local function stageStatusText()
		local stage = Stage.current()
		local state = "Idle"
		local owner = FarmState.action
		if owner == "KillMobs" then
			state = "Attacking"
		elseif owner == "AdvanceStage" then
			state = "Advancing"
		elseif owner == "EnterStage" then
			state = "Moving"
		elseif owner == "Finish" or Sequencer.hasOwner("Finish") then
			state = "Finishing"
		end
		local lines = {"State: " .. state}
		if stage then
			local left = levelInfo(stage)
			local entry = GameData.Configs.Stages and GameData.Configs.Stages.List and GameData.Configs.Stages.List[stage]
			local total = entry and entry.Enemies
			lines[#lines + 1] = "Stage: " .. stage .. " of world " .. GameData.worldOf(stage)
			lines[#lines + 1] = "Mobs alive: " .. tostring(left) .. " of " .. tostring(total or "unknown")
			lines[#lines + 1] = "Target: " .. (#Stage.targets(stage) > 0 and "nearest mob" or "none")
		else
			lines[#lines + 1] = "Stage: not inside an arena"
		end
		lines[#lines + 1] = "Attack range: " .. string.format("%.1f", GameData.World.AutoAttackRange * 0.9) .. " studs (automatic)"
		lines[#lines + 1] = "Next requirement: " .. tostring(FarmState.status.advance or "none")
		return table.concat(lines, "\n")
	end

	local function progressStatusText()
		local lines = {}
		local step = tutorialStep()
		if step then
			local entry = GameData.Tutorial.Steps[step]
			lines[#lines + 1] = "Tutorial: step " .. step .. " of " .. GameData.Tutorial.FinalStep .. " - " .. entry.Text
			lines[#lines + 1] = "Required action: " .. entry.Requirement
			if FarmState.blocked.Tutorial then
				lines[#lines + 1] = "Blocked: step did not change after " .. MaxStepAttempts .. " attempts"
			end
		else
			lines[#lines + 1] = "Tutorial: complete or not active"
		end
		local claimable = 0
		if Live.gifts and type(Live.gifts.Gifts) == "table" then
			for _, gift in pairs(Live.gifts.Gifts) do
				if type(gift) == "table" and type(gift.Left) == "number" and gift.Left > 0 and type(gift.Wait) == "number" and gift.Wait - (os.clock() - Live.giftsAt) <= 0 then
					claimable += 1
				end
			end
		end
		lines[#lines + 1] = "Gifts ready: " .. claimable
		lines[#lines + 1] = "Available skips: none (the game offers no free skip, rule d only)"
		return table.concat(lines, "\n")
	end

	local function farmStatusText()
		local rebirths, required, level = rebirthState()
		local lines = {
			"Action: " .. FarmState.action,
			"Queued jobs: " .. #Sequencer.queue,
			"Level " .. formatNumber(level) .. " | Rebirths " .. formatNumber(rebirths) .. " of next at level " .. formatNumber(required),
			"Power " .. formatNumber(Live.xp) .. " | Wins " .. formatNumber(Live.wins),
			"Training: " .. (LocalPlayer:GetAttribute("TrainHere") ~= nil and "active" or "off"),
			"Server auto clicker: " .. (LocalPlayer:GetAttribute("AutoClicking") ~= nil and "active" or "off"),
		}
		return table.concat(lines, "\n")
	end

	local function startLoops()
		setLoop("FarmOrchestrator", nil, function()
			return 0.3
		end, orchestratorStep)
		setLoop("ActionSequencer", nil, function()
			return 0.1
		end, sequencerStep)
		setLoop("CharacterController", nil, function()
			return 0.4
		end, function()
			if FarmState.flags.WalkSpeedOn then
				Controller.request("Utils", FarmState.numbers.WalkSpeed or 24)
			else
				Controller.release("Utils")
			end
			Controller.apply()
		end)
		setLoop("AutoClick", function()
			return isEnabled("AutoClick")
		end, function()
			local clicks = GameData.Configs.Clicks
			local cooldown = clicks and tonumber(clicks.Cooldown) or GameData.Clicks.Cooldown
			return math.max(cooldown, RemoteSchema.Click.minInterval) + math.random() * 0.05
		end, function()
			local character = getCharacter()
			if character and not character:GetAttribute("NoAttack") then
				RemoteGate.call("Click")
			end
		end)
		setLoop("ServerAutoClick", nil, function()
			return 5
		end, function()
			local active = LocalPlayer:GetAttribute("AutoClicking") ~= nil
			if FarmState.flags.ServerAutoClick then
				if not active then
					local waitedOut = false
					local from = LocalPlayer:GetAttribute("AutoClickFrom")
					if type(from) == "number" then
						waitedOut = Workspace:GetServerTimeNow() - from >= GameData.Clicks.AutoWait
					end
					if LocalPlayer:GetAttribute("OPAutoClicker") == true or waitedOut then
						local ok = RemoteGate.call("AutoClick", true)
						if ok then
							Live.serverAutoStarted = true
						end
					end
				end
			elseif active and Live.serverAutoStarted then
				RemoteGate.call("AutoClick", false)
				Live.serverAutoStarted = false
			end
		end)
		onCleanup(function()
			if Live.serverAutoStarted and RemoteSchema.AutoClick.instance then
				local remote = RemoteSchema.AutoClick.instance
				task.spawn(function()
					fire(remote, false)
				end)
			end
		end)
		setLoop("AutoRebirth", function()
			return isEnabled("Rebirth") and not tutorialActive()
		end, function()
			return 1.2
		end, function()
			local _, required, level = rebirthState()
			if level >= required then
				local ok, result = RemoteGate.call("Rebirth")
				if ok and result then
					notifyOnce("rebirth_done", "Rebirth", "Rebirth completed.", 5)
				end
			end
		end)
		local retryAt = {}
		setLoop("QuestClaim", function()
			return isEnabled("Quests")
		end, function()
			return 1.5
		end, function()
			local state = Live.quests
			local quests = GameData.Configs.Quests
			if type(state) ~= "table" or not (quests and quests.LISTS) then
				return
			end
			for _, period in ipairs({"Daily", "Weekly"}) do
				local list = state[period]
				local defs = quests.LISTS[period]
				if type(list) == "table" and type(defs) == "table" then
					for _, entry in ipairs(list) do
						local goal = nil
						for _, def in ipairs(defs) do
							if def.Id == entry.Id then
								goal = def.Goal
							end
						end
						local key = period .. tostring(entry.Id)
						if type(goal) == "number" and not entry.Claimed and type(entry.Progress) == "number" and entry.Progress >= goal and os.clock() >= (retryAt[key] or 0) then
							retryAt[key] = os.clock() + 20
							RemoteGate.call("ClaimQuest", period, entry.Id)
							return
						end
					end
				end
			end
		end)
		local giftRetry, dailyAt = {}, 0
		setLoop("FreeRewards", function()
			return isEnabled("Rewards")
		end, function()
			return 2
		end, function()
			local gifts = Live.gifts
			if gifts and type(gifts.Gifts) == "table" then
				for id, gift in pairs(gifts.Gifts) do
					if type(gift) == "table" and type(gift.Left) == "number" and gift.Left > 0 and type(gift.Wait) == "number" then
						local remaining = gift.Wait - (os.clock() - Live.giftsAt)
						if remaining <= 0 and os.clock() >= (giftRetry[id] or 0) then
							giftRetry[id] = os.clock() + 30
							RemoteGate.call("GiftClaim", id)
							return
						end
					end
				end
			end
			if os.clock() - dailyAt >= 30 then
				dailyAt = os.clock()
				local ok, state = RemoteGate.call("DailyReward", "State")
				if ok and type(state) == "table" and state.Ready == true then
					RemoteGate.call("DailyReward", "Claim")
				end
			end
		end)
		setLoop("HealthWatch", nil, function()
			return 0.35
		end, healthStep)
		setLoop("AnimationSkip", nil, function()
			return 0.25
		end, animationStep)
		setLoop("StatisticsRefresh", nil, function()
			return 0.8
		end, function()
			if Stats.dirty then
				Stats.dirty = false
				local leaderText, attributeText = statisticsText()
				setText(Panels.leader, leaderText)
				setText(Panels.attributes, attributeText)
			end
		end)
		setLoop("StatusRefresh", nil, function()
			return 0.7
		end, function()
			setText(Panels.farm, farmStatusText())
			setText(Panels.goal, nextGoalText())
			setText(Panels.hatch, "Status: " .. Hatching.status .. "\nSelected: " .. tostring(FarmState.selections.Egg) .. "\nAmount: " .. tostring(FarmState.selections.HatchAmount) .. "\nWins: " .. formatNumber(Live.wins))
			setText(Panels.stage, stageStatusText())
			setText(Panels.progress, progressStatusText())
			setText(Panels.animation, "Skips run: " .. Anim.skipped .. "\nLast category: " .. Anim.last)
		end)
		setLoop("TeleportRefresh", nil, function()
			return 4
		end, function()
			local labels = buildTargets()
			local signature = table.concat(labels, "|")
			if (Teleport.dirty or signature ~= Teleport.signature) and #labels > 0 and Controls.target then
				Teleport.dirty = false
				Teleport.signature = signature
				pcall(function()
					Controls.target:Refresh(labels, true)
				end)
			end
		end)
	end

	local function runSetup(name, setup)
		local ok, failure = pcall(setup)
		if not ok then
			notify("Setup Error", name .. ": " .. tostring(failure))
		end
	end

	runSetup("GameData", loadGameData)
	runSetup("Remotes", function()
		resolveRemotes()
		local names = {}
		for index = 1, math.min(3, #remoteSummary.missing) do
			names[#names + 1] = remoteSummary.missing[index]
		end
		local message = remoteSummary.found .. " of " .. remoteSummary.total .. " remotes found."
		if #names > 0 then
			message = message .. " Missing: " .. table.concat(names, ", ")
		end
		notify("Startup Check", message)
	end)
	runSetup("Signals", connectSignals)
	runSetup("Statistics", buildStatistics)
	runSetup("Auto Farm", buildAutoFarm)
	runSetup("Rebirth", buildRebirth)
	runSetup("Shop", buildShop)
	runSetup("Stages", buildStages)
	runSetup("Progress Skip", buildProgressSkip)
	runSetup("Animations", buildAnimations)
	runSetup("Teleport", buildTeleport)
	runSetup("Utils", buildUtils)
	runSetup("Loops", startLoops)
	runSetup("Defaults", function()
		for _, key in ipairs({"Tutorial", "Quests", "Rewards"}) do
			local object = ToggleRegistry[key]
			if object then
				pcall(function()
					object:Set(true)
				end)
			end
		end
	end)

	return Handle
end

return Framework