local Framework = {}

function Framework.AddScript(Window, Gui)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local Debris = game:GetService("Debris")

local LocalPlayer = Players.LocalPlayer

local connections = {}
local generation = {}
local genCounter = 0

local function nextGen()
    genCounter = genCounter + 1
    return genCounter
end

local function setLoop(name, isActive, intervalFn, fn)
    if not isActive then
        generation[name] = nextGen()
        return
    end
    local g = nextGen()
    generation[name] = g
    task.spawn(function()
        while generation[name] == g do
            local ok, err = pcall(fn)
            if not ok then
                break
            end
            local waitTime = intervalFn()
            if type(waitTime) ~= "number" or waitTime <= 0 then
                waitTime = 1
            end
            task.wait(waitTime)
        end
    end)
end

local function bumpAll()
    for k, _ in pairs(generation) do
        generation[k] = nextGen()
    end
end

local function storeConn(c)
    table.insert(connections, c)
    return c
end

local function resolve(root, ...)
    local cur = root
    for _, name in ipairs({...}) do
        if not cur then return nil end
        cur = cur:FindFirstChild(name)
    end
    return cur
end

local function resolveWait(root, name, timeout)
    if not root then return nil end
    local ok, result = pcall(function()
        return root:WaitForChild(name, timeout or 5)
    end)
    if ok then return result end
    return nil
end

local function fire(remote, ...)
    if not remote then return false, nil end
    local ok, result
    if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
        ok = pcall(function() remote:FireServer(...) end)
        result = nil
    elseif remote:IsA("RemoteFunction") then
        ok, result = pcall(function() return remote:InvokeServer(...) end)
    else
        return false, nil
    end
    return ok, result
end

local function getCharacter()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
    return char, hum, root
end

local function formatNum(n)
    if type(n) ~= "number" then return tostring(n) end
    local s = tostring(math.floor(n))
    local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    formatted = formatted:gsub("^,", "")
    return formatted
end

local GameData = {}

GameData.RemoteOps = {
    LineHide = {op = "LineHide", paramType = "boolean"},
    ThrowOpen = {op = "ThrowOpen", paramType = "nil"},
    Throw = {op = "Throw", paramType = "table", fields = {"T", "Hit"}},
    Hold = {op = "Hold", paramType = "number_or_nil"},
    GetState = {op = "GetState", paramType = "nil"},
    Place = {op = "Place", paramType = "table", fields = {"Uid", "X", "Z", "Y"}},
    BuyBench = {op = "BuyBench", paramType = "nil"},
    Tut = {op = "Tut", paramType = "number"},
    BenchStart = {op = "BenchStart", paramType = "nil"},
    Rep = {op = "Rep", paramType = "number"},
    X2Tap = {op = "X2Tap", paramType = "number"},
    BenchStop = {op = "BenchStop", paramType = "nil"},
    BuyBrain = {op = "BuyBrain", paramType = "number"},
    BuyPen = {op = "BuyPen", paramType = "nil"},
    EquipBest = {op = "EquipBest", paramType = "nil"},
    ThrowHome = {op = "ThrowHome", paramType = "nil"},
    SellPlot = {op = "SellPlot", paramType = "number_or_table"},
    Equip = {op = "Equip", paramType = "number"},
    Buy = {op = "Buy", paramType = "table", fields = {"Key"}},
    Sell = {op = "Sell", paramType = "number_or_table"},
    SellAll = {op = "SellAll", paramType = "nil"},
    PickUp = {op = "PickUp", paramType = "number"},
    SetPowerUse = {op = "SetPowerUse", paramType = "number"},
}

GameData.ZMNeedModels = {
    "Zombie Yeti",
    "Zombie Cyclops",
    "Zombie Minotaur",
    "Zombie Poseidon",
    "Zombie Ares",
}

GameData.ThrowDefaults = {
    T = 1.0,
    Hit = 0.95,
}

GameData.ThrowRanges = {
    TMin = 0.8,
    TMax = 2.6,
    HitMin = 0.85,
    HitMax = 1.0,
}

GameData.PotionKeys = {
    "Cash",
    "Luck",
    "Train",
    "HCash",
    "HLuck",
    "HTrain",
}

GameData.ShopProducts = {
    Lucky1 = {Key = "Lucky1"},
    Offline2x = {Key = "Offline2x"},
}

GameData.BrainRarityArt = {
    {id = "120890638847753", rect = {0.0625, 0.0625, 0.877, 0.8737}},
    {id = "89185086551292", rect = {0.0547, 0.0443, 0.8926, 0.8971}},
    {id = "93242391786985", rect = {0.0547, 0.0469, 0.8965, 0.8997}},
    {id = "87563790948035", rect = {0.0547, 0.0443, 0.8926, 0.9023}},
    {id = "129558112757645", rect = {0.0508, 0.0443, 0.9004, 0.8997}},
    {id = "84501618434653", rect = {0.0469, 0.0391, 0.9082, 0.9049}},
}

GameData.AdminShopItems = {
    LUCKY2 = {kind = "Lucky", label = "LUCKY THROWS"},
    TR_TOXIC = {kind = "Trail", label = "TRAIL"},
    TR_GHOST = {kind = "Trail", label = "TRAIL"},
    SK_GRAVE = {kind = "Skin", label = "BASE SKIN"},
    SK_HARVEST = {kind = "Skin", label = "BASE SKIN"},
    L_GOBBLER = {kind = "Pet", label = "LIMITED ZOMBIE"},
    SK_TOXIC = {kind = "Skin", label = "BASE SKIN"},
}

GameData.KitThemes = {
    "green", "cyan", "gold", "pink", "blue",
    "red", "purple", "lilac", "grey", "ice",
}

GameData.AdminPanelSections = {
    "Dashboard", "Luck", "Progression", "Events", "Live",
    "Countdown", "Gifts", "Effects", "Messages", "Bans",
    "AdminServer", "NextThrow", "Feedback", "Logs",
}

GameData.AdminBenchStyles = {"Gold", "Hand"}

GameData.BatAnimClips = {"BAT_idle", "B1_up", "B1_hit", "B1_end", "B2_up", "B2_hit", "B2_end"}

GameData.BoostTypes = {"Money", "XP", "Speed", "Luck"}

GameData.BannerStyles = {
    Luck = {Set = "green", Word = "LUCK"},
    Money = {Set = "gold", Word = "MONEY"},
    XP = {Set = "cyan", Word = "STRENGTH"},
    Speed = {Set = "purple", Word = "SPEED"},
    Duo = {Set = "cyan", Big = "DUO BRAINS!"},
    Giant = {Set = "pink", Big = "GIANT BRAINS!"},
    MoneyRain = {Set = "green", Big = "MONEY RAIN!"},
    TokenRain = {Set = "purple", Big = "ZOMBIE TOKENS!"},
}

GameData.BakeIntroCardKinds = {
    stat = {name = "STAT"},
    ability = {name = "ABILITY"},
    weapon = {name = "WEAPON"},
    evo = {name = "EVOLVE"},
    rare = {name = "RARE"},
    epic = {name = "EPIC"},
    legend = {name = "LEGENDARY"},
}

