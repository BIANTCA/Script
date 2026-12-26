local Tumblr = loadstring(game:HttpGet("https://pastebin.com/raw/2BGUWvbd"))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer

local env = getgenv and getgenv() or _G
env.VaultHubSession = (env.VaultHubSession or 0) + 1
local session = env.VaultHubSession
if env.VaultHubConnection then
	env.VaultHubConnection:Disconnect()
	env.VaultHubConnection = nil
end

local function alive()
	return env.VaultHubSession == session
end

local function loadModule(name)
	local ok, result = pcall(function()
		return require(ReplicatedStorage.Shared[name])
	end)
	return ok and result or nil
end

local UpgradeConfig = loadModule("UpgradeConfig")
local DungeonConfig = loadModule("DungeonConfig")
local DifficultyConfig = loadModule("DifficultyConfig")
local TrophyConfig = loadModule("TrophyConfig")

local Window = Tumblr:Init({
	Name = "Vault Hub",
	Subtitle = "Dungeon Rooms",
	FolderName = "TumblrConfigs",
	FileName = "Vault_" .. tostring(game.GameId) .. ".json"
})

local S = {
	Grab = false,
	Deposit = false,
	ReturnAfterDeposit = true,
	PreferRare = true,
	SkipLocked = true,
	GrabDelay = 0.2,
	GrabsPerSpot = 8,
	HeightAbove = 3,
	PressQ = false,
	QInterval = 5,
	Busy = false,
	BoostChoice = "Smart",
}

local runState = nil
local forceFull = false
local stall = 0

local function getRemote(name)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	return remotes and remotes:FindFirstChild(name)
end

local function shopAction(...)
	local remote = getRemote("ShopAction")
	if remote then
		remote:FireServer(...)
	end
end

local function notify(title, content)
	Tumblr:Notify({Title = title, Content = content, Duration = 3})
end

local function getHRP()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function moveTo(cframe)
	local hrp = getHRP()
	if hrp then
		hrp.CFrame = cframe
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
end

local function inRun()
	return runState ~= nil and runState.Active == true and not runState.Waiting
		and workspace:FindFirstChild("ActiveDungeons") ~= nil
end

local function getRuns()
	local folder = workspace:FindFirstChild("ActiveDungeons")
	return folder and folder:GetChildren() or {}
end

local function getBag()
	local slots = runState and runState.BagSlots or 0
	local cap = runState and runState.BagCap or 0
	return slots, cap
end

local function bagFull()
	local slots, cap = getBag()
	return cap > 0 and (slots >= cap or (forceFull and slots > 0))
end

local function getCash()
	return runState and runState.Cash or 0
end

local function getDifficulty()
	if not (DifficultyConfig and runState) then return nil end
	local ok, result = pcall(DifficultyConfig.Get, runState.Difficulty)
	return ok and result or nil
end

local function toolLevels(id)
	local levels = runState and runState.ToolLevels
	return levels and levels[id] or {}
end

local function toolStats(id)
	if not UpgradeConfig then
		return {Id = id, Cooldown = 0.25, Radius = 0, Max = 1, Reach = 12}
	end
	local base = UpgradeConfig.GetTool(id)
	local ok, stats = pcall(UpgradeConfig.ToolStats, base, toolLevels(base.Id))
	return ok and stats or base
end

local function currentTool()
	local stats = table.clone(toolStats(player:GetAttribute("Tool") or "Hands"))
	stats.Cooldown = stats.Cooldown * (runState and runState.ToolBoost or 1)
	return stats
end

local lockedBoxes, openBoxes, boxesAt = {}, {}, 0

local function refreshRoomBoxes()
	if os.clock() - boxesAt < 2 then return end
	boxesAt = os.clock()
	lockedBoxes, openBoxes = {}, {}
	local unlocked = runState and runState.Unlocked or {}
	for _, run in ipairs(getRuns()) do
		local rooms = run:FindFirstChild("Rooms")
		for _, room in ipairs(rooms and rooms:GetChildren() or {}) do
			if room:IsA("Model") then
				local cf, size = room:GetBoundingBox()
				table.insert(unlocked[room.Name] == false and lockedBoxes or openBoxes, {cf = cf, half = size / 2})
			end
		end
	end
end

local function insideAny(boxes, pos)
	for _, box in ipairs(boxes) do
		local p = box.cf:PointToObjectSpace(pos)
		if math.abs(p.X) <= box.half.X and math.abs(p.Y) <= box.half.Y and math.abs(p.Z) <= box.half.Z then
			return true
		end
	end
	return false
