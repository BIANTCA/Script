local Framework = {}

function Framework.AddScript(Window, Gui)
    local players = game:GetService("Players")
    local replicatedStorage = game:GetService("ReplicatedStorage")
    local tweenService = game:GetService("TweenService")
    local userInputService = game:GetService("UserInputService")
    local collectionService = game:GetService("CollectionService")
    local pathfindingService = game:GetService("PathfindingService")
    local starterPlayer = game:GetService("StarterPlayer")
    local workspaceService = game:GetService("Workspace")
    local localPlayer = players.LocalPlayer

    local generation = {}
    local connections = {}
    local statConnections = {}
    local toggleObjects = {}
    local lastNotify = {}
    local lastAction = {}
    local tabs = {}
    local prefix = "fld"

    local state = {
        loopDelay = 0.5,
        selectedUpgrade = "water-capacity",
        selectedTarget = "Nearest Water Source",
        movementMethod = "Teleport",
        clickDestination = false,
        showMarker = true,
        usePathfinding = false,
        tweenSpeed = 60,
        arrivalDistance = 4,
        moveTimeout = 12,
        walkSpeedOverride = 16,
        statsDirty = true,
        tutorialSent = false,
        spinClaimed = false,
        lastMoveResult = "Idle",
    }

    local movementQueue = {}
    local currentJob = nil
    local originCFrame = nil
    local activeTween = nil
    local markerPart = nil
    local characterRegistrations = {}
    local originalWalkSpeed = nil
    local leaderstatsController = nil
    local attributesController = nil
    local runtimeController = nil
    local nextGoalController = nil
    local upgradeInfoController = nil
    local movementStatusController = nil
    local autoBuyToggle = nil
    local lastMovementText = ""

    local function flagName(suffix)
        return prefix .. "_" .. suffix
    end

    local function notify(title, content, duration)
        local now = os.clock()
        local key = title .. "|" .. content
        if lastNotify[key] and now - lastNotify[key] < 4 then
            return
        end
        lastNotify[key] = now
        pcall(function()
            Gui:Notify({Title = title, Content = content, Duration = duration or 4})
        end)
    end

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        local myGeneration = generation[name]
        if not isActive then
            return
        end
        task.spawn(function()
            while generation[name] == myGeneration do
                pcall(fn)
                task.wait(math.max(intervalFn(), 0.05))
            end
        end)
    end

    local function resolve(root, ...)
        local current = root
        for _, childName in ipairs({...}) do
            if not current then
                return nil
            end
            current = current:FindFirstChild(childName)
        end
        return current
    end

    local function fire(remote, ...)
        if not remote then
            return false, nil
        end
        local packed = table.pack(...)
        if remote:IsA("RemoteFunction") then
            return pcall(function()
                return remote:InvokeServer(table.unpack(packed, 1, packed.n))
            end)
        end
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            return pcall(function()
                remote:FireServer(table.unpack(packed, 1, packed.n))
            end)
        end
        return false, nil
    end

    local function getCharacter()
        local character = localPlayer.Character
        if not character then
            return nil
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if humanoid and rootPart and humanoid.Health > 0 then
            return character, humanoid, rootPart
        end
        return nil
    end

    local function normalizeOption(value)
        if type(value) == "table" then
            return next(value)
        end
        return value
    end

    local function addConnection(connection)
        table.insert(connections, connection)
        return connection
    end

    local function debounce(key, interval)
        local now = os.clock()
        if lastAction[key] and now - lastAction[key] < interval then
            return false
        end
        lastAction[key] = now
        return true
    end

    local GameData = {
        Tools = {
            ["water-cup"] = {id = "water-cup", name = "Water Cup", pourRate = 0.5, capacity = 1, price = 0, pourSound = "rbxassetid://102786426254282", pourVolume = 1},
            ["water-bucket"] = {id = "water-bucket", name = "Water Bucket", pourRate = 10, capacity = 60, price = 500, pourSound = "rbxassetid://81888162212429"},
            ["watering-can"] = {id = "watering-can", name = "Watering Can"},
            ["water-gun"] = {id = "water-gun", name = "Water Gun", pourRate = 250, capacity = 2500, price = 550000, pourSound = "rbxassetid://74883885133290"},
            ["dual-water-gun"] = {id = "dual-water-gun", name = "Dual Water Guns", pourRate = 75, capacity = 1250, price = 0, pourSound = "rbxassetid://132753799255207"},
            ["trident"] = {id = "trident", name = "Trident", pourRate = 225, capacity = 10000, price = 0, pourSound = "rbxassetid://74883885133290"},
            ["water-minigun"] = {id = "water-minigun", name = "Water Minigun", pourRate = 450, capacity = 20000, price = 0, pourSound = "rbxassetid://76080355906161"},
        },
        HauntedTools = {
            ["water-cup"] = {pourRate = 0.5, capacity = 1, price = 0},
            ["water-bucket"] = {pourRate = 15, capacity = 90, price = 500},
            ["watering-can"] = {pourRate = 125, capacity = 800, price = 800000},
            ["water-gun"] = {pourRate = 750, capacity = 6250, price = 3500000},
            ["dual-water-gun"] = {pourRate = 190, capacity = 3125, price = 0},
            ["trident"] = {pourRate = 565, capacity = 25000, price = 0},
        },
        SessionUpgrades = {
            ["water-capacity"] = {id = "water-capacity", name = "Water Capacity", stat = "Tool capacity", description = "Your tools hold more water.", icon = "assets/upgrades/water-capacity.png"},
            ["fill-speed"] = {id = "fill-speed", name = "Faster Fill", stat = "Fill time", description = "Fill your tools faster at the water source.", icon = "assets/upgrades/fill-speed.png"},
            ["walkspeed"] = {id = "walkspeed", name = "Walkspeed", stat = "Walk speed", description = "Walk faster.", icon = "assets/upgrades/walkspeed.png"},
            ["water-pressure"] = {id = "water-pressure", name = "Water Pressure", stat = "Water pressure", description = "Pour water faster.", icon = "assets/upgrades/water-pressure.png"},
        },
        Perks = {
            ["bottomless-bucket"] = {id = "bottomless-bucket", icon = "assets/upgrades/bottomless_bucket.png", source = "Remote Spy log"},
            ["double-pour"] = {id = "double-pour", icon = "assets/upgrades/double_pour.png", source = "Remote Spy log"},
            ["swimmer"] = {id = "swimmer", icon = "assets/upgrades/swimmer.png", source = "Remote Spy log"},
            ["lucky-fill"] = {id = "lucky-fill", icon = "assets/upgrades/lucky_fill.png", source = "Remote Spy log"},
            ["deep-breath"] = {id = "deep-breath", icon = "assets/upgrades/deep_breath.png", source = "Remote Spy log"},
        },
        PerkDefinitions = {
            ["super-lucky-fill"] = {id = "super-lucky-fill", name = "Super Lucky Fill", parent = "fill-speed", effect = "instant-fill", perLevel = 0.25, maxLevel = 1, product = "super-lucky-fill", icon = "assets/upgrades/super_lucky_fill.png"},
            ["swim-speed"] = {effect = "swim-speed", parent = "walkspeed", perLevel = 4},
        },
        UpgradeOrder = {"water-capacity", "fill-speed", "walkspeed", "water-pressure", "bottomless-bucket", "double-pour", "swimmer", "lucky-fill", "deep-breath"},
        Classes = {
            ["starter"] = {id = "starter", name = "Starter", weight = 45, oxygen = 0, walkSpeed = 0, gems = 0, capacity = 0, pressure = 0, color = Color3.fromRGB(150, 150, 150)},
        },
        BonusZones = {
            {multiplier = 1.25, weight = 50, color = Color3.fromRGB(255, 215, 40)},
            {multiplier = 1.5, weight = 25, color = Color3.fromRGB(40, 150, 255)},
            {multiplier = 2, weight = 5},
        },
        Achievements = {
            ["human-tsunami"] = {id = "human-tsunami", name = "Human Tsunami", description = "Pour 2,500,000 liters", counter = "liters", target = 2500000, gems = 250, icon = "assets/achievements/human-tsunami.png"},
            ["ocean-maker"] = {id = "ocean-maker", name = "Ocean Maker", description = "Pour 20,000,000 liters", counter = "liters", target = 20000000, gems = 750, icon = "assets/achievements/ocean-maker.png"},
            ["maxed-out"] = {id = "maxed-out", name = "Maxed Out", description = "Max all four upgrades in a round", counter = "maxed-upgrades", target = 1, gems = 100, icon = "assets/achievements/maxed-out.png"},
            ["gunslinger"] = {id = "gunslinger", name = "Gunslinger", description = "Buy the Water Gun", counter = "water-gun", target = 1, gems = 25, icon = "assets/achievements/gunslinger.png"},
            ["speed-flood"] = {id = "speed-flood", name = "Speed Flood", description = "Win in under 15 minutes", counter = "fastest-win", target = 900, gems = 150, icon = "assets/achievements/speed-flood.png"},
            ["flash-flood"] = {id = "flash-flood", name = "Flash Flood", description = "Win in under 10 minutes", counter = "fastest-win", target = 600, gems = 500, icon = "assets/achievements/flash-flood.png"},
            ["drip"] = {id = "drip", name = "Drip", description = "Pour 2,500 liters", counter = "liters", target = 2500, gems = 10, icon = "assets/achievements/drip.png"},
            ["bucket-list"] = {id = "bucket-list", name = "Bucket List", description = "Pour 100,000 liters", counter = "liters", target = 100000, gems = 25, icon = "assets/achievements/bucket-list.png"},
            ["hose-head"] = {id = "hose-head", name = "Hose Head", description = "Pour 500,000 liters", counter = "liters", target = 500000, gems = 75, icon = "assets/achievements/hose-head.png"},
            ["diver-down"] = {id = "diver-down", name = "Diver Down", description = "Fill up at a sink while underwater", counter = "underwater-fill", target = 1, gems = 25, icon = "assets/achievements/diver-down.png"},
            ["gem-hunter"] = {id = "gem-hunter", name = "Gem Hunter", description = "Pick up 50 floor gems", counter = "floor-gems", target = 50, gems = 50, icon = "assets/achievements/gem-hunter.png"},
        },
        AchievementBonuses = {
            ["progression"] = {kind = "capacity", amount = 0.1},
            ["one-round"] = {kind = "gem-boost", amount = 0.1},
            ["events"] = {kind = "gems", amount = 250},
            ["pouring"] = {kind = "pressure", amount = 0.1},
            ["collecting"] = {kind = "gems", amount = 500},
            ["NO_ACHIEVEMENT_BONUS"] = {capacity = 0, pressure = 0, gems = 0, walkSpeed = 0, oxygen = 0},
        },
        StoreConstants = {
            CASH_BUNDLE_FIRST_BONUS = 0.15,
            CASH_BUNDLE_MIN_INCOME = 100,
            TSUNAMI_WAVE_TIME = 5,
            MEGA_TSUNAMI_WAVES = 3,
            DUAL_WATER_GUNS_TOOL = "dual-water-gun",
            WATER_MINIGUN_TOOL = "water-minigun",
            RENTAL_TIME = 60,
            TRIDENT_TOOL = "trident",
            AD_RENTAL_TIME = 30,
            PASS_MULTIPLIER = 2,
            FAST_ROLL_SPEED = 2,
            boostMultiplier = 2,
            boostTime = 600,
        },
        CashBundles = {
            {product = "cash-120", seconds = 120},
            {product = "cash-360", seconds = 360},
            {product = "cash-720", seconds = 720},
        },
        ToolUnlocks = {
            {product = "tool-water-bucket", tool = "water-bucket"},
            {product = "tool-watering-can", tool = "watering-can"},
            {product = "tool-water-gun", tool = "water-gun"},
        },
        OxygenConstants = {
            OXYGEN_TICK_SECONDS = 1,
            BASE_OXYGEN = 60,
            OXYGEN_DRAIN = 1,
            OXYGEN_REFILL = 3,
            DROWN_DAMAGE = 10,
        },
        OxygenTank = {
            {name = "Oxygen Tank", price = 750000, capacity = 60},
        },
        GemSpawns = {
            GEM_SPAWNER_TAG = "gem-spawner",
            SPAWNED_GEMS_FOLDER = "SpawnedGems",
            GEM_COLLECTOR_ATTRIBUTE = "collector",
            MAX_SPAWNED_GEMS = 10,
            GEM_SPAWN_INTERVAL = 60,
            GEMS_PER_PICKUP = 1,
            GEM_FLY_TIME = 0.45,
            GEM_FADE_TIME = 0.25,
            LOBBY_GEM_INTERVAL = 600,
        },
        FloodMilestones = {
            {fraction = 0.1, gems = 1},
            {fraction = 0.3, gems = 1},
            {fraction = 0.5, gems = 2},
            {fraction = 0.7, gems = 3},
            {fraction = 0.9, gems = 4},
        },
        RngEvents = {
            INSTANT_FILL_INTERVAL = 300,
            INSTANT_FILL_TIME = 45,
            INSTANT_FILL_ATTRIBUTE = "instant-fill",
            INSTANT_FILL_ICON = "assets/game_events/InstantFill.png",
            WINDOW_BREAK_INTERVAL = 420,
            WINDOW_DRAIN_SHARE = 0.001,
            WINDOW_DRAIN_INTERVAL = 2,
            WINDOW_REPAIR_TIME = 5,
        },
        CutsceneConstants = {
            CUTSCENE_FOLDER = "Intro",
            END_CUTSCENE_FOLDER = "Ending",
            ENDING_LENGTH = 6.3,
            CUTSCENE_COLLISION_GROUP = "Cutscene",
            MANSION_LINK = "HauntedHouse",
        },
        CutsceneAttributes = {
            fishTableTop = "FishTableTop",
            fishTableFloor = "FishTableFloor",
            fishTablePivot = "FishTablePivot",
            housePivot = "HousePivot",
            setupDone = "SetupDone",
            debugStartAt = "DebugStartAt",
        },
        PlaceIds = {
            experience = {public = 137903283126131, test = 139074754438898},
            place = {public = 126652575964776, test = 123443202654305},
        },
        UpdateEvent = {
            UPDATE_EVENT_ID = "1401822906050282073",
            UPDATE_EVENT_REWARD_GEMS = 25,
        },
        Overhead = {
            OVERHEAD_NAME = "Overhead",
            OVERHEADS_ENABLED_ATTRIBUTE = "OverheadsEnabled",
        },
        ClassSkins = {
            CLASS_PREVIEWS_GUI = "ClassPreviews",
            CLASS_DRESSED_ATTRIBUTE = "ClassDressed",
            CLASS_SKIN_ACCESSORY_ATTRIBUTE = "ClassSkinAccessory",
        },
        PlayerDataConstants = {
            MAX_RECEIPTS = 50,
            RETURNING_JOIN_ATTRIBUTE = "ReturningJoin",
        },
        Tags = {
            WATER_SOURCE_TAG = "water-source",
            OXYGEN_TANK_TAG = "oxygen-tank",
            GEM_SPAWNER_TAG = "gem-spawner",
        },
        Prompts = {
            WATER_SOURCE_PROMPT = "FillPrompt",
            OXYGEN_TANK_PROMPT = "OxygenTankPrompt",
        },
        CommandGuards = {570556404, 965110893},
        Sounds = {
            BONUS_ZONE_LOOP_SOUND = "rbxassetid://106339989824498",
            INSTANT_FILL_SOUND = "rbxassetid://125574676222233",
            EMPTY_TOOL_SOUND = "rbxassetid://77809184904763",
            PROP_SOUND_VOLUME = 0.25,
        },
        PropSounds = {
            sink = "rbxassetid://76906969566295",
            toilet = "rbxassetid://118637215050846",
            cauldron = "rbxassetid://124783612305124",
            fountain = "rbxassetid://138911244373978",
            other = "rbxassetid://99950650295629",
        },
        Assets = {
            ["assets/StarterPack_Popup_Overlay.png"] = "rbxassetid://125989626014993",
            ["assets/Tsunami_Banner_Overlay.png"] = "rbxassetid://92422994910205",
            ["assets/UpdateLog.png"] = "rbxassetid://130871881760567",
            ["assets/VIP_TagIcon.png"] = "rbxassetid://125474642480128",
            ["assets/WaterMinigun_Popup_Overlay.png"] = "rbxassetid://116965411247651",
            ["assets/achievement.png"] = "rbxassetid://120535380643573",
            ["assets/achievements/better-together.png"] = "rbxassetid://123892625386955",
            ["assets/achievements/big-spender.png"] = "rbxassetid://89331741263808",
            ["assets/upgrades/bottomless_bucket.png"] = "rbxassetid://84631613659361",
            ["assets/upgrades/deep_breath.png"] = "rbxassetid://104691295626936",
            ["assets/upgrades/double_pour.png"] = "rbxassetid://86779783752974",
            ["assets/upgrades/endless_bucket.png"] = "rbxassetid://126083529005465",
            ["assets/upgrades/fill-speed.png"] = "rbxassetid://112288567498666",
            ["assets/upgrades/gems.png"] = "rbxassetid://116474068421625",
            ["assets/upgrades/lucky_fill.png"] = "rbxassetid://132492825512263",
            ["assets/upgrades/mega_pour.png"] = "rbxassetid://91933334724992",
            ["assets/upgrades/oxygen.png"] = "rbxassetid://77778192306989",
            ["assets/upgrades/super_lucky_fill.png"] = "rbxassetid://71846518865042",
            ["assets/upgrades/swimmer.png"] = "rbxassetid://80236257067152",
            ["assets/upgrades/walkspeed.png"] = "rbxassetid://115039478651673",
            ["assets/upgrades/water-capacity.png"] = "rbxassetid://118661332241298",
            ["assets/upgrades/water-pressure.png"] = "rbxassetid://125871286043027",
            ["assets/x.png"] = "rbxassetid://87925499955276",
        },
        IncomingSignalIds = {"syncState", "purchased", "died", "playEnding", "roundOver", "lobbyGemsSpawned", "lobbyGemCollected", "sharksAwake", "bonusZoneSpawned", "instantFill", "perkTriggered", "pourDoubled", "instantFillEnded", "windowBroken", "windowRepaired", "propHaunted", "propFixed", "productGranted", "tsunamiWave", "instantUnlocked", "eggSkipped", "propBought", "toolBought", "offerPopup", "friendRewarded", "difficultiesUnlocked", "rewardedAdClosed"},
        ClientControllers = {"PurchaseSoundController", "ToolAnimationController", "NotificationController", "OfferPopupController", "CommandController", "ChapterSwimController", "StoreController", "PlayerDataController", "GemPickupController", "AchievementToastController", "AvailabilityController", "WaterController", "ViewmodelController", "UpdateEventController", "ChapterViewmodelController", "clToolShop", "clWaterSource", "clFloatingProp", "WaterRamps"},
        CommandClientConfig = {
            historyLength = 1000,
            registerBuiltInCommands = true,
            shortcutsEnabled = true,
            syncTimeout = 10,
        },
        Formulas = {
            playerDataSyncKey = function(userId)
                return ("playerData-%*"):format(userId)
            end,
            passesSyncKey = function(userId)
                return ("passes-%*"):format(userId)
            end,
            petPower = function(bonus)
                return bonus.gems + bonus.capacity + bonus.pressure
            end,
            capacityPercent = function(level)
                return (1 + level) * 100
            end,
            fillTimeSeconds = function(level)
                return 3 * math.max(1 - level, 0)
            end,
            walkSpeed = function(level)
                return starterPlayer.CharacterWalkSpeed + level
            end,
            instantFillChancePercent = function(effectValue)
                return effectValue * 100
            end,
        },
        RarityOrder = {},
        Inferred = {
            wateringCanBaseStats = "Numeric fields truncated in dump; unverified",
            upgradeCosts = "Costs and max levels not present in provided files; server handler required",
            rarityNames = "RARITIES exists in Shared.config.pets but contents are truncated",
            finishTrigger = "playEnding is Server>Client; no client finish remote verified",
        },
    }

    local RemoteSchema = {
        BuyUpgrade = {
            path = {"ReplicatedStorage", "shared/network@GlobalEvents", "buyUpgrade"},
            kind = "RemoteEvent",
            direction = "Client>Server",
            params = {{name = "upgradeId", type = "string", values = "keys of GameData.SessionUpgrades and GameData.Perks"}},
            minInterval = 0.1,
            status = "partially verified",
        },
        CompleteTutorial = {
            path = {"ReplicatedStorage", "shared/network@GlobalEvents", "completeTutorial"},
            kind = "RemoteEvent",
            direction = "Client>Server",
            params = {},
            minInterval = 0.1,
            status = "partially verified",
        },
        ClaimLeaveSpin = {
            path = {"ReplicatedStorage", "shared/network@GlobalFunctions", "claimLeaveSpin"},
            kind = "RemoteFunction",
            direction = "Client>Server",
            params = {{name = "argument1", type = "number", values = "0 observed in spy log"}},
            minInterval = 0.1,
            status = "partially verified",
        },
        PurchasedSignal = {
            path = {"ReplicatedStorage", "shared/network@GlobalEvents", "purchased"},
            kind = "RemoteEvent",
            direction = "Server>Client",
            params = {},
            minInterval = 0.1,
            status = "found in files not in spy log",
        },
        SyncStateSignal = {
            path = {"ReplicatedStorage", "shared/network@GlobalEvents", "syncState"},
            kind = "RemoteEvent",
            direction = "Server>Client",
            params = {},
            minInterval = 0.1,
            status = "found in files not in spy log",
        },
    }

    local function resolveNetworkRemote(schemaEntry)
        local namespace = schemaEntry.path[2]
        local eventName = schemaEntry.path[3]
        local container = resolve(replicatedStorage, namespace)
        if container then
            local child = container:FindFirstChild(eventName)
            if child then
                return child
            end
        end
        return resolve(replicatedStorage, namespace .. "." .. eventName)
    end

    local resolvedRemotes = {}
    for remoteName, schemaEntry in pairs(RemoteSchema) do
        resolvedRemotes[remoteName] = resolveNetworkRemote(schemaEntry)
    end

    local function loopInterval(minimum)
        return math.max(state.loopDelay, minimum) + math.random() * 0.05
    end

    local function formatWithSeparators(number)
        local sign = ""
        local value = number
        if value < 0 then
            sign = "-"
            value = -value
        end
        local text = tostring(math.floor(value))
        local grouped = text:reverse():gsub("(%d%d%d)", "%1,")
        grouped = grouped:reverse()
        if grouped:sub(1, 1) == "," then
            grouped = grouped:sub(2)
        end
        return sign .. grouped
    end

    local function formatStatValue(value)
        local valueType = type(value)
        if valueType == "number" then
            return formatWithSeparators(value)
        end
        if valueType == "string" or valueType == "boolean" then
            return tostring(value)
        end
        if valueType == "userdata" then
            return typeof(value)
        end
        return valueType
    end

    local function hookStatChild(child)
        if child:IsA("ValueBase") then
            table.insert(statConnections, child.Changed:Connect(function()
                state.statsDirty = true
            end))
        end
    end

    local function rebuildStatListeners()
        for _, connection in ipairs(statConnections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(statConnections)
        local folder = localPlayer:FindFirstChild("leaderstats")
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                hookStatChild(child)
            end
            table.insert(statConnections, folder.ChildAdded:Connect(function(child)
                hookStatChild(child)
                state.statsDirty = true
            end))
            table.insert(statConnections, folder.ChildRemoved:Connect(function()
                state.statsDirty = true
            end))
        end
    end

    local function refreshStatistics()
        if runtimeController then
            local foundCount = 0
            for _, remote in pairs(resolvedRemotes) do
                if remote then
                    foundCount = foundCount + 1
                end
            end
            runtimeController:SetContent("Remotes: " .. foundCount .. "/5 | Queue: " .. #movementQueue .. " | Method: " .. state.movementMethod .. " | Tutorial sent: " .. tostring(state.tutorialSent) .. " | Spin claimed: " .. tostring(state.spinClaimed))
        end
        if nextGoalController then
            local entry = GameData.SessionUpgrades[state.selectedUpgrade] or GameData.Perks[state.selectedUpgrade]
            local goalText = "Selected: " .. tostring(state.selectedUpgrade)
            if entry and entry.name then
                goalText = goalText .. " (" .. entry.name .. ")"
            end
            goalText = goalText .. "\nCost data: not present in provided files\nServer validates affordability on purchase\nCapacity formula: " .. GameData.Formulas.capacityPercent(1) .. "% at level 1\nFill time formula: " .. GameData.Formulas.fillTimeSeconds(0) .. "s at level 0"
            nextGoalController:SetContent(goalText)
        end
        if upgradeInfoController then
            local entry = GameData.SessionUpgrades[state.selectedUpgrade] or GameData.Perks[state.selectedUpgrade]
            if entry then
                local lines = {"Id: " .. tostring(entry.id)}
                if entry.name then
                    table.insert(lines, "Name: " .. entry.name)
                end
                if entry.stat then
                    table.insert(lines, "Stat: " .. entry.stat)
                end
                if entry.description then
                    table.insert(lines, entry.description)
                end
                if entry.icon then
                    table.insert(lines, "Icon: " .. entry.icon)
                end
                table.insert(lines, "Cost: unverified")
                upgradeInfoController:SetContent(table.concat(lines, "\n"))
            else
                upgradeInfoController:SetContent("No data")
            end
        end
        if not state.statsDirty then
            return
        end
        state.statsDirty = false
        if leaderstatsController then
            local folder = localPlayer:FindFirstChild("leaderstats")
            local entries = {}
            if folder then
                for _, child in ipairs(folder:GetChildren()) do
                    local valueText = "unreadable"
                    if child:IsA("ValueBase") then
                        valueText = formatStatValue(child.Value)
                    end
                    table.insert(entries, {name = child.Name, text = child.Name .. ": " .. valueText})
                end
            end
            table.sort(entries, function(left, right)
                return left.name < right.name
            end)
            local lines = {}
            for _, entry in ipairs(entries) do
                table.insert(lines, entry.text)
            end
            leaderstatsController:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")
        end
        if attributesController then
            local attributes = localPlayer:GetAttributes()
            local names = {}
            for attributeName in pairs(attributes) do
                table.insert(names, attributeName)
            end
            table.sort(names)
            local lines = {}
            for _, attributeName in ipairs(names) do
                table.insert(lines, attributeName .. ": " .. formatStatValue(attributes[attributeName]))
            end
            attributesController:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")
        end
    end

    local function showMarker(position)
        if not state.showMarker then
            return
        end
        if not markerPart then
            local part = Instance.new("Part")
            part.Name = "DestinationMarker"
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.Material = Enum.Material.Neon
            part.Shape = Enum.PartType.Ball
            part.Size = Vector3.new(1, 1, 1)
            part.Color = Color3.fromRGB(0, 255, 0)
            part.Transparency = 1
            part.Parent = workspaceService
            markerPart = part
        end
        markerPart.Position = position
        markerPart.Transparency = 0
    end

    local function hideMarker()
        if markerPart then
            markerPart.Transparency = 1
        end
    end

    local function tweenTo(position, isCancelled)
        local character, humanoid, rootPart = getCharacter()
        if not rootPart then
            return false
        end
        if activeTween then
            pcall(function()
                activeTween:Cancel()
                activeTween:Destroy()
            end)
            activeTween = nil
        end
        local distance = (rootPart.Position - position).Magnitude
        local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
        local tween = tweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
        activeTween = tween
        tween:Play()
        while tween.PlaybackState == Enum.PlaybackState.Playing do
            if isCancelled() then
                break
            end
            task.wait(0.05)
        end
        pcall(function()
            tween:Cancel()
            tween:Destroy()
        end)
        activeTween = nil
        local _, _, finalRoot = getCharacter()
        if finalRoot and (finalRoot.Position - position).Magnitude <= state.arrivalDistance then
            return true
        end
        return false
    end

    local function clickMoveTo(position, humanoid, rootPart, isCancelled, deadline)
        if state.usePathfinding then
            local path = pathfindingService:CreatePath()
            local computed = pcall(function()
                path:ComputeAsync(rootPart.Position, position)
            end)
            if computed and path.Status == Enum.PathStatus.Success then
                for _, waypoint in ipairs(path:GetWaypoints()) do
                    if isCancelled() then
                        return false
                    end
                    humanoid:MoveTo(waypoint.Position)
                    local reached = false
                    local connection = humanoid.MoveToFinished:Connect(function()
                        reached = true
                    end)
                    local start = os.clock()
                    while not reached and os.clock() - start < 2 do
                        if isCancelled() then
                            break
                        end
                        task.wait(0.1)
                    end
                    connection:Disconnect()
                    if isCancelled() then
                        return false
                    end
                end
                return true
            end
        end
        humanoid:MoveTo(position)
        local lastIssue = os.clock()
        while os.clock() < deadline do
            if isCancelled() then
                return false
            end
            local _, _, currentRoot = getCharacter()
            if currentRoot and (currentRoot.Position - position).Magnitude <= state.arrivalDistance then
                return true
            end
            if os.clock() - lastIssue >= 1.5 then
                humanoid:MoveTo(position)
                lastIssue = os.clock()
            end
            task.wait(0.1)
        end
        return false
    end

    local function moveTo(position, options)
        options = options or {}
        local character, humanoid, rootPart = getCharacter()
        if not rootPart then
            return false
        end
        local deadline = os.clock() + (options.timeout or state.moveTimeout)
        local function isCancelled()
            if options.cancelled and options.cancelled() then
                return true
            end
            if not getCharacter() then
                return true
            end
            if os.clock() > deadline then
                return true
            end
            return false
        end
        if state.movementMethod == "Teleport" then
            rootPart.CFrame = CFrame.new(position)
            return true
        end
        if state.movementMethod == "Tween" then
            return tweenTo(position, isCancelled)
        end
        local reached = clickMoveTo(position, humanoid, rootPart, isCancelled, deadline)
        if reached then
            return true
        end
        if options.cancelled and options.cancelled() then
            return false
        end
        if not getCharacter() then
            return false
        end
        return tweenTo(position, isCancelled)
    end

    local Priority = {
        ManualClick = 100,
        Teleport = 30,
    }

    local function submitJob(job)
        local key = job.owner .. "|" .. tostring(job.target)
        if currentJob and currentJob.owner .. "|" .. tostring(currentJob.target) == key then
            return
        end
        for _, queued in ipairs(movementQueue) do
            if queued.owner .. "|" .. tostring(queued.target) == key then
                return
            end
        end
        if job.owner == "ManualClick" then
            for index = #movementQueue, 1, -1 do
                if movementQueue[index].owner == "ManualClick" then
                    table.remove(movementQueue, index)
                end
            end
            if currentJob and currentJob.owner ~= "ManualClick" and not currentJob.requeued then
                currentJob.cancelled = true
                table.insert(movementQueue, {
                    owner = currentJob.owner,
                    priority = currentJob.priority,
                    target = currentJob.target,
                    timeout = currentJob.timeout,
                    run = currentJob.run,
                    requeued = true,
                })
                currentJob.requeued = true
            end
        end
        local inserted = false
        for index, queued in ipairs(movementQueue) do
            if job.priority > queued.priority then
                table.insert(movementQueue, index, job)
                inserted = true
                break
            end
        end
        if not inserted then
            table.insert(movementQueue, job)
        end
    end

    local function schedulerStep()
        if currentJob then
            return
        end
        if #movementQueue == 0 then
            if originCFrame then
                local character, humanoid, rootPart = getCharacter()
                if rootPart then
                    moveTo(originCFrame.Position, {timeout = state.moveTimeout})
                end
                originCFrame = nil
            end
            if movementStatusController and lastMovementText ~= "Idle" then
                lastMovementText = "Idle"
                movementStatusController:SetContent("State: Idle | Queue: 0 | Last: " .. state.lastMoveResult)
            end
            return
        end
        local job = table.remove(movementQueue, 1)
        if not getCharacter() then
            return
        end
        currentJob = job
        if not originCFrame then
            local character, humanoid, rootPart = getCharacter()
            if rootPart then
                originCFrame = rootPart.CFrame
            end
        end
        if movementStatusController then
            lastMovementText = job.owner
            movementStatusController:SetContent("State: Moving | Owner: " .. job.owner .. " | Queue: " .. #movementQueue)
        end
        pcall(job.run, job)
        currentJob = nil
    end

    local function registerCharacter(feature, values)
        characterRegistrations[feature] = values
    end

    local function unregisterCharacter(feature)
        characterRegistrations[feature] = nil
    end

    local function characterControllerStep()
        local character, humanoid = getCharacter()
        if not humanoid then
            return
        end
        if originalWalkSpeed == nil then
            originalWalkSpeed = humanoid.WalkSpeed
        end
        local desired = nil
        for _, values in pairs(characterRegistrations) do
            if values.walkSpeed then
                desired = math.max(desired or 0, values.walkSpeed)
            end
        end
        if desired then
            humanoid.WalkSpeed = desired
        elseif originalWalkSpeed and humanoid.WalkSpeed ~= originalWalkSpeed then
            humanoid.WalkSpeed = originalWalkSpeed
        end
    end

    local function buyUpgradeOnce(upgradeId)
        if not upgradeId then
            notify("No selection", "Select an upgrade first", 4)
            return false
        end
        local entry = GameData.SessionUpgrades[upgradeId] or GameData.Perks[upgradeId]
        if not entry then
            notify("Unknown upgrade", "Id is not in GameData", 4)
            return false
        end
        local remote = resolvedRemotes.BuyUpgrade
        if not remote then
            notify("Missing remote", "buyUpgrade was not found", 4)
            return false
        end
        local ok = fire(remote, upgradeId)
        if ok then
            state.statsDirty = true
        end
        return ok
    end

    local function completeTutorialOnce()
        if state.tutorialSent then
            return false
        end
        local remote = resolvedRemotes.CompleteTutorial
        if not remote then
            notify("Missing remote", "completeTutorial was not found", 4)
            return false
        end
        local ok = fire(remote)
        if ok then
            state.tutorialSent = true
        end
        return ok
    end

    local function claimLeaveSpinOnce()
        if state.spinClaimed then
            return false
        end
        local remote = resolvedRemotes.ClaimLeaveSpin
        if not remote then
            notify("Missing remote", "claimLeaveSpin was not found", 4)
            return false
        end
        local ok = fire(remote, 0)
        if ok then
            state.spinClaimed = true
            state.statsDirty = true
            notify("Leave spin", "Claim request sent with observed argument 0", 4)
        end
        return ok
    end

    local ProgressChain = {"CompleteTutorial", "ClaimLeaveSpin"}
    local progressActions = {
        CompleteTutorial = completeTutorialOnce,
        ClaimLeaveSpin = claimLeaveSpinOnce,
    }

    local function autoProgressStep()
        for _, actionName in ipairs(ProgressChain) do
            progressActions[actionName]()
        end
    end

    local teleportTargetEntries = {
        {label = "Nearest Water Source", tag = GameData.Tags.WATER_SOURCE_TAG},
        {label = "Nearest Oxygen Tank", tag = GameData.Tags.OXYGEN_TANK_TAG},
        {label = "Nearest Gem Spawner", tag = GameData.Tags.GEM_SPAWNER_TAG},
        {label = "Nearest Spawned Gem", folder = GameData.GemSpawns.SPAWNED_GEMS_FOLDER},
    }

    local function resolveTargetPosition(label)
        local entry = nil
        for _, candidate in ipairs(teleportTargetEntries) do
            if candidate.label == label then
                entry = candidate
                break
            end
        end
        if not entry then
            return nil
        end
        local character, humanoid, rootPart = getCharacter()
        local origin = rootPart and rootPart.Position or Vector3.new(0, 0, 0)
        local candidates = {}
        if entry.tag then
            candidates = collectionService:GetTagged(entry.tag)
        elseif entry.folder then
            local folder = resolve(workspaceService, entry.folder)
            if folder then
                candidates = folder:GetChildren()
            end
        end
        local bestPosition = nil
        local bestDistance = nil
        for _, instance in ipairs(candidates) do
            local position = nil
            if instance:IsA("BasePart") then
                position = instance.Position
            elseif instance:IsA("Model") then
                local ok, pivot = pcall(function()
                    return instance:GetPivot()
                end)
                if ok then
                    position = pivot.Position
                end
            end
            if position then
                local distance = (position - origin).Magnitude
                if not bestDistance or distance < bestDistance then
                    bestDistance = distance
                    bestPosition = position
                end
            end
        end
        return bestPosition
    end

    local function onInputBegan(input, gameProcessed)
        if gameProcessed or not state.clickDestination then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local camera = workspaceService.CurrentCamera
        if not camera then
            return
        end
        local ray = nil
        if input.UserInputType == Enum.UserInputType.Touch then
            ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
        else
            local mouseLocation = userInputService:GetMouseLocation()
            ray = camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
        end
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        local character = localPlayer.Character
        if character then
            raycastParams.FilterDescendantsInstances = {character}
        end
        local result = workspaceService:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
        if not result then
            notify("No valid destination", "No valid destination", 4)
            return
        end
        local _, humanoid, rootPart = getCharacter()
        local lift = 3
        if humanoid and rootPart then
            lift = humanoid.HipHeight + rootPart.Size.Y / 2
        end
        local destination = result.Position + Vector3.new(0, lift, 0)
        showMarker(destination)
        submitJob({
            owner = "ManualClick",
            priority = Priority.ManualClick,
            target = destination,
            timeout = state.moveTimeout,
            run = function(job)
                local arrived = moveTo(destination, {
                    timeout = state.moveTimeout,
                    cancelled = function()
                        return job.cancelled
                    end,
                })
                state.lastMoveResult = arrived and "Arrived" or "Failed"
                hideMarker()
            end,
        })
    end

    local statisticsTab = Window:CreateTab("Statistics", 0)
    table.insert(tabs, statisticsTab)
    statisticsTab:CreateSection({Name = "Live Player Data", Description = "Read-only leaderstats and attribute view"})
    local _, _, _, leaderstatsParagraphController = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
    leaderstatsController = leaderstatsParagraphController
    local _, _, _, attributesParagraphController = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
    attributesController = attributesParagraphController

    local upgradesTab = Window:CreateTab("Upgrades", 0)
    table.insert(tabs, upgradesTab)
    upgradesTab:CreateSection({Name = "Upgrade Purchase", Description = "buyUpgrade fired with verified id values only"})
    upgradesTab:CreateDropdown({
        Name = "Upgrade",
        Description = "Session upgrades and perks observed in the spy log, built from GameData",
        Options = GameData.UpgradeOrder,
        CurrentOption = GameData.UpgradeOrder[1],
        MultipleOptions = false,
        Flag = flagName("Upgrade"),
        Callback = function(selection)
            state.selectedUpgrade = normalizeOption(selection)
        end,
    })
    local _, _, _, upgradeInfoParagraphController = upgradesTab:CreateParagraph({Title = "Upgrade Info", Content = "No data"})
    upgradeInfoController = upgradeInfoParagraphController
    upgradesTab:CreateButton({
        Name = "Buy Selected Upgrade",
        Description = "Fires buyUpgrade once with the selected id after confirmation; the server validates cost",
        Interact = "Buy",
        Callback = function()
            if not debounce("BuyUpgrade", 0.5) then
                return
            end
            local upgradeId = state.selectedUpgrade
            Gui:ConfirmationAction({
                Title = "Buy Upgrade",
                Message = "Spend currency on " .. tostring(upgradeId) .. "? Costs are not in the provided files and the server will validate.",
                ConfirmText = "Buy",
                CancelText = "Cancel",
                OnConfirm = function()
                    buyUpgradeOnce(upgradeId)
                end,
                OnCancel = function() end,
            })
        end,
    })

    local progressTab = Window:CreateTab("Progress", 0)
    table.insert(tabs, progressTab)
    progressTab:CreateSection({Name = "Progression", Description = "Verified one-shot actions and the master chain"})
    local _, _, _, nextGoalParagraphController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
    nextGoalController = nextGoalParagraphController
    progressTab:CreateButton({
        Name = "Complete Tutorial",
        Description = "Fires completeTutorial with no arguments, exactly as observed in the spy log",
        Interact = "Complete",
        Callback = function()
            if not debounce("CompleteTutorial", 1) then
                return
            end
            completeTutorialOnce()
        end,
    })
    progressTab:CreateButton({
        Name = "Claim Leave Spin",
        Description = "Invokes claimLeaveSpin with the observed argument 0; reward semantics are unverified",
        Interact = "Claim",
        Callback = function()
            if not debounce("ClaimLeaveSpin", 1) then
                return
            end
            Gui:ConfirmationAction({
                Title = "Claim Leave Spin",
                Message = "Send claimLeaveSpin(0) as observed in the spy log?",
                ConfirmText = "Claim",
                CancelText = "Cancel",
                OnConfirm = function()
                    claimLeaveSpinOnce()
                end,
                OnCancel = function() end,
            })
        end,
    })
    toggleObjects.AutoTutorial = progressTab:CreateToggle({
        Name = "Auto Tutorial",
        Description = "Sends completeTutorial once per session using the verified no-argument call",
        Flag = flagName("AutoTutorial"),
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoTutorial", enabled, function()
                return loopInterval(RemoteSchema.CompleteTutorial.minInterval)
            end, completeTutorialOnce)
        end,
    })
    toggleObjects.AutoLeaveSpin = progressTab:CreateToggle({
        Name = "Auto Leave Spin",
        Description = "Sends claimLeaveSpin(0) once per session using the observed argument",
        Flag = flagName("AutoLeaveSpin"),
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoLeaveSpin", enabled, function()
                return loopInterval(RemoteSchema.ClaimLeaveSpin.minInterval)
            end, claimLeaveSpinOnce)
        end,
    })
    toggleObjects.AutoProgress = progressTab:CreateToggle({
        Name = "Auto Progress",
        Description = "Runs the verified chain: tutorial then leave spin; upgrade purchases stay manual because costs are unverified",
        Flag = flagName("AutoProgress"),
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AutoProgress", enabled, function()
                return loopInterval(RemoteSchema.CompleteTutorial.minInterval)
            end, autoProgressStep)
        end,
    })

    local teleportTab = Window:CreateTab("Teleport", 0)
    table.insert(tabs, teleportTab)
    teleportTab:CreateSection({Name = "Targets", Description = "Locations from verified CollectionService tags and folders"})
    local targetOptions = {}
    for _, entry in ipairs(teleportTargetEntries) do
        table.insert(targetOptions, entry.label)
    end
    teleportTab:CreateDropdown({
        Name = "Teleport Target",
        Description = "Target resolved from GameData.Tags and GameData.GemSpawns at action time",
        Options = targetOptions,
        CurrentOption = targetOptions[1],
        MultipleOptions = false,
        Flag = flagName("TeleportTarget"),
        Callback = function(selection)
            state.selectedTarget = normalizeOption(selection)
        end,
    })
    teleportTab:CreateDropdown({
        Name = "Movement Method",
        Description = "How the movement engine carries the character to a destination",
        Options = {"Teleport", "Tween", "Click To Move"},
        CurrentOption = "Teleport",
        MultipleOptions = false,
        Flag = flagName("MovementMethod"),
        Callback = function(selection)
            state.movementMethod = normalizeOption(selection)
        end,
    })
    teleportTab:CreateSection({Name = "Movement Options", Description = "Click destination, marker, and pathfinding switches"})
    toggleObjects.ClickDestination = teleportTab:CreateToggle({
        Name = "Click Destination",
        Description = "When ON, the next screen click or tap submits a highest-priority movement job",
        Flag = flagName("ClickDestination"),
        CurrentValue = false,
        Callback = function(enabled)
            state.clickDestination = enabled
            if not enabled then
                for index = #movementQueue, 1, -1 do
                    if movementQueue[index].owner == "ManualClick" then
                        table.remove(movementQueue, index)
                    end
                end
                hideMarker()
            end
        end,
    })
    toggleObjects.ShowMarker = teleportTab:CreateToggle({
        Name = "Show Destination Marker",
        Description = "Shows a small neon marker at the clicked destination until arrival or cancel",
        Flag = flagName("ShowMarker"),
        CurrentValue = true,
        Callback = function(enabled)
            state.showMarker = enabled
            if not enabled then
                hideMarker()
            end
        end,
    })
    toggleObjects.UsePathfinding = teleportTab:CreateToggle({
        Name = "Use Pathfinding",
        Description = "Follows PathfindingService waypoints during Click To Move only",
        Flag = flagName("UsePathfinding"),
        CurrentValue = false,
        Callback = function(enabled)
            state.usePathfinding = enabled
        end,
    })
    teleportTab:CreateSlider({
        Name = "Tween Speed",
        Description = "Studs per second used by the Tween method and the walking fallback",
        Range = {10, 200},
        Increment = 5,
        CurrentValue = 60,
        Suffix = " studs/s",
        Flag = flagName("TweenSpeed"),
        Callback = function(value)
            state.tweenSpeed = value
        end,
    })
    teleportTab:CreateSlider({
        Name = "Arrival Distance",
        Description = "Distance in studs at which a movement job counts as arrived",
        Range = {1, 20},
        Increment = 1,
        CurrentValue = 4,
        Suffix = " studs",
        Flag = flagName("ArrivalDistance"),
        Callback = function(value)
            state.arrivalDistance = value
        end,
    })
    teleportTab:CreateSlider({
        Name = "Move Timeout",
        Description = "Seconds before a movement job is cancelled",
        Range = {3, 60},
        Increment = 1,
        CurrentValue = 12,
        Suffix = " s",
        Flag = flagName("MoveTimeout"),
        Callback = function(value)
            state.moveTimeout = value
        end,
    })
    teleportTab:CreateButton({
        Name = "Move To Selected",
        Description = "Submits one scheduler job toward the selected verified target",
        Interact = "Move",
        Callback = function()
            if not debounce("MoveToSelected", 0.5) then
                return
            end
            local label = state.selectedTarget
            local position = resolveTargetPosition(label)
            if not position then
                notify("No target", "No verified target instance found for " .. tostring(label), 4)
                return
            end
            submitJob({
                owner = "Teleport",
                priority = Priority.Teleport,
                target = label,
                timeout = state.moveTimeout,
                run = function(job)
                    local arrived = moveTo(position, {
                        timeout = state.moveTimeout,
                        cancelled = function()
                            return job.cancelled
                        end,
                    })
                    state.lastMoveResult = arrived and "Arrived" or "Failed"
                end,
            })
        end,
    })
    teleportTab:CreateButton({
        Name = "Cancel Movement",
        Description = "Cancels the pending manual click job and the current manual movement",
        Interact = "Cancel",
        Callback = function()
            for index = #movementQueue, 1, -1 do
                local owner = movementQueue[index].owner
                if owner == "ManualClick" or owner == "Teleport" then
                    table.remove(movementQueue, index)
                end
            end
            if currentJob and (currentJob.owner == "ManualClick" or currentJob.owner == "Teleport") then
                currentJob.cancelled = true
            end
            hideMarker()
        end,
    })
    local _, _, _, movementStatusParagraphController = teleportTab:CreateParagraph({Title = "Movement Status", Content = "State: Idle"})
    movementStatusController = movementStatusParagraphController

    local utilsTab = Window:CreateTab("Utils", 0)
    table.insert(tabs, utilsTab)
    utilsTab:CreateSection({Name = "Framework", Description = "Global controls and runtime status"})
    utilsTab:CreateSlider({
        Name = "Loop Delay",
        Description = "Base seconds between automation ticks; never below a remote minInterval",
        Range = {0.1, 5},
        Increment = 0.1,
        CurrentValue = 0.5,
        Suffix = " s",
        Flag = flagName("LoopDelay"),
        Callback = function(value)
            state.loopDelay = value
        end,
    })
    toggleObjects.AntiAfk = utilsTab:CreateToggle({
        Name = "Anti AFK",
        Description = "Uses the executor VirtualUser when available to prevent idle kicks; guarded by pcall",
        Flag = flagName("AntiAfk"),
        CurrentValue = false,
        Callback = function(enabled)
            setLoop("AntiAfk", enabled, function()
                return 60
            end, function()
                local ok, virtualUser = pcall(function()
                    return game:GetService("VirtualUser")
                end)
                if ok and virtualUser then
                    pcall(function()
                        virtualUser:CaptureController()
                        virtualUser:ClickButton2(Vector2.new())
                    end)
                end
            end)
        end,
    })
    utilsTab:CreateButton({
        Name = "Stop All Automation",
        Description = "Turns off every automation toggle, bumps every generation, and clears the movement queue",
        Interact = "Stop All",
        Callback = function()
            for _, toggle in pairs(toggleObjects) do
                pcall(function()
                    toggle:Set(false)
                end)
            end
            for name in pairs(generation) do
                generation[name] = generation[name] + 1
            end
            table.clear(movementQueue)
            if currentJob then
                currentJob.cancelled = true
            end
            table.clear(characterRegistrations)
            hideMarker()
            setLoop("StatisticsRefresh", true, function()
                return 0.6
            end, refreshStatistics)
            setLoop("MovementScheduler", true, function()
                return 0.1
            end, schedulerStep)
            setLoop("CharacterController", true, function()
                return 0.5
            end, characterControllerStep)
        end,
    })
    utilsTab:CreateButton({
        Name = "Force Status Refresh",
        Description = "Marks the statistics panels dirty so they rebuild on the next refresh tick",
        Interact = "Refresh",
        Callback = function()
            state.statsDirty = true
        end,
    })
    local _, _, _, runtimeParagraphController = utilsTab:CreateParagraph({Title = "Runtime Status", Content = "No data"})
    runtimeController = runtimeParagraphController

    local experimentalTab = Window:CreateTab("Experimental", 0)
    table.insert(tabs, experimentalTab)
    experimentalTab:CreateSection({Name = "Unverified Automations", Description = "Controls blocked by missing evidence; they notify only"})
    autoBuyToggle = experimentalTab:CreateToggle({
        Name = "Auto Buy Selected",
        Description = "Blocked: upgrade costs and max levels are not in the provided files, so affordability cannot be checked before firing",
        Flag = flagName("AutoBuy"),
        CurrentValue = false,
        Callback = function(enabled)
            if enabled then
                notify("Unverified", "Unverified: needs more data", 4)
                if autoBuyToggle then
                    autoBuyToggle:Set(false)
                end
            end
        end,
    })
    experimentalTab:CreateSection({Name = "Client Overrides", Description = "Changes applied locally; the server may reject or desync them"})
    experimentalTab:CreateSlider({
        Name = "Walk Speed",
        Description = "Requested WalkSpeed used by the override; the game formula is CharacterWalkSpeed plus upgrade level",
        Range = {8, 120},
        Increment = 1,
        CurrentValue = 16,
        Suffix = " studs/s",
        Flag = flagName("WalkSpeed"),
        Callback = function(value)
            state.walkSpeedOverride = value
            if characterRegistrations.WalkSpeedOverride then
                registerCharacter("WalkSpeedOverride", {walkSpeed = value})
            end
        end,
    })
    toggleObjects.WalkSpeedOverride = experimentalTab:CreateToggle({
        Name = "Walk Speed Override",
        Description = "Risk: client-side WalkSpeed change can desync with server movement validation and may be reset or flagged",
        Flag = flagName("WalkSpeedOverride"),
        CurrentValue = false,
        Callback = function(enabled)
            if enabled then
                registerCharacter("WalkSpeedOverride", {walkSpeed = state.walkSpeedOverride})
            else
                unregisterCharacter("WalkSpeedOverride")
            end
        end,
    })

    localPlayer:WaitForChild("leaderstats", 5)
    rebuildStatListeners()
    addConnection(localPlayer.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then
            rebuildStatListeners()
            state.statsDirty = true
        end
    end))
    addConnection(localPlayer.ChildRemoved:Connect(function(child)
        if child.Name == "leaderstats" then
            rebuildStatListeners()
            state.statsDirty = true
        end
    end))
    addConnection(localPlayer.AttributeChanged:Connect(function()
        state.statsDirty = true
    end))
    addConnection(localPlayer.CharacterAdded:Connect(function()
        originalWalkSpeed = nil
        state.statsDirty = true
    end))
    addConnection(userInputService.InputBegan:Connect(onInputBegan))

    for _, signalName in ipairs({"PurchasedSignal", "SyncStateSignal"}) do
        local remote = resolvedRemotes[signalName]
        if remote and remote:IsA("RemoteEvent") then
            addConnection(remote.OnClientEvent:Connect(function()
                state.statsDirty = true
            end))
        end
    end

    setLoop("StatisticsRefresh", true, function()
        return 0.6
    end, refreshStatistics)
    setLoop("MovementScheduler", true, function()
        return 0.1
    end, schedulerStep)
    setLoop("CharacterController", true, function()
        return 0.5
    end, characterControllerStep)

    local foundCount = 0
    local missingNames = {}
    for remoteName, remote in pairs(resolvedRemotes) do
        if remote then
            foundCount = foundCount + 1
        elseif #missingNames < 3 then
            table.insert(missingNames, remoteName)
        end
    end
    local missingCount = 5 - foundCount
    local startupText = "Remotes found: " .. foundCount .. "/5, missing: " .. missingCount
    if #missingNames > 0 then
        startupText = startupText .. " (" .. table.concat(missingNames, ", ") .. ")"
    end
    notify("Framework", startupText, 6)

    local function unload()
        for name in pairs(generation) do
            generation[name] = generation[name] + 1
        end
        for _, toggle in pairs(toggleObjects) do
            pcall(function()
                toggle:Set(false)
            end)
        end
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        for _, connection in ipairs(statConnections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(connections)
        table.clear(statConnections)
        table.clear(movementQueue)
        if currentJob then
            currentJob.cancelled = true
            currentJob = nil
        end
        if activeTween then
            pcall(function()
                activeTween:Cancel()
                activeTween:Destroy()
            end)
            activeTween = nil
        end
        if markerPart then
            pcall(function()
                markerPart:Destroy()
            end)
            markerPart = nil
        end
        table.clear(characterRegistrations)
        local character, humanoid = getCharacter()
        if humanoid and originalWalkSpeed then
            pcall(function()
                humanoid.WalkSpeed = originalWalkSpeed
            end)
        end
        originCFrame = nil
    end

    return {Tabs = tabs, Unload = unload}
end

return Framework