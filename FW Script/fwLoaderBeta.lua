local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer

local BULB_URL = "https://pastebin.com/raw/2BGUWvbd"
local BASE = "https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/"
local LOADER_URL = BASE .. "fwLoader.lua"
local GAMES_URL = BASE .. "games.lua?t=" .. os.time() -- anti-cache

local okGames, ALL_GAMES = pcall(function()
    return loadstring(game:HttpGet(GAMES_URL))()
end)
if not okGames or type(ALL_GAMES) ~= "table" then
    warn("[Hub] Failed to load games list: " .. tostring(ALL_GAMES))
    ALL_GAMES = {}
end

local Gui = loadstring(game:HttpGet(BULB_URL))()

local Window = Gui:Init({
    Name = "Hub Loader",
    Version = 0,
    Subtitle = currentGame and ("Detected: " .. currentGame.Name) or "Teleport Hub",
    FolderName = "BulbConfigs",
    FileName = "HubLoader.json",
    Size = UDim2.new(0, 520, 0, 460),
})

-- Pakai versi script (mis. 6.9), bukan versi GUI
local okVer, scriptVer = pcall(function()
    return Gui:GetActiveVersion()
end)
if not okVer then
    okVer, scriptVer = pcall(function()
        return Gui.GetActiveVersion()
    end)
end
local SCRIPT_VERSION = okVer and tonumber(scriptVer) or 0
local UNLIMITED = SCRIPT_VERSION == 0

print("[Hub] okVer:", okVer, "| scriptVer:", scriptVer, "| SCRIPT_VERSION:", SCRIPT_VERSION, "| UNLIMITED:", UNLIMITED)

local GAMES = {}
for _, g in ipairs(ALL_GAMES) do
    if UNLIMITED or (tonumber(g.Version) or 0) > 0 then
        table.insert(GAMES, g)
    end
end

local currentGame = nil
for _, g in ipairs(GAMES) do
    if g.GameId and game.GameId == g.GameId then
        currentGame = g
        break
    end
end

local function notify(title, content, duration)
    Gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
end

local function needsHigherVersion(g)
    if UNLIMITED then return false end
    return (tonumber(g.Version) or 0) > SCRIPT_VERSION
end

local function showVersionDialog(g)
    Gui:ConfirmationAction({
        Title = "Higher version needed",
        Message = g.Name .. " requires script version " .. tostring(g.Version) .. " or higher.\nYour script version is " .. tostring(SCRIPT_VERSION) .. ".\nPlease update to use this script.",
        ConfirmText = "OK",
        Single = true,
    })
end

local function buildPostTeleportScript()
    return ("loadstring(game:HttpGet(%q))()"):format(LOADER_URL .. "?t=" .. os.time())
end

local function loadFramework(g)
    if needsHigherVersion(g) then
        showVersionDialog(g)
        return
    end
    if not g.FrameworkUrl or g.FrameworkUrl == "" then
        notify("Framework", "No URL set for " .. g.Name, 3)
        return
    end
    notify("Framework", "Loading " .. g.Name .. "...", 2)
    local ok, err = pcall(function()
        local src = game:HttpGet(g.FrameworkUrl)
        local fn, compileErr = loadstring(src)
        if type(fn) ~= "function" then
            error("loadstring gagal: " .. tostring(compileErr) .. " | URL: " .. g.FrameworkUrl .. " | Isi: " .. tostring(src):sub(1, 60))
        end
        local result = fn("")
        if type(result) == "table" and type(result.AddScript) == "function" then
            result.AddScript(Window, Gui)
        end
    end)
    if ok then
        notify("Framework", g.Name .. " loaded", 3)
    else
        notify("Framework", "Error: " .. tostring(err), 8)
        warn("[Hub] " .. tostring(err))
    end
end

