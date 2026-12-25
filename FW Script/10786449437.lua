local Framework = {}

function Framework.AddScript(Window, Gui)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Tags = game:GetService("CollectionService")
local Paths = game:GetService("PathfindingService")
local LP = Players.LocalPlayer

local Handle = {Tabs = {}, Tab = nil, Unloaded = false, Unload = nil}
local K = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, MaxStepAttempts = 2, PowerStepCap = 150}
local cleanups, conns, gen = {}, {}, {}
local function onCleanup(f) table.insert(cleanups, f) end
local function track(c) table.insert(conns, c) return c end
local function notify(text) pcall(function() Gui:Notify({Title = "Framework", Content = tostring(text), Duration = 4}) end) end
local throttled = {}
local function notifyOnce(key, text, gap)
	if not throttled[key] or os.clock() - throttled[key] > (gap or 30) then
		throttled[key] = os.clock()
		notify(text)
	end
end

local function unload()
	if Handle.Unloaded then return end
	Handle.Unloaded = true
	for name in pairs(gen) do gen[name] += 1 end
	for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	table.clear(cleanups)
	table.clear(conns)
end
Handle.Unload = unload
pcall(function()
	local env = typeof(getgenv) == "function" and getgenv() or _G
	if env.FrameworkRunGuard then pcall(env.FrameworkRunGuard) end
	env.FrameworkRunGuard = unload
end)

local S = {
	flags = {},
	sel = {stage = "Best Affordable", egg = "egg_1", item = "stamina_injection", world = "World1", tp = 2, rebirthAt = "1000", trigger = "20%", finish = "Walk To Win Pad", resume = "100%", method = "Click To Move", dest = "", rarity = "Uncommon"},
	num = {tween = 1, arrive = 4, timeout = 20},
	skip = {},
	power = {fps = "Default"},
	marker = true,
	pathfind = false,
	resumeAfter = true,
	status = "Idle",
	action = "None",
	cursor = nil,
	wins = 0,
	lastEnd = nil,
	stageDone = false,
	finishing = false,
	finishPaused = false
}

local GameData = {Inferred = {}}
GameData.Currencies = {"Strength", "Wins", "Rebirths"}
GameData.Rebirths = {WinsPerPoint = 1000, FirstRebirthWins = 1000, PerRebirthBonus = 1}
GameData.Levels = {StartLevel = 1, FirstLevelCost = 5, Growth = 1.35, MaxLevel = 2300}
GameData.Worlds = {
	World1 = {Name = "World 1", RouteData = "RouteData", RunStrengthScale = 1, StageCount = 25},
	World2 = {Name = "Space", RouteData = "RouteData_World2", RunStrengthScale = 3e16, StageCount = 25}
}
GameData.WorldOrder = {"World1", "World2"}
local function stageRows(names, strength, reward, speed)
	local rows = {}
	for i, n in ipairs(names) do
		rows[i] = {Index = i, Name = n, Length = 250 + (i - 1) * 75, RecommendedStrength = strength[i], WinsReward = reward[i], ChaserSpeed = speed[i]}
	end
	return rows
end
GameData.Stages = {
	World1 = stageRows(
		{"Desert", "Badlands", "Savanna", "Flower Meadow", "Farmland", "Bamboo Forest", "Red Canyon", "Cherry Blossom", "Oasis", "Beach", "Jungle", "Redwood Forest", "Swamp", "Autumn Woods", "Ancient Ruins", "Tundra", "Graveyard", "Mushroom Forest", "Coral Reef", "Candyland", "Crystal Fields", "Volcanic", "Clockwork Works", "Alien Planet", "Cloud Kingdom"},
		{7, 40, 130, 430, 1700, 3000, 21000, 84000, 580000, 2e6, 17e6, 73e6, 360e6, 11e8, 39e8, 32e9, 1e11, 21e10, 34e11, 14e12, 34e12, 2e15, 57e14, 13e15, 3e16},
		{3, 15, 50, 250, 1000, 2500, 6000, 15000, 40000, 1e5, 25e4, 6e5, 15e5, 4e6, 1e7, 25e6, 6e7, 15e7, 4e8, 1e9, 25e8, 6e9, 15e9, 4e10, 1e11},
		{16.5, 20.4, 23.3, 26.3, 29.8, 31.3, 36.2, 39.8, 44.8, 48, 53.5, 57.3, 61.5, 64.5, 67.9, 73.4, 76.5, 78.5, 85.8, 89.7, 92.1, 102.9, 105.8, 108.1, 110.5}),
	World2 = stageRows(
		{"Rocket Factory", "Launchpad Beach", "Earth Orbit", "Space Station Docks", "Moonbase Mine", "Mercury Crater Fields", "Venus Volcanoes", "Mars Rover Rally", "Asteroid Belt", "Jupiter Red Spot", "Europa Ice Rifts", "Saturn's Rings", "Titan Methane Lakes", "Uranus Tilted Rings", "Neptune Stormfront", "Pluto's Heart", "Comet Ice Caves", "UFO Junkyard", "Neon Spaceport", "Solar Forge", "Crystal Moon", "Alien Mushroom Forest", "Star Nursery", "Black Hole Rapids", "End of the Universe"},
		{21e17, 5e18, 13e18, 37e18, 19e19, 39e21, 13e22, 11e23, 15e23, 15e24, 55e24, 11e25, 16e26, 25e26, 11e27, 12e28, 29e28, 14e29, 96e29, 3e31, 14e31, 71e32, 21e33, 45e33, 12e34},
		{25e10, 6e11, 15e11, 4e12, 1e13, 25e12, 6e13, 15e13, 4e14, 1e15, 25e14, 6e15, 15e15, 4e16, 1e17, 25e16, 6e17, 15e17, 4e18, 1e19, 25e18, 6e19, 15e19, 4e20, 1e21},
		{21.7, 23.8, 26.3, 28.9, 33.1, 46.6, 49.7, 55.2, 56.1, 62, 65.4, 67.3, 74.3, 75.6, 79.5, 85.8, 88.2, 92.4, 97.6, 100.7, 104.9, 115.3, 118.3, 120.5, 123.3})
}
GameData.Upgrades = {}
for i, r in ipairs({{"Trainee", 2, 3}, {"Athlete", 5, 15}, {"Brawler", 15, 50}, {"Bodybuilder", 50, 250}, {"Powerlifter", 125, 2500}, {"Gladiator", 300, 15000}, {"Ninja", 750, 1e5}, {"Pharaoh", 1500, 6e5}, {"Samurai", 3200, 15e5}, {"Knight", 6500, 1e7}, {"Cyborg", 12500, 25e6}, {"Storm Titan", 25000, 15e7}, {"Ice King", 75000, 4e8}, {"Inferno", 250000, 25e8}, {"Galaxy Guardian", 500000, 6e9}, {"Colossus", 1e6, 15e9}, {"Demigod", 25e5, 4e10}}) do
	GameData.Upgrades[i] = {Id = (r[1]:gsub("%s", "")), Name = r[1], Order = i, Multiplier = r[2], RequiredWins = r[3]}
end
GameData.WorldUpgradeWins = {World2 = {25e10, 6e11, 15e11, 4e12, 25e12, 15e13, 1e15, 6e15, 15e15, 1e17, 25e16, 15e17, 4e18, 25e18, 6e19, 15e19, 4e20}}
GameData.Treadmills = {}
for i, r in ipairs({{"Normal", 0, 1}, {"Gold", 1, 2, "Treadmill2x", 1e10}, {"Emerald", 8, 3, "Treadmill3x", 8e10}, {"Ocean", 50, 5, "Treadmill5x", 5e11}, {"Candy", 300, 7, "Treadmill7x", 3e12}, {"Frost", 4000, 9, "Treadmill9x", 4e13}, {"Devil", 60000, 15, "Treadmill15x", 6e14}, {"Sunset", 1e6, 50, "Treadmill50x", 1e16}, {"Rainbow", 0, 100, "ExclusiveTreadmill"}}) do
	GameData.Treadmills[i] = {Id = r[1], RequiredRebirths = r[2], Multiplier = r[3], Gamepass = r[4], World2 = r[5], PassOnly = r[1] == "Rainbow"}
