local Framework = {}

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}

	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local Lighting = game:GetService("Lighting")
	local Pathfinding = game:GetService("PathfindingService")
	local LP = Players.LocalPlayer

	local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, PowerStepCap = 150, DockHold = 0.8, HaulRetry = 10}
	local P = {Manual = 3, Progress = 2, Chain = 1}

	local Farm = {
		flags = {money = false, master = false, openBoard = false, acceptJob = false, trailerPick = false, dockAction = false},
		sel = {priority = "Highest Pay", jobType = "Any", destination = "Any", trailer = "First", vehicle = "None", site = "None", method = "Teleport"},
		num = {speed = 1, arrive = 5, timeout = 30},
		anim = {popup = false},
		power = {battery = false, particles = false, effects = false, quality = false, freeze = false, render = false, fps = "Default"},
		move = {marker = true, path = false, click = false, flip = false},
		action = "Idle",
	}

	local GameData = {
		XP = {coef = 50, exp = 1.9},
		Tutorial = {activeAttr = "OnboardingActive", stepAttr = "OnboardingStep", cashReward = 5000, xpReward = 70, welcomeBonus = 3,
			steps = {"unido", "spawn_pulsado", "camion_sacado", "llego_tablero", "tablero_abierto", "trabajo_aceptado", "enganchado", "salio_sede", "mitad_ruta", "llego_destino", "entregado", "completado", "segundo_trabajo", "segunda_entrega", "volvio"}},
		MissionAttr = "EnMision",
		SiteFolder = "TrailerJob_System",
		VehicleFolder = "Garaje_Vehiculos",
		TruckSlot = 1,
		JobTypes = {Quick = "rapido", Advanced = "avanzado"},
		DockTypes = {cargar = true, entregar = true},
		Sites = {
			training_yard = "Training Yard", terminal = "Terminal", planta_alimentos = "Food Plant", centro_distribucion = "Distribution Center",
			ciudad = "Mountain Rest Stop", aceria = "Quarry & Steelworks", fabrica_maquinaria = "Machinery Factory", refineria = "Cattle Ranch",
			obra = "Construction Site", zona_forestal = "Misty Peak Gas Station", aserradero = "Sawmill", granja = "Farm",
			estacion_servicio = "Country Gas Station", finca_caballos = "Horse Ranch", silos = "Grain Silos", finca_cafetera = "Coffee Farm",
			lavadero_costa = "Coastal Car Wash",
		},
		Inferred = {},
	}

	function GameData.xpForLevel(level)
		return level <= 1 and 0 or math.floor(GameData.XP.coef * (level - 1) ^ GameData.XP.exp + 0.5)
	end

	local Schema = {}
	local function def(name, path, params, interval, status)
		Schema[name] = {path = path, kind = "RemoteEvent", params = params, minInterval = interval, status = status}
	end
	local M, G = "Shared.Missions.MissionRemotes.", "Shared.Garage.GarageRemotes."
	def("AbrirTableroZona", M .. "AbrirTableroZona", {}, 1, "verified")
	def("TomarOferta", M .. "TomarOferta", {{name = "siteId", type = "string"}, {name = "offerId", type = "string"}}, 1, "verified")
	def("EjecutarAccion", M .. "EjecutarAccion", {}, 1, "verified")
	def("RemolqueElegido", M .. "RemolqueElegido", {{name = "index", type = "number"}}, 1, "verified")
	def("Saltar", "Shared.Onboarding.OnboardingRemotes.Saltar", {}, 1, "verified")
	def("Pedir", G .. "Pedir", {}, 1, "verified")
	def("Sacar", G .. "Sacar", {{name = "key", type = "string"}, {name = "slot", type = "number", values = {1}}}, 1, "verified")
	def("Guardar", G .. "Guardar", {{name = "key", type = "string"}}, 1, "verified")

	local cleanups, gen, remotes, lastFire, notified = {}, {}, {}, {}, {}
	local queue, current = {}, nil
	local state = {zone = nil, openedSite = nil, openedAt = 0, offers = nil, offersAt = 0, picker = nil, dock = nil, dockAt = 0, xp = nil, fleet = {}, classes = {}, popupAt = nil, popups = 0, dirty = true, mission = nil, haulAt = 0, earned = 0, deliveries = 0}
	local ui = {autoToggles = {}, skipToggles = {}, powerToggles = {}}

	local function notify(title, content)
		if not Handle.Unloaded then
			pcall(function() Gui:Notify({Title = title, Content = content, Duration = 4}) end)
		end
	end
	local function once(key, title, content)
		if not notified[key] then
			notified[key] = true
			notify(title, content)
		end
	end
	local function onCleanup(fn) table.insert(cleanups, fn) end
	local function track(conn)
		onCleanup(function() conn:Disconnect() end)
		return conn
	end
	local function setLoop(name, isActive, interval, fn)
		gen[name] = (gen[name] or 0) + 1
		local mine = gen[name]
		task.spawn(function()
			while not Handle.Unloaded and gen[name] == mine do
				if isActive() then
					local ok, err = pcall(fn)
					if not ok then warn("[TE2] " .. name .. ": " .. tostring(err)) end
				end
				task.wait(interval())
			end
		end)
	end
	local function every(seconds)
		return function() return seconds end
	end
	local function always() return true end
	local function pause(seconds, alive)
		local stop = os.clock() + seconds
		while os.clock() < stop do
			if Handle.Unloaded or (alive and not alive()) then return false end
			task.wait(math.min(0.1, math.max(0, stop - os.clock())))
		end
		return true
	end
	local function resolve(root, path)
		for name in string.gmatch(path, "[^%.]+") do
			root = root and root:WaitForChild(name, 8)
		end
		return root
	end
	local function getCharacter()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then return char, hum, root end
		return nil
	end
	local function fire(remote, ...)
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			local done, ok, result = false, false, nil
			task.spawn(function()
				ok, result = pcall(remote.InvokeServer, remote, table.unpack(args, 1, args.n))
				done = true
			end)
			pause(C.InvokeTimeout, function() return not done end)
			return done and ok, result
		end
		return pcall(remote.FireServer, remote, table.unpack(args, 1, args.n))
	end
	local function gate(name, alive, ...)
		local remote = remotes[name]
		if not remote then
			once("missing" .. name, "Missing Remote", name .. " was not found")
			return false, "missing"
		end
		local left = Schema[name].minInterval - (os.clock() - (lastFire[name] or 0))
		if left > 0 then
			if not alive then return false, "rate" end
			if not pause(left, alive) then return false, "cancel" end
		end
		lastFire[name] = os.clock()
		return fire(remote, ...)
	end

	local function isEnabled(name)
		if name == "money" then return Farm.flags.money end
		if name == "master" then return Farm.flags.master end
		return Farm.flags[name] or Farm.flags.master or Farm.flags.money
	end

	local function submit(job)
		if current and current.owner == job.owner and current.target == job.target then return end
		for _, other in ipairs(queue) do
			if other.owner == job.owner and other.target == job.target then return end
		end
		job.at = os.clock()
		table.insert(queue, job)
	end
	local function dropQueued(test)
		for i = #queue, 1, -1 do
			if test(queue[i]) then table.remove(queue, i) end
		end
	end
	local function runNext()
		local best, bestScore
		for i, job in ipairs(queue) do
			local score = job.priority
			if score == P.Chain then score = math.min(P.Progress, score + math.floor((os.clock() - job.at) / 10)) end
			if not bestScore or score > bestScore then best, bestScore = i, score end
		end
		if not best then return end
		local job = table.remove(queue, best)
		current = job
		local started, char = os.clock(), LP.Character
		local function alive()
			return not Handle.Unloaded and not job.cancel and os.clock() - started < C.JobTimeout and LP.Character == char
		end
		Farm.action = job.owner
		local ok, err = pcall(job.run, alive)
		if not ok then warn("[TE2] job " .. job.owner .. ": " .. tostring(err)) end
		if not job.moved then pause(C.ActionDelay) end
		current, Farm.action = nil, "Idle"
	end

	local tween, moving, marker
	local function stopMove()
		if tween then
			tween:Cancel()
			tween:Destroy()
			tween = nil
		end
		if moving then
			moving = false
			local _, hum, root = getCharacter()
			if hum then hum:MoveTo(root.Position) end
		end
		if marker then marker.Parent = nil end
	end
	local function flat(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end
	local function walk(pos, alive)
		local _, hum, root = getCharacter()
		if not hum then return false end
		local points = {{position = pos}}
		if Farm.move.path then
			local path = Pathfinding:CreatePath()
			local ok = pcall(function() path:ComputeAsync(root.Position, pos) end)
			if ok and path.Status == Enum.PathStatus.Success then
				points = {}
				for _, w in ipairs(path:GetWaypoints()) do
					table.insert(points, {position = w.Position, jump = w.Action == Enum.PathWaypointAction.Jump})
				end
			end
		end
		local stop = os.clock() + Farm.num.timeout
		moving = true
		for i, point in ipairs(points) do
			local issued = 0
			if point.jump then hum.Jump = true end
			while flat(root.Position, point.position) > (i == #points and Farm.num.arrive or 3) do
				if not alive() or hum.Health <= 0 or os.clock() > stop then return false end
				if os.clock() - issued > 1.5 then
					issued = os.clock()
					hum:MoveTo(point.position)
				end
				task.wait(0.1)
			end
		end
		moving = false
		return true
	end
	local function glide(pos, alive)
		local _, hum, root = getCharacter()
		if not hum then return false end
		if tween then
			tween:Cancel()
			tween:Destroy()
			tween = nil
		end
		local speed = math.max(1, hum.WalkSpeed)
		local active
		local function start()
			local duration = (pos - root.Position).Magnitude / (speed * Farm.num.speed)
			active = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)})
			tween = active
			active:Play()
		end
		start()
		local checked, begun = false, os.clock()
		while true do
			if tween ~= active then return false end
			if not alive() or hum.Health <= 0 or active.PlaybackState == Enum.PlaybackState.Cancelled then
				stopMove()
				return false
			end
			if active.PlaybackState == Enum.PlaybackState.Completed then break end
			if not checked and os.clock() - begun > 1 then
				checked = true
				local now = math.max(1, hum.WalkSpeed)
				if now ~= speed then
					speed = now
					active:Cancel()
					active:Destroy()
					start()
				end
			end
			root.AssemblyLinearVelocity = Vector3.zero
			task.wait(0.05)
		end
		active:Destroy()
		tween = nil
		root.AssemblyLinearVelocity = Vector3.zero
		return true
	end
	local function moveTo(pos, alive, job)
		local _, hum, root = getCharacter()
		if not hum then return false end
		if hum.SeatPart then
			notify("Movement", "Exit the vehicle first")
			return false
		end
		local method, ok = Farm.sel.method, false
		if method == "Click To Move" then
			ok = walk(pos, alive)
			if ok then return true end
			if not alive() then stopMove() return false end
			moving = false
			hum:MoveTo(root.Position)
			method = "Tween"
		end
		if method == "Tween" then
			ok = glide(pos, alive)
		else
			root.CFrame = CFrame.new(pos)
			root.AssemblyLinearVelocity = Vector3.zero
			ok = true
		end
		if ok then
			pause(C.PostMoveDelay, alive)
			job.moved = true
		end
		return ok
	end
	local function moveJob(owner, pos, showMarker)
		dropQueued(function(j) return j.priority == P.Manual and j.move end)
		if current and current.move then current.cancel = true end
		local job
		job = {owner = owner, target = tostring(pos) .. os.clock(), priority = P.Manual, move = true, run = function(alive)
			if showMarker and Farm.move.marker then
				if not marker then
					marker = Instance.new("Part")
					marker.Name = "TE2Marker"
					marker.Anchored, marker.CanCollide, marker.CanQuery = true, false, false
					marker.Material = Enum.Material.Neon
					marker.Shape = Enum.PartType.Ball
					marker.Size = Vector3.new(2, 2, 2)
				end
				marker.Position = pos
				marker.Parent = workspace
			end
			moveTo(pos, alive, job)
			if marker then marker.Parent = nil end
		end}
		submit(job)
	end
	onCleanup(function()
		stopMove()
		if marker then
			marker:Destroy()
			marker = nil
		end
	end)

	local function level()
		local ls = LP:FindFirstChild("leaderstats")
		local v = ls and ls:FindFirstChild("Level")
		return v and tonumber(v.Value) or 1
	end
	local function inMission()
		return LP:GetAttribute(GameData.MissionAttr) == true
	end
	local scores = {
		["Highest Pay"] = function(o) return o.pago or 0 end,
		["Highest Pay Per Km"] = function(o) return (o.pago or 0) / math.max(0.01, (o.km or 0) + (o.kmVacio or 0)) end,
		["Shortest Distance"] = function(o) return -((o.km or 0) + (o.kmVacio or 0)) end,
		["Highest XP"] = function(o) return o.xp or 0 end,
	}
	local function pickOffer()
		local data = state.offers
		if not data or type(data.ofertas) ~= "table" or os.clock() - state.offersAt > 30 then return nil end
		if data.proximaRotacion and workspace:GetServerTimeNow() >= data.proximaRotacion then return nil end
		local best, bestScore
		local wanted = GameData.JobTypes[Farm.sel.jobType]
		local score = scores[Farm.sel.priority] or scores["Highest Pay"]
		for _, o in ipairs(data.ofertas) do
			local ok = not o.bloqueada and not o.ocupado and (o.nivelRequerido or 1) <= level() and type(o.id) == "string"
			if ok and wanted and o.tipo ~= wanted then ok = false end
			if ok and Farm.sel.destination ~= "Any" and o.destinoNombre ~= Farm.sel.destination then ok = false end
			if ok then
				local value = score(o)
				if not bestScore or value > bestScore then best, bestScore = o, value end
			end
		end
		return best
	end

	local function siteModels()
		local folder = workspace:FindFirstChild(GameData.SiteFolder)
		local map, names = {}, {}
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				local name = GameData.Sites[child.Name]
				if name and not map[name] then
					map[name] = child
					table.insert(names, name)
				end
			end
		end
		table.sort(names)
		if #names == 0 then names[1] = "None" end
		return map, names
	end
	local function sitePart(site)
		if not site then return nil end
		local zone = site:FindFirstChild("JobZone") or site:FindFirstChild("SiteMarker") or site
		return zone:IsA("PVInstance") and zone or zone:FindFirstChildWhichIsA("BasePart", true)
	end

	local function getTruck()
		local _, hum = getCharacter()
		local seat = hum and hum.SeatPart
		local folder = workspace:FindFirstChild(GameData.VehicleFolder)
		if not (seat and folder and seat.Name == "DriveSeat" and seat:IsDescendantOf(folder)) then return nil end
		local model = seat
		while model.Parent ~= folder do model = model.Parent end
		return model
	end
	local function rootModel(inst)
		local folder = workspace:FindFirstChild(GameData.VehicleFolder)
		while inst and inst.Parent and inst.Parent ~= workspace and inst.Parent ~= folder do inst = inst.Parent end
		if inst and inst.Parent and inst:IsA("Model") and not inst:FindFirstChildOfClass("Humanoid") then return inst end
		return nil
	end
	local function findTrailer(truck)
		for _, d in ipairs(truck:GetDescendants()) do
			if d:IsA("BasePart") then
				for _, joint in ipairs(d:GetJoints()) do
					local ends = {}
					if joint:IsA("Constraint") then
						ends.a = joint.Attachment0 and joint.Attachment0.Parent
						ends.b = joint.Attachment1 and joint.Attachment1.Parent
					elseif joint:IsA("WeldConstraint") or joint:IsA("JointInstance") then
						ends.a, ends.b = joint.Part0, joint.Part1
					end
					for _, part in pairs(ends) do
						if part:IsA("BasePart") and not part.Anchored and not part:IsDescendantOf(truck) then
							local model = rootModel(part)
							if model and model ~= truck then return model end
						end
					end
				end
			end
		end
		return nil
	end
	local function destination()
		local mission = state.mission
		if not mission then return nil end
		if typeof(mission.muelleCF) == "CFrame" then return mission.muelleCF end
		if typeof(mission.destinoPos) == "Vector3" then return CFrame.new(mission.destinoPos) end
		local folder = workspace:FindFirstChild(GameData.SiteFolder)
		local site = folder and folder:FindFirstChild(tostring(mission.destinoId))
		if not site then return nil end
		local part = site:IsA("PVInstance") and site or site:FindFirstChildWhichIsA("BasePart", true)
		return part and part:GetPivot() or nil
	end
	local function placeRig(truck, trailer, target)
		local anchor = trailer or truck
		local center, size = anchor:GetBoundingBox()
		local from = center.Position
		pcall(function() LP:RequestStreamAroundAsync(target.Position, 5) end)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {truck, trailer, LP.Character}
		params.RespectCanCollide = true
		local function ground(pos)
			local hit = workspace:Raycast(pos + Vector3.new(0, 12, 0), Vector3.new(0, -200, 0), params)
			return hit and hit.Position.Y
		end
		local here = ground(from)
		local height = here and math.clamp(from.Y - here, 2, 20) or size.Y / 2
		local heading = trailer and (truck:GetBoundingBox().Position - from) or truck:GetPivot().LookVector
		local facing = target.LookVector
		if Farm.move.flip then facing = -facing end
		heading = Vector3.new(heading.X, 0, heading.Z)
		facing = Vector3.new(facing.X, 0, facing.Z)
		if heading.Magnitude < 0.1 or facing.Magnitude < 0.1 then return false end
		local goal = Vector3.new(target.Position.X, (ground(target.Position) or target.Position.Y) + height + 0.5, target.Position.Z)
		local delta = CFrame.lookAt(goal, goal + facing.Unit) * CFrame.lookAt(from, from + heading.Unit):Inverse()
		local models = {truck, trailer}
		local pivots = {}
		for i, model in ipairs(models) do pivots[i] = model:GetPivot() end
		for i, model in ipairs(models) do model:PivotTo(delta * pivots[i]) end
		for _, model in ipairs(models) do
			for _, part in ipairs(model:GetDescendants()) do
				if part:IsA("BasePart") then
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
		return true
	end
	local function haul(alive)
		state.haulAt = os.clock()
		local mission = state.mission
		if not mission then return end
		local truck = getTruck()
		if not truck then
			once("seat" .. tostring(mission.id), "Auto Get Money", "Sit in your truck driver seat")
			return
		end
		local trailer = findTrailer(truck)
		if not trailer then
			once("hitch" .. tostring(mission.id), "Auto Get Money", "Hitch the trailer to continue")
			return
		end
		local target = destination()
		if not target then
			once("target" .. tostring(mission.id), "Auto Get Money", "Destination position not found")
			return
		end
		if flat(trailer:GetBoundingBox().Position, target.Position) < 8 then return end
		if alive() and placeRig(truck, trailer, target) then pause(3, alive) end
	end
	local function approachBoard(alive)
		state.haulAt = os.clock()
		local truck = getTruck()
		local origin = truck and truck:GetPivot().Position
		if not origin then
			local _, _, root = getCharacter()
			if not root then return end
			origin = root.Position
		end
		local best, bestDistance
		for _, site in pairs((siteModels())) do
			local part = sitePart(site)
			if part then
				local distance = (part:GetPivot().Position - origin).Magnitude
				if not bestDistance or distance < bestDistance then best, bestDistance = part, distance end
			end
		end
		if not best or not alive() then return end
		if truck then
			placeRig(truck, findTrailer(truck), best:GetPivot())
			pause(3, alive)
		else
			moveTo(best:GetPivot().Position + Vector3.new(0, 5, 0), alive, {})
		end
	end

	local Actions = {
		{name = "dockAction", canRun = function() return state.dock ~= nil and os.clock() - state.dockAt >= C.DockHold end,
			target = function() return state.dock.siteId end,
			run = function(alive)
				if state.dock and gate("EjecutarAccion", alive) then state.dockAt = os.clock() + 3 end
			end},
		{name = "trailerPick", canRun = function() return state.picker ~= nil end,
			target = function() return tostring(state.picker) end,
			run = function(alive)
				local list = state.picker and state.picker.opciones
				local choice = list and list[Farm.sel.trailer == "Last" and #list or 1]
				if choice and type(choice.indice) == "number" and gate("RemolqueElegido", alive, choice.indice) then state.picker = nil end
			end},
		{name = "acceptJob", canRun = function() return not inMission() and pickOffer() ~= nil end,
			target = function() return state.offers.siteId end,
			run = function(alive)
				local offer = pickOffer()
				if offer and not inMission() and gate("TomarOferta", alive, state.offers.siteId, offer.id) then state.offers = nil end
			end},
		{name = "openBoard", canRun = function() return state.zone ~= nil and not inMission() and (state.openedSite ~= state.zone or os.clock() - state.openedAt > 30) end,
			target = function() return "zone" end,
			run = function(alive)
				local site = state.zone
				if site and gate("AbrirTableroZona", alive) then state.openedSite, state.openedAt = site, os.clock() end
			end},
		{name = "money", canRun = function()
				if os.clock() - state.haulAt < C.HaulRetry then return false end
				if inMission() then return state.mission ~= nil and state.dock == nil end
				return state.zone == nil and pickOffer() == nil
			end,
			target = function() return inMission() and tostring(state.mission.id) or "board" end,
			run = function(alive)
				if inMission() then haul(alive) else approachBoard(alive) end
			end},
	}

	local power = {
		list = {"particles", "effects", "quality", "freeze"},
		applied = {}, changed = {}, work = {}, head = 1,
		originals = setmetatable({}, {__mode = "k"}),
		fpsOriginal = nil, fpsApplied = "Default", renderOff = false,
		classes = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"},
	}
	for _, cat in ipairs(power.list) do power.changed[cat] = setmetatable({}, {__mode = "k"}) end
	local canFps = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"

	local function powerOn(cat)
		return Farm.power[cat] or Farm.power.battery
	end
	local function queuePower(cat, inst, prop, value, restore)
		table.insert(power.work, {cat, inst, prop, value, restore})
	end
	local function consider(cat, inst)
		if cat == "particles" then
			local char = LP.Character
			if inst == marker or (char and inst:IsDescendantOf(char)) then return end
			for _, class in ipairs(power.classes) do
				if inst:IsA(class) then
					queuePower(cat, inst, "Enabled", false)
					return
				end
			end
		elseif inst:IsA("PostEffect") then
			queuePower(cat, inst, "Enabled", false)
		end
	end
	local function applyItem(item)
		local cat, inst, prop, value, restore = item[1], item[2], item[3], item[4], item[5]
		local saved = power.originals[inst]
		if restore then
			if saved and saved[prop] ~= nil then
				local original = saved[prop]
				saved[prop] = nil
				power.changed[cat][inst] = nil
				if prop == "Speed" then inst:AdjustSpeed(original) else inst[prop] = original end
			end
		elseif powerOn(cat) then
			if not saved then
				saved = {}
				power.originals[inst] = saved
			end
			if saved[prop] == nil then saved[prop] = inst[prop] end
			if prop == "Speed" then inst:AdjustSpeed(0) else inst[prop] = value end
			power.changed[cat][inst] = prop
		end
	end
	local function switchPower(cat, on)
		if on then
			if cat == "particles" then
				for _, d in ipairs(workspace:GetDescendants()) do consider(cat, d) end
			elseif cat == "effects" then
				for _, d in ipairs(Lighting:GetDescendants()) do consider(cat, d) end
				if workspace.CurrentCamera then
					for _, d in ipairs(workspace.CurrentCamera:GetDescendants()) do consider(cat, d) end
				end
				queuePower(cat, Lighting, "GlobalShadows", false)
			elseif cat == "quality" then
				pcall(function() queuePower(cat, settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01) end)
			end
		else
			for inst, prop in pairs(power.changed[cat]) do queuePower(cat, inst, prop, nil, true) end
		end
	end
	local function applyScalars()
		if Farm.power.render ~= power.renderOff then
			power.renderOff = Farm.power.render
			RunService:Set3dRenderingEnabled(not power.renderOff)
		end
		if canFps and Farm.power.fps ~= power.fpsApplied then
			if power.fpsOriginal == nil then power.fpsOriginal = getfpscap() end
			setfpscap(tonumber(Farm.power.fps) or power.fpsOriginal)
			power.fpsApplied = Farm.power.fps
		end
	end
	local function powerStep()
		for _, cat in ipairs(power.list) do
			local on = powerOn(cat)
			if on ~= (power.applied[cat] == true) then
				power.applied[cat] = on
				switchPower(cat, on)
			end
		end
		if powerOn("freeze") and power.head > #power.work then
			for _, plr in ipairs(Players:GetPlayers()) do
				local hum = plr ~= LP and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
				local animator = hum and hum:FindFirstChildOfClass("Animator")
				if animator then
					for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
						if t.Speed ~= 0 and t.Priority.Value < Enum.AnimationPriority.Action.Value then queuePower("freeze", t, "Speed") end
					end
				end
			end
		end
		local done = 0
		while done < C.PowerStepCap and power.head <= #power.work do
			pcall(applyItem, power.work[power.head])
			power.head = power.head + 1
			done = done + 1
		end
		if power.head > #power.work then power.work, power.head = {}, 1 end
		pcall(applyScalars)
		if ui.powerStatus then
			local active, disabled = {}, 0
			for _, cat in ipairs(power.list) do
				if powerOn(cat) then table.insert(active, cat) end
				for _ in pairs(power.changed[cat]) do disabled = disabled + 1 end
			end
			if Farm.power.render then table.insert(active, "rendering paused") end
			local text = "Active: " .. (#active > 0 and table.concat(active, ", ") or "none") .. "\nInstances changed: " .. disabled .. "\nFPS cap: " .. Farm.power.fps
			if text ~= power.text then
				power.text = text
				ui.powerStatus:Set(nil, text)
			end
		end
	end
	onCleanup(function()
		for _, cat in ipairs(power.list) do
			for inst, prop in pairs(power.changed[cat]) do pcall(applyItem, {cat, inst, prop, nil, true}) end
		end
		if power.renderOff then pcall(function() RunService:Set3dRenderingEnabled(true) end) end
		if power.fpsOriginal ~= nil then pcall(setfpscap, power.fpsOriginal) end
	end)

	local function receiptStep()
		if not ((Farm.anim.popup or Farm.flags.money) and state.popupAt) then return end
		if os.clock() - state.popupAt > 60 then state.popupAt = nil return end
		local node = LP:FindFirstChild("PlayerGui")
		for _, name in ipairs({"Mission_UI", "MissionResumen_Frame", "ResumePanel", "Acciones_Frame", "Continue"}) do
			node = node and node:FindFirstChild(name)
			if node and node:IsA("GuiObject") and not node.Visible then return end
		end
		if node and node:IsA("GuiButton") and os.clock() - state.popupAt > 1 and typeof(getconnections) == "function" then
			for _, c in ipairs(getconnections(node.Activated)) do c:Fire() end
			state.popupAt, state.popups = nil, state.popups + 1
		end
	end

	function Handle.Unload()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			for name, n in pairs(gen) do gen[name] = n + 1 end
			if current then current.cancel = true end
			queue = {}
			for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
			cleanups = {}
			for _, tab in ipairs(Handle.Tabs) do
				pcall(function() tab:Destroy() end)
			end
			Handle.Tabs, Handle.Tab = {}, nil
		end
	end

	local function stopAll()
		for _, t in ipairs(ui.autoToggles) do pcall(function() t:Set(false) end) end
		for k in pairs(Farm.flags) do Farm.flags[k] = false end
		queue = {}
		if current then current.cancel = true end
		stopMove()
	end

	local function newTab(name)
		local tab = Window:CreateTab(name)
		table.insert(Handle.Tabs, tab)
		Handle.Tab = Handle.Tab or tab
		return tab
	end
	local function paragraph(tab, title, content)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = content or "Status: waiting", NoTranslate = true})
		return controller
	end
	local function toggle(tab, name, flag, value, callback, description)
		local control = tab:CreateToggle({Name = name, Flag = flag, CurrentValue = value, Description = description, Callback = function(v)
			if not Handle.Unloaded then callback(v) end
		end})
		if control and control.State and control.State() == false then
			callback(false)
		end
		return control
	end
	local function button(tab, name, interact, callback, description)
		local last = 0
		tab:CreateButton({Name = name, Interact = interact, Description = description, Callback = function()
			if not Handle.Unloaded and os.clock() - last > 0.5 then
				last = os.clock()
				callback()
			end
		end})
	end
	local function dropdown(tab, name, flag, options, default, callback)
		local d
		d = tab:CreateDropdown({Name = name, Flag = flag, Options = options, CurrentOption = default, Callback = function(v)
			if not Handle.Unloaded and type(v) == "string" then callback(v) end
		end})
		local value = d:State()
		if not table.find(options, value) then
			d:Set(default)
			value = default
		end
		callback(value)
		return d
	end

	local function statsTab()
		local tab = newTab("Statistics")
		ui.leader = paragraph(tab, "Leaderstats", "No data")
		ui.attrs = paragraph(tab, "Player Attributes", "No data")
		local folder, conns = nil, {}
		local function dirty() state.dirty = true end
		local function drop()
			for _, c in ipairs(conns) do c:Disconnect() end
			conns = {}
		end
		local function watch(ls)
			if ls == folder then return end
			drop()
			folder = ls
			local function stat(v)
				if v:IsA("ValueBase") then table.insert(conns, v.Changed:Connect(dirty)) end
				table.insert(conns, v.AttributeChanged:Connect(dirty))
				dirty()
			end
			table.insert(conns, ls.ChildAdded:Connect(stat))
			table.insert(conns, ls.ChildRemoved:Connect(dirty))
			for _, v in ipairs(ls:GetChildren()) do stat(v) end
		end
		onCleanup(drop)
		track(LP.ChildAdded:Connect(function(c)
			if c.Name == "leaderstats" then watch(c) end
		end))
		track(LP.AttributeChanged:Connect(dirty))
		task.spawn(function()
			local ls = LP:WaitForChild("leaderstats", 15)
			if ls and not Handle.Unloaded then watch(ls) end
		end)
		local function show(v)
			if type(v) == "number" then
				local sign, int, frac = tostring(v):match("^(%-?)(%d+)(.*)$")
				if not int then return tostring(v) end
				return sign .. int:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") .. frac
			end
			if typeof(v) == "Instance" or type(v) == "table" then return typeof(v) end
			return tostring(v)
		end
		local function lines(map)
			local names, out = {}, {}
			for k in pairs(map) do table.insert(names, k) end
			table.sort(names)
			for _, k in ipairs(names) do table.insert(out, k .. ": " .. show(map[k])) end
			return #out > 0 and table.concat(out, "\n") or "No data"
		end
		setLoop("StatisticsRefresh", function() return state.dirty end, every(0.75), function()
			state.dirty = false
			local stats = {}
			if folder then
				for _, v in ipairs(folder:GetChildren()) do
					if v:IsA("ValueBase") then stats[v.Name] = v.Value end
				end
			end
			ui.leader:Set(nil, lines(stats))
			ui.attrs:Set(nil, lines(LP:GetAttributes()))
		end)
	end

	local function farmTab()
		local tab = newTab("Auto Farm")
		local function auto(name, key, description)
			table.insert(ui.autoToggles, toggle(tab, name, "te2_" .. key, false, function(v)
				Farm.flags[key] = v
				if not v then
					dropQueued(function(j) return j.priority == P.Chain and not isEnabled(j.owner) end)
				elseif key == "openBoard" or key == "master" or key == "money" then
					state.openedSite = nil
					state.haulAt = 0
				end
			end, description))
		end
		tab:CreateSection("Money")
		auto("Auto Get Money", "money", "Sit in your truck and hitch the trailer")
		toggle(tab, "Flip Dock Direction", "te2_flip", false, function(v) Farm.move.flip = v end, "Use if the trailer parks backwards")
		tab:CreateSection("Jobs")
		auto("Auto Progress", "master")
		auto("Auto Open Job Board", "openBoard")
		auto("Auto Accept Job", "acceptJob")
		auto("Auto Pick Trailer", "trailerPick")
		auto("Auto Load And Deliver", "dockAction")
		tab:CreateSection("Job Selection")
		dropdown(tab, "Job Priority", "te2_priority", {"Highest Pay", "Highest Pay Per Km", "Shortest Distance", "Highest XP"}, "Highest Pay", function(v) Farm.sel.priority = v end)
		dropdown(tab, "Job Type", "te2_jobType", {"Any", "Quick", "Advanced"}, "Any", function(v) Farm.sel.jobType = v end)
		local names = {}
		for _, n in pairs(GameData.Sites) do table.insert(names, n) end
		table.sort(names)
		table.insert(names, 1, "Any")
		dropdown(tab, "Destination", "te2_destination", names, "Any", function(v) Farm.sel.destination = v end)
		dropdown(tab, "Trailer Choice", "te2_trailerChoice", {"First", "Last"}, "First", function(v) Farm.sel.trailer = v end)
		ui.jobStatus = paragraph(tab, "Job Status")
	end

	local function progressTab()
		local tab = newTab("Progress")
		ui.goal = paragraph(tab, "Next Goal")
		local skip = newTab("Progress Skip")
		table.insert(ui.autoToggles, toggle(skip, "Auto Tutorial", nil, false, function(v)
			if v then notify("Auto Tutorial", "Unverified: needs more data") end
		end, "Driving steps are unverified"))
		button(skip, "Skip Tutorial", "Skip", function()
			if LP:GetAttribute(GameData.Tutorial.activeAttr) ~= true then
				notify("Skip Tutorial", "Not available: the game does not offer this skip")
			else
				Gui:ConfirmationAction({
					Title = "Skip Tutorial",
					Message = "You may lose the $" .. GameData.Tutorial.cashReward .. " tutorial reward, " .. GameData.Tutorial.xpReward .. " XP and the x" .. GameData.Tutorial.welcomeBonus .. " welcome bonus.",
					ConfirmText = "Skip",
					CancelText = "Cancel",
					OnConfirm = function()
						submit({owner = "skipTutorial", target = "tutorial", priority = P.Manual, run = function(alive)
							if LP:GetAttribute(GameData.Tutorial.activeAttr) == true and gate("Saltar", alive) then
								pause(8, function() return alive() and LP:GetAttribute(GameData.Tutorial.activeAttr) == true end)
							end
						end})
					end,
				})
			end
		end)
		ui.skipStatus = paragraph(skip, "Progress Status")
	end

	local function garageTab()
		local tab = newTab("Garage")
		ui.vehicle = dropdown(tab, "Vehicle", nil, {"None"}, "None", function(v) Farm.sel.vehicle = v end)
		local function send(remote, ...)
			local args = {...}
			submit({owner = remote, target = tostring(args[1]), priority = P.Manual, run = function(alive)
				gate(remote, alive, table.unpack(args))
			end})
		end
		local function selected()
			local key = state.fleet[Farm.sel.vehicle]
			if not key then notify("Garage", "Refresh the list and select a vehicle") end
			return key
		end
		button(tab, "Refresh Vehicle List", "Refresh", function() send("Pedir") end)
		button(tab, "Spawn Vehicle", "Spawn", function()
			local key = selected()
			if not key then return end
			if state.classes[Farm.sel.vehicle] ~= "tractor" then
				notify("Garage", "Only trucks can be spawned here")
				return
			end
			send("Sacar", key, GameData.TruckSlot)
		end, "Spawns the selected truck")
		button(tab, "Store Vehicle", "Store", function()
			local key = selected()
			if key then
				Gui:ConfirmationAction({Title = "Store Vehicle", Message = "Store the selected vehicle in the garage?", ConfirmText = "Store", CancelText = "Cancel",
					OnConfirm = function() send("Guardar", key) end})
			end
		end, "Removes vehicle from world")
	end

	local function animationsTab()
		local tab = newTab("Animations")
		tab:CreateSection("Game Animations")
		ui.skipToggles[1] = toggle(tab, "Skip Reward Popups", "te2_skipPopup", false, function(v)
			Farm.anim.popup = v
			if v and typeof(getconnections) ~= "function" then notify("Skip Reward Popups", "Executor lacks getconnections") end
		end)
		ui.animStatus = paragraph(tab, "Animation Status")
		tab:CreateSection("Power Saver")
		local function saver(name, key, description)
			table.insert(ui.powerToggles, toggle(tab, name, "te2_ps_" .. key, false, function(v) Farm.power[key] = v end, description))
		end
		saver("Battery Saver (All)", "battery")
		saver("Disable Particles And Trails", "particles")
		saver("Disable Post Effects And Shadows", "effects")
		saver("Lowest Graphics Quality", "quality")
		saver("Freeze Other Players Animations", "freeze")
		saver("Pause 3D Rendering", "render", "Blank screen, saves most power")
		ui.fps = dropdown(tab, "FPS Cap", "te2_ps_fps", {"Default", "60", "30", "20", "15"}, "Default", function(v)
			Farm.power.fps = v
			if not canFps and v ~= "Default" then notify("FPS Cap", "Executor lacks FPS cap") end
		end)
		ui.powerStatus = paragraph(tab, "Power Saver Status")
		button(tab, "Restore Animations", "Restore", function()
			for _, t in ipairs(ui.skipToggles) do t:Set(false) end
			for _, t in ipairs(ui.powerToggles) do t:Set(false) end
			ui.fps:Set("Default")
			state.popupAt = nil
		end)
	end

	local function teleportTab()
		local tab = newTab("Teleport")
		dropdown(tab, "Movement Method", "te2_method", {"Click To Move", "Teleport", "Tween"}, "Teleport", function(v) Farm.sel.method = v end)
		local _, names = siteModels()
		local sites = dropdown(tab, "Job Site", nil, names, names[1], function(v) Farm.sel.site = v end)
		local watched = {}
		local function refresh()
			local _, list = siteModels()
			sites:Refresh(list, true)
			Farm.sel.site = sites:State()
		end
		local function watchFolder(folder)
			if folder.Name ~= GameData.SiteFolder or watched[folder] then return end
			watched[folder] = true
			track(folder.ChildAdded:Connect(refresh))
			track(folder.ChildRemoved:Connect(refresh))
			refresh()
		end
		track(workspace.ChildAdded:Connect(watchFolder))
		local existing = workspace:FindFirstChild(GameData.SiteFolder)
		if existing then watchFolder(existing) end
		button(tab, "Move To Selected", "Move", function()
			local site = siteModels()[Farm.sel.site]
			if not site then
				notify("Teleport", "Site is not loaded")
				return
			end
			local part = sitePart(site)
			if part then
				moveJob("moveSite", part:GetPivot().Position + Vector3.new(0, 5, 0), false)
			else
				notify("Teleport", "Site has no loaded parts")
			end
		end)
		local function cancelMove()
			dropQueued(function(j) return j.move end)
			if current and current.move then current.cancel = true end
			stopMove()
		end
		button(tab, "Cancel Movement", "Cancel", cancelMove)
		toggle(tab, "Click Destination", nil, false, function(v)
			Farm.move.click = v
			if not v then dropQueued(function(j) return j.owner == "ManualClick" end) end
		end)
		toggle(tab, "Show Destination Marker", "te2_marker", true, function(v)
			Farm.move.marker = v
			if not v and marker then marker.Parent = nil end
		end)
		toggle(tab, "Use Pathfinding", "te2_path", false, function(v) Farm.move.path = v end)
		local function slider(name, key, range, increment, suffix)
			tab:CreateSlider({Name = name, Range = range, Increment = increment, CurrentValue = Farm.num[key], Suffix = suffix, Flag = "te2_" .. key, Callback = function(v) Farm.num[key] = v end})
		end
		slider("Tween Speed Multiplier", "speed", {0.25, 4}, 0.05, "x")
		slider("Arrival Distance", "arrive", {2, 20}, 1, " studs")
		slider("Move Timeout", "timeout", {5, 120}, 5, " s")

		local lastWarn = 0
		local function clickAt(ray)
			local char, hum, root = getCharacter()
			if not char then return end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {char}
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not hit or hit.Position.Y <= workspace.FallenPartsDestroyHeight then
				if os.clock() - lastWarn > 4 then
					lastWarn = os.clock()
					notify("Click Destination", "No valid destination")
				end
				return
			end
			local height = root.Size.Y / 2
			if hum.RigType == Enum.HumanoidRigType.R15 then
				height = height + hum.HipHeight
			else
				local leg = char:FindFirstChild("Left Leg")
				height = height + (leg and leg.Size.Y or 2)
			end
			moveJob("ManualClick", hit.Position + Vector3.new(0, height, 0), true)
		end
		track(UIS.InputBegan:Connect(function(input, processed)
			if Farm.move.click and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				local at = UIS:GetMouseLocation()
				clickAt(workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y))
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(at, processed)
			if Farm.move.click and not processed then
				clickAt(workspace.CurrentCamera:ScreenPointToRay(at.X, at.Y))
			end
		end))
	end

	local function utilsTab()
		local tab = newTab("Utils")
		button(tab, "Stop All Automation", "Stop", stopAll)
		button(tab, "Unload Script", "Unload", function() task.defer(Handle.Unload) end, "Restores everything, stops script")
	end

	local function connectRemotes()
		local found, missing = 0, {}
		for name, info in pairs(Schema) do
			local remote = resolve(RS, info.path)
			if Handle.Unloaded then return end
			if remote then
				remotes[name] = remote
				found = found + 1
			else
				table.insert(missing, name)
			end
		end
		local function listen(path, fn)
			task.spawn(function()
				local r = resolve(RS, path)
				if r and not Handle.Unloaded then
					track(r.OnClientEvent:Connect(function(...)
						if not Handle.Unloaded then fn(...) end
					end))
				end
			end)
		end
		listen(M .. "OfertaTablero", function(data)
			state.zone = type(data) == "table" and type(data.titulo) == "string" and tostring(data.detalle) or nil
		end)
		listen(M .. "AbrirTablero", function(data)
			if type(data) == "table" and type(data.siteId) == "string" then state.offers, state.offersAt = data, os.clock() end
		end)
		listen(M .. "EstadoMision", function(data)
			local cargo = type(data) == "table" and type(data.cargas) == "table" and data.cargas[1] or nil
			state.mission = cargo
			state.haulAt = 0
			if not cargo then state.dock = nil end
		end)
		listen(M .. "AccionSitio", function(data)
			if type(data) == "table" and data.titulo and GameData.DockTypes[data.tipo] then
				state.dock, state.dockAt = data, os.clock()
			else
				state.dock = nil
			end
		end)
		listen(M .. "ElegirRemolque", function(data)
			state.picker = type(data) == "table" and type(data.opciones) == "table" and #data.opciones >= 2 and data or nil
		end)
		listen(M .. "XPGanada", function(_, total)
			if type(total) == "number" then state.xp = total end
		end)
		listen(M .. "ResumenEntrega", function(data)
			state.popupAt = os.clock()
			state.deliveries = state.deliveries + 1
			if type(data) == "table" and type(data.total) == "number" then state.earned = state.earned + data.total end
		end)
		listen(G .. "Estado", function(data)
			if type(data) ~= "table" or type(data.flota) ~= "table" then return end
			local fleet, classes, names = {}, {}, {}
			for key, v in pairs(data.flota) do
				local label = tostring(v.modelo) .. " | " .. tostring(v.placaNumero or key)
				fleet[label] = key
				classes[label] = v.clase
				table.insert(names, label)
			end
			table.sort(names)
			if #names == 0 then names[1] = "None" end
			state.fleet, state.classes = fleet, classes
			ui.vehicle:Refresh(names, true)
			Farm.sel.vehicle = ui.vehicle:State()
		end)
		local text = found .. " found, " .. #missing .. " missing"
		if #missing > 0 then text = text .. ": " .. table.concat(missing, ", ", 1, math.min(3, #missing)) end
		notify("Remotes", text)
	end

	local function statusStep()
		local lv = level()
		local need = GameData.xpForLevel(lv + 1)
		local goal = "Next level: " .. (lv + 1) .. "\nXP required: " .. need
		if state.xp then
			goal = goal .. "\nCurrent XP: " .. math.floor(state.xp) .. "\nRemaining: " .. math.max(0, math.ceil(need - state.xp))
		else
			goal = goal .. "\nCurrent XP: shown after next delivery"
		end
		local offer = pickOffer()
		local job = "Action: " .. Farm.action .. "\nOn a job: " .. (inMission() and "yes" or "no") .. "\nBest offer: " .. (offer and (tostring(offer.freightNombre) .. " to " .. tostring(offer.destinoNombre)) or "none") .. "\nDeliveries: " .. state.deliveries .. "\nEarned: $" .. math.floor(state.earned)
		local active = LP:GetAttribute(GameData.Tutorial.activeAttr) == true
		local step = tonumber(LP:GetAttribute(GameData.Tutorial.stepAttr))
		local skip = "Tutorial active: " .. (active and "yes" or "no") .. "\nStep: " .. tostring(step or "unknown") .. " of " .. #GameData.Tutorial.steps .. "\nAvailable skip: " .. (active and "Skip Tutorial (rule a)" or "none")
		local anim = "Popup skip: " .. (Farm.anim.popup and "on" or "off") .. "\nSkipped: " .. state.popups
		for key, text in pairs({goal = goal, jobStatus = job, skipStatus = skip, animStatus = anim}) do
			if ui[key] and ui["last" .. key] ~= text then
				ui["last" .. key] = text
				ui[key]:Set(nil, text)
			end
		end
	end

	local function setup()
		local env = (typeof(getgenv) == "function" and getgenv()) or _G
		if type(env.TE2FrameworkUnload) == "function" then pcall(env.TE2FrameworkUnload) end
		env.TE2FrameworkUnload = Handle.Unload

		for _, build in ipairs({statsTab, farmTab, progressTab, garageTab, animationsTab, teleportTab, utilsTab}) do
			build()
		end

		track(workspace.DescendantAdded:Connect(function(d)
			if power.applied.particles then consider("particles", d) end
		end))
		track(Lighting.DescendantAdded:Connect(function(d)
			if power.applied.effects then consider("effects", d) end
		end))
		if workspace.CurrentCamera then
			track(workspace.CurrentCamera.DescendantAdded:Connect(function(d)
				if power.applied.effects then consider("effects", d) end
			end))
		end
		track(LP.CharacterAdded:Connect(function()
			if current then current.cancel = true end
			queue = {}
			stopMove()
			state.zone, state.openedSite, state.offers, state.dock, state.picker = nil, nil, nil, nil, nil
		end))

		task.spawn(connectRemotes)

		setLoop("ActionSequencer", always, every(0.1), runNext)
		setLoop("FarmOrchestrator", always, every(0.3), function()
			for _, action in ipairs(Actions) do
				if isEnabled(action.name) and action.canRun() then
					submit({owner = action.name, target = action.target(), priority = P.Chain, run = action.run})
				end
			end
		end)
		setLoop("AnimationSkip", always, every(0.2), receiptStep)
		setLoop("PowerSaver", always, every(0.6), powerStep)
		setLoop("Status", always, every(0.75), statusStep)
	end

	local ok, err = pcall(setup)
	if not ok then notify("Framework Error", tostring(err)) end

	return Handle
end

return Framework