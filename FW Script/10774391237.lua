local Framework = {}
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CS = game:GetService("CollectionService")
local H = {dead = false, conns = {}}
local Orig = setmetatable({}, {__mode = "k"})
local Told = {}
local Last = {}
local Bubbles = {}
local Rem = {}
local Live = {}
local Cache = {pools = {}, gear = {}, eggs = {}}
local State = {
	master = false, stopped = false, method = "Teleport", speed = 120, interval = 0.35,
	pool = "Auto", clickDest = false, clickPos = nil, origin = nil, moving = false,
	train = false, dive = false, bubbles = false, hatch = false, equip = false,
	gear = false, upgrades = false, evolve = false, rebirth = false, titles = false,
	free = false, potions = false, skipEggs = true, skipChest = true, skipDive = true,
	lowGfx = false, fps = 60, ready = false, groupNo = false
}
local GD = {
	reb = {first = 20, per = 10},
	titleCost = 10,
	hold = 2,
	tut = {train = 5, final = 20, go = 101, up = 102, dive = 103, wins = 104, gear = 105, max = 106, reb = 107, done = 108, snorkel = "scuba_01", pool = "Shallows"},
	hide = {Eggs = "skipEggs", ChestCineUI = "skipChest", DiveRevealUI = "skipDive"},
	forward = Vector3.new(0, 0, 1),
	stepCap = 24,
	potionOrder = {"FIRE", "WINS", "LUCK"},
	potions = {
		FIRE = {inv = "PotionFireCount", untilA = "PotionFireUntil"},
		WINS = {inv = "PotionWinsCount", untilA = "PotionWinsUntil"},
		LUCK = {inv = "PotionLuckCount", untilA = "PotionLuckUntil"}
	},
	freeAttr = "PotionFreeNextAt",
	groupAttr = "GroupRewardClaimed",
	worldAttr = "WorldsCompleted",
	worlds = {
		{n = 1, name = "World 1", place = 87989016212039},
		{n = 2, name = "World 2", place = 117749118755705, req = 1},
		{n = 3, name = "World 3", soon = true, req = 2}
	},
	pools = {
		{id = "Shallows", name = "SHALLOWS", mult = 1, reb = 0, robux = false},
		{id = "Reef", name = "CORAL REEF", mult = 4, reb = 2, robux = false},
		{id = "Kelp", name = "KELP FOREST", mult = 10, reb = 4, robux = false},
		{id = "Wreck", name = "SHIPWRECK", mult = 20, reb = 8, robux = false},
		{id = "Lagoon", name = "GOLDEN LAGOON", mult = 30, reb = 12, robux = false},
		{id = "Frozen", name = "FROZEN SEA", mult = 35, reb = 0, robux = true},
		{id = "Hacker", name = "MAINFRAME", mult = 50, reb = 0, robux = true}
	},
	gear = {
		{key = "scuba_01", name = "Swim Goggles", wins = 3},
		{key = "scuba_02", name = "Splash Goggles", wins = 15},
		{key = "scuba_03", name = "Coral Goggles", wins = 40},
		{key = "scuba_04", name = "Shark Snorkel", wins = 145},
		{key = "scuba_05", name = "Bronze Snorkel", wins = 500},
		{key = "scuba_06", name = "Silver Snorkel", wins = 1500},
		{key = "scuba_13", name = "Platinum Snorkel", wins = 2000},
		{key = "scuba_07", name = "Golden Tank", wins = 4500},
		{key = "scuba_14", name = "Ruby Tank", wins = 9000},
		{key = "scuba_08", name = "Emerald Tank", wins = 14000},
		{key = "scuba_09", name = "Diamond Tanks", wins = 40000},
		{key = "scuba_10", name = "Lava Tanks", wins = 120000},
		{key = "scuba_11", name = "Galaxy Tanks", wins = 400000},
		{key = "scuba_12", name = "Atlantis Tanks", wins = 1500000}
	},
	evolve = {
		{name = "Chubby", lv = 0, wins = 0},
		{name = "Heavy", lv = 10, wins = 0},
		{name = "Slim", lv = 32, wins = 0},
		{name = "Lean", lv = 50, wins = 0},
		{name = "Toned", lv = 68, wins = 0},
		{name = "Muscle Man", lv = 87, wins = 0},
		{name = "Tall Chad", lv = 100, wins = 0},
		{name = "Buff", lv = 128, wins = 0},
		{name = "Shredded", lv = 150, wins = 0},
		{name = "Titan", lv = 170, wins = 0}
	},
	ups = {
		{key = "SpeedUpgrade", attr = "SpeedUpgradeLevel", max = 18, costs = {5, 15, 30, 55, 100, 500, 1000, 1250, 1500, 10000, 20000, 50000, 100000, 1000000, 100000000, 500000000, 1000000000, 2000000000}},
		{key = "PetLuck", attr = "PetLuckLevel", max = 10, base = 500},
		{key = "TitleLuck", attr = "TitleLuckLevel", max = 10, base = 300},
		{key = "PetSlot", attr = "PetSlotUpgrade", max = 1, wins = 1000000},
		{key = "DivingBoard", attr = "DivingBoardLevel", max = 7, costs = {25, 250, 2500, 25000, 250000, 2500000, 25000000}}
	}
}
local Schema = {
	{id = "Swim", path = {"SwimRemote"}, kind = "RemoteEvent"},
	{id = "Pop", path = {"BubbleEvents", "Pop"}, kind = "RemoteEvent"},
	{id = "Spawned", path = {"BubbleEvents", "Spawned"}, kind = "RemoteEvent"},
	{id = "Popped", path = {"BubbleEvents", "Popped"}, kind = "RemoteEvent"},
	{id = "Rebirth", path = {"PowerEvents", "DoRebirth"}, kind = "RemoteEvent"},
	{id = "Roll", path = {"TitleRemotes", "RollTitle"}, kind = "RemoteFunction"},
	{id = "EquipTitle", path = {"TitleRemotes", "EquipTitle"}, kind = "RemoteFunction"},
	{id = "TitleData", path = {"TitleRemotes", "GetTitleData"}, kind = "RemoteFunction"},
	{id = "Evolve", path = {"EvolveRemote"}, kind = "RemoteFunction"},
	{id = "BuyEgg", path = {"Remotes", "Eggs", "BuyEgg"}, kind = "RemoteFunction"},
	{id = "EquipBest", path = {"Remotes", "Pets", "EquipBest"}, kind = "RemoteFunction"},
	{id = "Upgrade", path = {"ShopEvents", "BuyUpgrade"}, kind = "RemoteEvent"},
	{id = "Potion", path = {"PotionRemote"}, kind = "RemoteFunction"},
	{id = "Group", path = {"GroupRewardRemote"}, kind = "RemoteFunction"},
	{id = "World", path = {"WorldsRemotes", "RequestWorldTeleport"}, kind = "RemoteEvent"}
}
local MovementEngine = {}
local function conn(sig, fn)
	local c = sig:Connect(fn)
	H.conns[#H.conns + 1] = c
	return c
end
local function num(v)
	return tonumber(v) or 0
end
local function fmt(n)
	n = num(n)
	local a = math.abs(n)
	if a >= 1e12 then
		return string.format("%.2fT", n / 1e12)
	elseif a >= 1e9 then
		return string.format("%.2fB", n / 1e9)
	elseif a >= 1e6 then
		return string.format("%.2fM", n / 1e6)
	elseif a >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(math.floor(n))
end
local function notify(title, content)
	pcall(function()
		if H.gui then
			H.gui:Notify({Title = tostring(title), Content = tostring(content)})
		end
	end)
end
local function once(key, title, content)
	if Told[key] then
		return
	end
	Told[key] = true
	notify(title, content)
end
local function gated(key, gap)
	local now = os.clock()
	if Last[key] and now - Last[key] < gap then
		return false
	end
	Last[key] = now
	return true
end
local function cap(inst, prop)
	local rec = Orig[inst]
	if not rec then
		rec = {}
		Orig[inst] = rec
	end
	if rec[prop] == nil then
		local ok, v = pcall(function()
			return inst[prop]
		end)
		if ok then
			rec[prop] = v
		end
	end
end
local function restoreAll()
	for inst, rec in pairs(Orig) do
		for prop, val in pairs(rec) do
			pcall(function()
				inst[prop] = val
			end)
		end
	end
end
local function req(name)
	local inst = RS:FindFirstChild(name)
	if not inst then
		return nil
	end
	local ok, mod = pcall(require, inst)
	if ok and type(mod) == "table" then
		return mod
	end
	return nil
end
local function bootData()
	Live.Pool = req("PoolConfig")
	Live.Gear = req("ScubaGearConfig")
	Live.Evolve = req("EvolveConfig")
	Live.Upgrade = req("UpgradeConfig")
	Live.Balance = req("GameBalance")
	Live.Title = req("TitleConfig")
	Live.Potion = req("PotionConfig")
	Live.Tutorial = req("TutorialConfig")
	Live.Board = req("DivingBoardConfig")
	Live.Worlds = req("WorldsConfig")
	local pool = Live.Pool
	if pool and type(pool.Pools) == "table" and #pool.Pools > 0 then
		local t = {}
		for _, p in ipairs(pool.Pools) do
			if type(p.Id) == "string" then
				t[#t + 1] = {id = p.Id, name = p.Name or p.Id, mult = num(p.Mult), reb = num(p.ReqRebirths), robux = p.RobuxOnly == true}
			end
		end
		if #t > 0 then
			GD.pools = t
		end
	end
	local gear = Live.Gear
	if gear and type(gear.List) == "table" and #gear.List > 0 then
		local t = {}
		for _, g in ipairs(gear.List) do
			if type(g.Key) == "string" then
				t[#t + 1] = {key = g.Key, name = g.Name or g.Key, wins = num(g.WinsNeeded)}
			end
		end
		if #t > 0 then
			GD.gear = t
		end
		if type(gear.HoldTime) == "number" then
			GD.hold = gear.HoldTime
		end
	end
	local ev = Live.Evolve
	if ev and type(ev.Stages) == "table" and #ev.Stages > 0 then
		local t = {}
		for _, s in ipairs(ev.Stages) do
			t[#t + 1] = {name = s.Name or "Stage", lv = num(s.Level), wins = num(s.Wins)}
		end
		GD.evolve = t
	end
	local tut = Live.Tutorial
	if tut and tut.Step then
		GD.tut.train = num(tut.TRAIN_LEVEL) > 0 and num(tut.TRAIN_LEVEL) or GD.tut.train
		GD.tut.final = num(tut.FINAL_LEVEL) > 0 and num(tut.FINAL_LEVEL) or GD.tut.final
		GD.tut.go = tut.Step.GO_TRAIN or GD.tut.go
		GD.tut.up = tut.Step.TRAIN_UP or GD.tut.up
		GD.tut.dive = tut.Step.DIVE or GD.tut.dive
		GD.tut.wins = tut.Step.EARN_WINS or GD.tut.wins
		GD.tut.gear = tut.Step.BUY_SNORKEL or GD.tut.gear
		GD.tut.max = tut.Step.MAX_LEVEL or GD.tut.max
		GD.tut.reb = tut.Step.REBIRTH or GD.tut.reb
		GD.tut.done = tut.Step.DONE or GD.tut.done
		if type(tut.SNORKEL_KEY) == "string" then
			GD.tut.snorkel = tut.SNORKEL_KEY
		end
	end
	local bal = Live.Balance
	if bal then
		if type(bal.FIRST_REBIRTH_LEVEL) == "number" then
			GD.reb.first = bal.FIRST_REBIRTH_LEVEL
		end
		if type(bal.LEVELS_PER_REBIRTH) == "number" then
			GD.reb.per = bal.LEVELS_PER_REBIRTH
		end
	end
	local title = Live.Title
	if title and title.Rolls and title.Rolls.Normal and type(title.Rolls.Normal.Cost) == "number" then
		GD.titleCost = title.Rolls.Normal.Cost
	end
	if title and type(title.Titles) == "table" then
		local map = {}
		for _, row in ipairs(title.Titles) do
			if type(row.Name) == "string" and type(row.Mult) == "number" then
				map[row.Name] = row.Mult
			end
		end
		GD.titleMult = map
	end
	local pot = Live.Potion
	if pot and type(pot.Potions) == "table" then
		for _, key in ipairs(GD.potionOrder) do
			local row = pot.Potions[key]
			if type(row) == "table" then
				GD.potions[key] = {inv = row.InvAttribute, untilA = row.UntilAttribute}
			end
		end
		if type(pot.FreeNextAttribute) == "string" then
			GD.freeAttr = pot.FreeNextAttribute
		end
	end
	local worlds = Live.Worlds
	if worlds and type(worlds.Worlds) == "table" and #worlds.Worlds > 0 then
		local t = {}
		for _, w in ipairs(worlds.Worlds) do
			t[#t + 1] = {n = w.Number, name = w.Name or ("World " .. tostring(w.Number)), place = w.PlaceId, req = w.Requires, soon = w.ComingSoon == true}
		end
		GD.worlds = t
		if type(worlds.CompletionAttribute) == "string" then
			GD.worldAttr = worlds.CompletionAttribute
		end
	end
end
local function resolveRemotes()
	local found, missing = 0, 0
	for _, sc in ipairs(Schema) do
		local obj = RS
		for _, name in ipairs(sc.path) do
			obj = obj and obj:FindFirstChild(name)
		end
		if obj and obj:IsA(sc.kind) then
			Rem[sc.id] = obj
			found = found + 1
		else
			Rem[sc.id] = nil
			missing = missing + 1
		end
	end
	notify("Remotes", found .. " found, " .. missing .. " missing")
end
local function root()
	local pl = Players.LocalPlayer
	if not pl then
		return nil
	end
	local ch = pl.Character
	if not ch then
		return nil, nil, nil, pl
	end
	return ch:FindFirstChild("HumanoidRootPart"), ch:FindFirstChildOfClass("Humanoid"), ch, pl
end
local function stat(name)
	local pl = Players.LocalPlayer
	if not pl then
		return 0
	end
	for _, folder in ipairs({"Stats", "leaderstats"}) do
		local s = pl:FindFirstChild(folder)
		local v = s and s:FindFirstChild(name)
		if v and v:IsA("ValueBase") then
			return num(v.Value)
		end
	end
	return 0
end
local function direct(name)
	local pl = Players.LocalPlayer
	local v = pl and pl:FindFirstChild(name)
	if v and v:IsA("ValueBase") then
		return num(v.Value)
	end
	return 0
end
local function maxLevel()
	local r = stat("Rebirths")
	if Live.Balance and type(Live.Balance.GetMaxLevel) == "function" then
		local ok, v = pcall(Live.Balance.GetMaxLevel, r)
		if ok and type(v) == "number" then
			return v
		end
	end
	return GD.reb.first + GD.reb.per * r
end
local function listHas(raw, key)
	if type(raw) ~= "string" then
		return false
	end
	for part in string.gmatch(raw, "[^|]+") do
		if part == key then
			return true
		end
	end
	return false
end
local function platforms()
	local pl = Players.LocalPlayer
	local v = pl and pl:FindFirstChild("EquippedPlatforms")
	if v and v:IsA("ValueBase") then
		return tostring(v.Value)
	end
	return ""
end
local function poolById(id)
	for _, p in ipairs(GD.pools) do
		if p.id == id then
			return p
		end
	end
	return nil
end
local function bestPoolId()
	local reb = stat("Rebirths")
	local best, mult = nil, -1
	for _, p in ipairs(GD.pools) do
		if not p.robux and reb >= p.reb and p.mult >= mult then
			best, mult = p.id, p.mult
		end
	end
	return best or "Shallows"
end
local function refreshPools()
	local t = {}
	local f = workspace:FindFirstChild("SwimPools")
	if f then
		local n = 0
		for _, m in ipairs(f:GetChildren()) do
			n = n + 1
			if n > GD.stepCap then
				break
			end
			local id = m:GetAttribute("PoolId")
			if type(id) == "string" then
				t[id] = m
			end
		end
	end
	Cache.pools = t
end
local function refreshGear()
	local t = {}
	local f = workspace:FindFirstChild("ScubaGearShop")
	if f then
		local n = 0
		for _, m in ipairs(f:GetChildren()) do
			n = n + 1
			if n > GD.stepCap then
				break
			end
			local key = m:GetAttribute("GearKey")
			if type(key) == "string" then
				t[key] = m
			end
		end
	end
	Cache.gear = t
end
local function refreshEggs()
	local t = {}
	local res = RS:FindFirstChild("Resources")
	local f = res and res:FindFirstChild("Eggs")
	if f then
		local n = 0
		for _, e in ipairs(f:GetChildren()) do
			n = n + 1
			if n > GD.stepCap then
				break
			end
			local cost = e:FindFirstChild("Cost")
			if e:GetAttribute("RobuxOnly") ~= true and cost and cost:IsA("ValueBase") then
				t[#t + 1] = e
			end
		end
		table.sort(t, function(a, b)
			return num(a.Cost.Value) < num(b.Cost.Value)
		end)
	end
	Cache.eggs = t
end
local function watchFolder(name, fn)
	local function bind(folder)
		if not folder or Cache["b_" .. name] then
			return
		end
		Cache["b_" .. name] = true
		fn()
		conn(folder.ChildAdded, function()
			task.defer(fn)
		end)
	end
	bind(workspace:FindFirstChild(name))
	conn(workspace.ChildAdded, function(ch)
		if ch.Name == name then
			bind(ch)
			fn()
		end
	end)
end
local function spotOf(model)
	if not model then
		return nil
	end
	local s = model:GetAttribute("SwimSpot")
	if typeof(s) == "CFrame" then
		return s.Position
	end
	if typeof(s) == "Vector3" then
		return s
	end
	local w = model:GetAttribute("WaterCF")
	if typeof(w) == "CFrame" then
		local y = model:GetAttribute("WaterY")
		if type(y) == "number" then
			return Vector3.new(w.Position.X, y + 2, w.Position.Z)
		end
		return w.Position
	end
	return nil
end
local function modelPos(m)
	if not m then
		return nil
	end
	if m:IsA("Model") then
		return m:GetPivot().Position
	end
	if m:IsA("BasePart") then
		return m.Position
	end
	local p = m:FindFirstChildWhichIsA("BasePart", true)
	return p and p.Position or nil
end
local function saveOrigin()
	local hrp = root()
	if hrp and not State.origin then
		State.origin = hrp.CFrame
	end
	State.moving = true
end
function MovementEngine.Go(pos)
	if H.dead or typeof(pos) ~= "Vector3" then
		return false
	end
	local hrp, hum = root()
	if not hrp then
		return false
	end
	local d = (hrp.Position - pos).Magnitude
	if d <= 8 then
		return true
	end
	saveOrigin()
	if State.method == "Click" then
		if hum then
			hum:MoveTo(pos)
		end
		return false
	end
	if State.method == "Tween" then
		local step = math.max(10, num(State.speed)) * math.clamp(num(State.interval), 0.2, 1)
		local a = math.clamp(step / math.max(d, 0.1), 0, 1)
		local look = hrp.CFrame.LookVector
		local goal = CFrame.lookAt(pos, pos + Vector3.new(look.X, 0, look.Z) + Vector3.new(0, 0, 0.01))
		hrp.CFrame = hrp.CFrame:Lerp(goal, a)
		return (hrp.Position - pos).Magnitude <= 8
	end
	local look = hrp.CFrame.LookVector
	hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 3, 0), pos + Vector3.new(0, 3, 0) + Vector3.new(look.X, 0, look.Z))
	return true
end
function MovementEngine.Pool(id)
	local model = Cache.pools[id]
	local pos = spotOf(model)
	if not pos then
		once("poolspot", "Train", "Unverified: needs more data")
		return false
	end
	local _, _, ch = root()
	if ch and (ch:GetAttribute("InPool") == id or ch:GetAttribute("SwimPool") == id) and ch:GetAttribute("Swimming") == true then
		return true
	end
	return MovementEngine.Go(pos)
end
function MovementEngine.Dive()
	if H.dead or not gated("dive", 8) then
		return false
	end
	local hrp, hum, ch, pl = root()
	local board = workspace:FindFirstChild("DivingBoard")
	if not (hrp and hum and ch and pl and board) then
		once("board", "Dive", "Unverified: needs more data")
		return false
	end
	local x = board:GetAttribute("BoardX")
	local y = board:GetAttribute("BoardTopY")
	local z1 = board:GetAttribute("BoardZ1")
	if type(x) ~= "number" or type(y) ~= "number" or type(z1) ~= "number" then
		once("board", "Dive", "Unverified: needs more data")
		return false
	end
	if ch:GetAttribute("SwimTired") == true then
		return false
	end
	local nxt = pl:GetAttribute("NextDive")
	if type(nxt) == "number" and nxt > 1e9 and workspace:GetServerTimeNow() < nxt then
		return false
	end
	local pos = Vector3.new(x, y + 3.2, z1 - 1.2)
	saveOrigin()
	ch:PivotTo(CFrame.lookAt(pos, pos + GD.forward))
	local t0 = os.clock()
	while not H.dead and hum.Parent and hum.Health > 0 and hum.FloorMaterial == Enum.Material.Air and os.clock() - t0 < 1.5 do
		task.wait(0.05)
	end
	task.wait(0.25)
	if H.dead or not pl.Parent then
		return false
	end
	pl:SetAttribute("AdminDiveNow", true)
	State.diveSet = true
	task.delay(3, function()
		if not H.dead and pl.Parent then
			pl:SetAttribute("AdminDiveNow", nil)
			State.diveSet = false
		end
	end)
	return true
end
function MovementEngine.Restore()
	local hrp = root()
	if hrp and typeof(State.origin) == "CFrame" then
		hrp.CFrame = State.origin
	end
	State.moving = false
	State.origin = nil
end
local function invokePack(remote, ...)
	if H.dead or not remote then
		return nil
	end
	local n = select("#", ...)
	local args = {...}
	local out, done
	task.spawn(function()
		out = table.pack(pcall(function()
			return remote:InvokeServer(table.unpack(args, 1, n))
		end))
		done = true
	end)
	local t0 = os.clock()
	while not done and not H.dead and os.clock() - t0 < 3 do
		task.wait(0.1)
	end
	if not (out and out[1] == true) then
		return nil
	end
	local ret = {}
	for i = 2, out.n do
		ret[#ret + 1] = out[i]
	end
	return ret
end
local function fire(remote, ...)
	if H.dead or not remote then
		return
	end
	local n = select("#", ...)
	local args = {...}
	pcall(function()
		remote:FireServer(table.unpack(args, 1, n))
	end)
end
local function hookBubbles()
	if H.bub or not Rem.Spawned then
		return
	end
	H.bub = true
	conn(Rem.Spawned.OnClientEvent, function(payload)
		if type(payload) == "table" and type(payload.id) == "string" then
			Bubbles[payload.id] = true
		end
	end)
	if Rem.Popped then
		conn(Rem.Popped.OnClientEvent, function(id)
			if type(id) == "string" then
				Bubbles[id] = nil
			end
		end)
	end
end
local function popBubbles()
	if H.dead or not Rem.Pop then
		return
	end
	if not (State.master or State.bubbles) or State.stopped then
		return
	end
	local id = next(Bubbles)
	if type(id) ~= "string" or not gated("pop", 0.12) then
		return
	end
	Bubbles[id] = nil
	fire(Rem.Pop, id)
end
local function upRow(key)
	for _, u in ipairs(GD.ups) do
		if u.key == key then
			return u
		end
	end
	return nil
end
local function upCost(row, level)
	if Live.Upgrade and type(Live.Upgrade.getUpgradeCost) == "function" and Live.Upgrade.Upgrades then
		local live = Live.Upgrade.Upgrades[row.key]
		if live then
			local ok, v = pcall(Live.Upgrade.getUpgradeCost, live, level)
			if ok and type(v) == "number" then
				return v
			end
		end
	end
	if row.wins then
		return row.wins
	end
	if row.costs then
		return row.costs[level + 1] or row.costs[#row.costs]
	end
	local c = row.base or 0
	for i = 1, level do
		local m = ((i - 1) % 2 == 0) and 3 or 6
		c = math.floor(c * m)
	end
	return c
end
local function doUpgrades()
	if H.dead or not Rem.Upgrade or not gated("up", 1.2) then
		return false
	end
	local pl = Players.LocalPlayer
	local w = stat("Wins")
	for _, row in ipairs(GD.ups) do
		local lv = num(pl:GetAttribute(row.attr))
		if lv < row.max then
			local cost = upCost(row, lv)
			if w >= cost then
				fire(Rem.Upgrade, row.key, "wins")
				return true
			end
		end
	end
	return false
end
local function pickEgg()
	local w = stat("Wins")
	local basic
	for _, e in ipairs(Cache.eggs) do
		if e.Name == "Basic" then
			basic = e
		end
	end
	if basic and num(basic.Cost.Value) <= w then
		return basic
	end
	for _, e in ipairs(Cache.eggs) do
		if num(e.Cost.Value) <= w then
			return e
		end
	end
	return nil
end
local function hatcherFor(egg)
	local tagged = CS:GetTagged("Hatcher")
	local n = 0
	for _, h in ipairs(tagged) do
		n = n + 1
		if n > GD.stepCap then
			break
		end
		local ef = h:FindFirstChild("EggFolder")
		if ef and ef:IsA("ObjectValue") and ef.Value == egg then
			return h
		end
	end
	local folder = workspace:FindFirstChild("Hatchers")
	if folder then
		local m = folder:FindFirstChild(egg.Name)
		if m then
			return m
		end
	end
	return nil
end
local function doHatch()
	if H.dead or not Rem.BuyEgg or not gated("egg", 1.2) then
		return false
	end
	local egg = pickEgg()
	if not egg then
		return false
	end
	local h = hatcherFor(egg)
	local pos = modelPos(h)
	if not pos then
		once("hatch", "Hatch", "Unverified: needs more data")
		return false
	end
	if not MovementEngine.Go(pos) then
		return true
	end
	invokePack(Rem.BuyEgg, egg)
	return true
end
local function doEquip()
	if H.dead or not Rem.EquipBest or not gated("equip", 6) then
		return
	end
	invokePack(Rem.EquipBest)
end
local function bestGear()
	local w = stat("Wins")
	local owned = platforms()
	local eq = Players.LocalPlayer:GetAttribute("EquippedPad")
	local best
	for _, g in ipairs(GD.gear) do
		if w >= g.wins or listHas(owned, g.key) then
			best = g
		end
	end
	if best and eq ~= best.key then
		return best
	end
	return nil
end
local function doGear(forceKey)
	if H.dead or not gated("gear", 3) then
		return false
	end
	local g = nil
	if forceKey then
		for _, row in ipairs(GD.gear) do
			if row.key == forceKey then
				g = row
			end
		end
	else
		g = bestGear()
	end
	if not g then
		return false
	end
	local model = Cache.gear[g.key]
	if not model then
		local shop = workspace:FindFirstChild("ScubaGearShop")
		if shop then
			for _, m in ipairs(shop:GetChildren()) do
				if string.find(m.Name, g.key, 1, true) then
					model = m
					break
				end
			end
		end
	end
	local prompt = model and model:FindFirstChild("GearPrompt", true)
	if not (prompt and prompt:IsA("ProximityPrompt")) then
		once("gear", "Gear", "Unverified: needs more data")
		return false
	end
	local pos = modelPos(prompt.Parent) or modelPos(model)
	if pos and not MovementEngine.Go(pos) then
		return true
	end
	if type(fireproximityprompt) ~= "function" then
		once("prompt", "Gear", "Unverified: needs more data")
		return false
	end
	local hold = prompt.HoldDuration
	if type(hold) ~= "number" or hold <= 0 then
		hold = GD.hold
	end
	pcall(fireproximityprompt, prompt, hold)
	return true
end
local function doEvolve()
	if H.dead or not Rem.Evolve or not gated("evo", 3) then
		return false
	end
	local pl = Players.LocalPlayer
	local cur = math.max(1, math.floor(num(pl:GetAttribute("Evolution"))))
	local nxt = GD.evolve[cur + 1]
	if not nxt then
		return false
	end
	if stat("Level") < nxt.lv or stat("Wins") < nxt.wins then
		return false
	end
	invokePack(Rem.Evolve, "Evolve")
	return true
end
local function doRebirth()
	if H.dead or not Rem.Rebirth or not gated("reb", 3) then
		return false
	end
	if stat("Level") < maxLevel() then
		return false
	end
	fire(Rem.Rebirth)
	return true
end
local function doTitles()
	if H.dead or not gated("title", 2) then
		return false
	end
	if stat("Wins") < GD.titleCost or not Rem.Roll then
		return false
	end
	local pack = invokePack(Rem.Roll, "Normal")
	local row = pack and pack[1]
	if type(row) == "table" and row.ok == true and type(row.name) == "string" and Rem.EquipTitle and row.equipped ~= row.name then
		invokePack(Rem.EquipTitle, row.name)
	end
	return true
end
local function doFree()
	if H.dead or State.groupNo then
		return
	end
	local pl = Players.LocalPlayer
	if Rem.Group and pl:GetAttribute(GD.groupAttr) ~= true and gated("group", 8) then
		local pack = invokePack(Rem.Group, true)
		local status = pack and pack[1]
		if status == "notingroup" then
			State.groupNo = true
			notify("Free Reward", "Not in group")
		end
	end
	if not Rem.Potion or not gated("free", 8) then
		return
	end
	local left = 0
	if Live.Potion and type(Live.Potion.FreeTimeLeft) == "function" then
		local ok, v = pcall(Live.Potion.FreeTimeLeft, pl)
		if ok then
			left = num(v)
		end
	else
		left = num(pl:GetAttribute(GD.freeAttr)) - workspace:GetServerTimeNow()
	end
	if left <= 0 then
		invokePack(Rem.Potion, "claimFree")
	end
end
local function doPotions()
	if H.dead or not Rem.Potion or not gated("potion", 3) then
		return
	end
	local pl = Players.LocalPlayer
	local now = workspace:GetServerTimeNow()
	for _, key in ipairs(GD.potionOrder) do
		local row = GD.potions[key]
		if row and type(row.inv) == "string" and num(pl:GetAttribute(row.inv)) > 0 then
			local untilAt = type(row.untilA) == "string" and num(pl:GetAttribute(row.untilA)) or 0
			if untilAt <= now then
				invokePack(Rem.Potion, "use", key)
				return
			end
		end
	end
end
local function doTrain(id)
	if not id then
		return false
	end
	local cfg = poolById(id)
	if not cfg or cfg.robux or stat("Rebirths") < cfg.reb then
		return false
	end
	MovementEngine.Pool(id)
	return true
end
local function tutorial(step)
	local t = GD.tut
	if step == t.go or step == t.up or step == t.max then
		doTrain(t.pool)
		return
	end
	if step == t.dive or step == t.wins then
		if step == t.wins and stat("Wins") >= 1 then
			return
		end
		MovementEngine.Dive()
		return
	end
	if step == t.gear then
		local need = 3
		for _, g in ipairs(GD.gear) do
			if g.key == t.snorkel then
				need = g.wins
			end
		end
		if stat("Wins") >= need then
			doGear(t.snorkel)
		else
			MovementEngine.Dive()
		end
		return
	end
	if step == t.reb then
		doRebirth()
	end
end
local function runPulse()
	local p = State.pulse
	if p == nil then
		return false
	end
	State.pulse = nil
	if p == "pool" then
		doTrain(bestPoolId())
	elseif p == "dive" then
		MovementEngine.Dive()
	elseif p == "egg" then
		local folder = RS:FindFirstChild("Resources")
		folder = folder and folder:FindFirstChild("Eggs")
		local egg = folder and folder:FindFirstChild("Basic")
		local pos = egg and modelPos(hatcherFor(egg))
		if pos then
			MovementEngine.Go(pos)
		else
			once("hatch", "Hatch", "Unverified: needs more data")
		end
	elseif p == "gear" then
		local g = GD.gear[1]
		local pos = g and modelPos(Cache.gear[g.key])
		if pos then
			MovementEngine.Go(pos)
		else
			once("gear", "Gear", "Unverified: needs more data")
		end
	elseif p == "origin" then
		MovementEngine.Restore()
	elseif type(p) == "number" then
		local world
		for _, row in ipairs(GD.worlds) do
			if row.n == p then
				world = row
			end
		end
		if not world or world.soon or not world.place then
			notify("World", "Coming Soon")
		elseif world.place == game.PlaceId then
			notify("World", "Already here")
		else
			local open = world.req == nil
			local raw = tostring(Players.LocalPlayer:GetAttribute(GD.worldAttr) or "")
			if not open then
				for d in string.gmatch(raw, "%d+") do
					if num(d) == world.req then
						open = true
					end
				end
			end
			if not open then
				notify("World", "Locked")
			elseif Rem.World then
				fire(Rem.World, world.n)
			else
				once("world", "World", "Unverified: needs more data")
			end
		end
	end
	return true
end
local function orchestrate()
	if H.dead then
		return
	end
	if runPulse() then
		return
	end
	if State.stopped then
		return
	end
	popBubbles()
	local pl = Players.LocalPlayer
	if not pl then
		return
	end
	if State.master then
		local step = num(pl:GetAttribute("TutorialStep"))
		if step >= GD.tut.go and step < GD.tut.done then
			tutorial(step)
			return
		end
		doFree()
		doEquip()
		if stat("Level") < maxLevel() then
			doTrain(State.pool ~= "Auto" and State.pool or bestPoolId())
			return
		end
		if doUpgrades() or doTitles() or doHatch() then
			return
		end
		if doEvolve() or doGear() then
			return
		end
		doRebirth()
		return
	end
	if State.free then
		doFree()
	end
	if State.potions then
		doPotions()
	end
	if State.equip then
		doEquip()
	end
	if State.titles then
		doTitles()
	end
	if State.upgrades then
		doUpgrades()
	end
	if State.evolve then
		doEvolve()
	end
	if State.rebirth then
		doRebirth()
	end
	if State.gear and doGear() then
		return
	end
	if State.hatch and doHatch() then
		return
	end
	if State.dive then
		local _, _, ch = root()
		if not (ch and ch:GetAttribute("SwimTired") == true) then
			if MovementEngine.Dive() then
				return
			end
		end
	end
	if State.train then
		doTrain(State.pool ~= "Auto" and State.pool or bestPoolId())
		return
	end
	if State.clickDest and typeof(State.clickPos) == "Vector3" then
		MovementEngine.Go(State.clickPos)
	end
end
local function setLoop(sec, fn, token)
	task.spawn(function()
		while H.token == token do
			pcall(fn)
			local w = sec
			if type(sec) == "function" then
				w = sec()
			end
			task.wait(math.clamp(num(w), 0.15, 5))
		end
	end)
end
local function applySkip()
	if H.dead then
		return
	end
	local pl = Players.LocalPlayer
	local pg = pl and pl:FindFirstChild("PlayerGui")
	if not pg then
		return
	end
	local n = 0
	for name, flag in pairs(GD.hide) do
		n = n + 1
		if n > GD.stepCap then
			break
		end
		local gui = pg:FindFirstChild(name)
		if gui and gui:IsA("LayerCollector") then
			if State[flag] then
				cap(gui, "Enabled")
				gui.Enabled = false
			else
				local rec = Orig[gui]
				if rec and rec.Enabled ~= nil then
					gui.Enabled = rec.Enabled
				end
			end
		end
	end
end
local function applyPower()
	if H.dead then
		return
	end
	if State.lowGfx then
		local props = {GlobalShadows = false, EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0}
		local n = 0
		for prop, val in pairs(props) do
			n = n + 1
			if n > GD.stepCap then
				break
			end
			pcall(function()
				cap(Lighting, prop)
				Lighting[prop] = val
			end)
		end
	else
		local rec = Orig[Lighting]
		if rec then
			for prop, val in pairs(rec) do
				pcall(function()
					Lighting[prop] = val
				end)
			end
		end
	end
	if State.ready and State.fpsNoted ~= State.fps then
		State.fpsNoted = State.fps
		once("fps" .. tostring(State.fps), "FPS Cap", "Unverified: needs more data")
	end
end
local function statText()
	local pl = Players.LocalPlayer
	if not pl then
		return "No player"
	end
	local evo = GD.evolve[math.max(1, math.floor(num(pl:GetAttribute("Evolution"))))]
	return table.concat({
		"Wins " .. fmt(stat("Wins")),
		"Level " .. fmt(stat("Level")) .. "/" .. fmt(maxLevel()),
		"Rebirths " .. fmt(stat("Rebirths")),
		"Speed " .. fmt(stat("Speed")),
		"Power " .. fmt(stat("Power")),
		"Stamina " .. fmt(pl:GetAttribute("SwimStamina")) .. "/" .. fmt(pl:GetAttribute("SwimStaminaMax")),
		"Tutorial " .. tostring(pl:GetAttribute("TutorialStep")),
		"Body " .. (evo and evo.name or "?"),
		"Gear " .. tostring(pl:GetAttribute("EquippedPad")),
		"Title " .. tostring(pl:GetAttribute("EquippedTitle")),
		"Best " .. fmt(pl:GetAttribute("BestDist")),
		"Stage " .. tostring(pl:GetAttribute("HighestStage")),
		"Play " .. fmt(pl:GetAttribute("PlaytimeSec")) .. "s"
	}, "\n")
end
local function setPara(p, text)
	if not p then
		return
	end
	pcall(function()
		if type(p.Set) == "function" then
			p:Set({Title = "Live", Content = text})
		elseif type(p.Update) == "function" then
			p:Update({Content = text})
		end
	end)
end
local function section(tab, name)
	if not tab then
		return nil
	end
	local ok, s = pcall(function()
		return tab:CreateSection({Name = name})
	end)
	if ok and type(s) == "table" and type(s.CreateToggle) == "function" then
		return s
	end
	ok, s = pcall(function()
		return tab:CreateSection(name)
	end)
	if ok and type(s) == "table" and type(s.CreateToggle) == "function" then
		return s
	end
	return tab
end
local function makeTab(window, name)
	local ok, t = pcall(function()
		return window:CreateTab({Name = name})
	end)
	if ok and type(t) == "table" then
		return t
	end
	ok, t = pcall(function()
		return window:CreateTab(name)
	end)
	if ok and type(t) == "table" then
		return t
	end
	return nil
end
local function addToggle(host, name, key)
	if not host then
		return
	end
	pcall(function()
		host:CreateToggle({
			Name = name,
			CurrentValue = State[key] == true,
			Flag = "SC_" .. key,
			Callback = function(v)
				State[key] = v == true
			end
		})
	end)
end
local function addButton(host, name, fn)
	if not host then
		return
	end
	pcall(function()
		host:CreateButton({Name = name, Callback = fn})
	end)
end
local function addSlider(host, name, min, max, key)
	if not host then
		return
	end
	pcall(function()
		host:CreateSlider({
			Name = name,
			Range = {min, max},
			Increment = key == "interval" and 0.05 or 10,
			CurrentValue = State[key],
			Flag = "SC_" .. key,
			Callback = function(v)
				State[key] = num(v)
			end
		})
	end)
end
local function buildUi(window)
	local stats = makeTab(window, "Statistics")
	local sh = section(stats, "Live")
	if sh then
		local ok, p = pcall(function()
			return sh:CreateParagraph({Title = "Live", Content = "Waiting"})
		end)
		if ok then
			State.para = p
		end
	end
	local farm = makeTab(window, "Farm")
	local fh = section(farm, "Progress")
	local flags = {
		{"Auto Progress", "master"},
		{"Auto Train", "train"},
		{"Auto Dive", "dive"},
		{"Auto Bubbles", "bubbles"},
		{"Auto Hatch", "hatch"},
		{"Auto Equip Best", "equip"},
		{"Auto Gear", "gear"},
		{"Auto Upgrades", "upgrades"},
		{"Auto Evolve", "evolve"},
		{"Auto Rebirth", "rebirth"},
		{"Auto Titles", "titles"},
		{"Auto Free Rewards", "free"},
		{"Auto Use Potions", "potions"}
	}
	for _, row in ipairs(flags) do
		addToggle(fh, row[1], row[2])
	end
	local opts = {"Auto"}
	for _, p in ipairs(GD.pools) do
		if not p.robux then
			opts[#opts + 1] = p.id
		end
	end
	if fh then
		pcall(function()
			fh:CreateDropdown({
				Name = "Pool",
				Options = opts,
				CurrentOption = "Auto",
				Flag = "SC_pool",
				Callback = function(v)
					if type(v) == "table" then
						v = v[1]
					end
					if type(v) == "string" then
						State.pool = v
					end
				end
			})
		end)
	end
	local stages = makeTab(window, "Stages")
	local sth = section(stages, "Stages")
	if sth then
		local ok, p = pcall(function()
			return sth:CreateParagraph({Title = "Stage", Content = "No attack remote"})
		end)
		if ok then
			State.stagePara = p
		end
	end
	addButton(sth, "Auto Stage", function()
		once("stage", "Stage", "Unverified: needs more data")
	end)
	local anim = makeTab(window, "Animations")
	local ah = section(anim, "Power Saver")
	addToggle(ah, "Low Graphics", "lowGfx")
	addButton(ah, "Restore Animations", function()
		State.skipEggs = false
		State.skipChest = false
		State.skipDive = false
		State.lowGfx = false
	end)
	local skip = makeTab(window, "Progress Skip")
	local kh = section(skip, "Hide Cutscenes")
	addToggle(kh, "Skip Egg Hatch", "skipEggs")
	addToggle(kh, "Skip Chest", "skipChest")
	addToggle(kh, "Skip Dive Reveal", "skipDive")
	local tp = makeTab(window, "Teleport")
	local th = section(tp, "Movement")
	if th then
		pcall(function()
			th:CreateDropdown({
				Name = "Method",
				Options = {"Teleport", "Tween", "Click"},
				CurrentOption = "Teleport",
				Flag = "SC_method",
				Callback = function(v)
					if type(v) == "table" then
						v = v[1]
					end
					if v == "Teleport" or v == "Tween" or v == "Click" then
						State.method = v
					end
				end
			})
		end)
	end
	addSlider(th, "Tween Speed", 40, 300, "speed")
	addToggle(th, "Click Destination", "clickDest")
	addButton(th, "Best Pool", function()
		State.pulse = "pool"
	end)
	addButton(th, "Diving Board", function()
		State.pulse = "dive"
	end)
	addButton(th, "Basic Egg", function()
		State.pulse = "egg"
	end)
	addButton(th, "Gear Shop", function()
		State.pulse = "gear"
	end)
	addButton(th, "Return Origin", function()
		State.pulse = "origin"
	end)
	local wh = section(tp, "Worlds")
	for _, w in ipairs(GD.worlds) do
		addButton(wh, w.name, function()
			State.pulse = w.n
		end)
	end
	local utils = makeTab(window, "Utils")
	local uh = section(utils, "Run")
	addSlider(uh, "Loop Interval", 0.2, 1, "interval")
	addSlider(uh, "FPS Cap", 15, 120, "fps")
	addButton(uh, "Stop All", function()
		State.stopped = true
	end)
	addButton(uh, "Resume", function()
		State.stopped = false
	end)
	addButton(uh, "Unload", function()
		if Framework.Unload then
			Framework.Unload()
		end
	end)
	local exp = makeTab(window, "Experimental")
	local eh = section(exp, "Unverified")
	addButton(eh, "Stroke Spoof", function()
		once("stroke", "Stroke", "Unverified: needs more data")
	end)
	addButton(eh, "Skill Spoof", function()
		once("skill", "Skill", "Unverified: needs more data")
	end)
	addButton(eh, "Stage Farm", function()
		once("stage", "Stage", "Unverified: needs more data")
	end)
end
local function unload()
	if H.dead then
		return
	end
	H.token = (H.token or 0) + 1
	H.dead = true
	local pl = Players.LocalPlayer
	if State.diveSet and pl then
		pcall(function()
			pl:SetAttribute("AdminDiveNow", nil)
		end)
	end
	if State.moving then
		pcall(MovementEngine.Restore)
	end
	State.moving = false
	State.pulse = nil
	for _, c in ipairs(H.conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	H.conns = {}
	restoreAll()
	Framework.Unload = nil
end
function Framework.AddScript(Window, Gui)
	if Framework.Unload then
		pcall(Framework.Unload)
	end
	H.dead = false
	H.token = (H.token or 0) + 1
	local token = H.token
	H.conns = {}
	H.gui = Gui
	H.bub = false
	for k in pairs(Bubbles) do
		Bubbles[k] = nil
	end
	Cache["b_SwimPools"] = nil
	Cache["b_ScubaGearShop"] = nil
	bootData()
	resolveRemotes()
	hookBubbles()
	watchFolder("SwimPools", refreshPools)
	watchFolder("ScubaGearShop", refreshGear)
	local res = RS:FindFirstChild("Resources")
	local eggs = res and res:FindFirstChild("Eggs")
	if eggs then
		refreshEggs()
		conn(eggs.ChildAdded, function()
			task.defer(refreshEggs)
		end)
	else
		refreshEggs()
	end
	local pl = Players.LocalPlayer
	if pl then
		conn(pl.CharacterAdded, function()
			State.moving = false
			State.origin = nil
			State.diveSet = false
		end)
	end
	conn(UIS.InputBegan, function(input, processed)
		if H.dead or processed or not State.clickDest then
			return
		end
		local pos
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local cam = workspace.CurrentCamera
			local loc = UIS:GetMouseLocation()
			if cam then
				local ray = cam:ViewportPointToRay(loc.X, loc.Y)
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000)
				pos = hit and hit.Position
			end
		elseif input.UserInputType == Enum.UserInputType.Touch then
			local cam = workspace.CurrentCamera
			if cam and input.Position then
				local ray = cam:ViewportPointToRay(input.Position.X, input.Position.Y)
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000)
				pos = hit and hit.Position
			end
		end
		if typeof(pos) == "Vector3" then
			State.clickPos = pos
		end
	end)
	buildUi(Window)
	State.fpsNoted = State.fps
	State.ready = true
	Framework.Unload = unload
	setLoop(function()
		return State.interval
	end, orchestrate, token)
	setLoop(1, function()
		setPara(State.para, statText())
		local plr = Players.LocalPlayer
		setPara(State.stagePara, "HighestStage " .. tostring(plr and plr:GetAttribute("HighestStage")) .. "\nNo verified attack remote")
	end, token)
	setLoop(0.35, applySkip, token)
	setLoop(0.6, applyPower, token)
end
return Framework
