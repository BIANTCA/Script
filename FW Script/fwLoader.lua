local Players, Market = game:GetService("Players"), game:GetService("MarketplaceService")
local ok, src = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/" .. game.GameId .. ".lua")
local fwSrc = (ok and src ~= "" and src:sub(1,3) ~= "404") and src or nil

local gameName = "Universal"
if fwSrc then
    local okInfo, info = pcall(Market.GetProductInfo, Market, game.PlaceId)
    gameName = (okInfo and type(info) == "table" and info.Name) or ("Game " .. game.GameId)
end

local Gui = loadstring(game:HttpGet("https://raw.githubusercontent.com/BIANTCA/RobloxGui/refs/heads/main/hubGui.lua"))()
local Window = Gui:Init({ Name = "Majapahit", Subtitle = gameName, FolderName = "BulbConfigs", FileName = "MajapahitLoader.json", Size = UDim2.new(0,520,0,460) })
local function notify(t,c,d) Gui:Notify({ Title=t, Content=c, Duration=d or 3 }) end
pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_636c958053af", "1.0.0", false) end)

local function loadRemote(url, n)
    for _ = 1, n or 1 do
        local okL, res = pcall(function() return loadstring(game:HttpGet(url))() end)
        if okL then return res end
        task.wait(1)
    end
end

if fwSrc then
    task.spawn(function()
        task.wait(1)
        local okRun, err = pcall(function()
            local fn, compileErr = loadstring(fwSrc)
            if not fn then error(compileErr, 0) end
            local r = fn("")
            if type(r) == "table" and r.AddScript then r.AddScript(Window, Gui) end
        end)
        notify("Framework", okRun and (gameName .. " loaded") or ("Error: " .. tostring(err)), okRun and 3 or 8)
    end)
else
    task.spawn(function() task.wait(0.5) notify("Hub Loader", "Game " .. game.GameId .. " tidak ditemukan. Memuat Universal tab.", 5) end)
    task.spawn(function()
        local Universal = loadRemote("https://pastebin.com/raw/436invAL", 3)
        if Universal then pcall(Universal.CreateUniversalTab, Window, Gui, Players, game:GetService("RunService")) end
    end)
end