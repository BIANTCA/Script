local Framework = {}
function Framework.AddScript(Window, Gui)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local CONST = {
THROW_DELAY = 1.0,
THROW_T = 1.05,
THROW_HIT = 0.95,
SEQUENCE_LOCK = 15,
STATS_REFRESH = 0.7,
ATTR_LINE_LIMIT = 150,
}

local connections = {}
local generation = {}
local toggleObjects = {}
local lastFire = {}
local missingNotified = {}
local actionLocks = {}
local statDirty = false
local statListeners = {}
local statSetupDone = false
local tabs = {}
local lsController = nil
local attrController = nil

local GameData = {
Zombies = {
Yeti = {Name = "Zombie Yeti", RemoteName = "-Zombie Yeti", Shrine = true},
Cyclops = {Name = "Zombie Cyclops", RemoteName = "-Zombie Cyclops"},
Minotaur = {Name = "Zombie Minotaur", RemoteName = "-Zombie Minotaur"},
Poseidon = {Name = "Zombie Poseidon", RemoteName = "-Zombie Poseidon"},
Ares = {Name = "Zombie Ares", RemoteName = "-Zombie Ares"},
UndeadRex = {Name = "Undead Rex", RemoteName = "-Zombie Rex", Boss = true},
RushWarlord = {Name = "RushWarlord", RemoteName = "-Zombie Warlord", Rush = true},
ZombieHand = {Name = "Zombie Hand", AdminBench = true},
Zeus = {Name = "Zombie Zeus", OlyCine = true},
ToySoldier = {Name = "Zombie Toy Soldier", Model = true, KeySpin = true},
Reindeer = {Name = "Zombie Reindeer", RemoteName = "-Zombie Reindeer"},
Penguin = {Name = "Zombie Penguin", RemoteName = "-Zombie Penguin"},
Walrus = {Name = "Zombie Walrus", RemoteName = "-Zombie Walrus"},
HockeyPlayer = {Name = "Zombie Hockey Player", RemoteName = "-Zombie Hockey Player"},
},
Attributes = {
Names = {
"AbuseBought", "AbuseShopEnds", "Advent", "AdminCountdownEnds",
"BakeBrain", "BakeBrains", "BakeBuys", "BakeCoins", "BakeGBrain",
"BakeGBrainOn", "BakeGPot", "BakeGinger", "BakeLPot", "BakeLuckEnds",
"BakeMiles", "BakePet", "BakePets", "BakeQ", "BakeSPot",
"BakeStyle", "BakeThrow", "BakeThrows", "Bench", "BestDist",
"BoardMe_TBZ_HordeWaves", "BoardMe_TBZ_HordeWavesOly",
"BoardMe_TBZ_Luckiest", "BoardMe_TBZ_MostZombies", "BoardMe_TBZ_TopIncome",
"BossHealth", "BossState", "CarriedBy", "Carrying", "CraftPity", "Equipped",
"Flying", "Frag_ANUBIS", "Frag_ATLAS", "Frag_CHRONO", "Frag_HADES", "Frag_ZEUS",
"FreeClaimed", "FriendCount", "FriendLuck", "FriendThrown",
"GRBuys", "GRGifts", "GRHidden", "GRPets", "GRPoints",
"GiftClaimed", "GodFragments", "Guide", "HBIntroDone", "HBReplay",
"HordeAFK", "HordeBest", "HordeBestOly", "HordeBundle", "HordeGems",
"HordeYardOpen", "Income", "InThrow", "IntroCine", "Level", "Loaded",
"LuckyThrows", "MayorKeys", "Money", "NewMapsSoon", "OlyCine",
"Owned", "Painting", "PenCap", "Plot", "PotN_Cash",
"PotN_HCash", "PotN_HLuck", "PotN_HTrain", "PotN_Luck", "PotN_Train",
"PotT_Cash", "PotT_HCash", "PotT_HLuck", "PotT_HTrain", "PotT_Luck",
"PotT_Train", "Power", "PowerUse", "Rebirths", "RushGot",
"RushN", "SNState", "SetMine", "SetMusic", "SetOthers", "SetSfx",
"SetTrades", "Shrine", "Skin", "StarterBought", "StarterEnds",
"TBZ_LoadDone", "TBZ_LoadLifting", "TBZ_LoadPct", "Throws", "Title",
"Trail", "VBStart", "VBState", "VaultIntro", "VaultIntroDone", "WB", "XP",
"XPNeed", "ZTokens", "InHorde", "HeldZ", "InSnipe",
},
Leaderstats = {"Money", "Money/s", "Throw Power"},
},
}

