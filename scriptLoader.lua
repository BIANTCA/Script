pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_a6d9c3f40476", "1.0.0", false) end)
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")

local function httpGetRetry(url, tries)
	tries = tries or 3
	for i = 1, tries do
		local ok, res = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(res) == "string" and #res > 0 then
			return res
		end
		task.wait(0.5 * i)
	end
	return nil
end

local function compileSource(src, chunkName)
	if type(src) ~= "string" or #src == 0 then
		return nil, "empty source"
	end
	local fn, err = loadstring(src, chunkName or "=chunk")
	if not fn then
		return nil, tostring(err)
	end
	return fn
end

local function loadRemote(url, tries)
	local lastErr = "unknown error"
	for attempt = 1, (tries or 3) do
		local src = httpGetRetry(url, 2)
		if src then
			local fn, err = compileSource(src, "=remote")
			if fn then
				local ok, res = pcall(fn)
				if ok then
					return res
				end
				lastErr = tostring(res)
			else
				lastErr = err
			end
		else
			lastErr = "HttpGet failed: " .. url
		end
		task.wait(0.6 * attempt)
	end
	return nil, lastErr
end

local Tumblr, tumblrErr = loadRemote("https://raw.githubusercontent.com/BIANTCA/RobloxGui/refs/heads/main/hubGui.lua", 3)
if not Tumblr then
	warn("[ScriptLoader] Failed to load GUI library: " .. tostring(tumblrErr))
	error("[ScriptLoader] GUI library not loaded: " .. tostring(tumblrErr))
end

local gameInfo
local ok, info = pcall(function()
	return MarketplaceService:GetProductInfo(game.PlaceId)
end)
gameInfo = (ok and info and info.Name) or "Unknown Game"

local Window = Tumblr:Init({
	Name = "Bulb Hub",
	Subtitle = "Script loader Beta",
 HoldToDelete = false,
 NotifyPosition = "RightTop",
 DefaultTab = "Script",
	FolderName = "TumblrConfigs",
	FileName = tostring(game.GameId)..".json"
})

local MainTab = Window:CreateTab("Main", 4483362458)
_G.MainTab = MainTab
local ScriptTab = Window:CreateTab("Script", 4483362458)

Window:CreateSettingsParagraph({
	Title = "Updates !!!",
	Content = "9 Feb 26 - Favorite Script.\n21 Nov 26 - Make GUI looks simple.\n26 Nov 26 - Auto Script Tab"
})

local favoriteScripts = {}
local favoritesFolderName = "TumblrScriptFavorites"
local favoritesFileName = tostring(game.GameId) .. "_favorites.json"

if not isfolder(favoritesFolderName) then
	makefolder(favoritesFolderName)
end

local favoritesFilePath = favoritesFolderName .. "/" .. favoritesFileName

local function loadFavorites()
	if not isfile(favoritesFilePath) then
		return {}
	end

	local success, result = pcall(function()
		local data = readfile(favoritesFilePath)
		return HttpService:JSONDecode(data)
	end)

	if success and type(result) == "table" then
		return result
	end
	return {}
end

local function saveFavorites()
	local success = pcall(function()
		writefile(favoritesFilePath, HttpService:JSONEncode(favoriteScripts))
	end)

	if not success then
		warn("[ScriptLoader] Failed to save favorites")
	end
end

local function isFavorited(scriptTitle)
	for _, fav in ipairs(favoriteScripts) do
		if fav.title == scriptTitle then
			return true
		end
	end
	return false
end

local function addToFavorites(scriptData)
	if not isFavorited(scriptData.title) then
		table.insert(favoriteScripts, {
			title = scriptData.title,
			script = scriptData.script,
			game = scriptData.game,
			scriptType = scriptData.scriptType,
			isPatched = scriptData.isPatched,
			key = scriptData.key,
			isUniversal = scriptData.isUniversal,
			likeCount = scriptData.likeCount,
			dislikeCount = scriptData.dislikeCount,
			views = scriptData.views
		})
		saveFavorites()
		return true
	end
	return false
end

local function removeFromFavorites(scriptTitle)
	for i, fav in ipairs(favoriteScripts) do
		if fav.title == scriptTitle then
			table.remove(favoriteScripts, i)
			saveFavorites()
			return true
		end
	end
	return false
end

favoriteScripts = loadFavorites()

local function snapshotCoreGui()
	local t = {}
	for _, v in ipairs(CoreGui:GetChildren()) do
		t[v] = true
	end
	return t
end

local function diffCoreGui(before)
	local added = {}
	for _, v in ipairs(CoreGui:GetChildren()) do
		if not before[v] then
			table.insert(added, v)
		end
	end
	return added
end

