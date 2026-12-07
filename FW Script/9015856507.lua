local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	local PREFIX = "RS_"
	local TAB_ICON = 4483362458
	local JITTER = 0.05
	local connections = {}
	local generation = {}
	local toggleEntries = {}
	local notified = {}
	local lastFire = {}
	local resolvedRemotes = {}
	local buttonStamp = {}
	local statConnections = {}
	local antiAfkConnection = nil
	local leaderstatsFolder = nil
	local statisticsDirty = true
	local startClock = os.clock()

	local StatusLoops = {
		StatisticsRefresh = true,
		StatusRefresh = true,
	}

	local state = {
		selectedEgg = nil,
		hatchDelay = 1,
		claimDelay = 5,
		progressDelay = 1,
		spinDelay = 2,
		hatchPausedUntil = 0,
		spinPausedUntil = 0,
		masterActive = false,
		claimedPlaytime = {},
		dailyReadyAt = {},
	}

	local GameData = {}
	GameData.Clans = (function()
		local v1 = {
			["CreateCost"] = 250000,
			["CreateMinRebirths"] = 10,
			["MaxMembers"] = 20,
			["NameLength"] = nil,
			["TagLength"] = nil,
			["Points"] = nil,
			["WeeklyRewards"] = nil,
			["Emblems"] = nil,
			["EmblemColors"] = nil,
			["EmblemGlyph"] = nil,
			["EmblemStyles"] = nil,
			["TagColors"] = nil,
			["NameLength"] = { 3, 20 },
			["TagLength"] = { 3, 4 },
			["Points"] = {
				["Rebirths"] = 1,
				["BossKills"] = 25,
				["MaxPerPlayerWeek"] = 50000
			},
			["WeeklyRewards"] = {
				{ 1, 500000 },
				{ 3, 300000 },
				{ 10, 150000 }
			},
			["Emblems"] = {
				"clan_flame",
				"clan_skull",
				"clan_star",
				"clan_crown",
				"clan_lightning",
				"clan_snowflake",
				"clan_moon",
				"clan_scythe"
			},
			["EmblemColors"] = {
				["clan_flame"] = Color3.fromRGB(255, 120, 50),
				["clan_skull"] = Color3.fromRGB(200, 200, 210),
				["clan_star"] = Color3.fromRGB(255, 210, 60),
				["clan_crown"] = Color3.fromRGB(255, 190, 40),
				["clan_lightning"] = Color3.fromRGB(120, 200, 255),
				["clan_snowflake"] = Color3.fromRGB(170, 230, 255),
				["clan_moon"] = Color3.fromRGB(180, 140, 255),
				["clan_scythe"] = Color3.fromRGB(120, 255, 170)
			},
			["EmblemGlyph"] = {
				["clan_flame"] = "\240\159\148\165",
				["clan_skull"] = "\240\159\146\128",
				["clan_star"] = "\226\173\144",
				["clan_crown"] = "\240\159\145\145",
				["clan_lightning"] = "\226\154\161",
				["clan_snowflake"] = "\226\157\132\239\184\143",
				["clan_moon"] = "\240\159\140\153",
				["clan_scythe"] = "\226\154\148\239\184\143"
			},
			["EmblemStyles"] = {
				{
					["Id"] = "Gold",
					["Name"] = "Gold",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(255, 240, 120), Color3.fromRGB(255, 150, 0) }
				},
				{
					["Id"] = "Rainbow",
					["Name"] = "Rainbow",
					["Rainbow"] = true
				},
				{
					["Id"] = "Galaxy",
					["Name"] = "Galaxy",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(110, 210, 255), Color3.fromRGB(150, 60, 255), Color3.fromRGB(255, 90, 210) }
				}
			},
			["TagColors"] = {
				{
					["Id"] = "Gold",
					["Name"] = "Gold",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(255, 245, 150), Color3.fromRGB(255, 170, 0) }
				},
				{
					["Id"] = "Ice",
					["Name"] = "Ice",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(235, 250, 255), Color3.fromRGB(90, 190, 255) }
				},
				{
					["Id"] = "Lava",
					["Name"] = "Lava",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(255, 220, 90), Color3.fromRGB(255, 60, 20) }
				},
				{
					["Id"] = "Toxic",
					["Name"] = "Toxic",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(220, 255, 120), Color3.fromRGB(40, 200, 60) }
				},
				{
					["Id"] = "Galaxy",
					["Name"] = "Galaxy",
					["Colors"] = nil,
					["Colors"] = { Color3.fromRGB(120, 220, 255), Color3.fromRGB(170, 80, 255), Color3.fromRGB(255, 100, 220) }
				},
				{
					["Id"] = "Rainbow",
					["Name"] = "Rainbow",
					["Rainbow"] = true
				}
			}
		}
		return v1
	end)()
	GameData.Eggs = (function()
		local v1 = {
			["GemWeights"] = nil,
			["RobuxWeights"] = nil,
			["Gem"] = nil,
			["MaxHatchAmount"] = 3,
			["Limited"] = nil,
			["GemWeights"] = {
				{
					["Rarity"] = "Huge",
					["Chance"] = 2
				},
				{
					["Rarity"] = "Mythic",
					["Chance"] = 10
				},
				{
					["Rarity"] = "Legendary",
					["Chance"] = 20
				},
				{
					["Rarity"] = "Epic",
					["Chance"] = 50
				},
				{
					["Rarity"] = "Rare",
					["Chance"] = 100
				},
				{
					["Rarity"] = "Uncommon",
					["Chance"] = 300
				},
				{
					["Rarity"] = "Common",
					["Chance"] = 600
				}
			},
			["RobuxWeights"] = {
				{
					["Rarity"] = "Mythic",
					["Chance"] = 10
				},
				{
					["Rarity"] = "Legendary",
					["Chance"] = 20
				},
				{
					["Rarity"] = "Epic",
					["Chance"] = 50
				},
				{
					["Rarity"] = "Rare",
					["Chance"] = 100
				},
				{
					["Rarity"] = "Uncommon",
					["Chance"] = 300
				},
				{
					["Rarity"] = "Common",
					["Chance"] = 600
				}
			}
		}
		local v2 = {
			["Egg1"] = {
				["Name"] = "Animal Egg",
				["Cost"] = 250,
				["Rebirths"] = 0
			},
			["Egg2"] = {
				["Name"] = "Farm Egg",
				["Cost"] = 1000,
				["Rebirths"] = 0
			},
			["Egg3"] = {
				["Name"] = "Grave Egg",
				["Cost"] = 2500,
				["Rebirths"] = 0
			},
			["Egg4"] = {
				["Name"] = "Dump Egg",
				["Cost"] = 10000,
				["Rebirths"] = 25
			},
			["Egg5"] = {
				["Name"] = "Central Ground Egg",
				["Cost"] = 25000,
				["Rebirths"] = 25
			},
			["DesertEgg"] = {
				["Name"] = "Desert Egg",
				["Cost"] = 50000,
				["Rebirths"] = 2500,
				["World"] = "Area5",
				["Color"] = nil,
				["Order"] = 6,
				["Color"] = Color3.fromRGB(240, 190, 110)
			},
			["OceanEgg"] = {
				["Name"] = "Ocean Egg",
				["Cost"] = 120000,
				["Rebirths"] = 10000,
				["World"] = "Area6",
				["Color"] = nil,
				["Order"] = 7,
				["Color"] = Color3.fromRGB(80, 180, 235)
			},
			["SpaceEgg"] = {
				["Name"] = "Space Egg",
				["Cost"] = 300000,
				["Rebirths"] = 40000,
				["World"] = "Area7",
				["Color"] = nil,
				["Order"] = 8,
				["Color"] = Color3.fromRGB(150, 100, 255)
			}
		}
		v1.Gem = v2
		local v3 = {
			["PeriodHours"] = 168,
			["AnchorDay"] = 4,
			["Huge"] = nil,
			["Rotation"] = nil,
			["Eggs"] = nil,
			["Huge"] = {
				["Chance"] = 0.1,
				["Pets"] = nil,
				["Pets"] = {
					"HugeReindeerPet",
					"HugePhoenixChickPet",
					"HugePrismOwlPet",
					"HugeStormEaglePet",
					"HugeSlimeKingPet",
					"HugeKingLionPet"
				}
			},
			["Rotation"] = {
				"RoyalEgg",
				"WinterEgg",
				"CrystalEgg",
				"ToxicEgg",
				"StormEgg",
				"LavaEgg"
			}
		}
		local v4 = {
			["WinterEgg"] = {
				["Name"] = "Winter Egg",
				["Cost"] = 750000,
				["Color"] = nil,
				["Pool"] = nil,
				["Color"] = Color3.fromRGB(150, 210, 255),
				["Pool"] = {
					{
						["Pet"] = "SnowmanPet",
						["Chance"] = 65
					},
					{
						["Pet"] = "ReindeerPet",
						["Chance"] = 31
					},
					{
						["Pet"] = "MagmaGolemPet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "CrystalDeerPet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "PhoenixChickPet",
						["Chance"] = 0.45
					},
					{
						["Pet"] = "PrismOwlPet",
						["Chance"] = 0.45
					}
				}
			},
			["LavaEgg"] = {
				["Name"] = "Lava Egg",
				["Cost"] = 2000000,
				["Color"] = nil,
				["Pool"] = nil,
				["Color"] = Color3.fromRGB(255, 110, 40),
				["Pool"] = {
					{
						["Pet"] = "MagmaGolemPet",
						["Chance"] = 67
					},
					{
						["Pet"] = "PhoenixChickPet",
						["Chance"] = 29
					},
					{
						["Pet"] = "SnowmanPet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "ReindeerPet",
						["Chance"] = 1.2
					},
					{
						["Pet"] = "CrystalDeerPet",
						["Chance"] = 0.7
					},
					{
						["Pet"] = "PrismOwlPet",
						["Chance"] = 0.5
					}
				}
			},
			["CrystalEgg"] = {
				["Name"] = "Crystal Egg",
				["Cost"] = 2500000,
				["Color"] = nil,
				["Pool"] = nil,
				["Color"] = Color3.fromRGB(170, 120, 255),
				["Pool"] = {
					{
						["Pet"] = "CrystalDeerPet",
						["Chance"] = 67
					},
					{
						["Pet"] = "PrismOwlPet",
						["Chance"] = 29
					},
					{
						["Pet"] = "SnowmanPet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "ReindeerPet",
						["Chance"] = 1.2
					},
					{
						["Pet"] = "MagmaGolemPet",
						["Chance"] = 0.7
					},
					{
						["Pet"] = "PhoenixChickPet",
						["Chance"] = 0.5
					}
				}
			},
			["StormEgg"] = {
				["Name"] = "Storm Egg",
				["Cost"] = 1250000,
				["Color"] = nil,
				["Pool"] = nil,
				["Color"] = Color3.fromRGB(90, 140, 255),
				["Pool"] = {
					{
						["Pet"] = "ThunderBunnyPet",
						["Chance"] = 67
					},
					{
						["Pet"] = "StormEaglePet",
						["Chance"] = 29
					},
					{
						["Pet"] = "SnowmanPet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "ToxicFrogPet",
						["Chance"] = 1.2
					},
					{
						["Pet"] = "MagmaGolemPet",
						["Chance"] = 0.7
					},
					{
						["Pet"] = "SlimeKingPet",
						["Chance"] = 0.5
					}
				}
			},
			["ToxicEgg"] = {
				["Name"] = "Toxic Egg",
				["Cost"] = 1500000,
				["Color"] = nil,
				["Pool"] = nil,
				["Color"] = Color3.fromRGB(110, 220, 60),
				["Pool"] = {
					{
						["Pet"] = "ToxicFrogPet",
						["Chance"] = 67
					},
					{
						["Pet"] = "SlimeKingPet",
						["Chance"] = 29
					},
					{
						["Pet"] = "ThunderBunnyPet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "ReindeerPet",
						["Chance"] = 1.2
					},
					{
						["Pet"] = "CrystalDeerPet",
						["Chance"] = 0.7
					},
					{
						["Pet"] = "StormEaglePet",
						["Chance"] = 0.5
					}
				}
			},
			["RoyalEgg"] = {
				["Name"] = "Royal Egg",
				["Cost"] = 3000000,
				["Color"] = nil,
				["Pool"] = nil,
				["Color"] = Color3.fromRGB(255, 195, 60),
				["Pool"] = {
					{
						["Pet"] = "RoyalCorgiPet",
						["Chance"] = 67
					},
					{
						["Pet"] = "KingLionPet",
						["Chance"] = 29
					},
					{
						["Pet"] = "StormEaglePet",
						["Chance"] = 1.5
					},
					{
						["Pet"] = "SlimeKingPet",
						["Chance"] = 1.2
					},
					{
						["Pet"] = "PhoenixChickPet",
						["Chance"] = 0.7
					},
					{
						["Pet"] = "PrismOwlPet",
						["Chance"] = 0.5
					}
				}
			}
		}
		v3.Eggs = v4
		v1.Limited = v3
		return v1
	end)()
	GameData.Events = (function()
		local v1 = {
			["Winter"] = {
				["Season"] = 2026,
				["Start"] = nil,
				["End"] = nil,
				["Quest"] = nil,
				["Reward"] = nil,
				["Start"] = { 2026, 12, 1 },
				["End"] = { 2027, 1, 7 },
				["Quest"] = {
					["Kills"] = 10,
					["PlayMinutes"] = 120
				},
				["Reward"] = {
					["Pet"] = "DiamondBunny",
					["Badge"] = 488083576148172,
					["GemsIfOwned"] = 500000
				}
			}
		}
		return v1
	end)()
	GameData.Gamepasses = (function()
		return {
			["TripleHatch"] = {
				["Id"] = 842801060,
				["BuyId"] = 2104234728,
				["Name"] = "3 Open Eggs"
			},
			["FastSwing"] = {
				["Id"] = 1572553603,
				["Name"] = "Fast Swing"
			},
			["Strength2x"] = {
				["Id"] = 1574828903,
				["Name"] = "2x Strength"
			},
			["Speed2x"] = {
				["Id"] = 1574059198,
				["Name"] = "2x Speed",
				["WalkSpeed"] = 24
			},
			["Equip2"] = {
				["Id"] = 1572895500,
				["Name"] = "+2 Equip Pets",
				["ExtraEquip"] = 2
			},
			["AutoRebirth"] = {
				["Id"] = 1574277213,
				["Name"] = "Auto Rebirth"
			},
			["Gems2x"] = {
				["Id"] = 1574727224,
				["Name"] = "2x Gems"
			},
			["Storage50"] = {
				["Id"] = 1573393527,
				["Name"] = "+50 Pet Storage",
				["ExtraStorage"] = 50
			},
			["Storage100"] = {
				["Id"] = 1572597671,
				["Name"] = "+100 Pet Storage",
				["ExtraStorage"] = 100
			},
			["VIP"] = {
				["Id"] = 2088224801,
				["Name"] = "VIP",
				["Strength"] = 1.5,
				["Gems"] = 1.5
			},
			["AutoHatch"] = {
				["Id"] = 2088062786,
				["Name"] = "Auto Hatch"
			},
			["Lucky"] = {
				["Id"] = 2088836787,
				["Name"] = "Lucky",
				["Luck"] = 0.25
			},
			["SuperLucky"] = {
				["Id"] = 2089004768,
				["Name"] = "Super Lucky",
				["Luck"] = 0.6
			},
			["MagicEggs"] = {
				["Id"] = 2088452768,
				["Name"] = "Magic Eggs",
				["HugeMult"] = 2
			},
			["Equip4"] = {
				["Id"] = 2088596805,
				["Name"] = "+4 Equip Pets",
				["ExtraEquip"] = 4
			},
			["Storage250"] = {
				["Id"] = 2088590756,
				["Name"] = "+250 Pet Storage",
				["ExtraStorage"] = 250
			}
		}
	end)()
	GameData.Gifts = (function()
		local v1 = {
			["Products"] = {
				[4] = 3738183820,
				[6] = 3738183856,
				[8] = 3738183892,
				[9] = 3738183930,
				[12] = 3738183954,
				[17] = 3738184000,
				[10] = 0,
				[320] = 0,
				[79] = 0,
				[99] = 0,
				[149] = 0,
				[199] = 0,
				[249] = 0,
				[299] = 0,
				[349] = 0,
				[399] = 0,
				[499] = 0
			},
			["PassPrices"] = {
				["FastSwing"] = 4,
				["Speed2x"] = 4,
				["Lucky"] = 6,
				["Gems2x"] = 6,
				["Strength2x"] = 6,
				["Equip2"] = 6,
				["Storage100"] = 6,
				["AutoHatch"] = 8,
				["Equip4"] = 8,
				["Storage50"] = 8,
				["Storage250"] = 8,
				["MagicEggs"] = 9,
				["SuperLucky"] = 9,
				["AutoRebirth"] = 9,
				["VIP"] = 12,
				["TripleHatch"] = 17
			}
		}
		return v1
	end)()
	GameData.Leaderboards = (function()
		local v_u_6 = {
			["Stores"] = {
				["Strength"] = "WS_Board_TotalStrength_v4log",
				["Rebirth"] = "WS_Board_Rebirths_v3",
				["Kills"] = "WS_Board_Kills_v3",
				["Playtime"] = "WS_Board_Playtime_v3"
			},
			["Sanity"] = {
				["MaxRebirths"] = 3000000,
				["MaxGems"] = 100000000000000,
				["MaxKills"] = 5000000,
				["MaxStrength"] = 1e30,
				["MaxTotalStrength"] = 1e60,
				["MaxPlaytime"] = 32000000
			},
			["encode"] = function(p1)
				local v2 = tonumber(p1) or 0
				local v3 = 1 + math.max(0, v2)
				local v4 = math.log10(v3) * 1000000000000 + 0.5
				return math.floor(v4)
			end,
			["decode"] = function(p5)
				return 10 ^ ((tonumber(p5) or 0) / 1000000000000) - 1
			end,
			["Encoded"] = {
				["Strength"] = true
			}
		}
		local v7 = {
			["Stats"] = nil,
			["Rewards"] = nil,
			["WeeksBack"] = 4,
			["Stats"] = {
				["WeeklyStrength"] = {
					["Base"] = "Strength",
					["Prefix"] = "WS_Weekly_Strength_",
					["Counter"] = "StrengthGained",
					["Label"] = "Strength",
					["Encoded"] = true,
					["Max"] = 1e60
				},
				["WeeklyRebirth"] = {
					["Base"] = "Rebirth",
					["Prefix"] = "WS_Weekly_Rebirths_",
					["Counter"] = "Rebirths",
					["Label"] = "Rebirths",
					["Max"] = 1000000
				},
				["WeeklyKills"] = {
					["Base"] = "Kills",
					["Prefix"] = "WS_Weekly_Kills_",
					["Counter"] = "Kills",
					["Label"] = "Kills",
					["Max"] = 1000000
				}
			},
			["Rewards"] = {
				["WeeklyStrength"] = {
					{
						["Rank"] = 1,
						["Gems"] = 1000000
					},
					{
						["Rank"] = 3,
						["Gems"] = 600000
					},
					{
						["Rank"] = 10,
						["Gems"] = 300000
					},
					{
						["Rank"] = 25,
						["Gems"] = 150000
					},
					{
						["Rank"] = 50,
						["Gems"] = 75000
					}
				},
				["WeeklyRebirth"] = {
					{
						["Rank"] = 1,
						["Gems"] = 1000000
					},
					{
						["Rank"] = 3,
						["Gems"] = 600000
					},
					{
						["Rank"] = 10,
						["Gems"] = 300000
					},
					{
						["Rank"] = 25,
						["Gems"] = 150000
					},
					{
						["Rank"] = 50,
						["Gems"] = 75000
					}
				}
			}
		}
		v_u_6.Weekly = v7
		function v_u_6.weeklyStore(p8, p9)
			local v10 = v_u_6.Weekly.Stats[p8]
			if v10 then
				return v10.Prefix .. p9 .. (game:GetService("RunService"):IsStudio() and "_Studio" or "")
			else
				return nil
			end
		end
		function v_u_6.rewardFor(p11, p12)
			for _, v13 in ipairs(v_u_6.Weekly.Rewards[p11] or {}) do
				if p12 > v13.Rank then
					continue
				end
				return v13.Gems
			end
			return 0
		end
		return v_u_6
	end)()
	GameData.Offers = (function()
		local v1 = {
			["PopupDelay"] = 90,
			["PopupGap"] = 600,
			["Order"] = nil,
			["StarterPack"] = nil,
			["WeekendBundle"] = nil,
			["LimitedEgg"] = nil,
			["Order"] = { "StarterPack", "WeekendBundle", "LimitedEgg" },
			["StarterPack"] = {
				["Product"] = 3731064227,
				["Title"] = "Starter Pack",
				["Window"] = "NewPlayer",
				["Once"] = true,
				["Hero"] = nil,
				["Contents"] = nil,
				["Hero"] = {
					["Pet"] = "PegasusPet"
				},
				["Contents"] = {
					{
						["Kind"] = "Pet",
						["Pet"] = "PegasusPet"
					},
					{
						["Kind"] = "Gems",
						["Amount"] = 50000,
						["Scaled"] = true
					},
					{
						["Kind"] = "Potion",
						["Reward"] = "Strength",
						["Mult"] = 2,
						["Minutes"] = 60
					},
					{
						["Kind"] = "Potion",
						["Reward"] = "Gems",
						["Mult"] = 2,
						["Minutes"] = 60
					}
				}
			},
			["WeekendBundle"] = {
				["Product"] = 3731064262,
				["Title"] = "Weekend Bundle",
				["Window"] = "Weekend",
				["Hero"] = nil,
				["Contents"] = nil,
				["Hero"] = {
					["Image"] = "rbxassetid://17559426063"
				},
				["Contents"] = {
					{
						["Kind"] = "Gems",
						["Amount"] = 150000,
						["Scaled"] = true
					},
					{
						["Kind"] = "Potion",
						["Reward"] = "Strength",
						["Mult"] = 3,
						["Minutes"] = 60
					},
					{
						["Kind"] = "Potion",
						["Reward"] = "Gems",
						["Mult"] = 3,
						["Minutes"] = 60
					}
				}
			},
			["LimitedEgg"] = {
				["Free"] = true,
				["Title"] = "New Limited Egg!",
				["Window"] = "LimitedEgg"
			}
		}
		return v1
	end)()
	GameData.Products = (function()
		return {
			[3450493465] = {
				["Name"] = "Gem Bundle",
				["Kind"] = "Gems",
				["Amount"] = 500,
				["Scaled"] = true,
				["Order"] = 1
			},
			[3450492901] = {
				["Name"] = "Gem Pouch",
				["Kind"] = "Gems",
				["Amount"] = 2500,
				["Scaled"] = true,
				["Order"] = 2
			},
			[3450493756] = {
				["Name"] = "Gem Bag",
				["Kind"] = "Gems",
				["Amount"] = 15000,
				["Scaled"] = true,
				["Order"] = 3
			},
			[3450492868] = {
				["Name"] = "Gem Chest",
				["Kind"] = "Gems",
				["Amount"] = 45000,
				["Scaled"] = true,
				["Order"] = 4
			},
			[3450493696] = {
				["Name"] = "Gem Vault",
				["Kind"] = "Gems",
				["Amount"] = 160000,
				["Scaled"] = true,
				["Order"] = 5
			},
			[3450492286] = {
				["Name"] = "Animal Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg1",
				["Amount"] = 1
			},
			[3450492507] = {
				["Name"] = "Farm Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg2",
				["Amount"] = 1
			},
			[3450492598] = {
				["Name"] = "Grave Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg3",
				["Amount"] = 1
			},
			[1836723800] = {
				["Name"] = "Grave Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg3",
				["Amount"] = 1
			},
			[3450493881] = {
				["Name"] = "Dump Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg4",
				["Amount"] = 1
			},
			[1855385189] = {
				["Name"] = "Dump Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg4",
				["Amount"] = 1
			},
			[3450492391] = {
				["Name"] = "Central Ground Egg",
				["Kind"] = "Egg",
				["Egg"] = "Egg5",
				["Amount"] = 1
			},
			[3738186388] = {
				["Name"] = "Desert Egg",
				["Kind"] = "Egg",
				["Egg"] = "DesertEgg",
				["Amount"] = 1
			},
			[3738186508] = {
				["Name"] = "Ocean Egg",
				["Kind"] = "Egg",
				["Egg"] = "OceanEgg",
				["Amount"] = 1
			},
			[3738186542] = {
				["Name"] = "Space Egg",
				["Kind"] = "Egg",
				["Egg"] = "SpaceEgg",
				["Amount"] = 1
			},
			[3450492455] = {
				["Name"] = "Dragon Egg",
				["Kind"] = "Egg",
				["Egg"] = "DragonEgg",
				["Amount"] = 1
			},
			[3450493367] = {
				["Name"] = "2 Dragon Eggs",
				["Kind"] = "Egg",
				["Egg"] = "DragonEgg",
				["Amount"] = 2
			},
			[3450493558] = {
				["Name"] = "3 Dragon Eggs",
				["Kind"] = "Egg",
				["Egg"] = "DragonEgg",
				["Amount"] = 3
			},
			[3450497890] = {
				["Name"] = "10 Dragon Eggs",
				["Kind"] = "Egg",
				["Egg"] = "DragonEgg",
				["Amount"] = 10
			},
			[3450500712] = {
				["Name"] = "Celestial Egg",
				["Kind"] = "Egg",
				["Egg"] = "GodEgg",
				["Amount"] = 1
			},
			[3450503811] = {
				["Name"] = "2 Celestial Eggs",
				["Kind"] = "Egg",
				["Egg"] = "GodEgg",
				["Amount"] = 2
			},
			[3450500645] = {
				["Name"] = "3 Celestial Eggs",
				["Kind"] = "Egg",
				["Egg"] = "GodEgg",
				["Amount"] = 3
			},
			[3450500572] = {
				["Name"] = "10 Celestial Eggs",
				["Kind"] = "Egg",
				["Egg"] = "GodEgg",
				["Amount"] = 10
			},
			[3450493824] = {
				["Name"] = "Astra Dominus Hydra",
				["Kind"] = "Pet",
				["Egg"] = "HydraDominusAstra"
			},
			[3450493938] = {
				["Name"] = "Loffy Pet",
				["Kind"] = "Pet",
				["Egg"] = "LoffyPet"
			},
			[3450493980] = {
				["Name"] = "Pegasus Pet",
				["Kind"] = "Pet",
				["Egg"] = "Pegasus"
			},
			[3450492718] = {
				["Name"] = "+1 Spin",
				["Kind"] = "Spins",
				["Amount"] = 1
			},
			[3450492761] = {
				["Name"] = "+10 Spins",
				["Kind"] = "Spins",
				["Amount"] = 10
			},
			[3450493650] = {
				["Name"] = "+50 Spins",
				["Kind"] = "Spins",
				["Amount"] = 50
			},
			[3450492814] = {
				["Name"] = "+100 Spins",
				["Kind"] = "Spins",
				["Amount"] = 100
			},
			[3731064298] = {
				["Name"] = "Strength Potion",
				["Kind"] = "Potion",
				["Boost"] = "Strength2x",
				["Minutes"] = 30
			},
			[3731064339] = {
				["Name"] = "Gem Potion",
				["Kind"] = "Potion",
				["Boost"] = "Gems2x",
				["Minutes"] = 30
			},
			[3731064373] = {
				["Name"] = "Luck Potion",
				["Kind"] = "Potion",
				["Boost"] = "Luck2x",
				["Minutes"] = 30
			},
			[3731064413] = {
				["Name"] = "Server Luck",
				["Kind"] = "ServerLuck",
				["Minutes"] = 15
			},
			[3731064458] = {
				["Name"] = "Galaxy Wolf",
				["Kind"] = "Pet",
				["Egg"] = "ExclusivePet1"
			},
			[3450492660] = {
				["Name"] = "Police Egg refund",
				["Kind"] = "Refund",
				["Gems"] = 50000,
				["Message"] = "Police Egg was removed - you got 50K Gems instead!"
			}
		}
	end)()
	GameData.Quests = (function()
		local v_u_5 = {
			["GemScale"] = {
				1,
				2,
				4,
				8,
				16,
				32,
				64
			},
			["Icons"] = {
				["Swings"] = "rbxassetid://17558969696",
				["Rebirths"] = "rbxassetid://17558660756",
				["Hatches"] = "rbxassetid://17558828533",
				["Kills"] = "rbxassetid://17559470302",
				["PlayMinutes"] = "rbxassetid://17784584380",
				["Fusions"] = "rbxassetid://17571170389",
				["Enchants"] = "rbxassetid://17571170389",
				["SecretChests"] = "rbxassetid://17559426063",
				["IndexCount"] = "rbxassetid://17571170389"
			},
			["icon"] = function(p1)
				if v_u_5.Icons[p1] then
					return v_u_5.Icons[p1]
				elseif p1:find("^Hatches_") then
					return v_u_5.Icons.Hatches
				elseif p1:find("^SecretChest") then
					return v_u_5.Icons.SecretChests
				else
					return v_u_5.Icons.Swings
				end
			end,
			["Daily"] = {
				["Count"] = 3,
				["Gems"] = 2500,
				["Pool"] = nil,
				["Pool"] = {
					{
						["Id"] = "d_swing",
						["Stat"] = "Swings",
						["Goal"] = 1000,
						["Text"] = "Swing %d times"
					},
					{
						["Id"] = "d_rebirth",
						["Stat"] = "Rebirths",
						["Goal"] = 5,
						["Text"] = "Rebirth %d times"
					},
					{
						["Id"] = "d_hatch",
						["Stat"] = "Hatches",
						["Goal"] = 30,
						["Text"] = "Hatch %d pets"
					},
					{
						["Id"] = "d_kill",
						["Stat"] = "Kills",
						["Goal"] = 3,
						["Text"] = "Defeat %d players"
					},
					{
						["Id"] = "d_play",
						["Stat"] = "PlayMinutes",
						["Goal"] = 20,
						["Text"] = "Play %d minutes"
					},
					{
						["Id"] = "d_fuse",
						["Stat"] = "Fusions",
						["Goal"] = 1,
						["Text"] = "Fuse %d pet at the Pet Lab"
					},
					{
						["Id"] = "d_enchant",
						["Stat"] = "Enchants",
						["Goal"] = 2,
						["Text"] = "Enchant %d pets"
					}
				}
			},
			["Weekly"] = {
				["Count"] = 3,
				["Gems"] = 20000,
				["Pool"] = nil,
				["Pool"] = {
					{
						["Id"] = "w_swing",
						["Stat"] = "Swings",
						["Goal"] = 15000,
						["Text"] = "Swing %d times"
					},
					{
						["Id"] = "w_rebirth",
						["Stat"] = "Rebirths",
						["Goal"] = 50,
						["Text"] = "Rebirth %d times"
					},
					{
						["Id"] = "w_hatch",
						["Stat"] = "Hatches",
						["Goal"] = 300,
						["Text"] = "Hatch %d pets"
					},
					{
						["Id"] = "w_kill",
						["Stat"] = "Kills",
						["Goal"] = 25,
						["Text"] = "Defeat %d players"
					},
					{
						["Id"] = "w_play",
						["Stat"] = "PlayMinutes",
						["Goal"] = 180,
						["Text"] = "Play %d minutes"
					},
					{
						["Id"] = "w_fuse",
						["Stat"] = "Fusions",
						["Goal"] = 5,
						["Text"] = "Fuse %d pets at the Pet Lab"
					},
					{
						["Id"] = "w_secret",
						["Stat"] = "SecretChests",
						["Goal"] = 1,
						["Text"] = "Open %d Secret Chest"
					}
				}
			},
			["scale"] = function(p2)
				local v3 = v_u_5.GemScale
				local v4 = #v_u_5.GemScale
				return v3[math.clamp(p2 or 1, 1, v4)]
			end
		}
		return v_u_5
	end)()
	GameData.Rewards = (function()
		local v1 = {
			["Playtime"] = nil,
			["Daily"] = nil,
			["ChestGems"] = 250,
			["GroupChestGems"] = 500,
			["GroupId"] = 34327520,
			["GroupPet"] = "GroupMookPet",
			["QuestPet"] = "HydraDominus",
			["Quest"] = nil,
			["Wheel"] = nil,
			["Playtime"] = {
				{
					["Seconds"] = 120,
					["Type"] = "Stat",
					["Reward"] = "Strength",
					["Amount"] = 250
				},
				{
					["Seconds"] = 300,
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 250
				},
				{
					["Seconds"] = 600,
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 1000
				},
				{
					["Seconds"] = 900,
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 3000
				},
				{
					["Seconds"] = 1800,
					["Type"] = "Pet",
					["Name"] = "BlueDominusPet"
				},
				{
					["Seconds"] = 3600,
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 10000
				},
				{
					["Seconds"] = 5400,
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 25000
				},
				{
					["Seconds"] = 7200,
					["Type"] = "Pet",
					["Name"] = "PhoenixPet"
				}
			},
			["Daily"] = {
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 5000
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Strength",
					["Multiplier"] = 2,
					["Duration"] = 30
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 7500
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Gems",
					["Multiplier"] = 2,
					["Duration"] = 30
				},
				{
					["Type"] = "Spins",
					["Amount"] = 3
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 10000
				},
				{
					["Type"] = "Pet",
					["Name"] = "KrakenPet",
					["IfOwned"] = 40000,
					["Big"] = true
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 10000
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Strength",
					["Multiplier"] = 3,
					["Duration"] = 30
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 12500
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Gems",
					["Multiplier"] = 3,
					["Duration"] = 30
				},
				{
					["Type"] = "Spins",
					["Amount"] = 5
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 15000
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 50000,
					["Big"] = true
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Strength",
					["Multiplier"] = 2,
					["Duration"] = 60
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 15000
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Gems",
					["Multiplier"] = 3,
					["Duration"] = 30
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 20000
				},
				{
					["Type"] = "Spins",
					["Amount"] = 5
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Strength",
					["Multiplier"] = 3,
					["Duration"] = 60
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 100000,
					["Big"] = true
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 20000
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Gems",
					["Multiplier"] = 2,
					["Duration"] = 60
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 25000
				},
				{
					["Type"] = "Spins",
					["Amount"] = 10
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Strength",
					["Multiplier"] = 3,
					["Duration"] = 60
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 30000
				},
				{
					["Type"] = "Stat",
					["Reward"] = "Gems",
					["Amount"] = 150000,
					["Big"] = true
				},
				{
					["Type"] = "Potion",
					["Reward"] = "Gems",
					["Multiplier"] = 3,
					["Duration"] = 60
				},
				{
					["Type"] = "Pet",
					["Name"] = "RichCatPet",
					["IfOwned"] = 500000,
					["Big"] = true
				}
			},
			["Quest"] = {
				["Kills"] = 5,
				["Minutes"] = 30
			},
			["Wheel"] = {
				["FreeSpinSeconds"] = 1800,
				["Prizes"] = nil,
				["Prizes"] = {
					{
						["Prize"] = "2.5K_Gems",
						["Chance"] = 20,
						["Type"] = "Gems",
						["Amount"] = 2500
					},
					{
						["Prize"] = "2.5K_Strength",
						["Chance"] = 20,
						["Type"] = "Strength",
						["Amount"] = 2500
					},
					{
						["Prize"] = "2XGems",
						["Chance"] = 20,
						["Type"] = "BoostGems",
						["Duration"] = 5
					},
					{
						["Prize"] = "2XStrength",
						["Chance"] = 20,
						["Type"] = "BoostStrength",
						["Duration"] = 5
					},
					{
						["Prize"] = "HugePet",
						["Chance"] = 1,
						["Type"] = "Pet",
						["Pet"] = "RichCatPet"
					},
					{
						["Prize"] = "1K_Gems",
						["Chance"] = 20,
						["Type"] = "Gems",
						["Amount"] = 1000
					}
				}
			}
		}
		return v1
	end)()
	GameData.Season = (function()
		local v_u_4 = {
			["XP"] = {
				["PlayMinutes"] = 6,
				["DailyQuests"] = 150,
				["WeeklyQuests"] = 600,
				["Rebirths"] = 10,
				["Hatches"] = 2
			},
			["DailyCap"] = {
				["Rebirths"] = 200,
				["Hatches"] = 200
			},
			["Leaderboard"] = {
				["Top"] = 50,
				["Grace"] = 900,
				["Rewards"] = nil,
				["Rewards"] = {
					{ 1, 3000000 },
					{ 3, 2000000 },
					{ 10, 1000000 },
					{ 25, 500000 },
					{ 50, 250000 }
				}
			},
			["rewardFor"] = function(p1)
				if not p1 then
					return 0
				end
				for _, v2 in ipairs(v_u_4.Leaderboard.Rewards) do
					if p1 > v2[1] then
						continue
					end
					return v2[2]
				end
				return 0
			end,
			["store"] = function(p3)
				return "SeasonXP_" .. p3 .. (game:GetService("RunService"):IsStudio() and "_Studio" or "")
			end
		}
		local v5 = {
			["S2"] = {
				["Id"] = "S2",
				["Name"] = "Winter Pass",
				["Number"] = 1,
				["Starts"] = 1796083200,
				["Ends"] = 1799366400,
				["XPPerTier"] = 600,
				["Product"] = 3738182412,
				["SkipProduct"] = 3738182572,
				["SkipTiers"] = 10,
				["PremiumPlusProduct"] = 3738182458,
				["PlusTiers"] = 10,
				["Free"] = nil,
				["Premium"] = nil,
				["Free"] = {
					{
						["Type"] = "Gems",
						["Amount"] = 2500,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength2x",
						["Minutes"] = 15,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 5000,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 2
					},
					{
						["Type"] = "Gems",
						["Amount"] = 7500,
						["Big"] = true
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Gems2x",
						["Minutes"] = 15,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 10000,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 3
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Luck2x",
						["Minutes"] = 15,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 15000,
						["Big"] = true
					},
					{
						["Type"] = "Gems",
						["Amount"] = 10000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength2x",
						["Minutes"] = 30,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 12500,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 3
					},
					{
						["Type"] = "Pet",
						["Pet"] = "AuroraFoxPet",
						["IfOwned"] = 50000,
						["Big"] = true
					},
					{
						["Type"] = "Gems",
						["Amount"] = 15000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Gems2x",
						["Minutes"] = 30,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 17500,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 5
					},
					{
						["Type"] = "Gems",
						["Amount"] = 25000,
						["Big"] = true
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Luck2x",
						["Minutes"] = 30,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 20000,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 5
					},
					{
						["Type"] = "Gems",
						["Amount"] = 25000,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 40000,
						["Big"] = true
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength3x",
						["Minutes"] = 30,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 30000,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 8
					},
					{
						["Type"] = "Gems",
						["Amount"] = 35000,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 75000,
						["Big"] = true
					}
				},
				["Premium"] = {
					{
						["Type"] = "Gems",
						["Amount"] = 15000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength3x",
						["Minutes"] = 30,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 5
					},
					{
						["Type"] = "Gems",
						["Amount"] = 20000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Luck2x",
						["Minutes"] = 60,
						["Big"] = true
					},
					{
						["Type"] = "Gems",
						["Amount"] = 25000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Gems3x",
						["Minutes"] = 30,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 8
					},
					{
						["Type"] = "Gems",
						["Amount"] = 30000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength3x",
						["Minutes"] = 60,
						["Big"] = true
					},
					{
						["Type"] = "Gems",
						["Amount"] = 35000,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 10
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Gems3x",
						["Minutes"] = 60,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 40000,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 75000,
						["Big"] = true
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Luck2x",
						["Minutes"] = 60,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 45000,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 10
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength3x",
						["Minutes"] = 60,
						["Big"] = nil
					},
					{
						["Type"] = "Gems",
						["Amount"] = 150000,
						["Big"] = true
					},
					{
						["Type"] = "Gems",
						["Amount"] = 50000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Gems3x",
						["Minutes"] = 60,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 15
					},
					{
						["Type"] = "Gems",
						["Amount"] = 60000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Luck2x",
						["Minutes"] = 120,
						["Big"] = true
					},
					{
						["Type"] = "Gems",
						["Amount"] = 75000,
						["Big"] = nil
					},
					{
						["Type"] = "Potion",
						["Boost"] = "Strength3x",
						["Minutes"] = 120,
						["Big"] = nil
					},
					{
						["Type"] = "Spins",
						["Amount"] = 20
					},
					{
						["Type"] = "Gems",
						["Amount"] = 100000,
						["Big"] = nil
					},
					{
						["Type"] = "Pet",
						["Pet"] = "HugeAuroraFoxPet",
						["IfOwned"] = 500000,
						["Big"] = true
					}
				}
			}
		}
		v_u_4.Seasons = v5
		local v_u_6 = game:GetService("RunService")
		local v_u_7 = game:GetService("ReplicatedStorage")
		function v_u_4.current(p8)
			if v_u_6:IsStudio() then
				local v9 = v_u_7:GetAttribute("PreviewSeason")
				if v9 and v_u_4.Seasons[v9] then
					return v_u_4.Seasons[v9]
				end
			end
			for _, v10 in pairs(v_u_4.Seasons) do
				if v10.Starts > p8 or p8 >= v10.Ends then
					continue
				end
				return v10
			end
			return nil
		end
		function v_u_4.tiers(p11)
			return #p11.Free
		end
		function v_u_4.tierOf(p12, p13)
			local v14 = (p13 or 0) / p12.XPPerTier
			local v15 = math.floor(v14)
			local v16 = #p12.Free
			return math.min(v15, v16)
		end
		v_u_4.GiftProducts = {
			[4] = 0,
			[6] = 0,
			[8] = 0,
			[9] = 0,
			[12] = 0
		}
		v_u_4.GiftSeasonProduct = 3738184048
		return v_u_4
	end)()
	GameData.Secrets = (function()
		return {
			["Area5"] = {
				["Name"] = "Scarab Tomb",
				["Pet"] = "GoldenScarabPet",
				["PetChance"] = 0.1,
				["Gems"] = 20000,
				["Cooldown"] = 14400
			},
			["Area6"] = {
				["Name"] = "Mermaid Grotto",
				["Pet"] = "MermaidCatPet",
				["PetChance"] = 0.1,
				["Gems"] = 50000,
				["Cooldown"] = 14400
			},
			["Area7"] = {
				["Name"] = "Moon Vault",
				["Pet"] = "MoonBunnyPet",
				["PetChance"] = 0.1,
				["Gems"] = 120000,
				["Cooldown"] = 14400
			}
		}
	end)()
	GameData.Store = (function()
		local v1 = {
			["DailyDeals"] = nil,
			["BossRevive"] = nil,
			["ClanEmblemPack"] = nil,
			["ClanTagColors"] = nil,
			["RainbowToken"] = nil,
			["EnchantReroll"] = nil,
			["LimitedEgg10"] = nil,
			["ServerLuck"] = 3731064413,
			["DailyDeals"] = {
				{
					["Key"] = "DealPotions",
					["Product"] = 3738182136,
					["Price"] = 99,
					["Title"] = "Potion Pack",
					["Hero"] = "rbxassetid://17590235508",
					["Contents"] = nil,
					["Contents"] = {
						{
							["Kind"] = "Potion",
							["Boost"] = "Strength2x",
							["Minutes"] = 60
						},
						{
							["Kind"] = "Potion",
							["Boost"] = "Gems2x",
							["Minutes"] = 60
						},
						{
							["Kind"] = "Potion",
							["Boost"] = "Luck2x",
							["Minutes"] = 30
						}
					}
				},
				{
					["Key"] = "DealGems",
					["Product"] = 3738182167,
					["Price"] = 99,
					["Title"] = "Gem Stash",
					["Hero"] = "rbxassetid://17559426063",
					["Contents"] = nil,
					["Contents"] = {
						{
							["Kind"] = "Gems",
							["Amount"] = 60000,
							["Scaled"] = true
						},
						{
							["Kind"] = "Potion",
							["Boost"] = "Gems2x",
							["Minutes"] = 30
						}
					}
				},
				{
					["Key"] = "DealSpins",
					["Product"] = 3738182194,
					["Price"] = 99,
					["Title"] = "Lucky Spins",
					["Hero"] = "rbxassetid://17590236649",
					["Random"] = true,
					["Contents"] = nil,
					["Contents"] = {
						{
							["Kind"] = "Spins",
							["Amount"] = 12
						},
						{
							["Kind"] = "Potion",
							["Boost"] = "Luck2x",
							["Minutes"] = 30
						}
					}
				},
				{
					["Key"] = "DealPower",
					["Product"] = 3738182219,
					["Price"] = 99,
					["Title"] = "Power Hour",
					["Hero"] = "rbxassetid://17590235508",
					["Contents"] = nil,
					["Contents"] = {
						{
							["Kind"] = "Potion",
							["Boost"] = "Strength2x",
							["Minutes"] = 120
						},
						{
							["Kind"] = "Gems",
							["Amount"] = 25000,
							["Scaled"] = true
						}
					}
				}
			},
			["BossRevive"] = {
				["Product"] = 3738182244,
				["Price"] = 29,
				["Title"] = "Boss Revive"
			},
			["ClanEmblemPack"] = {
				["Product"] = 3738182270,
				["Price"] = 149,
				["Title"] = "Clan Emblem Styles"
			},
			["ClanTagColors"] = {
				["Product"] = 3738182291,
				["Price"] = 99,
				["Title"] = "Tag Colours"
			},
			["RainbowToken"] = {
				["Product"] = 3738182313,
				["Price"] = 149,
				["Title"] = "Rainbow Token"
			},
			["EnchantReroll"] = {
				["Product"] = 3738182347,
				["Price"] = 49,
				["Title"] = "Enchant Reroll"
			},
			["LimitedEgg10"] = {
				["Product"] = 3738182370,
				["Price"] = 249,
				["Title"] = "10 Limited Eggs",
				["Random"] = true
			}
		}
		return v1
	end)()
	GameData.UIAssets = (function()
		return {
			["tile_pass"] = "rbxassetid://117010425729891",
			["tile_clans"] = "rbxassetid://93086407038365",
			["pet_huge_star_devourer"] = "75080120237980",
			["pet_aurora_fox"] = "114304286683733",
			["icon_winterpass"] = "",
			["icon_clans"] = "",
			["icon_boss"] = "rbxassetid://103924817982359",
			["icon_language"] = "",
			["icon_world_space"] = "",
			["icon_space_egg"] = "",
			["icon_crown_premium"] = "",
			["icon_lock"] = "",
			["icon_check"] = "",
			["icon_gift"] = "",
			["icon_trophy"] = "rbxassetid://112385631196075",
			["icon_skull_sword"] = "",
			["panel_frame"] = "",
			["panel_dark"] = "",
			["header_ribbon"] = "",
			["button_green"] = "",
			["button_blue"] = "",
			["button_gold"] = "",
			["button_red"] = "",
			["button_purple"] = "",
			["button_close"] = "",
			["bar_bg"] = "",
			["bar_fill_ice"] = "",
			["bar_fill_boss"] = "",
			["boss_bar_frame"] = "",
			["tab_on"] = "",
			["tab_off"] = "",
			["tier_cell_free"] = "",
			["tier_cell_premium"] = "",
			["tier_cell_claimed"] = "",
			["rank_void_reaper"] = "rbxassetid://128090141840012",
			["rank_star_reaper"] = "rbxassetid://83314352097323",
			["rank_cosmic_reaper"] = "rbxassetid://87215744794557",
			["rank_galaxy_reaper"] = "rbxassetid://111982101363241",
			["rank_eternal_reaper"] = "rbxassetid://134548237902332",
			["rank_reaper_god"] = "rbxassetid://90770461402265",
			["clan_flame"] = "rbxassetid://85161395148757",
			["clan_skull"] = "rbxassetid://138003439841959",
			["clan_star"] = "rbxassetid://134083752814736",
			["clan_crown"] = "rbxassetid://104887726182111",
			["clan_lightning"] = "rbxassetid://130665189935872",
			["clan_snowflake"] = "rbxassetid://74230814866898",
			["clan_moon"] = "rbxassetid://94233843285742",
			["clan_scythe"] = "rbxassetid://86009438812651",
			["fx_snowflake"] = "rbxassetid://74072360421360",
			["fx_star"] = "rbxassetid://113259287545954",
			["fx_sparkle"] = "rbxassetid://76802895445747",
			["fx_ring"] = "rbxassetid://86545160737464",
			["_Slices"] = {
				["panel_frame"] = "64,64,192,192",
				["panel_dark"] = "64,64,192,192",
				["header_ribbon"] = "140,52,372,60",
				["button_green"] = "48,42,208,54",
				["button_blue"] = "48,42,208,54",
				["button_gold"] = "48,42,208,54",
				["button_red"] = "48,42,208,54",
				["button_purple"] = "48,42,208,54",
				["bar_bg"] = "24,22,232,26",
				["bar_fill_ice"] = "24,22,232,26",
				["bar_fill_boss"] = "24,22,232,26",
				["tier_cell_free"] = "48,48,144,144",
				["tier_cell_premium"] = "48,48,144,144",
				["boss_bar_frame"] = "220,40,804,56",
				["tab_on"] = "36,34,220,46",
				["tab_off"] = "36,34,220,46"
			}
		}
	end)()
	GameData.Variants = (function()
		local v1 = {
			["Golden"] = {
				["Mult"] = 2.5,
				["FuseCount"] = 5,
				["From"] = nil,
				["Color"] = nil,
				["Color"] = Color3.fromRGB(255, 205, 60)
			},
			["Rainbow"] = {
				["Mult"] = 6,
				["FuseCount"] = 5,
				["From"] = "Golden",
				["Color"] = nil,
				["Color"] = Color3.fromRGB(255, 120, 220)
			},
			["Shiny"] = {
				["Mult"] = 1.5,
				["Chance"] = 0.005
			},
			["Enchants"] = {
				["Strength1"] = {
					["Name"] = "Strength I",
					["Stat"] = "Strength",
					["Value"] = 0.1,
					["Weight"] = 40
				},
				["Strength2"] = {
					["Name"] = "Strength II",
					["Stat"] = "Strength",
					["Value"] = 0.2,
					["Weight"] = 20
				},
				["Strength3"] = {
					["Name"] = "Strength III",
					["Stat"] = "Strength",
					["Value"] = 0.35,
					["Weight"] = 6
				},
				["Gems1"] = {
					["Name"] = "Gems I",
					["Stat"] = "Gems",
					["Value"] = 0.05,
					["Weight"] = 20
				},
				["Gems2"] = {
					["Name"] = "Gems II",
					["Stat"] = "Gems",
					["Value"] = 0.1,
					["Weight"] = 8
				},
				["Luck1"] = {
					["Name"] = "Luck I",
					["Stat"] = "Luck",
					["Value"] = 0.05,
					["Weight"] = 5
				},
				["Luck2"] = {
					["Name"] = "Luck II",
					["Stat"] = "Luck",
					["Value"] = 0.1,
					["Weight"] = 1
				}
			},
			["EnchantCost"] = {
				["Common"] = 2500,
				["Uncommon"] = 5000,
				["Rare"] = 12000,
				["Epic"] = 30000,
				["Legendary"] = 75000,
				["Mythic"] = 150000,
				["Huge"] = 300000,
				["Secret"] = 200000
			},
			["NoFuse"] = {
				["Huge"] = true,
				["Secret"] = true
			}
		}
		return v1
	end)()
	GameData.WorldBoss = (function()
		local v1 = {
			["Name"] = "Star Devourer",
			["EveryMinutes"] = 60,
			["WarningSeconds"] = 120,
			["FightSeconds"] = 300,
			["JoinWindowSeconds"] = 120,
			["ArenaCenter"] = Vector3.new(-2911.04, 13.275, -820),
			["BossHover"] = 28,
			["HitRange"] = 46,
			["HPPerPlayer"] = 9000,
			["MinPlayers"] = 2,
			["MaxPlayers"] = 12,
			["Damage"] = nil,
			["Slam"] = nil,
			["Phases"] = nil,
			["IntroSeconds"] = 4,
			["Meteor"] = nil,
			["Nova"] = nil,
			["Beam"] = nil,
			["AttackGap"] = nil,
			["JumpClearance"] = 1.6,
			["Shard"] = nil,
			["Rewards"] = nil,
			["Huge"] = nil,
			["Damage"] = {
				["Base"] = 10,
				["PerStrengthDigit"] = 4,
				["PerRebirthDigit"] = 6
			},
			["Slam"] = {
				["Every"] = 6,
				["Warn"] = 1.6,
				["Radius"] = 14,
				["HealthPct"] = 0.3
			},
			["Phases"] = { 0.66, 0.33 },
			["Meteor"] = {
				["Radius"] = 11,
				["Warn"] = nil,
				["Count"] = nil,
				["Fall"] = 0.55,
				["HealthPct"] = 0.25,
				["Warn"] = { 1.7, 1.4, 1.1 },
				["Count"] = { 3, 4, 6 }
			},
			["Nova"] = {
				["Charge"] = 1.8,
				["Speed"] = 34,
				["MaxRadius"] = 72,
				["HealthPct"] = 0.3,
				["Rings"] = nil,
				["Rings"] = { 0, 1, 2 }
			},
			["Beam"] = {
				["Charge"] = 1.6,
				["Sweep"] = 220,
				["Seconds"] = 3.6,
				["Width"] = 7,
				["MinR"] = 10,
				["MaxR"] = 70,
				["HealthPct"] = 0.35
			},
			["AttackGap"] = { 3.6, 3, 2.4 },
			["Shard"] = {
				["Every"] = 16,
				["Count"] = 2,
				["Seconds"] = 8,
				["Mult"] = 3,
				["Life"] = 12
			},
			["Rewards"] = {
				["Gems"] = 25000,
				["MinShare"] = 0.01,
				["EscapeMult"] = 0.25,
				["SeasonXP"] = 150
			},
			["Huge"] = {
				["Pet"] = "HugeStarDevourerPet",
				["Chance"] = 0.002,
				["TopChance"] = 0.004
			}
		}
		return v1
	end)()
	GameData.Worlds = (function()
		local v1 = {
			["Order"] = nil,
			["KingOfHillBonus"] = 300,
			["Area1"] = nil,
			["Area2"] = nil,
			["Area3"] = nil,
			["Area4"] = nil,
			["Area5"] = nil,
			["Area6"] = nil,
			["Area7"] = nil,
			["Order"] = {
				"Area1",
				"Area2",
				"Area3",
				"Area4",
				"Area5",
				"Area6",
				"Area7"
			}
		}
		local v2 = {
			["Index"] = 1,
			["Name"] = "Normal World",
			["Icon"] = "\240\159\140\179",
			["Rebirths"] = 0,
			["Bonus"] = nil,
			["Bonus"] = {
				["Trash"] = {
					["Name"] = "Trash",
					["Stat"] = "Strength",
					["Req"] = 100,
					["Bonus"] = 100
				},
				["Farm"] = {
					["Name"] = "Farm",
					["Stat"] = "Strength",
					["Req"] = 2500000,
					["Bonus"] = 200
				},
				["Park"] = {
					["Name"] = "Park",
					["Stat"] = "Strength",
					["Req"] = 2500000000,
					["Bonus"] = 200
				}
			}
		}
		v1.Area1 = v2
		local v3 = {
			["Index"] = 2,
			["Name"] = "Snow World",
			["Icon"] = "\226\155\132",
			["Rebirths"] = 25,
			["Bonus"] = nil,
			["Bonus"] = {
				["IcePond"] = {
					["Name"] = "Ice Pond",
					["Stat"] = "Rebirths",
					["Req"] = 50,
					["Bonus"] = 400
				},
				["Volcano"] = {
					["Name"] = "Volcano",
					["Stat"] = "Rebirths",
					["Req"] = 100,
					["Bonus"] = 500
				},
				["Igloo"] = {
					["Name"] = "Igloo",
					["Stat"] = "Rebirths",
					["Req"] = 150,
					["Bonus"] = 600
				}
			}
		}
		v1.Area2 = v3
		local v4 = {
			["Index"] = 3,
			["Name"] = "Jungle World",
			["Icon"] = "\240\159\140\180",
			["Rebirths"] = 250,
			["Bonus"] = nil,
			["Bonus"] = {
				["Campfire"] = {
					["Name"] = "Campfire",
					["Stat"] = "Rebirths",
					["Req"] = 250,
					["Bonus"] = 650
				},
				["Desert"] = {
					["Name"] = "Desert",
					["Stat"] = "Rebirths",
					["Req"] = 350,
					["Bonus"] = 750
				},
				["Graveyard"] = {
					["Name"] = "Graveyard",
					["Stat"] = "Rebirths",
					["Req"] = 500,
					["Bonus"] = 850
				}
			}
		}
		v1.Area3 = v4
		local v5 = {
			["Index"] = 4,
			["Name"] = "City World",
			["Icon"] = "\240\159\143\153\239\184\143",
			["Rebirths"] = 600,
			["Bonus"] = nil,
			["Bonus"] = {
				["AbandonedHouse"] = {
					["Name"] = "Abandoned House",
					["Stat"] = "Rebirths",
					["Req"] = 600,
					["Bonus"] = 1000
				},
				["PoliceStation"] = {
					["Name"] = "Police Station",
					["Stat"] = "Rebirths",
					["Req"] = 800,
					["Bonus"] = 1100
				},
				["BayviewPort"] = {
					["Name"] = "Bayview Port",
					["Stat"] = "Rebirths",
					["Req"] = 1000,
					["Bonus"] = 1200
				}
			}
		}
		v1.Area4 = v5
		local v6 = {
			["Index"] = 5,
			["Name"] = "Desert World",
			["Icon"] = "\240\159\143\156\239\184\143",
			["Rebirths"] = 2500,
			["Egg"] = "DesertEgg",
			["Mechanic"] = "Sandstorm",
			["Theme"] = nil,
			["Bonus"] = nil,
			["Theme"] = {
				["Ground"] = nil,
				["Path"] = nil,
				["Accent"] = nil,
				["Fog"] = nil,
				["FogDensity"] = 0.32,
				["Tint"] = nil,
				["ClockTime"] = 14.5,
				["Ground"] = Color3.fromRGB(232, 196, 128),
				["Path"] = Color3.fromRGB(196, 150, 92),
				["Accent"] = Color3.fromRGB(242, 158, 64),
				["Fog"] = Color3.fromRGB(240, 205, 150),
				["Tint"] = Color3.fromRGB(255, 240, 220)
			},
			["Bonus"] = {
				["KingOfHill"] = {
					["Name"] = "King of the Dunes",
					["Stat"] = "Strength",
					["Req"] = 1,
					["Bonus"] = 600
				},
				["Oasis"] = {
					["Name"] = "Oasis",
					["Stat"] = "Rebirths",
					["Req"] = 2500,
					["Bonus"] = 1300
				},
				["Pyramid"] = {
					["Name"] = "Pyramid",
					["Stat"] = "Rebirths",
					["Req"] = 5000,
					["Bonus"] = 1450
				},
				["Sphinx"] = {
					["Name"] = "Sphinx Temple",
					["Stat"] = "Rebirths",
					["Req"] = 7500,
					["Bonus"] = 1600
				}
			}
		}
		v1.Area5 = v6
		local v7 = {
			["Index"] = 6,
			["Name"] = "Ocean World",
			["Icon"] = "\240\159\140\138",
			["Rebirths"] = 10000,
			["Egg"] = "OceanEgg",
			["Mechanic"] = "Bubbles",
			["Theme"] = nil,
			["Bonus"] = nil,
			["Theme"] = {
				["Ground"] = nil,
				["Path"] = nil,
				["Accent"] = nil,
				["Fog"] = nil,
				["FogDensity"] = 0.3,
				["Tint"] = nil,
				["ClockTime"] = 13,
				["Ground"] = Color3.fromRGB(246, 226, 170),
				["Path"] = Color3.fromRGB(110, 190, 220),
				["Accent"] = Color3.fromRGB(46, 160, 220),
				["Fog"] = Color3.fromRGB(150, 210, 240),
				["Tint"] = Color3.fromRGB(225, 245, 255)
			},
			["Bonus"] = {
				["KingOfHill"] = {
					["Name"] = "King of the Reef",
					["Stat"] = "Strength",
					["Req"] = 1,
					["Bonus"] = 800
				},
				["CoralReef"] = {
					["Name"] = "Coral Reef",
					["Stat"] = "Rebirths",
					["Req"] = 10000,
					["Bonus"] = 1750
				},
				["Shipwreck"] = {
					["Name"] = "Shipwreck",
					["Stat"] = "Rebirths",
					["Req"] = 15000,
					["Bonus"] = 1900
				},
				["Lighthouse"] = {
					["Name"] = "Lighthouse",
					["Stat"] = "Rebirths",
					["Req"] = 20000,
					["Bonus"] = 2100
				}
			}
		}
		v1.Area6 = v7
		local v8 = {
			["Index"] = 7,
			["Name"] = "Space World",
			["Icon"] = "\240\159\154\128",
			["Rebirths"] = 40000,
			["Egg"] = "SpaceEgg",
			["Mechanic"] = "MeteorShower",
			["Theme"] = nil,
			["Bonus"] = nil,
			["Theme"] = {
				["Ground"] = nil,
				["Path"] = nil,
				["Accent"] = nil,
				["Fog"] = nil,
				["FogDensity"] = 0.3,
				["Tint"] = nil,
				["ClockTime"] = 13.5,
				["Ground"] = Color3.fromRGB(226, 229, 240),
				["Path"] = Color3.fromRGB(180, 168, 232),
				["Accent"] = Color3.fromRGB(150, 100, 255),
				["Fog"] = Color3.fromRGB(205, 200, 245),
				["Tint"] = Color3.fromRGB(246, 243, 255)
			},
			["Bonus"] = {
				["KingOfHill"] = {
					["Name"] = "King of the Moon",
					["Stat"] = "Strength",
					["Req"] = 1,
					["Bonus"] = 1000
				},
				["MoonBase"] = {
					["Name"] = "Moon Base",
					["Stat"] = "Rebirths",
					["Req"] = 40000,
					["Bonus"] = 2400
				},
				["AlienCrater"] = {
					["Name"] = "Alien Crater",
					["Stat"] = "Rebirths",
					["Req"] = 60000,
					["Bonus"] = 2700
				},
				["RocketPad"] = {
					["Name"] = "Rocket Pad",
					["Stat"] = "Rebirths",
					["Req"] = 80000,
					["Bonus"] = 3000
				}
			}
		}
		v1.Area7 = v8
		return v1
	end)()
	GameData.Abbreviations = (function()
		local v1 = {
			"",
			"U",
			"D",
			"T",
			"Qd",
			"Qn",
			"Sx",
			"Sp",
			"O",
			"N"
		}
		local v_u_2 = {
			"K",
			"M",
			"B",
			"T",
			"Qd",
			"Qn",
			"Sx",
			"Sp",
			"O",
			"N"
		}
		local v_u_3 = {}
		for _, v4 in ipairs({
			"De",
			"Vg",
			"Tg",
			"qg",
			"Qg",
			"sg",
			"Sg",
			"Og",
			"Ng"
		}) do
			for _, v5 in ipairs(v1) do
				local v6 = v5 .. v4
				table.insert(v_u_2, v6)
			end
		end
		table.insert(v_u_2, "Ce")
		function v_u_3.abbreviateNumber(p7)
			local v8 = tonumber(p7) or 0
			if v8 ~= v8 then
				return "0"
			end
			if v8 == (1 / 0) then
				return "\226\136\158"
			end
			if v8 == (-1 / 0) then
				return "-\226\136\158"
			end
			local v9 = v8 < 0 and "-" or ""
			local v10 = math.abs(v8)
			if v10 < 1000 then
				local v11 = v10 < 10 and 2 or (v10 < 100 and 1 or 0)
				return v9 .. string.format("%." .. v11 .. "f", v10):gsub("(%..-)0+$", "%1"):gsub("%.$", "")
			end
			local v12 = math.log10(v10) / 3
			local v13 = math.floor(v12)
			local v14 = v_u_2[v13]
			if not v14 then
				return v9 .. string.format("%.2e", v10)
			end
			local v15 = v10 / 1000 ^ v13
			if v15 >= 999.995 and v_u_2[v13 + 1] then
				local v16 = v13 + 1
				v15 = v10 / 1000 ^ v16
				v14 = v_u_2[v16]
			end
			return v9 .. string.format("%." .. 2 .. "f", v15):gsub("(%..-)0+$", "%1"):gsub("%.$", "") .. v14
		end
		function v_u_3.commas(p17)
			local v18 = tonumber(p17) or 0
			local v19 = math.floor(v18)
			local v20 = math.abs(v19)
			local v21 = tostring(v20)
			if math.abs(v19) >= 1000000000000000 then
				return v_u_3.abbreviateNumber(v19)
			end
			local v22 = v21:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
			return (v19 < 0 and "-" or "") .. v22
		end
		return v_u_3
	end)()
	GameData.EventClock = (function()
		local v_u_54 = {
			["WEEKEND_START"] = 345600,
			["WEEKEND_END"] = 604800,
			["weekStart"] = function(p1)
				return p1 - (p1 - 345600) % 604800
			end,
			["weekId"] = function(p2)
				local v3 = (p2 - 345600) / 604800
				return math.floor(v3)
			end,
			["weekend"] = function(p4)
				local v5 = v_u_54.weekStart(p4)
				local v6 = v5 + v_u_54.WEEKEND_START
				local v7 = v5 + v_u_54.WEEKEND_END
				if v6 <= p4 and p4 < v7 then
					return true, v7 - p4
				else
					return false, v6 - p4
				end
			end,
			["format"] = function(p8)
				local v9 = math.floor(p8)
				local v10 = math.max(0, v9)
				local v11 = v10 / 86400
				local v12 = math.floor(v11)
				local v13 = v10 % 86400 / 3600
				local v14 = math.floor(v13)
				local v15 = v10 % 3600 / 60
				local v16 = math.floor(v15)
				local v17 = v10 % 60
				if v12 > 0 then
					return ("%dd %02dh %02dm"):format(v12, v14, v16)
				elseif v14 > 0 then
					return ("%02d:%02d:%02d"):format(v14, v16, v17)
				else
					return ("%02d:%02d"):format(v16, v17)
				end
			end,
			["short"] = function(p18)
				local v19 = math.floor(p18)
				local v20 = math.max(0, v19)
				local v21 = v20 / 86400
				local v22 = math.floor(v21)
				local v23 = v20 % 86400 / 3600
				local v24 = math.floor(v23)
				local v25 = v20 % 3600 / 60
				local v26 = math.floor(v25)
				if v22 > 0 then
					return ("%dd %dh"):format(v22, v24)
				elseif v24 > 0 then
					return ("%dh %02dm"):format(v24, v26)
				else
					return ("%02d:%02d"):format(v26, v20 % 60)
				end
			end,
			["limited"] = function(p27, p28)
				local v29 = p28.PeriodHours * 3600
				local v30 = 345600 + (p28.AnchorDay or 0) * 86400
				local v31 = (p27 - v30) / v29
				local v32 = math.floor(v31)
				local v33 = #p28.Rotation
				local v34 = v30 + (v32 + 1) * v29 - p27
				return p28.Rotation[v32 % v33 + 1], v34, p28.Rotation[(v32 + 1) % v33 + 1]
			end,
			["featuredHuge"] = function(p35, p36)
				local v37 = p36.Huge.Pets
				local v38 = (p35 - 691200) / 604800
				local v39 = math.floor(v38)
				local v40 = 1
				for v41 = 2960, v39 do
					local v42 = Random.new(v41 * 7919 + 17):NextInteger(1, #v37 - 1)
					v40 = (v40 - 1 + v42) % #v37 + 1
				end
				local v43 = (v39 + 1) * 604800 + 691200 - p35
				return v37[v40], v43
			end,
			["limitedPool"] = function(p44, p45, p46)
				local v47 = p45.Eggs[p46]
				if not v47 then
					return nil
				end
				local v48 = table.clone(v47.Pool)
				local v49 = {
					["Pet"] = v_u_54.featuredHuge(p44, p45),
					["Chance"] = p45.Huge.Chance
				}
				table.insert(v48, v49)
				return v48
			end,
			["window"] = function(p50, p51)
				local v52 = DateTime.fromUniversalTime(p51.Start[1], p51.Start[2], p51.Start[3]).UnixTimestamp
				local v53 = DateTime.fromUniversalTime(p51.End[1], p51.End[2], p51.End[3]).UnixTimestamp
				if v52 <= p50 and p50 < v53 then
					return true, v53 - p50
				else
					return false, v52 - p50
				end
			end
		}
		return v_u_54
	end)()
	GameData.IndexGroups = (function()
		local v_u_2 = {
			{
				["Id"] = "Egg1",
				["Name"] = "Animal Egg",
				["Eggs"] = nil,
				["Gems"] = 500,
				["Eggs"] = { "Egg1" }
			},
			{
				["Id"] = "Egg2",
				["Name"] = "Farm Egg",
				["Eggs"] = nil,
				["Gems"] = 1500,
				["Eggs"] = { "Egg2" }
			},
			{
				["Id"] = "Egg3",
				["Name"] = "Grave Egg",
				["Eggs"] = nil,
				["Gems"] = 4000,
				["Eggs"] = { "Egg3" }
			},
			{
				["Id"] = "Egg4",
				["Name"] = "Dump Egg",
				["Eggs"] = nil,
				["Gems"] = 10000,
				["Eggs"] = { "Egg4" }
			},
			{
				["Id"] = "Egg5",
				["Name"] = "Central Egg",
				["Eggs"] = nil,
				["Gems"] = 20000,
				["Eggs"] = { "Egg5" }
			},
			{
				["Id"] = "DesertEgg",
				["Name"] = "Desert Egg",
				["Eggs"] = nil,
				["Gems"] = 60000,
				["Eggs"] = { "DesertEgg" }
			},
			{
				["Id"] = "OceanEgg",
				["Name"] = "Ocean Egg",
				["Eggs"] = nil,
				["Gems"] = 150000,
				["Eggs"] = { "OceanEgg" }
			},
			{
				["Id"] = "SpaceEgg",
				["Name"] = "Space Egg",
				["Eggs"] = nil,
				["Gems"] = 375000,
				["Eggs"] = { "SpaceEgg" }
			},
			{
				["Id"] = "Secrets",
				["Name"] = "Secret Pets",
				["Eggs"] = nil,
				["Gems"] = 100000,
				["Eggs"] = { "Secret_Area5", "Secret_Area6", "Secret_Area7" }
			},
			{
				["Id"] = "Premium",
				["Name"] = "Premium Eggs",
				["Eggs"] = nil,
				["Gems"] = 25000,
				["Eggs"] = { "GodEgg", "DragonEgg" }
			},
			{
				["Id"] = "Limited",
				["Name"] = "Limited Eggs",
				["Eggs"] = nil,
				["Gems"] = 25000,
				["Eggs"] = {
					"WinterEgg",
					"LavaEgg",
					"CrystalEgg",
					"StormEgg",
					"ToxicEgg",
					"RoyalEgg"
				}
			},
			{
				["Id"] = "Special",
				["Name"] = "Special Pets",
				["Eggs"] = nil,
				["Pets"] = nil,
				["Gems"] = 50000,
				["Eggs"] = {
					"Pegasus",
					"Phoenix",
					"HydraDominus",
					"HydraDominusAstra",
					"BlueDominus",
					"LoffyPet",
					"ExclusivePet1"
				},
				["Pets"] = { "GroupMookPet", "ReaperPet", "KrakenPet" }
			},
			{
				["Id"] = "Huge",
				["Name"] = "Huge Pets",
				["Pets"] = nil,
				["Gems"] = 100000,
				["Pets"] = {
					"RichCatPet",
					"DiamondBunny",
					"HugeReindeerPet",
					"HugePhoenixChickPet",
					"HugePrismOwlPet",
					"HugeStormEaglePet",
					"HugeSlimeKingPet",
					"HugeKingLionPet"
				}
			},
			{
				["Id"] = "Winter",
				["Name"] = "Winter Pets",
				["Eggs"] = nil,
				["Pets"] = nil,
				["Gems"] = 150000,
				["Eggs"] = { "Season" },
				["Pets"] = { "HugeStarDevourerPet" }
			}
		}
		return v_u_2
	end)()
	GameData.PetMath = {
		RarityOrder = {
			Common = 1,
			Uncommon = 2,
			Rare = 3,
			Epic = 4,
			Legendary = 5,
			Mythic = 6,
			Secret = 7,
			Huge = 8,
		},
		RarityColor = {
			Common = Color3.fromRGB(109, 109, 109),
			Uncommon = Color3.fromRGB(124, 249, 36),
			Rare = Color3.fromRGB(0, 123, 200),
			Epic = Color3.fromRGB(105, 52, 157),
			Legendary = Color3.fromRGB(255, 85, 0),
			Mythic = Color3.fromRGB(209, 0, 0),
			Secret = Color3.fromRGB(0, 220, 200),
			Huge = Color3.fromRGB(255, 200, 0),
		},
		PetAttributes = { "Multiplier", "Variant", "Shiny", "Enchant", "Egg", "Rarity" },
	}
	GameData.Upsell = {
		LADDERS = {
			Storage = { "Storage50", "Storage100", "Storage250" },
			Equip = { "Equip2", "Equip4" },
			Luck = { "Lucky", "SuperLucky" },
		},
		GamepassAttributePrefix = "GP_",
	}
	GameData.Formulas = {
		dailyDeal = function(serverTime)
			local dayIndex = math.floor(serverTime / 86400)
			local deals = GameData.Store.DailyDeals
			return deals[dayIndex % #deals + 1], (dayIndex + 1) * 86400 - serverTime, dayIndex
		end,
	}
	GameData.Inferred = {
		AddStatsArguments = { "Strength", "Gems" },
		PlaytimeRewardsIndexMeaning = "Index into GameData.Rewards.Playtime",
		DailyStreakArgumentMeaning = "Day index into GameData.Rewards.Daily",
		HatchPetFlagMeaning = "Unknown boolean always true in the spy log",
	}

	local RemoteOrder = {
		"Tutorial",
		"AutoFarm",
		"DailyStreak",
		"DailyStreakSignal",
		"DailyChest",
		"DailyChestSignal",
		"CheckSpace",
		"HatchPet",
		"HatchResult",
		"PetEquip",
		"PlaytimeRewards",
		"Friends",
		"ClansAction",
		"SpinWheel",
		"RebirthPlayer",
		"NotEnough",
		"AddStats",
		"Damage",
		"StoreTestBuy",
	}

	local RemoteSchema = {
		Tutorial = {
			path = "ReplicatedStorage.Tutorial",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {},
			minInterval = 0.1,
			status = "unverified",
		},
		AutoFarm = {
			path = "ReplicatedStorage.AutoFarm",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "enabled", type = "boolean", values = { true } },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		DailyStreak = {
			path = "ReplicatedStorage.DailyEvents.DailyStreak",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "dayIndex", type = "number", values = { 1 } },
			},
			minInterval = 86400,
			status = "partially verified",
		},
		DailyStreakSignal = {
			path = "ReplicatedStorage.DailyEvents.DailyStreak",
			kind = "RemoteEvent",
			direction = "Server>Client",
			params = {
				{ name = "cooldownSeconds", type = "number" },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		DailyChest = {
			path = "ReplicatedStorage.DailyEvents.DailyChest",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {},
			minInterval = 86400,
			status = "partially verified",
		},
		DailyChestSignal = {
			path = "ReplicatedStorage.DailyEvents.DailyChest",
			kind = "RemoteEvent",
			direction = "Server>Client",
			params = {
				{ name = "cooldownSeconds", type = "number" },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		CheckSpace = {
			path = "ReplicatedStorage.CheckSpace",
			kind = "RemoteFunction",
			direction = "Client>Server",
			params = {
				{ name = "flag", type = "boolean", values = { false } },
				{ name = "amount", type = "number", values = { 0 } },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		HatchPet = {
			path = "ReplicatedStorage.HatchPet",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "eggId", type = "string", keys = function() return GameData.Eggs.Gem end },
				{ name = "amount", type = "number", values = { 1 } },
				{ name = "flag", type = "boolean", values = { true } },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		HatchResult = {
			path = "ReplicatedStorage.HatchPet",
			kind = "RemoteEvent",
			direction = "Server>Client",
			params = {
				{ name = "petNames", type = "table" },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		PetEquip = {
			path = "ReplicatedStorage.PetEquip",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "petUuid", type = "string" },
			},
			minInterval = 0.1,
			status = "unverified",
		},
		PlaytimeRewards = {
			path = "ReplicatedStorage.PlaytimeRewards",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "rewardIndex", type = "number", values = { 1, 2 } },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		Friends = {
			path = "ReplicatedStorage.Friends",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "value", type = "number", values = { 1 } },
			},
			minInterval = 0.1,
			status = "unverified",
		},
		ClansAction = {
			path = "ReplicatedStorage.Clans.Action",
			kind = "RemoteFunction",
			direction = "Client>Server",
			params = {
				{ name = "action", type = "string", values = { "info" } },
			},
			minInterval = 0.1,
			status = "unverified",
		},
		SpinWheel = {
			path = "ReplicatedStorage.SpinWheel",
			kind = "RemoteFunction",
			direction = "Client>Server",
			params = {
				{ name = "token", type = "string", values = { "PlayerIsSpinning" } },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		RebirthPlayer = {
			path = "ReplicatedStorage.RebirthPlayer",
			kind = "RemoteEvent",
			direction = "Client>Server",
			params = {
				{ name = "flag", type = "boolean", values = { false } },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		NotEnough = {
			path = "ReplicatedStorage.NotEnough",
			kind = "RemoteEvent",
			direction = "Server>Client",
			params = {
				{ name = "message", type = "any" },
				{ name = "kind", type = "string" },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		AddStats = {
			path = "ReplicatedStorage.AddStats",
			kind = "RemoteEvent",
			direction = "Server>Client",
			params = {
				{ name = "first", type = "number" },
				{ name = "second", type = "number" },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		Damage = {
			path = "ReplicatedStorage.Damage",
			kind = "RemoteEvent",
			direction = "Server>Client",
			params = {
				{ name = "value", type = "number" },
			},
			minInterval = 0.1,
			status = "partially verified",
		},
		StoreTestBuy = {
			path = "ReplicatedStorage.StoreTestBuy",
			kind = "RemoteFunction",
			direction = "Client>Server",
			params = {
				{ name = "dealKey", type = "any" },
			},
			minInterval = 0.1,
			status = "found in files, not in spy log",
		},
	}

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({ ... }) do
			if not node then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function getRemote(key)
		local cached = resolvedRemotes[key]
		if cached and cached.Parent then
			return cached
		end
		local schema = RemoteSchema[key]
		if not schema then
			return nil
		end
		local segments = string.split(schema.path, ".")
		local remote = resolve(ReplicatedStorage, table.unpack(segments, 2))
		if remote and (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") or remote:IsA("UnreliableRemoteEvent")) then
			resolvedRemotes[key] = remote
			return remote
		end
		return nil
	end

	local function fire(remote, ...)
		local arguments = table.pack(...)
		if remote:IsA("RemoteFunction") then
			return pcall(function()
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end)
		end
		if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
			return pcall(function()
				remote:FireServer(table.unpack(arguments, 1, arguments.n))
			end)
		end
		return false, "unsupported"
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart or humanoid.Health <= 0 then
			return nil
		end
		return character, humanoid, rootPart
	end

	local function notify(title, content, duration)
		Gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
	end

	local function notifyOnce(id, title, content)
		if notified[id] then
			return
		end
		notified[id] = true
		notify(title, content, 3)
	end

	local function formatNumber(value)
		if value ~= value then
			return "NaN"
		end
		if value == math.huge then
			return "inf"
		end
		if value == -math.huge then
			return "-inf"
		end
		local sign = value < 0 and "-" or ""
		local absolute = math.abs(value)
		local whole = math.floor(absolute)
		local digits = string.format("%.0f", whole)
		local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
		grouped = grouped:gsub("^,", "")
		local fraction = absolute - whole
		if fraction >= 0.005 then
			grouped = grouped .. string.sub(string.format("%.2f", fraction), 2)
		end
		return sign .. grouped
	end

	local function formatValue(value)
		local valueType = typeof(value)
		if valueType == "number" then
			return formatNumber(value)
		end
		if valueType == "string" then
			return value
		end
		if valueType == "boolean" then
			return tostring(value)
		end
		return valueType
	end

	local function validateArguments(schema, ...)
		local arguments = table.pack(...)
		if arguments.n ~= #schema.params then
			return false, "argument count"
		end
		for index, param in ipairs(schema.params) do
			local argument = arguments[index]
			if param.type ~= "any" and type(argument) ~= param.type then
				return false, "argument type"
			end
			if param.values then
				local allowed = false
				for _, candidate in ipairs(param.values) do
					if candidate == argument then
						allowed = true
						break
					end
				end
				if not allowed then
					return false, "argument value"
				end
			end
			if param.keys then
				local source = param.keys()
				if type(source) ~= "table" or source[argument] == nil then
					return false, "argument key"
				end
			end
		end
		return true
	end

	local function fireRemote(key, ...)
		local schema = RemoteSchema[key]
		if not schema or schema.direction ~= "Client>Server" then
			return false, "invalid"
		end
		if schema.status ~= "verified" and schema.status ~= "partially verified" then
			notifyOnce("unverified_" .. key, "Unverified", "Unverified: needs more data")
			return false, "unverified"
		end
		local remote = getRemote(key)
		if not remote then
			notifyOnce("missing_" .. key, "Missing Remote", schema.path .. " was not found")
			return false, "missing"
		end
		local valid, reason = validateArguments(schema, ...)
		if not valid then
			return false, reason
		end
		local now = os.clock()
		if lastFire[key] and now - lastFire[key] < schema.minInterval then
			return false, "rate"
		end
		lastFire[key] = now
		return fire(remote, ...)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration do
				pcall(fn)
				local waitTime = 0.1
				local okInterval, interval = pcall(intervalFn)
				if okInterval and type(interval) == "number" then
					waitTime = interval
				end
				task.wait(waitTime + math.random() * JITTER)
			end
		end)
	end

	local function intervalFor(key, delay)
		return math.max(delay, RemoteSchema[key].minInterval)
	end

	local function getStat(name)
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		local node = folder and folder:FindFirstChild(name)
		if node and node:IsA("ValueBase") and type(node.Value) == "number" then
			return node.Value
		end
		local attribute = LocalPlayer:GetAttribute(name)
		if type(attribute) == "number" then
			return attribute
		end
		return nil
	end

	local eggIds = {}
	local eggLabels = {}
	local eggByLabel = {}
	for eggId, entry in pairs(GameData.Eggs.Gem) do
		if type(entry) == "table" and type(entry.Cost) == "number" then
			table.insert(eggIds, eggId)
		end
	end
	table.sort(eggIds, function(left, right)
		local leftCost = GameData.Eggs.Gem[left].Cost
		local rightCost = GameData.Eggs.Gem[right].Cost
		if leftCost == rightCost then
			return left < right
		end
		return leftCost < rightCost
	end)
	for _, eggId in ipairs(eggIds) do
		local label = GameData.Eggs.Gem[eggId].Name .. " (" .. eggId .. ")"
		table.insert(eggLabels, label)
		eggByLabel[label] = eggId
	end
	state.selectedEgg = eggIds[1]

	local goalLists = { Strength = {}, Rebirths = {} }
	for _, areaId in ipairs(GameData.Worlds.Order) do
		local world = GameData.Worlds[areaId]
		if type(world) == "table" then
			table.insert(goalLists.Rebirths, { label = world.Name .. " (world)", req = world.Rebirths })
			for _, pad in pairs(world.Bonus or {}) do
				local list = goalLists[pad.Stat]
				if list then
					table.insert(list, { label = pad.Name .. " in " .. world.Name, req = pad.Req })
				end
			end
		end
	end
	for _, eggId in ipairs(eggIds) do
		local entry = GameData.Eggs.Gem[eggId]
		table.insert(goalLists.Rebirths, { label = entry.Name .. " (egg)", req = entry.Rebirths or 0 })
	end
	for _, list in pairs(goalLists) do
		table.sort(list, function(left, right)
			if left.req == right.req then
				return left.label < right.label
			end
			return left.req < right.req
		end)
	end

	local function canHatch(eggId)
		local entry = GameData.Eggs.Gem[eggId]
		if type(entry) ~= "table" then
			return false, "unknown"
		end
		local rebirths = getStat("Rebirths")
		local gems = getStat("Gems")
		if rebirths == nil or gems == nil then
			return false, "state"
		end
		if rebirths < (entry.Rebirths or 0) then
			return false, "rebirths"
		end
		local world = entry.World and GameData.Worlds[entry.World]
		if type(world) == "table" and rebirths < world.Rebirths then
			return false, "world"
		end
		if gems < entry.Cost then
			return false, "gems"
		end
		return true
	end

	local function bestAffordableEgg()
		for index = #eggIds, 1, -1 do
			if canHatch(eggIds[index]) then
				return eggIds[index]
			end
		end
		return nil
	end

	local function hatchEgg(eggId)
		if not eggId or os.clock() < state.hatchPausedUntil then
			return false
		end
		local allowed, reason = canHatch(eggId)
		if not allowed then
			if reason == "state" then
				notifyOnce("hatchState", "Auto Hatch", "Gems or Rebirths value was not found on the player")
			end
			return false
		end
		fireRemote("CheckSpace", false, 0)
		local fired = fireRemote("HatchPet", eggId, 1, true)
		return fired
	end

	local function claimPlaytime()
		local uptime = os.clock() - startClock
		for _, index in ipairs(RemoteSchema.PlaytimeRewards.params[1].values) do
			if not state.claimedPlaytime[index] then
				local reward = GameData.Rewards.Playtime[index]
				if reward and uptime >= reward.Seconds then
					local fired = fireRemote("PlaytimeRewards", index)
					if fired then
						state.claimedPlaytime[index] = true
					end
					return fired
				end
			end
		end
		return false
	end

	local function dailyReady(name)
		local readyAt = state.dailyReadyAt[name]
		return readyAt == nil or os.clock() >= readyAt
	end

	local function claimDailyStreak()
		if not dailyReady("Streak") then
			return false
		end
		return fireRemote("DailyStreak", 1)
	end

	local function claimDailyChest()
		if not dailyReady("Chest") then
			return false
		end
		return fireRemote("DailyChest")
	end

	local function spinWheel()
		if os.clock() < state.spinPausedUntil then
			return false
		end
		return fireRemote("SpinWheel", "PlayerIsSpinning")
	end

	local ProgressChain = { "ClaimPlaytime", "ClaimDailyStreak", "ClaimDailyChest", "HatchBestEgg" }
	local ProgressActions = {
		ClaimPlaytime = claimPlaytime,
		ClaimDailyStreak = claimDailyStreak,
		ClaimDailyChest = claimDailyChest,
		HatchBestEgg = function()
			local eggId = bestAffordableEgg()
			if eggId then
				return hatchEgg(eggId)
			end
			return false
		end,
	}

	local function progressTick()
		for _, actionName in ipairs(ProgressChain) do
			if ProgressActions[actionName]() then
				return
			end
		end
	end

	local function guardedButton(name, fn)
		return function()
			local now = os.clock()
			if buttonStamp[name] and now - buttonStamp[name] < 1 then
				return
			end
			buttonStamp[name] = now
			task.spawn(function()
				local ok, err = pcall(fn)
				if not ok then
					notify(name, "Action failed", 3)
				end
			end)
		end
	end

	local function listen(key, handler)
		local remote = getRemote(key)
		if remote and remote:IsA("RemoteEvent") then
			table.insert(connections, remote.OnClientEvent:Connect(handler))
		end
	end

	local function runHealthCheck()
		local seen = {}
		local found = 0
		local missing = {}
		for _, key in ipairs(RemoteOrder) do
			local schema = RemoteSchema[key]
			if not seen[schema.path] then
				seen[schema.path] = true
				if getRemote(key) then
					found = found + 1
				else
					table.insert(missing, schema.path)
				end
			end
		end
		table.sort(missing)
		local names = {}
		for index = 1, math.min(3, #missing) do
			table.insert(names, missing[index])
		end
		local content = found .. " remotes found, " .. #missing .. " missing"
		if #names > 0 then
			content = content .. ": " .. table.concat(names, ", ")
		end
		notify("Startup Check", content, 4)
	end

	runHealthCheck()

	listen("NotEnough", function(message, kind)
		if kind == "NeedGems" then
			state.hatchPausedUntil = os.clock() + 5
		elseif message == "You don't have spins." then
			state.spinPausedUntil = os.clock() + 30
		end
	end)
	listen("DailyStreakSignal", function(seconds)
		if type(seconds) == "number" then
			state.dailyReadyAt.Streak = os.clock() + seconds
		end
	end)
	listen("DailyChestSignal", function(seconds)
		if type(seconds) == "number" then
			state.dailyReadyAt.Chest = os.clock() + seconds
		end
	end)

	local function registerToggle(name, object)
		table.insert(toggleEntries, { name = name, object = object })
		return object
	end

	local function unverifiedToggle(tab, name, description, flag)
		local object
		object = tab:CreateToggle({
			Name = name,
			Description = description,
			Flag = PREFIX .. flag,
			CurrentValue = false,
			Callback = function(enabled)
				if enabled then
					notify(name, "Unverified: needs more data", 3)
					task.defer(function()
						if object then
							object.Set(false)
						end
					end)
				end
			end,
		})
		return registerToggle(name, object)
	end

	local function markDirty()
		statisticsDirty = true
	end

	local function clearStatConnections()
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		table.clear(statConnections)
	end

	local function bindLeaderstats(folder)
		clearStatConnections()
		leaderstatsFolder = folder
		if folder then
			local function bindChild(child)
				if child:IsA("ValueBase") then
					table.insert(statConnections, child.Changed:Connect(markDirty))
				end
				markDirty()
			end
			for _, child in ipairs(folder:GetChildren()) do
				bindChild(child)
			end
			table.insert(statConnections, folder.ChildAdded:Connect(bindChild))
			table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
		end
		markDirty()
	end

	local function buildLeaderstatsText()
		local folder = leaderstatsFolder
		if not folder or not folder.Parent then
			return "No data"
		end
		local entries = {}
		for _, child in ipairs(folder:GetChildren()) do
			if child:IsA("ValueBase") then
				table.insert(entries, { name = child.Name, text = child.Name .. ": " .. formatValue(child.Value) })
			end
		end
		if #entries == 0 then
			return "No data"
		end
		table.sort(entries, function(left, right)
			return left.name < right.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.text)
		end
		return table.concat(lines, "\n")
	end

	local function buildAttributesText()
		local entries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(entries, { name = name, text = name .. ": " .. formatValue(value) })
		end
		if #entries == 0 then
			return "No data"
		end
		table.sort(entries, function(left, right)
			return left.name < right.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.text)
		end
		return table.concat(lines, "\n")
	end

	local function buildGoalText()
		local lines = {}
		for _, statName in ipairs({ "Strength", "Rebirths" }) do
			local current = getStat(statName)
			if current == nil then
				table.insert(lines, statName .. ": No data")
			else
				local nextItem = nil
				for _, item in ipairs(goalLists[statName]) do
					if current < item.req then
						nextItem = item
						break
					end
				end
				if nextItem then
					table.insert(lines, statName .. ": " .. nextItem.label .. " | need " .. formatNumber(nextItem.req) .. " | have " .. formatNumber(current) .. " | left " .. formatNumber(nextItem.req - current))
				else
					table.insert(lines, statName .. ": all known requirements met")
				end
			end
		end
		return table.concat(lines, "\n")
	end

	local function buildStatusText()
		if #toggleEntries == 0 then
			return "No data"
		end
		local lines = {}
		for _, entry in ipairs(toggleEntries) do
			table.insert(lines, entry.name .. ": " .. (entry.object.State() and "ON" or "OFF"))
		end
		return table.concat(lines, "\n")
	end

	local statisticsTab = Window:CreateTab("Statistics", TAB_ICON)
	statisticsTab:CreateSection({ Name = "Live Values", Description = "Read-only view of leaderstats and player attributes" })
	local _, _, _, leaderstatsController = statisticsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
	local _, _, _, attributesController = statisticsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })

	table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" and child ~= leaderstatsFolder then
			bindLeaderstats(child)
		end
	end))
	table.insert(connections, LocalPlayer.ChildRemoved:Connect(function(child)
		if child == leaderstatsFolder then
			bindLeaderstats(nil)
		end
	end))
	table.insert(connections, LocalPlayer.AttributeChanged:Connect(markDirty))
	bindLeaderstats(LocalPlayer:FindFirstChild("leaderstats"))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and folder ~= leaderstatsFolder then
			bindLeaderstats(folder)
		end
	end)

	setLoop("StatisticsRefresh", true, function()
		return 0.75
	end, function()
		if statisticsDirty then
			statisticsDirty = false
			leaderstatsController:SetContent(buildLeaderstatsText())
			attributesController:SetContent(buildAttributesText())
		end
	end)

	local farmTab = Window:CreateTab("Auto Farm", TAB_ICON)
	farmTab:CreateSection({ Name = "Master", Description = "Follows the earn, claim, spend chain in order" })
	registerToggle("Auto Progress", farmTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Claims verified rewards then hatches the best egg you can afford, one action per tick",
		Flag = PREFIX .. "AutoProgress",
		CurrentValue = false,
		Callback = function(enabled)
			state.masterActive = enabled
			setLoop("AutoProgress", enabled, function()
				return intervalFor("HatchPet", state.progressDelay)
			end, function()
				if not getCharacter() then
					return
				end
				progressTick()
			end)
		end,
	}))
	farmTab:CreateSlider({
		Name = "Progress Delay",
		Description = "Seconds between Auto Progress ticks",
		Range = { 0.1, 10 },
		Increment = 0.1,
		CurrentValue = 1,
		Suffix = "s",
		Flag = PREFIX .. "ProgressDelay",
		Callback = function(value)
			state.progressDelay = value
		end,
	})
	farmTab:CreateSection({ Name = "Farm", Description = "Server side auto farm switch" })
	registerToggle("Auto Farm", farmTab:CreateToggle({
		Name = "Auto Farm",
		Description = "Sends the observed enable signal. Disabling is not observed so it cannot be sent",
		Flag = PREFIX .. "AutoFarm",
		CurrentValue = false,
		Callback = function(enabled)
			if enabled then
				fireRemote("AutoFarm", true)
			end
		end,
	}))
	local _, _, _, statusController = farmTab:CreateParagraph({ Title = "Running Automations", Content = "No data" })

	local progressTab = Window:CreateTab("Rebirth and Progress", TAB_ICON)
	progressTab:CreateSection({ Name = "Goals", Description = "Requirements computed from the Worlds and Eggs config" })
	local _, _, _, goalController = progressTab:CreateParagraph({ Title = "Next Goal", Content = "No data" })
	progressTab:CreateSection({ Name = "Rebirth", Description = "Rebirth requirement formula is not in the provided files" })

 local generation = generation or {}
 local rebirthRemote = ReplicatedStorage:FindFirstChild("RebirthPlayer")

 local function fireRebirth()
  if not rebirthRemote then return end
  pcall(function() rebirthRemote:FireServer(false) end)
 end

 local function setLoop(name, isActive, interval, fn)
  generation[name] = (generation[name] or 0) + 1
  local myGen = generation[name]
  if not isActive then return end
  task.spawn(function()
   while generation[name] == myGen do
    pcall(fn)
    task.wait(interval)
   end
  end)
 end

 local function autoRebirthCallback(state)
  if not rebirthRemote then
   Gui:Notify({Title = "Auto Rebirth", Content = "Unverified: needs more data", Duration = 4})
   return
  end
  setLoop("AutoRebirth", state, 30, function()
   fireRebirth()
  end)
 end

 progressTab:CreateToggle({
  Name = "Auto Rebirth",
  Description = "Fires RebirthPlayer(false) every 30 seconds",
  Flag = "RS_AutoRebirth",
  CurrentValue = false,
  Callback = autoRebirthCallback,
 })
 
	local shopTab = Window:CreateTab("Shop and Eggs", TAB_ICON)
	shopTab:CreateSection({ Name = "Eggs", Description = "Options come from the Eggs config sorted by cost" })
	local eggDropdown = shopTab:CreateDropdown({
		Name = "Egg",
		Description = "Egg used by Auto Hatch and the hatch button",
		Options = eggLabels,
		CurrentOption = eggLabels[1],
		MultipleOptions = false,
		Flag = PREFIX .. "EggSelect",
		Callback = function(option)
			if eggByLabel[option] then
				state.selectedEgg = eggByLabel[option]
			end
		end,
	})
	state.selectedEgg = eggByLabel[eggDropdown.State()] or eggIds[1]
	shopTab:CreateSlider({
		Name = "Hatch Delay",
		Description = "Seconds between hatch attempts",
		Range = { 0.1, 10 },
		Increment = 0.1,
		CurrentValue = 1,
		Suffix = "s",
		Flag = PREFIX .. "HatchDelay",
		Callback = function(value)
			state.hatchDelay = value
		end,
	})
	registerToggle("Auto Hatch", shopTab:CreateToggle({
		Name = "Auto Hatch",
		Description = "Hatches the selected egg one at a time when rebirths and gems allow it",
		Flag = PREFIX .. "AutoHatch",
		CurrentValue = false,
		Callback = function(enabled)
			setLoop("AutoHatch", enabled, function()
				return intervalFor("HatchPet", state.hatchDelay)
			end, function()
				if state.masterActive or not getCharacter() then
					return
				end
				hatchEgg(state.selectedEgg)
			end)
		end,
	}))
	shopTab:CreateButton({
		Name = "Hatch Selected Egg",
		Description = "Hatches the selected egg once if requirements are met",
		Interact = "Hatch",
		Callback = guardedButton("Hatch Selected Egg", function()
			if not hatchEgg(state.selectedEgg) then
				notify("Hatch", "Requirement not met or request rate limited", 3)
			end
		end),
	})

	local rewardsTab = Window:CreateTab("Rewards", TAB_ICON)
	rewardsTab:CreateSection({ Name = "Playtime and Daily", Description = "Only reward indexes seen in the spy log are used" })
	rewardsTab:CreateSlider({
		Name = "Claim Check Delay",
		Description = "Seconds between playtime reward checks",
		Range = { 1, 60 },
		Increment = 1,
		CurrentValue = 5,
		Suffix = "s",
		Flag = PREFIX .. "ClaimDelay",
		Callback = function(value)
			state.claimDelay = value
		end,
	})
	registerToggle("Auto Playtime Rewards", rewardsTab:CreateToggle({
		Name = "Auto Playtime Rewards",
		Description = "Claims playtime rewards 1 and 2 once their timers pass, counted from script start",
		Flag = PREFIX .. "AutoPlaytime",
		CurrentValue = false,
		Callback = function(enabled)
			setLoop("AutoPlaytime", enabled, function()
				return intervalFor("PlaytimeRewards", state.claimDelay)
			end, function()
				if state.masterActive or not getCharacter() then
					return
				end
				claimPlaytime()
			end)
		end,
	}))
	rewardsTab:CreateButton({
		Name = "Claim Daily Streak",
		Description = "Sends the observed daily streak claim for day 1",
		Interact = "Claim",
		Callback = guardedButton("Claim Daily Streak", function()
			if not claimDailyStreak() then
				notify("Daily Streak", "Not ready or already requested", 3)
			end
		end),
	})
	rewardsTab:CreateButton({
		Name = "Claim Daily Chest",
		Description = "Sends the observed daily chest claim",
		Interact = "Claim",
		Callback = guardedButton("Claim Daily Chest", function()
			if not claimDailyChest() then
				notify("Daily Chest", "Not ready or already requested", 3)
			end
		end),
	})

	local utilsTab = Window:CreateTab("Utils", TAB_ICON)
	utilsTab:CreateSection({ Name = "Utilities", Description = "General helpers" })
	registerToggle("Anti AFK", utilsTab:CreateToggle({
		Name = "Anti AFK",
		Description = "Prevents the idle kick using a virtual click when the executor supports it",
		Flag = PREFIX .. "AntiAfk",
		CurrentValue = false,
		Callback = function(enabled)
			if enabled then
				if antiAfkConnection then
					return
				end
				local okService, virtualUser = pcall(function()
					return game:GetService("VirtualUser")
				end)
				if not okService or not virtualUser then
					notifyOnce("noVirtualUser", "Anti AFK", "VirtualUser is not available")
					return
				end
				antiAfkConnection = LocalPlayer.Idled:Connect(function()
					pcall(function()
						virtualUser:CaptureController()
						virtualUser:ClickButton2(Vector2.new(0, 0))
					end)
				end)
				table.insert(connections, antiAfkConnection)
			elseif antiAfkConnection then
				antiAfkConnection:Disconnect()
				antiAfkConnection = nil
			end
		end,
	}))
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns off every automation toggle including Auto Progress",
		Interact = "Stop",
		Callback = guardedButton("Stop All Automation", function()
			for _, entry in ipairs(toggleEntries) do
				entry.object.Set(false)
			end
			for name in pairs(generation) do
				if not StatusLoops[name] then
					generation[name] = generation[name] + 1
				end
			end
			state.masterActive = false
			notify("Automation", "All automation stopped", 2)
		end),
	})

	local experimentalTab = Window:CreateTab("Experimental", TAB_ICON)
	experimentalTab:CreateSection({ Name = "Warning", Description = "Less verified actions. The server may reject them" })
	experimentalTab:CreateSlider({
		Name = "Spin Delay",
		Description = "Seconds between wheel spin attempts",
		Range = { 0.5, 30 },
		Increment = 0.5,
		CurrentValue = 2,
		Suffix = "s",
		Flag = PREFIX .. "SpinDelay",
		Callback = function(value)
			state.spinDelay = value
		end,
	})
	registerToggle("Auto Spin Wheel", experimentalTab:CreateToggle({
		Name = "Auto Spin Wheel",
		Description = "Warning: spin count is unknown. Pauses 30 seconds after the server says you have no spins",
		Flag = PREFIX .. "AutoSpin",
		CurrentValue = false,
		Callback = function(enabled)
			setLoop("AutoSpin", enabled, function()
				return intervalFor("SpinWheel", state.spinDelay)
			end, function()
				if not getCharacter() then
					return
				end
				spinWheel()
			end)
		end,
	}))
	unverifiedToggle(experimentalTab, "Auto Equip Pets", "Unverified: the pet id source was not found in the provided files, so this only notifies", "AutoEquip")
	experimentalTab:CreateButton({
		Name = "Friends Action",
		Description = "Unverified: the meaning of the observed argument is unknown, so this only notifies",
		Interact = "Check",
		Callback = guardedButton("Friends Action", function()
			notify("Friends Action", "Unverified: needs more data", 3)
		end),
	})

	setLoop("StatusRefresh", true, function()
		return 1
	end, function()
		goalController:SetContent(buildGoalText())
		statusController:SetContent(buildStatusText())
	end)

	local function unload()
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
		clearStatConnections()
		if antiAfkConnection then
			antiAfkConnection:Disconnect()
			antiAfkConnection = nil
		end
	end

	return {
		Tabs = { statisticsTab, farmTab, progressTab, shopTab, rewardsTab, utilsTab, experimentalTab },
		Unload = unload,
	}
end

return Framework