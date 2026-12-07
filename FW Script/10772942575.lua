-- +1 Jutsu Evolution
local NarutoSimFarm = {}
local initialized = false

function NarutoSimFarm.AddScript(Window, Gui)
    if initialized then
        Gui:Notify({ Title = "Error", Content = "Module already loaded", Duration = 3 })
        return { Tabs = {}, Unload = function() end }
    end
    initialized = true

    local Players = game:GetService("Players")
    local RS = game:GetService("ReplicatedStorage")
    local WS = game:GetService("Workspace")
    local VU = game:GetService("VirtualUser")
    local LP = Players.LocalPlayer

    local Remotes = RS:WaitForChild("Remotes")
    local Events = Remotes:WaitForChild("Events")

    local ClickRemote = Events:WaitForChild("ClickRemote")
    local FreeAutoClickState = Events:WaitForChild("FreeAutoClickState")
    local DashRemote = Events:WaitForChild("Dash")
    
    local TaijutsuRemote = RS:WaitForChild("Taijutsu"):WaitForChild("Remote")
    local JutsuRemote = RS:WaitForChild("JutsuRemote")
    local AuraRemote = RS:FindFirstChild("AuraRemote")
    
    local AuraConfig = require(RS:WaitForChild("AuraConfig"))

    local generation = {}
    local connections = {}
    local state = {
        ready = false,
        loopDelay = 0.2,
        autoFreeClick = false,
        autoClick = false,
        autoTaijutsu = false,
        autoChidori = false,
        autoChase = false,
        autoBuyAura = false,
        chidoriName = "Chidori"
    }

    local function setLoop(name, active, interval, fn)
        generation[name] = (generation[name] or 0) + 1
        if not active then return end
        local mine = generation[name]
        task.spawn(function()
            while generation[name] == mine do
                local ok, err = pcall(fn, function() return generation[name] == mine end)
                if not ok then warn("[" .. name .. "] " .. tostring(err)) end
                task.wait(interval)
            end
        end)
    end

    local function getChar()
        local c = LP.Character
        if not c then return nil end
        local h = c:FindFirstChildOfClass("Humanoid")
        local r = c:FindFirstChild("HumanoidRootPart")
        if not h or not r or h.Health <= 0 then return nil end
        return c, h, r
    end

    local function getNearestEnemy(maxDist)
        maxDist = maxDist or 500
        local _, _, hrp = getChar()
        if not hrp then return nil end
        local folder = WS:FindFirstChild("Enemies")
        if not folder then return nil end
        local best, bestD = nil, maxDist
        for _, m in ipairs(folder:GetChildren()) do
            local ehrp = m:FindFirstChild("HumanoidRootPart")
            local ehum = m:FindFirstChildOfClass("Humanoid")
            if ehrp and ehum and ehum.Health > 0 then
                local d = (ehrp.Position - hrp.Position).Magnitude
                if d < bestD then 
                    bestD = d 
                    best = m 
                end
            end
        end
        return best, bestD
    end

    local function vec(v) 
        return v.X, v.Y, v.Z 
    end

    local function startFreeClick(on)
        if on then
            pcall(FreeAutoClickState.FireServer, FreeAutoClickState, true)
        else
            pcall(FreeAutoClickState.FireServer, FreeAutoClickState, false)
        end
    end

    local function runFreeClickLoop(alive)
        startFreeClick(true)
        while alive() do
            pcall(ClickRemote.FireServer, ClickRemote)
            task.wait(state.loopDelay)
        end
        startFreeClick(false)
    end

    local function runClickLoop(alive)
        while alive() do
            pcall(ClickRemote.FireServer, ClickRemote)
            task.wait(state.loopDelay)
        end
    end

    local function runTaijutsuLoop(alive)
        for n = 1, 5 do
            if not alive() then return end
            pcall(TaijutsuRemote.FireServer, TaijutsuRemote, "Hit", n)
            task.wait(state.loopDelay)
        end
        if alive() then
            pcall(TaijutsuRemote.FireServer, TaijutsuRemote, "Skill")
        end
    end

    local function runChidoriLoop(alive)
        local enemy, dist = getNearestEnemy(80)
        if not enemy then return end
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if not ehrp then return end
        local look = ehrp.CFrame.LookVector
        local px, py, pz = vec(ehrp.Position)
        local lx, ly, lz = vec(look)

        pcall(JutsuRemote.FireServer, JutsuRemote, "Charge", state.chidoriName)
        task.wait(0.1)
        if not alive() then return end
        pcall(JutsuRemote.FireServer, JutsuRemote, "Lunge", state.chidoriName)
        task.wait(0.1)
        if not alive() then return end
        pcall(JutsuRemote.FireServer, JutsuRemote, "Hit", state.chidoriName, enemy, px, py, pz, lx, ly, lz)
        task.wait(0.1)
        if not alive() then return end
        pcall(JutsuRemote.FireServer, JutsuRemote, "Strike", state.chidoriName)
        task.wait(0.15)
        pcall(JutsuRemote.FireServer, JutsuRemote, "Hit", state.chidoriName)
    end

    local function runChaseLoop(alive)
        local _, _, hrp = getChar()
        if not hrp then return end
        local enemy = getNearestEnemy(500)
        if not enemy then return end
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if not ehrp then return end
        local dir = (ehrp.Position - hrp.Position)
        if dir.Magnitude < 3 then return end
        local u = dir.Unit
        if alive() then
            pcall(DashRemote.FireServer, DashRemote, u.X, 0, u.Z)
        end
    end

    local function runBuyAuraLoop(alive)
        if not AuraRemote then return end
        local ownedRoot = LP:FindFirstChild("AuraOwned")
        local wins = 0
        local ls = LP:FindFirstChild("leaderstats")
        local stat = ls and ls:FindFirstChild(AuraConfig.Currency.Name)
        if stat then wins = tonumber(stat.Value) or 0 end
        if wins <= 0 then return end

        for _, name in ipairs(AuraConfig.Order) do
            if not alive() then return end
            local def = AuraConfig.Auras[name]
            if def and not def.Robux and not def.BossShopItem then
                local already = ownedRoot and ownedRoot:FindFirstChild(name)
                if not (already and already.Value) and wins >= def.Price then
                    pcall(AuraRemote.InvokeServer, AuraRemote, "Buy", name)
                    task.wait(0.25)
                    return
                end
            end
        end
    end

    local FarmTab = Window:CreateTab("Auto Farm", 4483362458)
    local SkipTab = Window:CreateTab("Skip/Bypass", 4483362458)
    local UtilsTab = Window:CreateTab("Utils", 4483362458)

    FarmTab:CreateSection({ Name = "Combat", Description = "Automated attacks" })
    
    FarmTab:CreateToggle({
        Name = "Auto Taijutsu",
        Description = "Cycles Hit 1-5 + Skill",
        Flag = "NS_AutoTaijutsu",
        CurrentValue = false,
        Callback = function(v)
            if not state.ready then return end
            state.autoTaijutsu = v
            if v then
                setLoop("Taijutsu", true, 0.05, function(alive)
                    runTaijutsuLoop(alive)
                end)
            else
                setLoop("Taijutsu", false, 0, function() end)
            end
        end
    })

    FarmTab:CreateToggle({
        Name = "Auto Chidori",
        Description = "Charge->Lunge->Hit->Strike nearest enemy",
        Flag = "NS_AutoChidori",
        CurrentValue = false,
        Callback = function(v)
            if not state.ready then return end
            state.autoChidori = v
            if v then
                setLoop("Chidori", true, 0.05, function(alive)
                    runChidoriLoop(alive)
                end)
            else
                setLoop("Chidori", false, 0, function() end)
            end
        end
    })

    FarmTab:CreateToggle({
        Name = "Auto Chase",
        Description = "Dash toward nearest enemy",
        Flag = "NS_AutoChase",
        CurrentValue = false,
        Callback = function(v)
            if not state.ready then return end
            state.autoChase = v
            if v then
                setLoop("Chase", true, 0.15, function(alive)
                    runChaseLoop(alive)
                end)
            else
                setLoop("Chase", false, 0, function() end)
            end
        end
    })

    FarmTab:CreateSection({ Name = "Economy", Description = "Resource management" })

    FarmTab:CreateToggle({
        Name = "Auto Buy Cheapest Aura",
        Description = "Buys cheapest affordable non-Robux aura",
        Flag = "NS_AutoBuyAura",
        CurrentValue = false,
        Callback = function(v)
            if not state.ready then return end
            state.autoBuyAura = v
            if v then
                setLoop("BuyAura", true, 1.0, function(alive)
                    runBuyAuraLoop(alive)
                end)
            else
                setLoop("BuyAura", false, 0, function() end)
            end
        end
    })

    FarmTab:CreateSlider({
        Name = "Loop Delay",
        Description = "Seconds x0.1 between cycles",
        Range = {1, 30},
        Increment = 1,
        CurrentValue = 2,
        Suffix = "x0.1s",
        Flag = "NS_LoopDelay",
        Callback = function(v)
            state.loopDelay = v * 0.1
        end
    })

    SkipTab:CreateSection({ Name = "Shortcuts", Description = "Client-side bypasses" })

    SkipTab:CreateToggle({
        Name = "Free Auto Click",
        Description = "Toggles FreeAutoClickState(true) then spams ClickRemote",
        Flag = "NS_FreeClick",
        CurrentValue = false,
        Callback = function(v)
            if not state.ready then return end
            state.autoFreeClick = v
            if v then
                setLoop("FreeClick", true, 0.05, function(alive)
                    runFreeClickLoop(alive)
                end)
            else
                setLoop("FreeClick", false, 0, function() end)
                startFreeClick(false)
            end
        end
    })

    SkipTab:CreateToggle({
        Name = "Direct Click Spam",
        Description = "ClickRemote without FreeAutoClickState",
        Flag = "NS_DirectClick",
        CurrentValue = false,
        Callback = function(v)
            if not state.ready then return end
            state.autoClick = v
            if v then
                setLoop("DirectClick", true, 0.05, function(alive)
                    runClickLoop(alive)
                end)
            else
                setLoop("DirectClick", false, 0, function() end)
            end
        end
    })

    SkipTab:CreateInput({
        Name = "Chidori Name",
        PlaceholderText = "Chidori",
        CurrentValue = "Chidori",
        Flag = "NS_ChidoriName",
        Callback = function(t) 
            state.chidoriName = t 
        end
    })

    SkipTab:CreateButton({
        Name = "One-shot Chidori",
        Description = "Fires the full combo once at nearest enemy",
        Interact = "Cast",
        Callback = function()
            pcall(runChidoriLoop, function() return true end)
        end
    })

    UtilsTab:CreateSection({ Name = "Info", Description = "Debug tools" })

    local _, _, _, info = UtilsTab:CreateParagraph({
        Title = "Status",
        Content = "Idle",
    })

    UtilsTab:CreateButton({
        Name = "Print Debug Info",
        Interact = "Print",
        Callback = function()
            local c, h, r = getChar()
            local wins = "?"
            local ls = LP:FindFirstChild("leaderstats")
            if ls then
                local w = ls:FindFirstChild(AuraConfig.Currency.Name)
                if w then wins = tostring(w.Value) end
            end
            local enemy, dist = getNearestEnemy(1e4)
            print("=== DEBUG ===")
            print("char:", c and c.Name or "nil", "hp:", h and h.Health)
            print("wins:", wins)
            print("nearest enemy:", enemy and enemy:GetFullName() or "none", "dist:", dist)
            if AuraConfig.BestOwnedMultiplier then
                print("best owned mult:", AuraConfig.BestOwnedMultiplier(LP))
            end
            for _, name in ipairs(AuraConfig.Order) do
                local def = AuraConfig.Auras[name]
                if def and not def.Robux then
                    local ownedStr = "false"
                    if AuraConfig.Owns then
                        ownedStr = tostring(AuraConfig.Owns(LP, name))
                    end
                    print(("  %-20s price=%-12s mult=%s owned=%s"):format(name, tostring(def.Price), tostring(def.Multiplier), ownedStr))
                end
            end
            info:SetContent("printed")
        end
    })

    UtilsTab:CreateToggle({
        Name = "Anti-AFK",
        Flag = "NS_AntiAFK",
        CurrentValue = true,
        Callback = function() end
    })

    local idleConn = LP.Idled:Connect(function()
        pcall(VU.Button2Down, VU, Vector2.new(0,0), WS.CurrentCamera.CFrame)
        task.wait(1)
        pcall(VU.Button2Up, VU, Vector2.new(0,0), WS.CurrentCamera.CFrame)
    end)
    table.insert(connections, idleConn)

    task.spawn(function()
        task.wait(1)
        state.ready = true
    end)

    return {
        Tabs = { Farm = FarmTab, Skip = SkipTab, Utils = UtilsTab },
        Unload = function()
            initialized = false
            for name in pairs(generation) do
                generation[name] = (generation[name] or 0) + 1
            end
            for _, c in ipairs(connections) do
                pcall(function() c:Disconnect() end)
            end
            table.clear(connections)
            startFreeClick(false)
        end
    }
end

return NarutoSimFarm