GameData.AdventDays = 25

GameData.PlotCount = 5

GameData.BiomeCount = 21

GameData.BiomeNames = {
    "Forest", "Graveyard", "PumpkinPatch", "Swamp", "BoneDesert",
    "GhostTown", "FrozenTundra", "MushroomGrove", "Volcano", "CrystalCavern",
    "ToxicWaste", "CandyLand", "SunkenReef", "CloudTemple", "TheVoid",
    "AlienInvasion", "UpsideDown", "JurassicKingdom", "HackerHideout", "UndeadIsles",
    "UndeadMetropolis",
}

GameData.BunkerCount = 5

GameData.XmasDecorSets = {
    "Canes", "FenceLights", "FenceSnow", "Garlands",
    "Lamps", "Presents", "PumpkinSnow", "SnowPiles",
    "Snowmen", "Trees", "Wreaths",
}

GameData.HordeBreachWallTiles = 15

GameData.EventRemotes = {
    State = true,
    Notice = true,
    Offline = true,
    OfflineDoubled = true,
    Announce = true,
}

GameData.AttributeNames = {
    "Money", "Income", "Level", "Power", "PowerUse", "BestDist",
    "Bench", "Equipped", "PenCap", "Plot", "Throws", "LuckyThrows",
    "XP", "XPNeed", "Guide", "Loaded", "TBZ_LoadDone", "TBZ_LoadLifting",
    "TBZ_LoadPct", "Rebirths", "ZTokens", "Shrine", "Skin", "Trail",
    "Title", "Owned", "BakeBrain", "BakeBrains", "BakeBuys", "BakeCoins",
    "BakeGBrain", "BakeGBrainOn", "BakeGPot", "BakeGinger", "BakeLPot",
    "BakeLuckEnds", "BakeMiles", "BakePet", "BakePets", "BakeQ",
    "BakeSPot", "BakeStyle", "BakeThrow", "BakeThrows",
    "Frag_ANUBIS", "Frag_ATLAS", "Frag_CHRONO", "Frag_HADES", "Frag_ZEUS",
    "FreeClaimed", "FriendCount", "FriendLuck", "FuseLuckEnds",
    "GRBuys", "GRGifts", "GRPets", "GRPoints", "GiftClaimed",
    "GodFragments", "HBIntroDone", "HBReplay", "HordeBest", "HordeBestOly",
    "HordeBundle", "HordeGems", "MayorKeys", "OlyCine",
    "PotN_Cash", "PotN_HCash", "PotN_HLuck", "PotN_HTrain",
    "PotN_Luck", "PotN_Train",
    "PotT_Cash", "PotT_HCash", "PotT_HLuck", "PotT_HTrain",
    "PotT_Luck", "PotT_Train",
    "RushGot", "RushN", "SetMine", "SetMusic", "SetOthers", "SetSfx",
    "SetTrades", "StarterBought", "StarterEnds", "VaultIntro",
    "VaultIntroDone", "WB", "AbuseBought", "Advent", "CraftPity",
    "BoardMe_TBZ_HordeWaves", "BoardMe_TBZ_HordeWavesOly",
    "BoardMe_TBZ_Luckiest", "BoardMe_TBZ_MostZombies",
    "BoardMe_TBZ_TopIncome",
}

GameData.Inferred = {
    PlaceXRange = {min = -10, max = 10},
    PlaceZRange = {min = 1, max = 35},
    ThrowInterval = 1.5,
    BenchRepCount = 1,
    X2TapValue = 11651,
}

local RemoteSchema = {
    Request = {
        path = {"TBZ", "Remotes", "Request"},
        kind = "RemoteFunction",
        params = {{name = "op", type = "string"}, {name = "data", type = "any"}},
        minInterval = 0.15,
        status = "verified",
    },
    Event = {
        path = {"TBZ", "Remotes", "Event"},
        kind = "RemoteEvent",
        params = {},
        minInterval = 0.1,
        status = "verified",
    },
    ZMNeed = {
        path = {"TBZ", "Remotes", "ZMNeed"},
        kind = "RemoteEvent",
        params = {{name = "models", type = "table"}},
        minInterval = 0.5,
        status = "verified",
    },
    Trade = {
        path = {"TBZ", "Remotes", "Trade"},
        kind = "RemoteFunction",
        params = {{name = "op", type = "string"}},
        minInterval = 0.5,
        status = "verified",
    },
}

local resolvedRemotes = {}
local lastFireTime = {}

local function resolveRemotes()
    local tbz = resolveWait(ReplicatedStorage, "TBZ", 10)
    if not tbz then return end
    local remotes = resolveWait(tbz, "Remotes", 10)
    if not remotes then return end
    for name, schema in pairs(RemoteSchema) do
        local inst = resolveWait(remotes, name, 5)
        if inst then
            resolvedRemotes[name] = inst
        end
    end
end

resolveRemotes()

local function requestOp(op, data)
    local remote = resolvedRemotes.Request
    if not remote then return false, nil end
    local now = tick()
    local last = lastFireTime.Request or 0
    local minInt = RemoteSchema.Request.minInterval
    if now - last < minInt then
        task.wait(minInt - (now - last))
    end
    lastFireTime.Request = tick()
    return fire(remote, op, data)
end

local state = {
    autoThrow = false,
    autoPlace = false,
    autoSellPlaced = false,
    autoBuyBrain = false,
    autoBuyPen = false,
    autoBuyBench = false,
    autoBench = false,
    autoEquipBest = false,
    autoProgress = false,
    throwT = GameData.ThrowDefaults.T,
    throwHit = GameData.ThrowDefaults.Hit,
    throwDelay = 2.0,
    benchReps = 5,
    benchDelay = 1.0,
    buyBrainTarget = 6,
    sellDelay = 1.0,
    placeDelay = 0.5,
    progressDelay = 2.0,
    moveMethod = "Teleport",
    tweenSpeed = 50,
    arrivalDist = 3,
    moveTimeout = 10,
    clickDest = false,
    showMarker = true,
    usePathfinding = false,
    statDirty = true,
    moveTarget = nil,
    heldUid = nil,
    lastThrowTime = 0,
    lastPlaceTime = 0,
    lastSellTime = 0,
    lastBenchTime = 0,
    lastBuyTime = 0,
}

local moveQueue = {}
local moveBusy = false
local moveOrigin = nil
local currentTween = nil
local destMarker = nil

local function getAttr(name)
    return LocalPlayer:GetAttribute(name)
end

local function getMoney()
    local v = getAttr("Money")
    return type(v) == "number" and v or 0
end

local function getPower()
    local v = getAttr("Power")
    return type(v) == "number" and v or 0
end

local function getBench()
    local v = getAttr("Bench")
    return type(v) == "number" and v or 0
end

local function getPenCap()
    local v = getAttr("PenCap")
    return type(v) == "number" and v or 0
end

local function getEquipped()
    local v = getAttr("Equipped")
    return type(v) == "number" and v or 1
end

local function getIncome()
    local v = getAttr("Income")
    return type(v) == "number" and v or 0