local RemoteSchema = {
Request = {
Path = "ReplicatedStorage.TBZ.Remotes.Request",
Kind = "RemoteFunction",
Dir = "ClientToServer",
MinInterval = 0.1,
Status = "verified",
Actions = {
Hold = {MinInterval = 0.1, Status = "verified"},
Throw = {MinInterval = 0.5, Status = "verified"},
ThrowOpen = {MinInterval = 0.3, Status = "verified"},
GetState = {MinInterval = 0.5, Status = "verified"},
EquipBest = {MinInterval = 0.3, Status = "verified"},
SellAll = {MinInterval = 1.0, Status = "verified"},
LineHide = {MinInterval = 0.1, Status = "verified"},
},
},
}

local state = {
autoThrow = false,
autoEquip = false,
autoSellAll = false,
attrSearch = "",
}

local function fire(remote, ...)
if not remote then
return false, nil
end
local args = {...}
if remote:IsA("RemoteFunction") then
local ok, result = pcall(function()
return remote:InvokeServer(table.unpack(args))
end)
return ok, result
elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
local ok = pcall(function()
remote:FireServer(table.unpack(args))
end)
return ok, nil
end
return false, nil
end

local function getCharacter()
local char = LocalPlayer.Character
if not char then
return nil, nil, nil
end
local hum = char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then
return nil, nil, nil
end
local root = char:FindFirstChild("HumanoidRootPart")
if not root then
return nil, nil, nil
end
return char, hum, root
end

local function setLoop(name, isActive, intervalFn, fn)
generation[name] = (generation[name] or 0) + 1
local gen = generation[name]
task.spawn(function()
while generation[name] == gen and isActive() do
pcall(fn)
local interval = intervalFn()
task.wait(math.max(interval, 0.05))
end
end)
end

local function formatNumber(n)
if typeof(n) ~= "number" then
return tostring(n)
end
local neg = n < 0
local abs = math.abs(n)
local s = string.format("%.0f", abs)
local out = ""
local len = #s
for i = 1, len do
if i > 1 and (len - i + 1) % 3 == 0 then
out = out .. ","
end
out = out .. string.sub(s, i, i)
end
if neg then
return "-" .. out
end
return out
end

local function markDirty()
statDirty = true
end

local function tryLock(name, owner, timeout)
local lock = actionLocks[name]
local now = os.clock()
if lock and lock.owner ~= owner and now - lock.at < (timeout or 5) then
return false
end
actionLocks[name] = {owner = owner, at = now}
return true
end

local function unlock(name, owner)
local lock = actionLocks[name]
if lock and lock.owner == owner then
actionLocks[name] = nil
end
end

local function isCutsceneActive()
local ok, result = pcall(function()
local bossUI = script.Parent:FindFirstChild("BossUI")
local rush = script.Parent:FindFirstChild("Rush")
if bossUI then
bossUI = require(bossUI)
end
if rush then
rush = require(rush)
end
return bossUI and (bossUI.cutOn or (bossUI.hordeCut or bossUI.vicOn)) or (rush and (rush.isCutscene and rush.isCutscene()) or false)
end)
return ok and result or false
end

local tbzFolder = ReplicatedStorage:FindFirstChild("TBZ")
if not tbzFolder then
tbzFolder = ReplicatedStorage:WaitForChild("TBZ", 15)
end

local remotesFolder = nil
if tbzFolder then
remotesFolder = tbzFolder:FindFirstChild("Remotes")
if not remotesFolder then
remotesFolder = tbzFolder:WaitForChild("Remotes", 10)
end
end

local remotes = {}
if remotesFolder then
remotes.Request = remotesFolder:FindFirstChild("Request")
connections[#connections + 1] = remotesFolder.ChildAdded:Connect(function(child)
if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") or child:IsA("UnreliableRemoteEvent") then
remotes[child.Name] = child
end
end)
end

