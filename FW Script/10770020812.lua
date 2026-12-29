local Framework = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Pathfinding = game:GetService("PathfindingService")

local C = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, MaxStepAttempts = 2, PowerStepCap = 150, Key = "HeightRNGFramework", Title = "Height RNG"}

local function buildData()
	local D = {Inferred = {}, Rarity = {}, Order = {}}
	local names = "Common,Steady,Sturdy,Notable,Fortunate,Uncommon,Verdant,Gleaming,Shiny,Polished,Rare,Sapphire,Arcane,Mystic,Enchanted,Epic,Heroic,Fabled,Gilded,Radiant,Lustrous,Legendary,Ancient,Infernal,Celestial,Ethereal,Auroral,Empyrean,Mythical,Prismatic,Astral,Mirage,Stellar,Tempest,Seraphic,Sovereign,Transcendent,Exalted,Ascendant,Divine,Hallowed,Eternal,Spectral,Void,Fractured,Omega,Ominous,Glitched,Secret,Cursed,Forbidden,Eclipse,Abyssal,Phantom,Eldritch,Paradox,Nightmare,Corrupted,Ruinous,Cataclysm,Dread,Godly,Titanic,Primordial,Meteoric,Nebula,Pulsar,Supernova,Infinity,Quasar,Singularity,Colossal,Oblivion,Impossible,Inconceivable,Unthinkable,Unreal,Surreal,Limitless,Boundless,Omniscient,Omnipotent,Genesis,Apocalypse,Absolute,Zenith,Ultimate,Endless,Everlasting,Timeless,Immortal,Supreme,Almighty,Hyperion,Nirvana,Multiversal,Omniversal,Unbound,Apotheosis,Alpha,Valhalla,Olympian,Dimensional,Chronos,Ragnarok,Interstellar,Nexus,Godslayer,Beyond,Finality,Rebirth,Leviathan,Hypernova,Starborn,Archangel,Behemoth,Monarch,Overlord,Worldbreaker,Realmshaper,Dreamweaver,Infinitum,Creator,Unwritten,Endgame"
	for n in names:gmatch("[^,]+") do
		table.insert(D.Order, n)
		D.Rarity[n] = #D.Order
	end
	local function list(rows, keys)
		local out = {}
		for i, row in ipairs(rows) do
			local item = {}
			for k, key in ipairs(keys) do
				item[key] = row[k]
			end
			out[i] = item
		end
		return out
	end
	D.Upgrades = list({
		{"Luck", "Luck", 65, 100, 1.35},
		{"RollSpeed", "Roll Speed", 15, 150, 1.85},
		{"CoinMultiplier", "Coin Multiplier", 35, 200, 1.6},
		{"InventoryCapacity", "Collection Space", 25, 100, 1.5},
		{"SuperLuck", "Super Luck", 12, 25000, 4},
		{"HyperSpeed", "Hyper Speed", 6, 40000, 5},
		{"GoldenTouch", "Golden Touch", 12, 15000, 4.5},
		{"SecondChance", "Second Chance", 4, 50000, 12},
		{"TallGenes", "Tall Genes", 10, 10000, 3},
	}, {"Id", "Name", "Max", "Base", "Growth"})
	D.Worlds = list({
		{"StarterPlaza", "Starter Plaza"},
		{"SkyIsland", "Sky Island", nil, 100, "Epic", 25000},
		{"CosmicWorld", "Cosmic World", "SkyIsland", 1000, "Legendary", 1000000},
		{"Inferno", "Inferno", "CosmicWorld", 5000, "Divine", 1000000000},
		{"GoldenKingdom", "Golden Kingdom", "Inferno", nil, nil, 1000000000000000},
	}, {"Id", "Name", "World", "Rolls", "Rarity", "Coins"})
	D.Rune = {UnlockCost = 5000000000, RollCost = 25000000}
	D.RuneUpgrades = list({
		{"Luck", "Rune Luck", 100, 1000000000, 1.25},
		{"Power", "Rune Power", 85, 2000000000, 1.3},
		{"Multi", "Multi Roll", 14, 5000000000, 3},
		{"Discount", "Double Roll", 30, 3000000000, 1.5},
		{"SuperCoins", "Super Coins", 8, 100000000000000, 100},
		{"SuperRunes", "Super Rune Luck", 8, 500000000000000, 100},
		{"SuperLuck", "Super Luck", 6, 1000000000000000, 250},
		{"SuperCopies", "Stronger Runes", 5, 1000000000000000, 500},
	}, {"Id", "Name", "Max", "Base", "Growth"})
	D.Titles = {UnlockCost = 10000000}
	D.Goals = list({
		{"Rolls", 1}, {"Equipped", 1}, {"Upgrades", 1}, {"Rolls", 10}, {"Upgrades", 3}, {"Rolls", 25}, {"Rolls", 50},
	}, {"Stat", "Goal"})
	D.Settings = {Cutscenes = true, SkipBuildUp = false, ScreenEffects = true, Particles = true}
	D.Cooldowns = {RollCooldown = 2, FastestRollCooldown = 0.5, UpgradeCooldown = 0.2, EquipCooldown = 0.5, CollectionActionCooldown = 0.15, WorldTravelCooldown = 2, AutoRollRequestCooldown = 0.5}
	return D
end

local function buildSchema(D)
	local cd = D.Cooldowns
	local function s(path, interval, ...)
		return {path = "Remotes." .. path, name = path, kind = "RemoteFunction", params = {...}, minInterval = math.max(interval, 0.1), status = "verified"}
	end
	local function p(name, kind, values)
		return {name = name, type = kind, values = values}
	end
	return {
		roll = s("RollRequest", cd.FastestRollCooldown),
		upgrade = s("UpgradeRequest", cd.UpgradeCooldown, p("id", "string", "GameData.Upgrades")),
		equip = s("EquipHeightRequest", cd.EquipCooldown, p("action", "string", {"EquipBest"})),
		collection = s("CollectionRequest", cd.CollectionActionCooldown, p("action", "string", {"Get", "Lock", "Delete"}), p("id", "any"), p("locked", "boolean")),
		world = s("WorldRequest", cd.WorldTravelCooldown, p("action", "string", {"Unlock", "Travel"}), p("id", "string", "GameData.Worlds")),
		daily = s("DailyRequest", 1, p("action", "string", {"Claim"})),
		goal = s("GoalRequest", 1, p("action", "string", {"Claim"})),
		comeback = s("ComebackRequest", 1, p("action", "string", {"Claim"})),
		title = s("TitleRequest", 0.5, p("action", "string", {"Unlock", "Claim", "Equip"}), p("index", "number")),
		rune = s("RuneRequest", 0.35, p("action", "string", {"Unlock", "Roll", "Upgrade"}), p("id", "string", "GameData.RuneUpgrades")),
		autoRoll = s("AutoRollRequest", cd.AutoRollRequestCooldown, p("action", "string", {"Start", "Stop"})),
		settings = s("SettingsRequest", 0.5, p("action", "string", {"Set"}), p("id", "string"), p("value", "boolean")),
	}