end
GameData.Eggs = {egg_1 = {Name = "Egg 1", Price = 20}, egg_2 = {Name = "Egg 2", Price = 250}, egg_3 = {Name = "Egg 3", Price = 5000}, egg_4_w1 = {Name = "Egg 4", Price = 25000}, egg_5 = {Name = "Egg 5", Price = 50000}, egg_8 = {Name = "Black Egg", Price = 500000}}
GameData.EggOrder = {"egg_1", "egg_2", "egg_3", "egg_4_w1", "egg_5", "egg_8"}
GameData.HatchCooldown = 0.25
GameData.RarityOrder = {"Uncommon", "Rare", "Epic", "Legendary", "Rainbow"}
GameData.Items = {stamina_injection = 2, endurance_gel = 6, energy_drink = 15, smoke_bomb = 40, rocket_boots = 120, turbo_soda = 500, feather_charm = 2500, banana_peel = 12000, grappling_hook = 60000, nitro_shoes = 400000, freeze_ray = 4e7, lightning_bolt = 5e8}
GameData.ItemOrder = {"stamina_injection", "endurance_gel", "energy_drink", "smoke_bomb", "rocket_boots", "turbo_soda", "feather_charm", "banana_peel", "grappling_hook", "nitro_shoes", "freeze_ray", "lightning_bolt"}
GameData.StageTeleports = {2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24}
GameData.Tutorial = {"Treadmill", "Run", "Egg", "EarnWins", "Upgrade"}
GameData.PadProgressTolerance = 60
GameData.MaxLateral = 26

local Schema = {}
for _, r in ipairs({
	{"RequestHatch", "RemoteFunction", 1, "eggId:string,count:1"},
	{"RequestPetAction", "RemoteFunction", 5, "action:equip_best"},
	{"ClaimGroupReward", "RemoteFunction", 30, "platform:Desktop|Other"},
	{"RequestRebirth", "RemoteEvent", 3, ""},
	{"RequestBuyItem", "RemoteEvent", 1, "itemId:string,count:1"},
	{"RequestEquipItem", "RemoteEvent", 1, "itemId:string"},
	{"RequestUseItem", "RemoteEvent", 3, ""},
	{"RequestSpin", "RemoteEvent", 6, ""},
	{"RequestTravel", "RemoteEvent", 3, "worldId:string"},
	{"RequestTeleport", "RemoteEvent", 1, "stage:number,useTrip:false"},
	{"TutorialProgress", "RemoteEvent", 3, "action:skip"},
	{"SprintIntent", "RemoteEvent", 0.1, "on:boolean"},
	{"ChangeSetting", "RemoteEvent", 0.25, "key:string,value:boolean"}
}) do
	Schema[r[1]] = {path = "ReplicatedStorage.Remotes." .. r[1], kind = r[2], minInterval = r[3], params = r[4], status = "verified"}
end

local Remotes, lastFire = {}, {}
local function wait_(t, alive)
	local stop = os.clock() + t
	while os.clock() < stop do
		if Handle.Unloaded or (alive and not alive()) then return false end
		task.wait(math.min(0.1, stop - os.clock()))
	end
	return true
end
local function fire(remote, ...)
	if not remote then return false, "missing" end
	if remote:IsA("RemoteFunction") then
		local args, done, ok, result = table.pack(...), false, false, nil
		task.spawn(function()
			ok, result = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
			done = true
		end)
		local stop = os.clock() + K.InvokeTimeout
		while not done and os.clock() < stop and not Handle.Unloaded do task.wait(0.05) end
		return done and ok, result
	end
	local args = table.pack(...)
	return pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
end
local function gate(name, ...)
	if Handle.Unloaded then return false, "unloaded" end
	if not Remotes[name] then
		notifyOnce("missing" .. name, "Remote missing: " .. name, 1e9)
		return false, "missing"
	end
	if os.clock() - (lastFire[name] or 0) < Schema[name].minInterval then return false, "rate" end
	lastFire[name] = os.clock()
	return fire(Remotes[name], ...)
end
local function gateWait(name, alive, ...)
	local left = Schema[name].minInterval - (os.clock() - (lastFire[name] or 0))
	if left > 0 and not wait_(left, alive) then return false, "cancelled" end
	return gate(name, ...)
end

local function setLoop(name, isActive, interval, fn)
	gen[name] = (gen[name] or 0) + 1
	local mine = gen[name]
	task.spawn(function()
		while not Handle.Unloaded and gen[name] == mine do
			if isActive() then
				local ok, err = pcall(fn)
				if not ok then notifyOnce(name, name .. " error: " .. tostring(err), 60) end
			end
			task.wait(interval())
		end
	end)
end
local function every(t) return function() return t end end
local function yes() return true end

local data, Controller = {}, nil
local function get(key)
	if Controller then
		local ok, v = pcall(function() return Controller:Get(key) end)
		if ok and v ~= nil then return v end
	end
	return data[key]
end
local function num(name)
	local v = LP:GetAttribute(name)
	if type(v) == "number" then return v end
	local folder = LP:FindFirstChild("leaderstats")
	local stat = folder and folder:FindFirstChild(name)
	return stat and tonumber(stat.Value) or 0
end
local function world()
	local w = LP:GetAttribute("World")
	return GameData.Worlds[w] and w or "World1"
end
local function racing() return type(LP:GetAttribute("RaceStage")) == "number" end
local function hasPass(pass)
	local s = LP:GetAttribute("ActivePasses")
	return type(s) == "string" and string.find("," .. s .. ",", "," .. pass .. ",", 1, true) ~= nil
end
local function getCharacter()
	local c = LP.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return c, h, r end
	return nil
end
local function tagged(tag, attr, value)
	local _, _, root = getCharacter()
	local best, bestD
	for _, p in ipairs(Tags:GetTagged(tag)) do
		if p:IsA("BasePart") and p:IsDescendantOf(Workspace) and (p:GetAttribute("World") or "World1") == world() and p:GetAttribute(attr) == value and not (tag == "UpgradePad" and p:GetAttribute("UpgradeExclusive")) then
			local d = root and (p.Position - root.Position).Magnitude or 0
			if not bestD or d < bestD then best, bestD = p, d end
		end
	end
	return best
end

local Move = {tween = nil, marker = nil}
function Move.stop()
	if Move.tween then
		pcall(function() Move.tween:Cancel() Move.tween:Destroy() end)
		Move.tween = nil
	end
	local _, hum, root = getCharacter()
	if hum then pcall(function() hum:MoveTo(root.Position) end) end
end
local function speedOf(hum) return math.max(1, hum.WalkSpeed) end
local function reached(root, pos)
	local d = root.Position - pos
	return Vector3.new(d.X, 0, d.Z).Magnitude <= S.num.arrive and math.abs(d.Y) < 10
end
local function tweenTo(pos, alive)
	local _, hum, root = getCharacter()
	if not root then return false end
	Move.stop()
	local t = (pos - root.Position).Magnitude / (speedOf(hum) * S.num.tween)
	local tw = TweenService:Create(root, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = root.CFrame.Rotation + pos})
	Move.tween = tw
	tw:Play()
	local ok = wait_(t, alive)
	if Move.tween == tw then
		tw:Cancel()
		tw:Destroy()
		Move.tween = nil
	end
	return ok and wait_(K.PostMoveDelay, alive)
end
local function walkPoint(pos, alive, limit)
	local _, hum, root = getCharacter()
	if not root then return false end
	local stop, last = os.clock() + limit, 0
	while alive() and os.clock() < stop do
		if reached(root, pos) then return true end
		if os.clock() - last > 1.5 then
			last = os.clock()
			hum:MoveTo(pos)
		end
		task.wait(0.1)
	end
	return false
end
function Move.to(pos, alive)
	local _, _, root = getCharacter()
	if not root then return false end
	if S.sel.method == "Teleport" then
		root.CFrame = root.CFrame.Rotation + pos
		return wait_(K.PostMoveDelay, alive)
	elseif S.sel.method == "Tween" then
		return tweenTo(pos, alive)
	end
	local ok = false
	if S.pathfind then
		pcall(function()
			local path = Paths:CreatePath()
			path:ComputeAsync(root.Position, pos)
			if path.Status == Enum.PathStatus.Success then
				for _, w in ipairs(path:GetWaypoints()) do
					if not alive() then break end
					if w.Action == Enum.PathWaypointAction.Jump then
						local _, hum = getCharacter()
						if hum then hum.Jump = true end
					end
					local _, hum = getCharacter()
					if not hum or not walkPoint(w.Position + Vector3.new(0, 3, 0), alive, 4) then break end
				end
			end
		end)
	end
	ok = walkPoint(pos, alive, S.num.timeout)
	Move.stop()
	if not ok and alive() then return tweenTo(pos, alive) end
	return ok
