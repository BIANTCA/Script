local Framework = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, BlacklistTime = 30, PowerStepCap = 150}
local GUARD = "EH_FrameworkCleanup"

local GameData = {
	Folder = "1Xo",
	MaxDistance = 7,
	Screwdriver = "Cordless Screwdriver",
	Departments = {"Patrol Police", "Traffic Police", "Undercover Police", "SEK", "Rescue Service", "Emergency Doctor", "Fire Department", "Fire Commander", "Truck Driver", "Car Mechanic", "City Bus Driver", "Rural Bus Driver"},
	Vehicles = {"VW Golf Citizen", "VW Golf Patrol Police", "Mercedes Atego HLF Fire Department", "Mercedes Sprinter Tow Truck Car Mechanic", "Mercedes Atego Tractor Unit Truck Driver", "Mercedes Citaro Bus Driver"},
	Places = {"Ares Fuel Station", "Dealership", "HARS", "Hospital", "Tool Shop", "Tuning Garage"},
	Inferred = {},
}

GameData.Tasks = {
	{key = "Money", label = "Auto Collect Bank Money", tag = "Money Collect Interactable", code = "n5m", time = 2.5, team = "Citizen", check = function(i) return i:GetAttribute("Enabled") == true end},
	{key = "Loot", label = "Auto Collect Robbery Loot", tag = "Item Collect Interactable", code = "ZA6", time = 2.5, team = "Citizen", check = function(i) return i:GetAttribute("Enabled") == true and i:GetAttribute("Collectable") == true end},
	{key = "Drop", label = "Auto Collect Own Drops", tag = "Money Drop Interactable", code = "M4d", time = 2.5, team = "Citizen", check = function(i) return i.Name == LocalPlayer.Name end},
	{key = "Traffic", label = "Auto Repair Traffic Lights", tag = "Traffic Light Repair Interactable", code = "BoE", time = 4, tool = GameData.Screwdriver, check = function(i)
		local m = i.Parent and i.Parent.Parent
		local only = m and m:GetAttribute("restrictedTo")
		return m ~= nil and m:GetAttribute("broken") == true and (only == nil or only == LocalPlayer.UserId)
	end},
	{key = "Rail", label = "Auto Repair Rail Crossings", tag = "Railroad Crossing Repair Interactable", code = "E1p", time = 6, tool = GameData.Screwdriver, check = function(i)
		local m = i.Parent and i.Parent.Parent
		return m ~= nil and m:GetAttribute("State") == "broken"
	end},
	{key = "Road", label = "Auto Clear Road Obstructions", tag = "Road Obstruction Pickup Interactable", code = "6Nq", time = 1, team = "FireDepartment", check = function(i) return i:GetAttribute("Enabled") == true end},
}

local function schema(id, params, minInterval)
	return {path = id, kind = "RemoteEvent", params = params, minInterval = minInterval, status = "verified"}
end

local RemoteSchema = {
	Interact = schema("70bc0d6c-4552-4252-b2f0-3bff7274ee21", {{name = "target", type = "Instance"}, {name = "code", type = "string"}, {name = "phase", type = "string", values = {"start", "stop", "cancel"}}}, 0.1),
	Equip = schema("22fdcbb1-a43a-48fa-8d43-a729a545bae7", {{name = "tool", type = "string"}}, 1),
	StartShift = schema("2754997a-6178-41d6-9c40-4015307f5bda", {{name = "department", type = "string", values = GameData.Departments}}, 2),
	EndShift = schema("cac30af1-3912-41e2-946f-a486f9229b1f", {}, 2),
	SpawnVehicle = schema("aef6d6f9-e0e1-4639-8679-d9bbf603d38d", {{name = "vehicle", type = "string", values = GameData.Vehicles}}, 2),
	SkipTutorial = schema("5e6eedbd-866a-4a87-a57e-762f9be42b81", {}, 2),
}

local function getCharacter()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then
		return char, hum, root
	end
end

local function teamName()
	return LocalPlayer.Team and LocalPlayer.Team.Name or ""
end

local function positionOf(inst)
	if not inst then return nil end
	local d = inst:FindFirstChild("DisplayPosition")
	if d and d:IsA("Attachment") then return d.WorldPosition end
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Attachment") then return inst.WorldPosition end
	if inst:IsA("Model") then return inst:GetPivot().Position end
end