local function waitForNewGuis(before, timeout)
	timeout = timeout or 8
	local startTime = tick()
	local lastCount = 0
	local stableSince = nil

	while tick() - startTime < timeout do
		local added = diffCoreGui(before)
		local count = #added

		if count > 0 then
			if count ~= lastCount then
				lastCount = count
				stableSince = tick()
			elseif stableSince and tick() - stableSince >= 0.6 then
				return added
			end
		end

		task.wait(0.1)
	end

	return diffCoreGui(before)
end

local function runSource(src)
	local fn, err = compileSource(src, "=script")
	if not fn then
		return false, err
	end

	local finished = false
	local success, result = true, nil

	task.spawn(function()
		local ok2, res2 = xpcall(fn, function(e)
			return tostring(e)
		end)
		success = ok2
		result = res2
		finished = true
	end)

	local t = tick()
	while not finished and tick() - t < 2 do
		task.wait(0.05)
	end

	if finished and not success then
		return false, tostring(result)
	end

	return true
end

ScriptTab:CreateSection("ScriptBlox Search")
local currentQuery = gameInfo

ScriptTab:CreateInput({
	Name = "Search Script:",
	PlaceholderText = "Game name",
	RemoveTextAfterFocusLost = false,
	CurrentValue = currentQuery,
	Callback = function(value)
		currentQuery = value
		Tumblr:Notify({
			Title = "Search Updated",
			Content = "Search query set to: "..tostring(value),
			Duration = 2
		})
	end
})

local function fetchScripts(query)
	local scripts = {}
	local page = 1
	local hasNext = true
	while hasNext do
		local url = ("https://scriptblox.com/api/script/search?q=%s&page=%d")
			:format(HttpService:UrlEncode(query), page)
		local result = httpGetRetry(url, 3)
		if not result then break end

		local ok2, data = pcall(function()
			return HttpService:JSONDecode(result)
		end)
		if not ok2 or not data.result or not data.result.scripts then break end

		for _, s in ipairs(data.result.scripts) do
			table.insert(scripts, s)
		end

		hasNext = data.result.hasNextPage or false
		page += 1
		task.wait(0.1)
	end
	return scripts
end

local function formatScriptInfo(s)
	local lines = {}
	table.insert(lines, s.scriptType == "Paid" and "💰 Paid Script" or "🆓 Free Script")
	table.insert(lines, s.isPatched and "⚠️ Patched" or "✅ Working")
	table.insert(lines, s.key and "🔒 Requires Key" or "🔓 Keyless")
	table.insert(lines, s.isUniversal and "🌐 Universal" or "🎯 Game-Specific")
	table.insert(lines, "")
	table.insert(lines,
		string.format("👍 %d   👎 %d   👁️ %d",
			s.likeCount or 0,
			s.dislikeCount or 0,
			s.views or 0
		)
	)
	return table.concat(lines, "\n")
end

local function runNow(scriptData, onSuccess, notifyKeyHint)
	local before = snapshotCoreGui()

	local okRun, err = runSource(scriptData.script)

	if not okRun then
		Tumblr:Notify({
			Title = "Error",
			Content = tostring(err),
			Duration = 5
		})
		return
	end

	local spawnedGuis = waitForNewGuis(before, 8)

	if onSuccess then
		onSuccess(spawnedGuis)
	end

	if notifyKeyHint then
		Tumblr:Notify({
			Title = "Script Executed",
			Content = "Key system script loaded. Complete the key to use.",
			Duration = 3
		})
	end
end

local function executeScript(scriptData, onSuccess)
	if scriptData.key then
		Tumblr:ConfirmationAction({
			Title = "🔒 Key System Detected",
			Message = string.format(
				"This script requires a key system.\n\n" ..
				"Script: %s\n\n" ..
				"⚠️ You will need to complete the key system to use this script.\n\n" ..
				"Do you want to continue?",
				scriptData.title or "Unknown"
			),
			ConfirmText = "Continue",
			CancelText = "Cancel",
			OnConfirm = function()
				task.spawn(runNow, scriptData, onSuccess, true)
			end,
			OnCancel = function()
				Tumblr:Notify({
					Title = "Cancelled",
					Content = "Script execution cancelled",
					Duration = 2
				})
			end
		})
	else
		task.spawn(runNow, scriptData, onSuccess, false)
	end
end

local runButtons = {}
local runStates = {}

local function getKey(title)
	local key = title
	local n = 2
	while runButtons[key] do
		key = title .. " (" .. n .. ")"
		n += 1
	end
	return key
end

