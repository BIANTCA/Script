local Framework = {}
function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local PathService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local Lighting = game:GetService("Lighting")
	local Player = Players.LocalPlayer
	local Handle = {Tabs = {}, Unloaded = false}
	local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, BlacklistTime = 30, MaxStepAttempts = 2, PowerStepCap = 150, IntervalCap = 30, FeedSettle = 0.2, PromptWait = 1}
	local S = {flags = {}, sel = {}, AnimSkip = {}, PS = {Master = false, Particles = false, PostFX = false, Quality = false, Freeze = false, Pause3D = false, Cap = "Default", CapApplied = "Default", PauseApplied = false, QApplied = false}, opt = {Move = "Teleport", Marker = true, Pathfind = false, TweenMult = 1, Arrive = 6, Timeout = 20}, blocked = {}, zoneBlock = {}, rw = {}, giftDone = {}, giftFail = {}, clickDest = false, status = "", cur = "", dirty = true, origin = nil, petsSig = nil, rr = 0}
	local GameData = {
		Rebirth = {{15000, 2}, {300000, 4}, {4500000, 8}, {45000000, 16}, {450000000, 32}, {4500000000, 64}, {45000000000, 128}, {225000000000, 256}, {750000000000, 512}, {2250000000000, 1024}, {6750000000000, 2048}},
		Tools = {{"basic_treadmill", 0, 1}, {"silver_treadmill", 500, 3}, {"golden_treadmill", 10000, 20}, {"diamond_treadmill", 100000, 100}, {"devil_treadmill", 1000000, 500}, {"desert_treadmill", 5000000, 2500}, {"aqua_treadmill", 50000000, 12500}, {"lava_treadmill", 350000000, 60000}, {"galaxy_treadmill", 15000000000, 1500000}, {"jurassic_treadmill", 100000000000, 7500000}, {"frozen_treadmill", 750000000000, 37500000}, {"sakura_treadmill", 10000000000000, 180750000}, {"hacked_treadmill", 100000000000000, 937500000}, {"balrog_treadmill", 1000000000000000, 5000000000}, {"toy_treadmill", 1e16, 25000000000}, {"village_treadmill", 1e17, 125000000000}, {"magia_treadmill", 1e18, 625000000000}, {"i2_treadmill", 1e19, 3125000000000}, {"dojo_treadmill", 1e20, 15625000000000}, {"void_treadmill", 1e21, 78125000000000}},
		UnlockPrice = 10,
		UnlockAttr = "TreadmillUnlocked",
		Upgrades = {TrainGain = {max = 150, per = 0.1}, Carry = {max = 1, per = 0}},
		UpgradeAmounts = {"Buy 1", "Buy Half", "Buy Max"},
		TrainGainTiers = {{19, 1.165}, {44, 1.33}, {67, 1.36}, {73, 1.386}, {81, 1.427}},
		Gifts = {60, 180, 300, 420, 600, 900, 1200, 1800, 2700, 3600, 5400, 7200},
		DailyDays = 7,
		DailyWait = 86400,
		FreeShopIndex = 1,
		PassLevels = 10,
		Warps = {"RunStart", "Shop"},
		Areas = {"Green", "Desert", "Winter", "Jurassic", "Ocean", "Volcano", "Galaxy", "Blossom", "Cave"},
		RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret"},
		Animations = {Cutscene = {name = "HeadIntro", playing = "PlayingCutscene", seen = "SeenIntroCutscene", anims = {507766388, 507765000, 507767968, 522635514, 507770677, 507777826}, gui = "IntroCutsceneGui"}},
		Inferred = {PickupRange = 6, FeedRange = 8, PickupWait = 6, FeedWait = 6, DeliverWait = 10, TrainWait = 6, RemoteWait = 5}
	}
	local function rf(path, minInterval, params, status)
		return {path = path, kind = "RemoteFunction", params = params, minInterval = minInterval, status = status or "log"}
	end
	local function re(path)
		return {path = path, kind = "RemoteEvent", params = {}, minInterval = 1, status = "log"}
	end
	local Schema = {
		Pickup = rf("AreaService/RF/PickupObject", 4, {{"objectKey", "string"}}),
		StartTrain = rf("TrainingService/RF/StartTraining", 1),
		StopTrain = rf("TrainingService/RF/StopTraining", 1),
		UnlockTreadmill = rf("TrainingService/RF/UnlockTreadmill", 2),
		BuyTool = rf("TrainingService/RF/BuyTrainTool", 1, {{"toolId", "string"}}),
		ClaimBonus = rf("TrainingService/RF/ClaimBonus", 1, {{"bonusId", "string"}}),
		Rebirth = rf("RebirthService/RF/Rebirth", 3),
		EquipBest = rf("PetService/RF/EquipBest", 2),
		DeletePets = rf("PetService/RF/Delete", 1, {{"guids", "table"}}, "files"),
		ClaimGift = rf("PlaytimeRewardService/RF/ClaimGift", 2, {{"index", "number"}}),
		ClaimDaily = rf("DailyRewardService/RF/ClaimReward", 3, {{"day", "number"}}),
		Warp = rf("WarpService/RF/WarpToLocation", 5, {{"location", "string", GameData.Warps}}),
		ToPlot = rf("PlotService/RF/TeleportToPlot", 5),
		Upgrade = rf("UpgradesService/RF/Upgrade", 1, {{"id", "string"}, {"amount", "number"}}, "files"),
		OfflineCash = rf("HeadService/RF/CollectOfflineCash", 3, nil, "files"),
		ClaimPass = rf("SeasonPassService/RF/ClaimPassReward", 1, {{"tier", "string", {"Free"}}, {"level", "number"}}, "files"),
		ClaimFreeShop = rf("FreeShopService/RF/Claim", 3, nil, "files"),
		GroupReward = rf("RewardService/RF/GroupReward", 5, nil, "files"),
		LimitedReward = rf("RewardService/RF/ClaimLimitedReward", 5, nil, "files"),
		HeadFed = re("HeadService/RE/HeadFed"),
		Bonus = re("TrainingService/RE/SpawnBonus"),
		Delivered = re("AreaService/RE/ObjectDelivered"),
		Note = re("NotificationService/RE/NotifySignal"),
		Caught = re("AreaService/RE/BossCaught")
	}
	local Remotes, Signals, Last, Att = {}, {}, {bonus = nil, bonusAt = 0, fedAt = 0, fedTotal = 0, deliveredAt = 0, note = "", caughtAt = 0}, {}
	local lastFire, jitter, gens, conns, cleanup, timers, shown = {}, {}, {}, {}, {}, {}, {}
	local UI = {toggles = {}, paras = {}, automation = {}, drops = {}, psToggles = {}, fpsDrop = nil}
	local Actions = {}
	local Orig = setmetatable({}, {__mode = "k"})
	local Slots = {}
	local Knit, ReplicaCtrl, TrainCtrl, GiftCtrl, Modifiers, PetsConfig
	local host, notifier
	local function onCleanup(fn) table.insert(cleanup, fn) end
	local function track(conn)
		table.insert(conns, conn)
		return conn
	end
	local function setSlot(key, value)
		if Slots[key] == nil then Slots[key] = value end
	end
	local function capture(inst, prop)
		local t = Orig[inst]
		if not t then
			t = {}
			Orig[inst] = t
		end
		if t[prop] == nil then t[prop] = inst[prop] end
		return t[prop]
	end
	local function notify(title, content, dur)
		if notifier then pcall(function() notifier:Notify({Title = title, Content = content, Duration = dur or 4}) end) end
	end
	local function notifyOnce(key, title, content)
		local fresh = shown[key] == nil
		shown[key] = true
		if fresh then notify(title, content, 5) end
	end
	local function debounce(key, secs)
		local allow = true
		local now = os.clock()
		local last = timers[key]
		if last and now - last < secs then
			allow = false
		else
			timers[key] = now
		end
		return allow
	end
	local function setStatus(text)
		S.status = text
		S.dirty = true
	end
	local function isEnabled(name)
		local a = Actions[name]
		return S.flags[name] == true or (S.flags.Master == true and a ~= nil and a.chain == true)
	end
	local function fmt(n)
		local out = tostring(n)
		if type(n) == "number" then
			local whole, frac = math.modf(n)
			local sign = whole < 0 and "-" or ""
			local text = tostring(math.floor(math.abs(whole) + 0.5))
			local k = 1
			while k > 0 do
				text, k = text:gsub("^(%d+)(%d%d%d)", "%1,%2")
			end
			out = sign .. text
			if frac ~= 0 then out = out .. string.format(".%02d", math.floor((frac < 0 and -frac or frac) * 100 + 0.5)) end
		end
		return out
	end
	local function getData()
		local out = nil
		if ReplicaCtrl then
			local ok, ready = pcall(function() return ReplicaCtrl:IsReplicaReady() end)
			if ok and ready then
				local ok2, data = pcall(function() return ReplicaCtrl:GetPlayerData() end)
				if ok2 and type(data) == "table" then out = data end
			end
		end
		return out
	end
	local function mod(name)
		local a, b, c = nil, nil, nil
		if Modifiers then
			local ok, r1, r2, r3 = pcall(function() return Modifiers.Get(Player, name) end)
			if ok then
				a, b, c = r1, r2, r3
			end
		end
		return a, b, c
	end
	local function cash()
		local data = getData()
		local cur = data and data.Currencies
		return (cur and cur.Cash) or 0
	end
	local function getCharacter()
		local char, hum, root = nil, nil, nil
		local c = Player.Character
		if c and c.Parent then
			local h = c:FindFirstChildOfClass("Humanoid")
			local r = c:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 then
				char, hum, root = c, h, r
			end
		end
		return char, hum, root
	end
	local function setLoop(name, isActive, intervalFn, fn)
		gens[name] = (gens[name] or 0) + 1
		local myGen = gens[name]
		task.spawn(function()
			local d
			while not Handle.Unloaded and gens[name] == myGen do
				local active = isActive()
				if active then
					local ok, err = pcall(fn)
					if not ok then notifyOnce("loop_" .. name, "Framework", "Loop " .. name .. " error: " .. tostring(err)) end
				end
				d = type(intervalFn) == "function" and (intervalFn() or 0.5) or intervalFn
				if not active then d = math.max(d, 0.5) end
				local t = 0
				while t < d and not Handle.Unloaded and gens[name] == myGen do
					task.wait(math.min(0.1, d - t))
					t = t + 0.1
				end
			end
		end)
	end
	local function waitStep(job, secs)
		local t = 0
		while t < secs and job.active == true do
			task.wait(0.1)
			t = t + 0.1
		end
		return job.active == true
	end
	local function fire(remote, ...)
		local args = table.pack(...)
		local ok, res = false, "missing"
		if remote then
			local cls = remote.ClassName
			if cls == "RemoteFunction" then
				local box = {}
				local th = task.spawn(function()
					local o, r = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
					box.ok = o
					box.res = r
				end)
				local t = 0
				while box.ok == nil and t < C.InvokeTimeout do
					task.wait(0.1)
					t = t + 0.1
				end
				if box.ok == nil then
					pcall(function() task.cancel(th) end)
					ok, res = false, "timeout"
				else
					ok, res = box.ok == true, box.res
					if box.ok ~= true then res = tostring(box.res) end
				end
			elseif cls == "RemoteEvent" or cls == "UnreliableRemoteEvent" then
				local o, err = pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
				ok, res = o, err
			else
				res = "unsupported"
			end
		end
		return ok, res
	end
	local function readyIn(key)
		local def = Schema[key]
		local left = (def and def.minInterval or 1) + (jitter[key] or 0) - (os.clock() - (lastFire[key] or -1000))
		return math.max(left, 0)
	end
	local function gateFire(key, ...)
		local remote = Remotes[key]
		local ok, res = false, "missing"
		if remote then
			lastFire[key] = os.clock()
			jitter[key] = math.random() * 0.15
			local args = table.pack(...)
			ok, res = fire(remote, table.unpack(args, 1, args.n))
		end
		return ok, res
	end
	local function fireWhenReady(key, job, ...)
		local args = table.pack(...)
		local ok, res = false, "cancel"
		local waiting = true
		while waiting do
			local left = readyIn(key)
			if left <= 0 then
				waiting = false
			elseif not waitStep(job, math.min(left, 0.25)) then
				waiting = false
				left = -1
			end
		end
		if job.active == true then
			ok, res = gateFire(key, table.unpack(args, 1, args.n))
		end
		return ok, res
	end
	local function fail(job, reason)
		local name = job.owner
		Att[name] = (Att[name] or 0) + 1
		setStatus(name .. " failed: " .. tostring(reason))
		if Att[name] >= C.MaxStepAttempts then
			Att[name] = 0
			S.blocked[name] = true
			notify("Framework", name .. " paused after repeated failures: " .. tostring(reason), 6)
		end
		return false, reason
	end
	local function succeed(job)
		Att[job.owner] = 0
		return true, "ok"
	end
	local function try(fn, fallback)
		local out = fallback
		local ok, res = pcall(fn)
		if ok then out = res end
		return out
	end
	local function loadModules()
		pcall(function()
			Knit = require(RS:WaitForChild("Packages", 5):WaitForChild("Knit", 5))
		end)
		ReplicaCtrl = try(function() return Knit.GetController("ReplicaController") end, nil)
		TrainCtrl = try(function() return Knit.GetController("TrainingController") end, nil)
		GiftCtrl = try(function() return Knit.GetController("PlaytimeRewardController") end, nil)
		Modifiers = try(function() return require(RS:WaitForChild("Modifiers", 5)) end, nil)
		PetsConfig = try(function() return require(RS:WaitForChild("Configs", 5):WaitForChild("PetsConfig", 5)) end, nil)
	end
	local function resolveRemotes()
		local found, missing = 0, {}
		pcall(function()
			local packages = RS:WaitForChild("Packages", 5)
			local index = packages and packages:WaitForChild("_Index", 5)
			local pkg = index and (index:FindFirstChild("sleitnick_knit@1.7.0") or index:FindFirstChild("sleitnick_knit"))
			local knit = pkg and pkg:FindFirstChild("knit")
			local services = knit and knit:WaitForChild("Services", 10)
			if not services then error("Knit Services folder missing") end
			for key, def in pairs(Schema) do
				local a, b, c = def.path:match("^(%w+)/(%w+)/(%w+)$")
				local svc = services:FindFirstChild(a)
				local inst = svc and svc:FindFirstChild(b) and svc[b]:FindFirstChild(c)
				if inst then
					if def.kind == "RemoteEvent" then
						Signals[key] = inst
					else
						Remotes[key] = inst
					end
					found = found + 1
				else
					table.insert(missing, key)
				end
			end
		end)
		local text = string.format("Remotes: %d found, %d missing", found, #missing)
		if #missing > 0 then
			local names = {}
			for i = 1, math.min(3, #missing) do table.insert(names, missing[i]) end
			text = text .. " (" .. table.concat(names, ", ") .. ")"
		end
		notify("Framework", text, 6)
	end
	local function connectSignals()
		local function hook(key, fn)
			local sig = Signals[key]
			if sig then track(sig.OnClientEvent:Connect(fn)) end
		end
		hook("Bonus", function(id)
			if type(id) == "string" then
				Last.bonus = id
				Last.bonusAt = os.clock()
			end
		end)
		hook("HeadFed", function(ownerId)
			if ownerId == Player.UserId then
				Last.fedAt = os.clock()
				Last.fedTotal = Last.fedTotal + 1
			end
		end)
		hook("Delivered", function()
			Last.deliveredAt = os.clock()
		end)
		hook("Note", function(kind, text)
			if type(text) == "string" then
				Last.note = tostring(kind) .. ": " .. text
				S.dirty = true
			end
		end)
		hook("Caught", function(_, victim)
			if victim == Player then Last.caughtAt = os.clock() end
		end)
	end
	local Move = {token = 0, tween = nil, marker = nil}
	local Char = {anchored = false, want = {}}
	local function applyChar()
		local char, hum, root = getCharacter()
		if root then
			local wantAnchor = Char.want.anchor == true
			if wantAnchor and not root.Anchored then
				root.Anchored = true
				Char.anchored = true
			elseif not wantAnchor and Char.anchored and root.Anchored then
				root.Anchored = false
				Char.anchored = false
			end
		else
			Char.anchored = false
		end
	end
	local function ensureMarker()
		local p = Move.marker
		if not (p and p.Parent) then
			p = Instance.new("Part")
			p.Name = "FYH_DestinationMarker"
			p.Size = Vector3.new(2, 0.3, 2)
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Material = Enum.Material.Neon
			p.Color = Color3.fromRGB(80, 200, 255)
			p.Transparency = 1
			p.Parent = Workspace
			Move.marker = p
			onCleanup(function() pcall(function() p:Destroy() end) end)
		end
		return Move.marker
	end
	local function hideMarkerSafe()
		if Move.marker and Move.marker.Parent then Move.marker.Transparency = 1 end
	end
	local function cancelMove()
		Move.token = Move.token + 1
		if Move.tween then
			pcall(function() Move.tween:Cancel() end)
			Move.tween = nil
		end
		Char.want.anchor = nil
		applyChar()
		hideMarkerSafe()
	end
	local function showMarker(pos)
		if S.opt.Marker then
			local p = ensureMarker()
			if p then
				p.CFrame = CFrame.new(pos)
				p.Transparency = 0.3
			end
		end
	end
	local rayParams = RaycastParams.new()
	local function floorPos(pos, up)
		local out = Vector3.new(pos.X, pos.Y, pos.Z)
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = {Player.Character or Workspace}
		local r = Workspace:Raycast(Vector3.new(pos.X, pos.Y + 30, pos.Z), Vector3.new(0, -80, 0), rayParams)
		if r then out = Vector3.new(r.Position.X, r.Position.Y + (up or 3.2), r.Position.Z) end
		return out
	end
	local function tweenTo(target, job, myTok, root, hum)
		local speed = math.max(hum.WalkSpeed, 1) * S.opt.TweenMult
		local start = os.clock()
		local deadline = start + S.opt.Timeout
		Char.want.anchor = true
		applyChar()
		local tw = nil
		local running = true
		while running do
			local remain = (root.Position - target).Magnitude
			if remain <= 0.5 or job.active ~= true or Move.token ~= myTok or Handle.Unloaded or os.clock() >= deadline then
				running = false
			else
				local dur = remain / math.max(speed, 0.1)
				if dur > deadline - os.clock() then dur = deadline - os.clock() end
				local t0 = os.clock()
				if tw then pcall(function() tw:Cancel() end) end
				tw = TweenService:Create(root, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = CFrame.new(target) * root.CFrame.Rotation})
				Move.tween = tw
				tw:Play()
				local inner = true
				while inner do
					task.wait(0.1)
					local sp = math.max(hum.WalkSpeed, 1) * S.opt.TweenMult
					if math.abs(sp - speed) > speed * 0.1 and os.clock() - t0 >= 1 then
						speed = sp
						inner = false
					elseif not tw:IsPlaying() or job.active ~= true or Move.token ~= myTok or os.clock() >= deadline then
						inner = false
					end
				end
			end
		end
		if Move.tween then
			pcall(function() Move.tween:Cancel() end)
			Move.tween = nil
		end
		Char.want.anchor = nil
		applyChar()
		root.AssemblyLinearVelocity = Vector3.new()
		local arrived = (root.Position - target).Magnitude <= math.max(S.opt.Arrive, 0.5)
		local complete = waitStep(job, C.PostMoveDelay)
		hideMarkerSafe()
		job.noDelay = true
		return arrived and complete
	end
	local function moveTo(rawPos, job, opts)
		local char, hum, root = getCharacter()
		local ok = false
		if char then
			local pos = rawPos
			if not (opts and opts.exact) then pos = floorPos(rawPos, opts and opts.up) end
			local target = Vector3.new(pos.X, pos.Y, pos.Z)
			local myTok = Move.token + 1
			Move.token = myTok
			if Move.tween then
				pcall(function() Move.tween:Cancel() end)
				Move.tween = nil
			end
			Char.want.anchor = nil
			applyChar()
			showMarker(pos)
			local method = S.opt.Move
			if method == "Teleport" then
				root.CFrame = CFrame.new(target) * root.CFrame.Rotation
				root.AssemblyLinearVelocity = Vector3.new()
				root.AssemblyAngularVelocity = Vector3.new()
				ok = waitStep(job, C.PostMoveDelay)
				hideMarkerSafe()
				job.noDelay = true
			elseif method == "Tween" then
				ok = tweenTo(target, job, myTok, root, hum)
			else
				local start = os.clock()
				local arrived = false
				if S.opt.Pathfind then
					local okp, waypoints = pcall(function()
						local path = PathService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
						path:ComputeAsync(root.Position, target)
						if path.Status ~= Enum.PathStatus.Success then error("no path") end
						return path:GetWaypoints()
					end)
					if okp and waypoints then
						local following = true
						for i = 2, #waypoints do
							if following then
								local wp = waypoints[i].Position
								local t0 = os.clock()
								hum:MoveTo(wp)
								local stepping = true
								while stepping do
									task.wait(0.1)
									if os.clock() - t0 >= 1.5 then
										hum:MoveTo(wp)
										t0 = os.clock()
									end
									if job.active ~= true or Move.token ~= myTok or (root.Position - wp).Magnitude <= math.max(S.opt.Arrive, 1.5) or os.clock() - t0 > 4 or os.clock() - start > S.opt.Timeout then stepping = false end
								end
								if job.active ~= true or Move.token ~= myTok or os.clock() - start > S.opt.Timeout then following = false end
							end
						end
						arrived = (root.Position - target).Magnitude <= S.opt.Arrive + 2
					end
				end
				local reached = false
				local conn = hum.MoveToFinished:Connect(function() reached = true end)
				local walking = not arrived
				while walking do
					hum:MoveTo(target)
					reached = false
					local t0 = os.clock()
					local stepping = true
					while stepping do
						task.wait(0.05)
						if reached or job.active ~= true or Move.token ~= myTok or (root.Position - target).Magnitude <= S.opt.Arrive or os.clock() - t0 > 1.5 or os.clock() - start > S.opt.Timeout then stepping = false end
					end
					arrived = (root.Position - target).Magnitude <= S.opt.Arrive
					if arrived or job.active ~= true or Move.token ~= myTok or os.clock() - start > S.opt.Timeout then walking = false end
				end
				pcall(function() conn:Disconnect() end)
				hideMarkerSafe()
				if job.active == true and Move.token == myTok then
					if arrived then
						ok = true
					else
						ok = tweenTo(target, job, myTok, root, hum)
					end
				end
			end
		end
		return ok
	end
	local function instantTp(pos, job)
		local char, hum, root = getCharacter()
		if not char or job.active ~= true then return false end
		cancelMove()
		local target = floorPos(pos)
		hum.Sit = false
		root.CFrame = CFrame.new(target) * root.CFrame.Rotation
		root.AssemblyLinearVelocity = Vector3.new()
		root.AssemblyAngularVelocity = Vector3.new()
		return waitStep(job, C.FeedSettle)
	end
	local function firePrompt(prompt)
		if not prompt or not prompt.Enabled then return false end
		local ok = pcall(function()
			capture(prompt, "HoldDuration")
			capture(prompt, "RequiresLineOfSight")
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			if typeof(fireproximityprompt) == "function" then
				fireproximityprompt(prompt)
			else
				prompt:InputHoldBegin()
				task.wait()
				prompt:InputHoldEnd()
			end
		end)
		return ok
	end
	local function ensureFree(job)
		local ok, reason = true, "free"
		if Player:GetAttribute("IsTraining") == true or Player:GetAttribute("IsTrainingLocal") == true then
			pcall(function()
				if TrainCtrl then TrainCtrl:StopTraining(true) end
			end)
			local t = 0
			while t < 3 and job.active == true and (Player:GetAttribute("IsTraining") == true or Player:GetAttribute("IsTrainingLocal") == true) do
				task.wait(0.2)
				t = t + 0.2
			end
			if Player:GetAttribute("IsTraining") == true and Remotes.StopTrain then
				gateFire("StopTrain")
				local t2 = 0
				while t2 < 3 and job.active == true and Player:GetAttribute("IsTraining") == true do
					task.wait(0.2)
					t2 = t2 + 0.2
				end
			end
			if Player:GetAttribute("IsTraining") == true then ok, reason = false, "still training" end
		end
		return ok, reason
	end
	local Seq = {queue = {}, cur = nil, waitUntil = 0, serial = 0}
	local function pushJob(owner, target, priority, run, moves)
		Seq.serial = Seq.serial + 1
		local job = {owner = owner, key = type(target) == "table" and (target.key or tostring(target)) or tostring(target), target = target, priority = priority or 10, run = run, moves = moves == true, active = false, cancel = false, requeue = nil, noDelay = false, start = 0, at = os.clock(), seq = Seq.serial}
		table.insert(Seq.queue, job)
		return job
	end
	local function hasJob(owner, key)
		local found = false
		local c = Seq.cur
		if c and c.owner == owner and c.key == key then
			found = true
		else
			for _, j in ipairs(Seq.queue) do
				if j.owner == owner and j.key == key then
					found = true
					break
				end
			end
		end
		return found
	end
	local function removeJobs(pred)
		local keep = {}
		for _, j in ipairs(Seq.queue) do
			if not pred(j) then table.insert(keep, j) end
		end
		Seq.queue = keep
	end
	local function cancelAllJobs()
		removeJobs(function() return true end)
		local c = Seq.cur
		if c then
			c.cancel = true
			c.active = false
			c.requeue = nil
		end
		cancelMove()
	end
	local function seqTick()
		local c = Seq.cur
		if c then
			local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
			local dead = (not Player.Character) or (not Player.Character.Parent) or (hum ~= nil and hum.Health <= 0)
			if os.clock() - c.start > C.JobTimeout or dead then
				c.cancel = true
				c.active = false
				c.requeue = nil
				S.origin = nil
			end
		elseif os.clock() >= Seq.waitUntil and #Seq.queue > 0 and Player:GetAttribute("PlayingCutscene") ~= true then
			local best, bestI, bestEff = nil, 0, -1
			for i, j in ipairs(Seq.queue) do
				local eff = j.priority
				if j.priority <= 10 then eff = math.min(j.priority + (os.clock() - j.at) * 0.25, 30) end
				if eff > bestEff then
					best, bestI, bestEff = j, i, eff
				elseif eff == bestEff and best and j.at < best.at then
					best, bestI = j, i
				end
			end
			table.remove(Seq.queue, bestI)
			task.spawn(function()
				local job = best
				Seq.cur = job
				job.active = true
				job.start = os.clock()
				S.cur = job.owner
				local owner = Actions[job.owner]
				if owner and owner.chain and owner.moves and not S.origin then
					local c3, h3, r3 = getCharacter()
					if r3 then S.origin = r3.Position end
				end
				local ok, reason = true, "ok"
				if job.moves then
					local freeOk, freeReason = ensureFree(job)
					if not freeOk then ok, reason = false, freeReason end
				end
				if ok and job.active == true then
					local ok2, r1, r2 = pcall(job.run, job)
					if ok2 then
						ok, reason = r1, r2
					else
						ok, reason = false, "error: " .. tostring(r1)
					end
				elseif ok then
					ok, reason = false, "cancelled"
				end
				job.active = false
				if job.requeue == 1 and not Handle.Unloaded then pushJob(job.owner, job.target, job.priority, job.run, job.moves) end
				Seq.cur = nil
				S.cur = ""
				if type(reason) == "string" and reason:sub(1, 5) == "error" then notify("Framework", job.owner .. " job " .. reason, 5) end
				Seq.waitUntil = os.clock() + (job.noDelay and 0 or C.ActionDelay)
			end)
		end
	end
	local function cancelManual()
		removeJobs(function(j) return j.owner == "ManualClick" end)
		local c = Seq.cur
		if c and c.owner == "ManualClick" then
			c.cancel = true
			c.active = false
		end
		cancelMove()
	end
	local function setupClick()
		local function submit(pos)
			removeJobs(function(j) return j.owner == "ManualClick" end)
			local c = Seq.cur
			if c and c.owner ~= "ManualClick" and c.priority <= 30 then
				c.cancel = true
				c.active = false
				c.requeue = 1
			end
			pushJob("ManualClick", pos, 50, function(j) return moveTo(pos, j) and true or false end, true)
		end
		local function cast(origin, dir)
			if S.clickDest then
				local char, hum, root = getCharacter()
				if char then
					rayParams.FilterType = Enum.RaycastFilterType.Exclude
					rayParams.FilterDescendantsInstances = {char}
					local r = Workspace:Raycast(origin, dir.Unit * 1000, rayParams)
					if not r or not r.Instance or (r.Instance:IsA("Terrain") and r.Material == Enum.Material.Air) then
						if debounce("noodest", 3) then notify("Framework", "No valid destination", 3) end
					else
						local up = hum.HipHeight + root.Size.Y / 2
						local leg = char:FindFirstChild("Left Leg")
						if leg and leg:IsA("BasePart") then up = leg.Size.Y + root.Size.Y / 2 end
						submit(r.Position + Vector3.new(0, up, 0))
					end
				end
			end
		end
		track(UIS.InputBegan:Connect(function(input, processed)
			local cam = Workspace.CurrentCamera
			if cam and S.clickDest and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				local loc = UIS:GetMouseLocation()
				local ray = cam:ViewportPointToRay(loc.X, loc.Y)
				cast(ray.Origin, ray.Direction)
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(pos, processed)
			local cam = Workspace.CurrentCamera
			if cam and S.clickDest and not processed then
				local ray = cam:ScreenPointToRay(pos.X, pos.Y)
				cast(ray.Origin, ray.Direction)
			end
		end))
	end
	local GD = GameData
	local function objectTools(char)
		local list = {}
		local bp = Player:FindFirstChildOfClass("Backpack")
		if bp then
			for _, t in ipairs(bp:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute("ItemType") == "Object" then table.insert(list, t) end
			end
		end
		if char then
			for _, t in ipairs(char:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute("ItemType") == "Object" then table.insert(list, t) end
			end
		end
		return list
	end
	local function inventoryObjects(data)
		local n = 0
		local inv = data and data.Inventory
		if type(inv) == "table" then
			for _, e in pairs(inv) do
				if type(e) == "table" and e.itemType == "Object" then n = n + 1 end
			end
		end
		return n
	end
	local function findHead()
		local folder = Workspace:FindFirstChild("FeedHeads")
		local head = folder and folder:FindFirstChild(tostring(Player.UserId))
		local part = head and (head.PrimaryPart or head:FindFirstChildWhichIsA("BasePart", true)) or nil
		return head, part
	end
	local function spawnPos()
		local out = nil
		local det = Workspace:FindFirstChild("SpawnDetector")
		if det and det:IsA("BasePart") then
			out = det.Position + Vector3.new(0, det.Size.Y / 2 + 3, 0)
		else
			local sp = Workspace:FindFirstChildOfClass("SpawnLocation")
			if sp then out = sp.Position + Vector3.new(0, 4, 0) end
		end
		return out
	end
	local function pickObject(root)
		local best, bestScore, bestZone = nil, nil, nil
		local folder = Workspace:FindFirstChild("ZoneObjects")
		if folder then
			local highKg = S.sel.Obj == "Highest Kg"
			local zone = S.sel.Zone
			for _, zf in ipairs(folder:GetChildren()) do
				if S.zoneBlock[zf.Name] ~= true and (zone == "Nearest" or zf.Name == zone) then
					for _, m in ipairs(zf:GetChildren()) do
						if m:IsA("Model") and m:HasTag("ZoneObject") and m:GetAttribute("Hidden") ~= true and m:GetAttribute("Removing") ~= true then
							local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
							if part then
								local score = highKg and -(m:GetAttribute("Kg") or 0) or (part.Position - root.Position).Magnitude
								if not best or score < bestScore then
									best, bestScore, bestZone = m, score, zf.Name
								end
							end
						end
					end
				end
			end
		end
		return best, bestZone
	end
	local standZone, zoneSearchAt = nil, 0
	local function findTrainZone()
		local out = nil
		if standZone and standZone.Parent then
			out = standZone
		elseif os.clock() - zoneSearchAt >= 5 then
			zoneSearchAt = os.clock()
			standZone = Workspace:FindFirstChild("TreadmillDetectionZone", true)
			out = standZone
		end
		return out
	end
	local function toolIndex(id)
		local out = nil
		for i, t in ipairs(GD.Tools) do
			if t[1] == id then
				out = i
				break
			end
		end
		return out
	end
	local function ownsTool(owned, id)
		local out = owned[id] ~= nil
		if not out then
			for _, v in pairs(owned) do
				if v == id then
					out = true
					break
				end
			end
		end
		return out
	end
	local function nextTool(data)
		local outId, outCost = nil, nil
		local owned = (data and data.OwnedTrainTools) or {}
		local sel = S.sel.Tool
		local money = cash()
		if sel ~= "Best Affordable" then
			local i = toolIndex(sel)
			if i and not ownsTool(owned, sel) and (i <= 2 or ownsTool(owned, GD.Tools[i - 1][1])) and money >= GD.Tools[i][2] then
				outId, outCost = sel, GD.Tools[i][2]
			end
		else
			local best = 1
			for i, t in ipairs(GD.Tools) do
				if ownsTool(owned, t[1]) and i > best then best = i end
			end
			local nxt = GD.Tools[best + 1]
			if nxt and money >= nxt[2] then outId, outCost = nxt[1], nxt[2] end
		end
		return outId, outCost
	end
	local function upPrice(id, level)
		local out = nil
		local def = GD.Upgrades[id] or GD.Upgrades.TrainGain
		if level >= 1 and level <= def.max then
			if id == "Carry" then
				out = 50 ^ level * 100000
			elseif level == 1 then
				out = 100
			else
				local m = GD.TrainGainTiers[1][2]
				for _, t in ipairs(GD.TrainGainTiers) do
					if t[1] > level then break end
					m = t[2]
				end
				out = 100 * m ^ level
			end
		end
		return out
	end
	local function bulkPrice(id, level, count)
		local sum = 0
		local valid = true
		for i = 1, count do
			local p = upPrice(id, level + i)
			if not p then
				valid = false
			else
				sum = sum + p
			end
		end
		if not valid then sum = math.huge end
		return sum
	end
	local function maxBuyable(id, level, money)
		local n, total = 0, 0
		local running = true
		for i = 1, 1000 do
			if running then
				local p = upPrice(id, level + i)
				if not p or total + p > money then
					running = false
				else
					total = total + p
					n = i
				end
			end
		end
		return n, total
	end
	local function rewardBlocked(key, token) return S.rw[key] == token end
	local function waitState(job, secs, cond)
		local met, t = false, 0
		local running = true
		while running do
			if cond() then
				met, running = true, false
			elseif t >= secs or job.active ~= true then
				running = false
			else
				task.wait(0.1)
				t = t + 0.1
			end
		end
		if not met and job.active == true then met = cond() end
		return met
	end
	local function addAction(a)
		Actions[a.name] = a
		table.insert(Actions, a)
	end
	local function pickStep(job)
		local obj = job.target.obj
		local part = obj.Parent and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true))
		if not part then return true, "object gone", false end
		if not instantTp(part.Position, job) then
			local ok, reason = fail(job, "teleport to object failed")
			return ok, reason, false
		end
		if not obj.Parent or obj:GetAttribute("Hidden") == true then return true, "already taken", false end
		local before = #objectTools(Player.Character)
		local beforeInv = inventoryObjects(getData())
		local function taken()
			return obj.Parent == nil or obj:GetAttribute("Hidden") == true or #objectTools(Player.Character) > before or inventoryObjects(getData()) > beforeInv or Player:GetAttribute("Chased") == true
		end
		local got = false
		if firePrompt(obj:FindFirstChildWhichIsA("ProximityPrompt", true)) then
			got = waitState(job, C.PromptWait, taken)
		end
		if not got then
			local okF, res = fireWhenReady("Pickup", job, obj:GetAttribute("ObjectKey") or obj.Name)
			if not okF and res == "cancel" then return false, "cancelled", false end
			if not okF or res == false then
				S.zoneBlock[job.target.zone] = true
				notify("Framework", "Zone " .. tostring(job.target.zone) .. " refused the pickup, trying other zones", 4)
				local ok, reason = fail(job, "PickupObject " .. tostring(res))
				return ok, reason, false
			end
			got = waitState(job, GD.Inferred.PickupWait, taken)
		end
		if not got then
			local ok, reason = fail(job, "pickup unconfirmed")
			return ok, reason, false
		end
		return true, "ok", true
	end
	local function deliverStep(job)
		if Player:GetAttribute("InSpawn") == true then return true, "ok" end
		local function delivered()
			return Player:GetAttribute("InSpawn") == true or #objectTools(Player.Character) == 0
		end
		local sp = spawnPos()
		if sp and instantTp(sp, job) and waitState(job, 2, delivered) then return true, "ok" end
		local okW, resW = fireWhenReady("ToPlot", job)
		if okW and waitState(job, GD.Inferred.DeliverWait, delivered) then return true, "ok" end
		return fail(job, "delivery unconfirmed " .. tostring(resW))
	end
	local function feedStep(job)
		if not waitState(job, 2, function() return #objectTools(Player.Character) > 0 end) then
			return succeed(job)
		end
		local head, part = findHead()
		if not part then return fail(job, "head not found") end
		local char, hum, root = getCharacter()
		if not char then return false, "no character" end
		local radius = head:GetAttribute("Radius") or 3
		local flat = Vector3.new(root.Position.X - part.Position.X, 0, root.Position.Z - part.Position.Z)
		local spot = part.Position + (flat.Magnitude > 0.1 and flat.Unit or Vector3.new(1, 0, 0)) * (radius + GD.Inferred.FeedRange)
		if not instantTp(spot, job) then return fail(job, "teleport to head failed") end
		local function attempt()
			local tool = objectTools(Player.Character)[1]
			if not tool then return true end
			local began = os.clock()
			hum:EquipTool(tool)
			task.wait(0.1)
			firePrompt(head:FindFirstChildWhichIsA("ProximityPrompt", true))
			return waitState(job, GD.Inferred.FeedWait, function() return Last.fedAt >= began or #objectTools(Player.Character) == 0 end)
		end
		if attempt() then return succeed(job) end
		hum:UnequipTools()
		task.wait(0.3)
		if attempt() then return succeed(job) end
		return fail(job, "feed unconfirmed")
	end
	local function feedRun(job)
		if not getCharacter() then return false, "no character" end
		local phase = job.target.phase
		if phase == "pick" then
			local ok, reason, got = pickStep(job)
			if not got then return ok, reason end
			phase = "deliver"
		end
		if phase == "deliver" then
			local ok, reason = deliverStep(job)
			if not ok then return ok, reason end
		end
		local ok, reason = feedStep(job)
		if ok then job.noDelay = true end
		return ok, reason
	end
	addAction({
		name = "Feed", chain = true, moves = true, priority = 10,
		canRun = function()
			local target = nil
			local char, hum, root = getCharacter()
			if char and Player:GetAttribute("InRagdoll") ~= true then
				local tools = objectTools(char)
				if #tools > 0 then
					if inventoryObjects(getData()) < #tools and Player:GetAttribute("InSpawn") ~= true then
						target = {phase = "deliver", key = "deliver"}
					else
						target = {phase = "feed", key = "feed"}
					end
				else
					local obj, zone = pickObject(root)
					if obj then target = {phase = "pick", key = "pick:" .. obj.Name, obj = obj, zone = zone} end
				end
			end
			return target
		end,
		run = feedRun
	})
	addAction({
		name = "Train", chain = true, moves = true, priority = 9,
		canRun = function()
			local target = nil
			if Remotes.StartTrain and Player:GetAttribute(GD.UnlockAttr) == true and Player:GetAttribute("IsTraining") ~= true and Player:GetAttribute("InRagdoll") ~= true and findTrainZone() then
				target = {key = "train"}
			end
			return target
		end,
		run = function(job)
			local ok, reason = true, "ok"
			local zone = findTrainZone()
			if not zone then
				reason = "treadmill zone not found"
			elseif not moveTo(zone.Position, job, {exact = true}) then
				ok, reason = fail(job, "move to treadmill failed")
			elseif waitState(job, GD.Inferred.TrainWait, function() return Player:GetAttribute("IsTraining") == true end) then
				ok, reason = succeed(job)
			else
				local okF, res = fireWhenReady("StartTrain", job)
				if not okF then
					ok, reason = fail(job, "StartTraining " .. tostring(res))
				elseif waitState(job, GD.Inferred.RemoteWait, function() return Player:GetAttribute("IsTraining") == true end) then
					ok, reason = succeed(job)
				else
					ok, reason = fail(job, "training unconfirmed")
				end
			end
			return ok, reason
		end
	})
	addAction({
		name = "Unlock", chain = true, priority = 8,
		canRun = function()
			local target = nil
			if Remotes.UnlockTreadmill and Player:GetAttribute(GD.UnlockAttr) ~= true and cash() >= GD.UnlockPrice then
				target = {key = "unlock"}
			end
			return target
		end,
		run = function(job)
			local ok, reason = true, "ok"
			local okF, res = fireWhenReady("UnlockTreadmill", job)
			if not okF then
				ok, reason = fail(job, "UnlockTreadmill " .. tostring(res))
			elseif waitState(job, GD.Inferred.RemoteWait, function() return Player:GetAttribute(GD.UnlockAttr) == true end) then
				ok, reason = succeed(job)
			else
				ok, reason = fail(job, "unlock unconfirmed")
			end
			return ok, reason
		end
	})
	addAction({
		name = "BuyTool", chain = true, priority = 7,
		canRun = function()
			local target = nil
			local id = nextTool(getData())
			if Remotes.BuyTool and id then target = {key = "buy:" .. id, id = id} end
			return target
		end,
		run = function(job)
			local ok, reason = true, "ok"
			local id = job.target.id
			local okF, res = fireWhenReady("BuyTool", job, id)
			if not okF then
				ok, reason = fail(job, "BuyTrainTool " .. tostring(res))
			elseif waitState(job, GD.Inferred.RemoteWait, function()
				local owned = getData()
				owned = owned and owned.OwnedTrainTools or {}
				return Player:GetAttribute("EquippedTrainTool") == id or ownsTool(owned, id)
			end) then
				ok, reason = succeed(job)
			else
				ok, reason = fail(job, "purchase unconfirmed")
			end
			return ok, reason
		end
	})
	addAction({
		name = "Upgrade", chain = true, priority = 6,
		canRun = function()
			local target = nil
			if Remotes.Upgrade then
				local id = S.sel.Upg or "TrainGain"
				local def = GD.Upgrades[id] or GD.Upgrades.TrainGain
				local data = getData() or {}
				local level = (data.Upgrades and data.Upgrades[id]) or 0
				local money = cash()
				local n = maxBuyable(id, level, money)
				if n >= 1 and level < def.max then
					local amt = 1
					if S.sel.UpgAmt == "Buy Half" then
						amt = math.max(1, math.ceil(n / 2))
					elseif S.sel.UpgAmt == "Buy Max" then
						amt = n
					end
					amt = math.min(amt, def.max - level)
					if bulkPrice(id, level, amt) > money then amt = 1 end
					if bulkPrice(id, level, amt) <= money then target = {key = "upgrade:" .. id, id = id, amt = amt} end
				end
			end
			return target
		end,
		run = function(job)
			local ok, reason = true, "ok"
			local id, amt = job.target.id, job.target.amt
			local data = getData()
			local before = (data and data.Upgrades and data.Upgrades[id]) or 0
			local okF, res = fireWhenReady("Upgrade", job, id, amt)
			if not okF then
				ok, reason = fail(job, "Upgrade " .. tostring(res))
			elseif waitState(job, GD.Inferred.RemoteWait, function()
				local d2 = getData()
				local lvl = d2 and d2.Upgrades and d2.Upgrades[id]
				return lvl ~= nil and lvl ~= before
			end) then
				ok, reason = succeed(job)
			else
				ok, reason = fail(job, "upgrade unconfirmed")
			end
			return ok, reason
		end
	})
	addAction({
		name = "Rebirth", chain = true, priority = 5,
		canRun = function()
			local target = nil
			local data = getData()
			if Remotes.Rebirth and data then
				local entry = GD.Rebirth[(data.Rebirth or 0) + 1]
				if entry and (data.HeadKg or 0) >= entry[1] then target = {key = "rebirth"} end
			end
			return target
		end,
		run = function(job)
			local ok, reason = true, "ok"
			local before = (getData() or {}).Rebirth or 0
			local okF, res = fireWhenReady("Rebirth", job)
			if not okF then
				ok, reason = fail(job, "Rebirth " .. tostring(res))
			elseif waitState(job, GD.Inferred.RemoteWait, function()
				local d2 = getData()
				return d2 ~= nil and (d2.Rebirth or 0) ~= before
			end) then
				ok, reason = succeed(job)
			else
				ok, reason = fail(job, "rebirth unconfirmed")
			end
			return ok, reason
		end
	})
	addAction({name = "Pets", remoteOnly = true, chain = true, interval = 0.5, loop = function()
		local data = getData()
		if Remotes.EquipBest and type(data) == "table" and type(data.Pets) == "table" then
			local ids = {}
			for id in pairs(data.Pets) do table.insert(ids, id) end
			table.sort(ids)
			local sig = table.concat(ids, ",")
			if #ids > 0 and sig ~= S.petsSig and readyIn("EquipBest") <= 0 then
				local ok, res = gateFire("EquipBest")
				if ok and res ~= false then
					S.petsSig = sig
					setStatus("Equipped best pets")
				end
			end
		end
	end})
	addAction({name = "Bonus", remoteOnly = true, chain = true, interval = 0.25, loop = function()
		if Remotes.ClaimBonus and Last.bonus then
			if Player:GetAttribute("IsTraining") ~= true or os.clock() - Last.bonusAt > 10 then
				Last.bonus = nil
			elseif readyIn("ClaimBonus") <= 0 then
				local id = Last.bonus
				Last.bonus = nil
				local ok, res = gateFire("ClaimBonus", id)
				if ok and res ~= false then setStatus("Claimed training bonus") end
			end
		end
	end})
	addAction({name = "Rewards", remoteOnly = true, chain = true, interval = 1, loop = function()
		local data = getData()
		if data then
			local acted = false
			if Remotes.OfflineCash and type(data.OfflineCash) == "number" and data.OfflineCash > 0 and not rewardBlocked("offline", data.OfflineCash) and readyIn("OfflineCash") <= 0 then
				local ok = gateFire("OfflineCash")
				if ok then
					S.rw.offline = data.OfflineCash
					setStatus("Collected offline cash")
				end
				acted = true
			end
			local dr = data.DailyReward
			if not acted and Remotes.ClaimDaily and type(dr) == "table" and type(dr.LastClaimedDate) == "number" and os.time() - dr.LastClaimedDate >= GD.DailyWait and (dr.LastClaimedDay or 0) < GD.DailyDays and not rewardBlocked("daily", dr.LastClaimedDate) and readyIn("ClaimDaily") <= 0 then
				local ok = gateFire("ClaimDaily", (dr.LastClaimedDay or 0) + 1)
				if ok then
					S.rw.daily = dr.LastClaimedDate
					setStatus("Claimed daily reward")
				end
				acted = true
			end
			if not acted and Remotes.ClaimGift and GiftCtrl and readyIn("ClaimGift") <= 0 then
				local okG, session = pcall(function() return GiftCtrl:GetSessionTime() end)
				if okG and type(session) == "number" then
					if session < (S.lastSession or 0) then S.giftDone = {} end
					S.lastSession = session
					for i, tm in ipairs(GD.Gifts) do
						local okC, claimed = pcall(function() return GiftCtrl:IsGiftClaimed(i) end)
						if okC and not claimed and S.giftDone[i] ~= true and (S.giftFail[i] or 0) < 2 and session >= tm then
							local ok2, res2 = gateFire("ClaimGift", i)
							if ok2 and res2 ~= false then
								S.giftDone[i] = true
								setStatus("Claimed playtime gift " .. i)
							else
								S.giftFail[i] = (S.giftFail[i] or 0) + 1
							end
							acted = true
							break
						end
					end
				end
			end
			if not acted and Remotes.ClaimFreeShop and readyIn("ClaimFreeShop") <= 0 and type(data.LastFreeShopClaim) == "number" and data.LastFreeShopClaim < GD.FreeShopIndex and not rewardBlocked("freeshop", data.LastFreeShopClaim) then
				local ok3 = gateFire("ClaimFreeShop")
				if ok3 then
					S.rw.freeshop = data.LastFreeShopClaim
					setStatus("Claimed free shop item")
				end
			end
		end
	end})
	addAction({name = "Pass", remoteOnly = true, chain = true, interval = 1, loop = function()
		local data = getData()
		local level = mod("SeasonPassLevel")
		if Remotes.ClaimPass and data and type(level) == "number" and readyIn("ClaimPass") <= 0 then
			local claims = data.SeasonPass
			local free = type(claims) == "table" and type(claims.Free) == "table" and claims.Free or {}
			for lvl = 1, math.min(GD.PassLevels, level) do
				if free[tostring(lvl)] ~= true and not rewardBlocked("pass" .. lvl, level) then
					local ok = gateFire("ClaimPass", "Free", lvl)
					if ok then
						S.rw["pass" .. lvl] = level
						setStatus("Claimed season pass level " .. lvl)
					end
					break
				end
			end
		end
	end})
	local function remoteLoops()
		for _, a in ipairs(Actions) do
			if a.remoteOnly and a.loop then
				setLoop("r_" .. a.name, function() return isEnabled(a.name) and not S.blocked[a.name] end, a.interval or 1, a.loop)
			end
		end
	end
	local function orchLoop()
		local char, hum, root = getCharacter()
		if root and Player:GetAttribute("PlayingCutscene") ~= true then
			removeJobs(function(j)
				local a = Actions[j.owner]
				return a ~= nil and not isEnabled(j.owner)
			end)
			if S.origin and #Seq.queue == 0 and not Seq.cur then
				local anyMove = false
				for _, a in ipairs(Actions) do
					if a.moves and isEnabled(a.name) and not S.blocked[a.name] then anyMove = true end
				end
				if not anyMove then
					local o = S.origin
					S.origin = nil
					pushJob("Return", "origin", 40, function(job) return moveTo(o, job) and true or false end, true)
				end
			end
			if #Seq.queue == 0 and not Seq.cur then
				local bestP, candidates = -1, {}
				for _, a in ipairs(Actions) do
					if not a.remoteOnly and isEnabled(a.name) and not S.blocked[a.name] then
						local ok, target = pcall(a.canRun)
						if ok and target ~= nil and not hasJob(a.name, target.key or tostring(target)) then
							if a.priority > bestP then
								bestP = a.priority
								candidates = {}
							end
							if a.priority == bestP then table.insert(candidates, {a = a, target = target}) end
						end
					end
				end
				if #candidates > 0 then
					S.rr = ((S.rr or 0) % #candidates) + 1
					local pick = candidates[S.rr]
					pushJob(pick.a.name, pick.target, pick.a.priority, pick.a.run, pick.a.moves)
				end
			end
		end
	end
	local PS = {queue = {}, seen = setmetatable({}, {__mode = "k"}), touched = {fx = setmetatable({}, {__mode = "k"}), post = setmetatable({}, {__mode = "k"}), track = setmetatable({}, {__mode = "k"})}, freezePrev = false, shadowOff = false}
	local function weak() return setmetatable({}, {__mode = "k"}) end
	local psCount, psStatus
	local function psActive(key)
		return S.PS[key] == true or (S.PS.Master == true and (key == "Particles" or key == "PostFX" or key == "Quality" or key == "Freeze"))
	end
	local function enqueue(inst, kind)
		if not PS.seen[inst] then
			PS.seen[inst] = true
			table.insert(PS.queue, {inst = inst, kind = kind})
		end
	end
	local function processItem(item)
		local inst, kind = item.inst, item.kind
		local t = Orig[inst]
		if kind == "track" then
			if psActive("Freeze") then
				if inst.Speed ~= 0 then
					capture(inst, "Speed")
					pcall(function() inst:AdjustSpeed(0) end)
					PS.touched.track[inst] = true
				end
			elseif t and t.Speed ~= nil then
				pcall(function() inst:AdjustSpeed(t.Speed) end)
				t.Speed = nil
				PS.touched.track[inst] = nil
			end
		elseif inst.Parent then
			local active = psActive(kind == "fx" and "Particles" or "PostFX")
			if active then
				if inst.Enabled then
					capture(inst, "Enabled")
					inst.Enabled = false
					PS.touched[kind][inst] = true
				end
			elseif t and t.Enabled ~= nil then
				inst.Enabled = t.Enabled
				t.Enabled = nil
				PS.touched[kind][inst] = nil
			end
		end
	end
	local function requeueTouched(kind)
		for inst in pairs(PS.touched[kind]) do
			table.insert(PS.queue, {inst = inst, kind = kind})
			PS.touched[kind][inst] = nil
		end
	end
	local function psTick()
		local activePost, activeTrack = psActive("PostFX"), psActive("Freeze")
		if not psActive("Particles") then requeueTouched("fx") end
		if not activePost then requeueTouched("post") end
		if not activeTrack then
			requeueTouched("track")
		elseif not PS.freezePrev then
			for _, plr in ipairs(Players:GetPlayers()) do
				local hum = plr ~= Player and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
				local anim = hum and hum:FindFirstChildOfClass("Animator")
				if anim then
					for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do table.insert(PS.queue, {inst = tr, kind = "track"}) end
				end
			end
		end
		PS.freezePrev = activeTrack
		if activePost then
			if Lighting.GlobalShadows then
				setSlot("GlobalShadows", true)
				Lighting.GlobalShadows = false
				PS.shadowOff = true
			end
		elseif PS.shadowOff and Slots.GlobalShadows ~= nil then
			pcall(function() Lighting.GlobalShadows = Slots.GlobalShadows end)
			PS.shadowOff = false
		end
		local wantQ = psActive("Quality")
		if wantQ and not S.PS.QApplied then
			local okq = pcall(function()
				setSlot("Quality", settings().Rendering.QualityLevel)
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
			if okq then S.PS.QApplied = true end
		elseif not wantQ and S.PS.QApplied then
			pcall(function() settings().Rendering.QualityLevel = Slots.Quality end)
			S.PS.QApplied = false
		end
		local wantPause = S.PS.Pause3D == true
		if wantPause and not S.PS.PauseApplied then
			if typeof(RunService.Set3dRenderingEnabled) == "function" then
				local okp = pcall(function()
					setSlot("Pause3D", true)
					RunService:Set3dRenderingEnabled(false)
				end)
				if okp then
					S.PS.PauseApplied = true
				else
					S.PS.Pause3D = false
					notifyOnce("nopause", "Framework", "3D pause refused by the executor")
				end
			else
				S.PS.Pause3D = false
				notifyOnce("nopause", "Framework", "Executor lacks 3D pause")
			end
			pcall(function()
				if UI.toggles.Pause3D and S.PS.Pause3D == false then UI.toggles.Pause3D:Set(false) end
			end)
		elseif not wantPause and S.PS.PauseApplied then
			pcall(function() RunService:Set3dRenderingEnabled(true) end)
			S.PS.PauseApplied = false
		end
		local wantCap = S.PS.Cap
		if wantCap ~= S.PS.CapApplied then
			if wantCap == "Default" then
				if typeof(setfpscap) == "function" and Slots.FPS ~= nil then pcall(function() setfpscap(Slots.FPS) end) end
				S.PS.CapApplied = wantCap
			elseif typeof(setfpscap) == "function" and typeof(getfpscap) == "function" then
				local okf = pcall(function()
					setSlot("FPS", getfpscap())
					setfpscap(tonumber(wantCap))
				end)
				if not okf then notifyOnce("nofps", "Framework", "FPS cap failed") end
				S.PS.CapApplied = wantCap
			else
				notifyOnce("nofps", "Framework", "Executor lacks FPS cap")
				S.PS.CapApplied = wantCap
			end
		end
		local n = 0
		while #PS.queue > 0 and n < C.PowerStepCap do
			local item = table.remove(PS.queue)
			pcall(processItem, item)
			n = n + 1
		end
		if UI.paras.ps then
			pcall(function() UI.paras.ps:SetContent(psStatus()) end)
		end
	end
	psCount = function()
		local count = 0
		for _ in pairs(PS.touched.fx) do count = count + 1 end
		for _ in pairs(PS.touched.post) do count = count + 1 end
		for _ in pairs(PS.touched.track) do count = count + 1 end
		return count
	end
	psStatus = function()
		local names = {}
		if psActive("Particles") then table.insert(names, "Particles") end
		if psActive("PostFX") then table.insert(names, "PostEffects") end
		if psActive("Quality") then table.insert(names, "Quality") end
		if psActive("Freeze") then table.insert(names, "FreezePlayers") end
		if S.PS.PauseApplied then table.insert(names, "Pause3D") end
		local list = "None"
		if #names > 0 then list = table.concat(names, ", ") end
		return list .. " | Instances disabled: " .. psCount() .. " | FPS cap: " .. tostring(S.PS.CapApplied)
	end
	local function isEffect(d)
		return d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")
	end
	local function sweepEffects(container)
		if container then
			for _, d in ipairs(container:GetDescendants()) do
				if d:IsA("PostEffect") then enqueue(d, "post") end
			end
		end
	end
	local function sweepParticles()
		local char = Player.Character
		for _, d in ipairs(Workspace:GetDescendants()) do
			if isEffect(d) and not (char and d:IsDescendantOf(char)) then enqueue(d, "fx") end
		end
	end
	local function watchCharacter(plr, char)
		if plr ~= Player and char then
			task.spawn(function()
				local hum = char:WaitForChild("Humanoid", 10)
				local anim = hum and hum:WaitForChild("Animator", 10)
				if anim then
					track(anim.AnimationPlayed:Connect(function(tr) table.insert(PS.queue, {inst = tr, kind = "track"}) end))
					for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do table.insert(PS.queue, {inst = tr, kind = "track"}) end
				end
			end)
		end
	end
	local function setupPowerSaver()
		task.spawn(sweepParticles)
		track(Workspace.DescendantAdded:Connect(function(d)
			local char = Player.Character
			if isEffect(d) and not (char and d:IsDescendantOf(char)) then enqueue(d, "fx") end
		end))
		sweepEffects(Lighting)
		track(Lighting.DescendantAdded:Connect(function(d)
			if d:IsA("PostEffect") then enqueue(d, "post") end
		end))
		local cam = Workspace.CurrentCamera
		sweepEffects(cam)
		track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			sweepEffects(Workspace.CurrentCamera)
		end))
		if cam then
			track(cam.DescendantAdded:Connect(function(d)
				if d:IsA("PostEffect") then enqueue(d, "post") end
			end))
		end
		track(Players.PlayerAdded:Connect(function(plr)
			track(plr.CharacterAdded:Connect(function(char) watchCharacter(plr, char) end))
			watchCharacter(plr, plr.Character)
		end))
		for _, plr in ipairs(Players:GetPlayers()) do
			track(plr.CharacterAdded:Connect(function(char) watchCharacter(plr, char) end))
			watchCharacter(plr, plr.Character)
		end
		onCleanup(function()
			if S.PS.PauseApplied then pcall(function() RunService:Set3dRenderingEnabled(true) end) end
		end)
		setLoop("PowerSaver", function() return true end, function() return #PS.queue > 0 and 0.1 or 0.75 end, psTick)
	end
	local function restoreOriginals()
		for inst, t in pairs(Orig) do
			if inst and (inst.Parent ~= nil or t.Speed ~= nil) then
				for prop, val in pairs(t) do
					pcall(function()
						if prop == "Speed" then inst:AdjustSpeed(val) else inst[prop] = val end
					end)
					t[prop] = nil
				end
			end
		end
		if PS.shadowOff and Slots.GlobalShadows ~= nil then
			pcall(function() Lighting.GlobalShadows = Slots.GlobalShadows end)
			PS.shadowOff = false
		end
		if S.PS.QApplied then
			pcall(function() settings().Rendering.QualityLevel = Slots.Quality end)
			S.PS.QApplied = false
		end
		if S.PS.PauseApplied then
			pcall(function() RunService:Set3dRenderingEnabled(true) end)
			S.PS.PauseApplied = false
		end
		if S.PS.CapApplied ~= "Default" then
			pcall(function()
				if typeof(setfpscap) == "function" and Slots.FPS ~= nil then setfpscap(Slots.FPS) end
			end)
			S.PS.CapApplied = "Default"
		end
		PS.queue = {}
		PS.touched.fx, PS.touched.post, PS.touched.track = weak(), weak(), weak()
	end
	local statConns = {}
	local function clearStatConns()
		for _, c in ipairs(statConns) do pcall(function() c:Disconnect() end) end
		statConns = {}
	end
	local function markDirty() S.dirty = true end
	local function attachStats(folder)
		clearStatConns()
		if folder then
			local list = {}
			table.insert(list, folder.ChildAdded:Connect(function() attachStats(folder) end))
			table.insert(list, folder.ChildRemoved:Connect(function() attachStats(folder) end))
			for _, st in ipairs(folder:GetChildren()) do table.insert(list, st.Changed:Connect(markDirty)) end
			statConns = list
			S.dirty = true
		end
	end
	local function rebuildStats()
		local lines = {}
		local folder = Player:FindFirstChild("leaderstats")
		if folder then
			for _, st in ipairs(folder:GetChildren()) do table.insert(lines, st.Name .. ": " .. fmt(st.Value)) end
		end
		table.sort(lines)
		if UI.paras.stats then UI.paras.stats:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data") end
		local attr = {}
		for name, v in pairs(Player:GetAttributes()) do
			local t = typeof(v)
			local text = t
			if t == "number" then text = fmt(v) elseif t == "string" or t == "boolean" then text = tostring(v) end
			table.insert(attr, name .. ": " .. text)
		end
		table.sort(attr)
		if UI.paras.attrs then UI.paras.attrs:SetContent(#attr > 0 and table.concat(attr, "\n") or "No data") end
	end
	local function setupStats()
		task.spawn(function() attachStats(Player:WaitForChild("leaderstats", 10)) end)
		track(Player.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then attachStats(child) end
		end))
		track(Player.ChildRemoved:Connect(function(child)
			if child.Name == "leaderstats" then
				clearStatConns()
				S.dirty = true
			end
		end))
		track(Player.AttributeChanged:Connect(markDirty))
		onCleanup(clearStatConns)
	end
	local function nextGoal()
		local data = getData()
		local out = "Waiting for player data"
		if data then
			local lines = {}
			local reb = data.Rebirth or 0
			local kg = data.HeadKg or 0
			local entry = GD.Rebirth[reb + 1]
			if entry then
				table.insert(lines, "Rebirth " .. (reb + 1) .. ": " .. fmt(kg) .. " / " .. fmt(entry[1]) .. " kg, " .. fmt(math.max(entry[1] - kg, 0)) .. " kg left")
			else
				table.insert(lines, "Rebirth: MAX at " .. reb)
			end
			if Player:GetAttribute(GD.UnlockAttr) ~= true then table.insert(lines, "Unlock treadmill: " .. fmt(GD.UnlockPrice) .. "$ (have " .. fmt(cash()) .. "$)") end
			local id, cost = nextTool(data)
			if id then table.insert(lines, "Next treadmill " .. id .. ": " .. fmt(cost) .. "$") end
			local upg = S.sel.Upg or "TrainGain"
			local lvl = (data.Upgrades and data.Upgrades[upg]) or 0
			local p = upPrice(upg, lvl + 1)
			if p then table.insert(lines, upg .. " level " .. lvl .. ", next level costs " .. fmt(p) .. "$") end
			table.insert(lines, "Cash: " .. fmt(cash()) .. "$ | Speed: " .. fmt(data.Speed or 0) .. " | Cash per second: " .. fmt(Player:GetAttribute("CashPerSec") or 0))
			out = table.concat(lines, "\n")
		end
		return out
	end
	local function statusText()
		local parts = {}
		if S.cur ~= "" then table.insert(parts, "Now: " .. S.cur) end
		if S.status ~= "" then table.insert(parts, "Status: " .. S.status) end
		if Player:GetAttribute("IsTraining") == true then table.insert(parts, "Training on the treadmill") end
		local held = #objectTools(Player.Character)
		if held > 0 then table.insert(parts, "Objects held: " .. held) end
		if Player:GetAttribute("Chased") == true then table.insert(parts, "A boss is chasing") end
		if Player:GetAttribute("InRagdoll") == true then table.insert(parts, "Ragdolled") end
		if Player:GetAttribute("PlayingCutscene") == true then table.insert(parts, "Intro cutscene playing") end
		if Last.note ~= "" then table.insert(parts, "Game: " .. Last.note) end
		if #parts == 0 then table.insert(parts, "Idle") end
		return table.concat(parts, "\n")
	end
	local function progressText()
		local data = getData()
		local out = "Waiting for player data"
		if data then
			local lines = {}
			local dr = data.DailyReward
			if type(dr) == "table" and type(dr.LastClaimedDate) == "number" then
				local left = GD.DailyWait - (os.time() - dr.LastClaimedDate)
				if left > 0 then
					table.insert(lines, "Daily reward in " .. math.floor(left / 60) .. " min")
				else
					table.insert(lines, "Daily reward ready")
				end
			end
			local session = nil
			if GiftCtrl then
				local okS, s = pcall(function() return GiftCtrl:GetSessionTime() end)
				if okS and type(s) == "number" then session = s end
			end
			if session then
				for i, tm in ipairs(GD.Gifts) do
					if S.giftDone[i] ~= true then
						table.insert(lines, "Playtime gift " .. i .. " at " .. tm .. "s (session " .. math.floor(session) .. "s)")
						break
					end
				end
			end
			if type(data.OfflineCash) == "number" and data.OfflineCash > 0 then table.insert(lines, "Offline cash waiting: " .. fmt(data.OfflineCash) .. "$") end
			if type(data.LastFreeShopClaim) == "number" and data.LastFreeShopClaim < GD.FreeShopIndex then table.insert(lines, "Free shop item ready") end
			local level = mod("SeasonPassLevel")
			if type(level) == "number" then
				local free = type(data.SeasonPass) == "table" and type(data.SeasonPass.Free) == "table" and data.SeasonPass.Free or {}
				local n = 0
				for lvl = 1, math.min(GD.PassLevels, level) do
					if free[tostring(lvl)] ~= true then n = n + 1 end
				end
				table.insert(lines, "Season pass level " .. level .. ", free levels unclaimed: " .. n)
			end
			if #lines == 0 then table.insert(lines, "Nothing pending") end
			out = table.concat(lines, "\n")
		end
		return out
	end
	local function animStatus()
		local a = GD.Animations.Cutscene
		local state = "not seen yet"
		if Player:GetAttribute(a.seen) == true then state = "already seen" end
		if Player:GetAttribute(a.playing) == true then state = "playing" end
		return "Intro cutscene: " .. state .. "\nSkip: not offered by the game\n" .. psStatus()
	end
	local function statsTick()
		if not ReplicaCtrl and os.clock() - (S.modTry or 0) > 5 then
			S.modTry = os.clock()
			pcall(loadModules)
		end
		if S.dirty then
			pcall(rebuildStats)
			S.dirty = false
		end
		if UI.paras.goal then pcall(function() UI.paras.goal:SetContent(nextGoal()) end) end
		if UI.paras.status then pcall(function() UI.paras.status:SetContent(statusText()) end) end
		if UI.paras.progress then pcall(function() UI.paras.progress:SetContent(progressText()) end) end
		if UI.paras.anim then pcall(function() UI.paras.anim:SetContent(animStatus()) end) end
	end
	local function newTab(name)
		local tab = host:CreateTab({Name = name})
		table.insert(Handle.Tabs, tab)
		if not Handle.Tab then Handle.Tab = tab end
		return tab
	end
	local function buildStatsTab()
		local tab = newTab("Statistics")
		local _, _, _, p1 = tab:CreateParagraph({Title = "Leaderstats", Content = "Loading"})
		local _, _, _, p2 = tab:CreateParagraph({Title = "Player Attributes", Content = "Loading"})
		UI.paras.stats, UI.paras.attrs = p1, p2
	end
	local function autoToggle(tab, key, name, defOn)
		local t = tab:CreateToggle({Name = name, Flag = "FYH_" .. key, CurrentValue = defOn == true, Callback = function(state)
			state = state == true
			S.flags[key] = state
			if not state then
				removeJobs(function(j) return j.owner == key end)
			else
				S.blocked[key] = nil
				Att[key] = 0
			end
			S.dirty = true
		end})
		table.insert(UI.automation, t)
		UI.toggles[key] = t
		return t
	end
	local function addDrop(tab, key, name, options, default, setter)
		local drop = tab:CreateDropdown({Name = name, Options = options, CurrentOption = default, Flag = "FYH_" .. key, Callback = function(value)
			setter(value)
			S.dirty = true
		end})
		table.insert(UI.drops, {drop = drop, options = options, default = default, setter = setter})
		return drop
	end
	local function syncDrops()
		for _, d in ipairs(UI.drops) do
			local ok, v = pcall(function() return d.drop.State() end)
			if ok and type(v) == "string" and table.find(d.options, v) then
				d.setter(v)
			else
				pcall(function() d.drop:Set(d.default) end)
			end
		end
	end
	local function deletePetsJob(list)
		local job = pushJob("DeletePets", "delete", 40, function(job)
			local ok, reason = true, "ok"
			for _, guid in ipairs(list) do
				if ok then
					if job.active ~= true then
						ok, reason = false, "cancelled"
					else
						local data = getData()
						if data and data.Pets and data.Pets[guid] then
							local okF, res = fireWhenReady("DeletePets", job, {guid})
							if not okF then
								ok, reason = false, tostring(res)
							elseif not waitState(job, 3, function()
								local d = getData()
								return d == nil or d.Pets == nil or d.Pets[guid] == nil
							end) then
								ok, reason = false, "delete unconfirmed for " .. guid
							end
						end
					end
				end
			end
			return ok, reason
		end, false)
		return job
	end
	local function deletePetsAction()
		local minName = S.sel.MinRarity or GD.RarityOrder[1]
		local minIdx = table.find(GD.RarityOrder, minName) or 1
		local data = getData()
		if not data or not PetsConfig then
			notify("Framework", "Player data or PetsConfig unavailable")
		else
			local list = {}
			for guid, pet in pairs(data.Pets or {}) do
				local info = type(pet) == "table" and PetsConfig.PETS[pet.id] or nil
				local order = info and table.find(GD.RarityOrder, info.rarity) or nil
				if order and order < minIdx and not table.find(data.EquippedPets or {}, guid) then table.insert(list, guid) end
			end
			if #list == 0 then
				notify("Framework", "No unequipped pets below " .. minName)
			else
				pcall(function()
					Gui:ConfirmationAction({Title = "Delete Pets", Message = "Delete " .. #list .. " unequipped pets below " .. minName .. "? This cannot be undone.", ConfirmText = "Delete", CancelText = "Cancel", OnConfirm = function() deletePetsJob(list) end})
				end)
			end
		end
	end
	local function buildProgressTab()
		local tab = newTab("Progress")
		tab:CreateSection("Master")
		autoToggle(tab, "Master", "Auto Progress", false)
		tab:CreateSection("Feeding")
		autoToggle(tab, "Feed", "Auto Feed Head", false)
		local zones = {"Nearest"}
		for _, z in ipairs(GD.Areas) do table.insert(zones, z) end
		addDrop(tab, "Zone", "Zone", zones, "Nearest", function(v)
			S.sel.Zone = v
			S.zoneBlock = {}
		end)
		addDrop(tab, "Obj", "Object Choice", {"Highest Kg", "Nearest"}, "Highest Kg", function(v) S.sel.Obj = v end)
		local _, _, _, goal = tab:CreateParagraph({Title = "Next Goal", Content = "Loading"})
		UI.paras.goal = goal
		tab:CreateSection("Training")
		autoToggle(tab, "Train", "Auto Train", false)
		autoToggle(tab, "Unlock", "Auto Unlock Treadmill", false)
		autoToggle(tab, "BuyTool", "Auto Buy Train Tool", false)
		local toolOptions = {"Best Affordable"}
		for _, t in ipairs(GD.Tools) do table.insert(toolOptions, t[1]) end
		addDrop(tab, "Tool", "Train Tool", toolOptions, "Best Affordable", function(v) S.sel.Tool = v end)
		tab:CreateSection("Upgrades and Pets")
		autoToggle(tab, "Upgrade", "Auto Upgrade", false)
		local upgIds = {}
		for id in pairs(GD.Upgrades) do table.insert(upgIds, id) end
		table.sort(upgIds)
		addDrop(tab, "Upg", "Upgrade", upgIds, "TrainGain", function(v) S.sel.Upg = v end)
		addDrop(tab, "UpgAmt", "Amount", GD.UpgradeAmounts, "Buy 1", function(v) S.sel.UpgAmt = v end)
		autoToggle(tab, "Pets", "Auto Equip Best Pets", false)
		addDrop(tab, "MinRarity", "Minimum Rarity", GD.RarityOrder, GD.RarityOrder[1], function(v) S.sel.MinRarity = v end)
		tab:CreateButton({Name = "Delete Pets Below Minimum", Interact = "Delete", Callback = function()
			if debounce("delpets", 2) then deletePetsAction() end
		end})
		tab:CreateSection("Status")
		local _, _, _, st = tab:CreateParagraph({Title = "Status", Content = "Loading"})
		UI.paras.status = st
	end
	local function rewardButton(tab, name, key)
		tab:CreateButton({Name = name, Interact = "Claim", Callback = function()
			if debounce(key, 2) then
				if not Remotes[key] then
					notifyOnce("miss_" .. key, "Framework", key .. " remote missing")
				else
					pushJob(key, "claim", 40, function(job)
						local ok, reason = true, "ok"
						local okF, res = fireWhenReady(key, job)
						if okF and res ~= false then
							setStatus("Claimed " .. name)
						else
							ok, reason = false, "server refused " .. tostring(res)
						end
						return ok, reason
					end, false)
				end
			end
		end})
	end
	local function buildSkipTab()
		local tab = newTab("Progress Skip")
		tab:CreateSection("Free Rewards")
		autoToggle(tab, "Rewards", "Auto Claim Free Rewards", true)
		autoToggle(tab, "Pass", "Auto Claim Season Pass", true)
		autoToggle(tab, "Bonus", "Auto Claim Training Bonus", true)
		tab:CreateSection("Manual Claims")
		rewardButton(tab, "Claim Group Reward", "GroupReward")
		rewardButton(tab, "Claim Limited Reward", "LimitedReward")
		tab:CreateSection("Status")
		local _, _, _, p = tab:CreateParagraph({Title = "Progress Status", Content = "Loading"})
		UI.paras.progress = p
	end
	local function buildAnimTab()
		local tab = newTab("Animations")
		local skip
		skip = tab:CreateToggle({Name = "Skip Intro Cutscene", Flag = "FYH_SkipCutscene", CurrentValue = false, Description = "Game offers no skip", Callback = function(state)
			S.AnimSkip.Cutscene = state == true
			if S.AnimSkip.Cutscene then
				notify("Framework", "Not available: the game does not offer this skip", 6)
				task.defer(function() pcall(function() skip:Set(false) end) end)
			end
		end})
		UI.toggles.SkipCutscene = skip
		local _, _, _, anim = tab:CreateParagraph({Title = "Animation Status", Content = "Loading"})
		UI.paras.anim = anim
		tab:CreateSection("Power Saver")
		local specs = {{"PSMaster", "Battery Saver (All)", "Master"}, {"PSParticles", "Disable Particles And Trails", "Particles"}, {"PSPostFX", "Disable Post Effects And Shadows", "PostFX"}, {"PSQuality", "Lowest Graphics Quality", "Quality"}, {"PSFreeze", "Freeze Other Players Animations", "Freeze"}}
		for _, sp in ipairs(specs) do
			local key = sp[3]
			local t = tab:CreateToggle({Name = sp[2], Flag = "FYH_" .. sp[1], CurrentValue = false, Callback = function(state)
				S.PS[key] = state == true
				S.dirty = true
			end})
			table.insert(UI.psToggles, t)
			UI.toggles[key] = t
		end
		local pause = tab:CreateToggle({Name = "Pause 3D Rendering", Flag = "FYH_PSPause3D", CurrentValue = false, Description = "Blank screen, saves most power", Callback = function(state)
			S.PS.Pause3D = state == true
		end})
		table.insert(UI.psToggles, pause)
		UI.toggles.Pause3D = pause
		local fps = addDrop(tab, "FPS", "FPS Cap", {"Default", "60", "30", "20", "15"}, "Default", function(v) S.PS.Cap = v end)
		UI.fpsDrop = fps
		local _, _, _, ps = tab:CreateParagraph({Title = "Power Saver Status", Content = "Loading"})
		UI.paras.ps = ps
		tab:CreateButton({Name = "Restore Animations", Interact = "Restore", Callback = function()
			if debounce("restore", 2) then
				for _, t in ipairs(UI.psToggles) do pcall(function() t:Set(false) end) end
				pcall(function() skip:Set(false) end)
				pcall(function() fps:Set("Default") end)
				S.PS.Cap = "Default"
				pcall(restoreOriginals)
				notify("Framework", "Original values restored", 3)
			end
		end})
	end
	local function goToJob(label, finder)
		if debounce("go" .. label, 2) then
			pushJob("GoTo", label, 40, function(job)
				local ok, reason = true, "ok"
				local pos = finder()
				if not pos then
					ok, reason = false, "target not found"
				elseif not moveTo(pos, job) then
					ok, reason = false, "move failed"
				end
				return ok, reason
			end, true)
		end
	end
	local function warpJob(key, arg)
		if debounce("warp" .. key, 2) then
			if not Remotes[key] then
				notifyOnce("miss_" .. key, "Framework", key .. " remote missing")
			else
				pushJob(key, key .. tostring(arg), 40, function(job)
					local ok, reason = true, "ok"
					local char, hum, root = getCharacter()
					local before = root and root.Position or nil
					local okF, res = fireWhenReady(key, job, arg)
					if not okF then
						ok, reason = false, tostring(res)
					elseif res == false then
						ok, reason = false, "server refused"
					elseif not waitState(job, 3, function()
						local c, h, r = getCharacter()
						return c ~= nil and (Player:GetAttribute("InSpawn") == true or (before ~= nil and (r.Position - before).Magnitude > 30))
					end) then
						ok, reason = false, "no movement seen"
					end
					return ok, reason
				end, true)
			end
		end
	end
	local function zoneTarget()
		local out = nil
		local zone = S.sel.Zone
		local folder = Workspace:FindFirstChild("ZoneObjects")
		local zf = folder and folder:FindFirstChild(zone or "")
		if zf then
			for _, m in ipairs(zf:GetChildren()) do
				if not out and m:IsA("Model") and m:GetAttribute("Hidden") ~= true then
					local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
					if part then out = part.Position end
				end
			end
		end
		return out
	end
	local function buildTeleportTab()
		local tab = newTab("Teleport")
		tab:CreateSection("Movement")
		addDrop(tab, "Move", "Movement Method", {"Click ToMove", "Teleport", "Tween"}, "Teleport", function(v) S.opt.Move = v end)
		local cd = tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(state)
			S.clickDest = state == true
			if not S.clickDest then cancelManual() end
		end})
		UI.toggles.ClickDest = cd
		tab:CreateToggle({Name = "Show Destination Marker", Flag = "FYH_Marker", CurrentValue = true, Callback = function(state)
			S.opt.Marker = state == true
			if not S.opt.Marker then hideMarkerSafe() end
		end})
		tab:CreateToggle({Name = "Use Pathfinding", Flag = "FYH_Pathfind", CurrentValue = false, Callback = function(state) S.opt.Pathfind = state == true end})
		tab:CreateSlider({Name = "Tween Speed Multiplier", Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Flag = "FYH_TweenMult", Callback = function(v) S.opt.TweenMult = v end})
		tab:CreateSlider({Name = "Arrival Distance", Range = {2, 20}, Increment = 0.5, CurrentValue = 6, Suffix = " studs", Flag = "FYH_Arrive", Callback = function(v) S.opt.Arrive = v end})
		tab:CreateSlider({Name = "Move Timeout", Range = {5, 120}, Increment = 1, CurrentValue = 20, Suffix = " s", Flag = "FYH_Timeout", Callback = function(v) S.opt.Timeout = v end})
		tab:CreateSection("Game Targets")
		tab:CreateButton({Name = "Move To Selected Zone", Interact = "Move", Callback = function()
			if not S.sel.Zone or S.sel.Zone == "Nearest" then
				notify("Framework", "Select a zone on the Progress tab first")
			else
				goToJob(S.sel.Zone, zoneTarget)
			end
		end})
		tab:CreateButton({Name = "Go To Head", Interact = "Move", Callback = function()
			goToJob("head", function()
				local head, part = findHead()
				local out = nil
				if part then out = part.Position + Vector3.new((head:GetAttribute("Radius") or 3) + 6, 0, 0) end
				return out
			end)
		end})
		tab:CreateButton({Name = "Go To Treadmill", Interact = "Move", Callback = function()
			goToJob("treadmill", function()
				local z = nil
				if Player:GetAttribute(GD.UnlockAttr) == true then z = findTrainZone() end
				local out = z and z.Position or nil
				return out
			end)
		end})
		tab:CreateSection("Warps")
		tab:CreateButton({Name = "Warp To Run Start", Interact = "Warp", Callback = function() warpJob("Warp", "RunStart") end})
		tab:CreateButton({Name = "Warp To Shops", Interact = "Warp", Callback = function() warpJob("Warp", "Shop") end})
		tab:CreateButton({Name = "Teleport To Plot", Interact = "Warp", Callback = function() warpJob("ToPlot", nil) end})
		tab:CreateButton({Name = "Cancel Movement", Interact = "Cancel", Callback = cancelManual})
	end
	local function stopAll()
		for _, t in ipairs(UI.automation) do pcall(function() t:Set(false) end) end
		for k in pairs(S.flags) do S.flags[k] = false end
		S.blocked = {}
		Att = {}
		cancelAllJobs()
		setStatus("All automation stopped")
	end
	local function buildUtilsTab()
		local tab = newTab("Utils")
		tab:CreateSection("Controls")
		tab:CreateButton({Name = "Stop All Automation", Interact = "Stop", Callback = stopAll})
		tab:CreateButton({Name = "Unload Framework", Interact = "Unload", Callback = function()
			if debounce("unload", 2) then Handle.Unload() end
		end})
	end
	local function setup()
		host = (type(Window) == "table" and type(Window.CreateTab) == "function") and Window or Gui
		notifier = (type(Gui) == "table" and type(Gui.Notify) == "function") and Gui or host
		pcall(function()
			local env = (typeof(getgenv) == "function") and getgenv() or _G
			if type(env) ~= "table" then error("no environment") end
			local prev = rawget(env, "__FYH_Framework_Unload_115613318691380")
			if type(prev) == "function" then pcall(prev) end
			rawset(env, "__FYH_Framework_Unload_115613318691380", Handle.Unload)
			onCleanup(function()
				if rawget(env, "__FYH_Framework_Unload_115613318691380") == Handle.Unload then rawset(env, "__FYH_Framework_Unload_115613318691380", nil) end
			end)
		end)
		loadModules()
		resolveRemotes()
		connectSignals()
		local builders = {"Statistics", buildStatsTab, "Progress", buildProgressTab, "Progress Skip", buildSkipTab, "Animations", buildAnimTab, "Teleport", buildTeleportTab, "Utils", buildUtilsTab}
		for i = 1, #builders, 2 do
			local ok, err = pcall(builders[i + 1])
			if not ok then notify("Framework", "Tab " .. builders[i] .. " failed: " .. tostring(err), 6) end
		end
		syncDrops()
		setupStats()
		setupClick()
		setupPowerSaver()
		remoteLoops()
		setLoop("Seq", function() return true end, 0.1, seqTick)
		setLoop("Orch", function() return true end, 0.1, orchLoop)
		setLoop("StatisticsRefresh", function() return true end, 0.75, statsTick)
		track(Player.CharacterAdded:Connect(function()
			S.origin = nil
			Char.want.anchor = nil
			Char.anchored = false
			cancelMove()
			local c = Seq.cur
			if c then
				c.cancel = true
				c.active = false
			end
			removeJobs(function(j) return j.owner == "Feed" end)
		end))
		for _, key in ipairs({"Rewards", "Pass", "Bonus"}) do
			local t = UI.toggles[key]
			if t then pcall(function() t:Set(true) end) end
		end
	end
	local function teardown()
		pcall(restoreOriginals)
		for i = #cleanup, 1, -1 do pcall(function() cleanup[i]() end) end
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		cancelAllJobs()
		Char.want.anchor = nil
		pcall(applyChar)
	end
	Handle.Unload = function()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			for k in pairs(gens) do gens[k] = gens[k] + 1 end
			pcall(teardown)
		end
	end
	local ok, err = pcall(setup)
	if not ok then
		pcall(function() notifier:Notify({Title = "Framework", Content = "Setup failed: " .. tostring(err), Duration = 8}) end)
	end
	return Handle
end
return Framework