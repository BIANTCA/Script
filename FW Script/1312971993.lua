local Framework = {}
local PREFIX = "SS_"
local _controller = nil

local RARITY_INFO = {
    {Name = "Common"},
    {Name = "Uncommon"},
    {Name = "Rare"},
    {Name = "Epic"},
    {Name = "Legendary"},
    {Name = "Mythic", LengthMulti = 1.3, PetXP = 10},
    {Name = "Godly", LengthMulti = 1.6, PetXP = 35},
    {Name = "Demonic", LengthMulti = 2, PetXP = 100},
    {Name = "Astral", LengthMulti = 3, PetXP = 350}
}

local EGG_NAMES = {
    "A Egg","B Egg","C Egg","D Egg","E Egg","F Egg","G Egg","H Egg","I Egg","J Egg","K Egg","L Egg","M Egg",
    "N Egg","O Egg","P Egg","Q Egg","R Egg","S Egg","T Egg","U Egg","V Egg","W Egg","X Egg","Y Egg","Z Egg",
    "AA Egg","AB Egg","AC Egg","AD Egg","AE Egg","AF Egg","AG Egg","AH Egg","AI Egg","AJ Egg","AK Egg","AL Egg",
    "AM Egg","AN Egg","AO Egg","AP Egg","AQ Egg","AR Egg","AS Egg","AT Egg","AU Egg","AV Egg","AW Egg","AX Egg","AZ Egg",
    "BA Egg","BB Egg","BC Egg","BD Egg","BE Egg","BF Egg","BG Egg","BH Egg","BI Egg","BK Egg","BL Egg","BM Egg",
    "BN Egg","BO Egg","BP Egg","BQ Egg","BR Egg","BS Egg","BT Egg","BU Egg","BV Egg","BW Egg","BX Egg","BZ Egg",
    "CA Egg","CB Egg","CC Egg","CD Egg","CE Egg","CF Egg","CG Egg","CH Egg","CI Egg","CJ Egg","CK Egg","CL Egg",
    "CM Egg","CN Egg","CO Egg","CP Egg","CQ Egg","CR Egg","CS Egg","CT Egg","CU Egg","CV Egg","CW Egg","CX Egg","CY Egg","CZ Egg",
    "DA Egg","DB Egg","DC Egg","DD Egg","DE Egg","DF Egg","DG Egg","DH Egg","DI Egg","DJ Egg","DK Egg","DL Egg",
    "DM Egg","DN Egg","DO Egg","DP Egg","DQ Egg","DR Egg","DS Egg","DT Egg","DU Egg","DV Egg","DW Egg","DX Egg","DY Egg","DZ Egg",
    "EA Egg","EB Egg","EC Egg","ED Egg","EE Egg","EF Egg","EG Egg","EH Egg","EI Egg","EJ Egg","EK Egg","EL Egg",
    "EM Egg","EN Egg","EO Egg","EP Egg","EQ Egg","ER Egg","ES Egg","ET Egg","EU Egg","EV Egg","EW Egg","EX Egg","EY Egg","EZ Egg",
    "FA Egg","FB Egg","FC Egg","FD Egg","FE Egg","FF Egg","FG Egg","FH Egg","FI Egg","FJ Egg","FK Egg","FL Egg",
    "FM Egg","FN Egg","FO Egg","FP Egg","FQ Egg","FR Egg","FS Egg","FT Egg","FU Egg","FV Egg","FW Egg","FX Egg","FY Egg","FZ Egg",
    "GA Egg","GB Egg","GC Egg","GD Egg","GE Egg","GF Egg","GG Egg","GH Egg","GI Egg","GJ Egg","GK Egg","GL Egg",
    "GM Egg","GN Egg","GO Egg","GP Egg","GQ Egg","GR Egg","GS Egg","GT Egg","GU Egg","GV Egg","GW Egg","GX Egg","GY Egg","GZ Egg",
    "HA Egg","HB Egg","HC Egg","HD Egg","HE Egg","HF Egg","HG Egg","HH Egg","HI Egg",
    "Alpha Egg","America Egg","Ancient","Basic Egg","Bingo Egg","Birthday Egg","Boris Egg","British Egg","Bruh Egg","Business Egg",
    "Candy Egg","Casca Egg","Christmas Egg","Class Egg","Cow Egg","Cringe Egg","Cursed Egg","Diamond Egg","Dog Egg","Dominus Egg",
    "Dragon Egg","Easter Egg","Easy Egg","Egg Egg","Egg of life","Erick Egg","Femto Egg","Fire Egg","Flame Egg","Food Egg",
    "Glory Egg","Golden Egg","Griffith Egg","Guts Egg","Halloween","Heart Egg","Henry Egg","Ice Egg","Lazy Dev Egg","Matrix Egg",
    "Nature Egg","Onetap Egg","Ooga Egg","Phantom Egg","Piggy Egg","Pink Egg","Pippin Egg","Premium Egg","Puppet Egg","Reaper Egg",
    "Reinforced Egg","Round Egg","Ruby Egg","Rushed Egg","Shadow Egg","Silver Egg","Snow Egg","Square Egg","Star Egg","Swag Egg",
    "Switch Egg","Thanksgiving Egg","Triangle Egg","Valentine Egg","Valk Egg","Water Egg","Winter Egg","Wooden Egg"
}
table.sort(EGG_NAMES)

