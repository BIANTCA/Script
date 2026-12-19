local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Players.LocalPlayer

    Gui = Gui or Window

    if getgenv and getgenv().CannonballFrameworkCleanup then
        pcall(getgenv().CannonballFrameworkCleanup)
    end
    if _G.CannonballFrameworkCleanup then
        pcall(_G.CannonballFrameworkCleanup)
    end

    local Handle = { Tabs = {}, Tab = nil, Unload = function() end }
    local Cleanups = {}
    local Connections = {}
    local Generations = {}

    local FarmState = {
        Flags = {},
        Selections = {},
        Numbers = { HatchAmount = 1 },
        CurrentAction = "None"
    }

    local GameData = {
        Eggs = {
            "Forest", "Blossom", "Crystal", "Magma", "Galaxy", "Singularity",
            "Golden", "Rainbow", "Royal", "Tempest", "Solar", "Nebula",
            "Phantom", "Celestial", "Astral", "Supernova", "Christmas"
        }
    }

    local RemoteSchema = {
        Shot = {
            Path = "ReplicatedStorage.CannonballPower.Shot",
            MinInterval = 0.1
        },
        PetTemplateRequest = {
            Path = "ReplicatedStorage.CannonballPower.PetTemplateRequest",
            MinInterval = 0.5
        }
    }

    local function onCleanup(fn)
        table.insert(Cleanups, fn)
    end

    local function track(conn)
        table.insert(Connections, conn)
        return conn
    end

    local function cleanup()
        for k in pairs(FarmState.Flags) do
            FarmState.Flags[k] = false
        end
        for _, conn in ipairs(Connections) do
            if typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            end
        end
        for _, fn in ipairs(Cleanups) do
            pcall(fn)
        end
        Connections = {}
        Cleanups = {}
        for k in pairs(Generations) do
            Generations[k] = nil
        end
    end

    Handle.Unload = cleanup
    if getgenv then getgenv().CannonballFrameworkCleanup = cleanup end
    _G.CannonballFrameworkCleanup = cleanup

    local function setLoop(name, intervalFn, fn)
        Generations[name] = (Generations[name] or 0) + 1
        local gen = Generations[name]
        task.spawn(function()
            while Generations[name] == gen do
                local ok, err = pcall(fn)
                if not ok then
                    warn("Loop error", name, err)
                end
                local delay = intervalFn()
                if delay > 0 then
                    task.wait(delay)
                else
                    task.wait()
                end
            end
        end)
    end

    local function resolvePath(path)
        local parts = {}
        for part in string.gmatch(path, "[^%.]+") do
            table.insert(parts, part)
        end
        local ok, current = pcall(function()
            return game:GetService(parts[1])
        end)
        if not ok or not current then return nil end
        for i = 2, #parts do
            current = current:FindFirstChild(parts[i])
            if not current then return nil end
        end
        return current
    end

    local function fire(remote, ...)
        if not remote then return false, "Remote missing" end
        local args = table.pack(...)
        return pcall(function()
            if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
                remote:FireServer(table.unpack(args, 1, args.n))
                return true
            elseif remote:IsA("RemoteFunction") then
                return remote:InvokeServer(table.unpack(args, 1, args.n))
            end
            return false
        end)
    end

    local function getCharacter()
        local char = LocalPlayer.Character
        if char and char.Parent then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if hum and root then
                return char, hum, root
            end
        end
        return nil, nil, nil
    end

    local Remotes = {}
    for key, schema in pairs(RemoteSchema) do
        local resolved = resolvePath(schema.Path)
        if resolved then
            Remotes[key] = resolved
        end
    end

    local RemoteGate = {}
    local LastRemoteFire = {}
    local WarnedRemote = {}

    function RemoteGate.Fire(name, ...)
        local schema = RemoteSchema[name]
        if not schema or not Remotes[name] then
            if not WarnedRemote[name] then
                WarnedRemote[name] = true
                Gui:Notify("Remote missing: " .. tostring(name))
            end
            return false
        end
        local now = tick()
        local last = LastRemoteFire[name] or 0
        if now - last < schema.MinInterval then
            task.wait(schema.MinInterval - (now - last))
        end
        LastRemoteFire[name] = tick()
        return fire(Remotes[name], ...)
    end

    local ActionSequencer = { Queue = {} }
    local Cooldowns = {}

    local function enqueueAction(owner, priority, runFn, cooldown)
        if FarmState.CurrentAction == owner then return end
        if tick() < (Cooldowns[owner] or 0) then return end
        for _, job in ipairs(ActionSequencer.Queue) do
            if job.owner == owner then return end
        end
        table.insert(ActionSequencer.Queue, {
            owner = owner,
            priority = priority,
            run = runFn,
            cooldown = cooldown or 0
        })
        table.sort(ActionSequencer.Queue, function(a, b)
            return a.priority > b.priority
        end)
    end

    local function getPlot()
        local district = workspace:FindFirstChild("GrassDistrict")
        local plots = district and district:FindFirstChild("Plots")
        if not plots then return nil end
        return plots:FindFirstChild(tostring(LocalPlayer:GetAttribute("PlotIndex") or 3))
    end

    local function getPos(inst)
        if not inst then return nil end
        if inst:IsA("BasePart") then
            return inst.Position
        elseif inst:IsA("Model") then
            return inst:GetPivot().Position
        elseif inst:IsA("Attachment") then
            return inst.WorldPosition
        end
        return nil
    end

    local function moveTo(position, timeout)
        local _, hum = getCharacter()
        if not hum then return false end
        local reached = false
        local conn = hum.MoveToFinished:Connect(function()
            reached = true
        end)
        hum:MoveTo(position)
        local start = tick()
        while not reached and tick() - start < (timeout or 5) do
            task.wait(0.1)
        end
        conn:Disconnect()
        return reached
    end

    local function moveToSpot(spotName)
        local plot = getPlot()
        local pos = plot and getPos(plot:FindFirstChild(spotName))
        if pos then
            moveTo(pos, 6)
        end
    end

    local function firePrompt()
        local plot = getPlot()
        local anchor = plot and plot:FindFirstChild("CannonAnchor")
        local prompt = anchor and anchor:FindFirstChild("Fire", true)
        if prompt and prompt:IsA("ProximityPrompt") then
            prompt:InputHoldBegin()
            task.wait(math.max(0.2, prompt.HoldDuration + 0.1))
            prompt:InputHoldEnd()
        end
    end

    local function stationTarget()
        local f = FarmState.Flags
        if f.AutoScoop or f.AutoFire then
            return "Scoop"
        elseif f.AutoTrain or f.AutoUpgradeForge then
            return "Forge"
        end
        return nil
    end

    FarmState.Selections.TargetEgg = "Forest"
    do
        local ok, saved = pcall(function() return Gui:GetFlag("cb_egg_select") end)
        if ok and type(saved) == "string" then
            FarmState.Selections.TargetEgg = saved
        end
    end

    local MainTab = Window:CreateTab({ Name = "Main" })
    Handle.Tab = MainTab
    Handle.Tabs[1] = MainTab

    MainTab:CreateSection("Status")
    local _, _, _, statusCtrl = MainTab:CreateParagraph({
        Title = "Automation Status",
        Content = "Idle",
        NoTranslate = true
    })

    local StatsTab = Window:CreateTab({ Name = "Statistics" })
    Handle.Tabs[2] = StatsTab

    StatsTab:CreateSection("Live Data")
    local _, _, _, statsCtrl = StatsTab:CreateParagraph({
        Title = "Leaderstats",
        Content = "No data",
        NoTranslate = true
    })
    local _, _, _, attrCtrl = StatsTab:CreateParagraph({
        Title = "Player Attributes",
        Content = "No data",
        NoTranslate = true
    })

    local AutoFarmTab = Window:CreateTab({ Name = "Auto Farm" })
    Handle.Tabs[3] = AutoFarmTab

    local childToggles = {}
    local function bindFlag(flagName)
        return function(state)
            FarmState.Flags[flagName] = state and true or false
        end
    end

    AutoFarmTab:CreateSection("Automation")

    local masterToggle = AutoFarmTab:CreateToggle({
        Name = "Auto Progress",
        Description = "Master toggle for all automation features",
        Flag = "cb_master",
        CurrentValue = false,
        Callback = function(state)
            for _, toggle in ipairs(childToggles) do
                toggle.Set(state)
            end
        end
    })

    table.insert(childToggles, AutoFarmTab:CreateToggle({
        Name = "Auto Scoop",
        Description = "Automatically moves to scoop spot and gathers powder",
        Flag = "cb_scoop",
        CurrentValue = false,
        Callback = bindFlag("AutoScoop")
    }))

    table.insert(childToggles, AutoFarmTab:CreateToggle({
        Name = "Auto Fire",
        Description = "Automatically fires the cannon when enough powder is gathered",
        Flag = "cb_fire",
        CurrentValue = false,
        Callback = bindFlag("AutoFire")
    }))

    table.insert(childToggles, AutoFarmTab:CreateToggle({
        Name = "Auto Train",
        Description = "Automatically moves to forge spot for training",
        Flag = "cb_train",
        CurrentValue = false,
        Callback = bindFlag("AutoTrain")
    }))

    table.insert(childToggles, AutoFarmTab:CreateToggle({
        Name = "Auto Upgrade Forge",
        Description = "Automatically upgrades the forge when at the forge spot",
        Flag = "cb_forge",
        CurrentValue = false,
        Callback = bindFlag("AutoUpgradeForge")
    }))

    local ShopTab = Window:CreateTab({ Name = "Shop & Eggs" })
    Handle.Tabs[4] = ShopTab

    ShopTab:CreateSection("Egg Hatching")

    table.insert(childToggles, ShopTab:CreateToggle({
        Name = "Auto Hatch",
        Description = "Automatically hatches the selected egg",
        Flag = "cb_hatch",
        CurrentValue = false,
        Callback = bindFlag("AutoHatch")
    }))

    ShopTab:CreateDropdown({
        Name = "Target Egg",
        Description = "Select which egg to hatch",
        Options = GameData.Eggs,
        CurrentOption = FarmState.Selections.TargetEgg,
        MultipleOptions = false,
        Flag = "cb_egg_select",
        Callback = function(option)
            if type(option) == "string" then
                FarmState.Selections.TargetEgg = option
            end
        end
    })

    ShopTab:CreateSlider({
        Name = "Hatch Amount",
        Description = "Number of eggs to hatch at once",
        Range = { 1, 100 },
        Increment = 1,
        CurrentValue = 1,
        Suffix = " eggs",
        Flag = "cb_hatch_amt",
        Callback = function(value)
            FarmState.Numbers.HatchAmount = value
        end
    })

    table.insert(childToggles, ShopTab:CreateToggle({
        Name = "Auto Claim Daily",
        Description = "Automatically claims the daily reward",
        Flag = "cb_daily",
        CurrentValue = false,
        Callback = bindFlag("AutoClaimDaily")
    }))

    local UtilsTab = Window:CreateTab({ Name = "Utils" })
    Handle.Tabs[5] = UtilsTab

    UtilsTab:CreateSection("Controls")
    UtilsTab:CreateButton({
        Name = "Stop All Automation",
        Description = "Disables all automation features and clears queues",
        Interact = "Stop All",
        Callback = function()
            masterToggle.Set(false)
            for k in pairs(FarmState.Flags) do
                FarmState.Flags[k] = false
            end
            ActionSequencer.Queue = {}
            Gui:Notify("All automation stopped")
        end
    })

    setLoop("ActionSequencer", function() return 0.1 end, function()
        local job = table.remove(ActionSequencer.Queue, 1)
        if not job then return end
        FarmState.CurrentAction = job.owner
        local ok, err = pcall(job.run)
        if not ok then
            Gui:Notify("Action failed: " .. tostring(err))
        end
        Cooldowns[job.owner] = tick() + job.cooldown
        FarmState.CurrentAction = "None"
        task.wait(1)
    end)

    setLoop("FarmOrchestrator", function() return 0.2 end, function()
        local flags = FarmState.Flags
        local station = LocalPlayer:GetAttribute("Station")
        local target = stationTarget()

        if target and station ~= target then
            enqueueAction("MoveTo" .. target, 10, function()
                moveToSpot(target .. "Spot")
            end, 2)
        end

        if flags.AutoFire and station == "Scoop" and (LocalPlayer:GetAttribute("Powder") or 0) >= 5 then
            enqueueAction("FireCannon", 20, function()
                RemoteGate.Fire("Shot", "IntroFinished")
                task.wait(0.5)
                firePrompt()
            end, 1)
        end

        if flags.AutoUpgradeForge and station == "Forge" then
            enqueueAction("UpgradeForge", 15, function()
                local level = LocalPlayer:GetAttribute("ForgeLevel") or 0
                RemoteGate.Fire("Shot", "UpgradeForge", level)
                task.wait(1)
            end, 3)
        end

        if flags.AutoHatch and FarmState.Selections.TargetEgg then
            enqueueAction("HatchEgg", 5, function()
                local egg = FarmState.Selections.TargetEgg
                local amount = FarmState.Numbers.HatchAmount or 1
                RemoteGate.Fire("Shot", "HatchEgg", egg, amount)
                task.wait(2)
                RemoteGate.Fire("Shot", "FinishHatch", amount)
                task.wait(1)
            end, 0)
        end

        if flags.AutoClaimDaily then
            enqueueAction("ClaimDaily", 30, function()
                local day = LocalPlayer:GetAttribute("DailyDay") or 0
                if day > 0 then
                    RemoteGate.Fire("Shot", "ClaimDaily", day)
                    task.wait(1)
                end
            end, 60)
        end
    end)

    local lastLeaderstats, lastAttributes, lastStatus = nil, nil, nil

    setLoop("StatisticsRefresh", function() return 0.5 end, function()
        local lsLines = {}
        local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            for _, child in ipairs(leaderstats:GetChildren()) do
                local ok, value = pcall(function() return tostring(child.Value) end)
                if ok then
                    table.insert(lsLines, child.Name .. ": " .. value)
                end
            end
        end
        table.sort(lsLines)
        local lsContent = #lsLines > 0 and table.concat(lsLines, "\n") or "No data"
        if lsContent ~= lastLeaderstats then
            lastLeaderstats = lsContent
            statsCtrl:SetContent(lsContent)
        end

        local attrLines = {}
        for k, v in pairs(LocalPlayer:GetAttributes()) do
            table.insert(attrLines, k .. ": " .. tostring(v))
        end
        table.sort(attrLines)
        local attrContent = #attrLines > 0 and table.concat(attrLines, "\n") or "No data"
        if attrContent ~= lastAttributes then
            lastAttributes = attrContent
            attrCtrl:SetContent(attrContent)
        end

        local statusContent = string.format(
            "Action: %s\nQueue: %d\nStation: %s\nPowder: %s",
            FarmState.CurrentAction,
            #ActionSequencer.Queue,
            tostring(LocalPlayer:GetAttribute("Station") or "None"),
            tostring(LocalPlayer:GetAttribute("Powder") or 0)
        )
        if statusContent ~= lastStatus then
            lastStatus = statusContent
            statusCtrl:SetContent(statusContent)
        end
    end)

    local foundCount = 0
    local missingNames = {}
    for name in pairs(RemoteSchema) do
        if Remotes[name] then
            foundCount = foundCount + 1
        else
            table.insert(missingNames, name)
        end
    end

    task.delay(2, function()
        if #missingNames > 0 then
            Gui:Notify("Startup Check: " .. foundCount .. " remotes found, " .. #missingNames .. " missing (" .. table.concat(missingNames, ", ") .. ")")
        else
            Gui:Notify("Startup Check: All " .. foundCount .. " remotes verified and ready.")
        end
    end)

    return Handle
end

return Framework