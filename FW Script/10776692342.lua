	local function addHerd(entry)
		if type(entry) ~= "table" or type(entry.Id) ~= "number" or type(entry.T0) ~= "number" or type(entry.Name) ~= "string" then
			return
		end
		herds[entry.Id] = entry
	end

	local function removeHerd(herdId)
		herds[herdId] = nil
		recentlyShot[herdId] = nil
	end

	if remotes.HerdSpawn then
		track(remotes.HerdSpawn.OnClientEvent:Connect(addHerd))
	end
	if remotes.HerdKill then
		track(remotes.HerdKill.OnClientEvent:Connect(removeHerd))
	end
	if remotes.HerdRefused then
		track(remotes.HerdRefused.OnClientEvent:Connect(removeHerd))
	end

	local function seedHerds()
		local listRemote = remotes.HerdList
		local reach = LocalPlayer:GetAttribute(GameData.Attributes.ReachStage)
		if not listRemote or type(reach) ~= "number" then
			return
		end
		for stage = 1, math.min(reach, GameData.Herd.MaxStagesDrawn) do
			local ok, result = fire(listRemote, stage)
			if ok and type(result) == "table" then
				for _, entry in ipairs(result) do
					addHerd(entry)
				end
			end
		end
	end

	local function shootOnce(ignoreRarity)
		if not getCharacter() or not scopeReach then
			return
		end
		local now = Workspace:GetServerTimeNow()
		local minRank = ignoreRarity and 1 or (GameData.TierRank[state.minRarityShoot] or 1)
		local best, bestPosition, bestRank, bestDistance = nil, nil, 0, 0
		for herdId, entry in pairs(herds) do
			local position = GameData.Formulas.herdPosition(entry, now)
			local shotAt = recentlyShot[herdId]
			if not position then
				herds[herdId] = nil
				recentlyShot[herdId] = nil
			elseif not (shotAt and os.clock() - shotAt < GameData.Herd.KillLock) then
				local info = GameData.Creatures[entry.Name]
				local rank = info and GameData.TierRank[info.tier]
				if rank and rank >= minRank then
					local okReach, reachable = pcall(scopeReach.canShoot, LocalPlayer, position.Z)
					if okReach and reachable then
						local distance = math.abs(position.X)
						local better
						if not best then
							better = true
						elseif state.targetPriority == "Nearest" then
							better = distance < bestDistance
						else
							better = rank > bestRank or (rank == bestRank and distance < bestDistance)
						end
						if better then
							best, bestPosition, bestRank, bestDistance = entry, position, rank, distance
						end
					end
				end
			end
		end
		if not best then
			return
		end
		local luckyOn = LocalPlayer:GetAttribute(GameData.LuckySnipe.OffAttribute) ~= true
		if send("ShotFx", bestPosition) and send("HerdShoot", best.Id, luckyOn) then
			recentlyShot[best.Id] = os.clock()
		end
	end

	local function nextGun()
		local owned = GameData.Formulas.ownedGuns(LocalPlayer:GetAttribute(GameData.Attributes.OwnedGuns))
		for _, gun in ipairs(GameData.GunOrder) do
			if not owned[gun.Id] then
				return gun
			end
		end
		return nil
	end

	local function gunPrice(gun)
		if LocalPlayer:GetAttribute(GameData.Attributes.DevFreeGuns) then
			return 0
		end
		return gun.Price
	end

	local function nearestPad()
		local bestPosition, bestDistance = nil, math.huge
		for _, pad in ipairs(CollectionService:GetTagged(GameData.GunShop.PadTag)) do
			local position = positionOf(pad)
			if position then
				local distance = distanceTo(position)
				if distance < bestDistance then
					bestPosition, bestDistance = position, distance
				end
			end
		end
		return bestPosition, bestDistance
	end

	local function buyGunTick()
		local gun = nextGun()
		if not gun or money() < gunPrice(gun) or os.clock() - lastPurchase < 0.5 then
			return
		end
		local padPosition, padDistance = nearestPad()
		if not padPosition then
			notifyOnce("nopad", "Gun Shop", "No gun shop pad was found")
			return
		end
		submitJob("BuyGun", Priority.BuyGun, tostring(gun.Id), function(context)
			if padDistance > GameData.GunShop.ServerReach - 4 then
				if not moveTo(padPosition + Vector3.new(0, 3, 0), {isCancelled = context.cancelled}) then
					return
				end
			end
			if context.cancelled() then
				return
			end
			local latest = nextGun()
			if latest and latest.Id == gun.Id and money() >= gunPrice(gun) and os.clock() - lastPurchase >= 0.5 then
				lastPurchase = os.clock()
				send("GunShopBuy", gun.Id)
				task.wait(0.6)
			end
		end)
	end

	local function equipGunTick()
		local owned = GameData.Formulas.ownedGuns(LocalPlayer:GetAttribute(GameData.Attributes.OwnedGuns))
		local best = nil
		for _, gun in ipairs(GameData.GunOrder) do
			if owned[gun.Id] then
				best = gun
			end
		end
		if best and LocalPlayer:GetAttribute(GameData.Attributes.GunId) ~= best.Id then
			send("GunShopEquip", best.Id)
		end
	end

	local function equipPetsTick()
		local inventoryState = getInventoryState()
		if not inventoryState or type(inventoryState.MaxEquipped) ~= "number" or inventoryState.MaxEquipped <= 0 then
			return
		end
		for _, pet in ipairs(inventoryState.Pets) do
			if pet.Equipped ~= true then
				send("EggAction", "EquipBest")
				return
			end
		end
	end

	local function sellPetsTick()
		local inventoryState = getInventoryState()
		if not inventoryState then
			return
		end
		local minRank = GameData.TierRank[state.minRaritySell] or 1
		for _, pet in ipairs(inventoryState.Pets) do
			local info = GameData.Creatures[pet.Animal]
			local rank = info and GameData.TierRank[info.tier]
			if pet.Equipped ~= true and pet.Limited ~= true and type(pet.Id) == "number" and rank and rank < minRank then
				send("EggAction", "Sell", pet.Id)
				return
			end
		end
	end

	local function afkLevel()
		local value = LocalPlayer:GetAttribute(GameData.AfkStation.LevelAttribute)
		return type(value) == "number" and value or 0
	end

	local function afkUpgradeTick()
		local nextLevel = GameData.AfkStation.Levels[afkLevel() + 1]
		if not nextLevel or money() < nextLevel.Price or os.clock() - lastPurchase < 0.5 then
			return
		end
		lastPurchase = os.clock()
		send("AfkUpgrade")
	end

	local function afkBoostTick()
		if LocalPlayer:GetAttribute(GameData.Attributes.AfkTraining) ~= true then
			return
		end
		local untilTime = LocalPlayer:GetAttribute(GameData.AfkStation.Boost.Attribute)
		if type(untilTime) == "number" and untilTime > Workspace:GetServerTimeNow() then
			return
		end
		send("AfkBoost")
	end

	local function markDirty()
		statsDirty = true
	end

	local function clearStatConnections()
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		table.clear(statConnections)
	end

	local function bindLeaderstats(folder)
		if folder == currentLeaderstats then
			return
		end
		clearStatConnections()
		currentLeaderstats = folder
		markDirty()
		if not folder then
			return
		end
		local function watch(child)
			if child:IsA("ValueBase") then
				table.insert(statConnections, child.Changed:Connect(markDirty))
			end
			markDirty()
		end
		for _, child in ipairs(folder:GetChildren()) do
			watch(child)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(watch))
		table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
	end

	local function shownValue(value)
		local valueType = type(value)
		if valueType == "number" then
			return formatNumber(value)
		end
		if valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local function sortedLines(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.text)
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function nextGoalText()
		local lines = {}
		local current = money()
		local gun = nextGun()
		if gun then
			local price = gunPrice(gun)
			table.insert(lines, string.format("Gun %s: %s / %s, remaining %s", gun.Name, formatNumber(current), formatNumber(price), formatNumber(math.max(price - current, 0))))
		end
		local afkNext = GameData.AfkStation.Levels[afkLevel() + 1]
		if afkNext then
			table.insert(lines, string.format("AFK %s: %s / %s, remaining %s", afkNext.Name, formatNumber(current), formatNumber(afkNext.Price), formatNumber(math.max(afkNext.Price - current, 0))))
		end
		local points = LocalPlayer:GetAttribute(GameData.Scope.PointsAttribute)
		if type(points) == "number" then
			local nextStage = GameData.Stages[GameData.Formulas.reachedStage(points) + 1]
			if nextStage then
				table.insert(lines, string.format("Range stage %d: %s / %s points, remaining %s", nextStage.Order, formatNumber(points), formatNumber(nextStage.ScopePoints), formatNumber(math.max(nextStage.ScopePoints - points, 0))))
			end
		end
		local farmLevel = LocalPlayer:GetAttribute(GameData.Attributes.FarmLevel)
		local farmPrice = type(farmLevel) == "number" and GameData.Farm.Prices[farmLevel + 1]
		if farmPrice then
			table.insert(lines, string.format("Farm level %d: %s / %s, remaining %s", farmLevel + 1, formatNumber(current), formatNumber(farmPrice), formatNumber(math.max(farmPrice - current, 0))))
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function stageStatusText()
		local reach = LocalPlayer:GetAttribute(GameData.Attributes.ReachStage)
		local stageName = "Unknown"
		if type(reach) == "number" then
			local stages = Workspace:FindFirstChild(GameData.Paths.WorkspaceStages)
			local stageModel = stages and stages:FindFirstChild("Stage" .. reach)
			local nameValue = stageModel and stageModel:GetAttribute(GameData.Attributes.StageName)
			stageName = type(nameValue) == "string" and nameValue or ("Stage " .. reach)
		end
		local tracked = 0
		for _ in pairs(herds) do
			tracked = tracked + 1
		end
		local active = toggles.AutoShoot and toggles.AutoShoot.State() or toggles.KillAll and toggles.KillAll.State()
		local points = LocalPlayer:GetAttribute(GameData.Scope.PointsAttribute)
		local requirement = "No data"
		if type(points) == "number" then
			local nextStage = GameData.Stages[GameData.Formulas.reachedStage(points) + 1]
			if nextStage then
				requirement = string.format("%s points for stage %d", formatNumber(nextStage.ScopePoints), nextStage.Order)
			else
				requirement = "Maximum range reached"
			end
		end
		return string.format("Stage: %s\nAnimals alive: %d of %d\nTarget: %s\nState: %s\nNext requirement: %s", stageName, tracked, tracked, state.targetPriority, active and "Attacking" or "Idle", requirement)
	end

	local tabs = {}
	tabs.Statistics = Window:CreateTab("Statistics", 4483362458)
	tabs.AutoFarm = Window:CreateTab("Auto Farm", 4483362458)
	tabs.Stages = Window:CreateTab("Stages", 4483362458)
	tabs.Shop = Window:CreateTab("Shop and Eggs", 4483362458)
	tabs.Progress = Window:CreateTab("Rebirth and Progress", 4483362458)
	tabs.Teleport = Window:CreateTab("Teleport", 4483362458)
	tabs.Utils = Window:CreateTab("Utils", 4483362458)
	tabs.Experimental = Window:CreateTab("Experimental", 4483362458)

	local function addToggle(tab, key, config)
		config.Flag = "SH_" .. key
		local object = tab:CreateToggle(config)
		toggles[key] = object
		return object
	end

	local _, _, _, leaderController = tabs.Statistics:CreateParagraph({
		Title = "Leaderstats",
		Content = "No data",
	})
	local _, _, _, attributeController = tabs.Statistics:CreateParagraph({
		Title = "Player Attributes",
		Content = "No data",
	})

	local function rebuildStatistics()
		local leaderEntries = {}
		if currentLeaderstats then
			for _, child in ipairs(currentLeaderstats:GetChildren()) do
				if child:IsA("ValueBase") then
					table.insert(leaderEntries, {name = child.Name, text = child.Name .. ": " .. shownValue(child.Value)})
				end
			end
		end
		local attributeEntries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeEntries, {name = name, text = name .. ": " .. shownValue(value)})
		end
		leaderController:SetContent(sortedLines(leaderEntries))
		attributeController:SetContent(sortedLines(attributeEntries))
	end

	tabs.AutoFarm:CreateSection({Name = "Shooting", Description = "Shoots tracked animals"})
	addToggle(tabs.AutoFarm, "AutoShoot", {
		Name = "Auto Shoot",
		Description = "Shoots animals inside your scope range, REMOTE-ONLY",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoShoot", on, function()
				return rateInterval("HerdShoot", state.shotDelay)
			end, function()
				shootOnce(false)
			end)
			if on then
				task.spawn(seedHerds)
			end
		end,
	})
	local rarityShootDropdown = tabs.AutoFarm:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Animals below this rarity are not shot",
		Options = table.clone(RarityOrder),
		CurrentOption = RarityOrder[1],
		Flag = "SH_MinRarityShoot",
		Callback = function(option)
			if type(option) == "string" then
				state.minRarityShoot = option
			end
		end,
	})
	state.minRarityShoot = rarityShootDropdown.State() or RarityOrder[1]
	local priorityDropdown = tabs.AutoFarm:CreateDropdown({
		Name = "Target Priority",
		Description = "Rarest First picks the highest rarity, Nearest picks the closest to the center",
		Options = {"Rarest First", "Nearest"},
		CurrentOption = "Rarest First",
		Flag = "SH_TargetPriority",
		Callback = function(option)
			if type(option) == "string" then
				state.targetPriority = option
			end
		end,
	})
	state.targetPriority = priorityDropdown.State() or "Rarest First"
	tabs.AutoFarm:CreateSlider({
		Name = "Shot Delay",
		Description = "Seconds between shots, never below the game cooldown",
		Range = {0.35, 3},
		Increment = 0.05,
		CurrentValue = 0.4,
		Suffix = "s",
		Flag = "SH_ShotDelay",
		Callback = function(value)
			state.shotDelay = value
		end,
	})
	tabs.AutoFarm:CreateButton({
		Name = "Refresh Animals",
		Description = "Requests the animal list for reached stages",
		Interact = "Refresh",
		Callback = function()
			task.spawn(seedHerds)
		end,
	})

	local _, _, _, stageController = tabs.Stages:CreateParagraph({
		Title = "Stage Status",
		Content = "No data",
	})
	tabs.Stages:CreateSection({Name = "Combat", Description = "Animals have no health, a shot catches them"})
	addToggle(tabs.Stages, "KillAll", {
		Name = "Kill All Mobs",
		Description = "Shoots every animal in range regardless of rarity, REMOTE-ONLY",
		CurrentValue = false,
		Callback = function(on)
			setLoop("KillAll", on, function()
				return rateInterval("HerdShoot", state.shotDelay)
			end, function()
				shootOnce(true)
			end)
			if on then
				task.spawn(seedHerds)
			end
		end,
	})
	addToggle(tabs.Stages, "AutoStage", {
		Name = "Auto Stage",
		Description = "Unverified: stage entry is not defined in the files",
		CurrentValue = false,
		Callback = function(on)
			if on then
				notifyOnce("unverified_stage", "Auto Stage", "Unverified: needs more data")
			end
		end,
	})
	addToggle(tabs.Stages, "AutoAdvance", {
		Name = "Auto Advance",
		Description = "Unverified: advancing depends on Scope points, no remote found",
		CurrentValue = false,
		Callback = function(on)
			if on then
				notifyOnce("unverified_advance", "Auto Advance", "Unverified: needs more data")
			end
		end,
	})

	tabs.Shop:CreateSection({Name = "Guns", Description = "Buy and equip guns"})
	addToggle(tabs.Shop, "AutoBuyGun", {
		Name = "Auto Buy Gun",
		Description = "Buys the next gun when affordable, moves to the pad within server reach",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoBuyGun", on, function()
				return rateInterval("GunShopBuy", state.buyDelay)
			end, buyGunTick)
			if not on then
				removeJobs("BuyGun")
			end
		end,
	})
	addToggle(tabs.Shop, "AutoEquipGun", {
		Name = "Auto Equip Best Gun",
		Description = "Equips the highest owned gun, may need shop proximity",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoEquipGun", on, function()
				return rateInterval("GunShopEquip", state.equipDelay)
			end, equipGunTick)
		end,
	})
	tabs.Shop:CreateSlider({
		Name = "Buy Delay",
		Description = "Seconds between purchase checks",
		Range = {1, 30},
		Increment = 1,
		CurrentValue = 2,
		Suffix = "s",
		Flag = "SH_BuyDelay",
		Callback = function(value)
			state.buyDelay = value
		end,
	})
	tabs.Shop:CreateSection({Name = "Animals", Description = "Equip and sell animals"})
	addToggle(tabs.Shop, "AutoEquipPets", {
		Name = "Auto Equip Best Animals",
		Description = "Fires Equip Best when unequipped animals exist, REMOTE-ONLY",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoEquipPets", on, function()
				return rateInterval("EggAction", state.equipDelay)
			end, equipPetsTick)
		end,
	})
	tabs.Shop:CreateSlider({
		Name = "Equip Delay",
		Description = "Seconds between equip checks",
		Range = {3, 60},
		Increment = 1,
		CurrentValue = 6,
		Suffix = "s",
		Flag = "SH_EquipDelay",
		Callback = function(value)
			state.equipDelay = value
		end,
	})
	local raritySellDropdown = tabs.Shop:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Animals below this rarity can be sold by Auto Sell",
		Options = table.clone(RarityOrder),
		CurrentOption = RarityOrder[1],
		Flag = "SH_MinRaritySell",
		Callback = function(option)
			if type(option) == "string" then
				state.minRaritySell = option
			end
		end,
	})
	state.minRaritySell = raritySellDropdown.State() or RarityOrder[1]
	tabs.Shop:CreateButton({
		Name = "Sell All Animals",
		Description = "Sells every sellable animal in the backpack",
		Interact = "Sell All",
		Callback = function()
			Gui:ConfirmationAction({
				Title = "Sell All Animals",
				Message = "Sell every sellable animal in your backpack?",
				ConfirmText = "Sell",
				CancelText = "Cancel",
				OnConfirm = function()
					send("EggAction", "SellAll")
				end,
			})
		end,
	})

	local _, _, _, goalController = tabs.Progress:CreateParagraph({
		Title = "Next Goal",
		Content = "No data",
	})
	tabs.Progress:CreateSection({Name = "Auto Progress", Description = "Follows the earn, spend, equip chain"})
	addToggle(tabs.Progress, "AutoProgress", {
		Name = "Auto Progress",
		Description = "Enables shooting, animal equip, gun buy, gun equip and AFK upgrade together",
		CurrentValue = false,
		Callback = function(on)
			for _, key in ipairs(GameData.PriorityChain) do
				local object = toggles[key]
				if object then
					object.Set(on)
				end
			end
		end,
	})
	addToggle(tabs.Progress, "LuckySnipe", {
		Name = "Lucky Snipe",
		Description = "Uses owned Lucky Snipes on shots, sends the game switch",
		CurrentValue = LocalPlayer:GetAttribute(GameData.LuckySnipe.OffAttribute) ~= true,
		Callback = function(on)
			send("LuckySnipeSwitch", on)
		end,
	})

	tabs.Teleport:CreateSection({Name = "Movement", Description = "All movement uses one engine"})
	local methodDropdown = tabs.Teleport:CreateDropdown({
		Name = "Movement Method",
		Description = "Teleport is instant, Tween glides, Click To Move walks",
		Options = {"Teleport", "Tween", "Click To Move"},
		CurrentOption = "Teleport",
		Flag = "SH_MovementMethod",
		Callback = function(option)
			if type(option) == "string" then
				state.movementMethod = option
			end
		end,
	})
	state.movementMethod = methodDropdown.State() or "Teleport"
	local targetDropdown = tabs.Teleport:CreateDropdown({
		Name = "Teleport Target",
		Description = "Verified tagged locations in the world",
		Options = {"None"},
		CurrentOption = "None",
		Callback = function(option)
			if type(option) == "string" then
				state.selectedTarget = option
			end
		end,
	})
	local function refreshTargets()
		table.clear(targets)
		local names = {}
		local function add(prefix, tag)
			local index = 0
			for _, instance in ipairs(CollectionService:GetTagged(tag)) do
				if positionOf(instance) then
					index = index + 1
					local name = prefix .. " " .. index
					targets[name] = instance
					table.insert(names, name)
				end
			end
		end
		add("Gun Shop Pad", GameData.Tags.GunShopPad)
		add("Egg Area", GameData.Tags.EggArea)
		if #names == 0 then
			names = {"None"}
		end
		targetDropdown:Refresh(names, true)
		state.selectedTarget = targetDropdown.State()
	end
	refreshTargets()
	tabs.Teleport:CreateButton({
		Name = "Refresh Targets",
		Description = "Rebuilds the target list from the world",
		Interact = "Refresh",
		Callback = refreshTargets,
	})
	addToggle(tabs.Teleport, "ClickDestination", {
		Name = "Click Destination",
		Description = "The next click or tap sets a destination, ignores UI clicks",
		CurrentValue = false,
		Callback = function(on)
			state.clickDestination = on
			if not on then
				removeJobs("ManualClick")
				setMarker(nil)
			end
		end,
	})
	addToggle(tabs.Teleport, "ShowMarker", {
		Name = "Show Destination Marker",
		Description = "Shows a marker at the click destination",
		CurrentValue = true,
		Callback = function(on)
			state.showMarker = on
			if not on then
				setMarker(nil)
			end
		end,
	})
	addToggle(tabs.Teleport, "UsePathfinding", {
		Name = "Use Pathfinding",
		Description = "Walking follows computed waypoints, only for Click To Move",
		CurrentValue = false,
		Callback = function(on)
			state.usePathfinding = on
		end,
	})
	tabs.Teleport:CreateSlider({
		Name = "Tween Speed",
		Description = "Studs per second for Tween",
		Range = {10, 300},
		Increment = 5,
		CurrentValue = 60,
		Suffix = " studs/s",
		Flag = "SH_TweenSpeed",
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})
	tabs.Teleport:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance that counts as arrived",
		Range = {2, 20},
		Increment = 1,
		CurrentValue = 4,
		Suffix = " studs",
		Flag = "SH_ArrivalDistance",
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})
	tabs.Teleport:CreateSlider({
		Name = "Move Timeout",
		Description = "Seconds before a movement gives up",
		Range = {2, 30},
		Increment = 1,
		CurrentValue = 8,
		Suffix = "s",
		Flag = "SH_MoveTimeout",
		Callback = function(value)
			state.moveTimeout = value
		end,
	})
	tabs.Teleport:CreateButton({
		Name = "Move To Selected",
		Description = "Moves to the selected target with the selected method",
		Interact = "Move",
		Callback = function()
			local instance = targets[state.selectedTarget]
			local position = positionOf(instance)
			if not position then
				notifyOnce("notarget", "Teleport", "No valid target selected")
				return
			end
			submitJob("MoveToSelected", Priority.MoveToSelected, state.selectedTarget, function(context)
				local destination = position + Vector3.new(0, 3, 0)
				setMarker(destination)
				moveTo(destination, {isCancelled = context.cancelled})
				setMarker(nil)
			end)
		end,
	})
	tabs.Teleport:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels manual click and manual target movement",
		Interact = "Cancel",
		Callback = function()
			removeJobs("ManualClick")
			removeJobs("MoveToSelected")
			setMarker(nil)
		end,
	})

	track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not state.clickDestination or gameProcessed then
			return
		end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isMouse and not isTouch then
			return
		end
		local camera = Workspace.CurrentCamera
		local character, humanoid, rootPart = getCharacter()
		if not camera or not character then
			return
		end
		local ray
		if isMouse then
			local location = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(location.X, location.Y)
		else
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 5 or result.Position.Magnitude > 100000 then
			if os.clock() - lastInvalidClick > 4 then
				lastInvalidClick = os.clock()
				Gui:Notify({Title = "Click Destination", Content = "No valid destination", Duration = 2})
			end
			return
		end
		local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		submitJob("ManualClick", Priority.ManualClick, "click", function(context)
			setMarker(destination)
			moveTo(destination, {isCancelled = context.cancelled})
			setMarker(nil)
		end)
	end))

	tabs.Utils:CreateSection({Name = "Utilities", Description = "Safety and helpers"})
	addToggle(tabs.Utils, "AntiAfk", {
		Name = "Anti AFK",
		Description = "Prevents the idle kick using VirtualUser when available",
		CurrentValue = false,
		Callback = function(on)
			if idleConn then
				idleConn:Disconnect()
				idleConn = nil
			end
			if not on then
				return
			end
			local okService, virtualUser = pcall(function()
				return game:GetService("VirtualUser")
			end)
			if not okService or typeof(virtualUser) ~= "Instance" then
				notifyOnce("novirtualuser", "Anti AFK", "VirtualUser is unavailable")
				return
			end
			idleConn = LocalPlayer.Idled:Connect(function()
				pcall(function()
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end)
		end,
	})
	addToggle(tabs.Utils, "WalkSpeed", {
		Name = "Custom Walk Speed",
		Description = "Applies the walk speed slider through the character controller",
		CurrentValue = false,
		Callback = function(on)
			controller.registrations.WalkSpeed = on and state.walkSpeed or nil
			applyCharacter()
		end,
	})
	tabs.Utils:CreateSlider({
		Name = "Walk Speed",
		Description = "Desired walk speed",
		Range = {16, 60},
		Increment = 1,
		CurrentValue = 16,
		Flag = "SH_WalkSpeed",
		Callback = function(value)
			state.walkSpeed = value
			if controller.registrations.WalkSpeed then
				controller.registrations.WalkSpeed = value
			end
		end,
	})
	local codeValue = ""
	tabs.Utils:CreateInput({
		Name = "Redeem Code",
		Description = "Type a code, then press Redeem",
		PlaceholderText = "Enter code",
		CurrentValue = "",
		Callback = function(text)
			codeValue = tostring(text)
		end,
	})
	local redeeming = false
	tabs.Utils:CreateButton({
		Name = "Redeem",
		Description = "Sends the typed code to the game",
		Interact = "Redeem",
		Callback = function()
			if redeeming or codeValue == "" then
				return
			end
			redeeming = true
			task.spawn(function()
				local ok, result = send("RedeemCode", codeValue)
				if ok then
					Gui:Notify({Title = "Redeem Code", Content = "Code sent: " .. shownValue(result), Duration = 3})
				end
				task.wait(1)
				redeeming = false
			end)
		end,
	})

	tabs.Experimental:CreateSection({Name = "Experimental", Description = "May desync or be rejected by the server"})
	addToggle(tabs.Experimental, "AutoAfkUpgrade", {
		Name = "Auto AFK Upgrade",
		Description = "Experimental: fires the upgrade when affordable, the server may require the station",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoAfkUpgrade", on, function()
				return rateInterval("AfkUpgrade", state.afkDelay)
			end, afkUpgradeTick)
		end,
	})
	addToggle(tabs.Experimental, "AutoAfkBoost", {
		Name = "Auto AFK Boost",
		Description = "Experimental: fires the boost while training at an AFK station",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoAfkBoost", on, function()
				return rateInterval("AfkBoost", GameData.AfkStation.Boost.Cooldown)
			end, afkBoostTick)
		end,
	})
	tabs.Experimental:CreateSlider({
		Name = "AFK Delay",
		Description = "Seconds between AFK upgrade checks",
		Range = {2.5, 30},
		Increment = 0.5,
		CurrentValue = 3,
		Suffix = "s",
		Flag = "SH_AfkDelay",
		Callback = function(value)
			state.afkDelay = value
		end,
	})
	addToggle(tabs.Experimental, "AutoSellPets", {
		Name = "Auto Sell Animals",
		Description = "Experimental: sells unequipped animals below Minimum Rarity, one per tick",
		CurrentValue = false,
		Callback = function(on)
			setLoop("AutoSellPets", on, function()
				return rateInterval("EggAction", state.sellDelay)
			end, sellPetsTick)
		end,
	})
	tabs.Experimental:CreateSlider({
		Name = "Sell Delay",
		Description = "Seconds between sells",
		Range = {1, 30},
		Increment = 1,
		CurrentValue = 2,
		Suffix = "s",
		Flag = "SH_SellDelay",
		Callback = function(value)
			state.sellDelay = value
		end,
	})
	addToggle(tabs.Experimental, "AutoPlaceAnimals", {
		Name = "Auto Place Animals",
		Description = "Unverified: placement validity is not defined in the files",
		CurrentValue = false,
		Callback = function(on)
			if on then
				send("PlacePetAuto", Vector3.new(0, 0, 0))
			end
		end,
	})
	tabs.Experimental:CreateButton({
		Name = "Leave AFK Station",
		Description = "Leaves the AFK station",
		Interact = "Leave",
		Callback = function()
			send("AfkLeave")
		end,
	})

	local function startCoreLoops()
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerTick)
		setLoop("CharacterController", true, function()
			return 0.25
		end, applyCharacter)
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, function()
			if statsDirty then
				statsDirty = false
				rebuildStatistics()
			end
		end)
		setLoop("ProgressRefresh", true, function()
			return 1
		end, function()
			goalController:SetContent(nextGoalText())
			stageController:SetContent(stageStatusText())
		end)
	end

	tabs.Utils:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns every automation off and clears queued movement",
		Interact = "Stop",
		Callback = function()
			for _, object in pairs(toggles) do
				pcall(object.Set, false)
			end
			for name in pairs(generation) do
				generation[name] = generation[name] + 1
			end
			table.clear(scheduler.queue)
			if scheduler.current then
				scheduler.current.cancelled = true
			end
			table.clear(controller.registrations)
			applyCharacter()
			setMarker(nil)
			startCoreLoops()
		end,
	})

	track(LocalPlayer.AttributeChanged:Connect(markDirty))
	track(LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))
	track(LocalPlayer.ChildRemoved:Connect(function(child)
		if child == currentLeaderstats then
			bindLeaderstats(nil)
		end
	end))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			bindLeaderstats(folder)
		end
	end)

	startCoreLoops()

	do
		local summary = string.format("Remotes found: %d, missing: %d", foundCount, #missingNames)
		if #missingNames > 0 then
			summary = summary .. " (" .. table.concat(missingNames, ", ", 1, math.min(3, #missingNames)) .. ")"
		end
		Gui:Notify({Title = "Startup Check", Content = summary, Duration = 4})
	end

	local function unload()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		clearStatConnections()
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		table.clear(controller.registrations)
		applyCharacter()
		table.clear(scheduler.queue)
		scheduler.current = nil
		releaseMovement()
		if marker then
			marker:Destroy()
			marker = nil
		end
		table.clear(herds)
	end

	return {Tabs = tabs, Unload = unload}
end

return Framework