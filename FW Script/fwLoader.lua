local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local BULB_URL = "https://pastebin.com/raw/2BGUWvbd"
local BASE_LINK = "https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/"
local UNIVERSAL_URL = "https://pastebin.com/raw/436invAL"
local FRAMEWORK_URL = BASE_LINK .. tostring(game.GameId) .. ".lua"

local frameworkSrc = nil
do
    local ok, src = pcall(function()
        return game:HttpGet(FRAMEWORK_URL)
    end)
    if ok and type(src) == "string" and src ~= "" and src:sub(1, 3) ~= "404" then
        frameworkSrc = src
    end
end

local gameName = "Universal"
if frameworkSrc then
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    if ok and type(info) == "table" and info.Name then
        gameName = info.Name
    else
        gameName = "Game " .. tostring(game.GameId)
    end
end

local Gui = loadstring(game:HttpGet(BULB_URL))()

local Window = Gui:Init({
    Name = "Majapahit",
    Version = 0,
    Subtitle = gameName,
    FolderName = "BulbConfigs",
    FileName = "HubLoader.json",
    Size = UDim2.new(0, 520, 0, 460),
})

local function notify(title, content, duration)
    Gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
end

local function runFramework(src)
    local ok, err = pcall(function()
        local fn, compileErr = loadstring(src)
        if type(fn) ~= "function" then
            error("loadstring gagal: " .. tostring(compileErr))
        end
        local result = fn("")
        if type(result) == "table" and type(result.AddScript) == "function" then
            result.AddScript(Window, Gui)
        end
    end)
    if ok then
        notify("Framework", "Game " .. tostring(game.GameId) .. " loaded", 3)
    else
        notify("Framework", "Error: " .. tostring(err), 8)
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
        local Universal, uniErr = loadRemote(UNIVERSAL_URL, 3)
        if not Universal then
            warn("[ScriptLoader] Failed to load Universal tab: " .. tostring(uniErr))
            notify("Universal Tab Error", tostring(uniErr), 5)
            return
        end

        local okUni, errUni = pcall(function()
            Universal.CreateUniversalTab(
                Window,
                Gui,
                Players,
                game:GetService("RunService")
            )
        end)

        if not okUni then
            warn("[ScriptLoader] Universal tab error: " .. tostring(errUni))
            notify("Universal Tab Error", tostring(errUni), 5)
        end
    end)
end

if frameworkSrc then
    task.spawn(function()
        task.wait(1)
        runFramework(frameworkSrc)
    end)
else
    task.spawn(function()
        task.wait(0.5)
        notify("Hub Loader", "Game " .. tostring(game.GameId) .. " tidak ditemukan. Memuat Universal tab.", 5)
    end)
    loadUniversalTab()
end