end

local function isLockedPosition(pos)
	refreshRoomBoxes()
	return insideAny(lockedBoxes, pos) and not insideAny(openBoxes, pos)
end

local weak = {__mode = "k"}
local sentAt = setmetatable({}, weak)
local attempts = setmetatable({}, weak)
local blockedUntil = setmetatable({}, weak)

local function positionOf(inst)
	if inst:IsA("Model") then
		return inst:GetPivot().Position
	elseif inst:IsA("BasePart") then
		return inst.Position
	end
	return nil
end

local function usable(inst)
	local now = os.clock()
	return inst.Parent ~= nil
		and now >= (blockedUntil[inst] or 0)
		and now - (sentAt[inst] or 0) >= 0.6
end

local function markSent(inst)
	sentAt[inst] = os.clock()
	attempts[inst] = (attempts[inst] or 0) + 1
	if attempts[inst] >= 3 then
		attempts[inst] = 0
		blockedUntil[inst] = os.clock() + 20
	end
end

local coinCache, coinCacheAt = {}, 0

local function getCoins()
	if os.clock() - coinCacheAt < 1.5 then
		return coinCache
	end
	local list = {}
	for _, run in ipairs(getRuns()) do
		local treasure = run:FindFirstChild("Treasure")
		if treasure then
			local before = #list
			for _, v in ipairs(treasure:GetChildren()) do
				if v:GetAttribute("CoinId") ~= nil then
					table.insert(list, v)
				end
			end
			if #list == before then
				for _, v in ipairs(treasure:GetDescendants()) do
					if v:GetAttribute("CoinId") ~= nil then
						table.insert(list, v)
					end
				end
			end
		end
	end
	coinCache, coinCacheAt = list, os.clock()
	return list
end

local function findAnchor(origin)
	local best, bestPos, bestScore = nil, nil, math.huge
	for _, coin in ipairs(getCoins()) do
		if usable(coin) then
			local pos = positionOf(coin)
			if pos then
				local score = (pos - origin).Magnitude
				if S.PreferRare and coin:GetAttribute("RareName") then
					score -= 100000
				end
				if score < bestScore and not (S.SkipLocked and isLockedPosition(pos)) then
					best, bestPos, bestScore = coin, pos, score
				end
			end
		end
	end
	return best, bestPos
end

local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Include

local function entriesAround(pos, radius)
	local folders = {}
	for _, run in ipairs(getRuns()) do
		local treasure = run:FindFirstChild("Treasure")
		if treasure then
			table.insert(folders, treasure)
		end
	end
	if #folders == 0 then return {} end

	overlap.FilterDescendantsInstances = folders
	local entries, seen = {}, {}
	for _, part in ipairs(workspace:GetPartBoundsInRadius(pos, radius, overlap)) do
		local inst = part
		if inst:GetAttribute("CoinId") == nil then
			inst = part:FindFirstAncestorWhichIsA("Model")
		end
		if inst and not seen[inst] and inst:GetAttribute("CoinId") ~= nil and usable(inst) then
			seen[inst] = true
			local p = positionOf(inst)
			if p and not (S.SkipLocked and isLockedPosition(p)) then
				table.insert(entries, {pos = p, inst = inst})
			end
		end
	end
	return entries
end

local function pickTarget(entries, origin)
	local best, bestScore = nil, math.huge
	for _, e in ipairs(entries) do
		local score = (e.pos - origin).Magnitude
		if S.PreferRare and e.inst:GetAttribute("RareName") then
			score -= 100000
		end
		if score < bestScore then
			best, bestScore = e, score
		end
	end
	return best
end

local function collect(target, tool)
	local remote = getRemote("Collect")
	if not remote then return false end

	local selection = {target}
	if UpgradeConfig and (tool.Radius > 0 or tool.Max > 1) then
		local around = entriesAround(target.pos, math.max(tool.Radius, 3.4) + 1.5)
		local same = nil
		for _, e in ipairs(around) do
			if e.inst == target.inst then
				same = e
				break
			end
		end
		local ok, result = pcall(UpgradeConfig.GrabSelection, tool, target.pos, same or target, around)
		if ok and type(result) == "table" and #result > 0 then
			selection = result
		end
	end

	local id = target.inst:GetAttribute("CoinId")
	local ids, sent = {id}, {target.inst}
	for _, e in ipairs(selection) do
		if #ids >= tool.Max then break end
		local other = e.inst:GetAttribute("CoinId")
		if e.inst ~= target.inst and other ~= nil then
			table.insert(ids, other)
			table.insert(sent, e.inst)
		end
	end

	remote:FireServer(target.pos, id, ids)
	for _, inst in ipairs(sent) do
		markSent(inst)
	end
	return true
