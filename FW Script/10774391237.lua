local Framework = {}

local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, MaxStepAttempts = 2, PowerStepCap = 150, Done = 108, PetLimit = 200, BubbleAge = 0.8, BubbleLife = 5, GuardKey = "SW1SpeedSwimmingCleanup", NoData = "Unverified: needs more data"}

local Data = {
	Pools = {
		{Id = "Shallows", Name = "SHALLOWS", Mult = 1, ReqRebirths = 0},
		{Id = "Reef", Name = "CORAL REEF", Mult = 4, ReqRebirths = 2},
		{Id = "Kelp", Name = "KELP FOREST", Mult = 10, ReqRebirths = 4, PassAttr = "OwnsPad10x"},
		{Id = "Wreck", Name = "SHIPWRECK", Mult = 20, ReqRebirths = 8, PassAttr = "OwnsPad20x"},
		{Id = "Lagoon", Name = "GOLDEN LAGOON", Mult = 30, ReqRebirths = 12, PassAttr = "OwnsPad30x"},
		{Id = "Frozen", Name = "FROZEN SEA", Mult = 35, ReqRebirths = 0, PassAttr = "OwnsPad15x", RobuxOnly = true},
		{Id = "Hacker", Name = "MAINFRAME", Mult = 50, ReqRebirths = 0, PassAttr = "OwnsPad50x", RobuxOnly = true}
	},
	Gear = {
		{"scuba_01", "Swim Goggles", 3, 3}, {"scuba_02", "Splash Goggles", 5, 15}, {"scuba_03", "Coral Goggles", 9, 40},
		{"scuba_04", "Shark Snorkel", 16, 145}, {"scuba_05", "Bronze Snorkel", 30, 500}, {"scuba_06", "Silver Snorkel", 55, 1500},
		{"scuba_13", "Platinum Snorkel", 80, 2000}, {"scuba_07", "Golden Tank", 130, 4500}, {"scuba_14", "Ruby Tank", 220, 9000},
		{"scuba_08", "Emerald Tank", 340, 14000}, {"scuba_09", "Diamond Tanks", 520, 40000}, {"scuba_10", "Lava Tanks", 950, 120000},
		{"scuba_11", "Galaxy Tanks", 1700, 400000}, {"scuba_12", "Atlantis Tanks", 3000, 1500000}
	},
	Upgrades = {
		SpeedUpgrade = {attribute = "SpeedUpgradeLevel", maxLevel = 18, costs = {5, 15, 30, 55, 100, 500, 1000, 1250, 1500, 10000, 20000, 50000, 100000, 1000000, 100000000, 500000000, 1000000000, 2000000000}},
		PetLuck = {attribute = "PetLuckLevel", maxLevel = 10, base = 500},
		TitleLuck = {attribute = "TitleLuckLevel", maxLevel = 10, base = 300},
		PetSlot = {attribute = "PetSlotUpgrade", maxLevel = 1, costs = {1000000}},
		DivingBoard = {attribute = "DivingBoardLevel", maxLevel = 7, costs = {25, 250, 2500, 25000, 250000, 2500000, 25000000}}
	},
	UpgradeOrder = {"SpeedUpgrade", "PetLuck", "TitleLuck", "PetSlot", "DivingBoard"},
	Evolutions = {{"Chubby", 0}, {"Heavy", 10}, {"Slim", 32}, {"Lean", 50}, {"Toned", 68}, {"Muscle Man", 87}, {"Tall Chad", 100}, {"Buff", 128}, {"Shredded", 150}, {"Titan", 170}},
	RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret"},
	Titles = {
		{"Splash", 1, 1.2}, {"Paddler", 1, 1.4}, {"Floatie", 1, 1.5}, {"Doggy Paddler", 1, 1.6}, {"Puddle Jumper", 1, 1.7}, {"Kickboard Kid", 1, 1.8},
		{"Snorkeler", 2, 2}, {"Lap Swimmer", 2, 2.5}, {"Wave Rider", 2, 3}, {"Tide Chaser", 2, 3.5}, {"Riptide", 2, 4}, {"Lifeguard", 2, 4.5},
		{"Freestyler", 3, 5}, {"Deep Diver", 3, 5.5}, {"Current Surfer", 3, 6}, {"Reef Ranger", 3, 6.5}, {"Dolphin Kick", 3, 7}, {"Butterfly Stroker", 3, 8}, {"Channel Crosser", 3, 9},
		{"Shark Swimmer", 4, 10}, {"Wave Breaker", 4, 11}, {"Abyss Diver", 4, 12}, {"Storm Swimmer", 4, 13}, {"Tsunami Rider", 4, 14}, {"Kraken Tamer", 4, 15},
		{"Ocean Legend", 5, 16}, {"Poseidon's Chosen", 5, 17}, {"Whirlpool Master", 5, 18}, {"Maelstrom Lord", 5, 20}, {"Leviathan Rider", 5, 22}, {"Tidal Titan", 5, 24},
		{"Atlantis Heir", 6, 26}, {"Sea Sovereign", 6, 30}, {"Abyssal Emperor", 6, 34}, {"King of the Deep", 6, 38},
		{"OCEAN INCARNATE", 7, 44}, {"GOD OF THE SEA", 7, 50}
	},
	TitleRollCost = 10,
	Potions = {{"FIRE", "PotionFireCount", "PotionFireUntil"}, {"WINS", "PotionWinsCount", "PotionWinsUntil"}, {"LUCK", "PotionLuckCount", "PotionLuckUntil"}},
	Zones = {{"SHALLOWS", 192}, {"CORAL REEF", 240}, {"KELP FOREST", 304}, {"STINGRAY SANDS", 352}, {"SHIPWRECK BAY", 400}, {"OPEN OCEAN", 512}, {"FROZEN SEA", 576}, {"LAVA VENTS", 656}, {"DEEP SEA", 784}, {"CRYSTAL CAVES", 944}, {"THE ABYSS", 1104}, {"THE MAELSTROM", 1456}, {"SUNKEN CITY", 2112}, {"LEVIATHAN'S LAIR", 3968}, {"POSEIDON'S TRENCH", 4096}, {"THE GHOST FLEET", 4200}, {"EYE OF THE STORM", 4400}, {"ATLANTIS", 4600}},
	StageWinRewards = {1, 3, 10, 25, 70, 250, 700, 1500, 3800, 8000, 20000, 50000, 120000, 350000, 850000, 2500000, 7500000, 30000000, 100000000, 250000000, 650000000, 1500000000, 4000000000, 10000000000, 30000000000},
	TutorialSteps = {[101] = "Enter a training pool", [102] = "Train to level 5", [103] = "Dive from the board", [104] = "Earn Wins", [105] = "Equip the next mask", [106] = "Train to level 20", [107] = "Rebirth", [108] = "Done"},
	Inferred = {}
}

local function schema(path, kind, params, interval)
	return {path = path, kind = kind, params = params, minInterval = interval, status = "verified"}
end

