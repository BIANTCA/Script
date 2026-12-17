local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local UIS = game:GetService("UserInputService")
    local TS = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")
    local PFS = game:GetService("PathfindingService")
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
    }
    local FarmState = {
        flags = {},
        selections = {},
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
    local PostMoveDelay = 1
    local MaxAutoElements = 100

    local function onCleanup(fn) table.insert(Cleanup, fn) end
    local function track(c) table.insert(Connections, c) return c end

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
    local ActionSequencer = { queue = {} }

    local function Unload()
        if unloaded then return end
        unloaded = true
        for k in pairs(Gen) do Gen[k] = (Gen[k] or 0) + 1 end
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
        if State.Tween then pcall(function() State.Tween:Cancel() end) end
        if State.Marker then pcall(function() State.Marker:Destroy() end) end
        if prevGenv then pcall(function() prevGenv.__CatchUnload = nil end) end
    end
    Handle.Unload = Unload
    if prevGenv then
        pcall(function() prevGenv.__CatchUnload = Unload end)
    end

    local function setLoop(name, active, intervalFn, fn)
        local cur = (Gen[name] or 0) + 1
        Gen[name] = cur
        if not active then return end
        task.spawn(function()
            while Gen[name] == cur and not unloaded do
                pcall(fn)
                local w = 1
                if type(intervalFn) == "function" then
                    local ok, r = pcall(intervalFn)
                    if ok and type(r) == "number" and r > 0 then w = r end
                end
                task.wait(w)
            end
        end)
    end

    local function getCharacter()
        local char = LP.Character
        if not char then return nil, nil, nil end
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
        track(LP.CharacterAdded:Connect(function()
            task.wait(0.5)
            refreshCharacter()
        end))
        track(LP.CharacterRemoving:Connect(function()
            State.Char, State.Hum, State.Root = nil, nil, nil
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
        local ok, v = pcall(function() return LP:GetAttribute(name) end)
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
            Gui:Notify({ Title = tostring(title), Content = tostring(content) })
        end)
    end

    local function fireRemote(name, ...)
        local schema = RemoteSchema[name]
        if not schema or not schema.instance then
            return false, "no_remote"
        end
        local now = os.clock()
        local last = State.LastFire[name] or 0
        if now - last < schema.minInterval then
            return false, "cooldown"
        end
        State.LastFire[name] = now
        local inst = schema.instance
        local ok, res
        if inst:IsA("RemoteFunction") then
            ok, res = pcall(function() return inst:InvokeServer(...) end)
        else
            ok, res = pcall(function() inst:FireServer(...) end)
        end
        return ok, res
    end

    function ActionSequencer.submit(owner, priority, runFn, timeout)
        for _, job in ipairs(ActionSequencer.queue) do
            if job.owner == owner then return false end
        end
        if State.Running[owner] then return false end
        table.insert(ActionSequencer.queue, {
            owner = owner,
            priority = priority or 100,
            run = runFn,
            timeout = timeout or 15,
        })
        return true
    end

    function ActionSequencer.clear()
        table.clear(ActionSequencer.queue)
    end

    setLoop("ActionSequencer", true, function() return 0.2 end, function()
        if State.CurrentJob or #ActionSequencer.queue == 0 then return end
        local bestIdx, bestPriority = 1, 999
        for i, job in ipairs(ActionSequencer.queue) do
            if job.priority < bestPriority then
                bestPriority = job.priority
                bestIdx = i
            end
        end
        local job = table.remove(ActionSequencer.queue, bestIdx)
        State.CurrentJob = job.owner
        State.Running[job.owner] = true
        task.spawn(function()
            pcall(job.run)
            State.CurrentJob = nil
            State.Running[job.owner] = nil
            task.wait(ActionDelay)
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
            p.Material = Enum.Material.Neon
            p.Color = Color3.fromRGB(0, 200, 255)
            p.Size = Vector3.new(2, 0.5, 2)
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
        local m = ensureMarker()
        if m then
            m.CFrame = CFrame.new(pos)
            m.Transparency = 0
        end
    end

    local function hideMarker()
        if State.Marker then
            pcall(function() State.Marker.Transparency = 1 end)
        end
    end

    -- Pathfinding: mengembalikan true/false jika path berhasil dihitung,
    -- atau nil jika path tidak tersedia (pemanggil memakai MoveTo biasa)
    local function followPath(hum, root, position, timeout)
        local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
        local okC = pcall(function() path:ComputeAsync(root.Position, position) end)
        if not okC or path.Status ~= Enum.PathStatus.Success then
            return nil
        end
        local deadline = os.clock() + timeout
        for _, wp in ipairs(path:GetWaypoints()) do
            if unloaded or hum.Health <= 0 then return false end
            if wp.Action == Enum.PathWaypointAction.Jump then
                hum.Jump = true
            end
            local done = false
            local conn = hum.MoveToFinished:Connect(function() done = true end)
            hum:MoveTo(wp.Position)
            while not done and os.clock() < deadline do
                if hum.Health <= 0 then break end
                task.wait(0.1)
            end
            conn:Disconnect()
            if os.clock() >= deadline then return false end
        end
        return (root.Position - position).Magnitude < (FarmState.numbers.ArrivalDistance + 2)
    end

    local MovementEngine = {}
    function MovementEngine.moveTo(position, opts)
        local char, hum, root = getCharacter()
        if not char or not hum or not root then return false end
        State.ActiveMovement = true
        local method = FarmState.selections.MovementMethod or "Click To Move"
        local result = false

        if method == "Teleport" then
            pcall(function() root.CFrame = CFrame.new(position) end)
            hideMarker()
            task.wait(PostMoveDelay)
            result = true

        elseif method == "Tween" then
            if State.Tween then
                pcall(function() State.Tween:Cancel() end)
            end
            local dist = (root.Position - position).Magnitude
            local speed = hum.WalkSpeed
            if speed <= 0 then speed = 1 end
            local mult = FarmState.numbers.TweenSpeedMultiplier or 1
            local dur = dist / (speed * mult)
            if dur < 0.1 then dur = 0.1 end
            local tween = TS:Create(
                root,
                TweenInfo.new(dur, Enum.EasingStyle.Linear),
                { CFrame = CFrame.new(position) }
            )
            State.Tween = tween
            tween:Play()
            tween.Completed:Wait()
            State.Tween = nil
            hideMarker()
            task.wait(PostMoveDelay)
            result = true

        else
            if FarmState.flags.UsePathfinding then
                local r = followPath(hum, root, position, FarmState.numbers.MoveTimeout or 15)
                if r ~= nil then
                    if r then hideMarker() end
                    State.ActiveMovement = false
                    return r
                end
            end

            local timeout = FarmState.numbers.MoveTimeout or 15
            local arrive = FarmState.numbers.ArrivalDistance or 3
            hum:MoveTo(position)
            local startTime = os.clock()
            local nextReissue = startTime + 1.5
            while os.clock() - startTime < timeout do
                if unloaded then
                    State.ActiveMovement = false
                    return false
                end
                local c, h, r = getCharacter()
                if not h then
                    State.ActiveMovement = false
                    return false
                end
                if (r.Position - position).Magnitude < arrive then
                    hideMarker()
                    State.ActiveMovement = false
                    return true
                end
                if os.clock() >= nextReissue then
                    h:MoveTo(position)
                    nextReissue = os.clock() + 1.5
                end
                task.wait(0.25)
            end
            result = false
        end

        State.ActiveMovement = false
        return result
    end

    local function bestItemInInv()
        local inv = getStateField("Inv", {})
        if type(inv) ~= "table" then return nil end
        local bestKey, bestVal = nil, -1
        for k, v in pairs(inv) do
            if type(v) == "table" then
                local m = tonumber(v.m) or 0
                if m > bestVal then
                    bestVal = m
                    bestKey = k
                end
            end
        end
        return bestKey
    end

    local function firstPlacedItem()
        local placed = getStateField("Placed", {})
        if type(placed) == "table" and #placed > 0 then
            return placed[1]
        end
        return nil
    end

    local function regToggle(t)
        if t then
            table.insert(AllToggles, t)
        end
        return t
    end

    local function clearAllAutomation()
        for _, t in ipairs(AllToggles) do
            pcall(function() t:Set(false) end)
        end
        ActionSequencer.clear()
        for k in pairs(Gen) do
            if k ~= "ActionSequencer" and k ~= "AutoScan" then
                Gen[k] = (Gen[k] or 0) + 1
            end
        end
        table.clear(State.Running)
    end

    local function resolveRemotes()
        local net = RS:FindFirstChild("_Net")
        if not net then
            local ok, got = pcall(function() return RS:WaitForChild("_Net", 5) end)
            if ok then net = got end
        end
        if not net then return 0, { "_Net" } end
        local found = 0
        local missing = {}
        for name, schema in pairs(RemoteSchema) do
            local inst = net:FindFirstChild(name)
            if inst and (inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent")) then
                schema.instance = inst
                found = found + 1
            else
                table.insert(missing, name)
            end
        end
        return found, missing
    end

    pcall(function()
        local found, missing = resolveRemotes()
        local msg = found .. " remotes found"
        if #missing > 0 then
            msg = msg .. ", " .. #missing .. " missing"
            local sample = {}
            for i = 1, math.min(3, #missing) do
                table.insert(sample, missing[i])
            end
            msg = msg .. " (" .. table.concat(sample, ", ") .. ")"
        end
        notify("Remotes", msg)
    end)

    pcall(function()
        local schema = RemoteSchema.State
        if schema and schema.instance then
            track(schema.instance.OnClientEvent:Connect(function(stateTable)
                if type(stateTable) == "table" then
                    GameState = stateTable
                end
            end))
        end
    end)

    pcall(function()
        local schema = RemoteSchema.Notify
        if schema and schema.instance then
            track(schema.instance.OnClientEvent:Connect(function(kind, msg)
                if kind == "err" then
                    notify("Server", msg)
                end
            end))
        end
    end)

    local function buildTabs()
        local Tabs = {}

        local function newTab(name)
            local ok, tab = pcall(function() return Window:CreateTab(name) end)
            if ok and tab then
                table.insert(Handle.Tabs, tab)
                if Handle.Tab == nil then Handle.Tab = tab end
                Tabs[name] = tab
                return tab
            end
            warn("[Framework] Gagal membuat tab '" .. tostring(name) .. "':", tab)
            return nil
        end

        -- ==================== Statistics ====================
        local statsTab = newTab("Statistics")
        if statsTab then
            statsTab:CreateSection({ Name = "Live Data", Description = "Reads LocalPlayer leaderstats and attributes" })
            local lsCtrl, atCtrl
            pcall(function()
                local _, _, _, c = statsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
                lsCtrl = c
            end)
            pcall(function()
                local _, _, _, c = statsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
                atCtrl = c
            end)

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
                    local ok, c = pcall(function() return child.Changed:Connect(function() dirty = true end) end)
                    if ok and c then table.insert(statConns, c) end
                end
                local ok1, c1 = pcall(function()
                    return folder.ChildAdded:Connect(function(c)
                        local ok, cc = pcall(function() return c.Changed:Connect(function() dirty = true end) end)
                        if ok and cc then table.insert(statConns, cc) end
                        dirty = true
                    end)
                end)
                if ok1 and c1 then table.insert(statConns, c1) end
                local ok2, c2 = pcall(function()
                    return folder.ChildRemoved:Connect(function() dirty = true end)
                end)
                if ok2 and c2 then table.insert(statConns, c2) end
            end

            onCleanup(detachStats)
            pcall(function()
                track(LP.ChildAdded:Connect(function(c)
                    if c.Name == "leaderstats" then dirty = true end
                end))
            end)
            pcall(function()
                track(LP.AttributeChanged:Connect(function() dirty = true end))
            end)
            pcall(function()
                local ls = LP:FindFirstChild("leaderstats")
                if not ls then
                    local ok, got = pcall(function() return LP:WaitForChild("leaderstats", 5) end)
                    if ok then ls = got end
                end
                if ls then attachStats(ls) end
            end)

            setLoop("StatisticsRefresh", true, function() return 0.75 end, function()
                if not dirty then return end
                dirty = false
                local ls = LP:FindFirstChild("leaderstats")
                if ls ~= statsFolderRef then attachStats(ls) end
                local lines = {}
                if ls then
                    for _, child in ipairs(ls:GetChildren()) do
                        table.insert(lines, tostring(child.Name) .. ": " .. tostring(child.Value))
                    end
                    table.sort(lines)
                end
                if lsCtrl then
                    pcall(function()
                        lsCtrl:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")
                    end)
                end
                local attrs = {}
                pcall(function()
                    local dict = LP:GetAttributes()
                    for k, v in pairs(dict) do
                        local t = typeof(v)
                        local s = (t == "table" or t == "Instance") and t or tostring(v)
                        table.insert(attrs, tostring(k) .. ": " .. s)
                    end
                    table.sort(attrs)
                end)
                if atCtrl then
                    pcall(function()
                        atCtrl:SetContent(#attrs > 0 and table.concat(attrs, "\n") or "No data")
                    end)
                end
            end)
        end

        -- ==================== Auto Throw ====================
        local throwTab = newTab("Auto Throw")
        if throwTab then
            throwTab:CreateSection({ Name = "Throw", Description = "Fires ReplicatedStorage._Net.Throw with observed pattern" })
            Named.AutoThrow = regToggle(throwTab:CreateToggle({
                Name = "Auto Throw",
                Description = "Fires Throw(0.95, -1, false) at the configured delay",
                Flag = "CatchAutoThrow",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoThrow = state
                    setLoop("AutoThrow", state, function()
                        return FarmState.numbers.ThrowDelay or 1
                    end, function()
                        if not FarmState.flags.AutoThrow then return end
                        fireRemote("Throw", 0.95, -1, false)
                    end)
                end,
            }))
            throwTab:CreateSlider({
                Name = "Throw Delay",
                Description = "Seconds between Throw calls",
                Range = { 0.5, 5 },
                Increment = 0.1,
                CurrentValue = 1,
                Suffix = "s",
                Flag = "CatchThrowDelay",
                Callback = function(v) FarmState.numbers.ThrowDelay = v end,
            })
            Named.AutoReveal = regToggle(throwTab:CreateToggle({
                Name = "Auto Reveal",
                Description = "Fires ReplicatedStorage._Net.Revealed with no arguments",
                Flag = "CatchAutoReveal",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoReveal = state
                    setLoop("AutoReveal", state, function()
                        return FarmState.numbers.RevealDelay or 1
                    end, function()
                        if not FarmState.flags.AutoReveal then return end
                        fireRemote("Revealed")
                    end)
                end,
            }))
            throwTab:CreateSlider({
                Name = "Reveal Delay",
                Description = "Seconds between Revealed calls",
                Range = { 0.5, 10 },
                Increment = 0.1,
                CurrentValue = 1,
                Suffix = "s",
                Flag = "CatchRevealDelay",
                Callback = function(v) FarmState.numbers.RevealDelay = v end,
            })
            regToggle(throwTab:CreateToggle({
                Name = "Auto Focus",
                Description = "Notify only: ThrowFocus parameter semantics are not verified from game files",
                Flag = "CatchAutoFocus",
                CurrentValue = false,
                Callback = function(state)
                    if state then
                        notify("Unverified", "Unverified: needs more data")
                    end
                end,
            }))
        end

        -- ==================== Auto Train ====================
        local trainTab = newTab("Auto Train")
        if trainTab then
            trainTab:CreateSection({ Name = "Training", Description = "TrainStart, Rep, TrainStop sequence" })
            Named.AutoTrain = regToggle(trainTab:CreateToggle({
                Name = "Auto Train",
                Description = "Fires TrainStart, Rep(true), Rep(false), TrainStop in a loop",
                Flag = "CatchAutoTrain",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoTrain = state
                    setLoop("AutoTrain", state, function()
                        return FarmState.numbers.TrainDelay or 8
                    end, function()
                        if not FarmState.flags.AutoTrain then return end
                        fireRemote("TrainStart")
                        task.wait(1)
                        fireRemote("Rep", true)
                        task.wait(1)
                        fireRemote("Rep", false)
                        task.wait(1)
                        fireRemote("TrainStop")
                    end)
                end,
            }))
            trainTab:CreateSlider({
                Name = "Train Delay",
                Description = "Seconds between training cycles",
                Range = { 3, 30 },
                Increment = 1,
                CurrentValue = 8,
                Suffix = "s",
                Flag = "CatchTrainDelay",
                Callback = function(v) FarmState.numbers.TrainDelay = v end,
            })
            Named.AutoRep = regToggle(trainTab:CreateToggle({
                Name = "Auto Rep",
                Description = "Fires Rep(true) then Rep(false) on a delay",
                Flag = "CatchAutoRep",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoRep = state
                    setLoop("AutoRep", state, function()
                        return FarmState.numbers.RepDelay or 5
                    end, function()
                        if not FarmState.flags.AutoRep then return end
                        fireRemote("Rep", true)
                        task.wait(0.6) -- lebih dari minInterval Rep (0.5s)
                        fireRemote("Rep", false)
                    end)
                end,
            }))
            trainTab:CreateSlider({
                Name = "Rep Delay",
                Description = "Seconds between Rep toggles",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 5,
                Suffix = "s",
                Flag = "CatchRepDelay",
                Callback = function(v) FarmState.numbers.RepDelay = v end,
            })
        end

        -- ==================== Auto Sell and Claim ====================
        local sellTab = newTab("Auto Sell and Claim")
        if sellTab then
            sellTab:CreateSection({ Name = "Sell and Claim", Description = "SellAll, ClaimDaily, ClaimIndexAll, ClaimQuest, UpdatesSeen" })
            Named.AutoSell = regToggle(sellTab:CreateToggle({
                Name = "Auto Sell All",
                Description = "Fires ReplicatedStorage._Net.SellAll",
                Flag = "CatchAutoSell",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoSell = state
                    setLoop("AutoSell", state, function()
                        return FarmState.numbers.SellDelay or 3
                    end, function()
                        if not FarmState.flags.AutoSell then return end
                        fireRemote("SellAll")
                    end)
                end,
            }))
            sellTab:CreateSlider({
                Name = "Sell Delay",
                Description = "Seconds between SellAll calls",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 3,
                Suffix = "s",
                Flag = "CatchSellDelay",
                Callback = function(v) FarmState.numbers.SellDelay = v end,
            })
            Named.AutoDaily = regToggle(sellTab:CreateToggle({
                Name = "Auto Claim Daily",
                Description = "Fires ClaimDaily when the daily timer has elapsed",
                Flag = "CatchAutoDaily",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoDaily = state
                    setLoop("AutoDaily", state, function()
                        return FarmState.numbers.ClaimDelay or 5
                    end, function()
                        if not FarmState.flags.AutoDaily then return end
                        local nextT = tonumber(readAttr("DailyNext", 0)) or 0
                        if nextT == 0 or os.time() >= nextT then
                            fireRemote("ClaimDaily")
                        end
                    end)
                end,
            }))
            Named.AutoIndex = regToggle(sellTab:CreateToggle({
                Name = "Auto Claim Index",
                Description = "Fires ClaimIndexAll when unclaimed index entries exist",
                Flag = "CatchAutoIndex",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoIndex = state
                    setLoop("AutoIndex", state, function()
                        return FarmState.numbers.ClaimDelay or 5
                    end, function()
                        if not FarmState.flags.AutoIndex then return end
                        local idx = getStateField("Index", {})
                        local cards = getStateField("IndexCards", {})
                        local hasUnclaimed = false
                        if type(idx) == "table" and type(cards) == "table" then
                            for k in pairs(idx) do
                                if not cards[k] then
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
            }))
            Named.AutoQuest = regToggle(sellTab:CreateToggle({
                Name = "Auto Claim Quest",
                Description = "Fires ClaimQuest(id) for completed quests found in the Quests attribute",
                Flag = "CatchAutoQuest",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoQuest = state
                    setLoop("AutoQuest", state, function()
                        return FarmState.numbers.ClaimDelay or 5
                    end, function()
                        if not FarmState.flags.AutoQuest then return end
                        local qs = readAttr("Quests", "[]")
                        if type(qs) ~= "string" then return end
                        local decoded
                        pcall(function()
                            decoded = HttpService:JSONDecode(qs)
                        end)
                        if type(decoded) ~= "table" then return end
                        for i, q in ipairs(decoded) do
                            if type(q) == "table" and q.c == true then
                                fireRemote("ClaimQuest", i)
                                break
                            end
                        end
                    end)
                end,
            }))
            regToggle(sellTab:CreateToggle({
                Name = "Auto UpdatesSeen",
                Description = "Fires UpdatesSeen once when enabled",
                Flag = "CatchAutoUpdates",
                CurrentValue = false,
                Callback = function(state)
                    if state then
                        fireRemote("UpdatesSeen")
                    end
                end,
            }))
            sellTab:CreateSlider({
                Name = "Claim Delay",
                Description = "Seconds between claim checks",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 5,
                Suffix = "s",
                Flag = "CatchClaimDelay",
                Callback = function(v) FarmState.numbers.ClaimDelay = v end,
            })
        end

        -- ==================== Auto Shop ====================
        local shopTab = newTab("Auto Shop")
        if shopTab then
            shopTab:CreateSection({ Name = "Crate Purchase", Description = "BuyCrate(crateId) with the selected id" })
            local crateOptions = {}
            for i = 1, 5 do
                table.insert(crateOptions, tostring(i) .. " - " .. (GameData.State.CrateNames[i] or "Case"))
            end
            shopTab:CreateDropdown({
                Name = "Crate",
                Description = "Which crate id to buy (verified ids 1-5)",
                Options = crateOptions,
                CurrentOption = crateOptions[1],
                MultipleOptions = false,
                Flag = "CatchCrateSelect",
                Callback = function(opt)
                    if type(opt) == "string" then
                        local id = tonumber(opt:match("^(%d+)"))
                        FarmState.selections.CrateId = id
                    end
                end,
            })
            Named.AutoBuy = regToggle(shopTab:CreateToggle({
                Name = "Auto Buy Crate",
                Description = "Fires BuyCrate(selectedId) at the shop delay",
                Flag = "CatchAutoBuy",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoBuy = state
                    setLoop("AutoBuy", state, function()
                        return FarmState.numbers.ShopDelay or 2
                    end, function()
                        if not FarmState.flags.AutoBuy then return end
                        local id = FarmState.selections.CrateId or 1
                        fireRemote("BuyCrate", id)
                    end)
                end,
            }))
            Named.AutoBar = regToggle(shopTab:CreateToggle({
                Name = "Auto Buy Bar",
                Description = "Fires BuyBar when the Bar attribute is below 3 (Golden)",
                Flag = "CatchAutoBar",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoBar = state
                    setLoop("AutoBar", state, function()
                        return FarmState.numbers.ShopDelay or 2
                    end, function()
                        if not FarmState.flags.AutoBar then return end
                        local bar = getStateField("Bar", 1)
                        if type(bar) == "number" and bar < 3 then
                            fireRemote("BuyBar")
                        end
                    end)
                end,
            }))
            shopTab:CreateSlider({
                Name = "Shop Delay",
                Description = "Seconds between shop purchases",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 2,
                Suffix = "s",
                Flag = "CatchShopDelay",
                Callback = function(v) FarmState.numbers.ShopDelay = v end,
            })
        end

        -- ==================== Auto Place ====================
        local placeTab = newTab("Auto Place")
        if placeTab then
            placeTab:CreateSection({ Name = "Placement", Description = "Hold, Place, PlaceBest, PickUp using state driven item ids" })
            Named.AutoPlaceBest = regToggle(placeTab:CreateToggle({
                Name = "Auto Place Best",
                Description = "Holds the best item from State.Inv then fires PlaceBest",
                Flag = "CatchAutoPlaceBest",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoPlaceBest = state
                    setLoop("AutoPlaceBest", state, function()
                        return FarmState.numbers.PlaceDelay or 3
                    end, function()
                        if not FarmState.flags.AutoPlaceBest then return end
                        local best = bestItemInInv()
                        if not best then return end
                        ActionSequencer.submit("PlaceBest", 50, function()
                            fireRemote("Hold", best)
                            task.wait(0.3)
                            fireRemote("PlaceBest")
                        end)
                    end)
                end,
            }))
            Named.AutoPickUp = regToggle(placeTab:CreateToggle({
                Name = "Auto PickUp",
                Description = "Picks up the first placed item from State.Placed",
                Flag = "CatchAutoPickUp",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoPickUp = state
                    setLoop("AutoPickUp", state, function()
                        return FarmState.numbers.PlaceDelay or 3
                    end, function()
                        if not FarmState.flags.AutoPickUp then return end
                        local placed = firstPlacedItem()
                        if not placed then return end
                        ActionSequencer.submit("PickUp", 50, function()
                            fireRemote("PickUp", placed)
                        end)
                    end)
                end,
            }))
            placeTab:CreateSlider({
                Name = "Place Delay",
                Description = "Seconds between placement actions",
                Range = { 1, 30 },
                Increment = 0.5,
                CurrentValue = 3,
                Suffix = "s",
                Flag = "CatchPlaceDelay",
                Callback = function(v) FarmState.numbers.PlaceDelay = v end,
            })
            local invCtrl
            pcall(function()
                local _, _, _, c = placeTab:CreateParagraph({ Title = "Inventory", Content = "No data" })
                invCtrl = c
            end)
            setLoop("InvDisplay", true, function() return 1 end, function()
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
                        invCtrl:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")
                    end)
                end
            end)
        end

        -- ==================== Auto Interact ====================
        local interactTab = newTab("Auto Interact")
        if interactTab then
            interactTab:CreateSection({ Name = "Auto Interact", Description = "Scans own base or Workspace for ProximityPrompt and TouchTransmitter parts" })

            local scopeCtrl
            pcall(function()
                local _, _, _, c = interactTab:CreateParagraph({ Title = "Auto Scope", Content = "Idle" })
                scopeCtrl = c
            end)

            local scopeState = { root = nil, type = "Idle", proxCount = 0, touchCount = 0 }

            local function updateScopeText()
                if not scopeCtrl then return end
                local rootName = "none"
                if scopeState.root then
                    local okN, n = pcall(function() return scopeState.root:GetFullName() end)
                    if okN then rootName = n end
                end
                pcall(function()
                    scopeCtrl:SetContent(
                        "Scope: " .. tostring(scopeState.type) ..
                        "\nRoot: " .. rootName ..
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

            local function ensureSection(name)
                if createdSections[name] then return end
                createdSections[name] = true
                pcall(function()
                    interactTab:CreateSection({ Name = name, Description = "Auto targets of this kind" })
                end)
            end

            local function makeFlag(kind, fullPath)
                local safe = fullPath:gsub("[^%w_]", "_")
                return "CatchAuto" .. kind .. "_" .. safe
            end

            local proxNames, touchNames = {}, {}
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
                if scanBusy then return end
                scanBusy = true
                local ok, err = pcall(function()
                    local root = resolveScope()
                    updateScopeText()
                    if not root then return end

                    local proxList, touchList = {}, {}
                    local char = LP.Character
                    local ok2, all = pcall(function() return root:GetDescendants() end)
                    if not ok2 then return end

                    for _, d in ipairs(all) do
                        local inChar = char and d:IsDescendantOf(char)
                        if not inChar then
                            if d:IsA("ProximityPrompt") then
                                table.insert(proxList, d)
                            elseif d:IsA("BasePart") then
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

                    local function pathOf(inst)
                        local okp, p = pcall(function() return inst:GetFullName() end)
                        return okp and p or tostring(inst)
                    end
                    table.sort(proxList, function(a, b) return pathOf(a) < pathOf(b) end)
                    table.sort(touchList, function(a, b) return pathOf(a) < pathOf(b) end)

                    table.clear(proxNames)
                    table.clear(touchNames)

                    if #proxList > 0 then
                        ensureSection("Auto Proximity")
                        for i, prompt in ipairs(proxList) do
                            if i > MaxAutoElements then
                                notify("Auto", "Proximity cap reached, " .. tostring(#proxList - MaxAutoElements) .. " left out")
                                break
                            end
                            local path = pathOf(prompt)
                            local pname = prompt.Parent and prompt.Parent.Name or "Unknown"
                            local grand = prompt.Parent and prompt.Parent.Parent and prompt.Parent.Parent.Name or nil
                            local existing = FarmState.AutoTargets[path]
                            if existing == nil then
                                local displayName = uniqueName("Proximity: " .. pname, grand, proxNames)
                                local flag = makeFlag("Prox", path)
                                local toggle = regToggle(interactTab:CreateToggle({
                                    Name = displayName,
                                    Description = path,
                                    Flag = flag,
                                    CurrentValue = false,
                                    Callback = function(state)
                                        local cur = FarmState.AutoTargets[path]
                                        if cur then
                                            cur.enabled = state
                                        end
                                    end,
                                }))
                                if toggle then
                                    proxToggles[path] = toggle
                                end
                                FarmState.AutoTargets[path] = {
                                    enabled = false,
                                    kind = "Proximity",
                                    instance = prompt,
                                    path = path,
                                    lastAttempt = 0,
                                    failCount = 0,
                                }
                            else
                                existing.instance = prompt
                            end
                        end
                    end

                    if #touchList > 0 then
                        ensureSection("Auto Touch")
                        for i, part in ipairs(touchList) do
                            if i > MaxAutoElements then
                                notify("Auto", "Touch cap reached, " .. tostring(#touchList - MaxAutoElements) .. " left out")
                                break
                            end
                            local path = pathOf(part)
                            local pname = part.Name or "Unknown"
                            local grand = part.Parent and part.Parent.Name or nil
                            local existing = FarmState.AutoTargets[path]
                            if existing == nil then
                                local displayName = uniqueName("Touch: " .. pname, grand, touchNames)
                                local flag = makeFlag("Touch", path)
                                local toggle = regToggle(interactTab:CreateToggle({
                                    Name = displayName,
                                    Description = path,
                                    Flag = flag,
                                    CurrentValue = false,
                                    Callback = function(state)
                                        local cur = FarmState.AutoTargets[path]
                                        if cur then
                                            cur.enabled = state
                                        end
                                    end,
                                }))
                                if toggle then
                                    touchToggles[path] = toggle
                                end
                                FarmState.AutoTargets[path] = {
                                    enabled = false,
                                    kind = "Touch",
                                    instance = part,
                                    path = path,
                                    lastAttempt = 0,
                                    failCount = 0,
                                }
                            else
                                existing.instance = part
                            end
                        end
                    end
                end)
                scanBusy = false
                if not ok and err then
                    notify("Scan", tostring(err))
                end
            end

            task.spawn(function()
                pcall(scanTargets)
            end)

            interactTab:CreateButton({
                Name = "Rescan Auto Targets",
                Description = "Rebuilds the target list from the current scope",
                Interact = "Rescan",
                Callback = function()
                    task.spawn(function() pcall(scanTargets) end)
                end,
            })
            interactTab:CreateSlider({
                Name = "Per-Target Cooldown",
                Description = "Seconds before retriggering the same target",
                Range = { 1, 60 },
                Increment = 1,
                CurrentValue = 3,
                Suffix = "s",
                Flag = "CatchPerTargetCooldown",
                Callback = function(v) FarmState.numbers.PerTargetCooldown = v end,
            })
            regToggle(interactTab:CreateToggle({
                Name = "Enable All Proximity",
                Description = "Sets every proximity target toggle to the new state",
                Flag = "CatchEnableAllProx",
                CurrentValue = false,
                Callback = function(state)
                    for _, t in pairs(proxToggles) do
                        pcall(function() t:Set(state) end)
                    end
                end,
            }))
            regToggle(interactTab:CreateToggle({
                Name = "Enable All Touch",
                Description = "Sets every touch target toggle to the new state",
                Flag = "CatchEnableAllTouch",
                CurrentValue = false,
                Callback = function(state)
                    for _, t in pairs(touchToggles) do
                        pcall(function() t:Set(state) end)
                    end
                end,
            }))

            setLoop("AutoInteract", true, function() return 0.5 end, function()
                local now = os.clock()
                for key, tgt in pairs(FarmState.AutoTargets) do
                    if tgt.enabled and tgt.instance and tgt.instance.Parent then
                        local cooldown = FarmState.numbers.PerTargetCooldown or 3
                        if tgt.failCount and tgt.failCount >= 3 then
                            cooldown = cooldown * 3
                        end
                        local owner = "AutoInteract_" .. key
                        if now - (tgt.lastAttempt or 0) >= cooldown and not State.Running[owner] then
                            ActionSequencer.submit(owner, 70, function()
                                tgt.lastAttempt = os.clock()
                                if tgt.kind == "Proximity" then
                                    local prompt = tgt.instance
                                    if not prompt or not prompt.Parent then return end
                                    local parent = prompt.Parent
                                    local dist = prompt.MaxActivationDistance or 10
                                    if parent and parent:IsA("BasePart") then
                                        local _, _, root = getCharacter()
                                        if root and (root.Position - parent.Position).Magnitude > dist - 1 then
                                            MovementEngine.moveTo(parent.Position)
                                        end
                                    end
                                    local ok = pcall(function() fireproximityprompt(prompt) end)
                                    if not ok then
                                        pcall(function() prompt:InputHoldBegin() end)
                                        task.wait((prompt.HoldDuration or 0) + 0.2)
                                        pcall(function() prompt:InputHoldEnd() end)
                                    end
                                elseif tgt.kind == "Touch" then
                                    local part = tgt.instance
                                    if not part or not part.Parent then return end
                                    local _, _, root = getCharacter()
                                    if not root then return end
                                    if part:IsA("BasePart") and (root.Position - part.Position).Magnitude > 5 then
                                        MovementEngine.moveTo(part.Position)
                                    end
                                    pcall(function() firetouchinterest(root, part, 0) end)
                                    task.wait(0.2)
                                    pcall(function() firetouchinterest(root, part, 1) end)
                                end
                            end)
                        end
                    end
                end
            end)
        end

        -- ==================== Movement ====================
        local moveTab = newTab("Movement")
        if moveTab then
            moveTab:CreateSection({ Name = "Movement Method", Description = "Controls how movement jobs move the character" })
            local methodOptions = { "Click To Move", "Teleport", "Tween" }
            moveTab:CreateDropdown({
                Name = "Movement Method",
                Description = "How MovementEngine moves the character",
                Options = methodOptions,
                CurrentOption = "Click To Move",
                MultipleOptions = false,
                Flag = "CatchMoveMethod",
                Callback = function(opt)
                    if type(opt) == "string" then
                        FarmState.selections.MovementMethod = opt
                    end
                end,
            })
            Named.ClickDestination = regToggle(moveTab:CreateToggle({
                Name = "Click Destination",
                Description = "Next screen click sets a movement destination",
                Flag = "CatchClickDest",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.ClickDestination = state
                    if state and not State.ClickConn then
                        State.ClickConn = track(UIS.InputBegan:Connect(function(input, processed)
                            if processed then return end
                            if not FarmState.flags.ClickDestination then return end
                            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                                and input.UserInputType ~= Enum.UserInputType.Touch then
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
                            rp.FilterDescendantsInstances = filterList
                            local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
                            if not result then return end
                            local _, hum, root = getCharacter()
                            if not hum or not root then return end
                            local hipHeight = hum.HipHeight or 2
                            local rootHalf = root.Size.Y / 2
                            local dest = result.Position + Vector3.new(0, hipHeight + rootHalf, 0)
                            showMarker(dest)
                            ActionSequencer.submit("ManualClick", 10, function()
                                local okMove = MovementEngine.moveTo(dest)
                                if not okMove then
                                    hideMarker()
                                end
                            end)
                        end))
                    end
                end,
            }))
            regToggle(moveTab:CreateToggle({
                Name = "Show Destination Marker",
                Description = "Shows a neon marker at the click destination",
                Flag = "CatchShowMarker",
                CurrentValue = true,
                Callback = function(state)
                    FarmState.flags.ShowMarker = state
                    if not state then hideMarker() end
                end,
            }))
            regToggle(moveTab:CreateToggle({
                Name = "Use Pathfinding",
                Description = "Affects Click To Move only",
                Flag = "CatchPathfind",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.UsePathfinding = state
                end,
            }))
            moveTab:CreateSlider({
                Name = "Tween Speed Multiplier",
                Description = "Multiplies current WalkSpeed for tween duration",
                Range = { 0.25, 4 },
                Increment = 0.05,
                CurrentValue = 1,
                Suffix = "x",
                Flag = "CatchTweenMult",
                Callback = function(v) FarmState.numbers.TweenSpeedMultiplier = v end,
            })
            moveTab:CreateSlider({
                Name = "Arrival Distance",
                Description = "Stop when within this many studs of the destination",
                Range = { 1, 20 },
                Increment = 0.5,
                CurrentValue = 3,
                Suffix = "studs",
                Flag = "CatchArrival",
                Callback = function(v) FarmState.numbers.ArrivalDistance = v end,
            })
            moveTab:CreateSlider({
                Name = "Move Timeout",
                Description = "Seconds before a MoveTo move is abandoned",
                Range = { 5, 60 },
                Increment = 1,
                CurrentValue = 15,
                Suffix = "s",
                Flag = "CatchMoveTimeout",
                Callback = function(v) FarmState.numbers.MoveTimeout = v end,
            })
            moveTab:CreateButton({
                Name = "Move To Selected",
                Description = "Notify only: no verified target list is available",
                Interact = "Move",
                Callback = function()
                    notify("Unverified", "Unverified: needs more data")
                end,
            })
            moveTab:CreateButton({
                Name = "Cancel Movement",
                Description = "Clears any pending manual movement job",
                Interact = "Cancel",
                Callback = function()
                    ActionSequencer.clear()
                    if State.Tween then
                        pcall(function() State.Tween:Cancel() end)
                    end
                    hideMarker()
                end,
            })
        end

        -- ==================== Utils ====================
        local utilTab = newTab("Utils")
        if utilTab then
            utilTab:CreateSection({ Name = "Control", Description = "Stop or coordinate all automation" })
            local stCtrl
            pcall(function()
                local _, _, _, c = utilTab:CreateParagraph({ Title = "Status", Content = "No data" })
                stCtrl = c
            end)
            setLoop("UtilStatus", true, function() return 1 end, function()
                if not stCtrl then return end
                local active = {}
                for k, v in pairs(FarmState.flags) do
                    if type(v) == "boolean" and v then
                        table.insert(active, k)
                    end
                end
                table.sort(active)
                pcall(function()
                    stCtrl:SetContent("Running: " .. (#active > 0 and table.concat(active, ", ") or "none"))
                end)
            end)
            utilTab:CreateButton({
                Name = "Stop All Automation",
                Description = "Turns off every automation toggle, clears queues and generations",
                Interact = "Stop All",
                Callback = function()
                    clearAllAutomation()
                    notify("Utils", "All automation stopped")
                end,
            })
            Named.AutoProgress = regToggle(utilTab:CreateToggle({
                Name = "Auto Progress",
                Description = "Master toggle that enables the core chain of automations",
                Flag = "CatchAutoProgress",
                CurrentValue = false,
                Callback = function(state)
                    FarmState.flags.AutoProgress = state
                    for _, key in ipairs({ "AutoThrow", "AutoSell", "AutoDaily", "AutoIndex" }) do
                        local t = Named[key]
                        if t then
                            pcall(function() t:Set(state) end)
                        end
                    end
                end,
            }))
        end
    end

    if Window ~= nil and Gui ~= nil then
        local ok, err = pcall(buildTabs)
        if not ok then
            warn("[Framework] buildTabs error:", err)
            notify("Framework", "Gagal membangun UI: " .. tostring(err))
        end
    end

    return Handle
end

return Framework