end

local function getLevel()
    local v = getAttr("Level")
    return type(v) == "number" and v or 0
end

local function getThrows()
    local v = getAttr("Throws")
    return type(v) == "number" and v or 0
end

local function isLoaded()
    return getAttr("Loaded") == true and getAttr("TBZ_LoadDone") == true
end

local function canThrowCheck()
    local char, hum, root = getCharacter()
    if not char then return false end
    if LocalPlayer:GetAttribute("CarriedBy") then return false end
    if LocalPlayer:GetAttribute("Flying") then return false end
    return true
end

local function getUnplacedZombies()
    local ok, result = requestOp("GetState")
    if not ok or type(result) ~= "table" or not result.ok then return {} end
    local zombies = result.Zombies or {}
    local unplaced = {}
    for _, z in ipairs(zombies) do
        if not z.Placed and not z.Egg then
            table.insert(unplaced, z)
        end
    end
    table.sort(unplaced, function(a, b)
        return (a.Uid or 0) < (b.Uid or 0)
    end)
    return unplaced
end

local function getPlacedZombies()
    local ok, result = requestOp("GetState")
    if not ok or type(result) ~= "table" or not result.ok then return {} end
    local zombies = result.Zombies or {}
    local placed = {}
    for _, z in ipairs(zombies) do
        if z.Placed then
            table.insert(placed, z)
        end
    end
    return placed
end

local function getPlotOrigin()
    local plotNum = getAttr("Plot")
    if not plotNum then return nil end
    local plotsFolder = resolve(workspace, "Plots")
    if not plotsFolder then return nil end
    local plot = plotsFolder:FindFirstChild("Plot" .. tostring(plotNum))
    if not plot then return nil end
    local origin = plot:FindFirstChild("Origin")
    if origin and origin:IsA("BasePart") then
        return origin.Position
    end
    return nil
end

local function moveTo(position, options)
    local char, hum, root = getCharacter()
    if not char or not root then return false end
    options = options or {}
    local method = options.method or state.moveMethod
    local timeout = options.timeout or state.moveTimeout
    local speed = options.speed or state.tweenSpeed
    local arrDist = options.arrivalDist or state.arrivalDist

    if method == "Teleport" then
        root.CFrame = CFrame.new(position)
        return true
    elseif method == "Tween" then
        if currentTween then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
        end
        local dist = (root.Position - position).Magnitude
        local duration = math.max(dist / math.max(speed, 1), 0.1)
        local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {CFrame = CFrame.new(position)})
        currentTween = tween
        tween:Play()
        local elapsed = 0
        while elapsed < duration + timeout and currentTween == tween do
            task.wait(0.1)
            elapsed = elapsed + 0.1
            local c2, h2, r2 = getCharacter()
            if not r2 then return false end
        end
        if currentTween == tween then
            currentTween = nil
        end
        return true
    else
        local startPos = root.Position
        local elapsed = 0
        while elapsed < timeout do
            local c, h, r = getCharacter()
            if not r then return false end
            local distToTarget = (r.Position - position).Magnitude
            if distToTarget <= arrDist then return true end
            h:MoveTo(position)
            local waitT = math.min(1.5, timeout - elapsed)
            task.wait(waitT)
            elapsed = elapsed + waitT
        end
        return false
    end
end

local function submitMoveJob(owner, priority, targetPos, runFn)
    for i, job in ipairs(moveQueue) do
        if job.owner == owner then
            table.remove(moveQueue, i)
            break
        end
    end
    table.insert(moveQueue, {
        owner = owner,
        priority = priority or 1,
        targetPos = targetPos,
        run = runFn,
    })
    table.sort(moveQueue, function(a, b)
        return a.priority > b.priority
    end)
end

local function cancelMoveJob(owner)
    for i, job in ipairs(moveQueue) do
        if job.owner == owner then
            table.remove(moveQueue, i)
            return
        end
    end
end

setLoop("MovementScheduler", true, function() return 0.1 end, function()
    if moveBusy then return end
    if #moveQueue == 0 then return end
    local char, hum, root = getCharacter()
    if not root then return end
    local job = table.remove(moveQueue, 1)
    moveBusy = true
    if not moveOrigin then
        moveOrigin = root.Position
    end
    local ok, err = pcall(function()
        if job.targetPos then
            moveTo(job.targetPos, {})
        end
        if job.run then
            job.run()
        end
    end)
    moveBusy = false
    if #moveQueue == 0 and moveOrigin then
        moveOrigin = nil
    end
end)

local function createDestMarker()
    if destMarker then return end
    destMarker = Instance.new("Part")
    destMarker.Name = "TBZ_DestMarker"
    destMarker.Anchored = true
    destMarker.CanCollide = false
    destMarker.CanQuery = false
    destMarker.CanTouch = false
    destMarker.Size = Vector3.new(1, 0.2, 1)
    destMarker.Material = Enum.Material.Neon
    destMarker.Color = Color3.fromRGB(0, 255, 100)
    destMarker.Transparency = 0.3
    destMarker.Visible = false
    destMarker.Parent = workspace
end

local function showDestMarker(pos)
    if not state.showMarker then return end
    createDestMarker()
    if destMarker then
        destMarker.Position = pos
        destMarker.Visible = true
    end
end

local function hideDestMarker()
    if destMarker then
        destMarker.Visible = false
    end
end

storeConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not state.clickDest then return end
    if gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local screenPos
    if input.UserInputType == Enum.UserInputType.Touch then
        screenPos = input.Position
    else
        screenPos = UserInputService:GetMouseLocation()
    end
    local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local char = LocalPlayer.Character
    if char then
        rayParams.FilterDescendantsInstances = {char}
    end
    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, rayParams)
    if not result then return end
    local hitPos = result.Position
    local charC, humC, rootC = getCharacter()
    if rootC then
        hitPos = hitPos + Vector3.new(0, humC.HipHeight + rootC.Size.Y / 2, 0)
    end
    showDestMarker(hitPos)
    submitMoveJob("ManualClick", 999, hitPos, function()
        hideDestMarker()
    end)
end))

local statConnHolder = {}

local function rebuildStatListeners()
    for _, c in ipairs(statConnHolder) do
        pcall(function() c:Disconnect() end)
    end
    statConnHolder = {}
    local leaderstats = resolveWait(LocalPlayer, "leaderstats", 3)
    if not leaderstats then return end
    table.insert(statConnHolder, leaderstats.ChildAdded:Connect(function()
        state.statDirty = true
        rebuildStatListeners()
    end))
    table.insert(statConnHolder, leaderstats.ChildRemoved:Connect(function()
        state.statDirty = true
        rebuildStatListeners()
    end))
    for _, stat in ipairs(leaderstats:GetChildren()) do
        if stat:IsA("ValueBase") then
            table.insert(statConnHolder, stat.Changed:Connect(function()
                state.statDirty = true
            end))
        end
    end
    state.statDirty = true
end

storeConn(LocalPlayer.AttributeChanged:Connect(function()
    state.statDirty = true
end))

