local Framework = {}
function Framework.AddScript(Window, Gui)
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local LocalPlayer = Players.LocalPlayer

    local Handle = { Tabs = {}, Tab = nil, Unload = function() end }
    local Cleanups = {}
    local Connections = {}
    local Generations = {}

    local function onCleanup(fn)
        table.insert(Cleanups, fn)
    end

    local function track(conn)
        table.insert(Connections, conn)
        return conn
    end

    if getgenv and getgenv().CannonballFrameworkCleanup then
        getgenv().CannonballFrameworkCleanup()
    end
    if _G.CannonballFrameworkCleanup then
        _G.CannonballFrameworkCleanup()
    end

    local function cleanup()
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

    local FarmState = {
        Flags = {},
        Selections = {},
        Numbers = {},
        AnimSkip = {},
        StatusText = "Idle",
        CurrentAction = "None"
    }

    local GameData = {
        Eggs = {
            "Forest", "Blossom", "Crystal", "Magma", "Galaxy", "Singularity",
            "Golden", "Rainbow", "Royal", "Tempest", "Solar", "Nebula",
            "Phantom", "Celestial", "Astral", "Supernova", "Christmas"
        },
        Pets = {
            "Crab", "Fox", "Kraken", "Chicken", "Cat", "Bunny", "Unicorn",
            "Sheep", "Penguin", "RedPanda", "Turtle", "Panda", "ArcticWolf",
            "GrizzlyBear", "Bull", "Raptor", "Rhino", "Mammoth", "Kitsune",
            "Pegasus", "Stingray", "Bronto", "StormGriffin", "Wyvern",
            "CrystalPhoenix", "CrystalWyvern", "StarbornPhoenix", "RuneGolem",
            "Leviathan", "Hydra", "GalacticTitan", "ObsidianGolem", "NovaGuardian"
        },
        Balls = {
            "Iron", "Copper", "Striped", "Spiky", "Emerald", "Magma", "Frost",
            "Galaxy", "Solar", "Prism", "VineBall", "SporeBall", "DoubloonBall",
            "PearlBall", "RoyalBall", "CogBall", "CloudBall", "CometBall",
            "NebulaBall", "CelestialBall"
        },
        Cannons = {
            "Basic", "Silver", "Gold", "Blaze", "Plasma", "Galactic", "Divine",
            "Cookie", "Clockbreaker", "Stormbell", "RoyalFlush", "UFO",
            "EventHorizon", "Phoenix", "Prism", "VoidFracture"
        },
        CannonCraft = {
            Applied = 0,
            Balance = 0,
            Skin = "Silver",
            Cost = 50,
            World = 1
        }
    }

    local RemoteSchema = {
        Shot = {
            Path = "ReplicatedStorage.CannonballPower.Shot",
            Kind = "RemoteEvent",
            Params = { { name = "action", type = "string" }, { name = "arg1", type = "any" }, { name = "arg2", type = "any" }, { name = "arg3", type = "any" } },
            MinInterval = 0.1,
            Status = "verified"
        },
        PetTemplateRequest = {
            Path = "ReplicatedStorage.CannonballPower.PetTemplateRequest",
            Kind = "RemoteFunction",
            Params = { { name = "petIds", type = "table" } },
            MinInterval = 0.5,
            Status = "verified"
        }
    }

    local function resolve(root, ...)
        local current = root
        for _, name in ipairs({ ... }) do
            if not current then return nil end
            current = current:FindFirstChild(name)
        end
        return current
    end

    local function fire(remote, ...)
        if not remote then return false, "Remote missing" end
        local ok, res = pcall(function()
            if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
                remote:FireServer(...)
                return true
            elseif remote:IsA("RemoteFunction") then
                return remote:InvokeServer(...)
            end
            return false, "Invalid remote type"
        end)
        return ok, res
    end

    local function getCharacter()
        local char = LocalPlayer.Character
        if char and char.Parent and char:FindFirstChild("Humanoid") and char:FindFirstChild("HumanoidRootPart") then
            return char, char.Humanoid, char.HumanoidRootPart
        end
        return nil, nil, nil
    end

    local function setLoop(name, isActive, intervalFn, fn)
        Generations[name] = (Generations[name] or 0) + 1
        local gen = Generations[name]
        task.spawn(function()
            while isActive() and Generations[name] == gen do
                local ok, err = pcall(fn)
                if not ok and err then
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

    local Remotes = {}
    for key, schema in pairs(RemoteSchema) do
        local parts = {}
        for part in string.gmatch(schema.Path, "[^%.]+") do
            table.insert(parts, part)
        end
        local resolved = resolve(game, unpack(parts))
        if resolved then
            Remotes[key] = resolved
        end
    end

    local RemoteGate = {}
    local LastRemoteFire = {}
    function RemoteGate.Fire(name, ...)
        local schema = RemoteSchema[name]
        if not schema or not Remotes[name] then
            Gui:Notify("Unverified: needs more data")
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

    local ActionSequencer = {
        Queue = {},
        Running = false
    }

    local function enqueueAction(owner, priority, runFn)
        for i, job in ipairs(ActionSequencer.Queue) do
            if job.owner == owner then
                return
            end
        end
        table.insert(ActionSequencer.Queue, { owner = owner, priority = priority, run = runFn })
        table.sort(ActionSequencer.Queue, function(a, b)
            return a.priority > b.priority
        end)
    end

    setLoop("ActionSequencer", function() return true end, function() return 0.1 end, function()
        if #ActionSequencer.Queue == 0 then
            ActionSequencer.Running = false
            task.wait(0.1)
            return
        end
        ActionSequencer.Running = true
        local job = table.remove(ActionSequencer.Queue, 1)
        FarmState.CurrentAction = job.owner
        local ok, err = pcall(job.run)
        if not ok then
            Gui:Notify("Action failed: " .. tostring(err))
        end
        FarmState.CurrentAction = "None"
        task.wait(1)
    end)

    local FarmOrchestrator = {}
    setLoop("FarmOrchestrator", function() return true end, function() return 0.2 end, function()
        if FarmState.Flags.AutoScoop and LocalPlayer:GetAttribute("Station") ~= "Scoop" then
            enqueueAction("MoveToScoop", 10, function()
                local char, hum, root = getCharacter()
                if not root then return end
                local plots = workspace:FindFirstChild("GrassDistrict") and workspace.GrassDistrict:FindFirstChild("Plots")
                if plots then
                    local plot = plots:FindFirstChild(tostring(LocalPlayer:GetAttribute("PlotIndex") or 3))
                    if plot then
                        local scoopSpot = plot:FindFirstChild("ScoopSpot")
                        if scoopSpot then
                            hum:MoveTo(scoopSpot.Position)
                            local reached = false
                            local conn = hum.MoveToFinished:Connect(function() reached = true end)
                            track(conn)
                            local start = tick()
                            while not reached and tick() - start < 5 do
                                task.wait(0.1)
                            end
                        end
                    end
                end
            end)
        end

        if FarmState.Flags.AutoFire and LocalPlayer:GetAttribute("Station") == "Scoop" and (LocalPlayer:GetAttribute("Powder") or 0) >= 5 then
            enqueueAction("FireCannon", 20, function()
                RemoteGate.Fire("Shot", "IntroFinished")
                task.wait(0.5)
                local prompt = workspace:FindFirstChild("GrassDistrict") and workspace.GrassDistrict.Plots:FindFirstChild(tostring(LocalPlayer:GetAttribute("PlotIndex") or 3))
                if prompt then
                    local firePrompt = prompt:FindFirstChild("CannonAnchor") and prompt.CannonAnchor:FindFirstChild("Fire")
                    if firePrompt and firePrompt:IsA("ProximityPrompt") then
                        firePrompt:InputHoldBegin()
                        task.wait(0.2)
                        firePrompt:InputHoldEnd()
                    end
                end
            end)
        end

        if FarmState.Flags.AutoTrain and LocalPlayer:GetAttribute("Station") ~= "Forge" then
            enqueueAction("MoveToForge", 10, function()
                local char, hum, root = getCharacter()
                if not root then return end
                local plots = workspace:FindFirstChild("GrassDistrict") and workspace.GrassDistrict:FindFirstChild("Plots")
                if plots then
                    local plot = plots:FindFirstChild(tostring(LocalPlayer:GetAttribute("PlotIndex") or 3))
                    if plot then
                        local forgeSpot = plot:FindFirstChild("ForgeSpot")
                        if forgeSpot then
                            hum:MoveTo(forgeSpot.Position)
                            local reached = false
                            local conn = hum.MoveToFinished:Connect(function() reached = true end)
                            track(conn)
                            local start = tick()
                            while not reached and tick() - start < 5 do
                                task.wait(0.1)
                            end
                        end
                    end
                end
            end)
        end

        if FarmState.Flags.AutoUpgradeForge and LocalPlayer:GetAttribute("Station") == "Forge" then
            enqueueAction("UpgradeForge", 15, function()
                local level = LocalPlayer:GetAttribute("ForgeLevel") or 0
                RemoteGate.Fire("Shot", "UpgradeForge", level)
                task.wait(1)
            end)
        end

        if FarmState.Flags.AutoHatch and FarmState.Selections.TargetEgg then
            enqueueAction("HatchEgg", 25, function()
                local egg = FarmState.Selections.TargetEgg
                local amount = FarmState.Numbers.HatchAmount or 1
                RemoteGate.Fire("Shot", "HatchEgg", egg, amount)
                task.wait(2)
                RemoteGate.Fire("Shot", "FinishHatch", amount)
                task.wait(1)
            end)
        end

        if FarmState.Flags.AutoClaimDaily then
            enqueueAction("ClaimDaily", 30, function()
                local day = LocalPlayer:GetAttribute("DailyDay") or 0
                if day > 0 then
                    RemoteGate.Fire("Shot", "ClaimDaily", day)
                    task.wait(1)
                end
            end)
        end
    end)

    local StatsDirty = false
    local LeaderstatsData = {}
    local AttributesData = {}

    local function updateStats()
        local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
        if leaderstats then
            local newStats = {}
            for _, child in ipairs(leaderstats:GetChildren()) do
                newStats[child.Name] = tostring(child.Value)
            end
            local changed = false
            for k, v in pairs(newStats) do
                if LeaderstatsData[k] ~= v then
                    changed = true
                end
            end
            if changed then
                LeaderstatsData = newStats
                StatsDirty = true
            end
        end

        local newAttrs = {}
        for k, v in pairs(LocalPlayer:GetAttributes()) do
            newAttrs[k] = tostring(v)
        end
        local attrChanged = false
        for k, v in pairs(newAttrs) do
            if AttributesData[k] ~= v then
                attrChanged = true
            end
        end
        if attrChanged then
            AttributesData = newAttrs
            StatsDirty = true
        end
    end

    track(LocalPlayer.AttributeChanged:Connect(function()
        StatsDirty = true
    end))

    local leaderstats = LocalPlayer:WaitForChild("leaderstats", 5)
    if leaderstats then
        track(leaderstats.ChildAdded:Connect(function() StatsDirty = true end))
        track(leaderstats.ChildRemoved:Connect(function() StatsDirty = true end))
        for _, child in ipairs(leaderstats:GetChildren()) do
            track(child.Changed:Connect(function() StatsDirty = true end))
        end
    else
        track(LocalPlayer.ChildAdded:Connect(function(child)
            if child.Name == "leaderstats" then
                track(child.ChildAdded:Connect(function() StatsDirty = true end))
                track(child.ChildRemoved:Connect(function() StatsDirty = true end))
                for _, c in ipairs(child:GetChildren()) do
                    track(c.Changed:Connect(function() StatsDirty = true end))
                end
                StatsDirty = true
            end
        end))
    end

    setLoop("StatisticsRefresh", function() return true end, function() return 0.5 end, function()
        if StatsDirty then
            StatsDirty = false
            local lsLines = {}
            for k, v in pairs(LeaderstatsData) do
                table.insert(lsLines, k .. ": " .. v)
            end
            table.sort(lsLines)
            local lsContent = #lsLines > 0 and table.concat(lsLines, "\n") or "No data"

            local attrLines = {}
            for k, v in pairs(AttributesData) do
                table.insert(attrLines, k .. ": " .. v)
            end
            table.sort(attrLines)
            local attrContent = #attrLines > 0 and table.concat(attrLines, "\n") or "No data"

            if StatsController then
                StatsController.SetContent("Leaderstats", lsContent)
                StatsController.SetContent("Player Attributes", attrContent)
            end
        end
    end)

    local MainTab = Window:CreateTab("Main", "rbxassetid://0")
    Handle.Tab = MainTab
    Handle.Tabs[1] = MainTab

    local StatsTab = Window:CreateTab("Statistics", "rbxassetid://0")
    Handle.Tabs[2] = StatsTab

    local StatsSection = StatsTab:CreateSection("Live Data")
    local statsFrame, statsTitle, statsContent, statsCtrl = StatsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
    local attrFrame, attrTitle, attrContent, attrCtrl = StatsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
    StatsController = {
        SetContent = function(title, content)
            if title == "Leaderstats" then
                statsCtrl.SetContent(content)
            elseif title == "Player Attributes" then
                attrCtrl.SetContent(content)
            end
        end
    }

    local AutoFarmTab = Window:CreateTab("Auto Farm", "rbxassetid://0")
    Handle.Tabs[3] = AutoFarmTab

    local afSection = AutoFarmTab:CreateSection("Automation")
    local masterToggle = afSection:CreateToggle({
        Name = "Auto Progress",
        Description = "Master toggle for all automation features",
        Flag = "cb_master",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoScoop = state
            FarmState.Flags.AutoFire = state
            FarmState.Flags.AutoTrain = state
            FarmState.Flags.AutoUpgradeForge = state
            FarmState.Flags.AutoHatch = state
            FarmState.Flags.AutoClaimDaily = state
        end
    })

    afSection:CreateToggle({
        Name = "Auto Scoop",
        Description = "Automatically moves to scoop spot and gathers powder",
        Flag = "cb_scoop",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoScoop = state
        end
    })

    afSection:CreateToggle({
        Name = "Auto Fire",
        Description = "Automatically fires the cannon when enough powder is gathered",
        Flag = "cb_fire",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoFire = state
        end
    })

    afSection:CreateToggle({
        Name = "Auto Train",
        Description = "Automatically moves to forge spot for training",
        Flag = "cb_train",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoTrain = state
        end
    })

    afSection:CreateToggle({
        Name = "Auto Upgrade Forge",
        Description = "Automatically upgrades the forge when at the forge spot",
        Flag = "cb_forge",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoUpgradeForge = state
        end
    })

    local ShopTab = Window:CreateTab("Shop & Eggs", "rbxassetid://0")
    Handle.Tabs[4] = ShopTab

    local shopSection = ShopTab:CreateSection("Egg Hatching")
    shopSection:CreateToggle({
        Name = "Auto Hatch",
        Description = "Automatically hatches the selected egg",
        Flag = "cb_hatch",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoHatch = state
        end
    })

    shopSection:CreateDropdown({
        Name = "Target Egg",
        Description = "Select which egg to hatch",
        Options = GameData.Eggs,
        CurrentOption = "Forest",
        MultipleOptions = false,
        Flag = "cb_egg_select",
        Callback = function(option)
            FarmState.Selections.TargetEgg = option
        end
    })

    shopSection:CreateSlider({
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

    shopSection:CreateToggle({
        Name = "Auto Claim Daily",
        Description = "Automatically claims the daily reward",
        Flag = "cb_daily",
        CurrentValue = false,
        Callback = function(state)
            FarmState.Flags.AutoClaimDaily = state
        end
    })

    local UtilsTab = Window:CreateTab("Utils", "rbxassetid://0")
    Handle.Tabs[5] = UtilsTab

    local utilsSection = UtilsTab:CreateSection("Controls")
    utilsSection:CreateButton({
        Name = "Stop All Automation",
        Description = "Disables all automation features and clears queues",
        Interact = "Stop All",
        Callback = function()
            masterToggle.Set(false)
            FarmState.Flags.AutoScoop = false
            FarmState.Flags.AutoFire = false
            FarmState.Flags.AutoTrain = false
            FarmState.Flags.AutoUpgradeForge = false
            FarmState.Flags.AutoHatch = false
            FarmState.Flags.AutoClaimDaily = false
            ActionSequencer.Queue = {}
            for k in pairs(Generations) do
                Generations[k] = Generations[k] + 1
            end
            Gui:Notify("All automation stopped")
        end
    })

    local foundCount = 0
    local missingCount = 0
    local missingNames = {}
    for name, schema in pairs(RemoteSchema) do
        if Remotes[name] then
            foundCount = foundCount + 1
        else
            missingCount = missingCount + 1
            if #missingNames < 3 then
                table.insert(missingNames, name)
            end
        end
    end

    task.delay(2, function()
        if missingCount > 0 then
            Gui:Notify("Startup Check: " .. foundCount .. " remotes found, " .. missingCount .. " missing (" .. table.concat(missingNames, ", ") .. ")")
        else
            Gui:Notify("Startup Check: All " .. foundCount .. " remotes verified and ready.")
        end
    end)

    return Handle
end
return Framework