end

local routes = {}
local function route(w)
	if routes[w] then return routes[w] end
	local folder = RS:FindFirstChild(GameData.Worlds[w].RouteData)
	local n = folder and folder:GetAttribute("NodeCount")
	if type(n) ~= "number" or n < 2 then return nil end
	local r = {nodes = {}, cum = {0}}
	for i = 1, n do
		local v = folder:GetAttribute("Node" .. i)
		if typeof(v) ~= "Vector3" then return nil end
		r.nodes[i] = v
		if i > 1 then r.cum[i] = r.cum[i - 1] + ((v - r.nodes[i - 1]) * Vector3.new(1, 0, 1)).Magnitude end
	end
	routes[w] = r
	return r
end
local flat = Vector3.new(1, 0, 1)
local function project(r, p)
	local best, along, side = math.huge, 0, Vector3.zero
	for i = 1, #r.nodes - 1 do
		local a, b = r.nodes[i] * flat, r.nodes[i + 1] * flat
		local len = (b - a).Magnitude
		if len > 1e-6 then
			local dir = (b - a) / len
			local t = math.clamp((p * flat - a):Dot(dir), i == 1 and -math.huge or 0, i == #r.nodes - 1 and math.huge or len)
			local off = p * flat - (a + dir * t)
			if off.Magnitude < best then best, along, side = off.Magnitude, r.cum[i] + t, off end
		end
	end
	return along, side
end
local function positionAt(r, d)
	local i = #r.nodes - 1
	for n = 1, #r.nodes - 1 do
		if d <= r.cum[n + 1] then i = n break end
	end
	local span = r.cum[i + 1] - r.cum[i]
	local a, b = r.nodes[i], r.nodes[i + 1]
	local dir = (b - a) * flat
	return a:Lerp(b, span > 0 and (d - r.cum[i]) / span or 0), dir.Magnitude > 1e-6 and dir.Unit or Vector3.new(0, 0, -1)
end
local function stageEnd(w, stage)
	local total = 0
	for i = 1, stage do total += GameData.Stages[w][i].Length end
	return total
end
local function avoidPads(r, w, stage, d, target, dir)
	local right = Vector3.new(-dir.Z, 0, dir.X)
	for _, p in ipairs(Tags:GetTagged("WinPad")) do
		local s = p:GetAttribute("Stage")
		if type(s) == "number" and s < stage and p:IsDescendantOf(Workspace) and (p:GetAttribute("World") or "World1") == w then
			local along, side = project(r, p.Position)
			if along > d - 15 and along < d + 70 then
				local lateral = side:Dot(right)
				local half = math.max(p.Size.X, p.Size.Z) / 2 + 5
				if math.abs(lateral) < half then
					local way = lateral >= 0 and -1 or 1
					return target + right * math.clamp(lateral + way * (half + 2), -GameData.MaxLateral, GameData.MaxLateral)
				end
			end
		end
	end
	return target
end
function Move.run(stage, alive)
	local w = world()
	local r = route(w)
	local _, hum, root = getCharacter()
	if not r or not hum then return false, "Route not available" end
	local goal = stageEnd(w, stage)
	local wins, ended = S.wins, S.lastEnd
	local started, bestAlong, moved = false, -math.huge, os.clock()
	while alive() do
		_, hum, root = getCharacter()
		if not hum then return false, "Died" end
		if S.wins ~= wins then return true end
		if S.lastEnd ~= ended then return false, "Run ended" end
		if racing() then started = true elseif started then return false, "Run ended" end
		local d = project(r, root.Position)
		if d > bestAlong + 4 then bestAlong, moved = d, os.clock() end
		if os.clock() - moved > K.StallTimeout then return false, "Stalled" end
		local target, dir = positionAt(r, math.min(math.max(d, -20) + 30, goal))
		local pad = d >= goal - GameData.PadProgressTolerance and tagged("WinPad", "Stage", stage)
		if pad then
			target = pad.Position + dir * 3
		else
			target = avoidPads(r, w, stage, d, target, dir)
		end
		hum:MoveTo(Vector3.new(target.X, root.Position.Y, target.Z))
		task.wait(0.1)
	end
	Move.stop()
	return false, "Cancelled"
end
local function runTime(stage)
	local _, hum = getCharacter()
	return math.max(K.JobTimeout, stageEnd(world(), stage) / (hum and speedOf(hum) or 16) * 2 + 30)
end

local queue, current, readyAt, origin = {}, nil, 0, nil
local function has(owner, target)
	if current and current.owner == owner and current.target == target then return true end
	for _, j in ipairs(queue) do
		if j.owner == owner and j.target == target then return true end
	end
	return false
end
local function submit(job)
	if Handle.Unloaded or has(job.owner, job.target) then return false end
	job.at = os.clock()
	if job.priority >= 4 or (job.target == "move" and current and current.priority == 1) then
		if current then current.cancel, current.requeue = true, not current.requeued end
	end
	table.insert(queue, job)
	return true
end
local function dropJobs(filter)
	for i = #queue, 1, -1 do
		if filter(queue[i]) then table.remove(queue, i) end
	end
	if current and filter(current) then current.cancel, current.requeue = true, false end
end

local Actions, movingEnabled = {}, nil
local function sequence()
	if current or os.clock() < readyAt then return end
	if #queue == 0 then
		if origin and not movingEnabled() then
			local back = origin
			origin = nil
			submit({owner = "Return", target = "origin", priority = 1, run = function(alive) Move.to(back, alive) end})
		end
		return
	end
	local pick, score = 1, -1
	for i, j in ipairs(queue) do
		local p = j.priority
		if p == 1 and os.clock() - j.at > 30 then p = 2 end
		if p > score then pick, score = i, p end
	end
	local job = table.remove(queue, pick)
	local _, _, root = getCharacter()
	if not root then return end
	current = job
	job.cancel = false
	S.action = job.owner
	if job.priority == 1 and job.owner ~= "Return" and job.owner ~= "Run" and not origin then origin = root.Position end
	local char = LP.Character
	local stop = os.clock() + (job.limit or K.JobTimeout)
	local function alive()
		return not job.cancel and not Handle.Unloaded and os.clock() < stop and LP.Character == char and getCharacter() ~= nil
	end
	local ok, err = pcall(job.run, alive)
	if not ok then notifyOnce(job.owner, job.owner .. " failed: " .. tostring(err), 30) end
	if job.owner == "Run" then origin = nil end
	current, S.action = nil, "None"
	readyAt = os.clock() + K.ActionDelay
	if job.cancel and job.requeue and not Handle.Unloaded then
		job.requeued = true
		submit(job)
	end
end

local function affordable(w, i)
	local st = GameData.Stages[w][i]
	return st and num("Strength") / GameData.Worlds[w].RunStrengthScale >= st.RecommendedStrength
end
local function pickStage()
	local w = world()
	if S.sel.stage == "Best Affordable" then
		for i = #GameData.Stages[w], 1, -1 do
			if affordable(w, i) then return i end
		end
		return nil
	end
	local i = S.cursor or tonumber(S.sel.stage) or 1
	return affordable(w, i) and i or nil
end
local function bestTreadmill()
	local best
	for _, t in ipairs(GameData.Treadmills) do
		local need = world() == "World2" and t.World2 or t.RequiredRebirths
		local open = (t.Gamepass and hasPass(t.Gamepass)) or (not t.PassOnly and num("Rebirths") >= need)
		if open and (not best or t.Multiplier > best.Multiplier) and tagged("Treadmill", "TierId", t.Id) then best = t end
	end
	return best
end
local function equippedOrder()
	local id
	if world() == "World1" then
		id = LP:GetAttribute("EquippedEvolution")
	else
		local wd = get("Worlds")
		local up = wd and wd.Upgrades and wd.Upgrades[world()]
		id = up and up.Equipped
	end
	if id == "Exclusive" then return math.huge end
	for _, u in ipairs(GameData.Upgrades) do
		if u.Id == id then return u.Order end
	end
	return 0
end
local function upgradeNeed(i)
	local list = GameData.WorldUpgradeWins[world()]
	return list and list[i] or GameData.Upgrades[i].RequiredWins
end
local function bestUpgrade()
	for i = #GameData.Upgrades, equippedOrder() + 1, -1 do
		if num("Wins") >= upgradeNeed(i) then return i end
	end
	return nil
end
local function onTop(part)
	local _, hum, root = getCharacter()
	local hip = hum and (hum.HipHeight + root.Size.Y / 2) or 3
	return part.Position + Vector3.new(0, part.Size.Y / 2 + hip, 0)
end

local function doTrain(alive, holdFor)
	local t = bestTreadmill()
	local part = t and tagged("Treadmill", "TierId", t.Id)
	if not part then return end
	if LP:GetAttribute("OnTreadmill") ~= t.Id then Move.to(onTop(part), alive) end
	if holdFor then
		local step, count, stop = LP:GetAttribute("TutorialStep"), LP:GetAttribute("TutorialCount"), os.clock() + holdFor
		while alive() and os.clock() < stop and LP:GetAttribute("TutorialStep") == step do task.wait(0.3) end
		return count
	end
end
local function doRun(stage, alive)
	S.status = "Moving"
	local sprinted = false
	if S.flags.sprint then sprinted = gateWait("SprintIntent", alive, true) end
	local ok, why = Move.run(stage, alive)
	if sprinted then gateWait("SprintIntent", nil, false) end
	if ok then
		if S.sel.stage ~= "Best Affordable" and S.flags.advance then
			local count = #GameData.Stages[world()]
			if stage < count and affordable(world(), stage + 1) then
				S.cursor = stage + 1
			elseif stage >= count and not S.flags.loopLast then
				S.stageDone = true
			end
		elseif stage >= #GameData.Stages[world()] and not S.flags.loopLast then
			S.stageDone = true
		end
	elseif why ~= "Cancelled" then
		notifyOnce("run", "Run stopped: " .. tostring(why), 20)
	end
	S.status = "Idle"
	return ok
end
local function doHatch(id, alive, free)
	local egg = GameData.Eggs[id]
	local stand = tagged("EggStand", "EggId", id)
	if not stand then notifyOnce("stand", "Egg stand not found in this world") return end
	if racing() or (not free and num("Wins") < egg.Price) then return end
	local _, _, root = getCharacter()
	if not root then return end
	local off = (root.Position - stand.Position) * flat
	local spot = stand.Position + (off.Magnitude > 1 and off.Unit or Vector3.new(0, 0, 1)) * 7
	Move.to(Vector3.new(spot.X, math.max(root.Position.Y, stand.Position.Y), spot.Z), alive)
	if alive() then gateWait("RequestHatch", alive, id, 1) end
end
local function doUpgrade(i, alive)
	local part = tagged("UpgradePad", "UpgradeTier", i)
	if not part then notifyOnce("pad", "Upgrade pad not loaded") return end
	Move.to(onTop(part), alive)
	local stop = os.clock() + 4
	while alive() and equippedOrder() < i and os.clock() < stop do task.wait(0.2) end
end

local tut = {attempts = 0, paused = false}
local function tutorialStep()
	local s = LP:GetAttribute("TutorialStep")
	if type(s) == "number" and GameData.Tutorial[s] and LP:GetAttribute("IntroPending") ~= true then return s end
	return nil
end
local function tutorialBusy() return (S.flags.tutorial or S.flags.master) and not tut.paused and tutorialStep() ~= nil end

local function add(name, flag, priority, moves, canRun, target, run, limit)
	table.insert(Actions, {name = name, flag = flag, priority = priority, moves = moves, canRun = canRun, target = target, run = run, limit = limit})
end
local function enabled(a) return S.flags[a.flag] or S.flags.master end
movingEnabled = function()
	for _, a in ipairs(Actions) do
		if a.moves and enabled(a) then return true end
	end
	return false
end

add("Tutorial", "tutorial", 2, true, function() return tutorialBusy() and not racing() end, function() return "tutorial" end, function(alive)
	local step, count = tutorialStep(), LP:GetAttribute("TutorialCount")
	if not step then return end
	local kind = GameData.Tutorial[step]
	if kind == "Treadmill" then
		doTrain(alive, 30)
	elseif kind == "Run" or kind == "EarnWins" then
		doRun(1, alive)
	elseif kind == "Egg" then
		doHatch("egg_1", alive, true)
	else
		doUpgrade(1, alive)
	end
	wait_(2, alive)
	if LP:GetAttribute("TutorialStep") == step and LP:GetAttribute("TutorialCount") == count then
		tut.attempts += 1
		if tut.attempts >= K.MaxStepAttempts then
			tut.paused = true
			notify("Auto Tutorial paused at step " .. step)
		end
	else
		tut.attempts = 0
	end
end, function() local s = tutorialStep() return (s == 2 or s == 4) and runTime(1) or K.JobTimeout end)

add("Upgrade", "upgrade", 1, true, function() return not racing() and bestUpgrade() ~= nil end, function() return bestUpgrade() end, function(alive)
	local i = bestUpgrade()
	if i then doUpgrade(i, alive) end
end)
add("Rebirth", "rebirth", 1, false, function()
	return not racing() and num("Wins") >= math.max(GameData.Rebirths.WinsPerPoint, tonumber(S.sel.rebirthAt) or 1000)
end, function() return "rebirth" end, function(alive) gateWait("RequestRebirth", alive) end)
add("Hatch", "hatch", 1, true, function()
	local egg = GameData.Eggs[S.sel.egg]
	local equipped = select(2, tostring(LP:GetAttribute("EquippedPets") or ""):gsub("#", ""))
	if not S.flags.hatch and equipped >= 3 then return false end
	return not racing() and egg and num("Wins") >= egg.Price and tagged("EggStand", "EggId", S.sel.egg) ~= nil
end, function() return S.sel.egg end, function(alive) doHatch(S.sel.egg, alive) end)
add("Run", "stage", 1, true, function() return not S.stageDone and not S.finishPaused and pickStage() ~= nil end, function() return "run" end, function(alive)
	local i = pickStage()
	if i then doRun(i, alive) end
end, function() return runTime(pickStage() or 1) end)
add("Train", "train", 1, true, function()
	if racing() then return false end
	if (S.flags.stage or S.flags.master) and pickStage() and not S.stageDone then return false end
	local t = bestTreadmill()
	return t ~= nil and LP:GetAttribute("OnTreadmill") ~= t.Id
end, function() return "train" end, function(alive) doTrain(alive) end)

local function orchestrate()
	for _, a in ipairs(Actions) do
		if enabled(a) and (a.name == "Tutorial" or not tutorialBusy()) and a.canRun() then
			submit({owner = a.name, target = a.target(), priority = a.priority, run = a.run, limit = a.limit and a.limit()})
		end
	end
end

local Orig = setmetatable({}, {__mode = "k"})
local slots = {}
local function setProp(obj, prop, value)
	Orig[obj] = Orig[obj] or {}
	if Orig[obj][prop] == nil then Orig[obj][prop] = obj[prop] end
	obj[prop] = value
end
local effectClasses = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}
local Power = {applied = {}, todo = {}, head = 1, count = 0}
local function powerOn(name)
	return S.power[name] or (S.power.all and (name == "particles" or name == "post" or name == "quality" or name == "freeze"))
