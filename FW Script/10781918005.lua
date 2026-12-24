local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Lighting = game:GetService("Lighting")
	local GuiService = game:GetService("GuiService")
	local CoreGui = game:GetService("CoreGui")
	local LP = Players.LocalPlayer

	local Handle = {Tabs = {}, Unloaded = false}
	local cleanups, conns = {}, {}

	local function onCleanup(fn)
		cleanups[#cleanups + 1] = fn
	end

	local function track(conn)
		conns[#conns + 1] = conn
		return conn
	end

	local env = _G
	pcall(function()
		if typeof(getgenv) == "function" then env = getgenv() end
	end)

	local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, MaxStepAttempts = 2, PowerStepCap = 150}

	local S = {
		flags = {}, anim = {Cutscene = false}, power = {All = false, Particles = false, Post = false, Quality = false, Freeze = false, Render = false, Fps = "Default"},
		sel = {Method = "Click To Move", Destination = "Punch Strip", Timing = "Perfect", Session = "60s"},
		num = {Speed = 1, Arrive = 4, Timeout = 20}, marker = true, path = false, click = false,
		status = "Idle", action = "None",
		game = nil, bubble = nil, trainStart = nil, equipPunches = -1,
		tutorial = {paused = false, fails = 0, step = 0, reason = "None"},
		skipped = 0,
	}

	local GD = {
		Centres = {-112, -56, 0, 56, 112},
		Station = {tiers = 21, first = 1, cost = 60, growth = 58, late = 9},
		Glove = {count = 20, first = 10, cost = 400, growth = 58, late = 9},
		Capacity = {start = 4, step = 2, max = 30, cost = 300, growth = 250, late = 6},
		LateGrowth = 2.45,
		CommunityGroup = 262318300,
		Timing = {Perfect = 20, Excellent = 16, Good = 10},
		Session = {["30s"] = 30, ["60s"] = 60, ["120s"] = 120, ["300s"] = 300},
		Tutorial = {
			steps = 8,
			{"Punch", "Punch the wall"}, {"Equip", "Place your animal"}, {"Station", "Buy the first punching bag"},
			{"Train", "Step on the training circle"}, {"Train", "Reach Level 3"}, {"Stop", "Stop training"},
			{"Glove", "Buy a better glove"}, {"Punch", "Punch again"},
		},
		Places = {"Punch Strip", "Training Ring", "Station Upgrade", "Glove Stand", "Capacity Board"},
		Inferred = {GloveStandFront = 6},
	}

	function GD.stationCost(n)
		local d = GD.Station
		if n <= 1 then return d.first end
		return math.round(d.cost * d.growth ^ (n - 2) * GD.LateGrowth ^ math.max(0, n - d.late))
	end

	function GD.gloveCost(n)
		local d = GD.Glove
		if n <= 2 then return d.first end
		return d.cost * d.growth ^ (n - 2) * GD.LateGrowth ^ math.max(0, n - d.late)
	end

	function GD.capacityCost(n)
		local d = GD.Capacity
		return math.round(d.cost * d.growth ^ (n - 1) * GD.LateGrowth ^ math.max(0, n - d.late))
	end

	local function schema(kind, params, minInterval, status)
		return {kind = kind, params = params, minInterval = math.max(0.1, minInterval), status = status}
	end

	local RS = {
		State = schema("Listen", {}, 0.1, "verified"),
		Bubble = schema("Listen", {}, 0.1, "verified"),
		BubbleTap = schema("Event", {{name = "id", type = "number"}}, 4, "verified"),
		EquipBest = schema("Event", {}, 5, "verified"),
		BuyStationTier = schema("Event", {{name = "tier", type = "number"}}, 69, "verified"),
		BuyGlove = schema("Event", {{name = "glove", type = "number"}}, 3, "verified"),
		EquipGlove = schema("Event", {{name = "glove", type = "number"}}, 3, "verified"),
		BuyCapacity = schema("Event", {{name = "level", type = "number"}}, 3, "verified"),
		ClaimDaily = schema("Event", {}, 10, "verified"),
		ClaimFree = schema("Event", {}, 10, "verified"),
		ClaimOffline = schema("Event", {}, 10, "verified"),
		ClaimCommunity = schema("Function", {}, 60, "verified"),
		WinterQuest = schema("Function", {{name = "period", type = "string", values = {"hour", "day"}}, {name = "index", type = "number"}}, 3, "verified"),
	}
	for name, entry in pairs(RS) do entry.path = "ReplicatedStorage.Remotes." .. name end

	local function notify(title, content, duration)
		pcall(function() Gui:Notify({Title = title, Content = content, Duration = duration or 4}) end)
	end

	local once = {}
	local function notifyOnce(key, title, content)
		if not once[key] then
			once[key] = true
			notify(title, content)
		end
	end

	local generation = {}
	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local mine = generation[name]
		task.spawn(function()
			while not Handle.Unloaded and generation[name] == mine do
				if isActive() then
					local ok, err = pcall(fn)
					if not ok then warn("[Framework]", name, err) end
				end
				task.wait(intervalFn())
			end
		end)
	end

	local function every(name, seconds, fn)
		setLoop(name, function() return true end, function() return seconds end, fn)
	end

	local function resolve(node, ...)
		for _, key in ipairs({...}) do
			if not node then return nil end
			node = node:FindFirstChild(key)
		end
		return node
	end

	local function getCharacter()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then return char, hum, root end
		return nil
	end

	local function sleep(seconds, alive)
		local stop = os.clock() + seconds
		while os.clock() < stop do
			if alive and not alive() then return false end
			task.wait(math.min(0.1, math.max(0.03, stop - os.clock())))
		end
		return not alive or alive()
	end

	local function waitFor(check, seconds, alive)
		local stop = os.clock() + seconds
		repeat
			if check() then return true end
			task.wait(0.1)
		until os.clock() >= stop or (alive and not alive())
		return check() and true or false
	end

	local Remotes, lastFire = {}, {}

	local function fire(remote, ...)
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			local done, ok, result = false, false, nil
			task.spawn(function()
				ok, result = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
				done = true
			end)
			waitFor(function() return done end, C.InvokeTimeout)
			if not done then return false, "timeout" end
			return ok, result
		end
		return pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
	end

	local function gate(name, ...)
		local remote, entry = Remotes[name], RS[name]
		if not remote then
			notifyOnce("missing" .. name, "Missing Remote", name)
			return false, "missing"
		end
		if Handle.Unloaded then return false, "unloaded" end
		if lastFire[name] and os.clock() - lastFire[name] < entry.minInterval then return false, "rate" end
		lastFire[name] = os.clock()
		return fire(remote, ...)
	end

	local function fireWhenReady(alive, name, ...)
		local wait = (lastFire[name] or -1e9) + RS[name].minInterval - os.clock()
		if wait > 0 and not sleep(wait + 0.05, alive) then return false, "cancelled" end
		return gate(name, ...)
	end

	local vim
	pcall(function() vim = game:GetService("VirtualInputManager") end)

	local function playerGui()
		return LP:FindFirstChildOfClass("PlayerGui")
	end

	local function screen(name)
		local pg = playerGui()
		local gui = pg and pg:FindFirstChild(name)
		if gui and gui.Enabled then return gui end
		return nil
	end

	local function shown(obj)
		while obj and obj:IsA("GuiObject") do
			if not obj.Visible then return false end
			obj = obj.Parent
		end
		return true
	end

	local function findText(screenName, pattern)
		local gui = screen(screenName)
		if gui then
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("TextLabel") and string.match(d.Text, pattern) and shown(d) then return d, gui end
			end
		end
		return nil
	end

	local function press(key)
		if not vim then return false end
		return pcall(function()
			vim:SendKeyEvent(true, key, false, game)
			task.wait(0.03)
			vim:SendKeyEvent(false, key, false, game)
		end)
	end

	local function click(x, y)
		if not vim then return false end
		return pcall(function()
			vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
			task.wait(0.03)
			vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
		end)
	end

	local function clickLabel(screenName, pattern)
		local node, gui = findText(screenName, pattern)
		while node and node:IsA("GuiObject") and not node:FindFirstChildOfClass("TextButton") do node = node.Parent end
		if node and node:IsA("GuiObject") then
			local point = node.AbsolutePosition + node.AbsoluteSize / 2
			if not gui.IgnoreGuiInset then point += GuiService:GetGuiInset() end
			return click(point.X, point.Y)
		end
		return false
	end

	local function freePoint()
		local view = workspace.CurrentCamera.ViewportSize
		local window = resolve(CoreGui, "BulbGui", "Shadow")
		for _, f in ipairs({Vector2.new(0.3, 0.7), Vector2.new(0.7, 0.7), Vector2.new(0.5, 0.88), Vector2.new(0.12, 0.6)}) do
			local p = view * f
			local blocked = false
			if window and window.Visible then
				local a, b = window.AbsolutePosition, window.AbsolutePosition + window.AbsoluteSize
				blocked = p.X >= a.X and p.X <= b.X and p.Y >= a.Y and p.Y <= b.Y
			end
			if not blocked then return p end
		end
		return view * 0.05
	end

	local function meterOpen()
		return screen("PunchMeter") ~= nil
	end

	local function punching()
		return LP:GetAttribute("Punching") == true
	end

	local function cinematic()
		return punching() and not meterOpen()
	end

	local function training()
		return LP:GetAttribute("Training") == true
	end

	local Move = {token = 0, tween = nil, ended = 0}

	function Move.stop()
		Move.token += 1
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
			Move.tween = nil
		end
		local _, hum, root = getCharacter()
		if hum then pcall(function() hum:MoveTo(root.Position) end) end
	end

	local function flat(a, b)
		return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
	end

	local function walkPoint(target, arrive, alive)
		local _, hum, root = getCharacter()
		if not hum then return false end
		local stop, issued, finished = os.clock() + S.num.Timeout, 0, false
		local conn = hum.MoveToFinished:Connect(function() finished = true end)
		local reached = false
		while os.clock() < stop and alive() do
			if flat(root.Position, target) <= arrive then
				reached = true
				break
			end
			if finished or os.clock() - issued > 1.5 then
				finished, issued = false, os.clock()
				hum:MoveTo(target)
			end
			task.wait(0.1)
		end
		conn:Disconnect()
		return reached
	end

	local function walk(target, arrive, alive)
		if S.path then
			local _, _, root = getCharacter()
			if not root then return false end
			local ok, points = pcall(function()
				local path = PathfindingService:CreatePath()
				path:ComputeAsync(root.Position, target)
				return path.Status == Enum.PathStatus.Success and path:GetWaypoints() or nil
			end)
			if ok and points then
				for i = 2, #points - 1 do
					if not walkPoint(points[i].Position, 4, alive) then break end
				end
			end
		end
		return walkPoint(target, arrive, alive)
	end

	local function tweenTo(target, alive)
		local _, hum, root = getCharacter()
		if not hum then return false end
		if Move.tween then
			Move.tween:Cancel()
			Move.tween:Destroy()
		end
		local speed = math.max(1, hum.WalkSpeed) * S.num.Speed
		local duration = (target - root.Position).Magnitude / speed
		local goal = CFrame.new(target) * (root.CFrame - root.CFrame.Position)
		local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = goal})
		Move.tween = tween
		tween:Play()
		local ok = sleep(duration, alive)
		if Move.tween == tween then
			tween:Cancel()
			tween:Destroy()
			Move.tween = nil
		end
		return ok
	end

	local function moveTo(target, options)
		local alive = options.alive
		local arrive = options.arrive or S.num.Arrive
		local _, _, root = getCharacter()
		if not root or not alive() then return false end
		local token = Move.token
		local function live() return alive() and Move.token == token end
		if flat(root.Position, target) <= arrive then return true end
		local method = S.sel.Method
		if method == "Click To Move" then
			if walk(target, arrive, live) then return true end
			if not live() then return false end
			method = "Tween"
		end
		if method == "Teleport" then
			local _, _, now = getCharacter()
			if not now then return false end
			now.CFrame = CFrame.new(target) * (now.CFrame - now.CFrame.Position)
		elseif not tweenTo(target, live) then
			return false
		end
		local ok = sleep(C.PostMoveDelay, live)
		Move.ended = os.clock()
		return ok
	end

	local function plot()
		for i = 1, #GD.Centres do
			local model = resolve(workspace, "Hub", "Plots", "Plot" .. i)
			if model and model:GetAttribute("Owner") == LP.UserId then return i end
		end
		return nil
	end

	local function place(name)
		local _, _, root = getCharacter()
		if name == "Punch Strip" then
			local zone = resolve(workspace, "World", "StripZone")
			if not zone or not root then return nil end
			local half = math.max(0, zone.Size.X / 2 - 6)
			local x = math.clamp(root.Position.X, zone.Position.X - half, zone.Position.X + half)
			return Vector3.new(x, 11, zone.Position.Z)
		end
		local i = plot()
		if not i then return nil end
		local cx = GD.Centres[i]
		if name == "Training Ring" then
			return Vector3.new(13.4 - cx, 11, -54.5)
		elseif name == "Station Upgrade" then
			return Vector3.new(8.5 - cx, 11, -46)
		elseif name == "Glove Stand" then
			return Vector3.new(-(cx + 11) + GD.Inferred.GloveStandFront, 11, -61)
		elseif name == "Capacity Board" then
			return Vector3.new(9 - cx, 11, -62)
		end
		return nil
	end

	local function free(alive)
		if meterOpen() then
			clickLabel("PunchMeter", "^BACK$")
			if not waitFor(function() return not meterOpen() end, 3, alive) then return false end
			waitFor(function() return not punching() end, 3, alive)
		end
		if punching() then return false end
		if training() then
			press(Enum.KeyCode.Space)
			if not waitFor(function() return not training() end, 4, alive) then return false end
			sleep(0.6, alive)
		end
		return alive()
	end

	local function flag(name)
		return S.flags[name] == true
	end

	local CHAIN = {Punch = true, Catch = true, Train = true, Equip = true, Bubble = true, Station = true, Glove = true, EquipGlove = true, Capacity = true}

	local function isEnabled(name)
		return flag(name) or (flag("Master") and CHAIN[name] == true)
	end

	local function tutorialActive()
		local st = S.game
		return (flag("Tutorial") or flag("Master")) and st ~= nil and type(st.tutorial) == "number" and st.tutorial < GD.Tutorial.steps and not S.tutorial.paused
	end

	local function num(key)
		return S.game and tonumber(S.game[key]) or nil
	end

	local Next = {}

	function Next.Station()
		local have = num("station")
		if have and have < GD.Station.tiers then return have + 1, GD.stationCost(have + 1) end
		return nil
	end

	function Next.Glove()
		local have = num("glove")
		if have and have < GD.Glove.count then return have + 1, GD.gloveCost(have + 1) end
		return nil
	end

	function Next.Capacity()
		local have = num("capacity")
		local d = GD.Capacity
		if have and have < (d.max - d.start) // d.step then return have + 1, GD.capacityCost(have + 1) end
		return nil
	end

	local function affordable(kind)
		local level, cost = Next[kind]()
		local money = num("money")
		if level and money and money >= cost then return level, cost end
		return nil
	end

	local function punchDue()
		if not isEnabled("Train") or (num("station") or 0) < 1 then return true end
		return S.trainStart ~= nil and os.clock() - S.trainStart >= GD.Session[S.sel.Session]
	end

	local Actions = {}

	Actions[1] = {name = "Punch", canRun = function(forced)
		if not vim or not S.game or cinematic() then return false end
		return meterOpen() or forced or punchDue()
	end, run = function(alive)
		if not meterOpen() then
			if not free(alive) then return false end
			local target = place("Punch Strip")
			if not target or not moveTo(target, {alive = alive, arrive = 3}) then return false end
			if not waitFor(meterOpen, 4, alive) then
				moveTo(target - Vector3.new(0, 0, 22), {alive = alive, arrive = 3})
				sleep(0.8, alive)
				if not moveTo(target, {alive = alive, arrive = 3}) or not waitFor(meterOpen, 5, alive) then return false end
			end
		end
		local stop = os.clock() + 20
		while os.clock() < stop and alive() and meterOpen() do
			local label = findText("PunchMeter", "^%+%d+$")
			local value = label and tonumber(string.match(label.Text, "%d+"))
			if value and value >= GD.Timing[S.sel.Timing] then
				press(Enum.KeyCode.Space)
				if waitFor(function() return not meterOpen() end, 3, alive) then
					S.trainStart = nil
					return true
				end
			else
				task.wait()
			end
		end
		return false
	end}

	Actions[2] = {name = "Stop", canRun = function()
		return vim ~= nil and training()
	end, run = free}

	Actions[3] = {name = "Station", canRun = function()
		return affordable("Station") ~= nil and not cinematic()
	end, run = function(alive)
		if not free(alive) then return false end
		local level = affordable("Station")
		if not level then return false end
		if level > 1 then
			local target = place("Station Upgrade")
			if not target or not moveTo(target, {alive = alive}) then return false end
		end
		if not fireWhenReady(alive, "BuyStationTier", level) then return false end
		return waitFor(function() return (num("station") or 0) >= level end, 5, alive)
	end}

	local function purchase(kind, placeName, remote, key)
		return {name = kind, canRun = function()
			return affordable(kind) ~= nil and not cinematic()
		end, run = function(alive)
			if not free(alive) then return false end
			local target = place(placeName)
			if not target or not moveTo(target, {alive = alive}) then return false end
			local level = affordable(kind)
			if not level or not fireWhenReady(alive, remote, level) then return false end
			return waitFor(function() return (num(key) or 0) >= level end, 5, alive)
		end}
	end

	Actions[4] = purchase("Glove", "Glove Stand", "BuyGlove", "glove")
	Actions[5] = purchase("Capacity", "Capacity Board", "BuyCapacity", "capacity")

	Actions[6] = {name = "Train", canRun = function(forced)
		if not vim or training() or cinematic() or (num("station") or 0) < 1 then return false end
		return forced or not isEnabled("Punch") or not punchDue()
	end, run = function(alive)
		if not free(alive) then return false end
		local target = place("Training Ring")
		if not target then return false end
		if not moveTo(target + Vector3.new(0, 0, 11), {alive = alive, arrive = 2}) then return false end
		sleep(0.5, alive)
		if not moveTo(target, {alive = alive, arrive = 2}) then return false end
		if not waitFor(training, 5, alive) then return false end
		S.trainStart = S.trainStart or os.clock()
		return true
	end}

	local byName = {}
	for _, a in ipairs(Actions) do byName[a.name] = a end

	local Seq = {queue = {}, current = nil, origin = nil}

	function Seq.submit(job)
		if Handle.Unloaded then return false end
		if Seq.current and Seq.current.owner == job.owner and not Seq.current.cancelled then return false end
		for _, q in ipairs(Seq.queue) do
			if q.owner == job.owner then return false end
		end
		job.queued = os.clock()
		table.insert(Seq.queue, job)
		return true
	end

	function Seq.remove(test)
		for i = #Seq.queue, 1, -1 do
			if test(Seq.queue[i]) then table.remove(Seq.queue, i) end
		end
	end

	function Seq.cancel(test)
		Seq.remove(test)
		if Seq.current and test(Seq.current) then
			Seq.current.cancelled = true
			Move.stop()
		end
	end

	local function movingEnabled()
		return flag("Master") or flag("Tutorial") or flag("Punch") or flag("Train") or flag("Station") or flag("Glove") or flag("Capacity")
	end

	local function score(job)
		if job.prio == 1 then return 1 + math.min(1, (os.clock() - job.queued) / 30) end
		return job.prio
	end

	local function sequencerStep()
		local best
		for i, job in ipairs(Seq.queue) do
			if not best or score(job) > score(Seq.queue[best]) or (score(job) == score(Seq.queue[best]) and job.queued < Seq.queue[best].queued) then best = i end
		end
		if not best then
			if Seq.origin and not movingEnabled() and not cinematic() then
				local target = Seq.origin
				Seq.origin = nil
				Seq.submit({owner = "Return", prio = 1, run = function(alive)
					return free(alive) and moveTo(target, {alive = alive})
				end})
			end
			return
		end
		local job = table.remove(Seq.queue, best)
		local _, _, root = getCharacter()
		if not root then return end
		if job.chain and not Seq.origin then Seq.origin = root.Position end
		Seq.current = job
		job.cancelled = false
		local deadline, character = os.clock() + C.JobTimeout, LP.Character
		local function alive()
			return not job.cancelled and not Handle.Unloaded and os.clock() < deadline and LP.Character == character and getCharacter() ~= nil
		end
		S.action = job.owner
		local ok, result = pcall(job.run, alive)
		if not ok then warn("[Framework]", job.owner, result) end
		Seq.current, S.action = nil, "None"
		if job.requeue then
			job.requeue, job.cancelled = false, false
			Seq.submit(job)
		elseif job.after and not job.cancelled then
			job.after(ok and result == true)
		end
		if os.clock() - Move.ended > 0.2 then sleep(C.ActionDelay) end
	end

	local function tutorialStep()
		local st = S.tutorial
		local index = S.game.tutorial + 1
		if st.step ~= index then st.step, st.fails = index, 0 end
		local info = GD.Tutorial[index]
		if not info then return end
		local action = byName[info[1]]
		st.reason = "None"
		if not vim then
			st.reason = "Executor lacks input simulation"
		elseif action and action.canRun(true) then
			Seq.submit({owner = action.name, prio = 2, tutorial = true, chain = true, run = action.run, after = function(ok)
				if ok then
					st.fails = 0
				else
					st.fails += 1
					if st.fails >= C.MaxStepAttempts then
						st.paused = true
						notify("Tutorial Paused", "Step " .. index .. " failed. Toggle off and on to retry.")
					end
				end
			end})
		elseif action and (info[1] == "Station" or info[1] == "Glove") then
			st.reason = "Waiting for cash"
		end
	end

	local function orchestrate()
		if training() then
			S.trainStart = S.trainStart or os.clock()
		end
		if not S.game or not getCharacter() then return end
		if tutorialActive() then
			tutorialStep()
			return
		end
		for _, action in ipairs(Actions) do
			if isEnabled(action.name) and action.canRun() then
				Seq.submit({owner = action.name, prio = 1, chain = true, run = action.run})
			end
		end
	end

	local function claims()
		local st = S.game
		if not st then return end
		if flag("Free") then
			if type(st.daily) == "table" and tonumber(st.daily.left) == 0 then gate("ClaimDaily") end
			if st.freeDone == false and tonumber(st.free) and st.free <= 0 then gate("ClaimFree") end
			if type(st.away) == "table" then gate("ClaimOffline") end
			if st.community == false then
				local ok, member = pcall(function() return LP:IsInGroupAsync(GD.CommunityGroup) end)
				if ok and member then gate("ClaimCommunity") end
			end
		end
		local winter = st.winter
		if flag("Quest") and type(winter) == "table" and (tonumber(winter.left) or 0) > 0 then
			for _, period in ipairs({"hour", "day"}) do
				local data = winter[period]
				if type(data) == "table" and type(data.q) == "table" then
					local all = #data.q > 0
					for i, q in ipairs(data.q) do
						if q.done and not q.c then gate("WinterQuest", period, i) end
						all = all and q.c == true
					end
					if all and data.b == false then gate("WinterQuest", period, 0) end
				end
			end
		end
	end

	local function maintain()
		local st = S.game
		if not st then return end
		local wantEquip = isEnabled("Equip") or (tutorialActive() and st.tutorial == 1)
		if wantEquip and not punching() and (st.punches ~= S.equipPunches or (tutorialActive() and st.tutorial == 1)) then
			if gate("EquipBest") then S.equipPunches = st.punches end
		end
		if isEnabled("EquipGlove") and tonumber(st.glove) and tonumber(st.gloveOn) and st.gloveOn < st.glove then
			gate("EquipGlove", st.glove)
		end
		local b = S.bubble
		if b and isEnabled("Bubble") and training() then
			if os.clock() > b.expires then
				S.bubble = nil
			elseif gate("BubbleTap", b.id) then
				S.bubble = nil
			end
		end
	end

	local peaks = setmetatable({}, {__mode = "k"})
	local lastCatch = 0

	local function catchStep()
		if not (isEnabled("Catch") or tutorialActive()) or not punching() then return end
		local gui = screen("Reveal")
		if not gui or os.clock() - lastCatch < 1 then return end
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("UIScale") then
				local scale = d.Scale
				local p = peaks[d]
				if not p or scale > p.last + 0.01 then
					p = {peak = scale, last = scale, falls = 0}
					peaks[d] = p
				elseif scale < p.last then
					p.falls += 1
					p.last = scale
					if p.peak > 1.8 and p.falls >= 3 and scale <= 1.08 and scale >= 0.85 then
						peaks[d] = nil
						lastCatch = os.clock()
						local point = freePoint()
						task.spawn(click, point.X, point.Y)
						return
					end
				end
			end
		end
	end

	local Saver = {originals = setmetatable({}, {__mode = "k"}), owned = {}, scalar = {}, speeds = setmetatable({}, {__mode = "k"}), applied = {}, queue = {}, head = 1, disabled = 0}
	local NAMES = {"Particles", "Post", "Quality", "Freeze", "Render"}
	local EFFECTS = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}

	local function saverOn(name)
		return S.power[name] or (S.power.All and name ~= "Render")
	end

	local function setProp(inst, prop, value, tag)
		local record = Saver.originals[inst]
		if not record then
			record = {}
			Saver.originals[inst] = record
		end
		if record[prop] == nil then record[prop] = inst[prop] end
		Saver.owned[tag] = Saver.owned[tag] or setmetatable({}, {__mode = "k"})
		Saver.owned[tag][inst] = prop
		if inst[prop] ~= value then
			inst[prop] = value
			if prop == "Enabled" then Saver.disabled += 1 end
		end
	end

	local function restoreProp(tag, inst, prop)
		local record = Saver.originals[inst]
		if record and record[prop] ~= nil then
			pcall(function() inst[prop] = record[prop] end)
			if prop == "Enabled" then Saver.disabled = math.max(0, Saver.disabled - 1) end
		end
		if Saver.owned[tag] then Saver.owned[tag][inst] = nil end
	end

	local function push(fn)
		Saver.queue[#Saver.queue + 1] = fn
	end

	local function isEffect(d)
		for _, class in ipairs(EFFECTS) do
			if d:IsA(class) then return true end
		end
		return false
	end

	local function markEffect(d)
		if isEffect(d) then
			push(function()
				local char = LP.Character
				if saverOn("Particles") and d.Parent and not (char and d:IsDescendantOf(char)) and not d:FindFirstAncestor("FrameworkMarker") then
					setProp(d, "Enabled", false, "Particles")
				end
			end)
		end
	end

	local function markPost(d)
		if d:IsA("PostEffect") then
			push(function()
				if saverOn("Post") then setProp(d, "Enabled", false, "Post") end
			end)
		end
	end

	local function applySaver(name)
		if name == "Particles" then
			for _, d in ipairs(workspace:GetDescendants()) do markEffect(d) end
		elseif name == "Post" then
			for _, d in ipairs(Lighting:GetDescendants()) do markPost(d) end
			for _, d in ipairs(workspace.CurrentCamera:GetDescendants()) do markPost(d) end
			push(function() setProp(Lighting, "GlobalShadows", false, "Post") end)
		elseif name == "Quality" then
			pcall(function()
				local rendering = settings().Rendering
				if Saver.scalar.quality == nil then Saver.scalar.quality = rendering.QualityLevel end
				rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
		elseif name == "Render" then
			pcall(function() RunService:Set3dRenderingEnabled(false) end)
		end
	end

	local function revertSaver(name, immediate)
		local function act(fn)
			if immediate then pcall(fn) else push(fn) end
		end
		for inst, prop in pairs(Saver.owned[name] or {}) do
			act(function() restoreProp(name, inst, prop) end)
		end
		if name == "Quality" and Saver.scalar.quality ~= nil then
			pcall(function() settings().Rendering.QualityLevel = Saver.scalar.quality end)
		elseif name == "Render" then
			pcall(function() RunService:Set3dRenderingEnabled(true) end)
		elseif name == "Freeze" then
			for animTrack, speed in pairs(Saver.speeds) do
				act(function() animTrack:AdjustSpeed(speed) end)
				Saver.speeds[animTrack] = nil
			end
		end
	end

	local canCap = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"

	local function applyFps(value)
		if not canCap then return end
		pcall(function()
			if value ~= "Default" then
				if Saver.scalar.fps == nil then Saver.scalar.fps = getfpscap() end
				setfpscap(tonumber(value))
			elseif Saver.scalar.fps ~= nil then
				setfpscap(Saver.scalar.fps)
			end
		end)
	end

	local appliedFps = "Default"

	local function saverStep()
		for _, name in ipairs(NAMES) do
			local want = saverOn(name)
			if want ~= (Saver.applied[name] == true) then
				Saver.applied[name] = want
				if want then applySaver(name) else revertSaver(name, false) end
			end
		end
		if S.power.Fps ~= appliedFps then
			appliedFps = S.power.Fps
			applyFps(appliedFps)
		end
		if Saver.applied.Freeze then
			for _, player in ipairs(Players:GetPlayers()) do
				local animator = player ~= LP and player.Character and player.Character:FindFirstChildWhichIsA("Animator", true)
				if animator then
					for _, animTrack in ipairs(animator:GetPlayingAnimationTracks()) do
						if animTrack.Speed ~= 0 then
							Saver.speeds[animTrack] = Saver.speeds[animTrack] or animTrack.Speed
							animTrack:AdjustSpeed(0)
						end
					end
				end
			end
		end
		local done = 0
		while Saver.head <= #Saver.queue and done < C.PowerStepCap do
			pcall(Saver.queue[Saver.head])
			Saver.queue[Saver.head] = false
			Saver.head += 1
			done += 1
		end
		if Saver.head > #Saver.queue then
			table.clear(Saver.queue)
			Saver.head = 1
		end
	end

	local Click = {marker = nil, last = 0}

	local function hideMarker()
		if Click.marker then Click.marker.Parent = nil end
	end

	local function showMarker(position)
		if not S.marker then return end
		if not Click.marker then
			local part = Instance.new("Part")
			part.Name = "FrameworkMarker"
			part.Shape = Enum.PartType.Ball
			part.Size = Vector3.new(1.5, 1.5, 1.5)
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(6, 182, 212)
			Click.marker = part
		end
		Click.marker.Position = position
		Click.marker.Parent = workspace
	end

	local function manual(target)
		Seq.cancel(function(j) return j.owner == "Manual" end)
		local running = Seq.current
		if running and running.chain and not running.cancelled then
			running.cancelled, running.requeue = true, true
			Move.stop()
		end
		showMarker(target)
		table.insert(Seq.queue, {owner = "Manual", prio = 3, queued = os.clock(), run = function(alive)
			local ok = free(alive) and moveTo(target, {alive = alive})
			hideMarker()
			return ok
		end})
	end

	local function pick(position, useViewport)
		if not S.click or Handle.Unloaded then return end
		local char, hum, root = getCharacter()
		if not char then return end
		local camera = workspace.CurrentCamera
		local ray = useViewport and camera:ViewportPointToRay(position.X, position.Y) or camera:ScreenPointToRay(position.X, position.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {char}
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if hit and hit.Position.Y > workspace.FallenPartsDestroyHeight then
			local lift = hum.HipHeight
			if hum.RigType == Enum.HumanoidRigType.R6 then
				local leg = char:FindFirstChild("Left Leg")
				lift = leg and leg.Size.Y or 2
			end
			manual(hit.Position + Vector3.new(0, lift + root.Size.Y / 2, 0))
		elseif os.clock() - Click.last > 3 then
			Click.last = os.clock()
			notify("Click Destination", "No valid destination")
		end
	end

	Handle.Unload = function()
		if Handle.Unloaded then return end
		Handle.Unloaded = true
		for name in pairs(generation) do generation[name] += 1 end
		if Seq.current then Seq.current.cancelled = true end
		table.clear(Seq.queue)
		pcall(Move.stop)
		for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
		for _, conn in ipairs(conns) do pcall(function() conn:Disconnect() end) end
		table.clear(cleanups)
		table.clear(conns)
	end

	pcall(function()
		if type(env.__PunchFramework) == "function" then env.__PunchFramework() end
		env.__PunchFramework = Handle.Unload
	end)

	onCleanup(function()
		for _, name in ipairs(NAMES) do revertSaver(name, true) end
		applyFps("Default")
		if Click.marker then Click.marker:Destroy() end
	end)

	local Toggles = {auto = {}, power = {}, anim = {}, default = {}}

	local function makeTab(name)
		local tab = Window:CreateTab({Name = name})
		table.insert(Handle.Tabs, tab)
		Handle.Tab = Handle.Tab or tab
		return tab
	end

	local function toggle(tab, label, flagName, default, store, description, list)
		local spec = {Name = label, Flag = flagName, CurrentValue = default, Description = description, Callback = function(v)
			if not Handle.Unloaded then store(v and true or false) end
		end}
		local object = tab:CreateToggle(spec)
		local saved = object.State and object.State()
		if saved ~= nil then store(saved) end
		if list then table.insert(list, object) end
		return object
	end

	local function autoToggle(tab, label, key, default, description)
		return toggle(tab, label, "PW_" .. key, default or false, function(v)
			S.flags[key] = v
			if not v then
				if key == "Tutorial" or key == "Master" then
					S.tutorial.paused, S.tutorial.fails = false, 0
				end
				Seq.remove(function(j)
					if j.tutorial then return not (flag("Tutorial") or flag("Master")) end
					return j.chain == true and not isEnabled(j.owner)
				end)
			elseif (key == "Punch" or key == "Train" or key == "Catch" or key == "Tutorial" or key == "Master") and not vim then
				notifyOnce("vim", "Unverified", "Executor lacks input simulation")
			end
		end, description, Toggles.auto)
	end

	local function dropdown(tab, label, flagName, options, default, store)
		local object = tab:CreateDropdown({Name = label, Flag = flagName, Options = options, CurrentOption = default, Callback = function(v)
			if not Handle.Unloaded and table.find(options, v) then store(v) end
		end})
		local saved = object.State and object.State()
		if saved and table.find(options, saved) then
			store(saved)
		elseif object.Set then
			object:Set(default)
		end
		return object
	end

	local function button(tab, label, text, fn)
		local last = 0
		tab:CreateButton({Name = label, Interact = text, Callback = function()
			if not Handle.Unloaded and os.clock() - last > 0.5 then
				last = os.clock()
				fn()
			end
		end})
	end

	local function paragraph(tab, title)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = "Status: Loading"})
		local previous
		return function(text)
			if text ~= previous and controller and controller.SetContent then
				previous = text
				controller:SetContent(text)
			end
		end
	end

	local UI = {}

	local function commas(value)
		if type(value) ~= "number" then return tostring(value) end
		local sign = value < 0 and "-" or ""
		local whole, part = string.match(tostring(math.abs(value)), "^(%d+)(.*)$")
		if not whole then return tostring(value) end
		whole = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return sign .. whole .. part
	end

	local function buildFarm()
		local tab = makeTab("Auto Farm")
		tab:CreateSection("Main")
		autoToggle(tab, "Auto Progress", "Master")
		autoToggle(tab, "Auto Punch", "Punch")
		autoToggle(tab, "Auto Catch", "Catch")
		autoToggle(tab, "Auto Equip Best", "Equip")
		dropdown(tab, "Punch Timing", "PW_Timing", {"Perfect", "Excellent", "Good"}, "Perfect", function(v) S.sel.Timing = v end)
		UI.farm = paragraph(tab, "Farm Status")
		local train = makeTab("Training")
		train:CreateSection("Training")
		autoToggle(train, "Auto Train", "Train")
		autoToggle(train, "Auto Tap x2 Bubbles", "Bubble")
		dropdown(train, "Train Before Punch", "PW_Session", {"30s", "60s", "120s", "300s"}, "60s", function(v) S.sel.Session = v end)
	end

	local function buildShop()
		local tab = makeTab("Shop")
		tab:CreateSection("Upgrades")
		autoToggle(tab, "Auto Buy Station", "Station")
		autoToggle(tab, "Auto Buy Glove", "Glove")
		autoToggle(tab, "Auto Equip Best Glove", "EquipGlove")
		autoToggle(tab, "Auto Buy Plot Capacity", "Capacity")
		local progress = makeTab("Progress")
		UI.goal = paragraph(progress, "Next Goal")
		local skip = makeTab("Progress Skip")
		autoToggle(skip, "Auto Tutorial", "Tutorial")
		Toggles.default[1] = autoToggle(skip, "Auto Complete Quests", "Quest", true, "Claims finished event quests")
		Toggles.default[2] = autoToggle(skip, "Auto Claim Free Rewards", "Free", true)
		UI.progress = paragraph(skip, "Progress Status")
	end

	local function buildAnimations()
		local tab = makeTab("Animations")
		toggle(tab, "Skip Cutscenes", "PW_SkipCutscene", false, function(v) S.anim.Cutscene = v end, "Paused while Auto Catch runs", Toggles.anim)
		UI.anim = paragraph(tab, "Animation Status")
		tab:CreateSection("Power Saver")
		local function saver(label, key, description)
			toggle(tab, label, "PW_Power" .. key, false, function(v) S.power[key] = v end, description, Toggles.power)
		end
		saver("Battery Saver (All)", "All")
		saver("Disable Particles And Trails", "Particles")
		saver("Disable Post Effects And Shadows", "Post")
		saver("Lowest Graphics Quality", "Quality")
		saver("Freeze Other Players Animations", "Freeze")
		saver("Pause 3D Rendering", "Render", "Blank screen, saves most power")
		local fps = dropdown(tab, "FPS Cap", "PW_Fps", {"Default", "60", "30", "20", "15"}, "Default", function(v)
			S.power.Fps = v
			if v ~= "Default" and not canCap then notifyOnce("fps", "FPS Cap", "Executor lacks FPS cap") end
		end)
		UI.power = paragraph(tab, "Power Saver Status")
		button(tab, "Restore Animations", "Restore", function()
			for _, t in ipairs(Toggles.anim) do t:Set(false) end
			for _, t in ipairs(Toggles.power) do t:Set(false) end
			fps:Set("Default")
			for _, name in ipairs(NAMES) do
				revertSaver(name, false)
				Saver.applied[name] = false
			end
			appliedFps = "Default"
			applyFps("Default")
		end)
	end

	local function buildTeleport()
		local tab = makeTab("Teleport")
		dropdown(tab, "Movement Method", "PW_Method", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(v) S.sel.Method = v end)
		dropdown(tab, "Destination", "PW_Destination", GD.Places, "Punch Strip", function(v) S.sel.Destination = v end)
		toggle(tab, "Click Destination", nil, false, function(v)
			S.click = v
			if not v then
				Seq.cancel(function(j) return j.owner == "Manual" end)
				hideMarker()
			end
		end)
		toggle(tab, "Show Destination Marker", "PW_Marker", true, function(v)
			S.marker = v
			if not v then hideMarker() end
		end)
		toggle(tab, "Use Pathfinding", "PW_Path", false, function(v) S.path = v end)
		tab:CreateSlider({Name = "Tween Speed Multiplier", Flag = "PW_Speed", Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Callback = function(v) S.num.Speed = v end})
		tab:CreateSlider({Name = "Arrival Distance", Flag = "PW_Arrive", Range = {1, 10}, Increment = 1, CurrentValue = 4, Callback = function(v) S.num.Arrive = v end})
		tab:CreateSlider({Name = "Move Timeout", Flag = "PW_Timeout", Range = {5, 45}, Increment = 1, CurrentValue = 20, Suffix = "s", Callback = function(v) S.num.Timeout = v end})
		button(tab, "Move To Selected", "Move", function()
			local target = place(S.sel.Destination)
			if target then
				manual(target)
			else
				notify("Teleport", "Destination not available yet")
			end
		end)
		button(tab, "Cancel Movement", "Cancel", function()
			Seq.cancel(function(j) return j.owner == "Manual" end)
			hideMarker()
		end)
	end

	local function buildInfo()
		local tab = makeTab("Statistics")
		UI.leader = paragraph(tab, "Leaderstats")
		UI.attributes = paragraph(tab, "Player Attributes")
		local utils = makeTab("Utils")
		button(utils, "Stop All Automation", "Stop", function()
			for _, t in ipairs(Toggles.auto) do t:Set(false) end
			table.clear(S.flags)
			Seq.origin = nil
			table.clear(Seq.queue)
			if Seq.current then
				Seq.current.cancelled, Seq.current.requeue = true, false
			end
			Move.stop()
			hideMarker()
		end)
		button(utils, "Unload Script", "Unload", function()
			Gui:ConfirmationAction({Title = "Unload Script", Message = "Stop everything and restore all changes?", ConfirmText = "Unload", CancelText = "Cancel", OnConfirm = Handle.Unload, OnCancel = function() end})
		end)
	end

	local function statistics()
		local dirty, folder, folderConns = true, nil, {}
		local function mark() dirty = true end
		local function drop()
			for _, c in ipairs(folderConns) do c:Disconnect() end
			table.clear(folderConns)
		end
		onCleanup(drop)
		local function watch(child)
			if child:IsA("ValueBase") then
				table.insert(folderConns, child.Changed:Connect(mark))
				table.insert(folderConns, child.AttributeChanged:Connect(mark))
			end
		end
		local function attach(value)
			if value == folder or Handle.Unloaded then return end
			drop()
			folder = value
			for _, child in ipairs(value:GetChildren()) do watch(child) end
			table.insert(folderConns, value.ChildAdded:Connect(function(child)
				watch(child)
				mark()
			end))
			table.insert(folderConns, value.ChildRemoved:Connect(mark))
			mark()
		end
		track(LP.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then attach(child) end
		end))
		track(LP.AttributeChanged:Connect(mark))
		task.spawn(function()
			local found = LP:WaitForChild("leaderstats", 15)
			if found then attach(found) end
		end)
		local function show(value)
			local t = typeof(value)
			if t == "number" then return commas(value) end
			if t == "table" or t == "Instance" then return t end
			return tostring(value)
		end
		local function render(lines)
			table.sort(lines)
			return #lines > 0 and table.concat(lines, "\n") or "No data"
		end
		every("StatisticsRefresh", 0.75, function()
			if not dirty then return end
			dirty = false
			local stats, attributes = {}, {}
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					if child:IsA("ValueBase") then table.insert(stats, child.Name .. ": " .. show(child.Value)) end
				end
			end
			for name, value in pairs(LP:GetAttributes()) do table.insert(attributes, name .. ": " .. show(value)) end
			UI.leader(render(stats))
			UI.attributes(render(attributes))
		end)
	end

	local function status()
		local st = S.game
		local money = num("money")
		UI.farm("Action: " .. S.action .. "\nCash: " .. (money and commas(math.floor(money)) or "Waiting") .. "\nLevel: " .. (num("level") or "Waiting") .. "\nPunches: " .. (num("punches") or "Waiting"))
		local goals = {}
		for _, kind in ipairs({"Station", "Glove", "Capacity"}) do
			local level, cost = Next[kind]()
			if level then
				local left = math.max(0, math.ceil(cost - (money or 0)))
				table.insert(goals, kind .. " " .. level .. ": " .. commas(math.ceil(cost)) .. " cost, " .. commas(left) .. " left")
			end
		end
		UI.goal(#goals > 0 and table.concat(goals, "\n") or "Status: No data")
		local done = st and tonumber(st.tutorial)
		local info = done and GD.Tutorial[done + 1]
		UI.progress("Step: " .. (done and (done .. " of " .. GD.Tutorial.steps) or "Waiting") .. "\nRequired: " .. (info and info[2] or "None") .. "\nSkips: None offered by the game" .. "\nBlocked: " .. (S.tutorial.paused and "Paused after failures" or S.tutorial.reason))
		UI.anim("Cutscene Skip: " .. (S.anim.Cutscene and (isEnabled("Catch") and "Waiting for Auto Catch off" or "Active") or "Disabled") .. "\nSkipped: " .. S.skipped)
		local active = {}
		for _, name in ipairs(NAMES) do
			if saverOn(name) then table.insert(active, name) end
		end
		UI.power("Active: " .. (#active > 0 and table.concat(active, " / ") or "None") .. "\nInstances Disabled: " .. Saver.disabled .. "\nFPS Cap: " .. appliedFps)
	end

	local function connectRemotes()
		task.spawn(function()
			local folder = ReplicatedStorage:WaitForChild("Remotes", 10)
			local found, total, missing = 0, 0, {}
			for name in pairs(RS) do
				total += 1
				local remote = folder and folder:WaitForChild(name, 3)
				if remote then
					Remotes[name] = remote
					found += 1
				elseif #missing < 3 then
					table.insert(missing, name)
				end
			end
			if Handle.Unloaded then return end
			if Remotes.State then
				track(Remotes.State.OnClientEvent:Connect(function(payload)
					if type(payload) == "table" then S.game = payload end
				end))
			end
			if Remotes.Bubble then
				track(Remotes.Bubble.OnClientEvent:Connect(function(b)
					if type(b) == "table" and b.kind == "x2" and type(b.id) == "number" then
						S.bubble = {id = b.id, expires = os.clock() + (tonumber(b.life) or 5)}
					end
				end))
			end
			notify("Remotes", "Found " .. found .. ", missing " .. (total - found) .. (#missing > 0 and ": " .. table.concat(missing, ", ") or ""))
		end)
	end

	local function start()
		buildFarm()
		buildShop()
		buildAnimations()
		buildTeleport()
		buildInfo()
		statistics()
		connectRemotes()

		track(UIS.InputBegan:Connect(function(input, processed)
			if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 and not UIS.TouchEnabled then
				pick(UIS:GetMouseLocation(), true)
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(position, processed)
			if not processed then pick(position, false) end
		end))
		track(LP.CharacterAdded:Connect(function()
			Seq.origin, S.trainStart, S.bubble = nil, nil, nil
			if Seq.current then Seq.current.cancelled = true end
			Move.stop()
			hideMarker()
		end))
		track(RunService.Heartbeat:Connect(function()
			if not Handle.Unloaded then pcall(catchStep) end
		end))
		track(workspace.DescendantAdded:Connect(function(d)
			if Saver.applied.Particles then markEffect(d) end
		end))
		track(Lighting.DescendantAdded:Connect(function(d)
			if Saver.applied.Post then markPost(d) end
		end))
		track(workspace.CurrentCamera.DescendantAdded:Connect(function(d)
			if Saver.applied.Post then markPost(d) end
		end))

		every("Orchestrator", 0.3, orchestrate)
		every("Sequencer", 0.1, sequencerStep)
		every("Maintain", 0.5, maintain)
		every("Claims", 2, claims)
		every("PowerSaver", 0.6, saverStep)
		every("Status", 1, status)

		local lastSkip = 0
		every("AnimationSkip", 0.2, function()
			if S.anim.Cutscene and not isEnabled("Catch") and punching() and os.clock() - lastSkip > 3 then
				if clickLabel("CinematicSkip", "^SKIP$") then
					lastSkip = os.clock()
					S.skipped += 1
				end
			end
		end)

		for _, object in ipairs(Toggles.default) do
			pcall(function() object:Set(true) end)
		end
	end

	local ok, err = pcall(start)
	if not ok then
		notify("Framework Error", tostring(err), 8)
	end

	return Handle
end

return Framework