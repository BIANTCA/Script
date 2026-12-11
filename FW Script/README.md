# BulbGui Framework

A lightweight, plugin-style framework for building Roblox executor scripts.
It consists of three parts:

| Part | What it does |
|------|--------------|
| **BulbGui** | The UI library (window, tabs, toggles, sliders, dropdowns, notifications, config saving). |
| **Framework scripts** | Per-game modules that follow one fixed contract: `Framework.AddScript(Window, Gui)`. |
| **Script Loader** | Creates the window once, picks the right framework script for the current game, and runs it. |

> **Disclaimer:** This project is for educational purposes. Using scripts in Roblox experiences may violate the Roblox Terms of Service. Use at your own risk.

---

## Table of Contents

1. [Architecture](#architecture)
2. [Is this really a framework?](#is-this-really-a-framework)
3. [Simplest Usage](#simplest-usage)
4. [Quick Start](#quick-start)
5. [Script Loader](#script-loader)
6. [Writing a Framework Script](#writing-a-framework-script)
7. [BulbGui API Reference](#bulbgui-api-reference)
8. [Themes](#themes)
9. [Config and Flags](#config-and-flags)
10. [Lifecycle and Unload](#lifecycle-and-unload)
11. [Best Practices](#best-practices)
12. [Project Structure](#project-structure)
13. [FAQ](#faq)

---

## Architecture

```
┌──────────────────────────────────────────────┐
│                 Script Loader                │
│  1. Load BulbGui                             │
│  2. Gui:Init(config)  ->  Window / Gui       │
│  3. Pick framework script by GameId/PlaceId  │
│  4. handle = Framework.AddScript(Window, Gui)│
└───────────────┬──────────────────────────────┘
                │ injects Window + Gui
                ▼
┌──────────────────────────────────────────────┐
│            Framework Script (per game)       │
│  - creates tabs and controls                 │
│  - runs automation loops (generation-based)  │
│  - returns { Tabs, Unload }                  │
└───────────────┬──────────────────────────────┘
                │ uses
                ▼
┌──────────────────────────────────────────────┐
│                   BulbGui                    │
│  CreateTab / CreateToggle / CreateSlider ... │
│  Notify / ConfirmationAction / Config save   │
└──────────────────────────────────────────────┘
```

The loader never knows what a game script does, and a game script never creates its own window. Both sides only agree on the contract below.

### The contract

```lua
local Framework = {}

function Framework.AddScript(Window, Gui)
    return {
        Tabs = {},
        Unload = function() end
    }
end

return Framework
```

- **Input:** `Window` (used to create tabs) and `Gui` (used for notifications and dialogs). With BulbGui both point to the same object.
- **Output:** a table with the created `Tabs` and an `Unload` function that stops every loop and disconnects every connection.

---

## Is this really a framework?

Strictly speaking, the pieces are different things:

- **BulbGui** is a *library*. Your code calls it.
- **Framework scripts** are *plugins/modules* that follow a convention.
- **The loader + the `AddScript` contract** is what makes it a *micro-framework*: the loader controls the flow and calls your module, and your module must follow the structure and lifecycle (`AddScript` in, `Unload` out).

So "framework" is a fair name for the whole system, with the honest qualifier that it is a **small, plugin-based framework** rather than a full one. Things a larger framework would add: a game registry with metadata, shared services (remote utilities, state store, scheduler), dependency injection, versioning, and automatic unload on re-execute. Several of these are easy to add later (see [Script Loader](#script-loader)).

---

## Simplest Usage

Paste this single line into your executor and run it. The loader creates the window, detects the current game, and loads the matching framework script automatically for productiob:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/fwLoader.lua"))()
```

Beta:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/fwLoaderBeta.lua"))()
```

If the current game is not supported, the loader shows a notification instead of loading a script.

---

## Quick Start

Prefer to build your own loader? Follow these steps.

1. Host `BulbGui.lua` (or use a raw GitHub URL).
2. Create a loader (see below) or run this minimal example in your executor:

```lua
local Gui = loadstring(game:HttpGet("https://raw.githubusercontent.com/<user>/<repo>/main/BulbGui.lua"))()

local Window = Gui:Init({
    Name = "My Hub",
    Subtitle = "Framework v1",
    FolderName = "MyHubConfigs",
    FileName = tostring(game.GameId) .. ".json"
})

local Tab = Window:CreateTab("Main", 4483362458)

Tab:CreateSection("Example")

Tab:CreateButton({
    Name = "Say Hello",
    Description = "Shows a notification",
    Interact = "Run",
    Callback = function()
        Gui:Notify({ Title = "Hello", Content = "It works", Duration = 3 })
    end
})
```

---

## Script Loader

The loader is the entry point users execute. Its jobs:

1. Unload any previous instance (so re-executing does not stack loops).
2. Load BulbGui and create the window.
3. Look up the framework script for the current game.
4. Run `AddScript` safely and keep the returned handle.

### Example loader

```lua
local BASE = "https://raw.githubusercontent.com/<user>/<repo>/main/"

local Games = {
    [1234567890] = "scripts/GameA.lua",
    [9876543210] = "scripts/GameB.lua"
}

if getgenv().BulbFramework and getgenv().BulbFramework.Unload then
    pcall(getgenv().BulbFramework.Unload)
end

local Gui = loadstring(game:HttpGet(BASE .. "BulbGui.lua"))()

local Window = Gui:Init({
    Name = "My Hub",
    Subtitle = "Script loader",
    FolderName = "MyHubConfigs",
    FileName = tostring(game.GameId) .. ".json"
})

local path = Games[game.GameId]

if not path then
    Gui:Notify({
        Title = "Unsupported Game",
        Content = "No framework script for GameId " .. tostring(game.GameId),
        Duration = 4
    })
    return
end

local ok, Framework = pcall(function()
    return loadstring(game:HttpGet(BASE .. path))()
end)

if not ok or type(Framework) ~= "table" or type(Framework.AddScript) ~= "function" then
    Gui:Notify({
        Title = "Load Failed",
        Content = "Could not load " .. path,
        Duration = 4
    })
    return
end

local started, handle = pcall(Framework.AddScript, Window, Gui)

if started and type(handle) == "table" then
    local previousUnload = handle.Unload
    getgenv().BulbFramework = {
        Unload = function()
            if previousUnload then pcall(previousUnload) end
            local screenGui = game:GetService("CoreGui"):FindFirstChild("BulbGui")
            if screenGui then screenGui:Destroy() end
            getgenv().BulbFramework = nil
        end
    }
else
    Gui:Notify({
        Title = "Script Error",
        Content = tostring(handle),
        Duration = 5
    })
end
```

### Loader variant: ScriptBlox search tab

The included `ScriptLoader.lua` shows a second style: instead of one fixed script per game, it adds a **Script** tab that searches ScriptBlox by game name, lists the results, and runs a selected script. It also tracks any GUI the script spawns into `CoreGui` (by snapshotting `CoreGui` before and after running) so the **Delete Script UI** button can remove it.

You can combine both: use the registry for your own supported games, and offer the search tab for everything else.

---

## Writing a Framework Script

### Template

```lua
local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local localPlayer = Players.LocalPlayer
    local generation = {}
    local connections = {}
    local state = { loopDelay = 0.2, autoAction = false }

    local function resolve(root, ...)
        local current = root
        for _, name in ipairs({...}) do
            current = current and current:FindFirstChild(name)
            if not current then return nil end
        end
        return current
    end

    local function fire(remote, ...)
        if not remote then return false, "missing remote" end
        if remote:IsA("RemoteEvent") then
            return pcall(remote.FireServer, remote, ...)
        elseif remote:IsA("RemoteFunction") then
            return pcall(remote.InvokeServer, remote, ...)
        end
        return false, "wrong type"
    end

    local function getCharacter()
        local char = localPlayer.Character
        if not char then return nil end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return nil end
        return char, hum, hrp
    end

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        if not isActive then return end

        local mine = generation[name]
        local function alive()
            return generation[name] == mine
        end

        task.spawn(function()
            while alive() do
                local ok, err = pcall(fn, alive)
                if not ok then
                    warn("[" .. name .. "] " .. tostring(err))
                end
                task.wait(intervalFn())
            end
        end)
    end

    local ActionRemote = resolve(ReplicatedStorage, "Remotes", "Events", "ActionRemote")

    local MainTab = Window:CreateTab("Main", 4483362458)

    MainTab:CreateSection("Automation")

    MainTab:CreateSlider({
        Name = "Loop Delay",
        Description = "Minimum time between actions",
        Range = {0.1, 5},
        Increment = 0.1,
        CurrentValue = 0.2,
        Suffix = "s",
        Flag = "GA_LoopDelay",
        Callback = function(value)
            state.loopDelay = value
        end
    })

    MainTab:CreateToggle({
        Name = "Auto Action",
        Description = "Fires ActionRemote repeatedly",
        Flag = "GA_AutoAction",
        CurrentValue = false,
        Callback = function(value)
            state.autoAction = value
            setLoop("AutoAction", value, function()
                return state.loopDelay + math.random() * 0.1
            end, function(alive)
                if not alive() or not ActionRemote then return end
                if not getCharacter() then return end
                fire(ActionRemote)
            end)
        end
    })

    return {
        Tabs = { Main = MainTab },
        Unload = function()
            for name in pairs(generation) do
                generation[name] = generation[name] + 1
            end
            for _, connection in ipairs(connections) do
                pcall(function() connection:Disconnect() end)
            end
            table.clear(connections)
        end
    }
end

return Framework
```

### Rules every framework script should follow

- Declare every upvalue (for example `idleConn`) **before** the closures that use it. A variable declared afterwards becomes a global and the closure will not see the local.
- Run every automation through `setLoop` so toggling off immediately invalidates the running task.
- Never index an instance without a guard. Use `resolve` or `FindFirstChild`.
- Store every `:Connect` result in `connections` so `Unload` can release it.
- Prefix every `Flag` (`GA_`, `SA_`, ...) to avoid collisions between scripts.
- Put risky or likely-rejected actions in a separate tab and use `Gui:ConfirmationAction` for irreversible ones.

---

## BulbGui API Reference

### Window

| Method | Description |
|--------|-------------|
| `Gui:Init(config)` | Creates the window. `config`: `Name`, `Subtitle`, `Size`, `FolderName`, `FileName`, `LoadedNotification`. Returns the Gui object. |
| `Window:CreateTab(name, iconId)` | Creates a tab and returns a tab object. Also accepts a table: `{Name, Icon}`. |
| `Gui:Notify(config)` | `Title`, `Content`, `Duration`, `Image`. |
| `Gui:ConfirmationAction(config)` | `Title`, `Message`, `ConfirmText`, `CancelText`, `OnConfirm`, `OnCancel`. |

### Controls (called on a tab)

| Method | Main fields | Returned object |
|--------|-------------|-----------------|
| `CreateSection(nameOrConfig)` | `Name`, `Description` | frame |
| `CreateButton(config)` | `Name`, `Description`, `Interact`, `Callback`, `DeleteMode` | `Set(property, value)` for `Name`, `Interact`, `Visible`, `Callback` |
| `CreateToggle(config)` | `Name`, `Description`, `Flag`, `CurrentValue`, `Callback(state)` | `Set(state)`, `State()` |
| `CreateSlider(config)` | `Name`, `Description`, `Range`, `Increment`, `CurrentValue`, `Suffix`, `Flag`, `Callback(value)` | `Set(value)` |
| `CreateDropdown(config)` | `Name`, `Description`, `Options`, `CurrentOption`, `MultipleOptions`, `Flag`, `Callback` | `Set`, `Add`, `Remove`, `Clear`, `Refresh(options, keepCurrent)`, `State()` |
| `CreateInput(config)` | `Name`, `Description`, `PlaceholderText`, `CurrentValue`, `RemoveTextAfterFocusLost`, `Flag`, `Callback(text)` | `Set(value)`, `Get()` |
| `CreateKeybind(config)` | `Name`, `Description`, `CurrentKeybind`, `HoldToInteract`, `Callback` | `Set(keyCode)`, `Key()` |
| `CreateParagraph(config)` | `Title`, `Content`, `Icon`, `Copyable` | 4th return value is a controller: `Set`, `SetTitle`, `SetContent`, `Get` |

### Settings tab helpers

`CreateSettingsSection`, `CreateSettingsToggle`, `CreateSettingsSlider`, `CreateSettingsDropdown`, `CreateSettingsButton`, `CreateSettingsParagraph`, `CreateSettingsInput`, `CreateSettingsKeybind` place controls in the built-in Settings page instead of a tab.

### Live status panel example

```lua
local _, _, _, status = MainTab:CreateParagraph({
    Title = "Status",
    Content = "Idle"
})

status:SetContent("Running")
```

---

## Themes

All themes expose the same API, so a framework script works with any of them by changing only the library URL in the loader.

| Theme | Style | Layout |
|-------|-------|--------|
| BulbGui V2 | Dark teal | Header on top, horizontal tabs |
| BulbGui V3 | Neo-brutal paper (cream, thick black borders, hard shadows) | Header on top, vertical sidebar |
| LuaCxre GUI V1 | Royal violet | Sidebar on the left, settings and close in the footer |
| JH GUI V1 | Gold crown on navy | Header on top, tab dock at the bottom |

Notes:

- Tab deletion works the same everywhere: **hold the tab button for 0.8 seconds**.
- In JH GUI, `CreateSection` creates a collapsible panel and the elements after it go inside that panel until the next `CreateSection` or `EndSection`. In the other themes, a section is only a divider.
- Notification position differs per theme (bottom right, top center, and so on).
- The toggle button (floating icon) can be dragged and opens or closes the window.

---

## Config and Flags

- Any control with a `Flag` is saved to `FolderName/FileName` using `writefile` and restored on the next run.
- Use the game id in the file name so every game keeps its own settings: `FileName = tostring(game.GameId) .. ".json"`.
- Window size and position are stored in the same file (`_WindowWidth`, `_WindowHeight`, `_WindowPosX`, `_WindowPosY`).
- Executors without file functions cannot save configs. LuaCxre and JH themes detect this and continue without saving.

---

## Lifecycle and Unload

1. Loader calls `AddScript`.
2. Script creates controls and starts loops only when toggles are on (or restored as on from the saved config).
3. On re-execute or manual unload, the loader calls `handle.Unload()`.
4. `Unload` bumps every loop generation (all loops stop on their next check) and disconnects every stored connection.

---

## Best Practices

- Fire remotes only with arguments you have verified from a remote spy or from the game's own scripts. Do not guess argument order.
- Read live state (leaderstats, attributes, data remotes) before acting, and check requirements before buying, entering, or rebirthing.
- Add a small random jitter to loop intervals and respect known cooldowns.
- Handle respawn: `getCharacter()` returns nothing while dead, so loops simply skip that tick.
- Keep configuration data (names, ids, requirements) in one table at the top of the script instead of scattering literals through callbacks.

---

## Project Structure

```
.
├── BulbGui.lua              UI library (any theme with the same API)
├── Loader.lua               Entry point / script loader
├── ScriptLoader.lua         Optional: ScriptBlox search loader
├── scripts/
│   ├── GameA.lua            Framework script (AddScript contract)
│   └── GameB.lua
└── README.md
```

---

## FAQ

**Can I use one framework script with different themes?**
Yes. Only the library URL in the loader changes.

**Why does my toggle stay running after I turn it off?**
The loop was not started through `setLoop`, or a variable it depends on was declared after the closure and is a global. Use the template above.

**Why is `idleConn` nil inside my Anti-AFK toggle?**
It was declared with `local idleConn` after the toggle was created. Declare it before.

**How do I add a new game?**
Create `scripts/YourGame.lua` using the template, then add its `GameId` and path to the `Games` table in the loader.

**Can I add my own library theme?**
Yes, as long as it implements `Init`, `CreateTab`, the control methods, `Notify` and `ConfirmationAction` with the same fields.
