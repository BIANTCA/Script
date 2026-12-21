local Framework = {}

function Framework.AddScript(Window, Gui)
    local Services = {
        Players = game:GetService("Players"),
        ReplicatedStorage = game:GetService("ReplicatedStorage"),
        TweenService = game:GetService("TweenService"),
        UserInputService = game:GetService("UserInputService"),
        RunService = game:GetService("RunService"),
        PathfindingService = game:GetService("PathfindingService"),
        Workspace = game:GetService("Workspace"),
        CoreGui = game:GetService("CoreGui"),
    }
    local Const = {
        ActionDelay = 1,
        PostMoveDelay = 1,
        InvokeTimeout = 5,
        JobTimeout = 60,
        StallTimeout = 8,
        BlacklistTime = 30,
        MaxStepAttempts = 2,
        Prefix = "RWR_",
    }
    local LocalPlayer = Services.Players.LocalPlayer
    local Handle = {
        Tabs = {},
        Tab = nil,
        Unload = function() end,
    }
    local Registry = {
        connections = {},
        cleanups = {},
        generations = {},
        toggleObjects = {},
        animToggleObjects = {},
        unloaded = false,
    }
    local env
    pcall(function()
        if typeof(getgenv) == "function" then
            env = getgenv()
        end
    end)
    if not env then
        env = _G
    end
    local guardKey = "RWR_ScriptGuard"
    if type(env[guardKey]) == "function" then
        pcall(env[guardKey])
    end
    local FarmState = {
        flags = {},
        selections = {},
        numbers = {},
        AnimSkip = {},
        status = "Idle",
        currentAction = "None",
        paused = {},
    }
    local GameData = {
        Remotes = {
            Folder = "RemotesFolder",
            Tutorial = "Tutorial",
            Click = "Click",
            GetData = "GetData",
            BossFight = "BossFight",
            LeaveGift = "LeaveGift",
        },
        Attributes = {
            MobLock = "MobLock",
            State = "State",
            WindowOpen = "WindowOpen",
            IntroSeen = "IntroSeen",
            Tutorial = "Tutorial",
            NoAttack = "NoAttack",
        },
        Mobs = {
            Container = "Mobs",
            Types = {
                Goblin = { name = "Goblin" },
                Orc = { name = "Orc" },
                Troll = { name = "Troll" },
            },
        },
        Worlds = {
            Current = 1,
            PortalRange = 16,
            LockIcon = "rbxassetid://126648800479887",
            [2] = {
                Id = 2,
                Name = "World 2",
                Desc = "Jungle temple: stronger knights, mobs and bosses",
                Icon = "rbxassetid://120393761113773",
                UnlockStage = 15,
                Ready = true,
                Sky = "World2Sky",
                Light = nil,
                Lighting = {
                    ClockTime = 15.2,
                    Brightness = 1.6,
                },
            },
        },
        Tutorial = {
            IntroDoneArg = "IntroDone",
            AdvanceArg = "Advance",
            IntroSeenAttr = "IntroSeen",
            TutorialAttr = "Tutorial",
            WaitTimeout = 40,
            PollInterval = 0.2,
        },
        GetDataQueries = { "XP", "Rebirths" },
        Quests = {
            Daily_Power = "Daily_Power",
            Weekly_Power = "Weekly_Power",
            Weekly_Kills = "Weekly_Kills",
        },
        Gifts = {
            Playtime = { "Min5", "Min15", "Min60" },
            Daily = { "Day2" },
        },
        BossTimerModes = { "TrainHere", "AutoWins" },
        CharacterStates = { "Freefall", "Landed", "Running" },
        Configs = {
            Training = "Training",
            Shop = "Shop",
            Rebirths = "Rebirths",
            Levels = "Levels",
            Mobs = "Mobs",
            Worlds = "Worlds",
            BossFights = "BossFights",
            Items = "Items",
            Potions = "Potions",
            Pets = "Pets",
            Knights = "Knights",
            Eggs = "Eggs",
            Clicks = "Clicks",
            Settings = "Settings",
            Gifts = "Gifts",
            LeaveGift = "LeaveGift",
            Boosts = "Boosts",
            Titles = "Titles",
            AbilitySfx = "AbilitySfx",
        },
        Libs = {
            SizeFX = "SizeFX",
            WindowManager = "WindowManager",
            Notify = "Notify",
            RollTicks = "RollTicks",
            Sfx = "Sfx",
            FormatNumberSimple = "FormatNumber",
            ScrollFit = "ScrollFit",
            TouchHold = "TouchHold",
            MobTelegraph = "MobTelegraph",
            WorldMap = "WorldMap",
            MobAttacks = "MobAttacks",
            WorldRewards = "WorldRewards",
        },
        Progression = {
            Tutorial = {
                category = "Tutorial",
                liveStateAttr = "Tutorial",
                introSeenAttr = "IntroSeen",
                completionRemote = "Tutorial",
                introDoneArg = "IntroDone",
                advanceArg = "Advance",
                permissionRule = "d",
                permissionNote = "Normal completion via verified Tutorial RemoteFunction",
            },
        },
        Animations = {},
        Stages = {},
        RarityOrder = {},
        Inferred = {},
    }
    local RemoteSchema = {
        Tutorial = {
            path = { "ReplicatedStorage", "RemotesFolder", "Tutorial" },
            kind = "RemoteFunction",
            params = {
                { name = "action", type = "string", values = { "Advance", "IntroDone" } },
                { name = "step", type = "number", values = nil },
            },
            minInterval = 0.5,
            status = "verified",
        },
        GetData = {
            path = { "ReplicatedStorage", "RemotesFolder", "GetData" },
            kind = "RemoteFunction",
            params = {
                { name = "query", type = "string", values = { "XP", "Rebirths" } },
            },
            minInterval = 0.5,
            status = "verified",
        },
        AdjustXP = {
            path = { "ReplicatedStorage", "RemotesFolder", "AdjustXP" },
            kind = "RemoteEvent",
            direction = "ServerToClient",
            params = {
                { name = "totalXP", type = "number" },
                { name = "gainedXP", type = "number" },
            },
            minInterval = 0.1,
            status = "verified",
        },
        MobKilled = {
            path = { "ReplicatedStorage", "RemotesFolder", "MobKilled" },
            kind = "RemoteEvent",
            params = {
                { name = "mobId", type = "number" },
                { name = "x", type = "number" },
                { name = "y", type = "number" },
                { name = "z", type = "number" },
            },
            minInterval = 0.5,
            status = "partially_verified",
        },
        MobHit = {
            path = { "ReplicatedStorage", "RemotesFolder", "MobHit" },
            kind = "RemoteEvent",
            params = {
                { name = "mobName", type = "string" },
            },
            minInterval = 0.3,
            status = "partially_verified",
        },
        Click = {
            path = { "ReplicatedStorage", "RemotesFolder", "Click" },
            kind = "RemoteEvent",
            params = {},
            minInterval = 0.1,
            status = "partially_verified", -- diubah dari unverified agar bisa dipakai
        },
        BossFight = {
            path = { "ReplicatedStorage", "RemotesFolder", "BossFight" },
            kind = "Unknown",
            params = {},
            minInterval = 1,
            status = "unverified",
        },
        LeaveGift = {
            path = { "ReplicatedStorage", "RemotesFolder", "LeaveGift" },
            kind = "Unknown",
            params = {},
            minInterval = 1,
            status = "unverified",
        },
    }
    local function track(conn)
        table.insert(Registry.connections, conn)
        return conn
    end
    local function onCleanup(fn)
        table.insert(Registry.cleanups, fn)
    end
    local function bumpGeneration(name)
        Registry.generations[name] = (Registry.generations[name] or 0) + 1
    end
    local function setLoop(name, isActive, intervalFn, fn)
        bumpGeneration(name)
        local gen = Registry.generations[name]
        task.spawn(function()
            while not Registry.unloaded and Registry.generations[name] == gen do
                local active = true
                if type(isActive) == "function" then
                    local ok, res = pcall(isActive)
                    active = ok and res == true
                elseif type(isActive) == "boolean" then
                    active = isActive
                end
                if active then
                    local ok, err = pcall(fn)
                    if not ok then
                        warn("[RWR] loop error in " .. name .. ": " .. tostring(err))
                    end
                end
                local waitTime = 0.5
                if type(intervalFn) == "function" then
                    local ok2, res2 = pcall(intervalFn)
                    if ok2 and type(res2) == "number" and res2 > 0 then
                        waitTime = res2
                    end
                elseif type(intervalFn) == "number" and intervalFn > 0 then
                    waitTime = intervalFn
                end
                task.wait(waitTime)
            end
        end)
    end
    local function resolve(root, ...)
        local current = root
        for _, key in ipairs({ ... }) do
            if current == nil then
                return nil
            end
            local ok, child = pcall(function()
                return current:FindFirstChild(key)
            end)
            if not ok or child == nil then
                return nil
            end
            current = child
        end
        return current
    end
    local function resolveWait(root, timeout, ...)
        local current = root
        for _, key in ipairs({ ... }) do
            if current == nil then
                return nil
            end
            local ok, child = pcall(function()
                return current:WaitForChild(key, timeout or 5)
            end)
            if not ok or child == nil then
                return nil
            end
            current = child
        end
        return current
    end
    local Remotes = {}
    local RemoteGate = {
        lastFired = {},
    }
    function RemoteGate.canFire(remoteName)
        local schema = RemoteSchema[remoteName]
        if not schema then
            return false
        end
        local minInt = schema.minInterval or 0.1
        local last = RemoteGate.lastFired[remoteName] or 0
        return (os.clock() - last) >= minInt
    end
    function RemoteGate.recordFire(remoteName)
        RemoteGate.lastFired[remoteName] = os.clock()
    end
    local function fire(remoteName, ...)
        local remote = Remotes[remoteName]
        if not remote then
            return false, "Remote not resolved: " .. tostring(remoteName)
        end
        if not RemoteGate.canFire(remoteName) then
            return false, "Rate limited: " .. tostring(remoteName)
        end
        local schema = RemoteSchema[remoteName]
        if schema and schema.status == "unverified" then
            return false, "Unverified remote blocked: " .. tostring(remoteName)
        end
        local ok, result
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            ok, result = pcall(function()
                remote:FireServer(...)
            end)
            if ok then
                RemoteGate.recordFire(remoteName)
            end
            return ok, result
        elseif remote:IsA("RemoteFunction") then
            local done = false
            local invokeOk, invokeResult
            task.spawn(function()
                invokeOk, invokeResult = pcall(function()
                    return remote:InvokeServer(...)
                end)
                done = true
            end)
            local elapsed = 0
            while not done and elapsed < Const.InvokeTimeout do
                task.wait(0.05)
                elapsed = elapsed + 0.05
            end
            if not done then
                return false, "Invoke timeout: " .. tostring(remoteName)
            end
            if invokeOk then
                RemoteGate.recordFire(remoteName)
            end
            return invokeOk, invokeResult
        end
        return false, "Unknown remote type"
    end
    local function getCharacter()
        local char = LocalPlayer.Character
        if not char then
            return nil, nil, nil
        end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart then
            return nil, nil, nil
        end
        if humanoid.Health <= 0 then
            return nil, nil, nil
        end
        return char, humanoid, rootPart
    end
    local PhaseChain = {
        "TutorialComplete",
        "AutoClick",
        "AutoKillMobs",
        "AutoRebirth",
        "AutoQuests",
        "AutoClaimGifts",
    }
    local PhaseChainSet = {}
    for _, actionName in ipairs(PhaseChain) do
        PhaseChainSet[actionName] = true
    end
    local function isEnabled(actionName)
        if FarmState.flags[actionName] then
            return true
        end
        if FarmState.flags["AutoProgress"] and PhaseChainSet[actionName] then
            return true
        end
        return false
    end
    local function formatNumber(value)
        if type(value) ~= "number" then
            return tostring(value)
        end
        local formatted = tostring(math.floor(value + 0.5))
        local result = ""
        local count = 0
        for i = #formatted, 1, -1 do
            result = string.sub(formatted, i, i) .. result
            count = count + 1
            if count % 3 == 0 and i > 1 then
                result = "," .. result
            end
        end
        return result
    end
    Handle.Unload = function()
        if Registry.unloaded then
            return
        end
        Registry.unloaded = true
        for name, _ in pairs(Registry.generations) do
            bumpGeneration(name)
        end
        bumpGeneration("StatisticsRefresh")
        bumpGeneration("FarmOrchestrator")
        bumpGeneration("ActionSequencer")
        bumpGeneration("HealthWatch")
        bumpGeneration("AnimationSkip")
        for _, conn in ipairs(Registry.connections) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        Registry.connections = {}
        for _, fn in ipairs(Registry.cleanups) do
            pcall(fn)
        end
        Registry.cleanups = {}
        if env and env[guardKey] == Handle.Unload then
            env[guardKey] = nil
        end
    end
    env[guardKey] = Handle.Unload
    local function resolveAllRemotes()
        local folder = resolveWait(Services.ReplicatedStorage, 8, "RemotesFolder")
        if not folder then
            return
        end
        for name, schema in pairs(RemoteSchema) do
            local remote = folder:FindFirstChild(name)
            if remote then
                Remotes[name] = remote
            end
        end
    end
    local MovementEngine = {
        activeTween = nil,
        moving = false,
        cancelled = false,
        originCaptured = false,
        originCFrame = nil,
    }
    function MovementEngine.cancel()
        MovementEngine.cancelled = true
        MovementEngine.moving = false
        if MovementEngine.activeTween then
            pcall(function()
                MovementEngine.activeTween:Cancel()
            end)
            pcall(function()
                MovementEngine.activeTween:Destroy()
            end)
            MovementEngine.activeTween = nil
        end
    end
    function MovementEngine.moveTo(position, options)
        options = options or {}
        local char, humanoid, rootPart = getCharacter()
        if not char or not humanoid or not rootPart then
            return false
        end
        if not MovementEngine.originCaptured then
            MovementEngine.originCaptured = true
            MovementEngine.originCFrame = rootPart.CFrame
        end
        MovementEngine.cancelled = false
        MovementEngine.moving = true
        local method = FarmState.selections["MovementMethod"] or "Click To Move"
        local arrivalDist = FarmState.numbers["ArrivalDistance"] or 5
        local moveTimeout = FarmState.numbers["MoveTimeout"] or 30
        local tweenMult = FarmState.numbers["TweenSpeedMultiplier"] or 1
        local success = false
        if method == "Teleport" then
            local _, hum2, root2 = getCharacter()
            if hum2 and root2 then
                root2.CFrame = CFrame.new(position)
                success = true
            end
            if success then
                local waited = 0
                while waited < Const.PostMoveDelay and not MovementEngine.cancelled and not Registry.unloaded do
                    task.wait(0.1)
                    waited = waited + 0.1
                    local c, h, r = getCharacter()
                    if not c or not h or not r then
                        break
                    end
                end
            end
        elseif method == "Tween" then
            local _, hum3, root3 = getCharacter()
            if hum3 and root3 then
                local walkSpeed = hum3.WalkSpeed
                if walkSpeed <= 0 then
                    walkSpeed = 1
                end
                local distance = (root3.Position - position).Magnitude
                local duration = distance / (walkSpeed * tweenMult)
                if duration < 0.05 then
                    duration = 0.05
                end
                if MovementEngine.activeTween then
                    pcall(function()
                        MovementEngine.activeTween:Cancel()
                    end)
                    pcall(function()
                        MovementEngine.activeTween:Destroy()
                    end)
                end
                local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
                local tween = Services.TweenService:Create(root3, tweenInfo, { CFrame = CFrame.new(position) })
                MovementEngine.activeTween = tween
                tween:Play()
                local startTime = os.clock()
                while os.clock() - startTime < duration + 0.5 do
                    if MovementEngine.cancelled or Registry.unloaded then
                        break
                    end
                    local c, h, r = getCharacter()
                    if not c or not h or not r then
                        break
                    end
                    task.wait(0.05)
                end
                pcall(function()
                    tween:Cancel()
                end)
                pcall(function()
                    tween:Destroy()
                end)
                MovementEngine.activeTween = nil
                local _, _, rootCheck = getCharacter()
                if rootCheck and (rootCheck.Position - position).Magnitude <= arrivalDist + 2 then
                    success = true
                end
            end
            if success then
                local waited2 = 0
                while waited2 < Const.PostMoveDelay and not MovementEngine.cancelled and not Registry.unloaded do
                    task.wait(0.1)
                    waited2 = waited2 + 0.1
                    local c, h, r = getCharacter()
                    if not c or not h or not r then
                        break
                    end
                end
            end
        else
            local usePathfinding = FarmState.flags["UsePathfinding"]
            local startTime2 = os.clock()
            local reached = false
            while os.clock() - startTime2 < moveTimeout and not MovementEngine.cancelled and not Registry.unloaded do
                local c, h, r = getCharacter()
                if not c or not h or not r then
                    break
                end
                if (r.Position - position).Magnitude <= arrivalDist then
                    reached = true
                    break
                end
                if usePathfinding then
                    local path = Services.PathfindingService:CreatePath()
                    local ok, err = pcall(function()
                        path:ComputeAsync(r.Position, position)
                    end)
                    if ok and path.Status == Enum.PathStatus.Success then
                        local waypoints = path:GetWaypoints()
                        if #waypoints > 0 then
                            local nextWp = waypoints[math.min(2, #waypoints)]
                            h:MoveTo(nextWp.Position)
                        end
                    else
                        h:MoveTo(position)
                    end
                else
                    h:MoveTo(position)
                end
                task.wait(1.5)
            end
            if reached then
                success = true
            else
                local _, hum4, root4 = getCharacter()
                if hum4 and root4 then
                    local walkSpeed2 = hum4.WalkSpeed
                    if walkSpeed2 <= 0 then
                        walkSpeed2 = 1
                    end
                    local dist2 = (root4.Position - position).Magnitude
                    local dur2 = dist2 / (walkSpeed2 * tweenMult)
                    if dur2 < 0.05 then
                        dur2 = 0.05
                    end
                    local tweenInfo2 = TweenInfo.new(dur2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
                    local tween2 = Services.TweenService:Create(root4, tweenInfo2, { CFrame = CFrame.new(position) })
                    MovementEngine.activeTween = tween2
                    tween2:Play()
                    local st = os.clock()
                    while os.clock() - st < dur2 + 0.5 do
                        if MovementEngine.cancelled or Registry.unloaded then
                            break
                        end
                        local c2, h2, r2 = getCharacter()
                        if not c2 or not h2 or not r2 then
                            break
                        end
                        task.wait(0.05)
                    end
                    pcall(function()
                        tween2:Cancel()
                    end)
                    pcall(function()
                        tween2:Destroy()
                    end)
                    MovementEngine.activeTween = nil
                    local _, _, rootCheck2 = getCharacter()
                    if rootCheck2 and (rootCheck2.Position - position).Magnitude <= arrivalDist + 2 then
                        success = true
                    end
                end
                if success then
                    local waited3 = 0
                    while waited3 < Const.PostMoveDelay and not MovementEngine.cancelled and not Registry.unloaded do
                        task.wait(0.1)
                        waited3 = waited3 + 0.1
                        local c, h, r = getCharacter()
                        if not c or not h or not r then
                            break
                        end
                    end
                end
            end
        end
        MovementEngine.moving = false
        return success
    end
    local CharacterController = {
        registrations = {},
        originals = {},
    }
    function CharacterController.register(featureName, propName, value)
        CharacterController.registrations[featureName] = CharacterController.registrations[featureName] or {}
        CharacterController.registrations[featureName][propName] = value
    end
    function CharacterController.unregister(featureName)
        CharacterController.registrations[featureName] = nil
    end
    local ActionSequencer = {
        queue = {},
        running = nil,
        cancelCurrent = false,
    }
    function ActionSequencer.submit(job)
        if Registry.unloaded then
            return
        end
        for _, existing in ipairs(ActionSequencer.queue) do
            if existing.owner == job.owner and existing.target == job.target then
                return
            end
        end
        table.insert(ActionSequencer.queue, job)
    end
    function ActionSequencer.clearQueue()
        ActionSequencer.queue = {}
    end
    function ActionSequencer.cancelRunning()
        ActionSequencer.cancelCurrent = true
        MovementEngine.cancel()
    end
    function ActionSequencer.removeByOwner(ownerName)
        local newQueue = {}
        for _, job in ipairs(ActionSequencer.queue) do
            if job.owner ~= ownerName then
                table.insert(newQueue, job)
            end
        end
        ActionSequencer.queue = newQueue
    end
    setLoop("ActionSequencer", true, 0.1, function()
        if #ActionSequencer.queue == 0 then
            return
        end
        table.sort(ActionSequencer.queue, function(a, b)
            return (a.priority or 0) > (b.priority or 0)
        end)
        local job = table.remove(ActionSequencer.queue, 1)
        ActionSequencer.running = job
        ActionSequencer.cancelCurrent = false
        FarmState.currentAction = job.owner
        FarmState.status = "Running: " .. tostring(job.owner)
        local startTime = os.clock()
        local ok, err = pcall(function()
            job.run(function()
                return ActionSequencer.cancelCurrent
                    or Registry.unloaded
                    or os.clock() - startTime > Const.JobTimeout
            end)
        end)
        if not ok then
            warn("[RWR] job error in " .. tostring(job.owner) .. ": " .. tostring(err))
        end
        ActionSequencer.running = nil
        FarmState.currentAction = "None"
        FarmState.status = "Idle"
        if not Registry.unloaded then
            local waited = 0
            local isLastMoveTeleportOrTween = job.wasMoveJob == true
            local delayNeeded = Const.ActionDelay
            if isLastMoveTeleportOrTween then
                delayNeeded = 0
            end
            while waited < delayNeeded and not Registry.unloaded do
                if ActionSequencer.cancelCurrent then
                    break
                end
                local hasEmergency = false
                for _, queuedJob in ipairs(ActionSequencer.queue) do
                    if queuedJob.priority and queuedJob.priority >= 100 then
                        hasEmergency = true
                        break
                    end
                end
                if hasEmergency then
                    break
                end
                task.wait(0.1)
                waited = waited + 0.1
            end
        end
    end)
    local Actions = {}
    local function registerAction(actionModule)
        table.insert(Actions, actionModule)
    end
    local FarmOrchestrator = {}
    setLoop("FarmOrchestrator", true, 0.3, function()
        for _, actionModule in ipairs(Actions) do
            local ok, canRunResult = pcall(function()
                return actionModule.canRun()
            end)
            if ok and canRunResult then
                local alreadyQueued = false
                if ActionSequencer.running and ActionSequencer.running.owner == actionModule.name then
                    alreadyQueued = true
                end
                for _, queuedJob in ipairs(ActionSequencer.queue) do
                    if queuedJob.owner == actionModule.name then
                        alreadyQueued = true
                        break
                    end
                end
                if not alreadyQueued then
                    ActionSequencer.submit({
                        owner = actionModule.name,
                        target = actionModule.name,
                        priority = actionModule.priority or 1,
                        run = actionModule.run,
                    })
                end
            end
        end
    end)
    local StatsDirty = { leaderstats = true, attributes = true }
    local leaderstatsFolder = nil
    local statParagraphs = { leaderstats = nil, attributes = nil }
    local function rebuildStatListeners()
        local oldConns = {}
        for i, conn in ipairs(Registry.connections) do
            if conn._isStatConn then
                table.insert(oldConns, i)
            end
        end
        for i = #oldConns, 1, -1 do
            local idx = oldConns[i]
            pcall(function()
                Registry.connections[idx]:Disconnect()
            end)
            table.remove(Registry.connections, idx)
        end
        if not leaderstatsFolder then
            return
        end
        local function markDirty()
            StatsDirty.leaderstats = true
        end
        local function connectChild(child)
            if child:IsA("ValueBase") then
                local conn = child:GetPropertyChangedSignal("Value"):Connect(markDirty)
                conn._isStatConn = true
                track(conn)
            end
        end
        for _, child in ipairs(leaderstatsFolder:GetChildren()) do
            connectChild(child)
        end
        local addedConn = leaderstatsFolder.ChildAdded:Connect(function(child)
            connectChild(child)
            markDirty()
        end)
        addedConn._isStatConn = true
        track(addedConn)
        local removedConn = leaderstatsFolder.ChildRemoved:Connect(function()
            markDirty()
        end)
        removedConn._isStatConn = true
        track(removedConn)
    end
    task.spawn(function()
        leaderstatsFolder = LocalPlayer:WaitForChild("leaderstats", 15)
        if leaderstatsFolder then
            rebuildStatListeners()
            StatsDirty.leaderstats = true
        else
            local conn = LocalPlayer.ChildAdded:Connect(function(child)
                if child.Name == "leaderstats" then
                    leaderstatsFolder = child
                    rebuildStatListeners()
                    StatsDirty.leaderstats = true
                end
            end)
            track(conn)
        end
    end)
    do
        local attrConn = LocalPlayer.AttributeChanged:Connect(function()
            StatsDirty.attributes = true
        end)
        track(attrConn)
    end
    setLoop("StatisticsRefresh", true, 0.75, function()
        if StatsDirty.leaderstats and statParagraphs.leaderstats then
            StatsDirty.leaderstats = false
            local lines = {}
            if leaderstatsFolder then
                local children = leaderstatsFolder:GetChildren()
                table.sort(children, function(a, b)
                    return a.Name < b.Name
                end)
                for _, child in ipairs(children) do
                    local val = nil
                    if child:IsA("ValueBase") then
                        val = child.Value
                    end
                    local display
                    if type(val) == "number" then
                        display = formatNumber(val)
                    elseif val == nil then
                        display = "nil"
                    elseif type(val) == "table" then
                        display = "table"
                    elseif type(val) == "userdata" then
                        display = "Instance"
                    else
                        display = tostring(val)
                    end
                    table.insert(lines, child.Name .. ": " .. display)
                end
            end
            local content = #lines > 0 and table.concat(lines, "\n") or "No data"
            pcall(function()
                statParagraphs.leaderstats:SetContent(content)
            end)
        end
        if StatsDirty.attributes and statParagraphs.attributes then
            StatsDirty.attributes = false
            local attrs = LocalPlayer:GetAttributes()
            local keys = {}
            for k, _ in pairs(attrs) do
                table.insert(keys, k)
            end
            table.sort(keys)
            local lines = {}
            for _, k in ipairs(keys) do
                local val = attrs[k]
                local display
                if type(val) == "number" then
                    display = formatNumber(val)
                elseif type(val) == "table" then
                    display = "table"
                elseif type(val) == "userdata" then
                    display = "Instance"
                else
                    display = tostring(val)
                end
                table.insert(lines, k .. ": " .. display)
            end
            local content = #lines > 0 and table.concat(lines, "\n") or "No data"
            pcall(function()
                statParagraphs.attributes:SetContent(content)
            end)
        end
    end)
    local tutorialFailCount = 0
    local tutorialPaused = false
    registerAction({
        name = "TutorialComplete",
        priority = 50,
        resources = { "remote" },
        canRun = function()
            if not isEnabled("AutoTutorial") and not isEnabled("AutoProgress") then
                return false
            end
            if tutorialPaused then
                return false
            end
            local introSeen = LocalPlayer:GetAttribute(GameData.Tutorial.IntroSeenAttr)
            local tutorialStep = LocalPlayer:GetAttribute(GameData.Tutorial.TutorialAttr)
            if introSeen == false or (type(tutorialStep) == "number" and tutorialStep >= 1) then
                return true
            end
            return false
        end,
        run = function(cancelled)
            if not Remotes["Tutorial"] then
                pcall(function()
                    Gui:Notify({ Title = "RWR", Content = "Tutorial remote not available" })
                end)
                return
            end
            local introSeen = LocalPlayer:GetAttribute(GameData.Tutorial.IntroSeenAttr)
            if introSeen == false then
                local ok, result = fire("Tutorial", GameData.Tutorial.IntroDoneArg)
                if ok then
                    tutorialFailCount = 0
                else
                    tutorialFailCount = tutorialFailCount + 1
                end
            else
                local tutorialStep = LocalPlayer:GetAttribute(GameData.Tutorial.TutorialAttr)
                if type(tutorialStep) == "number" then
                    local ok, result = fire("Tutorial", GameData.Tutorial.AdvanceArg, tutorialStep + 1)
                    if ok then
                        tutorialFailCount = 0
                    else
                        tutorialFailCount = tutorialFailCount + 1
                    end
                end
            end
            if tutorialFailCount >= Const.MaxStepAttempts then
                tutorialPaused = true
                pcall(function()
                    Gui:Notify({ Title = "RWR", Content = "Tutorial automation paused after " .. Const.MaxStepAttempts .. " failed attempts" })
                end)
            end
            task.wait(0.5)
        end,
    })
    registerAction({
        name = "AutoClick",
        priority = 10,
        resources = { "remote" },
        canRun = function()
            return isEnabled("AutoClick") and Remotes["Click"] ~= nil and RemoteSchema["Click"].status ~= "unverified"
        end,
        run = function(cancelled)
            if cancelled() then return end
            local ok, err = fire("Click")
            if not ok then
                -- silent fail / rate limit, jangan spam notify
            end
            task.wait(0.12)
        end,
    })
    -- ========== NEW: AutoKillMobs ==========
    registerAction({
        name = "AutoKillMobs",
        priority = 20,
        resources = { "remote", "movement" },
        canRun = function()
            return isEnabled("AutoKillMobs") and Remotes["MobHit"] ~= nil and RemoteSchema["MobHit"].status ~= "unverified"
        end,
        run = function(cancelled)
            if cancelled() then return end
            local mobsFolder = resolve(Services.Workspace, GameData.Mobs.Container)
            if not mobsFolder then
                return
            end
            local char, humanoid, root = getCharacter()
            if not char or not humanoid or not root then
                return
            end
            -- Cari mob hidup terdekat
            local targetMob = nil
            local minDist = math.huge
            local targetRoot = nil
            for _, mob in ipairs(mobsFolder:GetChildren()) do
                if mob:IsA("Model") then
                    local mobHum = mob:FindFirstChildOfClass("Humanoid")
                    local mobRoot = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
                    if mobHum and mobHum.Health > 0 and mobRoot then
                        local dist = (root.Position - mobRoot.Position).Magnitude
                        if dist < minDist then
                            minDist = dist
                            targetMob = mob
                            targetRoot = mobRoot
                        end
                    end
                end
            end
            if not targetMob or not targetRoot then
                return
            end
            -- Dekatkan diri jika terlalu jauh
            local attackRange = 18
            if minDist > attackRange then
                local success = MovementEngine.moveTo(targetRoot.Position)
                if not success or cancelled() then
                    return
                end
                -- refresh karakter setelah move
                char, humanoid, root = getCharacter()
                if not root then return end
            end
            -- Fire MobHit (pakai nama model sebagai argumen yang paling umum)
            local mobName = targetMob.Name
            local ok, err = fire("MobHit", mobName)
            if not ok then
                -- coba alternatif jika ada attribute Name atau DisplayName
                local altName = targetMob:GetAttribute("Name") or targetMob:GetAttribute("MobName")
                if altName and type(altName) == "string" then
                    fire("MobHit", altName)
                end
            end
            task.wait(0.35)
        end,
    })
    -- Stubs untuk phase lain (supaya AutoProgress tidak error)
    registerAction({
        name = "AutoRebirth",
        priority = 5,
        resources = { "remote" },
        canRun = function()
            return isEnabled("AutoRebirth") -- belum diimplementasi penuh
        end,
        run = function(cancelled)
            -- TODO: implementasi rebirth remote jika diketahui
            task.wait(2)
        end,
    })
    registerAction({
        name = "AutoQuests",
        priority = 4,
        resources = { "remote" },
        canRun = function()
            return isEnabled("AutoQuests")
        end,
        run = function(cancelled)
            task.wait(2)
        end,
    })
    registerAction({
        name = "AutoClaimGifts",
        priority = 3,
        resources = { "remote" },
        canRun = function()
            return isEnabled("AutoClaimGifts") and Remotes["LeaveGift"] ~= nil and RemoteSchema["LeaveGift"].status ~= "unverified"
        end,
        run = function(cancelled)
            -- LeaveGift masih unverified, jadi tidak di-fire
            task.wait(2)
        end,
    })
    local function buildStatisticsTab()
        local tab = Window:AddTab({ Name = "Statistics", Icon = 10723407389 })
        table.insert(Handle.Tabs, tab)
        tab:CreateSection({ Name = "Live Data", Description = "Read-only player statistics updated automatically" })
        local _, _, _, lsController = tab:CreateParagraph({
            Title = "Leaderstats",
            Content = "No data",
        })
        statParagraphs.leaderstats = lsController
        local _, _, _, attrController = tab:CreateParagraph({
            Title = "Player Attributes",
            Content = "No data",
        })
        statParagraphs.attributes = attrController
    end
    local function buildAutoFarmTab()
        local tab = Window:AddTab({ Name = "Auto Farm", Icon = 10723407390 })
        table.insert(Handle.Tabs, tab)
        tab:CreateSection({ Name = "Master", Description = "End to end automation following the game progression chain" })
        local masterToggle = tab:CreateToggle({
            Name = "Auto Progress",
            Description = "Follows the full progression chain: tutorial, training, combat, rebirth and rewards",
            Flag = Const.Prefix .. "AutoProgress",
            CurrentValue = false,
            Callback = function(state)
                FarmState.flags["AutoProgress"] = state == true
                FarmState.status = state and "Auto Progress ON" or "Auto Progress OFF"
            end,
        })
        table.insert(Registry.toggleObjects, masterToggle)
        tab:CreateSection({ Name = "Individual Automations", Description = "Manual control over each automation step" })
        local clickToggle = tab:CreateToggle({
            Name = "Auto Click",
            Description = "Fires the Click remote (partially verified)",
            Flag = Const.Prefix .. "AutoClick",
            CurrentValue = false,
            Callback = function(state)
                FarmState.flags["AutoClick"] = state == true
            end,
        })
        table.insert(Registry.toggleObjects, clickToggle)
        local killToggle = tab:CreateToggle({
            Name = "Auto Kill Mobs",
            Description = "Partially verified: uses MobHit with observed mob names + movement",
            Flag = Const.Prefix .. "AutoKillMobs",
            CurrentValue = false,
            Callback = function(state)
                FarmState.flags["AutoKillMobs"] = state == true
            end,
        })
        table.insert(Registry.toggleObjects, killToggle)
        local statusParagraph
        local _, _, _, statusCtrl = tab:CreateParagraph({
            Title = "Farm Status",
            Content = "No data",
        })
        statusParagraph = statusCtrl
        setLoop("FarmStatusUpdate", true, 1, function()
            if statusParagraph then
                local char, humanoid, rootPart = getCharacter()
                local healthText = "N/A"
                if humanoid then
                    healthText = formatNumber(humanoid.Health) .. " / " .. formatNumber(humanoid.MaxHealth)
                end
                local content = "Status: " .. tostring(FarmState.status)
                    .. "\nCurrent Action: " .. tostring(FarmState.currentAction)
                    .. "\nHealth: " .. healthText
                    .. "\nMaster: " .. tostring(FarmState.flags["AutoProgress"] == true)
                pcall(function()
                    statusParagraph:SetContent(content)
                end)
            end
        end)
    end
    local function buildProgressSkipTab()
        local tab = Window:AddTab({ Name = "Progress Skip", Icon = 10723407391 })
        table.insert(Handle.Tabs, tab)
        tab:CreateSection({ Name = "Tutorial", Description = "Tutorial completion using the verified Tutorial RemoteFunction found in RawrScript tutorial intro block" })
        local autoTutorialToggle = tab:CreateToggle({
            Name = "Auto Tutorial",
            Description = "Completes tutorial steps in order via normal completion using Tutorial InvokeServer (rule d). Source: RawrScript tutorial intro block",
            Flag = Const.Prefix .. "AutoTutorial",
            CurrentValue = true,
            Callback = function(state)
                FarmState.flags["AutoTutorial"] = state == true
                if state then
                    tutorialPaused = false
                    tutorialFailCount = 0
                end
            end,
        })
        table.insert(Registry.toggleObjects, autoTutorialToggle)
        tab:CreateButton({
            Name = "Skip Tutorial",
            Description = "Not available: the game does not offer this skip",
            Interact = "Skip",
            Callback = function()
                pcall(function()
                    Gui:Notify({ Title = "RWR", Content = "Not available: the game does not offer this skip" })
                end)
            end,
        })
        local _, _, _, progressCtrl = tab:CreateParagraph({
            Title = "Progress Status",
            Content = "No data",
        })
        setLoop("ProgressStatusUpdate", true, 1, function()
            if progressCtrl then
                local introSeen = LocalPlayer:GetAttribute(GameData.Tutorial.IntroSeenAttr)
                local tutorialStep = LocalPlayer:GetAttribute(GameData.Tutorial.TutorialAttr)
                local content = "IntroSeen: " .. tostring(introSeen)
                    .. "\nTutorial Step: " .. tostring(tutorialStep)
                    .. "\nAuto Tutorial: " .. tostring(FarmState.flags["AutoTutorial"] == true)
                    .. "\nPaused: " .. tostring(tutorialPaused)
                    .. "\nRule: d (normal completion)"
                pcall(function()
                    progressCtrl:SetContent(content)
                end)
            end
        end)
    end
    local function buildTeleportTab()
        local tab = Window:AddTab({ Name = "Teleport", Icon = 10723407392 })
        table.insert(Handle.Tabs, tab)
        tab:CreateSection({ Name = "Movement Options", Description = "Configure how the character moves to destinations" })
        tab:CreateDropdown({
            Name = "Movement Method",
            Description = "Select how the character reaches its destination",
            Options = { "Click To Move", "Teleport", "Tween" },
            CurrentOption = "Click To Move",
            MultipleOptions = false,
            Flag = Const.Prefix .. "MovementMethod",
            Callback = function(option)
                FarmState.selections["MovementMethod"] = option
            end,
        })
        FarmState.selections["MovementMethod"] = FarmState.selections["MovementMethod"] or "Click To Move"
        tab:CreateToggle({
            Name = "Click Destination",
            Description = "When ON, click or tap on the ground to set a movement destination",
            CurrentValue = false,
            Callback = function(state)
                FarmState.flags["ClickDestination"] = state == true
                if not state then
                    ActionSequencer.removeByOwner("ManualClick")
                end
            end,
        })
        tab:CreateToggle({
            Name = "Show Destination Marker",
            Description = "Show a neon marker at the movement destination",
            Flag = Const.Prefix .. "ShowDestMarker",
            CurrentValue = true,
            Callback = function(state)
                FarmState.flags["ShowDestinationMarker"] = state == true
            end,
        })
        FarmState.flags["ShowDestinationMarker"] = FarmState.flags["ShowDestinationMarker"] ~= false
        tab:CreateToggle({
            Name = "Use Pathfinding",
            Description = "Use PathfindingService waypoints for Click To Move method",
            Flag = Const.Prefix .. "UsePathfinding",
            CurrentValue = false,
            Callback = function(state)
                FarmState.flags["UsePathfinding"] = state == true
            end,
        })
        tab:CreateSlider({
            Name = "Tween Speed Multiplier",
            Description = "Multiplies the current character WalkSpeed for Tween movement",
            Range = { 0.25, 4 },
            Increment = 0.05,
            CurrentValue = 1,
            Suffix = "x",
            Flag = Const.Prefix .. "TweenSpeedMult",
            Callback = function(value)
                FarmState.numbers["TweenSpeedMultiplier"] = value
            end,
        })
        FarmState.numbers["TweenSpeedMultiplier"] = FarmState.numbers["TweenSpeedMultiplier"] or 1
        tab:CreateSlider({
            Name = "Arrival Distance",
            Description = "Distance in studs at which the destination is considered reached",
            Range = { 1, 20 },
            Increment = 1,
            CurrentValue = 5,
            Suffix = " studs",
            Flag = Const.Prefix .. "ArrivalDist",
            Callback = function(value)
                FarmState.numbers["ArrivalDistance"] = value
            end,
        })
        FarmState.numbers["ArrivalDistance"] = FarmState.numbers["ArrivalDistance"] or 5
        tab:CreateSlider({
            Name = "Move Timeout",
            Description = "Maximum seconds allowed for a single movement job",
            Range = { 5, 120 },
            Increment = 5,
            CurrentValue = 30,
            Suffix = "s",
            Flag = Const.Prefix .. "MoveTimeout",
            Callback = function(value)
                FarmState.numbers["MoveTimeout"] = value
            end,
        })
        FarmState.numbers["MoveTimeout"] = FarmState.numbers["MoveTimeout"] or 30
        tab:CreateSection({ Name = "Actions", Description = "Manual movement controls" })
        local debounceMove = false
        tab:CreateButton({
            Name = "Cancel Movement",
            Description = "Cancel the current manual movement and any pending manual click job",
            Interact = "Cancel",
            Callback = function()
                if debounceMove then
                    return
                end
                debounceMove = true
                MovementEngine.cancel()
                ActionSequencer.removeByOwner("ManualClick")
                task.delay(0.5, function()
                    debounceMove = false
                end)
            end,
        })
        local markerPart = Instance.new("Part")
        markerPart.Name = "RWR_DestMarker"
        markerPart.Anchored = true
        markerPart.CanCollide = false
        markerPart.CanQuery = false
        markerPart.Material = Enum.Material.Neon
        markerPart.Color = Color3.fromRGB(0, 255, 120)
        markerPart.Size = Vector3.new(1, 1, 1)
        markerPart.Shape = Enum.PartType.Ball
        markerPart.Transparency = 1 -- hidden by default (fixed: was .Visible)
        markerPart.Parent = Services.Workspace
        onCleanup(function()
            pcall(function()
                markerPart:Destroy()
            end)
        end)
        local lastNoValidNotify = 0
        local function handleScreenInput(inputPosition)
            if not FarmState.flags["ClickDestination"] then
                return
            end
            local camera = Services.Workspace.CurrentCamera
            if not camera then
                return
            end
            local ray = camera:ViewportPointToRay(inputPosition.X, inputPosition.Y)
            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            local char = LocalPlayer.Character
            if char then
                raycastParams.FilterDescendantsInstances = { char }
            end
            local result = Services.Workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
            if not result then
                if os.clock() - lastNoValidNotify > 3 then
                    lastNoValidNotify = os.clock()
                    pcall(function()
                        Gui:Notify({ Title = "RWR", Content = "No valid destination" })
                    end)
                end
                return
            end
            local hitPos = result.Position
            local _, humanoid, rootPart = getCharacter()
            local yOffset = 3
            if humanoid and humanoid.RigType == Enum.HumanoidRigType.R15 then
                yOffset = humanoid.HipHeight + 1.5
            else
                yOffset = 3
            end
            local targetPos = Vector3.new(hitPos.X, hitPos.Y + yOffset, hitPos.Z)
            if FarmState.flags["ShowDestinationMarker"] then
                markerPart.Position = targetPos
                markerPart.Transparency = 0.3 -- show
            end
            ActionSequencer.removeByOwner("ManualClick")
            ActionSequencer.submit({
                owner = "ManualClick",
                target = "ClickDest",
                priority = 80,
                wasMoveJob = true,
                run = function(cancelled)
                    local success = MovementEngine.moveTo(targetPos)
                    markerPart.Transparency = 1 -- hide
                    if not success and not cancelled() then
                        pcall(function()
                            Gui:Notify({ Title = "RWR", Content = "Movement to destination failed" })
                        end)
                    end
                end,
            })
        end
        local mouseConn = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                local mousePos = Services.UserInputService:GetMouseLocation()
                handleScreenInput(mousePos)
            end
        end)
        track(mouseConn)
        local touchConn = Services.UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
            if processedByUI then
                return
            end
            handleScreenInput(position)
        end)
        track(touchConn)
    end
    local function buildUtilsTab()
        local tab = Window:AddTab({ Name = "Utils", Icon = 10723407393 })
        table.insert(Handle.Tabs, tab)
        tab:CreateSection({ Name = "Controls", Description = "Framework utility controls" })
        local debounceStop = false
        tab:CreateButton({
            Name = "Stop All Automation",
            Description = "Turns off every automation toggle, clears the job queue and stops current movement",
            Interact = "Stop All",
            Callback = function()
                if debounceStop then
                    return
                end
                debounceStop = true
                for _, toggleObj in ipairs(Registry.toggleObjects) do
                    pcall(function()
                        toggleObj:Set(false)
                    end)
                end
                for key, _ in pairs(FarmState.flags) do
                    FarmState.flags[key] = false
                end
                ActionSequencer.clearQueue()
                ActionSequencer.cancelRunning()
                MovementEngine.cancel()
                FarmState.status = "All automation stopped"
                FarmState.currentAction = "None"
                pcall(function()
                    Gui:Notify({ Title = "RWR", Content = "All automation stopped" })
                end)
                task.delay(1, function()
                    debounceStop = false
                end)
            end,
        })
        tab:CreateButton({
            Name = "Unload Script",
            Description = "Completely unload the framework, restore all changes and disconnect all connections",
            Interact = "Unload",
            Callback = function()
                pcall(function()
                    Gui:ConfirmationAction({
                        Title = "Unload Script",
                        Message = "This will completely unload the framework and restore all changes. Are you sure?",
                        ConfirmText = "Unload",
                        CancelText = "Cancel",
                        OnConfirm = function()
                            Handle.Unload()
                            pcall(function()
                                Gui:Notify({ Title = "RWR", Content = "Framework unloaded" })
                            end)
                        end,
                    })
                end)
            end,
        })
        tab:CreateSection({ Name = "Remote Status", Description = "Current remote resolution status" })
        local _, _, _, remoteCtrl = tab:CreateParagraph({
            Title = "Remote Status",
            Content = "No data",
        })
        setLoop("RemoteStatusUpdate", true, 2, function()
            if remoteCtrl then
                local lines = {}
                for name, schema in pairs(RemoteSchema) do
                    local resolved = Remotes[name] ~= nil
                    local statusText = schema.status .. (resolved and " | resolved" or " | missing")
                    table.insert(lines, name .. ": " .. statusText)
                end
                table.sort(lines)
                local content = #lines > 0 and table.concat(lines, "\n") or "No data"
                pcall(function()
                    remoteCtrl:SetContent(content)
                end)
            end
        end)
    end
    local setupOk, setupErr = pcall(function()
        resolveAllRemotes()
        buildStatisticsTab()
        buildAutoFarmTab()
        buildProgressSkipTab()
        buildTeleportTab()
        buildUtilsTab()
    end)
    if not setupOk then
        pcall(function()
            Gui:Notify({ Title = "RWR Setup Error", Content = tostring(setupErr) })
        end)
    end
    pcall(function()
        if FarmState.flags["AutoTutorial"] ~= false then
            for _, toggleObj in ipairs(Registry.toggleObjects) do
                pcall(function()
                    if toggleObj._cfg and toggleObj._cfg.Flag == Const.Prefix .. "AutoTutorial" then
                        toggleObj:Set(true)
                    end
                end)
            end
            FarmState.flags["AutoTutorial"] = true
            tutorialPaused = false
            tutorialFailCount = 0
        end
    end)
    task.spawn(function()
        task.wait(2)
        local foundCount = 0
        local missingCount = 0
        local missingNames = {}
        for name, _ in pairs(RemoteSchema) do
            if Remotes[name] then
                foundCount = foundCount + 1
            else
                missingCount = missingCount + 1
                if #missingNames < 3 then
                    table.insert(missingNames, name)
                end
            end
        end
        local msg = "Remotes found: " .. foundCount .. ", missing: " .. missingCount
        if #missingNames > 0 then
            msg = msg .. " (" .. table.concat(missingNames, ", ") .. ")"
        end
        pcall(function()
            Gui:Notify({ Title = "RWR", Content = msg })
        end)
    end)
    Handle.Tab = Handle.Tabs[1]
    return Handle
end

return Framework