end

local function grabStep(active)
	local hrp = getHRP()
	if not hrp then return end

	local anchor, anchorPos = findAnchor(hrp.Position)
	if not anchor then return end

	moveTo(CFrame.new(anchorPos + Vector3.new(0, S.HeightAbove, 0)))
	task.wait(0.1)

	local tool = currentTool()
	if tool.Id == "Magnet" then
		markSent(anchor)
		task.wait(0.6)
		return
	end

	local before = getBag()
	local fired = 0
	local reach = player:GetAttribute("ToolReach") or tool.Reach or 12

	for _ = 1, S.GrabsPerSpot do
		if not active() or S.Busy or bagFull() then break end
		hrp = getHRP()
		if not hrp then break end
		local target = pickTarget(entriesAround(hrp.Position, reach), hrp.Position)
		if not target or not collect(target, tool) then break end
		fired += 1
		task.wait(tool.Cooldown + 0.03)
	end

	task.wait(0.25)
	local slots, cap = getBag()
	if fired > 0 and slots <= before and slots > 0 and cap - slots < 8 then
		stall += 1
		if stall >= 2 then
			forceFull = true
		end
	else
		stall = 0
	end
end

local function getChests()
	local list = {}
	for _, run in ipairs(getRuns()) do
		for _, child in ipairs(run:GetChildren()) do
			if child.Name ~= "Treasure" then
				local nodes = child:GetDescendants()
				table.insert(nodes, child)
				for _, v in ipairs(nodes) do
					if (v:IsA("Model") or v:IsA("BasePart")) and (v:GetAttribute("Deposit") or v.Name == "DepositChest") then
						local pos = positionOf(v)
						if pos and not isLockedPosition(pos) then
							table.insert(list, pos)
						end
					end
				end
			end
		end
	end
	return list
end

local function depositAt(pos)
	local target = CFrame.new(pos + Vector3.new(0, 3, 0))
	local last = getBag()
	local progressAt = os.clock()
	local firedAt = 0

	while alive() and inRun() and os.clock() - progressAt < 3 do
		moveTo(target)
		if os.clock() - firedAt >= 0.45 then
			firedAt = os.clock()
			shopAction("Deposit")
		end
		task.wait(0.1)
		local slots = getBag()
		if slots <= 0 then
			return true
		end
		if slots < last then
			last, progressAt = slots, os.clock()
		end
	end
	return false
end

