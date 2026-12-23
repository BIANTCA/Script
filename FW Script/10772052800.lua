local Framework = {}

local ActionDelay = 1
local PostMoveDelay = 1
local InvokeTimeout = 5
local JobTimeout = 60
local StallTimeout = 8
local BlacklistTime = 30
local MaxStepAttempts = 2

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local Handle = {Tabs = {}, Tab = nil}
	local cleanupList = {}
	local connections = {}
	local generation = {}
	local unloaded = false

	local function onCleanup(restoreFunction)
		table.insert(cleanupList, restoreFunction)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	function Handle.Unload()
		if unloaded then
			return
		end
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for index = #cleanupList, 1, -1 do
			pcall(cleanupList[index])
		end
		table.clear(cleanupList)
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
	end

	local guardKey = "LifeForLootFramework"
	local guardStore = _G
	pcall(function()
		if typeof(getgenv) == "function" then
			guardStore = getgenv()
		end
	end)
	local previousInstance = guardStore[guardKey]
	if type(previousInstance) == "function" then
		pcall(previousInstance)
	end
	guardStore[guardKey] = function()
		Handle.Unload()
	end
	onCleanup(function()
		if guardStore[guardKey] ~= nil then
			guardStore[guardKey] = nil
		end
	end)

	local FarmState = {
		Flags = {
			AutoProgress = false,
			AutoTutorial = false,
			AutoTrain = false,
			AutoLift = false,
			AutoSell = false,
			AutoBuyDumbbell = false,
			AutoUpgrade = false,
			AutoHatch = false,
			AutoEquipBest = false,
			AutoClaimBoost = false,
			AutoClaimOffline = false,
			ClickDestination = false,
			ShowDestinationMarker = true,
			UsePathfinding = false,
		},
		Selections = {
			LiftZone = "Best Zone",
			UpgradeTarget = "Auto",
			EggTarget = "Auto",
			HatchAmount = "1",
			MovementMethod = "Teleport",
			MinimumRarity = "Common",
			TeleportTarget = "Base",
			MoveTarget = "Seller",
		},
		Numbers = {
			TweenSpeedMultiplier = 1,
			ArrivalDistance = 4,
			MoveTimeout = 20,
		},
		AnimSkip = {
			Hatch = false,
			StrengthPopup = false,
		},
		Status = {
			Farm = "No data",
			Progress = "No data",
			Animation = "No data",
			NextGoal = "No data",
		},
		CurrentAction = "Idle",
	}

	local AutomationFlagNames = {
		"AutoProgress", "AutoTutorial", "AutoTrain", "AutoLift", "AutoSell", "AutoBuyDumbbell", "AutoUpgrade",
		"AutoHatch", "AutoEquipBest", "AutoClaimBoost", "AutoClaimOffline", "ClickDestination",
	}

	local GameData = {}

	GameData.Meta = {
		GameName = "Life For Loot",
		PlaceId = 123120293310821,
		GameId = 10772052800,
		KnitServicesPath = {"ReplicatedStorage", "Packages", "_Index", "acecateer_knit@1.7.2", "knit", "Services"},
	}

	GameData.Inferred = {
		BoostOfferFourthArgument = "color index of the boost circle",
	}

	GameData.BalanceMath = {}
	function GameData.BalanceMath.RoundToSignificant(value, digits)
		if value == 0 or value ~= value or value == math.huge or value == -math.huge then
			return value
		end
		local absolute = math.abs(value)
		local exponent = math.floor(math.log10(absolute))
		if 10 ^ (exponent + 1) <= absolute then
			exponent = exponent + 1
		elseif absolute < 10 ^ exponent then
			exponent = exponent - 1
		end
		local scale = 10 ^ (exponent - digits + 1)
		local rounded = math.floor(absolute / scale + 0.5) * scale
		if value < 0 then
			return -rounded
		end
		return rounded
	end
	function GameData.BalanceMath.RoundBalance(value)
		return GameData.BalanceMath.RoundToSignificant(value, 2)
	end

	GameData.World = {
		FolderNames = {"World_1", "World_2", "World_3"},
		CurrentAttribute = "CurrentWorld",
		HighestVisitedAttribute = "HighestVisitedWorld",
		PortalsFolderName = "Portals",
		PortalModelName = "World_Portal",
		PortalOpenDistance = 8,
		PortalCloseDistance = 13,
		PortalServerDistance = 16,
		EnvironmentFolderName = "Enviroment",
		BoundsFolderName = "Bounds",
		ZonesFolderName = "Zones",
		ZoneModelNameFormat = "Zone_%02d",
		ItemPadName = "ItemPad",
		StandPointName = "StandPoint",
		BoundsName = "Bounds",
		ZoneItemName = "Item",
		BaseFolderName = "Base",
		BaseSpawnName = "BaseSpawn",
		DumbbellShopName = "DumbbellShop",
		UpgradesShopName = "UpgradesShop",
		SellerName = "Seller",
		ShopKeepersFolderName = "ShopKeepers",
		ShopNotifName = "Notif",
		PromptMaxDistance = 10,
		LiftPromptHeight = 3.5,
		LiftPromptHeightShareByModel = {
			House = 0.25, Apartment_Block = 0.2, Yacht = 0.33, BelAZ = 0.25, ["Frozen Mammoth"] = 0.28,
			Snowcat = 0.27, ["Polar Station"] = 0.22, Icebreaker = 0.28, ["Polar Lighthouse"] = 0.23,
			["Ice Castle"] = 0.2, ["Smelting Furnace"] = 0.32, ["Dino Fossil"] = 0.3, ["Lava Tanker"] = 0.32,
			["Volcano Observatory"] = 0.25, ["Steam Locomotive"] = 0.27, ["Geothermal Plant"] = 0.28,
			["Fire Temple"] = 0.2, ["Sleeping Dragon"] = 0.26, Volcano = 0.13,
		},
		InteractionMaxDistance = 16,
		ShopCloseDistance = 20,
		ShopPromptHeight = 3,
		ShopPromptDepth = -3,
		ItemInfoTemplateName = "ItemGUI",
		ItemInfoHeightOffset = 1.5,
		ItemInfoHeightShareByModel = {
			Kiosk = 0.85, Van = 0.9, House = 0.55, School_Bus = 0.8, Yacht = 0.57, Apartment_Block = 0.5,
			BelAZ = 0.5, Airplane = 0.75, ["Frozen Mammoth"] = 0.74, Snowcat = 0.68, ["Polar Station"] = 0.56,
			Icebreaker = 0.6, ["Polar Lighthouse"] = 0.45, ["Ice Castle"] = 0.52, ["Smelting Furnace"] = 0.9,
			["Dino Fossil"] = 0.82, ["Lava Tanker"] = 0.88, ["Volcano Observatory"] = 0.72,
			["Steam Locomotive"] = 0.75, ["Geothermal Plant"] = 0.8, ["Fire Temple"] = 0.58,
			["Sleeping Dragon"] = 0.71, Volcano = 0.42,
		},
		ItemInfoShowDistance = 100,
		ItemInfoStyle = "Billboard",
		ItemInfoStyleAttribute = "ItemInfoStyle",
		ItemSignSideGap = 5,
		ItemSignBoardSize = Vector3.new(6, 3.6, 0.4),
		ItemSignBoardHeight = 2.4,
		TeleportFadeSeconds = 0.3,
		ZoneBannerSeconds = 2.5,
	}
	function GameData.World.GetCurrent(player)
		local value = player:GetAttribute(GameData.World.CurrentAttribute)
		if typeof(value) ~= "number" or not GameData.World.FolderNames[value] then
			return 1
		end
		return value
	end
	function GameData.World.GetHighestVisited(player)
		local value = player:GetAttribute(GameData.World.HighestVisitedAttribute)
		if typeof(value) ~= "number" or not GameData.World.FolderNames[value] then
			return 1
		end
		return value
	end
	function GameData.World.FindChild(worldIndex, childName)
		local folder = Workspace:FindFirstChild(GameData.World.FolderNames[worldIndex])
		if folder then
			return folder:FindFirstChild(childName)
		end
		return nil
	end
	function GameData.World.GetZoneModelName(zoneLocalId)
		return string.format(GameData.World.ZoneModelNameFormat, zoneLocalId)
	end
	function GameData.World.GetFlatDistanceToPart(part, position)
		local localPoint = part.CFrame:PointToObjectSpace(position)
		local half = part.Size / 2
		local clamped = Vector3.new(
			math.clamp(localPoint.X, -half.X, half.X),
			localPoint.Y,
			math.clamp(localPoint.Z, -half.Z, half.Z)
		)
		local nearest = part.CFrame:PointToWorldSpace(clamped)
		return Vector2.new(position.X - nearest.X, position.Z - nearest.Z).Magnitude
	end

	GameData.Zones = {
		FirstZoneId = 1,
		FirstWorldCount = 15,
		SecondWorldLast = 26,
		NewZoneNotification = "You can now lift the %s in Zone %d!",
		WorldUnlockStrengthOverride = {[2] = 18000000000, [3] = 3.8e16},
		Catalog = {
			{Name = "Rock", ModelName = "Rock"},
			{Name = "Log", ModelName = "Log"},
			{Name = "Kettlebell", ModelName = "Kettlebell"},
			{Name = "Armchair", ModelName = "Armchair"},
			{Name = "Fridge", ModelName = "Refrigerator"},
			{Name = "Fountain", ModelName = "Fountain"},
			{Name = "Kiosk", ModelName = "Kiosk"},
			{Name = "Car", ModelName = "Car"},
			{Name = "Van", ModelName = "Van"},
			{Name = "House", ModelName = "House"},
			{Name = "School Bus", ModelName = "School_Bus"},
			{Name = "Mining Truck", ModelName = "BelAZ"},
			{Name = "Yacht", ModelName = "Yacht"},
			{Name = "Skyscraper", ModelName = "Apartment_Block"},
			{Name = "Airplane", ModelName = "Airplane", GripPoint = Vector3.new(-18.6, 6.2, -8)},
			{Name = "Ice Block", ModelName = "Ice Block"},
			{Name = "Snowman", ModelName = "Snowman"},
			{Name = "Snowmobile", ModelName = "Snowmobile"},
			{Name = "Cargo Sled", ModelName = "Cargo Sled"},
			{Name = "Igloo", ModelName = "Igloo"},
			{Name = "Frozen Mammoth", ModelName = "Frozen Mammoth"},
			{Name = "Snowcat", ModelName = "Snowcat"},
			{Name = "Polar Station", ModelName = "Polar Station"},
			{Name = "Icebreaker", ModelName = "Icebreaker"},
			{Name = "Polar Lighthouse", ModelName = "Polar Lighthouse"},
			{Name = "Ice Castle", ModelName = "Ice Castle"},
			{Name = "Lava Boulder", ModelName = "Lava Boulder"},
			{Name = "Mine Cart", ModelName = "Mine Cart"},
			{Name = "Smelting Furnace", ModelName = "Smelting Furnace"},
			{Name = "Dino Fossil", ModelName = "Dino Fossil", GripPoint = Vector3.new(-8.2, 9.5, 0)},
			{Name = "Lava Tanker", ModelName = "Lava Tanker"},
			{Name = "Volcano Observatory", ModelName = "Volcano Observatory"},
			{Name = "Steam Locomotive", ModelName = "Steam Locomotive"},
			{Name = "Geothermal Plant", ModelName = "Geothermal Plant"},
			{Name = "Fire Temple", ModelName = "Fire Temple"},
			{Name = "Sleeping Dragon", ModelName = "Sleeping Dragon"},
			{Name = "Volcano", ModelName = "Volcano"},
		},
		List = {},
		WorldRange = {},
	}
	function GameData.Zones.GetRecommendedStrength(zoneId)
		local round = GameData.BalanceMath.RoundBalance
		local zones = GameData.Zones
		if zoneId == 1 then
			return 20
		elseif zoneId == 2 then
			return 100
		elseif zoneId > zones.SecondWorldLast then
			return round(4 ^ (zoneId - zones.SecondWorldLast - 1) * 4.6e16)
		elseif zoneId > zones.FirstWorldCount then
			return round(4 ^ (zoneId - zones.FirstWorldCount - 1) * 22000000000)
		end
		return round(4 ^ (zoneId - 1) * 40)
	end
	do
		local zones = GameData.Zones
		local round = GameData.BalanceMath.RoundBalance
		for zoneId, entry in ipairs(zones.Catalog) do
			local recommended = zones.GetRecommendedStrength(zoneId)
			local worldIndex = 3
			local localId = zoneId - zones.SecondWorldLast
			if zoneId <= zones.FirstWorldCount then
				worldIndex = 1
				localId = zoneId
			elseif zoneId <= zones.SecondWorldLast then
				worldIndex = 2
				localId = zoneId - zones.FirstWorldCount
			end
			zones.List[zoneId] = {
				Id = zoneId,
				WorldIndex = worldIndex,
				LocalId = localId,
				Name = entry.Name,
				ItemModelName = entry.ModelName,
				RecommendedStrength = recommended,
				ManualLiftFrom = round(recommended * 70 / 100),
				AutoLiftFrom = round(recommended * 1.1),
				MyZoneFrom = round(recommended * 1),
				BaseLuck = 5 ^ (zoneId - 1) * 1,
				BaseLootValue = round(10 ^ (zoneId - 1) * 10),
				GripPoint = entry.GripPoint,
			}
		end
		zones.Count = #zones.List
		for _, zone in ipairs(zones.List) do
			local range = zones.WorldRange[zone.WorldIndex]
			if range then
				range.Last = zone.Id
			else
				zones.WorldRange[zone.WorldIndex] = {First = zone.Id, Last = zone.Id}
			end
		end
	end
	function GameData.Zones.Get(zoneId)
		return GameData.Zones.List[zoneId]
	end
	function GameData.Zones.InWorld(zoneId, worldIndex)
		local zone = GameData.Zones.List[zoneId]
		return zone ~= nil and zone.WorldIndex == worldIndex
	end
	function GameData.Zones.GetWorldFirstZoneId(worldIndex)
		return GameData.Zones.WorldRange[worldIndex].First
	end
	function GameData.Zones.GetWorldUnlockStrength(worldIndex)
		local zones = GameData.Zones
		local range = zones.WorldRange[worldIndex]
		local previous = range and zones.List[range.First - 1] or nil
		local override = zones.WorldUnlockStrengthOverride[worldIndex]
		if override then
			return override
		end
		if previous then
			return previous.MyZoneFrom
		end
		return nil
	end
	function GameData.Zones.GetHighestManualZoneId(strength)
		local zones = GameData.Zones
		local result = zones.FirstZoneId
		for _, zone in ipairs(zones.List) do
			if zone.ManualLiftFrom <= strength then
				result = zone.Id
			end
		end
		return result
	end
	function GameData.Zones.GetMyZoneId(strength, worldIndex)
		local zones = GameData.Zones
		local result = zones.FirstZoneId
		for _, zone in ipairs(zones.List) do
			if zone.MyZoneFrom <= strength then
				result = zone.Id
			end
		end
		local range = worldIndex and zones.WorldRange[worldIndex] or nil
		if not range then
			return result
		end
		return math.clamp(result, range.First, range.Last)
	end

	GameData.Rarities = {
		RarityOrder = {
			"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Celestial", "Cosmic",
			"Eternal", "Secret", "Genesis", "Anomalous", "Paradox", "Absolute", "Ashborn", "Magmaforged",
			"Cataclysmic", "Dustbound", "Mirage", "Sunforged", "Smoldering", "Emberlit", "Blazing",
			"Searing", "Infernal", "Pyroclastic", "Phoenixborn", "Dragonfire", "Ignis", "Worldflame",
		},
		Animation = {
			Mythic = "HueCycle", Divine = "Alternating", Celestial = "Alternating", Cosmic = "VerticalShift",
			Eternal = "HorizontalShift", Secret = "Alternating", Genesis = "Rotation", Anomalous = "Rotation",
			Paradox = "Rotation", Absolute = "Rotation", Ashborn = "Rotation", Magmaforged = "Rotation",
			Cataclysmic = "Rotation", Dustbound = "Rotation", Mirage = "Rotation", Sunforged = "Rotation",
			Smoldering = "Rotation", Emberlit = "Rotation", Blazing = "Rotation", Searing = "Rotation",
			Infernal = "Rotation", Pyroclastic = "Rotation", Phoenixborn = "Rotation", Dragonfire = "Rotation",
			Ignis = "Rotation", Worldflame = "Rotation",
		},
		Position = {},
	}
	for position, rarityName in ipairs(GameData.Rarities.RarityOrder) do
		GameData.Rarities.Position[rarityName] = position
	end

	GameData.Dumbbells = {
		StarterId = 1,
		Catalog = {
			{Name = "Dumbbell", ModelName = "Dumbbell_01", Rarity = "Common"},
			{Name = "Blue Steel", ModelName = "Dumbbell_02", Rarity = "Common"},
			{Name = "Violet", ModelName = "Dumbbell_03", Rarity = "Uncommon"},
			{Name = "Crimson", ModelName = "Dumbbell_04", Rarity = "Uncommon"},
			{Name = "Rainbow", ModelName = "Dumbbell_05", Rarity = "Uncommon"},
			{Name = "Obsidian", ModelName = "Dumbbell_06", Rarity = "Rare"},
			{Name = "Arctic", ModelName = "Dumbbell_07", Rarity = "Rare"},
			{Name = "Quartz", ModelName = "Dumbbell_08", Rarity = "Rare"},
			{Name = "Toxic", ModelName = "Dumbbell_09", Rarity = "Rare"},
			{Name = "Venom Spikes", ModelName = "Dumbbell_11", Rarity = "Epic"},
			{Name = "Black Ice", ModelName = "Dumbbell_12", Rarity = "Epic"},
			{Name = "Plasma", ModelName = "Dumbbell_13", Rarity = "Epic"},
			{Name = "Demon", ModelName = "Dumbbell_14", Rarity = "Epic"},
			{Name = "Divine", ModelName = "Dumbbell_15", Rarity = "Legendary"},
			{Name = "Blackout", ModelName = "Dumbbell_16", Rarity = "Legendary"},
			{Name = "Hazard", ModelName = "Dumbbell_17", Rarity = "Legendary"},
			{Name = "Glacier", ModelName = "Dumbbell_18", Rarity = "Legendary"},
			{Name = "Worldtree", ModelName = "Dumbbell_19", Rarity = "Legendary"},
			{Name = "Snowball", ModelName = "Dumbbell_19 Snowball", Rarity = "Mythic"},
			{Name = "Frost", ModelName = "Dumbbell_20 Frost", Rarity = "Mythic"},
			{Name = "Icicle", ModelName = "Dumbbell_21 Icicle", Rarity = "Divine"},
			{Name = "Permafrost", ModelName = "Dumbbell_22 Permafrost", Rarity = "Divine"},
			{Name = "Penguin", ModelName = "Dumbbell_23 Penguin", Rarity = "Celestial"},
			{Name = "Polar Bear", ModelName = "Dumbbell_24 Polar Bear", Rarity = "Celestial"},
			{Name = "Snowflake", ModelName = "Dumbbell_25 Snowflake", Rarity = "Cosmic"},
			{Name = "Aurora", ModelName = "Dumbbell_26 Aurora", Rarity = "Cosmic"},
			{Name = "Blizzard", ModelName = "Dumbbell_27 Blizzard", Rarity = "Eternal"},
			{Name = "Mammoth Tusk", ModelName = "Dumbbell_28 Mammoth Tusk", Rarity = "Eternal"},
			{Name = "Crystal Ice", ModelName = "Dumbbell_29 Crystal Ice", Rarity = "Secret"},
			{Name = "Yeti", ModelName = "Dumbbell_30 Yeti", Rarity = "Secret"},
			{Name = "North Star", ModelName = "Dumbbell_31 North Star", Rarity = "Genesis"},
			{Name = "Absolute Zero", ModelName = "Dumbbell_32 Absolute Zero", Rarity = "Genesis"},
		},
		VolcanoCatalog = {
			{Name = "Pumice", Rarity = "Anomalous"},
			{Name = "Ember", Rarity = "Anomalous"},
			{Name = "Basalt", Rarity = "Paradox"},
			{Name = "Lava Rock", Rarity = "Paradox"},
			{Name = "Salamander", Rarity = "Absolute"},
			{Name = "Magma", Rarity = "Absolute"},
			{Name = "Fire Opal", Rarity = "Ashborn"},
			{Name = "Lava Golem", Rarity = "Ashborn"},
			{Name = "Eruption", Rarity = "Magmaforged"},
			{Name = "Phoenix", Rarity = "Magmaforged"},
			{Name = "Dragon Egg", Rarity = "Cataclysmic"},
			{Name = "Blue Flame", Rarity = "Cataclysmic"},
			{Name = "Dragon", Rarity = "Sunforged"},
			{Name = "Molten Core", Rarity = "Sunforged"},
		},
		List = {},
	}
	do
		local dumbbells = GameData.Dumbbells
		local round = GameData.BalanceMath.RoundBalance
		local base = #dumbbells.Catalog
		local combined = {}
		for _, entry in ipairs(dumbbells.Catalog) do
			table.insert(combined, entry)
		end
		for _, entry in ipairs(dumbbells.VolcanoCatalog) do
			table.insert(combined, {
				Name = entry.Name,
				ModelName = string.format("Dumbbell_%02d %s", #combined + 1, entry.Name),
				Rarity = entry.Rarity,
			})
		end
		for dumbbellId, entry in ipairs(combined) do
			local isVolcano = dumbbellId > base
			local anchorId = isVolcano and base or 18
			local offset = dumbbellId - anchorId
			local anchor = dumbbells.List[anchorId]
			local priceGrowth = isVolcano and 7.8 or 7.5
			local worldIndex = 1
			if isVolcano then
				worldIndex = 3
			elseif offset > 0 then
				worldIndex = 2
			end
			local strengthPerRep
			if offset > 0 then
				strengthPerRep = round(anchor.StrengthPerRep * 2.5 ^ offset)
			else
				strengthPerRep = round(2.4 ^ (dumbbellId - 1))
			end
			local price
			if offset > 0 then
				price = round(anchor.Price * priceGrowth ^ offset)
			elseif dumbbellId == 1 then
				price = 0
			elseif dumbbellId == 2 then
				price = 50
			else
				price = round(8 ^ (dumbbellId - 2) * 150)
			end
			dumbbells.List[dumbbellId] = {
				WorldIndex = worldIndex,
				Id = dumbbellId,
				Name = entry.Name,
				ModelName = entry.ModelName,
				Rarity = entry.Rarity,
				StrengthPerRep = strengthPerRep,
				Price = price,
			}
		end
		dumbbells.Count = #dumbbells.List
	end
	function GameData.Dumbbells.Get(dumbbellId)
		return GameData.Dumbbells.List[dumbbellId]
	end
	function GameData.Dumbbells.GetNext(currentId, worldIndex)
		local nextEntry = GameData.Dumbbells.List[currentId + 1]
		if nextEntry and nextEntry.WorldIndex <= worldIndex then
			return nextEntry
		end
		return nil
	end

	GameData.Upgrades = {
		Order = {"Luck", "SellPrice", "TrainingSpeed", "WalkSpeed"},
		Luck = {
			DisplayName = "Luck", MaxLevel = 300, StartCost = 600, CostGrowth = 1.5, FirstLevelCost = 200,
			MultiplierPerLevel = 1.055, ProbabilityShiftPerLevel = 0.0015, MinBasicProbability = 0.0015,
		},
		SellPrice = {
			DisplayName = "Sell Price", MaxLevel = 300, StartCost = 1300, CostGrowth = 1.5, MultiplierPerLevel = 1.03,
		},
		TrainingSpeed = {
			DisplayName = "Training Speed", MaxLevel = 30, StartCost = 5000, CostGrowth = 13,
			RepFrequencyBonusPerLevel = 0.17,
		},
		WalkSpeed = {
			DisplayName = "Walk Speed", MaxLevel = 5, BaseSpeed = 26, SpeedPerLevel = 4, CostZoneEveryZones = 3,
			CostZoneValueMultiplier = 80,
		},
	}
	function GameData.Upgrades.IsUpgradeId(upgradeId)
		return upgradeId == "Luck" or upgradeId == "SellPrice" or upgradeId == "TrainingSpeed" or upgradeId == "WalkSpeed"
	end
	function GameData.Upgrades.GetDisplayName(upgradeId)
		return GameData.Upgrades[upgradeId].DisplayName
	end
	function GameData.Upgrades.GetMaxLevel(upgradeId)
		return GameData.Upgrades[upgradeId].MaxLevel
	end
	function GameData.Upgrades.GetCost(upgradeId, level)
		local upgrades = GameData.Upgrades
		local definition = upgrades[upgradeId]
		if not definition or level < 1 or level > definition.MaxLevel or level % 1 ~= 0 then
			return nil
		end
		if upgradeId == "WalkSpeed" then
			local zone = GameData.Zones.Get(level * definition.CostZoneEveryZones)
			if zone then
				return GameData.BalanceMath.RoundBalance(zone.BaseLootValue * definition.CostZoneValueMultiplier)
			end
			return nil
		end
		if level == 1 and definition.FirstLevelCost then
			return definition.FirstLevelCost
		end
		return GameData.BalanceMath.RoundBalance(definition.StartCost * definition.CostGrowth ^ (level - 1))
	end
	function GameData.Upgrades.GetLuckMultiplier(level)
		return GameData.Upgrades.Luck.MultiplierPerLevel ^ level
	end
	function GameData.Upgrades.GetEffectiveLuckLevel(multiplier)
		return math.log(multiplier) / math.log(GameData.Upgrades.Luck.MultiplierPerLevel)
	end
	function GameData.Upgrades.GetSellPriceMultiplier(level)
		return GameData.Upgrades.SellPrice.MultiplierPerLevel ^ level
	end
	function GameData.Upgrades.GetRepFrequencyMultiplier(level)
		return 1 + GameData.Upgrades.TrainingSpeed.RepFrequencyBonusPerLevel * level
	end
	function GameData.Upgrades.GetWalkSpeed(level)
		return GameData.Upgrades.WalkSpeed.BaseSpeed + GameData.Upgrades.WalkSpeed.SpeedPerLevel * level
	end

	GameData.Lift = {
		ZoneAttribute = "LiftZoneId",
		LastSuccessTimeAttribute = "LastLiftSuccessTime",
		TapGainPercent = 20,
		MaxTapGainPercent = 25,
		ResistancePercentPerSecond = 57,
		ResistanceExponent = 1.5,
		MaxTapsPerSecond = 8,
		HoldAboveHeadSeconds = 0.5,
		StartDistance = 12,
		CancelDistance = 18,
		GhostTransparency = 0.8,
		Auto = {BaseSeconds = 2, MinSeconds = 0.8, TapsPerSecond = 8, RequiresPass = false},
		ComboLuck = {LiftsPerStep = 5, LuckPerStep = 0.1, MaxBonus = 0.5, Attribute = "ComboLuckBonus", AutoLiftMinTaps = 1},
		TooWeak = {Text = "Not enough strength to lift this! Train more", NotifySeconds = 4},
	}
	function GameData.Lift.GetComboLuckBonus(combo)
		local settings = GameData.Lift.ComboLuck
		return math.min(math.floor(combo / settings.LiftsPerStep) * settings.LuckPerStep, settings.MaxBonus)
	end
	function GameData.Lift.GetStrengthRatio(strength, recommended)
		if recommended <= 0 then
			return math.huge
		end
		return math.max(strength, 0) / recommended
	end
	function GameData.Lift.GetTapGain(strength, recommended)
		local ratio = GameData.Lift.GetStrengthRatio(strength, recommended)
		return math.min(GameData.Lift.MaxTapGainPercent, GameData.Lift.TapGainPercent * ratio)
	end
	function GameData.Lift.GetResistance(strength, recommended)
		local ratio = GameData.Lift.GetStrengthRatio(strength, recommended)
		if ratio <= 0 then
			return math.huge
		end
		return GameData.Lift.ResistancePercentPerSecond / ratio ^ GameData.Lift.ResistanceExponent
	end
	function GameData.Lift.GetAutoLiftSeconds(strength, recommended)
		local ratio = GameData.Lift.GetStrengthRatio(strength, recommended)
		if ratio <= 0 then
			return math.huge
		end
		return math.max(GameData.Lift.Auto.MinSeconds, GameData.Lift.Auto.BaseSeconds / ratio)
	end
	function GameData.Lift.CanUseAuto(ownsAutoTap)
		return ownsAutoTap or not GameData.Lift.Auto.RequiresPass
	end
	function GameData.Lift.ApplyResistance(progress, resistance, seconds)
		return math.clamp(progress - resistance * math.max(seconds, 0), 0, 100)
	end

	GameData.Strength = {
		Training = {BaseRepInterval = 0.75, IdleHintSeconds = 3, RunLiftingSpeed = 1},
		Morph = {
			RigsFolderName = "Rigs",
			MaxScaleInForm = 1.5,
			Forms = {
				{Id = 1, MinStrength = 0, RigName = "Rig_Thin", EffectScale = 1},
				{Id = 2, MinStrength = 250, RigName = "Rig_AboveAverage", EffectScale = 1.15},
				{Id = 3, MinStrength = 15000, RigName = "Rig_Average", EffectScale = 1.4},
				{Id = 4, MinStrength = 4000000, RigName = "Rig_Muscle", EffectScale = 1.8},
			},
			FinalFormMaxStrength = GameData.Zones.Get(GameData.Zones.FirstWorldCount).RecommendedStrength,
		},
	}
	function GameData.Strength.GetMorph(strength)
		local morph = GameData.Strength.Morph
		local forms = morph.Forms
		local index = 1
		for formIndex, form in ipairs(forms) do
			if form.MinStrength <= strength then
				index = formIndex
			end
		end
		local floor = math.max(forms[index].MinStrength, 1)
		local nextForm = forms[index + 1]
		local ceiling = nextForm and nextForm.MinStrength or morph.FinalFormMaxStrength
		local progress = math.log(math.max(strength, floor) / floor) / math.log(ceiling / floor)
		return forms[index].Id, 1 + (morph.MaxScaleInForm - 1) * math.clamp(progress, 0, 1)
	end

	GameData.Tutorial = {
		ZoneId = 1,
		StrengthTarget = GameData.Zones.Get(1).RecommendedStrength,
		LootTarget = 5,
		DumbbellId = 2,
		DumbbellPrice = GameData.Dumbbells.Get(2).Price,
		NextZoneId = 2,
		NextZoneStrengthTarget = GameData.Zones.Get(2).RecommendedStrength,
		NextZoneLiftTarget = 5,
		UpgradeId = "Luck",
		UpgradePrice = GameData.Upgrades.GetCost("Luck", 1),
		EggId = "Egg1",
		EggPrice = 2000,
		FinalMessageSeconds = 5,
		Steps = {
			"Strength", "FirstLift", "MoreLoot", "Sell", "SaveMoney", "BuyDumbbell", "NextZoneStrength",
			"NextZoneLifts", "SaveUpgradeMoney", "BuyUpgrade", "BuyPet",
		},
		Texts = {
			EquipDumbbell = "Equip the dumbbell and train",
			Strength = "Gain strength [%s/%s]",
			FirstLift = "Lift the Rock",
			FirstLiftGamepad = "Press %s to lift the Rock",
			MoreLoot = "Lift more [%d/%d]",
			ExitLift = "Press EXIT to stop lifting",
			ExitLiftGamepad = "Press %s to stop lifting",
			Sell = "Sell your loot",
			SaveMoney = "Save %s for a new dumbbell",
			BuyDumbbell = "Buy a new dumbbell",
			NextZoneStrength = "Train to lift the %s [%s/%s]",
			NextZoneLifts = "Lift the %s [%d/%d]",
			SaveUpgradeMoney = "Save %s for a Luck upgrade",
			BuyUpgrade = "Buy the Luck upgrade",
			BuyPet = "Hatch the Egg for your first pet!",
			Final = "Train, lift and find rare loot!",
		},
		ShopReportNames = {BuyDumbbell = "Dumbbells", BuyUpgrade = "Upgrades"},
	}

	GameData.Settings = {
		SoundEffectsGroupName = "SoundEffects",
		Defaults = {MusicEnabled = true, SoundEffectsEnabled = true, AutoEquipBest = true, DuoInvitesEnabled = true},
		Public = {DuoInvitesEnabled = true},
	}

	GameData.TrainingBoost = {
		Offer = {
			MinIntervalSeconds = 6,
			MaxIntervalSeconds = 9,
			LifetimeSeconds = 4,
			ClaimGraceSeconds = 0.5,
			Early = {
				UntilStrength = GameData.Zones.Get(GameData.Zones.FirstZoneId).RecommendedStrength,
				MinFirstDelaySeconds = 2,
				MaxFirstDelaySeconds = 3,
				MinIntervalSeconds = 6,
				MaxIntervalSeconds = 7,
			},
		},
		Boost = {MinMultiplier = 1.3, MaxMultiplier = 2.2, MultiplierStep = 0.1, DurationSeconds = 2},
		Aura = {Attribute = "TrainingBoostColor", TemplateName = "TrainingBoost_Aura", FadeSeconds = 0.2},
	}
	function GameData.TrainingBoost.GetMultipliers()
		local boost = GameData.TrainingBoost.Boost
		local steps = math.floor((boost.MaxMultiplier - boost.MinMultiplier) / boost.MultiplierStep + 0.5)
		local result = {}
		for step = 0, steps do
			result[#result + 1] = math.floor((boost.MinMultiplier + boost.MultiplierStep * step) * 100 + 0.5) / 100
		end
		return result
	end

	GameData.OfflineReward = {
		MinOfflineSeconds = 300,
		MaxOfflineSeconds = 18000,
		StepSeconds = 60,
		StrengthRewardRate = 0.05,
		CashRewardRate = 0.05,
		SecondsPerLift = 4,
		ProgressionCapFraction = 0.7,
		StampSeconds = 60,
		OpenDelaySeconds = 1,
		PromptWaitSeconds = 300,
		PurchaseWaitSeconds = 60,
	}
	function GameData.OfflineReward.GetCountedSeconds(seconds)
		local settings = GameData.OfflineReward
		if seconds ~= seconds or seconds < settings.MinOfflineSeconds then
			return 0
		end
		return math.floor(math.min(seconds, settings.MaxOfflineSeconds) / settings.StepSeconds) * settings.StepSeconds
	end

	GameData.LikeReward = {
		GroupId = 402140254,
		Strength = 500,
		ClaimedAttribute = "LikeRewardClaimed",
		GiftModelName = "LikeandSub",
		PromptMaxDistance = 12,
		CloseDistance = 20,
		NotInGroupMessage = "Join the group to get the reward!",
	}

	GameData.LuckyLift = {
		LuckMultiplier = 100,
		ChargesPerPurchase = 10,
		StarterPackCharges = 10,
		ChargesAttribute = "LuckyLifts",
	}
	function GameData.LuckyLift.GetCharges(player)
		local value = player:GetAttribute(GameData.LuckyLift.ChargesAttribute)
		if typeof(value) ~= "number" or value <= 0 then
			return 0
		end
		return value
	end

	GameData.Eggs = {
		LegacyRobuxEggId = "Egg4",
		FolderName = "Eggs",
		HatchAmounts = {1, 3, 9},
		Luck = {RareBelow = 5, CommonAbove = 9},
		CardDistance = 10,
		IconWarmupDistance = 80,
		ServerDistanceSlack = 6,
		HatchCooldownSeconds = 3,
		FirstHatchRarity = "Epic",
		FirstHatchAttribute = "FirstPetHatchPending",
		GuiName = "EggGui_LFL",
		PercentDigits = 5,
		Texts = {AutoOn = "Stop", RegionUnavailable = "Unavailable in your region", CheckingAvailability = "Checking availability"},
		PassButtons = {
			{Name = "Luck", Pass = "Egg Luck"},
			{Name = "MegaLuck", Pass = "Mega Egg Luck"},
			{Name = "SecretLuck", Pass = "Secret Luck"},
			{Name = "FastHatch", Pass = "Fast Hatch"},
		},
		Animation = {
			PopSeconds = 0.25, ShakeSeconds = 1.4, HideEggSeconds = 0.25, RevealSeconds = 0.9,
			FastRevealSeconds = 0.15, RevealStartScale = 0.3, ShowSeconds = 2.8, AutoShowSeconds = 0.9,
			FastHatchSpeed = 0.3, ShakeDegrees = 18,
			Glow = {Depth = 2, Size = 1.3, RateScale = {[1] = 1, [3] = 0.65, [9] = 0.4}},
		},
		List = {
			{Id = "Egg1", WorldIndex = 1, ModelName = "Egg1", DisplayName = "Sweatband Egg", Price = 2000, Pets = {
				{PetId = "Doggy", Chance = 55}, {PetId = "Brown Bear", Chance = 30}, {PetId = "Unicorn", Chance = 12},
				{PetId = "Mystic Doggy", Chance = 2.9}, {PetId = "Hacked Alien Hydra", Chance = 0.1},
			}},
			{Id = "Egg2", WorldIndex = 1, ModelName = "Egg2", DisplayName = "Kettlebell Egg", Price = 100000000, Pets = {
				{PetId = "Cat", Chance = 55}, {PetId = "Saturn Doggy", Chance = 30}, {PetId = "Summer Crab", Chance = 12},
				{PetId = "Dark Hydra", Chance = 2.9}, {PetId = "Sombrero Chihuahua", Chance = 0.1},
			}},
			{Id = "Egg3", WorldIndex = 1, ModelName = "Egg3", DisplayName = "Flex Egg", Price = 1000000000000, Pets = {
				{PetId = "Bat", Chance = 55}, {PetId = "Electro", Chance = 30}, {PetId = "Golem Hydra", Chance = 12},
				{PetId = "Sinister Pumpkin", Chance = 2.9}, {PetId = "Big Galactic Toucan", Chance = 0.1},
			}},
			{Id = "Egg4", WorldIndex = 1, ModelName = "Egg4", DisplayName = "Robux Egg", Pets = {
				{PetId = "Glacier", Chance = 55}, {PetId = "Mega Stegosaurus", Chance = 30}, {PetId = "King Kraken", Chance = 12},
				{PetId = "Crystal Lord", Chance = 2.9}, {PetId = "Ocean Leviathan", Chance = 0.1},
			}},
			{Id = "World2Egg1", WorldIndex = 2, ModelName = "Egg1", DisplayName = "Ice Plate Egg", Price = 5e18, Pets = {
				{PetId = "FarmersCarryChicken", Chance = 55}, {PetId = "CrystalKettlebellGolem", Chance = 30},
				{PetId = "CyberTrainerBot", Chance = 12}, {PetId = "MushroomMassMonster", Chance = 2.9},
				{PetId = "PartyHypeHydra", Chance = 0.1},
			}},
			{Id = "World2Egg2", WorldIndex = 2, ModelName = "Egg2", DisplayName = "Frost Belt Egg", Price = 7.5e21, Pets = {
				{PetId = "SquatPupChihuahua", Chance = 55}, {PetId = "AcidCardioDragon", Chance = 30},
				{PetId = "RubyMultiCurlSpider", Chance = 12}, {PetId = "GemJugglerHydra", Chance = 2.9},
				{PetId = "BlockbusterPopcornCat", Chance = 0.1},
			}},
			{Id = "World2Egg3", WorldIndex = 2, ModelName = "Egg3", DisplayName = "Ice Trophy Egg", Price = 1.5e25, Pets = {
				{PetId = "HeartDumbbellAngelBee", Chance = 55}, {PetId = "DonutBarbellCake", Chance = 30},
				{PetId = "UFOBeamAlienHydra", Chance = 12}, {PetId = "MatrixCodeKitty", Chance = 2.9},
				{PetId = "WitchPotionCat", Chance = 0.1},
			}},
			{Id = "World2Egg4", WorldIndex = 2, ModelName = "Egg4", DisplayName = "Frozen Gold Egg", Pets = {
				{PetId = "LavaLambBodybuilder", Chance = 55}, {PetId = "InfernoHIITCoach", Chance = 30},
				{PetId = "DemonIronLord", Chance = 12}, {PetId = "GoldenThunderDragon", Chance = 2.9},
				{PetId = "HeartbreakerTitan", Chance = 0.1},
			}},
			{Id = "World3Egg1", WorldIndex = 3, ModelName = "Egg1", DisplayName = "Ember Sweatband Egg", Price = 3e31, Pets = {
				{PetId = "JumpRopeMagmaNewt", Chance = 55}, {PetId = "TireFlipCharcoalBoar", Chance = 30},
				{PetId = "HotSpringSaunaToad", Chance = 12}, {PetId = "AtlasStoneEmberHydra", Chance = 2.9},
				{PetId = "SulfurCrownFireAnt", Chance = 0.1},
			}},
			{Id = "World3Egg2", WorldIndex = 3, ModelName = "Egg2", DisplayName = "Magma Kettlebell Egg", Price = 7.5e33, Pets = {
				{PetId = "PickaxeCurlMole", Chance = 55}, {PetId = "AnvilPressRhino", Chance = 30},
				{PetId = "SteamRowerTurtle", Chance = 12}, {PetId = "BattleRopeFireScorpion", Chance = 2.9},
				{PetId = "ForgeDeadliftHydra", Chance = 0.1},
			}},
			{Id = "World3Egg3", WorldIndex = 3, ModelName = "Egg3", DisplayName = "Inferno Champion Egg", Price = 5e36, Pets = {
				{PetId = "HotYogaEmberFox", Chance = 55}, {PetId = "GongBoxingMonkey", Chance = 30},
				{PetId = "PushUpFossilRex", Chance = 12}, {PetId = "FireballRollScarab", Chance = 2.9},
				{PetId = "PillarPressDragonHydra", Chance = 0.1},
			}},
			{Id = "World3Egg4", WorldIndex = 3, ModelName = "Egg4", DisplayName = "Molten Gold Egg", Pets = {
				{PetId = "SprintCoachPhoenix", Chance = 55}, {PetId = "VolcanoBenchBrute", Chance = 30},
				{PetId = "MagmaWhalePowerlifter", Chance = 12}, {PetId = "ObsidianDragonChampion", Chance = 2.9},
				{PetId = "CoreCrusherLeviathan", Chance = 0.1},
			}},
		},
		ById = {},
	}
	for _, egg in ipairs(GameData.Eggs.List) do
		GameData.Eggs.ById[egg.Id] = egg
	end
	function GameData.Eggs.Get(eggId)
		return GameData.Eggs.ById[eggId]
	end
	function GameData.Eggs.IsRobux(eggId)
		local egg = eggId and GameData.Eggs.ById[eggId] or nil
		return egg ~= nil and egg.Price == nil
	end
	function GameData.Eggs.GetTotalChance(egg)
		local total = 0
		for _, entry in ipairs(egg.Pets) do
			total = total + entry.Chance
		end
		return total
	end
	function GameData.Eggs.IsHatchAmount(amount)
		return typeof(amount) == "number" and table.find(GameData.Eggs.HatchAmounts, amount) ~= nil
	end
	function GameData.Eggs.GetModel(egg)
		local folder = GameData.World.FindChild(egg.WorldIndex, GameData.Eggs.FolderName)
		local model = folder and folder:FindFirstChild(egg.ModelName) or nil
		if model and model:IsA("Model") then
			return model
		end
		return nil
	end

	GameData.Pets = {
		MaxEquipped = 3,
		MaxStored = 70,
		ModelsFolderName = "Pets",
		EquippedAttribute = "EquippedPets",
		IdSeparator = ",",
		GuiName = "PetsGUI_LFL",
		Rows = {
			{"Doggy", "Coach Doggy", "Common", 1.05},
			{"Brown Bear", "Gym Bro Bear", "Uncommon", 1.1},
			{"Unicorn", "Boxing Coach Unicorn", "Rare", 1.15},
			{"Mystic Doggy", "Zen Master Doggy", "Epic", 1.2},
			{"Hacked Alien Hydra", "Hacked Titan Coach Hydra", "Secret", 1.35},
			{"Cat", "Stretch Cat", "Uncommon", 1.15},
			{"Saturn Doggy", "Astro Hula Doggy", "Rare", 1.25},
			{"Summer Crab", "Lifeguard Crab", "Epic", 1.35},
			{"Dark Hydra", "Iron Dark Hydra", "Legendary", 1.45},
			{"Sombrero Chihuahua", "Luchador Chihuahua", "Secret", 1.8},
			{"Bat", "Pull-Up Bat", "Rare", 1.3},
			{"Electro", "Electro Sprinter", "Epic", 1.5},
			{"Golem Hydra", "Stone Powerlifter Hydra", "Legendary", 1.7},
			{"Sinister Pumpkin", "Bootcamp Pumpkin", "Mythic", 1.9},
			{"Big Galactic Toucan", "Cosmic Coach Toucan", "Secret", 2.6},
			{"Glacier", "Ice Bath Glacier", "Epic", 1.5},
			{"Mega Stegosaurus", "Stego Strongman", "Legendary", 1.8},
			{"King Kraken", "Kraken Head Coach", "Mythic", 2.1},
			{"Crystal Lord", "Crystal Lord Champion", "Divine", 2.4},
			{"Ocean Leviathan", "Tidal Titan Leviathan", "Secret", 3.5},
			{"FarmersCarryChicken", "Power Cluck", "Epic", 1.6, "Farmer's Carry Chicken"},
			{"CrystalKettlebellGolem", "Quartz Crusher", "Legendary", 2, "Crystal Kettlebell Golem"},
			{"CyberTrainerBot", "Rep Bot", "Mythic", 2.4, "Cyber Trainer Bot"},
			{"MushroomMassMonster", "Muscle Shroom", "Divine", 2.8, "Mushroom Mass Monster"},
			{"PartyHypeHydra", "Disco Hydra", "Secret", 4.2, "Party Hype Hydra"},
			{"SquatPupChihuahua", "Squat Pup", "Legendary", 2.05, "Squat Pup Chihuahua"},
			{"AcidCardioDragon", "Acid Rush", "Mythic", 2.75, "Acid Cardio Dragon"},
			{"RubyMultiCurlSpider", "Ruby Reps", "Divine", 3.45, "Ruby Multi-Curl Spider"},
			{"GemJugglerHydra", "Prism Hydra", "Celestial", 4.15, "Gem Juggler Hydra"},
			{"BlockbusterPopcornCat", "Popcorn Champ", "Secret", 6.6, "Blockbuster Popcorn Cat"},
			{"HeartDumbbellAngelBee", "Cupid Bee", "Mythic", 2.8, "Heart Dumbbell Angel Bee"},
			{"DonutBarbellCake", "Donut Gains", "Divine", 4, "Donut Barbell Cake"},
			{"UFOBeamAlienHydra", "Orbit Hydra", "Celestial", 5.2, "UFO Beam Alien Hydra"},
			{"MatrixCodeKitty", "Glitch Kitty", "Cosmic", 6.4, "Matrix Code Kitty"},
			{"WitchPotionCat", "Hex Whiskers", "Secret", 10.6, "Witch Potion Cat"},
			{"LavaLambBodybuilder", "Lava Lamb", "Divine", 4, "Lava Lamb Bodybuilder"},
			{"InfernoHIITCoach", "Blaze Coach", "Celestial", 5.8, "Inferno HIIT Coach"},
			{"DemonIronLord", "Iron Inferno", "Cosmic", 7.6, "Demon Iron Lord"},
			{"GoldenThunderDragon", "Thunderwing", "Eternal", 9.4, "Golden Thunder Dragon"},
			{"HeartbreakerTitan", "Heartbreaker Titan", "Secret", 16, "Heartbreaker Titan"},
			{"JumpRopeMagmaNewt", "Jump Rope Magma Newt", "Divine", 4},
			{"TireFlipCharcoalBoar", "Tire Flip Charcoal Boar", "Celestial", 6},
			{"HotSpringSaunaToad", "Hot Spring Sauna Toad", "Cosmic", 8},
			{"AtlasStoneEmberHydra", "Atlas Stone Ember Hydra", "Eternal", 10},
			{"SulfurCrownFireAnt", "Sulfur Crown Fire Ant", "Secret", 17},
			{"PickaxeCurlMole", "Pickaxe Curl Mole", "Celestial", 5.5},
			{"AnvilPressRhino", "Anvil Press Rhino", "Cosmic", 8.5},
			{"SteamRowerTurtle", "Steam Rower Turtle", "Eternal", 11.5},
			{"BattleRopeFireScorpion", "Battle Rope Fire Scorpion", "Genesis", 14.5},
			{"ForgeDeadliftHydra", "Forge Deadlift Hydra", "Secret", 25},
			{"HotYogaEmberFox", "Hot Yoga Ember Fox", "Cosmic", 7.6},
			{"GongBoxingMonkey", "Gong Boxing Monkey", "Eternal", 12},
			{"PushUpFossilRex", "Push-Up Fossil Rex", "Genesis", 16.4},
			{"FireballRollScarab", "Fireball Roll Scarab", "Anomalous", 20.8},
			{"PillarPressDragonHydra", "Pillar Press Dragon Hydra", "Secret", 36.2},
			{"SprintCoachPhoenix", "Sprint Coach Phoenix", "Eternal", 12},
			{"VolcanoBenchBrute", "Volcano Bench Brute", "Genesis", 18.6},
			{"MagmaWhalePowerlifter", "Magma Whale Powerlifter", "Anomalous", 25.2},
			{"ObsidianDragonChampion", "Obsidian Dragon Champion", "Paradox", 31.8},
			{"CoreCrusherLeviathan", "Core Crusher Leviathan", "Secret", 56},
		},
		List = {},
		ById = {},
	}
	for _, row in ipairs(GameData.Pets.Rows) do
		local pet = {Id = row[1], DisplayName = row[2], Rarity = row[3], Multiplier = row[4], ModelName = row[5]}
		table.insert(GameData.Pets.List, pet)
		GameData.Pets.ById[pet.Id] = pet
	end
	function GameData.Pets.Get(petId)
		return GameData.Pets.ById[petId]
	end
	function GameData.Pets.GetStrengthMultiplier(petIds)
		local total = 1
		for _, petId in ipairs(petIds) do
			local pet = GameData.Pets.ById[petId]
			if pet then
				total = total + (pet.Multiplier - 1)
			end
		end
		return total
	end
	function GameData.Pets.IsBetter(firstId, secondId)
		local first = GameData.Pets.ById[firstId]
		local second = GameData.Pets.ById[secondId]
		if first and second then
			if first.Multiplier == second.Multiplier then
				return first.Id < second.Id
			end
			return first.Multiplier > second.Multiplier
		end
		return first ~= nil
	end

	GameData.Loot = {
		PlacesPerZone = 7,
		Mutations = {
			{Id = "Golden", Chance = 25, ValueMultiplier = 1.5},
			{Id = "Rainbow", Chance = 250, ValueMultiplier = 3},
			{Id = "Electro", Chance = 20, ValueMultiplier = 2, Event = "Electro"},
		},
		Places = {
			{Place = 1, ChanceGrowth = 1, ValueMultiplier = 1, Presentation = "Normal"},
			{Place = 2, FirstZoneChance = 3, ChanceGrowth = 1, ValueMultiplier = 1.3, Presentation = "Normal"},
			{Place = 3, FirstZoneChance = 6, ChanceGrowth = 1.05, ValueMultiplier = 1.8, Presentation = "Normal"},
			{Place = 4, FirstZoneChance = 12, ChanceGrowth = 1.15, ValueMultiplier = 2.5, Presentation = "LightPillar"},
			{Place = 5, FirstZoneChance = 25, ChanceGrowth = 1.35, ValueMultiplier = 3.5, Presentation = "LightPillar"},
			{Place = 6, FirstZoneChance = 40, ChanceGrowth = 1.7, ValueMultiplier = 5, Presentation = "LightPillarShake"},
			{Place = 7, FirstZoneChance = 80, ChanceGrowth = 1.85, ValueMultiplier = 8, Presentation = "Cutscene"},
		},
		NextZonePlaceChances = {500, 2500},
		PreviousZonePlaces = {6, 7},
		PresentationOrder = {"Normal", "LightPillar", "LightPillarShake", "Cutscene"},
		PresentationSeconds = {Normal = 0.7, LightPillar = 1.45, LightPillarShake = 1.8, Cutscene = 3.3},
		BurstScale = {Normal = 0.8, LightPillar = 1.2, LightPillarShake = 1.5, Cutscene = 2},
		PillarWidth = {LightPillar = 4, LightPillarShake = 5, Cutscene = 6},
		GradientShiftSeconds = {Electro = 1.6, Gold = 2.4},
		Drop = {
			ExtraHoldSeconds = {Normal = 0, LightPillar = 1, LightPillarShake = 1.4, Cutscene = 3.2},
			FirstDropOnly = {Cutscene = true},
			MutationFirstDropPresentation = "Cutscene",
			MutationRepeatPresentation = "LightPillar",
		},
		World1Names = {
			"Button", "Rusty Nail", "Old Coin", "Pocket Watch", "Copper Gear", "Silver Spoon", "Medallion",
			"Broken Compass", "Dew Crystal", "Key", "Moon Flower", "Horseshoe", "Violet Shard", "Royal Brooch",
			"Flaming Ring", "Ancient Goblet", "Golden Feather", "Dragon Tooth", "Obelisk", "Sun Idol",
			"Black Crystal", "Hourglass", "Retro Radio", "Ruby Leaf", "Clover Prism", "Sealed Scroll",
			"Tiny Portal", "Angel Wing", "Comet Heart", "Dawn Diadem", "Celestial Star", "Moon Fragment",
			"Living Star", "Amber Beetle", "Shaman Mask", "Eternal Flower", "Universe Core", "Divine Seal",
			"Light Blade", "Chest", "Nebula Rose", "Wishstone", "Genesis Leaf", "Starlight Dandelion",
			"Star Nectar", "Aurora Egg", "Rainbow Snail", "Sunfire Orb", "Seraph Bell", "Storm Seed",
			"Rune Mushroom", "Celestial Antler", "Spider Charm", "Spirit Feather", "Chrono Moth",
			"Moondew Pearl", "Fate Dice", "Rift Scythe", "Nova Gauntlet", "Astral Map", "Moonfish Idol",
			"Zero Compass", "Star Sail", "Phoenix Harp", "Rebirth Mask", "Soul Anchor", "Infinity Blade",
			"Evernight Owl", "Timewheel", "Titan Hammer", "Origin Chalice", "Leviathan Scale", "Skyforge Anvil",
			"Genesis Gate", "Void Telescope", "Meteor Boots", "Orbit Drum", "Nebula Parasol", "Starcatcher Net",
			"Lunar Knight", "Verdant Shield", "Rebirth Bow", "Spirit Pagoda", "Chrono Codex", "Emerald Warhorn",
			"Guardian Scarab", "Abyss Trident", "Dawn Throne", "Colossus Helm", "World Cauldron",
			"Dragonbone Totem", "Reality Loom", "Astral Goggles", "Chrono Camera", "Comet Boomerang",
			"Constellation Kite", "Evergreen Scepter", "Leviathan Jaw", "Magma Locomotive", "Moon Cradle",
			"Nebula Music Box", "Oracle Mirror", "Quantum Abacus", "Sky Citadel", "Solar Chariot",
		},
		PolarRows = {
			{"SoulCenser", "Soul Censer", 1, 1, "Genesis"}, {"SpiritViolin", "Spirit Violin", 1, 2, "Genesis"},
			{"TempestCannon", "Tempest Cannon", 1, 4, "Genesis"}, {"TitanHand", "Titan Hand", 1, 6, "Genesis"},
			{"VineGrappler", "Vine Grappler", 1, 7, "Genesis"}, {"PhaseMagnet", "Phase Magnet", 2, 1, "Anomalous"},
			{"GlitchGramophone", "Glitch Gramophone", 2, 2, "Anomalous"}, {"RiftFishingRod", "Rift Fishing Rod", 2, 3, "Anomalous"},
			{"QuantumYoYo", "Quantum Yo-Yo", 2, 4, "Anomalous"}, {"AlienBonsai", "Alien Bonsai", 2, 6, "Anomalous"},
			{"HologramPinwheel", "Hologram Pinwheel", 2, 7, "Anomalous"}, {"EndlessStair", "Endless Stair", 3, 1, "Paradox"},
			{"SchrodingerChest", "Schr\195\182dinger Chest", 3, 2, "Paradox"}, {"ReverseTeapot", "Reverse Teapot", 3, 4, "Paradox"},
			{"EchoTypewriter", "Echo Typewriter", 3, 6, "Paradox"}, {"MobiusContinuousRail", "M\195\182bius Ladder", 3, 7, "Paradox"},
			{"FoldedBridge", "Folded Bridge", 4, 1, "Paradox"}, {"OmegaDrill", "Omega Drill", 4, 2, "Absolute"},
			{"VoidGuillotine", "Void Guillotine", 4, 4, "Absolute"}, {"StellarSubmarine", "Stellar Submarine", 4, 6, "Absolute"},
			{"RealityNeedle", "Reality Needle", 4, 7, "Absolute"}, {"LastLighthouse", "Last Lighthouse", 5, 1, "Absolute"},
			{"AbsoluteEngine", "Absolute Engine", 5, 2, "Absolute"}, {"AshFilter", "Ash Filter", 5, 3, "Ashborn"},
			{"BasaltSample", "Basalt Sample", 5, 4, "Ashborn"}, {"CharredCanteen", "Charred Canteen", 5, 6, "Ashborn"},
			{"HeatproofRope", "Heatproof Rope", 5, 7, "Ashborn"}, {"EmberLantern", "Ember Lantern", 6, 1, "Ashborn"},
			{"CrackedHeatShield", "Cracked Heat Shield", 6, 2, "Ashborn"}, {"ObsidianPick", "Obsidian Pick", 6, 4, "Magmaforged"},
			{"LavaCompass", "Lava Compass", 6, 6, "Magmaforged"}, {"FurnacePack", "Furnace Pack", 6, 7, "Magmaforged"},
			{"MagmaGauntlet", "Magma Gauntlet", 7, 1, "Magmaforged"}, {"SalamanderIdol", "Salamander Idol", 7, 2, "Magmaforged"},
			{"CoreCanister", "Core Canister", 7, 4, "Magmaforged"}, {"CalderaCrown", "Caldera Crown", 7, 6, "Cataclysmic"},
			{"TectonicDrill", "Tectonic Drill", 7, 7, "Cataclysmic"}, {"InfernoEngine", "Inferno Engine", 8, 1, "Cataclysmic"},
			{"CataclysmBell", "Cataclysm Bell", 8, 2, "Cataclysmic"}, {"TitanCrucible", "Titan Crucible", 8, 3, "Cataclysmic"},
			{"WorldcoreGeode", "Worldcore Geode", 8, 4, "Cataclysmic"}, {"NomadSatchel", "Nomad Satchel", 8, 6, "Dustbound"},
			{"ClayWaterJug", "Clay Water Jug", 8, 7, "Dustbound"}, {"SunclothScarf", "Suncloth Scarf", 9, 1, "Dustbound"},
			{"BronzeShovel", "Bronze Shovel", 9, 2, "Dustbound"}, {"CactusCompass", "Cactus Compass", 9, 4, "Dustbound"},
			{"OasisLantern", "Oasis Lantern", 9, 6, "Dustbound"}, {"DuneSkimmer", "Dune Skimmer", 9, 7, "Mirage"},
			{"MirageFan", "Mirage Fan", 10, 1, "Mirage"}, {"ScarabDrone", "Scarab Drone", 10, 2, "Mirage"},
			{"DesertFlute", "Desert Flute", 10, 4, "Mirage"}, {"MoonSickle", "Moon Sickle", 10, 6, "Mirage"},
			{"OasisPrism", "Oasis Prism", 10, 7, "Mirage"}, {"SphinxHelm", "Sphinx Helm", 11, 1, "Sunforged"},
			{"SolarObelisk", "Solar Obelisk", 11, 2, "Sunforged"}, {"GoldenFalcon", "Golden Falcon", 11, 3, "Sunforged"},
			{"PyramidReactor", "Pyramid Reactor", 11, 4, "Sunforged"}, {"SunSerpentStaff", "Sun Serpent Staff", 11, 6, "Sunforged"},
			{"OasisArk", "Oasis Ark", 11, 7, "Sunforged"},
		},
		VolcanoRows = {
			{"Charcoal Briquette", 1, 1, "Smoldering"}, {"Matchbox", 1, 2, "Smoldering"}, {"Hot Pepper", 1, 4, "Smoldering"},
			{"Sulfur Rock", 1, 6, "Smoldering"}, {"Burnt Kettle", 1, 7, "Smoldering"}, {"Marshmallow Stick", 2, 1, "Emberlit"},
			{"Cast Iron Pan", 2, 2, "Emberlit"}, {"Lava Lamp", 2, 3, "Emberlit"}, {"Fire Extinguisher", 2, 4, "Emberlit"},
			{"Steam Whistle", 2, 6, "Emberlit"}, {"Smoky Quartz", 2, 7, "Emberlit"}, {"Tiki Torch", 3, 1, "Blazing"},
			{"Blacksmith Tongs", 3, 2, "Blazing"}, {"Lava Fish", 3, 4, "Blazing"}, {"Volcano Snow Globe", 3, 6, "Blazing"},
			{"Cinder Mask", 3, 7, "Blazing"}, {"Forge Bellows", 4, 1, "Blazing"}, {"Lava Thermometer", 4, 2, "Searing"},
			{"Fire Ant Farm", 4, 4, "Searing"}, {"Volcanic Bomb", 4, 6, "Searing"}, {"Scorched Map", 4, 7, "Searing"},
			{"Dragonfruit", 5, 1, "Searing"}, {"Firework Rocket", 5, 2, "Searing"}, {"Molten Gold Ingot", 5, 3, "Infernal"},
			{"Lava Crab", 5, 4, "Infernal"}, {"Ruby Geode", 5, 6, "Infernal"}, {"Fire Drum", 5, 7, "Infernal"},
			{"Ash Owl", 6, 1, "Infernal"}, {"Flame Lily", 6, 2, "Infernal"}, {"Magma Teapot", 6, 4, "Pyroclastic"},
			{"Fire Gong", 6, 6, "Pyroclastic"}, {"Phoenix Feather", 6, 7, "Pyroclastic"}, {"Obsidian Mirror", 7, 1, "Pyroclastic"},
			{"Dragon Scale", 7, 2, "Pyroclastic"}, {"Magma Heart", 7, 4, "Pyroclastic"}, {"Fire Spirit Jar", 7, 6, "Phoenixborn"},
			{"Volcano Totem", 7, 7, "Phoenixborn"}, {"Golem Fist", 8, 1, "Phoenixborn"}, {"Flame Bow", 8, 2, "Phoenixborn"},
			{"Wyvern Egg", 8, 3, "Phoenixborn"}, {"Firebird Cage", 8, 4, "Phoenixborn"}, {"Magma Trident", 8, 6, "Dragonfire"},
			{"Lava Chalice", 8, 7, "Dragonfire"}, {"Dragon Skull", 9, 1, "Dragonfire"}, {"Genie Lamp", 9, 2, "Dragonfire"},
			{"Lava Kraken", 9, 4, "Dragonfire"}, {"Blaze Halo", 9, 6, "Dragonfire"}, {"Phoenix Nest", 9, 7, "Ignis"},
			{"Fire Giant Helm", 10, 1, "Ignis"}, {"Ember Wings", 10, 2, "Ignis"}, {"Dragon Rider Saddle", 10, 4, "Ignis"},
			{"Volcano Fortress", 10, 6, "Ignis"}, {"Lava Whale", 10, 7, "Ignis"}, {"Dragon King Crown", 11, 1, "Worldflame"},
			{"Phoenix Throne", 11, 2, "Worldflame"}, {"Meteor Forge", 11, 3, "Worldflame"}, {"Flame Leviathan", 11, 4, "Worldflame"},
			{"Primordial Egg", 11, 6, "Worldflame"}, {"Heart of the Volcano", 11, 7, "Worldflame"},
		},
		Items = {},
		ById = {},
		ByZone = {},
		FallbackCache = {},
	}
	do
		local loot = GameData.Loot
		local function register(item)
			table.insert(loot.Items, item)
			loot.ById[item.Id] = item
			local zoneItems = loot.ByZone[item.ZoneId]
			if not zoneItems then
				zoneItems = {}
				loot.ByZone[item.ZoneId] = zoneItems
			end
			zoneItems[item.Place] = item
		end
		for index, name in ipairs(loot.World1Names) do
			local zoneId = math.floor((index - 1) / 7) + 1
			local place = (index - 1) % 7 + 1
			local base = 0
			if zoneId ~= 1 then
				base = (zoneId - 2) * 0.667 + 1
			end
			local rarityPosition = math.min(10, math.floor(base + (place - 1) * 0.2 + 1e-6)) + 1
			register({
				Id = (string.gsub(name, "%s", "")),
				Name = name,
				ZoneId = zoneId,
				Place = place,
				Rarity = GameData.Rarities.RarityOrder[rarityPosition],
			})
		end
		loot.FirstWorldItemCount = #loot.Items
		for _, row in ipairs(loot.PolarRows) do
			register({
				Id = row[1],
				Name = row[2],
				ZoneId = GameData.Zones.GetWorldFirstZoneId(2) + row[3] - 1,
				Place = row[4],
				Rarity = row[5],
			})
		end
		for _, row in ipairs(loot.VolcanoRows) do
			register({
				Id = (string.gsub(row[1], "%s", "")),
				Name = row[1],
				ZoneId = GameData.Zones.GetWorldFirstZoneId(3) + row[2] - 1,
				Place = row[3],
				Rarity = row[4],
			})
		end
		table.sort(loot.Mutations, function(first, second)
			return first.Chance > second.Chance
		end)
	end
	function GameData.Loot.GetItem(itemId)
		return GameData.Loot.ById[itemId]
	end
	function GameData.Loot.GetZoneItem(zoneId, place)
		local zoneItems = GameData.Loot.ByZone[zoneId]
		if zoneItems then
			return zoneItems[place]
		end
		return nil
	end
	function GameData.Loot.GetMutation(mutationId)
		for _, mutation in ipairs(GameData.Loot.Mutations) do
			if mutation.Id == mutationId then
				return mutation
			end
		end
		return nil
	end
	function GameData.Loot.GetOwnChance(zoneId, place)
		local rule = GameData.Loot.Places[place]
		if rule and rule.FirstZoneChance and GameData.Zones.Get(zoneId) then
			return rule.FirstZoneChance * rule.ChanceGrowth ^ (zoneId - 1)
		end
		return nil
	end
	function GameData.Loot.GetValue(itemId, mutationId)
		local item = GameData.Loot.ById[itemId]
		local zone = item and GameData.Zones.Get(item.ZoneId) or nil
		if not item or not zone then
			return nil
		end
		local value = zone.BaseLootValue * GameData.Loot.Places[item.Place].ValueMultiplier
		if mutationId then
			local mutation = GameData.Loot.GetMutation(mutationId)
			if not mutation then
				return nil
			end
			value = value * mutation.ValueMultiplier
		end
		return value
	end
	function GameData.Loot.GetRarity(itemId)
		local item = GameData.Loot.ById[itemId]
		if item then
			return item.Rarity
		end
		return nil
	end
	function GameData.Loot.BuildZonePool(zoneId)
		local loot = GameData.Loot
		local pool = {}
		for place = 2, 7 do
			local item = loot.GetZoneItem(zoneId, place)
			local chance = loot.GetOwnChance(zoneId, place)
			if item and chance then
				table.insert(pool, {ItemId = item.Id, Source = "Own", Chance = chance})
			end
		end
		for _, place in ipairs(loot.PreviousZonePlaces) do
			local item = loot.GetZoneItem(zoneId - 1, place)
			local chance = loot.GetOwnChance(zoneId - 1, place)
			if item and chance then
				table.insert(pool, {ItemId = item.Id, Source = "Previous", Chance = chance})
			end
		end
		for place, chance in ipairs(loot.NextZonePlaceChances) do
			local item = loot.GetZoneItem(zoneId + 1, place)
			if item then
				table.insert(pool, {ItemId = item.Id, Source = "Next", Chance = chance})
			end
		end
		table.sort(pool, function(first, second)
			return first.Chance > second.Chance
		end)
		return pool
	end
	function GameData.Loot.GetFallbackChance(zoneId)
		local loot = GameData.Loot
		if not loot.GetZoneItem(zoneId, 1) then
			return nil
		end
		local cached = loot.FallbackCache[zoneId]
		if cached then
			return cached
		end
		local product = 1
		for _, entry in ipairs(loot.BuildZonePool(zoneId)) do
			product = product * (1 - 1 / entry.Chance)
		end
		local result = 1 / product
		loot.FallbackCache[zoneId] = result
		return result
	end
	function GameData.Loot.GetAbsoluteChance(itemId)
		local loot = GameData.Loot
		local item = loot.ById[itemId]
		local zone = item and GameData.Zones.Get(item.ZoneId) or nil
		if not item or not zone then
			return nil
		end
		local chance
		if item.Place == 1 then
			chance = loot.GetFallbackChance(item.ZoneId)
		else
			chance = loot.GetOwnChance(item.ZoneId, item.Place)
		end
		if chance then
			return chance * zone.BaseLuck
		end
		return nil
	end
	function GameData.Loot.GetMutationOdds(eventActive)
		local remaining = 1
		local odds = {}
		for _, mutation in ipairs(GameData.Loot.Mutations) do
			local allowed = mutation.Event == nil or eventActive == true
			local probability = allowed and 1 / mutation.Chance or 0
			table.insert(odds, {MutationId = mutation.Id, Probability = remaining * probability})
			remaining = remaining * (1 - probability)
		end
		table.insert(odds, {Probability = remaining})
		return odds
	end

	GameData.Shop = {
		MultiplierPurchaseLockSeconds = 10,
		StrengthPackZoneShare = 0.75,
		StarterPackAttribute = "BoughtStarterPack",
		ShopButtonGlowSeconds = 8,
		UpgradeLevelsPerPurchase = {Luck = 10, SellPrice = 10, TrainingSpeed = 1, WalkSpeed = 1},
		MultiplierChains = {
			Strength = {ProductType = "StrengthMultipliers", Attribute = "BoughtStrengthMultiplier"},
			Money = {ProductType = "MoneyMultipliers", Attribute = "BoughtMoneyMultiplier"},
		},
		MultiplierKinds = {"Strength", "Money"},
		GamePasses = {
			{Name = "x2 Strength", Id = 2074090757, RobuxPrice = 59, Attribute = "OwnsX2Strength", StrengthMultiplier = 2, Retired = true},
			{Name = "x2 Money", Id = 2074720782, RobuxPrice = 199, Attribute = "OwnsX2Money", MoneyMultiplier = 2, Retired = true},
			{Name = "Ultra Lift", Id = 2074966741, RobuxPrice = 79, Attribute = "OwnsAutoTap", AutoTap = true},
			{Name = "Egg Luck", Id = 2098558911, RobuxPrice = 29, Attribute = "OwnsEggLuck", EggLuck = 2},
			{Name = "Mega Egg Luck", Id = 2099110924, RobuxPrice = 79, Attribute = "OwnsMegaEggLuck", EggLuck = 10},
			{Name = "Secret Luck", Id = 2099422894, RobuxPrice = 129, Attribute = "OwnsSecretLuck", EggSecretLuck = 100},
			{Name = "Fast Hatch", Id = 2098276958, RobuxPrice = 19, Attribute = "OwnsFastHatch", HatchCooldownSeconds = 1},
			{Name = "3x Hatch", Id = 2099422895, RobuxPrice = 29, Attribute = "OwnsHatch3", HatchAmount = 3},
			{Name = "9x Hatch", Id = 2099434915, RobuxPrice = 149, Attribute = "OwnsHatch9", HatchAmount = 9},
			{Name = "+3 Pets", Id = 2098876928, RobuxPrice = 79, Attribute = "OwnsPetSlots", ExtraPetSlots = 3},
			{Name = "+150 Storage", Id = 2099926871, RobuxPrice = 49, Attribute = "OwnsPetStorage", ExtraPetStorage = 150},
		},
		Products = {
			RobuxEggs = {
				{Name = "Robux Egg x1", Id = 3735766128, RobuxPrice = 49, RobuxEggAmount = 1},
				{Name = "Robux Egg x3", Id = 3735766202, RobuxPrice = 129, RobuxEggAmount = 3},
			},
			ServerLuck = {
				{Name = "Server Luck x10", Id = 3729992582, RobuxPrice = 79, Multiplier = 10},
				{Name = "Server Luck x20", Id = 3729992600, RobuxPrice = 179, Multiplier = 20},
				{Name = "Server Luck x40", Id = 3729992651, RobuxPrice = 299, Multiplier = 40},
				{Name = "Server Luck x80", Id = 3729992789, RobuxPrice = 599, Multiplier = 80},
			},
			DumbbellRows = {
				{2, 3729992811, 3}, {3, 3729992831, 6}, {4, 3729992862, 9}, {5, 3729992870, 15}, {6, 3729992926, 19},
				{7, 3729992991, 29}, {8, 3729993004, 39}, {9, 3729993055, 59}, {10, 3729993066, 79}, {11, 3729993069, 99},
				{12, 3729993086, 149}, {13, 3729993098, 199}, {14, 3729993104, 299}, {15, 3729993132, 399},
				{16, 3729993137, 599}, {17, 3729993143, 799}, {18, 3729993176, 999}, {19, 3741223431, 1199},
				{20, 3741223640, 1399}, {21, 3741223676, 1599}, {22, 3741223711, 1799}, {23, 3741223754, 1999},
				{24, 3741223781, 2199}, {25, 3741223809, 2399}, {26, 3741223832, 2599}, {27, 3741223870, 2799},
				{28, 3741223906, 2999}, {29, 3741223931, 3199}, {30, 3741223954, 3399}, {31, 3741223977, 3599},
				{32, 3741224007, 3799}, {33, 3746736535, 3999}, {34, 3746736578, 4199}, {35, 3746736600, 4399},
				{36, 3746736615, 4599}, {37, 3746736636, 4799}, {38, 3746736660, 4999}, {39, 3746736673, 5199},
				{40, 3746736694, 5399}, {41, 3746736709, 5599}, {42, 3746736722, 5799}, {43, 3746736751, 5999},
				{44, 3746736797, 6199}, {45, 3746736894, 6399}, {46, 3746736927, 6599},
			},
			LuckUpgrades = {
				{Name = "Luck +10 Levels (Lv 1-20)", Id = 3729993185, RobuxPrice = 9, MinLevel = 1, MaxLevel = 20},
				{Name = "Luck +10 Levels (Lv 21-40)", Id = 3729993195, RobuxPrice = 19, MinLevel = 21, MaxLevel = 40},
				{Name = "Luck +10 Levels (Lv 41-60)", Id = 3729993222, RobuxPrice = 29, MinLevel = 41, MaxLevel = 60},
				{Name = "Luck +10 Levels (Lv 61-80)", Id = 3729993232, RobuxPrice = 49, MinLevel = 61, MaxLevel = 80},
				{Name = "Luck +10 Levels (Lv 81-100)", Id = 3729993242, RobuxPrice = 79, MinLevel = 81, MaxLevel = 100},
				{Name = "Luck +10 Levels (Lv 101-120)", Id = 3729993276, RobuxPrice = 99, MinLevel = 101, MaxLevel = 120},
			},
			SellPriceUpgrades = {
				{Name = "Sell Price +10 Levels (Lv 1-20)", Id = 3729993284, RobuxPrice = 9, MinLevel = 1, MaxLevel = 20},
				{Name = "Sell Price +10 Levels (Lv 21-40)", Id = 3729993287, RobuxPrice = 19, MinLevel = 21, MaxLevel = 40},
				{Name = "Sell Price +10 Levels (Lv 41-60)", Id = 3729993331, RobuxPrice = 29, MinLevel = 41, MaxLevel = 60},
				{Name = "Sell Price +10 Levels (Lv 61-80)", Id = 3729993336, RobuxPrice = 49, MinLevel = 61, MaxLevel = 80},
				{Name = "Sell Price +10 Levels (Lv 81-100)", Id = 3729993343, RobuxPrice = 79, MinLevel = 81, MaxLevel = 100},
				{Name = "Sell Price +10 Levels (Lv 101-120)", Id = 3729993386, RobuxPrice = 99, MinLevel = 101, MaxLevel = 120},
			},
			TrainingSpeedRows = {
				3729993394, 3729993403, 3729993446, 3729993455, 3729993470, 3729993534, 3729993547, 3729993562,
				3729993632, 3729993653, 3729993669, 3729993727, 3729993743, 3729993757, 3729993822, 3729993838,
				3729993849, 3729993916, 3729993929, 3729993943,
			},
			WalkSpeedUpgrades = {
				{Name = "Walk Speed Lv 1", Id = 3729993992, RobuxPrice = 19, MinLevel = 1, MaxLevel = 1},
				{Name = "Walk Speed Lv 2", Id = 3729993998, RobuxPrice = 39, MinLevel = 2, MaxLevel = 2},
				{Name = "Walk Speed Lv 3", Id = 3729994009, RobuxPrice = 59, MinLevel = 3, MaxLevel = 3},
				{Name = "Walk Speed Lv 4", Id = 3729994054, RobuxPrice = 79, MinLevel = 4, MaxLevel = 4},
				{Name = "Walk Speed Lv 5", Id = 3729994063, RobuxPrice = 99, MinLevel = 5, MaxLevel = 5},
			},
			StrengthPacks = {
				{Name = "Strength Pack S", Id = 3729994069, RobuxPrice = 19, ZoneOffset = 0},
				{Name = "Strength Pack M", Id = 3729994099, RobuxPrice = 79, ZoneOffset = 1},
				{Name = "Strength Pack L", Id = 3729994109, RobuxPrice = 249, ZoneOffset = 2},
			},
			StarterPack = {{Name = "Starter Pack", Id = 3729994115, RobuxPrice = 9, Strength = 5000}},
			LuckyLift = {{Name = "Lucky Lift", Id = 3729994148, RobuxPrice = 29}},
			SellAll = {{Name = "Sell All x2", Id = 3729994161, RobuxPrice = 19, Multiplier = 2}},
			OfflineReward = {{Name = "Offline Reward x2", Id = 3732257825, RobuxPrice = 29, Multiplier = 2}},
			StrengthMultipliers = {
				{Name = "x2 Strength", Id = 3732314209, RobuxPrice = 9, Multiplier = 2},
				{Name = "x4 Strength", Id = 3732314253, RobuxPrice = 19, Multiplier = 4},
				{Name = "x8 Strength", Id = 3732314319, RobuxPrice = 49, Multiplier = 8},
				{Name = "x12 Strength", Id = 3732314342, RobuxPrice = 99, Multiplier = 12},
				{Name = "x24 Strength", Id = 3732314359, RobuxPrice = 299, Multiplier = 24},
				{Name = "x36 Strength", Id = 3732314376, RobuxPrice = 449, Multiplier = 36},
				{Name = "x48 Strength", Id = 3732314396, RobuxPrice = 749, Multiplier = 48},
				{Name = "x64 Strength", Id = 3732314420, RobuxPrice = 1249, Multiplier = 64},
			},
			MoneyMultipliers = {
				{Name = "x2 Money", Id = 3732314436, RobuxPrice = 79, Multiplier = 2},
				{Name = "x4 Money", Id = 3732314454, RobuxPrice = 199, Multiplier = 4},
				{Name = "x8 Money", Id = 3732314474, RobuxPrice = 499, Multiplier = 8},
				{Name = "x12 Money", Id = 3732314488, RobuxPrice = 999, Multiplier = 12},
			},
		},
	}
	do
		local products = GameData.Shop.Products
		products.Dumbbells = {}
		for _, row in ipairs(products.DumbbellRows) do
			local dumbbell = GameData.Dumbbells.Get(row[1])
			table.insert(products.Dumbbells, {
				Name = string.format("Dumbbell %d: %s", row[1], dumbbell.Name),
				Id = row[2],
				RobuxPrice = row[3],
				DumbbellId = row[1],
			})
		end
		products.TrainingSpeedUpgrades = {}
		for level, productId in ipairs(products.TrainingSpeedRows) do
			table.insert(products.TrainingSpeedUpgrades, {
				Name = "Training Speed Lv " .. level,
				Id = productId,
				RobuxPrice = 9 + level * 10,
				MinLevel = level,
				MaxLevel = level,
			})
		end
	end
	function GameData.Shop.OwnsGamePass(player, gamePass)
		return player:GetAttribute(gamePass.Attribute) == true
	end
	function GameData.Shop.GetGamePassByName(passName)
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if gamePass.Name == passName then
				return gamePass
			end
		end
		return nil
	end
	function GameData.Shop.HasAutoTap(player)
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if gamePass.AutoTap and GameData.Shop.OwnsGamePass(player, gamePass) then
				return true
			end
		end
		return false
	end
	function GameData.Shop.GetHatchCooldown(player, baseSeconds)
		local result = baseSeconds
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if gamePass.HatchCooldownSeconds and GameData.Shop.OwnsGamePass(player, gamePass) then
				result = math.min(result, gamePass.HatchCooldownSeconds)
			end
		end
		return result
	end
	function GameData.Shop.GetHatchAmountPass(amount)
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if gamePass.HatchAmount == amount then
				return gamePass
			end
		end
		return nil
	end
	function GameData.Shop.CanHatchAmount(player, amount)
		local gamePass = GameData.Shop.GetHatchAmountPass(amount)
		return gamePass == nil or GameData.Shop.OwnsGamePass(player, gamePass)
	end
	function GameData.Shop.GetExtraPetSlots(player)
		local total = 0
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if gamePass.ExtraPetSlots and GameData.Shop.OwnsGamePass(player, gamePass) then
				total = total + gamePass.ExtraPetSlots
			end
		end
		return total
	end
	function GameData.Shop.GetExtraPetStorage(player)
		local total = 0
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if gamePass.ExtraPetStorage and GameData.Shop.OwnsGamePass(player, gamePass) then
				total = total + gamePass.ExtraPetStorage
			end
		end
		return total
	end
	function GameData.Shop.GetBoughtMultiplier(player, kind)
		local value = player:GetAttribute(GameData.Shop.MultiplierChains[kind].Attribute)
		if typeof(value) ~= "number" or value < 1 then
			return 1
		end
		return value
	end
	function GameData.Shop.GetEggLuck(player)
		if player:GetAttribute("PaidRandomItemsRestricted") ~= false then
			return 1, 0
		end
		local luck = 0
		local secret = 0
		for _, gamePass in ipairs(GameData.Shop.GamePasses) do
			if GameData.Shop.OwnsGamePass(player, gamePass) then
				luck = luck + (gamePass.EggLuck or 0)
				secret = secret + (gamePass.EggSecretLuck or 0)
			end
		end
		if luck <= 0 then
			return 1, secret
		end
		return luck, secret
	end

	GameData.ElectroEvent = {
		Id = "Electro",
		Name = "Electro Storm",
		StartedAtAttribute = "ElectroEventStartedAt",
		EndsAtAttribute = "ElectroEventEndsAt",
		NextStartAtAttribute = "ElectroEventNextStartAt",
		ScheduleEnabledAttribute = "ElectroEventScheduleEnabled",
		WarnBeforeSeconds = 60,
		WarnText = "Electro Storm starts in 1 minute!",
		AnnouncementSeconds = 5,
		AnnouncementText = "ELECTRO STORM HAS STARTED!",
		ChatText = "Electro Storm has begun! Electro loot drops for %s.",
		EndText = "The Electro Storm is over",
		IconTitle = "Electro",
		Schedule = {PeriodSeconds = 1800, DurationSeconds = 300, OffsetSeconds = 0, EnabledByDefault = true},
		Global = {StorePrefix = "ElectroEvent", StoreKey = "State", TopicPrefix = "ElectroEvent", PollSeconds = 30, AdminCooldownSeconds = 1},
		Sign = {Name = "ElectroStormSign", TimerLabelName = "Timer", TimerFormat = "IN %s", ActiveText = "HAPPENING NOW!", NoneText = "COMING SOON"},
		Environment = {FadeSeconds = 3, EffectsFolderName = "Effects", SkyName = "ElectroEvent_Sky", MusicName = "MEGAPHONK", MusicFadeSeconds = 2},
	}
	function GameData.ElectroEvent.IsActive()
		local endsAt = Workspace:GetAttribute(GameData.ElectroEvent.EndsAtAttribute)
		return typeof(endsAt) == "number" and endsAt > os.time()
	end

	GameData.IndexBonus = {
		TitleFormat = "Collect %s %s Items for %s Luck!",
		CompletedTitleFormat = "%s Items collected: %s Luck!",
		List = {
			{Name = "Normal", Percent = 20, LuckBonus = 0.25},
			{MutationId = "Golden", Name = "Golden", Percent = 10, LuckBonus = 0.5},
			{MutationId = "Rainbow", Name = "Rainbow", Percent = 5, LuckBonus = 1},
			{MutationId = "Electro", Name = "Electro", Percent = 10, LuckBonus = 0.5},
		},
	}
	function GameData.IndexBonus.GetRequired(entry)
		return math.max(1, math.ceil(GameData.Loot.FirstWorldItemCount * entry.Percent / 100 - 1e-9))
	end

	GameData.GlobalBoosts = {
		MinMultiplier = 0.1,
		MaxMultiplier = 1000,
		MaxSeconds = 604800,
		MaxCharacters = 200,
		MaxBytes = 600,
		MaxDisplaySeconds = 600,
		MessageCooldown = 60,
		Order = {"Money", "Strength", "TrainingSpeed"},
		Names = {Money = "Money", Strength = "Strength", TrainingSpeed = "Training Speed"},
	}
	function GameData.GlobalBoosts.Attribute(kind)
		return "Global" .. kind .. "Multiplier"
	end
	function GameData.GlobalBoosts.Get(kind)
		return Workspace:GetAttribute(GameData.GlobalBoosts.Attribute(kind)) or 1
	end

	GameData.ServerLuck = {
		DurationSeconds = 900,
		MultiplierAttribute = "ServerLuckMultiplier",
		EndsAtAttribute = "ServerLuckEndsAt",
		AnnouncementSeconds = 5,
		AnnouncementGradientSeconds = 2,
	}

	GameData.DuoTraining = {
		PartnerAttribute = "DuoPartnerId",
		PercentAttribute = "DuoBonusPercent",
		InvitesSetting = "DuoInvitesEnabled",
		Invite = {DistanceStuds = 10, DistanceSlackStuds = 4, LifetimeSeconds = 15, AnswerGraceSeconds = 1, RepeatCooldownSeconds = 15, MinIntervalSeconds = 1},
		Pair = {MaxDistanceStuds = 25, StartGraceSeconds = 3},
		Bonus = {StrengthPercent = 25},
		Prompt = {ActionText = "Train Together", HoldSeconds = 0.3, RefreshSeconds = 0.2},
	}

	GameData.PaidRandomItems = {
		RestrictedAttribute = "PaidRandomItemsRestricted",
		PolicyAttempts = 3,
		PolicyRetrySeconds = 2,
		PolicyRecheckSeconds = 60,
		PolicyRecheckAttempts = 5,
		LootColumnTitle = "Loot (1 per lift)",
		LuckNote = "Each Luck level shifts %.2f percentage points\nfrom the two cheapest drops to better loot in this zone.",
		MutationTitle = "Mutation (luck doesn't change it)",
		NormalMutationName = "Normal",
		LuckyLiftTitle = "Lucky Lift",
		ServerLuckTitle = "x%d Server Luck",
	}
	function GameData.PaidRandomItems.IsRestricted(player)
		return player:GetAttribute(GameData.PaidRandomItems.RestrictedAttribute) ~= false
	end

	GameData.Animations = {
		Hatch = {
			Category = "Hatch",
			GuiName = GameData.Eggs.GuiName,
			GameSkip = {Pass = "Fast Hatch", Attribute = "OwnsFastHatch", HatchCooldownSeconds = 1, FastHatchSpeed = GameData.Eggs.Animation.FastHatchSpeed},
			CompletionRemote = nil,
			EndSignal = "Hatch response table, then client reveal animation",
			NaturalDurationSeconds = GameData.Eggs.Animation.ShowSeconds,
			AutoDurationSeconds = GameData.Eggs.Animation.AutoShowSeconds,
			ServerRule = "server-timed hatch cooldown of 3 seconds, 1 second with Fast Hatch",
			Methods = {"Hide Visuals"},
			SourceFile = "EggController",
		},
		StrengthPopup = {
			Category = "Popup",
			GuiName = "StrengthPopupGui",
			GameSkip = nil,
			CompletionRemote = nil,
			EndSignal = "TrainingService StrengthGained event handled by StrengthPopupController",
			ServerRule = "client-only",
			Methods = {"Hide Visuals"},
			SourceFile = "StrengthPopupController (gui name from the spy log)",
		},
	}

	GameData.Progression = {
		Tutorial = {
			Category = "Tutorial",
			Steps = {
				{Order = 1, Id = "Strength", Action = "Train until Strength reaches StrengthTarget", StateSource = "TutorialService StateChanged Step and UpdateStrength", Completion = "Step changes to FirstLift"},
				{Order = 2, Id = "FirstLift", Action = "LiftService StartLift with ZoneId 1", StateSource = "TutorialService StateChanged Step", Completion = "Step changes to MoreLoot"},
				{Order = 3, Id = "MoreLoot", Action = "Keep lifting until LootTarget is reached", StateSource = "TutorialService StateChanged Step", Completion = "Step changes to Sell"},
				{Order = 4, Id = "Sell", Action = "StopLift then SellService SellAll", StateSource = "TutorialService StateChanged Step", Completion = "Step changes to BuyDumbbell or SaveMoney"},
				{Order = 5, Id = "SaveMoney", Action = "Earn Money up to DumbbellPrice", StateSource = "DataService UpdateMoney", Completion = "Step changes to BuyDumbbell"},
				{Order = 6, Id = "BuyDumbbell", Action = "ReportShopOpened Dumbbells then DumbbellShopService Buy DumbbellId", StateSource = "TutorialService StateChanged Step", Completion = "Step changes to NextZoneStrength"},
				{Order = 7, Id = "NextZoneStrength", Action = "Train until Strength reaches NextZoneStrengthTarget", StateSource = "DataService UpdateStrength", Completion = "Step changes to NextZoneLifts"},
				{Order = 8, Id = "NextZoneLifts", Action = "Lift in NextZoneId until NextZoneLiftTarget", StateSource = "TutorialService StateChanged Lifts", Completion = "Step changes to SaveUpgradeMoney"},
				{Order = 9, Id = "SaveUpgradeMoney", Action = "Earn Money up to UpgradePrice", StateSource = "DataService UpdateMoney", Completion = "Step changes to BuyUpgrade"},
				{Order = 10, Id = "BuyUpgrade", Action = "ReportShopOpened Upgrades then UpgradesService Buy Luck", StateSource = "TutorialService StateChanged Step", Completion = "Step changes to BuyPet"},
				{Order = 11, Id = "BuyPet", Action = "EggService Hatch EggId with amount 1", StateSource = "TutorialService StateChanged and Finished", Completion = "Finished event and Completed true"},
			},
			SkipMethod = "none for the player; SkipTutorial exists only as an admin Cmdr command",
			PermissionRule = "d",
			PermissionCondition = "normal completion in order",
			Cost = "none",
			RewardsLost = "none",
			ServerRule = "unknown, treated as enforced",
		},
		TrainingBoost = {
			Category = "Free Reward",
			Action = "TrainingBoostService Claim with the OfferId received in BoostOffered",
			StateSource = "TrainingBoostService BoostOffered",
			Completion = "offer expires after LifetimeSeconds",
			SkipMethod = "none",
			PermissionRule = "a",
			PermissionCondition = "offer is fresh and training is active",
			Cost = "none",
			RewardsLost = "none",
			ServerRule = "unknown, treated as enforced",
		},
		OfflineReward = {
			Category = "Free Reward",
			Action = "OfflineRewardService Claim",
			StateSource = "OfflineRewardService GetState (shape not visible)",
			Completion = "Claimed event",
			SkipMethod = "none",
			PermissionRule = "unverified",
			PermissionCondition = "state shape unknown",
			Cost = "none",
			RewardsLost = "none",
			ServerRule = "unknown, treated as enforced",
		},
	}

	local RemoteSchema = {}
	local function addRemote(key, service, folder, name, kind, params, minInterval, status, direction)
		RemoteSchema[key] = {
			path = {service, folder, name},
			service = service,
			folder = folder,
			name = name,
			kind = kind,
			params = params,
			minInterval = math.max(minInterval, 0.1),
			status = status,
			direction = direction or "Client>Server",
		}
	end
	addRemote("SetTraining", "TrainingService", "RF", "SetTraining", "RemoteFunction", {{name = "active", type = "boolean"}}, 0.5, "verified")
	addRemote("ClaimBoost", "TrainingBoostService", "RF", "Claim", "RemoteFunction", {{name = "offerId", type = "number"}}, 0.2, "verified")
	addRemote("StartLift", "LiftService", "RF", "StartLift", "RemoteFunction", {{name = "zoneId", type = "number"}}, 0.5, "verified")
	addRemote("SetAuto", "LiftService", "RF", "SetAuto", "RemoteFunction", {{name = "enabled", type = "boolean"}}, 0.5, "verified")
	addRemote("StopLift", "LiftService", "RF", "StopLift", "RemoteFunction", {}, 0.5, "verified")
	addRemote("Tap", "LiftService", "RE", "Tap", "RemoteEvent", {}, 1 / GameData.Lift.MaxTapsPerSecond, "verified")
	addRemote("SellAll", "SellService", "RF", "SellAll", "RemoteFunction", {}, 1, "verified")
	addRemote("ReportShopOpened", "TutorialService", "RF", "ReportShopOpened", "RemoteFunction", {{name = "shopName", type = "string", values = {"Dumbbells", "Upgrades"}}}, 1, "verified")
	addRemote("BuyDumbbell", "DumbbellShopService", "RF", "Buy", "RemoteFunction", {{name = "dumbbellId", type = "number"}}, 0.5, "verified")
	addRemote("EquipDumbbell", "DumbbellShopService", "RF", "Equip", "RemoteFunction", {{name = "dumbbellId", type = "number"}}, 0.5, "files")
	addRemote("BuyUpgrade", "UpgradesService", "RF", "Buy", "RemoteFunction", {{name = "upgradeId", type = "string", values = GameData.Upgrades.Order}}, 0.5, "verified")
	addRemote("TeleportToBase", "ZoneService", "RF", "TeleportToBase", "RemoteFunction", {}, 1, "verified")
	addRemote("TeleportToMyZone", "ZoneService", "RF", "TeleportToMyZone", "RemoteFunction", {}, 1, "verified")
	addRemote("TeleportToZone", "ZoneService", "RF", "TeleportToZone", "RemoteFunction", {{name = "zoneId", type = "number"}}, 1, "files")
	addRemote("TeleportToWorld", "ZoneService", "RF", "TeleportToWorld", "RemoteFunction", {{name = "worldIndex", type = "number"}}, 1, "files")
	addRemote("Hatch", "EggService", "RF", "Hatch", "RemoteFunction", {{name = "eggId", type = "string"}, {name = "amount", type = "number", values = GameData.Eggs.HatchAmounts}}, GameData.Eggs.HatchCooldownSeconds, "verified")
	RemoteSchema.Hatch.dynamicInterval = function()
		return GameData.Shop.GetHatchCooldown(LocalPlayer, GameData.Eggs.HatchCooldownSeconds)
	end
	addRemote("EquipBest", "PetService", "RF", "EquipBest", "RemoteFunction", {}, 1, "verified")
	addRemote("UnequipAll", "PetService", "RF", "UnequipAll", "RemoteFunction", {}, 1, "verified")
	addRemote("GetData", "DataService", "RF", "GetData", "RemoteFunction", {{name = "key", type = "string", values = {"Money", "Strength"}}}, 0.5, "files")
	addRemote("GetDumbbellState", "DumbbellShopService", "RF", "GetState", "RemoteFunction", {}, 0.5, "files")
	addRemote("GetUpgradesState", "UpgradesService", "RF", "GetState", "RemoteFunction", {}, 0.5, "files")
	addRemote("GetLootSnapshot", "LootInventoryService", "RF", "GetSnapshot", "RemoteFunction", {}, 0.5, "files")
	addRemote("GetTutorialState", "TutorialService", "RF", "GetState", "RemoteFunction", {}, 0.5, "files")
	addRemote("GetPetState", "PetService", "RF", "GetState", "RemoteFunction", {}, 0.5, "files")
	addRemote("OfflineClaim", "OfflineRewardService", "RF", "Claim", "RemoteFunction", {}, 1, "unverified")
	addRemote("LikeClaim", "LikeRewardService", "RF", "Claim", "RemoteFunction", {}, 1, "unverified")
	addRemote("SellOne", "SellService", "RF", "SellOne", "RemoteFunction", {{name = "itemKey", type = "string"}}, 1, "unverified")
	addRemote("DeletePet", "PetService", "RF", "Delete", "RemoteFunction", {{name = "uid", type = "string"}}, 1, "unverified")
	addRemote("UpdateMoney", "DataService", "RE", "UpdateMoney", "RemoteEvent", {{name = "money", type = "number"}}, 0.1, "verified", "Server>Client")
	addRemote("UpdateStrength", "DataService", "RE", "UpdateStrength", "RemoteEvent", {{name = "strength", type = "number"}}, 0.1, "verified", "Server>Client")
	addRemote("StrengthGained", "TrainingService", "RE", "StrengthGained", "RemoteEvent", {{name = "amount", type = "number"}}, 0.1, "verified", "Server>Client")
	addRemote("TrainingChanged", "TrainingService", "RE", "TrainingChanged", "RemoteEvent", {{name = "training", type = "boolean"}}, 0.1, "verified", "Server>Client")
	addRemote("BoostOffered", "TrainingBoostService", "RE", "BoostOffered", "RemoteEvent", {{name = "offerId", type = "number"}, {name = "multiplier", type = "number"}, {name = "lifetime", type = "number"}, {name = "fourth", type = "number"}}, 0.1, "partially verified", "Server>Client")
	addRemote("TutorialStateChanged", "TutorialService", "RE", "StateChanged", "RemoteEvent", {{name = "state", type = "table"}}, 0.1, "verified", "Server>Client")
	addRemote("TutorialFinished", "TutorialService", "RE", "Finished", "RemoteEvent", {}, 0.1, "verified", "Server>Client")
	addRemote("AttemptStarted", "LiftService", "RE", "AttemptStarted", "RemoteEvent", {{name = "attempt", type = "table"}}, 0.1, "partially verified", "Server>Client")
	addRemote("LiftSucceeded", "LiftService", "RE", "LiftSucceeded", "RemoteEvent", {{name = "result", type = "table"}}, 0.1, "partially verified", "Server>Client")
	addRemote("LiftFailed", "LiftService", "RE", "LiftFailed", "RemoteEvent", {{name = "result", type = "table"}}, 0.1, "partially verified", "Server>Client")
	addRemote("LiftEnded", "LiftService", "RE", "LiftEnded", "RemoteEvent", {{name = "reason", type = "string"}}, 0.1, "partially verified", "Server>Client")
	addRemote("AutoChanged", "LiftService", "RE", "AutoChanged", "RemoteEvent", {{name = "enabled", type = "boolean"}}, 0.1, "verified", "Server>Client")
	addRemote("InventoryChanged", "LootInventoryService", "RE", "InventoryChanged", "RemoteEvent", {{name = "snapshot", type = "table"}}, 0.1, "verified", "Server>Client")
	addRemote("Sold", "SellService", "RE", "Sold", "RemoteEvent", {{name = "money", type = "number"}, {name = "count", type = "number"}}, 0.1, "partially verified", "Server>Client")
	addRemote("DumbbellStateChanged", "DumbbellShopService", "RE", "StateChanged", "RemoteEvent", {{name = "state", type = "table"}}, 0.1, "verified", "Server>Client")
	addRemote("UpgradesStateChanged", "UpgradesService", "RE", "StateChanged", "RemoteEvent", {{name = "state", type = "table"}}, 0.1, "verified", "Server>Client")
	addRemote("PetStateChanged", "PetService", "RE", "StateChanged", "RemoteEvent", {{name = "state", type = "table"}}, 0.1, "partially verified", "Server>Client")

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				local active = false
				pcall(function()
					active = isActive()
				end)
				if active then
					pcall(fn)
				end
				local interval = 0.5
				pcall(function()
					interval = intervalFn()
				end)
				task.wait(math.max(interval, 0.05))
			end
		end)
	end

	local function resolve(root, ...)
		local node = root
		for _, childName in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(childName)
			if node == nil then
				return nil
			end
		end
		return node
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if humanoid and rootPart and humanoid.Health > 0 then
			return character, humanoid, rootPart
		end
		return nil
	end

	local notifyTimes = {}
	local function notifyOnce(key, title, content, cooldown)
		local now = os.clock()
		local last = notifyTimes[key]
		if last and now - last < (cooldown or 30) then
			return
		end
		notifyTimes[key] = now
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = 4})
		end)
	end

	local function formatNumber(value)
		if value ~= value then
			return "NaN"
		end
		if value == math.huge or value == -math.huge then
			return "inf"
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local text = string.format("%.2f", value)
		local integerPart, fractionPart = string.match(text, "^(-?%d+)%.(%d+)$")
		if not integerPart then
			return text
		end
		local sign = ""
		if string.sub(integerPart, 1, 1) == "-" then
			sign = "-"
			integerPart = string.sub(integerPart, 2)
		end
		local reversed = (string.gsub(string.reverse(integerPart), "(%d%d%d)", "%1,"))
		integerPart = (string.gsub(string.reverse(reversed), "^,", ""))
		fractionPart = (string.gsub(fractionPart, "0+$", ""))
		if fractionPart ~= "" then
			return sign .. integerPart .. "." .. fractionPart
		end
		return sign .. integerPart
	end

	local function flatDistance(first, second)
		return Vector2.new(first.X - second.X, first.Z - second.Z).Magnitude
	end

	local ActionFlag = {
		Tutorial = "AutoTutorial",
		Train = "AutoTrain",
		Lift = "AutoLift",
		Sell = "AutoSell",
		BuyDumbbell = "AutoBuyDumbbell",
		BuyUpgrade = "AutoUpgrade",
		Hatch = "AutoHatch",
		EquipBest = "AutoEquipBest",
		ClaimBoost = "AutoClaimBoost",
	}
	local ChainOrder = {"Tutorial", "Sell", "BuyDumbbell", "BuyUpgrade", "Hatch", "Lift", "Train"}
	local MasterChain = {
		Tutorial = true, Sell = true, BuyDumbbell = true, BuyUpgrade = true, Hatch = true, Lift = true,
		Train = true, EquipBest = true, ClaimBoost = true,
	}

	local function isEnabled(actionName)
		local flagName = ActionFlag[actionName]
		if flagName and FarmState.Flags[flagName] then
			return true
		end
		return FarmState.Flags.AutoProgress == true and MasterChain[actionName] == true
	end

	local Live = {
		Money = 0,
		Strength = 0,
		Owned = {[1] = true},
		Equipped = 1,
		Levels = {Luck = 0, SellPrice = 0, TrainingSpeed = 0, WalkSpeed = 0},
		TutorialStep = nil,
		TutorialCompleted = nil,
		TutorialLifts = 0,
		LiftActive = false,
		LiftZone = nil,
		LiftAuto = false,
		LiftSucceeded = 0,
		LiftSuccessAt = 0,
		Training = false,
		LastGainAt = 0,
		LootCount = 0,
		LootValue = 0,
		PetCount = 0,
		PetEquipped = 0,
		PetMaxStored = GameData.Pets.MaxStored,
		PetRevision = -1,
		PetAppliedRevision = -2,
		BoostOffers = {},
		LastSellAt = -1000,
		SoldAt = 0,
		HatchedCount = 0,
		BoostsClaimed = 0,
		Synced = false,
	}

	local function isTrainingNow()
		return Live.Training and os.clock() - Live.LastGainAt < 4
	end

	local Runtime = {ServicesRoot = nil}
	local Gate = {lastFired = {}, cache = {}}

	function Gate.getRemote(key)
		local schema = RemoteSchema[key]
		if not schema or not Runtime.ServicesRoot then
			return nil
		end
		local cached = Gate.cache[key]
		if cached and cached.Parent then
			return cached
		end
		local node = resolve(Runtime.ServicesRoot, schema.service, schema.folder, schema.name)
		Gate.cache[key] = node
		return node
	end

	function Gate.fire(key, ...)
		local schema = RemoteSchema[key]
		if not schema then
			return false, "unknown"
		end
		if schema.status == "unverified" then
			return false, "unverified"
		end
		local remote = Gate.getRemote(key)
		if not remote then
			notifyOnce("missing_" .. key, "Missing remote", schema.service .. "." .. schema.name, 60)
			return false, "missing"
		end
		local interval = schema.minInterval
		if schema.dynamicInterval then
			interval = math.max(0.1, schema.dynamicInterval())
		end
		local now = os.clock()
		local last = Gate.lastFired[key]
		if last and now - last < interval then
			return false, "rate"
		end
		Gate.lastFired[key] = now
		local args = table.pack(...)
		if remote:IsA("RemoteFunction") then
			local finished = false
			local callOk = false
			local callResult = nil
			task.spawn(function()
				local success, value = pcall(function()
					return remote:InvokeServer(table.unpack(args, 1, args.n))
				end)
				callOk = success
				callResult = value
				finished = true
			end)
			local waited = 0
			while not finished and waited < InvokeTimeout and not unloaded do
				task.wait(0.05)
				waited = waited + 0.05
			end
			if not finished then
				return false, "timeout"
			end
			return callOk, callResult
		end
		local success, err = pcall(function()
			remote:FireServer(table.unpack(args, 1, args.n))
		end)
		return success, err
	end

	local CharacterController = {equippedByScript = false}

	function CharacterController.findDumbbell()
		local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
		local character = LocalPlayer.Character
		for _, container in ipairs({character, backpack}) do
			if container then
				for _, child in ipairs(container:GetChildren()) do
					if child:IsA("Tool") and child:GetAttribute("ItemType") == "Dumbbell" then
						return child
					end
				end
			end
		end
		return nil
	end

	function CharacterController.equipDumbbell()
		local character, humanoid = getCharacter()
		if not character then
			return false
		end
		local tool = CharacterController.findDumbbell()
		if not tool then
			return false
		end
		if tool.Parent ~= character then
			humanoid:EquipTool(tool)
			CharacterController.equippedByScript = true
		end
		return true
	end

	function CharacterController.unequipTools()
		local character, humanoid = getCharacter()
		if character then
			humanoid:UnequipTools()
		end
	end

	onCleanup(function()
		if CharacterController.equippedByScript then
			CharacterController.unequipTools()
		end
	end)

	local Movement = {token = 0, tween = nil, delayCredit = false, marker = nil}

	function Movement.cancelTween()
		if Movement.tween then
			pcall(function()
				Movement.tween:Cancel()
				Movement.tween:Destroy()
			end)
			Movement.tween = nil
		end
	end

	function Movement.cancel()
		Movement.token = Movement.token + 1
		Movement.cancelTween()
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
	end

	onCleanup(function()
		Movement.cancel()
	end)

	function Movement.groundOffset()
		local character, humanoid, rootPart = getCharacter()
		if not character then
			return 3
		end
		if humanoid.RigType == Enum.HumanoidRigType.R15 then
			return humanoid.HipHeight + rootPart.Size.Y / 2 + 1
		end
		local leg = character:FindFirstChild("Left Leg")
		local legHeight = leg and leg.Size.Y or 2
		return legHeight + rootPart.Size.Y / 2 + 1
	end

	function Movement.ensureMarker()
		if Movement.marker and Movement.marker.Parent then
			return Movement.marker
		end
		local part = Instance.new("Part")
		part.Name = "LifeForLootDestination"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(1.2, 1.2, 1.2)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(80, 220, 255)
		part.Transparency = 1
		part.Parent = Workspace
		Movement.marker = part
		return part
	end

	function Movement.showMarker(position)
		if not FarmState.Flags.ShowDestinationMarker then
			return
		end
		local marker = Movement.ensureMarker()
		marker.Position = position
		marker.Transparency = 0.2
	end

	function Movement.hideMarker()
		if Movement.marker and Movement.marker.Parent then
			Movement.marker.Transparency = 1
		end
	end

	onCleanup(function()
		if Movement.marker then
			pcall(function()
				Movement.marker:Destroy()
			end)
			Movement.marker = nil
		end
	end)

	function Movement.postMoveWait(isCancelled)
		local waited = 0
		while waited < PostMoveDelay do
			if isCancelled() then
				return
			end
			task.wait(0.1)
			waited = waited + 0.1
		end
		Movement.delayCredit = true
	end

	function Movement.walkTo(position, arrival, timeout, isCancelled)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return false
		end
		local startedAt = os.clock()
		local lastIssue = 0
		local waypoints = nil
		if FarmState.Flags.UsePathfinding then
			local path = PathfindingService:CreatePath()
			local computed = pcall(function()
				path:ComputeAsync(rootPart.Position, position)
			end)
			if computed and path.Status == Enum.PathStatus.Success then
				waypoints = path:GetWaypoints()
			end
		end
		local index = 1
		while not isCancelled() do
			local _, currentHumanoid, currentRoot = getCharacter()
			if not currentRoot then
				return false
			end
			if flatDistance(currentRoot.Position, position) <= arrival then
				return true
			end
			if os.clock() - startedAt > timeout then
				return false
			end
			local goal = position
			if waypoints then
				local waypoint = waypoints[index]
				if waypoint then
					goal = waypoint.Position
					if flatDistance(currentRoot.Position, goal) <= 3 then
						index = index + 1
						lastIssue = 0
					end
				else
					waypoints = nil
				end
			end
			if os.clock() - lastIssue > 1.5 then
				currentHumanoid:MoveTo(goal)
				lastIssue = os.clock()
			end
			task.wait(0.1)
		end
		return false
	end

	function Movement.tweenTo(position, isCancelled)
		while not isCancelled() do
			local _, humanoid, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			local offset = position - rootPart.Position
			local remaining = offset.Magnitude
			if remaining < 0.5 then
				return true
			end
			local speed = math.max(humanoid.WalkSpeed, 1) * FarmState.Numbers.TweenSpeedMultiplier
			local stepDistance = math.min(remaining, speed)
			local duration = stepDistance / speed
			local target = rootPart.Position + offset.Unit * stepDistance
			Movement.cancelTween()
			local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(target)})
			Movement.tween = tween
			tween:Play()
			local startedAt = os.clock()
			while os.clock() - startedAt < duration + 0.2 do
				if isCancelled() then
					Movement.cancelTween()
					return false
				end
				if tween.PlaybackState == Enum.PlaybackState.Completed then
					break
				end
				task.wait(0.05)
			end
			Movement.cancelTween()
		end
		return false
	end

	function Movement.moveTo(position, options)
		options = options or {}
		local token = Movement.token
		local function isCancelled()
			if unloaded or token ~= Movement.token then
				return true
			end
			if options.alive and not options.alive() then
				return true
			end
			return getCharacter() == nil
		end
		local character, humanoid, rootPart = getCharacter()
		if not character then
			return false
		end
		local method = options.method or FarmState.Selections.MovementMethod
		local arrival = options.arrival or FarmState.Numbers.ArrivalDistance
		local timeout = options.timeout or FarmState.Numbers.MoveTimeout
		Movement.delayCredit = false
		local raised = position + Vector3.new(0, Movement.groundOffset(), 0)
		local success = false
		if method == "Teleport" then
			rootPart.CFrame = CFrame.new(raised)
			success = true
			Movement.postMoveWait(isCancelled)
		elseif method == "Tween" then
			success = Movement.tweenTo(raised, isCancelled)
			if success then
				Movement.postMoveWait(isCancelled)
			end
		else
			success = Movement.walkTo(position, arrival, timeout, isCancelled)
			if not success and not isCancelled() then
				success = Movement.tweenTo(raised, isCancelled)
				if success then
					Movement.postMoveWait(isCancelled)
				end
			end
		end
		return success and not isCancelled()
	end

	local Sequencer = {queue = {}, running = nil, origin = nil}

	function Sequencer.effectivePriority(job)
		local value = job.priority
		if value < 200 then
			value = value + math.min(90, (os.clock() - job.submittedAt) * 3)
		end
		return value + (job.bias or 0)
	end

	function Sequencer.contains(owner, target)
		if Sequencer.running and Sequencer.running.owner == owner and Sequencer.running.target == target then
			return true
		end
		for _, job in ipairs(Sequencer.queue) do
			if job.owner == owner and job.target == target then
				return true
			end
		end
		return false
	end

	function Sequencer.submit(job)
		if Sequencer.contains(job.owner, job.target) then
			return false
		end
		job.submittedAt = os.clock()
		table.insert(Sequencer.queue, job)
		local running = Sequencer.running
		if running and job.priority >= 300 and running.priority < job.priority then
			running.cancelled = true
			running.requeued = true
			Movement.cancel()
		end
		return true
	end

	function Sequencer.removeOwner(owner)
		for index = #Sequencer.queue, 1, -1 do
			if Sequencer.queue[index].owner == owner then
				table.remove(Sequencer.queue, index)
			end
		end
	end

	function Sequencer.clear()
		table.clear(Sequencer.queue)
	end

	function Sequencer.cancelRunning()
		if Sequencer.running then
			Sequencer.running.cancelled = true
			Sequencer.running.requeued = false
		end
		Movement.cancel()
	end

	function Sequencer.isAlive(job)
		if unloaded or job.cancelled then
			return false
		end
		if job.holdType and #Sequencer.queue > 0 then
			return false
		end
		return true
	end

	function Sequencer.pick()
		local best = nil
		local bestIndex = nil
		local bestValue = -1
		for index, job in ipairs(Sequencer.queue) do
			local value = Sequencer.effectivePriority(job)
			if value > bestValue then
				best = job
				bestIndex = index
				bestValue = value
			end
		end
		if best then
			table.remove(Sequencer.queue, bestIndex)
		end
		return best
	end

	function Sequencer.execute(job)
		Sequencer.running = job
		job.cancelled = false
		Movement.delayCredit = false
		FarmState.CurrentAction = job.owner
		if job.moves and not Sequencer.origin then
			local _, _, rootPart = getCharacter()
			if rootPart then
				Sequencer.origin = rootPart.Position
			end
		end
		local finished = false
		local startedAt = os.clock()
		task.spawn(function()
			pcall(job.run, function()
				return Sequencer.isAlive(job)
			end)
			finished = true
		end)
		while not finished do
			task.wait(0.1)
			if unloaded or os.clock() - startedAt > JobTimeout then
				job.cancelled = true
				Movement.cancel()
				break
			end
			if job.moves and getCharacter() == nil then
				job.cancelled = true
			end
		end
		Sequencer.running = nil
		FarmState.CurrentAction = "Idle"
		if job.requeued and not job.requeuedOnce and not unloaded then
			job.requeuedOnce = true
			job.requeued = false
			job.cancelled = false
			job.submittedAt = os.clock()
			table.insert(Sequencer.queue, job)
		end
		if Movement.delayCredit then
			Movement.delayCredit = false
			return
		end
		local waited = 0
		while waited < ActionDelay do
			if unloaded or getCharacter() == nil then
				return
			end
			task.wait(0.1)
			waited = waited + 0.1
		end
	end

	setLoop("ActionSequencer", function()
		return Sequencer.running == nil and #Sequencer.queue > 0
	end, function()
		return 0.1
	end, function()
		local job = Sequencer.pick()
		if job then
			Sequencer.execute(job)
		end
	end)

	onCleanup(function()
		Sequencer.clear()
		Sequencer.cancelRunning()
	end)

	local Jobs = {}

	function Jobs.fire(key, ...)
		local ok, result = Gate.fire(key, ...)
		Movement.delayCredit = false
		return ok, result
	end

	function Jobs.sleep(seconds, alive)
		local waited = 0
		while waited < seconds do
			if not alive() then
				return false
			end
			task.wait(0.1)
			waited = waited + 0.1
		end
		return true
	end

	function Jobs.waitUntil(condition, seconds, alive)
		local waited = 0
		while waited < seconds do
			if condition() then
				return true
			end
			if not alive() then
				return false
			end
			task.wait(0.1)
			waited = waited + 0.1
		end
		return condition()
	end

	function Jobs.endLift(alive)
		if not Live.LiftActive then
			return true
		end
		for _ = 1, 4 do
			if not alive() then
				return false
			end
			Jobs.fire("StopLift")
			if Jobs.waitUntil(function()
				return not Live.LiftActive
			end, 0.8, alive) then
				return true
			end
		end
		return not Live.LiftActive
	end

	function Jobs.endTraining(alive)
		if not isTrainingNow() then
			return true
		end
		CharacterController.unequipTools()
		if Jobs.waitUntil(function()
			return not isTrainingNow()
		end, 1.5, alive) then
			return true
		end
		Jobs.fire("SetTraining", false)
		Live.Training = false
		return true
	end

	function Jobs.serverTeleport(alive, key, ...)
		local ok, result = Jobs.fire(key, ...)
		local accepted = ok and (type(result) ~= "table" or result.Success ~= false or result.Reason == "AlreadyThere")
		if accepted then
			Movement.postMoveWait(alive)
			return true
		end
		return false
	end

	function Jobs.teleportToZone(alive, zone)
		local worldIndex = GameData.World.GetCurrent(LocalPlayer)
		if GameData.Zones.GetMyZoneId(Live.Strength, worldIndex) == zone.Id and Jobs.serverTeleport(alive, "TeleportToMyZone") then
			return true
		end
		return Jobs.serverTeleport(alive, "TeleportToZone", zone.Id)
	end

	function Jobs.reach(target, within, alive, standPosition)
		local function distance()
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return math.huge
			end
			if typeof(target) == "Instance" then
				return GameData.World.GetFlatDistanceToPart(target, rootPart.Position)
			end
			return flatDistance(rootPart.Position, target)
		end
		if distance() <= within then
			return true
		end
		local destination = standPosition
		if not destination then
			destination = typeof(target) == "Instance" and target.Position or target
		end
		Movement.moveTo(destination, {arrival = math.max(within - 2, 1), alive = alive})
		return distance() <= within + 1
	end

	function Jobs.basePart(partName)
		local base = GameData.World.FindChild(GameData.World.GetCurrent(LocalPlayer), GameData.World.BaseFolderName)
		local part = base and base:FindFirstChild(partName) or nil
		if part and part:IsA("BasePart") then
			return part
		end
		return nil
	end

	function Jobs.zoneParts(zoneId)
		local zone = GameData.Zones.Get(zoneId)
		if not zone then
			return nil, nil
		end
		local zonesFolder = GameData.World.FindChild(zone.WorldIndex, GameData.World.ZonesFolderName)
		local model = zonesFolder and zonesFolder:FindFirstChild(GameData.World.GetZoneModelName(zone.LocalId)) or nil
		if not model then
			return nil, nil
		end
		local pad = model:FindFirstChild(GameData.World.ItemPadName)
		local stand = model:FindFirstChild(GameData.World.StandPointName)
		if pad and pad:IsA("BasePart") then
			return pad, (stand and stand:IsA("BasePart")) and stand or nil
		end
		return nil, nil
	end

	function Jobs.goToShop(partName, alive)
		if not Jobs.endLift(alive) then
			return false
		end
		Jobs.endTraining(alive)
		local part = Jobs.basePart(partName)
		if part and Jobs.reach(part, GameData.World.PromptMaxDistance, alive) then
			return true
		end
		if not Jobs.serverTeleport(alive, "TeleportToBase") then
			return false
		end
		part = Jobs.basePart(partName)
		if not part then
			return false
		end
		return Jobs.reach(part, GameData.World.PromptMaxDistance, alive)
	end

	function Jobs.sellAll(alive)
		if not Jobs.goToShop(GameData.World.SellerName, alive) or not alive() then
			return false
		end
		local ok, result = Jobs.fire("SellAll")
		Live.LastSellAt = os.clock()
		return ok and type(result) == "table"
	end

	function Jobs.buyDumbbell(alive, dumbbellId, reportTutorial)
		local dumbbell = GameData.Dumbbells.Get(dumbbellId)
		if not dumbbell or Live.Money < dumbbell.Price then
			return false
		end
		if not Jobs.goToShop(GameData.World.DumbbellShopName, alive) or not alive() then
			return false
		end
		if reportTutorial then
			Jobs.fire("ReportShopOpened", "Dumbbells")
			Jobs.sleep(1.1, alive)
		end
		local ok, result = Jobs.fire("BuyDumbbell", dumbbellId)
		if not ok or type(result) ~= "table" then
			return false
		end
		Jobs.sleep(0.6, alive)
		if Live.Owned[dumbbellId] and Live.Equipped ~= dumbbellId then
			Jobs.fire("EquipDumbbell", dumbbellId)
		end
		return Live.Owned[dumbbellId] == true
	end

	function Jobs.buyUpgrade(alive, upgradeId, reportTutorial)
		local level = Live.Levels[upgradeId] or 0
		local cost = GameData.Upgrades.GetCost(upgradeId, level + 1)
		if not cost or Live.Money < cost then
			return false
		end
		if not Jobs.goToShop(GameData.World.UpgradesShopName, alive) or not alive() then
			return false
		end
		if reportTutorial then
			Jobs.fire("ReportShopOpened", "Upgrades")
			Jobs.sleep(1.1, alive)
		end
		local ok, result = Jobs.fire("BuyUpgrade", upgradeId)
		return ok and type(result) == "table"
	end

	function Jobs.hatch(alive, eggId, amount)
		local egg = GameData.Eggs.Get(eggId)
		if not egg or not egg.Price or GameData.Eggs.IsRobux(eggId) then
			return false
		end
		if Live.Money < egg.Price * amount then
			return false
		end
		if GameData.World.GetCurrent(LocalPlayer) ~= egg.WorldIndex then
			return false
		end
		local model = GameData.Eggs.GetModel(egg)
		if not model then
			return false
		end
		if not Jobs.endLift(alive) then
			return false
		end
		Jobs.endTraining(alive)
		if not alive() then
			return false
		end
		if not Jobs.reach(model:GetPivot().Position, GameData.Eggs.CardDistance - 2, alive) then
			return false
		end
		local ok, result = Jobs.fire("Hatch", egg.Id, amount)
		if ok and type(result) == "table" and result.Success == true then
			Live.HatchedCount = Live.HatchedCount + 1
			return true
		end
		if type(result) == "table" and result.Reason then
			notifyOnce("hatch_" .. tostring(result.Reason), "Hatch", tostring(result.Reason), 20)
		end
		return false
	end

	function Jobs.pickLiftZone(forcedZoneId)
		local worldIndex = GameData.World.GetCurrent(LocalPlayer)
		local range = GameData.Zones.WorldRange[worldIndex]
		if not range then
			return nil
		end
		if forcedZoneId then
			local zone = GameData.Zones.Get(forcedZoneId)
			if zone and zone.WorldIndex == worldIndex and Live.Strength >= zone.ManualLiftFrom then
				return zone
			end
			return nil
		end
		local mode = FarmState.Selections.LiftZone
		if mode == "Best Zone" then
			local bestZone = GameData.Zones.Get(GameData.Zones.GetMyZoneId(Live.Strength, worldIndex))
			if bestZone and Live.Strength >= bestZone.ManualLiftFrom then
				return bestZone
			end
			return nil
		end
		local chosen = nil
		for zoneId = range.First, range.Last do
			local zone = GameData.Zones.Get(zoneId)
			if mode == "Highest Auto" then
				if Live.Strength >= zone.AutoLiftFrom then
					chosen = zone
				end
			elseif mode == "Highest Manual" then
				if Live.Strength >= zone.ManualLiftFrom then
					chosen = zone
				end
			else
				local selectedId = tonumber(string.match(mode, "^Zone (%d+)"))
				if selectedId == zoneId and Live.Strength >= zone.ManualLiftFrom then
					chosen = zone
				end
			end
		end
		if not chosen and mode == "Highest Auto" then
			for zoneId = range.First, range.Last do
				local zone = GameData.Zones.Get(zoneId)
				if Live.Strength >= zone.ManualLiftFrom then
					chosen = zone
				end
			end
		end
		return chosen
	end

	function Jobs.liftUntil(alive, zoneId, untilFn, maxSeconds)
		local zone = GameData.Zones.Get(zoneId)
		if not zone or zone.WorldIndex ~= GameData.World.GetCurrent(LocalPlayer) then
			return false
		end
		if Live.Strength < zone.ManualLiftFrom then
			notifyOnce("tooweak", "Lift", GameData.Lift.TooWeak.Text, 30)
			return false
		end
		Jobs.endTraining(alive)
		if not (Live.LiftActive and Live.LiftZone == zoneId) then
			if not Jobs.endLift(alive) then
				return false
			end
			local pad, stand = Jobs.zoneParts(zoneId)
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			local startRange = GameData.Lift.StartDistance - 2
			local near = pad ~= nil and GameData.World.GetFlatDistanceToPart(pad, rootPart.Position) <= startRange
			if not near then
				Jobs.teleportToZone(alive, zone)
				local _, _, currentRoot = getCharacter()
				if not currentRoot then
					return false
				end
				if pad and GameData.World.GetFlatDistanceToPart(pad, currentRoot.Position) > GameData.Lift.StartDistance then
					Jobs.reach(pad, startRange, alive, stand and stand.Position or nil)
				end
			end
			if not alive() then
				return false
			end
			local ok, result = Jobs.fire("StartLift", zoneId)
			local accepted = ok and (type(result) ~= "table" or result.Success ~= false)
			if not accepted then
				if type(result) == "table" and result.Reason then
					notifyOnce("startlift", "Lift", tostring(result.Reason), 10)
				end
				return false
			end
			if not Jobs.waitUntil(function()
				return Live.LiftActive and Live.LiftZone == zoneId
			end, 3, alive) then
				return false
			end
		end
		local useAuto = Live.Strength >= zone.AutoLiftFrom or GameData.Shop.HasAutoTap(LocalPlayer)
		if useAuto and not Live.LiftAuto then
			Jobs.fire("SetAuto", true)
		end
		local startedAt = os.clock()
		while alive() and Live.LiftActive and Live.LiftZone == zoneId and os.clock() - startedAt < maxSeconds do
			if untilFn and untilFn() then
				return true
			end
			if not useAuto then
				Jobs.fire("Tap")
				task.wait(1 / GameData.Lift.MaxTapsPerSecond)
			else
				task.wait(0.25)
			end
		end
		return untilFn ~= nil and untilFn() or false
	end

	function Jobs.trainUntil(alive, untilFn, maxSeconds)
		if not Jobs.endLift(alive) then
			return false
		end
		if not CharacterController.equipDumbbell() then
			return false
		end
		Jobs.waitUntil(isTrainingNow, 2.5, alive)
		if not isTrainingNow() then
			Jobs.fire("SetTraining", true)
		end
		local startedAt = os.clock()
		while alive() and os.clock() - startedAt < maxSeconds do
			if untilFn and untilFn() then
				return true
			end
			task.wait(0.5)
		end
		return untilFn ~= nil and untilFn() or false
	end

	function Jobs.maxOwnedDumbbell()
		local maxOwned = 1
		for dumbbellId in pairs(Live.Owned) do
			maxOwned = math.max(maxOwned, dumbbellId)
		end
		return maxOwned
	end

	function Jobs.nextPurchaseCost()
		local best = nil
		local function consider(cost)
			if cost and (best == nil or cost < best) then
				best = cost
			end
		end
		if isEnabled("BuyDumbbell") then
			local nextDumbbell = GameData.Dumbbells.GetNext(Jobs.maxOwnedDumbbell(), GameData.World.GetHighestVisited(LocalPlayer))
			if nextDumbbell then
				consider(nextDumbbell.Price)
			end
		end
		if isEnabled("BuyUpgrade") then
			for _, upgradeId in ipairs(GameData.Upgrades.Order) do
				consider(GameData.Upgrades.GetCost(upgradeId, (Live.Levels[upgradeId] or 0) + 1))
			end
		end
		return best
	end

	function Jobs.pickUpgrade()
		local target = FarmState.Selections.UpgradeTarget
		local candidates = GameData.Upgrades.Order
		if target ~= "Auto" and GameData.Upgrades.IsUpgradeId(target) then
			candidates = {target}
		end
		for _, upgradeId in ipairs(candidates) do
			local level = Live.Levels[upgradeId] or 0
			local cost = GameData.Upgrades.GetCost(upgradeId, level + 1)
			if cost and Live.Money >= cost then
				return upgradeId
			end
		end
		return nil
	end

	function Jobs.chooseHatchAmount()
		local desired = tonumber(FarmState.Selections.HatchAmount) or 1
		if GameData.Eggs.IsHatchAmount(desired) and GameData.Shop.CanHatchAmount(LocalPlayer, desired) then
			return desired
		end
		return 1
	end

	function Jobs.eggTopRarity(egg)
		local best = 0
		for _, entry in ipairs(egg.Pets) do
			local pet = GameData.Pets.Get(entry.PetId)
			if pet then
				best = math.max(best, GameData.Rarities.Position[pet.Rarity] or 0)
			end
		end
		return best
	end

	function Jobs.pickEgg(amount)
		local world = GameData.World.GetCurrent(LocalPlayer)
		local minimum = GameData.Rarities.Position[FarmState.Selections.MinimumRarity] or 1
		local selected = FarmState.Selections.EggTarget
		local best = nil
		for _, egg in ipairs(GameData.Eggs.List) do
			if egg.Price and egg.WorldIndex == world and Live.Money >= egg.Price * amount then
				if selected == "Auto" then
					if Jobs.eggTopRarity(egg) >= minimum and (best == nil or egg.Price > best.Price) then
						best = egg
					end
				elseif egg.Id == selected then
					best = egg
				end
			end
		end
		return best
	end

	function Jobs.shouldSell()
		if Live.LootCount <= 0 or os.clock() - Live.LastSellAt < StallTimeout then
			return false
		end
		local target = Jobs.nextPurchaseCost()
		if target and Live.Money < target and Live.Money + Live.LootValue >= target then
			return true
		end
		return os.clock() - Live.LastSellAt >= JobTimeout
	end

	function Jobs.needMoney()
		local target = Jobs.nextPurchaseCost()
		return target ~= nil and Live.Money + Live.LootValue < target
	end

	local Tutorial = {attempts = {}, paused = {}, Steps = {}}

	function Tutorial.pending()
		return FarmState.Flags.AutoTutorial or FarmState.Flags.AutoProgress
	end

	function Tutorial.active()
		return Tutorial.pending() and Live.TutorialCompleted == false and Live.TutorialStep ~= nil and not Tutorial.paused[Live.TutorialStep]
	end

	function Tutorial.signature()
		return table.concat({tostring(Live.TutorialStep), tostring(Live.Strength), tostring(Live.Money), tostring(Live.TutorialLifts), tostring(Live.LiftSucceeded)}, "|")
	end

	local tutorialData = GameData.Tutorial

	local function stepChanged(startStep)
		return function()
			return Live.TutorialStep ~= startStep or Live.TutorialCompleted == true
		end
	end

	Tutorial.Steps.Strength = function(alive)
		Jobs.trainUntil(alive, function()
			return Live.Strength >= tutorialData.StrengthTarget
		end, JobTimeout - 10)
	end
	Tutorial.Steps.FirstLift = function(alive)
		Jobs.liftUntil(alive, tutorialData.ZoneId, stepChanged("FirstLift"), JobTimeout - 10)
	end
	Tutorial.Steps.MoreLoot = function(alive)
		Jobs.liftUntil(alive, tutorialData.ZoneId, stepChanged("MoreLoot"), JobTimeout - 10)
	end
	Tutorial.Steps.Sell = function(alive)
		Jobs.sellAll(alive)
	end
	Tutorial.Steps.SaveMoney = function(alive)
		Jobs.liftUntil(alive, tutorialData.ZoneId, function()
			return Live.Money >= tutorialData.DumbbellPrice or Live.TutorialStep ~= "SaveMoney"
		end, JobTimeout - 10)
	end
	Tutorial.Steps.BuyDumbbell = function(alive)
		Jobs.buyDumbbell(alive, tutorialData.DumbbellId, true)
	end
	Tutorial.Steps.NextZoneStrength = function(alive)
		Jobs.trainUntil(alive, function()
			return Live.Strength >= tutorialData.NextZoneStrengthTarget
		end, JobTimeout - 10)
	end
	Tutorial.Steps.NextZoneLifts = function(alive)
		Jobs.liftUntil(alive, tutorialData.NextZoneId, stepChanged("NextZoneLifts"), JobTimeout - 10)
	end
	Tutorial.Steps.SaveUpgradeMoney = function(alive)
		Jobs.liftUntil(alive, tutorialData.NextZoneId, function()
			return Live.Money >= tutorialData.UpgradePrice or Live.TutorialStep ~= "SaveUpgradeMoney"
		end, JobTimeout - 10)
	end
	Tutorial.Steps.BuyUpgrade = function(alive)
		Jobs.buyUpgrade(alive, tutorialData.UpgradeId, true)
	end
	Tutorial.Steps.BuyPet = function(alive)
		if Live.Money < tutorialData.EggPrice then
			Jobs.liftUntil(alive, tutorialData.NextZoneId, function()
				return Live.Money >= tutorialData.EggPrice
			end, JobTimeout - 10)
		else
			Jobs.hatch(alive, tutorialData.EggId, 1)
		end
	end

	function Tutorial.run(alive)
		local step = Live.TutorialStep
		local handler = step and Tutorial.Steps[step] or nil
		if not handler then
			return
		end
		local before = Tutorial.signature()
		handler(alive)
		task.wait(0.5)
		if Tutorial.signature() == before then
			Tutorial.attempts[step] = (Tutorial.attempts[step] or 0) + 1
			if Tutorial.attempts[step] >= MaxStepAttempts then
				Tutorial.paused[step] = true
				notifyOnce("tutorial_pause_" .. step, "Progress Skip", "Tutorial step " .. step .. " did not progress. Toggle Auto Tutorial off and on to retry.", 5)
			end
		else
			Tutorial.attempts[step] = 0
		end
	end

	function Tutorial.reset()
		table.clear(Tutorial.attempts)
		table.clear(Tutorial.paused)
	end

	local Actions = {}
	local ActionByName = {}
	local function addAction(definition)
		table.insert(Actions, definition)
		ActionByName[definition.name] = definition
	end

	addAction({
		name = "Tutorial",
		priority = 200,
		canRun = function()
			return Tutorial.active()
		end,
		run = Tutorial.run,
	})
	addAction({
		name = "Sell",
		priority = 100,
		canRun = function()
			return isEnabled("Sell") and Jobs.shouldSell()
		end,
		run = function(alive)
			Jobs.sellAll(alive)
		end,
	})
	addAction({
		name = "BuyDumbbell",
		priority = 100,
		canRun = function()
			if not isEnabled("BuyDumbbell") then
				return false
			end
			local nextDumbbell = GameData.Dumbbells.GetNext(Jobs.maxOwnedDumbbell(), GameData.World.GetHighestVisited(LocalPlayer))
			return nextDumbbell ~= nil and Live.Money >= nextDumbbell.Price
		end,
		run = function(alive)
			local nextDumbbell = GameData.Dumbbells.GetNext(Jobs.maxOwnedDumbbell(), GameData.World.GetHighestVisited(LocalPlayer))
			if nextDumbbell then
				Jobs.buyDumbbell(alive, nextDumbbell.Id, false)
			end
		end,
	})
	addAction({
		name = "BuyUpgrade",
		priority = 100,
		canRun = function()
			return isEnabled("BuyUpgrade") and Jobs.pickUpgrade() ~= nil
		end,
		run = function(alive)
			local upgradeId = Jobs.pickUpgrade()
			if upgradeId then
				Jobs.buyUpgrade(alive, upgradeId, false)
			end
		end,
	})
	addAction({
		name = "Hatch",
		priority = 100,
		canRun = function()
			if not isEnabled("Hatch") then
				return false
			end
			local amount = Jobs.chooseHatchAmount()
			local egg = Jobs.pickEgg(amount)
			if not egg then
				return false
			end
			local last = Gate.lastFired.Hatch
			if last and os.clock() - last < RemoteSchema.Hatch.dynamicInterval() then
				return false
			end
			return Live.PetCount + amount <= Live.PetMaxStored
		end,
		run = function(alive)
			local amount = Jobs.chooseHatchAmount()
			local egg = Jobs.pickEgg(amount)
			if egg then
				Jobs.hatch(alive, egg.Id, amount)
			end
		end,
	})
	addAction({
		name = "Lift",
		priority = 100,
		holdType = true,
		canRun = function()
			if not isEnabled("Lift") or Tutorial.active() then
				return false
			end
			if Jobs.pickLiftZone() == nil then
				return false
			end
			return not isEnabled("Train") or Jobs.needMoney()
		end,
		run = function(alive)
			local zone = Jobs.pickLiftZone()
			if zone then
				Jobs.liftUntil(alive, zone.Id, function()
					local better = Jobs.pickLiftZone()
					return better ~= nil and better.Id ~= zone.Id
				end, JobTimeout - 10)
			end
		end,
	})
	addAction({
		name = "Train",
		priority = 100,
		holdType = true,
		canRun = function()
			if not isEnabled("Train") or Tutorial.active() then
				return false
			end
			if not isEnabled("Lift") or Jobs.pickLiftZone() == nil then
				return true
			end
			return not Jobs.needMoney()
		end,
		run = function(alive)
			Jobs.trainUntil(alive, function()
				return Jobs.needMoney() and isEnabled("Lift") and Jobs.pickLiftZone() ~= nil
			end, JobTimeout - 10)
		end,
	})

	local Orchestrator = {}

	function Sequencer.prune()
		for index = #Sequencer.queue, 1, -1 do
			local job = Sequencer.queue[index]
			if ActionByName[job.owner] and not isEnabled(job.owner) then
				table.remove(Sequencer.queue, index)
			end
		end
	end

	function Orchestrator.anyMovingEnabled()
		for _, name in ipairs(ChainOrder) do
			if isEnabled(name) then
				return true
			end
		end
		return false
	end

	function Orchestrator.tick()
		Sequencer.prune()
		local tutorialBlocking = Tutorial.active()
		for index, name in ipairs(ChainOrder) do
			local action = ActionByName[name]
			if action and isEnabled(name) then
				if not tutorialBlocking or name == "Tutorial" then
					if action.canRun() then
						Sequencer.submit({
							owner = name,
							target = name,
							priority = action.priority,
							bias = (#ChainOrder - index) * 0.1,
							holdType = action.holdType,
							moves = true,
							run = action.run,
						})
					end
				end
			end
		end
		if Sequencer.origin and #Sequencer.queue == 0 and Sequencer.running == nil and not Orchestrator.anyMovingEnabled() then
			local destination = Sequencer.origin
			Sequencer.origin = nil
			Sequencer.submit({
				owner = "RestoreOrigin",
				target = "RestoreOrigin",
				priority = 300,
				moves = true,
				run = function(alive)
					Jobs.endLift(alive)
					Jobs.endTraining(alive)
					Movement.moveTo(destination, {alive = alive})
				end,
			})
		end
		local lines = {}
		table.insert(lines, "Action: " .. FarmState.CurrentAction)
		table.insert(lines, "Queue: " .. #Sequencer.queue)
		table.insert(lines, "Money: " .. formatNumber(Live.Money))
		table.insert(lines, "Strength: " .. formatNumber(Live.Strength))
		table.insert(lines, "Lifting: " .. (Live.LiftActive and ("Zone " .. tostring(Live.LiftZone)) or "No"))
		table.insert(lines, "Training: " .. (isTrainingNow() and "Yes" or "No"))
		table.insert(lines, "Loot: " .. formatNumber(Live.LootCount))
		table.insert(lines, "Hatched: " .. Live.HatchedCount)
		FarmState.Status.Farm = table.concat(lines, "\n")
	end

	setLoop("FarmOrchestrator", function()
		return true
	end, function()
		return 0.3
	end, Orchestrator.tick)

	setLoop("ClaimBoost", function()
		return isEnabled("ClaimBoost") and #Live.BoostOffers > 0
	end, function()
		return 0.25
	end, function()
		local now = os.clock()
		local offerSettings = GameData.TrainingBoost.Offer
		for index = #Live.BoostOffers, 1, -1 do
			local offer = Live.BoostOffers[index]
			local age = now - offer.at
			if age > offerSettings.LifetimeSeconds + offerSettings.ClaimGraceSeconds then
				table.remove(Live.BoostOffers, index)
			elseif age >= offer.delay and isTrainingNow() then
				table.remove(Live.BoostOffers, index)
				local ok = Gate.fire("ClaimBoost", offer.id)
				if ok then
					Live.BoostsClaimed = Live.BoostsClaimed + 1
				end
			end
		end
	end)

	setLoop("EquipBest", function()
		return isEnabled("EquipBest") and Live.PetCount > 0 and Live.PetRevision ~= Live.PetAppliedRevision
	end, function()
		return 1
	end, function()
		local ok = Gate.fire("EquipBest")
		if ok then
			Live.PetAppliedRevision = Live.PetRevision
		end
	end)

	local function applyTutorialState(state)
		if type(state) ~= "table" then
			return
		end
		if state.Completed ~= nil then
			Live.TutorialCompleted = state.Completed == true
		end
		if type(state.Step) == "string" then
			Live.TutorialStep = state.Step
		elseif state.Completed == true then
			Live.TutorialStep = nil
		end
		if type(state.Lifts) == "number" then
			Live.TutorialLifts = state.Lifts
		end
	end

	local function applyDumbbellState(state)
		if type(state) ~= "table" then
			return
		end
		if type(state.OwnedDumbbellIds) == "table" then
			local owned = {}
			for _, dumbbellId in ipairs(state.OwnedDumbbellIds) do
				if type(dumbbellId) == "number" then
					owned[dumbbellId] = true
				end
			end
			Live.Owned = owned
		end
		if type(state.EquippedDumbbellId) == "number" then
			Live.Equipped = state.EquippedDumbbellId
		end
	end

	local function applyUpgradesState(state)
		if type(state) == "table" and type(state.Levels) == "table" then
			for upgradeId in pairs(Live.Levels) do
				local level = state.Levels[upgradeId]
				if type(level) == "number" then
					Live.Levels[upgradeId] = level
				end
			end
		end
	end

	local function applyLootSnapshot(snapshot)
		if type(snapshot) ~= "table" or type(snapshot.Items) ~= "table" then
			return
		end
		local count = 0
		local value = 0
		for _, entry in ipairs(snapshot.Items) do
			if type(entry) == "table" and type(entry.Key) == "string" and type(entry.Count) == "number" then
				count = count + entry.Count
				value = value + (GameData.Loot.GetValue(entry.Key) or 0) * entry.Count
			end
		end
		Live.LootCount = count
		Live.LootValue = value * GameData.Upgrades.GetSellPriceMultiplier(Live.Levels.SellPrice or 0)
	end

	local function applyPetState(state)
		if type(state) ~= "table" then
			return
		end
		if type(state.Pets) == "table" then
			Live.PetCount = #state.Pets
		end
		if type(state.Equipped) == "table" then
			Live.PetEquipped = #state.Equipped
		end
		if type(state.MaxStored) == "number" then
			Live.PetMaxStored = state.MaxStored
		end
		if type(state.Revision) == "number" then
			Live.PetRevision = state.Revision
		end
	end

	local SignalHandlers = {
		UpdateMoney = function(value)
			if type(value) == "number" then
				Live.Money = value
			end
		end,
		UpdateStrength = function(value)
			if type(value) == "number" then
				Live.Strength = value
			end
		end,
		StrengthGained = function()
			Live.LastGainAt = os.clock()
			Live.Training = true
		end,
		TrainingChanged = function(active)
			Live.Training = active == true
		end,
		BoostOffered = function(offerId)
			if type(offerId) == "number" then
				table.insert(Live.BoostOffers, {id = offerId, at = os.clock(), delay = 0.3 + math.random() * 0.7})
				while #Live.BoostOffers > 8 do
					table.remove(Live.BoostOffers, 1)
				end
			end
		end,
		TutorialStateChanged = applyTutorialState,
		TutorialFinished = function()
			Live.TutorialCompleted = true
			Live.TutorialStep = nil
		end,
		AttemptStarted = function(attempt)
			Live.LiftActive = true
			if type(attempt) == "table" then
				if type(attempt.ZoneId) == "number" then
					Live.LiftZone = attempt.ZoneId
				end
				Live.LiftAuto = attempt.AutoTap == true or attempt.AutoSeconds ~= nil
			end
		end,
		LiftSucceeded = function()
			Live.LiftSucceeded = Live.LiftSucceeded + 1
			Live.LiftSuccessAt = os.clock()
		end,
		LiftFailed = function()
			Live.LiftActive = false
		end,
		LiftEnded = function()
			Live.LiftActive = false
			Live.LiftZone = nil
			Live.LiftAuto = false
		end,
		AutoChanged = function(enabled)
			Live.LiftAuto = enabled == true
		end,
		InventoryChanged = applyLootSnapshot,
		Sold = function()
			Live.SoldAt = os.clock()
			Live.LastSellAt = os.clock()
		end,
		DumbbellStateChanged = applyDumbbellState,
		UpgradesStateChanged = applyUpgradesState,
		PetStateChanged = applyPetState,
	}

	local function connectSignals()
		for key, handler in pairs(SignalHandlers) do
			local remote = Gate.getRemote(key)
			if remote and remote:IsA("RemoteEvent") then
				track(remote.OnClientEvent:Connect(function(...)
					pcall(handler, ...)
				end))
			end
		end
	end

	local function pullInitialState()
		local function pull(key, handler, ...)
			local ok, result = Gate.fire(key, ...)
			if ok then
				pcall(handler, result)
			end
			task.wait(0.55)
		end
		pull("GetDumbbellState", applyDumbbellState)
		pull("GetUpgradesState", applyUpgradesState)
		pull("GetLootSnapshot", applyLootSnapshot)
		pull("GetTutorialState", applyTutorialState)
		pull("GetPetState", applyPetState)
		Live.Synced = true
	end

	local function healthCheck()
		local found = 0
		local missing = {}
		for key, schema in pairs(RemoteSchema) do
			if schema.status ~= "unverified" then
				if Gate.getRemote(key) then
					found = found + 1
				else
					table.insert(missing, schema.service .. "." .. schema.name)
				end
			end
		end
		table.sort(missing)
		local names = {}
		for index = 1, math.min(3, #missing) do
			names[index] = missing[index]
		end
		local text = found .. " remotes found, " .. #missing .. " missing"
		if #names > 0 then
			text = text .. ": " .. table.concat(names, ", ")
		end
		pcall(function()
			Gui:Notify({Title = "Life For Loot", Content = text, Duration = 5})
		end)
	end

	local function startRuntime()
		task.spawn(function()
			local root = nil
			for _ = 1, 40 do
				if unloaded then
					return
				end
				local node = ReplicatedStorage
				for index = 2, #GameData.Meta.KnitServicesPath do
					node = node and node:FindFirstChild(GameData.Meta.KnitServicesPath[index])
				end
				if node then
					root = node
					break
				end
				task.wait(0.5)
			end
			if not root then
				notifyOnce("noservices", "Life For Loot", "Services folder not found", 60)
				return
			end
			Runtime.ServicesRoot = root
			connectSignals()
			healthCheck()
			pullInitialState()
		end)
	end

	local function startAttributeSync()
		local function readNumber(attributeName, liveKey)
			local value = LocalPlayer:GetAttribute(attributeName)
			if type(value) == "number" then
				Live[liveKey] = value
			end
		end
		local function readLift()
			local zoneId = LocalPlayer:GetAttribute(GameData.Lift.ZoneAttribute)
			if type(zoneId) == "number" then
				Live.LiftActive = true
				Live.LiftZone = zoneId
			else
				Live.LiftActive = false
				Live.LiftZone = nil
				Live.LiftAuto = false
			end
		end
		readNumber("StrengthRaw", "Strength")
		readNumber("MoneyRaw", "Money")
		readLift()
		track(LocalPlayer:GetAttributeChangedSignal("StrengthRaw"):Connect(function()
			readNumber("StrengthRaw", "Strength")
		end))
		track(LocalPlayer:GetAttributeChangedSignal("MoneyRaw"):Connect(function()
			readNumber("MoneyRaw", "Money")
		end))
		track(LocalPlayer:GetAttributeChangedSignal(GameData.Lift.ZoneAttribute):Connect(readLift))
	end

	local Stats = {dirty = true, folder = nil, statConnections = {}, leaderController = nil, attributeController = nil}

	local function markDirty()
		Stats.dirty = true
	end

	local function formatValue(value)
		local valueType = typeof(value)
		if valueType == "number" then
			return formatNumber(value)
		end
		if valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return valueType
	end

	local function bindLeaderstats(folder)
		for _, connection in ipairs(Stats.statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(Stats.statConnections)
		Stats.folder = folder
		if folder then
			local function hook(child)
				if child:IsA("ValueBase") then
					table.insert(Stats.statConnections, child.Changed:Connect(markDirty))
				end
				markDirty()
			end
			for _, child in ipairs(folder:GetChildren()) do
				hook(child)
			end
			table.insert(Stats.statConnections, folder.ChildAdded:Connect(hook))
			table.insert(Stats.statConnections, folder.ChildRemoved:Connect(markDirty))
		end
		markDirty()
	end

	onCleanup(function()
		for _, connection in ipairs(Stats.statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(Stats.statConnections)
	end)

	local function startStatistics()
		track(LocalPlayer.AttributeChanged:Connect(markDirty))
		track(LocalPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" and child ~= Stats.folder then
				bindLeaderstats(child)
			end
		end))
		task.spawn(function()
			local folder = LocalPlayer:FindFirstChild("leaderstats") or LocalPlayer:WaitForChild("leaderstats", 15)
			if folder and not unloaded and folder ~= Stats.folder then
				bindLeaderstats(folder)
			end
		end)
		setLoop("StatisticsRefresh", function()
			return Stats.dirty
		end, function()
			return 0.75
		end, function()
			Stats.dirty = false
			local leaderLines = {}
			if Stats.folder then
				for _, child in ipairs(Stats.folder:GetChildren()) do
					if child:IsA("ValueBase") then
						table.insert(leaderLines, {name = child.Name, text = child.Name .. ": " .. formatValue(child.Value)})
					end
				end
			end
			table.sort(leaderLines, function(first, second)
				return first.name < second.name
			end)
			local leaderTexts = {}
			for _, line in ipairs(leaderLines) do
				table.insert(leaderTexts, line.text)
			end
			local attributeLines = {}
			for name, value in pairs(LocalPlayer:GetAttributes()) do
				table.insert(attributeLines, {name = name, text = name .. ": " .. formatValue(value)})
			end
			table.sort(attributeLines, function(first, second)
				return first.name < second.name
			end)
			local attributeTexts = {}
			for _, line in ipairs(attributeLines) do
				table.insert(attributeTexts, line.text)
			end
			if Stats.leaderController then
				Stats.leaderController:SetContent(#leaderTexts > 0 and table.concat(leaderTexts, "\n") or "No data")
			end
			if Stats.attributeController then
				Stats.attributeController:SetContent(#attributeTexts > 0 and table.concat(attributeTexts, "\n") or "No data")
			end
		end)
	end

	local AnimEngine = {originals = setmetatable({}, {__mode = "k"}), skipped = 0, last = "None", dirty = true}

	function AnimEngine.anyEnabled()
		for _, enabled in pairs(FarmState.AnimSkip) do
			if enabled then
				return true
			end
		end
		return false
	end

	function AnimEngine.apply()
		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not playerGui then
			return
		end
		for category, definition in pairs(GameData.Animations) do
			local gui = playerGui:FindFirstChild(definition.GuiName)
			if gui and gui:IsA("ScreenGui") then
				if FarmState.AnimSkip[category] then
					if AnimEngine.originals[gui] == nil then
						AnimEngine.originals[gui] = gui.Enabled
						AnimEngine.skipped = AnimEngine.skipped + 1
						AnimEngine.last = definition.Category
					end
					if gui.Enabled then
						gui.Enabled = false
					end
				elseif AnimEngine.originals[gui] ~= nil then
					gui.Enabled = AnimEngine.originals[gui]
					AnimEngine.originals[gui] = nil
				end
			end
		end
		local active = {}
		for category, enabled in pairs(FarmState.AnimSkip) do
			if enabled then
				table.insert(active, category)
			end
		end
		table.sort(active)
		FarmState.Status.Animation = table.concat({
			"Active Skips: " .. (#active > 0 and table.concat(active, ", ") or "None"),
			"Skipped Sequences: " .. AnimEngine.skipped,
			"Last Category: " .. AnimEngine.last,
		}, "\n")
	end

	function AnimEngine.restoreAll()
		for gui, original in pairs(AnimEngine.originals) do
			pcall(function()
				gui.Enabled = original
			end)
			AnimEngine.originals[gui] = nil
		end
	end

	onCleanup(function()
		AnimEngine.restoreAll()
	end)

	local function startAnimationEngine()
		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			track(playerGui.ChildAdded:Connect(function()
				AnimEngine.dirty = true
			end))
		end
		setLoop("AnimationSkip", function()
			return AnimEngine.dirty or AnimEngine.anyEnabled() or next(AnimEngine.originals) ~= nil
		end, function()
			return 0.3
		end, function()
			AnimEngine.dirty = false
			AnimEngine.apply()
		end)
	end

	local ClickInput = {lastNotify = 0}

	function ClickInput.submit(screenX, screenY)
		if not FarmState.Flags.ClickDestination then
			return
		end
		local camera = Workspace.CurrentCamera
		local character = LocalPlayer.Character
		if not camera or not character then
			return
		end
		local ray = camera:ViewportPointToRay(screenX, screenY)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not hit or hit.Position.Y < Workspace.FallenPartsDestroyHeight + 5 then
			if os.clock() - ClickInput.lastNotify > 4 then
				ClickInput.lastNotify = os.clock()
				notifyOnce("novalid", "Click Destination", "No valid destination", 4)
			end
			return
		end
		local destination = hit.Position
		Sequencer.removeOwner("ManualClick")
		Sequencer.submit({
			owner = "ManualClick",
			target = "ManualClick",
			priority = 300,
			moves = true,
			run = function(alive)
				Jobs.endLift(alive)
				Jobs.endTraining(alive)
				Movement.showMarker(destination)
				Movement.moveTo(destination, {alive = alive})
				Movement.hideMarker()
			end,
		})
	end

	local function startClickInput()
		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			local location = UserInputService:GetMouseLocation()
			ClickInput.submit(location.X, location.Y)
		end))
		track(UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if processedByUI then
				return
			end
			ClickInput.submit(position.X, position.Y)
		end))
	end

	local function resolveMoveTarget(name)
		local world = GameData.World.GetCurrent(LocalPlayer)
		if name == "Seller" then
			return Jobs.basePart(GameData.World.SellerName)
		elseif name == "Dumbbell Shop" then
			return Jobs.basePart(GameData.World.DumbbellShopName)
		elseif name == "Upgrades Shop" then
			return Jobs.basePart(GameData.World.UpgradesShopName)
		elseif name == "Base Spawn" then
			return Jobs.basePart(GameData.World.BaseSpawnName)
		elseif name == "Selected Egg" then
			local egg = GameData.Eggs.Get(FarmState.Selections.EggTarget) or GameData.Eggs.Get("Egg1")
			local model = egg and egg.WorldIndex == world and GameData.Eggs.GetModel(egg) or nil
			if model then
				return model:GetPivot().Position
			end
			return nil
		end
		local zoneId = tonumber(string.match(name, "^Zone (%d+)"))
		if zoneId then
			local pad, stand = Jobs.zoneParts(zoneId)
			if stand then
				return stand.Position
			end
			if pad then
				return pad.Position
			end
		end
		return nil
	end

	local function submitMoveToSelected()
		local name = FarmState.Selections.MoveTarget
		Sequencer.removeOwner("MoveToSelected")
		Sequencer.submit({
			owner = "MoveToSelected",
			target = name,
			priority = 300,
			moves = true,
			run = function(alive)
				local target = resolveMoveTarget(name)
				if not target then
					notifyOnce("movetarget", "Move", "Target not found in the current world", 5)
					return
				end
				Jobs.endLift(alive)
				Jobs.endTraining(alive)
				local position = typeof(target) == "Instance" and target.Position or target
				Movement.showMarker(position)
				Movement.moveTo(position, {alive = alive})
				Movement.hideMarker()
			end,
		})
	end

	local function submitTeleport()
		local name = FarmState.Selections.TeleportTarget
		Sequencer.removeOwner("GameTeleport")
		Sequencer.submit({
			owner = "GameTeleport",
			target = name,
			priority = 300,
			moves = true,
			run = function(alive)
				Jobs.endLift(alive)
				Jobs.endTraining(alive)
				if name == "Base" then
					Jobs.serverTeleport(alive, "TeleportToBase")
				elseif name == "My Zone" then
					Jobs.serverTeleport(alive, "TeleportToMyZone")
				else
					local worldIndex = tonumber(string.match(name, "^World (%d+)"))
					if worldIndex then
						local requirement = GameData.Zones.GetWorldUnlockStrength(worldIndex)
						if requirement and Live.Strength < requirement then
							notifyOnce("worldlocked", "Teleport", "Requirement not met: " .. formatNumber(requirement) .. " Strength", 5)
							return
						end
						Jobs.serverTeleport(alive, "TeleportToWorld", worldIndex)
						return
					end
					local zoneId = tonumber(string.match(name, "^Zone (%d+)"))
					local zone = zoneId and GameData.Zones.Get(zoneId) or nil
					if not zone then
						return
					end
					if zone.WorldIndex ~= GameData.World.GetCurrent(LocalPlayer) or Live.Strength < zone.ManualLiftFrom then
						notifyOnce("zonelocked", "Teleport", "Requirement not met for " .. zone.Name, 5)
						return
					end
					Jobs.teleportToZone(alive, zone)
				end
			end,
		})
	end

	local ToggleObjects = {}
	local DefaultOnToggles = {}

	local function addTab(name, description)
		local tab = Window:CreateTab({Name = name, Description = description, Icon = 4483362458})
		table.insert(Handle.Tabs, tab)
		if not Handle.Tab then
			Handle.Tab = tab
		end
		return tab
	end

	local function debounced(callback)
		local last = 0
		return function(...)
			local now = os.clock()
			if now - last < 0.5 then
				return
			end
			last = now
			callback(...)
		end
	end

	local function flagToggle(tab, name, description, flagName, default, defaultOn)
		local object = tab:CreateToggle({
			Name = name,
			Description = description,
			Flag = "LFL_" .. flagName,
			CurrentValue = default,
			Callback = function(state)
				FarmState.Flags[flagName] = state and true or false
				if not state then
					Sequencer.prune()
				end
				if flagName == "AutoTutorial" and state then
					Tutorial.reset()
				end
			end,
		})
		ToggleObjects[flagName] = object
		if defaultOn then
			table.insert(DefaultOnToggles, object)
		end
		return object
	end

	local function selectionDropdown(tab, name, description, flagName, options, current, selectionKey)
		local object = tab:CreateDropdown({
			Name = name,
			Description = description,
			Options = options,
			CurrentOption = current,
			Flag = "LFL_" .. flagName,
			Callback = function(option)
				if type(option) == "string" then
					FarmState.Selections[selectionKey] = option
				end
			end,
		})
		local restored = nil
		pcall(function()
			restored = object:State()
		end)
		if type(restored) == "string" and table.find(options, restored) then
			FarmState.Selections[selectionKey] = restored
		else
			FarmState.Selections[selectionKey] = current
		end
		return object
	end

	local function stopAllAutomation()
		for _, object in pairs(ToggleObjects) do
			pcall(function()
				object:Set(false)
			end)
		end
		for _, flagName in ipairs(AutomationFlagNames) do
			FarmState.Flags[flagName] = false
		end
		Sequencer.clear()
		Sequencer.cancelRunning()
		Movement.cancel()
		Movement.hideMarker()
	end

	local function buildStatisticsTab()
		local tab = addTab("Statistics", "Live leaderstats and player attributes.")
		local _, _, _, leaderController = tab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
		local _, _, _, attributeController = tab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
		Stats.leaderController = leaderController
		Stats.attributeController = attributeController
		startStatistics()
	end

	local function buildAutoFarmTab()
		local tab = addTab("Auto Farm", "Training, lifting and selling automation driven by live game state.")
		tab:CreateSection({Name = "Automation", Description = "All features share one action queue and never collide."})
		flagToggle(tab, "Auto Progress", "Master switch that follows the game order: tutorial, sell, buy, hatch, lift, train. Source: Phase 4 chain built from Configs.", "AutoProgress", false, false)
		flagToggle(tab, "Auto Train", "Equips the dumbbell tool so the game starts training by itself. Source: TrainingController.", "AutoTrain", false, false)
		flagToggle(tab, "Auto Lift", "Teleports to the lift pad, starts lifting, then uses auto lift or taps by hand. Source: LiftController and Configs.Lift.", "AutoLift", false, false)
		flagToggle(tab, "Auto Sell", "Sells all loot at the seller when it pays for the next purchase or periodically. Source: SellController.", "AutoSell", false, false)
		local zoneOptions = {"Best Zone", "Highest Auto", "Highest Manual"}
		for _, zone in ipairs(GameData.Zones.List) do
			table.insert(zoneOptions, string.format("Zone %d: %s", zone.Id, zone.Name))
		end
		selectionDropdown(tab, "Lift Zone", "Zone choice for Auto Lift. Best Zone teleports to your My Zone, the best pad for your strength. Source: ZoneController and Configs.Zones.", "LiftZoneV2", zoneOptions, "Best Zone", "LiftZone")
		local _, _, _, statusController = tab:CreateParagraph({Title = "Live Status", Content = "No data"})
		setLoop("FarmStatusPanel", function()
			return true
		end, function()
			return 1
		end, function()
			statusController:SetContent(FarmState.Status.Farm)
		end)
	end

	local function buildProgressSkipTab()
		local tab = addTab("Progress Skip", "Completes the tutorial in order and claims free boosts using only game-offered methods.")
		tab:CreateSection({Name = "Tutorial", Description = "Normal completion only. The game offers no player skip."})
		flagToggle(tab, "Auto Tutorial", "Performs each tutorial step in order with verified remotes. Source: TutorialController and Configs.Tutorial.", "AutoTutorial", true, true)
		tab:CreateButton({
			Name = "Skip Tutorial",
			Description = "Not available: SkipTutorial exists only as an admin Cmdr command. Source: CmdrClient.Commands.SkipTutorial.",
			Interact = "Skip",
			Callback = debounced(function()
				notifyOnce("skiptutorial", "Progress Skip", "Not available: the game does not offer this skip", 3)
			end),
		})
		tab:CreateSection({Name = "Free Rewards", Description = "Rewards that the game offers to this player."})
		flagToggle(tab, "Auto Claim Free Rewards", "Claims training boost circles with the offered OfferId while training. Source: TrainingBoostController.", "AutoClaimBoost", true, true)
		local offlineToggle = tab:CreateToggle({
			Name = "Auto Claim Offline Reward",
			Description = "Unverified: the offline reward state shape is not visible. Source: OfflineRewardController.",
			Flag = "LFL_AutoClaimOffline",
			CurrentValue = false,
			Callback = function(state)
				if state then
					notifyOnce("offlineclaim", "Progress Skip", "Unverified: needs more data", 5)
				end
			end,
		})
		ToggleObjects.AutoClaimOffline = offlineToggle
		local _, _, _, progressController = tab:CreateParagraph({Title = "Progress Status", Content = "No data"})
		setLoop("ProgressStatusPanel", function()
			return true
		end, function()
			return 1
		end, function()
			local lines = {}
			local step = Live.TutorialStep
			local total = #GameData.Tutorial.Steps
			local stepIndex = 0
			for index, name in ipairs(GameData.Tutorial.Steps) do
				if name == step then
					stepIndex = index
				end
			end
			if Live.TutorialCompleted == true then
				table.insert(lines, "Tutorial: Complete")
			elseif Live.TutorialCompleted == nil then
				table.insert(lines, "Tutorial: No data")
			else
				table.insert(lines, "Tutorial: " .. tostring(step) .. " (" .. stepIndex .. "/" .. total .. ")")
				local info = GameData.Progression.Tutorial.Steps[stepIndex]
				table.insert(lines, "Required Action: " .. (info and info.Action or "No data"))
				if step and Tutorial.paused[step] then
					table.insert(lines, "Blocked: step did not progress after " .. MaxStepAttempts .. " attempts")
				end
			end
			table.insert(lines, "Available Skips: Training Boost (rule a)")
			table.insert(lines, "Skip Tutorial: Not available")
			table.insert(lines, "Boosts Claimed: " .. Live.BoostsClaimed)
			progressController:SetContent(table.concat(lines, "\n"))
		end)
	end

	local function buildProgressTab()
		local tab = addTab("Progress", "Next requirements computed from the game formulas.")
		local _, _, _, goalController = tab:CreateParagraph({Title = "Next Goal", Content = "No data"})
		setLoop("NextGoalPanel", function()
			return true
		end, function()
			return 1
		end, function()
			local lines = {}
			local nextDumbbell = GameData.Dumbbells.GetNext(Jobs.maxOwnedDumbbell(), GameData.World.GetHighestVisited(LocalPlayer))
			if nextDumbbell then
				table.insert(lines, "Next Dumbbell: " .. nextDumbbell.Name)
				table.insert(lines, "Dumbbell Price: " .. formatNumber(nextDumbbell.Price))
				table.insert(lines, "Dumbbell Remaining: " .. formatNumber(math.max(0, nextDumbbell.Price - Live.Money)))
			end
			local world = GameData.World.GetCurrent(LocalPlayer)
			local range = GameData.Zones.WorldRange[world]
			if range then
				for zoneId = range.First, range.Last do
					local zone = GameData.Zones.Get(zoneId)
					if Live.Strength < zone.AutoLiftFrom then
						table.insert(lines, "Next Zone: " .. zone.Name)
						table.insert(lines, "Zone Strength Needed: " .. formatNumber(zone.AutoLiftFrom))
						table.insert(lines, "Zone Remaining: " .. formatNumber(zone.AutoLiftFrom - Live.Strength))
						break
					end
				end
			end
			for _, upgradeId in ipairs(GameData.Upgrades.Order) do
				local level = Live.Levels[upgradeId] or 0
				local cost = GameData.Upgrades.GetCost(upgradeId, level + 1)
				if cost then
					table.insert(lines, GameData.Upgrades.GetDisplayName(upgradeId) .. " Level " .. (level + 1) .. ": " .. formatNumber(cost) .. " (remaining " .. formatNumber(math.max(0, cost - Live.Money)) .. ")")
				end
			end
			for nextWorld = world + 1, #GameData.World.FolderNames do
				local requirement = GameData.Zones.GetWorldUnlockStrength(nextWorld)
				if requirement then
					table.insert(lines, "World " .. nextWorld .. " Unlock: " .. formatNumber(requirement) .. " (remaining " .. formatNumber(math.max(0, requirement - Live.Strength)) .. ")")
					break
				end
			end
			if #lines == 0 then
				lines[1] = "No data"
			end
			goalController:SetContent(table.concat(lines, "\n"))
		end)
	end

	local function buildShopTab()
		local tab = addTab("Shop and Eggs", "Spending automation. Robux purchases are never touched.")
		tab:CreateSection({Name = "Purchases", Description = "Cash purchases only, with requirements read from live state."})
		flagToggle(tab, "Auto Buy Dumbbell", "Buys the next dumbbell when you can afford it and its world is visited. Source: DumbbellShopController and Configs.Dumbbells.", "AutoBuyDumbbell", false, false)
		flagToggle(tab, "Auto Upgrade", "Buys cash upgrades by level cost. Source: UpgradesController and Configs.Upgrades.", "AutoUpgrade", false, false)
		local upgradeOptions = {"Auto"}
		for _, upgradeId in ipairs(GameData.Upgrades.Order) do
			table.insert(upgradeOptions, upgradeId)
		end
		selectionDropdown(tab, "Upgrade Target", "Which upgrade Auto Upgrade buys. Auto follows the game order. Source: Configs.Upgrades.", "UpgradeTarget", upgradeOptions, "Auto", "UpgradeTarget")
		tab:CreateSection({Name = "Eggs and Pets", Description = "Hatching needs you to stand near the egg."})
		flagToggle(tab, "Auto Hatch", "Hatches the chosen cash egg in your current world when affordable. Source: EggController.RequestHatch.", "AutoHatch", false, false)
		local eggOptions = {"Auto"}
		for _, egg in ipairs(GameData.Eggs.List) do
			if egg.Price then
				table.insert(eggOptions, egg.Id)
			end
		end
		selectionDropdown(tab, "Egg Target", "Cash egg to hatch. Auto picks the most expensive affordable egg. Source: Configs.Eggs.", "EggTarget", eggOptions, "Auto", "EggTarget")
		local amountOptions = {}
		for _, amount in ipairs(GameData.Eggs.HatchAmounts) do
			table.insert(amountOptions, tostring(amount))
		end
		selectionDropdown(tab, "Hatch Amount", "Amounts defined by the game. 3x and 9x need the owned gamepass, otherwise 1 is used. Source: Configs.Eggs.", "HatchAmount", amountOptions, "1", "HatchAmount")
		selectionDropdown(tab, "Minimum Rarity", "Auto egg choice only considers eggs that can drop this rarity or better. Source: Configs.Rarities.", "MinimumRarity", GameData.Rarities.RarityOrder, "Common", "MinimumRarity")
		flagToggle(tab, "Auto Equip Best Pets", "Equips the best pets after your pet list changes. Source: PetController.", "AutoEquipBest", false, false)
		tab:CreateButton({
			Name = "Unequip All Pets",
			Description = "Unequips every pet. Source: PetController.",
			Interact = "Unequip",
			Callback = debounced(function()
				Gui:ConfirmationAction({
					Title = "Unequip All Pets",
					Message = "Unequip every equipped pet?",
					ConfirmText = "Unequip",
					CancelText = "Cancel",
					OnConfirm = function()
						task.spawn(function()
							Gate.fire("UnequipAll")
						end)
					end,
				})
			end),
		})
		tab:CreateButton({
			Name = "Equip Best Pets",
			Description = "Equips the best pets once. Source: PetController.",
			Interact = "Equip",
			Callback = debounced(function()
				task.spawn(function()
					Gate.fire("EquipBest")
				end)
			end),
		})
	end

	local function buildTeleportTab()
		local tab = addTab("Teleport", "Game teleports and the movement engine.")
		tab:CreateSection({Name = "Game Teleport", Description = "Uses the game's own teleport remotes."})
		local teleportOptions = {"Base", "My Zone", "World 1", "World 2", "World 3"}
		for _, zone in ipairs(GameData.Zones.List) do
			table.insert(teleportOptions, string.format("Zone %d: %s", zone.Id, zone.Name))
		end
		selectionDropdown(tab, "Teleport Target", "Where the Teleport Now button sends you. Requirements are checked first. Source: ZoneController.", "TeleportTarget", teleportOptions, "Base", "TeleportTarget")
		tab:CreateButton({
			Name = "Teleport Now",
			Description = "Teleports with the game's server teleport for the selected target. Source: ZoneController.RequestTeleport.",
			Interact = "Teleport",
			Callback = debounced(submitTeleport),
		})
		tab:CreateSection({Name = "Movement", Description = "All character movement goes through one engine."})
		selectionDropdown(tab, "Movement Method", "How the character moves: instant, walk, or glide. Source: MovementEngine.", "MovementMethodV2", {"Teleport", "Click To Move", "Tween"}, "Teleport", "MovementMethod")
		local clickToggle = tab:CreateToggle({
			Name = "Click Destination",
			Description = "When on, the next click or tap sets a destination and the character moves there.",
			CurrentValue = false,
			Callback = function(state)
				FarmState.Flags.ClickDestination = state and true or false
				if not state then
					Sequencer.removeOwner("ManualClick")
				end
			end,
		})
		ToggleObjects.ClickDestination = clickToggle
		tab:CreateToggle({
			Name = "Show Destination Marker",
			Description = "Shows a small marker at the movement destination.",
			Flag = "LFL_ShowMarker",
			CurrentValue = true,
			Callback = function(state)
				FarmState.Flags.ShowDestinationMarker = state and true or false
				if not state then
					Movement.hideMarker()
				end
			end,
		})
		tab:CreateToggle({
			Name = "Use Pathfinding",
			Description = "Click To Move follows pathfinding waypoints.",
			Flag = "LFL_UsePathfinding",
			CurrentValue = false,
			Callback = function(state)
				FarmState.Flags.UsePathfinding = state and true or false
			end,
		})
		tab:CreateSlider({
			Name = "Tween Speed Multiplier",
			Description = "Multiplies your current walk speed for Tween moves.",
			Range = {0.25, 4},
			Increment = 0.05,
			CurrentValue = 1,
			Suffix = "x",
			Flag = "LFL_TweenSpeed",
			Callback = function(value)
				FarmState.Numbers.TweenSpeedMultiplier = value
			end,
		})
		tab:CreateSlider({
			Name = "Arrival Distance",
			Description = "How close counts as arrived. Limited by the lift start distance.",
			Range = {1, GameData.Lift.StartDistance},
			Increment = 0.5,
			CurrentValue = 4,
			Suffix = " studs",
			Flag = "LFL_ArrivalDistance",
			Callback = function(value)
				FarmState.Numbers.ArrivalDistance = value
			end,
		})
		tab:CreateSlider({
			Name = "Move Timeout",
			Description = "Seconds before a move gives up. Limited by the job timeout.",
			Range = {5, JobTimeout - 10},
			Increment = 1,
			CurrentValue = 20,
			Suffix = " s",
			Flag = "LFL_MoveTimeout",
			Callback = function(value)
				FarmState.Numbers.MoveTimeout = value
			end,
		})
		local targetOptions = {"Seller", "Dumbbell Shop", "Upgrades Shop", "Base Spawn", "Selected Egg"}
		for _, zone in ipairs(GameData.Zones.List) do
			table.insert(targetOptions, string.format("Zone %d: %s", zone.Id, zone.Name))
		end
		selectionDropdown(tab, "Move Target", "Destination for Move To Selected in your current world. Source: Configs.World.", "MoveTarget", targetOptions, "Seller", "MoveTarget")
		tab:CreateButton({
			Name = "Move To Selected",
			Description = "Moves to the selected target with the chosen movement method.",
			Interact = "Move",
			Callback = debounced(submitMoveToSelected),
		})
		tab:CreateButton({
			Name = "Cancel Movement",
			Description = "Cancels only the manual click or move job and the current manual movement.",
			Interact = "Cancel",
			Callback = debounced(function()
				Sequencer.removeOwner("ManualClick")
				Sequencer.removeOwner("MoveToSelected")
				local running = Sequencer.running
				if running and (running.owner == "ManualClick" or running.owner == "MoveToSelected") then
					running.cancelled = true
					running.requeued = false
					Movement.cancel()
				end
				Movement.hideMarker()
			end),
		})
	end

	local function buildAnimationsTab()
		local tab = addTab("Animations", "Hides verified animation visuals. Server timers are never bypassed.")
		local hatchToggle = tab:CreateToggle({
			Name = "Skip Hatch Animation",
			Description = "Hide Visuals on EggGui_LFL (EggController). Warning: it also hides the egg window, and the server keeps its 3 second hatch cooldown.",
			Flag = "LFL_SkipHatch",
			CurrentValue = false,
			Callback = function(state)
				FarmState.AnimSkip.Hatch = state and true or false
				AnimEngine.dirty = true
			end,
		})
		local popupToggle = tab:CreateToggle({
			Name = "Skip Strength Popups",
			Description = "Hide Visuals on StrengthPopupGui (StrengthPopupController, name from the spy log). Client-only.",
			Flag = "LFL_SkipStrengthPopup",
			CurrentValue = false,
			Callback = function(state)
				FarmState.AnimSkip.StrengthPopup = state and true or false
				AnimEngine.dirty = true
			end,
		})
		local _, _, _, animationController = tab:CreateParagraph({Title = "Animation Status", Content = "No data"})
		tab:CreateButton({
			Name = "Restore Animations",
			Description = "Turns every skip off and restores every hidden interface.",
			Interact = "Restore",
			Callback = debounced(function()
				pcall(function()
					hatchToggle:Set(false)
				end)
				pcall(function()
					popupToggle:Set(false)
				end)
				FarmState.AnimSkip.Hatch = false
				FarmState.AnimSkip.StrengthPopup = false
				AnimEngine.restoreAll()
				AnimEngine.dirty = true
			end),
		})
		setLoop("AnimationStatusPanel", function()
			return true
		end, function()
			return 1
		end, function()
			animationController:SetContent(FarmState.Status.Animation)
		end)
		startAnimationEngine()
	end

	local function buildUtilsTab()
		local tab = addTab("Utils", "Safety and maintenance tools.")
		tab:CreateButton({
			Name = "Stop All Automation",
			Description = "Turns every automation toggle off, clears the queue and stops movement. Animation skips stay as they are.",
			Interact = "Stop",
			Callback = debounced(stopAllAutomation),
		})
		tab:CreateButton({
			Name = "Unload Script",
			Description = "Stops everything, restores all changes and removes listeners.",
			Interact = "Unload",
			Callback = debounced(function()
				Gui:ConfirmationAction({
					Title = "Unload Script",
					Message = "Stop all automation and unload the script?",
					ConfirmText = "Unload",
					CancelText = "Cancel",
					OnConfirm = function()
						Handle.Unload()
					end,
				})
			end),
		})
	end

	local setupErrors = {}
	local function runSetup(name, builder)
		local ok, err = pcall(builder)
		if not ok then
			table.insert(setupErrors, name .. ": " .. tostring(err))
		end
	end

	runSetup("Attributes", startAttributeSync)
	runSetup("Runtime", startRuntime)
	runSetup("Click", startClickInput)
	runSetup("Statistics", buildStatisticsTab)
	runSetup("Auto Farm", buildAutoFarmTab)
	runSetup("Progress Skip", buildProgressSkipTab)
	runSetup("Progress", buildProgressTab)
	runSetup("Shop and Eggs", buildShopTab)
	runSetup("Teleport", buildTeleportTab)
	runSetup("Animations", buildAnimationsTab)
	runSetup("Utils", buildUtilsTab)

	for _, object in ipairs(DefaultOnToggles) do
		pcall(function()
			object:Set(true)
		end)
	end

	if #setupErrors > 0 then
		pcall(function()
			Gui:Notify({Title = "Setup error", Content = setupErrors[1], Duration = 8})
		end)
	end

	return Handle
end

return Framework