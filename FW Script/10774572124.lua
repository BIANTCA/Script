local Framework = {}
function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local PathfindingService = game:GetService("PathfindingService")
    local LocalPlayer = Players.LocalPlayer

    local CONST = {
        THROW_DELAY = 1.0,
        THROW_T = 1.05,
        THROW_HIT = 0.95,
        SEQUENCE_LOCK = 20,
        STATS_REFRESH = 0.7,
        MOVE_SCHED = 0.05,
        CHAR_CTRL = 1.0,
        TWEEN_SPEED = 40,
        ARRIVAL_DISTANCE = 3,
        MOVE_TIMEOUT = 10,
        ATTR_LINE_LIMIT = 150,
        THROW_CYCLE_COUNT = 5,
        THROW_CYCLE_WAIT = 0.25,
    }

    local throwCycleCount = CONST.THROW_CYCLE_COUNT

    local connections = {}
    local generation = {}
    local toggleObjects = {}
    local lastFire = {}
    local buttonDebounce = {}
    local missingNotified = {}
    local schedulerQueue = {}
    local schedulerCurrent = nil
    local schedulerOrigin = nil
    local characterRegs = {}
    local actionLocks = {}
    local movementTween = nil
    local destMarker = nil
    local statDirty = false
    local statListeners = {}
    local statSetupDone = false
    local lastDestNotify = 0
    local tabs = {}
    local lsController = nil
    local attrController = nil
    local nextGoalController = nil
    local signalController = nil

    local GameData = {
        Zombies = {
            Yeti = {Name = "Zombie Yeti", RemoteName = "-Zombie Yeti", Shrine = true},
            Cyclops = {Name = "Zombie Cyclops", RemoteName = "-Zombie Cyclops"},
            Minotaur = {Name = "Zombie Minotaur", RemoteName = "-Zombie Minotaur"},
            Poseidon = {Name = "Zombie Poseidon", RemoteName = "-Zombie Poseidon"},
            Ares = {Name = "Zombie Ares", RemoteName = "-Zombie Ares"},
            UndeadRex = {Name = "Undead Rex", RemoteName = "-Zombie Rex", Boss = true},
            RushWarlord = {Name = "RushWarlord", RemoteName = "-Zombie Warlord", Rush = true},
            ZombieHand = {Name = "Zombie Hand", AdminBench = true},
            Zeus = {Name = "Zombie Zeus", OlyCine = true},
            ToySoldier = {Name = "Zombie Toy Soldier", Model = true, KeySpin = true},
            Reindeer = {Name = "Zombie Reindeer", RemoteName = "-Zombie Reindeer"},
            Penguin = {Name = "Zombie Penguin", RemoteName = "-Zombie Penguin"},
            Walrus = {Name = "Zombie Walrus", RemoteName = "-Zombie Walrus"},
            HockeyPlayer = {Name = "Zombie Hockey Player", RemoteName = "-Zombie Hockey Player"},
        },
        ZombiePresets = {
            {Title = "Yeti Group", List = {"-Zombie Yeti", "-Zombie Cyclops", "-Zombie Minotaur"}},
            {Title = "Poseidon Group", List = {"-Zombie Poseidon", "-Zombie Ares"}},
            {Title = "Winter Group", List = {"-Zombie Reindeer", "-Zombie Penguin", "-Zombie Walrus", "-Zombie Hockey Player"}},
        },
        Products = {
            Offline2x = {Key = "Offline2x"},
            Lucky1 = {Key = "Lucky1"},
        },
        BrainTiers = {Observed = {2, 3, 5, 6}},
        Plot = {
            Place = "Place",
            SellPlot = "SellPlot",
            SellAll = "SellAll",
            PlotAttribute = "Plot",
        },
        Attributes = {
            Names = {
                "AbuseBought", "AbuseShopEnds", "Advent", "AdminCountdownEnds",
                "BakeBrain", "BakeBrains", "BakeBuys", "BakeCoins", "BakeGBrain",
                "BakeGBrainOn", "BakeGPot", "BakeGinger", "BakeLPot", "BakeLuckEnds",
                "BakeMiles", "BakePet", "BakePets", "BakeQ", "BakeSPot",
                "BakeStyle", "BakeThrow", "BakeThrows", "Bench", "BestDist",
                "BoardMe_TBZ_HordeWaves", "BoardMe_TBZ_HordeWavesOly",
                "BoardMe_TBZ_Luckiest", "BoardMe_TBZ_MostZombies", "BoardMe_TBZ_TopIncome",
                "BossHealth", "BossState", "CarriedBy", "Carrying", "CraftPity", "Equipped",
                "Flying", "Frag_ANUBIS", "Frag_ATLAS", "Frag_CHRONO", "Frag_HADES", "Frag_ZEUS",
                "FreeClaimed", "FriendCount", "FriendLuck", "FriendThrown",
                "GRBuys", "GRGifts", "GRHidden", "GRPets", "GRPoints",
                "GiftClaimed", "GodFragments", "Guide", "HBIntroDone", "HBReplay",
                "HordeAFK", "HordeBest", "HordeBestOly", "HordeBundle", "HordeGems",
                "HordeYardOpen", "Income", "InThrow", "IntroCine", "Level", "Loaded",
                "LuckyThrows", "MayorKeys", "Money", "NewMapsSoon", "OlyCine",
                "Owned", "Painting", "PenCap", "Plot", "PotN_Cash",
                "PotN_HCash", "PotN_HLuck", "PotN_HTrain", "PotN_Luck", "PotN_Train",
                "PotT_Cash", "PotT_HCash", "PotT_HLuck", "PotT_HTrain", "PotT_Luck",
                "PotT_Train", "Power", "PowerUse", "Rebirths", "RushGot",
                "RushN", "SNState", "SetMine", "SetMusic", "SetOthers", "SetSfx",
                "SetTrades", "Shrine", "Skin", "StarterBought", "StarterEnds",
                "TBZ_LoadDone", "TBZ_LoadLifting", "TBZ_LoadPct", "Throws", "Title",
                "Trail", "VBStart", "VBState", "VaultIntro", "VaultIntroDone", "WB", "XP",
                "XPNeed", "ZTokens", "InHorde", "HeldZ", "InSnipe",
            },
            Leaderstats = {"Money", "Money/s", "Throw Power"},
            Workspace = {"TBZ_MetroT", "TBZ_CraftUI", "TBZ_AdventDay", "TBZ_LimFix", "TBZ_OlyT", "TBZ_ForceLowEnd", "TBZ_ForceTouch", "TBZ_DevNeed", "BakeStallOpen", "BakeForceEnds", "AdminBenchEnds", "AbuseShopEnds"},
        },
        Abuse = {
            Vendor = {X = 96, Y = 0, Z = -43},
        },
        RemoteCallPatterns = {
            RequestActions = {
                "Hold", "Place", "Throw", "ThrowOpen", "ThrowHome", "GetState",
                "BuyBrain", "BuyPen", "BuyBench", "BenchStart", "BenchStop",
                "EquipBest", "Equip", "SellPlot", "SellAll", "Buy", "LineHide", "Tut",
                "Rep", "X2Tap", "SetPowerUse", "PickUp", "EquipCos", "CarryAsk",
                "CarryAnswer", "Rebirth", "AbuseBuy", "Fuse",
            },
            OtherRemotes = {"ZMNeed", "Trade", "Event", "Advent", "Admin", "Craft", "Fuse", "GradeRF", "GradeRE", "Gift", "Horde"},
        },
    }

    local RemoteSchema = {
        Request = {
            Path = "ReplicatedStorage.TBZ.Remotes.Request",
            Kind = "RemoteFunction",
            Dir = "ClientToServer",
            MinInterval = 0.1,
            Status = "verified",
            Actions = {
                Hold = {MinInterval = 0.1, Status = "verified"},
                Place = {MinInterval = 0.1, Status = "verified"},
                Throw = {MinInterval = 0.5, Status = "verified"},
                ThrowOpen = {MinInterval = 0.3, Status = "verified"},
                ThrowHome = {MinInterval = 0.3, Status = "verified"},
                GetState = {MinInterval = 0.5, Status = "verified"},
                BuyBrain = {MinInterval = 0.3, Status = "verified"},
                BuyPen = {MinInterval = 0.3, Status = "verified"},
                BuyBench = {MinInterval = 0.3, Status = "verified"},
                BenchStart = {MinInterval = 0.3, Status = "verified"},
                BenchStop = {MinInterval = 0.3, Status = "verified"},
                EquipBest = {MinInterval = 0.3, Status = "verified"},
                Equip = {MinInterval = 0.2, Status = "verified"},
                SellPlot = {MinInterval = 0.3, Status = "verified"},
                SellAll = {MinInterval = 1.0, Status = "verified"},
                Buy = {MinInterval = 0.5, Status = "verified"},
                LineHide = {MinInterval = 0.1, Status = "verified"},
                Tut = {MinInterval = 0.2, Status = "verified"},
                Rep = {MinInterval = 0.3, Status = "verified"},
                X2Tap = {MinInterval = 0.3, Status = "verified"},
                SetPowerUse = {MinInterval = 0.2, Status = "verified"},
                PickUp = {MinInterval = 0.3, Status = "found in files not in spy log"},
                EquipCos = {MinInterval = 0.3, Status = "found in files not in spy log"},
                CarryAsk = {MinInterval = 0.5, Status = "found in files not in spy log"},
                CarryAnswer = {MinInterval = 0.5, Status = "found in files not in spy log"},
                Rebirth = {MinInterval = 1.0, Status = "found in files not in spy log"},
                AbuseBuy = {MinInterval = 0.5, Status = "found in files not in spy log"},
                Fuse = {MinInterval = 1.0, Status = "found in files not in spy log"},
            },
        },
        ZMNeed = {Path = "ReplicatedStorage.TBZ.Remotes.ZMNeed", Kind = "RemoteEvent", Dir = "ClientToServer", MinInterval = 1.0, Status = "verified"},
        Trade = {Path = "ReplicatedStorage.TBZ.Remotes.Trade", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "partially verified"},
        Event = {Path = "ReplicatedStorage.TBZ.Remotes.Event", Kind = "RemoteEvent", Dir = "ServerToClient", MinInterval = 0.1, Status = "found in files not in spy log"},
        Advent = {Path = "ReplicatedStorage.TBZ.Remotes.Advent", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 0.5, Status = "partially verified"},
        Admin = {Path = "ReplicatedStorage.TBZ.Remotes.Admin", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "unverified"},
        Craft = {Path = "ReplicatedStorage.TBZ.Remotes.Craft", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "unverified"},
        Fuse = {Path = "ReplicatedStorage.TBZ.Remotes.Fuse", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "unverified"},
        GradeRF = {Path = "ReplicatedStorage.TBZ.Remotes.GradeRF", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "unverified"},
        GradeRE = {Path = "ReplicatedStorage.TBZ.Remotes.GradeRE", Kind = "RemoteEvent", Dir = "Unknown", MinInterval = 1.0, Status = "unverified"},
        Gift = {Path = "ReplicatedStorage.TBZ.Remotes.Gift", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "unverified"},
        Horde = {Path = "ReplicatedStorage.TBZ.Remotes.Horde", Kind = "RemoteFunction", Dir = "ClientToServer", MinInterval = 1.0, Status = "unverified"},
    }

    local state = {
        autoThrow = false,
        autoEquip = false,
        autoSellAll = false,
        brainTier = 2,
        selectedProduct = "Lucky1",
        equipUid = nil,
        sellPlotIndex = 1,
        placeUid = nil,
        placeX = 0,
        placeZ = 20,
        zmPresetTitle = "Yeti Group",
        moveMethod = "Teleport",
        clickDest = false,
        showMarker = true,
        usePathfinding = false,
        targetX = 0,
        targetZ = 20,
        attrSearch = "",
        throwCycles = 5,
    }

    local function resolve(root, ...)
        local current = root
        for _, segment in ipairs({...}) do
            if typeof(current) ~= "Instance" then
                return nil
            end
            current = current:FindFirstChild(segment)
            if not current then
                return nil
            end
        end
        return current
    end

    local function fire(remote, ...)
        if not remote then
            return false, nil
        end
        local args = {...}
        if remote:IsA("RemoteFunction") then
            local ok, result = pcall(function()
                return remote:InvokeServer(table.unpack(args))
            end)
            return ok, result
        elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            local ok = pcall(function()
                remote:FireServer(table.unpack(args))
            end)
            return ok, nil
        end
        return false, nil
    end

    local function getCharacter()
        local char = LocalPlayer.Character
        if not char then
            return nil, nil, nil
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then
            return nil, nil, nil
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then
            return nil, nil, nil
        end
        return char, hum, root
    end

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        local gen = generation[name]
        task.spawn(function()
            while generation[name] == gen and isActive() do
                pcall(fn)
                local interval = intervalFn()
                task.wait(math.max(interval, 0.05))
            end
        end)
    end

    local function formatNumber(n)
        if typeof(n) ~= "number" then
            return tostring(n)
        end
        local neg = n < 0
        local abs = math.abs(n)
        local s = string.format("%.0f", abs)
        local out = ""
        local len = #s
        for i = 1, len do
            if i > 1 and (len - i + 1) % 3 == 0 then
                out = out .. ","
            end
            out = out .. string.sub(s, i, i)
        end
        if neg then
            return "-" .. out
        end
        return out
    end

    local function debounceButton(key, cooldown)
        local now = os.clock()
        if now - (buttonDebounce[key] or 0) < cooldown then
            return false
        end
        buttonDebounce[key] = now
        return true
    end

    local function markDirty()
        statDirty = true
    end

    local function tryLock(name, owner, timeout)
        local lock = actionLocks[name]
        local now = os.clock()
        if lock and lock.owner ~= owner and now - lock.at < (timeout or 5) then
            return false
        end
        actionLocks[name] = {owner = owner, at = now}
        return true
    end

    local function unlock(name, owner)
        local lock = actionLocks[name]
        if lock and lock.owner == owner then
            actionLocks[name] = nil
        end
    end

    local function isCutsceneActive()
        local ok, result = pcall(function()
            local bossUI = script.Parent:FindFirstChild("BossUI")
            local rush = script.Parent:FindFirstChild("Rush")
            if bossUI then
                bossUI = require(bossUI)
            end
            if rush then
                rush = require(rush)
            end
            return bossUI and (bossUI.cutOn or (bossUI.hordeCut or bossUI.vicOn)) or (rush and (rush.isCutscene and rush.isCutscene()) or false)
        end)
        return ok and result or false
    end

    local tbzFolder = ReplicatedStorage:FindFirstChild("TBZ")
    if not tbzFolder then
        tbzFolder = ReplicatedStorage:WaitForChild("TBZ", 15)
    end

    local remotesFolder = nil
    if tbzFolder then
        remotesFolder = tbzFolder:FindFirstChild("Remotes")
        if not remotesFolder then
            remotesFolder = tbzFolder:WaitForChild("Remotes", 10)
        end
    end

    local remotes = {}
    local remoteNames = {"Request", "ZMNeed", "Trade", "Event", "Advent", "Admin", "Craft", "Fuse", "GradeRF", "GradeRE", "Gift", "Horde"}

    if remotesFolder then
        for _, nm in ipairs(remoteNames) do
            remotes[nm] = remotesFolder:FindFirstChild(nm)
        end
        connections[#connections + 1] = remotesFolder.ChildAdded:Connect(function(child)
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") or child:IsA("UnreliableRemoteEvent") then
                remotes[child.Name] = child
            end
        end)
    end

    local foundRemotes = 0
    local missingRemotes = {}
    for nm, _ in pairs(RemoteSchema) do
        if remotes[nm] then
            foundRemotes = foundRemotes + 1
        else
            missingRemotes[#missingRemotes + 1] = nm
        end
    end

    local missingText = ""
    for i = 1, math.min(#missingRemotes, 3) do
        missingText = missingText .. (i > 1 and ", " or "") .. missingRemotes[i]
    end
    if #missingRemotes > 3 then
        missingText = missingText .. " +" .. (#missingRemotes - 3) .. " more"
    end

    Gui:Notify({
        Title = "TBZ Health Check",
        Content = foundRemotes .. " remotes found, " .. #missingRemotes .. " missing" .. (#missingRemotes > 0 and (": " .. missingText) or ""),
        Duration = 5,
    })

    local function notifyMissing(key)
        if missingNotified[key] then
            return
        end
        missingNotified[key] = true
        Gui:Notify({Title = "Missing Remote", Content = key .. " is not available", Duration = 4})
    end

    local function requestRemote(action, payload)
        if not remotes.Request then
            notifyMissing("Request")
            return false, nil
        end
        local schema = RemoteSchema.Request.Actions[action]
        if schema and schema.Status == "unverified" then
            return false, nil
        end
        local interval = (schema and schema.MinInterval) or RemoteSchema.Request.MinInterval
        local clockKey = "Req_" .. action
        local now = os.clock()
        if now - (lastFire[clockKey] or -interval) < interval then
            return false, nil
        end
        lastFire[clockKey] = now
        if payload ~= nil then
            return fire(remotes.Request, action, payload)
        end
        return fire(remotes.Request, action)
    end

    local function fireNamed(key, ...)
        if not remotes[key] then
            notifyMissing(key)
            return false, nil
        end
        local schema = RemoteSchema[key]
        if schema and schema.Status == "unverified" then
            return false, nil
        end
        local interval = schema and schema.MinInterval or 0.1
        local clockKey = "Rmt_" .. key
        local now = os.clock()
        if now - (lastFire[clockKey] or -interval) < interval then
            return false, nil
        end
        lastFire[clockKey] = now
        return fire(remotes[key], ...)
    end

    local function cancelTween()
        if movementTween then
            pcall(function()
                movementTween:Cancel()
                movementTween:Destroy()
            end)
            movementTween = nil
        end
    end

    local function moveTo(position, options)
        local char, hum, root = getCharacter()
        if not char or not hum or not root then
            return false
        end
        options = options or {}
        local method = state.moveMethod
        if options.method then
            method = options.method
        end
        local isCancelled = options.isCancelled
        if method == "Teleport" then
            root.CFrame = CFrame.new(position)
            return true
        elseif method == "Tween" then
            cancelTween()
            local dist = (root.Position - position).Magnitude
            local speed = math.max(CONST.TWEEN_SPEED, 1)
            local duration = math.max(dist / speed, 0.1)
            movementTween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
            local done = false
            local tweenConn = movementTween.Completed:Connect(function()
                done = true
            end)
            movementTween:Play()
            local deadline = os.clock() + duration + 1
            while not done and os.clock() < deadline do
                if isCancelled and isCancelled() then
                    tweenConn:Disconnect()
                    cancelTween()
                    return false
                end
                task.wait(0.05)
            end
            tweenConn:Disconnect()
            if not done then
                cancelTween()
                return false
            end
            movementTween = nil
            return true
        elseif method == "Click To Move" then
            local start = os.clock()
            local timeout = math.max(CONST.MOVE_TIMEOUT, 1)
            local nextReissue = start + 1.5
            if state.usePathfinding then
                local path = PathfindingService:CreatePath()
                local computeOk = pcall(function()
                    path:ComputeAsync(root.Position, position)
                end)
                if computeOk and path.Status == Enum.PathStatus.Success then
                    local waypoints = path:GetWaypoints()
                    for _, wp in ipairs(waypoints) do
                        while os.clock() - start < timeout do
                            local _, currentHum, currentRoot = getCharacter()
                            if not currentHum or not currentRoot then
                                return false
                            end
                            if isCancelled and isCancelled() then
                                return false
                            end
                            if (currentRoot.Position - wp.Position).Magnitude <= CONST.ARRIVAL_DISTANCE then
                                break
                            end
                            if os.clock() >= nextReissue then
                                currentHum:MoveTo(wp.Position)
                                nextReissue = os.clock() + 1.5
                            end
                            task.wait(0.1)
                        end
                        if os.clock() - start >= timeout then
                            break
                        end
                    end
                    local _, _, finalRoot = getCharacter()
                    if finalRoot and (finalRoot.Position - position).Magnitude <= CONST.ARRIVAL_DISTANCE * 2 then
                        return true
                    end
                    return moveTo(position, {method = "Tween", isCancelled = isCancelled})
                end
            end
            while os.clock() - start < timeout do
                local _, currentHum, currentRoot = getCharacter()
                if not currentHum or not currentRoot then
                    return false
                end
                if isCancelled and isCancelled() then
                    return false
                end
                if (currentRoot.Position - position).Magnitude <= CONST.ARRIVAL_DISTANCE then
                    return true
                end
                if os.clock() >= nextReissue then
                    currentHum:MoveTo(position)
                    nextReissue = os.clock() + 1.5
                end
                task.wait(0.1)
            end
            return moveTo(position, {method = "Tween", isCancelled = isCancelled})
        end
        return false
    end

    local function jobKey(job)
        return tostring(job.owner) .. "|" .. tostring(job.target or "")
    end

    local function insertScheduled(job)
        job.timeout = job.timeout or 30
        local key = jobKey(job)
        for i = #schedulerQueue, 1, -1 do
            if jobKey(schedulerQueue[i]) == key then
                return
            end
        end
        if job.owner == "ManualClick" then
            for i = #schedulerQueue, 1, -1 do
                if schedulerQueue[i].owner == "ManualClick" then
                    table.remove(schedulerQueue, i)
                end
            end
        end
        if schedulerCurrent and not schedulerCurrent.token.cancelled and job.priority > schedulerCurrent.job.priority then
            schedulerCurrent.token.cancelled = true
            if not schedulerCurrent.job.requeued then
                local requeue = schedulerCurrent.job
                requeue.requeued = true
                table.insert(schedulerQueue, 1, requeue)
            end
        end
        local inserted = false
        for i = #schedulerQueue, 1, -1 do
            if schedulerQueue[i].priority >= job.priority then
                table.insert(schedulerQueue, i + 1, job)
                inserted = true
                break
            end
        end
        if not inserted then
            table.insert(schedulerQueue, 1, job)
        end
    end

    local function cancelScheduled(owner)
        for i = #schedulerQueue, 1, -1 do
            if schedulerQueue[i].owner == owner then
                table.remove(schedulerQueue, i)
            end
        end
        if schedulerCurrent and schedulerCurrent.job.owner == owner then
            schedulerCurrent.token.cancelled = true
        end
    end

    local function applyRegs()
        local char, hum, _ = getCharacter()
        if not char or not hum then
            return
        end
        for _, props in pairs(characterRegs) do
            if props.WalkSpeed then
                hum.WalkSpeed = props.WalkSpeed
            end
            if props.JumpPower then
                hum.JumpPower = props.JumpPower
            end
        end
    end

    local function runFullThrow()
        requestRemote("LineHide", true)
        requestRemote("ThrowOpen")
        task.wait(0.15)
        requestRemote("Throw", {T = CONST.THROW_T, Hit = CONST.THROW_HIT})
        task.wait(0.35)
        local ok, result = requestRemote("GetState")
        if ok and type(result) == "table" and result.Zombies then
            local latest = nil
            for _, z in ipairs(result.Zombies) do
                if type(z) == "table" and z.Uid and (not latest or z.Uid > latest) then
                    latest = z.Uid
                end
            end
            if latest then
                requestRemote("Hold", latest)
                task.wait(0.1)
            end
        end
        requestRemote("LineHide", false)
    end

    local function autoSequence()
        if not tryLock("AutoSequence", "Sequence", CONST.SEQUENCE_LOCK) then
            return
        end
        if isCutsceneActive() then
            unlock("AutoSequence", "Sequence")
            return
        end
        pcall(function()
            local cycles = math.max(1, math.floor(throwCycleCount or CONST.THROW_CYCLE_COUNT))
            for i = 1, cycles do
                if not state.autoThrow then
                    break
                end
                if isCutsceneActive() then
                    break
                end
                runFullThrow()
                if i < cycles then
                    task.wait(CONST.THROW_CYCLE_WAIT)
                end
            end
            if state.autoEquip then
                task.wait(0.2)
                requestRemote("EquipBest")
            end
            if state.autoSellAll then
                task.wait(0.2)
                requestRemote("SellAll")
            end
        end)
        unlock("AutoSequence", "Sequence")
    end

    local function updateNextGoal()
        if not nextGoalController then
            return
        end
        local xp = LocalPlayer:GetAttribute("XP")
        local need = LocalPlayer:GetAttribute("XPNeed")
        local level = LocalPlayer:GetAttribute("Level")
        if typeof(xp) == "number" and typeof(need) == "number" and need > 0 then
            local remaining = math.max(0, need - xp)
            nextGoalController:SetContent("Next Level\nLevel: " .. formatNumber(level or 0) .. "\nXP: " .. formatNumber(xp) .. " / " .. formatNumber(need) .. "\nRemaining: " .. formatNumber(remaining))
        else
            nextGoalController:SetContent("No verified next goal data")
        end
    end

    local function rebuildLeaderstats()
        if not lsController then
            return
        end
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if not ls then
            lsController:SetContent("No data")
            return
        end
        local lines = {}
        for _, child in ipairs(ls:GetChildren()) do
            if child:IsA("ValueBase") then
                local val = child.Value
                local display = val
                if typeof(val) == "number" then
                    display = formatNumber(val)
                end
                lines[#lines + 1] = child.Name .. ": " .. tostring(display)
            end
        end
        table.sort(lines)
        if #lines == 0 then
            lsController:SetContent("No data")
        else
            lsController:SetContent(table.concat(lines, "\n"))
        end
    end

    local function rebuildAttributes()
        if not attrController then
            return
        end
        local attrs = LocalPlayer:GetAttributes()
        if not attrs or next(attrs) == nil then
            attrController:SetContent("No data")
            return
        end
        local needle = string.lower(state.attrSearch or "")
        local lines = {}
        for name, val in pairs(attrs) do
            if needle == "" or string.find(string.lower(name), needle, 1, true) then
                local display = val
                if typeof(val) == "number" then
                    display = formatNumber(val)
                elseif typeof(val) == "boolean" then
                    display = val and "true" or "false"
                elseif typeof(val) == "table" then
                    display = "table"
                elseif typeof(val) == "Instance" then
                    display = "Instance"
                end
                lines[#lines + 1] = name .. " = " .. tostring(display)
            end
        end
        table.sort(lines)
        if #lines > CONST.ATTR_LINE_LIMIT then
            local truncated = {}
            for i = 1, CONST.ATTR_LINE_LIMIT do
                truncated[i] = lines[i]
            end
            truncated[CONST.ATTR_LINE_LIMIT + 1] = "... " .. (#lines - CONST.ATTR_LINE_LIMIT) .. " more"
            lines = truncated
        end
        if #lines == 0 then
            attrController:SetContent("No matching attributes")
        else
            attrController:SetContent(table.concat(lines, "\n"))
        end
    end

    local function setDestinationMarker(position)
        if not state.showMarker then
            if destMarker then
                destMarker.Visible = false
            end
            return
        end
        if not destMarker then
            destMarker = Instance.new("Part")
            destMarker.Name = "TBZ_DestinationMarker"
            destMarker.Anchored = true
            destMarker.CanCollide = false
            destMarker.CanQuery = false
            destMarker.CanTouch = false
            destMarker.CastShadow = false
            destMarker.Material = Enum.Material.Neon
            destMarker.Color = Color3.fromRGB(0, 255, 170)
            destMarker.Size = Vector3.new(1, 0.2, 1)
            destMarker.Transparency = 0.35
            destMarker.Parent = workspace
        end
        destMarker.CFrame = CFrame.new(position)
        destMarker.Visible = true
    end

    local function setupLeaderstats(ls)
        statSetupDone = true
        markDirty()
        for _, child in ipairs(ls:GetChildren()) do
            if child:IsA("ValueBase") then
                local conn = child:GetPropertyChangedSignal("Value"):Connect(markDirty)
                connections[#connections + 1] = conn
                statListeners[child] = conn
            end
        end
        connections[#connections + 1] = ls.ChildAdded:Connect(function(child)
            markDirty()
            if child:IsA("ValueBase") then
                local conn = child:GetPropertyChangedSignal("Value"):Connect(markDirty)
                connections[#connections + 1] = conn
                statListeners[child] = conn
            end
        end)
        connections[#connections + 1] = ls.ChildRemoved:Connect(function(child)
            markDirty()
            if statListeners[child] then
                statListeners[child]:Disconnect()
                statListeners[child] = nil
            end
        end)
    end

    local function attachStatListeners()
        task.spawn(function()
            local ls = LocalPlayer:WaitForChild("leaderstats", 15)
            if ls and not statSetupDone then
                setupLeaderstats(ls)
            end
            if not statSetupDone then
                local watchConn
                watchConn = LocalPlayer.ChildAdded:Connect(function(child)
                    if child.Name == "leaderstats" and not statSetupDone then
                        setupLeaderstats(child)
                        if watchConn then
                            watchConn:Disconnect()
                        end
                    end
                end)
                connections[#connections + 1] = watchConn
            end
            for _, attrName in ipairs(GameData.Attributes.Names) do
                connections[#connections + 1] = LocalPlayer:GetAttributeChangedSignal(attrName):Connect(markDirty)
            end
            markDirty()
        end)
    end

    local function attachSignalListeners()
        if remotes.Event and (remotes.Event:IsA("RemoteEvent") or remotes.Event:IsA("UnreliableRemoteEvent")) then
            connections[#connections + 1] = remotes.Event.OnClientEvent:Connect(function(...)
                local args = {...}
                local content = tostring(args[1] or "Event")
                if #args > 1 then
                    content = content .. " | " .. typeof(args[2])
                end
                if signalController then
                    signalController:SetContent(content)
                end
            end)
        end
    end

    local statTab = Window:CreateTab("Statistics", "rbxassetid://7799250894")
    tabs[#tabs + 1] = statTab
    statTab:CreateSection({Name = "Live Data", Description = "Read only player statistics and attributes"})

    local _, _, _, lsCtrl = statTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
    lsController = lsCtrl

    statTab:CreateInput({
        Name = "Attribute Search",
        Description = "Filter attribute names, case insensitive",
        PlaceholderText = "example Pass or Money or Bench",
        CurrentValue = "",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_AttrSearch",
        Callback = function(text)
            state.attrSearch = text or ""
            markDirty()
        end,
    })

    local _, _, _, attrCtrl = statTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
    attrController = attrCtrl

    statTab:CreateButton({
        Name = "Refresh Attributes",
        Description = "Forces attribute monitor rebuild now",
        Interact = "Refresh",
        Callback = function()
            markDirty()
            rebuildAttributes()
            Gui:Notify({Title = "TBZ", Content = "Attributes refreshed", Duration = 2})
        end,
    })

    local farmTab = Window:CreateTab("Auto Farm", "rbxassetid://7799250894")
    tabs[#tabs + 1] = farmTab
    farmTab:CreateSection({Name = "Core Sequence", Description = "N throw cycling lalu Equip Best lalu Sell All per 1 aksi"})

    toggleObjects.autoThrow = farmTab:CreateToggle({
        Name = "Auto Throw Cycle",
        Description = "Runs the full throw sequence repeatedly (N kali throw per aksi)",
        Flag = "TBZ_AutoThrow",
        CurrentValue = false,
        Callback = function(on)
            state.autoThrow = on
            if on then
                setLoop("AutoSequence", function() return state.autoThrow end, function() return CONST.THROW_DELAY end, autoSequence)
            else
                generation.AutoSequence = (generation.AutoSequence or 0) + 1
            end
        end,
    })

    toggleObjects.autoEquip = farmTab:CreateToggle({
        Name = "Auto Equip Best",
        Description = "Fires EquipBest setelah semua throw cycling dalam aksi selesai",
        Flag = "TBZ_AutoEquip",
        CurrentValue = false,
        Callback = function(on)
            state.autoEquip = on
        end,
    })

    toggleObjects.autoSellAll = farmTab:CreateToggle({
        Name = "Auto Sell All",
        Description = "Fires SellAll setelah EquipBest di akhir setiap aksi",
        Flag = "TBZ_AutoSellAll",
        CurrentValue = false,
        Callback = function(on)
            state.autoSellAll = on
        end,
    })

    farmTab:CreateInput({
        Name = "Throw Cycles Per Action",
        Description = "Jumlah throw cycling per 1 aksi (default 5, max 20)",
        PlaceholderText = "5",
        CurrentValue = "5",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_ThrowCycles",
        Callback = function(text)
            local n = tonumber(text)
            if n and n >= 1 and n <= 20 then
                throwCycleCount = math.floor(n)
                state.throwCycles = throwCycleCount
            end
        end,
    })

    local upgradeTab = Window:CreateTab("Upgrades", "rbxassetid://7799250894")
    tabs[#tabs + 1] = upgradeTab
    upgradeTab:CreateSection({Name = "Brains and Slots", Description = "Verified purchase actions for brains pen and bench"})

    local brainOptions = {}
    for _, tier in ipairs(GameData.BrainTiers.Observed) do
        brainOptions[#brainOptions + 1] = tostring(tier)
    end

    upgradeTab:CreateDropdown({
        Name = "Brain Tier",
        Description = "Select verified brain tier from spy log",
        Options = brainOptions,
        CurrentOption = "2",
        MultipleOptions = false,
        Flag = "TBZ_BrainTier",
        Callback = function(option)
            state.brainTier = tonumber(option) or 2
        end,
    })

    upgradeTab:CreateButton({
        Name = "Buy Brain",
        Description = "Fires BuyBrain with selected tier after confirmation",
        Interact = "Buy Brain",
        Callback = function()
            if not debounceButton("BuyBrain", 0.3) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Purchase",
                Message = "Buy brain tier " .. tostring(state.brainTier),
                ConfirmText = "Buy",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok = requestRemote("BuyBrain", state.brainTier)
                    Gui:Notify({Title = "TBZ", Content = ok and "BuyBrain sent" or "BuyBrain failed", Duration = 2})
                end,
                OnCancel = function() end,
            })
        end,
    })

    upgradeTab:CreateButton({
        Name = "Buy Pen",
        Description = "Fires BuyPen for a pen slot after confirmation",
        Interact = "Buy Pen",
        Callback = function()
            if not debounceButton("BuyPen", 0.3) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Purchase",
                Message = "Buy pen slot",
                ConfirmText = "Buy",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok = requestRemote("BuyPen")
                    Gui:Notify({Title = "TBZ", Content = ok and "BuyPen sent" or "BuyPen failed", Duration = 2})
                end,
                OnCancel = function() end,
            })
        end,
    })

    upgradeTab:CreateButton({
        Name = "Buy Bench",
        Description = "Fires BuyBench for a bench slot after confirmation",
        Interact = "Buy Bench",
        Callback = function()
            if not debounceButton("BuyBench", 0.3) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Purchase",
                Message = "Buy bench slot",
                ConfirmText = "Buy",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok = requestRemote("BuyBench")
                    Gui:Notify({Title = "TBZ", Content = ok and "BuyBench sent" or "BuyBench failed", Duration = 2})
                end,
                OnCancel = function() end,
            })
        end,
    })

    upgradeTab:CreateSection({Name = "Products", Description = "Verified developer product purchase action"})

    local productOptions = {}
    for key, _ in pairs(GameData.Products) do
        productOptions[#productOptions + 1] = key
    end
    table.sort(productOptions)

    upgradeTab:CreateDropdown({
        Name = "Product Key",
        Description = "Select verified product key from GameData",
        Options = productOptions,
        CurrentOption = productOptions[1] or "Lucky1",
        MultipleOptions = false,
        Flag = "TBZ_ProductKey",
        Callback = function(option)
            state.selectedProduct = option
        end,
    })

    upgradeTab:CreateButton({
        Name = "Buy Product",
        Description = "Fires Buy with selected product key after confirmation",
        Interact = "Buy Product",
        Callback = function()
            if not debounceButton("BuyProduct", 0.5) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Purchase",
                Message = "Buy product " .. tostring(state.selectedProduct),
                ConfirmText = "Buy",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok = requestRemote("Buy", {Key = state.selectedProduct})
                    Gui:Notify({Title = "TBZ", Content = ok and "Buy sent" or "Buy failed", Duration = 2})
                end,
                OnCancel = function() end,
            })
        end,
    })

    local plotTab = Window:CreateTab("Plot Management", "rbxassetid://7799250894")
    tabs[#tabs + 1] = plotTab
    plotTab:CreateSection({Name = "Manual Verified Actions", Description = "Manual state equip sell sell all place and throw actions"})

    plotTab:CreateButton({
        Name = "Get State",
        Description = "Fires GetState and reports zombie count from response",
        Interact = "Refresh",
        Callback = function()
            if not debounceButton("GetState", 0.5) then
                return
            end
            local ok, result = requestRemote("GetState")
            if ok and type(result) == "table" then
                local count = 0
                if result.Zombies then
                    for _ in ipairs(result.Zombies) do
                        count = count + 1
                    end
                end
                Gui:Notify({Title = "State", Content = "Zombies: " .. count, Duration = 3})
            else
                Gui:Notify({Title = "State", Content = "GetState failed", Duration = 3})
            end
        end,
    })

    plotTab:CreateButton({
        Name = "Equip Best",
        Description = "Fires EquipBest manually",
        Interact = "Equip Best",
        Callback = function()
            if not debounceButton("EquipBestManual", 0.3) then
                return
            end
            local ok = requestRemote("EquipBest")
            Gui:Notify({Title = "TBZ", Content = ok and "EquipBest sent" or "EquipBest failed", Duration = 2})
        end,
    })

    plotTab:CreateInput({
        Name = "Equip Uid",
        Description = "Stores zombie Uid for manual Equip action",
        PlaceholderText = "6",
        CurrentValue = "",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_EquipUid",
        Callback = function(text)
            state.equipUid = tonumber(text)
        end,
    })

    plotTab:CreateButton({
        Name = "Equip Selected Uid",
        Description = "Fires Equip with stored Uid",
        Interact = "Equip",
        Callback = function()
            if not state.equipUid then
                Gui:Notify({Title = "TBZ", Content = "Enter an Equip Uid first", Duration = 2})
                return
            end
            if not debounceButton("EquipManual", 0.2) then
                return
            end
            local ok = requestRemote("Equip", state.equipUid)
            Gui:Notify({Title = "TBZ", Content = ok and "Equip sent" or "Equip failed", Duration = 2})
        end,
    })

    plotTab:CreateInput({
        Name = "Sell Plot Index",
        Description = "Stores plot index for manual SellPlot action",
        PlaceholderText = "1",
        CurrentValue = "1",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_SellPlotIndex",
        Callback = function(text)
            state.sellPlotIndex = tonumber(text) or 1
        end,
    })

    plotTab:CreateButton({
        Name = "Sell Selected Plot",
        Description = "Fires SellPlot after confirmation",
        Interact = "Sell Plot",
        Callback = function()
            if not debounceButton("SellPlotManual", 0.3) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Sell",
                Message = "Sell plot index " .. tostring(state.sellPlotIndex),
                ConfirmText = "Sell",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok = requestRemote("SellPlot", state.sellPlotIndex)
                    Gui:Notify({Title = "TBZ", Content = ok and "SellPlot sent" or "SellPlot failed", Duration = 2})
                end,
                OnCancel = function() end,
            })
        end,
    })

    plotTab:CreateButton({
        Name = "Sell All",
        Description = "Fires SellAll to sell every zombie on the plot at once",
        Interact = "Sell All",
        Callback = function()
            if not debounceButton("SellAllManual", 1.0) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Sell All",
                Message = "Sell all zombies on plot",
                ConfirmText = "Sell All",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok = requestRemote("SellAll")
                    Gui:Notify({Title = "TBZ", Content = ok and "SellAll sent" or "SellAll failed", Duration = 2})
                end,
                OnCancel = function() end,
            })
        end,
    })

    plotTab:CreateInput({
        Name = "Place Uid",
        Description = "Stores zombie Uid for manual Place action",
        PlaceholderText = "1",
        CurrentValue = "",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_PlaceUid",
        Callback = function(text)
            state.placeUid = tonumber(text)
        end,
    })

    plotTab:CreateInput({
        Name = "Place X",
        Description = "Stores X coordinate for Place action",
        PlaceholderText = "0",
        CurrentValue = "0",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_PlaceX",
        Callback = function(text)
            state.placeX = tonumber(text) or 0
        end,
    })

    plotTab:CreateInput({
        Name = "Place Z",
        Description = "Stores Z coordinate for Place action",
        PlaceholderText = "20",
        CurrentValue = "20",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_PlaceZ",
        Callback = function(text)
            state.placeZ = tonumber(text) or 20
        end,
    })

    plotTab:CreateButton({
        Name = "Place Selected",
        Description = "Fires Place with stored Uid X and Z",
        Interact = "Place",
        Callback = function()
            if not state.placeUid then
                Gui:Notify({Title = "TBZ", Content = "Enter a Place Uid first", Duration = 2})
                return
            end
            if not debounceButton("PlaceManual", 0.2) then
                return
            end
            local ok = requestRemote("Place", {Uid = state.placeUid, X = state.placeX, Z = state.placeZ})
            Gui:Notify({Title = "TBZ", Content = ok and "Place sent" or "Place failed", Duration = 2})
        end,
    })

    plotTab:CreateButton({
        Name = "Manual Throw",
        Description = "Fires throw cycling sekali dengan T dan Hit tetap",
        Interact = "Throw",
        Callback = function()
            if not debounceButton("ManualThrow", 0.5) then
                return
            end
            task.spawn(function()
                local cycles = math.max(1, math.floor(throwCycleCount or CONST.THROW_CYCLE_COUNT))
                for i = 1, cycles do
                    runFullThrow()
                    if i < cycles then
                        task.wait(CONST.THROW_CYCLE_WAIT)
                    end
                end
                Gui:Notify({Title = "TBZ", Content = "Throw cycling done (" .. cycles .. "x)", Duration = 2})
            end)
        end,
    })

    plotTab:CreateButton({
        Name = "Throw Home",
        Description = "Fires ThrowHome once",
        Interact = "Throw Home",
        Callback = function()
            if not debounceButton("ThrowHome", 0.3) then
                return
            end
            local ok = requestRemote("ThrowHome")
            Gui:Notify({Title = "TBZ", Content = ok and "ThrowHome sent" or "ThrowHome failed", Duration = 2})
        end,
    })

    plotTab:CreateButton({
        Name = "Release Hold",
        Description = "Fires Hold without uid to release current hold",
        Interact = "Release",
        Callback = function()
            if not debounceButton("ReleaseHold", 0.2) then
                return
            end
            local ok = requestRemote("Hold")
            Gui:Notify({Title = "TBZ", Content = ok and "Hold released" or "Hold failed", Duration = 2})
        end,
    })

    local rebirthTab = Window:CreateTab("Rebirth and Progress", "rbxassetid://7799250894")
    tabs[#tabs + 1] = rebirthTab
    rebirthTab:CreateSection({Name = "Progress", Description = "Live next goal computed from verified player attributes"})

    local _, _, _, goalCtrl = rebirthTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
    nextGoalController = goalCtrl

    rebirthTab:CreateButton({
        Name = "Rebirth",
        Description = "Fires Rebirth action on Request remote after confirmation, server validation unverified",
        Interact = "Rebirth",
        Callback = function()
            if not debounceButton("RebirthBtn", 1.0) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Confirm Rebirth",
                Message = "Rebirthing resets progress. Continue?",
                ConfirmText = "Rebirth",
                CancelText = "Cancel",
                OnConfirm = function()
                    local ok, result = requestRemote("Rebirth")
                    if ok and type(result) == "table" and result.ok then
                        Gui:Notify({Title = "TBZ", Content = "Rebirth successful", Duration = 3})
                    else
                        Gui:Notify({Title = "TBZ", Content = "Rebirth failed: " .. tostring(result and result.msg or "unknown"), Duration = 3})
                    end
                end,
                OnCancel = function() end,
            })
        end,
    })

    local teleTab = Window:CreateTab("Teleport", "rbxassetid://7799250894")
    tabs[#tabs + 1] = teleTab
    teleTab:CreateSection({Name = "Movement Settings", Description = "Configure movement method and manual destination behavior"})

    teleTab:CreateDropdown({
        Name = "Movement Method",
        Description = "Select how movement jobs travel to the destination",
        Options = {"Teleport", "Tween", "Click To Move"},
        CurrentOption = "Teleport",
        MultipleOptions = false,
        Flag = "TBZ_MoveMethod",
        Callback = function(option)
            state.moveMethod = option
        end,
    })

    toggleObjects.clickDest = teleTab:CreateToggle({
        Name = "Click Destination",
        Description = "When enabled the next valid screen click or tap submits a manual movement job",
        Flag = "TBZ_ClickDest",
        CurrentValue = false,
        Callback = function(on)
            state.clickDest = on
            if not on then
                cancelScheduled("ManualClick")
                if destMarker then
                    destMarker.Visible = false
                end
            end
        end,
    })

    teleTab:CreateToggle({
        Name = "Show Destination Marker",
        Description = "Shows a neon marker at the selected manual destination",
        Flag = "TBZ_ShowMarker",
        CurrentValue = true,
        Callback = function(on)
            state.showMarker = on
        end,
    })

    teleTab:CreateToggle({
        Name = "Use Pathfinding",
        Description = "Uses PathfindingService waypoints for Click To Move",
        Flag = "TBZ_UsePathfinding",
        CurrentValue = false,
        Callback = function(on)
            state.usePathfinding = on
        end,
    })

    teleTab:CreateSection({Name = "Manual Movement", Description = "Submit or cancel movement jobs through the scheduler"})

    teleTab:CreateInput({
        Name = "Target X",
        Description = "X coordinate for Move To Selected",
        PlaceholderText = "0",
        CurrentValue = "0",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_TargetX",
        Callback = function(text)
            state.targetX = tonumber(text) or 0
        end,
    })

    teleTab:CreateInput({
        Name = "Target Z",
        Description = "Z coordinate for Move To Selected",
        PlaceholderText = "20",
        CurrentValue = "20",
        RemoveTextAfterFocusLost = false,
        Flag = "TBZ_TargetZ",
        Callback = function(text)
            state.targetZ = tonumber(text) or 20
        end,
    })

    teleTab:CreateButton({
        Name = "Move To Selected",
        Description = "Submits a manual movement job to the entered coordinates",
        Interact = "Move",
        Callback = function()
            insertScheduled({
                owner = "ManualMove",
                priority = 10,
                target = tostring(state.targetX) .. "," .. tostring(state.targetZ),
                timeout = CONST.MOVE_TIMEOUT + 15,
                run = function(isCancelled)
                    local _, _, root = getCharacter()
                    local y = root and root.Position.Y or 0
                    return moveTo(Vector3.new(state.targetX, y, state.targetZ), {isCancelled = isCancelled})
                end,
            })
            Gui:Notify({Title = "TBZ", Content = "Move job queued", Duration = 2})
        end,
    })

    teleTab:CreateButton({
        Name = "Move To Abuse Vendor",
        Description = "Submits a movement job to the verified Abuse vendor position at 96 0 negative 43",
        Interact = "Move",
        Callback = function()
            insertScheduled({
                owner = "AbuseVendor",
                priority = 10,
                target = "abuseVendor",
                timeout = CONST.MOVE_TIMEOUT + 15,
                run = function(isCancelled)
                    return moveTo(Vector3.new(GameData.Abuse.Vendor.X, GameData.Abuse.Vendor.Y, GameData.Abuse.Vendor.Z), {isCancelled = isCancelled})
                end,
            })
            Gui:Notify({Title = "TBZ", Content = "Abuse vendor move queued", Duration = 2})
        end,
    })

    teleTab:CreateButton({
        Name = "Cancel Movement",
        Description = "Cancels manual click manual move and abuse vendor jobs",
        Interact = "Cancel",
        Callback = function()
            cancelScheduled("ManualClick")
            cancelScheduled("ManualMove")
            cancelScheduled("AbuseVendor")
            cancelTween()
            if destMarker then
                destMarker.Visible = false
            end
            Gui:Notify({Title = "TBZ", Content = "Movement cancelled", Duration = 2})
        end,
    })

    local inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if not state.clickDest then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then
            return
        end
        local ray = nil
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local mouseLoc = UserInputService:GetMouseLocation()
            ray = camera:ViewportPointToRay(mouseLoc.X, mouseLoc.Y)
        else
            ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        local char = LocalPlayer.Character
        if char then
            params.FilterDescendantsInstances = {char}
        else
            params.FilterDescendantsInstances = {}
        end
        local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if not result or not result.Instance then
            if os.clock() - lastDestNotify > 3 then
                lastDestNotify = os.clock()
                Gui:Notify({Title = "TBZ", Content = "No valid destination", Duration = 2})
            end
            return
        end
        local _, hum, root = getCharacter()
        local hip = hum and hum.HipHeight or 2
        local half = root and root.Size.Y / 2 or 1.5
        local destination = result.Position + Vector3.new(0, hip + half, 0)
        setDestinationMarker(destination)
        insertScheduled({
            owner = "ManualClick",
            priority = 100,
            target = tostring(destination.X) .. "," .. tostring(destination.Z),
            timeout = CONST.MOVE_TIMEOUT + 15,
            run = function(isCancelled)
                local ok = moveTo(destination, {isCancelled = isCancelled})
                if destMarker then
                    destMarker.Visible = false
                end
                return ok
            end,
        })
    end)
    connections[#connections + 1] = inputConn

    local utilsTab = Window:CreateTab("Utils", "rbxassetid://7799250894")
    tabs[#tabs + 1] = utilsTab
    utilsTab:CreateSection({Name = "Control", Description = "Stop automation and observe server signals"})

    utilsTab:CreateButton({
        Name = "Stop All Automation",
        Description = "Turns off every automation toggle bumps every generation and clears movement jobs",
        Interact = "Stop All",
        Callback = function()
            for _, obj in pairs(toggleObjects) do
                if obj and obj.Set then
                    pcall(function()
                        obj:Set(false)
                    end)
                end
            end
            for name, _ in pairs(generation) do
                generation[name] = (generation[name] or 0) + 1
            end
            if schedulerCurrent then
                schedulerCurrent.token.cancelled = true
            end
            schedulerQueue = {}
            schedulerCurrent = nil
            characterRegs = {}
            actionLocks = {}
            cancelTween()
            if destMarker then
                destMarker.Visible = false
            end
            Gui:Notify({Title = "TBZ", Content = "All automation stopped", Duration = 3})
        end,
    })

    local _, _, _, sigCtrl = utilsTab:CreateParagraph({Title = "Server Signal", Content = "No data"})
    signalController = sigCtrl

    local expTab = Window:CreateTab("Experimental", "rbxassetid://7799250894")
    tabs[#tabs + 1] = expTab
    expTab:CreateSection({Name = "Partially Verified Remotes", Description = "These actions may desync because server validation is not present in the provided files"})

    local presetOptions = {}
    for _, preset in ipairs(GameData.ZombiePresets) do
        presetOptions[#presetOptions + 1] = preset.Title
    end

    expTab:CreateDropdown({
        Name = "ZMNeed Preset",
        Description = "Select an observed ZMNeed zombie list preset",
        Options = presetOptions,
        CurrentOption = presetOptions[1] or "Yeti Group",
        MultipleOptions = false,
        Flag = "TBZ_ZMNeedPreset",
        Callback = function(option)
            state.zmPresetTitle = option
        end,
    })

    expTab:CreateButton({
        Name = "Fire ZMNeed Preset",
        Description = "Fires ZMNeed with the selected observed zombie list chunked by 100",
        Interact = "Fire",
        Callback = function()
            if not debounceButton("ZMNeed", 1.0) then
                return
            end
            local chosen = nil
            for _, preset in ipairs(GameData.ZombiePresets) do
                if preset.Title == state.zmPresetTitle then
                    chosen = preset
                    break
                end
            end
            if not chosen then
                Gui:Notify({Title = "TBZ", Content = "No preset selected", Duration = 2})
                return
            end
            local list = chosen.List
            for i = 1, #list, 100 do
                local chunk = {}
                for j = i, math.min(i + 99, #list) do
                    chunk[#chunk + 1] = list[j]
                end
                fireNamed("ZMNeed", chunk)
            end
            Gui:Notify({Title = "TBZ", Content = "ZMNeed sent with " .. #list .. " zombies", Duration = 2})
        end,
    })

    expTab:CreateButton({
        Name = "Trade Status",
        Description = "Fires Trade with Status and reports response type",
        Interact = "Status",
        Callback = function()
            if not debounceButton("TradeStatus", 1.0) then
                return
            end
            local ok, result = fireNamed("Trade", "Status")
            Gui:Notify({Title = "Trade", Content = ok and ("Response type: " .. typeof(result)) or "Trade failed", Duration = 3})
        end,
    })

    local unverifiedControls = {
        {Name = "Claim Advent", Desc = "Unverified because current advent day calculation is missing from files"},
        {Name = "Admin Panel", Desc = "Unverified because Admin remote parameters are not fully resolved"},
        {Name = "Craft Spin", Desc = "Unverified because Craft remote parameters are not fully resolved"},
        {Name = "Fuse Open", Desc = "Unverified because Fuse remote parameters beyond Uids table are not fully resolved"},
        {Name = "Grade Roll", Desc = "Unverified because GradeRF and GradeRE parameters are not fully resolved"},
        {Name = "Gift Action", Desc = "Unverified because Gift remote path and server validation are not fully resolved"},
        {Name = "Horde AFK", Desc = "Unverified because Horde remote path and server validation are not fully resolved"},
        {Name = "Snipe Boss", Desc = "Unverified because SnipeBoss module interaction is not traced to a single remote"},
        {Name = "Rush Start", Desc = "Unverified because Rush remote parameters are not resolved"},
        {Name = "Horde Breach", Desc = "Unverified because HordeBreach admin command parameters are not resolved"},
        {Name = "Equip Cosmetic", Desc = "Unverified because EquipCos parameters Kind and Id are not fully traced from files"},
        {Name = "Set Power Use", Desc = "Partially verified but power value range not confirmed from server"},
        {Name = "Attribute Writer", Desc = "Unsafe because server authoritative attribute changes require verified remote handlers"},
    }

    for _, item in ipairs(unverifiedControls) do
        expTab:CreateButton({
            Name = item.Name,
            Description = item.Desc,
            Interact = "Info",
            Callback = function()
                Gui:Notify({Title = "Unverified", Content = "Unverified: needs more data", Duration = 3})
            end,
        })
    end

    attachStatListeners()
    attachSignalListeners()

    setLoop("StatisticsRefresh", function() return true end, function() return CONST.STATS_REFRESH end, function()
        if statDirty then
            statDirty = false
            rebuildLeaderstats()
            rebuildAttributes()
            updateNextGoal()
        end
    end)

    setLoop("MovementScheduler", function() return true end, function() return CONST.MOVE_SCHED end, function()
        if schedulerCurrent then
            if schedulerCurrent.token.cancelled then
                schedulerCurrent = nil
            end
            return
        end
        if #schedulerQueue == 0 then
            schedulerOrigin = nil
            return
        end
        local job = table.remove(schedulerQueue, 1)
        local token = {cancelled = false}
        schedulerCurrent = {job = job, token = token}
        if not schedulerOrigin then
            local _, _, root = getCharacter()
            if root then
                schedulerOrigin = root.Position
            end
        end
        local done = false
        task.spawn(function()
            pcall(job.run, function()
                return token.cancelled
            end)
            done = true
        end)
        local deadline = os.clock() + job.timeout
        while not done and os.clock() < deadline do
            if token.cancelled then
                break
            end
            task.wait(0.1)
        end
        if not done then
            token.cancelled = true
            cancelTween()
        end
        schedulerCurrent = nil
    end)

    setLoop("CharacterController", function() return true end, function() return CONST.CHAR_CTRL end, applyRegs)

    local function unload()
        for name, _ in pairs(generation) do
            generation[name] = (generation[name] or 0) + 1
        end
        for _, conn in ipairs(connections) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        connections = {}
        statListeners = {}
        if schedulerCurrent then
            schedulerCurrent.token.cancelled = true
        end
        schedulerQueue = {}
        schedulerCurrent = nil
        characterRegs = {}
        actionLocks = {}
        cancelTween()
        if destMarker then
            pcall(function()
                destMarker:Destroy()
            end)
            destMarker = nil
        end
    end

    return {Tabs = tabs, Unload = unload}
end
return Framework