local Framework = {}

function Framework.AddScript(Window, Gui)
	local S = {Players = game:GetService("Players"), ReplicatedStorage = game:GetService("ReplicatedStorage"), RunService = game:GetService("RunService"), UserInputService = game:GetService("UserInputService"), TweenService = game:GetService("TweenService"), PathfindingService = game:GetService("PathfindingService"), CollectionService = game:GetService("CollectionService"), Lighting = game:GetService("Lighting")}
	S.Workspace = workspace
	S.LP = S.Players.LocalPlayer
	local Handle = {Tabs = {}, Tab = nil, Unloaded = false, Unload = nil}
	local Ctx = {cleanups = {}, conns = {}, gen = {}, gate = {}, attempts = {}, scalar = {}, once = {}, debounce = {}, loops = {}, statusFns = {}, defaultOn = {}, original = setmetatable({}, {__mode = "k"}), ui = {toggles = {}, paras = {}, buttons = {}, drops = {}, sliders = {}}, rr = 0, laps = 0, jumps = 0, carry = 0, guard = "BC_Framework_Unload"}
	local Const = {ActionDelay = 1, PostMoveDelay = 1, InvokeTimeout = 5, JobTimeout = 60, StallTimeout = 8, BlacklistTime = 30, MaxStepAttempts = 2, PowerStepCap = 150, IntervalCap = 30}
	local FarmState = {flags = {}, PowerSaver = {Master = false, Particles = false, PostEffects = false, LowQuality = false, FreezePlayers = false, Pause3D = false, fps = "Default"}, options = {method = "Teleport", marker = true, pathfinding = false, tweenMult = 1, arrival = 3, moveTimeout = 15}, blocked = {}, blocks = {}, action = "Idle", clickMove = false, entity = nil, egg = nil}
	local Actions, Remotes, Schema, Live, Tread, Data, CH = {}, {}, {}, {}, {started = false, stopPending = false, savedAutoTrain = nil}, {}, nil

	function Handle.Unload()
		if Ctx.done then
			return
		end
		Ctx.done = true
		Handle.Unloaded = true
		for name in pairs(Ctx.gen) do
			Ctx.gen[name] = Ctx.gen[name] + 1
		end
		if Ctx.seq then
			Ctx.seq.queue = {}
		end
		for i = #Ctx.cleanups, 1, -1 do
			pcall(Ctx.cleanups[i])
		end
		for i = 1, #Ctx.conns do
			pcall(function()
				Ctx.conns[i]:Disconnect()
			end)
		end
		table.clear(Ctx.cleanups)
		table.clear(Ctx.conns)
		pcall(function()
			local env = _G
			if typeof(getgenv) == "function" then
				env = getgenv()
			end
			if type(env[Ctx.guard]) == "function" then
				env[Ctx.guard] = nil
			end
		end)
	end

	local function notify(title, content)
		if not Handle.Unloaded then
			pcall(function()
				Gui:Notify({Title = title, Content = content, Duration = 4})
			end)
		end
	end

	pcall(function()
		local env = _G
		if typeof(getgenv) == "function" then
			env = getgenv()
		end
		if type(env[Ctx.guard]) == "function" then
			pcall(env[Ctx.guard])
		end
		env[Ctx.guard] = Handle.Unload
	end)

	local function onCleanup(fn)
		Ctx.cleanups[#Ctx.cleanups + 1] = fn
	end

	local function track(conn)
		Ctx.conns[#Ctx.conns + 1] = conn
		return conn
	end

	local function resolve(root, ...)
		local node, count = root, select("#", ...)
		for i = 1, count do
			if not node then
				return nil
			end
			local name = select(i, ...)
			local child = node:FindFirstChild(name)
			if not child then
				local ok, res = pcall(function()
					return node:WaitForChild(name, 5)
				end)
				if not ok or not res then
					return nil
				end
				child = res
			end
			node = child
		end
		return node
	end

	local function sleep(seconds, check)
		local left = seconds
		while left > 0 and not Handle.Unloaded do
			if check and check() then
				return false
			end
			local step = left < 0.1 and left or 0.1
			task.wait(step)
			left = left - step
		end
		return not Handle.Unloaded
	end

	local function startLoop(spec)
		local name, isActive, intervalFn, fn = spec[1], spec[2], spec[3], spec[4]
		local generation = (Ctx.gen[name] or 0) + 1
		Ctx.gen[name] = generation
		task.spawn(function()
			while not Handle.Unloaded and Ctx.gen[name] == generation do
				local interval = 1
				if isActive() then
					local ok, err = pcall(function()
						interval = intervalFn() or 1
						fn()
					end)
					if not ok then
						Ctx.lastError = tostring(err)
					end
				end
				sleep(interval, function()
					return Ctx.gen[name] ~= generation
				end)
			end
		end)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		Ctx.loops[#Ctx.loops + 1] = {name, isActive, intervalFn, fn}
	end

	local function conv(v)
		if type(v) ~= "table" then
			return v
		end
		local out = {}
		for k, val in pairs(v) do
			if type(k) == "number" then
				k = tostring(k)
			end
			out[k] = conv(val)
		end
		return out
	end

	local function pack(...)
		local args, count = {}, select("#", ...)
		for i = 1, count do
			args[tostring(i)] = conv((select(i, ...)))
		end
		return args
	end

	local function fire(remote, name, isEvent, args)
		if isEvent then
			local ok, err = pcall(remote.FireServer, remote, name, true, args)
			if not ok then
				return false, tostring(err)
			end
			return true
		end
		local done, result, failure = false, nil, nil
		task.spawn(function()
			local ok, res = pcall(remote.InvokeServer, remote, name, args)
			done = true
			if ok then
				result = res
			else
				failure = res
			end
		end)
		local left = Const.InvokeTimeout
		while not done and left > 0 and not Handle.Unloaded do
			task.wait(0.1)
			left = left - 0.1
		end
		if not done then
			return false, "timeout"
		end
		if failure then
			return false, tostring(failure)
		end
		return true, result
	end

	local function getCharacter()
		local char = S.LP.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then
			return nil
		end
		return char, hum, root
	end

	local function isEnabled(name)
		if FarmState.blocks[name] then
			return false
		end
		local mod = Actions[name]
		return FarmState.flags[name] == true or (FarmState.flags.Master == true and mod ~= nil and mod.chain == true) or false
	end

	local function debounce(key, seconds)
		local now = os.clock()
		if (Ctx.debounce[key] or 0) + seconds <= now then
			Ctx.debounce[key] = now
			return true
		end
		return false
	end

	local function notifyOnce(key, title, content)
		if not Ctx.once[key] then
			Ctx.once[key] = true
			notify(title, content)
		end
	end

	local function original(inst, prop)
		local slot = Ctx.original[inst]
		if not slot then
			slot = {}
			Ctx.original[inst] = slot
		end
		if slot[prop] == nil then
			slot[prop] = inst[prop]
		end
		return slot[prop]
	end

	local function fmt(n)
		if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then
			return tostring(n)
		end
		local whole = math.floor(n)
		local text = tostring(whole):reverse():gsub("(%d%d%d)", "%1,"):reverse()
		if n ~= whole then
			text = text .. "." .. tostring(math.floor((n - whole) * 100 + 0.5)):sub(-2)
		end
		return text:gsub("^,", "")
	end

	local function clockText(seconds)
		if type(seconds) ~= "number" or seconds < 0 then
			return "0:00"
		end
		return tostring(math.floor(seconds / 60)) .. ":" .. string.format("%02d", math.floor(seconds % 60))
	end

	local function try(fn, default)
		local ok, res = pcall(fn)
		if ok then
			return res
		end
		return default
	end

	Data = {
		Tokens = {"power", "win", "reborn", "essence"},
		Leaderstats = {"\226\154\161Energy", "\240\159\143\134\239\184\143Wins"},
		ProjectConfig = {rank_len = 50, limit_pet_start_time = 1745397104, rank_update_cd = 600, merge_gold_per = 0.125, merge_rainbow_per = 0.125, group_reward_time = 57600, daily_box_time = 57600, daily_gacha_time = 28800, shop_free_time = 172800, rune_token_time = 60, accessory_time = 300, entry_weight = {0, 100, 30}, reborn_to_power_bonus = 0.1, reborn_need_base = 400, reborn_need_grow = 400, race_max_len = 600000, race_max_speed = 100000000, evolution = {[0] = 0, [1] = 0.5, [2] = 1}, pet_lv = {[0] = 0, [1] = 0.2, [2] = 0.5, [3] = 1}},
		Race = {MaxSpeed = 100000000, MaxLen = 600000, SyncInterval = 0.5, RewardGap = 0.06666666666666667, RoundSeconds = 180, JobSeconds = 45, Prop = {param1 = 5, param2 = 0.35, param3 = 10, param4 = 10, param5 = 20, start_speed_per = 0.1, add_speed_param = 1}},
		Reborn = {NeedBase = 400, NeedGrow = 400},
		Paths = {RaceFolder = "race", StageFolder = "stage", TreadmillFolder = "treadmill", BuildFolder = "Build", GachaFolder = "Gacha", RaceGui = "RaceProgressGui", InstanceManager = {"Hotpot", "Common", "Module", "InstanceManager"}, ClientHotpot = {"Hotpot", "Client", "ClientHotpot"}},
		Remotes = {Event = "RemoteEvent", Function = "RemoteFunction"},
		AnimCategories = {},
		Inferred = {JumpCadence = "RewardGap used as teleport cadence; server validation unknown, treated as enforced"}
	}

	Data.Race.JumpInterval = Data.Race.RewardGap
	Data.Race.JumpBudget = Data.Race.MaxSpeed * Data.Race.JumpInterval

	Data.RaceMaxSpeed = function(power)
		local p = Data.Race.Prop
		local base = math.max(power, 1)
		return p.param1 * math.exp(p.param2 * math.log(base, p.param3)) + math.log(base, p.param4) * p.param5
	end

	Data.RebornUnitPrice = function(reborn)
		return Data.Reborn.NeedBase + Data.Reborn.NeedGrow * (math.max(reborn, 1) - 1)
	end

	Schema = {
		train_start = {kind = "E", params = {"treadmillId:number"}, minInterval = 1, status = "verified"},
		train_stop = {kind = "E", params = {}, minInterval = 1, status = "verified"},
		join_stage = {kind = "F", params = {"stageId:number"}, minInterval = 1, status = "verified"},
		unlock_stage = {kind = "E", params = {"stageId:number"}, minInterval = 1, status = "verified"},
		reborn_as_lv = {kind = "E", params = {"level:number"}, minInterval = 1, status = "verified"},
		player_evolution = {kind = "F", params = {"bType:string"}, minInterval = 1, status = "verified"},
		get_daily_reward = {kind = "F", params = {"index:number"}, minInterval = 1, status = "verified"},
		get_online_reward = {kind = "F", params = {"index:number"}, minInterval = 1, status = "verified"},
		get_daily_box_reward = {kind = "F", params = {}, minInterval = 1, status = "verified"},
		get_group_reward = {kind = "F", params = {}, minInterval = 1, status = "verified"},
		get_likes_reward = {kind = "F", params = {}, minInterval = 1, status = "verified"},
		get_shop_free_reward = {kind = "F", params = {"id:number"}, minInterval = 1, status = "verified"},
		achievement_get_reward = {kind = "F", params = {"type:string", "index:number"}, minInterval = 2, status = "verified"},
		client_best_equip = {kind = "F", params = {"enabled:true"}, minInterval = 2, status = "verified"},
		client_compose_pets = {kind = "F", params = {}, minInterval = 1, status = "verified"},
		client_buy_mount_shop = {kind = "F", params = {"id:number"}, minInterval = 1, status = "verified"},
		player_equip_mount_shop = {kind = "E", params = {"id:number"}, minInterval = 1, status = "verified"},
		client_buy_decoration = {kind = "F", params = {"id:number"}, minInterval = 1, status = "verified"},
		player_equip_decoration = {kind = "E", params = {"id:number"}, minInterval = 1, status = "verified"},
		client_buy_trail_ = {kind = "F", params = {"id:number"}, minInterval = 1, status = "verified"},
		player_equip_trail_ = {kind = "E", params = {"id:number"}, minInterval = 1, status = "verified"},
		player_gacha_pet = {kind = "F", params = {"gachaId:number", "count:number", "petsList:table"}, minInterval = 3, status = "verified"}
	}

	local IM = nil
	pcall(function()
		local module = resolve(S.ReplicatedStorage, table.unpack(Data.Paths.InstanceManager))
		if module then
			IM = require(module)
		end
	end)

	local function find(inst)
		if not IM or not inst then
			return nil
		end
		local ok, res = pcall(IM.FindObject, IM, inst)
		if ok then
			return res
		end
		return nil
	end

	pcall(function()
		local module = resolve(S.ReplicatedStorage, table.unpack(Data.Paths.ClientHotpot))
		if module then
			CH = require(module)
		end
	end)

	local function gameCfg(key)
		if not CH then
			return nil
		end
		return try(function()
			return CH.config[key]
		end, nil)
	end

	local function gameText(key)
		if key == nil then
			return "unknown"
		end
		if not CH then
			return tostring(key)
		end
		local text = try(function()
			return CH:Translate(key)
		end, nil)
		return type(text) == "string" and text or tostring(key)
	end

	local function playerGui()
		local gui = S.LP:FindFirstChild("PlayerGui")
		if not gui then
			local ok, res = pcall(function()
				return S.LP:WaitForChild("PlayerGui", 5)
			end)
			if ok then
				gui = res
			end
		end
		return gui
	end

	local function maxKey(list)
		local best = 0
		for k in pairs(list or {}) do
			local n = tonumber(k) or 0
			if n > best then
				best = n
			end
		end
		return best
	end

	local function nextShop(comp, list, balance)
		if not comp or type(comp.data) ~= "table" or type(list) ~= "table" then
			return nil
		end
		local owned, equip, top = comp.data.list or {}, comp.data.equip, maxKey(comp.data.list)
		for i = 1, #list do
			local entry = list[i]
			if not owned[i] and entry and entry.b_type == "win" and type(entry.price) == "number" and entry.price <= balance and top < i then
				return {id = i, price = entry.price, name = gameText(entry.name), equip = equip, btype = entry.b_type}
			end
		end
		return nil
	end

	local function stageInfo(stc, tokenComp, propComp, now)
		local out = {}
		local stages = gameCfg("stage")
		if type(stages) ~= "table" or not stc then
			return out
		end
		local unlocked = stc.data and stc.data.unlock or {}
		local tokenNames = gameCfg("token") or {}
		for id, cfg in pairs(stages) do
			local cond = cfg.unlock_condition and cfg.unlock_condition[1] or nil
			local ok, balance, timeOk = not cond, 0, true
			if cfg.start_time and cfg.start_time < now or cfg.over_time and cfg.over_time < now then
				timeOk = false
			end
			if cond then
				if cond.type == "token" then
					balance = try(function()
						return tokenComp:Get(cond.id)
					end, 0)
				elseif cond.type == "prop" then
					balance = try(function()
						return propComp:GetValue(cond.id)
					end, 0)
				end
				ok = balance >= cond.num
			end
			local costName = "none"
			if cond then
				costName = cond.type == "token" and gameText(tokenNames[cond.id] and tokenNames[cond.id].name or cond.id) or tostring(cond.id)
			end
			out[id] = {unlocked = not cond or unlocked[id] == true, affordable = ok and timeOk, name = gameText(cfg.name), cost = cond and cond.num or 0, costName = costName}
		end
		return out
	end

	local function snapshot()
		local L = Live
		local player = find(S.LP)
		local ok, race, prc, stc, stage = pcall(function()
			local gameObj = find(S.Workspace)
			local rc = gameObj and gameObj.race_component
			local sc = player and player.stage_component
			return rc and rc.now_race, player and player.race_component, sc, sc and sc.now_stage
		end)
		if not ok then
			race, prc, stc, stage = nil, nil, nil, nil
		end
		L.player, L.race, L.prc, L.stc, L.stage = player, race, prc, stc, stage
		local model = race and race.main_inst or nil
		if not model then
			local folder = S.Workspace:FindFirstChild(Data.Paths.RaceFolder)
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					if child:IsA("Model") and child.PrimaryPart then
						model = child
					end
				end
			end
		end
		L.raceModel = model
		local cf = race and try(function()
			return race:GetCFrame()
		end, nil) or nil
		if not cf and model then
			cf = try(function()
				return model:GetPrimaryPartCFrame()
			end, nil) or model.PrimaryPart and model.PrimaryPart.CFrame or nil
		end
		L.raceCf = cf
		local maxDis = try(function()
			return race and race.max_dis or nil
		end, nil)
		if type(maxDis) ~= "number" and model and cf then
			maxDis = nil
			local steps = model:FindFirstChild("step")
			if steps then
				for _, stepModel in ipairs(steps:GetChildren()) do
					local z = try(function()
						return cf:PointToObjectSpace(stepModel:GetPivot().Position).Z
					end, 0)
					if z > (maxDis or 0) then
						maxDis = z
					end
				end
			end
		end
		L.raceMaxDis = type(maxDis) == "number" and maxDis > 0 and maxDis or nil
		local state = try(function()
			return race and race.state or nil
		end, nil)
		if state ~= "race" and state ~= "rest" then
			state = model and (model:FindFirstChild("gate") and "rest" or "race") or nil
		end
		L.raceState = state
		L.raceWait = try(function()
			return (race.wait_time or 0) - (S.Workspace:GetServerTimeNow() - race.time_mark)
		end, nil)
		local joined = try(function()
			return prc ~= nil and prc.joined_race ~= nil
		end, false)
		if not joined then
			local info = playerGui()
			info = info and info:FindFirstChild(Data.Paths.RaceGui)
			info = info and info:FindFirstChild("main")
			info = info and info:FindFirstChild("info")
			joined = info ~= nil and info.Visible == true
		end
		L.joined = joined
		L.raceLen = try(function()
			return prc.race_len or 0
		end, 0)
		L.raceStage = try(function()
			return race.stage_id
		end, nil)
		L.autoRace = try(function()
			return prc.auto_race == true
		end, false)
		L.gameAutoTrain = try(function()
			return player.train_component.auto == true
		end, false)
		L.stageId = try(function()
			return stc:GetNowStageId()
		end, nil)
		local stageCfg = L.stageId and (gameCfg("stage") or {})[L.stageId] or nil
		L.stageName = stageCfg and gameText(stageCfg.name) or nil
		L.nowTreadmill = try(function()
			local tm = player.train_component.__now_treadmill
			return tm and tm.cfg.id or nil
		end, nil)
		L.treadmills = {}
		try(function()
			for id, tm in pairs(stage.treadmill_component.treadmill_list) do
				local cfg = tm.cfg or {}
				if cfg.stage == nil or cfg.stage == L.stageId then
					L.treadmills[#L.treadmills + 1] = {id = tonumber(id) or id, stage = cfg.stage, power = cfg.power or 0, reborn = cfg.reborn or 0, reward = cfg.reward, obj = tm}
				end
			end
		end)
		table.sort(L.treadmills, function(a, b)
			return a.id < b.id
		end)
		local tokens = {}
		try(function()
			for _, key in ipairs(Data.Tokens) do
				tokens[key] = player.token_component.data.now[key] or 0
			end
		end)
		L.tokens = tokens
		local rebornComp = try(function()
			return player.reborn_component
		end, nil)
		L.rebornLv = try(function()
			return player.prop_component:GetValue("reborn_lv")
		end, 0)
		local times = gameCfg("reborn_times")
		local unit = try(function()
			return rebornComp:GetRebornUnitPrice()
		end, nil) or Data.RebornUnitPrice(tokens.reborn or 0)
		L.rebornUnit = unit
		L.rebornTarget, L.rebornCost = nil, nil
		if type(times) == "table" then
			local lv = math.min(L.rebornLv or 0, #times)
			local need = times[lv] and times[lv].reborn or nil
			if need then
				L.rebornTarget, L.rebornCost = lv, need * unit
			end
		end
		L.rebornAffordable = L.rebornCost ~= nil and L.rebornCost <= (tokens.power or 0)
		L.stages = try(function()
			return stageInfo(stc, player.token_component, player.prop_component, S.Workspace:GetServerTimeNow())
		end, {})
		L.evolutions = {}
		try(function()
			local comp = player.evolution_comp
			for kind in pairs(gameCfg("evolution_upgrade") or {}) do
				if comp:IsUpgrade(kind) == true then
					L.evolutions[#L.evolutions + 1] = kind
				end
			end
		end)
		local bagSig, bagCount = "", 0
		try(function()
			for i, pet in ipairs(player.pet_bag_comp.data.bag) do
				bagSig = bagSig .. i .. ":" .. tostring(pet.id) .. ":" .. tostring(pet.lv) .. ";"
				bagCount = bagCount + 1
			end
		end)
		L.bagSig, L.bagCount = bagSig, bagCount
		L.bagCap = try(function()
			return player.pet_bag_comp.bag_cpt or 0
		end, 0)
		L.daily, L.online = {}, {}
		try(function()
			for i, reward in ipairs(player.daily_reward_comp.data.reward_list) do
				if reward.unlock and not reward.normal then
					L.daily[#L.daily + 1] = i
				end
			end
		end)
		try(function()
			local comp = player.online_reward_comp
			local now = os.time()
			for i, cfg in ipairs(gameCfg("online_reward") or {}) do
				if not comp.get_list[i] and now >= (comp.start_time or 0) + (cfg.need_time or 0) then
					L.online[#L.online + 1] = i
				end
			end
		end)
		L.boxReady = try(function()
			local comp = player.daily_box_comp
			return S.Workspace:GetServerTimeNow() - (comp.save_time or 0) >= (comp.group_time or Data.ProjectConfig.daily_box_time)
		end, false)
		L.groupReady = try(function()
			local comp = player.group_reward_comp
			return comp:IsHopotGroup() and S.Workspace:GetServerTimeNow() - (comp.save_time or 0) >= (comp.group_time or Data.ProjectConfig.group_reward_time)
		end, false)
		L.likesReady = false
		try(function()
			local obj = stage.build_component.likes_obj
			local likes = gameCfg("likes")
			L.likesReady = obj ~= nil and obj.insts.reward_btn.Visible == true and obj:GetLikesId() <= #likes
		end)
		L.free = {}
		try(function()
			local comp = player.shop_free_component
			for i, cfg in ipairs(gameCfg("shop_free") or {}) do
				if not (comp.data.list[i] and comp.data.list[i].reward) and (i == 1 or comp.data.list[i - 1] and comp.data.list[i - 1].reward) then
					L.free[#L.free + 1] = {i, cfg.id}
				end
			end
		end)
		L.achievements = {}
		try(function()
			local comp = player.achievement_component
			local list = gameCfg("achievement_list") or {}
			for kind, entries in pairs(list) do
				local counter = comp.data.counter[kind] or 0
				for i, entry in ipairs(entries) do
					if counter >= entry.tag_num and not (comp.data.reward[kind] and comp.data.reward[kind][i]) then
						L.achievements[#L.achievements + 1] = {kind, i}
					end
				end
			end
		end)
		L.mount = try(function()
			return nextShop(player.mount_shop_comp, gameCfg("mount_shop"), tokens.win or 0)
		end, nil)
		L.decoration = try(function()
			return nextShop(player.decoration_comp, gameCfg("decoration"), tokens.win or 0)
		end, nil)
		L.trail = try(function()
			return nextShop(player.trail_comp, gameCfg("trail"), tokens.win or 0)
		end, nil)
		L.eggs = {}
		try(function()
			local eggs = gameCfg("eggs") or {}
			local ids = {}
			for id in pairs(eggs) do
				ids[#ids + 1] = tonumber(id) or id
			end
			table.sort(ids, function(a, b)
				return tostring(a) < tostring(b)
			end)
			for _, id in ipairs(ids) do
				L.eggs[#L.eggs + 1] = {id = id, price = eggs[id].price, name = gameText(eggs[id].name)}
			end
		end)
		L.eggBusy = try(function()
			return player.pet_gacha_comp.gacha_bool == true
		end, false)
		L.gameGachaAuto = try(function()
			return player.pet_gacha_comp.gacha_state == true
		end, false)
		L.gachaId = try(function()
			return player.pet_gacha_comp.gacha_id
		end, nil)
		L.bagRoom = try(function()
			return player.pet_gacha_comp.gacha_bool ~= true and #player.pet_bag_comp.data.bag + 1 <= (player.pet_bag_comp.bag_cpt or 0)
		end, false)
		L.store = player ~= nil
	end

	local function gateWait(name)
		local entry = Schema[name]
		return math.max(0, (Ctx.gate[name] or 0) + (entry and entry.minInterval or 1) - os.clock())
	end

	local function send(name, ...)
		if gateWait(name) > 0 then
			return false, "rate"
		end
		local entry = Schema[name]
		local remote = entry and (entry.kind == "E" and Remotes.Event or Remotes.Function) or nil
		if not entry or not remote then
			notifyOnce("missing_" .. name, "Remotes", "Remote for " .. name .. " is unavailable")
			return false, "missing"
		end
		Ctx.gate[name] = os.clock()
		return fire(remote, name, entry.kind == "E", pack(...))
	end

	local function sendWhenReady(name, check, ...)
		if not sleep(math.min(gateWait(name), Const.JobTimeout), check) then
			return false, "cancelled"
		end
		return send(name, ...)
	end

	local Move = {token = 0, held = 0, tween = nil, marker = nil, active = false}

	Move.charHeight = function(hum, root)
		local hip = hum.HipHeight
		if hum.RigType == Enum.HumanoidRigType.R6 then
			hip = 2
		end
		return hip + root.Size.Y / 2
	end

	Move.hideMarker = function()
		if Move.marker then
			Move.marker.Transparency = 1
		end
	end

	Move.showMarker = function(pos)
		if not FarmState.options.marker then
			return
		end
		local marker = Move.marker
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "BC_Destination"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Shape = Enum.PartType.Ball
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(255, 200, 0)
			marker.Size = Vector3.new(1, 1, 1)
			marker.Parent = S.Workspace
			Move.marker = marker
			onCleanup(function()
				pcall(marker.Destroy, marker)
			end)
		end
		marker.Position = pos + Vector3.new(0, 0.5, 0)
		marker.Transparency = 0
	end

	local function stopMove()
		Move.token = Move.token + 1
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
			Move.tween = nil
		end
		local char, hum, root = getCharacter()
		if hum and root then
			pcall(function()
				hum:Move(Vector3.zero, false)
				hum:MoveTo(root.Position)
			end)
		end
		Move.active = false
		Move.hideMarker()
	end
	onCleanup(stopMove)

	Move.tweenTo = function(hum, root, target, check)
		if Move.tween then
			pcall(function()
				Move.tween:Cancel()
				Move.tween:Destroy()
			end)
		end
		local tween, lastSpeed, elapsed = nil, hum.WalkSpeed, 0
		local function speed()
			local ws = hum.WalkSpeed
			if ws ~= ws or ws < 1 then
				ws = 1
			end
			return ws * FarmState.options.tweenMult
		end
		local function make()
			local left = (root.Position - target).Magnitude
			if left < 0.5 then
				return false
			end
			tween = S.TweenService:Create(root, TweenInfo.new(left / speed(), Enum.EasingStyle.Linear), {CFrame = CFrame.new(target) * root.CFrame.Rotation})
			Move.tween = tween
			tween:Play()
			lastSpeed = hum.WalkSpeed
			return true
		end
		if not make() then
			return true
		end
		while true do
			if Handle.Unloaded or check() or Move.token ~= Move.held then
				pcall(function()
					tween:Cancel()
					tween:Destroy()
				end)
				if Move.tween == tween then
					Move.tween = nil
				end
				return false, "cancelled"
			end
			if tween.PlaybackState ~= Enum.PlaybackState.Playing then
				if Move.tween == tween then
					Move.tween = nil
				end
				return true
			end
			task.wait(0.1)
			elapsed = elapsed + 0.1
			if elapsed >= 1 and hum.WalkSpeed ~= lastSpeed then
				elapsed = 0
				pcall(function()
					tween:Cancel()
					tween:Destroy()
				end)
				if not make() then
					return true
				end
			end
		end
	end

	Move.walkTo = function(hum, root, target, pos, check)
		local points = {{pos = target, jump = false}}
		if FarmState.options.pathfinding then
			local path = S.PathfindingService:CreatePath({AgentRadius = 3, AgentHeight = 6, AgentCanJump = true})
			local ok = pcall(path.ComputeAsync, path, root.Position, pos)
			local waypoints = ok and path:GetWaypoints() or nil
			if waypoints and #waypoints > 0 then
				points = {}
				for i = 2, #waypoints do
					local wp = waypoints[i]
					points[#points + 1] = {pos = wp.Position, jump = wp.Action == Enum.PathWaypointAction.Jump}
				end
			end
		end
		local arrival, timeout, startAt = FarmState.options.arrival, FarmState.options.moveTimeout, os.clock()
		for _, wp in ipairs(points) do
			local reached, issued = false, -1
			local conn = track(hum.MoveToFinished:Connect(function()
				reached = true
			end))
			while not reached and (root.Position - wp.pos).Magnitude > arrival do
				if Handle.Unloaded or check() then
					conn:Disconnect()
					return false, "cancelled"
				end
				if os.clock() - startAt > timeout then
					conn:Disconnect()
					local ok, reason = Move.tweenTo(hum, root, target, check)
					if ok then
						return true, nil, true
					end
					return ok, reason
				end
				if os.clock() - issued >= 1.5 then
					pcall(hum.MoveTo, hum, wp.pos)
					if wp.jump then
						hum.Jump = true
					end
					issued = os.clock()
				end
				task.wait(0.1)
			end
			conn:Disconnect()
		end
		return true
	end

	local function moveTo(pos, options)
		options = options or {}
		local char, hum, root = getCharacter()
		if not char then
			return false, "dead"
		end
		local check = options.check or function()
			return false
		end
		local held = Move.token + 1
		Move.token, Move.held = held, held
		local function aborted()
			return Handle.Unloaded or check() or Move.token ~= held
		end
		local method = options.method or FarmState.options.method
		local target = pos + Vector3.new(0, Move.charHeight(hum, root), 0)
		local ok, reason, waited = false, "cancelled", nil
		Move.active = true
		if options.marker then
			Move.showMarker(pos)
		end
		if method == "Teleport" then
			root.CFrame = CFrame.new(target) * (options.rotation or root.CFrame.Rotation)
			ok = true
		elseif method == "Tween" then
			ok, reason = Move.tweenTo(hum, root, target, aborted)
		else
			ok, reason, waited = Move.walkTo(hum, root, target, pos, aborted)
		end
		Move.active = false
		Move.hideMarker()
		if ok and not aborted() then
			if not waited then
				sleep(options.delay or Const.PostMoveDelay, aborted)
			end
			return true, nil, true
		end
		return ok, reason
	end

	local Seq = {queue = {}, running = nil, nextAt = 0}
	Ctx.seq = Seq

	local function jobKey(owner, target)
		local mod = Actions[owner]
		if mod and mod.keyOf then
			return mod.keyOf(target)
		end
		return tostring(target)
	end

	local function isQueued(owner, target)
		local key = jobKey(owner, target)
		local job = Seq.running
		if job and job.owner == owner and job.key == key then
			return true
		end
		for i = 1, #Seq.queue do
			local q = Seq.queue[i]
			if q.owner == owner and q.key == key then
				return true
			end
		end
		return false
	end

	local function submit(owner, target, priority, run, manual)
		if Handle.Unloaded then
			return
		end
		if manual then
			for i = #Seq.queue, 1, -1 do
				if Seq.queue[i].manual then
					table.remove(Seq.queue, i)
				end
			end
			local job = Seq.running
			if job and not job.manual and not job.requeued then
				job.preempt = true
				job.requeued = true
			end
		end
		if isQueued(owner, target) then
			return
		end
		Seq.queue[#Seq.queue + 1] = {owner = owner, target = target, key = jobKey(owner, target), priority = priority, run = run, manual = manual, queuedAt = os.clock()}
	end

	local function finishAction(owner, ok, reason)
		local att = Ctx.attempts[owner] or 0
		if ok then
			Ctx.attempts[owner] = 0
		elseif reason and reason ~= "cancelled" and reason ~= "dead" and reason ~= "rate" then
			att = att + 1
			Ctx.attempts[owner] = att
			if att >= Const.MaxStepAttempts then
				FarmState.blocks[owner] = true
				notify(owner, "Paused after " .. att .. (att == 1 and " failed attempt" or " failed attempts") .. ": " .. tostring(reason) .. ". Toggle off and on to retry.")
			end
		end
		FarmState.action = "Idle"
	end

	local function runJob(job)
		local char, hum, root = getCharacter()
		local ok, reason, waited = false, "dead", nil
		local function abort()
			return Handle.Unloaded or job.preempt == true or (not job.manual and not isEnabled(job.owner))
		end
		job.abort = abort
		if root then
			local conn = hum.Died:Connect(function()
				job.preempt = true
			end)
			local okRun, a, b, c = pcall(job.run, char, hum, root, job.target, abort)
			conn:Disconnect()
			if okRun then
				ok, reason, waited = a == true, b, c
			else
				reason = tostring(a)
				Ctx.lastError = reason
			end
			if S.LP.Character ~= char then
				job.preempt = true
			end
		end
		if job.requeued and not job.manual and not job.onceMore and not job.timedOut then
			job.onceMore = true
			job.preempt, job.requeued = false, false
			Seq.queue[#Seq.queue + 1] = job
			Seq.running = nil
			return
		end
		Seq.running = nil
		Seq.nextAt = os.clock() + (waited and 0 or Const.ActionDelay)
		if not job.manual then
			finishAction(job.owner, ok, reason)
		end
	end


	local ShopCtx = {last = {}}
	local Chain = {"AutoWin", "AutoTrain", "AutoEvolution", "AutoRebirth", "AutoGacha"}
	local ShopSpecs = {{"AutoBuyMounts", "mount", "client_buy_mount_shop", "player_equip_mount_shop"}, {"AutoBuyDecorations", "decoration", "client_buy_decoration", "player_equip_decoration"}, {"AutoBuyTrails", "trail", "client_buy_trail_", "player_equip_trail_"}}
	local Stats, Power, Click, UIf, Lines, Build = {folder = nil, dirty = true, tick = 0, conns = {}}, {queue = {}, active = {}, count = 0}, {}, {}, {}, {}

	Actions.AutoUnlockStages = {name = "AutoUnlockStages", chain = true, remoteOnly = true}
	Actions.AutoClaimFree = {name = "AutoClaimFree", chain = false, remoteOnly = true}
	Actions.AutoBestEquip = {name = "AutoBestEquip", chain = false, remoteOnly = true}
	for i = 1, #ShopSpecs do
		Actions[ShopSpecs[i][1]] = {name = ShopSpecs[i][1], chain = true, remoteOnly = true}
	end

	local function energyValue()
		local folder = S.LP:FindFirstChild("leaderstats")
		local stat = folder and folder:FindFirstChild(Data.Leaderstats[1])
		return stat and stat.Value or nil
	end

	local function stopTraining()
		local ok, reason = send("train_stop")
		Tread.stopPending = reason == "rate"
		Tread.started = false
		Tread.id = nil
		if ok then
			FarmState.status = "Training stopped"
		end
	end

	local function pickBestTreadmill()
		local power, reborn, best = Live.tokens.power or 0, Live.tokens.reborn or 0, nil
		for _, tm in ipairs(Live.treadmills) do
			if (power >= tm.power or reborn >= tm.reborn) and (best == nil or tm.id > best.id) then
				best = tm
			end
		end
		return best
	end

	Live.raceEnterPos = function()
		local race = Live.race
		local inst = race and race.enter and race.enter.main_inst or nil
		local model = Live.raceModel
		inst = inst or (model and model:FindFirstChild("enter")) or nil
		if not inst then
			return nil
		end
		local pos = race.enter and try(function()
			return race.enter:GetMovePosition()
		end, nil) or nil
		if pos then
			return pos
		end
		local rootPart = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
		if rootPart then
			return rootPart.Position + rootPart.Size * Vector3.new(0, 0.5, 0)
		end
		local collide = inst:FindFirstChild("collide")
		return collide and collide.Position or nil
	end

	Actions.AutoWin = {name = "AutoWin", priority = 40, chain = true, moves = true}
	Actions.AutoWin.keyOf = function(target)
		return target
	end
	function Actions.AutoWin.canRun()
		if not Live.race or Live.raceState ~= "race" then
			return nil
		end
		if not getCharacter() then
			return nil
		end
		if Live.joined then
			return "lap"
		end
		if not Live.raceCf then
			notifyOnce("raceCf", "Auto Win", "Unverified: race start not found")
			return nil
		end
		local info = Live.stages[Live.raceStage]
		if info and not info.unlocked then
			notifyOnce("raceStage", "Auto Win", "The race stage " .. tostring(Live.raceStage) .. " is locked")
			return nil
		end
		return "join"
	end

	function Actions.AutoWin.run(char, hum, root, target, abort)
		if not Live.race or Live.raceState ~= "race" then
			return false, "cancelled"
		end
		if not Live.joined then
			if Tread.started or Tread.stopPending then
				stopTraining()
			end
			if Live.gameAutoTrain and Live.player then
				if try(function()
					Live.player.train_component:SetAutoEnable(false)
				end, false) ~= false then
					Tread.savedAutoTrain = true
				end
			end
			local stageId = Live.raceStage
			if stageId and Live.stageId and stageId ~= Live.stageId then
				local ok, res = sendWhenReady("join_stage", abort, stageId)
				if not ok then
					return false, res
				end
				if not res then
					return false, "join_stage refused"
				end
				local untilT = os.clock() + 8
				while not abort() and os.clock() < untilT do
					snapshot()
					if Live.stageId == stageId then
						break
					end
					sleep(0.25, abort)
				end
				if Live.stageId ~= stageId then
					return false, "stage unchanged"
				end
			end
			local pos = Live.raceEnterPos()
			if not pos then
				return false, "enter pad missing"
			end
			local ok, reason = moveTo(pos, {method = "Teleport", check = abort})
			if not ok then
				return false, reason
			end
			local untilT = os.clock() + 8
			while not abort() and os.clock() < untilT do
				snapshot()
				if Live.joined then
					break
				end
				sleep(0.25, abort)
			end
			if not Live.joined then
				if abort() or Live.raceState ~= "race" then
					return false, "cancelled"
				end
				return false, "race not joined"
			end
		end
		FarmState.action = "Racing"
		local cf, len = Live.raceCf, Live.raceMaxDis
		if not cf or not len then
			return false, "track missing"
		end
		local startAt, snapAt = os.clock(), os.clock()
		local budget, laps = Data.Race.JumpBudget, 0
		while not abort() and os.clock() - startAt < Data.Race.JobSeconds do
			if not sleep(Data.Race.JumpInterval, abort) then
				break
			end
			local now = os.clock()
			local prc, race = Live.prc, Live.race
			if not prc or prc.joined_race == nil or not race or race.state ~= "race" then
				break
			end
			Ctx.carry = Ctx.carry + budget
			local count = math.floor(Ctx.carry / len)
			if count > 0 then
				Ctx.carry = Ctx.carry - count * len
				local z = cf:PointToObjectSpace(root.Position).Z
				local ok, reason = moveTo((cf * CFrame.new(0, 0, z + len * count)).Position, {method = "Teleport", check = abort, delay = 0})
				if not ok then
					break
				end
				Ctx.jumps, Ctx.laps = Ctx.jumps + 1, Ctx.laps + count
				laps = laps + count
			end
			if now - snapAt >= Data.Race.SyncInterval then
				snapAt = now
				snapshot()
				if not Live.joined or Live.raceState ~= "race" then
					break
				end
			end
		end
		return true, nil, laps
	end

	Actions.AutoTrain = {name = "AutoTrain", priority = 35, chain = true, moves = true}
	Actions.AutoTrain.keyOf = function(target)
		return target.id
	end
	function Actions.AutoTrain.canRun()
		if not Live.store then
			notifyOnce("store", "Auto Train", "Unverified: game store not readable")
			return nil
		end
		if not getCharacter() or #Live.treadmills == 0 then
			return nil
		end
		if Live.joined or Live.nowTreadmill ~= nil or Live.gameAutoTrain then
			return nil
		end
		if isEnabled("AutoWin") and Live.raceState == "race" then
			return nil
		end
		if Live.autoRace then
			notifyOnce("gameAutoRace", "Auto Train", "The game Auto Race is on; turn it off to train")
			return nil
		end
		local best = pickBestTreadmill()
		if not best or (Tread.started and best.id == Tread.id) then
			return nil
		end
		return best
	end

	function Actions.AutoTrain.run(char, hum, root, target, abort)
		if not target.obj or Live.joined then
			return false, "cancelled"
		end
		if Tread.started then
			stopTraining()
		end
		local att = target.obj.character_att or target.obj.main_inst:FindFirstChild("character")
		local cf = att and try(function()
			return att.WorldCFrame
		end, nil)
		if not cf then
			return false, "treadmill attachment missing"
		end
		local before = Live.store and Live.tokens.power or energyValue()
		local ok, reason = moveTo(cf.Position, {method = "Teleport", check = abort, rotation = cf.Rotation})
		if not ok then
			return false, reason
		end
		local fired, res = sendWhenReady("train_start", abort, target.id)
		if not fired then
			return false, res
		end
		local untilT = os.clock() + 6
		while not abort() and os.clock() < untilT do
			sleep(0.5, abort)
			snapshot()
			local now = Live.store and Live.tokens.power or energyValue()
			if type(now) == "number" and type(before) == "number" then
				if now > before then
					Tread.started, Tread.id, Tread.pos = true, target.id, cf.Position
					return true, nil, true
				end
			elseif now ~= before then
				Tread.started, Tread.id, Tread.pos = true, target.id, cf.Position
				return true, nil, true
			end
		end
		return false, "energy did not rise"
	end

	Actions.AutoEvolution = {name = "AutoEvolution", priority = 30, chain = true, moves = false}
	Actions.AutoEvolution.keyOf = function(target)
		return target
	end
	function Actions.AutoEvolution.canRun()
		for _, kind in ipairs(Live.evolutions) do
			return kind
		end
		return nil
	end

	function Actions.AutoEvolution.run(char, hum, root, target, abort)
		local before = Live.tokens.essence or 0
		local ok, res = sendWhenReady("player_evolution", abort, target)
		if not ok then
			return false, res
		end
		local untilT = os.clock() + 6
		while not abort() and os.clock() < untilT do
			sleep(0.5, abort)
			snapshot()
			if (Live.tokens.essence or 0) < before then
				return true, nil, true
			end
		end
		return false, "essence did not change"
	end

	Actions.AutoRebirth = {name = "AutoRebirth", priority = 10, chain = true, moves = false}
	Actions.AutoRebirth.keyOf = function(target)
		return target
	end
	function Actions.AutoRebirth.canRun()
		if not Live.rebornTarget or not Live.rebornAffordable then
			return nil
		end
		return Live.rebornTarget
	end

	function Actions.AutoRebirth.run(char, hum, root, target, abort)
		if target ~= Live.rebornTarget or not Live.rebornAffordable then
			return false, "cancelled"
		end
		local before, lvBefore = Live.tokens.reborn or 0, Live.rebornLv or 0
		local ok, res = sendWhenReady("reborn_as_lv", abort, target)
		if not ok then
			return false, res
		end
		local untilT = os.clock() + 6
		while not abort() and os.clock() < untilT do
			sleep(0.5, abort)
			snapshot()
			if (Live.tokens.reborn or 0) > before or (Live.rebornLv or 0) > lvBefore then
				return true, nil, true
			end
		end
		return false, "reborn count did not rise"
	end

	Actions.AutoGacha = {name = "AutoGacha", priority = 25, chain = false, moves = true}
	Actions.AutoGacha.keyOf = function(target)
		return target.id
	end
	function Actions.AutoGacha.canRun()
		local id = FarmState.egg
		if id == nil or not Live.store or not getCharacter() or Live.joined then
			return nil
		end
		if Live.gameGachaAuto then
			notifyOnce("gameGachaAuto", "Auto Pet Gacha", "The game Auto Gacha is on; turn it off")
			return nil
		end
		if Live.eggBusy or not Live.bagRoom then
			return nil
		end
		for _, egg in ipairs(Live.eggs) do
			if egg.id == id then
				if type(egg.price) ~= "number" then
					notifyOnce("eggPrice", "Auto Pet Gacha", "Unverified: egg price not readable")
					return nil
				end
				if egg.price > (Live.tokens.win or 0) then
					return nil
				end
				return egg
			end
		end
		return nil
	end

	function Actions.AutoGacha.run(char, hum, root, target, abort)
		local comp = Live.player and Live.player.pet_gacha_comp
		if not comp then
			return false, "store missing"
		end
		local id = target.id
		if Live.gachaId ~= id then
			local model = Live.stage and Live.stage.main_inst and Live.stage.main_inst:FindFirstChild(Data.Paths.GachaFolder) or nil
			local pad = model and model:FindFirstChild(tostring(id)) or nil
			local part = pad and (pad.PrimaryPart or pad:FindFirstChildWhichIsA("BasePart")) or nil
			if not part then
				return false, "egg pad not in this stage"
			end
			local ok, reason = moveTo(part.Position, {method = "Teleport", check = abort})
			if not ok then
				return false, reason
			end
			local untilT = os.clock() + 6
			while not abort() and os.clock() < untilT do
				snapshot()
				if Live.gachaId == id then
					break
				end
				sleep(0.25, abort)
			end
			if Live.gachaId ~= id then
				return false, "egg pad not reached"
			end
		end
		local before = Live.bagSig
		Ctx.gate.player_gacha_pet = os.clock()
		local okRun, err = pcall(comp.GachaBtnEvent, comp, 1)
		if not okRun then
			return false, tostring(err)
		end
		local untilT = os.clock() + 15
		while not abort() and os.clock() < untilT do
			sleep(0.5, abort)
			snapshot()
			if Live.bagSig ~= before then
				return true, nil, true
			end
		end
		return false, "no pet added"
	end

	local function manualRun(char, hum, root, target, abort)
		FarmState.action = "Moving"
		local ok, reason = moveTo(target, {check = abort, marker = true})
		FarmState.action = "Idle"
		return ok, reason
	end

	local yes = function()
		return true
	end

	setLoop("Sequencer", yes, function()
		return 0.2
	end, function()
		local job = Seq.running
		if job then
			local elapsed = os.clock() - job.startedAt
			if elapsed > Const.JobTimeout + 3 then
				job.preempt = true
				if job.thread then
					pcall(task.cancel, job.thread)
				end
				Seq.running = nil
				Seq.nextAt = os.clock() + Const.ActionDelay
				FarmState.action = "Idle"
			elseif elapsed > Const.JobTimeout then
				job.preempt = true
			end
			return
		end
		if os.clock() < Seq.nextAt or #Seq.queue == 0 then
			return
		end
		table.sort(Seq.queue, function(a, b)
			if a.priority ~= b.priority then
				return a.priority > b.priority
			end
			return a.queuedAt < b.queuedAt
		end)
		local nextJob = table.remove(Seq.queue, 1)
		if not nextJob.manual and not isEnabled(nextJob.owner) then
			return
		end
		nextJob.startedAt = os.clock()
		Seq.running = nextJob
		local thread = task.spawn(runJob, nextJob)
		if type(thread) == "userdata" then
			nextJob.thread = thread
		end
	end)

	setLoop("Orchestrator", yes, function()
		return 0.3
	end, function()
		snapshot()
		local count = #Chain
		for k = 1, count do
			local idx = ((Ctx.rr + k - 1) % count) + 1
			local mod = Actions[Chain[idx]]
			if isEnabled(mod.name) then
				local target = try(mod.canRun, nil)
				if target ~= nil and not isQueued(mod.name, target) then
					submit(mod.name, target, mod.priority, mod.run, false)
					Ctx.rr = idx
					break
				end
			end
		end
	end)

	setLoop("FreeRewards", function()
		return isEnabled("AutoClaimFree")
	end, function()
		return 1 + math.random() * 0.5
	end, function()
		snapshot()
		if #Live.daily > 0 then
			send("get_daily_reward", Live.daily[1])
			return
		end
		if #Live.online > 0 then
			send("get_online_reward", Live.online[1])
			return
		end
		if Live.boxReady then
			send("get_daily_box_reward")
			return
		end
		if Live.groupReady then
			send("get_group_reward")
			return
		end
		if Live.likesReady then
			send("get_likes_reward")
			return
		end
		if #Live.free > 0 then
			send("get_shop_free_reward", Live.free[1][2])
			return
		end
		if #Live.achievements > 0 then
			local item = Live.achievements[1]
			send("achievement_get_reward", item[1], item[2])
		end
	end)

	setLoop("UnlockStages", function()
		return isEnabled("AutoUnlockStages")
	end, function()
		return 1.5
	end, function()
		snapshot()
		local target = nil
		for id, info in pairs(Live.stages) do
			if not info.unlocked and info.affordable and info.cost > 0 and (not target or tonumber(id) < tonumber(target)) then
				target = id
			end
		end
		if target then
			send("unlock_stage", target)
		end
	end)

	setLoop("BestEquip", function()
		return isEnabled("AutoBestEquip")
	end, function()
		return 2
	end, function()
		snapshot()
		if Live.bagCount > 0 and Live.bagSig ~= Ctx.lastBagSig then
			local ok = send("client_best_equip", true)
			if ok then
				Ctx.lastBagSig = Live.bagSig
			end
		end
	end)

	setLoop("Shops", function()
		return isEnabled("AutoBuyMounts") or isEnabled("AutoBuyDecorations") or isEnabled("AutoBuyTrails")
	end, function()
		return 2
	end, function()
		snapshot()
		for i = 1, #ShopSpecs do
			local spec = ShopSpecs[i]
			local item = Live[spec[2]]
			if isEnabled(spec[1]) and item and item.id ~= ShopCtx.last[spec[2]] then
				local ok, res = send(spec[3], item.id)
				if ok and res then
					ShopCtx.last[spec[2]] = item.id
					if item.equip == nil or item.equip <= 0 or item.id > item.equip then
						send(spec[4], item.id)
					end
					return
				end
				if not ok and res ~= "rate" then
					ShopCtx.last[spec[2]] = item.id
				end
				return
			end
		end
	end)

	setLoop("StatusRefresh", yes, function()
		return 0.5
	end, function()
		snapshot()
		local char, hum, root = getCharacter()
		if Tread.started and (not isEnabled("AutoTrain") or not root or (Tread.pos and (root.Position - Tread.pos).Magnitude > 12)) then
			stopTraining()
		end
		if Tread.stopPending then
			if send("train_stop") then
				Tread.stopPending = false
			end
		end
		if Tread.savedAutoTrain and not Live.joined and Live.raceState ~= "race" and Live.player then
			pcall(function()
				Live.player.train_component:SetAutoEnable(true)
			end)
			Tread.savedAutoTrain = nil
		end
		for name, rebuild in pairs(Ctx.statusFns) do
			pcall(rebuild)
		end
		Build.refreshEntities()
	end)


	Stats.statList = function()
		local lines, names = {}, {}
		local folder = Stats.folder
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("ValueBase") then
					names[#names + 1] = child.Name
				end
			end
		end
		table.sort(names)
		for _, name in ipairs(names) do
			local stat = folder:FindFirstChild(name)
			local value = stat and stat.Value or ""
			if type(value) == "number" then
				value = fmt(value)
			elseif type(value) == "string" and tonumber(value) then
				value = fmt(tonumber(value))
			else
				value = tostring(value)
			end
			lines[#lines + 1] = {Name = name, Value = value, Type = "text"}
		end
		if #lines == 0 then
			lines[1] = {Name = "leaderstats", Value = "No data", Type = "text"}
		end
		return lines
	end

	Stats.attributeList = function()
		local lines, names = {}, {}
		local attrs = S.LP:GetAttributes()
		for key in pairs(attrs) do
			names[#names + 1] = key
		end
		table.sort(names)
		for _, key in ipairs(names) do
			local value = attrs[key]
			if type(value) == "table" then
				value = "table"
			elseif typeof(value) == "Instance" then
				value = typeof(value)
			elseif type(value) == "number" then
				value = fmt(value)
			else
				value = tostring(value)
			end
			lines[#lines + 1] = {Name = key, Value = value, Type = "text"}
		end
		if #lines == 0 then
			lines[1] = {Name = "attributes", Value = "No data", Type = "text"}
		end
		return lines
	end

	Stats.watchStats = function()
		local conns = Stats.conns or {}
		for i = 1, #conns do
			pcall(function()
				conns[i]:Disconnect()
			end)
		end
		conns = {}
		local folder = S.LP:FindFirstChild("leaderstats")
		Stats.folder = folder
		if folder then
			local function watchChild(child)
				if child:IsA("ValueBase") then
					conns[#conns + 1] = track(child.Changed:Connect(function()
						Stats.dirty = true
					end))
				end
			end
			for _, child in ipairs(folder:GetChildren()) do
				watchChild(child)
			end
			conns[#conns + 1] = track(folder.ChildAdded:Connect(watchChild))
			conns[#conns + 1] = track(folder.ChildRemoved:Connect(function()
				Stats.dirty = true
			end))
		end
		Stats.conns = conns
		Stats.dirty = true
	end

	setLoop("StatisticsRefresh", yes, function()
		return 0.75
	end, function()
		Stats.tick = Stats.tick + 1
		if Stats.tick % 5 == 0 then
			Stats.dirty = true
		end
		if not Stats.dirty then
			return
		end
		Stats.dirty = false
		local ui = Ctx.ui.paras
		if ui.Leaderstats then
			pcall(function()
				ui.Leaderstats:SetContent(Stats.statList())
			end)
		end
		if ui.PlayerAttributes then
			pcall(function()
				ui.PlayerAttributes:SetContent(Stats.attributeList())
			end)
		end
	end)



	Power.powerOn = function(key)
		return FarmState.PowerSaver[key] == true or (FarmState.PowerSaver.Master == true and key ~= "Pause3D")
	end

	Power.powerQueue = function(inst, kind)
		Power.queue[#Power.queue + 1] = {inst = inst, kind = kind}
	end

	Power.sweepParticles = function()
		local char = S.LP.Character
		for _, desc in ipairs(S.Workspace:GetDescendants()) do
			if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles") then
				if not char or not desc:IsDescendantOf(char) then
					Power.powerQueue(desc, "Particles")
				end
			end
		end
	end

	Power.sweepPostEffects = function()
		for _, desc in ipairs(S.Lighting:GetDescendants()) do
			if desc:IsA("PostEffect") then
				Power.powerQueue(desc, "PostEffects")
			end
		end
		local camera = S.Workspace.CurrentCamera
		if camera then
			for _, desc in ipairs(camera:GetDescendants()) do
				if desc:IsA("PostEffect") then
					Power.powerQueue(desc, "PostEffects")
				end
			end
		end
		Power.powerQueue(S.Lighting, "GlobalShadows")
	end

	Power.sweepTracks = function()
		for _, plr in ipairs(S.Players:GetPlayers()) do
			if plr ~= S.LP and plr.Character then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local tracks = hum and try(function()
					return hum:GetPlayingAnimationTracks()
				end, {}) or {}
				for _, tr in ipairs(tracks) do
					Power.powerQueue(tr, "FreezePlayers")
				end
			end
		end
	end

	Power.apply = function(item)
		local inst, kind = item.inst, item.kind
		if inst == nil then
			return
		end
		if kind == "Particles" or kind == "PostEffects" then
			if Power.powerOn(kind) then
				local slot = Ctx.original[inst]
				if not slot then
					slot = {}
					Ctx.original[inst] = slot
				end
				if slot.Enabled == nil then
					slot.Enabled = inst.Enabled ~= false
				end
				inst.Enabled = false
				Power.count = Power.count + 1
			else
				local slot = Ctx.original[inst]
				if slot and slot.Enabled ~= nil then
					inst.Enabled = slot.Enabled
					slot.Enabled = nil
				end
			end
		elseif kind == "GlobalShadows" then
			if Power.powerOn("PostEffects") then
				if Ctx.scalar.GlobalShadows == nil then
					Ctx.scalar.GlobalShadows = S.Lighting.GlobalShadows
				end
				S.Lighting.GlobalShadows = false
			elseif Ctx.scalar.GlobalShadows ~= nil then
				S.Lighting.GlobalShadows = Ctx.scalar.GlobalShadows
				Ctx.scalar.GlobalShadows = nil
			end
		elseif kind == "FreezePlayers" then
			if Power.powerOn("FreezePlayers") then
				original(inst, "Speed")
				inst:AdjustSpeed(0)
			else
				local slot = Ctx.original[inst]
				if slot and slot.Speed ~= nil then
					pcall(function()
						inst:AdjustSpeed(slot.Speed)
					end)
					slot.Speed = nil
				end
			end
		elseif kind == "LowQuality" then
			if Ctx.scalar.Quality == nil then
				Ctx.scalar.Quality = try(function()
					return settings().Rendering.QualityLevel
				end, nil)
			end
			if Power.powerOn("LowQuality") then
				pcall(function()
					settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				end)
			elseif Ctx.scalar.Quality ~= nil then
				pcall(function()
					settings().Rendering.QualityLevel = Ctx.scalar.Quality
				end)
				Ctx.scalar.Quality = nil
			end
		elseif kind == "Pause3D" then
			if Ctx.scalar.Rendering == nil then
				Ctx.scalar.Rendering = true
			end
			if Power.powerOn("Pause3D") then
				pcall(function()
					S.RunService.Set3dRenderingEnabled(false)
				end)
			elseif Ctx.scalar.Rendering ~= nil then
				pcall(function()
					S.RunService.Set3dRenderingEnabled(true)
				end)
				Ctx.scalar.Rendering = nil
			end
		elseif kind == "FpsCap" then
			local choice = FarmState.PowerSaver.fps
			if Ctx.scalar.Fps == nil then
				pcall(function()
					Ctx.scalar.Fps = getfpscap()
				end)
			end
			pcall(function()
				if choice == "Default" then
					setfpscap(Ctx.scalar.Fps)
				else
					setfpscap(tonumber(choice))
				end
			end)
		end
	end

	Power.restoreAll = function()
		Power.queue = {}
		for inst, slot in pairs(Ctx.original) do
			for prop, value in pairs(slot) do
				pcall(function()
					if prop == "Speed" then
						inst:AdjustSpeed(value)
					else
						inst[prop] = value
					end
				end)
				slot[prop] = nil
			end
		end
		if Ctx.scalar.GlobalShadows ~= nil then
			S.Lighting.GlobalShadows = Ctx.scalar.GlobalShadows
			Ctx.scalar.GlobalShadows = nil
		end
		if Ctx.scalar.Quality ~= nil then
			pcall(function()
				settings().Rendering.QualityLevel = Ctx.scalar.Quality
			end)
			Ctx.scalar.Quality = nil
		end
		if Ctx.scalar.Rendering ~= nil then
			pcall(function()
				S.RunService.Set3dRenderingEnabled(true)
			end)
			Ctx.scalar.Rendering = nil
		end
		if Ctx.scalar.Fps ~= nil then
			pcall(function()
				setfpscap(Ctx.scalar.Fps)
			end)
			Ctx.scalar.Fps = nil
		end
	end
	onCleanup(Power.restoreAll)

	Power.powerSync = function()
		for _, key in ipairs({"Particles", "PostEffects", "LowQuality", "FreezePlayers", "Pause3D"}) do
			local on = Power.powerOn(key)
			if Power.active[key] ~= on then
				Power.active[key] = on
				if on then
					if key == "Particles" then
						Power.sweepParticles()
					elseif key == "PostEffects" then
						Power.sweepPostEffects()
					else
						Power.powerQueue(nil, key)
					end
				else
					Power.powerQueue(nil, key)
					if key == "Particles" or key == "PostEffects" then
						Power.sweepParticles()
						Power.sweepPostEffects()
					end
				end
			end
		end
	end


	setLoop("PowerSaver", yes, function()
		return #Power.queue > 0 and 0.1 or 0.75
	end, function()
		Power.powerSync()
		if Power.powerOn("FreezePlayers") then
			Power.sweepTracks()
		end
		local processed = 0
		while #Power.queue > 0 and processed < Const.PowerStepCap do
			local item = table.remove(Power.queue)
			pcall(Power.apply, item)
			processed = processed + 1
		end
		if not Power.powerOn("Particles") and not Power.powerOn("PostEffects") then
			Power.count = 0
		end
		local rebuild = Ctx.statusFns and Ctx.statusFns.Power or nil
		if rebuild then
			rebuild()
		end
	end)


	Click.clickRay = function(ray)
		if not FarmState.clickMove or Handle.Unloaded then
			return
		end
		if not getCharacter() then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {S.LP.Character}
		local hit = S.Workspace:Raycast(ray.Origin, ray.Direction.Unit * 1000, params)
		if not hit or hit.Material == Enum.Material.Air then
			if debounce("noDest", 3) then
				notify("Click Destination", "No valid destination")
			end
			return
		end
		submit("ManualClick", hit.Position, 60, manualRun, true)
	end


	Build.wire = function()
		task.spawn(function()
			local folder = S.LP:FindFirstChild("leaderstats")
			if not folder then
				local ok, res = pcall(function()
					return S.LP:WaitForChild("leaderstats", 10)
				end)
				if ok then
					folder = res
				end
			end
			if folder then
				Stats.watchStats()
			end
			track(S.LP.ChildAdded:Connect(function(child)
				if child.Name == "leaderstats" then
					Stats.watchStats()
				end
			end))
			track(S.LP.ChildRemoved:Connect(function(child)
				if child == Stats.folder then
					Stats.watchStats()
				end
			end))
			track(S.LP.AttributeChanged:Connect(function()
				Stats.dirty = true
			end))
		end)
		track(S.Workspace.DescendantAdded:Connect(function(desc)
			if Power.powerOn("Particles") and (desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Beam") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles")) then
				local char = S.LP.Character
				if not char or not desc:IsDescendantOf(char) then
					Power.powerQueue(desc, "Particles")
				end
			end
			if Power.powerOn("PostEffects") and desc:IsA("PostEffect") then
				Power.powerQueue(desc, "PostEffects")
			end
		end))

		track(S.UserInputService.InputBegan:Connect(function(input, processed)
			if processed or not FarmState.clickMove then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				local camera = S.Workspace.CurrentCamera
				local loc = S.UserInputService:GetMouseLocation()
				if camera then
					Click.clickRay(camera:ViewportPointToRay(loc.X, loc.Y))
				end
			end
		end))
		track(S.UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if processedByUI or not FarmState.clickMove then
				return
			end
			local camera = S.Workspace.CurrentCamera
			if camera then
				Click.clickRay(camera:ScreenPointToRay(position.X, position.Y))
			end
		end))
	end

	local function cancelManual()
		for i = #Seq.queue, 1, -1 do
			if Seq.queue[i].manual then
				table.remove(Seq.queue, i)
			end
		end
		local job = Seq.running
		if job and job.manual then
			job.preempt = true
		end
		stopMove()
	end

	UIf.addToggle = function(tab, name, flag, callback, desc)
		local obj = tab:CreateToggle({Name = name, Flag = "BC_" .. flag, CurrentValue = false, Callback = function(state)
			FarmState.flags[flag] = state
			if state then
				FarmState.blocks[flag] = nil
				Ctx.attempts[flag] = 0
				ShopCtx.last = {}
			end
			if callback then
				callback(state)
			end
		end, Description = desc})
		Ctx.ui.toggles[flag] = obj
		return obj
	end

	UIf.addPowerToggle = function(tab, name, key, desc, callback)
		local obj = tab:CreateToggle({Name = name, Flag = "BC_PS_" .. key, CurrentValue = false, Callback = function(state)
			FarmState.PowerSaver[key] = state
			if callback then
				callback(state)
			end
		end, Description = desc})
		Ctx.ui.toggles["PS_" .. key] = obj
		return obj
	end

	UIf.paragraph = function(tab, name, content, rebuild)
		local frame, titleLabel, contentLabel, controller = tab:CreateParagraph({Title = name, Content = {{Name = name, Value = content, Type = "text"}}, NoTranslate = true})
		Ctx.ui.paras[name] = controller
		if rebuild then
			Ctx.statusFns[name] = rebuild
		end
		return controller
	end

	UIf.setText = function(name, lines)
		local controller = Ctx.ui.paras[name]
		if not controller or Handle.Unloaded then
			return
		end
		local rows = {}
		for i = 1, #lines do
			rows[i] = {Name = lines[i][1], Value = lines[i][2], Type = "text"}
		end
		pcall(function()
			controller:SetContent(rows)
		end)
	end

	Lines.tokenLines = function()
		local lines = {}
		for _, key in ipairs(Data.Tokens) do
			lines[#lines + 1] = {key, fmt(Live.tokens[key] or 0)}
		end
		return lines
	end

	Lines.raceLines = function()
		local state = Live.raceState
		local round = state == nil and "unknown" or (state .. " " .. clockText(Live.raceWait) .. " left")
		return {{"Round", round}, {"Joined", Live.joined and "yes" or "no"}, {"Action", FarmState.action}, {"Track length", Live.raceMaxDis and fmt(Live.raceMaxDis) or "unknown"}, {"Distance", fmt(Live.raceLen or 0)}, {"Laps by Auto Win", fmt(Ctx.laps)}, {"Teleports", tostring(Ctx.jumps)}, {"Teleport delay", string.format("%.4f s (game reward pacing)", Data.Race.JumpInterval)}, {"Advance per teleport", fmt(Data.Race.JumpBudget) .. " (race_max_speed x delay)"}, {"Speed limit", fmt(Data.Race.MaxSpeed) .. " studs/s (race_max_speed)"}, {"Natural race speed", fmt(Data.RaceMaxSpeed(Live.tokens.power or 1))}}
	end

	Lines.trainLines = function()
		local best = pickBestTreadmill()
		local need = best and ("power " .. fmt(best.power) .. " or reborn " .. fmt(best.reborn)) or "none in this stage"
		return {{"Treadmill", best and (tostring(best.id) .. " (stage " .. tostring(best.stage) .. ")") or "none"}, {"Requires", need}, {"Training", Tread.started and ("yes on " .. tostring(Tread.id)) or "no"}, {"Stage", tostring(Live.stageName or Live.stageId)}, {"Game Auto Race", Live.autoRace and "on" or "off"}}
	end

	local function nextLockedStage()
		local nextStage, unlocked, total = nil, 0, 0
		for id, info in pairs(Live.stages) do
			total = total + 1
			if info.unlocked then
				unlocked = unlocked + 1
			elseif not nextStage or tonumber(id) < tonumber(nextStage.id) then
				nextStage = {id = id, info = info}
			end
		end
		return nextStage, unlocked, total
	end

	Lines.goalLines = function()
		local nextStage, unlocked, total = nextLockedStage()
		local reborn = Live.rebornTarget and ("ready at level " .. tostring(Live.rebornTarget) .. ": power " .. fmt(Live.rebornCost) .. (Live.rebornAffordable and " ready" or "")) or "no rebirth level unlocked (unit " .. fmt(Live.rebornUnit or 0) .. ")"
		return {{"Stage", tostring(Live.stageName or Live.stageId) .. " (" .. tostring(unlocked) .. "/" .. tostring(total) .. " unlocked)"}, {"Next stage", nextStage and (tostring(nextStage.id) .. " " .. tostring(nextStage.info.name) .. ": " .. fmt(nextStage.info.cost) .. " " .. tostring(nextStage.info.costName) .. (nextStage.info.affordable and " ready" or "")) or "none"}, {"Rebirth", reborn}, {"Evolution upgrades ready", tostring(#Live.evolutions)}, {"Power", fmt(Live.tokens.power or 0)}, {"Reborns", fmt(Live.tokens.reborn or 0)}}
	end

	Lines.shopLines = function()
		local function item(entry)
			return entry and (tostring(entry.id) .. " " .. tostring(entry.name) .. ": " .. fmt(entry.price) .. " wins") or "none affordable"
		end
		return {{"Wins", fmt(Live.tokens.win or 0)}, {"Next mount", item(Live.mount)}, {"Next decoration", item(Live.decoration)}, {"Next trail", item(Live.trail)}, {"Win bonus", fmt((try(function()
			return Live.player.prop_component:GetValue("win_bonus")
		end, 0) or 0) * 100) .. "%"}}
	end

	Lines.petLines = function()
		local egg = nil
		for _, entry in ipairs(Live.eggs) do
			if entry.id == FarmState.egg then
				egg = entry
			end
		end
		return {{"Bag", tostring(Live.bagCount) .. "/" .. tostring(Live.bagCap)}, {"Egg", egg and (tostring(egg.id) .. " " .. tostring(egg.name) .. ": " .. fmt(egg.price) .. " wins") or "none selected"}, {"Egg pad", Live.gachaId and tostring(Live.gachaId) or "none"}, {"Gacha", Live.eggBusy and "hatching" or "idle"}, {"Game Auto Gacha", Live.gameGachaAuto and "on" or "off"}, {"Auto Best Equip", FarmState.flags.AutoBestEquip and "on" or "off"}}
	end

	Lines.progressLines = function()
		return {{"Tutorial", "none in this game"}, {"Daily rewards ready", tostring(#Live.daily)}, {"Online rewards ready", tostring(#Live.online)}, {"Daily box", Live.boxReady and "ready" or "waiting"}, {"Group reward", Live.groupReady and "ready" or "not ready"}, {"Likes reward", Live.likesReady and "ready" or "not ready"}, {"Shop free gifts ready", tostring(#Live.free)}, {"Achievements ready", tostring(#Live.achievements)}, {"Auto Claim", FarmState.flags.AutoClaimFree and "on" or "off"}, {"Blocked", next(FarmState.blocks) and "a category is paused" or "none"}}
	end

	Lines.powerLines = function()
		local names = {}
		for _, key in ipairs({"Particles", "PostEffects", "LowQuality", "FreezePlayers", "Pause3D"}) do
			if Power.powerOn(key) then
				names[#names + 1] = key
			end
		end
		return {{"Active savers", #names > 0 and table.concat(names, ", ") or "none"}, {"Instances disabled", tostring(Power.count)}, {"FPS cap", FarmState.PowerSaver.fps}}
	end

	Build.buildStats = function(tab)
		Ctx.ui.paras.Leaderstats = UIf.paragraph(tab, "Leaderstats", "No data")
		Ctx.ui.paras.PlayerAttributes = UIf.paragraph(tab, "Player Attributes", "No data")
	end

	Build.buildRace = function(tab)
		tab:CreateSection({Name = "Race and Training"})
		UIf.addToggle(tab, "Auto Win (Race Teleport)", "AutoWin")
		UIf.addToggle(tab, "Auto Train", "AutoTrain")
		UIf.paragraph(tab, "Race Status", "Loading", function()
			UIf.setText("Race Status", Lines.raceLines())
		end)
		UIf.paragraph(tab, "Training Status", "Loading", function()
			UIf.setText("Training Status", Lines.trainLines())
		end)
	end

	Build.buildProgress = function(tab)
		tab:CreateSection({Name = "Progression"})
		UIf.addToggle(tab, "Auto Rebirth", "AutoRebirth")
		UIf.addToggle(tab, "Auto Evolution", "AutoEvolution")
		UIf.addToggle(tab, "Auto Unlock Stages", "AutoUnlockStages")
		UIf.addToggle(tab, "Auto Progress (Master)", "Master")
		UIf.paragraph(tab, "Next Goal", "Loading", function()
			UIf.setText("Next Goal", Lines.goalLines())
		end)
		UIf.paragraph(tab, "Tokens", "Loading", function()
			UIf.setText("Tokens", Lines.tokenLines())
		end)
	end

	Build.buildShops = function(tab)
		tab:CreateSection({Name = "Bonuses"})
		UIf.addToggle(tab, "Auto Buy Mounts", "AutoBuyMounts", nil, "Spends wins on mounts")
		UIf.addToggle(tab, "Auto Buy Decorations", "AutoBuyDecorations", nil, "Spends wins on decorations")
		UIf.addToggle(tab, "Auto Buy Trails", "AutoBuyTrails", nil, "Spends wins on trails")
		UIf.paragraph(tab, "Shop Status", "Loading", function()
			UIf.setText("Shop Status", Lines.shopLines())
		end)
	end

	Build.composePets = function()
		Gui:ConfirmationAction({Title = "Compose Pets", Message = "Merges three identical pets into one stronger pet. This cannot be undone.", ConfirmText = "Compose", CancelText = "Cancel", OnConfirm = function()
			local ok, res = send("client_compose_pets")
			if not ok then
				notify("Compose Pets", "Unverified: needs more data")
			elseif res == false then
				notify("Compose Pets", "The game refused the request")
			end
		end})
	end

	local function eggList()
		local names = {}
		for _, egg in ipairs(Live.eggs) do
			names[#names + 1] = tostring(egg.id)
		end
		return names
	end

	Build.buildPets = function(tab)
		UIf.addToggle(tab, "Auto Best Equip", "AutoBestEquip")
		UIf.addToggle(tab, "Auto Pet Gacha", "AutoGacha", nil, "Hatches the selected egg for wins")
		local drop = tab:CreateDropdown({Name = "Egg", Options = {"None"}, CurrentOption = "None", Flag = "BC_Egg", Callback = function(value)
			FarmState.egg = tonumber(value)
		end})
		Ctx.ui.drops.Egg = drop
		local btn = tab:CreateButton({Name = "Compose Pets", Interact = "Open", Callback = Build.composePets})
		Ctx.ui.buttons.Compose = btn
		UIf.paragraph(tab, "Pet Status", "Loading", function()
			UIf.setText("Pet Status", Lines.petLines())
		end)
	end

	local function entityList()
		local names = {}
		for _, tm in ipairs(Live.treadmills) do
			names[#names + 1] = tostring(tm.id)
		end
		return names
	end

	Build.refreshEntities = function()
		local drop = Ctx.ui.drops.Entity
		if drop then
			local list = entityList()
			local key = table.concat(list, ",")
			if key ~= Ctx.entityKey then
				Ctx.entityKey = key
				local current = drop.State()
				drop:Refresh(#list > 0 and list or {"None"}, true)
				local now = drop.State()
				FarmState.entity = table.find(list, now) and now or nil
			end
		end
		local eggs = Ctx.ui.drops.Egg
		if eggs then
			local list = eggList()
			local key = table.concat(list, ",")
			if key ~= Ctx.eggKey then
				Ctx.eggKey = key
				eggs:Refresh(#list > 0 and list or {"None"}, true)
				FarmState.egg = tonumber(eggs.State())
			end
		end
	end

	Build.moveToSelected = function()
		local id = FarmState.entity
		local target = nil
		for _, tm in ipairs(Live.treadmills) do
			if tostring(tm.id) == id then
				target = tm
			end
		end
		local att = target and target.obj and (target.obj.character_att or target.obj.main_inst:FindFirstChild("character")) or nil
		local cf = att and try(function()
			return att.WorldCFrame
		end, nil)
		if not cf then
			notify("Move To Selected", "Unverified: treadmill position not found")
			return
		end
		submit("MoveToSelected", cf.Position, 55, manualRun, true)
	end

	Build.buildTeleport = function(tab)
		tab:CreateSection({Name = "Movement"})
		local drop = tab:CreateDropdown({Name = "Movement Method", Options = {"Click ToMove", "Teleport", "Tween"}, CurrentOption = "Teleport", Flag = "BC_Method", Callback = function(value)
			FarmState.options.method = value
		end})
		Ctx.ui.drops.Method = drop
		FarmState.options.method = drop.State() or "Teleport"
		local click = tab:CreateToggle({Name = "Click Destination", CurrentValue = false, Callback = function(state)
			FarmState.clickMove = state
			if not state then
				cancelManual()
			end
		end})
		Ctx.ui.toggles.ClickDestination = click
		local marker = tab:CreateToggle({Name = "Show Destination Marker", Flag = "BC_Marker", CurrentValue = true, Callback = function(state)
			FarmState.options.marker = state
		end})
		FarmState.options.marker = marker.State() ~= false
		local path = tab:CreateToggle({Name = "Use Pathfinding", Flag = "BC_Pathfinding", CurrentValue = false, Callback = function(state)
			FarmState.options.pathfinding = state
		end})
		FarmState.options.pathfinding = path.State() == true
		local speed = tab:CreateSlider({Name = "Tween Speed Multiplier", Range = {0.25, 4}, Increment = 0.05, CurrentValue = 1, Suffix = "x", Flag = "BC_TweenSpeed", Callback = function(value)
			FarmState.options.tweenMult = value
		end})
		FarmState.options.tweenMult = speed:Get() or 1
		local arrival = tab:CreateSlider({Name = "Arrival Distance", Range = {1, 10}, Increment = 0.5, CurrentValue = 3, Suffix = " studs", Flag = "BC_Arrival", Callback = function(value)
			FarmState.options.arrival = value
		end})
		FarmState.options.arrival = arrival:Get() or 3
		local timeout = tab:CreateSlider({Name = "Move Timeout", Range = {5, 60}, Increment = 1, CurrentValue = 15, Suffix = " s", Flag = "BC_MoveTimeout", Callback = function(value)
			FarmState.options.moveTimeout = value
		end})
		FarmState.options.moveTimeout = timeout:Get() or 15
		local entity = tab:CreateDropdown({Name = "Treadmill", Options = {"None"}, CurrentOption = "None", Flag = "BC_Entity", Callback = function(value)
			FarmState.entity = value ~= "None" and value or nil
		end})
		Ctx.ui.drops.Entity = entity
		FarmState.entity = entity.State() ~= "None" and entity.State() or nil
		tab:CreateButton({Name = "Move To Selected", Interact = "Move", Callback = function()
			if debounce("moveSel", 1) then
				Build.moveToSelected()
			end
		end})
		tab:CreateButton({Name = "Cancel Movement", Interact = "Cancel", Callback = cancelManual})
	end

	Build.powerFps = function(tab)
		local obj = tab:CreateDropdown({Name = "FPS Cap", Options = {"Default", "60", "30", "20", "15"}, CurrentOption = "Default", Flag = "BC_PS_Fps", Callback = function(value)
			FarmState.PowerSaver.fps = value
			if value ~= "Default" and not (typeof(setfpscap) == "function" and typeof(getfpscap) == "function") then
				notifyOnce("fpscap", "Power Saver", "Executor lacks FPS cap")
			end
			Power.powerQueue(nil, "FpsCap")
		end})
		FarmState.PowerSaver.fps = obj.State() or "Default"
		return obj
	end

	Build.buildAnimations = function(tab)
		tab:CreateSection({Name = "Power Saver"})
		UIf.addPowerToggle(tab, "Battery Saver (All)", "Master")
		UIf.addPowerToggle(tab, "Disable Particles And Trails", "Particles")
		UIf.addPowerToggle(tab, "Disable Post Effects And Shadows", "PostEffects")
		UIf.addPowerToggle(tab, "Lowest Graphics Quality", "LowQuality")
		UIf.addPowerToggle(tab, "Freeze Other Players Animations", "FreezePlayers")
		local pause = UIf.addPowerToggle(tab, "Pause 3D Rendering", "Pause3D", "Blank screen, saves most power")
		if typeof(S.RunService.Set3dRenderingEnabled) ~= "function" then
			notifyOnce("pause3d", "Power Saver", "Executor lacks 3D pause")
			pcall(function()
				pause:Set(false)
			end)
		end
		Build.powerFps(tab)
		UIf.paragraph(tab, "Power Saver Status", "Loading", function()
			UIf.setText("Power Saver Status", Lines.powerLines())
		end)
		tab:CreateButton({Name = "Restore Animations", Interact = "Restore", Callback = function()
			for key, obj in pairs(Ctx.ui.toggles) do
				if key:sub(1, 3) == "PS_" then
					pcall(function()
						obj:Set(false)
					end)
				end
			end
			for _, key in ipairs(Data.AnimCategories) do
				local obj = Ctx.ui.toggles["Anim_" .. key]
				if obj then
					pcall(function()
						obj:Set(false)
					end)
				end
			end
			local fps = Ctx.ui.drops.Fps
			if fps then
				pcall(function()
					fps:Set("Default")
				end)
			end
			FarmState.PowerSaver.fps = "Default"
			Power.restoreAll()
			Power.powerQueue(nil, "FpsCap")
		end})
	end

	Build.stopAll = function()
		for key, obj in pairs(Ctx.ui.toggles) do
			if obj.Set and key:sub(1, 3) ~= "PS_" and key:sub(1, 5) ~= "Anim_" and key ~= "ClickDestination" then
				pcall(function()
					obj:Set(false)
				end)
			end
		end
		table.clear(FarmState.flags)
		table.clear(FarmState.blocks)
		table.clear(Ctx.attempts)
		ShopCtx.last = {}
		Seq.queue = {}
		local job = Seq.running
		if job and not job.manual then
			job.preempt = true
			job.timedOut = true
		end
		stopMove()
		if Tread.started or Tread.stopPending then
			stopTraining()
		end
	end

	Build.unloadNow = function()
		if debounce("unload", 1) then
			Handle.Unload()
		end
	end

	Build.buildUtils = function(tab)
		tab:CreateSection({Name = "Controls"})
		tab:CreateButton({Name = "Stop All Automation", Interact = "Stop", Callback = Build.stopAll})
		tab:CreateButton({Name = "Unload Framework", Interact = "Unload", Callback = Build.unloadNow})
	end

	Build.buildSkip = function(tab)
		local toggle = UIf.addToggle(tab, "Auto Claim Free Rewards", "AutoClaimFree")
		UIf.paragraph(tab, "Progress Status", "Loading", function()
			UIf.setText("Progress Status", Lines.progressLines())
		end)
		table.insert(Ctx.defaultOn, toggle)
	end

	local function setup()
		Ctx.statusFns = {}
		Ctx.defaultOn = {}
		Remotes.Event = resolve(S.ReplicatedStorage, Data.Remotes.Event)
		Remotes.Function = resolve(S.ReplicatedStorage, Data.Remotes.Function)
		local found, missing = 0, {}
		for name in pairs(Schema) do
			local entry = Schema[name]
			local remote = entry.kind == "E" and Remotes.Event or Remotes.Function
			if remote then
				found = found + 1
			else
				missing[#missing + 1] = name
			end
		end
		notify("Remotes", tostring(found) .. " remote links found" .. (#missing > 0 and (", missing: " .. table.concat(missing, ", ", 1, math.min(3, #missing))) or ""))
		local Builders = {{"Statistics", Build.buildStats}, {"Race and Training", Build.buildRace}, {"Rebirth and Progress", Build.buildProgress}, {"Shops and Bonuses", Build.buildShops}, {"Pets and Eggs", Build.buildPets}, {"Progress Skip", Build.buildSkip}, {"Teleport", Build.buildTeleport}, {"Animations", Build.buildAnimations}, {"Utils", Build.buildUtils}}
		for i = 1, #Builders do
			local built, err = pcall(function()
				local tab = Gui:CreateTab({Name = Builders[i][1]})
				if not tab then
					return
				end
				Handle.Tabs[Builders[i][1]] = tab
				if not Handle.Tab then
					Handle.Tab = tab
				end
				Builders[i][2](tab)
			end)
			if not built then
				notify("Framework", "Tab " .. Builders[i][1] .. " failed: " .. tostring(err))
			end
		end
		local tab = Handle.Tabs["Statistics"]
		if tab then
			pcall(function()
				Gui:SelectTab(tab)
			end)
		end
		for i = 1, #Ctx.defaultOn do
			pcall(function()
				Ctx.defaultOn[i]:Set(true)
			end)
		end
		Build.wire()
		for i = 1, #Ctx.loops do
			startLoop(Ctx.loops[i])
		end
		snapshot()
	end

	local ok, err = pcall(setup)
	if not ok then
		notify("Framework", "Setup failed: " .. tostring(err))
	end

	return Handle
end

return Framework