end
local function isEffect(o)
	for _, c in ipairs(effectClasses) do
		if o:IsA(c) then return true end
	end
	return false
end
local function queuePower(item) table.insert(Power.todo, item) end
local function disable(group, o, prop)
	local list = Power.applied[group]
	if list[o] then return end
	pcall(function()
		setProp(o, prop, false)
		list[o] = prop
		Power.count += 1
	end)
end
for _, n in ipairs({"particles", "post", "freeze"}) do Power.applied[n] = setmetatable({}, {__mode = "k"}) end
local function restoreOne(group, o)
	local prop = Power.applied[group][o]
	if prop then
		pcall(function()
			if group == "freeze" then o:AdjustSpeed(Orig[o].Speed) else o[prop] = Orig[o][prop] end
			if Orig[o] then Orig[o][prop] = nil end
		end)
		Power.applied[group][o] = nil
		Power.count -= 1
	end
end
local active = {}
local function restorePower()
	for group, list in pairs(Power.applied) do
		for o in pairs(list) do restoreOne(group, o) end
	end
	if Orig[Lighting] and Orig[Lighting].GlobalShadows ~= nil then
		Lighting.GlobalShadows = Orig[Lighting].GlobalShadows
		Orig[Lighting].GlobalShadows = nil
	end
	if slots.quality ~= nil then pcall(function() settings().Rendering.QualityLevel = slots.quality end) slots.quality = nil end
	if slots.render then pcall(function() RunService:Set3dRenderingEnabled(true) end) slots.render = nil end
	if slots.fps and typeof(setfpscap) == "function" then pcall(function() setfpscap(slots.fps) end) slots.fps = nil end