local RemoteSchema = {
	Rebirth = schema({"PowerEvents", "DoRebirth"}, "RemoteEvent", {}, 2),
	Pop = schema({"BubbleEvents", "Pop"}, "RemoteEvent", {{name = "id", type = "string"}}, 2),
	Upgrade = schema({"ShopEvents", "BuyUpgrade"}, "RemoteEvent", {{name = "key", type = "string"}, {name = "currency", type = "string", values = {"wins"}}}, 1),
	Evolve = schema({"EvolveRemote"}, "RemoteFunction", {{name = "action", type = "string", values = {"Evolve"}}}, 2),
	RollTitle = schema({"TitleRemotes", "RollTitle"}, "RemoteFunction", {{name = "roll", type = "string", values = {"Normal"}}}, 2),
	EquipTitle = schema({"TitleRemotes", "EquipTitle"}, "RemoteFunction", {{name = "title", type = "string"}}, 1),
	TitleData = schema({"TitleRemotes", "GetTitleData"}, "RemoteFunction", {}, 5),
	BuyEgg = schema({"Remotes", "Eggs", "BuyEgg"}, "RemoteFunction", {{name = "egg", type = "Instance"}}, 2),
	EquipBest = schema({"Remotes", "Pets", "EquipBest"}, "RemoteFunction", {}, 5),
	GroupReward = schema({"GroupRewardRemote"}, "RemoteFunction", {{name = "claim", type = "boolean", values = {true}}}, 3),
	Potion = schema({"PotionRemote"}, "RemoteFunction", {{name = "action", type = "string", values = {"claimFree", "use"}}, {name = "key", type = "string"}}, 2),
	Offline = schema({"PowerEvents", "ClaimOfflinePower"}, "RemoteEvent", {}, 5)
}

local function createCore(Gui, Handle)
	local X = {Gui = Gui, Handle = Handle, cleanups = {}, gen = {}, R = {}, last = {}, fail = {}, paused = {}, toggles = {}, drops = {}, dirtyStats = true}
	X.S = {Players = game:GetService("Players"), RS = game:GetService("ReplicatedStorage"), UIS = game:GetService("UserInputService"), Run = game:GetService("RunService"), Tween = game:GetService("TweenService"), Path = game:GetService("PathfindingService"), Lighting = game:GetService("Lighting")}
	X.LP = X.S.Players.LocalPlayer
	X.F = {
		flags = {}, AnimSkip = {}, PowerSaver = {}, status = "Idle", action = "None",
		sel = {Method = "Teleport", Pool = "Best Unlocked", Egg = "Basic", Rarity = "Common", Upgrades = {}, Destination = "", Stage = "SHALLOWS", Cap = "Default"},
		num = {TweenMult = 1, Arrival = 4, Timeout = 15}
	}
	function X.onCleanup(fn) table.insert(X.cleanups, fn) end
	function X.track(conn)
		X.onCleanup(function() conn:Disconnect() end)
		return conn
	end
	function X.notify(content, title)
		if not Handle.Unloaded then
			pcall(function() Gui:Notify({Title = title or "+1 Speed Swimming", Content = content, Duration = 4}) end)
		end
	end
	function X.setLoop(name, isActive, intervalFn, fn)
		X.gen[name] = (X.gen[name] or 0) + 1
		local mine = X.gen[name]
		task.spawn(function()
			while not Handle.Unloaded and X.gen[name] == mine do
				if isActive() then
					local ok, err = pcall(fn)
					if not ok then warn("[SwimFramework] " .. name .. ": " .. tostring(err)) end
				end
				task.wait(intervalFn())
			end
		end)
	end
	function X.resolve(root, path)
		local node = root
		for _, name in ipairs(path) do
			node = node and node:WaitForChild(name, 5)
		end
		return node
	end
	function X.fire(remote, ...)
		if remote:IsA("RemoteFunction") then
			local args = table.pack(...)
			local result
			task.spawn(function()
				result = table.pack(pcall(remote.InvokeServer, remote, table.unpack(args, 1, args.n)))
			end)
			local started = os.clock()
			while not result and os.clock() - started < C.InvokeTimeout and not Handle.Unloaded do
				task.wait(0.05)
			end
			if result then return result[1], result[2], result[3] end
			return false, "timeout"
		end
		return pcall(remote.FireServer, remote, ...)
	end
	function X.gate(key, alive, ...)
		local remote = X.R[key]
		if not remote then return false, "missing" end
		local readyAt = (X.last[key] or 0) + RemoteSchema[key].minInterval
		if os.clock() < readyAt then
			if not alive then return false, "rate" end
			while os.clock() < readyAt and alive() do
				task.wait(0.1)
			end
			if not alive() then return false, "cancelled" end
		end
		X.last[key] = os.clock()
		return X.fire(remote, ...)
	end
	function X.character()
		local char = X.LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then return char, hum, root end
		return nil
	end
	function X.lift(position)
		local _, hum, root = X.character()
		if not hum then return position + Vector3.new(0, 3, 0) end
		local leg = hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight or 2
		return position + Vector3.new(0, leg + root.Size.Y / 2, 0)
	end
	function X.stat(name)
		local folder = X.LP:FindFirstChild("Stats") or X.LP:FindFirstChild("leaderstats")
		local value = folder and folder:FindFirstChild(name)
		return value and tonumber(value.Value) or 0
	end
	function X.attr(name) return tonumber(X.LP:GetAttribute(name)) or 0 end
	function X.confirm(condition, alive, timeout)
		local started = os.clock()
		while os.clock() - started < (timeout or 4) do
			if condition() then return true end
			if alive and not alive() then return false end
			task.wait(0.1)
		end
		return condition()
	end
	function X.result(key, ok)
		if ok then
			X.fail[key] = 0
		else
			X.fail[key] = (X.fail[key] or 0) + 1
			if X.fail[key] >= C.MaxStepAttempts and not X.paused[key] then
				X.paused[key] = true
				X.notify(key .. " paused after failed attempts. Toggle it off and on to retry.")
			end
		end
	end
	return X
end

local function createMovement(X)
	local M = {}
	local tween, marker, walking
	local function waitFor(seconds, alive)
		local started = os.clock()
		while os.clock() - started < seconds do
			if not alive() then return false end
			task.wait(0.1)
		end
		return true
	end
	function M.stop()
		if tween then
			tween:Cancel()
			tween:Destroy()
			tween = nil
		end
		if walking then
			walking = false
			local _, hum, root = X.character()
			if hum then hum:MoveTo(root.Position) end
		end
	end
	function M.hideMarker()
		if marker then marker.Parent = nil end
	end
	function M.showMarker(position)
		if not X.F.flags.Marker then return end
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "SwimDestination"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(0, 200, 220)
			marker.Size = Vector3.new(2, 0.3, 2)
			X.onCleanup(function() marker:Destroy() end)
		end
		marker.CFrame = CFrame.new(position)
		marker.Parent = workspace
	end
	function M.isMarker(inst) return inst == marker end
	local function near(position, root)
		local d = position - root.Position
		return Vector3.new(d.X, 0, d.Z).Magnitude <= X.F.num.Arrival and math.abs(d.Y) < 8
	end
	local function leg(method, position, alive)
		local _, hum, root = X.character()
		if not root or not alive() then return false end
		M.stop()
		if method == "Click To Move" then
			local points = {position}
			if X.F.flags.Pathfinding then
				pcall(function()
					local path = X.S.Path:CreatePath()
					path:ComputeAsync(root.Position, position)
					if path.Status == Enum.PathStatus.Success then
						points = {}
						for _, waypoint in ipairs(path:GetWaypoints()) do
							table.insert(points, waypoint.Position)
						end
						table.insert(points, position)
					end
				end)
			end
			walking = true
			local started, issued, index = os.clock(), 0, 1
			while alive() and os.clock() - started < X.F.num.Timeout do
				if near(position, root) then
					walking = false
					return true
				end
				local delta = points[index] - root.Position
				if index < #points and Vector3.new(delta.X, 0, delta.Z).Magnitude < 4 then
					index = index + 1
					issued = 0
				end
				if os.clock() - issued > 1.5 then
					issued = os.clock()
					hum:MoveTo(points[index])
				end
				task.wait(0.1)
			end
			M.stop()
			return false
		end
		local goal = CFrame.new(position) * root.CFrame.Rotation
		if method == "Tween" then
			local distance = (position - root.Position).Magnitude
			local started = os.clock()
			local speed = math.max(hum.WalkSpeed, 1)
			local function play()
				local duration = (position - root.Position).Magnitude / (speed * X.F.num.TweenMult)
				tween = X.S.Tween:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = goal})
				tween:Play()
				return duration
			end
			local duration, reread = play(), false
			while alive() and os.clock() - started < duration do
				if not reread and os.clock() - started > 1 then
					reread = true
					speed = math.max(hum.WalkSpeed, 1)
					tween:Cancel()
					tween:Destroy()
					duration = os.clock() - started + play()
				end
				task.wait(0.1)
			end
			M.stop()
			if not alive() or distance ~= distance then return false end
		else
			root.AssemblyLinearVelocity = Vector3.new()
			root.CFrame = goal
		end
		X.postDelayStart = os.clock()
		return waitFor(C.PostMoveDelay, alive)
	end
	function M.moveTo(position, alive)
		local method = X.F.sel.Method
		if leg(method, position, alive) then return true end
		if method == "Click To Move" and alive() then return leg("Tween", position, alive) end
		return false
	end
	X.onCleanup(M.stop)
	return M