if not remotes.Request then
Gui:Notify({Title = "TBZ", Content = "Request remote not found", Duration = 5})
end

local function notifyMissing(key)
if missingNotified[key] then
return
end
missingNotified[key] = true
Gui:Notify({Title = "Missing Remote", Content = key .. " is not available", Duration = 4})
end

local function requestRemote(action, payload)
if not remotes.Request then
notifyMissing("Request")
return false, nil
end
local schema = RemoteSchema.Request.Actions[action]
if schema and schema.Status == "unverified" then
return false, nil
end
local interval = (schema and schema.MinInterval) or RemoteSchema.Request.MinInterval
local clockKey = "Req_" .. action
local now = os.clock()
if now - (lastFire[clockKey] or -interval) < interval then
return false, nil
end
lastFire[clockKey] = now
if payload ~= nil then
return fire(remotes.Request, action, payload)
end
return fire(remotes.Request, action)
end

local function runFullThrow()
requestRemote("LineHide", true)
requestRemote("ThrowOpen")
task.wait(0.15)
requestRemote("Throw", {T = CONST.THROW_T, Hit = CONST.THROW_HIT})
task.wait(0.35)
local ok, result = requestRemote("GetState")
if ok and type(result) == "table" and result.Zombies then
local latest = nil
for _, z in ipairs(result.Zombies) do
if type(z) == "table" and z.Uid and (not latest or z.Uid > latest) then
latest = z.Uid
end
end
if latest then
requestRemote("Hold", latest)
task.wait(0.1)
end
end
requestRemote("LineHide", false)
end

local function autoSequence()
if not tryLock("AutoSequence", "Sequence", CONST.SEQUENCE_LOCK) then
return
end
if isCutsceneActive() then
unlock("AutoSequence", "Sequence")
return
end
pcall(function()
runFullThrow()
if state.autoEquip then
task.wait(0.2)
requestRemote("EquipBest")
end
if state.autoSellAll then
task.wait(0.2)
requestRemote("SellAll")
end
end)
unlock("AutoSequence", "Sequence")
end