end
onCleanup(restorePower)
local function fpsSupported()
	local ok, v = pcall(function() return typeof(setfpscap) == "function" and typeof(getfpscap) == "function" end)
	return ok and v
end
local function sweepPower(group)
	if group == "particles" then
		for _, o in ipairs(Workspace:GetDescendants()) do
			if isEffect(o) then queuePower({group, o}) end
		end
	elseif group == "post" then
		for _, root in ipairs({Lighting, Workspace.CurrentCamera}) do
			for _, o in ipairs(root:GetChildren()) do
				if o:IsA("PostEffect") then queuePower({group, o}) end
			end
		end
		pcall(function() setProp(Lighting, "GlobalShadows", false) end)
	end
end
local function powerStep()
	for _, group in ipairs({"particles", "post", "freeze"}) do
		local on = powerOn(group)
		if on and not active[group] then
			active[group] = true
			sweepPower(group)
		elseif not on and active[group] then
			active[group] = false
			for o in pairs(Power.applied[group]) do queuePower({group, o}) end
			if group == "post" and Orig[Lighting] and Orig[Lighting].GlobalShadows ~= nil then
				Lighting.GlobalShadows = Orig[Lighting].GlobalShadows
				Orig[Lighting].GlobalShadows = nil
			end
		end
	end
	if active.freeze then
		for _, p in ipairs(Players:GetPlayers()) do
			local animator = p ~= LP and p.Character and p.Character:FindFirstChildWhichIsA("Animator", true)
			if animator then
				for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
					if t.Speed ~= 0 then queuePower({"freeze", t}) end
				end
			end
		end
	end
	local done = 0
	while done < K.PowerStepCap and Power.head <= #Power.todo do
		local group, o = Power.todo[Power.head][1], Power.todo[Power.head][2]
		Power.head += 1
		done += 1
		if not active[group] then
			restoreOne(group, o)
		elseif group == "freeze" then
			pcall(function()
				if not Power.applied.freeze[o] then
					Orig[o] = {Speed = o.Speed}
					Power.applied.freeze[o] = "Speed"
					Power.count += 1
				end
				o:AdjustSpeed(0)
			end)
		elseif not (LP.Character and o:IsDescendantOf(LP.Character)) and o ~= Move.marker then
			disable(group, o, "Enabled")
		end
	end
	if Power.head > #Power.todo then
		table.clear(Power.todo)
		Power.head = 1
	end
	local q = powerOn("quality")
	if q and slots.quality == nil then
		pcall(function()
			local old = settings().Rendering.QualityLevel
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			slots.quality = old
		end)
	elseif not q and slots.quality ~= nil then
		pcall(function() settings().Rendering.QualityLevel = slots.quality end)
		slots.quality = nil
	end
	if S.power.render and not slots.render then
		slots.render = pcall(function() RunService:Set3dRenderingEnabled(false) end) or nil
	elseif not S.power.render and slots.render then
		pcall(function() RunService:Set3dRenderingEnabled(true) end)
		slots.render = nil
	end
	if fpsSupported() then
		local want = tonumber(S.power.fps)
		if want then
			slots.fps = slots.fps or getfpscap()
			if slots.fpsSet ~= want then setfpscap(want) slots.fpsSet = want end
		elseif slots.fps then
			setfpscap(slots.fps)
			slots.fps, slots.fpsSet = nil, nil
		end
	end
	local names = {}
	for _, n in ipairs({"particles", "post", "quality", "freeze", "render"}) do
		if powerOn(n) then table.insert(names, n) end
	end
	if Power.para then
		Power.para:SetContent("Active: " .. (#names > 0 and table.concat(names, ", ") or "none") .. "\nInstances disabled: " .. Power.count .. "\nFPS cap: " .. S.power.fps)
	end
end

local anim = {orig = {}, count = 0, last = "None"}
local function setting(key, default)
	local s = get("Settings")
	if s and s[key] ~= nil then return s[key] end
	local a = LP:GetAttribute(key)
	if a ~= nil then return a end
	return default
end
local function animSetting(key, want, off, default, label)
	local now = setting(key, default)
	if want then
		if now ~= off then
			if anim.orig[key] == nil then anim.orig[key] = now end
			if gate("ChangeSetting", key, off) then anim.count += 1 anim.last = label end
		end
	elseif anim.orig[key] ~= nil then
		if now == anim.orig[key] or gate("ChangeSetting", key, anim.orig[key]) then anim.orig[key] = nil end
	end
end
local function animStep()
	animSetting("ReducedEffects", S.skip.hatch or S.skip.effects, true, false, "Effects")
	animSetting("StatPopups", S.skip.popups, false, true, "Popups")
	if anim.para then
		local names = {}
		for k, v in pairs(S.skip) do
			if v then table.insert(names, k) end
		end
		anim.para:SetContent("Active: " .. (#names > 0 and table.concat(names, ", ") or "none") .. "\nChanges: " .. anim.count .. "\nLast: " .. anim.last)
	end
end
onCleanup(function()
	for key, v in pairs(anim.orig) do
		fire(Remotes.ChangeSetting, key, v)
	end
end)

local Toggles, Drops, Paras = {}, {}, {}
local function section(tab, name) tab:CreateSection({Name = name, Expanded = false}) end
local function toggle(tab, name, flag, onChange, default, desc, group)
	local t = tab:CreateToggle({Name = name, Flag = "PSR_" .. flag, CurrentValue = default or false, Description = desc, Callback = function(v)
		if not Handle.Unloaded then onChange(v) end
	end})
	table.insert(Toggles, {obj = t, group = group or "auto", flag = flag})
	return t
end
local function farm(tab, name, flag, desc, default, extra)
	return toggle(tab, name, flag, function(v)
		S.flags[flag] = v
		if extra then extra(v) end
		if not v then
			dropJobs(function(j)
				for _, a in ipairs(Actions) do
					if a.name == j.owner then return not enabled(a) end
				end
				return false
			end)
		end
	end, default, desc)
end
local function drop(tab, name, flag, options, default, apply)
	local d = tab:CreateDropdown({Name = name, Flag = "PSR_" .. flag, Options = table.clone(options), CurrentOption = default, Callback = function(v)
		if not Handle.Unloaded then apply(v) end
	end})
	if not table.find(options, d.State()) then d:Set(default) end
	apply(d.State())
	Drops[flag] = d
	return d
end
local function lookupDrop(tab, name, flag, order, label, default, apply)
	local names, map, def = {}, {}, nil
	for _, id in ipairs(order) do
		local n = label(id)
		table.insert(names, n)
		map[n] = id
		if id == default then def = n end
	end
	return drop(tab, name, flag, names, def, function(v) if map[v] ~= nil then apply(map[v]) end end)
end
local function button(tab, name, interact, fn, desc)
	local busy = false
	tab:CreateButton({Name = name, Interact = interact, Description = desc, Callback = function()
		if busy or Handle.Unloaded then return end
		busy = true
		task.spawn(function()
			pcall(fn)
			task.wait(0.5)
			busy = false
		end)
	end})
end
local function paragraph(tab, title, content)
	local _, _, _, c = tab:CreateParagraph({Title = title, Content = content})
	return c
end
local function manual(target, fn, limit)
	submit({owner = "Manual", target = target, priority = 3, run = fn, limit = limit})
end
local function commas(v)
	if type(v) ~= "number" then return tostring(v) end
	if math.abs(v) >= 1e15 then return string.format("%.2e", v) end
	local s = tostring(math.floor(v * 100 + 0.5) / 100)
	local int, rest = s:match("^(%-?%d+)(.*)$")
	if not int then return s end
	return (int:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(%-?),", "%1")) .. rest
end
local function newTab(name)
	local t = Window:CreateTab({Name = name})
	table.insert(Handle.Tabs, t)
	Handle.Tab = Handle.Tab or t
	return t
end

local stats = {dirty = true}
local function buildStats()
	local tab = newTab("Statistics")
	local a = paragraph(tab, "Leaderstats", "No data")
	local b = paragraph(tab, "Player Attributes", "No data")
	local listeners, folder = {}, nil
	local function dirty() stats.dirty = true end
	local function hook(f)
		if f == folder then return end
		for _, c in ipairs(listeners) do c:Disconnect() end
		listeners, folder = {}, f
		local function watch(v)
			if v:IsA("ValueBase") then table.insert(listeners, track(v.Changed:Connect(dirty))) end
		end
		for _, v in ipairs(f:GetChildren()) do watch(v) end
		table.insert(listeners, track(f.ChildAdded:Connect(function(v) watch(v) dirty() end)))
		table.insert(listeners, track(f.ChildRemoved:Connect(dirty)))
		dirty()
	end
	task.spawn(function()
		local f = LP:WaitForChild("leaderstats", 10)
		if f and not Handle.Unloaded then hook(f) end
	end)
	track(LP.ChildAdded:Connect(function(c) if c.Name == "leaderstats" then hook(c) end end))
	track(LP.AttributeChanged:Connect(dirty))
	local function render(list)
		table.sort(list)
		return #list > 0 and table.concat(list, "\n") or "No data"
	end
	setLoop("StatisticsRefresh", function() return stats.dirty end, every(0.7), function()
		stats.dirty = false
		local l, at = {}, {}
		if folder then
			for _, v in ipairs(folder:GetChildren()) do
				table.insert(l, v.Name .. ": " .. (v:IsA("ValueBase") and commas(v.Value) or v.ClassName))
			end
		end
		for k, v in pairs(LP:GetAttributes()) do
			local s = k == "AvailableProducts" and "list" or commas(v)
			table.insert(at, k .. ": " .. s)
		end
		a:SetContent(render(l))
		b:SetContent(render(at))
	end)
end

local function stageNames()
	local t = {"Best Affordable"}
	for i = 1, 25 do table.insert(t, tostring(i)) end
	return t
end

local function buildFarm()
	local tab = newTab("Auto Farm")
	section(tab, "Automation")
	farm(tab, "Auto Progress", "master", "Train, run, spend, rebirth")
	farm(tab, "Auto Sprint In Runs", "sprint")
	toggle(tab, "Auto Use Item", "useItem", function(v) S.flags.useItem = v end, false, "Consumes equipped item")
	section(tab, "Pets And Wheel")
	toggle(tab, "Auto Equip Best Pets", "equipBest", function(v) S.flags.equipBest = v end)
	local training = newTab("Training")
	section(training, "Treadmill And Upgrades")
	farm(training, "Auto Train", "train")
	farm(training, "Auto Upgrade Pad", "upgrade")
end

local function buildRebirth()
	local tab = newTab("Rebirth and Progress")
	section(tab, "Rebirth")
	farm(tab, "Auto Rebirth", "rebirth", "Spends your Wins")
	drop(tab, "Rebirth At Wins", "rebirthAt", {"1000", "10000", "100000", "1000000", "10000000", "100000000"}, "1000", function(v) S.sel.rebirthAt = v end)
	button(tab, "Rebirth Now", "Rebirth", function()
		Gui:ConfirmationAction({Title = "Rebirth", Message = "Spend Wins to rebirth now?", ConfirmText = "Rebirth", CancelText = "Cancel", OnConfirm = function()
			if num("Wins") >= GameData.Rebirths.WinsPerPoint then
				manual("rebirth", function(alive) gateWait("RequestRebirth", alive) end)
			else
				notify("Need " .. GameData.Rebirths.WinsPerPoint .. " Wins")
			end
		end})
	end)
	Paras.goal = paragraph(tab, "Next Goal", "Loading")
	section(tab, "Worlds")
	lookupDrop(tab, "World", "world", GameData.WorldOrder, function(id) return GameData.Worlds[id].Name end, "World1", function(v) S.sel.world = v end)
	button(tab, "Travel To World", "Travel", function()
		local wd, w = get("Worlds"), S.sel.world
		if racing() then
			notify("Finish your run first")
		elseif w == "World1" or (wd and wd.Unlocked and wd.Unlocked[w]) then
			manual("travel", function(alive)
				gateWait("RequestTravel", alive, w)
				origin, S.cursor = nil, nil
			end)
		else
			notify("World is locked: clear stage 25 of World 1")
		end
	end)
end

local function buildShop()
	local tab = newTab("Shop and Eggs")
	section(tab, "Eggs")
	lookupDrop(tab, "Egg", "egg", GameData.EggOrder, function(id) return GameData.Eggs[id].Name .. " (" .. commas(GameData.Eggs[id].Price) .. ")" end, "egg_1", function(v) S.sel.egg = v end)
	farm(tab, "Auto Hatch", "hatch", "Spends your Wins")
	button(tab, "Hatch Once", "Hatch", function()
		local id = S.sel.egg
		manual("hatch", function(alive) doHatch(id, alive) end)
	end)
	drop(tab, "Minimum Rarity", "rarity", GameData.RarityOrder, "Uncommon", function(v)
		if S.ready and v ~= S.sel.rarity then notify("Unverified: needs more data") end
		S.sel.rarity = v
	end)
	button(tab, "Equip Best Pets", "Equip", function()
		manual("equip", function(alive) gateWait("RequestPetAction", alive, "equip_best") end)
	end)
	section(tab, "Items")
	lookupDrop(tab, "Item", "item", GameData.ItemOrder, function(id) return id:gsub("_", " ") .. " (" .. commas(GameData.Items[id]) .. ")" end, "stamina_injection", function(v) S.sel.item = v end)
	toggle(tab, "Auto Restock Item", "restock", function(v) S.flags.restock = v end, false, "Spends your Wins")
	button(tab, "Buy One", "Buy", function()
		local id = S.sel.item
		if num("Wins") >= GameData.Items[id] then
			manual("buy", function(alive) gateWait("RequestBuyItem", alive, id, 1) end)
		else
			notify("Not enough Wins")
		end
	end, "Spends your Wins")
	button(tab, "Equip Item", "Equip", function()
		local id = S.sel.item
		local items = get("Items")
		if items and items.Inventory and (items.Inventory[id] or 0) > 0 then
			manual("equipItem", function(alive) gateWait("RequestEquipItem", alive, id) end)
		else
			notify("Item not owned")
		end
	end)
	section(tab, "Spin Wheel")
	toggle(tab, "Auto Spin Wheel", "spin", function(v) S.flags.spin = v end, false, "Consumes spins")
end

local healthFlag, healthArmed = false, true
local function pct(s) return (tonumber((s:gsub("%%", ""))) or 0) / 100 end
local function finishJob(priority)
	if not racing() then notify("Not in a run") return end
	local stage = LP:GetAttribute("RaceStage")
	submit({owner = priority >= 4 and "Finish" or "Manual", target = "finish", priority = priority, limit = runTime(stage), run = function(alive)
		S.finishing = true
		pcall(doRun, stage, alive)
		S.finishing = false
		if priority >= 4 and not S.resumeAfter then S.finishPaused = true end
	end})
end

local function buildStages()
	local tab = newTab("Stages")
	section(tab, "Runs")
	farm(tab, "Auto Stage", "stage", "Walks to win pads", false, function(v) if v then S.stageDone, S.cursor, S.finishPaused = false, nil, false end end)
	farm(tab, "Auto Advance", "advance")
	farm(tab, "Loop Last Stage", "loopLast")
	drop(tab, "Starting Stage", "start", stageNames(), "Best Affordable", function(v) S.sel.stage, S.cursor, S.stageDone = v, nil, false end)
	Paras.stage = paragraph(tab, "Stage Status", "Idle")
	lookupDrop(tab, "Stage Teleport", "tp", GameData.StageTeleports, function(i) return "Stage " .. i end, 2, function(v) S.sel.tp = v end)
	button(tab, "Teleport To Stage", "Go", function()
		local i = S.sel.tp
		local price = GameData.Stages[world()][i].WinsReward
		Gui:ConfirmationAction({Title = "Stage Teleport", Message = "Spend " .. commas(price) .. " Wins to teleport to stage " .. i .. "?", ConfirmText = "Teleport", CancelText = "Cancel", OnConfirm = function()
			if not racing() and num("Wins") >= price then
				manual("stageTp", function(alive) gateWait("RequestTeleport", alive, i, false) origin = nil end)
			else
				notify("Not enough Wins or already running")
			end
		end})
	end, "Spends your Wins")
	section(tab, "Auto Finish")
	toggle(tab, "Auto Finish", "finishAuto", function(v) S.flags.finishAuto = v end)
	drop(tab, "Health Loss Trigger", "trigger", {"5%", "10%", "20%", "30%", "50%", "70%", "90%"}, "20%", function(v) S.sel.trigger = v end)
	drop(tab, "Finish Action", "finish", {"Walk To Win Pad"}, "Walk To Win Pad", function(v) S.sel.finish = v end)
	tab:CreateToggle({Name = "Resume After Finish", Flag = "PSR_resumeAfter", CurrentValue = true, Callback = function(v)
		S.resumeAfter = v
		if v then S.finishPaused = false end
	end})
	drop(tab, "Resume Health", "resume", {"50%", "75%", "90%", "100%"}, "100%", function(v) S.sel.resume = v end)
	button(tab, "Finish Now", "Finish", function() finishJob(3) end)
end

local claim = {attempts = 0}
local function buildSkip()
	local tab = newTab("Progress Skip")
	section(tab, "Tutorial")
	local a = farm(tab, "Auto Tutorial", "tutorial", nil, true, function() tut.paused, tut.attempts = false, 0 end)
	button(tab, "Skip Tutorial", "Skip", function()
		if not tutorialStep() then notify("No active tutorial") return end
		Gui:ConfirmationAction({Title = "Skip Tutorial", Message = "Skip the tutorial? The free tutorial egg may be lost.", ConfirmText = "Skip", CancelText = "Cancel", OnConfirm = function()
			if tutorialStep() then manual("skipTutorial", function(alive) gateWait("TutorialProgress", alive, "skip") end) end
		end})
	end)
	section(tab, "Rewards")
	local b = toggle(tab, "Auto Claim Free Rewards", "claim", function(v) S.flags.claim = v claim.attempts = 0 end, true)
	Paras.progress = paragraph(tab, "Progress Status", "Loading")
	return {a, b}
end

local function buildAnim()
	local tab = newTab("Animations")
	section(tab, "Game Animations")
	for _, r in ipairs({{"Skip Hatch Animation", "hatch"}, {"Skip Reward Popups", "popups"}, {"Skip Effects", "effects"}}) do
		toggle(tab, r[1], "skip_" .. r[2], function(v) S.skip[r[2]] = v end, false, nil, "visual")
	end
	toggle(tab, "Skip Cutscenes", "skip_cut", function(v) if v then notify("Unverified: needs more data") end end, false, "Notify only", "visual")
	anim.para = paragraph(tab, "Animation Status", "Active: none")
	section(tab, "Power Saver")
	for _, r in ipairs({{"Battery Saver (All)", "all"}, {"Disable Particles And Trails", "particles"}, {"Disable Post Effects And Shadows", "post"}, {"Lowest Graphics Quality", "quality"}, {"Freeze Other Players Animations", "freeze"}, {"Pause 3D Rendering", "render", "Blank screen, saves most power"}}) do
		toggle(tab, r[1], "power_" .. r[2], function(v) S.power[r[2]] = v end, false, r[3], "visual")
	end
	drop(tab, "FPS Cap", "fps", {"Default", "60", "30", "20", "15"}, "Default", function(v)
		S.power.fps = v
		if v ~= "Default" and not fpsSupported() then notify("Executor lacks FPS cap") end
	end)
	Power.para = paragraph(tab, "Power Saver Status", "Active: none")
	button(tab, "Restore Animations", "Restore", function()
		for _, t in ipairs(Toggles) do
			if t.group == "visual" then t.obj.Set(false) end
		end
		Drops.fps:Set("Default")
		restorePower()
		table.clear(active)
		table.clear(Power.todo)
		Power.head = 1
	end)
end

local hideMarker
local function places()
	local list, map = {}, {}
	local function put(n, p) if p then table.insert(list, n) map[n] = p end end
	for _, t in ipairs(GameData.Treadmills) do put("Treadmill " .. t.Id, tagged("Treadmill", "TierId", t.Id)) end
	for _, id in ipairs(GameData.EggOrder) do put(GameData.Eggs[id].Name, tagged("EggStand", "EggId", id)) end
	for i, u in ipairs(GameData.Upgrades) do put("Upgrade " .. u.Name, tagged("UpgradePad", "UpgradeTier", i)) end
	if #list == 0 then list = {"None"} end
	return list, map
end
function hideMarker()
	if Move.marker then Move.marker.Parent = nil end
end
local function goTo(pos)
	dropJobs(function(j) return j.target == "move" end)
	if current and current.owner == "Manual" then current.target = "old" end
	submit({owner = "Manual", target = "move", priority = 3, run = function(alive)
		Move.to(pos, alive)
		hideMarker()
	end})
end
local function clickAt(ray)
	local char, hum, root = getCharacter()
	if not root then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {char, Move.marker}
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if not hit or hit.Position.Y < -50 then
		notifyOnce("nodest", "No valid destination", 4)
		return
	end
	local hip = hum.HipHeight
	if hum.RigType == Enum.HumanoidRigType.R6 then
		local leg = char:FindFirstChild("Left Leg")
		hip = leg and leg.Size.Y or 2
	end
	if S.marker then
		local m = Move.marker
		if not m then
			m = Instance.new("Part")
			m.Name = "FrameworkDestination"
			m.Anchored, m.CanCollide, m.CanQuery, m.CanTouch = true, false, false, false
			m.Material = Enum.Material.Neon
			m.Color = Color3.fromRGB(0, 150, 170)
			m.Size = Vector3.new(2, 0.3, 2)
			Move.marker = m
		end
		m.Position = hit.Position
		m.Parent = Workspace
	end
	goTo(hit.Position + Vector3.new(0, hip + root.Size.Y / 2, 0))
end

local function buildTeleport()
	local tab = newTab("Teleport")
	section(tab, "Movement")
	drop(tab, "Movement Method", "method", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(v) S.sel.method = v end)
	tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(v)
		S.click = v
		if not v then dropJobs(function(j) return j.target == "move" end) hideMarker() end
	end})
	tab:CreateToggle({Name = "Show Destination Marker", Flag = "PSR_marker", CurrentValue = true, Callback = function(v) S.marker = v if not v then hideMarker() end end})
	tab:CreateToggle({Name = "Use Pathfinding", Flag = "PSR_pathfind", CurrentValue = false, Callback = function(v) S.pathfind = v end})
	tab:CreateSlider({Name = "Tween Speed Multiplier", Flag = "PSR_tween", Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Callback = function(v) S.num.tween = v end})
	tab:CreateSlider({Name = "Arrival Distance", Flag = "PSR_arrive", Range = {2, 12}, Increment = 1, CurrentValue = 4, Suffix = " studs", Callback = function(v) S.num.arrive = v end})
	tab:CreateSlider({Name = "Move Timeout", Flag = "PSR_timeout", Range = {5, 55}, Increment = 1, CurrentValue = 20, Suffix = " s", Callback = function(v) S.num.timeout = v end})
	section(tab, "Destinations")
	local list, map = places()
	local d = tab:CreateDropdown({Name = "Destination", Options = list, CurrentOption = list[1], Callback = function(v) S.sel.dest = v end})
	S.sel.dest = list[1]
	button(tab, "Refresh Destinations", "Refresh", function()
		list, map = places()
		d:Refresh(table.clone(list), true)
		S.sel.dest = d.State()
	end)
	button(tab, "Move To Selected", "Move", function()
		local part = map[S.sel.dest]
		if part and part.Parent then goTo(onTop(part)) else notify("Destination not available") end
	end)
	button(tab, "Cancel Movement", "Cancel", function()
		dropJobs(function(j) return j.owner == "Manual" end)
		Move.stop()
		hideMarker()
	end)
	track(UIS.InputBegan:Connect(function(input, processed)
		if S.click and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
			local m = UIS:GetMouseLocation()
			clickAt(Workspace.CurrentCamera:ViewportPointToRay(m.X, m.Y))
		end
	end))
	track(UIS.TouchTapInWorld:Connect(function(pos, processed)
		if S.click and not processed then clickAt(Workspace.CurrentCamera:ScreenPointToRay(pos.X, pos.Y)) end
	end))
	onCleanup(function() if Move.marker then Move.marker:Destroy() end end)
end

local function stopAll()
	for _, t in ipairs(Toggles) do
		if t.group == "auto" then t.obj.Set(false) end
	end
	for k in pairs(S.flags) do S.flags[k] = false end
	table.clear(queue)
	if current then current.cancel, current.requeue = true, false end
	origin = nil
	Move.stop()
	hideMarker()
end

local function buildUtils()
	local tab = newTab("Utils")
	section(tab, "Control")
	button(tab, "Stop All Automation", "Stop", stopAll)
end

local function status()
	local w, step = world(), tutorialStep()
	if Paras.goal then
		local lines = {"Rebirth: " .. commas(num("Wins")) .. " / 1,000 Wins, remaining " .. commas(math.max(0, 1000 - num("Wins")))}
		local u = equippedOrder()
		if u < #GameData.Upgrades then
			local need = upgradeNeed(u + 1)
			table.insert(lines, "Upgrade " .. GameData.Upgrades[u + 1].Name .. ": " .. commas(need) .. " Wins, remaining " .. commas(math.max(0, need - num("Wins"))))
		end
		for _, t in ipairs(GameData.Treadmills) do
			local need = w == "World2" and t.World2 or t.RequiredRebirths
			if not t.PassOnly and need > num("Rebirths") then
				table.insert(lines, t.Id .. " treadmill: " .. commas(need) .. " Rebirths, remaining " .. commas(need - num("Rebirths")))
				break
			end
		end
		Paras.goal:SetContent(table.concat(lines, "\n"))
	end
	if Paras.stage then
		local i = LP:GetAttribute("RaceStage") or pickStage() or tonumber(S.sel.stage) or 1
		local st = GameData.Stages[w][math.clamp(i, 1, #GameData.Stages[w])]
		local state = S.finishing and "Finishing" or (racing() and "Moving" or S.status)
		Paras.stage:SetContent("Stage " .. st.Index .. ": " .. st.Name .. "\nState: " .. state .. "\nRecommended Strength: " .. commas(st.RecommendedStrength * GameData.Worlds[w].RunStrengthScale) .. "\nReward: " .. commas(st.WinsReward) .. " Wins\nWins this session: " .. S.wins)
	end
	if Paras.progress then
		Paras.progress:SetContent("Tutorial: " .. (step and (step .. "/5 " .. GameData.Tutorial[step]) or "inactive") .. "\nSkip: game Skip button (rule a)\nBlocked: " .. (tut.paused and "tutorial paused" or "none") .. "\nGroup reward: " .. (LP:GetAttribute("GroupRewardClaimed") and "claimed" or "unclaimed") .. "\nAction: " .. S.action)
	end
end

local function sideLoops()
	local function side(name, flag, interval, fn)
		setLoop(name, function() return S.flags[flag] == true end, every(interval), fn)
	end
	side("UseItem", "useItem", 1, function()
		local e = LP:GetAttribute("EquippedItem")
		if racing() and type(e) == "string" and e ~= "" and LP:GetAttribute("ItemUsedThisRun") ~= true then gate("RequestUseItem") end
	end)
	side("Restock", "restock", 3, function()
		local id, items = S.sel.item, get("Items")
		if not racing() and items and items.Inventory and (items.Inventory[id] or 0) < 1 and num("Wins") >= GameData.Items[id] then gate("RequestBuyItem", id, 1) end
	end)
	side("Spin", "spin", 2, function()
		if not racing() and num("Spins") > 0 then gate("RequestSpin") end
	end)
	local petCount
	side("EquipBest", "equipBest", 5, function()
		local pets = get("Pets")
		local n = 0
		local function count(t)
			for _, v in pairs(t) do
				if type(v) == "table" then count(v) elseif type(v) == "number" then n += v end
			end
		end
		if type(pets) == "table" then count(pets) end
		if not racing() and n ~= petCount and gate("RequestPetAction", "equip_best") then petCount = n end
	end)
	side("Claim", "claim", 5, function()
		if LP:GetAttribute("GroupRewardClaimed") ~= false or racing() or tutorialStep() or claim.attempts > K.MaxStepAttempts then return end
		if claim.attempts == K.MaxStepAttempts then
			claim.attempts += 1
			notify("Group reward not granted: like the game and join the group")
			return
		end
		local pc = UIS.KeyboardEnabled and UIS.MouseEnabled and not UIS.TouchEnabled
		local _, why = gate("ClaimGroupReward", pc and "Desktop" or "Other")
		if why ~= "rate" and why ~= "missing" then claim.attempts += 1 end
	end)
	setLoop("FarmOrchestrator", yes, every(0.3), orchestrate)
	setLoop("ActionSequencer", yes, every(0.1), sequence)
	setLoop("StatusRefresh", yes, every(0.7), status)
	setLoop("AnimationSkip", yes, every(0.3), animStep)
	setLoop("PowerSaver", yes, every(0.6), powerStep)
	setLoop("HealthWatch", yes, every(0.3), function()
		local _, hum = getCharacter()
		if not hum then return end
		local ratio = hum.Health / math.max(1, hum.MaxHealth)
		if not healthArmed and ratio > 1 - pct(S.sel.trigger) and (not S.resumeAfter or ratio >= pct(S.sel.resume)) then healthArmed = true end
		if healthFlag then
			healthFlag = false
			if S.flags.finishAuto and healthArmed and racing() then
				healthArmed = false
				finishJob(4)
			end
		end
	end)
end

local function setup()
	local folder = RS:WaitForChild("Remotes", 10)
	local found, missing = 0, {}
	for name in pairs(Schema) do
		local r = folder and folder:WaitForChild(name, 2)
		if r then
			Remotes[name] = r
			found += 1
		else
			table.insert(missing, name)
		end
	end
	notify("Remotes found: " .. found .. ", missing: " .. #missing .. (#missing > 0 and " (" .. table.concat(missing, ", ", 1, math.min(3, #missing)) .. ")" or ""))
	task.spawn(function()
		pcall(function()
			local scripts = LP:WaitForChild("PlayerScripts", 5)
			local module = scripts:WaitForChild("Client", 5):WaitForChild("Controllers", 5):WaitForChild("DataController", 5)
			Controller = require(module)
		end)
	end)
	local sync = folder and folder:FindFirstChild("DataSync")
	if sync then
		track(sync.OnClientEvent:Connect(function(key, value)
			if type(key) == "table" then
				for k, v in pairs(key) do data[k] = v end
			elseif type(key) == "string" then
				data[key] = value
			end
		end))
	end
	local race = folder and folder:FindFirstChild("RaceEvent")
	if race then
		track(race.OnClientEvent:Connect(function(kind, info)
			if kind == "Ended" then
				if type(info) == "table" and info.Reason == "Won" then S.wins += 1 end
				S.lastEnd = os.clock()
			end
		end))
	end
	local healthConn
	local function attach(char)
		if healthConn then healthConn:Disconnect() end
		healthArmed, healthFlag, origin = true, false, nil
		task.spawn(function()
			local hum = char:WaitForChild("Humanoid", 10)
			if hum and not Handle.Unloaded then
				healthConn = track(hum.HealthChanged:Connect(function(h)
					if h <= hum.MaxHealth * (1 - pct(S.sel.trigger)) then healthFlag = true end
				end))
			end
		end)
	end
	track(LP.CharacterAdded:Connect(attach))
	if LP.Character then attach(LP.Character) end
	track(Workspace.DescendantAdded:Connect(function(o)
		if active.particles and isEffect(o) then queuePower({"particles", o}) end
	end))
	local function postAdded(o)
		if active.post and o:IsA("PostEffect") then queuePower({"post", o}) end
	end
	track(Lighting.ChildAdded:Connect(postAdded))
	if Workspace.CurrentCamera then track(Workspace.CurrentCamera.ChildAdded:Connect(postAdded)) end
	onCleanup(function()
		table.clear(queue)
		if current then current.cancel, current.requeue = true, false end
		Move.stop()
	end)

	buildStats()
	buildFarm()
	buildRebirth()
	buildShop()
	buildStages()
	buildAnim()
	local defaults = buildSkip()
	buildTeleport()
	buildUtils()
	S.ready = true
	sideLoops()
	for _, t in ipairs(defaults) do pcall(function() t.Set(true) end) end
end

local ok, err = pcall(setup)
if not ok then notify("Setup failed: " .. tostring(err)) end
return Handle
end

return Framework