end

local function createSequencer(X)
	local Q = {queue = {}, current = nil, origin = nil}
	function Q.submit(job)
		local current = Q.current
		if current and not current.cancel and current.owner == job.owner and current.target == job.target then return end
		for _, other in ipairs(Q.queue) do
			if other.owner == job.owner and other.target == job.target then return end
		end
		job.time = os.clock()
		table.insert(Q.queue, job)
	end
	function Q.remove(predicate)
		for index = #Q.queue, 1, -1 do
			if predicate(Q.queue[index]) then table.remove(Q.queue, index) end
		end
	end
	function Q.cancel(predicate)
		Q.remove(predicate)
		if Q.current and predicate(Q.current) then
			Q.current.cancel = true
			X.Move.stop()
		end
	end
	local function score(job)
		if job.priority >= 3 then return job.priority end
		return math.min(3, job.priority + (os.clock() - job.time) / 20)
	end
	local function aliveFor(job)
		local char = X.character()
		return function()
			return not job.cancel and not X.Handle.Unloaded and os.clock() - job.started < C.JobTimeout and char ~= nil and X.character() == char
		end
	end
	local function step()
		if #Q.queue == 0 then
			if Q.origin and not X.anyMoverEnabled() then
				local job = {owner = "Return", target = "Origin", priority = 1, started = os.clock()}
				local origin = Q.origin
				Q.origin = nil
				Q.current = job
				pcall(X.Move.moveTo, origin, aliveFor(job))
				Q.current = nil
			end
			return
		end
		local best = 1
		for index = 2, #Q.queue do
			local a, b = score(Q.queue[index]), score(Q.queue[best])
			if a > b or (a == b and Q.queue[index].time < Q.queue[best].time) then best = index end
		end
		local job = table.remove(Q.queue, best)
		job.started = os.clock()
		Q.current = job
		X.F.action = job.owner
		local _, _, root = X.character()
		if job.chain and job.moves and not Q.origin and root then Q.origin = root.Position end
		local ok, err = pcall(job.run, aliveFor(job))
		if not ok then warn("[SwimFramework] " .. job.owner .. ": " .. tostring(err)) end
		if job.manual then X.Move.hideMarker() end
		Q.current = nil
		X.F.action = "None"
		local remaining = C.ActionDelay - (os.clock() - (X.postDelayStart or 0))
		if remaining > C.ActionDelay - 0.01 then remaining = C.ActionDelay end
		if remaining > 0 then task.wait(remaining) end
	end
	X.setLoop("Sequencer", function() return true end, function() return 0.2 end, step)
	X.track(X.LP.CharacterAdded:Connect(function() Q.origin = nil end))
	X.onCleanup(function()
		table.clear(Q.queue)
		if Q.current then Q.current.cancel = true end
	end)
	return Q
end