local function rebuildLeaderstats()
if not lsController then
return
end
local ls = LocalPlayer:FindFirstChild("leaderstats")
if not ls then
lsController:SetContent("No data")
return
end
local lines = {}
for _, child in ipairs(ls:GetChildren()) do
if child:IsA("ValueBase") then
local val = child.Value
local display = val
if typeof(val) == "number" then
display = formatNumber(val)
end
lines[#lines + 1] = child.Name .. ": " .. tostring(display)
end
end
table.sort(lines)
if #lines == 0 then
lsController:SetContent("No data")
else
lsController:SetContent(table.concat(lines, "\n"))
end
end

local function rebuildAttributes()
if not attrController then
return
end
local attrs = LocalPlayer:GetAttributes()
if not attrs or next(attrs) == nil then
attrController:SetContent("No data")
return
end
local needle = string.lower(state.attrSearch or "")
local lines = {}
for name, val in pairs(attrs) do
if needle == "" or string.find(string.lower(name), needle, 1, true) then
local display = val
if typeof(val) == "number" then
display = formatNumber(val)
elseif typeof(val) == "boolean" then
display = val and "true" or "false"
elseif typeof(val) == "table" then
display = "table"
elseif typeof(val) == "Instance" then
display = "Instance"
end
lines[#lines + 1] = name .. " = " .. tostring(display)
end
end
table.sort(lines)
if #lines > CONST.ATTR_LINE_LIMIT then
local truncated = {}
for i = 1, CONST.ATTR_LINE_LIMIT do
truncated[i] = lines[i]
end
truncated[CONST.ATTR_LINE_LIMIT + 1] = "... " .. (#lines - CONST.ATTR_LINE_LIMIT) .. " more"
lines = truncated
end
if #lines == 0 then
attrController:SetContent("No matching attributes")
else
attrController:SetContent(table.concat(lines, "\n"))
end
end

local function setupLeaderstats(ls)
statSetupDone = true
markDirty()
for _, child in ipairs(ls:GetChildren()) do
if child:IsA("ValueBase") then
local conn = child:GetPropertyChangedSignal("Value"):Connect(markDirty)
connections[#connections + 1] = conn
statListeners[child] = conn
end
end
connections[#connections + 1] = ls.ChildAdded:Connect(function(child)
markDirty()
if child:IsA("ValueBase") then
local conn = child:GetPropertyChangedSignal("Value"):Connect(markDirty)
connections[#connections + 1] = conn
statListeners[child] = conn
end
end)
connections[#connections + 1] = ls.ChildRemoved:Connect(function(child)
markDirty()
if statListeners[child] then
statListeners[child]:Disconnect()
statListeners[child] = nil
end
end)
end

local function attachStatListeners()
task.spawn(function()
local ls = LocalPlayer:WaitForChild("leaderstats", 15)
if ls and not statSetupDone then
setupLeaderstats(ls)
end
if not statSetupDone then
local watchConn
watchConn = LocalPlayer.ChildAdded:Connect(function(child)
if child.Name == "leaderstats" and not statSetupDone then
setupLeaderstats(child)
if watchConn then
watchConn:Disconnect()
end
end
end)
connections[#connections + 1] = watchConn
end
for _, attrName in ipairs(GameData.Attributes.Names) do
connections[#connections + 1] = LocalPlayer:GetAttributeChangedSignal(attrName):Connect(markDirty)
end
markDirty()
end)
end

local statTab = Window:CreateTab("Statistics", "rbxassetid://7799250894")
tabs[#tabs + 1] = statTab
statTab:CreateSection({Name = "Live Data", Description = "Read only player statistics and attributes"})

local _, _, _, lsCtrl = statTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
lsController = lsCtrl

statTab:CreateInput({
Name = "Attribute Search",
Description = "Filter attribute names case insensitive",
PlaceholderText = "example Pass or Money or Bench",
CurrentValue = "",
RemoveTextAfterFocusLost = false,
Flag = "TBZ_AttrSearch",
Callback = function(text)
state.attrSearch = text or ""
markDirty()
end,
})

local _, _, _, attrCtrl = statTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
attrController = attrCtrl

statTab:CreateButton({
Name = "Refresh Attributes",
Description = "Forces attribute monitor rebuild now",
Interact = "Refresh",
Callback = function()
markDirty()
rebuildAttributes()
Gui:Notify({Title = "TBZ", Content = "Attributes refreshed", Duration = 2})
end,
})

local farmTab = Window:CreateTab("Auto Farm", "rbxassetid://7799250894")
tabs[#tabs + 1] = farmTab
farmTab:CreateSection({Name = "Core Sequence", Description = "Throw to completion then optional Equip Best then optional Sell All"})

toggleObjects.autoThrow = farmTab:CreateToggle({
Name = "Auto Throw Cycle",
Description = "Runs the full throw sequence repeatedly",
Flag = "TBZ_AutoThrow",
CurrentValue = false,
Callback = function(on)
state.autoThrow = on
if on then
setLoop("AutoSequence", function() return state.autoThrow end, function() return CONST.THROW_DELAY end, autoSequence)
else
generation.AutoSequence = (generation.AutoSequence or 0) + 1
end
end,
})

toggleObjects.autoEquip = farmTab:CreateToggle({
Name = "Auto Equip Best",
Description = "Fires EquipBest after each completed throw while Auto Throw Cycle is active",
Flag = "TBZ_AutoEquip",
CurrentValue = false,
Callback = function(on)
state.autoEquip = on
end,
})

toggleObjects.autoSellAll = farmTab:CreateToggle({
Name = "Auto Sell All",
Description = "Fires SellAll after EquipBest at the end of each throw cycle while Auto Throw Cycle is active",
Flag = "TBZ_AutoSellAll",
CurrentValue = false,
Callback = function(on)
state.autoSellAll = on
end,
})

attachStatListeners()

setLoop("StatisticsRefresh", function() return true end, function() return CONST.STATS_REFRESH end, function()
if statDirty then
statDirty = false
rebuildLeaderstats()
rebuildAttributes()
end
end)

local function unload()
for name, _ in pairs(generation) do
generation[name] = (generation[name] or 0) + 1
end
for _, conn in ipairs(connections) do
pcall(function()
conn:Disconnect()
end)
end
connections = {}
statListeners = {}
actionLocks = {}
end

return {Tabs = tabs, Unload = unload}
end
return Framework