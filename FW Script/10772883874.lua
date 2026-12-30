local Framework = {}

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}

	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local Lighting = game:GetService("Lighting")
	local PathfindingService = game:GetService("PathfindingService")
	local HttpService = game:GetService("HttpService")
	local LP = Players.LocalPlayer

	local cleanups, connections, generation = {}, {}, {}
	local weak = {__mode = "k"}
	local originals = setmetatable({}, weak)

	local function notify(title, content)
		pcall(function() Gui:Notify({Title = title, Content = content, Duration = 4}) end)
	end

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	function Handle.Unload()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			for name in pairs(generation) do
				generation[name] = generation[name] + 1
			end
			for i = #cleanups, 1, -1 do
				pcall(cleanups[i])
			end
			for _, c in ipairs(connections) do
				pcall(function() c:Disconnect() end)
			end
			table.clear(cleanups)
			table.clear(connections)
		end
	end

	local registry = typeof(getgenv) == "function" and getgenv() or _G
	if registry.JDH_FrameworkUnload then
		pcall(registry.JDH_FrameworkUnload)
	end
	registry.JDH_FrameworkUnload = Handle.Unload

	local function setup()
		local ActionDelay, PostMoveDelay, InvokeTimeout, JobTimeout = 1, 1, 5, 60
		local StallTimeout, MaxStepAttempts, PowerStepCap = 8, 2, 150

		local State = {
			flags = {},
			selections = {jumpMethod = "Teleport", method = "Teleport", eggSize = "Normal", priority = "Highest Value", rarity = "Common", collect = "Any", trigger = "20%", resume = "100%", finish = "Surface", target = "Hole Entrance", fps = "Default"},
			numbers = {speed = 1, arrival = 5, timeout = 20},
			anim = {},
			power = {},
			action = "None"
		}
		local flags, sel, num = State.flags, State.selections, State.numbers

		local GameData = {
			upgrades = {
				Weights = "NextWeightsCost",
				Gym = "NextGymCost",
				Regen = "NextRegenCost",
				Hotbar = "NextHotbarCost",
				Plot = "NextPlotCost"
			},
			upgradeOrder = {"Weights", "Gym", "Regen", "Hotbar", "Plot"},
			baseHotbarSlots = 1,
			holeCenter = Vector3.new(0, 0, 0),
			topY = -11,
			terminalVelocity = 130,
			descentGrace = 150,
			zoneIncomeGrowth = 4.2,
			sizeIncomeExponent = 3.2,
			priorities = {"Highest Value", "Biggest Size", "Deepest Zone"},
			maxIncubators = 8,
			sizes = {"Normal", "Huge", "Giant", "Titanic"},
			rarities = {"Common", "Rare", "Epic", "Legendary", "Mythic", "Secret"},
			petsByZone = {
				{"01_caterpillar", "02_mouse", "03_rabbit", "04_hedgehog", "05_ladybug", "06_treant"},
				{"07_snail", "08_toad", "09_snake", "10_armadillo", "11_tortoise", "12_alligator"},
				{"13_bat", "14_badger", "15_eagle", "16_bear", "17_lion", "18_stone_golem"},
				{"19_lizard", "20_wasp", "21_axolotl", "22_dragonfly", "23_cobra", "24_scorpion"},
				{"25_seal", "26_wolf", "27_moose", "28_polar_bear", "29_sabertooth", "30_mammoth"},
				{"31_red_slime", "32_hellhound", "33_komodo_dragon", "34_fire_elemental", "35_phoenix", "36_cerberus"},
				{"37_dodo", "38_dimetrodon", "39_velociraptor", "40_triceratops", "41_stegosaurus", "42_t_rex"},
				{"43_hermit_crab", "44_shark", "45_sea_turtle", "46_manta_ray", "47_hammerhead_shark", "48_sea_serpent"},
				{"49_void_beetle", "50_wraith", "51_space_whale", "52_void_golem", "53_shadow_dragon", "54_void_knight"}
			},
			paidBoosts = {["50x"] = true, ["100x"] = true},
			attributes = {"BestDepth", "Coins", "Dead", "EquippedEggUid", "FreeIncubators", "GymTraining", "HP", "HotbarCount", "HotbarSlots", "InRun", "MaxHP", "OnboardStep", "PassiveBank", "RunDepth", "RunState", "onboardingComplete"}
		}
		GameData.petRarity = {}
		for _, list in ipairs(GameData.petsByZone) do
			for index, id in ipairs(list) do
				GameData.petRarity[id] = GameData.rarities[index]
			end
		end

		local function rank(list, value)
			return table.find(list, value)
		end

		local RemoteSchema = {
			RequestSurface = {kind = "RemoteEvent", params = {{"reset", "boolean", {false}}}, minInterval = 1, status = "verified"},
			RequestRevive = {kind = "RemoteEvent", params = {{"paid", "boolean", {false}}}, minInterval = 1, status = "verified"},
			EquipEgg = {kind = "RemoteEvent", params = {{"uid", "string"}}, minInterval = 1, status = "verified"},
			GymEvent = {kind = "RemoteEvent", params = {{"action", "string", {"Stop", "Claim"}}, {"id", "number"}}, minInterval = 0.5, status = "verified"},
			PickupEgg = {kind = "RemoteFunction", params = {{"spawnId", "string"}, {"setId", "number"}}, minInterval = 0.3, status = "files"},
			BuyUpgrade = {kind = "RemoteFunction", params = {{"name", "string", GameData.upgradeOrder}, {"robux", "boolean", {false}}}, minInterval = 1, status = "files"},
			IncubatorAction = {kind = "RemoteFunction", params = {{"action", "string", {"InstantHatch"}}, {"slot", "number"}, {"uid", "string"}}, minInterval = 1, status = "files"},
			PetAction = {kind = "RemoteFunction", params = {{"action", "string", {"EquipBest", "Sell"}}, {"uid", "string"}}, minInterval = 1, status = "files"},
			EggEvent = {kind = "RemoteEvent", params = {{"action", "string", {"Ready"}}}, minInterval = 2, status = "files"},
			ShopAction = {kind = "RemoteFunction", params = {{"action", "string", {"Get", "Buy"}}, {"slot", "number"}}, minInterval = 1, status = "files"}
		}
		for name, entry in pairs(RemoteSchema) do
			entry.path = "ReplicatedStorage.RemoteEvents." .. name
		end

		local function attr(name, default)
			local v = LP:GetAttribute(name)
			if v == nil then
				return default
			end
			return v
		end

		local function number(name)
			return tonumber(LP:GetAttribute(name)) or 0
		end

		local function resolve(root, ...)
			local node = root
			for _, name in ipairs({...}) do
				node = node and node:FindFirstChild(name)
			end
			return node
		end

		local function profile(name)
			local value = resolve(LP, "PlayerGui", "Profile", name)
			local data = {}
			if value and value:IsA("StringValue") then
				pcall(function() data = HttpService:JSONDecode(value.Value) end)
			end
			return type(data) == "table" and data or {}
		end

		local function getCharacter()
			local char = LP.Character
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if humanoid and root and humanoid.Health > 0 then
				return char, humanoid, root
			end
		end

		local plotCache
		local function myPlot()
			if not (plotCache and plotCache.Parent and plotCache:GetAttribute("OwnerUserId") == LP.UserId) then
				plotCache = nil
				local plots = workspace:FindFirstChild("Plots")
				for _, plot in ipairs(plots and plots:GetChildren() or {}) do
					if plot:GetAttribute("OwnerUserId") == LP.UserId then
						plotCache = plot
					end
				end
			end
			return plotCache
		end

		local function positionOf(inst)
			if not inst then
				return nil
			end
			if inst:IsA("Attachment") then
				return inst.WorldPosition
			end
			if inst:IsA("BasePart") then
				return inst.Position
			end
			if inst:IsA("Model") then
				return inst:GetPivot().Position
			end
			local part = inst:FindFirstChildWhichIsA("BasePart", true)
			return part and part.Position
		end

		local function setLoop(name, isActive, interval, fn)
			generation[name] = (generation[name] or 0) + 1
			local mine = generation[name]
			task.spawn(function()
				while not Handle.Unloaded and generation[name] == mine do
					if isActive() then
						local ok, err = pcall(fn)
						if not ok then
							warn("[Framework] " .. name .. ": " .. tostring(err))
						end
					end
					task.wait(type(interval) == "function" and interval() or interval)
				end
			end)
		end

		local remotes, lastFired, missing, found = {}, {}, {}, 0
		local folder = ReplicatedStorage:WaitForChild("RemoteEvents", 10)
		for name, entry in pairs(RemoteSchema) do
			local remote = folder and folder:WaitForChild(name, 2)
			if remote and remote:IsA(entry.kind) then
				remotes[name] = remote
				found = found + 1
			else
				table.insert(missing, name)
			end
		end
		notify("Remotes", "Found " .. found .. ", missing " .. #missing .. (#missing > 0 and (": " .. table.concat(missing, ", ", 1, math.min(3, #missing))) or ""))

		local warned = {}
		local function warnOnce(key, title, content)
			if not warned[key] then
				warned[key] = true
				notify(title, content)
			end
		end

		local function fire(remote, ...)
			local args = table.pack(...)
			if remote:IsA("RemoteFunction") then
				local result
				task.spawn(function()
					result = table.pack(pcall(function()
						return remote:InvokeServer(table.unpack(args, 1, args.n))
					end))
				end)
				local start = os.clock()
				while not result and os.clock() - start < InvokeTimeout do
					task.wait(0.05)
				end
				if result then
					return table.unpack(result, 1, result.n)
				end
				return false, "timeout"
			end
			return pcall(function()
				remote:FireServer(table.unpack(args, 1, args.n))
			end)
		end

		local function gate(name, ...)
			local remote = remotes[name]
			if not remote then
				warnOnce(name, "Missing remote", name)
				return false, "missing"
			end
			if os.clock() - (lastFired[name] or 0) < RemoteSchema[name].minInterval then
				return false, "rate"
			end
			lastFired[name] = os.clock()
			return fire(remote, ...)
		end

		local function alive(job)
			return not Handle.Unloaded and not job.cancel and os.clock() < job.deadline and getCharacter() ~= nil
		end

		local function pause(job, seconds)
			local stop = os.clock() + seconds
			while os.clock() < stop and alive(job) do
				task.wait(0.05)
			end
			return alive(job)
		end

		local function waitFor(job, condition, timeout)
			local stop = os.clock() + (timeout or StallTimeout)
			while alive(job) and os.clock() < stop do
				if condition() then
					return true
				end
				task.wait(0.1)
			end
			return condition()
		end

		local function gateWhenReady(job, name, ...)
			local entry = RemoteSchema[name]
			while alive(job) and os.clock() - (lastFired[name] or 0) < entry.minInterval do
				task.wait(0.05)
			end
			if alive(job) then
				return gate(name, ...)
			end
			return false, "cancelled"
		end

		local marker, activeTween
		local function hideMarker()
			if marker then
				marker.Parent = nil
			end
		end

		local function stopMovement()
			if activeTween then
				activeTween:Cancel()
				activeTween:Destroy()
				activeTween = nil
			end
			local _, humanoid, root = getCharacter()
			if humanoid then
				humanoid:MoveTo(root.Position)
			end
		end

		local function tweenTo(job, position)
			local _, humanoid, root = getCharacter()
			if not root then
				return false
			end
			stopMovement()
			local speed = math.max(1, humanoid.WalkSpeed) * num.speed
			local duration = math.max(0.05, (root.Position - position).Magnitude / speed)
			activeTween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
			activeTween:Play()
			local done = pause(job, duration)
			if not done then
				stopMovement()
			end
			return done
		end

		local function walkTo(job, position, usePath)
			local _, humanoid, root = getCharacter()
			if not root then
				return false
			end
			local points = {position}
			if usePath then
				pcall(function()
					local path = PathfindingService:CreatePath()
					path:ComputeAsync(root.Position, position)
					if path.Status == Enum.PathStatus.Success then
						points = {}
						for _, waypoint in ipairs(path:GetWaypoints()) do
							table.insert(points, waypoint.Position)
						end
					end
				end)
			end
			local stop = os.clock() + num.timeout
			for _, point in ipairs(points) do
				local issued = 0
				while alive(job) and os.clock() < stop do
					local flat = (root.Position - point) * Vector3.new(1, 0, 1)
					if flat.Magnitude <= num.arrival then
						break
					end
					if os.clock() - issued > 1.5 then
						issued = os.clock()
						humanoid:MoveTo(point)
					end
					task.wait(0.1)
				end
			end
			local flat = (root.Position - position) * Vector3.new(1, 0, 1)
			return alive(job) and flat.Magnitude <= num.arrival + 2
		end

		local function moveTo(job, position, method)
			method = method or sel.method
			local _, _, root = getCharacter()
			if not (position and root) then
				return false
			end
			if attr("GymTraining") then
				gateWhenReady(job, "GymEvent", "Stop")
				waitFor(job, function() return not attr("GymTraining") end, 3)
			end
			if method == "Click To Move" then
				if walkTo(job, position, flags.pathfinding) then
					return true
				end
				if not (alive(job) and tweenTo(job, position)) then
					return false
				end
			elseif method == "Tween" then
				if not tweenTo(job, position) then
					return false
				end
			else
				root.CFrame = CFrame.new(position)
				root.AssemblyLinearVelocity = Vector3.zero
			end
			return pause(job, PostMoveDelay)
		end

		local function leap(job, toward)
			local _, humanoid, root = getCharacter()
			if not root then
				return false
			end
			local issued = 0
			local stop = os.clock() + num.timeout
			while alive(job) and os.clock() < stop and attr("InRun") ~= true do
				if os.clock() - issued > 1 then
					issued = os.clock()
					humanoid:MoveTo(Vector3.new(toward.X, root.Position.Y, toward.Z))
					humanoid.Jump = true
					humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				end
				task.wait(0.1)
			end
			return attr("InRun") == true
		end

		local function blink(job, position)
			pcall(function() LP:RequestStreamAroundAsync(position, 3) end)
			local _, _, root = getCharacter()
			if not (root and alive(job)) then
				return false
			end
			root.CFrame = CFrame.new(position)
			root.AssemblyLinearVelocity = Vector3.zero
			return pause(job, PostMoveDelay)
		end

		onCleanup(function()
			stopMovement()
			if marker then
				marker:Destroy()
			end
		end)

		local queue, current, nextAt, origin = {}, nil, 0, nil

		local function queued(key)
			if current and current.key == key and not current.cancel then
				return true
			end
			for _, job in ipairs(queue) do
				if job.key == key then
					return true
				end
			end
			return false
		end

		local function submit(key, priority, run, moves, owner)
			if not queued(key) then
				table.insert(queue, {key = key, priority = priority, run = run, moves = moves, owner = owner, since = os.clock()})
				if priority >= 3 and current and current.priority < priority then
					current.cancel = true
					current.requeue = not current.requeued
				end
			end
		end

		local function removeJobs(test)
			for i = #queue, 1, -1 do
				if test(queue[i]) then
					table.remove(queue, i)
				end
			end
			if current and test(current) then
				current.cancel = true
				current.requeue = false
			end
		end

		local function score(job)
			if job.priority == 1 then
				return math.min(2, 1 + (os.clock() - job.since) / 20)
			end
			return job.priority
		end

		local function sequencerStep()
			if current or os.clock() < nextAt or #queue == 0 or not getCharacter() then
				return
			end
			local best = 1
			for i = 2, #queue do
				local a, b = score(queue[i]), score(queue[best])
				if a > b or (a == b and queue[i].since < queue[best].since) then
					best = i
				end
			end
			local job = table.remove(queue, best)
			job.cancel = false
			job.deadline = os.clock() + JobTimeout
			current = job
			State.action = job.key
			if job.moves and job.priority == 1 and not origin and attr("RunState", "Home") == "Home" then
				local _, _, root = getCharacter()
				origin = root and root.Position
			end
			local ok, err = pcall(job.run, job)
			if not ok then
				warn("[Framework] " .. job.key .. ": " .. tostring(err))
			end
			if job.moves then
				stopMovement()
				hideMarker()
			end
			current = nil
			State.action = "None"
			nextAt = os.clock() + ActionDelay
			if job.requeue then
				job.requeue = false
				job.requeued = true
				table.insert(queue, job)
			end
		end

		local paused, attempts = {}, {}
		local help, helpAt = nil, 0

		local function hp()
			return number("HP") / math.max(1, number("MaxHP"))
		end

		local function percent(text)
			return (tonumber((string.gsub(text, "%%", ""))) or 100) / 100
		end

		local function home()
			return attr("RunState", "Home") == "Home" and attr("InRun") ~= true and attr("Dead") ~= true
		end

		local function inRun()
			return attr("RunState") == "Run" and attr("Dead") ~= true and attr("Extracting") ~= true
		end

		local function slotsFull()
			return number("HotbarCount") >= (tonumber(attr("HotbarSlots")) or GameData.baseHotbarSlots)
		end

		local function surfaceReady()
			local panel = resolve(LP, "PlayerGui", "HUD", "Surface")
			return inRun() and panel ~= nil and panel:GetAttribute("Ready") == true
		end

		local function surface(job)
			if surfaceReady() then
				gateWhenReady(job, "RequestSurface", false)
				waitFor(job, home, 10)
			end
		end

		local function entrance()
			return positionOf(resolve(myPlot(), "HoleEntrance"))
		end

		local function jumpIn(job)
			local position = entrance()
			if attr("InRun") == true then
				return true
			end
			if position and moveTo(job, position + Vector3.new(0, 3, 0), sel.jumpMethod) then
				return leap(job, GameData.holeCenter)
			end
			return false
		end

		local function incubator(state)
			local slots = resolve(myPlot(), "Incubators")
			if slots then
				for i = 1, GameData.maxIncubators do
					local slot = slots:FindFirstChild("Slot_" .. i)
					local prompt = slot and slot:FindFirstChild("IncubatorPrompt", true)
					if prompt then
						if state == "Unlock" then
							if string.sub(prompt.ActionText, 1, 6) == "Unlock" then
								return prompt, slot
							end
						elseif prompt:GetAttribute("State") == state and prompt.Enabled then
							return prompt, slot
						end
					end
				end
			end
		end

		local function unlockCost()
			local prompt = incubator("Unlock")
			if prompt then
				local value, suffix = string.match(string.gsub(prompt.ActionText, ",", ""), "%$([%d%.]+)(%a?)")
				if value then
					return tonumber(value) * (({K = 1e3, M = 1e6, B = 1e9, T = 1e12})[suffix] or 1)
				end
			end
		end

		local function usePrompt(job, prompt)
			if typeof(fireproximityprompt) ~= "function" then
				warnOnce("prompt", "Unsupported", "Executor lacks fireproximityprompt")
				return false
			end
			local position = prompt and positionOf(prompt.Parent)
			if not (position and moveTo(job, position + Vector3.new(0, 3, 0))) then
				return false
			end
			if not prompt.Enabled then
				return false
			end
			return pcall(fireproximityprompt, prompt)
		end

		local function hotbarEgg()
			for _, egg in pairs(profile("Hotbar")) do
				if type(egg) == "table" and type(egg.uid) == "string" then
					return egg.uid
				end
			end
		end

		local function placeEgg(job)
			local uid = hotbarEgg()
			if not uid then
				return
			end
			if type(attr("EquippedEggUid")) ~= "string" then
				gateWhenReady(job, "EquipEgg", uid)
				if not waitFor(job, function() return type(attr("EquippedEggUid")) == "string" end, 4) then
					return
				end
			end
			local prompt = incubator("Empty")
			if prompt and usePrompt(job, prompt) then
				waitFor(job, function() return prompt:GetAttribute("State") ~= "Empty" end, 4)
			end
		end

		local function hatch(job)
			local prompt = incubator("Ready")
			if prompt and usePrompt(job, prompt) then
				waitFor(job, function() return prompt:GetAttribute("State") ~= "Ready" end, 6)
			end
		end

		local function unlock(job)
			local prompt = incubator("Unlock")
			if prompt then
				usePrompt(job, prompt)
			end
		end

		local function collect(job)
			local button = resolve(myPlot(), "IncomeCollector", "CollectButton", "Button")
			local position = positionOf(button)
			local before = number("PassiveBank")
			if position and moveTo(job, position + Vector3.new(0, 3, 0)) then
				waitFor(job, function() return number("PassiveBank") < before end, 4)
			end
		end

		local function gymPrompt()
			return resolve(myPlot(), "Gym", "TrainPoint", "PromptAttachment", "TrainGym")
		end

		local function train(job)
			local prompt = gymPrompt()
			if prompt and not attr("GymTraining") and usePrompt(job, prompt) then
				waitFor(job, function() return attr("GymTraining") == true end, 4)
			end
		end

		local function affordable(name)
			local cost = tonumber(attr(GameData.upgrades[name]))
			if cost and number("Coins") >= cost then
				return cost
			end
		end

		local function buy(job, name)
			if affordable(name) then
				gateWhenReady(job, "BuyUpgrade", name, false)
			end
		end

		local eggInfo, skippedEggs = {}, {}

		local function nearestEgg(reachableOnly, sameLevel)
			local eggs = workspace:FindFirstChild("ClientEggs")
			local _, _, root = getCharacter()
			local best, bestDistance
			for _, egg in ipairs(root and eggs and eggs:GetChildren() or {}) do
				local id = egg:IsA("Model") and egg:GetAttribute("SpawnId")
				local prompt = id and egg:FindFirstChild("PickupPrompt", true)
				local size = id and eggInfo[id] and eggInfo[id].sizeTier
				local sizeOk = sel.eggSize == "Normal" or (size and rank(GameData.sizes, size) and rank(GameData.sizes, size) >= rank(GameData.sizes, sel.eggSize))
				if prompt and sizeOk and (prompt.Enabled or not reachableOnly) then
					local offset = egg:GetPivot().Position - root.Position
					local distance = offset.Magnitude
					if (not sameLevel or math.abs(offset.Y) <= 8) and (not bestDistance or distance < bestDistance) then
						best, bestDistance = egg, distance
					end
				end
			end
			return best
		end

		local function pickup(egg)
			if egg and not slotsFull() then
				gate("PickupEgg", egg:GetAttribute("SpawnId"), egg:GetAttribute("EggSetId"))
			end
		end

		local function eggScore(info)
			if sel.priority == "Biggest Size" then
				return info.sizePercent
			end
			if sel.priority == "Deepest Zone" then
				return info.zone * 1000 + info.sizePercent
			end
			return GameData.zoneIncomeGrowth ^ (info.zone - 1) * (info.sizePercent / 100) ^ GameData.sizeIncomeExponent
		end

		local function bestEgg()
			local eggs = workspace:FindFirstChild("ClientEggs")
			local best, bestScore
			for _, egg in ipairs(eggs and eggs:GetChildren() or {}) do
				local id = egg:IsA("Model") and egg:GetAttribute("SpawnId")
				local info = id and eggInfo[id]
				local skippedAt = skippedEggs[egg]
				if info and (not skippedAt or os.clock() - skippedAt > 30) and rank(GameData.sizes, info.sizeTier) and rank(GameData.sizes, info.sizeTier) >= rank(GameData.sizes, sel.eggSize) then
					local score = eggScore(info)
					if not bestScore or score > bestScore then
						best, bestScore = egg, score
					end
				end
			end
			return best
		end

		local runStarted
		local function depthWait(job, height)
			local depth = GameData.topY - height
			local needed = math.max(0, (depth - GameData.descentGrace) / GameData.terminalVelocity) + 0.5
			runStarted = runStarted or os.clock()
			local remaining = needed - (os.clock() - runStarted)
			if remaining > 0 then
				job.deadline = job.deadline + remaining
				return pause(job, remaining)
			end
			return alive(job)
		end

		local function huntEggs(job)
			while alive(job) and inRun() and not slotsFull() and not paused.finish do
				local egg = bestEgg()
				if not egg then
					break
				end
				job.deadline = os.clock() + JobTimeout
				if not depthWait(job, egg:GetPivot().Position.Y) or not inRun() then
					break
				end
				if egg.Parent then
					local held = number("HotbarCount")
					if blink(job, egg:GetPivot().Position + Vector3.new(0, 4, 0)) then
						local prompt = egg:FindFirstChild("PickupPrompt", true)
						if prompt and waitFor(job, function() return prompt.Enabled or not egg.Parent end, 3) and egg.Parent then
							gateWhenReady(job, "PickupEgg", egg:GetAttribute("SpawnId"), egg:GetAttribute("EggSetId"))
							waitFor(job, function() return number("HotbarCount") > held end, 3)
						end
					end
					if number("HotbarCount") <= held then
						skippedEggs[egg] = os.clock()
					end
				end
			end
		end

		local function startRun(job)
			local fresh = attr("InRun") ~= true
			if not jumpIn(job) then
				return
			end
			if not waitFor(job, function() return inRun() and number("RunDepth") > 0 end, 10) then
				return
			end
			if fresh then
				runStarted = os.clock()
				table.clear(skippedEggs)
				if not pause(job, 1) then
					return
				end
			end
			huntEggs(job)
		end

		local function walkToEgg(job)
			local egg = nearestEgg(false, true)
			if egg and walkTo(job, egg:GetPivot().Position, false) then
				waitFor(job, function()
					local prompt = egg:FindFirstChild("PickupPrompt", true)
					return prompt ~= nil and prompt.Enabled
				end, 3)
				pickup(egg)
			end
		end

		local chain = {Collect = true, Hatch = true, Place = true, Unlock = true, Surface = true, Start = true, Pickup = true, Weights = true, Gym = true, Regen = true, Hotbar = true, Plot = true, Train = true}

		local function isEnabled(name)
			return flags[name] == true or (flags.Master == true and chain[name] == true)
		end

		local thresholds = {Any = 1, ["100"] = 100, ["1K"] = 1e3, ["10K"] = 1e4, ["100K"] = 1e5, ["1M"] = 1e6}

		local function canStart()
			return home() and not slotsFull() and not paused.finish and entrance() ~= nil
		end

		local actions = {
			{name = "Surface", resources = "character", canRun = function() return slotsFull() and surfaceReady() end, run = surface},
			{name = "Hatch", resources = "character", canRun = function() return home() and incubator("Ready") ~= nil end, run = hatch},
			{name = "Place", resources = "character", canRun = function() return home() and hotbarEgg() ~= nil and incubator("Empty") ~= nil end, run = placeEgg},
			{name = "Collect", resources = "character", canRun = function() return home() and number("PassiveBank") >= thresholds[sel.collect] end, run = collect},
			{name = "Unlock", resources = "coins", canRun = function()
				local cost = unlockCost()
				return home() and cost ~= nil and number("Coins") >= cost
			end, run = unlock}
		}
		for _, name in ipairs(GameData.upgradeOrder) do
			table.insert(actions, {name = name, resources = "coins", canRun = function() return home() and affordable(name) ~= nil end, run = function(job) buy(job, name) end})
		end
		table.insert(actions, {name = "Start", resources = "character", canRun = function()
			return canStart() or (inRun() and not slotsFull() and not paused.finish and bestEgg() ~= nil)
		end, run = startRun})
		table.insert(actions, {name = "Train", resources = "character", canRun = function()
			return home() and not attr("GymTraining") and gymPrompt() ~= nil and not (isEnabled("Start") and canStart())
		end, run = train})
		for _, action in ipairs(actions) do
			action.priority = 1
		end

		local function tutorialAction()
			local text = help or ""
			local function has(part)
				return string.find(text, part, 1, true) ~= nil
			end
			if has("Jump") then
				return "Jump in", home() and jumpIn
			elseif has("Pick up") then
				return "Pick up egg", inRun() and walkToEgg
			elseif has("End run") then
				return "End run", surfaceReady() and surface
			elseif has("Select an egg") or has("Start hatching") then
				return "Place egg", home() and incubator("Empty") ~= nil and placeEgg
			elseif has("Hatch your egg") then
				return "Hatch egg", home() and incubator("Ready") ~= nil and hatch
			elseif has("Collect money") then
				return "Collect money", home() and number("PassiveBank") > 0 and collect
			elseif has("Add weight") then
				return "Add weight", home() and affordable("Weights") ~= nil and function(job) buy(job, "Weights") end
			elseif has("Train") then
				return "Train", home() and not attr("GymTraining") and train
			elseif has("Drop down") then
				return "Drop down (manual)", nil
			end
			return "Waiting for guide", nil
		end

		local function tutorialBlocks()
			return flags.Tutorial and attr("onboardingComplete") ~= true and not paused.tutorial
		end

		local cursor = 0
		local function orchestrate()
			if flags.Tutorial and attr("onboardingComplete") ~= true and not paused.tutorial then
				local label, run = tutorialAction()
				if run and not queued("Tutorial") then
					local step = label .. tostring(attr("OnboardStep"))
					if (attempts[step] or 0) >= MaxStepAttempts then
						paused.tutorial = true
						notify("Tutorial paused", label .. " did not advance")
					else
						submit("Tutorial", 2, function(job)
							local before, beforeHelp = attr("OnboardStep"), help
							run(job)
							if not waitFor(job, function() return attr("OnboardStep") ~= before or help ~= beforeHelp end, StallTimeout) then
								attempts[step] = (attempts[step] or 0) + 1
							end
						end, true, "Tutorial")
					end
				end
			end
			if flags.Cooldown then
				local slots = resolve(myPlot(), "Incubators")
				for _, slot in ipairs(slots and slots:GetChildren() or {}) do
					local cost = tonumber(slot:GetAttribute("EggCost")) or 0
					local index, uid = slot:GetAttribute("SlotIndex"), slot:GetAttribute("EggUid")
					if home() and slot:GetAttribute("IncubatorState") == "Hatching" and cost > 0 and number("Coins") >= cost and number("HatchNowCredits") == 0 and type(index) == "number" and type(uid) == "string" then
						submit("InstantHatch", 2, function(job)
							if number("Coins") >= cost and number("HatchNowCredits") == 0 and slot:GetAttribute("EggUid") == uid then
								gateWhenReady(job, "IncubatorAction", "InstantHatch", index, uid)
							end
						end, false, "Cooldown")
						break
					end
				end
			end
			if not tutorialBlocks() then
				for i = 1, #actions do
					local action = actions[(cursor + i - 1) % #actions + 1]
					if isEnabled(action.name) and action.canRun() then
						submit(action.name, action.priority, action.run, action.resources == "character", "Chain")
					end
				end
				cursor = (cursor + 1) % #actions
			end
			local moving = false
			for _, action in ipairs(actions) do
				moving = moving or (action.resources == "character" and isEnabled(action.name))
			end
			if origin and not current and #queue == 0 and not moving and home() then
				local back = origin
				origin = nil
				submit("Return", 1, function(job) moveTo(job, back) end, false, "Return")
			end
		end

		local shop
		local function shopCandidate()
			for index, slot in ipairs(type(shop) == "table" and type(shop.slots) == "table" and shop.slots or {}) do
				local r = rank(GameData.rarities, GameData.petRarity[slot.petId])
				if r and r >= rank(GameData.rarities, sel.rarity) and not slot.sold and type(slot.coins) == "number" and not slot.robux and number("Coins") >= slot.coins then
					return index
				end
			end
		end

		local function sellList()
			local equipped, list = {}, {}
			for _, uid in pairs(profile("Equipped")) do
				equipped[uid] = true
			end
			for uid, pet in pairs(profile("Pets")) do
				local r = type(pet) == "table" and rank(GameData.rarities, GameData.petRarity[pet.petId])
				if type(uid) == "string" and r and r < rank(GameData.rarities, sel.rarity) and not pet.locked and not equipped[uid] then
					table.insert(list, uid)
				end
			end
			return list
		end

		local boost
		local function listen(name, fn)
			local remote = folder and folder:WaitForChild(name, 2)
			if remote and remote:IsA("RemoteEvent") then
				track(remote.OnClientEvent:Connect(fn))
			end
		end
		listen("ShowHelpTextLocal", function(text)
			if type(text) == "string" and text ~= "" then
				help, helpAt = text, os.clock()
			end
		end)
		listen("GymEvent", function(kind, id, window, paid)
			if kind == "Popup" and type(id) == "number" and not GameData.paidBoosts[paid] then
				boost = {id = id, at = os.clock() + 0.4, expires = os.clock() + (tonumber(window) or 4)}
			elseif kind == "ClosePopup" or kind == "Stopped" then
				boost = nil
			end
		end)
		listen("ShopUpdate", function(data)
			if type(data) == "table" then
				shop = data
			end
		end)
		listen("EggEvent", function(kind, data)
			if type(data) == "table" then
				if kind == "Spawns" then
					table.clear(eggInfo)
				end
				for _, egg in ipairs(kind == "Spawns" and data.eggs or {data.egg}) do
					if type(egg) == "table" and egg.id and egg.sizeTier and tonumber(egg.zone) and tonumber(egg.sizePercent) then
						eggInfo[egg.id] = {sizeTier = egg.sizeTier, zone = egg.zone, sizePercent = egg.sizePercent}
					end
				end
			end
		end)
		task.spawn(function()
			gate("EggEvent", "Ready")
		end)

		local healthLow = false
		track(LP:GetAttributeChangedSignal("HP"):Connect(function()
			if flags.AutoFinish and number("HP") <= number("MaxHP") * (1 - percent(sel.trigger)) then
				healthLow = true
			end
		end))

		local armed = true
		local function finishJob(job)
			if surfaceReady() then
				surface(job)
			else
				notify("Finish", "End Run is not available right now")
			end
		end

		local function healthWatch()
			local low = hp() <= 1 - percent(sel.trigger)
			if flags.AutoFinish and armed and healthLow and low and surfaceReady() then
				armed = false
				healthLow = false
				if not flags.ResumeAfterFinish then
					paused.finish = true
				end
				submit("Finish", 4, finishJob, false, "Finish")
			end
			if not low then
				healthLow = false
				if not armed and (not flags.ResumeAfterFinish or hp() >= percent(sel.resume)) then
					armed = true
				end
			end
			if flags.ResumeAfterFinish then
				paused.finish = not armed
			end
		end

		local lastRun
		local function remoteStep()
			if flags.Rewards and boost and os.clock() >= boost.at then
				if os.clock() < boost.expires and attr("GymTraining") then
					if gate("GymEvent", "Claim", boost.id) then
						boost = nil
					end
				else
					boost = nil
				end
			end
			if flags.Revive and attr("RunState") == "Dead" then
				gate("RequestRevive", false)
			end
			if isEnabled("Pickup") and not paused.finish and not tutorialBlocks() and inRun() then
				pickup(nearestEgg(true, false))
			end
			local run = attr("RunState")
			if run ~= lastRun then
				lastRun = run
				origin = nil
				if run ~= "Run" then
					runStarted = nil
				end
			end
		end

		local lastEquip, lastShop = 0, 0
		local function petStep()
			if flags.EquipBest and home() and os.clock() - lastEquip > 15 then
				if gate("PetAction", "EquipBest") then
					lastEquip = os.clock()
				end
			end
			if flags.ShopBuy and home() then
				local stale = not shop or (shop.restockAt and workspace:GetServerTimeNow() >= shop.restockAt)
				if stale and os.clock() - lastShop > 5 then
					lastShop = os.clock()
					local ok, data = gate("ShopAction", "Get")
					if ok and type(data) == "table" then
						shop = data
					end
				else
					local index = shopCandidate()
					if index then
						local ok, success = gate("ShopAction", "Buy", index)
						if ok then
							if success and shop.slots[index] then
								shop.slots[index].sold = true
							else
								shop = nil
							end
						end
					end
				end
			end
		end

		local function firstTab(name)
			local tab = Window:CreateTab({Name = name})
			table.insert(Handle.Tabs, tab)
			Handle.Tab = Handle.Tab or tab
			onCleanup(function()
				if tab.Frame then
					tab.Frame:Destroy()
				end
			end)
			return tab
		end

		local toggles, powerToggles, animToggles = {}, {}, {}

		local function toggle(tab, label, key, store, default, extra)
			local object = tab:CreateToggle({Name = label, Flag = "JDH_" .. key, CurrentValue = default or false, Description = extra, Callback = function(value)
				store[key] = value
				if not value and store == flags then
					removeJobs(function(job)
						return (job.owner == "Chain" and not isEnabled(job.key)) or job.owner == key or (key == "AutoFinish" and job.owner == "Finish")
					end)
					paused[string.lower(key)] = nil
					if key == "Tutorial" then
						table.clear(attempts)
					end
					if key == "AutoFinish" then
						paused.finish = false
						armed = true
					end
				end
			end})
			store[key] = object.State()
			return object
		end

		local function farmToggle(tab, label, key, default)
			toggles[key] = toggle(tab, label, key, flags, default)
		end

		local function dropdown(tab, label, key, options, store)
			local default = store[key]
			local object = tab:CreateDropdown({Name = label, Flag = "JDH_" .. key, Options = options, CurrentOption = default, Callback = function(value)
				store[key] = value
			end})
			if table.find(options, object.State()) then
				store[key] = object.State()
			else
				object:Set(default)
			end
			return object
		end

		local function button(tab, label, text, callback, description)
			local last = 0
			tab:CreateButton({Name = label, Interact = text, Description = description, Callback = function()
				if not Handle.Unloaded and os.clock() - last > 0.5 then
					last = os.clock()
					callback()
				end
			end})
		end

		local function paragraph(tab, title, content)
			local _, _, _, controller = tab:CreateParagraph({Title = title, Content = content})
			local last = content
			return function(text)
				if text ~= last and text ~= "" then
					last = text
					controller:SetContent(text)
				end
			end
		end

		local setLeader, setAttributes, setGoal, setStage, setAnim, setPower, setProgress, setFarm
		local dirty = true

		local function commas(value)
			if type(value) == "number" then
				local text = tostring(math.floor(value * 100 + 0.5) / 100)
				if string.find(text, "e") then
					text = string.format("%.0f", value)
				end
				local sign, whole, rest = string.match(text, "^(%-?)(%d+)(.*)$")
				if not whole then
					return text
				end
				whole = string.reverse((string.gsub(string.reverse(whole), "(%d%d%d)", "%1,")))
				return sign .. (string.gsub(whole, "^,", "")) .. rest
			end
			if typeof(value) == "Instance" or type(value) == "table" then
				return typeof(value)
			end
			return tostring(value)
		end

		local function statLines(map)
			local lines = {}
			for name, value in pairs(map) do
				table.insert(lines, name .. ": " .. commas(value))
			end
			table.sort(lines)
			return #lines > 0 and table.concat(lines, "\n") or "No data"
		end

		local function buildStatistics()
			local tab = firstTab("Statistics")
			setLeader = paragraph(tab, "Leaderstats", "No data")
			setAttributes = paragraph(tab, "Player Attributes", "No data")
			local folderNow
			local listeners = {}
			local function mark()
				dirty = true
			end
			local function clear()
				for _, c in ipairs(listeners) do
					c:Disconnect()
				end
				table.clear(listeners)
			end
			local function watch(value)
				if value:IsA("ValueBase") then
					table.insert(listeners, value.Changed:Connect(mark))
				end
			end
			local function attach(stats)
				if stats and stats ~= folderNow and not Handle.Unloaded then
					folderNow = stats
					clear()
					table.insert(listeners, stats.ChildAdded:Connect(function(child)
						watch(child)
						mark()
					end))
					table.insert(listeners, stats.ChildRemoved:Connect(mark))
					for _, value in ipairs(stats:GetChildren()) do
						watch(value)
					end
					mark()
				end
			end
			onCleanup(clear)
			task.spawn(function()
				attach(LP:WaitForChild("leaderstats", 10))
			end)
			track(LP.ChildAdded:Connect(function(child)
				if child.Name == "leaderstats" then
					attach(child)
				end
			end))
			track(LP.AttributeChanged:Connect(mark))
			setLoop("StatisticsRefresh", function() return dirty end, 0.75, function()
				dirty = false
				local stats = {}
				for _, value in ipairs(folderNow and folderNow:GetChildren() or {}) do
					if value:IsA("ValueBase") then
						stats[value.Name] = value.Value
					end
				end
				setLeader(statLines(stats))
				setAttributes(statLines(LP:GetAttributes()))
			end)
		end

		local function buildFarm()
			local tab = firstTab("Auto Farm")
			tab:CreateSection("Chain")
			farmToggle(tab, "Auto Progress", "Master")
			tab:CreateSection("Run")
			farmToggle(tab, "Auto Jump In Hole", "Start")
			dropdown(tab, "Auto Jump Method", "jumpMethod", {"Teleport", "Tween"}, sel)
			dropdown(tab, "Egg Priority", "priority", GameData.priorities, sel)
			farmToggle(tab, "Auto Pick Up Nearby Eggs", "Pickup")
			dropdown(tab, "Minimum Egg Size", "eggSize", GameData.sizes, sel)
			farmToggle(tab, "Auto End Run When Full", "Surface")
			farmToggle(tab, "Auto Return Home On Death", "Revive")
			tab:CreateSection("Plot")
			farmToggle(tab, "Auto Collect Money", "Collect")
			dropdown(tab, "Collect At", "collect", {"Any", "100", "1K", "10K", "100K", "1M"}, sel)
			farmToggle(tab, "Auto Place Eggs", "Place")
			farmToggle(tab, "Auto Hatch Eggs", "Hatch")
			setFarm = paragraph(tab, "Farm Status", "Idle")
		end

		local function buildTraining()
			local tab = firstTab("Training")
			farmToggle(tab, "Auto Train At Gym", "Train")
			farmToggle(tab, "Auto Buy Weights", "Weights")
			farmToggle(tab, "Auto Upgrade Gym", "Gym")
			button(tab, "Stop Training", "Stop", function()
				submit("StopTraining", 3, function(job)
					if attr("GymTraining") then
						gateWhenReady(job, "GymEvent", "Stop")
					end
				end, false, "Manual")
			end)
		end

		local function buildProgress()
			local tab = firstTab("Rebirth and Progress")
			farmToggle(tab, "Auto Upgrade Regen", "Regen")
			farmToggle(tab, "Auto Upgrade Hotbar", "Hotbar")
			farmToggle(tab, "Auto Expand Plot", "Plot")
			farmToggle(tab, "Auto Unlock Incubator", "Unlock")
			setGoal = paragraph(tab, "Next Goal", "No data")
		end

		local function buildShop()
			local tab = firstTab("Shop and Eggs")
			dropdown(tab, "Minimum Rarity", "rarity", GameData.rarities, sel)
			farmToggle(tab, "Auto Buy Shop Pets", "ShopBuy")
			farmToggle(tab, "Auto Equip Best Pets", "EquipBest")
			button(tab, "Sell Below Minimum Rarity", "Sell", function()
				local count = #sellList()
				if count == 0 then
					notify("Sell", "No unlocked unequipped pets below " .. sel.rarity)
				else
					Gui:ConfirmationAction({Title = "Sell Pets", Message = "Sell " .. count .. " pets below " .. sel.rarity .. "?", ConfirmText = "Sell", CancelText = "Cancel", OnConfirm = function()
						submit("Sell", 3, function(job)
							for _, uid in ipairs(sellList()) do
								if not alive(job) then
									break
								end
								gateWhenReady(job, "PetAction", "Sell", uid)
								job.deadline = os.clock() + JobTimeout
							end
						end, false, "Manual")
					end})
				end
			end)
		end

		local function buildStages()
			local tab = firstTab("Stages")
			farmToggle(tab, "Auto Finish", "AutoFinish")
			dropdown(tab, "Health Loss Trigger", "trigger", {"5%", "10%", "20%", "30%", "50%", "70%", "90%"}, sel)
			dropdown(tab, "Finish Action", "finish", {"Surface"}, sel)
			toggle(tab, "Resume After Finish", "ResumeAfterFinish", flags, true)
			dropdown(tab, "Resume Health", "resume", {"50%", "75%", "90%", "100%"}, sel)
			button(tab, "Finish Now", "End Run", function()
				submit("Finish", 4, finishJob, false, "Manual")
			end)
			setStage = paragraph(tab, "Stage Status", "Idle")
		end

		local powerNames = {"particles", "effects", "quality", "players", "render"}
		local animationKeys = {"cutscenes", "popups"}

		local function buildAnimations()
			local tab = firstTab("Animations")
			animToggles.cutscenes = toggle(tab, "Skip Cutscenes", "cutscenes", State.anim)
			animToggles.popups = toggle(tab, "Skip Reward Popups", "popups", State.anim)
			setAnim = paragraph(tab, "Animation Status", "No active skips")
			tab:CreateSection("Power Saver")
			local rows = {
				{"Battery Saver (All)", "battery"},
				{"Disable Particles And Trails", "particles"},
				{"Disable Post Effects And Shadows", "effects"},
				{"Lowest Graphics Quality", "quality"},
				{"Freeze Other Players Animations", "players"},
				{"Pause 3D Rendering", "render", "Blank screen, saves most power"}
			}
			for _, row in ipairs(rows) do
				powerToggles[row[2]] = toggle(tab, row[1], row[2], State.power, false, row[3])
			end
			local fps = dropdown(tab, "FPS Cap", "fps", {"Default", "60", "30", "20", "15"}, sel)
			setPower = paragraph(tab, "Power Saver Status", "Active savers: 0")
			button(tab, "Restore Animations", "Restore", function()
				for _, object in pairs(animToggles) do
					object.Set(false)
				end
				for _, object in pairs(powerToggles) do
					object.Set(false)
				end
				fps:Set("Default")
			end)
		end

		local function buildSkip()
			local tab = firstTab("Progress Skip")
			farmToggle(tab, "Auto Tutorial", "Tutorial")
			toggles.Cooldown = toggle(tab, "Auto Skip Cooldown", "Cooldown", flags, false, "Spends coins to hatch")
			farmToggle(tab, "Auto Claim Free Rewards", "Rewards", true)
			setProgress = paragraph(tab, "Progress Status", "No data")
		end

		local function destinations()
			local list = {"Hole Entrance", "Gym", "Income Collector"}
			for i = 1, GameData.maxIncubators do
				table.insert(list, "Incubator " .. i)
			end
			return list
		end

		local function destination(name)
			local plot = myPlot()
			if name == "Hole Entrance" then
				return entrance()
			elseif name == "Gym" then
				return positionOf(resolve(plot, "Gym", "TrainPoint"))
			elseif name == "Income Collector" then
				return positionOf(resolve(plot, "IncomeCollector", "CollectButton", "Button"))
			end
			return positionOf(resolve(plot, "Incubators", "Slot_" .. (string.match(name, "%d+") or "1"), "TimerPart"))
		end

		local function buildTeleport()
			local tab = firstTab("Teleport")
			dropdown(tab, "Movement Method", "method", {"Click To Move", "Teleport", "Tween"}, sel)
			flags.click = false
			toggles.click = tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(value)
				flags.click = value
				if not value then
					removeJobs(function(job) return job.key == "ManualClick" end)
				end
			end})
			toggle(tab, "Show Destination Marker", "marker", flags, true)
			toggle(tab, "Use Pathfinding", "pathfinding", flags, false)
			local function slider(label, key, low, high, step, suffix)
				tab:CreateSlider({Name = label, Flag = "JDH_" .. key, Range = {low, high}, Increment = step, CurrentValue = num[key], Suffix = suffix, Callback = function(value)
					num[key] = value
				end})
			end
			slider("Tween Speed Multiplier", "speed", 0.25, 4, 0.05, "x")
			slider("Arrival Distance", "arrival", 2, 15, 1, " studs")
			slider("Move Timeout", "timeout", 5, 45, 1, "s")
			dropdown(tab, "Destination", "target", destinations(), sel)
			button(tab, "Move To Selected", "Move", function()
				local position = destination(sel.target)
				if position then
					removeJobs(function(job) return job.owner == "Manual" and job.moves end)
					submit("MoveSelected", 3, function(job) moveTo(job, position + Vector3.new(0, 3, 0)) end, true, "Manual")
				else
					notify("Move", "Destination not found")
				end
			end)
			button(tab, "Cancel Movement", "Cancel", function()
				removeJobs(function(job) return job.owner == "Manual" and job.moves end)
				hideMarker()
			end)
		end

		local function buildUtils()
			local tab = firstTab("Utils")
			button(tab, "Stop All Automation", "Stop", function()
				for _, object in pairs(toggles) do
					object.Set(false)
				end
				for key in pairs(chain) do
					flags[key] = false
				end
				for _, key in ipairs({"Master", "Revive", "ShopBuy", "EquipBest", "AutoFinish", "Tutorial", "Cooldown", "Rewards"}) do
					flags[key] = false
				end
				table.clear(queue)
				origin = nil
				removeJobs(function() return true end)
				stopMovement()
				hideMarker()
			end)
		end

		local function buildExperimental()
			local tab = firstTab("Experimental")
			button(tab, "Walk To Nearest Egg", "Walk", function()
				if inRun() then
					submit("WalkEgg", 3, walkToEgg, true, "Manual")
				end
			end, "May cause falls")
		end

		local lastInvalid = 0
		local function clickAt(ray)
			local char, humanoid, root = getCharacter()
			if not char then
				return
			end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {char, marker}
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not hit or hit.Position.Y <= workspace.FallenPartsDestroyHeight then
				if os.clock() - lastInvalid > 3 then
					lastInvalid = os.clock()
					notify("Click Destination", "No valid destination")
				end
				return
			end
			local height = humanoid.HipHeight
			if humanoid.RigType == Enum.HumanoidRigType.R6 then
				local leg = char:FindFirstChild("Left Leg")
				height = leg and leg.Size.Y or 2
			end
			local point = hit.Position + Vector3.new(0, height + root.Size.Y / 2, 0)
			removeJobs(function(job) return job.key == "ManualClick" end)
			if current and current.priority == 1 then
				current.cancel = true
				current.requeue = not current.requeued
			end
			if flags.marker then
				if not marker then
					marker = Instance.new("Part")
					marker.Name = "DestinationMarker"
					marker.Anchored = true
					marker.CanCollide = false
					marker.CanQuery = false
					marker.CanTouch = false
					marker.Material = Enum.Material.Neon
					marker.Color = Color3.fromRGB(0, 150, 170)
					marker.Shape = Enum.PartType.Ball
					marker.Size = Vector3.new(1.5, 1.5, 1.5)
				end
				marker.Position = hit.Position
				marker.Parent = workspace
			end
			submit("ManualClick", 3, function(job) moveTo(job, point) end, true, "Manual")
		end

		local function bindClicks()
			track(UIS.InputBegan:Connect(function(input, processed)
				if flags.click and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 and not Handle.Unloaded then
					local mouse = UIS:GetMouseLocation()
					clickAt(workspace.CurrentCamera:ViewportPointToRay(mouse.X, mouse.Y))
				end
			end))
			track(UIS.TouchTapInWorld:Connect(function(position, processed)
				if flags.click and not processed and not Handle.Unloaded then
					clickAt(workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y))
				end
			end))
		end

		local function save(set, inst, property, value)
			local store = originals[inst]
			if not store then
				store = {}
				originals[inst] = store
			end
			if store[property] == nil then
				store[property] = inst[property]
			end
			set[inst] = property
			inst[property] = value
		end

		local function restoreOne(set, inst, property)
			local store = originals[inst]
			if store and store[property] ~= nil then
				pcall(function() inst[property] = store[property] end)
				store[property] = nil
			end
			set[inst] = nil
		end

		local function restoreSet(set, cap)
			local count = 0
			for inst, property in pairs(set) do
				restoreOne(set, inst, property)
				count = count + 1
				if cap and count >= cap then
					break
				end
			end
		end

		local animSets = {cutscenes = setmetatable({}, weak), popups = setmetatable({}, weak)}
		local animTargets = {
			cutscenes = function() return resolve(LP, "PlayerGui", "ActivityHUD", "ExtractionFade") end,
			popups = function() return resolve(LP, "PlayerGui", "HUD", "CoinFly") end
		}
		local skipped = 0

		local function animationStep()
			local active = {}
			for _, key in ipairs(animationKeys) do
				if State.anim[key] then
					table.insert(active, key)
					local target = animTargets[key]()
					if target and target:IsA("GuiObject") and target.Visible then
						pcall(save, animSets[key], target, "Visible", false)
						skipped = skipped + 1
					end
				else
					restoreSet(animSets[key])
				end
			end
			setAnim("Active: " .. (#active > 0 and table.concat(active, ", ") or "none") .. "\nSkipped: " .. skipped)
		end

		local powerSets, powerOn, pending = {}, {}, {}
		for _, name in ipairs(powerNames) do
			powerSets[name] = setmetatable({}, weak)
			pending[name] = {}
		end
		local trackSpeeds = setmetatable({}, weak)
		local renderPaused, originalCap, appliedCap = false, nil, "Default"

		local function saverActive(name)
			return State.power[name] == true or (State.power.battery == true and name ~= "render")
		end

		local function isParticle(inst)
			return inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles")
		end

		local function handleParticle(inst)
			local char = LP.Character
			if inst.Parent and isParticle(inst) and inst ~= marker and not (char and inst:IsDescendantOf(char)) and inst.Enabled then
				save(powerSets.particles, inst, "Enabled", false)
			end
		end

		local function queueSweep(name)
			local list = {}
			if name == "particles" then
				list = workspace:GetDescendants()
			elseif name == "effects" then
				list = Lighting:GetDescendants()
				for _, inst in ipairs(workspace.CurrentCamera:GetDescendants()) do
					table.insert(list, inst)
				end
			end
			pending[name] = list
		end

		track(workspace.DescendantAdded:Connect(function(inst)
			if powerOn.particles and isParticle(inst) then
				table.insert(pending.particles, inst)
			end
		end))

		track(Lighting.DescendantAdded:Connect(function(inst)
			if powerOn.effects then
				table.insert(pending.effects, inst)
			end
		end))
		track(workspace.CurrentCamera.DescendantAdded:Connect(function(inst)
			if powerOn.effects then
				table.insert(pending.effects, inst)
			end
		end))

		local function freezePlayers()
			for _, player in ipairs(Players:GetPlayers()) do
				local humanoid = player ~= LP and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
				for _, animation in ipairs(animator and animator:GetPlayingAnimationTracks() or {}) do
					if animation.Speed ~= 0 then
						if trackSpeeds[animation] == nil then
							trackSpeeds[animation] = animation.Speed
						end
						animation:AdjustSpeed(0)
					end
				end
			end
		end

		local function thawPlayers()
			for animation, speed in pairs(trackSpeeds) do
				pcall(function() animation:AdjustSpeed(speed) end)
				trackSpeeds[animation] = nil
			end
		end

		local function setRendering(off)
			if off ~= renderPaused then
				local ok = pcall(function() RunService:Set3dRenderingEnabled(not off) end)
				if ok then
					renderPaused = off
				end
			end
		end

		local qualitySet = setmetatable({}, weak)
		local function setQuality(on)
			pcall(function()
				local rendering = settings().Rendering
				if on then
					save(qualitySet, rendering, "QualityLevel", Enum.QualityLevel.Level01)
				else
					restoreSet(qualitySet)
				end
			end)
		end

		local function applyCap()
			if sel.fps == appliedCap then
				return
			end
			if typeof(setfpscap) ~= "function" or typeof(getfpscap) ~= "function" then
				appliedCap = sel.fps
				if sel.fps ~= "Default" then
					notify("FPS Cap", "Executor lacks FPS cap")
				end
				return
			end
			pcall(function()
				if originalCap == nil then
					originalCap = getfpscap()
				end
				if sel.fps == "Default" then
					setfpscap(originalCap)
				else
					setfpscap(tonumber(sel.fps))
				end
				appliedCap = sel.fps
			end)
		end

		local function powerStep()
			local count, disabled = 0, 0
			for _, name in ipairs(powerNames) do
				local on = saverActive(name)
				if on ~= (powerOn[name] == true) then
					powerOn[name] = on
					pending[name] = {}
					if on then
						queueSweep(name)
					end
					if name == "quality" then
						setQuality(on)
					elseif name == "players" and not on then
						thawPlayers()
					elseif name == "effects" and on then
						pcall(save, powerSets.effects, Lighting, "GlobalShadows", false)
					end
				end
				if on then
					count = count + 1
					local processed = 0
					while processed < PowerStepCap and #pending[name] > 0 do
						local inst = table.remove(pending[name])
						processed = processed + 1
						pcall(function()
							if name == "particles" then
								handleParticle(inst)
							elseif name == "effects" and inst:IsA("PostEffect") then
								save(powerSets.effects, inst, "Enabled", false)
							end
						end)
					end
				else
					restoreSet(powerSets[name], PowerStepCap)
				end
				for _ in pairs(powerSets[name]) do
					disabled = disabled + 1
				end
			end
			if powerOn.players then
				pcall(freezePlayers)
			end
			setRendering(powerOn.render == true)
			applyCap()
			setPower("Active savers: " .. count .. "\nInstances disabled: " .. disabled .. "\nFPS cap: " .. sel.fps)
		end

		onCleanup(function()
			setRendering(false)
			for _, set in pairs(powerSets) do
				restoreSet(set)
			end
			for _, set in pairs(animSets) do
				restoreSet(set)
			end
			setQuality(false)
			thawPlayers()
			if originalCap ~= nil then
				pcall(setfpscap, originalCap)
			end
		end)

		local function statusStep()
			local coins = number("Coins")
			local goal, goalCost
			for _, name in ipairs(GameData.upgradeOrder) do
				local cost = tonumber(attr(GameData.upgrades[name]))
				if cost and cost > coins and (not goalCost or cost < goalCost) then
					goal, goalCost = name, cost
				end
			end
			setGoal(goal and (goal .. " upgrade\nCoins: " .. commas(coins) .. " / " .. commas(goalCost) .. "\nRemaining: " .. commas(goalCost - coins)) or "Every listed upgrade is affordable or maxed")
			setFarm("Action: " .. State.action .. "\nRun state: " .. tostring(attr("RunState", "Home")) .. "\nEggs held: " .. number("HotbarCount") .. " / " .. tostring(attr("HotbarSlots", GameData.baseHotbarSlots)))
			local phase = (current and current.key == "Finish") and "Finishing" or (current and current.moves) and "Moving" or "Idle"
			setStage("Depth: " .. commas(number("RunDepth")) .. "\nHealth: " .. math.floor(hp() * 100) .. "%\nState: " .. phase)
			local label = attr("onboardingComplete") == true and "Complete" or (tutorialAction())
			local blocked = paused.tutorial and "Paused, toggle off and on" or (os.clock() - helpAt > 30 and "No recent guide message" or "None")
			setProgress("Step: " .. tostring(attr("OnboardStep", "?")) .. "\nRequired: " .. label .. "\nSkips: instant hatch (coins)\nBlocked: " .. blocked)
		end

		for _, build in ipairs({buildStatistics, buildFarm, buildTraining, buildProgress, buildShop, buildStages, buildAnimations, buildSkip, buildTeleport, buildUtils, buildExperimental}) do
			local ok, err = pcall(build)
			if not ok then
				notify("Setup error", tostring(err))
			end
		end

		local function always()
			return true
		end
		setLoop("Sequencer", always, 0.1, sequencerStep)
		setLoop("Orchestrator", always, 0.3, orchestrate)
		setLoop("Remotes", always, function() return 0.3 + math.random() * 0.1 end, remoteStep)
		setLoop("Pets", always, function() return 1 + math.random() * 0.2 end, petStep)
		setLoop("HealthWatch", always, 0.3, healthWatch)
		setLoop("AnimationSkip", always, 0.15, animationStep)
		setLoop("PowerSaver", always, 0.6, powerStep)
		setLoop("Status", always, 0.75, statusStep)
		bindClicks()
		track(LP.CharacterAdded:Connect(function()
			origin = nil
			armed = true
			paused.finish = false
			removeJobs(function() return true end)
		end))
		if toggles.Rewards then
			pcall(toggles.Rewards.Set, true)
		end
	end

	local ok, err = pcall(setup)
	if not ok then
		notify("Framework error", tostring(err))
	end

	return Handle
end

return Framework