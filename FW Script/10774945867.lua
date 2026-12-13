local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local Workspace = game:GetService("Workspace")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local UserInputService = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")

	local localPlayer = Players.LocalPlayer

	local GameData = {
		Upgrades = {
			["fill-speed"] = { id = "fill-speed", observedInSpyLog = true },
			["walkspeed"] = { id = "walkspeed", observedInSpyLog = true },
			["water-pressure"] = { id = "water-pressure", observedInSpyLog = true },
			["water-capacity"] = { id = "water-capacity", observedInSpyLog = true },
			["bottomless-bucket"] = { id = "bottomless-bucket", observedInSpyLog = true },
			["double-pour"] = { id = "double-pour", observedInSpyLog = true },
			["swimmer"] = { id = "swimmer", observedInSpyLog = true },
			["lucky-fill"] = { id = "lucky-fill", observedInSpyLog = true },
			["deep-breath"] = { id = "deep-breath", observedInSpyLog = true },
			["swim-speed"] = { id = "swim-speed", observedInSpyLog = false },
		},
		TutorialSteps = {
			completeTutorial = { id = "completeTutorial", observedInSpyLog = true },
		},
		Currencies = {
			cash = { name = "cash" },
			gems = { name = "gems" },
			revives = { name = "revives" },
		},
		AttributeNames = {
			["tool-link"] = "tool-link",
			key = "key",
			gems = "gems",
			["num-props"] = "num-props",
			prop = "prop",
			["room-link"] = "room-link",
			tool = "tool",
			room = "room",
			price = "price",
			displayName = "displayName",
			["tool-pouring"] = "tool-pouring",
			["tool-id"] = "tool-id",
			["bonus-zone-multiplier"] = "bonus-zone-multiplier",
			chapter = "chapter",
			["class-dressed"] = "class-dressed",
			["gem-collector"] = "gem-collector",
		},
		CollectionServiceTags = {
			["prop-float"] = "prop-float",
		},
		WorkspacePaths = {
			Collider = "Collider",
			WaterContent = "WaterContent",
			VFX = "VFX",
			ArmAimTarget = "ArmAimTarget",
			BarrelPart = "BarrelPart",
			Handle = "Handle",
			BonusZones = "BonusZones",
			ChapterFolder = "ChapterFolder",
			CutsceneFolder = "CutsceneFolder",
			EndCutsceneFolder = "EndCutsceneFolder",
			FillHint = "FillHint",
			CurrentCamera = "CurrentCamera",
			SpawnedGems = "SpawnedGems",
		},
		Inferred = {
			PriorityOrder = {
				"Finish",
				"ManualClick",
				"Earn",
				"Spend",
				"Unlock",
				"Rebirth",
			},
		},
		Formulas = {
			rebirthCost = function(_rebirthCount)
				return 0
			end,
			nextGoalSummary = function()
				return "Next goal data is unverified in provided files."
			end,
		},
	}

	local RemoteSchema = {
		buyUpgrade = {
			path = { "ReplicatedStorage", "shared/network@GlobalEvents", "buyUpgrade" },
			kind = "RemoteEvent",
			params = {
				{ name = "upgradeId", type = "string", values = "keys of GameData.Upgrades" },
			},
			minInterval = 0.1,
			status = "unverified",
		},
		completeTutorial = {
			path = { "ReplicatedStorage", "shared/network@GlobalEvents", "completeTutorial" },
			kind = "RemoteEvent",
			params = {},
			minInterval = 0.1,
			status = "unverified",
		},
		claimLeaveSpin = {
			path = { "ReplicatedStorage", "shared/network@GlobalFunctions", "claimLeaveSpin" },
			kind = "RemoteFunction",
			params = {
				{ name = "spinIndex", type = "number", values = { 0 } },
			},
			minInterval = 0.1,
			status = "unverified",
		},
	}

	local generation = {}
	local connections = {}
	local toggleObjects = {}
	local activeTween = nil
	local activeMoveToken = 0
	local destinationMarker = nil
	local lastNotifyTimes = {}

	local state = {
		loopDelay = 0.5,
		selectedUpgrade = "fill-speed",
		movementMethod = "Teleport",
		clickDestination = false,
		showDestinationMarker = true,
		usePathfinding = false,
		tweenSpeed = 24,
		arrivalDistance = 4,
		moveTimeout = 10,
		selectedTeleportTarget = "Current Position",
		movementQueue = {},
		movementBusy = false,
		originCFrame = nil,
		characterOverrides = {},
		statisticsDirty = true,
		leaderstatsConn = nil,
		statChildConns = {},
	}

	local leaderstatsParagraph = nil
	local playerAttributesParagraph = nil
	local nextGoalParagraph = nil
	local teleportStatusParagraph = nil

	local function trackConnection(conn)
		if conn then
			table.insert(connections, conn)
		end
		return conn
	end

	local function notifyThrottled(key, title, content, duration)
		local now = os.clock()
		local last = lastNotifyTimes[key]
		if last and (now - last) < 3 then
			return
		end
		lastNotifyTimes[key] = now
		pcall(function()
			Gui:Notify({
				Title = title,
				Content = content,
				Duration = duration or 3,
			})
		end)
	end

	local function notifyUnverified()
		notifyThrottled("unverified_remote", "Unverified", "Unverified: needs more data", 3)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration do
				pcall(fn)
				local delayVal = 0.1
				if type(intervalFn) == "function" then
					local ok, res = pcall(intervalFn)
					if ok and type(res) == "number" then
						delayVal = res
					end
				end
				task.wait(math.max(delayVal, 0.05))
			end
		end)
	end

	local function resolve(root, ...)
		local current = root
		for _, childName in ipairs({ ... }) do
			if not current then
				return nil
			end
			current = current:FindFirstChild(childName)
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false, nil
		end
		local packed = table.pack(...)
		if remote:IsA("RemoteFunction") then
			return pcall(function()
				return remote:InvokeServer(table.unpack(packed, 1, packed.n))
			end)
		end
		if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
			return pcall(function()
				remote:FireServer(table.unpack(packed, 1, packed.n))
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

	local function flagName(suffix)
		return "FSD_" .. tostring(suffix)
	end

	local function normalizeOption(value)
		if type(value) == "table" then
			return next(value)
		end
		return value
	end

	local function resolveRemote(schemaEntry)
		if type(schemaEntry) ~= "table" or type(schemaEntry.path) ~= "table" then
			return nil
		end
		return resolve(game, table.unpack(schemaEntry.path))
	end

	local resolvedRemotes = {
		buyUpgrade = resolveRemote(RemoteSchema.buyUpgrade),
		completeTutorial = resolveRemote(RemoteSchema.completeTutorial),
		claimLeaveSpin = resolveRemote(RemoteSchema.claimLeaveSpin),
	}

	local function runStartupHealthCheck()
		local foundCount = 0
		local missingNames = {}
		for key, entry in pairs(RemoteSchema) do
			local instance = resolveRemote(entry)
			resolvedRemotes[key] = instance
			if instance then
				foundCount += 1
			elseif #missingNames < 3 then
				table.insert(missingNames, key)
			end
		end
		local missingCount = 0
		for key, entry in pairs(RemoteSchema) do
			if not resolveRemote(entry) then
				missingCount += 1
			end
			local _ = key
			local _ = entry
		end
		local summary = "Remotes found: " .. tostring(foundCount) .. ", missing: " .. tostring(missingCount)
		if #missingNames > 0 then
			summary = summary .. " (" .. table.concat(missingNames, ", ") .. ")"
		end
		notifyThrottled("startup_health", "Startup Health", summary, 4)
	end

	local function cancelActiveTween()
		if activeTween then
			pcall(function()
				activeTween:Cancel()
				activeTween:Destroy()
			end)
			activeTween = nil
		end
	end

	local function ensureDestinationMarker()
		if destinationMarker and destinationMarker.Parent then
			return destinationMarker
		end
		local part = Instance.new("Part")
		part.Name = "FrameworkDestinationMarker"
		part.Size = Vector3.new(1.5, 1.5, 1.5)
		part.Shape = Enum.PartType.Ball
		part.Material = Enum.Material.Neon
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Transparency = 1
		part.Parent = Workspace
		destinationMarker = part
		return destinationMarker
	end

	local function hideDestinationMarker()
		if destinationMarker and destinationMarker.Parent then
			destinationMarker.Transparency = 1
		end
	end

	local function showDestinationMarkerAt(position)
		if not state.showDestinationMarker or typeof(position) ~= "Vector3" then
			hideDestinationMarker()
			return
		end
		local marker = ensureDestinationMarker()
		marker.Position = position
		marker.Transparency = 0.25
	end

	local function applyCharacterOverrides()
		local character, humanoid, rootPart = getCharacter()
		if not character or not humanoid or not rootPart then
			return
		end
		local targetWalkSpeed = nil
		local targetJumpPower = nil
		for _, entry in pairs(state.characterOverrides) do
			if type(entry) == "table" then
				if type(entry.walkSpeed) == "number" then
					targetWalkSpeed = entry.walkSpeed
				end
				if type(entry.jumpPower) == "number" then
					targetJumpPower = entry.jumpPower
				end
			end
		end
		if targetWalkSpeed ~= nil then
			humanoid.WalkSpeed = targetWalkSpeed
		end
		if targetJumpPower ~= nil then
			humanoid.UseJumpPower = true
			humanoid.JumpPower = targetJumpPower
		end
	end

	local function registerCharacterOverride(owner, values)
		state.characterOverrides[owner] = values
		applyCharacterOverrides()
	end

	local function clearCharacterOverride(owner)
		state.characterOverrides[owner] = nil
		applyCharacterOverrides()
	end

	local function clearAllCharacterOverrides()
		table.clear(state.characterOverrides)
	end

	local function tweenToPosition(targetPos, myToken)
		local character, humanoid, rootPart = getCharacter()
		if not character or not humanoid or not rootPart then
			return false
		end
		cancelActiveTween()
		local distance = (rootPart.Position - targetPos).Magnitude
		local speed = math.max(state.tweenSpeed, 1)
		local duration = math.max(distance / speed, 0.05)
		local goalCFrame = CFrame.new(targetPos)
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = goalCFrame })
		activeTween = tween
		local completed = false
		local conn = tween.Completed:Connect(function()
			completed = true
		end)
		tween:Play()
		local elapsed = 0
		while not completed and elapsed < duration + 1 do
			if activeMoveToken ~= myToken then
				conn:Disconnect()
				cancelActiveTween()
				return false
			end
			local aliveChar, aliveHum, aliveRoot = getCharacter()
			if not aliveChar or not aliveHum or not aliveRoot then
				conn:Disconnect()
				cancelActiveTween()
				return false
			end
			elapsed += task.wait(0.05)
		end
		conn:Disconnect()
		cancelActiveTween()
		local _, _, finalRoot = getCharacter()
		if not finalRoot then
			return false
		end
		return (finalRoot.Position - targetPos).Magnitude <= math.max(state.arrivalDistance, 6)
	end

	local function walkToPosition(targetPos, myToken)
		local character, humanoid, rootPart = getCharacter()
		if not character or not humanoid or not rootPart then
			return false
		end
		local points = { targetPos }
		if state.usePathfinding then
			local path = PathfindingService:CreatePath()
			local ok = pcall(function()
				path:ComputeAsync(rootPart.Position, targetPos)
			end)
			if ok and path.Status == Enum.PathStatus.Success then
				local waypoints = path:GetWaypoints()
				if #waypoints > 0 then
					points = {}
					for _, wp in ipairs(waypoints) do
						table.insert(points, wp.Position)
					end
				end
			end
		end
		for _, wpPos in ipairs(points) do
			local startClock = os.clock()
			local lastReissue = 0
			local reached = false
			while (os.clock() - startClock) < state.moveTimeout do
				if activeMoveToken ~= myToken then
					return false
				end
				local aliveChar, aliveHum, aliveRoot = getCharacter()
				if not aliveChar or not aliveHum or not aliveRoot then
					return false
				end
				if (aliveRoot.Position - wpPos).Magnitude <= state.arrivalDistance then
					reached = true
					break
				end
				if (os.clock() - lastReissue) >= 1.2 then
					lastReissue = os.clock()
					aliveHum:MoveTo(wpPos)
				end
				task.wait(0.1)
			end
			if not reached then
				return tweenToPosition(targetPos, myToken)
			end
		end
		local _, _, finalRoot = getCharacter()
		if not finalRoot then
			return false
		end
		return (finalRoot.Position - targetPos).Magnitude <= math.max(state.arrivalDistance, 6)
	end

	local function moveTo(position, _options)
		if typeof(position) ~= "Vector3" then
			return false
		end
		activeMoveToken += 1
		local myToken = activeMoveToken
		local character, humanoid, rootPart = getCharacter()
		if not character or not humanoid or not rootPart then
			hideDestinationMarker()
			return false
		end
		showDestinationMarkerAt(position)
		local method = state.movementMethod
		local success = false
		if method == "Teleport" then
			rootPart.CFrame = CFrame.new(position)
			success = true
		elseif method == "Tween" then
			success = tweenToPosition(position, myToken)
		elseif method == "Click To Move" then
			success = walkToPosition(position, myToken)
		else
			rootPart.CFrame = CFrame.new(position)
			success = true
		end
		hideDestinationMarker()
		return success
	end

	local function cancelManualMovement()
		activeMoveToken += 1
		cancelActiveTween()
		hideDestinationMarker()
		for i = #state.movementQueue, 1, -1 do
			if state.movementQueue[i].owner == "ManualClick" then
				table.remove(state.movementQueue, i)
			end
		end
	end

	local function enqueueMovementJob(job)
		if type(job) ~= "table" or type(job.run) ~= "function" then
			return
		end
		if job.owner == "ManualClick" then
			for i = #state.movementQueue, 1, -1 do
				if state.movementQueue[i].owner == "ManualClick" then
					table.remove(state.movementQueue, i)
				end
			end
			table.insert(state.movementQueue, 1, job)
			return
		end
		for _, existing in ipairs(state.movementQueue) do
			if existing.owner == job.owner and tostring(existing.target) == tostring(job.target) then
				return
			end
		end
		table.insert(state.movementQueue, job)
	end

	local function removeOwnerJobs(owner)
		for i = #state.movementQueue, 1, -1 do
			if state.movementQueue[i].owner == owner then
				table.remove(state.movementQueue, i)
			end
		end
	end

	local function stepMovementScheduler()
		if state.movementBusy then
			return
		end
		if #state.movementQueue == 0 then
			if state.originCFrame then
				local _, _, rootPart = getCharacter()
				if rootPart and state.movementMethod == "Teleport" then
					rootPart.CFrame = state.originCFrame
				end
				state.originCFrame = nil
			end
			return
		end
		local _, _, startRoot = getCharacter()
		if not startRoot then
			return
		end
		if not state.originCFrame then
			state.originCFrame = startRoot.CFrame
		end
		local bestIndex = 1
		for i = 2, #state.movementQueue do
			local candidate = state.movementQueue[i]
			local currentBest = state.movementQueue[bestIndex]
			if (candidate.priority or 1) > (currentBest.priority or 1) then
				bestIndex = i
			end
		end
		local job = table.remove(state.movementQueue, bestIndex)
		state.movementBusy = true
		local jobTimeout = job.timeout or 15
		local done = false
		task.spawn(function()
			pcall(job.run, job.target)
			done = true
		end)
		local started = os.clock()
		while not done and (os.clock() - started) < jobTimeout do
			local char = getCharacter()
			if not char then
				activeMoveToken += 1
				cancelActiveTween()
				hideDestinationMarker()
				break
			end
			task.wait(0.1)
		end
		state.movementBusy = false
	end

	local function formatStatValue(val)
		local valType = typeof(val)
		if valType == "table" or valType == "Instance" then
			return valType
		end
		if type(val) == "number" then
			local intPart, fracPart = math.modf(val)
			local formatted = tostring(math.abs(intPart)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
			if intPart < 0 then
				formatted = "-" .. formatted
			end
			if math.abs(fracPart) > 0 then
				return formatted .. tostring(fracPart):sub(2)
			end
			return formatted
		end
		return tostring(val)
	end

	local function rebuildStatListeners(leaderstatsFolder)
		for _, conn in ipairs(state.statChildConns) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(state.statChildConns)
		if not leaderstatsFolder then
			state.statisticsDirty = true
			return
		end
		table.insert(state.statChildConns, leaderstatsFolder.ChildAdded:Connect(function(child)
			state.statisticsDirty = true
			table.insert(state.statChildConns, child.Changed:Connect(function()
				state.statisticsDirty = true
			end))
		end))
		table.insert(state.statChildConns, leaderstatsFolder.ChildRemoved:Connect(function()
			state.statisticsDirty = true
		end))
		for _, child in ipairs(leaderstatsFolder:GetChildren()) do
			table.insert(state.statChildConns, child.Changed:Connect(function()
				state.statisticsDirty = true
			end))
		end
		state.statisticsDirty = true
	end

	local function refreshStatisticsParagraphs()
		if not state.statisticsDirty then
			return
		end
		state.statisticsDirty = false

		local leaderstatsFolder = localPlayer:FindFirstChild("leaderstats")
		if leaderstatsFolder then
			local entries = {}
			for _, child in ipairs(leaderstatsFolder:GetChildren()) do
				local valueText = "nil"
				if child:IsA("ValueBase") then
					valueText = formatStatValue(child.Value)
				else
					valueText = typeof(child)
				end
				table.insert(entries, {
					key = child.Name,
					line = child.Name .. ": " .. valueText,
				})
			end
			table.sort(entries, function(a, b)
				return string.lower(a.key) < string.lower(b.key)
			end)
			if leaderstatsParagraph then
				if #entries > 0 then
					local lines = {}
					for _, item in ipairs(entries) do
						table.insert(lines, item.line)
					end
					leaderstatsParagraph:SetContent(table.concat(lines, "\n"))
				else
					leaderstatsParagraph:SetContent("No data")
				end
			end
		elseif leaderstatsParagraph then
			leaderstatsParagraph:SetContent("No data")
		end

		local attrs = localPlayer:GetAttributes()
		local attrEntries = {}
		if type(attrs) == "table" then
			for attrName, attrVal in pairs(attrs) do
				local canonicalName = GameData.AttributeNames[attrName] or tostring(attrName)
				table.insert(attrEntries, {
					key = canonicalName,
					line = canonicalName .. ": " .. formatStatValue(attrVal),
				})
			end
		end
		table.sort(attrEntries, function(a, b)
			return string.lower(a.key) < string.lower(b.key)
		end)
		if playerAttributesParagraph then
			if #attrEntries > 0 then
				local lines = {}
				for _, item in ipairs(attrEntries) do
					table.insert(lines, item.line)
				end
				playerAttributesParagraph:SetContent(table.concat(lines, "\n"))
			else
				playerAttributesParagraph:SetContent("No data")
			end
		end
	end

	task.spawn(function()
		local folder = localPlayer:WaitForChild("leaderstats", 10)
		state.leaderstatsConn = folder
		rebuildStatListeners(folder)
	end)

	trackConnection(localPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" and child ~= state.leaderstatsConn then
			state.leaderstatsConn = child
			rebuildStatListeners(child)
		end
	end))

	trackConnection(localPlayer.AttributeChanged:Connect(function()
		state.statisticsDirty = true
	end))

	trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not state.clickDestination then
			return
		end
		local inputType = input.UserInputType
		if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			notifyThrottled("invalid_dest", "Movement", "No valid destination", 3)
			return
		end
		local ray
		if inputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local mousePos = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
		end
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local excludeList = {}
		if localPlayer.Character then
			table.insert(excludeList, localPlayer.Character)
		end
		if destinationMarker then
			table.insert(excludeList, destinationMarker)
		end
		rayParams.FilterDescendantsInstances = excludeList

		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, rayParams)
		if not result or not result.Position then
			notifyThrottled("invalid_dest", "Movement", "No valid destination", 3)
			return
		end
		local hitPos = result.Position
		if hitPos.Y < -200 then
			notifyThrottled("invalid_dest", "Movement", "No valid destination", 3)
			return
		end
		local _, humanoid, rootPart = getCharacter()
		local lift = 2
		if humanoid and rootPart then
			lift = math.max(humanoid.HipHeight, 0) + (rootPart.Size.Y * 0.5)
		end
		local finalPos = Vector3.new(hitPos.X, hitPos.Y + lift, hitPos.Z)
		enqueueMovementJob({
			owner = "ManualClick",
			priority = 100,
			target = finalPos,
			timeout = state.moveTimeout,
			run = function(dest)
				moveTo(dest)
			end,
		})
	end))

	runStartupHealthCheck()

	local upgradeList = {}
	for upgradeId in pairs(GameData.Upgrades) do
		table.insert(upgradeList, upgradeId)
	end
	table.sort(upgradeList)
	if #upgradeList == 0 then
		upgradeList = { "fill-speed" }
	end
	state.selectedUpgrade = upgradeList[1]

	local statsTab = Window:CreateTab("Statistics", 0)
	local autoFarmTab = Window:CreateTab("Auto Farm", 0)
	local trainingTab = Window:CreateTab("Training", 0)
	local progressTab = Window:CreateTab("Rebirth and Progress", 0)
	local shopTab = Window:CreateTab("Shop and Eggs", 0)
	local teleportTab = Window:CreateTab("Teleport", 0)
	local utilsTab = Window:CreateTab("Utils", 0)
	local experimentalTab = Window:CreateTab("Experimental", 0)

	statsTab:CreateSection({ Name = "Player Data", Description = "Read-only leaderstats and player attributes" })
	local _, _, _, lsCtrl = statsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
	local _, _, _, attrCtrl = statsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
	leaderstatsParagraph = lsCtrl
	playerAttributesParagraph = attrCtrl

	autoFarmTab:CreateSection({ Name = "Master Progress", Description = "Coordinates verified progression steps" })
	toggleObjects.AutoProgress = autoFarmTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Runs unverified remote checks safely on a throttled loop without firing unverified remotes",
		Flag = flagName("AutoProgress"),
		CurrentValue = false,
		Callback = function(enabled)
			setLoop("AutoProgress", enabled, function()
				return math.max(state.loopDelay, RemoteSchema.buyUpgrade.minInterval)
			end, function()
				notifyUnverified()
			end)
		end,
	})

	autoFarmTab:CreateSlider({
		Name = "Loop Delay",
		Description = "Base seconds between automation ticks",
		Range = { 0.1, 5 },
		Increment = 0.1,
		CurrentValue = 0.5,
		Suffix = " s",
		Flag = flagName("LoopDelay"),
		Callback = function(value)
			state.loopDelay = value
		end,
	})

	trainingTab:CreateSection({ Name = "Upgrades", Description = "Upgrade selection and unverified purchase controls" })
	trainingTab:CreateDropdown({
		Name = "Upgrade Target",
		Description = "Selects an upgrade identifier from GameData.Upgrades",
		Options = upgradeList,
		CurrentOption = upgradeList[1],
		MultipleOptions = false,
		Flag = flagName("UpgradeTarget"),
		Callback = function(selection)
			state.selectedUpgrade = normalizeOption(selection)
		end,
	})

	toggleObjects.AutoBuyUpgrade = trainingTab:CreateToggle({
		Name = "Auto Buy Upgrade",
		Description = "Experimental: remote schema is unverified in provided files so no remote is fired",
		Flag = flagName("AutoBuyUpgrade"),
		CurrentValue = false,
		Callback = function(enabled)
			setLoop("AutoBuyUpgrade", enabled, function()
				return math.max(state.loopDelay, RemoteSchema.buyUpgrade.minInterval)
			end, function()
				notifyUnverified()
			end)
		end,
	})

	progressTab:CreateSection({ Name = "Goals and Tutorial", Description = "Goal status and tutorial remote control" })
	local _, _, _, goalCtrl = progressTab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
	nextGoalParagraph = goalCtrl
	if nextGoalParagraph then
		nextGoalParagraph:SetContent(GameData.Formulas.nextGoalSummary())
	end

	progressTab:CreateButton({
		Name = "Complete Tutorial",
		Description = "Remote completeTutorial is unverified in provided files and will notify only",
		Interact = "Complete",
		Callback = function()
			notifyUnverified()
		end,
	})

	shopTab:CreateSection({ Name = "Spin Rewards", Description = "Spin reward claim controls" })
	shopTab:CreateButton({
		Name = "Claim Leave Spin",
		Description = "Remote claimLeaveSpin is unverified in provided files and will notify only",
		Interact = "Claim",
		Callback = function()
			notifyUnverified()
		end,
	})

	teleportTab:CreateSection({ Name = "Movement Options", Description = "Character movement method, click destination, and limits" })
	local _, _, _, teleStatusCtrl = teleportTab:CreateParagraph({ Title = "Movement Status", Content = "No data" })
	teleportStatusParagraph = teleStatusCtrl
	if teleportStatusParagraph then
		teleportStatusParagraph:SetContent("Method: " .. state.movementMethod)
	end

	teleportTab:CreateDropdown({
		Name = "Movement Method",
		Description = "Selects how character movement is executed",
		Options = { "Teleport", "Tween", "Click To Move" },
		CurrentOption = "Teleport",
		MultipleOptions = false,
		Flag = flagName("MovementMethod"),
		Callback = function(selection)
			state.movementMethod = normalizeOption(selection)
			if teleportStatusParagraph then
				teleportStatusParagraph:SetContent("Method: " .. tostring(state.movementMethod))
			end
		end,
	})

	toggleObjects.ClickDestination = teleportTab:CreateToggle({
		Name = "Click Destination",
		Description = "Moves to clicked or tapped world position when enabled",
		Flag = flagName("ClickDestination"),
		CurrentValue = false,
		Callback = function(enabled)
			state.clickDestination = enabled and true or false
			if not state.clickDestination then
				cancelManualMovement()
			end
		end,
	})

	toggleObjects.ShowDestinationMarker = teleportTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Shows a marker part at the active movement destination",
		Flag = flagName("ShowDestinationMarker"),
		CurrentValue = true,
		Callback = function(enabled)
			state.showDestinationMarker = enabled and true or false
			if not state.showDestinationMarker then
				hideDestinationMarker()
			end
		end,
	})

	toggleObjects.UsePathfinding = teleportTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Uses PathfindingService waypoints for Click To Move",
		Flag = flagName("UsePathfinding"),
		CurrentValue = false,
		Callback = function(enabled)
			state.usePathfinding = enabled and true or false
		end,
	})

	teleportTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Movement speed in studs per second for Tween mode",
		Range = { 8, 120 },
		Increment = 1,
		CurrentValue = 24,
		Suffix = " studs/s",
		Flag = flagName("TweenSpeed"),
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})

	teleportTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance threshold in studs for reaching a destination",
		Range = { 1, 20 },
		Increment = 0.5,
		CurrentValue = 4,
		Suffix = " studs",
		Flag = flagName("ArrivalDistance"),
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})

	teleportTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Maximum seconds allowed per walking move attempt",
		Range = { 2, 60 },
		Increment = 1,
		CurrentValue = 10,
		Suffix = " s",
		Flag = flagName("MoveTimeout"),
		Callback = function(value)
			state.moveTimeout = value
		end,
	})

	teleportTab:CreateButton({
		Name = "Move To Selected",
		Description = "Moves the character to the current root position using the selected method",
		Interact = "Move",
		Callback = function()
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return
			end
			local targetPos = rootPart.Position
			enqueueMovementJob({
				owner = "MoveToSelected",
				priority = 50,
				target = targetPos,
				timeout = state.moveTimeout,
				run = function(dest)
					moveTo(dest)
				end,
			})
		end,
	})

	teleportTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels manual click movement and clears pending manual click jobs",
		Interact = "Cancel",
		Callback = function()
			cancelManualMovement()
		end,
	})

	utilsTab:CreateSection({ Name = "Global Control", Description = "Stops all running automations and cleans state" })
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns off all automation toggles, bumps loop generations, and clears queued jobs",
		Interact = "Stop All",
		Callback = function()
			for key in pairs(generation) do
				generation[key] = (generation[key] or 0) + 1
			end
			for _, toggleObj in pairs(toggleObjects) do
				if toggleObj and type(toggleObj.Set) == "function" then
					pcall(function()
						toggleObj:Set(false)
					end)
				end
			end
			table.clear(state.movementQueue)
			state.movementBusy = false
			state.originCFrame = nil
			clearAllCharacterOverrides()
			cancelActiveTween()
			hideDestinationMarker()
		end,
	})

	experimentalTab:CreateSection({ Name = "Unverified Remotes", Description = "Controls for remotes lacking verified schemas in provided files" })
	experimentalTab:CreateButton({
		Name = "Test Unverified Remote",
		Description = "High risk: remote schemas are unverified in provided files; notifies only and never fires",
		Interact = "Check",
		Callback = function()
			notifyUnverified()
		end,
	})

	setLoop("StatisticsRefresh", true, function()
		return 0.6
	end, refreshStatisticsParagraphs)

	setLoop("MovementScheduler", true, function()
		return 0.1
	end, stepMovementScheduler)

	return {
		Tabs = {
			statsTab,
			autoFarmTab,
			trainingTab,
			progressTab,
			shopTab,
			teleportTab,
			utilsTab,
			experimentalTab,
		},
		Unload = function()
			for key in pairs(generation) do
				generation[key] = (generation[key] or 0) + 1
			end
			activeMoveToken += 1
			cancelActiveTween()
			table.clear(state.movementQueue)
			state.movementBusy = false
			state.originCFrame = nil
			clearAllCharacterOverrides()
			for _, conn in ipairs(state.statChildConns) do
				pcall(function()
					conn:Disconnect()
				end)
			end
			table.clear(state.statChildConns)
			for _, conn in ipairs(connections) do
				pcall(function()
					conn:Disconnect()
				end)
			end
			table.clear(connections)
			if destinationMarker and destinationMarker.Parent then
				pcall(function()
					destinationMarker:Destroy()
				end)
			end
			destinationMarker = nil
		end,
	}
end

return Framework
