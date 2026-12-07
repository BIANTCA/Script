local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local CollectionService = game:GetService("CollectionService")
	local player = Players.LocalPlayer

	local connections = {}
	local statConnections = {}
	local generation = {}
	local automationToggles = {}
	local lastFire = {}
	local actionLocks = {}
	local notifiedKeys = {}
	local idleConn = nil
	local dataClient = nil
	local packets = nil
	local statsDirty = true
	local leaderstatsFolder = nil
	local leaderstatsParagraph = nil
	local attributesParagraph = nil
	local nextGoalParagraph = nil
	local purchaseBusy = false
	local ownedModel = nil
	local farmLogParagraph = nil
	local lastEquipBest = 0

	local Loaders = {}
	local loadedInfo = {}
	local loadingInfo = {}
	local loadFailures = {}

	local function requireInfo(name)
		if loadedInfo[name] ~= nil then
			return loadedInfo[name]
		end
		local loader = Loaders[name]
		if not loader or loadingInfo[name] then
			return {}
		end
		loadingInfo[name] = true
		local ok, result = pcall(loader)
		loadingInfo[name] = nil
		if ok and result ~= nil then
			loadedInfo[name] = result
		else
			loadedInfo[name] = {}
			table.insert(loadFailures, name)
		end
		return loadedInfo[name]
	end

	Loaders["EggInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("Utils_roll")
		local v_u_3 = {}
		local v4 = {
			["Common"] = {
				["Name"] = "Common",
				["Price"] = 100,
				["Weight"] = 1210,
				["HatchTime"] = 5,
				["Contents"] = nil,
				["Contents"] = {
					["Classic"] = 24,
					["Chilly"] = 20,
					["Builder"] = 17,
					["Noob"] = 14,
					["Bob"] = 11,
					["Candy"] = 8,
					["Yolked"] = 6
				}
			},
			["Basic"] = {
				["Name"] = "Basic",
				["Price"] = 250,
				["Weight"] = 790,
				["HatchTime"] = 15,
				["Contents"] = nil,
				["Contents"] = {
					["Farmer"] = 34,
					["Chef"] = 28,
					["Cop"] = 20,
					["Cowboy"] = 12,
					["Jester"] = 6
				}
			},
			["Cracked"] = {
				["Name"] = "Cracked",
				["Price"] = 500,
				["Weight"] = 500,
				["HatchTime"] = 45,
				["Contents"] = nil,
				["Contents"] = {
					["Pants"] = 35,
					["Snazzy"] = 28,
					["Bubbles"] = 22,
					["Shades"] = 15
				}
			},
			["Heat"] = {
				["Name"] = "Heat",
				["Price"] = 6000,
				["Weight"] = 350,
				["HatchTime"] = 120,
				["Contents"] = nil,
				["Font"] = nil,
				["Contents"] = {
					["Autumnal"] = 85,
					["Cooked"] = 10,
					["Guest"] = 5
				},
				["Font"] = Enum.Font.Fondamento
			},
			["Grassy"] = {
				["Name"] = "Grassy",
				["Price"] = 20000,
				["Weight"] = 275,
				["HatchTime"] = 180,
				["Contents"] = nil,
				["Contents"] = {
					["Explorer"] = 36,
					["Pirate"] = 30,
					["Bunny"] = 20,
					["Pumpkin"] = 10,
					["Overgrown"] = 4
				}
			},
			["Animal"] = {
				["Name"] = "Animal",
				["Price"] = 65000,
				["Weight"] = 200,
				["HatchTime"] = 240,
				["Contents"] = nil,
				["Contents"] = {
					["Doggy"] = 33,
					["Chicken"] = 30,
					["Mouse"] = 28,
					["Ducky"] = 5,
					["Dragon"] = 2.8,
					["Scales"] = 1.2
				}
			},
			["Void"] = {
				["Name"] = "Void",
				["Price"] = 220000,
				["Weight"] = 150,
				["HatchTime"] = 300,
				["Contents"] = nil,
				["Contents"] = {
					["Ghost"] = 36,
					["Vampire"] = 30,
					["PurpleMist"] = 22,
					["Void"] = 9,
					["Overlord"] = 3
				}
			},
			["Gem"] = {
				["Name"] = "Gem",
				["Price"] = 700000,
				["Weight"] = 100,
				["HatchTime"] = 360,
				["Contents"] = nil,
				["Contents"] = {
					["Diamond"] = 32,
					["Emerald"] = 28,
					["Ruby"] = 22,
					["Amethyst"] = 15,
					["Golden"] = 3
				}
			},
			["Rocket"] = {
				["Name"] = "Rocket",
				["Price"] = 1250000,
				["Weight"] = 66,
				["HatchTime"] = 540,
				["Contents"] = nil,
				["Contents"] = {
					["Eyeclops"] = 60,
					["Blarg"] = 39,
					["Radioactive"] = 1
				}
			},
			["Warrior"] = {
				["Name"] = "Warrior",
				["Price"] = 2000000,
				["Weight"] = 44,
				["HatchTime"] = 720,
				["Contents"] = nil,
				["Font"] = nil,
				["Contents"] = {
					["Sargeant"] = 40,
					["Explosive"] = 30,
					["Assassin"] = 17,
					["Samurai"] = 10,
					["Steampunk"] = 3
				},
				["Font"] = Enum.Font.SpecialElite
			},
			["Retro"] = {
				["Name"] = "Retro",
				["Price"] = 6000000,
				["Weight"] = 28,
				["HatchTime"] = 1080,
				["Contents"] = nil,
				["Font"] = "rbxassetid://12187371840",
				["Contents"] = {
					["OldSchool"] = 36,
					["Sk8r"] = 30,
					["PizzaBoy"] = 30.5,
					["Builderman"] = 2.5,
					["Shedletsky"] = 1
				}
			},
			["Planet"] = {
				["Name"] = "Planet",
				["Price"] = 20000000,
				["Weight"] = 18,
				["HatchTime"] = 1500,
				["Contents"] = nil,
				["Contents"] = {
					["Possessed"] = 38,
					["King"] = 32,
					["Toxic"] = 27,
					["Wizard"] = 3
				}
			},
			["Molten"] = {
				["Name"] = "Molten",
				["Price"] = 150000000,
				["Weight"] = 7,
				["HatchTime"] = 2700,
				["Contents"] = nil,
				["Contents"] = {
					["Shocked"] = 70,
					["Sunburst"] = 17,
					["Rich"] = 9,
					["Flaming"] = 4
				}
			},
			["Angel"] = {
				["Name"] = "Angel",
				["Price"] = 1500000000,
				["Weight"] = 2,
				["HatchTime"] = 3600,
				["Contents"] = nil,
				["Contents"] = {
					["Chromatic"] = 60,
					["Heavenly"] = 30,
					["Galactic"] = 10
				}
			},
			["Dragon"] = {
				["Name"] = "Dragon",
				["Price"] = 3000000000,
				["Weight"] = 1.2,
				["HatchTime"] = 4500,
				["Contents"] = nil,
				["Contents"] = {
					["Sakura"] = 34,
					["Lovestruck"] = 30,
					["Infernal"] = 22,
					["Blazing"] = 10,
					["Demon"] = 4
				}
			},
			["Arcane"] = {
				["Name"] = "Arcane",
				["Price"] = 6000000000,
				["Weight"] = 0.7,
				["HatchTime"] = 6300,
				["Contents"] = nil,
				["Contents"] = {
					["Mourner"] = 38,
					["Spirit"] = 30,
					["Abyss"] = 20,
					["Prism"] = 9,
					["Godly"] = 3
				}
			},
			["Beast"] = {
				["Name"] = "Beast",
				["Price"] = 15000000000,
				["Weight"] = 0.35,
				["HatchTime"] = 8400,
				["Contents"] = nil,
				["Contents"] = {
					["Gilded"] = 36,
					["Arcanist"] = 30,
					["Starfall"] = 20,
					["Supernova"] = 10,
					["Paradox"] = 4
				}
			},
			["Spectral"] = {
				["Name"] = "Spectral",
				["Price"] = 40000000000,
				["Weight"] = 0.15,
				["HatchTime"] = 10800,
				["Contents"] = nil,
				["Contents"] = {
					["Biohazard"] = 36,
					["Duchess"] = 30,
					["Jackpot"] = 20,
					["Kraken"] = 10,
					["Corrupted"] = 4
				}
			},
			["Tidal"] = {
				["Name"] = "Tidal",
				["Price"] = 100000000000,
				["Weight"] = 0.06,
				["HatchTime"] = 14400,
				["Contents"] = nil,
				["Contents"] = {
					["TidalVeil"] = 36,
					["Riptide"] = 30,
					["RubberDucky"] = 20,
					["AbyssalTide"] = 10,
					["MoonJelly"] = 4
				}
			},
			["Glitch"] = {
				["Name"] = "Glitch",
				["Price"] = 250000000000,
				["Weight"] = 0.025,
				["HatchTime"] = 21600,
				["Contents"] = nil,
				["Contents"] = {
					["Kernel"] = 36,
					["Bitcrush"] = 30,
					["Malware"] = 20,
					["Cyberpunk"] = 10,
					["NeonCircuit"] = 4
				}
			},
			["Galaxy"] = {
				["Name"] = "Galaxy",
				["Price"] = 600000000000,
				["Weight"] = 0.01,
				["HatchTime"] = 28800,
				["Contents"] = nil,
				["Contents"] = {
					["ArcaneArtery"] = 36,
					["Redvoid"] = 30,
					["Solaris"] = 20,
					["Nebula"] = 10,
					["EventHorizon"] = 4
				}
			},
			["Sakura"] = {
				["Name"] = "Sakura",
				["Price"] = 1500000000000,
				["Weight"] = 0.004,
				["HatchTime"] = 43200,
				["Contents"] = nil,
				["Contents"] = {
					["Love"] = 36,
					["CrimsonPeony"] = 30,
					["PinkFlame"] = 20,
					["SakuraReaper"] = 10,
					["Nova"] = 4
				}
			},
			["Lightning"] = {
				["Name"] = "Lightning",
				["Price"] = 4000000000000,
				["Weight"] = 0.0015,
				["HatchTime"] = 57600,
				["Contents"] = nil,
				["Contents"] = {
					["BriarWraith"] = 36,
					["RoyalTwist"] = 30,
					["AuroraCurtain"] = 20,
					["GravityWell"] = 10,
					["StormConduit"] = 4
				}
			},
			["Nightmare"] = {
				["Name"] = "Nightmare",
				["Price"] = 10000000000000,
				["Weight"] = 0.0006,
				["HatchTime"] = 72000,
				["Contents"] = nil,
				["Contents"] = {
					["HeatWave"] = 37,
					["CrimsonArc"] = 31,
					["CrimsonEclipse"] = 21,
					["LeviathanMaw"] = 10,
					["MagmaCore"] = 1
				}
			},
			["Ghost"] = {
				["Name"] = "Ghost",
				["Price"] = 25000000000000,
				["Weight"] = 0.00024,
				["HatchTime"] = 86400,
				["Contents"] = nil,
				["Contents"] = {
					["SoulShackles"] = 36,
					["LivingFear"] = 30,
					["SumiSpirit"] = 20,
					["StainedSanctum"] = 10,
					["TheWatcher"] = 4
				}
			},
			["Glacier"] = {
				["Name"] = "Glacier",
				["Price"] = 60000000000000,
				["Weight"] = 0.0001,
				["HatchTime"] = 100800,
				["Contents"] = nil,
				["Contents"] = {
					["PolarisCrown"] = 36,
					["FrostBite"] = 30,
					["GlacierBloom"] = 20,
					["GlacialTitan"] = 10,
					["GlacierCrown"] = 4
				}
			},
			["Bound"] = {
				["Name"] = "Bound",
				["Price"] = 150000000000000,
				["Weight"] = 0.00004,
				["HatchTime"] = 115200,
				["Contents"] = nil,
				["Contents"] = {
					["BloodHydra"] = 36,
					["FatalError"] = 30,
					["ScarletEclipse"] = 20,
					["BloodmoonOoze"] = 10,
					["DeadStar"] = 4
				}
			},
			["Volcano"] = {
				["Name"] = "Volcano",
				["Price"] = 375000000000000,
				["Weight"] = 0.000016,
				["HatchTime"] = 129600,
				["Contents"] = nil,
				["Contents"] = {
					["LavaLamp"] = 36,
					["MoltenBlood"] = 30,
					["SolarProminence"] = 20,
					["BlindRage"] = 10,
					["SacredFlame"] = 4
				}
			},
			["Mystic"] = {
				["Name"] = "Mystic",
				["Price"] = 950000000000000,
				["Weight"] = 6.4e-6,
				["HatchTime"] = 144000,
				["Contents"] = nil,
				["Contents"] = {
					["StoneAwakening"] = 36,
					["ThousandEdge"] = 30,
					["PrismGyre"] = 20,
					["AbyssalPressure"] = 10,
					["OceanOrb"] = 4
				}
			},
			["Illusion"] = {
				["Name"] = "Illusion",
				["Price"] = 2400000000000000,
				["Weight"] = 2.6e-6,
				["HatchTime"] = 158400,
				["Contents"] = nil,
				["Contents"] = {
					["IronClockwork"] = 36,
					["ReactorShell"] = 30,
					["ChronosEngine"] = 20,
					["IonMesh"] = 10,
					["InkRequiem"] = 4
				}
			},
			["Abyss"] = {
				["Name"] = "Abyss",
				["Price"] = 6000000000000000,
				["Weight"] = 1e-6,
				["HatchTime"] = 172800,
				["Contents"] = nil,
				["Contents"] = {
					["VioletSwell"] = 36,
					["RealityTear"] = 30,
					["VoidMaw"] = 20,
					["HeavenlyOrbit"] = 10,
					["CosmicSovereign"] = 4
				}
			},
			["Celestial"] = {
				["Name"] = "Celestial",
				["Price"] = 1.5e16,
				["Weight"] = 4e-7,
				["HatchTime"] = 187200,
				["Contents"] = nil,
				["Contents"] = {
					["HopeEternal"] = 36,
					["GlassCannon"] = 30,
					["WhiteNoise"] = 20,
					["QuicksilverRise"] = 10,
					["Thunderstrike"] = 4
				}
			},
			["Droid"] = {
				["Name"] = "Droid",
				["Price"] = 3.75e16,
				["Weight"] = 1.6e-7,
				["HatchTime"] = 201600,
				["Contents"] = nil,
				["Contents"] = {
					["TesseractBlack"] = 36,
					["ChronoTyrantBlack"] = 30,
					["ClockworkBlack"] = 20,
					["BinaryBlack"] = 10,
					["GlitchBlack"] = 4
				}
			},
			["Golem"] = {
				["Name"] = "Golem",
				["Price"] = 9.5e16,
				["Weight"] = 6.4e-8,
				["HatchTime"] = 216000,
				["Contents"] = nil,
				["Contents"] = {
					["BloodSupernovaYellow"] = 36,
					["TidalYellow"] = 30,
					["DNAYellow"] = 20,
					["NatureYellow"] = 10,
					["MagmaYellow"] = 4
				}
			},
			["BloodMoon"] = {
				["Name"] = "Blood Moon",
				["Price"] = 2.4e17,
				["Weight"] = 2.6e-8,
				["HatchTime"] = 230400,
				["Contents"] = nil,
				["Contents"] = {
					["DragonPearl"] = 36,
					["CrimsonSingularity"] = 30,
					["TotalEclipse"] = 20,
					["BloodTide"] = 10,
					["SaturnRed"] = 4
				}
			},
			["Divine"] = {
				["Name"] = "Divine",
				["Price"] = 10000000,
				["Weight"] = 0,
				["HatchTime"] = 10,
				["Exclusive"] = true,
				["Contents"] = nil,
				["Contents"] = {
					["Glitch"] = 40,
					["Aurora"] = 30,
					["Binary"] = 15,
					["Aquamarine"] = 10,
					["Velocity"] = 5
				}
			},
			["Halloween"] = {
				["Name"] = "Halloween",
				["Price"] = 4000000000,
				["Weight"] = 0,
				["HatchTime"] = 10,
				["Exclusive"] = true,
				["Contents"] = nil,
				["Contents"] = {
					["Scrapheap"] = 40,
					["Specter"] = 30,
					["Molten"] = 17,
					["Doomsday"] = 9,
					["PumpkinZombie"] = 4
				}
			},
			["Gamma"] = {
				["Name"] = "Gamma",
				["Price"] = 4000000000,
				["Weight"] = 0,
				["HatchTime"] = 10,
				["Exclusive"] = true,
				["Contents"] = nil,
				["Contents"] = {
					["PoisonIvy"] = 40,
					["TectonicRift"] = 30,
					["BloodEclipse"] = 17,
					["FracturedMind"] = 9,
					["CrimsonVein"] = 4
				}
			}
		}
		v_u_3.Content = v4
		function v_u_3.Get(p5)
			local v6 = v_u_3.Content[p5]
			if v6 then
				return v6
			end
			error((("Could not find egg with id %*"):format(p5)))
		end
		v_u_3.LuckStrength = 1.5
		local v_u_7 = {}
		for v8, v9 in v_u_3.Content do
			if v9.Exclusive then
				continue
			end
			v_u_7[v8] = v9.Weight
		end
		function v_u_3.GetWeights(p10, p11)
			local v12
			if p10 == nil then
				v12 = false
			else
				v12 = p10 > 0
			end
			local v13
			if p11 == nil then
				v13 = false
			else
				v13 = next(p11) ~= nil
			end
			if not (v12 or v13) then
				return v_u_7
			end
			local v14 = not v12 and 1 or 1 / (1 + v_u_3.LuckStrength * p10)
			local v15 = {}
			for v16, v17 in v_u_7 do
				v15[v16] = v17 ^ v14 * (p11 and (p11[v16] or 1) or 1)
			end
			return v15
		end
		function v_u_3.Roll(p18, p19)
			return v_u_2(v_u_3.GetWeights(p18, p19))
		end
		function v_u_3.RollContents(p20)
			local v21 = v_u_3.Get(p20)
			if v21 then
				return v_u_2(v21.Contents)
			else
				return nil
			end
		end
		v_u_3.SellRefund = 0.25
		function v_u_3.CalculateValue(p22)
			local v23 = v_u_3.Content[p22]
			if not v23 then
				return 0
			end
			local v24 = v23.Price * v_u_3.SellRefund
			return math.floor(v24)
		end
		function v_u_3.ApplyFont(p25, p26)
			local v27 = v_u_3.Content[p26]
			if v27 then
				v27 = v27.Font
			end
			if v27 == nil then
				return
			else
				local v28 = p25.FontFace
				if typeof(v27) == "Font" then
					p25.FontFace = v27
					return
				elseif typeof(v27) == "EnumItem" then
					p25.FontFace = Font.new(Font.fromEnum(v27).Family, v28.Weight, v28.Style)
				elseif typeof(v27) == "string" then
					if not v27:find("://") then
						v27 = ("rbxasset://fonts/families/%*.json"):format(v27)
					end
					p25.FontFace = Font.new(v27, v28.Weight, v28.Style)
				end
			end
		end
		function v_u_3.GetAll()
			return v_u_3.Content
		end
		local v_u_29 = nil
		function v_u_3.GetSource(p30)
			if not v_u_29 then
				v_u_29 = {}
				for v31, v32 in v_u_3.Content do
					local v33 = 0
					for _, v34 in v32.Contents do
						v33 = v33 + v34
					end
					for v35, v36 in v32.Contents do
						v_u_29[v35] = {
							["Egg"] = v31,
							["Chance"] = v36 / v33 * 100
						}
					end
				end
			end
			local v37 = v_u_29[p30]
			if v37 then
				return v37.Egg, v37.Chance
			else
				return nil, nil
			end
		end
		return v_u_3
	end

	Loaders["EnclosureInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		requireInfo("ThemeInfo")
		local v_u_5 = {
			["Prices"] = {
				2000,
				75000,
				1500000,
				35000000,
				100000000,
				5000000000,
				45000000000
			},
			["MaxZombies"] = 5,
			["StartingUnlocks"] = {
				["1"] = true
			},
			["GetPrice"] = function(p2)
				local v3 = v_u_5.Prices
				local v4 = #v3
				return v3[math.clamp(p2, 1, v4)]
			end
		}
		return v_u_5
	end

	Loaders["FoodInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("SizeInfo")
		local v_u_3 = {
			["RestockInterval"] = 300,
			["Content"] = {
				["RedApple"] = {
					["Name"] = "Red Apple",
					["Rarity"] = "Common",
					["Order"] = 1,
					["Growth"] = 0.1,
					["Price"] = 250000,
					["StockChance"] = 1,
					["StockMin"] = 2,
					["StockMax"] = 3
				},
				["Pineapple"] = {
					["Name"] = "Pineapple",
					["Rarity"] = "Rare",
					["Order"] = 2,
					["Growth"] = 0.2,
					["Price"] = 2500000,
					["StockChance"] = 0.35,
					["StockMin"] = 1,
					["StockMax"] = 2
				},
				["Tortilla"] = {
					["Name"] = "Tortilla",
					["Rarity"] = "Epic",
					["Order"] = 3,
					["Growth"] = 0.35,
					["Price"] = 25000000,
					["StockChance"] = 0.2,
					["StockMin"] = 1,
					["StockMax"] = 1
				},
				["Sandwich"] = {
					["Name"] = "Sandwich",
					["Rarity"] = "Legendary",
					["Order"] = 4,
					["Growth"] = 0.5,
					["Price"] = 250000000,
					["StockChance"] = 0.075,
					["StockMin"] = 1,
					["StockMax"] = 1
				},
				["Croissant"] = {
					["Name"] = "Croissant",
					["Rarity"] = "Godly",
					["Order"] = 5,
					["Growth"] = 0.8,
					["Price"] = 2500000000,
					["StockChance"] = 0.02,
					["StockMin"] = 1,
					["StockMax"] = 1
				}
			},
			["Renamed"] = {
				["Cupcake"] = "Croissant"
			}
		}
		local v_u_4 = {}
		for v5 in v_u_3.Content do
			table.insert(v_u_4, v5)
		end
		table.sort(v_u_4, function(p6, p7)
			return v_u_3.Content[p6].Order < v_u_3.Content[p7].Order
		end)
		function v_u_3.Get(p8)
			return v_u_3.Content[p8]
		end
		function v_u_3.GetOrdered()
			return v_u_4
		end
		function v_u_3.GetWindow(p9)
			return p9 // v_u_3.RestockInterval
		end
		function v_u_3.GetRestockTime(p10)
			return (p10 + 1) * v_u_3.RestockInterval
		end
		function v_u_3.GetStock(p11, p12)
			local v13 = Random.new(p11 * 7919 + (p12 or 0) * 104729)
			local v14 = {}
			for _, v15 in v_u_4 do
				local v16 = v_u_3.Content[v15]
				v14[v15] = v13:NextNumber() >= v16.StockChance and 0 or v13:NextInteger(v16.StockMin, v16.StockMax)
			end
			if v14[v_u_4[1]] == 0 then
				v14[v_u_4[1]] = v_u_3.Content[v_u_4[1]].StockMin
			end
			return v14
		end
		function v_u_3.GetPrice(p17)
			local v18 = v_u_3.Content[p17]
			return not v18 and (1 / 0) or v18.Price
		end
		function v_u_3.Grow(p19, p20)
			local v21 = v_u_3.Content[p20]
			local v22 = v_u_2.Normalize(p19)
			if v21 then
				return v_u_2.Normalize(v22 + v21.Growth)
			else
				return v22
			end
		end
		function v_u_3.IsMaxSize(p23)
			return v_u_2.Normalize(p23) >= v_u_2.Max
		end
		return v_u_3
	end

	Loaders["FusionInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("ZombieInfo")
		local v_u_46 = {
			["Duration"] = 7200,
			["MinTubes"] = 2,
			["MaxTubes"] = 5,
			["Slots"] = {
				"Head",
				"Torso",
				"Left Arm",
				"Right Arm",
				"Left Leg",
				"Right Leg"
			},
			["SlotNames"] = {
				["Head"] = "Head",
				["Torso"] = "Body",
				["Left Arm"] = "Left Arm",
				["Right Arm"] = "Right Arm",
				["Left Leg"] = "Left Leg",
				["Right Leg"] = "Right Leg"
			},
			["Qualities"] = {
				{
					["Name"] = "Unstable",
					["Multiplier"] = 0.5,
					["Weight"] = 40,
					["Colour"] = nil,
					["Colour"] = Color3.fromRGB(170, 170, 170)
				},
				{
					["Name"] = "Stable",
					["Multiplier"] = 0.65,
					["Weight"] = 30,
					["Colour"] = nil,
					["Colour"] = Color3.fromRGB(90, 220, 110)
				},
				{
					["Name"] = "Strong",
					["Multiplier"] = 0.8,
					["Weight"] = 18,
					["Colour"] = nil,
					["Colour"] = Color3.fromRGB(70, 160, 255)
				},
				{
					["Name"] = "Perfect",
					["Multiplier"] = 1,
					["Weight"] = 9,
					["Colour"] = nil,
					["Colour"] = Color3.fromRGB(190, 90, 255)
				},
				{
					["Name"] = "Overcharged",
					["Multiplier"] = 1.3,
					["Weight"] = 3,
					["Colour"] = nil,
					["Colour"] = Color3.fromRGB(255, 190, 40)
				}
			},
			["GetWeights"] = function(p3)
				local v4 = {}
				for v5, v6 in v_u_46.Qualities do
					v4[v5] = v6.Weight * (math.max(p3 or 0, 0) + 1) ^ (v5 - 1)
				end
				return v4
			end,
			["GetChances"] = function(p7)
				local v8 = v_u_46.GetWeights(p7)
				local v9 = 0
				for _, v10 in v8 do
					v9 = v9 + v10
				end
				local v11 = {}
				for v12, v13 in v8 do
					v11[v12] = v13 / v9
				end
				return v11
			end,
			["RollQuality"] = function(p14, p15)
				local v16 = v_u_46.GetWeights(p14)
				local v17 = 0
				for _, v18 in v16 do
					v17 = v17 + v18
				end
				local v19 = (p15 or Random.new()):NextNumber() * v17
				for v20, v21 in v16 do
					v19 = v19 - v21
					if v19 > 0 then
						continue
					end
					return v20
				end
				return #v16
			end,
			["CanUse"] = function(p22)
				if v_u_2.IsFused(p22) then
					return false, "Fused zombies cannot be fused again!"
				elseif v_u_2.Content[p22] then
					if v_u_2.Content[p22].Relative then
						return false, "\"% of best\" zombies cannot be fused!"
					else
						return true, ""
					end
				else
					return false, "That zombie cannot be fused!"
				end
			end,
			["EncodeBuild"] = function(p23)
				local v24 = {}
				for _, v25 in v_u_46.Slots do
					local v26 = p23[v25] or 0
					local v27 = tostring(v26)
					table.insert(v24, v27)
				end
				return table.concat(v24, ",")
			end,
			["DecodeBuild"] = function(p28)
				local v29 = {}
				if typeof(p28) ~= "string" then
					return v29
				end
				local v30 = 0
				for v31 in p28:gmatch("[^,]+") do
					v30 = v30 + 1
					local v32 = v_u_46.Slots[v30]
					local v33 = tonumber(v31)
					if not v32 or (not v33 or v33 <= 0) then
						continue
					end
					v29[v32] = v33
				end
				return v29
			end,
			["DefaultBuild"] = function(p34)
				local v35 = {}
				if #p34 == 0 then
					return v35
				end
				local v36 = 0
				local v37 = {
					["Left Arm"] = "Right Arm",
					["Left Leg"] = "Right Leg"
				}
				for _, v38 in {
					"Head",
					"Torso",
					"Left Arm",
					"Right Arm",
					"Left Leg",
					"Right Leg"
				} do
					if v35[v38] then
						continue
					end
					v36 = v36 % #p34 + 1
					v35[v38] = p34[v36]
					local v39 = v37[v38]
					if not v39 or #p34 > 4 then
						continue
					end
					v35[v39] = p34[v36]
				end
				return v35
			end,
			["ValidateBuild"] = function(p40, p41)
				local v42 = {}
				for _, v43 in v_u_46.Slots do
					local v44 = p40[v43]
					if not (v44 and p41[v44]) then
						return false, ("Pick a zombie for the %*!"):format(v_u_46.SlotNames[v43])
					end
					v42[v44] = true
				end
				for v45 in p41 do
					if v42[v45] then
						continue
					end
					return false, "Every zombie in the tubes has to give at least one limb!"
				end
				return true, ""
			end
		}
		return v_u_46
	end

	Loaders["HatInfo"] = function()
		local v_u_1 = game:GetService("ReplicatedFirst")
		local v_u_2 = {}
		local v3 = {
			["FedoraCrate"] = {
				["Name"] = "Fedora Crate",
				["Folder"] = "Fedora Crate",
				["Slot"] = "Hat",
				["Order"] = 3,
				["Price"] = 25000000000,
				["Hats"] = nil,
				["Hats"] = {
					{
						["AssetId"] = 1029025,
						["Name"] = "The Classic ROBLOX Fedora",
						["Chance"] = 29.2,
						["Boost"] = 15
					},
					{
						["AssetId"] = 1285307,
						["Name"] = "Sparkle Time Fedora",
						["Chance"] = 20.7,
						["Boost"] = 16
					},
					{
						["AssetId"] = 98346834,
						["Name"] = "Bluesteel Fedora",
						["Chance"] = 14.8,
						["Boost"] = 16
					},
					{
						["AssetId"] = 1016143686,
						["Name"] = "White Sparkle Time Fedora",
						["Chance"] = 10.5,
						["Boost"] = 16
					},
					{
						["AssetId"] = 215751161,
						["Name"] = "Orange Sparkle Time Fedora",
						["Chance"] = 7.5,
						["Boost"] = 17
					},
					{
						["AssetId"] = 493476042,
						["Name"] = "Sky Blue Sparkle Time Fedora",
						["Chance"] = 5.3,
						["Boost"] = 18
					},
					{
						["AssetId"] = 147180077,
						["Name"] = "Teal Sparkle Time Fedora",
						["Chance"] = 3.8,
						["Boost"] = 19
					},
					{
						["AssetId"] = 100929604,
						["Name"] = "Green Sparkle Time Fedora",
						["Chance"] = 2.7,
						["Boost"] = 19
					},
					{
						["AssetId"] = 334663683,
						["Name"] = "Pink Sparkle Time Fedora",
						["Chance"] = 1.9,
						["Boost"] = 20
					},
					{
						["AssetId"] = 259423244,
						["Name"] = "Black Sparkle Time Fedora",
						["Chance"] = 1.4,
						["Boost"] = 20
					},
					{
						["AssetId"] = 63043890,
						["Name"] = "Purple Sparkle Time Fedora",
						["Chance"] = 1,
						["Boost"] = 21
					},
					{
						["AssetId"] = 119916949,
						["Name"] = "Midnight Blue Sparkle Time Fedora",
						["Chance"] = 0.7,
						["Boost"] = 21
					},
					{
						["AssetId"] = 72082328,
						["Name"] = "Red Sparkle Time Fedora",
						["Chance"] = 0.5,
						["Boost"] = 22
					}
				}
			},
			["AccessoryCrate"] = {
				["Name"] = "Accessory Crate",
				["Folder"] = "Accessory Crate",
				["Slot"] = "Accessory",
				["Order"] = 2,
				["Price"] = 2500000000,
				["Hats"] = nil,
				["Hats"] = {
					{
						["AssetId"] = 172309919,
						["Name"] = "Workclock Headphones",
						["Chance"] = 31.7,
						["Boost"] = 10
					},
					{
						["AssetId"] = 187848395,
						["Name"] = "Workclock Shades",
						["Chance"] = 21.8,
						["Boost"] = 11
					},
					{
						["AssetId"] = 1235488,
						["Name"] = "Clockwork\'s Headphones",
						["Chance"] = 15,
						["Boost"] = 12
					},
					{
						["AssetId"] = 11748356,
						["Name"] = "Clockwork\'s Shades",
						["Chance"] = 10.3,
						["Boost"] = 13
					},
					{
						["AssetId"] = 1125510,
						["Name"] = "The Void Star",
						["Chance"] = 7.1,
						["Boost"] = 14
					},
					{
						["AssetId"] = 1191135761,
						["Name"] = "Red Void Star",
						["Chance"] = 4.9,
						["Boost"] = 15
					},
					{
						["AssetId"] = 1323384,
						["Name"] = "The Ice Crown",
						["Chance"] = 3.4,
						["Boost"] = 16
					},
					{
						["AssetId"] = 215718515,
						["Name"] = "Fiery Horns of the Netherworld",
						["Chance"] = 2.3,
						["Boost"] = 17
					},
					{
						["AssetId"] = 74891470,
						["Name"] = "Frozen Horns of the Frigid Planes",
						["Chance"] = 1.6,
						["Boost"] = 17
					},
					{
						["AssetId"] = 42211680,
						["Name"] = "Red Domino Crown",
						["Chance"] = 1.1,
						["Boost"] = 18
					},
					{
						["AssetId"] = 1031429,
						["Name"] = "Domino Crown",
						["Chance"] = 0.8,
						["Boost"] = 19
					}
				}
			},
			["ValkyrieCrate"] = {
				["Name"] = "Valkyrie Crate",
				["Folder"] = "Valkyrie Crate",
				["Slot"] = "Hat",
				["Order"] = 1,
				["Price"] = 250000000,
				["Hats"] = nil,
				["Hats"] = {
					{
						["AssetId"] = 1402432199,
						["Name"] = "Violet Valkyrie",
						["Chance"] = 48.1,
						["Boost"] = 5
					},
					{
						["AssetId"] = 1365767,
						["Name"] = "Valkyrie Helm",
						["Chance"] = 25.5,
						["Boost"] = 6
					},
					{
						["AssetId"] = 4390891467,
						["Name"] = "Ice Valkyrie",
						["Chance"] = 13.5,
						["Boost"] = 9
					},
					{
						["AssetId"] = 1180433861,
						["Name"] = "Sparkle Time Valkyrie",
						["Chance"] = 7.1,
						["Boost"] = 11
					},
					{
						["AssetId"] = 2830437685,
						["Name"] = "Emerald Valkyrie",
						["Chance"] = 3.8,
						["Boost"] = 14
					},
					{
						["AssetId"] = 124730194,
						["Name"] = "Blackvalk",
						["Chance"] = 2,
						["Boost"] = 15
					}
				}
			},
			["FederationCrate"] = {
				["Name"] = "Federation Crate",
				["Folder"] = "Federation Crate",
				["Slot"] = "Hat",
				["Order"] = 4,
				["Price"] = 250000000000,
				["Hats"] = nil,
				["Hats"] = {
					{
						["AssetId"] = 1180419124,
						["Name"] = "Disgraced Baron of the Federation",
						["Chance"] = 48.1,
						["Boost"] = 20
					},
					{
						["AssetId"] = 146134358,
						["Name"] = "Earl of the Federation",
						["Chance"] = 25.5,
						["Boost"] = 22
					},
					{
						["AssetId"] = 123100016173083,
						["Name"] = "Dowager of the Federation",
						["Chance"] = 13.5,
						["Boost"] = 23
					},
					{
						["AssetId"] = 293316452,
						["Name"] = "Archduke of the Federation",
						["Chance"] = 7.1,
						["Boost"] = 25
					},
					{
						["AssetId"] = 128158708,
						["Name"] = "Duke of the Federation",
						["Chance"] = 3.8,
						["Boost"] = 26
					},
					{
						["AssetId"] = 88885069,
						["Name"] = "Lord of the Federation",
						["Chance"] = 2,
						["Boost"] = 28
					}
				}
			},
			["DominusCrate"] = {
				["Name"] = "Dominus Crate",
				["Folder"] = "Dominus Crate",
				["Slot"] = "Hat",
				["Order"] = 5,
				["Price"] = 2500000000000,
				["Hats"] = nil,
				["Hats"] = {
					{
						["AssetId"] = 96103379,
						["Name"] = "Dominus Vespertilio",
						["Chance"] = 36.9,
						["Boost"] = 26
					},
					{
						["AssetId"] = 250395631,
						["Name"] = "Dominus Rex",
						["Chance"] = 23.5,
						["Boost"] = 27
					},
					{
						["AssetId"] = 64444871,
						["Name"] = "Dominus Messor",
						["Chance"] = 15,
						["Boost"] = 29
					},
					{
						["AssetId"] = 138932314,
						["Name"] = "Dominus Aureus",
						["Chance"] = 9.5,
						["Boost"] = 30
					},
					{
						["AssetId"] = 335080779,
						["Name"] = "Dominus Pittacium",
						["Chance"] = 6.1,
						["Boost"] = 31
					},
					{
						["AssetId"] = 162067148,
						["Name"] = "Dominus Astra",
						["Chance"] = 3.9,
						["Boost"] = 32
					},
					{
						["AssetId"] = 31101391,
						["Name"] = "Dominus Infernus",
						["Chance"] = 2.5,
						["Boost"] = 33
					},
					{
						["AssetId"] = 48545806,
						["Name"] = "Dominus Frigidus",
						["Chance"] = 1.6,
						["Boost"] = 34
					},
					{
						["AssetId"] = 21070012,
						["Name"] = "Dominus Empyreus",
						["Chance"] = 1,
						["Boost"] = 35
					}
				}
			},
			["LimitedHats"] = {
				["Name"] = "Limited Hats",
				["Folder"] = "Limited Hats",
				["Slot"] = "Hat",
				["Order"] = 6,
				["Price"] = 0,
				["Hidden"] = true,
				["Hats"] = nil,
				["Hats"] = {
					{
						["AssetId"] = 93762663362787,
						["Name"] = "Shedletsekkar",
						["Chance"] = 0.1,
						["Boost"] = 50
					}
				}
			}
		}
		v_u_2.Content = v3
		v_u_2.Slots = { "Hat", "Accessory" }
		v_u_2.MaxWorn = 3
		local v_u_4 = {}
		local v_u_5 = {}
		local v_u_6 = {
			{
				["Name"] = "Common",
				["Min"] = 20
			},
			{
				["Name"] = "Rare",
				["Min"] = 10
			},
			{
				["Name"] = "Epic",
				["Min"] = 4
			},
			{
				["Name"] = "Legendary",
				["Min"] = 1.5
			},
			{
				["Name"] = "Godly",
				["Min"] = 0.8
			},
			{
				["Name"] = "Divine",
				["Min"] = 0
			}
		}
		for v7, v8 in v_u_2.Content do
			if not v8.Hidden then
				table.insert(v_u_5, v7)
			end
			for v9, v10 in v8.Hats do
				local v11 = v10.AssetId
				v_u_4[tostring(v11)] = {
					["Hat"] = v10,
					["Crate"] = v7,
					["Rank"] = v9
				}
			end
		end
		table.sort(v_u_5, function(p12, p13)
			return v_u_2.Content[p12].Order < v_u_2.Content[p13].Order
		end)
		function v_u_2.Get(p14)
			return v_u_2.Content[p14]
		end
		function v_u_2.GetOrdered()
			return v_u_5
		end
		function v_u_2.GetHat(p15)
			local v16 = v_u_4[tostring(p15)]
			if v16 then
				return v16.Hat, v16.Crate, v16.Rank
			else
				return nil, nil, nil
			end
		end
		function v_u_2.GetSlot(p17)
			local v18 = v_u_4[tostring(p17)]
			if v18 then
				return v_u_2.Content[v18.Crate].Slot
			else
				return nil
			end
		end
		function v_u_2.GetWorn(p19)
			local v20 = {}
			if type(p19) ~= "table" then
				return v20
			end
			local v21 = p19.Hats
			if type(v21) == "table" then
				for _, v22 in p19.Hats do
					local v23 = tostring(v22)
					table.insert(v20, v23)
				end
			end
			if p19.Hat then
				local v24 = p19.Hat
				local v25 = tostring(v24)
				table.insert(v20, v25)
			end
			if p19.Accessory then
				local v26 = p19.Accessory
				local v27 = tostring(v26)
				table.insert(v20, v27)
			end
			return v20
		end
		function v_u_2.SetWorn(p28, p29)
			if #p29 <= 0 then
				p29 = nil
			end
			p28.Hats = p29
			p28.Hat = nil
			p28.Accessory = nil
		end
		function v_u_2.Decide(p30, p31)
			local v32
			if p31 then
				v32 = v_u_4[p31]
			else
				v32 = nil
			end
			if v32 then
				local v33 = v_u_2.Content[v32.Crate].Slot == "Hat"
				for v34 = #p30, 1, -1 do
					local v35 = p30[v34]
					local v36 = v_u_4[v35]
					if v35 ~= p31 and (not v33 or (not v36 or v36.Crate ~= v32.Crate)) then
						continue
					end
					return "Remove", v35
				end
				if #p30 < v_u_2.MaxWorn then
					return "Add", p31
				end
			end
			local v37 = p30[#p30]
			if v37 then
				return "Remove", v37
			else
				return nil, nil
			end
		end
		function v_u_2.GetBoost(p38)
			local v39 = 0
			for _, v40 in p38 or {} do
				local v41 = v_u_4[tostring(v40)]
				if not v41 then
					continue
				end
				v39 = v39 + v41.Hat.Boost
			end
			return v39
		end
		function v_u_2.FormatBoost(p42)
			return ("+%*%% Cash"):format(p42)
		end
		function v_u_2.GetBest(p43)
			local v44 = v_u_2.Content[p43]
			if v44 then
				v44 = v44.Hats[#v44.Hats]
			end
			return v44
		end
		function v_u_2.GetTier(p45)
			for _, v46 in v_u_6 do
				if v46.Min > p45 then
					continue
				end
				return v46.Name
			end
			return v_u_6[#v_u_6].Name
		end
		function v_u_2.FormatChance(p47)
			return ("%*%%"):format((string.format("%.1f", p47)))
		end
		function v_u_2.GetThumbnail(p48)
			return string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", p48)
		end
		function v_u_2.GetModel(p49)
			local v50 = v_u_4[tostring(p49)]
			if not v50 then
				return nil
			end
			local v51 = v_u_1:WaitForChild("Assets"):WaitForChild("Models"):FindFirstChild("ZombieCrates")
			if v51 then
				v51 = v51:FindFirstChild(v_u_2.Content[v50.Crate].Folder)
			end
			if v51 then
				v51 = v51:FindFirstChild(v50.Hat.Name)
			end
			return v51
		end
		function v_u_2.Roll(p52, p53)
			local v54 = v_u_2.Content[p52]
			local v55 = 0
			for _, v56 in v54.Hats do
				v55 = v55 + v56.Chance
			end
			local v57 = (p53 or Random.new()):NextNumber() * v55
			for _, v58 in v54.Hats do
				v57 = v57 - v58.Chance
				if v57 > 0 then
					continue
				end
				return v58
			end
			return v54.Hats[#v54.Hats]
		end
		return v_u_2
	end

	Loaders["LeaderboardInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("Utils_numberFormat")
		local v_u_19 = {
			["Top"] = 10,
			["Refresh"] = 120,
			["FolderName"] = "Leaderboards",
			["Boards"] = {
				["MostCash"] = {
					["Store"] = "Cash",
					["Column"] = "Cash",
					["Logarithmic"] = true
				},
				["Playtime"] = {
					["Store"] = "TimePlayed",
					["Column"] = "Time"
				},
				["MostIndexed"] = {
					["Store"] = "Indexed",
					["Column"] = "Indexed"
				}
			},
			["Encode"] = function(p3, p4)
				local v5 = math.max(p4, 0)
				if not v_u_19.Boards[p3].Logarithmic then
					return math.floor(v5)
				end
				local v6 = v5 + 1
				local v7 = math.log10(v6) * 10000000000000
				return math.floor(v7)
			end,
			["Decode"] = function(p8, p9)
				if not v_u_19.Boards[p8].Logarithmic then
					return p9
				end
				local v10 = 10 ^ (p9 / 10000000000000) - 1
				local v11 = math.max(v10, 0)
				if v11 < 1000000000000 then
					local v12 = v11 + 0.5
					return math.floor(v12)
				end
				local v13 = math.log10(v11)
				local v14 = 10 ^ (math.floor(v13) - 12 + 1)
				local v15 = v11 / v14 + 0.5
				return math.floor(v15) * v14
			end,
			["Format"] = function(p16, p17)
				if p16 == "MostCash" then
					return ("$%*"):format((v_u_2(p17)))
				end
				if p16 == "Playtime" then
					return ("%*h %*m"):format(p17 // 3600, p17 % 3600 // 60)
				end
				local v18 = math.floor(p17)
				return tostring(v18)
			end
		}
		return v_u_19
	end

	Loaders["LimitedInfo"] = function()
		local v_u_5 = {
			["Tag"] = "LimitedStand",
			["Content"] = {
				["LimitedInfernal"] = {
					["ZombieID"] = "LimitedInfernal",
					["Stock"] = 1000,
					["Product"] = "LimitedInfernal"
				},
				["LimitedFrostbite"] = {
					["ZombieID"] = "LimitedFrostbite",
					["Stock"] = 800,
					["Product"] = "LimitedFrostbite"
				},
				["LimitedToxicity"] = {
					["ZombieID"] = "LimitedToxicity",
					["Stock"] = 600,
					["Product"] = "LimitedToxicity"
				},
				["LimitedShedletsekkar"] = {
					["HatID"] = "93762663362787",
					["Stock"] = 1000,
					["Product"] = "LimitedShedletsekkar"
				}
			},
			["SoldAttribute"] = function(p1)
				return ("%*Sold"):format(p1)
			end,
			["GetLeft"] = function(p2)
				local v3 = v_u_5.Content[p2]
				if not v3 then
					return 0
				end
				local v4 = v3.Stock - (workspace:GetAttribute(v_u_5.SoldAttribute(p2)) or 0)
				return math.max(v4, 0)
			end
		}
		return v_u_5
	end

	Loaders["PlazaInfo"] = function()
		local v_u_3 = {
			["RequiredDiscoveries"] = 100,
			["IsUnlocked"] = function(p1)
				return v_u_3.RequiredDiscoveries <= p1
			end,
			["LockedMessage"] = function(p2)
				return ("Discover %* Index entries to unlock the Trade Plaza! (%*/%*)"):format(v_u_3.RequiredDiscoveries, p2, v_u_3.RequiredDiscoveries)
			end
		}
		return v_u_3
	end

	Loaders["RatingInfo"] = function()
		local v_u_13 = {
			["MaxStars"] = 5,
			["BoostPerStep"] = 0.05,
			["MaxRatings"] = 5,
			["GetAverage"] = function(p1, p2)
				return p1 <= 0 and 0 or p2 / p1
			end,
			["GetBoost"] = function(p3, p4)
				if p3 <= 0 then
					return 0
				end
				local v5 = v_u_13.MaxRatings
				local v6 = math.min(p3, v5) * v_u_13.BoostPerStep
				local v7 = (v_u_13.GetAverage(p3, p4) - 1) / (v_u_13.MaxStars - 1)
				return v6 * math.clamp(v7, 0, 1)
			end,
			["GetBoostFrom"] = function(p8)
				if type(p8) ~= "table" then
					return 0
				end
				local v9 = v_u_13.GetBoost
				local v10 = p8.Count
				local v11 = tonumber(v10) or 0
				local v12 = p8.Total
				return v9(v11, tonumber(v12) or 0)
			end
		}
		return v_u_13
	end

	Loaders["RewardInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("Utils_numberFormat")
		local v_u_3 = requireInfo("EggInfo")
		local v_u_4 = requireInfo("ZombieInfo")
		local v_u_5 = {}
		local v_u_6 = {
			["CoinIcon"] = "rbxassetid://109439469501044",
			["Content"] = {
				{
					["Type"] = "Coins",
					["Amount"] = 1000,
					["Time"] = 60,
					["Seconds"] = 60
				},
				{
					["Type"] = "Egg",
					["ItemID"] = "Common",
					["Amount"] = 3,
					["Time"] = 180,
					["Tier"] = -1
				},
				{
					["Type"] = "Coins",
					["Amount"] = 5000,
					["Time"] = 300,
					["Seconds"] = 180
				},
				{
					["Type"] = "Egg",
					["ItemID"] = "Cracked",
					["Amount"] = 2,
					["Time"] = 600,
					["Tier"] = 0
				},
				{
					["Type"] = "Zombie",
					["ItemID"] = "Pants",
					["Amount"] = 1,
					["Time"] = 900,
					["Tier"] = -1
				},
				{
					["Type"] = "Coins",
					["Amount"] = 25000,
					["Time"] = 1320,
					["Seconds"] = 360
				},
				{
					["Type"] = "Egg",
					["ItemID"] = "Heat",
					["Amount"] = 1,
					["Time"] = 1800,
					["Tier"] = 0
				},
				{
					["Type"] = "Coins",
					["Amount"] = 100000,
					["Time"] = 2400,
					["Seconds"] = 600
				},
				{
					["Type"] = "Zombie",
					["ItemID"] = "Mouse",
					["Amount"] = 1,
					["Time"] = 3000,
					["Tier"] = 0
				},
				{
					["Type"] = "Egg",
					["ItemID"] = "Animal",
					["Amount"] = 3,
					["Time"] = 3600,
					["Tier"] = 0
				},
				{
					["Type"] = "Coins",
					["Amount"] = 300000,
					["Time"] = 4500,
					["Seconds"] = 900
				},
				{
					["Type"] = "Egg",
					["ItemID"] = "Gem",
					["Amount"] = 1,
					["Time"] = 5100,
					["Tier"] = 1
				},
				{
					["Type"] = "Zombie",
					["ItemID"] = "Amethyst",
					["Amount"] = 1,
					["Time"] = 6000,
					["Tier"] = 1
				},
				{
					["Type"] = "Coins",
					["Amount"] = 1000000,
					["Time"] = 7200,
					["Seconds"] = 1500
				},
				{
					["Type"] = "Zombie",
					["ItemID"] = "Goober",
					["Amount"] = 1,
					["Time"] = 9000
				},
				{
					["Type"] = "Food",
					["ItemID"] = "Pineapple",
					["Amount"] = 3,
					["Time"] = 480
				},
				{
					["Type"] = "Food",
					["ItemID"] = "Sandwich",
					["Amount"] = 3,
					["Time"] = 2700
				},
				{
					["Type"] = "Food",
					["ItemID"] = "Croissant",
					["Amount"] = 3,
					["Time"] = 6600
				}
			}
		}
		for v7, v8 in v_u_3.Content do
			if v8.Exclusive then
				continue
			end
			table.insert(v_u_5, v7)
		end
		table.sort(v_u_5, function(p9, p10)
			return v_u_3.Content[p9].Price < v_u_3.Content[p10].Price
		end)
		local v_u_11 = {}
		for v12, v13 in v_u_5 do
			v_u_11[v13] = v12
		end
		function v_u_6.Get(p14)
			return v_u_6.Content[p14]
		end
		function v_u_6.Resolve(p15, p16, p17)
			local v18 = v_u_6.Content[p15]
			if not v18 then
				return nil
			end
			local v19 = table.clone(v18)
			if v18.Type ~= "Coins" or not v18.Seconds then
				if v18.Tier and v18.ItemID then
					local v20 = v_u_5
					local v21 = math.max(p17 or 0, 0) + v18.Tier
					local v22 = #v_u_5
					local v23 = v20[math.clamp(v21, 1, v22)]
					if v18.Type == "Egg" then
						if (v_u_11[v23] or 0) > (v_u_11[v18.ItemID] or 0) then
							v19.ItemID = v23
							return v19
						end
					elseif v18.Type == "Zombie" then
						local v24 = -1
						local v25 = nil
						for v26, v27 in v_u_3.Content[v23].Contents do
							if v24 >= v27 then
								continue
							end
							v25 = v26
							v24 = v27
						end
						local v28
						if v25 then
							v28 = v_u_4.Get(v25)
						else
							v28 = v25
						end
						local v29 = v_u_4.Get(v18.ItemID)
						if v28 and (v29 and v28.Rate > v29.Rate) then
							v19.ItemID = v25
						end
					end
				end
				return v19
			end
			local v30 = v18.Amount
			local v31 = p16 * v18.Seconds
			local v32 = math.floor(v31)
			v19.Amount = math.max(v30, v32)
			return v19
		end
		function v_u_6.GetTierEgg(p33, p34)
			local v35 = v_u_5
			local v36 = math.max(p33 or 0, 0) + (p34 or 0)
			local v37 = #v_u_5
			return v35[math.clamp(v36, 1, v37)]
		end
		function v_u_6.Count()
			return #v_u_6.Content
		end
		function v_u_6.FormatAmount(p38)
			if p38.Type == "Coins" then
				return ("$%*"):format((v_u_2(p38.Amount)))
			else
				return p38.Amount <= 1 and "" or ("x%*"):format(p38.Amount)
			end
		end
		function v_u_6.FormatTime(p39)
			local v40 = math.ceil(p39)
			local v41 = math.max(v40, 0)
			local v42 = v41 // 3600
			local v43 = v41 % 3600 // 60
			local v44 = v41 % 60
			if v42 > 0 then
				return string.format("%d:%02d:%02d", v42, v43, v44)
			else
				return string.format("%d:%02d", v43, v44)
			end
		end
		return v_u_6
	end

	Loaders["RollInfo"] = function()
		local v_u_12 = {
			["FakeRolls"] = 16,
			["FirstInterval"] = 0.1,
			["LastInterval"] = 0.26,
			["Slowdown"] = 2.2,
			["MinScale"] = 0.2,
			["GetInterval"] = function(p1, p2)
				local v3 = p1 - 1
				local v4 = v_u_12.FakeRolls - 1
				local v5 = v3 / math.max(v4, 1)
				local v6 = v_u_12.FirstInterval + (v_u_12.LastInterval - v_u_12.FirstInterval) * v5 ^ v_u_12.Slowdown
				local v7 = 1 - (p2 or 0)
				local v8 = v_u_12.MinScale
				return v6 * math.clamp(v7, v8, 1)
			end,
			["GetDuration"] = function(p9)
				local v10 = 0
				for v11 = 1, v_u_12.FakeRolls do
					v10 = v10 + v_u_12.GetInterval(v11, p9 or 0)
				end
				return v10
			end
		}
		return v_u_12
	end

	Loaders["SizeInfo"] = function()
		local v_u_1 = {
			["Normal"] = 1,
			["Big"] = 1.3,
			["Huge"] = 1.6,
			["Giant"] = 2
		}
		local v_u_2 = Random.new()
		local v_u_3 = {
			["Min"] = 1,
			["Max"] = 5,
			["Precision"] = 10,
			["MaxMultiplier"] = 4
		}
		local v4 = v_u_3.MaxMultiplier
		local v5 = math.log(v4)
		local v6 = v_u_3.Max
		v_u_3.IncomeExponent = v5 / math.log(v6)
		v_u_3.BandSkew = 2
		v_u_3.Tiers = {
			{
				["ID"] = "Normal",
				["Name"] = "Normal",
				["From"] = 1,
				["Colour"] = nil,
				["Kick"] = 0,
				["Rings"] = 0,
				["Linger"] = 0,
				["Colour"] = Color3.fromRGB(200, 200, 200)
			},
			{
				["ID"] = "Huge",
				["Name"] = "Huge",
				["From"] = 1.6,
				["Colour"] = nil,
				["Kick"] = 6,
				["Rings"] = 1,
				["Linger"] = 0.5,
				["Colour"] = Color3.fromRGB(255, 170, 50)
			},
			{
				["ID"] = "Giant",
				["Name"] = "Giant",
				["From"] = 3,
				["Colour"] = nil,
				["Kick"] = 12,
				["Rings"] = 2,
				["Linger"] = 1,
				["Colour"] = Color3.fromRGB(255, 70, 70)
			},
			{
				["ID"] = "Titanic",
				["Name"] = "Titanic",
				["From"] = 4,
				["Colour"] = nil,
				["Kick"] = 20,
				["Rings"] = 3,
				["Linger"] = 2,
				["Colour"] = Color3.fromRGB(170, 85, 255)
			}
		}
		v_u_3.Bands = {
			{
				["ID"] = "Normal",
				["Min"] = 1,
				["Max"] = 1,
				["Weight"] = 89
			},
			{
				["ID"] = "Big",
				["Min"] = 1.1,
				["Max"] = 1.5,
				["Weight"] = 6
			},
			{
				["ID"] = "Huge",
				["Min"] = 1.6,
				["Max"] = 2.9,
				["Weight"] = 4
			},
			{
				["ID"] = "Giant",
				["Min"] = 3,
				["Max"] = 3.9,
				["Weight"] = 0.8
			},
			{
				["ID"] = "Titanic",
				["Min"] = 4,
				["Max"] = 5,
				["Weight"] = 0.2
			}
		}
		function v_u_3.Normalize(p7)
			if type(p7) ~= "number" then
				if type(p7) == "string" then
					p7 = v_u_1[p7] or tonumber(p7)
				else
					p7 = nil
				end
			end
			if not p7 or p7 ~= p7 then
				return v_u_3.Min
			end
			local v8 = v_u_3.Min
			local v9 = v_u_3.Max
			local v10 = math.clamp(p7, v8, v9) * v_u_3.Precision
			return math.round(v10) / v_u_3.Precision
		end
		function v_u_3.GetScale(p11)
			return v_u_3.Normalize(p11)
		end
		function v_u_3.GetMultiplier(p12)
			return v_u_3.Normalize(p12) ^ v_u_3.IncomeExponent
		end
		function v_u_3.GetTier(p13)
			local v14 = v_u_3.Normalize(p13)
			local v15 = v_u_3.Tiers[1]
			for _, v16 in v_u_3.Tiers do
				if v16.From > v14 then
					continue
				end
				v15 = v16
			end
			return v15
		end
		function v_u_3.IsDefault(p17)
			return v_u_3.Normalize(p17) == v_u_3.Min
		end
		function v_u_3.IsTiered(p18)
			return v_u_3.GetTier(p18) ~= v_u_3.Tiers[1]
		end
		function v_u_3.Larger(p19, p20)
			local v21 = v_u_3.Normalize(p19)
			local v22 = v_u_3.Normalize
			return math.max(v21, v22(p20))
		end
		function v_u_3.Roll(p23)
			local v24 = 0
			for _, v25 in v_u_3.Bands do
				v24 = v24 + v25.Weight * (p23 and (p23[v25.ID] or 1) or 1)
			end
			local v26 = v_u_2:NextNumber(0, v24)
			for _, v27 in v_u_3.Bands do
				v26 = v26 - v27.Weight * (p23 and (p23[v27.ID] or 1) or 1)
				if v26 > 0 then
					continue
				end
				return v_u_3.Normalize(v27.Min + (v27.Max - v27.Min) * v_u_2:NextNumber() ^ v_u_3.BandSkew)
			end
			return v_u_3.Min
		end
		v_u_3.LuckAttribute = "SizeLuck"
		v_u_3.LuckEndAttribute = "SizeLuckEnd"
		function v_u_3.GetEventLuck()
			local v28 = workspace:GetAttribute(v_u_3.LuckAttribute)
			local v29 = workspace:GetAttribute(v_u_3.LuckEndAttribute)
			return (type(v28) ~= "number" or type(v29) ~= "number") and 1 or (v29 <= workspace:GetServerTimeNow() and 1 or math.max(v28, 1))
		end
		function v_u_3.ApplyLuck(p30, p31)
			if p31 <= 1 then
				return p30
			end
			local v32 = not p30 and {} or table.clone(p30)
			for _, v33 in v_u_3.Bands do
				if v33.ID == "Normal" then
					continue
				end
				v32[v33.ID] = (v32[v33.ID] or 1) * p31
			end
			return v32
		end
		function v_u_3.GetTieredChance(p34)
			local v35 = 0
			local v36 = 0
			for _, v37 in v_u_3.Bands do
				local v38 = v37.Weight * (p34 and (p34[v37.ID] or 1) or 1)
				v36 = v36 + v38
				if not v_u_3.IsTiered(v37.Min) then
					continue
				end
				v35 = v35 + v38
			end
			return v36 <= 0 and 0 or v35 / v36
		end
		v_u_3.OverheadSink = 0.5
		v_u_3.OverheadForward = 2
		function v_u_3.GetOverheadOffset(p39, p40)
			local v41 = v_u_3.Normalize(p40) - 1
			local v42 = p39.X
			local v43 = p39.Y - v_u_3.OverheadSink * v41
			local v44 = p39.Z + v_u_3.OverheadForward * v41
			return Vector3.new(v42, v43, v44)
		end
		function v_u_3.Format(p45)
			return string.format("%.1fx", v_u_3.Normalize(p45))
		end
		function v_u_3.Describe(p46)
			if v_u_3.IsDefault(p46) then
				return ""
			elseif v_u_3.IsTiered(p46) then
				return ("%* %*"):format(v_u_3.GetTier(p46).Name, (v_u_3.Format(p46)))
			else
				return v_u_3.Format(p46)
			end
		end
		function v_u_3.Label(p47, p48)
			local v49 = v_u_3.Describe(p48)
			if v49 == "" then
				return p47
			else
				return ("%* %*"):format(v49, p47)
			end
		end
		return v_u_3
	end

	Loaders["SkyEventInfo"] = function()
		local v_u_1 = {
			["Meteor"] = {
				["Name"] = "Meteor Shower",
				["Attribute"] = "MeteorShowerEnd",
				["Duration"] = 90,
				["Lighting"] = "MeteorShower",
				["Music"] = "rbxassetid://135216467037268",
				["Scenery"] = "MeteorScenery",
				["MutationBoosts"] = nil,
				["Interval"] = 3,
				["EggLuck"] = 2,
				["EggLifetime"] = 30,
				["FallSpeed"] = 150,
				["FallHeight"] = 250,
				["FallSpread"] = 60,
				["PlotChance"] = 0.5,
				["KnockbackRadius"] = 18,
				["KnockbackPower"] = 45,
				["KnockbackLift"] = 28,
				["ShakeRadius"] = 150,
				["ShakeOuterRadius"] = 400,
				["ShakeIntensity"] = 0.45,
				["ShakeDuration"] = 1,
				["WhooshSound"] = "rbxassetid://120578255128080",
				["ImpactSound"] = "rbxassetid://114743565978001",
				["MutationBoosts"] = {
					["Meteorite"] = 250
				}
			},
			["Arcade"] = {
				["Name"] = "Arcade",
				["Attribute"] = "ArcadeEnd",
				["Duration"] = 240,
				["Lighting"] = "Arcade",
				["Music"] = "rbxassetid://106744239297415",
				["Scenery"] = "ArcadeScenery",
				["MutationBoosts"] = nil,
				["Intro"] = true,
				["MutationBoosts"] = {
					["Arcade"] = 996
				}
			}
		}
		v_u_1.Events = { v_u_1.Meteor, v_u_1.Arcade }
		function v_u_1.GetEnd(p2)
			local v3 = workspace:GetAttribute(p2.Attribute)
			if typeof(v3) == "number" and v3 > workspace:GetServerTimeNow() then
				return v3
			else
				return nil
			end
		end
		function v_u_1.IsActive(p4)
			return v_u_1.GetEnd(p4) ~= nil
		end
		function v_u_1.GetCurrent()
			local v5 = nil
			local v6 = nil
			for _, v7 in v_u_1.Events do
				local v8 = v_u_1.GetEnd(v7)
				if not v8 or v5 and v5 >= v8 then
					continue
				end
				v6 = v7
				v5 = v8
			end
			return v6, v5
		end
		function v_u_1.GetMutationBoosts()
			local v9 = nil
			for _, v10 in v_u_1.Events do
				if not (v10.MutationBoosts and v_u_1.IsActive(v10)) then
					continue
				end
				v9 = v9 or {}
				for v11, v12 in v10.MutationBoosts do
					local v13 = v9[v11] or 1
					v9[v11] = math.max(v13, v12)
				end
			end
			return v9
		end
		function v_u_1.GetFallTime(p14, p15)
			return (p15 - p14).Magnitude / v_u_1.Meteor.FallSpeed
		end
		return v_u_1
	end

	Loaders["StasisInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("ZombieInfo")
		local v_u_3 = requireInfo("MutationInfo")
		local v_u_4 = requireInfo("SizeInfo")
		local v_u_97 = {
			["MaxBoosts"] = 3,
			["BoostTypes"] = { "Luck", "Hatch", "Size" },
			["RollMin"] = 0.85,
			["RollMax"] = 1.15,
			["MaxTubes"] = 5,
			["CoreTube"] = 5,
			["CoreMultiplier"] = 1.5,
			["RateFloor"] = 1,
			["RateCap"] = 10000000000,
			["PerZombie"] = {
				["Luck"] = 0.12,
				["Hatch"] = 0.06,
				["Mutation"] = 1,
				["Size"] = 1
			},
			["Caps"] = {
				["Luck"] = 0.75,
				["Hatch"] = 0.3,
				["Mutation"] = 4,
				["Size"] = 3
			},
			["SizeBase"] = 0.35,
			["SizeBands"] = {
				"Big",
				"Huge",
				"Giant",
				"Titanic"
			},
			["GetRate"] = function(p5, p6)
				return v_u_2.CalculateRate(p5.ZombieID, p5.Level, p5.Mutation, p5.Size, p6)
			end,
			["GetPower"] = function(p7)
				if p7 <= v_u_97.RateFloor then
					return 0
				end
				local v8 = v_u_97.RateCap
				local v9 = math.log10(v8)
				local v10 = v_u_97.RateFloor
				local v11 = v9 - math.log10(v10)
				local v12 = math.log10(p7)
				local v13 = v_u_97.RateFloor
				local v14 = (v12 - math.log10(v13)) / v11
				return math.clamp(v14, 0, 1)
			end,
			["GetTubeMultiplier"] = function(p15)
				return p15 ~= v_u_97.CoreTube and 1 or v_u_97.CoreMultiplier
			end,
			["RollBoosts"] = function(p16, p17)
				local v18 = p17 or Random.new()
				local v19 = {}
				local v20 = v_u_97.MaxBoosts
				local v21
				if p16.Mutation == nil or p16.Mutation == "None" then
					v21 = false
				else
					v21 = v_u_3.Get(p16.Mutation) ~= nil
				end
				if v21 then
					local v22 = (v_u_97.RollMin + (v_u_97.RollMax - v_u_97.RollMin) * v18:NextNumber()) * 100
					v19.Mutation = math.round(v22) / 100
					v20 = v20 - 1
				end
				local v23 = table.clone(v_u_97.BoostTypes)
				local v24 = #v23
				local v25 = v18
				for _ = 1, math.min(v20, v24) do
					local v26 = table.remove(v23, v25:NextInteger(1, #v23))
					local v27 = (v_u_97.RollMin + (v_u_97.RollMax - v_u_97.RollMin) * v25:NextNumber()) * 100
					v19[v26] = math.round(v27) / 100
				end
				return v19
			end,
			["GetZombieBoosts"] = function(p28, p29, p30, p31)
				local v32 = v_u_97.GetPower(v_u_97.GetRate(p28, p31)) * v_u_97.GetTubeMultiplier(p29) * (1 + (p30 or 0))
				local v33
				if p28.Boosts then
					v33 = p28.Boosts
				else
					v33 = {
						["Luck"] = 1,
						["Hatch"] = 1,
						["Size"] = 1
					}
					local v34
					if p28.Mutation == nil or p28.Mutation == "None" then
						v34 = false
					else
						v34 = v_u_3.Get(p28.Mutation) ~= nil
					end
					if v34 then
						v33.Mutation = 1
					end
				end
				local v35 = {}
				if v33.Mutation then
					local v36
					if p28.Mutation == nil or p28.Mutation == "None" then
						v36 = false
					else
						v36 = v_u_3.Get(p28.Mutation) ~= nil
					end
					if v36 then
						v35[p28.Mutation] = v_u_97.PerZombie.Mutation * v32 * v33.Mutation
					end
				end
				local v37 = (v_u_4.Normalize(p28.Size) - v_u_4.Min) / (v_u_4.Max - v_u_4.Min)
				local v38 = v_u_97.SizeBase + (1 - v_u_97.SizeBase) * v37
				return {
					["Luck"] = v_u_97.PerZombie.Luck * v32 * (v33.Luck or 0),
					["Hatch"] = v_u_97.PerZombie.Hatch * v32 * (v33.Hatch or 0),
					["Mutations"] = v35,
					["Size"] = v_u_97.PerZombie.Size * v32 * v38 * (v33.Size or 0)
				}
			end,
			["EncodeRolls"] = function(p39)
				if not p39 then
					return nil
				end
				local v40 = {}
				for v41, v42 in p39 do
					local v43 = ("%*=%*"):format(v41, v42)
					table.insert(v40, v43)
				end
				table.sort(v40)
				return table.concat(v40, ";")
			end,
			["DecodeRolls"] = function(p44)
				if type(p44) ~= "string" or p44 == "" then
					return nil
				end
				local v45 = {}
				for v46, v47 in p44:gmatch("(%a+)=([%d%.]+)") do
					v45[v46] = tonumber(v47)
				end
				return v45
			end,
			["Combine"] = function(p48, p49, p50)
				local v51 = 0
				local v52 = 0
				local v53 = 0
				local v54 = {}
				for v55, v56 in p48 do
					local v57 = tonumber(v55)
					if not v57 then
						continue
					end
					local v58 = v_u_97.GetZombieBoosts(v56, v57, p49, p50)
					v51 = v51 + v58.Luck
					v52 = v52 + v58.Hatch
					v53 = v53 + v58.Size
					for v59, v60 in v58.Mutations do
						v54[v59] = (v54[v59] or 0) + v60
					end
				end
				local v61 = {}
				for v62, v63 in v54 do
					local v64 = 1 + v63
					local v65 = v_u_97.Caps.Mutation
					v61[v62] = math.min(v64, v65)
				end
				local v66 = {}
				local v67 = v_u_97.Caps.Luck
				v66.Luck = math.min(v51, v67)
				local v68 = v_u_97.Caps.Hatch
				v66.Hatch = math.min(v52, v68)
				v66.Mutations = v61
				local v69 = v53 + 1
				local v70 = v_u_97.Caps.Size
				v66.Size = math.min(v69, v70)
				return v66
			end,
			["MergeMutations"] = function(p71, p72)
				if not next(p72.Mutations) then
					return p71
				end
				local v73 = not p71 and {} or table.clone(p71)
				for v74, v75 in p72.Mutations do
					local v76 = v_u_3.Get(v74)
					if v76 and (v76.WeatherOnly and not (p71 and p71[v74])) then
						continue
					end
					v73[v74] = (v73[v74] or 1) * v75
				end
				return v73
			end,
			["MergeSizes"] = function(p77, p78)
				if p78.Size <= 1 then
					return p77
				end
				local v79 = not p77 and {} or table.clone(p77)
				for _, v80 in v_u_97.SizeBands do
					v79[v80] = (v79[v80] or 1) * p78.Size
				end
				return v79
			end,
			["Describe"] = function(p81)
				local v82 = {}
				if p81.Luck > 0 then
					local v83 = p81.Luck * 1000 + 0.5
					local v84 = ("+%* Luck"):format((("%*%%"):format(math.floor(v83) / 10)))
					table.insert(v82, v84)
				end
				if p81.Hatch > 0 then
					local v85 = p81.Hatch * 1000 + 0.5
					local v86 = ("+%* Hatch Speed"):format((("%*%%"):format(math.floor(v85) / 10)))
					table.insert(v82, v86)
				end
				for v93, v88 in p81.Mutations do
					local v89 = v_u_3.Get(v93)
					local v90 = "+%* %* Chance"
					local v91 = v88 * 1000 + 0.5
					local v92 = ("%*%%"):format(math.floor(v91) / 10)
					if v89 then
						local v93 = v89.Name
					end
					local v94 = v90:format(v92, v93)
					table.insert(v82, v94)
				end
				if p81.Size > 0 then
					local v95 = p81.Size * 1000 + 0.5
					local v96 = ("+%* Size Chance"):format((("%*%%"):format(math.floor(v95) / 10)))
					table.insert(v82, v96)
				end
				return v82
			end
		}
		return v_u_97
	end

	Loaders["ThemeInfo"] = function()
		local v_u_1 = game:GetService("RunService")
		local v_u_2 = game:GetService("ReplicatedStorage")
		local v_u_3 = {
			["Default"] = "Grassy",
			["LockedModel"] = "Locked",
			["Content"] = {
				["Grassy"] = {
					["Name"] = "Grassy",
					["Required"] = 0
				},
				["Sandy"] = {
					["Name"] = "Sandy",
					["Required"] = 10
				},
				["Snowy"] = {
					["Name"] = "Snowy",
					["Required"] = 20
				},
				["Autumn"] = {
					["Name"] = "Autumn",
					["Required"] = 40
				},
				["Alien"] = {
					["Name"] = "Alien",
					["Required"] = 75
				},
				["Flowers"] = {
					["Name"] = "Flowers",
					["Required"] = 100
				},
				["Volcanic"] = {
					["Name"] = "Volcanic",
					["Required"] = 125
				},
				["Sweet"] = {
					["Name"] = "Sweet",
					["Required"] = 150
				},
				["Waterfall"] = {
					["Name"] = "Waterfall",
					["Required"] = 200
				},
				["Radioactive"] = {
					["Name"] = "Radioactive",
					["Required"] = 250
				}
			}
		}
		local v_u_4 = {}
		for v5 in v_u_3.Content do
			table.insert(v_u_4, v5)
		end
		table.sort(v_u_4, function(p6, p7)
			local v8 = v_u_3.Content[p6].Required
			local v9 = v_u_3.Content[p7].Required
			if v8 == v9 then
				return p6 < p7
			else
				return v8 < v9
			end
		end)
		function v_u_3.Get(p10)
			if p10 then
				return v_u_3.Content[p10]
			end
		end
		function v_u_3.GetOrdered()
			return v_u_4
		end
		function v_u_3.CountDiscoveries(p11)
			local v12 = 0
			for _, v13 in p11 do
				if not v13 then
					continue
				end
				v12 = v12 + 1
			end
			return v12
		end
		function v_u_3.IsUnlocked(p14, p15)
			local v16 = v_u_3.Get(p14)
			if v16 then
				return v_u_1:IsStudio() and v_u_2:GetAttribute("UnlockAll") and true or v16.Required <= p15
			else
				return false
			end
		end
		function v_u_3.GetProgress(p17)
			local v18 = v_u_3.Default
			local v19 = nil
			for _, v20 in v_u_4 do
				if v_u_3.Content[v20].Required <= p17 then
					v18 = v20
				else
					if v19 then
						continue
					end
					v19 = v20
				end
			end
			return v18, v19
		end
		function v_u_3.GetAtThreshold(p21)
			if p21 <= 0 then
				return nil
			end
			for _, v22 in v_u_4 do
				if v_u_3.Content[v22].Required ~= p21 then
					continue
				end
				return v22
			end
			return nil
		end
		return v_u_3
	end

	Loaders["UpgradeInfo"] = function()
		local v_u_1 = {}
		local v2 = {}
		local v3 = {
			["Name"] = "Extra Rolls",
			["Type"] = "Number",
			["Min"] = 1,
			["Max"] = 10,
			["Levels"] = 9,
			["BasePrice"] = 7500,
			["PriceGrowth"] = 4.4,
			["EarlyPrices"] = nil,
			["EarlyPrices"] = {
				[0] = 1000,
				[1] = 5000
			}
		}
		v2.ExtraRolls = v3
		local v4 = {
			["Name"] = "Extra Hatchers",
			["Type"] = "Number",
			["Min"] = 1,
			["Max"] = 9,
			["Levels"] = 8,
			["BasePrice"] = 6000,
			["PriceGrowth"] = 4.4,
			["EarlyPrices"] = nil,
			["Extension"] = nil,
			["EarlyPrices"] = {
				[0] = 800,
				[1] = 1500,
				[2] = 7500
			},
			["Extension"] = {
				["Levels"] = 9,
				["Max"] = 18,
				["Prices"] = nil,
				["Prices"] = {
					1000000000,
					4000000000,
					15000000000,
					60000000000,
					250000000000,
					1000000000000,
					5000000000000,
					25000000000000,
					100000000000000
				}
			}
		}
		v2.ExtraHatchers = v4
		local v5 = {
			["Name"] = "Faster Rolls",
			["Type"] = "Percentage",
			["Min"] = 0,
			["Max"] = 0.5,
			["Levels"] = 20,
			["BasePrice"] = 2000,
			["PriceGrowth"] = 2,
			["Curve"] = "Geometric",
			["Extension"] = nil,
			["Extension"] = {
				["Levels"] = 11,
				["Max"] = 0.8,
				["Values"] = nil,
				["Prices"] = nil,
				["Values"] = {
					0.535841,
					0.569113,
					0.6,
					0.635887,
					0.668555,
					0.698291,
					0.72536,
					0.75,
					0.77,
					0.785,
					0.8
				},
				["Prices"] = {
					20000000000,
					150000000000,
					1000000000000,
					3000000000000,
					8000000000000,
					20000000000000,
					50000000000000,
					120000000000000,
					300000000000000,
					750000000000000,
					1800000000000000
				}
			}
		}
		v2.RollSpeed = v5
		local v6 = {
			["Name"] = "Faster Hatching",
			["Type"] = "Percentage",
			["Min"] = 0,
			["Max"] = 0.75,
			["Levels"] = 40,
			["BasePrice"] = 2000,
			["PriceGrowth"] = 1.45,
			["Curve"] = "Geometric",
			["Extension"] = nil,
			["Extension"] = {
				["Levels"] = 18,
				["Max"] = 0.958,
				["Values"] = nil,
				["Prices"] = nil,
				["Values"] = {
					0.773874,
					0.795468,
					0.815,
					0.827,
					0.839,
					0.85,
					0.86,
					0.87,
					0.88,
					0.89,
					0.9,
					0.91,
					0.92,
					0.93,
					0.94,
					0.947,
					0.953,
					0.958
				},
				["Prices"] = {
					50000000000,
					150000000000,
					400000000000,
					1000000000000,
					2500000000000,
					5000000000000,
					10000000000000,
					20000000000000,
					40000000000000,
					80000000000000,
					150000000000000,
					300000000000000,
					600000000000000,
					1200000000000000,
					2500000000000000,
					5000000000000000,
					1e16,
					2e16
				}
			}
		}
		v2.HatchSpeed = v6
		local v7 = {
			["Name"] = "Egg Rolling Luck",
			["Type"] = "Percentage",
			["Min"] = 0,
			["Max"] = 1,
			["Levels"] = 20,
			["BasePrice"] = 5000,
			["PriceGrowth"] = 2.7,
			["Curve"] = "Sigmoid",
			["Steepness"] = 3,
			["Extension"] = nil,
			["Extension"] = {
				["Levels"] = 19,
				["Max"] = 2.4,
				["Values"] = nil,
				["Prices"] = nil,
				["Values"] = {
					1.05,
					1.1,
					1.15,
					1.2,
					1.25,
					1.3,
					1.35,
					1.4,
					1.45,
					1.5,
					1.6,
					1.7,
					1.8,
					1.9,
					2,
					2.1,
					2.2,
					2.3,
					2.4
				},
				["Prices"] = {
					2000000000000,
					5000000000000,
					12000000000000,
					30000000000000,
					60000000000000,
					120000000000000,
					250000000000000,
					500000000000000,
					800000000000000,
					1200000000000000,
					2000000000000000,
					3500000000000000,
					6000000000000000,
					1e16,
					1.5e16,
					2.5e16,
					4e16,
					6.5e16,
					1e17
				}
			}
		}
		v2.Luck = v7
		local v8 = {
			["Name"] = "Stasis Pods",
			["Type"] = "Number",
			["Min"] = 0,
			["Max"] = 5,
			["Levels"] = 5,
			["BasePrice"] = 250000,
			["PriceGrowth"] = 1,
			["EarlyPrices"] = nil,
			["EarlyPrices"] = {
				[0] = 250000,
				[1] = 15000000,
				[2] = 1000000000,
				[3] = 15000000000,
				[4] = 100000000000
			}
		}
		v2.StasisPods = v8
		local v9 = {
			["Name"] = "Stasis Power",
			["Type"] = "Percentage",
			["Min"] = 0,
			["Max"] = 0.5,
			["Levels"] = 10,
			["BasePrice"] = 150000,
			["PriceGrowth"] = 4.15,
			["Extension"] = nil,
			["Extension"] = {
				["Levels"] = 2,
				["Max"] = 0.6,
				["Prices"] = nil,
				["Prices"] = { 250000000000, 1000000000000 }
			}
		}
		v2.StasisPower = v9
		v2.LabAccess = {
			["Name"] = "Fusion Lab",
			["Type"] = "Number",
			["Min"] = 0,
			["Max"] = 1,
			["Levels"] = 1,
			["BasePrice"] = 100000000000,
			["PriceGrowth"] = 1,
			["Hidden"] = true
		}
		local v10 = {
			["Name"] = "Fusion Power",
			["Type"] = "Number",
			["Min"] = 2,
			["Max"] = 5,
			["Levels"] = 3,
			["BasePrice"] = 250000000000,
			["PriceGrowth"] = 1,
			["EarlyPrices"] = nil,
			["Requires"] = "LabAccess",
			["EarlyPrices"] = {
				[0] = 250000000000,
				[1] = 700000000000,
				[2] = 2000000000000
			}
		}
		v2.FusionPower = v10
		local v11 = {
			["Name"] = "Fusion Luck",
			["Type"] = "Percentage",
			["Min"] = 0,
			["Max"] = 1,
			["Levels"] = 10,
			["BasePrice"] = 20000000000,
			["PriceGrowth"] = 1,
			["EarlyPrices"] = nil,
			["Requires"] = "LabAccess",
			["EarlyPrices"] = {
				[0] = 20000000000,
				[1] = 37000000000,
				[2] = 68000000000,
				[3] = 125000000000,
				[4] = 235000000000,
				[5] = 430000000000,
				[6] = 795000000000,
				[7] = 1470000000000,
				[8] = 2700000000000,
				[9] = 5000000000000
			}
		}
		v2.FusionLuck = v11
		v2.WalkSpeed = {
			["Name"] = "WalkSpeed",
			["Type"] = "Number",
			["Min"] = 26,
			["Max"] = 50,
			["Levels"] = 24,
			["BasePrice"] = 2000,
			["PriceGrowth"] = 1.65
		}
		v_u_1.Content = v2
		local function v_u_16(p12)
			local v13 = p12 * 10 + 0.5
			local v14 = math.floor(v13) / 10
			if v14 ~= math.floor(v14) then
				return string.format("%.1f", v14)
			end
			local v15 = math.floor(v14)
			return tostring(v15)
		end
		function v_u_1.Get(p17)
			return v_u_1.Content[p17]
		end
		function v_u_1.GetMaxLevel(p18)
			local v19 = v_u_1.Get(p18)
			return not v19 and 0 or v19.Levels + (not v19.Extension and 0 or v19.Extension.Levels)
		end
		function v_u_1.IsAvailable(p20, p21)
			local v22 = v_u_1.Get(p20)
			if v22 then
				return not v22.Requires and true or ((p21 or {})[v22.Requires] or 0) >= v_u_1.GetMaxLevel(v22.Requires)
			else
				return false
			end
		end
		function v_u_1.IsMaxed(p23, p24)
			return v_u_1.GetMaxLevel(p23) <= p24
		end
		local function v_u_34(p25, p26)
			local v27 = -p26 * (p25 - 0.5)
			local v28 = 1 / (math.exp(v27) + 1)
			local v29 = -p26 * -0.5
			local v30 = v28 - 1 / (math.exp(v29) + 1)
			local v31 = -p26 * 0.5
			local v32 = 1 / (math.exp(v31) + 1)
			local v33 = -p26 * -0.5
			return v30 / (v32 - 1 / (math.exp(v33) + 1))
		end
		function v_u_1.GetValue(p35, p36)
			local v37 = v_u_1.Get(p35)
			if v37 then
				local v38 = v37.Extension
				if v38 and v37.Levels < p36 then
					if v38.Values then
						local v39 = v38.Values
						local v40 = p36 - v37.Levels
						local v41 = #v38.Values
						return v39[math.clamp(v40, 1, v41)]
					else
						local v42 = (p36 - v37.Levels) / v38.Levels
						local v43 = math.clamp(v42, 0, 1)
						if v37.Curve == "Geometric" then
							return 1 - (1 - v37.Max) * ((1 - v38.Max) / (1 - v37.Max)) ^ v43
						else
							return v37.Max + (v38.Max - v37.Max) * v43
						end
					end
				else
					local v44 = v37.Levels
					local v45 = p36 / math.max(v44, 1)
					local v46 = math.clamp(v45, 0, 1)
					if v37.Curve == "Geometric" then
						local v47 = ((1 - v37.Max) / (1 - v37.Min)) ^ v46
						return 1 - (1 - v37.Min) * v47
					else
						if v37.Curve == "Sigmoid" then
							v46 = v_u_34(v46, v37.Steepness or 6)
						end
						return v37.Min + (v37.Max - v37.Min) * v46
					end
				end
			else
				return 0
			end
		end
		function v_u_1.GetPrice(p48, p49)
			local v50 = v_u_1.Get(p48)
			if not v50 then
				return nil
			end
			if v_u_1.IsMaxed(p48, p49) then
				return nil
			end
			if v50.Extension and v50.Levels <= p49 then
				return v50.Extension.Prices[p49 - v50.Levels + 1]
			end
			local v51 = v50.EarlyPrices
			if v51 then
				v51 = v50.EarlyPrices[p49]
			end
			if v51 then
				return v51
			end
			local v52 = v50.BasePrice * v50.PriceGrowth ^ p49
			return math.floor(v52)
		end
		function v_u_1.Format(p53, p54)
			local v55 = v_u_1.Get(p53)
			if not v55 then
				return ""
			end
			if v55.Type ~= "Percentage" then
				return v_u_16(p54)
			end
			local v56 = "+%*%%"
			local v57 = p54 * 100 * 10 + 0.5
			local v58 = math.floor(v57) / 10
			local v59
			if v58 == math.floor(v58) then
				local v60 = math.floor(v58)
				v59 = tostring(v60)
			else
				v59 = string.format("%.1f", v58)
			end
			return v56:format(v59)
		end
		function v_u_1.GetIncrement(p61, p62)
			local v63 = v_u_1.Format(p61, v_u_1.GetValue(p61, p62))
			if v_u_1.IsMaxed(p61, p62) then
				return v63
			else
				return ("%* \226\134\146 %*"):format(v63, (v_u_1.Format(p61, v_u_1.GetValue(p61, p62 + 1))))
			end
		end
		return v_u_1
	end

	Loaders["VisitorInfo"] = function()
		local v_u_1 = {
			["MaxVisitors"] = 12,
			["FirstVisitDelay"] = 6,
			["EmptyRecheck"] = 5,
			["VisitGap"] = NumberRange.new(20, 35),
			["MinGap"] = 3,
			["WalkSpeed"] = 9,
			["FadeTime"] = 0.6,
			["WatchTime"] = NumberRange.new(16, 22),
			["MainShare"] = 0.5,
			["TipAt"] = 0.6,
			["BrowseChance"] = 0.7,
			["BrowseReach"] = 18,
			["BrowseBack"] = 20,
			["WanderChance"] = 0.6,
			["WanderPause"] = NumberRange.new(3, 7),
			["WanderReach"] = 40,
			["WanderJitter"] = 3,
			["WanderLook"] = 0.6108652381980153,
			["ExtraStopChance"] = 0.35,
			["MaxStops"] = 3,
			["TipSeconds"] = NumberRange.new(3, 7),
			["PlotPreference"] = 0.5,
			["Presets"] = {
				{
					["Skin"] = Color3.fromRGB(245, 205, 48),
					["Shirt"] = Color3.fromRGB(13, 105, 172),
					["Pants"] = Color3.fromRGB(164, 189, 71)
				},
				{
					["Skin"] = Color3.fromRGB(234, 184, 146),
					["Shirt"] = Color3.fromRGB(196, 40, 28),
					["Pants"] = Color3.fromRGB(39, 70, 45)
				},
				{
					["Skin"] = Color3.fromRGB(204, 142, 105),
					["Shirt"] = Color3.fromRGB(242, 243, 243),
					["Pants"] = Color3.fromRGB(13, 105, 172)
				},
				{
					["Skin"] = Color3.fromRGB(255, 204, 153),
					["Shirt"] = Color3.fromRGB(107, 50, 124),
					["Pants"] = Color3.fromRGB(27, 42, 53)
				},
				{
					["Skin"] = Color3.fromRGB(105, 64, 40),
					["Shirt"] = Color3.fromRGB(245, 205, 48),
					["Pants"] = Color3.fromRGB(99, 95, 98)
				},
				{
					["Skin"] = Color3.fromRGB(234, 184, 146),
					["Shirt"] = Color3.fromRGB(75, 151, 75),
					["Pants"] = Color3.fromRGB(105, 64, 40)
				},
				{
					["Skin"] = Color3.fromRGB(204, 142, 105),
					["Shirt"] = Color3.fromRGB(255, 152, 220),
					["Pants"] = Color3.fromRGB(242, 243, 243)
				},
				{
					["Skin"] = Color3.fromRGB(255, 204, 153),
					["Shirt"] = Color3.fromRGB(218, 133, 65),
					["Pants"] = Color3.fromRGB(13, 105, 172)
				}
			},
			["GateOutside"] = 8,
			["GateInside"] = 14,
			["LaneTurn"] = 21,
			["LaneOffset"] = 28,
			["LaneSpread"] = 0.9,
			["FacingSpread"] = 0.10471975511965978,
			["Spots"] = {
				Vector2.new(-3, 7.5),
				Vector2.new(3, 7.5),
				Vector2.new(-8, 20),
				Vector2.new(8, 20),
				Vector2.new(-15, 20),
				Vector2.new(15, 20)
			}
		}
		local v_u_2 = setmetatable({}, {
			["__mode"] = "k"
		})
		local function v_u_15(p3)
			local v4 = v_u_2[p3]
			if v4 then
				return v4
			end
			local v5 = p3:FindFirstChild("FrontGate", true)
			local v6 = p3:FindFirstChild("EnclosureSlots")
			if not (v5 and (v5:IsA("Model") and v6)) then
				return nil
			end
			local v7 = Vector3.new(0, 0, 0)
			local v8 = 0
			for _, v9 in v6:GetChildren() do
				if not v9:IsA("BasePart") then
					continue
				end
				v7 = v7 + v9.Position
				v8 = v8 + 1
			end
			if v8 == 0 then
				return nil
			end
			local v10 = v5:GetBoundingBox().Position
			local v11 = {
				["Gate"] = v10
			}
			local v12 = v10 - v7 / v8
			local v13 = v12.X
			local v14 = v12.Z
			v11.Axis = Vector3.new(v13, 0, v14).Unit
			v_u_2[p3] = v11
			return v11
		end
		local function v_u_24(p16, p17)
			local v18 = p16:FindFirstChild("EnclosureSlots")
			if v18 then
				v18 = v18:FindFirstChild(p17)
			end
			local v19
			if v18 then
				v19 = v18:FindFirstChild("PurchasePivot")
			else
				v19 = v18
			end
			if not (v18 and (v18:IsA("BasePart") and (v19 and v19:IsA("Attachment")))) then
				return nil, nil
			end
			local v20 = v19.WorldPosition
			local v21 = v20 - v18.Position
			local v22 = v21.X
			local v23 = v21.Z
			return v20, Vector3.new(v22, 0, v23).Unit
		end
		function v_u_1.GetSide(p25, p26)
			local v27 = v_u_15(p25)
			local _, v28 = v_u_24(p25, p26)
			if not (v27 and v28) then
				return 0
			end
			local v29 = v28:Dot((Vector3.new(0, 1, 0)):Cross(v27.Axis))
			return math.sign(v29)
		end
		function v_u_1.OrderStops(p30, p31)
			local v32 = v_u_15(p30)
			if not v32 then
				return p31
			end
			local v_u_33 = {}
			for _, v34 in p31 do
				local v35 = v_u_24(p30, v34.Enclosure)
				v_u_33[v34] = not v35 and 0 or v35:Dot(v32.Axis)
			end
			table.sort(p31, function(p36, p37)
				return v_u_33[p36] > v_u_33[p37]
			end)
			return p31
		end
		function v_u_1.GetRoute(p38, p39)
			local v40 = v_u_15(p38)
			if not v40 or #p39.Stops == 0 then
				return nil
			end
			local v41 = Random.new(p39.Seed)
			local v42 = v40.Axis
			local v43 = (Vector3.new(0, 1, 0)):Cross(v42)
			local v44 = (p39.Id % 5 - 2) * v_u_1.LaneSpread
			local v45 = CFrame.Angles(0, (p39.Id * 7 % 5 - 2) * v_u_1.FacingSpread, 0)
			local v46 = {}
			local v47 = nil
			local v48 = v47
			local v49 = (1 / 0)
			local v50 = (-1 / 0)
			local v51 = nil
			local v52 = nil
			for v53, v54 in p39.Stops do
				local v55, v56 = v_u_24(p38, v54.Enclosure)
				local v57 = v_u_1.Spots[v54.Spot]
				if not (v55 and (v56 and v57)) then
					return nil
				end
				local v58 = (Vector3.new(0, 1, 0)):Cross(v56)
				local v59 = v55 + v56 * (v_u_1.LaneOffset + v44)
				v49 = math.min(v49, v59:Dot(v42))
				v50 = math.max(v50, v59:Dot(v42))
				if not v51 then
					v47 = v59
					local v60 = v40.Gate.X
					local v61 = v55.Y
					local v62 = v40.Gate.Z
					local v63 = Vector3.new(v60, v61, v62)
					local v64 = v47
					v51 = v64 + v42 * (v63:Dot(v42) - v_u_1.LaneTurn - v64:Dot(v42))
					local v65 = {
						["Position"] = nil,
						["Pause"] = 0,
						["Facing"] = nil,
						["Tip"] = nil,
						["Position"] = v63 + v42 * v_u_1.GateOutside + v43 * v44
					}
					table.insert(v46, v65)
					local v66 = {
						["Position"] = nil,
						["Pause"] = 0,
						["Facing"] = nil,
						["Tip"] = nil,
						["Position"] = v63 - v42 * v_u_1.GateInside + v43 * v44
					}
					table.insert(v46, v66)
					table.insert(v46, {
						["Position"] = nil,
						["Pause"] = 0,
						["Facing"] = nil,
						["Tip"] = nil,
						["Position"] = v51
					})
					v52 = v56
					v48 = v47
				end
				local v67 = v45:VectorToWorldSpace(-v56)
				local v68 = v55 + v58 * v57.X + v56 * v57.Y
				local v69 = v41:NextNumber() < v_u_1.BrowseChance
				local v70
				if v69 then
					v70 = v54.Watch * v_u_1.MainShare
				else
					v70 = v54.Watch
				end
				table.insert(v46, {
					["Position"] = nil,
					["Pause"] = 0,
					["Facing"] = nil,
					["Tip"] = nil,
					["Position"] = v59
				})
				table.insert(v46, {
					["Position"] = v68,
					["Pause"] = v70 or 0,
					["Facing"] = v67,
					["Tip"] = v53
				})
				local v71 = {
					["Position"] = nil,
					["Pause"] = 0,
					["Facing"] = nil,
					["Tip"] = nil,
					["Position"] = v48 + v42 * (v68:Dot(v42) - v48:Dot(v42))
				}
				table.insert(v46, v71)
				if v69 then
					local v72 = v55 + v58 * v41:NextNumber(-v_u_1.BrowseReach, v_u_1.BrowseReach) + v56 * v_u_1.BrowseBack
					local v73 = {
						["Position"] = nil,
						["Pause"] = nil,
						["Facing"] = nil,
						["Tip"] = nil,
						["Position"] = v72,
						["Pause"] = v54.Watch - v70 or 0,
						["Facing"] = v67
					}
					table.insert(v46, v73)
					local v74 = {
						["Position"] = nil,
						["Pause"] = 0,
						["Facing"] = nil,
						["Tip"] = nil,
						["Position"] = v48 + v42 * (v72:Dot(v42) - v48:Dot(v42))
					}
					table.insert(v46, v74)
				end
				if v41:NextNumber() >= v_u_1.WanderChance then
					continue
				end
				local v75 = v41:NextNumber(v49 - v_u_1.WanderReach, v51:Dot(v42))
				local v76 = v52 * v41:NextNumber(-v_u_1.WanderJitter, v_u_1.WanderJitter)
				local v77 = CFrame.Angles(0, v41:NextNumber(-v_u_1.WanderLook, v_u_1.WanderLook), 0)
				local v78 = v48 + v42 * (v75 - v48:Dot(v42)) + v76
				local v79 = v41:NextNumber(v_u_1.WanderPause.Min, v_u_1.WanderPause.Max)
				local v80, v81 = v77:VectorToWorldSpace(-v56)
				table.insert(v46, {
					["Position"] = v78,
					["Pause"] = v79 or 0,
					["Facing"] = v80,
					["Tip"] = v81
				})
			end
			table.insert(v46, {
				["Position"] = nil,
				["Pause"] = 0,
				["Facing"] = nil,
				["Tip"] = nil,
				["Position"] = v51
			})
			local v82 = {
				["Position"] = nil,
				["Pause"] = 0,
				["Facing"] = nil,
				["Tip"] = nil,
				["Position"] = v46[2].Position
			}
			table.insert(v46, v82)
			local v83 = {
				["Position"] = nil,
				["Pause"] = 0,
				["Facing"] = nil,
				["Tip"] = nil,
				["Position"] = v46[1].Position
			}
			table.insert(v46, v83)
			return {
				["Points"] = v46
			}
		end
		function v_u_1.GetTimeline(p84, p85)
			local v86 = p85
			local v87 = v86
			local v88 = v86
			v86 = v87
			v88 = v87
			local v89 = {}
			local v90 = {}
			local v91 = {}
			for v92, v93 in p84.Points do
				if v92 > 1 then
					p85 = p85 + (v93.Position - p84.Points[v92 - 1].Position).Magnitude / v_u_1.WalkSpeed
				end
				v89[v92] = p85
				if v93.Tip then
					v90[v93.Tip] = p85 + v93.Pause * v_u_1.TipAt
				end
				p85 = p85 + v93.Pause
				v91[v92] = p85
				if v93.Pause <= 0 then
					continue
				end
				v86 = p85
			end
			return {
				["Spawn"] = v87,
				["Arrive"] = v89,
				["Leave"] = v91,
				["Tips"] = v90,
				["LabelUntil"] = v86,
				["Gone"] = p85
			}
		end
		function v_u_1.Sample(p94, p95, p96)
			local v97 = p94.Points
			for v98 = 1, #v97 do
				if p96 >= p95.Arrive[v98] then
					if p96 >= p95.Leave[v98] then
						continue
					end
					return v97[v98].Position, v97[v98].Facing, false
				end
				local v99 = v97[v98 - 1].Position
				local v100 = v97[v98].Position
				local v101 = p95.Arrive[v98] - p95.Leave[v98 - 1]
				local v102 = v101 <= 0 and 1 or (p96 - p95.Leave[v98 - 1]) / v101
				local v103 = v100 - v99
				local v104 = v103.X
				local v105 = v103.Z
				local v106 = Vector3.new(v104, 0, v105)
				local v107 = v99:Lerp(v100, v102)
				local v108
				if v106.Magnitude > 0.01 then
					v108 = v106.Unit
				else
					v108 = nil
				end
				return v107, v108, true
			end
			return v97[#v97].Position, nil, false
		end
		function v_u_1.RollTip(p109, p110)
			local v111 = p109 * p110:NextNumber(v_u_1.TipSeconds.Min, v_u_1.TipSeconds.Max)
			local v112 = math.floor(v111)
			return math.max(1, v112)
		end
		function v_u_1.RollWatch(p113)
			return p113:NextNumber(v_u_1.WatchTime.Min, v_u_1.WatchTime.Max)
		end
		function v_u_1.GetVisitGap(p114, p115)
			if p114 <= 0 then
				return v_u_1.EmptyRecheck
			end
			local v116 = v_u_1.MinGap
			local v117 = p115:NextNumber(v_u_1.VisitGap.Min, v_u_1.VisitGap.Max) / p114
			return math.max(v116, v117)
		end
		function v_u_1.GetPresetId(p118)
			return -((p118 - 1) % #v_u_1.Presets + 1)
		end
		return v_u_1
	end

	Loaders["WeatherInfo"] = function()
		local v1 = game:GetService("ReplicatedStorage")
		local v_u_2 = requireInfo("SizeInfo")
		local v_u_3 = requireInfo("MutationInfo")
		local v_u_4 = requireInfo("SkyEventInfo")
		local v_u_5 = requireInfo("Utils_roll")
		local v_u_6 = {
			["Clear"] = "Clear",
			["DefaultLighting"] = "Default"
		}
		local v7 = {
			["Sunrise"] = {
				["Name"] = "Sunrise",
				["Lighting"] = "Sunrise",
				["Duration"] = 180,
				["Weight"] = 50,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["Golden"] = 40
				}
			},
			["DarkHour"] = {
				["Name"] = "Dark Hour",
				["Lighting"] = "DarkHour",
				["Duration"] = 135,
				["Weight"] = 35,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["Shadow"] = 35
				}
			},
			["Borealis"] = {
				["Name"] = "Borealis",
				["Lighting"] = "Borealis",
				["Duration"] = 120,
				["Weight"] = 15,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["Rainbow"] = 250
				}
			},
			["Radioactive"] = {
				["Name"] = "Radioactive",
				["Lighting"] = "Radioactive",
				["Duration"] = 150,
				["Weight"] = 10,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["Radioactive"] = 135
				}
			},
			["Lava"] = {
				["Name"] = "Lava",
				["Lighting"] = "Lava",
				["Duration"] = 135,
				["Weight"] = 25,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["Lava"] = 300
				}
			},
			["BloodMoon"] = {
				["Name"] = "Blood Moon",
				["Lighting"] = "BloodMoon",
				["Duration"] = 120,
				["Weight"] = 15,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["BloodMoon"] = 220
				}
			},
			["Galaxy"] = {
				["Name"] = "Galaxy",
				["Lighting"] = "Galaxy",
				["Duration"] = 120,
				["Weight"] = 5,
				["MutationBoosts"] = nil,
				["MutationBoosts"] = {
					["Galaxy"] = 100
				}
			},
			["MeteorShower"] = {
				["Name"] = nil,
				["Lighting"] = nil,
				["Duration"] = nil,
				["Weight"] = 15,
				["MutationBoosts"] = nil,
				["Music"] = nil,
				["SkyEvent"] = "Meteor",
				["Name"] = v_u_4.Meteor.Name,
				["Lighting"] = v_u_4.Meteor.Lighting,
				["Duration"] = v_u_4.Meteor.Duration,
				["MutationBoosts"] = v_u_4.Meteor.MutationBoosts,
				["Music"] = v_u_4.Meteor.Music
			}
		}
		v_u_6.Content = v7
		function v_u_6.Get(p8)
			if p8 then
				return v_u_6.Content[p8]
			else
				return nil
			end
		end
		function v_u_6.Roll(p9)
			local v10 = {}
			local v11 = false
			for v12, v13 in v_u_6.Content do
				if v12 == p9 or (v13.Weight or 0) <= 0 then
					continue
				end
				v10[v12] = v13.Weight
				v11 = true
			end
			if v11 then
				return v_u_5(v10)
			elseif p9 then
				return v_u_6.Roll()
			else
				return nil
			end
		end
		function v_u_6.GetCurrent()
			local v14 = workspace:GetAttribute("Weather")
			local v15 = workspace:GetAttribute("WeatherEnd")
			if v14 and (v15 and v15 > workspace:GetServerTimeNow()) then
				return v14, v_u_6.Content[v14]
			else
				return nil, nil
			end
		end
		function v_u_6.GetEggBoosts()
			local _, v16 = v_u_6.GetCurrent()
			if v16 then
				v16 = v16.EggBoosts
			end
			return v16
		end
		function v_u_6.GetMutationBoosts()
			local _, v17 = v_u_6.GetCurrent()
			if v17 then
				v17 = v17.MutationBoosts
			end
			local v18 = v_u_4.GetMutationBoosts()
			if not v18 then
				return v17
			end
			local v19 = not v17 and {} or table.clone(v17)
			for v20, v21 in v18 do
				local v22 = v19[v20] or 1
				v19[v20] = math.max(v22, v21)
			end
			return v19
		end
		function v_u_6.GetSizeBoosts()
			local _, v23 = v_u_6.GetCurrent()
			if v23 then
				v23 = v23.SizeBoosts
			end
			return v23
		end
		function v_u_6.GetCoinMultiplier()
			local _, v24 = v_u_6.GetCurrent()
			return v24 and v24.CoinMultiplier or 1
		end
		function v_u_6.Describe(p25)
			local v26 = v_u_6.Get(p25)
			if not v26 then
				return ""
			end
			local v27 = {}
			for v28, v29 in v26.EggBoosts or {} do
				local v30 = ("%*x %* eggs"):format(v29, v28)
				table.insert(v27, v30)
			end
			for v35, v32 in v26.MutationBoosts or {} do
				local v33 = v_u_3.Get(v35)
				local v34 = "%*x %* mutations"
				if v33 then
					local v35 = v33.Name
				end
				local v36 = v34:format(v32, v35)
				table.insert(v27, v36)
			end
			if v26.SizeBoosts then
				local v37 = v_u_2.GetTieredChance(v26.SizeBoosts) * 100
				local v38 = ("%*%% of hatches Huge or bigger"):format((math.round(v37)))
				table.insert(v27, v38)
			end
			if v26.CoinMultiplier and v26.CoinMultiplier ~= 1 then
				local v39 = ("%*x coins"):format(v26.CoinMultiplier)
				table.insert(v27, v39)
			end
			table.sort(v27)
			return table.concat(v27, " \226\128\162 ")
		end
		return v_u_6
	end

	Loaders["ZombieInfo"] = function()
		local v_u_1 = game:GetService("Players")
		local v_u_2 = game:GetService("RunService")
		local v_u_3 = game:GetService("ReplicatedStorage")
		local v_u_4 = requireInfo("MutationInfo")
		local v_u_5 = requireInfo("HatInfo")
		local v_u_6 = requireInfo("SizeInfo")
		local v_u_7 = {
			["Content"] = {
				["Classic"] = {
					["Name"] = "Classic",
					["Rarity"] = "Common",
					["Rate"] = 2
				},
				["Chilly"] = {
					["Name"] = "Chilly",
					["Rarity"] = "Common",
					["Rate"] = 3
				},
				["Builder"] = {
					["Name"] = "Builder",
					["Rarity"] = "Common",
					["Rate"] = 4
				},
				["Noob"] = {
					["Name"] = "Noob",
					["Rarity"] = "Common",
					["Rate"] = 5
				},
				["Bob"] = {
					["Name"] = "Bob",
					["Rarity"] = "Common",
					["Rate"] = 6
				},
				["Candy"] = {
					["Name"] = "Candy",
					["Rarity"] = "Common",
					["Rate"] = 7
				},
				["Yolked"] = {
					["Name"] = "Yolked",
					["Rarity"] = "Common",
					["Rate"] = 8
				},
				["Farmer"] = {
					["Name"] = "Farmer",
					["Rarity"] = "Common",
					["Rate"] = 6
				},
				["Chef"] = {
					["Name"] = "Chef",
					["Rarity"] = "Common",
					["Rate"] = 7
				},
				["Cop"] = {
					["Name"] = "Cop",
					["Rarity"] = "Common",
					["Rate"] = 9
				},
				["Pants"] = {
					["Name"] = "Pants",
					["Rarity"] = "Rare",
					["Rate"] = 10
				},
				["Snazzy"] = {
					["Name"] = "Snazzy",
					["Rarity"] = "Rare",
					["Rate"] = 13
				},
				["Bubbles"] = {
					["Name"] = "Bubbles",
					["Rarity"] = "Rare",
					["Rate"] = 17
				},
				["Shades"] = {
					["Name"] = "Shades",
					["Rarity"] = "Rare",
					["Rate"] = 22
				},
				["Autumnal"] = {
					["Name"] = "Autumnal",
					["Rarity"] = "Rare",
					["Rate"] = 40
				},
				["Doggy"] = {
					["Name"] = "Doggy",
					["Rarity"] = "Rare",
					["Rate"] = 70
				},
				["Chicken"] = {
					["Name"] = "Chicken",
					["Rarity"] = "Rare",
					["Rate"] = 85
				},
				["Mouse"] = {
					["Name"] = "Mouse",
					["Rarity"] = "Rare",
					["Rate"] = 100
				},
				["Sargeant"] = {
					["Name"] = "Sargeant",
					["Rarity"] = "Rare",
					["Rate"] = 200
				},
				["OldSchool"] = {
					["Name"] = "Old-School",
					["Rarity"] = "Rare",
					["Rate"] = 220
				},
				["Sk8r"] = {
					["Name"] = "Sk8r",
					["Rarity"] = "Rare",
					["Rate"] = 260
				},
				["Cowboy"] = {
					["Name"] = "Cowboy",
					["Rarity"] = "Rare",
					["Rate"] = 13
				},
				["Jester"] = {
					["Name"] = "Jester",
					["Rarity"] = "Rare",
					["Rate"] = 24
				},
				["Explorer"] = {
					["Name"] = "Explorer",
					["Rarity"] = "Rare",
					["Rate"] = 70
				},
				["Pirate"] = {
					["Name"] = "Pirate",
					["Rarity"] = "Rare",
					["Rate"] = 82
				},
				["Bunny"] = {
					["Name"] = "Bunny",
					["Rarity"] = "Rare",
					["Rate"] = 100
				},
				["Pumpkin"] = {
					["Name"] = "Pumpkin",
					["Rarity"] = "Rare",
					["Rate"] = 220
				},
				["Ghost"] = {
					["Name"] = "Ghost",
					["Rarity"] = "Rare",
					["Rate"] = 160
				},
				["Vampire"] = {
					["Name"] = "Vampire",
					["Rarity"] = "Rare",
					["Rate"] = 190
				},
				["PurpleMist"] = {
					["Name"] = "Purple Mist",
					["Rarity"] = "Rare",
					["Rate"] = 230
				},
				["Diamond"] = {
					["Name"] = "Diamond",
					["Rarity"] = "Gem",
					["Rate"] = 300
				},
				["Emerald"] = {
					["Name"] = "Emerald",
					["Rarity"] = "Gem",
					["Rate"] = 380
				},
				["Ruby"] = {
					["Name"] = "Ruby",
					["Rarity"] = "Gem",
					["Rate"] = 470
				},
				["Amethyst"] = {
					["Name"] = "Amethyst",
					["Rarity"] = "Gem",
					["Rate"] = 580
				},
				["Cooked"] = {
					["Name"] = "Cooked",
					["Rarity"] = "Epic",
					["Rate"] = 600
				},
				["Guest"] = {
					["Name"] = "Guest",
					["Rarity"] = "Epic",
					["Rate"] = 690
				},
				["Ducky"] = {
					["Name"] = "Ducky",
					["Rarity"] = "Epic",
					["Rate"] = 840
				},
				["Dragon"] = {
					["Name"] = "Dragon",
					["Rarity"] = "Epic",
					["Rate"] = 960
				},
				["Scales"] = {
					["Name"] = "Scales",
					["Rarity"] = "Epic",
					["Rate"] = 1140
				},
				["Golden"] = {
					["Name"] = "Golden",
					["Rarity"] = "Epic",
					["Rate"] = 1440
				},
				["Eyeclops"] = {
					["Name"] = "Eyeclops",
					["Rarity"] = "Epic",
					["Rate"] = 1470
				},
				["Blarg"] = {
					["Name"] = "Blarg",
					["Rarity"] = "Epic",
					["Rate"] = 1510
				},
				["Explosive"] = {
					["Name"] = "Explosive",
					["Rarity"] = "Epic",
					["Rate"] = 1560
				},
				["Assassin"] = {
					["Name"] = "Assassin",
					["Rarity"] = "Epic",
					["Rate"] = 1860
				},
				["Samurai"] = {
					["Name"] = "Samurai",
					["Rarity"] = "Epic",
					["Rate"] = 2220
				},
				["PizzaBoy"] = {
					["Name"] = "PizzaBoy",
					["Rarity"] = "Epic",
					["Rate"] = 4440
				},
				["Possessed"] = {
					["Name"] = "Possessed",
					["Rarity"] = "Epic",
					["Rate"] = 5040
				},
				["King"] = {
					["Name"] = "King",
					["Rarity"] = "Epic",
					["Rate"] = 6240
				},
				["Toxic"] = {
					["Name"] = "Toxic",
					["Rarity"] = "Epic",
					["Rate"] = 8040
				},
				["Shocked"] = {
					["Name"] = "Shocked",
					["Rarity"] = "Epic",
					["Rate"] = 24200
				},
				["Overgrown"] = {
					["Name"] = "Overgrown",
					["Rarity"] = "Epic",
					["Rate"] = 1000
				},
				["Void"] = {
					["Name"] = "Void",
					["Rarity"] = "Epic",
					["Rate"] = 650
				},
				["Overlord"] = {
					["Name"] = "Overlord",
					["Rarity"] = "Epic",
					["Rate"] = 1250
				},
				["Radioactive"] = {
					["Name"] = "Radioactive",
					["Rarity"] = "Legendary",
					["Rate"] = 33200
				},
				["Builderman"] = {
					["Name"] = "Builderman",
					["Rarity"] = "Legendary",
					["Rate"] = 39200
				},
				["Steampunk"] = {
					["Name"] = "Steampunk",
					["Rarity"] = "Legendary",
					["Rate"] = 45200
				},
				["Shedletsky"] = {
					["Name"] = "Shedletsky",
					["Rarity"] = "Legendary",
					["Rate"] = 51200
				},
				["Wizard"] = {
					["Name"] = "Wizard",
					["Rarity"] = "Legendary",
					["Rate"] = 57200
				},
				["Sunburst"] = {
					["Name"] = "Sunburst",
					["Rarity"] = "Legendary",
					["Rate"] = 90200
				},
				["Rich"] = {
					["Name"] = "Rich",
					["Rarity"] = "Legendary",
					["Rate"] = 120000
				},
				["Flaming"] = {
					["Name"] = "Flaming",
					["Rarity"] = "Legendary",
					["Rate"] = 140000
				},
				["Chromatic"] = {
					["Name"] = "Chromatic",
					["Rarity"] = "Godly",
					["Rate"] = 180000
				},
				["Heavenly"] = {
					["Name"] = "Heavenly",
					["Rarity"] = "Godly",
					["Rate"] = 200000
				},
				["Galactic"] = {
					["Name"] = "Galactic",
					["Rarity"] = "Godly",
					["Rate"] = 350000
				},
				["Sakura"] = {
					["Name"] = "Sakura",
					["Rarity"] = "Godly",
					["Rate"] = 260000
				},
				["Lovestruck"] = {
					["Name"] = "Lovestruck",
					["Rarity"] = "Godly",
					["Rate"] = 300000
				},
				["Infernal"] = {
					["Name"] = "Infernal",
					["Rarity"] = "Godly",
					["Rate"] = 360000
				},
				["Blazing"] = {
					["Name"] = "Blazing",
					["Rarity"] = "Godly",
					["Rate"] = 520000
				},
				["Demon"] = {
					["Name"] = "Demon",
					["Rarity"] = "Godly",
					["Rate"] = 950000
				},
				["Mourner"] = {
					["Name"] = "Mourner",
					["Rarity"] = "Godly",
					["Rate"] = 420000
				},
				["Spirit"] = {
					["Name"] = "Spirit",
					["Rarity"] = "Godly",
					["Rate"] = 520000
				},
				["Abyss"] = {
					["Name"] = "Abyss",
					["Rarity"] = "Godly",
					["Rate"] = 650000
				},
				["Prism"] = {
					["Name"] = "Prism",
					["Rarity"] = "Godly",
					["Rate"] = 1200000
				},
				["Godly"] = {
					["Name"] = "Godly",
					["Rarity"] = "Godly",
					["Rate"] = 2500000
				},
				["Gilded"] = {
					["Name"] = "Gilded",
					["Rarity"] = "Secret",
					["Rate"] = 2000000
				},
				["Arcanist"] = {
					["Name"] = "Arcanist",
					["Rarity"] = "Secret",
					["Rate"] = 2800000
				},
				["Starfall"] = {
					["Name"] = "Starfall",
					["Rarity"] = "Secret",
					["Rate"] = 4000000
				},
				["Supernova"] = {
					["Name"] = "Supernova",
					["Rarity"] = "Secret",
					["Rate"] = 6000000
				},
				["Paradox"] = {
					["Name"] = "Paradox",
					["Rarity"] = "Secret",
					["Rate"] = 10000000
				},
				["Biohazard"] = {
					["Name"] = "Biohazard",
					["Rarity"] = "Secret",
					["Rate"] = 3500000
				},
				["Duchess"] = {
					["Name"] = "Duchess",
					["Rarity"] = "Secret",
					["Rate"] = 4800000
				},
				["Jackpot"] = {
					["Name"] = "Jackpot",
					["Rarity"] = "Secret",
					["Rate"] = 6500000
				},
				["Kraken"] = {
					["Name"] = "Kraken",
					["Rarity"] = "Secret",
					["Rate"] = 9500000
				},
				["Corrupted"] = {
					["Name"] = "Corrupted",
					["Rarity"] = "Secret",
					["Rate"] = 14000000
				},
				["TidalVeil"] = {
					["Name"] = "Tidal Veil",
					["Rarity"] = "Secret",
					["Rate"] = 5500000
				},
				["RubberDucky"] = {
					["Name"] = "Rubber Ducky",
					["Rarity"] = "Secret",
					["Rate"] = 9500000
				},
				["AbyssalTide"] = {
					["Name"] = "Abyssal Tide",
					["Rarity"] = "Secret",
					["Rate"] = 15000000
				},
				["MoonJelly"] = {
					["Name"] = "Moon Jelly",
					["Rarity"] = "Secret",
					["Rate"] = 25000000
				},
				["Kernel"] = {
					["Name"] = "Kernel",
					["Rarity"] = "Secret",
					["Rate"] = 9500000
				},
				["Malware"] = {
					["Name"] = "Malware",
					["Rarity"] = "Secret",
					["Rate"] = 16000000
				},
				["Cyberpunk"] = {
					["Name"] = "Cyberpunk",
					["Rarity"] = "Secret",
					["Rate"] = 23000000
				},
				["NeonCircuit"] = {
					["Name"] = "Neon Circuit",
					["Rarity"] = "Secret",
					["Rate"] = 40000000
				},
				["ArcaneArtery"] = {
					["Name"] = "Arcane Artery",
					["Rarity"] = "Secret",
					["Rate"] = 14500000
				},
				["Solaris"] = {
					["Name"] = "Solaris",
					["Rarity"] = "Secret",
					["Rate"] = 25000000
				},
				["Nebula"] = {
					["Name"] = "Nebula",
					["Rarity"] = "Secret",
					["Rate"] = 36000000
				},
				["EventHorizon"] = {
					["Name"] = "Event Horizon",
					["Rarity"] = "Secret",
					["Rate"] = 60000000
				},
				["Love"] = {
					["Name"] = "Love",
					["Rarity"] = "Secret",
					["Rate"] = 26500000
				},
				["CrimsonPeony"] = {
					["Name"] = "Crimson Peony",
					["Rarity"] = "Secret",
					["Rate"] = 35000000
				},
				["PinkFlame"] = {
					["Name"] = "Pink Flame",
					["Rarity"] = "Secret",
					["Rate"] = 45000000
				},
				["SakuraReaper"] = {
					["Name"] = "Sakura Reaper",
					["Rarity"] = "Secret",
					["Rate"] = 66000000
				},
				["Nova"] = {
					["Name"] = "Nova",
					["Rarity"] = "Secret",
					["Rate"] = 108000000
				},
				["BriarWraith"] = {
					["Name"] = "Briar Wraith",
					["Rarity"] = "Secret",
					["Rate"] = 47000000
				},
				["RoyalTwist"] = {
					["Name"] = "Royal Twist",
					["Rarity"] = "Secret",
					["Rate"] = 62000000
				},
				["AuroraCurtain"] = {
					["Name"] = "Aurora Curtain",
					["Rarity"] = "Secret",
					["Rate"] = 82000000
				},
				["GravityWell"] = {
					["Name"] = "Gravity Well",
					["Rarity"] = "Secret",
					["Rate"] = 120000000
				},
				["StormConduit"] = {
					["Name"] = "Storm Conduit",
					["Rarity"] = "Secret",
					["Rate"] = 200000000
				},
				["HeatWave"] = {
					["Name"] = "Heat Wave",
					["Rarity"] = "Secret",
					["Rate"] = 83000000
				},
				["CrimsonArc"] = {
					["Name"] = "Crimson Arc",
					["Rarity"] = "Secret",
					["Rate"] = 110000000
				},
				["CrimsonEclipse"] = {
					["Name"] = "Crimson Eclipse",
					["Rarity"] = "Secret",
					["Rate"] = 146000000
				},
				["LeviathanMaw"] = {
					["Name"] = "Leviathan Maw",
					["Rarity"] = "Secret",
					["Rate"] = 215000000
				},
				["MagmaCore"] = {
					["Name"] = "Magma Core",
					["Rarity"] = "Secret",
					["Rate"] = 365000000
				},
				["SoulShackles"] = {
					["Name"] = "Soul Shackles",
					["Rarity"] = "Secret",
					["Rate"] = 147000000
				},
				["LivingFear"] = {
					["Name"] = "Living Fear",
					["Rarity"] = "Secret",
					["Rate"] = 194000000
				},
				["SumiSpirit"] = {
					["Name"] = "Sumi Spirit",
					["Rarity"] = "Secret",
					["Rate"] = 257000000
				},
				["StainedSanctum"] = {
					["Name"] = "Stained Sanctum",
					["Rarity"] = "Secret",
					["Rate"] = 375000000
				},
				["TheWatcher"] = {
					["Name"] = "The Watcher",
					["Rarity"] = "Secret",
					["Rate"] = 626000000
				},
				["PolarisCrown"] = {
					["Name"] = "Polaris Crown",
					["Rarity"] = "Secret",
					["Rate"] = 260000000
				},
				["FrostBite"] = {
					["Name"] = "Frost Bite",
					["Rarity"] = "Secret",
					["Rate"] = 343000000
				},
				["GlacierBloom"] = {
					["Name"] = "Glacier Bloom",
					["Rarity"] = "Secret",
					["Rate"] = 454000000
				},
				["GlacialTitan"] = {
					["Name"] = "Glacial Titan",
					["Rarity"] = "Secret",
					["Rate"] = 663000000
				},
				["GlacierCrown"] = {
					["Name"] = "Glacier Crown",
					["Rarity"] = "Secret",
					["Rate"] = 1100000000
				},
				["Riptide"] = {
					["Name"] = "Riptide",
					["Rarity"] = "Secret",
					["Rate"] = 7000000
				},
				["Bitcrush"] = {
					["Name"] = "Bitcrush",
					["Rarity"] = "Secret",
					["Rate"] = 12000000
				},
				["Redvoid"] = {
					["Name"] = "Redvoid",
					["Rarity"] = "Secret",
					["Rate"] = 19000000
				},
				["BloodHydra"] = {
					["Name"] = "Blood Hydra",
					["Rarity"] = "Exotic",
					["Rate"] = 458000000
				},
				["FatalError"] = {
					["Name"] = "Fatal Error",
					["Rarity"] = "Exotic",
					["Rate"] = 604000000
				},
				["ScarletEclipse"] = {
					["Name"] = "Scarlet Eclipse",
					["Rarity"] = "Exotic",
					["Rate"] = 801000000
				},
				["BloodmoonOoze"] = {
					["Name"] = "Bloodmoon Ooze",
					["Rarity"] = "Exotic",
					["Rate"] = 1170000000
				},
				["DeadStar"] = {
					["Name"] = "Dead Star",
					["Rarity"] = "Exotic",
					["Rate"] = 1920000000
				},
				["LavaLamp"] = {
					["Name"] = "Lava Lamp",
					["Rarity"] = "Exotic",
					["Rate"] = 805000000
				},
				["MoltenBlood"] = {
					["Name"] = "Molten Blood",
					["Rarity"] = "Exotic",
					["Rate"] = 1060000000
				},
				["SolarProminence"] = {
					["Name"] = "Solar Prominence",
					["Rarity"] = "Exotic",
					["Rate"] = 1410000000
				},
				["BlindRage"] = {
					["Name"] = "Blind Rage",
					["Rarity"] = "Exotic",
					["Rate"] = 2050000000
				},
				["SacredFlame"] = {
					["Name"] = "Sacred Flame",
					["Rarity"] = "Exotic",
					["Rate"] = 3380000000
				},
				["StoneAwakening"] = {
					["Name"] = "Stone Awakening",
					["Rarity"] = "Exotic",
					["Rate"] = 1420000000
				},
				["ThousandEdge"] = {
					["Name"] = "Thousand Edge",
					["Rarity"] = "Exotic",
					["Rate"] = 1870000000
				},
				["PrismGyre"] = {
					["Name"] = "Prism Gyre",
					["Rarity"] = "Exotic",
					["Rate"] = 2480000000
				},
				["AbyssalPressure"] = {
					["Name"] = "Abyssal Pressure",
					["Rarity"] = "Exotic",
					["Rate"] = 3610000000
				},
				["OceanOrb"] = {
					["Name"] = "Ocean Orb",
					["Rarity"] = "Exotic",
					["Rate"] = 5950000000
				},
				["IronClockwork"] = {
					["Name"] = "Iron Clockwork",
					["Rarity"] = "Exotic",
					["Rate"] = 2490000000
				},
				["ReactorShell"] = {
					["Name"] = "Reactor Shell",
					["Rarity"] = "Exotic",
					["Rate"] = 3290000000
				},
				["ChronosEngine"] = {
					["Name"] = "Chronos Engine",
					["Rarity"] = "Exotic",
					["Rate"] = 4370000000
				},
				["IonMesh"] = {
					["Name"] = "Ion Mesh",
					["Rarity"] = "Exotic",
					["Rate"] = 6360000000
				},
				["InkRequiem"] = {
					["Name"] = "Ink Requiem",
					["Rarity"] = "Exotic",
					["Rate"] = 10500000000
				},
				["VioletSwell"] = {
					["Name"] = "Violet Swell",
					["Rarity"] = "Exotic",
					["Rate"] = 4390000000
				},
				["RealityTear"] = {
					["Name"] = "Reality Tear",
					["Rarity"] = "Exotic",
					["Rate"] = 5800000000
				},
				["VoidMaw"] = {
					["Name"] = "Void Maw",
					["Rarity"] = "Exotic",
					["Rate"] = 7680000000
				},
				["HeavenlyOrbit"] = {
					["Name"] = "Heavenly Orbit",
					["Rarity"] = "Exotic",
					["Rate"] = 11200000000
				},
				["CosmicSovereign"] = {
					["Name"] = "Cosmic Sovereign",
					["Rarity"] = "Exotic",
					["Rate"] = 18400000000
				},
				["HopeEternal"] = {
					["Name"] = "Hope Eternal",
					["Rarity"] = "Exotic",
					["Rate"] = 7730000000
				},
				["GlassCannon"] = {
					["Name"] = "Glass Cannon",
					["Rarity"] = "Exotic",
					["Rate"] = 10200000000
				},
				["WhiteNoise"] = {
					["Name"] = "White Noise",
					["Rarity"] = "Exotic",
					["Rate"] = 13500000000
				},
				["QuicksilverRise"] = {
					["Name"] = "Quicksilver Rise",
					["Rarity"] = "Exotic",
					["Rate"] = 19700000000
				},
				["Thunderstrike"] = {
					["Name"] = "Thunderstrike",
					["Rarity"] = "Exotic",
					["Rate"] = 32500000000
				},
				["TesseractBlack"] = {
					["Name"] = "Tesseract Black",
					["Rarity"] = "Exotic",
					["Rate"] = 13600000000
				},
				["ChronoTyrantBlack"] = {
					["Name"] = "Chrono Tyrant Black",
					["Rarity"] = "Exotic",
					["Rate"] = 18000000000
				},
				["ClockworkBlack"] = {
					["Name"] = "Clockwork Black",
					["Rarity"] = "Exotic",
					["Rate"] = 23800000000
				},
				["BinaryBlack"] = {
					["Name"] = "Binary Black",
					["Rarity"] = "Exotic",
					["Rate"] = 34700000000
				},
				["GlitchBlack"] = {
					["Name"] = "Glitch Black",
					["Rarity"] = "Exotic",
					["Rate"] = 57100000000
				},
				["BloodSupernovaYellow"] = {
					["Name"] = "Blood Supernova Yellow",
					["Rarity"] = "Exotic",
					["Rate"] = 23900000000
				},
				["TidalYellow"] = {
					["Name"] = "Tidal Yellow",
					["Rarity"] = "Exotic",
					["Rate"] = 31600000000
				},
				["DNAYellow"] = {
					["Name"] = "DNA Yellow",
					["Rarity"] = "Exotic",
					["Rate"] = 41900000000
				},
				["NatureYellow"] = {
					["Name"] = "Nature Yellow",
					["Rarity"] = "Exotic",
					["Rate"] = 61000000000
				},
				["MagmaYellow"] = {
					["Name"] = "Magma Yellow",
					["Rarity"] = "Exotic",
					["Rate"] = 101000000000
				},
				["DragonPearl"] = {
					["Name"] = "Dragon Pearl",
					["Rarity"] = "Exotic",
					["Rate"] = 42100000000
				},
				["CrimsonSingularity"] = {
					["Name"] = "Crimson Singularity",
					["Rarity"] = "Exotic",
					["Rate"] = 55600000000
				},
				["TotalEclipse"] = {
					["Name"] = "Total Eclipse",
					["Rarity"] = "Exotic",
					["Rate"] = 73700000000
				},
				["BloodTide"] = {
					["Name"] = "Blood Tide",
					["Rarity"] = "Exotic",
					["Rate"] = 107000000000
				},
				["SaturnRed"] = {
					["Name"] = "Saturn Red",
					["Rarity"] = "Exotic",
					["Rate"] = 177000000000
				},
				["Scrapheap"] = {
					["Name"] = "Scrapheap",
					["Rarity"] = "Exclusive",
					["Rate"] = 0.6,
					["Relative"] = 0.6,
					["Exclusive"] = "Halloween Egg"
				},
				["Specter"] = {
					["Name"] = "Specter",
					["Rarity"] = "Exclusive",
					["Rate"] = 0.7,
					["Relative"] = 0.7,
					["Exclusive"] = "Halloween Egg"
				},
				["Molten"] = {
					["Name"] = "Molten",
					["Rarity"] = "Exclusive",
					["Rate"] = 0.8,
					["Relative"] = 0.8,
					["Exclusive"] = "Halloween Egg"
				},
				["Doomsday"] = {
					["Name"] = "Doomsday",
					["Rarity"] = "Exclusive",
					["Rate"] = 1,
					["Relative"] = 1,
					["Exclusive"] = "Halloween Egg"
				},
				["PumpkinZombie"] = {
					["Name"] = "Pumpkin Zombie",
					["Rarity"] = "Exclusive",
					["Rate"] = 1.3,
					["Relative"] = 1.3,
					["Exclusive"] = "Halloween Egg"
				},
				["PoisonIvy"] = {
					["Name"] = "Poison Ivy",
					["Rarity"] = "Exclusive",
					["Rate"] = 0.6,
					["Relative"] = 0.6,
					["Exclusive"] = "Gamma Egg"
				},
				["TectonicRift"] = {
					["Name"] = "Tectonic Rift",
					["Rarity"] = "Exclusive",
					["Rate"] = 0.7,
					["Relative"] = 0.7,
					["Exclusive"] = "Gamma Egg"
				},
				["BloodEclipse"] = {
					["Name"] = "Blood Eclipse",
					["Rarity"] = "Exclusive",
					["Rate"] = 0.8,
					["Relative"] = 0.8,
					["Exclusive"] = "Gamma Egg"
				},
				["FracturedMind"] = {
					["Name"] = "Fractured Mind",
					["Rarity"] = "Exclusive",
					["Rate"] = 1,
					["Relative"] = 1,
					["Exclusive"] = "Gamma Egg"
				},
				["CrimsonVein"] = {
					["Name"] = "Crimson Vein",
					["Rarity"] = "Exclusive",
					["Rate"] = 1.3,
					["Relative"] = 1.3,
					["Exclusive"] = "Gamma Egg"
				},
				["LimitedInfernal"] = {
					["Name"] = "Infernal",
					["Rarity"] = "Exclusive",
					["Rate"] = 1.1,
					["Relative"] = 1.1,
					["EnclosureBoost"] = 0.25,
					["Exclusive"] = "Limited Offer"
				},
				["LimitedFrostbite"] = {
					["Name"] = "Frostbite",
					["Rarity"] = "Exclusive",
					["Rate"] = 1.15,
					["Relative"] = 1.15,
					["EnclosureBoost"] = 0.3,
					["Exclusive"] = "Limited Offer"
				},
				["LimitedToxicity"] = {
					["Name"] = "Toxicity",
					["Rarity"] = "Exclusive",
					["Rate"] = 1.2,
					["Relative"] = 1.2,
					["EnclosureBoost"] = 0.35,
					["Exclusive"] = "Limited Offer"
				},
				["Goober"] = {
					["Name"] = "Goober",
					["Rarity"] = "Exclusive",
					["Rate"] = 3000,
					["Exclusive"] = "Playtime Reward"
				},
				["Glitch"] = {
					["Name"] = "Glitch",
					["Rarity"] = "Exclusive",
					["Rate"] = 500,
					["Exclusive"] = "Divine Egg"
				},
				["Aurora"] = {
					["Name"] = "Aurora",
					["Rarity"] = "Exclusive",
					["Rate"] = 2500,
					["Exclusive"] = "Divine Egg"
				},
				["Binary"] = {
					["Name"] = "Binary",
					["Rarity"] = "Exclusive",
					["Rate"] = 12000,
					["Exclusive"] = "Divine Egg"
				},
				["Aquamarine"] = {
					["Name"] = "Aquamarine",
					["Rarity"] = "Exclusive",
					["Rate"] = 35000,
					["Exclusive"] = "Divine Egg"
				},
				["Velocity"] = {
					["Name"] = "Velocity",
					["Rarity"] = "Exclusive",
					["Rate"] = 150000,
					["Exclusive"] = "Divine Egg"
				}
			}
		}
		local v_u_8 = {
			"Head",
			"Torso",
			"Left Arm",
			"Right Arm",
			"Left Leg",
			"Right Leg"
		}
		local v_u_9 = {}
		function v_u_7.IsFused(p10)
			local v11
			if typeof(p10) == "string" then
				v11 = p10:sub(1, 6) == "Fused~"
			else
				v11 = false
			end
			return v11
		end
		function v_u_7.EncodeFused(p12, p13, p14)
			local v15 = {}
			local v16 = math.floor(p12)
			__set_list(v15, 1, {"Fused", tostring(v16), (tostring(p13))})
			for _, v17 in v_u_8 do
				local v18 = p14[v17]
				table.insert(v15, v18)
			end
			return table.concat(v15, "~")
		end
		function v_u_7.ParseFused(p19)
			if not v_u_7.IsFused(p19) then
				return nil
			end
			local v20 = v_u_9[p19]
			if v20 ~= nil then
				return v20 or nil
			end
			local v21 = string.split(p19, "~")
			local v22 = v21[2]
			local v23 = tonumber(v22)
			local v24 = v21[3]
			local v25 = tonumber(v24)
			local v26 = {}
			local v27
			if v23 == nil or v25 == nil then
				v27 = false
			else
				v27 = #v21 == #v_u_8 + 3
			end
			if v27 then
				for v28, v29 in v_u_8 do
					local v30 = v21[3 + v28]
					local v31 = v_u_7.Content
					if not rawget(v31, v30) then
						v27 = false
						break
					end
					v26[v29] = v30
				end
			end
			if not v27 then
				v_u_9[p19] = false
				return nil
			end
			local v32 = requireInfo("FusionInfo")
			local v33 = {
				["Name"] = nil,
				["Rarity"] = "Fusion",
				["Rate"] = nil,
				["Exclusive"] = "Fusion Lab",
				["Fused"] = true,
				["Quality"] = nil,
				["Parts"] = nil,
				["Name"] = ("%* Fusion"):format((v32.Qualities[v25] or v32.Qualities[1]).Name),
				["Rate"] = v23,
				["Quality"] = v25,
				["Parts"] = v26
			}
			v_u_9[p19] = v33
			return v33
		end
		local v34 = v_u_7.Content
		setmetatable(v34, {
			["__index"] = function(_, p35)
				return v_u_7.ParseFused(p35)
			end
		})
		v_u_7.LevelGrowth = 0.15
		v_u_7.MaxLevel = 10
		v_u_7.FuseTiming = {
			["Stasis"] = 0.8,
			["Flash"] = 0.6,
			["Shrink"] = 0.25,
			["Pop"] = 0.2,
			["Launch"] = 0.8
		}
		function v_u_7.GetFuseLaunchTime()
			local v36 = v_u_7.FuseTiming
			return v36.Stasis + v36.Flash + v36.Shrink + v36.Pop
		end
		function v_u_7.GetFuseLandTime()
			return v_u_7.GetFuseLaunchTime() + v_u_7.FuseTiming.Launch
		end
		v_u_7.SellRefund = 0.35
		v_u_7.ExclusiveSellSeconds = 240
		function v_u_7.Get(p37)
			local v38 = v_u_7.Content[p37]
			if v38 then
				return v38
			end
			error((("Could not find zombie with id %*"):format(p37)))
		end
		v_u_7.BestRateAttribute = "BestZombieRate"
		function v_u_7.GetBestRate(p39)
			local v40 = 0
			for v41 in p39 or {} do
				local v42 = v_u_7.Content[v41:match(":(.+)$") or v41]
				if not v42 or (v42.Relative or (v42.Fused or v40 >= v42.Rate)) then
					continue
				end
				v40 = v42.Rate
			end
			return v40
		end
		function v_u_7.GetOwnerBest(p43)
			if not p43 then
				if v_u_2:IsClient() then
					p43 = v_u_1.LocalPlayer
				else
					p43 = nil
				end
			end
			return p43 and p43:GetAttribute(v_u_7.BestRateAttribute) or 0
		end
		function v_u_7.DescribeRelative(p44, _)
			local v45 = v_u_7.Content[p44]
			if not (v45 and v45.Relative) then
				return nil
			end
			local v46 = v45.Relative * 100 + 0.5
			return ("%*%% your best"):format((math.floor(v46)))
		end
		function v_u_7.DescribeBoost(p47)
			local v48 = v_u_7.Content[p47]
			if not (v48 and v48.EnclosureBoost) then
				return nil
			end
			local v49 = v48.EnclosureBoost * 100 + 0.5
			return ("+%*%% enclosure cash"):format((math.floor(v49)))
		end
		function v_u_7.GetEnclosureMultiplier(p50)
			local v51 = 0
			for _, v52 in p50 or {} do
				local v53 = v_u_7.Content[v52.ZombieID]
				if not v53 or (not v53.EnclosureBoost or v51 >= v53.EnclosureBoost) then
					continue
				end
				v51 = v53.EnclosureBoost
			end
			return v51 + 1
		end
		function v_u_7.FormatRate(p54, p55, p56)
			local v57 = v_u_7.DescribeRelative(p54, true)
			if v57 then
				return ("$%*/s \226\128\162 %*"):format(p56(p55), v57)
			else
				return ("$%*/s"):format((p56(p55)))
			end
		end
		function v_u_7.GetBaseRate(p58, p59)
			local v60 = v_u_7.Content[p58]
			if v60 then
				if v60.Relative then
					return v60.Relative * v_u_7.GetOwnerBest(p59)
				else
					return v60.Rate
				end
			else
				return 0
			end
		end
		function v_u_7.CalculateRate(p61, p62, p63, p64, p65, p66)
			if not v_u_7.Get(p61) then
				return 0
			end
			local v67 = math.max(p62 or 1, 1)
			local v68 = v_u_7.GetBaseRate(p61, p65) * (1 + (v67 - 1) * v_u_7.LevelGrowth)
			local v69 = not p66 and 1 or 1 + v_u_5.GetBoost(p66) / 100
			local v70 = v68 * v_u_4.GetMultiplier(p63) * v_u_6.GetMultiplier(p64) * v69
			return math.ceil(v70)
		end
		local v_u_71 = nil
		local function v_u_82(p72)
			if not v_u_71 then
				local v73 = requireInfo("EggInfo")
				v_u_71 = {}
				for _, v74 in v73.Content do
					local v75 = 0
					local v76 = 0
					for v77, v78 in v74.Contents do
						v75 = v75 + v_u_7.Content[v77].Rate * v78
						v76 = v76 + v78
					end
					local v79 = {
						["Price"] = v74.Price,
						["AverageRate"] = v75 / v76
					}
					for v80 in v74.Contents do
						local v81 = v_u_71[v80]
						if v81 and v74.Price >= v81.Price then
							continue
						end
						v_u_71[v80] = v79
					end
				end
			end
			return v_u_71[p72]
		end
		function v_u_7.GetIncome(p83, p84)
			local v85 = 0
			for _, v86 in p83 or {} do
				local v87 = v_u_7.GetEnclosureMultiplier(v86.Zombies)
				for _, v88 in v86.Zombies or {} do
					v85 = v85 + v_u_7.CalculateRate(v88.ZombieID, v88.Level, v88.Mutation, v88.Size, p84, v_u_5.GetWorn(v88)) * v87
				end
			end
			return v85
		end
		function v_u_7.CalculateValue(p89, p90, p91, p92, p93)
			local v94 = v_u_7.CalculateRate(p89, p90, p91, p92, p93)
			local v95 = v_u_82(p89)
			if v95 and not v_u_7.Content[p89].Relative then
				local v96 = v95.Price * v_u_7.SellRefund * v94 / v95.AverageRate
				return math.floor(v96)
			else
				local v97 = v94 * v_u_7.ExclusiveSellSeconds
				return math.floor(v97)
			end
		end
		function v_u_7.IndexKey(p98, p99)
			return ("%*:%*"):format(p99 or "None", p98)
		end
		return v_u_7
	end

	Loaders["MutationInfo"] = function()
		local v_u_5 = requireInfo("Utils_roll")
		local v_u_49 = {}
		local v61 = {
			["None"] = {
				["Name"] = "None",
				["Multiplier"] = 1,
				["Chance"] = 92.9,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(200, 200, 200),
			},
			["Golden"] = {
				["Name"] = "Golden",
				["Multiplier"] = 1.2,
				["Chance"] = 5,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(255, 200, 40),
			},
			["Snowflake"] = {
				["Name"] = "Snowflake",
				["Multiplier"] = 2,
				["Chance"] = 1,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(130, 220, 255),
			},
			["Shadow"] = {
				["Name"] = "Shadow",
				["Multiplier"] = 3,
				["Chance"] = 0.5,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(90, 60, 160),
			},
			["Rainbow"] = {
				["Name"] = "Rainbow",
				["Multiplier"] = 5,
				["Chance"] = 0.1,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(255, 110, 200),
			},
			["Radioactive"] = {
				["Name"] = "Radioactive",
				["Multiplier"] = 7,
				["Chance"] = 0.1,
				["WeatherOnly"] = true,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(120, 255, 60),
			},
			["Lava"] = {
				["Name"] = "Lava",
				["Multiplier"] = 5.5,
				["Chance"] = 0.1,
				["WeatherOnly"] = true,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(255, 120, 30),
			},
			["BloodMoon"] = {
				["Name"] = "Blood Moon",
				["Multiplier"] = 6.5,
				["Chance"] = 0.1,
				["WeatherOnly"] = true,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(210, 25, 45),
			},
			["Galaxy"] = {
				["Name"] = "Galaxy",
				["Multiplier"] = 8,
				["Chance"] = 0.1,
				["WeatherOnly"] = true,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(150, 95, 255),
			},
			["Arcade"] = {
				["Name"] = "Arcade",
				["Multiplier"] = 10,
				["Chance"] = 0.1,
				["WeatherOnly"] = true,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(0, 255, 200),
			},
			["Meteorite"] = {
				["Name"] = "Meteorite",
				["Multiplier"] = 6,
				["Chance"] = 0.1,
				["WeatherOnly"] = true,
				["Colour"] = nil,
				["Colour"] = Color3.fromRGB(255, 94, 46),
			}
		}
		v_u_49.Content = v61
		local v_u_62 = {}
		for v63, v64 in v_u_49.Content do
			if not v64.Chance or v64.WeatherOnly then
				continue
			end
			v_u_62[v63] = v64.Chance
		end
		function v_u_49.Get(p65)
			if p65 then
				return v_u_49.Content[p65]
			end
		end
		function v_u_49.Roll(p66)
			if not (p66 and next(p66)) then
				return v_u_5(v_u_62)
			end
			local v67 = {}
			for v68, v69 in v_u_49.Content do
				local v70 = p66[v68]
				if not v69.Chance or v69.WeatherOnly and not v70 then
					continue
				end
				v67[v68] = v69.Chance * (v70 or 1)
			end
			return v_u_5(v67)
		end
		function v_u_49.ApplyLuck(p71, p72)
			if p72 <= 0 then
				return p71
			end
			local v73 = not p71 and {} or table.clone(p71)
			for v74, v75 in v_u_49.Content do
				if v74 == "None" or (not v75.Chance or v75.WeatherOnly and not (p71 and p71[v74])) then
					continue
				end
				v73[v74] = (v73[v74] or 1) * (p72 + 1)
			end
			return v73
		end
		function v_u_49.GetMultiplier(p76)
			local v77 = v_u_49.Get(p76)
			return v77 and v77.Multiplier or 1
		end
		return v_u_49
	end

	Loaders["Utils_numberFormat"] = function()
		return function(p1, p2)
			if p2 then
				local v3 = p1 < 0 and "-" or ""
				local v4 = math.abs(p1)
				local v5 = math.floor(v4)
				local v6 = tostring(v5)
				local v7 = ""
				for v8 = #v6, 1, -1 do
					local v9 = #v6 - v8
					if v9 > 0 and v9 % 3 == 0 then
						v7 = "," .. v7
					end
					v7 = v6:sub(v8, v8) .. v7
				end
				return v3 .. v7
			end
			local v10 = math.abs(p1)
			local v11 = {
				"",
				"K",
				"M",
				"B",
				"T",
				"Q",
				"G",
				"A"
			}
			local v12 = 1
			while v10 >= 1000 and v12 < #v11 do
				v10 = v10 / 1000
				v12 = v12 + 1
			end
			local v13 = p1 < 0 and "-" or ""
			if v12 == 1 then
				local v14 = math.floor(v10)
				return v13 .. tostring(v14)
			end
			local v15 = v10 * 10
			local v16 = math.floor(v15) / 10
			if v16 ~= math.floor(v16) then
				return v13 .. string.format("%.1f", v16) .. v11[v12]
			end
			local v17 = math.floor(v16)
			return v13 .. tostring(v17) .. v11[v12]
		end
	end

	Loaders["Utils_roll"] = function()
		local v1 = game:GetService("ReplicatedStorage")

		local v_u_2 = Random.new()
		return function(p3)
			local v4 = 0
			for _, v5 in p3 do
				v4 = v4 + v5
			end
			local v6 = v_u_2:NextNumber(0, v4)
			local v7 = 0
			local v8 = nil
			for v9, v10 in p3 do
				v7 = v7 + v10
				if v6 <= v7 then
					return v9
				end
				v8 = v9
			end
			return v8
		end
	end

	Loaders["Utils_TimeFormat"] = function()
		local v_u_60 = {
			["Breakdown"] = function(p1)
				local v2 = math.floor(p1)
				local v3 = math.max(0, v2)
				local v4 = v3 / 86400
				local v5 = math.floor(v4)
				local v6 = v3 % 86400
				local v7 = v6 / 3600
				local v8 = math.floor(v7)
				local v9 = v6 % 3600
				local v10 = v9 / 60
				return {
					["Days"] = v5,
					["Hours"] = v8,
					["Minutes"] = math.floor(v10),
					["Seconds"] = v9 % 60
				}
			end,
			["ToClock"] = function(p11)
				local v12 = v_u_60.Breakdown(p11)
				local v13 = {}
				if v12.Days > 0 then
					local v14 = string.format
					local v15 = v12.Days
					table.insert(v13, v14("%02d", v15))
				end
				if v12.Hours > 0 then
					local v16 = string.format
					local v17 = v12.Hours
					table.insert(v13, v16("%02d", v17))
				end
				if v12.Minutes > 0 then
					local v18 = string.format
					local v19 = v12.Minutes
					table.insert(v13, v18("%02d", v19))
				end
				local v20 = string.format
				local v21 = v12.Seconds
				table.insert(v13, v20("%02d", v21))
				return table.concat(v13, ":")
			end,
			["ToMinutes"] = function(p22)
				local v23 = math.floor(p22)
				local v24 = math.max(0, v23)
				local v25 = v24 / 60
				local v26 = math.floor(v25)
				local v27 = v24 % 60
				if v26 > 0 then
					return string.format("%d:%02d", v26, v27)
				else
					return string.format("%02d", v27)
				end
			end,
			["ToShort"] = function(p28)
				local v29 = v_u_60.Breakdown(p28)
				local v30 = {}
				if v29.Days > 0 then
					local v31 = v29.Days .. "d"
					table.insert(v30, v31)
				end
				if v29.Hours > 0 then
					local v32 = v29.Hours .. "h"
					table.insert(v30, v32)
				end
				if v29.Minutes > 0 then
					local v33 = v29.Minutes .. "m"
					table.insert(v30, v33)
				end
				if v29.Seconds > 0 or #v30 == 0 then
					local v34 = v29.Seconds .. "s"
					table.insert(v30, v34)
				end
				return table.concat(v30, " ")
			end,
			["ToLong"] = function(p35)
				local v36 = v_u_60.Breakdown(p35)
				local v37 = {}
				local v38 = v36.Days
				if v38 > 0 then
					local v39 = v38 .. " " .. (v38 == 1 and "Day" or "Days")
					table.insert(v37, v39)
				end
				local v40 = v36.Hours
				if v40 > 0 then
					local v41 = v40 .. " " .. (v40 == 1 and "Hour" or "Hours")
					table.insert(v37, v41)
				end
				local v42 = v36.Minutes
				if v42 > 0 then
					local v43 = v42 .. " " .. (v42 == 1 and "Minute" or "Minutes")
					table.insert(v37, v43)
				end
				local v44 = v36.Seconds
				if v44 > 0 then
					local v45 = v44 .. " " .. (v44 == 1 and "Second" or "Seconds")
					table.insert(v37, v45)
				end
				return #v37 == 0 and "0 Seconds" or table.concat(v37, ", ")
			end,
			["ToDigital"] = function(p46)
				local v47 = v_u_60.Breakdown(p46)
				local v48 = {}
				if v47.Days > 0 then
					local v49 = v47.Days
					local v50 = tostring(v49)
					table.insert(v48, v50)
				end
				if v47.Hours > 0 then
					local v51 = string.format
					local v52 = v47.Hours
					table.insert(v48, v51("%02d", v52))
				end
				if v47.Minutes > 0 then
					local v53 = string.format
					local v54 = v47.Minutes
					table.insert(v48, v53("%02d", v54))
				end
				local v55 = string.format
				local v56 = v47.Seconds
				table.insert(v48, v55("%02d", v56))
				return table.concat(v48, ":")
			end,
			["ToTimer"] = function(p57)
				local v58 = v_u_60.Breakdown(p57)
				local v59 = v58.Days * 24 + v58.Hours
				if v59 > 0 then
					return string.format("%d:%02d:%02d", v59, v58.Minutes, v58.Seconds)
				else
					return string.format("%02d:%02d", v58.Minutes, v58.Seconds)
				end
			end
		}
		return v_u_60
	end

	local GameData = {}
	GameData.Products = {
		["BuyDivineEgg"] = {
			["DivineEgg1"] = { ["Name"] = "Divine Egg x1", ["ProductID"] = 3716194441, ["GiftProductID"] = 0, ["Amount"] = 1, ["Grant"] = { ["ItemID"] = "Divine", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 1 } },
			["DivineEgg3"] = { ["Name"] = "Divine Egg x3", ["ProductID"] = 3716194547, ["GiftProductID"] = 0, ["Amount"] = 3, ["Grant"] = { ["ItemID"] = "Divine", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 3 } },
			["DivineEgg7"] = { ["Name"] = "Divine Egg x7", ["ProductID"] = 3716194649, ["GiftProductID"] = 0, ["Amount"] = 7, ["Grant"] = { ["ItemID"] = "Divine", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 7 } },
		},
		["BuyEgg"] = {
			["BuyEggAbyss"] = { ["Name"] = "Egg - Abyss", ["ProductID"] = 3737382027, ["GiftProductID"] = 0, ["EggID"] = "Abyss", ["Grant"] = { ["HandlerKey"] = "Abyss" } },
			["BuyEggAngel"] = { ["Name"] = "Egg - Angel", ["ProductID"] = 3714285091, ["GiftProductID"] = 0, ["EggID"] = "Angel", ["Grant"] = { ["HandlerKey"] = "Angel" } },
			["BuyEggAnimal"] = { ["Name"] = "Egg - Animal", ["ProductID"] = 3714320295, ["GiftProductID"] = 0, ["EggID"] = "Animal", ["Grant"] = { ["HandlerKey"] = "Animal" } },
			["BuyEggArcane"] = { ["Name"] = "Egg - Arcane", ["ProductID"] = 3721926795, ["GiftProductID"] = 0, ["EggID"] = "Arcane", ["Grant"] = { ["HandlerKey"] = "Arcane" } },
			["BuyEggBasic"] = { ["Name"] = "Egg - Basic", ["ProductID"] = 3721926224, ["GiftProductID"] = 0, ["EggID"] = "Basic", ["Grant"] = { ["HandlerKey"] = "Basic" } },
			["BuyEggBeast"] = { ["Name"] = "Egg - Beast", ["ProductID"] = 3724498596, ["GiftProductID"] = 0, ["EggID"] = "Beast", ["Grant"] = { ["HandlerKey"] = "Beast" } },
			["BuyEggBloodMoon"] = { ["Name"] = "Egg - Blood Moon", ["ProductID"] = 3740465950, ["GiftProductID"] = 0, ["EggID"] = "BloodMoon", ["Grant"] = { ["HandlerKey"] = "BloodMoon" } },
			["BuyEggBound"] = { ["Name"] = "Egg - Bound", ["ProductID"] = 3737381997, ["GiftProductID"] = 0, ["EggID"] = "Bound", ["Grant"] = { ["HandlerKey"] = "Bound" } },
			["BuyEggCelestial"] = { ["Name"] = "Egg - Celestial", ["ProductID"] = 3737382038, ["GiftProductID"] = 0, ["EggID"] = "Celestial", ["Grant"] = { ["HandlerKey"] = "Celestial" } },
			["BuyEggCommon"] = { ["Name"] = "Egg - Common", ["ProductID"] = 3714284968, ["GiftProductID"] = 0, ["EggID"] = "Common", ["Grant"] = { ["HandlerKey"] = "Common" } },
			["BuyEggCracked"] = { ["Name"] = "Egg - Cracked", ["ProductID"] = 3714284995, ["GiftProductID"] = 0, ["EggID"] = "Cracked", ["Grant"] = { ["HandlerKey"] = "Cracked" } },
			["BuyEggDragon"] = { ["Name"] = "Egg - Dragon", ["ProductID"] = 3721926699, ["GiftProductID"] = 0, ["EggID"] = "Dragon", ["Grant"] = { ["HandlerKey"] = "Dragon" } },
			["BuyEggDroid"] = { ["Name"] = "Egg - Droid", ["ProductID"] = 3740453324, ["GiftProductID"] = 0, ["EggID"] = "Droid", ["Grant"] = { ["HandlerKey"] = "Droid" } },
			["BuyEggGalaxy"] = { ["Name"] = "Egg - Galaxy", ["ProductID"] = 3731565735, ["GiftProductID"] = 0, ["EggID"] = "Galaxy", ["Grant"] = { ["HandlerKey"] = "Galaxy" } },
			["BuyEggGem"] = { ["Name"] = "Egg - Gem", ["ProductID"] = 3714285024, ["GiftProductID"] = 0, ["EggID"] = "Gem", ["Grant"] = { ["HandlerKey"] = "Gem" } },
			["BuyEggGhost"] = { ["Name"] = "Egg - Ghost", ["ProductID"] = 3732975658, ["GiftProductID"] = 0, ["EggID"] = "Ghost", ["Grant"] = { ["HandlerKey"] = "Ghost" } },
			["BuyEggGlacier"] = { ["Name"] = "Egg - Glacier", ["ProductID"] = 3732975664, ["GiftProductID"] = 0, ["EggID"] = "Glacier", ["Grant"] = { ["HandlerKey"] = "Glacier" } },
			["BuyEggGlitch"] = { ["Name"] = "Egg - Glitch", ["ProductID"] = 3731565728, ["GiftProductID"] = 0, ["EggID"] = "Glitch", ["Grant"] = { ["HandlerKey"] = "Glitch" } },
			["BuyEggGolem"] = { ["Name"] = "Egg - Golem", ["ProductID"] = 3740465931, ["GiftProductID"] = 0, ["EggID"] = "Golem", ["Grant"] = { ["HandlerKey"] = "Golem" } },
			["BuyEggGrassy"] = { ["Name"] = "Egg - Grassy", ["ProductID"] = 3721926434, ["GiftProductID"] = 0, ["EggID"] = "Grassy", ["Grant"] = { ["HandlerKey"] = "Grassy" } },
			["BuyEggHeat"] = { ["Name"] = "Egg - Heat", ["ProductID"] = 3714320264, ["GiftProductID"] = 0, ["EggID"] = "Heat", ["Grant"] = { ["HandlerKey"] = "Heat" } },
			["BuyEggIllusion"] = { ["Name"] = "Egg - Illusion", ["ProductID"] = 3737382021, ["GiftProductID"] = 0, ["EggID"] = "Illusion", ["Grant"] = { ["HandlerKey"] = "Illusion" } },
			["BuyEggLightning"] = { ["Name"] = "Egg - Lightning", ["ProductID"] = 3731565770, ["GiftProductID"] = 0, ["EggID"] = "Lightning", ["Grant"] = { ["HandlerKey"] = "Lightning" } },
			["BuyEggMolten"] = { ["Name"] = "Egg - Molten", ["ProductID"] = 3714285066, ["GiftProductID"] = 0, ["EggID"] = "Molten", ["Grant"] = { ["HandlerKey"] = "Molten" } },
			["BuyEggMystic"] = { ["Name"] = "Egg - Mystic", ["ProductID"] = 3737382017, ["GiftProductID"] = 0, ["EggID"] = "Mystic", ["Grant"] = { ["HandlerKey"] = "Mystic" } },
			["BuyEggNightmare"] = { ["Name"] = "Egg - Nightmare", ["ProductID"] = 3731565781, ["GiftProductID"] = 0, ["EggID"] = "Nightmare", ["Grant"] = { ["HandlerKey"] = "Nightmare" } },
			["BuyEggPlanet"] = { ["Name"] = "Egg - Planet", ["ProductID"] = 3714285044, ["GiftProductID"] = 0, ["EggID"] = "Planet", ["Grant"] = { ["HandlerKey"] = "Planet" } },
			["BuyEggRetro"] = { ["Name"] = "Egg - Retro", ["ProductID"] = 3719158886, ["GiftProductID"] = 0, ["EggID"] = "Retro", ["Grant"] = { ["HandlerKey"] = "Retro" } },
			["BuyEggSakura"] = { ["Name"] = "Egg - Sakura", ["ProductID"] = 3731565750, ["GiftProductID"] = 0, ["EggID"] = "Sakura", ["Grant"] = { ["HandlerKey"] = "Sakura" } },
			["BuyEggSpectral"] = { ["Name"] = "Egg - Spectral", ["ProductID"] = 3724498245, ["GiftProductID"] = 0, ["EggID"] = "Spectral", ["Grant"] = { ["HandlerKey"] = "Spectral" } },
			["BuyEggTidal"] = { ["Name"] = "Egg - Tidal", ["ProductID"] = 3731565724, ["GiftProductID"] = 0, ["EggID"] = "Tidal", ["Grant"] = { ["HandlerKey"] = "Tidal" } },
			["BuyEggVoid"] = { ["Name"] = "Egg - Void", ["ProductID"] = 3721926524, ["GiftProductID"] = 0, ["EggID"] = "Void", ["Grant"] = { ["HandlerKey"] = "Void" } },
			["BuyEggVolcano"] = { ["Name"] = "Egg - Volcano", ["ProductID"] = 3737382009, ["GiftProductID"] = 0, ["EggID"] = "Volcano", ["Grant"] = { ["HandlerKey"] = "Volcano" } },
			["BuyEggWarrior"] = { ["Name"] = "Egg - Warrior", ["ProductID"] = 3714320333, ["GiftProductID"] = 0, ["EggID"] = "Warrior", ["Grant"] = { ["HandlerKey"] = "Warrior" } },
		},
		["BuyEnclosure"] = {
			["Enclosure2"] = { ["Name"] = "Buy Enclosure 2", ["ProductID"] = 3714183754, ["GiftProductID"] = 0, ["UnlockIndex"] = 1 },
			["Enclosure3"] = { ["Name"] = "Buy Enclosure 3", ["ProductID"] = 3714184366, ["GiftProductID"] = 0, ["UnlockIndex"] = 2 },
			["Enclosure4"] = { ["Name"] = "Buy Enclosure 4", ["ProductID"] = 3714184397, ["GiftProductID"] = 0, ["UnlockIndex"] = 3 },
			["Enclosure5"] = { ["Name"] = "Buy Enclosure 5", ["ProductID"] = 3714184417, ["GiftProductID"] = 0, ["UnlockIndex"] = 4 },
			["Enclosure6"] = { ["Name"] = "Buy Enclosure 6", ["ProductID"] = 3714184455, ["GiftProductID"] = 0, ["UnlockIndex"] = 5 },
			["Enclosure7"] = { ["Name"] = "Buy Enclosure 7", ["ProductID"] = 3714184479, ["GiftProductID"] = 0, ["UnlockIndex"] = 6 },
			["Enclosure8"] = { ["Name"] = "Buy Enclosure 8", ["ProductID"] = 3714184497, ["GiftProductID"] = 0, ["UnlockIndex"] = 7 },
		},
		["BuyGammaEgg"] = {
			["GammaEgg1"] = { ["Name"] = "Gamma Egg x1", ["ProductID"] = 3732975671, ["GiftProductID"] = 0, ["Amount"] = 1, ["Grant"] = { ["ItemID"] = "Gamma", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 1 } },
			["GammaEgg3"] = { ["Name"] = "Gamma Egg x3", ["ProductID"] = 3732975674, ["GiftProductID"] = 0, ["Amount"] = 3, ["Grant"] = { ["ItemID"] = "Gamma", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 3 } },
			["GammaEgg7"] = { ["Name"] = "Gamma Egg x7", ["ProductID"] = 3732975678, ["GiftProductID"] = 0, ["Amount"] = 7, ["Grant"] = { ["ItemID"] = "Gamma", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 7 } },
		},
		["BuyHalloweenEgg"] = {
			["HalloweenEgg1"] = { ["Name"] = "Halloween Egg x1", ["ProductID"] = 3724475055, ["GiftProductID"] = 0, ["Amount"] = 1, ["Grant"] = { ["ItemID"] = "Halloween", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 1 } },
			["HalloweenEgg3"] = { ["Name"] = "Halloween Egg x3", ["ProductID"] = 3724475532, ["GiftProductID"] = 0, ["Amount"] = 3, ["Grant"] = { ["ItemID"] = "Halloween", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 3 } },
			["HalloweenEgg7"] = { ["Name"] = "Halloween Egg x7", ["ProductID"] = 3724475632, ["GiftProductID"] = 0, ["Amount"] = 7, ["Grant"] = { ["ItemID"] = "Halloween", ["Type"] = "Egg", ["Mutation"] = "None", ["Amount"] = 7 } },
		},
		["CashBundles"] = {
			["Bundle1"] = { ["Name"] = "Small Cash Bundle", ["ProductID"] = 3723766378, ["GiftProductID"] = 0, ["Seconds"] = 300, ["Minimum"] = 50000 },
			["Bundle2"] = { ["Name"] = "Big Cash Bundle", ["ProductID"] = 3723766581, ["GiftProductID"] = 0, ["Seconds"] = 1200, ["Minimum"] = 500000 },
		},
		["Food"] = {
			["FoodCroissant"] = { ["Name"] = "Croissant", ["ProductID"] = 3723753238, ["GiftProductID"] = 0, ["FoodID"] = "Croissant", ["Amount"] = 1, ["Grant"] = { ["HandlerKey"] = "Croissant" } },
			["FoodPineapple"] = { ["Name"] = "Pineapple", ["ProductID"] = 3723752819, ["GiftProductID"] = 0, ["FoodID"] = "Pineapple", ["Amount"] = 1, ["Grant"] = { ["HandlerKey"] = "Pineapple" } },
			["FoodRedApple"] = { ["Name"] = "Red Apple", ["ProductID"] = 3723752644, ["GiftProductID"] = 0, ["FoodID"] = "RedApple", ["Amount"] = 1, ["Grant"] = { ["HandlerKey"] = "RedApple" } },
			["FoodRestock"] = { ["Name"] = "Food Restock", ["ProductID"] = 3723753306, ["GiftProductID"] = 0 },
			["FoodSandwich"] = { ["Name"] = "Sandwich", ["ProductID"] = 3723753127, ["GiftProductID"] = 0, ["FoodID"] = "Sandwich", ["Amount"] = 1, ["Grant"] = { ["HandlerKey"] = "Sandwich" } },
			["FoodTortilla"] = { ["Name"] = "Tortilla", ["ProductID"] = 3723752980, ["GiftProductID"] = 0, ["FoodID"] = "Tortilla", ["Amount"] = 1, ["Grant"] = { ["HandlerKey"] = "Tortilla" } },
		},
		["Gamepasses"] = {
			["2xHatchSpeed"] = { ["Name"] = "2x Hatch Speed", ["ProductID"] = 2071194766, ["GiftProductID"] = 0, ["IsGamepass"] = true, ["Attribute"] = "Has2xHatchSpeed", ["Grant"] = { ["HandlerKey"] = "Has2xHatchSpeed" } },
			["AutoRoll"] = { ["Name"] = "Auto-Roll", ["ProductID"] = 2006120823, ["GiftProductID"] = 0, ["IsGamepass"] = true, ["Grant"] = { ["HandlerKey"] = "HasAutoRoll" } },
			["CollectAll"] = { ["Name"] = "Collect All [PERMANENT]", ["ProductID"] = 1990160326, ["GiftProductID"] = 0, ["IsGamepass"] = true, ["Grant"] = { ["HandlerKey"] = "HasCollectAll" } },
			["MergeAll"] = { ["Name"] = "Merge All", ["ProductID"] = 2036595890, ["GiftProductID"] = 0, ["IsGamepass"] = true, ["Grant"] = { ["HandlerKey"] = "HasMergeAll" } },
			["MutationLuck"] = { ["Name"] = "Mutation Luck", ["ProductID"] = 2072444275, ["GiftProductID"] = 0, ["IsGamepass"] = true, ["Attribute"] = "HasMutationLuck", ["Grant"] = { ["HandlerKey"] = "HasMutationLuck" } },
		},
		["HatCrate"] = {
			["AccessoryCrate"] = { ["Name"] = "Accessory Crate", ["ProductID"] = 3737365541, ["GiftProductID"] = 0, ["CrateID"] = "AccessoryCrate" },
			["DominusCrate"] = { ["Name"] = "Dominus Crate", ["ProductID"] = 3737365564, ["GiftProductID"] = 0, ["CrateID"] = "DominusCrate" },
			["FederationCrate"] = { ["Name"] = "Federation Crate", ["ProductID"] = 3737365559, ["GiftProductID"] = 0, ["CrateID"] = "FederationCrate" },
			["FedoraCrate"] = { ["Name"] = "Fedora Crate", ["ProductID"] = 3737365535, ["GiftProductID"] = 0, ["CrateID"] = "FedoraCrate" },
			["ValkyrieCrate"] = { ["Name"] = "Valkyrie Crate", ["ProductID"] = 3737365553, ["GiftProductID"] = 0, ["CrateID"] = "ValkyrieCrate" },
		},
		["HatchNow"] = {
			["HatchNowT1"] = { ["Name"] = "Hatch Now (under 1 Minute)", ["ProductID"] = 3714139450, ["GiftProductID"] = 0, ["MaxTime"] = 60 },
			["HatchNowT2"] = { ["Name"] = "Hatch Now (under 5 Minutes)", ["ProductID"] = 3714139472, ["GiftProductID"] = 0, ["MaxTime"] = 300 },
			["HatchNowT3"] = { ["Name"] = "Hatch Now (under 30 Minutes)", ["ProductID"] = 3714139537, ["GiftProductID"] = 0, ["MaxTime"] = 1800 },
			["HatchNowT4"] = { ["Name"] = "Hatch Now (under 2 Hours)", ["ProductID"] = 3714139556, ["GiftProductID"] = 0, ["MaxTime"] = 7200 },
			["HatchNowT5"] = { ["Name"] = "Hatch Now (under 1 Day)", ["ProductID"] = 3714139600, ["GiftProductID"] = 0, ["MaxTime"] = 86400 },
		},
		["LegacySkipTime"] = {
			["SkipTime10"] = { ["Name"] = "Skip Time (10 minutes)", ["ProductID"] = 3714287111, ["GiftProductID"] = 0 },
			["SkipTime5"] = { ["Name"] = "Skip Time (5 minutes)", ["ProductID"] = 3714287084, ["GiftProductID"] = 0 },
		},
		["Limited"] = {
			["LimitedFrostbite"] = { ["Name"] = "Frostbite (Limited)", ["ProductID"] = 3731567501, ["GiftProductID"] = 0, ["Grant"] = { ["HandlerKey"] = "LimitedFrostbite" } },
			["LimitedInfernal"] = { ["Name"] = "Infernal (Limited)", ["ProductID"] = 3728100641, ["GiftProductID"] = 0, ["Grant"] = { ["HandlerKey"] = "LimitedInfernal" } },
			["LimitedShedletsekkar"] = { ["Name"] = "Shedletsekkar (Limited)", ["ProductID"] = 3737631863, ["GiftProductID"] = 0, ["Grant"] = { ["HandlerKey"] = "LimitedShedletsekkar" } },
			["LimitedToxicity"] = { ["Name"] = "Toxicity (Limited)", ["ProductID"] = 3734863059, ["GiftProductID"] = 0, ["Grant"] = { ["HandlerKey"] = "LimitedToxicity" } },
		},
		["Multiplier"] = {
			["Multiplier100"] = { ["Name"] = "100x Money", ["ProductID"] = 3714193712, ["GiftProductID"] = 0, ["Multiplier"] = 100 },
			["Multiplier12"] = { ["Name"] = "12x Money", ["ProductID"] = 3714193422, ["GiftProductID"] = 0, ["Multiplier"] = 12 },
			["Multiplier16"] = { ["Name"] = "16x Money", ["ProductID"] = 3714193582, ["GiftProductID"] = 0, ["Multiplier"] = 16 },
			["Multiplier2"] = { ["Name"] = "2x Money", ["ProductID"] = 3714193301, ["GiftProductID"] = 0, ["Multiplier"] = 2 },
			["Multiplier25"] = { ["Name"] = "25x Money", ["ProductID"] = 3714193612, ["GiftProductID"] = 0, ["Multiplier"] = 25 },
			["Multiplier4"] = { ["Name"] = "4x Money", ["ProductID"] = 3714193380, ["GiftProductID"] = 0, ["Multiplier"] = 4 },
			["Multiplier50"] = { ["Name"] = "50x Money", ["ProductID"] = 3714193642, ["GiftProductID"] = 0, ["Multiplier"] = 50 },
			["Multiplier75"] = { ["Name"] = "75x Money", ["ProductID"] = 3714193665, ["GiftProductID"] = 0, ["Multiplier"] = 75 },
			["Multiplier8"] = { ["Name"] = "8x Money", ["ProductID"] = 3714193399, ["GiftProductID"] = 0, ["Multiplier"] = 8 },
		},
		["SkipUpgrade"] = {
			["SkipUpgradeT1"] = { ["Name"] = "Skip Upgrade", ["ProductID"] = 3714181905, ["GiftProductID"] = 0, ["MaxValue"] = 1000 },
			["SkipUpgradeT2"] = { ["Name"] = "Skip Upgrade", ["ProductID"] = 3714181933, ["GiftProductID"] = 0, ["MaxValue"] = 100000 },
			["SkipUpgradeT3"] = { ["Name"] = "Skip Upgrade", ["ProductID"] = 3714181959, ["GiftProductID"] = 0, ["MaxValue"] = 2500000 },
			["SkipUpgradeT4"] = { ["Name"] = "Skip Upgrade", ["ProductID"] = 3714182012, ["GiftProductID"] = 0, ["MaxValue"] = 50000000 },
			["SkipUpgradeT5"] = { ["Name"] = "Skip Upgrade", ["ProductID"] = 3714182048, ["GiftProductID"] = 0, ["MaxValue"] = 1000000000000000 },
		},
		["_Root"] = {
			["FinishFusion"] = { ["Name"] = "Finish Fusion", ["ProductID"] = 3731562681, ["GiftProductID"] = 0 },
			["HatchAll"] = { ["Name"] = "Hatch All", ["ProductID"] = 3714288415, ["GiftProductID"] = 0 },
			["SkipPlaytimeWait"] = { ["Name"] = "Skip Playtime Wait", ["ProductID"] = 3714212088, ["GiftProductID"] = 0 },
			["SkipWeatherWait"] = { ["Name"] = "Skip Weather Wait", ["ProductID"] = 3719460570, ["GiftProductID"] = 0 },
		},
	}

	GameData.Info = {
		Eggs = requireInfo("EggInfo"),
		Enclosures = requireInfo("EnclosureInfo"),
		Food = requireInfo("FoodInfo"),
		Fusion = requireInfo("FusionInfo"),
		Hats = requireInfo("HatInfo"),
		Leaderboard = requireInfo("LeaderboardInfo"),
		Limited = requireInfo("LimitedInfo"),
		Mutations = requireInfo("MutationInfo"),
		Plaza = requireInfo("PlazaInfo"),
		Ratings = requireInfo("RatingInfo"),
		Rewards = requireInfo("RewardInfo"),
		Rolls = requireInfo("RollInfo"),
		Sizes = requireInfo("SizeInfo"),
		SkyEvents = requireInfo("SkyEventInfo"),
		Stasis = requireInfo("StasisInfo"),
		Themes = requireInfo("ThemeInfo"),
		Upgrades = requireInfo("UpgradeInfo"),
		Visitors = requireInfo("VisitorInfo"),
		Weather = requireInfo("WeatherInfo"),
		Zombies = requireInfo("ZombieInfo"),
	}

	GameData.Utils = {
		NumberFormat = requireInfo("Utils_numberFormat"),
		TimeFormat = requireInfo("Utils_TimeFormat"),
		Roll = requireInfo("Utils_roll"),
	}

	GameData.Network = {
		TransportPath = "ReplicatedStorage.Packets.Packet.RemoteEvent",
		ResponseTimeout = 10,
		MaxPendingResponses = 128,
		DataServicePath = "ReplicatedStorage.Packages.DataServiceTyped.Networker._remotes.DataService",
	}

	GameData.DataTemplate = {
		Coins = 300,
		Networth = 300,
		Multiplier = 1,
		Inventory = {},
		Incubators = {},
		Enclosures = {},
		Upgrades = {},
		Index = {},
		Favourites = {},
		TimePlayed = 0,
		Tutorial = 1,
		EggProgress = -1,
		EggTierCount = 0,
		PlaytimeSave = { Seconds = 0, SavedAt = 0, Travel = false, Claimed = {} },
		ZooRating = { Count = 0, Total = 0 },
		GivenRatings = {},
		Stasis = {},
		LabTubes = {},
		LabFusion = {},
		FoodShop = { Window = 0, Rerolls = 0, Bought = {} },
		AutoRollEggs = {},
		OwnedPasses = {},
		PendingGiftSends = {},
		Settings = { ToggleMusic = true, ToggleSFX = true, FancyEffects = true, AcceptGifts = true, LockPlot = false },
	}

	GameData.Attributes = {
		Player = { "Carrying", "MergeMode", "HasMergeAll", "HasAutoRoll", "HasCollectAll", "HasMutationLuck", "Has2xHatchSpeed", "AutoRolling" },
		Workspace = { "EggRainEnd", "NextWeather", "Weather", "WeatherEnd" },
		Tycoon = { "Owner" },
		InventoryItem = { "StackKey", "Amount", "Level", "Size" },
		EnclosurePrompt = { "EnclosurePurchase" },
		ReplicatedStorage = { "DisableGamepasses", "StartingCash", "UseMock", "DontSave", "UnlockAll" },
	}

	GameData.Tags = {
		Inventory = { "Egg", "Zombie", "Food", "Hat" },
		Gui = { "BounceButton", "Float", "Gamepass", "Ignore", "Menu", "Prismatic" },
		Effects = { "RainbowMutation", "RainbowNeon", "VfxLod", "WeeklyUpdateCountdown" },
	}

	GameData.Paths = {
		Tycoons = { "Workspace", "Tycoons" },
		TycoonOwnerAttribute = "Owner",
		UpgradeMonitors = { "UpgradeMonitors" },
		TubesLargeMonitor = { "TubesPlatform", "LargeMonitor" },
		LabMonitor = { "Lab", "Monitor" },
		MergeToggle = { "Build", "MergeToggle", "MonitorUI" },
		EnclosureSlots = { "EnclosureSlots" },
		Enclosures = { "Enclosures" },
	}

	GameData.Constants = {
		MergeModes = { "Single", "Inventory", "All" },
		FakeEggTemplates = { "Common", "Basic", "Animal", "Rocket", "Planet" },
		MergeButtonCooldown = 0.3,
		StatusAttributeNames = { "Carrying", "AutoRolling" },
	}

	GameData.Priority = { "EquipBest", "MergeMode", "PlaceZombie", "Enclosure", "Upgrade" }

	GameData.Formulas = {
		UnlockedEnclosureCount = function(enclosureState, startingUnlocks)
			local count = 0
			for key in pairs(startingUnlocks or {}) do
				if not (enclosureState or {})[key] then
					count = count + 1
				end
			end
			for _, entry in pairs(enclosureState or {}) do
				if type(entry) == "table" and entry.Unlocked then
					count = count + 1
				end
			end
			return count
		end,
		NextEnclosurePrice = function(prices, getPrice, unlockedCount)
			if #prices < unlockedCount then
				return nil
			end
			return getPrice(unlockedCount)
		end,
		UpgradePrice = function(upgradeInfo, name, level)
			return upgradeInfo.GetPrice(name, level)
		end,
	}

	GameData.Inferred = {
		PlaceZombieNeedsEnclosureZone = true,
		EnclosurePurchaseViaPrompt = true,
	}

	local state = {
		equipInterval = 30,
		mergeMode = "Single",
		placeDelay = 0.2,
		upgradeTarget = "All",
		upgradeDelay = 2,
		progressDelay = 1.5,
		collectDelay = 1,
		collectOn = false,
		collectSweeps = 0,
		collectTouched = 0,
		collectRecent = {},
		lastPlace = "none",
		rollEgg = "",
	}

	local RemoteSchema = {
		Transport = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent", parts = { "Packets", "Packet", "RemoteEvent" }, kind = "RemoteEvent", direction = "Client>Server", params = { { name = "buffer", type = "buffer", values = "Packet id byte then serialized arguments" }, { name = "instances", type = "table", values = "Present only when a packet carries Instance arguments" } }, response = {}, minInterval = 0.1, status = "partially verified" },
		Tutorial = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#Tutorial", kind = "Packet", direction = "Client>Server", params = { { name = "step", type = "NumberS8" } }, response = {  }, minInterval = 0.1, status = "verified" },
		Notification = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#Notification", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "Color3" }, { name = "arg3", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		RainbowNotification = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RainbowNotification", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		Error = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#Error", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		Announcement = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#Announcement", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		Fireworks = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#Fireworks", kind = "Packet", direction = "Server>Client", params = {  }, response = {  }, minInterval = 0.1, status = "verified" },
		RequestGift = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestGift", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "NumberF64" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		GiftReceived = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#GiftReceived", kind = "Packet", direction = "Unresolved (no handler in files)", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" } }, response = {  }, minInterval = 0.1, status = "found in files, not in spy log" },
		ChangeSetting = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#ChangeSetting", kind = "Packet", direction = "Unresolved (no handler in files)", params = { { name = "arg1", type = "String" } }, response = {  }, minInterval = 0.1, status = "found in files, not in spy log" },
		ClientSound = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#ClientSound", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		ClientSourceSound = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#ClientSourceSound", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "Vector3S16" } }, response = {  }, minInterval = 0.1, status = "verified" },
		Tween = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#Tween", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Instance" }, { name = "arg2", type = "Any" }, { name = "arg3", type = "Any" } }, response = {  }, minInterval = 0.1, status = "verified" },
		ClientAnimation = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#ClientAnimation", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		RollSequence = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RollSequence", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Any" }, { name = "arg2", type = "Boolean8" } }, response = {  }, minInterval = 0.1, status = "verified" },
		IncubatorHatch = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#IncubatorHatch", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" }, { name = "arg3", type = "String" }, { name = "arg4", type = "String" }, { name = "arg5", type = "NumberF32" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EggPurchased = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EggPurchased", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EquipItem = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EquipItem", kind = "Packet", direction = "Client>Server", params = { { name = "tool", type = "Instance" } }, response = {  }, minInterval = 0.1, status = "verified" },
		ForceEquip = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#ForceEquip", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Instance" } }, response = {  }, minInterval = 0.1, status = "verified" },
		RequestPlaceZombie = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestPlaceZombie", kind = "Packet", direction = "Client>Server", params = {  }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestPickupZombie = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestPickupZombie", kind = "Packet", direction = "Client>Server", params = { { name = "enclosure", type = "String" }, { name = "index", type = "NumberU8" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestSellZombie = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestSellZombie", kind = "Packet", direction = "Client>Server (no handler in files)", params = {  }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		RequestSellAll = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestSellAll", kind = "Packet", direction = "Client>Server (no handler in files)", params = {  }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		RequestFavourite = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestFavourite", kind = "Packet", direction = "Client>Server", params = { { name = "stackKey", type = "String", values = "Tool attribute StackKey" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestLabStart = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestLabStart", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "String" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		LabOpen = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#LabOpen", kind = "Packet", direction = "Server>Client", params = {  }, response = {  }, minInterval = 0.1, status = "verified" },
		RequestSellEggs = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestSellEggs", kind = "Packet", direction = "Client>Server (no handler in files)", params = {  }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		EggRainClaimed = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EggRainClaimed", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "NumberF64" } }, response = {  }, minInterval = 0.1, status = "verified" },
		MeteorFall = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#MeteorFall", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Vector3F32" }, { name = "arg2", type = "Vector3F32" }, { name = "arg3", type = "NumberF64" } }, response = {  }, minInterval = 0.1, status = "verified" },
		RequestAutoRoll = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestAutoRoll", kind = "Packet", direction = "Client>Server", params = { { name = "enabled", type = "Boolean8" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestAutoRollEgg = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestAutoRollEgg", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "String" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		RequestFuse = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestFuse", kind = "Packet", direction = "Client>Server", params = {  }, response = { "Boolean8", "String", "String", "String", "String", "String", "NumberU8", "NumberF64", "NumberF32" }, minInterval = 0.1, status = "verified" },
		RequestMergeMode = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestMergeMode", kind = "Packet", direction = "Client>Server", params = { { name = "mergeMode", type = "String", values = "Single, Inventory, All" } }, response = { "Boolean8", "String" }, minInterval = 0.3, status = "verified" },
		RequestEquipBest = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestEquipBest", kind = "Packet", direction = "Client>Server", params = {  }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestGiftItem = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestGiftItem", kind = "Packet", direction = "Client>Server", params = { { name = "tool", type = "Instance" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestPlaytime = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestPlaytime", kind = "Packet", direction = "Client>Server (no handler in files)", params = {  }, response = { "NumberF32", "Any" }, minInterval = 0.1, status = "partially verified" },
		PlaytimeSync = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#PlaytimeSync", kind = "Packet", direction = "Unresolved (no handler in files)", params = { { name = "arg1", type = "NumberF32" } }, response = {  }, minInterval = 0.1, status = "found in files, not in spy log" },
		PlaytimeClaimed = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#PlaytimeClaimed", kind = "Packet", direction = "Unresolved (no handler in files)", params = { { name = "arg1", type = "Any" } }, response = {  }, minInterval = 0.1, status = "found in files, not in spy log" },
		RequestPlaytimeReward = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestPlaytimeReward", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "NumberU8" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		RequestBuyFood = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestBuyFood", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "String" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		RequestOpenCrate = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestOpenCrate", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "String" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		RequestHatZombie = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestHatZombie", kind = "Packet", direction = "Client>Server", params = { { name = "enclosure", type = "String" }, { name = "index", type = "NumberU8" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		CrateOpened = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#CrateOpened", kind = "Packet", direction = "Unresolved (no handler in files)", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" } }, response = {  }, minInterval = 0.1, status = "found in files, not in spy log" },
		RequestFeedZombie = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestFeedZombie", kind = "Packet", direction = "Client>Server", params = { { name = "enclosure", type = "String" }, { name = "index", type = "NumberU8" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestRateZoo = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestRateZoo", kind = "Packet", direction = "Client>Server", params = { { name = "zooOwner", type = "Instance" }, { name = "stars", type = "NumberU8" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestUpgrade = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestUpgrade", kind = "Packet", direction = "Client>Server", params = { { name = "upgradeName", type = "String", values = "UpgradeInfo.Content keys" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "verified" },
		RequestSetTheme = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#RequestSetTheme", kind = "Packet", direction = "Client>Server (no handler in files)", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" } }, response = { "Boolean8", "String" }, minInterval = 0.1, status = "partially verified" },
		EnclosurePurchased = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosurePurchased", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Boolean8" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureSync = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureSync", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Instance" }, { name = "arg2", type = "Any" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureSyncRequest = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureSyncRequest", kind = "Packet", direction = "Client>Server", params = {  }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureThemeChanged = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureThemeChanged", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureClear = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureClear", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Instance" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureZombieAdded = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureZombieAdded", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "Any" }, { name = "arg3", type = "Vector3F32" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureZombieFed = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureZombieFed", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "NumberU8" }, { name = "arg3", type = "NumberF32" }, { name = "arg4", type = "String" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureZombieRemoved = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureZombieRemoved", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "NumberU8" } }, response = {  }, minInterval = 0.1, status = "verified" },
		EnclosureZombieHat = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#EnclosureZombieHat", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "String" }, { name = "arg2", type = "NumberU8" }, { name = "arg3", type = "Any" } }, response = {  }, minInterval = 0.1, status = "verified" },
		VisitorSync = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#VisitorSync", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Instance" }, { name = "arg2", type = "Any" } }, response = {  }, minInterval = 0.1, status = "verified" },
		VisitorSyncRequest = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#VisitorSyncRequest", kind = "Packet", direction = "Client>Server", params = {  }, response = {  }, minInterval = 0.1, status = "verified" },
		VisitorAdded = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#VisitorAdded", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "Any" } }, response = {  }, minInterval = 0.1, status = "verified" },
		VisitorTipped = { path = "ReplicatedStorage.Packets.Packet.RemoteEvent#VisitorTipped", kind = "Packet", direction = "Server>Client", params = { { name = "arg1", type = "NumberU16" }, { name = "arg2", type = "NumberF64" }, { name = "arg3", type = "NumberU8" } }, response = {  }, minInterval = 0.1, status = "verified" },
	}
	local resolvedRemotes = {}

	local function resolve(root, ...)
		local current = root
		for _, childName in ipairs({ ... }) do
			if not current then
				return nil
			end
			current = current:FindFirstChild(childName)
		end
		return current
	end

	local function getCharacter()
		local character = player.Character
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

	local function fire(remote, ...)
		if remote == nil then
			return false, nil, nil
		end
		local arguments = table.pack(...)
		local results = table.pack(pcall(function()
			if typeof(remote) == "Instance" then
				if remote:IsA("RemoteFunction") then
					return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
				elseif remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
					remote:FireServer(table.unpack(arguments, 1, arguments.n))
					return true
				end
				return nil
			end
			if type(remote) == "table" and type(remote.Fire) == "function" then
				return remote:Fire(table.unpack(arguments, 1, arguments.n))
			end
			return nil
		end))
		return results[1], results[2], results[3]
	end

	local function readData(name)
		if not dataClient then
			return nil
		end
		local ok, value = pcall(function()
			return dataClient[name]()
		end)
		if ok then
			return value
		end
		return nil
	end

	local function notify(title, content, duration)
		pcall(function()
			Gui:Notify({ Title = title, Content = content, Duration = duration or 3 })
		end)
	end

	local function notifyOnce(key, title, content)
		if notifiedKeys[key] then
			return
		end
		notifiedKeys[key] = true
		notify(title, content, 4)
	end

	local function notifyUnverified()
		notify("Unverified", "Unverified: needs more data", 3)
	end

	local function fireSchema(name, ...)
		local schema = RemoteSchema[name]
		if not schema then
			return false, "Unknown remote"
		end
		if schema.status == "unverified" then
			return false, "Unverified"
		end
		local remote = resolvedRemotes[name]
		if not remote then
			notifyOnce("missing_" .. name, "Missing Remote", name .. " was not found")
			return false, "Missing"
		end
		local now = os.clock()
		if lastFire[name] and now - lastFire[name] < schema.minInterval then
			return false, "Cooldown"
		end
		lastFire[name] = now
		local ok, success, message = fire(remote, ...)
		if #schema.response == 0 then
			return ok, nil
		end
		return ok and success == true, message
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
				local interval = 1
				local ok, value = pcall(intervalFn)
				if ok and type(value) == "number" then
					interval = value
				end
				task.wait(math.max(interval, 0.05) + math.random() * 0.05)
			end
		end)
	end

	local function clampInterval(remoteName, value)
		local schema = RemoteSchema[remoteName]
		local minimum = schema and schema.minInterval or 0.1
		return math.max(value, minimum)
	end

	local function withLock(name, fn)
		if actionLocks[name] then
			return false
		end
		actionLocks[name] = true
		local ok = pcall(fn)
		actionLocks[name] = nil
		return ok
	end

	local function registerToggle(toggleObject)
		table.insert(automationToggles, toggleObject)
		return toggleObject
	end

	local function disconnectList(list)
		for _, connection in ipairs(list) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(list)
	end

	local function resolveRemotes()
		pcall(function()
			dataClient = require(ReplicatedStorage:WaitForChild("Data", 10)).Client
		end)
		pcall(function()
			packets = require(ReplicatedStorage:WaitForChild("Packets", 10))
		end)
		for name, schema in pairs(RemoteSchema) do
			if schema.kind == "Packet" then
				if type(packets) == "table" and packets[name] ~= nil then
					resolvedRemotes[name] = packets[name]
				end
			else
				local found = resolve(ReplicatedStorage, table.unpack(schema.parts))
				if found then
					resolvedRemotes[name] = found
				end
			end
		end
	end

	local function formatNumber(value)
		if value ~= value then
			return "NaN"
		end
		if value == math.huge or value == -math.huge then
			return tostring(value)
		end
		local negative = value < 0
		local absolute = math.abs(value)
		local whole = math.floor(absolute)
		local fraction = absolute - whole
		local digits = string.format("%.0f", whole)
		local reversed = string.reverse(digits)
		reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
		reversed = string.reverse(reversed)
		if string.sub(reversed, 1, 1) == "," then
			reversed = string.sub(reversed, 2)
		end
		local fractionText = string.format("%.2f", fraction)
		if string.sub(fractionText, 1, 1) == "0" and fractionText ~= "0.00" then
			reversed = reversed .. string.sub(fractionText, 2)
		end
		if negative then
			reversed = "-" .. reversed
		end
		return reversed
	end

	local function formatValue(value)
		local valueType = type(value)
		if valueType == "number" then
			return formatNumber(value)
		elseif valueType == "string" then
			return value
		elseif valueType == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local function markDirty()
		statsDirty = true
	end

	local function bindStat(child)
		if child:IsA("ValueBase") then
			table.insert(statConnections, child.Changed:Connect(markDirty))
		end
	end

	local function bindLeaderstats(folder)
		if folder == leaderstatsFolder then
			return
		end
		disconnectList(statConnections)
		leaderstatsFolder = folder
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				bindStat(child)
			end
			table.insert(statConnections, folder.ChildAdded:Connect(function(child)
				bindStat(child)
				markDirty()
			end))
			table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
		end
		markDirty()
	end

	local function buildLines(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.name .. ": " .. entry.text)
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function refreshStatistics()
		if not statsDirty then
			return
		end
		statsDirty = false
		local statEntries = {}
		if leaderstatsFolder and leaderstatsFolder.Parent then
			for _, child in ipairs(leaderstatsFolder:GetChildren()) do
				local value = child
				if child:IsA("ValueBase") then
					value = child.Value
				end
				table.insert(statEntries, { name = child.Name, text = formatValue(value) })
			end
		end
		local attributeEntries = {}
		for attributeName, attributeValue in pairs(player:GetAttributes()) do
			table.insert(attributeEntries, { name = attributeName, text = formatValue(attributeValue) })
		end
		if leaderstatsParagraph then
			leaderstatsParagraph:SetContent(buildLines(statEntries))
		end
		if attributesParagraph then
			attributesParagraph:SetContent(buildLines(attributeEntries))
		end
	end

	local function getSignText(model)
		local signUi = model:FindFirstChild("SignUI", true)
		local label = signUi and signUi:FindFirstChild("PlayerName", true)
		if label and (label:IsA("TextLabel") or label:IsA("TextBox")) then
			return label.Text
		end
		return "none"
	end

	local function ownsModel(model)
		if model:GetAttribute("Owner") == player.Name then
			return true
		end
		local signUi = model:FindFirstChild("SignUI", true)
		local label = signUi and signUi:FindFirstChild("PlayerName", true)
		if label and (label:IsA("TextLabel") or label:IsA("TextBox")) then
			local text = label.Text
			for _, ownerName in ipairs({ player.Name, player.DisplayName }) do
				local rest = string.sub(text, #ownerName + 1)
				if string.sub(text, 1, #ownerName) == ownerName and (string.find(rest, "^'s Zoo") or string.find(rest, "^\226\128\153s Zoo")) then
					return true
				end
			end
		end
		return false
	end

	local function getTycoonModel()
		if ownedModel and ownedModel.Parent and ownsModel(ownedModel) then
			return ownedModel
		end
		ownedModel = nil
		local tycoons = workspace:FindFirstChild("Tycoons")
		if not tycoons then
			return nil
		end
		for _, model in ipairs(tycoons:GetChildren()) do
			if ownsModel(model) then
				ownedModel = model
				return model
			end
		end
		return nil
	end

	local function findTool(tag, skipFavourites)
		local favourites = {}
		if skipFavourites then
			favourites = readData("Favourites") or {}
		end
		local function matches(tool)
			if not tool:IsA("Tool") or not CollectionService:HasTag(tool, tag) then
				return false
			end
			local stackKey = tool:GetAttribute("StackKey")
			return not (stackKey ~= nil and favourites[stackKey] == true)
		end
		local character = player.Character
		if character then
			for _, child in ipairs(character:GetChildren()) do
				if matches(child) then
					return child, true
				end
			end
		end
		local backpack = player:FindFirstChildOfClass("Backpack")
		if backpack then
			for _, child in ipairs(backpack:GetChildren()) do
				if matches(child) then
					return child, false
				end
			end
		end
		return nil, false
	end

	local function placeZombieStep()
		withLock("PlaceZombie", function()
			local _, humanoid = getCharacter()
			if not humanoid then
				return
			end
			local tool, equipped = findTool("Zombie", true)
			if not tool then
				return
			end
			if not equipped then
				humanoid:EquipTool(tool)
				fireSchema("EquipItem", tool)
				task.wait(0.25)
			end
			local placed, message = fireSchema("RequestPlaceZombie")
			if placed then
				state.lastPlace = "Placed"
			elseif message ~= "Cooldown" then
				state.lastPlace = tostring(message or "Failed")
			end
		end)
	end

	local function equipBestStep()
		fireSchema("RequestEquipBest")
	end

	local function collectCashStep()
		local model = getTycoonModel()
		local _, _, rootPart = getCharacter()
		if not model or not rootPart or typeof(firetouchinterest) ~= "function" then
			return
		end
		local cashButtons = model:FindFirstChild("CashButtons") or model:FindFirstChild("CashButton")
		if not cashButtons then
			return
		end
		local touchedNow = {}
		for _, group in ipairs(cashButtons:GetChildren()) do
			for _, slot in ipairs(group:GetChildren()) do
				local button = slot:FindFirstChild("Button")
				if button and slot:GetAttribute("Assigned") ~= false and button:FindFirstChildOfClass("TouchTransmitter") then
					firetouchinterest(rootPart, button, 0)
					firetouchinterest(rootPart, button, 1)
					table.insert(touchedNow, group.Name .. "." .. slot.Name)
				end
			end
		end
		state.collectSweeps = state.collectSweeps + 1
		state.collectTouched = state.collectTouched + #touchedNow
		state.collectRecent = touchedNow
		if #touchedNow > 0 then
			print("[AutoCollect] Zoo: " .. getSignText(model) .. " | Pressed: " .. table.concat(touchedNow, ", "))
		end
	end

	local function mergeModeStep()
		local desired = state.mergeMode
		local current = player:GetAttribute("MergeMode") or "Single"
		if current == desired then
			return
		end
		if desired == "All" and not player:GetAttribute("HasMergeAll") then
			notifyOnce("mergeall", "Merge Mode", "Merge All requires the gamepass")
			return
		end
		fireSchema("RequestMergeMode", desired)
	end

	local function nextUpgrade(targetName)
		local upgrades = readData("Upgrades") or {}
		local info = GameData.Info.Upgrades
		local bestName, bestPrice, bestLevel = nil, nil, nil
		for name in pairs(info.Content or {}) do
			if targetName == "All" or targetName == name then
				if info.IsAvailable(name, upgrades) then
					local level = upgrades[name] or 0
					local price = GameData.Formulas.UpgradePrice(info, name, level)
					if price and (not bestPrice or price < bestPrice) then
						bestName, bestPrice, bestLevel = name, price, level
					end
				end
			end
		end
		return bestName, bestPrice, bestLevel
	end

	local function upgradeStep(targetName)
		if purchaseBusy then
			return false
		end
		local name, price = nextUpgrade(targetName)
		local coins = readData("Coins") or 0
		if not name or coins < price then
			return false
		end
		purchaseBusy = true
		local ok = fireSchema("RequestUpgrade", name)
		purchaseBusy = false
		return ok
	end

	local function findEnclosurePrompt()
		local model = getTycoonModel()
		if not model then
			return nil
		end
		for _, descendant in ipairs(model:GetDescendants()) do
			if descendant:IsA("ProximityPrompt") and descendant:GetAttribute("EnclosurePurchase") and descendant.Enabled then
				return descendant
			end
		end
		return nil
	end

	local function promptPosition(prompt)
		local parent = prompt.Parent
		if parent and parent:IsA("Attachment") then
			return parent.WorldPosition
		elseif parent and parent:IsA("BasePart") then
			return parent.Position
		end
		return nil
	end

	local function enclosureStatus()
		local info = GameData.Info.Enclosures
		local count = GameData.Formulas.UnlockedEnclosureCount(readData("Enclosures"), info.StartingUnlocks)
		local price = GameData.Formulas.NextEnclosurePrice(info.Prices, info.GetPrice, count)
		return count, price
	end

	local function buyEnclosureStep()
		if purchaseBusy or typeof(fireproximityprompt) ~= "function" then
			return false
		end
		if (tonumber(readData("Tutorial")) or -1) > 0 then
			return false
		end
		local _, price = enclosureStatus()
		local coins = readData("Coins") or 0
		if not price or coins < price then
			return false
		end
		local prompt = findEnclosurePrompt()
		if not prompt then
			return false
		end
		local position = promptPosition(prompt)
		local _, _, rootPart = getCharacter()
		if not position or not rootPart then
			return false
		end
		purchaseBusy = true
		local originalCFrame = rootPart.CFrame
		pcall(function()
			rootPart.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
			task.wait(0.3)
			fireproximityprompt(prompt)
			task.wait(0.4)
		end)
		local _, _, currentRoot = getCharacter()
		if currentRoot then
			currentRoot.CFrame = originalCFrame
		end
		purchaseBusy = false
		return true
	end

	local function autoRollStep()
		if not player:GetAttribute("HasAutoRoll") then
			notifyOnce("autoroll", "Auto Roll", "Auto Roll requires the gamepass")
			return
		end
		if not player:GetAttribute("AutoRolling") then
			fireSchema("RequestAutoRoll", true)
		end
	end

	local function progressStep()
		for _, stage in ipairs(GameData.Priority) do
			if stage == "EquipBest" then
				if os.clock() - lastEquipBest >= state.equipInterval then
					lastEquipBest = os.clock()
					equipBestStep()
				end
			elseif stage == "MergeMode" then
				mergeModeStep()
			elseif stage == "PlaceZombie" then
				placeZombieStep()
			elseif stage == "Enclosure" then
				if buyEnclosureStep() then
					return
				end
			elseif stage == "Upgrade" then
				upgradeStep("All")
			end
		end
	end

	local function nextGoalText()
		local coins = readData("Coins")
		if type(coins) ~= "number" then
			return "No data"
		end
		local lines = { "Coins: " .. formatNumber(coins) }
		local upgradeInfo = GameData.Info.Upgrades
		local name, price, level = nextUpgrade("All")
		if name then
			local label = upgradeInfo.Content[name].Name or name
			table.insert(lines, string.format("Next Upgrade: %s (Lv %d)", label, level))
			table.insert(lines, string.format("Cost: %s | Remaining: %s", formatNumber(price), formatNumber(math.max(price - coins, 0))))
		else
			table.insert(lines, "Next Upgrade: none available")
		end
		local count, enclosurePrice = enclosureStatus()
		if enclosurePrice then
			table.insert(lines, string.format("Next Enclosure: %d", count + 1))
			table.insert(lines, string.format("Cost: %s | Remaining: %s", formatNumber(enclosurePrice), formatNumber(math.max(enclosurePrice - coins, 0))))
		else
			table.insert(lines, "Next Enclosure: all unlocked")
		end
		return table.concat(lines, "\n")
	end

	local function farmLogText()
		local model = getTycoonModel()
		local lines = { "User: " .. player.Name }
		if model then
			local tycoons = workspace:FindFirstChild("Tycoons")
			local index = tycoons and table.find(tycoons:GetChildren(), model) or 0
			table.insert(lines, "Zoo Sign: " .. getSignText(model))
			table.insert(lines, "Plot: Tycoons child #" .. tostring(index))
		else
			table.insert(lines, "Zoo Sign: plot not found")
		end
		table.insert(lines, "Collect: " .. (state.collectOn and "ON" or "OFF"))
		table.insert(lines, string.format("Sweeps: %d | Touched: %d", state.collectSweeps, state.collectTouched))
		local recent = "none"
		if #state.collectRecent > 0 then
			recent = table.concat(state.collectRecent, ", ")
		end
		table.insert(lines, "Pressed Now: " .. recent)
		table.insert(lines, "Last Place: " .. state.lastPlace)
		return table.concat(lines, "\n")
	end

	local function startUiLoops()
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, refreshStatistics)
		setLoop("FarmLogRefresh", true, function()
			return 0.5
		end, function()
			if farmLogParagraph then
				farmLogParagraph:SetContent(farmLogText())
			end
		end)
		setLoop("NextGoalRefresh", true, function()
			return 1
		end, function()
			if nextGoalParagraph then
				nextGoalParagraph:SetContent(nextGoalText())
			end
		end)
	end

	local function stopAll()
		for _, toggleObject in ipairs(automationToggles) do
			pcall(function()
				toggleObject.Set(false)
			end)
		end
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		startUiLoops()
	end

	resolveRemotes()
	do
		local total, found, missing = 0, 0, {}
		for name in pairs(RemoteSchema) do
			total = total + 1
			if resolvedRemotes[name] then
				found = found + 1
			elseif #missing < 3 then
				table.insert(missing, name)
			end
		end
		local content = string.format("Remotes found: %d/%d. Missing: %d", found, total, total - found)
		if #missing > 0 then
			content = content .. " (" .. table.concat(missing, ", ") .. ")"
		end
		if #loadFailures > 0 then
			content = content .. ". GameData modules failed: " .. #loadFailures
		end
		notify("Health Check", content, 5)
	end

	local tabs = {}

	tabs.Statistics = Window:CreateTab("Statistics", 10723434711)
	tabs.Statistics:CreateSection({ Name = "Live Data", Description = "Read-only player information" })
	leaderstatsParagraph = select(4, tabs.Statistics:CreateParagraph({ Title = "Leaderstats", Content = "No data" }))
	attributesParagraph = select(4, tabs.Statistics:CreateParagraph({ Title = "Player Attributes", Content = "No data" }))
	bindLeaderstats(player:WaitForChild("leaderstats", 5))
	table.insert(connections, player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))
	table.insert(connections, player.ChildRemoved:Connect(function(child)
		if child == leaderstatsFolder then
			bindLeaderstats(nil)
		end
	end))
	table.insert(connections, player.AttributeChanged:Connect(markDirty))

	local upgradeOptions = { "All" }
	do
		local names = {}
		for name in pairs(GameData.Info.Upgrades.Content or {}) do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in ipairs(names) do
			table.insert(upgradeOptions, name)
		end
	end

	local eggOptions = {}
	for name in pairs(GameData.Info.Eggs.Content or {}) do
		table.insert(eggOptions, name)
	end
	table.sort(eggOptions)
	if #eggOptions == 0 then
		eggOptions = { "None" }
	end

	tabs.AutoFarm = Window:CreateTab("Auto Farm", 4483362458)
	tabs.AutoFarm:CreateSection({ Name = "Inventory", Description = "Equip and merge handling" })
	tabs.AutoFarm:CreateSlider({
		Name = "Equip Best Interval",
		Description = "Seconds between Equip Best requests",
		Range = { 5, 120 },
		Increment = 1,
		CurrentValue = 30,
		Suffix = "s",
		Flag = "ZZ_EquipInterval",
		Callback = function(value)
			state.equipInterval = value
		end,
	})
	registerToggle(tabs.AutoFarm:CreateToggle({
		Name = "Auto Equip Best",
		Description = "Fires RequestEquipBest on an interval",
		Flag = "ZZ_AutoEquipBest",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoEquipBest", value, function()
				return clampInterval("RequestEquipBest", state.equipInterval)
			end, equipBestStep)
		end,
	}))
	tabs.AutoFarm:CreateDropdown({
		Name = "Merge Mode",
		Description = "Mode kept by Keep Merge Mode (All needs the gamepass)",
		Options = GameData.Constants.MergeModes,
		CurrentOption = "Single",
		Flag = "ZZ_MergeMode",
		Callback = function(option)
			state.mergeMode = option
		end,
	})
	registerToggle(tabs.AutoFarm:CreateToggle({
		Name = "Keep Merge Mode",
		Description = "Sets the selected merge mode through RequestMergeMode",
		Flag = "ZZ_KeepMergeMode",
		CurrentValue = false,
		Callback = function(value)
			setLoop("KeepMergeMode", value, function()
				return clampInterval("RequestMergeMode", 2)
			end, mergeModeStep)
		end,
	}))
	tabs.AutoFarm:CreateSection({ Name = "Zombies", Description = "Placement handling" })
	tabs.AutoFarm:CreateSlider({
		Name = "Place Delay",
		Description = "Seconds between placement attempts",
		Range = { 0.1, 10 },
		Increment = 0.1,
		CurrentValue = 0.2,
		Suffix = "s",
		Flag = "ZZ_PlaceDelay",
		Callback = function(value)
			state.placeDelay = value
		end,
	})
	registerToggle(tabs.AutoFarm:CreateToggle({
		Name = "Auto Place Zombie",
		Description = "Equips a non-favourite zombie only when none is held, then places repeatedly. Stand inside an enclosure zone",
		Flag = "ZZ_AutoPlace",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoPlace", value, function()
				return clampInterval("RequestPlaceZombie", state.placeDelay)
			end, placeZombieStep)
		end,
	}))

	tabs.AutoFarm:CreateSection({ Name = "Cash", Description = "Collects from your own plot only" })
	tabs.AutoFarm:CreateSlider({
		Name = "Collect Delay",
		Description = "Seconds between cash button sweeps",
		Range = { 0.2, 10 },
		Increment = 0.1,
		CurrentValue = 1,
		Suffix = "s",
		Flag = "ZZ_CollectDelay",
		Callback = function(value)
			state.collectDelay = value
		end,
	})
	registerToggle(tabs.AutoFarm:CreateToggle({
		Name = "Auto Collect Money",
		Description = "Fires touch on CashButtons.N.N.Button of the Tycoons model whose SignUI.PlayerName shows your name",
		Flag = "ZZ_AutoCollect",
		CurrentValue = false,
		Callback = function(value)
			state.collectOn = value
			setLoop("AutoCollect", value, function()
				return math.max(state.collectDelay, 0.1)
			end, collectCashStep)
		end,
	}))

	tabs.AutoFarm:CreateSection({ Name = "Farm Log", Description = "Live ownership, pressed buttons and placement result" })
	farmLogParagraph = select(4, tabs.AutoFarm:CreateParagraph({ Title = "Farm Log", Content = "No data" }))

	tabs.Upgrades = Window:CreateTab("Upgrades", 4483362458)
	tabs.Upgrades:CreateSection({ Name = "Upgrade Shop", Description = "Prices come from UpgradeInfo" })
	tabs.Upgrades:CreateDropdown({
		Name = "Upgrade Target",
		Description = "All buys the cheapest available upgrade first",
		Options = upgradeOptions,
		CurrentOption = "All",
		Flag = "ZZ_UpgradeTarget",
		Callback = function(option)
			state.upgradeTarget = option
		end,
	})
	tabs.Upgrades:CreateSlider({
		Name = "Upgrade Delay",
		Description = "Seconds between upgrade attempts",
		Range = { 0.5, 30 },
		Increment = 0.5,
		CurrentValue = 2,
		Suffix = "s",
		Flag = "ZZ_UpgradeDelay",
		Callback = function(value)
			state.upgradeDelay = value
		end,
	})
	registerToggle(tabs.Upgrades:CreateToggle({
		Name = "Auto Upgrade",
		Description = "Buys the selected upgrade when affordable and unlocked",
		Flag = "ZZ_AutoUpgrade",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoUpgrade", value, function()
				return clampInterval("RequestUpgrade", state.upgradeDelay)
			end, function()
				upgradeStep(state.upgradeTarget)
			end)
		end,
	}))
	tabs.Upgrades:CreateButton({
		Name = "Buy Next Upgrade",
		Description = "Buys one affordable upgrade for the current target",
		Interact = "Buy",
		Callback = function()
			if not upgradeStep(state.upgradeTarget) then
				notify("Upgrades", "Nothing affordable or available", 2)
			end
		end,
	})

	tabs.Progress = Window:CreateTab("Progress", 4483362458)
	tabs.Progress:CreateSection({ Name = "Goal", Description = "Live requirement tracker" })
	nextGoalParagraph = select(4, tabs.Progress:CreateParagraph({ Title = "Next Goal", Content = "No data" }))
	tabs.Progress:CreateSection({ Name = "Master", Description = "Follows the priority chain in GameData" })
	tabs.Progress:CreateSlider({
		Name = "Progress Delay",
		Description = "Seconds between Auto Progress ticks",
		Range = { 0.5, 30 },
		Increment = 0.5,
		CurrentValue = 1.5,
		Suffix = "s",
		Flag = "ZZ_ProgressDelay",
		Callback = function(value)
			state.progressDelay = value
		end,
	})
	registerToggle(tabs.Progress:CreateToggle({
		Name = "Auto Progress",
		Description = "Equip best, merge mode, place zombie, enclosure unlock, then upgrade. One purchase per tick",
		Flag = "ZZ_AutoProgress",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoProgress", value, function()
				return clampInterval("RequestUpgrade", state.progressDelay)
			end, progressStep)
		end,
	}))

	tabs.Shop = Window:CreateTab("Shop and Eggs", 4483362458)
	tabs.Shop:CreateSection({ Name = "Rolling", Description = "Egg roll handling" })
	registerToggle(tabs.Shop:CreateToggle({
		Name = "Auto Roll",
		Description = "Keeps the game auto roll running. Needs the Auto Roll gamepass",
		Flag = "ZZ_AutoRoll",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoRoll", value, function()
				return clampInterval("RequestAutoRoll", 3)
			end, autoRollStep)
			if not value and player:GetAttribute("AutoRolling") then
				task.spawn(function()
					fireSchema("RequestAutoRoll", false)
				end)
			end
		end,
	}))
	tabs.Shop:CreateDropdown({
		Name = "Auto Roll Egg",
		Description = "Egg id list from EggInfo",
		Options = eggOptions,
		CurrentOption = eggOptions[1],
		Flag = "ZZ_RollEgg",
		Callback = function(option)
			state.rollEgg = option
		end,
	})
	tabs.Shop:CreateButton({
		Name = "Apply Auto Roll Egg",
		Description = "Unverified: no client call site was found",
		Interact = "Apply",
		Callback = notifyUnverified,
	})

	tabs.Teleport = Window:CreateTab("Teleport", 4483362458)
	tabs.Teleport:CreateSection({ Name = "Locations", Description = "Verified workspace paths" })
	tabs.Teleport:CreateButton({
		Name = "Teleport To My Plot",
		Description = "Moves to the Workspace.Tycoons model whose SignUI.PlayerName shows your name",
		Interact = "Go",
		Callback = function()
			local model = getTycoonModel()
			local _, _, rootPart = getCharacter()
			if not model or not rootPart then
				notify("Teleport", "Plot or character not available", 2)
				return
			end
			rootPart.CFrame = model:GetPivot() + Vector3.new(0, 6, 0)
		end,
	})

	tabs.Utils = Window:CreateTab("Utils", 4483362458)
	tabs.Utils:CreateSection({ Name = "Utility", Description = "General switches" })
	registerToggle(tabs.Utils:CreateToggle({
		Name = "Anti AFK",
		Description = "Sends a virtual click when Roblox marks you idle",
		Flag = "ZZ_AntiAfk",
		CurrentValue = false,
		Callback = function(value)
			if idleConn then
				idleConn:Disconnect()
				idleConn = nil
			end
			if not value then
				return
			end
			local ok, virtualUser = pcall(function()
				return game:GetService("VirtualUser")
			end)
			if not ok or not virtualUser then
				notifyOnce("novu", "Anti AFK", "VirtualUser is not available")
				return
			end
			idleConn = player.Idled:Connect(function()
				pcall(function()
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new())
				end)
			end)
		end,
	}))
	tabs.Utils:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns every automation toggle off and stops every loop",
		Interact = "Stop",
		Callback = stopAll,
	})

	tabs.Experimental = Window:CreateTab("Experimental", 4483362458)
	tabs.Experimental:CreateSection({ Name = "Enclosures", Description = "Warning: moves your character to the purchase prompt" })
	registerToggle(tabs.Experimental:CreateToggle({
		Name = "Auto Buy Enclosure",
		Description = "Warning: uses fireproximityprompt, server handler was not provided",
		CurrentValue = false,
		Callback = function(value)
			setLoop("AutoEnclosure", value, function()
				return 3
			end, buyEnclosureStep)
		end,
	}))
	tabs.Experimental:CreateSection({ Name = "Risky Actions", Description = "Warning: irreversible, confirmation required" })
	local function confirmedButton(name, description, remoteName)
		tabs.Experimental:CreateButton({
			Name = name,
			Description = description,
			Interact = "Run",
			Callback = function()
				Gui:ConfirmationAction({
					Title = name,
					Message = "This cannot be undone. Continue?",
					ConfirmText = "Continue",
					CancelText = "Cancel",
					OnConfirm = function()
						local ok, message = fireSchema(remoteName)
						notify(name, ok and "Request accepted" or tostring(message or "Request failed"), 3)
					end,
				})
			end,
		})
	end
	confirmedButton("Sell Equipped Zombie", "Warning: call site not in files, signature only", "RequestSellZombie")
	confirmedButton("Sell All Zombies", "Warning: call site not in files, signature only", "RequestSellAll")
	confirmedButton("Sell Eggs", "Warning: call site not in files, signature only", "RequestSellEggs")
	confirmedButton("Fuse Once", "Warning: consumes zombies, fires RequestFuse", "RequestFuse")
	tabs.Experimental:CreateSection({ Name = "Unverified", Description = "Notify only, nothing is fired" })
	for _, entry in ipairs({
		{ "Claim Playtime Reward", "Reward index meaning is unknown" },
		{ "Start Lab Fusion", "Tube id meaning is unknown" },
		{ "Buy Food", "Shop stock state is unknown" },
		{ "Open Crate", "Crate id meaning is unknown" },
		{ "Feed Zombies", "Index base is unconfirmed" },
	}) do
		tabs.Experimental:CreateButton({
			Name = entry[1],
			Description = "Unverified: " .. entry[2],
			Interact = "Check",
			Callback = notifyUnverified,
		})
	end

	startUiLoops()

	local function Unload()
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		disconnectList(connections)
		disconnectList(statConnections)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
	end

	return { Tabs = tabs, Unload = Unload }
end

return Framework