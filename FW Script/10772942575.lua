local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local player = Players.LocalPlayer

	local unloaded = false
	local generation = {}
	local connections = {}
	local statsConnections = {}
	local toggles = {}
	local enabled = {}
	local loopOn = {}
	local lastFired = {}
	local notified = {}
	local buttonBusy = {}
	local remotes = {}
	local statsDirty = true
	local idleConn = nil
	local markerPart = nil
	local markerHideAt = 0
	local noDestinationAt = 0
	local activeTween = nil
	local winConfirmedAt = 0
	local healthDirty = false
	local healthConn = nil
	local mobFolderConns = {}

	local settings = {
		clickInterval = 0.1,
		skillInterval = 1.5,
		egg = nil,
		hatchAmount = "1",
		minRarity = "Common",
		moveTarget = nil,
		startStage = "Auto",
		killAll = true,
		autoAdvance = true,
		loopLast = true,
		targetPriority = "Nearest",
		attackRange = 5.5,
		mobTimeout = 20,
		finishTrigger = 20,
		finishAction = "Return To Lobby",
		resumeAfter = true,
		resumePercent = 100,
		aura = "None",
		code = "",
		gamepass = {}
	}

	local movement = {
		method = "Teleport",
		clickEnabled = false,
		marker = true,
		pathfinding = true,
		tweenSpeed = 80,
		arrival = 4,
		timeout = 15,
		epoch = 0
	}

	local scheduler = { queue = {}, current = nil, busy = false, origin = nil, discardOrigin = false, served = {}, counter = 0 }
	local controller = { requests = {}, original = nil, humanoid = nil }

	local stageRuntime = {
		current = nil,
		usedStart = false,
		clearTicks = 0,
		status = "Idle",
		mobCount = 0,
		target = nil,
		engaged = nil,
		engagedAt = 0,
		waitStartAt = nil,
		lastWinJobAt = 0,
		finishPause = false,
		finishReason = "",
		comboIndex = 0,
		nextHitAt = 0,
		nextSkillAt = 0
	}

	local mobs = { set = {}, blacklist = {}, folder = nil }

	local GameData = {
		["AuraConfig"] = {
			["UnlockAll"] = false,
			["TestRobuxAuras"] = true,
			["TesterUserIds"] = { [214309683] = true, [5329270160] = true },
			["Currency"] = { ["Name"] = "Wins", ["Icon"] = "rbxassetid://96468314815546" },
			["MultiplierStat"] = "Chakra",
			["Order"] = {
				"LightningCoil",
				"Ignis",
				"SageNatureChakra",
				"Midnight",
				"CurseMarkAwakening",
				"NineTailsCloak",
				"Armageddon",
				"Saiyan",
				"KamuiRift",
				"SusanooGuardian",
				"KuramaChakraMode",
				"Kagutsuchi",
				"Onibi",
				"SandShield",
				"IceMirror",
				"EightGates",
				"YamiNoHana",
				"RinneganSixPaths",
				"YinYangEclipse",
				"JuubiAwakening",
				"SixPathsSage",
				"HakkeshouKaiten",
				"ChomeiMist",
				"HebiSannin",
				"ButterflyMode",
				"KirigakureNoJutsu",
				"MatatabiFlame",
				"YellowFlash",
				"TsukuyomiBulanMerah",
				"KaunNoUmi",
				"KoiGokoro",
				"SuiryuRuten",
				"Honoikazuchi",
				"KochouNoYume",
				"Hinokami",
				"YoiNoMiya",
				"KokoroMoyase",
				"ShippuArashi",
				"KemonoNoKiba",
				"OngakuFumen",
				"KasumiNoYugen",
				"IwaNoKongo",
				"Toki",
				"HasuNoHyoketsu",
				"KibutsujiNoChi",
				"NineTailsChakra",
				"Atomic",
				"SusanooHand"
			},
			["Auras"] = {
				["LightningCoil"] = {
					["DisplayName"] = "Lightning Coil",
					["Icon"] = "rbxassetid://133126601206935",
					["Multiplier"] = 1.5,
					["Rarity"] = "Common",
					["Price"] = 50
				},
				["Ignis"] = {
					["DisplayName"] = "Ignis",
					["Icon"] = "rbxassetid://130468089498585",
					["Multiplier"] = 2,
					["Rarity"] = "Common",
					["Price"] = 250
				},
				["SageNatureChakra"] = {
					["DisplayName"] = "Sage Nature Chakra",
					["Icon"] = "rbxassetid://90399730628490",
					["Multiplier"] = 2.5,
					["Rarity"] = "Uncommon",
					["Price"] = 1500
				},
				["Midnight"] = {
					["DisplayName"] = "Midnight",
					["Icon"] = "rbxassetid://123506013652731",
					["Multiplier"] = 3,
					["Rarity"] = "Uncommon",
					["Price"] = 10000
				},
				["CurseMarkAwakening"] = {
					["DisplayName"] = "Curse Mark Awakening",
					["Icon"] = "rbxassetid://139570697940884",
					["Multiplier"] = 4,
					["Rarity"] = "Rare",
					["Price"] = 50000
				},
				["NineTailsCloak"] = {
					["DisplayName"] = "Nine Tails Cloak",
					["Icon"] = "rbxassetid://124272492425650",
					["Multiplier"] = 5,
					["Rarity"] = "Rare",
					["Price"] = 250000
				},
				["Armageddon"] = {
					["DisplayName"] = "Armageddon",
					["Icon"] = "rbxassetid://75278628963788",
					["Multiplier"] = 6.5,
					["Rarity"] = "Epic",
					["Price"] = 1250000
				},
				["Saiyan"] = {
					["DisplayName"] = "Saiyan",
					["Icon"] = "rbxassetid://101590607375359",
					["Multiplier"] = 7,
					["Rarity"] = "Epic",
					["Price"] = 400,
					["BossShopItem"] = "Aura_Saiyan"
				},
				["KamuiRift"] = {
					["DisplayName"] = "Kamui Rift",
					["Icon"] = "rbxassetid://98481703443231",
					["Multiplier"] = 8,
					["Rarity"] = "Epic",
					["Price"] = 6000000
				},
				["SusanooGuardian"] = {
					["DisplayName"] = "Susanoo Guardian",
					["Icon"] = "rbxassetid://116569439844603",
					["Multiplier"] = 10,
					["Rarity"] = "Legendary",
					["Price"] = 30000000
				},
				["KuramaChakraMode"] = {
					["DisplayName"] = "Kurama Chakra Mode",
					["Icon"] = "rbxassetid://105590709449614",
					["Multiplier"] = 15,
					["Rarity"] = "Legendary",
					["Price"] = 150000000
				},
				["Kagutsuchi"] = {
					["DisplayName"] = "Kagutsuchi",
					["Icon"] = "rbxassetid://71916351537817",
					["Multiplier"] = 20,
					["Rarity"] = "Legendary",
					["Price"] = 300000000
				},
				["Onibi"] = {
					["DisplayName"] = "Onibi",
					["Icon"] = "rbxassetid://73134675296326",
					["Multiplier"] = 25,
					["Rarity"] = "Legendary",
					["Price"] = 1500000000
				},
				["SandShield"] = {
					["DisplayName"] = "Sand Shield",
					["Icon"] = "rbxassetid://126835157616890",
					["Multiplier"] = 30,
					["Rarity"] = "Legendary",
					["Price"] = 7500000000
				},
				["IceMirror"] = {
					["DisplayName"] = "Ice Mirror",
					["Icon"] = "rbxassetid://116528526193821",
					["Multiplier"] = 35,
					["Rarity"] = "Mythic",
					["Price"] = 35000000000
				},
				["EightGates"] = {
					["DisplayName"] = "Eight Gates",
					["Icon"] = "rbxassetid://120079424135579",
					["Multiplier"] = 45,
					["Rarity"] = "Mythic",
					["Price"] = 175000000000
				},
				["YamiNoHana"] = {
					["DisplayName"] = "Yami no Hana",
					["Icon"] = "rbxassetid://79308220177462",
					["Multiplier"] = 55,
					["Rarity"] = "Mythic",
					["Price"] = 850000000000
				},
				["RinneganSixPaths"] = {
					["DisplayName"] = "Rinnegan Six Paths",
					["Icon"] = "rbxassetid://81836143729510",
					["Multiplier"] = 65,
					["Rarity"] = "Secret",
					["Price"] = 4000000000000
				},
				["YinYangEclipse"] = {
					["DisplayName"] = "Yin-Yang Eclipse",
					["Icon"] = "rbxassetid://80493652390151",
					["Multiplier"] = 80,
					["Rarity"] = "Secret",
					["Price"] = 20000000000000
				},
				["JuubiAwakening"] = {
					["DisplayName"] = "Juubi Awakening",
					["Icon"] = "rbxassetid://103407278878776",
					["Multiplier"] = 100,
					["Rarity"] = "Secret",
					["Price"] = 100000000000000
				},
				["NineTailsChakra"] = {
					["DisplayName"] = "Nine Tails Chakra",
					["Icon"] = "rbxassetid://118218762531542",
					["BestPercent"] = 350,
					["Multiplier"] = 437500,
					["Rarity"] = "Exclusive",
					["Price"] = 399,
					["Robux"] = true,
					["GamePassId"] = 2075992655
				},
				["HakkeshouKaiten"] = {
					["DisplayName"] = "Hakkeshou Kaiten",
					["Icon"] = "rbxassetid://137755584403694",
					["Multiplier"] = 125,
					["Rarity"] = "Secret",
					["Price"] = 200000000000000
				},
				["TsukuyomiBulanMerah"] = {
					["DisplayName"] = "Tsukuyomi Akatsuki",
					["Icon"] = "rbxassetid://78630479981944",
					["Multiplier"] = 450,
					["Rarity"] = "Godly",
					["Price"] = 1.3e19
				},
				["HebiSannin"] = {
					["DisplayName"] = "Hebi Sannin",
					["Icon"] = "rbxassetid://101930189644511",
					["Multiplier"] = 175,
					["Rarity"] = "Godly",
					["Price"] = 5000000000000000
				},
				["KirigakureNoJutsu"] = {
					["DisplayName"] = "Kirigakure",
					["Icon"] = "rbxassetid://133840428907190",
					["Multiplier"] = 250,
					["Rarity"] = "Godly",
					["Price"] = 1.15e17
				},
				["ButterflyMode"] = {
					["DisplayName"] = "Kochou no Mai",
					["Icon"] = "rbxassetid://100155957615981",
					["Multiplier"] = 200,
					["Rarity"] = "Godly",
					["Price"] = 2.3e16
				},
				["YellowFlash"] = {
					["DisplayName"] = "Kiiroi Senkou",
					["Icon"] = "rbxassetid://82379597643170",
					["Multiplier"] = 350,
					["Rarity"] = "Godly",
					["Price"] = 2.7e18
				},
				["MatatabiFlame"] = {
					["DisplayName"] = "Aoi Honoo",
					["Icon"] = "rbxassetid://102545288087542",
					["Multiplier"] = 300,
					["Rarity"] = "Godly",
					["Price"] = 5.7e17
				},
				["ChomeiMist"] = {
					["DisplayName"] = "Nanabi no Kiri",
					["Icon"] = "rbxassetid://85233218047801",
					["Multiplier"] = 150,
					["Rarity"] = "Secret",
					["Price"] = 1000000000000000
				},
				["SuiryuRuten"] = {
					["DisplayName"] = "Suiryuu Ruten",
					["Icon"] = "rbxassetid://139436778900929",
					["Multiplier"] = 1250,
					["Rarity"] = "Divine",
					["Price"] = 1e22
				},
				["Honoikazuchi"] = {
					["DisplayName"] = "Honoikazuchi",
					["Icon"] = "rbxassetid://130423570889723",
					["Multiplier"] = 1750,
					["Rarity"] = "Divine",
					["Price"] = 5e22
				},
				["KokoroMoyase"] = {
					["DisplayName"] = "Kokoro Moyase",
					["Icon"] = "rbxassetid://93135568366532",
					["Multiplier"] = 7500,
					["Rarity"] = "Divine",
					["Price"] = 3e25
				},
				["Hinokami"] = {
					["DisplayName"] = "Hinokami",
					["Icon"] = "rbxassetid://97238630407575",
					["Multiplier"] = 3500,
					["Rarity"] = "Divine",
					["Price"] = 1.5e24
				},
				["KaunNoUmi"] = {
					["DisplayName"] = "Kaun no Umi",
					["Icon"] = "rbxassetid://112558250774882",
					["Multiplier"] = 600,
					["Rarity"] = "Godly",
					["Price"] = 5e20
				},
				["YoiNoMiya"] = {
					["DisplayName"] = "Yoi no Miya",
					["Icon"] = "rbxassetid://105146206605495",
					["Multiplier"] = 5000,
					["Rarity"] = "Divine",
					["Price"] = 7.5e24
				},
				["KochouNoYume"] = {
					["DisplayName"] = "Kochou no Yume",
					["Icon"] = "rbxassetid://116324265774863",
					["Multiplier"] = 2500,
					["Rarity"] = "Divine",
					["Price"] = 2.5e23
				},
				["KoiGokoro"] = {
					["DisplayName"] = "Yurameku Koigokoro",
					["Icon"] = "rbxassetid://140292789376956",
					["Multiplier"] = 900,
					["Rarity"] = "Godly",
					["Price"] = 2.5e21
				},
				["ShippuArashi"] = {
					["DisplayName"] = "Shipp\197\171 Arashi",
					["Icon"] = "rbxassetid://107340339927375",
					["Multiplier"] = 10000,
					["Rarity"] = "Divine",
					["Price"] = 5.6e26
				},
				["KemonoNoKiba"] = {
					["DisplayName"] = "Kemono no Kiba",
					["Icon"] = "rbxassetid://139676128909112",
					["Multiplier"] = 15000,
					["Rarity"] = "Divine",
					["Price"] = 2.8e27
				},
				["OngakuFumen"] = {
					["DisplayName"] = "Ongaku Fumen",
					["Icon"] = "rbxassetid://74862220542771",
					["Multiplier"] = 20000,
					["Rarity"] = "Ascendant",
					["Price"] = 1.1e28
				},
				["KasumiNoYugen"] = {
					["DisplayName"] = "Kasumi no Y\197\171gen",
					["Icon"] = "rbxassetid://86549812308830",
					["Multiplier"] = 30000,
					["Rarity"] = "Ascendant",
					["Price"] = 5.6e28
				},
				["IwaNoKongo"] = {
					["DisplayName"] = "Iwa no Kong\197\141",
					["Icon"] = "rbxassetid://80213599661266",
					["Multiplier"] = 40000,
					["Rarity"] = "Ascendant",
					["Price"] = 2.8e29
				},
				["Toki"] = {
					["DisplayName"] = "T\197\141ki",
					["Icon"] = "rbxassetid://72057978956381",
					["Multiplier"] = 60000,
					["Rarity"] = "Ascendant",
					["Price"] = 1.7e30
				},
				["HasuNoHyoketsu"] = {
					["DisplayName"] = "Hasu no Hy\197\141ketsu",
					["Icon"] = "rbxassetid://123761280922063",
					["Multiplier"] = 85000,
					["Rarity"] = "Ascendant",
					["Price"] = 8.4e30
				},
				["KibutsujiNoChi"] = {
					["DisplayName"] = "Kibutsuji no Chi",
					["Icon"] = "rbxassetid://98369770701102",
					["Multiplier"] = 125000,
					["Rarity"] = "Ascendant",
					["Price"] = 3.4e31
				},
				["Atomic"] = {
					["DisplayName"] = "Atomic",
					["Icon"] = "rbxassetid://111276996335023",
					["BestPercent"] = 125,
					["Multiplier"] = 156250,
					["Rarity"] = "Mythic",
					["Price"] = 1400,
					["BossShopItem"] = "Aura_Atomic"
				},
				["SusanooHand"] = {
					["DisplayName"] = "Susanoo Hand",
					["Icon"] = "rbxassetid://112407540747048",
					["BestPercent"] = 200,
					["Multiplier"] = 250000,
					["Rarity"] = "Secret",
					["Price"] = 4500,
					["BossShopItem"] = "Aura_SusanooHand"
				}
			},
			["BossCoinIcon"] = "rbxassetid://134616972296933"
		},
		["BossConfig"] = {
			["Pool"] = { "Orochimaru", "Pain", "Madara" },
			["Chances"] = { ["Orochimaru"] = 45, ["Pain"] = 35, ["Madara"] = 20 },
			["SpawnInterval"] = 300,
			["ReturnAfter"] = 15,
			["SkipProductId"] = 3729996754,
			["LeaveAfter"] = 300,
			["ResultTime"] = 6,
			["EmptyHealAfter"] = 15,
			["Phase2At"] = 0.5,
			["NoPortalAfterHit"] = 2.5,
			["Balance"] = {
				["PowerPerTenfold"] = 0.25,
				["PowerCurve"] = 0.2,
				["DefensePerTenfold"] = 0.01,
				["MaxDefense"] = 0.15,
				["ExtraFighterHealth"] = 1,
				["FighterLeaveDelay"] = 3,
				["JutsuReference"] = 30,
				["JutsuCurve"] = 0.5,
				["JutsuFull"] = {
					["Rasengan"] = 30,
					["Chidori"] = 35,
					["Katon"] = 40,
					["Amaterasu"] = 50,
					["Suiton"] = 45,
					["Doryuu"] = 42,
					["Housenka"] = 48,
					["Raikiri"] = 40,
					["Hiraishin"] = 43,
					["Rasenshuriken"] = 49,
					["Shinra"] = 30,
					["Mokuton"] = 44,
					["Manda"] = 42,
					["Kirin"] = 50,
					["Hyouton"] = 40,
					["Kamui"] = 40,
					["Kagemane"] = 40.5,
					["SabakuSousou"] = 40.5,
					["Jinton"] = 40.5,
					["Yoton"] = 41,
					["BakutonC1"] = 41,
					["Sawarabi"] = 41.5,
					["Shikigami"] = 41.5,
					["Shakuton"] = 41.5,
					["Ranton"] = 42,
					["Kikaichu"] = 42,
					["Haisekisho"] = 42,
					["Hashoko"] = 42.5,
					["SenEiJashu"] = 72,
					["Chibaku"] = 72,
					["GoukaMekkyaku"] = 84,
					["Bijuudama"] = 75
				}
			},
			["Rewards"] = {
				["Participation"] = { ["Orochimaru"] = 30, ["Pain"] = 40, ["Madara"] = 60 },
				["MaxFromDamage"] = { ["Orochimaru"] = 75, ["Pain"] = 100, ["Madara"] = 125 }
			},
			["Drops"] = {
				["Orochimaru"] = {
					{ ["Type"] = "Aura", ["Name"] = "Saiyan", ["Chance"] = 2 },
					{ ["Type"] = "Jutsu", ["Name"] = "SenEiJashu", ["Chance"] = 0.5 }
				},
				["Pain"] = {
					{ ["Type"] = "Aura", ["Name"] = "Atomic", ["Chance"] = 2 },
					{ ["Type"] = "Jutsu", ["Name"] = "Chibaku", ["Chance"] = 0.5 }
				},
				["Madara"] = {
					{ ["Type"] = "Aura", ["Name"] = "SusanooHand", ["Chance"] = 2 },
					{ ["Type"] = "Jutsu", ["Name"] = "GoukaMekkyaku", ["Chance"] = 0.5 }
				}
			},
			["Bosses"] = {
				["Madara"] = {
					["DisplayName"] = "Uchino Madaro",
					["Folder"] = "BossMadara",
					["VFX"] = "BossMadaraVFX",
					["Model"] = "MadaraSusanooBoss",
					["MainClips"] = "Susanoo",
					["MaxHealth"] = 8000,
					["MaxPower"] = 1.5,
					["HitScale"] = 0.75,
					["RootHeight"] = 14,
					["MoveSpeed"] = 15,
					["TurnSpeed"] = 1.5,
					["KeepDistance"] = 26,
					["RoamRadius"] = 44,
					["HitRadius"] = 9,
					["AttackGap"] = 1.6,
					["FormHeight"] = 44.5,
					["FormHitRadius"] = 16,
					["FormRiseSpeed"] = 40
				},
				["Orochimaru"] = {
					["DisplayName"] = "Orochimon",
					["Folder"] = "BossOrochimaru",
					["VFX"] = "BossOrochimaruVFX",
					["Model"] = "OrochimaruBoss",
					["MainClips"] = "Body",
					["MaxHealth"] = 6000,
					["MaxPower"] = 1.5,
					["HitScale"] = 0.52,
					["RootHeight"] = 13,
					["MoveSpeed"] = 17,
					["TurnSpeed"] = 2,
					["KeepDistance"] = 24,
					["RoamRadius"] = 50,
					["HitRadius"] = 8,
					["AttackGap"] = 1.8
				},
				["Pain"] = {
					["DisplayName"] = "Pein",
					["Folder"] = "BossPain",
					["VFX"] = "BossPainVFX",
					["Model"] = "PainBoss",
					["MainClips"] = "Body",
					["MaxHealth"] = 7000,
					["MaxPower"] = 1.5,
					["HitScale"] = 0.63,
					["RootHeight"] = 13,
					["MoveSpeed"] = 14,
					["TurnSpeed"] = 2,
					["KeepDistance"] = 26,
					["RoamRadius"] = 46,
					["HitRadius"] = 8,
					["AttackGap"] = 1.8
				}
			}
		},
		["BossDrops"] = { ["Colors"] = { ["Aura"] = Color3.fromRGB(180, 80, 255), ["Jutsu"] = Color3.fromRGB(255, 194, 26) } },
		["BossMadaraKit"] = {
			["IntroTime"] = 4.5,
			["FormStaysFrom"] = 2,
			["FormTime"] = 1.4,
			["UnformTime"] = 1,
			["PhaseTime"] = 3,
			["DeathTime"] = 5.5,
			["LeaveTime"] = 3,
			["Attacks"] = {
				["ChakraSlash"] = { ["Phase"] = 2, ["Form"] = true, ["Weight"] = 4, ["Cooldown"] = 8, ["MaxRange"] = 68 },
				["TwinSlam"] = { ["Phase"] = 2, ["Form"] = true, ["Weight"] = 3, ["Cooldown"] = 10, ["MaxRange"] = 96 },
				["GoukaMekkyaku"] = { ["Weight"] = 4, ["Cooldown"] = 8, ["MaxRange"] = 84 },
				["YasakaMagatama"] = { ["Phase"] = 2, ["Form"] = true, ["Weight"] = 3, ["Cooldown"] = 12, ["MinRange"] = 18 },
				["ShinraTensei"] = { ["Weight"] = 5, ["Cooldown"] = 8, ["MaxRange"] = 30 },
				["TengaiShinsei"] = { ["Weight"] = 3, ["Cooldown"] = 18 }
			},
			["PhaseColor"] = {
				{ ["body"] = Color3.fromRGB(0, 31, 96), ["aura"] = Color3.fromRGB(43, 43, 170) },
				{ ["body"] = Color3.fromRGB(74, 0, 132), ["aura"] = Color3.fromRGB(150, 40, 230) }
			}
		},
		["BossShopConfig"] = {
			["Currency"] = { ["Attribute"] = "BossCoins", ["DisplayName"] = "Boss Coins", ["Icon"] = "rbxassetid://134616972296933" },
			["PlaceholderImage"] = "rbxasset://textures/ui/GuiImagePlaceholder.png",
			["CloseDistancePadding"] = 4,
			["BuyCooldown"] = 0.3,
			["Tabs"] = {
				{
					["Name"] = "Genin",
					["Color"] = Color3.fromRGB(83, 214, 62),
					["Items"] = {
						{
							["Id"] = "Potion_Chakra2x_Genin",
							["Name"] = "x2 Chakra (10m)",
							["Price"] = 100,
							["Image"] = "rbxassetid://117778143928738",
							["Type"] = "Potion",
							["Boost"] = "ChakraBoost",
							["Value"] = 2,
							["Description"] = "Doubles all the chakra you earn for 10 minutes. Starts right away.",
							["Stat"] = "x2 CHAKRA FOR 10 MIN",
							["OneTime"] = false,
							["Duration"] = 600
						},
						{
							["Id"] = "Potion_Wins2x_Genin",
							["Name"] = "x2 Wins (10m)",
							["Price"] = 110,
							["Image"] = "rbxassetid://113944145856251",
							["Type"] = "Potion",
							["Boost"] = "WinsBoost",
							["Value"] = 2,
							["Description"] = "Doubles the wins you get from stage win pads for 10 minutes. Starts right away.",
							["Stat"] = "x2 WINS FOR 10 MIN",
							["OneTime"] = false,
							["Duration"] = 600
						},
						{
							["Id"] = "Potion_Damage2x_Genin",
							["Name"] = "x2 Damage (10m)",
							["Price"] = 80,
							["Image"] = "rbxassetid://128492907521200",
							["Type"] = "Potion",
							["Boost"] = "DamageBoost",
							["Value"] = 2,
							["Description"] = "Doubles the damage of all your attacks for 10 minutes. Stacks with the x2 Damage gamepass.",
							["Stat"] = "x2 DAMAGE FOR 10 MIN",
							["OneTime"] = false,
							["Duration"] = 600
						},
						{
							["Id"] = "Potion_Damage2x_30m",
							["Name"] = "x2 Damage (30m)",
							["Price"] = 200,
							["Image"] = "rbxassetid://128492907521200",
							["Type"] = "Potion",
							["Boost"] = "DamageBoost",
							["Value"] = 2,
							["Description"] = "Doubles the damage of all your attacks for 30 minutes. Stacks with the x2 Damage gamepass.",
							["Stat"] = "x2 DAMAGE FOR 30 MIN",
							["OneTime"] = false,
							["Duration"] = 1800
						}
					}
				},
				{
					["Name"] = "Jonin",
					["Color"] = Color3.fromRGB(46, 140, 255),
					["Items"] = {
						{
							["Id"] = "Jutsu_SenEiJashu",
							["Name"] = "Sen\'ei Jashu",
							["Price"] = 500,
							["Image"] = "rbxassetid://131441064999007",
							["Type"] = "Jutsu",
							["Jutsu"] = "SenEiJashu",
							["Description"] = "Orochimon\'s jutsu. Six giant snakes shoot out of your sleeve and bite six enemies at once.",
							["Stat"] = "x2.5K CHAKRA",
							["OneTime"] = true
						},
						{
							["Id"] = "Aura_Saiyan",
							["Name"] = "Saiyan",
							["Price"] = 400,
							["Image"] = "rbxassetid://101590607375359",
							["Type"] = "Aura",
							["Aura"] = "Saiyan",
							["Description"] = "A golden power-up aura that bursts around your whole body.",
							["Stat"] = "x5.5 CHAKRA",
							["OneTime"] = true
						},
						{
							["Id"] = "Potion_Chakra2x_Jonin",
							["Name"] = "x2 Chakra (30m)",
							["Price"] = 250,
							["Image"] = "rbxassetid://117778143928738",
							["Type"] = "Potion",
							["Boost"] = "ChakraBoost",
							["Value"] = 2,
							["Description"] = "Doubles all the chakra you earn for 30 minutes. Starts right away.",
							["Stat"] = "x2 CHAKRA FOR 30 MIN",
							["OneTime"] = false,
							["Duration"] = 1800
						},
						{
							["Id"] = "Potion_Wins2x_Jonin",
							["Name"] = "x2 Wins (30m)",
							["Price"] = 280,
							["Image"] = "rbxassetid://113944145856251",
							["Type"] = "Potion",
							["Boost"] = "WinsBoost",
							["Value"] = 2,
							["Description"] = "Doubles the wins you get from stage win pads for 30 minutes. Starts right away.",
							["Stat"] = "x2 WINS FOR 30 MIN",
							["OneTime"] = false,
							["Duration"] = 1800
						},
						{
							["Id"] = "Potion_Chakra3x_1h",
							["Name"] = "x3 Chakra (1h)",
							["Price"] = 950,
							["Image"] = "rbxassetid://117778143928738",
							["Type"] = "Potion",
							["Boost"] = "ChakraBoost",
							["Value"] = 3,
							["Description"] = "Triples all the chakra you earn for 1 hour. Starts right away.",
							["Stat"] = "x3 CHAKRA FOR 1 HOUR",
							["OneTime"] = false,
							["Duration"] = 3600
						},
						{
							["Id"] = "Potion_Wins3x_1h",
							["Name"] = "x3 Wins (1h)",
							["Price"] = 1050,
							["Image"] = "rbxassetid://113944145856251",
							["Type"] = "Potion",
							["Boost"] = "WinsBoost",
							["Value"] = 3,
							["Description"] = "Triples the wins you get from stage win pads for 1 hour. Starts right away.",
							["Stat"] = "x3 WINS FOR 1 HOUR",
							["OneTime"] = false,
							["Duration"] = 3600
						}
					}
				},
				{
					["Name"] = "Kage",
					["Color"] = Color3.fromRGB(160, 60, 235),
					["Items"] = {
						{
							["Id"] = "Jutsu_Chibaku",
							["Name"] = "Chibaku Tensei",
							["Price"] = 1500,
							["Image"] = "rbxassetid://113394304710186",
							["Type"] = "Jutsu",
							["Jutsu"] = "Chibaku",
							["Description"] = "Pein\'s jutsu: 125% Chakra of your best jutsu! A black orb drags everyone in, crushes them, then blows them away.",
							["Stat"] = "x75B CHAKRA (125% OF YOUR BEST JUTSU)",
							["OneTime"] = true
						},
						{
							["Id"] = "PetSlot_1",
							["Name"] = "+1 Pet Equip",
							["Price"] = 1500,
							["Image"] = "rbxassetid://82179706325225",
							["Type"] = "PetSlot",
							["Slots"] = 1,
							["Description"] = "Equip one more pet at the same time. Your pets follow you everywhere.",
							["Stat"] = "+1 PET EQUIP",
							["OneTime"] = true
						},
						{
							["Id"] = "TaijutsuLucky_3",
							["Name"] = "3x Lucky Roll",
							["Price"] = 1250,
							["Image"] = "rbxassetid://106029504005131",
							["Type"] = "TaijutsuLucky",
							["Amount"] = 3,
							["Description"] = "3 Lucky Rolls for the Taijutsu Roll (Rock Lee). Lucky Rolls have better odds for rare styles!",
							["Stat"] = "+3 TAIJUTSU LUCKY ROLLS",
							["OneTime"] = false
						},
						{
							["Id"] = "GoldenRoll_3",
							["Name"] = "3x Golden Roll",
							["Price"] = 1500,
							["Image"] = "rbxassetid://105405993249403",
							["Type"] = "BreathingLucky",
							["Amount"] = 3,
							["Description"] = "3 Golden Rolls for the Breathing Roll. Golden Rolls have better odds for rare breathing styles!",
							["Stat"] = "+3 GOLDEN BREATHING ROLLS",
							["OneTime"] = false
						},
						{
							["Id"] = "Aura_Atomic",
							["Name"] = "Atomic",
							["Price"] = 1400,
							["Image"] = "rbxassetid://111276996335023",
							["Type"] = "Aura",
							["Aura"] = "Atomic",
							["Description"] = "125% Chakra of your best aura! Glowing energy beams spin around you like an atom.",
							["Stat"] = "125% OF YOUR BEST AURA",
							["OneTime"] = true
						},
						{
							["Id"] = "Pet_SandTanuki",
							["Name"] = "Sand Tanuki",
							["Price"] = 2500,
							["Image"] = "rbxassetid://95282986067451",
							["Type"] = "Pet",
							["Pet"] = "Boss_SandTanuki",
							["Description"] = "A LEGENDARY pet! The giant sand tanuki follows you around: 150% Chakra of the best pet you own.",
							["Stat"] = "150% OF YOUR BEST PET",
							["StatColor"] = Color3.fromRGB(255, 200, 40),
							["OneTime"] = false
						}
					}
				},
				{
					["Name"] = "Mythical",
					["Color"] = Color3.fromRGB(255, 92, 190),
					["Gradient"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 200)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 140, 120)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 210, 60))}),
					["Items"] = {
						{
							["Id"] = "Jutsu_GoukaMekkyaku",
							["Name"] = "Gouka Mekkyaku",
							["Price"] = 5000,
							["Image"] = "rbxassetid://138290771909221",
							["Type"] = "Jutsu",
							["Jutsu"] = "GoukaMekkyaku",
							["Description"] = "Uchino Madaro\'s fire jutsu: 200% Chakra of your best jutsu! A huge wall of fire rolls over the ground and keeps burning.",
							["Stat"] = "x120B CHAKRA (200% OF YOUR BEST JUTSU)",
							["OneTime"] = true
						},
						{
							["Id"] = "Aura_SusanooHand",
							["Name"] = "Susanoo Hand",
							["Price"] = 4500,
							["Image"] = "rbxassetid://112407540747048",
							["Type"] = "Aura",
							["Aura"] = "SusanooHand",
							["Description"] = "200% Chakra of your best aura! Ghostly Susanoo flames cover your body and hands.",
							["Stat"] = "200% OF YOUR BEST AURA",
							["OneTime"] = true
						}
					}
				},
				{
					["Name"] = "Coins",
					["Color"] = Color3.fromRGB(255, 170, 30),
					["Items"] = {
						{
							["Id"] = "Coins_Small",
							["Name"] = "Coin Pouch",
							["ProductId"] = 3729659927,
							["Image"] = "rbxassetid://131721219168531",
							["Type"] = "Coins",
							["Description"] = "A small pouch of Boss Coins. Spend them on auras, jutsu and potions.",
							["Stat"] = "+100 BOSS COINS",
							["OneTime"] = false,
							["Amount"] = 100
						},
						{
							["Id"] = "Coins_Medium",
							["Name"] = "Coin Chest",
							["ProductId"] = 3729660459,
							["Image"] = "rbxassetid://104470984556050",
							["Type"] = "Coins",
							["Description"] = "A chest full of Boss Coins. Spend them on auras, jutsu and potions.",
							["Stat"] = "+500 BOSS COINS",
							["OneTime"] = false,
							["Amount"] = 500
						},
						{
							["Id"] = "Coins_Large",
							["Name"] = "Coin Vault",
							["ProductId"] = 3729660732,
							["Image"] = "rbxassetid://129811379052104",
							["Type"] = "Coins",
							["Description"] = "A whole vault of Boss Coins. Spend them on auras, jutsu and potions.",
							["Stat"] = "+1,500 BOSS COINS",
							["OneTime"] = false,
							["Amount"] = 1500
						}
					}
				}
			}
		},
		["BreathingConfig"] = {
			["Styles"] = {
				["Water"] = { ["Rarity"] = "Common", ["DisplayName"] = "Water Breathing", ["Element"] = Color3.fromRGB(60, 150, 255) },
				["Wind"] = { ["Rarity"] = "Uncommon", ["DisplayName"] = "Wind Breathing", ["Element"] = Color3.fromRGB(80, 225, 140) },
				["Mist"] = { ["Rarity"] = "Rare", ["DisplayName"] = "Mist Breathing", ["Element"] = Color3.fromRGB(200, 225, 235) },
				["Flame"] = { ["Rarity"] = "Epic", ["DisplayName"] = "Flame Breathing", ["Element"] = Color3.fromRGB(255, 100, 40) },
				["Thunder"] = {
					["Rarity"] = "Legendary",
					["DisplayName"] = "Thunder Breathing",
					["Element"] = Color3.fromRGB(255, 220, 60)
				},
				["Sun"] = {
					["Rarity"] = "Legendary",
					["DisplayName"] = "Sun Breathing",
					["Element"] = Color3.fromRGB(255, 170, 30),
					["Rollable"] = false
				}
			},
			["Combat"] = {
				["Water"] = {
					["BladeColor"] = Color3.fromRGB(30, 95, 200),
					["TrailColor"] = Color3.fromRGB(110, 200, 255),
					["SplashColor"] = Color3.fromRGB(80, 170, 255),
					["HoldAnim"] = "Hold",
					["FX"] = "Water",
					["WaterLook"] = "Textured",
					["Sounds"] = {
						["Swing"] = { "Breathing.Water.Swing1", "Breathing.Water.Swing2", "Breathing.Water.SwingRing" },
						["WaterSwing"] = { "Breathing.Water.WaterWhoosh1", "Breathing.Water.WaterWhoosh2", "Breathing.Water.WaterWhoosh3" },
						["Hit"] = { "Breathing.Water.CutHit1", "Breathing.Water.CutHit2", "Breathing.Water.CutHit3", "Breathing.Water.CutHit4" },
						["FinisherHit"] = { "Breathing.Water.FinisherCut", "Breathing.Water.FinisherCut2" },
						["FinisherSwing"] = "Breathing.Water.FinisherSlash"
					},
					["FinisherRest"] = 0.35,
					["ComboWindow"] = 0.9,
					["Hits"] = {
						{
							["Anim"] = "Slash1",
							["HitTime"] = 0.18,
							["ChainAt"] = 0.3,
							["Speed"] = 1.1,
							["Damage"] = 8,
							["Range"] = 8,
							["Arc"] = 0.2,
							["Push"] = 6,
							["Lunge"] = 7,
							["Slash"] = { 60, -60, 40 }
						},
						{
							["Anim"] = "Slash2",
							["HitTime"] = 0.16,
							["ChainAt"] = 0.28,
							["Speed"] = 1.1,
							["Damage"] = 8,
							["Range"] = 8,
							["Arc"] = 0.2,
							["Push"] = 6,
							["Lunge"] = 7,
							["Slash"] = { -60, 60, 40 }
						},
						{
							["Anim"] = "Slash3",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.34,
							["Speed"] = 1.1,
							["Damage"] = 10,
							["Range"] = 9,
							["Arc"] = -0.1,
							["Push"] = 10,
							["Lunge"] = 8,
							["Slash"] = { 100, -100, 0 }
						},
						{
							["Anim"] = "Slash4",
							["HitTime"] = 0.19,
							["ChainAt"] = 0.36,
							["Speed"] = 1,
							["Damage"] = 12,
							["Range"] = 10,
							["Arc"] = 0.55,
							["Push"] = 16,
							["Lunge"] = 14,
							["Thrust"] = true
						},
						{
							["Anim"] = "Slash5",
							["HitTime"] = 0.3,
							["ChainAt"] = 0.6,
							["Speed"] = 1,
							["Damage"] = 20,
							["Range"] = 10,
							["Arc"] = 0.1,
							["Push"] = 22,
							["Lift"] = 8,
							["Lunge"] = 8,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Slash"] = { 85, -45, 90 }
						}
					},
					["Skills"] = {
						{
							["Name"] = "ConstantFlux",
							["DisplayName"] = "Tenth Form: Constant Flux",
							["Short"] = "Seisei Ruten",
							["Icon"] = "rbxassetid://117598778549445",
							["Key"] = Enum.KeyCode.Z,
							["GamepadKey"] = Enum.KeyCode.ButtonL1,
							["Cooldown"] = 12,
							["Dash"] = 30,
							["DashTime"] = 0.8,
							["Weave"] = 2.2,
							["Width"] = 7,
							["Through"] = true,
							["Damage"] = 40,
							["Ticks"] = 3,
							["Push"] = 26,
							["Lift"] = 16,
							["Knockdown"] = 0.8,
							["Slashes"] = { 1, 2, 3, 1, 2 },
							["EndAnim"] = 5,
							["Dragon"] = true,
							["Sounds"] = { ["Start"] = "Jutsu.NejireUzu.Cast", ["End"] = "Jutsu.NejireUzu.Impact" }
						}
					}
				},
				["Thunder"] = {
					["BladeColor"] = Color3.fromRGB(255, 200, 35),
					["TrailColor"] = Color3.fromRGB(255, 245, 170),
					["CutColor"] = Color3.fromRGB(255, 225, 70),
					["HoldAnim"] = "Hold",
					["HoldMoveAnim"] = "HoldUpper",
					["Iai"] = true,
					["SheatheAfter"] = 0.45,
					["FinisherRest"] = 0.5,
					["ComboWindow"] = 0.9,
					["FX"] = "Thunder",
					["Sounds"] = {
						["Swing"] = { "Breathing.Thunder.Zap1", "Breathing.Thunder.Zap2", "Breathing.Thunder.Zap3" },
						["SwingExtra"] = { "Breathing.Thunder.Crack1", "Breathing.Thunder.Crack2", "Breathing.Thunder.Crack3" },
						["WaterSwing"] = { "Breathing.Water.Swing1", "Breathing.Water.Swing2" },
						["Hit"] = { "Breathing.Water.CutHit1", "Breathing.Water.CutHit2", "Breathing.Water.CutHit3", "Breathing.Water.CutHit4" },
						["FinisherSwing"] = "Breathing.Thunder.Thunderclap",
						["FinisherHit"] = "Breathing.Thunder.Boom",
						["Sheathe"] = "Breathing.Thunder.Sheathe"
					},
					["Hits"] = {
						{
							["Anim"] = "Slash1",
							["HitTime"] = 0.08,
							["ChainAt"] = 0.28,
							["Damage"] = 10,
							["Range"] = 8,
							["Arc"] = 0.1,
							["Push"] = 6,
							["Dash"] = 9,
							["DashTime"] = 0.07,
							["Slash"] = { -100, 100, 0, 0 }
						},
						{
							["Anim"] = "Slash2",
							["HitTime"] = 0.08,
							["ChainAt"] = 0.28,
							["Damage"] = 10,
							["Range"] = 8,
							["Arc"] = 0.1,
							["Push"] = 6,
							["Dash"] = 9,
							["DashTime"] = 0.07,
							["Slash"] = { -80, 80, 35, 0 }
						},
						{
							["Anim"] = "Slash3",
							["HitTime"] = 0.13,
							["ChainAt"] = 0.32,
							["Damage"] = 12,
							["Range"] = 8.5,
							["Arc"] = 0.1,
							["Push"] = 8,
							["Dash"] = 10,
							["DashTime"] = 0.09,
							["DashDelay"] = 0.03,
							["Slash"] = { -80, 80, -40, 0.4 }
						},
						{
							["Anim"] = "Slash4",
							["HitTime"] = 0.08,
							["ChainAt"] = 0.28,
							["Damage"] = 14,
							["Range"] = 8.5,
							["Arc"] = -0.1,
							["Push"] = 10,
							["Dash"] = 10,
							["DashTime"] = 0.07,
							["Slash"] = { -100, 100, 0, -1.1 }
						},
						{
							["Anim"] = "Slash5",
							["HitTime"] = 0.18,
							["ChainAt"] = 0.62,
							["Damage"] = 28,
							["Range"] = 6,
							["Width"] = 5,
							["Push"] = 24,
							["Lift"] = 8,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Dash"] = 24,
							["DashTime"] = 0.08,
							["DashDelay"] = 0.1
						}
					},
					["Skills"] = {
						{
							["Name"] = "ThunderSwarm",
							["DisplayName"] = "Third Form: Thunder Swarm",
							["Short"] = "Shubun Seirai",
							["Icon"] = "rbxassetid://122787934863070",
							["Key"] = Enum.KeyCode.Z,
							["GamepadKey"] = Enum.KeyCode.ButtonL1,
							["Cooldown"] = 10,
							["Dash"] = 0,
							["DashTime"] = 0.9,
							["Spin"] = 2,
							["Radius"] = 10,
							["Damage"] = 40,
							["Ticks"] = 5,
							["Push"] = 22,
							["Lift"] = 12,
							["Knockdown"] = 0.7,
							["Slashes"] = { 1, 2, 3, 4, 1, 2 },
							["EndAnim"] = 4,
							["Swarm"] = true,
							["Sounds"] = { ["Start"] = "Breathing.Thunder.Thunderclap", ["End"] = "Breathing.Thunder.Boom" }
						}
					}
				},
				["Wind"] = {
					["BladeColor"] = Color3.fromRGB(60, 200, 110),
					["TrailColor"] = Color3.fromRGB(235, 255, 170),
					["CutColor"] = Color3.fromRGB(170, 255, 70),
					["HoldAnim"] = "Hold",
					["HoldMoveAnim"] = "HoldUpper",
					["FinisherRest"] = 0.45,
					["ComboWindow"] = 0.9,
					["FX"] = "Wind",
					["Sounds"] = {
						["Swing"] = { "Breathing.Wind.Slash1", "Breathing.Wind.Slash2", "Breathing.Wind.Slash3" },
						["WaterSwing"] = { "Breathing.Wind.Gust1", "Breathing.Wind.Gust2" },
						["Hit"] = { "Breathing.Water.CutHit1", "Breathing.Water.CutHit2", "Breathing.Water.CutHit3", "Breathing.Water.CutHit4" },
						["FinisherSwing"] = "Breathing.Wind.Tornado",
						["FinisherHit"] = "Breathing.Wind.Blast"
					},
					["Hits"] = {
						{
							["Anim"] = "Slash1",
							["HitTime"] = 0.15,
							["ChainAt"] = 0.3,
							["Speed"] = 1.15,
							["Damage"] = 9,
							["Range"] = 8.5,
							["Arc"] = 0.2,
							["Push"] = 8,
							["Lunge"] = 8,
							["Slash"] = { 60, -60, 40 }
						},
						{
							["Anim"] = "Slash2",
							["HitTime"] = 0.15,
							["ChainAt"] = 0.3,
							["Speed"] = 1.15,
							["Damage"] = 9,
							["Range"] = 8.5,
							["Arc"] = 0.2,
							["Push"] = 8,
							["Lunge"] = 8,
							["Slash"] = { -60, 60, 40 }
						},
						{
							["Anim"] = "Slash3",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.36,
							["Damage"] = 11,
							["Range"] = 9,
							["Arc"] = -1,
							["Push"] = 12,
							["Lunge"] = 4,
							["Spin"] = true,
							["Slash"] = { -180, 180, 0 }
						},
						{
							["Anim"] = "Slash4",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.4,
							["Damage"] = 13,
							["Range"] = 18,
							["Width"] = 2.5,
							["Dash"] = 0,
							["Push"] = 14,
							["Projectile"] = true
						},
						{
							["Anim"] = "Slash5",
							["HitTime"] = 0.47,
							["ChainAt"] = 0.7,
							["Damage"] = 24,
							["Range"] = 5,
							["Width"] = 4.5,
							["Dash"] = 16,
							["DashTime"] = 0.35,
							["DashDelay"] = 0.1,
							["Push"] = 10,
							["Lift"] = 18,
							["Knockdown"] = 0.7,
							["Finisher"] = true,
							["Drill"] = true
						}
					},
					["Skills"] = {
						{
							["Name"] = "DustWhirlwindCutter",
							["DisplayName"] = "First Form: Dust Whirlwind Cutter",
							["Short"] = "Jin Senpu",
							["Icon"] = "rbxassetid://82108591820682",
							["Key"] = Enum.KeyCode.Z,
							["GamepadKey"] = Enum.KeyCode.ButtonL1,
							["Cooldown"] = 10,
							["Dash"] = 26,
							["DashTime"] = 0.5,
							["Weave"] = 0,
							["Width"] = 5.5,
							["Damage"] = 34,
							["Ticks"] = 4,
							["Push"] = 18,
							["Lift"] = 20,
							["Knockdown"] = 0.8,
							["Slashes"] = { 1, 2, 1, 2 },
							["EndAnim"] = 3,
							["Whirlwind"] = true,
							["Sounds"] = { ["Start"] = "Breathing.Wind.Tornado", ["End"] = "Breathing.Wind.Blast" }
						}
					}
				},
				["Flame"] = {
					["BladeColor"] = Color3.fromRGB(230, 70, 20),
					["TrailColor"] = Color3.fromRGB(255, 200, 60),
					["CutColor"] = Color3.fromRGB(255, 140, 30),
					["HoldAnim"] = "Hold",
					["FinisherRest"] = 0.5,
					["ComboWindow"] = 0.9,
					["FX"] = "Flame",
					["Sounds"] = {
						["Swing"] = { "Breathing.Water.Swing1", "Breathing.Water.Swing2" },
						["WaterSwing"] = "Breathing.Flame.Blaze",
						["Hit"] = { "Breathing.Water.CutHit1", "Breathing.Water.CutHit2", "Breathing.Water.CutHit3", "Breathing.Water.CutHit4" },
						["FinisherSwing"] = "Breathing.Flame.FlameBurst",
						["FinisherHit"] = "Breathing.Flame.Explosion"
					},
					["Hits"] = {
						{
							["Anim"] = "Slash1",
							["HitTime"] = 0.18,
							["ChainAt"] = 0.32,
							["Speed"] = 1.05,
							["Damage"] = 12,
							["Range"] = 9,
							["Arc"] = 0.2,
							["Push"] = 8,
							["Lunge"] = 7,
							["Slash"] = { 60, -60, 40 }
						},
						{
							["Anim"] = "Slash2",
							["HitTime"] = 0.16,
							["ChainAt"] = 0.3,
							["Speed"] = 1.05,
							["Damage"] = 12,
							["Range"] = 9,
							["Arc"] = 0.2,
							["Push"] = 8,
							["Lunge"] = 7,
							["Slash"] = { -60, 60, 40 }
						},
						{
							["Anim"] = "Slash3",
							["HitTime"] = 0.15,
							["ChainAt"] = 0.36,
							["Damage"] = 14,
							["Range"] = 9,
							["Arc"] = -0.2,
							["Push"] = 6,
							["Lift"] = 14,
							["Lunge"] = 6,
							["Slash"] = { -170, 175, 90, 1.6, 55 },
							["Ring"] = true
						},
						{
							["Anim"] = "Slash4",
							["HitTime"] = 0.3,
							["ChainAt"] = 0.55,
							["Damage"] = 17,
							["Range"] = 10,
							["Arc"] = 0.3,
							["Push"] = 12,
							["Lunge"] = 9,
							["Slash"] = { 120, -50, 90 },
							["Burst"] = true
						},
						{
							["Anim"] = "Slash5",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.62,
							["Damage"] = 32,
							["Range"] = 6,
							["Width"] = 4.5,
							["Push"] = 22,
							["Lift"] = 8,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Dash"] = 18,
							["DashTime"] = 0.12,
							["DashDelay"] = 0.08,
							["Slash"] = { -100, 100, 0 }
						}
					},
					["Skills"] = {
						{
							["Name"] = "FlameTiger",
							["DisplayName"] = "Fifth Form: Flame Tiger",
							["Short"] = "Enko",
							["Icon"] = "rbxassetid://101046866170303",
							["Key"] = Enum.KeyCode.Z,
							["GamepadKey"] = Enum.KeyCode.ButtonL1,
							["Cooldown"] = 10,
							["Dash"] = 22,
							["DashTime"] = 0.75,
							["Leap"] = 7,
							["Weave"] = 0,
							["Reach"] = 8,
							["BlastRadius"] = 8,
							["Width"] = 6,
							["Damage"] = 98,
							["Ticks"] = 2,
							["Push"] = 24,
							["Lift"] = 18,
							["Knockdown"] = 0.9,
							["Slashes"] = { 3 },
							["EndAnim"] = 4,
							["Tiger"] = true,
							["TigerScale"] = 1.1,
							["Sounds"] = {
								["Start"] = "Breathing.Flame.Roar",
								["Roar"] = { "Breathing.Flame.TigerRoar1", "Breathing.Flame.TigerRoar2" },
								["End"] = "Breathing.Flame.Explosion"
							}
						}
					}
				},
				["Mist"] = {
					["BladeColor"] = Color3.fromRGB(190, 215, 220),
					["TrailColor"] = Color3.fromRGB(240, 248, 255),
					["CutColor"] = Color3.fromRGB(225, 240, 250),
					["HoldAnim"] = "Hold",
					["FinisherRest"] = 0.45,
					["ComboWindow"] = 0.9,
					["FX"] = "Mist",
					["Sounds"] = {
						["Swing"] = { "Breathing.Mist.Swish1", "Breathing.Mist.Swish2" },
						["WaterSwing"] = { "Breathing.Mist.Airy" },
						["Hit"] = { "Breathing.Water.CutHit1", "Breathing.Water.CutHit2", "Breathing.Water.CutHit3", "Breathing.Water.CutHit4" },
						["FinisherSwing"] = "Breathing.Mist.Vanish",
						["FinisherHit"] = { "Breathing.Water.FinisherCut", "Breathing.Water.FinisherCut2" }
					},
					["Hits"] = {
						{
							["Anim"] = "Slash1",
							["HitTime"] = 0.17,
							["ChainAt"] = 0.3,
							["Speed"] = 1.1,
							["Damage"] = 12,
							["Range"] = 11,
							["Arc"] = 0.55,
							["Push"] = 10,
							["Lunge"] = 14,
							["Thrust"] = true
						},
						{
							["Anim"] = "Slash2",
							["HitTime"] = 0.16,
							["ChainAt"] = 0.3,
							["Speed"] = 1.15,
							["Damage"] = 13,
							["Range"] = 9,
							["Arc"] = 0.2,
							["Push"] = 6,
							["Lunge"] = 7,
							["Slash"] = { 60, -60, 40 },
							["Flurry"] = 5
						},
						{
							["Anim"] = "Slash3",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.36,
							["Damage"] = 14,
							["Range"] = 9,
							["Arc"] = -1,
							["Push"] = 12,
							["Lunge"] = 4,
							["Spin"] = true,
							["Slash"] = { -180, 180, 0 }
						},
						{
							["Anim"] = "Slash4",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.36,
							["Damage"] = 16,
							["Range"] = 8,
							["Width"] = 4,
							["Push"] = 8,
							["Dash"] = 9,
							["DashTime"] = 0.14,
							["DashDelay"] = 0.04,
							["Slash"] = { -60, 60, 40 },
							["Flurry"] = 4
						},
						{
							["Anim"] = "Slash5",
							["HitTime"] = 0.3,
							["ChainAt"] = 0.66,
							["Damage"] = 32,
							["Range"] = 6,
							["Width"] = 4.5,
							["Push"] = 20,
							["Lift"] = 6,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Dash"] = 18,
							["DashTime"] = 0.22,
							["DashDelay"] = 0.06,
							["Vanish"] = true,
							["Slash"] = { -110, 110, 0 }
						}
					},
					["Skills"] = {
						{
							["Name"] = "LunarDispersingMist",
							["DisplayName"] = "Sixth Form: Lunar Dispersing Mist",
							["Short"] = "Tsuki no Kasho",
							["Icon"] = "rbxassetid://119499140984638",
							["Key"] = Enum.KeyCode.Z,
							["GamepadKey"] = Enum.KeyCode.ButtonL1,
							["Cooldown"] = 10,
							["Dash"] = 30,
							["DashTime"] = 0.3,
							["EndDelay"] = 0.45,
							["Afterimages"] = 4,
							["Weave"] = 0,
							["Width"] = 5,
							["Reach"] = 5,
							["Damage"] = 38,
							["Ticks"] = 4,
							["Push"] = 8,
							["Lift"] = 28,
							["Knockdown"] = 1,
							["Slashes"] = {},
							["EndAnim"] = 5,
							["EndFx"] = false,
							["TurnBack"] = true,
							["Lunar"] = true,
							["MoonRadius"] = 9,
							["Sounds"] = { ["Start"] = "Breathing.Mist.SkillStart", ["End"] = "Breathing.Mist.SkillEnd" }
						}
					}
				},
				["Sun"] = {
					["BladeColor"] = Color3.fromRGB(28, 24, 24),
					["TrailColor"] = Color3.fromRGB(255, 220, 90),
					["CutColor"] = Color3.fromRGB(255, 170, 30),
					["HoldAnim"] = "Hold",
					["FinisherRest"] = 0.45,
					["ComboWindow"] = 0.9,
					["FX"] = "Sun",
					["Sounds"] = {
						["Swing"] = "Breathing.Sun.Slash",
						["Hit"] = "Breathing.Sun.Hit",
						["FinisherSwing"] = "Breathing.Sun.Slash",
						["FinisherHit"] = "Breathing.Sun.Hit"
					},
					["Hits"] = {
						{
							["Anim"] = "Slash1",
							["HitTime"] = 0.16,
							["ChainAt"] = 0.3,
							["Speed"] = 1.1,
							["Damage"] = 13,
							["Range"] = 9,
							["Arc"] = 0.1,
							["Push"] = 8,
							["Lunge"] = 7,
							["Slash"] = { 115, -115, 12, -0.2 }
						},
						{
							["Anim"] = "Slash2",
							["HitTime"] = 0.16,
							["ChainAt"] = 0.3,
							["Speed"] = 1.1,
							["Damage"] = 13,
							["Range"] = 9,
							["Arc"] = 0.15,
							["Push"] = 8,
							["Lift"] = 6,
							["Lunge"] = 7,
							["Slash"] = { -90, 105, -48, 0.5 }
						},
						{
							["Anim"] = "Slash3",
							["HitTime"] = 0.15,
							["ChainAt"] = 0.38,
							["Damage"] = 15,
							["Range"] = 9,
							["Arc"] = -1,
							["Push"] = 8,
							["Lift"] = 14,
							["Lunge"] = 4,
							["Spiral"] = true
						},
						{
							["Anim"] = "Slash4",
							["HitTime"] = 0.28,
							["ChainAt"] = 0.55,
							["Damage"] = 18,
							["Range"] = 10,
							["Arc"] = 0.3,
							["Push"] = 12,
							["Lunge"] = 9,
							["Slash"] = { 125, -40, 90, 0.4 },
							["Flare"] = true
						},
						{
							["Anim"] = "Slash5",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.62,
							["Damage"] = 34,
							["Range"] = 6,
							["Width"] = 4.5,
							["Push"] = 22,
							["Lift"] = 10,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Dash"] = 18,
							["DashTime"] = 0.12,
							["DashDelay"] = 0.08,
							["Slash"] = { -100, 100, 0 }
						}
					},
					["Skills"] = {
						{
							["Name"] = "SunHaloVortex",
							["DisplayName"] = "Sun Halo Vortex",
							["Short"] = "Hi no Uzu",
							["Icon"] = "rbxassetid://101046866170303",
							["Key"] = Enum.KeyCode.Z,
							["GamepadKey"] = Enum.KeyCode.ButtonL1,
							["Cooldown"] = 10,
							["Dash"] = 0,
							["DashTime"] = 1.1,
							["Spin"] = 2,
							["Radius"] = 12,
							["Damage"] = 40,
							["Ticks"] = 5,
							["Push"] = 24,
							["Lift"] = 16,
							["Knockdown"] = 0.8,
							["Slashes"] = { 1, 2, 1, 2, 3 },
							["EndAnim"] = 3,
							["EndFx"] = false,
							["SunVortex"] = true,
							["Sounds"] = { ["Start"] = "Breathing.Flame.Roar", ["End"] = "Breathing.Flame.Explosion" }
						}
					}
				}
			},
			["SkillButtonColors"] = {
				["Water"] = {
					["Top"] = Color3.fromRGB(95, 210, 255),
					["Bottom"] = Color3.fromRGB(20, 120, 225),
					["Stroke"] = Color3.fromRGB(185, 235, 255),
					["Back"] = Color3.fromRGB(10, 50, 115)
				},
				["Wind"] = {
					["Top"] = Color3.fromRGB(150, 245, 175),
					["Bottom"] = Color3.fromRGB(30, 165, 115),
					["Stroke"] = Color3.fromRGB(205, 255, 220),
					["Back"] = Color3.fromRGB(10, 75, 50)
				},
				["Mist"] = {
					["Top"] = Color3.fromRGB(230, 238, 248),
					["Bottom"] = Color3.fromRGB(135, 160, 190),
					["Stroke"] = Color3.fromRGB(245, 250, 255),
					["Back"] = Color3.fromRGB(55, 70, 95)
				},
				["Flame"] = {
					["Top"] = Color3.fromRGB(255, 175, 60),
					["Bottom"] = Color3.fromRGB(230, 65, 25),
					["Stroke"] = Color3.fromRGB(255, 215, 160),
					["Back"] = Color3.fromRGB(115, 30, 10)
				},
				["Thunder"] = {
					["Top"] = Color3.fromRGB(255, 238, 95),
					["Bottom"] = Color3.fromRGB(245, 165, 15),
					["Stroke"] = Color3.fromRGB(255, 248, 180),
					["Back"] = Color3.fromRGB(105, 70, 5)
				},
				["Sun"] = {
					["Top"] = Color3.fromRGB(255, 215, 90),
					["Bottom"] = Color3.fromRGB(240, 120, 20),
					["Stroke"] = Color3.fromRGB(255, 235, 170),
					["Back"] = Color3.fromRGB(110, 50, 5)
				}
			},
			["SwordIcon"] = "rbxassetid://81686504486306",
			["PunchIcon"] = "rbxassetid://96909417267869",
			["ToggleKey"] = Enum.KeyCode.Q,
			["ToggleGamepadKey"] = Enum.KeyCode.ButtonR1,
			["LockRange"] = 40,
			["LockCloseIn"] = 14,
			["LockMarker"] = false,
			["Sounds"] = { ["Draw"] = "Breathing.Water.SwingRing" },
			["StyleOrder"] = { "Water", "Wind", "Mist", "Flame", "Thunder", "Sun" },
			["Exclusive"] = {
				["Sun"] = { ["GamepassId"] = 2100181942, ["TestUserIds"] = { 214309683, 5329270160 }, ["Tagline"] = "x20 Chakra" }
			},
			["DefaultStyle"] = "",
			["ChakraMultiplier"] = { ["Water"] = 1.5, ["Wind"] = 2, ["Mist"] = 3, ["Flame"] = 5, ["Thunder"] = 7.5, ["Sun"] = 20 },
			["Roll"] = {
				["Place"] = "BreathingTrainingGround",
				["FreeRollEvery"] = 600,
				["MaxFreeRolls"] = 10,
				["StartFreeRolls"] = 1,
				["LuckyProductId"] = 3736995805,
				["BuySpins"] = {
					{ ["Name"] = "5x Breathing Roll", ["Kind"] = "Normal", ["Amount"] = 5, ["ProductId"] = 3736995861 },
					{ ["Name"] = "5x Golden Roll", ["Kind"] = "Lucky", ["Amount"] = 5, ["ProductId"] = 3736995917 },
					{ ["Name"] = "10x Golden Roll", ["Kind"] = "Lucky", ["Amount"] = 10, ["ProductId"] = 3736996005 }
				},
				["InfiniteRollUserIds"] = {},
				["KeepBest"] = false,
				["SpinTime"] = 1.6,
				["Odds"] = {
					["Normal"] = { ["Common"] = 64, ["Uncommon"] = 23, ["Rare"] = 10, ["Epic"] = 2.5, ["Legendary"] = 0.5 },
					["Lucky"] = { ["Common"] = 0, ["Uncommon"] = 64, ["Rare"] = 25, ["Epic"] = 8.5, ["Legendary"] = 2.5 }
				},
				["RarityColors"] = {
					["Common"] = Color3.fromRGB(175, 175, 180),
					["Uncommon"] = Color3.fromRGB(80, 230, 100),
					["Rare"] = Color3.fromRGB(60, 145, 255),
					["Epic"] = Color3.fromRGB(170, 80, 255),
					["Legendary"] = Color3.fromRGB(255, 212, 40)
				}
			}
		},
		["ChuninExamConfig"] = {
			["PlaceId"] = 115018344723149,
			["MinPlayers"] = 1,
			["MaxPlayers"] = 4,
			["Countdown"] = 30,
			["FullCountdown"] = 3,
			["TeleportRetries"] = 3,
			["RequiredPrestige"] = 1,
			["ZoneRadius"] = 7.2,
			["PortalCooldown"] = 2,
			["Modes"] = { "Solo", "Friends", "Public" },
			["DefaultMode"] = "Public",
			["Text"] = {
				["Title"] = "CHUNIN EXAM",
				["Waiting"] = "Stand here to queue",
				["Countdown"] = "Starting in %ds",
				["Teleporting"] = "Teleporting...",
				["Full"] = "FULL",
				["ComingSoon"] = "The Chunin Exam is coming soon!",
				["Studio"] = "Teleport does not work in Studio (queue OK)",
				["Failed"] = "Teleport failed, please try again",
				["NotAllowed"] = { ["Solo"] = "%s is playing Solo", ["Friends"] = "Only %s\'s friends can join" },
				["HostOnly"] = "Only the host can do that",
				["NeedPrestige"] = "Prestige first to unlock the Chunin Exam!",
				["SignLocked"] = "Prestige to unlock",
				["ModeSet"] = { ["Solo"] = "Solo: nobody else can join", ["Friends"] = "Friends only", ["Public"] = "Anyone can join" },
				["Host"] = "HOST",
				["WaitingHost"] = "Waiting for the host"
			}
		},
		["BaseConfig"] = {
			["BaseReq"] = 10,
			["GrowthRate"] = 1.105,
			["BaseWalkSpeed"] = 30,
			["LobbyWalkSpeed"] = 25,
			["StageWalkSpeed"] = 30,
			["OfflineRobuxMultiplier"] = 5,
			["DeveloperProduct"] = {
				["SmallChakraPack"] = 3727260824,
				["MediumChakraPack"] = 3727260995,
				["MegaChakraPack"] = 3727261074,
				["UltraChakraPack"] = 3727261188,
				["LimitedAuraPack"] = 3603120800,
				["LuckyRoll"] = 3713249011,
				["SuperRoll"] = 3713249041,
				["LuckyRoll10"] = 3713249664,
				["SuperRoll10"] = 3713249578,
				["GoldenRoll"] = 3612108533,
				["DiamondRoll"] = 3612108583,
				["NeonRoll"] = 3612108801,
				["StarterPack"] = 3734184247,
				["SkipRebirth"] = 3737970627,
				["RobuxChakra"] = 3713248629,
				["RobuxChakra2"] = 3713250090,
				["RobuxEgg"] = 3611202133,
				["RobuxEgg3"] = 3611202085,
				["FrostAura"] = 3713252231,
				["Punch Speed"] = 3583276847,
				["Aura Luck"] = 3713249444,
				["Pet Luck"] = 3611331292,
				["Pet Equip"] = 3715090952,
				["Walk Speed"] = 3718447957,
				["Backpack Slot"] = 3718447896,
				["Mining Radius"] = 3718448404,
				["Mining Speed"] = 3718448425,
				["Title Luck"] = 3612235918,
				["AdsVideoReward"] = 3612647494,
				["OfflineEarningsX2"] = 3730002104,
				["QuestRefreshDaily"] = 3723901222,
				["QuestRefreshWeekly"] = 3723901373,
				["WinsPack"] = {
					{
						["Name"] = "Small",
						["ProductId"] = 3713247650,
						["Amount"] = 1000,
						["Icon"] = "rbxassetid://88161425441976",
						["IconSize"] = UDim2.fromScale(0.551, 0.622)
					},
					{
						["Name"] = "Medium",
						["ProductId"] = 3713247690,
						["Amount"] = 25000,
						["Icon"] = "rbxassetid://75698098937621",
						["IconSize"] = UDim2.fromScale(0.677, 0.769)
					},
					{
						["Name"] = "Large",
						["ProductId"] = 3713247726,
						["Amount"] = 500000,
						["Icon"] = "rbxassetid://78970802803588",
						["IconSize"] = UDim2.fromScale(0.874, 0.964)
					},
					{
						["Name"] = "Mega",
						["ProductId"] = 3713248734,
						["Amount"] = 10000000,
						["Icon"] = "rbxassetid://78970802803588",
						["IconSize"] = UDim2.fromScale(0.874, 0.964)
					},
					{
						["Name"] = "Ultra",
						["ProductId"] = 3713248781,
						["Amount"] = 500000000,
						["Icon"] = "rbxassetid://78970802803588",
						["IconSize"] = UDim2.fromScale(0.874, 0.964)
					}
				}
			},
			["Gamepass"] = {
				["OP Auto Clicker"] = {
					["ID"] = 2064433206,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 191, 73)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 132, 0))}),
					["Icon"] = "rbxassetid://124577504745305",
					["Attribute"] = "HasAutoClick",
					["Key"] = "AUTOCLICK",
					["Description"] = "Automatically gain Chakra!"
				},
				["2x Wins"] = {
					["ID"] = 2064778704,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 230, 94)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 188, 0))}),
					["Icon"] = "rbxassetid://88161425441976",
					["Attribute"] = "HasX2Win",
					["Key"] = "X2WIN",
					["Description"] = "Double your Wins!"
				},
				["2x Aura Luck"] = {
					["ID"] = 1985894351,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(196, 121, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(123, 46, 255))}),
					["Icon"] = "rbxassetid://92093992742954",
					["Attribute"] = "HasX2AuraLuck",
					["Key"] = "X2AURALUCK",
					["Description"] = "Get 2x Aura Luck!"
				},
				["2x Walkspeed"] = {
					["ID"] = 1984718739,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(117, 200, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 185, 255))}),
					["Icon"] = "rbxassetid://126887616159930",
					["Attribute"] = "HasX2Speed",
					["Description"] = "Move around 2x faster!",
					["Key"] = "X2SPEED"
				},
				["2x Type"] = {
					["ID"] = 1985516560,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(125, 244, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(67, 155, 214))}),
					["Icon"] = "rbxassetid://126972092833018",
					["Attribute"] = "HasX2Type",
					["Description"] = "Type 2x faster on stage!",
					["Key"] = "X2TYPE"
				},
				["3x Hatch Eggs"] = {
					["ID"] = 2093930656,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 186, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 111, 0))}),
					["Icon"] = "rbxassetid://95173510407179",
					["Attribute"] = "HasX3Hatch",
					["Description"] = "Hatch eggs 3x faster!",
					["Key"] = "X3HATCH"
				},
				["+3 Pet Equip"] = {
					["ID"] = 2092844664,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 176, 117)), ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 120, 74))}),
					["Icon"] = "rbxassetid://88757434834936",
					["Attribute"] = "HasEquip3Pet",
					["Description"] = "Equip 3 more pets at once!",
					["Key"] = "EQUIP3PET"
				},
				["Auto Hatch Egg"] = {
					["ID"] = 2094242648,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 186, 0)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 111, 0))}),
					["Icon"] = "rbxassetid://95173510407179",
					["Attribute"] = "HasAutoHatch",
					["Description"] = "Hatch eggs automatically!",
					["Key"] = "AUTOHATCH"
				},
				["2x Pet Luck"] = {
					["ID"] = 1999214996,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 255, 127)), ColorSequenceKeypoint.new(1, Color3.fromRGB(62, 201, 62))}),
					["Icon"] = "rbxassetid://92252204264372",
					["Attribute"] = "HasX2PetLuck",
					["Description"] = "Get 2x Pet Luck!",
					["Key"] = "X2PETLUCK"
				},
				["Bijuudama"] = {
					["ID"] = 2088299447,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(215, 125, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 60, 200))}),
					["Icon"] = "rbxassetid://84184748127207",
					["Attribute"] = "HasBijuudama",
					["Key"] = "BIJUUDAMA",
					["Jutsu"] = "Bijuudama",
					["Description"] = "Unlock the Bijuudama jutsu!"
				},
				["+100 Pet Storage"] = {
					["ID"] = 1999671006,
					["Color"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 227, 125)), ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 183, 121))}),
					["Icon"] = "rbxassetid://140195007261774",
					["Attribute"] = "HasPetStorage100",
					["Description"] = "Store 100 more pets!",
					["Key"] = "PETSTORAGE100"
				}
			},
			["AdminList"] = { 122412074, 4074532394, 8237757755, 400331896, 131133453, 4115660476, 214309683 }
		},
		["ChakraMultiplierConfig"] = {
			["Tiers"] = {
				{ ["Multiplier"] = 2, ["ProductId"] = 3729912515 },
				{ ["Multiplier"] = 4, ["ProductId"] = 3729912547 },
				{ ["Multiplier"] = 8, ["ProductId"] = 3729912577 },
				{ ["Multiplier"] = 16, ["ProductId"] = 3729912590 },
				{ ["Multiplier"] = 32, ["ProductId"] = 3729912613 },
				{ ["Multiplier"] = 64, ["ProductId"] = 3729912645 },
				{ ["Multiplier"] = 128, ["ProductId"] = 3729912682 },
				{ ["Multiplier"] = 256, ["ProductId"] = 3729912714 },
				{ ["Multiplier"] = 512, ["ProductId"] = 3729912749 },
				{ ["Multiplier"] = 1024, ["ProductId"] = 3729912798 },
				{ ["Multiplier"] = 2048, ["ProductId"] = 3735256065 },
				{ ["Multiplier"] = 4096, ["ProductId"] = 3735257324 }
			}
		},
		["ChakraPackConfig"] = {
			["Packs"] = {
				{ ["Button"] = "BuySmallStrength", ["Clicks"] = 1000, ["MinAmount"] = 100000 },
				{ ["Button"] = "BuyMediumStrength", ["Clicks"] = 5000, ["MinAmount"] = 1000000 },
				{ ["Button"] = "BuyMegaStrength", ["Clicks"] = 20000, ["MinAmount"] = 10000000 },
				{ ["Button"] = "BuyUltraStrength", ["Clicks"] = 100000, ["MinAmount"] = 100000000 }
			},
			["ByProductId"] = {}
		},
		["ChallengeTitles"] = {
			["Sheets"] = {
				{ ["File"] = "TitleAtlas_1.png", ["Image"] = "rbxassetid://134030646069241" },
				{ ["File"] = "TitleAtlas_2.png", ["Image"] = "rbxassetid://79021973266787" },
				{ ["File"] = "TitleAtlas_3.png", ["Image"] = "rbxassetid://73402351946783" }
			},
			["Categories"] = {
				{
					["Id"] = "ChuninExam",
					["Name"] = "Chunin Exam",
					["Width"] = 9,
					["Titles"] = {
						"TrialInitiate",
						"ProvenShinobi",
						"ChuninElite",
						"TrialConqueror",
						"WaveBreaker",
						"UnyieldingSoul",
						"LimitBreaker",
						"ThousandWaveLegend"
					}
				},
				{
					["Id"] = "BossMastery",
					["Name"] = "Boss Mastery",
					["Width"] = 9,
					["Titles"] = { "GhostHunter", "UchihaVanquisher", "SerpentSlayer", "ImmortalBane", "PathBreaker", "Godslayer" }
				},
				{
					["Id"] = "WeeklyLeaderboard",
					["Name"] = "Weekly Leaderboard",
					["Width"] = 10,
					["Titles"] = {
						"BattleSovereign",
						"Warlord",
						"BattleElite",
						"EternalAscendant",
						"PhoenixSage",
						"Awakened",
						"TimelessLegend",
						"ChronoGuardian",
						"Timekeeper",
						"EmeraldTycoon",
						"JadePatron",
						"GemBenefactor",
						"ChakraDeity",
						"AzureSage",
						"ChakraAdept"
					}
				}
			},
			["Titles"] = {
				["TrialInitiate"] = {
					["DisplayName"] = "Trial Initiate",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 10",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 30, 0.1708, 0.4881, 0.1125, 0.115, 0, 2, 717, 915, 232, 83 },
						{ "ornament", 30, 0.8292, 0.4881, 0.1125, 0.115, 180, 2, 717, 915, 232, 83 },
						{ "ornament", 40, 0.5, 0.1905, 0.3167, 0.2912, 0, 3, 479, 196, 233, 75 },
						{ "text", 50, 0.5, 0.5, 0.5729, 0.2976, 0, 3, 478, 564, 231, 42 },
						{ "particle", 60, 0.225, 0.2381, 0.029, 0.1071, -20, 2, 684, 2, 178, 230 },
						{ "particle", 60, 0.8, 0.2976, 0.029, 0.1071, 25, 2, 684, 2, 178, 230 }
					}
				},
				["ProvenShinobi"] = {
					["DisplayName"] = "Proven Shinobi",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 30",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.5, 0.6841, 0.5476, 0, 1, 240, 955, 232, 65 },
						{ "ornament", 40, 0.5, 0.2143, 0.1282, 0.381, 0, 1, 232, 479, 223, 232 },
						{ "text", 50, 0.5, 0.5, 0.6042, 0.2976, 0, 3, 2, 613, 232, 40 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0844, -20, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0844, 25, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0627, 10, 1, 474, 241, 229, 232 }
					}
				},
				["ChuninElite"] = {
					["DisplayName"] = "Chunin Elite",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 50",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5357, 0.6841, 0.5476, 0, 1, 478, 955, 232, 65 },
						{ "ornament", 20, 0.2583, 0.2581, 0.1418, 0.3929, -12, 2, 478, 240, 232, 225 },
						{ "ornament", 20, 0.7417, 0.2524, 0.1418, 0.3929, 170, 2, 478, 240, 232, 225 },
						{ "ornament", 30, 0.5, 0.7024, 0.1381, 0.1071, 0, 3, 478, 314, 232, 63 },
						{ "ornament", 40, 0.5, 0.2024, 0.1374, 0.3571, 0, 2, 2, 698, 232, 211 },
						{ "text", 50, 0.5, 0.5, 0.656, 0.2976, 0, 3, 478, 659, 233, 37 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0844, -20, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0844, 25, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0627, 10, 1, 474, 241, 229, 232 }
					}
				},
				["TrialConqueror"] = {
					["DisplayName"] = "Trial Conqueror",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 100",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.3929, 0.2461, 0.7381, 0, 1, 690, 479, 221, 232 },
						{ "ornament", 40, 0.5, 0.208, 0.2917, 0.3684, 0, 2, 240, 915, 233, 103 },
						{ "text", 50, 0.5, 0.5, 0.636, 0.2976, 0, 3, 240, 659, 232, 38 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0883, -20, 1, 456, 717, 219, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0883, 25, 1, 456, 717, 219, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0656, 10, 1, 456, 717, 219, 232 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0631, 40, 1, 456, 717, 219, 232 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 }
					}
				},
				["WaveBreaker"] = {
					["DisplayName"] = "Wave Breaker",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 200",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ring", 20, 0.2292, 0.4405, 0.3, 0.3547, -12, 2, 479, 915, 232, 96 },
						{ "ring", 20, 0.7708, 0.4405, 0.3, 0.3547, 168, 2, 479, 915, 232, 96 },
						{ "ornament", 40, 0.5, 0.2024, 0.1343, 0.3571, 0, 2, 240, 475, 232, 216 },
						{ "text", 50, 0.5, 0.5, 0.6905, 0.2976, 0, 3, 719, 704, 232, 35 },
						{ "ornament", 60, 0.225, 0.2381, 0.0292, 0.0208, -20, 3, 2, 395, 232, 58 },
						{ "ornament", 60, 0.8, 0.2976, 0.0292, 0.0208, 25, 3, 2, 395, 232, 58 },
						{ "ornament", 60, 0.2583, 0.6905, 0.0217, 0.0155, 10, 3, 2, 395, 232, 58 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 }
					}
				},
				["UnyieldingSoul"] = {
					["DisplayName"] = "Unyielding Soul",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 500",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5238, 0.9417, 0.5566, 0, 3, 241, 459, 232, 48 },
						{ "ring", 10, 0.5, 0.5238, 0.9417, 0.5566, 180, 3, 241, 459, 232, 48 },
						{ "particle", 30, 0.25, 0.2619, 0.0761, 0.2024, -15, 2, 478, 475, 232, 216 },
						{ "particle", 30, 0.75, 0.2619, 0.0761, 0.2024, 15, 2, 478, 475, 232, 216 },
						{ "ornament", 40, 0.5, 0.2262, 0.1349, 0.4048, 0, 1, 2, 717, 221, 232 },
						{ "text", 50, 0.5, 0.5, 0.6197, 0.2976, 0, 3, 240, 613, 232, 39 },
						{ "particle", 60, 0.225, 0.2381, 0.0273, 0.1071, -20, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0273, 0.1071, 25, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0212, 0.0833, 10, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.046, -20, 3, 716, 2, 232, 128 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.046, 25, 3, 716, 2, 232, 128 }
					}
				},
				["LimitBreaker"] = {
					["DisplayName"] = "Limit Breaker",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 800",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.4405, 0.4681, 0.6429, 0, 3, 2, 196, 233, 112 },
						{ "ornament", 20, 0.5, 0.7024, 0.2167, 0.1548, 0, 3, 2, 395, 232, 58 },
						{ "ornament", 40, 0.5, 0.244, 0.0937, 0.4405, 0, 2, 537, 2, 141, 232 },
						{ "text", 50, 0.5, 0.5, 0.6197, 0.2976, 0, 3, 478, 613, 232, 39 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.075, -20, 2, 240, 698, 231, 208 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.075, 25, 2, 240, 698, 231, 208 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0557, 10, 2, 240, 698, 231, 208 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0536, 40, 2, 240, 698, 231, 208 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0662, 10, 1, 231, 2, 218, 233 }
					}
				},
				["ThousandWaveLegend"] = {
					["DisplayName"] = "Thousand Wave Legend",
					["Category"] = "ChuninExam",
					["Condition"] = "Wave 1000",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5, 0.7089, 0.6548, 0, 3, 2, 314, 232, 75 },
						{ "particle", 25, 0.25, 0.2143, 0.0458, 0.1219, -30, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.3458, 0.0952, 0.0458, 0.1219, -10, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.6542, 0.0952, 0.0458, 0.1219, 10, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.75, 0.2143, 0.0458, 0.1219, 30, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.1667, 0.5714, 0.0458, 0.1219, -25, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.8333, 0.5714, 0.0458, 0.1219, 25, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.2833, 0.6905, 0.0458, 0.1219, -10, 2, 478, 475, 232, 216 },
						{ "particle", 25, 0.7167, 0.6905, 0.0458, 0.1219, 10, 2, 478, 475, 232, 216 },
						{ "ornament", 30, 0.5, 0.7262, 0.3452, 0.1905, 0, 3, 718, 459, 233, 45 },
						{ "ornament", 40, 0.5, 0.2381, 0.152, 0.4286, 0, 2, 2, 240, 232, 229 },
						{ "text", 50, 0.5, 0.5, 0.7333, 0.2619, 0, 3, 2, 787, 232, 29 },
						{ "particle", 60, 0.225, 0.2381, 0.0273, 0.1071, -20, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0273, 0.1071, 25, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0212, 0.0833, 10, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.7833, 0.6548, 0.0182, 0.0714, 40, 1, 831, 2, 169, 232 }
					}
				},
				["GhostHunter"] = {
					["DisplayName"] = "Ghost Hunter",
					["Category"] = "BossMastery",
					["Group"] = "Madara",
					["Condition"] = "Madara \226\128\162 10 kill",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.4762, 0.6637, 0.5476, 0, 1, 2, 955, 232, 67 },
						{ "ornament", 40, 0.5, 0.1964, 0.1468, 0.3452, 0, 2, 477, 698, 232, 191 },
						{ "text", 50, 0.5, 0.5, 0.5894, 0.2976, 0, 3, 715, 564, 232, 41 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.046, -20, 3, 716, 2, 232, 128 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.046, 25, 3, 716, 2, 232, 128 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0342, 10, 3, 716, 2, 232, 128 }
					}
				},
				["UchihaVanquisher"] = {
					["DisplayName"] = "Uchiha Vanquisher",
					["Category"] = "BossMastery",
					["Group"] = "Madara",
					["Condition"] = "Madara \226\128\162 50 kill",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.5, 0.707, 0.5833, 0, 1, 2, 955, 232, 67 },
						{ "ring", 20, 0.2125, 0.3333, 0.25, 0.3233, -15, 2, 2, 915, 232, 105 },
						{ "ring", 20, 0.7875, 0.3333, 0.25, 0.3233, 165, 2, 2, 915, 232, 105 },
						{ "ornament", 40, 0.5, 0.244, 0.1671, 0.4405, 0, 2, 716, 475, 232, 214 },
						{ "text", 50, 0.5, 0.5, 0.6742, 0.2976, 0, 3, 2, 704, 233, 36 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0672, -20, 3, 240, 2, 232, 187 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0672, 25, 3, 240, 2, 232, 187 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0499, 10, 3, 240, 2, 232, 187 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.046, -20, 3, 716, 2, 232, 128 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.046, 25, 3, 716, 2, 232, 128 }
					}
				},
				["SerpentSlayer"] = {
					["DisplayName"] = "Serpent Slayer",
					["Category"] = "BossMastery",
					["Group"] = "Orochimaru",
					["Condition"] = "Orochimaru \226\128\162 10 kill",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.5357, 0.6978, 0.5476, 0, 1, 716, 955, 233, 64 },
						{ "ornament", 40, 0.3458, 0.25, 0.1693, 0.4524, 0, 2, 2, 475, 232, 217 },
						{ "text", 50, 0.5, 0.5, 0.6935, 0.2976, 0, 3, 241, 704, 233, 35 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0675, -20, 3, 2, 2, 232, 188 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0675, 25, 3, 2, 2, 232, 188 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0502, 10, 3, 2, 2, 232, 188 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0482, 40, 3, 2, 2, 232, 188 }
					}
				},
				["ImmortalBane"] = {
					["DisplayName"] = "Immortal Bane",
					["Category"] = "BossMastery",
					["Group"] = "Orochimaru",
					["Condition"] = "Orochimaru \226\128\162 50 kill",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.381, 0.2381, 0.7143, 0, 1, 690, 479, 221, 232 },
						{ "ornament", 20, 0.5, 0.5833, 0.6978, 0.5476, 0, 1, 716, 955, 233, 64 },
						{ "ornament", 40, 0.25, 0.2619, 0.1782, 0.4762, 0, 2, 2, 475, 232, 217 },
						{ "ornament", 40, 0.75, 0.2619, 0.1609, 0.4762, 0, 1, 2, 479, 224, 232 },
						{ "text", 50, 0.5, 0.5, 0.7047, 0.2976, 0, 3, 240, 746, 230, 34 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0675, -20, 3, 2, 2, 232, 188 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0675, 25, 3, 2, 2, 232, 188 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0502, 10, 3, 2, 2, 232, 188 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0629, -20, 3, 478, 2, 232, 175 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0629, 25, 3, 478, 2, 232, 175 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0467, 10, 3, 478, 2, 232, 175 }
					}
				},
				["PathBreaker"] = {
					["DisplayName"] = "Path Breaker",
					["Category"] = "BossMastery",
					["Group"] = "Pain",
					["Condition"] = "Pain \226\128\162 10 kill",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ring", 10, 0.5, 0.4881, 0.7537, 0.5476, 0, 3, 716, 314, 232, 59 },
						{ "ornament", 20, 0.1958, 0.4048, 0.0207, 0.4286, -35, 1, 943, 241, 32, 232 },
						{ "ornament", 20, 0.8042, 0.4048, 0.0207, 0.4286, 35, 1, 943, 241, 32, 232 },
						{ "ornament", 40, 0.5, 0.2083, 0.1269, 0.369, 0, 1, 709, 241, 228, 232 },
						{ "text", 50, 0.5, 0.5, 0.6905, 0.2976, 0, 3, 2, 746, 232, 35 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0794, -20, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0794, 25, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.059, 10, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 }
					}
				},
				["Godslayer"] = {
					["DisplayName"] = "Godslayer",
					["Category"] = "BossMastery",
					["Group"] = "Pain",
					["Condition"] = "Pain \226\128\162 50 kill",
					["NameY"] = 0.7976,
					["Layers"] = {
						{ "ring", 10, 0.5, 0.4881, 0.8847, 0.6429, 0, 3, 716, 314, 232, 59 },
						{ "ring", 15, 0.5, 0.5, 0.6881, 0.5, -10, 3, 716, 314, 232, 59 },
						{ "ornament", 20, 0.325, 0.2976, 0.0213, 0.4405, -60, 1, 943, 241, 32, 232 },
						{ "ornament", 20, 0.395, 0.2976, 0.0213, 0.4405, -35, 1, 943, 241, 32, 232 },
						{ "ornament", 20, 0.465, 0.2976, 0.0213, 0.4405, -12, 1, 943, 241, 32, 232 },
						{ "ornament", 20, 0.535, 0.2976, 0.0213, 0.4405, 12, 1, 943, 241, 32, 232 },
						{ "ornament", 20, 0.605, 0.2976, 0.0213, 0.4405, 35, 1, 943, 241, 32, 232 },
						{ "ornament", 20, 0.675, 0.2976, 0.0213, 0.4405, 60, 1, 943, 241, 32, 232 },
						{ "orb", 40, 0.5, 0.2262, 0.1404, 0.4048, 0, 1, 2, 241, 230, 232 },
						{ "text", 50, 0.5, 0.5, 0.5492, 0.2976, 0, 3, 479, 513, 232, 44 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0794, -20, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0794, 25, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.059, 10, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0567, 40, 2, 716, 240, 231, 220 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0662, 10, 1, 231, 2, 218, 233 }
					}
				},
				["BattleSovereign"] = {
					["DisplayName"] = "Battle Sovereign",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Wins",
					["Condition"] = "Top 1 WINS",
					["NameY"] = 0.6786,
					["NameColor"] = "#ffcf61",
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5357, 0.9167, 0.5419, 0, 3, 241, 459, 232, 48 },
						{ "ring", 10, 0.5, 0.5357, 0.9167, 0.5419, 180, 3, 241, 459, 232, 48 },
						{ "ornament", 40, 0.5, 0.1845, 0.1072, 0.3214, 0, 1, 229, 717, 221, 232 },
						{ "text", 50, 0.5, 0.4048, 0.5205, 0.25, 0, 3, 2, 659, 232, 39 },
						{ "particle", 60, 0.225, 0.2381, 0.0273, 0.1071, -20, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0273, 0.1071, 25, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0212, 0.0833, 10, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.7833, 0.6548, 0.0182, 0.0714, 40, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.046, -20, 3, 716, 2, 232, 128 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.046, 25, 3, 716, 2, 232, 128 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0342, 10, 3, 716, 2, 232, 128 }
					}
				},
				["Warlord"] = {
					["DisplayName"] = "Warlord",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Wins",
					["Condition"] = "Top 2-3 WINS",
					["NameY"] = 0.6786,
					["NameColor"] = "#ffcf61",
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5238, 0.7049, 0.4167, 0, 3, 241, 459, 232, 48 },
						{ "ornament", 35, 0.175, 0.4524, 0.0715, 0.1682, -35, 2, 715, 698, 232, 191 },
						{ "ornament", 35, 0.825, 0.4524, 0.0715, 0.1682, 145, 2, 715, 698, 232, 191 },
						{ "text", 50, 0.5, 0.4048, 0.383, 0.25, 0, 3, 716, 395, 232, 53 },
						{ "particle", 60, 0.225, 0.2381, 0.0273, 0.1071, -20, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0273, 0.1071, 25, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.046, -20, 3, 716, 2, 232, 128 }
					}
				},
				["BattleElite"] = {
					["DisplayName"] = "Battle Elite",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Wins",
					["Condition"] = "Top 4-10 WINS",
					["NameY"] = 0.6786,
					["NameColor"] = "#ffcf61",
					["Layers"] = {
						{ "ornament", 35, 0.175, 0.4524, 0.0477, 0.1121, -35, 2, 715, 698, 232, 191 },
						{ "ornament", 35, 0.825, 0.4524, 0.0477, 0.1121, 145, 2, 715, 698, 232, 191 },
						{ "text", 50, 0.5, 0.4048, 0.4721, 0.25, 0, 3, 240, 564, 232, 43 },
						{ "particle", 60, 0.225, 0.2381, 0.0273, 0.1071, -20, 1, 831, 2, 169, 232 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.046, -20, 3, 716, 2, 232, 128 }
					}
				},
				["EternalAscendant"] = {
					["DisplayName"] = "Eternal Ascendant",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Rebirth",
					["Condition"] = "Top 1 REBIRTH",
					["NameY"] = 0.6786,
					["NameColor"] = "#ff62a2",
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5119, 0.6731, 0.619, 0, 3, 718, 196, 233, 75 },
						{ "ornament", 30, 0.1833, 0.4762, 0.1418, 0.5595, -15, 2, 214, 2, 168, 232 },
						{ "ornament", 30, 0.8167, 0.4762, 0.1418, 0.5595, 165, 2, 214, 2, 168, 232 },
						{ "ornament", 40, 0.5, 0.1786, 0.1041, 0.3095, 0, 1, 461, 479, 223, 232 },
						{ "text", 50, 0.5, 0.4048, 0.6344, 0.25, 0, 3, 714, 746, 232, 32 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0871, -20, 1, 2, 2, 223, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0871, 25, 1, 2, 2, 223, 233 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0647, 10, 1, 2, 2, 223, 233 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0622, 40, 1, 2, 2, 223, 233 }
					}
				},
				["PhoenixSage"] = {
					["DisplayName"] = "Phoenix Sage",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Rebirth",
					["Condition"] = "Top 2-3 REBIRTH",
					["NameY"] = 0.6786,
					["NameColor"] = "#ff62a2",
					["Layers"] = {
						{ "ring", 10, 0.5, 0.5119, 0.525, 0.4829, 0, 3, 718, 196, 233, 75 },
						{ "ornament", 30, 0.2375, 0.4762, 0.1106, 0.4364, -15, 2, 214, 2, 168, 232 },
						{ "ornament", 30, 0.7625, 0.4762, 0.1106, 0.4364, 165, 2, 214, 2, 168, 232 },
						{ "text", 50, 0.5, 0.4048, 0.4247, 0.25, 0, 3, 2, 459, 233, 48 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0871, -20, 1, 2, 2, 223, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0871, 25, 1, 2, 2, 223, 233 }
					}
				},
				["Awakened"] = {
					["DisplayName"] = "Awakened",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Rebirth",
					["Condition"] = "Top 4-10 REBIRTH",
					["NameY"] = 0.6786,
					["NameColor"] = "#ff62a2",
					["Layers"] = {
						{ "ornament", 30, 0.2917, 0.4762, 0.0737, 0.291, -15, 2, 214, 2, 168, 232 },
						{ "ornament", 30, 0.7083, 0.4762, 0.0737, 0.291, 165, 2, 214, 2, 168, 232 },
						{ "ornament", 40, 0.5, 0.1607, 0.0769, 0.2738, 0, 1, 455, 2, 187, 233 },
						{ "text", 50, 0.5, 0.4048, 0.3625, 0.25, 0, 3, 478, 395, 232, 56 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0871, -20, 1, 2, 2, 223, 233 }
					}
				},
				["TimelessLegend"] = {
					["DisplayName"] = "Timeless Legend",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Playtime",
					["Condition"] = "Top 1 PLAYTIME",
					["NameY"] = 0.6786,
					["NameColor"] = "#c78bff",
					["Layers"] = {
						{ "ring", 10, 0.5, 0.4226, 0.2768, 0.7976, 0, 1, 238, 241, 230, 232 },
						{ "orb", 20, 0.5, 0.5357, 0.5524, 0.5238, 0, 3, 241, 196, 232, 77 },
						{ "ornament", 40, 0.5, 0.1786, 0.0962, 0.3095, 0, 2, 2, 2, 206, 232 },
						{ "text", 50, 0.5, 0.4048, 0.5486, 0.25, 0, 3, 717, 659, 232, 37 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0662, 10, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0636, 40, 1, 231, 2, 218, 233 }
					}
				},
				["ChronoGuardian"] = {
					["DisplayName"] = "Chrono Guardian",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Playtime",
					["Condition"] = "Top 2-3 PLAYTIME",
					["NameY"] = 0.6786,
					["NameColor"] = "#c78bff",
					["Layers"] = {
						{ "ring", 10, 0.5, 0.3571, 0.2159, 0.6221, 0, 1, 238, 241, 230, 232 },
						{ "orb", 20, 0.5, 0.5357, 0.4309, 0.4086, 0, 3, 241, 196, 232, 77 },
						{ "text", 50, 0.5, 0.4048, 0.6152, 0.25, 0, 3, 476, 746, 232, 33 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0891, 25, 1, 231, 2, 218, 233 }
					}
				},
				["Timekeeper"] = {
					["DisplayName"] = "Timekeeper",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Playtime",
					["Condition"] = "Top 4-10 PLAYTIME",
					["NameY"] = 0.6786,
					["NameColor"] = "#c78bff",
					["Layers"] = {
						{ "orb", 20, 0.5, 0.5357, 0.2872, 0.2724, 0, 3, 241, 196, 232, 77 },
						{ "ornament", 40, 0.5, 0.131, 0.05, 0.161, 0, 2, 2, 2, 206, 232 },
						{ "text", 50, 0.5, 0.4048, 0.4338, 0.25, 0, 3, 479, 459, 233, 47 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0891, -20, 1, 231, 2, 218, 233 }
					}
				},
				["EmeraldTycoon"] = {
					["DisplayName"] = "Emerald Tycoon",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Robux",
					["Condition"] = "Top 1 ROBUX",
					["NameY"] = 0.6786,
					["NameColor"] = "#82ff8e",
					["Layers"] = {
						{ "orb", 10, 0.5, 0.5357, 0.5671, 0.5238, 0, 3, 240, 314, 232, 75 },
						{ "ornament", 30, 0.5, 0.7262, 0.2167, 0.1548, 0, 3, 240, 395, 232, 58 },
						{ "ornament", 35, 0.1667, 0.5833, 0.0635, 0.2024, -15, 1, 681, 717, 208, 232 },
						{ "ornament", 35, 0.8333, 0.5833, 0.0635, 0.2024, 15, 1, 681, 717, 208, 232 },
						{ "ornament", 40, 0.5, 0.1845, 0.1009, 0.3214, 0, 1, 681, 717, 208, 232 },
						{ "text", 50, 0.5, 0.4048, 0.5825, 0.25, 0, 3, 480, 704, 233, 35 },
						{ "particle", 60, 0.225, 0.2381, 0.029, 0.1071, -20, 2, 684, 2, 178, 230 },
						{ "particle", 60, 0.8, 0.2976, 0.029, 0.1071, 25, 2, 684, 2, 178, 230 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.08, 10, 2, 684, 2, 178, 230 },
						{ "particle", 60, 0.7833, 0.6548, 0.0193, 0.0714, 40, 2, 684, 2, 178, 230 }
					}
				},
				["JadePatron"] = {
					["DisplayName"] = "Jade Patron",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Robux",
					["Condition"] = "Top 2-3 ROBUX",
					["NameY"] = 0.6786,
					["NameColor"] = "#82ff8e",
					["Layers"] = {
						{ "orb", 10, 0.5, 0.5357, 0.4423, 0.4086, 0, 3, 240, 314, 232, 75 },
						{ "ornament", 30, 0.5, 0.7262, 0.169, 0.1207, 0, 3, 240, 395, 232, 58 },
						{ "ornament", 35, 0.2417, 0.5357, 0.0486, 0.1548, -10, 1, 681, 717, 208, 232 },
						{ "ornament", 35, 0.7583, 0.5357, 0.0486, 0.1548, 10, 1, 681, 717, 208, 232 },
						{ "ornament", 40, 0.5, 0.1492, 0.0787, 0.2507, 0, 1, 681, 717, 208, 232 },
						{ "text", 50, 0.5, 0.4048, 0.4511, 0.25, 0, 3, 241, 513, 232, 45 },
						{ "particle", 60, 0.225, 0.2381, 0.029, 0.1071, -20, 2, 684, 2, 178, 230 },
						{ "particle", 60, 0.8, 0.2976, 0.029, 0.1071, 25, 2, 684, 2, 178, 230 }
					}
				},
				["GemBenefactor"] = {
					["DisplayName"] = "Gem Benefactor",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Robux",
					["Condition"] = "Top 4-10 ROBUX",
					["NameY"] = 0.6786,
					["NameColor"] = "#82ff8e",
					["Layers"] = {
						{ "orb", 10, 0.5, 0.5357, 0.2949, 0.2724, 0, 3, 240, 314, 232, 75 },
						{ "ornament", 30, 0.5, 0.7262, 0.1127, 0.0805, 0, 3, 240, 395, 232, 58 },
						{ "ornament", 40, 0.5, 0.131, 0.0524, 0.1671, 0, 1, 681, 717, 208, 232 },
						{ "text", 50, 0.5, 0.4048, 0.5205, 0.25, 0, 3, 716, 613, 232, 39 },
						{ "particle", 60, 0.225, 0.2381, 0.029, 0.1071, -20, 2, 684, 2, 178, 230 }
					}
				},
				["ChakraDeity"] = {
					["DisplayName"] = "Chakra Deity",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Chakra",
					["Condition"] = "Top 1 CHAKRA",
					["NameY"] = 0.6786,
					["NameColor"] = "#65d8ff",
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.4167, 0.2798, 0.7857, 0, 2, 240, 240, 232, 228 },
						{ "ornament", 30, 0.1708, 0.5238, 0.1181, 0.5476, -15, 2, 388, 2, 143, 232 },
						{ "ornament", 30, 0.8292, 0.5238, 0.1181, 0.5476, 165, 2, 388, 2, 143, 232 },
						{ "ornament", 35, 0.5, 0.7262, 0.1995, 0.1548, 0, 3, 478, 314, 232, 63 },
						{ "ornament", 40, 0.5, 0.1964, 0.0918, 0.3452, 0, 1, 648, 2, 177, 233 },
						{ "text", 50, 0.5, 0.4048, 0.4721, 0.25, 0, 3, 2, 564, 232, 43 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0844, -20, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0844, 25, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.2583, 0.6905, 0.0217, 0.0627, 10, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.7833, 0.6548, 0.0208, 0.0603, 40, 1, 474, 241, 229, 232 }
					}
				},
				["AzureSage"] = {
					["DisplayName"] = "Azure Sage",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Chakra",
					["Condition"] = "Top 2-3 CHAKRA",
					["NameY"] = 0.6786,
					["NameColor"] = "#65d8ff",
					["Layers"] = {
						{ "ornament", 10, 0.5, 0.381, 0.2183, 0.6129, 0, 2, 240, 240, 232, 228 },
						{ "ornament", 30, 0.225, 0.5238, 0.0921, 0.4271, -15, 2, 388, 2, 143, 232 },
						{ "ornament", 30, 0.775, 0.5238, 0.0921, 0.4271, 165, 2, 388, 2, 143, 232 },
						{ "ornament", 40, 0.5, 0.1585, 0.0716, 0.2693, 0, 1, 648, 2, 177, 233 },
						{ "text", 50, 0.5, 0.4048, 0.4531, 0.25, 0, 3, 2, 513, 233, 45 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0844, -20, 1, 474, 241, 229, 232 },
						{ "particle", 60, 0.8, 0.2976, 0.0292, 0.0844, 25, 1, 474, 241, 229, 232 }
					}
				},
				["ChakraAdept"] = {
					["DisplayName"] = "Chakra Adept",
					["Category"] = "WeeklyLeaderboard",
					["Group"] = "Chakra",
					["Condition"] = "Top 4-10 CHAKRA",
					["NameY"] = 0.6786,
					["NameColor"] = "#65d8ff",
					["Layers"] = {
						{ "ornament", 30, 0.2792, 0.5238, 0.0614, 0.2848, -15, 2, 388, 2, 143, 232 },
						{ "ornament", 30, 0.7208, 0.5238, 0.0614, 0.2848, 165, 2, 388, 2, 143, 232 },
						{ "ornament", 40, 0.5, 0.131, 0.0477, 0.1795, 0, 1, 648, 2, 177, 233 },
						{ "text", 50, 0.5, 0.4048, 0.4741, 0.25, 0, 3, 717, 513, 233, 43 },
						{ "particle", 60, 0.225, 0.2381, 0.0292, 0.0844, -20, 1, 474, 241, 229, 232 }
					}
				}
			}
		},
		["DailyBoostConfig"] = { ["BoostPerDay"] = 0.2, ["MaxBoost"] = 1, ["ResetOnMissedDay"] = true },
		["DamageNumberConfig"] = {
			["Enabled"] = true,
			["ShowFullHit"] = false,
			["MergeWindow"] = 0.05,
			["SendRange"] = 250,
			["HeadOffset"] = 1.5,
			["BossInFront"] = true,
			["BossFrontOffset"] = 2,
			["BossHeightScale"] = -1.25,
			["ShowOtherPlayers"] = true,
			["MaxActive"] = 40,
			["MaxDistance"] = 150,
			["AlwaysOnTop"] = false,
			["SpawnJitter"] = 1.2,
			["PopTime"] = 0.12,
			["PopScale"] = 1.2,
			["SettleTime"] = 0.1,
			["RiseHeight"] = 3.5,
			["SideDrift"] = 1.2,
			["Lifetime"] = 0.9,
			["FadeStart"] = 0.6,
			["SizeStuds"] = Vector2.new(5, 1.6),
			["BossScale"] = 2,
			["Scale"] = 0.85,
			["OtherPlayerScale"] = 0.7,
			["BigHitScale"] = 1.5,
			["BigHitPercent"] = 0.25,
			["KillIsBigHit"] = true,
			["OtherPlayerTransparency"] = 0.35,
			["Colors"] = {
				["Own"] = { Color3.fromRGB(255, 250, 200), Color3.fromRGB(255, 214, 60), Color3.fromRGB(255, 120, 20) },
				["Big"] = { Color3.fromRGB(255, 240, 210), Color3.fromRGB(255, 120, 40), Color3.fromRGB(230, 30, 30) },
				["Other"] = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(220, 220, 220), Color3.fromRGB(170, 170, 170) }
			},
			["StrokeColor"] = Color3.fromRGB(25, 10, 0)
		},
		["FreeRewardsConfig"] = { ["GroupId"] = 508138692, ["ChakraBonus"] = 0.1, ["ZoneHeight"] = 10 },
		["FriendBoostConfig"] = { ["BoostPerFriend"] = 0.1, ["MaxFriends"] = 10 },
		["ItemSpawnConfig"] = {
			["RarityOrder"] = {
				"Common",
				"Uncommon",
				"Rare",
				"Epic",
				"Legendary",
				"Mythic",
				"Secret",
				"Godly",
				"Celestial",
				"Divine",
				"Ascendant",
				"Transcendent",
				"Eternal",
				"Cosmic"
			},
			["MinItems"] = 8,
			["MaxItems"] = 10,
			["Spread"] = 0.55,
			["RarityMultiplier"] = { ["Godly"] = 0.3 },
			["MinChancePercent"] = 0.5,
			["RespawnDelay"] = 5,
			["SpawnBetweenRocks"] = true,
			["SpawnZone"] = { ["From"] = 0.5, ["To"] = 1 },
			["EdgeMargin"] = 6,
			["MinSpacing"] = 6,
			["MinLifetime"] = 150,
			["MaxLifetime"] = 240,
			["ShowTimerAt"] = 10,
			["RarityStyles"] = {
				["Common"] = {
					["Colors"] = { Color3.fromRGB(235, 235, 235), Color3.fromRGB(150, 150, 150) },
					["Rotation"] = 90,
					["Stroke"] = Color3.fromRGB(0, 0, 0)
				},
				["Uncommon"] = {
					["Colors"] = { Color3.fromRGB(170, 255, 140), Color3.fromRGB(40, 190, 60) },
					["Rotation"] = 90,
					["Stroke"] = Color3.fromRGB(0, 0, 0)
				},
				["Rare"] = {
					["Colors"] = { Color3.fromRGB(140, 220, 255), Color3.fromRGB(30, 110, 255) },
					["Rotation"] = 90,
					["Stroke"] = Color3.fromRGB(0, 0, 0)
				},
				["Epic"] = {
					["Colors"] = { Color3.fromRGB(240, 150, 255), Color3.fromRGB(140, 40, 230) },
					["Rotation"] = 90,
					["Stroke"] = Color3.fromRGB(0, 0, 0)
				},
				["Legendary"] = {
					["Colors"] = { Color3.fromRGB(255, 240, 110), Color3.fromRGB(255, 140, 0) },
					["Rotation"] = 90,
					["Stroke"] = Color3.fromRGB(0, 0, 0)
				},
				["Mythic"] = {
					["Colors"] = { Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 0, 255) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(0, 0, 0),
					["Effect"] = "Rainbow"
				},
				["Secret"] = {
					["Colors"] = { Color3.fromRGB(165, 165, 175), Color3.fromRGB(205, 205, 212), Color3.fromRGB(165, 165, 175) },
					["Rotation"] = 20,
					["Stroke"] = Color3.fromRGB(25, 25, 30),
					["Effect"] = "Chrome"
				},
				["Godly"] = {
					["Colors"] = { Color3.fromRGB(255, 30, 30), Color3.fromRGB(70, 10, 10), Color3.fromRGB(255, 30, 30) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(255, 80, 60),
					["Effect"] = "RedBlack"
				},
				["Celestial"] = {
					["Colors"] = { Color3.fromRGB(35, 80, 255), Color3.fromRGB(120, 195, 255), Color3.fromRGB(235, 248, 255) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(10, 20, 70),
					["Effect"] = "Flow"
				},
				["Divine"] = {
					["Colors"] = { Color3.fromRGB(255, 250, 205), Color3.fromRGB(255, 195, 40), Color3.fromRGB(255, 255, 255) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(90, 55, 0),
					["Effect"] = "Flow"
				},
				["Ascendant"] = {
					["Colors"] = { Color3.fromRGB(110, 255, 245), Color3.fromRGB(150, 110, 255), Color3.fromRGB(235, 255, 255) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(30, 20, 80),
					["Effect"] = "Flow"
				},
				["Transcendent"] = {
					["Colors"] = { Color3.fromRGB(255, 175, 225), Color3.fromRGB(255, 70, 160), Color3.fromRGB(255, 235, 245) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(85, 0, 45),
					["Effect"] = "Flow"
				},
				["Eternal"] = {
					["Colors"] = { Color3.fromRGB(205, 40, 85), Color3.fromRGB(240, 110, 150), Color3.fromRGB(150, 20, 65) },
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(45, 0, 20),
					["Effect"] = "Flow"
				},
				["Cosmic"] = {
					["Colors"] = {
						Color3.fromRGB(60, 10, 140),
						Color3.fromRGB(150, 70, 255),
						Color3.fromRGB(255, 90, 210),
						Color3.fromRGB(70, 160, 255)
					},
					["Rotation"] = 0,
					["Stroke"] = Color3.fromRGB(10, 0, 30),
					["Effect"] = "Flow"
				}
			},
			["EffectSettings"] = {
				["RainbowSpeed"] = 0.35,
				["ShineInterval"] = 0,
				["ShineDuration"] = 1.5,
				["RedBlackSpeed"] = 0.6,
				["RedBlackPulse"] = 2.5,
				["RedBlackStrokePulse"] = false,
				["FlowSpeed"] = 0.3
			},
			["Float"] = { ["Height"] = 1.5, ["BobAmplitude"] = 0.4, ["BobSpeed"] = 0.45, ["SpinSpeed"] = 35, ["MaxDistance"] = 100 },
			["RarityGlow"] = {
				["Common"] = { ["Colors"] = { Color3.fromRGB(225, 225, 225) }, ["Rate"] = 2, ["Brightness"] = 0.6, ["LightEmission"] = 1 },
				["Uncommon"] = { ["Colors"] = { Color3.fromRGB(90, 255, 90) }, ["Rate"] = 3, ["Brightness"] = 0.8, ["LightEmission"] = 1 },
				["Rare"] = { ["Colors"] = { Color3.fromRGB(80, 170, 255) }, ["Rate"] = 4, ["Brightness"] = 1, ["LightEmission"] = 1 },
				["Epic"] = { ["Colors"] = { Color3.fromRGB(200, 100, 255) }, ["Rate"] = 5, ["Brightness"] = 1.2, ["LightEmission"] = 1 },
				["Legendary"] = { ["Colors"] = { Color3.fromRGB(255, 200, 50) }, ["Rate"] = 7, ["Brightness"] = 1.5, ["LightEmission"] = 1 },
				["Mythic"] = {
					["Colors"] = {
						Color3.fromRGB(255, 60, 60),
						Color3.fromRGB(255, 200, 40),
						Color3.fromRGB(80, 255, 80),
						Color3.fromRGB(60, 200, 255),
						Color3.fromRGB(170, 80, 255),
						Color3.fromRGB(255, 60, 200)
					},
					["Rate"] = 10,
					["Brightness"] = 1.8,
					["LightEmission"] = 1
				},
				["Secret"] = {
					["Colors"] = { Color3.fromRGB(235, 235, 240), Color3.fromRGB(30, 30, 35) },
					["Rate"] = 12,
					["Brightness"] = 1.5,
					["LightEmission"] = 0.4
				},
				["Godly"] = {
					["Colors"] = { Color3.fromRGB(255, 40, 30), Color3.fromRGB(110, 0, 0) },
					["Rate"] = 14,
					["Brightness"] = 2.2,
					["LightEmission"] = 1
				},
				["Celestial"] = {
					["Colors"] = { Color3.fromRGB(60, 110, 255), Color3.fromRGB(170, 220, 255) },
					["Rate"] = 14,
					["Brightness"] = 2.2,
					["LightEmission"] = 1
				},
				["Divine"] = {
					["Colors"] = { Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 255, 230) },
					["Rate"] = 15,
					["Brightness"] = 2.4,
					["LightEmission"] = 1
				},
				["Ascendant"] = {
					["Colors"] = { Color3.fromRGB(110, 255, 245), Color3.fromRGB(160, 120, 255) },
					["Rate"] = 15,
					["Brightness"] = 2.4,
					["LightEmission"] = 1
				},
				["Transcendent"] = {
					["Colors"] = { Color3.fromRGB(255, 120, 200), Color3.fromRGB(255, 220, 240) },
					["Rate"] = 16,
					["Brightness"] = 2.6,
					["LightEmission"] = 1
				},
				["Eternal"] = {
					["Colors"] = { Color3.fromRGB(220, 50, 100), Color3.fromRGB(245, 130, 165) },
					["Rate"] = 14,
					["Brightness"] = 2.2,
					["LightEmission"] = 1
				},
				["Cosmic"] = {
					["Colors"] = { Color3.fromRGB(150, 70, 255), Color3.fromRGB(255, 90, 210), Color3.fromRGB(70, 160, 255) },
					["Rate"] = 18,
					["Brightness"] = 2.8,
					["LightEmission"] = 1
				}
			},
			["RarityEffectColors"] = {
				["Common"] = { ["Colors"] = { Color3.fromRGB(230, 230, 230) } },
				["Uncommon"] = { ["Colors"] = { Color3.fromRGB(90, 255, 90) } },
				["Rare"] = { ["Colors"] = { Color3.fromRGB(70, 160, 255) } },
				["Epic"] = { ["Colors"] = { Color3.fromRGB(190, 90, 255) } },
				["Legendary"] = { ["Colors"] = { Color3.fromRGB(255, 190, 40) } },
				["Mythic"] = {
					["Colors"] = {
						Color3.fromRGB(255, 60, 60),
						Color3.fromRGB(255, 200, 40),
						Color3.fromRGB(80, 255, 80),
						Color3.fromRGB(60, 200, 255),
						Color3.fromRGB(170, 80, 255),
						Color3.fromRGB(255, 60, 200)
					}
				},
				["Secret"] = {
					["Colors"] = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 165), Color3.fromRGB(255, 255, 255) },
					["LightEmission"] = 0.6
				},
				["Godly"] = {
					["Colors"] = { Color3.fromRGB(255, 143, 143), Color3.fromRGB(255, 152, 152), Color3.fromRGB(255, 123, 123) },
					["LightEmission"] = 0.5
				},
				["Celestial"] = {
					["Colors"] = { Color3.fromRGB(80, 130, 255), Color3.fromRGB(170, 220, 255), Color3.fromRGB(240, 250, 255) },
					["LightEmission"] = 0.5
				},
				["Divine"] = { ["Colors"] = { Color3.fromRGB(255, 225, 110), Color3.fromRGB(255, 255, 235) }, ["LightEmission"] = 0.5 },
				["Ascendant"] = { ["Colors"] = { Color3.fromRGB(120, 255, 245), Color3.fromRGB(175, 140, 255) }, ["LightEmission"] = 0.5 },
				["Transcendent"] = { ["Colors"] = { Color3.fromRGB(255, 150, 215), Color3.fromRGB(255, 225, 240) }, ["LightEmission"] = 0.5 },
				["Eternal"] = { ["Colors"] = { Color3.fromRGB(230, 70, 115), Color3.fromRGB(250, 150, 180) }, ["LightEmission"] = 0.5 },
				["Cosmic"] = {
					["Colors"] = { Color3.fromRGB(170, 110, 255), Color3.fromRGB(255, 120, 220), Color3.fromRGB(110, 180, 255) },
					["LightEmission"] = 0.5
				}
			},
			["Pickup"] = { ["DefaultMaxBackpack"] = 3, ["HoldDuration"] = 0, ["MaxDistance"] = 10, ["RespawnAfterPickup"] = 3 },
			["ItemMoney"] = {
				["Old Coin"] = 100,
				["Wooden Planks"] = 125,
				["Glass Bottle"] = 145,
				["Rock"] = 850,
				["Clay Pot"] = 950,
				["Rusty Gear"] = 1080,
				["Silver Ring"] = 1250,
				["Seashell"] = 7500,
				["Blue Potion"] = 8500,
				["Star Coin"] = 9600,
				["Diamond"] = 11000,
				["Ancient Scroll"] = 65000,
				["Magic Lantern"] = 74000,
				["Crystal Prism"] = 84000,
				["Dragon Scale"] = 96000,
				["Golden Scarab"] = 600000,
				["Golden Hourglass"] = 680000,
				["Golden Chest"] = 770000,
				["Winged Helmet"] = 870000,
				["Angel Statue"] = 970000,
				["Phoenix Feather"] = 1080000,
				["Purple Rose"] = 5500000,
				["Mystic Hourglass"] = 6200000,
				["Dragon Heart"] = 7000000,
				["Arcane Crystal"] = 7900000,
				["Cosmic Orb"] = 8900000,
				["Crystal Crown"] = 50000000,
				["Dark Tome"] = 57000000,
				["Dragon Egg"] = 65000000,
				["Shadow Mask"] = 74000000,
				["Void Portal"] = 84000000,
				["Angel Feather"] = 450000000,
				["Star Potion"] = 510000000,
				["Celestial Key"] = 580000000,
				["Golden Compass"] = 660000000,
				["Celestial Ring"] = 750000000,
				["Starry Mirror"] = 850000000,
				["Star Cube"] = 960000000,
				["Crescent Moon"] = 4200000000,
				["Starlight Lantern"] = 4800000000,
				["Astral Star"] = 5500000000,
				["Celestial Egg"] = 6300000000,
				["Solar Crest"] = 36000000000,
				["Holy Crystal"] = 41000000000,
				["Divine Compass"] = 47000000000,
				["Seraph Wing"] = 54000000000,
				["Radiant Star"] = 310000000000,
				["Winged Prism"] = 350000000000,
				["Ascension Core"] = 400000000000,
				["Sapphire Hourglass"] = 460000000000,
				["Golden Ticket"] = 2600000000000,
				["Rose Feather"] = 2900000000000,
				["Ringed Planet"] = 3300000000000,
				["Sakura Blossom"] = 3700000000000,
				["Love Potion"] = 4200000000000,
				["Thorn Ring"] = 22000000000000,
				["Inferno Feather"] = 25000000000000,
				["Blood Crystal"] = 28000000000000,
				["Shadow Gem"] = 32000000000000,
				["Abyss Tome"] = 36000000000000,
				["Void Geode"] = 190000000000000,
				["Nebula Cube"] = 220000000000000,
				["Cosmic Shard"] = 260000000000000,
				["Galaxy Orb"] = 300000000000000
			},
			["DefaultMoney"] = {
				["Common"] = 100,
				["Uncommon"] = 500,
				["Rare"] = 2000,
				["Epic"] = 8000,
				["Legendary"] = 30000,
				["Mythic"] = 120000,
				["Secret"] = 650000,
				["Godly"] = 4000000,
				["Celestial"] = 5000000000,
				["Divine"] = 45000000000,
				["Ascendant"] = 380000000000,
				["Transcendent"] = 3300000000000,
				["Eternal"] = 28000000000000,
				["Cosmic"] = 240000000000000
			},
			["Worlds"] = {},
			["ServerLuckPower"] = { 1, 3.5 },
			["ServerLuckPowerFar"] = 1.25,
			["NaturalLuck"] = 1.6,
			["NaturalLuckTieMargin"] = 0.03,
			["NaturalLuckIgnore"] = { ["Godly"] = true },
			["AnnounceRarities"] = { ["Godly"] = true },
			["RarityRank"] = {}
		},
		["MinigameConfig"] = {
			["Order"] = { "Flappy", "Catch", "Stack", "Whack" },
			["Games"] = {
				["Flappy"] = {
					["Title"] = "Flappy Ninja",
					["MaxScore"] = 1000,
					["MaxPerSecond"] = 0.6,
					["RewardClicks"] = 5,
					["BestAttr"] = "MiniFlappyBest"
				},
				["Catch"] = {
					["Title"] = "Ramen Catch",
					["MaxScore"] = 20000,
					["MaxPerSecond"] = 6,
					["RewardClicks"] = 0.5,
					["BestAttr"] = "MiniCatchBest"
				},
				["Stack"] = {
					["Title"] = "Scroll Stack",
					["MaxScore"] = 500,
					["MaxPerSecond"] = 1.5,
					["RewardClicks"] = 2,
					["BestAttr"] = "MiniStackBest"
				},
				["Whack"] = {
					["Title"] = "Whack-a-Rogue",
					["MaxScore"] = 3000,
					["MaxPerSecond"] = 4,
					["RewardClicks"] = 1.5,
					["BestAttr"] = "MiniWhackBest"
				}
			}
		},
		["OfflineConfig"] = { ["MaxSeconds"] = 18000, ["MinSeconds"] = 300, ["HitsPerSecond"] = 0.25, ["CashPerHour"] = 500 },
		["PlaytimeBoostConfig"] = { ["SecondsPerStep"] = 60, ["BoostPerStep"] = 0.01, ["MaxBoost"] = 1 },
		["PrestigeConfig"] = {
			["RequiredStage"] = 45,
			["MaxPrestige"] = 1,
			["ChakraMultiplier"] = 5,
			["WinsMultiplier"] = 2,
			["SpeedBonus"] = 10,
			["FreeBreathingStyle"] = "Water",
			["SkipProductId"] = 3736989653,
			["ConfirmTime"] = 4,
			["AnimationTime"] = 6.5,
			["Icon"] = "rbxassetid://117002259909224",
			["Billboard"] = { ["IconSize"] = 1.8, ["Height"] = 3.55, ["MaxDistance"] = 120 }
		},
		["RebirthConfig"] = { ["LevelPerRebirth"] = 5, ["ChakraPerRebirth"] = 1, ["CashPerRebirth"] = 0.25 },
		["ReviveConfig"] = {
			["Duration"] = 10,
			["ResumeMin"] = 3,
			["SpawnShield"] = 2,
			["Products"] = { ["Revive"] = 3731127249, ["Revenge"] = 3731127458 },
			["Prices"] = { ["Revive"] = 5, ["Revenge"] = 12 },
			["FreeInStudio"] = true
		},
		["ShopConfig"] = {
			["Bundle"] = {
				["Name"] = "Gamepass Bundle",
				["Description"] = "\226\128\162 All Gamepasses\n\226\128\162 All Training Zones\n\226\128\162 All Future Gamepasses",
				["Id"] = 2099455736,
				["Attribute"] = "HasGamepassBundle",
				["Discount"] = "20% OFF"
			},
			["StarterPack"] = {
				["ProductId"] = 3734184247,
				["Wins"] = 2500,
				["Chakra"] = 10000,
				["Pet"] = "Summon_StormWolf",
				["Rebirths"] = 3,
				["Icon"] = "rbxassetid://109787073688513"
			},
			["Gamepasses"] = {
				{
					["Name"] = "x2 Speed",
					["Description"] = "Move around 2x faster!",
					["Id"] = 2074840594,
					["Attribute"] = "HasX2Speed",
					["Icon"] = "rbxassetid://93411509888106",
					["Colors"] = { Color3.fromRGB(110, 195, 255), Color3.fromRGB(30, 110, 230) }
				},
				{
					["Name"] = "x2 Wins",
					["Description"] = "Claim the x2 Wins pad on every stage!",
					["Id"] = 2064778704,
					["Attribute"] = "HasX2Win",
					["Icon"] = "rbxassetid://96468314815546",
					["BadgeText"] = "x2",
					["Colors"] = { Color3.fromRGB(255, 215, 60), Color3.fromRGB(255, 140, 20) }
				},
				{
					["Name"] = "x2 Damage",
					["Description"] = "Deal 2x damage to every enemy!",
					["Id"] = 2074624647,
					["Attribute"] = "HasX2Damage",
					["Icon"] = "rbxassetid://96909417267869",
					["Colors"] = { Color3.fromRGB(255, 110, 150), Color3.fromRGB(215, 30, 75) }
				},
				{
					["Name"] = "Auto Rebirth",
					["Description"] = "Rebirth automatically when you can!",
					["Id"] = 2074516583,
					["Attribute"] = "HasAutoRebirth",
					["Icon"] = "rbxassetid://128338070829151",
					["Colors"] = { Color3.fromRGB(255, 95, 105), Color3.fromRGB(195, 20, 45) }
				},
				{
					["Name"] = "Auto Wins",
					["Description"] = "Gain Wins automatically!",
					["Id"] = 2075338749,
					["Attribute"] = "HasAutoWins",
					["Icon"] = "rbxassetid://96468314815546",
					["Badge"] = "rbxassetid://135359944964214",
					["Colors"] = { Color3.fromRGB(255, 215, 60), Color3.fromRGB(255, 140, 20) }
				},
				{
					["Name"] = "OP Auto Clicker",
					["Description"] = "Automatically gain Chakra!",
					["Id"] = 2064433206,
					["Attribute"] = "HasAutoClick",
					["Icon"] = "rbxassetid://87107338796866",
					["Colors"] = { Color3.fromRGB(255, 225, 60), Color3.fromRGB(255, 130, 0) }
				},
				{
					["Name"] = "+3 Pet Equip",
					["Description"] = "Equip 3 more pets at once!",
					["Id"] = 2092844664,
					["Attribute"] = "HasEquip3Pet",
					["Icon"] = "rbxassetid://82179706325225",
					["BadgeText"] = "+3",
					["Colors"] = { Color3.fromRGB(255, 176, 117), Color3.fromRGB(196, 120, 74) }
				},
				{
					["Name"] = "3x Hatch Eggs",
					["Description"] = "Hatch 3 eggs at once!",
					["Id"] = 2093930656,
					["Attribute"] = "HasX3Hatch",
					["Icon"] = "rbxassetid://91860709764625",
					["BadgeText"] = "x3",
					["Colors"] = { Color3.fromRGB(255, 186, 0), Color3.fromRGB(255, 111, 0) }
				},
				{
					["Name"] = "Auto Hatch Egg",
					["Description"] = "Hatch eggs automatically!",
					["Id"] = 2094242648,
					["Attribute"] = "HasAutoHatch",
					["Icon"] = "rbxassetid://91860709764625",
					["Badge"] = "rbxassetid://135359944964214",
					["Colors"] = { Color3.fromRGB(255, 186, 0), Color3.fromRGB(255, 111, 0) }
				},
				{
					["Name"] = "Infinite HP",
					["Description"] = "Your HP never runs out!",
					["Id"] = 2099191536,
					["Attribute"] = "HasInfiniteHP",
					["Icon"] = "rbxassetid://126096193713500",
					["Colors"] = { Color3.fromRGB(120, 255, 140), Color3.fromRGB(20, 170, 70) }
				},
				{
					["Name"] = "Auto Join Boss",
					["Description"] = "Join every world boss fight automatically!",
					["Id"] = 2107766193,
					["Attribute"] = "HasAutoJoinBoss",
					["Icon"] = "rbxassetid://134616972296933",
					["Badge"] = "rbxassetid://135359944964214",
					["Colors"] = { Color3.fromRGB(200, 120, 255), Color3.fromRGB(120, 40, 200) }
				}
			},
			["Exclusive"] = {
				{ ["Name"] = "Bijuudama", ["Jutsu"] = "Bijuudama", ["Id"] = 2088299447 },
				{ ["Name"] = "Nine Tails Chakra", ["Aura"] = "NineTailsChakra" },
				{ ["Name"] = "Eight Gates", ["Taijutsu"] = "EightGates", ["Id"] = 2098566783 },
				{ ["Name"] = "Sun Breathing", ["Breathing"] = "Sun" }
			},
			["TrainingZonePasses"] = {
				{
					["Name"] = "Chakra Tree",
					["Spot"] = "Spot4_ChakraTree",
					["Id"] = 2074474888,
					["Attribute"] = "OwnsChakraTree"
				},
				{
					["Name"] = "Rinnegan Portal",
					["Spot"] = "Spot10_RinneganPortal",
					["Id"] = 2075104944,
					["Attribute"] = "OwnsRinneganPortal"
				},
				{
					["Name"] = "Golden Temple",
					["Spot"] = "Spot11_GoldenTemple",
					["Id"] = 2074906964,
					["Attribute"] = "OwnsGoldenTemple"
				}
			},
			["WinsPacks"] = {
				{ ["Amount"] = 1000, ["ProductId"] = 3729936043, ["Icon"] = "rbxassetid://88161425441976" },
				{ ["Amount"] = 10000, ["ProductId"] = 3729936077, ["Icon"] = "rbxassetid://75698098937621" },
				{ ["Amount"] = 100000, ["ProductId"] = 3729936107, ["Icon"] = "rbxassetid://78970802803588" }
			}
		},
		["TrainingConfig"] = {
			["AFKInterval"] = 0.5,
			["ApplyToClicks"] = true,
			["CheckInterval"] = 0.2,
			["Spots"] = {
				["Spot1_TrainingPosts"] = { ["Order"] = 1, ["Multiplier"] = 2, ["RequiredRebirths"] = 0 },
				["Spot2_KunaiTargets"] = { ["Order"] = 2, ["Multiplier"] = 3, ["RequiredRebirths"] = 3 },
				["Spot3_Waterfall"] = { ["Order"] = 3, ["Multiplier"] = 5, ["RequiredRebirths"] = 7 },
				["Spot4_ChakraTree"] = { ["Order"] = 4, ["Multiplier"] = 15 },
				["Spot5_Bamboo"] = { ["Order"] = 5, ["Multiplier"] = 8, ["RequiredRebirths"] = 14 },
				["Spot6_FireAltar"] = { ["Order"] = 6, ["Multiplier"] = 12, ["RequiredRebirths"] = 21 },
				["Spot7_LightningPillars"] = { ["Order"] = 7, ["Multiplier"] = 20, ["RequiredRebirths"] = 28 },
				["Spot8_SageStone"] = { ["Order"] = 8, ["Multiplier"] = 30, ["RequiredRebirths"] = 35 },
				["Spot9_SharinganArena"] = { ["Order"] = 9, ["Multiplier"] = 45, ["RequiredRebirths"] = 42 },
				["Spot10_RinneganPortal"] = { ["Order"] = 10, ["Multiplier"] = 100 },
				["Spot11_GoldenTemple"] = { ["Order"] = 11, ["Multiplier"] = 250 }
			},
			["World2Spots"] = {
				["Spot1_TrainingPosts"] = { ["Order"] = 1, ["Multiplier"] = 45, ["RequiredRebirths"] = 0 },
				["Spot2_KunaiTargets"] = { ["Order"] = 2, ["Multiplier"] = 65, ["RequiredRebirths"] = 45 },
				["Spot3_Waterfall"] = { ["Order"] = 3, ["Multiplier"] = 100, ["RequiredRebirths"] = 50 },
				["Spot4_ChakraTree"] = { ["Order"] = 4, ["Multiplier"] = 300 },
				["Spot5_Bamboo"] = { ["Order"] = 5, ["Multiplier"] = 160, ["RequiredRebirths"] = 55 },
				["Spot6_FireAltar"] = { ["Order"] = 6, ["Multiplier"] = 240, ["RequiredRebirths"] = 60 },
				["Spot7_LightningPillars"] = { ["Order"] = 7, ["Multiplier"] = 350, ["RequiredRebirths"] = 66 },
				["Spot8_SageStone"] = { ["Order"] = 8, ["Multiplier"] = 500, ["RequiredRebirths"] = 72 },
				["Spot9_SharinganArena"] = { ["Order"] = 9, ["Multiplier"] = 750, ["RequiredRebirths"] = 78 },
				["Spot10_RinneganPortal"] = { ["Order"] = 10, ["Multiplier"] = 2000 },
				["Spot11_GoldenTemple"] = { ["Order"] = 11, ["Multiplier"] = 5000 }
			},
			["World3Spots"] = {
				["Spot1_TrainingPosts"] = { ["Order"] = 1, ["Multiplier"] = 750, ["RequiredRebirths"] = 0 },
				["Spot2_KunaiTargets"] = { ["Order"] = 2, ["Multiplier"] = 1250, ["RequiredRebirths"] = 87 },
				["Spot3_Waterfall"] = { ["Order"] = 3, ["Multiplier"] = 2000, ["RequiredRebirths"] = 92 },
				["Spot4_ChakraTree"] = { ["Order"] = 4, ["Multiplier"] = 4500 },
				["Spot5_Bamboo"] = { ["Order"] = 5, ["Multiplier"] = 3000, ["RequiredRebirths"] = 98 },
				["Spot6_FireAltar"] = { ["Order"] = 6, ["Multiplier"] = 4500, ["RequiredRebirths"] = 104 },
				["Spot7_LightningPillars"] = { ["Order"] = 7, ["Multiplier"] = 6500, ["RequiredRebirths"] = 110 },
				["Spot8_SageStone"] = { ["Order"] = 8, ["Multiplier"] = 10000, ["RequiredRebirths"] = 116 },
				["Spot9_SharinganArena"] = { ["Order"] = 9, ["Multiplier"] = 15000, ["RequiredRebirths"] = 125 },
				["Spot10_RinneganPortal"] = { ["Order"] = 10, ["Multiplier"] = 30000 },
				["Spot11_GoldenTemple"] = { ["Order"] = 11, ["Multiplier"] = 75000 }
			},
			["World4Spots"] = {
				["Spot1_TrainingPosts"] = { ["Order"] = 1, ["Multiplier"] = 15000, ["RequiredRebirths"] = 0 },
				["Spot2_KunaiTargets"] = { ["Order"] = 2, ["Multiplier"] = 25000, ["RequiredRebirths"] = 135 },
				["Spot3_Waterfall"] = { ["Order"] = 3, ["Multiplier"] = 40000, ["RequiredRebirths"] = 141 },
				["Spot4_ChakraTree"] = { ["Order"] = 4, ["Multiplier"] = 90000 },
				["Spot5_Bamboo"] = { ["Order"] = 5, ["Multiplier"] = 60000, ["RequiredRebirths"] = 147 },
				["Spot6_FireAltar"] = { ["Order"] = 6, ["Multiplier"] = 90000, ["RequiredRebirths"] = 153 },
				["Spot7_LightningPillars"] = { ["Order"] = 7, ["Multiplier"] = 135000, ["RequiredRebirths"] = 160 },
				["Spot8_SageStone"] = { ["Order"] = 8, ["Multiplier"] = 200000, ["RequiredRebirths"] = 167 },
				["Spot9_SharinganArena"] = { ["Order"] = 9, ["Multiplier"] = 300000, ["RequiredRebirths"] = 175 },
				["Spot10_RinneganPortal"] = { ["Order"] = 10, ["Multiplier"] = 500000 },
				["Spot11_GoldenTemple"] = { ["Order"] = 11, ["Multiplier"] = 1250000 }
			},
			["World5Spots"] = {
				["Spot1_TrainingPosts"] = { ["Order"] = 1, ["Multiplier"] = 300000, ["RequiredRebirths"] = 0 },
				["Spot2_KunaiTargets"] = { ["Order"] = 2, ["Multiplier"] = 500000, ["RequiredRebirths"] = 185 },
				["Spot3_Waterfall"] = { ["Order"] = 3, ["Multiplier"] = 800000, ["RequiredRebirths"] = 192 },
				["Spot4_ChakraTree"] = { ["Order"] = 4, ["Multiplier"] = 1800000 },
				["Spot5_Bamboo"] = { ["Order"] = 5, ["Multiplier"] = 1200000, ["RequiredRebirths"] = 199 },
				["Spot6_FireAltar"] = { ["Order"] = 6, ["Multiplier"] = 1800000, ["RequiredRebirths"] = 206 },
				["Spot7_LightningPillars"] = { ["Order"] = 7, ["Multiplier"] = 2700000, ["RequiredRebirths"] = 214 },
				["Spot8_SageStone"] = { ["Order"] = 8, ["Multiplier"] = 4000000, ["RequiredRebirths"] = 222 },
				["Spot9_SharinganArena"] = { ["Order"] = 9, ["Multiplier"] = 6000000, ["RequiredRebirths"] = 230 },
				["Spot10_RinneganPortal"] = { ["Order"] = 10, ["Multiplier"] = 10000000 },
				["Spot11_GoldenTemple"] = { ["Order"] = 11, ["Multiplier"] = 25000000 }
			},
			["Text"] = {
				["Multiplier"] = "X%s CHAKRA",
				["Free"] = "FREE",
				["Unlocked"] = "UNLOCKED",
				["Premium"] = "PREMIUM",
				["RebirthOne"] = "%d REBIRTH",
				["RebirthMany"] = "%d REBIRTHS",
				["LockedNeed"] = "LOCKED: NEED %s",
				["LockedPremium"] = "LOCKED: PREMIUM ONLY"
			},
			["Colors"] = {
				["Unlocked"] = Color3.fromRGB(120, 255, 120),
				["Requirement"] = Color3.fromRGB(255, 70, 70),
				["Premium"] = Color3.fromRGB(80, 230, 90)
			}
		},
		["TrainingPopupConfig"] = {
			["Multipliers"] = {
				{
					["Value"] = 5,
					["Weight"] = 60,
					["Top"] = Color3.fromRGB(60, 150, 255),
					["Bottom"] = Color3.fromRGB(20, 80, 205),
					["Ring"] = Color3.fromRGB(170, 215, 255)
				},
				{
					["Value"] = 10,
					["Weight"] = 30,
					["Top"] = Color3.fromRGB(108, 52, 235),
					["Bottom"] = Color3.fromRGB(73, 26, 202),
					["Ring"] = Color3.fromRGB(205, 175, 255)
				},
				{
					["Value"] = 15,
					["Weight"] = 10,
					["Top"] = Color3.fromRGB(255, 120, 40),
					["Bottom"] = Color3.fromRGB(200, 25, 25),
					["Ring"] = Color3.fromRGB(255, 195, 140)
				}
			},
			["SpawnMin"] = 3,
			["SpawnMax"] = 7,
			["Lifetime"] = 4
		},
		["UpdateLogConfig"] = {
			["LogoImage"] = "",
			["DefaultImage"] = "",
			["DefaultImageAspect"] = 1.7777777777777777,
			["DefaultColor"] = Color3.fromRGB(255, 140, 40),
			["GameTitle"] = "+1 Anime Jutsu",
			["ShowNewTag"] = true,
			["Updates"] = {
				{
					["Id"] = "update4",
					["Date"] = "Dec 5",
					["Title"] = "Update 4",
					["Subtitle"] = "World 5, Chunin Exam, Gear and Weekly Leaderboards!",
					["CardImage"] = "rbxassetid://95296993556300",
					["CardColor"] = Color3.fromRGB(70, 110, 230),
					["Blocks"] = {
						{
							["Kind"] = "Text",
							["Text"] = "World 5 is open! Take the Chunin Exam with your friends, collect powerful Gear and climb the new Weekly Leaderboards for exclusive rewards."
						},
						{ ["Kind"] = "Heading", ["Text"] = "World 5" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New world: Infinity Castle with 15 new stages (Stage 61-75)",
								"Finish World 4 to unlock it",
								"Stronger enemies with bigger rewards"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Chunin Exam" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New co-op mode for up to 4 players: enter through the portal in the lobby",
								"Survive endless waves of enemies and bosses",
								"Choose a Scroll between waves for new jutsu and buffs",
								"Earn Exam Coins and spend them in the Exam Shop",
								"Unlocks after your first Prestige"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Gear System" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Equip Gear on your Head, Body, Back and Waist",
								"Each Gear boosts your Chakra, Damage, Wins or Speed",
								"Buy Gear in the Exam Shop, it restocks regularly",
								"Enhance your Gear with duplicates to make it even stronger"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Weekly Leaderboards" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New Weekly tab on the lobby leaderboards: Chakra, Wins, Robux Spent and Playtime",
								"Resets every week, so everyone has a chance to win",
								"Top 1-10 win an exclusive Title, Gear and Pet",
								"Top 3 win the Hokage, Kazekage and Raikage Hats",
								"Top 11-50 win the Tsuchikage Hat"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Jutsu" },
						{ ["Kind"] = "Bullets", ["Items"] = { "14 new Jutsu to unlock in World 5" } },
						{ ["Kind"] = "Heading", ["Text"] = "New Auras" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New Ascendant rarity, above Divine!",
								"Divine: Shippu Arashi and Kemono no Kiba",
								"Ascendant: Ongaku Fumen, Kasumi no Yugen, Iwa no Kongo, Toki, Hasu no Hyoketsu and Kibutsuji no Chi"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Quality of Life" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Your Chakra multiplier now always uses your best Jutsu and best Aura",
								"Use any Jutsu or Aura you like without losing Chakra!"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Codes" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "New codes available! Join our Community Server to get them", "Redeem codes at the bottom of the Shop" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "And More" },
						{ ["Kind"] = "Bullets", ["Items"] = { "Bug fixes and improvements" } }
					},
					["Footer"] = "Thanks for playing, ninja!"
				},
				{
					["Id"] = "update3",
					["Date"] = "Nov 28",
					["Title"] = "Update 3",
					["Subtitle"] = "World 4, Prestige, Breathing Styles, Eight Gates and new Auras & Pets!",
					["CardImage"] = "rbxassetid://135978596757692",
					["CardColor"] = Color3.fromRGB(220, 60, 60),
					["Blocks"] = {
						{
							["Kind"] = "Text",
							["Text"] = "Finish World 3 and Prestige to unlock World 4! Learn a Breathing Style, draw your Nichirin sword and fight with brand new sword combos and skills."
						},
						{ ["Kind"] = "Heading", ["Text"] = "World 4" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"A whole new world with 15 new stages (Stage 46-60)",
								"Prestige and finish World 3 to unlock it",
								"Stronger enemies with bigger rewards"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Prestige" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Finish World 3 to Prestige and start again from World 1",
								"Permanent x5 Chakra, x2 Wins and +10 walk speed",
								"Get a free Breathing Style if you don\'t have one yet",
								"Show off the Prestige icon over your head",
								"You keep your Pets, taijutsu and everything bought with Robux"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Breathing Styles" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Roll a Breathing Style in World 4: Water, Wind, Mist, Flame and Thunder",
								"Exclusive Sun Breathing",
								"Your Breathing Style boosts your Chakra",
								"Draw your Nichirin sword for a new basic attack: sword combos for every style",
								"New Breathing skills with their own button"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Taijutsu: Eight Gates" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Exclusive Eight Gates taijutsu with x5 attack damage",
								"Lightning-fast punches, chain kicks and a flying Dynamic Entry",
								"New skill Evening Elephant: five punches that fire giant cannons of air"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Auras" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New Divine rarity, above Godly!",
								"Godly: Kaun no Umi and Yurameku Koigokoro",
								"Divine: Suiryuu Ruten, Honoikazuchi, Kochou no Yume, Hinokami, Yoi no Miya and Kokoro Moyase"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Pets" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "New Breathing Egg and Wisteria Egg in World 4", "9 new Pets to hatch" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "Minigame Leaderboards" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "New LEADERBOARD tab in the Minigames tablet", "Top 50 best scores in every Minigame across all servers" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Codes" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "New codes available! Join our Community Server to get them", "Redeem codes at the bottom of the Shop" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "And More" },
						{ ["Kind"] = "Bullets", ["Items"] = { "Bug fixes and improvements" } }
					},
					["Footer"] = "Thanks for playing, ninja!"
				},
				{
					["Id"] = "update2",
					["Date"] = "Nov 22",
					["Title"] = "Update 2",
					["Subtitle"] = "World 3, Pet Fusing, new Jutsu, Auras and Minigames!",
					["CardImage"] = "rbxassetid://95261337923082",
					["CardColor"] = Color3.fromRGB(170, 80, 255),
					["Blocks"] = {
						{
							["Kind"] = "Text",
							["Text"] = "World 3 is here! Finish World 2 to enter Kaguya\'s Dimension, fuse your Pets into stronger versions, master new Jutsu and Auras, and play Minigames while you train."
						},
						{ ["Kind"] = "Heading", ["Text"] = "World 3" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New world: Kaguya\'s Dimension with 15 new stages (Stage 31-45)",
								"Finish World 2 to unlock it, then travel there from the Worlds menu",
								"Stronger enemies with bigger rewards"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Fuse Pets" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"New Fuse Machine in the lobby",
								"Fuse 4 of the same Pet into a Big Pet (1.25x)",
								"Fuse 4 Big Pets into a Huge Pet (1.5x)",
								"Auto Fill picks your best Pets to fuse"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Pets" },
						{ ["Kind"] = "Bullets", ["Items"] = { "New Eggs in World 3 with new Pets to hatch" } },
						{ ["Kind"] = "Heading", ["Text"] = "New Jutsu" },
						{ ["Kind"] = "Bullets", ["Items"] = { "14 new Jutsu to unlock in World 3" } },
						{ ["Kind"] = "Heading", ["Text"] = "New Auras" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Hakkeshou Kaiten, Tsukuyomi Akatsuki, Hebi Sannin and Kirigakure",
								"Kochou no Mai, Kiiroi Senkou, Aoi Honoo and Nanabi no Kiri"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Training Minigames" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Play Minigames while you train on a training spot",
								"Flappy Ninja, Ramen Catch, Scroll Stack and Whack-a-Rogue",
								"Earn bonus Chakra for every point and beat your best score"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "And More" },
						{ ["Kind"] = "Bullets", ["Items"] = { "Progression balancing", "Bug fixes and improvements" } }
					},
					["Footer"] = "Thanks for playing, ninja!"
				},
				{
					["Id"] = "update1",
					["Date"] = "Nov 18",
					["Title"] = "Update 1",
					["Subtitle"] = "World 2, new Jutsu, new Auras and Pets!",
					["CardImage"] = "rbxassetid://106638599709624",
					["CardColor"] = Color3.fromRGB(120, 90, 255),
					["Blocks"] = {
						{
							["Kind"] = "Text",
							["Text"] = "A brand new world is open! Finish World 1 to travel to World 2, learn new Jutsu, unlock new Auras and hatch your very first Pets."
						},
						{ ["Kind"] = "Heading", ["Text"] = "World 2" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "A whole new world to fight through", "Finish World 1 to unlock it, then travel there through the portal" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "New Jutsu" },
						{ ["Kind"] = "Bullets", ["Items"] = { "New Jutsu to unlock and master" } },
						{ ["Kind"] = "Heading", ["Text"] = "New Auras" },
						{ ["Kind"] = "Bullets", ["Items"] = { "New Auras to unlock and equip" } },
						{ ["Kind"] = "Heading", ["Text"] = "Pets" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "New Pet system: hatch Pets from Eggs", "Equip your best Pets to boost your power" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "And More" },
						{ ["Kind"] = "Bullets", ["Items"] = { "Rebalanced Progression", "Bug fixes and improvements" } }
					},
					["Footer"] = "Thanks for playing!"
				},
				{
					["Id"] = "release",
					["Date"] = "Nov 12",
					["Title"] = "Release",
					["Subtitle"] = "+1 Anime Jutsu is live!",
					["CardImage"] = "rbxassetid://80113292759641",
					["CardColor"] = Color3.fromRGB(255, 140, 40),
					["Blocks"] = {
						{
							["Kind"] = "Text",
							["Text"] = "Train, fight and evolve your Jutsu to become the strongest ninja. Thanks for playing the very first version!"
						},
						{ ["Kind"] = "Heading", ["Text"] = "Train & Grow" },
						{
							["Kind"] = "Bullets",
							["Items"] = { "Train to gain Chakra and get stronger", "Rebirth to grow even faster" }
						},
						{ ["Kind"] = "Heading", ["Text"] = "Jutsu & Auras" },
						{ ["Kind"] = "Bullets", ["Items"] = { "Unlock and use powerful Jutsu", "Equip Auras to boost your Chakra" } },
						{ ["Kind"] = "Heading", ["Text"] = "Fight" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Battle enemies through the stages of World 1",
								"Taijutsu combos with dash and finishers",
								"Defeat Bosses for Boss Coins and spend them in the Boss Shop"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "Rewards & Boosts" },
						{
							["Kind"] = "Bullets",
							["Items"] = {
								"Daily, Playtime and Friend boosts",
								"Play with friends for +10% Chakra each",
								"Free Rewards at the Group Chest",
								"Offline earnings while you are away"
							}
						},
						{ ["Kind"] = "Heading", ["Text"] = "And More" },
						{ ["Kind"] = "Bullets", ["Items"] = { "Shop, Settings and controller support" } }
					},
					["Footer"] = "Have fun, ninja!"
				}
			}
		},
		["WeeklyLeaderboardConfig"] = {
			["Stats"] = {
				{
					["Stat"] = "Chakra",
					["Label"] = "Chakra",
					["Log"] = true,
					["Color"] = Color3.fromRGB(80, 170, 255),
					["Lifetime"] = "ChakraDataStore"
				},
				{
					["Stat"] = "Wins",
					["Label"] = "Wins",
					["Log"] = true,
					["Color"] = Color3.fromRGB(255, 200, 60),
					["Lifetime"] = "WinsDataStore"
				},
				{
					["Stat"] = "Rebirth",
					["Label"] = "Rebirth",
					["Log"] = false,
					["Color"] = Color3.fromRGB(255, 98, 162),
					["Lifetime"] = "RebirthDataStore",
					["Weekly"] = false
				},
				{
					["Stat"] = "Chunin",
					["Label"] = "Chunin",
					["Log"] = false,
					["Color"] = Color3.fromRGB(0, 210, 190),
					["Lifetime"] = "ChuninWaveDataStore",
					["Weekly"] = false
				},
				{
					["Stat"] = "Robux",
					["Label"] = "Robux Spent",
					["Log"] = false,
					["Color"] = Color3.fromRGB(90, 220, 110),
					["Lifetime"] = "RobuxDataStore"
				},
				{
					["Stat"] = "Playtime",
					["Label"] = "Playtime",
					["Log"] = false,
					["Color"] = Color3.fromRGB(150, 45, 200),
					["Lifetime"] = "TimePlayedDataStore"
				}
			},
			["WeeklyStats"] = {},
			["LifetimeRewardWeeks"] = { [2969] = true },
			["PromptName"] = "LeaderboardPrompt",
			["TopN"] = 50,
			["RewardRanks"] = 50,
			["FinalizeDelay"] = 300,
			["StoreVersion"] = "v1",
			["WeekAnchor"] = 226200,
			["WeekLength"] = 604800,
			["Rewards"] = {
				{ ["BossCoins"] = 1000, ["Pet"] = "LB_GoldChampion", ["Gear"] = "Hokage Hat" },
				{ ["BossCoins"] = 500, ["Pet"] = "LB_SilverChampion", ["Gear"] = "Kazekage Hat" },
				{ ["BossCoins"] = 300, ["Pet"] = "LB_BronzeChampion", ["Gear"] = "Raikage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" },
				{ ["BossCoins"] = 150, ["Pet"] = "LB_TopTenStar", ["Gear"] = "Mizukage Hat" }
			},
			["Titles"] = {
				["Chakra"] = { "ChakraDeity", "AzureSage", "ChakraAdept" },
				["Wins"] = { "BattleSovereign", "Warlord", "BattleElite" },
				["Rebirth"] = { "EternalAscendant", "PhoenixSage", "Awakened" },
				["Robux"] = { "EmeraldTycoon", "JadePatron", "GemBenefactor" },
				["Playtime"] = { "TimelessLegend", "ChronoGuardian", "Timekeeper" }
			},
			["TitleMaxRank"] = 10,
			["TitleWeeks"] = 1,
			["RewardLabels"] = { ["BossCoins"] = "Boss Coins", ["Cash"] = "Cash", ["Pet"] = "Pet", ["Gear"] = "", ["Title"] = "Title" }
		},
		["World1TutorialConfig"] = {
			["Jutsu"] = "Rasengan",
			["Stage"] = 1,
			["ClickGoal"] = 3,
			["ClickIcon"] = "rbxassetid://93035859989294",
			["Steps"] = {
				{ ["Id"] = "Click", ["Text"] = "%s to gain Chakra! (%d/%d)" },
				{ ["Id"] = "Battle", ["Target"] = "Stage1", ["Text"] = "Go to the battle!" },
				{ ["Id"] = "Defeat", ["Text"] = "Defeat the enemies! %s to use your Taijutsu skill!" },
				{ ["Id"] = "Wins", ["Target"] = "Wins", ["Text"] = "Grab the Win pad!" },
				{ ["Id"] = "JutsuPad", ["Target"] = "JutsuPad", ["Text"] = "Upgrade your Jutsu! Walk onto a Jutsu pad!" },
				{ ["Id"] = "UseJutsu", ["Text"] = "Use %s! %s!" },
				{ ["Id"] = "Training", ["Target"] = "Training", ["Text"] = "Go to the Training Zone! Reach Level %d" },
				{ ["Id"] = "Rebirth", ["Text"] = "Rebirth to get stronger!" },
				{ ["Id"] = "RockLee", ["Target"] = "RockLee", ["Text"] = "Go to Rock Lee to Roll Taijutsu!" },
				{ ["Id"] = "Roll", ["Text"] = "Roll Taijutsu!" }
			},
			["CompleteText"] = "Tutorial Complete!",
			["CompleteTime"] = 4,
			["Index"] = {}
		},
		["WorldClearTitles"] = {
			["Settings"] = {
				["Width"] = 9,
				["TextBottom"] = 2.6,
				["MaxDistance"] = 120,
				["DepthOffset"] = -0.6,
				["PrestigeHeight"] = 5.3,
				["AnimateDistance"] = 90
			},
			["Order"] = { "LeafGuardian", "SandstormWarden", "DimensionBreaker", "MatsuriSpirit", "InfinityConqueror" },
			["Titles"] = {
				["LeafGuardian"] = {
					["DisplayName"] = "Leaf Guardian",
					["World"] = 1,
					["WorldName"] = "Leaf Village",
					["Sheet"] = "WorldClearTitle_1_LeafGuardian.png",
					["Image"] = "rbxassetid://91321536359387",
					["Layers"] = {
						{
							["kind"] = "ring",
							["z"] = 10,
							["px"] = 0.5,
							["py"] = 0.5,
							["sx"] = 0.5914,
							["sy"] = 0.619,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 85
						},
						{
							["kind"] = "streak",
							["z"] = 30,
							["px"] = 0.5,
							["py"] = 0.6976,
							["sx"] = 0.2667,
							["sy"] = 0.1905,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 58
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.2125,
							["py"] = 0.3214,
							["sx"] = 0.0517,
							["sy"] = 0.1362,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 214
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.7833,
							["py"] = 0.3095,
							["sx"] = 0.0458,
							["sy"] = 0.1208,
							["rot"] = -18,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 214
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.1583,
							["py"] = 0.631,
							["sx"] = 0.0375,
							["sy"] = 0.0988,
							["rot"] = 24,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 214
						},
						{
							["kind"] = "emblem",
							["z"] = 40,
							["px"] = 0.5,
							["py"] = 0.2381,
							["sx"] = 0.15,
							["sy"] = 0.3642,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 12,
							["rw"] = 233,
							["rh"] = 198
						},
						{
							["kind"] = "text",
							["z"] = 50,
							["px"] = 0.5,
							["py"] = 0.5143,
							["sx"] = 0.6583,
							["sy"] = 0.2745,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 12,
							["rw"] = 233,
							["rh"] = 34
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.7875,
							["py"] = 0.3214,
							["sx"] = 0.031,
							["sy"] = 0.1143,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 269,
							["rw"] = 178,
							["rh"] = 230
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.2917,
							["py"] = 0.1905,
							["sx"] = 0.0258,
							["sy"] = 0.0952,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 269,
							["rw"] = 178,
							["rh"] = 230
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.8667,
							["py"] = 0.6429,
							["sx"] = 0.0226,
							["sy"] = 0.0833,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 269,
							["rw"] = 178,
							["rh"] = 230
						}
					}
				},
				["SandstormWarden"] = {
					["DisplayName"] = "Sandstorm Warden",
					["World"] = 2,
					["WorldName"] = "Sand Village",
					["Sheet"] = "WorldClearTitle_2_SandstormWarden.png",
					["Image"] = "rbxassetid://107436677949493",
					["Layers"] = {
						{
							["kind"] = "ring",
							["z"] = 10,
							["px"] = 0.5,
							["py"] = 0.4881,
							["sx"] = 0.6068,
							["sy"] = 0.5952,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 233,
							["rh"] = 80
						},
						{
							["kind"] = "streak",
							["z"] = 30,
							["px"] = 0.5,
							["py"] = 0.7,
							["sx"] = 0.3222,
							["sy"] = 0.1786,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 45
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.2,
							["py"] = 0.3333,
							["sx"] = 0.0622,
							["sy"] = 0.1786,
							["rot"] = 0,
							["ox"] = 13,
							["oy"] = 268,
							["rw"] = 231,
							["rh"] = 232
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.8417,
							["py"] = 0.3333,
							["sx"] = 0.0539,
							["sy"] = 0.1548,
							["rot"] = 38,
							["ox"] = 13,
							["oy"] = 268,
							["rw"] = 231,
							["rh"] = 232
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.25,
							["py"] = 0.7024,
							["sx"] = 0.0373,
							["sy"] = 0.1071,
							["rot"] = -20,
							["ox"] = 13,
							["oy"] = 268,
							["rw"] = 231,
							["rh"] = 232
						},
						{
							["kind"] = "emblem",
							["z"] = 40,
							["px"] = 0.5,
							["py"] = 0.2381,
							["sx"] = 0.1417,
							["sy"] = 0.3385,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 194
						},
						{
							["kind"] = "text",
							["z"] = 50,
							["px"] = 0.5,
							["py"] = 0.5143,
							["sx"] = 0.7181,
							["sy"] = 0.3095,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 35
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.8083,
							["py"] = 0.3571,
							["sx"] = 0.02,
							["sy"] = 0.0488,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 198
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.8,
							["py"] = 0.6429,
							["sx"] = 0.0167,
							["sy"] = 0.0406,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 198
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.325,
							["py"] = 0.1905,
							["sx"] = 0.015,
							["sy"] = 0.0366,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 198
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.6875,
							["py"] = 0.219,
							["sx"] = 0.0125,
							["sy"] = 0.0305,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 198
						}
					}
				},
				["DimensionBreaker"] = {
					["DisplayName"] = "Dimension Breaker",
					["World"] = 3,
					["WorldName"] = "Kaguya Dimension",
					["Sheet"] = "WorldClearTitle_3_DimensionBreaker.png",
					["Image"] = "rbxassetid://131465858081243",
					["Layers"] = {
						{
							["kind"] = "ring",
							["z"] = 10,
							["px"] = 0.5,
							["py"] = 0.5,
							["sx"] = 0.703,
							["sy"] = 0.5714,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 66
						},
						{
							["kind"] = "streak",
							["z"] = 30,
							["px"] = 0.5,
							["py"] = 0.7095,
							["sx"] = 0.1667,
							["sy"] = 0.119,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 58
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.2042,
							["py"] = 0.369,
							["sx"] = 0.06,
							["sy"] = 0.1544,
							["rot"] = 0,
							["ox"] = 13,
							["oy"] = 268,
							["rw"] = 231,
							["rh"] = 208
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.825,
							["py"] = 0.2857,
							["sx"] = 0.0458,
							["sy"] = 0.1179,
							["rot"] = 28,
							["ox"] = 13,
							["oy"] = 268,
							["rw"] = 231,
							["rh"] = 208
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.2458,
							["py"] = 0.6905,
							["sx"] = 0.0333,
							["sy"] = 0.0858,
							["rot"] = -20,
							["ox"] = 13,
							["oy"] = 268,
							["rw"] = 231,
							["rh"] = 208
						},
						{
							["kind"] = "orb",
							["z"] = 40,
							["px"] = 0.5,
							["py"] = 0.2381,
							["sx"] = 0.1198,
							["sy"] = 0.3452,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 12,
							["rw"] = 230,
							["rh"] = 232
						},
						{
							["kind"] = "orb",
							["z"] = 40,
							["px"] = 0.15,
							["py"] = 0.5476,
							["sx"] = 0.0537,
							["sy"] = 0.1548,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 12,
							["rw"] = 230,
							["rh"] = 232
						},
						{
							["kind"] = "orb",
							["z"] = 40,
							["px"] = 0.8583,
							["py"] = 0.5238,
							["sx"] = 0.0537,
							["sy"] = 0.1548,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 12,
							["rw"] = 230,
							["rh"] = 232
						},
						{
							["kind"] = "text",
							["z"] = 50,
							["px"] = 0.5,
							["py"] = 0.5143,
							["sx"] = 0.7181,
							["sy"] = 0.3095,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 35
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.8,
							["py"] = 0.3095,
							["sx"] = 0.039,
							["sy"] = 0.119,
							["rot"] = 0,
							["ox"] = 525,
							["oy"] = 268,
							["rw"] = 218,
							["rh"] = 233
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.2917,
							["py"] = 0.2143,
							["sx"] = 0.0265,
							["sy"] = 0.081,
							["rot"] = 0,
							["ox"] = 525,
							["oy"] = 268,
							["rw"] = 218,
							["rh"] = 233
						}
					}
				},
				["MatsuriSpirit"] = {
					["DisplayName"] = "Matsuri Spirit",
					["World"] = 4,
					["WorldName"] = "Japanese Festival",
					["Sheet"] = "WorldClearTitle_4_MatsuriSpirit.png",
					["Image"] = "rbxassetid://116275650834444",
					["Layers"] = {
						{
							["kind"] = "streak",
							["z"] = 10,
							["px"] = 0.5,
							["py"] = 0.2857,
							["sx"] = 0.85,
							["sy"] = 0.2826,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 27
						},
						{
							["kind"] = "burst",
							["z"] = 20,
							["px"] = 0.25,
							["py"] = 0.2095,
							["sx"] = 0.1461,
							["sy"] = 0.4048,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 268,
							["rw"] = 233,
							["rh"] = 226
						},
						{
							["kind"] = "burst",
							["z"] = 20,
							["px"] = 0.75,
							["py"] = 0.2095,
							["sx"] = 0.1332,
							["sy"] = 0.369,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 268,
							["rw"] = 233,
							["rh"] = 226
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.2375,
							["py"] = 0.7143,
							["sx"] = 0.0458,
							["sy"] = 0.1264,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 224
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.7708,
							["py"] = 0.7024,
							["sx"] = 0.0417,
							["sy"] = 0.1149,
							["rot"] = -20,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 224
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.2917,
							["py"] = 0.3571,
							["sx"] = 0.0292,
							["sy"] = 0.0805,
							["rot"] = 35,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 224
						},
						{
							["kind"] = "particle",
							["z"] = 35,
							["px"] = 0.7083,
							["py"] = 0.2262,
							["sx"] = 0.025,
							["sy"] = 0.069,
							["rot"] = -15,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 224
						},
						{
							["kind"] = "emblem",
							["z"] = 40,
							["px"] = 0.5,
							["py"] = 0.2429,
							["sx"] = 0.1263,
							["sy"] = 0.3452,
							["rot"] = 0,
							["ox"] = 269,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 222
						},
						{
							["kind"] = "ornament",
							["z"] = 40,
							["px"] = 0.1833,
							["py"] = 0.5357,
							["sx"] = 0.0943,
							["sy"] = 0.4167,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 150,
							["rh"] = 232
						},
						{
							["kind"] = "ornament",
							["z"] = 40,
							["px"] = 0.8167,
							["py"] = 0.5357,
							["sx"] = 0.0943,
							["sy"] = 0.4167,
							["rot"] = 8,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 150,
							["rh"] = 232
						},
						{
							["kind"] = "text",
							["z"] = 50,
							["px"] = 0.5,
							["py"] = 0.5143,
							["sx"] = 0.601,
							["sy"] = 0.3095,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 12,
							["rw"] = 233,
							["rh"] = 42
						}
					}
				},
				["InfinityConqueror"] = {
					["DisplayName"] = "Infinity Conqueror",
					["World"] = 5,
					["WorldName"] = "Infinity Castle",
					["Sheet"] = "WorldClearTitle_5_InfinityConqueror.png",
					["Image"] = "rbxassetid://118859249804240",
					["Layers"] = {
						{
							["kind"] = "ring",
							["z"] = 10,
							["px"] = 0.5,
							["py"] = 0.5119,
							["sx"] = 0.6681,
							["sy"] = 0.5595,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 68
						},
						{
							["kind"] = "architecture",
							["z"] = 20,
							["px"] = 0.275,
							["py"] = 0.4048,
							["sx"] = 0.2296,
							["sy"] = 0.4524,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 160
						},
						{
							["kind"] = "architecture",
							["z"] = 20,
							["px"] = 0.725,
							["py"] = 0.4048,
							["sx"] = 0.2296,
							["sy"] = 0.4524,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 160
						},
						{
							["kind"] = "architecture",
							["z"] = 20,
							["px"] = 0.1958,
							["py"] = 0.3857,
							["sx"] = 0.1542,
							["sy"] = 0.3038,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 160
						},
						{
							["kind"] = "architecture",
							["z"] = 20,
							["px"] = 0.8042,
							["py"] = 0.3857,
							["sx"] = 0.1542,
							["sy"] = 0.3038,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 160
						},
						{
							["kind"] = "emblem",
							["z"] = 25,
							["px"] = 0.5,
							["py"] = 0.25,
							["sx"] = 0.1875,
							["sy"] = 0.2309,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 100
						},
						{
							["kind"] = "ornament",
							["z"] = 40,
							["px"] = 0.1583,
							["py"] = 0.5595,
							["sx"] = 0.0792,
							["sy"] = 0.3051,
							["rot"] = 0,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 172,
							["rh"] = 232
						},
						{
							["kind"] = "ornament",
							["z"] = 40,
							["px"] = 0.8417,
							["py"] = 0.5595,
							["sx"] = 0.0792,
							["sy"] = 0.3051,
							["rot"] = -24,
							["ox"] = 268,
							["oy"] = 268,
							["rw"] = 172,
							["rh"] = 232
						},
						{
							["kind"] = "text",
							["z"] = 50,
							["px"] = 0.5,
							["py"] = 0.5143,
							["sx"] = 0.6283,
							["sy"] = 0.3095,
							["rot"] = 0,
							["ox"] = 12,
							["oy"] = 12,
							["rw"] = 232,
							["rh"] = 40
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.2708,
							["py"] = 0.7381,
							["sx"] = 0.0267,
							["sy"] = 0.042,
							["rot"] = 0,
							["ox"] = 524,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 128
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.7458,
							["py"] = 0.7262,
							["sx"] = 0.0267,
							["sy"] = 0.042,
							["rot"] = 15,
							["ox"] = 524,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 128
						},
						{
							["kind"] = "particle",
							["z"] = 60,
							["px"] = 0.35,
							["py"] = 0.1429,
							["sx"] = 0.02,
							["sy"] = 0.0315,
							["rot"] = -25,
							["ox"] = 524,
							["oy"] = 268,
							["rw"] = 232,
							["rh"] = 128
						}
					}
				}
			},
			["TextBottomScale"] = 0.66
		},
		["WorldConfig"] = {
			["Worlds"] = {
				{ ["Name"] = "World 1", ["Image"] = "rbxassetid://139332551450325", ["SpawnPath"] = { "SpawnLocation" } },
				{
					["Name"] = "World 2",
					["Image"] = "rbxassetid://100815494171170",
					["RequiredStage"] = 15,
					["LockText"] = "Finish World 1 First",
					["SpawnPath"] = { "Map", "World2", "Hub", "Arrival" },
					["RequiredChakra"] = 10000000000000
				},
				{
					["Name"] = "World 3",
					["Image"] = "rbxassetid://132862842781747",
					["RequiredStage"] = 30,
					["LockText"] = "Finish World 2 First",
					["SpawnPath"] = { "Map", "World3", "Hub", "Arrival" }
				},
				{
					["Name"] = "World 4",
					["Image"] = "rbxassetid://87342525072561",
					["RequiredStage"] = 45,
					["RequiredPrestige"] = 1,
					["LockText"] = "Prestige + Finish World 3",
					["SpawnPath"] = { "Map", "World4", "Hub", "Arrival" }
				},
				{
					["Name"] = "World 5",
					["Image"] = "rbxassetid://89332410899459",
					["RequiredStage"] = 60,
					["RequiredPrestige"] = 1,
					["LockText"] = "Finish World 4 First",
					["SpawnPath"] = { "Map", "World5", "Hub", "Arrival" }
				}
			},
			["TeleportCooldown"] = 3,
			["ChuninExam"] = {
				["Name"] = "Chunin Exam",
				["Image"] = "rbxassetid://135021989350954",
				["SpawnPath"] = { "Map", "ChuninExam", "Arrival" }
			}
		},
		["EggConfig"] = {
			["OpenDistance"] = 9,
			["ServerDistance"] = 18,
			["HatchCooldown"] = 0.9,
			["AutoHatchDelay"] = 1.6,
			["WinsIcon"] = "rbxassetid://96468314815546",
			["Passes"] = {
				["Hatch3"] = { ["Id"] = 2093930656, ["Attribute"] = "HasX3Hatch" },
				["Auto"] = { ["Id"] = 2094242648, ["Attribute"] = "HasAutoHatch" }
			},
			["Rarities"] = {
				["Common"] = { ["Order"] = 1, ["Top"] = Color3.fromRGB(205, 210, 218), ["Bottom"] = Color3.fromRGB(120, 126, 138) },
				["Uncommon"] = { ["Order"] = 2, ["Top"] = Color3.fromRGB(157, 255, 112), ["Bottom"] = Color3.fromRGB(37, 235, 2) },
				["Rare"] = { ["Order"] = 3, ["Top"] = Color3.fromRGB(95, 215, 255), ["Bottom"] = Color3.fromRGB(0, 130, 235) },
				["Epic"] = { ["Order"] = 4, ["Top"] = Color3.fromRGB(215, 130, 255), ["Bottom"] = Color3.fromRGB(135, 45, 230) },
				["Legendary"] = { ["Order"] = 5, ["Top"] = Color3.fromRGB(255, 225, 90), ["Bottom"] = Color3.fromRGB(255, 140, 0) },
				["Exclusive"] = {
					["Order"] = 6,
					["Top"] = Color3.fromRGB(255, 110, 200),
					["Bottom"] = Color3.fromRGB(90, 170, 255),
					["Rainbow"] = true
				}
			},
			["Eggs"] = {
				["NinjaEgg"] = {
					["DisplayName"] = "Ninja Egg",
					["Icon"] = "rbxassetid://71994219450920",
					["Currency"] = "Wins",
					["Price"] = 100,
					["Pets"] = {
						{ ["Pet"] = "Ninja_Dog", ["Chance"] = 50, ["ChakraBoost"] = 1.1, ["Icon"] = "rbxassetid://97173075501541" },
						{ ["Pet"] = "Ninja_Cat", ["Chance"] = 30, ["ChakraBoost"] = 1.25, ["Icon"] = "rbxassetid://133660714903439" },
						{
							["Pet"] = "Ninja_Tanuki",
							["Chance"] = 15,
							["ChakraBoost"] = 1.5,
							["Icon"] = "rbxassetid://100764619186003"
						},
						{ ["Pet"] = "Ninja_Panda", ["Chance"] = 5, ["ChakraBoost"] = 2, ["Icon"] = "rbxassetid://116598639401243" }
					}
				},
				["NinkenEgg"] = {
					["DisplayName"] = "Hound Egg",
					["Icon"] = "rbxassetid://129623729402015",
					["Currency"] = "Wins",
					["Price"] = 10000,
					["Pets"] = {
						{
							["Pet"] = "Summon_NightHusky",
							["Chance"] = 45,
							["ChakraBoost"] = 1.75,
							["Icon"] = "rbxassetid://70995927210490"
						},
						{
							["Pet"] = "Summon_BellShiba",
							["Chance"] = 35,
							["ChakraBoost"] = 2,
							["Icon"] = "rbxassetid://114172692588897"
						},
						{
							["Pet"] = "Summon_AshWolf",
							["Chance"] = 15,
							["ChakraBoost"] = 2.5,
							["Icon"] = "rbxassetid://115781191341245"
						},
						{
							["Pet"] = "Summon_StormWolf",
							["Chance"] = 4,
							["ChakraBoost"] = 3,
							["Icon"] = "rbxassetid://109787073688513"
						},
						{
							["Pet"] = "Summon_ThunderWolf",
							["Chance"] = 1,
							["ChakraBoost"] = 4,
							["Icon"] = "rbxassetid://70677734014765"
						}
					}
				},
				["YokaiEgg"] = {
					["DisplayName"] = "Yokai Egg",
					["Icon"] = "rbxassetid://84806372597524",
					["Currency"] = "Wins",
					["Price"] = 500000000,
					["Pets"] = {
						{ ["Pet"] = "Yokai_Oni", ["Chance"] = 50, ["ChakraBoost"] = 3.5, ["Icon"] = "rbxassetid://91431069486513" },
						{ ["Pet"] = "Yokai_Kappa", ["Chance"] = 30, ["ChakraBoost"] = 4.5, ["Icon"] = "rbxassetid://86000178604821" },
						{ ["Pet"] = "Yokai_Tengu", ["Chance"] = 15, ["ChakraBoost"] = 6, ["Icon"] = "rbxassetid://84728537528270" },
						{ ["Pet"] = "Yokai_Raiju", ["Chance"] = 5, ["ChakraBoost"] = 8, ["Icon"] = "rbxassetid://112447646028019" }
					}
				},
				["SageEgg"] = {
					["DisplayName"] = "Sage Egg",
					["Icon"] = "rbxassetid://86098747086528",
					["Currency"] = "Wins",
					["Price"] = 40000000000,
					["Pets"] = {
						{
							["Pet"] = "Summon_LilyFrog",
							["Chance"] = 45,
							["ChakraBoost"] = 7,
							["Icon"] = "rbxassetid://113471281613394"
						},
						{
							["Pet"] = "Summon_GoldSerpent",
							["Chance"] = 32,
							["ChakraBoost"] = 8.5,
							["Icon"] = "rbxassetid://121859882387444"
						},
						{
							["Pet"] = "Summon_CrystalSnail",
							["Chance"] = 16,
							["ChakraBoost"] = 10,
							["Icon"] = "rbxassetid://114199789621286"
						},
						{
							["Pet"] = "Summon_BonsaiTortoise",
							["Chance"] = 6,
							["ChakraBoost"] = 14,
							["Icon"] = "rbxassetid://70397996669577"
						},
						{
							["Pet"] = "Summon_PeachMonkey",
							["Chance"] = 1,
							["ChakraBoost"] = 20,
							["Icon"] = "rbxassetid://74859203551666"
						}
					}
				},
				["ScoutEgg"] = {
					["DisplayName"] = "Scout Egg",
					["Icon"] = "rbxassetid://70803452157663",
					["Currency"] = "Wins",
					["Price"] = 1200000000000000,
					["Pets"] = {
						{
							["Pet"] = "Summon_ScrollHawk",
							["Chance"] = 50,
							["ChakraBoost"] = 24,
							["Icon"] = "rbxassetid://73507775991649"
						},
						{
							["Pet"] = "Summon_FrostbellFox",
							["Chance"] = 30,
							["ChakraBoost"] = 30,
							["Icon"] = "rbxassetid://88257777223379"
						},
						{
							["Pet"] = "Summon_ShadowCrow",
							["Chance"] = 15,
							["ChakraBoost"] = 38,
							["Icon"] = "rbxassetid://103518446256987"
						},
						{
							["Pet"] = "Summon_SickleWeasel",
							["Chance"] = 5,
							["ChakraBoost"] = 50,
							["Icon"] = "rbxassetid://109520761390073"
						}
					}
				},
				["ElementalEgg"] = {
					["DisplayName"] = "Elemental Egg",
					["Icon"] = "rbxassetid://132094069338019",
					["Currency"] = "Wins",
					["Price"] = 7e16,
					["Pets"] = {
						{
							["Pet"] = "Tail1_EmberLion",
							["Chance"] = 45,
							["ChakraBoost"] = 45,
							["Icon"] = "rbxassetid://121249855557787"
						},
						{
							["Pet"] = "Tail2_TideOtter",
							["Chance"] = 32,
							["ChakraBoost"] = 60,
							["Icon"] = "rbxassetid://73231718723180"
						},
						{
							["Pet"] = "Tail3_LeafFawn",
							["Chance"] = 16,
							["ChakraBoost"] = 80,
							["Icon"] = "rbxassetid://80755268407889"
						},
						{
							["Pet"] = "Tail4_StormWolf",
							["Chance"] = 6,
							["ChakraBoost"] = 100,
							["Icon"] = "rbxassetid://135373506184276"
						},
						{
							["Pet"] = "Sample_Voltlotl",
							["Chance"] = 1,
							["ChakraBoost"] = 125,
							["Icon"] = "rbxassetid://119950985727706"
						}
					}
				},
				["WisteriaEgg"] = {
					["DisplayName"] = "Wisteria Egg",
					["Icon"] = "rbxassetid://81988698090285",
					["Currency"] = "Wins",
					["Price"] = 1.5e21,
					["Pets"] = {
						{
							["Pet"] = "Wisteria_MessengerCrow",
							["Chance"] = 50,
							["ChakraBoost"] = 120,
							["Icon"] = "rbxassetid://140025206662524"
						},
						{
							["Pet"] = "Wisteria_MedicCat",
							["Chance"] = 30,
							["ChakraBoost"] = 150,
							["Icon"] = "rbxassetid://79758582473984"
						},
						{
							["Pet"] = "Wisteria_HunterFox",
							["Chance"] = 15,
							["ChakraBoost"] = 180,
							["Icon"] = "rbxassetid://124102315868850"
						},
						{
							["Pet"] = "Wisteria_WisteriaSerpent",
							["Chance"] = 5,
							["ChakraBoost"] = 220,
							["Icon"] = "rbxassetid://91511022164360"
						}
					}
				},
				["BreathingEgg"] = {
					["DisplayName"] = "Breathing Egg",
					["Icon"] = "rbxassetid://137387879321962",
					["Currency"] = "Wins",
					["Price"] = 7e22,
					["Pets"] = {
						{
							["Pet"] = "Breath_AquaSpirit",
							["Chance"] = 45,
							["ChakraBoost"] = 200,
							["Icon"] = "rbxassetid://88839440948063"
						},
						{
							["Pet"] = "Breath_FlameFang",
							["Chance"] = 30,
							["ChakraBoost"] = 250,
							["Icon"] = "rbxassetid://75710007229316"
						},
						{
							["Pet"] = "Breath_ThunderProwl",
							["Chance"] = 15,
							["ChakraBoost"] = 300,
							["Icon"] = "rbxassetid://74861261232264"
						},
						{
							["Pet"] = "Breath_WindBreeze",
							["Chance"] = 8,
							["ChakraBoost"] = 375,
							["Icon"] = "rbxassetid://79232198585901"
						},
						{
							["Pet"] = "Breath_MoonFlutter",
							["Chance"] = 2,
							["ChakraBoost"] = 450,
							["Icon"] = "rbxassetid://104799752176112"
						}
					}
				},
				["LanternEgg"] = {
					["DisplayName"] = "Lantern Egg",
					["Icon"] = "rbxassetid://124024258373842",
					["Currency"] = "Wins",
					["Price"] = 1.7e27,
					["Pets"] = {
						{
							["Pet"] = "Lantern_PaperMoth",
							["Chance"] = 50,
							["ChakraBoost"] = 450,
							["Icon"] = "rbxassetid://93569130691043"
						},
						{
							["Pet"] = "Lantern_ShojiTanuki",
							["Chance"] = 30,
							["ChakraBoost"] = 550,
							["Icon"] = "rbxassetid://87484982257438"
						},
						{
							["Pet"] = "Lantern_BiwaFrog",
							["Chance"] = 15,
							["ChakraBoost"] = 650,
							["Icon"] = "rbxassetid://85178416890817"
						},
						{
							["Pet"] = "Lantern_TatamiTortoise",
							["Chance"] = 5,
							["ChakraBoost"] = 800,
							["Icon"] = "rbxassetid://79977111983316"
						}
					}
				},
				["CrescentMoonEgg"] = {
					["DisplayName"] = "Crescent Moon Egg",
					["Icon"] = "rbxassetid://83791308703279",
					["Currency"] = "Wins",
					["Price"] = 8e28,
					["Pets"] = {
						{
							["Pet"] = "Crescent_FrostPeacock",
							["Chance"] = 45,
							["ChakraBoost"] = 700,
							["Icon"] = "rbxassetid://133939420696058"
						},
						{
							["Pet"] = "Crescent_CompassKoi",
							["Chance"] = 30,
							["ChakraBoost"] = 900,
							["Icon"] = "rbxassetid://92277010390375"
						},
						{
							["Pet"] = "Crescent_SixEyeOwl",
							["Chance"] = 15,
							["ChakraBoost"] = 1100,
							["Icon"] = "rbxassetid://124833638793570"
						},
						{
							["Pet"] = "Crescent_BloodBat",
							["Chance"] = 8,
							["ChakraBoost"] = 1350,
							["Icon"] = "rbxassetid://91911047661700"
						},
						{
							["Pet"] = "Crescent_PlumDragon",
							["Chance"] = 2,
							["ChakraBoost"] = 1600,
							["Icon"] = "rbxassetid://130543335748119"
						}
					}
				},
				["SummonEgg"] = {
					["DisplayName"] = "Summon Egg",
					["Icon"] = "rbxassetid://86872006418572",
					["Currency"] = "Robux",
					["Price"] = 10,
					["Products"] = { [1] = 3732751222, [3] = 3732751339 },
					["Pets"] = {
						{
							["Pet"] = "Summon_FlameToad",
							["Chance"] = 50,
							["BestPercent"] = 125,
							["Icon"] = "rbxassetid://108810713011472"
						},
						{
							["Pet"] = "Summon_WhiteSerpent",
							["Chance"] = 30,
							["BestPercent"] = 150,
							["Icon"] = "rbxassetid://114267205621644"
						},
						{
							["Pet"] = "Summon_AzureSlug",
							["Chance"] = 15,
							["BestPercent"] = 200,
							["Icon"] = "rbxassetid://125995252303488"
						},
						{
							["Pet"] = "Summon_BoulderTortoise",
							["Chance"] = 5,
							["BestPercent"] = 300,
							["Icon"] = "rbxassetid://77501798602263"
						}
					}
				},
				["SpiritBeastEgg"] = {
					["DisplayName"] = "Spirit Beast Egg",
					["Icon"] = "rbxassetid://125818350249434",
					["Currency"] = "Robux",
					["Price"] = 10,
					["Products"] = { [1] = 3732751537, [3] = 3732751647 },
					["Pets"] = {
						{
							["Pet"] = "Tail5_CrystalRam",
							["Chance"] = 45,
							["ChakraBoost"] = 1250,
							["Icon"] = "rbxassetid://83204618571695"
						},
						{
							["Pet"] = "Tail6_GaleRabbit",
							["Chance"] = 32,
							["ChakraBoost"] = 1800,
							["Icon"] = "rbxassetid://115942544797090"
						},
						{
							["Pet"] = "Tail7_ShadowTiger",
							["Chance"] = 16,
							["ChakraBoost"] = 2500,
							["Icon"] = "rbxassetid://77856232663948"
						},
						{
							["Pet"] = "Tail8_StarDragon",
							["Chance"] = 6,
							["ChakraBoost"] = 3200,
							["Icon"] = "rbxassetid://116835014046419"
						},
						{
							["Pet"] = "Tail9_FoxfireFox",
							["Chance"] = 1,
							["ChakraBoost"] = 5300,
							["Icon"] = "rbxassetid://102872795800704"
						}
					}
				}
			},
			["BestPetBoost"] = 1,
			["AdminPets"] = { { ["Pet"] = "Admin_RagingFox", ["BestPercent"] = 500, ["Rarity"] = "Exclusive", ["Percent"] = 0 } },
			["ShopPets"] = {
				{
					["Pet"] = "Boss_SandTanuki",
					["BestPercent"] = 150,
					["Rarity"] = "Legendary",
					["Percent"] = 0,
					["Icon"] = "rbxassetid://95282986067451"
				}
			},
			["LeaderboardPets"] = {
				{
					["Pet"] = "LB_GoldChampion",
					["BestPercent"] = 400,
					["Rarity"] = "Exclusive",
					["Percent"] = 0,
					["Rank"] = "#1",
					["Icon"] = "rbxassetid://123571520939919"
				},
				{
					["Pet"] = "LB_SilverChampion",
					["BestPercent"] = 300,
					["Rarity"] = "Exclusive",
					["Percent"] = 0,
					["Rank"] = "#2",
					["Icon"] = "rbxassetid://80470598114209"
				},
				{
					["Pet"] = "LB_BronzeChampion",
					["BestPercent"] = 250,
					["Rarity"] = "Exclusive",
					["Percent"] = 0,
					["Rank"] = "#3",
					["Icon"] = "rbxassetid://123235791654069"
				},
				{
					["Pet"] = "LB_TopTenStar",
					["BestPercent"] = 175,
					["Rarity"] = "Exclusive",
					["Percent"] = 0,
					["Rank"] = "#4-10",
					["Icon"] = "rbxassetid://108356438512905"
				}
			}
		},
		["EnemyConfig"] = {
			["Types"] = {
				["EnemySimple"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Enemy",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80
				},
				["NinjaKonoha"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Leaf Genin",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Konoha",
					["Avatar"] = {
						["shirt"] = 4344795784,
						["pants"] = 4344872585,
						["hair"] = "13947711266",
						["hat"] = "11297708",
						["back"] = "4376987782"
					}
				},
				["NinjaKonohaScout"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Leaf Scout",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "KonohaScout",
					["Avatar"] = { ["shirt"] = 4344795784, ["pants"] = 4344872585, ["hat"] = "46839155", ["back"] = "4376987782" }
				},
				["NinjaSakura"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sakura Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["Avatar"] = {
						["hair"] = "99407223085596",
						["face"] = "89224153378250",
						["back"] = "111674767074382",
						["waist"] = "72372290353525",
						["skin"] = "f2d2bf",
						["top"] = "f4a6c4",
						["legs"] = "5a2e48"
					}
				},
				["NinjaPasir"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sand Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hair"] = "435111975",
						["hat"] = "11297708",
						["back"] = "4376987782",
						["skin"] = "d9a878",
						["top"] = "c8a46a",
						["legs"] = "8a6a44"
					}
				},
				["NinjaKabut"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Mist Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["Avatar"] = { ["hat"] = "1309911", ["back"] = "4377041941", ["skin"] = "e8d0b8", ["top"] = "5c6b75", ["legs"] = "3a4650" }
				},
				["NinjaAwan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Cloud Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Awan",
					["Avatar"] = {
						["hair"] = "13947637744",
						["hat"] = "210016147",
						["back"] = "4376987782",
						["skin"] = "b8835a",
						["top"] = "e8ecf0",
						["legs"] = "3a3f4a"
					}
				},
				["NinjaBatu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Stone Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 11,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["Avatar"] = {
						["hair"] = "113547054255748",
						["hat"] = "11297708",
						["back"] = "4376987782",
						["skin"] = "e6bc94",
						["top"] = "8a3a2a",
						["legs"] = "5e4b37"
					}
				},
				["NinjaHujan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Rain Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Hujan",
					["Avatar"] = {
						["hat"] = "46839155",
						["back"] = "4377041941",
						["skin"] = "d8c0a8",
						["top"] = "3a3f46",
						["legs"] = "2a2e34"
					}
				},
				["NinjaAirTerjun"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Waterfall Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "AirTerjun",
					["Avatar"] = {
						["hair"] = "13947711266",
						["hat"] = "210016147",
						["back"] = "4376987782",
						["skin"] = "f0c8a0",
						["top"] = "2f8aa0",
						["legs"] = "2a4a5a"
					}
				},
				["NinjaTopeng"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Masked Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["Avatar"] = { ["shirt"] = 4344795784, ["pants"] = 4344872585, ["hat"] = "46839135", ["back"] = "4377041941" }
				},
				["NinjaGugur"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Autumn Wanderer",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Gugur",
					["Avatar"] = {
						["hair"] = "435111975",
						["hat"] = "11297708",
						["back"] = "4377041941",
						["top"] = "c86a2a",
						["legs"] = "5e4632"
					}
				},
				["NinjaSalju"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Snow Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Salju",
					["Avatar"] = {
						["hat"] = "46839135",
						["back"] = "4376987782",
						["skin"] = "f6dcc8",
						["top"] = "cfe4f2",
						["legs"] = "7c8c9a"
					}
				},
				["NinjaApi"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Flame Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hair"] = "113547054255748",
						["hat"] = "3916653334",
						["back"] = "4377041941",
						["skin"] = "d8a888",
						["top"] = "6a1a14",
						["legs"] = "2a1c1c"
					}
				},
				["NinjaPelarian"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Rogue Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pelarian",
					["Avatar"] = {
						["shirt"] = 4344795784,
						["pants"] = 4344872585,
						["hair"] = "13947711266",
						["hat"] = "3916653334",
						["back"] = "4377041941"
					}
				},
				["NinjaSage"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sage Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sage",
					["Avatar"] = { ["hat"] = "160207390", ["back"] = "4376987782", ["top"] = "e8a03a", ["legs"] = "3a6a2e" }
				},
				["NinjaBulan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Moon Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "13947637744",
						["hat"] = "46839135",
						["back"] = "129283556378893",
						["skin"] = "eee8f4",
						["top"] = "d8d4ea",
						["legs"] = "5e5a80"
					}
				},
				["BossSand"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sand Leader",
					["Scale"] = 1.6,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 6.5,
					["AttackCooldown"] = 1.4,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["MiniBoss"] = true,
					["Avatar"] = {
						["shirt"] = 4344795784,
						["pants"] = 4344872585,
						["hat"] = "84291874869414",
						["face"] = "17695667",
						["back"] = "85100679928543",
						["skin"] = "d9a878"
					}
				},
				["BossStone"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Stone Leader",
					["Scale"] = 1.7,
					["WalkSpeed"] = 11,
					["Damage"] = 1,
					["AttackRange"] = 6.8,
					["AttackCooldown"] = 1.5,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "13196590211",
						["waist"] = "102558743999202",
						["back"] = "140172909562458",
						["skin"] = "c99a74",
						["top"] = "6e6252",
						["legs"] = "4a4036"
					}
				},
				["BossMasked"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Masked Captain",
					["Scale"] = 1.8,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 7,
					["AttackCooldown"] = 1.2,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["MiniBoss"] = true,
					["Avatar"] = {
						["shirt"] = 4344795784,
						["pants"] = 4344872585,
						["hair"] = "13947711266",
						["hat"] = "118732371590426",
						["back"] = "15938302930",
						["shoulders"] = "15705130233"
					}
				},
				["BossFlame"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Flame Lord",
					["Scale"] = 1.9,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 7.4,
					["AttackCooldown"] = 1.3,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "93544578605579",
						["hat"] = "137910150798027",
						["front"] = "120136113852755",
						["back"] = "95863207053482",
						["skin"] = "c8906a",
						["top"] = "3a1410",
						["legs"] = "1e1010"
					}
				},
				["BossMoon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Moon Goddess",
					["Scale"] = 2,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 7.8,
					["AttackCooldown"] = 1.2,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "14540808920",
						["hat"] = "125058487748740",
						["back"] = "13674397916",
						["waist"] = "133316746616527",
						["skin"] = "f4eef8",
						["top"] = "ece8f6",
						["legs"] = "cfc8e6"
					}
				},
				["W2Scout"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Desert Scout",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "112084899010159",
						["neck"] = "89103889091081",
						["skin"] = "d9a878",
						["top"] = "d8b070",
						["legs"] = "7a5a3a"
					}
				},
				["W2DuneRunner"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Dune Runner",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = { ["hat"] = "84291874869414", ["skin"] = "c99a6a", ["top"] = "e6cf9a", ["legs"] = "b89a60" }
				},
				["W2Cactus"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Cactus Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "13455370853",
						["neck"] = "87511622858165",
						["skin"] = "d9a878",
						["top"] = "5a8a3a",
						["legs"] = "3a5a2a"
					}
				},
				["W2Caravan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Caravan Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "84291874869414",
						["face"] = "17695667",
						["back"] = "4377041941",
						["skin"] = "c99a6a",
						["top"] = "8a5a3a",
						["legs"] = "4a3424"
					}
				},
				["W2Canyon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Canyon Raider",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "79563218136555",
						["face"] = "84630631863946",
						["waist"] = "131482371415557",
						["skin"] = "d8a888",
						["top"] = "a03a22",
						["legs"] = "4a2018"
					}
				},
				["W2Bone"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Bone Collector",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["face"] = "127652208096315",
						["neck"] = "139269848301567",
						["skin"] = "e8d0b8",
						["top"] = "e8e4d8",
						["legs"] = "8a8270"
					}
				},
				["W2Thief"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Bazaar Thief",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "107975704351033",
						["face"] = "118776317756938",
						["skin"] = "d9a878",
						["top"] = "8a3a8a",
						["legs"] = "3a2a4a"
					}
				},
				["W2Oasis"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Oasis Guardian",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "111724157523069",
						["back"] = "117709445527647",
						["skin"] = "b8835a",
						["top"] = "2a9a8a",
						["legs"] = "1e5a54"
					}
				},
				["W2Ruin"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Ruin Sentinel",
					["Scale"] = 1,
					["WalkSpeed"] = 11,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "126404210003432",
						["front"] = "82820431535078",
						["skin"] = "c99a74",
						["top"] = "8a8270",
						["legs"] = "5a5446"
					}
				},
				["W2Puppeteer"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Puppeteer",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "160207390",
						["back"] = "15938302930",
						["skin"] = "e8d0b8",
						["top"] = "3a2a4a",
						["legs"] = "1e1a2a"
					}
				},
				["W2Wind"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Wind Dancer",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hair"] = "13947637744",
						["hat"] = "46839155",
						["back"] = "85100679928543",
						["skin"] = "e8d0b8",
						["top"] = "cfe0f0",
						["legs"] = "6a8aa0"
					}
				},
				["W2Crystal"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Crystal Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "100295927461165",
						["face"] = "85853851793054",
						["back"] = "115607408237680",
						["shoulders"] = "136309350499812",
						["skin"] = "f0dcc8",
						["top"] = "2a8a7a",
						["legs"] = "1e3a3a"
					}
				},
				["W2Genin"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sand Genin",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "84247140606712",
						["neck"] = "126354877209669",
						["back"] = "138911126058696",
						["skin"] = "d9a878",
						["top"] = "c8a46a",
						["legs"] = "6a4a2a"
					}
				},
				["W2Jonin"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sand Jonin",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "84291874869414",
						["shoulders"] = "15705130233",
						["back"] = "4376987782",
						["skin"] = "c99a6a",
						["top"] = "6a4a2a",
						["legs"] = "3a2a1a"
					}
				},
				["W2Elite"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Sand Elite Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "130700528731750",
						["face"] = "124787501657993",
						["back"] = "129689619291893",
						["shoulders"] = "80612763409571",
						["skin"] = "d9a878",
						["top"] = "7a2a22",
						["legs"] = "2a1a1a"
					}
				},
				["BossCactus"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Cactus King",
					["Scale"] = 2,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 7.8,
					["AttackCooldown"] = 1.4,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "13470067616",
						["back"] = "5618149002",
						["skin"] = "6a9a4a",
						["top"] = "3f7a34",
						["legs"] = "2a4a24"
					}
				},
				["BossBone"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Bone Warlord",
					["Scale"] = 2.1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 8.1,
					["AttackCooldown"] = 1.3,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "91774854255431",
						["back"] = "112992429101491",
						["waist"] = "131482371415557",
						["skin"] = "ece8dc",
						["top"] = "d8d2c0",
						["legs"] = "6a6456"
					}
				},
				["BossRuin"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Ruin Guardian",
					["Scale"] = 2.2,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 8.4,
					["AttackCooldown"] = 1.4,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "118895010715726",
						["back"] = "101422633590366",
						["shoulders"] = "95730049866711",
						["skin"] = "a89a80",
						["top"] = "1e1e24",
						["legs"] = "4a463c"
					}
				},
				["BossCrystal"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Crystal Shinobi",
					["Scale"] = 2.3,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 8.7,
					["AttackCooldown"] = 1.2,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "105151880291832,131327890901994",
						["back"] = "89182347210270",
						["shoulders"] = "98573464220041,136309350499812",
						["skin"] = "f6e4c8",
						["top"] = "2a4a8a",
						["legs"] = "1a2440"
					}
				},
				["BossSandKage"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Gaara",
					["Scale"] = 2.5,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 9.4,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["MiniBoss"] = true,
					["Look"] = "Gaara"
				},
				["W3Zetsu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "White Zetsu",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = { ["hat"] = "18891349692", ["skin"] = "f4f2ec", ["top"] = "eeece4", ["legs"] = "d8d6cc" }
				},
				["W3SporeZetsu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Spore Zetsu",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "95990317940694",
						["shoulders"] = "88865281732066",
						["skin"] = "f4f2ec",
						["top"] = "c8bedc",
						["legs"] = "8a82a0"
					}
				},
				["W3RockClone"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Rock Clone",
					["Scale"] = 1,
					["WalkSpeed"] = 11,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["Avatar"] = {
						["face"] = "138648133743065",
						["back"] = "86805879700566",
						["skin"] = "a49cb6",
						["top"] = "5e5670",
						["legs"] = "3a3448"
					}
				},
				["W3MistGenin"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Mist Genin",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["Avatar"] = {
						["hat"] = "82539154318936",
						["shoulders"] = "92204843763863",
						["skin"] = "eadccc",
						["top"] = "6a7c8a",
						["legs"] = "2e3a44"
					}
				},
				["W3MistHunter"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Mist Hunter-nin",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["Avatar"] = {
						["hair"] = "7259123616",
						["face"] = "17243338638",
						["back"] = "13438905797",
						["skin"] = "eee4d8",
						["top"] = "3e5466",
						["legs"] = "1e2a34"
					}
				},
				["W3BoneZetsu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Bone Zetsu",
					["Scale"] = 1,
					["WalkSpeed"] = 12,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hat"] = "127039402284861",
						["shoulders"] = "97001528208968",
						["skin"] = "f2ece2",
						["top"] = "ebe4d8",
						["legs"] = "a89c8a"
					}
				},
				["W3DustWalker"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Dust Walker",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Pasir",
					["Avatar"] = {
						["hat"] = "130746090256605",
						["face"] = "73855804601463",
						["back"] = "127341349061065",
						["skin"] = "e8e0d4",
						["top"] = "f2ece2",
						["legs"] = "b8ae9e"
					}
				},
				["W3MagmaNinja"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Magma Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hat"] = "8786946028",
						["face"] = "138229082672017",
						["skin"] = "c8906a",
						["top"] = "3e3236",
						["legs"] = "1e1618"
					}
				},
				["W3EmberZetsu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Ember Zetsu",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hat"] = "5858756338",
						["face"] = "96333577824660",
						["back"] = "13038441562",
						["skin"] = "f4f2ec",
						["top"] = "8a2a14",
						["legs"] = "2a1c1c"
					}
				},
				["W3AcidClone"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Acid Clone",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["Avatar"] = {
						["hair"] = "93395865535926",
						["face"] = "110903465015720",
						["waist"] = "85406333052965",
						["skin"] = "8adf6a",
						["top"] = "3a4238",
						["legs"] = "263024"
					}
				},
				["W3GravityGuard"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Otsutsuki Warden",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["Avatar"] = {
						["hat"] = "72456998282401",
						["face"] = "139877266513690",
						["back"] = "93131428951135",
						["skin"] = "f0ecf4",
						["top"] = "3a3050",
						["legs"] = "221c30"
					},
					["Orbit"] = {
						["Count"] = 4,
						["Radius"] = 3.4,
						["Height"] = 0.6,
						["Speed"] = 1.8,
						["Size"] = 1,
						["Color"] = "5a5070",
						["Glow"] = "b05aff",
						["Light"] = false,
						["Sparks"] = 1
					}
				},
				["W3YukiClan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Yuki Clan Ninja",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Salju",
					["Avatar"] = {
						["hat"] = "13490763681",
						["waist"] = "127400822895898",
						["skin"] = "f4ece4",
						["top"] = "5a8a80",
						["legs"] = "2e4a46"
					}
				},
				["W3KaguyaClan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Kaguya Clan Warrior",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "77645930521012",
						["face"] = "83192613873131",
						["back"] = "89684611597746",
						["waist"] = "18936152976",
						["skin"] = "f2ece8",
						["top"] = "d8d0e0",
						["legs"] = "4a3a5a"
					}
				},
				["W3VolcanoZetsu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Volcano Zetsu",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hat"] = "9859490409",
						["face"] = "128826494743500",
						["waist"] = "82696946640635",
						["skin"] = "f4f2ec",
						["top"] = "5a1a0e",
						["legs"] = "1e1214"
					}
				},
				["W3KaguyaGuard"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Kaguya\'s Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hat"] = "110518090012007",
						["face"] = "132362776293457",
						["back"] = "108067885100605",
						["skin"] = "f4eef8",
						["top"] = "e6e2f0",
						["legs"] = "8a7ab0"
					}
				},
				["BossBlackZetsu"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Black Zetsu",
					["Scale"] = 2.4,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 9,
					["AttackCooldown"] = 1.4,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["MiniBoss"] = true,
					["Avatar"] = {
						["neck"] = "128591620423322",
						["face"] = "92819556426280",
						["back"] = "17850106201",
						["skin"] = "16161a",
						["top"] = "1e1e24",
						["legs"] = "16161a"
					}
				},
				["BossHaku"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Haku",
					["Scale"] = 2.5,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 9.2,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Salju",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "85606384064354",
						["face"] = "75749198199192",
						["skin"] = "f4e6da",
						["top"] = "4f7f6c",
						["legs"] = "2c4a40"
					},
					["Orbit"] = {
						["Shape"] = "Mirror",
						["Count"] = 6,
						["Radius"] = 3.6,
						["Height"] = 0.4,
						["Speed"] = 0.7,
						["Size"] = 1,
						["Color"] = "cfeaff",
						["Glow"] = "bff0ff",
						["Light"] = false,
						["Sparks"] = 2
					}
				},
				["BossKimimaro"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Kimimaro",
					["Scale"] = 2.6,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 9.6,
					["AttackCooldown"] = 1.2,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "98469645990190",
						["face"] = "14556063267",
						["back"] = "118477015153754",
						["waist"] = "90494997577193",
						["skin"] = "f2ece8",
						["top"] = "e8e4ee",
						["legs"] = "d8d2e2"
					}
				},
				["BossInfernoTitan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Inferno Titan",
					["Scale"] = 2.7,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 10,
					["AttackCooldown"] = 1.3,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "96874002027437",
						["back"] = "123391953379286",
						["shoulders"] = "133508054009094,98439210074498",
						["skin"] = "6a2a1a",
						["top"] = "1e1214",
						["legs"] = "120c10"
					}
				},
				["BossKaguya"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Kaguya Otsutsuki",
					["Scale"] = 2.9,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 10.5,
					["AttackCooldown"] = 1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "128758646042964",
						["hat"] = "106087213873848",
						["face"] = "118764337827208",
						["back"] = "16193824338",
						["skin"] = "f4eef8",
						["top"] = "f2eef8",
						["legs"] = "d6cfe6"
					}
				},
				["W4LesserDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Lesser Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hat"] = "4740146170",
						["face"] = "107553587292565",
						["skin"] = "c9b8a8",
						["top"] = "4a3a3a",
						["legs"] = "2a2222"
					}
				},
				["W4VillageDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Village Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "93625642917714",
						["face"] = "17360534555",
						["back"] = "15938302930",
						["skin"] = "d8c8b8",
						["top"] = "3c4a3a",
						["legs"] = "1e241e"
					}
				},
				["W4SwampDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Swamp Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["Avatar"] = {
						["hat"] = "4740157561",
						["face"] = "113058225308863",
						["skin"] = "8a9a7a",
						["top"] = "3a4a30",
						["legs"] = "222a1c"
					}
				},
				["W4DrumDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Drum Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "16390137207",
						["back"] = "110756614964818",
						["skin"] = "e0c8b0",
						["top"] = "6a3a2a",
						["legs"] = "2a1a14"
					}
				},
				["W4SpiderDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Spider Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "90527506575481",
						["face"] = "107553587292565",
						["back"] = "97457682525267",
						["skin"] = "f4f0ec",
						["top"] = "eeeeee",
						["legs"] = "c8c8d0"
					}
				},
				["W4SpiderBrute"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Spider Brute",
					["Scale"] = 1,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["Avatar"] = {
						["hat"] = "4740157561",
						["back"] = "14796907392",
						["skin"] = "e8e4e0",
						["top"] = "5a5a66",
						["legs"] = "2a2a30"
					}
				},
				["W4TrainDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Train Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["Avatar"] = {
						["hat"] = "105057251773278",
						["face"] = "17360534555",
						["back"] = "9363590522",
						["skin"] = "c8b4c8",
						["top"] = "3a2a4a",
						["legs"] = "1e1626"
					}
				},
				["W4LanternDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Lantern Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["Avatar"] = {
						["hair"] = "116862969654417",
						["face"] = "123285551927084",
						["back"] = "92082463596160",
						["skin"] = "f4e8e0",
						["top"] = "8a1a2a",
						["legs"] = "3a0e16"
					}
				},
				["W4ObiDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Obi Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["Avatar"] = {
						["hair"] = "116862969654417",
						["hat"] = "14366448595",
						["face"] = "107553587292565",
						["back"] = "133277361301111",
						["skin"] = "f2e2d8",
						["top"] = "c83a5a",
						["legs"] = "5a1a2a"
					}
				},
				["W4MaskDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Masked Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["Avatar"] = {
						["face"] = "15099071051",
						["back"] = "9057436918",
						["skin"] = "d0bca8",
						["top"] = "2a3a5a",
						["legs"] = "141e30"
					}
				},
				["W4PotDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Pot Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["Avatar"] = {
						["hat"] = "16390115266",
						["face"] = "107553587292565",
						["back"] = "82289888765278",
						["skin"] = "9ab0c8",
						["top"] = "4a5a7a",
						["legs"] = "2a3448"
					}
				},
				["W4LowerRank"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Lower Rank Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "93625642917714",
						["face"] = "118609575151819",
						["back"] = "15938302930",
						["skin"] = "e4d4c4",
						["top"] = "1e1e2a",
						["legs"] = "12121a"
					}
				},
				["W4CastleDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Castle Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hat"] = "105057251773278",
						["face"] = "17360534555",
						["back"] = "16673064362",
						["skin"] = "bcaad0",
						["top"] = "2e2440",
						["legs"] = "16121e"
					}
				},
				["W4UpperGuard"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Upper Rank Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hair"] = "90527506575481",
						["hat"] = "16390137207",
						["face"] = "107553587292565",
						["back"] = "9363590522",
						["skin"] = "f0e6dc",
						["top"] = "6a0e1a",
						["legs"] = "1e0a0e"
					}
				},
				["W4UpperRank"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Upper Rank Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hat"] = "78789077971868",
						["face"] = "118609575151819",
						["back"] = "15938302930",
						["waist"] = "111889027091417",
						["skin"] = "e8dcd0",
						["top"] = "2a0e1e",
						["legs"] = "12060c"
					}
				},
				["BossSwampLord"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Swamp Demon Lord",
					["Scale"] = 2.4,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 9,
					["AttackCooldown"] = 1.3,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Kabut",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "16390137207",
						["face"] = "4963340721",
						["back"] = "15938302930",
						["waist"] = "111889027091417",
						["skin"] = "6a7a5a",
						["top"] = "1e2a18",
						["legs"] = "12180e"
					}
				},
				["BossSpiderPatriarch"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Spider Demon Patriarch",
					["Scale"] = 2.7,
					["WalkSpeed"] = 13,
					["Damage"] = 1,
					["AttackRange"] = 9.6,
					["AttackCooldown"] = 1.4,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "4740146170",
						["face"] = "113058225308863",
						["back"] = "14796907392",
						["skin"] = "dcd8d4",
						["top"] = "2a2a34",
						["legs"] = "16161c"
					}
				},
				["BossOiranDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Oiran Demon",
					["Scale"] = 2.6,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 9.6,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "116862969654417",
						["hat"] = "16390137207,14366448595",
						["face"] = "118609575151819",
						["back"] = "92082463596160",
						["waist"] = "84923627089930",
						["skin"] = "f4e4dc",
						["top"] = "a01a3a",
						["legs"] = "2a0a14"
					}
				},
				["BossDemonSwordsman"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Demon Swordsman",
					["Scale"] = 2.7,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 10,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "74885507347903",
						["hat"] = "78789077971868",
						["face"] = "113058225308863",
						["back"] = "9057436918",
						["skin"] = "e8d8c8",
						["top"] = "4a1a3a",
						["legs"] = "1e0c18"
					}
				},
				["BossAkaza"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Akaza",
					["Scale"] = 3,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 10.5,
					["AttackCooldown"] = 0.9,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["MiniBoss"] = true,
					["Look"] = "Akaza"
				},
				["BossDemonKing"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Demon King",
					["Scale"] = 3,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 10.5,
					["AttackCooldown"] = 1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "78789077971868",
						["face"] = "107553587292565",
						["back"] = "16673064362",
						["waist"] = "111889027091417",
						["skin"] = "f4ece4",
						["top"] = "121216",
						["legs"] = "0a0a0e"
					},
					["Orbit"] = {
						["Count"] = 6,
						["Radius"] = 3.6,
						["Height"] = 0.6,
						["Speed"] = 1.4,
						["Size"] = 0.9,
						["Color"] = "2a0008",
						["Glow"] = "ff1a3a",
						["Light"] = false,
						["Sparks"] = 2
					}
				},
				["W5BiwaServant"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Biwa Servant",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "116862969654417",
						["face"] = "118609575151819",
						["back"] = "92082463596160",
						["skin"] = "e8dcd4",
						["top"] = "2a1a3a",
						["legs"] = "140c1e"
					}
				},
				["W5CorridorDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Corridor Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hat"] = "105057251773278",
						["face"] = "17360534555",
						["back"] = "15938302930",
						["skin"] = "c8b8d8",
						["top"] = "3a2450",
						["legs"] = "1a1028"
					}
				},
				["W5FrostDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Frost Lotus Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Salju",
					["Avatar"] = {
						["hair"] = "90527506575481",
						["hat"] = "4740157561",
						["face"] = "107553587292565",
						["skin"] = "eef2fa",
						["top"] = "9ab4d8",
						["legs"] = "4a5a78"
					}
				},
				["W5InvertedDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Inverted Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["Avatar"] = {
						["hat"] = "4740146170",
						["face"] = "123285551927084",
						["back"] = "9363590522",
						["skin"] = "d4c4b4",
						["top"] = "402a1e",
						["legs"] = "1e140e"
					}
				},
				["W5StairDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Stairway Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "93625642917714",
						["face"] = "113058225308863",
						["back"] = "14796907392",
						["skin"] = "b8a8a0",
						["top"] = "2e2220",
						["legs"] = "161010"
					}
				},
				["W5BiwaGuard"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Biwa Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["Avatar"] = {
						["hair"] = "116862969654417",
						["hat"] = "14366448595",
						["face"] = "15099071051",
						["back"] = "133277361301111",
						["skin"] = "f0e0d8",
						["top"] = "5a1030",
						["legs"] = "240814"
					}
				},
				["W5CrescentDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Crescent Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 5.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "74885507347903",
						["face"] = "118609575151819",
						["back"] = "9057436918",
						["skin"] = "e0d0c4",
						["top"] = "241a3a",
						["legs"] = "100c1a"
					}
				},
				["W5MoonSwordsman"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Moon Swordsman",
					["Scale"] = 1,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Topeng",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "78789077971868",
						["face"] = "17360534555",
						["back"] = "9057436918",
						["waist"] = "111889027091417",
						["skin"] = "e4d4c8",
						["top"] = "3a1a2a",
						["legs"] = "160a10"
					}
				},
				["W5MoonGuard"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Moon Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hair"] = "74885507347903",
						["hat"] = "16390137207",
						["face"] = "118609575151819",
						["back"] = "9363590522",
						["skin"] = "dcc8b8",
						["top"] = "4a0e2a",
						["legs"] = "1a0610"
					}
				},
				["W5RubbleDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Rubble Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Batu",
					["Avatar"] = {
						["hat"] = "4740146170",
						["face"] = "4963340721",
						["back"] = "16673064362",
						["skin"] = "a8988c",
						["top"] = "3a3036",
						["legs"] = "1a1418"
					}
				},
				["W5FleshDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Flesh Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hat"] = "78789077971868",
						["face"] = "17360534555",
						["back"] = "14796907392",
						["skin"] = "c88a8a",
						["top"] = "6a0e1e",
						["legs"] = "2a040c"
					}
				},
				["W5HeartGuard"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Muzan\'s Guard",
					["Scale"] = 1,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hair"] = "90527506575481",
						["hat"] = "78789077971868",
						["face"] = "107553587292565",
						["back"] = "16673064362",
						["waist"] = "111889027091417",
						["skin"] = "f0e4dc",
						["top"] = "1e0a1e",
						["legs"] = "0e040e"
					}
				},
				["W5CityDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Castle Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "16390137207",
						["face"] = "113058225308863",
						["back"] = "15938302930",
						["skin"] = "d8c4b4",
						["top"] = "2a2a30",
						["legs"] = "141418"
					}
				},
				["W5LastNightDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Last Night Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 18,
					["Damage"] = 1,
					["AttackRange"] = 6,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hat"] = "105057251773278",
						["face"] = "118609575151819",
						["back"] = "16673064362",
						["waist"] = "111889027091417",
						["skin"] = "e8dcd0",
						["top"] = "300a24",
						["legs"] = "140410"
					}
				},
				["W5ProgenitorBlood"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Progenitor\'s Blood",
					["Scale"] = 1,
					["WalkSpeed"] = 18,
					["Damage"] = 1,
					["AttackRange"] = 6.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["Avatar"] = {
						["hair"] = "74885507347903",
						["hat"] = "78789077971868",
						["face"] = "107553587292565",
						["back"] = "15938302930",
						["waist"] = "111889027091417",
						["skin"] = "f4ece4",
						["top"] = "16060c",
						["legs"] = "0a0206"
					}
				},
				["W5ThunderDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Thunder Demon",
					["Scale"] = 1,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 4.5,
					["AttackCooldown"] = 1.6,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["Avatar"] = {
						["hair"] = "90617874501590",
						["hat"] = "93625642917714",
						["face"] = "107553587292565",
						["back"] = "9363590522",
						["skin"] = "e4d8cc",
						["top"] = "1e1e26",
						["legs"] = "c8a020"
					}
				},
				["BossKaigaku"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Kaigaku",
					["Scale"] = 2.8,
					["WalkSpeed"] = 18,
					["Damage"] = 1,
					["AttackRange"] = 10,
					["AttackCooldown"] = 0.9,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["MiniBoss"] = true,
					["Look"] = "Kaigaku"
				},
				["BossNakime"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Nakime",
					["Scale"] = 2.9,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 10,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["MiniBoss"] = true,
					["Look"] = "Nakime"
				},
				["BossDouma"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Douma",
					["Scale"] = 2.9,
					["WalkSpeed"] = 16,
					["Damage"] = 1,
					["AttackRange"] = 10,
					["AttackCooldown"] = 1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Salju",
					["MiniBoss"] = true,
					["Look"] = "Douma"
				},
				["BossBiwaDemon"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Biwa Demon",
					["Scale"] = 2.8,
					["WalkSpeed"] = 15,
					["Damage"] = 1,
					["AttackRange"] = 10,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Sakura",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hair"] = "116862969654417",
						["hat"] = "14366448595",
						["face"] = "118609575151819",
						["back"] = "92082463596160",
						["waist"] = "84923627089930",
						["skin"] = "f4ece8",
						["top"] = "2a1440",
						["legs"] = "120a1e"
					}
				},
				["BossKokushibo"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Kokushibo",
					["Scale"] = 3,
					["WalkSpeed"] = 17,
					["Damage"] = 1,
					["AttackRange"] = 11,
					["AttackCooldown"] = 0.9,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Bulan",
					["MiniBoss"] = true,
					["Look"] = "Kokushibo"
				},
				["BossCastleAbomination"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Castle Abomination",
					["Scale"] = 3.2,
					["WalkSpeed"] = 14,
					["Damage"] = 1,
					["AttackRange"] = 11,
					["AttackCooldown"] = 1.1,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["MiniBoss"] = true,
					["Avatar"] = {
						["hat"] = "78789077971868",
						["face"] = "4963340721",
						["back"] = "14796907392",
						["waist"] = "111889027091417",
						["skin"] = "b06a6a",
						["top"] = "4a0818",
						["legs"] = "1e0208"
					},
					["Orbit"] = {
						["Count"] = 5,
						["Radius"] = 4,
						["Height"] = 0.8,
						["Speed"] = 1.1,
						["Size"] = 1,
						["Color"] = "3a0010",
						["Glow"] = "ff2a4a",
						["Light"] = false,
						["Sparks"] = 2
					}
				},
				["BossMuzan"] = {
					["Template"] = "EnemySimple",
					["DisplayName"] = "Muzan",
					["Scale"] = 3.2,
					["WalkSpeed"] = 18,
					["Damage"] = 1,
					["AttackRange"] = 11.5,
					["AttackCooldown"] = 0.8,
					["HitDelay"] = 0.3,
					["AggroRange"] = 80,
					["Outfit"] = "Api",
					["MiniBoss"] = true,
					["Look"] = "Muzan",
					["Orbit"] = {
						["Count"] = 8,
						["Radius"] = 4.2,
						["Height"] = 0.6,
						["Speed"] = 1.6,
						["Size"] = 0.9,
						["Color"] = "2a0008",
						["Glow"] = "ff1a3a",
						["Light"] = false,
						["Sparks"] = 3
					}
				}
			},
			["Stages"] = {
				{
					["RecommendedChakra"] = 10,
					["Enemies"] = { { ["Type"] = "NinjaKonoha", ["Count"] = 2 }, { ["Type"] = "NinjaKonohaScout", ["Count"] = 2 } }
				},
				{ ["RecommendedChakra"] = 400, ["Enemies"] = { { ["Type"] = "NinjaSakura", ["Count"] = 4 } } },
				{
					["RecommendedChakra"] = 2500,
					["Enemies"] = { { ["Type"] = "NinjaPasir", ["Count"] = 3 } },
					["Boss"] = { ["Type"] = "BossSand" }
				},
				{ ["RecommendedChakra"] = 15000, ["Enemies"] = { { ["Type"] = "NinjaKabut", ["Count"] = 4 } } },
				{ ["RecommendedChakra"] = 90000, ["Enemies"] = { { ["Type"] = "NinjaAwan", ["Count"] = 4 } } },
				{
					["RecommendedChakra"] = 450000,
					["Enemies"] = { { ["Type"] = "NinjaBatu", ["Count"] = 3 } },
					["Boss"] = { ["Type"] = "BossStone" }
				},
				{ ["RecommendedChakra"] = 3000000, ["Enemies"] = { { ["Type"] = "NinjaHujan", ["Count"] = 5 } } },
				{ ["RecommendedChakra"] = 18000000, ["Enemies"] = { { ["Type"] = "NinjaAirTerjun", ["Count"] = 5 } } },
				{
					["RecommendedChakra"] = 70000000,
					["Enemies"] = { { ["Type"] = "NinjaTopeng", ["Count"] = 3 } },
					["Boss"] = { ["Type"] = "BossMasked" }
				},
				{ ["RecommendedChakra"] = 450000000, ["Enemies"] = { { ["Type"] = "NinjaGugur", ["Count"] = 6 } } },
				{ ["RecommendedChakra"] = 2500000000, ["Enemies"] = { { ["Type"] = "NinjaSalju", ["Count"] = 6 } } },
				{
					["RecommendedChakra"] = 12000000000,
					["Enemies"] = { { ["Type"] = "NinjaApi", ["Count"] = 3 } },
					["Boss"] = { ["Type"] = "BossFlame" }
				},
				{ ["RecommendedChakra"] = 75000000000, ["Enemies"] = { { ["Type"] = "NinjaPelarian", ["Count"] = 6 } } },
				{ ["RecommendedChakra"] = 500000000000, ["Enemies"] = { { ["Type"] = "NinjaSage", ["Count"] = 6 } } },
				{
					["RecommendedChakra"] = 3000000000000,
					["Enemies"] = { { ["Type"] = "NinjaBulan", ["Count"] = 3 } },
					["Boss"] = { ["Type"] = "BossMoon" }
				},
				{
					["World"] = 2,
					["Display"] = 1,
					["Name"] = "Desert Gate",
					["RecommendedChakra"] = 2500000000000,
					["Enemies"] = { { ["Type"] = "W2Scout", ["Count"] = 6 } }
				},
				{
					["World"] = 2,
					["Display"] = 2,
					["Name"] = "Dune Sea",
					["RecommendedChakra"] = 12500000000000,
					["Enemies"] = { { ["Type"] = "W2DuneRunner", ["Count"] = 6 } }
				},
				{
					["World"] = 2,
					["Display"] = 3,
					["Name"] = "Cactus Fields",
					["RecommendedChakra"] = 50000000000000,
					["Enemies"] = { { ["Type"] = "W2Cactus", ["Count"] = 4 } },
					["Boss"] = { ["Type"] = "BossCactus" }
				},
				{
					["World"] = 2,
					["Display"] = 4,
					["Name"] = "Caravan Camp",
					["RecommendedChakra"] = 250000000000000,
					["Enemies"] = { { ["Type"] = "W2Caravan", ["Count"] = 7 } }
				},
				{
					["World"] = 2,
					["Display"] = 5,
					["Name"] = "Red Canyon",
					["RecommendedChakra"] = 1250000000000000,
					["Enemies"] = { { ["Type"] = "W2Canyon", ["Count"] = 7 } }
				},
				{
					["World"] = 2,
					["Display"] = 6,
					["Name"] = "Bone Yard",
					["RecommendedChakra"] = 5000000000000000,
					["Enemies"] = { { ["Type"] = "W2Bone", ["Count"] = 4 } },
					["Boss"] = { ["Type"] = "BossBone" }
				},
				{
					["World"] = 2,
					["Display"] = 7,
					["Name"] = "Sand Bazaar",
					["RecommendedChakra"] = 2.5e16,
					["Enemies"] = { { ["Type"] = "W2Thief", ["Count"] = 7 } }
				},
				{
					["World"] = 2,
					["Display"] = 8,
					["Name"] = "Hidden Oasis",
					["RecommendedChakra"] = 1.25e17,
					["Enemies"] = { { ["Type"] = "W2Oasis", ["Count"] = 7 } }
				},
				{
					["World"] = 2,
					["Display"] = 9,
					["Name"] = "Ancient Ruins",
					["RecommendedChakra"] = 5e17,
					["Enemies"] = { { ["Type"] = "W2Ruin", ["Count"] = 4 } },
					["Boss"] = { ["Type"] = "BossRuin" }
				},
				{
					["World"] = 2,
					["Display"] = 10,
					["Name"] = "Puppet Workshop",
					["RecommendedChakra"] = 2.5e18,
					["Enemies"] = { { ["Type"] = "W2Puppeteer", ["Count"] = 8 } }
				},
				{
					["World"] = 2,
					["Display"] = 11,
					["Name"] = "Wind Valley",
					["RecommendedChakra"] = 1.25e19,
					["Enemies"] = { { ["Type"] = "W2Wind", ["Count"] = 8 } }
				},
				{
					["World"] = 2,
					["Display"] = 12,
					["Name"] = "Crystal Dunes",
					["RecommendedChakra"] = 5e19,
					["Enemies"] = { { ["Type"] = "W2Crystal", ["Count"] = 4 } },
					["Boss"] = { ["Type"] = "BossCrystal" }
				},
				{
					["World"] = 2,
					["Display"] = 13,
					["Name"] = "Village Outskirts",
					["RecommendedChakra"] = 2.5e20,
					["Enemies"] = { { ["Type"] = "W2Genin", ["Count"] = 8 } }
				},
				{
					["World"] = 2,
					["Display"] = 14,
					["Name"] = "Village Center",
					["RecommendedChakra"] = 1.25e21,
					["Enemies"] = { { ["Type"] = "W2Jonin", ["Count"] = 8 } }
				},
				{
					["World"] = 2,
					["Display"] = 15,
					["Name"] = "Kage Tower",
					["RecommendedChakra"] = 5e21,
					["Enemies"] = { { ["Type"] = "W2Elite", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossSandKage" }
				},
				{
					["World"] = 3,
					["Display"] = 1,
					["Name"] = "Dimension Gate",
					["RecommendedChakra"] = 4e21,
					["Enemies"] = { { ["Type"] = "W3Zetsu", ["Count"] = 7 } }
				},
				{
					["World"] = 3,
					["Display"] = 2,
					["Name"] = "Floating Isles",
					["RecommendedChakra"] = 2e22,
					["Enemies"] = { { ["Type"] = "W3SporeZetsu", ["Count"] = 7 } }
				},
				{
					["World"] = 3,
					["Display"] = 3,
					["Name"] = "Rock Spires",
					["RecommendedChakra"] = 8e22,
					["Enemies"] = { { ["Type"] = "W3RockClone", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossBlackZetsu" }
				},
				{
					["World"] = 3,
					["Display"] = 4,
					["Name"] = "Frozen Plains",
					["RecommendedChakra"] = 4e23,
					["Enemies"] = { { ["Type"] = "W3MistGenin", ["Count"] = 8 } }
				},
				{
					["World"] = 3,
					["Display"] = 5,
					["Name"] = "Glacier Rift",
					["RecommendedChakra"] = 2e24,
					["Enemies"] = { { ["Type"] = "W3MistHunter", ["Count"] = 8 } }
				},
				{
					["World"] = 3,
					["Display"] = 6,
					["Name"] = "Ice Throne",
					["RecommendedChakra"] = 8e24,
					["Enemies"] = { { ["Type"] = "W3YukiClan", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossHaku" }
				},
				{
					["World"] = 3,
					["Display"] = 7,
					["Name"] = "Pale Desert",
					["RecommendedChakra"] = 4e25,
					["Enemies"] = { { ["Type"] = "W3BoneZetsu", ["Count"] = 8 } }
				},
				{
					["World"] = 3,
					["Display"] = 8,
					["Name"] = "White Dunes",
					["RecommendedChakra"] = 2e26,
					["Enemies"] = { { ["Type"] = "W3DustWalker", ["Count"] = 8 } }
				},
				{
					["World"] = 3,
					["Display"] = 9,
					["Name"] = "Bone Altar",
					["RecommendedChakra"] = 8e26,
					["Enemies"] = { { ["Type"] = "W3KaguyaClan", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossKimimaro" }
				},
				{
					["World"] = 3,
					["Display"] = 10,
					["Name"] = "Lava Fields",
					["RecommendedChakra"] = 4e27,
					["Enemies"] = { { ["Type"] = "W3MagmaNinja", ["Count"] = 9 } }
				},
				{
					["World"] = 3,
					["Display"] = 11,
					["Name"] = "Obsidian Rift",
					["RecommendedChakra"] = 2e28,
					["Enemies"] = { { ["Type"] = "W3EmberZetsu", ["Count"] = 9 } }
				},
				{
					["World"] = 3,
					["Display"] = 12,
					["Name"] = "Volcano Core",
					["RecommendedChakra"] = 8e28,
					["Enemies"] = { { ["Type"] = "W3VolcanoZetsu", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossInfernoTitan" }
				},
				{
					["World"] = 3,
					["Display"] = 13,
					["Name"] = "Acid Ocean",
					["RecommendedChakra"] = 4e29,
					["Enemies"] = { { ["Type"] = "W3AcidClone", ["Count"] = 9 } }
				},
				{
					["World"] = 3,
					["Display"] = 14,
					["Name"] = "Gravity Ruins",
					["RecommendedChakra"] = 2e30,
					["Enemies"] = { { ["Type"] = "W3GravityGuard", ["Count"] = 9 } }
				},
				{
					["World"] = 3,
					["Display"] = 15,
					["Name"] = "Kaguya\'s Throne",
					["RecommendedChakra"] = 8e30,
					["Enemies"] = { { ["Type"] = "W3KaguyaGuard", ["Count"] = 6 } },
					["Boss"] = { ["Type"] = "BossKaguya" }
				},
				{
					["World"] = 4,
					["Display"] = 1,
					["Name"] = "Wisteria Gate",
					["RecommendedChakra"] = 1e31,
					["Enemies"] = { { ["Type"] = "W4LesserDemon", ["Count"] = 7 } }
				},
				{
					["World"] = 4,
					["Display"] = 2,
					["Name"] = "Moonlit Village",
					["RecommendedChakra"] = 5e31,
					["Enemies"] = { { ["Type"] = "W4VillageDemon", ["Count"] = 7 } }
				},
				{
					["World"] = 4,
					["Display"] = 3,
					["Name"] = "Misty Swamp",
					["RecommendedChakra"] = 2.5e32,
					["Enemies"] = { { ["Type"] = "W4SwampDemon", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossSwampLord" }
				},
				{
					["World"] = 4,
					["Display"] = 4,
					["Name"] = "Drum Mansion",
					["RecommendedChakra"] = 1.25e33,
					["Enemies"] = { { ["Type"] = "W4DrumDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 4,
					["Display"] = 5,
					["Name"] = "Spider Forest",
					["RecommendedChakra"] = 6e33,
					["Enemies"] = { { ["Type"] = "W4SpiderDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 4,
					["Display"] = 6,
					["Name"] = "Spider Mountain",
					["RecommendedChakra"] = 3e34,
					["Enemies"] = { { ["Type"] = "W4SpiderBrute", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossSpiderPatriarch" }
				},
				{
					["World"] = 4,
					["Display"] = 7,
					["Name"] = "Night Train",
					["RecommendedChakra"] = 1.5e35,
					["Enemies"] = { { ["Type"] = "W4TrainDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 4,
					["Display"] = 8,
					["Name"] = "Lantern Street",
					["RecommendedChakra"] = 7.5e35,
					["Enemies"] = { { ["Type"] = "W4LanternDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 4,
					["Display"] = 9,
					["Name"] = "Flower District",
					["RecommendedChakra"] = 4e36,
					["Enemies"] = { { ["Type"] = "W4ObiDemon", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossOiranDemon" }
				},
				{
					["World"] = 4,
					["Display"] = 10,
					["Name"] = "Swordsmith Village",
					["RecommendedChakra"] = 2e37,
					["Enemies"] = { { ["Type"] = "W4MaskDemon", ["Count"] = 9 } }
				},
				{
					["World"] = 4,
					["Display"] = 11,
					["Name"] = "Hot Spring Cliffs",
					["RecommendedChakra"] = 1e38,
					["Enemies"] = { { ["Type"] = "W4PotDemon", ["Count"] = 9 } }
				},
				{
					["World"] = 4,
					["Display"] = 12,
					["Name"] = "Demon Castle Gate",
					["RecommendedChakra"] = 5e38,
					["Enemies"] = { { ["Type"] = "W4LowerRank", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossDemonSwordsman" }
				},
				{
					["World"] = 4,
					["Display"] = 13,
					["Name"] = "Endless Castle",
					["RecommendedChakra"] = 2.5e39,
					["Enemies"] = { { ["Type"] = "W4CastleDemon", ["Count"] = 9 } }
				},
				{
					["World"] = 4,
					["Display"] = 14,
					["Name"] = "Upper Rank Hall",
					["RecommendedChakra"] = 1.25e40,
					["Enemies"] = { { ["Type"] = "W4UpperGuard", ["Count"] = 9 } }
				},
				{
					["World"] = 4,
					["Display"] = 15,
					["Name"] = "Demon King\'s Throne",
					["RecommendedChakra"] = 6e40,
					["Enemies"] = { { ["Type"] = "W4UpperRank", ["Count"] = 6 } },
					["Boss"] = { ["Type"] = "BossAkaza" }
				},
				{
					["World"] = 5,
					["Display"] = 1,
					["Name"] = "Biwa Gate",
					["RecommendedChakra"] = 5e40,
					["Enemies"] = { { ["Type"] = "W5BiwaServant", ["Count"] = 7 } }
				},
				{
					["World"] = 5,
					["Display"] = 2,
					["Name"] = "Shifting Halls",
					["RecommendedChakra"] = 3e41,
					["Enemies"] = { { ["Type"] = "W5CorridorDemon", ["Count"] = 7 } }
				},
				{
					["World"] = 5,
					["Display"] = 3,
					["Name"] = "Thunder Hall",
					["RecommendedChakra"] = 1.8e42,
					["Enemies"] = { { ["Type"] = "W5ThunderDemon", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossKaigaku" }
				},
				{
					["World"] = 5,
					["Display"] = 4,
					["Name"] = "Inverted Rooms",
					["RecommendedChakra"] = 1.1e43,
					["Enemies"] = { { ["Type"] = "W5InvertedDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 5,
					["Display"] = 5,
					["Name"] = "Endless Stairway",
					["RecommendedChakra"] = 6.5e43,
					["Enemies"] = { { ["Type"] = "W5StairDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 5,
					["Display"] = 6,
					["Name"] = "Frozen Lotus Hall",
					["RecommendedChakra"] = 4e44,
					["Enemies"] = { { ["Type"] = "W5FrostDemon", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossDouma" }
				},
				{
					["World"] = 5,
					["Display"] = 7,
					["Name"] = "Collapsing Rooms",
					["RecommendedChakra"] = 2.5e45,
					["Enemies"] = { { ["Type"] = "W5RubbleDemon", ["Count"] = 8 } }
				},
				{
					["World"] = 5,
					["Display"] = 8,
					["Name"] = "Lantern Corridor",
					["RecommendedChakra"] = 1.5e46,
					["Enemies"] = { { ["Type"] = "W5BiwaGuard", ["Count"] = 8 } }
				},
				{
					["World"] = 5,
					["Display"] = 9,
					["Name"] = "Biwa Sanctum",
					["RecommendedChakra"] = 9e46,
					["Enemies"] = { { ["Type"] = "W5CityDemon", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossNakime" }
				},
				{
					["World"] = 5,
					["Display"] = 10,
					["Name"] = "Crescent Corridor",
					["RecommendedChakra"] = 5.5e47,
					["Enemies"] = { { ["Type"] = "W5CrescentDemon", ["Count"] = 9 } }
				},
				{
					["World"] = 5,
					["Display"] = 11,
					["Name"] = "Moonlit Dojo",
					["RecommendedChakra"] = 3.3e48,
					["Enemies"] = { { ["Type"] = "W5MoonSwordsman", ["Count"] = 9 } }
				},
				{
					["World"] = 5,
					["Display"] = 12,
					["Name"] = "Crescent Moon Arena",
					["RecommendedChakra"] = 2e49,
					["Enemies"] = { { ["Type"] = "W5MoonGuard", ["Count"] = 5 } },
					["Boss"] = { ["Type"] = "BossKokushibo" }
				},
				{
					["World"] = 5,
					["Display"] = 13,
					["Name"] = "Flesh Labyrinth",
					["RecommendedChakra"] = 1.2e50,
					["Enemies"] = { { ["Type"] = "W5FleshDemon", ["Count"] = 9 } }
				},
				{
					["World"] = 5,
					["Display"] = 14,
					["Name"] = "Muzan\'s Chamber",
					["RecommendedChakra"] = 7.2e50,
					["Enemies"] = { { ["Type"] = "W5HeartGuard", ["Count"] = 9 } }
				},
				{
					["World"] = 5,
					["Display"] = 15,
					["Name"] = "Infinity Core",
					["RecommendedChakra"] = 4.5e51,
					["Enemies"] = { { ["Type"] = "W5ProgenitorBlood", ["Count"] = 6 } },
					["Boss"] = { ["Type"] = "BossMuzan" }
				}
			},
			["OneHitKillInStudio"] = false,
			["HitLeeway"] = 0.5,
			["HitDelay"] = 0.3,
			["SpawnBoss"] = true,
			["SpawnSpacing"] = 4.5,
			["MiniBossGap"] = 2.5,
			["ResetDelay"] = 2,
			["LeaveDelay"] = 1,
			["CorpseTime"] = 2,
			["DeathBurst"] = { ["Speed"] = 16, ["Up"] = 18, ["Random"] = 6, ["Spin"] = 10, ["FadeDelay"] = 0.3, ["FadeTime"] = 0.35 },
			["Balance"] = { ["BaseHealth"] = 200, ["BaseDamage"] = 2, ["Growth"] = 0.02, ["BossHealth"] = 2.5, ["BossDamage"] = 2.5 },
			["DisplayFactor"] = 1
		},
		["ExamShopConfig"] = {
			["Currency"] = {
				["Attribute"] = "ExamCoins",
				["DataKey"] = "ExamCoins",
				["DisplayName"] = "Exam Coins",
				["Icon"] = "rbxassetid://73304445536439"
			},
			["PlaceholderImage"] = "rbxasset://textures/ui/GuiImagePlaceholder.png",
			["CloseDistancePadding"] = 4,
			["BuyCooldown"] = 0.3,
			["Gear"] = {
				["Slots"] = 3,
				["RestockSeconds"] = 300,
				["Rarities"] = { "Common", "Uncommon", "Rare", "Epic", "Legendary" },
				["Chances"] = { ["Common"] = 50, ["Uncommon"] = 27, ["Rare"] = 15, ["Epic"] = 6.5, ["Legendary"] = 1.5 },
				["Prices"] = { ["Common"] = 600, ["Uncommon"] = 1800, ["Rare"] = 5000, ["Epic"] = 15000, ["Legendary"] = 50000 },
				["Products"] = {
					["Common"] = 3740113601,
					["Uncommon"] = 3740113685,
					["Rare"] = 3740113822,
					["Epic"] = 3740113882,
					["Legendary"] = 3740113982
				},
				["RobuxPrice"] = { ["Common"] = 4, ["Uncommon"] = 8, ["Rare"] = 16, ["Epic"] = 20, ["Legendary"] = 28 },
				["RefreshProduct"] = 3740113552,
				["RefreshRobuxPrice"] = 4,
				["Colors"] = {
					["Common"] = { Color3.fromRGB(205, 210, 218), Color3.fromRGB(120, 126, 138) },
					["Uncommon"] = { Color3.fromRGB(157, 255, 112), Color3.fromRGB(37, 200, 2) },
					["Rare"] = { Color3.fromRGB(95, 215, 255), Color3.fromRGB(0, 130, 235) },
					["Epic"] = { Color3.fromRGB(215, 130, 255), Color3.fromRGB(135, 45, 230) },
					["Legendary"] = { Color3.fromRGB(255, 225, 90), Color3.fromRGB(255, 140, 0) }
				}
			},
			["Tabs"] = {}
		},
		["GearConfig"] = {
			["Slots"] = { "Head", "Body", "Back", "Waist" },
			["SlotNames"] = { ["Head"] = "Head", ["Body"] = "Body", ["Back"] = "Back", ["Waist"] = "Waist", ["Hand"] = "Hand" },
			["MaxStorage"] = 100,
			["Gears"] = {
				["Kunai Holster"] = { ["Slot"] = "Waist", ["Rarity"] = "Common", ["Damage"] = 1.05, ["Icon"] = "rbxassetid://100642171714512" },
				["Flak Vest"] = {
					["Slot"] = "Body",
					["Rarity"] = "Common",
					["Wins"] = 1.05,
					["Icon"] = "rbxassetid://124047365161645",
					["ShirtTemplate"] = "rbxassetid://107555428148584"
				},
				["Summoning Scroll"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Chakra"] = 1.15, ["Icon"] = "rbxassetid://87384264252360" },
				["Orange Jacket"] = {
					["Slot"] = "Body",
					["Rarity"] = "Uncommon",
					["Chakra"] = 1.08,
					["Icon"] = "rbxassetid://124742036897779",
					["ShirtTemplate"] = "rbxassetid://76795447494948"
				},
				["ANBU Mask"] = { ["Slot"] = "Head", ["Rarity"] = "Rare", ["Speed"] = 3, ["Icon"] = "rbxassetid://109701267402580" },
				["Tobi\'s Mask"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Damage"] = 1.4,
					["Speed"] = 8,
					["Icon"] = "rbxassetid://124870406687237"
				},
				["ANBU Vest"] = {
					["Slot"] = "Body",
					["Rarity"] = "Rare",
					["Speed"] = 3,
					["Icon"] = "rbxassetid://138849740362569",
					["ShirtTemplate"] = "rbxassetid://104873360170282"
				},
				["Uchiha Clan Shirt"] = {
					["Slot"] = "Body",
					["Rarity"] = "Epic",
					["Damage"] = 1.18,
					["Icon"] = "rbxassetid://77293312445074",
					["ShirtTemplate"] = "rbxassetid://109193998187239"
				},
				["Gaara\'s Kazekage Robe"] = {
					["Slot"] = "Body",
					["Rarity"] = "Legendary",
					["Wins"] = 1.3,
					["Icon"] = "rbxassetid://133041871094631",
					["ShirtTemplate"] = "rbxassetid://76382739990958"
				},
				["Akatsuki Cloak"] = {
					["Slot"] = "Body",
					["Rarity"] = "Epic",
					["Chakra"] = 1.18,
					["Icon"] = "rbxassetid://130969773995641",
					["ShirtTemplate"] = "rbxassetid://115030361381109"
				},
				["Fuma Shuriken"] = { ["Slot"] = "Back", ["Rarity"] = "Uncommon", ["Damage"] = 1.08, ["Icon"] = "rbxassetid://138198498017018" },
				["Shibuki"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Damage"] = 1.18, ["Icon"] = "rbxassetid://139747243940035" },
				["Temari\'s Fan"] = { ["Slot"] = "Back", ["Rarity"] = "Common", ["Speed"] = 1, ["Icon"] = "rbxassetid://119537185963811" },
				["Gaara\'s Gourd"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Wins"] = 1.2, ["Icon"] = "rbxassetid://93515827366653" },
				["Hidan\'s Scythe"] = { ["Slot"] = "Back", ["Rarity"] = "Rare", ["Damage"] = 1.12, ["Icon"] = "rbxassetid://120590249437348" },
				["Sasori\'s Propeller Blades"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Speed"] = 6, ["Icon"] = "rbxassetid://96938420446349" },
				["Enma Staff"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Wins"] = 1.28, ["Icon"] = "rbxassetid://131248943861148" },
				["Sword of Nunoboko"] = { ["Slot"] = "Back", ["Rarity"] = "Exclusive", ["Chakra"] = 1.45, ["Icon"] = "rbxassetid://113628617989044" },
				["Shuriken"] = { ["Slot"] = "Waist", ["Rarity"] = "Common", ["Damage"] = 1.05, ["Icon"] = "rbxassetid://107418868882696" },
				["Explosive Tag"] = { ["Slot"] = "Waist", ["Rarity"] = "Epic", ["Damage"] = 1.18, ["Icon"] = "rbxassetid://89248744335637" },
				["Asuma\'s Chakra Blades"] = { ["Slot"] = "Waist", ["Rarity"] = "Rare", ["Damage"] = 1.12, ["Icon"] = "rbxassetid://78471686948868" },
				["Akatsuki Ring"] = { ["Slot"] = "Hand", ["Rarity"] = "Legendary", ["Chakra"] = 1.3, ["Icon"] = "rbxassetid://89511183465135" },
				["Karin\'s Glasses"] = { ["Slot"] = "Head", ["Rarity"] = "Common", ["Chakra"] = 1.05, ["Icon"] = "rbxassetid://93372372788218" },
				["Obito\'s Goggles"] = { ["Slot"] = "Head", ["Rarity"] = "Uncommon", ["Speed"] = 2, ["Icon"] = "rbxassetid://85395590784078" },
				["Deidara\'s Eye Scope"] = { ["Slot"] = "Head", ["Rarity"] = "Epic", ["Damage"] = 1.18, ["Icon"] = "rbxassetid://128269623604531" },
				["Konoha Headband"] = { ["Slot"] = "Head", ["Rarity"] = "Legendary", ["Chakra"] = 1.28, ["Icon"] = "rbxassetid://126558351930359" },
				["Sakura\'s Red Outfit"] = {
					["Slot"] = "Body",
					["Rarity"] = "Uncommon",
					["Chakra"] = 1.08,
					["ShirtTemplate"] = "rbxassetid://82243382547925",
					["Icon"] = "rbxassetid://108847588144371"
				},
				["Rock Lee\'s Jumpsuit"] = {
					["Slot"] = "Body",
					["Rarity"] = "Rare",
					["Speed"] = 3,
					["ShirtTemplate"] = "rbxassetid://126813253073005",
					["Icon"] = "rbxassetid://138025364970288"
				},
				["Hinata\'s Jacket"] = {
					["Slot"] = "Body",
					["Rarity"] = "Rare",
					["Chakra"] = 1.1,
					["ShirtTemplate"] = "rbxassetid://140321945581267",
					["Icon"] = "rbxassetid://113908174265448"
				},
				["Sasuke\'s Open Collar Shirt"] = {
					["Slot"] = "Body",
					["Rarity"] = "Epic",
					["Damage"] = 1.15,
					["ShirtTemplate"] = "rbxassetid://134523331705056"
				},
				["Jiraiya\'s Red Vest"] = {
					["Slot"] = "Body",
					["Rarity"] = "Epic",
					["Wins"] = 1.18,
					["ShirtTemplate"] = "rbxassetid://130662828531309",
					["Icon"] = "rbxassetid://127346009527393"
				},
				["Tsunade\'s Green Haori"] = {
					["Slot"] = "Body",
					["Rarity"] = "Epic",
					["Chakra"] = 1.2,
					["ShirtTemplate"] = "rbxassetid://71628204712363",
					["Icon"] = "rbxassetid://80017530766717"
				},
				["Hokage Cloak"] = {
					["Slot"] = "Body",
					["Rarity"] = "Legendary",
					["Chakra"] = 1.28,
					["ShirtTemplate"] = "rbxassetid://128805007865627",
					["Icon"] = "rbxassetid://95939012532805"
				},
				["Tobirama\'s Armor"] = {
					["Slot"] = "Body",
					["Rarity"] = "Rare",
					["Wins"] = 1.12,
					["ShirtTemplate"] = "rbxassetid://84367824445192",
					["Icon"] = "rbxassetid://89764419899168"
				},
				["Madara\'s Armor"] = {
					["Slot"] = "Body",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.4,
					["Damage"] = 1.42,
					["ShirtTemplate"] = "rbxassetid://92952743088951",
					["Icon"] = "rbxassetid://112401175376281"
				},
				["Bone Sword"] = { ["Slot"] = "Back", ["Rarity"] = "Rare", ["Damage"] = 1.1, ["Icon"] = "rbxassetid://107790744015204" },
				["Puppet Crow"] = { ["Slot"] = "Back", ["Rarity"] = "Rare", ["Wins"] = 1.12, ["Icon"] = "rbxassetid://119453839073092" },
				["Black Chakra Rods"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Chakra"] = 1.16, ["Icon"] = "rbxassetid://92332243275576" },
				["Nuibari"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Speed"] = 4, ["Icon"] = "rbxassetid://102961480842037" },
				["Shichiseiken"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Wins"] = 1.16, ["Icon"] = "rbxassetid://133702045489153" },
				["Hiramekarei"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Chakra"] = 1.18, ["Icon"] = "rbxassetid://136438349435718" },
				["Kabutowari"] = { ["Slot"] = "Back", ["Rarity"] = "Epic", ["Damage"] = 1.2, ["Icon"] = "rbxassetid://128927562065525" },
				["Kiba Twin Swords"] = { ["Slot"] = "Back", ["Rarity"] = "Uncommon", ["Damage"] = 1.08, ["Icon"] = "rbxassetid://118625189286324" },
				["Hiruko\'s Poison Tail"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Damage"] = 1.25 },
				["Kubikiribocho"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Damage"] = 1.27 },
				["Samehada"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Damage"] = 1.3, ["Icon"] = "rbxassetid://111698949920519" },
				["Kusanagi Sword"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Damage"] = 1.3, ["Icon"] = "rbxassetid://115757842796402" },
				["Bashosen"] = {
					["Slot"] = "Back",
					["Rarity"] = "Exclusive",
					["Wins"] = 1.42,
					["Speed"] = 8,
					["Icon"] = "rbxassetid://97127988014640"
				},
				["Sword of the Thunder God"] = { ["Slot"] = "Back", ["Rarity"] = "Legendary", ["Speed"] = 6, ["Icon"] = "rbxassetid://99170984521337" },
				["Totsuka Blade"] = { ["Slot"] = "Back", ["Rarity"] = "Exclusive", ["Chakra"] = 1.45, ["Icon"] = "rbxassetid://75140723061713" },
				["Madara\'s Gunbai"] = { ["Slot"] = "Back", ["Rarity"] = "Exclusive", ["Wins"] = 1.4, ["Icon"] = "rbxassetid://81500244493519" },
				["Senbon Needles"] = { ["Slot"] = "Waist", ["Rarity"] = "Common", ["Damage"] = 1.05, ["Icon"] = "rbxassetid://100610811723189" },
				["Smoke Bomb"] = { ["Slot"] = "Waist", ["Rarity"] = "Uncommon", ["Wins"] = 1.08, ["Icon"] = "rbxassetid://72121716562957" },
				["Soldier Pills"] = { ["Slot"] = "Waist", ["Rarity"] = "Rare", ["Chakra"] = 1.12, ["Icon"] = "rbxassetid://83612451752328" },
				["Ninja Wire"] = { ["Slot"] = "Waist", ["Rarity"] = "Uncommon", ["Speed"] = 2, ["Icon"] = "rbxassetid://114937405715528" },
				["Kusarigama"] = { ["Slot"] = "Waist", ["Rarity"] = "Uncommon", ["Damage"] = 1.08, ["Icon"] = "rbxassetid://115477540977517" },
				["Rock Lee\'s Training Weights"] = { ["Slot"] = "Waist", ["Rarity"] = "Rare", ["Speed"] = 3 },
				["Hiraishin Kunai"] = { ["Slot"] = "Waist", ["Rarity"] = "Epic", ["Speed"] = 4 },
				["Orochimaru\'s Rope Belt"] = { ["Slot"] = "Waist", ["Rarity"] = "Legendary", ["Wins"] = 1.28, ["Icon"] = "rbxassetid://119354214075999" },
				["Kokinjo Golden Rope"] = {
					["Slot"] = "Waist",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.4,
					["Wins"] = 1.42,
					["Icon"] = "rbxassetid://95416007369626"
				},
				["Sound Ninja Gauntlet"] = { ["Slot"] = "Hand", ["Rarity"] = "Uncommon", ["Damage"] = 1.08, ["Icon"] = "rbxassetid://127802480452106" },
				["Kakashi\'s Gloves"] = { ["Slot"] = "Hand", ["Rarity"] = "Rare", ["Damage"] = 1.1 },
				["Hidan\'s Necklace"] = { ["Slot"] = "Hand", ["Rarity"] = "Rare", ["Wins"] = 1.1, ["Icon"] = "rbxassetid://135817573017309" },
				["Hokage Necklace"] = { ["Slot"] = "Hand", ["Rarity"] = "Legendary", ["Chakra"] = 1.27 },
				["Champion Gold Crown"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.6,
					["Damage"] = 1.55,
					["Wins"] = 1.5,
					["Leaderboard"] = true
				},
				["Champion Silver Crown"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.5,
					["Wins"] = 1.4,
					["Speed"] = 6,
					["Leaderboard"] = true
				},
				["Champion Bronze Crown"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Damage"] = 1.5,
					["Wins"] = 1.35,
					["Speed"] = 6,
					["Leaderboard"] = true
				},
				["Top 10 Headband"] = { ["Slot"] = "Head", ["Rarity"] = "Legendary", ["Chakra"] = 1.28, ["Leaderboard"] = true },
				["Gold Kage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.6,
					["Damage"] = 1.55,
					["Wins"] = 1.5,
					["Leaderboard"] = true
				},
				["Silver Kage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.5,
					["Wins"] = 1.4,
					["Speed"] = 6,
					["Leaderboard"] = true
				},
				["Bronze Kage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Damage"] = 1.5,
					["Wins"] = 1.35,
					["Speed"] = 6,
					["Leaderboard"] = true
				},
				["Hokage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.6,
					["Damage"] = 1.55,
					["Wins"] = 1.5,
					["Leaderboard"] = true,
					["Icon"] = "rbxassetid://74063212323938"
				},
				["Kazekage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.5,
					["Wins"] = 1.4,
					["Speed"] = 6,
					["Leaderboard"] = true,
					["Icon"] = "rbxassetid://136617082733542"
				},
				["Raikage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Damage"] = 1.5,
					["Wins"] = 1.35,
					["Speed"] = 6,
					["Leaderboard"] = true,
					["Icon"] = "rbxassetid://92946106083745"
				},
				["Mizukage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.5,
					["Wins"] = 1.45,
					["Leaderboard"] = true,
					["Icon"] = "rbxassetid://71858551155715"
				},
				["Tsuchikage Hat"] = {
					["Slot"] = "Head",
					["Rarity"] = "Exclusive",
					["Chakra"] = 1.45,
					["Damage"] = 1.45,
					["Leaderboard"] = true,
					["Icon"] = "rbxassetid://113398890383888"
				}
			},
			["Available"] = {
				"ANBU Mask",
				"Tobi\'s Mask",
				"Obito\'s Goggles",
				"Karin\'s Glasses",
				"Deidara\'s Eye Scope",
				"Konoha Headband",
				"Hokage Hat",
				"Kazekage Hat",
				"Raikage Hat",
				"Mizukage Hat",
				"Tsuchikage Hat",
				"Tobirama\'s Armor",
				"Madara\'s Armor",
				"Orange Jacket",
				"Flak Vest",
				"Hokage Cloak",
				"Akatsuki Cloak",
				"Bashosen",
				"Hidan\'s Scythe",
				"Kiba Twin Swords",
				"Temari\'s Fan",
				"Gaara\'s Gourd",
				"Samehada",
				"Shuriken",
				"Explosive Tag",
				"Smoke Bomb",
				"Orochimaru\'s Rope Belt",
				"Kokinjo Golden Rope",
				"Soldier Pills"
			},
			["Renamed"] = { ["Top 10 Headband"] = "Konoha Headband" },
			["Crate"] = {
				["Name"] = "Gear Crate",
				["Image"] = "rbxassetid://83851119406990",
				["ProductId1"] = 3740014457,
				["ProductId3"] = 3740014580,
				["Items"] = {
					{ ["Gear"] = "Tobi\'s Mask", ["Chance"] = 45 },
					{ ["Gear"] = "Kokinjo Golden Rope", ["Chance"] = 30 },
					{ ["Gear"] = "Bashosen", ["Chance"] = 17.5 },
					{ ["Gear"] = "Madara\'s Armor", ["Chance"] = 7.5 }
				}
			},
			["Enhance"] = { ["MaxLevel"] = 5, ["StatPerLevel"] = 0.2 },
			["Stats"] = {
				{
					["Key"] = "Chakra",
					["Label"] = "Chakra",
					["Attribute"] = "GearChakraMulti",
					["Color"] = Color3.fromRGB(90, 200, 255)
				},
				{
					["Key"] = "Damage",
					["Label"] = "Damage",
					["Attribute"] = "GearDamageMulti",
					["Color"] = Color3.fromRGB(255, 95, 85)
				},
				{
					["Key"] = "Wins",
					["Label"] = "Wins",
					["Attribute"] = "GearWinsMulti",
					["Color"] = Color3.fromRGB(255, 215, 60)
				},
				{
					["Key"] = "Speed",
					["Label"] = "Speed",
					["Attribute"] = "GearSpeed",
					["Add"] = true,
					["Color"] = Color3.fromRGB(110, 255, 120)
				}
			},
			["SpeedPower"] = 20
		},
		["JutsuConfig"] = {
			["Key"] = Enum.KeyCode.E,
			["GamepadKey"] = Enum.KeyCode.ButtonX,
			["Button"] = "MainGui.CombatButtons.Jutsu",
			["AutoFaceRange"] = 45,
			["SkillPad"] = "SkillButton",
			["SkillPadButton"] = "Button2",
			["SkillPadLabel"] = "Card.Info.Action",
			["SkillPadStatus"] = "Card.Info.Status",
			["SkillPadSelected"] = Color3.fromRGB(40, 230, 90),
			["SkillPadOwned"] = Color3.fromRGB(255, 210, 30),
			["SkillPadNext"] = Color3.fromRGB(30, 140, 255),
			["SkillPadLocked"] = Color3.fromRGB(255, 1, 1),
			["PadUnlockAll"] = false,
			["SkillPadPrice"] = "Card.Info.Price",
			["WinIcon"] = "rbxassetid://96468314815546",
			["Order"] = {
				"Rasengan",
				"Chidori",
				"Katon",
				"Amaterasu",
				"Suiton",
				"Doryuu",
				"Housenka",
				"Raikiri",
				"Hiraishin",
				"Rasenshuriken",
				"Shinra",
				"Mokuton",
				"Manda",
				"Kirin",
				"Hyouton",
				"Kamui",
				"Kagemane",
				"SabakuSousou",
				"Jinton",
				"Yoton",
				"BakutonC1",
				"Sawarabi",
				"Shikigami",
				"Shakuton",
				"Ranton",
				"Kikaichu",
				"Haisekisho",
				"Hashoko",
				"EntonKagutsuchi",
				"TengaiShinsei",
				"ShishoFuin",
				"FutonKamaitachi",
				"BakutonJiraiken",
				"Soshoryu",
				"KongoFusa",
				"Daibakufu",
				"Gatsuga",
				"Suikodan",
				"Doryuheki",
				"Eiso",
				"Suidanha",
				"Kajugan",
				"NejireUzu",
				"HinokamiEnbu",
				"HekirekiIssen",
				"Rengoku",
				"KuruiZaki",
				"ChoNoMai",
				"Todoroki",
				"ItoOri",
				"Bakketsu",
				"NekoAshi",
				"Oboro",
				"Kagetsu",
				"KoriTsuki",
				"Messhiki",
				"KyozanMugen",
				"SoshoShinatsuKaze",
				"GakoKoseki",
				"RyuryuMai",
				"KyozuNoDokuga",
				"Takitsubo",
				"TobiChiKama",
				"DengoRaigo",
				"YaeObiGiri",
				"Benihanagoromo",
				"HiasobiTemari",
				"GekkaRinko",
				"HekiraNoTen",
				"MuzanNoShokushu"
			},
			["Default"] = "Rasengan",
			["BossOrder"] = { "SenEiJashu", "Chibaku", "GoukaMekkyaku" },
			["AdminOrder"] = {},
			["PassOrder"] = { "Bijuudama" },
			["Admins"] = { [214309683] = true, [5329270160] = true },
			["Rasengan"] = {
				["DisplayName"] = "Rasengan",
				["Price"] = 3,
				["ChakraMultiplier"] = 2,
				["Icon"] = "rbxassetid://86940578777845",
				["ButtonLabel"] = "RASENGAN",
				["Folder"] = "Rasengan",
				["VFX"] = "RasenganVFX",
				["Animations"] = { ["charge"] = "Rasengan_Charge", ["hold"] = "Rasengan_Hold", ["strike"] = "Rasengan_Strike" },
				["AnimationsR6"] = { ["charge"] = "Rasengan_Charge_R6", ["hold"] = "Rasengan_Hold_R6", ["strike"] = "Rasengan_Strike_R6" },
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 30,
				["HitRadius"] = 3.8,
				["MaxReach"] = 16,
				["AoeRadius"] = 8,
				["KnockbackSpeed"] = 60,
				["KnockbackUp"] = 32,
				["KnockbackSpin"] = 25,
				["LungeSpeed"] = 62,
				["LungeTime"] = 0.16,
				["HitStop"] = 0.16666666666666666,
				["ChargeTime"] = 0.75,
				["MaxHold"] = 8
			},
			["Chidori"] = {
				["DisplayName"] = "Chidori",
				["Price"] = 10,
				["ChakraMultiplier"] = 3,
				["Icon"] = "rbxassetid://106201487722689",
				["ButtonLabel"] = "CHIDORI",
				["Folder"] = "Chidori",
				["VFX"] = "ChidoriVFX",
				["Animations"] = { ["charge"] = "Chidori_Charge", ["hold"] = "Chidori_Hold", ["strike"] = "Chidori_Strike" },
				["AnimationsR6"] = { ["charge"] = "Chidori_Charge_R6", ["hold"] = "Chidori_Hold_R6", ["strike"] = "Chidori_Strike_R6" },
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 35,
				["HitRadius"] = 3.4,
				["MaxReach"] = 20,
				["AoeRadius"] = 7,
				["KnockbackSpeed"] = 38,
				["KnockbackUp"] = 14,
				["KnockbackSpin"] = 6,
				["LungeSpeed"] = 85,
				["LungeTime"] = 0.2,
				["HitStop"] = 0.2,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Katon"] = {
				["DisplayName"] = "Goukakyuu",
				["Price"] = 50,
				["ChakraMultiplier"] = 5,
				["Icon"] = "rbxassetid://116768943870491",
				["ButtonLabel"] = "GOUKAKYUU",
				["Folder"] = "Katon",
				["VFX"] = "KatonVFX",
				["Animations"] = { ["charge"] = "Katon_Charge", ["hold"] = "Katon_Hold", ["strike"] = "Katon_Strike" },
				["AnimationsR6"] = { ["charge"] = "Katon_Charge_R6", ["hold"] = "Katon_Hold_R6", ["strike"] = "Katon_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 40,
				["BlastRadius"] = 9,
				["KnockbackSpeed"] = 45,
				["KnockbackUp"] = 28,
				["KnockbackSpin"] = 10,
				["ProjectileSpeed"] = 55,
				["ProjectileSize"] = 7,
				["Range"] = 70,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Amaterasu"] = {
				["DisplayName"] = "Amaterasu",
				["Price"] = 250,
				["ChakraMultiplier"] = 10,
				["Icon"] = "rbxassetid://126528729372222",
				["ButtonLabel"] = "AMATERASU",
				["Folder"] = "Amaterasu",
				["VFX"] = "AmaterasuVFX",
				["Animations"] = { ["charge"] = "Amaterasu_Charge", ["hold"] = "Amaterasu_Hold", ["strike"] = "Amaterasu_Strike" },
				["AnimationsR6"] = { ["charge"] = "Amaterasu_Charge_R6", ["hold"] = "Amaterasu_Hold_R6", ["strike"] = "Amaterasu_Strike_R6" },
				["Type"] = "Gaze",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Range"] = 60,
				["AimCone"] = 25,
				["Damage"] = 10,
				["BurnDamage"] = 4,
				["BurnTick"] = 0.5,
				["BurnDuration"] = 5,
				["DeadBurnDuration"] = 4,
				["ZoneRadius"] = 5,
				["AoeRadius"] = 12,
				["ZoneDuration"] = 4,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Suiton"] = {
				["DisplayName"] = "Suiryuudan",
				["Price"] = 1000,
				["ChakraMultiplier"] = 25,
				["Icon"] = "rbxassetid://73581655138778",
				["ButtonLabel"] = "SUIRYUUDAN",
				["Folder"] = "Suiton",
				["VFX"] = "SuitonVFX",
				["Animations"] = { ["charge"] = "Suiton_Charge", ["hold"] = "Suiton_Hold", ["strike"] = "Suiton_Strike" },
				["AnimationsR6"] = { ["charge"] = "Suiton_Charge_R6", ["hold"] = "Suiton_Hold_R6", ["strike"] = "Suiton_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 45,
				["BlastRadius"] = 10,
				["KnockbackSpeed"] = 55,
				["KnockbackUp"] = 30,
				["KnockbackSpin"] = 12,
				["ProjectileSpeed"] = 60,
				["Range"] = 70,
				["ExtraFlightTime"] = 1,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Doryuu"] = {
				["DisplayName"] = "Doryuu Taiga",
				["Price"] = 4000,
				["ChakraMultiplier"] = 75,
				["Icon"] = "rbxassetid://113777717388055",
				["ButtonLabel"] = "DORYUU TAIGA",
				["Folder"] = "Doryuu",
				["VFX"] = "DoryuuVFX",
				["Animations"] = { ["charge"] = "Doryuu_Charge", ["hold"] = "Doryuu_Hold", ["strike"] = "Doryuu_Strike" },
				["AnimationsR6"] = { ["charge"] = "Doryuu_Charge_R6", ["hold"] = "Doryuu_Hold_R6", ["strike"] = "Doryuu_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 42,
				["BlastRadius"] = 7,
				["KnockbackSpeed"] = 12,
				["KnockbackUp"] = 58,
				["KnockbackSpin"] = 10,
				["ProjectileSpeed"] = 48,
				["Range"] = 55,
				["AimCone"] = 30,
				["HomingTurn"] = 6,
				["ExtraFlightTime"] = 0.5,
				["SpikeTime"] = 1.1,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Housenka"] = {
				["DisplayName"] = "Housenka",
				["Price"] = 15000,
				["ChakraMultiplier"] = 190,
				["Icon"] = "rbxassetid://112701071279102",
				["ButtonLabel"] = "HOUSENKA",
				["Folder"] = "Housenka",
				["VFX"] = "HousenkaVFX",
				["Animations"] = { ["charge"] = "Housenka_Charge", ["hold"] = "Housenka_Hold", ["strike"] = "Housenka_Strike" },
				["AnimationsR6"] = { ["charge"] = "Housenka_Charge_R6", ["hold"] = "Housenka_Hold_R6", ["strike"] = "Housenka_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 8,
				["Damage"] = 6,
				["BlastRadius"] = 4,
				["KnockbackSpeed"] = 8,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["VolleyInterval"] = 0.06666666666666667,
				["VolleySpread"] = 30,
				["AimCone"] = 40,
				["HomingTurn"] = 7,
				["ProjectileSpeed"] = 65,
				["ProjectileSize"] = 1.8,
				["Range"] = 65,
				["ExtraFlightTime"] = 1,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Raikiri"] = {
				["DisplayName"] = "Raikiri",
				["Price"] = 60000,
				["ChakraMultiplier"] = 480,
				["Icon"] = "rbxassetid://129147288983230",
				["ButtonLabel"] = "RAIKIRI",
				["Folder"] = "Raikiri",
				["VFX"] = "RaikiriVFX",
				["Animations"] = { ["charge"] = "Raikiri_Charge", ["hold"] = "Raikiri_Hold", ["strike"] = "Raikiri_Strike" },
				["AnimationsR6"] = { ["charge"] = "Raikiri_Charge_R6", ["hold"] = "Raikiri_Hold_R6", ["strike"] = "Raikiri_Strike_R6" },
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 40,
				["HitRadius"] = 3.5,
				["MaxReach"] = 24,
				["AoeRadius"] = 9,
				["KnockbackSpeed"] = 45,
				["KnockbackUp"] = 16,
				["KnockbackSpin"] = 8,
				["LungeSpeed"] = 88,
				["LungeTime"] = 0.22,
				["HitStop"] = 0.23333333333333334,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Hiraishin"] = {
				["DisplayName"] = "Hiraishin",
				["Price"] = 225000,
				["ChakraMultiplier"] = 1250,
				["Icon"] = "rbxassetid://132948492609610",
				["ButtonLabel"] = "HIRAISHIN",
				["Folder"] = "Hiraishin",
				["VFX"] = "HiraishinVFX",
				["Animations"] = { ["charge"] = "Hiraishin_Charge", ["hold"] = "Hiraishin_Hold", ["strike"] = "Hiraishin_Strike" },
				["AnimationsR6"] = { ["charge"] = "Hiraishin_Charge_R6", ["hold"] = "Hiraishin_Hold_R6", ["strike"] = "Hiraishin_Strike_R6" },
				["Type"] = "Hiraishin",
				["FollowUp"] = "Rasengan",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["KunaiDamage"] = 8,
				["ProjectileSpeed"] = 150,
				["Range"] = 65,
				["AimCone"] = 25,
				["HomingTurn"] = 14,
				["TeleportDelay"] = 0.12,
				["BehindDistance"] = 3.4,
				["ReturnAfter"] = true,
				["ReturnDelay"] = 0.05,
				["Damage"] = 35,
				["HitRadius"] = 3.8,
				["MaxReach"] = 16,
				["AoeRadius"] = 8,
				["KnockbackSpeed"] = 70,
				["KnockbackUp"] = 34,
				["KnockbackSpin"] = 25,
				["LungeSpeed"] = 62,
				["LungeTime"] = 0.16,
				["HitStop"] = 0.2,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Rasenshuriken"] = {
				["DisplayName"] = "Rasenshuriken",
				["Price"] = 650000,
				["ChakraMultiplier"] = 3000,
				["Icon"] = "rbxassetid://131059647619840",
				["ButtonLabel"] = "RASENSHURIKEN",
				["Folder"] = "Rasenshuriken",
				["VFX"] = "RasenshurikenVFX",
				["Animations"] = { ["charge"] = "Rasenshuriken_Charge", ["hold"] = "Rasenshuriken_Hold", ["strike"] = "Rasenshuriken_Strike" },
				["AnimationsR6"] = {
					["charge"] = "Rasenshuriken_Charge_R6",
					["hold"] = "Rasenshuriken_Hold_R6",
					["strike"] = "Rasenshuriken_Strike_R6"
				},
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 25,
				["BlastRadius"] = 10,
				["BlastDuration"] = 1.2,
				["BlastTicks"] = 4,
				["BlastTickDamage"] = 6,
				["BlastTickInterval"] = 0.25,
				["KnockbackSpeed"] = 12,
				["KnockbackUp"] = 18,
				["KnockbackSpin"] = 6,
				["ProjectileSpeed"] = 45,
				["Range"] = 70,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Shinra"] = {
				["DisplayName"] = "Shinra Tensei",
				["Price"] = 2000000,
				["ChakraMultiplier"] = 7500,
				["Icon"] = "rbxassetid://113212168129336",
				["ButtonLabel"] = "SHINRA TENSEI",
				["Folder"] = "Shinra",
				["VFX"] = "ShinraVFX",
				["Animations"] = { ["charge"] = "Shinra_Charge", ["hold"] = "Shinra_Hold", ["strike"] = "Shinra_Strike" },
				["AnimationsR6"] = { ["charge"] = "Shinra_Charge_R6", ["hold"] = "Shinra_Hold_R6", ["strike"] = "Shinra_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 30,
				["BlastRadius"] = 18,
				["KnockbackSpeed"] = 110,
				["KnockbackUp"] = 35,
				["KnockbackSpin"] = 12,
				["ProjectileSpeed"] = 40,
				["Range"] = 4,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Mokuton"] = {
				["DisplayName"] = "Jukai Kotan",
				["Price"] = 6500000,
				["ChakraMultiplier"] = 20000,
				["Icon"] = "rbxassetid://120021878484724",
				["ButtonLabel"] = "JUKAI KOTAN",
				["Folder"] = "Mokuton",
				["VFX"] = "MokutonVFX",
				["Animations"] = { ["charge"] = "Mokuton_Charge", ["hold"] = "Mokuton_Hold", ["strike"] = "Mokuton_Strike" },
				["AnimationsR6"] = { ["charge"] = "Mokuton_Charge_R6", ["hold"] = "Mokuton_Hold_R6", ["strike"] = "Mokuton_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["PullRadius"] = 8,
				["PullTime"] = 1.3,
				["PullTicks"] = 3,
				["PullTickDamage"] = 4,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0.6,
				["LiftHeight"] = 8,
				["GripEach"] = true,
				["GripRadius"] = 12,
				["CastUntilImpact"] = true,
				["Damage"] = 32,
				["BlastRadius"] = 6,
				["KnockbackSpeed"] = 12,
				["KnockbackUp"] = -70,
				["KnockbackSpin"] = 6,
				["ProjectileSpeed"] = 55,
				["Range"] = 45,
				["AimCone"] = 30,
				["HomingTurn"] = 7,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Manda"] = {
				["DisplayName"] = "Kuchiyose: Manda",
				["Price"] = 22500000,
				["ChakraMultiplier"] = 50000,
				["Icon"] = "rbxassetid://88378388491428",
				["ButtonLabel"] = "MANDA",
				["Folder"] = "Manda",
				["VFX"] = "MandaVFX",
				["Animations"] = { ["charge"] = "Manda_Charge", ["hold"] = "Manda_Hold", ["strike"] = "Manda_Strike" },
				["AnimationsR6"] = { ["charge"] = "Manda_Charge_R6", ["hold"] = "Manda_Hold_R6", ["strike"] = "Manda_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 42,
				["BlastRadius"] = 12,
				["KnockbackSpeed"] = 40,
				["KnockbackUp"] = 55,
				["KnockbackSpin"] = 14,
				["StrikeDelay"] = 0.85,
				["Range"] = 55,
				["AimCone"] = 40,
				["ProjectileSpeed"] = 100,
				["ExtraFlightTime"] = 1.2,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Kirin"] = {
				["DisplayName"] = "Kirin",
				["Price"] = 75000000,
				["ChakraMultiplier"] = 150000,
				["Icon"] = "rbxassetid://104985330106813",
				["ButtonLabel"] = "KIRIN",
				["Folder"] = "Kirin",
				["VFX"] = "KirinVFX",
				["Animations"] = { ["charge"] = "Kirin_Charge", ["hold"] = "Kirin_Hold", ["strike"] = "Kirin_Strike" },
				["AnimationsR6"] = { ["charge"] = "Kirin_Charge_R6", ["hold"] = "Kirin_Hold_R6", ["strike"] = "Kirin_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 50,
				["BlastRadius"] = 10,
				["KnockbackSpeed"] = 30,
				["KnockbackUp"] = 50,
				["KnockbackSpin"] = 15,
				["StrikeDelay"] = 0.5,
				["DiveTime"] = 0.38,
				["Range"] = 55,
				["AimCone"] = 35,
				["ProjectileSpeed"] = 100,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["SenEiJashu"] = {
				["DisplayName"] = "Sen\'ei Jashu",
				["ShopItem"] = "Jutsu_SenEiJashu",
				["ChakraMultiplier"] = 2500,
				["Icon"] = "rbxasset://textures/ui/GuiImagePlaceholder.png",
				["ButtonLabel"] = "SEN\'EI JASHU",
				["Folder"] = "SenEiJashu",
				["VFX"] = "SenEiJashuVFX",
				["Animations"] = { ["charge"] = "SenEiJashu_Charge", ["hold"] = "SenEiJashu_Hold", ["strike"] = "SenEiJashu_Strike" },
				["AnimationsR6"] = { ["charge"] = "SenEiJashu_Charge_R6", ["hold"] = "SenEiJashu_Hold_R6", ["strike"] = "SenEiJashu_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 6,
				["Damage"] = 12,
				["BlastRadius"] = 7,
				["SnakeWidth"] = 1.7,
				["KnockbackSpeed"] = 14,
				["KnockbackUp"] = 10,
				["KnockbackSpin"] = 4,
				["VolleyInterval"] = 0.05,
				["AimCone"] = 70,
				["ProjectileSpeed"] = 75,
				["Range"] = 55,
				["ExtraFlightTime"] = 1,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Chibaku"] = {
				["DisplayName"] = "Chibaku Tensei",
				["ShopItem"] = "Jutsu_Chibaku",
				["BestPercent"] = 125,
				["ChakraMultiplier"] = 3.75e16,
				["Icon"] = "rbxassetid://113394304710186",
				["ButtonLabel"] = "CHIBAKU TENSEI",
				["Folder"] = "Chibaku",
				["VFX"] = "ChibakuVFX",
				["Animations"] = { ["charge"] = "Chibaku_Charge", ["hold"] = "Chibaku_Hold", ["strike"] = "Chibaku_Strike" },
				["AnimationsR6"] = { ["charge"] = "Chibaku_Charge_R6", ["hold"] = "Chibaku_Hold_R6", ["strike"] = "Chibaku_Strike_R6" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["PullRadius"] = 16,
				["PullTime"] = 1.8,
				["PullTicks"] = 4,
				["PullTickDamage"] = 6,
				["PullSpeed"] = 45,
				["HoldRadius"] = 3,
				["Damage"] = 48,
				["BlastRadius"] = 9,
				["KnockbackSpeed"] = 45,
				["KnockbackUp"] = 25,
				["KnockbackSpin"] = 15,
				["ProjectileSpeed"] = 35,
				["Range"] = 20,
				["AimCone"] = 35,
				["OrbHeight"] = 7,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["GoukaMekkyaku"] = {
				["DisplayName"] = "Gouka Mekkyaku",
				["ShopItem"] = "Jutsu_GoukaMekkyaku",
				["BestPercent"] = 200,
				["ChakraMultiplier"] = 6e16,
				["Icon"] = "rbxasset://textures/ui/GuiImagePlaceholder.png",
				["ButtonLabel"] = "GOUKA MEKKYAKU",
				["Folder"] = "GoukaMekkyaku",
				["VFX"] = "GoukaMekkyakuVFX",
				["Animations"] = { ["charge"] = "GoukaMekkyaku_Charge", ["hold"] = "GoukaMekkyaku_Hold", ["strike"] = "GoukaMekkyaku_Strike" },
				["AnimationsR6"] = {
					["charge"] = "GoukaMekkyaku_Charge_R6",
					["hold"] = "GoukaMekkyaku_Hold_R6",
					["strike"] = "GoukaMekkyaku_Strike_R6"
				},
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 30,
				["BlastRadius"] = 16,
				["BlastDuration"] = 1.8,
				["BlastTicks"] = 6,
				["BlastTickDamage"] = 9,
				["BlastTickInterval"] = 0.3,
				["KnockbackSpeed"] = 22,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 6,
				["KnockbackFromCaster"] = true,
				["WaveReach"] = 22,
				["WaveTime"] = 0.35,
				["WaveSpread"] = 32,
				["ProjectileSpeed"] = 60,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Hyouton"] = {
				["DisplayName"] = "Sensatsu Suishou",
				["Price"] = 150000000,
				["ChakraMultiplier"] = 400000,
				["Icon"] = "rbxassetid://138273725973012",
				["ButtonLabel"] = "SENSATSU SUISHOU",
				["Folder"] = "Hyouton",
				["VFX"] = "HyoutonVFX",
				["Animations"] = { ["charge"] = "Hyouton_Charge", ["hold"] = "Hyouton_Hold", ["strike"] = "Hyouton_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 20,
				["Damage"] = 2,
				["BlastRadius"] = 4,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 4,
				["KnockbackSpin"] = 2,
				["VolleyInterval"] = 0.025,
				["AimCone"] = 45,
				["HomingTurn"] = 18,
				["ProjectileSpeed"] = 110,
				["Range"] = 65,
				["ExtraFlightTime"] = 1,
				["StrikeDelay"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Kamui"] = {
				["DisplayName"] = "Kamui",
				["Price"] = 450000000,
				["ChakraMultiplier"] = 1000000,
				["Icon"] = "rbxassetid://84277278294519",
				["ButtonLabel"] = "KAMUI",
				["Folder"] = "Kamui",
				["VFX"] = "KamuiVFX",
				["Animations"] = { ["charge"] = "Kamui_Charge", ["hold"] = "Kamui_Hold", ["strike"] = "Kamui_Strike" },
				["Type"] = "Gaze",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Range"] = 60,
				["AimCone"] = 25,
				["CenterHeight"] = 4.5,
				["LiftOverRoot"] = 1.5,
				["PullRadius"] = 11,
				["PullTime"] = 1.4,
				["PullTicks"] = 4,
				["PullTickDamage"] = 4.29,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0.8,
				["PullSpin"] = 9,
				["Damage"] = 22.86,
				["BlastRadius"] = 8,
				["KnockbackSpeed"] = 22,
				["KnockbackUp"] = 14,
				["KnockbackSpin"] = 10,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Bijuudama"] = {
				["DisplayName"] = "Bijuudama",
				["GamePassId"] = 2088299447,
				["BestPercent"] = 350,
				["ChakraMultiplier"] = 1.05e17,
				["Icon"] = "rbxassetid://84184748127207",
				["ButtonLabel"] = "BIJUUDAMA",
				["Folder"] = "Bijuudama",
				["VFX"] = "BijuudamaVFX",
				["Animations"] = { ["charge"] = "Bijuudama_Charge", ["hold"] = "Bijuudama_Hold", ["strike"] = "Bijuudama_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 75,
				["BlastRadius"] = 15,
				["KnockbackSpeed"] = 55,
				["KnockbackUp"] = 32,
				["KnockbackSpin"] = 12,
				["ProjectileSpeed"] = 60,
				["ProjectileSize"] = 4.2,
				["Range"] = 70,
				["AimCone"] = 30,
				["HomingTurn"] = 2.5,
				["ExtraFlightTime"] = 1.2,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Kagemane"] = {
				["DisplayName"] = "Kagemane no Jutsu",
				["Price"] = 1250000000,
				["ChakraMultiplier"] = 2500000,
				["Icon"] = "rbxassetid://95719411076671",
				["ButtonLabel"] = "KAGEMANE NO JUTSU",
				["Folder"] = "Kagemane",
				["VFX"] = "KagemaneVFX",
				["Animations"] = { ["charge"] = "Kagemane_Charge", ["hold"] = "Kagemane_Hold", ["strike"] = "Kagemane_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 8,
				["AimAllAround"] = true,
				["AimCone"] = 30,
				["CloseRange"] = 6,
				["ProjectileSpeed"] = 80,
				["Range"] = 40,
				["ExtraFlightTime"] = 0.6,
				["GripEach"] = true,
				["GripRadius"] = 1.6,
				["GripTarget"] = true,
				["GripTolerance"] = 12,
				["LiftHeight"] = 3,
				["HoldInPlace"] = true,
				["PullRadius"] = 1.6,
				["PullTime"] = 2,
				["PullTicks"] = 4,
				["PullTickDamage"] = 2.34,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0,
				["Damage"] = 31.15,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 8,
				["KnockbackUp"] = 10,
				["KnockbackSpin"] = 0,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["SabakuSousou"] = {
				["DisplayName"] = "Sabaku Sousou",
				["Price"] = 3750000000,
				["ChakraMultiplier"] = 6000000,
				["Icon"] = "rbxassetid://131953709550847",
				["ButtonLabel"] = "SABAKU SOUSOU",
				["Folder"] = "SabakuSousou",
				["VFX"] = "SabakuSousouVFX",
				["Animations"] = { ["charge"] = "SabakuSousou_Charge", ["hold"] = "SabakuSousou_Hold", ["strike"] = "SabakuSousou_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["PullRadius"] = 8,
				["PullTime"] = 1.3,
				["PullTicks"] = 3,
				["PullTickDamage"] = 3.68,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0.6,
				["LiftHeight"] = 6,
				["GripEach"] = true,
				["GripRadius"] = 12,
				["CastUntilImpact"] = true,
				["Damage"] = 29.45,
				["BlastRadius"] = 6,
				["KnockbackSpeed"] = 12,
				["KnockbackUp"] = -45,
				["KnockbackSpin"] = 6,
				["ProjectileSpeed"] = 60,
				["Range"] = 45,
				["AimCone"] = 30,
				["HomingTurn"] = 7,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Jinton"] = {
				["DisplayName"] = "Jinton: Genkai Hakuri no Jutsu",
				["Price"] = 12500000000,
				["ChakraMultiplier"] = 15000000,
				["Icon"] = "rbxassetid://72326318525573",
				["ButtonLabel"] = "JINTON",
				["Folder"] = "Jinton",
				["VFX"] = "JintonVFX",
				["Animations"] = { ["charge"] = "Jinton_Charge", ["hold"] = "Jinton_Hold", ["strike"] = "Jinton_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 31.97,
				["BlastRadius"] = 11,
				["BlastTicks"] = 1,
				["BlastTickInterval"] = 0.6,
				["BlastTickDamage"] = 8.53,
				["BlastDuration"] = 0.6,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 16,
				["KnockbackSpin"] = 3,
				["BlastSize"] = 22,
				["ProjectileSpeed"] = 75,
				["ProjectileSize"] = 2.2,
				["Range"] = 60,
				["AimCone"] = 30,
				["HomingTurn"] = 3,
				["ClusterAim"] = true,
				["ClusterCone"] = 75,
				["ClusterMargin"] = 0.85,
				["ClusterMaxLead"] = 40,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Yoton"] = {
				["DisplayName"] = "Yoton: Yokai no Jutsu",
				["Price"] = 37500000000,
				["ChakraMultiplier"] = 40000000,
				["Icon"] = "rbxassetid://86659753071244",
				["ButtonLabel"] = "YOTON",
				["Folder"] = "Yoton",
				["VFX"] = "YotonVFX",
				["Animations"] = { ["charge"] = "Yoton_Charge", ["hold"] = "Yoton_Hold", ["strike"] = "Yoton_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 17.57,
				["BlastRadius"] = 10,
				["BlastTicks"] = 8,
				["BlastTickInterval"] = 0.5,
				["BlastTickDamage"] = 2.93,
				["BlastDuration"] = 4,
				["KnockbackSpeed"] = 3,
				["KnockbackUp"] = 9,
				["KnockbackSpin"] = 2,
				["SprayTime"] = 0.5,
				["SprayReach"] = 22,
				["ProjectileSpeed"] = 55,
				["Range"] = 36,
				["AimCone"] = 35,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["BakutonC1"] = {
				["DisplayName"] = "Bakuton: C1",
				["Price"] = 100000000000,
				["ChakraMultiplier"] = 100000000,
				["Icon"] = "rbxassetid://79047822760992",
				["ButtonLabel"] = "BAKUTON C1",
				["Folder"] = "BakutonC1",
				["VFX"] = "BakutonC1VFX",
				["Animations"] = { ["charge"] = "BakutonC1_Charge", ["hold"] = "BakutonC1_Hold", ["strike"] = "BakutonC1_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 6,
				["Damage"] = 6.83,
				["BlastRadius"] = 6,
				["KnockbackSpeed"] = 18,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 8,
				["KatsuTime"] = 1,
				["ProjectileSpeed"] = 55,
				["Range"] = 40,
				["AimCone"] = 40,
				["HomingTurn"] = 6,
				["ExtraFlightTime"] = 1,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Sawarabi"] = {
				["DisplayName"] = "Sawarabi no Mai",
				["Price"] = 250000000000,
				["ChakraMultiplier"] = 250000000,
				["Icon"] = "rbxassetid://132702326991214",
				["ButtonLabel"] = "SAWARABI",
				["Folder"] = "Sawarabi",
				["VFX"] = "SawarabiVFX",
				["Animations"] = { ["charge"] = "Sawarabi_Charge", ["hold"] = "Sawarabi_Hold", ["strike"] = "Sawarabi_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["Damage"] = 23.71,
				["BlastRadius"] = 11,
				["BlastTicks"] = 3,
				["BlastTickInterval"] = 0.3,
				["BlastTickDamage"] = 5.93,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 34,
				["KnockbackSpin"] = 6,
				["ProjectileSpeed"] = 50,
				["Range"] = 55,
				["AimCone"] = 35,
				["HomingTurn"] = 6,
				["ExtraFlightTime"] = 0.5,
				["SpikeTime"] = 1.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Shikigami"] = {
				["DisplayName"] = "Shikigami no Mai",
				["Price"] = 650000000000,
				["ChakraMultiplier"] = 600000000,
				["Icon"] = "rbxassetid://103288564894950",
				["ButtonLabel"] = "SHIKIGAMI",
				["Folder"] = "Shikigami",
				["VFX"] = "ShikigamiVFX",
				["Animations"] = { ["charge"] = "Shikigami_Charge", ["hold"] = "Shikigami_Hold", ["strike"] = "Shikigami_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 7,
				["Damage"] = 5.93,
				["BlastRadius"] = 4.5,
				["KnockbackSpeed"] = 5,
				["KnockbackUp"] = 8,
				["KnockbackSpin"] = 2,
				["FireTime"] = 0.3,
				["VolleyInterval"] = 0.07,
				["MaxTargets"] = 3,
				["ProjectileSpeed"] = 75,
				["Range"] = 45,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 1,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Shakuton"] = {
				["DisplayName"] = "Shakuton: Kajousatsu",
				["Price"] = 1500000000000,
				["ChakraMultiplier"] = 1500000000,
				["Icon"] = "rbxassetid://102295464742344",
				["ButtonLabel"] = "SHAKUTON",
				["Folder"] = "Shakuton",
				["VFX"] = "ShakutonVFX",
				["Animations"] = { ["charge"] = "Shakuton_Charge", ["hold"] = "Shakuton_Hold", ["strike"] = "Shakuton_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 5,
				["Damage"] = 8.3,
				["BlastRadius"] = 4.5,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 10,
				["KnockbackSpin"] = 3,
				["VolleyInterval"] = 0.07,
				["StickTime"] = 0.55,
				["MaxTargets"] = 3,
				["ProjectileSpeed"] = 48,
				["Range"] = 45,
				["AimCone"] = 40,
				["HomingTurn"] = 7,
				["ExtraFlightTime"] = 1.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Ranton"] = {
				["DisplayName"] = "Ranton: Reirei Kouga",
				["Price"] = 4000000000000,
				["ChakraMultiplier"] = 4000000000,
				["Icon"] = "rbxassetid://125338054865220",
				["ButtonLabel"] = "RANTON",
				["Folder"] = "Ranton",
				["VFX"] = "RantonVFX",
				["Animations"] = { ["charge"] = "Ranton_Charge", ["hold"] = "Ranton_Hold", ["strike"] = "Ranton_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 20,
				["MinLinks"] = 5,
				["Damage"] = 8.4,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["BeamSpeed"] = 360,
				["BounceGap"] = 0.06,
				["BounceRange"] = 120,
				["ChainTime"] = 1.7,
				["ProjectileSpeed"] = 300,
				["Range"] = 60,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.9,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Kikaichu"] = {
				["DisplayName"] = "Hijutsu: Kikaichuu",
				["Price"] = 10000000000000,
				["ChakraMultiplier"] = 10000000000,
				["Icon"] = "rbxassetid://128708700367543",
				["ButtonLabel"] = "KIKAICHUU",
				["Folder"] = "Kikaichu",
				["VFX"] = "KikaichuVFX",
				["Animations"] = { ["charge"] = "Kikaichu_Charge", ["hold"] = "Kikaichu_Hold", ["strike"] = "Kikaichu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["Volley"] = 12,
				["SwarmRadius"] = 30,
				["SwarmSpeed"] = 70,
				["ProjectileSpeed"] = 70,
				["Range"] = 40,
				["ExtraFlightTime"] = 0.4,
				["GripEach"] = true,
				["GripRadius"] = 1.6,
				["GripTarget"] = true,
				["GripTolerance"] = 12,
				["LiftHeight"] = 0.6,
				["HoldInPlace"] = true,
				["PullRadius"] = 1.6,
				["PullTime"] = 1.75,
				["PullTicks"] = 6,
				["PullTickDamage"] = 6,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0,
				["Damage"] = 6,
				["BlastRadius"] = 1,
				["KnockbackSpeed"] = 0,
				["KnockbackUp"] = 0,
				["KnockbackSpin"] = 0,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Haisekisho"] = {
				["DisplayName"] = "Katon: Haisekishou",
				["Price"] = 25000000000000,
				["ChakraMultiplier"] = 25000000000,
				["Icon"] = "rbxassetid://86939172986024",
				["ButtonLabel"] = "HAISEKISHOU",
				["Folder"] = "Haisekisho",
				["VFX"] = "HaisekishoVFX",
				["Animations"] = { ["charge"] = "Haisekisho_Charge", ["hold"] = "Haisekisho_Hold", ["strike"] = "Haisekisho_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 24,
				["BlastRadius"] = 9,
				["BlastTicks"] = 3,
				["BlastTickInterval"] = 0.3,
				["BlastTickDamage"] = 6,
				["BlastDuration"] = 1.2,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 26,
				["KnockbackSpin"] = 5,
				["SprayTime"] = 0.5,
				["SprayReach"] = 22,
				["CloudSpeed"] = 55,
				["IgniteDelay"] = 0.75,
				["FireSpeed"] = 70,
				["ProjectileSpeed"] = 40,
				["Range"] = 36,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Hashoko"] = {
				["DisplayName"] = "Shouton: Hashoukou",
				["Price"] = 75000000000000,
				["ChakraMultiplier"] = 75000000000,
				["Icon"] = "rbxassetid://130541206311215",
				["ButtonLabel"] = "HASHOUKOU",
				["Folder"] = "Hashoko",
				["VFX"] = "HashokoVFX",
				["Animations"] = { ["charge"] = "Hashoko_Charge", ["hold"] = "Hashoko_Hold", ["strike"] = "Hashoko_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["GripEach"] = true,
				["GripRadius"] = 10,
				["HoldInPlace"] = true,
				["LiftHeight"] = 3,
				["PullRadius"] = 1.6,
				["PullTime"] = 1.2,
				["PullTicks"] = 3,
				["PullTickDamage"] = 6.07,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0,
				["Damage"] = 24.29,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 14,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 4,
				["ProjectileSpeed"] = 55,
				["Range"] = 40,
				["AimCone"] = 35,
				["HomingTurn"] = 7,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["EntonKagutsuchi"] = {
				["DisplayName"] = "Enton: Kagutsuchi",
				["Price"] = 150000000000000,
				["ChakraMultiplier"] = 200000000000,
				["Icon"] = "rbxassetid://130497755311936",
				["ButtonLabel"] = "ENTON KAGUTSUCHI",
				["Folder"] = "EntonKagutsuchi",
				["VFX"] = "EntonKagutsuchiVFX",
				["Animations"] = {
					["charge"] = "EntonKagutsuchi_Charge",
					["hold"] = "EntonKagutsuchi_Hold",
					["strike"] = "EntonKagutsuchi_Strike"
				},
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["Volley"] = 8,
				["Damage"] = 24.29,
				["BlastRadius"] = 4,
				["BlastTicks"] = 3,
				["BlastTickInterval"] = 0.3,
				["BlastTickDamage"] = 6.07,
				["BlastDuration"] = 1,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 3,
				["CreepSpeed"] = 50,
				["SpreadRadius"] = 34,
				["SprayReach"] = 22,
				["SpikeTime"] = 1,
				["ProjectileSpeed"] = 50,
				["Range"] = 40,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["TengaiShinsei"] = {
				["DisplayName"] = "Tengai Shinsei",
				["Price"] = 350000000000000,
				["ChakraMultiplier"] = 500000000000,
				["Icon"] = "rbxassetid://85978206296531",
				["ButtonLabel"] = "TENGAI SHINSEI",
				["Folder"] = "TengaiShinsei",
				["VFX"] = "TengaiShinseiVFX",
				["Animations"] = { ["charge"] = "TengaiShinsei_Charge", ["hold"] = "TengaiShinsei_Hold", ["strike"] = "TengaiShinsei_Strike" },
				["Type"] = "Projectile",
				["ClusterAim"] = true,
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["Damage"] = 31.53,
				["BlastRadius"] = 16,
				["BlastTicks"] = 2,
				["BlastTickInterval"] = 0.3,
				["BlastTickDamage"] = 5.73,
				["KnockbackSpeed"] = 16,
				["KnockbackUp"] = 34,
				["KnockbackSpin"] = 4,
				["FallTime"] = 0.55,
				["MeteorSize"] = 13,
				["SprayReach"] = 24,
				["ClusterMargin"] = 0.8,
				["ProjectileSpeed"] = 80,
				["Range"] = 40,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["ShishoFuin"] = {
				["DisplayName"] = "F\197\171injutsu: Shish\197\141 F\197\171in",
				["Price"] = 800000000000000,
				["ChakraMultiplier"] = 1250000000000,
				["Icon"] = "rbxassetid://72792597187670",
				["ButtonLabel"] = "SHISHOU FUUIN",
				["Folder"] = "ShishoFuin",
				["VFX"] = "ShishoFuinVFX",
				["Animations"] = { ["charge"] = "ShishoFuin_Charge", ["hold"] = "ShishoFuin_Hold", ["strike"] = "ShishoFuin_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["GripEach"] = true,
				["GripRadius"] = 18,
				["HoldInPlace"] = true,
				["LiftHeight"] = 3,
				["PullRadius"] = 18,
				["PullTime"] = 1.5,
				["PullTicks"] = 3,
				["PullTickDamage"] = 6.14,
				["PullSpeed"] = 40,
				["HoldRadius"] = 0,
				["Damage"] = 24.57,
				["BlastRadius"] = 4,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 26,
				["KnockbackSpin"] = 3,
				["ProjectileSpeed"] = 60,
				["Range"] = 40,
				["SprayReach"] = 14,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["FutonKamaitachi"] = {
				["DisplayName"] = "F\197\171ton: Kamaitachi no Jutsu",
				["Price"] = 2000000000000000,
				["ChakraMultiplier"] = 3000000000000,
				["Icon"] = "rbxassetid://106428503006299",
				["ButtonLabel"] = "KAMAITACHI",
				["Folder"] = "FutonKamaitachi",
				["VFX"] = "FutonKamaitachiVFX",
				["Animations"] = {
					["charge"] = "FutonKamaitachi_Charge",
					["hold"] = "FutonKamaitachi_Hold",
					["strike"] = "FutonKamaitachi_Strike"
				},
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 24.57,
				["BlastRadius"] = 14,
				["BlastDuration"] = 0.6,
				["BlastTicks"] = 3,
				["BlastTickDamage"] = 6.14,
				["BlastTickInterval"] = 0.15,
				["KnockbackSpeed"] = 16,
				["KnockbackUp"] = 20,
				["KnockbackSpin"] = 10,
				["KnockbackFromCaster"] = true,
				["WaveReach"] = 14,
				["WaveTime"] = 0.2,
				["WaveSpread"] = 35,
				["ProjectileSpeed"] = 60,
				["Range"] = 30,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["BakutonJiraiken"] = {
				["DisplayName"] = "Bakuton: Jiraiken",
				["Price"] = 5000000000000000,
				["ChakraMultiplier"] = 7500000000000,
				["Icon"] = "rbxassetid://95259853369371",
				["ButtonLabel"] = "JIRAIKEN",
				["Folder"] = "BakutonJiraiken",
				["VFX"] = "BakutonJiraikenVFX",
				["Animations"] = {
					["charge"] = "BakutonJiraiken_Charge",
					["hold"] = "BakutonJiraiken_Hold",
					["strike"] = "BakutonJiraiken_Strike"
				},
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 7,
				["Damage"] = 14.5,
				["BlastRadius"] = 5,
				["KnockbackSpeed"] = 8,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["ChainDelay"] = 0.05,
				["ChainStart"] = 5,
				["ChainStep"] = 4,
				["ChainGap"] = 0.07,
				["ProjectileSpeed"] = 60,
				["Range"] = 32,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Soshoryu"] = {
				["DisplayName"] = "S\197\141sh\197\141ry\197\171",
				["Price"] = 1.25e16,
				["ChakraMultiplier"] = 20000000000000,
				["Icon"] = "rbxassetid://133796106822133",
				["ButtonLabel"] = "SOSHORYU",
				["Folder"] = "Soshoryu",
				["VFX"] = "SoshoryuVFX",
				["Animations"] = { ["charge"] = "Soshoryu_Charge", ["hold"] = "Soshoryu_Hold", ["strike"] = "Soshoryu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 12,
				["VolleyInterval"] = 0.05,
				["Damage"] = 3.63,
				["BlastRadius"] = 4,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 3,
				["KnockbackSpin"] = 0,
				["KnockbackFromCaster"] = true,
				["ProjectileSpeed"] = 95,
				["Range"] = 40,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["KongoFusa"] = {
				["DisplayName"] = "Kong\197\141 F\197\171sa",
				["Price"] = 3.5e16,
				["ChakraMultiplier"] = 50000000000000,
				["Icon"] = "rbxassetid://131127135270686",
				["ButtonLabel"] = "KONGO FUSA",
				["Folder"] = "KongoFusa",
				["VFX"] = "KongoFusaVFX",
				["Animations"] = { ["charge"] = "KongoFusa_Charge", ["hold"] = "KongoFusa_Hold", ["strike"] = "KongoFusa_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["CastUntilImpact"] = true,
				["Volley"] = 8,
				["ChainRadius"] = 30,
				["ProjectileSpeed"] = 85,
				["Range"] = 40,
				["ExtraFlightTime"] = 0.5,
				["GripEach"] = true,
				["GripRadius"] = 1.6,
				["GripTarget"] = true,
				["GripTolerance"] = 12,
				["LiftHeight"] = 9,
				["PullRadius"] = 1.6,
				["PullTime"] = 0.5,
				["PullTicks"] = 0,
				["PullTickDamage"] = 0,
				["PullSpeed"] = 100,
				["HoldRadius"] = 0,
				["Damage"] = 43.5,
				["BlastRadius"] = 1,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = -120,
				["SlamOnLand"] = true,
				["SoundOnce"] = 1,
				["KnockbackSpin"] = 4,
				["AimCone"] = 40,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Daibakufu"] = {
				["DisplayName"] = "Suiton: Daibakufu",
				["Price"] = 1e17,
				["ChakraMultiplier"] = 125000000000000,
				["Icon"] = "rbxassetid://106518242234569",
				["ButtonLabel"] = "DAIBAKUFU",
				["Folder"] = "Daibakufu",
				["VFX"] = "DaibakufuVFX",
				["Animations"] = { ["charge"] = "Daibakufu_Charge", ["hold"] = "Daibakufu_Hold", ["strike"] = "Daibakufu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 44,
				["BlastRadius"] = 19,
				["KnockbackSpeed"] = 50,
				["KnockbackUp"] = 24,
				["KnockbackSpin"] = 8,
				["KnockbackFromCaster"] = true,
				["ProjectileSpeed"] = 55,
				["ProjectileSize"] = 12,
				["Range"] = 60,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Gatsuga"] = {
				["DisplayName"] = "Gats\197\171ga",
				["Price"] = 3e17,
				["ChakraMultiplier"] = 300000000000000,
				["Icon"] = "rbxassetid://90269232526123",
				["ButtonLabel"] = "GATSUGA",
				["Folder"] = "Gatsuga",
				["VFX"] = "GatsugaVFX",
				["Animations"] = { ["charge"] = "Gatsuga_Charge", ["hold"] = "Gatsuga_Hold", ["strike"] = "Gatsuga_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Volley"] = 20,
				["Damage"] = 22,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 3,
				["KnockbackFromCaster"] = true,
				["DrillSpeed"] = 180,
				["GrindTime"] = 0.06,
				["TwinDelay"] = 0.07,
				["ChainTime"] = 1,
				["ProjectileSpeed"] = 300,
				["Range"] = 40,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.9,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Suikodan"] = {
				["DisplayName"] = "Suiton: Suik\197\141dan",
				["Price"] = 9e17,
				["ChakraMultiplier"] = 750000000000000,
				["Icon"] = "rbxassetid://94109184042590",
				["ButtonLabel"] = "SUIKODAN",
				["Folder"] = "Suikodan",
				["VFX"] = "SuikodanVFX",
				["Animations"] = { ["charge"] = "Suikodan_Charge", ["hold"] = "Suikodan_Hold", ["strike"] = "Suikodan_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["SoundOnce"] = 0.12,
				["Volley"] = 24,
				["Damage"] = 14.83,
				["BlastRadius"] = 4,
				["KnockbackSpeed"] = 5,
				["KnockbackUp"] = 14,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["Sharks"] = 3,
				["SharkGap"] = 0.22,
				["LaneGap"] = 2.6,
				["SharkSpeed"] = 65,
				["BiteWidth"] = 6,
				["ProjectileSpeed"] = 65,
				["Range"] = 48,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Doryuheki"] = {
				["DisplayName"] = "Doton: Dory\197\171heki",
				["Price"] = 2.5e18,
				["ChakraMultiplier"] = 2000000000000000,
				["Icon"] = "rbxassetid://79609642260369",
				["ButtonLabel"] = "DORYUHEKI",
				["Folder"] = "Doryuheki",
				["VFX"] = "DoryuhekiVFX",
				["Animations"] = { ["charge"] = "Doryuheki_Charge", ["hold"] = "Doryuheki_Hold", ["strike"] = "Doryuheki_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 44.5,
				["BlastRadius"] = 9,
				["KnockbackSpeed"] = 2,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 4,
				["KnockbackFromCaster"] = true,
				["SlamTime"] = 0.39,
				["WallLength"] = 18,
				["WallHeight"] = 11,
				["WallGap"] = 12,
				["EmptyDistance"] = 18,
				["ClusterAim"] = true,
				["ClusterCone"] = 75,
				["ClusterMargin"] = 0.85,
				["ClusterMaxLead"] = 40,
				["ProjectileSpeed"] = 90,
				["Range"] = 45,
				["ExtraFlightTime"] = 0,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Eiso"] = {
				["DisplayName"] = "Eiso",
				["Price"] = 7.5e18,
				["ChakraMultiplier"] = 5000000000000000,
				["Icon"] = "rbxassetid://97091915682931",
				["ButtonLabel"] = "EISO",
				["Folder"] = "Eiso",
				["VFX"] = "EisoVFX",
				["Animations"] = { ["charge"] = "Eiso_Charge", ["hold"] = "Eiso_Hold", ["strike"] = "Eiso_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["SoundOnce"] = 0.15,
				["Volley"] = 16,
				["Damage"] = 44.5,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 8,
				["KnockbackSpin"] = 3,
				["KnockbackFromCaster"] = true,
				["SpearSpeed"] = 320,
				["SpearWidth"] = 3,
				["SpearHold"] = 0.45,
				["ClusterAim"] = true,
				["ClusterCone"] = 35,
				["ClusterMargin"] = 0.85,
				["ClusterMaxLead"] = 40,
				["LeadTime"] = 0.3,
				["ProjectileSpeed"] = 320,
				["Range"] = 50,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Suidanha"] = {
				["DisplayName"] = "Suiton: Suidanha",
				["Price"] = 2.25e19,
				["ChakraMultiplier"] = 1.25e16,
				["Icon"] = "rbxassetid://104699680524920",
				["ButtonLabel"] = "SUIDANHA",
				["Folder"] = "Suidanha",
				["VFX"] = "SuidanhaVFX",
				["Animations"] = { ["charge"] = "Suidanha_Charge", ["hold"] = "Suidanha_Hold", ["strike"] = "Suidanha_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["SoundOnce"] = 0.15,
				["Volley"] = 16,
				["Damage"] = 45,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 10,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["SweepAngle"] = 110,
				["GrowTime"] = 0.12,
				["SweepTime"] = 0.7,
				["JetWidth"] = 2.5,
				["ClusterAim"] = true,
				["ClusterCone"] = 90,
				["ClusterMargin"] = 0.85,
				["ClusterMaxLead"] = 40,
				["LeadTime"] = 0.6,
				["ProjectileSpeed"] = 100,
				["Range"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Kajugan"] = {
				["DisplayName"] = "Doton: Kaj\197\171gan",
				["Price"] = 1e20,
				["ChakraMultiplier"] = 3e16,
				["Icon"] = "rbxassetid://109654630741388",
				["ButtonLabel"] = "KAJUGAN",
				["Folder"] = "Kajugan",
				["VFX"] = "KajuganVFX",
				["Animations"] = { ["charge"] = "Kajugan_Charge", ["hold"] = "Kajugan_Hold", ["strike"] = "Kajugan_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["Damage"] = 45,
				["BlastRadius"] = 10,
				["KnockbackSpeed"] = 0,
				["KnockbackUp"] = 0,
				["KnockbackSpin"] = 0,
				["SlowTime"] = 4,
				["SlowFactor"] = 0.35,
				["SinkHip"] = 0.4,
				["FallTime"] = 0.33,
				["EmptyDistance"] = 16,
				["ClusterAim"] = true,
				["ClusterCone"] = 75,
				["ClusterMargin"] = 0.85,
				["ClusterMaxLead"] = 40,
				["ProjectileSpeed"] = 90,
				["Range"] = 40,
				["ExtraFlightTime"] = 0,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["NejireUzu"] = {
				["DisplayName"] = "Mizu no Koky\197\171: Nejire Uzu",
				["Price"] = 3e20,
				["ChakraMultiplier"] = 1e17,
				["Icon"] = "rbxassetid://99473664917194",
				["ButtonLabel"] = "NEJIRE UZU",
				["Folder"] = "NejireUzu",
				["VFX"] = "NejireUzuVFX",
				["Animations"] = { ["charge"] = "NejireUzu_Charge", ["hold"] = "NejireUzu_Hold", ["strike"] = "NejireUzu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 1.3,
				["PullRadius"] = 16,
				["PullTime"] = 1.1,
				["PullTicks"] = 3,
				["PullTickDamage"] = 5,
				["PullSpeed"] = 45,
				["HoldRadius"] = 5.5,
				["PullSpin"] = 10,
				["Damage"] = 30,
				["BlastRadius"] = 10,
				["KnockbackSpeed"] = 40,
				["KnockbackUp"] = 18,
				["KnockbackSpin"] = 8,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["HinokamiEnbu"] = {
				["DisplayName"] = "Hinokami Kagura: Enbu",
				["Price"] = 7e20,
				["ChakraMultiplier"] = 2.5e17,
				["Icon"] = "rbxassetid://124945689792248",
				["ButtonLabel"] = "ENBU",
				["Folder"] = "HinokamiEnbu",
				["VFX"] = "HinokamiEnbuVFX",
				["Animations"] = { ["charge"] = "HinokamiEnbu_Charge", ["hold"] = "HinokamiEnbu_Hold", ["strike"] = "HinokamiEnbu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.65,
				["Damage"] = 30,
				["BlastRadius"] = 11,
				["BlastTicks"] = 3,
				["BlastTickDamage"] = 5,
				["BlastTickInterval"] = 0.2,
				["KnockbackSpeed"] = 8,
				["KnockbackUp"] = 14,
				["KnockbackSpin"] = 4,
				["KnockbackFromCaster"] = true,
				["WaveReach"] = 3,
				["HitDelay"] = 0.12,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["AimCone"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["HekirekiIssen"] = {
				["DisplayName"] = "Kaminari no Koky\197\171: Hekireki Issen",
				["Price"] = 1.6e21,
				["ChakraMultiplier"] = 6.25e17,
				["Icon"] = "rbxassetid://139223786691822",
				["ButtonLabel"] = "HEKIREKI",
				["Folder"] = "HekirekiIssen",
				["VFX"] = "HekirekiIssenVFX",
				["Animations"] = { ["charge"] = "HekirekiIssen_Charge", ["hold"] = "HekirekiIssen_Hold", ["strike"] = "HekirekiIssen_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["SoundOnce"] = 0.15,
				["Volley"] = 12,
				["HitTarget"] = true,
				["Damage"] = 45,
				["BlastRadius"] = 4,
				["KnockbackSpeed"] = 40,
				["KnockbackUp"] = 18,
				["KnockbackSpin"] = 8,
				["KnockbackFromCaster"] = true,
				["DashDistance"] = 28,
				["DashTime"] = 0.17,
				["DashWidth"] = 5,
				["ProjectileSpeed"] = 100,
				["Range"] = 32,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Rengoku"] = {
				["DisplayName"] = "Honoo no Koky\197\171: Rengoku",
				["Price"] = 4e21,
				["ChakraMultiplier"] = 1.5e18,
				["Icon"] = "rbxassetid://111437792331218",
				["ButtonLabel"] = "RENGOKU",
				["Folder"] = "Rengoku",
				["VFX"] = "RengokuVFX",
				["Animations"] = { ["charge"] = "Rengoku_Charge", ["hold"] = "Rengoku_Hold", ["strike"] = "Rengoku_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["SoundOnce"] = 0.25,
				["Volley"] = 12,
				["Damage"] = 45,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 30,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 8,
				["KnockbackFromCaster"] = true,
				["DragonRange"] = 32,
				["DragonTime"] = 0.6,
				["DragonWidth"] = 6,
				["EndRadius"] = 6,
				["ProjectileSpeed"] = 70,
				["Range"] = 40,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["KuruiZaki"] = {
				["DisplayName"] = "Kemono no Koky\197\171: Kurui Zaki",
				["Price"] = 1e22,
				["ChakraMultiplier"] = 3.75e18,
				["Icon"] = "rbxassetid://95335469537546",
				["ButtonLabel"] = "KURUI ZAKI",
				["Folder"] = "KuruiZaki",
				["VFX"] = "KuruiZakiVFX",
				["Animations"] = { ["charge"] = "KuruiZaki_Charge", ["hold"] = "KuruiZaki_Hold", ["strike"] = "KuruiZaki_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.75,
				["SoundOnce"] = 0.1,
				["Volley"] = 6,
				["Damage"] = 7.5,
				["BlastRadius"] = 11,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["WaveReach"] = 1,
				["HitEvery"] = 0.12,
				["FrenzyTime"] = 0.62,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["ChoNoMai"] = {
				["DisplayName"] = "Mushi no Koky\197\171: Ch\197\141mai",
				["Price"] = 2.5e22,
				["ChakraMultiplier"] = 1e19,
				["Icon"] = "rbxassetid://91798322197840",
				["ButtonLabel"] = "CH\197\140MAI",
				["Folder"] = "ChoNoMai",
				["VFX"] = "ChoNoMaiVFX",
				["Animations"] = { ["charge"] = "ChoNoMai_Charge", ["hold"] = "ChoNoMai_Hold", ["strike"] = "ChoNoMai_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.7,
				["SoundOnce"] = 0.05,
				["Volley"] = 8,
				["SingleTarget"] = true,
				["SoloStabs"] = 3,
				["HitTarget"] = true,
				["Damage"] = 45,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 4,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["DanceRange"] = 24,
				["HopTime"] = 0.11,
				["StabTime"] = 0.07,
				["StabGap"] = 2.6,
				["LungeDistance"] = 14,
				["ProjectileSpeed"] = 60,
				["Range"] = 26,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["ItoOri"] = {
				["DisplayName"] = "Blood Demon Art: Ito Ori",
				["Price"] = 2e23,
				["ChakraMultiplier"] = 6.25e19,
				["Icon"] = "rbxassetid://112727543333122",
				["ButtonLabel"] = "ITO ORI",
				["Folder"] = "ItoOri",
				["VFX"] = "ItoOriVFX",
				["Animations"] = { ["charge"] = "ItoOri_Charge", ["hold"] = "ItoOri_Hold", ["strike"] = "ItoOri_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 24,
				["HitTarget"] = true,
				["Damage"] = 15,
				["BlastRadius"] = 2.5,
				["KnockbackSpeed"] = 2,
				["KnockbackUp"] = 3,
				["KnockbackSpin"] = 1,
				["KnockbackFromCaster"] = true,
				["Targets"] = 8,
				["ConeDot"] = -0.1,
				["ThreadsPerTarget"] = 4,
				["ThreadSpeed"] = 180,
				["WeaveTime"] = 0.22,
				["CutTimes"] = { 0.45, 0.6, 0.75 },
				["EmptyDistance"] = 14,
				["ProjectileSpeed"] = 60,
				["Range"] = 26,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Bakketsu"] = {
				["DisplayName"] = "Kekkijutsu: Bakketsu",
				["Price"] = 6e23,
				["ChakraMultiplier"] = 1.5e20,
				["Icon"] = "rbxassetid://83396107337802",
				["ButtonLabel"] = "BAKKETSU",
				["Folder"] = "Bakketsu",
				["VFX"] = "BakketsuVFX",
				["Animations"] = { ["charge"] = "Bakketsu_Charge", ["hold"] = "Bakketsu_Hold", ["strike"] = "Bakketsu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.7,
				["Damage"] = 15,
				["BlastRadius"] = 16,
				["BlastTicks"] = 6,
				["BlastTickDamage"] = 5,
				["BlastTickInterval"] = 0.2,
				["BlastDuration"] = 1.2,
				["KnockbackSpeed"] = 3,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["SprayTime"] = 0.2,
				["IgniteTime"] = 0.35,
				["IgniteSpeed"] = 70,
				["BurnTime"] = 1.2,
				["WaveTime"] = 0.32,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Todoroki"] = {
				["DisplayName"] = "Oto no Koky\197\171: Todoroki",
				["Price"] = 7e22,
				["ChakraMultiplier"] = 2.5e19,
				["Icon"] = "rbxassetid://123710700916019",
				["ButtonLabel"] = "TODOROKI",
				["Folder"] = "Todoroki",
				["VFX"] = "TodorokiVFX",
				["Animations"] = { ["charge"] = "Todoroki_Charge", ["hold"] = "Todoroki_Hold", ["strike"] = "Todoroki_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.7,
				["Damage"] = 15,
				["BlastRadius"] = 14,
				["BlastTicks"] = 3,
				["BlastTickDamage"] = 10,
				["BlastTickInterval"] = 0.14,
				["KnockbackSpeed"] = 5,
				["KnockbackUp"] = 12,
				["KnockbackSpin"] = 4,
				["KnockbackFromCaster"] = true,
				["LeapDistance"] = 12,
				["LeapHeight"] = 6,
				["LeapTime"] = 0.35,
				["SlamReach"] = 3,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["NekoAshi"] = {
				["DisplayName"] = "Koi no Koky\197\171: Neko Ashi",
				["Price"] = 1.8e24,
				["ChakraMultiplier"] = 3.75e20,
				["Icon"] = "rbxassetid://76558403927003",
				["ButtonLabel"] = "NEKO ASHI",
				["Folder"] = "NekoAshi",
				["VFX"] = "NekoAshiVFX",
				["Animations"] = { ["charge"] = "NekoAshi_Charge", ["hold"] = "NekoAshi_Hold", ["strike"] = "NekoAshi_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.5,
				["SoundOnce"] = 0.1,
				["Volley"] = 4,
				["Damage"] = 11.25,
				["BlastRadius"] = 14,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["LeapDistance"] = 8,
				["LeapHeight"] = 7,
				["LeapTime"] = 0.6,
				["SpinTurns"] = 2,
				["LashTimes"] = { 0.12, 0.27, 0.42, 0.57 },
				["WhipLength"] = 13,
				["WhipLag"] = 0.07,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Oboro"] = {
				["DisplayName"] = "Kasumi no Koky\197\171: Oboro",
				["Price"] = 5e24,
				["ChakraMultiplier"] = 1e21,
				["Icon"] = "rbxassetid://70797384469948",
				["ButtonLabel"] = "OBORO",
				["Folder"] = "Oboro",
				["VFX"] = "OboroVFX",
				["Animations"] = { ["charge"] = "Oboro_Charge", ["hold"] = "Oboro_Hold", ["strike"] = "Oboro_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.7,
				["SoundOnce"] = 0.05,
				["Volley"] = 8,
				["SingleTarget"] = true,
				["SoloStabs"] = 3,
				["HitTarget"] = true,
				["Damage"] = 45,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 4,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["MistRadius"] = 16,
				["DanceRange"] = 24,
				["HopTime"] = 0.09,
				["StabTime"] = 0.08,
				["StabGap"] = 2.8,
				["LungeDistance"] = 14,
				["ProjectileSpeed"] = 60,
				["Range"] = 26,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Kagetsu"] = {
				["DisplayName"] = "Tsuki no Koky\197\171: Kagetsu",
				["Price"] = 1.5e25,
				["ChakraMultiplier"] = 2.5e21,
				["Icon"] = "rbxassetid://134103549815522",
				["ButtonLabel"] = "KAGETSU",
				["Folder"] = "Kagetsu",
				["VFX"] = "KagetsuVFX",
				["Animations"] = { ["charge"] = "Kagetsu_Charge", ["hold"] = "Kagetsu_Hold", ["strike"] = "Kagetsu_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.7,
				["SoundOnce"] = 0.08,
				["Volley"] = 24,
				["SingleTarget"] = true,
				["HitTarget"] = true,
				["Damage"] = 15,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 4,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["WaveTimes"] = { 0, 0.18, 0.38 },
				["WaveTilts"] = { 8, -8, 28 },
				["WaveArc"] = 110,
				["WaveTime"] = 0.45,
				["OrbRadius"] = 6,
				["OrbTime"] = 0.75,
				["OrbAhead"] = 3,
				["ProjectileSpeed"] = 60,
				["Range"] = 26,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["KoriTsuki"] = {
				["DisplayName"] = "Kekkijutsu: K\197\141ri Tsuki",
				["Price"] = 4.5e25,
				["ChakraMultiplier"] = 6.25e21,
				["Icon"] = "rbxassetid://75412761757413",
				["ButtonLabel"] = "K\197\140RI TSUKI",
				["Folder"] = "KoriTsuki",
				["VFX"] = "KoriTsukiVFX",
				["Animations"] = { ["charge"] = "KoriTsuki_Charge", ["hold"] = "KoriTsuki_Hold", ["strike"] = "KoriTsuki_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.75,
				["SoundOnce"] = 0.08,
				["Volley"] = 8,
				["SingleTarget"] = true,
				["HitTarget"] = true,
				["Damage"] = 45,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 3,
				["KnockbackUp"] = 14,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["SpikeStep"] = 2.2,
				["SpikeSpeed"] = 70,
				["SpikeWidth"] = 3.5,
				["HoldTime"] = 0.8,
				["ProjectileSpeed"] = 60,
				["Range"] = 26,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Messhiki"] = {
				["DisplayName"] = "Hakai Satsu: Messhiki",
				["Price"] = 2e26,
				["ChakraMultiplier"] = 1.5e22,
				["Icon"] = "rbxassetid://74910357419901",
				["ButtonLabel"] = "MESSHIKI",
				["Folder"] = "Messhiki",
				["VFX"] = "MesshikiVFX",
				["Animations"] = { ["charge"] = "Messhiki_Charge", ["hold"] = "Messhiki_Hold", ["strike"] = "Messhiki_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.9,
				["SoundOnce"] = 0.05,
				["Volley"] = 8,
				["Damage"] = 5.625,
				["BlastRadius"] = 7,
				["KnockbackSpeed"] = 2,
				["KnockbackUp"] = 4,
				["KnockbackSpin"] = 0,
				["KnockbackFromCaster"] = true,
				["CompassRadius"] = 11,
				["DashDistance"] = 5,
				["DashTime"] = 0.1,
				["PunchEvery"] = 0.065,
				["PunchReach"] = 5,
				["ProjectileSpeed"] = 60,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.3,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["KyozanMugen"] = {
				["DisplayName"] = "Oto no Koky\197\171: Ky\197\141zan Mugen",
				["Price"] = 3.5e26,
				["ChakraMultiplier"] = 5e22,
				["Icon"] = "rbxassetid://109230272572330",
				["ButtonLabel"] = "KYOZAN MUGEN",
				["Folder"] = "KyozanMugen",
				["VFX"] = "KyozanMugenVFX",
				["Animations"] = { ["charge"] = "KyozanMugen_Charge", ["hold"] = "KyozanMugen_Hold", ["strike"] = "KyozanMugen_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = false,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.5,
				["SoundOnce"] = 0.1,
				["Volley"] = 9,
				["Damage"] = 5,
				["BlastRadius"] = 10,
				["KnockbackSpeed"] = 3,
				["KnockbackUp"] = 4,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["WaveReach"] = 1,
				["HitEvery"] = 0.15,
				["FrenzyTime"] = 1.3,
				["SlashMin"] = 2.6,
				["SlashMax"] = 6,
				["PopEvery"] = 0.11,
				["LightRange"] = 16,
				["LightBrightness"] = 4,
				["ProjectileSpeed"] = 60,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["SoshoShinatsuKaze"] = {
				["DisplayName"] = "Kaze no Koky\197\171: S\197\141sh\197\141 Shinatsu Kaze",
				["Price"] = 8e26,
				["ChakraMultiplier"] = 1.25e23,
				["Icon"] = "rbxassetid://123599022311904",
				["ButtonLabel"] = "SHINATSU KAZE",
				["Folder"] = "SoshoShinatsuKaze",
				["VFX"] = "SoshoShinatsuKazeVFX",
				["Animations"] = {
					["charge"] = "SoshoShinatsuKaze_Charge",
					["hold"] = "SoshoShinatsuKaze_Hold",
					["strike"] = "SoshoShinatsuKaze_Strike"
				},
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.5,
				["SoundOnce"] = 0.05,
				["Volley"] = 32,
				["SingleTarget"] = true,
				["HitTarget"] = true,
				["Damage"] = 11.25,
				["BlastRadius"] = 3,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["Claws"] = 4,
				["ClawGap"] = 1.3,
				["ClawFan"] = 2,
				["ClawStart"] = 2.5,
				["ClawSpeed"] = 85,
				["ClawHalfWidth"] = 3,
				["ClawScale"] = 0.22,
				["ClawSlant"] = 68,
				["ClawBladeScale"] = 2.4,
				["RearScale"] = 0.42,
				["AimCone"] = 35,
				["GashWidth"] = 0.9,
				["GashTime"] = 0.9,
				["DustEvery"] = 3,
				["StreakTexture"] = "rbxassetid://79942790301914",
				["ProjectileSpeed"] = 85,
				["Range"] = 34,
				["ExtraFlightTime"] = 0.4,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["GakoKoseki"] = {
				["DisplayName"] = "Iwa no Koky\197\171: Gak\197\141 K\197\141seki",
				["Price"] = 1.8e27,
				["ChakraMultiplier"] = 3.125e23,
				["Icon"] = "rbxassetid://121488284651690",
				["ButtonLabel"] = "GAKO KOSEKI",
				["Folder"] = "GakoKoseki",
				["VFX"] = "GakoKosekiVFX",
				["Animations"] = { ["charge"] = "GakoKoseki_Charge", ["hold"] = "GakoKoseki_Hold", ["strike"] = "GakoKoseki_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.1,
				["Volley"] = 2,
				["Damage"] = 22.5,
				["BlastRadius"] = 9,
				["KnockbackSpeed"] = 8,
				["KnockbackUp"] = 22,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = false,
				["AimCone"] = 40,
				["FallbackReach"] = 12,
				["FlailTime"] = 0.3,
				["FlailArc"] = 7,
				["FlailCrater"] = 8,
				["AxeDelay"] = 0.3,
				["AxeTime"] = 0.28,
				["AxeArc"] = 4,
				["AxeSide"] = 3.5,
				["HaulAt"] = 0.95,
				["HaulTime"] = 0.25,
				["ProjectileSpeed"] = 60,
				["Range"] = 40,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["RyuryuMai"] = {
				["DisplayName"] = "Mizu no Koky\197\171: Ry\197\171ry\197\171 Mai",
				["Price"] = 4.5e27,
				["ChakraMultiplier"] = 7.5e23,
				["Icon"] = "rbxassetid://88262621695820",
				["ButtonLabel"] = "RYURYU MAI",
				["Folder"] = "RyuryuMai",
				["VFX"] = "RyuryuMaiVFX",
				["Animations"] = { ["charge"] = "RyuryuMai_Charge", ["hold"] = "RyuryuMai_Hold", ["strike"] = "RyuryuMai_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.1,
				["Volley"] = 6,
				["Damage"] = 7.5,
				["BlastRadius"] = 7,
				["KnockbackSpeed"] = 5,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["DanceDistance"] = 26,
				["DanceTime"] = 0.9,
				["Waves"] = 2.5,
				["WeaveWidth"] = 4,
				["AimCone"] = 35,
				["HitEvery"] = 0.15,
				["BandWidth"] = 1.9,
				["BandJoints"] = 36,
				["BandHold"] = 0.45,
				["BandFade"] = 0.4,
				["AfterimageTime"] = 0.55,
				["FinishRadius"] = 7,
				["ProjectileSpeed"] = 60,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.5,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["KyozuNoDokuga"] = {
				["DisplayName"] = "Hebi no Koky\197\171: Ky\197\141zu no Dokuga",
				["Price"] = 1.1e28,
				["ChakraMultiplier"] = 1.875e24,
				["Icon"] = "rbxassetid://136410788989958",
				["ButtonLabel"] = "KYOZU NO DOKUGA",
				["Folder"] = "KyozuNoDokuga",
				["VFX"] = "KyozuNoDokugaVFX",
				["Animations"] = { ["charge"] = "KyozuNoDokuga_Charge", ["hold"] = "KyozuNoDokuga_Hold", ["strike"] = "KyozuNoDokuga_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 12,
				["Damage"] = 11.25,
				["BlastRadius"] = 7,
				["KnockbackSpeed"] = 6,
				["KnockbackUp"] = 8,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["AimCone"] = 50,
				["SnakeSpeed"] = 70,
				["SnakeScale"] = 1.35,
				["PathHitEvery"] = 0.16,
				["SnakeSegments"] = 26,
				["SegmentSpacing"] = 0.95,
				["SnakeHeight"] = 1.1,
				["RearHeight"] = 3.2,
				["Waves"] = 2,
				["WindWidth"] = 4.5,
				["CoilTime"] = 0.45,
				["ProjectileSpeed"] = 70,
				["Range"] = 45,
				["ExtraFlightTime"] = 0.8,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Takitsubo"] = {
				["DisplayName"] = "Mizu no Koky\197\171: Takitsubo",
				["Price"] = 2.8e28,
				["ChakraMultiplier"] = 5e24,
				["Icon"] = "rbxassetid://130170994355388",
				["ButtonLabel"] = "TAKITSUBO",
				["Folder"] = "Takitsubo",
				["VFX"] = "TakitsuboVFX",
				["Animations"] = { ["charge"] = "Takitsubo_Charge", ["hold"] = "Takitsubo_Hold", ["strike"] = "Takitsubo_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.8,
				["SoundOnce"] = 0.1,
				["Volley"] = 3,
				["Damage"] = 15,
				["BlastRadius"] = 10,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = -20,
				["KnockbackSpin"] = 0,
				["KnockbackFromCaster"] = false,
				["AimCone"] = 40,
				["FallReach"] = 9,
				["FallHeight"] = 18,
				["FallWidth"] = 7,
				["FallColumns"] = 7,
				["FallTime"] = 0.16,
				["PourTime"] = 0.55,
				["TailTime"] = 0.15,
				["HitEvery"] = 0.25,
				["ProjectileSpeed"] = 60,
				["Range"] = 24,
				["ExtraFlightTime"] = 0.8,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["TobiChiKama"] = {
				["DisplayName"] = "Kekkijutsu: Tobi Chi Kama",
				["Price"] = 8e28,
				["ChakraMultiplier"] = 1.25e25,
				["Icon"] = "rbxassetid://134162913901998",
				["ButtonLabel"] = "TOBI CHI KAMA",
				["Folder"] = "TobiChiKama",
				["VFX"] = "TobiChiKamaVFX",
				["Animations"] = { ["charge"] = "TobiChiKama_Charge", ["hold"] = "TobiChiKama_Hold", ["strike"] = "TobiChiKama_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.06,
				["Volley"] = 10,
				["Damage"] = 11.25,
				["BlastRadius"] = 5,
				["KnockbackSpeed"] = 4,
				["KnockbackUp"] = 5,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["WaveTimes"] = { 0, 0.2 },
				["PerWave"] = 4,
				["PerBody"] = 4,
				["AimCone"] = 70,
				["SickleSpeed"] = 60,
				["SickleSize"] = 4.5,
				["Bow"] = 0.45,
				["ProjectileSpeed"] = 60,
				["Range"] = 35,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["DengoRaigo"] = {
				["DisplayName"] = "Kaminari no Koky\197\171: Deng\197\141 Raig\197\141",
				["Price"] = 2.25e29,
				["ChakraMultiplier"] = 3.125e25,
				["Icon"] = "rbxassetid://120176152029033",
				["ButtonLabel"] = "DENGO RAIGO",
				["Folder"] = "DengoRaigo",
				["VFX"] = "DengoRaigoVFX",
				["Animations"] = { ["charge"] = "DengoRaigo_Charge", ["hold"] = "DengoRaigo_Hold", ["strike"] = "DengoRaigo_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 12,
				["Damage"] = 15,
				["BlastRadius"] = 6,
				["KnockbackSpeed"] = 14,
				["KnockbackUp"] = 8,
				["KnockbackSpin"] = 3,
				["KnockbackFromCaster"] = true,
				["WaveTimes"] = { 0, 0.12 },
				["PerWave"] = 6,
				["PerBody"] = 3,
				["CrescentSize"] = 7,
				["CrescentSpeed"] = 70,
				["ProjectileSpeed"] = 70,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["YaeObiGiri"] = {
				["DisplayName"] = "Kekkijutsu: Yae Obi Giri",
				["Price"] = 6.75e29,
				["ChakraMultiplier"] = 7.8e25,
				["Icon"] = "rbxassetid://98905105048067",
				["ButtonLabel"] = "YAE OBI GIRI",
				["Folder"] = "YaeObiGiri",
				["VFX"] = "YaeObiGiriVFX",
				["Animations"] = { ["charge"] = "YaeObiGiri_Charge", ["hold"] = "YaeObiGiri_Hold", ["strike"] = "YaeObiGiri_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 8,
				["Damage"] = 22.5,
				["BlastRadius"] = 5,
				["KnockbackSpeed"] = 12,
				["KnockbackUp"] = 6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["PerBody"] = 2,
				["ObiWidth"] = 1.1,
				["ObiOutTime"] = 0.2,
				["ObiHold"] = 0.18,
				["ObiBackTime"] = 0.28,
				["SweepAngle"] = 25,
				["ProjectileSpeed"] = 100,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["Benihanagoromo"] = {
				["DisplayName"] = "Hana no Koky\197\171: Benihanagoromo",
				["Price"] = 2e30,
				["ChakraMultiplier"] = 1.95e26,
				["Icon"] = "rbxassetid://100757326447645",
				["ButtonLabel"] = "BENIHANAGOROMO",
				["Folder"] = "Benihanagoromo",
				["VFX"] = "BenihanagoromoVFX",
				["Animations"] = {
					["charge"] = "Benihanagoromo_Charge",
					["hold"] = "Benihanagoromo_Hold",
					["strike"] = "Benihanagoromo_Strike"
				},
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 12,
				["Damage"] = 15,
				["BlastRadius"] = 8,
				["KnockbackSpeed"] = 14,
				["KnockbackUp"] = 10,
				["KnockbackSpin"] = 3,
				["KnockbackFromCaster"] = true,
				["SecondCut"] = 0.2,
				["SecondReach"] = 4,
				["DashAt"] = 0.4,
				["DashDistance"] = 18,
				["DashTime"] = 0.12,
				["DashWidth"] = 5,
				["DashVolley"] = 10,
				["StreakHold"] = 0.3,
				["StreakFade"] = 0.35,
				["ProjectileSpeed"] = 100,
				["Range"] = 24,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["HiasobiTemari"] = {
				["DisplayName"] = "Kekkijutsu: Hiasobi Temari",
				["Price"] = 5.6e30,
				["ChakraMultiplier"] = 4.9e26,
				["Icon"] = "rbxassetid://95949143380510",
				["ButtonLabel"] = "TEMARI",
				["Folder"] = "HiasobiTemari",
				["VFX"] = "HiasobiTemariVFX",
				["Animations"] = { ["charge"] = "HiasobiTemari_Charge", ["hold"] = "HiasobiTemari_Hold", ["strike"] = "HiasobiTemari_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 3,
				["Damage"] = 15,
				["BlastRadius"] = 8,
				["KnockbackSpeed"] = 14,
				["KnockbackUp"] = 16,
				["KnockbackSpin"] = 4,
				["KnockbackFromCaster"] = true,
				["JumpHeight"] = 9,
				["JumpRise"] = 0.28,
				["FallAt"] = 0.95,
				["FallTime"] = 0.2,
				["ThrowTimes"] = { 0.3, 0.5, 0.7 },
				["BallSize"] = 2.4,
				["BallSpeed"] = 80,
				["CraterRadius"] = 6,
				["CraterLinger"] = 2.2,
				["ProjectileSpeed"] = 80,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["GekkaRinko"] = {
				["DisplayName"] = "Tsuki no Koky\197\171: Gekka Rink\197\141",
				["Price"] = 1.7e31,
				["ChakraMultiplier"] = 1.2e27,
				["Icon"] = "rbxassetid://114278911691383",
				["ButtonLabel"] = "GEKKA RINKO",
				["Folder"] = "GekkaRinko",
				["VFX"] = "GekkaRinkoVFX",
				["Animations"] = { ["charge"] = "GekkaRinko_Charge", ["hold"] = "GekkaRinko_Hold", ["strike"] = "GekkaRinko_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 9,
				["Damage"] = 15,
				["BlastRadius"] = 5,
				["KnockbackSpeed"] = 8,
				["KnockbackUp"] = -6,
				["KnockbackSpin"] = 2,
				["KnockbackFromCaster"] = true,
				["ArcCount"] = 9,
				["PerBody"] = 3,
				["ArcSize"] = 12,
				["ArcStart"] = 0.05,
				["ArcGap"] = 0.06,
				["FallTime"] = 0.24,
				["ProjectileSpeed"] = 100,
				["Range"] = 30,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["HekiraNoTen"] = {
				["DisplayName"] = "Hinokami Kagura: Hekira no Ten",
				["Price"] = 5e31,
				["ChakraMultiplier"] = 3e27,
				["Icon"] = "rbxassetid://81955612545755",
				["ButtonLabel"] = "HEKIRA NO TEN",
				["Folder"] = "HekiraNoTen",
				["VFX"] = "HekiraNoTenVFX",
				["Animations"] = { ["charge"] = "HekiraNoTen_Charge", ["hold"] = "HekiraNoTen_Hold", ["strike"] = "HekiraNoTen_Strike" },
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 3,
				["Damage"] = 15,
				["BlastRadius"] = 9,
				["KnockbackSpeed"] = 14,
				["KnockbackUp"] = 12,
				["KnockbackSpin"] = 4,
				["KnockbackFromCaster"] = true,
				["LeapHeight"] = 9,
				["LeapForward"] = 6,
				["FlipTime"] = 0.55,
				["SlamAt"] = 0.7,
				["FallTime"] = 0.12,
				["HitTimes"] = { 0.15, 0.4 },
				["RingSize"] = 16,
				["SlamReach"] = 4,
				["SlashSize"] = 14,
				["ProjectileSpeed"] = 100,
				["Range"] = 20,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			},
			["MuzanNoShokushu"] = {
				["DisplayName"] = "Kekkijutsu: Muzan no Shokushu",
				["Price"] = 2.25e32,
				["ChakraMultiplier"] = 7.5e27,
				["Icon"] = "rbxassetid://73951532555058",
				["ButtonLabel"] = "MUZAN",
				["Folder"] = "MuzanNoShokushu",
				["VFX"] = "MuzanNoShokushuVFX",
				["Animations"] = {
					["charge"] = "MuzanNoShokushu_Charge",
					["hold"] = "MuzanNoShokushu_Hold",
					["strike"] = "MuzanNoShokushu_Strike"
				},
				["Type"] = "Projectile",
				["LockMovement"] = true,
				["Charge"] = false,
				["AutoStrike"] = true,
				["Cooldown"] = 3,
				["ShieldAfterHit"] = 0.6,
				["SoundOnce"] = 0.08,
				["Volley"] = 3,
				["Damage"] = 15,
				["BlastRadius"] = 16,
				["KnockbackSpeed"] = 20,
				["KnockbackUp"] = 10,
				["KnockbackSpin"] = 6,
				["KnockbackFromCaster"] = true,
				["TendrilLength"] = 16,
				["ExtendTime"] = 0.15,
				["SweepTime"] = 0.6,
				["SweepTurns"] = 1,
				["RetractTime"] = 0.2,
				["HitTimes"] = { 0.3, 0.5, 0.7 },
				["ProjectileSpeed"] = 100,
				["Range"] = 16,
				["ExtraFlightTime"] = 0.6,
				["ChargeTime"] = 0.6,
				["MaxHold"] = 8
			}
		},
		["PetConfig"] = {
			["SourceFolder"] = "PetEggs",
			["EggModelName"] = "EggModel",
			["BaseSlots"] = 2,
			["MaxStorage"] = 50,
			["SlotPass"] = { ["Id"] = 2092844664, ["Attribute"] = "HasEquip3Pet", ["Slots"] = 3 },
			["StorageProduct"] = { ["ProductId"] = 3732751029, ["Amount"] = 100 },
			["Follow"] = {
				["Size"] = 3,
				["Distance"] = 5,
				["Spacing"] = 3.6,
				["RowGap"] = 3.8,
				["PerRow"] = 3,
				["Smooth"] = 10,
				["TurnSmooth"] = 8,
				["SnapDistance"] = 60,
				["HopHeight"] = 0.7,
				["HopSpeed"] = 11,
				["FloatHeight"] = 0.3,
				["FloatSpeed"] = 2,
				["RenderDistance"] = 250,
				["RenderDistanceMobile"] = 100
			},
			["Fuse"] = { ["Count"] = 4, ["MachineName"] = "FuseMachine", ["PromptName"] = "FusePrompt", ["MaxDistance"] = 40 },
			["Tiers"] = {
				[0] = { ["Name"] = "Normal", ["Scale"] = 1, ["Boost"] = 1, ["PercentBoost"] = 1 },
				[1] = {
					["Name"] = "Big",
					["Scale"] = 1.25,
					["Boost"] = 1.5,
					["PercentBoost"] = 1.5,
					["Top"] = Color3.fromRGB(120, 230, 255),
					["Bottom"] = Color3.fromRGB(0, 120, 255)
				},
				[2] = {
					["Name"] = "Huge",
					["Scale"] = 1.5,
					["Boost"] = 2,
					["PercentBoost"] = 2,
					["Top"] = Color3.fromRGB(255, 120, 120),
					["Bottom"] = Color3.fromRGB(215, 0, 40)
				}
			},
			["MaxTier"] = 0
		},
		["TaijutsuConfig"] = {
			["Styles"] = {
				["Common"] = {
					["Rarity"] = "Common",
					["DisplayName"] = "Swift Fist",
					["TrailColor"] = Color3.fromRGB(255, 244, 214),
					["FinisherColor"] = Color3.fromRGB(255, 150, 60),
					["Hits"] = {
						{
							["Anim"] = "LeftPunch",
							["Folder"] = "Animations",
							["HitTime"] = 0.21,
							["ChainAt"] = 0.3,
							["Speed"] = 1.1,
							["Damage"] = 6,
							["Range"] = 6,
							["Push"] = 6,
							["Lunge"] = 6,
							["Limb"] = "LeftHand",
							["Impact"] = { { "PunchSmall", 1 }, { "Specs", 0.6 } }
						},
						{
							["Anim"] = "RightPunch",
							["Folder"] = "Animations",
							["HitTime"] = 0.21,
							["ChainAt"] = 0.3,
							["Speed"] = 1.1,
							["Damage"] = 6,
							["Range"] = 6,
							["Push"] = 6,
							["Lunge"] = 6,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 0.7 }, { "Specs", 0.6 } }
						},
						{
							["Anim"] = "LeftPunch",
							["Folder"] = "Animations",
							["HitTime"] = 0.21,
							["ChainAt"] = 0.3,
							["Speed"] = 1.25,
							["Damage"] = 8,
							["Range"] = 6,
							["Push"] = 8,
							["Lunge"] = 7,
							["Limb"] = "LeftHand",
							["Impact"] = { { "PunchSmall", 1.2 }, { "Specs", 0.8 } }
						},
						{
							["Anim"] = "FrontKick",
							["Folder"] = "Taijutsu.Animations",
							["HitTime"] = 0.2,
							["ChainAt"] = 0.32,
							["Speed"] = 1,
							["Damage"] = 10,
							["Range"] = 7,
							["Push"] = 14,
							["Lunge"] = 9,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.2 }, { "PunchSmall", 0.9 }, { "Specs", 1 } }
						},
						{
							["Anim"] = "SpinKick",
							["Folder"] = "Taijutsu.Animations",
							["HitTime"] = 0.3,
							["ChainAt"] = 0.54,
							["Speed"] = 1,
							["Damage"] = 16,
							["Range"] = 8,
							["Push"] = 20,
							["Lift"] = 7,
							["Lunge"] = 6,
							["Knockdown"] = 0.45,
							["Finisher"] = true,
							["Limb"] = "LeftFoot",
							["Impact"] = { { "PunchBig", 1.4 }, { "KickHit", 1.4 }, { "Specs", 1.5 }, { "Wind", 1 } },
							["Ground"] = { { "Crack", 1 }, { "Dust", 1 } }
						}
					}
				},
				["Uncommon"] = {
					["Rarity"] = "Uncommon",
					["DisplayName"] = "Cyclone Kick",
					["TrailColor"] = Color3.fromRGB(109, 255, 138),
					["FinisherColor"] = Color3.fromRGB(80, 230, 110),
					["Hits"] = {
						{
							["Anim"] = "PalmThrust",
							["Folder"] = "Taijutsu.Animations.Uncommon",
							["HitTime"] = 0.14,
							["ChainAt"] = 0.22,
							["Damage"] = 7,
							["Range"] = 6,
							["Push"] = 7,
							["Lunge"] = 7,
							["Limb"] = "LeftHand",
							["Impact"] = { { "PunchSmall", 1.1 }, { "Specs", 0.7 } }
						},
						{
							["Anim"] = "ReversePalm",
							["Folder"] = "Taijutsu.Animations.Uncommon",
							["HitTime"] = 0.15,
							["ChainAt"] = 0.24,
							["Damage"] = 7,
							["Range"] = 6,
							["Push"] = 7,
							["Lunge"] = 7,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 0.8 }, { "Specs", 0.7 } }
						},
						{
							["Anim"] = "TwinPalms",
							["Folder"] = "Taijutsu.Animations.Uncommon",
							["HitTime"] = 0.24,
							["ChainAt"] = 0.34,
							["Damage"] = 9,
							["Range"] = 6.5,
							["Push"] = 14,
							["Lunge"] = 8,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.1 }, { "Specs", 0.9 }, { "Wind", 0.6 } }
						},
						{
							["Anim"] = "CrescentKick",
							["Folder"] = "Taijutsu.Animations.Uncommon",
							["HitTime"] = 0.26,
							["ChainAt"] = 0.38,
							["Damage"] = 12,
							["Range"] = 7,
							["Push"] = 12,
							["Lunge"] = 7,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.2 }, { "Specs", 1 } }
						},
						{
							["Anim"] = "DoubleKick",
							["Folder"] = "Taijutsu.Animations.Uncommon",
							["HitTime"] = 0.37,
							["ChainAt"] = 0.58,
							["Damage"] = 20,
							["Range"] = 8.5,
							["Push"] = 22,
							["Lift"] = 7,
							["Lunge"] = 8,
							["Knockdown"] = 0.45,
							["Finisher"] = true,
							["Limb"] = "LeftFoot",
							["Impact"] = { { "PunchBig", 1.5 }, { "KickHit", 1.4 }, { "Specs", 1.6 }, { "Wind", 1.1 } },
							["Ground"] = { { "Dust", 1.1 } }
						}
					}
				},
				["Rare"] = {
					["Rarity"] = "Rare",
					["DisplayName"] = "Earthquake Fist",
					["TrailColor"] = Color3.fromRGB(90, 180, 255),
					["FinisherColor"] = Color3.fromRGB(70, 150, 255),
					["ImpactTint"] = Color3.fromRGB(110, 200, 255),
					["Hits"] = {
						{
							["Anim"] = "TwinJab",
							["Folder"] = "Taijutsu.Animations.Rare",
							["HitTime"] = 0.24,
							["ChainAt"] = 0.32,
							["Damage"] = 9,
							["Range"] = 6.5,
							["Push"] = 8,
							["Lunge"] = 8,
							["Limb"] = "LeftHand",
							["Impact"] = { { "PunchSmall", 1.2 }, { "Specs", 1 } }
						},
						{
							["Anim"] = "ShoulderRam",
							["Folder"] = "Taijutsu.Animations.Rare",
							["HitTime"] = 0.22,
							["ChainAt"] = 0.33,
							["Damage"] = 9,
							["Range"] = 6.5,
							["Push"] = 22,
							["Lunge"] = 16,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.2 }, { "Specs", 1 }, { "Wind", 0.8 } }
						},
						{
							["Anim"] = "SpinHookKick",
							["Folder"] = "Taijutsu.Animations.Rare",
							["HitTime"] = 0.34,
							["ChainAt"] = 0.48,
							["Damage"] = 11,
							["Range"] = 7.5,
							["Push"] = 14,
							["Lunge"] = 7,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.4 }, { "Specs", 1.2 }, { "Wind", 0.8 } }
						},
						{
							["Anim"] = "HammerFists",
							["Folder"] = "Taijutsu.Animations.Rare",
							["HitTime"] = 0.29,
							["ChainAt"] = 0.42,
							["Damage"] = 14,
							["Range"] = 7,
							["Push"] = 10,
							["Lunge"] = 8,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.5 }, { "Specs", 1.3 } },
							["Ground"] = { { "Dust", 1 } }
						},
						{
							["Anim"] = "ThunderDropkick",
							["Folder"] = "Taijutsu.Animations.Rare",
							["HitTime"] = 0.42,
							["ChainAt"] = 0.66,
							["Damage"] = 24,
							["Range"] = 9,
							["Push"] = 24,
							["Lift"] = 8,
							["Lunge"] = 12,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Limb"] = "RightFoot",
							["Impact"] = { { "PunchBig", 1.8 }, { "KickHit", 1.6 }, { "Specs", 2 }, { "Wind", 1.3 } },
							["Ground"] = { { "Crack", 1.1 }, { "Dust", 1.3 } }
						}
					}
				},
				["Epic"] = {
					["Rarity"] = "Epic",
					["DisplayName"] = "Tiger Fang",
					["TrailColor"] = Color3.fromRGB(192, 122, 255),
					["FinisherColor"] = Color3.fromRGB(170, 90, 255),
					["ImpactTint"] = Color3.fromRGB(200, 140, 255),
					["Afterimage"] = Color3.fromRGB(170, 100, 255),
					["Hits"] = {
						{
							["Anim"] = "ChainKicks",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.27,
							["ChainAt"] = 0.38,
							["Speed"] = 1.35,
							["Damage"] = 10,
							["Range"] = 7,
							["Push"] = 9,
							["Lunge"] = 9,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.3 }, { "Specs", 1.1 } }
						},
						{
							["Anim"] = "CorkscrewUppercut",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.27,
							["ChainAt"] = 0.46,
							["Speed"] = 1.35,
							["Damage"] = 11,
							["Range"] = 7,
							["Push"] = 8,
							["Lift"] = 24,
							["Lunge"] = 8,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.4 }, { "Specs", 1.3 }, { "Wind", 0.9 } }
						},
						{
							["Anim"] = "ScissorKick",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.34,
							["ChainAt"] = 0.52,
							["Speed"] = 1.35,
							["Damage"] = 13,
							["Range"] = 8,
							["Push"] = 16,
							["Lunge"] = 10,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.6 }, { "PunchBig", 1.1 }, { "Specs", 1.4 } }
						},
						{
							["Anim"] = "TripleAirKick",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.44,
							["ChainAt"] = 0.6,
							["Speed"] = 1.35,
							["Damage"] = 17,
							["Range"] = 8.5,
							["Push"] = 20,
							["Lunge"] = 10,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.7 }, { "PunchBig", 1.3 }, { "Specs", 1.5 }, { "Wind", 1 } }
						},
						{
							["Anim"] = "DrillDive",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.58,
							["ChainAt"] = 0.8,
							["Speed"] = 1.35,
							["Damage"] = 30,
							["Range"] = 9.5,
							["Push"] = 26,
							["Lift"] = 8,
							["Lunge"] = 12,
							["Knockdown"] = 0.5,
							["Finisher"] = true,
							["Limb"] = "RightFoot",
							["Impact"] = { { "PunchBig", 2.2 }, { "KickHit", 2 }, { "Specs", 2.2 }, { "Wind", 1.6 } },
							["Ground"] = { { "Crack", 1.7 }, { "Dust", 1.7 } }
						}
					}
				},
				["Legendary"] = {
					["Rarity"] = "Legendary",
					["DisplayName"] = "Blazing Phoenix",
					["TrailColor"] = Color3.fromRGB(255, 207, 58),
					["ImpactTint"] = Color3.fromRGB(255, 214, 90),
					["FinisherColor"] = Color3.fromRGB(255, 180, 40),
					["Hits"] = {
						{
							["Anim"] = "DashPalm",
							["Folder"] = "Taijutsu.Animations.Legendary",
							["HitTime"] = 0.17,
							["ChainAt"] = 0.28,
							["Damage"] = 12,
							["Range"] = 7.5,
							["Push"] = 18,
							["Lunge"] = 18,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.3 }, { "Specs", 1.2 }, { "Wind", 0.8 } }
						},
						{
							["Anim"] = "RisingKick",
							["Folder"] = "Taijutsu.Animations.Legendary",
							["HitTime"] = 0.18,
							["ChainAt"] = 0.34,
							["Damage"] = 13,
							["Range"] = 7,
							["Push"] = 8,
							["Lift"] = 30,
							["Lunge"] = 8,
							["Limb"] = "LeftFoot",
							["Impact"] = { { "KickHit", 1.5 }, { "PunchSmall", 1.2 }, { "Specs", 1.3 } }
						},
						{
							["Anim"] = "AerialSpin",
							["Folder"] = "Taijutsu.Animations.Legendary",
							["HitTime"] = 0.38,
							["ChainAt"] = 0.56,
							["Damage"] = 16,
							["Range"] = 9,
							["Push"] = 24,
							["Lunge"] = 10,
							["Limb"] = "LeftFoot",
							["Impact"] = { { "KickHit", 1.8 }, { "PunchBig", 1.4 }, { "Specs", 1.5 }, { "Wind", 1.1 } }
						},
						{
							["Anim"] = "Hurricane",
							["Folder"] = "Taijutsu.Animations.Legendary",
							["HitTime"] = 0.3,
							["ChainAt"] = 0.48,
							["Damage"] = 20,
							["Range"] = 9.5,
							["Push"] = 18,
							["Lunge"] = 4,
							["Arc"] = -1,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.6 }, { "Specs", 1.5 }, { "Wind", 1.3 } },
							["Ground"] = { { "Dust", 1.6 } }
						},
						{
							["Anim"] = "HeavenDrop",
							["Folder"] = "Taijutsu.Animations.Legendary",
							["HitTime"] = 0.55,
							["ChainAt"] = 0.78,
							["Damage"] = 40,
							["Range"] = 11,
							["Push"] = 28,
							["Lift"] = 9,
							["Lunge"] = 8,
							["Knockdown"] = 0.55,
							["Finisher"] = true,
							["Limb"] = "RightFoot",
							["Impact"] = { { "PunchBig", 2.6 }, { "KickHit", 2.2 }, { "Specs", 2.4 }, { "Wind", 1.8 } },
							["Ground"] = { { "Crack", 2 }, { "Dust", 2 } }
						}
					}
				},
				["EightGates"] = {
					["Rarity"] = "Exclusive",
					["DisplayName"] = "Eight Gates",
					["TrailColor"] = Color3.fromRGB(255, 80, 60),
					["FinisherColor"] = Color3.fromRGB(255, 60, 40),
					["ImpactTint"] = Color3.fromRGB(255, 110, 90),
					["Afterimage"] = Color3.fromRGB(255, 60, 50),
					["Steam"] = Color3.fromRGB(255, 120, 110),
					["ShowAura"] = true,
					["Hits"] = {
						{
							["Anim"] = "DashPalm",
							["Folder"] = "Taijutsu.Animations.Legendary",
							["HitTime"] = 0.17,
							["ChainAt"] = 0.27,
							["Speed"] = 1.54,
							["Damage"] = 14,
							["Range"] = 7.5,
							["Push"] = 18,
							["Lunge"] = 18,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.4 }, { "Specs", 1.3 }, { "Wind", 0.9 } }
						},
						{
							["Anim"] = "ChainKicks",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.27,
							["ChainAt"] = 0.38,
							["Speed"] = 1.96,
							["Damage"] = 14,
							["Range"] = 7.5,
							["Push"] = 10,
							["Lunge"] = 9,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.4 }, { "Specs", 1.2 } }
						},
						{
							["Anim"] = "CorkscrewUppercut",
							["Folder"] = "Taijutsu.Animations.Epic",
							["HitTime"] = 0.27,
							["ChainAt"] = 0.46,
							["Speed"] = 1.96,
							["Damage"] = 16,
							["Range"] = 7.5,
							["Push"] = 8,
							["Lift"] = 26,
							["Lunge"] = 8,
							["Limb"] = "RightHand",
							["Impact"] = { { "PunchBig", 1.6 }, { "Specs", 1.4 }, { "Wind", 1 } }
						},
						{
							["Anim"] = "KonohaSenpu",
							["Folder"] = "Taijutsu.Animations.Skills",
							["HitTime"] = 0.55,
							["ChainAt"] = 0.7,
							["Speed"] = 1.82,
							["Damage"] = 22,
							["Range"] = 10,
							["Push"] = 22,
							["Lunge"] = 4,
							["Arc"] = -1,
							["Limb"] = "RightFoot",
							["Impact"] = { { "KickHit", 1.8 }, { "Specs", 1.6 }, { "Wind", 1.4 } },
							["Ground"] = { { "Dust", 1.6 } }
						},
						{
							["Anim"] = "DynamicEntry",
							["Folder"] = "Taijutsu.Animations.Skills",
							["HitTime"] = 0.45,
							["ChainAt"] = 0.72,
							["Speed"] = 1.47,
							["Damage"] = 48,
							["Range"] = 11.5,
							["Push"] = 32,
							["Lift"] = 10,
							["Lunge"] = 16,
							["Knockdown"] = 0.6,
							["Finisher"] = true,
							["Limb"] = "RightFoot",
							["Impact"] = { { "PunchBig", 2.8 }, { "KickHit", 2.4 }, { "Specs", 2.6 }, { "Wind", 2 } },
							["Ground"] = { { "Crack", 2.1 }, { "Dust", 2.2 } }
						}
					}
				}
			},
			["AttackDamage"] = { ["Common"] = 1, ["Uncommon"] = 1.25, ["Rare"] = 1.5, ["Epic"] = 2, ["Legendary"] = 3, ["EightGates"] = 5 },
			["Exclusive"] = { ["EightGates"] = { ["GamepassId"] = 2098566783, ["TestUserIds"] = { 214309683, 5329270160 } } },
			["ExclusiveOrder"] = { "EightGates" },
			["Skills"] = {
				["Common"] = {
					["Name"] = "Rapid Punch",
					["Description"] = "A blur of fists: a barrage of punches in front of you, ending with one heavy blow.",
					["Icon"] = "rbxassetid://116946893655639",
					["Anim"] = "RapidPunch",
					["Folder"] = "Taijutsu.Animations.Skills",
					["Cooldown"] = 10,
					["Radius"] = 14,
					["Offset"] = 6,
					["Ring"] = Color3.fromRGB(235, 225, 255),
					["Barrage"] = {
						["From"] = 0.26,
						["To"] = 2,
						["FistRate"] = 30,
						["Color"] = Color3.fromRGB(255, 255, 255),
						["Edge"] = Color3.fromRGB(200, 150, 255),
						["Whooshes"] = {},
						["WhooshEvery"] = 0.116,
						["WindUp"] = 2.12
					},
					["Ticks"] = {}
				},
				["Uncommon"] = {
					["Name"] = "Leaf Whirlwind",
					["Description"] = "Spin into a green whirlwind: spinning kicks hit everyone around you, the last throws them back.",
					["Icon"] = "rbxassetid://131444511245055",
					["Anim"] = "LeafWhirlwind",
					["Folder"] = "Taijutsu.Animations.Skills",
					["Cooldown"] = 9,
					["Radius"] = 10,
					["Offset"] = 0,
					["Ring"] = Color3.fromRGB(150, 235, 160),
					["Tornado"] = { ["From"] = 0.26, ["To"] = 1.4, ["Scale"] = 0.45 },
					["Ticks"] = {
						{
							["Time"] = 0.48,
							["Damage"] = 8,
							["Push"] = 14,
							["Lift"] = 4,
							["NoRing"] = true,
							["Special"] = "WindRing",
							["FX"] = { { "Leaves", 0.8 } },
							["Shake"] = 0.4
						},
						{
							["Time"] = 0.68,
							["Damage"] = 8,
							["Push"] = 14,
							["Lift"] = 4,
							["NoRing"] = true,
							["Special"] = "WindRing",
							["FX"] = { { "Leaves", 0.9 } },
							["Shake"] = 0.45
						},
						{
							["Time"] = 0.88,
							["Damage"] = 8,
							["Push"] = 14,
							["Lift"] = 4,
							["NoRing"] = true,
							["Special"] = "WindRing",
							["FX"] = { { "Leaves", 1 } },
							["Shake"] = 0.5
						},
						{
							["Time"] = 1.08,
							["Damage"] = 8,
							["Push"] = 14,
							["Lift"] = 4,
							["NoRing"] = true,
							["Special"] = "WindRing",
							["FX"] = { { "Leaves", 1.1 } },
							["Shake"] = 0.55
						},
						{
							["Time"] = 1.32,
							["Damage"] = 21,
							["Push"] = 50,
							["Lift"] = 20,
							["Knockdown"] = 0.9,
							["NoRing"] = true,
							["Special"] = "WindRingBig",
							["FX"] = { { "KickHit", 1.6 }, { "Leaves", 1.4 } },
							["Ground"] = { { "Dust", 1.8 } },
							["Shake"] = 1.3
						}
					}
				},
				["Rare"] = {
					["Name"] = "Ground Smash",
					["Description"] = "Two fists to the ground, then a huge slam that cracks the earth around you.",
					["Icon"] = "rbxassetid://132237447941431",
					["Anim"] = "GroundSmashTriple",
					["Folder"] = "Taijutsu.Animations.Skills",
					["Cooldown"] = 8,
					["Radius"] = 14,
					["Offset"] = 1,
					["Ring"] = Color3.fromRGB(90, 200, 255),
					["GroundSmash"] = { ["Stance"] = 0.18, ["Charge"] = 1.12, ["Strike"] = 1.39 },
					["Sounds"] = { ["Small"] = {} },
					["NoChargeGlow"] = true,
					["NoGenericBig"] = true,
					["Ticks"] = {
						{
							["Time"] = 0.4,
							["Damage"] = 8,
							["Push"] = 6,
							["Lift"] = 4,
							["Radius"] = 6,
							["Offset"] = 1.6,
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "GSSmall",
							["Hand"] = "RightHand",
							["Size"] = 1,
							["Shake"] = 0.35
						},
						{
							["Time"] = 0.75,
							["Damage"] = 12,
							["Push"] = 9,
							["Lift"] = 6,
							["Radius"] = 7.5,
							["Offset"] = 1.6,
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "GSSmall",
							["Hand"] = "LeftHand",
							["Size"] = 1.45,
							["Shake"] = 0.6
						},
						{
							["Time"] = 1.45,
							["Damage"] = 55,
							["Push"] = 62,
							["Lift"] = 26,
							["Knockdown"] = 1,
							["Radius"] = 14,
							["Offset"] = 1,
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "GSBig",
							["Hand"] = "RightHand",
							["Shake"] = 2.2,
							["HitStop"] = 0.09
						}
					}
				},
				["Epic"] = {
					["Name"] = "Daytime Tiger",
					["Description"] = "Gather chakra in your palms and release a roaring tiger of air through everything in a line.",
					["Icon"] = "rbxassetid://133171051362900",
					["Anim"] = "DaytimeTiger",
					["Folder"] = "Taijutsu.Animations.Skills",
					["Cooldown"] = 6,
					["Radius"] = 11,
					["Offset"] = 0,
					["Ring"] = Color3.fromRGB(200, 230, 255),
					["DaytimeTiger"] = {
						["Stance"] = 0.22,
						["Charge"] = 0.48,
						["Launch"] = 0.78,
						["ChargeSpeed"] = 2.4,
						["Travel"] = 0.44,
						["Distance"] = 30,
						["Scale"] = 1.8,
						["BlastRadius"] = 11
					},
					["Sounds"] = {},
					["LockAim"] = true,
					["NoChargeGlow"] = true,
					["NoGenericBig"] = true,
					["Ticks"] = {
						{
							["Time"] = 0.79,
							["Damage"] = 45,
							["Push"] = 38,
							["Lift"] = 12,
							["Line"] = { -1, 10, 5.5 },
							["Once"] = "path",
							["NoRing"] = true,
							["Quiet"] = true,
							["Shake"] = 0.9
						},
						{
							["Time"] = 0.93,
							["Damage"] = 45,
							["Push"] = 38,
							["Lift"] = 12,
							["Line"] = { 9, 20, 6 },
							["Once"] = "path",
							["NoRing"] = true,
							["Quiet"] = true,
							["Shake"] = 0
						},
						{
							["Time"] = 1.08,
							["Damage"] = 45,
							["Push"] = 38,
							["Lift"] = 12,
							["Line"] = { 19, 28, 6.5 },
							["Once"] = "path",
							["NoRing"] = true,
							["Quiet"] = true,
							["Shake"] = 0
						},
						{
							["Time"] = 1.22,
							["Damage"] = 60,
							["Push"] = 75,
							["Lift"] = 30,
							["Knockdown"] = 1.1,
							["Radius"] = 11,
							["Offset"] = 30,
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "DTBlast",
							["PushFromUser"] = true,
							["Shake"] = 1.8
						}
					}
				},
				["Legendary"] = {
					["Name"] = "Morning Peacock",
					["Description"] = "A storm of blazing punches that sets the air in front of you on fire.",
					["Icon"] = "rbxassetid://76192011955426",
					["Anim"] = "MorningPeacock",
					["Folder"] = "Taijutsu.Animations.Skills",
					["Cooldown"] = 6,
					["Radius"] = 16,
					["Offset"] = 8,
					["Ring"] = Color3.fromRGB(255, 120, 40),
					["BigFireball"] = { ["Time"] = 1.58, ["Travel"] = 0.26, ["Distance"] = 12, ["Size"] = 2.4, ["Heavy"] = true },
					["Sounds"] = {},
					["Ticks"] = {}
				},
				["EightGates"] = {
					["Name"] = "Evening Elephant",
					["Description"] = "Open the Seventh Gate: five punches so fast they fire giant cannons of air through everything in front of you.",
					["Icon"] = "rbxassetid://133975756510009",
					["Anim"] = "EveningElephant",
					["Folder"] = "Taijutsu.Animations.Skills",
					["FallbackAnim"] = "Hirudora",
					["Cooldown"] = 8,
					["Radius"] = 12,
					["Offset"] = 0,
					["Ring"] = Color3.fromRGB(255, 90, 70),
					["Start"] = { ["Special"] = "Gates", ["Duration"] = 1.9, ["Color"] = Color3.fromRGB(255, 70, 55) },
					["LockAim"] = true,
					["Blink"] = { ["Range"] = 60, ["Distance"] = 16, ["Angles"] = { 0, 180, 90, 270, 0 } },
					["Ticks"] = {
						{
							["Time"] = 0.45,
							["Damage"] = 20,
							["Push"] = 30,
							["Lift"] = 6,
							["Line"] = { -1, 46, 5.5 },
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "ElephantPunch",
							["Shake"] = 1.3
						},
						{
							["Time"] = 0.62,
							["Damage"] = 20,
							["Push"] = 30,
							["Lift"] = 6,
							["Line"] = { -1, 46, 5.5 },
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "ElephantPunch",
							["Shake"] = 1.3
						},
						{
							["Time"] = 0.77,
							["Damage"] = 20,
							["Push"] = 30,
							["Lift"] = 6,
							["Line"] = { -1, 46, 5.5 },
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "ElephantPunch",
							["Shake"] = 1.3
						},
						{
							["Time"] = 0.93,
							["Damage"] = 20,
							["Push"] = 30,
							["Lift"] = 6,
							["Line"] = { -1, 46, 5.5 },
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "ElephantPunch",
							["Shake"] = 1.3
						},
						{
							["Time"] = 1.3,
							["Damage"] = 95,
							["Push"] = 90,
							["Lift"] = 26,
							["Knockdown"] = 1.2,
							["Line"] = { -1, 56, 8.5 },
							["NoRing"] = true,
							["Quiet"] = true,
							["Special"] = "ElephantBig",
							["Shake"] = 3.6
						}
					}
				}
			},
			["SkillKey"] = Enum.KeyCode.R,
			["SkillGamepadKey"] = Enum.KeyCode.ButtonY,
			["AttackGamepadKey"] = Enum.KeyCode.ButtonR2,
			["StyleOrder"] = { "Common", "Uncommon", "Rare", "Epic", "Legendary" },
			["DefaultStyle"] = "Common",
			["ShowAuras"] = false,
			["HitStop"] = 0.05,
			["FinisherHitStop"] = 0.1,
			["FlashTime"] = 0.12,
			["Blend"] = 0.12,
			["ComboWindow"] = 0.55,
			["FinisherRest"] = 0.45,
			["HitArc"] = 0.25,
			["HitRangeBonus"] = 4,
			["AutoAttack"] = true,
			["AutoAttackRange"] = 11,
			["Roll"] = {
				["Place"] = "TaijutsuDojoInside",
				["FreeRollEvery"] = 300,
				["MaxFreeRolls"] = 10,
				["StartFreeRolls"] = 1,
				["LuckyProductId"] = 3729937358,
				["BuySpins"] = {
					{ ["Name"] = "5x Normal Roll", ["Kind"] = "Normal", ["Amount"] = 5, ["ProductId"] = 3729937421 },
					{ ["Name"] = "5x Lucky Roll", ["Kind"] = "Lucky", ["Amount"] = 5, ["ProductId"] = 3729936618 },
					{ ["Name"] = "10x Lucky Roll", ["Kind"] = "Lucky", ["Amount"] = 10, ["ProductId"] = 3729937394 }
				},
				["InfiniteRollUserIds"] = {},
				["KeepBest"] = false,
				["SpinTime"] = 1.6,
				["Odds"] = {
					["Normal"] = { ["Common"] = 64, ["Uncommon"] = 23, ["Rare"] = 10, ["Epic"] = 2.5, ["Legendary"] = 0.5 },
					["Lucky"] = { ["Common"] = 0, ["Uncommon"] = 64, ["Rare"] = 25, ["Epic"] = 8.5, ["Legendary"] = 2.5 }
				},
				["RarityGradients"] = {
					["Common"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(152, 152, 156)), ColorSequenceKeypoint.new(0.483, Color3.fromRGB(231, 231, 234)), ColorSequenceKeypoint.new(1, Color3.fromRGB(145, 145, 149))}),
					["Uncommon"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 255, 0)), ColorSequenceKeypoint.new(0.483, Color3.fromRGB(174, 249, 198)), ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 255, 0))}),
					["Rare"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(2, 145, 255)), ColorSequenceKeypoint.new(0.483, Color3.fromRGB(168, 211, 249)), ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 167, 255))}),
					["Epic"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(164, 8, 255)), ColorSequenceKeypoint.new(0.483, Color3.fromRGB(197, 154, 249)), ColorSequenceKeypoint.new(1, Color3.fromRGB(161, 11, 255))}),
					["Legendary"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 218, 7)), ColorSequenceKeypoint.new(0.483, Color3.fromRGB(249, 236, 170)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 217, 0))}),
					["Exclusive"] = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 40, 40)), ColorSequenceKeypoint.new(0.483, Color3.fromRGB(255, 170, 160)), ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 20, 30))})
				},
				["RarityColors"] = {
					["Common"] = Color3.fromRGB(175, 175, 180),
					["Uncommon"] = Color3.fromRGB(80, 230, 100),
					["Rare"] = Color3.fromRGB(60, 145, 255),
					["Epic"] = Color3.fromRGB(170, 80, 255),
					["Legendary"] = Color3.fromRGB(255, 212, 40),
					["Exclusive"] = Color3.fromRGB(255, 60, 55)
				}
			},
			["Dash"] = {
				["Distance"] = 24,
				["Time"] = 0.22,
				["Cooldown"] = 1.1,
				["Key"] = Enum.KeyCode.LeftShift,
				["GamepadKey"] = Enum.KeyCode.ButtonB,
				["Afterimages"] = 5,
				["AfterimageColor"] = Color3.fromRGB(70, 90, 140)
			},
			["AutoFaceRange"] = 12,
			["SkillFaceRange"] = 45,
			["StagesOnly"] = false,
			["Sounds"] = { ["Hit"] = {} },
			["HitColor"] = Color3.fromRGB(255, 236, 170),
			["FinisherColor"] = Color3.fromRGB(255, 150, 60)
		},
		["MorphConfig"] = {
			["DefaultDuration"] = 300,
			["MaxDuration"] = 21600,
			["Topic"] = "AnimeJutsuMorph",
			["PoofSound"] = "rbxassetid://128355574885118",
			["PoofVolume"] = 3,
			["Order"] = { "Naruto", "Sasuke", "Madara", "Itachi", "Pain", "RikudoNaruto", "Jiraiya", "Rengoku", "Tanjiro", "Zenitsu" },
			["Folders"] = { ["Rengoku"] = "Demon Slayer", ["Tanjiro"] = "Demon Slayer", ["Zenitsu"] = "Demon Slayer" },
			["Names"] = {
				["Naruto"] = "Naruto",
				["Sasuke"] = "Sasuke",
				["Madara"] = "Madara",
				["Itachi"] = "Itachi",
				["Pain"] = "Pain",
				["RikudoNaruto"] = "Rikudo Naruto",
				["Jiraiya"] = "Jiraiya",
				["Rengoku"] = "Rengoku",
				["Tanjiro"] = "Tanjiro",
				["Zenitsu"] = "Zenitsu"
			}
		},
		["WeatherConfig"] = {
			["DefaultDuration"] = 300,
			["MaxDuration"] = 21600,
			["Topic"] = "AnimeJutsuWeather",
			["KeepLighting"] = true,
			["Order"] = {
				"ChakraOverload",
				"MeteorStorm",
				"KyuubiRage",
				"BloodMoon",
				"SageMode",
				"Amegakure",
				"KonohaFestival",
				"SixPaths"
			},
			["Weathers"] = {
				["ChakraOverload"] = {
					["DisplayName"] = "CHAKRA OVERLOAD",
					["Icon"] = "rbxassetid://117410269574069",
					["Centerpiece"] = {
						["Height"] = 430,
						["Distance"] = 850,
						["Core"] = { ["Size"] = 230, ["Color"] = Color3.fromRGB(80, 220, 255), ["Material"] = "Neon" },
						["Shell"] = { ["Scale"] = 1.35, ["Color"] = Color3.fromRGB(0, 140, 255), ["Transparency"] = 0.1, ["Pulse"] = 0.4 },
						["Rings"] = {
							{
								["Radius"] = 330,
								["Thickness"] = 18,
								["Segments"] = 48,
								["Color"] = Color3.fromRGB(90, 220, 255),
								["TiltX"] = 70,
								["TiltZ"] = 15,
								["Spin"] = 0.9
							},
							{
								["Radius"] = 400,
								["Thickness"] = 12,
								["Segments"] = 56,
								["Color"] = Color3.fromRGB(200, 250, 255),
								["TiltX"] = 60,
								["TiltZ"] = -30,
								["Spin"] = -0.6
							}
						},
						["Glow"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(120, 240, 255),
							["Color2"] = Color3.fromRGB(255, 255, 255),
							["Rate"] = 60,
							["Size"] = 40,
							["Speed"] = 40,
							["Lifetime"] = 2
						}
					},
					["Surround"] = {
						["Drift"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(120, 240, 255),
							["Color2"] = Color3.fromRGB(255, 255, 255),
							["Rate"] = 55,
							["Size"] = 1.2,
							["Speed"] = 4,
							["Lifetime"] = 5
						},
						["Inflow"] = {
							["Colors"] = { Color3.fromRGB(90, 220, 255), Color3.fromRGB(150, 240, 255), Color3.fromRGB(60, 170, 255) },
							["Min"] = 0.18,
							["Max"] = 0.35,
							["RadiusMin"] = 25,
							["RadiusMax"] = 55,
							["HeightMax"] = 28,
							["SkyChance"] = 0.35,
							["Size"] = 0.9,
							["Width"] = 0.9,
							["TrailLife"] = 0.6,
							["SkyTrailLife"] = 1.1,
							["AbsorbSparks"] = 8,
							["CameraClear"] = 12,
							["AbsorbSound"] = {
								["Id"] = "rbxassetid://9125646918",
								["Volume"] = 1.6,
								["Cooldown"] = 0.45,
								["PitchMin"] = 1,
								["PitchMax"] = 1.3
							}
						},
						["Rocks"] = {
							["Min"] = 1.2,
							["Max"] = 2.4,
							["Glow"] = { ["Texture"] = "Sparkle", ["Color"] = Color3.fromRGB(100, 230, 255) }
						}
					},
					["Emoji"] = "\226\154\161",
					["Color"] = Color3.fromRGB(0, 230, 255),
					["Boosts"] = { ["Chakra"] = 5, ["Speed"] = 2, ["InfiniteHP"] = true },
					["PlayerGiant"] = { ["Side"] = 360, ["Height"] = 260, ["Distance"] = 420, ["Scale"] = 40, ["Tempo"] = 4.2, ["Bounce"] = 14 },
					["Lighting"] = {
						["ClockTime"] = 22,
						["Brightness"] = 2,
						["Ambient"] = Color3.fromRGB(120, 80, 200),
						["OutdoorAmbient"] = Color3.fromRGB(140, 100, 255),
						["FogColor"] = Color3.fromRGB(40, 0, 80),
						["FogEnd"] = 3500
					},
					["Atmosphere"] = {
						["Density"] = 0.15,
						["Offset"] = 0.1,
						["Color"] = Color3.fromRGB(150, 80, 255),
						["Decay"] = Color3.fromRGB(0, 200, 255),
						["Glare"] = 1,
						["Haze"] = 1
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
						["Color"] = Color3.fromRGB(150, 235, 255),
						["Rate"] = 50,
						["Speed"] = 5,
						["Lifetime"] = 3,
						["Size"] = 0.5,
						["LightEmission"] = 1,
						["Acceleration"] = Vector3.new(0, 3, 0)
					},
					["Music"] = { ["Id"] = "rbxassetid://131296842831978", ["Volume"] = 0.55 }
				},
				["MeteorStorm"] = {
					["DisplayName"] = "METEOR STORM",
					["Icon"] = "rbxassetid://98567768717723",
					["Meteor"] = {
						["Place"] = "Sky",
						["Height"] = 520,
						["Distance"] = 420,
						["Side"] = 0,
						["Size"] = 480,
						["Lumps"] = 11,
						["LumpMin"] = 0.4,
						["LumpMax"] = 0.55,
						["FirePoints"] = 12,
						["FireOut"] = 0.42,
						["FireScale"] = 1,
						["FireRate"] = 0.35,
						["Entry"] = {
							["Tilt"] = 12,
							["ShieldScale"] = 1,
							["ShieldOffset"] = 0.3,
							["Streaks"] = 34,
							["StreakWidth"] = 0.04,
							["StreakLife"] = 0.45,
							["WindSpeed"] = 1,
							["EmberRate"] = 50,
							["EmberSize"] = 0.06,
							["SmokeRate"] = 5,
							["Lines"] = 10,
							["LineWidth"] = 0.04,
							["LineRadius"] = 1,
							["Twist"] = 0.6,
							["LineSpin"] = 0.1,
							["Rims"] = {
								{ ["Lat"] = -12, ["Scale"] = 1.06, ["Width"] = 0.025, ["Transparency"] = 0.15, ["Spin"] = 0.25 },
								{ ["Lat"] = -2, ["Scale"] = 1.14, ["Width"] = 0.018, ["Transparency"] = 0.5, ["Spin"] = 0.35, ["Fill"] = 0.6 }
							}
						}
					},
					["Emoji"] = "\226\152\132",
					["Color"] = Color3.fromRGB(255, 80, 20),
					["Boosts"] = { ["Chakra"] = 2, ["Damage"] = 3, ["Speed"] = 2, ["InfiniteHP"] = true },
					["Surround"] = {
						["Drift"] = {
							["Texture"] = "Fire",
							["Color"] = Color3.fromRGB(255, 160, 40),
							["Color2"] = Color3.fromRGB(255, 50, 0),
							["Rate"] = 90,
							["Size"] = 1.3,
							["Speed"] = 10,
							["Lifetime"] = 3
						},
						["Mist"] = {
							["Color"] = Color3.fromRGB(70, 30, 18),
							["Rate"] = 12,
							["Size"] = 32,
							["Transparency"] = 0.55,
							["LightEmission"] = 0
						},
						["Pillars"] = {
							["Color"] = Color3.fromRGB(255, 100, 20),
							["Core"] = Color3.fromRGB(255, 220, 120),
							["Texture"] = "Fire",
							["Min"] = 1,
							["Max"] = 2.2
						},
						["Rocks"] = {
							["Material"] = "CrackedLava",
							["RockColor"] = Color3.fromRGB(255, 90, 30),
							["Min"] = 0.3,
							["Max"] = 0.7,
							["Glow"] = { ["Texture"] = "Fire", ["Color"] = Color3.fromRGB(255, 120, 30) }
						},
						["Shockwave"] = { ["Color"] = Color3.fromRGB(255, 110, 30), ["Min"] = 6, ["Max"] = 9 }
					},
					["CameraShake"] = true,
					["Meteors"] = {
						["Min"] = 0.6,
						["Max"] = 1.8,
						["Sounds"] = { "rbxassetid://139148990073887", "rbxassetid://131756915295707" }
					},
					["Lighting"] = {
						["ClockTime"] = 19,
						["Brightness"] = 1.4,
						["Ambient"] = Color3.fromRGB(150, 60, 30),
						["OutdoorAmbient"] = Color3.fromRGB(180, 70, 30),
						["FogColor"] = Color3.fromRGB(70, 20, 10),
						["FogEnd"] = 3000
					},
					["Atmosphere"] = {
						["Density"] = 0.2,
						["Offset"] = 0.1,
						["Color"] = Color3.fromRGB(160, 60, 30),
						["Decay"] = Color3.fromRGB(60, 10, 0),
						["Glare"] = 0.3,
						["Haze"] = 2
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/fire_main.dds",
						["Color"] = Color3.fromRGB(255, 90, 20),
						["Rate"] = 50,
						["Speed"] = 5,
						["Lifetime"] = 3,
						["Size"] = 0.5,
						["LightEmission"] = 1,
						["Acceleration"] = Vector3.new(0, 3, 0)
					},
					["Clouds"] = { ["Cover"] = 0.6, ["Density"] = 0.7, ["Color"] = Color3.fromRGB(90, 25, 10) },
					["Music"] = { ["Id"] = "rbxassetid://9042371025", ["Volume"] = 0.55 }
				},
				["BloodMoon"] = {
					["DisplayName"] = "Infinite Tsukuyomi",
					["WorldLook"] = "World4Lighting",
					["Icon"] = "rbxassetid://105673884389095",
					["Scenery"] = {
						["Kind"] = "Shinju",
						["Height"] = 700,
						["Gap"] = 2000,
						["Side"] = -650,
						["TrunkWidth"] = 150,
						["BudSize"] = 250
					},
					["SkyFigure"] = {
						["Asset"] = "MadaraSix",
						["Scale"] = 24,
						["Height"] = 330,
						["Distance"] = 880,
						["ArmSpread"] = 28,
						["Bob"] = 8,
						["Glow"] = Color3.fromRGB(255, 90, 90)
					},
					["Centerpiece"] = {
						["Height"] = 470,
						["Distance"] = 1100,
						["Core"] = { ["Size"] = 380, ["Color"] = Color3.fromRGB(175, 38, 30), ["Material"] = "Slate", ["Spin"] = 0 },
						["Eye"] = {
							["Kind"] = "Rinne",
							["Color"] = Color3.fromRGB(45, 6, 6),
							["Pupil"] = 0.2,
							["Rings"] = { 0.26, 0.47, 0.68 },
							["Line"] = 0.035,
							["Tomoe"] = 0.14,
							["Roll"] = 0.08
						}
					},
					["Surround"] = {
						["Drift"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(255, 50, 50),
							["Color2"] = Color3.fromRGB(120, 0, 0),
							["Rate"] = 60,
							["Size"] = 1.1,
							["Speed"] = 3,
							["Lifetime"] = 6
						},
						["Mist"] = {
							["Color"] = Color3.fromRGB(120, 0, 0),
							["Rate"] = 12,
							["Size"] = 32,
							["Transparency"] = 0.6,
							["LightEmission"] = 0.2
						},
						["Roots"] = {
							["Min"] = 1.2,
							["Max"] = 2.4,
							["Color"] = Color3.fromRGB(215, 205, 190),
							["GroundSounds"] = { "rbxassetid://9114221327", "rbxassetid://9118692384" },
							["GroundVolume"] = 0.7,
							["Sounds"] = { "rbxassetid://9126239755", "rbxassetid://9126238879" },
							["Volume"] = 0.5
						}
					},
					["Emoji"] = "\240\159\140\149",
					["Color"] = Color3.fromRGB(255, 45, 45),
					["Boosts"] = { ["Chakra"] = 3, ["Wins"] = 1.5, ["Damage"] = 2, ["Speed"] = 1, ["InfiniteHP"] = true },
					["Lighting"] = {
						["ClockTime"] = 0,
						["Brightness"] = 1.2,
						["Ambient"] = Color3.fromRGB(140, 30, 30),
						["OutdoorAmbient"] = Color3.fromRGB(170, 40, 40),
						["FogColor"] = Color3.fromRGB(90, 0, 0),
						["FogEnd"] = 3000
					},
					["Atmosphere"] = {
						["Density"] = 0.22,
						["Offset"] = 0.1,
						["Color"] = Color3.fromRGB(200, 40, 40),
						["Decay"] = Color3.fromRGB(80, 0, 0),
						["Glare"] = 0,
						["Haze"] = 2
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
						["Color"] = Color3.fromRGB(255, 40, 40),
						["Rate"] = 60,
						["Speed"] = 4,
						["Lifetime"] = 5,
						["Size"] = 0.35,
						["LightEmission"] = 1,
						["Acceleration"] = Vector3.new(0, 1, 0)
					},
					["Clouds"] = { ["Cover"] = 0.55, ["Density"] = 0.6, ["Color"] = Color3.fromRGB(120, 10, 10) },
					["Music"] = { ["Id"] = "rbxassetid://9044407196", ["Volume"] = 0.65 }
				},
				["KyuubiRage"] = {
					["DisplayName"] = "Kyuubi Rage",
					["WorldLook"] = "World4Lighting",
					["Icon"] = "rbxassetid://122386942019407",
					["Surround"] = {
						["Drift"] = {
							["Texture"] = "Fire",
							["Color"] = Color3.fromRGB(255, 130, 30),
							["Color2"] = Color3.fromRGB(200, 20, 0),
							["Rate"] = 70,
							["Size"] = 1.2,
							["Speed"] = 9,
							["Lifetime"] = 3.5
						},
						["Mist"] = {
							["Color"] = Color3.fromRGB(120, 45, 25),
							["Rate"] = 12,
							["Size"] = 34,
							["Transparency"] = 0.6,
							["LightEmission"] = 0.1
						},
						["Pillars"] = {
							["Color"] = Color3.fromRGB(255, 70, 0),
							["Core"] = Color3.fromRGB(255, 200, 120),
							["Texture"] = "Fire",
							["Min"] = 1.3,
							["Max"] = 2.8
						},
						["Strikes"] = {
							["Color"] = Color3.fromRGB(255, 130, 50),
							["Min"] = 3,
							["Max"] = 6,
							["Sounds"] = { "rbxassetid://9126099928", "rbxassetid://9120021539" },
							["Volume"] = 0.5
						},
						["Rocks"] = { ["Min"] = 0.45, ["Max"] = 1, ["Glow"] = { ["Texture"] = "Fire", ["Color"] = Color3.fromRGB(255, 90, 20) } },
						["Shockwave"] = { ["Color"] = Color3.fromRGB(255, 60, 0), ["Min"] = 7, ["Max"] = 11 }
					},
					["Emoji"] = "\240\159\166\138",
					["Color"] = Color3.fromRGB(255, 120, 0),
					["Boosts"] = { ["Chakra"] = 2, ["Damage"] = 5, ["Speed"] = 1.5, ["InfiniteHP"] = true },
					["CameraShake"] = true,
					["Beast"] = {
						["Asset"] = "Kurama",
						["Height"] = 2000,
						["EndGap"] = 1850,
						["Lift"] = -0.22,
						["RoarMin"] = 7,
						["RoarMax"] = 13,
						["RoarSounds"] = { "rbxassetid://9120048710", "rbxassetid://9117984812" },
						["Glow"] = Color3.fromRGB(255, 70, 0),
						["Fog"] = {
							["Color"] = Color3.fromRGB(95, 32, 22),
							["Color2"] = Color3.fromRGB(55, 22, 18),
							["Transparency"] = 0.55,
							["Rate"] = 8
						}
					},
					["Lighting"] = {
						["ClockTime"] = 18.3,
						["Brightness"] = 1.2,
						["Ambient"] = Color3.fromRGB(85, 75, 72),
						["OutdoorAmbient"] = Color3.fromRGB(115, 100, 92),
						["FogColor"] = Color3.fromRGB(75, 65, 60),
						["FogStart"] = 150,
						["FogEnd"] = 3200
					},
					["Atmosphere"] = {
						["Density"] = 0.24,
						["Offset"] = 0.2,
						["Color"] = Color3.fromRGB(125, 112, 105),
						["Decay"] = Color3.fromRGB(70, 55, 50),
						["Glare"] = 0,
						["Haze"] = 1.6
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/smoke_main.dds",
						["Color"] = Color3.fromRGB(150, 140, 135),
						["Rate"] = 35,
						["Speed"] = 2,
						["Lifetime"] = 6,
						["Size"] = 0.9,
						["Transparency"] = 0.4,
						["LightEmission"] = 0,
						["Acceleration"] = Vector3.new(0.6, 0.4, 0)
					},
					["Clouds"] = { ["Cover"] = 0.75, ["Density"] = 0.75, ["Color"] = Color3.fromRGB(70, 35, 25) },
					["Music"] = { ["Id"] = "rbxassetid://9039352043", ["Volume"] = 0.55 },
					["Thunder"] = {
						["Min"] = 5,
						["Max"] = 12,
						["Color"] = Color3.fromRGB(255, 120, 40),
						["Sounds"] = { "rbxassetid://9126099928", "rbxassetid://9120021539" }
					}
				},
				["SageMode"] = {
					["DisplayName"] = "Myoboku Sage Mode",
					["Icon"] = "rbxassetid://75120723464670",
					["Surround"] = {
						["Drift"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(255, 170, 60),
							["Color2"] = Color3.fromRGB(170, 255, 120),
							["Rate"] = 60,
							["Size"] = 1.1,
							["Speed"] = 3,
							["Lifetime"] = 6
						},
						["Mist"] = {
							["Color"] = Color3.fromRGB(190, 230, 150),
							["Rate"] = 10,
							["Size"] = 34,
							["Transparency"] = 0.7,
							["LightEmission"] = 0
						},
						["Rocks"] = {
							["Material"] = "Slate",
							["RockColor"] = Color3.fromRGB(110, 125, 90),
							["Min"] = 0.8,
							["Max"] = 1.6,
							["Glow"] = { ["Texture"] = "Sparkle", ["Color"] = Color3.fromRGB(255, 170, 60) }
						}
					},
					["Emoji"] = "\240\159\144\184",
					["Color"] = Color3.fromRGB(255, 160, 40),
					["Boosts"] = { ["Chakra"] = 2.5, ["Wins"] = 2, ["Luck"] = 2, ["Damage"] = 1, ["Speed"] = 1.5, ["InfiniteHP"] = false },
					["Scenery"] = {
						["Kind"] = "Myoboku",
						["Pillars"] = 34,
						["StatueGap"] = 200,
						["StatueHeight"] = 26,
						["BeyondEnd"] = 500,
						["GiantToads"] = { ["Height"] = 230, ["SideGap"] = 260, ["BackGap"] = 280 }
					},
					["Beast"] = {
						["Asset"] = "SageToad",
						["Height"] = 520,
						["EndGap"] = 450,
						["Lift"] = 0,
						["FireAura"] = false,
						["Gentle"] = true,
						["RoarMin"] = 5,
						["RoarMax"] = 10,
						["RoarSounds"] = { "rbxassetid://73626983091367", "rbxassetid://105446346126478" },
						["SoundSpeed"] = { 0.7, 0.85 },
						["SoundVolume"] = 1,
						["Glow"] = Color3.fromRGB(255, 170, 60)
					},
					["Lighting"] = {
						["ClockTime"] = 16.5,
						["Brightness"] = 2.4,
						["Ambient"] = Color3.fromRGB(120, 150, 90),
						["OutdoorAmbient"] = Color3.fromRGB(170, 190, 120),
						["FogColor"] = Color3.fromRGB(200, 225, 170),
						["FogStart"] = 100,
						["FogEnd"] = 3500
					},
					["Atmosphere"] = {
						["Density"] = 0.22,
						["Offset"] = 0.15,
						["Color"] = Color3.fromRGB(215, 235, 180),
						["Decay"] = Color3.fromRGB(150, 170, 80),
						["Glare"] = 0.4,
						["Haze"] = 1.2
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
						["Color"] = Color3.fromRGB(255, 160, 40),
						["Rate"] = 70,
						["Speed"] = 2,
						["Lifetime"] = 6,
						["Size"] = 0.5,
						["LightEmission"] = 1,
						["Acceleration"] = Vector3.new(0.3, 1.2, 0)
					},
					["Clouds"] = { ["Cover"] = 0.5, ["Density"] = 0.4, ["Color"] = Color3.fromRGB(240, 255, 225) },
					["Music"] = { ["Id"] = "rbxassetid://76684747203407", ["Volume"] = 0.5 },
					["Ambient"] = { ["Id"] = "rbxassetid://9125615469", ["Volume"] = 0.3 }
				},
				["Amegakure"] = {
					["DisplayName"] = "Amegakure Rain",
					["Icon"] = "rbxassetid://127309790612421",
					["Centerpiece"] = {
						["Height"] = 480,
						["Distance"] = 850,
						["Core"] = { ["Size"] = 260, ["Color"] = Color3.fromRGB(80, 74, 68), ["Material"] = "Slate", ["Spin"] = 0.04 },
						["Rubble"] = { ["Count"] = 90, ["Min"] = 0.18, ["Max"] = 0.42, ["Material"] = "Slate" },
						["Orbits"] = {
							{
								["Count"] = 45,
								["RadiusMin"] = 1.25,
								["RadiusMax"] = 1.8,
								["Spread"] = 0.3,
								["TiltX"] = 12,
								["TiltZ"] = 6,
								["Spin"] = 0.18,
								["Min"] = 0.06,
								["Max"] = 0.18
							},
							{
								["Count"] = 30,
								["RadiusMin"] = 1.8,
								["RadiusMax"] = 2.5,
								["Spread"] = 0.5,
								["TiltX"] = -18,
								["TiltZ"] = -10,
								["Spin"] = -0.11,
								["Min"] = 0.05,
								["Max"] = 0.14
							}
						},
						["Glow"] = {
							["Texture"] = "Smoke",
							["Color"] = Color3.fromRGB(110, 105, 100),
							["Color2"] = Color3.fromRGB(60, 58, 56),
							["LightEmission"] = 0,
							["Rate"] = 18,
							["Size"] = 90,
							["Speed"] = 15,
							["Lifetime"] = 3,
							["Transparency"] = 0.45
						},
						["Lightning"] = { ["Color"] = Color3.fromRGB(200, 220, 255), ["Min"] = 0.8, ["Max"] = 2.2 },
						["Light"] = false
					},
					["Surround"] = {
						["Mist"] = {
							["Color"] = Color3.fromRGB(120, 130, 150),
							["Rate"] = 14,
							["Size"] = 34,
							["Transparency"] = 0.55,
							["LightEmission"] = 0
						},
						["Rain"] = {
							["Drops"] = 250,
							["Area"] = 75,
							["Speed"] = 125,
							["Length"] = 5.5,
							["Width"] = 0.14,
							["Transparency"] = 0.25
						},
						["Strikes"] = {
							["Color"] = Color3.fromRGB(200, 225, 255),
							["Min"] = 1.2,
							["Max"] = 3,
							["Sounds"] = { "rbxassetid://9126099928", "rbxassetid://9120021539" },
							["Volume"] = 0.55
						},
						["Ripples"] = { ["Color"] = Color3.fromRGB(200, 220, 255), ["Min"] = 0.06, ["Max"] = 0.15 }
					},
					["Emoji"] = "\240\159\140\167",
					["Color"] = Color3.fromRGB(120, 170, 255),
					["Boosts"] = { ["Chakra"] = 2, ["Wins"] = 2, ["Damage"] = 1.5, ["Speed"] = 3, ["InfiniteHP"] = false },
					["Lighting"] = {
						["ClockTime"] = 15,
						["Brightness"] = 0.8,
						["Ambient"] = Color3.fromRGB(90, 100, 120),
						["OutdoorAmbient"] = Color3.fromRGB(100, 110, 130),
						["FogColor"] = Color3.fromRGB(110, 120, 140),
						["FogEnd"] = 2500
					},
					["Atmosphere"] = {
						["Density"] = 0.28,
						["Offset"] = 0,
						["Color"] = Color3.fromRGB(140, 150, 170),
						["Decay"] = Color3.fromRGB(80, 90, 110),
						["Glare"] = 0,
						["Haze"] = 2.5
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
						["Color"] = Color3.fromRGB(190, 210, 255),
						["Rate"] = 250,
						["Speed"] = 90,
						["Lifetime"] = 1.2,
						["Size"] = 0.3,
						["Squash"] = 2.5,
						["Transparency"] = 0.15,
						["LightEmission"] = 0.3,
						["Acceleration"] = Vector3.new(0, -40, 0),
						["Down"] = true
					},
					["Music"] = { ["Id"] = "rbxassetid://114683938950404", ["Volume"] = 0.8 },
					["Ambient"] = { ["Id"] = "rbxassetid://246259756", ["Volume"] = 0.4 },
					["Thunder"] = {
						["Min"] = 6,
						["Max"] = 14,
						["Color"] = Color3.fromRGB(210, 225, 255),
						["Sounds"] = { "rbxassetid://9126099928", "rbxassetid://9120021539" }
					}
				},
				["KonohaFestival"] = {
					["DisplayName"] = "Konoha Festival",
					["WorldLook"] = "World4Lighting",
					["Icon"] = "rbxassetid://81908185955647",
					["Centerpiece"] = {
						["Height"] = 420,
						["Distance"] = 850,
						["Core"] = { ["Size"] = 220, ["Color"] = Color3.fromRGB(235, 70, 45), ["Material"] = "Neon", ["Spin"] = 0.06 },
						["Caps"] = {
							["Color"] = Color3.fromRGB(30, 22, 20),
							["Width"] = 0.95,
							["Thick"] = 0.22,
							["Tassel"] = Color3.fromRGB(255, 200, 80),
							["Ribs"] = { -0.6, -0.3, 0, 0.3, 0.6 }
						},
						["Orbits"] = {
							{
								["Count"] = 18,
								["RadiusMin"] = 1.6,
								["RadiusMax"] = 2.1,
								["Spread"] = 0.35,
								["TiltX"] = 8,
								["Spin"] = 0.12,
								["Min"] = 0.07,
								["Max"] = 0.1,
								["Material"] = "Neon",
								["Colors"] = { Color3.fromRGB(255, 140, 60), Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 90, 70) }
							}
						},
						["Glow"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(255, 200, 120),
							["Color2"] = Color3.fromRGB(255, 120, 60),
							["Rate"] = 25,
							["Size"] = 30,
							["Speed"] = 20,
							["Lifetime"] = 2.5
						}
					},
					["Emoji"] = "\240\159\143\174",
					["Color"] = Color3.fromRGB(255, 140, 70),
					["Boosts"] = { ["Chakra"] = 3, ["Wins"] = 2, ["Damage"] = 2, ["Speed"] = 2, ["InfiniteHP"] = false },
					["Fireworks"] = {
						["Min"] = 0.6,
						["Max"] = 1.6,
						["Sounds"] = { "rbxassetid://130548883007767", "rbxassetid://89575627157358", "rbxassetid://83996729056576" }
					},
					["Surround"] = {
						["Lanterns"] = { ["Count"] = 70, ["Area"] = 200, ["Top"] = 220, ["SpeedMin"] = 3, ["SpeedMax"] = 7 },
						["Drift"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(255, 210, 130),
							["Color2"] = Color3.fromRGB(255, 150, 80),
							["Rate"] = 30,
							["Size"] = 0.8,
							["Speed"] = 1.5,
							["Lifetime"] = 6
						}
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
						["Color"] = Color3.fromRGB(255, 185, 215),
						["Rate"] = 45,
						["Speed"] = 1,
						["Lifetime"] = 6,
						["Size"] = 0.4,
						["LightEmission"] = 0.3,
						["Acceleration"] = Vector3.new(1.5, -2.5, 0)
					},
					["Music"] = { ["Id"] = "rbxassetid://82270653809303", ["Volume"] = 0.5 }
				},
				["SixPaths"] = {
					["DisplayName"] = "Six Paths Blessing",
					["Icon"] = "rbxassetid://116920037880353",
					["Centerpiece"] = {
						["Height"] = 500,
						["Distance"] = 950,
						["Core"] = { ["Size"] = 300, ["Color"] = Color3.fromRGB(205, 185, 240), ["Material"] = "SmoothPlastic", ["Spin"] = 0 },
						["Eye"] = {
							["Kind"] = "Rinnegan",
							["Color"] = Color3.fromRGB(70, 40, 110),
							["Pupil"] = 0.12,
							["Rings"] = { 0.2, 0.4, 0.6, 0.8 },
							["Line"] = 0.04,
							["Roll"] = 0,
							["Magatama"] = { ["Count"] = 9, ["Radius"] = 1.4, ["Size"] = 0.26, ["Color"] = Color3.fromRGB(20, 15, 15), ["Roll"] = 0.08 },
							["SunMoon"] = { ["Distance"] = 3.3, ["Size"] = 0.5, ["MoonColor"] = Color3.fromRGB(225, 230, 245) }
						},
						["Rings"] = {
							{
								["Radius"] = 260,
								["Thickness"] = 14,
								["Segments"] = 48,
								["Color"] = Color3.fromRGB(255, 215, 90),
								["TiltX"] = 90,
								["Spin"] = 0.2
							},
							{
								["Radius"] = 340,
								["Thickness"] = 10,
								["Segments"] = 56,
								["Color"] = Color3.fromRGB(255, 240, 180),
								["TiltX"] = 90,
								["Spin"] = -0.15
							},
							{
								["Radius"] = 420,
								["Thickness"] = 8,
								["Segments"] = 64,
								["Color"] = Color3.fromRGB(255, 200, 70),
								["TiltX"] = 90,
								["Spin"] = 0.1
							}
						},
						["Glow"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(255, 230, 120),
							["Rate"] = 50,
							["Size"] = 35,
							["Speed"] = 30,
							["Lifetime"] = 2.5
						}
					},
					["Surround"] = {
						["Drift"] = {
							["Texture"] = "Sparkle",
							["Color"] = Color3.fromRGB(255, 225, 110),
							["Color2"] = Color3.fromRGB(255, 255, 255),
							["Rate"] = 100,
							["Size"] = 1.3,
							["Speed"] = 6,
							["Lifetime"] = 5
						},
						["Mist"] = {
							["Color"] = Color3.fromRGB(210, 170, 80),
							["Rate"] = 10,
							["Size"] = 32,
							["Transparency"] = 0.72,
							["LightEmission"] = 0.5
						},
						["Pillars"] = {
							["Color"] = Color3.fromRGB(255, 205, 70),
							["Core"] = Color3.fromRGB(255, 255, 230),
							["Min"] = 0.8,
							["Max"] = 1.8,
							["Sounds"] = { "rbxassetid://9125484526", "rbxassetid://9125484367", "rbxassetid://9125484511" },
							["Volume"] = 0.6,
							["PitchMin"] = 0.9,
							["PitchMax"] = 1.05
						},
						["Magatama"] = { ["Min"] = 0.5, ["Max"] = 1.1 },
						["Shockwave"] = { ["Color"] = Color3.fromRGB(255, 220, 90), ["Min"] = 6, ["Max"] = 9 }
					},
					["Emoji"] = "\226\152\175",
					["Color"] = Color3.fromRGB(255, 220, 90),
					["Boosts"] = { ["Chakra"] = 5, ["Wins"] = 3, ["Luck"] = 3, ["Damage"] = 5, ["Speed"] = 1.5, ["InfiniteHP"] = true },
					["SkyFigure"] = {
						["Asset"] = "RikudoNaruto",
						["Scale"] = 32,
						["Height"] = 270,
						["Distance"] = 800,
						["ArmSpread"] = 28,
						["Bob"] = 8,
						["Glow"] = Color3.fromRGB(255, 215, 90),
						["EyeColor"] = Color3.fromRGB(255, 200, 60),
						["RippleColor"] = Color3.fromRGB(255, 215, 90),
						["RippleSize"] = 280
					},
					["BackOrbs"] = {
						["Count"] = 9,
						["Size"] = 0.7,
						["Radius"] = 2.2,
						["Up"] = 1.9,
						["Back"] = 1.8,
						["Spin"] = 0.4,
						["MaxDistance"] = 250
					},
					["SkyOrbs"] = {
						["Count"] = 9,
						["Radius"] = 320,
						["Height"] = 260,
						["Size"] = 32,
						["Spin"] = 0.08,
						["Glow"] = Color3.fromRGB(255, 215, 90)
					},
					["Lighting"] = {
						["ClockTime"] = 21.5,
						["Brightness"] = 2,
						["Ambient"] = Color3.fromRGB(150, 125, 70),
						["OutdoorAmbient"] = Color3.fromRGB(210, 175, 90),
						["FogColor"] = Color3.fromRGB(60, 45, 25),
						["FogStart"] = 200,
						["FogEnd"] = 3500
					},
					["Atmosphere"] = {
						["Density"] = 0.18,
						["Offset"] = 0.2,
						["Color"] = Color3.fromRGB(200, 165, 90),
						["Decay"] = Color3.fromRGB(120, 80, 30),
						["Glare"] = 0.5,
						["Haze"] = 1
					},
					["Particles"] = {
						["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
						["Color"] = Color3.fromRGB(255, 220, 100),
						["Rate"] = 90,
						["Speed"] = 2,
						["Lifetime"] = 6,
						["Size"] = 0.5,
						["LightEmission"] = 1,
						["Acceleration"] = Vector3.new(0, 1.5, 0)
					},
					["Music"] = { ["Id"] = "rbxassetid://1840529649", ["Volume"] = 0.55 }
				}
			},
			["OpenRoofs"] = { "Map.World5.CastleShell.Ceiling" },
			["BoostLabels"] = {
				{ ["Key"] = "Chakra", ["Label"] = "Chakra" },
				{ ["Key"] = "Wins", ["Label"] = "Wins" },
				{ ["Key"] = "Luck", ["Label"] = "Luck" },
				{ ["Key"] = "Damage", ["Label"] = "Damage" },
				{ ["Key"] = "Speed", ["Label"] = "Speed" }
			},
			["Textures"] = {
				["Sparkle"] = "rbxasset://textures/particles/sparkles_main.dds",
				["Fire"] = "rbxasset://textures/particles/fire_main.dds",
				["Smoke"] = "rbxasset://textures/particles/smoke_main.dds"
			}
		},
		["PrestigePreview"] = {
			["Center"] = Vector2.new(0.5, 0.52),
			["WedgeColor"] = Color3.fromRGB(12, 22, 40),
			["WedgeTransparency"] = 0.5,
			["LineColor"] = Color3.fromRGB(20, 24, 40),
			["LineTransparency"] = 0.2,
			["CamBack"] = 10,
			["CamUp"] = 3,
			["Styles"] = {
				["Gain"] = {
					["top"] = Color3.fromRGB(80, 248, 105),
					["bottom"] = Color3.fromRGB(38, 218, 72),
					["stroke"] = Color3.fromRGB(24, 128, 46),
					["desc"] = Color3.fromRGB(16, 92, 34),
					["header"] = Color3.fromRGB(190, 255, 190),
					["headerStroke"] = Color3.fromRGB(24, 92, 44),
					["stripes"] = true
				},
				["Lose"] = {
					["top"] = Color3.fromRGB(252, 138, 148),
					["bottom"] = Color3.fromRGB(240, 104, 116),
					["stroke"] = Color3.fromRGB(188, 40, 66),
					["desc"] = Color3.fromRGB(162, 24, 50),
					["header"] = Color3.fromRGB(255, 208, 228),
					["headerStroke"] = Color3.fromRGB(96, 40, 92),
					["stripes"] = true
				},
				["Gold"] = {
					["top"] = Color3.fromRGB(255, 222, 95),
					["bottom"] = Color3.fromRGB(246, 184, 32),
					["stroke"] = Color3.fromRGB(168, 108, 0),
					["desc"] = Color3.fromRGB(118, 66, 0),
					["header"] = Color3.fromRGB(255, 232, 140),
					["headerStroke"] = Color3.fromRGB(110, 68, 0),
					["stripes"] = true
				}
			},
			["CrownImage"] = "rbxassetid://117002259909224",
			["CrownSize"] = 0.26,
			["GlowImage"] = "rbxassetid://135276436518102",
			["ColumnX"] = { ["Gain"] = 0.044, ["Lose"] = 0.7 },
			["CardWidth"] = 0.256,
			["CardHeight"] = 0.079,
			["CardPitch"] = 0.094,
			["HeaderY"] = 0.328,
			["FirstCardY"] = 0.353,
			["TemplateName"] = "PrestigePreviewGui"
		},
		["Boosts"] = { ["Names"] = { "ChakraBoost", "WinsBoost", "CashBoost", "CraftLuckBoost", "DamageBoost" } }
	}

	GameData.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Exclusive" }
	GameData.PetRarityTiers = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }
	GameData.Stages = {
		PerWorld = 15,
		Worlds = 5,
		Total = #GameData.EnemyConfig.Stages,
		List = GameData.EnemyConfig.Stages,
		StateAttribute = "Stage%dState",
		AliveAttribute = "Stage%dAlive",
		TotalAttribute = "Stage%dTotal",
		ActiveValue = "Active",
		ClearedValue = "Cleared",
		EnemyFolder = "Enemies",
		EnemyTag = "Enemy",
		OwnerAttribute = "Owner",
		DespawningAttribute = "Despawning",
		DeadAtAttribute = "DeadAt",
		MiniBossAttribute = "MiniBoss",
		TemplateAttribute = "Template",
		SpawnChild = "EnemySpawn",
		TriggerChild = "StageTrigger",
		WinFolders = { "Wins", "Wins2" },
		WinPart = "WinPart",
		DoubleWinsAttribute = "HasX2Win",
		WinConfirmAttribute = "WinTeleportAt",
		WorldAttribute = "World",
		WorldUnlockedAttribute = "World%dUnlocked",
		Finish = { "Win Pad", "Retreat To Safe Spot", "Return To Lobby" },
		TargetPriority = { "Nearest", "Lowest Health", "Highest Health", "Bosses First" }
	}
	GameData.Eggs = {
		Folder = { "Lobby", "Eggs" },
		Model = "Egg",
		Currency = "Wins",
		CountOptions = { "1", "3" },
		TripleAttribute = "HasX3Hatch"
	}
	GameData.Attributes = {
		Cutscene = "InCutscene",
		Battle = "InBattle",
		AutoClick = "AutoClick",
		HasAutoClick = "HasAutoClick",
		HasAutoRebirth = "HasAutoRebirth",
		HasAutoWins = "HasAutoWins",
		PrestigeReady = "PrestigeReady",
		Prestige = "Prestige",
		Rebirth = "Rebirth",
		FreeRewardClaimed = "FreeRewardClaimed",
		EquippedAura = "EquippedAura"
	}
	GameData.Inferred = {
		Priority = { Emergency = 300, ManualClick = 200, ManualMove = 150, Stage = 40, Hatch = 30 },
		ClearConfirmTicks = 2,
		MobBlacklistSeconds = 25,
		StageTickSeconds = 0.25,
		SchedulerTickSeconds = 0.1,
		HealthWatchSeconds = 0.3,
		StageEnterWaitSeconds = 3,
		WinWaitSeconds = 4,
		MoveStandHeight = 3,
		HatchStandOffset = 0
	}

	GameData.TitleCatalog = { Aspect = 0.35, Settings = table.clone(GameData.WorldClearTitles.Settings) }
	GameData.TitleCatalog.Settings.NameCenter = 2.1
	GameData.TitleCatalog.Settings.PrestigeGap = 0.8

	GameData.Formulas = {}
	local Formulas = GameData.Formulas

	function Formulas.RebirthRequiredLevel(rebirths)
		return GameData.RebirthConfig.LevelPerRebirth * ((tonumber(rebirths) or 0) + 1)
	end

	function Formulas.ChakraMultiplier(rebirths)
		return 1 + (tonumber(rebirths) or 0) * GameData.RebirthConfig.ChakraPerRebirth
	end

	function Formulas.CashMultiplier(rebirths)
		return 1 + (tonumber(rebirths) or 0) * GameData.RebirthConfig.CashPerRebirth
	end

	function Formulas.PrestigeBonuses(prestige)
		if (tonumber(prestige) or 0) < 1 then
			return { Chakra = 1, Wins = 1, Speed = 0 }
		end
		return { Chakra = GameData.PrestigeConfig.ChakraMultiplier, Wins = GameData.PrestigeConfig.WinsMultiplier, Speed = GameData.PrestigeConfig.SpeedBonus }
	end

	function Formulas.WorldOf(stage)
		return math.ceil(stage / GameData.Stages.PerWorld)
	end

	function Formulas.FirstStage(world)
		return (world - 1) * GameData.Stages.PerWorld + 1
	end

	function Formulas.LastStage(world)
		return world * GameData.Stages.PerWorld
	end

	function Formulas.PreviousStage(stage)
		if stage > 1 and Formulas.WorldOf(stage - 1) == Formulas.WorldOf(stage) then
			return stage - 1
		end
		return nil
	end

	function Formulas.NextStage(stage)
		local following = stage + 1
		if following <= GameData.Stages.Total and Formulas.WorldOf(following) == Formulas.WorldOf(stage) then
			return following
		end
		return nil
	end

	function Formulas.DisplayChakra(stage)
		local entry = GameData.Stages.List[stage]
		local recommended = entry and entry.RecommendedChakra
		if not recommended then
			return nil
		end
		local scaled = math.max(recommended, 1)
		local digits = math.max(math.floor(math.log10(scaled)) - 2, 0)
		local unit = 10 ^ digits
		return math.floor(recommended / unit + 0.5) * unit
	end

	function Formulas.StagePath(stage)
		return { "Map", "World" .. Formulas.WorldOf(stage), "Stage" .. stage }
	end

	function Formulas.StageEnemyHealth(stage)
		local entry = GameData.Stages.List[stage]
		local balance = GameData.EnemyConfig.Balance
		if not entry or not balance then
			return nil
		end
		return math.floor(balance.BaseHealth * (entry.RecommendedChakra / 10) * (1 + balance.Growth * (stage - 1)) + 0.5)
	end

	function Formulas.PetRarity(eggDef, index)
		local pet = eggDef.Pets[index]
		if pet and pet.Rarity then
			return pet.Rarity
		end
		if eggDef.Currency == "Robux" then
			return "Exclusive"
		end
		local tiers = GameData.PetRarityTiers
		local offset = math.max(0, #eggDef.Pets - #tiers)
		return tiers[math.max(1, index - offset)]
	end

	function Formulas.RarityIndex(name)
		for index, rarity in ipairs(GameData.RarityOrder) do
			if rarity == name then
				return index
			end
		end
		return nil
	end

	function Formulas.TrainingSpotsFor(rebirths)
		local result = {}
		local spots = GameData.TrainingConfig and GameData.TrainingConfig.Spots
		if type(spots) == "table" then
			for _, spot in ipairs(spots) do
				if type(spot) == "table" and (tonumber(spot.RequiredRebirths) or 0) <= (tonumber(rebirths) or 0) then
					table.insert(result, spot)
				end
			end
		end
		return result
	end

	local RemoteSchema = {}
	local verified = "verified"
	local partial = "partially verified"
	local unverified = "unverified"
	local filesOnly = "found in files, not in spy log"

	local function define(key, path, kind, direction, status, minInterval, params)
		RemoteSchema[key] = {
			path = path,
			kind = kind,
			direction = direction,
			params = params,
			minInterval = minInterval or 0.1,
			status = status,
			usable = direction == "C2S" and (status == verified or status == filesOnly)
		}
	end

	local EV = "ReplicatedStorage.Remotes.Events."
	local FN = "ReplicatedStorage.Remotes.Functions."

	define("Click", EV .. "ClickRemote", "RemoteEvent", "C2S", verified, 1 / 15, {})
	define("ToggleAutoClick", EV .. "ToggleAutoClick", "RemoteEvent", "C2S", verified, 1, {})
	define("FreeAutoClickState", EV .. "FreeAutoClickState", "RemoteEvent", "C2S", verified, 1, { { name = "enabled", type = "boolean" } })
	define("SaveSetting", EV .. "SaveSetting", "RemoteEvent", "C2S", verified, 1, { { name = "name", type = "string" }, { name = "value", type = "boolean" } })
	define("Dash", EV .. "Dash", "RemoteEvent", "C2S", partial, 0.5, { { name = "x", type = "number" }, { name = "y", type = "number", values = "0" }, { name = "z", type = "number" } })
	define("AutoRebirthToggle", EV .. "AutoRebirthToggle", "RemoteEvent", "C2S", filesOnly, 1, { { name = "enabled", type = "boolean" } })
	define("AutoWinsToggle", EV .. "AutoWinsToggle", "RemoteEvent", "C2S", filesOnly, 1, { { name = "enabled", type = "boolean" } })
	define("TeleportWorld", EV .. "TeleportWorld", "RemoteEvent", "C2S", filesOnly, GameData.WorldConfig.TeleportCooldown, { { name = "world", type = "number|string", values = "1..5|ChuninExam" } })
	define("WinTeleport", EV .. "WinTeleport", "RemoteEvent", "S2C", filesOnly, 0.1, { { name = "cframe", type = "CFrame" } })
	define("Rebirth", FN .. "RebirthAction", "RemoteFunction", "C2S", filesOnly, 1, { { name = "action", type = "string", values = "Rebirth" } })
	define("Prestige", FN .. "PrestigeAction", "RemoteFunction", "C2S", filesOnly, 2, { { name = "action", type = "string", values = "Prestige" } })
	define("FreeReward", FN .. "ClaimFreeReward", "RemoteFunction", "C2S", filesOnly, 2, {})
	define("OfflineClaim", FN .. "OfflineEarnings", "RemoteFunction", "C2S", filesOnly, 2, { { name = "action", type = "string", values = "Claim" } })
	define("Hatch", "ReplicatedStorage.EggRemotes.Hatch", "RemoteFunction", "C2S", filesOnly, GameData.EggConfig.HatchCooldown, { { name = "action", type = "string", values = "Hatch" }, { name = "eggName", type = "string" }, { name = "count", type = "number", values = "1|3" } })
	define("SetAutoDelete", "ReplicatedStorage.EggRemotes.Hatch", "RemoteFunction", "C2S", filesOnly, 0.2, { { name = "action", type = "string", values = "SetAutoDelete" }, { name = "petName", type = "string" }, { name = "enabled", type = "boolean" } })
	define("PetGet", "ReplicatedStorage.PetRemote", "RemoteFunction", "C2S", verified, 1, { { name = "action", type = "string", values = "Get" } })
	define("PetEquipBest", "ReplicatedStorage.PetRemote", "RemoteFunction", "C2S", filesOnly, 5, { { name = "action", type = "string", values = "EquipBest" } })
	define("GearEquipBest", "ReplicatedStorage.GearRemote", "RemoteFunction", "C2S", filesOnly, 5, { { name = "action", type = "string", values = "EquipBest" } })
	define("AuraEquip", "ReplicatedStorage.AuraRemote", "RemoteFunction", "C2S", verified, 1, { { name = "action", type = "string", values = "Equip" }, { name = "auraName", type = "string", values = "empty string unequips" } })
	define("BossJoin", "ReplicatedStorage.BossRemote", "RemoteEvent", "C2S", filesOnly, 2, { { name = "action", type = "string", values = "Join" } })
	define("CodeRedeem", "ReplicatedStorage.CodeRemote", "RemoteFunction", "C2S", filesOnly, 3, { { name = "code", type = "string" } })
	define("TaijutsuHit", "ReplicatedStorage.Taijutsu.Remote", "RemoteEvent", "C2S", verified, 0.2, { { name = "action", type = "string", values = "Hit" }, { name = "combo", type = "number", values = "1..4" } })
	define("JutsuRemote", "ReplicatedStorage.JutsuRemote", "RemoteEvent", "C2S", partial, 0.2, { { name = "action", type = "string", values = "Charge|Release|Hit|Strike|Cancel|Lunge|Teleport|Return" }, { name = "jutsu", type = "string" } })
	define("ChuninExam", "ReplicatedStorage.ChuninExamRemote", "RemoteEvent", "C2S", unverified, 1, { { name = "action", type = "string", values = "Mode|Start|Leave" } })
	define("Minigame", FN .. "MinigameAction", "RemoteFunction", "C2S", unverified, 1, {})

	local function pathParts(path)
		local parts = {}
		for part in string.gmatch(path, "[^%.]+") do
			table.insert(parts, part)
		end
		return parts
	end

	local function rootOf(name)
		if name == "Workspace" then
			return Workspace
		end
		return game:GetService(name)
	end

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

	local function resolveByPath(path, wait)
		local parts = pathParts(path)
		local current = rootOf(parts[1])
		for index = 2, #parts do
			if not current then
				return nil
			end
			local nextNode = current:FindFirstChild(parts[index])
			if not nextNode and wait then
				nextNode = current:WaitForChild(parts[index], wait)
			end
			current = nextNode
		end
		return current
	end

	local function fire(remote, ...)
		if not remote then
			return false, nil
		end
		local arguments = table.pack(...)
		local packed = table.pack(pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			remote:FireServer(table.unpack(arguments, 1, arguments.n))
			return true
		end))
		return packed[1], packed[2], packed[3]
	end

	local function getCharacter()
		local char = player.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		local rootPart = char and char:FindFirstChild("HumanoidRootPart")
		if char and humanoid and rootPart and humanoid.Health > 0 then
			return char, humanoid, rootPart
		end
		return nil
	end

	local function notify(title, content)
		local payload = { Title = title, Content = content, Duration = 4 }
		local ok = pcall(function()
			Gui:Notify(payload)
		end)
		if not ok then
			pcall(function()
				Window:Notify(payload)
			end)
		end
	end

	local function notifyOnce(key, title, content)
		if not notified[key] then
			notified[key] = true
			notify(title, content)
		end
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local current = generation[name]
		if unloaded or not isActive() then
			return
		end
		task.spawn(function()
			while not unloaded and generation[name] == current and isActive() do
				pcall(fn)
				task.wait(intervalFn())
			end
		end)
	end

	local function bumpAll()
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
	end

	local foundCount = 0
	local missingNames = {}
	do
		local pending = {}
		for key, schema in pairs(RemoteSchema) do
			if not remotes[key] then
				local node = resolveByPath(schema.path, nil)
				if node then
					remotes[key] = node
				else
					table.insert(pending, key)
				end
			end
		end
		local deadline = os.clock() + 6
		for _, key in ipairs(pending) do
			if os.clock() < deadline then
				local node = resolveByPath(RemoteSchema[key].path, 1)
				if node then
					remotes[key] = node
				end
			end
		end
		local sorted = {}
		for key in pairs(RemoteSchema) do
			table.insert(sorted, key)
		end
		table.sort(sorted)
		for _, key in ipairs(sorted) do
			if remotes[key] then
				foundCount = foundCount + 1
			else
				table.insert(missingNames, key)
			end
		end
	end

	local function send(key, ...)
		local schema = RemoteSchema[key]
		if unloaded or not schema then
			return false, nil, nil
		end
		if not schema.usable then
			notifyOnce("unverified" .. key, "Unverified", "Unverified: needs more data")
			return false, nil, nil
		end
		local remote = remotes[key]
		if not remote then
			notifyOnce("missing" .. key, "Remote Missing", schema.path)
			return false, nil, nil
		end
		local now = os.clock()
		if now - (lastFired[key] or -math.huge) < schema.minInterval then
			return false, nil, nil
		end
		lastFired[key] = now
		return fire(remote, ...)
	end

	local function commas(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value or math.abs(value) >= 1e15 then
			return string.format("%.3g", value)
		end
		local text = value == math.floor(value) and string.format("%.0f", value) or string.format("%.2f", value)
		local count
		repeat
			text, count = text:gsub("^(%-?%d+)(%d%d%d)", "%1,%2")
		until count == 0
		return text
	end

	local function stat(name)
		local direct = player:FindFirstChild(name)
		if direct and direct:IsA("ValueBase") then
			return tonumber(direct.Value) or 0
		end
		local folder = player:FindFirstChild("leaderstats")
		local inner = folder and folder:FindFirstChild(name)
		if inner and inner:IsA("ValueBase") then
			return tonumber(inner.Value) or 0
		end
		local attribute = player:GetAttribute(name)
		return tonumber(attribute) or 0
	end

	local function flatDistance(first, second)
		return math.sqrt((first.X - second.X) ^ 2 + (first.Z - second.Z) ^ 2)
	end

	local function positionOf(instance)
		if not instance then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position
		end
		local part = instance:FindFirstChildWhichIsA("BasePart", true)
		return part and part.Position or nil
	end

	local function markDirty()
		statsDirty = true
	end

	local function stageState(stage)
		return player:GetAttribute(string.format(GameData.Stages.StateAttribute, stage))
	end

	local function worldUnlocked(world)
		if world <= 1 then
			return true
		end
		return player:GetAttribute(string.format(GameData.Stages.WorldUnlockedAttribute, world)) == true
	end

	local function currentWorld()
		return tonumber(player:GetAttribute(GameData.Stages.WorldAttribute)) or 1
	end

	local function stageModel(stage)
		local path = Formulas.StagePath(stage)
		return resolve(Workspace, path[1], path[2], path[3])
	end

	local function spawnPathPosition(world)
		local entry = GameData.WorldConfig.Worlds[world]
		if not entry then
			return nil
		end
		local node = resolve(Workspace, table.unpack(entry.SpawnPath))
		local position = positionOf(node)
		if position then
			return position + Vector3.new(0, GameData.Inferred.MoveStandHeight, 0)
		end
		return nil
	end

	local function applyController()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		if not controller.original or controller.humanoid ~= humanoid then
			controller.humanoid = humanoid
			controller.original = { AutoRotate = humanoid.AutoRotate }
		end
		local merged = {}
		for _, properties in pairs(controller.requests) do
			for property, value in pairs(properties) do
				merged[property] = value
			end
		end
		for property, original in pairs(controller.original) do
			local wanted = merged[property]
			if wanted == nil then
				wanted = original
			end
			if humanoid[property] ~= wanted then
				humanoid[property] = wanted
			end
		end
	end

	local function controllerSet(owner, property, value)
		controller.requests[owner] = controller.requests[owner] or {}
		controller.requests[owner][property] = value
		applyController()
	end

	local function controllerClear(owner)
		controller.requests[owner] = nil
		applyController()
	end

	local function computePath(from, to)
		local ok, points = pcall(function()
			local path = PathfindingService:CreatePath({ AgentCanJump = true })
			path:ComputeAsync(from, to)
			if path.Status == Enum.PathStatus.Success then
				return path:GetWaypoints()
			end
			return nil
		end)
		return ok and points or nil
	end

	local function cancelTween()
		if activeTween then
			pcall(function()
				activeTween:Cancel()
			end)
			activeTween = nil
		end
	end

	local function teleportTo(position, cframe)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		rootPart.CFrame = cframe or CFrame.new(position)
		return true
	end

	local function tweenTo(position, epoch, deadline)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		local distance = (rootPart.Position - position).Magnitude
		local duration = math.max(0.05, distance / math.max(1, movement.tweenSpeed))
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
		activeTween = tween
		local finished = false
		local connection = tween.Completed:Connect(function()
			finished = true
		end)
		tween:Play()
		while not unloaded and not finished and epoch == movement.epoch and os.clock() < deadline do
			rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			task.wait()
		end
		connection:Disconnect()
		cancelTween()
		return finished
	end

	local function walkTo(position, epoch, deadline, arrival)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		controllerSet("Movement", "AutoRotate", true)
		local waypoints = nil
		if movement.pathfinding then
			waypoints = computePath(rootPart.Position, position)
		end
		local goals = {}
		if waypoints then
			for index = 2, #waypoints do
				table.insert(goals, waypoints[index])
			end
		end
		table.insert(goals, { Position = position, Action = Enum.PathWaypointAction.Walk })
		for _, waypoint in ipairs(goals) do
			local stepStart = os.clock()
			local lastPosition = rootPart.Position
			local lastCheck = os.clock()
			local isFinal = waypoint.Position == position
			while not unloaded and epoch == movement.epoch and os.clock() < deadline do
				local _, currentHumanoid, currentRoot = getCharacter()
				if currentRoot ~= rootPart or not currentHumanoid then
					controllerClear("Movement")
					return false
				end
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					currentHumanoid.Jump = true
				end
				currentHumanoid:MoveTo(waypoint.Position)
				if flatDistance(rootPart.Position, waypoint.Position) <= (isFinal and arrival or 3) then
					break
				end
				if os.clock() - lastCheck >= 1 then
					if (rootPart.Position - lastPosition).Magnitude < 0.5 then
						currentHumanoid.Jump = true
					end
					lastPosition = rootPart.Position
					lastCheck = os.clock()
				end
				if os.clock() - stepStart > 8 then
					break
				end
				task.wait(0.1)
			end
			if unloaded or epoch ~= movement.epoch or os.clock() >= deadline then
				break
			end
		end
		local _, finalHumanoid, finalRoot = getCharacter()
		local reached = false
		if finalHumanoid and finalRoot then
			reached = flatDistance(finalRoot.Position, position) <= arrival + 1
			finalHumanoid:MoveTo(finalRoot.Position)
		end
		controllerClear("Movement")
		return reached
	end

	local function moveTo(position, options)
		options = options or {}
		local method = options.method or movement.method
		local epoch = options.epoch or movement.epoch
		local arrival = options.arrival or movement.arrival
		local deadline = os.clock() + (options.timeout or movement.timeout)
		if typeof(position) ~= "Vector3" or not getCharacter() then
			return false
		end
		local reached = false
		if method == "Teleport" then
			reached = teleportTo(position, options.cframe)
		elseif method == "Tween" then
			reached = tweenTo(position, epoch, deadline)
		else
			reached = walkTo(position, epoch, deadline, arrival)
		end
		return reached and epoch == movement.epoch
	end

	local function showMarker(position)
		if not movement.marker or unloaded then
			return
		end
		if not markerPart or not markerPart.Parent then
			markerPart = Instance.new("Part")
			markerPart.Name = "AJ_DestinationMarker"
			markerPart.Shape = Enum.PartType.Ball
			markerPart.Size = Vector3.new(1.5, 1.5, 1.5)
			markerPart.Anchored = true
			markerPart.CanCollide = false
			markerPart.CanQuery = false
			markerPart.CanTouch = false
			markerPart.Material = Enum.Material.Neon
			markerPart.Color = Color3.fromRGB(255, 200, 40)
			markerPart.Parent = Workspace
		end
		markerPart.Position = position
		markerPart.Transparency = 0.2
		markerHideAt = os.clock() + 6
	end

	local function hideMarker()
		if markerPart then
			markerPart.Transparency = 1
		end
	end

	local movementOwners = { "AutoStage", "AutoHatch" }
	local masterIncluded = { AutoClick = true, AutoRebirth = true, EquipPets = true, EquipGear = true, FreeReward = true, AutoBoss = true, AutoStage = true }

	local function loopWanted(name)
		if enabled[name] == true then
			return true
		end
		return enabled.Master == true and masterIncluded[name] == true
	end

	local function isBusy()
		if scheduler.current or #scheduler.queue > 0 then
			return true
		end
		for _, name in ipairs(movementOwners) do
			if loopWanted(name) then
				return true
			end
		end
		return false
	end

	local function nextJob()
		local best = nil
		for _, job in ipairs(scheduler.queue) do
			if not best or job.priority > best.priority or (job.priority == best.priority and (scheduler.served[job.owner] or 0) < (scheduler.served[best.owner] or 0)) then
				best = job
			end
		end
		return best
	end

	local function schedule(job)
		if unloaded then
			return
		end
		local key = job.owner .. "|" .. tostring(job.target or "")
		if scheduler.current and scheduler.current.key == key then
			return
		end
		for index = #scheduler.queue, 1, -1 do
			local queued = scheduler.queue[index]
			if queued.key == key or (job.owner == "ManualClick" and queued.owner == "ManualClick") then
				table.remove(scheduler.queue, index)
			end
		end
		job.key = key
		if job.keep then
			scheduler.discardOrigin = true
		end
		table.insert(scheduler.queue, job)
		if scheduler.current and job.priority > scheduler.current.priority then
			movement.epoch = movement.epoch + 1
		end
	end

	local function cancelMovement()
		movement.epoch = movement.epoch + 1
		table.clear(scheduler.queue)
		cancelTween()
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
		controllerClear("Movement")
		hideMarker()
	end

	local function schedulerStep()
		local busy = isBusy()
		if busy and not scheduler.busy then
			scheduler.busy = true
			scheduler.discardOrigin = false
			local _, _, rootPart = getCharacter()
			scheduler.origin = rootPart and rootPart.CFrame or nil
		elseif not busy and scheduler.busy then
			scheduler.busy = false
			local origin = scheduler.origin
			scheduler.origin = nil
			if origin and not scheduler.discardOrigin then
				moveTo(origin.Position, { method = "Teleport", cframe = origin })
			end
			scheduler.discardOrigin = false
		end
		if scheduler.current then
			return
		end
		local job = nextJob()
		if not job then
			return
		end
		for index, queued in ipairs(scheduler.queue) do
			if queued == job then
				table.remove(scheduler.queue, index)
				break
			end
		end
		scheduler.counter = scheduler.counter + 1
		scheduler.served[job.owner] = scheduler.counter
		scheduler.current = job
		local epoch = movement.epoch
		pcall(job.run, epoch)
		scheduler.current = nil
	end

	local function standPosition(position)
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return position
		end
		return position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
	end

	local function clickDestination(input, processed)
		if processed or unloaded or not movement.clickEnabled then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local char, humanoid, rootPart = getCharacter()
		local camera = Workspace.CurrentCamera
		if not char or not camera then
			return
		end
		local screen = input.UserInputType == Enum.UserInputType.Touch and Vector2.new(input.Position.X, input.Position.Y) or UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(screen.X, screen.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char }
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result then
			if os.clock() - noDestinationAt > 2 then
				noDestinationAt = os.clock()
				notify("Click Destination", "No destination under the cursor")
			end
			return
		end
		local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		showMarker(destination)
		schedule({
			owner = "ManualClick",
			priority = GameData.Inferred.Priority.ManualClick,
			target = tostring(destination),
			keep = true,
			run = function(epoch)
				moveTo(destination, { epoch = epoch })
				hideMarker()
			end
		})
	end


	local S = GameData.Stages
	local A = GameData.Attributes
	local P = GameData.Inferred.Priority
	local TaijutsuConfig = GameData.TaijutsuConfig
	local R = stageRuntime

	local mobIds = setmetatable({}, { __mode = "k" })
	local mobCounter = 0

	local function mobId(model)
		if not mobIds[model] then
			mobCounter = mobCounter + 1
			mobIds[model] = mobCounter
		end
		return mobIds[model]
	end

	local function bindMobFolder(folder)
		if mobs.folder == folder then
			return
		end
		for _, connection in ipairs(mobFolderConns) do
			connection:Disconnect()
		end
		table.clear(mobFolderConns)
		table.clear(mobs.set)
		mobs.folder = folder
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("Model") then
				mobs.set[child] = true
			end
		end
		table.insert(mobFolderConns, folder.ChildAdded:Connect(function(child)
			if child:IsA("Model") then
				mobs.set[child] = true
			end
		end))
		table.insert(mobFolderConns, folder.ChildRemoved:Connect(function(child)
			mobs.set[child] = nil
			mobs.blacklist[child] = nil
		end))
	end

	do
		local existing = Workspace:FindFirstChild(S.EnemyFolder)
		if existing then
			bindMobFolder(existing)
		end
		table.insert(connections, Workspace.ChildAdded:Connect(function(child)
			if child.Name == S.EnemyFolder then
				bindMobFolder(child)
			end
		end))
	end

	local function mobAlive(model)
		if not model.Parent then
			return false
		end
		if tonumber(model:GetAttribute(S.OwnerAttribute)) ~= player.UserId then
			return false
		end
		if model:GetAttribute(S.DespawningAttribute) or model:GetAttribute(S.DeadAtAttribute) then
			return false
		end
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		return humanoid ~= nil and humanoid.Health > 0
	end

	local function livingMobs()
		local list = {}
		local now = os.clock()
		for model in pairs(mobs.set) do
			if mobAlive(model) and (mobs.blacklist[model] or 0) < now then
				table.insert(list, model)
			end
		end
		return list
	end

	local function mobHealth(model)
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		return humanoid and humanoid.Health or 0
	end

	local function isBoss(model)
		if model:GetAttribute(S.MiniBossAttribute) == true then
			return true
		end
		local template = model:GetAttribute(S.TemplateAttribute)
		return type(template) == "string" and string.sub(template, 1, 4) == "Boss"
	end

	local function sortMobs(list, origin)
		local mode = settings.targetPriority
		local function distance(model)
			local position = positionOf(model)
			return position and flatDistance(origin, position) or math.huge
		end
		table.sort(list, function(first, second)
			if mode == "Lowest Health" then
				local a, b = mobHealth(first), mobHealth(second)
				if a ~= b then
					return a < b
				end
			elseif mode == "Highest Health" then
				local a, b = mobHealth(first), mobHealth(second)
				if a ~= b then
					return a > b
				end
			elseif mode == "Bosses First" then
				local a, b = isBoss(first), isBoss(second)
				if a ~= b then
					return a
				end
			end
			return distance(first) < distance(second)
		end)
	end

	local function autoAction()
		local scripts = player:FindFirstChild("PlayerScripts")
		local client = scripts and scripts:FindFirstChild("TaijutsuClient")
		local action = client and client:FindFirstChild("AutoAction")
		if action and action:IsA("BindableEvent") then
			return action
		end
		return nil
	end

	local function attackOnce()
		local action = autoAction()
		if action then
			pcall(function()
				action:Fire("Attack")
			end)
			return true
		end
		if os.clock() < R.nextHitAt then
			return false
		end
		R.comboIndex = R.comboIndex % 4 + 1
		local ok = send("TaijutsuHit", "Hit", R.comboIndex)
		R.nextHitAt = os.clock() + (R.comboIndex == 4 and TaijutsuConfig.FinisherRest or TaijutsuConfig.ComboWindow)
		return ok
	end

	local function dropOwner(owner)
		for index = #scheduler.queue, 1, -1 do
			if scheduler.queue[index].owner == owner then
				table.remove(scheduler.queue, index)
			end
		end
	end

	local function nearPosition(position, target, extra)
		return flatDistance(position, target) <= movement.arrival + (extra or 3) and math.abs(position.Y - target.Y) < 15
	end

	local function winPartOf(model)
		local doubled = player:GetAttribute(S.DoubleWinsAttribute) == true
		local order = doubled and { S.WinFolders[2], S.WinFolders[1] } or { S.WinFolders[1], S.WinFolders[2] }
		for _, name in ipairs(order) do
			local folder = model:FindFirstChild(name)
			local part = folder and folder:FindFirstChild(S.WinPart)
			if part then
				return part
			end
		end
		return nil
	end

	local function winJob(stage, priority, owner)
		local model = stageModel(stage)
		local part = model and winPartOf(model)
		if not part then
			R.status = "Win pad not found for stage " .. stage
			return false
		end
		schedule({
			owner = owner,
			priority = priority,
			target = "win" .. stage,
			run = function(epoch)
				local startAt = winConfirmedAt
				local position = positionOf(part)
				if not position then
					return
				end
				local height = part:IsA("BasePart") and part.Size.Y / 2 or 0
				moveTo(standPosition(position + Vector3.new(0, height, 0)), { epoch = epoch })
				local _, _, rootPart = getCharacter()
				if rootPart and part:IsA("BasePart") and typeof(firetouchinterest) == "function" then
					pcall(function()
						firetouchinterest(rootPart, part, 0)
						firetouchinterest(rootPart, part, 1)
					end)
				end
				local waitUntil = os.clock() + GameData.Inferred.WinWaitSeconds
				while not unloaded and epoch == movement.epoch and winConfirmedAt <= startAt and os.clock() < waitUntil do
					task.wait(0.1)
				end
			end
		})
		return true
	end

	local function autoPick(world)
		local first = Formulas.FirstStage(world)
		local last = Formulas.LastStage(world)
		for stage = first, last do
			local state = stageState(stage)
			if state == S.ActiveValue then
				return stage
			end
			if state ~= S.ClearedValue then
				return stage
			end
		end
		return last
	end

	local function pickStartStage(world)
		if settings.startStage ~= "Auto" and not R.usedStart then
			R.usedStart = true
			local number = tonumber(string.match(settings.startStage, "%d+"))
			if number and number >= 1 and number <= S.Total then
				return number
			end
		end
		return autoPick(world)
	end

	local function enterJob(stage, position, tag)
		schedule({
			owner = "Stage",
			priority = P.Stage,
			target = tag .. stage,
			run = function(epoch)
				moveTo(standPosition(position), { epoch = epoch })
			end
		})
	end

	local function handleCleared(stage)
		local nextStage = Formulas.NextStage(stage)
		local chakra = stat("nChakra")
		local note = "Cleared stage " .. stage
		if settings.autoAdvance then
			if nextStage then
				local need = Formulas.DisplayChakra(nextStage)
				if need and chakra >= need then
					R.current = nextStage
					R.clearTicks = 0
					R.status = "Advancing to stage " .. nextStage
					return
				end
				note = note .. ": stage " .. nextStage .. " needs " .. commas(need or 0) .. " chakra"
			else
				local nextWorld = Formulas.WorldOf(stage) + 1
				if nextWorld <= S.Worlds and worldUnlocked(nextWorld) then
					local first = Formulas.FirstStage(nextWorld)
					local need = Formulas.DisplayChakra(first)
					if need and chakra >= need then
						R.current = first
						R.clearTicks = 0
						R.status = "Advancing to World " .. nextWorld
						return
					end
					note = note .. ": World " .. nextWorld .. " needs " .. commas(need or 0) .. " chakra"
				end
			end
		end
		if settings.loopLast then
			if winConfirmedAt > R.lastWinJobAt or os.clock() - R.lastWinJobAt > 6 then
				R.lastWinJobAt = os.clock()
				R.winStage = stage
				winJob(stage, P.Stage, "Stage")
				R.status = note .. " | using win pad"
			else
				R.status = note .. " | waiting for win teleport"
			end
		else
			R.status = note .. " | idle"
		end
	end

	local function stageTick()
		if R.finishPause then
			R.status = "Paused after finish: " .. R.finishReason
			return
		end
		local _, _, root = getCharacter()
		if not root then
			R.status = "Waiting for character"
			return
		end
		local world = currentWorld()
		if R.winStage and winConfirmedAt > R.lastWinJobAt then
			R.current = R.winStage
			R.winStage = nil
			R.direct = true
			R.directAt = os.clock()
			R.clearTicks = 0
			R.waitStartAt = nil
		end
		if not R.current then
			R.current = pickStartStage(world)
		end
		local targetWorld = Formulas.WorldOf(R.current)
		if targetWorld ~= world then
			if not worldUnlocked(targetWorld) then
				R.status = "World " .. targetWorld .. " is locked"
				return
			end
			R.status = "Teleporting to World " .. targetWorld
			send("TeleportWorld", targetWorld)
			return
		end
		local stage = R.current
		local model = stageModel(stage)
		if not model then
			R.status = "Stage " .. stage .. " model not found"
			return
		end
		local state = stageState(stage)
		local alive = livingMobs()
		R.mobCount = #alive
		if state == S.ClearedValue then
			R.clearTicks = R.clearTicks + 1
			if R.clearTicks >= GameData.Inferred.ClearConfirmTicks then
				handleCleared(stage)
			else
				R.status = "Confirming clear of stage " .. stage
			end
			return
		end
		R.clearTicks = 0
		local spawn = positionOf(model:FindFirstChild(S.SpawnChild))
		if state ~= S.ActiveValue then
			if spawn and not nearPosition(root.Position, spawn) then
				R.waitStartAt = nil
				R.status = "Entering stage " .. stage
				enterJob(stage, spawn, "enter")
				return
			end
			R.waitStartAt = R.waitStartAt or os.clock()
			R.status = "Waiting for stage " .. stage .. " to start"
			if R.direct and os.clock() - R.directAt > 8 then
				R.direct = false
				R.current = Formulas.FirstStage(Formulas.WorldOf(stage))
				R.waitStartAt = nil
				R.status = "Direct re-entry refused, restarting from the first stage"
				return
			end
			if os.clock() - R.waitStartAt > GameData.Inferred.StageEnterWaitSeconds then
				local trigger = positionOf(model:FindFirstChild(S.TriggerChild))
				if trigger then
					enterJob(stage, trigger, "trigger")
				end
			end
			return
		end
		R.waitStartAt = nil
		R.direct = false
		if #alive == 0 then
			R.target = nil
			R.engaged = nil
			R.status = "Stage " .. stage .. ": waiting for enemies"
			if spawn and flatDistance(root.Position, spawn) > 40 then
				enterJob(stage, spawn, "return")
			end
			return
		end
		sortMobs(alive, root.Position)
		local target = alive[1]
		local targetPosition = positionOf(target)
		if not targetPosition then
			return
		end
		R.target = target
		if R.engaged ~= target then
			R.engaged = target
			R.engagedAt = os.clock()
		end
		if os.clock() - R.engagedAt > settings.mobTimeout then
			mobs.blacklist[target] = os.clock() + GameData.Inferred.MobBlacklistSeconds
			R.engaged = nil
			R.status = "Skipped a stuck enemy"
			return
		end
		local distance = flatDistance(root.Position, targetPosition)
		if distance <= settings.attackRange then
			R.status = "Stage " .. stage .. ": attacking " .. target.Name .. " (" .. #alive .. " left)"
			attackOnce()
		elseif settings.killAll then
			R.status = "Stage " .. stage .. ": chasing " .. target.Name .. " (" .. #alive .. " left)"
			local offset = Vector3.new(root.Position.X - targetPosition.X, 0, root.Position.Z - targetPosition.Z)
			offset = offset.Magnitude > 0.1 and offset.Unit or Vector3.new(1, 0, 0)
			local stand = targetPosition + offset * math.max(1, settings.attackRange - 1)
			schedule({
				owner = "Stage",
				priority = P.Stage,
				target = "mob" .. mobId(target),
				run = function(epoch)
					moveTo(standPosition(stand), { epoch = epoch })
				end
			})
		else
			R.status = "Stage " .. stage .. ": no enemy in range"
		end
	end

	local loops = {}

	local function wantedNow(name)
		local spec = loops[name]
		if spec and spec.want then
			return spec.want()
		end
		return loopWanted(name)
	end

	local function syncLoops()
		for name, spec in pairs(loops) do
			local want = wantedNow(name)
			if want ~= (loopOn[name] == true) then
				loopOn[name] = want
				setLoop(name, function()
					return wantedNow(name)
				end, spec.interval, spec.run)
			end
		end
	end

	local function setAutomation(name, value)
		enabled[name] = value and true or false
		if name == "AutoStage" and not value then
			R.current = nil
			R.usedStart = false
			R.engaged = nil
			R.target = nil
			R.winStage = nil
			R.direct = false
			R.status = "Idle"
			dropOwner("Stage")
		end
		syncLoops()
	end

	local function runFinish(reason)
		if R.finishPause then
			return
		end
		R.finishPause = true
		R.finishReason = reason
		for index = #scheduler.queue, 1, -1 do
			if scheduler.queue[index].priority < P.Emergency then
				table.remove(scheduler.queue, index)
			end
		end
		local action = settings.finishAction
		if action == "Win Pad" then
			local stage = R.current
			if not (stage and stageState(stage) == S.ClearedValue and winJob(stage, P.Emergency, "Finish")) then
				action = "Return To Lobby"
			end
		end
		if action == "Retreat To Safe Spot" then
			schedule({
				owner = "Finish",
				priority = P.Emergency,
				target = "retreat",
				run = function(epoch)
					local position = spawnPathPosition(currentWorld())
					if position then
						moveTo(position, { method = "Teleport", epoch = epoch })
					end
				end
			})
		elseif action == "Return To Lobby" then
			schedule({
				owner = "Finish",
				priority = P.Emergency,
				target = "lobby",
				run = function()
					send("TeleportWorld", currentWorld())
				end
			})
		end
		notify("Auto Finish", reason .. " | " .. action)
		if not settings.resumeAfter then
			R.finishPause = false
			task.defer(function()
				for _, name in ipairs({ "AutoStage", "Master" }) do
					if toggles[name] then
						pcall(function()
							toggles[name].Set(false)
						end)
					end
				end
			end)
		end
		syncLoops()
	end

	local function healthWatch()
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		if not (healthDirty or R.finishPause) then
			return
		end
		healthDirty = false
		local percent = humanoid.Health / math.max(humanoid.MaxHealth, 1) * 100
		if R.finishPause then
			if percent >= settings.resumePercent then
				R.finishPause = false
				R.current = nil
				R.usedStart = false
				notify("Auto Finish", "Resuming at " .. string.format("%.0f", percent) .. "% health")
				syncLoops()
			end
			return
		end
		if enabled.AutoFinish and (100 - percent) >= settings.finishTrigger then
			runFinish("Lost " .. string.format("%.0f", 100 - percent) .. "% health")
		end
	end

	local function bindHealth()
		if healthConn then
			healthConn:Disconnect()
			healthConn = nil
		end
		local _, humanoid = getCharacter()
		if humanoid then
			healthConn = humanoid.HealthChanged:Connect(function()
				healthDirty = true
			end)
			healthDirty = true
		end
	end

	local function rebirthCount()
		local value = stat("nRebirth")
		if value == 0 then
			value = tonumber(player:GetAttribute(A.Rebirth)) or 0
		end
		return value
	end

	local function rebirthReady()
		return stat("Level") >= Formulas.RebirthRequiredLevel(rebirthCount())
	end

	local function stepClick()
		if player:GetAttribute(A.Cutscene) == true or player:GetAttribute(A.AutoClick) == true then
			return
		end
		send("Click")
	end

	local function stepSkill()
		local action = autoAction()
		if action then
			pcall(function()
				action:Fire("Skill")
			end)
		else
			notifyOnce("noSkillAction", "Auto Skill", "Taijutsu action bridge not found")
		end
	end

	local function stepRebirth()
		if rebirthReady() then
			send("Rebirth", "Rebirth")
		end
	end

	local function stepEquipPets()
		send("PetEquipBest", "EquipBest")
	end

	local function stepEquipGear()
		send("GearEquipBest", "EquipBest")
	end

	local freeRewardBlocked = false

	local function stepFreeReward()
		if freeRewardBlocked or player:GetAttribute(A.FreeRewardClaimed) == true then
			return
		end
		local ok, result = send("FreeReward")
		if ok and type(result) == "table" then
			local reason = result.reason or result[2]
			if reason == "NotInGroup" then
				freeRewardBlocked = true
				notifyOnce("freeRewardGroup", "Free Reward", "Not in the required group")
			end
		end
	end

	local bossJoined = false

	local function stepBoss()
		local remote = remotes.BossJoin
		if not remote then
			return
		end
		if remote:GetAttribute("State") == "Countdown" then
			if not bossJoined then
				bossJoined = true
				send("BossJoin", "Join")
			end
		else
			bossJoined = false
		end
	end

	local eggOrder = {}
	local eggLabels = {}
	for key, def in pairs(GameData.EggConfig.Eggs) do
		if def.Currency == GameData.Eggs.Currency then
			table.insert(eggOrder, key)
		end
	end
	table.sort(eggOrder, function(first, second)
		return GameData.EggConfig.Eggs[first].Price < GameData.EggConfig.Eggs[second].Price
	end)
	local eggOptions = {}
	for _, key in ipairs(eggOrder) do
		local label = GameData.EggConfig.Eggs[key].DisplayName
		eggLabels[label] = key
		table.insert(eggOptions, label)
	end
	settings.egg = eggOrder[1]

	local eggPositionCache = {}

	local function eggPosition(key)
		local cached = eggPositionCache[key]
		if cached and cached.Parent then
			return positionOf(cached)
		end
		local map = Workspace:FindFirstChild("Map")
		if not map then
			return nil
		end
		for _, world in ipairs(map:GetChildren()) do
			local node = resolve(world, GameData.Eggs.Folder[1], GameData.Eggs.Folder[2], key)
			if node then
				local model = node:FindFirstChild(GameData.Eggs.Model) or node
				eggPositionCache[key] = model
				return positionOf(model)
			end
		end
		return nil
	end

	local hatchStatus = "Idle"

	local function hatchOnce(count)
		local def = GameData.EggConfig.Eggs[settings.egg]
		if not def then
			hatchStatus = "No egg selected"
			return false
		end
		local amount = count
		if amount == 3 and player:GetAttribute(GameData.Eggs.TripleAttribute) ~= true then
			amount = 1
		end
		local wins = stat("nWins")
		if wins < def.Price * amount then
			if amount > 1 and wins >= def.Price then
				amount = 1
			else
				hatchStatus = "Need " .. commas(def.Price * amount) .. " wins, have " .. commas(wins)
				return false
			end
		end
		local ok, result, reason = send("Hatch", "Hatch", settings.egg, amount)
		if not ok then
			return false
		end
		if result == false or result == nil then
			hatchStatus = "Server refused: " .. tostring(reason)
			return false
		end
		hatchStatus = "Hatched " .. def.DisplayName .. " x" .. amount
		return true
	end

	local function stepHatch()
		local def = GameData.EggConfig.Eggs[settings.egg]
		if not def then
			hatchStatus = "No egg selected"
			return
		end
		local position = eggPosition(settings.egg)
		if not position then
			hatchStatus = "Egg not found in workspace"
			return
		end
		local _, _, root = getCharacter()
		if not root then
			return
		end
		if flatDistance(root.Position, position) > GameData.EggConfig.OpenDistance or math.abs(root.Position.Y - position.Y) >= 20 then
			hatchStatus = "Moving to " .. def.DisplayName
			schedule({
				owner = "Hatch",
				priority = P.Hatch,
				target = "egg" .. settings.egg,
				run = function(epoch)
					moveTo(standPosition(position), { epoch = epoch })
				end
			})
			return
		end
		hatchOnce(tonumber(settings.hatchAmount) or 1)
	end

	local function applyAutoDelete()
		local def = GameData.EggConfig.Eggs[settings.egg]
		local minimum = Formulas.RarityIndex(settings.minRarity)
		if not def or not minimum then
			return
		end
		for index, pet in ipairs(def.Pets) do
			local rarityIndex = Formulas.RarityIndex(Formulas.PetRarity(def, index))
			send("SetAutoDelete", "SetAutoDelete", pet.Pet, rarityIndex ~= nil and rarityIndex < minimum)
			task.wait(RemoteSchema.SetAutoDelete.minInterval + 0.05)
		end
		notify("Auto Delete", "Applied below " .. settings.minRarity .. " for " .. def.DisplayName)
	end

	loops.AutoClick = {
		interval = function()
			return math.max(settings.clickInterval, RemoteSchema.Click.minInterval)
		end,
		run = stepClick
	}
	loops.AutoSkill = {
		interval = function()
			return settings.skillInterval
		end,
		run = stepSkill
	}
	loops.AutoRebirth = {
		interval = function()
			return 1.5
		end,
		run = stepRebirth
	}
	loops.EquipPets = {
		interval = function()
			return 10
		end,
		run = stepEquipPets
	}
	loops.EquipGear = {
		interval = function()
			return 10
		end,
		run = stepEquipGear
	}
	loops.FreeReward = {
		interval = function()
			return 5
		end,
		run = stepFreeReward
	}
	loops.AutoBoss = {
		interval = function()
			return 1
		end,
		run = stepBoss
	}
	loops.AutoStage = {
		interval = function()
			return GameData.Inferred.StageTickSeconds
		end,
		run = stageTick
	}
	loops.AutoHatch = {
		interval = function()
			return GameData.EggConfig.AutoHatchDelay
		end,
		run = stepHatch
	}
	loops.HealthWatch = {
		want = function()
			return enabled.AutoFinish == true or R.finishPause
		end,
		interval = function()
			return GameData.Inferred.HealthWatchSeconds
		end,
		run = healthWatch
	}

	local function stopAll()
		for name, toggle in pairs(toggles) do
			pcall(function()
				toggle.Set(false)
			end)
			enabled[name] = false
		end
		enabled.Master = false
		for name in pairs(loops) do
			generation[name] = (generation[name] or 0) + 1
			loopOn[name] = false
		end
		R.current = nil
		R.usedStart = false
		R.finishPause = false
		R.engaged = nil
		R.target = nil
		R.status = "Idle"
		cancelMovement()
		controller.requests = {}
		applyController()
		hatchStatus = "Idle"
	end


	local function debounced(name, action)
		return function()
			if buttonBusy[name] then
				return
			end
			buttonBusy[name] = true
			task.spawn(function()
				pcall(action)
				task.wait(0.6)
				buttonBusy[name] = false
			end)
		end
	end

	local function confirm(title, message, action)
		local payload = {
			Title = title,
			Message = message,
			ConfirmText = "Confirm",
			CancelText = "Cancel",
			OnConfirm = function()
				task.spawn(action)
			end,
			OnCancel = function() end
		}
		local ok = pcall(function()
			Gui:ConfirmationAction(payload)
		end)
		if not ok then
			pcall(function()
				Window:ConfirmationAction(payload)
			end)
		end
	end

	local function section(tab, name, description)
		local ok = pcall(function()
			tab:CreateSection(name)
		end)
		if not ok then
			pcall(function()
				tab:CreateSection({ Name = name, Description = description, Expanded = true })
			end)
		end
	end

	local function paragraph(tab, title, description)
		local first, _, third, fourth = tab:CreateParagraph({ Title = title, Content = "No data", Description = description })
		local handle = { label = nil, controller = nil }
		if typeof(third) == "Instance" then
			handle.label = third
		end
		if type(fourth) == "table" then
			handle.controller = fourth
		elseif type(first) == "table" then
			handle.controller = first
		end
		return handle
	end

	local function setParagraph(target, text)
		if not target then
			return
		end
		local controllerObject = target.controller
		if controllerObject then
			if controllerObject.SetContent then
				pcall(controllerObject.SetContent, controllerObject, text)
				return
			elseif controllerObject.Set then
				pcall(controllerObject.Set, controllerObject, nil, text)
				return
			end
		end
		if target.label and target.label.Parent then
			target.label.Text = text
		end
	end

	local function addToggle(tab, name, title, description, default, callback)
		toggles[name] = tab:CreateToggle({ Name = title, Description = description, Flag = "AJ_" .. name, CurrentValue = default, Callback = callback })
	end

	local function addAutomation(tab, name, title, description)
		addToggle(tab, name, title, description, false, function(value)
			setAutomation(name, value)
		end)
	end

	local function applyGamepass(key, attribute, value)
		if value == false and settings.gamepass[key] ~= true then
			return
		end
		if value and player:GetAttribute(attribute) ~= true then
			notify("Gamepass", "Requires the matching gamepass")
			return
		end
		settings.gamepass[key] = value
		send(key, value)
	end

	local function destinationOptions()
		local options = {}
		for world = 1, S.Worlds do
			table.insert(options, "World " .. world .. " Spawn")
		end
		for _, label in ipairs(eggOptions) do
			table.insert(options, "Egg: " .. label)
		end
		local world = currentWorld()
		for stage = Formulas.FirstStage(world), Formulas.LastStage(world) do
			table.insert(options, "Stage " .. stage .. " Spawn")
		end
		return options
	end

	local function destinationPosition(label)
		local world = string.match(label, "^World (%d+) Spawn$")
		if world then
			return spawnPathPosition(tonumber(world))
		end
		local egg = string.match(label, "^Egg: (.+)$")
		if egg then
			local key = eggLabels[egg]
			return key and eggPosition(key) or nil
		end
		local stage = string.match(label, "^Stage (%d+) Spawn$")
		if stage then
			local model = stageModel(tonumber(stage))
			return model and positionOf(model:FindFirstChild(S.SpawnChild)) or nil
		end
		return nil
	end

	local statisticsTab = Window:CreateTab("Statistics", 4483362458)
	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	local stagesTab = Window:CreateTab("Stages", 4483362458)
	local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
	local shopTab = Window:CreateTab("Shop and Eggs", 4483362458)
	local rewardsTab = Window:CreateTab("Rewards", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	local leaderParagraph = paragraph(statisticsTab, "Leaderstats", "Live leaderstats values")
	local attributeParagraph = paragraph(statisticsTab, "Player Attributes", "Live player attributes")

	section(farmTab, "Clicking", "Chakra from clicks")
	addAutomation(farmTab, "AutoClick", "Auto Click", "Sends the click request repeatedly. Pauses during cutscenes")
	farmTab:CreateSlider({ Name = "Click Interval", Description = "Seconds between clicks. The game limits clicks to about 15 per second", Range = { 0.07, 1 }, Increment = 0.01, CurrentValue = 0.1, Suffix = "s", Flag = "AJ_ClickInterval", Callback = function(value)
		settings.clickInterval = value
	end })
	farmTab:CreateButton({ Name = "Toggle Server Auto Click", Description = "Switches the gamepass auto click on or off", Interact = "Toggle", Callback = debounced("serverAutoClick", function()
		if player:GetAttribute(A.HasAutoClick) ~= true then
			notify("Gamepass", "Requires the auto click gamepass")
			return
		end
		send("ToggleAutoClick")
	end) })
	section(farmTab, "Combat Helpers", "Uses the game's own attack routine")
	addAutomation(farmTab, "AutoSkill", "Auto Skill", "Triggers the taijutsu skill through the game's own action bridge")
	farmTab:CreateSlider({ Name = "Skill Interval", Description = "Seconds between skill triggers", Range = { 0.5, 10 }, Increment = 0.5, CurrentValue = 1.5, Suffix = "s", Flag = "AJ_SkillInterval", Callback = function(value)
		settings.skillInterval = value
	end })
	section(farmTab, "Gear and Pets", "Best loadout")
	addAutomation(farmTab, "EquipPets", "Auto Equip Best Pets", "Equips your best pets every few seconds")
	addAutomation(farmTab, "EquipGear", "Auto Equip Best Gear", "Equips your best gear every few seconds")
	section(farmTab, "Events", "Boss event")
	addAutomation(farmTab, "AutoBoss", "Auto Join Boss", "Joins the boss event during its countdown")
	section(farmTab, "Gamepass Features", "Server side toggles")
	addToggle(farmTab, "ServerAutoRebirth", "Server Auto Rebirth", "Turns on the gamepass auto rebirth. Requires the gamepass", false, function(value)
		applyGamepass("AutoRebirthToggle", A.HasAutoRebirth, value)
	end)
	addToggle(farmTab, "ServerAutoWins", "Server Auto Wins", "Turns on the gamepass auto wins. Requires the gamepass", false, function(value)
		applyGamepass("AutoWinsToggle", A.HasAutoWins, value)
	end)

	local stageStatusParagraph = nil
	section(stagesTab, "Automation", "Fights enemies and clears stages")
	addAutomation(stagesTab, "AutoStage", "Auto Stage", "Enters the stage, kills your enemies, confirms the clear and continues")
	addToggle(stagesTab, "KillAll", "Kill All Mobs", "On: chases every enemy. Off: only attacks enemies already in range", true, function(value)
		settings.killAll = value and true or false
	end)
	addToggle(stagesTab, "AutoAdvance", "Auto Advance", "Moves to the next stage or world when you have enough chakra", true, function(value)
		settings.autoAdvance = value and true or false
	end)
	addToggle(stagesTab, "LoopLast", "Loop Last Stage", "When you cannot advance, uses the win pad again and again", true, function(value)
		settings.loopLast = value and true or false
	end)
	local stageOptions = { "Auto" }
	for stage = 1, S.Total do
		table.insert(stageOptions, "Stage " .. stage)
	end
	stagesTab:CreateDropdown({ Name = "Starting Stage", Description = "Where Auto Stage begins. Auto picks the first stage you have not cleared", Options = stageOptions, CurrentOption = "Auto", Flag = "AJ_StartingStage", Callback = function(option)
		settings.startStage = option
		R.usedStart = false
		R.current = nil
	end })
	stagesTab:CreateDropdown({ Name = "Target Priority", Description = "Which enemy is attacked first", Options = S.TargetPriority, CurrentOption = "Nearest", Flag = "AJ_TargetPriority", Callback = function(option)
		settings.targetPriority = option
	end })
	stagesTab:CreateSlider({ Name = "Attack Range", Description = "Horizontal distance at which attacks start", Range = { 3, 12 }, Increment = 0.5, CurrentValue = 5.5, Suffix = " studs", Flag = "AJ_AttackRange", Callback = function(value)
		settings.attackRange = value
	end })
	stagesTab:CreateSlider({ Name = "Mob Timeout", Description = "Seconds before a stuck enemy is skipped", Range = { 5, 60 }, Increment = 1, CurrentValue = 20, Suffix = "s", Flag = "AJ_MobTimeout", Callback = function(value)
		settings.mobTimeout = value
	end })
	stageStatusParagraph = paragraph(stagesTab, "Stage Status", "Live stage automation state")
	section(stagesTab, "Auto Finish", "Leaves the fight when health drops")
	addToggle(stagesTab, "AutoFinish", "Auto Finish", "Leaves the stage when you lose too much health", false, function(value)
		enabled.AutoFinish = value and true or false
		if value then
			bindHealth()
		end
		syncLoops()
	end)
	stagesTab:CreateSlider({ Name = "Health Loss Trigger", Description = "Percent of max health lost that triggers the finish action", Range = { 5, 90 }, Increment = 1, CurrentValue = 20, Suffix = "%", Flag = "AJ_HealthLossTrigger", Callback = function(value)
		settings.finishTrigger = value
	end })
	stagesTab:CreateDropdown({ Name = "Finish Action", Description = "Win Pad needs a cleared stage. Retreat moves to the world spawn. Return To Lobby uses the world teleport", Options = S.Finish, CurrentOption = "Return To Lobby", Flag = "AJ_FinishAction", Callback = function(option)
		settings.finishAction = option
	end })
	addToggle(stagesTab, "ResumeAfterFinish", "Resume After Finish", "Continues Auto Stage once your health has recovered", true, function(value)
		settings.resumeAfter = value and true or false
	end)
	stagesTab:CreateSlider({ Name = "Resume Health Percent", Description = "Health percent needed before resuming", Range = { 10, 100 }, Increment = 5, CurrentValue = 100, Suffix = "%", Flag = "AJ_ResumePercent", Callback = function(value)
		settings.resumePercent = value
	end })
	stagesTab:CreateButton({ Name = "Finish Now", Description = "Runs the selected finish action immediately", Interact = "Finish", Callback = debounced("finishNow", function()
		runFinish("Manual finish")
	end) })

	section(progressTab, "Master", "Combined progression")
	addToggle(progressTab, "Master", "Auto Progress", "Runs click, rebirth, equip best, free reward, boss join and stage automation together, skipping nothing you already enabled", false, function(value)
		enabled.Master = value and true or false
		syncLoops()
	end)
	section(progressTab, "Rebirth", "Level progression")
	addAutomation(progressTab, "AutoRebirth", "Auto Rebirth", "Rebirths whenever your level reaches the requirement")
	progressTab:CreateButton({ Name = "Rebirth Now", Description = "Sends one rebirth request after confirmation", Interact = "Rebirth", Callback = debounced("rebirthNow", function()
		if not rebirthReady() then
			notify("Rebirth", "Level requirement not reached")
			return
		end
		confirm("Rebirth", "Rebirth now?", function()
			send("Rebirth", "Rebirth")
		end)
	end) })
	progressTab:CreateButton({ Name = "Prestige Now", Description = "Prestige is permanent. Requires the prestige ready state", Interact = "Prestige", Callback = debounced("prestigeNow", function()
		if player:GetAttribute(A.PrestigeReady) ~= true then
			notify("Prestige", "Not ready yet. Clear stage " .. GameData.PrestigeConfig.RequiredStage)
			return
		end
		confirm("Prestige", "Prestige now? This cannot be undone.", function()
			send("Prestige", "Prestige")
		end)
	end) })
	local goalParagraph = paragraph(progressTab, "Next Goal", "Computed from game formulas")

	shopTab:CreateDropdown({ Name = "Egg", Description = "Egg bought with wins", Options = eggOptions, CurrentOption = eggOptions[1], Flag = "AJ_Egg", Callback = function(option)
		settings.egg = eggLabels[option] or settings.egg
	end })
	shopTab:CreateDropdown({ Name = "Hatch Amount", Description = "Three at once needs the triple hatch gamepass", Options = GameData.Eggs.CountOptions, CurrentOption = "1", Flag = "AJ_HatchAmount", Callback = function(option)
		settings.hatchAmount = option
	end })
	addAutomation(shopTab, "AutoHatch", "Auto Hatch", "Walks to the egg and hatches it repeatedly")
	shopTab:CreateButton({ Name = "Hatch Once", Description = "Sends one hatch request for the selected egg", Interact = "Hatch", Callback = debounced("hatchOnce", function()
		hatchOnce(tonumber(settings.hatchAmount) or 1)
	end) })
	shopTab:CreateDropdown({ Name = "Minimum Rarity", Description = "Pets below this rarity are auto deleted when applied", Options = GameData.RarityOrder, CurrentOption = "Common", Flag = "AJ_MinRarity", Callback = function(option)
		settings.minRarity = option
	end })
	shopTab:CreateButton({ Name = "Apply Auto Delete Below Rarity", Description = "Sets the server auto delete for the selected egg's pets below Minimum Rarity", Interact = "Apply", Callback = debounced("applyDelete", function()
		confirm("Auto Delete", "Pets of the selected egg below " .. settings.minRarity .. " will be deleted when hatched.", function()
			applyAutoDelete()
		end)
	end) })
	local hatchParagraph = paragraph(shopTab, "Hatch Status", "Live hatch state")
	local auraOptions = { "None" }
	for _, name in ipairs(GameData.AuraConfig.Order) do
		table.insert(auraOptions, name)
	end
	shopTab:CreateDropdown({ Name = "Aura", Description = "Aura to equip. None unequips", Options = auraOptions, CurrentOption = "None", Flag = "AJ_Aura", Callback = function(option)
		settings.aura = option
	end })
	shopTab:CreateButton({ Name = "Equip Aura", Description = "Equips the selected aura. The server checks ownership", Interact = "Equip", Callback = debounced("equipAura", function()
		send("AuraEquip", "Equip", settings.aura == "None" and "" or settings.aura)
	end) })

	section(rewardsTab, "Claims", "Free rewards")
	addAutomation(rewardsTab, "FreeReward", "Auto Claim Free Reward", "Claims the free reward once if you qualify")
	rewardsTab:CreateButton({ Name = "Claim Free Reward", Description = "Sends one claim request", Interact = "Claim", Callback = debounced("freeReward", function()
		stepFreeReward()
	end) })
	rewardsTab:CreateButton({ Name = "Claim Offline Earnings", Description = "Sends the offline earnings claim", Interact = "Claim", Callback = debounced("offlineClaim", function()
		send("OfflineClaim", "Claim")
	end) })
	section(rewardsTab, "Codes", "Server validated")
	rewardsTab:CreateInput({ Name = "Code", Description = "Type a code, then press Redeem", PlaceholderText = "Code", CurrentValue = "", RemoveTextAfterFocusLost = false, Callback = function(text)
		settings.code = tostring(text or "")
	end })
	rewardsTab:CreateButton({ Name = "Redeem Code", Description = "The server decides whether the code is valid", Interact = "Redeem", Callback = debounced("redeem", function()
		if settings.code ~= "" then
			send("CodeRedeem", settings.code)
		else
			notify("Code", "Type a code first")
		end
	end) })

	section(teleportTab, "Movement", "How every movement is performed")
	teleportTab:CreateDropdown({ Name = "Movement Method", Description = "Teleport jumps, Tween glides, Click To Move walks", Options = { "Teleport", "Tween", "Click To Move" }, CurrentOption = "Teleport", Flag = "AJ_MoveMethod", Callback = function(option)
		movement.method = option
	end })
	teleportTab:CreateToggle({ Name = "Click Destination", Description = "Click or tap the world to move there", Flag = "AJ_ClickDestination", CurrentValue = false, Callback = function(value)
		movement.clickEnabled = value and true or false
	end })
	teleportTab:CreateToggle({ Name = "Show Destination Marker", Description = "Shows a marker at the click destination", Flag = "AJ_ShowMarker", CurrentValue = true, Callback = function(value)
		movement.marker = value and true or false
		if not value then
			hideMarker()
		end
	end })
	teleportTab:CreateToggle({ Name = "Use Pathfinding", Description = "Click To Move follows computed paths around obstacles", Flag = "AJ_UsePathfinding", CurrentValue = true, Callback = function(value)
		movement.pathfinding = value and true or false
	end })
	teleportTab:CreateSlider({ Name = "Tween Speed", Description = "Studs per second while tweening", Range = { 16, 300 }, Increment = 2, CurrentValue = 80, Flag = "AJ_TweenSpeed", Callback = function(value)
		movement.tweenSpeed = value
	end })
	teleportTab:CreateSlider({ Name = "Arrival Distance", Description = "How close counts as arrived", Range = { 1, 20 }, Increment = 1, CurrentValue = 4, Flag = "AJ_ArrivalDistance", Callback = function(value)
		movement.arrival = value
	end })
	teleportTab:CreateSlider({ Name = "Move Timeout", Description = "Seconds before a movement gives up", Range = { 3, 60 }, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = "AJ_MoveTimeout", Callback = function(value)
		movement.timeout = value
	end })
	section(teleportTab, "Destinations", "Worlds, eggs and stages")
	local initialDestinations = destinationOptions()
	settings.moveTarget = initialDestinations[1]
	local destinationDropdown = teleportTab:CreateDropdown({ Name = "Destination", Description = "World spawn, egg or stage spawn", Options = initialDestinations, CurrentOption = initialDestinations[1], Flag = "AJ_Destination", Callback = function(option)
		settings.moveTarget = option
	end })
	teleportTab:CreateButton({ Name = "Refresh Destinations", Description = "Reloads the destination list for the current world", Interact = "Refresh", Callback = debounced("refreshDestinations", function()
		local options = destinationOptions()
		destinationDropdown:Refresh(options, true)
		notify("Destinations", tostring(#options) .. " found")
	end) })
	teleportTab:CreateButton({ Name = "Move To Selected", Description = "Moves to the selected destination using the chosen method", Interact = "Move", Callback = debounced("moveSelected", function()
		local label = settings.moveTarget
		local position = label and destinationPosition(label)
		if not position then
			notify("Move", "Destination not found")
			return
		end
		local destination = standPosition(position)
		showMarker(destination)
		schedule({
			owner = "ManualMove",
			priority = P.ManualMove,
			target = label,
			keep = true,
			run = function(epoch)
				moveTo(destination, { epoch = epoch })
				hideMarker()
			end
		})
	end) })
	teleportTab:CreateButton({ Name = "Cancel Movement", Description = "Stops the current movement and clears queued ones", Interact = "Cancel", Callback = function()
		cancelMovement()
	end })

	local statusParagraph = paragraph(utilsTab, "Automation Status", "Running automations and movement")
	utilsTab:CreateToggle({ Name = "Anti AFK", Description = "Prevents the Roblox idle kick", Flag = "AJ_AntiAfk", CurrentValue = false, Callback = function(value)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if value and not unloaded then
			idleConn = player.Idled:Connect(function()
				pcall(function()
					local virtualUser = game:GetService("VirtualUser")
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end)
		end
	end })
	utilsTab:CreateButton({ Name = "Stop All Automation", Description = "Turns every automation off, including the master, and cancels movement", Interact = "Stop", Callback = function()
		stopAll()
		notify("Automation", "All automation stopped")
	end })

	section(experimentalTab, "Unverified", "Needs more data")
	for _, spec in ipairs({
		{ "Dash", "Dash request", "Dash" },
		{ "Jutsu Remote", "Jutsu request", "JutsuRemote" },
		{ "Chunin Exam", "Exam request", "ChuninExam" },
		{ "Minigame", "Minigame request", "Minigame" }
	}) do
		experimentalTab:CreateButton({ Name = spec[1], Description = spec[2] .. ". Unverified: needs more data", Interact = "Info", Callback = debounced("info" .. spec[3], function()
			send(spec[3])
		end) })
	end
	experimentalTab:CreateButton({ Name = "Training Spots", Description = "No world positions in the files. Unverified: needs more data", Interact = "Info", Callback = debounced("infoTraining", function()
		notify("Unverified", "Unverified: needs more data")
	end) })

	local function formatValue(value)
		local kind = typeof(value)
		if kind == "number" then
			return commas(value)
		end
		if kind == "table" or kind == "Instance" then
			return kind
		end
		return tostring(value)
	end

	local function sortedText(entries)
		local names = {}
		for name in pairs(entries) do
			table.insert(names, name)
		end
		table.sort(names)
		local output = {}
		for _, name in ipairs(names) do
			table.insert(output, name .. ": " .. entries[name])
		end
		return #output > 0 and table.concat(output, "\n") or "No data"
	end

	local function clearStatsConnections()
		for _, connection in ipairs(statsConnections) do
			connection:Disconnect()
		end
		table.clear(statsConnections)
	end

	local function watchLeaderstats(folder)
		clearStatsConnections()
		local function watch(valueObject)
			if valueObject:IsA("ValueBase") then
				table.insert(statsConnections, valueObject.Changed:Connect(markDirty))
			end
		end
		for _, valueObject in ipairs(folder:GetChildren()) do
			watch(valueObject)
		end
		table.insert(statsConnections, folder.ChildAdded:Connect(function(valueObject)
			watch(valueObject)
			markDirty()
		end))
		table.insert(statsConnections, folder.ChildRemoved:Connect(markDirty))
		markDirty()
	end

	table.insert(connections, player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			watchLeaderstats(child)
		end
		if child:IsA("ValueBase") then
			table.insert(connections, child.Changed:Connect(markDirty))
		end
		markDirty()
	end))
	table.insert(connections, player.ChildRemoved:Connect(markDirty))
	for _, child in ipairs(player:GetChildren()) do
		if child:IsA("ValueBase") then
			table.insert(connections, child.Changed:Connect(markDirty))
		end
	end
	table.insert(connections, player.AttributeChanged:Connect(markDirty))
	table.insert(connections, player:GetAttributeChangedSignal(S.WinConfirmAttribute):Connect(function()
		winConfirmedAt = os.clock()
	end))
	task.spawn(function()
		local folder = player:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			watchLeaderstats(folder)
		end
	end)

	local function refreshStatistics()
		if not statsDirty then
			return
		end
		statsDirty = false
		local stats = {}
		local folder = player:FindFirstChild("leaderstats")
		if folder then
			for _, valueObject in ipairs(folder:GetChildren()) do
				if valueObject:IsA("ValueBase") then
					stats[valueObject.Name] = formatValue(valueObject.Value)
				end
			end
		else
			for _, valueObject in ipairs(player:GetChildren()) do
				if valueObject:IsA("ValueBase") then
					stats[valueObject.Name] = formatValue(valueObject.Value)
				end
			end
		end
		local attributes = {}
		for name, value in pairs(player:GetAttributes()) do
			attributes[name] = formatValue(value)
		end
		setParagraph(leaderParagraph, sortedText(stats))
		setParagraph(attributeParagraph, sortedText(attributes))
	end

	local function goalText()
		local lines = {}
		local rebirths = rebirthCount()
		local level = stat("Level")
		local required = Formulas.RebirthRequiredLevel(rebirths)
		table.insert(lines, "Rebirth " .. (rebirths + 1) .. ": level " .. commas(level) .. " / " .. commas(required) .. " (remaining " .. commas(math.max(0, required - level)) .. ")")
		table.insert(lines, "Chakra multiplier: x" .. commas(Formulas.ChakraMultiplier(rebirths)) .. " now, x" .. commas(Formulas.ChakraMultiplier(rebirths + 1)) .. " after")
		table.insert(lines, "Cash multiplier: x" .. commas(Formulas.CashMultiplier(rebirths)) .. " now, x" .. commas(Formulas.CashMultiplier(rebirths + 1)) .. " after")
		local highest = 0
		for stage = 1, S.Total do
			if stageState(stage) == S.ClearedValue then
				highest = stage
			end
		end
		local chakra = stat("nChakra")
		local following = highest + 1
		if following <= S.Total then
			local need = Formulas.DisplayChakra(following)
			table.insert(lines, "Stage " .. following .. ": chakra " .. commas(chakra) .. " / " .. commas(need or 0) .. " (remaining " .. commas(math.max(0, (need or 0) - chakra)) .. ")")
		else
			table.insert(lines, "All stages cleared")
		end
		for world = 2, S.Worlds do
			if not worldUnlocked(world) then
				local entry = GameData.WorldConfig.Worlds[world]
				local parts = { "Stage " .. tostring(entry.RequiredStage) }
				if entry.RequiredChakra then
					table.insert(parts, commas(entry.RequiredChakra) .. " chakra")
				end
				if entry.RequiredPrestige then
					table.insert(parts, "prestige " .. entry.RequiredPrestige)
				end
				table.insert(lines, "World " .. world .. " unlock: " .. table.concat(parts, ", "))
				break
			end
		end
		if player:GetAttribute(A.PrestigeReady) == true then
			table.insert(lines, "Prestige is ready")
		else
			table.insert(lines, "Prestige: clear stage " .. GameData.PrestigeConfig.RequiredStage .. " (highest cleared " .. highest .. ")")
		end
		return table.concat(lines, "\n")
	end

	local function stageText()
		local lines = { "Status: " .. R.status }
		if R.current then
			local stage = R.current
			lines[#lines + 1] = "Stage " .. stage .. " in World " .. Formulas.WorldOf(stage) .. ": " .. tostring(stageState(stage) or "Not started")
			local alive = player:GetAttribute(string.format(S.AliveAttribute, stage))
			local total = player:GetAttribute(string.format(S.TotalAttribute, stage))
			if alive ~= nil or total ~= nil then
				lines[#lines + 1] = "Enemies: " .. tostring(alive or 0) .. " / " .. tostring(total or 0)
			end
			local need = Formulas.DisplayChakra(stage)
			if need then
				lines[#lines + 1] = "Recommended chakra: " .. commas(need) .. " (yours " .. commas(stat("nChakra")) .. ")"
			end
		end
		lines[#lines + 1] = "Tracked enemies: " .. R.mobCount
		if R.finishPause then
			lines[#lines + 1] = "Finish: " .. R.finishReason
		end
		return table.concat(lines, "\n")
	end

	local function refreshPanels()
		setParagraph(goalParagraph, goalText())
		setParagraph(stageStatusParagraph, stageText())
		setParagraph(hatchParagraph, hatchStatus)
		local running = {}
		for name, value in pairs(enabled) do
			if value then
				table.insert(running, name)
			end
		end
		table.sort(running)
		local current = scheduler.current and scheduler.current.owner or "Idle"
		setParagraph(statusParagraph, "Movement: " .. movement.method .. "\nJob: " .. current .. "\nQueued: " .. #scheduler.queue .. "\nRunning: " .. (#running > 0 and table.concat(running, ", ") or "None"))
	end

	local function alive()
		return not unloaded
	end

	setLoop("Scheduler", alive, function()
		return GameData.Inferred.SchedulerTickSeconds
	end, schedulerStep)
	setLoop("StatisticsRefresh", alive, function()
		return 0.75
	end, refreshStatistics)
	setLoop("PanelRefresh", alive, function()
		return 1
	end, refreshPanels)

	table.insert(connections, UserInputService.InputBegan:Connect(clickDestination))
	table.insert(connections, RunService.Heartbeat:Connect(function()
		if markerPart and markerPart.Transparency < 1 and os.clock() > markerHideAt then
			hideMarker()
		end
	end))
	table.insert(connections, player.CharacterAdded:Connect(function()
		movement.epoch = movement.epoch + 1
		controller.original = nil
		controller.humanoid = nil
		table.clear(scheduler.queue)
		task.defer(function()
			if not unloaded then
				task.wait(0.5)
				applyController()
				bindHealth()
			end
		end)
	end))
	bindHealth()

	local missingText = ""
	if #missingNames > 0 then
		missingText = ": " .. table.concat(missingNames, ", ", 1, math.min(3, #missingNames))
	end
	notify("Remote Check", tostring(foundCount) .. " found, " .. tostring(#missingNames) .. " missing" .. missingText)

	local function unload()
		unloaded = true
		movement.epoch = movement.epoch + 1
		bumpAll()
		for name in pairs(enabled) do
			enabled[name] = false
		end
		cancelTween()
		table.clear(scheduler.queue)
		controller.requests = {}
		applyController()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		for _, connection in ipairs(mobFolderConns) do
			connection:Disconnect()
		end
		table.clear(mobFolderConns)
		clearStatsConnections()
		if healthConn then
			healthConn:Disconnect()
			healthConn = nil
		end
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if markerPart then
			markerPart:Destroy()
			markerPart = nil
		end
	end

	return {
		Tabs = { statisticsTab, farmTab, stagesTab, progressTab, shopTab, rewardsTab, teleportTab, utilsTab, experimentalTab },
		Unload = unload
	}
end

return Framework