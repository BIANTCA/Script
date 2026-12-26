local Framework = {}

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}
	local cleanups, conns, gens = {}, {}, {}
	local N = Gui or Window
	local W = (Window and Window.CreateTab) and Window or Gui

	local function notify(text, title)
		pcall(function() N:Notify({Title = title or "Smash Rocks", Content = text, Duration = 4}) end)
	end

	local function onCleanup(fn) cleanups[#cleanups + 1] = fn end
	local function track(c) conns[#conns + 1] = c return c end

	local env = _G
	pcall(function()
		if typeof(getgenv) == "function" then env = getgenv() end
	end)

	local current, queue = nil, {}

	function Handle.Unload()
		if Handle.Unloaded then return end
		Handle.Unloaded = true
		for k, v in pairs(gens) do gens[k] = v + 1 end
		if current then current.cancel = true end
		table.clear(queue)
		for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		table.clear(conns)
		table.clear(cleanups)
	end

	local function setup()
		if type(env.SRFA_Cleanup) == "function" then pcall(env.SRFA_Cleanup) end
		env.SRFA_Cleanup = Handle.Unload

		local Players = game:GetService("Players")
		local RS = game:GetService("ReplicatedStorage")
		local WS = game:GetService("Workspace")
		local UIS = game:GetService("UserInputService")
		local RunService = game:GetService("RunService")
		local TweenService = game:GetService("TweenService")
		local Pathfinding = game:GetService("PathfindingService")
		local Lighting = game:GetService("Lighting")
		local LP = Players.LocalPlayer

		local ActionDelay, PostMoveDelay, InvokeTimeout, JobTimeout = 1, 1, 5, 60
		local StallTimeout, MaxStepAttempts, PowerStepCap, FinishWait = 8, 2, 150, 15

		local State = {
			flags = {},
			num = {tween = 1, arrive = 4, timeout = 20},
			sel = {method = "Click To Move", dest = "Throw Pad", section = 21, autoSell = "Off", fps = "Default"},
			anim = {cutscene = false},
			power = {},
			race = {skip = true, gameAuto = true, tap = false, chargeAt = 2.4, tapRate = 0.15, restart = 3},
			status = "Idle",
			action = "None",
		}

		local ratings = {Perfect = 21, Amazing = 18, Great = 15, Good = 9}

		local GameData = {Modules = {}, Inferred = {}, Paths = {ThrowPad = "ThrowPad", Owner = "Owner"}}
		local configs = RS:WaitForChild("Shared", 10)
		configs = configs and configs:WaitForChild("Configs", 10)
		for _, name in ipairs({
			"RebirthConfig", "FoodConfig", "PullUpBarConfig", "LaneStepsConfig", "BaseUpgradesConfig",
			"PlaytimeRewardsConfig", "AdventConfig", "AutoSellConfig", "ShootLockConfig",
		}) do
			local module = configs and configs:FindFirstChild(name)
			if module then
				local ok, data = pcall(require, module)
				if ok and type(data) == "table" then GameData.Modules[name] = data end
			end
		end
		local Cfg = GameData.Modules

		local function setLoop(name, isActive, intervalFn, fn)
			gens[name] = (gens[name] or 0) + 1
			local mine = gens[name]
			task.spawn(function()
				while gens[name] == mine and not Handle.Unloaded do
					if isActive() then
						local ok, err = pcall(fn)
						if not ok then warn("[SRFA] " .. name .. ": " .. tostring(err)) end
					end
					task.wait(intervalFn())
				end
			end)
		end

		local function every(seconds)
			return function() return seconds + math.random() * 0.05 end
		end

		local function yes() return true end

		local function getCharacter()
			local char = LP.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0 then return char, hum, root end
			return nil
		end

		local function pd(name)
			local folder = LP:FindFirstChild("PlayerData")
			local value = folder and folder:FindFirstChild(name)
			if value then return value.Value end
			return nil
		end

		local function cash()
			return (LP:GetAttribute("CashMantissa") or 0) * 10 ^ (LP:GetAttribute("CashExponent") or 0)
		end

		local RemoteSchema = {
			Throw = {name = "RF/RequestThrow", interval = 31, status = "verified", params = {"section", "power", "perfect"}},
			Finish = {name = "RE/FinishThrow", interval = 31, status = "verified", params = {"destination"}},
			FoodStatus = {name = "RF/GetFoodStatus", interval = 1, status = "verified", params = {}},
			Food = {name = "RF/PurchaseFood", interval = 1, status = "verified", params = {"name"}},
			Equip = {name = "RF/EquipFood", interval = 1, status = "verified", params = {"name"}},
			Lane = {name = "RE/RequestPullUpBarUpgrade", interval = 2, status = "verified", params = {}},
			Stop = {name = "RE/RequestPullUpBarStopTraining", interval = 1, status = "verified", params = {}},
			Boost = {name = "RE/RequestPullUpBarX2Boost", interval = 3.25, status = "verified", params = {}},
			Base = {name = "RE/RequestBaseUpgrade", interval = 2, status = "verified", params = {}},
			Best = {name = "RE/EquipBestAnimals", interval = 5, status = "verified", params = {}},
			Rebirth = {name = "RF/RequestRebirth", interval = 5, status = "verified", params = {}},
			DailyStatus = {name = "RF/GetDailyRewardsStatus", interval = 5, status = "verified", params = {}},
			Daily = {name = "RF/ClaimDailyReward", interval = 2, status = "verified", params = {"day"}},
			PlayStatus = {name = "RF/GetPlaytimeRewardsStatus", interval = 5, status = "verified", params = {}},
			Play = {name = "RF/ClaimPlaytimeReward", interval = 2, status = "verified", params = {"tier"}},
			GiftStatus = {name = "RF/FreeGiftsGetStatus", interval = 5, status = "verified", params = {}},
			Gift = {name = "RF/FreeGiftsSpin", interval = 6, status = "verified", params = {"tier"}},
			OfflineStatus = {name = "RF/GetOfflineEarningsStatus", interval = 5, status = "verified", params = {}},
			Offline = {name = "RF/ClaimOfflineEarnings", interval = 5, status = "verified", params = {}},
			Index = {name = "RF/ClaimAllAnimalRewards", interval = 5, status = "verified", params = {}},
			Advent = {name = "RF/AdventClaim", interval = 5, status = "verified", params = {"day"}},
			AutoSell = {name = "RE/SetAutoSell", interval = 9, status = "verified", params = {"rarity"}},
			SkipTutorial = {name = "RE/SkipTutorial", interval = 3, status = "verified", params = {}},
			Cutscenes = {name = "RE/SetFastCutscenesOff", interval = 1, status = "verified", params = {"off"}},
		}

		local remotes, lastFire = {}, {}
		local net = RS:FindFirstChild("Shared")
		net = net and net:FindFirstChild("Packages")
		net = net and net:WaitForChild("Net", 10)
		do
			local found, missing = 0, {}
			for key, schema in pairs(RemoteSchema) do
				local r = net and net:FindFirstChild(schema.name)
				if r then
					remotes[key] = r
					found = found + 1
				else
					missing[#missing + 1] = key
				end
			end
			local text = "Remotes found: " .. found .. ", missing: " .. #missing
			if #missing > 0 then text = text .. " (" .. table.concat(missing, ", ", 1, math.min(3, #missing)) .. ")" end
			notify(text)
		end

		local function ready(key)
			return remotes[key] ~= nil and os.clock() - (lastFire[key] or -1e9) >= RemoteSchema[key].interval
		end

		local function fire(key, ...)
			local remote = remotes[key]
			if not remote or Handle.Unloaded then return false, "missing" end
			if not ready(key) then return false, "rate" end
			lastFire[key] = os.clock()
			local args = table.pack(...)
			if remote:IsA("RemoteFunction") then
				local done, ok, result = false, false, nil
				task.spawn(function()
					ok, result = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
					done = true
				end)
				local limit = os.clock() + InvokeTimeout
				while not done and os.clock() < limit do task.wait(0.05) end
				return done and ok, result
			end
			return pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
		end

		local function sleep(seconds, alive)
			local limit = os.clock() + seconds
			while os.clock() < limit do
				if not alive() then return false end
				task.wait(math.min(0.1, math.max(0, limit - os.clock())))
			end
			return alive()
		end

		local function fireWhenReady(key, alive, ...)
			if not remotes[key] then return false end
			local wait = RemoteSchema[key].interval - (os.clock() - (lastFire[key] or -1e9))
			if wait > 0 and not sleep(wait + 0.05, alive) then return false end
			return fire(key, ...)
		end

		local function waitFor(predicate, seconds, alive)
			local limit = os.clock() + seconds
			while alive() and os.clock() < limit do
				if predicate() then return true end
				task.wait(0.15)
			end
			return predicate()
		end

		local function ownPlot()
			local plots = WS:FindFirstChild("Functional")
			plots = plots and plots:FindFirstChild("Spawns")
			plots = plots and plots:FindFirstChild("Plots")
			if plots then
				for _, plot in ipairs(plots:GetChildren()) do
					if plot:GetAttribute(GameData.Paths.Owner) == LP.UserId then return plot end
				end
			end
			return nil
		end

		local function positionOf(inst)
			if not inst then return nil end
			if inst:IsA("BasePart") then return inst.Position end
			if inst:IsA("Model") then return inst:GetPivot().Position end
			if inst:IsA("CFrameValue") then return inst.Value.Position end
			return nil
		end

		local function rise()
			local _, hum, root = getCharacter()
			if not hum then return 3 end
			local leg = hum.HipHeight
			if hum.RigType == Enum.HumanoidRigType.R6 then leg = 2 end
			return leg + root.Size.Y / 2
		end

		local function throwPad()
			local f = WS:FindFirstChild("Functional")
			local pad = f and f:FindFirstChild(GameData.Paths.ThrowPad)
			if pad and pad:IsA("BasePart") then return pad end
			return nil
		end

		local places = {
			["Throw Pad"] = function()
				local pad = throwPad()
				return pad and pad.Position + Vector3.new(0, pad.Size.Y / 2 + rise(), 0)
			end,
			["Training Bar"] = function()
				local plot = ownPlot()
				local f = WS:FindFirstChild("Functional")
				local spawns = f and f:FindFirstChild("BaseItemsSpawnCFrames")
				local marker = plot and spawns and spawns:FindFirstChild(plot.Name)
				local p = positionOf(marker and marker:FindFirstChild("PullUpBarCFrame"))
				local offset = Cfg.PullUpBarConfig and Cfg.PullUpBarConfig.RANGE_RING_HEIGHT_OFFSET
				return p and offset and Vector3.new(p.X, p.Y + offset + rise(), p.Z)
			end,
			["Lane Upgrade"] = function()
				local plot = ownPlot()
				local plate = plot and plot:FindFirstChild("ClientPullUpBarSetup")
				plate = plate and plate:FindFirstChild("RockUpgradePad")
				plate = plate and plate:FindFirstChild("Plate")
				local p = positionOf(plate)
				return p and p + Vector3.new(0, rise(), 0)
			end,
		}

		local tween, moveToken = nil, 0
		local marker = nil

		local function stopMovement()
			moveToken = moveToken + 1
			if tween then
				tween:Cancel()
				tween:Destroy()
				tween = nil
			end
			local _, hum, root = getCharacter()
			if hum then pcall(function() hum:MoveTo(root.Position) end) end
		end
		onCleanup(stopMovement)

		local function flat(a, b)
			return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
		end

		local function onThrowPad(point)
			local pad = throwPad()
			if not pad then return false end
			local rel = pad.CFrame:PointToObjectSpace(point)
			return math.abs(rel.X) <= pad.Size.X / 2 and math.abs(rel.Z) <= pad.Size.Z / 2
		end

		local function walk(target, alive, arrive, token)
			local _, hum, root = getCharacter()
			if not hum then return false end
			local points = {target}
			if State.flags.Pathfinding then
				pcall(function()
					local path = Pathfinding:CreatePath()
					path:ComputeAsync(root.Position, target)
					if path.Status == Enum.PathStatus.Success then
						points = {}
						for _, w in ipairs(path:GetWaypoints()) do points[#points + 1] = w.Position end
						points[#points + 1] = target
					end
				end)
			end
			local limit, issued, index = os.clock() + State.num.timeout, 0, 1
			while alive() and token == moveToken and os.clock() < limit do
				local point = points[index]
				if flat(root.Position, target) <= arrive then return true end
				if flat(root.Position, point) <= math.max(arrive, 3) and index < #points then
					index = index + 1
					issued = 0
				elseif os.clock() - issued > 1.5 then
					hum:MoveTo(points[index])
					issued = os.clock()
				end
				task.wait(0.1)
			end
			return false
		end

		local function glide(target, alive, token)
			local _, hum, root = getCharacter()
			if not hum then return false end
			local speed = math.max(hum.WalkSpeed, 1)
			local duration = (target - root.Position).Magnitude / (speed * State.num.tween)
			if tween then tween:Cancel() tween:Destroy() end
			tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(target) * root.CFrame.Rotation})
			tween:Play()
			local finished = sleep(duration, function() return alive() and token == moveToken end)
			if tween then
				tween:Cancel()
				tween:Destroy()
				tween = nil
			end
			return finished
		end

		local function moveTo(target, alive, options)
			options = options or {}
			local _, _, root = getCharacter()
			if not root or not target then return false end
			moveToken = moveToken + 1
			local token = moveToken
			local arrive = options.arrive or State.num.arrive
			local method = options.method or State.sel.method
			if onThrowPad(root.Position) then method = "Teleport" end
			if flat(root.Position, target) <= arrive and math.abs(root.Position.Y - target.Y) < 8 then return true end
			if method == "Click To Move" then
				if walk(target, alive, arrive, token) then return true end
				if not alive() or token ~= moveToken then return false end
				method = "Tween"
			end
			local done = true
			if method == "Teleport" then
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = CFrame.new(target) * root.CFrame.Rotation
			else
				done = glide(target, alive, token)
			end
			return done and sleep(PostMoveDelay, alive)
		end

		local origin = nil

		local function submit(job)
			if Handle.Unloaded then return false end
			if job.owner ~= "Manual" and current and current.owner == job.owner and current.target == job.target and not current.cancel then return false end
			for i, q in ipairs(queue) do
				if q.owner == job.owner then
					if job.owner == "Manual" then
						queue[i] = job
						job.t = os.clock()
						return true
					end
					if q.target == job.target then return false end
				end
			end
			job.t = os.clock()
			queue[#queue + 1] = job
			if job.target == "Click" and current and (current.priority == 1 or current.target == "Click") then
				current.requeue = current.priority == 1 and not current.requeued
				current.cancel = true
				stopMovement()
			end
			return true
		end

		local flags = State.flags
		local chain = {AutoShoot = true, AutoTrain = true, AutoBuyEgg = true, AutoEquipEgg = true, AutoLane = true, AutoBase = true, AutoRebirth = true, AutoBest = true}

		local function isEnabled(name)
			return flags[name] == true or (flags.AutoProgress == true and chain[name] == true)
		end

		local function prune()
			for i = #queue, 1, -1 do
				local job = queue[i]
				if job.flag and not isEnabled(job.flag) then table.remove(queue, i) end
			end
		end

		local function movingEnabled()
			return isEnabled("AutoShoot") or isEnabled("AutoTrain") or isEnabled("AutoLane")
		end

		local function runJob(job)
			current = job
			State.action = job.target
			local _, hum = getCharacter()
			if not hum then current = nil return end
			if job.priority == 1 and job.moves and not origin then
				local _, _, root = getCharacter()
				origin = root.Position
			end
			local limit = os.clock() + JobTimeout
			local function alive()
				return not job.cancel and not Handle.Unloaded and os.clock() < limit and hum.Health > 0 and LP.Character == hum.Parent
			end
			local done = false
			task.spawn(function()
				local ok, err = pcall(job.run, alive)
				if not ok then warn("[SRFA] job " .. job.target .. ": " .. tostring(err)) end
				done = true
			end)
			while not done and alive() do task.wait(0.1) end
			if not done then
				job.cancel = true
				stopMovement()
			end
			current = nil
			State.action = "None"
			if job.requeue and not Handle.Unloaded then
				job.cancel, job.requeue, job.requeued = false, false, true
				queue[#queue + 1] = job
			end
		end

		setLoop("Sequencer", yes, every(0.2), function()
			prune()
			local best, bestScore
			for i, job in ipairs(queue) do
				local score = job.priority
				if score == 1 then score = math.min(2, 1 + (os.clock() - job.t) / 30) end
				if not bestScore or score > bestScore or (score == bestScore and job.t < queue[best].t) then
					best, bestScore = i, score
				end
			end
			if best then
				runJob(table.remove(queue, best))
				task.wait(ActionDelay)
			elseif origin and not movingEnabled() then
				local back = origin
				origin = nil
				moveTo(back, function() return not Handle.Unloaded and #queue == 0 end)
			end
		end)

		track(LP.CharacterAdded:Connect(function()
			origin = nil
			if current then current.cancel = true end
		end))

		local attempts, paused = {}, {}

		local function result(key, success)
			if success then
				attempts[key] = 0
				return
			end
			attempts[key] = (attempts[key] or 0) + 1
			if attempts[key] >= MaxStepAttempts then
				paused[key] = true
				notify(key .. " paused: no confirmed change. Toggle off and on to retry.")
			end
		end

		local food = {status = nil, read = 0}

		local function ownedInfo()
			local owned, top = {}, 0
			local foods = Cfg.FoodConfig and Cfg.FoodConfig.Foods
			if not food.status or not foods then return nil end
			for _, name in ipairs(food.status.Owned or {}) do owned[name] = true end
			local bestName = nil
			for _, f in ipairs(foods) do
				if owned[f.Name] and f.Index > top then top, bestName = f.Index, f.Name end
			end
			return owned, top, bestName
		end

		local function nextFood()
			local owned, top = ownedInfo()
			if not owned then return nil end
			local pick
			for _, f in ipairs(Cfg.FoodConfig.Foods) do
				if f.Index > top and not owned[f.Name] and f.Price <= cash() then
					if not pick or f.Index > pick.Index then pick = f end
				end
			end
			return pick
		end

		setLoop("FoodStatus", function() return isEnabled("AutoBuyEgg") or isEnabled("AutoEquipEgg") end, every(5), function()
			if os.clock() - food.read >= 15 then
				local ok, status = fire("FoodStatus")
				if ok and type(status) == "table" then food.status, food.read = status, os.clock() end
			end
		end)

		local function nextLane()
			local lanes, steps = Cfg.PullUpBarConfig, Cfg.LaneStepsConfig
			local lane = pd("PullUpBarLevel")
			if not lanes or not steps or not lane then return nil end
			local step = pd("LaneStep") or 0
			if lane >= 1 and step < steps.CountFor(lane, pd("LaneStepFrom")) then
				local info = steps.Next(lane, step)
				if info then return {cost = info.Cost, label = "Lane step"} end
			end
			if lane >= lanes.TopLane() then return nil end
			local target = lanes.Levels[lane + 1]
			if not target or not target.UpgradeCost then return nil end
			return {cost = target.UpgradeCost, level = lanes.LockLevel(lane + 1, pd("Level") or 1), label = tostring(target.Rock) .. " lane"}
		end

		local function nextBase()
			local data = Cfg.BaseUpgradesConfig
			local level = pd("BaseLevel") or 1
			if not data or level >= data.MAX_LEVEL then return nil end
			local entry = data.Levels[level + 1]
			return entry and entry.UpgradeCost
		end

		local function nextRebirth()
			local data = Cfg.RebirthConfig
			local count = pd("Rebirths")
			if not data or not count then return nil end
			return data.GetNext(count)
		end

		local function shootBlocked()
			local lock = Cfg.ShootLockConfig
			if not lock or not lock.Blocked then return false end
			local ok, blocked = pcall(lock.Blocked, LP)
			return ok and blocked and true or false
		end

		local function shootReady()
			return ready("Throw") and remotes.Finish ~= nil and throwPad() ~= nil and pd("Power") ~= nil and not shootBlocked()
		end

		local function stopTraining(alive)
			if pd("OnPullUpBar") then
				fireWhenReady("Stop", alive)
				waitFor(function() return not pd("OnPullUpBar") end, 4, alive)
				sleep(1, alive)
			end
		end

		local function shoot(alive)
			stopTraining(alive)
			local position = places["Throw Pad"]()
			if not moveTo(position, alive, {method = "Teleport", arrive = 2}) or not alive() then return end
			local power = pd("Power") or 0
			local choice = tonumber(pd("PowerChoice"))
			if choice and choice > 0 and choice < power then power = math.floor(choice + 0.5) end
			local ok, data = fire("Throw", State.sel.section, power, false)
			if ok and data then
				result("Shooting", true)
				sleep(FinishWait, alive)
				if not Handle.Unloaded then fire("Finish", "Base") end
			elseif data ~= "rate" then
				result("Shooting", false)
			end
		end

		local function train(alive)
			if not moveTo(places["Training Bar"](), alive, {arrive = 3}) then return end
			result("Training", waitFor(function() return pd("OnPullUpBar") == true end, StallTimeout, alive))
		end

		local function buyFood(alive)
			local pick = nextFood()
			if not pick then return end
			local ok, status = fireWhenReady("Food", alive, pick.Name)
			if ok and type(status) == "table" then food.status, food.read = status, os.clock() end
			local owned = ownedInfo()
			result("Egg buying", owned ~= nil and owned[pick.Name] == true)
		end

		local function equipFood(alive)
			local _, _, bestName = ownedInfo()
			if not bestName then return end
			local ok, status = fireWhenReady("Equip", alive, bestName)
			if ok and type(status) == "table" then food.status = status end
			result("Egg equip", food.status.Equipped == bestName)
		end

		local function upgradeLane(alive)
			if not moveTo(places["Lane Upgrade"](), alive) then return end
			local info = nextLane()
			if not info or info.level or info.cost > cash() then return end
			local lane, step = pd("PullUpBarLevel"), pd("LaneStep")
			fireWhenReady("Lane", alive)
			result("Lane upgrade", waitFor(function() return pd("PullUpBarLevel") ~= lane or pd("LaneStep") ~= step end, 5, alive))
		end

		local function upgradeBase(alive)
			local cost = nextBase()
			if not cost or cost > cash() then return end
			local level = pd("BaseLevel")
			fireWhenReady("Base", alive)
			result("Base upgrade", waitFor(function() return pd("BaseLevel") ~= level end, 5, alive))
		end

		local function rebirth(alive)
			local info = nextRebirth()
			if not info or (pd("Level") or 0) < info.LevelRequired then return end
			local count = pd("Rebirths")
			fireWhenReady("Rebirth", alive)
			result("Rebirth", waitFor(function() return pd("Rebirths") ~= count end, 5, alive))
		end

		local Actions = {
			{flag = "AutoShoot", name = "Shooting", moves = true, run = shoot, can = shootReady},
			{flag = "AutoTrain", name = "Training", moves = true, run = train, can = function()
				return (pd("PullUpBarLevel") or 0) >= 1 and pd("OnPullUpBar") == false and places["Training Bar"]() ~= nil
					and not (isEnabled("AutoShoot") and not paused.Shooting and shootReady())
			end},
			{flag = "AutoBuyEgg", name = "Egg buying", run = buyFood, can = function() return nextFood() ~= nil and remotes.Food ~= nil end},
			{flag = "AutoEquipEgg", name = "Egg equip", run = equipFood, can = function()
				local _, _, bestName = ownedInfo()
				return bestName ~= nil and food.status.Equipped ~= bestName and remotes.Equip ~= nil
			end},
			{flag = "AutoLane", name = "Lane upgrade", moves = true, run = upgradeLane, can = function()
				local info = nextLane()
				return info ~= nil and not info.level and info.cost <= cash() and remotes.Lane ~= nil and places["Lane Upgrade"]() ~= nil
			end},
			{flag = "AutoBase", name = "Base upgrade", run = upgradeBase, can = function()
				local cost = nextBase()
				return cost ~= nil and cost <= cash() and remotes.Base ~= nil
			end},
			{flag = "AutoRebirth", name = "Rebirth", run = rebirth, can = function()
				local info = nextRebirth()
				return info ~= nil and (pd("Level") or 0) >= info.LevelRequired and remotes.Rebirth ~= nil
			end},
			{flag = "AutoBest", name = "Equip best", run = function(alive) fireWhenReady("Best", alive) end, can = function() return ready("Best") and os.clock() - (lastFire.Best or -1e9) >= 60 end},
		}

		setLoop("Orchestrator", yes, every(0.35), function()
			for _, a in ipairs(Actions) do
				if isEnabled(a.flag) and not paused[a.name] and getCharacter() and a.can() then
					submit({owner = a.flag, flag = a.flag, target = a.name, priority = 1, moves = a.moves, run = a.run})
				end
			end
		end)

		setLoop("Boost", function() return flags.AutoBoost end, every(0.5), function()
			if pd("OnPullUpBar") == true and pd("PullUpBarX2Active") == false then fire("Boost") end
		end)

		local function statusOf(key)
			local ok, data = fire(key)
			if ok and type(data) == "table" then return data end
			return nil
		end

		local claimers = {
			function()
				local s = statusOf("DailyStatus")
				if s and s.CanClaim == true and s.Day then fire("Daily", s.Day) end
			end,
			function()
				local data = Cfg.PlaytimeRewardsConfig
				local s = data and statusOf("PlayStatus")
				if s and s.StartedAt then
					local claimed = {}
					for _, tier in pairs(s.ClaimedTiers or {}) do claimed[tier] = true end
					for i, tier in ipairs(data.Tiers) do
						if not claimed[i] and WS:GetServerTimeNow() - s.StartedAt >= tier.Minutes * 60 then
							fire("Play", i)
							break
						end
					end
				end
			end,
			function()
				local s = statusOf("GiftStatus")
				for i, t in pairs(s and s.Tiers or {}) do
					if (t.Limit or 0) > (t.Used or 0) and (t.RemainingSeconds or 1) <= 0 then
						fire("Gift", i)
						break
					end
				end
			end,
			function()
				local s = statusOf("OfflineStatus")
				if s and s.Cash then fire("Offline") end
			end,
			function()
				if (tonumber(pd("UnclaimedIndexRewards")) or 0) > 0 then fire("Index") end
			end,
			function()
				local day = WS:GetAttribute("AdventToday")
				local data = Cfg.AdventConfig
				if data and type(day) == "number" and day >= 1 and day <= data.DAYS
					and WS:GetAttribute("AdventLive") ~= false and LP:GetAttribute("AdventTodayClaimed") ~= true then
					fire("Advent", day)
				end
			end,
		}

		setLoop("Claims", function() return flags.AutoClaim end, every(15), function()
			for _, claim in ipairs(claimers) do
				if flags.AutoClaim and not Handle.Unloaded then
					pcall(claim)
					task.wait(0.5)
				end
			end
		end)

		local cutChanged = false
		local skipCount = 0
		setLoop("AnimationSkip", yes, every(0.3), function()
			local off = pd("FastCutscenesOff")
			if State.anim.cutscene then
				if off == true and fire("Cutscenes", false) then
					cutChanged = true
					skipCount = skipCount + 1
				end
			elseif cutChanged and off == false then
				if fire("Cutscenes", true) then cutChanged = false end
			elseif cutChanged and off == true then
				cutChanged = false
			end
		end)
		onCleanup(function()
			if cutChanged and remotes.Cutscenes then
				pcall(function() remotes.Cutscenes:FireServer(true) end)
				cutChanged = false
			end
		end)

		local originals = setmetatable({}, {__mode = "k"})
		local powerQueue, powerWas = {}, {}
		local quality, fpsOriginal, fpsApplied, renderOff = nil, nil, "Default", false
		local savers = {Particles = 1, Effects = 2, Quality = 3, Freeze = 4}

		local function saving(name)
			return State.power[name] == true or (State.power.All == true and savers[name] ~= nil)
		end

		local function change(inst, prop, value, saver)
			local record = originals[inst]
			if not record then
				record = {saver = saver, prop = prop, value = inst[prop]}
				originals[inst] = record
			end
			inst[prop] = value
		end

		local function isParticle(d)
			return d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")
		end

		local function queueDisable(d, saver)
			powerQueue[#powerQueue + 1] = {d, saver}
		end

		local function considerParticle(d)
			if saving("Particles") and isParticle(d) and not (LP.Character and d:IsDescendantOf(LP.Character)) and d ~= marker then
				queueDisable(d, "Particles")
			end
		end
		local function considerEffect(d)
			if saving("Effects") and d:IsA("PostEffect") then queueDisable(d, "Effects") end
		end

		track(WS.DescendantAdded:Connect(considerParticle))
		track(Lighting.DescendantAdded:Connect(considerEffect))
		if WS.CurrentCamera then track(WS.CurrentCamera.DescendantAdded:Connect(considerEffect)) end

		local function restoreSaver(saver)
			for inst, record in pairs(originals) do
				if record.saver == saver then powerQueue[#powerQueue + 1] = {inst, saver} end
			end
		end

		local function restoreOne(inst)
			local record = originals[inst]
			if not record then return end
			pcall(function()
				if record.prop == "Speed" then inst:AdjustSpeed(record.value) else inst[record.prop] = record.value end
			end)
			originals[inst] = nil
		end

		local function setQuality(on)
			pcall(function()
				local rendering = settings().Rendering
				if on then
					if quality == nil then quality = rendering.QualityLevel end
					rendering.QualityLevel = Enum.QualityLevel.Level01
				elseif quality ~= nil then
					rendering.QualityLevel = quality
					quality = nil
				end
			end)
		end

		local function setRender(off)
			if off == renderOff then return end
			renderOff = off
			pcall(function() RunService:Set3dRenderingEnabled(not off) end)
		end

		local fpsSupported = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"

		local function setFps(choice)
			if not fpsSupported or choice == fpsApplied then return end
			pcall(function()
				if fpsOriginal == nil then fpsOriginal = getfpscap() end
				setfpscap(choice == "Default" and fpsOriginal or tonumber(choice))
				fpsApplied = choice
			end)
		end

		setLoop("PowerSaver", yes, every(0.5), function()
			for name in pairs(savers) do
				local on = saving(name)
				if on ~= (powerWas[name] == true) then
					powerWas[name] = on
					if name == "Quality" then setQuality(on) end
					if not on then
						restoreSaver(name)
					elseif name == "Particles" then
						for _, d in ipairs(WS:GetDescendants()) do considerParticle(d) end
					elseif name == "Effects" then
						for _, d in ipairs(Lighting:GetDescendants()) do considerEffect(d) end
						if WS.CurrentCamera then
							for _, d in ipairs(WS.CurrentCamera:GetDescendants()) do considerEffect(d) end
						end
						change(Lighting, "GlobalShadows", false, "Effects")
					end
				end
			end
			if saving("Freeze") then
				for _, player in ipairs(Players:GetPlayers()) do
					local hum = player ~= LP and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
					local animator = hum and hum:FindFirstChildOfClass("Animator")
					if animator then
						for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
							if t.Speed ~= 0 then
								if not originals[t] then originals[t] = {saver = "Freeze", prop = "Speed", value = t.Speed} end
								pcall(function() t:AdjustSpeed(0) end)
							end
						end
					end
				end
			end
			local count = math.min(#powerQueue, PowerStepCap)
			for _ = 1, count do
				local item = table.remove(powerQueue)
				if saving(item[2]) then
					pcall(change, item[1], "Enabled", false, item[2])
				else
					restoreOne(item[1])
				end
			end
			setRender(State.power.Render == true)
			setFps(State.sel.fps)
		end)

		onCleanup(function()
			setRender(false)
			setFps("Default")
			setQuality(false)
			for inst in pairs(originals) do restoreOne(inst) end
			table.clear(powerQueue)
		end)

		local function tab(name)
			local t = W:CreateTab(name)
			Handle.Tabs[#Handle.Tabs + 1] = t
			Handle.Tab = Handle.Tab or t
			return t
		end

		local automationToggles, toggles = {}, {}

		local function automation(t, label, key, default, description)
			local obj = t:CreateToggle({Name = label, Flag = "SRFA_" .. key, CurrentValue = default or false, Description = description, Callback = function(v)
				flags[key] = v and true or false
				if not v then
					prune()
					for _, a in ipairs(Actions) do
						if a.flag == key or key == "AutoProgress" then
							attempts[a.name], paused[a.name] = 0, false
						end
					end
				end
			end})
			automationToggles[#automationToggles + 1] = obj
			toggles[key] = obj
			return obj
		end

		local function plainToggle(t, label, store, key, default, description)
			local obj = t:CreateToggle({Name = label, Flag = "SRFA_" .. key, CurrentValue = default or false, Description = description, Callback = function(v)
				store[key] = v and true or false
			end})
			return obj
		end

		local function dropdown(t, label, key, options, store, field, map)
			local obj = t:CreateDropdown({Name = label, Options = options, CurrentOption = options[1], Flag = "SRFA_" .. key, Callback = function(v)
				if table.find(options, v) then store[field] = map and map[v] or v end
			end})
			local saved = obj.State and obj.State()
			if table.find(options, saved) then
				store[field] = map and map[saved] or saved
			elseif obj.Set then
				obj:Set(options[1])
			end
			return obj
		end

		local function paragraph(t, title)
			local _, _, _, controller = t:CreateParagraph({Title = title, Content = "No data", NoTranslate = true})
			return controller
		end

		local function button(t, label, interact, fn, description)
			local last = 0
			t:CreateButton({Name = label, Interact = interact, Description = description, Callback = function()
				if Handle.Unloaded or os.clock() - last < 1 then return end
				last = os.clock()
				fn()
			end})
		end

		local function manualJob(target, run, priority)
			submit({owner = "Manual", target = target, priority = priority or 3, run = run})
		end

		local ui = {}

		local function buildStats()
			local t = tab("Statistics")
			ui.leader = paragraph(t, "Leaderstats")
			ui.attr = paragraph(t, "Player Attributes")
		end

		local function buildFarm()
			local t = tab("Auto Farm")
			t:CreateSection("Master")
			automation(t, "Auto Progress", "AutoProgress")
			t:CreateSection("Shooting")
			automation(t, "Auto Shoot", "AutoShoot")
			dropdown(t, "Shot Timing", "Timing", {"Perfect", "Amazing", "Great", "Good"}, State.sel, "section", ratings)
			automation(t, "Auto Equip Best Animals", "AutoBest")

			local tr = tab("Training")
			tr:CreateSection("Rock Lane")
			automation(tr, "Auto Train", "AutoTrain")
			automation(tr, "Auto Collect x2 Boost", "AutoBoost")
			automation(tr, "Auto Upgrade Lane", "AutoLane")

			local r = tab("Rebirth and Progress")
			r:CreateSection("Rebirth")
			automation(r, "Auto Rebirth", "AutoRebirth")
			ui.goal = paragraph(r, "Next Goal")

			local s = tab("Shop and Eggs")
			s:CreateSection("Blaster Eggs")
			automation(s, "Auto Buy Egg", "AutoBuyEgg")
			automation(s, "Auto Equip Best Egg", "AutoEquipEgg")
			automation(s, "Auto Upgrade Base", "AutoBase")
			s:CreateSection("Auto Sell")
			local rarities = {"Off"}
			for _, name in ipairs(Cfg.AutoSellConfig and Cfg.AutoSellConfig.RARITIES or {}) do rarities[#rarities + 1] = name end
			dropdown(s, "Auto Sell Rarity", "AutoSell", rarities, State.sel, "autoSell")
			button(s, "Apply Auto Sell", "Apply", function()
				local choice = State.sel.autoSell
				local function run()
					manualJob("Auto sell", function(alive)
						fireWhenReady("AutoSell", alive, choice == "Off" and "" or choice)
					end)
				end
				if choice == "Off" then
					run()
				else
					N:ConfirmationAction({Title = "Auto Sell", Message = "New " .. choice .. " and lower animals may be sold.", ConfirmText = "Apply", CancelText = "Cancel", OnConfirm = run})
				end
			end, "Changes a server setting")
		end

		local function buildRace()
			local Players = game:GetService("Players")
			local GuiService = game:GetService("GuiService")
			local RunService = game:GetService("RunService")
			local LP = Players.LocalPlayer

			local R = State.race
			local OUTSIDE = Vector3.new(867, 15, -250)
			local INSIDE = Vector3.new(857, 15, -306)
			local status, races, shown = "Idle", 0, nil

			local chargeStart = os.clock()
			track(LP:GetAttributeChangedSignal("RaceCharging"):Connect(function()
				if LP:GetAttribute("RaceCharging") == true then chargeStart = os.clock() end
			end))

			local canClick = typeof(mousemoveabs) == "function"
				and (typeof(mouse1click) == "function" or (typeof(mouse1press) == "function" and typeof(mouse1release) == "function"))

			local function focused()
				local check = (typeof(isrbxactive) == "function" and isrbxactive) or (typeof(iswindowactive) == "function" and iswindowactive)
				if not check then return true end
				return check() == true
			end

			local busy = false
			local function cursorClick(point)
				if not canClick or busy or Handle.Unloaded or not point or not focused() then return false end
				busy = true
				local ok = pcall(function()
					mousemoveabs(math.floor(point.X), math.floor(point.Y))
					task.wait()
					if typeof(mouse1click) == "function" then
						mouse1click()
					else
						mouse1press()
						task.wait(0.03)
						mouse1release()
					end
				end)
				busy = false
				return ok
			end

			local function screen(name)
				local pg = LP:FindFirstChildOfClass("PlayerGui")
				local g = pg and pg:FindFirstChild(name)
				if g and g.Enabled then return g end
				return nil
			end

			local function find(root, ...)
				for _, part in ipairs({...}) do
					root = root and root:FindFirstChild(part)
				end
				return root
			end

			local function visible(obj)
				while obj and obj:IsA("GuiObject") do
					if not obj.Visible then return false end
					obj = obj.Parent
				end
				return obj ~= nil
			end

			local function center(obj)
				if not obj or not obj:IsA("GuiObject") or not visible(obj) then return nil end
				local p = obj.AbsolutePosition + obj.AbsoluteSize / 2
				local layer = obj:FindFirstAncestorOfClass("ScreenGui")
				if layer and not layer.IgnoreGuiInset then p = p + GuiService:GetGuiInset() end
				return p
			end

			local function emptyPoint()
				local camera = workspace.CurrentCamera
				if not camera then return nil end
				local size = camera.ViewportSize
				return Vector2.new(size.X * 0.5, size.Y * 0.62)
			end

			local function inRace()
				return LP:GetAttribute("RaceScreenActive") == true or LP:GetAttribute("RaceCharging") == true or LP:GetAttribute("Racing") == true
			end

			local function walk(target, limit, stop)
				local started, issued = os.clock(), 0
				while flags.AutoRace and not Handle.Unloaded and os.clock() - started < limit do
					local _, hum, root = getCharacter()
					if not hum then return false end
					if stop and stop() then return true end
					if ((root.Position - target) * Vector3.new(1, 0, 1)).Magnitude < 3 then return true end
					if os.clock() - issued > 1 then
						hum:MoveTo(Vector3.new(target.X, root.Position.Y, target.Z))
						issued = os.clock()
					end
					task.wait(0.1)
				end
				return false
			end

			local function enterRace()
				status = "Menuju race zone"
				local _, _, root = getCharacter()
				if not root then return end
				if root.Position.Z < OUTSIDE.Z - 25 and not walk(OUTSIDE, 15, inRace) then return end
				if inRace() then return end
				if walk(INSIDE, 15, inRace) then
					local started = os.clock()
					while flags.AutoRace and not inRace() and os.clock() - started < 4 do task.wait(0.2) end
				end
				if flags.AutoRace and not inRace() then
					status = "Race tidak mulai, coba lagi"
					walk(OUTSIDE, 15, inRace)
				end
			end

			local function charge()
				status = "Charging"
				local started = chargeStart
				local point = center(find(screen("RaceCharge"), "Meter")) or emptyPoint()
				if not canClick or not point then return end
				if focused() then pcall(mousemoveabs, math.floor(point.X), math.floor(point.Y)) end
				while LP:GetAttribute("RaceCharging") == true and os.clock() - started < R.chargeAt do
					RunService.Heartbeat:Wait()
				end
				if flags.AutoRace and LP:GetAttribute("RaceCharging") == true then
					cursorClick(point)
					task.wait(0.5)
					local rating = find(screen("RaceCharge"), "Rating")
					if rating and rating:IsA("TextLabel") and rating.Text ~= "" then
						notify("Hasil charge: " .. rating.Text .. " (klik di " .. string.format("%.2f", R.chargeAt) .. "s)", "Auto Race")
					end
				end
				while flags.AutoRace and LP:GetAttribute("RaceCharging") == true and os.clock() - started < 10 do task.wait(0.1) end
			end

			local lastAuto, wasRacing = 0, false
			local function runStep()
				status = "Racing"
				if screen("ShotSkipGui") or screen("RaceHatch") then return end
				local gauge = screen("RaceGui")
				if not gauge then return end
				if R.gameAuto and LP:GetAttribute("RaceAutoActive") ~= true then
					if os.clock() - lastAuto > 2 then
						local point = center(find(gauge, "Gauge", "AutoRun"))
						if point and cursorClick(point) then lastAuto = os.clock() end
					end
				elseif R.tap then
					cursorClick(emptyPoint())
					task.wait(R.tapRate)
				end
			end

			local function skipPoint()
				local shot = screen("ShotSkipGui")
				if shot then
					return center(find(shot, "Hint")) or emptyPoint()
				end
				local hatch = screen("RaceHatch")
				if hatch then
					local label = find(hatch, "Skip")
					if label and visible(label) then
						return center(label) or emptyPoint()
					end
				end
				return nil
			end

			local t = tab("Auto Race")
			t:CreateSection("Race")
			automation(t, "Auto Race", "AutoRace")
			plainToggle(t, "Skip Animasi Race", R, "skip", true)
			plainToggle(t, "Pakai AutoRun Bawaan Game", R, "gameAuto", true)
			plainToggle(t, "Tap Cursor Saat Lari", R, "tap", false)
			for _, s in ipairs({
				{"Waktu Klik Charge", "chargeAt", 1.5, 3.5, 0.01},
				{"Jeda Tap", "tapRate", 0.05, 0.5, 0.01},
				{"Jeda Antar Race", "restart", 1, 10, 1},
			}) do
				t:CreateSlider({Name = s[1], Range = {s[3], s[4]}, Increment = s[5], CurrentValue = R[s[2]], Suffix = "s", Flag = "SRFA_Race_" .. s[2], Callback = function(v)
					R[s[2]] = v
				end})
			end
			local info = paragraph(t, "Race Status")
			if not canClick then notify("Executor tidak punya mousemoveabs/mouse1click", "Auto Race") end

			setLoop("RaceRun", yes, every(0.05), function()
				if not flags.AutoRace then
					status, wasRacing = "Idle", false
					return
				end
				if LP:GetAttribute("RaceCharging") == true then
					wasRacing = true
					charge()
				elseif inRace() then
					wasRacing = true
					runStep()
				else
					if wasRacing then
						wasRacing = false
						races = races + 1
						status = "Jeda antar race"
						task.wait(R.restart)
					end
					if flags.AutoRace and not Handle.Unloaded then enterRace() end
				end
			end)

			setLoop("RaceSkip", function() return R.skip end, every(0.3), function()
				local point = skipPoint()
				if point then cursorClick(point) end
			end)

			setLoop("RaceStatus", yes, every(0.5), function()
				local text = "Status: " .. status .. "\nRace selesai: " .. races .. "\nCursor klik: " .. (canClick and "tersedia" or "tidak didukung executor")
				if text ~= shown then
					shown = text
					info:SetContent(text)
				end
			end)
		end

		local function buildAnimations()
			local t = tab("Animations")
			t:CreateSection("Game Animations")
			local cut = plainToggle(t, "Skip Cutscenes", State.anim, "cutscene", false, "Uses the game setting")
			ui.anim = paragraph(t, "Animation Status")
			t:CreateSection("Power Saver")
			local list = {
				{"Battery Saver (All)", "All"},
				{"Disable Particles And Trails", "Particles"},
				{"Disable Post Effects And Shadows", "Effects"},
				{"Lowest Graphics Quality", "Quality"},
				{"Freeze Other Players Animations", "Freeze"},
				{"Pause 3D Rendering", "Render", "Blank screen, saves most power"},
			}
			local objects = {cut}
			for _, item in ipairs(list) do
				objects[#objects + 1] = plainToggle(t, item[1], State.power, item[2], false, item[3])
			end
			local fps = dropdown(t, "FPS Cap", "Fps", {"Default", "60", "30", "20", "15"}, State.sel, "fps")
			if not fpsSupported then notify("Executor lacks FPS cap") end
			ui.power = paragraph(t, "Power Saver Status")
			button(t, "Restore Animations", "Restore", function()
				for _, obj in ipairs(objects) do obj:Set(false) end
				fps:Set("Default")
				State.sel.fps = "Default"
			end)
		end

		local function buildSkip()
			local t = tab("Progress Skip")
			t:CreateSection("Rewards")
			automation(t, "Auto Claim Free Rewards", "AutoClaim", true)
			t:CreateSection("Tutorial")
			t:CreateToggle({Name = "Auto Tutorial", CurrentValue = false, Description = "Unverified: needs more data", Callback = function(v)
				if v then notify("Unverified: needs more data") end
			end})
			button(t, "Skip Tutorial", "Skip", function()
				if pd("TutorialCompleted") ~= false then
					notify("No active tutorial to skip")
					return
				end
				N:ConfirmationAction({Title = "Skip Tutorial", Message = "The remaining tutorial steps will not be played.", ConfirmText = "Skip", CancelText = "Cancel", OnConfirm = function()
					manualJob("Skip tutorial", function(alive)
						if pd("TutorialCompleted") == false then fireWhenReady("SkipTutorial", alive) end
					end, 2)
				end})
			end)
			ui.progress = paragraph(t, "Progress Status")
		end

		local function buildTeleport()
			local t = tab("Teleport")
			t:CreateSection("Movement")
			dropdown(t, "Movement Method", "Method", {"Click To Move", "Teleport", "Tween"}, State.sel, "method")
			dropdown(t, "Destination", "Dest", {"Throw Pad", "Training Bar", "Lane Upgrade"}, State.sel, "dest")
			button(t, "Move To Selected", "Move", function()
				local name = State.sel.dest
				manualJob("Move " .. name, function(alive)
					local position = places[name]()
					if position then moveTo(position, alive) else notify("No valid destination") end
				end)
			end)
			button(t, "Cancel Movement", "Cancel", function()
				for i = #queue, 1, -1 do
					if queue[i].owner == "Manual" then table.remove(queue, i) end
				end
				if current and current.owner == "Manual" then
					current.cancel = true
					stopMovement()
				end
				if marker then marker.Transparency = 1 end
			end)
			local click = false
			t:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(v)
				click = v and true or false
				if not click then
					for i = #queue, 1, -1 do
						if queue[i].target == "Click" then table.remove(queue, i) end
					end
				end
			end})
			plainToggle(t, "Show Destination Marker", flags, "Marker", true)
			plainToggle(t, "Use Pathfinding", flags, "Pathfinding", false)
			for _, s in ipairs({
				{"Tween Speed Multiplier", "tween", 0.25, 4, 0.05, "x"},
				{"Arrival Distance", "arrive", 2, 15, 1, " studs"},
				{"Move Timeout", "timeout", 5, 45, 1, "s"},
			}) do
				t:CreateSlider({Name = s[1], Range = {s[3], s[4]}, Increment = s[5], CurrentValue = State.num[s[2]], Suffix = s[6], Flag = "SRFA_" .. s[2], Callback = function(v)
					State.num[s[2]] = v
				end})
			end

			local lastInvalid, sequence = 0, 0
			local function choose(ray)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = {LP.Character, marker}
				local hit = WS:Raycast(ray.Origin, ray.Direction * 1000, params)
				if not hit or hit.Position.Y <= WS.FallenPartsDestroyHeight then
					if os.clock() - lastInvalid > 3 then
						lastInvalid = os.clock()
						notify("No valid destination")
					end
					return
				end
				local target = hit.Position + Vector3.new(0, rise(), 0)
				if flags.Marker then
					if not marker then
						marker = Instance.new("Part")
						marker.Name = "SRFA_Marker"
						marker.Anchored, marker.CanCollide, marker.CanQuery = true, false, false
						marker.Material = Enum.Material.Neon
						marker.Color = Color3.fromRGB(0, 220, 255)
						marker.Size = Vector3.new(1.5, 1.5, 1.5)
						marker.Parent = WS
					end
					marker.Position = hit.Position
					marker.Transparency = 0.2
				end
				sequence = sequence + 1
				local mine = sequence
				submit({owner = "Manual", target = "Click", priority = 3, run = function(alive)
					moveTo(target, alive)
					if marker and mine == sequence then marker.Transparency = 1 end
				end})
			end
			track(UIS.InputBegan:Connect(function(input, processed)
				if click and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 and WS.CurrentCamera then
					local m = UIS:GetMouseLocation()
					choose(WS.CurrentCamera:ViewportPointToRay(m.X, m.Y))
				end
			end))
			track(UIS.TouchTapInWorld:Connect(function(position, processed)
				if click and not processed and WS.CurrentCamera then
					choose(WS.CurrentCamera:ScreenPointToRay(position.X, position.Y))
				end
			end))
			onCleanup(function()
				click = false
				if marker then marker:Destroy() marker = nil end
			end)
		end

		local function buildUtils()
			local t = tab("Utils")
			t:CreateSection("Control")
			button(t, "Stop All Automation", "Stop", function()
				for _, obj in ipairs(automationToggles) do obj:Set(false) end
				for key in pairs(toggles) do flags[key] = false end
				table.clear(queue)
				if current then current.cancel = true end
				origin = nil
				stopMovement()
			end)
			button(t, "Unload Script", "Unload", function()
				N:ConfirmationAction({Title = "Unload", Message = "Stop and restore everything?", ConfirmText = "Unload", CancelText = "Cancel", OnConfirm = Handle.Unload})
			end)
		end

		for _, build in ipairs({buildStats, buildFarm, buildRace, buildAnimations, buildSkip, buildTeleport, buildUtils}) do
			local ok, err = pcall(build)
			if not ok then notify("Tab setup failed: " .. tostring(err)) end
		end

		local function commas(v)
			if type(v) ~= "number" then
				if type(v) == "table" or typeof(v) == "Instance" then return typeof(v) end
				return tostring(v)
			end
			if math.abs(v) >= 1e15 then return string.format("%.3g", v) end
			local sign, whole, frac = string.match(tostring(v), "^(%-?)(%d+)(.*)$")
			if not whole then return tostring(v) end
			whole = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
			return sign .. whole .. frac
		end

		local function lines(map)
			local keys = {}
			for k in pairs(map) do keys[#keys + 1] = k end
			table.sort(keys)
			for i, k in ipairs(keys) do keys[i] = k .. ": " .. commas(map[k]) end
			return #keys > 0 and table.concat(keys, "\n") or "No data"
		end

		local dirty, watched, folderConns = true, nil, {}
		local function mark() dirty = true end
		local function dropFolder()
			for _, c in ipairs(folderConns) do c:Disconnect() end
			table.clear(folderConns)
		end
		onCleanup(dropFolder)
		local function watch(folder)
			if folder == watched then return end
			dropFolder()
			watched = folder
			local function hook(v)
				if v:IsA("ValueBase") then folderConns[#folderConns + 1] = v.Changed:Connect(mark) end
				mark()
			end
			folderConns[#folderConns + 1] = folder.ChildAdded:Connect(hook)
			folderConns[#folderConns + 1] = folder.ChildRemoved:Connect(mark)
			for _, v in ipairs(folder:GetChildren()) do hook(v) end
		end
		track(LP.AttributeChanged:Connect(mark))
		track(LP.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then watch(child) end
		end))
		task.spawn(function()
			local folder = LP:WaitForChild("leaderstats", 10)
			if folder and not Handle.Unloaded then watch(folder) end
		end)

		setLoop("StatisticsRefresh", yes, every(0.7), function()
			if dirty and ui.leader and ui.attr then
				dirty = false
				local stats = {}
				if watched then
					for _, v in ipairs(watched:GetChildren()) do
						if v:IsA("ValueBase") then stats[v.Name] = v.Value end
					end
				end
				ui.leader:SetContent(lines(stats))
				ui.attr:SetContent(lines(LP:GetAttributes()))
			end
		end)

		local shown = {}
		local function show(key, text)
			if ui[key] and shown[key] ~= text then
				shown[key] = text
				ui[key]:SetContent(text)
			end
		end

		setLoop("Status", yes, every(1), function()
			local info, level = nextRebirth(), pd("Level") or 0
			local goal = "No data"
			if info then
				goal = "Rebirth at level " .. commas(info.LevelRequired) .. "\nCurrent: " .. commas(level) .. "\nRemaining: " .. commas(math.max(0, info.LevelRequired - level))
			elseif pd("Rebirths") then
				goal = "Rebirths maxed"
			end
			local lane = nextLane()
			if lane then
				goal = goal .. "\n" .. lane.label .. ": $" .. commas(lane.cost)
				if lane.level then goal = goal .. " (needs level " .. commas(lane.level) .. ")" end
			end
			show("goal", goal)
			local tutorial = pd("TutorialCompleted")
			show("progress", "Tutorial: " .. (tutorial == true and "Completed" or tutorial == false and "Active, skip offered by the game" or "No data") .. "\nCurrent action: " .. State.action)
			show("anim", "Cutscene skip: " .. (State.anim.cutscene and "On" or "Off") .. "\nSetting changes: " .. skipCount)
			local active = {}
			for name in pairs(savers) do
				if saving(name) then active[#active + 1] = name end
			end
			if State.power.Render then active[#active + 1] = "Render" end
			local disabled = 0
			for _, record in pairs(originals) do
				if record.prop == "Enabled" then disabled = disabled + 1 end
			end
			table.sort(active)
			show("power", "Active: " .. (#active > 0 and table.concat(active, ", ") or "None") .. "\nInstances disabled: " .. disabled .. "\nFPS cap: " .. fpsApplied)
		end)

		if toggles.AutoClaim then pcall(function() toggles.AutoClaim:Set(true) end) end
	end

	local ok, err = pcall(setup)
	if not ok then notify("Setup failed: " .. tostring(err)) end

	return Handle
end

return Framework