local function createWorld(X)
	local W = {}
	function W.unlocked(pool)
		if pool.PassAttr and X.LP:GetAttribute(pool.PassAttr) == true then return true end
		return not pool.RobuxOnly and X.stat("Rebirths") >= pool.ReqRebirths
	end
	function W.targetPool()
		local best
		for _, pool in ipairs(Data.Pools) do
			if W.unlocked(pool) then
				if pool.Name == X.F.sel.Pool then return pool end
				if not best or pool.Mult > best.Mult then best = pool end
			end
		end
		return best
	end
	function W.padPosition(id)
		local folder = workspace:FindFirstChild("SwimPools")
		for _, model in ipairs(folder and folder:GetChildren() or {}) do
			if model:GetAttribute("PoolId") == id then
				local pad, water = model:GetAttribute("PadCF"), model:GetAttribute("WaterCF")
				if pad then
					local offset = Vector3.new()
					local hitbox = model:FindFirstChild("Hitbox", true)
					if hitbox and water then
						offset = Vector3.new(hitbox.Position.X - water.X, 0, hitbox.Position.Z - water.Z)
					end
					return X.lift(pad.Position + offset)
				end
			end
		end
		return nil
	end
	function W.gearModel(key)
		local shop = workspace:FindFirstChild("ScubaGearShop")
		for _, model in ipairs(shop and shop:GetChildren() or {}) do
			if model.Name:sub(-#key) == key then return model end
		end
		return nil
	end
	function W.position(inst)
		if not inst then return nil end
		if inst:IsA("BasePart") then return inst.Position end
		if inst:IsA("Model") then return inst:GetPivot().Position end
		local part = inst:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position
	end
	function W.gearIndex(key)
		for index, gear in ipairs(Data.Gear) do
			if gear[1] == key then return index end
		end
		return 0
	end
	function W.earned(gear)
		local list = X.LP:FindFirstChild("EquippedPlatforms")
		local owned = list and ("|" .. list.Value .. "|"):find("|" .. gear[1] .. "|", 1, true)
		return X.stat("Wins") >= gear[4] or owned ~= nil
	end
	function W.bestGear()
		local best
		for _, gear in ipairs(Data.Gear) do
			if W.earned(gear) then best = gear end
		end
		return best
	end
	function W.upgradeCost(key)
		local info = Data.Upgrades[key]
		local level = X.attr(info.attribute)
		if level >= info.maxLevel then return nil end
		if info.costs then return info.costs[level + 1], level end
		local cost = info.base
		for i = 1, level do
			cost = math.floor(cost * (i % 2 == 1 and 3 or 6))
		end
		return cost, level
	end
	function W.eggs()
		local folder = X.S.RS:FindFirstChild("Resources")
		folder = folder and folder:FindFirstChild("Eggs")
		local names = {}
		for _, egg in ipairs(folder and folder:GetChildren() or {}) do
			if egg:FindFirstChild("Cost") and egg:GetAttribute("RobuxOnly") ~= true then table.insert(names, egg.Name) end
		end
		table.sort(names)
		return names, folder
	end
	function W.petCount()
		local node = X.LP:FindFirstChild("Stats")
		node = node and node:FindFirstChild("PETS")
		node = node and node:FindFirstChild("OWNED")
		return node and #node:GetChildren() or 0
	end
	function W.nextEvolution()
		local current = math.clamp(X.attr("Evolution"), 1, #Data.Evolutions)
		return Data.Evolutions[current + 1], current
	end
	function W.rebirthLevel() return 20 + 10 * X.stat("Rebirths") end
	return W
end

local function createActions(X)
	local W, F = X.World, X.F
	local A = {list = {}}
	local petCount, titleCheck = -1, 0
	local function add(spec)
		table.insert(A.list, spec)
		return spec
	end
	local function trainAt(pool, alive)
		local char = X.character()
		if not char or not pool then return end
		if char:GetAttribute("SwimPool") == pool.Id then return end
		local point = W.padPosition(pool.Id)
		if not point then return X.result("Train", false) end
		local _, _, root = X.character()
		if (root.Position - point).Magnitude < 8 then
			if not X.Move.moveTo(point + Vector3.new(0, 14, 0), alive) then return end
		end
		if not X.Move.moveTo(point, alive) then return end
		local ok = X.confirm(function() return char:GetAttribute("SwimPool") == pool.Id end, alive, 6)
		if alive() then X.result("Train", ok) end
	end
	local function canTrain(pool)
		local char = X.character()
		return char ~= nil and pool ~= nil and not X.paused.Train and char:GetAttribute("SwimPool") ~= pool.Id and X.LP:GetAttribute("InCutscene") ~= true
	end
	local function canEquip(gear)
		if not gear or X.paused.Gear or typeof(fireproximityprompt) ~= "function" then return false end
		return W.gearIndex(gear[1]) > W.gearIndex(X.LP:GetAttribute("EquippedPad")) and W.gearModel(gear[1]) ~= nil
	end
	local function equip(gear, alive)
		local model = W.gearModel(gear[1])
		local pad = model and (model:FindFirstChild("Pad") or model)
		local point = W.position(pad)
		if not point or not X.Move.moveTo(point + Vector3.new(0, 4, 0), alive) then return end
		local prompt = model:FindFirstChild("GearPrompt", true)
		if prompt and alive() then
			pcall(fireproximityprompt, prompt)
			local ok = X.confirm(function() return X.LP:GetAttribute("EquippedPad") == gear[1] end, alive, 6)
			X.result("Gear", ok)
		end
	end
	local function rebirth(alive)
		local before = X.stat("Rebirths")
		if X.stat("Level") < W.rebirthLevel() then return end
		if X.gate("Rebirth", alive) then
			X.result("Rebirth", X.confirm(function() return X.stat("Rebirths") > before end, alive))
		end
	end

	function A.step() return X.attr("TutorialStep") end
	function A.tutorialPause()
		local step = A.step()
		if step == 103 or step == 104 then return "Dive and Wins steps need manual play" end
		if X.paused.Tutorial or X.paused.Train or X.paused.Gear or X.paused.Rebirth then return "Failed attempts, toggle off and on" end
		if step == 105 and typeof(fireproximityprompt) ~= "function" then return "Executor lacks prompt support" end
		return nil
	end
	function A.tutorialBlocks()
		local step = A.step()
		return F.flags.Tutorial and step > 0 and step < C.Done and not A.tutorialPause()
	end
	add({name = "Tutorial", flag = "Tutorial", priority = 3, moves = true,
		canRun = function()
			if not A.tutorialBlocks() then return false end
			local step = A.step()
			if step == 101 or step == 102 or step == 106 then return canTrain(Data.Pools[1]) end
			if step == 105 then
				local key = X.LP:GetAttribute("TutorialGearKey") or "scuba_01"
				local gear = Data.Gear[W.gearIndex(key)]
				return gear ~= nil and W.earned(gear) and canEquip(gear)
			end
			return step == 107 and X.stat("Level") >= W.rebirthLevel()
		end,
		run = function(alive)
			local step = A.step()
			if step == 105 then
				local gear = Data.Gear[W.gearIndex(X.LP:GetAttribute("TutorialGearKey") or "scuba_01")]
				if gear then equip(gear, alive) end
			elseif step == 107 then
				rebirth(alive)
			else
				trainAt(Data.Pools[1], alive)
			end
		end})
	add({name = "Gear", flag = "Gear", chain = true, moves = true, priority = 1,
		canRun = function() return canEquip(W.bestGear()) end,
		run = function(alive)
			local gear = W.bestGear()
			if canEquip(gear) then equip(gear, alive) end
		end})
	local function pickUpgrade()
		local any = next(F.sel.Upgrades) == nil
		local best, bestCost
		for _, key in ipairs(Data.UpgradeOrder) do
			local cost = W.upgradeCost(key)
			if (any or F.sel.Upgrades[key]) and cost and cost <= X.stat("Wins") and (not bestCost or cost < bestCost) then
				best, bestCost = key, cost
			end
		end
		return best
	end
	add({name = "Upgrade", flag = "Upgrade", chain = true, priority = 1,
		canRun = function() return not X.paused.Upgrade and pickUpgrade() ~= nil end,
		run = function(alive)
			local key = pickUpgrade()
			if not key then return end
			local _, level = W.upgradeCost(key)
			if X.gate("Upgrade", alive, key, "wins") then
				X.result("Upgrade", X.confirm(function() return X.attr(Data.Upgrades[key].attribute) > level end, alive))
			end
		end})
	add({name = "Evolve", flag = "Evolve", chain = true, priority = 1,
		canRun = function()
			local nextStage = W.nextEvolution()
			return not X.paused.Evolve and nextStage ~= nil and X.stat("Level") >= nextStage[2]
		end,
		run = function(alive)
			local _, current = W.nextEvolution()
			local ok = X.gate("Evolve", alive, "Evolve")
			if ok then
				X.result("Evolve", X.confirm(function() return X.attr("Evolution") > current end, alive))
			end
		end})
	add({name = "Rebirth", flag = "Rebirth", chain = true, priority = 1,
		canRun = function() return not X.paused.Rebirth and X.stat("Level") >= W.rebirthLevel() end,
		run = rebirth})
	local function selectedEgg()
		local _, folder = W.eggs()
		local egg = folder and folder:FindFirstChild(F.sel.Egg)
		if egg and egg:FindFirstChild("Cost") and egg:GetAttribute("RobuxOnly") ~= true then return egg end
		return nil
	end
	add({name = "Hatch", flag = "Hatch", moves = true, priority = 1,
		canRun = function()
			local egg = selectedEgg()
			return not X.paused.Hatch and egg ~= nil and X.stat("Wins") >= egg.Cost.Value and W.petCount() < C.PetLimit
		end,
		run = function(alive)
			local egg = selectedEgg()
			local hatchers = workspace:FindFirstChild("Hatchers")
			local point = egg and hatchers and W.position(hatchers:FindFirstChild(egg.Name))
			if not point then return X.result("Hatch", false) end
			if not X.Move.moveTo(point + Vector3.new(6, 4, 0), alive) then return end
			local ok, pet = X.gate("BuyEgg", alive, egg)
			if alive() then X.result("Hatch", ok and pet and true or false) end
		end})
	add({name = "Pets", flag = "Pets", priority = 1,
		canRun = function() return not X.paused.Pets and W.petCount() > 0 and W.petCount() ~= petCount end,
		run = function(alive)
			local count = W.petCount()
			local ok, reply = X.gate("EquipBest", alive)
			local good = ok and type(reply) == "table" and reply.ok
			if good then petCount = count end
			X.result("Pets", good)
		end})
	add({name = "Roll Title", flag = "Roll", priority = 1,
		canRun = function() return not X.paused.Roll and X.stat("Wins") >= Data.TitleRollCost end,
		run = function(alive)
			local ok, reply = X.gate("RollTitle", alive, "Normal")
			X.result("Roll", ok and type(reply) == "table" and reply.ok)
		end})
	add({name = "Equip Title", flag = "Title", priority = 1,
		canRun = function() return not X.paused.Title and os.clock() - titleCheck > 15 end,
		run = function(alive)
			titleCheck = os.clock()
			local ok, reply = X.gate("TitleData", alive)
			if not (ok and type(reply) == "table" and reply.ok and type(reply.owned) == "table") then return X.result("Title", false) end
			local minimum = table.find(Data.RarityOrder, F.sel.Rarity) or 1
			local current, best, bestMult = 0, nil, 0
			for _, title in ipairs(Data.Titles) do
				if title[1] == reply.equipped then current = title[3] end
				if reply.owned[title[1]] and title[2] >= minimum and title[3] > bestMult then
					best, bestMult = title[1], title[3]
				end
			end
			if best and bestMult > current then
				local sent, answer = X.gate("EquipTitle", alive, best)
				X.result("Title", sent and type(answer) == "table" and answer.ok)
			end
		end})
	local function potionToUse()
		for _, potion in ipairs(Data.Potions) do
			if X.attr(potion[2]) > 0 and X.attr(potion[3]) <= workspace:GetServerTimeNow() then return potion end
		end
		return nil
	end
	add({name = "Use Potion", flag = "UsePotion", priority = 1,
		canRun = function() return not X.paused.UsePotion and potionToUse() ~= nil end,
		run = function(alive)
			local potion = potionToUse()
			if not potion then return end
			local ok, reply = X.gate("Potion", alive, "use", potion[1])
			X.result("UsePotion", ok and type(reply) == "table" and reply.ok)
		end})
	add({name = "Train", flag = "Train", chain = true, moves = true, priority = 1,
		canRun = function() return canTrain(W.targetPool()) end,
		run = function(alive) trainAt(W.targetPool(), alive) end})

	function A.enabled(action)
		return F.flags[action.flag] or (action.chain and F.flags.Auto) or false
	end
	function X.anyMoverEnabled()
		for _, action in ipairs(A.list) do
			if action.moves and A.enabled(action) and (action.name ~= "Tutorial" or A.tutorialBlocks()) then return true end
		end
		return false
	end
	function A.purge()
		X.Seq.remove(function(job)
			return job.action ~= nil and not A.enabled(job.action)
		end)
	end
	X.setLoop("Orchestrator", function() return true end, function() return 0.3 end, function()
		A.purge()
		if not X.character() then return end
		local blocked = A.tutorialBlocks()
		for _, action in ipairs(A.list) do
			if A.enabled(action) and (not blocked or action.name == "Tutorial") and action.canRun() then
				X.Seq.submit({owner = action.name, target = action.name, priority = action.priority, run = action.run, moves = action.moves, chain = action.priority == 1, action = action})
			end
		end
	end)
	return A
end

local function createRemoteLoops(X)
	local F = X.F
	local bubbles = {}
	local groupDone = false
	task.spawn(function()
		local missing = {}
		local found = 0
		for key, info in pairs(RemoteSchema) do
			local remote = X.resolve(X.S.RS, info.path)
			if remote and remote:IsA(info.kind) then
				X.R[key] = remote
				found = found + 1
			else
				table.insert(missing, key)
			end
		end
		if X.Handle.Unloaded then return end
		X.notify("Remotes found: " .. found .. ", missing: " .. #missing .. (#missing > 0 and " (" .. table.concat(missing, ", ", 1, math.min(3, #missing)) .. ")" or ""))
		local events = X.resolve(X.S.RS, {"BubbleEvents"})
		local spawned = events and events:WaitForChild("Spawned", 5)
		if spawned and not X.Handle.Unloaded then
			X.track(spawned.OnClientEvent:Connect(function(info)
				if type(info) == "table" and type(info.id) == "string" and type(info.tier) == "number" and info.tier <= 3 then
					bubbles[info.id] = os.clock()
				end
			end))
			for _, name in ipairs({"Popped", "Removed"}) do
				local event = events:FindFirstChild(name)
				if event then
					X.track(event.OnClientEvent:Connect(function(id) if type(id) == "string" then bubbles[id] = nil end end))
				end
			end
		end
	end)
	X.setLoop("Bubbles", function() return true end, function() return 0.3 + math.random() * 0.1 end, function()
		local pick, stamp
		for id, born in pairs(bubbles) do
			local age = os.clock() - born
			if age > C.BubbleLife then
				bubbles[id] = nil
			elseif (F.flags.Bubbles or F.flags.Auto) and age >= C.BubbleAge and (not stamp or born < stamp) then
				pick, stamp = id, born
			end
		end
		if pick and X.gate("Pop", nil, pick) then bubbles[pick] = nil end
	end)
	local function alive() return not X.Handle.Unloaded and F.flags.Free end
	X.setLoop("FreeRewards", function() return F.flags.Free end, function() return 2 end, function()
		if not groupDone and not X.paused.Group and X.R.GroupReward and X.LP:GetAttribute("GroupRewardClaimed") == false then
			local ok, status = X.gate("GroupReward", alive, true)
			if ok and status == "granted" then
				groupDone = true
				X.notify("Group reward claimed")
			elseif ok and status == "notingroup" then
				groupDone = true
				X.notify("Join +1 Swimming Games to claim the group reward")
			else
				X.result("Group", false)
			end
		end
		local nextAt = X.LP:GetAttribute("PotionFreeNextAt")
		if nextAt and nextAt <= workspace:GetServerTimeNow() and not X.paused.FreePotion and X.R.Potion then
			local ok, reply = X.gate("Potion", alive, "claimFree")
			X.result("FreePotion", ok and type(reply) == "table" and reply.ok)
		end
		if X.attr("PendingOfflinePower") >= 1 and not X.paused.Offline and X.R.Offline then
			if X.gate("Offline", alive) then
				X.result("Offline", X.confirm(function() return X.attr("PendingOfflinePower") < 1 end, alive))
			end
		end
	end)
end

local function createCutscenes(X)
	local A = {count = 0, last = "None"}
	local done = setmetatable({}, {__mode = "k"})
	X.setLoop("AnimationSkip", function() return X.F.AnimSkip.Cutscene end, function() return 0.2 end, function()
		local gui = X.LP:FindFirstChild("PlayerGui")
		gui = gui and gui:FindFirstChild("StormIntroGui")
		local button = gui and gui:FindFirstChild("Skip", true)
		if button and not done[button] and button:IsA("TextButton") and button.Visible and button.TextTransparency < 1 and typeof(firesignal) == "function" then
			if pcall(firesignal, button.Activated) then
				done[button] = true
				A.count = A.count + 1
				A.last = "Storm Intro"
			end
		end
	end)
	return A
end

local function createPower(X)
	local P = {applied = {}, queue = {}, head = 1, touched = {}, speeds = setmetatable({}, {__mode = "k"}), cap = nil, originalCap = nil, disabled = 0}
	local originals = setmetatable({}, {__mode = "k"})
	local classes = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}
	local names = {"Particles", "Post", "Quality", "Anims", "Render"}
	for _, name in ipairs(names) do
		P.touched[name] = setmetatable({}, {__mode = "k"})
	end
	function P.active(name)
		local flags = X.F.PowerSaver
		return flags[name] or (name ~= "Render" and flags.All) or false
	end
	local function change(saver, inst, property, value)
		local store = originals[inst]
		if not store then
			store = {}
			originals[inst] = store
		end
		if store[property] == nil then store[property] = inst[property] end
		if store[property] ~= value then
			P.touched[saver][inst] = property
			inst[property] = value
		end
	end
	local function revert(saver, inst, property)
		local store = originals[inst]
		if store and store[property] ~= nil then inst[property] = store[property] end
		P.touched[saver][inst] = nil
	end
	local function push(saver, inst, on)
		table.insert(P.queue, {saver, inst, on})
	end
	local function eligible(saver, inst)
		if saver == "Particles" then
			local char = X.LP.Character
			if (char and inst:IsDescendantOf(char)) or X.Move.isMarker(inst) then return false end
			for _, class in ipairs(classes) do
				if inst:IsA(class) then return true end
			end
			return false
		end
		return inst:IsA("PostEffect")
	end
	local function start(name)
		if name == "Particles" then
			for _, inst in ipairs(workspace:GetDescendants()) do
				if eligible(name, inst) then push(name, inst, true) end
			end
		elseif name == "Post" then
			for _, root in ipairs({X.S.Lighting, workspace.CurrentCamera}) do
				for _, inst in ipairs(root:GetDescendants()) do
					if eligible(name, inst) then push(name, inst, true) end
				end
			end
			pcall(change, name, X.S.Lighting, "GlobalShadows", false)
		elseif name == "Quality" then
			pcall(function() change(name, settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01) end)
		elseif name == "Render" then
			pcall(function() X.S.Run:Set3dRenderingEnabled(false) end)
		end
	end
	local function stopSaver(name)
		if name == "Render" then
			pcall(function() X.S.Run:Set3dRenderingEnabled(true) end)
		elseif name == "Anims" then
			for track, speed in pairs(P.speeds) do
				pcall(function() track:AdjustSpeed(speed) end)
				P.speeds[track] = nil
			end
		else
			for inst in pairs(P.touched[name]) do
				push(name, inst, false)
			end
		end
	end
	local function freeze()
		for _, player in ipairs(X.S.Players:GetPlayers()) do
			local char = player ~= X.LP and player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					if track.Speed ~= 0 then
						if P.speeds[track] == nil then P.speeds[track] = track.Speed end
						track:AdjustSpeed(0)
					end
				end
			end
		end
	end
	local function applyCap()
		if typeof(setfpscap) ~= "function" or typeof(getfpscap) ~= "function" then return end
		local selection = X.F.sel.Cap
		if selection == P.cap then return end
		if selection == "Default" then
			if P.originalCap then pcall(setfpscap, P.originalCap) end
		else
			if not P.originalCap then pcall(function() P.originalCap = getfpscap() end) end
			if P.originalCap then pcall(setfpscap, tonumber(selection)) end
		end
		P.cap = selection
	end
	local function onAdded(saver, inst)
		if P.active(saver) and eligible(saver, inst) then push(saver, inst, true) end
	end
	X.track(workspace.DescendantAdded:Connect(function(inst) onAdded("Particles", inst) end))
	X.track(X.S.Lighting.DescendantAdded:Connect(function(inst) onAdded("Post", inst) end))
	X.setLoop("PowerSaver", function() return true end, function() return 0.5 end, function()
		for _, name in ipairs(names) do
			local active = P.active(name)
			if active ~= (P.applied[name] or false) then
				P.applied[name] = active
				if active then start(name) else stopSaver(name) end
			end
		end
		if P.applied.Anims then freeze() end
		applyCap()
		local processed = 0
		while processed < C.PowerStepCap and P.head <= #P.queue do
			local item = P.queue[P.head]
			P.head = P.head + 1
			processed = processed + 1
			local saver, inst, on = item[1], item[2], item[3]
			if on and P.active(saver) then
				pcall(change, saver, inst, "Enabled", false)
			elseif not on and not P.active(saver) then
				pcall(revert, saver, inst, "Enabled")
				if inst == X.S.Lighting then pcall(revert, saver, inst, "GlobalShadows") end
			end
		end
		if P.head > #P.queue then
			table.clear(P.queue)
			P.head = 1
		end
		local active, disabled = {}, 0
		for _, name in ipairs(names) do
			if P.active(name) then table.insert(active, name) end
		end
		for _, name in ipairs({"Particles", "Post"}) do
			for _ in pairs(P.touched[name]) do disabled = disabled + 1 end
		end
		if X.powerStatus then
			X.powerStatus:SetContent("Active: " .. (#active > 0 and table.concat(active, ", ") or "None") .. "\nInstances disabled: " .. disabled .. "\nFPS cap: " .. X.F.sel.Cap)
		end
	end)
	function P.restoreAll()
		table.clear(P.queue)
		P.head = 1
		pcall(function() X.S.Run:Set3dRenderingEnabled(true) end)
		stopSaver("Anims")
		for inst, store in pairs(originals) do
			for property, value in pairs(store) do
				pcall(function() inst[property] = value end)
			end
		end
		for _, name in ipairs(names) do
			table.clear(P.touched[name])
			P.applied[name] = false
		end
		if P.originalCap then pcall(setfpscap, P.originalCap) end
		P.cap = "Default"
	end
	X.onCleanup(P.restoreAll)
	return P
end

local function createUI(X, Window)
	local F, W = X.F, X.World
	local U = {paragraphs = {}}
	local function tab(name)
		local created = Window:CreateTab(name)
		table.insert(X.Handle.Tabs, created)
		if not X.Handle.Tab then X.Handle.Tab = created end
		return created
	end
	local function toggle(page, name, key, options)
		options = options or {}
		local store = options.store or F.flags
		local object
		store[key] = false
		object = page:CreateToggle({Name = name, Description = options.desc, Flag = not options.noFlag and ("sw_" .. key .. (options.store and "_opt" or "")) or nil, CurrentValue = options.default or false, Callback = function(state)
			if X.Handle.Unloaded then return end
			store[key] = state and not options.blocked
			if not state then
				for _, id in ipairs({key, "Train", "Gear", "Rebirth"}) do
					X.paused[id] = nil
					X.fail[id] = 0
				end
				if options.off then options.off() end
				if X.Actions then X.Actions.purge() end
			elseif options.blocked then
				X.notify(options.blocked)
			end
		end})
		store[key] = object.State() and not options.blocked
		return object
	end
	local function auto(page, name, key, options)
		X.toggles[key] = toggle(page, name, key, options)
	end
	local function dropdown(page, name, key, list, default, callback)
		local object
		local function store(value)
			F.sel[key] = value
			if callback then callback(value) end
		end
		object = page:CreateDropdown({Name = name, Options = list, CurrentOption = default, Flag = "sw_dd_" .. key, Callback = store})
		if not table.find(object.State and list or {}, object.State()) then object:Set(default) end
		store(object.State())
		X.drops[key] = object
		return object
	end
	local function paragraph(page, title)
		local _, _, _, controller = page:CreateParagraph({Title = title, Content = "Loading"})
		return controller
	end
	local function button(page, name, label, fn, desc)
		page:CreateButton({Name = name, Interact = label, Description = desc, Callback = function()
			if not X.Handle.Unloaded then fn() end
		end})
	end

	local function statistics()
		local page = tab("Statistics")
		local leader = paragraph(page, "Leaderstats")
		local attrs = paragraph(page, "Player Attributes")
		local folderLinks, folder = {}, nil
		local function dirty() X.dirtyStats = true end
		local function separate(value)
			if type(value) == "number" then
				local whole, fraction = tostring(math.floor(value * 100 + 0.5) / 100):match("^(%-?%d+)(.*)$")
				if not whole or fraction:find("e") then return tostring(value) end
				return (whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(%-?),", "%1")) .. fraction
			end
			if type(value) == "table" or typeof(value) == "Instance" then return typeof(value) end
			return tostring(value)
		end
		local function lines(map)
			local keys = {}
			for key in pairs(map) do table.insert(keys, key) end
			table.sort(keys)
			for index, key in ipairs(keys) do
				keys[index] = key .. ": " .. separate(map[key])
			end
			return #keys > 0 and table.concat(keys, "\n") or "No data"
		end
		local function unlink()
			for _, link in ipairs(folderLinks) do link:Disconnect() end
			table.clear(folderLinks)
		end
		local function watch(found)
			if not found or found == folder or X.Handle.Unloaded then return end
			unlink()
			folder = found
			local function hook(child)
				if child:IsA("ValueBase") then
					table.insert(folderLinks, child.Changed:Connect(dirty))
				end
				table.insert(folderLinks, child.AttributeChanged:Connect(dirty))
				dirty()
			end
			for _, child in ipairs(found:GetChildren()) do hook(child) end
			table.insert(folderLinks, found.ChildAdded:Connect(hook))
			table.insert(folderLinks, found.ChildRemoved:Connect(dirty))
		end
		X.onCleanup(unlink)
		task.spawn(function() watch(X.LP:WaitForChild("leaderstats", 30)) end)
		X.track(X.LP.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then watch(child) end
		end))
		X.track(X.LP.AttributeChanged:Connect(dirty))
		X.setLoop("StatisticsRefresh", function() return X.dirtyStats end, function() return 0.7 end, function()
			X.dirtyStats = false
			local values = {}
			for _, child in ipairs(folder and folder:GetChildren() or {}) do
				values[child.Name] = child:IsA("ValueBase") and child.Value or child
			end
			leader:SetContent(lines(values))
			attrs:SetContent(lines(X.LP:GetAttributes()))
		end)
	end

	local function farm()
		local page = tab("Auto Farm")
		auto(page, "Auto Progress", "Auto")
		auto(page, "Auto Pop Bubbles", "Bubbles")
		U.status = paragraph(page, "Status")
		page = tab("Training")
		local pools = {"Best Unlocked"}
		for _, pool in ipairs(Data.Pools) do table.insert(pools, pool.Name) end
		auto(page, "Auto Train", "Train")
		dropdown(page, "Training Pool", "Pool", pools, "Best Unlocked")
		page = tab("Rebirth and Progress")
		auto(page, "Auto Rebirth", "Rebirth")
		auto(page, "Auto Evolve", "Evolve")
		local gearOptions = typeof(fireproximityprompt) ~= "function" and {desc = "Needs prompt support", blocked = "Executor lacks prompt support"} or nil
		auto(page, "Auto Equip Best Gear", "Gear", gearOptions)
		U.goal = paragraph(page, "Next Goal")
	end

	local function shop()
		local page = tab("Shop and Eggs")
		page:CreateSection("Upgrades")
		auto(page, "Auto Buy Upgrades", "Upgrade")
		local function readUpgrades(value)
			local set = {}
			for k, v in pairs(type(value) == "table" and value or {}) do
				if type(k) == "number" then set[v] = true elseif v then set[k] = true end
			end
			F.sel.Upgrades = set
		end
		local multi = page:CreateDropdown({Name = "Upgrades (none means all)", Options = Data.UpgradeOrder, MultipleOptions = true, Flag = "sw_dd_Upgrades", Callback = readUpgrades})
		readUpgrades(multi.State())
		page:CreateSection("Eggs and Pets")
		local eggs = W.eggs()
		if #eggs == 0 then eggs = {"Basic"} end
		auto(page, "Auto Hatch Egg", "Hatch")
		local eggDrop = dropdown(page, "Egg", "Egg", eggs, table.find(eggs, "Basic") and "Basic" or eggs[1])
		local _, folder = W.eggs()
		if folder then
			X.track(folder.ChildAdded:Connect(function()
				task.defer(function()
					if not X.Handle.Unloaded then eggDrop:Refresh((W.eggs()), true) end
				end)
			end))
		end
		auto(page, "Auto Equip Best Pets", "Pets")
		page:CreateSection("Titles and Potions")
		auto(page, "Auto Roll Title", "Roll", {desc = "Spends 10 Wins"})
		auto(page, "Auto Equip Best Title", "Title")
		dropdown(page, "Minimum Rarity", "Rarity", Data.RarityOrder, "Common")
		auto(page, "Auto Use Potions", "UsePotion", {desc = "Consumes owned potions"})
	end

	local function stages()
		local page = tab("Stages")
		for index, name in ipairs({"Auto Stage", "Auto Advance", "Loop Last Stage"}) do
			auto(page, name, "Stage" .. index, {desc = C.NoData, blocked = C.NoData})
		end
		local zones = {}
		for _, zone in ipairs(Data.Zones) do table.insert(zones, zone[1]) end
		dropdown(page, "Starting Stage", "Stage", zones, zones[1])
		U.stage = paragraph(page, "Stage Status")
	end

	local function progress()
		local page = tab("Progress Skip")
		auto(page, "Auto Tutorial", "Tutorial", {default = true, off = function() X.paused.Tutorial = nil end})
		auto(page, "Auto Claim Free Rewards", "Free", {default = true, off = function()
			X.paused.Group, X.paused.FreePotion, X.paused.Offline = nil, nil, nil
		end})
		U.progress = paragraph(page, "Progress Status")
	end

	local function animations()
		local page = tab("Animations")
		local skipOptions = {store = F.AnimSkip}
		if typeof(firesignal) ~= "function" then
			skipOptions.blocked = "Executor lacks signal support"
			skipOptions.desc = "Needs signal support"
		end
		local restorable = {toggle(page, "Skip Cutscenes", "Cutscene", skipOptions)}
		U.anim = paragraph(page, "Animation Status")
		page:CreateSection("Power Saver")
		local savers = {{"Battery Saver (All)", "All"}, {"Disable Particles And Trails", "Particles"}, {"Disable Post Effects And Shadows", "Post"}, {"Lowest Graphics Quality", "Quality"}, {"Freeze Other Players Animations", "Anims"}, {"Pause 3D Rendering", "Render", "Blank screen, saves most power"}}
		for _, saver in ipairs(savers) do
			table.insert(restorable, toggle(page, saver[1], saver[2], {store = F.PowerSaver, desc = saver[3]}))
		end
		local hasCap = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"
		local capDrop
		capDrop = page:CreateDropdown({Name = "FPS Cap", Options = {"Default", "60", "30", "20", "15"}, CurrentOption = "Default", Flag = "sw_dd_Cap", Description = not hasCap and "Executor lacks FPS cap" or nil, Callback = function(value)
			F.sel.Cap = value
			if not hasCap and value ~= "Default" then X.notify("Executor lacks FPS cap") end
		end})
		F.sel.Cap = capDrop.State() or "Default"
		X.powerStatus = paragraph(page, "Power Saver Status")
		button(page, "Restore Animations", "Restore", function()
			for _, object in ipairs(restorable) do object.Set(object.Set and false) end
			capDrop:Set("Default")
			X.Power.restoreAll()
		end)
	end

	local function teleport()
		local page = tab("Teleport")
		local destinations = {}
		local function collect()
			table.clear(destinations)
			local list = {}
			local function add(name, getter)
				destinations[name] = getter
				table.insert(list, name)
			end
			for _, pool in ipairs(Data.Pools) do
				add("Pool: " .. pool.Name, function() return W.padPosition(pool.Id) end)
			end
			for _, gear in ipairs(Data.Gear) do
				add("Gear: " .. gear[2], function()
					local position = W.position(W.gearModel(gear[1]))
					return position and position + Vector3.new(0, 4, 0)
				end)
			end
			local hatchers = workspace:FindFirstChild("Hatchers")
			for _, hatcher in ipairs(hatchers and hatchers:GetChildren() or {}) do
				add("Egg: " .. hatcher.Name, function()
					local position = hatcher.Parent and W.position(hatcher)
					return position and position + Vector3.new(6, 4, 0)
				end)
			end
			add("Diving Board", function()
				local position = W.position(workspace:FindFirstChild("DivingBoard"))
				return position and position + Vector3.new(0, 5, 0)
			end)
			return list
		end
		local list = collect()
		dropdown(page, "Movement Method", "Method", {"Click To Move", "Teleport", "Tween"}, "Teleport")
		local destination = dropdown(page, "Destination", "Destination", list, list[1])
		button(page, "Refresh Destinations", "Refresh", function() destination:Refresh(collect(), true) end)
		local clickToggle = toggle(page, "Click Destination", "Click", {noFlag = true, off = function()
			X.Seq.remove(function(job) return job.click end)
		end})
		X.toggles.Click = clickToggle
		toggle(page, "Show Destination Marker", "Marker", {default = true, off = function() X.Move.hideMarker() end})
		F.flags.Marker = true
		toggle(page, "Use Pathfinding", "Pathfinding")
		local function slider(name, key, range, step, suffix)
			page:CreateSlider({Name = name, Range = range, Increment = step, CurrentValue = F.num[key], Suffix = suffix, Flag = "sw_num_" .. key, Callback = function(value) F.num[key] = value end})
		end
		slider("Tween Speed Multiplier", "TweenMult", {0.25, 4}, 0.05, "x")
		slider("Arrival Distance", "Arrival", {2, 15}, 1, " studs")
		slider("Move Timeout", "Timeout", {5, 45}, 1, "s")
		local function manual(point, click)
			X.Seq.cancel(function(job) return job.manual end)
			if X.Seq.current and X.Seq.current.priority < 4 then
				X.Seq.current.cancel = true
				X.Move.stop()
			end
			X.Move.showMarker(point)
			X.Seq.submit({owner = "ManualClick", target = tostring(point), priority = 4, manual = true, click = click, moves = true, run = function(alive) X.Move.moveTo(point, alive) end})
		end
		button(page, "Move To Selected", "Move", function()
			local getter = destinations[F.sel.Destination]
			local point = getter and getter()
			if point then manual(point) else X.notify("No valid destination") end
		end)
		button(page, "Cancel Movement", "Cancel", function()
			X.Seq.cancel(function(job) return job.manual end)
			X.Move.hideMarker()
		end)
		local lastWarn = 0
		local function click(position, mouse)
			local camera = workspace.CurrentCamera
			local ray = mouse and camera:ViewportPointToRay(position.X, position.Y) or camera:ScreenPointToRay(position.X, position.Y)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {X.LP.Character}
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if hit and hit.Position.Y > workspace.FallenPartsDestroyHeight then
				manual(X.lift(hit.Position), true)
			elseif os.clock() - lastWarn > 4 then
				lastWarn = os.clock()
				X.notify("No valid destination")
			end
		end
		X.track(X.S.UIS.InputBegan:Connect(function(input, processed)
			if F.flags.Click and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				click(X.S.UIS:GetMouseLocation(), true)
			end
		end))
		X.track(X.S.UIS.TouchTapInWorld:Connect(function(position, processed)
			if F.flags.Click and not processed then click(position, false) end
		end))
	end

	local function utils()
		local page = tab("Utils")
		button(page, "Stop All Automation", "Stop", function()
			for key, object in pairs(X.toggles) do
				object.Set(false)
				F.flags[key] = false
			end
			table.clear(X.Seq.queue)
			X.Seq.cancel(function() return true end)
			X.Seq.origin = nil
			X.Move.stop()
			X.Move.hideMarker()
		end)
	end

	statistics()
	farm()
	shop()
	stages()
	progress()
	animations()
	teleport()
	utils()

	X.setLoop("Status", function() return true end, function() return 0.8 end, function()
		local pool = W.targetPool()
		U.status:SetContent("Action: " .. F.action .. "\nTarget pool: " .. (pool and pool.Name or "None"))
		local level, goal = X.stat("Level"), W.rebirthLevel()
		local evolution = W.nextEvolution()
		local text = "Rebirth: level " .. level .. " / " .. goal .. " (" .. math.max(0, goal - level) .. " left)"
		if evolution then
			text = text .. "\nEvolve " .. evolution[1] .. ": level " .. level .. " / " .. evolution[2] .. " (" .. math.max(0, evolution[2] - level) .. " left)"
		end
		for _, gear in ipairs(Data.Gear) do
			if not W.earned(gear) then
				text = text .. "\n" .. gear[2] .. ": " .. X.stat("Wins") .. " / " .. gear[4] .. " Wins"
				break
			end
		end
		U.goal:SetContent(text)
		local best, total, zoneName, remaining = X.attr("BestSwim"), 0, Data.Zones[#Data.Zones][1], 0
		for _, zone in ipairs(Data.Zones) do
			total = total + zone[2]
			if best < total then
				zoneName, remaining = zone[1], total - best
				break
			end
		end
		U.stage:SetContent("Furthest stage: " .. zoneName .. "\nBest swim: " .. math.floor(best) .. "\nNext line in: " .. math.floor(remaining) .. "\nState: Idle")
		local step = X.Actions.step()
		local reason = step < C.Done and X.Actions.tutorialPause() or "None"
		U.progress:SetContent("Tutorial step: " .. step .. " / " .. C.Done .. "\nRequired: " .. (Data.TutorialSteps[step] or "Unknown") .. "\nSkips: normal completion only\nBlocked: " .. reason)
		U.anim:SetContent("Cutscene skip: " .. (F.AnimSkip.Cutscene and "On" or "Off") .. "\nSkipped: " .. X.Cuts.count .. "\nLast: " .. X.Cuts.last)
	end)
	task.defer(function()
		if X.Handle.Unloaded then return end
		for _, key in ipairs({"Tutorial", "Free"}) do
			pcall(function() X.toggles[key].Set(true) end)
		end
	end)
end

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}
	local X
	function Handle.Unload()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			if X then
				for name in pairs(X.gen) do X.gen[name] = X.gen[name] + 1 end
				for index = #X.cleanups, 1, -1 do pcall(X.cleanups[index]) end
				table.clear(X.cleanups)
			end
		end
	end
	local ok, err = pcall(function()
		local env = _G
		pcall(function() env = getgenv() end)
		if env[C.GuardKey] then pcall(env[C.GuardKey]) end
		env[C.GuardKey] = Handle.Unload
		X = createCore(Gui, Handle)
		X.Move = createMovement(X)
		X.World = createWorld(X)
		X.Seq = createSequencer(X)
		X.Actions = createActions(X)
		createRemoteLoops(X)
		X.Cuts = createCutscenes(X)
		X.Power = createPower(X)
		createUI(X, Window)
	end)
	if not ok then
		pcall(function() Gui:Notify({Title = "Setup Error", Content = tostring(err), Duration = 8}) end)
	end
	return Handle
end

return Framework