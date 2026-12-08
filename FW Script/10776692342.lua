local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local PathfindingService = game:GetService("PathfindingService")
    local CollectionService = game:GetService("CollectionService")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer

    local state = {
        unloaded = false,
        master = false,
        autoShoot = false,
        killAll = false,
        autoEquipBest = false,
        autoSync = false,
        autoUpgrade = false,
        autoBuyGun = false,
        autoWatch = false,
        antiAfk = false,
        sprint = false,
        clickDestination = false,
        showMarker = true,
        usePathfinding = false,
        movementMethod = "Teleport",
        tweenSpeed = 60,
        arrivalDistance = 4,
        moveTimeout = 12,
        shootDelay = 0.5,
        attackRange = 4000,
        equipDelay = 10,
        upgradeDelay = 5,
        buyDelay = 5,
        watchDelay = 5,
        walkSpeed = 16,
        targetStage = nil,
        minRarity = nil,
        selectedGun = nil,
        selectedPet = nil,
        selectedDestination = nil,
        watchStages = {[1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = false},
        statsDirty = true,
        herdDirty = true,
        lastError = "",
        lastShot = "None",
        shotCount = 0,
        lastDestination = "None",
        notified = {},
        throttled = {},
        petCount = -1,
        stageState = "Idle"
    }

    local GameData = {}

    GameData.Icons = {
        Rare = 128584465702592,
        Egg = 124821147382403,
        Sun = 94260249228013,
        Gun = 99966732800049,
        Mystery = 117018306403903
    }

    GameData.WorkspacePaths = {
        Stages = "Stages", HerdView = "HerdView", Farms = "Farms", AfkStations = "AfkStations",
        Shared = "Shared", Remotes = "Remotes"
    }

    GameData.Attributes = {
        Player = {HeldPet = "HeldPet", HeldEgg = "HeldEgg", GunId = "GunId", ScopePoints = "ScopePoints",
            AfkTargetLevel = "AfkTargetLevel", AfkTraining = "AfkTraining"},
        Instance = {HerdId = "HerdId", Area = "Area"}
    }

    GameData.Tags = {GunShopPad = "GunShopPad"}

    GameData.AfkStation = {
        LevelAttribute = "AfkTargetLevel",
        PointsAttribute = "ScopePoints",
        Levels = {
            {Name = "Wood", Points = 1, Price = 1},
            {Name = "Straw", Points = 2, Price = 1500},
            {Name = "Stone", Points = 5, Price = 5000},
            {Name = "Cactus", Points = 10, Price = 15000},
            {Name = "Knight", Points = 15, Price = 60000},
            {Name = "Pirate", Points = 25, Price = 250000},
            {Name = "Gold", Points = 50, Price = 1000000},
            {Name = "Candy", Points = 100}
        }
    }

    GameData.Farm = {
        Prices = {[2] = 20000, [3] = 40000000, [4] = 50000000000, [5] = 30000000000000, [6] = 1e16}
    }

    GameData.GunShop = {StartGun = 1, Guns = {{1, "Sidekick", "Common", 0}}}

    GameData.EggActions = {
        Hold = "Hold", HoldPet = "HoldPet", HoldEgg = "HoldEgg", Sync = "Sync",
        PlacePet = "PlacePet", EquipBest = "EquipBest", Sell = "Sell"
    }

    GameData.RarityRefs = {
        TiersField = "TIERS",
        ObservedTiers = {"Common", "Secret", "Ancient", "Divine", "Infinite", "Mystery", "V2", "Humanoid"}
    }

    GameData.RarityOrder = {}

    GameData.AnimalEntries = {
        {name = "Chick", tier = "Common"}, {name = "Bunny", tier = "Common"}, {name = "Pig", tier = "Common"},
        {name = "IceShark", tier = "Infinite"}, {name = "FrostGiantKing", tier = "Mystery"},
        {name = "TripodWalker", tier = "Ancient"}, {name = "AlienOverlord", tier = "Divine"},
        {name = "MoonMoth", tier = "Divine"}, {name = "Gorilla", tier = "Secret"},
        {name = "MushroomMan", tier = "Humanoid"}, {name = "DemonKing", tier = "V2"},
        {name = "HoardDragon", tier = "V2"}
    }

    GameData.ObservedStages = {1, 2, 3, 4, 5, 6}

    GameData.ProgressionChain = {
        {Action = "Shoot", Priority = 10, Remote = "HerdShoot"},
        {Action = "EquipBest", Priority = 20, Remote = "EggAction"},
        {Action = "UpgradeTarget", Priority = 30, Remote = "AfkUpgrade"},
        {Action = "BuyGun", Priority = 40, Remote = "GunShopBuy"}
    }

    GameData.Inferred = {
        StageClearRule = "Not defined in the provided files",
        StageAdvanceMethod = "Not defined in the provided files"
    }

    GameData.Runtime = {}

    local RemoteSchema = {
        HerdSpawn = {minInterval = 0.1}, HerdWatch = {minInterval = 1}, HerdList = {minInterval = 0.1},
        HerdKill = {minInterval = 0.1}, ShotFx = {minInterval = 0.1}, HerdShoot = {minInterval = 0.1},
        EggAction = {minInterval = 0.25}, EggState = {minInterval = 0.1}, EggResult = {minInterval = 0.1},
        AfkUpgrade = {minInterval = 0.5}, AfkBoost = {minInterval = 0.5}, AfkLeave = {minInterval = 0.5},
        GunShopBuy = {minInterval = 0.5}, AnalyticsSignal = {minInterval = 6}, OfferSignal = {minInterval = 6},
        ShopHatch = {minInterval = 0.1}, SetMusicVolume = {minInterval = 1.5}, SetSfxVolume = {minInterval = 1.5},
        ScopeUse = {minInterval = 0.1}, EventRsvpAsk = {minInterval = 0.1}, EventClaim = {minInterval = 0.1},
        SnowGlobeHit = {minInterval = 0.1}, SnowGlobeReward = {minInterval = 0.1}, SpawnAnnounce = {minInterval = 0.1}
    }

    local rt = {
        connections = {},
        statConnections = {},
        herdConnections = {},
        loopGeneration = {},
        loopActive = {},
        lastFire = {},
        buttonDebounce = {},
        movementQueue = {},
        characterRequests = {},
        herdCache = {},
        herdInfo = {},
        remotes = {},
        destinations = {},
        automations = {},
        jobCounter = 0,
        schedulerEpoch = 0
    }

    local ui = {}

    local function resolve(root, ...)
        local current = root
        for index = 1, select("#", ...) do
            if typeof(current) ~= "Instance" then return nil end
            current = current:FindFirstChild((select(index, ...)))
        end
        return current
    end

    local function fire(remote, ...)
        if typeof(remote) ~= "Instance" then return false end
        local className = remote.ClassName
        if className == "RemoteEvent" or className == "UnreliableRemoteEvent" then
            return pcall(remote.FireServer, remote, ...)
        elseif className == "RemoteFunction" then
            return pcall(remote.InvokeServer, remote, ...)
        end
        return false
    end

    local function track(connection)
        if connection then table.insert(rt.connections, connection) end
        return connection
    end

    local function notifyOnce(key, title, content)
        if state.notified[key] then return end
        state.notified[key] = true
        Gui:Notify({Title = title, Content = content, Duration = 6})
    end

    local function notifyThrottled(key, title, content, gap)
        local now = os.clock()
        if state.throttled[key] and now - state.throttled[key] < (gap or 3) then return end
        state.throttled[key] = now
        Gui:Notify({Title = title, Content = content, Duration = 4})
    end

    local function unverifiedNotify(subject)
        Gui:Notify({Title = "Unverified", Content = "Unverified: needs more data (" .. subject .. ")", Duration = 5})
    end

    local function setText(controller, text)
        if type(controller) == "table" and type(controller.SetContent) == "function" then
            controller:SetContent(text)
        end
    end

    local function optionText(option)
        if type(option) == "table" then return (next(option)) end
        return option
    end

    local function comma(text)
        local formatted = tostring(text)
        local count
        while true do
            formatted, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
            if count == 0 then break end
        end
        return formatted
    end

    local function displayValue(value)
        local valueType = typeof(value)
        if valueType == "number" then
            if value == math.floor(value) and math.abs(value) < 1e15 then
                return comma(tostring(math.floor(value)))
            end
            return tostring(value)
        elseif valueType == "string" or valueType == "boolean" then
            return tostring(value)
        elseif valueType == "table" then
            return "table"
        elseif valueType == "Instance" then
            return "Instance"
        end
        return valueType
    end

    local function getCharacter()
        local character = LocalPlayer.Character
        if not character or not character.Parent then return nil, nil, nil end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart or not rootPart:IsA("BasePart") or humanoid.Health <= 0 then
            return nil, nil, nil
        end
        return character, humanoid, rootPart
    end

    local function canFire(key)
        local schema = RemoteSchema[key]
        local interval = schema and schema.minInterval or 0.1
        local now = os.clock()
        if rt.lastFire[key] and now - rt.lastFire[key] < interval then return false end
        rt.lastFire[key] = now
        return true
    end

    local function debounce(key, gap, fn)
        local now = os.clock()
        if rt.buttonDebounce[key] and now - rt.buttonDebounce[key] < gap then return end
        rt.buttonDebounce[key] = now
        fn()
    end

    local function setLoop(name, isActive, intervalFn, fn)
        rt.loopGeneration[name] = (rt.loopGeneration[name] or 0) + 1
        local generation = rt.loopGeneration[name]
        rt.loopActive[name] = isActive and true or false
        if not isActive then return end
        task.spawn(function()
            while rt.loopGeneration[name] == generation and not state.unloaded do
                local delay = 0.2
                local okDelay, value = pcall(intervalFn)
                if okDelay and type(value) == "number" and value == value then
                    delay = math.clamp(value, 0.05, 60)
                end
                local okBody, err = pcall(fn)
                if not okBody then state.lastError = tostring(err) end
                task.wait(delay + math.random() * 0.03)
            end
        end)
    end

    local function updateLoop(name, active, intervalFn, fn)
        if rt.loopActive[name] == active then return end
        setLoop(name, active, intervalFn, fn)
    end

    local function loadModule(root, ...)
        local module = resolve(root, ...)
        if not module or not module:IsA("ModuleScript") then return nil end
        local ok, result = pcall(require, module)
        if ok and type(result) == "table" then return result end
        return nil
    end

    local function loadRuntimeModules()
        local runtime = GameData.Runtime
        runtime.ScopeReach = loadModule(ReplicatedStorage, "Shared", "ScopeReach")
        runtime.GunShop = loadModule(ReplicatedStorage, "Shared", "GunShop")
        runtime.AfkStation = loadModule(ReplicatedStorage, "Shared", "AfkStation")
        runtime.Farm = loadModule(ReplicatedStorage, "Shared", "Farm")
        runtime.GunVisuals = loadModule(ReplicatedStorage, "Shared", "GunVisuals")
        runtime.CreatureIndex = loadModule(ReplicatedStorage, "Shared", "Creatures", "Data", "Index")
        runtime.ClientInventory = loadModule(LocalPlayer, "PlayerScripts", "Client", "Inventory")

        local visuals = runtime.GunVisuals
        local tiers = visuals and visuals[GameData.RarityRefs.TiersField]
        if type(tiers) ~= "table" then return end
        local arrayOrder = {}
        for _, value in ipairs(tiers) do
            if type(value) == "string" then table.insert(arrayOrder, value) end
        end
        if #arrayOrder > 1 then
            GameData.RarityOrder = arrayOrder
            return
        end
        local ranked = {}
        for key, value in pairs(tiers) do
            if type(key) == "string" and type(value) == "number" then
                table.insert(ranked, {name = key, rank = value})
            end
        end
        if #ranked > 1 then
            table.sort(ranked, function(a, b) return a.rank < b.rank end)
            for _, entry in ipairs(ranked) do table.insert(GameData.RarityOrder, entry.name) end
        end
    end

    loadRuntimeModules()

    local function rarityOptions()
        local options = {"None"}
        local source = #GameData.RarityOrder > 0 and GameData.RarityOrder or GameData.RarityRefs.ObservedTiers
        for _, name in ipairs(source) do table.insert(options, name) end
        return options
    end

    local function tierIndex(name)
        for index, value in ipairs(GameData.RarityOrder) do
            if value == name then return index end
        end
        return nil
    end

    local function animalTier(animalName)
        local list = GameData.Runtime.CreatureIndex
        if type(list) == "table" then
            for _, entry in ipairs(list) do
                if type(entry) == "table" and entry.name == animalName and type(entry.tier) == "string" then
                    return entry.tier
                end
            end
        end
        for _, entry in ipairs(GameData.AnimalEntries) do
            if entry.name == animalName then return entry.tier end
        end
        return nil
    end

    local function passesRarity(animalName)
        if not state.minRarity then return true end
        local minimum = tierIndex(state.minRarity)
        if not minimum then return false end
        local tier = animalTier(animalName)
        if not tier then return false end
        local index = tierIndex(tier)
        if not index then return false end
        return index >= minimum
    end

    local function missingRemote(key)
        notifyOnce("missing_" .. key, "Remote missing", key .. " was not found in ReplicatedStorage.Remotes.")
    end

    local function resolveRemotes()
        local folder = resolve(ReplicatedStorage, GameData.WorkspacePaths.Remotes)
        local found, missing = 0, {}
        for key in pairs(RemoteSchema) do
            local remote = folder and folder:FindFirstChild(key) or nil
            rt.remotes[key] = remote
            if remote then
                found = found + 1
            else
                table.insert(missing, key)
            end
        end
        table.sort(missing)
        local named = {}
        for index = 1, math.min(3, #missing) do table.insert(named, missing[index]) end
        local text = tostring(found) .. " remotes found, " .. tostring(#missing) .. " missing."
        if #named > 0 then text = text .. " Missing: " .. table.concat(named, ", ") end
        Gui:Notify({Title = "Remote check", Content = text, Duration = 8})
    end

    resolveRemotes()

    local function disconnectList(list)
        for _, connection in ipairs(list) do pcall(function() connection:Disconnect() end) end
        table.clear(list)
    end

    local function attachStatListeners()
        disconnectList(rt.statConnections)
        local folder = rt.leaderstats
        if not folder then return end
        local function watchValue(child)
            if child:IsA("ValueBase") then
                table.insert(rt.statConnections, child.Changed:Connect(function() state.statsDirty = true end))
            end
        end
        table.insert(rt.statConnections, folder.ChildAdded:Connect(function(child)
            state.statsDirty = true
            watchValue(child)
        end))
        table.insert(rt.statConnections, folder.ChildRemoved:Connect(function() state.statsDirty = true end))
        for _, child in ipairs(folder:GetChildren()) do watchValue(child) end
    end

    local function refreshLeaderstats()
        local folder = LocalPlayer:FindFirstChild("leaderstats")
        if folder ~= rt.leaderstats then
            rt.leaderstats = folder
            attachStatListeners()
            state.statsDirty = true
        end
    end

    rt.leaderstats = LocalPlayer:WaitForChild("leaderstats", 5)
    attachStatListeners()
    track(LocalPlayer.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then refreshLeaderstats() end
    end))
    track(LocalPlayer.AttributeChanged:Connect(function() state.statsDirty = true end))

    local function readCash()
        if rt.leaderstats then
            local stat = rt.leaderstats:FindFirstChild("Cash")
            if stat and stat:IsA("ValueBase") and type(stat.Value) == "number" then return stat.Value end
        end
        local attribute = LocalPlayer:GetAttribute("Cash")
        if type(attribute) == "number" then return attribute end
        return nil
    end

    local function sortedLines(entries)
        table.sort(entries, function(a, b) return a.name < b.name end)
        local lines = {}
        for _, entry in ipairs(entries) do table.insert(lines, entry.text) end
        return #lines > 0 and table.concat(lines, "\n") or "No data"
    end

    local function rebuildStatistics()
        refreshLeaderstats()
        local statLines = {}
        if rt.leaderstats then
            for _, child in ipairs(rt.leaderstats:GetChildren()) do
                local value = child:IsA("ValueBase") and child.Value or child
                table.insert(statLines, {name = child.Name, text = child.Name .. ": " .. displayValue(value)})
            end
        end
        setText(ui.stats, sortedLines(statLines))

        local attributeLines = {}
        local ok, attributes = pcall(function() return LocalPlayer:GetAttributes() end)
        if ok and type(attributes) == "table" then
            for name, value in pairs(attributes) do
                table.insert(attributeLines, {name = name, text = name .. ": " .. displayValue(value)})
            end
        end
        setText(ui.attributes, sortedLines(attributeLines))
    end

    local function rebuildHerd()
        rt.herdCache = {}
        if not rt.herdFolder then return end
        for _, model in ipairs(rt.herdFolder:GetChildren()) do
            if model:IsA("Model") then
                local id = model:GetAttribute(GameData.Attributes.Instance.HerdId)
                if type(id) == "number" then rt.herdCache[id] = model end
            end
        end
    end

    local function attachHerdFolder()
        local folder = Workspace:FindFirstChild(GameData.WorkspacePaths.HerdView)
        if folder == rt.herdFolder then return end
        disconnectList(rt.herdConnections)
        rt.herdFolder = folder
        rebuildHerd()
        if folder then
            table.insert(rt.herdConnections, folder.ChildAdded:Connect(function() state.herdDirty = true end))
            table.insert(rt.herdConnections, folder.ChildRemoved:Connect(function() state.herdDirty = true end))
        end
    end

    track(Workspace.ChildAdded:Connect(function(child)
        if child.Name == GameData.WorkspacePaths.HerdView then attachHerdFolder() end
    end))
    attachHerdFolder()

    if rt.remotes.HerdSpawn then
        track(rt.remotes.HerdSpawn.OnClientEvent:Connect(function(info)
            if type(info) ~= "table" or type(info.Id) ~= "number" then return end
            rt.herdInfo[info.Id] = info
            state.herdDirty = true
        end))
    end

    local function herdCount()
        local count = 0
        for _, model in pairs(rt.herdCache) do
            if model.Parent then count = count + 1 end
        end
        return count
    end

    local function inReach(position)
        local module = GameData.Runtime.ScopeReach
        if not module or type(module.canShoot) ~= "function" then
            notifyOnce("scopereach", "Range check unavailable", "Shared.ScopeReach could not be loaded, shooting is paused.")
            return false
        end
        local ok, result = pcall(module.canShoot, LocalPlayer, position.Z)
        if not ok then return false end
        return result == true
    end

    local function pickTarget(stageFilter)
        local character, _, rootPart = getCharacter()
        if not character then return nil end
        local best, bestDistance = nil, nil
        for id, model in pairs(rt.herdCache) do
            if model.Parent then
                local info = rt.herdInfo[id]
                local stageOk = stageFilter == nil or (type(info) == "table" and info.Stage == stageFilter)
                if stageOk and passesRarity(model.Name) then
                    local ok, pivot = pcall(function() return model:GetPivot() end)
                    if ok and typeof(pivot) == "CFrame" then
                        local distance = (pivot.Position - rootPart.Position).Magnitude
                        if distance <= state.attackRange and inReach(pivot.Position) then
                            if not bestDistance or distance < bestDistance then
                                best = {id = id, name = model.Name, position = pivot.Position}
                                bestDistance = distance
                            end
                        end
                    end
                end
            end
        end
        return best
    end

    local function shootOnce(stageFilter)
        local remote = rt.remotes.HerdShoot
        if not remote then
            missingRemote("HerdShoot")
            return false
        end
        local target = pickTarget(stageFilter)
        if not target then
            state.stageState = "Idle"
            return false
        end
        if not canFire("HerdShoot") then return false end
        local ok = fire(remote, target.id, true)
        state.lastShot = target.name .. " #" .. tostring(target.id)
        state.shotCount = state.shotCount + 1
        state.stageState = "Attacking"
        if not ok then state.lastError = "HerdShoot call failed" end
        return ok
    end

    local function eggAction(action, argument)
        local remote = rt.remotes.EggAction
        if not remote then
            missingRemote("EggAction")
            return false
        end
        if not canFire("EggAction") then return false end
        if argument == nil then return fire(remote, action) end
        return fire(remote, action, argument)
    end

    local function afkLevels()
        local module = GameData.Runtime.AfkStation
        if module and type(module.Levels) == "table" then return module.Levels end
        return GameData.AfkStation.Levels
    end

    local function afkLevel()
        local module = GameData.Runtime.AfkStation
        if module and type(module.level) == "function" then
            local ok, value = pcall(module.level, LocalPlayer)
            if ok and type(value) == "number" then return math.floor(value) end
        end
        local attribute = LocalPlayer:GetAttribute(GameData.AfkStation.LevelAttribute)
        if type(attribute) == "number" then return math.clamp(math.floor(attribute), 0, #afkLevels()) end
        return 0
    end

    local function runUpgrade()
        local remote = rt.remotes.AfkUpgrade
        if not remote then
            missingRemote("AfkUpgrade")
            return
        end
        local nextLevel = afkLevels()[afkLevel() + 1]
        if type(nextLevel) ~= "table" or type(nextLevel.Price) ~= "number" then return end
        local cash = readCash()
        if not cash or cash < nextLevel.Price then return end
        if not canFire("AfkUpgrade") then return end
        fire(remote)
    end

    local function gunEntry(gunId)
        local module = GameData.Runtime.GunShop
        if module and type(module.ById) == "table" and type(module.ById[gunId]) == "table" then
            return module.ById[gunId]
        end
        if module and type(module.Guns) == "table" then
            for _, row in ipairs(module.Guns) do
                if type(row) == "table" and row[1] == gunId then return row end
            end
        end
        for _, row in ipairs(GameData.GunShop.Guns) do
            if row[1] == gunId then return row end
        end
        return nil
    end

    local function gunPrice(gunId)
        local module = GameData.Runtime.GunShop
        if module and type(module.price) == "function" then
            local ok, value = pcall(module.price, gunId)
            if ok and type(value) == "number" then return value end
        end
        local entry = gunEntry(gunId)
        if type(entry) == "table" and type(entry.Price) == "number" then return entry.Price end
        return nil
    end

    local function currentGun()
        local attribute = LocalPlayer:GetAttribute(GameData.Attributes.Player.GunId)
        if type(attribute) == "number" then return math.floor(attribute) end
        return GameData.GunShop.StartGun
    end

    local function runBuyGun()
        local remote = rt.remotes.GunShopBuy
        if not remote then
            missingRemote("GunShopBuy")
            return
        end
        local nextId = currentGun() + 1
        if not gunEntry(nextId) then return end
        local price = gunPrice(nextId)
        local cash = readCash()
        if not price or not cash or cash < price then return end
        if not canFire("GunShopBuy") then return end
        fire(remote, nextId)
    end

    local function watchList()
        local list = {}
        for _, stage in ipairs(GameData.ObservedStages) do
            if state.watchStages[stage] then table.insert(list, stage) end
        end
        return list
    end

    local function runWatch()
        local remote = rt.remotes.HerdWatch
        if not remote then
            missingRemote("HerdWatch")
            return
        end
        local list = watchList()
        if #list == 0 then return end
        if not canFire("HerdWatch") then return end
        fire(remote, list)
    end

    local function runAntiAfk()
        local ok = pcall(function()
            local virtualUser = game:GetService("VirtualUser")
            virtualUser:CaptureController()
            virtualUser:ClickButton2(Vector2.new())
        end)
        if not ok then
            notifyOnce("virtualuser", "Anti AFK unavailable", "VirtualUser is not available in this executor.")
        end
    end

    local function stopMovement()
        if rt.activeTween then
            pcall(function() rt.activeTween:Cancel() end)
            pcall(function() rt.activeTween:Destroy() end)
            rt.activeTween = nil
        end
        local _, humanoid, rootPart = getCharacter()
        if humanoid and rootPart then pcall(function() humanoid:MoveTo(rootPart.Position) end) end
    end

    local function tweenTo(position, deadline, isCancelled)
        local character, _, rootPart = getCharacter()
        if not character then return false end
        if rt.activeTween then
            pcall(function() rt.activeTween:Cancel() end)
            pcall(function() rt.activeTween:Destroy() end)
            rt.activeTween = nil
        end
        local distance = (rootPart.Position - position).Magnitude
        local duration = math.clamp(distance / math.max(1, state.tweenSpeed), 0.05, 30)
        local info = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
        local ok, tween = pcall(function()
            return TweenService:Create(rootPart, info, {CFrame = CFrame.new(position)})
        end)
        if not ok or not tween then return false end
        rt.activeTween = tween
        tween:Play()
        while true do
            if state.unloaded or isCancelled() then
                stopMovement()
                return false
            end
            local liveCharacter, _, liveRoot = getCharacter()
            if not liveCharacter or liveRoot ~= rootPart then
                stopMovement()
                return false
            end
            if (liveRoot.Position - position).Magnitude <= state.arrivalDistance then break end
            if tween.PlaybackState ~= Enum.PlaybackState.Playing then break end
            if os.clock() > deadline then
                stopMovement()
                return false
            end
            task.wait(0.05)
        end
        if rt.activeTween == tween then
            pcall(function() tween:Cancel() end)
            pcall(function() tween:Destroy() end)
            rt.activeTween = nil
        end
        local finalCharacter, _, finalRoot = getCharacter()
        if not finalCharacter then return false end
        return (finalRoot.Position - position).Magnitude <= math.max(state.arrivalDistance, 3)
    end

    local function computeWaypoints(rootPart, position)
        if not state.usePathfinding then return nil end
        local ok, path = pcall(function()
            local created = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
            created:ComputeAsync(rootPart.Position, position)
            return created
        end)
        if not ok or not path or path.Status ~= Enum.PathStatus.Success then return nil end
        local okPoints, points = pcall(function() return path:GetWaypoints() end)
        if okPoints and type(points) == "table" and #points > 0 then return points end
        return nil
    end

    local function walkTo(position, deadline, isCancelled)
        local character, _, rootPart = getCharacter()
        if not character then return false end
        local waypoints = computeWaypoints(rootPart, position)
        local index = 1
        local lastIssue = 0
        while true do
            if state.unloaded or isCancelled() then
                stopMovement()
                return false
            end
            local liveCharacter, liveHumanoid, liveRoot = getCharacter()
            if not liveCharacter then return false end
            if (liveRoot.Position - position).Magnitude <= state.arrivalDistance then
                stopMovement()
                return true
            end
            if os.clock() > deadline then return false end
            local goal = position
            if waypoints then
                local waypoint = waypoints[index]
                if waypoint then
                    goal = waypoint.Position
                    if waypoint.Action == Enum.PathWaypointAction.Jump then liveHumanoid.Jump = true end
                    if (liveRoot.Position - goal).Magnitude <= math.max(3, state.arrivalDistance) then
                        index = index + 1
                    end
                end
            end
            if os.clock() - lastIssue >= 1.5 then
                lastIssue = os.clock()
                pcall(function() liveHumanoid:MoveTo(goal) end)
            end
            task.wait(0.1)
        end
    end

    local function moveTo(position, options)
        options = options or {}
        local deadline = options.deadline or (os.clock() + state.moveTimeout)
        local isCancelled = options.isCancelled or function() return state.unloaded end
        local method = options.method or state.movementMethod
        if not getCharacter() then return false end
        if method == "Teleport" then
            if isCancelled() then return false end
            local character, _, rootPart = getCharacter()
            if not character then return false end
            rootPart.CFrame = CFrame.new(position)
            task.wait(0.1)
            local liveCharacter, _, liveRoot = getCharacter()
            if not liveCharacter then return false end
            return (liveRoot.Position - position).Magnitude <= math.max(state.arrivalDistance, 3)
        elseif method == "Tween" then
            return tweenTo(position, deadline, isCancelled)
        end
        if walkTo(position, deadline, isCancelled) then return true end
        if isCancelled() or state.unloaded then return false end
        stopMovement()
        return tweenTo(position, os.clock() + 10, isCancelled)
    end

    local function hideMarker()
        if rt.markerPart then rt.markerPart.Transparency = 1 end
    end

    local function showMarker(position)
        if not state.showMarker then
            hideMarker()
            return
        end
        if not rt.markerPart then
            local part = Instance.new("Part")
            part.Name = "BulbDestination"
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.CanTouch = false
            part.Material = Enum.Material.Neon
            part.Shape = Enum.PartType.Ball
            part.Size = Vector3.new(1.5, 1.5, 1.5)
            part.Color = Color3.fromRGB(90, 200, 255)
            part.Parent = Workspace
            rt.markerPart = part
        end
        rt.markerPart.Position = position
        rt.markerPart.Transparency = 0
    end

    local function standOffset()
        local character, humanoid, rootPart = getCharacter()
        if not character then return 0 end
        return humanoid.HipHeight + rootPart.Size.Y * 0.5
    end

    local function submitJob(owner, priority, targetKey, run, timeout, preempt)
        if state.unloaded then return end
        for _, job in ipairs(rt.movementQueue) do
            if job.owner == owner and job.targetKey == targetKey then return end
        end
        if rt.currentJob and rt.currentJob.owner == owner and rt.currentJob.targetKey == targetKey then return end
        if owner == "ManualClick" then
            for index = #rt.movementQueue, 1, -1 do
                if rt.movementQueue[index].owner == "ManualClick" then table.remove(rt.movementQueue, index) end
            end
        end
        rt.jobCounter = rt.jobCounter + 1
        table.insert(rt.movementQueue, {
            owner = owner, priority = priority, targetKey = targetKey, run = run,
            timeout = timeout or 20, serial = rt.jobCounter, cancelled = false, requeued = false
        })
        if preempt and rt.currentJob and rt.currentJob.priority < priority then rt.currentJob.cancelled = true end
    end

    local function pickNextJob()
        local bestIndex, bestPriority, bestSerial = nil, nil, nil
        for index, job in ipairs(rt.movementQueue) do
            if not bestPriority or job.priority > bestPriority or (job.priority == bestPriority and job.serial < bestSerial) then
                bestIndex, bestPriority, bestSerial = index, job.priority, job.serial
            end
        end
        if not bestIndex then return nil end
        return table.remove(rt.movementQueue, bestIndex)
    end

    local function schedulerStep()
        if rt.currentJob then return end
        if #rt.movementQueue == 0 then
            if rt.originCFrame then
                local target = rt.originCFrame
                rt.originCFrame = nil
                moveTo(target.Position, {deadline = os.clock() + state.moveTimeout})
            end
            return
        end
        if not getCharacter() then return end
        local job = pickNextJob()
        if not job then return end
        local character, _, rootPart = getCharacter()
        if not character then
            table.insert(rt.movementQueue, job)
            return
        end
        if not rt.originCFrame and job.owner ~= "ManualClick" then rt.originCFrame = rootPart.CFrame end
        rt.currentJob = job
        local epoch = rt.schedulerEpoch
        local ok, result = pcall(job.run, {
            deadline = os.clock() + job.timeout,
            isCancelled = function()
                return job.cancelled or state.unloaded or rt.schedulerEpoch ~= epoch
            end
        })
        rt.currentJob = nil
        if rt.schedulerEpoch ~= epoch or state.unloaded then
            stopMovement()
            return
        end
        if job.cancelled and not job.requeued then
            job.requeued = true
            job.cancelled = false
            rt.jobCounter = rt.jobCounter + 1
            job.serial = rt.jobCounter
            table.insert(rt.movementQueue, job)
        end
        stopMovement()
        hideMarker()
        if not ok then state.lastError = tostring(result) end
    end

    local function characterStep()
        local _, humanoid = getCharacter()
        if not humanoid then return end
        local desired = nil
        for _, values in pairs(rt.characterRequests) do
            if type(values.WalkSpeed) == "number" and (not desired or values.WalkSpeed > desired) then
                desired = values.WalkSpeed
            end
        end
        if desired then
            if rt.originalWalkSpeed == nil then rt.originalWalkSpeed = humanoid.WalkSpeed end
            if humanoid.WalkSpeed ~= desired then humanoid.WalkSpeed = desired end
        elseif rt.originalWalkSpeed then
            if humanoid.WalkSpeed ~= rt.originalWalkSpeed then humanoid.WalkSpeed = rt.originalWalkSpeed end
            rt.originalWalkSpeed = nil
        end
    end

    local function applySprint()
        if state.sprint then
            rt.characterRequests.Sprint = {WalkSpeed = state.walkSpeed}
        else
            rt.characterRequests.Sprint = nil
        end
    end

    track(LocalPlayer.CharacterAdded:Connect(function()
        rt.originalWalkSpeed = nil
        rt.activeTween = nil
        state.statsDirty = true
        state.herdDirty = true
        state.stageState = "Idle"
    end))

    rt.automations = {
        {name = "AutoShoot", active = function() return state.autoShoot or state.master end,
            interval = function() return math.max(RemoteSchema.HerdShoot.minInterval, state.shootDelay) end,
            run = function() shootOnce(state.targetStage) end},
        {name = "KillAll", active = function() return state.killAll end,
            interval = function() return math.max(RemoteSchema.HerdShoot.minInterval, state.shootDelay) end,
            run = function() shootOnce(nil) end},
        {name = "AutoEquipBest", active = function() return state.autoEquipBest or state.master end,
            interval = function() return math.max(RemoteSchema.EggAction.minInterval, state.equipDelay) end,
            run = function() eggAction(GameData.EggActions.EquipBest) end},
        {name = "AutoSync", active = function() return state.autoSync end,
            interval = function() return 30 end,
            run = function() eggAction(GameData.EggActions.Sync) end},
        {name = "AutoUpgrade", active = function() return state.autoUpgrade or state.master end,
            interval = function() return math.max(RemoteSchema.AfkUpgrade.minInterval, state.upgradeDelay) end,
            run = runUpgrade},
        {name = "AutoBuyGun", active = function() return state.autoBuyGun or state.master end,
            interval = function() return math.max(RemoteSchema.GunShopBuy.minInterval, state.buyDelay) end,
            run = runBuyGun},
        {name = "AutoWatch", active = function() return state.autoWatch or state.master end,
            interval = function() return math.max(RemoteSchema.HerdWatch.minInterval, state.watchDelay) end,
            run = runWatch},
        {name = "AntiAfk", active = function() return state.antiAfk end,
            interval = function() return 60 end,
            run = runAntiAfk}
    }

    local function refreshAutomations()
        for _, def in ipairs(rt.automations) do
            updateLoop(def.name, def.active() and not state.unloaded, def.interval, def.run)
        end
    end

    local function inventoryState()
        local module = GameData.Runtime.ClientInventory
        if module and type(module.state) == "table" then return module.state end
        return nil
    end

    local function petOptions()
        local options = {}
        local inventory = inventoryState()
        if inventory and type(inventory.Pets) == "table" then
            for _, pet in ipairs(inventory.Pets) do
                if type(pet) == "table" and type(pet.Id) == "number" then
                    local label = tostring(pet.Id) .. " | " .. tostring(pet.Animal or "Unknown")
                    if pet.Mutation then label = label .. " | " .. tostring(pet.Mutation) end
                    table.insert(options, label)
                end
            end
        end
        if #options == 0 then table.insert(options, "No pets") end
        return options
    end

    local function gunOptions()
        local options = {}
        local module = GameData.Runtime.GunShop
        if module and type(module.Guns) == "table" then
            for _, row in ipairs(module.Guns) do
                if type(row) == "table" and type(row[1]) == "number" then
                    table.insert(options, tostring(row[1]) .. " | " .. tostring(row[2] or "Gun"))
                end
            end
        end
        if #options == 0 then
            for _, row in ipairs(GameData.GunShop.Guns) do
                table.insert(options, tostring(row[1]) .. " | " .. tostring(row[2]))
            end
        end
        if #options == 0 then table.insert(options, "No guns") end
        return options
    end

    local function buildDestinations()
        rt.destinations = {}
        local offset = Vector3.new(0, standOffset(), 0)
        local farm = GameData.Runtime.Farm
        if farm and type(farm.plotOf) == "function" then
            local ok, plot = pcall(farm.plotOf, LocalPlayer.UserId)
            if ok and typeof(plot) == "Instance" then
                local area = plot:GetAttribute(GameData.Attributes.Instance.Area)
                if typeof(area) == "CFrame" then
                    table.insert(rt.destinations, {name = "My Farm Plot", position = area.Position + offset})
                end
            end
        end
        for _, folderName in ipairs({GameData.WorkspacePaths.AfkStations, GameData.WorkspacePaths.Stages}) do
            local folder = Workspace:FindFirstChild(folderName)
            if folder then
                for _, child in ipairs(folder:GetChildren()) do
                    if child:IsA("Model") or child:IsA("BasePart") then
                        local ok, pivot = pcall(function() return child:GetPivot() end)
                        if ok and typeof(pivot) == "CFrame" then
                            table.insert(rt.destinations, {name = folderName .. " " .. child.Name, position = pivot.Position + offset})
                        end
                    end
                end
            end
        end
        local okTag, pads = pcall(function() return CollectionService:GetTagged(GameData.Tags.GunShopPad) end)
        if okTag and type(pads) == "table" then
            for _, pad in ipairs(pads) do
                if typeof(pad) == "Instance" and pad:IsA("BasePart") then
                    table.insert(rt.destinations, {name = "GunPad " .. pad.Name, position = pad.Position + offset})
                end
            end
        end
        table.sort(rt.destinations, function(a, b) return a.name < b.name end)
        local options = {}
        for _, entry in ipairs(rt.destinations) do table.insert(options, entry.name) end
        if #options == 0 then table.insert(options, "No destinations") end
        return options
    end

    local function destinationPosition(name)
        for _, entry in ipairs(rt.destinations) do
            if entry.name == name then return entry.position end
        end
        return nil
    end

    local function stageOptions()
        local options = {"All"}
        for _, stage in ipairs(GameData.ObservedStages) do table.insert(options, tostring(stage)) end
        return options
    end

    local function nextGoalText()
        local cash = readCash()
        local lines = {}
        table.insert(lines, "Cash: " .. (cash and comma(tostring(math.floor(cash))) or "No data"))
        local levels = afkLevels()
        local level = afkLevel()
        local nextLevel = levels[level + 1]
        if type(nextLevel) == "table" then
            table.insert(lines, "Next AFK target: " .. tostring(nextLevel.Name) .. " (level " .. tostring(level + 1) .. ")")
            if type(nextLevel.Price) == "number" then
                table.insert(lines, "Cost: " .. comma(tostring(nextLevel.Price)))
                if cash then
                    table.insert(lines, "Remaining: " .. comma(tostring(math.max(0, nextLevel.Price - math.floor(cash)))))
                end
            else
                table.insert(lines, "Cost: not present in provided files")
            end
        else
            table.insert(lines, "AFK target: highest listed level reached")
        end
        local nextGun = currentGun() + 1
        if gunEntry(nextGun) then
            local price = gunPrice(nextGun)
            table.insert(lines, "Next gun id: " .. tostring(nextGun))
            table.insert(lines, "Gun price: " .. (price and comma(tostring(price)) or "not present in provided files"))
            if price and cash then
                table.insert(lines, "Gun remaining: " .. comma(tostring(math.max(0, price - math.floor(cash)))))
            end
        else
            table.insert(lines, "Next gun id: not listed")
        end
        local farmLine = {}
        for index = 2, 6 do
            local price = GameData.Farm.Prices[index]
            if price then table.insert(farmLine, tostring(index) .. "=" .. comma(tostring(price))) end
        end
        table.insert(lines, "Farm plot prices: " .. table.concat(farmLine, ", "))
        table.insert(lines, "Rebirth: no rebirth remote or cost in provided files")
        return table.concat(lines, "\n")
    end

    local function countKeys(map)
        local count = 0
        for _ in pairs(map) do count = count + 1 end
        return count
    end

    local function statusHerd()
        setText(ui.herd, table.concat({
            "Herd models: " .. tostring(herdCount()),
            "Known spawns: " .. tostring(countKeys(rt.herdInfo)),
            "Target stage: " .. (state.targetStage and tostring(state.targetStage) or "All"),
            "Minimum rarity: " .. (state.minRarity or "None"),
            "Last shot: " .. state.lastShot,
            "Shots sent: " .. tostring(state.shotCount)
        }, "\n"))
    end

    local function statusInventory()
        local inventory = inventoryState()
        local petCount, equippedCount, maxEquipped = 0, 0, 0
        if inventory then
            if type(inventory.Pets) == "table" then petCount = countKeys(inventory.Pets) end
            if type(inventory.Equipped) == "table" then equippedCount = countKeys(inventory.Equipped) end
            if type(inventory.MaxEquipped) == "number" then maxEquipped = inventory.MaxEquipped end
        end
        setText(ui.inventory, table.concat({
            "Pets: " .. tostring(petCount),
            "Equipped: " .. tostring(equippedCount) .. " / " .. tostring(maxEquipped),
            "HeldPet: " .. displayValue(LocalPlayer:GetAttribute(GameData.Attributes.Player.HeldPet)),
            "HeldEgg: " .. displayValue(LocalPlayer:GetAttribute(GameData.Attributes.Player.HeldEgg)),
            "Selected pet: " .. (state.selectedPet or "None")
        }, "\n"))
        if ui.pet and petCount ~= state.petCount then
            state.petCount = petCount
            ui.pet:Refresh(petOptions(), true)
            local selected = optionText(ui.pet.State())
            state.selectedPet = selected
        end
    end

    local function statusAfk()
        local levels = afkLevels()
        local level = afkLevel()
        local nextLevel = levels[level + 1]
        setText(ui.afk, table.concat({
            "AfkTargetLevel: " .. tostring(level),
            "ScopePoints: " .. displayValue(LocalPlayer:GetAttribute(GameData.AfkStation.PointsAttribute)),
            "AfkTraining: " .. displayValue(LocalPlayer:GetAttribute(GameData.Attributes.Player.AfkTraining)),
            "Current target: " .. tostring(levels[level] and levels[level].Name or "None"),
            "Next target: " .. tostring(nextLevel and nextLevel.Name or "Max"),
            "Next price: " .. tostring(nextLevel and nextLevel.Price or "None")
        }, "\n"))
    end

    local function statusShop()
        local nextGun = currentGun() + 1
        local price = gunPrice(nextGun)
        local cash = readCash()
        setText(ui.shop, table.concat({
            "GunId: " .. tostring(currentGun()),
            "Next gun: " .. tostring(gunEntry(nextGun) and nextGun or "None"),
            "Next price: " .. (price and comma(tostring(price)) or "Not verified"),
            "Cash: " .. (cash and comma(tostring(math.floor(cash))) or "No data"),
            "Selected gun: " .. (state.selectedGun or "None")
        }, "\n"))
    end

    local function statusStage()
        local watched = {}
        for _, stage in ipairs(watchList()) do table.insert(watched, tostring(stage)) end
        setText(ui.stage, table.concat({
            "Watching stages: " .. (#watched > 0 and table.concat(watched, ", ") or "None"),
            "Herd alive: " .. tostring(herdCount()),
            "Current target: " .. state.lastShot,
            "State: " .. state.stageState,
            "Attack range: " .. tostring(state.attackRange),
            "Clear rule: " .. GameData.Inferred.StageClearRule,
            "Advance method: " .. GameData.Inferred.StageAdvanceMethod
        }, "\n"))
    end

    local function statusProgress()
        setText(ui.goal, nextGoalText())
        local chainLines = {}
        for _, step in ipairs(GameData.ProgressionChain) do
            table.insert(chainLines, tostring(step.Priority) .. ". " .. step.Action .. " via " .. step.Remote)
        end
        table.insert(chainLines, "Auto Progress: " .. tostring(state.master))
        setText(ui.chain, table.concat(chainLines, "\n"))
    end

    local function statusMovement()
        setText(ui.teleport, table.concat({
            "Method: " .. state.movementMethod,
            "Destination: " .. (state.selectedDestination or "None"),
            "Last move: " .. state.lastDestination,
            "Queued jobs: " .. tostring(#rt.movementQueue),
            "Running job: " .. tostring(rt.currentJob and rt.currentJob.owner or "None")
        }, "\n"))
    end

    local function statusFramework()
        local activeNames = {}
        for name, active in pairs(rt.loopActive) do
            if active then table.insert(activeNames, name) end
        end
        table.sort(activeNames)
        setText(ui.framework, table.concat({
            "Active loops: " .. (#activeNames > 0 and table.concat(activeNames, ", ") or "None"),
            "Rarity order: " .. (#GameData.RarityOrder > 0 and table.concat(GameData.RarityOrder, " < ") or "Not resolved"),
            "Cash source: " .. (readCash() and "found" or "not found"),
            "Last error: " .. (state.lastError ~= "" and state.lastError or "None")
        }, "\n"))
    end

    local function refreshStatus()
        statusHerd()
        statusInventory()
        statusAfk()
        statusShop()
        statusStage()
        statusProgress()
        statusMovement()
        statusFramework()
    end

    local function startInfrastructure()
        setLoop("StatisticsRefresh", true, function() return 0.6 end, function()
            if not state.statsDirty then return end
            state.statsDirty = false
            rebuildStatistics()
        end)
        setLoop("StatusRefresh", true, function() return 1 end, refreshStatus)
        setLoop("MovementScheduler", true, function() return 0.1 end, schedulerStep)
        setLoop("CharacterController", true, function() return 0.5 end, characterStep)
        setLoop("HerdCache", true, function() return 1 end, function()
            attachHerdFolder()
            if state.herdDirty then
                state.herdDirty = false
                rebuildHerd()
            end
            for id in pairs(rt.herdInfo) do
                if not rt.herdCache[id] then rt.herdInfo[id] = nil end
            end
        end)
    end

    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or state.unloaded or not state.clickDestination then return end
        local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
        local isTouch = input.UserInputType == Enum.UserInputType.Touch
        if not isMouse and not isTouch then return end
        local camera = Workspace.CurrentCamera
        if not camera then return end
        local ray
        if isMouse then
            local location = UserInputService:GetMouseLocation()
            ray = camera:ViewportPointToRay(location.X, location.Y)
        else
            ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local character = LocalPlayer.Character
        params.FilterDescendantsInstances = character and {character} or {}
        local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if not result then
            notifyThrottled("nodestination", "No valid destination", "The click did not hit the map.", 4)
            return
        end
        local position = result.Position + Vector3.new(0, standOffset(), 0)
        showMarker(position)
        state.lastDestination = "Click " .. tostring(math.floor(position.X)) .. ", " .. tostring(math.floor(position.Z))
        submitJob("ManualClick", 100, "Manual", function(context)
            return moveTo(position, context)
        end, state.moveTimeout + 10, true)
    end))

    local function paragraph(tab, title)
        local _, _, _, controller = tab:CreateParagraph({Title = title, Content = "No data"})
        return controller
    end

    local function addToggle(tab, name, description, flag, key, default, onChange)
        return tab:CreateToggle({
            Name = name, Description = description, Flag = flag, CurrentValue = default,
            Callback = function(value)
                state[key] = value
                if onChange then onChange(value) else refreshAutomations() end
            end
        })
    end

    local function addSlider(tab, name, description, range, increment, default, suffix, flag, key, onChange)
        return tab:CreateSlider({
            Name = name, Description = description, Range = range, Increment = increment,
            CurrentValue = default, Suffix = suffix, Flag = flag,
            Callback = function(value)
                state[key] = value
                if onChange then onChange(value) end
            end
        })
    end

    local function addDropdown(tab, config, apply)
        config.MultipleOptions = false
        config.Callback = function(option) apply(optionText(option)) end
        local dropdown = tab:CreateDropdown(config)
        apply(optionText(dropdown.State()))
        return dropdown
    end

    local function selectedId(text)
        return tonumber(string.match(tostring(text or ""), "^(%d+)"))
    end

    local function buildStatisticsTab()
        local tab = Window:CreateTab("Statistics", GameData.Icons.Rare)
        tab:CreateSection({Name = "Live Values", Description = "Read only view of leaderstats and player attributes."})
        ui.stats = paragraph(tab, "Leaderstats")
        ui.attributes = paragraph(tab, "Player Attributes")
    end

    local function buildFarmTab()
        local tab = Window:CreateTab("Auto Farm", GameData.Icons.Mystery)
        tab:CreateSection({Name = "Herd Shooting", Description = "HerdShoot is partially verified: id from HerdSpawn, second argument true from the spy log only."})
        addToggle(tab, "Auto Shoot", "REMOTE-ONLY. Fires HerdShoot(id, true) for the nearest herd model inside scope reach.",
            "rawr_autoshoot", "autoShoot", false)
        addToggle(tab, "Kill All", "REMOTE-ONLY. Same as Auto Shoot but ignores the stage filter.",
            "rawr_killall", "killAll", false)
        addDropdown(tab, {
            Name = "Target Stage", Description = "Stage number filter from HerdSpawn.Stage values seen in the spy log.",
            Options = stageOptions(), CurrentOption = "All", Flag = "rawr_targetstage"
        }, function(text) state.targetStage = tonumber(text) end)
        ui.rarity = addDropdown(tab, {
            Name = "Minimum Rarity", Description = "Tier order is read from Shared.GunVisuals.TIERS at runtime. If it cannot be read this control does nothing.",
            Options = rarityOptions(), CurrentOption = "None", Flag = "rawr_minrarity_farm"
        }, function(text)
            if not text or text == "None" then
                state.minRarity = nil
                return
            end
            if #GameData.RarityOrder == 0 then
                state.minRarity = nil
                unverifiedNotify("rarity order")
                return
            end
            state.minRarity = text
        end)
        addSlider(tab, "Shoot Delay", "Seconds between shots. Never below the 0.1 second schema minimum.",
            {0.1, 5}, 0.1, 0.5, "s", "rawr_shootdelay", "shootDelay")
        addSlider(tab, "Attack Range", "Maximum distance in studs to a herd model.",
            {50, 4000}, 50, 4000, "", "rawr_attackrange", "attackRange")
        tab:CreateButton({
            Name = "Shoot Nearest Now", Description = "One shot at the nearest reachable herd model.", Interact = "Shoot",
            Callback = function()
                debounce("shootnow", 0.3, function()
                    if not shootOnce(state.targetStage) then
                        notifyThrottled("noshot", "No target", "No herd model is inside reach and range.", 4)
                    end
                end)
            end
        })
        ui.herd = paragraph(tab, "Herd Status")
    end

    local function buildPetTab()
        local tab = Window:CreateTab("Pets and Eggs", GameData.Icons.Egg)
        tab:CreateSection({Name = "Inventory Actions", Description = "EggAction actions verified in Client.Inventory, plus EquipBest seen in the spy log."})
        ui.pet = addDropdown(tab, {
            Name = "Pet", Description = "Live list from Client.Inventory.state.Pets.",
            Options = petOptions(), CurrentOption = petOptions()[1], Flag = "rawr_pet"
        }, function(text) state.selectedPet = text end)
        tab:CreateButton({
            Name = "Hold Selected Pet", Description = "EggAction HoldPet with the selected pet Id.", Interact = "Hold",
            Callback = function()
                debounce("holdpet", 0.4, function()
                    local id = selectedId(state.selectedPet)
                    if not id then
                        Gui:Notify({Title = "No pet", Content = "Select a pet first.", Duration = 4})
                        return
                    end
                    eggAction(GameData.EggActions.HoldPet, id)
                end)
            end
        })
        tab:CreateButton({
            Name = "Put Away Held", Description = "EggAction Hold false, verified in Client.Inventory.putAway.", Interact = "Put Away",
            Callback = function()
                debounce("putaway", 0.4, function() eggAction(GameData.EggActions.Hold, false) end)
            end
        })
        tab:CreateButton({
            Name = "Equip Best", Description = "EggAction EquipBest, observed once in the spy log with no second argument.", Interact = "Equip",
            Callback = function()
                debounce("equipbest", 0.5, function() eggAction(GameData.EggActions.EquipBest) end)
            end
        })
        addToggle(tab, "Auto Equip Best", "REMOTE-ONLY. Repeats EquipBest on an interval.",
            "rawr_autoequip", "autoEquipBest", false)
        addSlider(tab, "Equip Delay", "Seconds between EquipBest calls.",
            {1, 60}, 1, 10, "s", "rawr_equipdelay", "equipDelay")
        addToggle(tab, "Auto Sync", "REMOTE-ONLY. EggAction Sync, verified at the end of Client.Inventory.",
            "rawr_autosync", "autoSync", false)
        tab:CreateButton({
            Name = "Place Held Pet", Description = "Notify only. PlacePet argument packing is unresolved in the spy log.", Interact = "Place",
            Callback = function() unverifiedNotify("EggAction PlacePet") end
        })
        tab:CreateButton({
            Name = "Sell Selected Pet", Description = "Notify only. The Sell argument domain is not verified in the provided files.", Interact = "Sell",
            Callback = function() unverifiedNotify("EggAction Sell") end
        })
        ui.inventory = paragraph(tab, "Inventory Status")
    end

    local function buildTrainingTab()
        local tab = Window:CreateTab("Training and AFK", GameData.Icons.Sun)
        tab:CreateSection({Name = "AFK Station", Description = "Zero argument remotes observed in the spy log; AfkLeave is also verified in the client script."})
        tab:CreateButton({
            Name = "Upgrade Target", Description = "AfkUpgrade with no arguments. Server side price validation is not in the provided files.", Interact = "Upgrade",
            Callback = function()
                debounce("afkupgrade", 0.6, function()
                    Gui:ConfirmationAction({
                        Title = "Upgrade AFK target", Message = "This spends cash on the next AFK target level.",
                        ConfirmText = "Upgrade", CancelText = "Cancel",
                        OnConfirm = function()
                            if not rt.remotes.AfkUpgrade then missingRemote("AfkUpgrade") return end
                            if canFire("AfkUpgrade") then fire(rt.remotes.AfkUpgrade) end
                        end
                    })
                end)
            end
        })
        tab:CreateButton({
            Name = "Boost Training", Description = "AfkBoost with no arguments.", Interact = "Boost",
            Callback = function()
                debounce("afkboost", 0.6, function()
                    if not rt.remotes.AfkBoost then missingRemote("AfkBoost") return end
                    if canFire("AfkBoost") then fire(rt.remotes.AfkBoost) end
                end)
            end
        })
        tab:CreateButton({
            Name = "Leave Station", Description = "AfkLeave with no arguments, verified in the AfkStation client code.", Interact = "Leave",
            Callback = function()
                debounce("afkleave", 0.6, function()
                    if not rt.remotes.AfkLeave then missingRemote("AfkLeave") return end
                    if canFire("AfkLeave") then fire(rt.remotes.AfkLeave) end
                end)
            end
        })
        addToggle(tab, "Auto Upgrade Target", "REMOTE-ONLY. Fires only when the next level price from AfkStation.Levels is covered by readable Cash.",
            "rawr_autoupgrade", "autoUpgrade", false)
        addSlider(tab, "Upgrade Delay", "Seconds between upgrade attempts.",
            {1, 60}, 1, 5, "s", "rawr_upgradedelay", "upgradeDelay")
        ui.afk = paragraph(tab, "AFK Status")
    end

    local function buildShopTab()
        local tab = Window:CreateTab("Shop", GameData.Icons.Gun)
        tab:CreateSection({Name = "Gun Shop", Description = "GunShopBuy takes a gun id. Ids come from Shared.GunShop and the GunId player attribute."})
        ui.gun = addDropdown(tab, {
            Name = "Gun", Description = "List from Shared.GunShop.Guns loaded at runtime.",
            Options = gunOptions(), CurrentOption = gunOptions()[1], Flag = "rawr_gun"
        }, function(text) state.selectedGun = text end)
        tab:CreateButton({
            Name = "Buy Selected Gun", Description = "GunShopBuy with the selected gun id.", Interact = "Buy",
            Callback = function()
                debounce("buygun", 0.6, function()
                    local id = selectedId(state.selectedGun)
                    if not id then
                        Gui:Notify({Title = "No gun", Content = "Select a gun first.", Duration = 4})
                        return
                    end
                    Gui:ConfirmationAction({
                        Title = "Buy gun", Message = "Purchase gun id " .. tostring(id) .. "?",
                        ConfirmText = "Buy", CancelText = "Cancel",
                        OnConfirm = function()
                            if not rt.remotes.GunShopBuy then missingRemote("GunShopBuy") return end
                            if canFire("GunShopBuy") then fire(rt.remotes.GunShopBuy, id) end
                        end
                    })
                end)
            end
        })
        addToggle(tab, "Auto Buy Gun", "REMOTE-ONLY. Buys the next gun id only when its price is known and covered by readable Cash.",
            "rawr_autobuygun", "autoBuyGun", false)
        addSlider(tab, "Buy Delay", "Seconds between purchase attempts.",
            {1, 60}, 1, 5, "s", "rawr_buydelay", "buyDelay")
        ui.shop = paragraph(tab, "Shop Status")
    end

    local function buildStageTab()
        local tab = Window:CreateTab("Stages", GameData.Icons.Rare)
        tab:CreateSection({Name = "Herd Watch", Description = "HerdWatch is partially verified: sends an array of stage numbers."})
        addToggle(tab, "Auto Watch", "REMOTE-ONLY. Repeats HerdWatch with the stages selected below.",
            "rawr_autowatch", "autoWatch", false)
        addSlider(tab, "Watch Delay", "Seconds between HerdWatch calls.",
            {1, 60}, 1, 5, "s", "rawr_watchdelay", "watchDelay")
        for _, stage in ipairs(GameData.ObservedStages) do
            local object = tab:CreateToggle({
                Name = "Watch Stage " .. tostring(stage), Description = "Include stage " .. tostring(stage) .. " in HerdWatch.",
                Flag = "rawr_watch_" .. tostring(stage), CurrentValue = state.watchStages[stage] == true,
                Callback = function(value) state.watchStages[stage] = value end
            })
            state.watchStages[stage] = object.State()
        end
        tab:CreateButton({
            Name = "Send Watch Now", Description = "One HerdWatch call with the selected stages.", Interact = "Send",
            Callback = function() debounce("watchnow", 0.6, runWatch) end
        })
        ui.stage = paragraph(tab, "Stage Status")
    end

    local function buildTeleportTab()
        local tab = Window:CreateTab("Teleport", GameData.Icons.Sun)
        tab:CreateSection({Name = "Movement", Description = "All movement goes through one priority queue."})
        addDropdown(tab, {
            Name = "Method", Description = "Teleport, Tween or Walk with a Tween fallback.",
            Options = {"Teleport", "Tween", "Walk"}, CurrentOption = "Teleport", Flag = "rawr_method"
        }, function(text) state.movementMethod = text or "Teleport" end)
        ui.destination = addDropdown(tab, {
            Name = "Destination", Description = "Farm plot, AFK stations, stages and gun pads found in the workspace.",
            Options = buildDestinations(), CurrentOption = nil, Flag = "rawr_destination"
        }, function(text)
            if text == "No destinations" then text = nil end
            state.selectedDestination = text
        end)
        tab:CreateButton({
            Name = "Refresh Destinations", Description = "Rescan the workspace for destinations.", Interact = "Refresh",
            Callback = function()
                debounce("refreshdest", 0.5, function()
                    ui.destination:Refresh(buildDestinations(), true)
                    local text = optionText(ui.destination.State())
                    if text == "No destinations" then text = nil end
                    state.selectedDestination = text
                end)
            end
        })
        tab:CreateButton({
            Name = "Go To Destination", Description = "Queue a move to the selected destination.", Interact = "Go",
            Callback = function()
                debounce("godest", 0.5, function()
                    local name = state.selectedDestination
                    local position = name and destinationPosition(name) or nil
                    if not position then
                        Gui:Notify({Title = "No destination", Content = "Select a destination first.", Duration = 4})
                        return
                    end
                    showMarker(position)
                    state.lastDestination = name
                    submitJob("Teleport", 50, "Dest:" .. name, function(context)
                        return moveTo(position, context)
                    end, state.moveTimeout + 10, false)
                end)
            end
        })
        addToggle(tab, "Click To Move", "Click or tap the map to move there.",
            "rawr_clickmove", "clickDestination", false, function() end)
        addToggle(tab, "Show Marker", "Show a marker at the current destination.",
            "rawr_marker", "showMarker", true, function(value)
                if not value then hideMarker() end
            end)
        addToggle(tab, "Use Pathfinding", "Use PathfindingService when walking.",
            "rawr_pathfinding", "usePathfinding", false, function() end)
        addSlider(tab, "Tween Speed", "Studs per second for Tween.",
            {10, 300}, 5, 60, "", "rawr_tweenspeed", "tweenSpeed")
        addSlider(tab, "Arrival Distance", "Distance in studs counted as arrived.",
            {1, 20}, 1, 4, "", "rawr_arrival", "arrivalDistance")
        addSlider(tab, "Move Timeout", "Seconds before a move is given up.",
            {3, 60}, 1, 12, "s", "rawr_movetimeout", "moveTimeout")
        ui.teleport = paragraph(tab, "Movement Status")
    end

    local function buildPlayerTab()
        local tab = Window:CreateTab("Player", GameData.Icons.Mystery)
        tab:CreateSection({Name = "Character", Description = "Local character helpers."})
        addToggle(tab, "Sprint", "Raise WalkSpeed to the value below.",
            "rawr_sprint", "sprint", false, applySprint)
        addSlider(tab, "Walk Speed", "WalkSpeed used while Sprint is on.",
            {16, 120}, 1, 16, "", "rawr_walkspeed", "walkSpeed", function()
                if state.sprint then applySprint() end
            end)
        addToggle(tab, "Anti AFK", "Sends a VirtualUser click every 60 seconds.",
            "rawr_antiafk", "antiAfk", false)
    end

    local function buildProgressTab()
        local tab = Window:CreateTab("Auto Progress", GameData.Icons.Egg)
        tab:CreateSection({Name = "Master Switch", Description = "Runs shoot, watch, equip best, upgrade and gun buying together."})
        addToggle(tab, "Auto Progress", "REMOTE-ONLY. Enables every step in the progression chain.",
            "rawr_master", "master", false)
        ui.chain = paragraph(tab, "Progression Chain")
        ui.goal = paragraph(tab, "Next Goals")
    end

    local function unload()
        if state.unloaded then return end
        state.unloaded = true
        rt.schedulerEpoch = rt.schedulerEpoch + 1
        for name in pairs(rt.loopGeneration) do
            rt.loopGeneration[name] = rt.loopGeneration[name] + 1
        end
        table.clear(rt.loopActive)
        table.clear(rt.movementQueue)
        stopMovement()
        if rt.markerPart then
            pcall(function() rt.markerPart:Destroy() end)
            rt.markerPart = nil
        end
        local _, humanoid = getCharacter()
        if humanoid and rt.originalWalkSpeed then humanoid.WalkSpeed = rt.originalWalkSpeed end
        rt.originalWalkSpeed = nil
        table.clear(rt.characterRequests)
        disconnectList(rt.connections)
        disconnectList(rt.statConnections)
        disconnectList(rt.herdConnections)
        Gui:Notify({Title = "Unloaded", Content = "All loops and connections were stopped.", Duration = 4})
    end

    local function buildFrameworkTab()
        local tab = Window:CreateTab("Framework", GameData.Icons.Rare)
        tab:CreateSection({Name = "Runtime", Description = "Loop and module status."})
        ui.framework = paragraph(tab, "Framework Status")
        tab:CreateButton({
            Name = "Unload Script", Description = "Stops every loop and disconnects every listener.", Interact = "Unload",
            Callback = function()
                Gui:ConfirmationAction({
                    Title = "Unload script", Message = "Stop all automation and disconnect all listeners?",
                    ConfirmText = "Unload", CancelText = "Cancel", OnConfirm = unload
                })
            end
        })
    end

    buildStatisticsTab()
    buildFarmTab()
    buildPetTab()
    buildTrainingTab()
    buildShopTab()
    buildStageTab()
    buildTeleportTab()
    buildPlayerTab()
    buildProgressTab()
    buildFrameworkTab()

    startInfrastructure()
    refreshAutomations()

    return {Unload = unload, State = state}
end

return Framework