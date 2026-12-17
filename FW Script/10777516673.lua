local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local UIS = game:GetService("UserInputService")
    local TS = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")
    local PathfindingService = game:GetService("PathfindingService")
    local Workspace = workspace
    local LP = Players.LocalPlayer

    local Handle = { Tabs = {}, Tab = nil, Unload = nil }
    local Cleanup = {}
    local Connections = {}
    local Gen = {}
    local Named = {}
    local AllToggles = {}
    local State = {
        CurrentJob = nil,
        Running = {},
        LastFire = {},
        Char = nil, Hum = nil, Root = nil,
        Marker = nil, Tween = nil,
        ClickConn = nil,
        ClickJobSubmitted = false,
        ActiveMovement = false,
        MoveGen = 0,
    }
    local FarmState = {
        flags = {
            ShowMarker = true,
        },
        selections = {
            MovementMethod = "Click To Move",
            CrateId = 1,
        },
        numbers = {
            ThrowDelay = 1,
            RevealDelay = 1,
            TrainDelay = 8,
            RepDelay = 5,
            SellDelay = 3,
            ClaimDelay = 5,
            ShopDelay = 2,
            PlaceDelay = 3,
            PerTargetCooldown = 3,
            TweenSpeedMultiplier = 1,
            ArrivalDistance = 3,
            MoveTimeout = 15,
        },
        AutoTargets = {},
        AnimSkip = {},
    }
    local GameState = {}
    local ActionDelay = 1
    local PostMoveDelay = 0.35
    local MaxAutoElements = 100
    local uiErrorShown = false
    local inboundWatch = { State = nil, Notify = nil }

    local PersistentLoops = {
        ActionSequencer = true,
        StatisticsRefresh = true,
        InvDisplay = true,
        UtilStatus = true,
    }

    local function onCleanup(fn)
        table.insert(Cleanup, fn)
    end

    local function track(c)
        if c then
            table.insert(Connections, c)
        end
        return c
    end

    local prevGenv = nil
    pcall(function()
        if typeof(getgenv) == "function" then
            prevGenv = getgenv()
        else
            prevGenv = _G
        end
    end)
    if prevGenv and type(prevGenv.__CatchUnload) == "function" then
        pcall(prevGenv.__CatchUnload)
    end

    local unloaded = false
    local stopping = false
    local ActionSequencer = { queue = {} }

    local function Unload()
        if unloaded then return end
        unloaded = true
        State.MoveGen = (State.MoveGen or 0) + 1
        for k in pairs(Gen) do
            Gen[k] = (Gen[k] or 0) + 1
        end
        for _, c in ipairs(Connections) do
            pcall(function() c:Disconnect() end)
        end
        table.clear(Connections)
        for i = #Cleanup, 1, -1 do
            pcall(Cleanup[i])
        end
        table.clear(Cleanup)
        table.clear(State.Running)
        table.clear(ActionSequencer.queue)
        State.CurrentJob = nil
        State.ActiveMovement = false
        if State.Tween then
            pcall(function() State.Tween:Cancel() end)
            State.Tween = nil
        end
        if State.Marker then
            pcall(function() State.Marker:Destroy() end)
            State.Marker = nil
        end
        pcall(function()
            local char = LP.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                root.Anchored = false
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        if prevGenv then
            pcall(function() prevGenv.__CatchUnload = nil end)
        end
    end
    Handle.Unload = Unload
    if prevGenv then
        pcall(function() prevGenv.__CatchUnload = Unload end)
    end

    local function setLoop(name, active, intervalFn, fn)
        local cur = (Gen[name] or 0) + 1
        Gen[name] = cur
        if not active or unloaded then return end
        task.spawn(function()
            while Gen[name] == cur and not unloaded do
                pcall(fn)
                if Gen[name] ~= cur or unloaded then break end
                local w = 1
                if type(intervalFn) == "function" then
                    local ok, r = pcall(intervalFn)
                    if ok and type(r) == "number" and r > 0 then
                        w = r
                    end
                end
                local elapsed = 0
                while elapsed < w do
                    if Gen[name] ~= cur or unloaded then return end
                    local step = math.min(0.25, w - elapsed)
                    task.wait(step)
                    elapsed = elapsed + step
                end
            end
        end)
    end

    local function resolve(root, ...)
        local node = root
        for _, p in ipairs({ ... }) do
            if node == nil then return nil end
            node = node:FindFirstChild(p)
            if node == nil then return nil end
        end
        return node
    end

    local function getCharacter()
        local char = LP.Character
        if not char or not char.Parent then return nil, nil, nil end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then return nil, nil, nil end
        return char, hum, root
    end

    local function refreshCharacter()
        State.Char, State.Hum, State.Root = getCharacter()
    end

    pcall(function()
        refreshCharacter()
        track(LP.CharacterAdded:Connect(function(char)
            task.spawn(function()
                for _ = 1, 24 do
                    if unloaded or not char.Parent then return end
                    if char:FindFirstChildOfClass("Humanoid") and char:FindFirstChild("HumanoidRootPart") then
                        break
                    end
                    task.wait(0.15)
                end
                refreshCharacter()
            end)
        end))
        track(LP.CharacterRemoving:Connect(function()
            State.Char, State.Hum, State.Root = nil, nil, nil
            State.MoveGen = (State.MoveGen or 0) + 1
            if State.Tween then
                pcall(function() State.Tween:Cancel() end)
                State.Tween = nil
            end
        end))
    end)

    local RemoteSchema = {}
    local function addRemote(name, kind, params, minInt, status)
        RemoteSchema[name] = {
            name = name,
            path = "ReplicatedStorage._Net." .. name,
            kind = kind,
            params = params,
            minInterval = minInt or 0.1,
            status = status or "verified",
            instance = nil,
        }
    end
    addRemote("Throw", "RemoteFunction", {
        { name = "power", type = "number" },
        { name = "index", type = "number" },
        { name = "lucky", type = "boolean" },
    }, 0.5)
    addRemote("ThrowFocus", "RemoteEvent", {
        { name = "focus", type = "number_or_boolean" },
    }, 0.05, "partially_verified")
    addRemote("Hold", "RemoteFunction", {
        { name = "itemId", type = "string" },
    }, 0.3)
    addRemote("Place", "RemoteFunction", {
        { name = "itemId", type = "string" },
        { name = "x", type = "number" },
        { name = "y", type = "number" },
    }, 0.3)
    addRemote("PlaceBest", "RemoteFunction", {}, 0.3)
    addRemote("PickUp", "RemoteFunction", {
        { name = "itemId", type = "string" },
    }, 0.3)
    addRemote("SellAll", "RemoteFunction", {}, 0.5)
    addRemote("Revealed", "RemoteEvent", {}, 0.1)
    addRemote("TrainStart", "RemoteEvent", {}, 0.5)
    addRemote("TrainStop", "RemoteEvent", {}, 0.5)
    addRemote("Rep", "RemoteEvent", {
        { name = "active", type = "boolean" },
    }, 0.5)
    addRemote("BuyCrate", "RemoteFunction", {
        { name = "crateId", type = "number" },
    }, 0.5)
    addRemote("ClaimDaily", "RemoteFunction", {}, 0.5)
    addRemote("BuyBar", "RemoteFunction", {}, 0.5)
    addRemote("ClaimIndexAll", "RemoteFunction", {}, 0.5)
    addRemote("ClaimQuest", "RemoteFunction", {
        { name = "questId", type = "number" },
    }, 0.5)
    addRemote("UpdatesSeen", "RemoteEvent", {}, 0.1)
    addRemote("Notify", "RemoteEvent", {
        { name = "kind", type = "string" },
        { name = "msg", type = "string" },
        { name = "cat", type = "string" },
    }, 0.1, "verified_s2c")
    addRemote("State", "RemoteEvent", {
        { name = "state", type = "table" },
    }, 0.1, "verified_s2c")
    addRemote("ThrowFx", "RemoteEvent", {
        { name = "player", type = "Player" },
        { name = "x", type = "number" },
        { name = "y", type = "number" },
        { name = "z", type = "number" },
        { name = "itemKey", type = "string" },
        { name = "a", type = "number" },
        { name = "b", type = "number" },
    }, 0.1, "verified_s2c")

    local GameData = {
        Attributes = {
            "BonusMult", "BoostCash", "BoostLuck", "BoostTraining",
            "CaseMeter", "Cases", "DailyClaimed", "DailyNext", "DataLoaded",
            "FreeClaimed", "FriendBoost", "FriendsHere", "GroupClaimed",
            "HomeSpawn", "Income", "LuckyThrows", "Money", "OfflineAway",
            "OfflineCash", "OfflinePaid", "Plot", "Power", "QuestWindow",
            "Quests", "SeasonFree", "SeasonPrem", "SeasonPremium",
            "SeasonStars", "SeenIntro", "StarterPack", "StarterPackLeft",
            "Trail", "Training", "Tutorial", "UpdatesSeen",
        },
        Leaderstats = { "Money", "Money/s", "Throw Power" },
        State = {
            Keys = {
                "IndexClaimed", "Index", "IndexCards", "Slots", "Crate",
                "Inv", "Placed", "Cupid", "Crates", "Caught", "BestZone", "Bar",
            },
            InvFields = { "m", "s", "k", "c" },
            BarTiers = { [1] = "Basic", [2] = "Iron", [3] = "Golden" },
            CrateNames = {
                [1] = "Default",
                [2] = "Golden Case",
                [3] = "Beach Case",
                [4] = "Diamond Case",
                [5] = "Cake Case",
            },
            QuestKinds = { "Sell", "Throw", "Mutated", "Play", "Reps" },
            QuestDifficulties = { "Easy", "Medium", "Hard" },
            QuestFields = { "p", "c", "d", "k", "n" },
        },
        Zones = {
            "Forest_4", "Forest_5", "Beach_1", "Beach_2", "Beach_3",
            "Arctic_6", "Volcano_4",
        },
        SoundConfigs = {
            Climbing = { SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3", Looped = true },
            Died = { SoundId = "rbxasset://sounds/uuhhh.mp3" },
            FreeFalling = { SoundId = "rbxasset://sounds/action_falling.ogg", Looped = true },
            GettingUp = { SoundId = "rbxasset://sounds/action_get_up.mp3" },
            Jumping = { SoundId = "rbxasset://sounds/action_jump.mp3" },
            Landing = { SoundId = "rbxasset://sounds/action_jump_land.mp3" },
            Running = { SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3", Looped = true, Pitch = 1.85 },
            Splash = { SoundId = "rbxasset://sounds/impact_water.mp3" },
            Swimming = { SoundId = "rbxasset://sounds/action_swim.mp3", Looped = true, Pitch = 1.6 },
        },
        SoundFlags = {
            "UserSoundsUseRelativeVelocity2",
            "UserNewCharacterSoundsApi3",
            "UserFixCharSoundsEmitters",
            "UserFixCharSoundsEmitterRootPart",
        },
        BiomePresets = {
            "Snow", "Blizzard", "Dust", "Mist", "Fog", "Motes", "Fireflies",
            "Embers", "Ash", "Bubbles", "Marine",
        },
        BiomeLightProps = {
            "Ambient", "OutdoorAmbient", "Brightness", "ColorShift_Top",
            "ColorShift_Bottom", "EnvironmentDiffuseScale",
            "EnvironmentSpecularScale", "ExposureCompensation",
        },
        Interactables = {},
        Animations = {},
        Base = nil,
        RarityOrder = nil,
        Stages = nil,
        Inferred = {},
    }

    local function readAttr(name, default)
        local ok, v = pcall(function()
            return LP:GetAttribute(name)
        end)
        if ok and v ~= nil then return v end
        return default
    end

    local function getStateField(key, default)
        if type(GameState) == "table" and GameState[key] ~= nil then
            return GameState[key]
        end
        return default
    end

    local function notify(title, content)
        pcall(function()
            if Gui and type(Gui.Notify) == "function" then
                Gui:Notify({ Title = tostring(title), Content = tostring(content) })
            end
        end)
    end

    local function showUiError(method, err)
        if uiErrorShown then return end
        uiErrorShown = true
        notify("UI", tostring(method) .. " failed: " .. tostring(err))
    end

    local function nowUnix()
        local n = os.time()
        pcall(function()
            n = DateTime.now().UnixTimestamp
        end)
        return n
    end

    local function setNumber(key, v)
        local n = tonumber(v)
        if n then
            FarmState.numbers[key] = n
        end
    end

    local function optionText(opt)
        if type(opt) == "string" then
            return opt
        end
        if type(opt) == "table" then
            if type(opt[1]) == "string" then
                return opt[1]
            end
            if type(opt.Option) == "string" then
                return opt.Option
            end
            if type(opt.Name) == "string" then
                return opt.Name
            end
        end
        return nil
    end

    local function trim(s)
        if type(s) ~= "string" then return "" end
        return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function joinLines(lines, emptyText)
        if type(lines) ~= "table" or #lines == 0 then
            return emptyText or "No data"
        end
        local cap = 50
        if #lines <= cap then
            return table.concat(lines, "\n")
        end
        local slice = {}
        for i = 1, cap do
            slice[i] = lines[i]
        end
        slice[cap + 1] = "... +" .. tostring(#lines - cap)
        return table.concat(slice, "\n")
    end

    local function clipText(v)
        local s
        local t = typeof(v)
        if t == "table" or t == "Instance" then
            s = t
        else
            s = tostring(v)
        end
        if #s > 140 then
            s = s:sub(1, 137) .. "..."
        end
        return s
    end

    local function isRemote(inst)
        return inst and (inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent"))
    end

    local function bindInbound()
        local st = RemoteSchema.State
        if st and isRemote(st.instance) and st.instance.Parent and inboundWatch.State ~= st.instance then
            inboundWatch.State = st.instance
            track(st.instance.OnClientEvent:Connect(function(stateTable)
                if type(stateTable) == "table" then
                    GameState = stateTable
                end
            end))
        end
        local nt = RemoteSchema.Notify
        if nt and isRemote(nt.instance) and nt.instance.Parent and inboundWatch.Notify ~= nt.instance then
            inboundWatch.Notify = nt.instance
            track(nt.instance.OnClientEvent:Connect(function(kind, msg)
                if kind == "err" then
                    notify("Server", msg)
                end
            end))
        end
    end

    local function resolveRemotes()
        local net = RS:FindFirstChild("_Net")
        if not net then
            return 0, { "_Net" }
        end
        local found = 0
        local missing = {}
        for name, schema in pairs(RemoteSchema) do
            local inst = net:FindFirstChild(name)
            if isRemote(inst) then
                schema.instance = inst
                found = found + 1
            else
                schema.instance = nil
                table.insert(missing, name)
            end
        end
        bindInbound()
        return found, missing
    end

    local function ensureRemote(name)
        local schema = RemoteSchema[name]
        if not schema then return nil end
        if isRemote(schema.instance) and schema.instance.Parent then
            return schema.instance
        end
        schema.instance = nil
        local net = RS:FindFirstChild("_Net")
        if not net then return nil end
        local inst = net:FindFirstChild(name)
        if isRemote(inst) then
            schema.instance = inst
            bindInbound()
            return inst
        end
        return nil
    end

    local function fireRemote(name, ...)
        if unloaded then return false, "unloaded" end
        local schema = RemoteSchema[name]
        if not schema then return false, "no_schema" end
        if schema.status == "verified_s2c" then
            return false, "server_to_client"
        end
        local inst = schema.instance
        if not isRemote(inst) or not inst.Parent then
            inst = ensureRemote(name)
        end
        if not inst then return false, "no_remote" end
        local minInt = schema.minInterval or 0.1
        local last = State.LastFire[name] or 0
        local waitFor = minInt - (os.clock() - last)
        if waitFor > 0 then
            task.wait(waitFor)
            if unloaded then return false, "unloaded" end
            if not inst.Parent then
                inst = ensureRemote(name)
                if not inst then return false, "no_remote" end
            end
        end
        State.LastFire[name] = os.clock()
        if inst:IsA("RemoteFunction") then
            return pcall(function(...)
                return inst:InvokeServer(...)
            end, ...)
        end
        return pcall(function(...)
            inst:FireServer(...)
        end, ...)
    end

    function ActionSequencer.submit(owner, priority, runFn, timeout, replace)
        if unloaded then return false end
        if replace then
            for i = #ActionSequencer.queue, 1, -1 do
                if ActionSequencer.queue[i].owner == owner then
                    table.remove(ActionSequencer.queue, i)
                end
            end
            if State.Running[owner] then
                State.MoveGen = (State.MoveGen or 0) + 1
                if State.Tween then
                    pcall(function() State.Tween:Cancel() end)
                end
            end
        else
            for _, job in ipairs(ActionSequencer.queue) do
                if job.owner == owner then return false end
            end
            if State.Running[owner] then return false end
        end
        table.insert(ActionSequencer.queue, {
            owner = owner,
            priority = priority or 100,
            run = runFn,
            timeout = timeout or 20,
        })
        return true
    end

    function ActionSequencer.clear()
        table.clear(ActionSequencer.queue)
    end

    local function jobMoveTimeout()
        return (tonumber(FarmState.numbers.MoveTimeout) or 15) + PostMoveDelay + 6
    end

    setLoop("ActionSequencer", true, function()
        return 0.15
    end, function()
        if State.CurrentJob or #ActionSequencer.queue == 0 then return end
        local bestIdx, bestPriority = 1, 999999
        for i, job in ipairs(ActionSequencer.queue) do
            if job.priority < bestPriority then
                bestPriority = job.priority
                bestIdx = i
            end
        end
        local job = table.remove(ActionSequencer.queue, bestIdx)
        if not job then return end
        State.CurrentJob = job.owner
        State.Running[job.owner] = true
        task.spawn(function()
            local finished = false
            task.spawn(function()
                pcall(job.run)
                finished = true
            end)
            local started = os.clock()
            local limit = tonumber(job.timeout) or 20
            while not finished and not unloaded and (os.clock() - started) < limit do
                task.wait(0.05)
            end
            if not finished then
                State.MoveGen = (State.MoveGen or 0) + 1
                if State.Tween then
                    pcall(function() State.Tween:Cancel() end)
                end
                local grace = os.clock()
                while not finished and (os.clock() - grace) < 1 do
                    task.wait(0.05)
                end
            end
            if not unloaded then
                task.wait(ActionDelay)
            end
            if State.CurrentJob == job.owner then
                State.CurrentJob = nil
            end
            State.Running[job.owner] = nil
        end)
    end)

    local function ensureMarker()
        if State.Marker and State.Marker.Parent then
            return State.Marker
        end
        local ok, m = pcall(function()
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanCollide = false
            p.CanQuery = false
            p.CanTouch = false
            p.Material = Enum.Material.Neon
            p.Color = Color3.fromRGB(0, 200, 255)
            p.Size = Vector3.new(2, 0.4, 2)
            p.Name = "CatchDestinationMarker"
            p.Parent = Workspace
            return p
        end)
        if ok and m then
            State.Marker = m
            return m
        end
        return nil
    end

    local function showMarker(pos)
        if not FarmState.flags.ShowMarker then return end
        if typeof(pos) ~= "Vector3" then return end
        local m = ensureMarker()
        if m then
            m.CFrame = CFrame.new(pos)
            m.Transparency = 0
        end
    end

    local function hideMarker()
        if State.Marker then
            pcall(function()
                State.Marker.Transparency = 1
            end)
        end
    end

    local function arrivedAt(pos, dest, dist)
        if typeof(pos) ~= "Vector3" or typeof(dest) ~= "Vector3" then return false end
        local delta = pos - dest
        local flat = Vector3.new(delta.X, 0, delta.Z).Magnitude
        return flat <= dist or delta.Magnitude <= dist
    end

    local function lookCFrame(root, position)
        local look = root.CFrame.LookVector
        if look.Magnitude < 0.05 then
            return CFrame.new(position)
        end
        return CFrame.new(position, position + look)
    end

    local function aborted(moveGen)
        return unloaded or (State.MoveGen or 0) ~= moveGen
    end

    local function prepareHumanoid(hum)
        pcall(function()
            if hum.Sit then hum.Sit = false end
            if hum.PlatformStand then hum.PlatformStand = false end
        end)
    end

    local function directMove(position, moveGen, timeout, arrive)
        local started = os.clock()
        local nextReissue = 0
        while os.clock() - started < timeout do
            if aborted(moveGen) then return false end
            local _, hum, root = getCharacter()
            if not hum or not root then return false end
            if arrivedAt(root.Position, position, arrive) then return true end
            if os.clock() >= nextReissue then
                pcall(function()
                    hum:MoveTo(position)
                end)
                nextReissue = os.clock() + 1.2
            end
            task.wait(0.15)
        end
        local _, _, root = getCharacter()
        if root and arrivedAt(root.Position, position, arrive) then
            return true
        end
        return false
    end

    local function followPath(position, moveGen, timeout, arrive)
        local _, hum, root = getCharacter()
        if not hum or not root then return false end
        local path = PathfindingService:CreatePath({
            AgentRadius = 2,
            AgentHeight = 5,
            AgentCanJump = true,
            AgentCanClimb = true,
            WaypointSpacing = 4,
        })
        local computed = false
        local okCompute = pcall(function()
            path:ComputeAsync(root.Position, position)
            computed = path.Status == Enum.PathStatus.Success
        end)
        if aborted(moveGen) then return false end
        if not okCompute or not computed then return nil end
        local waypoints = path:GetWaypoints()
        local started = os.clock()
        for _, wp in ipairs(waypoints) do
            if aborted(moveGen) then return false end
            if os.clock() - started >= timeout then return nil end
            local _, h, r = getCharacter()
            if not h or not r then return false end
            if wp.Action == Enum.PathWaypointAction.Jump then
                h.Jump = true
            end
            pcall(function()
                h:MoveTo(wp.Position)
            end)
            local wpStart = os.clock()
            local reachedWp = false
            while os.clock() - wpStart < 3 do
                if aborted(moveGen) then return false end
                if os.clock() - started >= timeout then return nil end
                local _, h2, r2 = getCharacter()
                if not h2 or not r2 then return false end
                if arrivedAt(r2.Position, wp.Position, math.max(arrive, 4)) or arrivedAt(r2.Position, position, arrive) then
                    reachedWp = true
                    break
                end
                if os.clock() - wpStart >= 1.4 then
                    pcall(function()
                        h2:MoveTo(wp.Position)
                    end)
                end
                task.wait(0.1)
            end
            if not reachedWp then
                return nil
            end
            if arrivedAt(r.Position, position, arrive) then
                return true
            end
            local _, _, r3 = getCharacter()
            if r3 and arrivedAt(r3.Position, position, arrive) then
                return true
            end
        end
        local _, _, r4 = getCharacter()
        if r4 and arrivedAt(r4.Position, position, arrive) then
            return true
        end
        return nil
    end

    local MovementEngine = {}
    function MovementEngine.moveTo(position, _)
        local _, hum, root = getCharacter()
        if not hum or not root then return false end
        if typeof(position) ~= "Vector3" then return false end
        local moveGen = State.MoveGen or 0
        local arrive = tonumber(FarmState.numbers.ArrivalDistance) or 3
        if arrivedAt(root.Position, position, arrive) then
            return true
        end
        State.ActiveMovement = true
        prepareHumanoid(hum)
        local method = FarmState.selections.MovementMethod or "Click To Move"
        local timeout = tonumber(FarmState.numbers.MoveTimeout) or 15
        local function finish(ok)
            State.ActiveMovement = false
            if (State.MoveGen or 0) == moveGen then
                hideMarker()
            end
            return ok and not aborted(moveGen)
        end
        local function waitPost()
            local started = os.clock()
            while os.clock() - started < PostMoveDelay do
                if aborted(moveGen) then return false end
                task.wait(0.05)
            end
            return not aborted(moveGen)
        end
        if method == "Teleport" then
            local ok = pcall(function()
                root.CFrame = lookCFrame(root, position)
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end)
            if not ok or aborted(moveGen) then
                return finish(false)
            end
            if not waitPost() then
                return finish(false)
            end
            return finish(true)
        end
        if method == "Tween" then
            local wasAnchored = root.Anchored
            local function restore()
                local _, _, r = getCharacter()
                if not r then return end
                pcall(function()
                    r.Anchored = wasAnchored
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.AssemblyAngularVelocity = Vector3.zero
                end)
            end
            local dist = (root.Position - position).Magnitude
            local speed = hum.WalkSpeed
            if speed <= 1 then speed = 16 end
            local mult = tonumber(FarmState.numbers.TweenSpeedMultiplier) or 1
            if mult <= 0 then mult = 1 end
            local dur = dist / (speed * mult)
            if dur < 0.05 then dur = 0.05 end
            if dur > timeout then dur = timeout end
            local played = false
            local okTween = pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.Anchored = true
                local tween = TS:Create(root, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
                    CFrame = lookCFrame(root, position),
                })
                State.Tween = tween
                tween:Play()
                tween.Completed:Wait()
                played = true
            end)
            if State.Tween then
                pcall(function() State.Tween:Cancel() end)
                State.Tween = nil
            end
            restore()
            if not okTween or not played or aborted(moveGen) then
                if aborted(moveGen) then
                    return finish(false)
                end
                local _, h2, r2 = getCharacter()
                if h2 and r2 then
                    pcall(function()
                        r2.CFrame = lookCFrame(r2, position)
                        r2.AssemblyLinearVelocity = Vector3.zero
                        r2.AssemblyAngularVelocity = Vector3.zero
                    end)
                end
            end
            if aborted(moveGen) then
                return finish(false)
            end
            if not waitPost() then
                return finish(false)
            end
            return finish(true)
        end
        local started = os.clock()
        local walked = false
        if FarmState.flags.UsePathfinding then
            local pathResult = followPath(position, moveGen, timeout, arrive)
            if pathResult == true then
                walked = true
            elseif pathResult == false then
                return finish(false)
            end
        end
        if not walked then
            local left = timeout - (os.clock() - started)
            if left < 0.4 then
                return finish(false)
            end
            walked = directMove(position, moveGen, left, arrive)
        end
        if not walked or aborted(moveGen) then
            return finish(false)
        end
        if not waitPost() then
            return finish(false)
        end
        return finish(true)
    end

    local function bestItemInInv()
        local inv = getStateField("Inv", {})
        if type(inv) ~= "table" then return nil end
        local bestKey, bestVal = nil, -1
        for k, v in pairs(inv) do
            if type(v) == "table" then
                local m = tonumber(v.m) or tonumber(v.s) or 0
                if m > bestVal then
                    bestVal = m
                    bestKey = k
                end
            end
        end
        return bestKey
    end

    local function coerceId(v)
        local tv = type(v)
        if tv == "string" then
            if v ~= "" then return v end
            return nil
        end
        if tv == "number" then
            return v
        end
        if tv == "table" then
            local id = v.id or v.Id or v.itemId or v.ItemId or v.uuid or v.UUID or v.key or v.Key
            if type(id) == "string" or type(id) == "number" then
                return id
            end
            if type(v.k) == "string" or type(v.k) == "number" then
                return v.k
            end
        end
        return nil
    end

    local function firstPlacedItem()
        local placed = getStateField("Placed", nil)
        if type(placed) ~= "table" then return nil end
        if #placed > 0 then
            for i = 1, #placed do
                local id = coerceId(placed[i])
                if id ~= nil then return id end
            end
        end
        for k, v in pairs(placed) do
            local id = coerceId(v)
            if id ~= nil then return id end
            if v == true and (type(k) == "string" or type(k) == "number") then
                return k
            end
        end
        return nil
    end

    local function keyClaimed(cards, k)
        if type(cards) ~= "table" then return false end
        if cards[k] then return true end
        local s = tostring(k)
        if cards[s] then return true end
        local n = tonumber(k)
        if n ~= nil and cards[n] then return true end
        return false
    end

    local function regToggle(t)
        if type(t) == "table" then
            table.insert(AllToggles, t)
            return t
        end
        return nil
    end

    local function setToggle(t, state)
        if type(t) ~= "table" then return end
        if type(t.Set) == "function" then
            pcall(function()
                t:Set(state)
            end)
            return
        end
        if type(t.SetValue) == "function" then
            pcall(function()
                t:SetValue(state)
            end)
        end
    end

    local function clearAllAutomation()
        if stopping then return end
        stopping = true
        for _, t in ipairs(AllToggles) do
            setToggle(t, false)
        end
        ActionSequencer.clear()
        State.MoveGen = (State.MoveGen or 0) + 1
        if State.Tween then
            pcall(function() State.Tween:Cancel() end)
        end
        hideMarker()
        for k in pairs(Gen) do
            if not PersistentLoops[k] then
                Gen[k] = (Gen[k] or 0) + 1
            end
        end
        table.clear(State.Running)
        State.CurrentJob = nil
        State.ActiveMovement = false
        local _, hum, root = getCharacter()
        if hum and root then
            pcall(function()
                hum:MoveTo(root.Position)
            end)
        end
        stopping = false
        notify("Utils", "All automation stopped")
    end

    local function fullNameOf(inst)
        if not inst then return "none" end
        local ok, name = pcall(function()
            return inst:GetFullName()
        end)
        if ok and type(name) == "string" and name ~= "" then
            return name
        end
        return tostring(inst)
    end

    local function inPlayerCharacter(inst)
        local node = inst
        while node and node ~= Workspace do
            if node:IsA("Model") then
                local ok, plr = pcall(function()
                    return Players:GetPlayerFromCharacter(node)
                end)
                if ok and plr then
                    return true
                end
            end
            node = node.Parent
        end
        return false
    end

    local function callUi(obj, method, props)
        local ok, r1, r2, r3, r4, r5 = pcall(function()
            return obj[method](obj, props)
        end)
        if not ok then
            showUiError(method, r1)
            return nil
        end
        local list = { r1, r2, r3, r4, r5 }
        local fallback = nil
        for i = 1, 5 do
            local v = list[i]
            if type(v) == "table" then
                if type(v.SetContent) == "function" or type(v.Set) == "function" or type(v.SetValue) == "function" then
                    return v
                end
                if not fallback then
                    fallback = v
                end
            end
        end
        return fallback
    end

    local function makeParagraph(tab, title, content)
        local ok, r1, r2, r3, r4 = pcall(function()
            return tab:CreateParagraph({ Title = title, Content = content })
        end)
        if not ok then
            showUiError("CreateParagraph", r1)
            return nil
        end
        local ctrl = nil
        if type(r4) == "table" and type(r4.SetContent) == "function" then
            ctrl = r4
        elseif type(r1) == "table" and type(r1.SetContent) == "function" then
            ctrl = r1
        elseif type(r4) == "table" and type(r4.Set) == "function" then
            ctrl = r4
        elseif type(r1) == "table" and type(r1.Set) == "function" then
            ctrl = r1
        end
        if type(ctrl) ~= "table" then
            return nil
        end
        if type(ctrl.SetContent) == "function" then
            return ctrl
        end
        if type(ctrl.Set) == "function" then
            return {
                SetContent = function(_, text)
                    pcall(function()
                        ctrl:Set({ Title = title, Content = text })
                    end)
                end,
            }
        end
        return nil
    end

    local function makeSection(tab, name, desc)
        pcall(function()
            tab:CreateSection({ Name = name, Description = desc })
        end)
    end

    local function makeToggle(tab, props)
        local ok, toggle = pcall(function()
            return tab:CreateToggle(props)
        end)
        if not ok then
            showUiError("CreateToggle", toggle)
            return nil
        end
        if type(toggle) ~= "table" then
            return nil
        end
        return regToggle(toggle)
    end

    local function makeSlider(tab, props)
        callUi(tab, "CreateSlider", props)
    end

    local function makeDropdown(tab, props)
        callUi(tab, "CreateDropdown", props)
    end

    local function makeButton(tab, props)
        callUi(tab, "CreateButton", props)
    end

    local function promptPoint(prompt)
        local parent = prompt and prompt.Parent
        if not parent then return nil end
        if parent:IsA("Attachment") then
            return parent.WorldPosition
        end
        if parent:IsA("BasePart") then
            return parent.Position + Vector3.new(0, parent.Size.Y * 0.5, 0)
        end
        if parent:IsA("Model") then
            local ok, cf = pcall(function()
                return parent:GetPivot()
            end)
            if ok and typeof(cf) == "CFrame" then
                return cf.Position
            end
        end
        return nil
    end

    local function standPoint(worldPos, root)
        local _, hum, r = getCharacter()
        local lift = 3
        if hum and r then
            lift = (hum.HipHeight or 2) + (r.Size.Y * 0.5)
        end
        local from = root and root.Position or worldPos
        local flat = Vector3.new(worldPos.X - from.X, 0, worldPos.Z - from.Z)
        local dist = flat.Magnitude
        local dir = dist > 0.05 and flat.Unit or Vector3.new(0, 0, 1)
        local back = math.clamp(dist * 0.2, 2, 6)
        local spot = worldPos - dir * back
        return Vector3.new(spot.X, worldPos.Y + lift, spot.Z)
    end

    local function stopHumanoid()
        local _, hum, root = getCharacter()
        if hum and root then
            pcall(function()
                hum:MoveTo(root.Position)
            end)
        end
    end

    local function buildTabs()
        local Tabs = {}
        local function newTab(name)
            local ok, tab = pcall(function()
                return Window:CreateTab(name)
            end)
            if ok and type(tab) == "table" then
                table.insert(Handle.Tabs, tab)
                if Handle.Tab == nil then
                    Handle.Tab = tab
                end
                Tabs[name] = tab
                return tab
            end
            if not ok then
                showUiError("CreateTab", tab)
            end
            return nil
        end

        local statsTab = newTab("Statistics")
        if statsTab then
            makeSection(statsTab, "Live Data", "Reads LocalPlayer leaderstats and attributes")
            local lsCtrl = makeParagraph(statsTab, "Leaderstats", "No data")
            local atCtrl = makeParagraph(statsTab, "Player Attributes", "No data")
            local dirty = true
            local statsFolderRef = nil
            local statConns = {}
            local function detachStats()
                for _, c in ipairs(statConns) do
                    pcall(function() c:Disconnect() end)
                end
                table.clear(statConns)
            end
            local function attachStats(folder)
                detachStats()
                statsFolderRef = folder
                if not folder then return end
                for _, child in ipairs(folder:GetChildren()) do
                    local ok, c = pcall(function()
                        return child.Changed:Connect(function()
                            dirty = true
                        end)
                    end)
                    if ok and c then
                        table.insert(statConns, c)
                    end
                end
                local ok1, c1 = pcall(function()
                    return folder.ChildAdded:Connect(function(c)
                        local okc, cc = pcall(function()
                            return c.Changed:Connect(function()
                                dirty = true
                            end)
                        end)
                        if okc and cc then
                            table.insert(statConns, cc)
                        end
                        dirty = true
                    end)
                end)
                if ok1 and c1 then
                    table.insert(statConns, c1)
                end
                local ok2, c2 = pcall(function()
                    return folder.ChildRemoved:Connect(function()
                        dirty = true
                    end)
                end)
                if ok2 and c2 then
                    table.insert(statConns, c2)
                end
            end
            onCleanup(detachStats)
            pcall(function()
                track(LP.ChildAdded:Connect(function(c)
                    if c.Name == "leaderstats" then
                        dirty = true
                    end
                end))
            end)
            pcall(function()
                track(LP.AttributeChanged:Connect(function()
                    dirty = true
                end))
            end)
            task.spawn(function()
                local ls = LP:FindFirstChild("leaderstats")
                if not ls then
                    local ok, got = pcall(function()
                        return LP:WaitForChild("leaderstats", 15)
                    end)
                    if ok then ls = got end
                end
                if unloaded then return end
                if ls then
                    attachStats(ls)
                    dirty = true
                end
            end)
            setLoop("StatisticsRefresh", true, function()
                return 0.75
            end, function()
                if not dirty then return end
                dirty = false
                local ls = LP:FindFirstChild("leaderstats")
                if ls ~= statsFolderRef then
                    attachStats(ls)
                end
                local lines = {}
                if ls then
                    for _, child in ipairs(ls:GetChildren()) do
                        local okv, val = pcall(function()
                            return child.Value
                        end)
                        if okv then
                            table.insert(lines, tostring(child.Name) .. ": " .. clipText(val))
                        end
                    end
                    table.sort(lines)
                end
                if lsCtrl then
                    pcall(function()
                        lsCtrl:SetContent(joinLines(lines, "No data"))
                    end)
                end
                local attrs = {}
                pcall(function()
                    local dict = LP:GetAttributes()
                    for k, v in pairs(dict) do
                        table.insert(attrs, tostring(k) .. ": " .. clipText(v))
                    end
                    table.sort(attrs)
                end)
                if atCtrl then
                    pcall(function()
                        atCtrl:SetContent(joinLines(attrs, "No data"))
                    end)
                end
            end)
        end

        local throwTab = newTab("Auto Throw")
        if throwTab then
            makeSection(throwTab, "Throw", "Fires ReplicatedStorage._Net.Throw with observed pattern")
            Named.AutoThrow = makeToggle(throwTab, {
                Name = "Auto Throw",
                Description = "Fires Throw(0.95, -1, false) at the configured delay",
                Flag = "CatchAutoThrow",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoThrow = state and true or false
                    setLoop("AutoThrow", state, function()
                        return FarmState.numbers.ThrowDelay or 1
                    end, function()
                        if not FarmState.flags.AutoThrow or unloaded then return end
                        fireRemote("Throw", 0.95, -1, false)
                    end)
                end,
            })
            makeSlider(throwTab, {
                Name = "Throw Delay",
                Description = "Seconds between Throw calls",
                Range = { 0.5, 5 },
                Increment = 0.1,
                CurrentValue = 1,
                Suffix = "s",
                Flag = "CatchThrowDelay",
                Callback = function(v)
                    setNumber("ThrowDelay", v)
                end,
            })
            Named.AutoReveal = makeToggle(throwTab, {
                Name = "Auto Reveal",
                Description = "Fires ReplicatedStorage._Net.Revealed with no arguments",
                Flag = "CatchAutoReveal",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoReveal = state and true or false
                    setLoop("AutoReveal", state, function()
                        return FarmState.numbers.RevealDelay or 1
                    end, function()
                        if not FarmState.flags.AutoReveal or unloaded then return end
                        fireRemote("Revealed")
                    end)
                end,
            })
            makeSlider(throwTab, {
                Name = "Reveal Delay",
                Description = "Seconds between Revealed calls",
                Range = { 0.5, 10 },
                Increment = 0.1,
                CurrentValue = 1,
                Suffix = "s",
                Flag = "CatchRevealDelay",
                Callback = function(v)
                    setNumber("RevealDelay", v)
                end,
            })
            makeToggle(throwTab, {
                Name = "Auto Focus",
                Description = "Notify only: ThrowFocus parameter semantics are not verified from game files",
                Flag = "CatchAutoFocus",
                CurrentValue = false,
                Callback = function(state)
                    if state then
                        notify("Unverified", "Unverified: needs more data")
                    end
                end,
            })
        end

        local trainTab = newTab("Auto Train")
        if trainTab then
            makeSection(trainTab, "Training", "TrainStart, Rep, TrainStop sequence")
            Named.AutoTrain = makeToggle(trainTab, {
                Name = "Auto Train",
                Description = "Fires TrainStart, Rep(true), Rep(false), TrainStop in a loop",
                Flag = "CatchAutoTrain",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoTrain = state and true or false
                    setLoop("AutoTrain", state, function()
                        return FarmState.numbers.TrainDelay or 8
                    end, function()
                        if not FarmState.flags.AutoTrain or unloaded then return end
                        fireRemote("TrainStart")
                        task.wait(1)
                        if not FarmState.flags.AutoTrain or unloaded then return end
                        fireRemote("Rep", true)
                        task.wait(1)
                        if not FarmState.flags.AutoTrain or unloaded then return end
                        fireRemote("Rep", false)
                        task.wait(1)
                        if not FarmState.flags.AutoTrain or unloaded then return end
                        fireRemote("TrainStop")
                    end)
                end,
            })
            makeSlider(trainTab, {
                Name = "Train Delay",
                Description = "Seconds between training cycles",
                Range = { 3, 30 },
                Increment = 1,
                CurrentValue = 8,
                Suffix = "s",
                Flag = "CatchTrainDelay",
                Callback = function(v)
                    setNumber("TrainDelay", v)
                end,
            })
            Named.AutoRep = makeToggle(trainTab, {
                Name = "Auto Rep",
                Description = "Fires Rep(true) then Rep(false) on a delay",
                Flag = "CatchAutoRep",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoRep = state and true or false
                    setLoop("AutoRep", state, function()
                        return FarmState.numbers.RepDelay or 5
                    end, function()
                        if not FarmState.flags.AutoRep or unloaded then return end
                        fireRemote("Rep", true)
                        task.wait(0.5)
                        if not FarmState.flags.AutoRep or unloaded then return end
                        fireRemote("Rep", false)
                    end)
                end,
            })
            makeSlider(trainTab, {
                Name = "Rep Delay",
                Description = "Seconds between Rep toggles",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 5,
                Suffix = "s",
                Flag = "CatchRepDelay",
                Callback = function(v)
                    setNumber("RepDelay", v)
                end,
            })
        end

        local sellTab = newTab("Auto Sell and Claim")
        if sellTab then
            makeSection(sellTab, "Sell and Claim", "SellAll, ClaimDaily, ClaimIndexAll, ClaimQuest, UpdatesSeen")
            Named.AutoSell = makeToggle(sellTab, {
                Name = "Auto Sell All",
                Description = "Fires ReplicatedStorage._Net.SellAll",
                Flag = "CatchAutoSell",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoSell = state and true or false
                    setLoop("AutoSell", state, function()
                        return FarmState.numbers.SellDelay or 3
                    end, function()
                        if not FarmState.flags.AutoSell or unloaded then return end
                        fireRemote("SellAll")
                    end)
                end,
            })
            makeSlider(sellTab, {
                Name = "Sell Delay",
                Description = "Seconds between SellAll calls",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 3,
                Suffix = "s",
                Flag = "CatchSellDelay",
                Callback = function(v)
                    setNumber("SellDelay", v)
                end,
            })
            Named.AutoDaily = makeToggle(sellTab, {
                Name = "Auto Claim Daily",
                Description = "Fires ClaimDaily when the daily timer has elapsed",
                Flag = "CatchAutoDaily",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoDaily = state and true or false
                    setLoop("AutoDaily", state, function()
                        return FarmState.numbers.ClaimDelay or 5
                    end, function()
                        if not FarmState.flags.AutoDaily or unloaded then return end
                        if readAttr("DataLoaded", true) == false then return end
                        local nextT = tonumber(readAttr("DailyNext", 0)) or 0
                        if nextT == 0 or nowUnix() >= nextT then
                            fireRemote("ClaimDaily")
                        end
                    end)
                end,
            })
            Named.AutoIndex = makeToggle(sellTab, {
                Name = "Auto Claim Index",
                Description = "Fires ClaimIndexAll when unclaimed index entries exist",
                Flag = "CatchAutoIndex",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoIndex = state and true or false
                    setLoop("AutoIndex", state, function()
                        return FarmState.numbers.ClaimDelay or 5
                    end, function()
                        if not FarmState.flags.AutoIndex or unloaded then return end
                        local idx = getStateField("Index", {})
                        local cards = getStateField("IndexCards", {})
                        local hasUnclaimed = false
                        if type(idx) == "table" then
                            for k in pairs(idx) do
                                if not keyClaimed(cards, k) then
                                    hasUnclaimed = true
                                    break
                                end
                            end
                        end
                        if hasUnclaimed then
                            fireRemote("ClaimIndexAll")
                        end
                    end)
                end,
            })
            Named.AutoQuest = makeToggle(sellTab, {
                Name = "Auto Claim Quest",
                Description = "Fires ClaimQuest(id) for completed quests found in the Quests attribute",
                Flag = "CatchAutoQuest",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoQuest = state and true or false
                    setLoop("AutoQuest", state, function()
                        return FarmState.numbers.ClaimDelay or 5
                    end, function()
                        if not FarmState.flags.AutoQuest or unloaded then return end
                        local qs = readAttr("Quests", nil)
                        local decoded = nil
                        if type(qs) == "table" then
                            decoded = qs
                        elseif type(qs) == "string" and qs ~= "" then
                            pcall(function()
                                decoded = HttpService:JSONDecode(qs)
                            end)
                        end
                        if type(decoded) ~= "table" then return end
                        for i, q in ipairs(decoded) do
                            if type(q) == "table" and q.c == true then
                                local id = tonumber(q.id or q.Id or q.questId) or i
                                fireRemote("ClaimQuest", id)
                                break
                            end
                        end
                    end)
                end,
            })
            makeToggle(sellTab, {
                Name = "Auto UpdatesSeen",
                Description = "Fires UpdatesSeen once when enabled",
                Flag = "CatchAutoUpdates",
                CurrentValue = false,
                Callback = function(state)
                    if state then
                        fireRemote("UpdatesSeen")
                    end
                end,
            })
            makeSlider(sellTab, {
                Name = "Claim Delay",
                Description = "Seconds between claim checks",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 5,
                Suffix = "s",
                Flag = "CatchClaimDelay",
                Callback = function(v)
                    setNumber("ClaimDelay", v)
                end,
            })
        end

        local shopTab = newTab("Auto Shop")
        if shopTab then
            makeSection(shopTab, "Crate Purchase", "BuyCrate(crateId) with the selected id")
            local crateOptions = {}
            for i = 1, 5 do
                table.insert(crateOptions, tostring(i) .. " - " .. (GameData.State.CrateNames[i] or "Case"))
            end
            makeDropdown(shopTab, {
                Name = "Crate",
                Description = "Which crate id to buy (verified ids 1-5)",
                Options = crateOptions,
                CurrentOption = crateOptions[1],
                MultipleOptions = false,
                Flag = "CatchCrateSelect",
                Callback = function(opt)
                    local text = optionText(opt)
                    if not text then return end
                    local id = tonumber(tostring(text):match("^(%d+)"))
                    if id then
                        FarmState.selections.CrateId = id
                    end
                end,
            })
            Named.AutoBuy = makeToggle(shopTab, {
                Name = "Auto Buy Crate",
                Description = "Fires BuyCrate(selectedId) at the shop delay",
                Flag = "CatchAutoBuy",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoBuy = state and true or false
                    setLoop("AutoBuy", state, function()
                        return FarmState.numbers.ShopDelay or 2
                    end, function()
                        if not FarmState.flags.AutoBuy or unloaded then return end
                        local id = tonumber(FarmState.selections.CrateId) or 1
                        fireRemote("BuyCrate", id)
                    end)
                end,
            })
            Named.AutoBar = makeToggle(shopTab, {
                Name = "Auto Buy Bar",
                Description = "Fires BuyBar when the Bar state is below 3 (Golden)",
                Flag = "CatchAutoBar",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoBar = state and true or false
                    setLoop("AutoBar", state, function()
                        return FarmState.numbers.ShopDelay or 2
                    end, function()
                        if not FarmState.flags.AutoBar or unloaded then return end
                        local bar = getStateField("Bar", nil)
                        if type(bar) ~= "number" then
                            bar = tonumber(bar)
                        end
                        if type(bar) ~= "number" then
                            bar = tonumber(readAttr("Bar", nil))
                        end
                        if type(bar) == "number" and bar < 3 then
                            fireRemote("BuyBar")
                        end
                    end)
                end,
            })
            makeSlider(shopTab, {
                Name = "Shop Delay",
                Description = "Seconds between shop purchases",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 2,
                Suffix = "s",
                Flag = "CatchShopDelay",
                Callback = function(v)
                    setNumber("ShopDelay", v)
                end,
            })
        end

        local placeTab = newTab("Auto Place")
        if placeTab then
            makeSection(placeTab, "Placement", "Hold, Place, PlaceBest, PickUp using state driven item ids")
            Named.AutoPlaceBest = makeToggle(placeTab, {
                Name = "Auto Place Best",
                Description = "Holds the best item from State.Inv then fires PlaceBest",
                Flag = "CatchAutoPlaceBest",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoPlaceBest = state and true or false
                    setLoop("AutoPlaceBest", state, function()
                        return FarmState.numbers.PlaceDelay or 3
                    end, function()
                        if not FarmState.flags.AutoPlaceBest or unloaded then return end
                        local best = bestItemInInv()
                        if best == nil then return end
                        ActionSequencer.submit("PlaceBest", 50, function()
                            if not FarmState.flags.AutoPlaceBest or unloaded then return end
                            local current = bestItemInInv() or best
                            fireRemote("Hold", current)
                            task.wait(0.35)
                            if not FarmState.flags.AutoPlaceBest or unloaded then return end
                            fireRemote("PlaceBest")
                        end, 12, false)
                    end)
                end,
            })
            Named.AutoPickUp = makeToggle(placeTab, {
                Name = "Auto PickUp",
                Description = "Picks up the first placed item from State.Placed",
                Flag = "CatchAutoPickUp",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoPickUp = state and true or false
                    setLoop("AutoPickUp", state, function()
                        return FarmState.numbers.PlaceDelay or 3
                    end, function()
                        if not FarmState.flags.AutoPickUp or unloaded then return end
                        local placed = firstPlacedItem()
                        if placed == nil then return end
                        ActionSequencer.submit("PickUp", 50, function()
                            if not FarmState.flags.AutoPickUp or unloaded then return end
                            local current = firstPlacedItem() or placed
                            fireRemote("PickUp", current)
                        end, 12, false)
                    end)
                end,
            })
            makeSlider(placeTab, {
                Name = "Place Delay",
                Description = "Seconds between placement actions",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 3,
                Suffix = "s",
                Flag = "CatchPlaceDelay",
                Callback = function(v)
                    setNumber("PlaceDelay", v)
                end,
            })
            local invCtrl = makeParagraph(placeTab, "Inventory", "No data")
            setLoop("InvDisplay", true, function()
                return 1
            end, function()
                local inv = getStateField("Inv", {})
                local lines = {}
                if type(inv) == "table" then
                    for k, v in pairs(inv) do
                        if type(v) == "table" then
                            table.insert(lines, tostring(k) .. " k=" .. tostring(v.k) .. " m=" .. tostring(v.m) .. " c=" .. tostring(v.c))
                        end
                    end
                    table.sort(lines)
                end
                if invCtrl then
                    pcall(function()
                        invCtrl:SetContent(joinLines(lines, "No data"))
                    end)
                end
            end)
        end

        local interactTab = newTab("Auto Interact")
        if interactTab then
            makeSection(interactTab, "Auto Interact", "Scans own base or Workspace for ProximityPrompt and TouchTransmitter parts")
            local scopeCtrl = makeParagraph(interactTab, "Auto Scope", "Idle")
            local scopeState = { root = nil, type = "Idle", proxCount = 0, touchCount = 0 }
            local function updateScopeText()
                if not scopeCtrl then return end
                pcall(function()
                    scopeCtrl:SetContent(
                        "Scope: " .. tostring(scopeState.type) ..
                        "\nRoot: " .. fullNameOf(scopeState.root) ..
                        "\nPrompts: " .. tostring(scopeState.proxCount) ..
                        "\nTouches: " .. tostring(scopeState.touchCount)
                    )
                end)
            end
            local function findOwnBase()
                local plot = tonumber(readAttr("Plot", 0)) or 0
                if plot == 0 then return nil end
                for _, containerName in ipairs({ "Plots", "Bases", "Plot", "Tycoons" }) do
                    local container = Workspace:FindFirstChild(containerName)
                    if container then
                        local byName = container:FindFirstChild(LP.Name)
                        if byName then return byName, "Own Base" end
                        local byPlot = container:FindFirstChild("Plot" .. tostring(plot))
                        if byPlot then return byPlot, "Own Base" end
                        local byPlot2 = container:FindFirstChild(tostring(plot))
                        if byPlot2 then return byPlot2, "Own Base" end
                    end
                end
                return nil
            end
            local function resolveScope()
                local base, baseType = findOwnBase()
                if base then
                    scopeState.root = base
                    scopeState.type = baseType
                    return base, baseType
                end
                local plot = tonumber(readAttr("Plot", 0)) or 0
                if plot > 0 then
                    scopeState.root = nil
                    scopeState.type = "Waiting for own base"
                    return nil, "Waiting for own base"
                end
                scopeState.root = Workspace
                scopeState.type = "Workspace"
                return Workspace, "Workspace"
            end
            local proxToggles = {}
            local touchToggles = {}
            local createdSections = {}
            local capWarned = { Prox = false, Touch = false }
            local flagSerial = 0
            local function makeFlag(kind, fullPath)
                flagSerial = flagSerial + 1
                local safe = tostring(fullPath):gsub("[^%w_]", "_")
                if #safe > 48 then
                    safe = safe:sub(#safe - 47)
                end
                return "Catch" .. kind .. "_" .. tostring(flagSerial) .. "_" .. safe
            end
            local function uniqueName(base, grand, counts)
                if not counts[base] then
                    counts[base] = 1
                    return base
                end
                local withGrand = base .. " (" .. (grand or "?") .. ")"
                if not counts[withGrand] then
                    counts[withGrand] = 1
                    return withGrand
                end
                local i = 2
                while counts[withGrand .. " #" .. i] do
                    i = i + 1
                end
                local final = withGrand .. " #" .. i
                counts[final] = 1
                return final
            end
            local scanBusy = false
            local function scanTargets()
                if scanBusy or unloaded then return end
                scanBusy = true
                local okScan, errScan = pcall(function()
                    local root = resolveScope()
                    updateScopeText()
                    if not root then
                        return
                    end
                    local proxList, touchList = {}, {}
                    local ok2, all = pcall(function()
                        return root:GetDescendants()
                    end)
                    if not ok2 or type(all) ~= "table" then
                        return
                    end
                    for i, d in ipairs(all) do
                        if i % 250 == 0 then
                            task.wait()
                            if unloaded then return end
                        end
                        if d and d.Parent and not inPlayerCharacter(d) then
                            if d:IsA("ProximityPrompt") then
                                table.insert(proxList, d)
                            elseif d:IsA("BasePart") and d.Name ~= "CatchDestinationMarker" then
                                local hasTouch = false
                                for _, c in ipairs(d:GetChildren()) do
                                    if c:IsA("TouchTransmitter") or c.Name == "TouchInterest" then
                                        hasTouch = true
                                        break
                                    end
                                end
                                if hasTouch then
                                    table.insert(touchList, d)
                                end
                            end
                        end
                    end
                    scopeState.proxCount = #proxList
                    scopeState.touchCount = #touchList
                    updateScopeText()
                    table.sort(proxList, function(a, b)
                        return fullNameOf(a) < fullNameOf(b)
                    end)
                    table.sort(touchList, function(a, b)
                        return fullNameOf(a) < fullNameOf(b)
                    end)
                    local proxNames, touchNames = {}, {}
                    if #proxList > 0 and not createdSections.Prox then
                        makeSection(interactTab, "Auto Proximity", "Auto targets of this kind")
                        createdSections.Prox = true
                    end
                    for i, prompt in ipairs(proxList) do
                        if i > MaxAutoElements then
                            if not capWarned.Prox then
                                capWarned.Prox = true
                                notify("Auto", "Proximity cap reached, " .. tostring(#proxList - MaxAutoElements) .. " left out")
                            end
                            break
                        end
                        local path = fullNameOf(prompt)
                        local existing = FarmState.AutoTargets[path]
                        if existing == nil then
                            local pname = prompt.Parent and prompt.Parent.Name or "Unknown"
                            local grand = prompt.Parent and prompt.Parent.Parent and prompt.Parent.Parent.Name or nil
                            local displayName = uniqueName("Proximity: " .. pname, grand, proxNames)
                            FarmState.AutoTargets[path] = {
                                enabled = false,
                                kind = "Proximity",
                                instance = prompt,
                                path = path,
                                lastAttempt = 0,
                                failCount = 0,
                            }
                            local toggle = makeToggle(interactTab, {
                                Name = displayName,
                                Description = path,
                                Flag = makeFlag("Prox", path),
                                CurrentValue = false,
                                Callback = function(state)
                                    local cur = FarmState.AutoTargets[path]
                                    if not cur then
                                        cur = {
                                            enabled = false,
                                            kind = "Proximity",
                                            instance = prompt,
                                            path = path,
                                            lastAttempt = 0,
                                            failCount = 0,
                                        }
                                        FarmState.AutoTargets[path] = cur
                                    end
                                    cur.enabled = state and true or false
                                    if not cur.instance or not cur.instance.Parent then
                                        cur.instance = prompt
                                    end
                                end,
                            })
                            if toggle then
                                proxToggles[path] = toggle
                            end
                        else
                            existing.instance = prompt
                            existing.kind = "Proximity"
                        end
                    end
                    if #touchList > 0 and not createdSections.Touch then
                        makeSection(interactTab, "Auto Touch", "Auto targets of this kind")
                        createdSections.Touch = true
                    end
                    for i, part in ipairs(touchList) do
                        if i > MaxAutoElements then
                            if not capWarned.Touch then
                                capWarned.Touch = true
                                notify("Auto", "Touch cap reached, " .. tostring(#touchList - MaxAutoElements) .. " left out")
                            end
                            break
                        end
                        local path = fullNameOf(part)
                        local existing = FarmState.AutoTargets[path]
                        if existing == nil then
                            local pname = part.Name or "Unknown"
                            local grand = part.Parent and part.Parent.Name or nil
                            local displayName = uniqueName("Touch: " .. pname, grand, touchNames)
                            FarmState.AutoTargets[path] = {
                                enabled = false,
                                kind = "Touch",
                                instance = part,
                                path = path,
                                lastAttempt = 0,
                                failCount = 0,
                            }
                            local toggle = makeToggle(interactTab, {
                                Name = displayName,
                                Description = path,
                                Flag = makeFlag("Touch", path),
                                CurrentValue = false,
                                Callback = function(state)
                                    local cur = FarmState.AutoTargets[path]
                                    if not cur then
                                        cur = {
                                            enabled = false,
                                            kind = "Touch",
                                            instance = part,
                                            path = path,
                                            lastAttempt = 0,
                                            failCount = 0,
                                        }
                                        FarmState.AutoTargets[path] = cur
                                    end
                                    cur.enabled = state and true or false
                                    if not cur.instance or not cur.instance.Parent then
                                        cur.instance = part
                                    end
                                end,
                            })
                            if toggle then
                                touchToggles[path] = toggle
                            end
                        else
                            existing.instance = part
                            existing.kind = "Touch"
                        end
                    end
                end)
                scanBusy = false
                if not okScan and errScan then
                    notify("Scan", tostring(errScan))
                end
            end
            makeButton(interactTab, {
                Name = "Rescan Auto Targets",
                Description = "Adds new targets from the current scope",
                Interact = "Rescan",
                Callback = function()
                    task.spawn(function()
                        pcall(scanTargets)
                    end)
                end,
            })
            makeSlider(interactTab, {
                Name = "Per-Target Cooldown",
                Description = "Seconds before retriggering the same target",
                Range = { 1, 60 },
                Increment = 1,
                CurrentValue = 3,
                Suffix = "s",
                Flag = "CatchPerTargetCooldown",
                Callback = function(v)
                    setNumber("PerTargetCooldown", v)
                end,
            })
            makeToggle(interactTab, {
                Name = "Enable All Proximity",
                Description = "Sets every proximity target toggle to the new state",
                Flag = "CatchEnableAllProx",
                CurrentValue = false,
                Callback = function(state)
                    for _, t in pairs(proxToggles) do
                        setToggle(t, state)
                    end
                end,
            })
            makeToggle(interactTab, {
                Name = "Enable All Touch",
                Description = "Sets every touch target toggle to the new state",
                Flag = "CatchEnableAllTouch",
                CurrentValue = false,
                Callback = function(state)
                    for _, t in pairs(touchToggles) do
                        setToggle(t, state)
                    end
                end,
            })
            task.defer(function()
                pcall(scanTargets)
            end)
            setLoop("AutoInteract", true, function()
                return 0.5
            end, function()
                local _, _, root = getCharacter()
                local now = os.clock()
                local ready = {}
                for key, tgt in pairs(FarmState.AutoTargets) do
                    if tgt.enabled and tgt.instance and tgt.instance.Parent then
                        local cooldown = tonumber(FarmState.numbers.PerTargetCooldown) or 3
                        if (tgt.failCount or 0) >= 3 then
                            cooldown = cooldown * 3
                        end
                        if now - (tgt.lastAttempt or 0) >= cooldown and not State.Running["AutoInteract_" .. key] then
                            local pos = nil
                            if tgt.kind == "Proximity" then
                                pos = promptPoint(tgt.instance)
                            elseif tgt.instance:IsA("BasePart") then
                                pos = tgt.instance.Position
                            end
                            local dist = 1e9
                            if root and pos then
                                dist = (root.Position - pos).Magnitude
                            end
                            table.insert(ready, { key = key, tgt = tgt, dist = dist })
                        end
                    end
                end
                table.sort(ready, function(a, b)
                    return a.dist < b.dist
                end)
                local limit = math.min(#ready, 3)
                for i = 1, limit do
                    if #ActionSequencer.queue >= 6 then break end
                    local item = ready[i]
                    local key = item.key
                    local tgt = item.tgt
                    ActionSequencer.submit("AutoInteract_" .. key, 70, function()
                        if unloaded or not tgt.enabled then return end
                        tgt.lastAttempt = os.clock()
                        if tgt.kind == "Proximity" then
                            local prompt = tgt.instance
                            if not prompt or not prompt.Parent or not prompt:IsA("ProximityPrompt") then
                                tgt.failCount = (tgt.failCount or 0) + 1
                                return
                            end
                            if prompt.Enabled == false then return end
                            local point = promptPoint(prompt)
                            local _, _, r = getCharacter()
                            local need = math.max((tonumber(prompt.MaxActivationDistance) or 10) - 2, 2)
                            if r and point and (r.Position - point).Magnitude > need then
                                local okMove = MovementEngine.moveTo(standPoint(point, r))
                                if not okMove then
                                    tgt.failCount = (tgt.failCount or 0) + 1
                                    return
                                end
                            end
                            if unloaded or not prompt.Parent then return end
                            local fired = false
                            if typeof(fireproximityprompt) == "function" then
                                local okFire = pcall(function()
                                    fireproximityprompt(prompt, prompt.HoldDuration or 0)
                                end)
                                if not okFire then
                                    okFire = pcall(function()
                                        fireproximityprompt(prompt)
                                    end)
                                end
                                fired = okFire
                            end
                            if not fired then
                                pcall(function()
                                    prompt:InputHoldBegin()
                                end)
                                task.wait((prompt.HoldDuration or 0) + 0.15)
                                pcall(function()
                                    prompt:InputHoldEnd()
                                end)
                            end
                            tgt.failCount = 0
                        elseif tgt.kind == "Touch" then
                            local part = tgt.instance
                            if not part or not part.Parent or not part:IsA("BasePart") then
                                tgt.failCount = (tgt.failCount or 0) + 1
                                return
                            end
                            local _, _, r = getCharacter()
                            if r and (r.Position - part.Position).Magnitude > 6 then
                                local top = part.Position + Vector3.new(0, part.Size.Y * 0.5, 0)
                                local okMove = MovementEngine.moveTo(standPoint(top, r))
                                if not okMove then
                                    tgt.failCount = (tgt.failCount or 0) + 1
                                    return
                                end
                            end
                            local _, _, newRoot = getCharacter()
                            if not newRoot then
                                tgt.failCount = (tgt.failCount or 0) + 1
                                return
                            end
                            if typeof(firetouchinterest) == "function" then
                                pcall(function()
                                    firetouchinterest(newRoot, part, 0)
                                end)
                                task.wait(0.15)
                                local _, _, touchRoot = getCharacter()
                                pcall(function()
                                    firetouchinterest(touchRoot or newRoot, part, 1)
                                end)
                            end
                            tgt.failCount = 0
                        end
                    end, jobMoveTimeout(), false)
                end
            end)
        end

        local moveTab = newTab("Movement")
        if moveTab then
            makeSection(moveTab, "Movement Method", "Controls how movement jobs move the character")
            local methodOptions = { "Click To Move", "Teleport", "Tween" }
            makeDropdown(moveTab, {
                Name = "Movement Method",
                Description = "How MovementEngine moves the character",
                Options = methodOptions,
                CurrentOption = "Click To Move",
                MultipleOptions = false,
                Flag = "CatchMoveMethod",
                Callback = function(opt)
                    local text = trim(optionText(opt) or "")
                    if text == "Click To Move" or text == "Teleport" or text == "Tween" then
                        FarmState.selections.MovementMethod = text
                    end
                end,
            })
            Named.ClickDestination = makeToggle(moveTab, {
                Name = "Click Destination",
                Description = "Next screen click sets a movement destination",
                Flag = "CatchClickDest",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.ClickDestination = state and true or false
                    if not state then
                        if State.ClickConn then
                            pcall(function()
                                State.ClickConn:Disconnect()
                            end)
                            State.ClickConn = nil
                        end
                        return
                    end
                    if State.ClickConn then return end
                    State.ClickConn = track(UIS.InputBegan:Connect(function(input, processed)
                        if processed then return end
                        if unloaded or not FarmState.flags.ClickDestination then return end
                        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        local cam = Workspace.CurrentCamera
                        if not cam then return end
                        local ray
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then
                            local pos = UIS:GetMouseLocation()
                            ray = cam:ViewportPointToRay(pos.X, pos.Y)
                        else
                            ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
                        end
                        local rp = RaycastParams.new()
                        rp.FilterType = Enum.RaycastFilterType.Exclude
                        local filterList = {}
                        if LP.Character then
                            table.insert(filterList, LP.Character)
                        end
                        if State.Marker then
                            table.insert(filterList, State.Marker)
                        end
                        rp.FilterDescendantsInstances = filterList
                        local result = Workspace:Raycast(ray.Origin, ray.Direction * 10000, rp)
                        if not result then return end
                        local _, hum, root = getCharacter()
                        if not hum or not root then return end
                        local hipHeight = hum.HipHeight or 2
                        local rootHalf = root.Size.Y / 2
                        local dest = result.Position + Vector3.new(0, hipHeight + rootHalf, 0)
                        showMarker(dest)
                        ActionSequencer.submit("ManualClick", 10, function()
                            if unloaded or not FarmState.flags.ClickDestination then
                                hideMarker()
                                return
                            end
                            MovementEngine.moveTo(dest)
                        end, jobMoveTimeout(), true)
                    end))
                end,
            })
            makeToggle(moveTab, {
                Name = "Show Destination Marker",
                Description = "Shows a neon marker at the click destination",
                Flag = "CatchShowMarker",
                CurrentValue = true,
                Callback = function(state)
                    FarmState.flags.ShowMarker = state and true or false
                    if not state then
                        hideMarker()
                    end
                end,
            })
            makeToggle(moveTab, {
                Name = "Use Pathfinding",
                Description = "Affects Click To Move only",
                Flag = "CatchPathfind",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.UsePathfinding = state and true or false
                end,
            })
            makeSlider(moveTab, {
                Name = "Tween Speed Multiplier",
                Description = "Multiplies current WalkSpeed for tween duration",
                Range = { 0.25, 4 },
                Increment = 0.05,
                CurrentValue = 1,
                Suffix = "x",
                Flag = "CatchTweenMult",
                Callback = function(v)
                    setNumber("TweenSpeedMultiplier", v)
                end,
            })
            makeSlider(moveTab, {
                Name = "Arrival Distance",
                Description = "Stop when within this many studs of the destination",
                Range = { 1, 20 },
                Increment = 0.5,
                CurrentValue = 3,
                Suffix = "studs",
                Flag = "CatchArrival",
                Callback = function(v)
                    setNumber("ArrivalDistance", v)
                end,
            })
            makeSlider(moveTab, {
                Name = "Move Timeout",
                Description = "Seconds before a MoveTo move is abandoned",
                Range = { 5, 60 },
                Increment = 1,
                CurrentValue = 15,
                Suffix = "s",
                Flag = "CatchMoveTimeout",
                Callback = function(v)
                    setNumber("MoveTimeout", v)
                end,
            })
            makeButton(moveTab, {
                Name = "Move To Selected",
                Description = "Notify only: no verified target list is available",
                Interact = "Move",
                Callback = function()
                    notify("Unverified", "Unverified: needs more data")
                end,
            })
            makeButton(moveTab, {
                Name = "Cancel Movement",
                Description = "Stops the current move and clears a pending click job",
                Interact = "Cancel",
                Callback = function()
                    State.MoveGen = (State.MoveGen or 0) + 1
                    for i = #ActionSequencer.queue, 1, -1 do
                        if ActionSequencer.queue[i].owner == "ManualClick" then
                            table.remove(ActionSequencer.queue, i)
                        end
                    end
                    if State.Tween then
                        pcall(function()
                            State.Tween:Cancel()
                        end)
                    end
                    hideMarker()
                    stopHumanoid()
                end,
            })
        end

        local utilTab = newTab("Utils")
        if utilTab then
            makeSection(utilTab, "Control", "Stop or coordinate all automation")
            local stCtrl = makeParagraph(utilTab, "Status", "No data")
            setLoop("UtilStatus", true, function()
                return 1
            end, function()
                if not stCtrl then return end
                local active = {}
                for k, v in pairs(FarmState.flags) do
                    if v == true then
                        table.insert(active, k)
                    end
                end
                table.sort(active)
                pcall(function()
                    local text = "Running: " .. (#active > 0 and table.concat(active, ", ") or "none")
                    if State.CurrentJob then
                        text = text .. "\nJob: " .. tostring(State.CurrentJob)
                    end
                    stCtrl:SetContent(text)
                end)
            end)
            makeButton(utilTab, {
                Name = "Stop All Automation",
                Description = "Turns off every automation toggle without killing live readouts",
                Interact = "Stop All",
                Callback = function()
                    clearAllAutomation()
                end,
            })
            Named.AutoProgress = makeToggle(utilTab, {
                Name = "Auto Progress",
                Description = "Master toggle that enables the core chain of automations",
                Flag = "CatchAutoProgress",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoProgress = state and true or false
                    for _, key in ipairs({ "AutoThrow", "AutoSell", "AutoDaily", "AutoIndex" }) do
                        setToggle(Named[key], state)
                    end
                end,
            })
        end
    end

    if Window ~= nil and Gui ~= nil then
        local okBuild, errBuild = pcall(buildTabs)
        if not okBuild then
            notify("UI", tostring(errBuild))
        end
    end

    task.spawn(function()
        local announced = false
        for attempt = 1, 20 do
            if unloaded then return end
            local found, missing = resolveRemotes()
            if not announced and (found > 0 or attempt == 20) then
                announced = true
                local msg = tostring(found) .. " remotes found"
                if type(missing) == "table" and #missing > 0 then
                    msg = msg .. ", " .. tostring(#missing) .. " missing"
                    local sample = {}
                    for i = 1, math.min(3, #missing) do
                        table.insert(sample, missing[i])
                    end
                    msg = msg .. " (" .. table.concat(sample, ", ") .. ")"
                end
                notify("Remotes", msg)
            end
            if type(missing) == "table" and #missing == 0 and found > 0 then
                return
            end
            task.wait(1)
        end
    end)

    return Handle
end

return Framework

