local Framework = {}

function Framework.AddScript(Window, Gui)
	local S = {Players = game:GetService("Players"), ReplicatedStorage = game:GetService("ReplicatedStorage"), RunService = game:GetService("RunService"), UserInputService = game:GetService("UserInputService"), TweenService = game:GetService("TweenService"), PathfindingService = game:GetService("PathfindingService"), CollectionService = game:GetService("CollectionService"), Lighting = game:GetService("Lighting")}
	S.Workspace = workspace
	S.LP = S.Players.LocalPlayer
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false, Unload = nil}
	local Ctx = {cleanups = {}, conns = {}, gen = {}, gate = {}, attempts = {}, scalar = {}, once = {}, debounce = {}, loops = {}, statusFns = {}, defaultOn = {}, original = setmetatable({}, {__mode = "k"}), ui = {toggles = {}, paras = {}, buttons = {}, drops = {}, sliders = {}}, guard = "Velo_Framework_Unload", focused = true, held = {}, voted = false, keyOk = nil}
	local Const = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, BlacklistTime = 30, MaxStepAttempts = 2, PowerStepCap = 150, IntervalCap = 30}
	local FarmState = {flags = {}, Master = false, PowerSaver = {Master = false, Particles = false, PostEffects = false, LowQuality = false, FreezePlayers = false, Pause3D = false, fps = "Default"}, options = {method = "Teleport", marker = true, pathfinding = false, tweenMult = 1, arrival = 3, moveTimeout = 15}, blocked = {}, blocks = {}, action = "Idle", clickMove = false, mapVote = "Follow The Vote", bike = "Current Bike", pacing = "Max Speed (Sprint)"}
	local Actions, Remotes, Schema, Live, Data = {}, {}, {}, {board = nil, profile = nil, gridAt = nil, track = nil, finished = false, winner = nil, own = {}, bikes = {}, gui = nil}, nil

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

	local function setLoop(name, isActive, intervalFn, fn)
		Ctx.loops[#Ctx.loops + 1] = {name, isActive, intervalFn, fn}
	end

	local function try(fn, default)
		local ok, res = pcall(fn)
		if ok then
			return res
		end
		return default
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
		return FarmState.flags[name] == true or (FarmState.Master == true and mod ~= nil and mod.chain == true) or false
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

	local function playerGui()
		local gui = S.LP:FindFirstChild("PlayerGui")
		if not gui then
			local ok, res = pcall(function()
				return S.LP:WaitForChild("PlayerGui", 5)
			end)
			if ok then
				gui = res
			end
		end
		return gui
	end

	Data = {
		Maps = {{id = 1, name = "PORTO CRIT", kind = "CRITERIUM", laps = 2}, {id = 2, name = "THE OVAL", kind = "VELODROME", laps = 8}, {id = 3, name = "CAPE AOI", kind = "COAST ROAD", laps = 1}, {id = 4, name = "KAZE PASS", kind = "HILL CLIMB", laps = 1}, {id = 5, name = "MORI TRAIL", kind = "MTB TRAIL", laps = 2}, {id = 6, name = "BOUVET ISLAND", kind = "POLAR NIGHT", open = true}, {id = 7, name = "METRO MANILA", kind = "CITY TRAFFIC", open = true}, {id = 8, name = "FRENCH ALPS", kind = "MOUNTAIN STAGE", open = true}},
		Keys = {Pedal = "W", Brake = "S", Sprint = "LeftShift", Tuck = "C", Jump = "Space", Left = "A", Right = "D"},
		Input = {Pedal = 1, Brake = 2, Sprint = 4, Tuck = 8, Wheelie = 16, Jump = 32, Interval = 0.087, Here = 0.066},
		Physics = {MaxSpeed = 32, Energy = 100, Drain = 10, EasyRecover = 2.8, BonkRecover = 5, RecoverThreshold = 30, TempoFloor = 45, Drag = 0.0057, TuckDrag = 0.0024, Scale = 3.25},
		Own = {"s", "x", "speed", "yaw", "vx", "down", "launchV", "fallHeading", "cooldown", "vy", "crash", "energy", "draft", "chase"},
		Paths = {Folder = "Velo", Club = "Club", ClubFast = "ClubFast", BikeConfig = "BikeConfig", Gui = "Clubhouse", RideGui = "Velo", Paddock = "Paddock", BikePick = "BikePick", BikeStrip = "BikeStrip", Play = "PLAY NOW", LockText = "LOCK IN", BikePrefix = "Bike_"},
		Phases = {"Vote", "Pick", "Race", "Results"},
		Remotes = {Club = {"Velo", "Club"}, ClubFast = {"Velo", "ClubFast"}},
		Progression = {Tutorial = {flag = "tutor", worldSteps = true}, FreeRewards = {"claimDaily", "claimQuest"}},
		Pacing = {"Max Speed (Sprint)", "Smart Pacing", "Pedal Only"},
		AnimCategories = {},
		Inferred = {SprintLow = "energy 35 stops sprint in Smart Pacing (RecoverThreshold 30 plus margin)", SprintHigh = "energy 75 resumes sprint in Smart Pacing (inferred, not in files)"}
	}

	Schema = {
		join = {kind = "E", params = {}, minInterval = 4, status = "sealed", gui = "Play"},
		vote = {kind = "E", params = {"mapId:number"}, minInterval = 3, status = "sealed", gui = "Poster"},
		pick = {kind = "E", params = {"bikeId:number"}, minInterval = 2, status = "sealed", gui = "Bike"},
		lock = {kind = "E", params = {}, minInterval = 2, status = "sealed", gui = "Lock"},
		input = {kind = "E", params = {"turn:number", "bits:number", "trick:string", "wheelieAngle:number", "wheelieRate:number", "gear:number", "yaw:number"}, minInterval = 0.087, status = "sealed", gui = "Keys"}
	}

	local function gateWait(name)
		local entry = Schema[name]
		return math.max(0, (Ctx.gate[name] or 0) + (entry and entry.minInterval or 1) - os.clock())
	end

	local function send(name)
		if gateWait(name) > 0 then
			return false, "rate"
		end
		local entry = Schema[name]
		if not entry then
			notifyOnce("missing_" .. name, "Remotes", "Remote for " .. name .. " is unavailable")
			return false, "missing"
		end
		Ctx.gate[name] = os.clock()
		return true
	end

	local function readOwn(buf)
		if typeof(buf) ~= "buffer" then
			return nil
		end
		local out = {}
		local ok = pcall(function()
			if buffer.len(buf) < #Data.Own * 4 + 2 then
				error("short")
			end
			for i, key in ipairs(Data.Own) do
				out[key] = buffer.readf32(buf, (i - 1) * 4)
			end
		end)
		if ok then
			return out
		end
		return nil
	end

	local function wireRemotes()
		local folder = resolve(S.ReplicatedStorage, Data.Paths.Folder)
		Remotes.Club = folder and resolve(folder, Data.Paths.Club) or nil
		Remotes.ClubFast = folder and resolve(folder, Data.Paths.ClubFast) or nil
		if Remotes.Club then
			track(Remotes.Club.OnClientEvent:Connect(function(cmd, a, b, c)
				if cmd == "board" and type(a) == "table" then
					if not Live.board or Live.board.phase ~= a.phase then
						Ctx.voted = false
					end
					Live.board = a
				elseif cmd == "profile" and type(a) == "table" then
					Live.profile = a
				elseif cmd == "grid" and type(a) == "number" and type(b) == "table" then
					Live.gridAt, Live.track, Live.finished = a, b.track, false
					Ctx.sprintOff = false
				elseif cmd == "finish" then
					Live.finished = true
					Live.result = a
				elseif cmd == "winner" then
					Live.winner = a
				end
			end))
		end
		if Remotes.ClubFast then
			track(Remotes.ClubFast.OnClientEvent:Connect(function(peers, own)
				local state = readOwn(own)
				if state then
					Live.own = state
					Live.ownAt = os.clock()
				end
			end))
		end
	end

	local function executorFn(name)
		return try(function()
			local env = _G
			if typeof(getgenv) == "function" then
				env = getgenv()
			end
			local fn = env[name] or rawget(_G, name)
			return type(fn) == "function" and fn or nil
		end, nil)
	end

	local Keys = {fn = nil}

	Keys.down = function(code)
		if Ctx.held[code] then
			return true
		end
		local ok = pcall(function()
			Keys.fn.down(code)
		end)
		if ok then
			Ctx.held[code] = true
		end
		return ok
	end

	Keys.up = function(code)
		if not Ctx.held[code] then
			return true
		end
		Ctx.held[code] = nil
		return pcall(function()
			Keys.fn.up(code)
		end)
	end

	Keys.releaseAll = function()
		for code in pairs(Ctx.held) do
			Keys.up(code)
		end
	end
	onCleanup(Keys.releaseAll)

	Keys.hold = function(code, wanted)
		if wanted then
			return Keys.down(code)
		end
		return Keys.up(code)
	end

	local function keySupport()
		if Ctx.keyOk == nil then
			local down, up = executorFn("keydown"), executorFn("keyup")
			Ctx.keyOk = type(down) == "function" and type(up) == "function"
			Keys.fn = {down = down, up = up}
		end
		return Ctx.keyOk
	end

	local GameUI = {}

	GameUI.shown = function(inst)
		local node = inst
		while node and node ~= S.LP do
			if node:IsA("GuiObject") and node.Visible == false then
				return false
			end
			if node:IsA("ScreenGui") and node.Enabled == false then
				return false
			end
			node = node.Parent
		end
		return inst ~= nil
	end

	GameUI.activate = function(btn)
		if not btn or not GameUI.shown(btn) then
			return false, "hidden"
		end
		local ok, fired = pcall(function()
			local count = 0
			local getConns = executorFn("getconnections")
			if getConns then
				local list = getConns(btn.Activated)
				for i = 1, #list do
					local conn = list[i]
					if type(conn.Fire) == "function" then
						conn:Fire()
						count = count + 1
					end
				end
			end
			local fireSignal = executorFn("firesignal")
			if count == 0 and fireSignal then
				fireSignal(btn.Activated)
				count = 1
			end
			local virtual = executorFn("VirtualUser")
			if count == 0 and virtual then
				local vu = virtual()
				vu:CaptureController()
				vu:ClickButtonAtPosition(Vector2.new(btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2, btn.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2))
				count = 1
			end
			return count
		end)
		if ok and fired > 0 then
			return true
		end
		if ok then
			notifyOnce("gui", "Auto Race", "Unverified: needs more data (executor lacks getconnections, firesignal or VirtualUser)")
			return false, "unsupported"
		end
		return false, tostring(fired)
	end

	GameUI.find = function(root, name)
		if not root then
			return nil
		end
		local found = root:FindFirstChild(name, true)
		return found
	end

	GameUI.findLock = function(root)
		if not root then
			return nil
		end
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("TextButton") and desc.Text == "" then
				for _, child in ipairs(desc:GetChildren()) do
					if child:IsA("TextLabel") and child.Text == Data.Paths.LockText then
						return desc
					end
				end
			end
		end
		return nil
	end

	local function mapById(id)
		for _, map in ipairs(Data.Maps) do
			if map.id == id then
				return map
			end
		end
		return nil
	end

	local function voteTarget()
		local board, best, bestCount = Live.board, nil, -1
		if FarmState.mapVote ~= "Follow The Vote" then
			for _, map in ipairs(Data.Maps) do
				if map.name == FarmState.mapVote then
					return map.id
				end
			end
		end
		if board and type(board.counts) == "table" then
			for _, map in ipairs(Data.Maps) do
				local count = board.counts[map.id] or 0
				if count > bestCount or (count == bestCount and best and board.selected == map.id) then
					best, bestCount = map.id, count
				end
			end
		end
		return best or (board and board.map) or Data.Maps[1].id
	end

	local function bikeList()
		local names, owned = {"Current Bike"}, Live.profile and Live.profile.ownedBikes or {}
		for _, id in ipairs(owned) do
			local bike = Live.bikes[id]
			names[#names + 1] = tostring(id) .. " " .. (bike and bike.Name or "BIKE")
		end
		local function idOf(text)
			return tonumber(text:match("^(%d+)")) or 0
		end
		table.sort(names, function(a, b)
			return idOf(a) < idOf(b)
		end)
		return names
	end

	local function chosenBike()
		local choice = FarmState.bike
		if choice == "Current Bike" then
			return Live.profile and Live.profile.bike or nil
		end
		return tonumber(choice:match("^(%d+)"))
	end

	local function myPick(board)
		for _, pick in ipairs(board.picks or {}) do
			if pick.id == S.LP.UserId then
				return pick
			end
		end
		return nil
	end

	local Race = {}

	Race.release = function()
		Keys.releaseAll()
		Race.riding = false
	end

	Race.ride = function()
		local board = Live.board
		if not isEnabled("AutoRace") or not board or board.phase ~= "Race" or not Live.gridAt or Live.finished or board.joined ~= true then
			if Race.riding then
				Race.release()
			end
			return
		end
		if not keySupport() then
			notifyOnce("keys", "Auto Race", "Unverified: needs more data (executor lacks keydown and keyup, cannot pedal)")
			return
		end
		if not Ctx.focused then
			Race.release()
			return
		end
		local sprint = FarmState.pacing ~= "Pedal Only"
		if FarmState.pacing == "Smart Pacing" and os.clock() - (Live.ownAt or 0) < 2 then
			local energy = Live.own.energy or Data.Physics.Energy
			if energy <= 35 then
				Ctx.sprintOff = true
			elseif energy >= 75 then
				Ctx.sprintOff = false
			end
			sprint = not Ctx.sprintOff
		end
		Race.riding = true
		Keys.hold(Enum.KeyCode[Data.Keys.Pedal], true)
		Keys.hold(Enum.KeyCode[Data.Keys.Sprint], sprint)
	end

	Race.lobby = function()
		local board, profile = Live.board, Live.profile
		local gui = playerGui()
		local root = gui and gui:FindFirstChild(Data.Paths.Gui) or nil
		if profile and profile.tutor == true then
			notifyOnce("tutor", "Auto Race", "Finish the first ride lesson before joining races")
			return
		end
		if not board or board.joined ~= true then
			if isEnabled("AutoJoin") and send("join") then
				local btn = GameUI.find(root, Data.Paths.Play)
				local ok = GameUI.activate(btn)
				if not ok then
					Ctx.gate.join = 0
				end
			end
			return
		end
		if board.phase == "Vote" then
			if isEnabled("AutoVote") and not Ctx.voted and send("vote") then
				local map = mapById(voteTarget())
				local pad = root and root:FindFirstChild(Data.Paths.Paddock) or nil
				local ok = GameUI.activate(map and GameUI.find(pad, map.name) or nil)
				if ok then
					Ctx.voted = true
				else
					Ctx.gate.vote = 0
				end
			end
		elseif board.phase == "Pick" then
			local pick = root and root:FindFirstChild(Data.Paths.BikePick) or nil
			local mine = myPick(board)
			local want = chosenBike()
			if isEnabled("AutoPick") and pick and (not mine or mine.bike ~= want) and send("pick") then
				local strip = pick:FindFirstChild(Data.Paths.BikeStrip)
				local ok = GameUI.activate(want and strip and strip:FindFirstChild(Data.Paths.BikePrefix .. tostring(want)) or nil)
				if not ok then
					Ctx.gate.pick = 0
				end
			end
			if isEnabled("AutoLock") and (not mine or mine.locked ~= true) and send("lock") then
				local ok = GameUI.activate(GameUI.findLock(pick))
				if not ok then
					Ctx.gate.lock = 0
				end
			end
		end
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
			marker.Name = "Velo_Destination"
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
				hum:Move(Vector3.zero, false)
				hum:MoveTo(root.Position)
			end)
		end
		Move.active = false
		Move.hideMarker()
	end
	onCleanup(stopMove)

	Move.tweenTo = function(hum, root, target, check)
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
		end
		local tween, lastSpeed, elapsed = nil, hum.WalkSpeed, 0
		local function speed()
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

	Move.walkTo = function(hum, root, target, pos, check)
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
					local ok, reason = Move.tweenTo(hum, root, target, check)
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
				task.wait(0.1)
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
			ok, reason = Move.tweenTo(hum, root, target, aborted)
		else
			ok, reason, waited = Move.walkTo(hum, root, target, pos, aborted)
		end
		Move.active = false
		Move.hideMarker()
		if ok and not aborted() then
			if not waited then
				sleep(options.delay or Const.PostMoveDelay, aborted)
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

	local Chain, Build = {}, {}
	local yes = function()
		return true
	end

	local function refreshProfile()
		local cfg = Live.cfg
		if cfg and type(cfg.Loadout) == "table" then
			Live.profile = cfg.Loadout
		end
	end

	setLoop("Sequencer", yes, function()
		return 0.2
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

	Actions.AutoRace = {name = "AutoRace", chain = true, remoteOnly = true}
	Actions.AutoJoin = {name = "AutoJoin", chain = true, remoteOnly = true}
	Actions.AutoVote = {name = "AutoVote", chain = true, remoteOnly = true}
	Actions.AutoPick = {name = "AutoPick", chain = true, remoteOnly = true}
	Actions.AutoLock = {name = "AutoLock", chain = true, remoteOnly = true}

	local function raceActive()
		return isEnabled("AutoRace") or isEnabled("AutoJoin") or isEnabled("AutoVote") or isEnabled("AutoPick") or isEnabled("AutoLock") or Race.riding == true
	end

	setLoop("RaceLoop", raceActive, function()
		return 0.25
	end, function()
		Race.ride()
		Race.lobby()
	end)

	setLoop("Orchestrator", yes, function()
		return 0.3
	end, function()
		if #Chain == 0 then
			return
		end
		local count = #Chain
		for k = 1, count do
			local idx = ((Ctx.rr + k - 1) % count) + 1
			local mod = Actions[Chain[idx]]
			if isEnabled(mod.name) then
				local target = try(mod.canRun, nil)
				if target ~= nil and not isQueued(mod.name, target) then
					submit(mod.name, target, mod.priority, mod.run, false)
					Ctx.rr = idx
					break
				end
			end
		end
	end)

	local Stats = {tick = 0, dirty = true, conns = {}, folder = nil}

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

	setLoop("StatusRefresh", yes, function()
		return 0.5
	end, function()
		refreshProfile()
		for name, rebuild in pairs(Ctx.statusFns) do
			pcall(rebuild)
		end
		Build.refreshEntities()
	end)

	local Power = {queue = {}, count = 0, active = {}}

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
		if inst == nil and kind ~= "GlobalShadows" and kind ~= "LowQuality" and kind ~= "Pause3D" and kind ~= "FpsCap" then
			return
		end
		if kind == "Particles" or kind == "PostEffects" then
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
					S.RunService.Set3dRenderingEnabled(false)
				end)
			elseif Ctx.scalar.Rendering ~= nil then
				pcall(function()
					S.RunService.Set3dRenderingEnabled(true)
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
				S.RunService.Set3dRenderingEnabled(true)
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

	local Click = {}

	local function manualRun(char, hum, root, target, abort)
		FarmState.action = "Moving"
		local ok, reason = moveTo(target, {check = abort, marker = true})
		FarmState.action = "Idle"
		return ok, reason
	end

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

	local UIf = {}

	UIf.addToggle = function(tab, name, flag, callback, desc)
		local obj = tab:CreateToggle({Name = name, Flag = "Velo_" .. flag, CurrentValue = false, Callback = function(state)
			if flag == "Master" then
				FarmState.Master = state
			else
				FarmState.flags[flag] = state
				if state then
					FarmState.blocks[flag] = nil
					Ctx.attempts[flag] = 0
				end
			end
			if callback then
				callback(state)
			end
		end, Description = desc})
		Ctx.ui.toggles[flag] = obj
		return obj
	end

	UIf.addPowerToggle = function(tab, name, key, desc, callback)
		local obj = tab:CreateToggle({Name = name, Flag = "Velo_PS_" .. key, CurrentValue = false, Callback = function(state)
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

	local Lines = {}

	local function boardMap()
		local map = Live.board and mapById(Live.board.map) or nil
		return map and map.name or "unknown"
	end

	local function clockText(seconds)
		if type(seconds) ~= "number" or seconds < 0 then
			return "0:00"
		end
		return tostring(math.floor(seconds / 60)) .. ":" .. string.format("%02d", math.floor(seconds % 60))
	end

	Lines.raceLines = function()
		local board, own = Live.board, Live.own
		local phase = board and board.phase or "unknown"
		local left = board and type(board.clock) == "number" and (board.clock - S.Workspace:GetServerTimeNow()) or nil
		local mine = board and board.phase == "Pick" and myPick(board) or nil
		local state = Live.finished and "Finished" or (phase == "Race" and (Live.gridAt and "Racing" or "Waiting for grid") or "Idle")
		if phase == "Race" and not Live.finished and Live.gridAt and S.Workspace:GetServerTimeNow() < Live.gridAt then
			state = "Countdown"
		end
		local bike = Live.profile and Live.profile.bike or nil
		local spec = bike and Live.bikes[bike] or nil
		local energy = own.energy or Data.Physics.Energy
		return {{"Phase", phase .. (left and ("  " .. clockText(left) .. " left") or "")}, {"Joined", board and board.joined == true and "yes" or "no"}, {"Map", boardMap()}, {"State", state}, {"Bike", spec and spec.Name or tostring(bike)}, {"Force / Aero", spec and (string.format("%.3f", spec.Force or 0) .. " / " .. string.format("%.3f", spec.Aero or 0)) or "unknown"}, {"Speed", own.speed and string.format("%.0f km/h", own.speed * Data.Physics.Scale * 3.6) or "no data"}, {"Energy", own.energy and string.format("%.0f / %d", own.energy, Data.Physics.Energy) or "no data"}, {"Distance along route", own.s and fmt(own.s) or "no data"}, {"Crash timer", own.crash and string.format("%.1f s", own.crash) or "0"}, {"Pacing", FarmState.pacing}, {"Keys held", next(Ctx.held) and "pedal and sprint keys" or "none"}, {"Key hold", keySupport() and "executor keydown/keyup" or "unavailable"}, {"Last result", Live.result and (type(Live.result) == "table" and tostring(Live.result.place) or tostring(Live.result)) or "none"}, {"Last winner", tostring(Live.winner or "none")}}
	end

	Lines.goalLines = function()
		local board, profile = Live.board, Live.profile
		local goal = "none"
		if profile and profile.tutor == true then
			goal = "finish the first ride lesson (world action, ride with W)"
		elseif not board or board.joined ~= true then
			goal = "join the next race (PLAY NOW)"
		elseif board.phase == "Vote" then
			goal = "vote a map"
		elseif board.phase == "Pick" then
			local mine = myPick(board)
			goal = mine and mine.locked == true and "wait for the start" or "pick a bike and lock in"
		elseif board.phase == "Race" then
			goal = Live.finished and "wait for the results" or "ride to the finish"
		elseif board.phase == "Results" then
			goal = "wait for the next vote"
		end
		return {{"Next goal", goal}, {"Coins", profile and fmt(profile.coins or 0) or "no data"}, {"Wins", profile and fmt(profile.wins or 0) or "no data"}, {"Podiums", profile and fmt(profile.podiums or 0) or "no data"}, {"Finishes", profile and fmt(profile.finishes or 0) or "no data"}, {"Races", profile and fmt(profile.races or 0) or "no data"}, {"Spins", profile and fmt(profile.spins or 0) or "no data"}, {"Bikes owned", profile and tostring(#(profile.ownedBikes or {})) or "no data"}, {"Speed cap", fmt(Data.Physics.MaxSpeed) .. " (BikeConfig.MaxSpeed, internal units)"}}
	end

	Lines.progressLines = function()
		local tutor = Live.profile and Live.profile.tutor == true
		return {{"Tutorial", tutor and "not finished" or "finished or not required"}, {"Tutorial steps", "world actions only (ride with W), no remote step"}, {"Skip tutorial", "Not available: the game does not offer this skip"}, {"Free rewards", "claimDaily and claimQuest exist but are sealed (GUI only)"}, {"Blocked", next(FarmState.blocks) and "a category is paused" or "none"}}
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

	Build = {}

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
		if S.UserInputService.WindowFocusReleased then
			track(S.UserInputService.WindowFocusReleased:Connect(function()
				Ctx.focused = false
			end))
		end
		if S.UserInputService.WindowFocused then
			track(S.UserInputService.WindowFocused:Connect(function()
				Ctx.focused = true
			end))
		end
	end

	Build.refreshEntities = function()
		local drop = Ctx.ui.drops.Bike
		if drop then
			local list = bikeList()
			local key = table.concat(list, ",")
			if key ~= Ctx.bikeKey then
				Ctx.bikeKey = key
				local current = drop.State()
				drop:Refresh(list, true)
				local now = drop.State()
				FarmState.bike = table.find(list, now) and now or "Current Bike"
			end
		end
	end

	Build.buildStats = function(tab)
		Ctx.ui.paras.Leaderstats = UIf.paragraph(tab, "Leaderstats", "No data")
		Ctx.ui.paras.PlayerAttributes = UIf.paragraph(tab, "Player Attributes", "No data")
	end

	Build.buildRace = function(tab)
		tab:CreateSection({Name = "Race"})
		UIf.addToggle(tab, "Auto Progress (Master)", "Master")
		UIf.addToggle(tab, "Auto Race", "AutoRace", nil, "Holds pedal and sprint at max speed")
		UIf.addToggle(tab, "Auto Join", "AutoJoin", nil, "Presses PLAY NOW")
		UIf.addToggle(tab, "Auto Vote", "AutoVote", nil, "Presses a map poster")
		UIf.addToggle(tab, "Auto Pick Bike", "AutoPick", nil, "Presses the bike card")
		UIf.addToggle(tab, "Auto Lock In", "AutoLock", nil, "Presses LOCK IN")
		local maps = {"Follow The Vote"}
		for _, map in ipairs(Data.Maps) do
			maps[#maps + 1] = map.name
		end
		local vote = tab:CreateDropdown({Name = "Map Vote", Options = maps, CurrentOption = "Follow The Vote", Flag = "Velo_MapVote", Callback = function(value)
			FarmState.mapVote = value
		end})
		Ctx.ui.drops.Map = vote
		FarmState.mapVote = table.find(maps, vote.State()) and vote.State() or "Follow The Vote"
		local bike = tab:CreateDropdown({Name = "Race Bike", Options = {"Current Bike"}, CurrentOption = "Current Bike", Flag = "Velo_Bike", Callback = function(value)
			FarmState.bike = value
		end})
		Ctx.ui.drops.Bike = bike
		FarmState.bike = bike.State() or "Current Bike"
		local pacing = tab:CreateDropdown({Name = "Pacing", Options = Data.Pacing, CurrentOption = Data.Pacing[1], Flag = "Velo_Pacing", Callback = function(value)
			FarmState.pacing = value
		end})
		FarmState.pacing = table.find(Data.Pacing, pacing.State()) and pacing.State() or Data.Pacing[1]
		UIf.paragraph(tab, "Race Status", "Loading", function()
			UIf.setText("Race Status", Lines.raceLines())
		end)
	end

	Build.buildProgress = function(tab)
		tab:CreateSection({Name = "Progression"})
		UIf.paragraph(tab, "Next Goal", "Loading", function()
			UIf.setText("Next Goal", Lines.goalLines())
		end)
	end

	Build.buildTeleport = function(tab)
		tab:CreateSection({Name = "Movement"})
		local drop = tab:CreateDropdown({Name = "Movement Method", Options = {"Click ToMove", "Teleport", "Tween"}, CurrentOption = "Teleport", Flag = "Velo_Method", Callback = function(value)
			FarmState.options.method = value
		end})
		Ctx.ui.drops.Method = drop
		FarmState.options.method = drop.State() or "Teleport"
		local click = tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(state)
			FarmState.clickMove = state
			if not state then
				cancelManual()
			end
		end})
		Ctx.ui.toggles.ClickDestination = click
		local marker = tab:CreateToggle({Name = "Show Destination Marker", Flag = "Velo_Marker", CurrentValue = true, Callback = function(state)
			FarmState.options.marker = state
		end})
		FarmState.options.marker = marker.State() ~= false
		local path = tab:CreateToggle({Name = "Use Pathfinding", Flag = "Velo_Pathfinding", CurrentValue = false, Callback = function(state)
			FarmState.options.pathfinding = state
		end})
		FarmState.options.pathfinding = path.State() == true
		local speed = tab:CreateSlider({Name = "Tween Speed Multiplier", Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Flag = "Velo_TweenSpeed", Callback = function(value)
			FarmState.options.tweenMult = value
		end})
		FarmState.options.tweenMult = speed:Get() or 1
		local arrival = tab:CreateSlider({Name = "Arrival Distance", Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Suffix = " studs", Flag = "Velo_Arrival", Callback = function(value)
			FarmState.options.arrival = value
		end})
		FarmState.options.arrival = arrival:Get() or 3
		local timeout = tab:CreateSlider({Name = "Move Timeout", Range = {5, 60}, Increment = 1, CurrentValue = 15, Suffix = " s", Flag = "Velo_MoveTimeout", Callback = function(value)
			FarmState.options.moveTimeout = value
		end})
		FarmState.options.moveTimeout = timeout:Get() or 15
		tab:CreateButton({Name = "Cancel Movement", Interact = "Cancel", Callback = cancelManual})
	end

	Build.powerFps = function(tab)
		local obj = tab:CreateDropdown({Name = "FPS Cap", Options = {"Default", "60", "30", "20", "15"}, CurrentOption = "Default", Flag = "Velo_PS_Fps", Callback = function(value)
			FarmState.PowerSaver.fps = value
			if value ~= "Default" and not (typeof(setfpscap) == "function" and typeof(getfpscap) == "function") then
				notifyOnce("fpscap", "Power Saver", "Executor lacks FPS cap")
			end
			Power.powerQueue(nil, "FpsCap")
		end})
		FarmState.PowerSaver.fps = obj.State() or "Default"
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
		if typeof(S.RunService.Set3dRenderingEnabled) ~= "function" then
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
				if obj.Set and key:sub(1, 3) == "PS_" then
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
		FarmState.Master = false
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
		Race.release()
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

	Build.buildSkip = function(tab)
		tab:CreateSection({Name = "Progress"})
		local function notifyOnly(name, key, text)
			tab:CreateToggle({Name = name, Flag = "Velo_" .. key, CurrentValue = false, Description = "Unverified: needs more data", Callback = function(state)
				if state then
					notify(name, text)
				end
			end})
		end
		notifyOnly("Auto Tutorial", "AutoTutorial", "Tutorial steps are world actions: ride with W to the markers")
		notifyOnly("Auto Claim Free Rewards", "AutoClaimFree", "Unverified: needs more data (claimDaily and claimQuest are sealed)")
		UIf.paragraph(tab, "Progress Status", "Loading", function()
			UIf.setText("Progress Status", Lines.progressLines())
		end)
	end

	local function loadBikes()
		local module = resolve(S.ReplicatedStorage, Data.Paths.Folder, Data.Paths.BikeConfig)
		if not module then
			return
		end
		local ok, cfg = pcall(require, module)
		if ok and type(cfg) == "table" and type(cfg.Bikes) == "table" then
			Live.bikes = cfg.Bikes
			Live.cfg = cfg
			if type(cfg.MaxSpeed) == "number" then
				Data.Physics.MaxSpeed = cfg.MaxSpeed
			end
		end
	end


	local function setup()
		wireRemotes()
		loadBikes()
		local found, missing = 0, {}
		for name, entry in pairs(Schema) do
			local remote = Remotes.Club
			if remote then
				found = found + 1
			else
				missing[#missing + 1] = name
			end
		end
		notify("Remotes", tostring(found) .. " remote links found" .. (#missing > 0 and (", missing: " .. table.concat(missing, ", ", 1, math.min(3, #missing))) or "") .. " (sealed, used through the game's own buttons and keys)")
		local Builders = {{"Statistics", Build.buildStats}, {"Race", Build.buildRace}, {"Progression", Build.buildProgress}, {"Progress Skip", Build.buildSkip}, {"Teleport", Build.buildTeleport}, {"Animations", Build.buildAnimations}, {"Utils", Build.buildUtils}}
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
		local tab = Handle.Tabs["Statistics"]
		if tab then
			pcall(function()
				Gui:SelectTab(tab)
			end)
		end
		Build.wire()
		for i = 1, #Ctx.loops do
			startLoop(Ctx.loops[i])
		end
	end

	local ok, err = pcall(setup)
	if not ok then
		notify("Framework", "Setup failed: " .. tostring(err))
	end

	return Handle
end

return Framework
