local Framework = {}

function Framework.AddScript(Window, Gui)
	local S = {Players = game:GetService("Players"), ReplicatedStorage = game:GetService("ReplicatedStorage"), RunService = game:GetService("RunService"), UserInputService = game:GetService("UserInputService"), TweenService = game:GetService("TweenService"), PathfindingService = game:GetService("PathfindingService"), Lighting = game:GetService("Lighting")}
	S.Workspace = workspace
	S.LP = S.Players.LocalPlayer
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false, Unload = nil}
	local Ctx = {cleanups = {}, conns = {}, gen = {}, gate = {}, attempts = {}, scalar = {}, once = {}, debounce = {}, loops = {}, statusFns = {}, defaultOn = {}, original = setmetatable({}, {__mode = "k"}), ui = {toggles = {}, paras = {}, buttons = {}, drops = {}, sliders = {}}, guard = "DC_Framework_Unload", rr = 0, climbAt = nil, climbs = 0, slides = 0, idleAt = nil, boostAt = 0, lastPets = nil, inGroup = nil, groupAsked = false}
	local Const = {ActionDelay = 0.1, PostMoveDelay = 0.1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, BlacklistTime = 30, MaxStepAttempts = 2, PowerStepCap = 150, IntervalCap = 30}
	local FarmState = {flags = {}, AnimSkip = {}, PowerSaver = {Master = false, Particles = false, PostEffects = false, LowQuality = false, FreezePlayers = false, Pause3D = false, fps = "Default"}, options = {method = "Teleport", marker = true, pathfinding = false, tweenMult = 1, arrival = 3, moveTimeout = 15, coinMethod = "Teleport", slideWhen = "Stamina Empty"}, blocked = {}, blocks = {}, action = "Idle", clickMove = false, entity = nil, egg = 1}
	local Actions, Remotes, Schema, Live, Data, Lines, Build, snapshot, chainAllowed = {}, {}, {}, {}, nil, {}, {}, nil, nil
	local Order = {"AutoTutorial", "AutoCoin", "AutoCar", "AutoEgg"}
	local manualRun

	function Handle.Unload()
		if Ctx.done then
			return
		end
		Ctx.done = true
		Handle.Unloaded = true
		for name in pairs(Ctx.gen) do
			Ctx.gen[name] = Ctx.gen[name] + 1
		end
		if Ctx.seq then
			Ctx.seq.queue = {}
		end
		for i = #Ctx.cleanups, 1, -1 do
			pcall(Ctx.cleanups[i])
		end
		for i = 1, #Ctx.conns do
			pcall(function()
				Ctx.conns[i]:Disconnect()
			end)
		end
		table.clear(Ctx.cleanups)
		table.clear(Ctx.conns)
		pcall(function()
			local env = _G
			if typeof(getgenv) == "function" then
				env = getgenv()
			end
			if type(env[Ctx.guard]) == "function" then
				env[Ctx.guard] = nil
			end
		end)
	end

	local function notify(title, content)
		if not Handle.Unloaded then
			pcall(function()
				Gui:Notify({Title = title, Content = content, Duration = 4})
			end)
		end
	end

	pcall(function()
		local env = _G
		if typeof(getgenv) == "function" then
			env = getgenv()
		end
		if type(env[Ctx.guard]) == "function" then
			pcall(env[Ctx.guard])
		end
		env[Ctx.guard] = Handle.Unload
	end)

	local function onCleanup(fn)
		Ctx.cleanups[#Ctx.cleanups + 1] = fn
	end

	local function track(conn)
		Ctx.conns[#Ctx.conns + 1] = conn
		return conn
	end

	local function resolve(root, ...)
		local node, count = root, select("#", ...)
		for i = 1, count do
			if not node then
				return nil
			end
			local name = select(i, ...)
			local child = node:FindFirstChild(name)
			if not child then
				local ok, res = pcall(function()
					return node:WaitForChild(name, 5)
				end)
				if not ok or not res then
					return nil
				end
				child = res
			end
			node = child
		end
		return node
	end

	local function sleep(seconds, check)
		local left = seconds
		while left > 0 and not Handle.Unloaded do
			if check and check() then
				return false
			end
			local step = left < 0.1 and left or 0.1
			task.wait(step)
			left = left - step
		end
		return not Handle.Unloaded
	end

	local function setLoop(name, isActive, intervalFn, fn)
		Ctx.loops[#Ctx.loops + 1] = {name, isActive, intervalFn, fn}
	end

	local function startLoop(spec)
		local name, isActive, intervalFn, fn = spec[1], spec[2], spec[3], spec[4]
		local generation = (Ctx.gen[name] or 0) + 1
		Ctx.gen[name] = generation
		task.spawn(function()
			while not Handle.Unloaded and Ctx.gen[name] == generation do
				local interval = 1
				if isActive() then
					local ok, err = pcall(function()
						interval = intervalFn() or 1
						fn()
					end)
					if not ok then
						Ctx.lastError = tostring(err)
					end
				end
				sleep(interval, function()
					return Ctx.gen[name] ~= generation
				end)
			end
		end)
	end

	local function fire(remote, ...)
		if not remote or Handle.Unloaded then
			return false, "missing"
		end
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			local done, result, failure = false, nil, nil
			task.spawn(function()
				local ok, res = pcall(remote.InvokeServer, remote, table.unpack(args, 1, args.n))
				done = true
				if ok then
					result = res
				else
					failure = res
				end
			end)
			local left = Const.InvokeTimeout
			while not done and left > 0 and not Handle.Unloaded do
				task.wait(0.1)
				left = left - 0.1
			end
			if not done then
				return false, "timeout"
			end
			if failure then
				return false, tostring(failure)
			end
			return true, result
		end
		local ok, err = pcall(remote.FireServer, remote, table.unpack(args, 1, args.n))
		if not ok then
			return false, tostring(err)
		end
		return true
	end

	local function getCharacter()
		local char = S.LP.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then
			return nil
		end
		return char, hum, root
	end

	local function isEnabled(name)
		if FarmState.blocks[name] then
			return false
		end
		local mod = Actions[name]
		return FarmState.flags[name] == true or (FarmState.flags.Master == true and mod ~= nil and mod.chain == true) or false
	end

	local function debounce(key, seconds)
		local now = os.clock()
		if (Ctx.debounce[key] or 0) + seconds <= now then
			Ctx.debounce[key] = now
			return true
		end
		return false
	end

	local function notifyOnce(key, title, content)
		if not Ctx.once[key] then
			Ctx.once[key] = true
			notify(title, content)
		end
	end

	local function original(inst, prop)
		local slot = Ctx.original[inst]
		if not slot then
			slot = {}
			Ctx.original[inst] = slot
		end
		if slot[prop] == nil then
			slot[prop] = inst[prop]
		end
		return slot[prop]
	end

	local function fmt(n)
		if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then
			return tostring(n)
		end
		local whole = math.floor(n)
		local text = tostring(whole):reverse():gsub("(%d%d%d)", "%1,"):reverse()
		if n ~= whole then
			text = text .. "." .. tostring(math.floor((n - whole) * 100 + 0.5)):sub(-2)
		end
		return text:gsub("^,", "")
	end

	local function try(fn, default)
		local ok, res = pcall(fn)
		if ok then
			return res
		end
		return default
	end

	local function gateWait(name)
		local entry = Schema[name]
		return math.max(0, (Ctx.gate[name] or 0) + (entry and entry.minInterval or 1) - os.clock())
	end

	local function send(name, ...)
		if gateWait(name) > 0 then
			return false, "rate"
		end
		local entry = Schema[name]
		local remote = entry and Remotes[entry.remote] or nil
		if not remote then
			notifyOnce("missing_" .. name, "Remotes", "Remote for " .. name .. " is unavailable")
			return false, "missing"
		end
		Ctx.gate[name] = os.clock()
		return fire(remote, entry.command, ...)
	end

	local function sendWhenReady(name, check, ...)
		if not sleep(math.min(gateWait(name), Const.JobTimeout), check) then
			return false, "cancelled"
		end
		return send(name, ...)
	end

	local Move = {token = 0, held = 0, tween = nil, marker = nil, active = false}

	Move.charHeight = function(hum, root)
		local hip = hum.HipHeight
		if hum.RigType == Enum.HumanoidRigType.R6 then
			hip = 2
		end
		return hip + root.Size.Y / 2
	end

	Move.hideMarker = function()
		if Move.marker then
			Move.marker.Transparency = 1
		end
	end

	Move.showMarker = function(pos)
		if not FarmState.options.marker then
			return
		end
		local marker = Move.marker
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "DC_Destination"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Shape = Enum.PartType.Ball
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(255, 200, 0)
			marker.Size = Vector3.new(1, 1, 1)
			marker.Parent = S.Workspace
			Move.marker = marker
			onCleanup(function()
				pcall(marker.Destroy, marker)
			end)
		end
		marker.Position = pos + Vector3.new(0, 0.5, 0)
		marker.Transparency = 0
	end

	local function stopMove()
		Move.token = Move.token + 1
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
			Move.tween = nil
		end
		local char, hum, root = getCharacter()
		if hum and root then
			pcall(function()
				hum:Move(Vector3.new(0, 0, 0), false)
				hum:MoveTo(root.Position)
			end)
		end
		Move.active = false
		Move.hideMarker()
	end
	onCleanup(stopMove)

	Move.tweenTo = function(hum, root, target, check, speedCap)
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
		end
		local tween, lastSpeed, elapsed = nil, hum.WalkSpeed, 0
		local function speed()
			if speedCap then
				return speedCap
			end
			local ws = hum.WalkSpeed
			if ws ~= ws or ws < 1 then
				ws = 1
			end
			return ws * FarmState.options.tweenMult
		end
		local function make()
			local left = (root.Position - target).Magnitude
			if left < 0.5 then
				return false
			end
			tween = S.TweenService:Create(root, TweenInfo.new(left / speed(), Enum.EasingStyle.Linear), {CFrame = CFrame.new(target) * root.CFrame.Rotation})
			Move.tween = tween
			tween:Play()
			lastSpeed = hum.WalkSpeed
			return true
		end
		if not make() then
			return true
		end
		while true do
			if Handle.Unloaded or check() or Move.token ~= Move.held then
				pcall(function()
					tween:Cancel()
					tween:Destroy()
				end)
				if Move.tween == tween then
					Move.tween = nil
				end
				return false, "cancelled"
			end
			if tween.PlaybackState ~= Enum.PlaybackState.Playing then
				if Move.tween == tween then
					Move.tween = nil
				end
				return true
			end
			task.wait(0.1)
			elapsed = elapsed + 0.1
			if elapsed >= 1 and hum.WalkSpeed ~= lastSpeed then
				elapsed = 0
				pcall(function()
					tween:Cancel()
					tween:Destroy()
				end)
				if not make() then
					return true
				end
			end
		end
	end

	Move.walkTo = function(hum, root, target, pos, check, speedCap)
		local points = {{pos = target, jump = false}}
		if FarmState.options.pathfinding then
			local path = S.PathfindingService:CreatePath({AgentRadius = 3, AgentHeight = 6, AgentCanJump = true})
			local ok = pcall(path.ComputeAsync, path, root.Position, pos)
			local waypoints = ok and path:GetWaypoints() or nil
			if waypoints and #waypoints > 0 then
				points = {}
				for i = 2, #waypoints do
					local wp = waypoints[i]
					points[#points + 1] = {pos = wp.Position, jump = wp.Action == Enum.PathWaypointAction.Jump}
				end
			end
		end
		local arrival, timeout, startAt = FarmState.options.arrival, FarmState.options.moveTimeout, os.clock()
		for _, wp in ipairs(points) do
			local reached, issued = false, -1
			local conn = track(hum.MoveToFinished:Connect(function()
				reached = true
			end))
			while not reached and (root.Position - wp.pos).Magnitude > arrival do
				if Handle.Unloaded or check() then
					conn:Disconnect()
					return false, "cancelled"
				end
				if os.clock() - startAt > timeout then
					conn:Disconnect()
					local ok, reason = Move.tweenTo(hum, root, target, check, speedCap)
					if ok then
						return true, nil, true
					end
					return ok, reason
				end
				if os.clock() - issued >= 1.5 then
					pcall(hum.MoveTo, hum, wp.pos)
					if wp.jump then
						hum.Jump = true
					end
					issued = os.clock()
				end
				task.wait()
			end
			conn:Disconnect()
		end
		return true
	end

	local function moveTo(pos, options)
		options = options or {}
		local char, hum, root = getCharacter()
		if not char then
			return false, "dead"
		end
		local check = options.check or function()
			return false
		end
		local held = Move.token + 1
		Move.token, Move.held = held, held
		local function aborted()
			return Handle.Unloaded or check() or Move.token ~= held
		end
		local method = options.method or FarmState.options.method
		local target = pos + Vector3.new(0, Move.charHeight(hum, root), 0)
		local ok, reason, waited = false, "cancelled", nil
		Move.active = true
		if options.marker then
			Move.showMarker(pos)
		end
		if method == "Teleport" then
			root.CFrame = CFrame.new(target) * (options.rotation or root.CFrame.Rotation)
			ok = true
		elseif method == "Tween" then
			ok, reason = Move.tweenTo(hum, root, target, aborted, options.speed)
		else
			ok, reason, waited = Move.walkTo(hum, root, target, pos, aborted, options.speed)
		end
		Move.active = false
		Move.hideMarker()
		if ok and not aborted() then
			if not waited then
				sleep(Const.PostMoveDelay, aborted)
			end
			return true, nil, true
		end
		return ok, reason
	end

	local Seq = {queue = {}, running = nil, nextAt = 0}
	Ctx.seq = Seq

	local function jobKey(owner, target)
		local mod = Actions[owner]
		if mod and mod.keyOf then
			return mod.keyOf(target)
		end
		return tostring(target)
	end

	local function isQueued(owner, target)
		local key = jobKey(owner, target)
		local job = Seq.running
		if job and job.owner == owner and job.key == key then
			return true
		end
		for i = 1, #Seq.queue do
			local q = Seq.queue[i]
			if q.owner == owner and q.key == key then
				return true
			end
		end
		return false
	end

	local function submit(owner, target, priority, run, manual)
		if Handle.Unloaded then
			return
		end
		if manual then
			for i = #Seq.queue, 1, -1 do
				if Seq.queue[i].manual then
					table.remove(Seq.queue, i)
				end
			end
			local job = Seq.running
			if job and not job.manual and not job.requeued then
				job.preempt = true
				job.requeued = true
			end
		end
		if isQueued(owner, target) then
			return
		end
		Seq.queue[#Seq.queue + 1] = {owner = owner, target = target, key = jobKey(owner, target), priority = priority, run = run, manual = manual, queuedAt = os.clock()}
	end

	local function finishAction(owner, ok, reason)
		local att = Ctx.attempts[owner] or 0
		if ok then
			Ctx.attempts[owner] = 0
		elseif reason and reason ~= "cancelled" and reason ~= "dead" and reason ~= "rate" then
			att = att + 1
			Ctx.attempts[owner] = att
			if att >= Const.MaxStepAttempts then
				FarmState.blocks[owner] = true
				notify(owner, "Paused after " .. att .. (att == 1 and " failed attempt" or " failed attempts") .. ": " .. tostring(reason) .. ". Toggle off and on to retry.")
			end
		end
		FarmState.action = "Idle"
	end

	local function runJob(job)
		local char, hum, root = getCharacter()
		local ok, reason, waited = false, "dead", nil
		local function abort()
			return Handle.Unloaded or job.preempt == true or (not job.manual and not isEnabled(job.owner))
		end
		job.abort = abort
		if root then
			local conn = hum.Died:Connect(function()
				job.preempt = true
			end)
			local okRun, a, b, c = pcall(job.run, char, hum, root, job.target, abort)
			conn:Disconnect()
			if okRun then
				ok, reason, waited = a == true, b, c
			else
				reason = tostring(a)
				Ctx.lastError = reason
			end
			if S.LP.Character ~= char then
				job.preempt = true
			end
		end
		if job.requeued and not job.manual and not job.onceMore and not job.timedOut then
			job.onceMore = true
			job.preempt, job.requeued = false, false
			Seq.queue[#Seq.queue + 1] = job
			Seq.running = nil
			return
		end
		Seq.running = nil
		Seq.nextAt = os.clock() + (waited and 0 or Const.ActionDelay)
		if not job.manual then
			finishAction(job.owner, ok, reason)
		end
	end

	local yes = function()
		return true
	end

	setLoop("Sequencer", yes, function()
		return 0.05
	end, function()
		local job = Seq.running
		if job then
			local elapsed = os.clock() - job.startedAt
			if elapsed > Const.JobTimeout + 3 then
				job.preempt = true
				if job.thread then
					pcall(task.cancel, job.thread)
				end
				Seq.running = nil
				Seq.nextAt = os.clock() + Const.ActionDelay
				FarmState.action = "Idle"
			elseif elapsed > Const.JobTimeout then
				job.preempt = true
			end
			return
		end
		if os.clock() < Seq.nextAt or #Seq.queue == 0 then
			return
		end
		table.sort(Seq.queue, function(a, b)
			if a.priority ~= b.priority then
				return a.priority > b.priority
			end
			return a.queuedAt < b.queuedAt
		end)
		local nextJob = table.remove(Seq.queue, 1)
		if not nextJob.manual and not isEnabled(nextJob.owner) then
			return
		end
		nextJob.startedAt = os.clock()
		Seq.running = nextJob
		local thread = task.spawn(runJob, nextJob)
		if type(thread) == "userdata" then
			nextJob.thread = thread
		end
	end)

	setLoop("Orchestrator", yes, function()
		return 0.1
	end, function()
		snapshot()
		local count = #Order
		for k = 1, count do
			local idx = ((Ctx.rr + k - 1) % count) + 1
			local mod = Actions[Order[idx]]
			if isEnabled(mod.name) and chainAllowed(mod.name) then
				local target = try(mod.canRun, nil)
				if target ~= nil and not isQueued(mod.name, target) then
					submit(mod.name, target, mod.priority, mod.run, false)
					Ctx.rr = idx
					break
				end
			end
		end
	end)

	setLoop("FreeRewards", function()
		return isEnabled("AutoOnline") or isEnabled("AutoDaily") or isEnabled("AutoGroup")
	end, function()
		return 1 + math.random() * 0.5
	end, function()
		snapshot()
		if isEnabled("AutoOnline") and Live.online[1] then
			send("online_reward", Live.online[1])
			return
		end
		if isEnabled("AutoDaily") and Live.daily[1] then
			send("daily_reward", Live.daily[1])
			return
		end
		if isEnabled("AutoGroup") and Live.groupReady and Ctx.inGroup == true then
			send("group_reward")
		end
	end)

	setLoop("BestEquip", function()
		return isEnabled("AutoEquip")
	end, function()
		return 2
	end, function()
		snapshot()
		if type(Live.petCount) == "number" and Live.petCount > 0 and Live.petCount ~= Ctx.lastPets then
			if send("equip_best") then
				Ctx.lastPets = Live.petCount
			end
		end
	end)

	setLoop("SpeedBoost", function()
		return isEnabled("AutoCoin")
	end, function()
		return 0.2
	end, function()
		snapshot()
		if Live.climbing and Live.slide then
			if not Ctx.climbAt then
				Ctx.climbAt = os.clock()
				Ctx.boostAt = 0
			end
			if os.clock() - Ctx.boostAt >= Data.Slide.BoostCooldown then
				Ctx.boostAt = os.clock()
				pcall(function()
					Live.slide.TriggerCarSpeedBoost()
				end)
			end
		else
			Ctx.climbAt = nil
		end
	end)

	setLoop("StatusRefresh", yes, function()
		return 0.5
	end, function()
		snapshot()
		if Ctx.cashStart == nil and type(Live.cash) == "number" then
			Ctx.cashStart = Live.cash
		end
		if not Ctx.groupAsked and (isEnabled("AutoGroup") or FarmState.flags.AutoGroup) then
			Ctx.groupAsked = true
			task.spawn(function()
				Ctx.inGroup = try(function()
					return S.LP:IsInGroup(Data.GroupId) == true
				end, false)
			end)
		end
		for name, rebuild in pairs(Ctx.statusFns) do
			rebuild()
		end
		Build.refreshEntities()
	end)

	local Stats, Power, Click, UIf = {folder = nil, dirty = true, tick = 0, conns = {}}, {queue = {}, active = {}, count = 0}, {}, {}

	Stats.statList = function()
		local lines, names = {}, {}
		local folder = Stats.folder
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("ValueBase") then
					names[#names + 1] = child.Name
				end
			end
		end
		table.sort(names)
		for _, name in ipairs(names) do
			local stat = folder:FindFirstChild(name)
			local value = stat and stat.Value or ""
			if type(value) == "number" then
				value = fmt(value)
			elseif type(value) == "string" and tonumber(value) then
				value = fmt(tonumber(value))
			else
				value = tostring(value)
			end
			lines[#lines + 1] = {Name = name, Value = value, Type = "text"}
		end
		if #lines == 0 then
			lines[1] = {Name = "leaderstats", Value = "No data", Type = "text"}
		end
		return lines
	end

	Stats.attributeList = function()
		local lines, names = {}, {}
		local attrs = S.LP:GetAttributes()
		for key in pairs(attrs) do
			names[#names + 1] = key
		end
		table.sort(names)
		for _, key in ipairs(names) do
			local value = attrs[key]
			if type(value) == "table" then
				value = "table"
			elseif typeof(value) == "Instance" then
				value = typeof(value)
			elseif type(value) == "number" then
				value = fmt(value)
			else
				value = tostring(value)
			end
			lines[#lines + 1] = {Name = key, Value = value, Type = "text"}
		end
		if #lines == 0 then
			lines[1] = {Name = "attributes", Value = "No data", Type = "text"}
		end
		return lines
	end

	Stats.watchStats = function()
		local conns = Stats.conns or {}
		for i = 1, #conns do
			pcall(function()
				conns[i]:Disconnect()
			end)
		end
		conns = {}
		local folder = S.LP:FindFirstChild("leaderstats")
		Stats.folder = folder
		if folder then
			local function watchChild(child)
				if child:IsA("ValueBase") then
					conns[#conns + 1] = track(child.Changed:Connect(function()
						Stats.dirty = true
					end))
				end
			end
			for _, child in ipairs(folder:GetChildren()) do
				watchChild(child)
			end
			conns[#conns + 1] = track(folder.ChildAdded:Connect(watchChild))
			conns[#conns + 1] = track(folder.ChildRemoved:Connect(function()
				Stats.dirty = true
			end))
		end
		Stats.conns = conns
		Stats.dirty = true
	end

	setLoop("StatisticsRefresh", yes, function()
		return 0.75
	end, function()
		Stats.tick = Stats.tick + 1
		if Stats.tick % 5 == 0 then
			Stats.dirty = true
		end
		if not Stats.dirty then
			return
		end
		Stats.dirty = false
		local ui = Ctx.ui.paras
		if ui.Leaderstats then
			pcall(function()
				ui.Leaderstats:SetContent(Stats.statList())
			end)
		end
		if ui.PlayerAttributes then
			pcall(function()
				ui.PlayerAttributes:SetContent(Stats.attributeList())
			end)
		end
	end)

	Power.powerOn = function(key)
		return FarmState.PowerSaver[key] == true or (FarmState.PowerSaver.Master == true and key ~= "Pause3D")
	end

	Power.powerQueue = function(inst, kind)
		Power.queue[#Power.queue + 1] = {inst = inst, kind = kind}
	end

	Power.sweepParticles = function()
		local char = S.LP.Character
		for _, desc in ipairs(S.Workspace:GetDescendants()) do
			if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles") then
				if not char or not desc:IsDescendantOf(char) then
					Power.powerQueue(desc, "Particles")
				end
			end
		end
	end

	Power.sweepPostEffects = function()
		for _, desc in ipairs(S.Lighting:GetDescendants()) do
			if desc:IsA("PostEffect") then
				Power.powerQueue(desc, "PostEffects")
			end
		end
		local camera = S.Workspace.CurrentCamera
		if camera then
			for _, desc in ipairs(camera:GetDescendants()) do
				if desc:IsA("PostEffect") then
					Power.powerQueue(desc, "PostEffects")
				end
			end
		end
		Power.powerQueue(S.Lighting, "GlobalShadows")
	end

	Power.sweepTracks = function()
		for _, plr in ipairs(S.Players:GetPlayers()) do
			if plr ~= S.LP and plr.Character then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local tracks = hum and try(function()
					return hum:GetPlayingAnimationTracks()
				end, {}) or {}
				for _, tr in ipairs(tracks) do
					Power.powerQueue(tr, "FreezePlayers")
				end
			end
		end
	end

	Power.apply = function(item)
		local inst, kind = item.inst, item.kind
		if kind == "Particles" or kind == "PostEffects" then
			if inst == nil then
				return
			end
			if Power.powerOn(kind) then
				local slot = Ctx.original[inst]
				if not slot then
					slot = {}
					Ctx.original[inst] = slot
				end
				if slot.Enabled == nil then
					slot.Enabled = inst.Enabled ~= false
				end
				inst.Enabled = false
				Power.count = Power.count + 1
			else
				local slot = Ctx.original[inst]
				if slot and slot.Enabled ~= nil then
					inst.Enabled = slot.Enabled
					slot.Enabled = nil
				end
			end
		elseif kind == "GlobalShadows" then
			if Power.powerOn("PostEffects") then
				if Ctx.scalar.GlobalShadows == nil then
					Ctx.scalar.GlobalShadows = S.Lighting.GlobalShadows
				end
				S.Lighting.GlobalShadows = false
			elseif Ctx.scalar.GlobalShadows ~= nil then
				S.Lighting.GlobalShadows = Ctx.scalar.GlobalShadows
				Ctx.scalar.GlobalShadows = nil
			end
		elseif kind == "FreezePlayers" then
			if inst == nil then
				return
			end
			if Power.powerOn("FreezePlayers") then
				original(inst, "Speed")
				inst:AdjustSpeed(0)
			else
				local slot = Ctx.original[inst]
				if slot and slot.Speed ~= nil then
					pcall(function()
						inst:AdjustSpeed(slot.Speed)
					end)
					slot.Speed = nil
				end
			end
		elseif kind == "LowQuality" then
			if Ctx.scalar.Quality == nil then
				Ctx.scalar.Quality = try(function()
					return settings().Rendering.QualityLevel
				end, nil)
			end
			if Power.powerOn("LowQuality") then
				pcall(function()
					settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				end)
			elseif Ctx.scalar.Quality ~= nil then
				pcall(function()
					settings().Rendering.QualityLevel = Ctx.scalar.Quality
				end)
				Ctx.scalar.Quality = nil
			end
		elseif kind == "Pause3D" then
			if Ctx.scalar.Rendering == nil then
				Ctx.scalar.Rendering = true
			end
			if Power.powerOn("Pause3D") then
				pcall(function()
					S.RunService:Set3dRenderingEnabled(false)
				end)
			elseif Ctx.scalar.Rendering ~= nil then
				pcall(function()
					S.RunService:Set3dRenderingEnabled(true)
				end)
				Ctx.scalar.Rendering = nil
			end
		elseif kind == "FpsCap" then
			local choice = FarmState.PowerSaver.fps
			if Ctx.scalar.Fps == nil then
				pcall(function()
					Ctx.scalar.Fps = getfpscap()
				end)
			end
			pcall(function()
				if choice == "Default" then
					setfpscap(Ctx.scalar.Fps)
				else
					setfpscap(tonumber(choice))
				end
			end)
		end
	end

	Power.restoreAll = function()
		Power.queue = {}
		for inst, slot in pairs(Ctx.original) do
			for prop, value in pairs(slot) do
				pcall(function()
					if prop == "Speed" then
						inst:AdjustSpeed(value)
					else
						inst[prop] = value
					end
				end)
				slot[prop] = nil
			end
		end
		if Ctx.scalar.GlobalShadows ~= nil then
			S.Lighting.GlobalShadows = Ctx.scalar.GlobalShadows
			Ctx.scalar.GlobalShadows = nil
		end
		if Ctx.scalar.Quality ~= nil then
			pcall(function()
				settings().Rendering.QualityLevel = Ctx.scalar.Quality
			end)
			Ctx.scalar.Quality = nil
		end
		if Ctx.scalar.Rendering ~= nil then
			pcall(function()
				S.RunService:Set3dRenderingEnabled(true)
			end)
			Ctx.scalar.Rendering = nil
		end
		if Ctx.scalar.Fps ~= nil then
			pcall(function()
				setfpscap(Ctx.scalar.Fps)
			end)
			Ctx.scalar.Fps = nil
		end
	end
	onCleanup(Power.restoreAll)

	Power.powerSync = function()
		for _, key in ipairs({"Particles", "PostEffects", "LowQuality", "FreezePlayers", "Pause3D"}) do
			local on = Power.powerOn(key)
			if Power.active[key] ~= on then
				Power.active[key] = on
				if on then
					if key == "Particles" then
						Power.sweepParticles()
					elseif key == "PostEffects" then
						Power.sweepPostEffects()
					else
						Power.powerQueue(nil, key)
					end
				else
					Power.powerQueue(nil, key)
					if key == "Particles" or key == "PostEffects" then
						Power.sweepParticles()
						Power.sweepPostEffects()
					end
				end
			end
		end
	end

	setLoop("PowerSaver", yes, function()
		return #Power.queue > 0 and 0.1 or 0.75
	end, function()
		Power.powerSync()
		if Power.powerOn("FreezePlayers") then
			Power.sweepTracks()
		end
		local processed = 0
		while #Power.queue > 0 and processed < Const.PowerStepCap do
			local item = table.remove(Power.queue)
			pcall(Power.apply, item)
			processed = processed + 1
		end
		if not Power.powerOn("Particles") and not Power.powerOn("PostEffects") then
			Power.count = 0
		end
		local rebuild = Ctx.statusFns and Ctx.statusFns.Power or nil
		if rebuild then
			rebuild()
		end
	end)

	Click.clickRay = function(ray)
		if not FarmState.clickMove or Handle.Unloaded then
			return
		end
		if not getCharacter() then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {S.LP.Character}
		local hit = S.Workspace:Raycast(ray.Origin, ray.Direction.Unit * 1000, params)
		if not hit or hit.Material == Enum.Material.Air then
			if debounce("noDest", 3) then
				notify("Click Destination", "No valid destination")
			end
			return
		end
		submit("ManualClick", hit.Position, 60, manualRun, true)
	end

	Build.wire = function()
		task.spawn(function()
			local folder = S.LP:FindFirstChild("leaderstats")
			if not folder then
				local ok, res = pcall(function()
					return S.LP:WaitForChild("leaderstats", 10)
				end)
				if ok then
					folder = res
				end
			end
			if folder then
				Stats.watchStats()
			end
			track(S.LP.ChildAdded:Connect(function(child)
				if child.Name == "leaderstats" then
					Stats.watchStats()
				end
			end))
			track(S.LP.ChildRemoved:Connect(function(child)
				if child == Stats.folder then
					Stats.watchStats()
				end
			end))
			track(S.LP.AttributeChanged:Connect(function()
				Stats.dirty = true
			end))
		end)
		track(S.Workspace.DescendantAdded:Connect(function(desc)
			if Power.powerOn("Particles") and (desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles")) then
				local char = S.LP.Character
				if not char or not desc:IsDescendantOf(char) then
					Power.powerQueue(desc, "Particles")
				end
			end
			if Power.powerOn("PostEffects") and desc:IsA("PostEffect") then
				Power.powerQueue(desc, "PostEffects")
			end
		end))
		track(S.UserInputService.InputBegan:Connect(function(input, processed)
			if processed or not FarmState.clickMove then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local camera = S.Workspace.CurrentCamera
				local loc = S.UserInputService:GetMouseLocation()
				if camera then
					Click.clickRay(camera:ViewportPointToRay(loc.X, loc.Y))
				end
			end
		end))
		track(S.UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if processedByUI or not FarmState.clickMove then
				return
			end
			local camera = S.Workspace.CurrentCamera
			if camera then
				Click.clickRay(camera:ScreenPointToRay(position.X, position.Y))
			end
		end))
	end

	local function cancelManual()
		for i = #Seq.queue, 1, -1 do
			if Seq.queue[i].manual then
				table.remove(Seq.queue, i)
			end
		end
		local job = Seq.running
		if job and job.manual then
			job.preempt = true
		end
		stopMove()
	end

	UIf.addToggle = function(tab, name, flag, callback, desc)
		local obj = tab:CreateToggle({Name = name, Flag = "DC_" .. flag, CurrentValue = false, Callback = function(state)
			FarmState.flags[flag] = state
			if state then
				FarmState.blocks[flag] = nil
				Ctx.attempts[flag] = 0
			end
			if callback then
				callback(state)
			end
		end, Description = desc})
		Ctx.ui.toggles[flag] = obj
		return obj
	end

	UIf.addPowerToggle = function(tab, name, key, desc, callback)
		local obj = tab:CreateToggle({Name = name, Flag = "DC_PS_" .. key, CurrentValue = false, Callback = function(state)
			FarmState.PowerSaver[key] = state
			if callback then
				callback(state)
			end
		end, Description = desc})
		Ctx.ui.toggles["PS_" .. key] = obj
		return obj
	end

	UIf.paragraph = function(tab, name, content, rebuild)
		local frame, titleLabel, contentLabel, controller = tab:CreateParagraph({Title = name, Content = {{Name = name, Value = content, Type = "text"}}, NoTranslate = true})
		Ctx.ui.paras[name] = controller
		if rebuild then
			Ctx.statusFns[name] = rebuild
		end
		return controller
	end

	UIf.setText = function(name, lines)
		local controller = Ctx.ui.paras[name]
		if not controller or Handle.Unloaded then
			return
		end
		local rows = {}
		for i = 1, #lines do
			rows[i] = {Name = lines[i][1], Value = lines[i][2], Type = "text"}
		end
		pcall(function()
			controller:SetContent(rows)
		end)
	end

	manualRun = function(char, hum, root, target, abort)
		FarmState.action = "Moving"
		local ok, reason = moveTo(target, {check = abort, marker = true})
		FarmState.action = "Idle"
		return ok, reason
	end

	Build.powerFps = function(tab)
		local obj = tab:CreateDropdown({Name = "FPS Cap", Options = {"Default", "60", "30", "20", "15"}, CurrentOption = "Default", Flag = "DC_PS_Fps", Callback = function(value)
			FarmState.PowerSaver.fps = value
			if value ~= "Default" and not (typeof(setfpscap) == "function" and typeof(getfpscap) == "function") then
				notifyOnce("fpscap", "Power Saver", "Executor lacks FPS cap")
			end
			Power.powerQueue(nil, "FpsCap")
		end})
		FarmState.PowerSaver.fps = obj.State() or "Default"
		Ctx.ui.drops.Fps = obj
		return obj
	end

	Build.buildAnimations = function(tab)
		tab:CreateSection({Name = "Power Saver"})
		UIf.addPowerToggle(tab, "Battery Saver (All)", "Master")
		UIf.addPowerToggle(tab, "Disable Particles And Trails", "Particles")
		UIf.addPowerToggle(tab, "Disable Post Effects And Shadows", "PostEffects")
		UIf.addPowerToggle(tab, "Lowest Graphics Quality", "LowQuality")
		UIf.addPowerToggle(tab, "Freeze Other Players Animations", "FreezePlayers")
		local pause = UIf.addPowerToggle(tab, "Pause 3D Rendering", "Pause3D", "Blank screen, saves most power")
		local canPause = pcall(function()
			return S.RunService.Set3dRenderingEnabled
		end)
		if not canPause then
			notifyOnce("pause3d", "Power Saver", "Executor lacks 3D pause")
			pcall(function()
				pause:Set(false)
			end)
		end
		Build.powerFps(tab)
		UIf.paragraph(tab, "Power Saver Status", "Loading", function()
			UIf.setText("Power Saver Status", Lines.powerLines())
		end)
		tab:CreateButton({Name = "Restore Animations", Interact = "Restore", Callback = function()
			for key, obj in pairs(Ctx.ui.toggles) do
				if key:sub(1, 3) == "PS_" then
					pcall(function()
						obj:Set(false)
					end)
				end
			end
			local fps = Ctx.ui.drops.Fps
			if fps then
				pcall(function()
					fps:Set("Default")
				end)
			end
			FarmState.PowerSaver.fps = "Default"
			Power.restoreAll()
			Power.powerQueue(nil, "FpsCap")
		end})
	end

	Build.stopAll = function()
		for key, obj in pairs(Ctx.ui.toggles) do
			if obj.Set and key:sub(1, 3) ~= "PS_" and key ~= "ClickDestination" then
				pcall(function()
					obj:Set(false)
				end)
			end
		end
		table.clear(FarmState.flags)
		table.clear(FarmState.blocks)
		table.clear(Ctx.attempts)
		Seq.queue = {}
		local job = Seq.running
		if job and not job.manual then
			job.preempt = true
			job.timedOut = true
		end
		stopMove()
	end

	Build.unloadNow = function()
		if debounce("unload", 1) then
			Handle.Unload()
		end
	end

	Build.buildUtils = function(tab)
		tab:CreateSection({Name = "Controls"})
		tab:CreateButton({Name = "Stop All Automation", Interact = "Stop", Callback = Build.stopAll})
		tab:CreateButton({Name = "Unload Framework", Interact = "Unload", Callback = Build.unloadNow})
	end

	Build.buildStats = function(tab)
		Ctx.ui.paras.Leaderstats = UIf.paragraph(tab, "Leaderstats", "No data")
		Ctx.ui.paras.PlayerAttributes = UIf.paragraph(tab, "Player Attributes", "No data")
	end

	Build.buildFastWalk = function(tab)
		tab:CreateSection({Name = "Fast Walk"})
		local enabled, speed = true, 200
		local boosted, normal = nil, nil
		local toggle = tab:CreateToggle({Name = "Fast Walk", Flag = "DC_FastWalk", CurrentValue = true, Callback = function(state)
			enabled = state
		end})
		enabled = toggle.State() ~= false
		local slider = tab:CreateSlider({Name = "Walk Speed", Range = {16, 500}, Increment = 1, CurrentValue = 200, Suffix = "", Flag = "DC_WalkSpeed", Callback = function(value)
			speed = value
		end})
		speed = slider:Get() or 200

		local function restore()
			if boosted and normal then
				pcall(function()
					boosted.WalkSpeed = normal
				end)
			end
			boosted, normal = nil, nil
		end
		onCleanup(restore)

		track(S.RunService.Heartbeat:Connect(function()
			local char, hum = getCharacter()
			local farming = isEnabled("AutoCoin")
			if hum and (farming or (enabled and hum.MoveDirection.Magnitude > 0)) then
				if hum ~= boosted then
					restore()
					boosted, normal = hum, hum.WalkSpeed
				end
				hum.WalkSpeed = farming and 500 or speed
			else
				restore()
			end
		end))
	end

	Build.buildTeleport = function(tab)
		tab:CreateSection({Name = "Movement"})
		local drop = tab:CreateDropdown({Name = "Movement Method", Options = {"Click ToMove", "Teleport", "Tween"}, CurrentOption = "Teleport", Flag = "DC_Method", Callback = function(value)
			FarmState.options.method = value
		end})
		FarmState.options.method = drop.State() or "Teleport"
		local click = tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(state)
			FarmState.clickMove = state
			if not state then
				cancelManual()
			end
		end})
		Ctx.ui.toggles.ClickDestination = click
		local marker = tab:CreateToggle({Name = "Show Destination Marker", Flag = "DC_Marker", CurrentValue = true, Callback = function(state)
			FarmState.options.marker = state
		end})
		FarmState.options.marker = marker.State() ~= false
		local path = tab:CreateToggle({Name = "Use Pathfinding", Flag = "DC_Pathfinding", CurrentValue = false, Callback = function(state)
			FarmState.options.pathfinding = state
		end})
		FarmState.options.pathfinding = path.State() == true
		local speed = tab:CreateSlider({Name = "Tween Speed Multiplier", Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Flag = "DC_TweenSpeed", Callback = function(value)
			FarmState.options.tweenMult = value
		end})
		FarmState.options.tweenMult = speed:Get() or 1
		local arrival = tab:CreateSlider({Name = "Arrival Distance", Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Suffix = " studs", Flag = "DC_Arrival", Callback = function(value)
			FarmState.options.arrival = value
		end})
		FarmState.options.arrival = arrival:Get() or 3
		local timeout = tab:CreateSlider({Name = "Move Timeout", Range = {5, 60}, Increment = 1, CurrentValue = 15, Suffix = " s", Flag = "DC_MoveTimeout", Callback = function(value)
			FarmState.options.moveTimeout = value
		end})
		FarmState.options.moveTimeout = timeout:Get() or 15
		local entity = tab:CreateDropdown({Name = "Location", Options = {"None"}, CurrentOption = "None", Flag = "DC_Entity", Callback = function(value)
			FarmState.entity = value ~= "None" and value or nil
		end})
		Ctx.ui.drops.Entity = entity
		FarmState.entity = entity.State() ~= "None" and entity.State() or nil
		tab:CreateButton({Name = "Move To Selected", Interact = "Move", Callback = function()
			if debounce("moveSel", 1) then
				Build.moveToSelected()
			end
		end})
		tab:CreateButton({Name = "Cancel Movement", Interact = "Cancel", Callback = cancelManual})
		Build.buildFastWalk(tab)
	end

	Data = {
		Leaderstats = {"Cash"},
		Paths = {RemoteFolder = "Remote", WorldScene = "WorldScene", TouchCheck = "TouchCheck", Race = "Race", Top = "Top", Trophy = "Trophy", Tutorial = "Tutorial", TutorialTargets = {"Tutorial_StartSwim", "Tutorial_CarShop", "Tutorial_ToEgg"}},
		Slide = {MaxClimbSpeed = 1000, MaxSlideDownSpeed = 1000, StaminaDrain = 4, BoostDuration = 3, BoostCooldown = 12, IdleGap = 0.2, TopOffset = 10.5, NearCheck = 25, Rotate = 0.5235987755982988, RaceLongDefault = 16900, ShowLongDefault = 70000},
		Worlds = {UnlockCost = {0, 90, 15000, 150000, 1000000}, Rows = {{100000, 10000, 0.2222222222222222, 20, 0.3333333333333333}, {100000, 10000, 18, 1000, 0.008333333333333333}, {100000, 10000, 10526.315789473685, 10000, 0.000007692307692307692}, {100000, 10000, 5200000, 100000, 0.00000042399830400678397}, {100000, 10000, 1550000000, 500000, 0.0000000462000462000462}}},
		Online = {{1, 60}, {2, 150}, {3, 270}, {4, 390}, {5, 600}, {6, 900}, {7, 1200}, {8, 1500}, {9, 1800}, {10, 2400}, {11, 3000}, {12, 3600}},
		DailyDays = 7,
		GroupId = 835055045,
		Suffix = {"K", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "Sv", "Sc", "Ga", "Gx", "Ud", "Xv", "Xx", "Xz", "Yf", "CC"},
		Cars = {
			{1, "Rookie Bike", "0", "0", 0, nil}, {2, "Zip Scooter", "15", "11", 10, 1}, {3, "Blaze Bike", "120", "32", 10, 2},
			{4, "Neon Rider", "400", "50", 10, 3}, {5, "Banana Blaster", "900", "75", 10, 4}, {6, "Turbo Trike", "2.6k", "128", 15, 5},
			{7, "Retro Ride", "10k", "175", 15, 6}, {8, "Thunder V8", "24k", "250", 15, 7}, {9, "Grandpa Cruiser", "80k", "390", 15, 8},
			{10, "Law Patrol", "120k", "440", 20, 9}, {11, "Speed Kart", "250k", "555", 20, 10}, {12, "Trail Master", "400k", "612", 20, 11},
			{13, "Blaze Cruiser", "700k", "750", 20, 12}, {14, "Velocity X", "950k", "820", 20, 13}, {15, "Future Truck", "1.8m", "970", 25, 14},
			{16, "Phantom GT", "2.5m", "1.23k", 25, 15}, {18, "Shopping Kart", "5m", "1.7k", 25, 16}, {19, "Baby Cruiser", "10m", "2.3k", 25, 18},
			{20, "Golf Cart", "85m", "3.1k", 25, 19}, {21, "Bubble Car", "115m", "4.0k", 25, 20}, {22, "Classic Ride", "200m", "7.0k", 25, 21},
			{23, "Red Racer", "450m", "9.6k", 30, 22}, {24, "Speedster", "700m", "12.7k", 30, 23}, {25, "Shadow Muscle", "2b", "15k", 30, 24},
			{26, "Carbon GT", "3b", "18k", 30, 25}, {27, "Neon Racer", "5b", "22k", 30, 26}, {28, "Desert Jeep", "7b", "25k", 30, 27},
			{29, "Gold Phantom", "16b", "27k", 30, 28}, {30, "Turbo Beast", "45b", "35k", 35, 29}, {31, "Cyber Phantom", "78b", "45k", 35, 30},
			{32, "Void Runner", "110b", "225k", 35, 31}, {33, "Aero X", "200b", "600k", 35, 32}, {35, "Flame Bumper", "10t", "900.0k", 35, 33},
			{36, "Forklift", "25t", "1.5m", 35, 35}, {37, "Pumpkin Ride", "50t", "3m", 35, 36}, {38, "Toy Train", "100t", "9m", 35, 37},
			{39, "Rocket Racer", "350t", "15m", 35, 38}, {40, "Police X", "675t", "25m", 35, 39}, {41, "Sunset Roadster", "1Qd", "35m", 35, 40},
			{42, "Snow Buggy", "3.5Qd", "55m", 35, 41}, {44, "Burger Kart", "250Qd", "80m", 35, 42}, {45, "Black Rover", "600Qd", "120m", 35, 44},
			{46, "Monster Beast", "1.2Qn", "160m", 35, 45}, {47, "Road Roller", "4.4Qn", "320m", 35, 46}, {48, "Flame Truck", "15.12Qn", "550m", 35, 47},
			{50, "Magma Roadster", "650Qn", "900m", 35, 48}, {51, "Obsidian Crawler", "1.6Sx", "1.4b", 35, 50}, {52, "Ember Buggy", "4.5Sx", "2.1b", 35, 51},
			{53, "Inferno Hauler", "11Sx", "3b", 35, 52}, {54, "Lava Racer", "25Sx", "4.2b", 35, 53}, {55, "Dragonfire GT", "40Sx", "5.6b", 40, 54}
		},
		Eggs = {{1, "Basic egg", "20"}, {2, "Wild Egg", "15k"}, {3, "Forest egg", "500k"}, {5, "Gummy Egg", "6m"}, {6, "Neon Egg", "700m"}, {7, "Ocean Egg", "10b"}, {9, "Dominus Egg", "1t"}, {10, "Cool Egg", "10t"}, {11, "Snowglobe Egg", "70t"}, {13, "Farm Egg", "70Qd"}, {14, "Desert Egg", "300Qd"}, {15, "Extremely rare Egg", "1Qn"}, {18, "Prehistoric Egg", "2.1Sx"}, {19, "Lava Egg", "9Sx"}, {20, "Crystal Egg", "30Sx"}},
		Quality = {"Common", "UnCommon", "Rare", "Epic", "Legendary", "Secret", "Exclusive", "Limited"},
		Tutorial = {{1, "1_StartSwim", "startSwim"}, {2, "2_WaitGetCash", "wait20Cash"}, {3, "3_ClickSlide", "clickSlide"}, {4, "4_WaitSildeEnd", "waitSildeEnd"}, {5, "5_ToCarShop", "toCarShop"}, {6, "6_StartSwim", "startSwim"}, {7, "7_WaitGetCash", "wait40Cash"}, {8, "8_ClickSlide", "clickSlide"}, {9, "9_WaitSildeEnd", "waitSildeEnd"}, {10, "10_BuyEgg", "buyEgg"}, {11, "11_OpenPetBag", "openPetBag"}, {12, "12_EquipPet", "equipPet"}, {13, "13_ClosePetBag", "waitClosePetBag"}, {14, "14_Final", "final"}, {15, "15_AddFriendTip", "friendTip"}},
		TutorialAllows = {toCarShop = {"AutoCar"}, buyEgg = {"AutoEgg"}},
		TutorialHints = {clickSlide = "Press the Slide button during a climb", openPetBag = "Open the Pet Bag", equipPet = "Press Equip Best in the Pet Bag", waitClosePetBag = "Close the Pet Bag"},
		Race = {Remote = "Race", Commands = {"RaceStartClimb", "RaceEndClimb", "RaceClaimCoins", "RaceSyncClimbSpeed", "RaceMarkSpeedBoostClicked", "RaceAbandon", "ToTop", "RaceStartSlide", "RaceClaimTrophy"}, Status = "fired by the game only"},
		AnimCategories = {},
		Inferred = {SlideTrigger = "game functions ExitClimbEarly and TrySlideFromTop", ServerRaceRules = "unknown"}
	}

	Data.price = function(text)
		local n = tonumber(text)
		if n then
			return n
		end
		local num, suf = string.match(tostring(text), "^([%d%.]+)(%a+)$")
		if not (num and suf) then
			return nil
		end
		for i, key in ipairs(Data.Suffix) do
			if string.lower(key) == string.lower(suf) then
				return tonumber(num) * 1000 ^ i
			end
		end
		return nil
	end

	Schema = {
		online_reward = {remote = "Online", kind = "E", command = "CliamReward", params = {"index:number"}, minInterval = 1, status = "verified"},
		daily_reward = {remote = "Daily", kind = "E", command = "OnClaimReward", params = {"id:number"}, minInterval = 1, status = "verified"},
		group_reward = {remote = "Group", kind = "E", command = "OnGetGroupReward", params = {}, minInterval = 2, status = "verified"},
		buy_car = {remote = "CarF", kind = "F", command = "BuyCar", params = {"carId:number"}, minInterval = 2, status = "verified"},
		roll_egg = {remote = "Pet", kind = "E", command = "RollEggOnce", params = {"eggId:number", "count:number", "autoEquip:boolean"}, minInterval = 1, status = "verified"},
		equip_best = {remote = "Pet", kind = "E", command = "EquipBest", params = {}, minInterval = 2, status = "verified"}
	}

	snapshot = function()
		local L = Live
		local pd = try(function()
			return shared.PlayerData.Get()
		end, nil)
		if type(pd) ~= "table" then
			pd = nil
		end
		L.pd = pd
		local folder = Stats.folder
		local stat = folder and folder:FindFirstChild("Cash") or nil
		local cash = pd and type(pd.cash) == "number" and pd.cash or (stat and stat.Value or nil)
		L.cash = type(cash) == "number" and cash or nil
		L.climbing = S.LP:GetAttribute("IsRaceClimbing") == true
		L.sliding = S.LP:GetAttribute("IsRaceSliding") == true
		L.anim = S.LP:GetAttribute("AnimState")
		local wid = S.LP:GetAttribute("WorldID")
		L.worldId = type(wid) == "number" and wid or 1
		local scene = S.Workspace:FindFirstChild(Data.Paths.WorldScene)
		local worldRoot = scene and scene:FindFirstChild(tostring(L.worldId)) or nil
		local touch = worldRoot and worldRoot:FindFirstChild(Data.Paths.TouchCheck) or nil
		local race = touch and touch:FindFirstChild(Data.Paths.Race) or nil
		local top = touch and touch:FindFirstChild(Data.Paths.Top) or nil
		L.racePart = race and race:IsA("BasePart") and race or nil
		L.topPart = top and top:IsA("BasePart") and top or nil
		local ctrl = type(shared.Ctrl) == "table" and shared.Ctrl.WaterSlide or nil
		L.slide = type(ctrl) == "table" and ctrl or nil
		L.stamina = L.slide and try(function()
			return select(3, L.slide.GetClimbStaminaForHUD())
		end, nil) or nil
		if type(L.stamina) ~= "number" then
			L.stamina = nil
		end
		local nearTop = false
		local char, hum, root = getCharacter()
		if root and L.topPart then
			nearTop = (root.Position - L.topPart.Position).Magnitude <= 100
		end
		local flag = L.slide and try(function()
			return L.slide.IsRaceProgressLabelActive() == true
		end, false) or false
		L.topReady = (flag or nearTop) and not L.climbing and not L.sliding
		L.owned = pd and type(pd.carData) == "table" and pd.carData.ownedCarIds or nil
		L.online = {}
		if pd and type(pd.onlineTime) == "number" then
			local od = type(pd.onlineData) == "table" and type(pd.onlineData.data) == "table" and pd.onlineData.data or nil
			local now = os.time()
			for _, row in ipairs(Data.Online) do
				local rec = od and (od[row[1]] or od[tostring(row[1])]) or nil
				local claimed = type(rec) == "table" and rec.claim == true
				if not claimed and (pd.isSkipAllOnline == true or now - pd.onlineTime >= row[2]) then
					L.online[#L.online + 1] = row[1]
				end
			end
		end
		L.daily = {}
		local dd = pd and type(pd.dailyData) == "table" and pd.dailyData or nil
		if dd and type(dd.day) == "number" then
			for id = 1, Data.DailyDays do
				if dd.day >= id and not (type(dd.claim) == "table" and dd.claim[id] == true) then
					L.daily[#L.daily + 1] = id
				end
			end
		end
		L.groupDone = pd ~= nil and type(pd.gameOnceData) == "table" and pd.gameOnceData.GroupRewards == true
		L.groupReady = pd ~= nil and not L.groupDone
		local tut = pd and type(pd.tutorialData) == "table" and pd.tutorialData.Main or nil
		if type(tut) ~= "table" then
			tut = nil
		end
		L.tut = tut
		L.tutDone = tut == nil or type(tut.CurrId) ~= "number" or tut.CurrId > #Data.Tutorial
		L.tutInfo = nil
		if tut and type(tut.CurrId) == "number" then
			for _, step in ipairs(Data.Tutorial) do
				if step[1] == tut.CurrId then
					L.tutInfo = step
				end
			end
		end
		local pets = try(function()
			return shared.Mgr.PetBagMgr.GetPetCount()
		end, nil)
		L.petCount = type(pets) == "number" and pets or nil
		L.bagNum = pd and type(pd.pets) == "table" and type(pd.pets.bagNum) == "number" and pd.pets.bagNum or nil
		L.store = pd ~= nil
		L.targets = {}
		local tutFolder = S.Workspace:FindFirstChild(Data.Paths.Tutorial)
		for _, name in ipairs(Data.Paths.TutorialTargets) do
			local inst = tutFolder and tutFolder:FindFirstChild(name) or nil
			local pos = nil
			if inst and inst:IsA("Model") then
				pos = try(function()
					return inst:GetPivot().Position
				end, nil)
			elseif inst and inst:IsA("BasePart") then
				pos = inst.Position
			elseif inst and inst:IsA("Attachment") then
				pos = try(function()
					return inst.WorldCFrame.Position
				end, nil)
			end
			if pos then
				L.targets[name] = pos
			end
		end
	end

	chainAllowed = function(name)
		if name == "AutoCoin" or name == "AutoTutorial" then
			return true
		end
		local active = FarmState.flags.AutoTutorial == true or FarmState.flags.Master == true
		if not active or Live.tutDone or FarmState.blocks.AutoTutorial then
			return true
		end
		local info = Live.tutInfo
		local list = info and Data.TutorialAllows[info[3]] or nil
		return list ~= nil and table.find(list, name) ~= nil
	end

	local function waitState(seconds, check, fn)
		local untilT = os.clock() + seconds
		while not check() and os.clock() < untilT do
			snapshot()
			if fn() then
				return true
			end
			sleep(0.25, check)
		end
		return not check() and fn()
	end

	Actions.AutoCoin = {name = "AutoCoin", priority = 50, chain = true, moves = true}
	function Actions.AutoCoin.keyOf(target)
		return target
	end
	function Actions.AutoCoin.canRun()
		if not getCharacter() then
			return nil
		end
		if Live.climbing then
			Ctx.idleAt = nil
			local _, _, climber = getCharacter()
			if Live.topPart and (Live.topPart.Position - climber.Position).Magnitude <= 20 then
				return "exit"
			end
			if FarmState.options.slideWhen == "Stamina Empty" and type(Live.stamina) == "number" and Live.stamina <= 0 then
				return "exit"
			end
			return nil
		end
		if Live.sliding then
			Ctx.idleAt = nil
			return nil
		end
		if not Ctx.idleAt then
			Ctx.idleAt = os.clock()
		end
		if os.clock() - Ctx.idleAt < Data.Slide.IdleGap or Live.anim == "Dance" then
			return nil
		end
		if Live.topReady then
			if not Live.topPart then
				notifyOnce("topPart", "Auto Get Coin", "Unverified: Top part not found")
				return nil
			end
			return "top"
		end
		if not Live.racePart then
			notifyOnce("racePart", "Auto Get Coin", "Unverified: Race part not found")
			return nil
		end
		return "start"
	end

	function Actions.AutoCoin.run(char, hum, root, target, abort)
		if target == "exit" then
			if not Live.climbing or not Live.slide then
				return false, "cancelled"
			end
			local ok = pcall(function()
				Live.slide.ExitClimbEarly()
			end)
			if not ok then
				return false, "game slide function unavailable"
			end
			if waitState(6, abort, function()
				return Live.sliding
			end) then
				Ctx.slides = Ctx.slides + 1
				return true, nil, true
			end
			return false, "slide did not start"
		end
		local part = target == "top" and Live.topPart or Live.racePart
		if not part then
			return false, "part missing"
		end
		local pos = part.Position + Vector3.new(target == "top" and Data.Slide.TopOffset or 0, 0, 0)
		FarmState.action = target == "top" and "Starting slide" or "Starting climb"
		local ok, reason = moveTo(pos, {method = "Teleport", check = abort, speed = Data.Slide.MaxClimbSpeed})
		if not ok then
			return false, reason
		end
		local wanted = target == "top" and "sliding" or "climbing"
		if waitState(6, abort, function()
			return Live[wanted]
		end) then
			if target == "top" then
				Ctx.slides = Ctx.slides + 1
			else
				Ctx.climbs = Ctx.climbs + 1
			end
			return true, nil, true
		end
		if target == "top" and Live.slide and Live.topReady then
			pcall(function()
				Live.slide.TrySlideFromTop()
			end)
			if waitState(4, abort, function()
				return Live.sliding
			end) then
				Ctx.slides = Ctx.slides + 1
				return true, nil, true
			end
		end
		return false, target == "top" and "slide did not start" or "climb did not start"
	end

	Actions.AutoTutorial = {name = "AutoTutorial", priority = 45, chain = true, moves = true}
	function Actions.AutoTutorial.keyOf(target)
		return target
	end
	function Actions.AutoTutorial.canRun()
		if not getCharacter() or Live.tutDone or not Live.tutInfo then
			return nil
		end
		local info = Live.tutInfo[3]
		if info ~= "startSwim" then
			local hint = Data.TutorialHints[info]
			if hint then
				notifyOnce("tut_" .. tostring(Live.tutInfo[1]), "Auto Tutorial", hint)
			end
			return nil
		end
		local pos = Live.targets.Tutorial_StartSwim
		if not pos then
			notifyOnce("tutTarget", "Auto Tutorial", "Unverified: tutorial target not found")
			return nil
		end
		local char, hum, root = getCharacter()
		if (root.Position - pos).Magnitude < Data.Slide.NearCheck then
			return nil
		end
		return "Tutorial_StartSwim"
	end

	function Actions.AutoTutorial.run(char, hum, root, target, abort)
		local pos = Live.targets[target]
		local before = Live.tutInfo and Live.tutInfo[1] or nil
		if not pos then
			return false, "target missing"
		end
		FarmState.action = "Tutorial"
		local ok, reason = moveTo(pos, {check = abort})
		FarmState.action = "Idle"
		if not ok then
			return false, reason
		end
		if waitState(6, abort, function()
			return Live.tutInfo == nil or Live.tutInfo[1] ~= before
		end) then
			return true, nil, true
		end
		return false, "tutorial step unchanged"
	end

	Lines.nextCar = function()
		local owned = Live.owned
		if not owned then
			return nil
		end
		for _, car in ipairs(Data.Cars) do
			if table.find(owned, car[1]) == nil and (car[6] == nil or table.find(owned, car[6]) ~= nil) then
				return car
			end
		end
		return nil
	end

	Actions.AutoCar = {name = "AutoCar", priority = 30, chain = true, moves = false}
	function Actions.AutoCar.keyOf(target)
		return target
	end
	function Actions.AutoCar.canRun()
		local car = Lines.nextCar()
		if not car or not Live.store then
			return nil
		end
		local price = Data.price(car[3])
		if type(price) ~= "number" or type(Live.cash) ~= "number" or Live.cash < price then
			return nil
		end
		return car[1]
	end

	function Actions.AutoCar.run(char, hum, root, target, abort)
		local ok, res = sendWhenReady("buy_car", abort, target)
		if not ok then
			return false, res
		end
		if res ~= true then
			return false, "BuyCar refused"
		end
		if waitState(6, abort, function()
			return type(Live.owned) == "table" and table.find(Live.owned, target) ~= nil
		end) then
			return true, nil, true
		end
		return false, "car not owned after purchase"
	end

	Lines.selectedEgg = function()
		for _, egg in ipairs(Data.Eggs) do
			if egg[1] == FarmState.egg then
				return egg
			end
		end
		return Data.Eggs[1]
	end

	Actions.AutoEgg = {name = "AutoEgg", priority = 20, chain = true, moves = false}
	function Actions.AutoEgg.keyOf(target)
		return target
	end
	function Actions.AutoEgg.canRun()
		if not Live.store then
			return nil
		end
		local egg = Lines.selectedEgg()
		local price = egg and Data.price(egg[3]) or nil
		if not egg or type(price) ~= "number" or type(Live.cash) ~= "number" or Live.cash < price then
			return nil
		end
		if type(Live.bagNum) == "number" and type(Live.petCount) == "number" and Live.bagNum > 0 and Live.bagNum < Live.petCount + 1 then
			notifyOnce("bagFull", "Auto Hatch Eggs", "Pet bag is full")
			return nil
		end
		return egg[1]
	end

	function Actions.AutoEgg.run(char, hum, root, target, abort)
		local before, pets = Live.cash, Live.petCount
		local ok, res = sendWhenReady("roll_egg", abort, target, 1, false)
		if not ok then
			return false, res
		end
		if waitState(6, abort, function()
			return (type(Live.cash) == "number" and type(before) == "number" and Live.cash < before) or (type(pets) == "number" and Live.petCount ~= pets)
		end) then
			return true, nil, true
		end
		return false, "egg did not hatch"
	end

	Lines.stateText = function()
		if Live.climbing then
			return "Climbing"
		elseif Live.sliding then
			return "Sliding"
		elseif Live.anim == "Dance" then
			return "Dancing"
		elseif Live.topReady then
			return "At Top"
		end
		return "Idle"
	end

	Lines.raceLines = function()
		local row = Data.Worlds.Rows[Live.worldId] or Data.Worlds.Rows[1]
		local gained = type(Live.cash) == "number" and type(Ctx.cashStart) == "number" and Live.cash - Ctx.cashStart or 0
		local stamina = type(Live.stamina) == "number" and (string.format("%.0f", Live.stamina) .. "%") or "unknown"
		return {{"State", Lines.stateText()}, {"Action", FarmState.action}, {"Cash", fmt(Live.cash or 0)}, {"Cash gained", fmt(gained)}, {"Stamina", stamina}, {"World", tostring(Live.worldId) .. " (x" .. tostring(row[3]) .. " coins)"}, {"Climbs", tostring(Ctx.climbs)}, {"Slides", tostring(Ctx.slides)}, {"Move method", FarmState.options.coinMethod}, {"Slide when", FarmState.options.slideWhen}, {"Speed boost", "every " .. tostring(Data.Slide.BoostCooldown) .. " s while climbing"}, {"Max climb speed", tostring(Data.Slide.MaxClimbSpeed)}}
	end

	Lines.goalLines = function()
		local car = Lines.nextCar()
		local affordable = car and type(Live.cash) == "number" and Live.cash >= (Data.price(car[3]) or 0)
		local carText = car and (car[2] .. ": " .. car[3] .. " cash, speed +" .. car[4] .. (affordable and ", affordable" or "")) or "all cash cars owned"
		local egg = Lines.selectedEgg()
		local tut = Live.tutDone and "complete" or (Live.tutInfo and (tostring(Live.tutInfo[1]) .. "/" .. tostring(#Data.Tutorial) .. " " .. Live.tutInfo[3]) or "unknown")
		return {{"Cash", fmt(Live.cash or 0)}, {"Next car", carText}, {"Selected egg", egg[2] .. ": " .. egg[3] .. " cash"}, {"Tutorial", tut}, {"Cars owned", tostring(Live.owned and #Live.owned or 0)}, {"Pets", tostring(Live.petCount or "unknown")}}
	end

	Lines.progressLines = function()
		local info = not Live.tutDone and Live.tutInfo or nil
		local hint = info and Data.TutorialHints[info[3]] or nil
		local required = Live.tutDone and "none" or (hint or (info and "run the climb and slide loop" or "unknown"))
		local group = Live.groupDone and "claimed" or (Ctx.inGroup == false and "not in group" or "ready")
		return {{"Tutorial", Live.tutDone and "complete" or (info and (tostring(info[1]) .. " of " .. tostring(#Data.Tutorial) .. ", " .. info[3]) or "unknown")}, {"Required action", required}, {"Online rewards ready", tostring(#Live.online)}, {"Daily rewards ready", tostring(#Live.daily)}, {"Group reward", group}, {"Skips offered by the game", "none"}, {"Blocked", next(FarmState.blocks) and "a category is paused" or "none"}}
	end

	Lines.powerLines = function()
		local names = {}
		for _, key in ipairs({"Particles", "PostEffects", "LowQuality", "FreezePlayers", "Pause3D"}) do
			if Power.powerOn(key) then
				names[#names + 1] = key
			end
		end
		return {{"Active savers", #names > 0 and table.concat(names, ", ") or "none"}, {"Instances disabled", tostring(Power.count)}, {"FPS cap", FarmState.PowerSaver.fps}}
	end

	Build.buildCoins = function(tab)
		tab:CreateSection({Name = "Auto Get Coin"})
		UIf.addToggle(tab, "Auto Get Coin", "AutoCoin", nil, "Teleports and holds the game speed boost")
		UIf.addToggle(tab, "Auto Progress (Master)", "Master")
		UIf.addToggle(tab, "Auto Win", "AutoWin", function(state)
			if state then
				for _, key in ipairs({"AutoCoin", "Master", "AutoTutorial"}) do
					local other = Ctx.ui.toggles[key]
					if other then
						pcall(function()
							other:Set(false)
						end)
					end
				end
			end
		end, "Teleports to the race trophy")
		local climbStart, lastStart, lastTouch = nil, 0, 0
		setLoop("AutoWin", function()
			return isEnabled("AutoWin")
		end, function()
			return 0.1
		end, function()
			snapshot()
			local char, hum, root = getCharacter()
			if not root or Live.sliding then
				climbStart = nil
				return
			end
			local now = os.clock()
			if not Live.climbing then
				climbStart = nil
				if Live.racePart and Live.anim ~= "Dance" and now - lastStart >= 1 then
					lastStart = now
					moveTo(Live.racePart.Position, {method = "Teleport"})
				end
				return
			end
			climbStart = climbStart or now
			local scene = S.Workspace:FindFirstChild(Data.Paths.WorldScene)
			local world = scene and scene:FindFirstChild(tostring(Live.worldId))
			local trophy = world and world:FindFirstChild(Data.Paths.Trophy, true)
			if not trophy or not (trophy:IsA("BasePart") or trophy:IsA("Model")) then
				notifyOnce("trophy", "Auto Win", "Trophy part not found")
				return
			end
			if now - lastTouch >= 1 then
				lastTouch = now
				root.CFrame = CFrame.new(trophy:GetPivot().Position) * root.CFrame.Rotation
			end
			if now - climbStart >= 3 and Live.slide then
				climbStart = now
				pcall(function()
					Live.slide.ExitClimbEarly()
				end)
			end
		end)
		local force = 300
		local slider = tab:CreateSlider({Name = "Forced Climb Speed", Range = {0, 2000}, Increment = 10, CurrentValue = 300, Suffix = " studs/s", Flag = "DC_ForceClimb", Callback = function(value)
			force = value
		end})
		force = slider:Get() or 300
		track(S.RunService.Heartbeat:Connect(function(dt)
			if not isEnabled("AutoCoin") or force <= 0 or S.LP:GetAttribute("IsRaceClimbing") ~= true then
				return
			end
			local char, hum, root = getCharacter()
			local top = Live.topPart
			if not root or not top or not top.Parent then
				return
			end
			local offset = top.Position - root.Position
			local distance = offset.Magnitude
			if distance > 15 then
				root.CFrame = root.CFrame + offset.Unit * math.min(force * dt, distance - 15)
			end
		end))
		local when = tab:CreateDropdown({Name = "Slide When", Options = {"Stamina Empty", "Reach Top"}, CurrentOption = "Stamina Empty", Flag = "DC_SlideWhen", Callback = function(value)
			FarmState.options.slideWhen = value
		end})
		FarmState.options.slideWhen = when.State() or "Stamina Empty"
		tab:CreateSection({Name = "Status"})
		UIf.paragraph(tab, "Race Status", "Loading", function()
			UIf.setText("Race Status", Lines.raceLines())
		end)
		UIf.paragraph(tab, "Next Goal", "Loading", function()
			UIf.setText("Next Goal", Lines.goalLines())
		end)
	end

	Build.buildShops = function(tab)
		tab:CreateSection({Name = "Cars and Pets"})
		UIf.addToggle(tab, "Auto Buy Next Car", "AutoCar")
		UIf.addToggle(tab, "Auto Hatch Eggs", "AutoEgg")
		local names = {}
		for _, egg in ipairs(Data.Eggs) do
			names[#names + 1] = egg[2]
		end
		local drop = tab:CreateDropdown({Name = "Egg", Options = names, CurrentOption = names[1], Flag = "DC_Egg", Callback = function(value)
			for _, egg in ipairs(Data.Eggs) do
				if egg[2] == value then
					FarmState.egg = egg[1]
				end
			end
		end})
		Ctx.ui.drops.Egg = drop
		local current = drop.State()
		for _, egg in ipairs(Data.Eggs) do
			if egg[2] == current then
				FarmState.egg = egg[1]
			end
		end
		UIf.addToggle(tab, "Auto Equip Best Pets", "AutoEquip")
	end

	Build.buildSkip = function(tab)
		tab:CreateSection({Name = "Tutorial"})
		local tut = UIf.addToggle(tab, "Auto Tutorial", "AutoTutorial", nil, "Normal completion only")
		tab:CreateSection({Name = "Free Rewards"})
		local online = UIf.addToggle(tab, "Auto Claim Online Rewards", "AutoOnline")
		local daily = UIf.addToggle(tab, "Auto Claim Daily Rewards", "AutoDaily")
		local group = UIf.addToggle(tab, "Auto Claim Group Reward", "AutoGroup")
		UIf.paragraph(tab, "Progress Status", "Loading", function()
			UIf.setText("Progress Status", Lines.progressLines())
		end)
		local list = {online, daily, group, tut}
		for i = 1, #list do
			Ctx.defaultOn[#Ctx.defaultOn + 1] = list[i]
		end
	end

	Build.refreshEntities = function()
		local drop = Ctx.ui.drops.Entity
		if not drop or not Live.targets then
			return
		end
		local list = {}
		for _, name in ipairs(Data.Paths.TutorialTargets) do
			if Live.targets[name] then
				list[#list + 1] = name
			end
		end
		local key = table.concat(list, ",")
		if key ~= Ctx.entityKey then
			Ctx.entityKey = key
			drop:Refresh(#list > 0 and list or {"None"}, true)
			local now = drop.State()
			FarmState.entity = table.find(list, now) and now or nil
		end
	end

	Build.moveToSelected = function()
		local name = FarmState.entity
		local pos = name and Live.targets and Live.targets[name] or nil
		if not pos then
			notify("Move To Selected", "Unverified: location not found")
			return
		end
		submit("MoveToSelected", pos, 55, manualRun, true)
	end

	local function setup()
		Ctx.statusFns = {}
		Ctx.defaultOn = {}
		local folder = resolve(S.ReplicatedStorage, Data.Paths.RemoteFolder)
		Remotes.Folder = folder
		local found, missing, seen = 0, {}, {}
		for _, entry in pairs(Schema) do
			if not seen[entry.remote] then
				seen[entry.remote] = true
				local remote = folder and folder:FindFirstChild(entry.remote) or nil
				if remote then
					Remotes[entry.remote] = remote
					found = found + 1
				else
					missing[#missing + 1] = entry.remote
				end
			end
		end
		if next(Schema) then
			notify("Remotes", tostring(found) .. " remotes found" .. (#missing > 0 and (", missing: " .. table.concat(missing, ", ", 1, math.min(3, #missing))) or ""))
		end
		local Builders = {{"Statistics", Build.buildStats}, {"Coins", Build.buildCoins}, {"Cars and Pets", Build.buildShops}, {"Progress Skip", Build.buildSkip}, {"Teleport", Build.buildTeleport}, {"Animations", Build.buildAnimations}, {"Utils", Build.buildUtils}}
		for i = 1, #Builders do
			local built, err = pcall(function()
				local tab = Gui:CreateTab({Name = Builders[i][1]})
				if not tab then
					return
				end
				Handle.Tabs[Builders[i][1]] = tab
				if not Handle.Tab then
					Handle.Tab = tab
				end
				Builders[i][2](tab)
			end)
			if not built then
				notify("Framework", "Tab " .. Builders[i][1] .. " failed: " .. tostring(err))
			end
		end
		local tab = Handle.Tabs.Statistics
		if tab then
			pcall(function()
				Gui:SelectTab(tab)
			end)
		end
		Build.wire()
		for i = 1, #Ctx.loops do
			startLoop(Ctx.loops[i])
		end
		snapshot()
		for i = 1, #Ctx.defaultOn do
			pcall(function()
				Ctx.defaultOn[i]:Set(true)
			end)
		end
	end

	local ok, err = pcall(setup)
	if not ok then
		notify("Framework", "Setup failed: " .. tostring(err))
	end

	return Handle
end

return Framework