local CLASS_FALLBACK = {
    "Noob","Apprentice","Soldier","Paladin","Assassin","Warrior","Warlord","Berserker","Saber","Cyborg",
    "Master","Titan","Phantom","Shadow","Ghoul","Tempest","Elementalist","Beast","Dark Ninja","Warlock",
    "Overlord","Demigod","ArchAngel","Wraith","Deity","Nemesis","Executioner","Terminator","Colossus","Zeus",
    "Elf","Santa","Corruptor","Prestige","Caster","Cyclops","King","Hacker","Angel","Minotaur",
    "Cerberus","Yeti","Samurai","Baron","Detective","Red Baron","Witch","Gladiator","Purple Baron","Guard",
    "Shadow Titan","Superhuman","Brain","Shadow Guard","Shadow Gladiator","Red Elf","Gingerbread","Ninja Warrior","Snowman","Lord Of Death",
    "Demonic","Alien","Ghost","Dracula","Golem","Dragon","Spirit","Pharaoh","Mummy","Ape",
    "Robot","Goblin","Techno","Golden Warrior","Golden Royalty","Demonic Imp","Anubis","Illuminati","Hydra","Skeleton",
    "Supervillain","Dark Slayer","Dark Spider","Troll","Shark","Pirate","Kraken","Genie","Cobra","Sphinx",
    "Dark Witch","Knight","Chimera","Kitsune","Odin","Cowboy","Undead","Satyr","Hermes","Hades",
    "Faun","Giant","Ignivar","Aviator","Astronaut","Poseidon","Fallen Angel","Gargoyle","Necromancer","Sentinel",
    "Reaper","Fireborn","Valkyrie","Werewolf","Athena","Oni","Wendigo","Frankenstein","Scarecrow","Headless Horseman",
    "Doombringer","Skull Emperor","Crescent Imperion","Clockwork","Leviathan","Trooper","Medusa","Krampus","Rudolph","Mrs Claus",
    "Fairy","Dryad","Titanoboa","Megalodon","Mage","Juggernaut","Omen","Quinotaur","Sorcerer","Emperor",
    "Poltergeist","Helios","Chaos Omen","Cursed Satyr","Apollo","Banshee","Viking","Sasquatch","Cupid","Mecha",
    "Fallen Reaper","Ogre","Chaos Emperor","Wildebeest","Green Baron","Cursed Mecha","Torch","Moai","Cursed Mage","Icarus",
    "Fallen Guard","Shadow Caster","Chaos Reaper","Centaur","Fallen King","Cursed Mummy","Agent","Golden Deity","Cyber Warlord","Electro",
    "Nova","Lifeguard","Radiance","Mermaid","Sand Guardian","Surfer","Cerulean","Diver","Combat Pilot","Patriot",
    "Retro Warrior","Mad Scientist","Shade","Shapeshifter","Jester","Enchanted Overlord","Martian","Viper","Thief","Toxic Reaper",
    "Crimson Beast","Abyssus","Chilled King","Oblivion","Zenith","Voyager","Spade","Goliath","Bat","Weeping Angel",
    "Underworld Gladiator","Weeping Demon","Apocalyptic Cyclops","Nullvoid","Cursed Wendigo","Eclipsed King","Aurora Ronin","Obsidian Phoenix","Tidal Witch","Galactic Voyager",
    "Parasite","Scarlet Samurai","Immortal","Shadow Yeti"
}