local function createScriptButton(s, isFavorite)
	local gameName = (s.game and s.game.name) or "Unknown Game"
	local title = s.title or "Untitled"

	local sectionTitle = isFavorite and "⭐ " .. gameName or gameName
	ScriptTab:CreateSection(sectionTitle)

	ScriptTab:CreateParagraph({
		Title = (isFavorite and "⭐ " or "") .. title,
		Content = formatScriptInfo(s)
	})

	local key = getKey(title)
	runStates[key] = { running = false, guis = {} }

	runButtons[key] = ScriptTab:CreateButton({
		Name = title,
		Interact = "Run",
		Callback = function()
			local state = runStates[key]

			if not state.running then
				executeScript(s, function(guis)
					state.guis = guis

					if #state.guis == 0 then
						Tumblr:Notify({
							Title = "Notice",
							Content = title .. ": GUI not detected.",
							Duration = 3
						})
						return
					end

					state.running = true
					runButtons[key]:Set("Interact", "Delete UI")

					Tumblr:Notify({
						Title = "Success",
						Content = title .. " detected & tracked.",
						Duration = 3
					})
				end)
			else
				for _, gui in ipairs(state.guis) do
					pcall(function()
						gui:Destroy()
					end)
				end

				state.guis = {}
				state.running = false
				runButtons[key]:Set("Interact", "Run")

				Tumblr:Notify({
					Title = "Removed",
					Content = title .. " UI removed.",
					Duration = 3
				})
			end
		end
	})

	local favButton
	local function refreshFavButton()
		local fav = isFavorited(title)
		favButton:Set("Name", (fav and "★ " or "☆ ") .. title)
		favButton:Set("Interact", fav and "Unfavorite" or "Favorite")
	end

	favButton = ScriptTab:CreateButton({
		Name = (isFavorited(title) and "★ " or "☆ ") .. title,
		Interact = isFavorited(title) and "Unfavorite" or "Favorite",
		Callback = function()
			if isFavorited(title) then
				if removeFromFavorites(title) then
					Tumblr:Notify({ Title = "Removed", Content = "Removed from favorites", Duration = 2 })
				end
			else
				if addToFavorites(s) then
					Tumblr:Notify({ Title = "Added", Content = "Added to favorites!", Duration = 2 })
				end
			end
			refreshFavButton()
		end
	})
end

local function showScripts(scripts)
	for i, s in ipairs(scripts) do
		createScriptButton(s, false)
	end
end

local function showFavorites()
	if #favoriteScripts > 0 then
		for _, fav in ipairs(favoriteScripts) do
			createScriptButton(fav, true)
		end
	end
end

ScriptTab:CreateButton({
	Name = "Load Scripts",
	Callback = function()
		local scripts = fetchScripts(currentQuery)
		if scripts and #scripts > 0 then
			Tumblr:Notify({
				Title = "Updated",
				Content = "Loaded "..#scripts.." scripts (including key scripts).",
				Duration = 3
			})
			showScripts(scripts)
		else
			Tumblr:Notify({
				Title = "No Scripts",
				Content = "No scripts found.",
				Duration = 3
			})
		end
	end
})

showFavorites()

ScriptTab:CreateButton({
	Name = "Clear All Favorites",
	Callback = function()
		if #favoriteScripts == 0 then
			Tumblr:Notify({
				Title = "No Favorites",
				Content = "You don't have any favorites yet",
				Duration = 2
			})
			return
		end

		Tumblr:ConfirmationAction({
			Title = "Clear Favorites",
			Message = string.format(
				"Are you sure you want to remove all %d favorite script(s) for this game?",
				#favoriteScripts
			),
			ConfirmText = "Clear All",
			CancelText = "Cancel",
			OnConfirm = function()
				favoriteScripts = {}
				saveFavorites()

				for _, child in ipairs(ScriptTab.TabContent:GetChildren()) do
					if child:IsA("Frame") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
						child:Destroy()
					end
				end

				Tumblr:Notify({
					Title = "Cleared",
					Content = "All favorites removed",
					Duration = 2
				})
			end
		})
	end
})

task.spawn(function()
	local Universal, uniErr = loadRemote("https://pastebin.com/raw/436invAL", 3)
	if not Universal then
		warn("[ScriptLoader] Failed to load Universal tab: " .. tostring(uniErr))
		Tumblr:Notify({
			Title = "Universal Tab Error",
			Content = tostring(uniErr),
			Duration = 5
		})
		return
	end

	local okUni, errUni = pcall(function()
		Universal.CreateUniversalTab(
			Window,
			Tumblr,
			game:GetService("Players"),
			game:GetService("RunService")
		)
	end)

	if not okUni then
		warn("[ScriptLoader] Universal tab error: " .. tostring(errUni))
		Tumblr:Notify({
			Title = "Universal Tab Error",
			Content = tostring(errUni),
			Duration = 5
		})
	end
end)
