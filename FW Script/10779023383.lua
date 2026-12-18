local Framework = {}

function Framework.AddScript(Window, Gui)
	local Services = {
		Players = game:GetService("Players"),
		ReplicatedStorage = game:GetService("ReplicatedStorage"),
		UserInputService = game:GetService("UserInputService"),
		TweenService = game:GetService("TweenService"),
		RunService = game:GetService("RunService"),
		GuiService = game:GetService("GuiService"),
		Lighting = game:GetService("Lighting"),
		HttpService = game:GetService("HttpService"),
		PathfindingService = game:GetService("PathfindingService"),
	}
	local LocalPlayer = Services.Players.LocalPlayer

	local Handle = { Tabs = {}, Tab = nil, Unload = function() end }
	local alive = true
	local connections = {}
	local cleanups = {}
	local generations = {}
	local running = {}
	local unloadAll

	Handle.Unload = function()
		if unloadAll then
			unloadAll()
		end
	end

	local function publishHandle()
		if getgenv then
			local env = getgenv()
			local prev = env.DdFrameworkInstance
			if prev and prev ~= Handle and type(prev.Unload) == "function" then
				pcall(function()
					prev.Unload()
				end)
			end
			env.DdFrameworkInstance = Handle
		end
		if _G then
			local prev = _G.DdFrameworkInstance
			if prev and prev ~= Handle and type(prev.Unload) == "function" then
				pcall(function()
					prev.Unload()
				end)
			end
			_G.DdFrameworkInstance = Handle
		end
	end

	publishHandle()

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(conn)
		if conn then
			table.insert(connections, conn)
		end
		return conn
	end

	local function clearTable(t)
		if table.clear then
			table.clear(t)
			return
		end
		for k in pairs(t) do
			t[k] = nil
		end
	end

	local function pack(...)
		local t = {}
		t.n = select("#", ...)
		for i = 1, t.n do
			t[i] = select(i, ...)
		end
		return t
	end

	local unpackArgs = table.unpack
	if type(unpackArgs) ~= "function" then
		unpackArgs = unpack
	end

	local function notify(title, content)
		if not Gui then
			return
		end
		local payload = { Title = tostring(title), Content = tostring(content) }
		if type(Gui.Notify) == "function" then
			local ok = pcall(function()
				Gui:Notify(payload)
			end)
			if ok then
				return
			end
		end
		if type(Gui.Notification) == "function" then
			pcall(function()
				Gui:Notification(payload)
			end)
		end
	end

	local GameData = {
		Sources = {
			AdminFx = "Players.dodol159.PlayerScripts.AdminFx",
			Advent = "Players.dodol159.PlayerScripts.Advent",
			SpyLog = "Runtime Remote Spy Log",
		},
		Currencies = {
			cash = { type = "number", observed = true, source = "Data.Sync" },
			balance = { type = "number", observed = true, source = "Data.Sync" },
		},
		TutorialSteps = {
			order = { "walk", "rescue", "pen", "train", "shoes", "done" },
			terminal = "done",
			source = "Data.Sync sequence",
		},
		Animals = {
			reel = {
				Farm = { "Chicken", "Pig", "Cow", "Horse" },
				Desert = { "Lizard", "Camel", "Rattlesnake", "Scorpion" },
			},
			observedCaught = { "Chicken", "Pig", "Cow", "Horse", "Camel" },
			observedFields = { id = "string", uid = "number", mutation = "string", size = "string", bag = "boolean", bar = "boolean" },
			source = "Walk.Result reel + Data.Sync animals",
		},
		Biomes = {
			Farm = { observed = true, luckSample = 1.4314166240922024, oddsSample = 1.2987006240516237 },
			Desert = { observed = true, luckSample = 26.73074243235415, oddsSample = 37.03703703703704 },
		},
		Mutations = {
			Diamond = { observed = true, luckSample = 1001.7425495866864, oddsSample = 1111.111111111111 },
			Platinum = { observed = true, luckSample = 26.73074243235415, oddsSample = 37.03703703703704 },
		},
		Sizes = {
			Big = { observed = true },
		},
		Flags = {
			adventAura = { type = "boolean", default = false },
			offBoards = { type = "boolean", default = false },
			adventBase = { type = "boolean", default = false },
			groupWalk = { type = "boolean", default = false },
			VIPPackSafe = { type = "boolean", default = false },
			starterMissions = { type = "boolean", default = false },
			firstWalkDone = { type = "boolean", default = false },
			VIPPack = { type = "boolean", default = false },
			starterPack = { type = "boolean", default = false },
			sleighTaught = { type = "boolean", default = false },
			welcome = { type = "number", values = { 1, 2, 3 }, default = 0 },
		},
		Poles = {
			tiers = { 1, 2, 3, 4 },
			observedOwnedSequence = { { 1, 2 }, { 1, 2, 4 }, { 1, 2, 3, 4 } },
			observedCosts = { [2] = 36.5, [3] = 250000, [4] = 2500000 },
			costNote = "derived from Data.Sync cash deltas; exact formulas not in provided files",
		},
		BeamTiers = {
			observed = { 1, 2, 3, 4, 5, 6 },
			observedCosts = { [3] = 12500, [4] = 1000000, [5] = 10000000 },
			costNote = "tier 2 and 6 costs not confidently isolated from spy log",
		},
		PenLevels = {
			observed = { 1 },
			observedCosts = { [1] = 5000 },
		},
		Settings = {
			keys = {
				nightTime = { type = "boolean" },
				jumpView = { type = "string" },
				power = { type = "number" },
				myPets = { type = "boolean" },
				normalSizes = { type = "boolean" },
				otherPets = { type = "boolean" },
				extraDecor = { type = "string", values = { "auto", "off" } },
				sfx = { type = "number" },
				autoSellBelow = { type = "string" },
				music = { type = "number" },
				otherAuras = { type = "boolean" },
			},
			saveArgOrder = { "music", "sfx", "otherPets", "myPets", "otherAuras", "normalSizes", "nightTime" },
			detailArgTypes = { key = "string", value = "boolean|string|number" },
		},
		Missions = {
			structure = { start = "number", played = "number", caught = "boolean", jumps = "number" },
		},
		Playtime = {
			structure = { seconds = "number", claimed = "table", on = "boolean" },
			observedClaimRewards = { [1] = 552003240 },
			claimIndexRange = { 1, 4 },
		},
		FirstWeek = {
			structure = { start = "number", day = "number", at = "number" },
			observedClaimRewards = { [1] = 15000 },
		},
		Stats = {
			keys = { boostThanks = "number", serverBoosts = "number", luckiestOdds = "number" },
		},
		Lucky = {
			useRemote = "Robux.UseLucky",
			useArg = true,
			observedBonusSources = { "Lucky" },
			observedBonusMultiplierSample = 473,
			observedLuckBefore = 1.4314166240922024,
			observedLuckAfter = 1001.7425495866864,
		},
		BiomesWant = {
			knownNames = { "JingleLlama", "PeppermintKitty", "SantaClaws", "CarolHydra", "SnowGlobeUnicorn", "KingChonk" },
		},
		WorkspacePaths = {
			AdventCalendar = { path = "Workspace.AdventCalendar", children = { "Calendar", "Pad" } },
			AdventCalendarDoors = { path = "Workspace.AdventCalendar.Calendar.Doors" },
		},
		AdminFx = {
			Config = {
				FxSeconds = { key = "Config.Admin.FxSeconds", type = "number", verified = false },
				Soon = { key = "Config.Admin.Soon", type = "number", verified = false },
				DefaultTheme = { key = "Config.Admin.Theme", type = "string", verified = false },
				ThemeSchema = {
					Light = { type = "table", usage = "Lighting property name => value overrides" },
					Tint = { type = "table", usage = "ColorCorrectionEffect property overrides (TintColor, Saturation, Contrast, Brightness)" },
					Sparkle = { type = "array<Color3>", usage = "converted to ColorSequence" },
					Confetti = { type = "array<Color3>", usage = "converted to ColorSequence" },
				},
				Motes = {
					Box = { key = "Config.Admin.Motes.Box", type = "Vector3", verified = false },
					Lift = { key = "Config.Admin.Motes.Lift", type = "number", verified = false },
					Sparkle = { Rate = "number", Life = "number", Speed = "number", Size = "number" },
					Confetti = { Rate = "number", Life = "number", Fall = "number", Spin = "number", Size = "number" },
				},
				SparkleImage = { key = "Config.Products.Images.sparkle", type = "asset id string", verified = false },
			},
			Defaults = {
				ColorCorrection = { TintColor = "Color3.new(1,1,1)", Saturation = 0, Contrast = 0, Brightness = 0 },
				TweenInfo = { Time = "FxSeconds", EasingStyle = "Sine", EasingDirection = "InOut" },
				AdminAbuseTintName = "AdminAbuseTint",
			},
			ParticleEmitter = {
				Sparkle = {
					Shape = "Enum.ParticleEmitterShape.Box",
					ShapeStyle = "Enum.ParticleEmitterShapeStyle.Volume",
					LightInfluence = 0,
					Rotation = "0..360",
					SpreadAngle = "180,180",
					RotSpeed = "-40..40",
					LightEmission = 1,
					SpeedRange = "0.4*Speed..Speed",
					LifetimeRange = "0.7*Life..Life",
					SizeSequence = { { 0, 0 }, { 0.3, "Size" }, { 0.7, "Size" }, { 1, 0 } },
					SizeJitter = 0.4,
				},
				Confetti = {
					Shape = "Enum.ParticleEmitterShape.Box",
					ShapeStyle = "Enum.ParticleEmitterShapeStyle.Volume",
					LightInfluence = 0,
					Rotation = "0..360",
					SpeedRange = "0..1",
					Acceleration = "0, -Fall, 0",
					Drag = 0.5,
					RotSpeed = "-Spin..Spin",
					LightEmission = 0.3,
					SizeScale = 0.3,
					SquashSequence = { 0.6, -0.6, 0.6, -0.6, 0.6 },
					TransparencySequence = { { 0, 1 }, { 0.1, 0 }, { 0.85, 0 }, { 1, 1 } },
				},
			},
			Attributes = {
				LocalPlayer = { "AdminAbuseLive", "AdminAbuseSoon", "AuroraLive" },
				ReplicatedStorage = { AdminEvents = "JSON array of {starts, ends, theme}" },
			},
		},
		Advent = {
			Config = {
				Pad = {
					Reach = { key = "Config.Advent.Pad.Reach", type = "number", verified = false },
					OpenHeight = { key = "Config.Advent.Pad.OpenHeight", type = "number", verified = false },
				},
				Swing = {
					Degrees = { key = "Config.Advent.Swing.Degrees", type = "number", verified = false },
				},
			},
			TutorialGate = { requiresTutorial = "done" },
		},
		Inferred = {
			poleCostCurve = "not derivable from provided files",
			beamCostCurve = "not derivable from provided files",
			eggData = "no egg data present in provided files",
			rarityOrder = "no rarity data present in provided files",
			stageData = "no stage data present in provided files",
			animationData = "no animation skip config present in provided files",
		},
		Missing = {
			files = {
				"ReplicatedStorage.Config",
				"ReplicatedStorage.Foundation.ClientData",
				"ReplicatedStorage.Foundation.PadWatch",
				"ReplicatedStorage.Foundation.Windows",
				"ReplicatedStorage.Advent",
				"Players.dodol159.PlayerScripts.Advent.Panel",
				"All server-side scripts",
			},
			data = {
				"Actual numeric values for all AdminFx Config keys",
				"Actual numeric values for Advent Config keys",
				"All shop/egg/pet/upgrade price tables",
				"All rarity, egg, stage, or animation configuration",
			},
		},
	}

	local RemoteSchema = {
		AnalyticsAlive = { path = { "Remotes", "Analytics", "Alive" }, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified" },
		AnalyticsReport = { path = { "Remotes", "Analytics", "Report" }, kind = "RemoteEvent", params = { { name = "tag", type = "string" } }, minInterval = 0.5, status = "verified" },
		WalkStart = { path = { "Remotes", "Walk", "Start" }, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified" },
		WalkEnd = { path = { "Remotes", "Walk", "End" }, kind = "RemoteEvent", params = { { name = "score", type = "number" } }, minInterval = 0.1, status = "verified" },
		WalkDone = { path = { "Remotes", "Walk", "Done" }, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified" },
		BackpackPlace = { path = { "Remotes", "Backpack", "Place" }, kind = "RemoteFunction", params = {}, minInterval = 0.3, status = "verified" },
		BackpackUnequip = { path = { "Remotes", "Backpack", "Unequip" }, kind = "RemoteFunction", params = { { name = "uid", type = "number" } }, minInterval = 0.3, status = "verified" },
		BackpackEquipBest = { path = { "Remotes", "Backpack", "EquipBest" }, kind = "RemoteFunction", params = {}, minInterval = 0.5, status = "verified" },
		BeamsMount = { path = { "Remotes", "Beams", "Mount" }, kind = "RemoteFunction", params = {}, minInterval = 0.5, status = "verified" },
		BeamsDismount = { path = { "Remotes", "Beams", "Dismount" }, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified" },
		BeamsUpgrade = { path = { "Remotes", "Beams", "Upgrade" }, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified" },
		BeamsTap = { path = { "Remotes", "Beams", "Tap" }, kind = "RemoteEvent", params = {}, minInterval = 0.15, status = "verified" },
		PolesBuy = { path = { "Remotes", "Poles", "Buy" }, kind = "RemoteFunction", params = { { name = "tier", type = "number", values = { 1, 2, 3, 4 } } }, minInterval = 0.5, status = "verified" },
		PolesEquip = { path = { "Remotes", "Poles", "Equip" }, kind = "RemoteFunction", params = { { name = "tier", type = "number", values = { 1, 2, 3, 4 } } }, minInterval = 0.5, status = "verified" },
		RobuxUseLucky = { path = { "Remotes", "Robux", "UseLucky" }, kind = "RemoteFunction", params = { { name = "use", type = "boolean", values = { true } } }, minInterval = 0.5, status = "verified" },
		FirstWeekView = { path = { "Remotes", "FirstWeek", "View" }, kind = "RemoteFunction", params = {}, minInterval = 1, status = "verified" },
		FirstWeekClaim = { path = { "Remotes", "FirstWeek", "Claim" }, kind = "RemoteFunction", params = {}, minInterval = 2, status = "verified" },
		SellSell = { path = { "Remotes", "Sell", "Sell" }, kind = "RemoteFunction", params = { { name = "uids", type = "table" } }, minInterval = 0.5, status = "verified" },
		AdventView = { path = { "Remotes", "Advent", "View" }, kind = "RemoteFunction", params = {}, minInterval = 1, status = "verified" },
		PensUpgrade = { path = { "Remotes", "Pens", "Upgrade" }, kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified" },
		PlaytimeView = { path = { "Remotes", "Playtime", "View" }, kind = "RemoteFunction", params = {}, minInterval = 1, status = "verified" },
		PlaytimeClaim = { path = { "Remotes", "Playtime", "Claim" }, kind = "RemoteFunction", params = { { name = "index", type = "number", values = { 1, 2, 3, 4 } } }, minInterval = 2, status = "verified" },
		BiomesWant = { path = { "Remotes", "Biomes", "Want" }, kind = "RemoteEvent", params = { { name = "names", type = "table" } }, minInterval = 1, status = "verified" },
		SettingsSave = { path = { "Remotes", "Settings", "Save" }, kind = "RemoteEvent", params = { { name = "music", type = "number" }, { name = "sfx", type = "number" }, { name = "otherPets", type = "boolean" }, { name = "myPets", type = "boolean" }, { name = "otherAuras", type = "boolean" }, { name = "normalSizes", type = "boolean" }, { name = "nightTime", type = "boolean" } }, minInterval = 0.5, status = "verified" },
		SettingsDetail = { path = { "Remotes", "Settings", "Detail" }, kind = "RemoteEvent", params = { { name = "key", type = "string" }, { name = "value", type = "any" } }, minInterval = 0.5, status = "verified" },
		DataSync = { path = { "Remotes", "Data", "Sync" }, kind = "RemoteEvent", params = { { name = "op", type = "string" }, { name = "data", type = "table" } }, direction = "S>C", status = "verified" },
	}

	local Remotes = {}
	local remoteFound = 0
	local remoteMissing = 0
	local missingNames = {}
	local lastFire = {}
	local dataSyncBound = false
	local statsDirty = true

	local GameState = {
		animals = {},
		cash = 0,
		balance = 0,
		tutorial = nil,
		poles = {},
		poleTier = nil,
		beamTier = nil,
		penLevel = nil,
		playtime = nil,
		firstWeek = nil,
		flags = {},
		index = {},
		stats = {},
		missions = {},
		settings = {},
		luckyWalks = 0,
	}

	local FarmState = {
		flags = {
			AutoProgress = false,
			AutoTap = false,
			AutoEquipBest = false,
			AutoMountBeam = false,
			ClickDest = false,
			ShowMarker = true,
		},
		selections = {
			PoleTier = 1,
			PlaytimeIndex = 1,
			UnequipUid = 0,
			SettingsNightTime = false,
			SettingsOtherAuras = true,
			SettingsNormalSizes = false,
			SettingsOtherPets = false,
			SettingsMyPets = false,
			SettingsMusic = 1,
			SettingsSfx = 1,
			SettingsExtraDecor = "auto",
			BiomesWantNames = {},
		},
		numbers = {
			TapDelay = 0.3,
			AutoEquipDelay = 3,
			AutoMountDelay = 3,
			ArrivalDistance = 6,
			MoveTimeout = 15,
			TweenSpeedMultiplier = 1,
		},
	}

	local MoveState = {
		method = "Click To Move",
		busy = false,
		cancelFlag = false,
		activeTween = nil,
		restore = nil,
	}
	local moveToken = 0
	local markerToken = 0
	local PostMoveDelay = 0.2
	local lastClickAt = 0

	local Seq = { queue = {}, running = false, currentJob = nil, originPos = nil }
	local jobSerial = 0

	local Marker = { part = nil, visible = false }
	local staleMarker = workspace:FindFirstChild("DdDestinationMarker")
	if staleMarker then
		pcall(function()
			staleMarker:Destroy()
		end)
	end

	onCleanup(function()
		if Marker.part then
			local part = Marker.part
			Marker.part = nil
			pcall(function()
				part:Destroy()
			end)
		end
	end)

	local StatsParagraphs = {
		leaderstats = nil,
		attributes = nil,
		game = nil,
		animals = nil,
		remotes = nil,
	}
	local flagToggles = {}

	local function clamp(n, a, b)
		if n < a then
			return a
		end
		if n > b then
			return b
		end
		return n
	end

	local function positive(n, fallback)
		n = tonumber(n)
		if not n or n ~= n or n == math.huge or n <= 0 then
			return fallback
		end
		return n
	end

	local function cleanText(v)
		if v == nil then
			return nil
		end
		local s = tostring(v)
		s = string.gsub(s, "^%s+", "")
		s = string.gsub(s, "%s+$", "")
		if s == "" then
			return nil
		end
		return s
	end

	local function optionText(opt, fallback)
		local function from(v, depth)
			if depth > 3 or v == nil then
				return nil
			end
			if type(v) == "string" or type(v) == "number" then
				return cleanText(v)
			end
			if type(v) ~= "table" then
				return nil
			end
			if v[1] ~= nil then
				local nested = from(v[1], depth + 1)
				if nested then
					return nested
				end
			end
			if type(v.Option) == "string" or type(v.Option) == "number" then
				return cleanText(v.Option)
			end
			if type(v.Name) == "string" then
				return cleanText(v.Name)
			end
			if type(v.Value) == "string" or type(v.Value) == "number" then
				return cleanText(v.Value)
			end
			for k, flag in pairs(v) do
				if flag == true and type(k) == "string" then
					return cleanText(k)
				end
			end
			for _, item in pairs(v) do
				if type(item) == "string" or type(item) == "number" then
					return cleanText(item)
				end
			end
			return nil
		end
		local found = from(opt, 0)
		if found == nil then
			return cleanText(fallback)
		end
		return found
	end

	local function optionTexts(opt)
		local out = {}
		local seen = {}
		local function push(v)
			local s = cleanText(v)
			if not s or seen[s] then
				return
			end
			seen[s] = true
			table.insert(out, s)
		end
		if type(opt) == "string" or type(opt) == "number" then
			push(opt)
			return out
		end
		if type(opt) ~= "table" then
			return out
		end
		local before = #out
		if opt[1] ~= nil then
			for _, item in ipairs(opt) do
				if type(item) == "string" or type(item) == "number" then
					push(item)
				elseif type(item) == "table" then
					local label = optionText(item, nil)
					if label then
						push(label)
					end
				end
			end
		end
		if #out > before then
			return out
		end
		local keyed = false
		for k, flag in pairs(opt) do
			if flag == true and type(k) == "string" then
				push(k)
				keyed = true
			end
		end
		if keyed then
			return out
		end
		for _, item in pairs(opt) do
			if type(item) == "string" or type(item) == "number" then
				push(item)
			end
		end
		return out
	end

	local function asNumber(v, fallback)
		if type(v) == "table" then
			v = optionText(v, nil)
		end
		local n = tonumber(v)
		if n == nil or n ~= n or n == math.huge or n == -math.huge then
			return fallback
		end
		return n
	end

	local function asBool(v)
		if type(v) == "boolean" then
			return v
		end
		if type(v) == "table" then
			if type(v[1]) == "boolean" then
				return v[1]
			end
			if type(v.Value) == "boolean" then
				return v.Value
			end
		end
		if v == "true" or v == "on" or v == 1 then
			return true
		end
		return false
	end

	local function toggleState(a, b)
		if type(a) == "boolean" then
			return a
		end
		if type(b) == "boolean" then
			return b
		end
		return asBool(a)
	end

	local function clampInt(n, lo, hi, fallback)
		n = math.floor(asNumber(n, fallback))
		if n < lo then
			return lo
		end
		if n > hi then
			return hi
		end
		return n
	end

	local function formatNumber(n)
		if typeof(n) ~= "number" then
			return tostring(n)
		end
		if n ~= n or n == math.huge or n == -math.huge then
			return tostring(n)
		end
		local neg = n < 0
		local absn = math.abs(n)
		if absn >= 1e14 then
			local intStr = string.format("%.0f", absn)
			local out = ""
			local len = #intStr
			for i = 1, len do
				out = out .. string.sub(intStr, i, i)
				local left = len - i
				if left > 0 and left % 3 == 0 then
					out = out .. ","
				end
			end
			if out == "" then
				out = "0"
			end
			if neg then
				return "-" .. out
			end
			return out
		end
		local scaled = math.floor(absn * 1000 + 0.5)
		local intPart = math.floor(scaled / 1000)
		local fracDigits = scaled % 1000
		local intStr = string.format("%.0f", intPart)
		local out = ""
		local len = #intStr
		for i = 1, len do
			out = out .. string.sub(intStr, i, i)
			local left = len - i
			if left > 0 and left % 3 == 0 then
				out = out .. ","
			end
		end
		if fracDigits > 0 then
			local dec = string.format("%03d", fracDigits)
			dec = string.gsub(dec, "0+$", "")
			out = out .. "." .. dec
		end
		if out == "" then
			out = "0"
		end
		if neg then
			return "-" .. out
		end
		return out
	end

	local function displayValue(v)
		local tv = typeof(v)
		if tv == "number" then
			return formatNumber(v)
		end
		if tv == "string" or tv == "boolean" then
			return tostring(v)
		end
		if tv == "table" then
			local n = 0
			for _ in pairs(v) do
				n = n + 1
			end
			return "table(" .. tostring(n) .. ")"
		end
		return tostring(v)
	end

	local function countKeys(t)
		if type(t) ~= "table" then
			return nil
		end
		local n = 0
		for _ in pairs(t) do
			n = n + 1
		end
		return n
	end

	local function animalRows()
		local rows = {}
		local animals = GameState.animals
		if type(animals) ~= "table" then
			return rows
		end
		for k, v in pairs(animals) do
			if type(v) == "table" then
				local uid = v.uid
				if uid == nil then
					uid = tonumber(k) or k
				end
				local label = tostring(v.id or v.name or "?")
				local mutation = tostring(v.mutation or "-")
				local sizeName = tostring(v.size or "-")
				local extra = ""
				if v.bag == true then
					extra = extra .. " bag"
				end
				if v.bar == true then
					extra = extra .. " bar"
				end
				table.insert(rows, {
					sort = tonumber(uid) or 0,
					uid = uid,
					text = "#" .. tostring(uid) .. " " .. label .. " " .. mutation .. " " .. sizeName .. extra,
				})
			else
				table.insert(rows, {
					sort = tonumber(k) or 0,
					uid = tonumber(k) or k,
					text = tostring(k) .. ": " .. displayValue(v),
				})
			end
		end
		table.sort(rows, function(a, b)
			if a.sort == b.sort then
				return a.text < b.text
			end
			return a.sort < b.sort
		end)
		return rows
	end

	local function newestUid()
		local best = nil
		for _, row in ipairs(animalRows()) do
			local n = tonumber(row.uid)
			if n and (best == nil or n > best) then
				best = n
			end
		end
		return best
	end

	local function resolvePath(root, path)
		local node = root
		for _, key in ipairs(path) do
			if not node then
				return nil
			end
			node = node:FindFirstChild(key)
			if not node then
				return nil
			end
		end
		return node
	end

	local function scanRemotes()
		local found = 0
		local names = {}
		for key, schema in pairs(RemoteSchema) do
			local rem = resolvePath(Services.ReplicatedStorage, schema.path)
			if rem then
				Remotes[key] = rem
				found = found + 1
			else
				Remotes[key] = nil
				table.insert(names, key)
			end
		end
		table.sort(names)
		remoteFound = found
		remoteMissing = #names
		missingNames = names
	end

	local function applyPayload(payload)
		if type(payload) ~= "table" then
			return
		end
		for k, v in pairs(payload) do
			GameState[k] = v
		end
		statsDirty = true
	end

	local function bindDataSync()
		if dataSyncBound then
			return
		end
		local rem = Remotes.DataSync
		if not rem or not rem.Parent then
			rem = resolvePath(Services.ReplicatedStorage, RemoteSchema.DataSync.path)
			if rem then
				Remotes.DataSync = rem
			end
		end
		if not rem then
			return
		end
		local isEvent = false
		pcall(function()
			isEvent = rem:IsA("RemoteEvent")
		end)
		if not isEvent then
			return
		end
		dataSyncBound = true
		track(rem.OnClientEvent:Connect(function(op, data)
			if type(op) == "table" and data == nil then
				applyPayload(op)
				return
			end
			if type(data) == "table" and (op == "set" or op == "patch" or op == "update" or op == "sync" or op == "replace") then
				applyPayload(data)
			end
		end))
	end

	local function fireRemote(key, ...)
		local schema = RemoteSchema[key]
		if not schema then
			return false, "unknown"
		end
		local rem = Remotes[key]
		if not rem or not rem.Parent then
			rem = resolvePath(Services.ReplicatedStorage, schema.path)
			if rem then
				scanRemotes()
				statsDirty = true
				bindDataSync()
				rem = Remotes[key] or rem
			end
		end
		if not rem then
			return false, "missing"
		end
		local now = os.clock()
		local last = lastFire[key] or 0
		local minInterval = schema.minInterval or 0.1
		if now - last < minInterval then
			return false, "cooldown"
		end
		lastFire[key] = now
		local args = pack(...)
		local ok, result = pcall(function()
			local className = ""
			pcall(function()
				className = rem.ClassName
			end)
			local useInvoke = className == "RemoteFunction"
			if not useInvoke and className ~= "RemoteEvent" and schema.kind == "RemoteFunction" and type(rem.InvokeServer) == "function" then
				useInvoke = true
			end
			if useInvoke and type(rem.InvokeServer) == "function" then
				return rem:InvokeServer(unpackArgs(args, 1, args.n))
			end
			if type(rem.FireServer) == "function" then
				rem:FireServer(unpackArgs(args, 1, args.n))
				return true
			end
			if type(rem.InvokeServer) == "function" then
				return rem:InvokeServer(unpackArgs(args, 1, args.n))
			end
			error("unsupported")
		end)
		return ok, result
	end

	local function fireAction(key, ...)
		local ok, result = fireRemote(key, ...)
		if ok then
			if result == false then
				notify(key, "Rejected")
				return false, result
			end
			return true, result
		end
		local text = tostring(result)
		if text == "missing" then
			text = "Remote not found"
		elseif text == "cooldown" then
			text = "Please wait"
		elseif text == "unknown" then
			text = "Unknown remote"
		end
		notify(key, text)
		return false, result
	end

	local function confirm(title, message, confirmText, cancelText, onConfirm)
		local called = false
		local function go()
			if called then
				return
			end
			called = true
			local ok, err = pcall(onConfirm)
			if not ok then
				notify("Error", tostring(err))
			end
		end
		if not Gui or type(Gui.ConfirmationAction) ~= "function" then
			go()
			return
		end
		local ok = pcall(function()
			Gui:ConfirmationAction({
				Title = title,
				Message = message,
				ConfirmText = confirmText,
				CancelText = cancelText,
				OnConfirm = go,
				OnCancel = function() end,
			})
		end)
		if not ok then
			go()
		end
	end

	local function isFlagActive(name)
		if FarmState.flags[name] then
			return true
		end
		if FarmState.flags.AutoProgress then
			if name == "AutoTap" or name == "AutoEquipBest" or name == "AutoMountBeam" then
				return true
			end
		end
		return false
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generations[name] = (generations[name] or 0) + 1
		local gen = generations[name]
		running[name] = isActive and true or false
		if not isActive or not alive then
			return
		end
		task.spawn(function()
			while alive and running[name] and generations[name] == gen do
				local started = os.clock()
				local okRun = pcall(fn)
				if not alive or not running[name] or generations[name] ~= gen then
					break
				end
				if not okRun then
					task.wait(0.5)
				elseif not intervalFn and os.clock() - started < 0.03 then
					task.wait(0.05)
				end
				if intervalFn and alive and running[name] and generations[name] == gen then
					local iok, iv = pcall(intervalFn)
					if iok and type(iv) == "number" and iv > 0 then
						task.wait(iv)
					end
				end
			end
		end)
	end

	local function getCharacter()
		local char = LocalPlayer.Character
		if not char then
			return nil, nil, nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then
			return nil, nil, nil
		end
		return char, hum, root
	end

	local function runRestore()
		local fn = MoveState.restore
		MoveState.restore = nil
		if fn then
			pcall(fn)
		end
	end

	local function cancelMove()
		moveToken = moveToken + 1
		MoveState.cancelFlag = true
		if MoveState.activeTween then
			pcall(function()
				MoveState.activeTween:Cancel()
			end)
			MoveState.activeTween = nil
		end
	end

	local function ensureMarker()
		if Marker.part and Marker.part.Parent then
			return Marker.part
		end
		if Marker.part then
			pcall(function()
				Marker.part:Destroy()
			end)
			Marker.part = nil
		end
		local part = Instance.new("Part")
		part.Name = "DdDestinationMarker"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Size = Vector3.new(2, 0.4, 2)
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(0, 255, 100)
		part.Transparency = 1
		part.Parent = workspace
		Marker.part = part
		return part
	end

	local function hideMarker()
		if Marker.part then
			Marker.part.Transparency = 1
		end
		Marker.visible = false
	end

	local function showMarker(position)
		markerToken = markerToken + 1
		local token = markerToken
		if not FarmState.flags.ShowMarker or typeof(position) ~= "Vector3" then
			return token
		end
		local part = ensureMarker()
		part.CFrame = CFrame.new(position + Vector3.new(0, 0.2, 0))
		part.Transparency = 0.35
		Marker.visible = true
		return token
	end

	local function hideMarkerToken(token)
		if token ~= markerToken then
			return
		end
		hideMarker()
	end

	local function moveTo(hrpPos)
		if typeof(hrpPos) ~= "Vector3" then
			return false
		end
		if hrpPos.X ~= hrpPos.X or hrpPos.Y ~= hrpPos.Y or hrpPos.Z ~= hrpPos.Z then
			return false
		end
		if MoveState.busy then
			return false
		end
		local token = moveToken
		MoveState.busy = true
		MoveState.cancelFlag = false
		local function cancelled()
			return (not alive) or MoveState.cancelFlag or token ~= moveToken
		end
		local okRun, arrived = pcall(function()
			local char, hum, root = getCharacter()
			if not char then
				return false
			end
			local method = MoveState.method
			local lift = hum.HipHeight + (root.Size.Y * 0.5)
			local ground = Vector3.new(hrpPos.X, hrpPos.Y - lift, hrpPos.Z)
			local function flatDist(a, b)
				local dx = a.X - b.X
				local dz = a.Z - b.Z
				return math.sqrt(dx * dx + dz * dz)
			end
			local function zeroVelocity(part)
				pcall(function()
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end)
			end
			local function settle()
				local delay = PostMoveDelay
				if delay <= 0 then
					return true
				end
				local t0 = os.clock()
				while os.clock() - t0 < delay do
					if cancelled() or not getCharacter() then
						return false
					end
					local remain = delay - (os.clock() - t0)
					task.wait(math.min(0.1, math.max(remain, 0)))
				end
				return not cancelled()
			end
			if method == "Teleport" then
				zeroVelocity(root)
				local pivoted = pcall(function()
					char:PivotTo(CFrame.new(hrpPos))
				end)
				if not pivoted then
					root.CFrame = CFrame.new(hrpPos)
				end
				zeroVelocity(root)
				if cancelled() then
					return false
				end
				return settle()
			end
			if method == "Tween" then
				local previous = root.Anchored
				zeroVelocity(root)
				pcall(function()
					root.Anchored = true
				end)
				MoveState.restore = function()
					if root and root.Parent then
						pcall(function()
							root.Anchored = previous
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
						end)
					end
				end
				local dist = (root.Position - hrpPos).Magnitude
				local ws = hum.WalkSpeed
				if ws <= 0 then
					ws = 16
				end
				local mult = positive(FarmState.numbers.TweenSpeedMultiplier, 1)
				local duration = math.max(0.05, dist / (ws * mult))
				local cap = positive(FarmState.numbers.MoveTimeout, 15)
				if duration > cap then
					duration = cap
				end
				local tween = Services.TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(hrpPos) })
				MoveState.activeTween = tween
				tween:Play()
				local t0 = os.clock()
				while tween.PlaybackState == Enum.PlaybackState.Playing and (os.clock() - t0) < (cap + 1) do
					if cancelled() then
						tween:Cancel()
						break
					end
					local c2, _, r2 = getCharacter()
					if not c2 or r2 ~= root then
						tween:Cancel()
						break
					end
					if not root.Anchored then
						pcall(function()
							root.Anchored = true
						end)
					end
					task.wait(0.05)
				end
				if MoveState.activeTween == tween then
					MoveState.activeTween = nil
				end
				runRestore()
				if cancelled() or tween.PlaybackState ~= Enum.PlaybackState.Completed then
					return false
				end
				return settle()
			end
			local arrival = positive(FarmState.numbers.ArrivalDistance, 6)
			if flatDist(root.Position, ground) <= arrival then
				return true
			end
			local deadline = os.clock() + positive(FarmState.numbers.MoveTimeout, 15)
			local function follow(point, jump, reach)
				local lastIssue = 0
				while true do
					if cancelled() then
						return false
					end
					local c2, h2, r2 = getCharacter()
					if not c2 or r2 ~= root then
						return false
					end
					if flatDist(r2.Position, point) <= reach then
						return true
					end
					if os.clock() > deadline then
						return false
					end
					if os.clock() - lastIssue > 0.5 then
						if jump then
							h2.Jump = true
						end
						h2:MoveTo(point)
						lastIssue = os.clock()
					end
					task.wait(0.1)
				end
			end
			local path
			local made = pcall(function()
				path = Services.PathfindingService:CreatePath({
					AgentRadius = 2,
					AgentHeight = clamp(hum.HipHeight + root.Size.Y, 4, 12),
					AgentCanJump = true,
					AgentCanClimb = true,
					WaypointSpacing = 4,
				})
			end)
			if not made or not path then
				pcall(function()
					path = Services.PathfindingService:CreatePath({
						AgentRadius = 2,
						AgentHeight = 5,
						AgentCanJump = true,
					})
				end)
			end
			if path then
				local computed = pcall(function()
					path:ComputeAsync(root.Position, ground)
				end)
				if computed then
					local usable = false
					pcall(function()
						local status = path.Status
						if status == Enum.PathStatus.Success then
							usable = true
						elseif Enum.PathStatus.ClosestNoPath and status == Enum.PathStatus.ClosestNoPath then
							usable = true
						end
					end)
					if usable then
						local waypoints
						pcall(function()
							waypoints = path:GetWaypoints()
						end)
						if type(waypoints) == "table" then
							for i, wp in ipairs(waypoints) do
								if i ~= 1 then
									local reach = 4
									if i == #waypoints then
										reach = arrival
									end
									local jump = false
									pcall(function()
										jump = wp.Action == Enum.PathWaypointAction.Jump
									end)
									if not follow(wp.Position, jump, reach) then
										return false
									end
								end
							end
						end
					end
				end
			end
			local c3, _, r3 = getCharacter()
			if not c3 or r3 ~= root then
				return false
			end
			if flatDist(r3.Position, ground) <= arrival then
				return true
			end
			if os.clock() > deadline then
				return false
			end
			return follow(ground, false, arrival)
		end)
		if MoveState.activeTween then
			pcall(function()
				MoveState.activeTween:Cancel()
			end)
			MoveState.activeTween = nil
		end
		runRestore()
		MoveState.busy = false
		if not okRun then
			return false
		end
		return arrived == true
	end

	local function stripOwner(owner)
		local filtered = {}
		for _, job in ipairs(Seq.queue) do
			if job.owner ~= owner then
				table.insert(filtered, job)
			end
		end
		Seq.queue = filtered
	end

	local function submitJob(job)
		jobSerial = jobSerial + 1
		job.serial = jobSerial
		if job.owner == "ManualClick" or job.owner == "Return" then
			stripOwner("ManualClick")
			stripOwner("Return")
			local current = Seq.currentJob
			if current and (current.owner == "ManualClick" or current.owner == "Return") then
				cancelMove()
			end
		end
		table.insert(Seq.queue, job)
		table.sort(Seq.queue, function(a, b)
			local pa = a.priority or 5
			local pb = b.priority or 5
			if pa == pb then
				return (a.serial or 0) < (b.serial or 0)
			end
			return pa < pb
		end)
	end

	local function processQueue()
		if not alive or Seq.running or #Seq.queue == 0 then
			return
		end
		Seq.running = true
		local job = table.remove(Seq.queue, 1)
		Seq.currentJob = job
		pcall(job.run)
		if Seq.currentJob == job then
			Seq.currentJob = nil
		end
		Seq.running = false
	end

	local function remoteText()
		local lines = {}
		table.insert(lines, "Found " .. tostring(remoteFound) .. ", missing " .. tostring(remoteMissing))
		for _, name in ipairs(missingNames) do
			table.insert(lines, name)
		end
		return table.concat(lines, "\n")
	end

	local function gameStateText()
		local lines = {}
		local keys = {}
		for k, v in pairs(GameState) do
			local tv = typeof(v)
			if tv ~= "table" and tv ~= "function" and tv ~= "thread" then
				table.insert(keys, tostring(k))
			end
		end
		table.sort(keys)
		for _, k in ipairs(keys) do
			table.insert(lines, k .. ": " .. displayValue(GameState[k]))
		end
		local groups = { "animals", "poles", "flags", "index", "stats", "missions", "settings", "playtime", "firstWeek" }
		for _, k in ipairs(groups) do
			local n = countKeys(GameState[k])
			if n ~= nil then
				table.insert(lines, k .. ": " .. tostring(n))
			end
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function animalText()
		local rows = animalRows()
		if #rows == 0 then
			return "No data"
		end
		local parts = {}
		local limit = 30
		for i = 1, math.min(limit, #rows) do
			table.insert(parts, rows[i].text)
		end
		if #rows > limit then
			table.insert(parts, "+" .. tostring(#rows - limit) .. " more")
		end
		return table.concat(parts, "\n")
	end

	local function setParagraph(ctrl, text)
		if type(ctrl) ~= "table" then
			return
		end
		local names = { "SetContent", "SetText", "SetValue", "Update", "Set" }
		for _, methodName in ipairs(names) do
			local fn = ctrl[methodName]
			if type(fn) == "function" then
				local ok = pcall(fn, ctrl, text)
				if ok then
					return
				end
			end
		end
	end

	local function updateStatistics()
		local ls = LocalPlayer:FindFirstChild("leaderstats")
		if ls then
			local lines = {}
			for _, child in ipairs(ls:GetChildren()) do
				if child:IsA("ValueBase") then
					table.insert(lines, { name = child.Name, value = displayValue(child.Value) })
				end
			end
			table.sort(lines, function(a, b)
				return a.name < b.name
			end)
			if #lines == 0 then
				setParagraph(StatsParagraphs.leaderstats, "No data")
			else
				local parts = {}
				local limit = math.min(#lines, 40)
				for i = 1, limit do
					table.insert(parts, lines[i].name .. ": " .. lines[i].value)
				end
				setParagraph(StatsParagraphs.leaderstats, table.concat(parts, "\n"))
			end
		else
			setParagraph(StatsParagraphs.leaderstats, "No data")
		end

		local attrs = LocalPlayer:GetAttributes()
		if attrs and next(attrs) then
			local lines = {}
			for k, v in pairs(attrs) do
				table.insert(lines, { name = tostring(k), value = displayValue(v) })
			end
			table.sort(lines, function(a, b)
				return a.name < b.name
			end)
			local parts = {}
			local limit = math.min(#lines, 40)
			for i = 1, limit do
				table.insert(parts, lines[i].name .. ": " .. lines[i].value)
			end
			if #lines > limit then
				table.insert(parts, "+" .. tostring(#lines - limit) .. " more")
			end
			setParagraph(StatsParagraphs.attributes, table.concat(parts, "\n"))
		else
			setParagraph(StatsParagraphs.attributes, "No data")
		end

		setParagraph(StatsParagraphs.game, gameStateText())
		setParagraph(StatsParagraphs.animals, animalText())
		setParagraph(StatsParagraphs.remotes, remoteText())
	end

	local function copyText(text)
		if type(setclipboard) == "function" then
			local ok = pcall(setclipboard, text)
			if ok then
				notify("Clipboard", "Copied")
				return
			end
		end
		if type(toclipboard) == "function" then
			local ok = pcall(toclipboard, text)
			if ok then
				notify("Clipboard", "Copied")
				return
			end
		end
		notify("Clipboard", "Clipboard is not available")
	end

	local function guiBlocks(x, y)
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then
			return false
		end
		local okList, list = pcall(function()
			return pg:GetGuiObjectsAtPosition(x, y)
		end)
		if not okList or type(list) ~= "table" then
			return false
		end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
		for _, obj in ipairs(list) do
			if obj.Visible and (obj:IsA("GuiButton") or obj:IsA("TextBox")) then
				local s = obj.AbsoluteSize
				local giant = s.X >= vp.X * 0.92 and s.Y >= vp.Y * 0.92
				if s.X > 0 and s.Y > 0 and not giant then
					return true
				end
			end
		end
		return false
	end

	local function createControl(obj, methods, props)
		if obj == nil then
			return { n = 0 }
		end
		for _, methodName in ipairs(methods) do
			local fn = obj[methodName]
			if type(fn) == "function" then
				local packed = pack(pcall(fn, obj, props))
				if packed[1] then
					local out = { n = packed.n - 1 }
					for i = 2, packed.n do
						out[i - 1] = packed[i]
					end
					return out
				end
			end
		end
		return { n = 0 }
	end

	local function lastTable(results)
		local last = nil
		for i = 1, results.n or 0 do
			if type(results[i]) == "table" then
				last = results[i]
			end
		end
		return last
	end

	local function contentControl(results)
		local last = nil
		local withContent = nil
		for i = 1, results.n or 0 do
			local v = results[i]
			if type(v) == "table" then
				last = v
				if type(v.SetContent) == "function" or type(v.SetText) == "function" then
					withContent = v
				end
			end
		end
		return withContent or last
	end

	local function setControlState(ctrl, state)
		if type(ctrl) ~= "table" then
			return
		end
		local names = { "Set", "SetValue", "SetState", "SetChecked", "ChangeValue" }
		for _, methodName in ipairs(names) do
			local fn = ctrl[methodName]
			if type(fn) == "function" then
				local ok = pcall(fn, ctrl, state)
				if ok then
					return
				end
			end
		end
	end

	local function createSection(tab, name)
		if tab == nil then
			return
		end
		local methods = { "CreateSection", "AddSection", "Section" }
		for _, methodName in ipairs(methods) do
			local fn = tab[methodName]
			if type(fn) == "function" then
				local ok = pcall(fn, tab, name)
				if ok then
					return
				end
				ok = pcall(fn, tab, { Name = name, Title = name })
				if ok then
					return
				end
			end
		end
	end

	local function addTab(name)
		if Window == nil then
			return nil
		end
		local methods = { "CreateTab", "AddTab", "Tab" }
		for _, methodName in ipairs(methods) do
			local fn = Window[methodName]
			if type(fn) == "function" then
				local ok, tab = pcall(fn, Window, name)
				if ok and tab ~= nil and type(tab) ~= "string" and type(tab) ~= "number" and type(tab) ~= "boolean" then
					table.insert(Handle.Tabs, tab)
					if not Handle.Tab then
						Handle.Tab = tab
					end
					return tab
				end
				local ok2, tab2 = pcall(fn, Window, { Name = name, Title = name })
				if ok2 and tab2 ~= nil and type(tab2) ~= "string" and type(tab2) ~= "number" and type(tab2) ~= "boolean" then
					table.insert(Handle.Tabs, tab2)
					if not Handle.Tab then
						Handle.Tab = tab2
					end
					return tab2
				end
			end
		end
		return nil
	end

	local function addButton(tab, name, description, interact, fn)
		createControl(tab, { "CreateButton", "AddButton", "Button" }, {
			Name = name,
			Description = description,
			Interact = interact,
			Callback = function()
				local ok, err = pcall(fn)
				if not ok then
					notify("Error", tostring(err))
				end
			end,
		})
	end

	local function addToggle(tab, name, description, flag, current, flagKey, onChanged)
		local results = createControl(tab, { "CreateToggle", "AddToggle", "Toggle" }, {
			Name = name,
			Description = description,
			Flag = flag,
			CurrentValue = current,
			Callback = function(a, b)
				if onChanged then
					onChanged(toggleState(a, b))
				end
			end,
		})
		if flagKey then
			flagToggles[flagKey] = lastTable(results)
		end
	end

	local function addSlider(tab, name, description, minV, maxV, step, current, suffix, flag, cb)
		createControl(tab, { "CreateSlider", "AddSlider", "Slider" }, {
			Name = name,
			Description = description,
			Range = { minV, maxV },
			Increment = step,
			CurrentValue = current,
			Suffix = suffix,
			Flag = flag,
			Callback = function(value)
				cb(asNumber(value, current))
			end,
		})
	end

	local function addDropdown(tab, name, description, options, current, flag, multi, cb)
		local props = {
			Name = name,
			Description = description,
			Options = options,
			CurrentOption = current,
			Flag = flag,
			Callback = cb,
		}
		if multi then
			props.MultipleOptions = true
		end
		createControl(tab, { "CreateDropdown", "AddDropdown", "Dropdown" }, props)
	end

	local function addInput(tab, name, description, placeholder, current, flag, cb)
		createControl(tab, { "CreateInput", "AddInput", "Input", "CreateTextbox", "CreateTextBox" }, {
			Name = name,
			Description = description,
			PlaceholderText = placeholder,
			CurrentValue = current,
			Flag = flag,
			Callback = cb,
		})
	end

	local function addParagraph(tab, title, content)
		local results = createControl(tab, { "CreateParagraph", "AddParagraph", "Paragraph" }, {
			Title = title,
			Content = content,
		})
		return contentControl(results)
	end

	local function currentUid()
		return math.floor(asNumber(FarmState.selections.UnequipUid, 0))
	end

	local function saveSettings()
		fireAction(
			"SettingsSave",
			FarmState.selections.SettingsMusic,
			FarmState.selections.SettingsSfx,
			FarmState.selections.SettingsOtherPets,
			FarmState.selections.SettingsMyPets,
			FarmState.selections.SettingsOtherAuras,
			FarmState.selections.SettingsNormalSizes,
			FarmState.selections.SettingsNightTime
		)
	end

	scanRemotes()
	bindDataSync()

	unloadAll = function()
		if not alive then
			return
		end
		alive = false
		for name in pairs(running) do
			running[name] = false
		end
		for name in pairs(generations) do
			generations[name] = generations[name] + 1
		end
		cancelMove()
		runRestore()
		Seq.queue = {}
		Seq.currentJob = nil
		Seq.running = false
		markerToken = markerToken + 1
		hideMarker()
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		clearTable(connections)
		for _, fn in ipairs(cleanups) do
			pcall(fn)
		end
		clearTable(cleanups)
		if getgenv and getgenv().DdFrameworkInstance == Handle then
			getgenv().DdFrameworkInstance = nil
		end
		if _G and _G.DdFrameworkInstance == Handle then
			_G.DdFrameworkInstance = nil
		end
	end

	local function setupStats()
		local tab = addTab("Statistics")
		if not tab then
			return
		end
		createSection(tab, "Live Data")
		StatsParagraphs.leaderstats = addParagraph(tab, "Leaderstats", "No data")
		StatsParagraphs.attributes = addParagraph(tab, "Player Attributes", "No data")
		StatsParagraphs.game = addParagraph(tab, "Synced Data", "No data")
		StatsParagraphs.animals = addParagraph(tab, "Animals", "No data")
		StatsParagraphs.remotes = addParagraph(tab, "Remotes", remoteText())
	end

	local function setupAuto()
		local tab = addTab("Auto")
		if not tab then
			return
		end
		createSection(tab, "Master")
		addToggle(tab, "Auto Progress", "Enables tap, equip best, and mount together", "Dd_AutoProgress", false, "AutoProgress", function(state)
			FarmState.flags.AutoProgress = state and true or false
		end)
		createSection(tab, "Automations")
		addToggle(tab, "Auto Tap", "Repeatedly fires Beams.Tap", "Dd_AutoTap", false, "AutoTap", function(state)
			FarmState.flags.AutoTap = state and true or false
		end)
		addToggle(tab, "Auto Equip Best", "Periodically fires Backpack.EquipBest", "Dd_AutoEquipBest", false, "AutoEquipBest", function(state)
			FarmState.flags.AutoEquipBest = state and true or false
		end)
		addToggle(tab, "Auto Mount Beam", "Periodically fires Beams.Mount", "Dd_AutoMountBeam", false, "AutoMountBeam", function(state)
			FarmState.flags.AutoMountBeam = state and true or false
		end)
		addSlider(tab, "Tap Delay", "Seconds between Beams.Tap calls", 0.15, 2, 0.05, 0.3, "s", "Dd_TapDelay", function(value)
			FarmState.numbers.TapDelay = value
		end)
		addSlider(tab, "Equip Best Delay", "Seconds between Backpack.EquipBest calls", 1, 30, 1, 3, "s", "Dd_EquipDelay", function(value)
			FarmState.numbers.AutoEquipDelay = value
		end)
		addSlider(tab, "Mount Beam Delay", "Seconds between Beams.Mount calls", 1, 30, 1, 3, "s", "Dd_MountDelay", function(value)
			FarmState.numbers.AutoMountDelay = value
		end)
	end

	local function setupShop()
		local tab = addTab("Shop")
		if not tab then
			return
		end
		createSection(tab, "Beams")
		addButton(tab, "Upgrade Beam", "Fires Beams.Upgrade", "Upgrade", function()
			fireAction("BeamsUpgrade")
		end)
		addButton(tab, "Dismount Beam", "Fires Beams.Dismount", "Dismount", function()
			fireAction("BeamsDismount")
		end)
		createSection(tab, "Pens")
		addButton(tab, "Upgrade Pen", "Fires Pens.Upgrade", "Upgrade", function()
			fireAction("PensUpgrade")
		end)
		createSection(tab, "Poles")
		addDropdown(tab, "Pole Tier", "Select pole tier from 1 to 4", { "1", "2", "3", "4" }, { "1" }, "Dd_PoleTier", false, function(opt)
			FarmState.selections.PoleTier = clampInt(optionText(opt, "1"), 1, 4, 1)
		end)
		addButton(tab, "Buy Pole", "Fires Poles.Buy for the selected tier", "Buy", function()
			fireAction("PolesBuy", FarmState.selections.PoleTier)
		end)
		addButton(tab, "Equip Pole", "Fires Poles.Equip for the selected tier", "Equip", function()
			fireAction("PolesEquip", FarmState.selections.PoleTier)
		end)
	end

	local function setupRewards()
		local tab = addTab("Rewards")
		if not tab then
			return
		end
		createSection(tab, "First Week")
		addButton(tab, "View First Week", "Fires FirstWeek.View", "View", function()
			fireAction("FirstWeekView")
		end)
		addButton(tab, "Claim First Week", "Fires FirstWeek.Claim once", "Claim", function()
			confirm("Claim First Week", "This is a one-time claim. Continue?", "Claim", "Cancel", function()
				fireAction("FirstWeekClaim")
			end)
		end)
		createSection(tab, "Playtime")
		addButton(tab, "View Playtime", "Fires Playtime.View", "View", function()
			fireAction("PlaytimeView")
		end)
		addDropdown(tab, "Playtime Index", "Select playtime reward index", { "1", "2", "3", "4" }, { "1" }, "Dd_PlaytimeIndex", false, function(opt)
			FarmState.selections.PlaytimeIndex = clampInt(optionText(opt, "1"), 1, 4, 1)
		end)
		addButton(tab, "Claim Playtime", "Fires Playtime.Claim for the selected index", "Claim", function()
			local index = FarmState.selections.PlaytimeIndex
			confirm("Claim Playtime", "Claim playtime reward index " .. tostring(index) .. "?", "Claim", "Cancel", function()
				fireAction("PlaytimeClaim", index)
			end)
		end)
		createSection(tab, "Advent")
		addButton(tab, "View Advent", "Fires Advent.View", "View", function()
			fireAction("AdventView")
		end)
		createSection(tab, "Lucky")
		addButton(tab, "Use Lucky", "Fires Robux.UseLucky(true) and consumes one Lucky", "Use", function()
			confirm("Use Lucky", "Consume one Lucky item for the next walk?", "Use", "Cancel", function()
				fireAction("RobuxUseLucky", true)
			end)
		end)
	end

	local function setupBackpack()
		local tab = addTab("Backpack")
		if not tab then
			return
		end
		createSection(tab, "Actions")
		addButton(tab, "Equip Best", "Fires Backpack.EquipBest", "Equip", function()
			fireAction("BackpackEquipBest")
		end)
		addButton(tab, "Place Backpack", "Fires Backpack.Place", "Place", function()
			fireAction("BackpackPlace")
		end)
		addButton(tab, "Use Newest UID", "Reads the highest animal UID from synced data", "Use", function()
			local uid = newestUid()
			if not uid then
				notify("Backpack", "No animal UID in synced data")
				return
			end
			FarmState.selections.UnequipUid = uid
			notify("Backpack", "UID " .. tostring(uid))
		end)
		addButton(tab, "Copy Animal UIDs", "Copies synced animal UIDs", "Copy", function()
			local rows = animalRows()
			if #rows == 0 then
				notify("Backpack", "No animal UID in synced data")
				return
			end
			local parts = {}
			for _, row in ipairs(rows) do
				table.insert(parts, tostring(row.uid))
			end
			copyText(table.concat(parts, "\n"))
		end)
		createSection(tab, "Manual")
		addInput(tab, "Animal UID", "UID of the animal to unequip or sell", "1", "", "Dd_UnequipUid", function(value)
			FarmState.selections.UnequipUid = math.floor(asNumber(value, 0))
		end)
		addButton(tab, "Unequip By UID", "Fires Backpack.Unequip for the entered UID", "Unequip", function()
			local uid = currentUid()
			if uid <= 0 then
				notify("Backpack", "Enter a UID")
				return
			end
			fireAction("BackpackUnequip", uid)
		end)
		addButton(tab, "Sell By UID", "Fires Sell.Sell for the entered UID", "Sell", function()
			local uid = currentUid()
			if uid <= 0 then
				notify("Backpack", "Enter a UID")
				return
			end
			confirm("Sell Animal", "Sell animal UID " .. tostring(uid) .. "?", "Sell", "Cancel", function()
				fireAction("SellSell", { uid })
			end)
		end)
	end

	local function setupWalk()
		local tab = addTab("Walk")
		if not tab then
			return
		end
		createSection(tab, "Manual Control")
		addButton(tab, "Start Walk", "Fires Walk.Start", "Start", function()
			fireAction("WalkStart")
		end)
		addButton(tab, "End Walk", "Fires Walk.End(0)", "End", function()
			confirm("End Walk", "Send Walk.End with score 0?", "End", "Cancel", function()
				fireAction("WalkEnd", 0)
			end)
		end)
		addButton(tab, "Done Walk", "Fires Walk.Done", "Done", function()
			fireAction("WalkDone")
		end)
	end

	local function setupBiomes()
		local tab = addTab("Biomes")
		if not tab then
			return
		end
		createSection(tab, "Biomes.Want")
		addDropdown(tab, "Wanted Names", "Names sent to Biomes.Want", GameData.BiomesWant.knownNames, {}, "Dd_BiomesWant", true, function(a, b)
			local list = optionTexts(a)
			local other = optionTexts(b)
			if #other > #list then
				list = other
			end
			FarmState.selections.BiomesWantNames = list
		end)
		addButton(tab, "Send Wanted Names", "Fires Biomes.Want with the selected names", "Send", function()
			local names = FarmState.selections.BiomesWantNames
			if type(names) ~= "table" or #names == 0 then
				notify("BiomesWant", "Select at least one name")
				return
			end
			fireAction("BiomesWant", names)
		end)
	end

	local function setupSettings()
		local tab = addTab("Settings")
		if not tab then
			return
		end
		createSection(tab, "Apply Settings")
		addToggle(tab, "Night Time", "nightTime argument for Settings.Save", "Dd_Set_NightTime", false, nil, function(state)
			FarmState.selections.SettingsNightTime = state and true or false
		end)
		addToggle(tab, "Other Auras", "otherAuras argument for Settings.Save", "Dd_Set_OtherAuras", true, nil, function(state)
			FarmState.selections.SettingsOtherAuras = state and true or false
		end)
		addToggle(tab, "Normal Sizes", "normalSizes argument for Settings.Save", "Dd_Set_NormalSizes", false, nil, function(state)
			FarmState.selections.SettingsNormalSizes = state and true or false
		end)
		addToggle(tab, "Other Pets", "otherPets argument for Settings.Save", "Dd_Set_OtherPets", false, nil, function(state)
			FarmState.selections.SettingsOtherPets = state and true or false
		end)
		addToggle(tab, "My Pets", "myPets argument for Settings.Save", "Dd_Set_MyPets", false, nil, function(state)
			FarmState.selections.SettingsMyPets = state and true or false
		end)
		addSlider(tab, "Music", "music argument for Settings.Save", 0, 1, 0.05, 1, "", "Dd_Set_Music", function(value)
			FarmState.selections.SettingsMusic = value
		end)
		addSlider(tab, "SFX", "sfx argument for Settings.Save", 0, 1, 0.05, 1, "", "Dd_Set_Sfx", function(value)
			FarmState.selections.SettingsSfx = value
		end)
		addButton(tab, "Save Settings", "Fires Settings.Save with all 7 arguments", "Save", function()
			saveSettings()
		end)
		addDropdown(tab, "Extra Decor", "Value sent with Settings.Detail", { "auto", "off" }, { "auto" }, "Dd_Set_ExtraDecor", false, function(opt)
			FarmState.selections.SettingsExtraDecor = optionText(opt, "auto") or "auto"
		end)
		addButton(tab, "Apply Extra Decor", "Fires Settings.Detail for extraDecor", "Apply", function()
			fireAction("SettingsDetail", "extraDecor", FarmState.selections.SettingsExtraDecor)
		end)
	end

	local function setupTeleport()
		local tab = addTab("Teleport")
		if not tab then
			return
		end
		createSection(tab, "Movement")
		addDropdown(tab, "Movement Method", "How the character moves to a destination", { "Click To Move", "Teleport", "Tween" }, { "Click To Move" }, "Dd_MoveMethod", false, function(opt)
			local value = optionText(opt, MoveState.method)
			if value == "Teleport" or value == "Tween" or value == "Click To Move" then
				MoveState.method = value
			end
		end)
		addToggle(tab, "Click Destination", "Clicking the world moves the character there", "Dd_ClickDest", false, "ClickDest", function(state)
			FarmState.flags.ClickDest = state and true or false
			if not state then
				stripOwner("ManualClick")
				if Seq.currentJob and Seq.currentJob.owner == "ManualClick" then
					cancelMove()
				end
				markerToken = markerToken + 1
				hideMarker()
			end
		end)
		addToggle(tab, "Show Destination Marker", "Displays a marker at the click destination", "Dd_ShowMarker", true, "ShowMarker", function(state)
			FarmState.flags.ShowMarker = state and true or false
			if not state then
				hideMarker()
			end
		end)
		addSlider(tab, "Tween Speed Multiplier", "Multiplies WalkSpeed when calculating tween time", 0.25, 4, 0.05, 1, "x", "Dd_TweenMult", function(value)
			FarmState.numbers.TweenSpeedMultiplier = value
		end)
		addSlider(tab, "Arrival Distance", "Distance counted as arrived for click to move", 2, 20, 0.5, 6, " studs", "Dd_Arrival", function(value)
			FarmState.numbers.ArrivalDistance = value
		end)
		addSlider(tab, "Move Timeout", "Seconds before movement is abandoned", 5, 60, 1, 15, "s", "Dd_MoveTimeout", function(value)
			FarmState.numbers.MoveTimeout = value
		end)
		addButton(tab, "Cancel Movement", "Cancels the current move", "Cancel", function()
			cancelMove()
			stripOwner("ManualClick")
			stripOwner("Return")
			markerToken = markerToken + 1
			hideMarker()
		end)
		addButton(tab, "Return To Start", "Moves back to the position before the last click", "Return", function()
			local dest = Seq.originPos
			if typeof(dest) ~= "Vector3" then
				notify("Teleport", "No saved position")
				return
			end
			local _, hum, root = getCharacter()
			local ground = dest
			if hum and root then
				local lift = hum.HipHeight + (root.Size.Y * 0.5)
				ground = Vector3.new(dest.X, dest.Y - lift, dest.Z)
			end
			local token = showMarker(ground)
			submitJob({
				owner = "Return",
				priority = 2,
				run = function()
					pcall(function()
						moveTo(dest)
					end)
					hideMarkerToken(token)
				end,
			})
		end)
	end

	local function setupUtils()
		local tab = addTab("Utils")
		if not tab then
			return
		end
		createSection(tab, "Automation")
		addButton(tab, "Stop All Automation", "Clears automation flags and cancels movement", "Stop", function()
			Seq.queue = {}
			cancelMove()
			markerToken = markerToken + 1
			hideMarker()
			for _, ctrl in pairs(flagToggles) do
				setControlState(ctrl, false)
			end
			for k in pairs(FarmState.flags) do
				FarmState.flags[k] = false
			end
			notify("Stopped", "All automations stopped")
		end)
		addButton(tab, "Rescan Remotes", "Looks up every verified remote again", "Rescan", function()
			scanRemotes()
			bindDataSync()
			statsDirty = true
			notify("Remotes", tostring(remoteFound) .. " found, " .. tostring(remoteMissing) .. " missing")
		end)
	end

	local setups = {
		setupStats,
		setupAuto,
		setupShop,
		setupRewards,
		setupBackpack,
		setupWalk,
		setupBiomes,
		setupSettings,
		setupTeleport,
		setupUtils,
	}
	for _, fn in ipairs(setups) do
		local ok, err = pcall(fn)
		if not ok then
			notify("Setup Error", tostring(err))
		end
	end

	if #Handle.Tabs == 0 then
		notify("Framework", "No tabs created")
	elseif #Handle.Tabs > 0 then
		Handle.Tab = Handle.Tabs[1]
	end

	setLoop("StatisticsRefresh", true, function()
		return 0.4
	end, function()
		if not statsDirty then
			return
		end
		statsDirty = false
		local ok = pcall(updateStatistics)
		if not ok then
			statsDirty = true
			task.wait(1)
		end
	end)

	setLoop("AutoTap", true, nil, function()
		if not isFlagActive("AutoTap") then
			task.wait(0.2)
			return
		end
		fireRemote("BeamsTap")
		local delay = positive(FarmState.numbers.TapDelay, 0.3)
		local minInterval = RemoteSchema.BeamsTap.minInterval or 0.15
		if delay < minInterval then
			delay = minInterval
		end
		task.wait(delay)
	end)

	setLoop("AutoEquipBest", true, nil, function()
		if not isFlagActive("AutoEquipBest") then
			task.wait(0.3)
			return
		end
		fireRemote("BackpackEquipBest")
		local delay = positive(FarmState.numbers.AutoEquipDelay, 3)
		local minInterval = RemoteSchema.BackpackEquipBest.minInterval or 0.5
		if delay < minInterval then
			delay = minInterval
		end
		task.wait(delay)
	end)

	setLoop("AutoMountBeam", true, nil, function()
		if not isFlagActive("AutoMountBeam") then
			task.wait(0.3)
			return
		end
		fireRemote("BeamsMount")
		local delay = positive(FarmState.numbers.AutoMountDelay, 3)
		local minInterval = RemoteSchema.BeamsMount.minInterval or 0.5
		if delay < minInterval then
			delay = minInterval
		end
		task.wait(delay)
	end)

	setLoop("Sequencer", true, function()
		return 0.05
	end, function()
		processQueue()
	end)

	statsDirty = true

	local boundStats = {}
	local function watchValue(value)
		if boundStats[value] then
			return
		end
		boundStats[value] = true
		track(value.Changed:Connect(function()
			statsDirty = true
		end))
	end

	local function bindLeaderstats(ls)
		if not ls or boundStats[ls] then
			return
		end
		boundStats[ls] = true
		for _, child in ipairs(ls:GetChildren()) do
			if child:IsA("ValueBase") then
				watchValue(child)
			end
		end
		track(ls.ChildAdded:Connect(function(child)
			if child:IsA("ValueBase") then
				watchValue(child)
			end
			statsDirty = true
		end))
		track(ls.ChildRemoved:Connect(function()
			statsDirty = true
		end))
		statsDirty = true
	end

	track(LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))

	local existingLs = LocalPlayer:FindFirstChild("leaderstats")
	if existingLs then
		bindLeaderstats(existingLs)
	else
		task.spawn(function()
			local got = LocalPlayer:WaitForChild("leaderstats", 10)
			if got and alive then
				bindLeaderstats(got)
			end
		end)
	end

	track(LocalPlayer.AttributeChanged:Connect(function()
		statsDirty = true
	end))

	track(LocalPlayer.CharacterRemoving:Connect(function()
		cancelMove()
	end))

	track(Services.UserInputService.InputBegan:Connect(function(input, processed)
		if not alive or processed or not FarmState.flags.ClickDest then
			return
		end
		if Services.UserInputService:GetFocusedTextBox() then
			return
		end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isMouse and not isTouch then
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local px = input.Position.X
		local py = input.Position.Y
		if guiBlocks(px, py) then
			return
		end
		if isMouse then
			local mousePos = Services.UserInputService:GetMouseLocation()
			if guiBlocks(mousePos.X, mousePos.Y) then
				return
			end
		end
		local nowClick = os.clock()
		if nowClick - lastClickAt < 0.15 then
			return
		end
		local _, hum, root = getCharacter()
		if not hum or not root then
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local exclude = {}
		if Marker.part then
			table.insert(exclude, Marker.part)
		end
		for _, plr in ipairs(Services.Players:GetPlayers()) do
			if plr.Character then
				table.insert(exclude, plr.Character)
			end
		end
		params.FilterDescendantsInstances = exclude
		local function cast(rayObj)
			if not rayObj then
				return nil
			end
			local okCast, hit = pcall(function()
				return workspace:Raycast(rayObj.Origin, rayObj.Direction * 5000, params)
			end)
			if okCast then
				return hit
			end
			return nil
		end
		local result
		if isMouse then
			local mousePos = Services.UserInputService:GetMouseLocation()
			result = cast(camera:ViewportPointToRay(mousePos.X, mousePos.Y))
		else
			result = cast(camera:ScreenPointToRay(px, py))
			if not result then
				result = cast(camera:ViewportPointToRay(px, py))
			end
		end
		if not result then
			return
		end
		lastClickAt = nowClick
		local lift = hum.HipHeight + (root.Size.Y * 0.5)
		local ground = result.Position
		local air = ground + Vector3.new(0, lift, 0)
		if not MoveState.busy and #Seq.queue == 0 then
			Seq.originPos = root.Position
		end
		local token = showMarker(ground)
		submitJob({
			owner = "ManualClick",
			priority = 1,
			run = function()
				pcall(function()
					moveTo(air)
				end)
				hideMarkerToken(token)
			end,
		})
	end))

	task.spawn(function()
		if remoteMissing > 0 then
			local deadline = os.clock() + 6
			while alive and remoteMissing > 0 and os.clock() < deadline do
				task.wait(0.3)
				if not alive then
					return
				end
				scanRemotes()
				bindDataSync()
			end
		end
		if not alive then
			return
		end
		statsDirty = true
		local msg = "Remotes: " .. tostring(remoteFound) .. " found, " .. tostring(remoteMissing) .. " missing"
		if #missingNames > 0 then
			local sample = {}
			for i = 1, math.min(3, #missingNames) do
				table.insert(sample, missingNames[i])
			end
			msg = msg .. " (" .. table.concat(sample, ", ") .. ")"
		end
		notify("Framework Loaded", msg)
	end)

	return Handle
end

return Framework