local function setup(Window, Gui, H)
	local S = {cleanups = {}, gen = {}, queue = {}, last = {}, remotes = {}, once = {}, black = setmetatable({}, {__mode = "k"}), blocked = {}, toggles = {}, savers = {}, saverToggles = {}, turn = 0, manual = 0}
	local F = {flags = {}, select = {}, numbers = {Speed = 1, Arrival = 4, Timeout = 20}, saver = {}, fps = "Default", status = "Idle", action = "None"}

	local function onCleanup(fn) table.insert(S.cleanups, fn) end
	local function track(c)
		onCleanup(function() c:Disconnect() end)
		return c
	end

	local env = _G
	pcall(function()
		if typeof(getgenv) == "function" then env = getgenv() end
	end)
	if type(env[GUARD]) == "function" then pcall(env[GUARD]) end

	function H.Unload()
		if H.Unloaded then return end
		H.Unloaded = true
		for k, v in pairs(S.gen) do S.gen[k] = v + 1 end
		if S.running then S.running.cancelled = true end
		table.clear(S.queue)
		for i = #S.cleanups, 1, -1 do pcall(S.cleanups[i]) end
		table.clear(S.cleanups)
		if env[GUARD] == H.Unload then env[GUARD] = nil end
	end
	env[GUARD] = H.Unload

	local function notify(title, content)
		if not H.Unloaded then
			pcall(function() Gui:Notify({Title = title, Content = content, Duration = 4}) end)
		end
	end
	local function notifyOnce(key, content)
		if not S.once[key] then
			S.once[key] = true
			notify("Emergency Hamburg", content)
		end
	end

	local function setLoop(name, isActive, intervalFn, fn)
		S.gen[name] = (S.gen[name] or 0) + 1
		local g = S.gen[name]
		task.spawn(function()
			while not H.Unloaded and S.gen[name] == g do
				if isActive() then pcall(fn) end
				task.wait(intervalFn())
			end
		end)
	end
	local function always() return true end
	local function every(n) return function() return n end end

	local function pause(t, alive)
		local stop = os.clock() + t
		while os.clock() < stop do
			if not alive() then return false end
			task.wait(math.min(0.1, stop - os.clock()))
		end
		return alive()
	end

	local function fire(remote, ...)
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			local done, ok, res = false, false, nil
			task.spawn(function()
				ok, res = pcall(remote.InvokeServer, remote, table.unpack(args, 1, args.n))
				done = true
			end)
			local stop = os.clock() + C.InvokeTimeout
			while not done and os.clock() < stop do task.wait(0.05) end
			return done and ok, res
		end
		return pcall(remote.FireServer, remote, table.unpack(args, 1, args.n))
	end

	local function gate(name, ...)
		local remote = S.remotes[name]
		if H.Unloaded or not remote or not remote.Parent then
			notifyOnce("missing" .. name, "Remote unavailable: " .. name)
			return false, "missing"
		end
		if os.clock() - (S.last[name] or 0) < RemoteSchema[name].minInterval then
			return false, "rate"
		end
		S.last[name] = os.clock()
		return fire(remote, ...)
	end

	local function fireWhenReady(alive, name, ...)
		local left = RemoteSchema[name].minInterval - (os.clock() - (S.last[name] or 0))
		if left > 0 and not pause(left + 0.02, alive) then return false end
		return alive() and gate(name, ...)
	end

	task.spawn(function()
		local folder = ReplicatedStorage:WaitForChild(GameData.Folder, 10)
		local found, missing = 0, {}
		for name, info in pairs(RemoteSchema) do
			local r = folder and folder:WaitForChild(info.path, 3)
			if r then
				S.remotes[name] = r
				found = found + 1
			else
				table.insert(missing, name)
			end
		end
		local count = #missing
		while #missing > 3 do table.remove(missing) end
		notify("Remotes", "Found " .. found .. ", missing " .. count .. (count > 0 and (": " .. table.concat(missing, ", ")) or ""))
	end)

	local marker
	local function setMarker(pos)
		if not pos or not F.showMarker then
			if marker then marker.Parent = nil end
			return
		end
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "EH_Destination"
			marker.Anchored, marker.CanCollide, marker.CanQuery, marker.CanTouch = true, false, false, false
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(6, 182, 212)
		end
		marker.Position = pos
		marker.Parent = workspace
	end
	onCleanup(function()
		if marker then marker:Destroy() end
	end)

	local function flat(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	local function tweenTo(pos, alive)
		local _, hum, root = getCharacter()
		if not root then return false end
		local goal = CFrame.new(pos) * root.CFrame.Rotation
		while alive() do
			local speed = math.max(hum.WalkSpeed, 1)
			local duration = (root.Position - pos).Magnitude / (speed * F.numbers.Speed)
			local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = goal})
			S.tween = tween
			tween:Play()
			local stop, check = os.clock() + duration, os.clock() + 1
			while os.clock() < stop and alive() do
				task.wait(0.05)
				if os.clock() >= check then
					if math.max(hum.WalkSpeed, 1) ~= speed then break end
					check = os.clock() + 1
				end
			end
			tween:Cancel()
			tween:Destroy()
			S.tween = nil
			if os.clock() >= stop then
				if alive() then root.CFrame = goal end
				return alive()
			end
		end
		return false
	end

	local function walkTo(pos, alive)
		local _, hum, root = getCharacter()
		if not root then return false end
		local points = {pos}
		if F.pathfinding then
			pcall(function()
				local path = PathfindingService:CreatePath()
				path:ComputeAsync(root.Position, pos)
				if path.Status == Enum.PathStatus.Success then
					points = {}
					for _, w in ipairs(path:GetWaypoints()) do table.insert(points, w.Position) end
				end
			end)
		end
		local stop = os.clock() + F.numbers.Timeout
		local finished = false
		local conn = hum.MoveToFinished:Connect(function() finished = true end)
		local reached = true
		for i, point in ipairs(points) do
			local nextIssue = 0
			finished = false
			local tolerance = i == #points and F.numbers.Arrival or 3
			while flat(root.Position, point) > tolerance do
				if not alive() or os.clock() > stop then
					reached = false
					break
				end
				if finished or os.clock() >= nextIssue then
					finished = false
					hum:MoveTo(point)
					nextIssue = os.clock() + 1.5
				end
				task.wait(0.1)
			end
			if not reached then break end
		end
		conn:Disconnect()
		pcall(function() hum:MoveTo(root.Position) end)
		return reached
	end

	local function moveTo(pos, alive)
		local _, hum, root = getCharacter()
		if not root or not alive() then return false end
		if hum.SeatPart then
			notifyOnce("seated", "Leave your seat before moving")
			return false
		end
		local method = F.select.Method
		if method == "Click To Move" then
			if walkTo(pos, alive) then return true end
			if not (alive() and tweenTo(pos, alive)) then return false end
		elseif method == "Tween" then
			if not tweenTo(pos, alive) then return false end
		else
			root.CFrame = CFrame.new(pos) * root.CFrame.Rotation
		end
		return pause(C.PostMoveDelay, alive)
	end

	local function submit(job)
		local run = S.running
		if run and not run.cancelled and run.owner == job.owner and run.target == job.target then return end
		for _, j in ipairs(S.queue) do
			if j.owner == job.owner and j.target == job.target then return end
		end
		job.at = os.clock()
		table.insert(S.queue, job)
	end

	local function removeQueued(predicate)
		for i = #S.queue, 1, -1 do
			if predicate(S.queue[i]) then table.remove(S.queue, i) end
		end
	end

	local function cancelManual()
		removeQueued(function(j) return j.owner == "Manual" end)
		if S.running and S.running.owner == "Manual" then S.running.cancelled = true end
		setMarker(nil)
	end

	local function submitMove(pos)
		cancelManual()
		S.manual = S.manual + 1
		local id = S.manual
		local run = S.running
		if run and run.priority == 1 and not run.requeued then
			run.cancelled = true
			submit({owner = run.owner, target = run.target, priority = 1, run = run.run, requeued = true})
		end
		setMarker(pos)
		submit({owner = "Manual", target = pos, priority = 3, trailing = true, run = function(alive)
			moveTo(pos, alive)
			if id == S.manual then setMarker(nil) end
		end})
	end

	local function step()
		if #S.queue == 0 then return end
		local best = 1
		for i, j in ipairs(S.queue) do
			local b = S.queue[best]
			if j.priority > b.priority or (j.priority == b.priority and j.at < b.at) then best = i end
		end
		local job = table.remove(S.queue, best)
		local char = getCharacter()
		if not char then return end
		local deadline = os.clock() + C.JobTimeout
		S.running = job
		F.action = job.owner
		local function alive()
			return not H.Unloaded and not job.cancelled and os.clock() < deadline and getCharacter() == char
		end
		pcall(job.run, alive)
		S.running = nil
		F.action = "None"
		if not job.trailing then task.wait(C.ActionDelay) end
	end

	local function enabled(key)
		return F.flags.Master == true or F.flags[key] == true
	end

	local function valid(t, inst)
		return inst ~= nil and inst:IsDescendantOf(workspace) and (not t.team or teamName() == t.team) and t.check(inst) == true
	end

	local function interact(t, inst, alive)
		if not valid(t, inst) then return end
		local char = getCharacter()
		if t.tool and not char:FindFirstChild(t.tool) then
			if not fireWhenReady(alive, "Equip", t.tool) then return end
			local stop = os.clock() + 3
			while alive() and os.clock() < stop and not char:FindFirstChild(t.tool) do task.wait(0.1) end
			if not char:FindFirstChild(t.tool) then
				if alive() then
					S.blocked[t.key] = true
					notifyOnce("tool" .. t.key, t.label .. " needs " .. t.tool)
				end
				return
			end
		end
		local function near()
			local _, _, root = getCharacter()
			local p = positionOf(inst)
			return root ~= nil and p ~= nil and (root.Position - p).Magnitude <= GameData.MaxDistance
		end
		if not near() then
			local p = positionOf(inst)
			if not p or not moveTo(p + Vector3.new(0, 3, 0), alive) or not near() then
				if alive() then S.black[inst] = os.clock() + C.BlacklistTime end
				return
			end
		end
		if not valid(t, inst) or not fireWhenReady(alive, "Interact", inst, t.code, "start") then return end
		local held = pause(t.time + 0.15, function()
			return alive() and valid(t, inst) and near()
		end)
		if not held then
			if not H.Unloaded then
				task.wait(0.1)
				gate("Interact", inst, t.code, "cancel")
			end
			return
		end
		fireWhenReady(alive, "Interact", inst, t.code, "stop")
		local stop = os.clock() + 3
		while alive() and os.clock() < stop and valid(t, inst) do task.wait(0.2) end
		if alive() then S.black[inst] = os.clock() + C.BlacklistTime end
	end

	local function nearest(t)
		local _, _, root = getCharacter()
		if not root then return nil end
		local best, dist
		for _, inst in ipairs(CollectionService:GetTagged(t.tag)) do
			if valid(t, inst) and (S.black[inst] or 0) < os.clock() then
				local p = positionOf(inst)
				local d = p and (p - root.Position).Magnitude
				if d and (not dist or d < dist) then best, dist = inst, d end
			end
		end
		return best
	end

	local function orchestrate()
		local any = false
		for _, t in ipairs(GameData.Tasks) do
			if enabled(t.key) then any = true end
		end
		removeQueued(function(j) return j.priority == 1 and not enabled(j.owner) end)
		local run = S.running
		if run and run.priority == 1 and not enabled(run.owner) then run.cancelled = true end
		if run or #S.queue > 0 then return end
		if any then
			local _, hum = getCharacter()
			if not hum or hum.SeatPart then
				F.status = hum and "Leave your seat" or "Waiting for respawn"
				return
			end
			local n = #GameData.Tasks
			for offset = 1, n do
				local i = (S.turn + offset - 1) % n + 1
				local t = GameData.Tasks[i]
				local inst = enabled(t.key) and not S.blocked[t.key] and nearest(t)
				if inst then
					S.turn = i
					submit({owner = t.key, target = inst, priority = 1, run = function(alive)
						local _, _, root = getCharacter()
						S.origin = S.origin or root.CFrame
						interact(t, inst, alive)
					end})
					F.status = t.label
					return
				end
			end
			F.status = "Waiting for targets or team"
		else
			F.status = "Idle"
			if S.origin then
				local p = S.origin.Position
				S.origin = nil
				submit({owner = "Return", target = p, priority = 2, trailing = true, run = function(alive) moveTo(p, alive) end})
			end
		end
	end

	track(LocalPlayer.CharacterAdded:Connect(function()
		S.origin = nil
		table.clear(S.queue)
		setMarker(nil)
	end))
	onCleanup(function()
		if S.tween then S.tween:Cancel() end
		local _, hum, root = getCharacter()
		if root then hum:MoveTo(root.Position) end
	end)

	local function makeTab(name)
		local tab = Window:CreateTab({Name = name})
		table.insert(H.Tabs, tab)
		H.Tab = H.Tab or tab
		return tab
	end

	local function toggle(tab, name, flag, default, callback, description)
		local obj = tab:CreateToggle({Name = name, Flag = flag, CurrentValue = default, Callback = callback, Description = description})
		return obj, obj:State() == true
	end

	local function dropdown(tab, name, options, default, flag, callback, description)
		local obj = tab:CreateDropdown({Name = name, Options = options, CurrentOption = default, Flag = flag, Callback = callback, Description = description})
		if not table.find(options, obj:State()) then obj:Set(default) end
		callback(obj:State() or default)
		return obj
	end

	local function paragraph(tab, title)
		local _, _, _, ctl = tab:CreateParagraph({Title = title, Content = "No data"})
		local last = "No data"
		return function(text)
			if text ~= last then
				last = text
				ctl:Set(nil, text)
			end
		end
	end

	local function blockedToggle(tab, name, flag, reason, description)
		S.toggles[flag] = toggle(tab, name, flag, false, function(v)
			if v then notify(name, reason) end
		end, description)
	end

	local function button(tab, name, interactText, callback, description)
		local busy = false
		tab:CreateButton({Name = name, Interact = interactText, Description = description, Callback = function()
			if busy or H.Unloaded then return end
			busy = true
			pcall(callback)
			task.delay(0.5, function() busy = false end)
		end})
	end

	local function remoteJob(name, value)
		submit({owner = name, target = value or name, priority = 3, run = function(alive)
			if value then
				fireWhenReady(alive, name, value)
			else
				fireWhenReady(alive, name)
			end
		end})
	end

	local statusFarm, statusProgress, statusSaver

	local function buildStats()
		local tab = makeTab("Statistics")
		local setLeader = paragraph(tab, "Leaderstats")
		local setAttr = paragraph(tab, "Player Attributes")
		local dirty, folder, links = true, nil, {}
		local function mark() dirty = true end
		local function unlink()
			for _, c in ipairs(links) do c:Disconnect() end
			table.clear(links)
		end
		onCleanup(unlink)
		local function attach(f)
			if f == folder then return end
			unlink()
			folder = f
			local function watch(v)
				if v:IsA("ValueBase") then table.insert(links, v.Changed:Connect(mark)) end
				mark()
			end
			for _, v in ipairs(f:GetChildren()) do watch(v) end
			table.insert(links, f.ChildAdded:Connect(watch))
			table.insert(links, f.ChildRemoved:Connect(mark))
		end
		task.spawn(function()
			local f = LocalPlayer:WaitForChild("leaderstats", 10)
			if f and not H.Unloaded then attach(f) end
		end)
		track(LocalPlayer.ChildAdded:Connect(function(c)
			if c.Name == "leaderstats" then attach(c) end
		end))
		track(LocalPlayer.AttributeChanged:Connect(mark))
		local function show(v)
			if type(v) == "number" then
				local sign, int, rest = tostring(v):match("^(%-?)(%d+)(.*)$")
				if int then
					return sign .. int:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") .. rest
				end
			end
			local kind = typeof(v)
			if kind == "table" or kind == "Instance" then return kind end
			return tostring(v)
		end
		local function lines(list)
			table.sort(list)
			return #list > 0 and table.concat(list, "\n") or "No data"
		end
		setLoop("StatisticsRefresh", function() return dirty end, every(0.7), function()
			dirty = false
			local a, b = {}, {}
			if folder then
				for _, v in ipairs(folder:GetChildren()) do
					table.insert(a, v.Name .. ": " .. (v:IsA("ValueBase") and show(v.Value) or v.ClassName))
				end
			end
			for k, v in pairs(LocalPlayer:GetAttributes()) do table.insert(b, k .. ": " .. show(v)) end
			setLeader(lines(a))
			setAttr(lines(b))
		end)
	end

	local function buildFarm()
		local tab = makeTab("Auto Farm")
		tab:CreateSection("Automation")
		local function add(key, label, description)
			local obj, on = toggle(tab, label, "EH_" .. key, false, function(v)
				F.flags[key] = v
				S.blocked = {}
				S.once["tool" .. key] = nil
			end, description)
			F.flags[key] = on
			S.toggles[key] = obj
		end
		add("Master", "Auto Progress")
		for _, t in ipairs(GameData.Tasks) do add(t.key, t.label) end
		blockedToggle(tab, "Auto Sell Loot", "EH_Sell", "Unverified: needs more data", "Unverified, notify only")
		blockedToggle(tab, "Auto Truck Delivery", "EH_Delivery", "Unverified: needs more data", "Unverified, notify only")
		statusFarm = paragraph(tab, "Farm Status")
	end

	local function buildShifts()
		local tab = makeTab("Shifts and Vehicles")
		tab:CreateSection("Shift")
		dropdown(tab, "Department", GameData.Departments, "Patrol Police", "EH_Department", function(v) F.select.Department = v end)
		button(tab, "Start Shift", "Start", function() remoteJob("StartShift", F.select.Department) end)
		button(tab, "End Shift", "End", function()
			Gui:ConfirmationAction({Title = "End Shift", Message = "End your current shift?", ConfirmText = "End", CancelText = "Cancel", OnConfirm = function() remoteJob("EndShift") end})
		end)
		tab:CreateSection("Vehicle")
		dropdown(tab, "Vehicle", GameData.Vehicles, "VW Golf Citizen", "EH_Vehicle", function(v) F.select.Vehicle = v end)
		button(tab, "Spawn Vehicle", "Spawn", function() remoteJob("SpawnVehicle", F.select.Vehicle) end)
	end

	local function buildProgress()
		local tab = makeTab("Progress Skip")
		tab:CreateSection("Tutorial")
		blockedToggle(tab, "Auto Tutorial", "EH_AutoTutorial", "Unverified: needs more data", "Unverified, notify only")
		button(tab, "Skip Tutorial", "Skip", function()
			Gui:ConfirmationAction({Title = "Skip Tutorial", Message = "Skip the active tutorial? You can restart it from the game menu. Its completion reward may not be granted.", ConfirmText = "Skip", CancelText = "Cancel", OnConfirm = function() remoteJob("SkipTutorial") end})
		end)
		blockedToggle(tab, "Auto Claim Free Rewards", "EH_Rewards", "Not available: the game does not offer this skip", "Needs Roblox prompt, notify only")
		statusProgress = paragraph(tab, "Progress Status")
	end

	local function buildTeleport()
		local tab = makeTab("Teleport")
		tab:CreateSection("Movement")
		dropdown(tab, "Movement Method", {"Click To Move", "Teleport", "Tween"}, "Teleport", "EH_Method", function(v) F.select.Method = v end, "May trigger anti-cheat")
		local places = dropdown(tab, "Destination", table.clone(GameData.Places), GameData.Places[1], "EH_Place", function(v) F.select.Place = v end)
		task.spawn(function()
			local folder = workspace:WaitForChild("BuildingRegions", 10)
			if not folder or H.Unloaded then return end
			local pending = false
			local function refresh()
				if pending then return end
				pending = true
				task.delay(0.5, function()
					pending = false
					if H.Unloaded then return end
					local seen, list = {}, {}
					for _, c in ipairs(folder:GetChildren()) do
						if not seen[c.Name] then
							seen[c.Name] = true
							table.insert(list, c.Name)
						end
					end
					table.sort(list)
					if #list > 0 then
						places:Refresh(list, true)
						F.select.Place = places:State()
					end
				end)
			end
			track(folder.ChildAdded:Connect(refresh))
			track(folder.ChildRemoved:Connect(refresh))
			refresh()
		end)
		toggle(tab, "Click Destination", nil, false, function(v)
			F.click = v
			if not v then removeQueued(function(j) return j.owner == "Manual" end) end
		end)
		local _, show = toggle(tab, "Show Destination Marker", "EH_Marker", true, function(v)
			F.showMarker = v
			if not v and marker then marker.Parent = nil end
		end)
		F.showMarker = show
		local _, path = toggle(tab, "Use Pathfinding", "EH_Path", false, function(v) F.pathfinding = v end)
		F.pathfinding = path
		local function slider(name, key, range, inc, suffix)
			tab:CreateSlider({Name = name, Range = range, Increment = inc, CurrentValue = F.numbers[key], Suffix = suffix, Flag = "EH_" .. key, Callback = function(v) F.numbers[key] = v end})
		end
		slider("Tween Speed Multiplier", "Speed", {0.25, 4}, 0.05, "x")
		slider("Arrival Distance", "Arrival", {2, 6}, 1, " studs")
		slider("Move Timeout", "Timeout", {5, 50}, 5, "s")
		button(tab, "Move To Selected", "Move", function()
			local folder = workspace:FindFirstChild("BuildingRegions")
			local p = positionOf(folder and folder:FindFirstChild(F.select.Place or ""))
			if p then
				submitMove(p)
			else
				notify("Movement", "Destination is not loaded")
			end
		end)
		button(tab, "Cancel Movement", "Cancel", cancelManual)

		local lastInvalid = 0
		local function click(screen, touch)
			local camera = workspace.CurrentCamera
			local char, hum, root = getCharacter()
			if not F.click or H.Unloaded or not camera or not root then return end
			local ray = touch and camera:ScreenPointToRay(screen.X, screen.Y) or camera:ViewportPointToRay(screen.X, screen.Y)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {char, marker}
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not hit or hit.Position.Y <= workspace.FallenPartsDestroyHeight + 5 then
				if os.clock() - lastInvalid > 3 then
					lastInvalid = os.clock()
					notify("Movement", "No valid destination")
				end
				return
			end
			local rise = hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight + root.Size.Y / 2 or 3
			submitMove(hit.Position + Vector3.new(0, rise, 0))
		end
		track(UIS.InputBegan:Connect(function(input, processed)
			if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				click(UIS:GetMouseLocation(), false)
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(pos, processed)
			if not processed then click(pos, true) end
		end))
	end

	local originals = setmetatable({}, {__mode = "k"})
	local held, scalars, work = {}, {}, {}
	local PARTICLES = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}

	local function isParticle(i)
		for _, c in ipairs(PARTICLES) do
			if i:IsA(c) then return true end
		end
		return false
	end

	local function capture(obj, prop, value)
		local rec = originals[obj]
		if not rec then
			rec = {}
			originals[obj] = rec
			held[obj] = true
		end
		if rec[prop] == nil then rec[prop] = value end
	end

	local function restoreOne(obj)
		local rec = originals[obj]
		if not rec then return end
		for prop, value in pairs(rec) do
			pcall(function()
				if prop == "Speed" then
					obj:AdjustSpeed(value)
				else
					obj[prop] = value
				end
			end)
		end
		originals[obj] = nil
		held[obj] = nil
	end

	local function saverOn(key)
		return F.saver[key] == true or (F.saver.All == true and (key == "Particles" or key == "Effects" or key == "Quality" or key == "Freeze"))
	end

	local function disable(inst, key)
		if not saverOn(key) then return end
		local char = LocalPlayer.Character
		if inst == marker or (char and inst:IsDescendantOf(char)) then return end
		capture(inst, "Enabled", inst.Enabled)
		inst.Enabled = false
	end

	local function setRendering(off)
		if off then
			scalars.render = true
			RunService:Set3dRenderingEnabled(false)
		elseif scalars.render then
			RunService:Set3dRenderingEnabled(true)
			scalars.render = nil
		end
	end

	local function setQuality(on)
		pcall(function()
			local r = settings().Rendering
			if on then
				if scalars.quality == nil then scalars.quality = r.QualityLevel end
				r.QualityLevel = Enum.QualityLevel.Level01
			elseif scalars.quality ~= nil then
				r.QualityLevel = scalars.quality
				scalars.quality = nil
			end
		end)
	end

	local function hasFps()
		return typeof(setfpscap) == "function" and typeof(getfpscap) == "function"
	end

	local function setFps(choice)
		if not hasFps() then return end
		pcall(function()
			if choice ~= "Default" then
				if scalars.fps == nil then scalars.fps = getfpscap() end
				setfpscap(tonumber(choice))
			elseif scalars.fps ~= nil then
				setfpscap(scalars.fps)
				scalars.fps = nil
			end
		end)
	end

	local function restoreAll()
		table.clear(work)
		local list = {}
		for obj in pairs(held) do table.insert(list, obj) end
		for _, obj in ipairs(list) do restoreOne(obj) end
		setRendering(false)
		setQuality(false)
		setFps("Default")
	end

	local function queueSweep(key)
		if key == "Particles" then
			for _, d in ipairs(workspace:GetDescendants()) do
				if isParticle(d) then table.insert(work, {d, key}) end
			end
		else
			for _, root in ipairs({Lighting, workspace.CurrentCamera}) do
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("PostEffect") then table.insert(work, {d, key}) end
				end
			end
		end
	end

	local cursor
	local function saverStep()
		for _, key in ipairs({"Particles", "Effects", "Freeze"}) do
			local on = saverOn(key)
			if on ~= (S.savers[key] == true) then
				S.savers[key] = on
				if on then
					if key ~= "Freeze" then queueSweep(key) end
					if key == "Effects" then
						capture(Lighting, "GlobalShadows", Lighting.GlobalShadows)
						Lighting.GlobalShadows = false
					end
				else
					for obj in pairs(held) do
						local match = false
						if typeof(obj) == "Instance" then
							if key == "Particles" then
								match = isParticle(obj)
							elseif key == "Effects" then
								match = obj:IsA("PostEffect") or obj == Lighting
							else
								match = obj:IsA("AnimationTrack")
							end
						end
						if match then table.insert(work, {obj}) end
					end
				end
			end
		end
		setQuality(saverOn("Quality"))
		setRendering(saverOn("Render"))
		setFps(F.fps)
		for _ = 1, math.min(C.PowerStepCap, #work) do
			local item = table.remove(work)
			pcall(function()
				if item[2] then
					disable(item[1], item[2])
				elseif not saverOn(isParticle(item[1]) and "Particles" or (item[1]:IsA("AnimationTrack") and "Freeze" or "Effects")) then
					restoreOne(item[1])
				end
			end)
		end
		if saverOn("Freeze") then
			local n = 0
			for _, p in ipairs(Players:GetPlayers()) do
				local hum = p ~= LocalPlayer and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				local animator = hum and hum:FindFirstChildOfClass("Animator")
				if animator then
					for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
						if tr.Speed ~= 0 and n < C.PowerStepCap then
							n = n + 1
							capture(tr, "Speed", tr.Speed)
							tr:AdjustSpeed(0)
						end
					end
				end
			end
		end
		if cursor and not held[cursor] then cursor = nil end
		local dead = {}
		for _ = 1, 50 do
			cursor = next(held, cursor)
			if not cursor then break end
			if cursor ~= Lighting then
				local isTrack = cursor:IsA("AnimationTrack")
				if (isTrack and not cursor.IsPlaying) or (not isTrack and not cursor.Parent) then table.insert(dead, cursor) end
			end
		end
		for _, d in ipairs(dead) do
			held[d] = nil
			originals[d] = nil
		end
		local active, count = {}, 0
		for _, key in ipairs({"Particles", "Effects", "Quality", "Freeze", "Render"}) do
			if saverOn(key) then table.insert(active, key) end
		end
		for obj in pairs(held) do
			if typeof(obj) == "Instance" and obj ~= Lighting then count = count + 1 end
		end
		statusSaver("Active: " .. (#active > 0 and table.concat(active, ", ") or "None") .. "\nInstances disabled: " .. count .. "\nFPS cap: " .. F.fps)
	end

	local function buildAnimations()
		local tab = makeTab("Animations")
		tab:CreateSection("Power Saver")
		local function add(key, name, description)
			local obj, on = toggle(tab, name, "EH_Saver" .. key, false, function(v) F.saver[key] = v end, description)
			F.saver[key] = on
			S.saverToggles[key] = obj
		end
		add("All", "Battery Saver (All)")
		add("Particles", "Disable Particles And Trails")
		add("Effects", "Disable Post Effects And Shadows")
		add("Quality", "Lowest Graphics Quality")
		add("Freeze", "Freeze Other Players Animations")
		add("Render", "Pause 3D Rendering", "Blank screen, saves most power")
		local fps = dropdown(tab, "FPS Cap", {"Default", "60", "30", "20", "15"}, "Default", "EH_Fps", function(v)
			F.fps = v
			if v ~= "Default" and not hasFps() then
				F.fps = "Default"
				notify("FPS Cap", "Executor lacks FPS cap")
			end
		end)
		statusSaver = paragraph(tab, "Power Saver Status")
		button(tab, "Restore Animations", "Restore", function()
			for key, obj in pairs(S.saverToggles) do
				obj:Set(false)
				F.saver[key] = false
			end
			fps:Set("Default")
			F.fps = "Default"
			restoreAll()
		end)
		track(workspace.DescendantAdded:Connect(function(d)
			if saverOn("Particles") and isParticle(d) then table.insert(work, {d, "Particles"}) end
		end))
		track(Lighting.DescendantAdded:Connect(function(d)
			if saverOn("Effects") and d:IsA("PostEffect") then table.insert(work, {d, "Effects"}) end
		end))
		onCleanup(restoreAll)
	end

	local function buildUtils()
		local tab = makeTab("Utils")
		button(tab, "Stop All Automation", "Stop", function()
			for key, obj in pairs(S.toggles) do
				obj:Set(false)
				F.flags[key] = false
			end
			S.origin = nil
			table.clear(S.queue)
			if S.running then S.running.cancelled = true end
			if S.tween then S.tween:Cancel() end
			setMarker(nil)
		end)
	end

	buildStats()
	buildFarm()
	buildShifts()
	buildProgress()
	buildTeleport()
	buildAnimations()
	buildUtils()

	setLoop("Sequencer", always, every(0.1), step)
	setLoop("Orchestrator", always, every(0.3), orchestrate)
	setLoop("PowerSaver", always, every(0.6), saverStep)
	setLoop("Status", always, every(0.6), function()
		statusFarm("State: " .. F.status .. "\nAction: " .. F.action .. "\nTeam: " .. teamName())
		statusProgress("Tutorial state: unverified\nAvailable skip: Skip Tutorial (game skip control)\nAuto Tutorial blocked: objectives unverified")
	end)
end

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false, Unload = function() end}
	local ok, err = pcall(setup, Window, Gui, Handle)
	if not ok then
		pcall(function() Gui:Notify({Title = "Emergency Hamburg", Content = "Setup failed: " .. tostring(err), Duration = 8}) end)
	end
	return Handle
end

return Framework