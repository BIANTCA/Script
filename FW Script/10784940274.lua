local Framework = {}

function Framework.AddScript(Window, Gui)
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false}
	local cleanups, conns = {}, {}
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local Tweens = game:GetService("TweenService")
	local Paths = game:GetService("PathfindingService")
	local Lighting = game:GetService("Lighting")
	local LP = Players.LocalPlayer

	local function onCleanup(fn)
		cleanups[#cleanups + 1] = fn
	end

	local function track(c)
		conns[#conns + 1] = c
		return c
	end

	function Handle.Unload()
		if not Handle.Unloaded then
			Handle.Unloaded = true
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
			table.clear(conns)
			table.clear(cleanups)
		end
	end

	local function setup()
		local env = _G
		pcall(function() env = getgenv() end)
		if type(env.RAE_Framework) == "function" then pcall(env.RAE_Framework) end
		env.RAE_Framework = Handle.Unload

		local K = {ActionDelay = 1, PostMoveDelay = 1, JobTimeout = 60, StallTimeout = 8, MaxStepAttempts = 2, PowerStepCap = 150}
		local S = {
			flags = {}, anim = {}, power = {}, fpsCap = "Default", method = "Click To Move", tweenMul = 1, arrival = 4, moveTimeout = 15,
			amount = 1, minRarity = "Common", trainTime = 30, dest = "Race Start", pets = {}, petSig = "", petsDirty = true, equipSeq = 0,
			owned = nil, equipped = nil, offer = nil, daily = nil, free = nil, season = nil, index = nil, paused = false, attempts = {},
			action = "Idle", skips = 0, lastSkip = "None"
		}
		local Data = {
			Gyms = {0, 1500, 15000, 250000, 4e6, 6e7, 1e9, 1.5e10, 6e10, 2.5e11, 1e12, 3e12, 1e13, 5e13, 2e14, 1e15, 4e15, 1.5e16, 5e16, 2e17, 7.5e17, 2.5e18},
			PlotCosts = {20000, 4e7, 5e10, 3e13, 1e16},
			Auras = {{"Paw", 0}, {"Awakening", 30}, {"Ivory", 6000}, {"Sapphire", 75000}, {"Scarlet", 650000}, {"Tsunami", 2.4e6}, {"Inferno", 2e7}, {"Sorcerer", 3e8}, {"PurpleDarkness", 3e9}, {"PurpleLightning", 4e10}, {"Blizzard", 5e11}, {"Voltage", 4e12}, {"Bloodmoon", 2e13}, {"Portal", 1.2e14}, {"Radiance", 5e14}, {"Supernova", 2e15}, {"Galaxy", 8e15}, {"Eclipse", 4e16}, {"Divine", 1e17}, {"Azure", 2.8e17}, {"Tempest", 6e17}, {"Nature", 1.3e18}, {"CursedThunder", 3e18}},
			Playtime = {1, 3, 5, 7, 10, 15, 20, 30, 45, 60, 90, 120},
			SeasonExp = {300, 600, 1000, 1500, 2000, 2500, 3000, 3000, 3000},
			Tutorial = {"GoRace", "Charge", "RaceEgg", "PlaceAnimal", "Train", "BuyAura", "RaceAgain"},
			Rarity = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Ancient", "Divine", "Celestial", "Cosmic", "Godly", "Secret", "Apex", "Galactic"},
			Start = Vector3.new(857, 15, -307), Out = Vector3.new(857, 15, -288), ReleaseAt = 2.4, ReleaseStep = 1.6,
			Group = 86766457
		}
		local Schema = {
			ExitWindStation = 0.5, EquipBest = 1, UpgradeHangBar = 0.3, UpgradePlot = 0.4, UpgradePet = 0.15, SellPets = 0.25,
			BuyHelmet = 0.5, EquipHelmet = 0.5, HelmetState = 2, RequestPets = 2, HangBarBoost = 1, ClaimPlaytimeReward = 2,
			DailyRewardClaim = 3, DailyRewardState = 5, ClaimFreeReward = 1.25, FreeRewardState = 5, ClaimOfflineReward = 0.5,
			RequestIndex = 5, ClaimAllIndex = 5, SeasonPassState = 3, SeasonPassClaim = 1, ClaimShopFreeAnimal = 3, ClaimOpReward = 1.5,
			ChangeSetting = 0.1
		}
		local Events = {"PetList", "HelmetState", "HangBarOffer", "DailyRewardState", "FreeRewardState", "SeasonPassState", "IndexState"}
		local Remotes, last, noted = {}, {}, {}

		local function notify(text, key)
			if not Handle.Unloaded and (not key or not noted[key]) then
				if key then noted[key] = true end
				pcall(function() Gui:Notify({Title = "Race An Egg", Content = text, Duration = 4}) end)
			end
		end

		local gen = {}
		local function setLoop(name, isActive, interval, fn)
			gen[name] = (gen[name] or 0) + 1
			local mine = gen[name]
			task.spawn(function()
				while not Handle.Unloaded and gen[name] == mine do
					if isActive() then
						local ok, err = pcall(fn)
						if not ok then warn("[RaceAnEgg] " .. name .. ": " .. tostring(err)) end
					end
					task.wait(interval())
				end
			end)
		end
		local function every(n) return function() return n end end
		local function always() return true end

		local function attr(name, default)
			local v = LP:GetAttribute(name)
			if v == nil then return default end
			return v
		end
		local function num(name) return tonumber(attr(name)) or 0 end
		local function now() return workspace:GetServerTimeNow() end

		local function getCharacter()
			local c = LP.Character
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if h and r and h.Health > 0 then return c, h, r end
			return nil
		end

		local function resolve(root, ...)
			for _, n in ipairs({...}) do
				root = root and root:FindFirstChild(n)
			end
			return root
		end

		local plotCache
		local function myPlot()
			if plotCache then
				local b = plotCache.Parent and plotCache:FindFirstChild("Base")
				if b and b:GetAttribute("OwnerUserId") == LP.UserId then return plotCache, b end
				plotCache = nil
			end
			local plots = resolve(workspace, "0_Map", "Lobby", "Plots")
			for _, p in ipairs(plots and plots:GetChildren() or {}) do
				local b = p:FindFirstChild("Base")
				if b and b:GetAttribute("OwnerUserId") == LP.UserId then
					plotCache = p
					return p, b
				end
			end
			return nil
		end

		local function trainPos()
			local bar = myPlot()
			bar = bar and bar:FindFirstChild("HangBar")
			local zone = bar and (bar:FindFirstChild("Mat") or bar:FindFirstChild("Zone"))
			return zone and zone.Position + Vector3.new(0, 3, 0)
		end

		local function hanging() return attr("Hanging") == true end
		local function racing()
			local pg = LP:FindFirstChild("PlayerGui")
			return attr("Racing") == true or attr("RaceCharging") == true or (pg and pg:FindFirstChild("RaceCharge") ~= nil)
		end

		local chain = {Race = true, Train = true, Equip = true, HangBar = true, Plot = true, Pets = true, Aura = true, AuraEquip = true, Boost = true, Tutorial = true}
		local function isEnabled(name)
			return S.flags[name] == true or (S.flags.Master == true and chain[name] == true)
		end
		local function tutStep() return tonumber(attr("TutorialStep")) end
		local function tutorialActive()
			local s = tutStep()
			return isEnabled("Tutorial") and not S.paused and s ~= nil and s <= #Data.Tutorial
		end

		local function gate(key, ...)
			local r = Remotes[key]
			if not r then
				notify("Remote not found: " .. key, "missing" .. key)
				return false, "missing"
			end
			if os.clock() - (last[key] or 0) < math.max(Schema[key] or 0.1, 0.1) then return false, "rate" end
			last[key] = os.clock()
			local args = table.pack(...)
			return pcall(function() r:FireServer(table.unpack(args, 1, args.n)) end)
		end

		local function pause(alive, t)
			local stop = os.clock() + t
			while os.clock() < stop do
				if not alive() then return false end
				task.wait(0.05)
			end
			return alive()
		end

		local function waitFor(alive, t, cond)
			local stop = os.clock() + t
			while alive() and os.clock() < stop do
				if cond() then return true end
				task.wait(0.15)
			end
			return false
		end

		local function fireWhenReady(alive, key, ...)
			local wait = math.max(Schema[key] or 0.1, 0.1) - (os.clock() - (last[key] or 0))
			if wait > 0 and not pause(alive, wait + 0.02) then return false end
			return alive() and gate(key, ...)
		end

		local marker
		local function showMarker(pos)
			if S.flags.Marker then
				if not marker or not marker.Parent then
					marker = Instance.new("Part")
					marker.Name = "RAE_Destination"
					marker.Size = Vector3.new(1.5, 0.3, 1.5)
					marker.Anchored = true
					marker.CanCollide = false
					marker.CanQuery = false
					marker.CanTouch = false
					marker.Material = Enum.Material.Neon
					marker.Color = Color3.fromRGB(0, 220, 255)
				end
				marker.Position = pos - Vector3.new(0, 2.5, 0)
				marker.Parent = workspace
			end
		end
		local function hideMarker()
			if marker then marker.Parent = nil end
		end
		onCleanup(function() if marker then marker:Destroy() end end)

		local activeTween
		local function stopMovement()
			if activeTween then
				activeTween:Cancel()
				activeTween:Destroy()
				activeTween = nil
			end
			local _, h, r = getCharacter()
			if h then h:MoveTo(r.Position) end
		end
		onCleanup(stopMovement)

		local function flat(a, b) return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end

		local function moveTo(pos, alive)
			local _, h, r = getCharacter()
			if not r or not alive() then return false end
			local function arrived() return flat(r.Position, pos) <= S.arrival and math.abs(r.Position.Y - pos.Y) < 9 end
			if S.method == "Click To Move" then
				local points = {pos}
				if S.flags.Pathfinding then
					pcall(function()
						local path = Paths:CreatePath()
						path:ComputeAsync(r.Position, pos)
						if path.Status == Enum.PathStatus.Success then
							points = {}
							for _, w in ipairs(path:GetWaypoints()) do points[#points + 1] = w.Position end
							points[#points + 1] = pos
						end
					end)
				end
				local stop, issued, i = os.clock() + S.moveTimeout, 0, 1
				while alive() and os.clock() < stop do
					if arrived() then return true end
					while i < #points and flat(r.Position, points[i]) < 4 do
						i += 1
						issued = 0
					end
					if os.clock() - issued > 1.5 then
						issued = os.clock()
						h:MoveTo(points[i])
					end
					task.wait(0.1)
				end
				if not alive() then
					stopMovement()
					return false
				end
			end
			if S.method == "Teleport" then
				r.CFrame = CFrame.new(pos)
			else
				local speed = math.max(h.WalkSpeed, 1) * S.tweenMul
				local duration = (pos - r.Position).Magnitude / speed
				stopMovement()
				activeTween = Tweens:Create(r, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)})
				activeTween:Play()
				local stop = os.clock() + duration
				while os.clock() < stop do
					if not alive() then
						stopMovement()
						return false
					end
					task.wait(0.05)
				end
				activeTween:Destroy()
				activeTween = nil
			end
			return pause(alive, K.PostMoveDelay)
		end

		local queue, current, readyAt, origin = {}, nil, 0, nil

		local function submit(job)
			if current and current.owner == job.owner then return end
			for _, j in ipairs(queue) do
				if j.owner == job.owner then return end
			end
			job.queued = os.clock()
			queue[#queue + 1] = job
		end

		local function drop(predicate)
			for i = #queue, 1, -1 do
				if predicate(queue[i]) then table.remove(queue, i) end
			end
			if current and predicate(current) then current.cancelled = true end
		end

		local function runNext()
			if #queue == 0 or os.clock() < readyAt then return end
			local best, score
			for i, j in ipairs(queue) do
				local p = j.priority
				if p == 1 and os.clock() - j.queued > 20 then p = 2 end
				local v = p * 1e7 - j.queued
				if not score or v > score then best, score = i, v end
			end
			local job = table.remove(queue, best)
			local char = getCharacter()
			if not char then return end
			current = job
			local started = os.clock()
			local function alive()
				return not Handle.Unloaded and not job.cancelled and getCharacter() == char and os.clock() - started < K.JobTimeout
			end
			if job.priority == 1 and job.mover and not origin then
				local _, _, r = getCharacter()
				origin = r.Position
			end
			S.action = job.owner
			local ok, err = pcall(job.run, alive)
			if not ok then warn("[RaceAnEgg] job " .. job.owner .. ": " .. tostring(err)) end
			current = nil
			S.action = "Idle"
			readyAt = os.clock() + K.ActionDelay
		end

		local function raceRun(alive)
			if hanging() then
				fireWhenReady(alive, "ExitWindStation")
				waitFor(alive, 5, function() return not hanging() end)
				pause(alive, 0.6)
			end
			if not racing() then
				local _, _, r = getCharacter()
				if r and flat(r.Position, Data.Start) <= S.arrival then moveTo(Data.Out, alive) end
				if not moveTo(Data.Start, alive) then return false end
				if not waitFor(alive, K.StallTimeout, racing) then return false end
			end
			waitFor(alive, K.JobTimeout, function() return not racing() end)
			return true
		end

		local function trainRun(alive, stay, done)
			if racing() then return end
			if not hanging() then
				local pos = trainPos()
				if not pos or not moveTo(pos, alive) then return end
				if not waitFor(alive, 6, hanging) then return end
			end
			waitFor(alive, stay, done)
		end

		local PetValue
		task.spawn(function()
			pcall(function() PetValue = require(RS.Modules.Shared.Pets.PetValue) end)
		end)

		local rank = {}
		for i, n in ipairs(Data.Rarity) do rank[n] = i end

		local function nextGym()
			local _, base = myPlot()
			if not base then return nil end
			local level = math.clamp(tonumber(base:GetAttribute("HangBarLevel")) or 0, 0, #Data.Gyms)
			return Data.Gyms[level + 1], level
		end

		local function nextPlot()
			local _, base = myPlot()
			if not base then return nil end
			local tier = math.clamp(tonumber(base:GetAttribute("Tier")) or 1, 1, #Data.PlotCosts + 1)
			return Data.PlotCosts[tier], tier
		end

		local function nextAura()
			if S.owned then
				for _, a in ipairs(Data.Auras) do
					if not S.owned[a[1]] then return a end
				end
			end
			return nil
		end

		local function bestAura()
			if S.owned then
				for i = #Data.Auras, 1, -1 do
					if S.owned[Data.Auras[i][1]] then return Data.Auras[i][1] end
				end
			end
			return nil
		end

		local function upgradePet()
			if not PetValue then
				if isEnabled("Pets") then notify("Unverified: pet cost module unavailable", "petmodule") end
				return nil
			end
			local best, cost
			for _, p in ipairs(S.pets) do
				if p.Placed then
					local ok, count, total = pcall(function()
						local rarity = rank[PetValue.GetRarity(p.Species)]
						if not rarity or rarity < (rank[S.minRarity] or 1) then return 0 end
						return PetValue.GetUpgradeRun(p.Species, p.Size, p.Level, S.amount, num("Cash"), p.Zone, p.DailyBase)
					end)
					if ok and count and count > 0 and (not cost or total < cost) then best, cost = p, total end
				end
			end
			return best
		end

		local function unplaced()
			for _, p in ipairs(S.pets) do
				if not p.Placed then return true end
			end
			return false
		end

		local function tutorialRun(alive)
			local step = tutStep()
			local key = step and Data.Tutorial[step]
			local function changed() return tutStep() ~= step end
			local tried = false
			if key == "PlaceAnimal" then
				S.equipSeq += 1
				tried = fireWhenReady(alive, "EquipBest", S.equipSeq)
			elseif key == "Train" then
				trainRun(alive, 40, changed)
				tried = hanging() or changed()
			elseif key == "BuyAura" then
				if hanging() then
					fireWhenReady(alive, "ExitWindStation")
					pause(alive, 1)
				end
				tried = fireWhenReady(alive, "BuyHelmet", "Awakening", true)
			elseif key then
				tried = raceRun(alive)
			end
			if tried and alive() and not waitFor(alive, 8, changed) and alive() then
				S.attempts[step] = (S.attempts[step] or 0) + 1
				if S.attempts[step] >= K.MaxStepAttempts then
					S.paused = true
					notify("Tutorial paused at step " .. key .. ". Toggle Auto Tutorial off and on to retry.")
				end
			end
		end

		local lastSell, lastEquipAura = 0, 0
		local actions = {
			{name = "Tutorial", priority = 2, mover = true, can = tutorialActive, run = tutorialRun},
			{name = "Race", priority = 1, mover = true, can = function() return not racing() end, run = raceRun},
			{name = "Train", priority = 1, mover = true,
				can = function() return not racing() and trainPos() ~= nil and (not hanging() or isEnabled("Race")) end,
				run = function(alive)
					local both = isEnabled("Race")
					trainRun(alive, both and S.trainTime or 45, function() return not isEnabled("Train") or isEnabled("Race") ~= both end)
				end},
			{name = "Equip", priority = 1, can = function() return S.petsDirty and #S.pets > 0 and not racing() end,
				run = function(alive)
					S.equipSeq += 1
					if fireWhenReady(alive, "EquipBest", S.equipSeq) then S.petsDirty = false end
				end},
			{name = "HangBar", priority = 1, can = function()
					local cost = nextGym()
					return cost ~= nil and num("Cash") >= cost
				end,
				run = function(alive)
					local cost, level = nextGym()
					if cost and num("Cash") >= cost then
						fireWhenReady(alive, "UpgradeHangBar", level + 1)
						pause(alive, 1)
					end
				end},
			{name = "Plot", priority = 1, can = function()
					local cost = nextPlot()
					return cost ~= nil and num("Cash") >= cost
				end,
				run = function(alive)
					local cost, tier = nextPlot()
					if cost and num("Cash") >= cost then
						fireWhenReady(alive, "UpgradePlot", tier + 1)
						pause(alive, 1)
					end
				end},
			{name = "Aura", priority = 1, can = function()
					local a = nextAura()
					return a ~= nil and num("Cash") >= a[2]
				end,
				run = function(alive)
					local a = nextAura()
					if a and num("Cash") >= a[2] then
						fireWhenReady(alive, "BuyHelmet", a[1], false)
						pause(alive, 1)
						fireWhenReady(alive, "HelmetState")
					end
				end},
			{name = "AuraEquip", priority = 1, can = function()
					local b = bestAura()
					return b ~= nil and b ~= S.equipped and os.clock() - lastEquipAura > 10
				end,
				run = function(alive)
					local b = bestAura()
					lastEquipAura = os.clock()
					if b then fireWhenReady(alive, "EquipHelmet", b) end
				end},
			{name = "Pets", priority = 1, can = function() return upgradePet() ~= nil end,
				run = function(alive)
					local p = upgradePet()
					if p then
						fireWhenReady(alive, "UpgradePet", p.Id, S.amount)
						pause(alive, 0.8)
					end
				end},
			{name = "Sell", priority = 1, can = function() return unplaced() and os.clock() - lastSell > 30 end,
				run = function(alive)
					lastSell = os.clock()
					fireWhenReady(alive, "SellPets", "*")
				end}
		}

		setLoop("Orchestrator", always, every(0.35), function()
			local blocked = tutorialActive()
			for _, a in ipairs(actions) do
				local ok, ready = pcall(function() return isEnabled(a.name) and (not blocked or a.name == "Tutorial") and a.can() end)
				if ok and ready then
					submit({owner = a.name, priority = a.priority, mover = a.mover, run = a.run})
				end
			end
			if origin and not current and #queue == 0 and not isEnabled("Race") and not isEnabled("Train") and not tutorialActive() then
				local back = origin
				origin = nil
				submit({owner = "Return", priority = 1, run = function(alive)
					if hanging() then
						fireWhenReady(alive, "ExitWindStation")
						pause(alive, 1)
					end
					moveTo(back, alive)
				end})
			end
		end)
		setLoop("Sequencer", always, every(0.1), runNext)

		local function manual(target)
			drop(function(j) return j.owner == "Manual" end)
			if current and current.priority == 1 then current.cancelled = true end
			submit({owner = "Manual", priority = 3, run = function(alive)
				showMarker(target)
				moveTo(target, alive)
				hideMarker()
			end})
		end

		track(LP.CharacterAdded:Connect(function()
			origin, plotCache = nil, nil
			drop(always)
		end))

		local vu
		pcall(function() vu = game:GetService("VirtualUser") end)
		local function click()
			return pcall(function()
				local size = workspace.CurrentCamera.ViewportSize
				vu:CaptureController()
				vu:ClickButton1(Vector2.new(size.X * 0.5, size.Y * 0.12))
			end)
		end

		local function onCharge(gui)
			if gui.Name ~= "RaceCharge" or not (isEnabled("Race") or tutorialActive()) then return end
			task.spawn(function()
				local meter = gui:WaitForChild("Meter", 3)
				local stop = os.clock() + 40
				while meter and gui.Parent and not meter.Visible and os.clock() < stop do task.wait() end
				if not meter or not meter.Visible then return end
				local held = os.clock()
				for i = 0, 2 do
					while os.clock() < held + Data.ReleaseAt + Data.ReleaseStep * i do RunService.Heartbeat:Wait() end
					if Handle.Unloaded or not gui.Parent or not (isEnabled("Race") or tutorialActive()) then return end
					click()
					task.wait(0.4)
					if attr("RaceCharging") ~= true then return end
				end
				notify("Click or tap at 100% to launch", "launch")
			end)
		end

		local autoRunAt = 0
		setLoop("AutoRun", function() return (isEnabled("Race") or tutorialActive()) and attr("RaceAutoActive") == false and attr("Racing") == true end, every(0.3), function()
			if os.clock() - autoRunAt < 1.5 then return end
			local pg = LP:FindFirstChild("PlayerGui")
			local button = pg and pg:FindFirstChild("AutoRun", true)
			if button and button:IsA("GuiButton") and button.Visible then
				autoRunAt = os.clock()
				local ok = typeof(getconnections) == "function" and pcall(function()
					for _, c in ipairs(getconnections(button.Activated)) do c:Fire() end
				end)
				if not ok then notify("Press the game's Auto Run button once", "autorun") end
			end
		end)

		local handlers = {
			PetList = function(list)
				if type(list) == "table" then
					S.pets = list
					local ids = {}
					for _, p in ipairs(list) do ids[#ids + 1] = tostring(p.Id) end
					table.sort(ids)
					local sig = table.concat(ids, ",")
					if sig ~= S.petSig then S.petSig, S.petsDirty = sig, true end
				end
			end,
			HelmetState = function(list, equipped)
				if type(list) == "table" then
					local owned = {Paw = true}
					for _, n in ipairs(list) do owned[n] = true end
					S.owned, S.equipped = owned, equipped
				end
			end,
			HangBarOffer = function(token, expires) S.offer = {token, tonumber(expires)} end,
			DailyRewardState = function(_, at) S.daily = tonumber(at) end,
			FreeRewardState = function(claimed, _, _, at) S.free = {claimed == true, tonumber(at) or 0} end,
			SeasonPassState = function(state) if type(state) == "table" then S.season = state end end,
			IndexState = function(a, b, c, d) S.index = {a, b, c, d} end
		}

		task.spawn(function()
			local folder = RS:WaitForChild("Modules", 10)
			for _, n in ipairs({"Shared", "Packages", "Network"}) do
				folder = folder and folder:WaitForChild(n, 10)
			end
			local found, missing = 0, {}
			for key in pairs(Schema) do
				local r = folder and folder:WaitForChild("rev_" .. key, 2)
				if r then
					Remotes[key] = r
					found += 1
				else
					missing[#missing + 1] = key
				end
			end
			for _, key in ipairs(Events) do
				local r = folder and folder:FindFirstChild("rev_" .. key)
				if r and not Handle.Unloaded then track(r.OnClientEvent:Connect(handlers[key])) end
			end
			notify("Remotes found " .. found .. ", missing " .. #missing .. (#missing > 0 and ": " .. table.concat(missing, ", ", 1, math.min(3, #missing)) or ""))
			gate("RequestPets")
			gate("HelmetState")
			local pg = LP:WaitForChild("PlayerGui", 10)
			if pg and not Handle.Unloaded then track(pg.ChildAdded:Connect(onCharge)) end
		end)

		setLoop("Boost", function() return isEnabled("Boost") end, every(0.3), function()
			local o = S.offer
			if o and hanging() then
				if o[2] and now() > o[2] then
					S.offer = nil
				elseif gate("HangBarBoost", o[1]) then
					S.offer = nil
				end
			end
		end)

		local tried = {}
		local function due(name, t)
			if os.clock() - (tried[name] or -1e9) >= t then
				tried[name] = os.clock()
				return true
			end
			return false
		end
		local member
		setLoop("Claims", function() return S.flags.Claims == true end, every(1.5), function()
			local start, claimed = tonumber(attr("PlaytimeStart")), num("PlaytimeClaimed")
			if start then
				for i, minutes in ipairs(Data.Playtime) do
					if now() - start >= minutes * 60 and not bit32.btest(claimed, bit32.lshift(1, i - 1)) and due("play" .. i, 30) then
						gate("ClaimPlaytimeReward", i)
						break
					end
				end
			end
			if due("dailystate", 60) then gate("DailyRewardState") end
			if S.daily and S.daily <= now() and due("daily", 60) then
				gate("DailyRewardClaim")
				S.daily = nil
			end
			local offline = attr("OfflineAmount")
			if type(offline) == "string" and offline ~= "" and due("offline", 30) then gate("ClaimOfflineReward") end
			local ready = tonumber(attr("OpRewardReadyAt"))
			if ready and ready <= now() and num("OpRewardHatches") >= 10 and attr("OpRewardClaimed") ~= true and due("op", 30) then gate("ClaimOpReward") end
			local animal = tonumber(attr("ShopFreeAnimalAt"))
			if animal and animal <= now() and (tutStep() or 8) > #Data.Tutorial and due("animal", 30) then gate("ClaimShopFreeAnimal") end
			if due("indexstate", 60) then gate("RequestIndex") end
			if S.index then
				local pending = false
				for i = 1, 3, 2 do
					local have, got = S.index[i], S.index[i + 1]
					if type(have) == "table" and type(got) == "table" then
						for _, v in ipairs(have) do
							if not table.find(got, v) then pending = true end
						end
					end
				end
				if pending and due("index", 30) then gate("ClaimAllIndex") end
			end
			if due("seasonstate", 60) then gate("SeasonPassState") end
			local season = S.season
			if season and type(season.Claimed) == "table" then
				local exp, level = tonumber(season.Exp) or 0, 1
				while level < 10 and Data.SeasonExp[level] <= exp do
					exp -= Data.SeasonExp[level]
					level += 1
				end
				for i = 1, level do
					local done = season.Claimed.Free
					if done and not done[tostring(i)] and due("season" .. i, 120) then
						gate("SeasonPassClaim", "Free", i)
						break
					end
				end
			end
			if due("freestate", 60) then gate("FreeRewardState") end
			local f = S.free
			if f and not f[1] and f[2] <= now() and due("free", 60) then
				if member == nil or (member == false and due("member", 300)) then
					local id = (game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0) and game.CreatorId or Data.Group
					pcall(function() member = LP:IsInGroupAsync(id) end)
				end
				if member then gate("ClaimFreeReward") end
			end
		end)

		local originals = setmetatable({}, {__mode = "k"})
		local function setProp(inst, prop, value)
			local t = originals[inst]
			if not t then
				t = {}
				originals[inst] = t
			end
			if t[prop] == nil then t[prop] = {inst[prop]} end
			inst[prop] = value
		end
		local function restoreProp(inst, prop)
			local t = originals[inst]
			if t and t[prop] then
				pcall(function() inst[prop] = t[prop][1] end)
				t[prop] = nil
			end
		end

		local settingsWas = {}
		local animMap = {Effects = {"Vfx", "CameraShake"}, Popups = {"SpeedPopups"}}
		local function changeSetting(key, value)
			if gate("ChangeSetting", key, value) then
				LP:SetAttribute("Setting_" .. key, value)
				return true
			end
			return false
		end
		setLoop("AnimationSkip", always, every(0.2), function()
			for category, keys in pairs(animMap) do
				for _, key in ipairs(keys) do
					local value = attr("Setting_" .. key, true)
					if S.anim[category] then
						if value ~= false and changeSetting(key, false) then
							if settingsWas[key] == nil then settingsWas[key] = value end
							S.skips += 1
							S.lastSkip = category
						end
					elseif settingsWas[key] ~= nil and changeSetting(key, settingsWas[key]) then
						settingsWas[key] = nil
					end
				end
			end
		end)
		onCleanup(function()
			for key, value in pairs(settingsWas) do
				last.ChangeSetting = nil
				changeSetting(key, value)
			end
		end)

		local classes = {"ParticleEmitter", "Trail", "Beam", "Smoke", "Fire", "Sparkles"}
		local particles, pending, swept, frozen, post = {}, {}, false, setmetatable({}, {__mode = "k"}), {}
		local rendering, quality, fpsWas = true, nil, nil
		local function saver(name)
			return S.power[name] == true or (S.power.All == true and (name == "Particles" or name == "Post" or name == "Quality" or name == "Freeze"))
		end
		local function isParticle(o)
			for _, c in ipairs(classes) do
				if o:IsA(c) then
					return not (LP.Character and o:IsDescendantOf(LP.Character)) and not (marker and o:IsDescendantOf(marker))
				end
			end
			return false
		end
		track(workspace.DescendantAdded:Connect(function(o)
			if swept and isParticle(o) then pending[#pending + 1] = o end
		end))
		local function setRendering(on)
			if rendering ~= on then
				rendering = on
				pcall(function() RunService:Set3dRenderingEnabled(on) end)
			end
		end
		local function fpsSupported() return typeof(setfpscap) == "function" and typeof(getfpscap) == "function" end
		local function applyFps()
			if not fpsSupported() then return end
			local target = tonumber(S.fpsCap)
			pcall(function()
				if target then
					if not fpsWas then fpsWas = getfpscap() end
					if getfpscap() ~= target then setfpscap(target) end
				elseif fpsWas then
					setfpscap(fpsWas)
					fpsWas = nil
				end
			end)
		end

		local function powerStep(limit)
			local budget = limit
			if saver("Particles") then
				if not swept then
					swept = true
					for _, o in ipairs(workspace:GetDescendants()) do
						if isParticle(o) then pending[#pending + 1] = o end
					end
				end
				while budget > 0 and #pending > 0 do
					local o = table.remove(pending)
					budget -= 1
					pcall(function()
						setProp(o, "Enabled", false)
						particles[o] = true
					end)
				end
			else
				swept = false
				table.clear(pending)
				for o in pairs(particles) do
					if budget <= 0 then break end
					budget -= 1
					restoreProp(o, "Enabled")
					particles[o] = nil
				end
			end
			if saver("Post") then
				pcall(function() setProp(Lighting, "GlobalShadows", false) end)
				for _, root in ipairs({Lighting, workspace.CurrentCamera}) do
					for _, o in ipairs(root:GetDescendants()) do
						if o:IsA("PostEffect") then
							pcall(function()
								setProp(o, "Enabled", false)
								post[o] = true
							end)
						end
					end
				end
			else
				restoreProp(Lighting, "GlobalShadows")
				for o in pairs(post) do
					restoreProp(o, "Enabled")
					post[o] = nil
				end
			end
			if saver("Quality") then
				pcall(function()
					local r = settings().Rendering
					if quality == nil then quality = r.QualityLevel end
					r.QualityLevel = Enum.QualityLevel.Level01
				end)
			elseif quality ~= nil then
				pcall(function() settings().Rendering.QualityLevel = quality end)
				quality = nil
			end
			if saver("Freeze") then
				for _, p in ipairs(Players:GetPlayers()) do
					local h = p ~= LP and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
					local a = h and h:FindFirstChildOfClass("Animator")
					if a then
						for _, t in ipairs(a:GetPlayingAnimationTracks()) do
							if t.Speed ~= 0 then
								frozen[t] = frozen[t] or t.Speed
								t:AdjustSpeed(0)
							end
						end
					end
				end
			else
				for t, speed in pairs(frozen) do
					pcall(function() t:AdjustSpeed(speed) end)
					frozen[t] = nil
				end
			end
			setRendering(S.power.Render ~= true)
			applyFps()
		end
		setLoop("PowerSaver", always, every(0.5), function() powerStep(K.PowerStepCap) end)
		onCleanup(function()
			table.clear(S.power)
			S.fpsCap = "Default"
			powerStep(math.huge)
		end)

		local make = (Window and Window.CreateTab) and Window or Gui
		local automation = {}
		local function tab(name)
			local t = make:CreateTab(name)
			Handle.Tabs[#Handle.Tabs + 1] = t
			Handle.Tab = Handle.Tab or t
			return t
		end
		local function toggle(t, name, flag, store, key, default, desc, onChange)
			local object = t:CreateToggle({Name = name, Flag = flag, CurrentValue = default == true, Description = desc, Callback = function(v)
				store[key] = v == true
				if onChange then onChange(v == true) end
			end})
			return object
		end
		local function auto(t, name, key, default, desc, onChange)
			local object = toggle(t, name, "RAE_" .. key, S.flags, key, default, desc, function(v)
				if not v then drop(function(j) return j.priority < 3 and not isEnabled(j.owner) end) end
				if onChange then onChange(v) end
			end)
			automation[#automation + 1] = {key = key, object = object}
			return object
		end
		local function choose(t, name, flag, options, value, fn)
			local function apply(v)
				if type(v) == "table" then v = v[1] end
				if table.find(options, v) then fn(v) end
			end
			local object = t:CreateDropdown({Name = name, Flag = flag, Options = options, CurrentOption = value, Callback = apply})
			apply(object.State())
			return object
		end
		local function button(t, name, text, fn)
			local at = 0
			t:CreateButton({Name = name, Interact = text, Callback = function()
				if not Handle.Unloaded and os.clock() - at > 0.5 then
					at = os.clock()
					fn()
				end
			end})
		end
		local function paragraph(t, title, group)
			local _, _, _, control = t:CreateParagraph({Title = title, Content = {{Name = "Status", Value = "Loading", Type = "text"}}, Group = group, NoTranslate = true})
			return control
		end
		local paragraphs, cache = {}, {}
		local function say(name, content)
			local signature = content
			if type(content) == "table" then
				local out = {}
				for _, row in ipairs(content) do out[#out + 1] = row.Name .. "=" .. row.Value end
				signature = table.concat(out, ";")
			end
			if paragraphs[name] and cache[name] ~= signature then
				cache[name] = signature
				paragraphs[name]:Set(nil, content)
			end
		end

		local stats = tab("Statistics")
		paragraphs.Leader = paragraph(stats, "Leaderstats", false)
		paragraphs.Attr = paragraph(stats, "Player Attributes", false)

		local farm = tab("Auto Farm")
		farm:CreateSection("Automation")
		auto(farm, "Auto Progress", "Master", false)
		auto(farm, "Auto Race", "Race", false)
		paragraphs.Race = paragraph(farm, "Farm Status")

		local training = tab("Training")
		training:CreateSection("Wind Training")
		auto(training, "Auto Train", "Train", false)
		auto(training, "Auto Claim Training Boost", "Boost", false)
		choose(training, "Training Time Between Races", "RAE_TrainTime", {"15s", "30s", "45s"}, "30s", function(v) S.trainTime = tonumber((v:gsub("s", ""))) end)
		toggle(training, "Auto Arcade Minigames", nil, S, "arcade", false, "Unverified: self reported scores", function(v)
			if v then notify("Unverified: needs more data") end
		end)

		local upgrades = tab("Rebirth and Progress")
		upgrades:CreateSection("Upgrades")
		auto(upgrades, "Auto Upgrade Trainer", "HangBar", false)
		auto(upgrades, "Auto Upgrade Plot", "Plot", false)
		paragraphs.Goal = paragraph(upgrades, "Next Goal")

		local shop = tab("Shop and Eggs")
		shop:CreateSection("Auras")
		auto(shop, "Auto Buy Aura", "Aura", false)
		auto(shop, "Auto Equip Best Aura", "AuraEquip", false)
		shop:CreateSection("Pets")
		auto(shop, "Auto Equip Best Pets", "Equip", false, nil, function(v) if v then S.petsDirty = true end end)
		auto(shop, "Auto Upgrade Pets", "Pets", false)
		choose(shop, "Upgrade Amount", "RAE_Amount", {"1", "5", "10"}, "1", function(v) S.amount = tonumber(v) end)
		choose(shop, "Minimum Rarity", "RAE_Rarity", Data.Rarity, "Common", function(v) S.minRarity = v end)
		auto(shop, "Auto Sell Unplaced Pets", "Sell", false, "Sells every unplaced pet")
		button(shop, "Sell Unplaced Pets", "Sell", function()
			Gui:ConfirmationAction({Title = "Sell Pets", Message = "Sell all unplaced sellable pets?", ConfirmText = "Sell", CancelText = "Cancel", OnConfirm = function()
				submit({owner = "Manual", priority = 3, run = function(alive) fireWhenReady(alive, "SellPets", "*") end})
			end})
		end)

		local progress = tab("Progress Skip")
		local defaults = {
			auto(progress, "Auto Tutorial", "Tutorial", true, nil, function(v)
				if not v then
					S.paused = false
					table.clear(S.attempts)
				end
			end),
			auto(progress, "Auto Claim Free Rewards", "Claims", true)
		}
		paragraphs.Progress = paragraph(progress, "Progress Status")

		local anims = tab("Animations")
		anims:CreateSection("Game Effects")
		local skipToggles = {
			toggle(anims, "Skip Effects", "RAE_SkipFx", S.anim, "Effects", false),
			toggle(anims, "Skip Reward Popups", "RAE_SkipPop", S.anim, "Popups", false)
		}
		paragraphs.Anim = paragraph(anims, "Animation Status")
		anims:CreateSection("Power Saver")
		for _, spec in ipairs({
			{"Battery Saver (All)", "All"}, {"Disable Particles And Trails", "Particles"}, {"Disable Post Effects And Shadows", "Post"},
			{"Lowest Graphics Quality", "Quality"}, {"Freeze Other Players Animations", "Freeze"}, {"Pause 3D Rendering", "Render", "Blank screen, saves most power"}
		}) do
			skipToggles[#skipToggles + 1] = toggle(anims, spec[1], "RAE_Power" .. spec[2], S.power, spec[2], false, spec[3])
		end
		local fps = choose(anims, "FPS Cap", "RAE_Fps", {"Default", "60", "30", "20", "15"}, "Default", function(v)
			S.fpsCap = v
			if v ~= "Default" and not fpsSupported() then notify("Executor lacks FPS cap", "fps") end
		end)
		paragraphs.Power = paragraph(anims, "Power Saver Status")
		button(anims, "Restore Animations", "Restore", function()
			for _, t in ipairs(skipToggles) do pcall(function() t:Set(false) end) end
			S.fpsCap = "Default"
			pcall(function() fps:Set("Default") end)
		end)

		local tp = tab("Teleport")
		tp:CreateSection("Movement")
		choose(tp, "Movement Method", "RAE_Method", {"Click To Move", "Teleport", "Tween"}, "Click To Move", function(v) S.method = v end)
		choose(tp, "Destination", "RAE_Dest", {"Race Start", "My Trainer", "My Plot"}, "Race Start", function(v) S.dest = v end)
		button(tp, "Move To Selected", "Move", function()
			local pos = Data.Start
			if S.dest == "My Trainer" then
				pos = trainPos()
			elseif S.dest == "My Plot" then
				local _, base = myPlot()
				pos = base and base.Position + Vector3.new(0, 5, 0)
			end
			if pos then manual(pos) else notify("No valid destination") end
		end)
		button(tp, "Cancel Movement", "Cancel", function()
			drop(function(j) return j.owner == "Manual" end)
			hideMarker()
		end)
		tp:CreateSection("Click Destination")
		toggle(tp, "Click Destination", nil, S.flags, "ClickDest", false, nil, function(v)
			if not v then
				for i = #queue, 1, -1 do
					if queue[i].owner == "Manual" then table.remove(queue, i) end
				end
			end
		end)
		toggle(tp, "Show Destination Marker", "RAE_Marker", S.flags, "Marker", true, nil, function(v) if not v then hideMarker() end end)
		toggle(tp, "Use Pathfinding", "RAE_Path", S.flags, "Pathfinding", false)
		for _, spec in ipairs({
			{"Tween Speed Multiplier", "tweenMul", {0.25, 4}, 0.05, 1, "x"},
			{"Arrival Distance", "arrival", {2, 12}, 1, 4, " studs"},
			{"Move Timeout", "moveTimeout", {5, 40}, 1, 15, "s"}
		}) do
			tp:CreateSlider({Name = spec[1], Flag = "RAE_" .. spec[2], Range = spec[3], Increment = spec[4], CurrentValue = spec[5], Suffix = spec[6], Callback = function(v) S[spec[2]] = v end})
		end

		local utils = tab("Utils")
		utils:CreateSection("Control")
		button(utils, "Stop All Automation", "Stop", function()
			for _, a in ipairs(automation) do
				pcall(function() a.object:Set(false) end)
				S.flags[a.key] = false
			end
			drop(always)
			origin = nil
			stopMovement()
			hideMarker()
		end)
		button(utils, "Unload Script", "Unload", function()
			Gui:ConfirmationAction({Title = "Unload", Message = "Stop the script and restore everything?", ConfirmText = "Unload", CancelText = "Cancel", OnConfirm = Handle.Unload})
		end)

		local noDestAt = 0
		local function clickAt(ray)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {LP.Character, marker}
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			local _, h, r = getCharacter()
			if hit and r and hit.Position.Y > workspace.FallenPartsDestroyHeight then
				local height = h.RigType == Enum.HumanoidRigType.R15 and h.HipHeight or 2
				manual(hit.Position + Vector3.new(0, height + r.Size.Y / 2, 0))
			elseif os.clock() - noDestAt > 3 then
				noDestAt = os.clock()
				notify("No valid destination")
			end
		end
		track(UIS.InputBegan:Connect(function(input, processed)
			if S.flags.ClickDest and not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then
				local m = UIS:GetMouseLocation()
				clickAt(workspace.CurrentCamera:ViewportPointToRay(m.X, m.Y))
			end
		end))
		track(UIS.TouchTapInWorld:Connect(function(pos, processed)
			if S.flags.ClickDest and not processed then
				clickAt(workspace.CurrentCamera:ScreenPointToRay(pos.X, pos.Y))
			end
		end))

		local function commas(n)
			if type(n) ~= "number" then return tostring(n) end
			if n ~= math.floor(n) then n = math.floor(n * 100 + 0.5) / 100 end
			local s = string.format("%.2f", math.abs(n)):gsub("%.?0+$", "")
			local whole, frac = s:match("^(%d+)(.*)$")
			if not whole then return tostring(n) end
			whole = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
			return (n < 0 and "-" or "") .. whole .. frac
		end
		local function lines(map)
			local out = {}
			for k, v in pairs(map) do
				local t = typeof(v)
				out[#out + 1] = {Name = k, Value = (t == "table" or t == "Instance") and t or commas(v), Type = "text"}
			end
			table.sort(out, function(a, b) return a.Name < b.Name end)
			return #out > 0 and out or {{Name = "Status", Value = "No data", Type = "text"}}
		end
		local dirty, folder, folderConns = true, nil, {}
		local function mark() dirty = true end
		local function watch(value)
			if value:IsA("ValueBase") then folderConns[#folderConns + 1] = value.Changed:Connect(mark) end
			folderConns[#folderConns + 1] = value.AttributeChanged:Connect(mark)
		end
		local function clearFolder()
			for _, c in ipairs(folderConns) do c:Disconnect() end
			table.clear(folderConns)
		end
		onCleanup(clearFolder)
		local function bindFolder(f)
			if f and f.Name == "leaderstats" and f ~= folder and not Handle.Unloaded then
				clearFolder()
				folder = f
				for _, v in ipairs(f:GetChildren()) do watch(v) end
				folderConns[#folderConns + 1] = f.ChildAdded:Connect(function(v)
					watch(v)
					mark()
				end)
				folderConns[#folderConns + 1] = f.ChildRemoved:Connect(mark)
				mark()
			end
		end
		track(LP.ChildAdded:Connect(bindFolder))
		track(LP.AttributeChanged:Connect(mark))
		task.spawn(function() bindFolder(LP:WaitForChild("leaderstats", 10)) end)
		setLoop("StatisticsRefresh", function() return dirty end, every(0.8), function()
			dirty = false
			local map = {}
			for _, v in ipairs(folder and folder:GetChildren() or {}) do
				if v:IsA("ValueBase") then map[v.Name] = v.Value end
			end
			say("Leader", lines(map))
			say("Attr", lines(LP:GetAttributes()))
		end)

		local function goal(name, cost)
			if not cost then return name .. ": Maxed or unknown" end
			return name .. ": " .. commas(math.floor(cost)) .. " cash, need " .. commas(math.floor(math.max(cost - num("Cash"), 0)))
		end
		setLoop("Status", always, every(1), function()
			say("Race", "Action: " .. S.action .. "\nRacing: " .. (racing() and "Yes" or "No") .. "\nTraining: " .. (hanging() and "Yes" or "No"))
			local aura = nextAura()
			say("Goal", "Current Cash: " .. commas(math.floor(num("Cash"))) .. "\n" .. goal("Trainer", (nextGym())) .. "\n" .. goal("Plot", (nextPlot())) .. "\n" .. goal(aura and aura[1] or "Aura", aura and aura[2]))
			local step = tutStep() or 1000
			local done = step > #Data.Tutorial
			say("Progress", "Tutorial: " .. (done and "Complete" or (step .. " of " .. #Data.Tutorial)) .. "\nRequired: " .. (done and "None" or Data.Tutorial[step]) .. "\nSkips: None offered, normal completion only\nBlocked: " .. (S.paused and "Step attempts exhausted" or "No"))
			say("Anim", "Active: " .. ((S.anim.Effects and 1 or 0) + (S.anim.Popups and 1 or 0)) .. "\nSkipped: " .. S.skips .. "\nLast: " .. S.lastSkip)
			local active, count = 0, 0
			for _, n in ipairs({"Particles", "Post", "Quality", "Freeze", "Render"}) do
				if saver(n) then active += 1 end
			end
			for _ in pairs(particles) do count += 1 end
			say("Power", "Active Savers: " .. active .. "\nInstances Disabled: " .. count .. "\nFPS Cap: " .. S.fpsCap)
		end)

		for _, t in ipairs(defaults) do
			pcall(function() t:Set(true) end)
		end
	end

	local ok, err = pcall(setup)
	if not ok then
		pcall(function() Gui:Notify({Title = "Race An Egg", Content = "Setup failed: " .. tostring(err), Duration = 8}) end)
	end
	return Handle
end

return Framework