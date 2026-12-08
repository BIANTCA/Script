local Framework = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")

local ActionDelay = 1
local PostMoveDelay = 1
local FlagPrefix = "Sushi"

function Framework.AddScript(Window, Gui)
    local Handle = { Tabs = {}, Tab = nil, Unload = function() end }
    local LocalPlayer = Players.LocalPlayer
    local cleanupRegistry = {}
    local connections = {}
    local generation = {}
    local FarmState = { flags = {}, selections = {}, numbers = {}, status = "", currentAction = "" }
    local toggleObjects = {}
    local RemoteSchema = {}
    local GameData = { Inferred = {} }
    local resolvedRemotes = {}
    local remoteLastFire = {}
    local sequenceQueue = {}
    local currentJob = nil
    local destinationMarker = nil
    local statsDirty = true
    local lootCycle = 0
    local moveState = {
        method = "Click To Move",
        clickDestination = false,
        showMarker = true,
        usePathfinding = false,
        tweenMultiplier = 1,
        arrivalDistance = 4,
        moveTimeout = 15,
        cancelled = false,
        activeTween = nil,
    }

    local function onCleanup(fn) table.insert(cleanupRegistry, fn) end
    local function track(c) if c then table.insert(connections, c) end return c end

    local function resolve(root, ...)
        if not root then return nil end
        local cur = root
        for _, name in ipairs({ ... }) do
            if not cur then return nil end
            cur = cur:FindFirstChild(name)
        end
        return cur
    end

    local function fire(remote, ...)
        if not remote then return false, "no remote" end
        local args = table.pack(...)
        local now = os.clock()
        local minInt = 0.1
        for _, s in pairs(RemoteSchema) do
            if s.instance == remote then
                minInt = s.minInterval or 0.1
                break
            end
        end
        if now - (remoteLastFire[remote] or 0) < minInt then return false, "cooldown" end
        remoteLastFire[remote] = now
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            return pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
        elseif remote:IsA("RemoteFunction") then
            return pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
        end
        return false, "unsupported"
    end

    local function getCharacter()
        local char = LocalPlayer.Character
        if not char then return nil end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then return nil end
        return char, hum, root
    end

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        local myGen = generation[name]
        if not isActive then return end
        task.spawn(function()
            while generation[name] == myGen do
                pcall(fn)
                local interval = 0.5
                pcall(function() interval = intervalFn() end)
                task.wait(interval)
            end
        end)
    end

    if getgenv then
        local ok, prev = pcall(function() return getgenv().SushiFramework end)
        if ok and prev and type(prev) == "table" and type(prev.Unload) == "function" then
            pcall(prev.Unload)
        end
    end

    GameData.ChestTiers = { "Basic", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
    GameData.UnitTotal = 24
    GameData.BoatTiers = { 1, 2, 3, 4, 5, 6, 7, 8 }
    GameData.AbilityNamesSeen = { "HappyChef", "FishingBait" }
    GameData.LootTiersSeen = { 1, 2, 3 }
    GameData.Attributes = {
        NetWorthLog = "NetWorthLog",
        MusicMuted = "musicMuted",
        HoldingChest = "holdingChest",
        EmployeePrefix = "EMP_",
    }
    GameData.Inferred.AbilityNameList = "Partial: only names observed in spy log"
    GameData.Inferred.LootTierList = "Partial: only tiers observed in spy log"
    GameData.Inferred.LootCombo = "Cycle of single-tier calls used instead of combined arrays"

    local function buildRemoteSchema()
        local folder = resolve(ReplicatedStorage, "RemoteEvents")
        if not folder then return end
        local lp = folder:FindFirstChild("LootPickup")
        if lp and (lp:IsA("RemoteEvent") or lp:IsA("UnreliableRemoteEvent") or lp:IsA("RemoteFunction")) then
            RemoteSchema.LootPickup = {
                path = "ReplicatedStorage.RemoteEvents.LootPickup",
                kind = lp.ClassName,
                direction = "Client>Server",
                params = {
                    { name = "tiers", type = "table", values = GameData.LootTiersSeen },
                    { name = "flag", type = "boolean", values = { false } },
                },
                minInterval = 0.5,
                status = "partially verified",
                instance = lp,
            }
            resolvedRemotes.LootPickup = lp
        end
        local ua = folder:FindFirstChild("UseAbility")
        if ua and (ua:IsA("RemoteEvent") or ua:IsA("UnreliableRemoteEvent") or ua:IsA("RemoteFunction")) then
            RemoteSchema.UseAbility = {
                path = "ReplicatedStorage.RemoteEvents.UseAbility",
                kind = ua.ClassName,
                direction = "Client>Server",
                params = {
                    { name = "abilityName", type = "string", values = GameData.AbilityNamesSeen },
                },
                minInterval = 1,
                status = "partially verified",
                instance = ua,
            }
            resolvedRemotes.UseAbility = ua
        end
    end
    pcall(buildRemoteSchema)

    task.spawn(function()
        local folder = ReplicatedStorage:WaitForChild("RemoteEvents", 10)
        if folder then pcall(buildRemoteSchema) end
        if not Gui or not Gui.Notify then return end
        local total, found, missing = 0, 0, {}
        for name, s in pairs(RemoteSchema) do
            total = total + 1
            if s.instance then found = found + 1 else table.insert(missing, name) end
        end
        if total == 0 then
            pcall(function() Gui:Notify("0 remotes resolved. Framework running in notify-only mode.") end)
        elseif #missing == 0 then
            pcall(function() Gui:Notify(string.format("%d/%d remotes resolved.", found, total)) end)
        else
            local shown = {}
            for i = 1, math.min(#missing, 3) do table.insert(shown, missing[i]) end
            pcall(function() Gui:Notify(string.format("%d/%d remotes resolved. Missing: %s", found, total, table.concat(shown, ", "))) end)
        end
    end)

    local function cancelActiveMove()
        if moveState.activeTween then
            pcall(function() moveState.activeTween:Cancel() end)
            moveState.activeTween = nil
        end
        local char, hum = getCharacter()
        if hum and hum.RootPart then pcall(function() hum:MoveTo(hum.RootPart.Position) end) end
    end

    local function ensureMarker(position)
        if not moveState.showMarker then
            if destinationMarker then destinationMarker.Transparency = 1 end
            return
        end
        if not destinationMarker then
            destinationMarker = Instance.new("Part")
            destinationMarker.Name = "SushiDestinationMarker"
            destinationMarker.Anchored = true
            destinationMarker.CanCollide = false
            destinationMarker.CanQuery = false
            destinationMarker.CanTouch = false
            destinationMarker.Material = Enum.Material.Neon
            destinationMarker.Size = Vector3.new(3, 0.2, 3)
            destinationMarker.Color = Color3.fromRGB(0, 200, 255)
            destinationMarker.Transparency = 0.2
            destinationMarker.Parent = workspace
            onCleanup(function()
                if destinationMarker then
                    pcall(function() destinationMarker:Destroy() end)
                    destinationMarker = nil
                end
            end)
        end
        destinationMarker.Position = position
        destinationMarker.Transparency = 0.2
    end

    local function hideMarker()
        if destinationMarker then destinationMarker.Transparency = 1 end
    end

    local function walkPathfinding(hum, root, target, timeout)
        local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
        local ok = pcall(function() path:ComputeAsync(root.Position, target) end)
        if not ok or path.Status ~= Enum.PathStatus.Success then return false end
        local startT = os.clock()
        for _, wp in ipairs(path:GetWaypoints()) do
            if moveState.cancelled then return false end
            if os.clock() - startT > timeout then return false end
            if wp.Action == Enum.PathWaypointAction.Jump then pcall(function() hum.Jump = true end) end
            pcall(function() hum:MoveTo(wp.Position) end)
            local wpStart = os.clock()
            while os.clock() - wpStart < 6 do
                if moveState.cancelled then return false end
                local _, _, r = getCharacter()
                if not r then return false end
                if (r.Position - wp.Position).Magnitude < 3 then break end
                task.wait(0.15)
            end
        end
        return true
    end

    local function moveTo(position, options)
        options = options or {}
        local char, hum, root = getCharacter()
        if not char or not hum or not root then return false end
        if moveState.cancelled then return false end
        local method = options.method or moveState.method
        local arrival = options.arrivalDistance or moveState.arrivalDistance
        local timeout = options.timeout or moveState.moveTimeout
        if (root.Position - position).Magnitude <= arrival then return true end
        local result = false
        if method == "Teleport" then
            pcall(function() root.CFrame = CFrame.new(position) end)
            task.wait(PostMoveDelay)
            result = true
        elseif method == "Tween" then
            local speed = hum.WalkSpeed
            if speed <= 0 then speed = 1 end
            local dist = (root.Position - position).Magnitude
            local duration = math.max(0.1, dist / (speed * moveState.tweenMultiplier))
            local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
            moveState.activeTween = tween
            local ok = pcall(function() tween:Play() tween.Completed:Wait() end)
            moveState.activeTween = nil
            if ok then
                task.wait(PostMoveDelay)
                result = true
            end
        elseif method == "Click To Move" then
            local start = os.clock()
            local reached = false
            if moveState.usePathfinding then
                reached = walkPathfinding(hum, root, position, timeout)
            else
                while os.clock() - start < timeout do
                    if moveState.cancelled then break end
                    local _, _, r = getCharacter()
                    if not r then break end
                    if (r.Position - position).Magnitude <= arrival then
                        reached = true
                        break
                    end
                    pcall(function() hum:MoveTo(position) end)
                    task.wait(1.5)
                end
            end
            if not reached and not moveState.cancelled then
                local _, _, r = getCharacter()
                if r then
                    local speed = hum.WalkSpeed
                    if speed <= 0 then speed = 1 end
                    local dist = (r.Position - position).Magnitude
                    local duration = math.max(0.1, dist / (speed * moveState.tweenMultiplier))
                    local tween = TweenService:Create(r, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
                    moveState.activeTween = tween
                    local ok = pcall(function() tween:Play() tween.Completed:Wait() end)
                    moveState.activeTween = nil
                    if ok then
                        task.wait(PostMoveDelay)
                        reached = true
                    end
                end
            end
            result = reached
        end
        hideMarker()
        return result
    end

    local function cancelJobs(owner)
        for i = #sequenceQueue, 1, -1 do
            if sequenceQueue[i].owner == owner then table.remove(sequenceQueue, i) end
        end
    end

    local function submitJob(job)
        if job.owner == "ManualClick" then cancelJobs("ManualClick") end
        for _, j in ipairs(sequenceQueue) do
            if j.owner == job.owner and j.target == job.target then return end
        end
        table.insert(sequenceQueue, job)
    end

    setLoop("ActionSequencer", true, function() return ActionDelay end, function()
        if currentJob or #sequenceQueue == 0 then return end
        table.sort(sequenceQueue, function(a, b) return (a.priority or 0) > (b.priority or 0) end)
        local job = table.remove(sequenceQueue, 1)
        currentJob = job
        FarmState.currentAction = job.owner or ""
        pcall(function() job.run(job) end)
        currentJob = nil
        FarmState.currentAction = ""
        task.wait(ActionDelay)
    end)

    setLoop("FarmOrchestrator", true, function() return 1 end, function()
        if FarmState.flags.autoLoot and resolvedRemotes.LootPickup then
            lootCycle = (lootCycle % #GameData.LootTiersSeen) + 1
            fire(resolvedRemotes.LootPickup, { GameData.LootTiersSeen[lootCycle] }, false)
        end
        if FarmState.flags.autoAbility and resolvedRemotes.UseAbility then
            local ability = FarmState.selections.ability
            if type(ability) == "table" then
                for k in pairs(ability) do
                    ability = k
                    break
                end
            end
            if ability then fire(resolvedRemotes.UseAbility, ability) end
        end
    end)

    track(UserInputService.InputBegan:Connect(function(input, processed)
        if not moveState.clickDestination then return end
        if processed then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local ray
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local pos = UserInputService:GetMouseLocation()
            ray = cam:ViewportPointToRay(pos.X, pos.Y)
        else
            ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local char = LocalPlayer.Character
        if char then params.FilterDescendantsInstances = { char } end
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if not hit then return end
        ensureMarker(hit.Position)
        local target = hit.Position
        submitJob({ owner = "ManualClick", priority = 100, target = tostring(target), run = function() moveTo(target, {}) end })
    end))

    local function attachStatsListeners()
        local leaders = LocalPlayer:FindFirstChild("leaderstats")
        if leaders then
            for _, child in ipairs(leaders:GetChildren()) do
                if child:IsA("ValueBase") then
                    track(child.Changed:Connect(function() statsDirty = true end))
                end
            end
            track(leaders.ChildAdded:Connect(function(child)
                statsDirty = true
                if child:IsA("ValueBase") then
                    track(child.Changed:Connect(function() statsDirty = true end))
                end
            end))
            track(leaders.ChildRemoved:Connect(function() statsDirty = true end))
        end
        track(LocalPlayer.ChildAdded:Connect(function(child)
            if child.Name == "leaderstats" then
                statsDirty = true
                pcall(attachStatsListeners)
            end
        end))
        track(LocalPlayer.AttributeChanged:Connect(function() statsDirty = true end))
    end
    pcall(attachStatsListeners)

    Handle.Unload = function()
        for name in pairs(generation) do generation[name] = (generation[name] or 0) + 1 end
        for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        connections = {}
        for i = #cleanupRegistry, 1, -1 do pcall(cleanupRegistry[i]) end
        cleanupRegistry = {}
        if destinationMarker then
            pcall(function() destinationMarker:Destroy() end)
            destinationMarker = nil
        end
        cancelActiveMove()
        sequenceQueue = {}
        currentJob = nil
        if getgenv and getgenv().SushiFramework == Handle then
            pcall(function() getgenv().SushiFramework = nil end)
        end
    end

    local function setupTabs()
        local statsTab = Window:CreateTab("Statistics", nil)
        if statsTab then
            table.insert(Handle.Tabs, statsTab)
            Handle.Tabs.Statistics = statsTab
            Handle.Tab = Handle.Tab or statsTab
            statsTab:CreateSection({ Name = "Live Player State", Description = "Read-only snapshot of leaderstats and attributes." })
            local _, _, _, leaderCtrl = statsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
            local _, _, _, attrCtrl = statsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
            local function refresh()
                if not statsDirty then return end
                statsDirty = false
                if leaderCtrl then
                    local leaders = LocalPlayer:FindFirstChild("leaderstats")
                    if leaders then
                        local lines = {}
                        for _, child in ipairs(leaders:GetChildren()) do
                            if child:IsA("ValueBase") then
                                local vt = typeof(child.Value)
                                local val = (vt == "table" or vt == "Instance") and ("<" .. vt .. ">") or tostring(child.Value)
                                table.insert(lines, { name = child.Name, text = child.Name .. ": " .. val })
                            end
                        end
                        table.sort(lines, function(a, b) return a.name < b.name end)
                        local out = {}
                        for _, l in ipairs(lines) do table.insert(out, l.text) end
                        pcall(function() leaderCtrl:SetContent(#out > 0 and table.concat(out, "\n") or "No data") end)
                    else
                        pcall(function() leaderCtrl:SetContent("No data") end)
                    end
                end
                if attrCtrl then
                    local attrs = LocalPlayer:GetAttributes()
                    local lines = {}
                    for name, value in pairs(attrs) do
                        local vt = typeof(value)
                        local val = (vt == "table" or vt == "Instance") and ("<" .. vt .. ">") or tostring(value)
                        table.insert(lines, { name = name, text = name .. ": " .. val })
                    end
                    table.sort(lines, function(a, b) return a.name < b.name end)
                    local out = {}
                    for _, l in ipairs(lines) do table.insert(out, l.text) end
                    pcall(function() attrCtrl:SetContent(#out > 0 and table.concat(out, "\n") or "No data") end)
                end
            end
            setLoop("StatsRefresh", true, function() return 0.75 end, refresh)
        end

        local autoTab = Window:CreateTab("Auto Farm", nil)
        if autoTab then
            table.insert(Handle.Tabs, autoTab)
            Handle.Tabs.AutoFarm = autoTab
            Handle.Tab = Handle.Tab or autoTab
            autoTab:CreateSection({ Name = "Verified Remotes", Description = "Automations built only from remotes visible in the spy log." })
            local t1 = autoTab:CreateToggle({
                Name = "Auto Collect Loot",
                Description = "Cycles LootPickup through tiers 1, 2, 3 with flag false. Purpose partially verified.",
                Flag = FlagPrefix .. "_AutoLoot",
                CurrentValue = false,
                Callback = function(v) FarmState.flags.autoLoot = v end,
            })
            if t1 then table.insert(toggleObjects, t1) end
            local t2 = autoTab:CreateToggle({
                Name = "Auto Use Ability",
                Description = "Sends UseAbility with the selected ability. Purpose partially verified.",
                Flag = FlagPrefix .. "_AutoAbility",
                CurrentValue = false,
                Callback = function(v) FarmState.flags.autoAbility = v end,
            })
            if t2 then table.insert(toggleObjects, t2) end
            autoTab:CreateDropdown({
                Name = "Ability",
                Description = "Ability name to send. Only names observed in the spy log are offered.",
                Options = GameData.AbilityNamesSeen,
                CurrentOption = { GameData.AbilityNamesSeen[1] },
                MultipleOptions = false,
                Flag = FlagPrefix .. "_Ability",
                Callback = function(option)
                    if type(option) == "table" then
                        for k in pairs(option) do
                            FarmState.selections.ability = k
                            break
                        end
                    else
                        FarmState.selections.ability = option
                    end
                end,
            })
        end

        local tpTab = Window:CreateTab("Teleport", nil)
        if tpTab then
            table.insert(Handle.Tabs, tpTab)
            Handle.Tabs.Teleport = tpTab
            Handle.Tab = Handle.Tab or tpTab
            tpTab:CreateSection({ Name = "Movement", Description = "Method selection and settings for all character movement." })
            tpTab:CreateDropdown({
                Name = "Movement Method",
                Description = "How the character reaches a destination.",
                Options = { "Click To Move", "Teleport", "Tween" },
                CurrentOption = { "Click To Move" },
                MultipleOptions = false,
                Flag = FlagPrefix .. "_MoveMethod",
                Callback = function(v)
                    if type(v) == "table" then
                        for k in pairs(v) do
                            moveState.method = k
                            break
                        end
                    elseif type(v) == "string" then
                        moveState.method = v
                    end
                end,
            })
            tpTab:CreateToggle({
                Name = "Click Destination",
                Description = "Move to wherever you click in the world. Off by default.",
                Flag = FlagPrefix .. "_ClickDest",
                CurrentValue = false,
                Callback = function(v) moveState.clickDestination = v end,
            })
            tpTab:CreateToggle({
                Name = "Show Destination Marker",
                Description = "Display a marker part at the destination.",
                Flag = FlagPrefix .. "_ShowMarker",
                CurrentValue = true,
                Callback = function(v) moveState.showMarker = v end,
            })
            tpTab:CreateToggle({
                Name = "Use Pathfinding",
                Description = "Only affects Click To Move.",
                Flag = FlagPrefix .. "_Pathfind",
                CurrentValue = false,
                Callback = function(v) moveState.usePathfinding = v end,
            })
            tpTab:CreateSlider({
                Name = "Tween Speed Multiplier",
                Description = "Multiplies live WalkSpeed for Tween moves.",
                Range = { 0.25, 4 },
                Increment = 0.05,
                CurrentValue = 1,
                Suffix = "x",
                Flag = FlagPrefix .. "_TweenMult",
                Callback = function(v) moveState.tweenMultiplier = v end,
            })
            tpTab:CreateSlider({
                Name = "Arrival Distance",
                Description = "Movement stops within this many studs of the target.",
                Range = { 1, 20 },
                Increment = 0.5,
                CurrentValue = 4,
                Suffix = " studs",
                Flag = FlagPrefix .. "_Arrival",
                Callback = function(v) moveState.arrivalDistance = v end,
            })
            tpTab:CreateSlider({
                Name = "Move Timeout",
                Description = "Seconds before Click To Move falls back to Tween.",
                Range = { 3, 60 },
                Increment = 1,
                CurrentValue = 15,
                Suffix = "s",
                Flag = FlagPrefix .. "_MoveTimeout",
                Callback = function(v) moveState.moveTimeout = v end,
            })
            tpTab:CreateButton({
                Name = "Cancel Movement",
                Description = "Cancel the current manual movement and hide the marker.",
                Callback = function()
                    moveState.cancelled = true
                    cancelActiveMove()
                    hideMarker()
                    task.delay(0.1, function() moveState.cancelled = false end)
                    cancelJobs("ManualClick")
                end,
            })
        end

        local utilsTab = Window:CreateTab("Utils", nil)
        if utilsTab then
            table.insert(Handle.Tabs, utilsTab)
            Handle.Tabs.Utils = utilsTab
            Handle.Tab = Handle.Tab or utilsTab
            utilsTab:CreateSection({ Name = "Controls", Description = "Manage the running framework." })
            utilsTab:CreateButton({
                Name = "Stop All Automation",
                Description = "Disables every toggle, clears flags, bumps every loop.",
                Callback = function()
                    for _, obj in ipairs(toggleObjects) do pcall(function() obj:Set(false) end) end
                    for k in pairs(FarmState.flags) do FarmState.flags[k] = false end
                    for name in pairs(generation) do generation[name] = (generation[name] or 0) + 1 end
                    sequenceQueue = {}
                    currentJob = nil
                    if Gui and Gui.Notify then pcall(function() Gui:Notify("All automation stopped.") end) end
                end,
            })
        end
    end

    local setupOk, setupErr = pcall(setupTabs)
    if not setupOk then
        task.spawn(function()
            if Gui and Gui.Notify then
                pcall(function() Gui:Notify("Setup error: " .. tostring(setupErr)) end)
            end
        end)
    end

    if getgenv then pcall(function() getgenv().SushiFramework = Handle end) end
    return Handle
end

return Framework