storeConn(LocalPlayer.ChildAdded:Connect(function(child)
    if child.Name == "leaderstats" then
        task.delay(0.5, function()
            rebuildStatListeners()
        end)
    end
end))

rebuildStatListeners()

local statsParagraph = nil
local attrsParagraph = nil
local nextGoalParagraph = nil
local stageParagraph = nil

local function updateStatsParagraph()
    if not statsParagraph then return end
    local leaderstats = resolve(LocalPlayer, "leaderstats")
    if not leaderstats then
        statsParagraph.SetContent("No data")
        return
    end
    local lines = {}
    local children = leaderstats:GetChildren()
    table.sort(children, function(a, b) return a.Name < b.Name end)
    for _, stat in ipairs(children) do
        local val = "N/A"
        if stat:IsA("StringValue") then
            val = stat.Value
        elseif stat:IsA("IntValue") or stat:IsA("NumberValue") then
            val = formatNum(stat.Value)
        else
            val = tostring(stat.Value)
        end
        table.insert(lines, stat.Name .. ": " .. tostring(val))
    end
    if #lines == 0 then
        statsParagraph.SetContent("No data")
    else
        statsParagraph.SetContent(table.concat(lines, "\n"))
    end
end

local function updateAttrsParagraph()
    if not attrsParagraph then return end
    local attrs = LocalPlayer:GetAttributes()
    local keys = {}
    for k, _ in pairs(attrs) do
        table.insert(keys, k)
    end
    if #keys == 0 then
        attrsParagraph.SetContent("No data")
        return
    end
    table.sort(keys)
    local lines = {}
    for _, k in ipairs(keys) do
        local v = attrs[k]
        local display
        if type(v) == "number" then
            display = tostring(v)
        elseif type(v) == "boolean" then
            display = tostring(v)
        elseif type(v) == "string" then
            if #v > 60 then
                display = v:sub(1, 60) .. "..."
            else
                display = v
            end
        else
            display = type(v)
        end
        table.insert(lines, k .. ": " .. display)
    end
    attrsParagraph.SetContent(table.concat(lines, "\n"))
end

local function computeNextGoal()
    local money = getMoney()
    local bench = getBench()
    local equipped = getEquipped()
    local penCap = getPenCap()
    local power = getPower()
    local lines = {}
    table.insert(lines, "Money: $" .. formatNum(money))
    table.insert(lines, "Income: $" .. formatNum(getIncome()) .. "/s")
    table.insert(lines, "Bench Level: " .. tostring(bench))
    table.insert(lines, "Brain Tier: " .. tostring(equipped))
    table.insert(lines, "Pen Cap: " .. tostring(penCap))
    table.insert(lines, "Throw Power: " .. tostring(math.floor(power)))
    table.insert(lines, "Level: " .. tostring(getLevel()))
    table.insert(lines, "Throws: " .. tostring(getThrows()))
    local nextBrain = equipped + 1
    if nextBrain <= 12 then
        table.insert(lines, "Next Brain: Tier " .. tostring(nextBrain))
    end
    return table.concat(lines, "\n")
end

setLoop("StatisticsRefresh", true, function() return 0.8 end, function()
    if not state.statDirty then return end
    state.statDirty = false
    pcall(updateStatsParagraph)
    pcall(updateAttrsParagraph)
end)

setLoop("NextGoalRefresh", true, function() return 2.0 end, function()
    if nextGoalParagraph then
        pcall(function()
            nextGoalParagraph.SetContent(computeNextGoal())
        end)
    end
end)

local function doThrow()
    if not canThrowCheck() then return false end
    if not isLoaded() then return false end
    local ok1, _ = requestOp("LineHide", true)
    local ok2, _ = requestOp("ThrowOpen")
    if not ok2 then return false end
    task.wait(0.1)
    local throwData = {
        T = state.throwT + (math.random() - 0.5) * 0.1,
        Hit = state.throwHit + (math.random() - 0.5) * 0.02,
    }
    throwData.T = math.clamp(throwData.T, GameData.ThrowRanges.TMin, GameData.ThrowRanges.TMax)
    throwData.Hit = math.clamp(throwData.Hit, GameData.ThrowRanges.HitMin, GameData.ThrowRanges.HitMax)
    local ok3, result = requestOp("Throw", throwData)
    task.wait(0.1)
    requestOp("LineHide", false)
    return ok3
end

local function doHoldAndPlace(uid)
    if type(uid) ~= "number" then return false end
    local ok1, _ = requestOp("Hold", uid)
    if not ok1 then return false end
    task.wait(0.2)
    local plotOrigin = getPlotOrigin()
    if not plotOrigin then return false end
    local x = math.random(-4, 4) + math.random()
    local z = math.random(5, 25) + math.random()
    local placeData = {
        Uid = uid,
        X = x,
        Z = z,
    }
    local ok2, result = requestOp("Place", placeData)
    if ok2 and type(result) == "table" and result.ok then
        requestOp("Hold")
        return true
    end
    requestOp("Hold")
    return false
end

local function doSellPlaced()
    local placed = getPlacedZombies()
    if #placed == 0 then return false end
    local sold = 0
    for _, z in ipairs(placed) do
        if z.Uid then
            local ok, result = requestOp("SellPlot", z.Uid)
            if ok and type(result) == "table" and result.ok then
                sold = sold + 1
            end
            task.wait(state.sellDelay)
        end
    end
    return sold > 0
end

local function doBuyBrain(tier)
    if type(tier) ~= "number" or tier < 1 then return false end
    local ok, result = requestOp("BuyBrain", tier)
    if ok and type(result) == "table" and result.ok then
        return true
    end
    return false
end

local function doEquip(tier)
    local ok, result = requestOp("Equip", tier)
    return ok
end

local function doEquipBest()
    local ok, result = requestOp("EquipBest")
    return ok
end

local function doBuyPen()
    local ok, result = requestOp("BuyPen")
    return ok and type(result) == "table" and result.ok == true
end

local function doBuyBench()
    local ok, result = requestOp("BuyBench")
    return ok and type(result) == "table" and result.ok == true
end

local function doBenchCycle()
    local char, hum, root = getCharacter()
    if not char then return false end
    local ok1, _ = requestOp("BenchStart")
    if not ok1 then return false end
    task.wait(0.3)
    for i = 1, state.benchReps do
        requestOp("Rep", 1)
        task.wait(state.benchDelay)
        local c2, h2, r2 = getCharacter()
        if not c2 then break end
    end
    task.wait(0.2)
    requestOp("BenchStop")
    return true
end

local function doAutoProgress()
    if not isLoaded() then return end
    local money = getMoney()
    local equipped = getEquipped()
    local bench = getBench()
    local penCap = getPenCap()
    local unplaced = getUnplacedZombies()
    if #unplaced > 0 then
        local uid = unplaced[1].Uid
        if uid then
            doHoldAndPlace(uid)
            return
        end
    end
    if canThrowCheck() then
        doThrow()
        return
    end
    local nextTier = equipped + 1
    if nextTier <= 12 then
        doBuyBrain(nextTier)
    end
    doBuyPen()
    doBuyBench()
    doEquipBest()
    if canThrowCheck() then
        doThrow()
    end
