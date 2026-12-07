-- Homeless Simulator — Framework module
-- Entry point: Framework.AddScript(Window, Gui)
-- Flag prefix: "HS_"

local Framework = {}
local PREFIX = "HS_"
local _controller = nil

-- ============================================================
-- Static data (constants — no game side effects at load)
-- ============================================================

local JOBS                = {"Pengemis", "Pengamen", "Semir", "Badut"}
local MISI_PERIODS        = {"harian", "mingguan", "bulanan"}
local SLOT_ORDER          = {"Topi", "Baju", "Celana", "Sepatu", "Aksesori"}
local SLOT_VENDOR         = {Topi = "Dadang", Baju = "Ijah", Celana = "Ijah", Sepatu = "Ijah", Aksesori = "Bejo"}
local SLOT_CURRENCY       = {Topi = "Tutup Botol", Aksesori = "Tutup Botol", Baju = "Uang", Celana = "Uang", Sepatu = "Uang"}
local VENDORS             = {"Bejo", "Dadang", "Ijah"}
local VENDOR_DEFAULT_SLOT = {Bejo = "Aksesori", Dadang = "Topi"}
local SLOT_ALIAS = {
    topi = "Topi", hat = "Topi", kepala = "Topi",
    baju = "Baju", shirt = "Baju", atasan = "Baju",
    celana = "Celana", pants = "Celana", bawahan = "Celana",
    sepatu = "Sepatu", shoes = "Sepatu", alaskaki = "Sepatu",
    aksesori = "Aksesori", aksesoris = "Aksesori", accessory = "Aksesori", aks = "Aksesori"
}
local NGAMEN_BEAT         = 0.8
local NGAMEN_SCORES       = {["Perfect (2)"] = 2, ["Good (1)"] = 1}
local SELL_POS            = Vector3.new(-867.4, -296.9, 4.5)
local MAX_MOVE_DISTANCE   = 500
local REBIRTH_BASE_PRICE  = 50000
local REBIRTH_PRICE_FACTOR= 2
local REBIRTH_BONUS       = 0.25
local REBIRTH_MAX         = 40

local REGIONS = {
    ["Kampung Bantaran"] = 1, ["Pasar & Terminal"] = 2, ["Pusat Kota"] = 3,
    ["Kawasan Elit"] = 4, ["Beach Club"] = 5
}
local REGION_REBIRTH = {[1] = 0, [2] = 0, [3] = 1, [4] = 2, [5] = 4, [6] = 6}
local REGION_OPTIONS = {"Kampung Bantaran", "Pasar & Terminal", "Pusat Kota", "Kawasan Elit", "Beach Club"}

local UPGRADE_BRANCHES = {
    {id = "Rezeki",  tiers = 6, dasar = 10000, kali = 4,   special = "RejekiNomplok", specialCost = 500},
    {id = "Iba",     tiers = 6, dasar = 12000, kali = 4,   special = "SultanLewat",   specialCost = 600},
    {id = "Lantang", tiers = 5, dasar = 15000, kali = 4.5},
    {id = "Karung",  tiers = 5, dasar = 5000,  kali = 3.5},
    {id = "Loak",    tiers = 4, dasar = 15000, kali = 4},
    {id = "Kaki",    tiers = 4, dasar = 5000,  kali = 3.5}
}
local BRANCH_NAMES = {}
for _, b in ipairs(UPGRADE_BRANCHES) do table.insert(BRANCH_NAMES, b.id) end

local LUSUH = {
    {1, 2, 3}, {4, 5, 6}, {8, 10, 12}, {14, 17, 20}, {24, 28, 32}, {40, 46, 52}
}
local HARGA_RP = {
    {15000, 60000, 200000}, {300000, 600000, 1000000}, {2000000, 3000000, 5000000},
    {6000000, 8000000, 10000000}, {14000000, 18000000, 25000000}, {40000000, 55000000, 75000000}
}
local HARGA_TOPI = {
    {20, 50, 120}, {150, 250, 400}, {500, 750, 1100},
    {1400, 2000, 2800}, {3500, 5000, 7000}, {9000, 12500, 17500}
}
local HARGA_AKS = {300, 800, 1800, 3600, 7000}

local RAW_ITEMS = {
    {"TopiKoran","Topi",1,1},{"IkatSarung","Topi",1,2},{"KuplukPudar","Topi",1,3},
    {"HelmProyek","Topi",2,1},{"TopiUltah","Topi",2,2},{"CapingRobek","Topi",2,3},
    {"TopiSatpam","Topi",3,1},{"HelmOjek","Topi",3,2},{"KresekKepala","Topi",3,3},
    {"PanciPenyok","Topi",4,3},{"MahkotaKardus","Topi",5,3},
    {"TopiGolfPenyok","Topi",6,1},{"TopiPanamaBolong","Topi",6,2},{"TopiTinggiPenyok","Topi",6,3},
    {"KaosSablon","Baju",1,1},{"SingletBolong","Baju",1,2},{"KaosBelel","Baju",1,3},
    {"JaketParasut","Baju",2,1},{"SeragamSatpam","Baju",2,2},{"KemejaBolong","Baju",2,3},
    {"BatikKebesaran","Baju",3,1},{"JaketOjolPudar","Baju",3,2},{"KaosKampanye","Baju",3,3},
    {"BajuKarung","Baju",4,3},{"JasTambal","Baju",5,3},
    {"JasGolfSobek","Baju",6,1},{"GaunPestaKotor","Baju",6,2},{"TuksedoGot","Baju",6,3},
    {"CelanaKolor","Celana",1,1},{"CelanaGombrang","Celana",1,2},{"TrainingPudar","Celana",1,3},
    {"CelanaCargo","Celana",2,1},{"CelanaCingkrang","Celana",2,2},{"JeansSobek","Celana",2,3},
    {"CelanaLoreng","Celana",3,1},{"PiyamaBeruang","Celana",3,2},{"CelanaTambal","Celana",3,3},
    {"SarungCompang","Celana",4,3},{"CelanaKardus","Celana",5,3},
    {"CelanaGolfKotak","Celana",6,1},{"CelanaPesiar","Celana",6,2},{"CelanaTuksedoTambal","Celana",6,3},
    {"SandalPutus","Sepatu",1,1},{"NyekerPerban","Sepatu",1,2},{"SandalBeda","Sepatu",1,3},
    {"SepatuSekolah","Sepatu",2,1},{"SandalGunung","Sepatu",2,2},{"SepatuMangap","Sepatu",2,3},
    {"BootSawah","Sepatu",3,1},{"PantofelKelupas","Sepatu",3,2},{"SandalBotol","Sepatu",3,3},
    {"BotSebelah","Sepatu",4,3},{"SepatuKresek","Sepatu",5,3},
    {"SepatuGolfPaku","Sepatu",6,1},{"SandalHotel","Sepatu",6,2},{"PantofelBuaya","Sepatu",6,3},
    {"HandukDekil","Aksesori",1},{"RanselKarung","Aksesori",2},{"KalungTutupBotol","Aksesori",3},
    {"SelimutKoran","Aksesori",4},{"JubahSpanduk","Aksesori",5}
}
local EXCLUSIVE_ITEMS = {
    {"PapanSeikhlasnya","Aksesori",20},{"MahkotaRajaPengemis","Topi",36},
    {"KalungHarmonika","Aksesori",20},{"BandanaRocker","Topi",36},
    {"LapKanebo","Aksesori",20},{"SepatuKinclong","Sepatu",36},
    {"HidungBadut","Aksesori",20},{"WigPelangi","Topi",36}
}

