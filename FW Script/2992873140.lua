local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local CollectionService = game:GetService("CollectionService")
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

	local K = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, BlacklistTime = 30, MaxStepAttempts = 2, PowerStepCap = 150, DriveTimeout = 300, FallbackSpeed = 90, SceneTime = 150, SceneBan = 600}

	local S = {
		flags = {},
		sel = {Method = "Click To Move"},
		num = {TweenMult = 1, Arrive = 3, Timeout = 30},
		opt = {Marker = true, Path = true, Click = false},
		power = {Cap = "Default"},
		paused = {},
		attempts = {},
		action = "None",
		blocked = "None",
		job = "Idle",
		drive = "Off",
		car = {},
		reward = "Waiting for player data",
	}

	local D = {
		PlaceId = 7711635737,
		InteractRange = 7,
		RepairTool = "Cordless Screwdriver",
		CashRegisterTag = "Cash Register",
		NavigationTag = "Navigation Target",
		Interact = {
			Light = {tag = "Traffic Light Repair Interactable", id = "BoE", hold = 4, title = "incidents.titles.trafficLightOutage"},
			Crossing = {tag = "Railroad Crossing Repair Interactable", id = "E1p", hold = 6, title = "incidents.titles.railroadCrossingBroken"},
			Loot = {tag = "Money Collect Interactable", id = "n5m", hold = 2.5},
			Item = {tag = "Item Collect Interactable", id = "ZA6", hold = 2.5},
			Drop = {tag = "Money Drop Interactable", id = "M4d", hold = 2.5},
			Seat = {tag = "Drive Seat Interactable", id = "QL0", hold = 0},
			Dealer = {tag = "Dealership Interactable", id = "prq", hold = 0},
			Shift = {tag = "Shift Interactable", id = "NQx", hold = 0},
			Hydrant = {tag = "Hydrant Interactable", id = "85l", hold = 0},
			Heal = {tag = "Heal Interactable", id = "Kpb", hold = 3.5},
		},
		MechanicShift = {team = "HARS", department = "Car Mechanic", place = "HARS"},
		Departments = {"Patrol Police", "Traffic Police", "City Bus Driver", "Rural Bus Driver", "Truck Driver", "Fire Department", "Fire Commander", "Rescue Service", "Emergency Doctor", "Car Mechanic"},
		DestinationTag = "Vehicle Destination",
		TrailerTag = "Trailer",
		Map = {X = 1782, Z = -2093},
		ParkDistance = 30,
		SceneRange = 80,
		Lift = 40,
		HitchRange = 60,
		ReverseSpeed = 25,
		HoseTool = "Fire Hose",
		HoseDepartments = {["Fire Department"] = true, ["Fire Commander"] = true},
		SprayRange = 26,
		HydrantRange = 120,
		Medical = {{"Bandage", "CanUseBandage"}, {"Infusion", "CanUseInfusion"}, {"Blood Transfusion", "CanUseBloodTransfusion"}},
		Units = {["Patrol Police"] = "Police", ["Traffic Police"] = "Police", ["Fire Department"] = "Fire Department", ["Fire Commander"] = "Fire Department", ["Rescue Service"] = "Rescue Service", ["Emergency Doctor"] = "Emergency Doctor", ["Car Mechanic"] = "Car Mechanic"},
		Jobs = {
			Truck = {title = "Truck Driver", team = "TruckCompany", place = "TruckCompany", departments = {"Truck Driver"}, cargo = true},
			Bus = {title = "Bus Driver", team = "BusCompany", place = "BusCompany", departments = {"City Bus Driver", "Rural Bus Driver"}, suffix = " Bus Driver", pick = "Route"},
			Police = {title = "Police", team = "Police", place = "PoliceStation", departments = {"Patrol Police", "Traffic Police"}, pick = "Department", responds = true, note = "No arrests or ticketing"},
			Fire = {title = "Fire Fighter", team = "FireDepartment", place = "FireStation", departments = {"Fire Department", "Fire Commander", "Rescue Service", "Emergency Doctor"}, pick = "Department", responds = true},
			HARS = {title = "HARS", team = "HARS", place = "HARS", departments = {"Car Mechanic"}, responds = true},
		},
		JobOrder = {"Truck", "Bus", "Police", "Fire", "HARS"},
		Defaults = {
			{"TruckCompany", "Mercedes Atego Tractor Unit Truck Driver", 95},
			{"BusCompany", "Mercedes Citaro Bus Driver", 95},
			{"Police", "VW Golf Patrol Police", 170},
			{"Police", "VW Golf Traffic Police", 170},
			{"FireDepartment", "Mercedes Atego HLF Fire Department", 95},
			{"FireDepartment", "Mercedes Sprinter ELW Fire Commander", 155},
			{"FireDepartment", "Mercedes Sprinter Facelift RTW Rescue Service", 130},
			{"FireDepartment", "VW Golf NEF Emergency Doctor", 170},
			{"HARS", "VW Golf Car Mechanic", 170},
		},
		TeamLimits = {Police = 16, FireDepartment = 16, TruckCompany = 24, BusCompany = 12, HARS = 10},
		Punch = {time = 0.5, hit = 0.45, damage = 6, baseHealth = 0.25, tool = "Knuckledusters", usage = 0.06, regen = 0.04, anims = {"rbxassetid://9170506446", "rbxassetid://9170509170"}},
		Tutorial = {
			criminal = {reward = "4000 money", steps = {"Go to the cash register", "Smash the cash register", "Grab the cash", "Go to your vehicle", "Lay low"}},
			police = {reward = "80 XP"},
			firefighter = {reward = "80 XP"},
			["truck-driver"] = {reward = "80 XP"},
			["bus-driver"] = {reward = "80 XP"},
			["car-mechanic"] = {reward = "80 XP"},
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
	}

	local function schema(uuid, params, interval)
		return {path = {"1Xo", uuid}, kind = "RemoteEvent", params = params, minInterval = interval, status = "verified"}
	end

	local function request(uuid, params)
		table.insert(params, 1, {name = "requestId", type = "number"})
		return {path = {"4qz", uuid}, kind = "RemoteEvent", params = params, minInterval = 0.1, status = "verified"}
	end

	local Schema = {
		Interact = schema("70bc0d6c-4552-4252-b2f0-3bff7274ee21", {
			{name = "instance", type = "Instance"},
			{name = "identifier", type = "string", values = {"BoE", "E1p", "n5m", "ZA6", "M4d", "QL0", "NQx", "prq", "85l", "Kpb"}},
			{name = "phase", type = "string", values = {"start", "stop", "cancel"}},
		}, 0.1),
		Punch = schema("7f5ec0ae-a8d7-43b4-806b-4ceb65d76132", {}, D.Punch.time),
		Equip = schema("22fdcbb1-a43a-48fa-8d43-a729a545bae7", {{name = "tool", type = "string", values = {D.RepairTool, D.HoseTool, "Bandage", "Infusion", "Blood Transfusion"}}}, 1),
		Unequip = schema("4b85f9b9-3fc4-4ef2-a1bc-9c44a87e5f48", {}, 3),
		StartShift = schema("2754997a-6178-41d6-9c40-4015307f5bda", {{name = "department", type = "string", values = D.Departments}}, 332),
		EndShift = schema("cac30af1-3912-41e2-946f-a486f9229b1f", {}, 474),
		SkipTutorial = schema("5e6eedbd-866a-4a87-a57e-762f9be42b81", {}, 143),
		ClaimReward = schema("b468d304-ee35-45fb-9cdf-cc765e81e7db", {}, K.InvokeTimeout),
		SpawnVehicle = schema("aef6d6f9-e0e1-4639-8679-d9bbf603d38d", {{name = "vehicle", type = "string"}}, 326),
		AcceptDelivery = request("8ba10c18-770a-4dcf-a76a-5488370fe50c", {{name = "delivery", type = "string"}}),
		JoinIncident = schema("ec49a8ec-d5a1-465f-8e80-e449eac74ce7", {{name = "incident", type = "string"}}, 0.1),
		LeaveIncident = schema("b9a2d3e7-27ed-4078-a45b-7c691e7126a2", {{name = "incident", type = "string"}}, 233),
		FireHose = schema("166790fd-3c17-494b-80d1-47aac9241e25", {{name = "tool", type = "Instance"}, {name = "active", type = "boolean"}}, 0.1),
	}

	local Signals = {
		SetData = "5ff8cd80-7a5c-45b4-8479-73105c6e28a1",
		UpdateData = "24b9181a-6758-47dc-b701-1a536c90db4a",
		TutorialData = "5919bd0d-6c01-4ba3-a384-2ccf44084436",
		Incident = "4c44112b-4dc6-48c8-88be-9b8b57b2790c",
		RemoveIncident = "93451623-32e9-4ec4-81b3-6ebf03da1ffc",
		Deliveries = "6e5dd0a5-5a65-47c4-b647-0763ffb983c6",
		HideDeliveries = "b9f5d8f3-5f00-4152-9f23-0f696ed9cf43",
	}

	local Remotes, lastFire = {}, {}
	local Cache = {data = {}, tutorial = nil, incidents = {}, deliveries = nil}
	local Store = nil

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

	local requestId = 500000

	local function invoke(key, alive, ...)
		local remote = Remotes[key]
		if not remote then
			return false
		end
		requestId = requestId + 1
		local id, done, success, value = requestId, false, false, nil
		local conn = remote.OnClientEvent:Connect(function(reply, ok, result)
			if reply == id then
				done, success, value = true, ok == true, result
			end
		end)
		local sent = fireWhenReady(key, alive, id, ...)
		local started = os.clock()
		while sent and not done and alive() and os.clock() - started < K.InvokeTimeout do
			task.wait(0.05)
		end
		conn:Disconnect()
		return done and success, value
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
		on("Deliveries", function(list)
			if type(list) == "table" then
				Cache.deliveries = list
			end
		end)
		on("HideDeliveries", function()
			Cache.deliveries = nil
		end)
	end

	local missingWarned, resolved = {}, false

	local function setupRemotes()
		local folder = ReplicatedStorage:WaitForChild("1Xo", 10)
		if folder and not Handle.Unloaded then
			for key, info in pairs(Schema) do
				local root = ReplicatedStorage:WaitForChild(info.path[1], 10)
				local remote = root and root:WaitForChild(info.path[2], 2)
				if remote and remote:IsA(info.kind) then
					Remotes[key] = remote
				end
			end
			connectSignals(folder)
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
	local Crime = {PickCash = true, CollectLoot = true, RobRegisters = true}
	local Movers = {"PickCash", "Shift", "Lights", "Crossings", "CollectLoot", "RobRegisters"}
	local JobFlags = {"TruckJob", "BusJob", "PoliceJob", "FireJob", "HARSJob", "Criminal"}

	local function isEnabled(name)
		return S.flags[name] == true or (S.flags.Master == true and Chain[name] == true) or (S.flags.Criminal == true and Crime[name] == true)
	end

	local function activeJob()
		for _, flag in ipairs(JobFlags) do
			if S.flags[flag] then
				return flag
			end
		end
		return nil
	end

	local Vehicles = {speed = {}, list = {}}

	do
		local known = {}

		local function add(name, team, speed, tier)
			local entry = known[name]
			if not entry then
				entry = {name = name}
				known[name] = entry
				Vehicles.list[#Vehicles.list + 1] = entry
			end
			entry.team, entry.tier = team, tier
			Vehicles.speed[name] = speed
		end

		function Vehicles.load()
			for _, item in ipairs(D.Defaults) do
				add(item[2], item[1], item[3], 0)
			end
			local folder = resolve(ReplicatedStorage, "Code", "vehicles", "configs")
			for _, module in ipairs(folder and folder:GetChildren() or {}) do
				local ok, result = pcall(require, module)
				for _, config in pairs(ok and type(result) == "table" and result or {}) do
					if type(config) == "table" and type(config.name) == "string" and type(config.maxSpeed) == "number" then
						local dealer = config.dealershipConfig or {}
						local tier = (tonumber(dealer.rankRequired) or 0) + (dealer.gamepassRequired and 1000 or 0) + ((tonumber(dealer.price) or 0) > 0 and 0.5 or 0)
						add(config.name, dealer.team, config.maxSpeed, tier)
					end
				end
			end
			table.sort(Vehicles.list, function(a, b)
				if a.tier ~= b.tier then
					return a.tier < b.tier
				elseif Vehicles.speed[a.name] ~= Vehicles.speed[b.name] then
					return Vehicles.speed[a.name] > Vehicles.speed[b.name]
				end
				return a.name < b.name
			end)
		end

		function Vehicles.names(job)
			local names = {}
			for _, department in ipairs(job.departments) do
				local suffix = job.suffix or " " .. department
				for _, entry in ipairs(Vehicles.list) do
					if entry.team == job.team and entry.name:sub(-#suffix) == suffix and not table.find(names, entry.name) then
						names[#names + 1] = entry.name
					end
				end
			end
			return names
		end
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

		function Move.drive(vehicle, seat, frames, speed, alive, halt)
			Move.stop()
			local ticket = Move.ticket
			local roots = {}
			for _, part in ipairs(vehicle:GetDescendants()) do
				if part:IsA("BasePart") then
					roots[part.AssemblyRootPart or part] = true
				end
			end
			local function still()
				for part in pairs(roots) do
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
			local function live()
				return alive() and Move.ticket == ticket and seat.Parent ~= nil and seat.Occupant ~= nil
			end
			local function going()
				return live() and not (halt and halt())
			end
			local proxy = Instance.new("CFrameValue")
			proxy.Value = seat.CFrame
			local conn = proxy.Changed:Connect(function(value)
				if live() then
					vehicle:PivotTo(value * seat.CFrame:Inverse() * vehicle:GetPivot())
					still()
				end
			end)
			local late = 0
			for _, frame in ipairs(frames) do
				if not going() then
					break
				end
				local from = proxy.Value.Position
				local duration = (frame.Position - from).Magnitude / speed - late
				late = -duration
				proxy.Value = CFrame.new(from) * frame.Rotation
				if duration > 0.02 then
					Move.tween = TweenService:Create(proxy, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Value = frame})
					Move.tween:Play()
					local finish = os.clock() + duration
					while going() and os.clock() < finish do
						task.wait()
					end
					late = math.clamp(os.clock() - finish, 0, 0.05)
					dropTween()
				end
				if going() then
					proxy.Value = frame
				end
			end
			conn:Disconnect()
			proxy:Destroy()
			if seat.Parent then
				still()
			end
			return live()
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
			Seq.queue[#Seq.queue + 1] = {owner = current.owner, priority = 1, run = current.run, enabled = current.enabled, moves = current.moves, created = current.created, timeout = current.timeout, requeued = true}
		end
		return Seq.submit(job)
	end

	function Seq.clear()
		Seq.cancel(function()
			return true
		end)
		Seq.origin = nil
		Move.stop()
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

	local say, tutorialActive, rewardState, claimReward, skipTutorial, endShift, moveToSelected, isManualMove, orchestrate, bindEvents, driveInfo

	do
		local Teams = game:GetService("Teams")
		local blacklist = {}

		function say(text)
			notify("Emergency Hamburg", text)
		end

		local function banned(key)
			return (blacklist[key] or 0) > os.clock()
		end

		local function ban(key, duration)
			blacklist[key] = os.clock() + (duration or K.BlacklistTime)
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
				sent = fireWhenReady("Interact", alive, part, info.id, "stop")
			elseif fireWhenReady("Interact", alive, part, info.id, "start") then
				if pause(info.hold + 0.3, function()
					return alive() and part.Parent ~= nil
				end) then
					sent = fireWhenReady("Interact", alive, part, info.id, "stop")
				else
					fireWhenReady("Interact", always, part, info.id, "cancel")
				end
			end
			return sent == true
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

		local function holdTool(alive, name)
			local function equipped()
				local char = LP.Character
				return char ~= nil and char:FindFirstChild(name) ~= nil
			end
			if not equipped() and fireWhenReady("Equip", alive, name) then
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
				elseif not holdTool(alive, D.RepairTool) then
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

		local function teamFull(name)
			local team = Teams:FindFirstChild(name)
			return team ~= nil and #team:GetPlayers() >= D.TeamLimits[name]
		end

		local function onShift()
			local department = LP:GetAttribute("Department")
			return department ~= nil and department ~= "" and department ~= "Citizen"
		end

		local function startShift(alive, spec, key)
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
						attempt(key)
					end
				end
			elseif alive() then
				S.blocked = spec.team .. " shift point not found"
				ban(key)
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

		local jobStep, driveStep, driveReady

		local function buildDriver()
			local Nav = {atom = nil, seen = {}, done = nil}
			local Scene = {id = nil, since = nil}
			local tried, flip = setmetatable({}, {__mode = "k"}), false

			local function flat(vector)
				local level = Vector3.new(vector.X, 0, vector.Z)
				return level.Magnitude > 0.001 and level.Unit or Vector3.new(0, 0, -1)
			end

			local function spread(a, b)
				return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
			end

			local function routes()
				if not Nav.atom then
					local module = resolve(LP, "PlayerScripts", "Code", "atoms", "navigationAtoms")
					local ok, result = pcall(require, module)
					Nav.atom = ok and type(result) == "table" and result.NavigationAtoms and result.NavigationAtoms.Routes or nil
				end
				if Nav.atom then
					local ok, map = pcall(Nav.atom)
					if ok and type(map) == "table" then
						return map
					end
				end
				return {}
			end

			local function usable(route)
				return type(route) == "table" and type(route.samples) == "table" and #route.samples > 1
			end

			local function worldOf(sample)
				return Vector3.new(D.Map.X - sample.position.Y, 0, sample.position.X + D.Map.Z)
			end

			local function finishOf(route)
				return worldOf(route.samples[#route.samples])
			end

			local function pickRoute(target, id)
				local map, now = routes(), os.clock()
				for key in pairs(Nav.seen) do
					if not map[key] then
						Nav.seen[key] = nil
					end
				end
				local best, score = nil, nil
				for key, route in pairs(map) do
					Nav.seen[key] = Nav.seen[key] or now
					if usable(route) then
						local value = nil
						if key == id then
							value = math.huge
						elseif target then
							local distance = spread(finishOf(route), target)
							value = distance <= D.SceneRange and -distance or nil
						elseif not id then
							value = Nav.seen[key]
						end
						if value and (not score or value > score) then
							best, score = key, value
						end
					end
				end
				if best then
					return best, map[best]
				end
				return nil
			end

			local function groundAt(point, level, ignore)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = ignore
				params.RespectCanCollide = true
				local hit = workspace:Raycast(Vector3.new(point.X, level + 8, point.Z), Vector3.new(0, -40, 0), params)
				return hit and hit.Position.Y or level
			end

			local function ignoreList(vehicle)
				return {workspace:FindFirstChild("Vehicles") or vehicle, LP.Character}
			end

			local function rideHeight(vehicle, seat)
				local height = seat.Position.Y - groundAt(seat.Position, seat.Position.Y, ignoreList(vehicle))
				return (height >= 1 and height <= 15) and height or 4
			end

			local function follow(vehicle, seat, speed, alive, trim, target, id)
				local key, route = pickRoute(target, id)
				if not key then
					return nil
				end
				local finish, stamp = finishOf(route), route.startTime
				local points = {}
				for i, sample in ipairs(route.samples) do
					points[i] = worldOf(sample)
				end
				while trim and #points > 0 and spread(points[#points], finish) < trim do
					table.remove(points)
				end
				local index, near = 1, math.huge
				for i, point in ipairs(points) do
					local distance = spread(point, seat.Position)
					if distance < near then
						index, near = i, distance
					elseif distance > near + 40 then
						break
					end
				end
				local here, following = points[index], points[index + 1]
				if following and (following - here):Dot(Vector3.new(seat.Position.X - here.X, 0, seat.Position.Z - here.Z)) > 0 then
					index = index + 1
				end
				local function changed()
					local current = routes()[key]
					if usable(current) then
						return current.startTime ~= stamp and spread(finishOf(current), finish) > 10
					end
					return spread(seat.Position, finish) > D.SceneRange
				end
				local height = rideHeight(vehicle, seat)
				local level, ignore = seat.Position.Y - height, ignoreList(vehicle)
				while index <= #points and alive() do
					local frames, previous, length = {}, seat.Position, 0
					while index <= #points and length < 150 do
						level = groundAt(points[index], level, ignore)
						local point = Vector3.new(points[index].X, level + height, points[index].Z)
						if spread(point, previous) > 0.5 then
							frames[#frames + 1] = CFrame.lookAt(point, point + flat(point - previous))
							length = length + (point - previous).Magnitude
							previous = point
						end
						index = index + 1
					end
					if not Move.drive(vehicle, seat, frames, speed, alive, changed) or changed() then
						return false
					end
				end
				return alive(), finish
			end

			local function park(vehicle, seat, zone, speed, alive)
				local box = vehicle:GetBoundingBox()
				local center = seat.CFrame:PointToObjectSpace(box.Position)
				local axis = flat(zone.Size.X > zone.Size.Z and zone.CFrame.RightVector or zone.CFrame.LookVector)
				if (axis:Dot(seat.CFrame.LookVector) < 0) ~= flip then
					axis = -axis
				end
				local rotation = CFrame.lookAt(Vector3.zero, axis)
				local at = zone.Position - rotation:VectorToWorldSpace(center)
				local ignore = ignoreList(vehicle)
				ignore[#ignore + 1] = zone
				local height = groundAt(zone.Position, zone.Position.Y, ignore) + rideHeight(vehicle, seat)
				return Move.drive(vehicle, seat, {rotation + Vector3.new(at.X, height, at.Z)}, speed, alive)
			end

			local function jobTarget(job)
				for _, part in ipairs(CollectionService:GetTagged(D.DestinationTag)) do
					local names = part:GetAttribute("EnabledPlayers")
					if type(names) == "string" and names:find('"' .. LP.Name .. '"', 1, true) then
						return part.Position, part
					end
				end
				local folder = ReplicatedStorage:FindFirstChild("AdditionalNavigationTargets")
				for _, target in ipairs(folder and folder:GetChildren() or {}) do
					if target:GetAttribute("NavigationPlayer" .. LP.UserId) == true and target:GetAttribute("NavigationEnabled") == true and target:GetAttribute("NavigationBehaviour") == "automatic" then
						local label = tostring(target:GetAttribute("NavigationNameKey")) .. tostring(target:GetAttribute("NavigationName"))
						local offset = target:GetAttribute("NavigationOffset")
						if (job.cargo and label:lower():find("delivery")) or (not job.cargo and offset and offset.Y == 5) then
							return positionOf(target)
						end
					end
				end
				return nil
			end

			local function waitRoute(alive)
				S.job = "Waiting for route line"
				pause(1, alive)
			end

			local function deliver(job, vehicle, seat, position, speed, alive)
				local _, zone = jobTarget(job)
				local arrived = follow(vehicle, seat, speed, alive, zone and D.ParkDistance or nil, position)
				if arrived == nil and spread(seat.Position, position) > D.ParkDistance * 2 then
					waitRoute(alive)
					return
				elseif arrived == false then
					return
				end
				_, zone = jobTarget(job)
				if zone and not park(vehicle, seat, zone, speed, alive) then
					return
				end
				if not waitFor(20, alive, function()
					local now = jobTarget(job)
					return now == nil or (now - position).Magnitude > 8
				end) and alive() then
					flip = not flip
					S.blocked = "Stop not accepted, turning around"
				end
			end

			local function hitch(job, vehicle, seat, position, speed, alive)
				if spread(seat.Position, position) > D.HitchRange then
					local arrived = follow(vehicle, seat, speed, alive, D.HitchRange * 0.6, position)
					if arrived == nil then
						waitRoute(alive)
					elseif arrived and spread(seat.Position, position) > D.HitchRange then
						local goal = position - flat(position - seat.Position) * (D.HitchRange * 0.6)
						local level = seat.Position.Y
						local lift = Vector3.new(0, D.Lift, 0)
						local frame = CFrame.lookAt(Vector3.new(goal.X, level, goal.Z), Vector3.new(position.X, level, position.Z))
						Move.drive(vehicle, seat, {seat.CFrame + lift, frame + lift, frame}, speed, alive)
					end
					return
				end
				local folder = workspace:FindFirstChild("Vehicles")
				local trailer, best = nil, D.HitchRange
				for _, model in ipairs(CollectionService:GetTagged(D.TrailerTag)) do
					local connector = model:FindFirstChild("Connector")
					if connector and model:IsDescendantOf(workspace) and not (folder and model:IsDescendantOf(folder)) then
						local distance = (connector.Position - position).Magnitude
						if distance <= best then
							trailer, best = model, distance
						end
					end
				end
				local function attached()
					return vehicle:FindFirstChild("Trailer") ~= nil
				end
				if not trailer or tried[trailer] then
					S.blocked = trailer and "Reverse under the trailer manually" or "Trailer not found"
					waitFor(15, alive, attached)
				else
					local connector = trailer.Connector.Position
					local box, size = vehicle:GetBoundingBox()
					local center = seat.CFrame:PointToObjectSpace(box.Position)
					local forward = flat(connector - trailer:GetBoundingBox().Position)
					local rotation = CFrame.lookAt(Vector3.zero, forward)
					local level = seat.Position.Y
					local function frame(point)
						local at = point - rotation:VectorToWorldSpace(center)
						return rotation + Vector3.new(at.X, level, at.Z)
					end
					local lift = Vector3.new(0, D.Lift, 0)
					local stage = frame(connector + forward * (math.max(size.X, size.Z) / 2 + 6))
					if Move.drive(vehicle, seat, {seat.CFrame + lift, stage + lift, stage}, speed, alive) then
						Move.drive(vehicle, seat, {frame(connector)}, D.ReverseSpeed, alive, attached)
					end
					if not waitFor(3, alive, attached) and alive() then
						tried[trailer] = true
					end
				end
				if attached() then
					waitFor(5, alive, function()
						local now = jobTarget(job)
						return now ~= nil and (now - position).Magnitude > 8
					end)
				end
			end

			local function acceptDelivery(alive)
				local state = storeState()
				local list = Cache.deliveries
				if state and state.deliverySystem then
					list = state.deliverySystem.showDeliveries
				end
				if type(list) ~= "table" then
					return
				end
				local best, score = nil, -1
				for _, offer in pairs(list) do
					local value = (tonumber(offer.reward) or 0) / math.max(0.1, (tonumber(offer.startDistance) or 0) + (tonumber(offer.distance) or 0))
					if type(offer.id) == "string" and value > score then
						best, score = offer, value
					end
				end
				if best then
					local ok, accepted = invoke("AcceptDelivery", alive, best.id)
					if ok and accepted then
						Cache.deliveries = nil
					elseif alive() then
						S.blocked = "Delivery not accepted"
					end
					pause(1, alive)
				end
			end

			local function dismount(alive)
				local _, hum = getCharacter()
				if hum and hum.SeatPart then
					hum.Sit = false
					hum.Jump = true
					waitFor(3, alive, function()
						return hum.SeatPart == nil
					end)
				end
				return hum ~= nil and hum.SeatPart == nil
			end

			local function suffixOf(job, department)
				return job.suffix or " " .. department
			end

			local function ownVehicle()
				local vehicle = resolve(workspace, "Vehicles", LP.Name)
				local seat = vehicle and vehicle:FindFirstChild("DriveSeat")
				if not seat then
					return nil
				end
				local config = LP:GetAttribute("VehicleConfig")
				return vehicle, seat, Vehicles.speed[config] or K.FallbackSpeed, config
			end

			local function seated()
				local vehicle, seat, speed = ownVehicle()
				local _, hum = getCharacter()
				if seat and hum and hum.SeatPart == seat then
					return vehicle, seat, speed
				end
				return nil
			end

			local function jobVehicle(job, department)
				local vehicle, seat, speed, config = ownVehicle()
				local suffix = suffixOf(job, department)
				if vehicle and type(config) == "string" and config:sub(-#suffix) == suffix then
					return vehicle, seat, speed
				end
				return nil
			end

			local function spawnVehicle(key, job, department, alive)
				local suffix = suffixOf(job, department)
				local function fits(name)
					return type(name) == "string" and name:sub(-#suffix) == suffix
				end
				local name = S.car[key]
				if not fits(name) then
					for _, entry in ipairs(Vehicles.list) do
						if entry.team == job.team and fits(entry.name) then
							name = entry.name
							break
						end
					end
				end
				if not fits(name) then
					S.blocked = "Spawn a vehicle first"
					pause(3, alive)
					return
				end
				if not ready("SpawnVehicle") then
					S.blocked = "Vehicle spawn cooldown"
					pause(3, alive)
					return
				end
				local function find()
					return nearest(D.Interact.Dealer.tag, function(part)
						return part:GetAttribute("Team") == job.team
					end)
				end
				dismount(alive)
				local dealer = find()
				if not dealer then
					local position = placePosition(job.place)
					if position then
						stream(position)
						Move.to(groundPoint(position), {alive = alive})
						waitFor(3, alive, function()
							dealer = find()
							return dealer ~= nil
						end)
					end
				end
				if dealer and approach(dealer, alive) then
					interact(dealer, D.Interact.Dealer, alive)
					Move.stop()
					if pause(1, alive) and gate("SpawnVehicle", name) then
						if not waitFor(K.InvokeTimeout * 2, alive, function()
							return jobVehicle(job, department) ~= nil
						end) and alive() then
							S.blocked = "Vehicle did not spawn"
							attempt(key .. "Job")
						end
					end
				elseif alive() then
					S.blocked = "Vehicle spawn point not found"
					attempt(key .. "Job")
				end
			end

			local function board(seat, alive, name)
				local _, hum = getCharacter()
				if dismount(alive) and approach(seat, alive, 5) then
					interact(seat, D.Interact.Seat, alive)
					Move.stop()
					if not waitFor(K.InvokeTimeout, alive, function()
						return hum.SeatPart == seat
					end) and alive() then
						S.blocked = "Could not enter the vehicle"
						attempt(name)
					end
				elseif alive() then
					S.blocked = "Vehicle out of reach"
					attempt(name)
				end
			end

			local function burning(around)
				local folder = resolve(workspace, "Emergencies", "Fire")
				local best, bestDistance = nil, math.huge
				for _, part in ipairs(folder and folder:GetDescendants() or {}) do
					if part:IsA("BasePart") and (tonumber(part:GetAttribute("Strength")) or 0) > 0 and not banned(part) and spread(part.Position, around) <= D.SceneRange then
						local distance = distanceTo(part.Position)
						if distance < bestDistance then
							best, bestDistance = part, distance
						end
					end
				end
				return best
			end

			local function hoseLine()
				local char = LP.Character
				local tool = char and char:FindFirstChild(D.HoseTool)
				local handle = tool and tool:FindFirstChild("Handle")
				return handle and handle:FindFirstChildOfClass("Beam"), tool
			end

			local function connected()
				return hoseLine() ~= nil
			end

			local function spray(flame, alive, range)
				local _, _, root = getCharacter()
				if math.abs(spread(root.Position, flame.Position) - range) > 6 then
					Move.to(groundPoint(flame.Position + flat(root.Position - flame.Position) * range), {alive = alive})
				end
				Move.face(flame.Position)
				local _, tool = hoseLine()
				if not tool or not fireWhenReady("FireHose", alive, tool, true) then
					return false
				end
				local start = flame:GetAttribute("Strength") or 0
				local last, since = start, os.clock()
				while alive() and connected() and (flame:GetAttribute("Strength") or 0) > 0 and os.clock() - since < 5 do
					task.wait(0.2)
					local now = flame:GetAttribute("Strength")
					if now and now < last then
						last, since = now, os.clock()
					end
					Move.face(flame.Position)
				end
				fireWhenReady("FireHose", always, tool, false)
				return (flame:GetAttribute("Strength") or 0) < start
			end

			local function extinguish(around, alive)
				local flame = burning(around)
				if not flame or not has("FireHose", "Equip", "Unequip") then
					return false
				end
				if not dismount(alive) or not holdTool(alive, D.HoseTool) then
					S.blocked = D.HoseTool .. " not available"
					return false
				end
				if not connected() then
					local hydrant = nearest(D.Interact.Hydrant.tag, function(part)
						return spread(part.Position, flame.Position) <= D.HydrantRange
					end)
					if hydrant and approach(hydrant, alive) then
						interact(hydrant, D.Interact.Hydrant, alive)
						waitFor(3, alive, connected)
					end
					if not connected() then
						S.blocked = "No hydrant connected"
						return false
					end
				end
				while flame and alive() and connected() do
					if not (spray(flame, alive, D.SprayRange) or spray(flame, alive, D.SprayRange / 2)) and alive() then
						ban(flame)
					end
					flame = burning(around)
				end
				if alive() and not burning(around) then
					local line = hoseLine()
					local hydrant = line and line.Attachment1 and line.Attachment1.Parent
					if hydrant and approach(hydrant, alive) then
						interact(hydrant, D.Interact.Hydrant, alive)
					end
					fireWhenReady("Unequip", alive)
				end
				return true
			end

			local function heal(around, alive)
				for _, part in ipairs(CollectionService:GetTagged(D.Interact.Heal.tag)) do
					local body, position = part.Parent, positionOf(part)
					if body and body ~= LP.Character and position and part:IsDescendantOf(workspace) and not banned(part) and spread(position, around) <= D.SceneRange then
						for _, item in ipairs(D.Medical) do
							if body:GetAttribute(item[2]) == true and has("Equip") then
								if dismount(alive) and holdTool(alive, item[1]) and approach(part, alive) then
									interact(part, D.Interact.Heal, alive)
								else
									S.blocked = item[1] .. " not available"
								end
								ban(part)
								return true
							end
						end
					end
				end
				return false
			end

			local function fix(around, alive)
				for _, kind in ipairs({"Light", "Crossing"}) do
					local part = findRepair(kind)
					local position = part and positionOf(part)
					if position and spread(position, around) <= D.SceneRange and has("Equip") and dismount(alive) then
						repair(kind, alive)
						return true
					end
				end
				return false
			end

			local function spotOf(id)
				if not id then
					return nil
				end
				for _, target in ipairs(CollectionService:GetTagged(D.NavigationTag)) do
					if target:GetAttribute("NavigationId") == id then
						return positionOf(target)
					end
				end
				local route = routes()[id]
				return usable(route) and finishOf(route) or nil
			end

			local function findIncident(unit)
				local best, chosen, bestDistance = nil, nil, math.huge
				for id, incident in pairs(incidentList()) do
					local info = type(incident) == "table" and incident.info
					if info and incident.state == "active" and not banned("scene" .. id) then
						local units = incident.respondingUnits and incident.respondingUnits[unit] or {}
						if table.find(units, LP.UserId) then
							return id, incident, true
						end
						local wanted = info.requestedUnits and info.requestedUnits[unit]
						if wanted and #units < wanted and info.affectedPlayer ~= LP.UserId and (not info.visibleTo or table.find(info.visibleTo, LP.UserId)) then
							local spot = spotOf(incident.navigationTargetId)
							local distance = spot and distanceTo(spot) or 1e9
							if distance < bestDistance then
								best, chosen, bestDistance = id, incident, distance
							end
						end
					end
				end
				return best, chosen, false
			end

			local function respond(key, department, vehicle, seat, speed, alive)
				local unit = D.Units[department]
				local id, incident, joined = findIncident(unit)
				if not id then
					S.job = "Waiting for incidents"
					pause(3, alive)
					return
				end
				if not joined then
					S.job = "Joining incident"
					if has("JoinIncident") and fireWhenReady("JoinIncident", alive, id) then
						if not waitFor(K.InvokeTimeout, alive, function()
							local now = incidentList()[id]
							return now ~= nil and now.respondingUnits ~= nil and table.find(now.respondingUnits[unit] or {}, LP.UserId) ~= nil
						end) and alive() then
							ban("scene" .. id)
						end
					else
						pause(3, alive)
					end
					return
				end
				if Scene.id ~= id then
					Scene.id, Scene.since = id, nil
				end
				local _, hum, root = getCharacter()
				local spot = spotOf(incident.navigationTargetId)
				if (not spot and not Scene.since) or (spot and spread(root.Position, spot) > D.SceneRange * (Scene.since and 3 or 1)) then
					if hum.SeatPart ~= seat then
						S.job = "Entering vehicle"
						board(seat, alive, key .. "Job")
					else
						S.attempts[key .. "Job"] = nil
						S.job = "Driving to incident"
						local arrived = follow(vehicle, seat, speed, alive, D.ParkDistance, spot, incident.navigationTargetId)
						if arrived == nil then
							waitRoute(alive)
						elseif arrived then
							Scene.since = os.clock()
						end
					end
					return
				end
				Scene.since = Scene.since or os.clock()
				S.job = "On scene"
				local around, worked = spot or root.Position, false
				if key == "Fire" then
					if D.HoseDepartments[department] then
						worked = extinguish(around, alive)
					else
						worked = heal(around, alive)
					end
				elseif key == "HARS" then
					worked = fix(around, alive)
				end
				if not worked then
					if key ~= "Police" and S.blocked == "None" then
						S.blocked = "Nothing to do at this scene"
					end
					pause(3, alive)
				end
				if os.clock() - Scene.since > K.SceneTime then
					gate("LeaveIncident", id)
					ban("scene" .. id, K.SceneBan)
				end
			end

			function jobStep(alive, key)
				local job = D.Jobs[key]
				local department = S.sel[key] or job.departments[1]
				local _, hum = getCharacter()
				if not hum then
					return
				end
				if onShift() and LP:GetAttribute("Department") ~= department then
					S.job, S.blocked = "Waiting", "End your current shift first"
					pause(3, alive)
				elseif not onShift() then
					S.job = "Starting shift"
					if teamFull(job.team) then
						S.blocked = "Team is full"
						pause(3, alive)
					elseif not ready("StartShift") then
						S.blocked = "Shift cooldown"
						pause(3, alive)
					else
						dismount(alive)
						startShift(alive, {team = job.team, department = department, place = job.place}, key .. "Job")
					end
				else
					local vehicle, seat, speed = jobVehicle(job, department)
					if not vehicle then
						S.job = "Getting vehicle"
						spawnVehicle(key, job, department, alive)
					elseif job.responds then
						respond(key, department, vehicle, seat, speed, alive)
					elseif hum.SeatPart ~= seat then
						S.job = "Entering vehicle"
						board(seat, alive, key .. "Job")
					else
						S.attempts[key .. "Job"] = nil
						if job.cargo then
							acceptDelivery(alive)
						end
						local position = jobTarget(job)
						if not position then
							S.job = "Waiting for a job"
							pause(2, alive)
						elseif job.cargo and not vehicle:FindFirstChild("Trailer") then
							S.job = "Driving to trailer"
							hitch(job, vehicle, seat, position, speed, alive)
						else
							S.job = job.cargo and "Delivering" or "Driving to stop"
							deliver(job, vehicle, seat, position, speed, alive)
						end
					end
				end
			end

			function driveInfo()
				return seated() ~= nil, pickRoute() ~= nil
			end

			function driveReady()
				local _, seat = seated()
				if not seat then
					S.drive = "Sit in your vehicle"
					return false
				end
				local key, route = pickRoute()
				if not key then
					S.drive = "Waiting for a route line"
					return false
				end
				local finish = finishOf(route)
				if Nav.done and spread(finish, Nav.done) < 10 and spread(seat.Position, finish) < D.ParkDistance * 2 then
					S.drive = "Arrived"
					return false
				end
				return true
			end

			function driveStep(alive)
				local vehicle, seat, speed = seated()
				if vehicle then
					S.drive = "Driving"
					local arrived, finish = follow(vehicle, seat, speed, alive)
					if arrived then
						Nav.done, S.drive = finish, "Arrived"
					end
				end
			end
		end

		buildDriver()

		local Actions = {}

		local function action(name, priority, canRun, run)
			Actions[#Actions + 1] = {name = name, priority = priority, resources = {move = true}, canRun = canRun, run = run}
		end

		action("Tutorial", 2, function()
			local data = tutorialActive()
			if not data then
				return false
			end
			if data.type ~= "criminal" then
				if activeJob() then
					return false
				end
				local ready = driveReady()
				if not ready then
					S.blocked = "Tutorial: " .. S.drive
				end
				return ready
			end
			return teamName() == "Citizen" and (data.currentTask or 0) < 4 and has("Interact", "Punch", "Unequip")
		end, function(alive)
			local data = tutorialActive()
			if data and data.type ~= "criminal" then
				driveStep(alive)
			else
				runTutorial(alive)
			end
		end)
		Actions[#Actions].timeout = K.DriveTimeout

		action("PickCash", 1, function()
			return teamName() == "Citizen" and has("Interact") and ownDrop() ~= nil
		end, function(alive)
			local drop = ownDrop()
			if drop then
				collectDrop(drop, alive)
			end
		end)

		action("Shift", 1, function()
			local yields = not S.flags.Shift and (isEnabled("RobRegisters") or isEnabled("CollectLoot"))
			return teamName() == "Citizen" and not onShift() and not yields and not banned("Shift") and not teamFull(D.MechanicShift.team) and has("Interact", "StartShift") and ready("StartShift")
		end, function(alive)
			startShift(alive, D.MechanicShift, "Shift")
		end)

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

		for _, key in ipairs(D.JobOrder) do
			action(key .. "Job", 1, function()
				return healthy() and not banned(key .. "Job") and has("Interact", "StartShift", "SpawnVehicle")
			end, function(alive)
				jobStep(alive, key)
			end)
			Actions[#Actions].resources.move = false
			Actions[#Actions].timeout = K.DriveTimeout
		end

		action("Drive", 1, driveReady, driveStep)
		Actions[#Actions].resources.move = false
		Actions[#Actions].timeout = K.DriveTimeout

		local function allowed(name)
			if not isEnabled(name) or S.paused[name] then
				return false
			end
			if name == "Tutorial" then
				return true
			end
			local job = activeJob()
			if tutorialBlocks() then
				return false
			end
			return not job or job == "Criminal" or name == job
		end

		function orchestrate()
			for _, entry in ipairs(Actions) do
				local name = entry.name
				if allowed(name) and not Seq.find(name) and entry.canRun() then
					Seq.submit({owner = name, priority = entry.priority, moves = entry.resources.move, timeout = entry.timeout, run = entry.run, enabled = function()
						return allowed(name)
					end})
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
			return job.owner == "ManualClick" or job.owner == "MoveSelected"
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

	local Refs = {toggles = {}, auto = {}, text = {}, jobs = {}, status = {}}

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
				for flag in pairs(key == "Master" and Chain or key == "Criminal" and Crime or {}) do
					S.paused[flag], S.attempts[flag] = nil, nil
				end
				S.paused[key], S.attempts[key] = nil, nil
			elseif table.find(JobFlags, key) then
				for flag, other in pairs(Refs.jobs) do
					if flag ~= key and S.flags[flag] then
						S.flags[flag] = false
						pcall(other.Set, false)
					end
				end
			end
		end, description)
		S.flags[key] = object.State() == true
		Refs.toggles[#Refs.toggles + 1] = object
		if table.find(JobFlags, key) then
			Refs.jobs[key] = object
		end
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
		farmToggle(tab, "Auto Drive To Target", "Drive", false, "Can trigger speed fines")
		Refs.drive = paragraph(tab, "Drive Status", "Seated: No\nRoute line: No")
		farmToggle(tab, "Auto Progress", "Master", false)
		Refs.farm = paragraph(tab, "Farm Status", "Action: None")
	end

	local function buildJob(tab, key)
		local job = D.Jobs[key]
		if job.pick then
			choose(tab, job.pick, key .. "Department", job.departments, job.departments[1], function(value)
				S.sel[key] = value
			end)
		end
		local names = Vehicles.names(job)
		if #names > 0 then
			choose(tab, "Vehicle", key .. "Car", names, names[1], function(value)
				S.car[key] = value
			end)
		end
		farmToggle(tab, "Auto " .. job.title, key .. "Job", false, job.note or "Can trigger speed fines")
		button(tab, "End Shift", "End", endShift)
		Refs.status[key .. "Job"] = paragraph(tab, job.title .. " Status", "Off")
		if key == "HARS" then
			tab:CreateSection("Repairs")
			for _, entry in ipairs({{"Auto Start Mechanic Shift", "Shift"}, {"Auto Repair Traffic Lights", "Lights"}, {"Auto Repair Rail Crossings", "Crossings"}}) do
				farmToggle(tab, entry[1], entry[2], false)
			end
		end
	end

	local function buildCriminal(tab)
		farmToggle(tab, "Auto Criminal", "Criminal", false, "Adds wanted level")
		farmToggle(tab, "Auto Pick Up Own Cash", "PickCash", false)
		farmToggle(tab, "Auto Collect Loot", "CollectLoot", false, "Adds wanted level")
		farmToggle(tab, "Auto Rob Cash Registers", "RobRegisters", false, "Adds wanted level")
		Refs.status.Criminal = paragraph(tab, "Criminal Status", "Off")
	end

	local function nextGoal()
		local team, money, xp = teamName(), playerData("money"), playerData("xp")
		local lines = {"Team: " .. team}
		if type(money) == "number" then
			lines[#lines + 1] = "Money: " .. commas(money)
		end
		local value = type(xp) == "table" and xp[team]
		if type(value) == "number" then
			local rank = 1
			for index, need in ipairs(D.Rank.xp) do
				if value >= need then
					rank = index
				end
			end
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
				lines[2] = "Driving steps: sit in your car, the route line is followed"
			end
		end
		if tutorialActive() then
			lines[#lines + 1] = "Skips: Skip Tutorial (game's own control), Auto Tutorial (normal play)"
		end
		lines[#lines + 1] = "Blocked: " .. (S.paused.Tutorial and "Tutorial paused" or S.blocked)
		return table.concat(lines, "\n")
	end

	local function buildProgress(tab)
		Refs.goal = paragraph(tab, "Next Goal", "Waiting for player data")
	end

	local function buildSkip(tab)
		Refs.auto[#Refs.auto + 1] = farmToggle(tab, "Auto Claim Free Rewards", "Reward", true)
		Refs.reward = paragraph(tab, "Reward Status", "Waiting for player data")
	end

	local function buildTutorial(tab)
		Refs.tutorial = tab
		Refs.auto[#Refs.auto + 1] = farmToggle(tab, "Auto Tutorial", "Tutorial", true)
		button(tab, "Skip Tutorial", "Skip", function()
			local data = tutorialActive()
			local info = data and D.Tutorial[data.type]
			UI:ConfirmationAction({Title = "Skip Tutorial", Message = "This cancels the tutorial. You lose its reward: " .. (info and info.reward or "the completion reward") .. ".", ConfirmText = "Skip", CancelText = "Keep", OnConfirm = skipTutorial})
		end)
		Refs.progress = paragraph(tab, "Tutorial Status", "Waiting for player data")
		pcall(function()
			tab.Frame.Visible = false
		end)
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

	local function buildTeleport(tab)
		choose(tab, "Movement Method", "Movement", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(value)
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
		local path = toggle(tab, "Use Pathfinding", "PathMove", true, function(state)
			S.opt.Path = state == true
		end)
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
		end)
	end

	local function jobStatus(flag)
		if not S.flags[flag] then
			return "Off"
		end
		if flag == "Criminal" then
			return teamName() == "Citizen" and "Action: " .. S.action or "End your shift first"
		end
		if S.paused[flag] then
			return "Paused: turn it off and on again"
		end
		return "Step: " .. S.job .. "\nBlocked: " .. S.blocked
	end

	local function refresh()
		local seated, route = driveInfo()
		put(Refs.drive, "Seated: " .. (seated and "Yes" or "No") .. "\nRoute line: " .. (route and "Yes" or "No") .. "\nState: " .. (S.flags.Drive and S.drive or "Off"))
		put(Refs.farm, "Action: " .. S.action .. "\nBlocked: " .. S.blocked)
		for flag, controller in pairs(Refs.status) do
			put(controller, jobStatus(flag))
		end
		put(Refs.goal, nextGoal())
		put(Refs.reward, "Community reward (" .. commas(D.Reward.amount) .. "): " .. S.reward)
		put(Refs.progress, progressText())
		put(Refs.power, Power.report())
		local show = tutorialActive() ~= nil
		pcall(function()
			Refs.tutorial.Frame.Visible = show
		end)
	end

	local function newTab(name)
		local tab = Window:CreateTab(name)
		Handle.Tabs[#Handle.Tabs + 1] = tab
		Handle.Tab = Handle.Tab or tab
		return tab
	end

	local function setup()
		buildStats(newTab("Statistics"))
		pcall(Vehicles.load)
		buildFarm(newTab("Auto Farm"))
		for _, key in ipairs(D.JobOrder) do
			buildJob(newTab(D.Jobs[key].title), key)
		end
		buildCriminal(newTab("Criminal"))
		buildProgress(newTab("Progress"))
		buildSkip(newTab("Progress Skip"))
		buildTutorial(newTab("Tutorial"))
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