end

local tabs = {}

local statsTab = Window:CreateTab("Statistics", "rbxassetid://7733658504")
tabs.Stats = statsTab

statsTab:CreateSection({Name = "Live Data", Description = "Real-time player statistics"})

local _, _, _, statsCtrl = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
statsParagraph = statsCtrl

local _, _, _, attrsCtrl = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
attrsParagraph = attrsCtrl

local farmTab = Window:CreateTab("Auto Farm", "rbxassetid://7733956181")
tabs.Farm = farmTab

farmTab:CreateSection({Name = "Throwing", Description = "Automate zombie catching throws"})

farmTab:CreateToggle({
    Name = "Auto Throw",
    Description = "Continuously throws to catch zombies using verified Throw remote",
    Flag = "TBZ_AutoThrow",
    CurrentValue = false,
    Callback = function(on)
        state.autoThrow = on
        setLoop("AutoThrow", on, function()
            return math.max(state.throwDelay, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoThrow then return end
            if not isLoaded() then return end
            doThrow()
        end)
    end,
})

farmTab:CreateSlider({
    Name = "Throw Delay",
    Description = "Seconds between each throw attempt",
    Range = {1, 10},
    Increment = 0.5,
    CurrentValue = 2.0,
    Suffix = "s",
    Flag = "TBZ_ThrowDelay",
    Callback = function(v)
        state.throwDelay = v
    end,
})

farmTab:CreateSlider({
    Name = "Throw T Value",
    Description = "Timing parameter sent with Throw remote",
    Range = {GameData.ThrowRanges.TMin, GameData.ThrowRanges.TMax},
    Increment = 0.1,
    CurrentValue = GameData.ThrowDefaults.T,
    Suffix = "",
    Flag = "TBZ_ThrowT",
    Callback = function(v)
        state.throwT = v
    end,
})

farmTab:CreateSlider({
    Name = "Throw Hit Value",
    Description = "Hit accuracy parameter sent with Throw remote",
    Range = {GameData.ThrowRanges.HitMin, GameData.ThrowRanges.HitMax},
    Increment = 0.01,
    CurrentValue = GameData.ThrowDefaults.Hit,
    Suffix = "",
    Flag = "TBZ_ThrowHit",
    Callback = function(v)
        state.throwHit = v
    end,
})

farmTab:CreateSection({Name = "Placing", Description = "Automate placing caught zombies on your plot"})

farmTab:CreateToggle({
    Name = "Auto Place",
    Description = "Automatically holds and places unplaced zombies from your backpack onto your plot",
    Flag = "TBZ_AutoPlace",
    CurrentValue = false,
    Callback = function(on)
        state.autoPlace = on
        setLoop("AutoPlace", on, function()
            return math.max(state.placeDelay, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoPlace then return end
            if not isLoaded() then return end
            local unplaced = getUnplacedZombies()
            if #unplaced > 0 then
                local uid = unplaced[1].Uid
                if uid then
                    doHoldAndPlace(uid)
                end
            end
        end)
    end,
})

farmTab:CreateSlider({
    Name = "Place Delay",
    Description = "Seconds between each place attempt",
    Range = {0.5, 5},
    Increment = 0.5,
    CurrentValue = 0.5,
    Suffix = "s",
    Flag = "TBZ_PlaceDelay",
    Callback = function(v)
        state.placeDelay = v
    end,
})

farmTab:CreateButton({
    Name = "Throw Once",
    Description = "Fires a single Throw remote with current T and Hit values",
    Interact = "Throw",
    Callback = function()
        if not isLoaded() then
            Gui:Notify({Title = "TBZ", Content = "Game not loaded yet", Duration = 3})
            return
        end
        local ok = doThrow()
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Throw fired", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Throw failed or not ready", Duration = 3})
        end
    end,
})

farmTab:CreateButton({
    Name = "Equip Best",
    Description = "Sends EquipBest remote to auto-equip your best zombies",
    Interact = "Equip Best",
    Callback = function()
        local ok = doEquipBest()
        if ok then
            Gui:Notify({Title = "TBZ", Content = "EquipBest sent", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "EquipBest failed", Duration = 3})
        end
    end,
})

farmTab:CreateButton({
    Name = "Throw Home",
    Description = "Sends ThrowHome remote to return throw position",
    Interact = "Go Home",
    Callback = function()
        local ok, _ = requestOp("ThrowHome")
        if ok then
            Gui:Notify({Title = "TBZ", Content = "ThrowHome sent", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "ThrowHome failed", Duration = 3})
        end
    end,
})

local trainTab = Window:CreateTab("Training", "rbxassetid://7734055357")
tabs.Training = trainTab

trainTab:CreateSection({Name = "Bench Training", Description = "Automate bench press reps for XP and strength"})

trainTab:CreateToggle({
    Name = "Auto Bench",
    Description = "Automatically starts bench, does reps, and stops. Uses BenchStart, Rep, BenchStop remotes",
    Flag = "TBZ_AutoBench",
    CurrentValue = false,
    Callback = function(on)
        state.autoBench = on
        setLoop("AutoBench", on, function()
            return math.max(state.benchDelay * state.benchReps + 2, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoBench then return end
            if not isLoaded() then return end
            doBenchCycle()
        end)
    end,
})

trainTab:CreateSlider({
    Name = "Reps Per Session",
    Description = "Number of Rep remotes to fire per bench session",
    Range = {1, 20},
    Increment = 1,
    CurrentValue = 5,
    Suffix = " reps",
    Flag = "TBZ_BenchReps",
    Callback = function(v)
        state.benchReps = math.floor(v)
    end,
})

trainTab:CreateSlider({
    Name = "Rep Interval",
    Description = "Seconds between each rep during bench",
    Range = {0.5, 5},
    Increment = 0.25,
    CurrentValue = 1.0,
    Suffix = "s",
    Flag = "TBZ_BenchDelay",
    Callback = function(v)
        state.benchDelay = v
    end,
})

trainTab:CreateButton({
    Name = "Bench Once",
    Description = "Runs one full bench cycle: BenchStart, reps, BenchStop",
    Interact = "Bench",
    Callback = function()
        if not isLoaded() then
            Gui:Notify({Title = "TBZ", Content = "Game not loaded yet", Duration = 3})
            return
        end
        local ok = doBenchCycle()
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Bench cycle completed", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Bench cycle failed", Duration = 3})
        end
    end,
})

trainTab:CreateSection({Name = "Progress", Description = "Track your training progress"})

local _, _, _, trainGoalCtrl = trainTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
nextGoalParagraph = trainGoalCtrl

local shopTab = Window:CreateTab("Shop", "rbxassetid://7733988054")
tabs.Shop = shopTab

shopTab:CreateSection({Name = "Brain Shop", Description = "Buy and equip brain tiers"})

