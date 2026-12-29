local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local CollectionService = game:GetService("CollectionService")
	local HttpService = game:GetService("HttpService")
	local Lighting = game:GetService("Lighting")
	local LP = Players.LocalPlayer
	local UI = Gui or Window

	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}
	local cleanups, conns, gen = {}, {}, {}

	local function onCleanup(fn)
		cleanups[#cleanups + 1] = fn
	end

	local function track(conn)
		conns[#conns + 1] = conn
		return conn
	end

	function Handle.Unload()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			for name in pairs(gen) do
				gen[name] = gen[name] + 1
			end
			for i = #cleanups, 1, -1 do
				pcall(cleanups[i])
			end
			for _, conn in ipairs(conns) do
				pcall(function()
					conn:Disconnect()
				end)
			end
			table.clear(cleanups)
			table.clear(conns)
		end
	end

	local env = _G
	pcall(function()
		if typeof(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env.EmergencyHamburgUnload) == "function" then
		pcall(env.EmergencyHamburgUnload)
	end
	env.EmergencyHamburgUnload = Handle.Unload

	local function notify(title, text)
		if not Handle.Unloaded then
			pcall(function()
				UI:Notify({Title = title, Content = text, Duration = 5})
			end)
		end
	end

	local K = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, BlacklistTime = 30, MaxStepAttempts = 2, PowerStepCap = 150, JobListWait = 12, SeatWait = 6, SpawnWait = 10, DriverJobTimeout = 1200}

	local S = {
		flags = {},
		sel = {Method = "Click To Move", Destination = nil, Department = "Truck Driver", Vehicle = "Auto", Priority = "Highest Reward", Route = "Pathfinding"},
		num = {TweenMult = 1, Arrive = 3, Timeout = 30, Hover = 40, DriveMult = 100, Lane = 5},
		opt = {Marker = true, Path = true, Click = false},
		power = {Cap = "Default"},
		paused = {},
		attempts = {},
		action = "None",
		blocked = "None",
		reward = "Waiting for player data",
		job = {phase = "Idle", text = "Idle", runs = 0, pickups = 0, completions = 0, dropAt = 0, retries = 0, lost = 0, docks = 0, nudges = 0, enterFails = 0},
	}

	local D = {
		PlaceId = 7711635737,
		InteractRange = 7,
		RepairTool = "Cordless Screwdriver",
		CashRegisterTag = "Cash Register",
		NavigationTag = "Navigation Target",
		IncidentType = "traffic-light",
		Attributes = {"Department", "VehicleConfig", "VehicleColor", "VehicleLicensePlate", "IsModerator", "CommunityRewardEligible"},
		Interact = {
			Light = {tag = "Traffic Light Repair Interactable", id = "BoE", hold = 4, title = "incidents.titles.trafficLightOutage"},
			Crossing = {tag = "Railroad Crossing Repair Interactable", id = "E1p", hold = 6, title = "incidents.titles.railroadCrossingBroken"},
			Loot = {tag = "Money Collect Interactable", id = "n5m", hold = 2.5},
			Item = {tag = "Item Collect Interactable", id = "ZA6", hold = 2.5},
			Drop = {tag = "Money Drop Interactable", id = "M4d", hold = 2.5},
			Seat = {tag = "Drive Seat Interactable", id = "QL0", hold = 0},
			Shift = {tag = "Shift Interactable", id = "NQx", hold = 0},
			Dealership = {tag = "Dealership Interactable", id = "prq", hold = 0},
		},
		MechanicShift = {team = "HARS", department = "Car Mechanic", place = "HARS"},
		Departments = {"Patrol Police", "City Bus Driver", "Truck Driver", "Fire Department", "Car Mechanic"},
		TeamLimits = {Police = 16, FireDepartment = 16, TruckCompany = 24, BusCompany = 12, HARS = 10},
		XpRewards = {["Repaired Traffic Light"] = 25, ["Repaired Railroad Crossing"] = 30},
		Punch = {time = 0.5, hit = 0.45, damage = 6, baseHealth = 0.25, tool = "Knuckledusters", usage = 0.06, regen = 0.04, anims = {"rbxassetid://9170506446", "rbxassetid://9170509170"}},
		Tutorial = {
			criminal = {reward = "4000 money", steps = {"Go to the cash register", "Smash the cash register", "Grab the cash", "Go to your vehicle", "Lay low"}},
			police = {reward = "80 XP"},
			firefighter = {reward = "80 XP"},
			["truck-driver"] = {reward = "80 XP"},
			["bus-driver"] = {reward = "80 XP"},
		},
		Reward = {group = 12563021, attribute = "CommunityRewardEligible", amount = 2000, claimed = "joinCommunity"},
		Rank = {
			xp = {0, 200, 400, 600, 800, 1000, 1200, 1400, 1600, 1900, 2100, 2400, 2600, 2900, 3200, 3600, 3900, 4300, 4700, 5200, 5700, 6300, 6900, 7600, 8400, 9300, 10300, 11500, 12800, 14300, 16100, 18200, 20600, 23400, 26700, 30700, 35500, 41200, 48100, 56500, 67000, 80000, 95000, 114000, 138000, 168000, 206000, 253000, 313000, 390000, 489000, 620000, 790000, 1000000},
			promotion = {0, 700, 700, 700, 700, 740, 740, 770, 810, 840, 880, 910, 950, 1000, 1100, 1200, 1300, 1400, 1500, 1600, 1800, 2000, 2200, 2500, 2800, 3100, 3400, 4200, 4600, 5300, 6300, 7400, 8400, 9800, 12000, 14000, 17000, 20000, 24000, 29000, 37000, 46000, 53000, 67000, 84000, 110000, 130000, 160000, 210000, 270000, 350000, 460000, 600000, 1000000},
		},
		Unlocks = {
			HARS = {{3, "VW Passat"}, {5, "VW Touran"}, {8, "VW Amarok"}, {13, "Audi A6 Avant"}, {19, "Mercedes Atego Tow Truck"}},
			BusCompany = {{2, "Marcopolo Paradiso G7"}, {5, "Mercedes Tourismo"}, {7, "Mercedes Citaro Articulated"}, {12, "Mercedes Sprinter"}, {19, "Mercedes E-Class"}},
			TruckCompany = {{6, "MAN TGX Tractor Unit"}, {12, "Mercedes Actros Tractor Unit"}, {22, "Volvo FH16 Tractor Unit"}},
			FireDepartment = {{5, "MAN TGM LF, Mercedes Sprinter Otaris RTW"}, {10, "Mercedes Atego DLK, Mercedes Vito NEF, VW T6 RTW"}, {15, "VW Crafter RTW"}, {16, "Audi A6 Avant NEF"}, {17, "Mercedes G-Class ELW"}, {22, "Audi Q5 NEF"}, {23, "Audi Q5 ELW"}, {24, "BMW 3 Series NEF"}, {25, "BMW X3 NEF"}, {26, "MAN TGM ELW"}, {29, "BMW X3 ELW"}, {30, "Mercedes Tourismo NEF"}, {32, "Mercedes Tourismo ELW"}},
			Police = {{2, "VW Passat"}, {3, "VW Touran"}, {4, "Mercedes Vito"}, {7, "Mercedes E-Class"}, {10, "VW Amarok"}, {13, "Audi A6 Avant"}, {15, "Mercedes Sprinter"}, {19, "VW T6"}, {20, "Cupra Leon"}, {21, "Audi Q5, Skoda Octavia"}, {23, "Armored Truck, BMW 3 Series, Ford Raptor"}, {24, "Ford S-Max"}, {26, "Ford Explorer, Mercedes G-Class"}, {28, "BMW X3"}, {30, "BMW M5"}, {32, "Mercedes Tourismo"}, {33, "BMW M3 G80"}, {34, "Mercedes AMG GLC"}, {36, "Audi RS4 Avant"}, {38, "Mercedes AMG GT Coupe"}, {44, "Porsche 911"}},
		},
		Places = {
			{"HARS", "HARS"}, {"Police Station", "PoliceStation"}, {"Fire Station", "FireStation"}, {"Hospital", "Hospital"},
			{"Truck Company", "TruckCompany"}, {"Bus Company", "BusCompany"}, {"Parking Garage", "ParkingGarage"}, {"Tuning Garage", "TuningGarage"},
			{"Dealership", "Dealership"}, {"Gas-N-Go Fuel", "GasNGoFuelStation"}, {"Ares Fuel", "AresFuelStation"}, {"Osso Fuel", "OssoFuelStation"},
			{"Clothing Store", "ClothingStore"}, {"Tool Shop", "ToolShop"}, {"Farm Shop", "FarmShop"}, {"Jeweler", "Jeweler"},
			{"Bank", "Bank"}, {"Prison", "Prison"}, {"Harbor", "Harbor"}, {"Shipping Container 1", "ShippingContainer1"},
			{"Shipping Container 2", "ShippingContainer2"}, {"Club", "Club"}, {"Christmas Market", "ChristmasMarket"},
		},
		Driver = {
			["Truck Driver"] = {
				team = "TruckCompany",
				place = "TruckCompany",
				tutorial = "truck-driver",
				task = "Delivery Completed",
				starter = "Mercedes Atego Tractor Unit Truck Driver",
				unlocks = {{6, "MAN TGX Tractor Unit Truck Driver"}, {12, "Mercedes Actros Tractor Unit Truck Driver"}, {22, "Volvo FH16 Tractor Unit Truck Driver"}},
				vehicles = {"Mercedes Atego Tractor Unit Truck Driver", "MAN TGX Tractor Unit Truck Driver", "Mercedes Actros Tractor Unit Truck Driver", "Volvo FH16 Tractor Unit Truck Driver", "Scania S730 Electric Tractor Unit Truck Driver"},
			},
			["City Bus Driver"] = {
				team = "BusCompany",
				place = "BusCompany",
				tutorial = "bus-driver",
				task = "Stop Reached",
				starter = "Mercedes Citaro Bus Driver",
				unlocks = {},
				vehicles = {"Mercedes Citaro Bus Driver", "Mercedes Tourismo Bus Driver", "Mercedes Citaro Articulated Bus Driver", "Mercedes eCitaro Bus Driver"},
			},
		},
		Speeds = {
			["Mercedes Atego Tractor Unit Truck Driver"] = 95,
			["MAN TGX Tractor Unit Truck Driver"] = 95,
			["Mercedes Actros Tractor Unit Truck Driver"] = 95,
			["Volvo FH16 Tractor Unit Truck Driver"] = 95,
			["Scania S730 Electric Tractor Unit Truck Driver"] = 100,
			["Mercedes Citaro Bus Driver"] = 95,
			["Mercedes Citaro Articulated Bus Driver"] = 95,
			["Mercedes Tourismo Bus Driver"] = 110,
			["Mercedes eCitaro Bus Driver"] = 110,
		},
	}

	local function schema(uuid, params, interval)
		return {path = {"1Xo", uuid}, kind = "RemoteEvent", params = params, minInterval = interval, status = "verified"}
	end

	local Schema = {
		Interact = schema("70bc0d6c-4552-4252-b2f0-3bff7274ee21", {
			{name = "instance", type = "Instance"},
			{name = "identifier", type = "string", values = {"BoE", "E1p", "n5m", "ZA6", "M4d", "QL0", "NQx", "prq"}},
			{name = "phase", type = "string", values = {"start", "stop", "cancel"}},
		}, 0.1),
		Punch = schema("7f5ec0ae-a8d7-43b4-806b-4ceb65d76132", {}, D.Punch.time),
		Equip = schema("22fdcbb1-a43a-48fa-8d43-a729a545bae7", {{name = "tool", type = "string", values = {D.RepairTool}}}, 1),
		Unequip = schema("4b85f9b9-3fc4-4ef2-a1bc-9c44a87e5f48", {}, 3),
		StartShift = schema("2754997a-6178-41d6-9c40-4015307f5bda", {{name = "department", type = "string", values = D.Departments}}, 332),
		EndShift = schema("cac30af1-3912-41e2-946f-a486f9229b1f", {}, 474),
		SkipTutorial = schema("5e6eedbd-866a-4a87-a57e-762f9be42b81", {}, 143),
		ClaimReward = schema("b468d304-ee35-45fb-9cdf-cc765e81e7db", {}, K.InvokeTimeout),
		SpawnVehicle = schema("aef6d6f9-e0e1-4639-8679-d9bbf603d38d", {{name = "vehicle", type = "string"}}, 3),
		Ignition = schema("e6b80867-acc9-49d8-bea7-8d0ff9a0ddfc", {{name = "vehicle", type = "Instance"}, {name = "on", type = "boolean"}}, 1),
	}

	local Signals = {
		SetData = "5ff8cd80-7a5c-45b4-8479-73105c6e28a1",
		UpdateData = "24b9181a-6758-47dc-b701-1a536c90db4a",
		TutorialData = "5919bd0d-6c01-4ba3-a384-2ccf44084436",
		Incident = "4c44112b-4dc6-48c8-88be-9b8b57b2790c",
		RemoveIncident = "93451623-32e9-4ec4-81b3-6ebf03da1ffc",
		Jobs = "6e5dd0a5-5a65-47c4-b647-0763ffb983c6",
		HideJobs = "b9f5d8f3-5f00-4152-9f23-0f696ed9cf43",
		ShiftData = "df08413d-78b9-489d-9c67-bcbd55fe54d0",
		Notify = "e65f00e1-ac9e-4c5f-8a83-26c87c4d03cb",
		BusStop = "e8051f7f-ae56-418e-9e8e-2d23f140c823",
	}

	local Remotes, lastFire = {}, {}
	local Refs = {toggles = {}, auto = {}, text = {}, driver = {}, driverMaster = nil}
	local Cache = {data = {}, tutorial = nil, incidents = {}, jobs = {}, jobsAt = 0, shift = nil, jobEnd = nil, spawnedName = nil, busStop = nil}
	local Store = nil
	local VehicleConfigs = nil
	local AcceptRemote = nil
	local acceptSeq = 0

	local function resolve(root, ...)
		for _, name in ipairs({...}) do
			root = root and root:FindFirstChild(name)
		end
		return root
	end

	local function fire(remote, ...)
		if remote:IsA("RemoteFunction") then
			local args = table.pack(...)
			local done, ok, result = false, false, nil
			task.spawn(function()
				ok, result = pcall(remote.InvokeServer, remote, table.unpack(args, 1, args.n))
				done = true
			end)
			local started = os.clock()
			while not done and os.clock() - started < K.InvokeTimeout do
				task.wait(0.05)
			end
			return done and ok, result
		end
		return pcall(remote.FireServer, remote, ...)
	end

	local function ready(key)
		return os.clock() - (lastFire[key] or -1e9) >= Schema[key].minInterval
	end

	local function gate(key, ...)
		local remote = Remotes[key]
		if Handle.Unloaded or not remote then
			return false, "missing"
		end
		if not ready(key) then
			return false, "rate"
		end
		lastFire[key] = os.clock()
		return fire(remote, ...)
	end

	local function fireWhenReady(key, alive, ...)
		while alive() and not ready(key) do
			task.wait(0.05)
		end
		if not alive() then
			return false, "cancel"
		end
		return gate(key, ...)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		gen[name] = (gen[name] or 0) + 1
		local mine = gen[name]
		task.spawn(function()
			while not Handle.Unloaded and gen[name] == mine do
				if isActive() then
					pcall(fn)
				end
				task.wait(intervalFn())
			end
		end)
	end

	local function always()
		return true
	end

	local function every(seconds)
		return function()
			return seconds
		end
	end

	local function getCharacter()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then
			return char, hum, root
		end
		return nil
	end

	local function pause(seconds, alive)
		local stop = os.clock() + seconds
		while os.clock() < stop and alive() do
			task.wait(math.min(0.1, math.max(0, stop - os.clock())))
		end
		return alive()
	end

	local function waitFor(seconds, alive, check)
		local stop = os.clock() + seconds
		while alive() do
			if check() then
				return true
			end
			if os.clock() >= stop then
				return false
			end
			task.wait(0.1)
		end
		return false
	end

	local function storeState()
		if Store then
			local ok, state = pcall(function()
				return Store:getState()
			end)
			if ok and state and state.playerData and state.playerData.isLoaded == true then
				return state
			end
		end
		return nil
	end

	local function playerData(key)
		local state = storeState()
		if state then
			return state.playerData[key]
		end
		return Cache.data[key]
	end

	local function tutorialData()
		local state = storeState()
		if state and state.tutorial then
			return state.tutorial.tutorialData
		end
		return Cache.tutorial
	end

	local function incidentList()
		local state = storeState()
		if state and type(state.incidents) == "table" then
			return state.incidents
		end
		return Cache.incidents
	end

	local function teamName()
		return LP.Team and LP.Team.Name or "None"
	end

	local function rankOf(team)
		local xp = playerData("xp")
		local value = type(xp) == "table" and xp[team]
		if type(value) ~= "number" then
			return 1
		end
		local rank = 1
		for index, need in ipairs(D.Rank.xp) do
			if value >= need then
				rank = index
			end
		end
		return rank
	end

	local function connectSignals(folder)
		local function on(name, fn)
			local remote = folder:FindFirstChild(Signals[name])
			if remote and remote:IsA("RemoteEvent") then
				Remotes[name] = remote
				track(remote.OnClientEvent:Connect(function(...)
					if not Handle.Unloaded then
						pcall(fn, ...)
					end
				end))
			end
		end
		on("SetData", function(data)
			if type(data) == "table" then
				Cache.data = table.clone(data)
			end
		end)
		on("UpdateData", function(key, value)
			if type(key) == "string" then
				Cache.data[key] = value
			end
		end)
		on("TutorialData", function(data)
			Cache.tutorial = data
		end)
		on("Incident", function(id, incident)
			if type(id) == "string" then
				Cache.incidents[id] = incident
			end
		end)
		on("RemoveIncident", function(id)
			if type(id) == "string" then
				Cache.incidents[id] = nil
			end
		end)
		on("Jobs", function(list)
			if type(list) == "table" then
				Cache.jobs = list
				Cache.jobsAt = os.clock()
				S.job.retries = 0
			end
		end)
		on("HideJobs", function()
			Cache.jobs = {}
		end)
		on("ShiftData", function(data)
			Cache.shift = data
		end)
		on("Notify", function(note, key)
			local title = type(note) == "table" and type(note.title) == "table" and note.title.key or nil
			if key == "pickupDelivery" or title == "notifications.delivery.started.title" then
				Cache.jobs = {}
			end
			if title == "notifications.delivery.aborted.title" then
				S.job.phase = "Idle"
				S.job.text = "Delivery aborted by the server"
			end
		end)
		on("BusStop", function(seat, name)
			local _, hum = getCharacter()
			if hum and seat and hum.SeatPart == seat then
				Cache.busStop = name
			end
		end)
	end

	local missingWarned, resolved = {}, false

	local function setupRemotes()
		local folder = ReplicatedStorage:WaitForChild("1Xo", 10)
		if folder and not Handle.Unloaded then
			for key, info in pairs(Schema) do
				local remote = folder:WaitForChild(info.path[2], 2)
				if remote and remote:IsA(info.kind) then
					Remotes[key] = remote
				end
			end
			connectSignals(folder)
		end
		local namespace = ReplicatedStorage:WaitForChild("4qz", 5)
		local accept = namespace and namespace:WaitForChild("8ba10c18-770a-4dcf-a76a-5488370fe50c", 2)
		if accept and accept:IsA("RemoteEvent") then
			AcceptRemote = accept
		end
		local found, missing, names = 0, 0, {}
		local function count(key)
			if Remotes[key] then
				found = found + 1
			else
				missing = missing + 1
				if #names < 3 then
					names[#names + 1] = key
				end
			end
		end
		for key in pairs(Schema) do
			count(key)
		end
		for key in pairs(Signals) do
			count(key)
		end
		resolved = true
		local extra = #names > 0 and " (" .. table.concat(names, ", ") .. ")" or ""
		notify("Emergency Hamburg", "Remotes found: " .. found .. ", missing: " .. missing .. extra)
		local module = resolve(LP, "PlayerScripts", "Code", "producer")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" then
				Store = result.producer
			end
		end
		local configs = resolve(ReplicatedStorage, "Code", "vehicles", "configs")
		if configs and configs:IsA("ModuleScript") then
			local ok, result = pcall(require, configs)
			if ok and type(result) == "table" and type(result.VehicleConfigurations) == "table" then
				VehicleConfigs = result.VehicleConfigurations
			end
		end
	end

	local function has(...)
		for _, key in ipairs({...}) do
			if not resolved then
				return false
			elseif not Remotes[key] then
				if not missingWarned[key] then
					missingWarned[key] = true
					notify("Emergency Hamburg", "Missing remote: " .. key)
				end
				return false
			end
		end
		return true
	end

	local Chain = {Tutorial = true, PickCash = true, Shift = true, Lights = true, Crossings = true}
	local DriverChain = {DriverShift = true, TakeVehicle = true, AcceptJob = true, DriveJob = true, FinishJob = true}
	local Movers = {"PickCash", "Shift", "Lights", "Crossings", "CollectLoot", "RobRegisters"}

	local function isEnabled(name)
		return S.flags[name] == true or (S.flags.Master == true and Chain[name] == true)
	end

	local function movingEnabled()
		local data = tutorialData()
		if type(data) == "table" and data.status == "active" and data.type == "criminal" and isEnabled("Tutorial") and not S.paused.Tutorial then
			return true
		end
		for _, name in ipairs(Movers) do
			if isEnabled(name) and not S.paused[name] then
				return true
			end
		end
		return false
	end

	local function positionOf(inst)
		if not inst then
			return nil
		end
		local display = inst:FindFirstChild("DisplayPosition")
		if display and display:IsA("Attachment") then
			return display.WorldPosition
		end
		if inst:IsA("BasePart") then
			return inst.Position
		end
		if inst:IsA("Model") then
			return inst:GetPivot().Position
		end
		if inst:IsA("Attachment") then
			return inst.WorldPosition
		end
		if inst:IsA("CFrameValue") then
			return inst.Value.Position
		end
		local part = inst:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position or nil
	end

	local function stream(position)
		pcall(function()
			LP:RequestStreamAroundAsync(position, 5)
		end)
	end

	local function rootHeight()
		local char, hum, root = getCharacter()
		if not char then
			return 3
		end
		if hum.RigType == Enum.HumanoidRigType.R15 then
			return hum.HipHeight + root.Size.Y / 2
		end
		local leg = char:FindFirstChild("Left Leg")
		return (leg and leg.Size.Y or 2) + root.Size.Y / 2
	end

	local function raycast(origin, direction)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {LP.Character}
		return workspace:Raycast(origin, direction, params)
	end

	local function groundPoint(position)
		local hit = raycast(position + Vector3.new(0, 4, 0), Vector3.new(0, -100, 0))
		return (hit and hit.Position or position) + Vector3.new(0, rootHeight(), 0)
	end

	local function standPoint(position, reach)
		local _, _, root = getCharacter()
		if not root then
			return nil
		end
		local height = rootHeight()
		local flat = Vector3.new(root.Position.X - position.X, 0, root.Position.Z - position.Z)
		local base = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, 1)
		for i = 0, 7 do
			local dir = CFrame.Angles(0, math.rad(i * 45), 0):VectorToWorldSpace(base)
			local hit = raycast(position + dir * reach + Vector3.new(0, 1, 0), Vector3.new(0, -20, 0))
			if hit and hit.Normal.Y > 0.6 then
				local point = hit.Position + Vector3.new(0, height, 0)
				if (point - position).Magnitude <= D.InteractRange - 0.5 then
					return point
				end
			end
		end
		return position + base * reach
	end

	local Move = {ticket = 0, tween = nil, walking = false, delayEnd = 0, goal = nil}

	do
		local function dropTween()
			local tween = Move.tween
			Move.tween = nil
			if tween then
				pcall(function()
					tween:Cancel()
					tween:Destroy()
				end)
			end
		end

		function Move.stop()
			Move.ticket = Move.ticket + 1
			Move.goal = nil
			dropTween()
			if Move.walking then
				Move.walking = false
				local _, hum, root = getCharacter()
				if hum then
					hum:MoveTo(root.Position)
				end
			end
		end

		function Move.face(position)
			local _, hum, root = getCharacter()
			if root and not hum.SeatPart then
				local from = Move.goal and Move.goal.Position or root.Position
				local target = Vector3.new(position.X, from.Y, position.Z)
				if (target - from).Magnitude > 0.1 then
					local facing = CFrame.lookAt(from, target)
					if Move.goal then
						Move.goal = facing
					end
					root.CFrame = facing
				end
			end
		end

		local function settle(root, live)
			root.AssemblyLinearVelocity = Vector3.zero
			if pause(K.PostMoveDelay, live) then
				Move.delayEnd = os.clock()
				return true
			end
			return false
		end

		local function teleport(hum, root, target, live)
			local started = os.clock()
			local calm, pulled = started, false
			Move.goal = CFrame.new(target) * root.CFrame.Rotation
			task.spawn(function()
				while live() and Move.goal and not hum.SeatPart do
					root.CFrame = Move.goal
					root.AssemblyLinearVelocity = Vector3.zero
					task.wait()
					if Move.goal and (root.Position - Move.goal.Position).Magnitude > 4 then
						calm, pulled = os.clock(), true
					end
				end
			end)
			while live() and os.clock() - calm < K.PostMoveDelay and os.clock() - started < S.num.Timeout do
				task.wait(0.05)
			end
			local held = live() and os.clock() - calm >= K.PostMoveDelay
			if held then
				Move.delayEnd = os.clock()
			else
				Move.goal = nil
			end
			if pulled then
				S.blocked = (not held and live()) and "Teleport failed" or "None"
			end
			return held
		end

		local function glide(hum, root, target, live)
			local used, finish
			local function start()
				dropTween()
				used = math.max(1, hum.WalkSpeed)
				local duration = (target - root.Position).Magnitude / (used * S.num.TweenMult)
				Move.tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(target) * root.CFrame.Rotation})
				Move.tween:Play()
				finish = os.clock() + duration
			end
			start()
			local recheck = os.clock() + 1
			while live() and os.clock() < finish do
				task.wait(0.05)
				if recheck and os.clock() >= recheck and live() then
					recheck = nil
					if math.abs(math.max(1, hum.WalkSpeed) - used) > 0.5 then
						start()
					end
				end
			end
			dropTween()
			if live() then
				root.CFrame = CFrame.new(target) * root.CFrame.Rotation
				return settle(root, live)
			end
			return false
		end

		local function stride(hum, root, point, tolerance, live, deadline)
			local issued, reached, done = -1e9, false, false
			local conn = hum.MoveToFinished:Connect(function(ok)
				reached = reached or ok
			end)
			while not done and live() and os.clock() < deadline do
				local delta = root.Position - point
				local near = Vector3.new(delta.X, 0, delta.Z).Magnitude <= tolerance and math.abs(delta.Y) <= 6
				if near or reached then
					done = true
				else
					if os.clock() - issued >= 1.5 then
						issued = os.clock()
						hum:MoveTo(point)
					end
					task.wait(0.1)
				end
			end
			conn:Disconnect()
			return done
		end

		local function walk(hum, root, target, live)
			local deadline = os.clock() + S.num.Timeout
			local route = {{target, false}}
			if S.opt.Path then
				local ok, path = pcall(function()
					local built = PathfindingService:CreatePath({AgentCanJump = true})
					built:ComputeAsync(root.Position, target)
					return built
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					route = {}
					for _, point in ipairs(path:GetWaypoints()) do
						route[#route + 1] = {point.Position, point.Action == Enum.PathWaypointAction.Jump}
					end
					route[#route + 1] = {target, false}
				end
			end
			Move.walking = true
			local done = true
			for i, point in ipairs(route) do
				if done and live() then
					if point[2] then
						hum.Jump = true
					end
					done = stride(hum, root, point[1], i == #route and S.num.Arrive or 3, live, deadline)
				end
			end
			Move.walking = false
			return done and live()
		end

		function Move.to(position, options)
			local alive = options.alive
			local char, hum, root = getCharacter()
			local arrived = false
			if char and alive() then
				if hum.SeatPart then
					S.blocked = "Leave your seat first"
				else
					Move.stop()
					local ticket = Move.ticket
					local function live()
						return alive() and Move.ticket == ticket and LP.Character == char and hum.Health > 0
					end
					local method = S.sel.Method
					stream(position)
					if live() then
						if method == "Click To Move" then
							arrived = walk(hum, root, position, live)
							if not arrived and live() then
								hum:MoveTo(root.Position)
								arrived = glide(hum, root, position, live)
							end
						elseif method == "Tween" then
							arrived = glide(hum, root, position, live)
						else
							arrived = teleport(hum, root, position, live)
						end
					end
				end
			end
			return arrived
		end
	end

	local Marker = {part = nil, ticket = 0}

	function Marker.show(position)
		Marker.ticket = Marker.ticket + 1
		if S.opt.Marker and not Handle.Unloaded then
			local part = Marker.part
			if not part then
				part = Instance.new("Part")
				part.Name = "EHMarker"
				part.Shape = Enum.PartType.Ball
				part.Size = Vector3.new(1.5, 1.5, 1.5)
				part.Material = Enum.Material.Neon
				part.Color = Color3.fromRGB(0, 200, 255)
				part.Anchored = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				Marker.part = part
				onCleanup(function()
					part:Destroy()
				end)
			end
			part.Position = position
			part.Parent = workspace
		end
		return Marker.ticket
	end

	function Marker.hide(ticket)
		if Marker.part and (not ticket or ticket == Marker.ticket) then
			Marker.part.Parent = nil
		end
	end

	-- Vehicle driving: moves the whole vehicle (body, wheels, seat and a coupled trailer)
	-- along a path at the vehicle's own maximum speed. With No Clip on, the vehicle
	-- flies in a straight line at a fixed height; with it off, the path follows the
	-- ground height (route Y) and collisions stay enabled.
	local Drive = {ticket = 0, running = false, speed = 0, left = 0, route = nil, warned = false}
	local Rig = {vehicle = nil, root = nil, list = {}, lift = 3, collide = {}}
	local GroundRay = RaycastParams.new()
	GroundRay.FilterType = Enum.RaycastFilterType.Exclude
	GroundRay.RespectCanCollide = true
	GroundRay.IgnoreWater = true

	local function seatedVehicle()
		local _, hum = getCharacter()
		local seat = hum and hum.SeatPart
		if seat and seat.Name == "DriveSeat" and seat.Parent and seat.Parent:IsA("Model") then
			return seat.Parent
		end
		return nil
	end

	local function ownedVehicle()
		local folder = workspace:FindFirstChild("Vehicles")
		local mine = folder and folder:FindFirstChild(LP.Name)
		if mine and mine:IsA("Model") and mine:FindFirstChild("DriveSeat") then
			return mine
		end
		return nil
	end

	local function vehicleRoot(vehicle)
		if not vehicle then
			return nil
		end
		local body = vehicle:FindFirstChild("Body")
		local root = body and body:FindFirstChild("Main")
		root = root or vehicle:FindFirstChild("Main") or vehicle.PrimaryPart or vehicle:FindFirstChild("DriveSeat")
		if root and root:IsA("BasePart") then
			return root
		end
		return vehicle:FindFirstChildWhichIsA("BasePart")
	end

	local function hasTrailer(vehicle)
		for _, child in ipairs(vehicle:GetChildren()) do
			if child.Name == "Trailer" or child:HasTag("Trailer") then
				return true
			end
		end
		return false
	end

	local function captureRig(vehicle)
		local root = vehicleRoot(vehicle)
		if not root then
			return false
		end
		local list, seen, wheels, bottom = {}, {}, {}, nil
		for _, inst in ipairs(vehicle:GetDescendants()) do
			if inst.Name == "Wheels" and inst:IsA("Model") then
				wheels[#wheels + 1] = inst
			end
		end
		for _, part in ipairs(vehicle:GetDescendants()) do
			if part:IsA("BasePart") then
				local assembly = part.AssemblyRootPart or part
				if assembly:IsA("BasePart") and not seen[assembly] then
					seen[assembly] = true
					list[#list + 1] = {assembly, root.CFrame:ToObjectSpace(assembly.CFrame)}
				end
				for _, wheelModel in ipairs(wheels) do
					if part:IsDescendantOf(wheelModel) then
						local low = part.Position.Y - part.Size.Y / 2
						if not bottom or low < bottom then
							bottom = low
						end
					end
				end
			end
		end
		Rig.vehicle, Rig.root, Rig.list = vehicle, root, list
		Rig.lift = bottom and math.max(1, root.Position.Y - bottom) or 3
		return true
	end

	local function applyRig(cf)
		for _, entry in ipairs(Rig.list) do
			entry[1].CFrame = cf * entry[2]
		end
	end

	local function setNoclip(on)
		local parts = {}
		if Rig.vehicle and Rig.vehicle.Parent then
			for _, part in ipairs(Rig.vehicle:GetDescendants()) do
				if part:IsA("BasePart") then
					parts[#parts + 1] = part
				end
			end
		end
		if LP.Character then
			for _, part in ipairs(LP.Character:GetDescendants()) do
				if part:IsA("BasePart") then
					parts[#parts + 1] = part
				end
			end
		end
		if on then
			for _, part in ipairs(parts) do
				if Rig.collide[part] == nil then
					Rig.collide[part] = part.CanCollide
				end
				part.CanCollide = false
			end
		else
			for part, value in pairs(Rig.collide) do
				pcall(function()
					part.CanCollide = value
				end)
			end
			table.clear(Rig.collide)
		end
	end

	local function groundAt(x, z, fromY)
		local exclude = {}
		local folder = workspace:FindFirstChild("Vehicles")
		if folder then
			exclude[#exclude + 1] = folder
		end
		if LP.Character then
			exclude[#exclude + 1] = LP.Character
		end
		GroundRay.FilterDescendantsInstances = exclude
		-- a low cast first so bridges above the road are ignored; a high cast
		-- only when the low one starts inside a slope or over a gap
		local hit = workspace:Raycast(Vector3.new(x, fromY + 8, z), Vector3.new(0, -140, 0), GroundRay)
		if not hit then
			hit = workspace:Raycast(Vector3.new(x, fromY + 60, z), Vector3.new(0, -200, 0), GroundRay)
		end
		return hit and hit.Position.Y or nil
	end

	local function vehicleSpeed()
		local name = Cache.spawnedName or LP:GetAttribute("VehicleConfig")
		local config = VehicleConfigs and name and VehicleConfigs[name]
		local speed = config and config.maxSpeed
		if type(speed) ~= "number" then
			speed = D.Speeds[name]
		end
		if type(speed) ~= "number" then
			speed = 95
		end
		return speed
	end

	local function makePath(points)
		local path = {points = points, at = {[1] = 0}, total = 0, slow = {}}
		for i = 2, #points do
			path.total = path.total + (points[i] - points[i - 1]).Magnitude
			path.at[i] = path.total
		end
		-- speed factor at each corner: 1 on a straight, down to 0.3 at 90 degrees
		for i = 2, #points - 1 do
			local a, b = points[i] - points[i - 1], points[i + 1] - points[i]
			local flatA, flatB = Vector3.new(a.X, 0, a.Z), Vector3.new(b.X, 0, b.Z)
			if flatA.Magnitude > 0.01 and flatB.Magnitude > 0.01 then
				local turn = math.acos(math.clamp(flatA.Unit:Dot(flatB.Unit), -1, 1))
				path.slow[i] = 1 - 0.7 * math.clamp(turn / (math.pi / 2), 0, 1)
			end
		end
		return path
	end

	local function pathPoint(path, distance)
		local points, at = path.points, path.at
		if distance <= 0 then
			return points[1]
		end
		if distance >= path.total then
			return points[#points]
		end
		local low, high = 1, #at
		while low < high do
			local mid = math.floor((low + high + 1) / 2)
			if at[mid] <= distance then
				low = mid
			else
				high = mid - 1
			end
		end
		local i = low
		local segment = at[i + 1] - at[i]
		local alpha = segment > 0 and (distance - at[i]) / segment or 0
		return points[i]:Lerp(points[i + 1], alpha)
	end

	local function wrapAngle(angle)
		return math.atan2(math.sin(angle), math.cos(angle))
	end

	-- Game road graph ("Route Map"). The game's own navigation draws its route by
	-- searching the road pieces in workspace.Roads.Modules (the server also sends
	-- that list to the client). The same search is done here so a vehicle can
	-- drive along the drawn route instead of heading straight for the target.
	local RoadRemote = "39fcf235-28d5-482f-99e8-13293ace2548"
	local JoinDistance = 5
	local TypeCost = {small = 2.5, large = 0.7}
	local Roads = {pieces = nil, nodes = nil, byPiece = nil, graph = nil, source = "none", failedAt = 0, seq = 0}

	local function leavesThrough(link)
		local connection, joined = link.connection, link.joined
		if connection.flow == "in" then
			return false
		end
		return joined.flow ~= "out"
	end

	local function entersThrough(link)
		local connection, joined = link.connection, link.joined
		if connection.flow == "out" then
			return false
		end
		return joined.flow ~= "in"
	end

	local function flatDistance(a, b)
		local dx, dz = a.X - b.X, a.Z - b.Z
		return math.sqrt(dx * dx + dz * dz)
	end

	local function readLocalPieces()
		-- Mirrors the game's roadNetwork.readRoadPieces from the streamed-in
		-- road models, without the curve lane points.
		local folder = workspace:FindFirstChild("Roads")
		local modules = folder and folder:FindFirstChild("Modules")
		if not modules then
			return nil
		end
		local pieces = {}
		for _, model in ipairs(modules:GetChildren()) do
			if model:IsA("PVInstance") then
				local attachments = {}
				for _, inst in ipairs(model:GetDescendants()) do
					if inst:IsA("Attachment") and inst.Parent and inst.Parent.Name == "Road" then
						attachments[#attachments + 1] = inst
					end
				end
				if #attachments > 0 then
					local piece = {name = model.Name, position = model:GetPivot().Position, type = model:GetAttribute("RoadType"), roundabout = model:GetAttribute("Roundabout") == true or nil, connections = {}}
					pieces[#pieces + 1] = piece
					local centre
					if piece.roundabout then
						centre = Vector3.new()
						for _, attachment in ipairs(attachments) do
							centre = centre + attachment.WorldPosition
						end
						centre = centre / #attachments
					end
					for _, attachment in ipairs(attachments) do
						local world = attachment.WorldPosition
						local direction
						if centre then
							direction = (world - centre).Unit
						end
						piece.connections[#piece.connections + 1] = {piece = piece, position = world, flow = attachment:GetAttribute("Flow"), direction = direction}
					end
				end
			end
		end
		return #pieces > 0 and pieces or nil
	end

	local function buildNavigation(pieces)
		-- Joins: connections of different pieces that touch each other. Searched
		-- through 5-stud cells like the game does it.
		local cells, order = {}, {}
		for index, piece in ipairs(pieces) do
			order[piece] = index
			for _, connection in ipairs(piece.connections) do
				local p = connection.position
				local key = math.floor(p.X / JoinDistance) .. "," .. math.floor(p.Y / JoinDistance) .. "," .. math.floor(p.Z / JoinDistance)
				local cell = cells[key] or {}
				cell[#cell + 1] = {connection, piece}
				cells[key] = cell
			end
		end
		local nodes, byPiece, graph = {}, {}, {}
		for _, piece in ipairs(pieces) do
			local links = {}
			for _, connection in ipairs(piece.connections) do
				local p = connection.position
				local cx, cy, cz = math.floor(p.X / JoinDistance), math.floor(p.Y / JoinDistance), math.floor(p.Z / JoinDistance)
				local found = {}
				for dx = -1, 1 do
					for dy = -1, 1 do
						for dz = -1, 1 do
							local cell = cells[(cx + dx) .. "," .. (cy + dy) .. "," .. (cz + dz)]
							if cell then
								for _, entry in ipairs(cell) do
									local other, otherPiece = entry[1], entry[2]
									if otherPiece ~= piece and (other.position - p).Magnitude <= JoinDistance then
										found[#found + 1] = {connection = connection, piece = otherPiece, joined = other}
									end
								end
							end
						end
					end
				end
				table.sort(found, function(a, b)
					return (order[a.piece] or 0) < (order[b.piece] or 0)
				end)
				for _, link in ipairs(found) do
					links[#links + 1] = link
				end
			end
			local centre
			if piece.roundabout and #piece.connections > 0 then
				centre = Vector3.new()
				for _, connection in ipairs(piece.connections) do
					centre = centre + connection.position
				end
				centre = centre / #piece.connections
			end
			local node = {piece = piece, connections = links, roundaboutCentre = centre}
			nodes[#nodes + 1] = node
			byPiece[piece] = node
		end
		-- Edges follow the one-way Flow attributes of both joined connections.
		local multipliers = {small = 2.5, large = 0.7}
		for _, node in ipairs(nodes) do
			local edges = {}
			for _, link in ipairs(node.connections) do
				if leavesThrough(link) then
					edges[link.piece] = flatDistance(node.piece.position, link.piece.position) * (multipliers[node.piece.type] or 1)
				end
			end
			graph[node.piece] = edges
		end
		Roads.nodes, Roads.byPiece, Roads.graph = nodes, byPiece, graph
	end

	local function requestPieces()
		local namespace = ReplicatedStorage:FindFirstChild("4qz")
		local remote = namespace and namespace:FindFirstChild(RoadRemote)
		if not (remote and remote:IsA("RemoteEvent")) or Handle.Unloaded then
			return nil
		end
		Roads.seq = Roads.seq + 1
		local requestId = 60000 + Roads.seq
		local answered, result = false, nil
		local conn = remote.OnClientEvent:Connect(function(rid, processed, data)
			if rid == requestId then
				answered = true
				if processed ~= false then
					result = data
				end
			end
		end)
		local ok = pcall(remote.FireServer, remote, requestId)
		if not ok then
			conn:Disconnect()
			return nil
		end
		local stop = os.clock() + K.InvokeTimeout
		while not answered and os.clock() < stop and not Handle.Unloaded do
			task.wait(0.05)
		end
		conn:Disconnect()
		return result
	end

	function Roads.ensure()
		if Roads.pieces then
			return true
		end
		if Roads.failedAt > 0 and os.clock() - Roads.failedAt < 60 then
			return false
		end
		local function usable(list)
			-- keep only complete pieces (position and connections)
			local kept = {}
			if type(list) == "table" then
				for _, piece in ipairs(list) do
					if type(piece) == "table" and typeof(piece.position) == "Vector3" and type(piece.connections) == "table" then
						kept[#kept + 1] = piece
					end
				end
			end
			return kept
		end
		local pieces = usable(requestPieces())
		local source = "server"
		if #pieces == 0 then
			local ok, streamed = pcall(readLocalPieces)
			pieces = usable(ok and streamed or nil)
			source = "workspace"
		end
		local built = false
		if #pieces > 0 then
			local ok, err = pcall(buildNavigation, pieces)
			built = ok
			if ok then
				Roads.pieces, Roads.source = pieces, source
			else
				warn("Emergency Hamburg: road graph failed: " .. tostring(err))
			end
		end
		if not built then
			Roads.source, Roads.failedAt = "none", os.clock()
		end
		return built
	end

	function Roads.nearest(position)
		local best, bestDistance = nil, math.huge
		for _, node in ipairs(Roads.nodes) do
			local p = node.piece.position
			local dy = (p.Y - position.Y) * 10
			local dx, dz = p.X - position.X, p.Z - position.Z
			local distance = dx * dx + dy * dy + dz * dz
			if distance < bestDistance then
				best, bestDistance = node, distance
			end
		end
		return best
	end

	local function findPath(start, goal)
		if start == goal then
			return nil
		end
		local graph = Roads.graph
		local open, came, cost, score = {[start] = true}, {}, {[start] = 0}, {}
		local function heuristic(node)
			return (node.position - goal.position).Magnitude * TypeCost.large
		end
		score[start] = heuristic(start)
		while true do
			local current, best = nil, math.huge
			for node in pairs(open) do
				if score[node] < best then
					current, best = node, score[node]
				end
			end
			if not current then
				return nil
			end
			if current == goal then
				local elements = {goal}
				local previous = came[goal]
				while previous do
					elements[#elements + 1] = previous
					previous = came[previous]
				end
				local ordered = {}
				for i = #elements, 1, -1 do
					ordered[#ordered + 1] = elements[i]
				end
				return {distance = cost[goal], elements = ordered}
			end
			open[current] = nil
			local edges = graph[current]
			if edges then
				for neighbour, weight in pairs(edges) do
					local tentative = cost[current] + weight
					if tentative < (cost[neighbour] or math.huge) then
						came[neighbour] = current
						cost[neighbour] = tentative
						score[neighbour] = tentative + heuristic(neighbour)
						open[neighbour] = true
					end
				end
			end
		end
	end

	local function nearestEnd(connections, exclude, position)
		local best
		for _, connection in ipairs(connections) do
			if connection ~= exclude and (not best or (connection.position - position).Magnitude < (best.position - position).Magnitude) then
				best = connection
			end
		end
		return best
	end

	local function routeStep(node, previous, next, startPos, finishPos)
		local entry, exit
		for _, link in ipairs(node.connections) do
			if link.piece == previous and entersThrough(link) then
				entry = link.connection
			end
		end
		for _, link in ipairs(node.connections) do
			if link.piece == next and leavesThrough(link) then
				exit = link.connection
			end
		end
		-- the first and last piece are entered and left at the ends nearest to
		-- the vehicle and the target (dead ends included, unlike the map line)
		if not previous then
			entry = nearestEnd(node.piece.connections, exit, startPos)
		end
		if not next then
			exit = nearestEnd(node.piece.connections, entry, finishPos)
		end
		if not (entry and exit) then
			return nil
		end
		return {piece = node.piece, entry = entry, exit = exit, roundaboutCentre = node.roundaboutCentre}
	end

	local function addArc(points, centre, entry, exit, incoming)
		-- Around a roundabout: an arc inside the ring instead of a line through
		-- the island. The way around is the one that keeps the travel direction.
		local a0 = math.atan2(entry.Z - centre.Z, entry.X - centre.X)
		local a1 = math.atan2(exit.Z - centre.Z, exit.X - centre.X)
		local radius = math.min(flatDistance(entry, centre), flatDistance(exit, centre))
		if radius < 4 then
			return
		end
		local laneRadius = math.max(radius - 10, radius * 0.6)
		-- traffic keeps to the right: enter the ring turning right, not left
		local tangent = Vector3.new(-math.sin(a0), 0, math.cos(a0))
		local direction = 1
		if incoming then
			local right = Vector3.new(-incoming.Z, 0, incoming.X)
			if right.Magnitude < 0.01 or tangent:Dot(right) < 0 then
				direction = -1
			end
		end
		local sweep = ((a1 - a0) * direction) % (2 * math.pi)
		if sweep < 0.001 then
			sweep = 2 * math.pi
		end
		local count = math.max(2, math.ceil(sweep / math.min(0.35, 6 / laneRadius)))
		for i = 1, count - 1 do
			local angle = a0 + direction * sweep * (i / count)
			points[#points + 1] = {Vector3.new(centre.X + math.cos(angle) * laneRadius, entry.Y, centre.Z + math.sin(angle) * laneRadius), true}
		end
	end

	local function nearestIndex(list, position, first, last)
		local best = first
		for i = first + 1, last do
			if (list[i] - position).Magnitude < (list[best] - position).Magnitude then
				best = i
			end
		end
		return best
	end

	local function stepPoints(step, points, approach, startPos, finishPos)
		local piece, entry, exit = step.piece, step.entry, step.exit
		local first, last = startPos ~= nil, finishPos ~= nil
		local lane = type(piece.lane) == "table" and #piece.lane > 1 and piece.lane or nil
		if step.roundaboutCentre then
			points[#points + 1] = {entry.position, false}
			addArc(points, step.roundaboutCentre, entry.position, exit.position, approach)
		elseif lane then
			-- curve lane points run from the piece's first connection to its far end
			local forward = piece.connections[1] == entry
			local ordered = {}
			for i = 1, #lane do
				ordered[i] = lane[forward and i or #lane - i + 1]
			end
			-- join the curve at the point nearest to where the vehicle is and
			-- leave it at the point nearest to the target
			local fromIndex = first and nearestIndex(ordered, startPos, 1, #ordered) or 1
			local toIndex = last and nearestIndex(ordered, finishPos, fromIndex, #ordered + 1) or #ordered
			if not first or fromIndex > 1 then
				points[#points + 1] = {entry.position, false}
			end
			for i = fromIndex, toIndex do
				points[#points + 1] = {ordered[i], false}
			end
		else
			-- already on the first piece: no need to drive to its entry first
			if not first then
				points[#points + 1] = {entry.position, false}
			end
		end
		points[#points + 1] = {exit.position, false}
	end

	function Roads.route(from, to)
		if not Roads.pieces then
			return nil, "loading"
		end
		local start, finish = Roads.nearest(from), Roads.nearest(to)
		if not start or not finish then
			return nil, "noroad"
		end
		local raw, count = {{from, true}}, 0
		if start.piece ~= finish.piece then
			local path = findPath(start.piece, finish.piece)
			if not path then
				return nil, "nopath"
			end
			local steps = {}
			for i, piece in ipairs(path.elements) do
				local step = routeStep(Roads.byPiece[piece], path.elements[i - 1], path.elements[i + 1], from, to)
				if step then
					steps[#steps + 1] = step
				end
			end
			for index, step in ipairs(steps) do
				local approach = step.entry.position - raw[#raw][1]
				stepPoints(step, raw, Vector3.new(approach.X, 0, approach.Z), index == 1 and from or nil, index == #steps and to or nil)
				count = count + 1
			end
		end
		raw[#raw + 1] = {to, true}
		-- drop near-duplicate points, then keep to the right lane like the
		-- game's route line (5 studs right of the road centre)
		local points, lane = {}, S.num.Lane
		local lastRaw = nil
		for i, entry in ipairs(raw) do
			local position = entry[1]
			if not lastRaw or flatDistance(lastRaw, position) > 1.5 or math.abs(lastRaw.Y - position.Y) > 3 then
				lastRaw = position
				local previous, following = raw[i - 1], raw[i + 1]
				local dirA = previous and (position - previous[1]) or nil
				local dirB = following and (following[1] - position) or nil
				local dir = dirA or dirB
				local dx, dz = 0, 0
				if dirA and dirB then
					dx, dz = dirA.X + dirB.X, dirA.Z + dirB.Z
				elseif dir then
					dx, dz = dir.X, dir.Z
				end
				local length = math.sqrt(dx * dx + dz * dz)
				-- no offset right next to the start or the target, so the way
				-- onto and off the route stays straight
				local besideEnd = (previous and previous[2] and flatDistance(previous[1], position) < 12) or (following and following[2] and flatDistance(following[1], position) < 12)
				if not entry[2] and not besideEnd and length > 0.01 and i > 1 and i < #raw then
					position = Vector3.new(position.X - dz / length * lane, position.Y, position.Z + dx / length * lane)
				end
				points[#points + 1] = {position = position, inLane = entry[2]}
			end
		end
		return {points = points, pieces = count, source = Roads.source}
	end

	local function buildPath(from, target, hover, route)
		local lift = Rig.lift
		local targetGround = groundAt(target.X, target.Z, target.Y)
		local finalY = (targetGround or target.Y - lift) + lift + 0.75
		local top = math.max(from.Y, finalY) + S.num.Hover
		local samples = {}
		if route then
			-- the drawn road route: every point between the start and the target
			for i = 2, #route.points - 1 do
				samples[#samples + 1] = route.points[i].position
			end
		elseif not hover then
			local flat = Vector3.new(target.X - from.X, 0, target.Z - from.Z)
			local length = flat.Magnitude
			if S.sel.Route == "Pathfinding" and length > 50 then
				local ok, path = pcall(function()
					local built = PathfindingService:CreatePath({AgentRadius = 3, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 12})
					built:ComputeAsync(from, target)
					return built
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					for _, waypoint in ipairs(path:GetWaypoints()) do
						samples[#samples + 1] = Vector3.new(waypoint.Position.X, 0, waypoint.Position.Z)
					end
				end
			end
			if #samples == 0 then
				local count = math.max(1, math.ceil(length / 14))
				for i = 1, count do
					local alpha = i / count
					samples[#samples + 1] = Vector3.new(from.X + flat.X * alpha, 0, from.Z + flat.Z * alpha)
				end
			end
		end
		if hover then
			-- flying: rise, travel at the hover height (along the route if there
			-- is one), then descend onto the target
			local points = {from, Vector3.new(from.X, top, from.Z)}
			for _, sample in ipairs(samples) do
				points[#points + 1] = Vector3.new(sample.X, top, sample.Z)
			end
			points[#points + 1] = Vector3.new(target.X, top, target.Z)
			points[#points + 1] = Vector3.new(target.X, finalY, target.Z)
			return makePath(points)
		end
		local points = {from}
		local previous = from
		local groundY = from.Y - lift
		for _, sample in ipairs(samples) do
			-- route points already sit at the road height, so the cast starts there
			local hit = groundAt(sample.X, sample.Z, route and sample.Y or groundY)
			if hit then
				groundY = hit
			end
			local y = groundY + lift + 0.75
			local run = (Vector3.new(sample.X, 0, sample.Z) - Vector3.new(previous.X, 0, previous.Z)).Magnitude
			local limit = math.max(1.5, run * 0.45)
			y = previous.Y + math.clamp(y - previous.Y, -limit, limit)
			previous = Vector3.new(sample.X, y, sample.Z)
			if (previous - points[#points]).Magnitude > 2 then
				points[#points + 1] = previous
			end
		end
		local last = Vector3.new(target.X, finalY, target.Z)
		if (last - points[#points]).Magnitude > 0.5 then
			points[#points + 1] = last
		else
			points[#points] = last
		end
		return makePath(points)
	end

	function Drive.stop()
		Drive.ticket = Drive.ticket + 1
		Drive.running = false
		Drive.speed, Drive.left = 0, 0
		setNoclip(false)
	end

	function Drive.release()
		Drive.stop()
		Rig.vehicle, Rig.root, Rig.list = nil, nil, {}
	end

	function Drive.nudge(delta)
		if Rig.root and Rig.root.Parent then
			applyRig(Rig.root.CFrame + delta)
		end
	end

	function Drive.to(target, options)
		local alive = options.alive
		local vehicle = seatedVehicle()
		local root = vehicleRoot(vehicle)
		if not root then
			return "noseat"
		end
		Drive.stop()
		local ticket = Drive.ticket
		local function live()
			return alive() and Drive.ticket == ticket and not Handle.Unloaded and seatedVehicle() == vehicle
		end
		if not live() then
			return "cancelled"
		end
		if not captureRig(vehicle) then
			return "noroot"
		end
		local hover = S.flags.NoClip == true
		setNoclip(hover)
		local route, reason = nil, nil
		if S.flags.RouteMap then
			if Roads.ensure() and live() then
				route, reason = Roads.route(root.Position, target)
			else
				reason = "road graph unavailable"
			end
			if route then
				Drive.route = string.format("%d road pieces, graph from %s", route.pieces, route.source)
			else
				Drive.route = "no route (" .. tostring(reason) .. "), driving directly"
				if reason ~= "loading" and not Drive.warned then
					Drive.warned = true
					notify("Route Map", "Route Map Vehicle: " .. Drive.route)
				end
			end
		else
			Drive.route = nil
		end
		local path = buildPath(root.Position, target, hover, route)
		local topSpeed = vehicleSpeed() * (S.num.DriveMult / 100)
		local travelled, yaw, pitch = 0, math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z), 0
		local finalYaw
		if options.final then
			local _, ry = options.final:ToOrientation()
			finalYaw = ry
		end
		local lastStream = 0
		Drive.running = true
		local conn
		conn = RunService.Heartbeat:Connect(function(dt)
			if not live() then
				Drive.running = false
				return
			end
			local remaining = path.total - travelled
			local pos
			if remaining <= 0.05 then
				pos = pathPoint(path, path.total)
				if finalYaw then
					local diff = wrapAngle(finalYaw - yaw)
					if math.abs(diff) < 0.02 then
						Drive.running = false
						return
					end
					yaw = yaw + math.clamp(diff, -1.6 * dt, 1.6 * dt)
				else
					Drive.running = false
					return
				end
				pitch = 0
				applyRig(CFrame.new(pos) * CFrame.Angles(0, yaw, 0))
				return
			end
			local speed = topSpeed * math.clamp(remaining / 40, 0.15, 1)
			-- take sharp corners of the route slower: look ahead for them
			local corner, look = 1, travelled + 10 + speed * 0.6
			for i = 2, #path.points - 1 do
				local at = path.at[i]
				if at >= travelled then
					if at > look then
						break
					end
					local slow = path.slow[i]
					if slow and slow < corner then
						corner = slow
					end
				end
			end
			speed = speed * corner
			travelled = math.min(path.total, travelled + speed * dt)
			pos = pathPoint(path, travelled)
			local ahead = pathPoint(path, math.min(path.total, travelled + math.max(4, speed * 0.35)))
			local delta = ahead - pos
			local flat = Vector3.new(delta.X, 0, delta.Z)
			if flat.Magnitude > 0.5 then
				local wanted = math.atan2(-delta.X, -delta.Z)
				yaw = yaw + math.clamp(wrapAngle(wanted - yaw), -math.pi * dt * 1.5, math.pi * dt * 1.5)
				pitch = math.atan2(delta.Y, flat.Magnitude)
			else
				pitch = 0
			end
			applyRig(CFrame.new(pos) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0))
			Drive.speed, Drive.left = speed, remaining
			if os.clock() - lastStream > 2 then
				lastStream = os.clock()
				stream(pathPoint(path, math.min(path.total, travelled + 220)))
			end
		end)
		while Drive.running and live() do
			task.wait(0.1)
		end
		conn:Disconnect()
		Drive.running = false
		Drive.speed, Drive.left = 0, 0
		setNoclip(false)
		if not live() then
			return "cancelled"
		end
		if (S.flags.NoClip == true) ~= hover then
			return "retry"
		end
		return "arrived"
	end

	Handle.Roads = Roads
	onCleanup(Drive.release)

	local Seq = {queue = {}, current = nil, origin = nil}

	function Seq.find(owner)
		local current = Seq.current
		if current and current.owner == owner and not current.cancelled then
			return true
		end
		for _, job in ipairs(Seq.queue) do
			if job.owner == owner then
				return true
			end
		end
		return false
	end

	function Seq.submit(job)
		if not Handle.Unloaded and not Seq.find(job.owner) then
			job.created = job.created or os.clock()
			Seq.queue[#Seq.queue + 1] = job
			return true
		end
		return false
	end

	function Seq.drop(match)
		for i = #Seq.queue, 1, -1 do
			if match(Seq.queue[i]) then
				table.remove(Seq.queue, i)
			end
		end
	end

	function Seq.cancel(match)
		Seq.drop(match)
		local current = Seq.current
		if current and match(current) then
			current.cancelled = true
			Move.stop()
			Drive.stop()
		end
	end

	function Seq.manual(job)
		job.priority, job.manual = 3, true
		Seq.cancel(function(other)
			return other.owner == job.owner
		end)
		local current = Seq.current
		if job.preempt and current and current.priority == 1 and not current.requeued and not current.cancelled then
			current.cancelled = true
			Move.stop()
			Drive.stop()
			Seq.queue[#Seq.queue + 1] = {owner = current.owner, priority = 1, run = current.run, enabled = current.enabled, moves = current.moves, created = current.created, requeued = true, timeout = current.timeout}
		end
		return Seq.submit(job)
	end

	function Seq.clear()
		Seq.cancel(function()
			return true
		end)
		Seq.origin = nil
		Move.stop()
		Drive.stop()
		Marker.hide()
	end

	local function score(job)
		if job.priority == 1 then
			return math.min(2, 1 + (os.clock() - job.created) / 30)
		end
		return job.priority
	end

	local function runJob(job)
		local char = LP.Character
		local deadline = os.clock() + (job.timeout or K.JobTimeout)
		local function alive()
			return not Handle.Unloaded and not job.cancelled and os.clock() < deadline and LP.Character == char and getCharacter() ~= nil and (job.enabled == nil or job.enabled())
		end
		Seq.current = job
		S.action, S.blocked = job.owner, "None"
		if job.moves and job.priority == 1 and not Seq.origin then
			local _, _, root = getCharacter()
			if root then
				Seq.origin = {position = root.Position, character = char}
			end
		end
		if alive() then
			pcall(job.run, alive)
		end
		Move.stop()
		Seq.current = nil
		S.action = "None"
		local delay = K.ActionDelay
		if os.clock() - Move.delayEnd < 0.1 then
			delay = delay - K.PostMoveDelay
		end
		pause(delay, function()
			return not Handle.Unloaded
		end)
	end

	function Seq.step()
		Seq.drop(function(job)
			return job.enabled ~= nil and not job.enabled()
		end)
		if #Seq.queue > 0 then
			local index = 1
			for i = 2, #Seq.queue do
				local job, best = Seq.queue[i], Seq.queue[index]
				local a, b = score(job), score(best)
				if a > b or (a == b and job.created < best.created) then
					index = i
				end
			end
			runJob(table.remove(Seq.queue, index))
		elseif Seq.origin and not movingEnabled() then
			local origin = Seq.origin
			Seq.origin = nil
			if origin.character == LP.Character then
				Seq.submit({owner = "Return", priority = 1, run = function(alive)
					Move.to(origin.position, {alive = alive})
				end})
			end
		end
	end

	onCleanup(Seq.clear)

	local Power = {pending = {}, restore = {}, originals = setmetatable({}, {__mode = "k"}), scalar = {}, applied = {}, sweep = 0, added = nil, capSet = nil, fps = false}

	do
		local Savers = {"Particles", "Post", "Graphics", "Freeze", "Render"}
		local Effects = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}

		pcall(function()
			Power.fps = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"
		end)

		local function saverActive(name)
			return S.power[name] == true or (S.power.All == true and name ~= "Render")
		end

		local function capture(saver, object, value)
			if Power.originals[object] == nil then
				Power.originals[object] = {saver, value, object}
			end
		end

		local function isEffect(inst)
			for _, class in ipairs(Effects) do
				if inst:IsA(class) then
					local char = LP.Character
					return not (char and inst:IsDescendantOf(char))
				end
			end
			return false
		end

		local function disable(saver, object)
			if object.Enabled then
				capture(saver, object, true)
				object.Enabled = false
			end
		end

		local function stopSweep()
			Power.sweep = Power.sweep + 1
			if Power.added then
				Power.added:Disconnect()
				Power.added = nil
			end
			table.clear(Power.pending)
		end

		local function startSweep()
			stopSweep()
			local ticket = Power.sweep
			Power.added = workspace.DescendantAdded:Connect(function(inst)
				if not Handle.Unloaded and isEffect(inst) then
					Power.pending[#Power.pending + 1] = inst
				end
			end)
			task.spawn(function()
				for i, inst in ipairs(workspace:GetDescendants()) do
					if Handle.Unloaded or Power.sweep ~= ticket then
						break
					end
					if isEffect(inst) then
						Power.pending[#Power.pending + 1] = inst
					end
					if i % 3000 == 0 then
						task.wait()
					end
				end
			end)
		end

		local function setQuality(active)
			pcall(function()
				local rendering = settings().Rendering
				if active then
					if Power.scalar.Quality == nil then
						Power.scalar.Quality = rendering.QualityLevel
					end
					rendering.QualityLevel = Enum.QualityLevel.Level01
				elseif Power.scalar.Quality ~= nil then
					rendering.QualityLevel = Power.scalar.Quality
					Power.scalar.Quality = nil
				end
			end)
		end

		local function transition(name, active)
			if name == "Particles" then
				if active then
					startSweep()
				else
					stopSweep()
				end
			elseif name == "Graphics" then
				setQuality(active)
			elseif name == "Render" then
				pcall(function()
					RunService:Set3dRenderingEnabled(not active)
				end)
			elseif name == "Post" and not active and Power.scalar.Shadows ~= nil then
				Lighting.GlobalShadows = Power.scalar.Shadows
				Power.scalar.Shadows = nil
			end
			if not active then
				for object, record in pairs(Power.originals) do
					if record[1] == name then
						Power.restore[#Power.restore + 1] = object
					end
				end
			end
		end

		local function restoreOne(object)
			local record = Power.originals[object]
			if record and not saverActive(record[1]) then
				Power.originals[object] = nil
				if record[1] == "Freeze" then
					object:AdjustSpeed(record[2])
				else
					object.Enabled = record[2]
				end
			end
		end

		local function applyCap()
			if Power.fps then
				local wanted = tonumber(S.power.Cap)
				if wanted then
					if Power.scalar.Cap == nil then
						local ok, value = pcall(function()
							return getfpscap()
						end)
						if ok then
							Power.scalar.Cap = value
						end
					end
					if Power.scalar.Cap ~= nil and Power.capSet ~= wanted and pcall(function()
						setfpscap(wanted)
					end) then
						Power.capSet = wanted
					end
				elseif Power.scalar.Cap ~= nil then
					pcall(function()
						setfpscap(Power.scalar.Cap)
					end)
					Power.scalar.Cap, Power.capSet = nil, nil
				end
			end
		end

		local function freezeOthers(budget)
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= LP and budget > 0 then
					pcall(function()
						local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
						local animator = hum and hum:FindFirstChildOfClass("Animator")
						if animator then
							for _, playing in ipairs(animator:GetPlayingAnimationTracks()) do
								if budget > 0 and playing.Speed ~= 0 then
									budget = budget - 1
									capture("Freeze", playing, playing.Speed)
									playing:AdjustSpeed(0)
								end
							end
						end
					end)
				end
			end
		end

		function Power.step()
			for _, name in ipairs(Savers) do
				local active = saverActive(name)
				if active ~= (Power.applied[name] == true) then
					Power.applied[name] = active
					pcall(transition, name, active)
				end
			end
			local budget = K.PowerStepCap
			if Power.applied.Post then
				if Lighting.GlobalShadows then
					if Power.scalar.Shadows == nil then
						Power.scalar.Shadows = true
					end
					Lighting.GlobalShadows = false
				end
				for _, root in ipairs({Lighting, workspace.CurrentCamera}) do
					for _, effect in ipairs(root:GetDescendants()) do
						if budget > 0 and effect:IsA("PostEffect") and effect.Enabled then
							budget = budget - 1
							pcall(disable, "Post", effect)
						end
					end
				end
			end
			while budget > 0 and Power.applied.Particles and #Power.pending > 0 do
				budget = budget - 1
				pcall(disable, "Particles", table.remove(Power.pending))
			end
			while budget > 0 and #Power.restore > 0 do
				budget = budget - 1
				pcall(restoreOne, table.remove(Power.restore))
			end
			if Power.applied.Freeze then
				freezeOthers(budget)
			end
			applyCap()
		end

		function Power.restoreAll()
			for key in pairs(S.power) do
				S.power[key] = key == "Cap" and "Default" or false
			end
			for _, name in ipairs(Savers) do
				if Power.applied[name] then
					Power.applied[name] = false
					pcall(transition, name, false)
				end
			end
			table.clear(Power.restore)
			for object in pairs(Power.originals) do
				pcall(restoreOne, object)
			end
			applyCap()
		end

		function Power.report()
			local names, disabled = {}, 0
			for _, name in ipairs(Savers) do
				if saverActive(name) then
					names[#names + 1] = name
				end
			end
			for _, record in pairs(Power.originals) do
				if record[1] ~= "Freeze" then
					disabled = disabled + 1
				end
			end
			local cap = Power.fps and S.power.Cap or "Executor lacks FPS cap"
			return "Active: " .. (#names > 0 and table.concat(names, ", ") or "None") .. "\nInstances disabled: " .. disabled .. "\nFPS cap: " .. cap
		end
	end

	onCleanup(Power.restoreAll)

	local say, tutorialActive, rewardState, claimReward, skipTutorial, endShift, moveToSelected, isManualMove, orchestrate, bindEvents
	local exitSeat, driveToSelected, stopJob, stopDriver, jobText

	do
		local Teams = game:GetService("Teams")
		local blacklist = {}

		function say(text)
			notify("Emergency Hamburg", text)
		end

		local function banned(key)
			return (blacklist[key] or 0) > os.clock()
		end

		local function ban(key)
			blacklist[key] = os.clock() + K.BlacklistTime
		end

		local function attempt(name)
			S.attempts[name] = (S.attempts[name] or 0) + 1
			if S.attempts[name] >= K.MaxStepAttempts then
				S.paused[name] = true
				say(name .. " paused: no confirmation")
			end
		end

		local function distanceTo(position)
			local _, _, root = getCharacter()
			return root and (root.Position - position).Magnitude or math.huge
		end

		local function nearest(tag, filter)
			local best, bestDistance = nil, math.huge
			for _, inst in ipairs(CollectionService:GetTagged(tag)) do
				if not banned(inst) and inst:IsDescendantOf(workspace) and (not filter or filter(inst)) then
					local position = positionOf(inst)
					local distance = position and distanceTo(position) or math.huge
					if distance < bestDistance then
						best, bestDistance = inst, distance
					end
				end
			end
			return best
		end

		local function approach(target, alive, reach, near)
			local position = positionOf(target)
			if not position then
				return false
			end
			if distanceTo(position) > (near or D.InteractRange - 1) then
				stream(position)
				local point = standPoint(position, reach or 3.5)
				if point then
					Move.to(point, {alive = alive})
					position = positionOf(target) or position
				end
			end
			return alive() and distanceTo(position) <= D.InteractRange
		end

		local function interact(part, info, alive)
			local sent = false
			if info.hold <= 0 then
				sent = fireWhenReady("Interact", alive, part, info.id, "stop") == true
			elseif fireWhenReady("Interact", alive, part, info.id, "start") then
				if pause(info.hold + 0.3, function()
					return alive() and part.Parent ~= nil
				end) then
					sent = fireWhenReady("Interact", alive, part, info.id, "stop") == true
				else
					fireWhenReady("Interact", always, part, info.id, "cancel")
				end
			end
			return sent
		end

		local function placePosition(key)
			return positionOf(resolve(ReplicatedStorage, "DefaultNavigationTargets", key))
		end

		local function healthy()
			local char, hum = getCharacter()
			return char ~= nil and char:GetAttribute("IsCuffed") ~= true and hum.Health / hum.MaxHealth >= D.Punch.baseHealth
		end

		local function mine(part)
			return part.Name == LP.Name
		end

		local function ownDrop(around)
			return nearest(D.Interact.Drop.tag, function(part)
				if not mine(part) then
					return false
				end
				local position = positionOf(part)
				return not around or (position ~= nil and (position - around).Magnitude <= 20)
			end)
		end

		local function collectDrop(part, alive)
			if approach(part, alive) then
				interact(part, D.Interact.Drop, alive)
				if waitFor(3, alive, function()
					return not part:IsDescendantOf(workspace)
				end) then
					return true
				end
			end
			if alive() then
				ban(part)
			end
			return false
		end

		local stamina = {value = 1, at = os.clock(), side = 1, tracks = {}}

		local function staminaNow()
			stamina.value = math.min(1, stamina.value + (os.clock() - stamina.at) * D.Punch.regen)
			stamina.at = os.clock()
			return stamina.value
		end

		local function swing()
			local _, hum = getCharacter()
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if animator then
				if stamina.animator ~= animator then
					stamina.animator, stamina.tracks = animator, {}
				end
				local playing = stamina.tracks[stamina.side]
				if not playing then
					local animation = Instance.new("Animation")
					animation.AnimationId = D.Punch.anims[stamina.side]
					playing = animator:LoadAnimation(animation)
					stamina.tracks[stamina.side] = playing
					animation:Destroy()
				end
				playing:Play()
				stamina.side = 3 - stamina.side
			end
		end

		onCleanup(function()
			for _, playing in pairs(stamina.tracks) do
				playing:Stop()
			end
		end)

		local function prepareFists(alive)
			local char = LP.Character
			if not char then
				return false
			end
			local function free()
				local tool = char:FindFirstChildOfClass("Tool")
				return tool == nil or tool.Name == D.Punch.tool
			end
			if not free() and fireWhenReady("Unequip", alive) then
				waitFor(3, alive, free)
			end
			return free()
		end

		local function smash(register, alive, done)
			local position = positionOf(register)
			local stop = os.clock() + K.StallTimeout * 5
			while alive() and os.clock() < stop and register:IsDescendantOf(workspace) and healthy() and not done() do
				if staminaNow() >= D.Punch.usage then
					Move.face(position)
					if fireWhenReady("Punch", alive) then
						stamina.value = stamina.value - D.Punch.usage
						pcall(swing)
					end
				end
				pause(D.Punch.time + 0.1, alive)
			end
			return done()
		end

		local function isBroken(kind, part)
			local model = part.Parent and part.Parent.Parent
			if not model then
				return false
			end
			if kind == "Light" then
				local owner = model:GetAttribute("restrictedTo")
				return model:GetAttribute("broken") == true and (owner == nil or owner == LP.UserId)
			end
			return model:GetAttribute("State") == "broken"
		end

		local function findRepair(kind)
			return nearest(D.Interact[kind].tag, function(part)
				return isBroken(kind, part)
			end)
		end

		local function incidentSpot(kind)
			local title = D.Interact[kind].title
			local best, bestId, bestDistance = nil, nil, math.huge
			for id, incident in pairs(incidentList()) do
				local info = type(incident) == "table" and incident.info
				if info and incident.state == "active" and not banned(id) and (not info.visibleTo or table.find(info.visibleTo, LP.UserId)) then
					local key = info.title
					if type(key) == "table" then
						key = key.key
					end
					if key == title then
						for _, target in ipairs(CollectionService:GetTagged(D.NavigationTag)) do
							if target:GetAttribute("NavigationId") == incident.navigationTargetId then
								local position = positionOf(target)
								local distance = position and distanceTo(position) or math.huge
								if distance < bestDistance then
									best, bestId, bestDistance = position, id, distance
								end
							end
						end
					end
				end
			end
			return best, bestId
		end

		local function holdTool(alive)
			local function equipped()
				local char = LP.Character
				return char ~= nil and char:FindFirstChild(D.RepairTool) ~= nil
			end
			if not equipped() and fireWhenReady("Equip", alive, D.RepairTool) then
				waitFor(K.InvokeTimeout, alive, equipped)
			end
			return equipped()
		end

		local function canRepair(kind)
			return teamName() == "HARS" and has("Interact", "Equip") and (findRepair(kind) ~= nil or incidentSpot(kind) ~= nil)
		end

		local function repair(kind, alive)
			local part = findRepair(kind)
			if not part then
				local position, id = incidentSpot(kind)
				if position then
					stream(position)
					Move.to(groundPoint(position), {alive = alive})
					waitFor(3, alive, function()
						part = findRepair(kind)
						return part ~= nil
					end)
					if not part and alive() then
						ban(id)
					end
				end
			end
			if part and alive() then
				if not approach(part, alive) then
					ban(part)
				elseif not holdTool(alive) then
					S.blocked = D.RepairTool .. " not available"
					ban(part)
				else
					interact(part, D.Interact[kind], alive)
					if not waitFor(K.InvokeTimeout, alive, function()
						return not isBroken(kind, part)
					end) and alive() then
						ban(part)
					end
				end
			end
		end

		local function findLoot()
			local money = nearest(D.Interact.Loot.tag, function(part)
				return part:GetAttribute("Enabled") == true
			end)
			if money then
				return money, D.Interact.Loot
			end
			local item = nearest(D.Interact.Item.tag, function(part)
				local owner = part:GetAttribute("Inventory")
				return part:GetAttribute("Enabled") == true and part:GetAttribute("Collectable") == true and (owner == nil or owner == "Citizen")
			end)
			return item, D.Interact.Item
		end

		local function collectLoot(alive)
			local part, info = findLoot()
			if part and approach(part, alive) then
				interact(part, info, alive)
				waitFor(3, alive, function()
					return part:GetAttribute("Enabled") ~= true or not part:IsDescendantOf(workspace)
				end)
			end
			if part and alive() then
				ban(part)
			end
		end

		local function rob(alive)
			local register = nearest(D.CashRegisterTag)
			if register then
				if approach(register, alive, 3, 4.5) and prepareFists(alive) then
					local position = positionOf(register)
					if smash(register, alive, function()
						return ownDrop(position) ~= nil
					end) then
						for _ = 1, 3 do
							local drop = alive() and ownDrop(position)
							if drop then
								collectDrop(drop, alive)
							end
						end
					end
				end
				if alive() then
					ban(register)
				end
			end
		end

		local function teamFull()
			local team = Teams:FindFirstChild(D.MechanicShift.team)
			return team ~= nil and #team:GetPlayers() >= D.TeamLimits.HARS
		end

		local function onShift()
			local department = LP:GetAttribute("Department")
			return department ~= nil and department ~= "" and department ~= "Citizen"
		end

		local function startShift(alive)
			local spec = D.MechanicShift
			local function find()
				return nearest(D.Interact.Shift.tag, function(part)
					return part:GetAttribute("Team") == spec.team
				end)
			end
			local part = find()
			if not part then
				local position = placePosition(spec.place)
				if position then
					stream(position)
					Move.to(groundPoint(position), {alive = alive})
					waitFor(3, alive, function()
						part = find()
						return part ~= nil
					end)
				end
			end
			if part and approach(part, alive) then
				interact(part, D.Interact.Shift, alive)
				Move.stop()
				if pause(1, alive) and gate("StartShift", spec.department) then
					if not waitFor(K.InvokeTimeout, alive, function()
						return teamName() == spec.team
					end) and alive() then
						attempt("Shift")
					end
				end
			elseif alive() then
				S.blocked = "HARS shift point not found"
				ban("Shift")
			end
		end

		function tutorialActive()
			local data = tutorialData()
			if type(data) == "table" and data.status == "active" then
				return data
			end
			return nil
		end

		local function tutorialBlocks()
			local data = tutorialActive()
			return data ~= nil and data.type == "criminal" and isEnabled("Tutorial") and not S.paused.Tutorial and teamName() == "Citizen"
		end

		local function snapshot()
			local data = tutorialData()
			return data and tostring(data.status) .. ":" .. tostring(data.currentTask) .. ":" .. tostring(data.progress) or ""
		end

		local function tutorialStep(data, step, alive)
			if step <= 1 then
				local register = nearest(D.CashRegisterTag)
				local spot = data.target and data.target.position
				if not register and typeof(spot) == "Vector3" then
					stream(spot)
					Move.to(groundPoint(spot), {alive = alive})
					waitFor(3, alive, function()
						register = nearest(D.CashRegisterTag)
						return register ~= nil
					end)
				end
				if register and approach(register, alive, 3, 4.5) then
					if step == 0 then
						return true
					elseif prepareFists(alive) then
						local position = positionOf(register)
						smash(register, alive, function()
							local current = tutorialData()
							return (current ~= nil and current.currentTask ~= step) or ownDrop(position) ~= nil
						end)
						return true
					end
				end
			elseif step == 2 then
				local drop = ownDrop()
				if drop then
					collectDrop(drop, alive)
					return true
				end
				S.blocked = "Waiting for dropped cash"
			elseif step == 3 then
				local seat = resolve(workspace, "Vehicles", LP.Name, "DriveSeat")
				if not seat then
					S.blocked = "Spawn your vehicle"
				elseif approach(seat, alive) then
					Move.stop()
					interact(seat, D.Interact.Seat, alive)
					return true
				end
			end
			return false
		end

		local function runTutorial(alive)
			local data = tutorialActive()
			if data then
				local before = snapshot()
				local function changed()
					return snapshot() ~= before
				end
				if tutorialStep(data, data.currentTask or 0, alive) and alive() then
					if waitFor(K.InvokeTimeout, alive, changed) then
						S.attempts.Tutorial = 0
					elseif alive() then
						attempt("Tutorial")
					end
				end
			end
		end

		-- Driver job helpers -------------------------------------------------

		local function driverSpec()
			return D.Driver[S.sel.Department] or D.Driver["Truck Driver"]
		end

		local function autoVehicle(spec)
			local rank = rankOf(spec.team)
			local name = spec.starter
			for _, entry in ipairs(spec.unlocks) do
				if rank >= entry[1] then
					name = entry[2]
				end
			end
			return name
		end

		local function isJobVehicle(model)
			local name = LP:GetAttribute("VehicleConfig")
			local config = VehicleConfigs and name and VehicleConfigs[name]
			local dealer = config and config.dealershipConfig
			return dealer ~= nil and dealer.team == driverSpec().team
		end

		local function taskCount(name)
			local tasks = type(Cache.shift) == "table" and Cache.shift.tasks
			local count = 0
			if type(tasks) == "table" then
				for _, task in ipairs(tasks) do
					if type(task) == "table" and task.name == name then
						count = count + 1
					end
				end
			end
			return count
		end

		local function enabledFor(zone)
			local raw = zone:GetAttribute("EnabledPlayers")
			if type(raw) ~= "string" then
				return false
			end
			local ok, list = pcall(HttpService.JSONDecode, HttpService, raw)
			return ok and type(list) == "table" and table.find(list, LP.Name) ~= nil
		end

		local function dropZone()
			local folder = workspace:FindFirstChild("DeliveryDestinations")
			local zone = folder and type(Cache.jobEnd) == "string" and folder:FindFirstChild(Cache.jobEnd)
			if zone and zone:IsA("BasePart") and enabledFor(zone) then
				return zone
			end
			local best, bestDistance = nil, math.huge
			for _, part in ipairs(CollectionService:GetTagged("Vehicle Destination")) do
				if part:IsA("BasePart") and part:IsDescendantOf(workspace) and enabledFor(part) then
					local distance = distanceTo(part.Position)
					if distance < bestDistance then
						best, bestDistance = part, distance
					end
				end
			end
			return best
		end

		local function busStop()
			local folder = workspace:FindFirstChild("BusStops")
			local group = folder and folder:FindFirstChild(S.sel.Department)
			if group then
				for _, part in ipairs(group:GetChildren()) do
					if part:IsA("BasePart") and enabledFor(part) then
						return part
					end
				end
			end
			return nil
		end

		local function pickupTargets()
			local key = "NavigationPlayer" .. LP.UserId
			local out = {}
			for _, inst in ipairs(CollectionService:GetTagged(D.NavigationTag)) do
				if inst:IsA("BasePart") and inst:GetAttribute(key) == true and inst:GetAttribute("NavigationEnabled") ~= false and inst:GetAttribute("NavigationBehaviour") == "automatic" then
					local offset = inst:GetAttribute("NavigationOffset")
					out[#out + 1] = inst.Position + (typeof(offset) == "Vector3" and offset or Vector3.zero)
				end
			end
			return out
		end

		local function jobTrailer(anchor)
			local folder = workspace:FindFirstChild("Vehicles")
			if not folder then
				return nil
			end
			local mine = seatedVehicle()
			local best, bestDistance = nil, math.huge
			local origin = anchor
			if not origin then
				local _, _, root = getCharacter()
				origin = root and root.Position or Vector3.zero
			end
			for _, model in ipairs(folder:GetChildren()) do
				local looksLikeTrailer = model:HasTag("Trailer") or model:FindFirstChild("Legs") ~= nil
				if model ~= mine and model:IsA("Model") and looksLikeTrailer and not model:FindFirstChild("DriveSeat") and not banned(model) then
					local position = positionOf(model)
					local distance = position and (position - origin).Magnitude or math.huge
					if distance < bestDistance then
						best, bestDistance = model, distance
					end
				end
			end
			return best
		end

		local function pickJob(list)
			local best, bestScore = nil, nil
			for index, job in ipairs(list) do
				if type(job) == "table" and type(job.id) == "string" then
					local score
					if S.sel.Priority == "Shortest Route" then
						score = -((job.distance or 0) + (job.startDistance or 0))
					elseif S.sel.Priority == "First Offered" then
						score = -index
					else
						score = job.reward or 0
					end
					if bestScore == nil or score > bestScore then
						best, bestScore = job, score
					end
				end
			end
			return best
		end

		local function callAccept(id)
			local remote = AcceptRemote
			if not remote or Handle.Unloaded then
				return false
			end
			acceptSeq = acceptSeq + 1
			local requestId = 50000 + acceptSeq
			local answer = nil
			local conn = remote.OnClientEvent:Connect(function(rid, processed, ok)
				if rid == requestId then
					answer = processed ~= false and ok == true
				end
			end)
			local ok = pcall(remote.FireServer, remote, requestId, id)
			if not ok then
				conn:Disconnect()
				return false
			end
			local stop = os.clock() + K.InvokeTimeout
			while answer == nil and os.clock() < stop and not Handle.Unloaded do
				task.wait(0.05)
			end
			conn:Disconnect()
			return answer == true
		end

		local function startDriverShift(spec, alive)
			local function find()
				return nearest(D.Interact.Shift.tag, function(part)
					return part:GetAttribute("Team") == spec.team
				end)
			end
			local part = find()
			if not part then
				local position = placePosition(spec.place)
				if position then
					stream(position)
					Move.to(groundPoint(position), {alive = alive})
					waitFor(3, alive, function()
						part = find()
						return part ~= nil
					end)
				end
			end
			if part and approach(part, alive) then
				if has("StartShift") and ready("StartShift") then
					interact(part, D.Interact.Shift, alive)
					Move.stop()
					if pause(1, alive) and gate("StartShift", S.sel.Department) then
						if not waitFor(K.InvokeTimeout, alive, function()
							return teamName() == spec.team
						end) and alive() then
							attempt("DriverShift")
						end
					end
				end
			elseif alive() then
				S.blocked = spec.team .. " shift point not found"
			end
		end

		local function spawnVehicle(spec, alive)
			local name = S.sel.Vehicle ~= "Auto" and S.sel.Vehicle or autoVehicle(spec)
			if not has("SpawnVehicle") then
				S.blocked = "Spawn vehicle remote missing"
				return false
			end
			local dealer = nearest(D.Interact.Dealership.tag, function(part)
				return part:GetAttribute("Team") == spec.team
			end)
			if dealer then
				if approach(dealer, alive) then
					interact(dealer, D.Interact.Dealership, alive)
					pause(0.6, alive)
				end
			end
			local before = ownedVehicle()
			local ok = gate("SpawnVehicle", name)
			if not ok then
				S.blocked = "Spawn vehicle not sent"
				return false
			end
			Cache.spawnedName = name
			local spawned = waitFor(K.SpawnWait, alive, function()
				local vehicle = ownedVehicle()
				return vehicle ~= nil and vehicle ~= before and vehicle:FindFirstChild("DriveSeat") ~= nil
			end)
			if not spawned and before and isJobVehicle(before) then
				-- the server kept an existing department vehicle: use it
				spawned = before:FindFirstChild("DriveSeat") ~= nil
				Cache.spawnedName = LP:GetAttribute("VehicleConfig") or name
			end
			if spawned then
				pause(1.5, alive)
			else
				S.blocked = name .. " did not spawn"
			end
			return spawned
		end

		local function enterVehicle(alive)
			local vehicle = ownedVehicle()
			local seat = vehicle and vehicle:FindFirstChild("DriveSeat")
			if not seat then
				S.blocked = "No vehicle to enter"
				return false
			end
			if not approach(seat, alive, 2.5) then
				S.blocked = "Driver seat out of reach"
				return false
			end
			if not interact(seat, D.Interact.Seat, alive) then
				return false
			end
			return waitFor(K.SeatWait, alive, function()
				return seatedVehicle() ~= nil
			end)
		end

		local function ignition()
			local vehicle = seatedVehicle()
			if vehicle and vehicle:GetAttribute("IsOn") ~= true and has("Ignition") then
				gate("Ignition", vehicle, true)
			end
		end

		function exitSeat(alive)
			local _, hum = getCharacter()
			if not hum or not hum.SeatPart then
				return true
			end
			for _ = 1, 12 do
				if not alive() then
					return false
				end
				hum.Jump = true
				if waitFor(0.5, alive, function()
					return hum.SeatPart == nil
				end) then
					return true
				end
			end
			return hum.SeatPart == nil
		end

		-- distance from the vehicle root to its rear and front bumper, measured on
		-- the body assembly only (wheels, the seat and a trailer are excluded)
		local function bodyExtent(vehicle)
			local root = vehicleRoot(vehicle)
			if not root then
				return 6, 6
			end
			local assembly = root.AssemblyRootPart or root
			local minZ, maxZ = 0, 0
			for _, part in ipairs(vehicle:GetDescendants()) do
				if part:IsA("BasePart") and (part.AssemblyRootPart or part) == assembly then
					local offset = root.CFrame:VectorToObjectSpace(part.Position - root.Position)
					minZ = math.min(minZ, offset.Z - part.Size.Z / 2)
					maxZ = math.max(maxZ, offset.Z + part.Size.Z / 2)
				end
			end
			return math.max(1, maxZ), math.max(1, -minZ)
		end

		local function parkInZone(zone, alive)
			local look = zone.Size.Z >= zone.Size.X and zone.CFrame.LookVector or zone.CFrame.RightVector
			look = Vector3.new(look.X, 0, look.Z)
			local vehicle = seatedVehicle()
			local root = vehicleRoot(vehicle)
			if look.Magnitude < 0.1 then
				look = root and root.CFrame.LookVector or Vector3.new(0, 0, -1)
				look = Vector3.new(look.X, 0, look.Z)
			end
			if root and (look.Unit:Dot(Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)) < 0) then
				look = -look
			end
			local yaw = math.atan2(-look.Unit.X, -look.Unit.Z)
			local center = zone.Position
			return Drive.to(center, {alive = alive, final = CFrame.new(center) * CFrame.Angles(0, yaw, 0)})
		end

		local function dockTrailer(trailer, alive)
			local vehicle = seatedVehicle()
			local root = vehicleRoot(vehicle)
			if not root then
				return false
			end
			local main = trailer:FindFirstChild("Main") or trailer.PrimaryPart or trailer:FindFirstChildWhichIsA("BasePart", true)
			local legs = trailer:FindFirstChild("Legs")
			local legsPosition = legs and (legs:IsA("BasePart") and legs.Position or legs:GetPivot().Position) or nil
			local front
			if main and legsPosition then
				front = legsPosition - main.Position
			elseif main then
				front = -main.CFrame.LookVector
			else
				front = Vector3.new(0, 0, -1)
			end
			front = Vector3.new(front.X, 0, front.Z)
			front = front.Magnitude > 0.5 and front.Unit or Vector3.new(0, 0, -1)
			local anchor = legsPosition or (main and main.Position) or positionOf(trailer)
			if not anchor then
				return false
			end
			local rear = bodyExtent(vehicle)
			local yaw = math.atan2(-front.X, -front.Z)
			local side = Vector3.new(-front.Z, 0, front.X)
			for attempt = 1, 3 do
				if not alive() then
					return false
				end
				local shift = attempt == 2 and 2.5 or (attempt == 3 and -2.5 or 0)
				local stand = anchor + front * (rear + 8) + side * shift
				local result = Drive.to(stand, {alive = alive, final = CFrame.new(stand) * CFrame.Angles(0, yaw, 0)})
				if result ~= "arrived" then
					return false
				end
				if not captureRig(vehicle) then
					return false
				end
				local travelled = 0
				while alive() and travelled < rear + 18 do
					if hasTrailer(vehicle) or taskCount("Delivery Pickup") > S.job.pickups then
						return true
					end
					Drive.nudge(-front * 0.4)
					travelled = travelled + 0.4
					task.wait(0.05)
				end
			end
			return hasTrailer(vehicle)
		end

		local function jobWanted()
			for name in pairs(DriverChain) do
				if isEnabled(name) and not S.paused[name] then
					return true
				end
			end
			return false
		end

		local function jobStep(alive)
			local spec = driverSpec()
			local J = S.job
			local vehicle = seatedVehicle()
			local done = taskCount(spec.task)

			if J.phase == "Done" then
				J.text = "Job loop finished (Auto Finish Job is off)"
				if isEnabled("FinishJob") then
					J.phase = "Idle"
				end
				return 2
			end
			if J.phase ~= "Idle" and not vehicle then
				J.text = "Left the vehicle, resetting"
				J.phase = "Idle"
				return 1
			end

			if J.phase == "ToPickup" then
				if hasTrailer(vehicle) or taskCount("Delivery Pickup") > J.pickups then
					J.phase, J.text = "ToDropoff", "Trailer coupled"
					J.completions, J.dropAt, J.nudges = taskCount(spec.task), os.clock(), 0
					return 1
				end
				if not isEnabled("DriveJob") then
					J.text = "Drive to the trailer manually (auto drive is off)"
					return 2
				end
				local nav = pickupTargets()
				local trailer = jobTrailer(nav[1])
				local target = nav[1] or (trailer and positionOf(trailer))
				if not target then
					J.text = "Looking for the pickup trailer"
					J.lost = J.lost + 1
					if J.lost > 20 then
						J.lost, J.phase = 0, "Idle"
					end
					return 2
				end
				J.lost = 0
				local trailerPosition = trailer and positionOf(trailer)
				if trailer and trailerPosition and distanceTo(trailerPosition) < 70 then
					J.text = "Coupling the trailer"
					if dockTrailer(trailer, alive) then
						J.phase, J.text = "ToDropoff", "Trailer coupled"
						J.completions, J.dropAt, J.nudges = taskCount(spec.task), os.clock(), 0
						return 1
					end
					if not alive() then
						return 1
					end
					J.docks = J.docks + 1
					if J.docks > 3 then
						J.docks, J.phase = 0, "Idle"
						ban(trailer)
					end
					return 1
				end
				J.text = "Driving to the pickup"
				local result = Drive.to(target, {alive = alive})
				if result == "retry" then
					return 0.1
				end
				return 0.3
			end

			if J.phase == "ToDropoff" then
				if done > J.completions then
					J.runs = J.runs + 1
					J.phase = isEnabled("FinishJob") and "Idle" or "Done"
					J.text = "Job finished (" .. J.runs .. " done)"
					Cache.jobsAt = os.clock()
					return 2
				end
				if spec.task == "Delivery Completed" and os.clock() - J.dropAt > 5 and not hasTrailer(vehicle) then
					J.phase, J.text = "Idle", "Delivery ended without completion"
					return 2
				end
				if not isEnabled("DriveJob") then
					J.text = "Drive to the destination manually (auto drive is off)"
					return 2
				end
				local zone = dropZone() or busStop()
				if not zone then
					J.text = "Waiting for the destination"
					return 2
				end
				J.text = "Driving to " .. zone.Name
				local result = parkInZone(zone, alive)
				if result == "retry" then
					return 0.1
				end
				if result == "arrived" then
					J.text = "At " .. zone.Name .. ", waiting for confirmation"
					J.nudges = J.nudges + 1
					pause(2.5, alive)
					if J.nudges % 3 == 0 and J.nudges < 9 then
						local look = zone.CFrame.LookVector
						local flat = Vector3.new(look.X, 0, look.Z)
						flat = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, -1)
						Drive.nudge(flat * ((J.nudges % 2 == 0) and 6 or -6))
					elseif J.nudges >= 9 then
						J.phase, J.text = "Idle", "Destination check failed, retrying"
					end
				end
				return 0.5
			end

			-- Idle
			if teamName() ~= spec.team then
				S.attempts.DriverShift = 0
				if not isEnabled("DriverShift") then
					J.text = "Start the " .. S.sel.Department .. " shift (auto shift is off)"
					return 2
				end
				J.text = "Starting the " .. S.sel.Department .. " shift"
				if onShift() and teamName() ~= "Citizen" and has("EndShift") and ready("EndShift") then
					gate("EndShift")
					pause(2, alive)
				end
				startDriverShift(spec, alive)
				return 2
			end
			S.attempts.DriverShift = 0
			S.paused.DriverShift = nil
			local zone = dropZone() or busStop()
			local nav = pickupTargets()
			if vehicle and not Cache.spawnedName and not hasTrailer(vehicle) and LP:GetAttribute("VehicleConfig") ~= nil and not isJobVehicle(vehicle) then
				-- seated in a private car: leave it so the job vehicle can be taken
				J.text = "Leaving the " .. tostring(LP:GetAttribute("VehicleConfig"))
				exitSeat(alive)
				return 2
			end
			if vehicle and (zone or hasTrailer(vehicle)) then
				J.phase, J.text = "ToDropoff", (spec.task == "Delivery Completed") and "Delivery active" or "Bus route active"
				J.completions, J.dropAt, J.nudges = taskCount(spec.task), os.clock(), 0
				return 0.2
			end
			if vehicle and #nav > 0 then
				J.phase, J.text = "ToPickup", "Pickup target found"
				J.pickups = taskCount("Delivery Pickup")
				return 0.2
			end
			if not vehicle then
				if not isEnabled("TakeVehicle") then
					J.text = "Enter your vehicle (auto take vehicle is off)"
					return 2
				end
				J.text = "Taking the vehicle"
				if not ownedVehicle() or not Cache.spawnedName then
					if not spawnVehicle(spec, alive) then
						return 3
					end
				end
				if enterVehicle(alive) then
					J.text = "Vehicle ready"
					ignition()
					Cache.jobsAt = os.clock()
					J.enterFails = 0
				else
					J.enterFails = J.enterFails + 1
					J.text = "Could not enter the vehicle"
					if J.enterFails >= 3 then
						J.enterFails = 0
						Cache.spawnedName = nil
						local stale = ownedVehicle()
						if stale then
							ban(stale)
						end
					end
				end
				return 2
			end
			if not isEnabled("AcceptJob") or spec.task ~= "Delivery Completed" then
				J.text = spec.task == "Stop Reached" and "Waiting for the next bus stop" or "Accept a job manually (auto accept is off)"
				return 2
			end
			if type(Cache.jobs) == "table" and #Cache.jobs > 0 then
				J.text = "Accepting a job"
				local job = pickJob(Cache.jobs)
				Cache.jobs = {}
				if job and callAccept(job.id) then
					J.phase, J.text = "ToPickup", "Job accepted: " .. tostring(job.start) .. " to " .. tostring(job["end"])
					J.pickups = taskCount("Delivery Pickup")
					J.retries = 0
					Cache.jobEnd = job["end"]
				else
					J.text = "Job offer rejected, waiting for a new list"
					Cache.jobsAt = 0
				end
				return 2
			end
			J.text = "Waiting for the job list"
			if os.clock() - Cache.jobsAt > K.JobListWait then
				if J.retries < 3 then
					J.retries = J.retries + 1
					J.text = "Re-entering the vehicle to request jobs"
					Cache.jobsAt = os.clock()
					if exitSeat(alive) and pause(2, alive) then
						if enterVehicle(alive) then
							ignition()
						end
					end
				else
					J.retries = 0
					Cache.jobsAt = os.clock() + 20
				end
			end
			return 3
		end

		local function driverRun(alive)
			while alive() do
				local wait = jobStep(alive) or 1
				if alive() then
					pause(wait, alive)
				end
			end
			Drive.stop()
		end

		function stopJob()
			Drive.stop()
			S.job.phase, S.job.text = "Idle", "Stopped by user"
			S.job.nudges, S.job.docks = 0, 0
		end

		function stopDriver()
			-- turns every driver toggle off, stops the vehicle and leaves the seat
			Seq.cancel(function(job)
				return job.owner == "DriverJob" or job.owner == "DriveSelected"
			end)
			for _, object in ipairs(Refs.driver) do
				pcall(object.Set, false)
			end
			if Refs.driverMaster then
				pcall(Refs.driverMaster.Set, false)
			end
			S.flags.DriverJob = false
			for name in pairs(DriverChain) do
				S.flags[name] = false
			end
			stopJob()
			task.spawn(function()
				exitSeat(function()
					return not Handle.Unloaded
				end)
			end)
		end

		function jobText()
			local J = S.job
			local lines = {
				"Phase: " .. J.text,
				"Jobs finished: " .. J.runs,
				"Vehicle: " .. (Cache.spawnedName or (seatedVehicle() and "seated") or "none"),
				"Top speed: " .. math.floor(vehicleSpeed() * S.num.DriveMult / 100 + 0.5) .. " studs/s (" .. S.num.DriveMult .. "%)",
				"No clip: " .. (S.flags.NoClip and "ON, flying " .. S.num.Hover .. " studs up" or "OFF, following the route height"),
			}
			if S.flags.RouteMap then
				local text = "Route map: ON"
				if Drive.route then
					text = text .. (Drive.running and ", " or ", last: ") .. Drive.route
				end
				lines[#lines + 1] = text
			end
			if Drive.running then
				lines[#lines + 1] = "Moving: " .. math.floor(Drive.speed + 0.5) .. " studs/s, " .. math.floor(Drive.left + 0.5) .. " studs left"
			end
			return table.concat(lines, "\n")
		end

		function driveToSelected()
			local position = nil
			for _, place in ipairs(D.Places) do
				if place[1] == S.sel.Destination then
					position = placePosition(place[2])
				end
			end
			if not position then
				say("Destination unavailable")
				return
			end
			Seq.manual({owner = "DriveSelected", preempt = true, timeout = K.DriverJobTimeout, run = function(alive)
				if not seatedVehicle() then
					say("Sit in a vehicle first")
					return
				end
				local point = groundPoint(position)
				local ticket = Marker.show(point)
				local result = Drive.to(point, {alive = alive})
				if result == "retry" then
					Drive.to(point, {alive = alive})
				end
				Marker.hide(ticket)
			end})
		end

		local Actions = {}

		local function action(name, priority, canRun, run)
			Actions[#Actions + 1] = {name = name, priority = priority, resources = {move = true}, canRun = canRun, run = run}
		end

		action("Tutorial", 2, function()
			local data = tutorialActive()
			if data and data.type ~= "criminal" then
				S.blocked = "Tutorial requires driving"
			end
			return data ~= nil and data.type == "criminal" and teamName() == "Citizen" and (data.currentTask or 0) < 4 and has("Interact", "Punch", "Unequip")
		end, runTutorial)

		action("PickCash", 1, function()
			return teamName() == "Citizen" and has("Interact") and ownDrop() ~= nil
		end, function(alive)
			local drop = ownDrop()
			if drop then
				collectDrop(drop, alive)
			end
		end)

		action("Shift", 1, function()
			local yields = not S.flags.Shift and (S.flags.RobRegisters or S.flags.CollectLoot)
			return teamName() == "Citizen" and not onShift() and not yields and not banned("Shift") and not teamFull() and has("Interact", "StartShift") and ready("StartShift")
		end, startShift)

		for _, entry in ipairs({{"Lights", "Light"}, {"Crossings", "Crossing"}}) do
			action(entry[1], 1, function()
				return canRepair(entry[2])
			end, function(alive)
				repair(entry[2], alive)
			end)
		end

		action("CollectLoot", 1, function()
			return teamName() == "Citizen" and healthy() and has("Interact") and findLoot() ~= nil
		end, collectLoot)

		action("RobRegisters", 1, function()
			return teamName() == "Citizen" and healthy() and has("Interact", "Punch", "Unequip") and nearest(D.CashRegisterTag) ~= nil
		end, rob)

		action("DriverJob", 1, function()
			local spec = driverSpec()
			return jobWanted() and has("Interact") and (teamName() == spec.team or isEnabled("DriverShift"))
		end, driverRun)

		local function allowed(name)
			return isEnabled(name) and not S.paused[name] and (name == "Tutorial" or name == "DriverJob" or not tutorialBlocks())
		end

		function orchestrate()
			for _, entry in ipairs(Actions) do
				local name = entry.name
				if allowed(name) and not Seq.find(name) and entry.canRun() then
					Seq.submit({owner = name, priority = entry.priority, moves = entry.resources.move and name ~= "DriverJob", run = entry.run, enabled = function()
						return allowed(name)
					end, timeout = name == "DriverJob" and K.DriverJobTimeout or nil})
				end
			end
		end

		local function rewardClaimed()
			local list = playerData("claimedRewards")
			return list ~= nil and list[D.Reward.claimed] ~= nil
		end

		function rewardState()
			local list = playerData("claimedRewards")
			if not list then
				return "Waiting for player data"
			end
			if list[D.Reward.claimed] ~= nil then
				return "Already claimed"
			end
			if LP:GetAttribute(D.Reward.attribute) ~= true then
				return "Not eligible"
			end
			local ok, member = pcall(function()
				return LP:IsInGroup(D.Reward.group)
			end)
			if not (ok and member) then
				return "Join the community first"
			end
			return "Available"
		end

		function claimReward()
			if S.reward == "Available" and has("ClaimReward") and gate("ClaimReward") then
				if not waitFor(K.InvokeTimeout, function()
					return not Handle.Unloaded
				end, rewardClaimed) then
					attempt("Reward")
				end
			end
		end

		local function manualJob(owner, run)
			Seq.submit({owner = owner, priority = 3, manual = true, run = run})
		end

		local function sendOnce(key, label)
			local ok, reason = gate(key)
			if not ok then
				say(label .. (reason == "rate" and " is on cooldown" or " was not sent"))
			end
		end

		function skipTutorial()
			manualJob("SkipTutorial", function()
				if not tutorialActive() then
					say("No active tutorial")
				elseif has("SkipTutorial") then
					sendOnce("SkipTutorial", "Skip")
				end
			end)
		end

		function endShift()
			manualJob("EndShift", function()
				if not onShift() then
					say("You are not on a shift")
				elseif has("EndShift") then
					sendOnce("EndShift", "End shift")
				end
			end)
		end

		function moveToSelected()
			manualJob("MoveSelected", function(alive)
				local position = nil
				for _, place in ipairs(D.Places) do
					if place[1] == S.sel.Destination then
						position = placePosition(place[2])
					end
				end
				if position then
					stream(position)
					local point = groundPoint(position)
					local ticket = Marker.show(point)
					Move.to(point, {alive = alive})
					Marker.hide(ticket)
				else
					say("Destination unavailable")
				end
			end)
		end

		function isManualMove(job)
			return job.owner == "ManualClick" or job.owner == "MoveSelected" or job.owner == "DriveSelected"
		end

		local lastWarn = 0

		local function clickAt(ray)
			local hit = raycast(ray.Origin, ray.Direction * 1000)
			if hit and hit.Position.Y > workspace.FallenPartsDestroyHeight then
				local point = hit.Position + Vector3.new(0, rootHeight(), 0)
				local ticket = Marker.show(point)
				Seq.manual({owner = "ManualClick", preempt = true, run = function(alive)
					Move.to(point, {alive = alive})
					Marker.hide(ticket)
				end})
			elseif os.clock() - lastWarn > 3 then
				lastWarn = os.clock()
				say("No valid destination")
			end
		end

		function bindEvents()
			track(LP.CharacterAdded:Connect(function()
				Seq.origin = nil
				stamina.value, stamina.at = 1, os.clock()
				Drive.stop()
				S.job.phase, S.job.text = "Idle", "Character respawned"
			end))
			track(UserInputService.InputBegan:Connect(function(input, processed)
				if not Handle.Unloaded and S.opt.Click and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
					local mouse = UserInputService:GetMouseLocation()
					pcall(function()
						clickAt(workspace.CurrentCamera:ViewportPointToRay(mouse.X, mouse.Y))
					end)
				end
			end))
			track(UserInputService.TouchTapInWorld:Connect(function(position, processed)
				if not Handle.Unloaded and S.opt.Click and not processed then
					pcall(function()
						clickAt(workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y))
					end)
				end
			end))
		end
	end

	local function commas(number)
		local sign = number < 0 and "-" or ""
		local whole, rest = tostring(math.abs(number)):match("^(%d+)(.*)$")
		if not whole then
			return tostring(number)
		end
		whole = whole:reverse():gsub("(%d%d%d)", "%1,")
		whole = whole:reverse():gsub("^,", "")
		return sign .. whole .. rest
	end

	local function listing(map)
		local names, lines = {}, {}
		for name in pairs(map) do
			names[#names + 1] = name
		end
		table.sort(names, function(a, b)
			return tostring(a) < tostring(b)
		end)
		for i, name in ipairs(names) do
			local value = map[name]
			local kind = typeof(value)
			if kind == "number" then
				value = commas(value)
			elseif kind == "table" or kind == "Instance" then
				value = kind
			end
			lines[i] = tostring(name) .. ": " .. tostring(value)
		end
		return #lines > 0 and table.concat(lines, "\n") or "No data"
	end

	local function paragraph(tab, title, content)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = content})
		return controller
	end

	local function put(controller, text)
		if controller and Refs.text[controller] ~= text then
			Refs.text[controller] = text
			controller:SetContent(text)
		end
	end

	local function toggle(tab, name, flag, current, callback, description)
		return tab:CreateToggle({Name = name, Flag = flag and "EH_" .. flag, CurrentValue = current, Description = description, Callback = callback})
	end

	local function farmToggle(tab, name, key, current, description)
		local object = toggle(tab, name, key, current, function(state)
			S.flags[key] = state == true
			if not state then
				for flag in pairs(key == "Master" and Chain or {[key] = true}) do
					S.paused[flag], S.attempts[flag] = nil, nil
				end
			end
		end, description)
		S.flags[key] = object.State() == true
		Refs.toggles[#Refs.toggles + 1] = object
		return object
	end

	local function button(tab, name, label, callback)
		local last = 0
		tab:CreateButton({Name = name, Interact = label, Callback = function()
			if not Handle.Unloaded and os.clock() - last > 0.5 then
				last = os.clock()
				callback()
			end
		end})
	end

	local function choose(tab, name, flag, options, default, store, description)
		local dropdown = tab:CreateDropdown({Name = name, Options = options, CurrentOption = default, Flag = "EH_" .. flag, Description = description, Callback = store})
		if not table.find(options, dropdown.State()) then
			dropdown:Set(default)
		end
		store(dropdown.State())
		return dropdown
	end

	local function buildStats(tab)
		local leader = paragraph(tab, "Leaderstats", "No data")
		local attributes = paragraph(tab, "Player Attributes", "No data")
		local dirty, folder, hooks = true, nil, {}
		local function mark()
			dirty = true
		end
		local function unhook()
			for _, conn in ipairs(hooks) do
				conn:Disconnect()
			end
			table.clear(hooks)
		end
		local function hook(child)
			if child:IsA("ValueBase") then
				hooks[#hooks + 1] = child.Changed:Connect(mark)
			end
			hooks[#hooks + 1] = child.AttributeChanged:Connect(mark)
			mark()
		end
		local function watch(found)
			if found and found ~= folder and not Handle.Unloaded then
				unhook()
				folder = found
				for _, child in ipairs(found:GetChildren()) do
					hook(child)
				end
				hooks[#hooks + 1] = found.ChildAdded:Connect(hook)
				hooks[#hooks + 1] = found.ChildRemoved:Connect(mark)
				hooks[#hooks + 1] = found.AttributeChanged:Connect(mark)
				mark()
			end
		end
		onCleanup(unhook)
		task.spawn(function()
			watch(LP:WaitForChild("leaderstats", 10))
		end)
		track(LP.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				watch(child)
			end
		end))
		track(LP.AttributeChanged:Connect(mark))
		setLoop("StatisticsRefresh", function()
			return dirty
		end, every(0.7), function()
			dirty = false
			local stats = {}
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					if child:IsA("ValueBase") then
						stats[child.Name] = child.Value
					end
				end
			end
			put(leader, listing(stats))
			put(attributes, listing(LP:GetAttributes()))
		end)
	end

	local function buildFarm(tab)
		tab:CreateSection("Chain")
		farmToggle(tab, "Auto Progress", "Master", false)
		tab:CreateSection("Route Map")
		farmToggle(tab, "Auto Route Map Vehicle", "RouteMap", false, "Drives the vehicle along the game's Route Map roads to the job target instead of a straight line, at the vehicle's top speed")
		Refs.roads = paragraph(tab, "Route Map Status", "Road graph: not loaded yet")
		tab:CreateSection("Mechanic")
		for _, entry in ipairs({{"Auto Start Mechanic Shift", "Shift"}, {"Auto Repair Traffic Lights", "Lights"}, {"Auto Repair Rail Crossings", "Crossings"}}) do
			farmToggle(tab, entry[1], entry[2], false)
		end
		button(tab, "End Shift", "End", endShift)
		tab:CreateSection("Citizen")
		farmToggle(tab, "Auto Pick Up Own Cash", "PickCash", false)
		farmToggle(tab, "Auto Collect Loot", "CollectLoot", false, "Adds wanted level")
		farmToggle(tab, "Auto Rob Cash Registers", "RobRegisters", false, "Adds wanted level")
		tab:CreateSection("Status")
		Refs.farm = paragraph(tab, "Farm Status", "Action: None")
	end

	local function nextGoal()
		local team, money, xp = teamName(), playerData("money"), playerData("xp")
		local lines = {"Team: " .. team}
		if type(money) == "number" then
			lines[#lines + 1] = "Money: " .. commas(money)
		end
		local value = type(xp) == "table" and xp[team]
		if type(value) == "number" then
			local rank = rankOf(team)
			lines[#lines + 1] = "Rank " .. rank .. ", XP " .. commas(value)
			local need = D.Rank.xp[rank + 1]
			if need then
				lines[#lines + 1] = "Next rank: " .. commas(need) .. " XP, " .. commas(need - value) .. " left"
				lines[#lines + 1] = "Promotion money: " .. commas(D.Rank.promotion[rank + 1])
			else
				lines[#lines + 1] = "Top rank reached"
			end
			for _, unlock in ipairs(D.Unlocks[team] or {}) do
				if unlock[1] > rank then
					lines[#lines + 1] = "Rank " .. unlock[1] .. " unlocks " .. unlock[2] .. " (" .. commas(D.Rank.xp[unlock[1]] - value) .. " XP left)"
					break
				end
			end
		else
			lines[#lines + 1] = "Start a job shift to earn rank XP"
		end
		return table.concat(lines, "\n")
	end

	local function progressText()
		local data = tutorialData()
		local info = type(data) == "table" and D.Tutorial[data.type]
		local lines = {"Tutorial: none"}
		if info then
			lines[1] = "Tutorial: " .. data.type .. " (" .. tostring(data.status) .. ")"
			if info.steps then
				local step = (data.currentTask or 0) + 1
				lines[2] = "Step " .. math.min(step, #info.steps) .. " of " .. #info.steps .. ": " .. (info.steps[step] or "Done")
			else
				lines[2] = "Needs driving, not automated"
			end
		end
		if tutorialActive() then
			lines[#lines + 1] = "Skips: Skip Tutorial (game's own control), Auto Tutorial (normal play)"
		end
		lines[#lines + 1] = "Community reward (" .. commas(D.Reward.amount) .. "): " .. S.reward
		lines[#lines + 1] = "Blocked: " .. (S.paused.Tutorial and "Tutorial paused" or S.blocked)
		return table.concat(lines, "\n")
	end

	local function buildProgress(tab)
		Refs.goal = paragraph(tab, "Next Goal", "Waiting for player data")
	end

	local function buildSkip(tab)
		Refs.auto[#Refs.auto + 1] = farmToggle(tab, "Auto Tutorial", "Tutorial", true)
		Refs.auto[#Refs.auto + 1] = farmToggle(tab, "Auto Claim Free Rewards", "Reward", true)
		button(tab, "Skip Tutorial", "Skip", function()
			local data = tutorialActive()
			local info = data and D.Tutorial[data.type]
			UI:ConfirmationAction({Title = "Skip Tutorial", Message = "This cancels the tutorial. You lose its reward: " .. (info and info.reward or "the completion reward") .. ".", ConfirmText = "Skip", CancelText = "Keep", OnConfirm = skipTutorial})
		end)
		Refs.progress = paragraph(tab, "Progress Status", "Waiting for player data")
	end

	local function buildPower(tab)
		tab:CreateSection("Power Saver")
		local objects = {}
		for _, entry in ipairs({{"Battery Saver (All)", "All"}, {"Disable Particles And Trails", "Particles"}, {"Disable Post Effects And Shadows", "Post"}, {"Lowest Graphics Quality", "Graphics"}, {"Freeze Other Players Animations", "Freeze"}, {"Pause 3D Rendering", "Render", "Blank screen, saves most power"}}) do
			local key = entry[2]
			local object = toggle(tab, entry[1], "PS_" .. key, false, function(state)
				S.power[key] = state == true
			end, entry[3])
			S.power[key] = object.State() == true
			objects[#objects + 1] = object
		end
		local warned = false
		local cap = choose(tab, "FPS Cap", "FPS", {"Default", "60", "30", "20", "15"}, "Default", function(value)
			if value ~= "Default" and not Power.fps and not warned then
				warned = true
				say("Executor lacks FPS cap")
			end
			S.power.Cap = value
		end, not Power.fps and "Executor lacks FPS cap" or nil)
		button(tab, "Restore Animations", "Restore", function()
			for _, object in ipairs(objects) do
				pcall(object.Set, false)
			end
			pcall(function()
				cap:Set("Default")
			end)
			Power.restoreAll()
		end)
		Refs.power = paragraph(tab, "Power Saver Status", "Active: None")
	end

	local function buildDriver(tab)
		tab:CreateSection("Driver Job Chain")
		local master = toggle(tab, "Auto Driver Job (All Steps)", "DriverJob", false, function(state)
			S.flags.DriverJob = state == true
			-- the master switch turns every driver step on or off together
			for _, object in ipairs(Refs.driver) do
				pcall(object.Set, state == true)
			end
		end, "Shift, vehicle, job, driving and finishing in one switch")
		S.flags.DriverJob = master.State() == true
		Refs.toggles[#Refs.toggles + 1] = master
		Refs.driverMaster = master
		for _, entry in ipairs({{"Auto Start Driver Shift", "DriverShift"}, {"Auto Take Vehicle", "TakeVehicle"}, {"Auto Accept Job", "AcceptJob"}, {"Auto Drive To Job Target", "DriveJob"}, {"Auto Finish Job (Loop)", "FinishJob"}}) do
			Refs.driver[#Refs.driver + 1] = farmToggle(tab, entry[1], entry[2], false)
		end
		tab:CreateSection("Settings")
		local departments = {}
		for name in pairs(D.Driver) do
			departments[#departments + 1] = name
		end
		table.sort(departments)
		choose(tab, "Department", "Department", departments, "Truck Driver", function(value)
			if S.sel.Department ~= value then
				S.sel.Department = value
				stopJob()
			end
		end)
		local vehicles = {"Auto"}
		for _, name in ipairs(D.Driver["Truck Driver"].vehicles) do
			vehicles[#vehicles + 1] = name
		end
		for _, name in ipairs(D.Driver["City Bus Driver"].vehicles) do
			vehicles[#vehicles + 1] = name
		end
		choose(tab, "Job Vehicle", "JobVehicle", vehicles, "Auto", function(value)
			S.sel.Vehicle = value
		end, "Auto picks the best vehicle unlocked for your rank")
		choose(tab, "Job Priority", "Priority", {"Highest Reward", "Shortest Route", "First Offered"}, "Highest Reward", function(value)
			S.sel.Priority = value
		end)
		choose(tab, "Ground Route", "Route", {"Pathfinding", "Straight Line"}, "Pathfinding", function(value)
			S.sel.Route = value
		end, "Used while No Clip is off and Auto Route Map Vehicle is off; the vehicle follows the route height")
		local noclip = toggle(tab, "Vehicle No Clip (Fly)", nil, false, function(state)
			S.flags.NoClip = state == true
		end, "Flies straight to the target at a fixed height, ignoring obstacles")
		S.flags.NoClip = noclip.State() == true
		for _, entry in ipairs({{"Fly Height", "Hover", {10, 150}, 1, " studs"}, {"Drive Speed", "DriveMult", {20, 100}, 5, "% of max speed"}, {"Route Lane Offset", "Lane", {0, 8}, 1, " studs right of the road centre"}}) do
			local key = entry[2]
			tab:CreateSlider({Name = entry[1], Range = entry[3], Increment = entry[4], CurrentValue = S.num[key], Suffix = entry[5], Flag = "EH_" .. key, Callback = function(value)
				S.num[key] = tonumber(value) or S.num[key]
			end})
		end
		tab:CreateSection("Controls")
		button(tab, "Stop Driver Job And Exit", "Stop", stopDriver)
		button(tab, "Drive Vehicle To Selected", "Go", driveToSelected)
		tab:CreateSection("Status")
		Refs.job = paragraph(tab, "Job Status", "Idle")
	end

	local function buildTeleport(tab)
		choose(tab, "Movement Method", "Method", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(value)
			S.sel.Method = value
		end)
		local places = {}
		for _, place in ipairs(D.Places) do
			places[#places + 1] = place[1]
		end
		choose(tab, "Destination", "Destination", places, places[1], function(value)
			S.sel.Destination = value
		end)
		button(tab, "Move To Selected", "Go", moveToSelected)
		button(tab, "Cancel Movement", "Cancel", function()
			Seq.cancel(isManualMove)
			Marker.hide()
		end)
		toggle(tab, "Click Destination", nil, false, function(state)
			S.opt.Click = state == true
			if not state then
				Seq.drop(function(job)
					return job.owner == "ManualClick"
				end)
				Marker.hide()
			end
		end)
		local marker = toggle(tab, "Show Destination Marker", "Marker", true, function(state)
			S.opt.Marker = state == true
			if not state then
				Marker.hide()
			end
		end)
		S.opt.Marker = marker.State() == true
		local path = toggle(tab, "Use Pathfinding When Walking", "Path", true, function(state)
			S.opt.Path = state == true
		end, "Click To Move walks around obstacles like the game's own click to move")
		S.opt.Path = path.State() == true
		for _, entry in ipairs({{"Tween Speed Multiplier", "TweenMult", {0.25, 4}, 0.05, "x"}, {"Arrival Distance", "Arrive", {1, 6}, 0.5, " studs"}, {"Move Timeout", "Timeout", {5, 60}, 1, " s"}}) do
			local key = entry[2]
			tab:CreateSlider({Name = entry[1], Range = entry[3], Increment = entry[4], CurrentValue = S.num[key], Suffix = entry[5], Flag = "EH_" .. key, Callback = function(value)
				S.num[key] = tonumber(value) or S.num[key]
			end})
		end
	end

	local function buildUtils(tab)
		button(tab, "Stop All Automation", "Stop", function()
			for _, object in ipairs(Refs.toggles) do
				pcall(object.Set, false)
			end
			for key in pairs(S.flags) do
				S.flags[key] = false
			end
			table.clear(S.paused)
			table.clear(S.attempts)
			Seq.clear()
			stopJob()
		end)
	end

	local function refresh()
		put(Refs.farm, "Action: " .. S.action .. "\nBlocked: " .. S.blocked)
		put(Refs.goal, nextGoal())
		put(Refs.progress, progressText())
		put(Refs.power, Power.report())
		put(Refs.job, jobText())
		if Refs.roads then
			-- load the road graph as soon as the Route Map switch is on
			if S.flags.RouteMap and not Roads.pieces and not Roads.loading and not Handle.Unloaded then
				Roads.loading = true
				task.spawn(function()
					local ok = pcall(Roads.ensure)
					Roads.loading = false
					if not ok then
						Roads.failedAt = os.clock()
					end
				end)
			end
			local text = "Road graph: loading"
			if Roads.pieces then
				text = string.format("Road graph: %d road pieces (from %s)", #Roads.pieces, Roads.source)
			elseif Roads.failedAt > 0 then
				text = "Road graph: unavailable, vehicles drive directly to the target"
			elseif not S.flags.RouteMap then
				text = "Road graph: loads when Auto Route Map Vehicle is on"
			end
			put(Refs.roads, text)
		end
	end

	local function newTab(name)
		local tab = Window:CreateTab(name)
		Handle.Tabs[#Handle.Tabs + 1] = tab
		Handle.Tab = Handle.Tab or tab
		return tab
	end

	local function setup()
		buildStats(newTab("Statistics"))
		buildFarm(newTab("Auto Farm"))
		buildDriver(newTab("Driver Job"))
		buildProgress(newTab("Progress"))
		buildSkip(newTab("Progress Skip"))
		buildPower(newTab("Animations"))
		buildTeleport(newTab("Teleport"))
		buildUtils(newTab("Utils"))
		bindEvents()
		setLoop("Sequencer", always, every(0.1), Seq.step)
		setLoop("Orchestrator", always, every(0.35), orchestrate)
		setLoop("Reward", always, function()
			return Schema.ClaimReward.minInterval + math.random()
		end, function()
			S.reward = rewardState()
			if S.flags.Reward and not S.paused.Reward then
				claimReward()
			end
		end)
		setLoop("PowerSaver", always, every(0.5), Power.step)
		setLoop("Status", always, every(0.5), refresh)
		for _, object in ipairs(Refs.auto) do
			pcall(object.Set, true)
		end
		task.spawn(setupRemotes)
	end

	local ok, failure = pcall(setup)
	if not ok then
		notify("Emergency Hamburg", "Setup failed: " .. tostring(failure))
	end
	return Handle
end

return Framework