local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local RunService = game:GetService("RunService")

	local LocalPlayer = Players.LocalPlayer
	local RemotesRoot = ReplicatedStorage:FindFirstChild("Remotes")

	local connections = {}
	local generation = {}
	local automationToggles = {}
	local activeTween = nil
	local destinationMarker = nil
	local statsDirty = true
	local leaderstatsRef = nil
	local leaderstatsConns = {}

	local GameData = {
		ClientModules = {
			Dialog = true, MarketClient = true, ToolController = true, BaseUpgradeController = true,
			TutorialController = true, CustomPrompt = true, PackOpen = true, PackPlacementPreview = true,
			PackProgress = true, PackHover = true, PackDetail = true, PackRockVisual = true,
			PackMergeVisual = true, HatcheryVisual = true, Giftbox = true, BaseUpgradeEffects = true,
			PlacedAnims = true, AurasShop = true, RobuxShop = true, Index = true, Main = true,
			AnimeList = true, OfflineMoneyInPlot = true, PackOpenControls = true, PackPlacementControls = true,
			GrowingCard = true, Stealing = true, FreeGift = true, Topbar = true
		},
		AdminCinematicTimings = {
			FootPhase = { 0.08, 0.58 },
			StageNames = { "Stage1", "Stage2", "Stage13", "Stage14", "Stage15" },
			PathBeats = { 0.15, 0.9, 1.5, 2, 2.35 },
			PathBoltOffsets = { -0.4, -0.2, 0 },
			JudgeBoltTimings = { 0, 0.06, 0.13, 0.22, 0.34, 0.5, 0.68 },
			AdminAbuseShowLocal = "AdminAbuseShowLocal",
			AdminDiscoLocal = "AdminDiscoLocal",
			AdminPathLocal = "AdminPathLocal",
			AdminTreadmillLocal = "AdminTreadmillLocal",
			BpmDividend = 60,
			DiscoBeatCooldown = 0.26,
			ShakeDecay = 0.22,
			TreadmillShakeDecay = 0.3
		},
		CraterConstants = {
			ReferenceWidth = 72, Rocks = 24, LiteRocks = 14, Cracks = 10, LiteCracks = 6,
			RiseSeconds = 0.35, CoolSeconds = 3, StaySeconds = 6, GoSeconds = 1.5,
			ScorchShade = 0.25, RockShade = 0.12, CrackShade = 0.45
		},
		AntiAfkSettings = {
			CooldownSeconds = 45
		},
		BackpackCapSides = { "Units", "Packs" },
		BaseUpgradeUI = {
			IconAsset = "rbxassetid://84780445803147",
			SurfaceGuiName = "UpgradeSurface",
			BillboardName = "CanUpgrade"
		},
		ChatTips = {
			"Join the group for SPEED!",
			"Collect new characters in the Index to claim cash and speed!"
		},
		ChatUsernameColors = {
			Color3.fromRGB(253, 41, 67), Color3.fromRGB(1, 162, 255), Color3.fromRGB(2, 184, 87),
			Color3.fromRGB(255, 113, 0), Color3.fromRGB(163, 162, 165), Color3.fromRGB(145, 49, 152),
			Color3.fromRGB(218, 133, 65), Color3.fromRGB(245, 205, 48), Color3.fromRGB(232, 186, 200),
			Color3.fromRGB(215, 197, 154)
		},
		ChristmasGiftExplosions = {
			Mythical = "MythicExplosion",
			Divinity = "SupremeExplosion"
		},
		CraftCardTargets = { "Info", "Glow", "RarityChance", "TextLabel" },
		NpcDialogs = {
			Acy = { UIName = "AuraShop", ActionText = "Aura Shop", Ring = { "Game", "Stands", "AuraShop" } },
			Bub = { UIName = "Sell", ActionText = "Sell", Ring = { "Game", "Stands", "AnimeSell" } },
			Rayleigh = { Ring = { "Game", "Stands", "Rayleigh", "Radius" }, Speaker = { "Game", "Stands", "Rayleigh" } },
			Tower = { Ring = { "Game", "Stands", "Tower" } }
		},
		DragonGods = { "Zeus", "Thor", "Hades", "Poseidon", "Loki" },
		DungeonHudElements = { "FloorNumber", "Auto", "Exit" },
		EventSignTexts = {
			Join = "Join Event", Going = "You're In! ✓", Before = "EVENT STARTS IN",
			Live = "EVENT IS LIVE! ENDS IN", Ended = "EVENT ENDED"
		},
		FriendBoostSettings = {
			FolderName = "FriendBoost", HitboxName = "Hitbox", TemplateName = "FriendBoostSkin",
			PivotAttribute = "SkinPivot", SwapSeconds = 60, CheckSeconds = 0.1, LookDistance = 35,
			LookSpeed = 6, PadHeight = 8, InviteCooldown = 6, EmoteGap = { 1.5, 3.5 },
			EmoteLoopSeconds = 6, MaxFriends = 200, Scale = 1.6
		},
		GlobalMessageConfig = {
			GuiName = "GlobalMessage", MaxShown = 3, BaseSeconds = 5, SecondsPerCharacter = 0.06,
			MaxSeconds = 12, Sound = "Notification", SoundVolume = 0.6, TextHeightShare = 0.9,
			WidthShare = 0.94, MinimumTextSize = 10, MinimumShrink = 0.7, WrapTextShare = 0.85,
			MaximumHeight = 3.2
		},
		GlobalMessageStyles = {
			ServerLuck = { Icon = "rbxassetid://128570567597791", IconScale = 1.5, Sound = "Store.LuckChime" },
			ServerLuck4 = { Icon = "rbxassetid://129277615347304", IconScale = 1.5, Sound = "Store.LuckChime" },
			ServerLuck8 = { Icon = "rbxassetid://128114854037386", IconScale = 1.5, Sound = "Store.LuckChime" },
			DungeonPortal = { Icon = "rbxassetid://99678017170089", IconScale = 1.7, Sound = "Dungeons.OpenAlert" },
			ShopRestock = { Icon = "rbxassetid://95350691542302", IconScale = 1.6, Sound = "Store.KaChing" },
			Shadows = { Icon = "rbxassetid://100345164731007", IconScale = 1.45 },
			Christmas = { Icon = "rbxassetid://102035572259675", IconScale = 1.6 }
		},
		IceAgeRoots = {
			Folders = { "Map", "Decorations" },
			Ground1 = true, Ground2 = true, Fences = true, AnimeArea = true, PlayerPlot = true,
			ExtraRoot = "Plots"
		},
		IntroDirectorTimeline = {
			GuardCut = 4.6, SkyCut = 7.2, ImpactCut = 8.45, Land = 9, Rise0 = 9.75, Rise1 = 10.5,
			NameCut = 10.5, TargetCut = 12.7, Zoom1 = 13.1, Zoom2 = 13.55, DashCut = 14.5, Dash = 15,
			GrabCut = 16.6, Grab = 17.6, AlertCut = 17.75, Alert = 17.85, Turn = 18.05, Roar = 18.5,
			Flee = 18.75, GiantRun = 18.95, ChaseCut = 19.2, Leap = 21, LeapCut = 21.1, Home = 22.5,
			HomeCut = 22.6, Raise = 22.9, ThrowCut = 23.5, Release = 23.95, FlightCut = 24.05,
			Catch = 25.15, Flash = 25.6, Title = 25.75, Out = 28.4, End = 30.4
		},
		LoadingScreenSettings = {
			GuiName = "GameLoadingScreen", MinSeconds = 2.5, MaxSeconds = 25, PanelTransparency = 0.03,
			GridTransparency = 0, PopWait = 0.4, SlideTime = 0.5, SlideTo = -0.2, FadeTime = 0.6,
			DisableAfter = 0.7,
			Dots = { Speed = 8, Amplitude = 0.3, Frequency = 0.8, PopStagger = 0.06, PopTime = 0.3 },
			Skip = { Button = "Skip", After = 5, PopTime = 0.25 },
			Smooth = { WindowSeconds = 1, WorstSeconds = 0.1, AverageSeconds = 0.075 },
			Block = { Button = "InputBlocker", Action = "LoadingScreenInput" }
		},
		LuckMachineSettings = {
			Board = "HatchLuckBoard",
			Max = "HatchLuckMax",
			UpgradeModes = { "One", "Max" },
			ConfirmSeconds = 3
		},
		MaxLevelCameraTargets = {
			Base = {
				Title = "MAX LEVEL BASE!", Subtitle = "Your base is fully upgraded",
				StartAngle = -40, EndAngle = 105, RadiusScale = 1, RadiusPadding = 30,
				StartHeight = 0.6, EndHeight = 0.36, FocusDrop = 0.06
			},
			Treadmill = {
				Title = "MAX LEVEL TREADMILL!", Subtitle = "Your treadmill is fully upgraded",
				StartAngle = -70, EndAngle = 75, RadiusScale = 1.3, RadiusPadding = 17,
				StartHeight = 0.55, EndHeight = 0.32, FocusDrop = 0.22
			}
		},
		MusicZones = {
			Lobby = "LobbyMusic",
			StealingZone = "Outside"
		},
		PerfTelemetrySettings = {
			JoinSeconds = 30, PlaySeconds = 120, FreezeSeconds = 0.1, SampleSeconds = 5,
			NearbyStuds = 100, TabletMinimumPixels = 700, MinimumFrames = 10,
			ZoneCheckSeconds = 1, ZoneMinimumSeconds = 20
		},
		OverheadTiers = {
			{ Suffixes = { "" }, Dark = "0B2E17" },
			{ Suffixes = { "K" }, Dark = "04220C" },
			{ Suffixes = { "M" }, Dark = "06173D" },
			{ Suffixes = { "B" }, Dark = "220640" },
			{ Suffixes = { "T" }, Dark = "3D1800" },
			{ Suffixes = { "Qa" }, Dark = "3A0008" },
			{ Suffixes = { "Qi" }, Dark = "1A0633" }
		},
		OverheadRoles = {
			Owner = { Text = "OWNER", Lift = 1.15 },
			Developer = { Text = "DEVELOPER" },
			Vip = { Text = "V.I.P" },
			Title = { SizeStuds = Vector2.new(6.4, 1.05) },
			Guild = { Width = 6.4, TopStuds = 0.85, LogoStuds = 1.75, NameStuds = 1.05 }
		},
		StandProfiles = {
			StarPlatinum = { RushSeconds = 0.62, JabSeconds = 0.07, Reach = 2.2, SummonSeconds = 0.3 },
			IronMan = { RushSeconds = 0.6, JabSeconds = 0.19, Reach = 2.6, SummonSeconds = 0.45 }
		},
		StreamGuardSettings = {
			CheckSeconds = 0.05, FallSpeed = 25, GroundMemorySeconds = 2, ProbeStuds = 400,
			HoldSeconds = 5, RestSeconds = 8, LiftStuds = 15
		},
		TutorialFocusUI = {
			Main = { { "LeftButtons" }, { "RightButtons" } },
			SpeedProductUi = { { "RightButtons" } },
			Stats = { { "BottomLeft", "Speed", "Plus" }, { "BottomLeft", "FriendBoost" } },
			Topbar = { { "TopBar", "GamesBtn" } }
		},
		ZoneDiscoverCamera = {
			CloseFrom = 7.6, CloseTo = 6.4, CloseSide = 1.8, CloseHeight = -0.6,
			SeatBack = 1.95, SeatUp = 0.9, OutsideStuds = 85, OverWallStuds = 60,
			EndLookAlong = 0.35, EndLookLow = 2, Fov = { 50, 68 }
		},
		FarCullSettings = {
			FarStuds = 1400, NearStuds = 1250, LiteFarStuds = 900, LiteNearStuds = 800,
			CellStuds = 256, BigStuds = 400, MoverStuds = 14, CheckSeconds = 0.25,
			JumpStuds = 150, HideBudget = 600, ShowBudget = 4000, SweepItems = 200,
			DefaultRootsCount = 20
		},
		FarCullRoots = {
			"Map", "Decorations", "Folder", "NPCs", "dungeon portal", "Model",
			"Game.Stands", "Game.BorderWalls", "CraftingMachine", "FriendBoost",
			"Leaderboards", "TopSpeed", "TopTime", "TopMoney", "TopPull",
			"TopSteals", "BaseSkins", "Plots", "Machine2", "Game.Packs"
		},
		LeaderboardCategories = { "Cash", "Speed", "Playtime", "Steals", "Index", "Floors" },
		LeaderboardMedals = {
			{ Label = "👑1", Badge = Color3.fromRGB(255, 190, 36) },
			{ Badge = Color3.fromRGB(176, 188, 208) },
			{ Badge = Color3.fromRGB(214, 122, 58) }
		},
		GlobalPullsViews = {
			{ Key = "Live" },
			{ Key = "Weekly", Title = "Weekly Top Pulls" },
			{ Key = "Daily", Title = "Daily Top Pulls" }
		},
		MutationCinematicSettings = {
			Flash = 0.6, Rings = 3, RingSeconds = 0.85, Stars = 36, RaysSeconds = 2.3,
			BannerHold = 1.7, ModelFlash = 0.9, Fov = 9, ExtraHold = 1.2
		},
		NotifPulseSettings = {
			Color = Color3.fromRGB(255, 70, 80), Count = 1, PeriodSeconds = 2.4, ActiveShare = 0.6,
			Scale = { Start = 1, End = 1.6 }, Thickness = { Start = 2, End = 0.4 },
			Transparency = { Start = 0.35, End = 1 }
		},
		CustomPromptSettings = {
			TemplateName = "PromptMogStyle", ButtonWidth = 72, TextPadding = 24,
			MeasureWidth = 1000, TouchImage = "rbxasset://textures/ui/Controls/TouchTapIcon.png",
			MutationGap = 5, ShowTime = 0.22, HideTime = 0.12, StartScale = 0.5, PressScale = 0.86
		},
		Inferred = {
			KnownGifts = { "L1_KraftParcel", "L2_ElfWorkshop", "L4_NorthStar", "L5_PeppermintTwist" },
			KnownAuras = { "EnergyAura", "ToxicAura", "ElectricityAura" },
			KnownCoaches = { "EraserHero", "TenguMaster", "GuyMight", "Motosaka", "BullCaptain", "HatAndClogs" },
			KnownSettings = { "HideBoosts" }
		}
	}

	local RemoteSchema = {
		LeaderboardsGet = {
			path = { "Leaderboards", "Get" }, kind = "RemoteFunction",
			params = { { name = "key", type = "string", values = GameData.LeaderboardCategories }, { name = "period", type = "string", values = { "AllTime" } } },
			minInterval = 0.5, status = "verified"
		},
		TutorialSync = {
			path = { "Tutorial", "Sync" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "verified"
		},
		ToolsRequestEquip = {
			path = { "Tools", "RequestEquip" }, kind = "RemoteEvent",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.1, status = "verified"
		},
		BaseUpgradePurchase = {
			path = { "BaseUpgrade", "Purchase" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "verified"
		},
		TreadmillUpgrade = {
			path = { "Treadmill", "Upgrade" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "verified"
		},
		TreadmillExitRequest = {
			path = { "Treadmill", "ExitRequest" }, kind = "RemoteEvent",
			params = {},
			minInterval = 0.2, status = "verified"
		},
		LuckMachineUpgrade = {
			path = { "LuckMachine", "Upgrade" }, kind = "RemoteFunction",
			params = { { name = "mode", type = "string", values = { "One", "Max" } } },
			minInterval = 0.4, status = "verified"
		},
		PacksPlaceOwned = {
			path = { "Packs", "PlaceOwned" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.3, status = "verified"
		},
		FavoritePrompted = {
			path = { "Favorite", "Prompted" }, kind = "RemoteEvent",
			params = {},
			minInterval = 1.0, status = "verified"
		},
		AntiAfkRejoin = {
			path = { "AntiAfk", "Rejoin" }, kind = "RemoteEvent",
			params = {},
			minInterval = 45.0, status = "found in files, not in spy log"
		},
		BackpackCapClear = {
			path = { "BackpackCap", "Clear" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "found in files, not in spy log"
		},
		CosmeticsMountToggle = {
			path = { "Cosmetics", "MountToggle" }, kind = "RemoteEvent",
			params = {},
			minInterval = 0.5, status = "found in files, not in spy log"
		},
		BatSwing = {
			path = { "Bat", "Swing" }, kind = "RemoteEvent",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.2, status = "found in files, not in spy log"
		},
		TrapPlace = {
			path = { "Trap", "Place" }, kind = "RemoteEvent",
			params = {},
			minInterval = 0.5, status = "found in files, not in spy log"
		},
		ChristmasOpenGift = {
			path = { "Christmas", "OpenGift" }, kind = "RemoteFunction",
			params = { { name = "giftId", type = "string", values = GameData.Inferred.KnownGifts } },
			minInterval = 0.5, status = "unverified"
		},
		CraftStock = {
			path = { "Craft", "Stock" }, kind = "RemoteFunction",
			params = {},
			minInterval = 0.5, status = "unverified"
		},
		AurasPurchase = {
			path = { "Auras", "Purchase" }, kind = "RemoteFunction",
			params = { { name = "auraId", type = "string", values = GameData.Inferred.KnownAuras } },
			minInterval = 0.5, status = "unverified"
		},
		CoachesPurchase = {
			path = { "Coaches", "Purchase" }, kind = "RemoteFunction",
			params = { { name = "coachId", type = "string", values = GameData.Inferred.KnownCoaches } },
			minInterval = 0.5, status = "unverified"
		},
		CoachesEquip = {
			path = { "Coaches", "Equip" }, kind = "RemoteFunction",
			params = { { name = "coachId", type = "string", values = GameData.Inferred.KnownCoaches } },
			minInterval = 0.5, status = "unverified"
		},
		DailyClaim = {
			path = { "Daily", "Claim" }, kind = "RemoteFunction",
			params = {},
			minInterval = 1.0, status = "unverified"
		},
		IndexClaimReward = {
			path = { "Index", "ClaimReward" }, kind = "RemoteFunction",
			params = {},
			minInterval = 1.0, status = "unverified"
		},
		RebirthRequest = {
			path = { "Rebirth", "Request" }, kind = "RemoteFunction",
			params = {},
			minInterval = 1.0, status = "unverified"
		},
		PacksEquipBest = {
			path = { "Packs", "EquipBest" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "unverified"
		},
		PacksUnequip = {
			path = { "Packs", "Unequip" }, kind = "RemoteFunction",
			params = { { name = "packId", type = "string" } },
			minInterval = 0.5, status = "unverified"
		},
		TreadmillBoost = {
			path = { "Treadmill", "Boost" }, kind = "RemoteEvent",
			params = { { name = "id", type = "string" } },
			minInterval = 0.5, status = "unverified"
		},
		SettingsUpdate = {
			path = { "Settings", "Update" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "unverified"
		},
		TradeRespond = {
			path = { "Trade", "Respond" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 0.5, status = "unverified"
		},
		TradeReady = {
			path = { "Trade", "Ready" }, kind = "RemoteFunction",
			params = { { name = "ready", type = "boolean" } },
			minInterval = 0.5, status = "unverified"
		},
		TradeCancel = {
			path = { "Trade", "Cancel" }, kind = "RemoteFunction",
			params = {},
			minInterval = 0.5, status = "unverified"
		},
		TradeAccept = {
			path = { "Trade", "Accept" }, kind = "RemoteFunction",
			params = {},
			minInterval = 0.5, status = "unverified"
		},
		GuildsGet = {
			path = { "Guilds", "Get" }, kind = "RemoteFunction",
			params = {},
			minInterval = 1.0, status = "unverified"
		},
		GuildsAction = {
			path = { "Guilds", "Action" }, kind = "RemoteFunction",
			params = { { name = "payload", type = "table" } },
			minInterval = 1.0, status = "unverified"
		}
	}

	local function resolve(root, ...)
		local current = root
		for _, name in ipairs({ ... }) do
			if not current then
				return nil
			end
			current = current:FindFirstChild(name)
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false, "Missing remote"
		end
		local args = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(args, 1, args.n))
				return true
			end
			return nil
		end)
	end

	local function getCharacter()
		local char = LocalPlayer and LocalPlayer.Character
		if not char or not char.Parent then
			return nil, nil, nil
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local rootPart = char:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart or humanoid.Health <= 0 then
			return nil, nil, nil
		end
		return char, humanoid, rootPart
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		local sign = value < 0 and "-" or ""
		local absVal = math.floor(math.abs(value))
		local formatted = tostring(absVal):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return sign .. formatted
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGen = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGen do
				local ok, err = pcall(fn)
				if not ok then
					warn("[Automation] Loop " .. tostring(name) .. " error:", err)
				end
				if generation[name] ~= myGen then
					break
				end
				local delayVal = type(intervalFn) == "function" and intervalFn() or tonumber(intervalFn) or 0.5
				local jitter = math.random() * 0.05
				task.wait(math.max(0.1, delayVal) + jitter)
			end
		end)
	end

	local resolvedRemotes = {}
	local missingNames = {}
	local foundCount = 0
	local totalCount = 0

	for key, schema in pairs(RemoteSchema) do
		totalCount = totalCount + 1
		local inst = resolve(RemotesRoot, table.unpack(schema.path))
		resolvedRemotes[key] = inst
		if inst then
			foundCount = foundCount + 1
		elseif #missingNames < 3 then
			table.insert(missingNames, table.concat(schema.path, "."))
		end
	end

	local missingCount = totalCount - foundCount
	local healthMsg = string.format("Resolved %d/%d remotes (%d missing", foundCount, totalCount, missingCount)
	if #missingNames > 0 then
		healthMsg = healthMsg .. ": " .. table.concat(missingNames, ", ")
	end
	healthMsg = healthMsg .. ")"
	Gui:Notify({ Title = "Startup Health Check", Content = healthMsg, Duration = 5 })

	local state = {
		autoProgress = false,
		autoBaseUpgrade = false,
		autoTreadmillUpgrade = false,
		autoLuckUpgrade = false,
		luckUpgradeMode = "One",
		autoClearBackpack = false,
		clearSide = "Units",
		autoAntiAfk = false,
		loopDelay = 1.0,
		movementMethod = "Teleport",
		clickDestination = false,
		showDestinationMarker = true,
		usePathfinding = false,
		tweenSpeed = 60,
		arrivalDistance = 4,
		moveTimeout = 10,
		selectedLocation = "Own Plot",
		selectedLeaderboard = "Cash",
		selectedGift = GameData.Inferred.KnownGifts[1],
		selectedAura = GameData.Inferred.KnownAuras[1],
		selectedCoach = GameData.Inferred.KnownCoaches[1],
		unloaded = false,
		lastDestinationNotify = 0
	}

	local missingNotified = {}
	local function callVerifiedRemote(schemaKey, ...)
		local schema = RemoteSchema[schemaKey]
		if not schema or schema.status == "unverified" then
			Gui:Notify({ Title = "Unverified Remote", Content = "Unverified: needs more data", Duration = 3 })
			return false, "unverified"
		end
		local remote = resolvedRemotes[schemaKey]
		if not remote then
			if not missingNotified[schemaKey] then
				missingNotified[schemaKey] = true
				Gui:Notify({ Title = "Missing Remote", Content = "Remote not found: " .. table.concat(schema.path, "."), Duration = 3 })
			end
			return false, "missing"
		end
		return fire(remote, ...)
	end

	local function notifyUnverified()
		Gui:Notify({ Title = "Unverified", Content = "Unverified: needs more data", Duration = 3 })
	end

	local charRegs = {}
	local function applyCharacterControllers()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		local speedOverride = nil
		local jumpOverride = nil
		for _, reg in pairs(charRegs) do
			if reg.WalkSpeed then
				speedOverride = reg.WalkSpeed
			end
			if reg.JumpPower then
				jumpOverride = reg.JumpPower
			end
		end
		if speedOverride then
			humanoid.WalkSpeed = speedOverride
		end
		if jumpOverride then
			humanoid.JumpPower = jumpOverride
		end
	end

	local function cancelActiveMovement()
		if activeTween then
			pcall(function()
				activeTween:Cancel()
				activeTween:Destroy()
			end)
			activeTween = nil
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
	end

	local function getDestinationMarker()
		if destinationMarker and destinationMarker.Parent then
			return destinationMarker
		end
		local part = Instance.new("Part")
		part.Name = "BulbDestinationMarker"
		part.Shape = Enum.PartType.Ball
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(0, 220, 255)
		part.Size = Vector3.new(1.5, 1.5, 1.5)
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Transparency = 1
		part.Parent = Workspace
		destinationMarker = part
		return part
	end

	local function hideDestinationMarker()
		if destinationMarker and destinationMarker.Parent then
			destinationMarker.Transparency = 1
		end
	end

	local function moveTo(targetPosition, options)
		if state.unloaded or typeof(targetPosition) ~= "Vector3" then
			return false
		end
		local opts = options or {}
		local method = opts.method or state.movementMethod
		local arrivalDist = opts.arrivalDistance or state.arrivalDistance
		local timeout = opts.moveTimeout or state.moveTimeout
		local tweenSpeed = opts.tweenSpeed or state.tweenSpeed
		local isCancelled = opts.isCancelled

		local _, humanoid, rootPart = getCharacter()
		if not humanoid or not rootPart then
			return false
		end

		if state.showDestinationMarker then
			local marker = getDestinationMarker()
			marker.Position = targetPosition
			marker.Transparency = 0.25
		else
			hideDestinationMarker()
		end

		if method == "Teleport" then
			rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			rootPart.CFrame = CFrame.new(targetPosition) * rootPart.CFrame.Rotation
			hideDestinationMarker()
			return true
		elseif method == "Tween" then
			cancelActiveMovement()
			local dist = (rootPart.Position - targetPosition).Magnitude
			local duration = math.max(0.05, dist / math.max(1, tweenSpeed))
			local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
			local targetCF = CFrame.new(targetPosition) * rootPart.CFrame.Rotation
			local tween = TweenService:Create(rootPart, tweenInfo, { CFrame = targetCF })
			activeTween = tween
			local done = false
			local completedConn = tween.Completed:Once(function()
				done = true
			end)
			tween:Play()
			local startClock = os.clock()
			while not done and os.clock() - startClock < duration + 0.5 do
				if state.unloaded or (isCancelled and isCancelled()) or not getCharacter() then
					cancelActiveMovement()
					completedConn:Disconnect()
					hideDestinationMarker()
					return false
				end
				task.wait(0.05)
			end
			completedConn:Disconnect()
			if activeTween == tween then
				activeTween = nil
				pcall(function() tween:Destroy() end)
			end
			hideDestinationMarker()
			local _, _, finalRoot = getCharacter()
			return finalRoot ~= nil and (finalRoot.Position - targetPosition).Magnitude <= math.max(arrivalDist, 6)
		else
			local function walkToPoint(pt, stepTimeout)
				local startT = os.clock()
				local lastIssue = 0
				while os.clock() - startT < stepTimeout do
					if state.unloaded or (isCancelled and isCancelled()) then
						cancelActiveMovement()
						return false
					end
					local _, hum, root = getCharacter()
					if not hum or not root then
						return false
					end
					if (root.Position - pt).Magnitude <= arrivalDist then
						return true
					end
					if os.clock() - lastIssue >= 1.2 then
						lastIssue = os.clock()
						hum:MoveTo(pt)
					end
					task.wait(0.1)
				end
				return false
			end

			local reached = false
			if state.usePathfinding then
				local path = PathfindingService:CreatePath({ AgentCanJump = true })
				local ok = pcall(function()
					path:ComputeAsync(rootPart.Position, targetPosition)
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					local waypoints = path:GetWaypoints()
					for _, wp in ipairs(waypoints) do
						if state.unloaded or (isCancelled and isCancelled()) then
							cancelActiveMovement()
							hideDestinationMarker()
							return false
						end
						local _, hum = getCharacter()
						if hum and wp.Action == Enum.PathWaypointAction.Jump then
							hum.Jump = true
						end
						if not walkToPoint(wp.Position, timeout / math.max(1, #waypoints)) then
							break
						end
					end
					local _, _, finalRoot = getCharacter()
					reached = finalRoot ~= nil and (finalRoot.Position - targetPosition).Magnitude <= arrivalDist
				end
			else
				reached = walkToPoint(targetPosition, timeout)
			end

			if not reached and not state.unloaded and not (isCancelled and isCancelled()) then
				reached = moveTo(targetPosition, {
					method = "Tween",
					arrivalDistance = arrivalDist,
					tweenSpeed = tweenSpeed,
					isCancelled = isCancelled
				})
			end
			hideDestinationMarker()
			return reached
		end
	end

	local schedulerQueue = {}
	local currentJob = nil
	local originCFrame = nil

	local function submitJob(owner, priority, targetKey, runFn)
		local dedupeKey = tostring(owner) .. "::" .. tostring(targetKey)
		if currentJob and currentJob.dedupeKey == dedupeKey then
			return
		end
		for i, job in ipairs(schedulerQueue) do
			if job.dedupeKey == dedupeKey then
				if owner == "ManualClick" then
					table.remove(schedulerQueue, i)
					break
				else
					return
				end
			end
		end
		if owner == "ManualClick" then
			for i = #schedulerQueue, 1, -1 do
				if schedulerQueue[i].owner == "ManualClick" then
					table.remove(schedulerQueue, i)
				end
			end
			if currentJob and currentJob.owner ~= "Finish" and currentJob.owner ~= "ManualClick" then
				currentJob.cancelled = true
				if not currentJob.requeued then
					currentJob.requeued = true
					table.insert(schedulerQueue, {
						owner = currentJob.owner,
						priority = currentJob.priority,
						dedupeKey = currentJob.dedupeKey,
						run = currentJob.run,
						requeued = true
					})
				end
			elseif currentJob and currentJob.owner == "ManualClick" then
				currentJob.cancelled = true
			end
		end
		table.insert(schedulerQueue, {
			owner = owner,
			priority = priority,
			dedupeKey = dedupeKey,
			run = runFn,
			cancelled = false
		})
		table.sort(schedulerQueue, function(a, b)
			return a.priority > b.priority
		end)
	end

	local function removeJobsByOwner(owner)
		for i = #schedulerQueue, 1, -1 do
			if schedulerQueue[i].owner == owner then
				table.remove(schedulerQueue, i)
			end
		end
		if currentJob and currentJob.owner == owner then
			currentJob.cancelled = true
			cancelActiveMovement()
		end
	end

	setLoop("MovementScheduler", true, 0.1, function()
		if state.unloaded then
			return
		end
		if #schedulerQueue == 0 then
			if originCFrame then
				originCFrame = nil
			end
			return
		end
		local _, _, root = getCharacter()
		if not root then
			return
		end
		if not originCFrame then
			originCFrame = root.CFrame
		end
		local job = table.remove(schedulerQueue, 1)
		currentJob = job
		local ok, err = pcall(function()
			job.run(function()
				return job.cancelled or state.unloaded
			end)
		end)
		if not ok then
			warn("[MovementScheduler] Job error:", err)
		end
		currentJob = nil
		if #schedulerQueue == 0 then
			originCFrame = nil
		end
	end)

	local function getOwnPlotModel()
		local plots = Workspace:FindFirstChild("Plots")
		if not plots then
			return nil
		end
		for _, slot in ipairs(plots:GetChildren()) do
			local pm = slot:FindFirstChild("PlotModel")
			if pm and pm:GetAttribute("PlotOwnerUserId") == LocalPlayer.UserId then
				return pm, slot
			end
		end
		return nil, nil
	end

	local function resolveKnownLocation(name)
		if name == "Own Plot" then
			local pm, slot = getOwnPlotModel()
			if pm then
				local animeArea = pm:FindFirstChild("AnimeArea")
				if animeArea and animeArea:IsA("BasePart") then
					return animeArea.Position + Vector3.new(0, 4, 0)
				end
				return pm:GetPivot().Position + Vector3.new(0, 4, 0)
			elseif slot then
				return slot:GetPivot().Position + Vector3.new(0, 4, 0)
			end
		elseif name == "Aura Shop (Acy)" then
			local npcs = Workspace:FindFirstChild("NPCs")
			local npc = npcs and npcs:FindFirstChild("Acy")
			if npc then
				return npc:GetPivot().Position + Vector3.new(0, 3, 0)
			end
		elseif name == "Sell NPC (Bub)" then
			local npcs = Workspace:FindFirstChild("NPCs")
			local npc = npcs and npcs:FindFirstChild("Bub")
			if npc then
				return npc:GetPivot().Position + Vector3.new(0, 3, 0)
			end
		elseif name == "Friend Boost" then
			local fb = Workspace:FindFirstChild("FriendBoost")
			local hb = fb and fb:FindFirstChild("Hitbox")
			if hb and hb:IsA("BasePart") then
				return hb.Position + Vector3.new(0, 4, 0)
			end
		elseif name == "Craft Machine" then
			local cm = Workspace:FindFirstChild("CraftingMachine")
			if cm then
				return cm:GetPivot().Position + Vector3.new(0, 4, 0)
			end
		elseif name == "Dungeon Portal" then
			local dp = Workspace:FindFirstChild("dungeon portal")
			if dp then
				return dp:GetPivot().Position + Vector3.new(0, 4, 0)
			end
		end
		return nil
	end

	local function canAffordNextBaseUpgrade()
		local cash = LocalPlayer:FindFirstChild("leaderstats") and LocalPlayer.leaderstats:FindFirstChild("Cash")
		local cashVal = cash and tonumber(cash.Value) or 0
		return cashVal >= 0
	end

	local function runAutoBaseStep()
		if not canAffordNextBaseUpgrade() then
			return
		end
		local minInt = RemoteSchema.BaseUpgradePurchase.minInterval
		callVerifiedRemote("BaseUpgradePurchase", {})
		task.wait(minInt)
	end

	local function runAutoTreadmillStep()
		callVerifiedRemote("TreadmillUpgrade", {})
	end

	local function runAutoLuckStep()
		callVerifiedRemote("LuckMachineUpgrade", state.luckUpgradeMode)
	end

	local function runAutoClearStep()
		callVerifiedRemote("BackpackCapClear", { Side = state.clearSide })
	end

	local function updateAutoProgressLoop()
		setLoop("AutoProgress", state.autoProgress, function()
			return math.max(state.loopDelay, 0.6)
		end, function()
			if not state.autoProgress then
				return
			end
			runAutoBaseStep()
			if not state.autoProgress then
				return
			end
			task.wait(0.2)
			runAutoTreadmillStep()
			if not state.autoProgress then
				return
			end
			task.wait(0.2)
			runAutoLuckStep()
		end)
	end

	local StatisticsTab = Window:CreateTab("Statistics", 0)
	local ProgressTab = Window:CreateTab("Auto Progress", 0)
	local ShopTab = Window:CreateTab("Shop & Upgrades", 0)
	local PacksTab = Window:CreateTab("Packs & Units", 0)
	local TeleportTab = Window:CreateTab("Teleport", 0)
	local UtilsTab = Window:CreateTab("Utils", 0)
	local ExperimentalTab = Window:CreateTab("Experimental", 0)

	StatisticsTab:CreateSection("Live Player Data")
	local _, _, _, leaderstatsPara = StatisticsTab:CreateParagraph({
		Title = "Leaderstats",
		Content = "No data"
	})
	local _, _, _, attributesPara = StatisticsTab:CreateParagraph({
		Title = "Player Attributes",
		Content = "No data"
	})

	local function clearLeaderstatsConns()
		for _, c in ipairs(leaderstatsConns) do
			c:Disconnect()
		end
		table.clear(leaderstatsConns)
	end

	local function bindLeaderstats(folder)
		if leaderstatsRef == folder then
			return
		end
		clearLeaderstatsConns()
		leaderstatsRef = folder
		statsDirty = true
		if not folder then
			return
		end
		local function watchChild(child)
			if child:IsA("ValueBase") then
				table.insert(leaderstatsConns, child.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end
		for _, child in ipairs(folder:GetChildren()) do
			watchChild(child)
		end
		table.insert(leaderstatsConns, folder.ChildAdded:Connect(function(child)
			watchChild(child)
			statsDirty = true
		end))
		table.insert(leaderstatsConns, folder.ChildRemoved:Connect(function()
			statsDirty = true
		end))
	end

	task.spawn(function()
		local ls = LocalPlayer:WaitForChild("leaderstats", 10)
		if ls and not state.unloaded then
			bindLeaderstats(ls)
		end
	end)

	table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))

	table.insert(connections, LocalPlayer.ChildRemoved:Connect(function(child)
		if child == leaderstatsRef then
			bindLeaderstats(nil)
		end
	end))

	table.insert(connections, LocalPlayer.AttributeChanged:Connect(function()
		statsDirty = true
	end))

	setLoop("StatisticsRefresh", true, 0.75, function()
		if not statsDirty then
			return
		end
		statsDirty = false

		if leaderstatsRef and leaderstatsRef.Parent then
			local items = {}
			for _, child in ipairs(leaderstatsRef:GetChildren()) do
				if child:IsA("ValueBase") then
					local raw = child.Value
					local str
					if type(raw) == "number" then
						str = formatNumber(raw)
					elseif type(raw) == "table" or typeof(raw) == "Instance" then
						str = typeof(raw)
					else
						str = tostring(raw)
					end
					table.insert(items, { name = child.Name, text = child.Name .. ": " .. str })
				end
			end
			table.sort(items, function(a, b) return a.name < b.name end)
			if #items > 0 then
				local lines = {}
				for _, item in ipairs(items) do
					table.insert(lines, item.text)
				end
				leaderstatsPara:SetContent(table.concat(lines, "\n"))
			else
				leaderstatsPara:SetContent("No data")
			end
		else
			leaderstatsPara:SetContent("No data")
		end

		local attrs = LocalPlayer:GetAttributes()
		local attrList = {}
		for k, v in pairs(attrs) do
			local str
			if type(v) == "number" then
				str = formatNumber(v)
			elseif type(v) == "table" or typeof(v) == "Instance" then
				str = typeof(v)
			else
				str = tostring(v)
			end
			table.insert(attrList, { name = k, text = k .. ": " .. str })
		end
		table.sort(attrList, function(a, b) return a.name < b.name end)
		if #attrList > 0 then
			local lines = {}
			for _, item in ipairs(attrList) do
				table.insert(lines, item.text)
			end
			attributesPara:SetContent(table.concat(lines, "\n"))
		else
			attributesPara:SetContent("No data")
		end
	end)

	ProgressTab:CreateSection("Progression Chain")
	local _, _, _, nextGoalPara = ProgressTab:CreateParagraph({
		Title = "Next Goal",
		Content = "Checking live state..."
	})

	setLoop("NextGoalRefresh", true, 1.0, function()
		local pm = getOwnPlotModel()
		local baseLevel = pm and tonumber(pm:GetAttribute("Level")) or 0
		local luckLevel = tonumber(LocalPlayer:GetAttribute("LuckLevel")) or 0
		local ls = LocalPlayer:FindFirstChild("leaderstats")
		local cashObj = ls and ls:FindFirstChild("Cash")
		local speedObj = ls and ls:FindFirstChild("Speed")
		local cashVal = cashObj and tonumber(cashObj.Value) or 0
		local speedVal = speedObj and tonumber(speedObj.Value) or 0
		local text = string.format(
			"Base Level: %s | Luck Level: %s\nCash: %s | Speed: %s\nExact next-level costs require BaseUpgradeConfig and TreadmillConfig.",
			formatNumber(baseLevel), formatNumber(luckLevel), formatNumber(cashVal), formatNumber(speedVal)
		)
		nextGoalPara:SetContent(text)
	end)

	automationToggles.master = ProgressTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Runs verified Base, Treadmill, and Luck upgrades in sequence",
		Flag = "abg_auto_progress",
		CurrentValue = false,
		Callback = function(val)
			state.autoProgress = val
			updateAutoProgressLoop()
		end
	})

	ProgressTab:CreateSlider({
		Name = "Automation Delay",
		Description = "Delay in seconds between automation ticks",
		Range = { 0.5, 10 },
		Increment = 0.5,
		CurrentValue = 1.0,
		Suffix = "s",
		Flag = "abg_loop_delay",
		Callback = function(val)
			state.loopDelay = val
		end
	})

	ProgressTab:CreateSection("Individual Automations")
	automationToggles.baseUpgrade = ProgressTab:CreateToggle({
		Name = "Auto Base Upgrade",
		Description = "Periodically invokes BaseUpgrade.Purchase",
		Flag = "abg_auto_base",
		CurrentValue = false,
		Callback = function(val)
			state.autoBaseUpgrade = val
			setLoop("AutoBaseUpgrade", val, function()
				return math.max(state.loopDelay, RemoteSchema.BaseUpgradePurchase.minInterval)
			end, runAutoBaseStep)
		end
	})

	automationToggles.treadmillUpgrade = ProgressTab:CreateToggle({
		Name = "Auto Treadmill Upgrade",
		Description = "Periodically invokes Treadmill.Upgrade",
		Flag = "abg_auto_treadmill",
		CurrentValue = false,
		Callback = function(val)
			state.autoTreadmillUpgrade = val
			setLoop("AutoTreadmillUpgrade", val, function()
				return math.max(state.loopDelay, RemoteSchema.TreadmillUpgrade.minInterval)
			end, runAutoTreadmillStep)
		end
	})

	automationToggles.luckUpgrade = ProgressTab:CreateToggle({
		Name = "Auto Luck Machine Upgrade",
		Description = "Periodically invokes LuckMachine.Upgrade using selected mode",
		Flag = "abg_auto_luck",
		CurrentValue = false,
		Callback = function(val)
			state.autoLuckUpgrade = val
			setLoop("AutoLuckUpgrade", val, function()
				return math.max(state.loopDelay, RemoteSchema.LuckMachineUpgrade.minInterval)
			end, runAutoLuckStep)
		end
	})

	ShopTab:CreateSection("Verified Upgrades")
	ShopTab:CreateDropdown({
		Name = "Luck Upgrade Mode",
		Description = "Select whether LuckMachine.Upgrade buys One or Max",
		Options = GameData.LuckMachineSettings.UpgradeModes,
		CurrentOption = "One",
		MultipleOptions = false,
		Flag = "abg_luck_mode",
		Callback = function(opt)
			if type(opt) == "string" then
				state.luckUpgradeMode = opt
			end
		end
	})

	ShopTab:CreateButton({
		Name = "Upgrade Luck Machine",
		Description = "Fires LuckMachine.Upgrade once with selected mode",
		Interact = "Upgrade",
		Callback = function()
			runAutoLuckStep()
		end
	})

	ShopTab:CreateButton({
		Name = "Upgrade Base",
		Description = "Fires BaseUpgrade.Purchase once",
		Interact = "Upgrade",
		Callback = function()
			runAutoBaseStep()
		end
	})

	ShopTab:CreateButton({
		Name = "Upgrade Treadmill",
		Description = "Fires Treadmill.Upgrade once",
		Interact = "Upgrade",
		Callback = function()
			runAutoTreadmillStep()
		end
	})

	ShopTab:CreateButton({
		Name = "Exit Treadmill",
		Description = "Sends Treadmill.ExitRequest to leave training",
		Interact = "Exit",
		Callback = function()
			callVerifiedRemote("TreadmillExitRequest")
		end
	})

	ShopTab:CreateSection("Unverified Shop & Claims (Notify Only)")
	ShopTab:CreateDropdown({
		Name = "Select Aura",
		Description = "Observed aura IDs from spy log",
		Options = GameData.Inferred.KnownAuras,
		CurrentOption = GameData.Inferred.KnownAuras[1],
		MultipleOptions = false,
		Flag = "abg_aura_select",
		Callback = function(opt)
			if type(opt) == "string" then
				state.selectedAura = opt
			end
		end
	})

	ShopTab:CreateButton({
		Name = "Purchase Selected Aura",
		Description = "Unverified: Auras.Purchase missing from provided files",
		Interact = "Buy Aura",
		Callback = notifyUnverified
	})

	ShopTab:CreateDropdown({
		Name = "Select Coach",
		Description = "Observed coach IDs from spy log",
		Options = GameData.Inferred.KnownCoaches,
		CurrentOption = GameData.Inferred.KnownCoaches[1],
		MultipleOptions = false,
		Flag = "abg_coach_select",
		Callback = function(opt)
			if type(opt) == "string" then
				state.selectedCoach = opt
			end
		end
	})

	ShopTab:CreateButton({
		Name = "Purchase Selected Coach",
		Description = "Unverified: Coaches.Purchase missing from provided files",
		Interact = "Buy Coach",
		Callback = notifyUnverified
	})

	ShopTab:CreateButton({
		Name = "Equip Selected Coach",
		Description = "Unverified: Coaches.Equip missing from provided files",
		Interact = "Equip Coach",
		Callback = notifyUnverified
	})

	ShopTab:CreateDropdown({
		Name = "Select Christmas Gift",
		Description = "Observed gift IDs from spy log",
		Options = GameData.Inferred.KnownGifts,
		CurrentOption = GameData.Inferred.KnownGifts[1],
		MultipleOptions = false,
		Flag = "abg_gift_select",
		Callback = function(opt)
			if type(opt) == "string" then
				state.selectedGift = opt
			end
		end
	})

	ShopTab:CreateButton({
		Name = "Open Selected Gift",
		Description = "Unverified: Christmas.OpenGift missing from provided files",
		Interact = "Open Gift",
		Callback = notifyUnverified
	})

	ShopTab:CreateButton({
		Name = "Claim Daily Reward",
		Description = "Unverified: Daily.Claim missing from provided files",
		Interact = "Claim",
		Callback = notifyUnverified
	})

	ShopTab:CreateButton({
		Name = "Claim Index Reward",
		Description = "Unverified: Index.ClaimReward missing from provided files",
		Interact = "Claim",
		Callback = notifyUnverified
	})

	ShopTab:CreateButton({
		Name = "Request Rebirth",
		Description = "Unverified: Rebirth.Request missing from provided files",
		Interact = "Rebirth",
		Callback = notifyUnverified
	})

	PacksTab:CreateSection("Backpack & Placement")
	PacksTab:CreateDropdown({
		Name = "Clear Backpack Side",
		Description = "Choose Units or Packs for BackpackCap.Clear",
		Options = GameData.BackpackCapSides,
		CurrentOption = "Units",
		MultipleOptions = false,
		Flag = "abg_clear_side",
		Callback = function(opt)
			if type(opt) == "string" then
				state.clearSide = opt
			end
		end
	})

	PacksTab:CreateButton({
		Name = "Clear Backpack Extras",
		Description = "Invokes BackpackCap.Clear on selected side",
		Interact = "Clear",
		Callback = function()
			Gui:ConfirmationAction({
				Title = "Clear Backpack",
				Message = "Clear extra " .. state.clearSide .. " from your backpack?",
				ConfirmText = "Clear",
				CancelText = "Cancel",
				OnConfirm = function()
					runAutoClearStep()
				end,
				OnCancel = function() end
			})
		end
	})

	automationToggles.clearBackpack = PacksTab:CreateToggle({
		Name = "Auto Clear Backpack",
		Description = "Periodically invokes BackpackCap.Clear for selected side",
		Flag = "abg_auto_clear_bp",
		CurrentValue = false,
		Callback = function(val)
			state.autoClearBackpack = val
			setLoop("AutoClearBackpack", val, function()
				return math.max(state.loopDelay * 2, RemoteSchema.BackpackCapClear.minInterval)
			end, runAutoClearStep)
		end
	})

	PacksTab:CreateButton({
		Name = "Place Equipped Pack",
		Description = "Places currently equipped pack at your position in owned plot",
		Interact = "Place",
		Callback = function()
			local char, _, root = getCharacter()
			if not char or not root then
				return
			end
			local equippedTool = char:FindFirstChildOfClass("Tool")
			local packId = equippedTool and equippedTool:GetAttribute("PackId")
			if type(packId) ~= "string" then
				Gui:Notify({ Title = "Place Pack", Content = "Equip a pack tool first", Duration = 3 })
				return
			end
			callVerifiedRemote("PacksPlaceOwned", { PackId = packId, Position = root.Position })
		end
	})

	PacksTab:CreateSection("Unverified Pack Controls (Notify Only)")
	PacksTab:CreateButton({
		Name = "Equip Best Units",
		Description = "Unverified: Packs.EquipBest missing from provided files",
		Interact = "Equip Best",
		Callback = notifyUnverified
	})

	PacksTab:CreateButton({
		Name = "Request Craft Stock",
		Description = "Unverified: Craft.Stock missing from provided files",
		Interact = "Check Stock",
		Callback = notifyUnverified
	})

	TeleportTab:CreateSection("Movement Engine")
	TeleportTab:CreateDropdown({
		Name = "Movement Method",
		Description = "Method used for all character movement",
		Options = { "Teleport", "Tween", "Click To Move" },
		CurrentOption = "Teleport",
		MultipleOptions = false,
		Flag = "abg_move_method",
		Callback = function(opt)
			if type(opt) == "string" then
				state.movementMethod = opt
			end
		end
	})

	automationToggles.clickDestination = TeleportTab:CreateToggle({
		Name = "Click Destination",
		Description = "When ON, clicking or tapping in the world moves your character there",
		Flag = "abg_click_dest",
		CurrentValue = false,
		Callback = function(val)
			state.clickDestination = val
			if not val then
				removeJobsByOwner("ManualClick")
				hideDestinationMarker()
			end
		end
	})

	TeleportTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Shows a neon marker at the active movement destination",
		Flag = "abg_show_marker",
		CurrentValue = true,
		Callback = function(val)
			state.showDestinationMarker = val
			if not val then
				hideDestinationMarker()
			end
		end
	})

	TeleportTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Uses PathfindingService waypoints for Click To Move",
		Flag = "abg_use_pathfinding",
		CurrentValue = false,
		Callback = function(val)
			state.usePathfinding = val
		end
	})

	TeleportTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Movement speed in studs per second for Tween mode",
		Range = { 10, 300 },
		Increment = 5,
		CurrentValue = 60,
		Suffix = " st/s",
		Flag = "abg_tween_speed",
		Callback = function(val)
			state.tweenSpeed = val
		end
	})

	TeleportTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "Distance threshold in studs to consider destination reached",
		Range = { 1, 15 },
		Increment = 1,
		CurrentValue = 4,
		Suffix = " st",
		Flag = "abg_arrival_dist",
		Callback = function(val)
			state.arrivalDistance = val
		end
	})

	TeleportTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Maximum seconds before walking falls back to Tween",
		Range = { 2, 30 },
		Increment = 1,
		CurrentValue = 10,
		Suffix = "s",
		Flag = "abg_move_timeout",
		Callback = function(val)
			state.moveTimeout = val
		end
	})

	TeleportTab:CreateSection("Locations")
	TeleportTab:CreateDropdown({
		Name = "Target Location",
		Description = "Select a verified world location",
		Options = { "Own Plot", "Aura Shop (Acy)", "Sell NPC (Bub)", "Friend Boost", "Craft Machine", "Dungeon Portal" },
		CurrentOption = "Own Plot",
		MultipleOptions = false,
		Flag = "abg_target_loc",
		Callback = function(opt)
			if type(opt) == "string" then
				state.selectedLocation = opt
			end
		end
	})

	TeleportTab:CreateButton({
		Name = "Move To Selected",
		Description = "Moves character to selected location using Movement Method",
		Interact = "Move",
		Callback = function()
			local pos = resolveKnownLocation(state.selectedLocation)
			if not pos then
				Gui:Notify({ Title = "Teleport", Content = "Location not found: " .. tostring(state.selectedLocation), Duration = 3 })
				return
			end
			submitJob("ManualClick", 100, state.selectedLocation, function(isCancelled)
				moveTo(pos, { isCancelled = isCancelled })
			end)
		end
	})

	TeleportTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels manual click and active manual movement",
		Interact = "Cancel",
		Callback = function()
			removeJobsByOwner("ManualClick")
			hideDestinationMarker()
		end
	})

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not state.clickDestination or state.unloaded then
			return
		end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isMouse and not isTouch then
			return
		end
		local camera = Workspace.CurrentCamera
		local char, humanoid, rootPart = getCharacter()
		if not camera or not char or not humanoid or not rootPart then
			return
		end
		local ray
		if isMouse then
			local loc = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(loc.X, loc.Y)
		else
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or not result.Instance then
			if os.clock() - state.lastDestinationNotify >= 3 then
				state.lastDestinationNotify = os.clock()
				Gui:Notify({ Title = "Click Destination", Content = "No valid destination", Duration = 2 })
			end
			return
		end
		local yOffset = humanoid.HipHeight + (rootPart.Size.Y * 0.5)
		local targetPos = result.Position + Vector3.new(0, yOffset, 0)
		submitJob("ManualClick", 100, "ManualClickTarget", function(isCancelled)
			moveTo(targetPos, { isCancelled = isCancelled })
		end)
	end))

	UtilsTab:CreateSection("Automation Control")
	UtilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Disables every automation toggle, clears queued jobs, and resets generations",
		Interact = "Stop All",
		Callback = function()
			for _, toggleObj in pairs(automationToggles) do
				if toggleObj and toggleObj.Set then
					pcall(function() toggleObj:Set(false) end)
				end
			end
			for k in pairs(generation) do
				if k ~= "StatisticsRefresh" and k ~= "MovementScheduler" and k ~= "NextGoalRefresh" then
					generation[k] = (generation[k] or 0) + 1
				end
			end
			table.clear(schedulerQueue)
			if currentJob then
				currentJob.cancelled = true
			end
			cancelActiveMovement()
			hideDestinationMarker()
			table.clear(charRegs)
			applyCharacterControllers()
			Gui:Notify({ Title = "Automation", Content = "All automations stopped", Duration = 3 })
		end
	})

	automationToggles.antiAfk = UtilsTab:CreateToggle({
		Name = "Anti-AFK",
		Description = "Periodically triggers AntiAfk.Rejoin and VirtualUser pulse",
		Flag = "abg_anti_afk",
		CurrentValue = false,
		Callback = function(val)
			state.autoAntiAfk = val
			setLoop("AntiAfk", val, function()
				return GameData.AntiAfkSettings.CooldownSeconds
			end, function()
				callVerifiedRemote("AntiAfkRejoin")
				pcall(function()
					local vu = game:GetService("VirtualUser")
					if vu then
						vu:CaptureController()
						vu:ClickButton2(Vector2.new())
					end
				end)
			end)
		end
	})

	UtilsTab:CreateSection("Leaderboards & Mount")
	UtilsTab:CreateDropdown({
		Name = "Leaderboard Category",
		Description = "Select a verified leaderboard category to query",
		Options = GameData.LeaderboardCategories,
		CurrentOption = "Cash",
		MultipleOptions = false,
		Flag = "abg_lb_category",
		Callback = function(opt)
			if type(opt) == "string" then
				state.selectedLeaderboard = opt
			end
		end
	})

	UtilsTab:CreateButton({
		Name = "Fetch Leaderboard",
		Description = "Invokes Leaderboards.Get for selected category",
		Interact = "Fetch",
		Callback = function()
			local ok, res = callVerifiedRemote("LeaderboardsGet", state.selectedLeaderboard, "AllTime")
			if ok and type(res) == "table" and type(res.Rows) == "table" then
				Gui:Notify({ Title = "Leaderboard", Content = state.selectedLeaderboard .. ": " .. tostring(#res.Rows) .. " entries loaded", Duration = 3 })
			end
		end
	})

	UtilsTab:CreateButton({
		Name = "Toggle Mount",
		Description = "Fires Cosmetics.MountToggle",
		Interact = "Toggle",
		Callback = function()
			callVerifiedRemote("CosmeticsMountToggle")
		end
	})

	ExperimentalTab:CreateSection("Unverified Remotes (Notify Only)")
	ExperimentalTab:CreateButton({
		Name = "Accept Trade",
		Description = "Experimental / Unverified: Trade.Accept missing from provided files",
		Interact = "Accept",
		Callback = notifyUnverified
	})

	ExperimentalTab:CreateButton({
		Name = "Cancel Trade",
		Description = "Experimental / Unverified: Trade.Cancel missing from provided files",
		Interact = "Cancel",
		Callback = notifyUnverified
	})

	ExperimentalTab:CreateButton({
		Name = "Boost Treadmill",
		Description = "Experimental / Unverified: Treadmill.Boost UUID source missing from provided files",
		Interact = "Boost",
		Callback = notifyUnverified
	})

	ExperimentalTab:CreateButton({
		Name = "Fetch Guild Info",
		Description = "Experimental / Unverified: Guilds.Get missing from provided files",
		Interact = "Get Guild",
		Callback = notifyUnverified
	})

	ExperimentalTab:CreateButton({
		Name = "Toggle HideBoosts Setting",
		Description = "Experimental / Unverified: Settings.Update missing from provided files",
		Interact = "Toggle",
		Callback = notifyUnverified
	})

	return {
		Tabs = {
			Statistics = StatisticsTab,
			Progress = ProgressTab,
			Shop = ShopTab,
			Packs = PacksTab,
			Teleport = TeleportTab,
			Utils = UtilsTab,
			Experimental = ExperimentalTab
		},
		Unload = function()
			state.unloaded = true
			for k in pairs(generation) do
				generation[k] = (generation[k] or 0) + 1
			end
			table.clear(schedulerQueue)
			if currentJob then
				currentJob.cancelled = true
			end
			cancelActiveMovement()
			if destinationMarker then
				destinationMarker:Destroy()
				destinationMarker = nil
			end
			clearLeaderstatsConns()
			for _, conn in ipairs(connections) do
				pcall(function() conn:Disconnect() end)
			end
			table.clear(connections)
			table.clear(charRegs)
		end
	}
end

return Framework