shopTab:CreateToggle({
    Name = "Auto Buy Brain",
    Description = "Automatically buys the next brain tier when affordable. Uses BuyBrain remote with tier number",
    Flag = "TBZ_AutoBuyBrain",
    CurrentValue = false,
    Callback = function(on)
        state.autoBuyBrain = on
        setLoop("AutoBuyBrain", on, function()
            return math.max(3, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoBuyBrain then return end
            if not isLoaded() then return end
            local equipped = getEquipped()
            local target = state.buyBrainTarget
            if equipped < target then
                local nextTier = equipped + 1
                doBuyBrain(nextTier)
            end
        end)
    end,
})

shopTab:CreateSlider({
    Name = "Target Brain Tier",
    Description = "Stop buying brains after reaching this tier",
    Range = {1, 12},
    Increment = 1,
    CurrentValue = 6,
    Suffix = "",
    Flag = "TBZ_BrainTarget",
    Callback = function(v)
        state.buyBrainTarget = math.floor(v)
    end,
})

shopTab:CreateButton({
    Name = "Buy Next Brain",
    Description = "Buys the next brain tier immediately",
    Interact = "Buy",
    Callback = function()
        local equipped = getEquipped()
        local nextTier = equipped + 1
        local ok = doBuyBrain(nextTier)
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Bought brain tier " .. nextTier, Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Failed to buy brain tier " .. nextTier, Duration = 3})
        end
    end,
})

shopTab:CreateButton({
    Name = "Equip Best",
    Description = "Sends EquipBest to auto-equip best zombies on plot",
    Interact = "Equip",
    Callback = function()
        doEquipBest()
    end,
})

shopTab:CreateSection({Name = "Pen Upgrades", Description = "Expand your zombie pen capacity"})

shopTab:CreateToggle({
    Name = "Auto Buy Pen",
    Description = "Automatically buys pen upgrades when affordable. Uses BuyPen remote",
    Flag = "TBZ_AutoBuyPen",
    CurrentValue = false,
    Callback = function(on)
        state.autoBuyPen = on
        setLoop("AutoBuyPen", on, function()
            return math.max(5, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoBuyPen then return end
            if not isLoaded() then return end
            doBuyPen()
        end)
    end,
})

shopTab:CreateButton({
    Name = "Buy Pen Upgrade",
    Description = "Buys one pen upgrade immediately",
    Interact = "Buy Pen",
    Callback = function()
        local ok = doBuyPen()
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Pen upgraded", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Pen upgrade failed or not affordable", Duration = 3})
        end
    end,
})

shopTab:CreateSection({Name = "Bench Upgrades", Description = "Upgrade your bench for better training"})

shopTab:CreateToggle({
    Name = "Auto Buy Bench",
    Description = "Automatically buys bench upgrades when affordable. Uses BuyBench remote",
    Flag = "TBZ_AutoBuyBench",
    CurrentValue = false,
    Callback = function(on)
        state.autoBuyBench = on
        setLoop("AutoBuyBench", on, function()
            return math.max(5, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoBuyBench then return end
            if not isLoaded() then return end
            doBuyBench()
        end)
    end,
})

shopTab:CreateButton({
    Name = "Buy Bench Upgrade",
    Description = "Buys one bench upgrade immediately",
    Interact = "Buy Bench",
    Callback = function()
        local ok = doBuyBench()
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Bench upgraded", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Bench upgrade failed or not affordable", Duration = 3})
        end
    end,
})

shopTab:CreateSection({Name = "Potions", Description = "Buy potions from the store"})

local potionDropdown = shopTab:CreateDropdown({
    Name = "Potion",
    Description = "Select a potion to buy. Options from verified potion keys",
    Options = {"Cash", "Luck", "Train", "HCash", "HLuck", "HTrain"},
    CurrentOption = "Cash",
    MultipleOptions = false,
    Flag = "TBZ_PotionSelect",
    Callback = function(opt)
    end,
})

shopTab:CreateButton({
    Name = "Buy Selected Potion",
    Description = "Sends Buy remote with selected potion Key. Uses Buy remote with {Key=string}",
    Interact = "Buy Potion",
    Callback = function()
        local selected = "Cash"
        if potionDropdown and potionDropdown.State then
            local s = potionDropdown.State
            if type(s) == "string" and s ~= "" then
                selected = s
            end
        end
        local ok, result = requestOp("Buy", {Key = selected})
        if ok and type(result) == "table" and result.ok then
            Gui:Notify({Title = "TBZ", Content = "Bought potion: " .. selected, Duration = 2})
        else
            local msg = "Failed to buy potion"
            if type(result) == "table" and result.msg then
                msg = result.msg
            end
            Gui:Notify({Title = "TBZ", Content = msg, Duration = 3})
        end
    end,
})

shopTab:CreateSection({Name = "Lucky Throws", Description = "Buy lucky throw boosts"})

shopTab:CreateButton({
    Name = "Buy Lucky1",
    Description = "Buys the Lucky1 product via Buy remote",
    Interact = "Buy Lucky",
    Callback = function()
        local ok, result = requestOp("Buy", {Key = "Lucky1"})
        if ok and type(result) == "table" and result.ok then
            Gui:Notify({Title = "TBZ", Content = "Bought Lucky1", Duration = 2})
        else
            local msg = "Failed to buy Lucky1"
            if type(result) == "table" and result.msg then
                msg = result.msg
            end
            Gui:Notify({Title = "TBZ", Content = msg, Duration = 3})
        end
    end,
})

local sellTab = Window:CreateTab("Sell", "rbxassetid://7734131773")
tabs.Sell = sellTab

sellTab:CreateSection({Name = "Sell Zombies", Description = "Sell placed or backpack zombies for money"})

