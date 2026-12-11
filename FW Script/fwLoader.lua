local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

local BULB_URL = "https://pastebin.com/raw/2BGUWvbd"

local ALL_GAMES = loadstring(game:HttpGet("https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/games.lua"))()

local GAMES = {}
for _, g in ipairs(ALL_GAMES) do
    if (tonumber(g.Version) or 0) > 0 then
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

local Gui = loadstring(game:HttpGet(BULB_URL))()
local Window = Gui:Init({
    Name = "Hub Loader",
    Version = 6,
    Subtitle = currentGame and ("Detected: " .. currentGame.Name) or "Hub Loader",
    FolderName = "BulbConfigs",
    FileName = "HubLoader.json",
    Size = UDim2.new(0, 520, 0, 460),
})

local GUI_VERSION = tonumber(Gui:GetActiveVersion()) or 0

local function notify(title, content, duration)
    Gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
end

local function needsHigherVersion(g)
    return (tonumber(g.Version) or 0) > GUI_VERSION
end

local function showVersionDialog(g)
    Gui:ConfirmationAction({
        Title = "Higher version needed",
        Message = g.Name .. " requires version " .. tostring(g.Version) .. " or higher.\nYour GUI version is " .. tostring(GUI_VERSION) .. ".\nPlease update the GUI to use this script.",
        ConfirmText = "OK",
        Single = true,
    })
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
        local fn = loadstring(game:HttpGet(g.FrameworkUrl))
        if type(fn) ~= "function" then
            error("loadstring returned " .. typeof(fn))
        end
        local result = fn("")
        if type(result) == "table" and type(result.AddScript) == "function" then
            result.AddScript(Window, Gui)
        end
    end)
    if ok then
        notify("Framework", g.Name .. " loaded", 3)
    else
        notify("Framework", "Error: " .. tostring(err), 6)
        warn("[Hub] " .. tostring(err))
    end
end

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