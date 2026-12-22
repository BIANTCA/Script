local Framework = {}

function Framework.AddScript(Window, Gui)
	Gui = Gui or Window
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local TweenService = game:GetService("TweenService")
	local PathfindingService = game:GetService("PathfindingService")
	local UserInputService = game:GetService("UserInputService")
	local CollectionService = game:GetService("CollectionService")
	local RunService = game:GetService("RunService")
	local LocalPlayer = Players.LocalPlayer

	local Handle = {Tabs = {}, Tab = nil}

	local cleanups = {}
	local conns = {}
	local generation = {}
	local unloaded = false
	local startupNotes = {}

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(conn)
		table.insert(conns, conn)
		return conn
	end

	local function unload()
		if unloaded then
			return
		end
		unloaded = true
		for key in pairs(generation) do
			generation[key] += 1
		end
		for index = #cleanups, 1, -1 do
			pcall(cleanups[index])
		end
		table.clear(cleanups)
		for _, conn in ipairs(conns) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(conns)
	end

	local okEnv, env = pcall(function()
		return getgenv()
	end)
	if not okEnv or type(env) ~= "table" then
		env = _G
	end
	local guardKey = "HerdHuntCleanup_90148168792537"
	if type(env[guardKey]) == "function" then
		pcall(env[guardKey])
	end
	env[guardKey] = unload
	Handle.Unload = unload

	local FarmState = {
		AutoProgress = false,
		AutoField = false,
		AutoStrike = true,
		AutoTrain = false,
		AutoTrainBuy = false,
		AutoBoost = false,
		AutoSword = false,
		AutoFarmUpgrade = false,
		AutoEquipBest = false,
		AutoSell = false,
		AutoQuest = false,
		AutoOffline = false,
		AntiAfk = false,
		SkipFilms = false,
		ModeSlice = 60,
		TargetPriority = "Highest Rarity",
		MinRarity = "Common",
		EdgeSafety = 2,
		StrikeInterval = 0.5,
		MobTimeout = 2,
		StartingStage = 1,
		LoopLastStage = true,
		MovementMethod = "Click To Move",
		ClickDestination = false,
		ShowMarker = true,
		UsePathfinding = false,
		TweenSpeed = 1,
		ArrivalDistance = 4,
		MoveTimeout = 15,
		SkipMethod = "Fast Forward Film Clock",
		SelectedTarget = "Sword Shop",
		SellKeepRare = true,
		StrikesPerMinute = 8,
		LeaveAfterStrike = true,
		LeaveDelay = 1,
		TeleportBaseOnLeave = true,
		EquipInterval = 30,
		SellInterval = 20,
		Stop = 0
	}

	local Config = {
		ActionDelay = 1,
		PostMoveDelay = 1,
		OrchestratorInterval = 0.3,
		JobTimeout = 30,
		MinTweenSpeed = 16
	}

	local Priority = {Emergency = 100, Manual = 80, Sword = 50, Offline = 45, Train = 30, Field = 20, Leave = 60}

	local GameData = {}
	GameData.Config = {}
	GameData.Shared = {}
	GameData.Shared["AnimalCache"] = {
		["Folder"] = "AnimalCache",
		["Store"] = "AnimalModelStore",
		["Remote"] = "AnimalNeed",
		["MaxPerCall"] = 48,
		["KeepGlobalFromStage"] = 19,
		["Retry"] = 5
	}
	GameData.Shared["Boosts"] = {
		["Kinds"] = {
			"Cash",
			"Range",
			"Luck",
			"Mutation"
		},
		["ListAttribute"] = "BoostList"
	}
	GameData.Shared["CatchAnnounceQueue"] = {
		["__index"] = {}
	}
	GameData.Shared["ChatLines"] = {}
	GameData.Shared["ChatLines"].Locals = {
		["v_u_2"] = {
			["&"] = "&amp;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			["\""] = "&quot;",
			["\'"] = "&apos;"
		}
	}
	GameData.Config["AdventConfig"] = {
		["Year"] = 2026,
		["Month"] = 12,
		["Doors"] = 24,
		["LastDay"] = 31,
		["Source"] = "Advent",
		["Tag"] = "AdventCalendar",
		["DataKey"] = "Advent",
		["Golden"] = {
			["Base"] = 0.15,
			["PerStreak"] = 0.07,
			["Max"] = 0.5,
			["Mult"] = 2
		},
		["Tease"] = 0.3,
		["MinSpin"] = 1.6,
		["Taps"] = {
			["Count"] = 3,
			["Grand"] = 4,
			["Idle"] = 1.6,
			["FirstIdle"] = 2.4,
			["Gap"] = 0.2,
			["Peak"] = {
				16,
				26,
				36,
				44
			},
			["Rest"] = {
				4,
				8,
				13,
				16
			}
		},
		["Swing"] = {
			["Strips"] = 16,
			["Focal"] = 2.4,
			["CellStrips"] = 10,
			["CellAngle"] = 72,
			["CellFocal"] = 3.4
		},
		["Board"] = {
			["Position"] = Vector3.new(-101, 1, 18.9),
			["Yaw"] = 0,
			["Width"] = 30,
			["Height"] = 15,
			["Lift"] = 4,
			["PromptDistance"] = 16,
			["BillboardDistance"] = 260,
			["BillboardY"] = 40.7,
			["BillboardStroke"] = 6,
			["BillboardSize"] = Vector2.new(54, 11)
		},
		["Images"] = {
			["Background"] = "rbxassetid://83481868446054",
			["Banner"] = "rbxassetid://102514072050107",
			["Cubby"] = "rbxassetid://73561890359028",
			["Rays"] = "rbxassetid://88606054771912",
			["Sparkle"] = "rbxasset://textures/particles/sparkles_main.dds",
			["Doors"] = {
				["Red"] = "rbxassetid://75316730372139",
				["Green"] = "rbxassetid://136654544964204",
				["Blue"] = "rbxassetid://136118412961847",
				["Purple"] = "rbxassetid://140648842645953",
				["Gold"] = "rbxassetid://71678461457290"
			}
		},
		["Icons"] = {
			["Lucky"] = "rbxassetid://116586587534678",
			["Scaled"] = "rbxassetid://88383743739959",
			["Rainbow"] = "rbxassetid://125972223254043",
			["Christmas"] = "rbxassetid://72101493025933",
			["DiceGold"] = "rbxassetid://133023885729626",
			["DiceRainbow"] = "rbxassetid://106486263004065",
			["DiceVoid"] = "rbxassetid://137386032265264",
			["DiceGlitch"] = "rbxassetid://96911030980286",
			["MoneyBag"] = "rbxassetid://109833140057613",
			["MoneyChest"] = "rbxassetid://131616424415572",
			["RangeBag"] = "rbxassetid://111974634560814",
			["RangeChest"] = "rbxassetid://77317272492175",
			["GrandGift"] = "rbxassetid://139510333296138",
			["Gift"] = "rbxassetid://107006189284186",
			["Luck"] = "rbxassetid://116012600709423",
			["Cash"] = "rbxassetid://73218692593283",
			["Range"] = "rbxassetid://133290519559416",
			["Mutation"] = "rbxassetid://121314883160764"
		},
		["DoorColors"] = {
			"Red",
			"Green",
			"Blue",
			"Purple"
		},
		["DoorBack"] = {
			["Red"] = Color3.fromRGB(150, 22, 26),
			["Green"] = Color3.fromRGB(22, 112, 42),
			["Blue"] = Color3.fromRGB(26, 64, 165),
			["Purple"] = Color3.fromRGB(96, 42, 156),
			["Gold"] = Color3.fromRGB(196, 134, 22)
		},
		["Tiers"] = {
			{
				["Key"] = "Rare",
				["Name"] = "RARE",
				["Color"] = Color3.fromRGB(70, 150, 255),
				["Light"] = Color3.fromRGB(170, 215, 255),
				["Dark"] = Color3.fromRGB(8, 36, 100)
			},
			{
				["Key"] = "Epic",
				["Name"] = "EPIC",
				["Color"] = Color3.fromRGB(180, 90, 255),
				["Light"] = Color3.fromRGB(230, 190, 255),
				["Dark"] = Color3.fromRGB(50, 8, 95)
			},
			{
				["Key"] = "Legendary",
				["Name"] = "LEGENDARY",
				["Color"] = Color3.fromRGB(255, 180, 40),
				["Light"] = Color3.fromRGB(255, 238, 160),
				["Dark"] = Color3.fromRGB(105, 50, 0)
			},
			{
				["Key"] = "Mythic",
				["Name"] = "MYTHIC",
				["Rainbow"] = true,
				["Color"] = Color3.fromRGB(255, 60, 90),
				["Light"] = Color3.fromRGB(255, 185, 200),
				["Dark"] = Color3.fromRGB(100, 0, 25)
			}
		},
		["Rainbow"] = {
			Color3.fromRGB(255, 70, 80),
			Color3.fromRGB(255, 165, 40),
			Color3.fromRGB(255, 238, 70),
			Color3.fromRGB(90, 230, 100),
			Color3.fromRGB(60, 190, 255),
			Color3.fromRGB(150, 95, 255)
		},
		["Layout"] = {
			["Columns"] = 9,
			["Rows"] = 3,
			["Grand"] = {
				["Column"] = 5,
				["Row"] = 1,
				["Span"] = 2
			},
			["Cells"] = {
				{
					12,
					3,
					19,
					7,
					0,
					0,
					15,
					1,
					22
				},
				{
					5,
					17,
					10,
					23,
					0,
					0,
					8,
					20,
					13
				},
				{
					21,
					9,
					2,
					14,
					18,
					6,
					11,
					4,
					16
				}
			}
		},
		["List"] = {
			{
				["Day"] = 1,
				["Title"] = "LUCKY SLASH",
				["Desc"] = "Your next catch is at least HUGE and GOLD!",
				["Icon"] = "Lucky",
				["Tier"] = 1,
				["Rewards"] = {
					{
						["Kind"] = "Lucky",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 2,
				["Title"] = "MONEY BAG + 2X LUCK",
				["Desc"] = "1 hour of money and 15 min of 2x Luck!",
				["Icon"] = "MoneyBag",
				["Tier"] = 1,
				["Rewards"] = {
					{
						["Kind"] = "Money",
						["Minutes"] = 60,
						["Min"] = 50000
					},
					{
						["Kind"] = "Boost",
						["Boost"] = "Luck",
						["Mult"] = 2,
						["Minutes"] = 15
					}
				}
			},
			{
				["Day"] = 3,
				["Title"] = "SCALING EGG",
				["Desc"] = "A pet that grows with your best animal!",
				["Icon"] = "Scaled",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Scaled",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 4,
				["Title"] = "GOLDEN DICE",
				["Desc"] = "Roll for a golden upgrade!",
				["Icon"] = "DiceGold",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Dice",
						["Dice"] = "Gold",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 5,
				["Title"] = "PRISM EGG",
				["Desc"] = "A guaranteed RAINBOW pet!",
				["Icon"] = "Rainbow",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Rainbow",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 6,
				["Title"] = "CHRISTMAS EGG",
				["Desc"] = "A limited Christmas pet!",
				["Icon"] = "Christmas",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Christmas",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 7,
				["Title"] = "3X LUCKY SLASH",
				["Desc"] = "Your next catch is at least HUGE and GOLD!",
				["Icon"] = "Lucky",
				["Tier"] = 3,
				["Big"] = true,
				["Rewards"] = {
					{
						["Kind"] = "Lucky",
						["Count"] = 3
					}
				}
			},
			{
				["Day"] = 8,
				["Title"] = "RANGE BAG",
				["Desc"] = "+50% range right now!",
				["Icon"] = "RangeBag",
				["Tier"] = 1,
				["Rewards"] = {
					{
						["Kind"] = "Range",
						["Percent"] = 50,
						["Min"] = 1000
					}
				}
			},
			{
				["Day"] = 9,
				["Title"] = "SPECTRUM DICE",
				["Desc"] = "Roll for a rainbow upgrade!",
				["Icon"] = "DiceRainbow",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Dice",
						["Dice"] = "Rainbow",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 10,
				["Title"] = "MONEY CHEST",
				["Desc"] = "3 hours of money at once!",
				["Icon"] = "MoneyChest",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Money",
						["Minutes"] = 180,
						["Min"] = 1000000
					}
				}
			},
			{
				["Day"] = 11,
				["Title"] = "2X MUTATION",
				["Desc"] = "30 min of double mutation chance!",
				["Icon"] = "Mutation",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Boost",
						["Boost"] = "Mutation",
						["Mult"] = 2,
						["Minutes"] = 30
					}
				}
			},
			{
				["Day"] = 12,
				["Title"] = "2X CHRISTMAS EGG",
				["Desc"] = "Two limited Christmas pets!",
				["Icon"] = "Christmas",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Christmas",
						["Count"] = 2
					}
				}
			},
			{
				["Day"] = 13,
				["Title"] = "2X LUCKY SLASH",
				["Desc"] = "Your next catch is at least HUGE and GOLD!",
				["Icon"] = "Lucky",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Lucky",
						["Count"] = 2
					}
				}
			},
			{
				["Day"] = 14,
				["Title"] = "2X PRISM EGG",
				["Desc"] = "Two guaranteed RAINBOW pets!",
				["Icon"] = "Rainbow",
				["Tier"] = 3,
				["Big"] = true,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Rainbow",
						["Count"] = 2
					}
				}
			},
			{
				["Day"] = 15,
				["Title"] = "ABYSS DICE",
				["Desc"] = "Roll for a void upgrade!",
				["Icon"] = "DiceVoid",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Dice",
						["Dice"] = "Void",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 16,
				["Title"] = "2X CASH + 2X LUCK",
				["Desc"] = "30 min of double money and luck!",
				["Icon"] = "Cash",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Boost",
						["Boost"] = "Cash",
						["Mult"] = 2,
						["Minutes"] = 30
					},
					{
						["Kind"] = "Boost",
						["Boost"] = "Luck",
						["Mult"] = 2,
						["Minutes"] = 30
					}
				}
			},
			{
				["Day"] = 17,
				["Title"] = "3X SCALING EGG",
				["Desc"] = "Three pets that grow with you!",
				["Icon"] = "Scaled",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Scaled",
						["Count"] = 3
					}
				}
			},
			{
				["Day"] = 18,
				["Title"] = "RANGE CHEST",
				["Desc"] = "+100% range right now!",
				["Icon"] = "RangeChest",
				["Tier"] = 2,
				["Rewards"] = {
					{
						["Kind"] = "Range",
						["Percent"] = 100,
						["Min"] = 10000
					}
				}
			},
			{
				["Day"] = 19,
				["Title"] = "3X LUCKY SLASH",
				["Desc"] = "Your next catch is at least HUGE and GOLD!",
				["Icon"] = "Lucky",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Lucky",
						["Count"] = 3
					}
				}
			},
			{
				["Day"] = 20,
				["Title"] = "HACKER DICE",
				["Desc"] = "Roll for a glitch upgrade!",
				["Icon"] = "DiceGlitch",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Dice",
						["Dice"] = "Glitch",
						["Count"] = 1
					}
				}
			},
			{
				["Day"] = 21,
				["Title"] = "3X PRISM EGG",
				["Desc"] = "Three guaranteed RAINBOW pets!",
				["Icon"] = "Rainbow",
				["Tier"] = 3,
				["Big"] = true,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Rainbow",
						["Count"] = 3
					}
				}
			},
			{
				["Day"] = 22,
				["Title"] = "MEGA MONEY CHEST",
				["Desc"] = "6 hours of money at once!",
				["Icon"] = "MoneyChest",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Money",
						["Minutes"] = 360,
						["Min"] = 2000000
					}
				}
			},
			{
				["Day"] = 23,
				["Title"] = "5X LUCKY SLASH",
				["Desc"] = "Your next catch is at least HUGE and GOLD!",
				["Icon"] = "Lucky",
				["Tier"] = 3,
				["Rewards"] = {
					{
						["Kind"] = "Lucky",
						["Count"] = 5
					}
				}
			},
			{
				["Day"] = 24,
				["Title"] = "GRAND PRIZE",
				["Desc"] = "5 Prism Eggs, 10 Lucky Slashes and 1 hour of 2x Luck!",
				["Icon"] = "GrandGift",
				["Tier"] = 4,
				["Big"] = true,
				["Grand"] = true,
				["Rewards"] = {
					{
						["Kind"] = "Egg",
						["Egg"] = "Rainbow",
						["Count"] = 5
					},
					{
						["Kind"] = "Lucky",
						["Count"] = 10
					},
					{
						["Kind"] = "Boost",
						["Boost"] = "Luck",
						["Mult"] = 2,
						["Minutes"] = 60
					}
				}
			}
		},
		["ByDay"] = {},
		["Text"] = {
			["Title"] = "ADVENT CALENDAR",
			["Today"] = "TODAY!",
			["Locked"] = "OPENS IN %s",
			["Tomorrow"] = "TOMORROW",
			["NextDoor"] = "DOOR %d OPENS IN",
			["Ready"] = "%d DOOR READY!",
			["ReadyMany"] = "%d DOORS READY!",
			["Waiting"] = "NEXT DOOR IN %s",
			["Done"] = "ALL DOORS OPENED!",
			["Over"] = "SEE YOU NEXT YEAR!",
			["CatchUp"] = "A NEW DOOR EVERY DAY!",
			["CatchUpUntil"] = "OPEN ALL DOORS BEFORE DEC 31!",
			["Missed"] = "MISSED",
			["MissedMsg"] = "Too late! Only today\'s door opens.",
			["ScaledDesc"] = "A pet that grows with your best animal!",
			["Streak"] = "%d DAY STREAK",
			["NoStreak"] = "START A STREAK",
			["Chance"] = "%d%% GOLDEN CHANCE",
			["GoldenHint"] = "Open ON ITS DAY for GOLDEN x2!",
			["Golden"] = "GOLDEN x2!",
			["GoldenDesc"] = "GOLDEN x2: everything doubled!",
			["Grand"] = "OPEN DOORS 1-23 TO UNLOCK!",
			["Claim"] = "CLAIM!",
			["Hatch"] = "HATCH!",
			["Progress"] = "%d/%d OPENED",
			["Notice"] = "Door %d is ready! Open it at the Advent Calendar!",
			["Prompt"] = "Open",
			["Object"] = "Advent Calendar",
			["Mystery"] = "???",
			["Early"] = "Not yet! Come back later!",
			["Busy"] = "One moment...",
			["Again"] = "Try again in a moment",
			["Partial"] = "Some rewards delivered. Retry for the rest.",
			["Retry"] = "RETRY",
			["Resumed"] = "All rewards delivered. Total shown above.",
			["Already"] = "Already claimed!",
			["Unavailable"] = "Can\'t verify this gift. Please rejoin.",
			["Tap"] = "TAP!",
			["TapToOpen"] = "TAP TO OPEN!",
			["TomorrowDoor"] = "TOMORROW: DOOR %d",
			["NextTier"] = "%s DOOR",
			["GrandTitle"] = "DOOR 24: GRAND PRIZE",
			["GrandShort"] = "GRAND PRIZE",
			["GrandIn"] = "UNLOCKS IN %s",
			["GrandDays"] = "%d DAYS",
			["GrandDay"] = "1 DAY",
			["GrandOpen"] = "OPEN IT NOW!",
			["GrandNeed"] = "OPEN %d MORE DOORS FIRST",
			["GrandNeedOne"] = "OPEN 1 MORE DOOR FIRST",
			["GrandKeys"] = "%d/%d",
			["GrandDone"] = "CLAIMED!",
			["GrandCount"] = "%d/%d DOORS OPENED",
			["DoorTier"] = "DOOR %d: %s",
			["GrandBill"] = "GRAND PRIZE IN %s",
			["GrandAnnounce"] = "%s OPENED THE ADVENT GRAND PRIZE!",
			["Merry"] = "MERRY CHRISTMAS!",
			["Lit"] = "%d/%d DOORS OPENED!",
			["LitToGrand"] = "%d/%d TO THE GRAND PRIZE!",
			["StreakUp"] = "%d DAY STREAK!",
			["ChanceTomorrow"] = "%d%% GOLDEN TOMORROW",
			["ComeBack"] = "COME BACK TOMORROW!"
		},
		["Colors"] = {
			["Title"] = {
				Color3.fromRGB(255, 248, 190),
				Color3.fromRGB(255, 214, 60)
			},
			["TitleStroke"] = Color3.fromRGB(90, 20, 0),
			["Gold"] = {
				Color3.fromRGB(255, 250, 200),
				Color3.fromRGB(255, 210, 50)
			},
			["GoldStroke"] = Color3.fromRGB(80, 35, 0),
			["Today"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["Streak"] = {
				Color3.fromRGB(255, 230, 120)
			},
			["Claim"] = {
				Color3.fromRGB(200, 255, 60)
			},
			["Close"] = {
				Color3.fromRGB(255, 130, 125)
			},
			["Glow"] = Color3.fromRGB(255, 236, 160),
			["GoldGlow"] = Color3.fromRGB(255, 200, 40),
			["Locked"] = Color3.fromRGB(120, 128, 150),
			["Board"] = Color3.fromRGB(14, 22, 48),
			["Confetti"] = {
				Color3.fromRGB(255, 215, 70),
				Color3.fromRGB(255, 80, 90),
				Color3.fromRGB(90, 220, 255),
				Color3.fromRGB(90, 230, 110),
				Color3.fromRGB(255, 255, 255)
			}
		}
	}
	GameData.Config["AdventConfig"].Locals = {
		["v_u_33"] = {
			["Rainbow"] = "Rainbow",
			["Christmas"] = "Christmas",
			["Scaled"] = "Scaled"
		},
		["v_u_34"] = {
			["Gold"] = "DiceGold",
			["Rainbow"] = "DiceRainbow",
			["Void"] = "DiceVoid",
			["Glitch"] = "DiceGlitch"
		},
		["v_u_35"] = {
			["Luck"] = "Luck",
			["Cash"] = "Cash",
			["Mutation"] = "Mutation"
		}
	}
	GameData.Config["AffordOfferConfig"] = {
		["Enabled"] = true,
		["Packs"] = {
			"Money1",
			"Money2",
			"Money3",
			"Money4"
		},
		["Fallback"] = 2,
		["PromptSeconds"] = 5,
		["BannerSeconds"] = 8,
		["Order"] = 47,
		["Gap"] = 10,
		["DefaultTop"] = 150,
		["ScaleRef"] = 1000,
		["ScaleMin"] = 0.55,
		["ScaleMax"] = 1,
		["Text"] = {
			["Button"] = "GET CASH",
			["Title"] = "+%s CASH",
			["Need"] = "YOU NEED %s MORE",
			["Buy"] = "%s"
		},
		["Look"] = {
			["Art"] = 118,
			["Corner"] = 20,
			["Card"] = {
				440,
				132
			},
			["Face"] = {
				Color3.fromRGB(72, 214, 96)
			},
			["Rim"] = {
				Color3.fromRGB(255, 236, 140)
			},
			["Title"] = {
				Color3.fromRGB(255, 255, 220),
				Color3.fromRGB(255, 214, 60),
				["Stroke"] = Color3.fromRGB(40, 30, 0)
			},
			["Need"] = Color3.fromRGB(225, 255, 225),
			["Rays"] = Color3.fromRGB(255, 236, 150),
			["Bar"] = Color3.fromRGB(255, 226, 90)
		}
	}
	GameData.Config["AnimalAnimConfig"] = {
		["DemonPanther"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Anubis"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["InfernoBehemoth"] = {
			["Walk"] = "79119245362942",
			["Idle"] = "134561893125322"
		},
		["VoidDragon"] = {
			["Walk"] = "107685053862970",
			["Idle"] = "97857819350710"
		},
		["FrostDragon"] = {
			["Walk"] = "107685053862970",
			["Idle"] = "97857819350710"
		},
		["GalaxyDragon"] = {
			["Walk"] = "107685053862970",
			["Idle"] = "97857819350710"
		},
		["BoneRex"] = {
			["Walk"] = "90719570903415",
			["Idle"] = "80951762038766"
		},
		["MechaShark"] = {
			["Walk"] = "83544871149482",
			["Idle"] = "95299891106173"
		},
		["HellfireScorpion"] = {
			["Walk"] = "126300430961789",
			["Idle"] = "125510856149917"
		},
		["Aardvark"] = {
			["Walk"] = "97918546391628",
			["Idle"] = "140258986375415"
		},
		["AcornSquirrel"] = {
			["Walk"] = "107956882905203",
			["Idle"] = "113487229370338"
		},
		["Akita"] = {
			["Walk"] = "137358659810740",
			["Idle"] = "72494564662727"
		},
		["Albatross"] = {
			["Walk"] = "98120578482544",
			["Idle"] = "107206827161271"
		},
		["Amphiptere"] = {
			["Walk"] = "131091524323280",
			["Idle"] = "110523044933407"
		},
		["Anglerfish"] = {
			["Walk"] = "118213918317958",
			["Idle"] = "90157869707462"
		},
		["Ankylosaurus"] = {
			["Walk"] = "94440343655616",
			["Idle"] = "129383092632350"
		},
		["Anteater"] = {
			["Walk"] = "139080096270185",
			["Idle"] = "74964792248730"
		},
		["Archaeopteryx"] = {
			["Walk"] = "85742427005981",
			["Idle"] = "125280777978068"
		},
		["Archer"] = {
			["Walk"] = "89235527677524",
			["Idle"] = "87724999865613"
		},
		["Argentavis"] = {
			["Walk"] = "130934828538456",
			["Idle"] = "96775431708708"
		},
		["Armadillo"] = {
			["Walk"] = "77127151063978",
			["Idle"] = "106390560412793"
		},
		["AustralianCattleDog"] = {
			["Walk"] = "72969203496496",
			["Idle"] = "82116217075568"
		},
		["AutumnRobin"] = {
			["Walk"] = "140176777977237",
			["Idle"] = "130380829928042"
		},
		["Axolotl"] = {
			["Walk"] = "130737707596865",
			["Idle"] = "99800635578724"
		},
		["Azhdarchid"] = {
			["Walk"] = "115363134687653",
			["Idle"] = "96555250382961"
		},
		["BabyPenguin"] = {
			["Walk"] = "107767063572409",
			["Idle"] = "94881300928961"
		},
		["Badger"] = {
			["Walk"] = "89284581117614",
			["Idle"] = "93462459718805"
		},
		["Banshee"] = {
			["Walk"] = "76589398294611",
			["Idle"] = "111980583540581"
		},
		["Bat"] = {
			["Walk"] = "106999894619541",
			["Idle"] = "80570368395874"
		},
		["Bear"] = {
			["Walk"] = "127007867392860",
			["Idle"] = "71611968764674"
		},
		["Beaver"] = {
			["Walk"] = "91804083367853",
			["Idle"] = "95237104653938"
		},
		["Beetle"] = {
			["Walk"] = "93572997081540",
			["Idle"] = "140019050212005"
		},
		["BichonFrise"] = {
			["Walk"] = "111438385615772",
			["Idle"] = "77362928208928"
		},
		["Binturong"] = {
			["Walk"] = "127288559402198",
			["Idle"] = "102416615668591"
		},
		["Bison"] = {
			["Walk"] = "84200781334575",
			["Idle"] = "117313085456980"
		},
		["BlackCat"] = {
			["Walk"] = "86901123905882",
			["Idle"] = "112894311625526"
		},
		["Blobfish"] = {
			["Walk"] = "70614513985758",
			["Idle"] = "103419173387430"
		},
		["BloodBat"] = {
			["Walk"] = "130939287727233",
			["Idle"] = "120831419945315"
		},
		["BlueWhale"] = {
			["Walk"] = "121618553070531",
			["Idle"] = "72019163561031"
		},
		["BoneDragon"] = {
			["Walk"] = "118137813874024",
			["Idle"] = "73282461150155"
		},
		["BonfireSalamander"] = {
			["Walk"] = "114770594690322",
			["Idle"] = "128156588874069"
		},
		["BostonTerrier"] = {
			["Walk"] = "119267643953966",
			["Idle"] = "138433531596255"
		},
		["Brachiosaurus"] = {
			["Walk"] = "72722474793089",
			["Idle"] = "123285781514100"
		},
		["Bull"] = {
			["Walk"] = "100975457325978",
			["Idle"] = "86752770087445"
		},
		["Bunny"] = {
			["Walk"] = "131935380820213",
			["Idle"] = "75781263463547"
		},
		["Bunyip"] = {
			["Walk"] = "85463761768618",
			["Idle"] = "123929555727959"
		},
		["Caladrius"] = {
			["Walk"] = "131281593077010",
			["Idle"] = "110816132459058"
		},
		["CandyCaneCreature"] = {
			["Walk"] = "128634603047147",
			["Idle"] = "137570026329330"
		},
		["Capybara"] = {
			["Walk"] = "125657186724887",
			["Idle"] = "105975367640031"
		},
		["Caracal"] = {
			["Walk"] = "100393153818763",
			["Idle"] = "95145826892525"
		},
		["Cassowary"] = {
			["Walk"] = "70607246306460",
			["Idle"] = "114080523550786"
		},
		["Cat"] = {
			["Walk"] = "138847384506292",
			["Idle"] = "80545317911908"
		},
		["Caterpillar"] = {
			["Walk"] = "90906264377643",
			["Idle"] = "90906264377643",
			["IdleSpeed"] = 0.25
		},
		["CavalierKingCharles"] = {
			["Walk"] = "113652676244941",
			["Idle"] = "91004145454945"
		},
		["Centipede"] = {
			["Walk"] = "93591311337826",
			["Idle"] = "93591311337826",
			["IdleSpeed"] = 0.25
		},
		["Cerberus"] = {
			["Walk"] = "121544873208981",
			["Idle"] = "81640361062107"
		},
		["Chameleon"] = {
			["Walk"] = "135646135370024",
			["Idle"] = "137653755072817"
		},
		["Chicken"] = {
			["Walk"] = "133374029985361",
			["Idle"] = "118297532035134"
		},
		["Chimera"] = {
			["Walk"] = "101948578907758",
			["Idle"] = "121160358146936"
		},
		["ChowChow"] = {
			["Walk"] = "88523690552494",
			["Idle"] = "109515519957837"
		},
		["ChristmasTreeSpirit"] = {
			["Walk"] = "131916844943559",
			["Idle"] = "81590094495790"
		},
		["ChristmasUnicorn"] = {
			["Walk"] = "103780022469556",
			["Idle"] = "85208241510722"
		},
		["Chupacabra"] = {
			["Walk"] = "75895465415556",
			["Idle"] = "95747601996405"
		},
		["ClassicDragon"] = {
			["Walk"] = "137445684316112",
			["Idle"] = "80724647133681"
		},
		["CoalBear"] = {
			["Walk"] = "101721334748052",
			["Idle"] = "88174226041536"
		},
		["CoalKitten"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Cobra"] = {
			["Walk"] = "95383220482020",
			["Idle"] = "89503439221347"
		},
		["Cockatrice"] = {
			["Walk"] = "129433605090689",
			["Idle"] = "76611181738609"
		},
		["Corgi"] = {
			["Walk"] = "138405955330664",
			["Idle"] = "94073954181045"
		},
		["Cow"] = {
			["Walk"] = "84170835848101",
			["Idle"] = "95782825597825"
		},
		["Crab"] = {
			["Walk"] = "136703793004718",
			["Idle"] = "108193422053729"
		},
		["Crocodile"] = {
			["Walk"] = "126237269173508",
			["Idle"] = "92744157702743"
		},
		["CursedOwl"] = {
			["Walk"] = "124391656511173",
			["Idle"] = "139360139653735"
		},
		["CursedRaven"] = {
			["Walk"] = "132650208332456",
			["Idle"] = "125694348121110"
		},
		["Cuttlefish"] = {
			["Walk"] = "109360646043983",
			["Idle"] = "94091121528020"
		},
		["Demon"] = {
			["Walk"] = "94135977448180",
			["Idle"] = "134027524052379"
		},
		["Dimetrodon"] = {
			["Walk"] = "93333259055477",
			["Idle"] = "88128725693032"
		},
		["Dingo"] = {
			["Walk"] = "100342084329876",
			["Idle"] = "127195129694787"
		},
		["Dog"] = {
			["Walk"] = "122138835805057",
			["Idle"] = "129732385572461"
		},
		["Doll"] = {
			["Walk"] = "127622657806452",
			["Idle"] = "111310747066885"
		},
		["DullahanHorse"] = {
			["Walk"] = "135519153604077",
			["Idle"] = "99337631602443"
		},
		["DumboOctopus"] = {
			["Walk"] = "81127394035992",
			["Idle"] = "106760608508058"
		},
		["ElderKraken"] = {
			["Walk"] = "109329045903692",
			["Idle"] = "138650756264977"
		},
		["Elephant"] = {
			["Walk"] = "103396530734988",
			["Idle"] = "89358711340373"
		},
		["Elf"] = {
			["Walk"] = "121854291144542",
			["Idle"] = "91660910843566"
		},
		["Emu"] = {
			["Walk"] = "107244063135272",
			["Idle"] = "120069933207683"
		},
		["EnglishBulldog"] = {
			["Walk"] = "84760168913699",
			["Idle"] = "96627465733676"
		},
		["FallowFawn"] = {
			["Walk"] = "137006987182064",
			["Idle"] = "70813376439331"
		},
		["Fangtooth"] = {
			["Walk"] = "93785432838075",
			["Idle"] = "127536276106192"
		},
		["FennecFox"] = {
			["Walk"] = "112904801081120",
			["Idle"] = "90808921760333"
		},
		["Fenrir"] = {
			["Walk"] = "79689913327023",
			["Idle"] = "136153916270393"
		},
		["FirePhoenix"] = {
			["Walk"] = "105459339177008",
			["Idle"] = "136660194827824"
		},
		["Flamingo"] = {
			["Walk"] = "134247299924161",
			["Idle"] = "71725920316178"
		},
		["Fossa"] = {
			["Walk"] = "133701552646821",
			["Idle"] = "136450412130896"
		},
		["Frankenstein"] = {
			["Walk"] = "100690921986032",
			["Idle"] = "133207080569244"
		},
		["Frog"] = {
			["Walk"] = "117921325305739",
			["Idle"] = "131290211579916"
		},
		["FrostRam"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Gallimimus"] = {
			["Walk"] = "77716347137104",
			["Idle"] = "95641118073019"
		},
		["Gargoyle"] = {
			["Walk"] = "118451137648816",
			["Idle"] = "130244829761902"
		},
		["GargoyleBat"] = {
			["Walk"] = "126771844899642",
			["Idle"] = "118159256745909"
		},
		["Garuda"] = {
			["Walk"] = "84159394888313",
			["Idle"] = "109945208278829"
		},
		["Gecko"] = {
			["Walk"] = "128344498200146",
			["Idle"] = "89154057039325"
		},
		["Ghost"] = {
			["Walk"] = "81929099477407",
			["Idle"] = "96638240448630"
		},
		["GhostlyHorse"] = {
			["Walk"] = "102208474177470",
			["Idle"] = "109370184740791"
		},
		["GhostPirate"] = {
			["Walk"] = "88672535655218",
			["Idle"] = "77426532438094"
		},
		["Ghoul"] = {
			["Walk"] = "85859947029936",
			["Idle"] = "128931085849730"
		},
		["GiantGiraffe"] = {
			["Walk"] = "94632241414369",
			["Idle"] = "118455693305928"
		},
		["GiantIsopod"] = {
			["Walk"] = "73970297733056",
			["Idle"] = "107378443088809"
		},
		["GiantSquid"] = {
			["Walk"] = "120323679767702",
			["Idle"] = "124138183214918"
		},
		["GingerbreadDragon"] = {
			["Walk"] = "107070368602393",
			["Idle"] = "139598460895513"
		},
		["GingerbreadMan"] = {
			["Walk"] = "82002857091876",
			["Idle"] = "120944601353082"
		},
		["Giraffe"] = {
			["Walk"] = "106455233389079",
			["Idle"] = "108717343210988"
		},
		["GlacierBear"] = {
			["Walk"] = "101721334748052",
			["Idle"] = "88174226041536"
		},
		["Goat"] = {
			["Walk"] = "112814972428329",
			["Idle"] = "75879264072405"
		},
		["GoblinShark"] = {
			["Walk"] = "72958317074951",
			["Idle"] = "121930020140495"
		},
		["GoldenRetriever"] = {
			["Walk"] = "122138835805057",
			["Idle"] = "129732385572461"
		},
		["Goldfish"] = {
			["Walk"] = "110812101518284",
			["Idle"] = "96875631846891"
		},
		["Gorilla"] = {
			["Walk"] = "100470326149458",
			["Idle"] = "98567686029866"
		},
		["GreatDane"] = {
			["Walk"] = "109649911988973",
			["Idle"] = "103332597261505"
		},
		["GreatWhiteShark"] = {
			["Walk"] = "83544871149482",
			["Idle"] = "95299891106173"
		},
		["GreenAnaconda"] = {
			["Walk"] = "133072268239044",
			["Idle"] = "84583149836612"
		},
		["GreenDragon"] = {
			["Walk"] = "107685053862970",
			["Idle"] = "97857819350710"
		},
		["Griffin"] = {
			["Walk"] = "119404283886800",
			["Idle"] = "127095509972041"
		},
		["GrimReaper"] = {
			["Walk"] = "74534571973613",
			["Idle"] = "118138129185668"
		},
		["GuineaPig"] = {
			["Walk"] = "97147741573012",
			["Idle"] = "128909032666145"
		},
		["Hamster"] = {
			["Walk"] = "137353024194327",
			["Idle"] = "73184719579361"
		},
		["HarvestMoonStag"] = {
			["Walk"] = "74348211437007",
			["Idle"] = "72710372312507"
		},
		["HarvestPhoenix"] = {
			["Walk"] = "80999949959646",
			["Idle"] = "124496265191052"
		},
		["HauntedRaven"] = {
			["Walk"] = "101318757387397",
			["Idle"] = "102385074572281"
		},
		["HeadlessHorseman"] = {
			["Walk"] = "100283509662543",
			["Idle"] = "126746079098082"
		},
		["Hedgehog"] = {
			["Walk"] = "88163515591069",
			["Idle"] = "104716202424867"
		},
		["Hellhound"] = {
			["Walk"] = "128379866136525",
			["Idle"] = "97964172266140"
		},
		["Hippo"] = {
			["Walk"] = "79119245362942",
			["Idle"] = "134561893125322"
		},
		["HoneyBadger"] = {
			["Walk"] = "91058085244718",
			["Idle"] = "77562730139163"
		},
		["Horse"] = {
			["Walk"] = "135925782072979",
			["Idle"] = "136869721646967"
		},
		["Hydra"] = {
			["Walk"] = "138575374041587",
			["Idle"] = "88778181281346"
		},
		["Hyena"] = {
			["Walk"] = "126319557534886",
			["Idle"] = "81639877773431"
		},
		["IceDragon"] = {
			["Walk"] = "125049957175500",
			["Idle"] = "129269326590785"
		},
		["Iguana"] = {
			["Walk"] = "78678238501585",
			["Idle"] = "79494032898017"
		},
		["Jackal"] = {
			["Walk"] = "85498167290142",
			["Idle"] = "95496910787083"
		},
		["Jackalope"] = {
			["Walk"] = "119155869735385",
			["Idle"] = "74605527640095"
		},
		["JackOLantern"] = {
			["Walk"] = "76693102466592",
			["Idle"] = "131698983303452"
		},
		["Jellyfish"] = {
			["Walk"] = "97348536660284",
			["Idle"] = "123788974362681"
		},
		["JingleGoat"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Kangaroo"] = {
			["Walk"] = "90628386441658",
			["Idle"] = "130830906011771"
		},
		["Kappa"] = {
			["Walk"] = "82889004064593",
			["Idle"] = "104777296391124"
		},
		["Kitsune"] = {
			["Walk"] = "87280358586551",
			["Idle"] = "73004688994011"
		},
		["Koala"] = {
			["Walk"] = "72798260609620",
			["Idle"] = "105161989017391"
		},
		["KomodoDragon"] = {
			["Walk"] = "108902403467745",
			["Idle"] = "76161829527986"
		},
		["Kookaburra"] = {
			["Walk"] = "120757747807445",
			["Idle"] = "101975531784264"
		},
		["Kraken"] = {
			["Walk"] = "121884005094517",
			["Idle"] = "83402295407235"
		},
		["KrampusDragon"] = {
			["Walk"] = "107685053862970",
			["Idle"] = "97857819350710"
		},
		["KrampusWolf"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["KrampusYak"] = {
			["Walk"] = "79119245362942",
			["Idle"] = "134561893125322"
		},
		["Ladybug"] = {
			["Walk"] = "74641726947577",
			["Idle"] = "86797259101374"
		},
		["LeafySeaDragon"] = {
			["Walk"] = "98880284265060",
			["Idle"] = "121938049944418"
		},
		["Lemur"] = {
			["Walk"] = "99186923515795",
			["Idle"] = "116849477951116"
		},
		["Leviathan"] = {
			["Walk"] = "109922791073437",
			["Idle"] = "83566711400534"
		},
		["Lich"] = {
			["Walk"] = "79506894634746",
			["Idle"] = "140713424359129"
		},
		["Lindworm"] = {
			["Walk"] = "73508460555432",
			["Idle"] = "113032880656360"
		},
		["Lion"] = {
			["Walk"] = "112442894696452",
			["Idle"] = "131039692977781"
		},
		["LivingPumpkin"] = {
			["Walk"] = "134560394690854",
			["Idle"] = "98682505308210"
		},
		["LivingTree"] = {
			["Walk"] = "72217223506938",
			["Idle"] = "109415875636196"
		},
		["Lizard"] = {
			["Walk"] = "140496070319194",
			["Idle"] = "86235799781239"
		},
		["Llama"] = {
			["Walk"] = "74506772447700",
			["Idle"] = "90389235324513"
		},
		["LunarMoth"] = {
			["Walk"] = "90004406527073",
			["Idle"] = "137546814173740"
		},
		["Maltese"] = {
			["Walk"] = "127597034021577",
			["Idle"] = "125345203411867"
		},
		["Mammoth"] = {
			["Walk"] = "88371777825781",
			["Idle"] = "82033685631984"
		},
		["Manticore"] = {
			["Walk"] = "115680775455736",
			["Idle"] = "139676620577262"
		},
		["MantisShrimp"] = {
			["Walk"] = "110546639951468",
			["Idle"] = "81475910854873"
		},
		["MapleCardinal"] = {
			["Walk"] = "120031617638830",
			["Idle"] = "84791056383600"
		},
		["Meerkat"] = {
			["Walk"] = "135998984437507",
			["Idle"] = "130379571875352"
		},
		["Megalodon"] = {
			["Walk"] = "77586194502113",
			["Idle"] = "92139590337539"
		},
		["Microraptor"] = {
			["Walk"] = "103871548926846",
			["Idle"] = "94238224577911"
		},
		["Millipede"] = {
			["Walk"] = "117989364676217",
			["Idle"] = "117989364676217",
			["IdleSpeed"] = 0.25
		},
		["Minotaur"] = {
			["Walk"] = "77562858564946",
			["Idle"] = "94006528269195"
		},
		["Moose"] = {
			["Walk"] = "98825499212031",
			["Idle"] = "87143872489907"
		},
		["Mosasaurus"] = {
			["Walk"] = "91623689515910",
			["Idle"] = "71634186382751"
		},
		["Mothman"] = {
			["Walk"] = "133427398489329",
			["Idle"] = "77784898740852"
		},
		["MuscovyDuck"] = {
			["Walk"] = "89494882594856",
			["Idle"] = "75044232828884"
		},
		["Nautilus"] = {
			["Walk"] = "109631889294525",
			["Idle"] = "99006829560980"
		},
		["Newt"] = {
			["Walk"] = "84491668908054",
			["Idle"] = "117007357804974"
		},
		["NightBat"] = {
			["Walk"] = "122108227658669",
			["Idle"] = "108375458381806"
		},
		["NightMare"] = {
			["Walk"] = "132790894913097",
			["Idle"] = "119287809099348"
		},
		["Nutcracker"] = {
			["Walk"] = "72467581957866",
			["Idle"] = "78260332812679"
		},
		["OakheartEnt"] = {
			["Walk"] = "138997312141771",
			["Idle"] = "97646508788976"
		},
		["Okapi"] = {
			["Walk"] = "128869926438450",
			["Idle"] = "121101747801391"
		},
		["Ostrich"] = {
			["Walk"] = "108257092081972",
			["Idle"] = "127470278472887"
		},
		["Otter"] = {
			["Walk"] = "92173147935773",
			["Idle"] = "115056254785037"
		},
		["Owl"] = {
			["Walk"] = "101391602584956",
			["Idle"] = "129913891030008"
		},
		["Papillon"] = {
			["Walk"] = "81782767424154",
			["Idle"] = "137833067786464"
		},
		["Parrot"] = {
			["Walk"] = "108006163620740",
			["Idle"] = "80513975796636"
		},
		["Peacock"] = {
			["Walk"] = "129649390810046",
			["Idle"] = "87971082381220"
		},
		["Pegasus"] = {
			["Walk"] = "114251543585061",
			["Idle"] = "138287684197780"
		},
		["Penguin"] = {
			["Walk"] = "130616901068341",
			["Idle"] = "128726577707566"
		},
		["PhantomDog"] = {
			["Walk"] = "135336876487813",
			["Idle"] = "106625690139284"
		},
		["Pigeon"] = {
			["Walk"] = "87703224876682",
			["Idle"] = "93247559193796"
		},
		["PlagueDoctor"] = {
			["Walk"] = "79220313506481",
			["Idle"] = "92820504644554"
		},
		["Platypus"] = {
			["Walk"] = "121945182564462",
			["Idle"] = "116357176484142"
		},
		["Plesiosaur"] = {
			["Walk"] = "93604470263445",
			["Idle"] = "84873036839394"
		},
		["PolarBear"] = {
			["Walk"] = "125513206375392",
			["Idle"] = "131661669802036"
		},
		["Poltergeist"] = {
			["Walk"] = "116151440843250",
			["Idle"] = "137697094610011"
		},
		["Pony"] = {
			["Walk"] = "138158178993360",
			["Idle"] = "95383266991581"
		},
		["Porcupine"] = {
			["Walk"] = "87547681393031",
			["Idle"] = "139538195508618"
		},
		["PrayingMantis"] = {
			["Walk"] = "126300430961789",
			["Idle"] = "125510856149917"
		},
		["PrehistoricDragonfly"] = {
			["Walk"] = "103431857662196",
			["Idle"] = "74128681784901"
		},
		["PrehistoricMoth"] = {
			["Walk"] = "90004406527073",
			["Idle"] = "137546814173740"
		},
		["PresentPup"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Pteranodon"] = {
			["Walk"] = "87967275921519",
			["Idle"] = "74632679786979"
		},
		["Pterodactyl"] = {
			["Walk"] = "131503321734393",
			["Idle"] = "94549629180853"
		},
		["Puffin"] = {
			["Walk"] = "118644277830778",
			["Idle"] = "138404612285836"
		},
		["PumpkinGolem"] = {
			["Walk"] = "132354049174389",
			["Idle"] = "70742440582035"
		},
		["Qilin"] = {
			["Walk"] = "134468303072288",
			["Idle"] = "79708059227141"
		},
		["Quetzalcoatlus"] = {
			["Walk"] = "108391058826872",
			["Idle"] = "118645347859649"
		},
		["Quokka"] = {
			["Walk"] = "139157690087253",
			["Idle"] = "114263585390438"
		},
		["Raiju"] = {
			["Walk"] = "79932135898399",
			["Idle"] = "107958390958363"
		},
		["Raven"] = {
			["Walk"] = "114610667146704",
			["Idle"] = "113775383772144"
		},
		["ReapersSteed"] = {
			["Walk"] = "87461382385990",
			["Idle"] = "120732900756034"
		},
		["RedPanda"] = {
			["Walk"] = "92173147935773",
			["Idle"] = "115056254785037"
		},
		["Roc"] = {
			["Walk"] = "111731363696263",
			["Idle"] = "104543392170728"
		},
		["Rudolph"] = {
			["Walk"] = "139572001172634",
			["Idle"] = "109697065352723"
		},
		["RussetFox"] = {
			["Walk"] = "139650669197778",
			["Idle"] = "127196384874965"
		},
		["SaberToothTiger"] = {
			["Walk"] = "83616470824734",
			["Idle"] = "96802211198165"
		},
		["Salamander"] = {
			["Walk"] = "124334558327695",
			["Idle"] = "73200054692178"
		},
		["SaltwaterCrocodile"] = {
			["Walk"] = "120933208280947",
			["Idle"] = "86852687582367"
		},
		["SantasPolarBear"] = {
			["Walk"] = "117883755687950",
			["Idle"] = "72124545836856"
		},
		["Scarecrow"] = {
			["Walk"] = "87218100603659",
			["Idle"] = "94145602608915"
		},
		["Seal"] = {
			["Walk"] = "95330335088136",
			["Idle"] = "140210268080181"
		},
		["SeaTurtle"] = {
			["Walk"] = "73486298682514",
			["Idle"] = "104734723714679"
		},
		["SecretaryBird"] = {
			["Walk"] = "111759350155542",
			["Idle"] = "107792626717698"
		},
		["Serval"] = {
			["Walk"] = "86308659493411",
			["Idle"] = "103769847875119"
		},
		["ShadowDemon"] = {
			["Walk"] = "122120905375489",
			["Idle"] = "94614684161913"
		},
		["ShadowWolf"] = {
			["Walk"] = "104070180522736",
			["Idle"] = "122211951622061"
		},
		["Shark"] = {
			["Walk"] = "92166559830574",
			["Idle"] = "77805533846505"
		},
		["ShibaInu"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Shoebill"] = {
			["Walk"] = "130691054688056",
			["Idle"] = "140110747941904"
		},
		["Simurgh"] = {
			["Walk"] = "131495288635514",
			["Idle"] = "123222620241325"
		},
		["Skeleton"] = {
			["Walk"] = "132264330438394",
			["Idle"] = "77999824978193"
		},
		["SkeletonHorse"] = {
			["Walk"] = "102208474177470",
			["Idle"] = "109370184740791"
		},
		["SleighReindeer"] = {
			["Walk"] = "117406569158466",
			["Idle"] = "101576793837238"
		},
		["Sloth"] = {
			["Walk"] = "114525712259444",
			["Idle"] = "127770909982143"
		},
		["Snail"] = {
			["Walk"] = "131102153265882",
			["Idle"] = "89205086557830"
		},
		["Snake"] = {
			["Walk"] = "104859199782228",
			["Idle"] = "95290069987711"
		},
		["SnowHare"] = {
			["Walk"] = "97908661906999",
			["Idle"] = "139985824413148"
		},
		["Snowman"] = {
			["Walk"] = "121366191700378",
			["Idle"] = "105901978769853"
		},
		["Specter"] = {
			["Walk"] = "91470193574085",
			["Idle"] = "133024495844912"
		},
		["Sphinx"] = {
			["Walk"] = "100710389756342",
			["Idle"] = "109159398690365"
		},
		["Spider"] = {
			["Walk"] = "137413631823446",
			["Idle"] = "74893046410891"
		},
		["Spinosaurus"] = {
			["Walk"] = "113270807379732",
			["Idle"] = "95784883198833"
		},
		["Stegosaurus"] = {
			["Walk"] = "131846068711118",
			["Idle"] = "102767792678239"
		},
		["StymphalianBird"] = {
			["Walk"] = "119174260899769",
			["Idle"] = "107831254756163"
		},
		["Swordfish"] = {
			["Walk"] = "125930998686809",
			["Idle"] = "72392219882488"
		},
		["Tanuki"] = {
			["Walk"] = "101327174405598",
			["Idle"] = "74153577261457"
		},
		["Tapir"] = {
			["Walk"] = "99961334417196",
			["Idle"] = "117136975247471"
		},
		["Thunderbird"] = {
			["Walk"] = "77213952328289",
			["Idle"] = "111510011918255"
		},
		["Tiger"] = {
			["Walk"] = "123770491428817",
			["Idle"] = "121232089700582"
		},
		["TinselFox"] = {
			["Walk"] = "88690270933771",
			["Idle"] = "75915517874114"
		},
		["Toad"] = {
			["Walk"] = "95282024005573",
			["Idle"] = "118170532376995"
		},
		["ToadstoolGolem"] = {
			["Walk"] = "102641965931557",
			["Idle"] = "106602449561062"
		},
		["Tortoise"] = {
			["Walk"] = "78429565790565",
			["Idle"] = "133040461163339"
		},
		["Toucan"] = {
			["Walk"] = "104090398703188",
			["Idle"] = "70876208626586"
		},
		["TRex"] = {
			["Walk"] = "90719570903415",
			["Idle"] = "80951762038766"
		},
		["Triceratops"] = {
			["Walk"] = "129092728513596",
			["Idle"] = "82678427706627"
		},
		["TripleCobra"] = {
			["Walk"] = "102486645991129",
			["Idle"] = "94076775426296"
		},
		["Turtle"] = {
			["Walk"] = "127983499978277",
			["Idle"] = "129250794495630"
		},
		["UndeadKnight"] = {
			["Walk"] = "129270742923154",
			["Idle"] = "139573903673980"
		},
		["Unicorn"] = {
			["Walk"] = "136314063004028",
			["Idle"] = "137349756203175"
		},
		["Vampire"] = {
			["Walk"] = "116957042380738",
			["Idle"] = "71982882264319"
		},
		["VampireBat"] = {
			["Walk"] = "112027218831880",
			["Idle"] = "138169694291176"
		},
		["Velociraptor"] = {
			["Walk"] = "128349659580800",
			["Idle"] = "75025001127147"
		},
		["Werewolf"] = {
			["Walk"] = "84567619260737",
			["Idle"] = "88793949713707"
		},
		["Whale"] = {
			["Walk"] = "96324915119218",
			["Idle"] = "91710278332188"
		},
		["WhiteRhino"] = {
			["Walk"] = "116375647482833",
			["Idle"] = "110417396799446"
		},
		["WingedImp"] = {
			["Walk"] = "116955548330114",
			["Idle"] = "72346308486684"
		},
		["Witch"] = {
			["Walk"] = "80889646616960",
			["Idle"] = "106895039500236"
		},
		["WitchCat"] = {
			["Walk"] = "124779877592247",
			["Idle"] = "124058109766391"
		},
		["Wolf"] = {
			["Walk"] = "78828353636282",
			["Idle"] = "113016119291611"
		},
		["WoollyMammoth"] = {
			["Walk"] = "93889981367431",
			["Idle"] = "138897095567710"
		},
		["Wraith"] = {
			["Walk"] = "108843129705630",
			["Idle"] = "72276701800082"
		},
		["WreathCreature"] = {
			["Walk"] = "76679987850284",
			["Idle"] = "94936594772239"
		},
		["Wyvern"] = {
			["Walk"] = "139976652286755",
			["Idle"] = "79996806875252"
		},
		["Yak"] = {
			["Walk"] = "84521497500285",
			["Idle"] = "77227753836133"
		},
		["YiQi"] = {
			["Walk"] = "94584831990738",
			["Idle"] = "120809498647014"
		},
		["Zebra"] = {
			["Walk"] = "94404891360282",
			["Idle"] = "90240351627612"
		},
		["Zombie"] = {
			["Walk"] = "74912032569094",
			["Idle"] = "127419856757481"
		},
		["ZombieCrow"] = {
			["Walk"] = "110637576684972",
			["Idle"] = "99854001299951"
		},
		["ZombieDog"] = {
			["Walk"] = "77248750288875",
			["Idle"] = "80882508396809"
		}
	}
	GameData.Config["AnimalConfig"] = {
		["LuckFromRarity"] = 3,
		["Packs"] = {
			"Bundle",
			"Pack5",
			"Halloween",
			"Christmas",
			"Monster"
		},
		["ModelAsset"] = 118451255355939,
		["FrontOffset"] = CFrame.Angles(0, -1.5707963267948966, 0),
		["AnimalModelAsset"] = 114651366357011,
		["Variants"] = {
			["Normal"] = {
				["Name"] = "Normal",
				["Mult"] = 1
			},
			["Gold"] = {
				["Name"] = "Gold",
				["Mult"] = 1.5,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(255, 170, 0),
					["Pack5"] = Color3.fromRGB(222, 148, 0),
					["Halloween"] = Color3.fromRGB(255, 170, 0),
					["Christmas"] = Color3.fromRGB(222, 148, 0),
					["Monster"] = Color3.fromRGB(222, 148, 0)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(255, 220, 43),
					["Pack5"] = Color3.fromRGB(255, 220, 43),
					["Halloween"] = Color3.fromRGB(255, 220, 43),
					["Christmas"] = Color3.fromRGB(255, 220, 43),
					["Monster"] = Color3.fromRGB(255, 220, 43)
				}
			},
			["Diamond"] = {
				["Name"] = "Diamond",
				["Mult"] = 2,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(69, 199, 255),
					["Pack5"] = Color3.fromRGB(60, 177, 255),
					["Halloween"] = Color3.fromRGB(57, 209, 255),
					["Christmas"] = Color3.fromRGB(60, 177, 255),
					["Monster"] = Color3.fromRGB(60, 177, 255)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(85, 255, 255),
					["Pack5"] = Color3.fromRGB(170, 255, 255),
					["Halloween"] = Color3.fromRGB(85, 255, 255),
					["Christmas"] = Color3.fromRGB(85, 255, 255),
					["Monster"] = Color3.fromRGB(85, 255, 255)
				}
			},
			["Ruby"] = {
				["Name"] = "Ruby",
				["Mult"] = 3,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(255, 87, 90),
					["Pack5"] = Color3.fromRGB(255, 84, 84),
					["Halloween"] = Color3.fromRGB(255, 70, 84),
					["Christmas"] = Color3.fromRGB(255, 84, 84),
					["Monster"] = Color3.fromRGB(255, 84, 84)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(255, 61, 61),
					["Pack5"] = Color3.fromRGB(255, 85, 127),
					["Halloween"] = Color3.fromRGB(255, 61, 61),
					["Christmas"] = Color3.fromRGB(255, 61, 61),
					["Monster"] = Color3.fromRGB(255, 61, 61)
				}
			},
			["Emerald"] = {
				["Name"] = "Emerald",
				["Mult"] = 5,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(55, 255, 112),
					["Pack5"] = Color3.fromRGB(85, 255, 127),
					["Halloween"] = Color3.fromRGB(60, 255, 120),
					["Christmas"] = Color3.fromRGB(85, 255, 127),
					["Monster"] = Color3.fromRGB(85, 255, 127)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(85, 255, 127),
					["Pack5"] = Color3.fromRGB(112, 255, 141),
					["Halloween"] = Color3.fromRGB(85, 255, 127),
					["Christmas"] = Color3.fromRGB(85, 255, 127),
					["Monster"] = Color3.fromRGB(85, 255, 127)
				}
			},
			["Rainbow"] = {
				["Name"] = "Rainbow",
				["Mult"] = 1,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(255, 140, 228),
					["Pack5"] = Color3.fromRGB(255, 140, 228),
					["Halloween"] = Color3.fromRGB(255, 140, 228),
					["Christmas"] = Color3.fromRGB(255, 140, 228),
					["Monster"] = Color3.fromRGB(255, 140, 228)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(255, 255, 255),
					["Pack5"] = Color3.fromRGB(255, 255, 255),
					["Halloween"] = Color3.fromRGB(255, 255, 255),
					["Christmas"] = Color3.fromRGB(255, 255, 255),
					["Monster"] = Color3.fromRGB(255, 255, 255)
				}
			},
			["Midnight"] = {
				["Name"] = "Midnight",
				["Mult"] = 1
			},
			["Galaxy"] = {
				["Name"] = "Galaxy",
				["Mult"] = 1,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(90, 43, 192),
					["Pack5"] = Color3.fromRGB(101, 48, 203),
					["Halloween"] = Color3.fromRGB(107, 46, 193),
					["Christmas"] = Color3.fromRGB(95, 43, 202),
					["Monster"] = Color3.fromRGB(99, 48, 205)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(85, 238, 255),
					["Pack5"] = Color3.fromRGB(91, 250, 255),
					["Halloween"] = Color3.fromRGB(80, 233, 255),
					["Christmas"] = Color3.fromRGB(108, 244, 255),
					["Monster"] = Color3.fromRGB(106, 237, 255)
				}
			},
			["Cursed"] = {
				["Name"] = "Cursed",
				["Mult"] = 1,
				["Tint"] = {
					["Bundle"] = Color3.fromRGB(96, 34, 150),
					["Pack5"] = Color3.fromRGB(88, 30, 140),
					["Halloween"] = Color3.fromRGB(96, 34, 150),
					["Christmas"] = Color3.fromRGB(88, 30, 140),
					["Monster"] = Color3.fromRGB(88, 30, 140)
				},
				["Fx"] = {
					["Bundle"] = Color3.fromRGB(255, 84, 60),
					["Pack5"] = Color3.fromRGB(255, 84, 60),
					["Halloween"] = Color3.fromRGB(255, 84, 60),
					["Christmas"] = Color3.fromRGB(255, 84, 60),
					["Monster"] = Color3.fromRGB(255, 84, 60)
				}
			},
			["Nightmare"] = {
				["Name"] = "Nightmare",
				["Mult"] = 3,
				["Tint"] = {
					["Halloween"] = Color3.fromRGB(113, 17, 17)
				},
				["Fx"] = {
					["Halloween"] = Color3.fromRGB(168, 50, 50)
				}
			},
			["MidnightPurple"] = {
				["Name"] = "Midnight Purple",
				["Mult"] = 5,
				["Tint"] = {
					["Halloween"] = Color3.fromRGB(81, 7, 127)
				},
				["Fx"] = {
					["Halloween"] = Color3.fromRGB(170, 85, 255)
				}
			}
		},
		["VariantSets"] = {
			["Standard"] = {
				{
					"Normal",
					89
				},
				{
					"Gold",
					7
				},
				{
					"Diamond",
					2.5
				},
				{
					"Ruby",
					1
				},
				{
					"Emerald",
					0.5
				}
			},
			["Halloween"] = {
				{
					"Normal",
					89
				},
				{
					"Gold",
					7
				},
				{
					"Diamond",
					2.5
				},
				{
					"Nightmare",
					1
				},
				{
					"MidnightPurple",
					0.5
				}
			}
		},
		["Animals"] = {},
		["ById"] = {},
		["Eggs"] = {},
		["EggOrder"] = {},
		["MutationVariant"] = {
			["RAINBOW"] = "Rainbow",
			["GALAXY"] = "Galaxy"
		},
		["LengthCap"] = {
			["Ratio"] = 1.6,
			["Min"] = 16
		}
	}
	GameData.Config["AnimalConfig"].Locals = {
		["v_u_4"] = {
			{
				{
					{
						["Name"] = "Chicken",
						["Mesh"] = "ChickenEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Cow",
						["Mesh"] = "CowEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Muscovy Duck",
						["Mesh"] = "Muscovy_DuckEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Bunny",
						["Mesh"] = "BunnyEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Guinea Pig",
						["Mesh"] = "GuiennaPigEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Pony",
						["Mesh"] = "PonyEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Pigeon",
						["Mesh"] = "PigeonEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Horse",
						["Mesh"] = "HorseEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Bull",
						["Mesh"] = "BullEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Jackalope",
						["Mesh"] = "JackalopeEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Hedgehog",
						["Mesh"] = "HedgehogEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Badger",
						["Mesh"] = "BadgerEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Tanuki",
						["Mesh"] = "TanukiEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Owl",
						["Mesh"] = "OwlEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Otter",
						["Mesh"] = "OtterEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Red Panda",
						["Mesh"] = "RedPandaEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Capybara",
						["Mesh"] = "CapybaraEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Wolf",
						["Mesh"] = "WolfEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Bear",
						["Mesh"] = "BearEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Green Dragon",
						["Mesh"] = "GreenDragonEgg",
						["Pack"] = "Pack5"
					}
				}
			},
			{
				{
					{
						["Name"] = "Meerkat",
						["Mesh"] = "MeerkatEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Fennec Fox",
						["Mesh"] = "FennecFoxEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Ostrich",
						["Mesh"] = "OstrichEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Hyena",
						["Mesh"] = "HyenaEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Jackal",
						["Mesh"] = "JackalEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Zebra",
						["Mesh"] = "ZebraEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Giraffe",
						["Mesh"] = "GiraffeEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Lion",
						["Mesh"] = "LionEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Elephant",
						["Mesh"] = "ElephantEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Sphinx",
						["Mesh"] = "SPHINXEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Beaver",
						["Mesh"] = "BeaverEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Porcupine",
						["Mesh"] = "PorcupineEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Raven",
						["Mesh"] = "RavenEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Honey Badger",
						["Mesh"] = "HoneyBadgerEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Dog",
						["Mesh"] = "DogEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Llama",
						["Mesh"] = "LlamaEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Goat",
						["Mesh"] = "GoatEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Moose",
						["Mesh"] = "MooseEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Bison",
						["Mesh"] = "AmericanBisonEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Griffin",
						["Mesh"] = "GriffinEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Puffin",
						["Mesh"] = "PuffinEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Seal",
						["Mesh"] = "SealEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Albatross",
						["Mesh"] = "AlbatrossEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Shiba Inu",
						["Mesh"] = "ShibaInuEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Chow Chow",
						["Mesh"] = "ChowChowEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Akita",
						["Mesh"] = "AkitaEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Polar Bear",
						["Mesh"] = "PolarBearEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Yak",
						["Mesh"] = "YakEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Mammoth",
						["Mesh"] = "MammothEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Wyvern",
						["Mesh"] = "WYVERNEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Quokka",
						["Mesh"] = "QuokkaEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Emu",
						["Mesh"] = "EmuEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Kookaburra",
						["Mesh"] = "KookaburraEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Dingo",
						["Mesh"] = "DingoEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Koala",
						["Mesh"] = "KoalaEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Kangaroo",
						["Mesh"] = "KangarooEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Platypus",
						["Mesh"] = "PlatypusEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Cassowary",
						["Mesh"] = "CassowaryEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Saltwater Crocodile",
						["Mesh"] = "SaltWaterCrocodileEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Bunyip",
						["Mesh"] = "BunyipEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Velociraptor",
						["Mesh"] = "VelicoraptorEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Gallimimus",
						["Mesh"] = "GallimimusEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Microraptor",
						["Mesh"] = "MICRORAPTOREgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Dimetrodon",
						["Mesh"] = "DIMETRODONEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Ankylosaurus",
						["Mesh"] = "AnkylosaurusEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Stegosaurus",
						["Mesh"] = "STEGOSAURUSEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Triceratops",
						["Mesh"] = "TriceratopsEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Spinosaurus",
						["Mesh"] = "SpinosaurusEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "T-Rex",
						["Mesh"] = "TRexEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Fire Phoenix",
						["Mesh"] = "FIREPHOENIXEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Frog",
						["Mesh"] = "FrogEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Toad",
						["Mesh"] = "ToadEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Newt",
						["Mesh"] = "NewtEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Salamander",
						["Mesh"] = "SlamanderEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Snake",
						["Mesh"] = "SnakeEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Crocodile",
						["Mesh"] = "CrocodileEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Green Anaconda",
						["Mesh"] = "GreenAnacondaEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Komodo Dragon",
						["Mesh"] = "KomodoDragonEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Triple Cobra",
						["Mesh"] = "TripleCobgraEgg2",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Hydra",
						["Mesh"] = "HydraEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Toucan",
						["Mesh"] = "ToucanEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Sloth",
						["Mesh"] = "SlothEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Lemur",
						["Mesh"] = "LemurEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Chameleon",
						["Mesh"] = "ChameleonEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Gecko",
						["Mesh"] = "GeckoEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Binturong",
						["Mesh"] = "BinturongEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Okapi",
						["Mesh"] = "OkapiEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Tiger",
						["Mesh"] = "TigerEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Gorilla",
						["Mesh"] = "GorillaEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Kitsune",
						["Mesh"] = "KitsuneEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Axolotl",
						["Mesh"] = "AxolotlEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Aardvark",
						["Mesh"] = "AardvarkEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Anteater",
						["Mesh"] = "AnteaterEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Armadillo",
						["Mesh"] = "ArmadilloEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Tapir",
						["Mesh"] = "Tapir02Egg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Fossa",
						["Mesh"] = "FossaEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Lunar Moth",
						["Mesh"] = "PREHISTORIC_MOTHEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Shoebill",
						["Mesh"] = "ShoebillEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Chupacabra",
						["Mesh"] = "ChupacabraEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Mothman",
						["Mesh"] = "MOTHMANEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Flamingo",
						["Mesh"] = "FlamingoEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Peacock",
						["Mesh"] = "PeacockEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Secretary Bird",
						["Mesh"] = "_Secretary_BirdEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Archaeopteryx",
						["Mesh"] = "ARCHAEOPTERYXEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Yi Qi",
						["Mesh"] = "YI_QIEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Argentavis",
						["Mesh"] = "ARGENTAVISEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Caladrius",
						["Mesh"] = "CALADRIUSEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Qilin",
						["Mesh"] = "QILINEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Pegasus",
						["Mesh"] = "PegasusEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Simurgh",
						["Mesh"] = "SIMURGHEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Pterodactyl",
						["Mesh"] = "PTERODACTYLEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Pteranodon",
						["Mesh"] = "PTERANODONEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Prehistoric Dragonfly",
						["Mesh"] = "PREHISTORIC_DRAGONFLYEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Azhdarchid",
						["Mesh"] = "AZHDARCHIDEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Quetzalcoatlus",
						["Mesh"] = "QUETZALCOATLUSEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Stymphalian Bird",
						["Mesh"] = "STYMPHALIANBIRDEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Garuda",
						["Mesh"] = "GARUDAEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Roc",
						["Mesh"] = "ROCEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Raiju",
						["Mesh"] = "RaijuEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Thunderbird",
						["Mesh"] = "THUNDERBIRDEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Ladybug",
						["Mesh"] = "LadybugEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Caterpillar",
						["Mesh"] = "CaterpillarEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Snail",
						["Mesh"] = "SnailEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Beetle",
						["Mesh"] = "BeetleEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Millipede",
						["Mesh"] = "MillipedeEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Centipede",
						["Mesh"] = "CentipedeEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Praying Mantis",
						["Mesh"] = "PrayingMantisEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Prehistoric Moth",
						["Mesh"] = "PrehistoricMothEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Lindworm",
						["Mesh"] = "LindwormEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Cockatrice",
						["Mesh"] = "COCKATRICEEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Hamster",
						["Mesh"] = "HamsterEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Cat",
						["Mesh"] = "CatEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Goldfish",
						["Mesh"] = "GoldfishEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Corgi",
						["Mesh"] = "CorgiEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Maltese",
						["Mesh"] = "MalteseEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Bichon Frise",
						["Mesh"] = "BichonFriseEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Papillon",
						["Mesh"] = "PapillonEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Cavalier King Charles",
						["Mesh"] = "CavalierKingCharlesSpanielEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Golden Retriever",
						["Mesh"] = "GoldenRetriverEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Unicorn",
						["Mesh"] = "UnicornEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Bat",
						["Mesh"] = "BatEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Lizard",
						["Mesh"] = "LizardEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Iguana",
						["Mesh"] = "IguanaEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Giant Isopod",
						["Mesh"] = "GiantIsopodEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Hippo",
						["Mesh"] = "HippopotamusEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Gargoyle Bat",
						["Mesh"] = "GARGOYLE_BATEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "White Rhino",
						["Mesh"] = "WhiteRhinocerosEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Minotaur",
						["Mesh"] = "MINOTAUREgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Manticore",
						["Mesh"] = "ManticoreEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Classic Dragon",
						["Mesh"] = "ClassicDragonEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Crab",
						["Mesh"] = "CrabEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Parrot",
						["Mesh"] = "ParrotEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Turtle",
						["Mesh"] = "TurtleEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Sea Turtle",
						["Mesh"] = "SeaTurtleEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Cuttlefish",
						["Mesh"] = "CuttlefishEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Swordfish",
						["Mesh"] = "SwordfishEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Nautilus",
						["Mesh"] = "NautilusEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Shark",
						["Mesh"] = "SharkEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Whale",
						["Mesh"] = "WhaleEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Kraken",
						["Mesh"] = "KRAKENEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Jellyfish",
						["Mesh"] = "JellyfishEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Blobfish",
						["Mesh"] = "BlobfishEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Leafy Sea Dragon",
						["Mesh"] = "LeafySeaDragonEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Anglerfish",
						["Mesh"] = "AnglerfishEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Fangtooth",
						["Mesh"] = "FangtoothFishEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Dumbo Octopus",
						["Mesh"] = "DumboOctopusEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Mantis Shrimp",
						["Mesh"] = "MantiShrimpEgg5",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Giant Squid",
						["Mesh"] = "GiantSquidEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Megalodon",
						["Mesh"] = "MEGALODONEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Leviathan",
						["Mesh"] = "LEVIATHANEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Glacier Bear",
						["Mesh"] = "PolarBearEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Winged Imp",
						["Mesh"] = "WINGED_IMPEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Kappa",
						["Mesh"] = "KappaEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Amphiptere",
						["Mesh"] = "AmphiptereEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Woolly Mammoth",
						["Mesh"] = "WoollyMammothEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Saber-Tooth Tiger",
						["Mesh"] = "SaborToothTigerEgg",
						["Pack"] = "Bundle"
					},
					{
						["Name"] = "Dullahan Horse",
						["Mesh"] = "DullahanHorseEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Cerberus",
						["Mesh"] = "CERBERUSEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Chimera",
						["Mesh"] = "CHIMERAEgg",
						["Pack"] = "Bundle"
					}
				},
				{
					{
						["Name"] = "Fenrir",
						["Mesh"] = "FenrirEgg",
						["Pack"] = "Bundle"
					}
				}
			},
			{
				{
					{
						["Name"] = "Penguin",
						["Mesh"] = "PenguinEgg",
						["Pack"] = "Christmas"
					},
					{
						["Name"] = "Snow Hare",
						["Mesh"] = "SnowHareEgg",
						["Pack"] = "Christmas"
					},
					{
						["Name"] = "Baby Penguin",
						["Mesh"] = "BabyPenguinEgg",
						["Pack"] = "Christmas"
					}
				},
				{
					{
						["Name"] = "Gingerbread Man",
						["Mesh"] = "GingerbreadManEgg",
						["Pack"] = "Christmas"
					},
					{
						["Name"] = "Elf",
						["Mesh"] = "ElfEgg",
						["Pack"] = "Christmas"
					}
				},
				{
					{
						["Name"] = "Snowman",
						["Mesh"] = "SnowmanEgg",
						["Pack"] = "Christmas"
					},
					{
						["Name"] = "Nutcracker",
						["Mesh"] = "NutcrackerEgg",
						["Pack"] = "Christmas"
					}
				},
				{
					{
						["Name"] = "Rudolph",
						["Mesh"] = "RudolphReindeerEgg",
						["Pack"] = "Christmas"
					}
				},
				{
					{
						["Name"] = "Santa\'s Polar Bear",
						["Mesh"] = "SantasPolarBearEgg",
						["Pack"] = "Christmas"
					}
				},
				{
					{
						["Name"] = "Ice Dragon",
						["Mesh"] = "ChristmasDragonEgg",
						["Pack"] = "Christmas"
					}
				}
			},
			{
				{
					{
						["Name"] = "Coal Kitten",
						["Mesh"] = "KW_CoalKittenEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Jingle Goat",
						["Mesh"] = "KW_JingleGoatEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Tinsel Fox",
						["Mesh"] = "KW_TinselFoxEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Present Pup",
						["Mesh"] = "KW_PresentPupEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Frost Ram",
						["Mesh"] = "KW_FrostRamEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Coal Bear",
						["Mesh"] = "KW_CoalBearEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Krampus Wolf",
						["Mesh"] = "KW_KrampusWolfEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Krampus Yak",
						["Mesh"] = "KW_KrampusYakEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Krampus Dragon",
						["Mesh"] = "KW_KrampusDragonEgg",
						["Pack"] = "Pack5"
					}
				}
			},
			{
				{
					{
						["Name"] = "Cocoa Hop",
						["Mesh"] = "TW_CocoaHopEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Parcel Pip",
						["Mesh"] = "TW_ParcelPipEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Rocket Lotl",
						["Mesh"] = "TW_RocketLotlEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Wrap Trap",
						["Mesh"] = "TW_WrapTrapEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Globe Turtle",
						["Mesh"] = "TW_GlobeTurtleEgg",
						["Pack"] = "Pack5"
					},
					{
						["Name"] = "Tick Towl",
						["Mesh"] = "TW_TickTowlEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Rex Press",
						["Mesh"] = "TW_RexPressEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Midnight Nine",
						["Mesh"] = "TW_MidnightNineEgg",
						["Pack"] = "Pack5"
					}
				},
				{
					{
						["Name"] = "Crown Trap",
						["Mesh"] = "TW_CrownTrapEgg",
						["Pack"] = "Pack5"
					}
				}
			}
		},
		["v21"] = {
			{
				["Id"] = "Harvest",
				["Name"] = "Harvest Egg",
				["Kind"] = "Legacy",
				["VariantSet"] = "Standard",
				["Chances"] = {
					60,
					24,
					10,
					4,
					1.5,
					0.5
				},
				["Animals"] = {
					{
						{
							["Name"] = "Autumn Robin",
							["Mesh"] = "RobinEgg",
							["Pack"] = "Christmas"
						},
						{
							["Name"] = "Acorn Squirrel",
							["Mesh"] = "FestiveSquirrelEgg",
							["Pack"] = "Christmas"
						},
						{
							["Name"] = "Fallow Fawn",
							["Mesh"] = "ReinderFawnEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Maple Cardinal",
							["Mesh"] = "CardinalEgg",
							["Pack"] = "Christmas"
						},
						{
							["Name"] = "Russet Fox",
							["Mesh"] = "FestiveFoxEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Toadstool Golem",
							["Mesh"] = "MossGolem",
							["Pack"] = "Monster"
						},
						{
							["Name"] = "Bonfire Salamander",
							["Mesh"] = "PyroSalamander",
							["Pack"] = "Monster"
						}
					},
					{
						{
							["Name"] = "Oakheart Ent",
							["Mesh"] = "VineEnt",
							["Pack"] = "Monster"
						}
					},
					{
						{
							["Name"] = "Harvest Moon Stag",
							["Mesh"] = "RadiantStag",
							["Pack"] = "Monster"
						}
					},
					{
						{
							["Name"] = "Harvest Phoenix",
							["Mesh"] = "SolarPhoenix",
							["Pack"] = "Monster"
						}
					}
				}
			},
			{
				["Id"] = "Christmas",
				["Name"] = "Christmas Egg",
				["Kind"] = "Limited",
				["VariantSet"] = "Standard",
				["Chances"] = {
					41,
					27,
					17,
					10,
					4,
					1
				},
				["Animals"] = {
					{
						{
							["Name"] = "Candy Cane Creature",
							["Mesh"] = "CandyCaneEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Wreath Creature",
							["Mesh"] = "LivingWreathCreatureEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Christmas Tree Spirit",
							["Mesh"] = "ChristmasTreeSpiritEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Christmas Unicorn",
							["Mesh"] = "ChristmasUnicornEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Sleigh Reindeer",
							["Mesh"] = "MagicalSleighReindeerEgg",
							["Pack"] = "Christmas"
						}
					},
					{
						{
							["Name"] = "Gingerbread Dragon",
							["Mesh"] = "GingerbreadDragonEgg",
							["Pack"] = "Christmas"
						}
					}
				}
			},
			{
				["Id"] = "Krampus",
				["Name"] = "Krampus Egg",
				["Kind"] = "Event",
				["VariantSet"] = "Standard",
				["Chances"] = {
					0,
					0,
					0,
					0,
					50,
					50
				},
				["Animals"] = {
					{},
					{},
					{},
					{},
					{
						{
							["Name"] = "Imp King",
							["Mesh"] = "ImpKingEgg",
							["Pack"] = "Monster"
						}
					},
					{
						{
							["Name"] = "Krampus",
							["Mesh"] = "KrampusEgg",
							["Pack"] = "Monster"
						}
					}
				}
			},
			{
				["Id"] = "Titan",
				["Name"] = "Titan Egg",
				["Kind"] = "Premium",
				["VariantSet"] = "Standard",
				["Chances"] = {
					0,
					0,
					70,
					22,
					7,
					1
				},
				["Animals"] = {
					{},
					{},
					{
						{
							["Name"] = "Giant Giraffe",
							["Mesh"] = "GiraffeEgg",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Goblin Shark",
							["Mesh"] = "GoblinSharkEgg",
							["Pack"] = "Bundle"
						}
					},
					{
						{
							["Name"] = "Great White Shark",
							["Mesh"] = "GreatWhiteSharkEgg",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Plesiosaur",
							["Mesh"] = "PLESIOSAUREgg",
							["Pack"] = "Bundle"
						}
					},
					{
						{
							["Name"] = "Mosasaurus",
							["Mesh"] = "MosasaurusEgg",
							["Pack"] = "Bundle"
						},
						{
							["Name"] = "Brachiosaurus",
							["Mesh"] = "BrachiosaurusEgg",
							["Pack"] = "Bundle"
						}
					},
					{
						{
							["Name"] = "Blue Whale",
							["Mesh"] = "BlueWhaleEgg",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Elder Kraken",
							["Mesh"] = "Kraken",
							["Pack"] = "Pack5"
						}
					}
				}
			},
			{
				["Id"] = "PetShop",
				["Name"] = "Pet Shop Egg",
				["Kind"] = "Premium",
				["VariantSet"] = "Standard",
				["Chances"] = {
					0,
					55,
					28,
					12,
					4,
					1
				},
				["Animals"] = {
					{},
					{
						{
							["Name"] = "Boston Terrier",
							["Mesh"] = "BostonTerrierEgg",
							["Pack"] = "Bundle"
						},
						{
							["Name"] = "English Bulldog",
							["Mesh"] = "EnglishBulldogEgg",
							["Pack"] = "Bundle"
						}
					},
					{
						{
							["Name"] = "Australian Cattle Dog",
							["Mesh"] = "AustralianCattleDogEgg",
							["Pack"] = "Bundle"
						},
						{
							["Name"] = "Tortoise",
							["Mesh"] = "TortoiseEgg",
							["Pack"] = "Pack5"
						}
					},
					{
						{
							["Name"] = "Great Dane",
							["Mesh"] = "GreatDaneEgg",
							["Pack"] = "Bundle"
						},
						{
							["Name"] = "Cobra",
							["Mesh"] = "CobraEgg",
							["Pack"] = "Pack5"
						}
					},
					{
						{
							["Name"] = "Caracal",
							["Mesh"] = "CaracalEgg",
							["Pack"] = "Bundle"
						}
					},
					{
						{
							["Name"] = "Serval",
							["Mesh"] = "ServalEgg",
							["Pack"] = "Bundle"
						}
					}
				}
			},
			{
				["Id"] = "Halloween",
				["Name"] = "Halloween Egg",
				["Kind"] = "Event",
				["VariantSet"] = "Halloween",
				["Chances"] = {
					60,
					24,
					10,
					4,
					1.5,
					0.5
				},
				["Animals"] = {
					{
						{
							["Name"] = "Night Bat",
							["Mesh"] = "BatEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Spider",
							["Mesh"] = "SpiderEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Black Cat",
							["Mesh"] = "BlackCatEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Zombie Crow",
							["Mesh"] = "ZombieCrowEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Living Pumpkin",
							["Mesh"] = "LivingPumpkinEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Doll",
							["Mesh"] = "DollEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Skeleton",
							["Mesh"] = "SkeletonEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Zombie",
							["Mesh"] = "ZombieEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Ghost",
							["Mesh"] = "GhostEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Scarecrow",
							["Mesh"] = "ScarecrowEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Mummy",
							["Mesh"] = "MummyEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Cursed Owl",
							["Mesh"] = "CursedOwlEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Haunted Raven",
							["Mesh"] = "RavenHalloweenEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Zombie Dog",
							["Mesh"] = "ZombieDogEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Witch Cat",
							["Mesh"] = "WitchCatEgg",
							["Pack"] = "Halloween"
						}
					},
					{
						{
							["Name"] = "Vampire Bat",
							["Mesh"] = "VampireBatEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Crimson Bat",
							["Mesh"] = "BloodBatEgg",
							["Pack"] = "Halloween",
							["Id"] = "BloodBat"
						},
						{
							["Name"] = "Cursed Raven",
							["Mesh"] = "CursedRavenEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Ghoul",
							["Mesh"] = "GhoulEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Phantom Dog",
							["Mesh"] = "PhantomDogEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Jack O\'Lantern",
							["Mesh"] = "JackOLanternEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Frankenstein",
							["Mesh"] = "FrankensteinEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Witch",
							["Mesh"] = "WitchEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Archer",
							["Mesh"] = "ArcherEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Crypt Keeper",
							["Mesh"] = "CryptKeeperEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Plague Doctor",
							["Mesh"] = "PlagueDoctorEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Gargoyle",
							["Mesh"] = "GargoyleEgg",
							["Pack"] = "Halloween"
						}
					},
					{
						{
							["Name"] = "Werewolf",
							["Mesh"] = "WerewolfEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Vampire",
							["Mesh"] = "VampireEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Poltergeist",
							["Mesh"] = "PoltergeistEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Specter",
							["Mesh"] = "SpecterEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Shadow Wolf",
							["Mesh"] = "ShadowWolfEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Ghost Pirate",
							["Mesh"] = "GhostPirateEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Ghostly Horse",
							["Mesh"] = "GhostlyHorseEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Skeleton Horse",
							["Mesh"] = "SkeletonHorseEgg",
							["Pack"] = "Halloween"
						}
					},
					{
						{
							["Name"] = "Wraith",
							["Mesh"] = "WraithEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Undead Knight",
							["Mesh"] = "UndeadKnightEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Living Tree",
							["Mesh"] = "LivingTreeEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Pumpkin Golem",
							["Mesh"] = "PumpkinGolemEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Hellhound",
							["Mesh"] = "HellhoundEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Night Mare",
							["Mesh"] = "NightMareEgg",
							["Pack"] = "Halloween"
						}
					},
					{
						{
							["Name"] = "Lich",
							["Mesh"] = "LichEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Headless Horseman",
							["Mesh"] = "HeadlessEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Shadow Demon",
							["Mesh"] = "ShadowDemonEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Reaper\'s Steed",
							["Mesh"] = "ReapersSteedEgg",
							["Pack"] = "Halloween"
						}
					},
					{
						{
							["Name"] = "Grim Reaper",
							["Mesh"] = "GrimReaperEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Bone Dragon",
							["Mesh"] = "BoneDragonEgg",
							["Pack"] = "Halloween"
						},
						{
							["Name"] = "Demon",
							["Mesh"] = "DemonEgg",
							["Pack"] = "Halloween"
						}
					}
				}
			},
			{
				["Id"] = "Boss",
				["Name"] = "Boss Animals",
				["Kind"] = "Boss",
				["VariantSet"] = "Standard",
				["Chances"] = {
					0,
					0,
					0,
					0,
					40,
					60
				},
				["Animals"] = {
					{},
					{},
					{},
					{},
					{
						{
							["Name"] = "Demon Panther",
							["Mesh"] = "Boss_DemonPanther",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Anubis",
							["Mesh"] = "Boss_Anubis",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Inferno Behemoth",
							["Mesh"] = "Boss_InfernoBehemoth",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Mecha Shark",
							["Mesh"] = "Boss_MechaShark",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Hellfire Scorpion",
							["Mesh"] = "Boss_HellfireScorpion",
							["Pack"] = "Pack5"
						}
					},
					{
						{
							["Name"] = "Frost Dragon",
							["Mesh"] = "Boss_FrostDragon",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Bone Rex",
							["Mesh"] = "Boss_BoneRex",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Galaxy Dragon",
							["Mesh"] = "Boss_GalaxyDragon",
							["Pack"] = "Pack5"
						},
						{
							["Name"] = "Void Dragon",
							["Mesh"] = "Boss_VoidDragon",
							["Pack"] = "Pack5"
						}
					}
				}
			}
		},
		["v26"] = {
			"Iguana",
			"Tortoise",
			"Cobra",
			"Mosasaurus",
			"HarvestPhoenix",
			"ElderKraken"
		},
		["v160"] = {
			3,
			2,
			2,
			1,
			1,
			1
		}
	}
	GameData.Config["AnimalIconConfig"] = {
		["Icons"] = {
			["Aardvark"] = "rbxassetid://127237894992165",
			["Akita"] = "rbxassetid://79017171792504",
			["Amphiptere"] = "rbxassetid://76445905754289",
			["Anglerfish"] = "rbxassetid://93836674595814",
			["Ankylosaurus"] = "rbxassetid://113415670034119",
			["Anubis"] = "rbxassetid://131445945010668",
			["Archaeopteryx"] = "rbxassetid://106960828081968",
			["Argentavis"] = "rbxassetid://93369454327273",
			["Armadillo"] = "rbxassetid://121949758992475",
			["Axolotl"] = "rbxassetid://88038105018816",
			["Azhdarchid"] = "rbxassetid://77458831120970",
			["BabyPenguin"] = "rbxassetid://107379904969786",
			["Badger"] = "rbxassetid://134320781785816",
			["Bat"] = "rbxassetid://104550134562414",
			["Bear"] = "rbxassetid://77285204609367",
			["Beaver"] = "rbxassetid://76810169846125",
			["Beetle"] = "rbxassetid://131654088917595",
			["BichonFrise"] = "rbxassetid://79843859646767",
			["Binturong"] = "rbxassetid://93616656276627",
			["Bison"] = "rbxassetid://90229281393835",
			["Blobfish"] = "rbxassetid://117274089714832",
			["BoneRex"] = "rbxassetid://76136092407194",
			["Bull"] = "rbxassetid://126218196983491",
			["Bunny"] = "rbxassetid://87036742837947",
			["Bunyip"] = "rbxassetid://92727088763184",
			["Caladrius"] = "rbxassetid://79593497982999",
			["CandyCaneCreature"] = "rbxassetid://109053497595195",
			["Capybara"] = "rbxassetid://133982438943185",
			["Cassowary"] = "rbxassetid://131451562877074",
			["Cat"] = "rbxassetid://113564126828980",
			["Caterpillar"] = "rbxassetid://99834648766897",
			["CavalierKingCharles"] = "rbxassetid://99341675277390",
			["Centipede"] = "rbxassetid://77514171695851",
			["Cerberus"] = "rbxassetid://106583907453872",
			["Chameleon"] = "rbxassetid://70419657574679",
			["Chicken"] = "rbxassetid://88377919605638",
			["Chimera"] = "rbxassetid://125948653535785",
			["ChowChow"] = "rbxassetid://124644863417216",
			["ChristmasTreeSpirit"] = "rbxassetid://97945175500632",
			["ChristmasUnicorn"] = "rbxassetid://113201626870084",
			["Chupacabra"] = "rbxassetid://136333684725083",
			["ClassicDragon"] = "rbxassetid://116521781530964",
			["CoalBear"] = "rbxassetid://87249964935454",
			["CoalKitten"] = "rbxassetid://79039107002339",
			["Cobra"] = "rbxassetid://134679317909850",
			["Cockatrice"] = "rbxassetid://84714529261528",
			["Corgi"] = "rbxassetid://85858999970270",
			["Cow"] = "rbxassetid://120034526615191",
			["Crab"] = "rbxassetid://127702052938305",
			["Crocodile"] = "rbxassetid://88762047311390",
			["Cuttlefish"] = "rbxassetid://100230527099221",
			["DemonPanther"] = "rbxassetid://104093144290629",
			["Dimetrodon"] = "rbxassetid://129828592852295",
			["Dingo"] = "rbxassetid://107952340465348",
			["Dog"] = "rbxassetid://107383292614679",
			["DullahanHorse"] = "rbxassetid://107150790210317",
			["DumboOctopus"] = "rbxassetid://92682362270221",
			["ElderKraken"] = "rbxassetid://119486435034347",
			["Elephant"] = "rbxassetid://131812138686237",
			["Elf"] = "rbxassetid://101260231358083",
			["Emu"] = "rbxassetid://117486305112772",
			["Fangtooth"] = "rbxassetid://70520287311693",
			["FennecFox"] = "rbxassetid://136953444864622",
			["Fenrir"] = "rbxassetid://84066582361393",
			["FirePhoenix"] = "rbxassetid://101993133819103",
			["Flamingo"] = "rbxassetid://100504193446278",
			["Fossa"] = "rbxassetid://82487306666548",
			["Frog"] = "rbxassetid://80435358234050",
			["FrostDragon"] = "rbxassetid://137737774115004",
			["FrostRam"] = "rbxassetid://103469147929894",
			["GalaxyDragon"] = "rbxassetid://96323450723031",
			["Gallimimus"] = "rbxassetid://136274998185582",
			["GargoyleBat"] = "rbxassetid://109467687085996",
			["Garuda"] = "rbxassetid://119283352260276",
			["Gecko"] = "rbxassetid://124943886049551",
			["GiantIsopod"] = "rbxassetid://90521796190588",
			["GiantSquid"] = "rbxassetid://94171229023848",
			["GingerbreadDragon"] = "rbxassetid://116224051448555",
			["GingerbreadMan"] = "rbxassetid://93797155912143",
			["Giraffe"] = "rbxassetid://124270465474628",
			["GlacierBear"] = "rbxassetid://80195107690573",
			["Goat"] = "rbxassetid://118096231964742",
			["GoldenRetriever"] = "rbxassetid://121522950813501",
			["Gorilla"] = "rbxassetid://74844197943058",
			["GreenAnaconda"] = "rbxassetid://113084744027579",
			["GreenDragon"] = "rbxassetid://79578594375042",
			["Griffin"] = "rbxassetid://137240468106157",
			["GuineaPig"] = "rbxassetid://133860294823575",
			["Hamster"] = "rbxassetid://73463087237338",
			["HarvestPhoenix"] = "rbxassetid://114494208638315",
			["Hedgehog"] = "rbxassetid://131376870743463",
			["HellfireScorpion"] = "rbxassetid://122988413446190",
			["Hippo"] = "rbxassetid://133340682928647",
			["HoneyBadger"] = "rbxassetid://103539677139928",
			["Horse"] = "rbxassetid://74229568706710",
			["Hydra"] = "rbxassetid://71172211455121",
			["Hyena"] = "rbxassetid://134469531513847",
			["IceDragon"] = "rbxassetid://84315114406641",
			["Iguana"] = "rbxassetid://74385983863922",
			["ImpKing"] = "rbxassetid://138990849692546",
			["InfernoBehemoth"] = "rbxassetid://120808651562846",
			["Jackal"] = "rbxassetid://87314797752861",
			["Jackalope"] = "rbxassetid://114303398494364",
			["Jellyfish"] = "rbxassetid://121912254758279",
			["JingleGoat"] = "rbxassetid://130546470612431",
			["Kangaroo"] = "rbxassetid://92771885690927",
			["Kitsune"] = "rbxassetid://129010284731582",
			["Koala"] = "rbxassetid://123806095527641",
			["KomodoDragon"] = "rbxassetid://75045264334201",
			["Kraken"] = "rbxassetid://116397056658363",
			["Krampus"] = "rbxassetid://72355329025965",
			["KrampusDragon"] = "rbxassetid://125818938616436",
			["KrampusWolf"] = "rbxassetid://98994463342087",
			["KrampusYak"] = "rbxassetid://72072396792039",
			["Ladybug"] = "rbxassetid://129737285529305",
			["Leviathan"] = "rbxassetid://111923501861795",
			["Lindworm"] = "rbxassetid://132225741137991",
			["Lion"] = "rbxassetid://88715008367341",
			["Lizard"] = "rbxassetid://100980848947926",
			["Llama"] = "rbxassetid://124367404961512",
			["LunarMoth"] = "rbxassetid://117085013153274",
			["Maltese"] = "rbxassetid://121164403415564",
			["Mammoth"] = "rbxassetid://77371228277239",
			["Manticore"] = "rbxassetid://100826712133354",
			["MantisShrimp"] = "rbxassetid://107632102558581",
			["MechaShark"] = "rbxassetid://93943262098962",
			["Meerkat"] = "rbxassetid://77697588465896",
			["Megalodon"] = "rbxassetid://95803010270622",
			["Millipede"] = "rbxassetid://73280885626578",
			["Minotaur"] = "rbxassetid://137518874699655",
			["Moose"] = "rbxassetid://133366561731617",
			["Mosasaurus"] = "rbxassetid://75836343023626",
			["Mothman"] = "rbxassetid://105817517631589",
			["Nautilus"] = "rbxassetid://115297090632350",
			["Nutcracker"] = "rbxassetid://128549049263386",
			["Okapi"] = "rbxassetid://106942744686540",
			["Otter"] = "rbxassetid://128145106276929",
			["Owl"] = "rbxassetid://104586924940403",
			["Papillon"] = "rbxassetid://104903967384465",
			["Parrot"] = "rbxassetid://125497909627468",
			["Peacock"] = "rbxassetid://132003084138222",
			["Pegasus"] = "rbxassetid://140030313448734",
			["Penguin"] = "rbxassetid://79246353921278",
			["Pigeon"] = "rbxassetid://138716859534540",
			["Platypus"] = "rbxassetid://82242699019536",
			["PolarBear"] = "rbxassetid://76478840383546",
			["Pony"] = "rbxassetid://72409039476021",
			["Porcupine"] = "rbxassetid://80201074777929",
			["PrayingMantis"] = "rbxassetid://101710033819264",
			["PrehistoricMoth"] = "rbxassetid://81396427305138",
			["PresentPup"] = "rbxassetid://131765149467096",
			["Pteranodon"] = "rbxassetid://75228210772080",
			["Pterodactyl"] = "rbxassetid://120243673243969",
			["Puffin"] = "rbxassetid://115946401122391",
			["Qilin"] = "rbxassetid://108270384090949",
			["Quetzalcoatlus"] = "rbxassetid://95362470038862",
			["Quokka"] = "rbxassetid://137948019798763",
			["Raiju"] = "rbxassetid://92330323931065",
			["RedPanda"] = "rbxassetid://107865031885343",
			["Roc"] = "rbxassetid://137952999916715",
			["Rudolph"] = "rbxassetid://110131401709346",
			["SaberToothTiger"] = "rbxassetid://110376663243268",
			["Salamander"] = "rbxassetid://134584777446972",
			["SaltwaterCrocodile"] = "rbxassetid://125662818687399",
			["SantasPolarBear"] = "rbxassetid://74344599942207",
			["Seal"] = "rbxassetid://123310189416350",
			["SeaTurtle"] = "rbxassetid://98136595800519",
			["Shark"] = "rbxassetid://103067746405782",
			["ShibaInu"] = "rbxassetid://115136087412622",
			["Shoebill"] = "rbxassetid://125884836778696",
			["Simurgh"] = "rbxassetid://95467103232015",
			["SleighReindeer"] = "rbxassetid://83172927813319",
			["Sloth"] = "rbxassetid://93321727946700",
			["Snake"] = "rbxassetid://84335698575898",
			["SnowHare"] = "rbxassetid://80055045983412",
			["Snowman"] = "rbxassetid://124661532941833",
			["Sphinx"] = "rbxassetid://134696737785956",
			["Spinosaurus"] = "rbxassetid://97373230865233",
			["Stegosaurus"] = "rbxassetid://97474789995110",
			["StymphalianBird"] = "rbxassetid://87354434818831",
			["Swordfish"] = "rbxassetid://83193575199706",
			["Tapir"] = "rbxassetid://117536039356058",
			["Thunderbird"] = "rbxassetid://114554212201542",
			["Tiger"] = "rbxassetid://91662550329279",
			["TinselFox"] = "rbxassetid://117395841107156",
			["Toad"] = "rbxassetid://136321815935130",
			["Tortoise"] = "rbxassetid://80767448979449",
			["Toucan"] = "rbxassetid://110310706205378",
			["TRex"] = "rbxassetid://80760372074915",
			["Triceratops"] = "rbxassetid://140678592002989",
			["TripleCobra"] = "rbxassetid://126993008545629",
			["Unicorn"] = "rbxassetid://98013908349317",
			["Velociraptor"] = "rbxassetid://117237214591141",
			["VoidDragon"] = "rbxassetid://77903831909996",
			["Whale"] = "rbxassetid://121973346896418",
			["WhiteRhino"] = "rbxassetid://133753394286231",
			["WingedImp"] = "rbxassetid://116295636541523",
			["Wolf"] = "rbxassetid://72066453858926",
			["WoollyMammoth"] = "rbxassetid://81690157515491",
			["WreathCreature"] = "rbxassetid://105214817639348",
			["Wyvern"] = "rbxassetid://85473273931273",
			["Yak"] = "rbxassetid://133562559990835",
			["YiQi"] = "rbxassetid://99494367713080",
			["Zebra"] = "rbxassetid://116323531557443"
		}
	}
	GameData.Config["AntiAfkConfig"] = {
		["WarnAt"] = 1050,
		["IdleWarnAt"] = 1050,
		["TestAttribute"] = "AfkIdleTest",
		["Countdown"] = 20,
		["ResumeWindow"] = 300,
		["MinTraining"] = 20,
		["Cooldown"] = 60,
		["Text"] = {
			["Back"] = "WELCOME BACK! AFK protection kept you in the game",
			["Training"] = {
				["Title"] = "AFK PROTECTION",
				["Sub"] = "Rejoining to keep you training - press any key to stay",
				["Screen"] = "STILL TRAINING...",
				["ScreenSub"] = "AFK protection: back on your training dummy in a moment!"
			},
			["Idle"] = {
				["Title"] = "AFK PROTECTION",
				["Sub"] = "Rejoining so you don\'t get kicked - press any key to stay",
				["Screen"] = "STILL HERE...",
				["ScreenSub"] = "AFK protection: rejoining so you stay in the game!"
			}
		}
	}
	GameData.Config["BackpackLookConfig"] = {
		["Width"] = 840,
		["Height"] = 352,
		["Z"] = 3,
		["ScreenWidth"] = 0.6,
		["ScreenHeight"] = 0.5,
		["CompactBelow"] = 520,
		["CompactWidth"] = 0.76,
		["CompactHeight"] = 0.64,
		["MaxScale"] = 1,
		["Title"] = "Backpack",
		["Header"] = {
			["Icon"] = "rbxassetid://132518609730889",
			["IconSize"] = 84,
			["IconX"] = 54,
			["TitleLeft"] = 102,
			["TitleWidth"] = 250,
			["Colors"] = {
				Color3.fromRGB(255, 196, 88)
			},
			["Count"] = {
				["Width"] = 168,
				["Height"] = 46,
				["Gap"] = 12,
				["TextSize"] = 26,
				["Icon"] = "rbxassetid://111213487840671"
			},
			["Search"] = {
				["Width"] = 220,
				["Height"] = 46,
				["Gap"] = 12,
				["TextSize"] = 24,
				["Placeholder"] = "Search...",
				["Fill"] = Color3.fromRGB(14, 16, 24)
			}
		},
		["Tabs"] = {
			["X"] = 18,
			["Top"] = 96,
			["Width"] = 128,
			["Height"] = 112,
			["Gap"] = 10,
			["IconSize"] = 58,
			["TextSize"] = 24,
			["On"] = {
				Color3.fromRGB(255, 236, 124)
			},
			["Off"] = {
				Color3.fromRGB(84, 92, 124)
			},
			["List"] = {
				{
					["Key"] = "Animals",
					["Text"] = "Animals",
					["Icon"] = "rbxassetid://111213487840671"
				},
				{
					["Key"] = "Gear",
					["Text"] = "Gear",
					["Icon"] = "rbxassetid://72083466722252"
				}
			}
		},
		["Grid"] = {
			["X"] = 160,
			["Top"] = 90,
			["Bottom"] = 10,
			["Right"] = 12,
			["Columns"] = 6,
			["Gap"] = 10,
			["PadTop"] = 6,
			["PadBottom"] = 8,
			["PadLeft"] = 4,
			["ScrollBar"] = 8,
			["ScrollColor"] = Color3.fromRGB(156, 172, 200)
		},
		["Cell"] = {
			["Width"] = 100,
			["Height"] = 112,
			["Image"] = 70,
			["ImageY"] = 6,
			["NameY"] = 74,
			["NameHeight"] = 20,
			["NameSize"] = 20,
			["IncomeY"] = 93,
			["IncomeHeight"] = 15,
			["IncomeSize"] = 15,
			["Slot"] = 26,
			["SlotSize"] = 18,
			["Ring"] = 4,
			["Lighten"] = 0.35,
			["Darken"] = 0.35
		},
		["Empty"] = {
			["Animals"] = "No animals yet - strike one in the field!",
			["Search"] = "No animals match your search",
			["Gear"] = "No gear yet",
			["TextSize"] = 28,
			["Color"] = Color3.fromRGB(214, 220, 238)
		},
		["Motion"] = {
			["From"] = 0.72,
			["Step"] = 0.025,
			["Delay"] = 0.05,
			["MaxCells"] = 12,
			["Info"] = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		}
	}
	GameData.Config["BadgeConfig"] = {
		["List"] = {
			{
				["Key"] = "Welcome",
				["Id"] = 4235026471127483,
				["Name"] = "Welcome, Assassin!"
			},
			{
				["Key"] = "FirstCatch",
				["Id"] = 4435100581397108,
				["Name"] = "First Strike"
			},
			{
				["Key"] = "SnowCatch",
				["Id"] = 3971606696084857,
				["Name"] = "Snow Day Catch"
			},
			{
				["Key"] = "Rare",
				["Id"] = 4492776264121695,
				["Name"] = "Rare Find"
			},
			{
				["Key"] = "Legendary",
				["Id"] = 3817103834321769,
				["Name"] = "Legendary Hunter"
			},
			{
				["Key"] = "Mystery",
				["Id"] = 2058395736293790,
				["Name"] = "Into the Unknown"
			},
			{
				["Key"] = "Colossal",
				["Id"] = 1005496669116044,
				["Name"] = "Colossal Catch"
			},
			{
				["Key"] = "Rainbow",
				["Id"] = 2847064587392106,
				["Name"] = "Rainbow Hunter"
			},
			{
				["Key"] = "Bounty",
				["Id"] = 4238310262164539,
				["Name"] = "Bounty Hunter"
			},
			{
				["Key"] = "Stage5",
				["Id"] = 3582669302774878,
				["Name"] = "Frostpeak Explorer"
			},
			{
				["Key"] = "SwordUpgrade",
				["Id"] = 1429251575113031,
				["Name"] = "Sharper Steel"
			},
			{
				["Key"] = "Train1000",
				["Id"] = 4368122417571509,
				["Name"] = "Dummy Destroyer"
			},
			{
				["Key"] = "Stage10",
				["Id"] = 2673412666367404,
				["Name"] = "Moonwalker"
			},
			{
				["Key"] = "Stage18",
				["Id"] = 3930681989187493,
				["Name"] = "Aurora Legend"
			},
			{
				["Key"] = "BestSword",
				["Id"] = 3734851145566813,
				["Name"] = "Ignarok\'s Chosen"
			},
			{
				["Key"] = "KrampusSlayer",
				["Id"] = 222320614714369,
				["Name"] = "Krampus Slayer"
			}
		},
		["ByKey"] = {},
		["TierRank"] = {
			["Common"] = 1,
			["Uncommon"] = 2,
			["Rare"] = 3,
			["Epic"] = 4,
			["Legendary"] = 5,
			["Mythic"] = 6,
			["Secret"] = 7,
			["Ancient"] = 8,
			["Divine"] = 9,
			["Ethereal"] = 10,
			["Cosmic"] = 11,
			["Eternal"] = 12,
			["Mystery"] = 13
		},
		["RareRank"] = 3,
		["LegendaryRank"] = 5,
		["ColossalSize"] = "COLOSSAL",
		["RainbowMutation"] = "Rainbow",
		["SnowWeather"] = "ChristmasSnow",
		["Stages"] = {
			["Stage5"] = 5,
			["Stage10"] = 10,
			["Stage18"] = 18
		},
		["TrainHits"] = 1000,
		["StarterSword"] = 1,
		["Retries"] = 3,
		["RetryDelay"] = 2,
		["Spacing"] = 0.25,
		["FailCooldown"] = 300
	}
	GameData.Config["BoostHudConfig"] = {
		["Row"] = {
			["Height"] = 56,
			["Icon"] = 56,
			["Text"] = 40,
			["Stroke"] = 3,
			["Rotation"] = 15,
			["Gap"] = 6,
			["Order"] = -100
		},
		["Looks"] = {
			["Training"] = {
				Color3.fromRGB(255, 205, 195),
				Color3.fromRGB(255, 60, 45),
				Color3.fromRGB(165, 10, 10),
				Color3.fromRGB(255, 125, 105),
				["Stroke"] = Color3.fromRGB(60, 0, 0),
				["Shine"] = 1.6
			},
			["Money"] = {
				Color3.fromRGB(225, 255, 195),
				Color3.fromRGB(85, 225, 60),
				Color3.fromRGB(20, 140, 30),
				Color3.fromRGB(160, 255, 115),
				["Stroke"] = Color3.fromRGB(0, 45, 10),
				["Shine"] = 1.6
			},
			["Luck"] = {
				Color3.fromRGB(215, 255, 240),
				Color3.fromRGB(60, 230, 160),
				Color3.fromRGB(0, 135, 95),
				Color3.fromRGB(150, 255, 210),
				["Stroke"] = Color3.fromRGB(0, 45, 30),
				["Shine"] = 1.6
			},
			["Mutation"] = {
				Color3.fromRGB(255, 250, 190),
				Color3.fromRGB(255, 205, 40),
				Color3.fromRGB(205, 120, 0),
				Color3.fromRGB(255, 228, 90),
				["Stroke"] = Color3.fromRGB(80, 40, 0),
				["Shine"] = 1.3
			}
		},
		["Kinds"] = {
			["Range"] = {
				["Word"] = "RANGE",
				["Icon"] = "rbxassetid://133290519559416",
				["Desc"] = "Range from every training hit"
			},
			["Cash"] = {
				["Word"] = "CASH",
				["Icon"] = "rbxassetid://73218692593283",
				["Desc"] = "money from all your animals"
			},
			["Luck"] = {
				["Word"] = "LUCK",
				["Icon"] = "rbxassetid://116012600709423",
				["Desc"] = "luck on every animal you strike"
			},
			["Mutation"] = {
				["Word"] = "MUTATION",
				["Icon"] = "rbxassetid://81540707630073",
				["Desc"] = "mutation chance on your catches"
			}
		},
		["Order"] = {
			["Range"] = 1,
			["Cash"] = 2,
			["Luck"] = 3,
			["Mutation"] = 4
		},
		["Sources"] = {
			["Bounty"] = {
				["Title"] = "BOUNTY REWARD"
			},
			["FreeGift"] = {
				["Title"] = "FREE GIFT"
			},
			["Code"] = {
				["Title"] = "CODE REWARD"
			},
			["Potion"] = {
				["Title"] = "POTION"
			},
			["Dev"] = {
				["Title"] = "ADMIN BOOST"
			},
			["EventRsvp"] = {
				["Title"] = "EVENT REWARD"
			},
			["Event:KrampusOpening"] = {
				["Title"] = "KRAMPUS KEEP"
			},
			["Plus"] = {
				["Title"] = "ROBLOX PLUS"
			}
		},
		["EventPrefix"] = "Event:",
		["EventTitle"] = "EVENT BOOST",
		["Fallback"] = "BOOST",
		["ShowPermanent"] = true
	}
	GameData.Config["BountyLookConfig"] = {
		["Width"] = 960,
		["Height"] = 744,
		["Margin"] = 40,
		["ExtraHeight"] = 80,
		["Z"] = 2,
		["Pad"] = 24,
		["Position"] = UDim2.fromScale(0.5, 0.5),
		["CompactBelow"] = 520,
		["CompactMargin"] = 14,
		["Header"] = {
			["Icon"] = 80,
			["IconX"] = 54,
			["TitleLeft"] = 102,
			["TitleWidth"] = 440,
			["Colors"] = {
				Color3.fromRGB(255, 178, 66)
			},
			["Timer"] = {
				["Width"] = 300,
				["Height"] = 46,
				["Gap"] = 12,
				["TextSize"] = 26
			}
		},
		["Hunter"] = {
			["Top"] = 96,
			["Height"] = 84,
			["Gap"] = 18,
			["BubbleCorner"] = 16,
			["Shine"] = 0.93,
			["TextSize"] = 30,
			["TextInset"] = 24,
			["Tail"] = 24,
			["Colors"] = {
				Color3.fromRGB(255, 196, 96)
			},
			["Bubble"] = Color3.fromRGB(27, 29, 40),
			["Skip"] = {
				["Width"] = 204,
				["Height"] = 56,
				["Inset"] = 14,
				["TextSize"] = 30,
				["Colors"] = {
					Color3.fromRGB(255, 236, 124)
				}
			}
		},
		["Row"] = {
			["Top"] = 194,
			["Height"] = 98,
			["Gap"] = 10,
			["Tile"] = 86,
			["IconInset"] = 1,
			["TileInset"] = 8,
			["TitleX"] = 104,
			["TitleY"] = 8,
			["TitleHeight"] = 42,
			["TitleSize"] = 32,
			["BarY"] = 55,
			["BarHeight"] = 32,
			["BarTextSize"] = 24,
			["BarMin"] = 32,
			["Right"] = 214,
			["RayTransparency"] = 0.55,
			["RaySpeed"] = 22,
			["Colors"] = {
				Color3.fromRGB(60, 66, 96)
			},
			["DoneColors"] = {
				Color3.fromRGB(58, 138, 62)
			},
			["Track"] = Color3.fromRGB(14, 16, 24),
			["Busy"] = {
				Color3.fromRGB(255, 228, 96)
			},
			["Done"] = {
				Color3.fromRGB(176, 255, 124)
			},
			["Reroll"] = {
				["Width"] = 184,
				["Height"] = 52,
				["Drop"] = 6,
				["Inset"] = 14,
				["TextSize"] = 26,
				["BadgeSize"] = 22,
				["BadgeRotation"] = 6,
				["Colors"] = {
					Color3.fromRGB(112, 228, 255)
				},
				["Off"] = {
					Color3.fromRGB(165, 165, 175)
				},
				["Badge"] = Vector2.new(84, 30),
				["BadgeOffset"] = Vector2.new(-8, -22),
				["Free"] = {
					Color3.fromRGB(196, 255, 120)
				},
				["Paid"] = {
					Color3.fromRGB(255, 240, 140)
				}
			},
			["Stamp"] = {
				["Width"] = 184,
				["Height"] = 52,
				["TextSize"] = 28,
				["Colors"] = {
					Color3.fromRGB(176, 255, 124)
				}
			}
		},
		["QuestIcons"] = {
			["Strike"] = "rbxassetid://93962827256183",
			["Kinds"] = "rbxassetid://130624536882755",
			["Size"] = "rbxassetid://115045872937745",
			["BigMutated"] = "rbxassetid://80165630072275",
			["Tier"] = "rbxassetid://127776458169402",
			["Train"] = "rbxassetid://136220421147515",
			["Target"] = "rbxassetid://81065025922730",
			["Gems"] = {
				"rbxassetid://128254325140940",
				"rbxassetid://112418775100242",
				"rbxassetid://134440591801481",
				"rbxassetid://105086419335268",
				"rbxassetid://123284736986471"
			}
		},
		["TargetAnimal"] = {
			["Position"] = UDim2.fromScale(0.46, 0.52),
			["Size"] = UDim2.fromScale(0.62, 0.62)
		},
		["TileColors"] = {
			["Strike"] = {
				Color3.fromRGB(255, 184, 84)
			},
			["Kinds"] = {
				Color3.fromRGB(116, 232, 214)
			},
			["Gem"] = {
				Color3.fromRGB(204, 140, 255)
			},
			["Size"] = {
				Color3.fromRGB(126, 206, 255)
			},
			["BigMutated"] = {
				Color3.fromRGB(126, 206, 255)
			},
			["Tier"] = {
				Color3.fromRGB(255, 140, 210)
			},
			["Train"] = {
				Color3.fromRGB(166, 242, 112)
			},
			["Target"] = {
				Color3.fromRGB(255, 128, 104)
			},
			["Default"] = {
				Color3.fromRGB(255, 198, 92)
			}
		},
		["Heading"] = {
			["Top"] = 520,
			["Height"] = 44,
			["PillWidth"] = 330,
			["PillHeight"] = 42,
			["LineWidth"] = 220,
			["LineInset"] = 26,
			["TextSize"] = 30,
			["Title"] = "Rewards",
			["CountColor"] = "#FFD84A",
			["LineColor"] = Color3.fromRGB(150, 165, 195),
			["Colors"] = {
				Color3.fromRGB(64, 78, 110)
			}
		},
		["Card"] = {
			["Top"] = 578,
			["Height"] = 148,
			["Gap"] = 18,
			["Colors"] = {
				["Money"] = {
					Color3.fromRGB(126, 230, 84)
				},
				["Train"] = {
					Color3.fromRGB(255, 126, 96)
				},
				["Egg"] = {
					Color3.fromRGB(190, 116, 255)
				}
			},
			["Icon"] = 98,
			["IconX"] = 12,
			["IconY"] = 6,
			["RaySize"] = 200,
			["RayTransparency"] = 0.42,
			["SwirlTransparency"] = 0.35,
			["RaySpeed"] = 26,
			["TitleX"] = 118,
			["TitleY"] = 12,
			["TitleHeight"] = 40,
			["TitleSize"] = 34,
			["SubY"] = 54,
			["SubHeight"] = 28,
			["SubSize"] = 21,
			["SubColor"] = Color3.fromRGB(240, 244, 252),
			["ActionY"] = 92,
			["ActionHeight"] = 46,
			["ActionInset"] = 12,
			["ActionSize"] = 28,
			["StatusSize"] = 26,
			["ClaimColors"] = {
				Color3.fromRGB(255, 238, 120)
			},
			["StatusTransparency"] = 0.38,
			["Number"] = 46,
			["NumberOffset"] = Vector2.new(26, 2),
			["NumberColors"] = {
				Color3.fromRGB(255, 240, 130)
			},
			["Dim"] = {
				["Locked"] = 0.42,
				["Claimed"] = 0.5
			},
			["Glow"] = Color3.fromRGB(255, 232, 110),
			["GlowPad"] = 6,
			["Stamp"] = {
				["Width"] = 248,
				["Height"] = 46,
				["Rotation"] = -3,
				["TextSize"] = 28,
				["Colors"] = {
					Color3.fromRGB(176, 255, 124)
				}
			},
			["Mult"] = {
				["Rotation"] = -6,
				["TextSize"] = 26,
				["Size"] = Vector2.new(58, 32),
				["Offset"] = Vector2.new(-52, -44),
				["Colors"] = {
					Color3.fromRGB(255, 244, 150)
				}
			}
		},
		["Motion"] = {
			["From"] = 0.72,
			["Step"] = 0.035,
			["Delay"] = 0.06,
			["Info"] = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		}
	}
	GameData.Config["CatchAnnounceConfig"] = {
		["Cooldown"] = 6,
		["MaxQueue"] = 4,
		["MaxAge"] = 30,
		["ClientWait"] = 20,
		["ClientQueue"] = 3
	}
	GameData.Config["DaggerConfig"] = {
		["Template"] = "Dagger",
		["TemplateTip"] = 4.73,
		["TemplateGuard"] = 1.06,
		["TemplateLength"] = 5.8,
		["TemplateHeight"] = 1.148,
		["TemplateDepth"] = 0.351,
		["Size"] = Vector3.new(1, 1, 1),
		["Largo"] = 3.4,
		["Grip"] = CFrame.fromMatrix(Vector3.new(0, -0.12, 0), Vector3.new(0, 0, -1), Vector3.new(0, 1, 0)),
		["R6Offset"] = CFrame.new(0, -1, 0),
		["Anims"] = {
			["ChargeStart"] = "rbxassetid://84551818949915",
			["Charge"] = "rbxassetid://85325608224641",
			["Launch"] = "rbxassetid://84661046748953",
			["Run"] = "rbxassetid://133166481985795",
			["Leap"] = "rbxassetid://75711492145157",
			["Hover"] = "rbxassetid://112780958514007",
			["Dive"] = "rbxassetid://81930424852251",
			["Land"] = "rbxassetid://73972200365706",
			["Stance"] = "rbxassetid://117382229450534",
			["Slash1"] = "rbxassetid://129533050729903",
			["Slash2"] = "rbxassetid://97048407736897",
			["Slash3"] = "rbxassetid://98461414035248",
			["Slash4"] = "rbxassetid://113183152045854",
			["Slash5"] = "rbxassetid://135936924743577",
			["Slash6"] = "rbxassetid://123040566863579",
			["Spin"] = "rbxassetid://108312066271868",
			["Air"] = "rbxassetid://109569613108136",
			["Iai"] = "rbxassetid://84744334720347",
			["FlashCut"] = "rbxassetid://97579621267013",
			["FlashCut2"] = "rbxassetid://82546956314555",
			["Sheathe"] = "rbxassetid://101821463784986"
		},
		["AnimLength"] = {
			["ChargeStart"] = 0.72,
			["Launch"] = 0.36,
			["Leap"] = 0.56,
			["Dive"] = 0.4,
			["Land"] = 0.56,
			["Slash5"] = 0.44,
			["Slash6"] = 0.44,
			["Spin"] = 0.46,
			["Air"] = 0.44,
			["Sheathe"] = 2.4
		},
		["Tex"] = {
			["Glow"] = "rbxassetid://74221790314409",
			["Star"] = "rbxassetid://81540707630073",
			["Streak"] = "rbxassetid://140069293336798",
			["Ring"] = "rbxassetid://106930312783245",
			["Wisp"] = "rbxassetid://98857452451963",
			["Clover"] = "rbxassetid://113497488773597",
			["Cloud"] = "rbxassetid://87542537163461",
			["Bolt"] = "rbxassetid://89486673254949",
			["Dot"] = "rbxassetid://94561081247309",
			["Spark"] = "rbxassetid://136662721496750",
			["Shard"] = "rbxassetid://114937399086753",
			["Swirl"] = "rbxassetid://114985806044721",
			["Flame"] = "rbxassetid://116844992439354",
			["Slash"] = "rbxassetid://138030122305425",
			["Crack"] = "rbxassetid://80062012842561",
			["Speedlines"] = "rbxassetid://128526351748230"
		},
		["Flipbook"] = {
			["Wisp"] = "Grid2x2",
			["Cloud"] = "Grid4x4",
			["Bolt"] = "Grid4x4"
		},
		["Tiers"] = {
			{
				["Id"] = "Rookie",
				["Name"] = "Rookie Dagger",
				["Rarity"] = "Common",
				["Luck"] = 3,
				["World"] = 1,
				["Price"] = 0,
				["Robux"] = 0,
				["ProductId"] = 0,
				["NeonEdge"] = false,
				["Aura"] = "Spark",
				["Blade"] = Color3.fromRGB(160, 168, 180),
				["Edge"] = Color3.fromRGB(232, 238, 246),
				["Grip"] = Color3.fromRGB(84, 56, 38),
				["Accent"] = Color3.fromRGB(255, 230, 120)
			},
			{
				["Id"] = "IronFang",
				["Name"] = "Iron Fang",
				["Rarity"] = "Uncommon",
				["Luck"] = 4,
				["World"] = 1,
				["Price"] = 90000,
				["Robux"] = 19,
				["ProductId"] = 3736180853,
				["NeonEdge"] = false,
				["Aura"] = "Steel",
				["Blade"] = Color3.fromRGB(108, 114, 126),
				["Edge"] = Color3.fromRGB(210, 218, 228),
				["Grip"] = Color3.fromRGB(38, 34, 34),
				["Accent"] = Color3.fromRGB(200, 220, 255)
			},
			{
				["Id"] = "TwinClaw",
				["Name"] = "Twin Claw",
				["Rarity"] = "Rare",
				["Luck"] = 5,
				["World"] = 2,
				["Price"] = 2700000,
				["Robux"] = 39,
				["ProductId"] = 3736180863,
				["NeonEdge"] = false,
				["Aura"] = "Bronze",
				["Blade"] = Color3.fromRGB(184, 124, 62),
				["Edge"] = Color3.fromRGB(255, 216, 150),
				["Grip"] = Color3.fromRGB(96, 30, 30),
				["Accent"] = Color3.fromRGB(255, 200, 120)
			},
			{
				["Id"] = "EmberEdge",
				["Name"] = "Ember Edge",
				["Rarity"] = "Epic",
				["Luck"] = 6,
				["World"] = 3,
				["Price"] = 72000000,
				["Robux"] = 59,
				["ProductId"] = 3736180876,
				["NeonEdge"] = true,
				["Aura"] = "Ember",
				["Blade"] = Color3.fromRGB(70, 58, 56),
				["Edge"] = Color3.fromRGB(255, 128, 32),
				["Grip"] = Color3.fromRGB(52, 28, 22),
				["Accent"] = Color3.fromRGB(255, 140, 40)
			},
			{
				["Id"] = "FrostBite",
				["Name"] = "Frost Bite",
				["Rarity"] = "Epic",
				["Luck"] = 8,
				["World"] = 5,
				["Price"] = 10500000000,
				["Robux"] = 79,
				["ProductId"] = 3736180888,
				["NeonEdge"] = true,
				["Aura"] = "Frost",
				["Blade"] = Color3.fromRGB(150, 200, 236),
				["Edge"] = Color3.fromRGB(150, 245, 255),
				["Grip"] = Color3.fromRGB(30, 46, 84),
				["Accent"] = Color3.fromRGB(140, 230, 255)
			},
			{
				["Id"] = "VenomKiss",
				["Name"] = "Venom Kiss",
				["Rarity"] = "Legendary",
				["Luck"] = 10,
				["World"] = 6,
				["Price"] = 180000000000,
				["Robux"] = 99,
				["ProductId"] = 3736180899,
				["NeonEdge"] = true,
				["Aura"] = "Venom",
				["Blade"] = Color3.fromRGB(52, 120, 64),
				["Edge"] = Color3.fromRGB(150, 255, 90),
				["Grip"] = Color3.fromRGB(30, 48, 30),
				["Accent"] = Color3.fromRGB(150, 255, 90)
			},
			{
				["Id"] = "ThunderSting",
				["Name"] = "Thunder Sting",
				["Rarity"] = "Legendary",
				["Luck"] = 12,
				["World"] = 8,
				["Price"] = 60000000000000,
				["Robux"] = 149,
				["ProductId"] = 3736180909,
				["NeonEdge"] = true,
				["Aura"] = "Thunder",
				["Blade"] = Color3.fromRGB(232, 192, 44),
				["Edge"] = Color3.fromRGB(255, 250, 170),
				["Grip"] = Color3.fromRGB(62, 32, 96),
				["Accent"] = Color3.fromRGB(255, 240, 110)
			},
			{
				["Id"] = "ShadowFang",
				["Name"] = "Shadow Fang",
				["Rarity"] = "Mythic",
				["Luck"] = 15,
				["World"] = 9,
				["Price"] = 900000000000000,
				["Robux"] = 199,
				["ProductId"] = 3736180922,
				["NeonEdge"] = true,
				["Aura"] = "Shadow",
				["Blade"] = Color3.fromRGB(36, 30, 46),
				["Edge"] = Color3.fromRGB(176, 92, 255),
				["Grip"] = Color3.fromRGB(20, 16, 26),
				["Accent"] = Color3.fromRGB(176, 92, 255)
			},
			{
				["Id"] = "Starfall",
				["Name"] = "Starfall",
				["Rarity"] = "Cosmic",
				["Luck"] = 18,
				["World"] = 11,
				["Price"] = 6e16,
				["Robux"] = 299,
				["ProductId"] = 3736180935,
				["NeonEdge"] = true,
				["Aura"] = "Stars",
				["Blade"] = Color3.fromRGB(42, 52, 124),
				["Edge"] = Color3.fromRGB(255, 238, 170),
				["Grip"] = Color3.fromRGB(24, 24, 60),
				["Accent"] = Color3.fromRGB(255, 238, 170)
			},
			{
				["Id"] = "VoidReaver",
				["Name"] = "Void Reaver",
				["Rarity"] = "Secret",
				["Luck"] = 21,
				["World"] = 12,
				["Price"] = 2.7e17,
				["Robux"] = 399,
				["ProductId"] = 3736180943,
				["NeonEdge"] = true,
				["Aura"] = "Void",
				["Blade"] = Color3.fromRGB(62, 20, 92),
				["Edge"] = Color3.fromRGB(255, 70, 200),
				["Grip"] = Color3.fromRGB(14, 10, 18),
				["Accent"] = Color3.fromRGB(255, 70, 200)
			},
			{
				["Id"] = "PhoenixTalon",
				["Name"] = "Phoenix Talon",
				["Rarity"] = "Eternal",
				["Luck"] = 25,
				["World"] = 14,
				["Price"] = 2.4e18,
				["Robux"] = 549,
				["ProductId"] = 3736180954,
				["NeonEdge"] = true,
				["Aura"] = "Phoenix",
				["Blade"] = Color3.fromRGB(220, 82, 30),
				["Edge"] = Color3.fromRGB(255, 214, 110),
				["Grip"] = Color3.fromRGB(84, 20, 10),
				["Accent"] = Color3.fromRGB(255, 170, 60)
			},
			{
				["Id"] = "CloverKing",
				["Name"] = "Clover King",
				["Rarity"] = "Divine",
				["Luck"] = 30,
				["World"] = 16,
				["Price"] = 2.4e19,
				["Robux"] = 799,
				["ProductId"] = 3736180964,
				["NeonEdge"] = true,
				["Aura"] = "Clover",
				["Blade"] = Color3.fromRGB(40, 168, 80),
				["Edge"] = Color3.fromRGB(255, 216, 90),
				["Grip"] = Color3.fromRGB(24, 70, 34),
				["Accent"] = Color3.fromRGB(120, 255, 140)
			},
			{
				["Id"] = "ShadowCrown",
				["Name"] = "Shadow Crown",
				["Rarity"] = "Secret",
				["Luck"] = 35,
				["World"] = 1,
				["Price"] = 0,
				["Robux"] = 0,
				["ProductId"] = 0,
				["Secret"] = true,
				["NeonEdge"] = true,
				["Aura"] = "Crown",
				["Blade"] = Color3.fromRGB(22, 14, 30),
				["Edge"] = Color3.fromRGB(255, 60, 100),
				["Grip"] = Color3.fromRGB(150, 110, 30),
				["Accent"] = Color3.fromRGB(255, 205, 90)
			}
		},
		["GainSpan"] = 11,
		["DefaultId"] = "Rookie",
		["Zones"] = {
			["Blade"] = {
				["xa"] = 1.092,
				["xb"] = 4.606,
				["h"] = 0.42,
				["z"] = 0.9
			},
			["Edge"] = {
				["xa"] = 1.126,
				["xb"] = 4.572,
				["h"] = 0.14,
				["z"] = 0.55
			},
			["Tip"] = {
				["xa"] = 3.497,
				["xb"] = 4.64,
				["h"] = 0.3,
				["z"] = 0.9
			},
			["Guard"] = {
				["xa"] = 0.716,
				["xb"] = 1.262,
				["h"] = 0.62,
				["z"] = 1
			},
			["Aura"] = {
				["xa"] = 0.682,
				["xb"] = 5.032,
				["h"] = 1.7,
				["z"] = 7
			},
			["Mantle"] = {
				["xa"] = 0.989,
				["xb"] = 4.742,
				["h"] = 1.05,
				["z"] = 2.2
			}
		},
		["FreeZones"] = {
			["Blade"] = true,
			["Edge"] = true,
			["Tip"] = true
		},
		["Auras"] = {},
		["Budget"] = {
			["Pc"] = {
				["Own"] = 1,
				["Other"] = 0.6,
				["OwnLayers"] = 8,
				["OtherLayers"] = 5,
				["Range"] = 140,
				["Beam"] = true
			},
			["Mobile"] = {
				["Own"] = 0.75,
				["Other"] = 0.4,
				["OwnLayers"] = 5,
				["OtherLayers"] = 3,
				["Range"] = 80,
				["Beam"] = true
			}
		},
		["Smash"] = {
			["MaxRate"] = 8,
			["HoldRate"] = 5,
			["Window"] = 4,
			["DiveTime"] = 0.38,
			["EndDelay"] = 0.3,
			["Grace"] = 0.6,
			["GrowPerHit"] = 0.045,
			["GrowMax"] = 0.6,
			["StandOff"] = 1.3,
			["LeapTime"] = 0.5,
			["LeapHeight"] = 15,
			["LeapForward"] = 2,
			["LeapLead"] = 0.4,
			["LeapLeadMin"] = 0.9,
			["LeapLeadMax"] = 1.4,
			["LeapSlow"] = 0.35,
			["LeapFlip"] = 0.6,
			["CamAngle"] = 32,
			["Home"] = 0.55,
			["SlashLength"] = 0.42,
			["Hitstop"] = 0.045,
			["Claim"] = {
				["Pop"] = 0.14,
				["Flight"] = 0.72,
				["BoomAt"] = 1.27,
				["ClickAt"] = 0.62,
				["SheatheSpeed"] = 1.6,
				["CarryLag"] = 0.12,
				["Reach"] = 0.24,
				["Arc"] = 5.5,
				["Hang"] = 0.32,
				["Flips"] = 1,
				["Crane"] = 0.26,
				["Lift"] = 5.5,
				["Follow"] = 0.6,
				["Pitch"] = 9,
				["Burst"] = 1.6
			},
			["Combo"] = {
				{
					["Anim"] = "Slash1",
					["Spot"] = "Front",
					["Sweep"] = 188
				},
				{
					["Anim"] = "Slash2",
					["Spot"] = "Front",
					["Sweep"] = -8
				},
				{
					["Anim"] = "Slash3",
					["Spot"] = "Right",
					["Sweep"] = 38
				},
				{
					["Anim"] = "Air",
					["Spot"] = "Air",
					["Sweep"] = 268,
					["Heavy"] = true
				},
				{
					["Anim"] = "Slash4",
					["Spot"] = "Left",
					["Sweep"] = 272
				},
				{
					["Anim"] = "Slash5",
					["Spot"] = "Right",
					["Cross"] = true
				},
				{
					["Anim"] = "Spin",
					["Spot"] = "Front",
					["Ring"] = true
				},
				{
					["Anim"] = "Slash6",
					["Spot"] = "Front",
					["Stab"] = true,
					["Heavy"] = true
				}
			},
			["Spots"] = {
				["Front"] = {
					["Angle"] = -35
				},
				["Left"] = {
					["Angle"] = -100
				},
				["Right"] = {
					["Angle"] = 100
				},
				["Air"] = {
					["Angle"] = -20,
					["Air"] = true
				}
			},
			["Finisher"] = {
				["Iai"] = 0.22,
				["Cuts"] = 6,
				["CutEvery"] = 0.065,
				["PoseAngle"] = -38,
				["PoseDist"] = 4.6
			}
		},
		["Cutscene"] = {},
		["LaunchStart"] = 0.4
	}
	GameData.Config["DaggerConfig"].Locals = {
		["v64"] = {
			["Name"] = "SPARK",
			["At"] = 0,
			["Time"] = 0.8,
			["Fov"] = 18,
			["Shake"] = 0.5,
			["Hitstop"] = 0,
			["Pulses"] = 1,
			["Bars"] = 0.06,
			["Vignette"] = 0.35,
			["Dof"] = 0.2,
			["Rocks"] = 0,
			["Grade"] = {
				["Contrast"] = 0.1,
				["Saturation"] = 0.1,
				["Brightness"] = 0.02,
				["TintColor"] = Color3.fromRGB(235, 246, 255)
			}
		},
		["v65"] = {
			["Name"] = "SURGE",
			["At"] = 0.4,
			["Time"] = 1.1,
			["Fov"] = 24,
			["Shake"] = 0.7,
			["Hitstop"] = 0.04,
			["Pulses"] = 2,
			["Bars"] = 0.07,
			["Vignette"] = 0.4,
			["Dof"] = 0.25,
			["Rocks"] = 6,
			["Grade"] = {
				["Contrast"] = 0.15,
				["Saturation"] = 0.15,
				["Brightness"] = 0.02,
				["TintColor"] = Color3.fromRGB(255, 232, 205)
			}
		},
		["v66"] = {
			["Name"] = "STORM",
			["At"] = 0.7,
			["Time"] = 1.5,
			["Fov"] = 28,
			["Shake"] = 0.9,
			["Hitstop"] = 0.08,
			["Pulses"] = 3,
			["Bars"] = 0.08,
			["Vignette"] = 0.5,
			["Dof"] = 0.3,
			["Rocks"] = 9,
			["Grade"] = {
				["Contrast"] = 0.2,
				["Saturation"] = -0.1,
				["Brightness"] = -0.03,
				["TintColor"] = Color3.fromRGB(205, 205, 255)
			}
		},
		["v67"] = {
			["Name"] = "FULL",
			["At"] = 0.98,
			["Time"] = 1.8,
			["Fov"] = 34,
			["Shake"] = 1.2,
			["Hitstop"] = 0.12,
			["Pulses"] = 4,
			["Bars"] = 0.09,
			["Vignette"] = 0.55,
			["Dof"] = 0.35,
			["Rocks"] = 12,
			["Grade"] = {
				["Contrast"] = 0.2,
				["Saturation"] = 0.05,
				["Brightness"] = 0,
				["TintColor"] = Color3.fromRGB(255, 240, 210)
			}
		}
	}
	GameData.Config["DiceConfig"] = {
		["MaxOwned"] = 8,
		["MaxSlots"] = 8,
		["Order"] = {
			"Normal",
			"Gold",
			"Rainbow",
			"Void",
			"Glitch"
		},
		["Kinds"] = {
			["Normal"] = {
				["Name"] = "Dice",
				["Min"] = 1,
				["Face"] = Color3.fromRGB(255, 255, 255),
				["Edge"] = Color3.fromRGB(200, 205, 215),
				["Pip"] = Color3.fromRGB(30, 30, 36)
			},
			["Gold"] = {
				["Name"] = "Gold Dice",
				["Min"] = 2,
				["Price"] = 27,
				["Product"] = "DiceGold",
				["Attribute"] = "DiceGold",
				["Face"] = Color3.fromRGB(255, 205, 60),
				["Edge"] = Color3.fromRGB(214, 140, 20),
				["Pip"] = Color3.fromRGB(110, 60, 0)
			},
			["Rainbow"] = {
				["Name"] = "Spectrum Dice",
				["Min"] = 3,
				["Price"] = 69,
				["Product"] = "DiceRainbow",
				["Attribute"] = "DiceRainbow",
				["Rainbow"] = true,
				["Face"] = Color3.fromRGB(255, 255, 255),
				["Edge"] = Color3.fromRGB(255, 120, 200),
				["Pip"] = Color3.fromRGB(40, 30, 60)
			},
			["Void"] = {
				["Name"] = "Abyss Dice",
				["Min"] = 4,
				["Price"] = 299,
				["Product"] = "DiceVoid",
				["Attribute"] = "DiceVoid",
				["Face"] = Color3.fromRGB(150, 90, 255),
				["Edge"] = Color3.fromRGB(70, 30, 150),
				["Pip"] = Color3.fromRGB(245, 235, 255)
			},
			["Glitch"] = {
				["Name"] = "Hacker Dice",
				["Min"] = 5,
				["Price"] = 499,
				["Product"] = "DiceGlitch",
				["Attribute"] = "DiceGlitch",
				["Glitch"] = true,
				["Face"] = Color3.fromRGB(70, 235, 200),
				["Edge"] = Color3.fromRGB(20, 120, 120),
				["Pip"] = Color3.fromRGB(255, 255, 255)
			}
		},
		["Free"] = {
			["RainbowFrom"] = 16,
			["VoidFrom"] = 24
		},
		["Power"] = 0.2,
		["Show"] = {
			["Gap"] = 0.17,
			["Tumble"] = 0.52,
			["Hold"] = 0.58,
			["Size"] = 124,
			["Spacing"] = 24,
			["Roll"] = 0.47,
			["Lift"] = 162,
			["Drop"] = 0.27,
			["DropStagger"] = 0.045,
			["Exit"] = 0.2,
			["Dim"] = 0.58,
			["Jump"] = {
				1.45,
				1.75,
				2.05,
				2.45,
				2.9,
				3.4
			},
			["Hang"] = {
				0.27,
				0.32,
				0.37,
				0.47,
				0.53,
				0.74
			},
			["FaceColors"] = {
				{
					Color3.fromRGB(255, 255, 255),
					Color3.fromRGB(170, 182, 205)
				},
				{
					Color3.fromRGB(200, 255, 130),
					Color3.fromRGB(30, 185, 60)
				},
				{
					Color3.fromRGB(160, 240, 255),
					Color3.fromRGB(20, 110, 255)
				},
				{
					Color3.fromRGB(255, 240, 120),
					Color3.fromRGB(255, 170, 20)
				},
				{
					Color3.fromRGB(245, 180, 255),
					Color3.fromRGB(140, 50, 255)
				}
			},
			["KindFlash"] = {
				["Gold"] = Color3.fromRGB(255, 210, 60),
				["Rainbow"] = Color3.fromRGB(255, 160, 230),
				["Void"] = Color3.fromRGB(170, 80, 255),
				["Glitch"] = Color3.fromRGB(60, 255, 220)
			}
		}
	}
	GameData.Config["EggConfig"] = {
		["DefaultPenSlots"] = 8,
		["Farm"] = {
			["MaxLevel"] = 6,
			["BaseSlots"] = 8,
			["SlotsPerLevel"] = 2,
			["Width"] = 36.2,
			["BaseDepth"] = 35,
			["DepthPerLevel"] = 7,
			["GateGap"] = 7.15,
			["StudioTestMoney"] = 1000000,
			["Prices"] = {
				[2] = 21400,
				[3] = 43700000,
				[4] = 46400000000,
				[5] = 27700000000000,
				[6] = 1.09e16
			}
		},
		["Hold"] = {
			["Scale"] = 1.05,
			["MaxHeight"] = 7,
			["HeadClear"] = 1.3,
			["Lift"] = 2.45,
			["Forward"] = -0.1,
			["Yaw"] = -90,
			["Pivot"] = Vector3.new(1.25, 0.15, -1.95),
			["Pose"] = {
				["Shoulder"] = 168,
				["Spread"] = 12,
				["Elbow"] = 18,
				["R6"] = 170,
				["Blend"] = 0.22,
				["Bob"] = 0.07,
				["BobSpeed"] = 3.2
			},
			["GripAttachment"] = CFrame.new(1.519, -0.32, -1.753) * CFrame.fromEulerAnglesXYZ(-1.2997466939601772, -0.25603980126756815, 0.27995081201989047)
		},
		["Place"] = {
			["FloorY"] = 0.08,
			["EggMargin"] = 2.05,
			["MinSpacing"] = 4,
			["SpacingFactor"] = 0.75,
			["PreviewRange"] = 25,
			["ServerRange"] = 45,
			["GamepadForward"] = 4,
			["PromptDistance"] = 8
		},
		["WeightTiers"] = {
			{
				["Chance"] = 70,
				["Min"] = 30,
				["Max"] = 80
			},
			{
				["Chance"] = 20,
				["Min"] = 80,
				["Max"] = 300
			},
			{
				["Chance"] = 7.5,
				["Min"] = 300,
				["Max"] = 1500
			},
			{
				["Chance"] = 2.2,
				["Min"] = 1500,
				["Max"] = 10000
			},
			{
				["Chance"] = 0.3,
				["Min"] = 10000,
				["Max"] = 50000
			}
		}
	}
	GameData.Config["EmeraldConfig"] = {
		["Mutation"] = "Emerald",
		["Title"] = "JADE SERPENT",
		["Kicker"] = "EMERALD",
		["Finish"] = "VIPER STRIKE!",
		["Drop"] = 0.5,
		["Bomb"] = 0.5,
		["Seal"] = {
			["Base"] = 1.55,
			["PerStep"] = 0.03
		},
		["Rise"] = {
			["Base"] = 1.95,
			["PerStep"] = 0.04
		},
		["Coil"] = 0.4,
		["Strike"] = 0.9,
		["Shatter"] = {
			["Base"] = 1.55,
			["PerStep"] = 0.08
		},
		["Return"] = {
			["Base"] = 0.5,
			["PerStep"] = 0.02
		},
		["HitStop"] = {
			["Land"] = 0.04,
			["Plunge"] = 0.05,
			["Strike"] = 0.12,
			["Shatter"] = 0.06
		},
		["MaxPhase"] = 2.2,
		["Throws"] = {
			0.04,
			0.24,
			0.41,
			0.55,
			0.66,
			0.75
		},
		["Order"] = {
			0,
			3,
			1,
			4,
			2,
			5
		},
		["Serpent"] = {
			["Seg"] = 0.22,
			["SegBase"] = 1.85,
			["SegMin"] = 2.4,
			["SegMax"] = 24,
			["Coil"] = 0.75,
			["CoilPad"] = 1,
			["Ring"] = 0.6,
			["RingPad"] = 1.2,
			["Height"] = 1.15,
			["HeightSeg"] = 3.2,
			["HeightPad"] = 5,
			["HeightStep"] = 0.6,
			["Top"] = 0.55,
			["Turns"] = 1.35,
			["TurnsStep"] = 0.05,
			["Spacing"] = 0.8,
			["EggAspect"] = 0.39
		},
		["Mix"] = {
			["Threshold"] = -8,
			["Ratio"] = 3,
			["Attack"] = 0.003,
			["Release"] = 0.2
		},
		["Budget"] = {
			["Lite"] = {
				["Segs"] = 12,
				["Detail"] = false,
				["Doubles"] = 0,
				["Star"] = false,
				["Links"] = 5,
				["Debris"] = 1,
				["Gems"] = 6,
				["Smoke"] = 3,
				["Bodies"] = 40,
				["Impact"] = false,
				["Fly"] = false,
				["Glints"] = 2,
				["Outline"] = false,
				["Lights"] = 1,
				["Rim"] = false
			},
			["Low"] = {
				["Segs"] = 16,
				["Detail"] = false,
				["Doubles"] = 0,
				["Star"] = true,
				["Links"] = 7,
				["Debris"] = 2,
				["Gems"] = 10,
				["Smoke"] = 4,
				["Bodies"] = 70,
				["Impact"] = true,
				["Fly"] = false,
				["Glints"] = 3,
				["Outline"] = false,
				["Lights"] = 2,
				["Rim"] = false
			},
			["Mid"] = {
				["Segs"] = 22,
				["Detail"] = true,
				["Doubles"] = 3,
				["Star"] = true,
				["Links"] = 9,
				["Debris"] = 3,
				["Gems"] = 18,
				["Smoke"] = 6,
				["Bodies"] = 120,
				["Impact"] = true,
				["Fly"] = true,
				["Glints"] = 4,
				["Outline"] = true,
				["Lights"] = 2,
				["Rim"] = true
			},
			["High"] = {
				["Segs"] = 28,
				["Detail"] = true,
				["Doubles"] = 5,
				["Star"] = true,
				["Links"] = 12,
				["Debris"] = 4,
				["Gems"] = 28,
				["Smoke"] = 8,
				["Bodies"] = 180,
				["Impact"] = true,
				["Fly"] = true,
				["Glints"] = 5,
				["Outline"] = true,
				["Lights"] = 2,
				["Rim"] = true
			}
		},
		["Night"] = {
			["Sun"] = 0.06,
			["Span"] = 0.16,
			["Ambient"] = 0.5,
			["AmbientSpan"] = 0.12,
			["Exposure"] = 0.6,
			["ExposureK"] = 0.5,
			["On"] = 0.45,
			["Lift"] = 0.55,
			["Contrast"] = 0.22,
			["Vignette"] = 0.3,
			["Smoke"] = 0.45,
			["Seal"] = 1.5,
			["Fade"] = 8,
			["Key"] = {
				["Brightness"] = 2.6,
				["Range"] = 13,
				["Ahead"] = 2.6,
				["Up"] = 2.4,
				["Color"] = Color3.fromRGB(214, 255, 232)
			},
			["Rim"] = {
				["Transparency"] = 0.12,
				["Color"] = Color3.fromRGB(176, 255, 214)
			},
			["Pool"] = {
				["Brightness"] = 1.7,
				["Range"] = 1.3,
				["Up"] = 7,
				["Color"] = Color3.fromRGB(110, 255, 168)
			}
		},
		["Sounds"] = {
			["JadeFall"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.5,
				["Speed"] = 0.92,
				["Pool"] = 2
			},
			["JadeSub"] = {
				["Id"] = 1837830084,
				["Volume"] = 0.7,
				["Speed"] = 1.02,
				["Pool"] = 3,
				["Check"] = true
			},
			["JadeThud"] = {
				["Id"] = 9113225986,
				["Volume"] = 0.98,
				["Speed"] = 0.892,
				["Pool"] = 3,
				["Check"] = true
			},
			["JadeFuse"] = {
				["Id"] = 8186569638,
				["Volume"] = 0.4,
				["Speed"] = 1.1
			},
			["JadePoof"] = {
				["Id"] = 9116406151,
				["Volume"] = 1,
				["Speed"] = 0.94,
				["Pool"] = 2
			},
			["JadeBass"] = {
				["Id"] = 9045206449,
				["Volume"] = 0.4,
				["Speed"] = 1
			},
			["JadeHiss"] = {
				["Id"] = 80708178092258,
				["Volume"] = 0.28,
				["Speed"] = 1.05
			},
			["JadeThrow"] = {
				["Id"] = 608509471,
				["Volume"] = 0.42,
				["Speed"] = 1.08,
				["Pool"] = 4
			},
			["JadeThunk"] = {
				["Id"] = 4678745096,
				["Volume"] = 0.5,
				["Speed"] = 1,
				["Pool"] = 4
			},
			["JadeChain"] = {
				["Id"] = 8186569638,
				["Volume"] = 0.3,
				["Speed"] = 1.25,
				["Pool"] = 6
			},
			["JadeClang"] = {
				["Id"] = 9125819216,
				["Volume"] = 0.26,
				["Speed"] = 1.15,
				["Pool"] = 4
			},
			["JadeSeal"] = {
				["Id"] = 96643104586269,
				["Volume"] = 0.5,
				["Speed"] = 1.05
			},
			["JadeChime"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.45,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["JadeHit"] = {
				["Id"] = 1848298868,
				["Volume"] = 0.78,
				["Speed"] = 1.102,
				["Pool"] = 2,
				["Check"] = true
			},
			["JadeQuake"] = {
				["Id"] = 9112775181,
				["Volume"] = 0.34,
				["Speed"] = 1.02,
				["Loop"] = true,
				["Check"] = true
			},
			["JadeErupt"] = {
				["Id"] = 9119783432,
				["Volume"] = 0.9,
				["Speed"] = 0.72,
				["Pool"] = 2
			},
			["JadeRoar"] = {
				["Id"] = 79894991988109,
				["Volume"] = 0.68,
				["Speed"] = 0.892,
				["Pool"] = 2,
				["Check"] = true
			},
			["JadeHissUp"] = {
				["Id"] = 411286671,
				["Volume"] = 0.42,
				["Speed"] = 1.22,
				["Pool"] = 2
			},
			["JadeRiser"] = {
				["Id"] = 94077390731779,
				["Volume"] = 0.5,
				["Speed"] = 1.081,
				["Peak"] = 3,
				["Check"] = true
			},
			["JadeStamp"] = {
				["Id"] = 18601481435,
				["Volume"] = 0.45,
				["Speed"] = 1,
				["Pool"] = 2
			},
			["JadeHeart"] = {
				["Id"] = 1837830050,
				["Volume"] = 0.86,
				["Speed"] = 0.921,
				["Pool"] = 2,
				["Check"] = true
			},
			["JadeInhale"] = {
				["Id"] = 1837834352,
				["Volume"] = 0.95,
				["Speed"] = 1.091,
				["Peak"] = 3.9,
				["Check"] = true
			},
			["JadeLunge"] = {
				["Id"] = 9120742716,
				["Volume"] = 0.5,
				["Speed"] = 0.9,
				["Pool"] = 2
			},
			["JadeRing"] = {
				["Id"] = 1837829449,
				["Volume"] = 0.32,
				["Speed"] = 1.05
			},
			["JadeBlast"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.5,
				["Speed"] = 0.95
			},
			["JadePop"] = {
				["Id"] = 9119668788,
				["Volume"] = 0.3,
				["Speed"] = 1,
				["Pool"] = 6
			},
			["JadeTwinkle"] = {
				["Id"] = 9125635442,
				["Volume"] = 0.5,
				["Speed"] = 1.176,
				["Pool"] = 3,
				["Check"] = true
			},
			["JadeWhip"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.36,
				["Speed"] = 1.15,
				["Pool"] = 2
			},
			["JadeBeefy"] = {
				["Id"] = 9117969717,
				["Volume"] = 0.4,
				["Speed"] = 0.9,
				["Pool"] = 3
			},
			["JadeShing"] = {
				["Id"] = 8929026459,
				["Volume"] = 0.28,
				["Speed"] = 1.2,
				["Pool"] = 2
			}
		}
	}
	GameData.Config["EventConfig"] = {
		["Zone"] = {
			["Name"] = "Europe/Berlin",
			["Standard"] = 3600,
			["Summer"] = 7200
		},
		["Order"] = {
			"Weather"
		},
		["Events"] = {},
		["Attr"] = {
			["Force"] = "EventForce_",
			["From"] = "EventForceFrom_",
			["Kind"] = "EventForceKind_",
			["Cancel"] = "EventCancel_"
		},
		["Topic"] = "Events",
		["Store"] = "Events",
		["AdminRank"] = 254,
		["Admins"] = {},
		["MaxForce"] = 21600
	}
	GameData.Config["EventGate"] = {
		["Christmas"] = false,
		["Krampus"] = false,
		["Toyworks"] = false,
		["ShopRelease"] = true,
		["ChristmasSwords"] = {
			["Frostbite"] = true
		},
		["ChristmasLevels"] = {
			["Santa"] = true
		},
		["ChristmasItems"] = {
			["CandyCaneTrail"] = true,
			["SnowflakeTrail"] = true
		},
		["KrampusItems"] = {
			["JingleTrail"] = true
		},
		["ToyworksItems"] = {
			["ToyworksTrail"] = true,
			["MidnightGalaxyTrail"] = true,
			["ExpressTrail"] = true
		},
		["Names"] = {
			"Christmas",
			"Krampus",
			"Toyworks"
		},
		["Attributes"] = {
			["Christmas"] = "EventChristmas",
			["Krampus"] = "EventKrampus",
			["Toyworks"] = "EventToyworks"
		}
	}
	GameData.Config["EventPromoConfig"] = {
		["Events"] = {
			{
				["Id"] = "2423740721390551825",
				["Title"] = "CHRISTMAS UPDATE!",
				["Subtitle"] = "FREE 2X LUCK ON SIGN UP",
				["Image"] = "rbxassetid://133594802982146",
				["Pill"] = "2X LUCK \194\183 2 MIN  FREE!",
				["StartUtc"] = 1796479200,
				["EndUtc"] = 1796486400,
				["Url"] = "https://www.roblox.com/events/2423740721390551825",
				["Reward"] = {
					["Kind"] = "Luck",
					["Mult"] = 2,
					["Seconds"] = 120,
					["Source"] = "EventRsvp"
				},
				["Perks"] = {
					"FREE 2X LUCK",
					"CHRISTMAS UPDATE"
				}
			},
			{
				["Id"] = "2101201041463837459",
				["Title"] = "ADMIN ABUSE + UPDATE",
				["Subtitle"] = "FREE 2X LUCK ON SIGN UP",
				["Image"] = "rbxassetid://109416491536537",
				["Pill"] = "2X LUCK \194\183 5 MIN  FREE!",
				["StartUtc"] = 1797080400,
				["EndUtc"] = 1797181200,
				["Url"] = "https://www.roblox.com/events/2101201041463837459",
				["Reward"] = {
					["Kind"] = "Luck",
					["Mult"] = 2,
					["Seconds"] = 300,
					["Source"] = "EventRsvp"
				},
				["Perks"] = {
					"ADMIN ABUSE",
					"NEW UPDATE",
					"FREE 2X LUCK"
				}
			}
		},
		["Takeover"] = {
			["Id"] = "2222404979281494697",
			["Title"] = "CHRISTMAS TAKEOVER",
			["Subtitle"] = "ADMIN ABUSE LIVE",
			["Image"] = "rbxassetid://102699125322237",
			["Pill"] = "2X LUCK \194\183 5 MIN  FREE!",
			["StartUtc"] = 1797685200,
			["EndUtc"] = 1797786000,
			["Url"] = "https://www.roblox.com/events/2222404979281494697",
			["Reward"] = {
				["Kind"] = "Luck",
				["Mult"] = 2,
				["Seconds"] = 300,
				["Source"] = "EventRsvp"
			},
			["Native"] = {
				["AfterEvent"] = "2101201041463837459",
				["FromUtc"] = 1797081300
			}
		},
		["Card"] = {
			["Name"] = "EventCard",
			["Title"] = "Live Event",
			["Icon"] = "rbxassetid://71139967581026",
			["ShowAfter"] = 480,
			["InviteLead"] = 604800,
			["Cutoff"] = 60,
			["IdleSeconds"] = 10,
			["RepeatSeconds"] = 1800,
			["MaxShows"] = 2,
			["AskGap"] = 90,
			["Settle"] = 1,
			["TestAttribute"] = "EventCardTest",
			["ShowsAttribute"] = "EventCardShows",
			["LastShowAttribute"] = "EventCardLast",
			["AskOpenAttribute"] = "AskOpen",
			["LastAskAttribute"] = "LastAskAt",
			["Order"] = 30,
			["Size"] = {
				0.62,
				0.76
			},
			["Aspect"] = 0.92,
			["HeaderHeight"] = 0.13,
			["HeaderColors"] = {
				Color3.fromRGB(225, 170, 255),
				Color3.fromRGB(140, 60, 255),
				Color3.fromRGB(225, 170, 255)
			},
			["ArtStroke"] = Color3.fromRGB(255, 210, 70),
			["ArtBack"] = Color3.fromRGB(40, 20, 70),
			["Badge"] = "FREE FOR EVERYONE",
			["BadgeColors"] = {
				Color3.fromRGB(255, 130, 125),
				Color3.fromRGB(230, 0, 7)
			},
			["WhenColors"] = {
				Color3.fromRGB(255, 244, 150),
				Color3.fromRGB(255, 176, 40)
			},
			["PerkColors"] = {
				{
					Color3.fromRGB(170, 250, 90),
					Color3.fromRGB(29, 160, 0)
				},
				{
					Color3.fromRGB(110, 230, 255),
					Color3.fromRGB(0, 110, 230)
				},
				{
					Color3.fromRGB(255, 238, 110),
					Color3.fromRGB(230, 140, 0)
				}
			},
			["NotifyColors"] = {
				Color3.fromRGB(170, 250, 90),
				Color3.fromRGB(46, 200, 0)
			},
			["LaterColors"] = {
				Color3.fromRGB(205, 214, 232),
				Color3.fromRGB(105, 116, 148)
			},
			["GoingColors"] = {
				Color3.fromRGB(255, 238, 110),
				Color3.fromRGB(255, 160, 0)
			},
			["CloseColors"] = {
				Color3.fromRGB(255, 130, 125),
				Color3.fromRGB(230, 0, 7)
			},
			["Notify"] = "NOTIFY ME",
			["Later"] = "LATER",
			["Going"] = "YOU\'RE IN!",
			["Close"] = "CLOSE",
			["Asking"] = "...",
			["Starts"] = "STARTS IN ",
			["Now"] = "HAPPENING NOW!",
			["Fail"] = "Couldn\'t open the event right now. Try again in a moment!",
			["Panels"] = {
				"Shop",
				"IndexUI",
				"WeaponShop",
				"TrailShop",
				"Codes",
				"Settings",
				"QuestUI",
				"SellFrame",
				"ConfirmSell",
				"GroupRewards",
				"FreeGiftWindow",
				"GiftWindow"
			},
			["Busy"] = {
				"CatchPopup",
				"FreeGiftCelebrate",
				"AfkWarning",
				"AfkTeleport",
				"OfferPopup",
				"RewardPopup",
				"KrampusReward",
				"HatchShow",
				"AffordOffer",
				"PurchaseDone",
				"FieldReveal",
				"CurseFilm"
			}
		},
		["OverrideAttribute"] = "EventPromoId",
		["ClaimedAttribute"] = "EventClaimed",
		["BoardTag"] = "EventBoard",
		["PromptName"] = "EventPrompt",
		["PromptPart"] = "Panel",
		["Names"] = {
			["Title"] = "Title",
			["Time"] = "Time",
			["Pill"] = "Pill",
			["Art"] = "Art",
			["Subtitle"] = "Subtitle"
		},
		["Sign"] = {
			["Lobby"] = "Lobby",
			["Name"] = "EventSign",
			["Paths"] = {
				["Title"] = {
					"HeadlineAnchor",
					"Headline",
					"Title"
				},
				["Time"] = {
					"HeadlineAnchor",
					"Headline",
					"Timer"
				},
				["Pill"] = {
					"Pill",
					"PillGui",
					"Bg",
					"Text"
				},
				["Art"] = {
					"Panel",
					"Art",
					"Image"
				},
				["Live"] = {
					"Panel",
					"Art",
					"Live"
				}
			}
		},
		["Prompt"] = {
			["ObjectText"] = "Free 2x Luck",
			["Before"] = "Remind Me",
			["Live"] = "Claim",
			["HoldDuration"] = 0,
			["MaxDistance"] = 30,
			["KeyCode"] = Enum.KeyCode.E
		},
		["Text"] = {
			["Prefix"] = "IN ",
			["Live"] = "NOW LIVE!",
			["NoneTitle"] = "UP NEXT",
			["None"] = "OUT SOON!",
			["Claimed"] = "CLAIMED \226\156\147",
			["Toast"] = "FREE %s LUCK FOR %d MIN!",
			["Already"] = "You already claimed this event reward!",
			["Ended"] = "This event is over!"
		},
		["Colors"] = {
			["Time"] = Color3.fromRGB(255, 255, 255),
			["Live"] = Color3.fromRGB(120, 255, 140),
			["Pill"] = Color3.fromRGB(255, 214, 60),
			["Claimed"] = Color3.fromRGB(120, 255, 140)
		},
		["Refresh"] = 1
	}
	GameData.Config["EventPromoConfig"].Locals = {
		["v5"] = {
			["Id"] = "6721290270360601190",
			["Title"] = "ADMIN ABUSE + UPDATE",
			["Subtitle"] = "LIVE WITH PKA6077",
			["Image"] = "rbxassetid://89381696224888",
			["Pill"] = "2X LUCK \194\183 5 MIN  FREE!",
			["StartUtc"] = 1798290000,
			["EndUtc"] = 1798297200,
			["Url"] = "https://www.roblox.com/events/6721290270360601190",
			["Reward"] = {
				["Kind"] = "Luck",
				["Mult"] = 2,
				["Seconds"] = 300,
				["Source"] = "EventRsvp"
			},
			["Native"] = {
				["ShowAfter"] = 240
			}
		}
	}
	GameData.Config["ExperimentConfig"] = {
		["Parity"] = {
			["Key"] = "QuickCatch",
			["Attribute"] = "QuickCatch"
		}
	}
	GameData.Config["FieldConfig"] = {
		["CenterX"] = 0,
		["StartZ"] = 28,
		["StageLength"] = 98,
		["MaxStages"] = 21,
		["ToyworksStage"] = 21,
		["KrampusStage"] = 20,
		["KrampusEntryMultiplier"] = 4,
		["LeftX"] = 38,
		["CaveDepth"] = 15.3,
		["FloorHalfWidth"] = 41,
		["LaneOffsets"] = {
			-30,
			0,
			30
		},
		["LaneRare"] = {
			0.49,
			1,
			1.53
		},
		["RareFrom"] = 5,
		["Strip"] = {
			["Center"] = Vector3.new(0, 0.5, 24),
			["Size"] = Vector3.new(82, 1, 8),
			["Height"] = 8,
			["Margin"] = 1.5
		},
		["LobbyFloorY"] = 1,
		["Herd"] = {
			["MaxSpeed"] = 20.4,
			["CalmSpeed"] = 7.15,
			["MaxPerLane"] = 4,
			["WalkScale"] = 2.24,
			["MinHeight"] = 4.5,
			["MaxHeight"] = 30.6,
			["HopChance"] = 0.36,
			["HopHeight"] = 2.55,
			["KillLock"] = 4.08,
			["ShotReach"] = 8.15,
			["MaxStagesDrawn"] = 6,
			["ViewBehind"] = 122,
			["ViewAhead"] = 459,
			["DrawEvery"] = 0.5,
			["HitboxScale"] = 1.1,
			["TagOpen"] = 0.8,
			["HitboxPad"] = 0.6,
			["FootprintMax"] = 24,
			["PrefillPerLane"] = 3,
			["SpawnTick"] = 0.5,
			["SpeedJitter"] = {
				0.9,
				1.1
			},
			["SpawnGap"] = {
				3.06,
				5.1
			},
			["SlotSpeed"] = {
				6,
				6.5,
				7,
				7.5,
				8.5,
				9,
				10.5,
				12
			},
			["BaseFromTemplate"] = {
				0.5,
				0.8
			},
			["BaseClamp"] = {
				1.6,
				9
			}
		},
		["Perch"] = {
			["Height"] = 36,
			["X"] = -39,
			["Inset"] = 10,
			["Size"] = 8,
			["Stand"] = 3,
			["Behind"] = 100,
			["LookX"] = 8,
			["LookAhead"] = 70
		},
		["Assist"] = {
			["On"] = true,
			["Catches"] = 3,
			["MaxAngle"] = 40,
			["EdgeMargin"] = 2,
			["LeadTime"] = 3.6,
			["AimStage"] = true
		},
		["Arrows"] = {
			["On"] = true,
			["Catches"] = 3,
			["Size"] = 46,
			["OutlinePad"] = 9,
			["Lift"] = 2.6,
			["Bob"] = 0.6,
			["BobSpeed"] = 4.5,
			["Image"] = "rbxassetid://111672976359764",
			["Rate"] = 0.1,
			["Color"] = Color3.fromRGB(255, 255, 255),
			["Outline"] = Color3.fromRGB(0, 0, 0)
		},
		["Strike"] = {
			["MinPerch"] = 0.6,
			["EdgeTolerance"] = 1,
			["PoseTolerance"] = 4,
			["OpenFraction"] = 0.6,
			["RevealTimeout"] = 60,
			["EnterMargin"] = 6,
			["EnterHeight"] = 14,
			["EnterWait"] = 0.75,
			["MaxPerMinute"] = 8,
			["LuckMult"] = 1
		},
		["Barrier"] = {
			["Width"] = 82,
			["Height"] = 51,
			["Thickness"] = 0.4,
			["Below"] = 4,
			["Transparency"] = 0.6,
			["Every"] = 0.25,
			["PixelsPerStud"] = 12.25,
			["AboveFloor"] = 13.25,
			["Color"] = Color3.fromRGB(250, 78, 63),
			["FlashColor"] = Color3.fromRGB(136, 11, 10),
			["DarkColor"] = Color3.fromRGB(12, 12, 15),
			["TextTop"] = Color3.fromRGB(252, 124, 94),
			["TextBottom"] = Color3.fromRGB(211, 29, 19)
		},
		["Aim"] = {
			["ClearDist"] = 24,
			["ClearCone"] = 42,
			["Back"] = 8,
			["Up"] = 2.8,
			["Side"] = 1.8,
			["PivotUp"] = 3.2,
			["YawMin"] = -50,
			["YawMax"] = 160,
			["PitchMin"] = -80,
			["PitchMax"] = 20,
			["StartPitch"] = -12,
			["CenterUp"] = 2,
			["CenterAhead"] = 30,
			["FovMax"] = 70,
			["FovMin"] = 25,
			["FovStep"] = 9,
			["FovEase"] = 9,
			["Mouse"] = 0.224,
			["Touch"] = 0.306,
			["Gamepad"] = 143,
			["PadDeadzone"] = 0.15,
			["PadCurve"] = 1.7,
			["PadFriction"] = 0.45,
			["Cooldown"] = 0.35,
			["PendingTimeout"] = 2,
			["PickCasts"] = 4,
			["HoverFillTransparency"] = 0.55,
			["Leash"] = 6.12,
			["HoverFill"] = Color3.fromRGB(255, 235, 120),
			["HoverOutline"] = Color3.fromRGB(255, 190, 0)
		},
		["Leap"] = {
			["MaxTime"] = 3.4,
			["FirstHop"] = 0.8,
			["FirstEase"] = 1.45,
			["LaunchHold"] = 0.3,
			["LaunchSlow"] = 0.25,
			["LaunchLift"] = 1.1,
			["TrailScale"] = 0.75,
			["LastHop"] = 0.45,
			["MinHop"] = 0.13,
			["MaxHops"] = 8,
			["ArcBase"] = 7,
			["ArcPerStud"] = 0.12,
			["DrawTime"] = 1.15,
			["CamBack"] = 11,
			["CamUp"] = 3,
			["CamLead"] = 10,
			["ChaseSwing"] = 55,
			["FovPunch"] = 12,
			["Crouch"] = 0.14,
			["Hang"] = 0.26,
			["Warp"] = 0.72,
			["HeroBack"] = 6.4,
			["HeroUp"] = 0.9,
			["HeroSide"] = 6.2,
			["HeroFov"] = 60,
			["AuraScale"] = 0.85,
			["AuraPeak"] = 0.8,
			["FlightAura"] = 0,
			["LandCam"] = {
				8,
				4.5,
				3.4
			},
			["PulseGap"] = 0.13,
			["LaunchKick"] = 24,
			["RocketUntil"] = 0.34,
			["ApexFrom"] = 0.3,
			["ApexYaw"] = {
				80,
				140
			},
			["ApexDist"] = 8.5,
			["ApexDrop"] = 1.4,
			["ApexFov"] = 56,
			["LandStop"] = 0.07,
			["LandHold"] = 0.26
		},
		["Film"] = {
			["PlainTime"] = 9,
			["FirstGrow"] = 0.5,
			["FirstHold"] = 1,
			["StepTime"] = 2,
			["MutationTime"] = 1.5,
			["MaxTime"] = 26,
			["LeapTime"] = 0.55,
			["Antic"] = 0.2,
			["HitTime"] = 0.22,
			["EggHeight"] = 3.6,
			["Fade"] = 0.2,
			["HomeTimeout"] = 2.5,
			["HushRadius"] = 9,
			["HushSpot"] = 2.4,
			["RevealWind"] = 0.5,
			["RevealWindGrow"] = 0.35,
			["TeaseTime"] = 0.45,
			["TeaseGrow"] = 0.5,
			["TeaseWinChance"] = 0.5,
			["DiceCam"] = {
				["Back"] = 16,
				["Side"] = 13,
				["Up"] = 6,
				["Lean"] = 0,
				["Raise"] = 0.3,
				["MinFov"] = 42,
				["MaxFov"] = 72
			},
			["LeapCam"] = {
				["Dist"] = 6.5,
				["Up"] = 2.6,
				["Trail"] = 9,
				["Lead"] = 12
			}
		},
		["ReachLadder"] = {},
		["SlotOdds"] = {
			31.5,
			20.5,
			17.5,
			13,
			7.5,
			5.5
		},
		["Rare"] = {
			{
				23,
				46
			},
			{
				26,
				54
			},
			{
				32,
				71
			},
			{
				33,
				79
			},
			{
				34,
				96
			},
			{
				38,
				106
			},
			{
				42,
				132
			},
			{
				53,
				153
			},
			{
				59,
				171
			},
			{
				64,
				174
			},
			{
				66,
				227
			},
			{
				71,
				233
			},
			{
				79,
				261
			},
			{
				84,
				302
			},
			{
				107,
				359
			},
			{
				121,
				476
			},
			{
				133,
				532
			},
			{
				144,
				588
			},
			{
				156,
				646
			},
			{
				169,
				708
			},
			{
				183,
				776
			}
		},
		["StageCash"] = {
			1.1,
			6.9,
			38.2,
			274,
			1800,
			10200,
			65100,
			472000,
			2600000,
			16800000,
			131000000,
			802000000,
			4400000000,
			32400000000,
			207000000000,
			1100000000000,
			7300000000000,
			47800000000000,
			315000000000000,
			2050000000000000,
			1.34e16
		},
		["Position"] = {
			1,
			1.4,
			2.7,
			3.6,
			6.5,
			10.7,
			13.8,
			26.8
		},
		["MysteryTimes"] = 113,
		["TierOrder"] = {
			"Common",
			"Uncommon",
			"Rare",
			"Epic",
			"Legendary",
			"Mythic",
			"Secret",
			"Ancient",
			"Divine",
			"Ethereal",
			"Cosmic",
			"Eternal",
			"Mystery"
		},
		["TierColors"] = {
			["Common"] = {
				Color3.fromRGB(173, 193, 230),
				Color3.fromRGB(69, 83, 123)
			},
			["Uncommon"] = {
				Color3.fromRGB(83, 252, 99),
				Color3.fromRGB(3, 125, 43)
			},
			["Rare"] = {
				Color3.fromRGB(43, 187, 253),
				Color3.fromRGB(3, 59, 218)
			},
			["Epic"] = {
				Color3.fromRGB(183, 73, 253),
				Color3.fromRGB(87, 3, 198)
			},
			["Legendary"] = {
				Color3.fromRGB(252, 211, 33),
				Color3.fromRGB(233, 99, 3)
			},
			["Mythic"] = {
				Color3.fromRGB(252, 63, 53),
				Color3.fromRGB(147, 3, 11)
			},
			["Secret"] = {
				Color3.fromRGB(99, 99, 121),
				Color3.fromRGB(17, 17, 25)
			},
			["Ancient"] = {
				Color3.fromRGB(237, 193, 128),
				Color3.fromRGB(113, 65, 27)
			},
			["Divine"] = {
				Color3.fromRGB(252, 202, 238),
				Color3.fromRGB(212, 28, 143)
			},
			["Ethereal"] = {
				Color3.fromRGB(239, 225, 253),
				Color3.fromRGB(132, 88, 198)
			},
			["Cosmic"] = {
				Color3.fromRGB(137, 128, 253),
				Color3.fromRGB(35, 3, 113)
			},
			["Eternal"] = {
				Color3.fromRGB(212, 252, 253),
				Color3.fromRGB(3, 137, 183)
			},
			["Mystery"] = {
				Color3.fromRGB(167, 93, 253),
				Color3.fromRGB(29, 9, 55)
			}
		},
		["SlotTiers"] = {
			{
				"Common",
				"Common",
				"Common",
				"Uncommon",
				"Uncommon",
				"Uncommon",
				"Rare",
				"Rare"
			},
			{
				"Common",
				"Common",
				"Uncommon",
				"Uncommon",
				"Uncommon",
				"Rare",
				"Rare",
				"Epic"
			},
			{
				"Common",
				"Uncommon",
				"Uncommon",
				"Uncommon",
				"Rare",
				"Rare",
				"Epic",
				"Epic"
			},
			{
				"Uncommon",
				"Uncommon",
				"Uncommon",
				"Rare",
				"Rare",
				"Epic",
				"Epic",
				"Epic"
			},
			{
				"Uncommon",
				"Uncommon",
				"Rare",
				"Rare",
				"Epic",
				"Epic",
				"Legendary",
				"Legendary"
			},
			{
				"Uncommon",
				"Rare",
				"Rare",
				"Epic",
				"Epic",
				"Legendary",
				"Legendary",
				"Mythic"
			},
			{
				"Rare",
				"Rare",
				"Epic",
				"Epic",
				"Legendary",
				"Legendary",
				"Mythic",
				"Mythic"
			},
			{
				"Rare",
				"Epic",
				"Epic",
				"Legendary",
				"Legendary",
				"Mythic",
				"Mythic",
				"Secret"
			},
			{
				"Epic",
				"Legendary",
				"Legendary",
				"Legendary",
				"Mythic",
				"Mythic",
				"Secret",
				"Secret"
			},
			{
				"Epic",
				"Legendary",
				"Legendary",
				"Mythic",
				"Mythic",
				"Secret",
				"Secret",
				"Ancient"
			},
			{
				"Legendary",
				"Legendary",
				"Mythic",
				"Mythic",
				"Secret",
				"Secret",
				"Ancient",
				"Ancient"
			},
			{
				"Legendary",
				"Mythic",
				"Mythic",
				"Secret",
				"Secret",
				"Ancient",
				"Ancient",
				"Divine"
			},
			{
				"Mythic",
				"Mythic",
				"Secret",
				"Secret",
				"Ancient",
				"Ancient",
				"Divine",
				"Divine"
			},
			{
				"Mythic",
				"Secret",
				"Secret",
				"Ancient",
				"Ancient",
				"Divine",
				"Divine",
				"Ethereal"
			},
			{
				"Secret",
				"Secret",
				"Ancient",
				"Ancient",
				"Divine",
				"Divine",
				"Ethereal",
				"Ethereal"
			},
			{
				"Secret",
				"Ancient",
				"Ancient",
				"Divine",
				"Divine",
				"Ethereal",
				"Ethereal",
				"Cosmic"
			},
			{
				"Ancient",
				"Ancient",
				"Divine",
				"Divine",
				"Ethereal",
				"Ethereal",
				"Cosmic",
				"Cosmic"
			},
			{
				"Ancient",
				"Divine",
				"Divine",
				"Ethereal",
				"Ethereal",
				"Cosmic",
				"Cosmic",
				"Eternal"
			},
			{
				"Divine",
				"Divine",
				"Ethereal",
				"Ethereal",
				"Cosmic",
				"Cosmic",
				"Eternal",
				"Eternal"
			},
			{
				"Divine",
				"Ethereal",
				"Ethereal",
				"Cosmic",
				"Cosmic",
				"Eternal",
				"Eternal",
				"Eternal"
			},
			{
				"Ethereal",
				"Ethereal",
				"Cosmic",
				"Cosmic",
				"Cosmic",
				"Eternal",
				"Eternal",
				"Eternal"
			}
		},
		["StageEmoji"] = {
			"\240\159\154\156",
			"\240\159\140\179",
			"\240\159\143\156\239\184\143",
			"\240\159\140\178",
			"\226\157\132\239\184\143",
			"\240\159\166\129",
			"\240\159\140\139",
			"\240\159\144\184",
			"\240\159\142\131",
			"\240\159\140\153",
			"\226\152\129\239\184\143",
			"\226\154\161",
			"\240\159\141\132",
			"\240\159\141\173",
			"\240\159\146\142",
			"\240\159\143\180\226\128\141\226\152\160\239\184\143",
			"\240\159\144\153",
			"\240\159\140\140",
			"\240\159\142\132",
			"\240\159\148\148",
			"\240\159\154\130"
		},
		["Palette"] = {
			{
				["WallVariant"] = "Universal",
				["Floor"] = {
					{
						49,
						201,
						31
					},
					{
						62,
						177,
						27
					},
					{
						30,
						174,
						7
					}
				},
				["Wall"] = {
					158,
					100,
					70
				},
				["Cap"] = {
					98,
					211,
					32
				},
				["Cave"] = {
					146,
					180,
					204
				},
				["Hud"] = {
					{
						252,
						219,
						99
					},
					{
						211,
						122,
						23
					}
				}
			},
			{
				["Floor"] = {
					{
						111,
						184,
						26
					},
					{
						102,
						183,
						7
					},
					{
						84,
						151,
						6
					}
				},
				["Wall"] = {
					160,
					123,
					92
				},
				["Cap"] = {
					123,
					203,
					29
				},
				["Cave"] = {
					123,
					166,
					170
				},
				["Hud"] = {
					{
						123,
						232,
						103
					},
					{
						23,
						122,
						43
					}
				}
			},
			{
				["Floor"] = {
					{
						251,
						228,
						88
					},
					{
						221,
						212,
						66
					},
					{
						175,
						180,
						45
					}
				},
				["Wall"] = {
					238,
					208,
					151
				},
				["Cap"] = {
					251,
					241,
					72
				},
				["Cave"] = {
					226,
					153,
					63
				},
				["Hud"] = {
					{
						252,
						225,
						148
					},
					{
						202,
						137,
						53
					}
				}
			},
			{
				["Floor"] = {
					{
						29,
						191,
						109
					},
					{
						8,
						190,
						114
					},
					{
						6,
						156,
						105
					}
				},
				["Wall"] = {
					168,
					132,
					98
				},
				["Cap"] = {
					32,
					206,
					67
				},
				["Cave"] = {
					122,
					177,
					122
				},
				["Hud"] = {
					{
						73,
						222,
						128
					},
					{
						3,
						102,
						63
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						140,
						220,
						251
					},
					{
						111,
						180,
						221
					},
					{
						83,
						137,
						180
					}
				},
				["Wall"] = {
					131,
					213,
					251
				},
				["Cap"] = {
					203,
					242,
					251
				},
				["Cave"] = {
					98,
					196,
					239
				},
				["Hud"] = {
					{
						207,
						241,
						253
					},
					{
						93,
						153,
						228
					}
				}
			},
			{
				["Floor"] = {
					{
						251,
						224,
						10
					},
					{
						211,
						205,
						8
					},
					{
						164,
						173,
						7
					}
				},
				["Wall"] = {
					217,
					174,
					118
				},
				["Cap"] = {
					174,
					197,
					31
				},
				["Cave"] = {
					204,
					150,
					63
				},
				["Hud"] = {
					{
						252,
						193,
						103
					},
					{
						197,
						98,
						23
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						161,
						73,
						49
					},
					{
						135,
						63,
						34
					},
					{
						110,
						56,
						23
					}
				},
				["Wall"] = {
					118,
					81,
					99
				},
				["Cap"] = {
					203,
					105,
					28
				},
				["Cave"] = {
					146,
					103,
					140
				},
				["Hud"] = {
					{
						252,
						127,
						53
					},
					{
						147,
						22,
						3
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						126,
						170,
						26
					},
					{
						106,
						171,
						7
					},
					{
						75,
						140,
						6
					}
				},
				["Wall"] = {
					169,
					149,
					72
				},
				["Cap"] = {
					151,
					197,
					31
				},
				["Cave"] = {
					163,
					182,
					92
				},
				["Hud"] = {
					{
						167,
						202,
						93
					},
					{
						73,
						102,
						33
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						138,
						48,
						234
					},
					{
						126,
						30,
						196
					},
					{
						113,
						17,
						161
					}
				},
				["Wall"] = {
					138,
					91,
					188
				},
				["Cap"] = {
					177,
					92,
					251
				},
				["Cave"] = {
					175,
					129,
					221
				},
				["Hud"] = {
					{
						173,
						122,
						253
					},
					{
						63,
						22,
						123
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						39,
						175,
						212
					},
					{
						23,
						133,
						177
					},
					{
						12,
						95,
						146
					}
				},
				["Wall"] = {
					81,
					136,
					178
				},
				["Cap"] = {
					102,
					228,
					242
				},
				["Cave"] = {
					132,
					196,
					229
				},
				["Hud"] = {
					{
						177,
						193,
						212
					},
					{
						63,
						72,
						93
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						134,
						235,
						196
					},
					{
						103,
						197,
						167
					},
					{
						77,
						162,
						142
					}
				},
				["Wall"] = {
					189,
					163,
					242
				},
				["Cap"] = {
					189,
					251,
					159
				},
				["Cave"] = {
					201,
					182,
					251
				},
				["Hud"] = {
					{
						252,
						229,
						158
					},
					{
						193,
						133,
						43
					}
				}
			},
			{
				["Floor"] = {
					{
						251,
						206,
						10
					},
					{
						221,
						199,
						9
					},
					{
						180,
						177,
						7
					}
				},
				["Wall"] = {
					228,
					178,
					132
				},
				["Cap"] = {
					251,
					230,
					66
				},
				["Cave"] = {
					126,
					195,
					231
				},
				["Hud"] = {
					{
						252,
						102,
						103
					},
					{
						167,
						2,
						43
					}
				}
			},
			{
				["Floor"] = {
					{
						118,
						203,
						59
					},
					{
						84,
						170,
						41
					},
					{
						65,
						167,
						31
					}
				},
				["Wall"] = {
					205,
					170,
					159
				},
				["Cap"] = {
					153,
					211,
					97
				},
				["Cave"] = {
					165,
					177,
					215
				},
				["Hud"] = {
					{
						252,
						193,
						230
					},
					{
						223,
						98,
						166
					}
				}
			},
			{
				["Floor"] = {
					{
						251,
						161,
						218
					},
					{
						242,
						142,
						203
					},
					{
						227,
						123,
						188
					}
				},
				["Wall"] = {
					197,
					112,
					165
				},
				["Cap"] = {
					251,
					199,
					234
				},
				["Cave"] = {
					161,
					214,
					251
				},
				["Hud"] = {
					{
						252,
						157,
						223
					},
					{
						217,
						62,
						158
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						179,
						64,
						241
					},
					{
						161,
						43,
						202
					},
					{
						141,
						27,
						166
					}
				},
				["Wall"] = {
					169,
					104,
					208
				},
				["Cap"] = {
					205,
					107,
					251
				},
				["Cave"] = {
					165,
					127,
					243
				},
				["Hud"] = {
					{
						167,
						252,
						208
					},
					{
						3,
						147,
						128
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						20,
						239,
						210
					},
					{
						8,
						200,
						192
					},
					{
						7,
						160,
						165
					}
				},
				["Wall"] = {
					69,
					198,
					219
				},
				["Cap"] = {
					79,
					209,
					167
				},
				["Cave"] = {
					97,
					215,
					234
				},
				["Hud"] = {
					{
						73,
						202,
						253
					},
					{
						3,
						92,
						198
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						29,
						54,
						234
					},
					{
						14,
						21,
						196
					},
					{
						14,
						6,
						161
					}
				},
				["Wall"] = {
					74,
					92,
					201
				},
				["Cap"] = {
					78,
					100,
					251
				},
				["Cave"] = {
					86,
					119,
					240
				},
				["Hud"] = {
					{
						63,
						122,
						228
					},
					{
						13,
						22,
						99
					}
				}
			},
			{
				["WallT"] = 0.75,
				["Floor"] = {
					{
						66,
						212,
						179
					},
					{
						46,
						177,
						159
					},
					{
						31,
						146,
						139
					}
				},
				["Wall"] = {
					125,
					158,
					211
				},
				["Cap"] = {
					127,
					236,
					155
				},
				["Cave"] = {
					149,
					183,
					237
				},
				["Hud"] = {
					{
						127,
						157,
						253
					},
					{
						43,
						52,
						168
					}
				}
			},
			{
				["WallT"] = 0.8,
				["Floor"] = {
					{
						243,
						249,
						255
					},
					{
						226,
						238,
						252
					},
					{
						208,
						225,
						247
					}
				},
				["Wall"] = {
					178,
					102,
					58
				},
				["Cap"] = {
					255,
					255,
					255
				},
				["Cave"] = {
					222,
					38,
					52
				},
				["Hud"] = {
					{
						255,
						96,
						96
					},
					{
						170,
						0,
						30
					}
				}
			},
			{
				["WallT"] = 0.78,
				["Floor"] = {
					{
						122,
						176,
						236
					},
					{
						104,
						158,
						226
					},
					{
						88,
						140,
						214
					}
				},
				["Wall"] = {
					108,
					86,
					156
				},
				["Cap"] = {
					244,
					249,
					255
				},
				["Cave"] = {
					236,
					178,
					64
				},
				["Hud"] = {
					{
						255,
						214,
						110
					},
					{
						176,
						92,
						20
					}
				}
			},
			{
				["WallT"] = 0.76,
				["Floor"] = {
					{
						165,
						208,
						255
					},
					{
						123,
						191,
						255
					},
					{
						148,
						181,
						255
					}
				},
				["Wall"] = {
					75,
					58,
					160
				},
				["Cap"] = {
					237,
					250,
					255
				},
				["Cave"] = {
					255,
					190,
					39
				},
				["Hud"] = {
					{
						164,
						224,
						255
					},
					{
						125,
						68,
						242
					}
				}
			}
		}
	}
	GameData.Config["FieldConfig"].Locals = {
		["v_u_6"] = {
			{
				0,
				126
			},
			{
				27,
				150.5
			},
			{
				712,
				248.5
			},
			{
				3300,
				346.5
			},
			{
				14200,
				444.5
			},
			{
				54700,
				542.5
			},
			{
				219000,
				640.5
			},
			{
				688000,
				738.5
			},
			{
				2300000,
				836.5
			},
			{
				11000000,
				934.5
			},
			{
				36000000,
				1032.5
			},
			{
				182000000,
				1130.5
			},
			{
				822000000,
				1228.5
			},
			{
				3200000000,
				1326.5
			},
			{
				13900000000,
				1424.5
			},
			{
				71100000000,
				1522.5
			},
			{
				329000000000,
				1620.5
			},
			{
				676000000000,
				1694
			},
			{
				2100000000000,
				1718.5
			},
			{
				3600000000000,
				1792
			}
		},
		["v_u_7"] = {
			{
				9400000000000,
				1816.5
			},
			{
				23000000000000,
				1890
			}
		},
		["v_u_8"] = {
			{
				59000000000000,
				1914.5
			},
			{
				145000000000000,
				1988
			}
		},
		["v_u_9"] = {
			{
				51000000000000,
				1914.5
			},
			{
				90000000000000,
				1988
			}
		},
		["v_u_10"] = {
			{
				228000000000000,
				2012.5
			},
			{
				400000000000000,
				2086
			}
		}
	}
	GameData.Config["FilmSkipConfig"] = {
		["Rate"] = 24,
		["CoverIn"] = 0.1,
		["CoverOut"] = 0.18,
		["CoverHold"] = 0.35,
		["ArmDelay"] = 0.45,
		["ContinueGuard"] = 0.6,
		["MaxSkip"] = 15,
		["ServerMin"] = 3,
		["DisplayOrder"] = 150,
		["PromptY"] = 0.95,
		["PromptSize"] = 34,
		["PromptStroke"] = 4,
		["BreatheSpeed"] = 3.6,
		["BreatheDepth"] = 0.4,
		["SecretFlag"] = "SecretFilmSeen",
		["Text"] = {
			["Pad"] = "TO SKIP",
			["Touch"] = "TAP TO SKIP",
			["Mouse"] = "CLICK TO SKIP",
			["Skipping"] = "SKIPPING..."
		},
		["KeyNames"] = {
			"ButtonA",
			"ButtonX",
			"ButtonR2",
			"Return",
			"Space"
		},
		["InputNames"] = {
			"MouseButton1",
			"Touch"
		}
	}
	GameData.Config["ForgeConfig"] = {
		["Lobby"] = "Lobby",
		["Model"] = "Forge",
		["Spot"] = CFrame.new(92, 1, 9),
		["Keeper"] = CFrame.new(-7.5, 1, -1.5) * CFrame.Angles(0, -0.3141592653589793, 0),
		["Cauldron"] = CFrame.new(1.5, 0, -1),
		["SignAt"] = CFrame.new(9.5, 0, 1),
		["KeeperTemplate"] = {
			"Assets",
			"Krampus",
			"Keeper"
		},
		["KeeperTag"] = "KrampusKeeper",
		["ForgeTag"] = "CursedForge",
		["SignTag"] = "ForgeSign",
		["TalkedAttr"] = "KrampusTalked",
		["Prompt"] = {
			["Name"] = "ForgePrompt",
			["Action"] = "Talk",
			["Object"] = "Cursed Forge",
			["Distance"] = 12,
			["Hold"] = 0
		},
		["ServerReach"] = 34,
		["Cooldown"] = 2.4,
		["Coal"] = 500,
		["MoneyMinutes"] = 15,
		["Anims"] = {
			"ChainedIdle",
			"Talk",
			"Dunk"
		},
		["Boards"] = {
			"Sign",
			"Timer",
			"Board"
		},
		["LiquidNames"] = {
			"Liquid",
			"cauldron_glow2"
		},
		["HandNames"] = {
			"handL",
			"handR",
			"HandL",
			"HandR"
		},
		["HeadNames"] = {
			"head",
			"Head"
		},
		["CurseSpot"] = {
			["Front"] = 4.2,
			["Right"] = 4.4
		},
		["Name"] = "Krampus",
		["Sub"] = {
			["Open"] = "Curse your animals",
			["Locked"] = "Reach "
		},
		["Sign"] = {
			["Title"] = "CURSED FORGE",
			["Ends"] = "ENDS IN "
		},
		["Colors"] = {
			["Curse"] = Color3.fromRGB(176, 52, 236),
			["Ember"] = Color3.fromRGB(255, 84, 60),
			["Deep"] = Color3.fromRGB(44, 0, 72),
			["Coal"] = Color3.fromRGB(46, 40, 52),
			["Boost"] = Color3.fromRGB(205, 70, 255),
			["Brew"] = Color3.fromRGB(128, 30, 210),
			["BrewDeep"] = Color3.fromRGB(64, 6, 118),
			["BrewLight"] = Color3.fromRGB(118, 24, 220),
			["BrewFoam"] = Color3.fromRGB(160, 48, 226)
		},
		["BrewGlow"] = {
			["Fill"] = 0.22,
			["Dunk"] = 1.5,
			["Brew"] = 1.05,
			["Pulse"] = 0.35,
			["Cursed"] = 1.7,
			["Range"] = 12,
			["Spark"] = 0.05
		},
		["Boil"] = {
			["Lift"] = 0.04,
			["Sink"] = 0.02,
			["Min"] = 0.3,
			["Cell"] = 0.25,
			["Period"] = 0.8,
			["Rise"] = 0.85,
			["Bubbles"] = {
				{
					["R"] = 0.5,
					["A"] = 20,
					["P"] = 0
				},
				{
					["R"] = 0.28,
					["A"] = 150,
					["P"] = 0.38
				},
				{
					["R"] = 0.58,
					["A"] = 240,
					["P"] = 0.7
				},
				{
					["R"] = 0.1,
					["A"] = 300,
					["P"] = 0.18
				},
				{
					["R"] = 0.55,
					["A"] = 100,
					["P"] = 0.55
				},
				{
					["R"] = 0.45,
					["A"] = 330,
					["P"] = 0.86
				}
			}
		},
		["Film"] = {
			["HideMax"] = 9,
			["Hard"] = 10,
			["Soft"] = 0.6,
			["Hidden"] = 0.25,
			["Bias"] = 0.08,
			["Bars"] = 0.11,
			["Margin"] = 0.9,
			["FovFrom"] = 46,
			["FovTo"] = 44,
			["Views"] = {
				{
					["Yaw"] = 38,
					["Pitch"] = 8
				},
				{
					["Yaw"] = 38,
					["Pitch"] = 16
				},
				{
					["Yaw"] = 24,
					["Pitch"] = 10
				},
				{
					["Yaw"] = 52,
					["Pitch"] = 10
				},
				{
					["Yaw"] = 24,
					["Pitch"] = 18
				},
				{
					["Yaw"] = 52,
					["Pitch"] = 18
				},
				{
					["Yaw"] = 10,
					["Pitch"] = 12
				},
				{
					["Yaw"] = 38,
					["Pitch"] = 26
				},
				{
					["Yaw"] = 64,
					["Pitch"] = 14
				},
				{
					["Yaw"] = 10,
					["Pitch"] = 22
				},
				{
					["Yaw"] = 12,
					["Pitch"] = 12,
					["Flip"] = true
				},
				{
					["Yaw"] = 26,
					["Pitch"] = 14,
					["Flip"] = true
				},
				{
					["Yaw"] = 26,
					["Pitch"] = 24,
					["Flip"] = true
				}
			},
			["Land"] = {
				2.6,
				3.4,
				4.3
			},
			["LandTurns"] = {
				0,
				40,
				-40,
				80,
				-80
			},
			["Nudge"] = {
				0.8,
				1.6,
				2.4
			},
			["NudgeTurns"] = {
				0,
				45,
				-45,
				90,
				-90,
				135,
				-135,
				180
			},
			["Body"] = {
				["Radius"] = 1.05,
				["Height"] = 5.2
			},
			["Keep"] = {
				"cauldron",
				"liquid",
				"fire",
				"base",
				"block",
				"sign",
				"timer",
				"board",
				"chain",
				"link",
				"hearth",
				"keeper",
				"humanoidrootpart"
			}
		},
		["Texts"] = {
			["NoCoal"] = "Not enough Cursed Coal!",
			["NotYours"] = "That animal is gone!",
			["NotEligible"] = "Krampus can\'t curse this one!",
			["Already"] = "Already CURSED!",
			["Closed"] = "The forge is cold right now!",
			["Busy"] = "Wait for the cauldron!",
			["Far"] = "Get closer to the forge!",
			["Cursed"] = "CURSED! x15 MONEY",
			["Failed"] = "NOT THIS TIME",
			["Claimed"] = "CLAIMED!",
			["NotReady"] = "Curse more animals first!",
			["Soon"] = "Coming soon!",
			["BoostReady"] = "Your next curse uses 2x CHANCE!",
			["Restricted"] = "Not available for your account",
			["Locked"] = "Reach "
		},
		["FilmSteps"] = {
			["Swing"] = 0.35,
			["Dunk"] = 0.9,
			["Chance"] = 1.45,
			["Cursing"] = 2.05,
			["Result"] = 2.55,
			["Rest"] = 0.3,
			["TitleOut"] = 0.15
		},
		["Window"] = {
			["Margin"] = 0.016,
			["MinPad"] = 6,
			["MinW"] = 0.45,
			["MinH"] = 0.55,
			["Span"] = 0.6,
			["MaxBlocks"] = 8,
			["Side"] = 0.25,
			["Regrow"] = 0.02
		},
		["Even"] = {
			["Slack"] = 1.06,
			["Wrap"] = 9
		},
		["Rise"] = {
			["Height"] = 3.6,
			["Lift"] = 0.6,
			["Up"] = 2.6,
			["Forward"] = 2,
			["Head"] = 0.2
		}
	}
	GameData.Config["FreeGiftConfig"] = {
		["Panel"] = "FreeGiftWindow",
		["OldPanel"] = "GroupRewards",
		["GroupId"] = 416799718,
		["GroupCache"] = 8,
		["Source"] = "FreeGift",
		["Seconds"] = 600,
		["Boosts"] = {
			{
				["Kind"] = "Cash",
				["Mult"] = 2
			},
			{
				["Kind"] = "Range",
				["Mult"] = 2
			}
		},
		["CloseDelay"] = 1.2,
		["CloseRange"] = 20,
		["Title"] = "Free Gift",
		["Tag"] = "~ ONE-TIME GIFT ~",
		["Amount"] = "2X MONEY + 2X RANGE!",
		["Sub"] = "10 MIN \226\128\162 TIMER RUNS OFFLINE",
		["Celebrate"] = {
			["Title"] = "FREE GIFT CLAIMED!",
			["Sub"] = "2X CASH + 2X RANGE FOR 10 MIN!",
			["Active"] = "2X CASH + 2X RANGE \226\128\162 %d:%02d LEFT",
			["Confetti"] = 80,
			["Hold"] = 1.6
		},
		["ClaimText"] = "Check & Claim!",
		["ClaimedText"] = "CLAIMED!",
		["ChestReadyText"] = "Community gift",
		["ChestClaimedText"] = "Claimed!",
		["Icons"] = {
			["Gift"] = "rbxassetid://98199297287691",
			["Heart"] = "rbxassetid://134230087530536",
			["Star"] = "rbxassetid://107918052306301",
			["Friends"] = "rbxassetid://120163921390949",
			["Check"] = "rbxassetid://102745160459270",
			["Rays"] = "rbxassetid://83723648010668",
			["Cash"] = "rbxassetid://73218692593283",
			["Range"] = "rbxassetid://133290519559416"
		},
		["Colors"] = {
			["Header"] = {
				Color3.fromRGB(200, 255, 150),
				Color3.fromRGB(100, 225, 70)
			},
			["Tag"] = {
				Color3.fromRGB(255, 120, 120)
			},
			["Amount"] = {
				Color3.fromRGB(225, 255, 195)
			},
			["Sub"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["Claim"] = {
				Color3.fromRGB(200, 255, 60)
			},
			["Claimed"] = {
				Color3.fromRGB(146, 146, 156)
			},
			["Close"] = {
				Color3.fromRGB(255, 130, 125)
			},
			["Confetti"] = {
				Color3.fromRGB(255, 215, 70),
				Color3.fromRGB(180, 92, 255),
				Color3.fromRGB(90, 220, 255),
				Color3.fromRGB(90, 230, 110),
				Color3.fromRGB(255, 255, 255)
			}
		},
		["Steps"] = {
			{
				["Key"] = "Community",
				["Title"] = "Join & claim gift!",
				["Colors"] = {
					Color3.fromRGB(110, 214, 255)
				}
			}
		},
		["Text"] = {
			["Checking"] = "Checking...",
			["Verifying"] = "Checking membership...",
			["Joining"] = "Confirming membership...",
			["Verified"] = "Membership confirmed!",
			["Retry"] = "Retry group check",
			["Confirming"] = "Waiting for Roblox to confirm. Try again shortly.",
			["Unavailable"] = "Can\'t check membership right now. Try again.",
			["Group"] = "Join the community to claim!",
			["Again"] = "Please try again in a moment.",
			["Claimed"] = "One-time gift already claimed",
			["TimeLeft"] = "%d:%02d LEFT \226\128\162 RUNS OFFLINE",
			["Ended"] = "BOOSTS ENDED"
		},
		["Look"] = {
			["Width"] = 680,
			["Height"] = 548,
			["Margin"] = 40,
			["ExtraHeight"] = 80,
			["Z"] = 2,
			["Pad"] = 24,
			["CompactBelow"] = 520,
			["CompactMargin"] = 14,
			["RaySpeed"] = 24,
			["Position"] = UDim2.fromScale(0.5, 0.5),
			["Header"] = {
				["Icon"] = 94,
				["IconX"] = 58,
				["TitleLeft"] = 114,
				["TitleWidth"] = 440,
				["Colors"] = {
					Color3.fromRGB(150, 240, 96)
				}
			},
			["Step"] = {
				["Top"] = 102,
				["Height"] = 74,
				["Gap"] = 12,
				["Number"] = 50,
				["NumberX"] = 42,
				["Icon"] = 58,
				["IconX"] = 106,
				["TextX"] = 146,
				["TextSize"] = 36,
				["Tick"] = 58,
				["TickRight"] = 44,
				["Hover"] = 1.02,
				["Down"] = 0.97,
				["NumberColors"] = {
					Color3.fromRGB(255, 240, 130)
				}
			}
		}
	}
	GameData.Config["FtueConfig"] = {
		["FirstCatch"] = {
			["Sz"] = 3,
			["MU"] = "Gold"
		}
	}
	GameData.Config["GamepadConfig"] = {
		["Poll"] = 0.1,
		["FocusDelay"] = 0.12,
		["FocusPatience"] = 1.5,
		["Regrab"] = 0.5,
		["RevealMargin"] = 12,
		["RevealTime"] = 0.18,
		["RowSnap"] = 24,
		["ScrollSpeed"] = 1100,
		["ScrollDeadzone"] = 0.25,
		["PageFraction"] = 0.85,
		["StickPress"] = 0.6,
		["StickRelease"] = 0.3,
		["Repeat"] = {
			["Delay"] = 0.35,
			["Every"] = 0.09
		},
		["SliderStep"] = 0.1,
		["FullScreen"] = 0.9,
		["Quick"] = {
			["DPadLeft"] = "Shop",
			["DPadUp"] = "Index",
			["DPadRight"] = "Animals",
			["DPadDown"] = "Settings"
		},
		["Windows"] = {
			["Shop"] = {
				["Panel"] = "Shop",
				["Hud"] = "Sidebar"
			},
			["Index"] = {
				["Panel"] = "IndexUI",
				["Hud"] = "Sidebar"
			},
			["Animals"] = {
				["Panel"] = "MyAnimals",
				["Hud"] = "SideMenus"
			},
			["Settings"] = {
				["Panel"] = "Settings",
				["Icon"] = "WANG_Settings",
				["Hud"] = "Sidebar"
			}
		},
		["Badges"] = {
			{
				["Key"] = "DPadLeft",
				["Path"] = {
					"Sidebar",
					"Tiles",
					"Shop"
				}
			},
			{
				["Key"] = "DPadUp",
				["Path"] = {
					"Sidebar",
					"Tiles",
					"Index"
				}
			},
			{
				["Key"] = "DPadRight",
				["Path"] = {
					"SideMenus",
					"Rail",
					"Animals"
				}
			}
		},
		["HudEntry"] = {
			{
				"Sidebar",
				"Tiles",
				"Shop"
			},
			{
				"Sidebar",
				"Tiles",
				"Index"
			},
			{
				"SideMenus",
				"Rail",
				"Animals"
			},
			{
				"Hotbar",
				"Bar",
				"Slots",
				"Slot1",
				"Button"
			},
			{
				"StarterBadge",
				"Badge",
				"Pulse",
				"Open"
			}
		},
		["ForceSelectable"] = {
			["WANG_PetIndexHitbox"] = true,
			["WANG_CategoryHitbox"] = true,
			["WANG_ClickArea"] = true,
			["WANG_InventoryHitbox"] = true
		},
		["NeverSelect"] = {
			["Dim"] = true
		},
		["CloseNames"] = {
			["close"] = true,
			["closebutton"] = true,
			["closebuttonframe"] = true,
			["closebtn"] = true,
			["exit"] = true,
			["exitbutton"] = true,
			["wangexithitbox"] = true,
			["minimize"] = true,
			["minimizebutton"] = true,
			["x"] = true
		},
		["Hint"] = {
			["Order"] = 60,
			["Height"] = 34,
			["Glyph"] = 30,
			["Text"] = 24,
			["Bottom"] = 10,
			["Select"] = "SELECT",
			["Close"] = "CLOSE",
			["Back"] = "BACK",
			["Page"] = "PAGE"
		},
		["Names"] = {
			["Xbox"] = {
				["ButtonA"] = "A",
				["ButtonB"] = "B",
				["ButtonX"] = "X",
				["ButtonY"] = "Y",
				["ButtonL1"] = "LB",
				["ButtonR1"] = "RB",
				["ButtonL2"] = "LT",
				["ButtonR2"] = "RT",
				["ButtonL3"] = "LS",
				["ButtonR3"] = "RS",
				["ButtonSelect"] = "VIEW",
				["ButtonStart"] = "MENU",
				["DPadLeft"] = "LEFT",
				["DPadRight"] = "RIGHT",
				["DPadUp"] = "UP",
				["DPadDown"] = "DOWN",
				["Thumbstick1"] = "L-STICK",
				["Thumbstick2"] = "R-STICK"
			},
			["PlayStation"] = {
				["ButtonA"] = "CROSS",
				["ButtonB"] = "CIRCLE",
				["ButtonX"] = "SQUARE",
				["ButtonY"] = "TRIANGLE",
				["ButtonL1"] = "L1",
				["ButtonR1"] = "R1",
				["ButtonL2"] = "L2",
				["ButtonR2"] = "R2",
				["ButtonL3"] = "L3",
				["ButtonR3"] = "R3",
				["ButtonSelect"] = "TOUCHPAD",
				["ButtonStart"] = "OPTIONS",
				["DPadLeft"] = "LEFT",
				["DPadRight"] = "RIGHT",
				["DPadUp"] = "UP",
				["DPadDown"] = "DOWN",
				["Thumbstick1"] = "L-STICK",
				["Thumbstick2"] = "R-STICK"
			}
		}
	}
	GameData.Config["GiftConfig"] = {
		["Panel"] = "GiftWindow",
		["PendingSeconds"] = 600,
		["PaidHold"] = 120,
		["InboxStore"] = "GiftInbox_v1",
		["InboxMax"] = 40,
		["HistoryMax"] = 200,
		["Announce"] = true,
		["NoGift"] = {
			["OfflineX2"] = true
		},
		["KindOrder"] = {
			"Christmas",
			"Scaled",
			"Rainbow",
			"Lucky",
			"Dice",
			"Money",
			"Range"
		},
		["Title"] = "Gift",
		["Ask"] = "Who should get your gift?",
		["Empty"] = "Nobody else is here yet!",
		["PickFor"] = "Gift for %s",
		["Pick"] = "SEND GIFT!",
		["Icon"] = "rbxassetid://98199297287691",
		["CashIcon"] = "rbxassetid://73218692593283",
		["Text"] = {
			["Received"] = "%s gifted you %s!",
			["Sent"] = "You gifted %s to %s!",
			["SentLater"] = "Gift sent! %s gets %s on their next join.",
			["Announce"] = "%s gifted %s to %s!",
			["Self"] = "You can\'t gift yourself!",
			["Gone"] = "That player left the server!",
			["Loading"] = "That player is still loading, try again!",
			["NotGiftable"] = "This item can\'t be gifted.",
			["TargetRestricted"] = "This item can\'t be gifted to this player.",
			["Region"] = "Gifts to this player aren\'t available in your region.",
			["Max"] = "%s already has the max of these!",
			["Busy"] = "Your last gift is still on its way!",
			["Unknown"] = "Something went wrong, try again!",
			["Unavailable"] = "Gifts open soon!",
			["Ended"] = "This egg is no longer available!",
			["MaxShort"] = "MAX",
			["NotForThem"] = "N/A"
		},
		["Colors"] = {
			["Header"] = {
				Color3.fromRGB(110, 230, 255),
				Color3.fromRGB(0, 135, 255)
			},
			["Gift"] = {
				Color3.fromRGB(110, 230, 255)
			},
			["Buy"] = {
				Color3.fromRGB(170, 250, 90)
			},
			["Off"] = {
				Color3.fromRGB(146, 146, 156)
			},
			["Close"] = {
				Color3.fromRGB(255, 130, 125)
			},
			["Back"] = {
				Color3.fromRGB(205, 214, 232)
			},
			["Row"] = Color3.fromRGB(14, 17, 22),
			["Empty"] = Color3.fromRGB(210, 210, 222),
			["Sub"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["Name"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["Handle"] = Color3.fromRGB(160, 176, 205)
		}
	}
	GameData.Config["HatchShowConfig"] = {
		["Colors"] = {
			["SkyTop"] = Color3.fromRGB(7, 9, 28),
			["SkyMid"] = Color3.fromRGB(30, 26, 70),
			["Horizon"] = Color3.fromRGB(78, 50, 112),
			["Haze"] = Color3.fromRGB(16, 12, 34),
			["Star"] = Color3.fromRGB(236, 240, 255),
			["Moon"] = Color3.fromRGB(232, 238, 255),
			["MoonGlow"] = Color3.fromRGB(150, 172, 255),
			["City"] = Color3.fromRGB(14, 15, 32),
			["Ground"] = Color3.fromRGB(10, 11, 22),
			["Deck"] = Color3.fromRGB(66, 46, 42),
			["Dais"] = Color3.fromRGB(92, 96, 116),
			["DaisRing"] = Color3.fromRGB(56, 58, 84),
			["Roof"] = Color3.fromRGB(46, 52, 74),
			["RoofDark"] = Color3.fromRGB(34, 38, 58),
			["Ridge"] = Color3.fromRGB(128, 40, 58),
			["Stone"] = Color3.fromRGB(112, 114, 126),
			["StoneDark"] = Color3.fromRGB(78, 80, 94),
			["Lantern"] = Color3.fromRGB(255, 178, 96),
			["Window"] = Color3.fromRGB(255, 186, 104),
			["Petal"] = Color3.fromRGB(255, 176, 214),
			["Ember"] = Color3.fromRGB(255, 150, 72),
			["Moonlight"] = Color3.fromRGB(196, 210, 255),
			["Fill"] = Color3.fromRGB(176, 160, 255),
			["Hero"] = Color3.fromRGB(222, 228, 255),
			["Violet"] = Color3.fromRGB(180, 92, 255),
			["Gold"] = Color3.fromRGB(255, 212, 64),
			["Crimson"] = Color3.fromRGB(255, 55, 125),
			["Cyan"] = Color3.fromRGB(80, 225, 255),
			["Smoke"] = Color3.fromRGB(58, 44, 72)
		},
		["Spectrum"] = {
			Color3.fromRGB(255, 60, 120),
			Color3.fromRGB(255, 150, 40),
			Color3.fromRGB(255, 225, 60),
			Color3.fromRGB(80, 230, 110),
			Color3.fromRGB(70, 200, 255),
			Color3.fromRGB(80, 110, 255),
			Color3.fromRGB(180, 92, 255)
		},
		["Grade"] = {
			["Night"] = {
				["Saturation"] = -0.08,
				["Contrast"] = 0.14,
				["Brightness"] = -0.03,
				["TintColor"] = Color3.fromRGB(214, 222, 255)
			},
			["Charge"] = {
				["Saturation"] = -0.42,
				["Contrast"] = 0.26,
				["Brightness"] = -0.09,
				["TintColor"] = Color3.fromRGB(206, 196, 255)
			},
			["Hush"] = {
				["Saturation"] = -0.9,
				["Contrast"] = 0.4,
				["Brightness"] = -0.1,
				["TintColor"] = Color3.fromRGB(235, 235, 255)
			},
			["Flood"] = {
				["Saturation"] = 0.42,
				["Contrast"] = 0.18,
				["Brightness"] = 0.03,
				["TintColor"] = Color3.fromRGB(255, 250, 240)
			},
			["Reveal"] = {
				["Saturation"] = 0.12,
				["Contrast"] = 0.1,
				["Brightness"] = 0.02,
				["TintColor"] = Color3.fromRGB(255, 250, 244)
			}
		},
		["Light"] = {
			["ClockTime"] = 14,
			["GeographicLatitude"] = 41.7,
			["Brightness"] = 1.3,
			["ExposureCompensation"] = 0.15,
			["EnvironmentDiffuseScale"] = 0,
			["EnvironmentSpecularScale"] = 0,
			["Ambient"] = Color3.fromRGB(100, 104, 140),
			["OutdoorAmbient"] = Color3.fromRGB(100, 104, 140),
			["ColorShift_Top"] = Color3.fromRGB(186, 198, 255),
			["ColorShift_Bottom"] = Color3.fromRGB(52, 44, 84)
		},
		["Stage"] = {
			["Ground"] = -0.5,
			["Deck"] = 15,
			["Dais"] = 3.4,
			["Moon"] = Vector3.new(-30, 42, 96),
			["MoonSize"] = 34,
			["City"] = -34,
			["RowW"] = 2.2,
			["RowDrop"] = 0.62,
			["Variant"] = "Studs",
			["Lanterns"] = {
				Vector3.new(-13, 0, 9),
				Vector3.new(13, 0, 9)
			}
		},
		["Budget"] = {
			["Lite"] = {
				["Rows"] = 3,
				["Skyline"] = 6,
				["Stars"] = 26,
				["Petals"] = 0,
				["Embers"] = 0,
				["Debris"] = 8,
				["Lights"] = false,
				["Shadows"] = false,
				["Impact"] = false,
				["Ghosts"] = 2,
				["Pillar"] = false,
				["Confetti"] = 0.3
			},
			["Low"] = {
				["Rows"] = 4,
				["Skyline"] = 9,
				["Stars"] = 40,
				["Petals"] = 2,
				["Embers"] = 2,
				["Debris"] = 14,
				["Lights"] = false,
				["Shadows"] = false,
				["Impact"] = false,
				["Ghosts"] = 3,
				["Pillar"] = true,
				["Confetti"] = 0.5
			},
			["Mid"] = {
				["Rows"] = 6,
				["Skyline"] = 13,
				["Stars"] = 60,
				["Petals"] = 4,
				["Embers"] = 4,
				["Debris"] = 22,
				["Lights"] = true,
				["Shadows"] = false,
				["Impact"] = true,
				["Ghosts"] = 5,
				["Pillar"] = true,
				["Confetti"] = 0.8
			},
			["High"] = {
				["Rows"] = 8,
				["Skyline"] = 17,
				["Stars"] = 80,
				["Petals"] = 6,
				["Embers"] = 6,
				["Debris"] = 32,
				["Lights"] = true,
				["Shadows"] = true,
				["Impact"] = true,
				["Ghosts"] = 8,
				["Pillar"] = true,
				["Confetti"] = 1
			}
		},
		["Intro"] = {
			["Curtain"] = 0.16,
			["Fall"] = 0.36,
			["FallFrom"] = 52,
			["Rise"] = 0.22,
			["Draw"] = 0.26,
			["Glint"] = 0.25
		},
		["Beat"] = {
			["Ring"] = 2.6,
			["Strike"] = 0.24,
			["Stop"] = 0.05,
			["Width"] = 0.62,
			["Strikes"] = {
				"Slash1",
				"Slash2",
				"FlashCut",
				"Slash3",
				"FlashCut2",
				"Slash6",
				"Slash5"
			},
			["Rolls"] = {
				-12,
				168,
				24,
				62,
				-28,
				150,
				45
			},
			["Shots"] = {
				"shoulder",
				"side",
				"worm",
				"reverse",
				"high",
				"sideFar",
				"wide"
			}
		},
		["Grow"] = {
			["Strike"] = 0.3,
			["Above"] = 1.4,
			["Peak"] = 3
		},
		["Mutation"] = {
			["Flip"] = 0.42,
			["Spiral"] = 0.32,
			["Settle"] = 0.61,
			["Turns"] = 1.25,
			["Strike"] = 0.2
		},
		["Charge"] = {
			["Back"] = 3.2,
			["Dolly"] = 1.1,
			["FovFrom"] = 46,
			["BeatSlow"] = 0.42,
			["BeatFast"] = 0.17
		},
		["Hatch"] = {
			["Cuts"] = 6,
			["Gap"] = 0.05,
			["Land"] = 0.3,
			["Sheathe"] = 0.34,
			["SheatheRate"] = 2.6,
			["Vanish"] = 0.8,
			["Perch"] = 0.55,
			["CutTime"] = 0.08,
			["DetonateGap"] = 0.022
		},
		["Sounds"] = {
			["HatchShing"] = {
				["Id"] = 1837829449,
				["Volume"] = 0.42,
				["Speed"] = 1.06,
				["Cut"] = 1.5
			},
			["HatchDraw"] = {
				["Id"] = 4681191260,
				["Volume"] = 0.55,
				["Speed"] = 1.02
			},
			["HatchClang"] = {
				["Id"] = 9125819216,
				["Volume"] = 0.3,
				["Speed"] = 1.08,
				["Pool"] = 3
			},
			["HatchSaw"] = {
				["Id"] = 8929026459,
				["Volume"] = 0.3,
				["Speed"] = 1.04,
				["Pool"] = 2
			},
			["HatchSword"] = {
				["Id"] = 86812684303392,
				["Volume"] = 0.7,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["HatchClick"] = {
				["Id"] = 9117027976,
				["Volume"] = 1.6,
				["Speed"] = 0.92
			},
			["HatchBlink"] = {
				["Id"] = 89974036761299,
				["Volume"] = 0.32,
				["Speed"] = 1.12,
				["Pool"] = 3
			},
			["HatchSuck"] = {
				["Id"] = 411286671,
				["Volume"] = 0.38,
				["Speed"] = 1.06
			},
			["HatchPoof"] = {
				["Id"] = 9116406151,
				["Volume"] = 1.1,
				["Speed"] = 1
			},
			["HatchWhirr"] = {
				["Id"] = 608509471,
				["Volume"] = 0.42,
				["Speed"] = 1.12
			},
			["HatchBeat"] = {
				["Id"] = 621557962,
				["Volume"] = 0.6,
				["Speed"] = 0.82,
				["Pool"] = 3
			},
			["HatchBeatLow"] = {
				["Id"] = 9125402735,
				["Volume"] = 0.5,
				["Speed"] = 0.9,
				["Pool"] = 3,
				["Cut"] = 1.4
			},
			["HatchBass"] = {
				["Id"] = 9045206449,
				["Volume"] = 0.55,
				["Speed"] = 1,
				["Cut"] = 2.6
			},
			["HatchOrch"] = {
				["Id"] = 18601481435,
				["Volume"] = 0.45,
				["Speed"] = 1
			},
			["HatchWhoosh"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.8,
				["Speed"] = 0.94
			},
			["HatchSwish"] = {
				["Id"] = 9120742716,
				["Volume"] = 0.4,
				["Speed"] = 1.1,
				["Pool"] = 3
			},
			["HatchRiser"] = {
				["Id"] = 9125626602,
				["Volume"] = 0.5,
				["Speed"] = 1.02,
				["Peak"] = 3.1,
				["Cut"] = 3.4
			},
			["HatchNight"] = {
				["Id"] = 179507208,
				["Volume"] = 1.3,
				["Speed"] = 1,
				["Loop"] = true
			},
			["HatchWind"] = {
				["Id"] = 9125742262,
				["Volume"] = 0.3,
				["Speed"] = 0.96,
				["Loop"] = true
			},
			["HatchBlast"] = {
				["Id"] = 104406219115733,
				["Volume"] = 0.42,
				["Speed"] = 0.94
			},
			["HatchStar"] = {
				["Id"] = 4612384643,
				["Volume"] = 0.35,
				["Speed"] = 1.1
			},
			["HatchThunk"] = {
				["Id"] = 4678745096,
				["Volume"] = 0.42,
				["Speed"] = 0.9
			}
		}
	}
	GameData.Config["IndexConfig"] = {
		["SlotPick"] = {
			{
				1,
				1
			},
			{
				1,
				2
			},
			{
				2,
				1
			},
			{
				2,
				2
			},
			{
				3,
				1
			},
			{
				3,
				2
			},
			{
				4,
				1
			},
			{
				5,
				1
			}
		},
		["MysteryPick"] = {
			6,
			1
		},
		["MysteryReward"] = {
			["Kind"] = "Cash",
			["Percent"] = 21
		},
		["ScaledReward"] = {
			["Kind"] = "Range",
			["Percent"] = 19
		},
		["ChristmasReward"] = {
			["Kind"] = "Cash",
			["Percent"] = 20
		},
		["ChristmasColor"] = Color3.fromRGB(225, 35, 55),
		["KrampusReward"] = {
			["Kind"] = "Cash",
			["Percent"] = 20
		},
		["KrampusColor"] = Color3.fromRGB(150, 44, 226),
		["KrampusTier"] = "Krampus",
		["KrampusAnimals"] = {
			"Krampus",
			"ImpKing"
		},
		["MysteryColor"] = Color3.fromRGB(170, 90, 255),
		["ScaledColor"] = Color3.fromRGB(0, 200, 170),
		["Kinds"] = {
			"Cash",
			"Range"
		},
		["Trails"] = {
			["Stage1"] = "MeadowTrail",
			["Stage2"] = "LeafTrail",
			["Stage3"] = "SandTrail",
			["Stage4"] = "PineTrail",
			["Stage5"] = "BlizzardTrail",
			["Stage6"] = "CanyonTrail",
			["Stage7"] = "LavaTrail",
			["Stage8"] = "ToxicTrail",
			["Stage9"] = "StarlightTrail",
			["Stage10"] = "LunarTrail",
			["Stage11"] = "HaloTrail",
			["Stage12"] = "ThunderTrail",
			["Stage13"] = "SporeTrail",
			["Stage14"] = "SprinkleTrail",
			["Stage15"] = "CrystalTrail",
			["Stage16"] = "TreasureTrail",
			["Stage17"] = "AbyssTrail",
			["Stage18"] = "AuroraTrail",
			["Stage19"] = "CandyCaneTrail",
			["Stage20"] = "JingleTrail",
			["Stage21"] = "ToyworksTrail",
			["Mystery"] = "MysticTrail",
			["Scaled"] = "ScaledTrail",
			["Christmas"] = "SnowflakeTrail"
		},
		["Art"] = {
			["Stage1"] = "rbxassetid://124665012274380",
			["Stage2"] = "rbxassetid://92841574375660",
			["Stage3"] = "rbxassetid://104564781097416",
			["Stage4"] = "rbxassetid://96711252706722",
			["Stage5"] = "rbxassetid://84663309020007",
			["Stage6"] = "rbxassetid://128351204967714",
			["Stage7"] = "rbxassetid://71795819795889",
			["Stage8"] = "rbxassetid://104322470098674",
			["Stage9"] = "rbxassetid://82165103055416",
			["Stage10"] = "rbxassetid://107889825318513",
			["Stage11"] = "rbxassetid://97903037376159",
			["Stage12"] = "rbxassetid://117457717970897",
			["Stage13"] = "rbxassetid://72622624558239",
			["Stage14"] = "rbxassetid://101877027052963",
			["Stage15"] = "rbxassetid://139655311884818",
			["Stage16"] = "rbxassetid://85166034405331",
			["Stage17"] = "rbxassetid://139342129670004",
			["Stage18"] = "rbxassetid://101209608919592",
			["Stage19"] = "rbxassetid://117670489492274",
			["Stage20"] = "rbxassetid://106289620648069",
			["Stage21"] = "rbxassetid://102699125322237",
			["Mystery"] = "rbxassetid://110406868678329",
			["Scaled"] = "rbxassetid://117850214156983",
			["Christmas"] = "rbxassetid://124304749228480"
		},
		["Attributes"] = {
			["Cash"] = "IndexCash",
			["Range"] = "IndexRange"
		},
		["KindLabel"] = {
			["Cash"] = "CASH",
			["Range"] = "RANGE"
		},
		["KindColors"] = {
			["Cash"] = {
				Color3.fromRGB(170, 255, 110),
				Color3.fromRGB(60, 205, 40)
			},
			["Range"] = {
				Color3.fromRGB(255, 120, 90),
				Color3.fromRGB(215, 25, 15)
			}
		},
		["ByAnimal"] = {},
		["Sections"] = {},
		["SectionById"] = {},
		["TrailSection"] = {},
		["Total"] = 0,
		["ScaledTierColors"] = {
			Color3.fromRGB(120, 255, 210),
			Color3.fromRGB(0, 120, 110)
		},
		["ChristmasTierColors"] = {
			Color3.fromRGB(255, 90, 100),
			Color3.fromRGB(200, 20, 40)
		},
		["KrampusTierColors"] = {
			Color3.fromRGB(220, 120, 255),
			Color3.fromRGB(120, 20, 190)
		}
	}
	GameData.Config["IndexConfig"].Locals = {
		["v_u_56"] = {
			["Id"] = "Mystery",
			["Name"] = "Mystery",
			["Kind"] = "World",
			["Counted"] = true,
			["Order"] = 0,
			["Animals"] = {}
		},
		["v_u_57"] = {
			["Id"] = "Scaled",
			["Name"] = "Scaling",
			["Kind"] = "Limited",
			["Counted"] = false,
			["Order"] = 0,
			["Animals"] = {}
		},
		["v_u_58"] = {
			["Id"] = "Christmas",
			["Name"] = "Christmas",
			["Kind"] = "Limited",
			["Counted"] = false,
			["Order"] = 0,
			["Animals"] = {}
		},
		["v_u_59"] = {
			["Id"] = "Krampus",
			["Name"] = "Krampus",
			["Kind"] = "Limited",
			["Counted"] = false,
			["Order"] = 0,
			["Animals"] = {}
		},
		["v_u_60"] = {
			["Id"] = "ChristmasPrism",
			["Name"] = "Christmas Prism",
			["Kind"] = "Limited",
			["Counted"] = false,
			["Order"] = 0,
			["Animals"] = {}
		}
	}
	GameData.Config["KrampusAssets"] = {
		["Bundle"] = 79779113555825,
		["Models"] = {
			["Boss"] = "ReplicatedStorage/Assets/Krampus/Boss",
			["Keeper"] = "ReplicatedStorage/Assets/Krampus/Keeper",
			["Imp"] = "ReplicatedStorage/Assets/Krampus/Imp",
			["ImpGold"] = "ReplicatedStorage/Assets/Krampus/ImpGold",
			["ImpThief"] = "ReplicatedStorage/Assets/Krampus/ImpThief",
			["ImpBomber"] = "ReplicatedStorage/Assets/Krampus/ImpBomber",
			["ImpBrute"] = "ReplicatedStorage/Assets/Krampus/ImpBrute",
			["ImpFlyer"] = "ReplicatedStorage/Assets/Krampus/ImpFlyer",
			["KrampusEgg"] = "ReplicatedStorage/Assets/EggModels/Monster/KrampusEgg",
			["ImpKingEgg"] = "ReplicatedStorage/Assets/EggModels/Monster/ImpKingEgg",
			["PetKrampus"] = "ReplicatedStorage/Assets/AnimalModels/Krampus",
			["PetImpKing"] = "ReplicatedStorage/Assets/AnimalModels/ImpKing",
			["Lair"] = "ServerStorage/EventContent/Krampus/Lair",
			["Forge"] = "ServerStorage/EventContent/Krampus/Forge"
		},
		["Heights"] = {
			["Boss"] = 60,
			["Keeper"] = 14,
			["Imp"] = 4.6,
			["ImpGold"] = 4.6,
			["ImpThief"] = 4.6,
			["ImpBomber"] = 4.6,
			["ImpFlyer"] = 7,
			["ImpBrute"] = 9,
			["KrampusEgg"] = 6,
			["ImpKingEgg"] = 6
		},
		["Rig"] = {
			["Root"] = "HumanoidRootPart",
			["Boss"] = {
				["Head"] = "head",
				["Jaw"] = "jaw",
				["Sack"] = "sack",
				["SackMouth"] = "sackMouth",
				["HandL"] = "handL",
				["HandR"] = "handR",
				["Rods"] = "rods",
				["ChainEnd"] = "chainL3",
				["Chest"] = "chest",
				["HoofL"] = "hoofL",
				["HoofR"] = "hoofR"
			},
			["Imp"] = {
				["Head"] = "head",
				["Chest"] = "chest",
				["Prop"] = "prop",
				["HandR"] = "forearmR",
				["WingL"] = "wingL",
				["WingR"] = "wingR"
			}
		},
		["Anims"] = {
			["ChainedIdle"] = "rbxassetid://126943376191784",
			["Talk"] = "rbxassetid://82021265945958",
			["Dunk"] = "rbxassetid://89914542416796",
			["Boss"] = {
				["Idle"] = "rbxassetid://108610145144852",
				["Walk"] = "rbxassetid://113703436830128",
				["Roar"] = "rbxassetid://96205249108141",
				["SackSwing"] = "rbxassetid://126136243901319",
				["RodSlam"] = "rbxassetid://106241451419505",
				["ChainSweep"] = "rbxassetid://71794878533584",
				["Throw"] = "rbxassetid://138166705657320",
				["Summon"] = "rbxassetid://120682988888547",
				["Down"] = "rbxassetid://110569414920658",
				["DownIdle"] = "rbxassetid://78910881719507",
				["Rise"] = "rbxassetid://102008839580075",
				["ChainedIdle"] = "rbxassetid://126943376191784",
				["Dunk"] = "rbxassetid://89914542416796",
				["Talk"] = "rbxassetid://82021265945958"
			},
			["Imp"] = {
				["Idle"] = "rbxassetid://106038223442941",
				["Run"] = "rbxassetid://113251591352590",
				["Attack"] = "rbxassetid://77894537085011",
				["Hit"] = "rbxassetid://119962163243540",
				["Die"] = "rbxassetid://82293555061267",
				["FlyLoop"] = "rbxassetid://80968656727969",
				["Dash"] = "rbxassetid://94872573943453"
			},
			["PetKrampus"] = {
				["Walk"] = "126665025264550",
				["Idle"] = "122754367945784"
			},
			["PetImpKing"] = {
				["Walk"] = "132145545820341",
				["Idle"] = "128727470956693"
			}
		},
		["AnimInfo"] = {},
		["Sounds"] = {
			["SleighBells"] = {
				["Id"] = 9114826043,
				["Volume"] = 1,
				["Speed"] = 0.85
			},
			["ChainRattle"] = {
				["Id"] = 9113763937,
				["Volume"] = 0.43
			},
			["ChainHit"] = {
				["Id"] = 9113764330,
				["Volume"] = 0.31
			},
			["Roar"] = {
				["Id"] = 1837831782,
				["Volume"] = 0.7,
				["Speed"] = 1.35
			},
			["SackSuck"] = {
				["Id"] = 9126149814,
				["Volume"] = 0.9
			},
			["SackWhoosh"] = {
				["Id"] = 9120769331,
				["Volume"] = 0.42,
				["Speed"] = 0.9
			},
			["ImpSqueal"] = {
				["Id"] = 9116278972,
				["Volume"] = 0.32,
				["Speed"] = 1.28
			},
			["ImpPop"] = {
				["Id"] = 9116405618,
				["Volume"] = 0.9,
				["Speed"] = 1.1
			},
			["CoalCrunch"] = {
				["Id"] = 9119050286,
				["Volume"] = 0.44
			},
			["BombFuse"] = {
				["Id"] = 9112780680,
				["Volume"] = 0.55,
				["Speed"] = 1.2,
				["Loop"] = true
			},
			["BombBlast"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.42,
				["Speed"] = 0.9
			},
			["Stomp"] = {
				["Id"] = 9125404769,
				["Volume"] = 0.61,
				["Speed"] = 0.8
			},
			["Stomp2"] = {
				["Id"] = 9125404774,
				["Volume"] = 0.61,
				["Speed"] = 0.8
			},
			["Stomp3"] = {
				["Id"] = 9125404796,
				["Volume"] = 0.61,
				["Speed"] = 0.8
			},
			["CauldronBubble"] = {
				["Id"] = 9112752570,
				["Volume"] = 0.35,
				["Speed"] = 0.85,
				["Loop"] = true
			},
			["CurseSuccess"] = {
				["Id"] = 1841819239,
				["Volume"] = 1
			},
			["CurseFail"] = {
				["Id"] = 9116418234,
				["Volume"] = 1,
				["Speed"] = 0.9
			},
			["BellToll"] = {
				["Id"] = 9114352428,
				["Volume"] = 0.8,
				["Speed"] = 1.5
			},
			["VoiceGrunt1"] = {
				["Id"] = 9120009225,
				["Volume"] = 0.55,
				["Speed"] = 0.94
			},
			["VoiceGrunt2"] = {
				["Id"] = 9113763639,
				["Volume"] = 0.45,
				["Speed"] = 0.98
			},
			["VoiceGrunt3"] = {
				["Id"] = 9113764330,
				["Volume"] = 0.47,
				["Speed"] = 0.83
			},
			["VoiceGrowl"] = {
				["Id"] = 9125484526,
				["Volume"] = 0.6,
				["Speed"] = 1.08
			},
			["VoiceHurt"] = {
				["Id"] = 9114864340,
				["Volume"] = 0.61,
				["Speed"] = 0.92
			},
			["SwingHeavy"] = {
				["Id"] = 107073250463751,
				["Volume"] = 0.28
			},
			["ChainSwing"] = {
				["Id"] = 9113763639,
				["Volume"] = 0.3
			},
			["IceDebris"] = {
				["Id"] = 9114864340,
				["Volume"] = 0.55
			},
			["RockBurst"] = {
				["Id"] = 9114221862,
				["Volume"] = 0.5
			}
		},
		["Icons"] = {
			["KrampusEgg"] = "rbxassetid://135201404751314",
			["ImpKingEgg"] = "rbxassetid://78875318113141",
			["Krampus"] = "rbxassetid://72355329025965",
			["ImpKing"] = "rbxassetid://138990849692546"
		},
		["Lair"] = {
			["Presents"] = "Presents",
			["BossSpot"] = "BossSpot",
			["Center"] = "Center",
			["FloorRadius"] = 80,
			["Caves"] = {
				"Cave1",
				"Cave2",
				"Cave3",
				"Cave4",
				"Cave5",
				"Cave6"
			},
			["Spawns"] = {
				"Spawn1",
				"Spawn2",
				"Spawn3",
				"Spawn4",
				"Spawn5",
				"Spawn6",
				"Spawn7",
				"Spawn8",
				"Spawn9",
				"Spawn10",
				"Spawn11",
				"Spawn12"
			}
		},
		["Forge"] = {
			["Sign"] = "Sign",
			["Cauldron"] = "Cauldron",
			["KeeperStand"] = "KeeperStand",
			["Timer"] = "Timer",
			["KeeperSpot"] = "KeeperSpot",
			["DunkSpot"] = "DunkSpot",
			["Center"] = "Center"
		}
	}
	GameData.Config["KrampusConfig"] = {
		["Gate"] = "Krampus",
		["ReleasedAttr"] = "EventKrampusAt",
		["EndsAt"] = 1798412399,
		["Unlock"] = {
			["Stage"] = 5,
			["Name"] = "Frostpeak"
		},
		["Currency"] = {
			["Key"] = "Coal",
			["Name"] = "Cursed Coal",
			["Short"] = "COAL",
			["Icon"] = "rbxassetid://72202598608244"
		},
		["ForgeIcons"] = {
			["Krampus"] = "rbxassetid://129266676307243",
			["Boost"] = "rbxassetid://106393851186116",
			["Lucky"] = "rbxassetid://99832439440052"
		},
		["Night"] = {
			["Weather"] = "KrampusNight",
			["Cap"] = 2000,
			["Attr"] = "KrampusNightPlan",
			["PlayerCap"] = "KrampusNightCoal",
			["Bands"] = {
				{
					5,
					8
				},
				{
					9,
					13
				},
				{
					14,
					19
				}
			},
			["Reach"] = {
				["Least"] = 40,
				["Inside"] = 6
			}
		},
		["Imps"] = {
			["Attr"] = "ImpFlock",
			["PerStage"] = 2,
			["Least"] = 1,
			["Respawn"] = 2,
			["MinGap"] = 0.55,
			["PoseTolerance"] = 14,
			["FirstKind"] = "Normal",
			["Box"] = {
				["HalfWidth"] = 34,
				["Low"] = 20,
				["High"] = 44,
				["Margin"] = 6,
				["Front"] = 26
			},
			["KindOrder"] = {
				"Normal",
				"Gold",
				"Ruby",
				"Rainbow"
			}
		},
		["Forge"] = {
			["Mystery"] = 1,
			["Cap"] = 33,
			["BoostTimes"] = 2,
			["Target"] = "Cursed",
			["Reach"] = 14,
			["FilmTime"] = 3.4,
			["Steps"] = {
				{
					["Cost"] = 1000,
					["Times"] = 1,
					["Label"] = "1K"
				},
				{
					["Cost"] = 2000,
					["Times"] = 2,
					["Label"] = "2K"
				},
				{
					["Cost"] = 5000,
					["Times"] = 5,
					["Label"] = "5K"
				}
			},
			["Places"] = {
				33,
				30,
				22,
				16,
				11,
				8,
				6,
				4
			},
			["PlaceNames"] = {
				"CHEAPEST",
				"2ND",
				"3RD",
				"4TH",
				"5TH",
				"6TH",
				"7TH",
				"BEST"
			},
			["MutationTimes"] = {
				["Diamond"] = 2,
				["Gold"] = 4,
				["Ruby"] = 6,
				["Emerald"] = 7,
				["Rainbow"] = 8,
				["Galaxy"] = 9
			},
			["Product"] = {
				["Key"] = "CurseChance",
				["Id"] = 3743444671,
				["Price"] = 49,
				["Name"] = "2x Curse Chance"
			},
			["Lines"] = {
				["Locked"] = "Hah! Come back when your Range reaches Frostpeak.",
				["Intro"] = "You beat me... fine. Bring me COAL from the KRAMPUS NIGHT and I will CURSE your animals!"
			}
		},
		["Track"] = {
			{
				["Tries"] = 1,
				["Kind"] = "Boost",
				["Count"] = 1,
				["Name"] = "1 2x CHANCE"
			},
			{
				["Tries"] = 3,
				["Kind"] = "Coal",
				["Count"] = 500,
				["Name"] = "500 COAL"
			},
			{
				["Tries"] = 5,
				["Kind"] = "Money",
				["Minutes"] = 15,
				["Name"] = "MONEY"
			},
			{
				["Tries"] = 10,
				["Kind"] = "Lucky",
				["Count"] = 3,
				["Name"] = "3 LUCKY SLASHES"
			},
			{
				["Tries"] = 20,
				["Kind"] = "Mystery",
				["Name"] = "MYSTERY PET"
			},
			{
				["Tries"] = 30,
				["Kind"] = "Pet",
				["Animal"] = "ImpKing",
				["Mutation"] = "Cursed",
				["Size"] = 5,
				["Name"] = "HUGE CURSED IMP KING"
			}
		},
		["Opening"] = {
			["Topic"] = "Krampus",
			["Lead"] = 60,
			["MinLead"] = 30,
			["Store"] = "KrampusOpening",
			["ReleaseAt"] = "Finale",
			["LateJoinUntil"] = "Boss",
			["StateAttr"] = "KrampusState",
			["AtAttr"] = "KrampusAt",
			["MaxAlive"] = 70,
			["Quota"] = 85,
			["Auto"] = {
				["At"] = 1797080426,
				["Id"] = "auto-2026-12-12",
				["TestAttr"] = "KrampusAutoAt",
				["Luck"] = 32,
				["LuckSeconds"] = 2700,
				["LuckAttr"] = "KrampusLuckUntil"
			},
			["Order"] = {
				"Warning",
				"Omen",
				"Charge",
				"Grab",
				"Escape",
				"Waves",
				"BossIntro",
				"Boss",
				"Finale",
				"Back",
				"Reveal",
				"Done"
			},
			["Len"] = {
				["Warning"] = 26,
				["Omen"] = 6,
				["Charge"] = 8,
				["Grab"] = 8,
				["Escape"] = 9,
				["Waves"] = 125,
				["BossIntro"] = 10,
				["Boss"] = 100,
				["Finale"] = 25,
				["Back"] = 13,
				["Reveal"] = 36
			}
		}
	}
	GameData.Config["LeaderboardConfig"] = {
		["Refresh"] = 120,
		["Jitter"] = 30,
		["Retry"] = 45,
		["Tick"] = 5,
		["WriteEvery"] = 180,
		["NearDistance"] = 130,
		["Top"] = 100,
		["Size"] = Vector2.new(14.7, 19),
		["Show"] = 10,
		["Boards"] = {
			{
				["Kind"] = "Animals",
				["Title"] = "MOST CATCHES",
				["Sub"] = "Animals hunted",
				["Icon"] = "rbxassetid://111213487840671",
				["Store"] = "LB_Catches_v3",
				["Log"] = false,
				["Z"] = 9.6,
				["Position"] = Vector3.new(-123.3, 10.9, 9.6),
				["Yaw"] = -90,
				["Colors"] = {
					Color3.fromRGB(255, 214, 70)
				}
			},
			{
				["Kind"] = "Earned",
				["Title"] = "TOP EARNERS",
				["Sub"] = "Money earned in total",
				["Icon"] = "rbxassetid://104970458368138",
				["Store"] = "LB_MoneyEarned_v3",
				["Log"] = true,
				["Z"] = -7.2,
				["Position"] = Vector3.new(-123.3, 10.9, -7.2),
				["Yaw"] = -90,
				["Colors"] = {
					Color3.fromRGB(150, 255, 110)
				}
			},
			{
				["Kind"] = "Luck",
				["Title"] = "LUCKIEST HUNT",
				["Sub"] = "Rarest catch odds",
				["Icon"] = "rbxassetid://89793368222966",
				["Store"] = "LB_BestCatch_v3",
				["Log"] = true,
				["Z"] = -24,
				["Position"] = Vector3.new(-123.3, 10.9, -24),
				["Yaw"] = -90,
				["Colors"] = {
					Color3.fromRGB(215, 140, 255)
				}
			}
		},
		["Theme"] = {
			["Gold"] = Color3.fromRGB(245, 190, 40),
			["BgTop"] = Color3.fromRGB(34, 40, 66),
			["BgBottom"] = Color3.fromRGB(16, 18, 34),
			["TextStroke"] = Color3.fromRGB(12, 14, 30),
			["Value"] = Color3.fromRGB(130, 255, 120),
			["Sub"] = Color3.fromRGB(205, 215, 240),
			["AvatarBg"] = Color3.fromRGB(205, 230, 255),
			["Row"] = {
				Color3.fromRGB(60, 72, 120)
			},
			["RowEdge"] = Color3.fromRGB(18, 22, 44),
			["Medals"] = {
				{
					["Row"] = {
						Color3.fromRGB(255, 222, 90)
					},
					["Edge"] = Color3.fromRGB(255, 250, 200),
					["Text"] = Color3.fromRGB(255, 255, 255)
				},
				{
					["Row"] = {
						Color3.fromRGB(225, 232, 245)
					},
					["Edge"] = Color3.fromRGB(255, 255, 255),
					["Text"] = Color3.fromRGB(255, 255, 255)
				},
				{
					["Row"] = {
						Color3.fromRGB(250, 175, 110)
					},
					["Edge"] = Color3.fromRGB(255, 225, 190),
					["Text"] = Color3.fromRGB(255, 255, 255)
				}
			},
			["Ranks"] = {
				Color3.fromRGB(255, 214, 40),
				Color3.fromRGB(235, 240, 250)
			}
		}
	}
	GameData.Config["LimitedEggConfig"] = {
		["Scaled"] = {
			["Name"] = "SCALING EGG",
			["Badge"] = "NEW!",
			["Tier"] = "Scaled",
			["Featured"] = "ElderKraken",
			["Icon"] = "rbxassetid://73107401635547",
			["Background"] = "rbxassetid://104370302270787",
			["Desc"] = "Income = % of your best animal!",
			["Tint"] = {
				Color3.fromRGB(0, 235, 140),
				Color3.fromRGB(0, 105, 230)
			},
			["TitleColors"] = {
				Color3.fromRGB(255, 255, 163),
				Color3.fromRGB(255, 247, 0),
				Color3.fromRGB(255, 185, 0)
			},
			["Pity"] = {
				["Count"] = 85,
				["Top"] = "ElderKraken",
				["Attribute"] = "PityScaled",
				["Field"] = "Scaled"
			},
			["Animals"] = {
				{
					["Id"] = "Iguana",
					["Chance"] = 41,
					["Boost"] = 125
				},
				{
					["Id"] = "Tortoise",
					["Chance"] = 27,
					["Boost"] = 150
				},
				{
					["Id"] = "Cobra",
					["Chance"] = 17,
					["Boost"] = 175
				},
				{
					["Id"] = "Mosasaurus",
					["Chance"] = 10,
					["Boost"] = 225
				},
				{
					["Id"] = "HarvestPhoenix",
					["Chance"] = 4,
					["Boost"] = 375
				},
				{
					["Id"] = "ElderKraken",
					["Chance"] = 1,
					["Boost"] = 650
				}
			}
		},
		["PrismIndex"] = {},
		["PrismStart"] = 1797080400,
		["PrismEnd"] = 1798412399,
		["Christmas"] = {
			["Name"] = "CHRISTMAS EGG",
			["Badge"] = "LIMITED",
			["Tier"] = "Christmas",
			["Featured"] = "ChristmasTreeSpirit",
			["EndsAt"] = 1797116399,
			["Background"] = "rbxassetid://72375235401124",
			["Desc"] = "Income = % of your best animal!",
			["Tint"] = {
				Color3.fromRGB(235, 40, 60),
				Color3.fromRGB(20, 150, 70)
			},
			["TitleColors"] = {
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(255, 120, 120),
				Color3.fromRGB(225, 20, 45)
			},
			["Animals"] = {
				{
					["Id"] = "CandyCaneCreature",
					["Chance"] = 41,
					["Boost"] = 80
				},
				{
					["Id"] = "WreathCreature",
					["Chance"] = 27,
					["Boost"] = 110
				},
				{
					["Id"] = "ChristmasTreeSpirit",
					["Chance"] = 17,
					["Boost"] = 140
				},
				{
					["Id"] = "ChristmasUnicorn",
					["Chance"] = 10,
					["Boost"] = 225
				},
				{
					["Id"] = "SleighReindeer",
					["Chance"] = 4,
					["Boost"] = 400
				},
				{
					["Id"] = "GingerbreadDragon",
					["Chance"] = 1,
					["Boost"] = 700
				}
			}
		},
		["Rainbow"] = {
			["Name"] = "PRISM EGG",
			["Badge"] = "LIMITED",
			["Desc"] = "Hatches a random Rainbow MASSIVE animal!",
			["Size"] = 10,
			["Mutation"] = "Rainbow",
			["Falloff"] = 0.91
		},
		["Boss"] = {
			["Name"] = "BOSS ANIMALS",
			["Badge"] = "BOSS",
			["Tier"] = "Boss",
			["MinRank"] = 4,
			["Featured"] = "VoidDragon",
			["Background"] = "rbxassetid://104370302270787",
			["Desc"] = "Income = % of your best animal!",
			["Tint"] = {
				Color3.fromRGB(150, 40, 255),
				Color3.fromRGB(255, 40, 70)
			},
			["TitleColors"] = {
				Color3.fromRGB(255, 230, 255),
				Color3.fromRGB(255, 120, 230),
				Color3.fromRGB(190, 40, 255)
			},
			["Animals"] = {
				{
					["Id"] = "DemonPanther",
					["Chance"] = 30,
					["Boost"] = 115
				},
				{
					["Id"] = "Anubis",
					["Chance"] = 20,
					["Boost"] = 300
				},
				{
					["Id"] = "InfernoBehemoth",
					["Chance"] = 15,
					["Boost"] = 350
				},
				{
					["Id"] = "FrostDragon",
					["Chance"] = 10,
					["Boost"] = 135
				},
				{
					["Id"] = "BoneRex",
					["Chance"] = 8,
					["Boost"] = 200
				},
				{
					["Id"] = "MechaShark",
					["Chance"] = 7,
					["Boost"] = 450
				},
				{
					["Id"] = "HellfireScorpion",
					["Chance"] = 5,
					["Boost"] = 500
				},
				{
					["Id"] = "GalaxyDragon",
					["Chance"] = 3,
					["Boost"] = 325
				},
				{
					["Id"] = "VoidDragon",
					["Chance"] = 2,
					["Boost"] = 300
				}
			}
		},
		["ScaledEggs"] = {},
		["ByScaled"] = {},
		["ByTier"] = {}
	}
	GameData.Config["LimitedEggConfig"].Locals = {
		["v_u_5"] = {
			"Gingerbear",
			"FrostbellFox",
			"MintOrca",
			"AuroraStag",
			"SolsticePhoenix",
			"PrismWyrm"
		},
		["v_u_22"] = {
			76,
			102,
			128,
			205,
			355,
			610
		}
	}
	GameData.Config["LobbyMusicConfig"] = {
		["Tracks"] = {
			{
				["Name"] = "Morning Mood",
				["Id"] = 1846088038,
				["Volume"] = 2.8
			},
			{
				["Name"] = "Gymnopedie No. 1",
				["Id"] = 1837474061,
				["Volume"] = 18
			},
			{
				["Name"] = "AFK Ambient Drift",
				["Id"] = 105207989327304,
				["Volume"] = 1
			},
			{
				["Name"] = "Lo-fi Chill A",
				["Id"] = 9043887091,
				["Volume"] = 0.75
			},
			{
				["Name"] = "Afterglow Beats",
				["Id"] = 102939937272472,
				["Volume"] = 0.72
			},
			{
				["Name"] = "Apartment Windows with Modern Chill Jazz",
				["Id"] = 136228570470406,
				["Volume"] = 1.2
			},
			{
				["Name"] = "Lofi Jazz Hip Hop Abstract Chill Beat",
				["Id"] = 100001805913571,
				["Volume"] = 0.95
			},
			{
				["Name"] = "Sunset Chill (Bed Version)",
				["Id"] = 9046862941,
				["Volume"] = 1
			}
		},
		["SoundName"] = "LobbyMusic",
		["Volume"] = 0.25,
		["StartDelay"] = 1.5,
		["FadeIn"] = 3,
		["FadeOut"] = 1.2,
		["CrossFade"] = 5,
		["LoadTimeout"] = 12,
		["EventDuck"] = 0,
		["CutsceneDuck"] = 0.35,
		["AmbienceDuck"] = 0.55
	}
	GameData.Config["LuckySlashConfig"] = {
		["Name"] = "LUCKY SLASH",
		["Title"] = "Lucky Slash",
		["Plural"] = "Lucky Slashes",
		["Attribute"] = "LuckyStrikes",
		["Field"] = "LuckyStrikes",
		["ArmedAttribute"] = "LuckyArmed",
		["ForceAttribute"] = "LuckyForceFinisher",
		["SlowAttribute"] = "LuckySlowMo",
		["Products"] = {
			"Lucky1",
			"Lucky3",
			"Lucky10"
		},
		["Key"] = "F",
		["PadKey"] = "ButtonL2",
		["PadAltKey"] = "ButtonY",
		["ToggleCooldown"] = 0.45,
		["ArmTimeout"] = 1.5,
		["OfferFromTutorial"] = 5,
		["Sizes"] = {
			{
				30,
				15
			},
			{
				20,
				30
			},
			{
				10,
				45
			},
			{
				5,
				10
			}
		},
		["Mutations"] = {
			{
				"Rainbow",
				40
			},
			{
				"Emerald",
				15
			},
			{
				"Ruby",
				20
			},
			{
				"Gold",
				25
			}
		},
		["MinSize"] = 5,
		["MinMutation"] = "Gold",
		["Finishers"] = {
			["Cyclone"] = {
				["Id"] = "Cyclone",
				["Name"] = "CLOVER CYCLONE",
				["Weight"] = 1,
				["Time"] = 3.4
			},
			["Cuts"] = {
				["Id"] = "Cuts",
				["Name"] = "THOUSAND CUTS",
				["Weight"] = 1,
				["Time"] = 3
			},
			["Splitter"] = {
				["Id"] = "Splitter",
				["Name"] = "HEAVEN SPLITTER",
				["Weight"] = 1,
				["Time"] = 2.3
			},
			["BlackClover"] = {
				["Id"] = "BlackClover",
				["Name"] = "FOUR-LEAF FINALE",
				["Weight"] = 0,
				["Time"] = 4.7,
				["Rare"] = true
			}
		},
		["Common"] = {
			"Cyclone",
			"Cuts",
			"Splitter"
		},
		["Rare"] = "BlackClover",
		["RareChance"] = 0.02,
		["JackpotSize"] = 30,
		["JackpotMutation"] = "Rainbow",
		["Stance"] = {
			["Intro"] = "ChargeStart",
			["Loop"] = "Charge",
			["Fallback"] = "Land",
			["IntroSpeed"] = 1.25,
			["LoopDelay"] = 0.5
		},
		["Poses"] = {},
		["Activate"] = {
			["OrbitIn"] = 0.22,
			["Hold"] = 1.05,
			["OrbitOut"] = 0,
			["Dist"] = 8,
			["DistEnd"] = 6.8,
			["Side"] = 1.2,
			["Up"] = -1.9,
			["Look"] = -0.9,
			["Fov"] = 50,
			["GripFlip"] = 0.18
		},
		["Film"] = {
			["Banner"] = 1.55,
			["RareBanner"] = 2.2,
			["Dash"] = 1.1,
			["Knock"] = 0.4,
			["ServerExtra"] = 0.8,
			["TimeoutExtra"] = 12
		},
		["Sounds"] = {
			["Whoosh"] = {
				["Id"] = 9120742716,
				["Volume"] = 0.9,
				["Pool"] = 3
			},
			["WhooshBig"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.8,
				["Pool"] = 2
			},
			["Bass"] = {
				["Id"] = 9125401975,
				["Volume"] = 1.2,
				["Pool"] = 3
			},
			["Whomp"] = {
				["Id"] = 9116908179,
				["Volume"] = 0.9,
				["Pool"] = 2
			},
			["Chime"] = {
				["Id"] = 9116395085,
				["Volume"] = 1,
				["Pool"] = 2
			},
			["Sparkle"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.6,
				["Pool"] = 6
			},
			["Riser"] = {
				["Id"] = 9125626602,
				["Volume"] = 0.9
			},
			["Crowd"] = {
				["Id"] = 9120974708,
				["Volume"] = 0.75,
				["Start"] = 0.42,
				["Pool"] = 2
			},
			["PowerUp"] = {
				["Id"] = 9065783664,
				["Volume"] = 0.7
			},
			["ChargeUp"] = {
				["Id"] = 9125980459,
				["Volume"] = 0.7
			},
			["Transform"] = {
				["Id"] = 9125898973,
				["Volume"] = 0.6
			},
			["Orchestra"] = {
				["Id"] = 18601481435,
				["Volume"] = 0.9,
				["Pool"] = 2
			},
			["Jackpot"] = {
				["Id"] = 9119220836,
				["Volume"] = 0.8,
				["Start"] = 0.3
			},
			["Rumble"] = {
				["Id"] = 9125351901,
				["Volume"] = 0.35,
				["Loop"] = true
			},
			["PowerDown"] = {
				["Id"] = 814169516,
				["Volume"] = 0.6
			},
			["Warp"] = {
				["Id"] = 96643104586269,
				["Volume"] = 0.7,
				["Pool"] = 4
			},
			["Thunder"] = {
				["Id"] = 18650085033,
				["Volume"] = 0.85
			},
			["Blast"] = {
				["Id"] = 1840977366,
				["Volume"] = 0.85,
				["Pool"] = 2
			},
			["Energy"] = {
				["Id"] = 1841310110,
				["Volume"] = 0.7
			},
			["Sting"] = {
				["Id"] = 1841093061,
				["Volume"] = 0.8
			},
			["Choir"] = {
				["Id"] = 1846115874,
				["Volume"] = 0.7
			},
			["Slash"] = {
				["Id"] = 78007362166926,
				["Volume"] = 0.55,
				["Pool"] = 8
			},
			["Hit"] = {
				["Id"] = 99898153421775,
				["Volume"] = 0.65,
				["Pool"] = 8
			},
			["Impact"] = {
				["Id"] = 99303472069275,
				["Volume"] = 0.8,
				["Pool"] = 3
			},
			["Punch"] = {
				["Id"] = 9117969687,
				["Volume"] = 1,
				["Pool"] = 3
			},
			["Break"] = {
				["Id"] = 9114857307,
				["Volume"] = 1
			},
			["Thump"] = {
				["Id"] = 9120009225,
				["Volume"] = 0.6,
				["Pool"] = 2
			},
			["Sheath"] = {
				["Id"] = 131582996412900,
				["Volume"] = 0.85
			},
			["Pop"] = {
				["Id"] = 9113263454,
				["Volume"] = 0.7,
				["Pool"] = 4
			},
			["Victory"] = {
				["Id"] = 12222253,
				["Volume"] = 0.8
			}
		}
	}
	GameData.Config["MetricsConfig"] = {
		["Enabled"] = true,
		["DebugAttribute"] = "MetricsDebug",
		["DataKey"] = "Metrics",
		["Version"] = 2,
		["Budget"] = {
			["Base"] = 120,
			["PerPlayer"] = 20,
			["Safety"] = 0.8,
			["Reserve"] = {
				0,
				0.25,
				0.5
			}
		},
		["Onboarding"] = {
			{
				["Key"] = "Joined"
			},
			{
				["Key"] = "Spawned"
			},
			{
				["Key"] = "Loaded"
			},
			{
				["Key"] = "StripReached",
				["Soft"] = true
			},
			{
				["Key"] = "Perched",
				["Soft"] = true
			},
			{
				["Key"] = "Aimed",
				["Soft"] = true
			},
			{
				["Key"] = "StrikeSent",
				["Soft"] = true
			},
			{
				["Key"] = "Caught"
			},
			{
				["Key"] = "DiceSeen",
				["Soft"] = true
			},
			{
				["Key"] = "CatchRevealed",
				["Soft"] = true
			},
			{
				["Key"] = "SentHome",
				["Soft"] = true
			},
			{
				["Key"] = "Holding",
				["Soft"] = true
			},
			{
				["Key"] = "Placed"
			},
			{
				["Key"] = "FirstIncome",
				["Soft"] = true
			},
			{
				["Key"] = "DummyBought"
			},
			{
				["Key"] = "TrainStarted",
				["Soft"] = true
			},
			{
				["Key"] = "RangeGained",
				["Soft"] = true
			},
			{
				["Key"] = "RangeGoal"
			},
			{
				["Key"] = "TrainLeft"
			},
			{
				["Key"] = "SwordBought"
			},
			{
				["Key"] = "TutorialDone"
			}
		},
		["OnboardingLabels"] = {
			["Joined"] = "ProfileLoaded",
			["Loaded"] = "ClientLoaded",
			["Caught"] = "HuntComplete",
			["TrainLeft"] = "TrainingInactive",
			["SwordBought"] = "SwordOwned"
		},
		["OnboardingIndex"] = {},
		["TutorialSteps"] = {
			["Hunt"] = "Caught",
			["Place"] = "Placed",
			["Dummy"] = "DummyBought",
			["Circle"] = "RangeGoal",
			["Leave"] = "TrainLeft",
			["Sword"] = "SwordBought",
			["Strike"] = "TutorialDone"
		},
		["PenSteps"] = {
			"Eligible",
			"Affordable",
			"Requested",
			"Upgraded"
		},
		["BountySteps"] = {
			"Available",
			"Completed",
			"ClaimRequested",
			"Claimed"
		},
		["OptInSteps"] = {
			"Eligible",
			"Requested",
			"Closed",
			"OptedIn"
		},
		["Funnels"] = {
			["Pen"] = "FirstPenUpgrade",
			["Bounty"] = "BountyJourney",
			["OptIn"] = "NotificationOptIn",
			["Stages"] = "Stages",
			["Visit"] = "FieldVisit",
			["Shop"] = "Shop",
			["Sword"] = "SwordShop",
			["Context"] = "ContextBuy",
			["Curse"] = "CurseForge"
		},
		["VisitSteps"] = {
			"Perched",
			"Attempted",
			"Caught",
			"Granted"
		},
		["VisitStep"] = {
			["Perched"] = 1,
			["Attempted"] = 2,
			["Caught"] = 3,
			["Granted"] = 4
		},
		["ShopSteps"] = {
			"Opened",
			"OfferSeen",
			"Clicked",
			"PromptAttempted",
			"Purchased"
		},
		["ShopStep"] = {
			["Opened"] = 1,
			["OfferSeen"] = 2,
			["Clicked"] = 3,
			["Prompted"] = 4,
			["Purchased"] = 5
		},
		["SwordSteps"] = {
			"Opened",
			"Clicked",
			"Bought"
		},
		["SwordStep"] = {
			["Opened"] = 1,
			["Clicked"] = 2,
			["Bought"] = 3
		},
		["ContextSteps"] = {
			"Clicked",
			"PromptAttempted",
			"Purchased"
		},
		["ContextStep"] = {
			["Clicked"] = 1,
			["Prompted"] = 2,
			["Purchased"] = 3
		},
		["CurseSteps"] = {
			"Requested",
			"Tried",
			"Cursed"
		},
		["CurseStep"] = {
			["Request"] = 1,
			["Try"] = 2,
			["Success"] = 3
		},
		["Progression"] = "Reach",
		["Journey"] = {
			["Name"] = "FirstSession",
			["MaxNodes"] = 40
		},
		["Events"] = {
			["Pen"] = "PenUpgrade",
			["Bounty"] = "BountyAction",
			["Notify"] = "NotifyFlow",
			["NotifyRetention"] = "NotifyRetention",
			["OnbTime"] = "OnbTime",
			["OnbExit"] = "OnbExit",
			["OnbSkip"] = "OnbSkip",
			["LoadResult"] = "LoadResult",
			["StageTime"] = "StageTime",
			["Milestone"] = "Milestone",
			["VisitEnd"] = "VisitEnd",
			["StrikeFail"] = "StrikeFail",
			["CatchGap"] = "CatchGap",
			["TrainSession"] = "TrainSession",
			["TrainRange"] = "TrainRange",
			["SessionEnd"] = "SessionEnd",
			["SessionCatches"] = "SessionCatches",
			["QuitContext"] = "QuitContext",
			["QuestDone"] = "QuestDone",
			["QuestClaim"] = "QuestClaim",
			["WeatherPlay"] = "WeatherPlay",
			["PromptClosed"] = "PromptClosed",
			["ShopRefused"] = "ShopRefused",
			["PurchaseIntent"] = "PurchaseIntent",
			["RobuxBuy"] = "RobuxBuy",
			["NoMoney"] = "NoMoney",
			["Window"] = "Window",
			["ShopSection"] = "ShopSection",
			["PlaceFail"] = "PlaceFail",
			["IndexClaim"] = "IndexClaim",
			["CodeRedeem"] = "CodeRedeem",
			["SecretStrike"] = "SecretStrike",
			["SecretShown"] = "SecretShown",
			["AnimHealth"] = "AnimHealth",
			["Gift"] = "Gift",
			["Plus"] = "Plus",
			["Curse"] = "Curse",
			["CurseResult"] = "CurseResult",
			["Offer"] = "Offer",
			["Krampus"] = "Krampus",
			["Midnight"] = "Midnight",
			["ImpCatch"] = "ImpCatch"
		},
		["Currency"] = {
			["Money"] = "Money",
			["Lucky"] = "LuckyStrike",
			["Coal"] = "Coal"
		},
		["Tx"] = {
			["IAP"] = "IAP",
			["Shop"] = "Shop",
			["Gameplay"] = "Gameplay",
			["Contextual"] = "ContextualPurchase",
			["TimedReward"] = "TimedReward",
			["Onboarding"] = "Onboarding",
			["Code"] = "Code"
		},
		["IncomeFlush"] = 120,
		["IncomeMin"] = 1,
		["Visit"] = {
			["MaxClientMisses"] = 30,
			["RevealWindow"] = 45
		},
		["Shop"] = {
			["PromptMatch"] = 600
		},
		["Milestones"] = {
			["Returned"] = "Returned",
			["Session3"] = "Session3",
			["Session7"] = "Session7",
			["FirstQuestDone"] = "FirstQuestDone",
			["FirstQuestClaim"] = "FirstQuestClaim",
			["FirstRobux"] = "FirstRobux",
			["FirstSell"] = "FirstSell",
			["FirstLucky"] = "FirstLucky",
			["FirstCode"] = "FirstCode",
			["FirstSecret"] = "FirstSecret",
			["Hour1"] = "Hour1",
			["Hour5"] = "Hour5"
		},
		["Windows"] = {
			["ActivePets"] = true,
			["IndexUI"] = true,
			["Shop"] = true,
			["Codes"] = true,
			["TrailShop"] = true,
			["WeaponShop"] = true,
			["GroupRewards"] = true,
			["FreeGiftWindow"] = true,
			["GiftWindow"] = true,
			["SellFrame"] = true,
			["ConfirmSell"] = true,
			["Settings"] = true,
			["Inventory"] = true,
			["QuestUI"] = true,
			["MidnightPass"] = true
		},
		["ShopWindows"] = {
			["Shop"] = "Shop",
			["WeaponShop"] = "Sword"
		},
		["ShopSections"] = {
			["StarterPack"] = true,
			["ProPack"] = true,
			["SwordCrate"] = true,
			["BossRow"] = true,
			["ScaledEgg"] = true,
			["ChristmasEgg"] = true,
			["RainbowEgg"] = true,
			["PassRow"] = true,
			["PlusRow"] = true,
			["MoneyRow"] = true,
			["RangeRow"] = true,
			["DiceRow"] = true,
			["LuckyRow"] = true
		},
		["PackSources"] = {
			["Shop"] = true,
			["Starter"] = true,
			["TrainingBanner"] = true,
			["TrainingSkip"] = true,
			["Sword"] = true,
			["Offline"] = true,
			["LuckyGet"] = true,
			["Afford1"] = true,
			["Afford2"] = true,
			["Afford3"] = true,
			["Afford4"] = true
		},
		["ClientPackRefusals"] = {
			["Busy"] = true,
			["Owned"] = true,
			["Unavailable"] = true,
			["Price"] = true,
			["Restricted"] = true,
			["Max"] = true,
			["Expired"] = true,
			["Gone"] = true
		},
		["Client"] = {
			["Pen"] = true,
			["PlaceBlocked"] = true,
			["ForgeNoCoal"] = true,
			["WindowClosed"] = true,
			["Unaffordable"] = true,
			["PackRefused"] = true,
			["Aim"] = true,
			["Miss"] = true,
			["TooFar"] = true,
			["Dice"] = true,
			["Reveal"] = true,
			["Window"] = true,
			["Section"] = true,
			["Secret"] = true,
			["Offer"] = true,
			["Anim"] = true
		},
		["AnimKinds"] = {
			["Fail"] = true,
			["Healed"] = true,
			["Overflow"] = true
		},
		["SecretShown"] = {
			["Start"] = true,
			["Space"] = true,
			["Slam"] = true
		},
		["Offers"] = {
			["Starter"] = "StarterPack",
			["Upgrade"] = "",
			["Lucky"] = "Lucky1",
			["LuckyGet"] = "Lucky1",
			["Offline"] = "OfflineX2",
			["Afford1"] = "Money1",
			["Afford2"] = "Money2",
			["Afford3"] = "Money3",
			["Afford4"] = "Money4"
		},
		["OfferActions"] = {
			["Shown"] = 3,
			["Clicked"] = 2,
			["Closed"] = 2,
			["Details"] = 3,
			["Bought"] = 1
		},
		["OfferShownGap"] = 30,
		["OfferGap"] = 1,
		["ClientWindowCooldown"] = 3,
		["SectionDwell"] = 1.5,
		["WindowNames"] = {
			["InventoryFrame"] = "Inventory"
		},
		["PlayBuckets"] = {
			["Edges"] = {
				60,
				180,
				300,
				600,
				900,
				1800,
				3600,
				7200,
				18000,
				36000
			},
			["Labels"] = {
				"0-1m",
				"1-3m",
				"3-5m",
				"5-10m",
				"10-15m",
				"15-30m",
				"30-60m",
				"1-2h",
				"2-5h",
				"5-10h",
				"10h+"
			}
		},
		["GapBuckets"] = {
			["Edges"] = {
				30,
				45,
				60,
				90,
				120,
				180,
				300,
				600
			},
			["Labels"] = {
				"0-30s",
				"30-45s",
				"45-60s",
				"60-90s",
				"90-120s",
				"2-3m",
				"3-5m",
				"5-10m",
				"10m+"
			}
		},
		["SecondsBuckets"] = {
			["Edges"] = {
				5,
				10,
				20,
				30,
				60,
				120,
				300,
				600
			},
			["Labels"] = {
				"0-5s",
				"5-10s",
				"10-20s",
				"20-30s",
				"30-60s",
				"1-2m",
				"2-5m",
				"5-10m",
				"10m+"
			}
		},
		["CountBuckets"] = {
			["Edges"] = {
				1,
				2,
				3,
				4,
				6,
				9,
				16,
				31
			},
			["Labels"] = {
				"0",
				"1",
				"2",
				"3",
				"4-5",
				"6-8",
				"9-15",
				"16-30",
				"31+"
			}
		},
		["SessionBuckets"] = {
			["Edges"] = {
				2,
				3,
				4,
				6,
				11,
				31
			},
			["Labels"] = {
				"S1",
				"S2",
				"S3",
				"S4-5",
				"S6-10",
				"S11-30",
				"S31+"
			}
		},
		["RangeBuckets"] = {
			["Edges"] = {
				10,
				50,
				100,
				500,
				1000,
				5000,
				10000,
				100000
			},
			["Labels"] = {
				"0-9",
				"10-49",
				"50-99",
				"100-499",
				"500-999",
				"1k-5k",
				"5k-10k",
				"10k-100k",
				"100k+"
			}
		},
		["StageBands"] = {
			["Edges"] = {
				4,
				7,
				10,
				13,
				16,
				19,
				21
			},
			["Labels"] = {
				"S01-03",
				"S04-06",
				"S07-09",
				"S10-12",
				"S13-15",
				"S16-18",
				"S19-20",
				"S21"
			}
		},
		["Activities"] = {
			["Lobby"] = "Lobby",
			["Perch"] = "Perch",
			["Reveal"] = "Reveal",
			["Training"] = "Training",
			["Window"] = "Window"
		},
		["FailReasons"] = {
			["Range"] = "TooFar",
			["TooFar"] = "TooFar",
			["Hidden"] = "Hidden",
			["Gone"] = "Gone",
			["TooSoon"] = "TooSoon",
			["Miss"] = "Miss",
			["NoData"] = "Other",
			["NotPerched"] = "Other",
			["Midnight"] = "EventPaused"
		},
		["PlaceFails"] = {
			["Full"] = true,
			["Outside"] = true,
			["TooClose"] = true,
			["TooFar"] = true
		},
		["VisitOutcomes"] = {
			"Returned",
			"Left",
			"Died",
			"DiedReveal",
			"Respawn",
			"RespawnReveal",
			"Quit",
			"QuitReveal",
			"Timeout",
			"StageClosed",
			"NoGrant",
			"NoReturn"
		}
	}
	GameData.Config["MidnightConfig"] = {
		["Start"] = 1797685200,
		["ScoreId"] = 0,
		["Lock"] = 270,
		["Freeze"] = 295,
		["Film"] = 300,
		["Open"] = 317,
		["Finish"] = 330,
		["GiftEnd"] = 100800,
		["BoostEnd"] = 3030,
		["Stages"] = {
			{
				["At"] = 0,
				["Until"] = 630,
				["Luck"] = 4,
				["Training"] = 2,
				["Index"] = 1
			},
			{
				["At"] = 630,
				["Until"] = 930,
				["Luck"] = 10,
				["Training"] = 3,
				["Index"] = 2
			},
			{
				["At"] = 930,
				["Until"] = 1530,
				["Luck"] = 25,
				["Training"] = 5,
				["Index"] = 3
			},
			{
				["At"] = 1530,
				["Until"] = 2130,
				["Luck"] = 50,
				["Training"] = 8,
				["Index"] = 4
			},
			{
				["At"] = 2130,
				["Until"] = 2550,
				["Luck"] = 100,
				["Training"] = 12,
				["Index"] = 5
			},
			{
				["At"] = 2550,
				["Until"] = 2730,
				["Luck"] = 200,
				["Training"] = 20,
				["Index"] = 6
			},
			{
				["At"] = 2730,
				["Until"] = 2850,
				["Luck"] = 300,
				["Training"] = 50,
				["Index"] = 7
			},
			{
				["At"] = 2850,
				["Until"] = 3030,
				["Luck"] = 300,
				["Training"] = 1,
				["Index"] = 7
			}
		}
	}
	GameData.Config["MidnightEggConfig"] = {
		["Price"] = 3000,
		["Tier"] = "Midnight",
		["Name"] = "MIDNIGHT EGG",
		["Featured"] = "CrownTrap",
		["Pool"] = {
			{
				["Id"] = "CocoaHop",
				["Name"] = "Cocoa Hop",
				["Chance"] = 40,
				["Percent"] = 40,
				["Boost"] = 40
			},
			{
				["Id"] = "WrapTrap",
				["Name"] = "Wrap Trap",
				["Chance"] = 25,
				["Percent"] = 50,
				["Boost"] = 50
			},
			{
				["Id"] = "RocketLotl",
				["Name"] = "Rocket Lotl",
				["Chance"] = 15,
				["Percent"] = 60,
				["Boost"] = 60
			},
			{
				["Id"] = "GlobeTurtle",
				["Name"] = "Globe Turtle",
				["Chance"] = 12,
				["Percent"] = 75,
				["Boost"] = 75
			},
			{
				["Id"] = "TickTowl",
				["Name"] = "Tick Towl",
				["Chance"] = 6,
				["Percent"] = 100,
				["Boost"] = 100
			},
			{
				["Id"] = "CrownTrap",
				["Name"] = "Crown Trap",
				["Chance"] = 2,
				["Percent"] = 200,
				["Boost"] = 200
			}
		}
	}
	GameData.Config["MidnightPassConfig"] = {
		["Open"] = 330,
		["Hour"] = 3600,
		["Day"] = 86400,
		["PassesEnabled"] = true,
		["SkipsEnabled"] = true,
		["PassId"] = 2123975419,
		["PlusId"] = 2126433023,
		["OverflowMinutes"] = 10,
		["Price"] = 299,
		["PlusPrice"] = 599,
		["Skips"] = {
			{
				["Key"] = "Skip1",
				["Tiers"] = 1,
				["Price"] = 49,
				["ProductId"] = 3746931286
			},
			{
				["Key"] = "Skip5",
				["Tiers"] = 5,
				["Price"] = 199,
				["ProductId"] = 3746931291
			},
			{
				["Key"] = "Skip10",
				["Tiers"] = 10,
				["Price"] = 349,
				["ProductId"] = 3746931300
			}
		},
		["SkipByKey"] = {},
		["XPPerTier"] = 500,
		["MaxTier"] = 50,
		["PlusTiers"] = 10,
		["StarterGoal"] = 3,
		["StarterSeconds"] = 600,
		["FinaleStart"] = 2730,
		["FinaleEnd"] = 3030,
		["Hourly"] = {
			{
				["Key"] = "Play",
				["Label"] = "Play for 35 minutes",
				["Goal"] = 2100,
				["XP"] = 500
			},
			{
				["Key"] = "Train",
				["Label"] = "Train for 8 minutes",
				["Goal"] = 480,
				["XP"] = 75
			},
			{
				["Key"] = "Catch",
				["Label"] = "Catch 25 animals",
				["Goal"] = 25,
				["XP"] = 75
			}
		},
		["Daily"] = {
			{
				["Key"] = "Play",
				["Label"] = "Play for 10 minutes"
			},
			{
				["Key"] = "Catch",
				["Label"] = "Catch 10 animals",
				["Goal"] = 10,
				["XP"] = 75
			},
			{
				["Key"] = "Train",
				["Label"] = "Train for 5 minutes",
				["Goal"] = 300,
				["XP"] = 75
			},
			{
				["Key"] = "Play",
				["Label"] = "Play for 25 minutes",
				["Goal"] = 1500,
				["XP"] = 750
			},
			{
				["Key"] = "Play",
				["Label"] = "Play for 55 minutes",
				["Goal"] = 3300,
				["XP"] = 725
			}
		},
		["Tiers"] = {},
		["Shop"] = {},
		["ById"] = {}
	}
	GameData.Config["MidnightPassConfig"].Locals = {
		["v10"] = {
			{
				["Kind"] = "Candy",
				["Amount"] = 500,
				["Label"] = 500
			},
			{
				["Kind"] = "Lucky",
				["Amount"] = 1,
				["Label"] = "1 Lucky Slash"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 200,
				["Label"] = 200
			},
			{
				["Kind"] = "Train",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Mystery Egg",
				["Id"] = "MysteryEgg"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 500,
				["Label"] = 500
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Midnight Egg",
				["Id"] = "MidnightEgg"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 750,
				["Label"] = 750
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Mystery Egg",
				["Id"] = "MysteryEgg"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 750,
				["Label"] = 750
			},
			{
				["Kind"] = "Lucky",
				["Amount"] = 1,
				["Label"] = "1 Lucky Slash"
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 750,
				["Label"] = 750
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Mystery Egg",
				["Id"] = "MysteryEgg"
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Lucky",
				["Amount"] = 1,
				["Label"] = "1 Lucky Slash"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 800,
				["Label"] = 800
			},
			{
				["Kind"] = "Money",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Midnight Egg",
				["Id"] = "MidnightEgg"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 850,
				["Label"] = 850
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Lucky",
				["Amount"] = 1,
				["Label"] = "1 Lucky Slash"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 900,
				["Label"] = 900
			},
			{
				["Kind"] = "Train",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Rainbow Egg",
				["Id"] = "RainbowEgg"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 1000,
				["Label"] = 1000
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Mystery Egg",
				["Id"] = "MysteryEgg"
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Lucky",
				["Amount"] = 1,
				["Label"] = "1 Lucky Slash"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 1100,
				["Label"] = 1100
			},
			{
				["Kind"] = "Money",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Rainbow Egg",
				["Id"] = "RainbowEgg"
			},
			{
				["Kind"] = "Candy",
				["Amount"] = 1250,
				["Label"] = 1250
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 10,
				["Label"] = 10
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Pet",
				["Amount"] = 1,
				["Label"] = "Galaxy Crown Trap",
				["Id"] = ("Crown Trap")
			}
		},
		["v11"] = {
			{
				["Kind"] = "Pet",
				["Amount"] = 1,
				["Label"] = "Galaxy Cocoa Hop",
				["Id"] = ("Cocoa Hop")
			},
			{
				["Kind"] = "Train",
				["Amount"] = 15,
				["Label"] = 15
			},
			{
				["Kind"] = "Money",
				["Amount"] = 15,
				["Label"] = 15
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 15,
				["Label"] = 15
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 15,
				["Label"] = 15
			},
			{
				["Kind"] = "Train",
				["Amount"] = 15,
				["Label"] = 15
			},
			{
				["Kind"] = "Pet",
				["Amount"] = 1,
				["Label"] = "Galaxy Rocket Lotl",
				["Id"] = ("Rocket Lotl")
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 15,
				["Label"] = 15
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Money",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Pet",
				["Amount"] = 1,
				["Label"] = "Galaxy Globe Turtle",
				["Id"] = ("Globe Turtle")
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Money",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 20,
				["Label"] = 20
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 25,
				["Label"] = 25
			},
			{
				["Kind"] = "Money",
				["Amount"] = 25,
				["Label"] = 25
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 25,
				["Label"] = 25
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Money",
				["Amount"] = 25,
				["Label"] = 25
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Pet",
				["Amount"] = 1,
				["Label"] = "Galaxy Tick Towl",
				["Id"] = ("Tick Towl")
			},
			{
				["Kind"] = "Money",
				["Amount"] = 25,
				["Label"] = 25
			},
			{
				["Kind"] = "Range",
				["Amount"] = 100,
				["Label"] = "100+ Range"
			},
			{
				["Kind"] = "Train",
				["Amount"] = 25,
				["Label"] = 25
			},
			{
				["Kind"] = "Cash",
				["Amount"] = 1000,
				["Label"] = "1,000+ Cash"
			},
			{
				["Kind"] = "Pet",
				["Amount"] = 1,
				["Label"] = "Galaxy Wrap Trap",
				["Id"] = ("Wrap Trap")
			}
		},
		["v12"] = {
			["Pet"] = true,
			["Train"] = true,
			["Money"] = true,
			["Cash"] = true,
			["Range"] = true
		},
		["v17"] = {
			["Id"] = "MidnightEgg",
			["Cost"] = 3000,
			["Daily"] = false,
			["Reward"] = {
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Midnight Egg",
				["Id"] = "MidnightEgg"
			}
		},
		["v18"] = {
			["Id"] = "MysteryEgg",
			["Cost"] = 2500,
			["Daily"] = true,
			["Reward"] = {
				["Kind"] = "Egg",
				["Amount"] = 1,
				["Label"] = "Mystery Egg",
				["Id"] = "MysteryEgg"
			}
		},
		["v20"] = {
			["Id"] = "XP",
			["Cost"] = 2000,
			["Daily"] = true,
			["Reward"] = {
				["Kind"] = "XP",
				["Amount"] = 500,
				["Label"] = "500 Pass XP"
			}
		},
		["v22"] = {
			["Id"] = "Train",
			["Cost"] = 1000,
			["Daily"] = false,
			["Reward"] = {
				["Kind"] = "Train",
				["Amount"] = 10,
				["Label"] = 10
			}
		},
		["v23"] = {
			["Kind"] = "Money",
			["Amount"] = 10,
			["Label"] = 10
		}
	}
	GameData.Config["OfferConfig"] = {
		["Enabled"] = true,
		["TutorialDone"] = 7,
		["TestAttribute"] = "OfferTest",
		["Gate"] = {
			["AfterField"] = 3,
			["TrainingIntro"] = 3.6,
			["Settle"] = 0.75,
			["Poll"] = 0.2
		},
		["Popups"] = {},
		["Layout"] = {
			["Upgrade"] = {
				["Order"] = 41,
				["Anchor"] = Vector2.new(0.5, 0),
				["Pos"] = {
					0.5,
					10,
					0,
					72
				},
				["Size"] = {
					556,
					250
				},
				["TitleInset"] = 22,
				["FillTransparency"] = 0.04,
				["TitleSize"] = 44,
				["Pad"] = 18,
				["Gap"] = 16,
				["TimerSpace"] = 22,
				["TimerHeight"] = 10,
				["ImageFill"] = 0.86,
				["Lead"] = "NOW YOU CAN BUY",
				["LeadColor"] = Color3.fromRGB(205, 210, 228),
				["LeadSize"] = 22,
				["NameSize"] = 38,
				["PriceSize"] = 36,
				["BuySize"] = Vector2.new(150, 58),
				["BuyText"] = 38,
				["RaySpeed"] = 26,
				["Pulse"] = 0.05,
				["Swing"] = 4,
				["ScaleRef"] = 1500,
				["ScaleRefY"] = 1000,
				["ScaleMin"] = 0.36,
				["ScaleMax"] = 0.78,
				["HideLift"] = 1.3,
				["In"] = 0.38,
				["Out"] = 0.26,
				["BuyDelay"] = 0.25,
				["BuyPop"] = 0.42,
				["Spin"] = 1.1,
				["FlatSize"] = 1.04,
				["FlatSpeed"] = 2.2,
				["FlatSwing"] = 5,
				["FlatPulse"] = 0.035
			},
			["Lucky"] = {
				["TitleChars"] = 11,
				["Order"] = 15,
				["Scale"] = 0.68,
				["ScaleMin"] = 0.4,
				["PopIn"] = 0.36,
				["PopOut"] = 0.18,
				["Wiggle"] = 4.4,
				["WiggleTime"] = 0.6,
				["WiggleDeg"] = 6.5,
				["RimSpeed"] = 55,
				["RaySpeed"] = 22,
				["Anchor"] = Vector2.new(1, 0),
				["Pos"] = {
					1,
					-22,
					0,
					70
				},
				["Size"] = {
					372,
					236
				}
			}
		},
		["Kinds"] = {
			["Sword"] = {
				["Title"] = "SWORD UNLOCKED!",
				["Back"] = 13,
				["Colors"] = {
					Color3.fromRGB(190, 140, 255),
					Color3.fromRGB(96, 40, 230)
				},
				["Name"] = {
					Color3.fromRGB(150, 225, 255),
					Color3.fromRGB(40, 125, 255)
				}
			},
			["Dummy"] = {
				["Title"] = "DUMMY UNLOCKED!",
				["Back"] = 13,
				["Colors"] = {
					Color3.fromRGB(255, 214, 110),
					Color3.fromRGB(255, 130, 20)
				},
				["Name"] = {
					Color3.fromRGB(255, 236, 150),
					Color3.fromRGB(255, 150, 30)
				}
			},
			["Pen"] = {
				["Title"] = "PEN UNLOCKED!",
				["Back"] = 9.5,
				["Colors"] = {
					Color3.fromRGB(150, 245, 120),
					Color3.fromRGB(30, 170, 60)
				},
				["Name"] = {
					Color3.fromRGB(190, 255, 150),
					Color3.fromRGB(40, 190, 70)
				}
			}
		},
		["Teleport"] = {
			["Lift"] = 3.5,
			["PadLift"] = 3.5,
			["ZoneMargin"] = 3,
			["MaxBack"] = 22
		}
	}
	GameData.Config["OfflineConfig"] = {
		["Rate"] = 0.05,
		["MaxSeconds"] = 84600,
		["MinAway"] = 61,
		["MinClaim"] = 5,
		["PileFullHours"] = 1.2,
		["ClaimCooldown"] = 2,
		["Title"] = "Welcome Back!",
		["Text"] = "Your animals earned while you were away",
		["Banner"] = "YOUR ANIMALS EARN CASH WHILE OFFLINE",
		["BannerLow"] = "KEEP EARNING FOR UP TO %g HOURS",
		["BannerLook"] = {
			["TopWidth"] = 0.56,
			["BottomWidth"] = 0.9,
			["Height"] = 0.095,
			["Edge"] = 6,
			["MaxText"] = 100,
			["StrokeK"] = 0.075,
			["StrokeMin"] = 2,
			["StrokeMax"] = 6,
			["Swing"] = 35,
			["Drift"] = 0.2,
			["Period"] = 4.2,
			["StrokeColor"] = Color3.fromRGB(14, 20, 12),
			["Colors"] = {
				{
					0
				},
				{
					0.22
				},
				{
					0.45
				},
				{
					0.62
				},
				{
					0.8
				},
				{
					1
				}
			}
		},
		["DoubleKey"] = "OfflineX2",
		["DoublePrice"] = 39,
		["DoubleMinAway"] = 900,
		["DoubleText"] = "2X",
		["AwayText"] = "Time away: %s",
		["EggText"] = "%d %s ready!",
		["Look"] = {
			["Width"] = 640,
			["Height"] = 488,
			["Margin"] = 40,
			["ExtraHeight"] = 80,
			["ScreenShare"] = 0.55,
			["CompactBelow"] = 520,
			["CompactMargin"] = 14,
			["Z"] = 2,
			["Pad"] = 24,
			["Dim"] = 0.55,
			["RaySpeed"] = 24,
			["CashIcon"] = "rbxassetid://73218692593283",
			["Header"] = {
				["Colors"] = {
					Color3.fromRGB(214, 120, 255)
				}
			},
			["Body"] = {
				["CaptionY"] = 142,
				["CaptionHeight"] = 38,
				["CaptionSize"] = 32,
				["AmountY"] = 238,
				["AmountHeight"] = 96,
				["AmountSize"] = 86,
				["AmountGap"] = 14,
				["Icon"] = 96,
				["Pulse"] = 0.06,
				["RayScale"] = 2.4,
				["RayTransparency"] = 0.55,
				["AwayY"] = 322,
				["AwayHeight"] = 40,
				["AwaySize"] = 34,
				["EggFormat"] = "   <font color=\"#9BFF6A\">%s</font>",
				["CaptionColor"] = Color3.fromRGB(236, 238, 250),
				["AmountColors"] = {
					Color3.fromRGB(235, 255, 215)
				},
				["RayColor"] = Color3.fromRGB(255, 240, 150)
			},
			["Buttons"] = {
				["Top"] = 366,
				["Width"] = 276,
				["Height"] = 88,
				["Gap"] = 18,
				["TextSize"] = 58,
				["Claim"] = {
					Color3.fromRGB(200, 255, 60)
				},
				["Double"] = {
					Color3.fromRGB(255, 228, 96)
				}
			},
			["Pop"] = {
				["From"] = 0.6,
				["Count"] = 0.9,
				["In"] = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["Out"] = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			}
		}
	}
	GameData.Config["OrbitConfig"] = {
		["Mutation"] = "Rainbow",
		["Title"] = "RAINBOW ORBIT!",
		["Landing"] = "TOUCHDOWN!",
		["Count"] = {
			"3",
			"2",
			"1"
		},
		["Hits"] = {
			"POW!",
			"BAM!",
			"WHAM!"
		},
		["Charge"] = {
			["Base"] = 0.95,
			["PerStep"] = 0.03,
			["Beats"] = {
				0.08,
				0.4,
				0.68
			}
		},
		["Launch"] = {
			["Base"] = 0.85,
			["Rise"] = 230,
			["RiseK"] = 6,
			["Clouds"] = 0.55
		},
		["Space"] = {
			["Establish"] = 0.6,
			["Orbit"] = 1.65,
			["OrbitPerStep"] = 0.07,
			["Apex"] = 0.62,
			["Radius"] = 46,
			["RadiusK"] = 3.4,
			["Sweep"] = 1.35
		},
		["Dive"] = {
			["Base"] = 0.5
		},
		["Slide"] = {
			["Base"] = 1.05,
			["PerStep"] = 0.03,
			["Build"] = 0.34,
			["Height"] = 70,
			["HeightK"] = 5,
			["Reach"] = 58,
			["ReachK"] = 4
		},
		["Stop"] = 0.16,
		["Reward"] = {
			["Base"] = 1.2,
			["PerStep"] = 0.04
		},
		["Recover"] = 0.5,
		["Ribbon"] = {
			["Lane"] = 1.9,
			["LaneK"] = 0.15,
			["Pop"] = 0.16
		},
		["Night"] = {
			["Saturation"] = 0.25,
			["Contrast"] = 0.22,
			["Brightness"] = -0.1,
			["Tint"] = Color3.fromRGB(170, 182, 255)
		},
		["Vivid"] = {
			["Saturation"] = 0.55,
			["Contrast"] = 0.22,
			["Brightness"] = 0.03
		},
		["Wave"] = {
			["K"] = 3.4,
			["Add"] = 46,
			["Speed"] = 45,
			["SpeedPerEgg"] = 1.2
		},
		["Arc"] = {
			["K"] = 1.3,
			["Add"] = 8
		},
		["Budget"] = {
			["Lite"] = {
				["Debris"] = 10,
				["Rain"] = 8,
				["Segs"] = 16,
				["ArchSegs"] = 12,
				["Rocks"] = 1,
				["Impact"] = false
			},
			["Low"] = {
				["Debris"] = 18,
				["Rain"] = 14,
				["Segs"] = 24,
				["ArchSegs"] = 18,
				["Rocks"] = 2,
				["Impact"] = false
			},
			["Mid"] = {
				["Debris"] = 30,
				["Rain"] = 24,
				["Segs"] = 34,
				["ArchSegs"] = 26,
				["Rocks"] = 2,
				["Impact"] = true
			},
			["High"] = {
				["Debris"] = 46,
				["Rain"] = 34,
				["Segs"] = 46,
				["ArchSegs"] = 34,
				["Rocks"] = 3,
				["Impact"] = true
			}
		},
		["Brick"] = {
			["Variant"] = "Studs",
			["Gravity"] = 120,
			["Bounce"] = 0.42,
			["Friction"] = 0.72,
			["Life"] = 2.6
		},
		["Mix"] = {
			["Bus"] = 0.9,
			["Threshold"] = -12,
			["Ratio"] = 4,
			["Attack"] = 0.004,
			["Release"] = 0.2
		},
		["Sounds"] = {
			["OrbitRumble"] = {
				["Id"] = 9112775165,
				["Volume"] = 0.42,
				["Speed"] = 1.02,
				["Loop"] = true,
				["Check"] = true
			},
			["OrbitChoir"] = {
				["Id"] = 1846115874,
				["Volume"] = 0.5,
				["Speed"] = 0.98,
				["Loop"] = true,
				["Check"] = true
			},
			["OrbitBeat"] = {
				["Id"] = 621557962,
				["Volume"] = 0.6,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["OrbitBeatLow"] = {
				["Id"] = 9125402735,
				["Volume"] = 0.35,
				["Speed"] = 0.98,
				["Pool"] = 3
			},
			["OrbitRiser"] = {
				["Id"] = 9125626602,
				["Volume"] = 0.75,
				["Speed"] = 1.02,
				["Peak"] = 3.1,
				["Check"] = true
			},
			["OrbitLaunch"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.85,
				["Speed"] = 0.98,
				["Pool"] = 2,
				["Check"] = true
			},
			["OrbitWhoosh"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.8,
				["Speed"] = 1.02,
				["Pool"] = 3,
				["Check"] = true
			},
			["OrbitWind"] = {
				["Id"] = 9125742262,
				["Volume"] = 0.5,
				["Speed"] = 0.98,
				["Loop"] = true
			},
			["OrbitHum"] = {
				["Id"] = 9125351901,
				["Volume"] = 0.5,
				["Speed"] = 1.02,
				["Loop"] = true,
				["Check"] = true
			},
			["OrbitDrone"] = {
				["Id"] = 9119386571,
				["Volume"] = 0.3,
				["Speed"] = 0.98,
				["Loop"] = true,
				["Check"] = true
			},
			["OrbitSparkle"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.55,
				["Speed"] = 1.02,
				["Pool"] = 4,
				["Check"] = true
			},
			["OrbitHit"] = {
				["Id"] = 99303472069275,
				["Volume"] = 0.75,
				["Speed"] = 0.98,
				["Pool"] = 3,
				["Check"] = true
			},
			["OrbitBoom"] = {
				["Id"] = 9125401975,
				["Volume"] = 0.8,
				["Speed"] = 1.02,
				["Pool"] = 3,
				["Check"] = true
			},
			["OrbitTwinkle"] = {
				["Id"] = 9125635442,
				["Volume"] = 0.52,
				["Speed"] = 1.176,
				["Pool"] = 3,
				["Check"] = true
			},
			["OrbitChime"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.8,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["OrbitSting"] = {
				["Id"] = 9045294353,
				["Volume"] = 0.7,
				["Speed"] = 0.911,
				["Pool"] = 2,
				["Check"] = true
			},
			["OrbitPunch"] = {
				["Id"] = 100032818568787,
				["Volume"] = 0.85,
				["Speed"] = 1.02,
				["Pool"] = 3,
				["Check"] = true
			},
			["OrbitSub"] = {
				["Id"] = 1837830050,
				["Volume"] = 1.05,
				["Speed"] = 0.882,
				["Check"] = true
			},
			["OrbitBloom"] = {
				["Id"] = 119977062667102,
				["Volume"] = 0.45,
				["Speed"] = 1.02,
				["Check"] = true
			},
			["OrbitClatter"] = {
				["Id"] = 9113382556,
				["Volume"] = 0.35,
				["Speed"] = 0.98,
				["Pool"] = 2,
				["Check"] = true
			}
		}
	}
	GameData.Config["PlusConfig"] = {
		["Attribute"] = "RobloxPlus",
		["TestAttribute"] = "PlusTest",
		["Source"] = "Plus",
		["Recheck"] = {
			1,
			4,
			10
		},
		["PromptGap"] = 1.5,
		["Perks"] = {
			{
				["Kind"] = "Cash",
				["Mult"] = 1.2
			},
			{
				["Kind"] = "Luck",
				["Mult"] = 1.2
			}
		},
		["Shop"] = {
			["Panel"] = "Shop",
			["ShopCard"] = false,
			["HeadTemplate"] = "GamePassesTitle",
			["RowTemplate"] = "GamepassesRow1",
			["HeadName"] = "PlusHead",
			["RowName"] = "PlusRow",
			["HeadOrder"] = 70,
			["RowOrder"] = 71,
			["Heading"] = "Roblox Plus",
			["Aspect"] = 2.35,
			["Title"] = "ROBLOX PLUS PERKS",
			["SubOff"] = "Perks stay on while you have Roblox Plus",
			["SubOn"] = "YOUR PLUS PERKS ARE ON!",
			["Get"] = "GET ROBLOX PLUS",
			["Server"] = "FREE PRIVATE SERVER",
			["On"] = "ON",
			["Toast"] = "Roblox Plus perks are ON!",
			["CardColors"] = {
				Color3.fromRGB(255, 240, 160),
				Color3.fromRGB(255, 186, 40)
			},
			["TitleColors"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["SubOnColors"] = {
				Color3.fromRGB(200, 255, 150)
			},
			["GetColors"] = {
				Color3.fromRGB(170, 250, 90)
			},
			["ServerColors"] = {
				Color3.fromRGB(110, 230, 255)
			},
			["OnColors"] = {
				Color3.fromRGB(200, 255, 150)
			},
			["Cards"] = {
				{
					["Perk"] = 1,
					["Word"] = "CASH",
					["Icon"] = "rbxassetid://73218692593283",
					["Colors"] = {
						Color3.fromRGB(225, 255, 195),
						Color3.fromRGB(85, 225, 60)
					}
				},
				{
					["Perk"] = 2,
					["Word"] = "LUCK",
					["Icon"] = "rbxassetid://116012600709423",
					["Colors"] = {
						Color3.fromRGB(215, 255, 240),
						Color3.fromRGB(60, 230, 160)
					}
				},
				{
					["Value"] = "10-20%",
					["Word"] = "OFF ROBUX ITEMS",
					["Icon"] = "rbxassetid://120193355846545",
					["Colors"] = {
						Color3.fromRGB(255, 205, 190),
						Color3.fromRGB(255, 95, 70)
					}
				},
				{
					["Value"] = "FREE",
					["Word"] = "PRIVATE SERVER",
					["Colors"] = {
						Color3.fromRGB(205, 240, 255),
						Color3.fromRGB(80, 175, 255)
					}
				}
			}
		}
	}
	GameData.Config["PremiumConfig"] = {
		["Field"] = "Premium",
		["Crate"] = {
			["Name"] = "SWORD CRATE",
			["Kind"] = "Crate",
			["Desc"] = "Win exclusive swords! Duplicates level them up to Lv 5.",
			["MaxedCashMinutes"] = 30,
			["MaxedCashMin"] = 25000,
			["Pity"] = {
				["Count"] = 85,
				["Attribute"] = "PityCrate",
				["Field"] = "Crate"
			},
			["Pool"] = {
				{
					["Sword"] = 103,
					["Chance"] = 45
				},
				{
					["Sword"] = 104,
					["Chance"] = 27
				},
				{
					["Sword"] = 105,
					["Chance"] = 19
				},
				{
					["Sword"] = 106,
					["Chance"] = 8
				},
				{
					["Sword"] = 107,
					["Chance"] = 1
				}
			},
			["Copies"] = {
				1,
				2,
				3,
				5
			},
			["Tint"] = {
				Color3.fromRGB(255, 150, 40),
				Color3.fromRGB(150, 40, 255)
			},
			["TitleColors"] = {
				Color3.fromRGB(255, 255, 214),
				Color3.fromRGB(255, 214, 90),
				Color3.fromRGB(255, 140, 0)
			},
			["HeaderColors"] = {
				Color3.fromRGB(255, 150, 60),
				Color3.fromRGB(196, 46, 120)
			}
		},
		["Packs"] = {
			["Starter"] = {
				["Key"] = "StarterPack",
				["Name"] = "STARTER PACK",
				["Price"] = 10,
				["Sword"] = 101,
				["Animal"] = "DemonPanther",
				["Variant"] = "Normal",
				["CashMinutes"] = 20,
				["CashMin"] = 50000,
				["Title"] = "Starter Pack",
				["Icon"] = "rbxassetid://114016220160571",
				["Hero"] = "rbxassetid://85765011070119",
				["Colors"] = {
					Color3.fromRGB(255, 120, 200),
					Color3.fromRGB(255, 70, 110)
				}
			},
			["Pro"] = {
				["Key"] = "ProPack",
				["Name"] = "PRO PACK",
				["Price"] = 799,
				["Sword"] = 102,
				["Animal"] = "VoidDragon",
				["Variant"] = "Normal",
				["CashMinutes"] = 240,
				["CashMin"] = 10000000,
				["Title"] = "Pro Pack",
				["Icon"] = "rbxassetid://120193355846545",
				["Hero"] = "rbxassetid://100298845130863",
				["Colors"] = {
					Color3.fromRGB(170, 70, 255),
					Color3.fromRGB(70, 0, 170)
				}
			}
		},
		["PackOrder"] = {
			"Starter",
			"Pro"
		},
		["StarterBadge"] = {
			["Animal"] = "rbxassetid://114016220160571",
			["Cash"] = "rbxassetid://140640197247541"
		},
		["PacksAttribute"] = "PremiumPacks",
		["StarterEdition"] = "2026-12-12",
		["StarterOfferAttribute"] = "FirstJoinStarter",
		["AutoPopup"] = false,
		["BossOffers"] = {
			{
				["Key"] = "BossFrost",
				["Animal"] = "FrostDragon",
				["Price"] = 95
			},
			{
				["Key"] = "BossRex",
				["Animal"] = "BoneRex",
				["Price"] = 295
			},
			{
				["Key"] = "BossGalaxy",
				["Animal"] = "GalaxyDragon",
				["Price"] = 1295
			}
		},
		["TrainMults"] = {
			{
				["Key"] = "TrainX2",
				["Mult"] = 2,
				["MinLevel"] = 0,
				["Price"] = 9
			},
			{
				["Key"] = "TrainX4",
				["Mult"] = 4,
				["MinLevel"] = 0,
				["Price"] = 30
			},
			{
				["Key"] = "TrainX8",
				["Mult"] = 8,
				["MinLevel"] = 6,
				["Price"] = 75
			},
			{
				["Key"] = "TrainX16",
				["Mult"] = 16,
				["MinLevel"] = 12,
				["Price"] = 119
			},
			{
				["Key"] = "TrainX32",
				["Mult"] = 32,
				["MinLevel"] = 18,
				["Price"] = 239
			},
			{
				["Key"] = "TrainX64",
				["Mult"] = 64,
				["MinLevel"] = 22,
				["Price"] = 389
			},
			{
				["Key"] = "TrainX128",
				["Mult"] = 128,
				["MinLevel"] = 26,
				["Price"] = 599
			}
		},
		["TrainMultAttribute"] = "TrainMult",
		["Skip"] = {
			["Prices"] = {
				19,
				39,
				79,
				149,
				249,
				399
			},
			["TrainFrom"] = {
				1,
				6,
				12,
				18,
				24,
				29
			},
			["SwordFrom"] = {
				1,
				5,
				9,
				13,
				16,
				19
			}
		},
		["UpgradePrices"] = {
			49,
			99,
			149,
			249
		},
		["CashUp"] = {
			["Minutes"] = {
				20,
				45,
				90,
				180
			},
			["Min"] = {
				50000,
				200000,
				800000,
				3000000
			}
		},
		["LevelsAttribute"] = "SwordLevels",
		["CopiesAttribute"] = "SwordCopies",
		["PendingProductsAttribute"] = "PendingShopProducts",
		["PendingUpgradesAttribute"] = "PendingSwordUpgrades"
	}
	GameData.Config["PurchaseDoneConfig"] = {
		["Gui"] = "PurchaseDone",
		["DisplayOrder"] = 80,
		["Hold"] = 4.2,
		["MinShow"] = 0.45,
		["SameKeyGap"] = 45,
		["AnyGap"] = 3.5,
		["Confetti"] = 70,
		["LowConfetti"] = 18,
		["Rays"] = "rbxassetid://83723648010668",
		["Titles"] = {
			["Bought"] = "THANK YOU!",
			["Sent"] = "THANK YOU!",
			["Received"] = "SURPRISE!"
		},
		["Button"] = "AMAZING!",
		["For"] = "for %s",
		["ForLater"] = "for %s (on their next join)",
		["From"] = "from %s",
		["Subs"] = {
			["Bought"] = "PURCHASE COMPLETE!",
			["Sent"] = "GIFT SENT!",
			["Received"] = "YOU RECEIVED A GIFT!"
		},
		["Hints"] = {
			["Scaled"] = "Your new animals wait in your inventory!",
			["Christmas"] = "Your new animals wait in your inventory!",
			["Rainbow"] = "Your new animals wait in your inventory!",
			["Money"] = "Spend it on sharper swords!",
			["Range"] = "Reach new worlds with your range!",
			["Dice"] = "Better luck on every catch!",
			["OfflineX2"] = "Your offline money was doubled!",
			["Perk"] = "Yours forever!",
			["Crate"] = "Equip it in the Sword Shop!",
			["Pack"] = "Everything is in your inventory!",
			["BossAnimal"] = "Your boss animal waits in your inventory!",
			["TrainMult"] = "Every training rep counts more now!",
			["SkipTrain"] = "Your training jumped ahead!",
			["SwordUpgrade"] = "Your sword rolls better dice now!",
			["SkipSword"] = "Equip it in the Sword Shop!"
		},
		["Colors"] = {
			["Title"] = {
				Color3.fromRGB(255, 250, 200)
			},
			["Gift"] = {
				Color3.fromRGB(200, 245, 255)
			},
			["Card"] = {
				Color3.fromRGB(70, 74, 100)
			},
			["Rim"] = {
				Color3.fromRGB(60, 230, 160)
			},
			["GiftRim"] = {
				Color3.fromRGB(110, 230, 255)
			},
			["Rays"] = Color3.fromRGB(255, 214, 90),
			["GiftRays"] = Color3.fromRGB(120, 210, 255),
			["Button"] = {
				Color3.fromRGB(170, 250, 90)
			},
			["Name"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["Amount"] = {
				Color3.fromRGB(225, 255, 195)
			},
			["Confetti"] = {
				Color3.fromRGB(255, 215, 70),
				Color3.fromRGB(180, 92, 255),
				Color3.fromRGB(90, 220, 255),
				Color3.fromRGB(90, 230, 110),
				Color3.fromRGB(255, 255, 255)
			}
		}
	}
	GameData.Config["QuestConfig"] = {
		["Slots"] = 3,
		["Enabled"] = true,
		["GoalScale"] = 1,
		["UnlockStage"] = 5,
		["MysteryMinStage"] = 5,
		["ClaimRange"] = 24,
		["CloseRange"] = 20,
		["FlushEvery"] = 0.5,
		["Products"] = {
			["Reroll"] = {
				["ProductId"] = 3738561666,
				["Price"] = 9,
				["Retired"] = true
			},
			["Skip"] = {
				["ProductId"] = 3738561702,
				["Price"] = 29
			}
		},
		["RestrictedAttribute"] = "RandomItemsRestricted",
		["Rewards"] = {
			{
				["Kind"] = "Money",
				["Minutes"] = 11,
				["Min"] = 1020
			},
			{
				["Kind"] = "Train",
				["Mult"] = 2,
				["Minutes"] = 11,
				["Boost"] = "Range",
				["Source"] = "Bounty"
			},
			{
				["Kind"] = "Egg"
			}
		},
		["Pool"] = {
			{
				["Id"] = "Strike",
				["Group"] = "Strike",
				["Goal"] = 43,
				["Weight"] = 1
			},
			{
				["Id"] = "Kinds",
				["Group"] = "Kinds",
				["Goal"] = 5,
				["Weight"] = 1
			},
			{
				["Id"] = "Silver",
				["Group"] = "Mutation",
				["Goal"] = 7,
				["Rank"] = 1,
				["Chance"] = 0.227,
				["Weight"] = 1
			},
			{
				["Id"] = "Gold",
				["Group"] = "Mutation",
				["Goal"] = 3,
				["Rank"] = 2,
				["Chance"] = 0.113,
				["Weight"] = 1
			},
			{
				["Id"] = "Large",
				["Group"] = "Size",
				["Goal"] = 3,
				["Size"] = 3,
				["Chance"] = 0.109,
				["Weight"] = 1
			},
			{
				["Id"] = "Huge",
				["Group"] = "Size",
				["Goal"] = 2,
				["Size"] = 5,
				["Chance"] = 0.068,
				["Weight"] = 1
			},
			{
				["Id"] = "Tier",
				["Group"] = "Tier",
				["Goal"] = 9,
				["Slot"] = 4,
				["Weight"] = 1
			},
			{
				["Id"] = "BigMutated",
				["Group"] = "Combo",
				["Goal"] = 4,
				["Size"] = 2,
				["Rank"] = 1,
				["Chance"] = 0.41,
				["Weight"] = 0.7
			},
			{
				["Id"] = "Train",
				["Group"] = "Train",
				["Goal"] = 9,
				["Minutes"] = 9,
				["Weight"] = 1
			},
			{
				["Id"] = "Target",
				["Group"] = "Target",
				["Goal"] = 5,
				["Weight"] = 1,
				["Slots"] = {
					1,
					2,
					3
				}
			}
		},
		["ById"] = {},
		["RankNames"] = {
			"Diamond",
			"Gold",
			"Ruby",
			"Emerald",
			"Rainbow",
			"Galaxy"
		},
		["MutationRanks"] = {},
		["RankSteps"] = {},
		["SizeSteps"] = {
			2,
			3,
			5,
			10,
			20,
			30
		},
		["SizeWords"] = {
			[2] = "Big",
			[3] = "Large",
			[5] = "Huge",
			[10] = "Massive",
			[20] = "Gigantic",
			[30] = "Colossal",
			[50] = "Godly"
		},
		["SizeLooks"] = {
			[2] = "BIG",
			[3] = "LARGE",
			[5] = "HUGE",
			[10] = "MASSIVE",
			[20] = "GIGANTIC",
			[30] = "COLOSSAL",
			[50] = "GODLY"
		},
		["Icons"] = {
			["Strike"] = "Crosshair",
			["Kinds"] = "Paw",
			["Silver"] = "Gem",
			["Gold"] = "Gem",
			["Large"] = "Size",
			["Huge"] = "Size",
			["Tier"] = "Clover",
			["BigMutated"] = "Gem",
			["Train"] = "Dummy",
			["Target"] = "Animal"
		},
		["Npc"] = {
			["Name"] = "BountyHunter",
			["Folder"] = "NPC",
			["Template"] = "BountyHunter",
			["Parent"] = "LobbyNpcs",
			["Tag"] = "BountyHunter",
			["Position"] = Vector3.new(38, 1, 15.8),
			["Look"] = Vector3.new(-0.46, 0, -0.888),
			["FloorY"] = 1,
			["Character"] = "BountyHunter",
			["IdleAnimationId"] = 91392931199016,
			["CheerAnimationId"] = 102320107740153,
			["PromptName"] = "TalkPrompt",
			["NeckBone"] = "Neck",
			["SpineBone"] = "RootJoint",
			["FallbackSize"] = Vector3.new(2, 5.4, 1.2),
			["Prompt"] = {
				["Action"] = "Speak",
				["Object"] = "Bounty Hunter",
				["Distance"] = 12.25,
				["Hold"] = 0
			},
			["BountyTag"] = {
				["Above"] = 2.45,
				["Text"] = "Bounty Hunter",
				["StrokeThickness"] = 3.1,
				["MaxDistance"] = 70,
				["Size"] = Vector2.new(8.15, 2.45),
				["Color"] = Color3.fromRGB(252, 210, 70),
				["Stroke"] = Color3.fromRGB(64, 38, 13)
			},
			["Marker"] = {
				["Above"] = 1.9,
				["MaxDistance"] = 140,
				["Size"] = Vector2.new(2.6, 2.6)
			},
			["Speech"] = {
				["Above"] = 5.6,
				["MaxDistance"] = 60,
				["CharsPerSecond"] = 42,
				["Hold"] = 2.6,
				["Size"] = Vector2.new(13, 3.2)
			},
			["Talk"] = {
				["TextSize"] = 30,
				["Edge"] = 2.5,
				["Above"] = 0.4,
				["Lowest"] = -2.4,
				["LowestPhone"] = -3.6,
				["Top"] = 0.2,
				["TopPhone"] = 0.21,
				["CharsPerSecond"] = 40,
				["MinType"] = 0.6,
				["LastHold"] = 2.2,
				["Grace"] = 0.25,
				["CloseRange"] = 22,
				["Fov"] = 60,
				["FovIn"] = 1.33,
				["FovOut"] = 1,
				["Size"] = Vector2.new(600, 110),
				["Voice"] = {
					["Id"] = 9117008870,
					["Volume"] = 0.95,
					["PitchMin"] = 0.8,
					["PitchMax"] = 0.95,
					["Gap"] = 0.3,
					["Every"] = 1.6,
					["Tail"] = 0.5
				},
				["Click"] = {
					["Id"] = 86294838402971,
					["Volume"] = 0.15,
					["Pitch"] = 0.8,
					["Every"] = 3
				},
				["Hint"] = {
					["Y"] = 0.8,
					["W"] = 0.22,
					["H"] = 0.036,
					["WPhone"] = 0.32,
					["HPhone"] = 0.052
				},
				["Wave"] = {
					["Bone"] = "Right Shoulder",
					["Time"] = 1.3,
					["Angle"] = 115,
					["Swing"] = 18,
					["Side"] = 1
				}
			},
			["Gaze"] = {
				["Range"] = 22,
				["MaxYaw"] = 55,
				["MinPitch"] = -15,
				["MaxPitch"] = 22,
				["Speed"] = 6,
				["GlanceEvery"] = {
					3.5,
					6.5
				}
			},
			["ShoulderBones"] = {
				"Right Shoulder",
				"Left Shoulder"
			},
			["Board"] = {
				["Right"] = 4.6,
				["Back"] = 0.7,
				["Height"] = 5.6
			}
		},
		["Lines"] = {
			["Locked"] = "Return once your Range reaches %s, rookie.",
			["Tutorial"] = "Finish your training first, rookie. Then we talk.",
			["AllDone"] = "That\'s all for today. Come back tomorrow, rookie.",
			["Skipped"] = "Fresh contracts, just for you.",
			["Intro"] = {
				"Psst. Over here, hunter.",
				"They call me the Bounty Hunter. Clean strikes pay well here.",
				"Three bounties each day. Clear them all and the top prize is yours!",
				"Here\'s today\'s list. Don\'t keep me waiting."
			},
			["Ready"] = {
				"Clean work, hunter. Collect your pay!",
				"That\'s what I call a strike. Here\'s your cut."
			},
			["Busy"] = {
				"Those animals won\'t strike themselves.",
				"Back already? The bounties are still open.",
				"Sharpen those swords and get hunting.",
				"A true assassin finishes every contract."
			}
		},
		["Window"] = {
			["Title"] = "Daily Bounties",
			["Aspect"] = 1.3142857142857143,
			["Header"] = {
				Color3.fromRGB(255, 160, 60),
				Color3.fromRGB(200, 55, 10),
				Color3.fromRGB(255, 160, 60)
			}
		},
		["Notice"] = {
			["Text"] = "BOUNTY COMPLETE! Collect your pay from the Bounty Hunter!",
			["Hold"] = 4,
			["MaxWait"] = 50,
			["Settle"] = 0.6
		},
		["Reveal"] = {
			["EggHeight"] = 3,
			["Ahead"] = 3.5,
			["Wobbles"] = 3,
			["WobbleTime"] = 0.3,
			["Shells"] = 16,
			["PopupDelay"] = 0.55,
			["LineDelay"] = 5
		}
	}
	GameData.Config["RainbowConfig"] = {
		["Mutation"] = "Rainbow",
		["Title"] = "SEVEN SHADOWS",
		["Finish"] = "SPECTRUM SLASH!",
		["Spectrum"] = {
			Color3.fromRGB(255, 52, 72),
			Color3.fromRGB(255, 150, 40),
			Color3.fromRGB(255, 226, 60),
			Color3.fromRGB(80, 232, 110),
			Color3.fromRGB(70, 205, 255),
			Color3.fromRGB(84, 112, 255),
			Color3.fromRGB(184, 92, 255)
		},
		["SafeRed"] = Color3.fromRGB(255, 60, 120),
		["Order"] = {
			"Stop",
			"Split",
			"Cuts",
			"Ascend",
			"Dive",
			"Sheathe",
			"Detonate"
		},
		["Phase"] = {
			["Stop"] = {
				["Base"] = 0.9,
				["PerStep"] = 0
			},
			["Split"] = {
				["Base"] = 1.2,
				["PerStep"] = 0.03
			},
			["Cuts"] = {
				["Base"] = 1.4,
				["PerStep"] = 0.03
			},
			["Ascend"] = {
				["Base"] = 1.75,
				["PerStep"] = 0.06
			},
			["Dive"] = {
				["Base"] = 0.65,
				["PerStep"] = 0
			},
			["Sheathe"] = {
				["Base"] = 1,
				["PerStep"] = 0
			},
			["Detonate"] = {
				["Base"] = 1.18,
				["PerStep"] = 0.05
			}
		},
		["Stop"] = {
			["Vanish"] = 0.05,
			["Beat2"] = 0.24,
			["Appear"] = 0.34,
			["Stance"] = 0.5,
			["Close"] = 0.66,
			["Glint"] = 0.7
		},
		["Split"] = {
			["Cross"] = 0,
			["Tear"] = 0.12,
			["Gap"] = 0.12,
			["Arc"] = 0.28,
			["Burst"] = 0.06
		},
		["Cuts"] = {
			["Hush"] = 0.15,
			["Dash"] = 0.06,
			["Lead"] = 0.05,
			["Gaps"] = {
				0.22,
				0.19,
				0.165,
				0.145,
				0.13,
				0.115
			},
			["Through"] = {
				0.05,
				-0.22,
				0.28,
				-0.1,
				0.2,
				-0.28,
				0.12
			}
		},
		["Ascend"] = {
			["Crouch"] = 0.08,
			["Merge"] = 0.63,
			["Turns"] = 1.1,
			["Slow"] = 0.3
		},
		["Dive"] = {
			["Chase"] = 0.3,
			["Cut"] = 0.55,
			["Turns"] = 2.6
		},
		["Sheathe"] = {
			["Hero"] = 0.1,
			["Draw"] = 0.25
		},
		["Detonate"] = {
			["Title"] = 0.12,
			["Wide"] = 0.4,
			["Vanish"] = 0.62,
			["Handoff"] = 0.7,
			["Linger"] = 1.2
		},
		["Posts"] = {
			25.7,
			-25.7,
			77.1,
			-77.1,
			128.6,
			-128.6,
			180
		},
		["Ring"] = {
			["Base"] = 7.6,
			["K"] = 0.42,
			["Gap"] = 6.5
		},
		["Apex"] = {
			["Base"] = 7,
			["K"] = 0.2
		},
		["Clone"] = {
			["Max"] = 1.6,
			["K"] = 0.1
		},
		["Freeze"] = {
			["Saturation"] = -0.82,
			["Contrast"] = 0.28,
			["Brightness"] = -0.06,
			["TintColor"] = Color3.fromRGB(214, 206, 255)
		},
		["Hold"] = {
			["Saturation"] = -0.58,
			["Contrast"] = 0.22,
			["Brightness"] = -0.05,
			["TintColor"] = Color3.fromRGB(222, 216, 255)
		},
		["Flood"] = {
			["Saturation"] = 0.48,
			["Contrast"] = 0.3,
			["Brightness"] = 0.08
		},
		["Rest"] = {
			["Saturation"] = 0.12,
			["Contrast"] = 0.06,
			["Brightness"] = 0
		},
		["Budget"] = {
			["Lite"] = {
				["Clones"] = 3,
				["Confetti"] = 10,
				["Motes"] = 18,
				["Halo"] = 10,
				["Trail"] = 0,
				["Rings"] = 2,
				["Impact"] = false,
				["Aura"] = false
			},
			["Low"] = {
				["Clones"] = 5,
				["Confetti"] = 18,
				["Motes"] = 34,
				["Halo"] = 16,
				["Trail"] = 40,
				["Rings"] = 3,
				["Impact"] = false,
				["Aura"] = false
			},
			["Mid"] = {
				["Clones"] = 7,
				["Confetti"] = 30,
				["Motes"] = 56,
				["Halo"] = 22,
				["Trail"] = 70,
				["Rings"] = 3,
				["Impact"] = true,
				["Aura"] = false
			},
			["High"] = {
				["Clones"] = 7,
				["Confetti"] = 46,
				["Motes"] = 84,
				["Halo"] = 28,
				["Trail"] = 100,
				["Rings"] = 3,
				["Impact"] = true,
				["Aura"] = true
			}
		},
		["Brick"] = {
			["Variant"] = "Studs",
			["Gravity"] = 120,
			["Bounce"] = 0.42,
			["Friction"] = 0.72,
			["Life"] = 2.4
		},
		["Mix"] = {
			["Bus"] = 0.9,
			["Threshold"] = -12,
			["Ratio"] = 4,
			["Attack"] = 0.004,
			["Release"] = 0.2
		},
		["Sounds"] = {
			["ShadowBeat"] = {
				["Id"] = 9113225986,
				["Volume"] = 1,
				["Speed"] = 0.9,
				["Pool"] = 2,
				["Check"] = true
			},
			["ShadowSub"] = {
				["Id"] = 1837830050,
				["Volume"] = 0.88,
				["Speed"] = 0.9,
				["Pool"] = 2,
				["Check"] = true
			},
			["ShadowDrone"] = {
				["Id"] = 9125351901,
				["Volume"] = 0.42,
				["Speed"] = 0.96,
				["Loop"] = true
			},
			["ShadowRing"] = {
				["Id"] = 1837829449,
				["Volume"] = 0.38,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["ShadowClang"] = {
				["Id"] = 9125819216,
				["Volume"] = 0.5,
				["Speed"] = 1.04,
				["Pool"] = 2
			},
			["ShadowDraw"] = {
				["Id"] = 4681191260,
				["Volume"] = 0.55,
				["Speed"] = 0.9
			},
			["ShadowClick"] = {
				["Id"] = 9117027976,
				["Volume"] = 0.7,
				["Speed"] = 1.1
			},
			["ShadowTaiko"] = {
				["Id"] = 9125402735,
				["Volume"] = 0.55,
				["Speed"] = 1,
				["Pool"] = 4
			},
			["ShadowKick"] = {
				["Id"] = 621557962,
				["Volume"] = 0.45,
				["Speed"] = 1.02,
				["Pool"] = 4
			},
			["ShadowWhoosh"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.7,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["ShadowRush"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.7,
				["Speed"] = 1.04,
				["Pool"] = 2
			},
			["ShadowRiser"] = {
				["Id"] = 9125626602,
				["Volume"] = 0.6,
				["Speed"] = 1.02,
				["Peak"] = 3.1
			},
			["ShadowWind"] = {
				["Id"] = 9125742262,
				["Volume"] = 0.42,
				["Speed"] = 1.02,
				["Loop"] = true
			},
			["ShadowChoir"] = {
				["Id"] = 1846115874,
				["Volume"] = 0.42,
				["Speed"] = 0.96,
				["Loop"] = true
			},
			["ShadowSparkle"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.5,
				["Speed"] = 1.02,
				["Pool"] = 4
			},
			["ShadowChime"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.7,
				["Speed"] = 1.02,
				["Pool"] = 2
			},
			["ShadowSting"] = {
				["Id"] = 9045294353,
				["Volume"] = 0.7,
				["Speed"] = 0.911,
				["Pool"] = 2,
				["Check"] = true
			},
			["ShadowHit"] = {
				["Id"] = 1848298868,
				["Volume"] = 0.78,
				["Speed"] = 0.93,
				["Check"] = true
			},
			["ShadowBoom"] = {
				["Id"] = 9125401975,
				["Volume"] = 0.72,
				["Speed"] = 0.98,
				["Pool"] = 2
			},
			["ShadowOrch"] = {
				["Id"] = 18601481435,
				["Volume"] = 0.5,
				["Speed"] = 1.02
			},
			["ShadowPunch"] = {
				["Id"] = 9117969717,
				["Volume"] = 0.6,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["ShadowBloom"] = {
				["Id"] = 119977062667102,
				["Volume"] = 0.45,
				["Speed"] = 1.02,
				["Check"] = true
			},
			["ShadowTwinkle"] = {
				["Id"] = 9125635442,
				["Volume"] = 0.52,
				["Speed"] = 1.176,
				["Pool"] = 3,
				["Check"] = true
			},
			["ShadowClatter"] = {
				["Id"] = 9113382556,
				["Volume"] = 0.35,
				["Speed"] = 0.98,
				["Pool"] = 2,
				["Check"] = true
			},
			["ShadowSuck"] = {
				["Id"] = 411286671,
				["Volume"] = 0.5,
				["Speed"] = 1.02
			},
			["ShadowPortal"] = {
				["Id"] = 89974036761299,
				["Volume"] = 0.5,
				["Speed"] = 0.98,
				["Pool"] = 2
			}
		}
	}
	GameData.Config["RestartConfig"] = {
		["Topic"] = "Restart",
		["DataKey"] = "SoftRestart",
		["ResumeKey"] = "RestartResume",
		["Attr"] = {
			["At"] = "RestartAt",
			["Phase"] = "RestartPhase"
		},
		["ShowFrom"] = 30,
		["Default"] = 30,
		["Min"] = 5,
		["Max"] = 600,
		["SaveAt"] = 25,
		["RevealGrace"] = 5,
		["MoveWindow"] = 25,
		["Tries"] = 3,
		["RetryDelay"] = 1.5,
		["Batch"] = 50,
		["MaxHops"] = 4,
		["HopDelay"] = 4,
		["HopGiveUp"] = 90,
		["StudioHold"] = 4,
		["Close"] = {
			["Budget"] = 30,
			["Lead"] = 12,
			["Move"] = 8,
			["Hold"] = 6,
			["Save"] = 2
		},
		["Text"] = {
			["Count"] = "MOVING TO A NEW SERVER IN %d",
			["Now"] = "MOVING TO A NEW SERVER...",
			["Kick"] = "Server restart - please rejoin!"
		},
		["Ui"] = {
			["Name"] = "RestartNotice",
			["DisplayOrder"] = 150,
			["TextSize"] = 34,
			["Stroke"] = 3,
			["Width"] = 0.46,
			["Height"] = 0.66,
			["MinBand"] = 44,
			["PulseBelow"] = 10
		},
		["Busy"] = {
			["Reveal"] = true
		}
	}
	GameData.Config["RubyConfig"] = {
		["MinSize"] = 5,
		["Colors"] = {
			["Crimson"] = Color3.fromRGB(255, 55, 125),
			["Hot"] = Color3.fromRGB(255, 70, 120),
			["Pink"] = Color3.fromRGB(255, 120, 165),
			["Glow"] = Color3.fromRGB(255, 165, 195),
			["Deep"] = Color3.fromRGB(150, 12, 48),
			["Ink"] = Color3.fromRGB(14, 8, 22),
			["Crow"] = Color3.fromRGB(24, 19, 30),
			["Beak"] = Color3.fromRGB(70, 60, 66),
			["Rock"] = Color3.fromRGB(58, 30, 40),
			["RockLight"] = Color3.fromRGB(92, 44, 58),
			["Smoke"] = Color3.fromRGB(128, 26, 60),
			["Violet"] = Color3.fromRGB(180, 92, 255),
			["Gold"] = Color3.fromRGB(255, 214, 110),
			["Scarf"] = Color3.fromRGB(205, 24, 70),
			["ScarfDark"] = Color3.fromRGB(130, 10, 44)
		},
		["Ruby"] = {
			Color3.fromRGB(140, 11, 44),
			Color3.fromRGB(201, 15, 58),
			Color3.fromRGB(255, 31, 75),
			Color3.fromRGB(255, 79, 114),
			Color3.fromRGB(255, 150, 172)
		},
		["Titles"] = {
			["Top"] = "RUBY MOON",
			["Main"] = "A CRIMSON CONTRACT",
			["Freeze"] = "1000 CUTS",
			["Slice"] = "MOON SLICER!"
		},
		["Moon"] = {
			["Elevation"] = 36,
			["Azimuth"] = 15,
			["Distance"] = 640,
			["Grow"] = 2.5,
			["Size"] = 0.46,
			["SliceAngle"] = -36,
			["Rise"] = 1.9,
			["ShotFill"] = 0.78
		},
		["Omen"] = {
			["Vanish"] = 0.02,
			["Moon"] = 0.06,
			["Crows"] = 0.2,
			["Pillar"] = 0.5,
			["Silhouette"] = 0.92,
			["Title"] = 1,
			["Crows2"] = 1.02,
			["Glint"] = 1.24,
			["Hero"] = 1.5,
			["Beat"] = 1.58,
			["Ready"] = 1.7,
			["Total"] = 2.05
		},
		["Finale"] = {
			["Jump"] = 0.3,
			["Cross"] = 0.68,
			["Freeze"] = 0.8,
			["FreezeTime"] = 0.35,
			["Flurry"] = 1.18,
			["FlurryEnd"] = 2,
			["Land"] = 2.1,
			["Sheathe"] = 2.3,
			["Click"] = 2.924,
			["Silence"] = 0.15,
			["Slice"] = 3.074,
			["Split"] = 3.14,
			["Burst"] = 3.46,
			["Crumble"] = 3.66,
			["Dawn"] = 3.86,
			["Flick"] = 4.18,
			["Vanish"] = 4.52,
			["Return"] = 4.86,
			["Total"] = 5.1
		},
		["Cam"] = {
			["Clip"] = 0.8,
			["ClipK"] = 0.03,
			["Margin"] = 2.5,
			["MarginK"] = 0.12,
			["Room"] = 0.9,
			["Keep"] = 0.78,
			["Ahead"] = 0.4,
			["MaxLift"] = 72,
			["MaxFov"] = 92,
			["Glide"] = 6,
			["Out"] = 5,
			["Retry"] = 0.2,
			["Lens"] = 1.6,
			["LensPad"] = 3,
			["Offsets"] = {
				{
					0,
					0
				},
				{
					25,
					0
				},
				{
					-25,
					0
				},
				{
					0,
					20
				},
				{
					50,
					0
				},
				{
					-50,
					0
				},
				{
					25,
					20
				},
				{
					-25,
					20
				},
				{
					0,
					40
				},
				{
					80,
					0
				},
				{
					-80,
					0
				},
				{
					50,
					25
				},
				{
					-50,
					25
				},
				{
					110,
					0
				},
				{
					-110,
					0
				},
				{
					80,
					30
				},
				{
					-80,
					30
				},
				{
					0,
					60
				},
				{
					110,
					40
				},
				{
					-110,
					40
				},
				{
					150,
					0
				},
				{
					-150,
					0
				},
				{
					180,
					0
				},
				{
					180,
					35
				}
			}
		},
		["Budget"] = {
			["Lite"] = {
				["Moon"] = 4,
				["Crows"] = 5,
				["Doubles"] = 1,
				["Cuts"] = 10,
				["Scarf"] = 4,
				["Debris"] = 6,
				["Shards"] = 4,
				["Jewels"] = 10,
				["Confetti"] = 14,
				["Bodies"] = 70,
				["Stars"] = 110,
				["Frames"] = 0,
				["Perches"] = 1,
				["Seam"] = false,
				["Pack"] = false,
				["Bloom"] = false,
				["Hl"] = false
			},
			["Low"] = {
				["Moon"] = 5,
				["Crows"] = 8,
				["Doubles"] = 2,
				["Cuts"] = 12,
				["Scarf"] = 6,
				["Debris"] = 10,
				["Shards"] = 6,
				["Jewels"] = 16,
				["Confetti"] = 24,
				["Bodies"] = 110,
				["Stars"] = 160,
				["Frames"] = 1,
				["Perches"] = 2,
				["Seam"] = false,
				["Pack"] = true,
				["Bloom"] = false,
				["Hl"] = false
			},
			["Mid"] = {
				["Moon"] = 6,
				["Crows"] = 12,
				["Doubles"] = 3,
				["Cuts"] = 16,
				["Scarf"] = 8,
				["Debris"] = 16,
				["Shards"] = 8,
				["Jewels"] = 26,
				["Confetti"] = 40,
				["Bodies"] = 170,
				["Stars"] = 320,
				["Frames"] = 2,
				["Perches"] = 2,
				["Seam"] = true,
				["Pack"] = true,
				["Bloom"] = true,
				["Hl"] = true
			},
			["High"] = {
				["Moon"] = 7,
				["Crows"] = 16,
				["Doubles"] = 4,
				["Cuts"] = 16,
				["Scarf"] = 9,
				["Debris"] = 24,
				["Shards"] = 12,
				["Jewels"] = 40,
				["Confetti"] = 60,
				["Bodies"] = 240,
				["Stars"] = 450,
				["Frames"] = 2,
				["Perches"] = 3,
				["Seam"] = true,
				["Pack"] = true,
				["Bloom"] = true,
				["Hl"] = true
			}
		},
		["Sounds"] = {
			["RbyWings"] = {
				["Id"] = 139887585493497,
				["Volume"] = 0.6,
				["Speed"] = 0.96,
				["Pool"] = 2
			},
			["RbyRing"] = {
				["Id"] = 1837829449,
				["Volume"] = 0.4,
				["Speed"] = 0.94,
				["Pool"] = 2
			},
			["RbyShing"] = {
				["Id"] = 8929026459,
				["Volume"] = 0.3,
				["Speed"] = 1.06,
				["Pool"] = 3
			},
			["RbyClang"] = {
				["Id"] = 9125819216,
				["Volume"] = 0.3,
				["Speed"] = 1.04,
				["Pool"] = 2
			},
			["RbyPort"] = {
				["Id"] = 119600335076441,
				["Volume"] = 0.4,
				["Speed"] = 1.08,
				["Pool"] = 3
			},
			["RbySuck"] = {
				["Id"] = 411286671,
				["Volume"] = 0.45,
				["Speed"] = 1.02
			},
			["RbyStorm"] = {
				["Id"] = 168586621,
				["Volume"] = 0.4,
				["Speed"] = 0.92
			},
			["RbyDraw"] = {
				["Id"] = 4681191260,
				["Volume"] = 0.45,
				["Speed"] = 1.04,
				["Pool"] = 2
			},
			["RbyTick"] = {
				["Id"] = 4621722813,
				["Volume"] = 0.35,
				["Speed"] = 1,
				["Pool"] = 6
			},
			["RbyLaunch"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.45,
				["Speed"] = 0.96
			},
			["RbyThunk"] = {
				["Id"] = 4678745096,
				["Volume"] = 0.35,
				["Speed"] = 0.98,
				["Pool"] = 3
			},
			["RbyBass"] = {
				["Id"] = 9045206449,
				["Volume"] = 0.4,
				["Speed"] = 0.94
			},
			["RbyOrch"] = {
				["Id"] = 18601481435,
				["Volume"] = 0.35,
				["Speed"] = 0.96
			}
		},
		["Long"] = {
			"RbyRumble",
			"RbyRiser",
			"RbyBuild",
			"RbyRing",
			"RbyOmen",
			"RbyBass",
			"RbyStorm",
			"RbyDawn"
		}
	}
	GameData.Config["SecretStrikeConfig"] = {
		["Name"] = "ULTRA LUCK",
		["Title"] = "ULTRA LUCK!",
		["Sub"] = "SECRET STRIKE",
		["Field"] = "SecretMiss",
		["CountField"] = "SecretStrikes",
		["ForceAttribute"] = "SecretStrikeForce",
		["SlowAttribute"] = "SecretSlowMo",
		["Enabled"] = true,
		["Chance"] = 0.01,
		["Pity"] = 300,
		["Gap"] = 5,
		["MinCatches"] = 1,
		["LuckMult"] = 10,
		["MinSize"] = 3,
		["MinMutation"] = "Gold",
		["Film"] = {
			["Length"] = 10.7,
			["SlamAt"] = 9.2,
			["ServerExtra"] = 8,
			["TimeoutExtra"] = 15,
			["SlamMin"] = 2,
			["SlamMax"] = 45,
			["AnnounceFallback"] = 30,
			["SpectatorRange"] = 650,
			["BannerHold"] = 3.6
		},
		["Space"] = {
			["Origin"] = Vector3.new(0, 5000, 0),
			["PlanetRadius"] = 1000,
			["PlanetGap"] = 420
		},
		["Assets"] = {
			["Folder"] = "Secret",
			["Planet"] = "HomePlanet",
			["Moon"] = "Moon",
			["Ringed"] = "RingPlanet",
			["Meteor"] = "MeteorCore",
			["Asteroids"] = {
				"AsteroidA",
				"AsteroidB",
				"AsteroidC"
			},
			["Rocks"] = {
				"CraterRockA",
				"CraterRockB"
			}
		},
		["Sky"] = {
			["Bk"] = 136543288280908,
			["Dn"] = 101194004448457,
			["Ft"] = 76228416654436,
			["Lf"] = 122630378851550,
			["Rt"] = 109101929411420,
			["Up"] = 140534034813494
		},
		["Look"] = {
			["Main"] = {
				Color3.fromRGB(255, 130, 245),
				Color3.fromRGB(150, 95, 255),
				Color3.fromRGB(80, 225, 255),
				Color3.fromRGB(255, 240, 160),
				["Stroke"] = Color3.fromRGB(18, 4, 48),
				["Shine"] = 0.65,
				["Pulse"] = true
			},
			["Sub"] = {
				Color3.fromRGB(255, 250, 200),
				Color3.fromRGB(255, 200, 60),
				["Stroke"] = Color3.fromRGB(60, 25, 0)
			},
			["Banner"] = {
				Color3.fromRGB(255, 150, 250),
				Color3.fromRGB(140, 110, 255),
				Color3.fromRGB(90, 230, 255),
				["Stroke"] = Color3.fromRGB(16, 4, 44),
				["Shine"] = 1.1
			}
		},
		["Colors"] = {
			["Violet"] = Color3.fromRGB(180, 92, 255),
			["Magenta"] = Color3.fromRGB(255, 80, 210),
			["Cyan"] = Color3.fromRGB(80, 225, 255),
			["Gold"] = Color3.fromRGB(255, 212, 64),
			["Fire"] = Color3.fromRGB(255, 140, 40),
			["Hot"] = Color3.fromRGB(255, 230, 140),
			["Ember"] = Color3.fromRGB(255, 70, 20),
			["Smoke"] = Color3.fromRGB(60, 45, 50),
			["Night"] = Color3.fromRGB(10, 6, 26)
		},
		["Budget"] = {
			["Lite"] = {
				["Stars"] = 90,
				["Nebula"] = 0,
				["Asteroids"] = 2,
				["Clouds"] = 10,
				["Rocks"] = 3,
				["Tear"] = 3,
				["Motes"] = 0,
				["Impact"] = false,
				["Blade"] = false,
				["AnimalAura"] = false,
				["Glitch"] = false,
				["Extra"] = false
			},
			["Low"] = {
				["Stars"] = 140,
				["Nebula"] = 0,
				["Asteroids"] = 4,
				["Clouds"] = 18,
				["Rocks"] = 4,
				["Tear"] = 5,
				["Motes"] = 30,
				["Impact"] = false,
				["Blade"] = false,
				["AnimalAura"] = true,
				["Glitch"] = true,
				["Extra"] = false
			},
			["Mid"] = {
				["Stars"] = 320,
				["Nebula"] = 5,
				["Asteroids"] = 7,
				["Clouds"] = 34,
				["Rocks"] = 6,
				["Tear"] = 9,
				["Motes"] = 60,
				["Impact"] = true,
				["Blade"] = true,
				["AnimalAura"] = true,
				["Glitch"] = true,
				["Extra"] = true
			},
			["High"] = {
				["Stars"] = 600,
				["Nebula"] = 9,
				["Asteroids"] = 11,
				["Clouds"] = 56,
				["Rocks"] = 8,
				["Tear"] = 9,
				["Motes"] = 90,
				["Impact"] = true,
				["Blade"] = true,
				["AnimalAura"] = true,
				["Glitch"] = true,
				["Extra"] = true
			}
		},
		["Sounds"] = {
			["Glitch"] = {
				["Id"] = 8880764455,
				["Volume"] = 0.765
			},
			["Sting"] = {
				["Id"] = 1841093061,
				["Volume"] = 0.833
			},
			["BassDrop"] = {
				["Id"] = 9045206449,
				["Volume"] = 0.918
			},
			["Orchestra"] = {
				["Id"] = 18601481435,
				["Volume"] = 0.882,
				["Pool"] = 2
			},
			["Bell"] = {
				["Id"] = 1259155076,
				["Volume"] = 0.561
			},
			["Choir"] = {
				["Id"] = 1846115874,
				["Volume"] = 0.686,
				["Loop"] = true
			},
			["Riser"] = {
				["Id"] = 9125626602,
				["Volume"] = 0.918
			},
			["ChargeUp"] = {
				["Id"] = 9125980459,
				["Volume"] = 0.735
			},
			["Energy"] = {
				["Id"] = 1841310110,
				["Volume"] = 0.816
			},
			["Blast"] = {
				["Id"] = 1840977366,
				["Volume"] = 0.833,
				["Pool"] = 2
			},
			["WhooshUp"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.867,
				["Pool"] = 2
			},
			["HeavyWhoosh"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.784,
				["Pool"] = 3
			},
			["Thrust"] = {
				["Id"] = 9120010041,
				["Volume"] = 0.612
			},
			["Wind"] = {
				["Id"] = 9125742262,
				["Volume"] = 0.686,
				["Loop"] = true
			},
			["Howl"] = {
				["Id"] = 9113286969,
				["Volume"] = 0.51,
				["Loop"] = true
			},
			["SpaceHum"] = {
				["Id"] = 9125351901,
				["Volume"] = 0.588,
				["Loop"] = true,
				["Muffle"] = true
			},
			["SpaceDrone"] = {
				["Id"] = 9119386571,
				["Volume"] = 0.357,
				["Loop"] = true,
				["Muffle"] = true
			},
			["Warp"] = {
				["Id"] = 96643104586269,
				["Volume"] = 0.686,
				["Pool"] = 4
			},
			["Slash"] = {
				["Id"] = 78007362166926,
				["Volume"] = 0.612,
				["Pool"] = 6
			},
			["Hit"] = {
				["Id"] = 99898153421775,
				["Volume"] = 0.735,
				["Pool"] = 6
			},
			["Impact"] = {
				["Id"] = 99303472069275,
				["Volume"] = 0.867,
				["Pool"] = 4
			},
			["Punch"] = {
				["Id"] = 9117969687,
				["Volume"] = 0.98,
				["Pool"] = 4
			},
			["Boom"] = {
				["Id"] = 9125401975,
				["Volume"] = 1.02,
				["Pool"] = 3
			},
			["BoomDeep"] = {
				["Id"] = 9125402735,
				["Volume"] = 0.98,
				["Pool"] = 2
			},
			["Shock"] = {
				["Id"] = 74149238738530,
				["Volume"] = 0.918,
				["Pool"] = 2
			},
			["Thunder"] = {
				["Id"] = 18650085033,
				["Volume"] = 0.833
			},
			["Fire"] = {
				["Id"] = 9082326368,
				["Volume"] = 0.816,
				["Loop"] = true
			},
			["Surge"] = {
				["Id"] = 96643104586269,
				["Volume"] = 0.784,
				["Pool"] = 2
			},
			["Explosion"] = {
				["Id"] = 597291504,
				["Volume"] = 0.918
			},
			["Debris"] = {
				["Id"] = 9114857307,
				["Volume"] = 0.882
			},
			["Crumble"] = {
				["Id"] = 8044058354,
				["Volume"] = 0.714
			},
			["Chime"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.882,
				["Pool"] = 2
			},
			["Sparkle"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.612,
				["Pool"] = 4
			},
			["Crowd"] = {
				["Id"] = 9120974708,
				["Volume"] = 0.735,
				["Start"] = 0.42
			},
			["Jackpot"] = {
				["Id"] = 9119220836,
				["Volume"] = 0.816,
				["Start"] = 0.3
			},
			["Land"] = {
				["Id"] = 9125401975,
				["Volume"] = 0.686
			},
			["Sheath"] = {
				["Id"] = 131582996412900,
				["Volume"] = 0.867
			}
		}
	}
	GameData.Config["SellConfig"] = {
		["PetSeconds"] = 180,
		["EggSeconds"] = 45,
		["MaxBatch"] = 200
	}
	GameData.Config["SellLookConfig"] = {
		["Width"] = 900,
		["Height"] = 720,
		["Margin"] = 40,
		["ExtraHeight"] = 80,
		["Z"] = 2,
		["Pad"] = 24,
		["Position"] = UDim2.fromScale(0.5, 0.5),
		["CompactBelow"] = 520,
		["CompactMargin"] = 14,
		["CompactHeight"] = 560,
		["Title"] = "Sell Your Animals",
		["Header"] = {
			["Icon"] = 96,
			["IconX"] = 56,
			["TitleLeft"] = 112,
			["TitleWidth"] = 560,
			["Colors"] = {
				Color3.fromRGB(98, 230, 214)
			}
		},
		["Value"] = {
			["Top"] = 96,
			["Height"] = 118,
			["Caption"] = "BACKPACK WORTH",
			["CaptionSize"] = 24,
			["Cash"] = 66,
			["TotalSize"] = 56,
			["ButtonSize"] = 40,
			["Inset"] = 22,
			["Colors"] = {
				Color3.fromRGB(60, 66, 96)
			},
			["CaptionColor"] = Color3.fromRGB(214, 222, 240),
			["Button"] = Vector2.new(360, 72),
			["Ready"] = {
				Color3.fromRGB(150, 255, 110)
			},
			["Off"] = {
				Color3.fromRGB(165, 165, 175)
			}
		},
		["Heading"] = {
			["Top"] = 226,
			["Height"] = 44,
			["PillWidth"] = 330,
			["PillHeight"] = 42,
			["LineWidth"] = 220,
			["LineInset"] = 26,
			["TextSize"] = 30,
			["CountColor"] = "#FFD84A",
			["Backpack"] = "Backpack",
			["Base"] = "In Your Base",
			["LineColor"] = Color3.fromRGB(150, 165, 195),
			["Colors"] = {
				Color3.fromRGB(64, 78, 110)
			}
		},
		["List"] = {
			["Top"] = 282,
			["Bottom"] = 18,
			["Gap"] = 12,
			["PadTop"] = 6,
			["PadBottom"] = 12,
			["PadLeft"] = 4,
			["ScrollBar"] = 8,
			["ScrollColor"] = Color3.fromRGB(156, 172, 200)
		},
		["Row"] = {
			["Width"] = 836,
			["Height"] = 108,
			["Tile"] = 88,
			["NameX"] = 116,
			["NameY"] = 12,
			["NameHeight"] = 42,
			["NameSize"] = 32,
			["IncomeY"] = 60,
			["IncomeWidth"] = 190,
			["IncomeHeight"] = 34,
			["IncomeSize"] = 26,
			["PriceWidth"] = 200,
			["PriceY"] = 10,
			["PriceHeight"] = 40,
			["PriceSize"] = 36,
			["SellSize"] = 30,
			["SellY"] = 52,
			["Right"] = 16,
			["BaseSize"] = 20,
			["Note"] = 46,
			["Colors"] = {
				Color3.fromRGB(60, 66, 96)
			},
			["PenColors"] = {
				Color3.fromRGB(56, 104, 72)
			},
			["Sell"] = Vector2.new(164, 48),
			["Base"] = Vector2.new(116, 30),
			["BaseColors"] = {
				Color3.fromRGB(140, 240, 120)
			}
		},
		["Empty"] = {
			["Title"] = "NO ANIMALS TO SELL",
			["Sub"] = "Strike animals in the field and bring them here!",
			["Note"] = "Your backpack is empty. Strike animals in the field!"
		},
		["Confirm"] = {
			["Width"] = 680,
			["Height"] = 436,
			["Margin"] = 40,
			["CompactMargin"] = 14,
			["Title"] = "Confirm Sale",
			["Icon"] = "rbxassetid://85668550692264",
			["IconSize"] = 88,
			["IconX"] = 56,
			["TitleLeft"] = 108,
			["TitleWidth"] = 440,
			["Shift"] = 20,
			["CountColor"] = "#FFD84A",
			["Rare"] = "This one is rare!",
			["RareAll"] = "%d of them %s rare!",
			["Card"] = {
				["Top"] = 100,
				["Height"] = 212,
				["Colors"] = {
					Color3.fromRGB(60, 66, 96)
				}
			},
			["Question"] = {
				["Y"] = 14,
				["Height"] = 80,
				["Size"] = 34,
				["Inset"] = 22
			},
			["Value"] = {
				["Y"] = 96,
				["Height"] = 64,
				["Size"] = 58,
				["Cash"] = 58,
				["Gap"] = 8
			},
			["Note"] = {
				["Y"] = 166,
				["Width"] = 400,
				["Height"] = 34,
				["Size"] = 24,
				["Icon"] = 30,
				["Colors"] = {
					Color3.fromRGB(255, 128, 128)
				}
			},
			["Buttons"] = {
				["Top"] = 332,
				["Width"] = 270,
				["Height"] = 80,
				["Gap"] = 28,
				["TextSize"] = 44,
				["CancelText"] = "Cancel",
				["YesText"] = "Confirm",
				["Cancel"] = {
					Color3.fromRGB(255, 128, 122)
				},
				["Yes"] = {
					Color3.fromRGB(150, 255, 110)
				}
			}
		},
		["Motion"] = {
			["From"] = 0.72,
			["Step"] = 0.045,
			["Delay"] = 0.06,
			["MaxRows"] = 5,
			["Info"] = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		}
	}
	GameData.Config["SetPieceConfig"] = {
		["Variants"] = {
			["Rainbow"] = {
				"SevenShadows",
				"RainbowOrbit"
			},
			["Ruby"] = {
				"CrimsonMoon",
				"RubyEclipse"
			},
			["Emerald"] = {
				"JadeSerpent",
				"WorldTree"
			}
		},
		["ForceAttribute"] = "SetPieceForce"
	}
	GameData.Config["SettingsConfig"] = {
		["Keys"] = {
			["Music"] = {
				["Kind"] = "Volume",
				["Default"] = 1
			},
			["Sfx"] = {
				["Kind"] = "Volume",
				["Default"] = 1
			},
			["OtherPets"] = {
				["Kind"] = "Toggle",
				["Default"] = true
			},
			["OwnPets"] = {
				["Kind"] = "Toggle",
				["Default"] = true
			},
			["LowPerf"] = {
				["Kind"] = "Toggle",
				["Default"] = false
			},
			["NormalSize"] = {
				["Kind"] = "Toggle",
				["Default"] = false
			}
		},
		["AttributePrefix"] = "Setting",
		["MusicGroup"] = "Music",
		["SfxGroup"] = "SFX",
		["FilmLimit"] = {
			["Threshold"] = -10,
			["Ratio"] = 20,
			["Attack"] = 0.001,
			["Release"] = 0.12
		},
		["MusicSounds"] = {
			["LobbyMusic"] = true,
			["LobbyAmbience"] = true,
			["WeatherMusic"] = true
		}
	}
	GameData.Config["SettingsLookConfig"] = {
		["Width"] = 760,
		["Height"] = 712,
		["Margin"] = 40,
		["ExtraHeight"] = 80,
		["Z"] = 2,
		["Pad"] = 24,
		["Position"] = UDim2.fromScale(0.5, 0.5),
		["CompactBelow"] = 520,
		["CompactMargin"] = 14,
		["Title"] = "Settings",
		["Header"] = {
			["Icon"] = "rbxassetid://116518168911754",
			["IconSize"] = 86,
			["IconX"] = 56,
			["TitleLeft"] = 108,
			["TitleWidth"] = 420,
			["Colors"] = {
				Color3.fromRGB(118, 200, 255)
			}
		},
		["Rows"] = {
			["Top"] = 100,
			["Gap"] = 12
		},
		["Row"] = {
			["Height"] = 88,
			["Tile"] = 70,
			["IconInset"] = 6,
			["TitleX"] = 104,
			["TitleY"] = 9,
			["TitleHeight"] = 38,
			["TitleSize"] = 32,
			["SubY"] = 48,
			["SubHeight"] = 28,
			["SubSize"] = 22,
			["Right"] = 20,
			["Colors"] = {
				Color3.fromRGB(60, 66, 96)
			},
			["SubColor"] = Color3.fromRGB(198, 206, 228)
		},
		["Slider"] = {
			["Width"] = 236,
			["Height"] = 30,
			["KnobWidth"] = 40,
			["KnobHeight"] = 48,
			["PctWidth"] = 82,
			["PctGap"] = 10,
			["PctSize"] = 28,
			["Track"] = Color3.fromRGB(14, 16, 24),
			["Fill"] = {
				Color3.fromRGB(255, 232, 110)
			}
		},
		["Toggle"] = {
			["Width"] = 136,
			["Height"] = 54,
			["Knob"] = 42,
			["Inset"] = 6,
			["TextSize"] = 28,
			["On"] = {
				Color3.fromRGB(176, 255, 124)
			},
			["Off"] = {
				Color3.fromRGB(255, 132, 126)
			},
			["Info"] = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		},
		["Items"] = {
			{
				["Key"] = "Music",
				["Title"] = "Music",
				["Sub"] = "Background music",
				["Icon"] = "rbxassetid://123344528582563",
				["Tile"] = {
					Color3.fromRGB(255, 150, 230)
				}
			},
			{
				["Key"] = "Sfx",
				["Title"] = "Sound Effects",
				["Sub"] = "Hits, coins and clicks",
				["Icon"] = "rbxassetid://97557296951552",
				["Tile"] = {
					Color3.fromRGB(130, 226, 255)
				}
			},
			{
				["Key"] = "OtherPets",
				["Title"] = "View Other\'s Pets",
				["Sub"] = "Show the animals of other players",
				["Icon"] = "rbxassetid://123690794001223",
				["Tile"] = {
					Color3.fromRGB(196, 176, 255)
				}
			},
			{
				["Key"] = "OwnPets",
				["Title"] = "View Your Pets",
				["Sub"] = "Show your own animals",
				["Icon"] = "rbxassetid://111213487840671",
				["Tile"] = {
					Color3.fromRGB(255, 214, 120)
				}
			},
			{
				["Key"] = "LowPerf",
				["Title"] = "Low Performance Mode",
				["Sub"] = "Fewer effects for slow devices",
				["Icon"] = "rbxassetid://113302633561120",
				["Tile"] = {
					Color3.fromRGB(150, 236, 130)
				}
			},
			{
				["Key"] = "NormalSize",
				["Title"] = "Normal Animal Size",
				["Sub"] = "Show every animal at its normal size",
				["Icon"] = "rbxassetid://111879260425509",
				["Tile"] = {
					Color3.fromRGB(255, 196, 140)
				}
			}
		},
		["Motion"] = {
			["From"] = 0.72,
			["Step"] = 0.045,
			["Delay"] = 0.06,
			["Info"] = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		}
	}
	GameData.Config["ShopItemConfig"] = {
		["Shops"] = {
			["Trail"] = {
				["Attribute"] = "EquippedTrail",
				["Sale"] = false,
				["Items"] = {
					{
						["Id"] = "GreyTrail",
						["Name"] = "Grey Trail",
						["Rarity"] = "Common",
						["Mult"] = 1.5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://124979684834434"
					},
					{
						["Id"] = "MeadowTrail",
						["Name"] = "Meadow Trail",
						["Rarity"] = "Common",
						["Mult"] = 1.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://114114122539455",
						["Reward"] = true
					},
					{
						["Id"] = "LeafTrail",
						["Name"] = "Leaf Trail",
						["Rarity"] = "Common",
						["Mult"] = 2,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://72123431132764",
						["Reward"] = true
					},
					{
						["Id"] = "SandTrail",
						["Name"] = "Sand Trail",
						["Rarity"] = "Uncommon",
						["Mult"] = 2.25,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://97493348962079",
						["Reward"] = true
					},
					{
						["Id"] = "PineTrail",
						["Name"] = "Pine Trail",
						["Rarity"] = "Uncommon",
						["Mult"] = 2.5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://138076052763478",
						["Reward"] = true
					},
					{
						["Id"] = "BlizzardTrail",
						["Name"] = "Blizzard Trail",
						["Rarity"] = "Rare",
						["Mult"] = 2.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://109864617493651",
						["Reward"] = true
					},
					{
						["Id"] = "CanyonTrail",
						["Name"] = "Canyon Trail",
						["Rarity"] = "Rare",
						["Mult"] = 3,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://70991308740748",
						["Reward"] = true
					},
					{
						["Id"] = "LavaTrail",
						["Name"] = "Lava Trail",
						["Rarity"] = "Epic",
						["Mult"] = 3.25,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://90098826296112",
						["Reward"] = true
					},
					{
						["Id"] = "ToxicTrail",
						["Name"] = "Toxic Trail",
						["Rarity"] = "Epic",
						["Mult"] = 3.5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://114483710063671",
						["Reward"] = true
					},
					{
						["Id"] = "StarlightTrail",
						["Name"] = "Starlight Trail",
						["Rarity"] = "Legendary",
						["Mult"] = 3.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://99429352321648",
						["Reward"] = true
					},
					{
						["Id"] = "LunarTrail",
						["Name"] = "Lunar Trail",
						["Rarity"] = "Legendary",
						["Mult"] = 4,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://124550412607814",
						["Reward"] = true
					},
					{
						["Id"] = "HaloTrail",
						["Name"] = "Halo Trail",
						["Rarity"] = "Mythic",
						["Mult"] = 4.25,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://100939706855291",
						["Reward"] = true
					},
					{
						["Id"] = "ThunderTrail",
						["Name"] = "Thunder Trail",
						["Rarity"] = "Mythic",
						["Mult"] = 4.5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://134925908970546",
						["Reward"] = true
					},
					{
						["Id"] = "SporeTrail",
						["Name"] = "Spore Trail",
						["Rarity"] = "Cosmic",
						["Mult"] = 4.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://133679729646375",
						["Reward"] = true
					},
					{
						["Id"] = "SprinkleTrail",
						["Name"] = "Sprinkle Trail",
						["Rarity"] = "Cosmic",
						["Mult"] = 5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://81844447600046",
						["Reward"] = true
					},
					{
						["Id"] = "CrystalTrail",
						["Name"] = "Crystal Trail",
						["Rarity"] = "Secret",
						["Mult"] = 5.25,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://84014191890930",
						["Reward"] = true
					},
					{
						["Id"] = "TreasureTrail",
						["Name"] = "Treasure Trail",
						["Rarity"] = "Secret",
						["Mult"] = 5.5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://106267348412869",
						["Reward"] = true
					},
					{
						["Id"] = "AbyssTrail",
						["Name"] = "Abyss Trail",
						["Rarity"] = "Eternal",
						["Mult"] = 5.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://79690448067160",
						["Reward"] = true
					},
					{
						["Id"] = "AuroraTrail",
						["Name"] = "Aurora Trail",
						["Rarity"] = "Eternal",
						["Mult"] = 6,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://99976891398041",
						["Reward"] = true
					},
					{
						["Id"] = "CandyCaneTrail",
						["Name"] = "Candy Cane Trail",
						["Rarity"] = "Eternal",
						["Mult"] = 6.1,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://135217666241993",
						["Reward"] = true
					},
					{
						["Id"] = "JingleTrail",
						["Name"] = "Jingle Trail",
						["Rarity"] = "Eternal",
						["Mult"] = 6.2,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://103187258805613",
						["Reward"] = true
					},
					{
						["Id"] = "ToyworksTrail",
						["Name"] = "Toyworks Trail",
						["Rarity"] = "Eternal",
						["Mult"] = 6.3,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://135217666241993",
						["Reward"] = true
					},
					{
						["Id"] = "MidnightGalaxyTrail",
						["Name"] = "Galaxy Trail",
						["Rarity"] = "Limited",
						["Mult"] = 6.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://99429352321648",
						["Reward"] = true
					},
					{
						["Id"] = "ExpressTrail",
						["Name"] = "Express Trail",
						["Rarity"] = "Limited",
						["Mult"] = 6.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://106267348412869",
						["Reward"] = true
					},
					{
						["Id"] = "MysticTrail",
						["Name"] = "Mystic Trail",
						["Rarity"] = "Divine",
						["Mult"] = 6.25,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://100818338244142",
						["Reward"] = true
					},
					{
						["Id"] = "ScaledTrail",
						["Name"] = "Scaly Trail",
						["Rarity"] = "Limited",
						["Mult"] = 6.5,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://125234836985567",
						["Reward"] = true
					},
					{
						["Id"] = "SnowflakeTrail",
						["Name"] = "Snowflake Trail",
						["Rarity"] = "Limited",
						["Mult"] = 6.75,
						["Price"] = 0,
						["Robux"] = 0,
						["ProductId"] = 0,
						["Icon"] = "rbxassetid://84067932379503",
						["Reward"] = true
					},
					{
						["Id"] = "GreenTrail",
						["Name"] = "Green Trail",
						["Rarity"] = "Uncommon",
						["Mult"] = 2,
						["Price"] = 10000,
						["Robux"] = 9,
						["ProductId"] = 3736180974,
						["Icon"] = "rbxassetid://123112554941989"
					},
					{
						["Id"] = "BlueTrail",
						["Name"] = "Blue Trail",
						["Rarity"] = "Rare",
						["Mult"] = 2.5,
						["Price"] = 250000,
						["Robux"] = 19,
						["ProductId"] = 3736180986,
						["Icon"] = "rbxassetid://98532974440637"
					},
					{
						["Id"] = "PurpleTrail",
						["Name"] = "Purple Trail",
						["Rarity"] = "Epic",
						["Mult"] = 3,
						["Price"] = 5000000,
						["Robux"] = 39,
						["ProductId"] = 3736180999,
						["Icon"] = "rbxassetid://104705958129689"
					},
					{
						["Id"] = "GoldenTrail",
						["Name"] = "Golden Trail",
						["Rarity"] = "Legendary",
						["Mult"] = 3.5,
						["Price"] = 150000000,
						["Robux"] = 79,
						["ProductId"] = 3736181013,
						["Icon"] = "rbxassetid://95578397961469"
					},
					{
						["Id"] = "RedTrail",
						["Name"] = "Red Trail",
						["Rarity"] = "Mythic",
						["Mult"] = 4,
						["Price"] = 5000000000,
						["Robux"] = 149,
						["ProductId"] = 3736181029,
						["Icon"] = "rbxassetid://85332711488249"
					},
					{
						["Id"] = "GalaxyTrail",
						["Name"] = "Galactic Trail",
						["Rarity"] = "Cosmic",
						["Mult"] = 5,
						["Price"] = 250000000000,
						["Robux"] = 249,
						["ProductId"] = 3736181044,
						["Icon"] = "rbxassetid://95021693258598"
					},
					{
						["Id"] = "SecretTrail",
						["Name"] = "Secret Trail",
						["Rarity"] = "Secret",
						["Mult"] = 7,
						["Price"] = 15000000000000,
						["Robux"] = 399,
						["ProductId"] = 3736181063,
						["Icon"] = "rbxassetid://74449397298249"
					},
					{
						["Id"] = "EternalTrail",
						["Name"] = "Eternal Trail",
						["Rarity"] = "Eternal",
						["Mult"] = 10,
						["Price"] = 1000000000000000,
						["Robux"] = 649,
						["ProductId"] = 3736181079,
						["Icon"] = "rbxassetid://140701545859527"
					},
					{
						["Id"] = "DivineTrail",
						["Name"] = "Divine Trail",
						["Rarity"] = "Divine",
						["Mult"] = 14,
						["Price"] = 7.5e16,
						["Robux"] = 999,
						["ProductId"] = 3736181320,
						["Icon"] = "rbxassetid://127982470186143"
					},
					{
						["Id"] = "MoonbloomTrail",
						["Name"] = "Moonbloom Trail",
						["Rarity"] = "Divine",
						["Mult"] = 20,
						["Price"] = 1e18,
						["Robux"] = 1499,
						["ProductId"] = 3736181514,
						["Icon"] = "rbxassetid://94180028233579"
					}
				}
			}
		}
	}
	GameData.Config["ShopLookConfig"] = {
		["Window"] = {
			["Width"] = 990,
			["Height"] = 712,
			["Corner"] = 22,
			["Stroke"] = 4,
			["FillTransparency"] = 0.12,
			["Margin"] = 40,
			["ExtraHeight"] = 100,
			["CompactBelow"] = 520,
			["CompactMargin"] = 14,
			["CompactHeight"] = 522,
			["Fill"] = Color3.fromRGB(17, 17, 24),
			["Rim"] = {
				["Inset"] = 3,
				["Thickness"] = 3,
				["Top"] = 0.8,
				["Bottom"] = 0.9,
				["Color"] = Color3.fromRGB(255, 255, 255)
			}
		},
		["Header"] = {
			["Height"] = 82,
			["BandHeight"] = 106,
			["StudTransparency"] = 0.8,
			["StudTile"] = 66,
			["Divider"] = 4,
			["Title"] = "Shop",
			["TitleSize"] = 54,
			["TitleInset"] = 30,
			["TitleStroke"] = 4,
			["Colors"] = {
				Color3.fromRGB(140, 76, 255)
			},
			["TitleColors"] = {
				Color3.fromRGB(255, 255, 255)
			},
			["Close"] = {
				["Size"] = 58,
				["Inset"] = 13,
				["Top"] = 12,
				["Colors"] = {
					Color3.fromRGB(255, 128, 122)
				},
				["Edge"] = Color3.fromRGB(117, 29, 34)
			},
			["Gift"] = {
				["Width"] = 156,
				["Height"] = 58,
				["Gap"] = 12,
				["Text"] = "GIFTS!",
				["TextSize"] = 36,
				["IconSize"] = 76,
				["Colors"] = {
					Color3.fromRGB(112, 228, 255)
				}
			}
		},
		["Content"] = {
			["Left"] = 20,
			["Top"] = 12,
			["Bottom"] = 12,
			["RowWidth"] = 932,
			["Gap"] = 18,
			["PadTop"] = 14,
			["PadBottom"] = 14,
			["PadLeft"] = 13,
			["ScrollBar"] = 8,
			["ScrollColor"] = Color3.fromRGB(156, 172, 200)
		},
		["Shine"] = {
			["Transparency"] = 0.82,
			["Rotation"] = 25,
			["Bands"] = {
				{
					0.39,
					0.61
				},
				{
					0.37,
					0.63
				}
			},
			["Offsets"] = {
				-0.33,
				0.18
			}
		},
		["Card"] = {
			["Corner"] = 17,
			["Stroke"] = 4,
			["RimInset"] = 3,
			["RimThickness"] = 3,
			["RimLighten"] = 0.55,
			["RimTop"] = 0,
			["RimBottom"] = 0.4,
			["RayTransparency"] = 0.35,
			["RaySpeed"] = 24,
			["SwirlSpeed"] = -14
		},
		["Button"] = {
			["Corner"] = 14,
			["Stroke"] = 3,
			["PriceSize"] = 40,
			["LabelStroke"] = 3.5,
			["Sweep"] = 5
		},
		["Pill"] = {
			["Transparency"] = 0.45,
			["Stroke"] = 4,
			["TextSize"] = 25,
			["IconSize"] = 30
		},
		["Badge"] = {
			["Width"] = 190,
			["Height"] = 34,
			["X"] = 13,
			["Y"] = 9,
			["Rotation"] = -3,
			["TextSize"] = 24
		},
		["Odds"] = {
			["Width"] = 94,
			["Height"] = 34,
			["Corner"] = 9,
			["Transparency"] = 0.15,
			["TextSize"] = 28
		},
		["Heading"] = {
			["Height"] = 46,
			["PillWidth"] = 352,
			["PillHeight"] = 42,
			["LineWidth"] = 236,
			["LineInset"] = 30,
			["TextSize"] = 30,
			["LineColor"] = Color3.fromRGB(150, 165, 195),
			["Colors"] = {
				Color3.fromRGB(64, 78, 110)
			}
		},
		["Pack"] = {
			["Width"] = 216,
			["Height"] = 296,
			["Gap"] = 22,
			["RaySize"] = 264,
			["IconSize"] = 150,
			["PillY"] = 203,
			["PillWidth"] = 186,
			["PillHeight"] = 34,
			["BuyY"] = 244,
			["BuyWidth"] = 198,
			["BuyHeight"] = 44,
			["RayCenter"] = Vector2.new(108, 122),
			["IconCenter"] = Vector2.new(108, 124)
		},
		["Dice"] = {
			["Width"] = 294,
			["BuyWidth"] = 276,
			["Height"] = 316,
			["TitleY"] = 8,
			["TitleSize"] = 28,
			["OddsY"] = 62,
			["ArtSize"] = 178,
			["OwnedY"] = 214,
			["OwnedWidth"] = 136,
			["OwnedHeight"] = 40,
			["BuyY"] = 262,
			["ArtCenter"] = Vector2.new(140, 138)
		},
		["Pass"] = {
			["Width"] = 455,
			["Height"] = 266,
			["TitleSize"] = 34,
			["IconCircle"] = 164,
			["IconSize"] = 128,
			["DescSize"] = 30,
			["BuyWidth"] = 226,
			["BuyHeight"] = 58,
			["CircleTransparency"] = 0.5,
			["Circle"] = Color3.fromRGB(255, 255, 255)
		},
		["Codes"] = {
			["Height"] = 172,
			["TitleSize"] = 32,
			["Title"] = "Got a code? Enter it for free rewards!",
			["Placeholder"] = "Type a code...",
			["BoxWidth"] = 652,
			["Redeem"] = "REDEEM",
			["Box"] = Color3.fromRGB(40, 44, 60),
			["Colors"] = {
				Color3.fromRGB(35, 170, 255)
			}
		},
		["Featured"] = {
			["Height"] = 388,
			["OverlayTransparency"] = 0.1,
			["OverlayRotation"] = 20,
			["TitleSize"] = 50,
			["BadgeSize"] = 32,
			["OddsWidth"] = 156,
			["OddsHeight"] = 48,
			["RaySize"] = 350,
			["RayTransparency"] = 0.22,
			["SwirlSize"] = 470,
			["SwirlTransparency"] = 0.42,
			["TileGap"] = 9,
			["TileLeft"] = 252,
			["TileBottom"] = 258,
			["TileTransparency"] = 0.22,
			["ChanceSize"] = 25,
			["BuyLabelY"] = 274,
			["BuyY"] = 306,
			["BuyWidth"] = 208,
			["BuyHeight"] = 62,
			["BuyGap"] = 12,
			["RayCenter"] = Vector2.new(124, 218),
			["EggSize"] = Vector2.new(296, 340),
			["EggPos"] = Vector2.new(-22, 48),
			["Tiles"] = {
				86,
				92,
				98,
				104,
				110,
				116
			},
			["TileFill"] = Color3.fromRGB(38, 55, 64),
			["ChanceColor"] = Color3.fromRGB(255, 248, 191),
			["Stars"] = {
				{
					26,
					86,
					42
				},
				{
					210,
					86,
					54
				},
				{
					470,
					84,
					38
				},
				{
					892,
					86,
					33
				}
			}
		},
		["Rainbow"] = {
			["Height"] = 276,
			["SwirlSize"] = 410,
			["SwirlTransparency"] = 0.3,
			["BuyWidth"] = 320,
			["Colors"] = {
				Color3.fromRGB(255, 96, 96),
				Color3.fromRGB(255, 176, 64),
				Color3.fromRGB(255, 238, 70),
				Color3.fromRGB(92, 235, 110),
				Color3.fromRGB(64, 210, 255),
				Color3.fromRGB(120, 110, 255),
				Color3.fromRGB(232, 88, 255)
			}
		},
		["Plus"] = {
			["Height"] = 396
		},
		["Gift"] = {
			["Width"] = 648,
			["Height"] = 530,
			["Z"] = 50,
			["Dim"] = 0.55,
			["HeaderColors"] = {
				Color3.fromRGB(112, 228, 255)
			},
			["Icon"] = 66,
			["IconX"] = 50,
			["TitleLeft"] = 96,
			["Pad"] = 22,
			["AskTop"] = 12,
			["AskSize"] = 34,
			["AskHeight"] = 46,
			["ListGap"] = 6,
			["ListBottom"] = 16,
			["Gap"] = 12,
			["ScrollBar"] = 6,
			["Row"] = {
				["Width"] = 594,
				["Height"] = 108,
				["Corner"] = 16,
				["Stroke"] = 4,
				["Shine"] = 0.93,
				["Color"] = Color3.fromRGB(27, 29, 40)
			},
			["Avatar"] = {
				["Size"] = 84,
				["Inset"] = 12
			},
			["NameX"] = 112,
			["NameWidth"] = 284,
			["NameSize"] = 37,
			["HandleSize"] = 24,
			["HandleColor"] = Color3.fromRGB(176, 186, 206),
			["Pick"] = {
				["Width"] = 166,
				["Height"] = 72,
				["CenterX"] = 494,
				["TextSize"] = 30
			},
			["ForWhom"] = {
				["Top"] = 10,
				["Height"] = 66,
				["Face"] = 62,
				["FaceX"] = 72,
				["TextX"] = 148,
				["TextSize"] = 37,
				["NameColor"] = "#64CCFF",
				["Back"] = Vector2.new(62, 56)
			},
			["OfferHeight"] = 122,
			["Pic"] = {
				["Size"] = 94,
				["Inset"] = 14,
				["Corner"] = 14,
				["Color"] = Color3.fromRGB(40, 44, 60)
			},
			["OfferX"] = 120,
			["OfferWidth"] = 172,
			["OfferNameSize"] = 30,
			["OfferLineSize"] = 20,
			["LineColor"] = Color3.fromRGB(212, 214, 226),
			["Odds"] = {
				["Width"] = 122,
				["Height"] = 54,
				["CenterX"] = 362,
				["TextSize"] = 28
			},
			["Buy"] = {
				["Width"] = 148,
				["Height"] = 70,
				["CenterX"] = 508,
				["TextSize"] = 40
			},
			["Off"] = {
				["Width"] = 166,
				["Height"] = 64,
				["CenterX"] = 494,
				["TextSize"] = 26
			}
		},
		["Motion"] = {
			["CardFrom"] = 0.7,
			["CardStep"] = 0.03,
			["MaxCards"] = 18,
			["CardInfo"] = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		},
		["Sparkle"] = "rbxassetid://97309968454078",
		["Rays"] = "rbxassetid://88606054771912",
		["Swirl"] = "rbxassetid://86161705157587"
	}
	GameData.Config["ShopPackConfig"] = {
		["CashPassMult"] = 2,
		["RestrictedText"] = "This item isn\'t available for your account.",
		["RestrictedAttribute"] = "RandomItemsRestricted",
		["Hidden"] = {},
		["Perks"] = {
			["Money2x"] = {
				["Key"] = "Money2x",
				["Field"] = "PassCash",
				["Title"] = "2x MONEY",
				["Desc"] = "Double money from every animal!",
				["Done"] = "2x MONEY UNLOCKED!",
				["Price"] = 149,
				["ProductId"] = 0,
				["OldProductId"] = 3736185906,
				["PassId"] = 2107361048
			},
			["Range2x"] = {
				["Key"] = "Range2x",
				["Field"] = "PassRange",
				["Price"] = 149,
				["ProductId"] = 0,
				["OldProductId"] = 3736185917,
				["PassId"] = 2107295399,
				["LegacyOnly"] = true,
				["Desc"] = "Permanently gain "
			},
			["VIP"] = {
				["Key"] = "VIP",
				["Field"] = "PerkVIP",
				["Title"] = "VIP",
				["Desc"] = "",
				["Done"] = "",
				["Price"] = 0,
				["ProductId"] = 0,
				["PassId"] = 0,
				["Retired"] = true
			}
		},
		["PerkOrder"] = {
			"Money2x",
			"Range2x"
		},
		["ShopPerks"] = {
			"Money2x"
		},
		["LuckySlash"] = {
			["Name"] = "Lucky Slash",
			["Plural"] = "Lucky Slashes",
			["Bundles"] = {
				{
					["Key"] = "Lucky1",
					["Kind"] = "Lucky",
					["Name"] = "Lucky Slash",
					["Count"] = 1,
					["Price"] = 14,
					["ProductId"] = 3738561572,
					["Random"] = true
				},
				{
					["Key"] = "Lucky3",
					["Kind"] = "Lucky",
					["Name"] = "3x Lucky Slash",
					["Count"] = 3,
					["Price"] = 39,
					["ProductId"] = 3738561601,
					["Random"] = true,
					["Badge"] = "Good"
				},
				{
					["Key"] = "Lucky10",
					["Kind"] = "Lucky",
					["Name"] = "10x Lucky Slash",
					["Count"] = 10,
					["Price"] = 119,
					["ProductId"] = 3738561623,
					["Random"] = true,
					["Badge"] = "Most"
				}
			}
		},
		["Products"] = {
			{
				["Key"] = "Christmas1",
				["Kind"] = "Christmas",
				["Name"] = "Christmas Egg x1",
				["Count"] = 1,
				["Price"] = 79,
				["ProductId"] = 3739554100,
				["Random"] = true
			},
			{
				["Key"] = "Christmas3",
				["Kind"] = "Christmas",
				["Name"] = "Christmas Egg x3",
				["Count"] = 3,
				["Price"] = 199,
				["ProductId"] = 3739554134,
				["Random"] = true
			},
			{
				["Key"] = "Christmas10",
				["Kind"] = "Christmas",
				["Name"] = "Christmas Egg x10",
				["Count"] = 10,
				["Price"] = 649,
				["ProductId"] = 3739554167,
				["Random"] = true
			},
			{
				["Key"] = "Scaled1",
				["Kind"] = "Scaled",
				["Name"] = "Scaling Egg x1",
				["Count"] = 1,
				["Price"] = 80,
				["ProductId"] = 3738561194,
				["OldProductId"] = 3736180828,
				["Random"] = true
			},
			{
				["Key"] = "Scaled3",
				["Kind"] = "Scaled",
				["Name"] = "Scaling Egg x3",
				["Count"] = 3,
				["Price"] = 240,
				["ProductId"] = 3738561230,
				["OldProductId"] = 3736180834,
				["Random"] = true
			},
			{
				["Key"] = "Scaled10",
				["Kind"] = "Scaled",
				["Name"] = "Scaling Egg x10",
				["Count"] = 10,
				["Price"] = 725,
				["ProductId"] = 3738561256,
				["OldProductId"] = 3736180843,
				["Random"] = true
			},
			{
				["Key"] = "Rainbow1",
				["Kind"] = "Rainbow",
				["Name"] = "Prism Egg x1",
				["Count"] = 1,
				["Price"] = 99,
				["ProductId"] = 3738561278,
				["Random"] = true,
				["Retired"] = true
			},
			{
				["Key"] = "Rainbow3",
				["Kind"] = "Rainbow",
				["Name"] = "Prism Egg x3",
				["Count"] = 3,
				["Price"] = 249,
				["ProductId"] = 3738561304,
				["Random"] = true,
				["Retired"] = true
			},
			{
				["Key"] = "Crate1",
				["Kind"] = "Crate",
				["Name"] = "Sword Crate x1",
				["Count"] = 1,
				["Price"] = 80,
				["ProductId"] = 3743616517,
				["Random"] = true
			},
			{
				["Key"] = "Crate3",
				["Kind"] = "Crate",
				["Name"] = "Sword Crate x3",
				["Count"] = 3,
				["Price"] = 240,
				["ProductId"] = 3743616565,
				["Random"] = true
			},
			{
				["Key"] = "Crate10",
				["Kind"] = "Crate",
				["Name"] = "Sword Crate x10",
				["Count"] = 10,
				["Price"] = 725,
				["ProductId"] = 3743616611,
				["Random"] = true
			},
			{
				["Key"] = "Money1",
				["Kind"] = "Money",
				["Name"] = "Money Pouch",
				["Minutes"] = 5,
				["Min"] = 50000,
				["Price"] = 24,
				["ProductId"] = 3738561332,
				["OldProductId"] = 3736185993
			},
			{
				["Key"] = "Money2",
				["Kind"] = "Money",
				["Name"] = "Money Stack",
				["Minutes"] = 30,
				["Min"] = 100000,
				["Price"] = 59,
				["ProductId"] = 3738561358,
				["OldProductId"] = 3736186002,
				["Badge"] = "Good"
			},
			{
				["Key"] = "Money3",
				["Kind"] = "Money",
				["Name"] = "Money Bag",
				["Minutes"] = 60,
				["Min"] = 500000,
				["Price"] = 79,
				["ProductId"] = 3738561388,
				["OldProductId"] = 3736186014,
				["Badge"] = "Great"
			},
			{
				["Key"] = "Money4",
				["Kind"] = "Money",
				["Name"] = "Money Chest",
				["Minutes"] = 180,
				["Min"] = 1000000,
				["Price"] = 199,
				["ProductId"] = 3738561406,
				["OldProductId"] = 3736186026,
				["Badge"] = "Most"
			},
			{
				["Key"] = "Range1",
				["Kind"] = "Range",
				["Name"] = "Range Pouch",
				["Percent"] = 25,
				["Min"] = 100,
				["Price"] = 39,
				["ProductId"] = 3738561420,
				["OldProductId"] = 3736185939
			},
			{
				["Key"] = "Range2",
				["Kind"] = "Range",
				["Name"] = "Range Bag",
				["Percent"] = 50,
				["Min"] = 1000,
				["Price"] = 99,
				["ProductId"] = 3738561439,
				["OldProductId"] = 3736185952,
				["Badge"] = "Good"
			},
			{
				["Key"] = "Range3",
				["Kind"] = "Range",
				["Name"] = "Range Chest",
				["Percent"] = 100,
				["Min"] = 10000,
				["Price"] = 179,
				["ProductId"] = 3738561469,
				["OldProductId"] = 3736185960,
				["Badge"] = "Most"
			},
			{
				["Key"] = "OfflineX2",
				["Kind"] = "OfflineX2",
				["Name"] = "x2 Offline Money",
				["Price"] = 39,
				["ProductId"] = 3738561647
			}
		},
		["Legacy"] = {
			[3736186039] = {
				["Key"] = "Money4",
				["Times"] = 1
			},
			[3736186052] = {
				["Key"] = "Money4",
				["Times"] = 2
			},
			[3736185966] = {
				["Key"] = "Range3",
				["Times"] = 1
			},
			[3736185977] = {
				["Key"] = "Range3",
				["Times"] = 2
			},
			[3736185985] = {
				["Key"] = "Range3",
				["Times"] = 3
			},
			[3736185932] = {
				["Key"] = "Money2x",
				["Times"] = 1
			},
			[3736224051] = {
				["Key"] = "Scaled10",
				["Times"] = 5
			}
		},
		["Order"] = {
			["StarterPack"] = 0,
			["ChristmasHead"] = 1,
			["Christmas"] = 2,
			["ScaledHead"] = 5,
			["Scaled"] = 10,
			["Crate"] = 12,
			["ProPack"] = 15,
			["Rainbow"] = 20,
			["MoneyHead"] = 30,
			["Money"] = 31,
			["Range"] = 32,
			["TrainHead"] = 35,
			["Train"] = 36,
			["DiceHead"] = 40,
			["Dice"] = 41,
			["LuckyHead"] = 50,
			["Lucky"] = 51,
			["PassHead"] = 60,
			["Pass"] = 61,
			["BossHead"] = 64,
			["Boss"] = 65,
			["CodesHead"] = 80,
			["Codes"] = 81
		},
		["Headings"] = {
			["ChristmasHead"] = "Christmas Event",
			["MoneyHead"] = "Cash & Range",
			["TrainHead"] = "Training Boost",
			["BossHead"] = "Boss Animals",
			["DiceHead"] = "Dice Boosts",
			["LuckyHead"] = "Lucky Slash",
			["PassHead"] = "Game Passes",
			["CodesHead"] = "Codes"
		},
		["PackArt"] = {
			["Money1"] = "rbxassetid://75118820495542",
			["Money2"] = "rbxassetid://72722066776400",
			["Money3"] = "rbxassetid://125274408755029",
			["Money4"] = "rbxassetid://75692893693667",
			["Range1"] = "rbxassetid://118322057040840",
			["Range2"] = "rbxassetid://80192936610172",
			["Range3"] = "rbxassetid://106261585966936",
			["Lucky1"] = "rbxassetid://106720804175698",
			["Lucky3"] = "rbxassetid://79104785823020",
			["Lucky10"] = "rbxassetid://97548417836856",
			["DiceRainbow"] = "rbxassetid://117522484256186",
			["DiceVoid"] = "rbxassetid://106302599333808",
			["DiceGlitch"] = "rbxassetid://131140786361110"
		},
		["Badges"] = {
			["Good"] = {
				["Text"] = "Good Deal",
				["Colors"] = {
					Color3.fromRGB(90, 200, 255),
					Color3.fromRGB(0, 100, 235)
				}
			},
			["Great"] = {
				["Text"] = "Great Deal",
				["Colors"] = {
					Color3.fromRGB(255, 210, 60),
					Color3.fromRGB(255, 120, 0)
				}
			},
			["Most"] = {
				["Text"] = "Best Deal",
				["Colors"] = {
					Color3.fromRGB(255, 40, 40),
					Color3.fromRGB(255, 150, 0),
					Color3.fromRGB(255, 235, 0),
					Color3.fromRGB(40, 220, 60),
					Color3.fromRGB(0, 190, 255),
					Color3.fromRGB(110, 60, 255),
					Color3.fromRGB(255, 40, 200)
				}
			}
		},
		["Cards"] = {
			["Money"] = {
				Color3.fromRGB(105, 245, 35),
				Color3.fromRGB(0, 165, 25)
			},
			["Range"] = {
				Color3.fromRGB(255, 75, 65),
				Color3.fromRGB(205, 0, 20)
			},
			["Lucky"] = {
				Color3.fromRGB(45, 165, 70),
				Color3.fromRGB(18, 95, 42)
			},
			["Gold"] = {
				Color3.fromRGB(255, 205, 0),
				Color3.fromRGB(255, 95, 0)
			},
			["Rainbow"] = {
				Color3.fromRGB(255, 120, 200),
				Color3.fromRGB(120, 90, 255)
			},
			["Void"] = {
				Color3.fromRGB(170, 70, 255),
				Color3.fromRGB(85, 0, 230)
			},
			["Glitch"] = {
				Color3.fromRGB(20, 200, 170),
				Color3.fromRGB(45, 0, 130)
			},
			["Cash"] = {
				Color3.fromRGB(35, 170, 255),
				Color3.fromRGB(0, 70, 235)
			},
			["Pass"] = {
				Color3.fromRGB(170, 70, 255),
				Color3.fromRGB(85, 0, 230)
			}
		},
		["Lucky"] = {
			["Attribute"] = "LuckyStrikes",
			["Off"] = "LuckyStrikeOff",
			["Field"] = "LuckyStrikes",
			["Desc"] = "Your next catch is at least HUGE and at least GOLD!",
			["Sizes"] = {
				{
					5,
					10
				},
				{
					10,
					45
				},
				{
					20,
					30
				},
				{
					30,
					15
				}
			},
			["Mutations"] = {
				{
					"Gold",
					25
				},
				{
					"Ruby",
					20
				},
				{
					"Emerald",
					15
				},
				{
					"Rainbow",
					40
				}
			}
		},
		["LegacyBoosts"] = {
			[3736258369] = {
				["Kind"] = "Cash",
				["Mult"] = 2,
				["Seconds"] = 900
			},
			[3736258395] = {
				["Kind"] = "Cash",
				["Mult"] = 2,
				["Seconds"] = 900
			},
			[3736258408] = {
				["Kind"] = "Luck",
				["Mult"] = 2,
				["Seconds"] = 900
			}
		},
		["LegacyBoostSource"] = "Potion",
		["ByKey"] = {},
		["ByProductId"] = {},
		["ByKind"] = {},
		["NewKinds"] = {
			["Crate"] = true,
			["Pack"] = true,
			["BossAnimal"] = true,
			["TrainMult"] = true,
			["SwordUpgrade"] = true,
			["SkipTrain"] = true,
			["SkipSword"] = true
		}
	}
	GameData.Config["ShopPackConfig"].Locals = {
		["v8"] = {
			["StarterPack"] = 3743616664,
			["ProPack"] = 3743616726
		},
		["v9"] = {
			["BossFrost"] = 3743616388,
			["BossRex"] = 3743616788,
			["BossGalaxy"] = 3743616839
		},
		["v10"] = {
			["TrainX2"] = 3743616894,
			["TrainX4"] = 3743616951,
			["TrainX8"] = 3743617003,
			["TrainX16"] = 3743617053,
			["TrainX32"] = 3743617103,
			["TrainX64"] = 3743617162,
			["TrainX128"] = 3743617209
		},
		["v11"] = {
			3743617260,
			3743617313,
			3743617359,
			3743617409
		},
		["v12"] = {
			3743617458,
			3743617559,
			3743617660,
			3743617779,
			3743617894,
			3743618010
		},
		["v13"] = {
			3743617510,
			3743617609,
			3743617715,
			3743617835,
			3743617948,
			3743618082
		},
		["v_u_35"] = {
			["Scaled1"] = 79,
			["Scaled3"] = 199,
			["Scaled10"] = 599
		}
	}
	GameData.Config["ShopStandConfig"] = {
		["Poll"] = 0.05,
		["Margin"] = 0.5,
		["Hysteresis"] = 1.5,
		["Below"] = -1,
		["Above"] = 8,
		["Retry"] = 0.25,
		["Pads"] = {
			{
				["Name"] = "SwordShop"
			},
			{
				["Name"] = "Market",
				["Tag"] = "SellPad",
				["Panel"] = "SellFrame"
			}
		}
	}
	GameData.Config["ShopkeeperConfig"] = {
		["Tag"] = "Shopkeeper",
		["Folder"] = "NPC",
		["Parent"] = "Shopkeepers",
		["RootHeight"] = 3,
		["RayUp"] = 6,
		["RayDown"] = 14,
		["Keepers"] = {
			{
				["Name"] = "Blacksmith",
				["Template"] = "ShopkeeperBlacksmith",
				["Look"] = "Blacksmith",
				["Pad"] = "SwordShopPad",
				["Stand"] = "SwordShop",
				["Depth"] = 6.05,
				["Side"] = 0,
				["Happy"] = "Cheer",
				["Greet"] = {
					"Wave"
				},
				["Anims"] = {
					["Idle"] = 100796767144710,
					["Wave"] = 125463413069123,
					["Cheer"] = 79977134598292
				}
			},
			{
				["Name"] = "Merchant",
				["Template"] = "ShopkeeperMerchant",
				["Look"] = "Merchant",
				["Pad"] = "SellPad",
				["Stand"] = "Market",
				["Depth"] = 6.05,
				["Side"] = 0,
				["Happy"] = "Cheer",
				["Greet"] = {
					"Wave",
					"Laugh"
				}
			}
		},
		["Anims"] = {
			["Idle"] = {
				["Id"] = 0,
				["Stock"] = 180435571,
				["Loop"] = true,
				["Priority"] = "Idle"
			},
			["Look"] = {
				["Id"] = 0,
				["Stock"] = 180435792,
				["Priority"] = "Movement"
			},
			["Wave"] = {
				["Id"] = 0,
				["Stock"] = 128777973,
				["Priority"] = "Action"
			},
			["Point"] = {
				["Id"] = 0,
				["Stock"] = 128853357,
				["Priority"] = "Action"
			},
			["Cheer"] = {
				["Id"] = 0,
				["Stock"] = 129423030,
				["Priority"] = "Action"
			},
			["Laugh"] = {
				["Id"] = 0,
				["Stock"] = 129423131,
				["Priority"] = "Action"
			}
		},
		["AnimDistance"] = 150,
		["LowAnimDistance"] = 70,
		["TurnDistance"] = 28,
		["TurnMax"] = 40,
		["TurnSpeed"] = 5,
		["GreetCooldown"] = 8,
		["LookEvery"] = {
			10,
			18
		},
		["Tick"] = 0.1
	}
	GameData.Config["SizeConfig"] = {
		["Power"] = 0.305,
		["MutationPower"] = 0.072,
		["AnnounceOdds"] = 24500,
		["PopupOdds"] = 980,
		["Shown"] = {
			["Curve"] = 0.016206896551724137,
			["Top"] = 30,
			["Past"] = 0.1
		},
		["Sizes"] = {
			{
				["Scale"] = 50,
				["Odds"] = 7700,
				["Name"] = "GODLY",
				["Shout"] = "GODLY!!!",
				["Label"] = "Godly",
				["Gate"] = "Krampus"
			},
			{
				["Scale"] = 30,
				["Odds"] = 2700,
				["Name"] = "COLOSSAL",
				["Shout"] = "COLOSSAL!!!",
				["Label"] = "Impossible"
			},
			{
				["Scale"] = 20,
				["Odds"] = 1010,
				["Name"] = "GIGANTIC",
				["Shout"] = "GIGANTIC!!",
				["Label"] = "Celestial"
			},
			{
				["Scale"] = 10,
				["Odds"] = 168,
				["Name"] = "MASSIVE",
				["Shout"] = "MASSIVE!!",
				["Label"] = "Secret"
			},
			{
				["Scale"] = 5,
				["Odds"] = 38,
				["Name"] = "HUGE",
				["Shout"] = "HUGE!",
				["Label"] = "Legendary"
			},
			{
				["Scale"] = 3,
				["Odds"] = 9.2,
				["Name"] = "LARGE",
				["Shout"] = "LARGE!",
				["Label"] = "Epic"
			},
			{
				["Scale"] = 2,
				["Odds"] = 3.8,
				["Name"] = "BIG",
				["Shout"] = "BIG!",
				["Label"] = "Rare"
			}
		},
		["Mutations"] = {
			{
				["Name"] = "Cursed",
				["Odds"] = math.huge,
				["Mult"] = 15,
				["Variant"] = "Cursed",
				["Word"] = "CURSED!",
				["NoRoll"] = true
			},
			{
				["Name"] = "Galaxy",
				["Odds"] = 250,
				["Mult"] = 12,
				["Variant"] = "Galaxy",
				["Mutation"] = "GALAXY",
				["Word"] = "COSMIC LUCK!"
			},
			{
				["Name"] = "Rainbow",
				["Odds"] = 37,
				["Mult"] = 10,
				["Variant"] = "Rainbow",
				["Mutation"] = "RAINBOW",
				["Word"] = "UNREAL LUCK!"
			},
			{
				["Name"] = "Emerald",
				["Odds"] = 34,
				["Mult"] = 7,
				["Variant"] = "Emerald",
				["Word"] = "INCREDIBLE LUCK!"
			},
			{
				["Name"] = "Ruby",
				["Odds"] = 32,
				["Mult"] = 5,
				["Variant"] = "Ruby",
				["Word"] = "AWESOME LUCK!"
			},
			{
				["Name"] = "Gold",
				["Odds"] = 21,
				["Mult"] = 3,
				["Variant"] = "Gold",
				["Word"] = "SUPER LUCK!"
			},
			{
				["Name"] = "Diamond",
				["Odds"] = 9,
				["Mult"] = 1.5,
				["Variant"] = "Diamond",
				["Word"] = "SWEET LUCK!"
			}
		},
		["Aliases"] = {
			["Silver"] = "Diamond"
		},
		["ByScale"] = {},
		["ByName"] = {},
		["Ladder"] = {
			1
		},
		["ByMutation"] = {},
		["Looks"] = {
			["BIG"] = {
				Color3.fromRGB(225, 255, 215),
				Color3.fromRGB(95, 235, 110),
				Color3.fromRGB(25, 165, 60),
				["Stroke"] = Color3.fromRGB(0, 50, 15),
				["Shine"] = 2.6,
				["Accent"] = Color3.fromRGB(110, 255, 120)
			},
			["LARGE"] = {
				Color3.fromRGB(215, 242, 255),
				Color3.fromRGB(60, 170, 255),
				Color3.fromRGB(10, 90, 220),
				["Stroke"] = Color3.fromRGB(0, 30, 80),
				["Shine"] = 2.2,
				["Accent"] = Color3.fromRGB(90, 200, 255)
			},
			["HUGE"] = {
				Color3.fromRGB(242, 205, 255),
				Color3.fromRGB(170, 70, 255),
				Color3.fromRGB(90, 10, 200),
				["Stroke"] = Color3.fromRGB(35, 0, 80),
				["Shine"] = 1.8,
				["Accent"] = Color3.fromRGB(200, 120, 255)
			},
			["MASSIVE"] = {
				Color3.fromRGB(255, 250, 170),
				Color3.fromRGB(255, 190, 30),
				Color3.fromRGB(235, 110, 0),
				Color3.fromRGB(255, 222, 80),
				["Stroke"] = Color3.fromRGB(80, 35, 0),
				["Shine"] = 1.4,
				["Accent"] = Color3.fromRGB(255, 215, 70)
			},
			["GIGANTIC"] = {
				Color3.fromRGB(255, 195, 175),
				Color3.fromRGB(255, 60, 50),
				Color3.fromRGB(160, 0, 20),
				Color3.fromRGB(255, 115, 95),
				["Stroke"] = Color3.fromRGB(60, 0, 10),
				["Shine"] = 1.1,
				["Pulse"] = true,
				["Accent"] = Color3.fromRGB(255, 80, 80)
			},
			["GODLY"] = {
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(255, 244, 196),
				Color3.fromRGB(255, 196, 64),
				Color3.fromRGB(255, 255, 235),
				["Stroke"] = Color3.fromRGB(96, 40, 0),
				["Shine"] = 0.55,
				["Pulse"] = true,
				["Accent"] = Color3.fromRGB(255, 236, 150)
			},
			["COLOSSAL"] = {
				["Rainbow"] = true,
				["Shine"] = 0.7,
				["Pulse"] = true,
				["Stroke"] = Color3.fromRGB(20, 20, 40),
				["Accent"] = Color3.fromRGB(120, 255, 240)
			},
			["Diamond"] = {
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(190, 238, 255),
				Color3.fromRGB(70, 170, 240),
				Color3.fromRGB(225, 248, 255),
				["Stroke"] = Color3.fromRGB(8, 36, 78),
				["Shine"] = 1.3,
				["Accent"] = Color3.fromRGB(150, 228, 255)
			},
			["Silver"] = {
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(190, 238, 255),
				Color3.fromRGB(70, 170, 240),
				Color3.fromRGB(225, 248, 255),
				["Stroke"] = Color3.fromRGB(8, 36, 78),
				["Shine"] = 1.3,
				["Accent"] = Color3.fromRGB(150, 228, 255)
			},
			["Gold"] = {
				Color3.fromRGB(255, 250, 190),
				Color3.fromRGB(255, 205, 40),
				Color3.fromRGB(205, 120, 0),
				Color3.fromRGB(255, 228, 90),
				["Stroke"] = Color3.fromRGB(80, 40, 0),
				["Shine"] = 1.3,
				["Accent"] = Color3.fromRGB(255, 220, 60)
			},
			["Ruby"] = {
				Color3.fromRGB(255, 170, 195),
				Color3.fromRGB(235, 30, 80),
				Color3.fromRGB(130, 0, 30),
				Color3.fromRGB(255, 80, 125),
				["Stroke"] = Color3.fromRGB(60, 0, 14),
				["Shine"] = 1.2,
				["Accent"] = Color3.fromRGB(255, 70, 110)
			},
			["Emerald"] = {
				Color3.fromRGB(205, 255, 220),
				Color3.fromRGB(35, 222, 115),
				Color3.fromRGB(0, 118, 64),
				Color3.fromRGB(120, 255, 170),
				["Stroke"] = Color3.fromRGB(0, 46, 22),
				["Shine"] = 1.1,
				["Accent"] = Color3.fromRGB(80, 255, 145)
			},
			["Galaxy"] = {
				Color3.fromRGB(170, 255, 255),
				Color3.fromRGB(72, 196, 255),
				Color3.fromRGB(152, 74, 255),
				Color3.fromRGB(255, 144, 255),
				["Stroke"] = Color3.fromRGB(25, 16, 85),
				["Shine"] = 0.8,
				["Pulse"] = true,
				["Accent"] = Color3.fromRGB(91, 246, 255)
			},
			["Rainbow"] = {
				["Rainbow"] = true,
				["Shine"] = 0.9,
				["Pulse"] = true,
				["Stroke"] = Color3.fromRGB(20, 20, 40),
				["Accent"] = Color3.fromRGB(255, 120, 220)
			},
			["Cursed"] = {
				Color3.fromRGB(255, 120, 96),
				Color3.fromRGB(176, 52, 236),
				Color3.fromRGB(48, 0, 78),
				Color3.fromRGB(255, 64, 120),
				["Stroke"] = Color3.fromRGB(12, 0, 20),
				["Shine"] = 1,
				["Pulse"] = true,
				["Accent"] = Color3.fromRGB(205, 70, 255)
			}
		},
		["MutationLook"] = {
			["Diamond"] = {
				["Fx"] = "Diamond",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(170, 228, 255),
				["Spark"] = Color3.fromRGB(235, 250, 255),
				["Glow"] = Color3.fromRGB(150, 220, 255),
				["Deep"] = Color3.fromRGB(60, 150, 235)
			},
			["Silver"] = {
				["Fx"] = "Diamond",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(170, 228, 255),
				["Spark"] = Color3.fromRGB(235, 250, 255),
				["Glow"] = Color3.fromRGB(150, 220, 255),
				["Deep"] = Color3.fromRGB(60, 150, 235)
			},
			["Gold"] = {
				["Fx"] = "Gold",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(255, 206, 36),
				["Spark"] = Color3.fromRGB(255, 240, 160),
				["Glow"] = Color3.fromRGB(255, 196, 70),
				["Deep"] = Color3.fromRGB(215, 125, 0)
			},
			["Ruby"] = {
				["Fx"] = "Ruby",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(226, 30, 76),
				["Spark"] = Color3.fromRGB(255, 130, 155),
				["Glow"] = Color3.fromRGB(255, 60, 90),
				["Deep"] = Color3.fromRGB(150, 0, 30)
			},
			["Emerald"] = {
				["Fx"] = "Emerald",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(40, 215, 110),
				["Spark"] = Color3.fromRGB(190, 255, 200),
				["Glow"] = Color3.fromRGB(80, 255, 140),
				["Deep"] = Color3.fromRGB(0, 120, 60)
			},
			["Galaxy"] = {
				["Fx"] = "Galaxy",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(139, 86, 255),
				["Spark"] = Color3.fromRGB(110, 251, 255),
				["Glow"] = Color3.fromRGB(106, 145, 255),
				["Deep"] = Color3.fromRGB(44, 13, 118)
			},
			["Rainbow"] = {
				["Fx"] = "Rainbow",
				["Rainbow"] = true,
				["Main"] = Color3.fromRGB(255, 120, 220),
				["Spark"] = Color3.fromRGB(255, 255, 255),
				["Glow"] = Color3.fromRGB(255, 150, 235),
				["Deep"] = Color3.fromRGB(150, 90, 255)
			},
			["Cursed"] = {
				["Fx"] = "Cursed",
				["Rainbow"] = false,
				["Main"] = Color3.fromRGB(150, 44, 226),
				["Spark"] = Color3.fromRGB(255, 92, 64),
				["Glow"] = Color3.fromRGB(196, 72, 255),
				["Deep"] = Color3.fromRGB(44, 0, 72)
			}
		}
	}
	GameData.Config["SoundConfig"] = {
		["Sounds"] = {
			["CutsceneRise"] = {
				["Id"] = 9125626602,
				["Volume"] = 0.55,
				["Speed"] = 1.02,
				["Peak"] = 2.4
			},
			["Pulse"] = {
				["Id"] = 9116908179,
				["Volume"] = 0.55,
				["Speed"] = 0.98,
				["Pool"] = 3
			},
			["PulseZap"] = {
				["Id"] = 9116278972,
				["Volume"] = 0.4,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["LaunchBoom"] = {
				["Id"] = 9125401975,
				["Volume"] = 0.85,
				["Speed"] = 0.98
			},
			["LaunchThunder"] = {
				["Id"] = 18650085033,
				["Volume"] = 0.5,
				["Speed"] = 1.02
			},
			["LaunchWhoosh"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.6,
				["Speed"] = 0.98
			},
			["LaunchThrust"] = {
				["Id"] = 9120010041,
				["Volume"] = 0.4,
				["Speed"] = 1.02
			},
			["RunWind"] = {
				["Id"] = 9125742262,
				["Volume"] = 0.49,
				["Loop"] = true
			},
			["RunHowl"] = {
				["Id"] = 9113286969,
				["Volume"] = 0.357,
				["Loop"] = true
			},
			["RunCrackle"] = {
				["Id"] = 5509750509,
				["Volume"] = 0.118,
				["Loop"] = true
			},
			["SonicBoom"] = {
				["Id"] = 9120742716,
				["Volume"] = 0.5,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["SonicThump"] = {
				["Id"] = 9120009225,
				["Volume"] = 0.35,
				["Speed"] = 0.98,
				["Pool"] = 2
			},
			["BarrierBreak"] = {
				["Id"] = 9119783432,
				["Volume"] = 0.5,
				["Speed"] = 1.02
			},
			["EggEquip"] = {
				["Id"] = 88458298681974,
				["Volume"] = 0.45,
				["Speed"] = 0.98,
				["Pool"] = 2
			},
			["Sparkle"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.35,
				["Speed"] = 1.02,
				["Pool"] = 2
			},
			["Fanfare"] = {
				["Id"] = 74216560469867,
				["Volume"] = 0.6,
				["Speed"] = 0.98
			},
			["ZoneEnter"] = {
				["Id"] = 115916891254154,
				["Volume"] = 0.5,
				["Speed"] = 1.02
			},
			["IndexNew"] = {
				["Id"] = 4612384643,
				["Volume"] = 0.45,
				["Speed"] = 0.98,
				["Pool"] = 2
			},
			["Claim"] = {
				["Id"] = 4612386227,
				["Volume"] = 0.45,
				["Speed"] = 1.02,
				["Pool"] = 2
			},
			["CoinTick"] = {
				["Id"] = 9113263454,
				["Volume"] = 0.3,
				["Pool"] = 12
			},
			["Notify"] = {
				["Id"] = 71450094482101,
				["Volume"] = 0.4,
				["Speed"] = 0.98
			},
			["LevelUp"] = {
				["Id"] = 9065783664,
				["Volume"] = 0.35,
				["Speed"] = 1.02
			},
			["TreadTick"] = {
				["Id"] = 4612386227,
				["Volume"] = 0.14,
				["Speed"] = 0.98,
				["Pool"] = 8
			},
			["Shimmer"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.4,
				["Speed"] = 1.02,
				["Pool"] = 2
			},
			["Warp"] = {
				["Id"] = 96643104586269,
				["Volume"] = 0.45,
				["Speed"] = 0.98
			},
			["ErrorSoft"] = {
				["Id"] = 2865228231,
				["Volume"] = 0.35,
				["Speed"] = 1.02,
				["Pool"] = 2
			},
			["TutorialStep"] = {
				["Id"] = 9119144736,
				["Volume"] = 0.25,
				["Speed"] = 0.98
			},
			["TutorialDone"] = {
				["Id"] = 12222253,
				["Volume"] = 0.45,
				["Speed"] = 1.02
			},
			["CrateSwish"] = {
				["Id"] = 81588478899743,
				["Volume"] = 0.55
			},
			["CrateLock"] = {
				["Id"] = 9119668788,
				["Volume"] = 0.34
			},
			["CratePuff"] = {
				["Id"] = 9116406151,
				["Volume"] = 0.62
			},
			["CrateChime"] = {
				["Id"] = 4612375802,
				["Volume"] = 0.28
			},
			["CrateCard"] = {
				["Id"] = 75678604003801,
				["Volume"] = 0.38,
				["Pool"] = 3
			},
			["UiOpen"] = {
				["Id"] = 80944062104941,
				["Volume"] = 0.5,
				["Speed"] = 0.98
			},
			["UiClose"] = {
				["Id"] = 115503176014308,
				["Volume"] = 0.5,
				["Speed"] = 1.02
			},
			["UiClick"] = {
				["Id"] = 101349780824560,
				["Volume"] = 0.5,
				["Speed"] = 0.98,
				["Pool"] = 2
			},
			["LobbyAmbience"] = {
				["Id"] = 9112777914,
				["Volume"] = 1.428,
				["Loop"] = true
			},
			["WeatherMusic"] = {
				["Id"] = 115962416506346,
				["Volume"] = 0.204,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["WeatherMusicAlt"] = {
				["Id"] = 9044550908,
				["Volume"] = 0.196,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["WeatherAmbience"] = {
				["Id"] = 336392497,
				["Volume"] = 0.392,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["KrampusPrelude"] = {
				["Id"] = 1839321669,
				["Volume"] = 0.21,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["KrampusOmen"] = {
				["Id"] = 9044550908,
				["LoopStart"] = 53,
				["Volume"] = 0.235,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["KrampusIntro"] = {
				["Id"] = 9044550908,
				["Volume"] = 0.3,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true,
				["LoopStart"] = 69
			},
			["KrampusWaves"] = {
				["Id"] = 9048541013,
				["Volume"] = 0.3,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["KrampusBoss"] = {
				["Id"] = 9044550908,
				["LoopStart"] = 7,
				["Volume"] = 0.32,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["KrampusFinale"] = {
				["Id"] = 9044550908,
				["Volume"] = 0.32,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true,
				["LoopStart"] = 68
			},
			["KrampusWin"] = {
				["Id"] = 1839321669,
				["Volume"] = 0.3,
				["Loop"] = true,
				["Music"] = true,
				["Check"] = true
			},
			["EventTick"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.4,
				["Speed"] = 1.02
			},
			["EventStinger"] = {
				["Id"] = 1843648200,
				["Volume"] = 0.5,
				["Speed"] = 0.98
			},
			["EventEnd"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.35,
				["Speed"] = 1.02
			}
		},
		["Film"] = {
			["RbyRumble"] = {
				["Id"] = 6878476054,
				["Volume"] = 0.55,
				["Speed"] = 0.862
			},
			["RbyOmen"] = {
				["Id"] = 79894991988109,
				["Volume"] = 0.62,
				["Speed"] = 0.882,
				["Start"] = 0.3
			},
			["RbyBeat"] = {
				["Id"] = 9113225986,
				["Volume"] = 0.95,
				["Speed"] = 0.823,
				["Pool"] = 4
			},
			["RbySub"] = {
				["Id"] = 1837830050,
				["Volume"] = 0.62,
				["Speed"] = 0.882,
				["Pool"] = 2
			},
			["RbyDeep"] = {
				["Id"] = 9125484526,
				["Volume"] = 0.55,
				["Speed"] = 0.882,
				["Pool"] = 2
			},
			["RbySwipe"] = {
				["Id"] = 1837834188,
				["Volume"] = 0.6,
				["Speed"] = 0.98,
				["Pool"] = 2,
				["Start"] = 3.3,
				["Peak"] = 0.7
			},
			["RbyWhoosh"] = {
				["Id"] = 9120728815,
				["Volume"] = 0.32,
				["Speed"] = 1.102,
				["Pool"] = 3
			},
			["RbyRiser"] = {
				["Id"] = 94077390731779,
				["Volume"] = 0.5,
				["Speed"] = 0.941
			},
			["RbyBuild"] = {
				["Id"] = 1837834352,
				["Volume"] = 0.62,
				["Speed"] = 1.02,
				["Start"] = 1.72,
				["Peak"] = 2.28
			},
			["RbyCymbal"] = {
				["Id"] = 1843028809,
				["Volume"] = 0.5,
				["Speed"] = 0.902
			},
			["RbyHit"] = {
				["Id"] = 1848298868,
				["Volume"] = 0.8,
				["Speed"] = 0.931
			},
			["RbyResonant"] = {
				["Id"] = 1837831782,
				["Volume"] = 0.6,
				["Speed"] = 0.902
			},
			["RbyBoom"] = {
				["Id"] = 9125484367,
				["Volume"] = 0.7,
				["Speed"] = 0.921
			},
			["RbyDawn"] = {
				["Id"] = 9040531832,
				["Volume"] = 0.6,
				["Speed"] = 1.051
			}
		},
		["Others"] = {
			["Min"] = 6,
			["Max"] = 35,
			["Volume"] = 0.95
		}
	}
	GameData.Config["SpawnAnnounceConfig"] = {
		["MinSlot"] = 8,
		["TopStages"] = 2,
		["Cooldown"] = 45,
		["Banner"] = 4,
		["LuckyChat"] = true,
		["LuckyCooldown"] = 3,
		["WeatherChat"] = true,
		["Tags"] = {
			["Spawn"] = "RareSpawn",
			["Catch"] = "BigCatch",
			["Weather"] = "Weather"
		},
		["Colors"] = {
			["Text"] = Color3.fromRGB(255, 255, 255),
			["Name"] = Color3.fromRGB(255, 232, 120),
			["Odds"] = Color3.fromRGB(190, 190, 190),
			["Lucky"] = Color3.fromRGB(120, 255, 140)
		}
	}
	GameData.Config["SwordConfig"] = {
		["Rarities"] = {
			["Common"] = {
				Color3.fromRGB(180, 199, 228),
				Color3.fromRGB(70, 84, 124)
			},
			["Uncommon"] = {
				Color3.fromRGB(84, 250, 100),
				Color3.fromRGB(4, 124, 44)
			},
			["Rare"] = {
				Color3.fromRGB(44, 194, 250),
				Color3.fromRGB(4, 60, 216)
			},
			["Epic"] = {
				Color3.fromRGB(190, 74, 250),
				Color3.fromRGB(88, 4, 196)
			},
			["Legendary"] = {
				Color3.fromRGB(250, 218, 34),
				Color3.fromRGB(232, 100, 4)
			},
			["Mythic"] = {
				Color3.fromRGB(250, 64, 54),
				Color3.fromRGB(146, 4, 12)
			},
			["Cosmic"] = {
				Color3.fromRGB(144, 129, 250),
				Color3.fromRGB(36, 4, 114)
			}
		},
		["RarityOrder"] = {
			"Common",
			"Uncommon",
			"Rare",
			"Epic",
			"Legendary",
			"Mythic",
			"Cosmic"
		},
		["List"] = {},
		["Count"] = 0,
		["PremiumIdBase"] = 100,
		["PremiumIcons"] = {
			[101] = "rbxassetid://138410420936640",
			[102] = "rbxassetid://116018436018984",
			[103] = "rbxassetid://72224103477341",
			[104] = "rbxassetid://137271525060906",
			[105] = "rbxassetid://78443773112698",
			[106] = "rbxassetid://116625196338147",
			[107] = "rbxassetid://90975991686914"
		},
		["ListIcons"] = {
			"rbxassetid://119067049946440",
			"rbxassetid://72274663505135",
			"rbxassetid://93371743552077",
			"rbxassetid://95206213637514",
			"rbxassetid://95391957436937",
			"rbxassetid://132970844939894",
			"rbxassetid://110114208506757",
			"rbxassetid://106299948982493",
			"rbxassetid://97182271841794",
			"rbxassetid://116359782227527",
			"rbxassetid://87709971645111",
			"rbxassetid://102452664639584",
			"rbxassetid://128356904200152",
			"rbxassetid://127003695973795",
			"rbxassetid://101208300185294",
			"rbxassetid://108576575245036",
			"rbxassetid://133216569417563",
			"rbxassetid://134941613148509",
			"rbxassetid://138811328279099",
			"rbxassetid://90222174389081",
			"rbxassetid://106688227411219"
		},
		["Premium"] = {},
		["PremiumById"] = {},
		["PremiumPower"] = {
			6,
			16,
			10,
			13,
			14,
			17,
			19
		},
		["MaxPower"] = 23,
		["MaxLevel"] = 5,
		["Start"] = 1,
		["PendingAttribute"] = "PendingSwordPurchase",
		["PadTag"] = "SwordShopPad",
		["PadReach"] = 20,
		["Shop"] = {
			["Panel"] = "WeaponShop",
			["Spin"] = 0.7,
			["Tilt"] = 32,
			["Fov"] = 30,
			["FocusTime"] = 0.6,
			["Flat"] = true,
			["FlatScale"] = 1.06,
			["FlatBlade"] = {
				["Width"] = 0.08,
				["A"] = Vector2.new(-0.18, 0.18),
				["B"] = Vector2.new(0.42, -0.42)
			}
		},
		["Back"] = {
			["Angle"] = 35,
			["Spread"] = 0.75,
			["Lift"] = 0.35,
			["Out"] = 0.08,
			["Gap"] = 0.1
		},
		["ChristmasBack"] = {
			["Angle"] = 32,
			["Spread"] = 1.55,
			["TipClearance"] = 0.3,
			["GapByThickness"] = {
				["S01"] = 0.63,
				["S33"] = 0.77,
				["S34"] = 0.66
			}
		},
		["Hand"] = {
			["Grip"] = CFrame.new(0, -0.12, 0),
			["Right"] = CFrame.new(0, -0.12, 0, 0.5792, 0.3654, -0.7287, -0.7624, 0.5591, -0.3257, 0.2885, 0.7442, 0.6024),
			["Left"] = CFrame.new(0, -0.12, 0, -0.8414, -0.5201, 0.147, -0.4581, 0.8306, 0.3166, -0.2867, 0.199, -0.9371),
			["R6"] = CFrame.new(0, -1, 0)
		},
		["Draw"] = {
			["Time"] = 0.25,
			["Arc"] = 0.7,
			["Burst"] = 1.3
		},
		["Lod"] = {
			["Range"] = 120,
			["LowRange"] = 60,
			["Check"] = 0.5
		},
		["Aura"] = {
			["Strength"] = 0.5,
			["Ref"] = 3.5,
			["Native"] = 1,
			["NativeAt"] = 5,
			["NativeBeams"] = false,
			["Budget"] = {
				["Own"] = {
					["High"] = 6,
					["Mid"] = 4,
					["Low"] = 3
				},
				["Near"] = {
					["High"] = 4,
					["Mid"] = 2,
					["Low"] = 1
				}
			},
			["RateQ"] = {
				["High"] = 0.75,
				["Mid"] = 0.5,
				["Low"] = 0.35
			},
			["Rate"] = {
				1,
				1.9
			},
			["Size"] = {
				1,
				1.45
			},
			["Light"] = {
				["Brightness"] = {
					1.3,
					2.4
				},
				["Range"] = {
					6,
					12
				}
			},
			["Ground"] = {
				["Tier"] = 5,
				["Lift"] = 1.2,
				["Reach"] = 6,
				["Budget"] = {
					["Own"] = {
						["High"] = 4,
						["Mid"] = 3,
						["Low"] = 2
					},
					["Near"] = {
						["High"] = 2,
						["Mid"] = 1,
						["Low"] = 0
					}
				}
			},
			["Burst"] = {
				["Shine"] = 0.2,
				["Flash"] = 0.35,
				["Light"] = 3,
				["Boom"] = {
					"Tap",
					"Tap",
					"Hit",
					"Hit",
					"Hit",
					"Hit",
					"Hit"
				},
				["Size"] = {
					1.1,
					1.9
				}
			},
			["UiMax"] = {
				["Pc"] = 8,
				["Mobile"] = 5
			}
		},
		["LegacyProducts"] = {
			[3736180853] = 3,
			[3736180863] = 4,
			[3736180876] = 5,
			[3736180888] = 6,
			[3736180899] = 7,
			[3736180909] = 8,
			[3736180922] = 9,
			[3736180935] = 10,
			[3736180943] = 11,
			[3736180954] = 12,
			[3736180964] = 13
		}
	}
	GameData.Config["SwordConfig"].Locals = {
		["v_u_5"] = {
			{
				"Gilded Blade",
				"Common",
				0,
				"Gilded",
				"FFC83C",
				"FF7A1E"
			},
			{
				"Starlight Blade",
				"Common",
				25,
				"Starlight",
				"C46BFF",
				"FFD45A"
			},
			{
				"Blizzard Blade",
				"Common",
				2500,
				"Frost",
				"4FC3FF",
				"E8FBFF"
			},
			{
				"Jade Serpent",
				"Uncommon",
				50000,
				"Venom",
				"4DFF7A",
				"D8FF6A"
			},
			{
				"Holy Blade",
				"Uncommon",
				450000,
				"Holy",
				"FFD24A",
				"FF9CEB"
			},
			{
				"Phantom Blade",
				"Uncommon",
				4100000,
				"Phantom",
				"8FF2FF",
				"B48CFF"
			},
			{
				"Celestial Saber",
				"Uncommon",
				37000000,
				"Celestial",
				"5B8FFF",
				"BFD8FF"
			},
			{
				"Magma Blade",
				"Uncommon",
				330000000,
				"Magma",
				"FF5A1E",
				"FFC34A"
			},
			{
				"Divine Relic",
				"Rare",
				6600000000,
				"Holy",
				"FFE08A",
				"CBA9FF",
				"Divine"
			},
			{
				"Storm Herald",
				"Rare",
				59000000000,
				"Storm",
				"FFD746",
				"FFF6C8"
			},
			{
				"Tempest Brand",
				"Rare",
				530000000000,
				"Tempest",
				"8CD2FF",
				"E6F7FF"
			},
			{
				"Thunderpeak",
				"Epic",
				10600000000000,
				"Storm",
				"5AAAFF",
				"D2ECFF"
			},
			{
				"Storm King\'s Wrath",
				"Epic",
				95000000000000,
				"Storm",
				"6EDCFF",
				"C79BFF",
				"King"
			},
			{
				"Vampire Fang",
				"Epic",
				860000000000000,
				"Blood",
				"FF283C",
				"FF8C9A"
			},
			{
				"Gothic Requiem",
				"Legendary",
				1.03e16,
				"Gothic",
				"FF466E",
				"9B3CFF"
			},
			{
				"Crimson Eclipse",
				"Legendary",
				6.2e16,
				"Eclipse",
				"FF1E32",
				"FFB43C"
			},
			{
				"Nocturne\'s Wrath",
				"Legendary",
				3.7e17,
				"Night",
				"E0284B",
				"6A3CFF"
			},
			{
				"Dragonheart",
				"Mythic",
				2.2e18,
				"Dragon",
				"FF9628",
				"FFE6A0"
			},
			{
				"Moonscale Edge",
				"Mythic",
				7.1e18,
				"Moon",
				"CDB9FF",
				"8CE6FF"
			},
			{
				"Lunar Wyrmblade",
				"Mythic",
				2.28e19,
				"Moon",
				"B99BFF",
				"FF8CF0",
				"Wyrm"
			},
			{
				"Ignarok\'s Wrath",
				"Cosmic",
				3.2e20,
				"Cosmic",
				"9B7DFF",
				"FF6A2A"
			},
			{
				"Frostbite",
				"Cosmic",
				4.2e21,
				"Frost",
				"8FE6FF",
				"FFFFFF"
			},
			{
				"Nutcracker Blade",
				"Cosmic",
				2.6e22,
				"Holy",
				"FFC340",
				"FF4156"
			},
			{
				"Northern Lights Blade",
				"Cosmic",
				1.69e23,
				"Moon",
				"50FFD6",
				"B695FF"
			}
		},
		["v_u_6"] = {
			["Nutcracker Blade"] = true,
			["Northern Lights Blade"] = true
		},
		["v_u_7"] = {
			[22] = "S01",
			[23] = "S33",
			[24] = "S34"
		},
		["v20"] = {
			{
				"Sakura Blade",
				"Rare",
				"Holy",
				"FF8CC8",
				"FFE08A",
				"S26",
				"Starter"
			},
			{
				"Void Reaver",
				"Mythic",
				"Night",
				"A64DFF",
				"E04BFF",
				"S27",
				"Pro"
			},
			{
				"Tidebreaker",
				"Epic",
				"Tide",
				"3FE0FF",
				"FF8A9A",
				"S28",
				"Box"
			},
			{
				"Foxfire",
				"Legendary",
				"Magma",
				"4FC8FF",
				"FF3B4A",
				"S29",
				"Box"
			},
			{
				"Prism Shard",
				"Legendary",
				"Moon",
				"C8A8FF",
				"7FF0FF",
				"S30",
				"Box"
			},
			{
				"Phoenix",
				"Mythic",
				"Phoenix",
				"FF7A1E",
				"FFD24A",
				"S31",
				"Box"
			},
			{
				"Chronoblade",
				"Cosmic",
				"Chrono",
				"5CE8FF",
				"FFC83C",
				"S32",
				"Box"
			}
		}
	}
	GameData.Config["SwordFxConfig"] = {
		["Assets"] = {
			["Pack"] = 115235009676879,
			["Layers"] = 74022078907362
		},
		["Folder"] = "Sword",
		["OwnFolder"] = "SwordFxOwn",
		["LayerFolder"] = "Auras",
		["LayerNames"] = {
			"WhiteAura",
			"BlackAura",
			"BlackRedAura",
			"DarkAura",
			"FireAura",
			"LightningAura",
			"NatureAura",
			"SnowAura",
			"WaterAura"
		},
		["Roles"] = {
			"Hit",
			"Slash",
			"Dash",
			"Leap",
			"Land",
			"Final",
			"Charge",
			"Ult",
			"Ult2"
		},
		["Feet"] = {
			["Dash"] = true,
			["Leap"] = true,
			["Land"] = true,
			["Charge"] = true,
			["Ult"] = true,
			["Ult2"] = true
		},
		["Mode"] = {
			["Drawn"] = 0.8,
			["Near"] = 0.75,
			["Aim"] = 0.3,
			["Training"] = 0.35,
			["Lobby"] = 0.5
		},
		["Budget"] = {
			["Range"] = 110,
			["Others"] = {
				["High"] = 6,
				["Mid"] = 3,
				["Low"] = 1
			},
			["Cols"] = {
				["Own"] = {
					["High"] = 5,
					["Mid"] = 3,
					["Low"] = 2
				},
				["Near"] = {
					["High"] = 2,
					["Mid"] = 1,
					["Low"] = 1
				}
			},
			["Layers"] = {
				["Own"] = {
					["High"] = 3,
					["Mid"] = 2,
					["Low"] = 1
				},
				["Near"] = {
					["High"] = 2,
					["Mid"] = 1,
					["Low"] = 1
				}
			},
			["Status"] = {
				["Own"] = {
					["High"] = 2,
					["Mid"] = 1,
					["Low"] = 1
				},
				["Near"] = {
					["High"] = 1,
					["Mid"] = 1,
					["Low"] = 0
				}
			}
		},
		["UltFromTier"] = 3,
		["UltFromRarity"] = 4,
		["Themes"] = {},
		["Default"] = "Gilded Blade"
	}
	GameData.Config["SwordFxConfig"].Locals = {
		["v4"] = {
			["Key"] = "Radiant",
			["Aura"] = {
				["Spark"] = "FFE9A0",
				["Light"] = "FFB43C",
				["Power"] = 0.55,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "FFB020",
						["Amount"] = 0.85,
						["Size"] = 0.9,
						["Rate"] = 0.7
					}
				},
				["Status"] = {
					{
						["Name"] = "Sanctified",
						["Rate"] = 0.35
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Radiant Kick",
				["Slash"] = "Radiant Slash",
				["Dash"] = "Radiant Afterimage Dash",
				["Leap"] = "Divine Sky Jump",
				["Land"] = "Radiant Slam",
				["Final"] = "Divine Cluster Blast",
				["Charge"] = "Divine Palm Charge",
				["Ult"] = "Radiant Starfall"
			}
		},
		["v5"] = {
			["Key"] = "Star",
			["Aura"] = {
				["Spark"] = "FFD45A",
				["Light"] = "C46BFF",
				["Power"] = 0.6,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "B048FF",
						["Amount"] = 0.85,
						["Size"] = 0.92,
						["Rate"] = 0.75
					}
				},
				["Status"] = {
					{
						["Name"] = "Starstruck",
						["Rate"] = 0.4
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Star Jab",
				["Slash"] = "Star Whirl Cut",
				["Dash"] = "Star Zigzag Dash",
				["Leap"] = "Star Leap",
				["Land"] = "Star Crater",
				["Final"] = "Star Cluster Blast",
				["Charge"] = "Star Pillar Charge",
				["Ult"] = "Comet Starfall"
			}
		},
		["v6"] = {
			["Key"] = "Frost",
			["Aura"] = {
				["Spark"] = "E8FBFF",
				["Light"] = "4FC3FF",
				["Power"] = 0.65,
				["Layers"] = {
					{
						["Aura"] = "SnowAura",
						["Size"] = 0.95,
						["Rate"] = 0.8
					}
				},
				["Status"] = {
					{
						["Name"] = "Frostbitten",
						["Rate"] = 0.45
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Frost Smash",
				["Slash"] = "Frost Sweeping Cut",
				["Dash"] = "Frost Ground Dash",
				["Leap"] = "Frost Blink",
				["Land"] = "Frost Quake",
				["Final"] = "Frost Nova",
				["Charge"] = "Frost Power Up",
				["Ult"] = "Frost Domain"
			}
		},
		["v7"] = {
			["Key"] = "Venom",
			["Aura"] = {
				["Spark"] = "D8FF6A",
				["Light"] = "4DFF7A",
				["Power"] = 0.7,
				["Layers"] = {
					{
						["Aura"] = "NatureAura",
						["Size"] = 0.95,
						["Rate"] = 0.85
					}
				},
				["Status"] = {
					{
						["Name"] = "Envenomed",
						["Rate"] = 0.5
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Venom Palm Strike",
				["Slash"] = "Venom Rising Slash",
				["Dash"] = "Venom Dash",
				["Leap"] = "Verdant Leap",
				["Land"] = "Venom Landing",
				["Final"] = "Venom Burst",
				["Charge"] = "Venom Charge",
				["Ult"] = "Verdant Domain"
			}
		},
		["v8"] = {
			["Key"] = "Divine",
			["Aura"] = {
				["Spark"] = "FF9CEB",
				["Light"] = "FFD24A",
				["Power"] = 0.72,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "FFC83C",
						["Amount"] = 0.75,
						["Size"] = 0.95,
						["Rate"] = 0.8
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "FF9CEB",
						["Amount"] = 0.55,
						["Size"] = 0.85,
						["Rate"] = 0.4
					}
				},
				["Status"] = {
					{
						["Name"] = "Sanctified",
						["Rate"] = 0.55
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Divine Axe Kick",
				["Slash"] = "Divine Thrust",
				["Dash"] = "Divine Burst Dash",
				["Leap"] = "Divine Sky Jump",
				["Land"] = "Divine Spike Slam",
				["Final"] = "Divine Cluster Blast",
				["Charge"] = "Divine Palm Charge",
				["Ult"] = "Divine Tempest"
			}
		},
		["v9"] = {
			["Key"] = "Spirit",
			["Aura"] = {
				["Spark"] = "B48CFF",
				["Light"] = "8FF2FF",
				["Power"] = 0.74,
				["Layers"] = {
					{
						["Aura"] = "WaterAura",
						["Tint"] = "8FF2FF",
						["Amount"] = 0.6,
						["Size"] = 0.95,
						["Rate"] = 0.85
					}
				},
				["Status"] = {
					{
						["Name"] = "Haunted",
						["Rate"] = 0.55
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Soul Combo",
				["Slash"] = "Spirit Whirl Cut",
				["Dash"] = "Spirit Afterimage Dash",
				["Leap"] = "Soul Leap",
				["Land"] = "Spirit Landing",
				["Final"] = "Spirit Blast",
				["Charge"] = "Spirit Ground Charge",
				["Ult"] = "Spirit Onslaught"
			}
		},
		["v10"] = {
			["Key"] = "Tide",
			["Aura"] = {
				["Spark"] = "BFD8FF",
				["Light"] = "5B8FFF",
				["Power"] = 0.76,
				["Layers"] = {
					{
						["Aura"] = "WaterAura",
						["Tint"] = "3F6FFF",
						["Amount"] = 0.6,
						["Size"] = 0.95,
						["Rate"] = 0.85
					},
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "5B8FFF",
						["Amount"] = 0.85,
						["Size"] = 0.8,
						["Rate"] = 0.4
					}
				},
				["Status"] = {
					{
						["Name"] = "Tide Daze",
						["Rate"] = 0.55
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Tide Uppercut",
				["Slash"] = "Tide Sweeping Cut",
				["Dash"] = "Tide Afterimage Dash",
				["Leap"] = "Tide Flash Step",
				["Land"] = "Tide Landing",
				["Final"] = "Tide Cluster Blast",
				["Charge"] = "Tide Ground Charge",
				["Ult"] = "Tide Starfall"
			}
		},
		["v11"] = {
			["Key"] = "Blaze",
			["Aura"] = {
				["Spark"] = "FFC34A",
				["Light"] = "FF5A1E",
				["Power"] = 0.8,
				["Layers"] = {
					{
						["Aura"] = "FireAura",
						["Size"] = 0.72,
						["Rate"] = 0.65
					}
				},
				["Status"] = {
					{
						["Name"] = "Blaze Aura",
						["Rate"] = 0.6
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Blaze Knee",
				["Slash"] = "Blaze Triple Slash",
				["Dash"] = "Blaze Afterimage Dash",
				["Leap"] = "Blaze Double Jump",
				["Land"] = "Blaze Slam",
				["Final"] = "Blaze Implosion",
				["Charge"] = "Blaze Ground Charge",
				["Ult"] = "Blaze Tempest"
			}
		},
		["v12"] = {
			["Key"] = "Heaven",
			["Aura"] = {
				["Spark"] = "FFF3C4",
				["Light"] = "FFE08A",
				["Power"] = 0.85,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "FFC83C",
						["Amount"] = 0.85,
						["Size"] = 1.05,
						["Rate"] = 0.95
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "B48CFF",
						["Amount"] = 0.7,
						["Size"] = 0.95,
						["Rate"] = 0.55
					}
				},
				["Status"] = {
					{
						["Name"] = "Sanctified",
						["Rate"] = 0.7
					},
					{
						["Name"] = "Dazzled",
						["Rate"] = 0.35
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Divine Clash Burst",
				["Slash"] = "Divine Guard Shatter",
				["Dash"] = "Radiant Afterimage Dash",
				["Leap"] = "Divine Sky Jump",
				["Land"] = "Divine Spike Slam",
				["Final"] = "Divine Cluster Blast",
				["Charge"] = "Divine Palm Charge",
				["Ult"] = "Heaven\'s Judgement"
			}
		},
		["v13"] = {
			["Key"] = "Herald",
			["Recolor"] = "FFD746",
			["Aura"] = {
				["Spark"] = "FFF6C8",
				["Light"] = "FFD746",
				["Power"] = 0.86,
				["Layers"] = {
					{
						["Aura"] = "LightningAura",
						["Tint"] = "FFD746",
						["Amount"] = 0.9,
						["Size"] = 1,
						["Rate"] = 0.9
					}
				},
				["Status"] = {
					{
						["Name"] = "Electrified",
						["Rate"] = 0.7,
						["Tint"] = "FFD746",
						["Amount"] = 0.85
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Thunder Smash",
				["Slash"] = "Thunder Cross",
				["Dash"] = "Thunder Burst Dash",
				["Leap"] = "Thunder Double Jump",
				["Land"] = "Thunder Spike Slam",
				["Final"] = "Thunder Ring Burst",
				["Charge"] = "Thunder Palm Charge",
				["Ult"] = "Thunder Cataclysm"
			}
		},
		["v14"] = {
			["Key"] = "Gale",
			["Aura"] = {
				["Spark"] = "E6F7FF",
				["Light"] = "8CD2FF",
				["Power"] = 0.88,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "4FB8FF",
						["Amount"] = 0.85,
						["Size"] = 1.05,
						["Rate"] = 0.9
					}
				},
				["Status"] = {
					{
						["Name"] = "Windswept",
						["Rate"] = 0.55
					},
					{
						["Name"] = "Gale Daze",
						["Rate"] = 0.25
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Gale Uppercut",
				["Slash"] = "Gale Spin Slash",
				["Dash"] = "Gale Burst Dash",
				["Leap"] = "Gale Leap",
				["Land"] = "Gale Spike Slam",
				["Final"] = "Gale Mushroom Blast",
				["Charge"] = "Gale Palm Charge",
				["Ult"] = "Zephyr Tempest"
			}
		},
		["v16"] = {
			["Key"] = "Plasma",
			["Aura"] = {
				["Spark"] = "C79BFF",
				["Halo"] = "2A0B4D",
				["Dark"] = true,
				["Light"] = "9BC4FF",
				["Power"] = 0.92,
				["Layers"] = {
					{
						["Aura"] = "LightningAura",
						["Tint"] = "6EDCFF",
						["Amount"] = 0.8,
						["Size"] = 1.1,
						["Rate"] = 1.1
					},
					{
						["Aura"] = "DarkAura",
						["Tint"] = "C79BFF",
						["Amount"] = 0.7,
						["Size"] = 0.95,
						["Rate"] = 0.6
					}
				},
				["Status"] = {
					{
						["Name"] = "Supercharged",
						["Rate"] = 0.5
					},
					{
						["Name"] = "Plasma Aura",
						["Rate"] = 0.35
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Plasma Knee",
				["Slash"] = "Plasma Triple Slash",
				["Dash"] = "Plasma Ground Dash",
				["Leap"] = "Plasma Sky Jump",
				["Land"] = "Plasma Quake",
				["Final"] = "Plasma Cluster Blast",
				["Charge"] = "Plasma Power Up",
				["Ult"] = "Ion Domain"
			}
		},
		["v17"] = {
			["Key"] = "Blood",
			["Aura"] = {
				["Spark"] = "FF8C9A",
				["Halo"] = "3A0008",
				["Dark"] = true,
				["Light"] = "FF283C",
				["Power"] = 0.9,
				["Layers"] = {
					{
						["Aura"] = "BlackRedAura",
						["Size"] = 1.05,
						["Rate"] = 1
					}
				},
				["Status"] = {
					{
						["Name"] = "Open Wounds",
						["Rate"] = 0.7
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Blood Jab",
				["Slash"] = "Blood Whirl Cut",
				["Dash"] = "Crimson Zigzag Dash",
				["Leap"] = "Blood Flash Step",
				["Land"] = "Crimson Landing",
				["Final"] = "Blood Cluster Blast",
				["Charge"] = "Crimson Pillar Charge",
				["Ult"] = "Blood Starfall"
			}
		},
		["v18"] = {
			["Key"] = "Void",
			["Aura"] = {
				["Spark"] = "FF9CC0",
				["Halo"] = "2A0B3D",
				["Dark"] = true,
				["Light"] = "FF466E",
				["Power"] = 0.94,
				["Layers"] = {
					{
						["Aura"] = "DarkAura",
						["Tint"] = "9B3CFF",
						["Amount"] = 0.5,
						["Size"] = 1.1,
						["Rate"] = 1.1
					},
					{
						["Aura"] = "BlackRedAura",
						["Tint"] = "FF466E",
						["Amount"] = 0.5,
						["Size"] = 0.9,
						["Rate"] = 0.5
					}
				},
				["Status"] = {
					{
						["Name"] = "Voided",
						["Rate"] = 0.75
					},
					{
						["Name"] = "Crimson Surge",
						["Rate"] = 0.35
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Void Combo",
				["Slash"] = "Void Whirl Cut",
				["Dash"] = "Void Dash",
				["Leap"] = "Void Leap",
				["Land"] = "Void Quake",
				["Final"] = "Void Implosion",
				["Charge"] = "Void Charge",
				["Ult"] = "Crimson Tempest"
			}
		},
		["v19"] = {
			["Key"] = "Oni",
			["Aura"] = {
				["Spark"] = "FFB43C",
				["Halo"] = "1A0004",
				["Dark"] = true,
				["Light"] = "FF1E32",
				["Power"] = 0.96,
				["Layers"] = {
					{
						["Aura"] = "BlackRedAura",
						["Size"] = 1.1,
						["Rate"] = 1.1
					},
					{
						["Aura"] = "FireAura",
						["Tint"] = "FFB43C",
						["Amount"] = 0.4,
						["Size"] = 0.8,
						["Rate"] = 0.5
					}
				},
				["Status"] = {
					{
						["Name"] = "Oni Surge",
						["Rate"] = 0.8
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Oni Heel Drop",
				["Slash"] = "Oni Slash",
				["Dash"] = "Oni Burst Dash",
				["Leap"] = "Oni Double Jump",
				["Land"] = "Oni Slam",
				["Final"] = "Oni Nova",
				["Charge"] = "Oni Palm Charge",
				["Ult"] = "Oni Domain"
			}
		},
		["v20"] = {
			["Key"] = "Shadow",
			["Aura"] = {
				["Spark"] = "E0284B",
				["Halo"] = "0B0614",
				["Dark"] = true,
				["Light"] = "E0284B",
				["Power"] = 0.98,
				["Layers"] = {
					{
						["Aura"] = "BlackAura",
						["Size"] = 1.05,
						["Rate"] = 1.1
					},
					{
						["Aura"] = "DarkAura",
						["Tint"] = "6A3CFF",
						["Amount"] = 0.6,
						["Size"] = 1,
						["Rate"] = 0.7
					}
				},
				["Status"] = {
					{
						["Name"] = "Shadowbound",
						["Rate"] = 0.8
					},
					{
						["Name"] = "Hellbound",
						["Rate"] = 0.4
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Black Flash",
				["Slash"] = "Shadow Slash",
				["Dash"] = "Umbral Step",
				["Leap"] = "Umbral Double Jump",
				["Land"] = "Shadow Crater",
				["Final"] = "Umbral Implosion",
				["Charge"] = "Shadow Power Up",
				["Ult"] = "Shadow Judgement"
			}
		},
		["v22"] = {
			["Key"] = "Prism",
			["Aura"] = {
				["Spark"] = "8CE6FF",
				["Light"] = "CDB9FF",
				["Power"] = 1,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "9B7BFF",
						["Amount"] = 0.85,
						["Size"] = 1.05,
						["Rate"] = 0.7
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "4FD8FF",
						["Amount"] = 0.8,
						["Size"] = 1,
						["Rate"] = 0.7
					}
				},
				["Status"] = {
					{
						["Name"] = "Dazzled",
						["Rate"] = 0.6
					},
					{
						["Name"] = "Frostbitten",
						["Rate"] = 0.2
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Prism Knee",
				["Slash"] = "Prism Cross Slash",
				["Dash"] = "Prism Zigzag Dash",
				["Leap"] = "Prism Sky Jump",
				["Land"] = "Prism Crater",
				["Final"] = "Prism Blast",
				["Charge"] = "Prism Pillar Charge",
				["Ult"] = "Prism Onslaught"
			}
		},
		["v23"] = {
			["Key"] = "Nova",
			["Aura"] = {
				["Spark"] = "FF8CF0",
				["Halo"] = "1E0B3D",
				["Dark"] = true,
				["Light"] = "B99BFF",
				["Power"] = 1.05,
				["Layers"] = {
					{
						["Aura"] = "DarkAura",
						["Tint"] = "B99BFF",
						["Amount"] = 0.6,
						["Size"] = 1.08,
						["Rate"] = 1.1
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "FF8CF0",
						["Amount"] = 0.7,
						["Size"] = 1,
						["Rate"] = 0.7
					}
				},
				["Status"] = {
					{
						["Name"] = "Void Drip",
						["Rate"] = 0.8
					},
					{
						["Name"] = "Starstruck",
						["Rate"] = 0.4
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Nova Combo",
				["Slash"] = "Nova Cross Slash",
				["Dash"] = "Nova Burst Dash",
				["Leap"] = "Null Sky Jump",
				["Land"] = "Nova Spike Slam",
				["Final"] = "Astral Nova",
				["Charge"] = "Rainbow Palm Charge",
				["Ult"] = "Nova Domain"
			}
		},
		["v24"] = {
			["Key"] = "Cosmic",
			["Aura"] = {
				["Spark"] = "FFB27A",
				["Rainbow"] = true,
				["Halo"] = "12052A",
				["Dark"] = true,
				["Light"] = "9B7DFF",
				["Power"] = 1.15,
				["Layers"] = {
					{
						["Aura"] = "DarkAura",
						["Tint"] = "9B7DFF",
						["Amount"] = 0.55,
						["Size"] = 1.12,
						["Rate"] = 1.2
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "B45CFF",
						["Amount"] = 0.8,
						["Size"] = 1.1,
						["Rate"] = 0.9
					},
					{
						["Aura"] = "FireAura",
						["Tint"] = "FF6A2A",
						["Amount"] = 0.5,
						["Size"] = 0.9,
						["Rate"] = 0.6
					}
				},
				["Status"] = {
					{
						["Name"] = "Voided",
						["Rate"] = 0.85
					},
					{
						["Name"] = "Scorched",
						["Rate"] = 0.5
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Null Knee",
				["Slash"] = "Rainbow Triple Slash",
				["Dash"] = "Rainbow Burst Dash",
				["Leap"] = "Plasma Sky Jump",
				["Land"] = "Rainbow Spike Slam",
				["Final"] = "Null Cluster Blast",
				["Charge"] = "Singularity Charge",
				["Ult"] = "Void Tempest",
				["Ult2"] = "Phoenix Inferno"
			}
		},
		["v26"] = {
			["Key"] = "Radiant",
			["Recolor"] = "FFBE23",
			["Aura"] = {
				["Spark"] = "FFF5CC",
				["Light"] = "FFBC2C",
				["Power"] = 1.1,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "FFBF33",
						["Amount"] = 0.9,
						["Size"] = 1.04,
						["Rate"] = 0.88
					},
					{
						["Aura"] = "FireAura",
						["Tint"] = "F51F43",
						["Amount"] = 0.75,
						["Size"] = 0.94,
						["Rate"] = 0.48
					}
				},
				["Status"] = {
					{
						["Name"] = "Sanctified",
						["Rate"] = 0.54,
						["Tint"] = "FFE795",
						["Amount"] = 0.85
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Radiant Kick",
				["Slash"] = "Radiant Slash",
				["Dash"] = "Radiant Afterimage Dash",
				["Leap"] = "Divine Sky Jump",
				["Land"] = "Radiant Slam",
				["Final"] = "Divine Cluster Blast",
				["Charge"] = "Divine Palm Charge",
				["Ult"] = "Radiant Starfall"
			}
		},
		["v27"] = {
			["Key"] = "Star",
			["Recolor"] = "53FECB",
			["Aura"] = {
				["Spark"] = "EBFFF9",
				["Light"] = "4AF7CE",
				["Power"] = 1.15,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "6FFFE3",
						["Amount"] = 0.82,
						["Size"] = 1.1,
						["Rate"] = 0.94
					},
					{
						["Aura"] = "WaterAura",
						["Tint"] = "9052FF",
						["Amount"] = 0.9,
						["Size"] = 1.15,
						["Rate"] = 0.6
					},
					{
						["Aura"] = "SnowAura",
						["Size"] = 1,
						["Rate"] = 0.66
					}
				},
				["Status"] = {
					{
						["Name"] = "Starstruck",
						["Rate"] = 0.55,
						["Tint"] = "89D3FF",
						["Amount"] = 0.75
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Star Jab",
				["Slash"] = "Star Whirl Cut",
				["Dash"] = "Star Zigzag Dash",
				["Leap"] = "Star Leap",
				["Land"] = "Frost Quake",
				["Final"] = "Star Cluster Blast",
				["Charge"] = "Star Pillar Charge",
				["Ult"] = "Comet Starfall"
			}
		},
		["v28"] = {
			["Key"] = "Star",
			["Recolor"] = "FF8CC8",
			["Aura"] = {
				["Spark"] = "FFD0E4",
				["Light"] = "FF8CC8",
				["Power"] = 0.7,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "FF8CC8",
						["Amount"] = 0.85,
						["Size"] = 0.92,
						["Rate"] = 0.75
					}
				},
				["Status"] = {
					{
						["Name"] = "Starstruck",
						["Rate"] = 0.45,
						["Tint"] = "FF9EC8",
						["Amount"] = 0.8
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Star Jab",
				["Slash"] = "Star Whirl Cut",
				["Dash"] = "Star Zigzag Dash",
				["Leap"] = "Star Leap",
				["Land"] = "Star Crater",
				["Final"] = "Star Cluster Blast",
				["Charge"] = "Star Pillar Charge",
				["Ult"] = "Comet Starfall"
			}
		},
		["v29"] = {
			["Key"] = "Shadow",
			["Aura"] = {
				["Spark"] = "E0B8FF",
				["Halo"] = "0B0420",
				["Dark"] = true,
				["Light"] = "A64DFF",
				["Power"] = 1.2,
				["Layers"] = {
					{
						["Aura"] = "BlackAura",
						["Size"] = 1.1,
						["Rate"] = 1.1
					},
					{
						["Aura"] = "DarkAura",
						["Tint"] = "A64DFF",
						["Amount"] = 0.65,
						["Size"] = 1.12,
						["Rate"] = 1.15
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "C45CFF",
						["Amount"] = 0.85,
						["Size"] = 1.08,
						["Rate"] = 0.9
					}
				},
				["Status"] = {
					{
						["Name"] = "Voided",
						["Rate"] = 0.9
					},
					{
						["Name"] = "Void Drip",
						["Rate"] = 0.5
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Black Flash",
				["Slash"] = "Nova Cross Slash",
				["Dash"] = "Umbral Step",
				["Leap"] = "Null Sky Jump",
				["Land"] = "Nova Spike Slam",
				["Final"] = "Umbral Implosion",
				["Charge"] = "Singularity Charge",
				["Ult"] = "Void Tempest",
				["Ult2"] = "Shadow Judgement"
			}
		},
		["v32"] = {
			["Key"] = "Prism",
			["Aura"] = {
				["Spark"] = "FFFFFF",
				["Rainbow"] = true,
				["Light"] = "C8A8FF",
				["Power"] = 0.96,
				["Layers"] = {
					{
						["Aura"] = "WhiteAura",
						["Tint"] = "C8A8FF",
						["Amount"] = 0.85,
						["Size"] = 1.05,
						["Rate"] = 0.75
					},
					{
						["Aura"] = "LightningAura",
						["Tint"] = "7FF0FF",
						["Amount"] = 0.75,
						["Size"] = 1,
						["Rate"] = 0.65
					}
				},
				["Status"] = {
					{
						["Name"] = "Dazzled",
						["Rate"] = 0.6
					},
					{
						["Name"] = "Starstruck",
						["Rate"] = 0.3
					}
				}
			},
			["Fx"] = {
				["Hit"] = "Prism Knee",
				["Slash"] = "Prism Cross Slash",
				["Dash"] = "Prism Zigzag Dash",
				["Leap"] = "Prism Sky Jump",
				["Land"] = "Prism Crater",
				["Final"] = "Prism Blast",
				["Charge"] = "Prism Pillar Charge",
				["Ult"] = "Prism Onslaught"
			}
		}
	}
	GameData.Config["SwordShopLookConfig"] = {
		["Width"] = 990,
		["Height"] = 712,
		["Margin"] = 40,
		["ExtraHeight"] = 80,
		["Z"] = 2,
		["Position"] = UDim2.fromScale(0.5, 0.5),
		["CompactBelow"] = 520,
		["CompactMargin"] = 14,
		["CompactHeight"] = 560,
		["Title"] = "Sword Shop",
		["Header"] = {
			["Icon"] = "rbxassetid://133290519559416",
			["IconSize"] = 92,
			["IconX"] = 58,
			["TitleLeft"] = 112,
			["TitleWidth"] = 420,
			["Colors"] = {
				Color3.fromRGB(255, 104, 180)
			},
			["Money"] = {
				["Width"] = 214,
				["Height"] = 48,
				["Gap"] = 12,
				["TextSize"] = 28
			}
		},
		["Grid"] = {
			["Top"] = 94,
			["Bottom"] = 12,
			["Left"] = 20,
			["Columns"] = 4,
			["Gap"] = 18,
			["RowGap"] = 18,
			["PadTop"] = 12,
			["PadBottom"] = 16,
			["PadLeft"] = 13,
			["ScrollBar"] = 8,
			["ScrollColor"] = Color3.fromRGB(156, 172, 200)
		},
		["Card"] = {
			["Width"] = 219,
			["Height"] = 300,
			["NameY"] = 10,
			["NameHeight"] = 34,
			["NameSize"] = 30,
			["RarityY"] = 46,
			["Rarity"] = Vector2.new(136, 26),
			["RaritySize"] = 19,
			["ViewX"] = 9,
			["ViewY"] = 70,
			["ViewWidth"] = 201,
			["ViewHeight"] = 142,
			["RaySize"] = 214,
			["RayCenter"] = Vector2.new(109.5, 142),
			["RayTransparency"] = 0.6,
			["RaySpeed"] = 22,
			["DiceY"] = 214,
			["Dice"] = Vector2.new(168, 30),
			["DiceMax"] = 205,
			["DicePad"] = 8,
			["DieSize"] = 22,
			["DieGap"] = 3,
			["BuyY"] = 252,
			["Buy"] = Vector2.new(197, 40),
			["BuySize"] = 30,
			["Ring"] = 4,
			["RingColor"] = Color3.fromRGB(255, 255, 255),
			["SplitGap"] = 14,
			["SplitSize"] = 26,
			["SplitIcon"] = 24,
			["OrSize"] = 24,
			["OrColor"] = Color3.fromRGB(26, 24, 44),
			["EquipUpY"] = 178,
			["EquipUp"] = 30,
			["Level"] = Vector2.new(96, 26),
			["LevelPos"] = Vector2.new(8, 74),
			["LevelSize"] = 18,
			["LevelColor"] = Color3.fromRGB(40, 12, 80)
		},
		["States"] = {
			["Equipped"] = {
				["Text"] = "EQUIPPED",
				["Colors"] = {
					Color3.fromRGB(120, 232, 255)
				}
			},
			["Equip"] = {
				["Text"] = "EQUIP",
				["Colors"] = {
					Color3.fromRGB(255, 236, 124)
				}
			},
			["Buy"] = {
				["Text"] = "",
				["Colors"] = {
					Color3.fromRGB(176, 255, 110)
				}
			},
			["Poor"] = {
				["Text"] = "",
				["Colors"] = {
					Color3.fromRGB(255, 132, 126)
				}
			},
			["Locked"] = {
				["Text"] = "LOCKED",
				["Colors"] = {
					Color3.fromRGB(157, 168, 193)
				}
			},
			["Pending"] = {
				["Text"] = "PENDING...",
				["Colors"] = {
					Color3.fromRGB(157, 168, 193)
				}
			},
			["Premium"] = {
				["Text"] = "",
				["Colors"] = {
					Color3.fromRGB(228, 156, 255)
				}
			}
		},
		["Robux"] = {
			Color3.fromRGB(120, 222, 255)
		},
		["Sources"] = {
			["Starter"] = "STARTER PACK",
			["Pro"] = "PRO PACK",
			["Box"] = "SWORD CRATE"
		},
		["FocusHold"] = 0.6,
		["Motion"] = {
			["From"] = 0.72,
			["Step"] = 0.04,
			["Delay"] = 0.06,
			["MaxCards"] = 8,
			["Info"] = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		}
	}
	GameData.Config["TrailConfig"] = {
		["Tex"] = {
			["Blade"] = "rbxassetid://93705312994546",
			["Edges"] = "rbxassetid://111765989239679",
			["Wisp"] = "rbxassetid://124739303760872",
			["Shard"] = "rbxassetid://99929989167130",
			["Stars"] = "rbxassetid://81540707630073",
			["Crack"] = "rbxassetid://139655929539539",
			["Glow"] = "rbxassetid://108689069185575"
		},
		["Half"] = 0.75,
		["Lifetime"] = 0.2,
		["MinLength"] = 0.5,
		["MaxLength"] = 24,
		["Cull"] = 160,
		["Boost"] = {
			["Length"] = 10,
			["MaxLength"] = 30
		},
		["Recipes"] = {}
	}
	GameData.Config["TrainingConfig"] = {
		["Levels"] = {},
		["Max"] = 0,
		["DummyFolder"] = "TrainingDummies",
		["StationFolder"] = "TrainStations",
		["SignTemplate"] = "TrainSign",
		["LevelAttribute"] = "TrainLevel",
		["TrainingAttribute"] = "Training",
		["PassAttribute"] = "PassRange",
		["PassCheckedAttribute"] = "RangePassChecked",
		["PendingAttribute"] = "PendingDummyPurchase",
		["PassMult"] = 8,
		["GainMult"] = 1,
		["BoostKind"] = "Range",
		["IndexAttribute"] = "IndexRange",
		["MultAttribute"] = "TrainMult",
		["ShotSeconds"] = 0.5,
		["IntroSeconds"] = 0.55,
		["MaxHitsPerStep"] = 4,
		["Boost"] = {
			["Speed"] = 2.04,
			["Seconds"] = 1.47,
			["Cooldown"] = 2.45,
			["Attribute"] = "TrainBoostUntil",
			["FovPunch"] = -6,
			["FovIn"] = 0.05,
			["FovHold"] = 0.03,
			["FovOut"] = 0.3,
			["FillTransparency"] = 0.25,
			["FadeIn"] = 0.15,
			["FadeOut"] = 0.5,
			["SwordAura"] = 2,
			["SwordBurst"] = 0.7,
			["Color"] = Color3.fromRGB(171, 64, 251)
		},
		["Bubble"] = {
			["Size"] = 112,
			["Life"] = 4.1,
			["Slack"] = 0.6,
			["In"] = 0.28,
			["Wobble"] = 7,
			["WobblePeriod"] = 0.9,
			["TapGrow"] = 1.35,
			["TapTime"] = 0.16,
			["MissTime"] = 0.2,
			["Gap"] = {
				3.05,
				5.6
			},
			["X"] = {
				0.175,
				0.825
			},
			["Y"] = {
				0.24,
				0.6
			},
			["Colors"] = {
				Color3.fromRGB(211, 144, 252),
				Color3.fromRGB(134, 44, 226)
			}
		},
		["Zone"] = {
			["Radius"] = 3.5,
			["Height"] = 8,
			["LeaveDistance"] = 6,
			["CheckEvery"] = 0.25,
			["Rearm"] = 4.5,
			["RearmDelay"] = 0.6,
			["EnterGrace"] = 1.5,
			["EnterSlack"] = 10,
			["EnterWait"] = 0.8,
			["PredictTimeout"] = 1.4,
			["Dashes"] = 17,
			["DashSize"] = Vector3.new(0.875, 0.12, 0.3),
			["DashY"] = 0.06,
			["March"] = 1.5,
			["Pop"] = 0.26,
			["Stagger"] = 0.14,
			["Over"] = 1.2,
			["PingGuess"] = {
				0.04,
				0.35
			},
			["Transparency"] = {
				0.1,
				0.45
			}
		},
		["Layout"] = {
			["IdleZ"] = 4.5,
			["TargetZ"] = 6,
			["TableZ"] = 1.5,
			["SignOffset"] = Vector3.new(-2, 3, 6.5),
			["SignYaw"] = -167,
			["SignSink"] = {
				["Down"] = 0.22,
				["Up"] = 0.4,
				["Stagger"] = 0.12,
				["Fade"] = 0.15
			}
		},
		["Intro"] = {
			["Delay"] = 0.55,
			["Hops"] = 2,
			["Crouch"] = 0.08,
			["Hop"] = 0.245,
			["Land"] = 0.1,
			["HopHeight"] = 2.25,
			["HopLean"] = 16,
			["Squash"] = 0.845,
			["Stretch"] = 1.09,
			["Wobble"] = 265,
			["TablePop"] = 0.66,
			["TableShakeDegrees"] = 9,
			["TableDepth"] = 3.2,
			["Outro"] = 0.22,
			["SwapPop"] = 0.5,
			["Ready"] = {
				["Delay"] = 0.03,
				["Crouch"] = 0.05,
				["Hop"] = 0.26,
				["Land"] = 0.08,
				["Height"] = 1.8,
				["Spin"] = 1,
				["Wobble"] = 320
			},
			["Back"] = {
				["Delay"] = 0.05,
				["Crouch"] = 0.06,
				["Hop"] = 0.24,
				["Land"] = 0.08,
				["Height"] = 1.2,
				["Spin"] = 0,
				["Wobble"] = 260
			}
		},
		["Entry"] = {
			["Swoop"] = 0.5,
			["SwoopLift"] = 1.2,
			["SwoopRoll"] = 4,
			["Fov"] = 7,
			["FovTime"] = 0.55,
			["Ring"] = 3.4,
			["Burst"] = 0.6,
			["Lines"] = 0.4,
			["Flash"] = 0.12,
			["Aura"] = {
				["Scale"] = 0.75,
				["Strength"] = 1.2,
				["Life"] = 1.1,
				["Fade"] = 0.3
			},
			["Wide"] = {
				["Back"] = 4.5,
				["Up"] = 1.6,
				["Settle"] = 0.4,
				["Max"] = 1.6
			},
			["Stamp"] = {
				["Text"] = "FIGHT!",
				["Size"] = 96,
				["Y"] = 0.34,
				["From"] = 2.3,
				["Tilt"] = -9,
				["In"] = 0.24,
				["Punch"] = 1.25,
				["Hold"] = 0.35,
				["Out"] = 0.22,
				["Max"] = 1.6
			},
			["Exit"] = {
				["Fov"] = 0.3
			}
		},
		["Knock"] = {
			["Degrees"] = 24.5,
			["Twist"] = 7.15,
			["HitStop"] = 0.051,
			["Stiffness"] = 235,
			["Damping"] = 0.265
		},
		["Swing"] = {
			["OthersRange"] = 180
		},
		["Popup"] = {
			["Life"] = 0.92,
			["Rise"] = 2.45,
			["Drift"] = 0.88,
			["Side"] = 0.3,
			["Height"] = 1.53,
			["PopAt"] = 0.12,
			["SettleAt"] = 0.26,
			["PopScale"] = 1.3,
			["BigPop"] = 1.25,
			["BigSize"] = 1.15,
			["FadeFrom"] = 0.65,
			["Size"] = Vector2.new(7.5, 1.5),
			["Colors"] = {
				Color3.fromRGB(255, 120, 90),
				Color3.fromRGB(215, 25, 15)
			}
		},
		["Camera"] = {
			["Back"] = 7.65,
			["Side"] = 4.6,
			["CameraSide"] = -1,
			["Up"] = 3.25,
			["LookAlong"] = 0.715,
			["Blend"] = 0.685,
			["Release"] = 0.6
		},
		["Sign"] = {
			["PixelsPerStud"] = 50,
			["MaxDistance"] = 150,
			["ScreenSize"] = Vector2.new(6, 3.75),
			["Arrow"] = Color3.fromRGB(255, 180, 0),
			["Next"] = Color3.fromRGB(141, 255, 60),
			["Board"] = Color3.fromRGB(206, 117, 1),
			["Wood"] = Color3.fromRGB(138, 91, 59)
		},
		["Buttons"] = {
			["Green"] = {
				Color3.fromRGB(110, 230, 60),
				Color3.fromRGB(45, 175, 20),
				Color3.fromRGB(29, 153, 0)
			},
			["Red"] = {
				Color3.fromRGB(255, 95, 85),
				Color3.fromRGB(215, 30, 30),
				Color3.fromRGB(150, 10, 10)
			},
			["Grey"] = {
				Color3.fromRGB(175, 178, 190),
				Color3.fromRGB(120, 124, 138),
				Color3.fromRGB(80, 82, 94)
			},
			["Robux"] = {
				Color3.fromRGB(110, 230, 255),
				Color3.fromRGB(0, 135, 255),
				Color3.fromRGB(0, 63, 153)
			}
		},
		["Ui"] = {
			["LeaveBottom"] = 40,
			["LeaveText"] = 44,
			["TopY"] = 58,
			["TopIcon"] = 52,
			["TopLabel"] = 40,
			["TopValue"] = 50,
			["TopBoost"] = 44,
			["TopPop"] = 1.18,
			["DisplayOrder"] = 30,
			["Leave"] = Vector2.new(240, 76),
			["BoostColors"] = {
				Color3.fromRGB(225, 170, 255),
				Color3.fromRGB(171, 64, 251)
			},
			["RangeColors"] = {
				Color3.fromRGB(255, 120, 90),
				Color3.fromRGB(215, 25, 15)
			}
		},
		["Goal"] = {
			["TopBar"] = 64,
			["Below"] = 10,
			["Width"] = 470,
			["Icon"] = 60,
			["IconGap"] = 10,
			["IconCorner"] = 10,
			["Label"] = 24,
			["Gap"] = 4,
			["Bar"] = 28,
			["BarCorner"] = 7,
			["Amount"] = 20,
			["AmountPad"] = 10,
			["Stroke"] = 3,
			["Shade"] = 0.4,
			["StudTile"] = 18,
			["StudTransparency"] = 0.78,
			["Prefix"] = "NEXT WORLD",
			["Tween"] = 0.25,
			["Track"] = Color3.fromRGB(24, 26, 38),
			["Show"] = {
				["Base"] = 2,
				["PerStage"] = 1,
				["AlwaysFrom"] = 1
			}
		},
		["Sounds"] = {
			["Swing"] = {
				["Id"] = 9120705982,
				["Volume"] = 0.22,
				["Speed"] = 1.25,
				["Jitter"] = 0.06
			},
			["Hit"] = {
				["Id"] = 9120917813,
				["Volume"] = 0.255,
				["Speed"] = 1.17,
				["Jitter"] = 0.072
			},
			["Pop"] = {
				["Id"] = 4612386227,
				["Volume"] = 0.35,
				["Speed"] = 1,
				["Jitter"] = 0.03
			},
			["Hop"] = {
				["Id"] = 9120009225,
				["Volume"] = 0.3,
				["Speed"] = 1.1,
				["Jitter"] = 0.06
			},
			["Boost"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.45,
				["Speed"] = 1,
				["Jitter"] = 0.03
			},
			["Buy"] = {
				["Id"] = 9065783664,
				["Volume"] = 0.4,
				["Speed"] = 1,
				["Jitter"] = 0
			},
			["Fail"] = {
				["Id"] = 2865228231,
				["Volume"] = 0.35,
				["Speed"] = 1,
				["Jitter"] = 0
			},
			["Dash"] = {
				["Id"] = 122092658275711,
				["Volume"] = 0.32,
				["Speed"] = 1.1,
				["Jitter"] = 0.08,
				["Pool"] = 4
			},
			["Slash"] = {
				["Id"] = 78007362166926,
				["Volume"] = 0.34,
				["Speed"] = 1.05,
				["Jitter"] = 0.07,
				["Pool"] = 6,
				["Ids"] = {
					78007362166926,
					110888955862926,
					136721758026277
				}
			},
			["Cut"] = {
				["Id"] = 99898153421775,
				["Volume"] = 0.42,
				["Speed"] = 1,
				["Jitter"] = 0.08,
				["Pool"] = 4
			},
			["Heavy"] = {
				["Id"] = 99303472069275,
				["Volume"] = 0.5,
				["Speed"] = 1,
				["Jitter"] = 0.05,
				["Pool"] = 3
			},
			["Finisher"] = {
				["Id"] = 127500992033611,
				["Volume"] = 0.45,
				["Speed"] = 1.08,
				["Jitter"] = 0.04,
				["Pool"] = 2
			},
			["Land"] = {
				["Id"] = 9125401975,
				["Volume"] = 0.5,
				["Speed"] = 1.1,
				["Jitter"] = 0.05,
				["Pool"] = 2
			},
			["Draw"] = {
				["Id"] = 131582996412900,
				["Volume"] = 0.55,
				["Speed"] = 1.05,
				["Jitter"] = 0.03,
				["Pool"] = 2
			}
		},
		["Fight"] = {
			["RadiusFront"] = 3.1,
			["RadiusSide"] = 4.3,
			["StartRadius"] = 6,
			["Bulge"] = 0.8,
			["Arrive"] = 0.03,
			["Bias"] = 0.035,
			["Compress"] = 0.55,
			["MaxWait"] = 0.2,
			["MaxWaitBoost"] = 0.12,
			["Echo"] = 0.08,
			["BoostScale"] = 0.75,
			["ViewerLag"] = 0.1,
			["ViewRange"] = 180,
			["ViewKeep"] = 1.15,
			["ViewFighters"] = 4,
			["LowViewFighters"] = 2,
			["LowViewRange"] = 60,
			["FxRange"] = 160,
			["GhostRange"] = 80,
			["ViewerPopupRange"] = 70,
			["ViewerPopupScale"] = 0.75,
			["ViewerPopups"] = 6,
			["EchoOffset"] = Vector3.new(-8, 0, 0),
			["GhostPool"] = 8,
			["ViewerGhostPool"] = 4,
			["GhostLife"] = 0.3,
			["GhostLifeBoost"] = 0.2,
			["GhostAlpha"] = 0.5,
			["Recoil"] = 0.35,
			["RecoilTime"] = 0.16,
			["TrailTail"] = 0.14,
			["Lean"] = 16,
			["Bank"] = 12,
			["DiveLean"] = 28,
			["Settle"] = 0.12,
			["DashColor"] = Color3.fromRGB(180, 92, 255),
			["DashSpark"] = Color3.fromRGB(217, 166, 255),
			["ChestY"] = 4.8,
			["ContactOut"] = 0.85,
			["SwingUp"] = 1.5,
			["SurfaceReach"] = 1.5,
			["SurfaceOut"] = 0.12,
			["CamNudge"] = 0.45,
			["RiseMin"] = 0.06,
			["RiseSpeed"] = 4,
			["Aura"] = {
				["Scale"] = 0.85,
				["Fade"] = 0.25,
				["Strength"] = 1.1
			},
			["Moves"] = {
				["Slash1"] = {
					["Anim"] = "Slash1",
					["Speed"] = 1.9,
					["Contact"] = 0.42,
					["Length"] = 0.44,
					["Dash"] = 0.16,
					["Hop"] = 0.55,
					["Side"] = 1,
					["Fx"] = "Slash",
					["Ghosts"] = {
						0,
						0.3,
						0.6,
						0.85
					}
				},
				["Slash2"] = {
					["Anim"] = "Slash2",
					["Speed"] = 1.9,
					["Contact"] = 0.42,
					["Length"] = 0.44,
					["Dash"] = 0.16,
					["Hop"] = 0.55,
					["Side"] = -1,
					["Fx"] = "Slash",
					["Ghosts"] = {
						0,
						0.3,
						0.6,
						0.85
					}
				},
				["Slash3"] = {
					["Anim"] = "Slash3",
					["Speed"] = 1.9,
					["Contact"] = 0.42,
					["Length"] = 0.44,
					["Dash"] = 0.17,
					["Hop"] = 0.7,
					["Side"] = 1,
					["Fx"] = "Slash",
					["Ghosts"] = {
						0,
						0.3,
						0.55,
						0.8
					}
				},
				["Slash4"] = {
					["Anim"] = "Slash4",
					["Speed"] = 1.9,
					["Contact"] = 0.42,
					["Length"] = 0.44,
					["Dash"] = 0.16,
					["Hop"] = 0.55,
					["Side"] = -1,
					["Fx"] = "Slash",
					["Ghosts"] = {
						0,
						0.3,
						0.6,
						0.85
					}
				},
				["Slash5"] = {
					["Anim"] = "Slash5",
					["Speed"] = 1.8,
					["Contact"] = 0.45,
					["Length"] = 0.44,
					["Dash"] = 0.17,
					["Hop"] = 0.6,
					["Side"] = 1,
					["Fx"] = "Heavy",
					["Ghosts"] = {
						0,
						0.3,
						0.55,
						0.8
					}
				},
				["Slash6"] = {
					["Anim"] = "Slash6",
					["Speed"] = 1.8,
					["Contact"] = 0.45,
					["Length"] = 0.44,
					["Dash"] = 0.15,
					["Hop"] = 0.5,
					["Side"] = 0,
					["Fx"] = "Heavy",
					["Ghosts"] = {
						0,
						0.3,
						0.6,
						0.85
					}
				},
				["Spin"] = {
					["Anim"] = "Spin",
					["Speed"] = 1.5,
					["Contact"] = 0.5,
					["Length"] = 0.46,
					["Dash"] = 0.14,
					["Hop"] = 0.35,
					["Radius"] = 2.5,
					["Spin"] = 0.32,
					["Side"] = 0,
					["Fx"] = "Spin",
					["Finisher"] = true,
					["Ghosts"] = {
						0.35,
						0.7
					}
				},
				["Air"] = {
					["Anim"] = "Air",
					["Speed"] = 1.35,
					["Contact"] = 0.55,
					["Length"] = 0.44,
					["Dash"] = 0.34,
					["Arrive"] = 0,
					["PathContact"] = 0.8,
					["Hop"] = 4.6,
					["Peak"] = 0.42,
					["Radius"] = 2.8,
					["Side"] = 0,
					["Fx"] = "Air",
					["Finisher"] = true,
					["Ghosts"] = {
						0.2,
						0.45,
						0.7
					}
				},
				["Flash"] = {
					["Anim"] = "FlashCut",
					["Speed"] = 2.2,
					["Contact"] = 0.35,
					["Length"] = 0.44,
					["Dash"] = 0.14,
					["Arrive"] = 0,
					["PathContact"] = 0.55,
					["Hop"] = 0.2,
					["Through"] = true,
					["Side"] = 1,
					["Fx"] = "Flash",
					["Ghosts"] = {
						0,
						0.2,
						0.4,
						0.6,
						0.8
					}
				},
				["Flash2"] = {
					["Anim"] = "FlashCut2",
					["Speed"] = 2.2,
					["Contact"] = 0.35,
					["Length"] = 0.44,
					["Dash"] = 0.14,
					["Arrive"] = 0,
					["PathContact"] = 0.55,
					["Hop"] = 0.2,
					["Through"] = true,
					["Side"] = -1,
					["Fx"] = "Flash",
					["Ghosts"] = {
						0,
						0.2,
						0.4,
						0.6,
						0.8
					}
				},
				["Opener"] = {
					["Anim"] = "Air",
					["Speed"] = 1.35,
					["Contact"] = 0.55,
					["Length"] = 0.44,
					["Dash"] = 0.46,
					["Arrive"] = 0,
					["PathContact"] = 0.82,
					["Hop"] = 5,
					["Peak"] = 0.4,
					["Radius"] = 3,
					["Side"] = 0,
					["Fx"] = "Opener",
					["Finisher"] = true,
					["Ghosts"] = {
						0.15,
						0.4,
						0.65
					}
				}
			},
			["Opener"] = {
				["Angle"] = 35,
				["MaxFrom"] = 14,
				["Face"] = 0.14
			},
			["Return"] = {
				["Time"] = 0.16,
				["Ghosts"] = {
					0.3,
					0.65
				}
			},
			["Pattern"] = {
				{
					"Slash1",
					-40
				},
				{
					"Slash2",
					70
				},
				{
					"Slash3",
					-125
				},
				{
					"Slash4",
					40
				},
				{
					"Slash5",
					-70
				},
				{
					"Spin",
					20
				},
				{
					"Slash1",
					-138
				},
				{
					"Slash2",
					95
				},
				{
					"Slash6",
					-30
				},
				{
					"Slash3",
					105
				},
				{
					"Slash4",
					-100
				},
				{
					"Air",
					-10
				}
			},
			["BoostPattern"] = {
				{
					"Flash",
					110
				},
				{
					"Slash6",
					60
				},
				{
					"Flash2",
					-120
				},
				{
					"Spin",
					-30
				}
			},
			["Fx"] = {
				["Slash"] = {
					["Knock"] = 24,
					["Twist"] = 7,
					["Hold"] = 0.05,
					["Shake"] = 0.16,
					["ShakeTime"] = 0.16,
					["Punch"] = -1.5,
					["Slash"] = 0.72,
					["Spark"] = 0.5,
					["Tap"] = 1.3
				},
				["Heavy"] = {
					["Knock"] = 28,
					["Twist"] = 9,
					["Hold"] = 0.06,
					["Shake"] = 0.28,
					["ShakeTime"] = 0.22,
					["Punch"] = -2.5,
					["Slash"] = 0.85,
					["Spark"] = 0.6,
					["Tap"] = 1.5
				},
				["Flash"] = {
					["Knock"] = 26,
					["Twist"] = 12,
					["Hold"] = 0.05,
					["Shake"] = 0.22,
					["ShakeTime"] = 0.18,
					["Punch"] = -2,
					["Slash"] = 1.15,
					["Spark"] = 0.55,
					["Tap"] = 1.4
				},
				["Spin"] = {
					["Knock"] = 34,
					["Twist"] = 16,
					["Hold"] = 0.08,
					["Shake"] = 0.45,
					["ShakeTime"] = 0.32,
					["Punch"] = -5,
					["Slash"] = 0.95,
					["Spark"] = 0.7,
					["Tap"] = 2
				},
				["Air"] = {
					["Knock"] = 34,
					["Twist"] = 10,
					["Hold"] = 0.09,
					["Shake"] = 0.55,
					["ShakeTime"] = 0.38,
					["Punch"] = -6,
					["Slash"] = 1.1,
					["Spark"] = 0.75,
					["Tap"] = 2.2
				},
				["Opener"] = {
					["Knock"] = 40,
					["Twist"] = 16,
					["Hold"] = 0.11,
					["Shake"] = 0.75,
					["ShakeTime"] = 0.45,
					["Punch"] = -8,
					["Slash"] = 1.3,
					["Spark"] = 0.85,
					["Tap"] = 2.4
				}
			},
			["Camera"] = {
				["Follow"] = 0.22,
				["Lift"] = 0.35,
				["Sway"] = 7,
				["SwayPeriod"] = 11,
				["Rate"] = 7,
				["ShakeRot"] = 2.2,
				["ShakeMove"] = 0.35
			}
		},
		["LeaveQuiet"] = 0.4,
		["Font"] = Font.new("rbxasset://fonts/families/FredokaOne.json"),
		["Grid"] = 1,
		["GridOffset"] = Vector3.new(0.3, 0, 0),
		["DummyIcons"] = {
			"rbxassetid://111864179800582",
			"rbxassetid://113191595010369",
			"rbxassetid://140216275432332",
			"rbxassetid://71234108904561",
			"rbxassetid://130042362445088",
			"rbxassetid://81403126384672",
			"rbxassetid://84247951120800",
			"rbxassetid://77018271095672",
			"rbxassetid://83019792526254",
			"rbxassetid://121405204989210",
			"rbxassetid://122197527587748",
			"rbxassetid://108158625138041",
			"rbxassetid://87200445389605",
			"rbxassetid://71310911084030",
			"rbxassetid://131995280442033",
			"rbxassetid://75133945519539",
			"rbxassetid://133171026896777",
			"rbxassetid://136111682971388",
			"rbxassetid://115990769678416",
			"rbxassetid://73163171965989",
			"rbxassetid://93277329214969",
			"rbxassetid://91913570532830",
			"rbxassetid://131594764440403",
			"rbxassetid://128043245770063",
			"rbxassetid://137681871945442",
			"rbxassetid://106219231457690",
			"rbxassetid://140329457522245",
			"rbxassetid://104696867687653",
			"rbxassetid://124693447647050",
			"rbxassetid://74363949648609",
			"rbxassetid://109483526267880",
			"rbxassetid://133411876926088",
			"rbxassetid://86694431714443",
			"rbxassetid://128549049263386"
		}
	}
	GameData.Config["TrainingConfig"].Locals = {
		["v_u_4"] = {
			{
				["Name"] = "Wood",
				["Points"] = 1,
				["Price"] = 1,
				["Accent"] = Color3.fromRGB(227, 174, 110)
			},
			{
				["Name"] = "Hay",
				["Points"] = 2,
				["Price"] = 1400,
				["Accent"] = Color3.fromRGB(246, 220, 134)
			},
			{
				["Name"] = "Stone",
				["Points"] = 5,
				["Price"] = 5200,
				["Accent"] = Color3.fromRGB(108, 192, 50)
			},
			{
				["Name"] = "Cactus",
				["Points"] = 11,
				["Price"] = 19600,
				["Accent"] = Color3.fromRGB(255, 111, 168)
			},
			{
				["Name"] = "Knight",
				["Points"] = 14,
				["Price"] = 74500,
				["Accent"] = Color3.fromRGB(212, 42, 42)
			},
			{
				["Name"] = "Pirate",
				["Points"] = 23,
				["Price"] = 285000,
				["Accent"] = Color3.fromRGB(200, 38, 46)
			},
			{
				["Name"] = "Gold",
				["Points"] = 53,
				["Price"] = 1100000,
				["Accent"] = Color3.fromRGB(255, 216, 74)
			},
			{
				["Name"] = "Candy",
				["Points"] = 109,
				["Price"] = 4200000,
				["Accent"] = Color3.fromRGB(255, 143, 200)
			},
			{
				["Name"] = "Ice",
				["Points"] = 162,
				["Price"] = 16200000,
				["Accent"] = Color3.fromRGB(143, 244, 255)
			},
			{
				["Name"] = "Reef",
				["Points"] = 231,
				["Price"] = 62600000,
				["Accent"] = Color3.fromRGB(59, 196, 196)
			},
			{
				["Name"] = "Volt",
				["Points"] = 539,
				["Price"] = 242000000,
				["Accent"] = Color3.fromRGB(255, 225, 74)
			},
			{
				["Name"] = "Tiki",
				["Points"] = 940,
				["Price"] = 960000000,
				["Accent"] = Color3.fromRGB(255, 198, 26)
			},
			{
				["Name"] = "Obsidian",
				["Points"] = 1600,
				["Price"] = 3800000000,
				["Accent"] = Color3.fromRGB(180, 77, 255)
			},
			{
				["Name"] = "Pumpkin",
				["Points"] = 2700,
				["Price"] = 15500000000,
				["Accent"] = Color3.fromRGB(255, 138, 31)
			},
			{
				["Name"] = "Lava",
				["Points"] = 4500,
				["Price"] = 61800000000,
				["Accent"] = Color3.fromRGB(255, 122, 26)
			},
			{
				["Name"] = "Samurai",
				["Points"] = 10800,
				["Price"] = 242000000000,
				["Accent"] = Color3.fromRGB(255, 158, 200)
			},
			{
				["Name"] = "Mech",
				["Points"] = 16000,
				["Price"] = 959000000000,
				["Accent"] = Color3.fromRGB(61, 224, 255)
			},
			{
				["Name"] = "Crystal",
				["Points"] = 27500,
				["Price"] = 3800000000000,
				["Accent"] = Color3.fromRGB(201, 160, 255)
			},
			{
				["Name"] = "Sludge",
				["Points"] = 54000,
				["Price"] = 15000000000000,
				["Accent"] = Color3.fromRGB(184, 255, 90)
			},
			{
				["Name"] = "Space",
				["Points"] = 107000,
				["Price"] = 58800000000000,
				["Accent"] = Color3.fromRGB(61, 224, 255)
			},
			{
				["Name"] = "Dragon",
				["Points"] = 164000,
				["Price"] = 230000000000000,
				["Accent"] = Color3.fromRGB(255, 138, 31)
			},
			{
				["Name"] = "Diamond",
				["Points"] = 268000,
				["Price"] = 899000000000000,
				["Accent"] = Color3.fromRGB(61, 224, 255)
			},
			{
				["Name"] = "Thunder",
				["Points"] = 464000,
				["Price"] = 3500000000000000,
				["Accent"] = Color3.fromRGB(255, 225, 74)
			},
			{
				["Name"] = "Sun",
				["Points"] = 1100000,
				["Price"] = 1.35e16,
				["Accent"] = Color3.fromRGB(255, 232, 90)
			},
			{
				["Name"] = "Moon",
				["Points"] = 1400000,
				["Price"] = 5.15e16,
				["Accent"] = Color3.fromRGB(255, 242, 176)
			},
			{
				["Name"] = "Galaxy",
				["Points"] = 2300000,
				["Price"] = 1.94e17,
				["Accent"] = Color3.fromRGB(224, 77, 216)
			},
			{
				["Name"] = "Black Hole",
				["Points"] = 4700000,
				["Price"] = 7.26e17,
				["Accent"] = Color3.fromRGB(255, 138, 42)
			},
			{
				["Name"] = "Rainbow",
				["Points"] = 9400000,
				["Price"] = 2.7e18,
				["Accent"] = Color3.fromRGB(255, 255, 255)
			},
			{
				["Name"] = "Angel",
				["Points"] = 13700000,
				["Price"] = 9.9e18,
				["Accent"] = Color3.fromRGB(255, 227, 138)
			},
			{
				["Name"] = "Eclipse",
				["Points"] = 23300000,
				["Price"] = 3.61e19,
				["Accent"] = Color3.fromRGB(255, 216, 74)
			},
			{
				["Name"] = "Starfall",
				["Points"] = 46800000,
				["Price"] = 1.3e20,
				["Accent"] = Color3.fromRGB(255, 122, 26)
			},
			{
				["Name"] = "Void",
				["Points"] = 93000000,
				["Price"] = 4.63e20,
				["Accent"] = Color3.fromRGB(138, 43, 255)
			},
			{
				["Name"] = "Santa",
				["Points"] = 186000000,
				["Price"] = 1.98e21,
				["Accent"] = Color3.fromRGB(255, 59, 78)
			},
			{
				["Name"] = "Nutcracker",
				["Points"] = 372000000,
				["Price"] = 8.5e21,
				["Accent"] = Color3.fromRGB(255, 186, 36)
			}
		}
	}
	GameData.Config["TutorialConfig"] = {
		["Attribute"] = "Tutorial",
		["Steps"] = {
			{
				["Key"] = "Hunt",
				["Text"] = "CATCH YOUR FIRST ANIMAL!"
			},
			{
				["Key"] = "Place",
				["Text"] = "PLACE IT IN YOUR PEN!"
			},
			{
				["Key"] = "Dummy",
				["Text"] = "GET A TRAINING DUMMY!"
			},
			{
				["Key"] = "Circle",
				["Text"] = "STAND IN THE CIRCLE!"
			},
			{
				["Key"] = "Leave",
				["Text"] = "NOW PRESS LEAVE!"
			},
			{
				["Key"] = "Sword",
				["Text"] = "BUY A NEW SWORD!"
			},
			{
				["Key"] = "Strike",
				["Text"] = "STRIKE AGAIN!"
			}
		},
		["Index"] = {},
		["Placed"] = 2,
		["Done"] = 5,
		["FirstShot"] = {
			["Stage"] = 1,
			["Slot"] = 1,
			["Gap"] = 2,
			["Max"] = 4
		},
		["RangeGoal"] = 11,
		["CheckEvery"] = 0.5,
		["Complete"] = "TUTORIAL COMPLETE!",
		["Next"] = "Train your Range to reach rarer animals!",
		["EquipText"] = "EQUIP YOUR ANIMAL!",
		["NextGoalSeconds"] = 6,
		["CelebrateHold"] = 4.6,
		["BannerHold"] = 3.6,
		["BannerWait"] = 4,
		["LeaveNames"] = {
			"LeaveButton",
			"Leave",
			"LEAVE"
		},
		["Beam"] = {
			["Texture"] = "rbxassetid://112027686880642",
			["TextureLength"] = 3,
			["TextureSpeed"] = -1,
			["Width"] = 3,
			["GroundClearance"] = 0.5,
			["HideWithin"] = 5,
			["Segments"] = 10,
			["Brightness"] = 2,
			["LightEmission"] = 0,
			["LightInfluence"] = 0,
			["FaceCamera"] = true,
			["TextureMode"] = Enum.TextureMode.Wrap
		},
		["ArrowImage"] = "rbxassetid://111672976359764",
		["ArrowSize"] = 56,
		["ArrowScale"] = {
			["Base"] = 720,
			["Min"] = 0.5,
			["Max"] = 2.2
		},
		["ArrowMargin"] = 8,
		["DisplayOrder"] = 36,
		["ScreenArrow"] = {
			["ZIndex"] = 900,
			["HoverHeight"] = 5,
			["Gap"] = 6,
			["BobDistance"] = 10,
			["BobTime"] = 0.9
		},
		["UiArrow"] = {
			["ZIndex"] = 900,
			["Gap"] = 6,
			["BobDistance"] = 10,
			["BobTime"] = 0.9
		},
		["Message"] = {
			["Top"] = 55,
			["Inner"] = 0.757,
			["WidthScale"] = 1.6,
			["TextHeight"] = 0.72,
			["BarHeight"] = 0.85,
			["BarTransparency"] = 0.55,
			["StrokeTransparency"] = 0.25,
			["Stroke"] = 4.2,
			["TypewriterInterval"] = 0.04,
			["FadeTime"] = 0.3,
			["Size"] = Vector2.new(0.7, 0.1)
		}
	}
	GameData.Config["UiMotionConfig"] = {
		["Root"] = "@ReallyWangUI on X",
		["Second"] = "@ReallyWangUI on X (2nd Screen)",
		["Window"] = {
			["OpenScale"] = 0.5,
			["CloseScale"] = 0.05,
			["SlideMargin"] = 12,
			["OpenInfo"] = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			["CloseInfo"] = TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			["Drop"] = UDim2.fromScale(0, 0.06),
			["SlideOpenInfo"] = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			["SlideCloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		},
		["WindowOverrides"] = {
			["Shop"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			},
			["QuestUI"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			},
			["FreeGiftWindow"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			},
			["SellFrame"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			},
			["WeaponShop"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			},
			["Settings"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			},
			["ConfirmSell"] = {
				["OpenScale"] = 0.62,
				["CloseScale"] = 0.04,
				["OpenInfo"] = TweenInfo.new(0.31, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				["CloseInfo"] = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				["Drop"] = UDim2.new()
			}
		},
		["Skip"] = {
			["HUD"] = true
		},
		["Slide"] = {
			["ActivePets"] = true
		},
		["NoIntro"] = {
			["ActivePets"] = true,
			["Shop"] = true,
			["GiftWindow"] = true,
			["QuestUI"] = true,
			["FreeGiftWindow"] = true,
			["SellFrame"] = true,
			["WeaponShop"] = true,
			["Settings"] = true,
			["ConfirmSell"] = true
		},
		["NoFocus"] = {
			["ActivePets"] = true,
			["WeaponShop"] = true,
			["TrailShop"] = true
		},
		["Focus"] = {
			["Blur"] = 8,
			["Fov"] = 10,
			["OpenInfo"] = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			["CloseInfo"] = TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			["Overrides"] = {
				["Shop"] = {
					["Blur"] = 12,
					["Fov"] = -5
				}
			}
		},
		["Intro"] = {
			["Delay"] = 0.125,
			["Wave"] = 0.5,
			["ChildGap"] = 0.04,
			["ScaleF"] = 3.2,
			["ScaleD"] = 0.45,
			["TiltF"] = 3.2,
			["TiltD"] = 0.5,
			["Fade"] = 0.15,
			["ArtFade"] = 0.15,
			["MaxPieces"] = 160,
			["MaxFreezeChildren"] = 400,
			["Card"] = {
				["From"] = 0.55,
				["TiltMin"] = 0,
				["TiltMax"] = 0
			},
			["Pop"] = {
				["From"] = 0.6,
				["TiltMin"] = 4,
				["TiltMax"] = 9
			},
			["Element"] = {
				["From"] = 0.5,
				["TiltMin"] = 0,
				["TiltMax"] = 14
			},
			["Decor"] = {
				["BG"] = true,
				["Studs"] = true,
				["Slash"] = true,
				["Shine"] = true,
				["InnerShine"] = true,
				["Spotlight"] = true,
				["Effect"] = true,
				["Background"] = true,
				["Shadow"] = true,
				["Outline"] = true,
				["CloseOutline"] = true,
				["Stroke"] = true,
				["UnderlineStroke"] = true,
				["Glow"] = true,
				["Ripple"] = true,
				["Halo"] = true,
				["Clouds"] = true,
				["AngelWings"] = true,
				["AnimatedOuter"] = true,
				["DoubleSize"] = true,
				["Gradient"] = true,
				["Overlay"] = true,
				["Pattern"] = true
			}
		},
		["Press"] = {
			["Hover"] = 1.07,
			["Down"] = 0.9,
			["HoverF"] = 5,
			["HoverD"] = 0.9,
			["DownF"] = 7,
			["DownD"] = 1,
			["ReleaseF"] = 4,
			["ReleaseD"] = 0.38,
			["Tilt"] = 5,
			["TiltF"] = 3,
			["TiltD"] = 0.35,
			["FlashFrom"] = 0.5,
			["RingGrow"] = 1.22,
			["RingPad"] = 10,
			["RingThickness"] = 4,
			["RingFrom"] = 0.15,
			["SparkleCount"] = 7,
			["SparkleTime"] = 0.45,
			["FlashInfo"] = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			["RingInfo"] = TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			["RingFadeInfo"] = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			["SparkleDist"] = {
				34,
				72
			},
			["SparkleSize"] = {
				8,
				14
			},
			["SparkleColors"] = {
				Color3.fromRGB(255, 226, 92),
				Color3.fromRGB(255, 255, 255),
				Color3.fromRGB(255, 186, 60)
			},
			["SparkleWords"] = {
				"purchase",
				"buy",
				"claim",
				"redeem",
				"confirm",
				"equip",
				"collect",
				"rebirth",
				"spin",
				"hatch",
				"fuse",
				"sell",
				"unlock",
				"upgrade"
			}
		}
	}
	GameData.Config["WeatherConfig"] = {
		["Event"] = "Weather",
		["NameAttribute"] = "Weather",
		["EndsAttribute"] = "WeatherEnds",
		["Types"] = {},
		["Default"] = "ChristmasSnow",
		["Flash"] = {
			["Time"] = 1.5,
			["Density"] = 0.42,
			["Haze"] = 2.2,
			["Grade"] = {
				["Brightness"] = 0.12,
				["Contrast"] = -0.04,
				["TintColor"] = Color3.fromRGB(228, 242, 255)
			}
		},
		["Blend"] = 4,
		["Intro"] = {
			["Hold"] = 3.6,
			["Pop"] = 0.35,
			["Fade"] = 0.3
		},
		["Snow"] = {
			["Burst"] = 0.7,
			["Quality"] = {
				["Low"] = 0.3,
				["Mid"] = 0.55,
				["High"] = 1
			},
			["LowMode"] = {
				["Layer"] = "Far",
				["Rate"] = 0.25
			},
			["Layers"] = {
				{
					["Name"] = "Near",
					["Texture"] = "rbxassetid://94561081247309",
					["Height"] = 16,
					["Ahead"] = 10,
					["Rate"] = 230,
					["Spread"] = 14,
					["Emission"] = 0.45,
					["Alpha"] = 0.05,
					["Area"] = {
						46,
						2,
						46
					},
					["Life"] = {
						3,
						4
					},
					["Speed"] = {
						5,
						7
					},
					["Size"] = {
						0.22,
						0.48
					},
					["Wind"] = {
						1.6,
						-1,
						0.6
					},
					["Color"] = Color3.fromRGB(246, 250, 255)
				},
				{
					["Name"] = "Far",
					["Texture"] = "rbxassetid://94561081247309",
					["Height"] = 42,
					["Ahead"] = 45,
					["Rate"] = 220,
					["Spread"] = 10,
					["Emission"] = 0.35,
					["Alpha"] = 0.1,
					["Area"] = {
						170,
						2,
						170
					},
					["Life"] = {
						6,
						8
					},
					["Speed"] = {
						6,
						9
					},
					["Size"] = {
						0.7,
						1.25
					},
					["Wind"] = {
						1.6,
						-0.8,
						0.6
					},
					["Color"] = Color3.fromRGB(240, 247, 255)
				},
				{
					["Name"] = "Bokeh",
					["Texture"] = "rbxassetid://74221790314409",
					["Height"] = 8,
					["Ahead"] = 6,
					["Rate"] = 10,
					["Spread"] = 20,
					["Emission"] = 0.25,
					["Alpha"] = 0.62,
					["Area"] = {
						24,
						2,
						24
					},
					["Life"] = {
						2,
						2.8
					},
					["Speed"] = {
						3,
						4.5
					},
					["Size"] = {
						0.6,
						1.1
					},
					["Wind"] = {
						1.2,
						-0.6,
						0.4
					},
					["Color"] = Color3.fromRGB(235, 245, 255)
				}
			}
		},
		["Ambience"] = {
			["Volume"] = 1,
			["FieldVolume"] = 0.45
		}
	}
	GameData.Config["WinterCineConfig"] = {
		["Remote"] = "WinterCine",
		["CastFolder"] = "CineCast",
		["AdminModel"] = "Admin",
		["HeroOverride"] = "HeroOverride",
		["AdminUserId"] = 11606275306,
		["AdminName"] = "PKA6077",
		["Verified"] = true,
		["Lucky"] = 5,
		["Lead"] = 3,
		["GlobalLead"] = 8,
		["Event"] = "Christmas",
		["OpenAt"] = 1.2,
		["Length"] = 28.5,
		["GrantAt"] = 24.6,
		["Cooldown"] = 45,
		["WaitFree"] = 20,
		["Sword"] = "Frostbite",
		["Dummy"] = "Level33",
		["DummyFallback"] = "Level32",
		["Keeper"] = "Blacksmith",
		["Lines"] = {
			["Map"] = "NEW MAP?",
			["Yes"] = "YES!",
			["Sword"] = "NEW SWORD?",
			["Yes2"] = "YES!!"
		},
		["Stage"] = {
			["Front"] = 4,
			["Side"] = 0,
			["Gap"] = 2.3,
			["WalkFrom"] = Vector3.new(5, 0, -13),
			["Dummy"] = Vector3.new(-9, 0, 8)
		},
		["HideWorld"] = {
			"TutorialArrowParts"
		},
		["Colors"] = {
			["Ice"] = Color3.fromRGB(143, 230, 255),
			["IceDeep"] = Color3.fromRGB(70, 150, 255),
			["Gold"] = Color3.fromRGB(255, 212, 64),
			["Clover"] = Color3.fromRGB(120, 245, 110),
			["Santa"] = Color3.fromRGB(255, 59, 78)
		},
		["Anims"] = {
			["Idle"] = "rbxassetid://507766388",
			["Walk"] = "rbxassetid://507777826",
			["Jump"] = "rbxassetid://507765000",
			["Fall"] = "rbxassetid://507767968",
			["Wave"] = "rbxassetid://507770239",
			["Point"] = "rbxassetid://507770453",
			["Cheer"] = "rbxassetid://507770677"
		}
	}
	GameData.Config["WinterLightsConfig"] = {
		["Tex"] = {
			["Rays"] = "rbxassetid://106549834739155",
			["Haze"] = "rbxassetid://112602904349760",
			["RaysFallback"] = "rbxassetid://140069293336798",
			["HazeFallback"] = "rbxassetid://74221790314409",
			["Star"] = "rbxassetid://81540707630073",
			["Glow"] = "rbxassetid://74221790314409"
		},
		["Folder"] = "WinterLights",
		["Sky"] = {
			["Sun"] = "rbxasset://sky/moon.jpg",
			["SunSize"] = 8,
			["Faces"] = {
				["Bk"] = "rbxassetid://120414180263407",
				["Dn"] = "rbxassetid://130163447374226",
				["Ft"] = "rbxassetid://129138835832848",
				["Lf"] = "rbxassetid://74970023857685",
				["Rt"] = "rbxassetid://139073547598463",
				["Up"] = "rbxassetid://131377851070882"
			}
		},
		["Aurora"] = {
			["Heading"] = Vector3.new(0, 0, 1),
			["MinY"] = 0,
			["MaxY"] = 80,
			["Curve"] = 0.33,
			["BeamSegments"] = {
				["High"] = 8,
				["Mid"] = 6,
				["Low"] = 5,
				["Lite"] = 4
			},
			["Nodes"] = {
				["High"] = 10,
				["Mid"] = 8,
				["Low"] = 6,
				["Lite"] = 5
			},
			["Curtains"] = {
				["High"] = 3,
				["Mid"] = 2,
				["Low"] = 1,
				["Lite"] = 1
			},
			["LayerCap"] = {
				["High"] = 3,
				["Mid"] = 2,
				["Low"] = 2,
				["Lite"] = 1
			},
			["Pulse"] = {
				["Rate"] = 10,
				["Speed"] = 0.22,
				["Depth"] = 0.35,
				["Waves"] = 1.4
			},
			["Drift"] = {
				["Speed"] = 0.05,
				["Amount"] = 0.35
			}
		},
		["Bulbs"] = {
			["Size"] = 0.46,
			["Hook"] = 12,
			["Droop"] = 1.7,
			["WireWidth"] = 0.14,
			["WireCurveSign"] = 1,
			["Dim"] = 0.28,
			["Spacing"] = {
				["High"] = 2.4,
				["Mid"] = 3.2,
				["Low"] = 4.2,
				["Lite"] = 6
			},
			["Max"] = {
				["High"] = 280,
				["Mid"] = 190,
				["Low"] = 130,
				["Lite"] = 90
			},
			["WireColor"] = Color3.fromRGB(24, 52, 32),
			["Colors"] = {
				Color3.fromRGB(255, 58, 58),
				Color3.fromRGB(60, 235, 95),
				Color3.fromRGB(255, 196, 48),
				Color3.fromRGB(70, 160, 255)
			},
			["Twinkle"] = {
				["Speed"] = 2.1,
				["Spread"] = 0.75,
				["Sparkle"] = 0.03,
				["Range"] = 170,
				["Rate"] = {
					["High"] = 12,
					["Mid"] = 8,
					["Low"] = 6
				}
			},
			["Walls"] = {
				["Inset"] = 0.4,
				["Below"] = 0.7,
				["Names"] = {
					"SideCap",
					"BackCap",
					"FrontCap"
				}
			},
			["Stalls"] = {
				["Pattern"] = "^AwningFrontEdge%d+$",
				["Below"] = 0.12,
				["Front"] = 0.3,
				["Droop"] = 0.7
			}
		},
		["Lights"] = {
			["Refresh"] = 0.4,
			["Range"] = 150,
			["Cap"] = {
				["High"] = 24,
				["Mid"] = 14,
				["Low"] = 8,
				["Lite"] = 0
			},
			["Garland"] = {
				["Every"] = 6,
				["Range"] = 10,
				["Brightness"] = 1.7,
				["Offset"] = Vector3.new(0, -0.6, 0)
			},
			["Sign"] = {
				["Every"] = 4,
				["Max"] = 6,
				["Range"] = 12,
				["Brightness"] = 1.4
			},
			["Lantern"] = {
				["Range"] = 17,
				["Brightness"] = 2,
				["Flicker"] = 0.14,
				["Priority"] = 0.6,
				["Color"] = Color3.fromRGB(255, 170, 90)
			}
		},
		["Lanterns"] = {
			["Inset"] = 4,
			["Back"] = 1.3,
			["Height"] = 6.175,
			["Count"] = {
				["High"] = 6,
				["Mid"] = 6,
				["Low"] = 4,
				["Lite"] = 4
			}
		},
		["Moon"] = {
			["Distance"] = 900,
			["Size"] = 260,
			["Alpha"] = 0.6,
			["Color"] = Color3.fromRGB(176, 208, 255),
			["Inner"] = {
				["Size"] = 80,
				["Alpha"] = 0.3
			}
		},
		["Sparkle"] = {
			["Area"] = Vector3.new(44, 0.2, 44),
			["Ahead"] = 12,
			["Size"] = 0.28,
			["Every"] = 0.2,
			["Rate"] = {
				["High"] = 18,
				["Mid"] = 11,
				["Low"] = 6
			},
			["Life"] = {
				0.45,
				1.1
			},
			["Color"] = Color3.fromRGB(225, 240, 255)
		}
	}
	GameData.Config["WinterLightsConfig"].Locals = {
		["v8"] = {
			["Side"] = 0,
			["Distance"] = 540,
			["Height"] = 175,
			["Span"] = 1100,
			["Sag"] = 70,
			["Depth"] = 85,
			["Waves"] = 1.35,
			["Speed"] = 0.035,
			["Phase"] = 0,
			["Layers"] = {
				{
					["Tex"] = "Rays",
					["Width"] = 70,
					["Lift"] = 0,
					["Bright"] = 1.6,
					["Alpha"] = 0.3,
					["Length"] = 170,
					["Scroll"] = 0.025,
					["Colors"] = {
						Color3.fromRGB(60, 255, 150),
						Color3.fromRGB(80, 255, 190)
					}
				},
				{
					["Tex"] = "Rays",
					["Width"] = 110,
					["Lift"] = 75,
					["Bright"] = 1.1,
					["Alpha"] = 0.5,
					["Length"] = 240,
					["Scroll"] = -0.018,
					["Colors"] = {
						Color3.fromRGB(60, 220, 255),
						Color3.fromRGB(120, 140, 255)
					}
				},
				{
					["Tex"] = "Haze",
					["Width"] = 200,
					["Lift"] = 135,
					["Bright"] = 0.8,
					["Alpha"] = 0.7,
					["Length"] = 520,
					["Scroll"] = 0.008,
					["Colors"] = {
						Color3.fromRGB(150, 80, 255),
						Color3.fromRGB(230, 90, 210)
					}
				}
			}
		},
		["v9"] = {
			["Side"] = -260,
			["Distance"] = 760,
			["Height"] = 235,
			["Span"] = 800,
			["Sag"] = 50,
			["Depth"] = 70,
			["Waves"] = 1.1,
			["Speed"] = -0.028,
			["Phase"] = 2.1,
			["Layers"] = {
				{
					["Tex"] = "Rays",
					["Width"] = 85,
					["Lift"] = 0,
					["Bright"] = 1.3,
					["Alpha"] = 0.4,
					["Length"] = 200,
					["Scroll"] = -0.02,
					["Colors"] = {
						Color3.fromRGB(70, 255, 170),
						Color3.fromRGB(60, 240, 230)
					}
				},
				{
					["Tex"] = "Haze",
					["Width"] = 180,
					["Lift"] = 100,
					["Bright"] = 0.7,
					["Alpha"] = 0.72,
					["Length"] = 480,
					["Scroll"] = 0.01,
					["Colors"] = {
						Color3.fromRGB(110, 110, 255),
						Color3.fromRGB(190, 90, 255)
					}
				}
			}
		},
		["v10"] = {
			["Yaw"] = 180,
			["Side"] = 120,
			["Distance"] = 620,
			["Height"] = 210,
			["Span"] = 900,
			["Sag"] = 60,
			["Depth"] = 75,
			["Waves"] = 1.2,
			["Speed"] = 0.03,
			["Phase"] = 4.2,
			["Layers"] = {
				{
					["Tex"] = "Rays",
					["Width"] = 75,
					["Lift"] = 0,
					["Bright"] = 1.3,
					["Alpha"] = 0.4,
					["Length"] = 190,
					["Scroll"] = 0.022,
					["Colors"] = {
						Color3.fromRGB(80, 255, 170),
						Color3.fromRGB(60, 235, 240)
					}
				},
				{
					["Tex"] = "Haze",
					["Width"] = 170,
					["Lift"] = 95,
					["Bright"] = 0.7,
					["Alpha"] = 0.74,
					["Length"] = 460,
					["Scroll"] = -0.01,
					["Colors"] = {
						Color3.fromRGB(120, 100, 255),
						Color3.fromRGB(200, 90, 240)
					}
				}
			}
		}
	}
	GameData.Config["WorldConfig"] = {
		["TrackHalfWidth"] = 40,
		["TrackCenterX"] = -3.5,
		["EntranceZ"] = -2,
		["MaxArea"] = 19,
		["WalkSpeed"] = 24,
		["JumpHeight"] = 7.2,
		["SpawnPosition"] = Vector3.new(0.8, 1.5, -1.6),
		["SpawnSize"] = Vector3.new(12, 1, 12),
		["SpawnFacing"] = Vector3.new(0, 0, 1),
		["Requirements"] = {
			100,
			1000,
			15000,
			225000,
			3375000,
			50000000,
			750000000,
			11250000000,
			168750000000,
			2500000000000,
			37500000000000,
			562500000000000,
			8500000000000000,
			4.25e17,
			2.125e19,
			1e21,
			5e23,
			2.5e25
		},
		["Rarities"] = {
			"Common",
			"Uncommon",
			"Rare",
			"Epic",
			"Legendary",
			"Mythic"
		},
		["RarityValue"] = {
			1,
			1.8,
			3,
			5,
			8,
			14
		},
		["RarityColors"] = {
			Color3.fromRGB(200, 200, 200),
			Color3.fromRGB(90, 220, 90),
			Color3.fromRGB(70, 150, 255),
			Color3.fromRGB(180, 90, 255),
			Color3.fromRGB(255, 180, 40),
			Color3.fromRGB(255, 60, 90)
		},
		["RarityChances"] = {
			{
				60,
				24,
				10,
				4,
				1.5,
				0.5
			},
			{
				62.47,
				23,
				9.2,
				3.6,
				1.3,
				0.43
			},
			{
				63.83,
				23,
				8.5,
				3.2,
				1.1,
				0.37
			},
			{
				65.88,
				22,
				7.9,
				2.9,
				1,
				0.32
			},
			{
				66.95,
				22,
				7.3,
				2.6,
				0.88,
				0.27
			},
			{
				69,
				21,
				6.7,
				2.3,
				0.77,
				0.23
			},
			{
				69.83,
				21,
				6.2,
				2.1,
				0.67,
				0.2
			},
			{
				71.64,
				20,
				5.7,
				1.9,
				0.59,
				0.17
			},
			{
				72.34,
				20,
				5.3,
				1.7,
				0.51,
				0.15
			},
			{
				74.02,
				19,
				4.9,
				1.5,
				0.45,
				0.13
			},
			{
				74.6,
				19,
				4.5,
				1.4,
				0.39,
				0.11
			},
			{
				76.27,
				18,
				4.1,
				1.2,
				0.34,
				0.09
			},
			{
				76.72,
				18,
				3.8,
				1.1,
				0.3,
				0.08
			},
			{
				78.18,
				17,
				3.5,
				0.99,
				0.26,
				0.07
			},
			{
				78.52,
				17,
				3.3,
				0.89,
				0.23,
				0.06
			},
			{
				79.95,
				16,
				3,
				0.8,
				0.2,
				0.05
			},
			{
				81.338,
				15,
				2.727,
				0.719,
				0.174,
				0.042
			},
			{
				82.689,
				14,
				2.479,
				0.646,
				0.151,
				0.035
			},
			{
				84.01,
				13,
				2.25,
				0.58,
				0.131,
				0.029
			},
			{
				85.3,
				12,
				2.04,
				0.52,
				0.116,
				0.024
			},
			{
				86.56,
				11,
				1.85,
				0.468,
				0.102,
				0.02
			}
		},
		["Worlds"] = {
			{
				["Name"] = "Sunny Meadow",
				["Theme"] = "Plains",
				["Value"] = 45,
				["Color"] = Color3.fromHex("8CE65A")
			},
			{
				["Name"] = "Oakwood Forest",
				["Theme"] = "Forest",
				["Value"] = 1350,
				["Color"] = Color3.fromHex("3CB45A")
			},
			{
				["Name"] = "Golden Dunes",
				["Theme"] = "Sahara",
				["Value"] = 36000,
				["Color"] = Color3.fromHex("F0C864")
			},
			{
				["Name"] = "Pine Ridge",
				["Theme"] = "Taiga",
				["Value"] = 300000,
				["Color"] = Color3.fromHex("5AC8A0")
			},
			{
				["Name"] = "Frostpeak",
				["Theme"] = "Winter",
				["Value"] = 5250000,
				["Color"] = Color3.fromHex("A0DCFF")
			},
			{
				["Name"] = "Red Canyon",
				["Theme"] = "Desert",
				["Value"] = 90000000,
				["Color"] = Color3.fromHex("E6A050")
			},
			{
				["Name"] = "Magma Crater",
				["Theme"] = "Volcanic",
				["Value"] = 1500000000,
				["Color"] = Color3.fromHex("FF6A2A")
			},
			{
				["Name"] = "Toxic Wastes",
				["Theme"] = "Radioactive",
				["Value"] = 30000000000,
				["Color"] = Color3.fromHex("A0FF3C")
			},
			{
				["Name"] = "Starlight Grove",
				["Theme"] = "CosmicForest",
				["Value"] = 450000000000,
				["Color"] = Color3.fromHex("B45AFF")
			},
			{
				["Name"] = "Lunar Base",
				["Theme"] = "Moon",
				["Value"] = 4500000000000,
				["Color"] = Color3.fromHex("C8C8F0")
			},
			{
				["Name"] = "Cloud Kingdom",
				["Theme"] = "Angelic",
				["Value"] = 30000000000000,
				["Color"] = Color3.fromHex("FFF0A0")
			},
			{
				["Name"] = "Thunder Works",
				["Theme"] = "Voltage",
				["Value"] = 135000000000000,
				["Color"] = Color3.fromHex("FFE628")
			},
			{
				["Name"] = "Shroom Hollow",
				["Theme"] = "Mushroom",
				["Value"] = 450000000000000,
				["Color"] = Color3.fromHex("E66EB4")
			},
			{
				["Name"] = "Sugar Rush",
				["Theme"] = "Candy",
				["Value"] = 1200000000000000,
				["Color"] = Color3.fromHex("FF8CC8")
			},
			{
				["Name"] = "Gem Caverns",
				["Theme"] = "Crystal",
				["Value"] = 3750000000000000,
				["Color"] = Color3.fromHex("78C8FF")
			},
			{
				["Name"] = "Buccaneer Bay",
				["Theme"] = "Pirate",
				["Value"] = 1.2e16,
				["Color"] = Color3.fromHex("3CC8C8")
			},
			{
				["Name"] = "Abyss Reef",
				["Theme"] = "Ocean",
				["Value"] = 3.9e16,
				["Color"] = Color3.fromHex("1E6EFF")
			},
			{
				["Name"] = "Aurora Peak",
				["Theme"] = "Aurora",
				["Value"] = 1.268e17,
				["Color"] = Color3.fromHex("9CEBFF")
			},
			{
				["Name"] = "North Pole",
				["Theme"] = "Christmas",
				["Value"] = 4.121e17,
				["Color"] = Color3.fromHex("FF3B4E")
			},
			{
				["Name"] = "Krampus Keep",
				["Theme"] = "Krampus",
				["Value"] = 1.339e18,
				["Color"] = Color3.fromHex("FFB43C")
			},
			{
				["Name"] = "Midnight Toyworks",
				["Theme"] = "Toyworks",
				["Value"] = 4.352e18,
				["Color"] = Color3.fromHex("9758FF")
			}
		},
		["ZoneStart"] = {
			0,
			-1000,
			-2000,
			-3000,
			-4000,
			-5000,
			-6000,
			-7000,
			-8000,
			-9000,
			-10000,
			-11000,
			-12000,
			-13000,
			-14000,
			-15000,
			-16000,
			-17200,
			-18200,
			-19300,
			-20400
		},
		["ZoneEnd"] = {},
		["NestZ"] = {},
		["NestsPerWorld"] = 5,
		["CarryTime"] = {
			5,
			7.5,
			8,
			9,
			10.5,
			12,
			15,
			18,
			21,
			24.5,
			28.5,
			33,
			37.5,
			41,
			44,
			48,
			52,
			56,
			60,
			64,
			68
		},
		["NestLayout"] = {
			["Main"] = {
				{
					0.8,
					0.4
				},
				{
					-21.6,
					-2.8
				},
				{
					-13.6,
					-26
				},
				{
					11.6,
					-26.4
				},
				{
					22,
					-4.8
				}
			},
			["Late"] = {
				{
					4.6,
					0.2
				},
				{
					-13.5,
					13.8
				},
				{
					-24.2,
					-8.3
				},
				{
					-6.7,
					-26.4
				},
				{
					15.9,
					-18.5
				}
			}
		},
		["CarrySpeed"] = {},
		["CarryAnimMaxSpeed"] = 3,
		["WallZ"] = {}
	}
	GameData.Config["WorldConfig"].Locals = {
		["v4"] = {
			[17] = 628,
			[18] = 428,
			[19] = 428,
			[20] = 428,
			[21] = 428
		}
	}
	GameData.Config["WorldTreeConfig"] = {
		["Mutation"] = "Emerald",
		["Title"] = "WORLD TREE!",
		["Kicker"] = "EMERALD",
		["Height"] = "HEIGHT",
		["Assets"] = {
			["Folder"] = "WorldTree",
			["Trunk"] = "WTrunk",
			["Roots"] = "WRoots",
			["Crown"] = "WCrown",
			["Gem"] = "EmeraldGem",
			["Bird"] = "Bird",
			["Branches"] = {
				"WBranchA",
				"WBranchB"
			},
			["Clouds"] = {
				"CloudA",
				"CloudB",
				"CloudC"
			},
			["Islands"] = {
				"IslandA",
				"IslandB"
			},
			["Turf"] = {
				"TurfA",
				"TurfB"
			}
		},
		["Omen"] = {
			["Base"] = 0.8,
			["PerStep"] = 0.03
		},
		["Roots"] = 0.5,
		["Sprout"] = 0.4,
		["Climb"] = {
			["Base"] = 1.5,
			["PerStep"] = 0.06
		},
		["Breach"] = 0.35,
		["Bloom"] = {
			["Base"] = 0.8,
			["PerStep"] = 0.03
		},
		["Hush"] = 0.5,
		["Climax"] = 1,
		["Outro"] = {
			["Base"] = 1.1,
			["PerStep"] = 0.05
		},
		["Return"] = 0.9,
		["HitStop"] = {
			["Roots"] = 0.05,
			["Breach"] = 0.06,
			["Climax"] = 0.12
		},
		["Slow"] = {
			["Scale"] = 0.3,
			["Hold"] = 0.45,
			["Ramp"] = 0.35
		},
		["Clouds"] = {
			["Height"] = 95,
			["PerStep"] = 18,
			["PerEgg"] = 2.2
		},
		["Crown"] = {
			["Extra"] = 55,
			["PerEgg"] = 1.4
		},
		["Tree"] = {
			["Trunk"] = 0.22,
			["Crown"] = 2,
			["Roots"] = 1,
			["Branch"] = 0.8
		},
		["Altitude"] = {
			["Base"] = 1000,
			["PerStep"] = 250
		},
		["Mix"] = {
			["Threshold"] = -8,
			["Ratio"] = 3,
			["Attack"] = 0.003,
			["Release"] = 0.2
		},
		["Budget"] = {
			["Lite"] = {
				["Clouds"] = 8,
				["Islands"] = 1,
				["Birds"] = 0,
				["Branches"] = 4,
				["Debris"] = 6,
				["Turf"] = 2,
				["Gems"] = 8,
				["Leaves"] = 10,
				["Impact"] = false,
				["Fireflies"] = false
			},
			["Low"] = {
				["Clouds"] = 14,
				["Islands"] = 2,
				["Birds"] = 2,
				["Branches"] = 6,
				["Debris"] = 10,
				["Turf"] = 4,
				["Gems"] = 14,
				["Leaves"] = 18,
				["Impact"] = true,
				["Fireflies"] = true
			},
			["Mid"] = {
				["Clouds"] = 24,
				["Islands"] = 3,
				["Birds"] = 4,
				["Branches"] = 8,
				["Debris"] = 16,
				["Turf"] = 6,
				["Gems"] = 24,
				["Leaves"] = 30,
				["Impact"] = true,
				["Fireflies"] = true
			},
			["High"] = {
				["Clouds"] = 36,
				["Islands"] = 4,
				["Birds"] = 6,
				["Branches"] = 10,
				["Debris"] = 24,
				["Turf"] = 8,
				["Gems"] = 36,
				["Leaves"] = 44,
				["Impact"] = true,
				["Fireflies"] = true
			}
		},
		["Sounds"] = {
			["EmeraldQuake"] = {
				["Id"] = 9112775181,
				["Volume"] = 0.34,
				["Speed"] = 1.02,
				["Loop"] = true,
				["Check"] = true
			},
			["EmeraldRoots"] = {
				["Id"] = 9126282474,
				["Volume"] = 0.75,
				["Speed"] = 0.98,
				["Pool"] = 2,
				["Check"] = true
			},
			["EmeraldThud"] = {
				["Id"] = 9113225986,
				["Volume"] = 0.98,
				["Speed"] = 0.892,
				["Pool"] = 4,
				["Check"] = true
			},
			["EmeraldSprout"] = {
				["Id"] = 1848298868,
				["Volume"] = 0.78,
				["Speed"] = 1.102,
				["Pool"] = 2,
				["Check"] = true
			},
			["EmeraldSub"] = {
				["Id"] = 1837830084,
				["Volume"] = 0.8,
				["Speed"] = 1.02,
				["Pool"] = 2,
				["Check"] = true
			},
			["EmeraldGust"] = {
				["Id"] = 130945366711915,
				["Volume"] = 0.7,
				["Speed"] = 0.98,
				["Pool"] = 2,
				["Check"] = true
			},
			["EmeraldWind"] = {
				["Id"] = 139725280625973,
				["Volume"] = 0.75,
				["Speed"] = 1.02,
				["Peak"] = 1.5,
				["Check"] = true
			},
			["EmeraldAiry"] = {
				["Id"] = 9125742262,
				["Volume"] = 0.4,
				["Speed"] = 0.98,
				["Loop"] = true
			},
			["EmeraldRiser"] = {
				["Id"] = 94077390731779,
				["Volume"] = 0.52,
				["Speed"] = 1.081,
				["Peak"] = 3,
				["Check"] = true
			},
			["EmeraldChoir"] = {
				["Id"] = 1846902441,
				["Volume"] = 0.5,
				["Speed"] = 0.98,
				["Check"] = true
			},
			["EmeraldHeart"] = {
				["Id"] = 1837830050,
				["Volume"] = 0.86,
				["Speed"] = 0.921,
				["Pool"] = 3,
				["Check"] = true
			},
			["EmeraldHeaven"] = {
				["Id"] = 9045294353,
				["Volume"] = 0.68,
				["Speed"] = 0.911,
				["Check"] = true
			},
			["EmeraldBraam"] = {
				["Id"] = 79894991988109,
				["Volume"] = 0.68,
				["Speed"] = 0.892,
				["Check"] = true
			},
			["EmeraldTwinkle"] = {
				["Id"] = 9125635442,
				["Volume"] = 0.5,
				["Speed"] = 1.176,
				["Pool"] = 3,
				["Check"] = true
			},
			["EmeraldShimmer"] = {
				["Id"] = 9116394756,
				["Volume"] = 0.7,
				["Speed"] = 1.081,
				["Pool"] = 2,
				["Check"] = true
			},
			["EmeraldInhale"] = {
				["Id"] = 1837834352,
				["Volume"] = 0.95,
				["Speed"] = 1.091,
				["Peak"] = 3.9,
				["Check"] = true
			},
			["EmeraldDivine"] = {
				["Id"] = 119001418624320,
				["Volume"] = 0.55,
				["Speed"] = 1.02,
				["Check"] = true
			},
			["EmeraldPop"] = {
				["Id"] = 9116406151,
				["Volume"] = 0.55,
				["Speed"] = 0.98,
				["Pool"] = 6
			},
			["EmeraldChime"] = {
				["Id"] = 9116395085,
				["Volume"] = 0.6,
				["Speed"] = 1.02,
				["Pool"] = 3
			},
			["EmeraldBoom"] = {
				["Id"] = 9125401975,
				["Volume"] = 0.9,
				["Speed"] = 0.98,
				["Pool"] = 3
			},
			["EmeraldCrumble"] = {
				["Id"] = 8044058354,
				["Volume"] = 0.55,
				["Speed"] = 1.02,
				["Pool"] = 2
			},
			["EmeraldTick"] = {
				["Id"] = 9119834423,
				["Volume"] = 0.18,
				["Speed"] = 0.98,
				["Pool"] = 6
			}
		}
	}
	GameData.Shared["Dice"] = {
		["Rank"] = {}
	}
	GameData.Shared["EventFollowUp"] = {}
	GameData.Shared["EventFollowUp"].Locals = {
		["v_u_6"] = {
			["ReservedAttribute"] = "TakeoverFollowUpReserved",
			["Marker"] = "follow:"
		}
	}
	GameData.Shared["Format"] = {}
	GameData.Shared["Format"].Locals = {
		["v_u_2"] = {
			"",
			"K",
			"M",
			"B",
			"T",
			"Qa",
			"Qi",
			"Sx",
			"Sp",
			"Oc",
			"No",
			"De",
			"UDe",
			"DDe",
			"TDe",
			"QaDe",
			"QiDe",
			"SxDe",
			"SpDe",
			"OcDe",
			"NoDe",
			"Vg"
		}
	}
	GameData.Shared["GalaxyAura"] = {
		["Mote"] = "rbxassetid://11448304274",
		["Specks"] = "rbxassetid://11133563100"
	}
	GameData.Shared["HatchPlan"] = {
		["Timing"] = {
			["Intro"] = 1.25,
			["WindFirst"] = 0.46,
			["WindLast"] = 0.27,
			["Pop"] = 0.2,
			["GrowPop"] = 0.45,
			["Hold"] = 0.13,
			["MutationBeat"] = 1.35,
			["ChargeBase"] = 0.45,
			["ChargeGrow"] = 0.75,
			["Hush"] = 0.2,
			["HushFrom"] = 0.75,
			["Hatch"] = 0.95,
			["Skip"] = 1.5,
			["TitleAuto"] = 5,
			["CardStagger"] = 0.1,
			["CardsAuto"] = 4,
			["Exit"] = 0.55
		},
		["GrowShare"] = 0.45
	}
	GameData.Shared["HeldPetLabel"] = {
		["AnchorName"] = "HeldPetLabelPoint"
	}
	GameData.Shared["KrampusPath"] = {
		["Kinds"] = {
			"Imp",
			"Thief",
			"Gold",
			"Bomber",
			"Brute"
		},
		["KindIndex"] = {},
		["Modes"] = {
			"Chase",
			"Steal",
			"Flee",
			"Escape"
		},
		["ModeIndex"] = {}
	}
	GameData.Shared["MetricsMath"] = {}
	GameData.Shared["MetricsMath"].Locals = {
		["v_u_2"] = {
			"CustomField01",
			"CustomField02",
			"CustomField03"
		}
	}
	GameData.Shared["Net"] = {
		["Definitions"] = {
			["MidnightPassAction"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 8,
				["args"] = {
					"string",
					"string?",
					"integer?"
				}
			},
			["MidnightPassState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["HerdSnapshot"] = {
				["dir"] = "s2c",
				["args"] = {
					"any",
					"number"
				}
			},
			["HerdSpawn"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["HerdKill"] = {
				["dir"] = "s2c",
				["args"] = {
					"integer",
					"integer?"
				}
			},
			["FieldEnter"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {}
			},
			["ZonePick"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"number"
				}
			},
			["FieldLeave"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {}
			},
			["FieldState"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["Strike"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 4,
				["args"] = {
					"integer"
				}
			},
			["StrikeResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["LuckyArm"] = {
				["dir"] = "c2s",
				["rate"] = 3,
				["burst"] = 4,
				["args"] = {
					"boolean"
				}
			},
			["LuckyShow"] = {
				["dir"] = "s2c",
				["args"] = {
					"integer",
					"integer",
					"string?"
				}
			},
			["SecretSlam"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 2,
				["args"] = {}
			},
			["SecretShow"] = {
				["dir"] = "s2c",
				["args"] = {
					"integer",
					"Vector3"
				}
			},
			["FieldHome"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {}
			},
			["SwordAction"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"string",
					"integer"
				}
			},
			["SwordResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"integer?"
				}
			},
			["TrainResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"number",
					"number"
				}
			},
			["TrainAction"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"string",
					"integer?"
				}
			},
			["TrainState"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["FarmUpgrade"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"integer?"
				}
			},
			["FarmState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["EggEvent"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["PlaceEgg"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 4,
				["args"] = {
					"string",
					"Vector3"
				}
			},
			["PenState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["PenAction"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"string",
					"string?"
				}
			},
			["ShopBuy"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"string",
					"string",
					"string"
				}
			},
			["ShopEquip"] = {
				["dir"] = "c2s",
				["rate"] = 6,
				["burst"] = 8,
				["args"] = {
					"string",
					"string"
				}
			},
			["ShopResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"string",
					"string"
				}
			},
			["LimitedResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["OfflineState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["OfflineAction"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"string"
				}
			},
			["IndexState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["IndexAction"] = {
				["dir"] = "c2s",
				["rate"] = 6,
				["burst"] = 10,
				["args"] = {
					"string",
					"string?"
				}
			},
			["TutorialStep"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"integer"
				}
			},
			["ClientLoaded"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 2,
				["args"] = {}
			},
			["AnimalNeed"] = {
				["dir"] = "c2s",
				["rate"] = 6,
				["burst"] = 12,
				["args"] = {
					"any"
				}
			},
			["Notify"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"string",
					"any?"
				}
			},
			["NotifyAsk"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["NotifyReport"] = {
				["dir"] = "c2s",
				["rate"] = 0.2,
				["burst"] = 3,
				["args"] = {
					"string"
				}
			},
			["Effect"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["PackBuy"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"string",
					"string?"
				}
			},
			["PlusAction"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 4,
				["args"] = {
					"string"
				}
			},
			["PackResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"string",
					"number?"
				}
			},
			["PremiumResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["PremiumAction"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"string",
					"integer",
					"integer?",
					"number?"
				}
			},
			["CodeRedeem"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 3,
				["args"] = {
					"string"
				}
			},
			["CodeResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"string"
				}
			},
			["GiftClaim"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 3,
				["args"] = {}
			},
			["GiftResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"string"
				}
			},
			["GiftFavorited"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 3,
				["args"] = {}
			},
			["GiftStatus"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 4,
				["args"] = {}
			},
			["GiftState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["SettingSet"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 10,
				["args"] = {
					"string",
					"number"
				}
			},
			["LiveEvent"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["AfkRejoin"] = {
				["dir"] = "c2s",
				["rate"] = 0.2,
				["burst"] = 1,
				["args"] = {
					"string?"
				}
			},
			["AfkIdle"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 4,
				["args"] = {
					"boolean"
				}
			},
			["CatchAnnounce"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["SpawnAnnounce"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["SellList"] = {
				["dir"] = "c2s",
				["rate"] = 3,
				["burst"] = 4,
				["args"] = {}
			},
			["SellData"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["SellItems"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"any"
				}
			},
			["PenSwap"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"string",
					"Vector3"
				}
			},
			["QuestAction"] = {
				["dir"] = "c2s",
				["rate"] = 3,
				["burst"] = 5,
				["args"] = {
					"string",
					"integer?"
				}
			},
			["QuestState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["QuestResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["Metric"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 8,
				["args"] = {
					"string",
					"string?"
				}
			},
			["EventClaim"] = {
				["dir"] = "c2s",
				["rate"] = 0.5,
				["burst"] = 2,
				["args"] = {
					"string"
				}
			},
			["EventResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"string?"
				}
			},
			["EventCardShown"] = {
				["dir"] = "c2s",
				["rate"] = 0.1,
				["burst"] = 2,
				["args"] = {
					"string"
				}
			},
			["GiftBuy"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 3,
				["args"] = {
					"integer",
					"string"
				}
			},
			["GiftEvent"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any"
				}
			},
			["AdminFeed"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["WinterCine"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["AdventStatus"] = {
				["dir"] = "c2s",
				["rate"] = 1,
				["burst"] = 4,
				["args"] = {}
			},
			["AdventOpen"] = {
				["dir"] = "c2s",
				["rate"] = 2,
				["burst"] = 3,
				["args"] = {
					"integer"
				}
			},
			["AdventState"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["AdventResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["AdventGrand"] = {
				["dir"] = "s2c",
				["args"] = {
					"string"
				}
			},
			["ImpStrike"] = {
				["dir"] = "c2s",
				["rate"] = 4,
				["burst"] = 6,
				["args"] = {
					"integer"
				}
			},
			["ImpResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["ForgeAction"] = {
				["dir"] = "c2s",
				["rate"] = 3,
				["burst"] = 5,
				["args"] = {
					"string",
					"string?",
					"integer?"
				}
			},
			["ForgeResult"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["KrampusOpening"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["KrampusSpawn"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			},
			["KrampusKill"] = {
				["dir"] = "s2c",
				["args"] = {
					"integer",
					"integer?",
					"string?"
				}
			},
			["KrampusState"] = {
				["dir"] = "s2c",
				["args"] = {
					"string",
					"any?"
				}
			},
			["KrampusHit"] = {
				["dir"] = "c2s",
				["rate"] = 14,
				["burst"] = 16,
				["args"] = {
					"integer"
				}
			},
			["KrampusBoss"] = {
				["dir"] = "c2s",
				["rate"] = 6,
				["burst"] = 8,
				["args"] = {
					"string"
				}
			},
			["KrampusMash"] = {
				["dir"] = "c2s",
				["rate"] = 10,
				["burst"] = 12,
				["args"] = {}
			},
			["KrampusReward"] = {
				["dir"] = "s2c",
				["args"] = {
					"any"
				}
			}
		},
		["Violations"] = {}
	}
	GameData.Shared["PenArea"] = {
		["FloorTag"] = "EggArea"
	}
	GameData.Shared["QuestMath"] = {
		["ResetHour"] = 8,
		["StandardOffset"] = 5,
		["DaylightOffset"] = 4,
		["Day"] = 86400
	}
	GameData.Shared["RemoteConfig"] = {
		["Ready"] = false,
		["Source"] = "defaults"
	}
	GameData.Shared["RemoteConfig"].Locals = {
		["v_u_47"] = {
			["Luck"] = true,
			["Cash"] = true,
			["Range"] = true
		},
		["v_u_48"] = {
			["5"] = 5,
			["10"] = 10,
			["20"] = 20,
			["30"] = 30
		},
		["v_u_49"] = {
			"Diamond",
			"Gold",
			"Ruby",
			"Emerald",
			"Rainbow"
		},
		["v_u_50"] = {
			["Silver"] = "Diamond"
		},
		["v_u_161"] = {
			["WeatherBoosts"] = {},
			["SizeOddsMult"] = {},
			["MutationOddsMult"] = {},
			["AnnounceOdds"] = {},
			["SlotOdds"] = {},
			["TrainingShot"] = {},
			["OfflineMinutes"] = {},
			["StrikeTier"] = {},
			["LuckyOdds"] = {},
			["ShopHidden"] = {}
		},
		["v_u_162"] = {
			{
				"Weather_Duration",
				"Weather_Every"
			},
			{
				"Aim_FovMin",
				"Aim_FovMax"
			},
			{
				"Spawn_GapMin",
				"Spawn_GapMax",
				"eq"
			},
			{
				"Leap_MinHop",
				"Leap_FirstHop",
				"eq"
			},
			{
				"Leap_MinHop",
				"Leap_LastHop",
				"eq"
			}
		}
	}
	GameData.Shared["RemoteConfigKeys"] = {
		{
			["Key"] = "Weather_Enabled",
			["Type"] = "boolean",
			["Scope"] = "shared",
			["Default"] = true,
			["Module"] = "EventConfig",
			["Desc"] = "Kill switch for the Christmas Snow weather (schedule, HUD timer, gold bonus).",
			["Path"] = {
				"Events",
				"Weather",
				"Enabled"
			}
		},
		{
			["Key"] = "Weather_Every",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 1800,
			["Min"] = 600,
			["Max"] = 86400,
			["Module"] = "EventConfig",
			["Int"] = true,
			["Desc"] = "Seconds between two weather starts.",
			["Path"] = {
				"Events",
				"Weather",
				"Every"
			}
		},
		{
			["Key"] = "Weather_Duration",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 310,
			["Min"] = 30,
			["Max"] = 3600,
			["Module"] = "EventConfig",
			["Int"] = true,
			["Desc"] = "Seconds the weather lasts. Must stay below Weather_Every.",
			["Path"] = {
				"Events",
				"Weather",
				"Duration"
			}
		},
		{
			["Key"] = "Weather_Offset",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0,
			["Min"] = 0,
			["Max"] = 86399,
			["Module"] = "EventConfig",
			["Int"] = true,
			["Desc"] = "Offset of the weather grid in seconds (UTC epoch based).",
			["Path"] = {
				"Events",
				"Weather",
				"Offset"
			}
		},
		{
			["Key"] = "Weather_GoldChance",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 0.52,
			["Min"] = 0,
			["Max"] = 1,
			["Module"] = "WeatherConfig",
			["Desc"] = "Chance that a catch during Christmas Snow is at least Gold.",
			["Path"] = {
				"Types",
				"ChristmasSnow",
				"Chance"
			}
		},
		{
			["Key"] = "Weather_WinterLights",
			["Type"] = "boolean",
			["Scope"] = "shared",
			["Default"] = true,
			["Module"] = "WeatherConfig",
			["Desc"] = "Christmas Snow night look: moon, night sky, aurora, string lights and warm light along the strip. Off = the old daytime snow look.",
			["Path"] = {
				"Types",
				"ChristmasSnow",
				"Winter"
			}
		},
		{
			["Key"] = "Weather_Boosts",
			["Type"] = "json",
			["Scope"] = "shared",
			["Apply"] = "WeatherBoosts",
			["Check"] = "WeatherBoosts",
			["Desc"] = "Extra boosts while the weather is live, e.g. {\"Luck\":2,\"Cash\":2}. Kinds Luck, Cash, Range; 1 to 10.",
			["Default"] = {}
		},
		{
			["Key"] = "Film_PlainTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 9,
			["Min"] = 3,
			["Max"] = 30,
			["Module"] = "FieldConfig",
			["Desc"] = "Base film length in seconds used for the server minimum before Home (x0.8).",
			["Path"] = {
				"Film",
				"PlainTime"
			}
		},
		{
			["Key"] = "Film_StepTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 2,
			["Min"] = 0.5,
			["Max"] = 6,
			["Module"] = "FieldConfig",
			["Desc"] = "Film seconds added per size step.",
			["Path"] = {
				"Film",
				"StepTime"
			}
		},
		{
			["Key"] = "Film_MutationTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 1.5,
			["Min"] = 0,
			["Max"] = 6,
			["Module"] = "FieldConfig",
			["Desc"] = "Film seconds added for a mutation.",
			["Path"] = {
				"Film",
				"MutationTime"
			}
		},
		{
			["Key"] = "Film_MaxTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 26,
			["Min"] = 8,
			["Max"] = 60,
			["Module"] = "FieldConfig",
			["Desc"] = "Cap for the film length formula.",
			["Path"] = {
				"Film",
				"MaxTime"
			}
		},
		{
			["Key"] = "Film_LeapTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0.55,
			["Min"] = 0.3,
			["Max"] = 1.5,
			["Module"] = "FieldConfig",
			["Desc"] = "Minimum dash (strike leap) duration in seconds.",
			["Path"] = {
				"Film",
				"LeapTime"
			}
		},
		{
			["Key"] = "Film_RevealWind",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.5,
			["Min"] = 0.2,
			["Max"] = 2,
			["Module"] = "FieldConfig",
			["Desc"] = "Reveal: wind-up seconds of the first size step.",
			["Path"] = {
				"Film",
				"RevealWind"
			}
		},
		{
			["Key"] = "Film_RevealWindGrow",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.35,
			["Min"] = 0,
			["Max"] = 2,
			["Module"] = "FieldConfig",
			["Desc"] = "Reveal: extra wind-up seconds added up to the last size step.",
			["Path"] = {
				"Film",
				"RevealWindGrow"
			}
		},
		{
			["Key"] = "Film_TeaseTime",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.45,
			["Min"] = 0.1,
			["Max"] = 2,
			["Module"] = "FieldConfig",
			["Desc"] = "Reveal: near-miss tease seconds at the first step.",
			["Path"] = {
				"Film",
				"TeaseTime"
			}
		},
		{
			["Key"] = "Film_TeaseGrow",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.5,
			["Min"] = 0,
			["Max"] = 2,
			["Module"] = "FieldConfig",
			["Desc"] = "Reveal: extra near-miss tease seconds up to the last step.",
			["Path"] = {
				"Film",
				"TeaseGrow"
			}
		},
		{
			["Key"] = "Film_TeaseWinChance",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.5,
			["Min"] = 0,
			["Max"] = 1,
			["Module"] = "FieldConfig",
			["Desc"] = "Reveal: chance that one real size step gets the ??? tease first and then makes it, so ??? does not always mean a miss.",
			["Path"] = {
				"Film",
				"TeaseWinChance"
			}
		},
		{
			["Key"] = "Leap_MaxTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 3.4,
			["Min"] = 1,
			["Max"] = 6,
			["Module"] = "FieldConfig",
			["Desc"] = "Perch leap: maximum total hop time.",
			["Path"] = {
				"Leap",
				"MaxTime"
			}
		},
		{
			["Key"] = "Leap_DrawTime",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 1.15,
			["Min"] = 0.2,
			["Max"] = 2,
			["Module"] = "FieldConfig",
			["Desc"] = "Perch leap: sword draw shot before the hops.",
			["Path"] = {
				"Leap",
				"DrawTime"
			}
		},
		{
			["Key"] = "Leap_MinHop",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0.13,
			["Min"] = 0.08,
			["Max"] = 0.5,
			["Module"] = "FieldConfig",
			["Desc"] = "Perch leap: shortest hop duration.",
			["Path"] = {
				"Leap",
				"MinHop"
			}
		},
		{
			["Key"] = "Leap_FirstHop",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0.8,
			["Min"] = 0.15,
			["Max"] = 1.5,
			["Module"] = "FieldConfig",
			["Desc"] = "Perch leap: first hop duration.",
			["Path"] = {
				"Leap",
				"FirstHop"
			}
		},
		{
			["Key"] = "Leap_LastHop",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0.45,
			["Min"] = 0.15,
			["Max"] = 1.5,
			["Module"] = "FieldConfig",
			["Desc"] = "Perch leap: final hop duration.",
			["Path"] = {
				"Leap",
				"LastHop"
			}
		},
		{
			["Key"] = "Leap_Hang",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.26,
			["Min"] = 0,
			["Max"] = 1,
			["Module"] = "FieldConfig",
			["Desc"] = "Perch leap: hang time at the apex of the final hop.",
			["Path"] = {
				"Leap",
				"Hang"
			}
		},
		{
			["Key"] = "Leap_HeroFov",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 60,
			["Min"] = 30,
			["Max"] = 100,
			["Module"] = "FieldConfig",
			["Desc"] = "Camera: FOV of the sword draw hero shot.",
			["Path"] = {
				"Leap",
				"HeroFov"
			}
		},
		{
			["Key"] = "Aim_FovMax",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 70,
			["Min"] = 40,
			["Max"] = 110,
			["Module"] = "FieldConfig",
			["Desc"] = "Camera: widest aim FOV.",
			["Path"] = {
				"Aim",
				"FovMax"
			}
		},
		{
			["Key"] = "Aim_FovMin",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 25,
			["Min"] = 10,
			["Max"] = 60,
			["Module"] = "FieldConfig",
			["Desc"] = "Camera: tightest aim zoom FOV. Must stay below Aim_FovMax.",
			["Path"] = {
				"Aim",
				"FovMin"
			}
		},
		{
			["Key"] = "Aim_Mouse",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.224,
			["Min"] = 0.05,
			["Max"] = 1,
			["Module"] = "FieldConfig",
			["Desc"] = "Camera: mouse aim sensitivity.",
			["Path"] = {
				"Aim",
				"Mouse"
			}
		},
		{
			["Key"] = "Aim_Touch",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.306,
			["Min"] = 0.05,
			["Max"] = 1.5,
			["Module"] = "FieldConfig",
			["Desc"] = "Camera: touch aim sensitivity.",
			["Path"] = {
				"Aim",
				"Touch"
			}
		},
		{
			["Key"] = "Strike_MinPerch",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 0.6,
			["Min"] = 0.2,
			["Max"] = 3,
			["Module"] = "FieldConfig",
			["Desc"] = "Anti-cheat: minimum seconds on the perch before a strike.",
			["Path"] = {
				"Strike",
				"MinPerch"
			}
		},
		{
			["Key"] = "Strike_RevealTimeout",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 60,
			["Min"] = 20,
			["Max"] = 180,
			["Module"] = "FieldConfig",
			["Desc"] = "Seconds after which a stuck reveal sends the player home.",
			["Path"] = {
				"Strike",
				"RevealTimeout"
			}
		},
		{
			["Key"] = "Strike_MaxPerMinute",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 8,
			["Min"] = 2,
			["Max"] = 30,
			["Module"] = "FieldConfig",
			["Int"] = true,
			["Desc"] = "Anti-cheat: strikes allowed per player per minute.",
			["Path"] = {
				"Strike",
				"MaxPerMinute"
			}
		},
		{
			["Key"] = "Luck_GlobalMult",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 1,
			["Min"] = 0.1,
			["Max"] = 100,
			["Module"] = "FieldConfig",
			["Desc"] = "Server-wide luck multiplier on every strike (stacks with boosts).",
			["Path"] = {
				"Strike",
				"LuckMult"
			}
		},
		{
			["Key"] = "Strike_TierLuck",
			["Type"] = "json",
			["Scope"] = "client",
			["Apply"] = "StrikeTier",
			["Check"] = "StrikeTier",
			["Desc"] = "Luck needed for attack tiers 2-6 (strike film choreography). Ascending.",
			["Default"] = {
				["T2"] = 4,
				["T3"] = 20,
				["T4"] = 150,
				["T5"] = 2000,
				["T6"] = 250000
			}
		},
		{
			["Key"] = "Strike_TierTop",
			["Type"] = "number",
			["Scope"] = "client",
			["Default"] = 0.8,
			["Min"] = 0.3,
			["Max"] = 1,
			["Module"] = "StrikeTier",
			["Desc"] = "Dice roll quality that adds +1 attack tier.",
			["Path"] = {
				"Top"
			}
		},
		{
			["Key"] = "Dice_Power",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0.2,
			["Min"] = 0.05,
			["Max"] = 1,
			["Module"] = "DiceConfig",
			["Desc"] = "Dice luck exponent (luck = product of faces ^ power).",
			["Path"] = {
				"Power"
			}
		},
		{
			["Key"] = "Luck_SizePower",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 0.305,
			["Min"] = 0.05,
			["Max"] = 1,
			["Module"] = "SizeConfig",
			["Desc"] = "Luck exponent for size rolls.",
			["Path"] = {
				"Power"
			}
		},
		{
			["Key"] = "Luck_MutationPower",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 0.072,
			["Min"] = 0.01,
			["Max"] = 0.5,
			["Module"] = "SizeConfig",
			["Desc"] = "Luck exponent for mutation rolls.",
			["Path"] = {
				"MutationPower"
			}
		},
		{
			["Key"] = "Odds_SizeMult",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 1,
			["Apply"] = "SizeOddsMult",
			["Min"] = 0.1,
			["Max"] = 10,
			["Desc"] = "Multiplies all size odds (2 = sizes twice as rare). Also changes the shown odds."
		},
		{
			["Key"] = "Odds_MutationMult",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 1,
			["Apply"] = "MutationOddsMult",
			["Min"] = 0.1,
			["Max"] = 10,
			["Desc"] = "Multiplies the odds of all five mutations (Diamond, Gold, Ruby, Emerald, Rainbow; 2 = mutations twice as rare). Also changes the shown odds."
		},
		{
			["Key"] = "Announce_MinOdds",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 24500,
			["Apply"] = "AnnounceOdds",
			["Min"] = 100,
			["Max"] = 1000000000000,
			["Desc"] = "Catches at or above these odds are announced server-wide."
		},
		{
			["Key"] = "Popup_MinOdds",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 980,
			["Min"] = 10,
			["Max"] = 1000000000000,
			["Module"] = "SizeConfig",
			["Desc"] = "Catches at or above these odds get the big catch popup.",
			["Path"] = {
				"PopupOdds"
			}
		},
		{
			["Key"] = "Spawn_SlotOdds",
			["Type"] = "json",
			["Scope"] = "shared",
			["Apply"] = "SlotOdds",
			["Check"] = "SlotOdds",
			["Desc"] = "Spawn weights of the 6 common slots per stage. Also changes the shown odds.",
			["Default"] = {
				["S1"] = 31.5,
				["S2"] = 20.5,
				["S3"] = 17.5,
				["S4"] = 13,
				["S5"] = 7.5,
				["S6"] = 5.5
			}
		},
		{
			["Key"] = "Spawn_GapMin",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 3.06,
			["Min"] = 0.5,
			["Max"] = 30,
			["Module"] = "FieldConfig",
			["Desc"] = "Seconds between spawns per lane, lower bound.",
			["Path"] = {
				"Herd",
				"SpawnGap",
				1
			}
		},
		{
			["Key"] = "Spawn_GapMax",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 5.1,
			["Min"] = 0.5,
			["Max"] = 60,
			["Module"] = "FieldConfig",
			["Desc"] = "Seconds between spawns per lane, upper bound. Must be >= Spawn_GapMin.",
			["Path"] = {
				"Herd",
				"SpawnGap",
				2
			}
		},
		{
			["Key"] = "Spawn_MaxPerLane",
			["Type"] = "number",
			["Scope"] = "server",
			["Default"] = 4,
			["Min"] = 1,
			["Max"] = 10,
			["Module"] = "FieldConfig",
			["Int"] = true,
			["Desc"] = "Maximum animals per lane.",
			["Path"] = {
				"Herd",
				"MaxPerLane"
			}
		},
		{
			["Key"] = "Training_ShotSeconds",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 0.5,
			["Apply"] = "TrainingShot",
			["Min"] = 0.2,
			["Max"] = 2,
			["Desc"] = "Training tick: seconds per training hit (also the bounty Train goal)."
		},
		{
			["Key"] = "Training_GainMult",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 1,
			["Min"] = 0.1,
			["Max"] = 100,
			["Module"] = "TrainingConfig",
			["Desc"] = "Multiplies the Range points of every training hit.",
			["Path"] = {
				"GainMult"
			}
		},
		{
			["Key"] = "Training_BoostSpeed",
			["Type"] = "number",
			["Scope"] = "shared",
			["Default"] = 2.04,
			["Min"] = 1,
			["Max"] = 5,
			["Module"] = "TrainingConfig",
			["Desc"] = "Training bubble boost: hit speed multiplier.",
			["Path"] = {
				"Boost",
				"Speed"
			}
		}
	}
	GameData.Shared["RemoteConfigKeys"].Locals = {
		["v2"] = {
			["Sizes"] = {
				["5"] = 10,
				["10"] = 45,
				["20"] = 30,
				["30"] = 15
			},
			["Mutations"] = {
				["Gold"] = 25,
				["Ruby"] = 20,
				["Emerald"] = 15,
				["Rainbow"] = 40
			}
		}
	}
	GameData.Shared["Signal"] = {
		["__index"] = {}
	}
	GameData.Shared["WeatherPreview"] = {
		["QAStages"] = "QANightStages"
	}


	GameData.Attributes = {
		Money = "Money", Range = "Range", Sword = "Sword", OwnedSwords = "OwnedSwords", FieldMode = "FieldMode",
		FieldStage = "FieldStage", Training = "Training", TrainLevel = "TrainLevel", TrainBoostUntil = "TrainBoostUntil",
		DataLoaded = "DataLoaded", FarmLevel = "FarmLevel", PenMax = "PenMax", OfflineClaim = "OfflineClaim",
		Plot = "Plot", ZoneEdge = "ZoneEdge", PendingSwordPurchase = "PendingSwordPurchase",
		PendingDummyPurchase = "PendingDummyPurchase", IncomePerSecond = "IncomePerSecond"
	}
	GameData.Tags = {LeapZone = "LeapZone", SwordShopPad = "SwordShopPad"}
	GameData.Paths = {
		Net = {"Net"}, Stations = {"TrainStations"}, Plots = {"Lobby", "Plots"}
	}
	GameData.RarityOrder = {}
	do
		local field = GameData.Config.FieldConfig
		for index, name in ipairs(field and field.TierOrder or {}) do
			GameData.RarityOrder[index] = name
		end
	end
	GameData.Stages = {}
	do
		local field = GameData.Config.FieldConfig
		local count = field and field.MaxStages or 18
		for stage = 1, math.min(count, 18) do
			local start = (field and field.StartZ or 28) + (stage - 1) * (field and field.StageLength or 98)
			GameData.Stages[stage] = {Index = stage, StartZ = start, EndZ = start + (field and field.StageLength or 98)}
		end
	end
	GameData.Animations = {
		FilmSkip = {Gui = "FilmSkip", Rate = GameData.Config.FilmSkipConfig and GameData.Config.FilmSkipConfig.Rate or 24, ServerMin = GameData.Config.FilmSkipConfig and GameData.Config.FilmSkipConfig.ServerMin or 3}
	}
	GameData.Inferred = {
		StrikeMaxPerMinute = 8,
		PlaceEggServerRange = 45,
		SellBatchMax = 200,
		FarmUpgradeNeedsProximity = false,
		SwordShopRadius = 20
	}

	local function ladderRows()
		local rows = {}
		local locals = GameData.Config.FieldConfig and GameData.Config.FieldConfig.Locals
		if locals and locals.v_u_6 then
			for _, row in ipairs(locals.v_u_6) do
				table.insert(rows, row)
			end
		end
		return rows
	end

	local Formulas = {}

	function Formulas.reachEdge(range)
		local rows = ladderRows()
		local value = math.max(0, tonumber(range) or 0)
		if #rows == 0 then
			return 126
		end
		if value <= rows[1][1] then
			return rows[1][2]
		end
		for index = 2, #rows do
			local previous = rows[index - 1]
			local current = rows[index]
			if value <= current[1] then
				local alpha = (value - previous[1]) / (current[1] - previous[1])
				return previous[2] + (current[2] - previous[2]) * alpha
			end
		end
		return rows[#rows][2]
	end

	function Formulas.nextRung(range)
		local value = math.max(0, tonumber(range) or 0)
		for _, row in ipairs(ladderRows()) do
			if value < row[1] then
				return row[1], row[2]
			end
		end
		return nil, nil
	end

	function Formulas.stageAt(z)
		local field = GameData.Config.FieldConfig
		if z < field.StartZ then
			return 0
		end
		return math.clamp(math.floor((z - field.StartZ) / field.StageLength) + 1, 1, 18)
	end

	function Formulas.laneZ(stage, lane)
		local field = GameData.Config.FieldConfig
		local start = field.StartZ + (stage - 1) * field.StageLength
		return start + field.StageLength / 2 + (field.LaneOffsets[lane] or 0)
	end

	function Formulas.tier(stage, slot)
		local field = GameData.Config.FieldConfig
		if not slot then
			return "Mystery"
		end
		local row = field.SlotTiers[math.clamp(stage, 1, #field.SlotTiers)]
		return row[math.clamp(slot, 1, 8)]
	end

	function Formulas.pathTotal()
		local field = GameData.Config.FieldConfig
		return 2 * field.LeftX + 2 * field.CaveDepth
	end

	function Formulas.walkerPosition(pack, now)
		local field = GameData.Config.FieldConfig
		local total = Formulas.pathTotal()
		local distance = pack.Speed * math.max(0, now - pack.T0)
		if distance >= total then
			return nil
		end
		local frac = math.clamp((distance - field.CaveDepth) / (2 * field.LeftX), 0, 1)
		local z = Formulas.laneZ(pack.Stage, pack.Lane) + math.sin(frac * math.pi) * pack.Amp * math.sin(frac * pack.Waves * 2 * math.pi + pack.Phase)
		local x = field.CenterX + (field.LeftX + field.CaveDepth) * pack.Dir * (1 - distance * 2 / total)
		return Vector3.new(x, pack.Stage - 20, z), distance
	end

	function Formulas.inOpen(pack, now, fraction)
		local field = GameData.Config.FieldConfig
		local total = Formulas.pathTotal()
		local distance = pack.Speed * math.max(0, now - pack.T0)
		local f = fraction or field.Strike.OpenFraction
		return distance > field.CaveDepth * f and distance < total - field.CaveDepth * f
	end

	function Formulas.trainPrice(level)
		local rows = GameData.Config.TrainingConfig.Locals.v_u_4
		local row = rows and rows[level]
		return row and row.Price or nil
	end

	function Formulas.trainPoints(level)
		local rows = GameData.Config.TrainingConfig.Locals.v_u_4
		local row = rows and rows[level]
		return row and row.Points or nil
	end

	function Formulas.swordCost(id)
		local rows = GameData.Config.SwordConfig.Locals.v_u_5
		local row = rows and rows[id]
		return row and row[3] or nil
	end

	function Formulas.swordName(id)
		local rows = GameData.Config.SwordConfig.Locals.v_u_5
		local row = rows and rows[id]
		return row and row[1] or "Unknown"
	end

	function Formulas.farmPrice(level)
		local farm = GameData.Config.EggConfig and GameData.Config.EggConfig.Farm
		return farm and farm.Prices and farm.Prices[level] or nil
	end

	local rarityIndex = {}
	for index, name in ipairs(GameData.RarityOrder) do
		rarityIndex[name] = index
	end

	local RemoteSchema = {}
	do
		local definitions = GameData.Shared.Net and GameData.Shared.Net.Definitions or {}
		local verifiedList = {
			FieldEnter = "verified", FieldLeave = "verified", FieldHome = "verified", Strike = "verified",
			TrainAction = "verified", PenAction = "verified", SellList = "verified", SellItems = "verified",
			SwordAction = "verified", FarmUpgrade = "verified", QuestAction = "partially verified",
			OfflineAction = "partially verified", MidnightPassAction = "partially verified",
			IndexAction = "unverified", AnimalNeed = "verified", Metric = "verified", PlaceEgg = "partially verified"
		}
		local autoList = {
			FieldEnter = true, FieldLeave = true, Strike = true, TrainAction = true, PenAction = true, SellList = true,
			SellItems = true, SwordAction = true, FarmUpgrade = true, QuestAction = true, OfflineAction = true
		}
		for name, def in pairs(definitions) do
			local rate = def.rate or 2
			RemoteSchema[name] = {
				path = "ReplicatedStorage.Net." .. name,
				kind = "RemoteEvent",
				dir = def.dir,
				params = def.args,
				minInterval = def.dir == "c2s" and math.max(0.25, 1 / rate) or 0,
				status = verifiedList[name] or "found in files, not in spy log",
				automated = autoList[name] == true
			}
		end
	end
	RemoteSchema.Strike.minInterval = 0.5
	RemoteSchema.FieldEnter.minInterval = 1.6
	RemoteSchema.FieldLeave.minInterval = 1.6
	RemoteSchema.TrainAction.minInterval = 0.3
	RemoteSchema.PenAction.minInterval = 1
	RemoteSchema.SellList.minInterval = 1
	RemoteSchema.SellItems.minInterval = 1
	RemoteSchema.SwordAction.minInterval = 1
	RemoteSchema.FarmUpgrade.minInterval = 1
	RemoteSchema.QuestAction.minInterval = 1
	RemoteSchema.OfflineAction.minInterval = 2.2

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function notify(title, content, duration)
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = duration or 3})
		end)
	end

	local notified = {}
	local function notifyOnce(key, title, content)
		if notified[key] then
			return
		end
		notified[key] = true
		notify(title, content, 4)
	end

	local function setParagraph(paragraph, text)
		if type(paragraph) ~= "table" or type(paragraph.SetContent) ~= "function" then
			return
		end
		pcall(paragraph.SetContent, paragraph, text)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local mine = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == mine and not unloaded do
				pcall(fn)
				local okInterval, interval = pcall(intervalFn)
				interval = okInterval and tonumber(interval) or 0.5
				task.wait(math.max(0.05, interval))
			end
		end)
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil, nil, nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			return character, humanoid, root
		end
		return nil, nil, nil
	end

	local netFolder = nil
	local remoteCache = {}
	local function getRemote(name)
		local cached = remoteCache[name]
		if cached and cached.Parent then
			return cached
		end
		netFolder = netFolder or ReplicatedStorage:FindFirstChild("Net")
		local remote = netFolder and netFolder:FindFirstChild(name)
		if remote then
			remoteCache[name] = remote
		end
		return remote
	end

	local gateLast = {}
	local RemoteGate = {}

	function RemoteGate.ready(name)
		local schema = RemoteSchema[name]
		local interval = schema and schema.minInterval or 0.5
		return os.clock() - (gateLast[name] or 0) >= interval
	end

	local function fire(remote, ...)
		if typeof(remote) == "string" then
			remote = getRemote(remote)
		end
		if not remote then
			return false, "missing remote"
		end
		local packed = table.pack(...)
		local ok, result = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(packed, 1, packed.n))
			end
			remote:FireServer(table.unpack(packed, 1, packed.n))
			return true
		end)
		return ok, result
	end

	function RemoteGate.send(name, ...)
		if not RemoteGate.ready(name) then
			return false, "rate"
		end
		gateLast[name] = os.clock()
		local remote = getRemote(name)
		if not remote then
			notifyOnce("missing_" .. name, "Remote Missing", name .. " was not found")
			return false, "missing"
		end
		return fire(remote, ...)
	end

	function RemoteGate.wait(name)
		local schema = RemoteSchema[name]
		local interval = schema and schema.minInterval or 0.5
		local remaining = interval - (os.clock() - (gateLast[name] or 0))
		if remaining > 0 then
			task.wait(remaining)
		end
	end

	local function getAttr(name)
		return LocalPlayer:GetAttribute(name)
	end

	local function money()
		return tonumber(getAttr("Money")) or 0
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value or value == math.huge or value == -math.huge then
			return tostring(value)
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local text
		if value == math.floor(value) then
			text = string.format("%d", value)
		else
			text = string.format("%.2f", value)
		end
		local sign, whole, rest = string.match(text, "^(-?)(%d+)(.*)$")
		if not whole then
			return text
		end
		local grouped = string.reverse((string.gsub(string.reverse(whole), "(%d%d%d)", "%1,")))
		if string.sub(grouped, 1, 1) == "," then
			grouped = string.sub(grouped, 2)
		end
		return sign .. grouped .. rest
	end

	local function singleOption(option)
		if type(option) ~= "table" then
			return option
		end
		if option[1] ~= nil then
			return option[1]
		end
		for key, selected in pairs(option) do
			if selected == true then
				return key
			end
		end
		return nil
	end

	local function pick(option, allowed, fallback)
		local value = singleOption(option)
		if type(value) == "string" and table.find(allowed, value) then
			return value
		end
		return fallback
	end

	local function effective(name)
		return FarmState[name] == true or (FarmState.AutoProgress == true and name ~= "AutoSell" and name ~= "AntiAfk" and name ~= "SkipFilms")
	end

	local Herd = {}
	local Pending = {}
	local Status = {
		Field = "Idle", Train = "Idle", Strike = "Idle", Job = "Idle", Movement = "Idle", Sword = "Idle",
		LastStrike = "None", LeaveAt = nil, Bubble = nil, LastError = "None", Queue = 0
	}
	local Bubbles = {}
	local QuestSnapshot = nil
	local SellSnapshot = nil
	local PenSnapshot = nil
	local statsDirty = true
	local lastStrikeAt = 0
	local strikeStamps = {}

	local function serverNow()
		return Workspace:GetServerTimeNow()
	end

	local function unpackPack(pack)
		if type(pack) ~= "table" or type(pack[1]) ~= "number" or type(pack[2]) ~= "string" then
			return nil
		end
		return {
			Id = pack[1], Animal = pack[2], Stage = tonumber(pack[3]) or 1, Lane = tonumber(pack[4]) or 1,
			T0 = tonumber(pack[5]) or 0, Speed = math.max(tonumber(pack[6]) or 6, 0.1), Amp = tonumber(pack[7]) or 0,
			Waves = tonumber(pack[8]) or 1, Phase = tonumber(pack[9]) or 0, Hop = tonumber(pack[10]) or 0,
			Dir = tonumber(pack[11]) or 1, Height = tonumber(pack[12]) or 6, Slot = tonumber(pack[13]) or 1
		}
	end

	local function addWalker(pack)
		local walker = unpackPack(pack)
		if walker and not Herd[walker.Id] then
			Herd[walker.Id] = walker
		end
	end

	local function listen(name, fn)
		local remote = getRemote(name)
		if remote and remote:IsA("RemoteEvent") then
			track(remote.OnClientEvent:Connect(function(...)
				pcall(fn, ...)
			end))
			return true
		end
		table.insert(startupNotes, name)
		return false
	end

	listen("HerdSpawn", addWalker)
	listen("HerdSnapshot", function(list)
		if type(list) == "table" then
			for _, pack in ipairs(list) do
				addWalker(pack)
			end
		end
	end)
	listen("HerdKill", function(id)
		Herd[id] = nil
		Pending[id] = nil
	end)
	listen("StrikeResult", function(result)
		if type(result) == "table" then
			Status.LastStrike = result.Ok == true and "Hit" or ("Miss: " .. tostring(result.Why))
		end
		table.clear(Pending)
		statsDirty = true
	end)
	listen("TrainState", function(kind, payload)
		if kind == "Bubble" and type(payload) == "table" and payload.Id ~= nil then
			table.insert(Bubbles, {Id = payload.Id, Expires = os.clock() + (tonumber(payload.Life) or 1.5)})
		elseif kind == "Stop" then
			table.clear(Bubbles)
		end
		statsDirty = true
	end)
	listen("QuestState", function(payload)
		QuestSnapshot = payload
	end)
	listen("SellData", function(payload)
		SellSnapshot = payload
	end)
	listen("PenState", function(payload)
		PenSnapshot = payload
	end)
	listen("FieldState", function(kind)
		Status.Field = tostring(kind)
		statsDirty = true
	end)
	listen("SwordResult", function(kind)
		Status.Sword = tostring(kind)
	end)

	task.spawn(function()
		while not unloaded do
			task.wait(5)
			local now = serverNow()
			for id, walker in pairs(Herd) do
				if now - walker.T0 > Formulas.pathTotal() / walker.Speed + 2 then
					Herd[id] = nil
				end
			end
		end
	end)

	local function ownPlot()
		local plots = resolve(Workspace, "Lobby", "Plots")
		local number = getAttr("Plot")
		if not plots or number == nil then
			return nil
		end
		return plots:FindFirstChild("Plot" .. tostring(math.floor(tonumber(number) or 0)))
	end

	local function plotArea()
		local plot = ownPlot()
		if not plot then
			return nil
		end
		local cf = plot:GetAttribute("Area")
		local size = plot:GetAttribute("AreaSize")
		if typeof(cf) == "CFrame" and typeof(size) == "Vector3" then
			return cf.Position, size
		end
		local ok, pivot = pcall(function()
			return plot:GetPivot().Position
		end)
		if ok then
			return pivot, Vector3.new(10, 0, 10)
		end
		return nil
	end

	local function swordPad()
		for _, part in ipairs(CollectionService:GetTagged("SwordShopPad")) do
			if part:IsA("BasePart") then
				return part
			end
		end
		return nil
	end

	local function leapZone()
		for _, part in ipairs(CollectionService:GetTagged("LeapZone")) do
			if part:IsA("BasePart") then
				return part
			end
		end
		return nil
	end

	local function ownStation()
		local folder = Workspace:FindFirstChild("TrainStations")
		if not folder then
			return nil
		end
		for _, model in ipairs(folder:GetChildren()) do
			local owner = model:GetAttribute("Owner")
			if owner == nil then
				owner = tonumber(model.Name)
			end
			if owner == LocalPlayer.UserId and model:GetAttribute("Echo") ~= true then
				return model
			end
		end
		return nil
	end

	local function stationOrigin(station)
		local origin = station and station:GetAttribute("Origin")
		if typeof(origin) == "CFrame" then
			return origin.Position
		end
		return nil
	end

	local function ownedSwordSet()
		local set = {}
		local raw = getAttr("OwnedSwords")
		if type(raw) == "string" then
			for token in string.gmatch(raw, "%d+") do
				set[tonumber(token)] = true
			end
		end
		return set
	end

	local function nextSword()
		local rows = GameData.Config.SwordConfig.Locals.v_u_5
		local owned = ownedSwordSet()
		local best = nil
		for id = 1, 21 do
			if rows[id] and not owned[id] then
				best = id
				break
			end
		end
		return best
	end

	local function bestAffordableSword()
		local owned = ownedSwordSet()
		local best = nil
		for id = 1, 21 do
			if owned[id] then
				best = id
			end
		end
		return best
	end

	local function currentTrainLevel()
		return tonumber(getAttr("TrainLevel")) or 1
	end

	local function setSelectedTargetPosition(name)
		if name == "Sword Shop" then
			local pad = swordPad()
			return pad and pad.Position
		elseif name == "Leap Zone" then
			local zone = leapZone()
			return zone and zone.Position
		elseif name == "My Training Station" then
			return stationOrigin(ownStation())
		elseif name == "My Pen" then
			local center = plotArea()
			return center
		end
		return nil
	end

	local TeleportTargets = {"Sword Shop", "Leap Zone", "My Training Station", "My Pen"}
	local MovementMethods = {"Click To Move", "Teleport", "Tween"}
	local TargetPriorities = {"Nearest", "Highest Rarity"}
	local SkipMethods = {"Fast Forward Film Clock"}
	local RarityOptions = {}
	for _, name in ipairs(GameData.RarityOrder) do
		if name ~= "Mystery" then
			table.insert(RarityOptions, name)
		end
	end

	local CharacterController = {}

	function CharacterController.alive()
		return getCharacter()
	end

	function CharacterController.walkSpeed()
		local _, humanoid = getCharacter()
		return humanoid and humanoid.WalkSpeed or 16
	end

	local Marker = {part = nil}

	function Marker.show(position)
		if not FarmState.ShowMarker then
			return
		end
		if not Marker.part or not Marker.part.Parent then
			local part = Instance.new("Part")
			part.Name = "HerdDestinationMarker"
			part.Shape = Enum.PartType.Ball
			part.Size = Vector3.new(1.5, 1.5, 1.5)
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(80, 200, 120)
			part.Transparency = 0.35
			part.Parent = Workspace
			Marker.part = part
		end
		Marker.part.Position = position
	end

	function Marker.hide()
		if Marker.part then
			Marker.part:Destroy()
			Marker.part = nil
		end
	end

	onCleanup(Marker.hide)

	local MovementEngine = {token = 0, tween = nil, lastPost = 0}

	function MovementEngine.cancel()
		MovementEngine.token += 1
		if MovementEngine.tween then
			local tween = MovementEngine.tween
			MovementEngine.tween = nil
			pcall(function()
				tween:Cancel()
			end)
		end
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			pcall(function()
				humanoid:MoveTo(root.Position)
			end)
		end
		Marker.hide()
		Status.Movement = "Idle"
	end

	function MovementEngine.postMove()
		local remaining = Config.PostMoveDelay - (os.clock() - MovementEngine.lastPost)
		if remaining > 0 then
			task.wait(remaining)
		end
		MovementEngine.lastPost = os.clock()
	end

	function MovementEngine.moveTo(position, job, arrive, method)
		local _, _, startRoot = getCharacter()
		if not startRoot then
			return false
		end
		method = method or FarmState.MovementMethod
		arrive = arrive or FarmState.ArrivalDistance
		MovementEngine.cancel()
		local token = MovementEngine.token
		Status.Movement = method
		Marker.show(position)
		local function aborted()
			return unloaded or (job and job.cancelled) or token ~= MovementEngine.token
		end
		local function reached()
			local _, _, root = getCharacter()
			return root ~= nil and (root.Position - position).Magnitude <= arrive
		end
		local result = false
		if method == "Teleport" then
			local _, _, root = getCharacter()
			if root then
				local orientation = root.CFrame - root.CFrame.Position
				root.CFrame = CFrame.new(position) * orientation
				root.AssemblyLinearVelocity = Vector3.zero
				result = true
			end
			if result then
				MovementEngine.lastPost = os.clock()
				task.wait(Config.PostMoveDelay)
			end
		elseif method == "Tween" then
			local _, humanoid, root = getCharacter()
			if root then
				local speed = math.max(Config.MinTweenSpeed, (humanoid and humanoid.WalkSpeed or 16) * FarmState.TweenSpeed)
				local distance = (root.Position - position).Magnitude
				local duration = math.max(0.05, distance / speed)
				local orientation = root.CFrame - root.CFrame.Position
				local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position) * orientation})
				MovementEngine.tween = tween
				local finished = false
				local done = tween.Completed:Connect(function(state)
					if state == Enum.PlaybackState.Completed then
						finished = true
					end
				end)
				tween:Play()
				local started = os.clock()
				while not finished and not aborted() and os.clock() - started < duration + 2 do
					task.wait(0.03)
				end
				done:Disconnect()
				if MovementEngine.tween == tween then
					MovementEngine.tween = nil
				end
				if not finished then
					pcall(function()
						tween:Cancel()
					end)
				end
				result = finished and reached()
				if result then
					MovementEngine.lastPost = os.clock()
					task.wait(Config.PostMoveDelay)
				end
			end
		else
			local deadline = os.clock() + FarmState.MoveTimeout
			local waypoints = nil
			if FarmState.UsePathfinding then
				local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
				local okPath = pcall(function()
					path:ComputeAsync(startRoot.Position, position)
				end)
				if okPath and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end
			local waypointIndex = 1
			local lastIssue = 0
			while os.clock() < deadline and not aborted() do
				local _, humanoid, root = getCharacter()
				if not root then
					break
				end
				if reached() then
					result = true
					break
				end
				local goal = position
				if waypoints and waypoints[waypointIndex] then
					goal = waypoints[waypointIndex].Position
					if (root.Position - goal).Magnitude < 4 then
						if waypoints[waypointIndex].Action == Enum.PathWaypointAction.Jump then
							humanoid.Jump = true
						end
						waypointIndex += 1
						lastIssue = 0
					end
				end
				if os.clock() - lastIssue >= 1.5 then
					lastIssue = os.clock()
					humanoid:MoveTo(goal)
				end
				task.wait(0.1)
			end
			result = result or reached()
		end
		if token == MovementEngine.token then
			local _, humanoid, root = getCharacter()
			if humanoid and root and method ~= "Teleport" then
				pcall(function()
					humanoid:MoveTo(root.Position)
				end)
			end
			Marker.hide()
			Status.Movement = "Idle"
		end
		return result
	end

	onCleanup(MovementEngine.cancel)

	local ActionSequencer = {queue = {}, current = nil, origin = nil, restoreOk = true}

	function ActionSequencer.submit(job)
		local key = job.name
		if ActionSequencer.current and ActionSequencer.current.name == key and not ActionSequencer.current.cancelled then
			return false
		end
		for _, queued in ipairs(ActionSequencer.queue) do
			if queued.name == key then
				return false
			end
		end
		job.cancelled = false
		job.timeout = job.timeout or Config.JobTimeout
		table.insert(ActionSequencer.queue, job)
		return true
	end

	function ActionSequencer.remove(name)
		for index = #ActionSequencer.queue, 1, -1 do
			if ActionSequencer.queue[index].name == name then
				table.remove(ActionSequencer.queue, index)
			end
		end
		local current = ActionSequencer.current
		if current and current.name == name then
			current.cancelled = true
			MovementEngine.cancel()
		end
	end

	function ActionSequencer.clear()
		table.clear(ActionSequencer.queue)
		if ActionSequencer.current then
			ActionSequencer.current.cancelled = true
		end
		ActionSequencer.origin = nil
		MovementEngine.cancel()
	end

	function ActionSequencer.pick()
		local best = nil
		for _, job in ipairs(ActionSequencer.queue) do
			if not best or job.priority > best.priority then
				best = job
			end
		end
		if best then
			table.remove(ActionSequencer.queue, table.find(ActionSequencer.queue, best))
		end
		return best
	end

	function ActionSequencer.step()
		Status.Queue = #ActionSequencer.queue
		if ActionSequencer.current then
			return
		end
		local job = ActionSequencer.pick()
		if not job then
			if ActionSequencer.origin then
				local origin = ActionSequencer.origin
				ActionSequencer.origin = nil
				if ActionSequencer.restoreOk then
					local restoreJob = {name = "RestoreOrigin", priority = 1, timeout = FarmState.MoveTimeout + 5, restore = false, run = function(self)
						MovementEngine.moveTo(origin, self)
					end}
					restoreJob.cancelled = false
					ActionSequencer.current = restoreJob
					local finished = false
					task.spawn(function()
						pcall(restoreJob.run, restoreJob)
						finished = true
					end)
					local started = os.clock()
					while not finished and not unloaded and os.clock() - started < restoreJob.timeout do
						task.wait(0.05)
					end
					if not finished then
						restoreJob.cancelled = true
						MovementEngine.cancel()
					end
					ActionSequencer.current = nil
				end
			end
			return
		end
		local _, _, root = getCharacter()
		if not root then
			table.insert(ActionSequencer.queue, job)
			return
		end
		if not ActionSequencer.origin then
			ActionSequencer.origin = root.Position
			ActionSequencer.restoreOk = true
		end
		if job.restore == false then
			ActionSequencer.restoreOk = false
		end
		ActionSequencer.current = job
		Status.Job = job.name
		local finished = false
		task.spawn(function()
			local ok, err = pcall(job.run, job)
			if not ok then
				Status.LastError = tostring(err)
			end
			finished = true
		end)
		local started = os.clock()
		while not finished and not job.cancelled and not unloaded and os.clock() - started < job.timeout and getCharacter() do
			task.wait(0.05)
		end
		if not finished then
			job.cancelled = true
			MovementEngine.cancel()
			local grace = os.clock()
			while not finished and os.clock() - grace < 0.6 do
				task.wait(0.05)
			end
		end
		ActionSequencer.current = nil
		Status.Job = "Idle"
		if not unloaded then
			task.wait(Config.ActionDelay)
		end
	end

	onCleanup(ActionSequencer.clear)

	local function waitFor(condition, timeout, job)
		local deadline = os.clock() + timeout
		while os.clock() < deadline and not unloaded and not (job and job.cancelled) do
			if condition() then
				return true
			end
			task.wait(0.1)
		end
		return condition()
	end

	local Jobs = {}

	function Jobs.sword(job)
		local pad = swordPad()
		if not pad then
			notifyOnce("no_pad", "Sword Shop", "Sword shop pad not found")
			return
		end
		MovementEngine.moveTo(pad.Position + Vector3.new(0, 3, 0), job, 8)
		if job.cancelled then
			return
		end
		local owned = ownedSwordSet()
		local target = nextSword()
		if target and money() >= (Formulas.swordCost(target) or math.huge) then
			RemoteGate.wait("SwordAction")
			RemoteGate.send("SwordAction", "Buy", target)
			waitFor(function()
				return ownedSwordSet()[target] == true
			end, 3, job)
			owned = ownedSwordSet()
		end
		local best = nil
		for id = 1, 21 do
			if owned[id] then
				best = id
			end
		end
		if best and tonumber(getAttr("Sword")) ~= best and not job.cancelled then
			RemoteGate.wait("SwordAction")
			RemoteGate.send("SwordAction", "Equip", best)
			waitFor(function()
				return tonumber(getAttr("Sword")) == best
			end, 3, job)
		end
	end

	function Jobs.offline(job)
		local center = plotArea()
		if not center then
			return
		end
		MovementEngine.moveTo(center + Vector3.new(0, 3, 0), job, 6)
		if job.cancelled then
			return
		end
		RemoteGate.wait("OfflineAction")
		RemoteGate.send("OfflineAction", "Claim")
		task.wait(0.5)
	end

	function Jobs.enterField(job)
		local zone = leapZone()
		local position
		if zone then
			position = zone.Position
		else
			local strip = GameData.Config.FieldConfig.Strip
			position = strip.Center
		end
		MovementEngine.moveTo(position + Vector3.new(0, 3, 0), job, 4)
		if job.cancelled then
			return
		end
		if getAttr("FieldMode") == nil then
			RemoteGate.wait("FieldEnter")
			RemoteGate.send("FieldEnter")
			waitFor(function()
				return getAttr("FieldMode") ~= nil
			end, 4, job)
		end
	end

	function Jobs.enterTrain(job)
		local station = ownStation()
		local origin = stationOrigin(station)
		if not origin then
			notifyOnce("no_station", "Training", "Your training station was not found")
			return
		end
		MovementEngine.moveTo(origin + Vector3.new(0, 3, 0), job, 2.5)
		if job.cancelled then
			return
		end
		if getAttr("Training") ~= true then
			RemoteGate.wait("TrainAction")
			RemoteGate.send("TrainAction", "Enter")
			waitFor(function()
				return getAttr("Training") == true
			end, 4, job)
		end
	end

	function Jobs.leaveField(job)
		RemoteGate.wait("FieldLeave")
		RemoteGate.send("FieldLeave")
		waitFor(function()
			return getAttr("FieldMode") == nil
		end, 4, job)
	end

	function Jobs.leaveTrain(job)
		RemoteGate.wait("TrainAction")
		RemoteGate.send("TrainAction", "Leave")
		waitFor(function()
			return getAttr("Training") ~= true
		end, 4, job)
	end

	function Jobs.leaveAfterStrike(job)
		if getAttr("FieldMode") ~= nil then
			RemoteGate.wait("FieldLeave")
			RemoteGate.send("FieldLeave")
			waitFor(function()
				return getAttr("FieldMode") == nil
			end, 4, job)
		end
		if job.cancelled or not FarmState.TeleportBaseOnLeave then
			return
		end
		local center = plotArea()
		if not center then
			return
		end
		task.wait(1.5)
		local _, _, root = getCharacter()
		if root and getAttr("FieldMode") == nil and (root.Position - center).Magnitude > 80 then
			MovementEngine.moveTo(center + Vector3.new(0, 3, 0), job, 8, "Teleport")
		end
	end

	local Modes = {clock = 0, current = "Train"}

	function Modes.desired()
		local wantTrain = effective("AutoTrain")
		local wantField = effective("AutoField")
		local hasSword = type(getAttr("Sword")) == "number" and getAttr("Sword") >= 1
		if wantField and not hasSword then
			wantField = false
		end
		if wantTrain and wantField then
			if os.clock() - Modes.clock >= FarmState.ModeSlice then
				Modes.clock = os.clock()
				Modes.current = Modes.current == "Train" and "Field" or "Train"
			end
			return Modes.current
		end
		if wantTrain then
			return "Train"
		end
		if wantField then
			return "Field"
		end
		return nil
	end

	local FarmOrchestrator = {}

	function FarmOrchestrator.tick()
		if not getCharacter() then
			return
		end
		if getAttr("DataLoaded") ~= true and getAttr("DataLoaded") ~= nil then
			return
		end
		local inField = getAttr("FieldMode") ~= nil
		local inTrain = getAttr("Training") == true
		if inField and inTrain then
			ActionSequencer.submit({name = "EmergencyLeaveTrain", priority = Priority.Emergency, restore = false, run = Jobs.leaveTrain})
			return
		end
		if Status.LeaveAt and FarmState.LeaveAfterStrike then
			if inField and os.clock() >= Status.LeaveAt then
				Status.LeaveAt = nil
				ActionSequencer.submit({name = "LeaveAfterStrike", priority = Priority.Emergency, restore = false, run = Jobs.leaveAfterStrike})
				return
			elseif not inField then
				Status.LeaveAt = nil
			end
		end
		if ActionSequencer.current and ActionSequencer.current.name == "LeaveAfterStrike" then
			return
		end
		if effective("AutoSword") and not inField then
			local target = nextSword()
			local owned = ownedSwordSet()
			local bestOwned = bestAffordableSword()
			local needEquip = bestOwned and tonumber(getAttr("Sword")) ~= bestOwned
			local canBuy = target and money() >= (Formulas.swordCost(target) or math.huge)
			if canBuy or needEquip or next(owned) == nil then
				if inTrain then
					ActionSequencer.submit({name = "LeaveTrainForSword", priority = Priority.Leave, restore = false, run = Jobs.leaveTrain})
				end
				ActionSequencer.submit({name = "Sword", priority = Priority.Sword, restore = false, run = Jobs.sword})
			end
		end
		if effective("AutoOffline") and (tonumber(getAttr("OfflineClaim")) or 0) >= 5 and not inField then
			ActionSequencer.submit({name = "OfflineClaim", priority = Priority.Offline, restore = false, run = Jobs.offline})
		end
		local mode = Modes.desired()
		if mode == "Train" then
			if inField then
				ActionSequencer.submit({name = "LeaveField", priority = Priority.Leave, restore = false, run = Jobs.leaveField})
			elseif not inTrain then
				ActionSequencer.submit({name = "EnterTrain", priority = Priority.Train, restore = false, run = Jobs.enterTrain})
			end
			Status.Train = inTrain and "Training" or "Entering"
		elseif mode == "Field" then
			if inTrain then
				ActionSequencer.submit({name = "LeaveTrain", priority = Priority.Leave, restore = false, run = Jobs.leaveTrain})
			elseif not inField then
				ActionSequencer.submit({name = "EnterField", priority = Priority.Field, restore = false, run = Jobs.enterField})
			end
		end
	end

	local function pickStrikeTarget()
		local now = serverNow()
		local _, _, root = getCharacter()
		local range = tonumber(getAttr("Range")) or 0
		local edge = Formulas.reachEdge(range)
		local zoneEdge = tonumber(getAttr("ZoneEdge"))
		if getAttr("FieldMode") ~= nil and zoneEdge then
			edge = math.min(edge, zoneEdge)
		end
		local minIndex = rarityIndex[FarmState.MinRarity] or 1
		local best, bestScore = nil, -math.huge
		for id, walker in pairs(Herd) do
			local pendingAt = Pending[id]
			if (not pendingAt or os.clock() - pendingAt > FarmState.MobTimeout) and walker.Stage >= FarmState.StartingStage then
				local tier = Formulas.tier(walker.Stage, walker.Slot)
				local index = rarityIndex[tier] or 1
				if index >= minIndex and Formulas.inOpen(walker, now) then
					local position = Formulas.walkerPosition(walker, now)
					if position and position.Z < edge - FarmState.EdgeSafety then
						local distance = root and (position - root.Position).Magnitude or 0
						local score
						if FarmState.TargetPriority == "Highest Rarity" then
							score = index * 100000 - distance
						else
							score = -distance
						end
						if score > bestScore then
							best, bestScore = id, score
						end
					end
				end
			end
		end
		return best
	end

	local function strikeTick()
		if not effective("AutoStrike") or getAttr("FieldMode") == nil then
			Status.Strike = "Idle"
			return
		end
		local now = os.clock()
		for index = #strikeStamps, 1, -1 do
			if now - strikeStamps[index] > 60 then
				table.remove(strikeStamps, index)
			end
		end
		if #strikeStamps >= FarmState.StrikesPerMinute then
			Status.Strike = "Waiting for rate limit"
			return
		end
		if not RemoteGate.ready("Strike") then
			return
		end
		local id = pickStrikeTarget()
		if not id then
			Status.Strike = "No target"
			return
		end
		local ok = RemoteGate.send("Strike", id)
		if ok then
			Pending[id] = os.clock()
			table.insert(strikeStamps, os.clock())
			if FarmState.LeaveAfterStrike and not Status.LeaveAt then
				Status.LeaveAt = os.clock() + FarmState.LeaveDelay
			end
			Status.Strike = "Striking " .. tostring(id)
		end
	end

	local function boostTick()
		if not effective("AutoBoost") or getAttr("Training") ~= true then
			return
		end
		local now = os.clock()
		for index = #Bubbles, 1, -1 do
			if Bubbles[index].Expires < now then
				table.remove(Bubbles, index)
			end
		end
		local bubble = Bubbles[1]
		if bubble and RemoteGate.ready("TrainAction") then
			table.remove(Bubbles, 1)
			RemoteGate.send("TrainAction", "Boost", bubble.Id)
		end
	end

	local function trainBuyTick()
		if not effective("AutoTrainBuy") then
			return
		end
		local level = currentTrainLevel()
		local maxLevel = #GameData.Config.TrainingConfig.Locals.v_u_4
		if level >= maxLevel or getAttr("PendingDummyPurchase") then
			return
		end
		local price = Formulas.trainPrice(level + 1)
		if price and money() >= price and getAttr("Training") == true then
			RemoteGate.send("TrainAction", "Buy", level + 1)
		end
	end

	local function farmUpgradeTick()
		if not effective("AutoFarmUpgrade") then
			return
		end
		local level = tonumber(getAttr("FarmLevel")) or 1
		local maxLevel = GameData.Config.EggConfig.Farm.MaxLevel
		if level >= maxLevel then
			return
		end
		local price = Formulas.farmPrice(level + 1)
		if price and money() >= price then
			RemoteGate.send("FarmUpgrade", level + 1)
		end
	end

	local lastEquip = 0
	local function equipBestTick()
		if not effective("AutoEquipBest") or os.clock() - lastEquip < FarmState.EquipInterval then
			return
		end
		lastEquip = os.clock()
		RemoteGate.send("PenAction", "Refresh")
		task.wait(1)
		RemoteGate.send("PenAction", "EquipBest")
	end

	local lastSync = 0
	local function questTick()
		if not effective("AutoQuest") then
			return
		end
		local snapshot = QuestSnapshot
		if type(snapshot) ~= "table" then
			if os.clock() - lastSync > 30 then
				lastSync = os.clock()
				RemoteGate.send("QuestAction", "Sync")
			end
			return
		end
		local claimed = tonumber(snapshot.Claimed)
		local done = tonumber(snapshot.Done)
		if claimed and done and claimed < done and RemoteGate.ready("QuestAction") then
			RemoteGate.send("QuestAction", "Claim")
		end
	end

	local function sellEntries(payload)
		local entries = {}
		if type(payload) ~= "table" then
			return entries
		end
		local list = payload.List or payload.Items or payload
		for _, entry in pairs(list) do
			if type(entry) == "table" and type(entry.Id) == "string" then
				table.insert(entries, entry)
			end
		end
		return entries
	end

	local lastSell = 0
	local function sellTick()
		if not FarmState.AutoSell or os.clock() - lastSell < FarmState.SellInterval then
			return
		end
		lastSell = os.clock()
		SellSnapshot = nil
		RemoteGate.send("SellList")
		waitFor(function()
			return SellSnapshot ~= nil
		end, 3)
		local ids = {}
		for _, entry in ipairs(sellEntries(SellSnapshot)) do
			local rare = entry.T == "Mystery" or (tonumber(entry.Sz) or 0) >= 5 or (type(entry.MU) == "string" and entry.MU ~= "" and entry.MU ~= "Normal")
			if not entry.Pen and not entry.NS and not (FarmState.SellKeepRare and rare) then
				table.insert(ids, entry.Id)
			end
		end
		local batch = GameData.Config.SellConfig.MaxBatch or 200
		local index = 1
		while index <= #ids and not unloaded and FarmState.AutoSell do
			local chunk = {}
			for position = index, math.min(index + batch - 1, #ids) do
				table.insert(chunk, ids[position])
			end
			RemoteGate.wait("SellItems")
			RemoteGate.send("SellItems", chunk)
			index += batch
		end
	end

	local AnimationSkipEngine = {module = nil, original = nil, active = false}

	function AnimationSkipEngine.clock()
		if AnimationSkipEngine.module then
			return AnimationSkipEngine.module
		end
		local ok, module = pcall(function()
			local node = resolve(LocalPlayer, "PlayerScripts", "Client", "Util", "FilmClock")
			return node and require(node) or nil
		end)
		if ok and type(module) == "table" then
			AnimationSkipEngine.module = module
		end
		return AnimationSkipEngine.module
	end

	function AnimationSkipEngine.restore()
		if AnimationSkipEngine.active then
			AnimationSkipEngine.active = false
			local clock = AnimationSkipEngine.module
			if clock then
				pcall(clock.SetRate, AnimationSkipEngine.original or 1)
				pcall(clock.Mute, false)
			end
		end
	end

	function AnimationSkipEngine.tick()
		local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		local present = playerGui and playerGui:FindFirstChild("FilmSkip") ~= nil
		if FarmState.SkipFilms and present then
			local clock = AnimationSkipEngine.clock()
			if clock and not AnimationSkipEngine.active then
				local okRate, rate = pcall(clock.Rate)
				AnimationSkipEngine.original = okRate and tonumber(rate) or 1
				AnimationSkipEngine.active = true
				pcall(clock.SetRate, GameData.Animations.FilmSkip.Rate)
				pcall(clock.Mute, true)
			end
		elseif AnimationSkipEngine.active then
			AnimationSkipEngine.restore()
		end
	end

	onCleanup(AnimationSkipEngine.restore)

	track(LocalPlayer.Idled:Connect(function()
		if FarmState.AntiAfk then
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))

	track(UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not FarmState.ClickDestination then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = Workspace.CurrentCamera
		local character = LocalPlayer.Character
		if not camera or not character then
			return
		end
		local location = UserInputService:GetMouseLocation()
		if input.UserInputType == Enum.UserInputType.Touch then
			location = Vector2.new(input.Position.X, input.Position.Y)
		end
		local ray = camera:ViewportPointToRay(location.X, location.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {character}
		if Marker.part then
			table.insert(ignore, Marker.part)
		end
		params.FilterDescendantsInstances = ignore
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not hit then
			return
		end
		local destination = hit.Position + Vector3.new(0, 3, 0)
		ActionSequencer.remove("ClickDestination")
		ActionSequencer.submit({name = "ClickDestination", priority = Priority.Manual, restore = false, timeout = FarmState.MoveTimeout + 8, run = function(job)
			MovementEngine.moveTo(destination, job)
		end})
	end))

	local function stopAll()
		FarmState.Stop += 1
		ActionSequencer.clear()
		Marker.hide()
	end

	local toggleObjects = {}

	local function toggle(tab, name, description, flag, key, default)
		local object = tab:CreateToggle({Name = name, Description = description, Flag = flag, CurrentValue = default or false, Callback = function(value)
			FarmState[key] = value == true
		end})
		toggleObjects[key] = object
		return object
	end

	local function slider(tab, name, description, flag, key, range, step, default, suffix)
		return tab:CreateSlider({Name = name, Description = description, Range = range, Increment = step, CurrentValue = default, Suffix = suffix or "", Flag = flag, Callback = function(value)
			FarmState[key] = tonumber(value) or default
		end})
	end

	local function dropdown(tab, name, description, flag, key, options, default)
		return tab:CreateDropdown({Name = name, Description = description, Options = options, CurrentOption = default, MultipleOptions = false, Flag = flag, Callback = function(option)
			FarmState[key] = pick(option, options, default)
		end})
	end

	local function unverifiedToggle(tab, name, flag, reason)
		return tab:CreateToggle({Name = name, Description = "Warning: " .. reason .. " Notify only. Unverified: needs more data.", Flag = flag, CurrentValue = false, Callback = function(value)
			if value then
				notify(name, "Unverified: needs more data", 3)
			end
		end})
	end

	local statsTab = Window:CreateTab("Statistics", 4483362458)
	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	local trainTab = Window:CreateTab("Training", 4483362458)
	local progressTab = Window:CreateTab("Progress", 4483362458)
	local shopTab = Window:CreateTab("Shop And Pets", 4483362458)
	local stagesTab = Window:CreateTab("Stages", 4483362458)
	local animTab = Window:CreateTab("Animations", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	local _, _, _, leaderParagraph = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	local _, _, _, attributeParagraph = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})

	farmTab:CreateSection({Name = "Master", Description = "Sets the automation flags only"})
	toggleObjects.AutoProgress = farmTab:CreateToggle({Name = "Auto Progress", Description = "Runs sword, offline claim, training, field hunting, boosts, buying, quests, farm upgrades and equip best. Selling stays off.", Flag = "hg_auto_progress", CurrentValue = false, Callback = function(value)
		FarmState.AutoProgress = value == true
	end})
	local _, _, _, farmParagraph = farmTab:CreateParagraph({Title = "Farm Status", Content = "No data"})
	farmTab:CreateSection({Name = "Field Hunting", Description = "Enter the field and strike walking animals"})
	toggle(farmTab, "Auto Enter Field", "Walks to the field zone and enters it when you own a sword.", "hg_auto_field", "AutoField")
	toggle(farmTab, "Auto Strike", "Strikes open animals inside your reach while in the field.", "hg_auto_strike", "AutoStrike", true)
	dropdown(farmTab, "Minimum Rarity", "Animals below this rarity are ignored.", "hg_min_rarity", "MinRarity", RarityOptions, "Common")
	dropdown(farmTab, "Target Priority", "Nearest picks the closest animal, Highest Rarity the rarest.", "hg_target_priority", "TargetPriority", TargetPriorities, "Highest Rarity")
	toggle(farmTab, "Leave Field After Strike", "Leaves the field shortly after a strike is sent, then re-enters if Auto Enter Field is on.", "hg_leave_after", "LeaveAfterStrike", true)
	slider(farmTab, "Leave Delay", "Seconds between the strike and leaving the field.", "hg_leave_delay", "LeaveDelay", {0.5, 10}, 0.5, 1, "s")
	toggle(farmTab, "Teleport To Base On Leave", "Teleports to your pen if the game did not already send you home after leaving.", "hg_tp_base_leave", "TeleportBaseOnLeave", true)
	slider(farmTab, "Edge Safety", "Studs kept inside your reach edge before striking.", "hg_edge_safety", "EdgeSafety", {0, 20}, 0.5, 2, " studs")
	slider(farmTab, "Max Strikes Per Minute", "Client limit is 8 per minute (inferred server limit).", "hg_strikes_pm", "StrikesPerMinute", {1, 30}, 1, 8)
	slider(farmTab, "Mob Timeout", "Seconds to wait for a strike result before retrying.", "hg_mob_timeout", "MobTimeout", {1, 10}, 0.5, 2, "s")
	slider(farmTab, "Mode Slice", "Seconds spent in each mode when training and field are both on.", "hg_mode_slice", "ModeSlice", {20, 600}, 10, 60, "s")

	trainTab:CreateSection({Name = "Training", Description = "Training station income"})
	toggle(trainTab, "Auto Train", "Walks to your station and starts training.", "hg_auto_train", "AutoTrain")
	toggle(trainTab, "Auto Boost", "Taps boost bubbles as they appear.", "hg_auto_boost", "AutoBoost")
	toggle(trainTab, "Auto Buy Dummy", "Buys the next training dummy when affordable.", "hg_auto_trainbuy", "AutoTrainBuy")

	progressTab:CreateSection({Name = "Next Goal", Description = "Live requirement tracker"})
	local _, _, _, goalParagraph = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	progressTab:CreateSection({Name = "Claims", Description = "Only when the game reports ready"})
	toggle(progressTab, "Auto Claim Quests", "Claims quest tiers when done exceeds claimed.", "hg_auto_quest", "AutoQuest")
	toggle(progressTab, "Auto Claim Offline Cash", "Walks into your pen and claims offline cash when at least 5 is waiting.", "hg_auto_offline", "AutoOffline")

	shopTab:CreateSection({Name = "Buying", Description = "Spending follows earnings"})
	toggle(shopTab, "Auto Sword", "Walks to the sword shop, buys the next sword and equips the best owned.", "hg_auto_sword", "AutoSword")
	toggle(shopTab, "Auto Farm Upgrade", "Buys the next pen slot upgrade when affordable.", "hg_auto_farmup", "AutoFarmUpgrade")
	toggle(shopTab, "Auto Equip Best", "Refreshes and equips your best animals periodically.", "hg_auto_equip", "AutoEquipBest")
	slider(shopTab, "Equip Interval", "Seconds between equip best requests.", "hg_equip_interval", "EquipInterval", {10, 300}, 5, 30, "s")
	shopTab:CreateSection({Name = "Selling", Description = "Irreversible: sells backpack animals"})
	local sellToggle
	sellToggle = shopTab:CreateToggle({Name = "Auto Sell", Description = "Warning: sells backpack animals permanently. Asks for confirmation when enabled.", Flag = "hg_auto_sell", CurrentValue = false, Callback = function(value)
		if not value then
			FarmState.AutoSell = false
			return
		end
		pcall(function()
			Gui:ConfirmationAction({Title = "Auto Sell", Message = "Sell backpack animals automatically? This cannot be undone.", ConfirmText = "Enable", CancelText = "Cancel", OnConfirm = function()
				FarmState.AutoSell = true
			end, OnCancel = function()
				FarmState.AutoSell = false
				pcall(sellToggle.Set, sellToggle, false)
			end})
		end)
	end})
	toggleObjects.AutoSell = sellToggle
	toggle(shopTab, "Keep Rare Animals", "Skips mutated, large or mystery animals when selling.", "hg_sell_keep_rare", "SellKeepRare", true)
	slider(shopTab, "Sell Interval", "Seconds between sell passes.", "hg_sell_interval", "SellInterval", {5, 300}, 5, 20, "s")

	stagesTab:CreateSection({Name = "Field Lanes", Description = "Stages are reached by Range"})
	local _, _, _, stageParagraph = stagesTab:CreateParagraph({Title = "Stage Status", Content = "No data"})
	slider(stagesTab, "Starting Stage", "Animals on lower stages are ignored.", "hg_start_stage", "StartingStage", {1, 18}, 1, 1)
	unverifiedToggle(stagesTab, "Auto Stage", "hg_auto_stage", "No stage clear remote was found.")
	unverifiedToggle(stagesTab, "Auto Advance", "hg_auto_advance", "No stage advance remote was found.")
	unverifiedToggle(stagesTab, "Kill All Mobs", "hg_kill_all", "Auto Strike covers striking; no separate action exists.")

	animTab:CreateSection({Name = "Skip", Description = "Only verified mechanics"})
	local _, _, _, animParagraph = animTab:CreateParagraph({Title = "Animation Status", Content = "Idle"})
	toggle(animTab, "Skip Strike Films", "Fast forwards catch films when the skip screen appears. The server still enforces a 3 second minimum.", "hg_skip_films", "SkipFilms")
	dropdown(animTab, "Skip Method", "Fast Forward Film Clock raises the film clock rate.", "hg_skip_method", "SkipMethod", SkipMethods, "Fast Forward Film Clock")
	animTab:CreateButton({Name = "Restore Animations", Description = "Restores the film clock rate and sound immediately.", Interact = "Restore", Callback = function()
		AnimationSkipEngine.restore()
		notify("Animations", "Restored", 2)
	end})

	teleportTab:CreateSection({Name = "Movement", Description = "How the character travels"})
	dropdown(teleportTab, "Movement Method", "Click To Move walks, Teleport jumps, Tween glides.", "hg_move_method", "MovementMethod", MovementMethods, "Click To Move")
	toggle(teleportTab, "Click Destination", "Click the ground to move there with the selected method.", "hg_click_dest", "ClickDestination", false)
	toggle(teleportTab, "Show Destination Marker", "Shows a marker at the destination while moving.", "hg_show_marker", "ShowMarker", true)
	toggle(teleportTab, "Use Pathfinding", "Applies to Click To Move only.", "hg_pathfinding", "UsePathfinding")
	slider(teleportTab, "Tween Speed Multiplier", "Multiplies your walk speed for Tween moves.", "hg_tween_speed", "TweenSpeed", {0.25, 4}, 0.05, 1, "x")
	slider(teleportTab, "Arrival Distance", "How close counts as arrived.", "hg_arrive", "ArrivalDistance", {1, 15}, 1, 4)
	slider(teleportTab, "Move Timeout", "Seconds before a walking move gives up.", "hg_move_timeout", "MoveTimeout", {3, 60}, 1, 15, "s")
	dropdown(teleportTab, "Teleport Target", "Destination used by Move To Selected.", "hg_move_target", "SelectedTarget", TeleportTargets, "Sword Shop")
	teleportTab:CreateButton({Name = "Move To Selected", Description = "Moves to the selected target with the chosen method.", Interact = "Go", Callback = function()
		local target = FarmState.SelectedTarget
		local position = setSelectedTargetPosition(target)
		if not position then
			notify("Teleport", "Target not found", 2)
			return
		end
		ActionSequencer.remove("ManualMove")
		ActionSequencer.submit({name = "ManualMove", priority = Priority.Manual, restore = false, timeout = FarmState.MoveTimeout + 8, run = function(job)
			MovementEngine.moveTo(position + Vector3.new(0, 3, 0), job)
		end})
	end})
	teleportTab:CreateButton({Name = "Cancel Movement", Description = "Cancels the movement in progress.", Interact = "Cancel", Callback = function()
		ActionSequencer.remove("ManualMove")
		ActionSequencer.remove("ClickDestination")
		MovementEngine.cancel()
	end})

	utilsTab:CreateSection({Name = "Safety", Description = "Utilities"})
	toggle(utilsTab, "Anti AFK", "Prevents the idle kick with a virtual click.", "hg_anti_afk", "AntiAfk")
	utilsTab:CreateButton({Name = "Stop All Automation", Description = "Turns off every automation flag, clears queued jobs and stops movement.", Interact = "Stop", Callback = function()
		for key, value in pairs(FarmState) do
			if type(value) == "boolean" and (string.sub(key, 1, 4) == "Auto" or key == "SkipFilms") then
				FarmState[key] = false
			end
		end
		for key, object in pairs(toggleObjects) do
			if string.sub(key, 1, 4) == "Auto" or key == "SkipFilms" then
				pcall(object.Set, object, false)
			end
		end
		stopAll()
		AnimationSkipEngine.restore()
		notify("Automation", "All automation stopped", 3)
	end})

	experimentalTab:CreateSection({Name = "Unverified", Description = "Remotes found in files but not in the spy log"})
	unverifiedToggle(experimentalTab, "Auto Midnight Pass Claim", "hg_exp_midnight", "Only the Status action was seen.")
	unverifiedToggle(experimentalTab, "Auto Index Claim", "hg_exp_index", "The index payload was not recorded.")
	unverifiedToggle(experimentalTab, "Auto Gift Claim", "hg_exp_gift", "The gift flow was not traced.")
	unverifiedToggle(experimentalTab, "Auto Event Claim", "hg_exp_event", "The event claim ids were not recorded.")

	local leaderstatsFolder = nil
	local statConns = {}
	local function attachLeaderstats(folder)
		for _, conn in ipairs(statConns) do
			conn:Disconnect()
		end
		table.clear(statConns)
		leaderstatsFolder = folder
		statsDirty = true
		if not folder then
			return
		end
		for _, stat in ipairs(folder:GetChildren()) do
			if stat:IsA("ValueBase") then
				table.insert(statConns, stat.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end
		table.insert(statConns, folder.ChildAdded:Connect(function()
			statsDirty = true
		end))
	end
	onCleanup(function()
		for _, conn in ipairs(statConns) do
			conn:Disconnect()
		end
	end)
	track(LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			attachLeaderstats(child)
		end
	end))
	track(LocalPlayer.AttributeChanged:Connect(function()
		statsDirty = true
	end))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			attachLeaderstats(folder)
		end
	end)

	local function describe(value)
		local kind = typeof(value)
		if kind == "number" then
			return formatNumber(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return kind
	end

	local function lines(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local out = {}
		for _, entry in ipairs(entries) do
			table.insert(out, entry.name .. ": " .. entry.value)
		end
		if #out == 0 then
			return "No data"
		end
		return table.concat(out, "\n")
	end

	local function statsRefresh()
		if not statsDirty then
			return
		end
		statsDirty = false
		local leader = {}
		if leaderstatsFolder and leaderstatsFolder.Parent then
			for _, stat in ipairs(leaderstatsFolder:GetChildren()) do
				table.insert(leader, {name = stat.Name, value = describe(stat:IsA("ValueBase") and stat.Value or typeof(stat))})
			end
		end
		local attrs = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attrs, {name = name, value = describe(value)})
		end
		setParagraph(leaderParagraph, lines(leader))
		setParagraph(attributeParagraph, lines(attrs))
	end

	local function goalText()
		local current = money()
		local range = tonumber(getAttr("Range")) or 0
		local out = {"Money: " .. formatNumber(current), "Range: " .. formatNumber(range), "Reach edge: " .. formatNumber(Formulas.reachEdge(range))}
		local rung, rungStage = Formulas.nextRung(range)
		if rung then
			table.insert(out, "Next range rung: " .. formatNumber(rung) .. " (stage " .. tostring(rungStage) .. "), remaining " .. formatNumber(rung - range))
		else
			table.insert(out, "Next range rung: maxed")
		end
		local level = currentTrainLevel()
		local price = Formulas.trainPrice(level + 1)
		if price then
			table.insert(out, "Next dummy " .. (level + 1) .. ": cost " .. formatNumber(price) .. ", remaining " .. formatNumber(math.max(0, price - current)))
		else
			table.insert(out, "Training dummies: maxed")
		end
		local farm = tonumber(getAttr("FarmLevel")) or 1
		local farmPrice = Formulas.farmPrice(farm + 1)
		if farmPrice then
			table.insert(out, "Next farm level " .. (farm + 1) .. ": cost " .. formatNumber(farmPrice) .. ", remaining " .. formatNumber(math.max(0, farmPrice - current)))
		else
			table.insert(out, "Farm: maxed")
		end
		local sword = nextSword()
		if sword then
			local cost = Formulas.swordCost(sword) or 0
			table.insert(out, "Next sword " .. Formulas.swordName(sword) .. ": cost " .. formatNumber(cost) .. ", remaining " .. formatNumber(math.max(0, cost - current)))
		else
			table.insert(out, "Swords: all base swords owned")
		end
		return table.concat(out, "\n")
	end

	local function farmText()
		local count = 0
		for _ in pairs(Herd) do
			count += 1
		end
		return "Field mode: " .. tostring(getAttr("FieldMode") ~= nil)
			.. "\nTraining: " .. tostring(getAttr("Training") == true)
			.. "\nField state: " .. Status.Field
			.. "\nStrike: " .. Status.Strike
			.. "\nLast strike: " .. Status.LastStrike
			.. "\nTracked animals: " .. count
			.. "\nBubbles waiting: " .. #Bubbles
			.. "\nSword: " .. tostring(getAttr("Sword"))
			.. "\nMovement: " .. Status.Movement
			.. "\nQueued jobs: " .. Status.Queue
			.. "\nCurrent job: " .. Status.Job
			.. "\nLast error: " .. Status.LastError
	end

	local function stageText()
		local range = tonumber(getAttr("Range")) or 0
		local edge = Formulas.reachEdge(range)
		return "Reachable stage: " .. Formulas.stageAt(edge - 0.01) .. "\nReach edge: " .. formatNumber(edge) .. "\nStarting stage filter: " .. FarmState.StartingStage .. "\nMin rarity: " .. FarmState.MinRarity
	end

	local function interval(value)
		return function()
			return value
		end
	end

	setLoop("Sequencer", true, interval(0.1), ActionSequencer.step)
	setLoop("Orchestrator", true, interval(Config.OrchestratorInterval), FarmOrchestrator.tick)
	setLoop("Strike", true, function()
		return math.max(0.5, FarmState.StrikeInterval)
	end, strikeTick)
	setLoop("Boost", true, interval(0.25), boostTick)
	setLoop("TrainBuy", true, interval(1.5), trainBuyTick)
	setLoop("FarmUpgrade", true, interval(2), farmUpgradeTick)
	setLoop("EquipBest", true, interval(2), equipBestTick)
	setLoop("Quest", true, interval(5), questTick)
	setLoop("Sell", true, interval(2), sellTick)
	setLoop("AnimationSkip", true, interval(0.25), AnimationSkipEngine.tick)
	setLoop("Statistics", true, interval(0.75), statsRefresh)
	setLoop("StatusPanels", true, interval(1), function()
		setParagraph(farmParagraph, farmText())
		setParagraph(goalParagraph, goalText())
		setParagraph(stageParagraph, stageText())
		setParagraph(animParagraph, "Film skip active: " .. tostring(AnimationSkipEngine.active) .. "\nFilm screen present: " .. tostring(LocalPlayer:FindFirstChildOfClass("PlayerGui") ~= nil and LocalPlayer:FindFirstChildOfClass("PlayerGui"):FindFirstChild("FilmSkip") ~= nil))
	end)

	task.spawn(function()
		task.wait(1)
		local missing = {}
		for name, schema in pairs(RemoteSchema) do
			if schema.automated and not getRemote(name) then
				table.insert(missing, name)
			end
		end
		table.sort(missing)
		if #missing > 0 then
			notify("Health Check", #missing .. " remotes missing: " .. table.concat(missing, ", "), 6)
		elseif #startupNotes > 0 then
			notify("Health Check", "Some listeners missing: " .. table.concat(startupNotes, ", "), 5)
		else
			notify("Health Check", "All remotes found", 3)
		end
	end)

	Handle.Tabs = {statsTab, farmTab, trainTab, progressTab, shopTab, stagesTab, animTab, teleportTab, utilsTab, experimentalTab}
	Handle.Tab = farmTab

	return Handle
end

return Framework