sellTab:CreateToggle({
    Name = "Auto Sell Placed",
    Description = "Automatically sells all placed zombies on your plot. Uses SellPlot remote",
    Flag = "TBZ_AutoSellPlaced",
    CurrentValue = false,
    Callback = function(on)
        state.autoSellPlaced = on
        setLoop("AutoSellPlaced", on, function()
            return math.max(state.sellDelay + 1, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoSellPlaced then return end
            if not isLoaded() then return end
            doSellPlaced()
        end)
    end,
})

sellTab:CreateSlider({
    Name = "Sell Delay",
    Description = "Seconds between selling each zombie",
    Range = {0.5, 5},
    Increment = 0.5,
    CurrentValue = 1.0,
    Suffix = "s",
    Flag = "TBZ_SellDelay",
    Callback = function(v)
        state.sellDelay = v
    end,
})

sellTab:CreateButton({
    Name = "Sell All Placed",
    Description = "Sells all currently placed zombies once",
    Interact = "Sell All",
    Callback = function()
        local sold = doSellPlaced()
        if sold then
            Gui:Notify({Title = "TBZ", Content = "Sell cycle completed", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "No placed zombies to sell", Duration = 3})
        end
    end,
})

sellTab:CreateButton({
    Name = "Sell All Backpack",
    Description = "Sends SellAll remote to sell all unplaced non-egg zombies",
    Interact = "Sell Backpack",
    Callback = function()
        local ok, result = requestOp("SellAll")
        if ok and type(result) == "table" and result.ok then
            Gui:Notify({Title = "TBZ", Content = "Sold all backpack zombies", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "SellAll failed", Duration = 3})
        end
    end,
})

local teleportTab = Window:CreateTab("Teleport", "rbxassetid://7734100315")
tabs.Teleport = teleportTab

teleportTab:CreateSection({Name = "Movement Method", Description = "Configure how the character moves to destinations"})

teleportTab:CreateDropdown({
    Name = "Movement Method",
    Description = "Select how the character moves: instant teleport, smooth tween, or walking",
    Options = {"Teleport", "Tween", "Click To Move"},
    CurrentOption = "Teleport",
    MultipleOptions = false,
    Flag = "TBZ_MoveMethod",
    Callback = function(opt)
        if type(opt) == "string" then
            state.moveMethod = opt
        end
    end,
})

teleportTab:CreateSlider({
    Name = "Tween Speed",
    Description = "Speed in studs per second for Tween movement method",
    Range = {10, 200},
    Increment = 5,
    CurrentValue = 50,
    Suffix = " studs/s",
    Flag = "TBZ_TweenSpeed",
    Callback = function(v)
        state.tweenSpeed = v
    end,
})

teleportTab:CreateSlider({
    Name = "Arrival Distance",
    Description = "How close the character needs to be to consider arrival",
    Range = {1, 10},
    Increment = 0.5,
    CurrentValue = 3,
    Suffix = " studs",
    Flag = "TBZ_ArrivalDist",
    Callback = function(v)
        state.arrivalDist = v
    end,
})

teleportTab:CreateSlider({
    Name = "Move Timeout",
    Description = "Maximum seconds to attempt movement before giving up",
    Range = {3, 30},
    Increment = 1,
    CurrentValue = 10,
    Suffix = "s",
    Flag = "TBZ_MoveTimeout",
    Callback = function(v)
        state.moveTimeout = v
    end,
})

teleportTab:CreateSection({Name = "Click Destination", Description = "Click on the world to set a movement destination"})

teleportTab:CreateToggle({
    Name = "Click Destination",
    Description = "When ON, clicking the world sets a destination and moves there. OFF by default to not interfere with gameplay",
    Flag = "TBZ_ClickDest",
    CurrentValue = false,
    Callback = function(on)
        state.clickDest = on
        if not on then
            cancelMoveJob("ManualClick")
            hideDestMarker()
        end
    end,
})

teleportTab:CreateToggle({
    Name = "Show Destination Marker",
    Description = "Shows a neon marker at the click destination",
    Flag = "TBZ_ShowMarker",
    CurrentValue = true,
    Callback = function(on)
        state.showMarker = on
        if not on then
            hideDestMarker()
        end
    end,
})

teleportTab:CreateToggle({
    Name = "Use Pathfinding",
    Description = "Uses PathfindingService for Click To Move method instead of direct MoveTo",
    Flag = "TBZ_UsePathfinding",
    CurrentValue = false,
    Callback = function(on)
        state.usePathfinding = on
    end,
})

teleportTab:CreateButton({
    Name = "Move To Selected",
    Description = "Moves the character to the current move target using the selected method",
    Interact = "Move",
    Callback = function()
        if not state.moveTarget then
            Gui:Notify({Title = "TBZ", Content = "No destination set. Use Click Destination", Duration = 3})
            return
        end
        submitMoveJob("ManualButton", 50, state.moveTarget, nil)
    end,
})

teleportTab:CreateButton({
    Name = "Cancel Movement",
    Description = "Cancels any pending manual movement job",
    Interact = "Cancel",
    Callback = function()
        cancelMoveJob("ManualClick")
        cancelMoveJob("ManualButton")
        hideDestMarker()
        if currentTween then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
        end
        Gui:Notify({Title = "TBZ", Content = "Movement cancelled", Duration = 2})
    end,
})

teleportTab:CreateSection({Name = "Locations", Description = "Teleport to known game locations"})

teleportTab:CreateButton({
    Name = "Teleport To Plot",
    Description = "Moves to your assigned plot origin position",
    Interact = "Go",
    Callback = function()
        local origin = getPlotOrigin()
        if not origin then
            Gui:Notify({Title = "TBZ", Content = "Could not find plot origin", Duration = 3})
            return
        end
        submitMoveJob("PlotTP", 10, origin + Vector3.new(0, 3, 0), nil)
    end,
})

teleportTab:CreateButton({
    Name = "Teleport To Sell Booth",
    Description = "Moves to the sell booth area",
    Interact = "Go",
    Callback = function()
        local sellBooth = resolve(workspace, "SellBooth", "RingSpot")
        if sellBooth and sellBooth:IsA("BasePart") then
            submitMoveJob("SellTP", 10, sellBooth.Position + Vector3.new(0, 3, 0), nil)
        else
            Gui:Notify({Title = "TBZ", Content = "Sell booth not found", Duration = 3})
        end
    end,
})

teleportTab:CreateButton({
    Name = "Teleport To Craft Machine",
    Description = "Moves to the craft machine location",
    Interact = "Go",
    Callback = function()
        local craft = resolve(workspace, "CraftMachine", "PromptSpot")
        if craft and craft:IsA("BasePart") then
            submitMoveJob("CraftTP", 10, craft.Position + Vector3.new(0, 3, 0), nil)
        else
            Gui:Notify({Title = "TBZ", Content = "Craft machine not found", Duration = 3})
        end
    end,
})

teleportTab:CreateButton({
    Name = "Teleport To Fuse Machine",
    Description = "Moves to the fuse machine location",
    Interact = "Go",
    Callback = function()
        local fuse = resolve(workspace, "FuseMachine", "PromptSpot")
        if fuse and fuse:IsA("BasePart") then
            submitMoveJob("FuseTP", 10, fuse.Position + Vector3.new(0, 3, 0), nil)
        else
            Gui:Notify({Title = "TBZ", Content = "Fuse machine not found", Duration = 3})
        end
    end,
})

local progressTab = Window:CreateTab("Auto Progress", "rbxassetid://7734090771")
tabs.Progress = progressTab

progressTab:CreateSection({Name = "Master Automation", Description = "Full progression loop following the game dependency chain"})

progressTab:CreateToggle({
    Name = "Auto Progress",
    Description = "Master toggle: throws, places, sells, buys upgrades, benches in dependency order. Uses shared action modules",
    Flag = "TBZ_AutoProgress",
    CurrentValue = false,
    Callback = function(on)
        state.autoProgress = on
        setLoop("AutoProgress", on, function()
            return math.max(state.progressDelay, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoProgress then return end
            if not isLoaded() then return end
            doAutoProgress()
        end)
    end,
})

progressTab:CreateSlider({
    Name = "Progress Loop Delay",
    Description = "Seconds between each auto progress cycle",
    Range = {1, 15},
    Increment = 0.5,
    CurrentValue = 2.0,
    Suffix = "s",
    Flag = "TBZ_ProgressDelay",
    Callback = function(v)
        state.progressDelay = v
    end,
})

progressTab:CreateToggle({
    Name = "Auto Equip Best",
    Description = "Periodically sends EquipBest to keep best zombies placed",
    Flag = "TBZ_AutoEquipBest",
    CurrentValue = false,
    Callback = function(on)
        state.autoEquipBest = on
        setLoop("AutoEquipBest", on, function()
            return math.max(10, RemoteSchema.Request.minInterval)
        end, function()
            if not state.autoEquipBest then return end
            if not isLoaded() then return end
            doEquipBest()
        end)
    end,
})

progressTab:CreateSection({Name = "Next Goal", Description = "Computed from live attributes and GameData formulas"})

local _, _, _, goalCtrl = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
if not nextGoalParagraph then
    nextGoalParagraph = goalCtrl
end

local utilsTab = Window:CreateTab("Utils", "rbxassetid://7734080034")
tabs.Utils = utilsTab

utilsTab:CreateSection({Name = "Controls", Description = "Global automation controls"})

utilsTab:CreateButton({
    Name = "Stop All Automation",
    Description = "Stops every running automation toggle and clears all queued movement jobs",
    Interact = "Stop All",
    Callback = function()
        bumpAll()
        state.autoThrow = false
        state.autoPlace = false
        state.autoSellPlaced = false
        state.autoBuyBrain = false
        state.autoBuyPen = false
        state.autoBuyBench = false
        state.autoBench = false
        state.autoEquipBest = false
        state.autoProgress = false
        moveQueue = {}
        moveBusy = false
        if currentTween then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
        end
        hideDestMarker()
        Gui:Notify({Title = "TBZ", Content = "All automation stopped", Duration = 3})
    end,
})

utilsTab:CreateButton({
    Name = "Refresh State",
    Description = "Sends GetState remote to refresh local zombie data",
    Interact = "Refresh",
    Callback = function()
        local ok, result = requestOp("GetState")
        if ok and type(result) == "table" and result.ok then
            Gui:Notify({Title = "TBZ", Content = "State refreshed", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "GetState failed", Duration = 3})
        end
    end,
})

utilsTab:CreateButton({
    Name = "Check Trade Status",
    Description = "Sends Trade Status remote to check trade state",
    Interact = "Check",
    Callback = function()
        local tradeRemote = resolvedRemotes.Trade
        if not tradeRemote then
            Gui:Notify({Title = "TBZ", Content = "Trade remote not found", Duration = 3})
            return
        end
        local ok, result = fire(tradeRemote, "Status")
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Trade status checked", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Trade status failed", Duration = 3})
        end
    end,
})