-- ============================================================
-- Entry point
-- ============================================================

function Framework.AddScript(Window, Gui)
    if _controller then return _controller end

    -- ─────────────────────────────────────────────
    -- 1. Services & locals
    -- ─────────────────────────────────────────────
    local Players           = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualUser       = game:GetService("VirtualUser")
    local PathfindingService= game:GetService("PathfindingService")
    local HttpService       = game:GetService("HttpService")
    local RunService        = game:GetService("RunService")
    local Workspace         = workspace
    local localPlayer       = Players.LocalPlayer

    local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)

    -- ─────────────────────────────────────────────
    -- 2. Helpers
    -- ─────────────────────────────────────────────
    local function remote(name) return Remotes and Remotes:FindFirstChild(name) end
    local function fire(r, ...)
        if not r then return false, "missing remote" end
        if r:IsA("RemoteEvent") then return pcall(r.FireServer, r, ...) end
        if r:IsA("RemoteFunction") then return pcall(r.InvokeServer, r, ...) end
        return false, "wrong type"
    end
    local function getStat(name)
        local ls = localPlayer:FindFirstChild("leaderstats")
        if ls then local v = ls:FindFirstChild(name)
            if v and type(v.Value) == "number" then return v.Value end
        end
        return nil
    end
    local function getCharacter()
        local char = localPlayer.Character
        if not char then return nil, nil, nil end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return nil, nil, nil end
        return char, hum, hrp
    end
    local function notify(title, content, duration)
        Gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
    end

    local function resolve(root, ...)
        local cur = root
        for _, n in ipairs({ ... }) do
            cur = cur and cur:FindFirstChild(n)
            if not cur then return nil end
        end
        return cur
    end

    -- generation / connections
    local generation, connections = {}, {}
    local function setLoop(name, state, interval, fn)
        generation[name] = (generation[name] or 0) + 1
        if not state then return end
        local mine = generation[name]
        local function alive() return generation[name] == mine end
        task.spawn(function()
            while alive() do
                local ok, err = pcall(fn, alive)
                if not ok and alive() then warn("[HS:" .. name .. "] " .. tostring(err)) end
                local wait = type(interval) == "function" and interval() or interval
                task.wait(wait)
            end
        end)
    end

    local function rebirthPrice(count)
        if count >= REBIRTH_MAX then return math.huge end
        return math.floor(REBIRTH_BASE_PRICE * REBIRTH_PRICE_FACTOR ^ count)
    end

    -- ─────────────────────────────────────────────
    -- 3. State (read saved flags for toggles default ON)
    -- ─────────────────────────────────────────────
    local savedFlags        = Gui._savedFlags or {}
    local pickupMethod      = "Click To Move"
    local loopDelay         = 10
    local antiAfkOn         = true
    local autoBuyBest       = true
    local selectedBranches  = {}
    local kerjaJob          = "Pengemis"
    local kerjaMaxLevel     = 10
    local claimAllJobs      = true
    local shopItem          = "KuplukPudar"
    local regionName        = "Kampung Bantaran"
    local lastRegionMove    = 0
    local ngamenOn          = false
    local ngamenGen         = 0
    local ngamenConn        = nil
    local ngamenCharConn    = nil
    local ngamenScore       = 2
    local ngamenOffset      = 0
    local ngamenSelectJob   = true
    local ngamenTaps        = 0
    local autoSellOn        = false
    local selling           = false

    -- manual fallback reads (for toggles whose default is TRUE — Bgui only fires
    -- the callback when current or saved value is true; we must respect saved=false)
    local v
    v = savedFlags[PREFIX .. "AntiAFK"];        if v ~= nil then antiAfkOn = v end
    v = savedFlags[PREFIX .. "AutoBuyBest"];    if v ~= nil then autoBuyBest = v end
    v = savedFlags[PREFIX .. "NgamenSelectJob"];if v ~= nil then ngamenSelectJob = v end
    v = savedFlags[PREFIX .. "ClaimAllJobs"];   if v ~= nil then claimAllJobs = v end

    -- ─────────────────────────────────────────────
    -- 4. Item registry
    -- ─────────────────────────────────────────────
    local ITEMS, ITEM_BY_ID, SHOP_OPTIONS, SLOT_LISTS = {}, {}, {}, {}
    for _, slot in ipairs(SLOT_ORDER) do SLOT_LISTS[slot] = {} end

    for _, raw in ipairs(RAW_ITEMS) do
        local id, slot, tier, urut = raw[1], raw[2], raw[3], raw[4] or 3
        local item = {
            id = id, slot = slot, tier = tier, urut = urut,
            vendor = SLOT_VENDOR[slot], currency = SLOT_CURRENCY[slot], exclusive = false
        }
        if slot == "Aksesori" then
            item.lusuh = LUSUH[tier][3]; item.price = HARGA_AKS[tier]
        elseif slot == "Topi" then
            item.lusuh = LUSUH[tier][urut]; item.price = HARGA_TOPI[tier][urut]
        else
            item.lusuh = LUSUH[tier][urut]
            item.price = math.floor(HARGA_RP[tier][urut] / 500 + 0.5) * 500
        end
        table.insert(ITEMS, item); ITEM_BY_ID[id] = item
        table.insert(SHOP_OPTIONS, id); table.insert(SLOT_LISTS[slot], item)
    end
    for _, raw in ipairs(EXCLUSIVE_ITEMS) do
        local item = {
            id = raw[1], slot = raw[2], tier = 0, urut = 0, lusuh = raw[3], price = 0,
            vendor = SLOT_VENDOR[raw[2]], currency = SLOT_CURRENCY[raw[2]], exclusive = true
        }
        table.insert(ITEMS, item); ITEM_BY_ID[item.id] = item
        table.insert(SLOT_LISTS[item.slot], item)
    end
    local function sortSlots()
        for _, slot in ipairs(SLOT_ORDER) do
            table.sort(SLOT_LISTS[slot], function(a, b)
                if a.lusuh ~= b.lusuh then return a.lusuh > b.lusuh end
                if a.tier ~= b.tier then return a.tier > b.tier end
                return a.urut > b.urut
            end)
        end
    end
    sortSlots()

    local ownedItems, probedItems, equippedRank, shopInfoCache = {}, {}, {}, {}
    local shopSynced, shopDropdown = false, nil
    local boughtUpgrades = {}

    -- Upgrade chain builder
    local upgradeChains = {}
    for _, branch in ipairs(UPGRADE_BRANCHES) do
        local chain = {}
        for tier = 1, branch.tiers do
            local price = math.floor(branch.dasar * branch.kali ^ (tier - 1) / 100 + 0.5) * 100
            table.insert(chain, { id = branch.id .. tier, price = price, currency = "Uang" })
        end
        if branch.special then
            table.insert(chain, { id = branch.special, price = branch.specialCost, currency = "Tutup Botol" })
        end
        upgradeChains[branch.id] = chain
    end

    local function lowerKeys(node)
        local low = {}
        for k, v in pairs(node) do
            if type(k) == "string" then low[string.lower(k)] = v end
        end
        return low
    end
    local function validId(id)
        return type(id) == "string" and #id >= 3 and #id <= 40 and string.match(id, "^%a[%w_]*$") ~= nil
    end
    local function addShopOption(id)
        if shopDropdown and type(shopDropdown) == "table" and shopDropdown.Add then
            pcall(function() shopDropdown:Add(id) end)
        end
        if not table.find(SHOP_OPTIONS, id) then table.insert(SHOP_OPTIONS, id) end
    end
    local function registerItem(vendor, id, low)
        local price    = tonumber(low.harga or low.price or low.biaya or low.cost)
        local lusuh    = tonumber(low.lusuh or low.kelusuhan)
        local tier     = tonumber(low.tier or low.tingkat)
        local urut     = tonumber(low.urut or low.urutan) or 3
        local slotRaw  = low.slot or low.jenis or low.kategori or low.tipe or low.type
        local currRaw  = low.mata or low.matauang or low.currency or low.mata_uang
        local item = ITEM_BY_ID[id]
        if item then
            if price and price > 0 and not item.exclusive then item.price = price end
            if lusuh and lusuh > 0 then item.lusuh = lusuh end
            return false
        end
        local slot = nil
        if type(slotRaw) == "string" then
            slot = SLOT_ALIAS[string.lower((string.gsub(slotRaw, "%s", "")))]
        end
        slot = slot or VENDOR_DEFAULT_SLOT[vendor]
        if not slot then return false end
        if not lusuh and tier and LUSUH[tier] then
            lusuh = LUSUH[tier][math.clamp(urut, 1, 3)]
        end
        if not lusuh then return false end
        local currency = SLOT_CURRENCY[slot]
        if type(currRaw) == "string" then
            local c = string.lower(currRaw)
            if string.find(c, "botol") or string.find(c, "tutup") then currency = "Tutup Botol"
            elseif string.find(c, "uang") or string.find(c, "rp") then currency = "Uang" end
        end
        item = { id = id, slot = slot, tier = tier or 0, urut = urut, lusuh = lusuh,
                 price = price or 0, vendor = vendor, currency = currency,
                 exclusive = not price or price <= 0 }
        table.insert(ITEMS, item); ITEM_BY_ID[id] = item
        table.insert(SLOT_LISTS[slot], item)
        if not item.exclusive then addShopOption(id) end
        return true, item
    end

    local OWNED_KEYS = {"punya", "milik", "own", "inventori", "inventory", "koleksi", "dimiliki"}
    local function isOwnedListKey(key)
        if type(key) ~= "string" then return false end
        local l = string.lower(key)
        for _, k in ipairs(OWNED_KEYS) do if string.find(l, k) then return true end end
        return false
    end
    local function walkInfo(vendor, node, key, depth, seen, added)
        if type(node) ~= "table" or seen[node] or depth > 8 then return end
        seen[node] = true
        local low = lowerKeys(node)
        local id = nil
        if validId(low.id) then id = low.id
        elseif validId(low.nama) then id = low.nama
        elseif validId(low.name) then id = low.name
        elseif validId(key) then id = key end
        if id and (low.harga ~= nil or low.price ~= nil or low.lusuh ~= nil or low.kelusuhan ~= nil or low.tier ~= nil) then
            local isNew, item = registerItem(vendor, id, low)
            if isNew then table.insert(added, item) end
            if low.punya == true or low.dimiliki == true or low.owned == true or low.milik == true or low.sudahpunya == true then
                ownedItems[id] = true
            end
        end
        if isOwnedListKey(key) then
            for k, v in pairs(node) do
                if type(v) == "string" and ITEM_BY_ID[v] then ownedItems[v] = true
                elseif type(k) == "string" and v == true and ITEM_BY_ID[k] then ownedItems[k] = true end
            end
        end
        for k, v in pairs(node) do
            if type(v) == "table" then walkInfo(vendor, v, k, depth + 1, seen, added) end
        end
    end

    local function syncShopInfo()
        local toko = remote("Toko")
        if not toko then return 0 end
        local added = {}
        for _, vendor in ipairs(VENDORS) do
            local ok, res = fire(toko, vendor, "info")
            if ok and type(res) == "table" then
                shopInfoCache[vendor] = res
                walkInfo(vendor, res, nil, 0, {}, added)
            end
            task.wait(0.3)
        end
        sortSlots()
        for slot in pairs(equippedRank) do equippedRank[slot] = nil end
        shopSynced = true
        if #added > 0 then
            local names = {}
            for _, item in ipairs(added) do table.insert(names, item.id) end
            notify("Shop Sync", "New items: " .. table.concat(names, ", "), 5)
        end
        return #added
    end

    local function tryEquip(toko, item)
        local ok, res = fire(toko, item.vendor, "pakai", item.id)
        if ok and res == true then ownedItems[item.id] = true; return true end
        return false
    end

    local function equipBestSlot(slot, alive)
        local toko = remote("Toko")
        if not toko then return end
        local list = SLOT_LISTS[slot]
        local limit = math.min((equippedRank[slot] or math.huge) - 1, #list)
        for i = 1, limit do
            if not alive() then return end
            local item = list[i]
            local equipped = false
            if ownedItems[item.id] or not probedItems[item.id] then
                probedItems[item.id] = true
                equipped = tryEquip(toko, item)
            end
            if not equipped and autoBuyBest and not item.exclusive then
                local money = getStat(item.currency)
                if money == nil or money >= item.price then
                    local ok, res = fire(toko, item.vendor, "beli", item.id)
                    if ok and res == true then
                        ownedItems[item.id] = true
                        notify("Auto Buy", "Bought " .. item.id .. " (" .. item.price .. " " .. item.currency .. ")", 2)
                        equipped = tryEquip(toko, item)
                    end
                end
            end
            if equipped then
                equippedRank[slot] = i
                notify("Equip Best", slot .. ": " .. item.id, 2)
                return
            end
            task.wait(0.2)
        end
    end

    local function equipBestAll(alive)
        if not shopSynced then pcall(syncShopInfo) end
        for _, slot in ipairs(SLOT_ORDER) do
            if not alive() then return end
            equipBestSlot(slot, alive)
        end
    end

    local function currentMultiplier()
        local total = 0
        for slot, rank in pairs(equippedRank) do
            local item = SLOT_LISTS[slot][rank]
            if item then total = total + item.lusuh end
        end
        return 1 + total * 0.02, total
    end

    -- ─────────────────────────────────────────────
    -- 5. Movement + prompt helpers
    -- ─────────────────────────────────────────────
    local function getTargetPosition(obj)
        if obj:IsA("PVInstance") then
            local ok, pivot = pcall(function() return obj:GetPivot() end)
            if ok then return pivot.Position end
        end
        local part = obj:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.Position end
        return nil
    end

    local function moveStep(hum, position, alive)
        local done = false
        local conn = hum.MoveToFinished:Connect(function() done = true end)
        hum:MoveTo(position)
        local started = tick()
        while not done and tick() - started < 2.5 and alive() do task.wait() end
        conn:Disconnect()
    end

    local function clickToMove(hum, hrp, position, alive)
        local path = PathfindingService:CreatePath({
            AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = true
        })
        local computed = pcall(function() path:ComputeAsync(hrp.Position, position) end)
        if computed and path.Status == Enum.PathStatus.Success then
            for _, wp in ipairs(path:GetWaypoints()) do
                if not alive() or hum.Health <= 0 then return end
                if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
                moveStep(hum, wp.Position, alive)
            end
        else
            moveStep(hum, position, alive)
        end
    end

    local function triggerPrompt(target)
        if not fireproximityprompt then return end
        local prompt = target:IsA("ProximityPrompt") and target or target:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then pcall(fireproximityprompt, prompt) end
    end

    -- ─────────────────────────────────────────────
    -- 6. Sell
    -- ─────────────────────────────────────────────
    local function getBagCount() return tonumber(localPlayer:GetAttribute("Karung")) or 0 end
    local function getBagCapacity()
        if localPlayer:GetAttribute("KarungTanpaBatas") then return math.huge end
        return 10 + (tonumber(localPlayer:GetAttribute("BonusKarung")) or 0)
    end
    local function isBagFull() return getBagCount() >= getBagCapacity() end

    local function sellTrip(alive)
        if selling then return end
        local toko = remote("Toko")
        if not toko then return end
        selling = true
        pcall(function()
            local _, _, hrp = getCharacter()
            if not hrp then return end
            local backCFrame = hrp.CFrame
            hrp.CFrame = CFrame.new(SELL_POS + Vector3.new(0, 3, 0))
            task.wait(0.6)
            for _ = 1, 4 do
                if not alive() then break end
                fire(toko, "Pul", "setor")
                local started = tick()
                while tick() - started < 2 and getBagCount() > 0 do task.wait(0.1) end
                if getBagCount() == 0 then break end
            end
            local _, _, newHrp = getCharacter()
            if newHrp then newHrp.CFrame = backCFrame; task.wait(0.4) end
        end)
        selling = false
    end

    -- ─────────────────────────────────────────────
    -- 7. Ngamen
    -- ─────────────────────────────────────────────
    local function stopNgamen()
        ngamenGen = ngamenGen + 1
        if ngamenConn then ngamenConn:Disconnect(); ngamenConn = nil end
        if ngamenCharConn then ngamenCharConn:Disconnect(); ngamenCharConn = nil end
    end

    local function beginNgamenSession()
        local ngamen = remote("Ngamen")
        if not ngamen then return false end
        if ngamenSelectJob then
            fire(remote("Kerja"), "pilih", "Pengamen")
            task.wait(0.5)
        end
        fire(remote("Minta"), false)
        task.wait(0.2)
        fire(ngamen, "mulai")
        return true
    end

    local function startNgamen()
        stopNgamen()
        local mine = ngamenGen
        task.spawn(function()
            if not beginNgamenSession() then
                notify("Ngamen", "Remote Ngamen not found")
                return
            end
            if ngamenGen ~= mine or not ngamenOn then return end
            local lastBeat = nil
            ngamenConn = RunService.Heartbeat:Connect(function()
                local ngamen = remote("Ngamen")
                if not ngamen then return end
                local beat = math.floor(Workspace:GetServerTimeNow() / NGAMEN_BEAT) + ngamenOffset
                if beat ~= lastBeat then
                    lastBeat = beat
                    pcall(ngamen.FireServer, ngamen, "ketuk", beat, ngamenScore)
                    ngamenTaps = ngamenTaps + 1
                end
            end)
            ngamenCharConn = localPlayer.CharacterAdded:Connect(function()
                task.wait(2)
                if ngamenOn and ngamenGen == mine then beginNgamenSession() end
            end)
        end)
    end

    -- ─────────────────────────────────────────────
    -- 8. Missions
    -- ─────────────────────────────────────────────
    local function claimSucceeded(ok, res)
        if not ok then return false end
        if res == true then return true end
        if type(res) == "table" then
            local low = lowerKeys(res)
            return low.ok == true or low.sukses == true or low.success == true
        end
        return false
    end
    local function claimAllMisi(alive)
        local misi = remote("Misi")
        if not misi then return 0 end
        local count = 0
        fire(misi, "info")
        task.wait(0.3)
        for _, period in ipairs(MISI_PERIODS) do
            for idx = 1, 3 do
                if not alive() then return count end
                local ok, res = fire(misi, "klaim", "misi", period, idx)
                if claimSucceeded(ok, res) then count = count + 1 end
                task.wait(0.35)
            end
            if not alive() then return count end
            local ok, res = fire(misi, "klaim", "bonus", period)
            if claimSucceeded(ok, res) then count = count + 1 end
            task.wait(0.35)
        end
        local ok, res = fire(misi, "klaim", "login")
        if claimSucceeded(ok, res) then count = count + 1 end
        return count
    end

    -- ─────────────────────────────────────────────
    -- 9. Upgrades
    -- ─────────────────────────────────────────────
    local function runUpgradePass(alive)
        local upgrade = remote("Upgrade")
        if not upgrade then return 0 end
        local count = 0
        for _, branch in ipairs(BRANCH_NAMES) do
            if selectedBranches[branch] then
                for _, step in ipairs(upgradeChains[branch]) do
                    if not alive() then return count end
                    if not boughtUpgrades[step.id] then
                        local money = getStat(step.currency)
                        if money == nil or money >= step.price then
                            local success, result = fire(upgrade, "beli", step.id)
                            if success and result == true then
                                boughtUpgrades[step.id] = true
                                count = count + 1
                                notify("Upgrade", "Bought " .. step.id, 2)
                            end
                            task.wait(0.2)
                        end
                    end
                end
            end
        end
        return count
    end

    -- ─────────────────────────────────────────────
    -- 10. Anti-AFK
    -- ─────────────────────────────────────────────
    local idleConn = localPlayer.Idled:Connect(function()
        if not antiAfkOn then return end
        VirtualUser:Button2Down(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
    end)
    table.insert(connections, idleConn)

    -- ─────────────────────────────────────────────
    -- 11. UI — tabs & controls
    -- ─────────────────────────────────────────────
    local FarmTab    = Window:CreateTab("Auto Farm",    4483362458)
    local EconomyTab = Window:CreateTab("Economy",      4483362458)
    local BypassTab  = Window:CreateTab("Skip/Bypass",  4483362458)
    local UtilsTab   = Window:CreateTab("Utils",        4483362458)

    -- ---------- Auto Farm / Junk ----------
    FarmTab:CreateSection("Junk Collection")

    FarmTab:CreateDropdown({
        Name = "Pickup Method", Options = {"Teleport", "Click To Move"},
        CurrentOption = "Click To Move", Flag = PREFIX .. "PickupMethod",
        Callback = function(opt)
            local val = type(opt) == "table" and opt[1] or opt
            if val then pickupMethod = val end
        end,
    })

    FarmTab:CreateToggle({
        Name = "Auto Pickup",
        Description = "Random item from workspace.Rongsok (max 500 studs for Click To Move).",
        Flag = PREFIX .. "AutoPickup", CurrentValue = false,
        Callback = function(state)
            setLoop("Pickup", state, function() return loopDelay * 0.1 end, function(alive)
                if selling then return end
                if autoSellOn and isBagFull() then sellTrip(alive); return end

                local rongsok = Workspace:FindFirstChild("Rongsok")
                if not rongsok then return end
                local items = rongsok:GetChildren()
                if #items == 0 then return end
                local char, hum, hrp = getCharacter()
                if not char then return end

                local candidates = {}
                for _, it in ipairs(items) do
                    local pos = getTargetPosition(it)
                    if pos then
                        if pickupMethod == "Teleport" or (pos - hrp.Position).Magnitude <= MAX_MOVE_DISTANCE then
                            table.insert(candidates, {item = it, pos = pos})
                        end
                    end
                end
                if #candidates == 0 then return end

                local pick = candidates[math.random(1, #candidates)]
                if pickupMethod == "Teleport" then
                    hrp.CFrame = CFrame.new(pick.pos + Vector3.new(0, 3, 0))
                    task.wait(0.4)
                else
                    clickToMove(hum, hrp, pick.pos, alive)
                end
                if not alive() or selling then return end
                triggerPrompt(pick.item)
                task.wait(0.6)
            end)
        end,
    })

    FarmTab:CreateToggle({
        Name = "Auto Sell",
        Description = "When the bag is full: teleport to the seller, sell, return, then continue.",
        Flag = PREFIX .. "AutoSell", CurrentValue = false,
        Callback = function(state)
            autoSellOn = state
            setLoop("Sell", state, 1, function(alive)
                if not selling and isBagFull() then sellTrip(alive) end
            end)
        end,
    })

    -- ---------- Auto Farm / Core ----------
    FarmTab:CreateSection("Core Automation")

    FarmTab:CreateToggle({
        Name = "Auto AFK Mode",
        Description = "Toggles server-side AFK mode for passive income.",
        Flag = PREFIX .. "AutoAFK", CurrentValue = false,
        Callback = function(state) fire(remote("AFK"), state) end,
    })

    FarmTab:CreateToggle({
        Name = "Auto Minta (Beg/Busk)",
        Description = "Keeps Minta active. Paused while Auto Ngamen runs.",
        Flag = PREFIX .. "AutoMinta", CurrentValue = false,
        Callback = function(state)
            if not state then fire(remote("Minta"), false) end
            setLoop("Minta", state, 2.0, function(alive)
                if not alive() or ngamenOn then return end
                fire(remote("Minta"), true)
            end)
        end,
    })

    FarmTab:CreateToggle({
        Name = "Auto Quest",
        Description = "Requests the quest book entry periodically.",
        Flag = PREFIX .. "AutoQuest", CurrentValue = false,
        Callback = function(state)
            setLoop("Quest", state, 10.0, function(alive)
                if not alive() then return end
                fire(remote("Quest"), "minta")
            end)
        end,
    })

    -- ---------- Auto Farm / Ngamen ----------
    FarmTab:CreateSection("Ngamen")

    FarmTab:CreateToggle({
        Name = "Auto Select Pengamen",
        Description = "Switches the job to Pengamen before Auto Ngamen starts.",
        Flag = PREFIX .. "NgamenSelectJob", CurrentValue = true,
        Callback = function(state) ngamenSelectJob = state end,
    })

    FarmTab:CreateDropdown({
        Name = "Ngamen Hit", Description = "Score sent with every ketuk.",
        Options = {"Perfect (2)", "Good (1)"}, CurrentOption = "Perfect (2)",
        Flag = PREFIX .. "NgamenScore",
        Callback = function(opt)
            local val = type(opt) == "table" and opt[1] or opt
            ngamenScore = NGAMEN_SCORES[val] or 2
        end,
    })

    FarmTab:CreateSlider({
        Name = "Beat Offset",
        Description = "Added to beat ID. Keep 0 unless taps miss.",
        Range = {-3, 3}, Increment = 1, CurrentValue = 0,
        Flag = PREFIX .. "NgamenOffset",
        Callback = function(v) ngamenOffset = v end,
    })

    FarmTab:CreateToggle({
        Name = "Auto Ngamen",
        Description = "Starts busking and hits every beat. Restarts after respawn.",
        Flag = PREFIX .. "AutoNgamen", CurrentValue = false,
        Callback = function(state)
            ngamenOn = state
            if state then
                ngamenTaps = 0
                startNgamen()
                notify("Ngamen", "Auto Ngamen started", 2)
            else
                stopNgamen()
                notify("Ngamen", "Stopped after " .. ngamenTaps .. " tap(s)", 2)
            end
        end,
    })

    FarmTab:CreateButton({
        Name = "Restart Ngamen", Interact = "Restart",
        Description = "One-shot: sends Ngamen mulai again if the session ended.",
        Callback = function()
            task.spawn(function()
                local ok = beginNgamenSession()
                notify("Ngamen", ok and "Session restarted" or "Remote Ngamen not found")
            end)
        end,
    })

    -- ---------- Auto Farm / Jobs ----------
    FarmTab:CreateSection("Jobs")

    FarmTab:CreateDropdown({
        Name = "Job", Options = JOBS, CurrentOption = "Pengemis",
        Flag = PREFIX .. "KerjaJob",
        Callback = function(opt)
            local val = type(opt) == "table" and opt[1] or opt
            if val then kerjaJob = val end
        end,
    })

    FarmTab:CreateSlider({
        Name = "Claim Max Level",
        Description = "Claims rewards from level 2 up to this level.",
        Range = {2, 20}, Increment = 1, CurrentValue = 10,
        Flag = PREFIX .. "KerjaMaxLevel",
        Callback = function(v) kerjaMaxLevel = v end,
    })

    FarmTab:CreateButton({
        Name = "Select Job", Interact = "Select",
        Description = "One-shot: switches to the selected job.",
        Callback = function()
            local ok = fire(remote("Kerja"), "pilih", kerjaJob)
            notify("Job", ok and ("Selected " .. kerjaJob) or "Failed")
        end,
    })

    FarmTab:CreateToggle({
        Name = "Claim All Jobs",
        Description = "Auto Claim Job covers all 4 jobs instead of only the selected one.",
        Flag = PREFIX .. "ClaimAllJobs", CurrentValue = true,
        Callback = function(state) claimAllJobs = state end,
    })

    FarmTab:CreateToggle({
        Name = "Auto Claim Job",
        Description = "Claims level rewards (level 2 and up).",
        Flag = PREFIX .. "AutoClaimJob", CurrentValue = false,
        Callback = function(state)
            setLoop("ClaimJob", state, 20.0, function(alive)
                local list = claimAllJobs and JOBS or {kerjaJob}
                for _, job in ipairs(list) do
                    for level = 2, kerjaMaxLevel do
                        if not alive() then return end
                        fire(remote("Kerja"), "klaim", job, level)
                        task.wait(0.25)
                    end
                end
            end)
        end,
    })

    -- ---------- Auto Farm / Missions ----------
    FarmTab:CreateSection("Missions")

    FarmTab:CreateToggle({
        Name = "Auto Claim Misi",
        Description = "Claims harian, mingguan, bulanan missions 1-3, bonuses and login mission.",
        Flag = PREFIX .. "AutoClaimMisi", CurrentValue = false,
        Callback = function(state)
            setLoop("ClaimMisi", state, 30.0, function(alive)
                if not alive() then return end
                local n = claimAllMisi(alive)
                if n > 0 then notify("Misi", n .. " reward(s) claimed", 2) end
            end)
        end,
    })

    FarmTab:CreateButton({
        Name = "Claim All Misi Now", Interact = "Claim",
        Description = "One-shot: claims all harian, mingguan, bulanan missions and bonuses.",
        Callback = function()
            task.spawn(function()
                local n = claimAllMisi(function() return true end)
                notify("Misi", n .. " reward(s) claimed")
            end)
        end,
    })

    -- ---------- Economy / Outfit ----------
    EconomyTab:CreateSection("Outfit")

    EconomyTab:CreateToggle({
        Name = "Auto Equip Best Items",
        Description = "Wears the item with the highest lusuh per slot that you own or can afford.",
        Flag = PREFIX .. "AutoEquipBest", CurrentValue = true,
        Callback = function(state)
            if state then
                for slot in pairs(equippedRank) do equippedRank[slot] = nil end
                for id in pairs(probedItems) do probedItems[id] = nil end
            end
            setLoop("EquipBest", state, 20, function(alive) equipBestAll(alive) end)
        end,
    })

    EconomyTab:CreateToggle({
        Name = "Buy Better Items",
        Description = "Lets Equip Best buy a better item when you can afford it.",
        Flag = PREFIX .. "AutoBuyBest", CurrentValue = true,
        Callback = function(state) autoBuyBest = state end,
    })

    EconomyTab:CreateButton({
        Name = "Equip Best Now", Interact = "Run",
        Description = "One-shot: syncs shop info, then runs a full equip-best pass.",
        Callback = function()
            task.spawn(function()
                pcall(syncShopInfo)
                for slot in pairs(equippedRank) do equippedRank[slot] = nil end
                equipBestAll(function() return true end)
                local mult, total = currentMultiplier()
                notify("Equip Best", "Lusuh " .. total .. " | x" .. string.format("%.2f", mult))
            end)
        end,
    })

    EconomyTab:CreateButton({
        Name = "Sync Shop Info", Interact = "Sync",
        Description = "Reads Bejo, Dadang and Ijah shop info and adds new items.",
        Callback = function()
            task.spawn(function()
                local n = syncShopInfo()
                notify("Shop Sync", n .. " new item(s) found")
            end)
        end,
    })

    shopDropdown = EconomyTab:CreateDropdown({
        Name = "Shop Item", Options = SHOP_OPTIONS, CurrentOption = "KuplukPudar",
        Flag = PREFIX .. "ShopItem",
        Callback = function(opt)
            local val = type(opt) == "table" and opt[1] or opt
            if val then shopItem = val end
        end,
    })

    EconomyTab:CreateButton({
        Name = "Buy Item", Interact = "Buy",
        Description = "One-shot: buys the selected item from its vendor.",
        Callback = function()
            local item = ITEM_BY_ID[shopItem]
            if not item then return end
            local ok, res = fire(remote("Toko"), item.vendor, "beli", item.id)
            if ok and res == true then ownedItems[item.id] = true end
            notify("Shop", ok and (item.id .. ": " .. tostring(res)) or "Failed")
        end,
    })

    EconomyTab:CreateButton({
        Name = "Equip Item", Interact = "Equip",
        Description = "One-shot: equips the selected item.",
        Callback = function()
            local item = ITEM_BY_ID[shopItem]
            if not item then return end
            local ok, res = fire(remote("Toko"), item.vendor, "pakai", item.id)
            if ok and res == true then ownedItems[item.id] = true end
            notify("Shop", ok and (item.id .. ": " .. tostring(res)) or "Failed")
        end,
    })

    -- ---------- Economy / Upgrades ----------
    EconomyTab:CreateSection("Upgrades")

    EconomyTab:CreateDropdown({
        Name = "Upgrade Branches",
        Description = "Each branch is bought in order I, II, III... then its special.",
        Options = BRANCH_NAMES, MultipleOptions = true,
        Flag = PREFIX .. "UpgradeBranches",
        Callback = function(selection)
            if type(selection) == "table" then selectedBranches = selection end
        end,
    })

    EconomyTab:CreateToggle({
        Name = "Auto Upgrade",
        Description = "Buys every tier of the selected branches when affordable.",
        Flag = PREFIX .. "AutoUpgrade", CurrentValue = false,
        Callback = function(state)
            setLoop("Upgrade", state, 6.0, function(alive) runUpgradePass(alive) end)
        end,
    })

    EconomyTab:CreateButton({
        Name = "Buy Selected Branches Now", Interact = "Buy",
        Description = "One-shot: tries every affordable tier of the selected branches once.",
        Callback = function()
            task.spawn(function()
                local n = runUpgradePass(function() return true end)
                notify("Upgrade", n .. " upgrade(s) bought")
            end)
        end,
    })

    -- ---------- Bypass / Direct ----------
    BypassTab:CreateSection("Direct Actions")

    BypassTab:CreateButton({
        Name = "Force Claim Login Misi", Interact = "Claim",
        Description = "One-shot: attempts to claim the login mission immediately.",
        Callback = function()
            local ok, res = fire(remote("Misi"), "klaim", "login")
            notify("Misi Claim", ok and ("Success: " .. tostring(res)) or "Failed")
        end,
    })

    BypassTab:CreateButton({
        Name = "Force Sell Junk", Interact = "Sell",
        Description = "One-shot: sells all junk in karung to Cak Pul now.",
        Callback = function()
            local ok, res = fire(remote("Toko"), "Pul", "setor")
            notify("Sell Junk", ok and ("Success: " .. tostring(res)) or "Failed")
        end,
    })

    BypassTab:CreateButton({
        Name = "Skip Tutorial", Interact = "Skip",
        Description = "One-shot: sends the intro and tutorial completion steps.",
        Callback = function()
            task.spawn(function()
                fire(remote("IntroSelesai"))
                task.wait(0.3)
                fire(remote("StatusMenu"), false)
                for _, step in ipairs({"lanjut", "ijah", "peta", "raja"}) do
                    fire(remote("Tutorial"), step)
                    task.wait(0.4)
                end
                notify("Tutorial", "Skip steps sent")
            end)
        end,
    })

    BypassTab:CreateButton({
        Name = "Read Phone Messages", Interact = "Read",
        Description = "One-shot: opens the phone, reads chat, closes it.",
        Callback = function()
            task.spawn(function()
                fire(remote("Hp"), "buka", true)
                task.wait(0.4)
                fire(remote("HpChat"), "baca")
                task.wait(0.4)
                fire(remote("Hp"), "buka", false)
                notify("Phone", "Messages read")
            end)
        end,
    })

    BypassTab:CreateButton({
        Name = "Boombox Request", Interact = "Send",
        Description = "One-shot: sends the Boombox 'Minta' action.",
        Callback = function()
            local ok = fire(remote("Boombox"), "Minta")
            notify("Boombox", ok and "Sent" or "Failed")
        end,
    })

    -- ---------- Bypass / Region ----------
    BypassTab:CreateSection("Region")

    BypassTab:CreateDropdown({
        Name = "Region",
        Description = "Needs rebirths: Pusat Kota 1, Kawasan Elit 2, Beach Club 4.",
        Options = REGION_OPTIONS, CurrentOption = "Kampung Bantaran",
        Flag = PREFIX .. "RegionName",
        Callback = function(opt)
            local val = type(opt) == "table" and opt[1] or opt
            if val then regionName = val end
        end,
    })

    BypassTab:CreateButton({
        Name = "Change Region", Interact = "Go",
        Description = "One-shot: fires PindahDaerah for the selected region (4s cooldown).",
        Callback = function()
            if tick() - lastRegionMove < 4 then
                notify("Region", "Cooldown 4s"); return
            end
            local id = REGIONS[regionName]
            if not id then return end
            local rebirths = getStat("Rebirth")
            local needed = REGION_REBIRTH[id] or 0
            if rebirths and rebirths < needed then
                notify("Region", regionName .. " needs " .. needed .. " rebirth(s), you have " .. rebirths)
                return
            end
            lastRegionMove = tick()
            local ok = fire(remote("PindahDaerah"), id)
            notify("Region", ok and ("Moved to " .. regionName) or "Failed")
        end,
    })

    -- ---------- Utils ----------
    UtilsTab:CreateSection("Settings")

    UtilsTab:CreateSlider({
        Name = "Loop Delay", Description = "Delay between Auto Pickup cycles.",
        Range = {1, 50}, Increment = 1, CurrentValue = 10, Suffix = "x0.1s",
        Flag = PREFIX .. "LoopDelay",
        Callback = function(v) loopDelay = v end,
    })

    UtilsTab:CreateToggle({
        Name = "Anti-AFK (VirtualUser)",
        Description = "Prevents Roblox from disconnecting you for idling.",
        Flag = PREFIX .. "AntiAFK", CurrentValue = true,
        Callback = function(state) antiAfkOn = state end,
    })

    -- ---------- Utils / Debug ----------
    UtilsTab:CreateSection("Debug")

    local function dumpTable(t, indent, seen, depth)
        indent = indent or ""; seen = seen or {}; depth = depth or 0
        if seen[t] or depth > 8 then print(indent .. "..."); return end
        seen[t] = true
        for k, v in pairs(t) do
            if type(v) == "table" then
                print(indent .. tostring(k) .. " = {")
                dumpTable(v, indent .. "  ", seen, depth + 1)
                print(indent .. "}")
            else
                print(indent .. tostring(k) .. " = " .. tostring(v))
            end
        end
    end

    UtilsTab:CreateButton({
        Name = "Dump Shop Info", Interact = "Dump",
        Description = "Prints the raw info of every vendor plus every known item per slot.",
        Callback = function()
            task.spawn(function()
                pcall(syncShopInfo)
                print("=== SHOP INFO ===")
                for _, v in ipairs(VENDORS) do
                    print("--- " .. v .. " ---")
                    local data = shopInfoCache[v]
                    if type(data) == "table" then dumpTable(data, "  ") else print("  (no data)") end
                end
                print("=== KNOWN ITEMS ===")
                for _, slot in ipairs(SLOT_ORDER) do
                    print("--- " .. slot .. " ---")
                    for _, item in ipairs(SLOT_LISTS[slot]) do
                        print(string.format("  %s | lusuh %d | %s %s | %s%s",
                            item.id, item.lusuh, tostring(item.price), item.currency,
                            item.exclusive and "exclusive" or "shop",
                            ownedItems[item.id] and " | owned" or ""))
                    end
                end
                notify("Shop", "Check F9 Console", 2)
            end)
        end,
    })

    UtilsTab:CreateButton({
        Name = "Print Debug Info", Interact = "Print",
        Description = "Prints remotes, currency, equipped items and state to F9.",
        Callback = function()
            print("=== HOMELESS SIMULATOR DEBUG ===")
            print("Player:", localPlayer.Name)
            print("Uang:", getStat("Uang"))
            print("Tutup Botol:", getStat("Tutup Botol"))
            local rebirths = getStat("Rebirth") or 0
            local nextPrice = rebirthPrice(rebirths)
            print("Rebirth:", rebirths, "| next price:", nextPrice == math.huge and "MAX" or nextPrice)
            print("Karung:", getBagCount(), "/", getBagCapacity())
            print("Ngamen:", ngamenOn and "ON" or "OFF", "| taps:", ngamenTaps,
                  "| beat:", math.floor(Workspace:GetServerTimeNow() / NGAMEN_BEAT) + ngamenOffset)
            local mult, total = currentMultiplier()
            print("Outfit lusuh:", total, "| multiplier: x" .. string.format("%.2f", mult))
            for _, slot in ipairs(SLOT_ORDER) do
                local rank = equippedRank[slot]
                print("-", slot, ":", rank and SLOT_LISTS[slot][rank].id or "unknown")
            end
            print("\n--- Remotes Found ---")
            if Remotes then
                for _, c in ipairs(Remotes:GetChildren()) do
                    print("-", c.Name, "|", c.ClassName)
                end
            else print("Remotes container not found!") end

            print("\n--- Active Flags ---")
            for flag, val in pairs(Gui._savedFlags or {}) do
                local text = val
                if type(val) == "table" then
                    local ok, enc = pcall(HttpService.JSONEncode, HttpService, val)
                    text = ok and enc or tostring(val)
                end
                print("-", flag, ":", text)
            end
            notify("Debug", "Check F9 Console", 2)
        end,
    })

    -- ─────────────────────────────────────────────
    -- 12. Post-UI deferred work
    -- ─────────────────────────────────────────────
    task.spawn(function()
        task.wait(2)
        pcall(syncShopInfo)
    end)
    notify("Script Loaded", "Homeless Simulator Automation Ready")

    -- ─────────────────────────────────────────────
    -- 13. Controller
    -- ─────────────────────────────────────────────
    _controller = {
        Tabs = { Farm = FarmTab, Economy = EconomyTab, Bypass = BypassTab, Utils = UtilsTab },
        Unload = function()
            for name in pairs(generation) do generation[name] = (generation[name] or 0) + 1 end
            for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
            table.clear(connections)
            stopNgamen()
            ngamenOn = false
            pcall(function() fire(remote("Minta"), false) end)
            pcall(function() fire(remote("AFK"), false) end)
            table.clear(ownedItems); table.clear(probedItems)
            table.clear(equippedRank); table.clear(boughtUpgrades)
        end,
    }
    return _controller
end

return Framework