function Framework.AddScript(Window, Gui)
    if _controller then return _controller end

    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualUser = game:GetService("VirtualUser")
    local LocalPlayer = Players.LocalPlayer

    local function resolve(root, ...)
        local cur = root
        for _, name in ipairs({...}) do
            cur = cur and cur:FindFirstChild(name)
            if not cur then return nil end
        end
        return cur
    end

    local function trim(s)
        return (tostring(s):gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local Events = resolve(ReplicatedStorage, "Events")
    local SwingSaber = resolve(Events, "SwingSaber")
    local SellStrength = resolve(Events, "SellStrength")
    local UIAction = resolve(Events, "UIAction")
    local Modules = resolve(ReplicatedStorage, "Modules")

    local ItemInfo, PetsInfo, InfiniteMath, NumberFormat
    pcall(function() local m = resolve(Modules, "ItemInfo") if m then ItemInfo = require(m) end end)
    pcall(function() local m = resolve(Modules, "PetsInfo") if m then PetsInfo = require(m) end end)
    pcall(function() local m = resolve(Modules, "InfiniteMath") if m then InfiniteMath = require(m) end end)
    pcall(function() local m = resolve(Modules, "NumberFormatModule") if m then NumberFormat = require(m) end end)

    local function fire(remote, ...)
        if not remote then return false, "missing remote" end
        if remote:IsA("RemoteEvent") then
            return pcall(remote.FireServer, remote, ...)
        elseif remote:IsA("RemoteFunction") then
            return pcall(remote.InvokeServer, remote, ...)
        end
        return false, "wrong type"
    end

    local function toBig(v)
        if v == nil or not InfiniteMath then return nil end
        local ok, result = pcall(function()
            if type(v) == "string" and tonumber(v) == nil and NumberFormat then
                local n = NumberFormat.StringToNumber(v)
                if n then return InfiniteMath.new(n) end
            end
            return InfiniteMath.new(v)
        end)
        if ok then return result end
        return nil
    end

    local function getCurrency(name)
        local attr = LocalPlayer:GetAttribute(name)
        if attr ~= nil then return toBig(attr) end
        for _, c in ipairs(LocalPlayer:GetChildren()) do
            if c:IsA("Folder") then
                local v = c:FindFirstChild(name)
                if v and v:IsA("ValueBase") then return toBig(v.Value) end
            end
        end
        return nil
    end

    local classOrder, classData = {}, {}
    if ItemInfo and ItemInfo.Classes_Order and ItemInfo.Classes then
        for i, name in ipairs(ItemInfo.Classes_Order) do
            classOrder[i] = name
            classData[name] = ItemInfo.Classes[name]
        end
    else
        for i, name in ipairs(CLASS_FALLBACK) do
            classOrder[i] = name
        end
    end

    local classIndexByName = {}
    for i, name in ipairs(classOrder) do
        classIndexByName[trim(name):lower()] = i
    end

    local function getClassValue()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local v = ls and ls:FindFirstChild("Class")
        if v and v:IsA("ValueBase") then return v.Value end
        return nil
    end

    local function getCurrentClassIndex()
        local val = getClassValue()
        if val == nil then return nil end
        if type(val) == "number" then return val end
        local n = tonumber(val)
        if n then return n end
        return classIndexByName[trim(val):lower()]
    end

    local function getNextClassInfo()
        local idx = getCurrentClassIndex()
        if not idx then return nil, nil, nil end
        local name = classOrder[idx + 1]
        if not name then return idx, nil, nil end
        local d = classData[name]
        return idx, name, d and d.Price or nil
    end

    local function buyClassStep(alive)
        if #classOrder == 0 then return end
        for _ = 1, 25 do
            if alive and not alive() then return end
            local before = getCurrentClassIndex()
            if not before then return end
            local nextName = classOrder[before + 1]
            if not nextName then return end
            local d = classData[nextName]
            local price = d and toBig(d.Price) or nil
            if price then
                local coins = getCurrency("Coins")
                if coins and coins < price then return end
            end
            fire(UIAction, "BuyClass", nextName)
            task.wait(0.2)
            local after = getCurrentClassIndex()
            if not after or after <= before then return end
        end
    end

    local eggList, eggPriceByName = {}, {}
    if PetsInfo and PetsInfo.PetShopInfo then
        for _, e in ipairs(PetsInfo.PetShopInfo) do
            if e.Currency ~= "Robux" then
                table.insert(eggList, {Name = e.EggName, Price = e.Price})
                eggPriceByName[trim(e.EggName)] = e.Price
            end
        end
    end

    local eggIndex = 1
    local selectedEgg = "Basic Egg"
    local eggMode = "Selected Egg"
    local eggsPerTick = 1
    local eggInfo

    local function updateEggInfo()
        if not eggInfo then return end
        local raw = eggPriceByName[selectedEgg]
        local p = raw and toBig(raw) or nil
        local crowns = getCurrency("Crowns")
        local afford = "unknown"
        if p and crowns then
            afford = (crowns >= p) and "yes" or "no"
        end
        eggInfo:SetContent(string.format(
            "Egg: %s\nMode: %s\nShop Price: %s\nAffordable: %s\nPer Tick: %d\nOptions: %d",
            selectedEgg, eggMode, p and tostring(p) or "not in shop", afford, eggsPerTick, #EGG_NAMES
        ))
    end

    local function buyEggStep(alive)
        if #eggList == 0 then return end
        for _ = 1, 10 do
            if alive and not alive() then return end
            local entry = eggList[eggIndex]
            if not entry then return end
            local price = toBig(entry.Price)
            if price == nil or price <= toBig(0) then
                eggIndex = eggIndex + 1
            else
                local money = getCurrency("Crowns")
                if money then
                    if money >= price then
                        fire(UIAction, "BuyEgg", entry.Name)
                        eggIndex = eggIndex + 1
                        task.wait(0.15)
                    else
                        return
                    end
                else
                    fire(UIAction, "BuyEgg", entry.Name)
                    eggIndex = eggIndex + 1
                    task.wait(0.15)
                end
            end
        end
    end

    local function buySelectedEggStep(alive)
        if not selectedEgg or selectedEgg == "" then return end
        local raw = eggPriceByName[selectedEgg]
        local price = raw and toBig(raw) or nil
        for _ = 1, eggsPerTick do
            if alive and not alive() then return end
            if price then
                local money = getCurrency("Crowns")
                if money and money < price then return end
            end
            fire(UIAction, "BuyEgg", selectedEgg)
            task.wait(0.15)
        end
    end

    local function eggLoop(alive)
        if eggMode == "Progressive" then
            buyEggStep(alive)
        else
            buySelectedEggStep(alive)
        end
    end

    local function buyAllCoins(action)
        local money = getCurrency("Coins")
        if money == nil or money > toBig(0) then
            fire(UIAction, action)
        end
    end

    local loopDelay = 1.0
    local walkSpeed, jumpPower = 16, 50

    local generation, connections = {}, {}

    local function setLoop(name, state, interval, fn)
        generation[name] = (generation[name] or 0) + 1
        if not state then return end
        local mine = generation[name]
        local function alive() return generation[name] == mine end
        task.spawn(function()
            while alive() do
                local ok, err = pcall(fn, alive)
                if not ok then warn("[" .. name .. "] " .. tostring(err)) end
                task.wait(interval)
            end
        end)
    end

    local function applyMovement()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = walkSpeed
            hum.JumpPower = jumpPower
        end
    end

    table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        applyMovement()
    end))

    local Farm = Window:CreateTab("Auto Farm", 4483362458)
    local Bypass = Window:CreateTab("Skip/Bypass", 4483362458)
    local Utils = Window:CreateTab("Utils", 4483362458)

    Farm:CreateSection("Settings")
    Farm:CreateSlider({
        Name = "Loop Delay",
        Range = {1, 50},
        Increment = 1,
        CurrentValue = 10,
        Suffix = "x0.1s",
        Flag = PREFIX .. "LoopDelay",
        Callback = function(v) loopDelay = v * 0.1 end
    })

    Farm:CreateSection("Core Loop")
    Farm:CreateToggle({
        Name = "Auto Swing",
        Description = "Spams SwingSaber remote",
        Flag = PREFIX .. "AutoSwing",
        CurrentValue = false,
        Callback = function(state)
            setLoop("Swing", state, math.max(0.1, loopDelay * 0.5), function()
                fire(SwingSaber)
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Sell",
        Description = "Sells strength for coins",
        Flag = PREFIX .. "AutoSell",
        CurrentValue = false,
        Callback = function(state)
            setLoop("Sell", state, loopDelay, function()
                local s = getCurrency("Strength")
                if s == nil or s > toBig(0) then
                    fire(SellStrength)
                end
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Best Pets",
        Description = "Equips best pets and combines duplicates",
        Flag = PREFIX .. "AutoBestPets",
        CurrentValue = false,
        Callback = function(state)
            setLoop("BestPets", state, math.max(2, loopDelay * 5), function()
                fire(UIAction, "EquipBestPets")
                fire(UIAction, "CombineAllPets")
            end)
        end
    })

    Farm:CreateSection("Auto Buy")
    Farm:CreateToggle({
        Name = "Auto Buy Class",
        Description = "Reads leaderstats.Class then spam buys the next class in order",
        Flag = PREFIX .. "AutoBuyClass",
        CurrentValue = false,
        Callback = function(state)
            if state and getCurrentClassIndex() == nil then
                Gui:Notify({Title = "Auto Buy Class", Content = "leaderstats.Class not found", Duration = 3})
                return
            end
            setLoop("BuyClass", state, math.max(0.2, loopDelay * 0.5), function(alive)
                buyClassStep(alive)
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Buy Weapon",
        Description = "Fires BuyAllWeapons batch remote",
        Flag = PREFIX .. "AutoBuyWeapon",
        CurrentValue = false,
        Callback = function(state)
            setLoop("BuyWeapon", state, math.max(2, loopDelay * 2), function()
                buyAllCoins("BuyAllWeapons")
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Buy DNA",
        Description = "Fires BuyAllDNAs batch remote",
        Flag = PREFIX .. "AutoBuyDNA",
        CurrentValue = false,
        Callback = function(state)
            setLoop("BuyDNA", state, math.max(2, loopDelay * 2), function()
                buyAllCoins("BuyAllDNAs")
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Buy Aura",
        Description = "Fires BuyAllAuras batch remote",
        Flag = PREFIX .. "AutoBuyAura",
        CurrentValue = false,
        Callback = function(state)
            setLoop("BuyAura", state, math.max(2, loopDelay * 2), function()
                fire(UIAction, "BuyAllAuras")
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Buy Pet Aura",
        Description = "Fires BuyAllPetAuras batch remote",
        Flag = PREFIX .. "AutoBuyPetAura",
        CurrentValue = false,
        Callback = function(state)
            setLoop("BuyPetAura", state, math.max(2, loopDelay * 2), function()
                fire(UIAction, "BuyAllPetAuras")
            end)
        end
    })
    Farm:CreateToggle({
        Name = "Auto Buy Boss Boosts",
        Description = "Fires BuyAllBossBoosts batch remote",
        Flag = PREFIX .. "AutoBuyBossBoosts",
        CurrentValue = false,
        Callback = function(state)
            setLoop("BuyBossBoosts", state, math.max(2, loopDelay * 2), function()
                fire(UIAction, "BuyAllBossBoosts")
            end)
        end
    })

    Farm:CreateSection("Egg Selection")
    Farm:CreateDropdown({
        Name = "Egg Mode",
        Options = {"Selected Egg", "Progressive"},
        CurrentOption = "Selected Egg",
        Flag = PREFIX .. "EggMode",
        Callback = function(opt)
            eggMode = type(opt) == "table" and opt[1] or opt
            updateEggInfo()
        end
    })
    Farm:CreateDropdown({
        Name = "Egg Target",
        Options = EGG_NAMES,
        CurrentOption = "Basic Egg",
        Flag = PREFIX .. "EggTarget",
        Callback = function(opt)
            selectedEgg = type(opt) == "table" and opt[1] or opt
            updateEggInfo()
        end
    })
    Farm:CreateSlider({
        Name = "Eggs Per Tick",
        Range = {1, 10},
        Increment = 1,
        CurrentValue = 1,
        Flag = PREFIX .. "EggsPerTick",
        Callback = function(v)
            eggsPerTick = v
            updateEggInfo()
        end
    })
    local _, _, _, eggInfoCtrl = Farm:CreateParagraph({
        Title = "Egg Info",
        Content = "Loading..."
    })
    eggInfo = eggInfoCtrl
    updateEggInfo()
    Farm:CreateToggle({
        Name = "Auto Buy Egg",
        Description = "Buys the selected egg, or walks the shop list in Progressive mode",
        Flag = PREFIX .. "AutoBuyEgg",
        CurrentValue = false,
        Callback = function(state)
            if state and eggMode == "Progressive" and #eggList == 0 then
                Gui:Notify({Title = "Auto Buy", Content = "PetsInfo module not found", Duration = 3})
                return
            end
            setLoop("BuyEgg", state, loopDelay, function(alive) eggLoop(alive) end)
        end
    })

    Bypass:CreateSection("Server-Side Toggles")
    Bypass:CreateButton({
        Name = "Enable Server Auto Swing",
        Interact = "Enable",
        Callback = function()
            fire(UIAction, "ChangeSetting", "AutoSwing")
            Gui:Notify({Title = "Bypass", Content = "Sent Server Auto Swing", Duration = 2})
        end
    })
    Bypass:CreateButton({
        Name = "Enable Server Auto Farm",
        Interact = "Enable",
        Callback = function()
            fire(UIAction, "ChangeSetting", "AutoFarmingMobs")
            Gui:Notify({Title = "Bypass", Content = "Sent Server Auto Farm", Duration = 2})
        end
    })

    Bypass:CreateSection("Buy All Now")
    Bypass:CreateButton({
        Name = "Buy Next Class Now",
        Interact = "Buy",
        Callback = function()
            local idx, name = getNextClassInfo()
            if not name then
                Gui:Notify({Title = "Class", Content = "No next class found", Duration = 2})
                return
            end
            fire(UIAction, "BuyClass", name)
            Gui:Notify({Title = "Class", Content = "Sent BuyClass " .. trim(name), Duration = 2})
        end
    })
    Bypass:CreateButton({
        Name = "Buy Selected Egg Now",
        Interact = "Buy",
        Callback = function()
            fire(UIAction, "BuyEgg", selectedEgg)
            Gui:Notify({Title = "Egg", Content = "Sent BuyEgg " .. selectedEgg, Duration = 2})
        end
    })
    Bypass:CreateButton({
        Name = "Buy All Weapons Now",
        Interact = "Buy",
        Callback = function() fire(UIAction, "BuyAllWeapons") end
    })
    Bypass:CreateButton({
        Name = "Buy All DNAs Now",
        Interact = "Buy",
        Callback = function() fire(UIAction, "BuyAllDNAs") end
    })
    Bypass:CreateButton({
        Name = "Buy All Auras Now",
        Interact = "Buy",
        Callback = function() fire(UIAction, "BuyAllAuras") end
    })
    Bypass:CreateButton({
        Name = "Buy All Pet Auras Now",
        Interact = "Buy",
        Callback = function() fire(UIAction, "BuyAllPetAuras") end
    })
    Bypass:CreateButton({
        Name = "Buy All Boss Boosts Now",
        Interact = "Buy",
        Callback = function() fire(UIAction, "BuyAllBossBoosts") end
    })

    Bypass:CreateSection("Instant Actions")
    Bypass:CreateButton({
        Name = "Claim Daily Reward",
        Interact = "Claim",
        Callback = function() fire(UIAction, "ClaimDailyReward") end
    })
    Bypass:CreateButton({
        Name = "Claim Noob Daily",
        Interact = "Claim",
        Callback = function() fire(UIAction, "ClaimNoobDailyReward") end
    })
    Bypass:CreateButton({
        Name = "Equip Best Pets",
        Interact = "Equip",
        Callback = function() fire(UIAction, "EquipBestPets") end
    })
    Bypass:CreateButton({
        Name = "Combine All Pets",
        Interact = "Combine",
        Callback = function() fire(UIAction, "CombineAllPets") end
    })
    Bypass:CreateButton({
        Name = "Stop Auto Hatching",
        Interact = "Stop",
        Callback = function() fire(UIAction, "StopAutoHatching") end
    })
    Bypass:CreateButton({
        Name = "Set Region Loaded",
        Interact = "Set",
        Callback = function() fire(UIAction, "SetRegionLoaded") end
    })

    Utils:CreateSection("Movement")
    Utils:CreateSlider({
        Name = "WalkSpeed",
        Range = {16, 200},
        Increment = 1,
        CurrentValue = 16,
        Flag = PREFIX .. "WalkSpeed",
        Callback = function(v)
            walkSpeed = v
            applyMovement()
        end
    })
    Utils:CreateSlider({
        Name = "JumpPower",
        Range = {50, 200},
        Increment = 1,
        CurrentValue = 50,
        Flag = PREFIX .. "JumpPower",
        Callback = function(v)
            jumpPower = v
            applyMovement()
        end
    })

    Utils:CreateSection("Tools")
    local afkConn
    Utils:CreateToggle({
        Name = "Anti-AFK",
        Flag = PREFIX .. "AntiAFK",
        CurrentValue = true,
        Callback = function(v)
            if v then
                if not afkConn then
                    afkConn = LocalPlayer.Idled:Connect(function()
                        VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                        task.wait(1)
                        VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                    end)
                end
            elseif afkConn then
                afkConn:Disconnect()
                afkConn = nil
            end
        end
    })
    Utils:CreateButton({
        Name = "Reset Egg Progress",
        Interact = "Reset",
        Callback = function()
            eggIndex = 1
            Gui:Notify({Title = "Auto Buy", Content = "Egg progress reset to cheapest", Duration = 2})
        end
    })
    Utils:CreateButton({
        Name = "Refresh Egg Info",
        Interact = "Refresh",
        Callback = function()
            updateEggInfo()
            Gui:Notify({Title = "Egg", Content = "Info refreshed", Duration = 2})
        end
    })
    Utils:CreateButton({
        Name = "Print Debug Info",
        Interact = "Print",
        Callback = function()
            print("=== DEBUG INFO ===")
            print("SwingSaber:", SwingSaber and "Found" or "Missing")
            print("SellStrength:", SellStrength and "Found" or "Missing")
            print("UIAction:", UIAction and "Found" or "Missing")
            print("ItemInfo:", ItemInfo and "Loaded" or "Missing")
            print("PetsInfo:", PetsInfo and "Loaded" or "Missing")
            print("InfiniteMath:", InfiniteMath and "Loaded" or "Missing")
            print("Class Source:", (ItemInfo and ItemInfo.Classes_Order) and "Module" or "Fallback")
            print("Class Total:", #classOrder)
            for _, name in ipairs({"Strength", "Coins", "Crowns", "Diamonds"}) do
                local v = getCurrency(name)
                print(name .. ":", v and tostring(v) or "unreadable")
            end
            local rawClass = getClassValue()
            print("leaderstats.Class:", rawClass ~= nil and tostring(rawClass) or "not found")
            local idx, nextName, price = getNextClassInfo()
            print("Current Class Index:", idx or "unknown")
            print("Next Class:", nextName and trim(nextName) or "MAX")
            if price then
                local p = toBig(price)
                print("Next Class Price:", p and tostring(p) or tostring(price))
            end
            print("Egg Mode:", eggMode)
            print("Selected Egg:", selectedEgg)
            local sp = eggPriceByName[selectedEgg]
            print("Selected Egg Shop Price:", sp and tostring(toBig(sp)) or "not in shop")
            print("Egg Options:", #EGG_NAMES, "Shop Eggs:", #eggList)
            local entry = eggList[eggIndex]
            print("Progressive Next Egg:", entry and trim(entry.Name) or "DONE", "Index:", eggIndex)
            for i, r in ipairs(RARITY_INFO) do
                print(string.format("Rarity %d: %s | LengthMulti %s | PetXP %s", i, r.Name, tostring(r.LengthMulti or 1), tostring(r.PetXP or 0)))
            end
            print("Batch modes: BuyAllWeapons / BuyAllDNAs / BuyAllAuras / BuyAllPetAuras / BuyAllBossBoosts")
            print("==================")
            Gui:Notify({Title = "Debug", Content = "Printed to F9 Console", Duration = 2})
        end
    })

    _controller = {
        Tabs = { Farm = Farm, Bypass = Bypass, Utils = Utils },
        Unload = function()
            for name in pairs(generation) do
                generation[name] = (generation[name] or 0) + 1
            end
            for _, c in ipairs(connections) do
                pcall(function() c:Disconnect() end)
            end
            table.clear(connections)
            if afkConn then
                pcall(function() afkConn:Disconnect() end)
                afkConn = nil
            end
        end
    }
    return _controller
end

return Framework