local function teleportTo(g)
    if needsHigherVersion(g) then
        showVersionDialog(g)
        return
    end
    local pid = g.PlaceId
    if not pid then
        notify("Teleport", "No PlaceId for " .. g.Name, 3)
        return
    end
    if game.PlaceId == pid then
        notify("Teleport", "You are already in " .. g.Name, 3)
        return
    end
    if LOADER_URL == "" then
        notify("Teleport", "LOADER_URL is empty. The hub will not reload after teleport.", 5)
    elseif type(queue_on_teleport) == "function" then
        pcall(queue_on_teleport, buildPostTeleportScript())
    end
    notify("Teleport", "Joining " .. g.Name .. "...", 3)
    local ok, err = pcall(function()
        TeleportService:Teleport(pid, localPlayer)
    end)
    if not ok then
        notify("Teleport", "Failed: " .. tostring(err), 5)
    end
end

local descCache = {}
local function fetchAllDescriptions()
    local ids = {}
    for _, g in ipairs(GAMES) do
        if g.GameId and not (g.Description and g.Description ~= "") then
            table.insert(ids, tostring(g.GameId))
        end
    end
    if #ids == 0 then return end
    local ok, res = pcall(function()
        local raw = game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. table.concat(ids, ","))
        return HttpService:JSONDecode(raw)
    end)
    if ok and res and res.data then
        for _, d in ipairs(res.data) do
            descCache[d.id] = d.description
        end
    end
end

local function getDescription(g)
    if g.Description and g.Description ~= "" then
        return g.Description
    end
    local d = descCache[g.GameId]
    if d and d ~= "" then
        return d
    end
    return "No description available."
end

local paragraphs = {}

for _, g in ipairs(GAMES) do
    local isCurrent = (g == currentGame)

    Gui:CreateSettingsSection({
        Name = g.Name .. (isCurrent and "  [CURRENT]" or ""),
        Description = "GameId " .. tostring(g.GameId) .. "  | Script Version " .. tostring(g.Version),
        Expanded = false,
    })

    local _, titleLabel, _, para = Gui:CreateSettingsParagraph({
        Title = "",
        Content = "Loading description...",
        NoTranslate = true,
    })
    if titleLabel and titleLabel.Parent then
        titleLabel.Parent.Visible = false
    end
    paragraphs[#paragraphs + 1] = { game = g, para = para }

    Gui:CreateSettingsButton({
        Name = isCurrent and "Run script" or "Teleport and run script",
        Interact = "Execute",
        Callback = function()
            if isCurrent then
                loadFramework(g)
            else
                teleportTo(g)
            end
        end,
    })
end

Gui:EndSection({ Parent = Gui.SettingsContent })

task.spawn(function()
    fetchAllDescriptions()
    for _, p in ipairs(paragraphs) do
        p.para:SetContent(getDescription(p.game))
    end
end)

local function loadRemote(url, retries)
    local lastErr = "Unknown error"
    for _ = 1, retries or 1 do
        local ok, result = pcall(function()
            local fn = loadstring(game:HttpGet(url))
            if type(fn) ~= "function" then
                error("loadstring returned " .. typeof(fn))
            end
            return fn()
        end)
        if ok and result then
            return result
        end
        lastErr = tostring(result)
        task.wait(1)
    end
    return nil, lastErr
end

local function loadUniversalTab()
    task.spawn(function()
        local Universal, uniErr = loadRemote("https://pastebin.com/raw/436invAL", 3)
        if not Universal then
            warn("[ScriptLoader] Failed to load Universal tab: " .. tostring(uniErr))
            notify("Universal Tab Error", tostring(uniErr), 5)
            return
        end

        local okUni, errUni = pcall(function()
            Universal.CreateUniversalTab(
                Window,
                Gui,
                game:GetService("Players"),
                game:GetService("RunService")
            )
        end)

        if not okUni then
            warn("[ScriptLoader] Universal tab error: " .. tostring(errUni))
            notify("Universal Tab Error", tostring(errUni), 5)
        end
    end)
end

if currentGame and not needsHigherVersion(currentGame) then
    task.spawn(function()
        task.wait(1)
        loadFramework(currentGame)
    end)
else
    if currentGame then
        task.spawn(function()
            task.wait(0.5)
            showVersionDialog(currentGame)
        end)
    else
        task.spawn(function()
            task.wait(0.5)
            notify("Hub Loader", "This game is not supported. Loading the Universal tab.", 5)
        end)
    end
    loadUniversalTab()
end