end

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}
	local cleanups, gen, T, F, PF, UI = {}, {}, {}, {}, {}, {}
	local S = {queue = {}, running = nil, method = "Teleport", multiplier = 1, arrival = 4, timeout = 15, marker = true, path = false, min = "Common", fps = "Default", pick = {}, runePick = "Cheapest", paused = {}, attempts = {}, moveToken = 0, skipped = 0, last = "None", dest = "None"}
	local LP = Players.LocalPlayer
	local D, Schema, R, last, busy = nil, nil, {}, {}, {}

	local function notify(text)
		pcall(function()
			Gui:Notify({Title = C.Title, Content = tostring(text), Duration = 3})
		end)
	end

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(conn)
		onCleanup(function()
			conn:Disconnect()
		end)
		return conn
	end

	function Handle.Unload()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			for name in pairs(gen) do
				gen[name] = gen[name] + 1
			end
			table.clear(S.queue)
			S.moveToken = S.moveToken + 1
			for i = #cleanups, 1, -1 do
				pcall(cleanups[i])
			end
			table.clear(cleanups)
		end
	end

	local function setLoop(name, isActive, interval, fn)
		gen[name] = (gen[name] or 0) + 1
		local mine = gen[name]
		task.spawn(function()
			while not Handle.Unloaded and gen[name] == mine do
				if isActive() then
					pcall(fn)
				end
				task.wait(type(interval) == "function" and interval() or interval)
			end
		end)
	end

	local function attr(name)
		local v = LP:GetAttribute(name)
		return type(v) == "number" and v or 0
	end

	local function flagAttr(name)
		return LP:GetAttribute(name)
	end

	local function loaded()
		return LP:GetAttribute("TotalRolls") ~= nil
	end

	local function now()
		return workspace:GetServerTimeNow()
	end

	local function commas(v)
		if type(v) ~= "number" then
			return tostring(v)
		end
		local text = (v % 1 == 0) and string.format("%.0f", v) or string.format("%.2f", v)
		local head, tail = text:match("^(%-?%d+)(.*)$")
		if not head then
			return text
		end
		local n
		repeat
			head, n = head:gsub("^(%-?%d+)(%d%d%d)", "%1,%2")
		until n == 0
		return head .. tail
	end

	local function getCharacter()
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then
			return char, hum, root
		end
	end

	local chain = {roll = true, tutorial = true, equip = true, upgrade = true, world = true, travel = true, titleUnlock = true, titleEquip = true}

	local function enabled(name)
		return F[name] == true or (F.master == true and chain[name] == true)
	end

	local function setToggle(obj, value)
		if obj then
			pcall(obj.Set, value)
			if obj.State and obj.State() ~= value then
				pcall(obj.Set, obj, value)
			end
		end
	end

	local Gate = {}

	function Gate.interval(key)
		local base = Schema[key].minInterval
		if key == "roll" then
			local live = LP:GetAttribute("RollCooldown")
			base = math.max(base, type(live) == "number" and live or D.Cooldowns.RollCooldown)
		end
		return base
	end

	function Gate.ready(key)
		return not busy[key] and os.clock() - (last[key] or 0) >= Gate.interval(key) + 0.05
	end

	function Gate.try(key, ...)
		local remote = R[key]
		if not remote then
			return false, "missing"
		end
		if Handle.Unloaded and key ~= "settings" and key ~= "autoRoll" then
			return false, "unloaded"
		end
		if not Gate.ready(key) then
			return false, "rate"
		end
		busy[key] = true
		last[key] = os.clock()
		local done, ok, res = false, false, nil
		task.spawn(function(...)
			ok, res = pcall(remote.InvokeServer, remote, ...)
			done = true
			busy[key] = false
		end, ...)
		local started = os.clock()
		while not done and os.clock() - started < C.InvokeTimeout do
			task.wait(0.05)
		end
		if not done then
			busy[key] = false
			return false, "timeout"
		end
		if not ok or type(res) ~= "table" then
			return false, "failed"
		end
		if res.Success then
			return true, res
		end
		return false, res.Reason or "rejected"
	end

	function Gate.wait(key, alive, ...)
		if not R[key] then
			return false, "missing"
		end
		local started = os.clock()
		while not Gate.ready(key) do
			if not alive() or os.clock() - started > C.JobTimeout then
				return false, "rate"
			end
			task.wait(0.05)
		end
		if not alive() then
			return false, "cancelled"
		end
		return Gate.try(key, ...)
	end

	local function confirm(check, alive, timeout)
		local started = os.clock()
		while os.clock() - started < (timeout or 4) do
			if check() then
				return true
			end
			if not alive() then
				return false
			end
			task.wait(0.1)
		end
		return check()
	end

	local function attempt(key, ok, reason)
		if ok then
			S.attempts[key] = 0
		elseif reason ~= "rate" and reason ~= "cancelled" and reason ~= "unloaded" then
			S.attempts[key] = (S.attempts[key] or 0) + 1
			if S.attempts[key] >= C.MaxStepAttempts and not S.paused[key] then
				S.paused[key] = true
				notify("Paused " .. key .. ": " .. tostring(reason) .. ". Toggle it off and on to retry.")
			end
		end
	end

	local function upgradeCost(u)
		local level = attr("Upgrade" .. u.Id)
		if level < u.Max then
			return math.floor(u.Base * u.Growth ^ level + 0.5), level
		end
	end

	local function runeCost(u)
		local level = attr("RuneUpgrade_" .. u.Id)
		if level < u.Max then
			local raw = u.Base * u.Growth ^ level
			local unit = 10 ^ (math.floor(math.log10(raw)) - 2)
			return math.floor(raw / unit + 0.5) * unit, level
		end
	end

	local function unlocked(world)
		return world.Id == "StarterPlaza" or flagAttr("WorldUnlocked_" .. world.Id) == true
	end

	local function nextWorld()
		for _, w in ipairs(D.Worlds) do
			if not unlocked(w) then
				return w
			end
		end
	end

	local function worldGates(w)
		if w.World and flagAttr("WorldUnlocked_" .. w.World) ~= true then
			return false
		end
		if w.Rolls and attr("TotalRolls") < w.Rolls then
			return false
		end
		if w.Rarity and (D.Rarity[flagAttr("BestRarity")] or 0) < D.Rarity[w.Rarity] then
			return false
		end
		return true
	end

	local function saving()
		local w = F.saveWorld and nextWorld()
		return w ~= nil and w ~= false and worldGates(w)
	end

	local function cheapest(items, costFn, picks)
		local best, bestCost
		for _, u in ipairs(items) do
			local cost = costFn(u)
			local allowed = not picks or next(picks) == nil or picks[u.Name]
			if cost and allowed and cost <= attr("Coins") and (not bestCost or cost < bestCost) then
				best, bestCost = u, cost
			end
		end
		return best
	end

	local function buyUpgrade(alive, u)
		local level = attr("Upgrade" .. u.Id)
		local ok, res = Gate.wait("upgrade", alive, u.Id)
		if ok then
			confirm(function()
				return attr("Upgrade" .. u.Id) > level
			end, alive)
		end
		return ok, res
	end

	local function dayDue()
		local lastDay = LP:GetAttribute("DailyLastDay")
		return type(lastDay) == "number" and lastDay < math.floor(now() / 86400)
	end

	local claims = {
		{key = "goal", ready = function() return flagAttr("GoalReady") == true end, args = {"Claim"}},
		{key = "daily", ready = dayDue, args = {"Claim"}},
		{key = "comeback", ready = function()
			local at = attr("ComebackReadyAt")
			return at ~= 0 and at <= now()
		end, args = {"Claim"}},
		{key = "title", ready = function()
			local at = attr("TitleResearchEndsAt")
			return flagAttr("TitlesUnlocked") == true and at > 0 and at <= now()
		end, args = {"Claim"}},
	}

	local function tutorialStep()
		local step = LP:GetAttribute("GoalStep")
		if type(step) == "number" and flagAttr("GoalDone") ~= true then
			return step, D.Goals[step]
		end
	end

	local function tutorialActive()
		return enabled("tutorial") and not S.paused.tutorial and tutorialStep() ~= nil
	end

	local function totalUpgrades()
		local sum = 0
		for _, u in ipairs(D.Upgrades) do
			sum = sum + attr("Upgrade" .. u.Id)
		end
		return sum
	end

	local function runTutorial(alive)
		local step, goal = tutorialStep()
		if not goal then
			return
		end
		local ok, res
		if flagAttr("GoalReady") == true then
			ok, res = Gate.wait("goal", alive, "Claim")
			if ok and not confirm(function() return flagAttr("GoalReady") ~= true or attr("GoalStep") ~= step end, alive) then
				ok, res = false, "no state change"
			end
		elseif goal.Stat == "Equipped" then
			if attr("BestHeight") > 0 then
				ok, res = Gate.wait("equip", alive, "EquipBest")
			else
				ok, res = Gate.wait("roll", alive)
			end
		else
			local u = goal.Stat == "Upgrades" and totalUpgrades() < goal.Goal and cheapest(D.Upgrades, upgradeCost)
			if u then
				ok, res = buyUpgrade(alive, u)
			elseif flagAttr("AutoRolling") ~= true then
				ok, res = Gate.wait("roll", alive)
			else
				return
			end
		end
		attempt("tutorial", ok, res)
	end

	local actions = {
		{name = "tutorial", priority = 2, can = tutorialActive, run = runTutorial},
		{name = "equip", priority = 1, can = function()
			return attr("BestHeight") > attr("EquippedHeight")
		end, run = function(alive)
			local ok, res = Gate.wait("equip", alive, "EquipBest")
			if ok and not confirm(function() return attr("EquippedHeight") >= attr("BestHeight") end, alive) then
				ok, res = false, "no state change"
			end
			attempt("equip", ok, res)
		end},
		{name = "world", priority = 1, can = function()
			local w = nextWorld()
			return w and worldGates(w) and attr("Coins") >= w.Coins
		end, run = function(alive)
			local w = nextWorld()
			if w and worldGates(w) and attr("Coins") >= w.Coins then
				local ok, res = Gate.wait("world", alive, "Unlock", w.Id)
				if ok then
					confirm(function() return unlocked(w) end, alive)
					notify("Unlocked " .. w.Name)
				end
				attempt("world", ok, res)
			end
		end},
		{name = "travel", priority = 1, can = function()
			local best
			for _, w in ipairs(D.Worlds) do
				if unlocked(w) then
					best = w
				end
			end
			S.best = best
			return best and (flagAttr("World") or "StarterPlaza") ~= best.Id
		end, run = function(alive)
			local ok, res = Gate.wait("world", alive, "Travel", S.best.Id)
			if ok then
				confirm(function() return flagAttr("World") == S.best.Id end, alive)
			end
			attempt("travel", ok, res)
		end},
		{name = "titleUnlock", priority = 1, can = function()
			return flagAttr("TitlesUnlocked") == false and not saving() and attr("Coins") >= D.Titles.UnlockCost
		end, run = function(alive)
			attempt("titleUnlock", Gate.wait("title", alive, "Unlock"))
		end},
		{name = "titleEquip", priority = 1, can = function()
			return attr("TitlesOwned") > 0 and attr("TitleEquipped") < attr("TitlesOwned")
		end, run = function(alive)
			attempt("titleEquip", Gate.wait("title", alive, "Equip", attr("TitlesOwned")))
		end},
		{name = "upgrade", priority = 1, can = function()
			return not saving() and cheapest(D.Upgrades, upgradeCost, S.pick) ~= nil
		end, run = function(alive)
			local u = cheapest(D.Upgrades, upgradeCost, S.pick)
			if u and not saving() then
				attempt("upgrade", buyUpgrade(alive, u))
			end
		end},
		{name = "runeUnlock", priority = 1, can = function()
			return flagAttr("RunesUnlocked") == false and not saving() and attr("Coins") >= D.Rune.UnlockCost
		end, run = function(alive)
			attempt("runeUnlock", Gate.wait("rune", alive, "Unlock"))
		end},
		{name = "runeUpgrade", priority = 1, can = function()
			if flagAttr("RunesUnlocked") ~= true or saving() then
				return false
			end
			local picks = S.runePick ~= "Cheapest" and {[S.runePick] = true} or nil
			S.runeTarget = cheapest(D.RuneUpgrades, runeCost, picks)
			return S.runeTarget ~= nil
		end, run = function(alive)
			attempt("runeUpgrade", Gate.wait("rune", alive, "Upgrade", S.runeTarget.Id))
		end},
	}

	local function submit(id, priority, run)
		if S.running and S.running.id == id and priority < 3 then
			return
		end
		for i, job in ipairs(S.queue) do
			if job.id == id then
				if priority == 3 then
					S.queue[i] = {id = id, priority = 3, run = run, at = os.clock()}
				end
				return
			end
		end
		table.insert(S.queue, {id = id, priority = priority, run = run, at = os.clock()})
		local current = S.running
		if priority == 3 and current and current.priority == 1 and not current.requeued then
			current.cancel = true
			table.insert(S.queue, {id = current.id, priority = 1, run = current.run, at = current.at, requeued = true})
		end
	end

	local function removeJob(id)
		for i = #S.queue, 1, -1 do
			if S.queue[i].id == id then
				table.remove(S.queue, i)
			end
		end
	end

	local function sequence()
		local pick, pickScore
		for i, job in ipairs(S.queue) do
			local score = job.priority
			if score == 1 and os.clock() - job.at > 10 then
				score = 2
			end
			if not pickScore or score > pickScore or (score == pickScore and job.at < S.queue[pick].at) then
				pick, pickScore = i, score
			end
		end
		if not pick then
			return
		end
		local job = table.remove(S.queue, pick)
		local char = LP.Character
		local deadline = os.clock() + C.JobTimeout
		S.running = job
		local function alive()
			return not Handle.Unloaded and not job.cancel and os.clock() < deadline and LP.Character == char
		end
		pcall(job.run, alive)
		S.running = nil
		task.wait(C.ActionDelay)
	end

	local function orchestrate()
		if not loaded() then
			return
		end
		local tutorial = tutorialActive()
		for _, a in ipairs(actions) do
			if enabled(a.name) and not S.paused[a.name] and (not tutorial or a.name == "tutorial") and a.can() then
				local run = a.run
				submit(a.name, a.priority, function(alive)
					if enabled(a.name) then
						run(alive)
					end
				end)
			end
		end
	end

	local Move = {}

	function Move.release()
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
			Move.tween = nil
		end
	end

	function Move.hideMarker()
		if Move.marker then
			Move.marker.Transparency = 1
		end
	end

	function Move.showMarker(position)
		if not S.marker then
			return
		end
		if not Move.marker or not Move.marker.Parent then
			local m = Instance.new("Part")
			m.Name = "DestinationMarker"
			m.Shape = Enum.PartType.Ball
			m.Size = Vector3.new(2, 2, 2)
			m.Anchored = true
			m.CanCollide = false
			m.CanQuery = false
			m.CanTouch = false
			m.Material = Enum.Material.Neon
			m.Color = Color3.fromRGB(0, 190, 210)
			m.Parent = workspace
			Move.marker = m
			onCleanup(function()
				m:Destroy()
			end)
		end
		Move.marker.Position = position
		Move.marker.Transparency = 0.2
	end

	function Move.to(position, alive)
		S.moveToken = S.moveToken + 1
		local token = S.moveToken
		local char, hum, root = getCharacter()
		if not char then
			return false
		end
		local function live()
			return alive() and token == S.moveToken and hum.Health > 0 and root.Parent ~= nil
		end
		local function pause(seconds)
			local untilTime = os.clock() + seconds
			while os.clock() < untilTime do
				if not live() then
					return false
				end
				task.wait(0.05)
			end
			return true
		end
		local function near(target)
			local offset = root.Position - target
			return Vector3.new(offset.X, 0, offset.Z).Magnitude <= S.arrival
		end
		local function tween()
			Move.release()
			local speed = math.max(hum.WalkSpeed, 1) * S.multiplier
			local duration = (position - root.Position).Magnitude / speed
			local t = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position) * root.CFrame.Rotation})
			Move.tween = t
			t:Play()
			while t.PlaybackState == Enum.PlaybackState.Playing or t.PlaybackState == Enum.PlaybackState.Begin do
				if not live() then
					Move.release()
					return false
				end
				task.wait(0.05)
			end
			Move.release()
			return live()
		end
		if S.method == "Teleport" then
			root.CFrame = CFrame.new(position) * root.CFrame.Rotation
			return pause(C.PostMoveDelay)
		elseif S.method == "Tween" then
			return tween() and pause(C.PostMoveDelay)
		end
		local points = {position}
		if S.path then
			local ok, path = pcall(function()
				local p = Pathfinding:CreatePath()
				p:ComputeAsync(root.Position, position)
				return p
			end)
			if ok and path.Status == Enum.PathStatus.Success then
				points = {}
				for _, wp in ipairs(path:GetWaypoints()) do
					table.insert(points, wp.Position)
				end
				table.insert(points, position)
			end
		end
		local started, index, issued = os.clock(), 1, 0
		while os.clock() - started < S.timeout do
			if not live() then
				hum:MoveTo(root.Position)
				return false
			end
			if near(position) then
				return true
			end
			if near(points[index]) and index < #points then
				index = index + 1
				issued = 0
			end
			if os.clock() - issued > 1.5 then
				issued = os.clock()
				hum:MoveTo(points[index])
			end
			task.wait(0.05)
		end
		return live() and tween() and pause(C.PostMoveDelay)
	end

	local function moveJob(position, id)
		Move.showMarker(position)
		S.moveToken = S.moveToken + 1
		submit(id, 3, function(alive)
			Move.showMarker(position)
			local ok = Move.to(position, alive)
			local pending = false
			for _, job in ipairs(S.queue) do
				pending = pending or job.id == id
			end
			if not pending then
				Move.hideMarker()
				if not ok and alive() then
					notify("Could not reach destination")
				end
			end
		end)
	end

	local function cancelMovement()
		removeJob("manualClick")
		removeJob("manualMove")
		local current = S.running
		if current and current.priority == 3 then
			current.cancel = true
		end
		S.moveToken = S.moveToken + 1
		Move.release()
		Move.hideMarker()
		local _, hum, root = getCharacter()
		if hum then
			hum:MoveTo(root.Position)
		end
	end

	local function clickAt(ray)
		if not F.click or Handle.Unloaded then
			return
		end
		local char, hum, root = getCharacter()
		if not char then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {char, Move.marker}
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not hit or hit.Position.Y < workspace.FallenPartsDestroyHeight or hit.Position.Magnitude > 100000 then
			if os.clock() - (S.badClick or 0) > 4 then
				S.badClick = os.clock()
				notify("No valid destination")
			end
			return
		end
		local height = hum.HipHeight
		if hum.RigType == Enum.HumanoidRigType.R6 then
			local leg = char:FindFirstChild("Left Leg")
			height = leg and leg.Size.Y or 2
		end
		moveJob(hit.Position + Vector3.new(0, height + root.Size.Y / 2, 0), "manualClick")
	end

	local function promptPosition(prompt)
		local parent = prompt.Parent
		if parent and parent:IsA("Attachment") then
			return parent.WorldPosition
		elseif parent and parent:IsA("BasePart") then
			return parent.Position
		elseif parent and parent:IsA("Model") then
			return parent:GetPivot().Position
		end
	end

	local labels = {OpenUpgradesPrompt = "Upgrade Shop", OpenCollectionPrompt = "Collection"}

	local function destinationLabel(prompt)
		if labels[prompt.Name] then
			return labels[prompt.Name]
		end
		if prompt.Name == "WorldPrompt" and prompt:GetAttribute("World") then
			return "Portal: " .. tostring(prompt:GetAttribute("World"))
		end
	end

	local function destinations()
		local map, names = {}, {}
		for prompt in pairs(S.prompts) do
			local label = prompt.Parent and destinationLabel(prompt)
			local pos = label and promptPosition(prompt)
			if pos and not map[label] then
				map[label] = pos
			end
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			local root = plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if root then
				map["Player: " .. plr.Name] = root.Position
			end
		end
		for name in pairs(map) do
			table.insert(names, name)
		end
		table.sort(names)
		if #names == 0 then
			names = {"None"}
		end
		return map, names
	end

	local Saver = {names = {"particles", "post", "quality", "freeze", "render"}, was = {}, changed = {}, work = {}, undo = {}, original = setmetatable({}, {__mode = "k"})}
	local particleClasses = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}

	function Saver.active(name)
		return PF[name] == true or (PF.all == true and name ~= "render")
	end

	function Saver.isParticle(inst)
		for _, class in ipairs(particleClasses) do
			if inst:IsA(class) then
				local char = LP.Character
				return not (char and inst:IsDescendantOf(char)) and inst ~= Move.marker
			end
		end
		return false
	end

	function Saver.set(name, object, property, value)
		local record = Saver.original[object]
		if not record then
			record = {}
			Saver.original[object] = record
		end
		if record[property] == nil then
			record[property] = object[property]
		end
		object[property] = value
		Saver.changed[name] = Saver.changed[name] or {}
		Saver.changed[name][object] = property
	end

	function Saver.restore(object, property)
		local record = Saver.original[object]
		if record and record[property] ~= nil then
			if property == "Speed" then
				object:AdjustSpeed(record[property])
			else
				object[property] = record[property]
			end
		end
	end

	function Saver.queue(name, object)
		table.insert(Saver.work, {name, object})
	end

	function Saver.enable(name)
		if name == "particles" then
			for _, inst in ipairs(workspace:GetDescendants()) do
				if Saver.isParticle(inst) then
					Saver.queue(name, inst)
				end
			end
		elseif name == "post" then
			local roots = {Lighting, workspace.CurrentCamera}
			for _, root in ipairs(roots) do
				for _, inst in ipairs(root:GetDescendants()) do
					if inst:IsA("PostEffect") then
						Saver.queue(name, inst)
					end
				end
			end
			Saver.set(name, Lighting, "GlobalShadows", false)
		elseif name == "quality" then
			pcall(function()
				Saver.set(name, settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01)
			end)
		elseif name == "render" then
			Saver.blank = pcall(RunService.Set3dRenderingEnabled, RunService, false)
		end
	end

	function Saver.disable(name)
		if name == "render" and Saver.blank then
			pcall(RunService.Set3dRenderingEnabled, RunService, true)
			Saver.blank = false
		end
		for object, property in pairs(Saver.changed[name] or {}) do
			table.insert(Saver.undo, {object, property, name})
		end
		Saver.changed[name] = nil
	end

	function Saver.freeze()
		for _, plr in ipairs(Players:GetPlayers()) do
			local hum = plr ~= LP and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
					if t.Speed ~= 0 then
						local record = Saver.original[t] or {}
						Saver.original[t] = record
						if record.Speed == nil then
							record.Speed = t.Speed
						end
						t:AdjustSpeed(0)
						Saver.changed.freeze = Saver.changed.freeze or {}
						Saver.changed.freeze[t] = "Speed"
					end
				end
			end
		end
	end

	function Saver.fps()
		if typeof(setfpscap) ~= "function" or typeof(getfpscap) ~= "function" then
			return
		end
		if S.fps ~= "Default" then
			pcall(function()
				if Saver.fpsOriginal == nil then
					Saver.fpsOriginal = getfpscap()
				end
				if Saver.fpsApplied ~= S.fps then
					setfpscap(tonumber(S.fps))
					Saver.fpsApplied = S.fps
				end
			end)
		elseif Saver.fpsApplied then
			pcall(setfpscap, Saver.fpsOriginal)
			Saver.fpsApplied = nil
		end
	end

	function Saver.step()
		for _, name in ipairs(Saver.names) do
			local active = Saver.active(name)
			if active ~= (Saver.was[name] == true) then
				Saver.was[name] = active
				if active then
					Saver.enable(name)
				else
					Saver.disable(name)
				end
			end
		end
		if Saver.active("freeze") then
			Saver.freeze()
		end
		local budget = C.PowerStepCap
		while budget > 0 and #Saver.undo > 0 do
			local item = table.remove(Saver.undo)
			if not Saver.active(item[3]) then
				pcall(Saver.restore, item[1], item[2])
			end
			budget = budget - 1
		end
		while budget > 0 and #Saver.work > 0 do
			local item = table.remove(Saver.work)
			if Saver.active(item[1]) then
				pcall(Saver.set, item[1], item[2], "Enabled", false)
			end
			budget = budget - 1
		end
		Saver.fps()
		if UI.saver then
			local on, count = {}, 0
			for _, name in ipairs(Saver.names) do
				if Saver.active(name) then
					table.insert(on, name)
				end
			end
			for _, set in pairs(Saver.changed) do
				for _ in pairs(set) do
					count = count + 1
				end
			end
			UI.saver:SetContent("Active: " .. (#on > 0 and table.concat(on, ", ") or "none") .. "\nProperties changed: " .. count .. "\nFPS cap: " .. S.fps)
		end
	end

	function Saver.shutdown()
		if Saver.blank then
			pcall(RunService.Set3dRenderingEnabled, RunService, true)
		end
		for _, set in pairs(Saver.changed) do
			for object, property in pairs(set) do
				pcall(Saver.restore, object, property)
			end
		end
		for _, item in ipairs(Saver.undo) do
			pcall(Saver.restore, item[1], item[2])
		end
		if Saver.fpsApplied then
			pcall(setfpscap, Saver.fpsOriginal)
		end
		table.clear(Saver.changed)
		table.clear(Saver.work)
		table.clear(Saver.undo)
	end

	local Anim = {original = {}, on = {}, groups = {cutscene = {Cutscenes = false}, buildup = {SkipBuildUp = true}, effects = {ScreenEffects = false, Particles = false}}}

	function Anim.value(id)
		local v = LP:GetAttribute("Setting_" .. id)
		if type(v) == "boolean" then
			return v
		end
		return D.Settings[id]
	end

	function Anim.step()
		for group, values in pairs(Anim.groups) do
			local active = F["anim_" .. group] == true
			if active and not Anim.on[group] then
				Anim.on[group] = true
				S.last = group
				S.skipped = S.skipped + 1
			elseif not active then
				Anim.on[group] = nil
			end
			for id, wanted in pairs(values) do
				if active then
					if Anim.original[id] == nil then
						Anim.original[id] = Anim.value(id)
					end
					if Anim.value(id) ~= wanted then
						Gate.try("settings", "Set", id, wanted)
					end
				elseif Anim.original[id] ~= nil then
					if Anim.value(id) == Anim.original[id] then
						Anim.original[id] = nil
					else
						local ok = Gate.try("settings", "Set", id, Anim.original[id])
						if ok then
							Anim.original[id] = nil
						end
					end
				end
			end
		end
		if F.anim_popup and Anim.popup and Anim.popup.Visible then
			Anim.popup.Visible = false
			S.last = "popup"
			S.skipped = S.skipped + 1
		end
		if UI.anim then
			local on = {}
			for _, key in ipairs({"cutscene", "buildup", "effects", "popup"}) do
				if F["anim_" .. key] then
					table.insert(on, key)
				end
			end
			UI.anim:SetContent("Active: " .. (#on > 0 and table.concat(on, ", ") or "none") .. "\nSkips applied: " .. S.skipped .. "\nLast: " .. S.last)
		end
	end

	function Anim.shutdown()
		local pending = table.clone(Anim.original)
		table.clear(Anim.original)
		if next(pending) then
			task.spawn(function()
				for id, value in pairs(pending) do
					if Anim.value(id) ~= value then
						Gate.wait("settings", function() return true end, "Set", id, value)
					end
				end
			end)
		end
	end

	local function collection(alive)
		local ok, res = Gate.wait("collection", alive, "Get")
		if ok and type(res.Entries) == "table" then
			return res
		end
	end

	local function lockStep()
		local min = D.Rarity[S.min]
		if min <= 1 then
			return
		end
		local function alive()
			return not Handle.Unloaded and F.lock == true
		end
		local res = collection(alive)
		if res then
			for _, entry in pairs(res.Entries) do
				if not entry.Locked and (D.Rarity[entry.Rarity] or 0) >= min then
					local ok, reason = Gate.wait("collection", alive, "Lock", entry.Id, true)
					attempt("lock", ok, reason)
					if S.paused.lock then
						return
					end
				end
			end
		end
	end

	local function deleteBelow(alive)
		local min = D.Rarity[S.min]
		local res = collection(alive)
		if not res then
			notify("Could not read the collection")
			return
		end
		local count = 0
		for _, entry in pairs(res.Entries) do
			local rank = D.Rarity[entry.Rarity]
			if not alive() then
				break
			end
			if rank and rank < min and not entry.Locked and entry.Id ~= res.EquippedId then
				if Gate.wait("collection", alive, "Delete", entry.Id) then
					count = count + 1
				end
			end
		end
		notify("Deleted " .. count .. " heights")
	end

	local function claimStep()
		for _, claim in ipairs(claims) do
			local key = "claim " .. claim.key
			if F.claim and not S.paused[key] and claim.ready() and Gate.ready(claim.key) then
				local ok, res = Gate.try(claim.key, table.unpack(claim.args))
				if ok and not confirm(function() return not claim.ready() end, function() return not Handle.Unloaded end) then
					ok, res = false, "no state change"
				end
				attempt(key, ok, res)
			end
		end
	end

	local function gameAutoStep()
		local rolling = flagAttr("AutoRolling") == true
		if F.gameAuto and not rolling and not S.paused.gameAuto then
			if flagAttr("AutoRollUnlocked") == false then
				S.paused.gameAuto = true
				notify("Game Auto Roll is locked: join the game group first")
				return
			end
			local ok, res = Gate.try("autoRoll", "Start")
			if ok then
				S.startedAuto = true
			end
			attempt("gameAuto", ok, res)
		elseif not F.gameAuto and S.startedAuto then
			if not rolling or Gate.try("autoRoll", "Stop") then
				S.startedAuto = false
			end
		end
	end

	local function statsText(source)
		local names = {}
		for name in pairs(source) do
			table.insert(names, name)
		end
		table.sort(names)
		local lines = {}
		for _, name in ipairs(names) do
			local v = source[name]
			local shown = type(v) == "number" and commas(v) or ((type(v) == "table" or typeof(v) == "Instance") and typeof(v) or tostring(v))
			table.insert(lines, name .. ": " .. shown)
		end
		return #lines > 0 and table.concat(lines, "\n") or "No data"
	end

	local function statistics()
		S.dirty = false
		local stats = {}
		local folder = LP:FindFirstChild("leaderstats")
		if folder then
			for _, v in ipairs(folder:GetChildren()) do
				if v:IsA("ValueBase") then
					stats[v.Name] = v.Value
				end
			end
		end
		UI.leader:SetContent(statsText(stats))
		UI.attributes:SetContent(statsText(LP:GetAttributes()))
	end

	local function watchStats()
		local connections, watched = {}, nil
		local function drop()
			for _, c in ipairs(connections) do
				c:Disconnect()
			end
			table.clear(connections)
		end
		onCleanup(drop)
		local function dirty()
			S.dirty = true
		end
		local function hook(value)
			if value:IsA("ValueBase") then
				table.insert(connections, value.Changed:Connect(dirty))
			end
		end
		local function attach(folder)
			if folder ~= watched and not Handle.Unloaded then
				drop()
				watched = folder
				for _, v in ipairs(folder:GetChildren()) do
					hook(v)
				end
				table.insert(connections, folder.ChildAdded:Connect(function(v)
					hook(v)
					dirty()
				end))
				table.insert(connections, folder.ChildRemoved:Connect(dirty))
				dirty()
			end
		end
		track(LP.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				attach(child)
			end
		end))
		track(LP.AttributeChanged:Connect(dirty))
		task.spawn(function()
			local folder = LP:WaitForChild("leaderstats", 15)
			if folder then
				attach(folder)
			end
		end)
		dirty()
	end

	local function statusUpdate()
		local w = nextWorld()
		local goalText = "All worlds unlocked"
		if w then
			local lines = {"World: " .. w.Name}
			if w.World and flagAttr("WorldUnlocked_" .. w.World) ~= true then
				table.insert(lines, "Unlock the previous world first")
			end
			local function need(label, have, goal)
				table.insert(lines, label .. ": " .. commas(have) .. " / " .. commas(goal) .. " (left " .. commas(math.max(goal - have, 0)) .. ")")
			end
			if w.Rolls then
				need("Rolls", attr("TotalRolls"), w.Rolls)
			end
			if w.Rarity then
				table.insert(lines, "Rarity: " .. tostring(flagAttr("BestRarity") or "None") .. " / " .. w.Rarity)
			end
			need("Coins", attr("Coins"), w.Coins)
			goalText = table.concat(lines, "\n")
		end
		UI.goal:SetContent(goalText)
		local step, goal = tutorialStep()
		local progress = "Starter goals: complete or unavailable"
		if goal then
			progress = "Step " .. step .. " / " .. #D.Goals .. "\nRequired: " .. goal.Stat .. " " .. goal.Goal .. "\nAvailable: normal completion (rule d)"
		end
		local blocked = {}
		for key in pairs(S.paused) do
			table.insert(blocked, key)
		end
		UI.progress:SetContent(progress .. "\nPaused: " .. (#blocked > 0 and table.concat(blocked, ", ") or "none"))
	end

	local function newTab(name, icon)
		local tab = Window:CreateTab({Name = name, Icon = icon})
		table.insert(Handle.Tabs, tab)
		Handle.Tab = Handle.Tab or tab
		return tab
	end

	local function paragraph(tab, title)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = "Waiting for data"})
		return controller
	end

	local function toggle(tab, name, key, target, default)
		local store = target or F
		T[key] = tab:CreateToggle({Name = name, Flag = "HRNG_" .. key, CurrentValue = default or false, Callback = function(state)
			store[key] = state == true
			if store == F then
				S.attempts[key] = 0
				S.paused[key] = nil
				if key == "master" then
					for name in pairs(chain) do
						S.attempts[name] = 0
						S.paused[name] = nil
					end
				end
				if key == "claim" then
					for _, claim in ipairs(claims) do
						S.attempts["claim " .. claim.key] = 0
						S.paused["claim " .. claim.key] = nil
					end
				end
				if not state then
					for _, a in ipairs(actions) do
						if not enabled(a.name) then
							removeJob(a.name)
						end
					end
				end
			end
		end})
	end

	local function dropdown(tab, name, options, default, flag, callback, multiple)
		local d = tab:CreateDropdown({Name = name, Options = options, CurrentOption = default, MultipleOptions = multiple, Flag = flag, Callback = callback})
		local state = d.State()
		if multiple then
			callback(state)
		elseif table.find(options, state) then
			callback(state)
		else
			d:Set(default)
		end
		return d
	end

	local function buildStatistics()
		local tab = newTab("Statistics")
		UI.leader = paragraph(tab, "Leaderstats")
		UI.attributes = paragraph(tab, "Player Attributes")
	end

	local function buildFarm()
		local tab = newTab("Auto Farm")
		tab:CreateSection("Master")
		toggle(tab, "Auto Progress", "master")
		tab:CreateSection("Rolling")
		toggle(tab, "Auto Roll", "roll")
		toggle(tab, "Use Game Auto Roll", "gameAuto")
		toggle(tab, "Auto Equip Best", "equip")
		tab:CreateSection("Collection")
		dropdown(tab, "Minimum Rarity", D.Order, "Common", "HRNG_minRarity", function(v)
			S.min = D.Rarity[v] and v or "Common"
		end)
		toggle(tab, "Auto Lock At Minimum Rarity", "lock")
		tab:CreateButton({Name = "Delete Below Minimum Rarity", Interact = "Delete", Description = "Permanently removes heights", Callback = function()
			Gui:ConfirmationAction({Title = "Delete Heights", Message = "Delete all unlocked, unequipped heights below " .. S.min .. "?", ConfirmText = "Delete", CancelText = "Cancel", OnConfirm = function()
				submit("deleteBelow", 3, deleteBelow)
			end})
		end})
	end

	local function buildWorlds()
		local tab = newTab("Worlds and Progress")
		UI.goal = paragraph(tab, "Next Goal")
		toggle(tab, "Auto Unlock World", "world")
		toggle(tab, "Auto Travel Best World", "travel")
		toggle(tab, "Save Coins For Next World", "saveWorld")
	end

	local function buildShop()
		local tab = newTab("Shop")
		tab:CreateSection("Upgrades")
		local names = {}
		for _, u in ipairs(D.Upgrades) do
			table.insert(names, u.Name)
		end
		dropdown(tab, "Upgrades To Buy", names, nil, "HRNG_upgradePick", function(v)
			S.pick = type(v) == "table" and v or {}
		end, true)
		toggle(tab, "Auto Upgrade", "upgrade")
		tab:CreateSection("Titles")
		toggle(tab, "Auto Unlock Titles", "titleUnlock")
		toggle(tab, "Auto Equip Best Title", "titleEquip")
		tab:CreateSection("Runes")
		local runes = {"Cheapest"}
		for _, u in ipairs(D.RuneUpgrades) do
			table.insert(runes, u.Name)
		end
		toggle(tab, "Auto Unlock Runes", "runeUnlock")
		toggle(tab, "Auto Roll Runes", "runeRoll")
		dropdown(tab, "Rune Upgrade", runes, "Cheapest", "HRNG_runePick", function(v)
			S.runePick = v
		end)
		toggle(tab, "Auto Upgrade Runes", "runeUpgrade")
	end

	local function buildProgress()
		local tab = newTab("Progress Skip")
		toggle(tab, "Auto Tutorial", "tutorial")
		toggle(tab, "Auto Claim Free Rewards", "claim", nil, true)
		UI.progress = paragraph(tab, "Progress Status")
	end

	local function buildAnimations()
		local tab = newTab("Animations")
		toggle(tab, "Skip Cutscenes", "anim_cutscene")
		toggle(tab, "Skip Roll Build Up", "anim_buildup")
		toggle(tab, "Skip Effects", "anim_effects")
		toggle(tab, "Skip Reward Popups", "anim_popup")
		UI.anim = paragraph(tab, "Animation Status")
		tab:CreateSection("Power Saver")
		toggle(tab, "Battery Saver (All)", "all", PF)
		toggle(tab, "Disable Particles And Trails", "particles", PF)
		toggle(tab, "Disable Post Effects And Shadows", "post", PF)
		toggle(tab, "Lowest Graphics Quality", "quality", PF)
		toggle(tab, "Freeze Other Players Animations", "freeze", PF)
		T.render = tab:CreateToggle({Name = "Pause 3D Rendering", Description = "Blank screen, saves most power", Flag = "HRNG_render", CurrentValue = false, Callback = function(v)
			PF.render = v == true
		end})
		local supported = typeof(setfpscap) == "function" and typeof(getfpscap) == "function"
		local fps = dropdown(tab, "FPS Cap", {"Default", "60", "30", "20", "15"}, "Default", "HRNG_fps", function(v)
			if supported then
				S.fps = v
			elseif v ~= "Default" then
				notify("Executor lacks FPS cap")
			end
		end)
		UI.saver = paragraph(tab, "Power Saver Status")
		tab:CreateButton({Name = "Restore Animations", Interact = "Restore", Callback = function()
			for _, key in ipairs({"anim_cutscene", "anim_buildup", "anim_effects", "anim_popup", "all", "particles", "post", "quality", "freeze", "render"}) do
				setToggle(T[key], false)
			end
			fps:Set("Default")
			S.fps = "Default"
		end})
	end

	local function buildTeleport()
		local tab = newTab("Teleport")
		dropdown(tab, "Movement Method", {"Click To Move", "Teleport", "Tween"}, "Teleport", "HRNG_method", function(v)
			S.method = v
		end)
		tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(v)
			F.click = v == true
			if not v then
				removeJob("manualClick")
			end
		end})
		tab:CreateToggle({Name = "Show Destination Marker", Flag = "HRNG_marker", CurrentValue = true, Callback = function(v)
			S.marker = v == true
			if not v then
				Move.hideMarker()
			end
		end})
		tab:CreateToggle({Name = "Use Pathfinding", Flag = "HRNG_path", CurrentValue = false, Callback = function(v)
			S.path = v == true
		end})
		local function slider(name, key, low, high, step, default, suffix)
			tab:CreateSlider({Name = name, Range = {low, high}, Increment = step, CurrentValue = default, Suffix = suffix, Flag = "HRNG_" .. key, Callback = function(v)
				S[key] = tonumber(v) or default
			end})
		end
		slider("Tween Speed Multiplier", "multiplier", 0.25, 4, 0.05, 1, "x")
		slider("Arrival Distance", "arrival", 2, 15, 1, 4, " studs")
		slider("Move Timeout", "timeout", 5, 60, 5, 15, " s")
		local _, names = destinations()
		local list = tab:CreateDropdown({Name = "Destination", Options = names, CurrentOption = names[1], Callback = function(v)
			S.dest = v
		end})
		S.dest = names[1]
		local function refresh()
			local _, current = destinations()
			list:Refresh(current, true)
			S.dest = list.State() or current[1]
		end
		tab:CreateButton({Name = "Refresh Destinations", Interact = "Refresh", Callback = refresh})
		tab:CreateButton({Name = "Move To Selected", Interact = "Move", Callback = function()
			local map = destinations()
			local position = map[S.dest]
			if position then
				moveJob(position + Vector3.new(0, 4, 0), "manualMove")
			else
				notify("Destination not available")
			end
		end})
		tab:CreateButton({Name = "Cancel Movement", Interact = "Cancel", Callback = cancelMovement})
	end

	local function buildUtils()
		local tab = newTab("Utils")
		toggle(tab, "Anti AFK", "antiAfk")
		tab:CreateButton({Name = "Stop All Automation", Interact = "Stop", Callback = function()
			for _, key in ipairs({"master", "roll", "gameAuto", "equip", "lock", "world", "travel", "saveWorld", "upgrade", "titleUnlock", "titleEquip", "runeUnlock", "runeRoll", "runeUpgrade", "tutorial", "claim", "antiAfk"}) do
				setToggle(T[key], false)
				F[key] = false
			end
			table.clear(S.queue)
			if S.running then
				S.running.cancel = true
			end
			cancelMovement()
		end})
	end

	local function connect()
		S.prompts = setmetatable({}, {__mode = "k"})
		local function consider(inst)
			if inst:IsA("ProximityPrompt") and (labels[inst.Name] or inst.Name == "WorldPrompt") then
				S.prompts[inst] = true
			elseif Saver.active("particles") and Saver.isParticle(inst) then
				Saver.queue("particles", inst)
			end
		end
		for _, inst in ipairs(workspace:GetDescendants()) do
			if inst:IsA("ProximityPrompt") then
				consider(inst)
			end
		end
		track(workspace.DescendantAdded:Connect(consider))
		local function effect(inst)
			if Saver.active("post") and inst:IsA("PostEffect") then
				Saver.queue("post", inst)
			end
		end
		track(Lighting.DescendantAdded:Connect(effect))
		track(workspace.CurrentCamera.DescendantAdded:Connect(effect))
		track(UIS.InputBegan:Connect(function(input, processed)
			if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 and F.click then
				local mouse = UIS:GetMouseLocation()
				clickAt(workspace.CurrentCamera:ViewportPointToRay(mouse.X, mouse.Y))
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(position, processed)
			if not processed and F.click then
				clickAt(workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y))
			end
		end))
		track(LP.Idled:Connect(function()
			if F.antiAfk then
				pcall(function()
					local user = game:GetService("VirtualUser")
					user:CaptureController()
					user:ClickButton2(Vector2.new())
				end)
			end
		end))
		task.spawn(function()
			local gui = LP:WaitForChild("PlayerGui", 10)
			local main = gui and gui:WaitForChild("MainUI", 15)
			local popup = main and main:WaitForChild("AchievementPopup", 15)
			if popup and not Handle.Unloaded then
				Anim.popup = popup
			end
		end)
	end

	local function resolveRemotes()
		local folder = ReplicatedStorage:WaitForChild("Remotes", 10)
		local found, missing = 0, {}
		for key, spec in pairs(Schema) do
			local remote = folder and folder:WaitForChild(spec.name, 3)
			if remote and remote:IsA(spec.kind) then
				R[key] = remote
				found = found + 1
			else
				table.insert(missing, spec.name)
			end
		end
		local total = #missing
		notify("Remotes found: " .. found .. ", missing: " .. total .. (total > 0 and " (" .. table.concat(missing, ", ", 1, math.min(total, 3)) .. ")" or ""))
	end

	local function startLoops()
		local function always()
			return true
		end
		setLoop("Sequencer", always, 0.1, sequence)
		setLoop("Orchestrator", always, 0.3, orchestrate)
		setLoop("AutoRoll", function()
			return enabled("roll") and not F.gameAuto and not S.paused.roll and loaded()
		end, 0.1, function()
			if flagAttr("AutoRolling") ~= true and Gate.ready("roll") then
				local ok, res = Gate.try("roll")
				attempt("roll", ok, res)
				task.wait(math.random() * 0.1)
			end
		end)
		setLoop("RuneRoll", function()
			return F.runeRoll == true and not S.paused.runeRoll
		end, 0.5, function()
			if flagAttr("RunesUnlocked") == true and attr("Coins") >= D.Rune.RollCost and not saving() then
				attempt("runeRoll", Gate.try("rune", "Roll"))
			end
		end)
		setLoop("Claims", function()
			return F.claim == true and loaded()
		end, 1, claimStep)
		setLoop("Lock", function()
			return F.lock == true and not S.paused.lock
		end, 5, lockStep)
		setLoop("GameAuto", function()
			return F.gameAuto == true or S.startedAuto == true
		end, 1, gameAutoStep)
		setLoop("AnimationSkip", always, 0.2, Anim.step)
		setLoop("PowerSaver", always, 0.5, Saver.step)
		setLoop("StatisticsRefresh", function()
			return S.dirty == true
		end, 0.75, statistics)
		setLoop("Status", always, 1, statusUpdate)
	end

	local ok, err = pcall(function()
		local env = typeof(getgenv) == "function" and getgenv() or _G
		if type(env[C.Key]) == "function" then
			pcall(env[C.Key])
		end
		env[C.Key] = Handle.Unload
		D = buildData()
		Schema = buildSchema(D)
		onCleanup(function()
			Move.release()
			Saver.shutdown()
			Anim.shutdown()
			if S.startedAuto and flagAttr("AutoRolling") == true then
				task.spawn(Gate.wait, "autoRoll", function() return true end, "Stop")
			end
		end)
		resolveRemotes()
		if not Handle.Unloaded then
			connect()
			for _, build in ipairs({buildStatistics, buildFarm, buildWorlds, buildShop, buildProgress, buildAnimations, buildTeleport, buildUtils}) do
				local built, problem = pcall(build)
				if not built then
					notify("Tab error: " .. tostring(problem))
				end
			end
			watchStats()
			startLoops()
			pcall(setToggle, T.claim, true)
		end
	end)
	if not ok then
		notify("Setup failed: " .. tostring(err))
	end
	return Handle
end

return Framework