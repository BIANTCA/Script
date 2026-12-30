local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local Lighting = game:GetService("Lighting")
	local CollectionService = game:GetService("CollectionService")
	local PathfindingService = game:GetService("PathfindingService")
	local LP = Players.LocalPlayer

	local H = {Tabs = {}, Tab = nil, Unloaded = false}
	local cleanups, gens = {}, {}

	local function onCleanup(fn) cleanups[#cleanups + 1] = fn end
	local function track(conn) onCleanup(function() conn:Disconnect() end) return conn end

	function H.Unload()
		if H.Unloaded then return end
		H.Unloaded = true
		for k in pairs(gens) do gens[k] += 1 end
		for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
		table.clear(cleanups)
	end

	local env = _G
	pcall(function() if typeof(getgenv) == "function" then env = getgenv() end end)
	if env.RaceClickerFrameworkCleanup then pcall(env.RaceClickerFrameworkCleanup) end
	env.RaceClickerFrameworkCleanup = H.Unload

	local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, MaxAttempts = 2, PowerStepCap = 150, StartLine = -62, MaxRebirths = 275, HighscoreGate = 4000}

	local S = {
		flags = {}, anim = {}, saver = {}, paused = {}, fails = {},
		status = "Idle", action = "None", moveMethod = "Click To Move", tweenMult = 1, arrival = 4, moveTimeout = 15,
		marker = true, path = false, clickDest = false, buildTime = 5, budget = 1, egg = "Best Affordable", amount = "1",
		upgrades = {}, destination = "Spawn", fpsCap = "Default",
		winMethod = "Remote", winDelay = 1,
	}

	local GameData = {
		RebirthPrices = {5e4,75e3,1e5,25e4,5e5,1e6,25e5,5e6,1e7,25e6,5e7,75e6,1e8,15e7,25e7,35e7,5e8,75e7,1e9,125e7,15e8,2e9,25e8,3e9,4e9,5e9,6e9,7e9,8e9,9e9,1e10,2e10,4e10,8e10,15e10,2e11,3e11,45e10,6e11,75e10,85e10,1e12,12e11,14e11,17e11,2e12,24e11,27e11,31e11,34e11,37e11,44e11,47e11,55e11,6e12,67e11,77e11,82e11,87e11,1e13,14e12,17e12,2e13,22e12,24e12,27e12,3e13,32e12,34e12,37e12,38e12,4e13,42e12,44e12,47e12,5e13,52e12,55e12,57e12,6e13,64e12,67e12,7e13,74e12,77e12,78e12,82e12,84e12,87e12,9e13,94e12,97e12,1e14,107e12,11e13,114e12,117e12,12e13,125e12,127e12,13e13,133e12,136e12,14e13,144e12,147e12,15e13,153e12,157e12,16e13,163e12,167e12,17e13,174e12,178e12,181e12,185e12,19e13,193e12,196e12,2e14,203e12,205e12,208e12,21e13,213e12,216e12,22e13,225e12,23e13,235e12,24e13,25e13,26e13,27e13,28e13,29e13,3e14,315e12,33e13,35e13,37e13,4e14,43e13,46e13,5e14,54e13,58e13,63e13,7e14,78e13,87e13,97e13,11e14,115e13,13e14,15e14,2e15,25e14,35e14,5e15,7e15,9e15,11e15,14e15,17e15,2e16,25e15,3e16,35e15,4e16,45e15,5e16,6e16,7e16,8e16,9e16,1e17,115e15,13e16,15e16,2e17,375e15,5e17,7e17,9e17,115e16,14e17,17e17,2e18,23e17,26e17,29e17,32e17,35e17,4e18,45e17,5e18,55e17,6e18,65e17,7e18,75e17,8e18,85e17,9e18,95e17,1e19,11e18,12e18,13e18,14e18,15e18,16e18,17e18,18e18,19e18,2e19,21e18,22e18,23e18,24e18,25e18,27e18,29e18,31e18,33e18,35e18,4e19,45e18,5e19,55e18,6e19,65e18,7e19,8e19,9e19,1e20,11e19,12e19,13e19,14e19,15e19,16e19,17e19,18e19,19e19,2e20,215e18,23e19,245e18,26e19,275e18,29e19,305e18,32e19,34e19,36e19,38e19,4e20,42e19,44e19,46e19,48e19,5e20,525e18,55e19,575e18,6e20,625e18,65e19,675e18,7e20,725e18,75e19},
		Eggs = {["Starter01"]={"Home",4},["Starter02"]={"Home",25},["Starter03"]={"Home",175},["Starter04"]={"Home",750},["Pro01"]={"Home",7500},["Pro02"]={"Home",5e4},["Pro03"]={"Home",2e5},["Pro04"]={"Space",85e4},["Space01"]={"Space",25e5},["Ocean01"]={"Ocean",5e6},["Candy01"]={"Candy",75e5},["Hell01"]={"Hell",15e6},["Pirate01"]={"Pirate",25e6},["Castle01"]={"Castle",5e7},["Robot01"]={"Robot",1e8},["Forest01"]={"Forest",2e8},["Circus01"]={"Circus",5e8},["Nuclear01"]={"Nuclear",1e9},["Sky River01"]={"Sky River",2e9},["Theme Park01"]={"Theme Park",4e9},["WaterParkEgg01"]={"Water Park",1e10},["SchoolEgg01"]={"School",25e9},["Bank01"]={"Bank",5e10},["AirportEgg01"]={"Airport",125e9},["ZooWorldEgg01"]={"Zoo World",2e13},["PoolEgg01"]={"Pool",4e13},["IcebergEgg01"]={"Iceberg",8e13},["CoralEgg01"]={"Coral",16e13},["UnderwaterEgg01"]={"Underwater",32e13},["AtlantisEgg01"]={"Atlantis",64e13},["WildWestEgg01"]={"Wild West",13e14},["MineEgg"]={"Mine",26e14},["Toy Egg"]={"Toy",5e15},["Prison Egg"]={"Prison",1e16},["Race Car Egg"]={"Race Track",2e16},["Olympus Egg"]={"Olympus",4e16}},
		Cars = {["Rookie Kart"]={0,0.1},["ATV"]={0,5},["Grim's Car"]={0,1},["Grim Friend"]={0,17},["Skateboard"]={750,0.35},["Scooter"]={2e4,0.65},["Moped"]={1e5,0.95},["Hyper Bike"]={5e5,1.15},["Race Kart"]={2e6,1.35},["Smooth Rider"]={6e6,1.55},["Red Rocket"]={4e7,1.75},["Future Racer"]={5e8,2.05},["Speedy Demon"]={125e7,2.6},["Castle Chariot"]={3e9,3},["Cyborg Racer"]={75e8,3.5},["Jungle Cruiser"]={15e9,4},["Clown Caravan"]={25e9,4.5},["Radiation Racer"]={45e9,5},["Boia Kart"]={25e10,10},["Joyride"]={0,20},["Arcade Yacht"]={0,20},["Arcade Car"]={0,22.5},["Anniversary Car"]={0,21},["Birthday Caravan"]={0,23},["Bike Blaze"]={0,25},["Zheroni"]={0,29.5},["Spooky Car"]={0,32},["Pumpkin Car"]={0,30},["Spooky Wolf"]={0,37},["Skeleton"]={0,40},["Flower"]={0,45},["Burger"]={0,57.6},["NeoRider"]={0,25},["MechaRider"]={0,30},["Galactic Ship"]={0,31.5},["Eleven-Tailed Wolf"]={0,45},["Bumblee Bee"]={0,48},["Butterfly"]={0,60},["Rainbow"]={0,80},["Coconut"]={0,52},["Beachball"]={0,64},["Sun"]={0,96},["Leaf"]={0,56},["Hay Bayle"]={0,80},["Jack O Lantern"]={0,120},["Gegagedigedagedago"]={2e17,50},["Horse"]={5e16,40},["Minecart"]={1e17,46},["Poop"]={0,48},["Emoji"]={0,32},["Cauldron"]={0,2},["Broomstick"]={0,52},["Snowman"]={0,56},["Bank Truck"]={25e11,18},["Police Truck"]={1e12,17},["BlazeRacer"]={0,5.5},["Veloce Luxe"]={0,4.5},["Thunderstrike"]={0,20},["AeroSonic"]={0,2},["Supersonic Elegence"]={0,5},["Quantum Racer"]={0,3.5},["VIP Car"]={0,10},["Turbo Racer"]={0,7},["Velocity GT"]={0,10},["Bumper"]={1e11,6},["Roller Coaster"]={15e10,7},["School Van"]={5e11,11},["Velocity Insecta"]={0,0},["Lava Bike"]={0,2.25},["Lightning Speed"]={0,3.25},["School Bus"]={0,15},["Super Yacht"]={0,20},["Train"]={0,25},["Limo"]={0,17},["Airplane"]={1e13,21},["Private Jet"]={0,33},["Helicopter"]={0,15},["Turkey Rider"]={0,1.9},["Cupid's Ride"]={0,4.2},["Eggspress Speeder"]={0,5.5},["Snow Mobile"]={0,2.25},["Christmas Rider"]={0,2.5},["Santa's Sleigh"]={0,4},["Jetski"]={0,6.5},["Banana Boat"]={0,8.5},["Yacht"]={0,17},["RacerX"]={0,15},["Sunfire Cruiser"]={0,15},["Buggy"]={0,17},["Independence Car"]={0,14},["Ambulance"]={0,9.25},["Speed Blast"]={0,7},["Speedboat"]={0,17},["Neo Velocity"]={0,27},["Silent Bike"]={0,30},["Mammoth"]={0,30},["AquaWave Express"]={0,25},["Ice Sloth"]={1e14,28},["Dolphin Rider"]={5e14,31},["Ocean Explorer"]={1e15,34},["Shark"]={5e15,37},["Atlantis Racer"]={1e16,57},["Snowball"]={0,58},["Sled"]={0,88},["Winter Train"]={0,160},["Christmas Tree"]={0,128},["Semi Truck"]={0,180},["Bike"]={0,0.5},["Space Plow"]={0,210},["Guard"]={0,1},["Prison Transport"]={4e17,60},["Twilight Truck"]={0,25},["Love Rider"]={0,50},["Retro Racer"]={0,64},["UFO"]={0,176},["Moon"]={0,60},["Astronaut"]={0,90},["Galaxy Bike"]={0,128},["Zombie Hoverboard"]={0,230},["Easter Egg"]={0,230},["Dino Car"]={0,82.5},["Ferris Wheel"]={0,192},["Duckie Car"]={0,92},["Bumper Car"]={0,60.8},["Coaster Cart"]={0,140},["Rowboat"]={0,62.4},["Barrel"]={0,96},["Pirate Ship"]={0,152},["Ghost Ship"]={0,216},["Reward Racer"]={0,0},["Golden Piggy Bank"]={0,100},["Doll"]={0,68},["Dalgona Car"]={0,57.6},["Rocket Wheelchair"]={0,200},["Corn Rider"]={0,200},["Dark Matter Hoverboard"]={0,250},["Hieroglyph Hoverboard"]={0,61.6},["Mummy Wrap Mobile"]={0,94},["Pharaoh Limo"]={0,144},["Anubis Cycle"]={0,200},["Rainbow Classic Car"]={0,105},["Classic Car"]={0,72},["Military Heli"]={0,74},["Tank"]={0,110},["Snowglobe"]={0,76},["Christmas Classic Racer"]={0,250},["67 Car"]={0,1.5},["Apex RS-1"]={0,250},["Race Car"]={8e17,80},["Glider"]={0,275},["Monster Truck"]={0,300},["Fantastic Car"]={0,64},["Waddle Mobile"]={0,100},["Bat Racer"]={0,160},["Super Plane"]={0,224},["Ice Glider"]={0,269},["Frostfire Cruiser"]={0,403},["Blizzard Racer"]={0,493},["Mushroom Mobile"]={0,81.6},["Coffin Dragster"]={0,80},["Bone Chopper"]={0,256},["Hearse"]={0,240},["Frost Mobile"]={0,96},["Frost Mammoth"]={0,288},["Glacial Hydra"]={0,384},["Borealis Dragon"]={0,422},["Aurora Sleigh"]={0,106},["Aurora Starwing"]={0,317},["Crunchy Cruiser"]={0,260},["Olympus Chariot"]={16e17,100},["Gingerbread Roadster"]={0,117},["Evergreen Rocket"]={0,225},["Royal Reindeer Sleigh"]={0,464},["North Star Express"]={0,464}},
		Worlds = {["Home"]=0,["Space"]=1,["Ocean"]=2,["Candy"]=4,["Hell"]=9,["Pirate"]=12,["Castle"]=15,["Robot"]=18,["Forest"]=21,["Circus"]=23,["Nuclear"]=26,["Sky River"]=29,["Theme Park"]=31,["Water Park"]=40,["School"]=55,["Bank"]=70,["Airport"]=85,["Zoo World"]=100,["Pool"]=125,["Iceberg"]=135,["Coral"]=145,["Underwater"]=155,["Atlantis"]=175,["Wild West"]=185,["Mine"]=200,["Toy"]=215,["Prison"]=230,["Race Track"]=245,["Olympus"]=260},
		GiftWaits = {300,600,900,1200,1500,1800,2100,2400,2700,3000,3300,3600},
		ShopOrder = {"Wins", "Acceleration", "HatchSpeed", "HatchLuck", "X3Hatch", "+1PetEquip", "+50PetInv", "PetSlots"},
		Checkpoints = {
			{-623, -7159, -10822, -20520, -41060, -68838, -103762, -144859, -176865, -228258, -291007, -362521, -452145},
			{-114488, -144839, -308937, -480382},
			{-158507, -478041},
		},
		FinishX = {-452145, -480382, -524812},
		ShopCosts = {X3Hatch = {14}, ["+1PetEquip"] = {50}, ["+50PetInv"] = {5}, PetSlots = {25, 35, 50, 65}},
	}
	for _, key in ipairs({"Wins", "Acceleration", "HatchSpeed", "HatchLuck"}) do
		GameData.ShopCosts[key] = table.create(50, 1)
	end

	local RemoteSchema = {}
	local function schema(key, service, method, kind, interval, params, status)
		RemoteSchema[key] = {path = {"Packages", "Knit", "Services", service, kind == "RemoteEvent" and "RE" or "RF", method}, kind = kind, params = params, minInterval = interval, status = status or "verified"}
	end
	schema("Click", "ClickService", "Click", "RemoteFunction", 0.1, {})
	schema("Stop", "RaceService", "stopRaceRequest", "RemoteEvent", 3, {})
	schema("Checkpoint", "RaceService", "ReachedCheckpoint", "RemoteFunction", 0.15, {{name = "stage", type = "number"}, {name = "index", type = "number"}})
	schema("Rebirth", "RebirthService", "Rebirth", "RemoteFunction", 2, {})
	schema("Upgrade", "RebirthService", "Upgrade", "RemoteFunction", 1, {{name = "tiers", type = "table"}})
	schema("Egg", "EggService", "Open", "RemoteFunction", 3, {{name = "egg", type = "string"}, {name = "amount", type = "string", values = {"1", "3"}}, {name = "toDelete", type = "table"}})
	schema("CarBuy", "CarService", "Buy", "RemoteFunction", 2, {{name = "car", type = "string"}})
	schema("CarToggle", "CarService", "Toggle", "RemoteFunction", 2, {{name = "car", type = "string"}})
	schema("EquipBest", "PetsService", "EquipBest", "RemoteFunction", 10, {})
	schema("CraftAll", "PetsService", "CraftAll", "RemoteFunction", 10, {})
	schema("Travel", "WorldService", "Travel", "RemoteFunction", 3, {{name = "world", type = "string"}, {name = "vip", type = "boolean", values = {false}}})
	schema("Daily", "DailyRewardsService", "Claim", "RemoteFunction", 5, {})
	schema("Gift", "PlaytimeGiftsService", "Claim", "RemoteFunction", 2, {{name = "index", type = "number"}})
	schema("Wizard", "WizardQuestsService", "Redeem", "RemoteFunction", 2, {{name = "quest", type = "string"}})
	schema("Setting", "SettingsService", "Toggle", "RemoteFunction", 2, {{name = "setting", type = "string", values = {"ShowPopups"}}})

	local remotes, lastFire, noted = {}, {}, {}

	local function notify(title, content)
		if not H.Unloaded then pcall(function() Gui:Notify({Title = title, Content = content, Duration = 4}) end) end
	end

	local function once(key, title, content)
		if not noted[key] then
			noted[key] = true
			notify(title, content)
		end
	end

	local function setLoop(name, isActive, interval, fn)
		gens[name] = (gens[name] or 0) + 1
		local mine = gens[name]
		task.spawn(function()
			while not H.Unloaded and gens[name] == mine do
				local ok, err = pcall(function() if isActive() then fn() end end)
				if not ok then warn("[RaceClicker] " .. name .. ": " .. tostring(err)) end
				task.wait(type(interval) == "function" and interval() or interval)
			end
		end)
	end

	local function resolve(root, ...)
		local node = root
		for _, part in ipairs({...}) do
			node = node and node:FindFirstChild(part)
		end
		return node
	end

	local function fire(remote, ...)
		local args = table.pack(...)
		if not remote:IsA("RemoteFunction") then
			return (pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end))
		end
		local result
		task.spawn(function()
			result = table.pack(pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end))
		end)
		local started = os.clock()
		while not result and not H.Unloaded and os.clock() - started < C.InvokeTimeout do task.wait(0.05) end
		if not result then return false, "timeout" end
		return table.unpack(result, 1, result.n)
	end

	local function gate(key, ...)
		local remote = remotes[key]
		if not remote then
			once("missing" .. key, "Missing Remote", key .. " was not found")
			return false, "missing"
		end
		if os.clock() - (lastFire[key] or 0) < RemoteSchema[key].minInterval then return false, "rate" end
		lastFire[key] = os.clock()
		return fire(remote, ...)
	end

	local function fireWhenReady(key, alive, ...)
		while alive() and os.clock() - (lastFire[key] or 0) < RemoteSchema[key].minInterval do task.wait(0.05) end
		if not alive() then return false, "cancelled" end
		return gate(key, ...)
	end

	local DataController, Currency

	task.spawn(function()
		pcall(function()
			local module = RS:WaitForChild("Packages", 10):WaitForChild("Knit", 10)
			DataController = require(module).GetController("DataController")
		end)
		pcall(function()
			Currency = require(RS:WaitForChild("Shared", 10):WaitForChild("Modules", 10):WaitForChild("Currency", 10))
		end)
		pcall(function()
			local packages = RS:WaitForChild("Packages", 10)
			local services = packages:WaitForChild("Knit", 10):WaitForChild("Services", 10)
			services:WaitForChild("ClickService", 10)
		end)
		local found, missing = 0, {}
		for key, info in pairs(RemoteSchema) do
			local node = RS
			for _, part in ipairs(info.path) do
				node = node and node:WaitForChild(part, 3)
			end
			if node then
				remotes[key] = node
				found += 1
			else
				missing[#missing + 1] = key
			end
		end
		notify("Remotes", found .. " found, " .. #missing .. " missing " .. table.concat(missing, ", ", 1, math.min(#missing, 3)))
	end)

	local function liveData()
		if not DataController then return nil end
		local ok, result = pcall(function() return DataController:GetReplica().Data end)
		return ok and result or nil
	end

	local function statValue(name)
		local stats = LP:FindFirstChild("leaderstats")
		if stats then
			for _, v in ipairs(stats:GetChildren()) do
				if v:IsA("ValueBase") and string.find(v.Name, name, 1, true) then return v.Value end
			end
		end
	end

	local function shortNumber(value)
		if type(value) == "number" then return value end
		local num, suffix = string.match(tostring(value), "^([%d%.,]+)(%a*)$")
		if not num then return 0 end
		local scale = ({[""] = 1, K = 1e3, M = 1e6, B = 1e9, T = 1e12})[suffix]
		if not scale then return 0 end
		num = suffix == "" and string.gsub(num, "[%.,]", "") or string.gsub(num, ",", ".")
		return (tonumber(num) or 0) * scale
	end

	local function wins()
		local d = liveData()
		if d and Currency then
			local ok, value = pcall(function() return Currency.GetNumber(d, "Wins") end)
			if ok and type(value) == "number" then return value end
		end
		return shortNumber(statValue("Wins") or 0)
	end

	local function rebirths()
		local d = liveData()
		return d and d.Rebirths or shortNumber(statValue("Rebirths") or 0)
	end

	local function commas(n)
		if type(n) ~= "number" then return tostring(n) end
		if math.abs(n) >= 1e15 then return string.format("%.3g", n) end
		local sign = n < 0 and "-" or ""
		local whole, frac = string.match(tostring(math.floor(math.abs(n) * 100 + 0.5) / 100), "^(%d+)(.*)$")
		whole = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return sign .. whole .. frac
	end

	local function getCharacter()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then return char, hum, root end
	end

	local Chain = {Click = true, Race = true, Rebirth = true, Upgrade = true, CarBuy = true, CarEquip = true, Egg = true, Travel = true, EquipBest = true}

	local function isEnabled(name)
		return not S.paused[name] and (S.flags[name] or (S.flags.Master and Chain[name])) and true or false
	end

	local function attempt(name, failed)
		if failed then
			S.fails[name] = (S.fails[name] or 0) + 1
			if S.fails[name] >= C.MaxAttempts then
				S.paused[name] = true
				notify("Paused", name .. " was rejected. Toggle it off and on to retry.")
			end
		else
			S.fails[name] = 0
		end
	end

	local Move = {tween = nil, marker = nil}

	function Move.stop()
		if Move.tween then
			pcall(function() Move.tween:Cancel() Move.tween:Destroy() end)
			Move.tween = nil
		end
		local _, hum, root = getCharacter()
		if hum then hum:MoveTo(root.Position) end
	end

	function Move.drive(position)
		local _, hum = getCharacter()
		if hum then hum:MoveTo(position) end
	end

	local function sleep(duration, alive)
		local started = os.clock()
		while alive() and os.clock() - started < duration do task.wait(0.05) end
		return alive()
	end

	local function flatDistance(a, b)
		return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
	end

	local function walk(position, alive)
		local _, hum, root = getCharacter()
		if not hum then return false end
		local points = {position}
		if S.path then
			pcall(function()
				local route = PathfindingService:CreatePath()
				route:ComputeAsync(root.Position, position)
				if route.Status == Enum.PathStatus.Success then
					points = {}
					for _, w in ipairs(route:GetWaypoints()) do points[#points + 1] = w.Position end
				end
			end)
		end
		local started = os.clock()
		for index, point in ipairs(points) do
			local finished, issued = false, 0
			local conn = hum.MoveToFinished:Connect(function() finished = true end)
			while alive() and os.clock() - started < S.moveTimeout do
				if flatDistance(root.Position, point) <= (index == #points and S.arrival or 4) then break end
				if finished or os.clock() - issued > 1.5 then
					finished, issued = false, os.clock()
					hum:MoveTo(point)
				end
				task.wait(0.05)
			end
			conn:Disconnect()
		end
		return flatDistance(root.Position, position) <= S.arrival + 2
	end

	local function glide(position, alive)
		local _, hum, root = getCharacter()
		if not hum then return false end
		Move.stop()
		if hum.WalkSpeed < 1 then sleep(1, alive) end
		local duration = (root.Position - position).Magnitude / (math.max(hum.WalkSpeed, 1) * S.tweenMult)
		local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
		Move.tween = tween
		tween:Play()
		while alive() and tween.PlaybackState ~= Enum.PlaybackState.Completed and tween.PlaybackState ~= Enum.PlaybackState.Cancelled do task.wait(0.05) end
		local done = tween.PlaybackState == Enum.PlaybackState.Completed
		tween:Cancel()
		tween:Destroy()
		Move.tween = nil
		return done and sleep(C.PostMoveDelay, alive)
	end

	function Move.moveTo(position, alive)
		local _, hum, root = getCharacter()
		if not hum or not alive() then return false end
		if S.moveMethod == "Teleport" then
			root.CFrame = CFrame.new(position)
			return sleep(C.PostMoveDelay, alive)
		elseif S.moveMethod == "Tween" then
			return glide(position, alive)
		end
		if walk(position, alive) then return true end
		return alive() and glide(position, alive) or false
	end
	onCleanup(Move.stop)

	local function raceStart()
		return resolve(workspace, "LoadedWorld", "RaceStartTeleport")
	end

	local function eggModel(name)
		for _, model in ipairs(CollectionService:GetTagged("Egg")) do
			if model.Name == name and model:IsDescendantOf(workspace) then return model end
		end
	end

	local function rebirthPrice()
		local d, count = liveData(), rebirths()
		if count >= C.MaxRebirths then return nil end
		local variant = d and d.RebirthsExperimentVariant
		if count == 0 and variant then return variant == "control" and 50000 or 10000 end
		return GameData.RebirthPrices[count + 1]
	end

	local function upgradeCoins(d)
		local coins = d.Rebirths + (d.ExtraRebirthCoins or 0)
		for name, tier in pairs(d.RebirthShop or {}) do
			for i = 1, tier do coins -= (GameData.ShopCosts[name] and GameData.ShopCosts[name][i] or 0) end
		end
		return coins
	end

	local function nextUpgrade()
		local d = liveData()
		if not d then return end
		local coins = upgradeCoins(d)
		for _, name in ipairs(GameData.ShopOrder) do
			local tier = (d.RebirthShop and d.RebirthShop[name] or 0) + 1
			local cost = GameData.ShopCosts[name][tier]
			if S.upgrades[name] and cost and cost <= coins then return name, tier end
		end
	end

	local function carPower(d, name)
		local saved = type(d.Cars[name]) == "table" and d.Cars[name].WinMultiplier
		return saved or (GameData.Cars[name] and GameData.Cars[name][2]) or 0
	end

	local function bestOwnedCar()
		local d = liveData()
		if not (d and d.Cars) then return end
		local best, power = nil, -1
		for name in pairs(d.Cars) do
			local value = carPower(d, name)
			if value > power then best, power = name, value end
		end
		return best, power
	end

	local function carToBuy()
		local d = liveData()
		local _, power = bestOwnedCar()
		if not power then return end
		local money, best = wins() * S.budget, nil
		for name, info in pairs(GameData.Cars) do
			if info[1] > 0 and info[1] <= money and info[2] > power and d.Cars[name] == nil then
				best, power = name, info[2]
			end
		end
		return best
	end

	local function eggChoice()
		local d = liveData()
		if not d then return end
		local amount = (S.amount == "3" and (d.RebirthShop and d.RebirthShop.X3Hatch or 0) > 0) and "3" or "1"
		local money = wins() * S.budget / tonumber(amount)
		local best, price = nil, 0
		for name, info in pairs(GameData.Eggs) do
			if info[1] == d.World and info[2] <= money and (S.egg == name or S.egg == "Best Affordable") and info[2] > price and eggModel(name) then
				best, price = name, info[2]
			end
		end
		return best, amount
	end

	local function bestWorld()
		local d = liveData()
		if not d then return end
		local current, best, need = false, "Home", 0
		for name, required in pairs(GameData.Worlds) do
			if name == d.World then current = true end
			if required <= d.Rebirths and required > need then best, need = name, required end
		end
		if current and best ~= d.World and GameData.Worlds[d.World] < need then return best end
	end

	local Seq = {queue = {}, running = nil, origin = nil}

	local function submit(owner, priority, run, moves, chain)
		if Seq.running and Seq.running.owner == owner and not Seq.running.cancelled then return end
		for _, job in ipairs(Seq.queue) do
			if job.owner == owner then return end
		end
		table.insert(Seq.queue, {owner = owner, priority = priority, run = run, moves = moves, chain = chain, time = os.clock()})
	end

	local function dropJobs(predicate)
		for i = #Seq.queue, 1, -1 do
			if predicate(Seq.queue[i]) then table.remove(Seq.queue, i) end
		end
		if Seq.running and predicate(Seq.running) then
			Seq.running.cancelled = true
			Move.stop()
		end
	end

	local function takeJob()
		local chosen, chosenRank
		for i, job in ipairs(Seq.queue) do
			local rank = job.chain and math.max(3, job.priority - math.floor((os.clock() - job.time) / 15)) or job.priority
			if not chosen or rank < chosenRank then chosen, chosenRank = i, rank end
		end
		return chosen and table.remove(Seq.queue, chosen)
	end

	local function sequence()
		local job = takeJob()
		if not job then
			if Seq.origin and not isEnabled("Race") and not isEnabled("Egg") and not isEnabled("Win") then
				local origin = Seq.origin
				local char, _, root = getCharacter()
				if not char then return end
				if root.Position.X <= C.StartLine then
					local _, reason = gate("Stop")
					if reason == "rate" then return end
					Seq.origin = nil
				else
					Seq.origin = nil
					Move.moveTo(origin, function() return not H.Unloaded and LP.Character == char and #Seq.queue == 0 end)
				end
			end
			return
		end
		local char, _, root = getCharacter()
		if not char then return end
		Seq.running = job
		S.action = job.owner
		if job.chain and job.moves and not Seq.origin then Seq.origin = root.Position end
		local started = os.clock()
		local function alive()
			local current = getCharacter()
			return not H.Unloaded and not job.cancelled and current == char and os.clock() - started < C.JobTimeout
		end
		local ok, err = pcall(job.run, alive)
		if not ok then warn("[RaceClicker] " .. job.owner .. ": " .. tostring(err)) end
		if os.clock() - started >= C.JobTimeout then Move.stop() end
		Seq.running = nil
		S.action = "None"
		task.wait(C.ActionDelay)
	end

	local function spendAction(name, key, alive, ...)
		local ok, success, reason = fireWhenReady(key, alive, ...)
		if ok then
			attempt(name, success == false)
			if success == false then S.status = tostring(reason) end
		end
	end

	local Actions = {
		{name = "Rebirth", priority = 4, canRun = function()
			local price, d = rebirthPrice(), liveData()
			return price ~= nil and d ~= nil and wins() >= price and (d.Highscore or 0) >= C.HighscoreGate
		end, run = function(alive)
			local price = rebirthPrice()
			if price and wins() >= price then spendAction("Rebirth", "Rebirth", alive) end
		end},
		{name = "Upgrade", priority = 5, canRun = function() return nextUpgrade() ~= nil end, run = function(alive)
			local name, tier = nextUpgrade()
			if name then spendAction("Upgrade", "Upgrade", alive, {[name] = tier}) end
		end},
		{name = "CarBuy", priority = 6, canRun = function() return carToBuy() ~= nil end, run = function(alive)
			local car = carToBuy()
			if car then spendAction("CarBuy", "CarBuy", alive, car) end
		end},
		{name = "CarEquip", priority = 6, canRun = function()
			local d, car = liveData(), bestOwnedCar()
			return car ~= nil and d.EquippedCar ~= car
		end, run = function(alive)
			local car = bestOwnedCar()
			if car and liveData().EquippedCar ~= car then
				local ok = fireWhenReady("CarToggle", alive, car)
				if ok then
					sleep(1.5, alive)
					attempt("CarEquip", liveData().EquippedCar ~= car)
				end
			end
		end},
		{name = "Egg", priority = 7, moves = true, canRun = function() return eggChoice() ~= nil end, run = function(alive)
			local name, amount = eggChoice()
			local model = name and eggModel(name)
			local _, _, root = getCharacter()
			if not model or not root then return end
			S.status = "Moving to " .. name
			if root.Position.X <= C.StartLine then
				fireWhenReady("Stop", alive)
				if not sleep(2, alive) or root.Position.X <= C.StartLine then return end
			end
			local center = model:GetPivot().Position
			local offset = (root.Position - center) * Vector3.new(1, 0, 1)
			offset = offset.Magnitude > 0.1 and offset.Unit * 7 or Vector3.new(7, 0, 0)
			if Move.moveTo(Vector3.new(center.X + offset.X, root.Position.Y, center.Z + offset.Z), alive) then
				S.status = "Hatching " .. name
				spendAction("Egg", "Egg", alive, name, amount, {})
			end
		end},
		{name = "Travel", priority = 8, canRun = function() return bestWorld() ~= nil end, run = function(alive)
			local world = bestWorld()
			if world then
				spendAction("Travel", "Travel", alive, world, false)
				sleep(3, alive)
				Seq.origin = nil
			end
		end},
		{name = "Race", priority = 9, moves = true, canRun = function()
			local d = liveData()
			return not isEnabled("Win") and raceStart() ~= nil and not (d and d.NonPersistent and d.NonPersistent.Mode == "Obby")
		end, run = function(alive)
			local _, hum, root = getCharacter()
			if not root then return end
			if root.Position.X > C.StartLine then
				S.status = "Building speed"
				sleep(S.buildTime, alive)
			end
			S.status = "Racing"
			local started, best, progressAt, issued = os.clock(), root.Position.X, os.clock(), 0
			while alive() and isEnabled("Race") and not isEnabled("Win") and os.clock() - started < 45 do
				local x = root.Position.X
				if x < best - 2 then best, progressAt = x, os.clock() end
				if x > C.StartLine and best < C.StartLine - 100 then break end
				if os.clock() - progressAt > C.StallTimeout then
					if x <= C.StartLine then fireWhenReady("Stop", alive) end
					break
				end
				if os.clock() - issued > 0.5 then
					issued = os.clock()
					Move.drive(Vector3.new(math.min(x - math.max(hum.WalkSpeed * 5, 2000), C.StartLine - 40), root.Position.Y, x > C.StartLine and 0 or root.Position.Z))
				end
				task.wait(0.1)
			end
			if not alive() or not isEnabled("Race") or isEnabled("Win") then Move.stop() end
		end},
	}

	local Win = {stage = nil, index = 1, mark = nil, waitUntil = nil, misses = 0, state = "Off", sent = 0, mode = 1}

	local function raceActive()
		local frame = resolve(LP:FindFirstChildOfClass("PlayerGui"), "TimerUI", "RaceTimer")
		return frame ~= nil and frame.Visible
	end

	local function winProof()
		return tostring(LP:GetAttribute("RaceWins")) .. ":" .. tostring(wins())
	end

	local function winReset()
		Win.stage, Win.index, Win.mark, Win.waitUntil = nil, 1, nil, nil
	end

	local function winStep()
		if not raceActive() then
			winReset()
			Win.state = "Waiting for race"
			return
		end
		local teleport = S.winMethod == "Teleport"
		if teleport and Seq.running and (Seq.running.moves or Seq.running.owner == "Manual") then
			Win.state = "Waiting for movement"
			return
		end
		local current = math.clamp(tonumber(LP:GetAttribute("Stage")) or 1, 1, #GameData.Checkpoints)
		if current ~= Win.stage then
			Win.stage, Win.index, Win.mark, Win.waitUntil = current, 1, winProof(), nil
		end
		local stage = Win.mode == 1 and #GameData.Checkpoints or current
		local list = GameData.Checkpoints[stage]

		if Win.waitUntil then
			local changed = winProof() ~= Win.mark
			if not changed and os.clock() < Win.waitUntil then return end
			if changed then
				Win.misses = 0
			else
				Win.misses += 1
				if Win.misses >= C.MaxAttempts and Win.mode < 3 then
					Win.misses = 0
					Win.mode += 1
					notify("Auto Win", Win.mode == 2 and "Stage terakhir ditolak, coba finish stage sekarang."
						or "Langsung finish ditolak, kembali ke semua checkpoint.")
				end
			end
			Win.index, Win.mark, Win.waitUntil = 1, winProof(), nil
			return
		end

		local index = Win.mode < 3 and #list or math.min(Win.index, #list)

		if teleport then
			local _, _, root = getCharacter()
			if not root then return end
			local x = index == #list and GameData.FinishX[stage] or list[index]
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.new(x, root.Position.Y, 0)
			task.wait(0.25)
			if not isEnabled("Win") then return end
		end

		Win.mark = winProof()
		local ok, reason = gate("Checkpoint", stage, index - 1)
		if not ok then
			if reason ~= "rate" then Win.state = "Remote failed: " .. tostring(reason) end
			return
		end
		Win.sent += 1
		Win.state = "Stage " .. stage .. " checkpoint " .. index .. "/" .. #list
		if index >= #list then
			Win.waitUntil = os.clock() + 5
		else
			Win.index = index + 1
		end
	end

	local function remoteLoop(name, interval, fn)
		setLoop("Remote" .. name, function() return isEnabled(name) end, interval, fn)
	end

	local function claim(name, key, pending, ...)
		local ok, success = gate(key, ...)
		if ok then
			local started = os.clock()
			while pending() and os.clock() - started < 3 and not H.Unloaded do task.wait(0.2) end
			attempt(name, success == false or pending())
		end
	end

	local Anim = {count = 0, last = "None", changed = false}
	local Saver = {originals = setmetatable({}, {__mode = "k"}), sets = {}, apply = {}, restore = {}, tracks = setmetatable({}, {__mode = "k"}), was = {}, scalars = {}}

	local function capture(set, inst, prop, value)
		local o = Saver.originals[inst]
		if not o then o = {} Saver.originals[inst] = o end
		if o[prop] == nil then o[prop] = inst[prop] end
		Saver.sets[set] = Saver.sets[set] or setmetatable({}, {__mode = "k"})
		Saver.sets[set][inst] = prop
		inst[prop] = value
	end

	local function release(inst, prop)
		local o = Saver.originals[inst]
		if o and o[prop] ~= nil then
			pcall(function() inst[prop] = o[prop] end)
			o[prop] = nil
		end
	end

	local function releaseSet(set)
		for inst, prop in pairs(Saver.sets[set] or {}) do
			Saver.restore[#Saver.restore + 1] = {inst, prop}
		end
		Saver.sets[set] = nil
	end

	local particleClasses = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}
	local First = {Particles = true, Effects = true, Quality = true, Freeze = true}

	local function saverActive(name)
		return S.saver[name] or (S.saver.Battery and First[name]) and true or false
	end

	local function isParticle(inst)
		for _, class in ipairs(particleClasses) do
			if inst:IsA(class) then
				return not (LP.Character and inst:IsDescendantOf(LP.Character)) and not (Move.marker and inst:IsDescendantOf(Move.marker))
			end
		end
		return false
	end

	track(workspace.DescendantAdded:Connect(function(inst)
		if not H.Unloaded and saverActive("Particles") and isParticle(inst) then
			Saver.apply[#Saver.apply + 1] = {"Particles", inst}
		end
	end))

	local function freeze(active)
		if active then
			for _, player in ipairs(Players:GetPlayers()) do
				local hum = player ~= LP and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				local animator = hum and hum:FindFirstChildOfClass("Animator")
				if animator then
					for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
						if Saver.tracks[t] == nil then Saver.tracks[t] = t.Speed end
						if t.Speed ~= 0 then t:AdjustSpeed(0) end
					end
				end
			end
		else
			for t, speed in pairs(Saver.tracks) do
				pcall(function() t:AdjustSpeed(speed) end)
				Saver.tracks[t] = nil
			end
		end
	end

	local hasFps = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"

	local function applyFps()
		if not hasFps then return end
		if S.fpsCap ~= "Default" then
			if Saver.scalars.fps == nil then Saver.scalars.fps = getfpscap() end
			setfpscap(tonumber(S.fpsCap))
		elseif Saver.scalars.fps ~= nil then
			setfpscap(Saver.scalars.fps)
			Saver.scalars.fps = nil
		end
	end

	local function quality(active)
		pcall(function()
			local rendering = settings().Rendering
			if active and Saver.scalars.quality == nil then
				Saver.scalars.quality = rendering.QualityLevel
				rendering.QualityLevel = Enum.QualityLevel.Level01
			elseif not active and Saver.scalars.quality ~= nil then
				rendering.QualityLevel = Saver.scalars.quality
				Saver.scalars.quality = nil
			end
		end)
	end

	local function rendering(paused)
		if paused ~= (Saver.scalars.paused == true) then
			local ok = pcall(function() RunService:Set3dRenderingEnabled(not paused) end)
			if ok then Saver.scalars.paused = paused end
		end
	end

	local function powerStep()
		local particles, effects = saverActive("Particles"), saverActive("Effects")
		if particles and not Saver.was.Particles then
			for _, inst in ipairs(workspace:GetDescendants()) do
				if isParticle(inst) then Saver.apply[#Saver.apply + 1] = {"Particles", inst} end
			end
		elseif not particles and Saver.was.Particles then
			releaseSet("Particles")
		end
		if effects then
			for _, parent in ipairs({Lighting, workspace.CurrentCamera}) do
				for _, inst in ipairs(parent:GetChildren()) do
					if inst:IsA("PostEffect") and inst.Enabled then Saver.apply[#Saver.apply + 1] = {"Effects", inst} end
				end
			end
			if Lighting.GlobalShadows then capture("Effects", Lighting, "GlobalShadows", false) end
		elseif Saver.was.Effects then
			releaseSet("Effects")
		end
		Saver.was.Particles, Saver.was.Effects = particles, effects
		for _ = 1, C.PowerStepCap do
			local item = table.remove(Saver.restore)
			if item then
				release(item[1], item[2])
			else
				item = table.remove(Saver.apply)
				if not item then break end
				if saverActive(item[1]) then pcall(capture, item[1], item[2], "Enabled", false) end
			end
		end
		quality(saverActive("Quality"))
		freeze(saverActive("Freeze"))
		rendering(S.saver.Pause == true)
		applyFps()
	end

	onCleanup(function()
		table.clear(Saver.apply)
		rendering(false)
		quality(false)
		freeze(false)
		S.fpsCap = "Default"
		pcall(applyFps)
		for inst, props in pairs(Saver.originals) do
			for prop in pairs(props) do release(inst, prop) end
		end
	end)

	onCleanup(function()
		local d = liveData()
		if Anim.changed and remotes.Setting and d and d.Settings.ShowPopups == false then
			task.spawn(fire, remotes.Setting, "ShowPopups")
		end
	end)

	local function animationStep()
		local gui = LP:FindFirstChildOfClass("PlayerGui")
		local frame = resolve(gui, "EggOpen", "EggOpening")
		if frame then
			if S.anim.Hatch then
				local away = UDim2.fromScale(10, 10)
				if frame.Position ~= away then capture("Hatch", frame, "Position", away) end
				local blur = Lighting:FindFirstChild("EggBlur")
				if blur and blur.Size ~= 0 then capture("Hatch", blur, "Size", 0) end
				if frame.Visible and not Anim.showing then
					Anim.count += 1
					Anim.last = "Hatch"
				end
				Anim.showing = frame.Visible
			elseif Saver.sets.Hatch then
				releaseSet("Hatch")
			end
		end
		local d = liveData()
		if d and d.Settings then
			if S.anim.Popups and d.Settings.ShowPopups then
				if gate("Setting", "ShowPopups") then
					Anim.changed = true
					Anim.count += 1
					Anim.last = "Reward Popups"
				end
			elseif not S.anim.Popups and Anim.changed then
				if d.Settings.ShowPopups or gate("Setting", "ShowPopups") then Anim.changed = false end
			end
		end
	end

	local UI = {auto = {}, visual = {}, paras = {}, dropdowns = {}}

	local function addTab(name)
		local tab = Window:CreateTab(name)
		H.Tabs[#H.Tabs + 1] = tab
		H.Tab = H.Tab or tab
		return tab
	end

	local function toggle(tab, label, key, options)
		options = options or {}
		local store = options.store or S.flags
		local object = tab:CreateToggle({Name = label, Flag = options.flag ~= false and ("RC_" .. key) or nil, CurrentValue = options.value == true, Description = options.note, Callback = function(state)
			if H.Unloaded then return end
			store[key] = state
			S.paused[key], S.fails[key] = nil, 0
			if not state and store == S.flags then
				dropJobs(function(job) return job.chain and not isEnabled(job.owner) end)
			end
			if state and options.onTrue then options.onTrue() end
		end})
		table.insert(options.visual and UI.visual or UI.auto, object)
		return object
	end

	local function dropdown(tab, label, flag, options, current, callback, multiple)
		local object = tab:CreateDropdown({Name = label, Flag = "RC_" .. flag, Options = options, CurrentOption = current, MultipleOptions = multiple, Callback = callback})
		local state = object.State()
		if not multiple and not table.find(options, state) then
			object:Set(current)
			state = current
		end
		if multiple and next(state) == nil then object:Set({[current] = true}) end
		callback(object.State())
		return object
	end

	local function paragraph(tab, id, title)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = {{Name = "Status", Value = "No data", Type = "text"}}, NoTranslate = true, Group = false, Pair = false, Search = false})
		UI.paras[id] = {controller = controller, title = title}
	end

	local function setPara(id, rows)
		local p = UI.paras[id]
		if not p then return end
		local list, sig = {}, {}
		for _, row in ipairs(rows) do
			list[#list + 1] = {Name = row[1], Value = tostring(row[2]), Type = "text"}
			sig[#sig + 1] = row[1] .. "=" .. tostring(row[2])
		end
		if #list == 0 then list[1] = {Name = "Status", Value = "No data", Type = "text"} end
		local text = table.concat(sig, "\n")
		if p.sig ~= text then
			p.sig = text
			p.controller:Set(p.title, list)
		end
	end

	local function percent(value)
		return (tonumber((string.gsub(value, "%%", ""))) or 100) / 100
	end

	local statsDirty = true

	local function buildStats()
		local tab = addTab("Statistics")
		paragraph(tab, "Leader", "Leaderstats")
		paragraph(tab, "Attributes", "Player Attributes")
		local folder, links = nil, {}
		local function dirty() statsDirty = true end
		local function unlink()
			for _, c in ipairs(links) do c:Disconnect() end
			table.clear(links)
		end
		local function watch(value)
			if value:IsA("ValueBase") then links[#links + 1] = value.Changed:Connect(dirty) end
			links[#links + 1] = value.AttributeChanged:Connect(dirty)
		end
		local function attach(new)
			if new == folder or H.Unloaded then return end
			unlink()
			folder = new
			links[#links + 1] = new.ChildAdded:Connect(function(v) watch(v) dirty() end)
			links[#links + 1] = new.ChildRemoved:Connect(dirty)
			for _, v in ipairs(new:GetChildren()) do watch(v) end
			dirty()
		end
		onCleanup(unlink)
		track(LP.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then attach(child) end
		end))
		track(LP.AttributeChanged:Connect(dirty))
		task.spawn(function()
			local found = LP:WaitForChild("leaderstats", 15)
			if found then attach(found) end
		end)
		local function show(v)
			if type(v) == "number" then return commas(v) end
			if typeof(v) == "Instance" or type(v) == "table" then return typeof(v) end
			return tostring(v)
		end
		local function byName(a, b) return a[1] < b[1] end
		setLoop("StatisticsRefresh", function() return statsDirty end, 0.7, function()
			statsDirty = false
			local leader, attributes = {}, {}
			if folder then
				for _, v in ipairs(folder:GetChildren()) do
					leader[#leader + 1] = {v.Name, v:IsA("ValueBase") and show(v.Value) or v.ClassName}
				end
			end
			for name, v in pairs(LP:GetAttributes()) do attributes[#attributes + 1] = {name, show(v)} end
			table.sort(leader, byName)
			table.sort(attributes, byName)
			setPara("Leader", leader)
			setPara("Attributes", attributes)
		end)
	end

	local function buildFarm()
		local tab = addTab("Auto Farm")
		tab:CreateSection("Automation")
		toggle(tab, "Auto Progress", "Master")
		toggle(tab, "Auto Click", "Click")
		toggle(tab, "Auto Race", "Race")
		dropdown(tab, "Speed Build Time", "Build", {"0s", "5s", "15s", "30s"}, "5s", function(v)
			S.buildTime = tonumber((string.gsub(v, "s", ""))) or 5
		end)
		tab:CreateSection("Auto Win")
		toggle(tab, "Auto Win", "Win", {note = "Claim race checkpoints directly", onTrue = function()
			Win.misses, Win.mode = 0, 1
			winReset()
		end})
		dropdown(tab, "Win Method", "WinMethod", {"Remote", "Teleport"}, "Remote", function(v)
			S.winMethod = v or "Remote"
			Win.misses, Win.mode = 0, 1
			winReset()
		end)
		dropdown(tab, "Win Delay", "WinDelay", {"0.0001s", "0.001s", "0.2s", "0.5s", "1s", "2s"}, "1s", function(v)
			S.winDelay = tonumber((string.gsub(v or "1s", "s", ""))) or 1
			RemoteSchema.Checkpoint.minInterval = math.min(0.15, S.winDelay)
		end)
		paragraph(tab, "Farm", "Auto Status")
	end

	local function buildRebirth()
		local tab = addTab("Rebirth and Progress")
		tab:CreateSection("Rebirth")
		toggle(tab, "Auto Rebirth", "Rebirth")
		toggle(tab, "Auto Rebirth Upgrades", "Upgrade")
		dropdown(tab, "Upgrade Selection", "Upgrades", GameData.ShopOrder, "Wins", function(v)
			S.upgrades = type(v) == "table" and v or {}
		end, true)
		toggle(tab, "Auto Travel Best World", "Travel")
		paragraph(tab, "Goal", "Next Goal")
	end

	local function eggOptions()
		local d, list = liveData(), {}
		for name, info in pairs(GameData.Eggs) do
			if not d or info[1] == d.World then list[#list + 1] = name end
		end
		table.sort(list, function(a, b) return GameData.Eggs[a][2] < GameData.Eggs[b][2] end)
		table.insert(list, 1, "Best Affordable")
		return list
	end

	local function buildShop()
		local tab = addTab("Shop and Eggs")
		tab:CreateSection("Spending")
		dropdown(tab, "Spend Limit", "Budget", {"100%", "50%", "25%", "10%"}, "100%", function(v) S.budget = percent(v) end)
		tab:CreateSection("Cars")
		toggle(tab, "Auto Buy Best Car", "CarBuy")
		toggle(tab, "Auto Equip Best Car", "CarEquip")
		tab:CreateSection("Eggs")
		toggle(tab, "Auto Hatch", "Egg")
		UI.dropdowns.egg = dropdown(tab, "Egg", "Egg", eggOptions(), "Best Affordable", function(v) S.egg = v or "Best Affordable" end)
		dropdown(tab, "Hatch Amount", "Amount", {"1", "3"}, "1", function(v) S.amount = v or "1" end)
		tab:CreateSection("Pets")
		toggle(tab, "Auto Equip Best Pets", "EquipBest")
		toggle(tab, "Auto Craft All Pets", "CraftAll", {note = "Consumes duplicate pets"})
	end

	local function buildProgress()
		local tab = addTab("Progress Skip")
		tab:CreateSection("Progression")
		toggle(tab, "Auto Tutorial", "Tutorial", {note = "Unverified, notify only", onTrue = function()
			once("tutorial", "Auto Tutorial", "Unverified: needs more data")
		end})
		local quests = toggle(tab, "Auto Complete Quests", "Quests", {value = true})
		local rewards = toggle(tab, "Auto Claim Free Rewards", "Rewards", {value = true})
		paragraph(tab, "Progress", "Progress Status")
		return {quests, rewards}
	end

	local function buildAnimations()
		local tab = addTab("Animations")
		tab:CreateSection("Game Animations")
		toggle(tab, "Skip Hatch Animation", "Hatch", {store = S.anim, visual = true})
		toggle(tab, "Skip Reward Popups", "Popups", {store = S.anim, visual = true})
		paragraph(tab, "Anim", "Animation Status")
		tab:CreateSection("Power Saver")
		for _, spec in ipairs({
			{"Battery Saver (All)", "Battery"},
			{"Disable Particles And Trails", "Particles"},
			{"Disable Post Effects And Shadows", "Effects"},
			{"Lowest Graphics Quality", "Quality"},
			{"Freeze Other Players Animations", "Freeze"},
			{"Pause 3D Rendering", "Pause", "Blank screen, saves most power"},
		}) do
			toggle(tab, spec[1], spec[2], {store = S.saver, visual = true, note = spec[3]})
		end
		local fps = dropdown(tab, "FPS Cap", "Fps", {"Default", "60", "30", "20", "15"}, "Default", function(v)
			S.fpsCap = v or "Default"
			if S.fpsCap ~= "Default" and not hasFps then once("fps", "FPS Cap", "Executor lacks FPS cap") end
		end)
		tab:CreateButton({Name = "Restore Animations", Interact = "Restore", Callback = function()
			for _, object in ipairs(UI.visual) do object:Set(false) end
			fps:Set("Default")
			table.clear(Saver.apply)
			for set in pairs(Saver.sets) do releaseSet(set) end
			freeze(false)
			quality(false)
			rendering(false)
		end})
		paragraph(tab, "Power", "Power Saver Status")
	end

	local function spawnPoint()
		return resolve(workspace, "LoadedWorld", "WorldMain", "SpawnLocation", "SpawnLocation")
	end

	local function destinationPosition()
		local target = (S.destination == "Spawn" and spawnPoint()) or (S.destination == "Race Start" and raceStart()) or eggModel(S.destination)
		if target then
			local position = target:GetPivot().Position
			if target:IsA("BasePart") then return position + Vector3.new(0, target.Size.Y / 2 + 3, 0) end
			return position + Vector3.new(7, 0, 0)
		end
	end

	local function hideMarker()
		if Move.marker then Move.marker.Transparency = 1 end
	end

	local function showMarker(position)
		if not S.marker then return end
		if not Move.marker then
			local part = Instance.new("Part")
			part.Shape = Enum.PartType.Ball
			part.Size = Vector3.new(2, 2, 2)
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(6, 182, 212)
			part.Parent = workspace
			Move.marker = part
		end
		Move.marker.Position = position
		Move.marker.Transparency = 0
	end
	onCleanup(function() if Move.marker then Move.marker:Destroy() Move.marker = nil end end)

	local function manualMove(position, marked)
		dropJobs(function(job) return job.owner == "Manual" end)
		local running = Seq.running
		if marked and running and running.chain then
			running.cancelled = true
			Move.stop()
			table.insert(Seq.queue, {owner = running.owner, priority = running.priority, run = running.run, moves = running.moves, chain = true, time = running.time})
		end
		table.insert(Seq.queue, {owner = "Manual", priority = 2, time = os.clock(), run = function(alive)
			if marked then showMarker(position) end
			Move.moveTo(position, alive)
			hideMarker()
		end})
	end

	local function cancelManual()
		dropJobs(function(job) return job.owner == "Manual" end)
		hideMarker()
	end

	local function clickRay(ray)
		if H.Unloaded or not S.clickDest then return end
		local char, hum, root = getCharacter()
		if not char then return end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {char, Move.marker}
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not hit or hit.Position.Y <= workspace.FallenPartsDestroyHeight then
			if os.clock() - (S.badClick or 0) > 4 then
				S.badClick = os.clock()
				notify("Teleport", "No valid destination")
			end
			return
		end
		local height = hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight or 2
		manualMove(hit.Position + Vector3.new(0, height + root.Size.Y / 2, 0), true)
	end

	local function buildTeleport()
		local tab = addTab("Teleport")
		tab:CreateSection("Movement")
		dropdown(tab, "Movement Method", "Method", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(v) S.moveMethod = v or "Click To Move" end)
		tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(state)
			S.clickDest = state
			if not state then cancelManual() end
		end})
		tab:CreateToggle({Name = "Show Destination Marker", Flag = "RC_Marker", CurrentValue = true, Callback = function(state)
			S.marker = state
			if not state then hideMarker() end
		end})
		tab:CreateToggle({Name = "Use Pathfinding", Flag = "RC_Path", CurrentValue = false, Callback = function(state) S.path = state end})
		for _, spec in ipairs({
			{"Tween Speed Multiplier", "tweenMult", {0.25, 4}, 0.05, 1, "x"},
			{"Arrival Distance", "arrival", {2, 20}, 1, 4, " studs"},
			{"Move Timeout", "moveTimeout", {5, 45}, 1, 15, "s"},
		}) do
			tab:CreateSlider({Name = spec[1], Flag = "RC_" .. spec[2], Range = spec[3], Increment = spec[4], CurrentValue = spec[5], Suffix = spec[6], Callback = function(v) S[spec[2]] = v end})
		end
		tab:CreateSection("Destinations")
		UI.dropdowns.destination = dropdown(tab, "Destination", "Destination", {"Spawn", "Race Start"}, "Spawn", function(v) S.destination = v or "Spawn" end)
		tab:CreateButton({Name = "Move To Selected", Interact = "Move", Callback = function()
			local position = destinationPosition()
			if position then manualMove(position, false) else notify("Teleport", "No valid destination") end
		end})
		tab:CreateButton({Name = "Cancel Movement", Interact = "Cancel", Callback = cancelManual})
		track(UIS.InputBegan:Connect(function(input, processed)
			if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				local at = UIS:GetMouseLocation()
				clickRay(workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y))
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(at, processed)
			if not processed then clickRay(workspace.CurrentCamera:ScreenPointToRay(at.X, at.Y)) end
		end))
	end

	local function buildUtils()
		local tab = addTab("Utils")
		tab:CreateButton({Name = "Stop All Automation", Interact = "Stop", Callback = function()
			for _, object in ipairs(UI.auto) do object:Set(false) end
			table.clear(S.flags)
			table.clear(Seq.queue)
			Seq.origin = nil
			if Seq.running then Seq.running.cancelled = true end
			Move.stop()
			hideMarker()
			S.status = "Idle"
		end})
	end

	local function start()
		local progressDefaults
		buildStats()
		buildFarm()
		buildRebirth()
		buildShop()
		buildAnimations()
		progressDefaults = buildProgress()
		buildTeleport()
		buildUtils()

		setLoop("Sequencer", function() return true end, 0.1, sequence)
		setLoop("Orchestrator", function() return true end, 0.4, function()
			for _, action in ipairs(Actions) do
				if isEnabled(action.name) and action.canRun() then
					submit(action.name, action.priority, action.run, action.moves, true)
				end
			end
		end)

		remoteLoop("Click", function() return RemoteSchema.Click.minInterval + math.random() * 0.03 end, function() gate("Click") end)
		remoteLoop("Win", function() return S.winDelay end, winStep)
		remoteLoop("EquipBest", 11, function() gate("EquipBest") end)
		remoteLoop("CraftAll", 12, function() gate("CraftAll") end)
		remoteLoop("Quests", 2.5, function()
			local d = liveData()
			local wizard = d and d.Wizard
			if not wizard then return end
			for id, quest in pairs(wizard.Quests or {}) do
				local function pending() return not table.find(liveData().Wizard.Reedemed or {}, id) end
				if quest.Progress >= quest.MaxValue and pending() then
					claim("Quests", "Wizard", pending, id)
					return
				end
			end
		end)
		remoteLoop("Rewards", 5, function()
			local d = liveData()
			if not d then return end
			if d.DailyRewards then
				local function pending() return (liveData().DailyRewards.NextClaimAt or 0) <= workspace:GetServerTimeNow() end
				if pending() then
					claim("Rewards", "Daily", pending)
					return
				end
			end
			local gifts = d.PlaytimeGifts
			if not gifts then return end
			for index, needed in ipairs(GameData.GiftWaits) do
				local function pending() return not table.find(liveData().PlaytimeGifts.Redeemed, index) end
				if gifts.Playtime >= needed and pending() then
					claim("Rewards", "Gift", pending, index)
					return
				end
			end
		end)

		setLoop("AnimationSkip", function() return true end, 0.2, animationStep)
		setLoop("PowerSaver", function() return true end, 0.6, function()
			powerStep()
			local active, disabled = {}, 0
			for _, name in ipairs({"Particles", "Effects", "Quality", "Freeze", "Pause"}) do
				if saverActive(name) then active[#active + 1] = name end
			end
			for _, set in pairs(Saver.sets) do
				for _ in pairs(set) do disabled += 1 end
			end
			setPara("Power", {{"Active", #active > 0 and table.concat(active, " + ") or "None"}, {"Instances Changed", disabled}, {"FPS Cap", S.fpsCap}})
		end)

		local lastWorld, lastChar = nil, LP.Character
		setLoop("StatusRefresh", function() return true end, 1, function()
			local d = liveData()
			local world = d and d.World
			if LP.Character ~= lastChar then lastChar, Seq.origin = LP.Character, nil end
			if world ~= lastWorld then
				lastWorld, Seq.origin = world, nil
				local options = eggOptions()
				local keep = table.find(options, S.egg) and S.egg or "Best Affordable"
				UI.dropdowns.egg:Refresh(options, true)
				UI.dropdowns.egg:Set(keep)
				local places = {"Spawn", "Race Start"}
				for i = 2, #options do places[#places + 1] = options[i] end
				local place = table.find(places, S.destination) and S.destination or "Spawn"
				UI.dropdowns.destination:Refresh(places, true)
				UI.dropdowns.destination:Set(place)
			end
			setPara("Farm", {{"Action", S.action}, {"State", S.status}, {"World", world or "Unknown"}, {"Stage", LP:GetAttribute("Stage") or "Unknown"}, {"Wins", commas(wins())}, {"Auto Win", isEnabled("Win") and Win.state or (S.paused.Win and "Paused" or "Off")}, {"Checkpoints Sent", Win.sent}})
			local price = rebirthPrice()
			if price then
				setPara("Goal", {{"Rebirth", rebirths() + 1}, {"Required Wins", commas(price)}, {"Current Wins", commas(wins())}, {"Remaining", commas(math.max(0, price - wins()))}, {"Highscore Needed", commas(C.HighscoreGate)}, {"Upgrade Coins", d and upgradeCoins(d) or "Unknown"}})
			else
				setPara("Goal", {{"Rebirth", "Maximum reached"}})
			end
			local claimed = d and d.PlaytimeGifts and #d.PlaytimeGifts.Redeemed or 0
			local blocked = {}
			for name in pairs(S.paused) do blocked[#blocked + 1] = name end
			setPara("Progress", {{"Playtime Gifts", claimed .. " / " .. #GameData.GiftWaits}, {"Available", "Quests and rewards by normal completion"}, {"Tutorial Skip", "Not available: the game does not offer this skip"}, {"Blocked", #blocked > 0 and table.concat(blocked, " + ") or (d and "None" or "Live data unavailable")}})
			setPara("Anim", {{"Active", (S.anim.Hatch and "Hatch " or "") .. (S.anim.Popups and "Popups" or (S.anim.Hatch and "" or "None"))}, {"Skipped", Anim.count}, {"Last", Anim.last}})
		end)

		for _, object in ipairs(progressDefaults) do
			pcall(function() object:Set(true) end)
		end
	end

	local ok, err = pcall(start)
	if not ok then notify("Framework Error", tostring(err)) end

	return H
end

return Framework