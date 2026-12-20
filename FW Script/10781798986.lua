local Framework = {}

function Framework.AddScript(Window, Gui)
	Gui = Gui or Window
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local Config = {
		JobTimeout = 30,
		MinTweenSpeed = 8,
		SkipSeconds = 20,
		MaxTries = 5,
		EmptyLeaveSeconds = 6,
		TreadmillIdleSeconds = 5,
		ExitCooldown = 3
	}

	local Priority = {ManualButton = 90, ReturnBase = 70, Upgrade = 60, Treadmill = 10}
	local MovementMethods = {"Teleport", "Click To Move", "Tween"}
	local TeleportTargets = {"Own Base", "Treadmill", "Base Upgrade Sign", "Treadmill Upgrade Sign"}
	local TargetModes = {"Highest Rarity", "Best Income", "Nearest"}
	local FallbackRarities = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine"}

	local connections = {}
	local generation = {}
	local toggleObjects = {}
	local notified = {}
	local masterApplied = {}
	local statConnections = {}
	local controllers = {}
	local remotes = {}
	local queue = {}
	local lastServed = {}
	local skipUntil = {}
	local tries = {}
	local currentJob = nil
	local unloaded = false
	local statsDirty = true
	local leaderstatsFolder = nil
	local idleConn = nil
	local configModule = nil
	local dataModule = nil
	local movementToken = 0
	local activeTween = nil
	local lastTargetSeen = 0
	local lastExit = 0
	local lastSelect = 0
	local lastLucky = 0
	local lastIndexClaim = 0
	local lastEquip = 0
	local lastTreadmillTap = nil
	local noTargetSince = nil
	local aimId = nil
	local aimSince = 0
	local selectedTarget = "Own Base"
	local upgradeCooldown = {Base = 0, Treadmill = 0}
	local claimCooldown = {Daily = 0, Playtime = 0}
	local missingRemotes = {}

	local state = {
		method = "Teleport",
		moveSpeed = 16,
		arriveDistance = 4,
		moveTimeout = 15,
		pathfinding = false,
		targetMode = "Highest Rarity",
		minRank = 0,
		sellRank = 0,
		aimDelay = 0.6,
		throwDelay = 0.15,
		equipDelay = 20,
		upgradeDelay = 2,
		claimDelay = 5,
		autoThrow = false,
		autoTreadmill = false,
		leaveWhenEmpty = true,
		baitChoice = "Cricket",
		lastError = "None"
	}

	local flags = {
		UpgradeBase = false,
		UpgradeTreadmill = false,
		ClaimDaily = false,
		ClaimPlaytime = false,
		ClaimIndex = false
	}

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function notify(title, content, duration)
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = duration or 3})
		end)
	end

	local function notifyOnce(key, title, content)
		if notified[key] then
			return
		end
		notified[key] = true
		notify(title, content, 4)
	end

	local function setParagraph(paragraph, text)
		if type(paragraph) ~= "table" or type(paragraph.SetContent) ~= "function" then
			return
		end
		pcall(paragraph.SetContent, paragraph, text)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				pcall(fn)
				local okInterval, interval = pcall(intervalFn)
				interval = okInterval and tonumber(interval) or 0.5
				task.wait(math.max(0.05, interval) + math.random() * 0.03)
			end
		end)
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil, nil, nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			return character, humanoid, root
		end
		return nil, nil, nil
	end

	local function getController(name)
		local cached = controllers[name]
		if cached then
			return cached
		end
		local ok, module = pcall(function()
			local node = resolve(LocalPlayer, "PlayerScripts", "Client", "Controllers", name)
			return node and require(node) or nil
		end)
		if ok and type(module) == "table" then
			controllers[name] = module
			return module
		end
		return nil
	end

	local function getConfig()
		if configModule then
			return configModule
		end
		local ok, module = pcall(function()
			local node = resolve(ReplicatedStorage, "Shared", "Game", "ContentConfig")
			return node and require(node) or nil
		end)
		if ok and type(module) == "table" then
			configModule = module
		end
		return configModule
	end

	local function getDataModule()
		if dataModule then
			return dataModule
		end
		local ok, module = pcall(function()
			local node = resolve(ReplicatedStorage, "Shared", "Game", "Data")
			return node and require(node) or nil
		end)
		if ok and module ~= nil then
			dataModule = module
		end
		return dataModule
	end

	local function getCoins()
		local data = getDataModule()
		if not data then
			return nil
		end
		local ok, value = pcall(function()
			return data.client.coins()
		end)
		if ok then
			return tonumber(value)
		end
		return nil
	end

	local function getRemote(name)
		local remote = remotes[name]
		if remote and remote.Parent then
			return remote
		end
		remote = resolve(ReplicatedStorage, "Remotes", name)
		if remote then
			remotes[name] = remote
		end
		return remote
	end

	local function fireRemote(name, ...)
		local remote = getRemote(name)
		if not remote then
			notifyOnce("missing_" .. name, "Remote Missing", name .. " was not found")
			return false
		end
		local packed = table.pack(...)
		local ok, err = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(packed, 1, packed.n))
			end
			remote:FireServer(table.unpack(packed, 1, packed.n))
			return true
		end)
		if not ok then
			state.lastError = tostring(err)
		end
		return ok, err
	end

	for _, name in ipairs({"KnifeThrow", "ThrowStage", "ExitTreadmill", "ProgressionAction", "PetEquipmentAction", "IndexAction", "LuckyCast", "TreadmillTap", "BaitAction"}) do
		if getRemote(name) then
			remotes[name] = getRemote(name)
		else
			table.insert(missingRemotes, name)
		end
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
		local sign, whole, rest = string.match(text, "^(-?)(%d+)(.*)$")
		if not whole then
			return text
		end
		local grouped = (string.gsub(string.reverse(whole), "(%d%d%d)", "%1,"))
		whole = string.reverse(grouped)
		if string.sub(whole, 1, 1) == "," then
			whole = string.sub(whole, 2)
		end
		return sign .. whole .. rest
	end

	local rarityNames = {}
	local rarityOrder = {}
	do
		local config = getConfig()
		local rarities = config and config.Rarities
		if type(rarities) == "table" then
			for name, info in pairs(rarities) do
				if type(info) == "table" and type(info.Order) == "number" then
					table.insert(rarityNames, name)
					rarityOrder[name] = info.Order
				end
			end
			table.sort(rarityNames, function(a, b)
				return rarityOrder[a] < rarityOrder[b]
			end)
		end
		if #rarityNames == 0 then
			for index, name in ipairs(FallbackRarities) do
				table.insert(rarityNames, name)
				rarityOrder[name] = index
			end
		end
	end

	local MinRarityOptions = {"Any"}
	local SellRarityOptions = {"None"}
	for _, name in ipairs(rarityNames) do
		table.insert(MinRarityOptions, name)
		table.insert(SellRarityOptions, name)
	end

	local function singleOption(option)
		if type(option) ~= "table" then
			return option
		end
		if option[1] ~= nil then
			return option[1]
		end
		for key, selected in pairs(option) do
			if selected == true then
				return key
			end
		end
		return nil
	end

	local function firstOption(option, allowed, fallback)
		local value = singleOption(option)
		if type(value) == "string" and table.find(allowed, value) then
			return value
		end
		return fallback
	end

	local function speciesInfo(speciesId)
		local config = getConfig()
		local animals = config and config.Animals
		local info = animals and animals[speciesId]
		if type(info) == "table" then
			return info
		end
		return nil
	end

	local function speciesRank(speciesId)
		local info = speciesInfo(speciesId)
		return info and rarityOrder[info.Rarity] or 0
	end

	local function speciesIncome(speciesId)
		local info = speciesInfo(speciesId)
		return info and tonumber(info.IncomePerSecond) or 0
	end

	local function getBase()
		local bases = resolve(Workspace, "Map", "Bases")
		if not bases then
			return nil
		end
		local name = LocalPlayer:GetAttribute("BaseName")
		if type(name) == "string" then
			local base = bases:FindFirstChild(name)
			if base then
				return base
			end
		end
		for _, base in ipairs(bases:GetChildren()) do
			if base:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
				return base
			end
		end
		return nil
	end

	local function getTreadmillPart()
		local base = getBase()
		local treadmill = base and base:FindFirstChild("_Treadmill")
		local part = treadmill and treadmill:FindFirstChild("BoundingBoxPart", true)
		if part and part:IsA("BasePart") then
			return part
		end
		return nil
	end

	local function getSignButton(signName)
		local base = getBase()
		local sign = base and base:FindFirstChild(signName)
		local button = sign and sign:FindFirstChild("ButtonTop", true)
		if button and button:IsA("BasePart") then
			return button
		end
		return nil
	end

	local function standOffset()
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			return humanoid.HipHeight + root.Size.Y / 2
		end
		return 3
	end

	local function stopMovement()
		movementToken += 1
		if activeTween then
			local tween = activeTween
			activeTween = nil
			pcall(function()
				tween:Cancel()
			end)
		end
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			pcall(function()
				humanoid:MoveTo(root.Position)
			end)
		end
	end

	local function moveTo(position, options)
		options = options or {}
		local job = options.job
		local arrive = options.arrive or state.arriveDistance
		local method = options.method or state.method
		local _, _, startRoot = getCharacter()
		if not startRoot then
			return false
		end
		stopMovement()
		local token = movementToken
		local function aborted()
			return unloaded or (job and job.cancelled) or token ~= movementToken
		end
		local function reached()
			local _, _, currentRoot = getCharacter()
			return currentRoot ~= nil and (currentRoot.Position - position).Magnitude <= arrive
		end
		local function tweenTo()
			local _, _, currentRoot = getCharacter()
			if not currentRoot then
				return false
			end
			local distance = (currentRoot.Position - position).Magnitude
			local speed = math.max(Config.MinTweenSpeed, tonumber(state.moveSpeed) or 16)
			local duration = math.max(0.05, distance / speed)
			local orientation = currentRoot.CFrame - currentRoot.CFrame.Position
			local tween = TweenService:Create(currentRoot, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position) * orientation})
			activeTween = tween
			local finished = false
			local completedConn = tween.Completed:Connect(function(playbackState)
				if playbackState == Enum.PlaybackState.Completed then
					finished = true
				end
			end)
			tween:Play()
			local startedAt = os.clock()
			while not finished and not aborted() and os.clock() - startedAt < duration + 2 do
				task.wait(0.03)
			end
			completedConn:Disconnect()
			if not finished then
				pcall(function()
					tween:Cancel()
				end)
			end
			if activeTween == tween then
				activeTween = nil
			end
			pcall(function()
				tween:Destroy()
			end)
			local _, _, endRoot = getCharacter()
			if endRoot then
				pcall(function()
					endRoot.AssemblyLinearVelocity = Vector3.zero
				end)
			end
			return finished and reached()
		end
		local function walkTo()
			local deadline = os.clock() + state.moveTimeout
			local waypoints = nil
			if state.pathfinding then
				local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
				local _, _, pathRoot = getCharacter()
				local okPath = pathRoot and pcall(function()
					path:ComputeAsync(pathRoot.Position, position)
				end)
				if okPath and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end
			local lastIssue = 0
			local waypointIndex = 1
			while os.clock() < deadline and not aborted() do
				local _, currentHumanoid, currentRoot = getCharacter()
				if not currentRoot then
					return false
				end
				if reached() then
					return true
				end
				local goal = position
				if waypoints and waypoints[waypointIndex] then
					goal = waypoints[waypointIndex].Position
					if (currentRoot.Position - goal).Magnitude < 4 then
						if waypoints[waypointIndex].Action == Enum.PathWaypointAction.Jump then
							currentHumanoid.Jump = true
						end
						waypointIndex += 1
						lastIssue = 0
					end
				end
				if os.clock() - lastIssue >= 1.5 then
					lastIssue = os.clock()
					currentHumanoid:MoveTo(goal)
				end
				task.wait(0.1)
			end
			return reached()
		end
		local result = false
		if method == "Teleport" then
			local _, _, currentRoot = getCharacter()
			if currentRoot then
				local orientation = currentRoot.CFrame - currentRoot.CFrame.Position
				currentRoot.CFrame = CFrame.new(position) * orientation
				currentRoot.AssemblyLinearVelocity = Vector3.zero
				task.wait(0.05)
			end
			result = reached()
		elseif method == "Tween" then
			result = tweenTo()
		else
			result = walkTo()
			if not result and not aborted() then
				result = tweenTo()
			end
		end
		if token == movementToken then
			local _, humanoid, root = getCharacter()
			if humanoid and root then
				pcall(function()
					humanoid:MoveTo(root.Position)
				end)
			end
		end
		return result
	end

	local function submitJob(job)
		local dedupeKey = job.owner .. ":" .. tostring(job.key or "")
		if currentJob and currentJob.dedupe == dedupeKey and not currentJob.cancelled then
			return false
		end
		for _, queued in ipairs(queue) do
			if queued.dedupe == dedupeKey then
				return false
			end
		end
		job.dedupe = dedupeKey
		job.cancelled = false
		job.timeout = job.timeout or Config.JobTimeout
		table.insert(queue, job)
		return true
	end

	local function removeJobs(owner)
		for index = #queue, 1, -1 do
			if queue[index].owner == owner then
				table.remove(queue, index)
			end
		end
		if currentJob and currentJob.owner == owner then
			currentJob.cancelled = true
			stopMovement()
		end
	end

	local function pickJob()
		local best = nil
		for _, job in ipairs(queue) do
			if not best or job.priority > best.priority then
				best = job
			elseif job.priority == best.priority and (lastServed[job.owner] or 0) < (lastServed[best.owner] or 0) then
				best = job
			end
		end
		if best then
			local index = table.find(queue, best)
			if index then
				table.remove(queue, index)
			end
		end
		return best
	end

	local function schedulerTick()
		if currentJob then
			return
		end
		local job = pickJob()
		if not job then
			return
		end
		if not getCharacter() then
			table.insert(queue, job)
			return
		end
		currentJob = job
		lastServed[job.owner] = os.clock()
		local finished = false
		task.spawn(function()
			pcall(job.run, job)
			finished = true
		end)
		local startedAt = os.clock()
		while not finished and not job.cancelled and not unloaded and os.clock() - startedAt < job.timeout and getCharacter() do
			task.wait(0.05)
		end
		if not finished then
			job.cancelled = true
			stopMovement()
			local grace = os.clock()
			while not finished and os.clock() - grace < 0.6 do
				task.wait(0.05)
			end
		end
		currentJob = nil
	end

	local function clearAllJobs()
		table.clear(queue)
		if currentJob then
			currentJob.cancelled = true
		end
		stopMovement()
	end

	local function stageName()
		local module = getController("KnifeStage")
		if not module or type(module.state) ~= "function" then
			return nil
		end
		local ok, value = pcall(module.state)
		if ok then
			return value
		end
		return nil
	end

	local function hasKnife()
		local character = LocalPlayer.Character
		local tool = character and character:FindFirstChild("Knife")
		return tool ~= nil and tool:IsA("Tool")
	end

	local function ensureKnife()
		if hasKnife() then
			return
		end
		if os.clock() - lastSelect < 1.5 then
			return
		end
		lastSelect = os.clock()
		local toolbar = getController("ToolbarController")
		if toolbar and type(toolbar.selectItem) == "function" then
			pcall(toolbar.selectItem, "Knife")
		end
	end

	local function pickTarget()
		local field = getController("FieldController")
		if not field or type(field.list) ~= "function" then
			return nil
		end
		local ok, list = pcall(field.list)
		if not ok or type(list) ~= "table" then
			return nil
		end
		local _, _, root = getCharacter()
		local now = os.clock()
		local best, bestKey, bestDistance = nil, -math.huge, math.huge
		for _, animal in pairs(list) do
			if type(animal) == "table" and animal.reachable and animal.id ~= nil and (skipUntil[animal.id] or 0) < now then
				local rank = speciesRank(animal.speciesId)
				if rank >= state.minRank then
					local distance = math.huge
					if root and typeof(animal.root) == "Instance" and animal.root:IsA("BasePart") then
						distance = (animal.root.Position - root.Position).Magnitude
					end
					local key
					if state.targetMode == "Highest Rarity" then
						key = rank * 1e12 + speciesIncome(animal.speciesId)
					elseif state.targetMode == "Nearest" then
						key = -distance
					else
						key = speciesIncome(animal.speciesId)
					end
					if key > bestKey or (key == bestKey and distance < bestDistance) then
						best, bestKey, bestDistance = animal, key, distance
					end
				end
			end
		end
		return best
	end

	local function pruneSkips()
		local now = os.clock()
		for id, untilAt in pairs(skipUntil) do
			if untilAt < now then
				skipUntil[id] = nil
			end
		end
	end

	local function throwTick()
		local stage = getController("KnifeStage")
		local knife = getController("KnifeController")
		if not stage or not knife then
			notifyOnce("no_knife_modules", "Game Modules", "Knife controllers were not found")
			return
		end
		if currentJob and currentJob.owner ~= "Treadmill" then
			return
		end
		local stageValue = stageName()
		local full = LocalPlayer:GetAttribute("BackpackFull") == true
		local onTreadmill = LocalPlayer:GetAttribute("OnTreadmill") == true
		local target = pickTarget()
		if target and not full then
			lastTargetSeen = os.clock()
			if currentJob and currentJob.owner == "Treadmill" then
				removeJobs("Treadmill")
			end
		end
		if onTreadmill then
			if target and not full and os.clock() - lastExit > Config.ExitCooldown then
				lastExit = os.clock()
				fireRemote("ExitTreadmill")
			end
			return
		end
		if full then
			if stageValue == "aiming" then
				pcall(stage.leave)
			end
			return
		end
		if stageValue == "idle" then
			if not target then
				return
			end
			ensureKnife()
			pcall(stage.enterNow)
			return
		end
		if stageValue ~= "aiming" then
			return
		end
		if not target then
			aimId = nil
			noTargetSince = noTargetSince or os.clock()
			if state.autoTreadmill and state.leaveWhenEmpty and os.clock() - noTargetSince > Config.EmptyLeaveSeconds then
				noTargetSince = nil
				pcall(stage.leave)
			end
			return
		end
		noTargetSince = nil
		if not hasKnife() then
			ensureKnife()
			return
		end
		if aimId ~= target.id then
			aimId = target.id
			aimSince = os.clock()
			return
		end
		if os.clock() - aimSince < state.aimDelay then
			return
		end
		local okBusy, busy = pcall(knife.isBusy)
		if okBusy and busy then
			return
		end
		local ok, sent = pcall(knife.throwAt, target)
		if ok and sent then
			local count = (tries[target.id] or 0) + 1
			if count >= Config.MaxTries then
				skipUntil[target.id] = os.clock() + Config.SkipSeconds
				tries[target.id] = nil
			else
				tries[target.id] = count
			end
			aimId = nil
			pruneSkips()
		end
	end

	local function treadmillJobRun(job)
		local part = getTreadmillPart()
		if not part then
			notifyOnce("no_treadmill", "Treadmill Missing", "Your treadmill was not found")
			return false
		end
		if LocalPlayer:GetAttribute("OnTreadmill") == true then
			return true
		end
		moveTo(part.Position, {job = job, arrive = 3})
		local deadline = os.clock() + 3
		while os.clock() < deadline and not job.cancelled and LocalPlayer:GetAttribute("OnTreadmill") ~= true do
			task.wait(0.1)
		end
		if LocalPlayer:GetAttribute("OnTreadmill") ~= true and not job.cancelled then
			moveTo(part.Position, {job = job, arrive = 2, method = "Tween"})
			task.wait(0.5)
		end
		return LocalPlayer:GetAttribute("OnTreadmill") == true
	end

	local function treadmillTick()
		if LocalPlayer:GetAttribute("OnTreadmill") == true or currentJob then
			return
		end
		local full = LocalPlayer:GetAttribute("BackpackFull") == true
		local allowed = not state.autoThrow or full or os.clock() - lastTargetSeen > Config.TreadmillIdleSeconds
		if not allowed then
			return
		end
		local stageValue = stageName()
		if stageValue ~= nil and stageValue ~= "idle" then
			return
		end
		submitJob({owner = "Treadmill", key = "treadmill", priority = Priority.Treadmill, timeout = 25, run = treadmillJobRun})
	end

	local function tapTick()
		if LocalPlayer:GetAttribute("OnTreadmill") ~= true then
			return
		end
		local offer = LocalPlayer:GetAttribute("TreadmillTapOffer")
		if typeof(offer) ~= "number" or offer == lastTreadmillTap then
			return
		end
		local endsAt = LocalPlayer:GetAttribute("TreadmillTapOfferEndsAt")
		if typeof(endsAt) ~= "number" or endsAt <= Workspace:GetServerTimeNow() then
			return
		end
		lastTreadmillTap = offer
		fireRemote("TreadmillTap", offer)
	end

	local function leaveActivities(job)
		if LocalPlayer:GetAttribute("OnTreadmill") == true then
			fireRemote("ExitTreadmill")
			local deadline = os.clock() + 3
			while os.clock() < deadline and not job.cancelled and LocalPlayer:GetAttribute("OnTreadmill") == true do
				task.wait(0.1)
			end
		end
		local stage = getController("KnifeStage")
		local deadline = os.clock() + 4
		while os.clock() < deadline and not job.cancelled do
			local value = stageName()
			if value == nil or value == "idle" then
				return true
			end
			if value == "aiming" and stage then
				pcall(stage.leave)
			end
			task.wait(0.2)
		end
		return stageName() == nil or stageName() == "idle"
	end

	local function upgradeCost(kind)
		local base = getBase()
		local config = getConfig()
		local progression = config and config.Progression
		if not base or type(progression) ~= "table" then
			return nil
		end
		if kind == "Treadmill" then
			if base:GetAttribute("TreadmillUnlocked") ~= true then
				return nil
			end
			local level = tonumber(base:GetAttribute("TreadmillLevel")) or 1
			local entry = type(progression.TreadmillLevels) == "table" and progression.TreadmillLevels[level + 1]
			return type(entry) == "table" and tonumber(entry.CashCost) or nil
		end
		local level = tonumber(base:GetAttribute("BaseLevel")) or 1
		local entry = type(progression.BaseLevels) == "table" and progression.BaseLevels[level + 1]
		return type(entry) == "table" and tonumber(entry.CashCost) or nil
	end

	local function upgradeJobRun(job)
		local kind = job.kind
		local signName = kind == "Treadmill" and "TreadmillSign" or "BaseSign"
		local action = kind == "Treadmill" and "UpgradeTreadmill" or "UpgradeBase"
		local button = getSignButton(signName)
		if not button then
			notifyOnce("no_sign_" .. kind, "Upgrade Sign Missing", signName .. " was not found")
			return false
		end
		if not leaveActivities(job) or job.cancelled then
			return false
		end
		moveTo(button.Position, {job = job, arrive = 7})
		if job.cancelled then
			return false
		end
		task.wait(0.3)
		fireRemote("ProgressionAction", action)
		task.wait(0.5)
		return true
	end

	local function upgradeTick()
		local coins = getCoins()
		if not coins then
			return
		end
		for _, kind in ipairs({"Treadmill", "Base"}) do
			if flags["Upgrade" .. kind] and os.clock() >= upgradeCooldown[kind] then
				local cost = upgradeCost(kind)
				if cost and coins >= cost then
					upgradeCooldown[kind] = os.clock() + 4
					submitJob({owner = "Upgrade", key = kind, kind = kind, priority = Priority.Upgrade, timeout = 25, run = upgradeJobRun})
					return
				end
			end
		end
	end

	local function claimTick()
		if flags.ClaimDaily and os.clock() >= claimCooldown.Daily then
			local daily = getController("DailyRewardController")
			if daily and type(daily.state) == "function" then
				local ok, info = pcall(daily.state)
				if ok and type(info) == "table" and info.ready == true then
					claimCooldown.Daily = os.clock() + 30
					pcall(daily.claim)
					return
				end
			end
		end
		if flags.ClaimPlaytime and os.clock() >= claimCooldown.Playtime then
			local playtime = getController("PlaytimeController")
			if playtime and type(playtime.state) == "function" then
				local ok, info = pcall(playtime.state)
				if ok and type(info) == "table" and type(info.gifts) == "table" then
					for _, gift in pairs(info.gifts) do
						if type(gift) == "table" and gift.ready == true and gift.claimed ~= true and gift.index ~= nil then
							claimCooldown.Playtime = os.clock() + 1.5
							pcall(playtime.claim, gift.index)
							return
						end
					end
				end
			end
		end
		if flags.ClaimIndex and os.clock() - lastIndexClaim >= 60 then
			lastIndexClaim = os.clock()
			fireRemote("IndexAction", "ClaimAll")
		end
	end

	local function luckyTick()
		local count = tonumber(LocalPlayer:GetAttribute("LuckyCasts")) or 0
		if count > 0 and LocalPlayer:GetAttribute("LuckyArmed") ~= true and os.clock() - lastLucky > 2.5 then
			lastLucky = os.clock()
			fireRemote("LuckyCast", "Use")
		end
	end

	local function equipTick()
		local inventory = LocalPlayer:FindFirstChild("PetInventory")
		if inventory and #inventory:GetChildren() > 0 and os.clock() - lastEquip >= 1 then
			lastEquip = os.clock()
			fireRemote("PetEquipmentAction", "EquipBest")
		end
	end

	local function sellTick()
		if state.sellRank <= 0 then
			return
		end
		local inventory = LocalPlayer:FindFirstChild("PetInventory")
		if not inventory then
			return
		end
		local sold = 0
		for _, entry in ipairs(inventory:GetChildren()) do
			if sold >= 20 or unloaded then
				break
			end
			if entry:IsA("StringValue") then
				local rank = speciesRank(entry.Value)
				if rank > 0 and rank <= state.sellRank then
					fireRemote("PetEquipmentAction", "Sell", entry.Name)
					sold += 1
					task.wait(0.15)
				end
			end
		end
	end

	local function buyBait()
		local ok, result = fireRemote("BaitAction", "Buy", state.baitChoice)
		if ok then
			notify("Bait", "Buy request sent for " .. tostring(state.baitChoice), 2)
		else
			notify("Bait", "Buy request failed", 2)
		end
		return result
	end

	local function intervalOf(getter, minimum)
		return function()
			return math.max(tonumber(getter()) or minimum, minimum)
		end
	end

	local targetPosition

	local function returnToBase()
		if not targetPosition("Own Base") then
			return
		end
		submitJob({owner = "ReturnBase", key = "base", priority = Priority.ReturnBase, timeout = state.moveTimeout + 10, run = function(job)
			leaveActivities(job)
			if job.cancelled then
				return false
			end
			local position = targetPosition("Own Base")
			if not position then
				return false
			end
			return moveTo(position, {job = job})
		end})
	end

	local function applyThrow(active)
		local wasActive = state.autoThrow
		state.autoThrow = active
		aimId = nil
		noTargetSince = nil
		setLoop("AutoThrow", active, intervalOf(function()
			return state.throwDelay
		end, 0.05), throwTick)
		if not active and wasActive then
			local stage = getController("KnifeStage")
			if stage and stageName() == "aiming" then
				pcall(stage.leave)
			end
			returnToBase()
		end
	end

	local function applyTreadmill(active)
		state.autoTreadmill = active
		setLoop("AutoTreadmill", active, intervalOf(function()
			return 1
		end, 0.5), treadmillTick)
		if not active then
			removeJobs("Treadmill")
		end
	end

	local function applyTap(active)
		lastTreadmillTap = nil
		setLoop("AutoTreadmillTap", active, intervalOf(function()
			return 0.2
		end, 0.1), tapTick)
	end

	local function applyUpgrades()
		local active = flags.UpgradeBase or flags.UpgradeTreadmill
		setLoop("AutoUpgrade", active, intervalOf(function()
			return state.upgradeDelay
		end, 1), upgradeTick)
		if not active then
			removeJobs("Upgrade")
		end
	end

	local function applyClaims()
		local active = flags.ClaimDaily or flags.ClaimPlaytime or flags.ClaimIndex
		setLoop("AutoClaim", active, intervalOf(function()
			return state.claimDelay
		end, 1), claimTick)
	end

	local function applyLucky(active)
		setLoop("AutoLucky", active, intervalOf(function()
			return 1
		end, 0.5), luckyTick)
	end

	local function applyEquip(active)
		setLoop("AutoEquip", active, intervalOf(function()
			return state.equipDelay
		end, 5), equipTick)
	end

	local function applySell(active)
		setLoop("AutoSell", active, intervalOf(function()
			return 3
		end, 1), sellTick)
	end

	local function applyAntiAfk(active)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if not active then
			return
		end
		idleConn = LocalPlayer.Idled:Connect(function()
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end)
	end

	targetPosition = function(name)
		if name == "Own Base" then
			local base = getBase()
			if base then
				local ok, pivot = pcall(function()
					return base:GetPivot().Position
				end)
				if ok then
					return pivot + Vector3.new(0, standOffset() + 2, 0)
				end
			end
		elseif name == "Treadmill" then
			local part = getTreadmillPart()
			if part then
				return part.Position
			end
		elseif name == "Base Upgrade Sign" then
			local button = getSignButton("BaseSign")
			if button then
				return button.Position
			end
		elseif name == "Treadmill Upgrade Sign" then
			local button = getSignButton("TreadmillSign")
			if button then
				return button.Position
			end
		end
		return nil
	end

	local function lineList(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.name .. ": " .. entry.value)
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function describeValue(value)
		local kind = typeof(value)
		if kind == "number" then
			return formatNumber(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return kind
	end

	local function buildLeaderstatsText()
		local entries = {}
		if leaderstatsFolder and leaderstatsFolder.Parent then
			for _, stat in ipairs(leaderstatsFolder:GetChildren()) do
				local value = stat:IsA("ValueBase") and stat.Value or typeof(stat)
				table.insert(entries, {name = stat.Name, value = describeValue(value)})
			end
		end
		return lineList(entries)
	end

	local function buildAttributesText()
		local entries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(entries, {name = name, value = describeValue(value)})
		end
		return lineList(entries)
	end

	local function attachLeaderstats(folder)
		if folder == leaderstatsFolder then
			return
		end
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		table.clear(statConnections)
		leaderstatsFolder = folder
		statsDirty = true
		if not folder then
			return
		end
		local function watchStat(stat)
			if stat:IsA("ValueBase") then
				table.insert(statConnections, stat.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end
		for _, stat in ipairs(folder:GetChildren()) do
			watchStat(stat)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(function(stat)
			watchStat(stat)
			statsDirty = true
		end))
		table.insert(statConnections, folder.ChildRemoved:Connect(function()
			statsDirty = true
		end))
	end

	table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			attachLeaderstats(child)
		end
	end))
	table.insert(connections, LocalPlayer.AttributeChanged:Connect(function()
		statsDirty = true
	end))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			attachLeaderstats(folder)
		end
	end)

	local startCoreLoops

	local function addDropdown(tab, config, apply)
		config.Callback = function(option)
			local ok, err = pcall(apply, option)
			if not ok then
				notifyOnce("dropdown_" .. tostring(config.Name), "Dropdown", tostring(err))
			end
		end
		local object = tab:CreateDropdown(config)
		local initial = config.CurrentOption
		if type(object) == "table" and type(object.State) == "function" then
			local okState, value = pcall(object.State)
			if okState and value ~= nil then
				initial = value
			end
		end
		if not table.find(config.Options, singleOption(initial)) then
			initial = config.CurrentOption
			if type(object) == "table" and type(object.Set) == "function" then
				pcall(object.Set, object, initial)
			end
		end
		pcall(apply, initial)
		return object
	end

	local function addToggle(tab, key, config)
		local object = tab:CreateToggle(config)
		toggleObjects[key] = object
		return object
	end

	local statsTab = Window:CreateTab("Statistics", 4483362458)
	local _, _, _, leaderParagraph = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	local _, _, _, attributeParagraph = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})

	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	local trainTab = Window:CreateTab("Treadmill", 4483362458)
	local progressTab = Window:CreateTab("Progress", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	farmTab:CreateSection({Name = "Knife Throwing", Description = "Uses the game's own throw controllers"})
	local _, _, _, farmParagraph = farmTab:CreateParagraph({Title = "Farm Status", Content = "No data"})
	addToggle(farmTab, "AutoThrow", {Name = "Auto Throw", Description = "Equips the knife, enters the throw stage from anywhere, aims and throws at the best reachable animal. Stops while your backpack is full.", Flag = "kt_auto_throw", CurrentValue = false, Callback = function(value)
		applyThrow(value == true)
	end})
	addDropdown(farmTab, {Name = "Target Mode", Description = "Best Income picks the highest income animal, Highest Rarity the rarest, Nearest the closest.", Options = TargetModes, CurrentOption = "Highest Rarity", MultipleOptions = false, Flag = "kt_target_mode_v2"}, function(option)
		state.targetMode = firstOption(option, TargetModes, "Highest Rarity")
	end)
	addDropdown(farmTab, {Name = "Minimum Rarity", Description = "Animals below this rarity are ignored. Any throws at everything.", Options = MinRarityOptions, CurrentOption = "Any", MultipleOptions = false, Flag = "kt_min_rarity"}, function(option)
		local value = singleOption(option)
		state.minRank = value and rarityOrder[value] or 0
	end)
	farmTab:CreateSlider({Name = "Aim Delay", Description = "Seconds spent aiming at a target before the throw.", Range = {0.55, 3}, Increment = 0.05, CurrentValue = 0.6, Suffix = "s", Flag = "kt_aim_delay", Callback = function(value)
		state.aimDelay = tonumber(value) or 0.6
	end})
	farmTab:CreateSlider({Name = "Throw Loop Delay", Description = "Seconds between throw decisions.", Range = {0.05, 1}, Increment = 0.05, CurrentValue = 0.15, Suffix = "s", Flag = "kt_throw_delay", Callback = function(value)
		state.throwDelay = tonumber(value) or 0.15
	end})
	farmTab:CreateSection({Name = "Pets And Luck", Description = "Backpack pets and lucky casts"})
	addToggle(farmTab, "AutoEquip", {Name = "Auto Equip Best Pets", Description = "Sends the game's Equip Best action while your backpack holds pets.", Flag = "kt_auto_equip", CurrentValue = false, Callback = function(value)
		applyEquip(value == true)
	end})
	farmTab:CreateSlider({Name = "Equip Interval", Description = "Seconds between Equip Best requests.", Range = {5, 120}, Increment = 5, CurrentValue = 20, Suffix = "s", Flag = "kt_equip_delay", Callback = function(value)
		state.equipDelay = tonumber(value) or 20
	end})
	addToggle(farmTab, "AutoLucky", {Name = "Auto Lucky Cast", Description = "Arms a lucky cast whenever you own one and none is armed.", Flag = "kt_auto_lucky", CurrentValue = false, Callback = function(value)
		applyLucky(value == true)
	end})
	farmTab:CreateSection({Name = "Selling", Description = "Irreversible: sells backpack pets"})
	addDropdown(farmTab, {Name = "Sell Up To Rarity", Description = "Backpack pets of this rarity and below are sold. None sells nothing.", Options = SellRarityOptions, CurrentOption = "None", MultipleOptions = false, Flag = "kt_sell_rarity"}, function(option)
		local value = singleOption(option)
		state.sellRank = value and rarityOrder[value] or 0
	end)
	local sellToggle
	sellToggle = addToggle(farmTab, "AutoSell", {Name = "Auto Sell Backpack Pets", Description = "Warning: sells pets permanently. Asks for confirmation each time it is turned on.", CurrentValue = false, Callback = function(value)
		if not value then
			applySell(false)
			return
		end
		Gui:ConfirmationAction({Title = "Auto Sell", Message = "Sell backpack pets up to the selected rarity automatically? This cannot be undone.", ConfirmText = "Enable", CancelText = "Cancel", OnConfirm = function()
			applySell(true)
		end, OnCancel = function()
			if sellToggle and sellToggle.State() then
				pcall(sellToggle.Set, false)
			end
		end})
	end})
	local sellDebounce = 0
	farmTab:CreateButton({Name = "Sell Backpack Now", Description = "Sells backpack pets up to the selected rarity once, after confirmation.", Interact = "Sell", Callback = function()
		if os.clock() - sellDebounce < 2 then
			return
		end
		sellDebounce = os.clock()
		Gui:ConfirmationAction({Title = "Sell Pets", Message = "Sell backpack pets up to the selected rarity now? This cannot be undone.", ConfirmText = "Sell", CancelText = "Cancel", OnConfirm = function()
			task.spawn(sellTick)
		end})
	end})

	trainTab:CreateSection({Name = "Treadmill", Description = "Idle income while no animal can be thrown at"})
	addToggle(trainTab, "AutoTreadmill", {Name = "Auto Treadmill", Description = "Walks onto your treadmill when throwing has nothing to do, and steps off again when a target appears.", Flag = "kt_auto_treadmill", CurrentValue = false, Callback = function(value)
		applyTreadmill(value == true)
	end})
	trainTab:CreateToggle({Name = "Leave Throw Stage When Empty", Description = "Leaves the throw stage after a few seconds without a target so the treadmill can run.", Flag = "kt_leave_empty", CurrentValue = true, Callback = function(value)
		state.leaveWhenEmpty = value == true
	end})
	addToggle(trainTab, "AutoTap", {Name = "Auto Treadmill Tap", Description = "Accepts the treadmill boost offer as soon as it appears.", Flag = "kt_auto_tap", CurrentValue = false, Callback = function(value)
		applyTap(value == true)
	end})

	progressTab:CreateSection({Name = "Next Goal", Description = "Live requirement tracker"})
	local _, _, _, goalParagraph = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	progressTab:CreateSection({Name = "Upgrades", Description = "Walks to the sign and buys the next level when affordable"})
	addToggle(progressTab, "UpgradeTreadmill", {Name = "Auto Upgrade Treadmill", Description = "Buys the next treadmill level once you can afford it.", Flag = "kt_up_treadmill", CurrentValue = false, Callback = function(value)
		flags.UpgradeTreadmill = value == true
		applyUpgrades()
	end})
	addToggle(progressTab, "UpgradeBase", {Name = "Auto Upgrade Base", Description = "Buys the next base level once you can afford it.", Flag = "kt_up_base", CurrentValue = false, Callback = function(value)
		flags.UpgradeBase = value == true
		applyUpgrades()
	end})
	progressTab:CreateSlider({Name = "Upgrade Delay", Description = "Seconds between upgrade checks.", Range = {1, 30}, Increment = 1, CurrentValue = 2, Suffix = "s", Flag = "kt_up_delay", Callback = function(value)
		state.upgradeDelay = tonumber(value) or 2
	end})
	progressTab:CreateSection({Name = "Claims", Description = "Rewards are claimed only when the game reports them ready"})
	addToggle(progressTab, "ClaimDaily", {Name = "Auto Claim Daily Reward", Description = "Claims the daily reward when it is ready.", Flag = "kt_claim_daily", CurrentValue = false, Callback = function(value)
		flags.ClaimDaily = value == true
		applyClaims()
	end})
	addToggle(progressTab, "ClaimPlaytime", {Name = "Auto Claim Playtime Gifts", Description = "Claims playtime gifts as they become ready.", Flag = "kt_claim_playtime", CurrentValue = false, Callback = function(value)
		flags.ClaimPlaytime = value == true
		applyClaims()
	end})
	addToggle(progressTab, "ClaimIndex", {Name = "Auto Claim Index Rewards", Description = "Sends Claim All for the animal index once a minute.", Flag = "kt_claim_index", CurrentValue = false, Callback = function(value)
		flags.ClaimIndex = value == true
		applyClaims()
	end})
	progressTab:CreateSlider({Name = "Claim Delay", Description = "Seconds between reward checks.", Range = {2, 60}, Increment = 1, CurrentValue = 5, Suffix = "s", Flag = "kt_claim_delay", Callback = function(value)
		state.claimDelay = tonumber(value) or 5
	end})
	progressTab:CreateSection({Name = "Bait", Description = "One purchase per press"})
	local baitIds = {}
	do
		local config = getConfig()
		for _, bait in ipairs(config and type(config.Baits) == "table" and config.Baits or {}) do
			if type(bait) == "table" and type(bait.Id) == "string" then
				table.insert(baitIds, bait.Id)
			end
		end
		if #baitIds == 0 then
			baitIds = {"Earthworm", "Cricket", "Shrimp"}
		end
	end
	addDropdown(progressTab, {Name = "Bait", Description = "Bait bought by the button below.", Options = baitIds, CurrentOption = table.find(baitIds, "Cricket") and "Cricket" or baitIds[1], MultipleOptions = false, Flag = "kt_bait_choice"}, function(option)
		state.baitChoice = firstOption(option, baitIds, baitIds[1])
	end)
	local baitDebounce = 0
	progressTab:CreateButton({Name = "Buy Selected Bait", Description = "Sends a single buy request for the selected bait.", Interact = "Buy", Callback = function()
		if os.clock() - baitDebounce < 1 then
			return
		end
		baitDebounce = os.clock()
		task.spawn(buyBait)
	end})

	local moduleOrder = {"ClaimDaily", "ClaimPlaytime", "ClaimIndex", "UpgradeTreadmill", "UpgradeBase", "AutoLucky", "AutoEquip", "AutoThrow", "AutoTreadmill", "AutoTap"}

	local function applyMaster(active)
		for _, key in ipairs(moduleOrder) do
			local object = toggleObjects[key]
			if object then
				if active then
					if not object.State() then
						masterApplied[key] = true
						pcall(object.Set, true)
					end
				elseif masterApplied[key] then
					masterApplied[key] = nil
					pcall(object.Set, false)
				end
			end
		end
	end

	progressTab:CreateSection({Name = "Master", Description = "Follows claim, spend, throw, treadmill"})
	local masterToggle = progressTab:CreateToggle({Name = "Auto Progress", Description = "Turns on every claim, upgrade, throw and treadmill module. Selling stays off.", Flag = "kt_auto_progress", CurrentValue = false, Callback = function(value)
		applyMaster(value == true)
	end})
	toggleObjects.AutoProgress = masterToggle

	teleportTab:CreateSection({Name = "Movement", Description = "How the character travels"})
	addDropdown(teleportTab, {Name = "Movement Method", Description = "Click To Move walks, Tween glides, Teleport jumps instantly. Used for the treadmill and upgrade signs.", Options = MovementMethods, CurrentOption = "Teleport", Flag = "kt_move_method_v2"}, function(option)
		state.method = firstOption(option, MovementMethods, "Teleport")
	end)
	teleportTab:CreateSlider({Name = "Movement Speed", Description = "Studs per second for the Tween method. Click To Move uses your own walk speed.", Range = {8, 200}, Increment = 1, CurrentValue = 16, Flag = "kt_move_speed", Callback = function(value)
		state.moveSpeed = tonumber(value) or 16
	end})
	teleportTab:CreateToggle({Name = "Use Pathfinding", Description = "Applies to the Click To Move method only.", Flag = "kt_pathfinding", CurrentValue = false, Callback = function(value)
		state.pathfinding = value == true
	end})
	teleportTab:CreateSlider({Name = "Arrival Distance", Description = "How close counts as arrived.", Range = {1, 15}, Increment = 1, CurrentValue = 4, Flag = "kt_arrive", Callback = function(value)
		state.arriveDistance = tonumber(value) or 4
	end})
	teleportTab:CreateSlider({Name = "Move Timeout", Description = "Seconds before a walking move falls back to a tween.", Range = {3, 60}, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = "kt_move_timeout", Callback = function(value)
		state.moveTimeout = tonumber(value) or 15
	end})
	addDropdown(teleportTab, {Name = "Teleport Target", Description = "Destination used by Move To Selected.", Options = TeleportTargets, CurrentOption = "Own Base", Flag = "kt_move_target"}, function(option)
		selectedTarget = firstOption(option, TeleportTargets, "Own Base")
	end)
	local moveDebounce = 0
	teleportTab:CreateButton({Name = "Move To Selected", Description = "Moves to the selected target with the chosen method.", Interact = "Go", Callback = function()
		if os.clock() - moveDebounce < 1 then
			return
		end
		moveDebounce = os.clock()
		local target = selectedTarget
		if not targetPosition(target) then
			notify("Teleport", "Target not found", 2)
			return
		end
		submitJob({owner = "ManualButton", priority = Priority.ManualButton, key = target, timeout = state.moveTimeout + 8, run = function(job)
			leaveActivities(job)
			local position = targetPosition(target)
			if not position then
				return false
			end
			return moveTo(position, {job = job})
		end})
	end})
	teleportTab:CreateButton({Name = "Cancel Movement", Description = "Cancels the manual movement in progress.", Interact = "Cancel", Callback = function()
		removeJobs("ManualButton")
		stopMovement()
	end})

	utilsTab:CreateToggle({Name = "Anti AFK", Description = "Prevents the idle kick using a virtual click.", Flag = "kt_anti_afk", CurrentValue = false, Callback = function(value)
		applyAntiAfk(value == true)
	end})
	utilsTab:CreateButton({Name = "Stop All Automation", Description = "Turns off every automation, clears queued jobs and stops movement.", Interact = "Stop", Callback = function()
		for _, object in pairs(toggleObjects) do
			if object.State() then
				pcall(object.Set, false)
			end
		end
		for key in pairs(generation) do
			generation[key] += 1
		end
		table.clear(masterApplied)
		clearAllJobs()
		startCoreLoops()
		notify("Automation", "All automation stopped", 2)
	end})

	local unverifiedNote = "Unverified: needs more data"
	experimentalTab:CreateSection({Name = "Unverified", Description = "Actions that never appeared in the recorded remote log"})
	for _, entry in ipairs({
		{"Auto Fishing", "The fishing cast remote was only found in the game files, not in the log."},
		{"Auto Welcome Back Claim", "The claim remote was only found in the game files, not in the log."},
		{"Auto Free Gift Claim", "The claim remote was only found in the game files, not in the log."}
	}) do
		experimentalTab:CreateToggle({Name = entry[1], Description = "Warning: " .. entry[2] .. " Notify only.", CurrentValue = false, Callback = function(value)
			if value then
				notify(entry[1], unverifiedNote, 3)
			end
		end})
	end

	startCoreLoops = function()
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerTick)
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, function()
			if not statsDirty then
				return
			end
			statsDirty = false
			setParagraph(leaderParagraph, buildLeaderstatsText())
			setParagraph(attributeParagraph, buildAttributesText())
		end)
		setLoop("FarmStatus", true, function()
			return 1
		end, function()
			local coins = getCoins()
			local field = getController("FieldController")
			local reachable, total = 0, 0
			if field and type(field.list) == "function" then
				local ok, list = pcall(field.list)
				if ok and type(list) == "table" then
					for _, animal in pairs(list) do
						if type(animal) == "table" then
							total += 1
							if animal.reachable then
								reachable += 1
							end
						end
					end
				end
			end
			local inventory = LocalPlayer:FindFirstChild("PetInventory")
			local equipped = LocalPlayer:FindFirstChild("EquippedPets")
			setParagraph(farmParagraph, "Coins: " .. (coins and formatNumber(coins) or "No data")
				.. "\nThrow stage: " .. tostring(stageName())
				.. "\nKnife equipped: " .. tostring(hasKnife())
				.. "\nAnimals reachable: " .. reachable .. " of " .. total
				.. "\nBackpack full: " .. tostring(LocalPlayer:GetAttribute("BackpackFull") == true)
				.. "\nOn treadmill: " .. tostring(LocalPlayer:GetAttribute("OnTreadmill") == true)
				.. "\nBackpack pets: " .. (inventory and #inventory:GetChildren() or 0)
				.. "\nEquipped pets: " .. (equipped and #equipped:GetChildren() or 0)
				.. "\nLucky casts: " .. tostring(LocalPlayer:GetAttribute("LuckyCasts") or 0)
				.. "\nMovement: " .. state.method
				.. "\nQueued jobs: " .. #queue
				.. "\nCurrent job: " .. (currentJob and currentJob.owner or "Idle")
				.. "\nLast error: " .. state.lastError)
		end)
		setLoop("NextGoalRefresh", true, function()
			return 1
		end, function()
			local coins = getCoins()
			if not coins then
				setParagraph(goalParagraph, "No data")
				return
			end
			local base = getBase()
			local lines = {"Coins: " .. formatNumber(coins)}
			local treadmillCost = upgradeCost("Treadmill")
			if treadmillCost then
				table.insert(lines, "Treadmill level " .. ((tonumber(base and base:GetAttribute("TreadmillLevel")) or 1) + 1) .. ": cost " .. formatNumber(treadmillCost) .. ", remaining " .. formatNumber(math.max(0, treadmillCost - coins)))
			else
				table.insert(lines, "Treadmill: no further upgrade or locked")
			end
			local baseCost = upgradeCost("Base")
			if baseCost then
				table.insert(lines, "Base level " .. ((tonumber(base and base:GetAttribute("BaseLevel")) or 1) + 1) .. ": cost " .. formatNumber(baseCost) .. ", remaining " .. formatNumber(math.max(0, baseCost - coins)))
			else
				table.insert(lines, "Base: no further upgrade")
			end
			setParagraph(goalParagraph, table.concat(lines, "\n"))
		end)
	end
	startCoreLoops()

	if #missingRemotes > 0 then
		table.sort(missingRemotes)
		local names = {}
		for index = 1, math.min(3, #missingRemotes) do
			table.insert(names, missingRemotes[index])
		end
		notify("Remote Check", #missingRemotes .. " missing: " .. table.concat(names, ", "), 5)
	else
		notify("Remote Check", "All remotes found", 3)
	end

	if masterToggle.State() then
		task.defer(applyMaster, true)
	end

	local function unload()
		unloaded = true
		for key in pairs(generation) do
			generation[key] += 1
		end
		clearAllJobs()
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
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
	end

	return {
		Tabs = {statsTab, farmTab, trainTab, progressTab, teleportTab, utilsTab, experimentalTab},
		Unload = unload
	}
end

return Framework