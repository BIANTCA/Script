local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local UserInputService = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local Workspace = game:GetService("Workspace")

	local localPlayer = Players.LocalPlayer
	local connections = {}
	local generations = {}
	local activeTweens = {}
	local destinationMarker = nil
	local lastInvalidDestNotify = 0
	local healthDirty = false
	local statsDirty = true
	local leaderstatsConnGroup = {}
	local currentLeaderstats = nil
	local currentHealthConn = nil
	local notifiedMissing = {}

	local state = {
		autoProgress = false,
		autoClaim = false,
		autoRide = false,
		autoShopUpgrade = false,
		moveMethod = "Teleport",
		clickDestination = false,
		showMarker = true,
		usePathfinding = true,
		tweenSpeed = 60,
		arrivalDistance = 4,
		moveTimeout = 10,
		selectedTarget = "None",
		schedulerBusy = false,
		schedulerOrigin = nil,
		activeJob = nil,
		jobQueue = {},
		roundRobinCursor = 0,
		charOverrides = {
			WalkSpeed = nil,
			JumpPower = nil,
			Gravity = nil,
			Anchored = nil
		},
		baseCharProps = nil,
		toggles = {}
	}

	local GameData = {
		AnimationClipRows = {
			biped = { "Sleep", "SleepIn", "Wake" },
			saucer = { "Sleep", "SleepIn", "Wake" },
			dragon = { "Sleep", "SleepIn", "Wake" },
			yeti = { "Sleep", "SleepIn", "Wake" },
			wraith = { "Sleep", "SleepIn", "Wake" },
			partialEntry = { "Sleep" }
		},
		HudArtTypes = {
			"Speed",
			"Cash"
		},
		Formulas = {
			effectiveInterval = function(sliderDelay, minInterval)
				local s = tonumber(sliderDelay) or 0.5
				local m = tonumber(minInterval) or 0.1
				return math.max(s, m)
			end
		},
		Inferred = {
			observedWindows = {
				"TrailsGui",
				"PassGui",
				"IndexGui",
				"ShopGui",
				"SupernovaGui",
				"DailyGui",
				"CalendarGui",
				"PlaytimeGui",
				"LimitedGuiBlackHolePen",
				"SnowShopGui",
				"StarterPackGui",
				"StatsGui",
				"InventoryGui",
				"SettingsGui"
			},
			observedSettings = {
				"PassSeen",
				"ShopSeen",
				"Music",
				"Sound",
				"OtherHoles",
				"MyHole"
			}
		}
	}

	local RemoteSchema = {
		HotbarArrange = {
			path = { "HotbarArrange" },
			kind = "RemoteEvent",
			params = {
				{ name = "slots", type = "table", values = {} },
				{ name = "extra", type = "table", values = {} }
			},
			minInterval = 0.1,
			status = "unverified"
		},
		ShopUpgrade = {
			path = { "TreadmillRemotes", "ShopUpgrade" },
			kind = "RemoteEvent",
			params = {},
			minInterval = 0.1,
			status = "unverified"
		},
		Ride = {
			path = { "BlackHole", "Remotes", "Ride" },
			kind = "RemoteEvent",
			params = {
				{ name = "enabled", type = "boolean", values = { true, false } }
			},
			minInterval = 0.1,
			status = "unverified"
		},
		AnalyticsEvent = {
			path = { "AnalyticsEvent" },
			kind = "RemoteEvent",
			params = {
				{ name = "eventType", type = "string", values = { "Window" } },
				{ name = "windowName", type = "string", values = GameData.Inferred.observedWindows }
			},
			minInterval = 0.1,
			status = "unverified"
		},
		SetSetting = {
			path = { "UIRemotes", "SetSetting" },
			kind = "RemoteEvent",
			params = {
				{ name = "key", type = "string", values = GameData.Inferred.observedSettings },
				{ name = "value", type = "boolean", values = { true, false } }
			},
			minInterval = 0.1,
			status = "unverified"
		},
		Pass = {
			path = { "BlackHole", "Remotes", "Pass" },
			kind = "RemoteFunction",
			params = {
				{ name = "action", type = "string", values = { "Claim" } },
				{ name = "track", type = "string", values = { "Free" } },
				{ name = "tier", type = "number", values = { 1, 2 } }
			},
			minInterval = 0.1,
			status = "unverified"
		},
		Daily = {
			path = { "BlackHole", "Remotes", "Daily" },
			kind = "RemoteFunction",
			params = {
				{ name = "action", type = "string", values = { "Claim" } }
			},
			minInterval = 0.1,
			status = "unverified"
		},
		Playtime = {
			path = { "BlackHole", "Remotes", "Playtime" },
			kind = "RemoteFunction",
			params = {
				{ name = "action", type = "string", values = { "ClaimAll" } }
			},
			minInterval = 0.1,
			status = "unverified"
		}
	}

	local resolvedRemotes = {}

	local function trackConn(conn)
		if conn then
			table.insert(connections, conn)
		end
		return conn
	end

	local function resolve(root, ...)
		local current = root
		local segments = { ... }
		for i = 1, #segments do
			if not current then
				return nil
			end
			local seg = segments[i]
			current = current:FindFirstChild(seg)
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false, nil
		end
		local args = { ... }
		local ok, res = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args))
			elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(args))
				return true
			end
			return false
		end)
		if not ok then
			return false, nil
		end
		return true, res
	end

	local function getCharacter()
		if not localPlayer then
			return nil, nil, nil
		end
		local char = localPlayer.Character
		if not char or not char.Parent then
			return nil, nil, nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local rootPart = char:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart or not humanoid.Parent or not rootPart.Parent then
			return nil, nil, nil
		end
		if humanoid.Health <= 0 then
			return nil, nil, nil
		end
		return char, humanoid, rootPart
	end

	local function notifyOnce(key, title, content, duration)
		if notifiedMissing[key] then
			return
		end
		notifiedMissing[key] = true
		pcall(function()
			Gui:Notify({
				Title = title,
				Content = content,
				Duration = duration or 4
			})
		end)
	end

	local function notifyUnverified()
		pcall(function()
			Gui:Notify({
				Title = "Notice",
				Content = "Unverified: needs more data",
				Duration = 4
			})
		end)
	end

	local function resolveAllRemotes()
		local foundCount = 0
		local missingNames = {}
		for key, schema in pairs(RemoteSchema) do
			local inst = resolve(ReplicatedStorage, table.unpack(schema.path))
			if inst then
				resolvedRemotes[key] = inst
				foundCount = foundCount + 1
			else
				resolvedRemotes[key] = nil
				table.insert(missingNames, table.concat(schema.path, "."))
			end
		end
		local shownMissing = {}
		for i = 1, math.min(3, #missingNames) do
			table.insert(shownMissing, missingNames[i])
		end
		local missingText = #missingNames > 0 and (" Missing (" .. tostring(#missingNames) .. "): " .. table.concat(shownMissing, ", ")) or " Missing: 0."
		pcall(function()
			Gui:Notify({
				Title = "Remote Health",
				Content = "Found: " .. tostring(foundCount) .. "." .. missingText,
				Duration = 5
			})
		end)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		local nextGen = (generations[name] or 0) + 1
		generations[name] = nextGen
		if not isActive() then
			return
		end
		task.spawn(function()
			while generations[name] == nextGen and isActive() do
				local ok, err = pcall(fn)
				if not ok then
					warn(tostring(err))
				end
				if generations[name] ~= nextGen or not isActive() then
					break
				end
				local delayVal = 0.5
				if type(intervalFn) == "function" then
					local iOk, iRes = pcall(intervalFn)
					if iOk and type(iRes) == "number" then
						delayVal = iRes
					end
				elseif type(intervalFn) == "number" then
					delayVal = intervalFn
				end
				local jitter = math.random() * 0.05
				task.wait(math.max(0.05, delayVal + jitter))
			end
		end)
	end

	local function clearActiveTween()
		for i = #activeTweens, 1, -1 do
			local tw = activeTweens[i]
			pcall(function()
				tw:Cancel()
				tw:Destroy()
			end)
			table.remove(activeTweens, i)
		end
	end

	local function hideDestinationMarker()
		if destinationMarker and destinationMarker.Parent then
			pcall(function()
				destinationMarker.Transparency = 1
				destinationMarker.Parent = nil
			end)
		end
	end

	local function showDestinationMarkerAt(pos)
		if not state.showMarker then
			hideDestinationMarker()
			return
		end
		if not destinationMarker then
			local part = Instance.new("Part")
			part.Name = "BulbClickMarker"
			part.Size = Vector3.new(1.2, 1.2, 1.2)
			part.Shape = Enum.PartType.Ball
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(0, 220, 255)
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			destinationMarker = part
		end
		destinationMarker.Position = pos
		destinationMarker.Transparency = 0.2
		destinationMarker.Parent = Workspace
	end

	local function stepMoveDirect(targetPos, method, timeoutSec, speedStuds, pathEnabled, isCancelled)
		local char, humanoid, rootPart = getCharacter()
		if not char or not humanoid or not rootPart then
			return false
		end
		if method == "Teleport" then
			local c, h, r = getCharacter()
			if not c or not h or not r or isCancelled() then
				return false
			end
			r.CFrame = CFrame.new(targetPos)
			return true
		elseif method == "Tween" then
			clearActiveTween()
			local dist = (rootPart.Position - targetPos).Magnitude
			local dur = math.max(0.05, dist / math.max(1, speedStuds))
			local tween = TweenService:Create(rootPart, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
				CFrame = CFrame.new(targetPos)
			})
			table.insert(activeTweens, tween)
			local completed = false
			local reached = false
			local died = false
			local connDied = humanoid.Died:Connect(function()
				died = true
				completed = true
			end)
			local connDone = tween.Completed:Connect(function(playbackState)
				if playbackState == Enum.PlaybackState.Completed then
					reached = true
				end
				completed = true
			end)
			tween:Play()
			local startClock = os.clock()
			while not completed do
				if isCancelled() or died or (os.clock() - startClock) > math.max(timeoutSec, dur + 2) then
					pcall(function()
						tween:Cancel()
					end)
					break
				end
				task.wait(0.05)
			end
			connDied:Disconnect()
			connDone:Disconnect()
			clearActiveTween()
			return reached and not died and not isCancelled()
		else
			local startClock = os.clock()
			local lastMoveIssue = 0
			local waypoints = nil
			local waypointIdx = 1
			if pathEnabled then
				local path = PathfindingService:CreatePath({
					AgentRadius = 2,
					AgentHeight = 5,
					AgentCanJump = true
				})
				local pOk = pcall(function()
					path:ComputeAsync(rootPart.Position, targetPos)
				end)
				if pOk and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
					waypointIdx = 1
				end
			end
			while (os.clock() - startClock) < timeoutSec do
				if isCancelled() then
					local c, h = getCharacter()
					if c and h then
						pcall(function()
							h:MoveTo(h.RootPart and h.RootPart.Position or targetPos)
						end)
					end
					return false
				end
				local c, h, r = getCharacter()
				if not c or not h or not r then
					return false
				end
				if (r.Position - targetPos).Magnitude <= math.max(2, state.arrivalDistance) then
					return true
				end
				local goalPoint = targetPos
				if waypoints and #waypoints > 0 then
					while waypointIdx <= #waypoints and (r.Position - waypoints[waypointIdx].Position).Magnitude <= math.max(3, state.arrivalDistance) do
						waypointIdx = waypointIdx + 1
					end
					if waypointIdx <= #waypoints then
						goalPoint = waypoints[waypointIdx].Position
					end
				end
				if (os.clock() - lastMoveIssue) >= 1.2 then
					lastMoveIssue = os.clock()
					pcall(function()
						h:MoveTo(goalPoint)
					end)
				end
				task.wait(0.1)
			end
			local c, h = getCharacter()
			if c and h and h.Parent and h.RootPart then
				pcall(function()
					h:MoveTo(h.RootPart.Position)
				end)
			end
			if isCancelled() then
				return false
			end
			return stepMoveDirect(targetPos, "Tween", math.max(3, timeoutSec), speedStuds, false, isCancelled)
		end
	end

	local function moveTo(position, options)
		if typeof(position) ~= "Vector3" then
			return false
		end
		local opts = options or {}
		local method = opts.method or state.moveMethod
		local timeoutSec = opts.timeout or state.moveTimeout
		local speedStuds = opts.speed or state.tweenSpeed
		local pathEnabled = opts.usePathfinding
		if pathEnabled == nil then
			pathEnabled = state.usePathfinding
		end
		local isCancelled = opts.isCancelled or function()
			return false
		end
		local ok = stepMoveDirect(position, method, timeoutSec, speedStuds, pathEnabled, isCancelled)
		if ok then
			hideDestinationMarker()
		end
		return ok
	end

	local priorityRanks = {
		Emergency = 100,
		ManualClick = 90,
		Unlock = 50,
		Rebirth = 40,
		Spend = 30,
		Earn = 20,
		Default = 10
	}

	local function removeJobsByOwner(owner)
		for i = #state.jobQueue, 1, -1 do
			if state.jobQueue[i].owner == owner then
				table.remove(state.jobQueue, i)
			end
		end
		if state.activeJob and state.activeJob.owner == owner then
			state.activeJob.cancelled = true
		end
	end

	local function clearAllJobsAndOverrides()
		table.clear(state.jobQueue)
		if state.activeJob then
			state.activeJob.cancelled = true
		end
		for k in pairs(state.charOverrides) do
			state.charOverrides[k] = nil
		end
	end

	local function submitJob(jobSpec)
		if type(jobSpec) ~= "table" or type(jobSpec.run) ~= "function" then
			return
		end
		local owner = jobSpec.owner or "Default"
		local targetKey = tostring(jobSpec.targetKey or "default")
		local prioName = jobSpec.priority or "Default"
		local prioVal = priorityRanks[prioName] or priorityRanks.Default
		if owner == "ManualClick" then
			for i = #state.jobQueue, 1, -1 do
				if state.jobQueue[i].owner == "ManualClick" then
					table.remove(state.jobQueue, i)
				end
			end
			if state.activeJob and state.activeJob.owner ~= "Emergency" and state.activeJob.owner ~= "ManualClick" then
				state.activeJob.cancelled = true
				state.activeJob.requeueOnCancel = true
			end
		elseif prioVal >= priorityRanks.Emergency then
			if state.activeJob and state.activeJob.owner ~= "Emergency" then
				state.activeJob.cancelled = true
				state.activeJob.requeueOnCancel = true
			end
		end
		for i = 1, #state.jobQueue do
			local existing = state.jobQueue[i]
			if existing.owner == owner and existing.targetKey == targetKey then
				return
			end
		end
		table.insert(state.jobQueue, {
			owner = owner,
			targetKey = targetKey,
			priorityName = prioName,
			priorityValue = prioVal,
			timeout = jobSpec.timeout or 20,
			run = jobSpec.run,
			cancelled = false,
			requeueOnCancel = false
		})
	end

	local function pickNextJob()
		if #state.jobQueue == 0 then
			return nil
		end
		local bestPrio = -math.huge
		for i = 1, #state.jobQueue do
			if state.jobQueue[i].priorityValue > bestPrio then
				bestPrio = state.jobQueue[i].priorityValue
			end
		end
		local candidates = {}
		for i = 1, #state.jobQueue do
			if state.jobQueue[i].priorityValue == bestPrio then
				table.insert(candidates, { index = i, job = state.jobQueue[i] })
			end
		end
		state.roundRobinCursor = (state.roundRobinCursor % #candidates) + 1
		local chosen = candidates[state.roundRobinCursor]
		table.remove(state.jobQueue, chosen.index)
		return chosen.job
	end

	local function captureOriginIfNeeded()
		if not state.schedulerBusy then
			local _, _, rootPart = getCharacter()
			if rootPart then
				state.schedulerOrigin = rootPart.CFrame
			end
			state.schedulerBusy = true
		end
	end

	local function restoreOriginIfNeeded()
		if state.schedulerBusy then
			if state.schedulerOrigin then
				local _, _, rootPart = getCharacter()
				if rootPart then
					pcall(function()
						rootPart.CFrame = state.schedulerOrigin
					end)
				end
			end
			state.schedulerOrigin = nil
			state.schedulerBusy = false
		end
	end

	local function startMovementScheduler()
		setLoop("MovementScheduler", function()
			return true
		end, 0.15, function()
			local job = pickNextJob()
			if not job then
				restoreOriginIfNeeded()
				return
			end
			captureOriginIfNeeded()
			state.activeJob = job
			local finished = false
			local timedOut = false
			local startClock = os.clock()
			local jobTimeout = job.timeout or 20
			task.spawn(function()
				pcall(function()
					job.run(function()
						return job.cancelled or timedOut
					end)
				end)
				finished = true
			end)
			while not finished do
				if (os.clock() - startClock) >= jobTimeout then
					timedOut = true
					job.cancelled = true
					break
				end
				if job.cancelled then
					break
				end
				task.wait(0.05)
			end
			if job.cancelled and job.requeueOnCancel and not timedOut then
				table.insert(state.jobQueue, 1, {
					owner = job.owner,
					targetKey = job.targetKey,
					priorityName = job.priorityName,
					priorityValue = job.priorityValue,
					timeout = job.timeout,
					run = job.run,
					cancelled = false,
					requeueOnCancel = false
				})
			end
			state.activeJob = nil
			if #state.jobQueue == 0 then
				restoreOriginIfNeeded()
			end
		end)
	end

	local function startCharacterController()
		setLoop("CharacterController", function()
			return true
		end, 0.25, function()
			local char, humanoid, rootPart = getCharacter()
			if not char or not humanoid or not rootPart then
				state.baseCharProps = nil
				return
			end
			if not state.baseCharProps then
				state.baseCharProps = {
					WalkSpeed = humanoid.WalkSpeed,
					JumpPower = humanoid.JumpPower,
					Gravity = Workspace.Gravity
				}
			end
			local desiredWalk = state.charOverrides.WalkSpeed
			if desiredWalk ~= nil and humanoid.WalkSpeed ~= desiredWalk then
				pcall(function()
					humanoid.WalkSpeed = desiredWalk
				end)
			elseif desiredWalk == nil and state.baseCharProps and humanoid.WalkSpeed ~= state.baseCharProps.WalkSpeed then
				pcall(function()
					humanoid.WalkSpeed = state.baseCharProps.WalkSpeed
				end)
			end
			local desiredJump = state.charOverrides.JumpPower
			if desiredJump ~= nil and humanoid.JumpPower ~= desiredJump then
				pcall(function()
					humanoid.JumpPower = desiredJump
				end)
			elseif desiredJump == nil and state.baseCharProps and humanoid.JumpPower ~= state.baseCharProps.JumpPower then
				pcall(function()
					humanoid.JumpPower = state.baseCharProps.JumpPower
				end)
			end
			local desiredGravity = state.charOverrides.Gravity
			if desiredGravity ~= nil and Workspace.Gravity ~= desiredGravity then
				pcall(function()
					Workspace.Gravity = desiredGravity
				end)
			elseif desiredGravity == nil and state.baseCharProps and Workspace.Gravity ~= state.baseCharProps.Gravity then
				pcall(function()
					Workspace.Gravity = state.baseCharProps.Gravity
				end)
			end
			if state.charOverrides.Anchored ~= nil then
				pcall(function()
					rootPart.Anchored = state.charOverrides.Anchored
				end)
			end
		end)
	end

	local function raycastClickDestination(screenPos, isTouch)
		local camera = Workspace.CurrentCamera
		if not camera then
			return nil
		end
		local unitRay
		if isTouch then
			unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
		else
			unitRay = camera:ViewportPointToRay(screenPos.X, screenPos.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local excludeList = {}
		if localPlayer and localPlayer.Character then
			table.insert(excludeList, localPlayer.Character)
		end
		if destinationMarker then
			table.insert(excludeList, destinationMarker)
		end
		params.FilterDescendantsInstances = excludeList
		local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, params)
		if not result or not result.Instance then
			return nil
		end
		if result.Position.Y < Workspace.FallenPartsDestroyHeight then
			return nil
		end
		local lift = 3
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			lift = math.max(1, humanoid.HipHeight) + (rootPart.Size.Y * 0.5)
		end
		return result.Position + Vector3.new(0, lift, 0)
	end

	trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if not state.clickDestination then
			return
		end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isMouse and not isTouch then
			return
		end
		local pointerPos = isTouch and Vector2.new(input.Position.X, input.Position.Y) or UserInputService:GetMouseLocation()
		local destPos = raycastClickDestination(pointerPos, isTouch)
		if not destPos then
			local now = os.clock()
			if (now - lastInvalidDestNotify) >= 3 then
				lastInvalidDestNotify = now
				pcall(function()
					Gui:Notify({
						Title = "Movement",
						Content = "No valid destination",
						Duration = 3
					})
				end)
			end
			return
		end
		showDestinationMarkerAt(destPos)
		submitJob({
			owner = "ManualClick",
			targetKey = tostring(math.floor(destPos.X)) .. "_" .. tostring(math.floor(destPos.Y)) .. "_" .. tostring(math.floor(destPos.Z)),
			priority = "ManualClick",
			timeout = math.max(10, state.moveTimeout + 4),
			run = function(isCancelled)
				moveTo(destPos, {
					isCancelled = isCancelled
				})
			end
		})
	end))

	local function formatNumber(val)
		if type(val) ~= "number" then
			return tostring(val)
		end
		local sign = val < 0 and "-" or ""
		local absVal = math.abs(val)
		local intPart, fracPart = math.modf(absVal)
		local formatted = tostring(intPart)
		while true do
			local subbed, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
			formatted = subbed
			if count == 0 then
				break
			end
		end
		if math.abs(fracPart) > 1e-6 then
			formatted = formatted .. string.sub(tostring(fracPart), 2)
		end
		return sign .. formatted
	end

	local function formatStatValue(val)
		local t = typeof(val)
		if t == "number" then
			return formatNumber(val)
		elseif t == "table" or t == "Instance" then
			return t
		end
		return tostring(val)
	end

	local function clearLeaderstatsListeners()
		for i = #leaderstatsConnGroup, 1, -1 do
			pcall(function()
				leaderstatsConnGroup[i]:Disconnect()
			end)
			table.remove(leaderstatsConnGroup, i)
		end
	end

	local function bindLeaderstats(folder)
		clearLeaderstatsListeners()
		currentLeaderstats = folder
		if not folder then
			statsDirty = true
			return
		end
		table.insert(leaderstatsConnGroup, folder.ChildAdded:Connect(function(child)
			statsDirty = true
			if child:IsA("ValueBase") then
				table.insert(leaderstatsConnGroup, child.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end))
		table.insert(leaderstatsConnGroup, folder.ChildRemoved:Connect(function()
			statsDirty = true
		end))
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("ValueBase") then
				table.insert(leaderstatsConnGroup, child.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end
		statsDirty = true
	end

	local statsTab = Window:CreateTab("Statistics", 0)
	local leaderstatsSection = statsTab:CreateSection({
		Name = "Leaderstats",
		Description = "Live player leaderstats values"
	})
	local _, _, _, leaderstatsCtrl = statsTab:CreateParagraph({
		Title = "Leaderstats",
		Content = "No data"
	})

	local attrSection = statsTab:CreateSection({
		Name = "Player Attributes",
		Description = "Live player attribute values"
	})
	local _, _, _, attrCtrl = statsTab:CreateParagraph({
		Title = "Player Attributes",
		Content = "No data"
	})

	local function refreshStatisticsParagraphs()
		local lsFolder = localPlayer and localPlayer:FindFirstChild("leaderstats")
		if lsFolder ~= currentLeaderstats then
			bindLeaderstats(lsFolder)
		end
		if lsFolder then
			local items = {}
			for _, child in ipairs(lsFolder:GetChildren()) do
				local rawVal = child:IsA("ValueBase") and child.Value or child.Name
				table.insert(items, {
					name = child.Name,
					text = child.Name .. ": " .. formatStatValue(rawVal)
				})
			end
			table.sort(items, function(a, b)
				return string.lower(a.name) < string.lower(b.name)
			end)
			if #items > 0 then
				local lines = {}
				for i = 1, #items do
					lines[i] = items[i].text
				end
				leaderstatsCtrl:SetContent(table.concat(lines, "\n"))
			else
				leaderstatsCtrl:SetContent("No data")
			end
		else
			leaderstatsCtrl:SetContent("No data")
		end

		if localPlayer then
			local attrs = localPlayer:GetAttributes()
			local attrItems = {}
			for k, v in pairs(attrs) do
				table.insert(attrItems, {
					name = tostring(k),
					text = tostring(k) .. ": " .. formatStatValue(v)
				})
			end
			table.sort(attrItems, function(a, b)
				return string.lower(a.name) < string.lower(b.name)
			end)
			if #attrItems > 0 then
				local lines = {}
				for i = 1, #attrItems do
					lines[i] = attrItems[i].text
				end
				attrCtrl:SetContent(table.concat(lines, "\n"))
			else
				attrCtrl:SetContent("No data")
			end
		else
			attrCtrl:SetContent("No data")
		end
	end

	if localPlayer then
		trackConn(localPlayer.AttributeChanged:Connect(function()
			statsDirty = true
		end))
		trackConn(localPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				bindLeaderstats(child)
			end
		end))
		local initialLs = localPlayer:FindFirstChild("leaderstats")
		if initialLs then
			bindLeaderstats(initialLs)
		else
			task.spawn(function()
				local found = localPlayer:WaitForChild("leaderstats", 5)
				if found and localPlayer then
					bindLeaderstats(found)
				end
			end)
		end
	end

	setLoop("StatisticsRefresh", function()
		return true
	end, 0.65, function()
		if statsDirty then
			statsDirty = false
			refreshStatisticsParagraphs()
		end
	end)

	local progressTab = Window:CreateTab("Rebirth and Progress", 0)
	local nextGoalSection = progressTab:CreateSection({
		Name = "Goal Tracker",
		Description = "Current progression status from verified data"
	})
	local _, _, _, nextGoalCtrl = progressTab:CreateParagraph({
		Title = "Next Goal",
		Content = "No unverified progression data available"
	})

	local masterSection = progressTab:CreateSection({
		Name = "Master Automation",
		Description = "Coordinates verified automation toggles safely"
	})
	local masterToggle = progressTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Toggles verified automation loops without duplicating actions",
		Flag = "BHG_AutoProgress",
		CurrentValue = false,
		Callback = function(v)
			state.autoProgress = v and true or false
			if state.toggles.autoClaim and state.toggles.autoClaim.Set then
				state.toggles.autoClaim.Set(state.autoProgress)
			end
		end
	})
	state.toggles.master = masterToggle

	local claimToggle = progressTab:CreateToggle({
		Name = "Auto Claim Rewards",
		Description = "Notify-only until BlackHole claim remotes and parameters are verified in code",
		Flag = "BHG_AutoClaim",
		CurrentValue = false,
		Callback = function(v)
			state.autoClaim = v and true or false
			if state.autoClaim then
				notifyUnverified()
			end
		end
	})
	state.toggles.autoClaim = claimToggle

	local teleportTab = Window:CreateTab("Teleport", 0)
	local moveSection = teleportTab:CreateSection({
		Name = "Movement Options",
		Description = "Configure movement method, click destination, and limits"
	})
	teleportTab:CreateDropdown({
		Name = "Movement Method",
		Description = "Select how movement jobs move the character",
		Options = { "Teleport", "Tween", "Click To Move" },
		CurrentOption = "Teleport",
		MultipleOptions = false,
		Flag = "BHG_MoveMethod",
		Callback = function(opt)
			if type(opt) == "string" then
				state.moveMethod = opt
			elseif type(opt) == "table" and opt[1] then
				state.moveMethod = tostring(opt[1])
			end
		end
	})

	teleportTab:CreateToggle({
		Name = "Click Destination",
		Description = "When ON, clicking or tapping the world queues a movement job to that spot",
		Flag = "BHG_ClickDestination",
		CurrentValue = false,
		Callback = function(v)
			state.clickDestination = v and true or false
			if not state.clickDestination then
				removeJobsByOwner("ManualClick")
				hideDestinationMarker()
			end
		end
	})

	teleportTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Display a small visual marker at the clicked destination",
		Flag = "BHG_ShowMarker",
		CurrentValue = true,
		Callback = function(v)
			state.showMarker = v and true or false
			if not state.showMarker then
				hideDestinationMarker()
			end
		end
	})

	teleportTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Compute navigation waypoints when using Click To Move",
		Flag = "BHG_UsePathfinding",
		CurrentValue = true,
		Callback = function(v)
			state.usePathfinding = v and true or false
		end
	})

	teleportTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Movement speed in studs per second when using Tween",
		Range = { 10, 250 },
		Increment = 5,
		CurrentValue = 60,
		Suffix = " s/s",
		Flag = "BHG_TweenSpeed",
		Callback = function(val)
			state.tweenSpeed = tonumber(val) or 60
		end
	})

	teleportTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance threshold in studs to count arrival",
		Range = { 1, 20 },
		Increment = 1,
		CurrentValue = 4,
		Suffix = " studs",
		Flag = "BHG_ArrivalDist",
		Callback = function(val)
			state.arrivalDistance = tonumber(val) or 4
		end
	})

	teleportTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Maximum seconds allowed per movement attempt",
		Range = { 3, 30 },
		Increment = 1,
		CurrentValue = 10,
		Suffix = "s",
		Flag = "BHG_MoveTimeout",
		Callback = function(val)
			state.moveTimeout = tonumber(val) or 10
		end
	})

	teleportTab:CreateButton({
		Name = "Move To Selected",
		Description = "Notify-only until verified world or pad coordinates are provided",
		Interact = "Move",
		Callback = function()
			notifyUnverified()
		end
	})

	teleportTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancel current manual click job and movement",
		Interact = "Cancel",
		Callback = function()
			removeJobsByOwner("ManualClick")
			clearActiveTween()
			hideDestinationMarker()
		end
	})

	local expTab = Window:CreateTab("Experimental", 0)
	local expSection = expTab:CreateSection({
		Name = "Unverified Remotes",
		Description = "Warning: remotes below are unverified in game code and stay notify-only"
	})
	expTab:CreateToggle({
		Name = "Auto Ride Toggle",
		Description = "Warning: unverified Ride remote behavior in game files",
		Flag = "BHG_ExpRide",
		CurrentValue = false,
		Callback = function(v)
			state.autoRide = v and true or false
			if state.autoRide then
				notifyUnverified()
			end
		end
	})

	expTab:CreateButton({
		Name = "Test Shop Upgrade",
		Description = "Warning: unverified TreadmillRemotes.ShopUpgrade remote",
		Interact = "Notify",
		Callback = function()
			notifyUnverified()
		end
	})

	local utilsTab = Window:CreateTab("Utils", 0)
	local utilsSection = utilsTab:CreateSection({
		Name = "Safety Controls",
		Description = "Stop running automations and clear queued jobs"
	})
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turn off all automation toggles, stop loops, and clear queued movement jobs",
		Interact = "Stop All",
		Callback = function()
			for k in pairs(generations) do
				generations[k] = (generations[k] or 0) + 1
			end
			for _, tgl in pairs(state.toggles) do
				if tgl and type(tgl.Set) == "function" then
					pcall(function()
						tgl.Set(false)
					end)
				end
			end
			clearAllJobsAndOverrides()
			clearActiveTween()
			hideDestinationMarker()
			pcall(function()
				Gui:Notify({
					Title = "Automation",
					Content = "All automations stopped",
					Duration = 3
				})
			end)
		end
	})

	local function attachHealthMonitor(char)
		if currentHealthConn then
			pcall(function()
				currentHealthConn:Disconnect()
			end)
			currentHealthConn = nil
		end
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			currentHealthConn = hum.HealthChanged:Connect(function()
				healthDirty = true
			end)
		end
	end

	if localPlayer then
		if localPlayer.Character then
			attachHealthMonitor(localPlayer.Character)
		end
		trackConn(localPlayer.CharacterAdded:Connect(function(newChar)
			state.baseCharProps = nil
			attachHealthMonitor(newChar)
		end))
	end

	setLoop("HealthWatch", function()
		return true
	end, 0.3, function()
		if healthDirty then
			healthDirty = false
		end
	end)

	setLoop("GoalStatusRefresh", function()
		return true
	end, 1, function()
		if nextGoalCtrl then
			nextGoalCtrl:SetContent("No verified progression formulas or thresholds in provided files")
		end
	end)

	resolveAllRemotes()
	startMovementScheduler()
	startCharacterController()

	local function unload()
		for k in pairs(generations) do
			generations[k] = (generations[k] or 0) + 1
		end
		clearAllJobsAndOverrides()
		clearActiveTween()
		hideDestinationMarker()
		if destinationMarker then
			pcall(function()
				destinationMarker:Destroy()
			end)
			destinationMarker = nil
		end
		clearLeaderstatsListeners()
		if currentHealthConn then
			pcall(function()
				currentHealthConn:Disconnect()
			end)
			currentHealthConn = nil
		end
		for i = #connections, 1, -1 do
			pcall(function()
				connections[i]:Disconnect()
			end)
			table.remove(connections, i)
		end
		if state.baseCharProps and localPlayer and localPlayer.Character then
			local hum = localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					hum.WalkSpeed = state.baseCharProps.WalkSpeed
					hum.JumpPower = state.baseCharProps.JumpPower
				end)
			end
			pcall(function()
				Workspace.Gravity = state.baseCharProps.Gravity
			end)
		end
	end

	return {
		Tabs = {
			Statistics = statsTab,
			RebirthAndProgress = progressTab,
			Teleport = teleportTab,
			Experimental = expTab,
			Utils = utilsTab
		},
		Unload = unload
	}
end

return Framework