local function doDeposit()
	if S.Busy then return end
	local hrp = getHRP()
	if not (hrp and inRun()) then
		notify("Deposit", "You are not in a dungeon run")
		return
	end
	if getBag() <= 0 then
		notify("Deposit", "Your bag is empty")
		return
	end

	S.Busy = true
	local ok, err = pcall(function()
		local origin, back = hrp.Position, hrp.CFrame
		local chests = getChests()
		table.sort(chests, function(a, b)
			return (a - origin).Magnitude < (b - origin).Magnitude
		end)

		local success = false
		for _, pos in ipairs(chests) do
			if depositAt(pos) then
				success = true
				break
			end
		end

		if success then
			forceFull, stall = false, 0
		else
			notify("Deposit", #chests == 0 and "No deposit chest found" or "No chest accepted the deposit")
		end

		if S.ReturnAfterDeposit then
			moveTo(back)
		end
	end)
	if not ok then
		warn("[Vault Hub] Deposit failed:", err)
	end
	S.Busy = false
end

local boostPriority = {
	"AutoDeposit", "Jackpot", "MidasTouch", "ChainGrab", "BigScoop", "ComboStreak",
	"GoldFever", "LuckyCharm", "HeavySack", "DeepPockets", "NimbleFingers",
	"CoinMagnet", "HelperBoost", "RubyHunter", "LooseChange", "QuickFeet"
}

local lastOffer, lastOfferAt = nil, 0

local function pickBoost()
	local offer = runState.BoostOffer
	if type(offer) ~= "table" or #offer == 0 then return end

	local key = table.concat(offer, ",") .. "@" .. tostring(runState.BoostOfferPct)
	if key == lastOffer and os.clock() - lastOfferAt < 5 then return end

	local index = tonumber(S.BoostChoice)
	if not index then
		local bestScore = math.huge
		for i, id in ipairs(offer) do
			local score = table.find(boostPriority, id) or 99
			if score < bestScore then
				index, bestScore = i, score
			end
		end
	end

	lastOffer, lastOfferAt = key, os.clock()
	shopAction("PickBoost", math.clamp(index, 1, #offer))
end

local function upgradeBag()
	if not UpgradeConfig then return end
	local cost = UpgradeConfig.RunBagCost(runState.BagLevel, getDifficulty())
	if cost and getCash() >= cost then
		shopAction("BuyRunBag")
	end
end

local function upgradeTool()
	if not UpgradeConfig then return end
	local id = player:GetAttribute("Tool") or "Hands"
	local difficulty = getDifficulty()
	local best, bestCost = nil, math.huge
	for _, up in ipairs(UpgradeConfig.ToolUpgrades[id] or {}) do
		local cost = UpgradeConfig.ToolUpgradeCost(id, up.Id, toolLevels(id)[up.Id] or 0, difficulty)
		if cost and cost < bestCost then
			best, bestCost = up.Id, cost
		end
	end
	if best and getCash() >= bestCost then
		shopAction("BuyToolUpgrade", id, best)
	end
end

local function buyNextTool()
	if not UpgradeConfig then return end
	local owned = runState.Owned or {}
	for _, tool in ipairs(UpgradeConfig.Tools) do
		if not tool.Secret and tool.Cost > 0 and not owned[tool.Id] then
			if getCash() >= UpgradeConfig.ToolCost(tool, getDifficulty()) then
				shopAction("BuyRunTool", tool.Id)
			end
			return
		end
	end
end

local function throughput(id)
	local stats = toolStats(id)
	return stats.PullPerSec or (stats.Max / stats.Cooldown)
end

local function equipBestTool()
	local best, bestScore = nil, -1
	for id, owned in pairs(runState.Owned or {}) do
		if owned then
			local score = throughput(id)
			if score > bestScore then
				best, bestScore = id, score
			end
		end
	end
	if best and player:GetAttribute("Tool") ~= best then
		shopAction("RunEquip", best)
	end
end

local function feedMimic()
	if player:GetAttribute("Pass_Mimic") == true and getBag() > 0 then
		shopAction("FeedMimic")
	end
end

local function statusText()
	if not inRun() then
		return "Waiting for an active dungeon run..."
	end
	local slots, cap = getBag()
	local tool = currentTool()
	return string.format(
		"Bag: %d / %s (%s)\nCash: $%d\nTool: %s | %.2fs | Max %d\nProgress: %d%% | Rooms Cleared: %d",
		slots,
		cap > 0 and tostring(cap) or "Unlimited",
		bagFull() and "FULL" or slots == 0 and "EMPTY" or "FILLING",
		math.floor(getCash()),
		tool.Id,
		tool.Cooldown,
		tool.Max,
		math.floor(runState.Percent or 0),
		runState.RoomsCleared or 0
	)
end

local function loopToggle(tab, name, flag, interval, fn, description)
	local token = 0
	tab:CreateToggle({
		Name = name,
		Description = description,
		Flag = flag,
		CurrentValue = false,
		Callback = function(v)
			token += 1
			if not v then return end
			local mine = token
			task.spawn(function()
				local function active()
					return alive() and mine == token
				end
				while active() do
					if inRun() then
						local ok, err = pcall(fn, active)
						if not ok then
							warn("[Vault Hub] " .. name .. ":", err)
						end
					end
					task.wait(type(interval) == "function" and interval() or interval)
				end
			end)
		end
	})
end

local FarmTab = Window:CreateTab("Farm", 4483362458)
local ShopTab = Window:CreateTab("Shop", 4483362458)
local UtilityTab = Window:CreateTab("Utility", 4483362458)

FarmTab:CreateSection("Status")
local _, _, _, status = FarmTab:CreateParagraph({
	Title = "Run Status",
	Content = "Waiting for an active dungeon run..."
})

FarmTab:CreateSection("Auto Coin Grab")

loopToggle(FarmTab, "Auto Coin Grab", "VaultAutoGrab", function()
	return S.GrabDelay
end, function(active)
	if not S.Busy and not bagFull() then
		grabStep(active)
	end
end)

FarmTab:CreateSlider({
	Name = "Grabs Per Spot",
	Range = {1, 20},
	Increment = 1,
	Suffix = "x",
	Flag = "RoomsGrabsPerSpot",
	CurrentValue = 8,
	Callback = function(v) S.GrabsPerSpot = v end
})

FarmTab:CreateSlider({
	Name = "Height Above Coin",
	Range = {1, 10},
	Increment = 1,
	Suffix = " studs",
	Flag = "VaultHeightAbove",
	CurrentValue = 3,
	Callback = function(v) S.HeightAbove = v end
})

FarmTab:CreateSlider({
	Name = "Grab Delay",
	Range = {0.1, 3},
	Increment = 0.1,
	Suffix = " s",
	Flag = "VaultGrabDelay",
	CurrentValue = 0.2,
	Callback = function(v) S.GrabDelay = v end
})

local preferRareToggle = FarmTab:CreateToggle({
	Name = "Prioritize Rare Treasure",
	Flag = "RoomsPreferRare",
	CurrentValue = true,
	Callback = function(v) S.PreferRare = v end
})
S.PreferRare = preferRareToggle.State()

local skipLockedToggle = FarmTab:CreateToggle({
	Name = "Skip Locked Rooms",
	Flag = "RoomsSkipLocked",
	CurrentValue = true,
	Callback = function(v) S.SkipLocked = v end
})
S.SkipLocked = skipLockedToggle.State()

FarmTab:CreateSection("Auto Deposit")

loopToggle(FarmTab, "Auto Deposit", "VaultAutoDeposit", 0.3, function()
	if bagFull() then
		doDeposit()
		task.wait(1)
	end
end, "Deposits when the bag is full")

local returnAfterDepositToggle = FarmTab:CreateToggle({
	Name = "Return After Deposit",
	Flag = "RoomsReturnAfterDeposit",
	CurrentValue = true,
	Callback = function(v) S.ReturnAfterDeposit = v end
})
S.ReturnAfterDeposit = returnAfterDepositToggle.State()

FarmTab:CreateButton({
	Name = "Deposit Now",
	Interact = "Deposit",
	Callback = function() task.spawn(doDeposit) end
})

ShopTab:CreateSection("Automation")
loopToggle(ShopTab, "Auto Pick Boost", "RoomsAutoBoost", 1, pickBoost)

local boostDropdown = ShopTab:CreateDropdown({
	Name = "Boost Choice",
	Options = {"Smart", "1", "2", "3"},
	CurrentOption = "Smart",
	Flag = "RoomsBoostChoice",
	Callback = function(option) S.BoostChoice = option end
})
S.BoostChoice = boostDropdown:State() or "Smart"

loopToggle(ShopTab, "Auto Upgrade Bag", "RoomsAutoBag", 2, upgradeBag)
loopToggle(ShopTab, "Auto Upgrade Tool", "RoomsAutoUpgradeTool", 2, upgradeTool, "Buys the cheapest upgrade for your tool")
loopToggle(ShopTab, "Auto Buy Next Tool", "RoomsAutoBuyTool", 2, buyNextTool)
loopToggle(ShopTab, "Auto Equip Best Tool", "RoomsAutoTool", 3, equipBestTool)
loopToggle(ShopTab, "Auto Feed Mimic", "RoomsAutoMimic", 1, feedMimic)

if UpgradeConfig then
	ShopTab:CreateSection("Manual Tools")

	local toolIds = {}
	for _, tool in ipairs(UpgradeConfig.Tools) do
		table.insert(toolIds, tool.Id)
	end
	local selectedTool = toolIds[1]

	ShopTab:CreateDropdown({
		Name = "Select Tool",
		Options = toolIds,
		CurrentOption = selectedTool,
		Callback = function(option) selectedTool = option end
	})

	ShopTab:CreateButton({
		Name = "Equip Tool",
		Interact = "Equip",
		Callback = function() shopAction("RunEquip", selectedTool) end
	})

	ShopTab:CreateButton({
		Name = "Buy Tool",
		Interact = "Buy",
		Callback = function() shopAction("BuyRunTool", selectedTool) end
	})
end

UtilityTab:CreateSection("Teleport")

local roomIds = {}

local function buildRoomOptions()
	local dungeon = nil
	if DungeonConfig then
		for _, d in pairs(DungeonConfig.Dungeons) do
			if runState and d.DisplayName == runState.Dungeon then
				dungeon = d
				break
			end
		end
		dungeon = dungeon or DungeonConfig.Get()
	end

	local options = {"Shop"}
	roomIds = {Shop = "Shop"}
	for _, room in ipairs(dungeon and dungeon.Rooms or {}) do
		local label = room.DisplayName or room.Id
		roomIds[label] = room.Id
		table.insert(options, label)
	end
	return options
end

local selectedRoom = "Shop"
local roomDropdown = UtilityTab:CreateDropdown({
	Name = "Select Room",
	Options = buildRoomOptions(),
	CurrentOption = selectedRoom,
	Callback = function(option) selectedRoom = option end
})

UtilityTab:CreateButton({
	Name = "Teleport To Room",
	Interact = "Go",
	Callback = function()
		local id = roomIds[selectedRoom] or "Shop"
		if runState and runState.Unlocked and runState.Unlocked[id] == false then
			notify("Teleport", "That room is still locked")
			return
		end
		shopAction("Teleport", id)
	end
})

if TrophyConfig then
	UtilityTab:CreateSection("Trophy")

	local selectedTrophy = "None"
	local trophyIds = {}

	local function buildTrophyOptions()
		local ok, data = pcall(function()
			return HttpService:JSONDecode(player:GetAttribute("Trophies") or "{}")
		end)
		data = ok and type(data) == "table" and data or {}

		local options = {"None"}
		trophyIds = {None = "None"}
		for tier = 1, #TrophyConfig.Tiers do
			for _, board in ipairs(TrophyConfig.Boards) do
				if not board.MaxTier or board.MaxTier >= tier then
					local id = TrophyConfig.Id(board.Id, tier)
					local key, keyTier = TrophyConfig.Parse(id)
					if data[key] == keyTier or data[key] == "all" then
						local label = TrophyConfig.DisplayName(id)
						if trophyIds[label] then
							label = label .. " (" .. id .. ")"
						end
						trophyIds[label] = id
						table.insert(options, label)
					end
				end
			end
		end
		return options
	end

	local trophyDropdown = UtilityTab:CreateDropdown({
		Name = "Select Trophy",
		Options = buildTrophyOptions(),
		CurrentOption = "None",
		Callback = function(option) selectedTrophy = trophyIds[option] or "None" end
	})

	UtilityTab:CreateButton({
		Name = "Equip Trophy",
		Interact = "Equip",
		Callback = function() shopAction("EquipTrophy", selectedTrophy) end
	})

	UtilityTab:CreateButton({
		Name = "Refresh Trophy List",
		Interact = "Refresh",
		Callback = function()
			trophyDropdown:Refresh(buildTrophyOptions(), true)
			selectedTrophy = trophyIds[trophyDropdown:State()] or "None"
		end
	})
end

UtilityTab:CreateSection("Misc")

local qToken = 0
UtilityTab:CreateToggle({
	Name = "Auto Press Q",
	Flag = "VaultAutoPressQ",
	CurrentValue = false,
	Callback = function(v)
		S.PressQ = v
		qToken += 1
		if not v then return end
		local mine = qToken
		task.spawn(function()
			local elapsed = 0
			while alive() and mine == qToken do
				elapsed += task.wait(0.25)
				if elapsed >= S.QInterval and S.PressQ and mine == qToken then
					elapsed = 0
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
					task.wait(0.05)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
				end
			end
		end)
	end
})

UtilityTab:CreateSlider({
	Name = "Press Q Interval",
	Range = {5, 30},
	Increment = 1,
	Suffix = " s",
	Flag = "VaultQInterval",
	CurrentValue = 5,
	Callback = function(v) S.QInterval = v end
})

UtilityTab:CreateButton({
	Name = "Skip Tutorial",
	Interact = "Skip",
	Callback = function() shopAction("SkipRunTutorial") end
})

task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 30)
	local stateRemote = remotes and remotes:WaitForChild("RunState", 30)
	if not (stateRemote and alive()) then return end

	env.VaultHubConnection = stateRemote.OnClientEvent:Connect(function(data)
		if type(data) ~= "table" then return end
		local previous = runState
		runState = data
		if previous and (data.BagSlots or 0) < (previous.BagSlots or 0) then
			forceFull, stall = false, 0
		end
		if not previous or previous.Dungeon ~= data.Dungeon then
			roomDropdown:Refresh(buildRoomOptions(), true)
			selectedRoom = roomDropdown:State() or "Shop"
		end
	end)
end)

task.spawn(function()
	while alive() do
		local ok, text = pcall(statusText)
		if ok then
			status:SetContent(text)
		end
		task.wait(0.5)
	end
end)