utilsTab:CreateSection({Name = "Tutorial", Description = "Tutorial step control"})

utilsTab:CreateButton({
    Name = "Complete Tutorial Step",
    Description = "Sends Tut remote with next step number. Steps seen in log: 3, 4, 5, 6",
    Interact = "Next Step",
    Callback = function()
        local guide = getAttr("Guide") or 0
        local nextStep = guide + 1
        if nextStep > 10 then
            Gui:Notify({Title = "TBZ", Content = "Tutorial appears complete", Duration = 3})
            return
        end
        local ok, result = requestOp("Tut", nextStep)
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Tutorial step " .. nextStep .. " sent", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "Tutorial step failed", Duration = 3})
        end
    end,
})

utilsTab:CreateSection({Name = "Power", Description = "Throw power configuration"})

utilsTab:CreateSlider({
    Name = "Set Power Use",
    Description = "Sets the PowerUse value via SetPowerUse remote. 0 means use max power",
    Range = {0, 200},
    Increment = 1,
    CurrentValue = 0,
    Suffix = "",
    Flag = "TBZ_PowerUse",
    Callback = function(v)
    end,
})

utilsTab:CreateButton({
    Name = "Apply Power",
    Description = "Sends SetPowerUse remote with the slider value",
    Interact = "Apply",
    Callback = function()
        local val = 0
        local ok, result = requestOp("SetPowerUse", val)
        if ok then
            Gui:Notify({Title = "TBZ", Content = "Power set", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "SetPowerUse failed", Duration = 3})
        end
    end,
})

local expTab = Window:CreateTab("Experimental", "rbxassetid://7733926630")
tabs.Experimental = expTab

expTab:CreateSection({Name = "Warning", Description = "These features may be rejected by the server or cause desync"})

expTab:CreateToggle({
    Name = "Rapid Throw",
    Description = "EXPERIMENTAL: Throws with minimal delay. May be rejected by server validation",
    Flag = "TBZ_RapidThrow",
    CurrentValue = false,
    Callback = function(on)
        setLoop("RapidThrow", on, function()
            return math.max(0.15, RemoteSchema.Request.minInterval)
        end, function()
            if not isLoaded() then return end
            doThrow()
        end)
    end,
})

expTab:CreateButton({
    Name = "Force ZMNeed",
    Description = "EXPERIMENTAL: Fires ZMNeed with empty array. May cause model reload",
    Interact = "Fire",
    Callback = function()
        local zmRemote = resolvedRemotes.ZMNeed
        if not zmRemote then
            Gui:Notify({Title = "TBZ", Content = "ZMNeed remote not found", Duration = 3})
            return
        end
        fire(zmRemote, {})
        Gui:Notify({Title = "TBZ", Content = "ZMNeed fired with empty array", Duration = 2})
    end,
})

expTab:CreateButton({
    Name = "X2Tap",
    Description = "EXPERIMENTAL: Sends X2Tap remote with value from spy log. Purpose unverified",
    Interact = "Send",
    Callback = function()
        local ok, result = requestOp("X2Tap", GameData.Inferred.X2TapValue)
        if ok then
            Gui:Notify({Title = "TBZ", Content = "X2Tap sent", Duration = 2})
        else
            Gui:Notify({Title = "TBZ", Content = "X2Tap failed", Duration = 3})
        end
    end,
})

local foundCount = 0
local missingCount = 0
local missingNames = {}
for name, schema in pairs(RemoteSchema) do
    if resolvedRemotes[name] then
        foundCount = foundCount + 1
    else
        missingCount = missingCount + 1
        if #missingNames < 3 then
            table.insert(missingNames, name)
        end
    end
end

local notifyMsg = "Remotes resolved: " .. foundCount .. "/" .. (foundCount + missingCount)
if missingCount > 0 then
    notifyMsg = notifyMsg .. ". Missing: " .. table.concat(missingNames, ", ")
end
Gui:Notify({Title = "TBZ Framework", Content = notifyMsg, Duration = 5})

local function unload()
    bumpAll()
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    connections = {}
    for _, c in ipairs(statConnHolder) do
        pcall(function() c:Disconnect() end)
    end
    statConnHolder = {}
    moveQueue = {}
    moveBusy = false
    if currentTween then
        pcall(function() currentTween:Cancel() end)
        currentTween = nil
    end
    if destMarker then
        pcall(function() destMarker:Destroy() end)
        destMarker = nil
    end
    state.autoThrow = false
    state.autoPlace = false
    state.autoSellPlaced = false
    state.autoBuyBrain = false
    state.autoBuyPen = false
    state.autoBuyBench = false
    state.autoBench = false
    state.autoEquipBest = false
    state.autoProgress = false
    state.clickDest = false
end

return {
    Tabs = tabs,
    Unload = unload,
}

end

return Framework