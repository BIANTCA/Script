local Framework = {}

local ActionDelay = 1
local PostMoveDelay = 1
local InvokeTimeout = 5
local JobTimeout = 60
local StallTimeout = 8
local BlacklistTime = 30
local MaxStepAttempts = 2
local GuardKey = "KickALuckyBlockFramework"
local FlagPrefix = "KLB_"

local function buildGameData()
	local GameData = { Modules = {} }
	local Modules = GameData.Modules
	Modules["Config.FriendsBoostConfig"] = (function()
		return {
			MAX_MULTIPLIER = 125,
			MULTIPLIER_PER_FRIEND = 25
		}
	end)()
	Modules["Data.AscensionData"] = (function()
		return {
			GROUP = "Ascension",
			ATTRIBUTE = "Ascension",
			WORLD_UNLOCK = 2,
			Skins = { "AscendedCherry", "AscendedCrystal", "AscendedVolcano", "AscendedNature", "AscendedRoyal" }
		}
	end)()
	Modules["Data.Attributes"] = (function()
		return {
			LastEquipBest = "LEB",
			x2C = "x2Cash",
			x2K = "x2KickPower",
			VIP = "VIP",
			x2BL = "x2BrainrotLuck",
			x2ML = "x2MutationLuck",
			Jail = "JailGuards",
			SP = "SP",
			MP = "MP",
			GP = "GP",
			SEP = "SEP",
			P_1 = "P_1",
			P_2 = "P_2",
			P_3 = "P_3",
			P_4 = "P_4",
			P_5 = "P_5",
			S_1 = "S_1",
			S_7 = "S_7",
			TP_1 = "TP_1",
			TP_2 = "TP_2",
			TP_3 = "TP_3",
			TP_4 = "TP_4",
			TP_5 = "TP_5",
			BLOCK_GP = "BLOCK_GP"
		}
	end)()
	Modules["Data.BaseSkinsData"] = (function()
		return {
			Default = "Classic",
			DefaultUnlock = "Unlock in events!",
			SkinnedFolders = { "Build", "Floors", "Slots", "Multi", "Owner", "Decorations", "Buttons" },
			Data = {
				Classic = {
					DisplayName = "Classic Base",
					Rarity = "Common",
					Description = "The original base design. Simple and clean.",
					Order = 1,
					CardImage = "rbxassetid://126322906021435"
				},
				Fall = {
					DisplayName = "Fall Base",
					Rarity = "Legendary",
					Description = "Unlocked during the Fall Event",
					Order = 2,
					CardImage = "rbxassetid://98182902972145",
					FriendLuck = 25,
					Template = "Fall"
				},
				Pumpkin = {
					DisplayName = "Pumpkin Base",
					Rarity = "Legendary",
					Description = "Spooky Season Premium Pass reward",
					Order = 3,
					CardImage = "rbxassetid://84938556759315",
					Buffs = {
						run_speed = 1.1
					},
					Template = "Pumpkin"
				},
				Skeleton = {
					DisplayName = "Skeleton Base",
					Rarity = "Epic",
					Description = "Spooky Season Pass reward",
					Order = 4,
					CardImage = "rbxassetid://106925435625294",
					Buffs = {
						weight_speed = 1.25
					},
					Template = "Skeleton"
				},
				SpookyHouse = {
					DisplayName = "Spooky House Base",
					Rarity = "Legendary",
					Description = "For completing the Spooky House",
					Unlock = "Spooky House reward",
					Order = 5,
					CardImage = "rbxassetid://87827801781278",
					Buffs = {
						brainrot_luck = 1.2
					},
					Template = "SpookyHouse"
				},
				Harvest = {
					DisplayName = "Harvest Base",
					Rarity = "Legendary",
					Description = "Harvest Pass Premium reward",
					Unlock = "Harvest Pass Tier 12",
					Order = 6,
					CardImage = "rbxassetid://113665658333396",
					Buffs = {
						kick_power = 1.1
					},
					Template = "Harvest"
				},
				Christmas = {
					DisplayName = "Christmas Base",
					Rarity = "Legendary",
					Description = "Christmas Pass Premium reward",
					Unlock = "Christmas Pass Tier 15",
					Order = 7,
					CardImage = "rbxassetid://82390256102014",
					Buffs = {
						brainrot_luck = 1.15
					},
					Template = "Christmas"
				},
				AscendedCherry = {
					DisplayName = "Ascended Cherry Base",
					Rarity = "Exotic",
					Description = "Ascension reward",
					Unlock = "Ascend to unlock!",
					Order = 10,
					CardImage = "rbxassetid://90902874235303",
					Ascension = true,
					Buffs = {
						brainrot_luck = 1.3,
						weight_speed = 2,
						weight_power = 1.5
					},
					Template = "Cherry"
				},
				AscendedCrystal = {
					DisplayName = "Ascended Crystal Base",
					Rarity = "Exotic",
					Description = "Ascension reward",
					Unlock = "Ascend to unlock!",
					Order = 11,
					CardImage = "rbxassetid://130554335351752",
					Ascension = true,
					Buffs = {
						brainrot_luck = 1.4,
						run_speed = 1.4,
						tsunami_speed = 0.8
					},
					Template = "Crystal"
				},
				AscendedVolcano = {
					DisplayName = "Ascended Volcano Base",
					Rarity = "Exotic",
					Description = "Ascension reward",
					Unlock = "Ascend to unlock!",
					Order = 12,
					CardImage = "rbxassetid://99696273432062",
					Ascension = true,
					Buffs = {
						brainrot_luck = 1.5,
						mutation = 1.5,
						Cash = 2
					},
					Template = "Volcano"
				},
				AscendedNature = {
					DisplayName = "Ascended Nature Base",
					Rarity = "Exotic",
					Description = "Ascension reward",
					Unlock = "Ascend to unlock!",
					Order = 13,
					CardImage = "rbxassetid://116446400796707",
					Ascension = true,
					Buffs = {
						brainrot_luck = 2,
						mutation = 2
					},
					Template = "Nature"
				},
				AscendedRoyal = {
					DisplayName = "Ascended Royal Base",
					Rarity = "Exotic",
					Description = "Ascension reward",
					Unlock = "Ascend to unlock!",
					Order = 14,
					CardImage = "rbxassetid://91055749856561",
					Ascension = true,
					Buffs = {
						brainrot_luck = 1.8,
						mutation = 1.8,
						Cash = 1.5,
						weight_speed = 1.5,
						run_speed = 1.25
					},
					Template = "Royal"
				}
			}
		}
	end)()
	Modules["Data.BaseSkinsData.Template"] = (function()
		return {
			CopyAttribute = "SkinCopy"
		}
	end)()
	Modules["Data.CustomKick"] = (function()
		return {
			KickToType = {
				Perfect = "Perfect"
			}
		}
	end)()
	Modules["Data.EntitiesData"] = (function()
		return {
			MAX_LEVEL = 75,
			MAX_SCALE_FACTOR = 3,
			LuckyBlocks = {
				Virus = {
					Rarity = "Exclusive",
					Image = "rbxassetid://115911858927646",
					Pool = {
						{
							Name = "Ketchuru Matsuru",
							Chance = 0.1
						},
						{
							Name = "Los Nooo My Hotspotsitos",
							Chance = 0.6
						},
						{
							Name = "Bottellini",
							Chance = 3.3
						},
						{
							Name = "W or L",
							Chance = 22
						},
						{
							Name = "Bambu Sahur",
							Chance = 31,
							MutationChances = {
								{
									Name = "Virus",
									Chance = 100
								}
							}
						},
						{
							Name = "Castlino Fortini",
							Chance = 43
						}
					}
				},
				Starter = {
					Rarity = "Exclusive",
					Image = "rbxassetid://115911858927646",
					Pool = {
						{
							Name = "Cacto Hipopotamo",
							Chance = 3
						},
						{
							Name = "Cappuccino Assassino",
							Chance = 6
						},
						{
							Name = "Brr Brr Patapim",
							Chance = 9
						},
						{
							Name = "Ballerina Cappuccina",
							Chance = 12
						},
						{
							Name = "Ta Ta Ta Ta Sahur",
							Chance = 14
						},
						{
							Name = "Boneca Ambalabu",
							Chance = 16
						},
						{
							Name = "Bobrito Bandito",
							Chance = 18
						},
						{
							Name = "Gangster Footera",
							Chance = 22
						}
					},
					MutationChances = {
						{
							Name = "Virus",
							Chance = 100
						}
					}
				},
				["Shadow Starter"] = {
					Rarity = "Exclusive",
					Image = "rbxassetid://115911858927646",
					Pool = {
						{
							Name = "Cacto Hipopotamo",
							Chance = 3
						},
						{
							Name = "Cappuccino Assassino",
							Chance = 6
						},
						{
							Name = "Brr Brr Patapim",
							Chance = 9
						},
						{
							Name = "Ballerina Cappuccina",
							Chance = 12
						},
						{
							Name = "Ta Ta Ta Ta Sahur",
							Chance = 14
						},
						{
							Name = "Boneca Ambalabu",
							Chance = 16
						},
						{
							Name = "Bobrito Bandito",
							Chance = 18
						},
						{
							Name = "Gangster Footera",
							Chance = 22
						}
					},
					MutationChances = {
						{
							Name = "Shadow",
							Chance = 100
						}
					}
				},
				["Void Starter"] = {
					Rarity = "Exclusive",
					Image = "rbxassetid://115911858927646",
					Pool = {
						{
							Name = "Cacto Hipopotamo",
							Chance = 3
						},
						{
							Name = "Cappuccino Assassino",
							Chance = 6
						},
						{
							Name = "Brr Brr Patapim",
							Chance = 9
						},
						{
							Name = "Ballerina Cappuccina",
							Chance = 12
						},
						{
							Name = "Ta Ta Ta Ta Sahur",
							Chance = 14
						},
						{
							Name = "Boneca Ambalabu",
							Chance = 16
						},
						{
							Name = "Bobrito Bandito",
							Chance = 18
						},
						{
							Name = "Gangster Footera",
							Chance = 22
						}
					},
					MutationChances = {
						{
							Name = "Void",
							Chance = 100
						}
					}
				},
				["Enchanted Starter"] = {
					Rarity = "Exclusive",
					Image = "rbxassetid://115911858927646",
					Pool = {
						{
							Name = "Cacto Hipopotamo",
							Chance = 3
						},
						{
							Name = "Cappuccino Assassino",
							Chance = 6
						},
						{
							Name = "Brr Brr Patapim",
							Chance = 9
						},
						{
							Name = "Ballerina Cappuccina",
							Chance = 12
						},
						{
							Name = "Ta Ta Ta Ta Sahur",
							Chance = 14
						},
						{
							Name = "Boneca Ambalabu",
							Chance = 16
						},
						{
							Name = "Bobrito Bandito",
							Chance = 18
						},
						{
							Name = "Gangster Footera",
							Chance = 22
						}
					},
					MutationChances = {
						{
							Name = "Enchanted",
							Chance = 100
						}
					}
				},
				["Block Cup"] = {
					Rarity = "Exclusive",
					Image = "rbxassetid://106466157717748",
					Pool = {
						{
							Name = "Smelloni Papayoni",
							Chance = 0.05
						},
						{
							Name = "Astro Tim",
							Chance = 0.45
						},
						{
							Name = "Beluga Beluga",
							Chance = 1.5
						},
						{
							Name = "Bottellini",
							Chance = 26
						},
						{
							Name = "Bambu Sahur",
							Chance = 34
						},
						{
							Name = "Castlino Fortini",
							Chance = 38
						}
					},
					MutationChances = {
						{
							Name = "Block Cup",
							Chance = 100
						}
					}
				},
				Volcanic = {
					Rarity = "Exclusive",
					Image = "rbxassetid://133958206226940",
					Pool = {
						{
							Name = "Baba Yaga",
							Chance = 0.05
						},
						{
							Name = "Los Primos",
							Chance = 0.45
						},
						{
							Name = "Beluga Beluga",
							Chance = 1.5
						},
						{
							Name = "Bottellini",
							Chance = 26
						},
						{
							Name = "Bambu Sahur",
							Chance = 34
						},
						{
							Name = "Castlino Fortini",
							Chance = 38
						}
					},
					MutationChances = {
						{
							Name = "Volcanic",
							Chance = 100
						}
					}
				},
				Weather = {
					Rarity = "Exclusive",
					Image = "rbxassetid://108848500318183",
					Pool = {
						{
							Name = "Ketchuru Matsuru",
							Chance = 0.1
						},
						{
							Name = "Los Nooo My Hotspotsitos",
							Chance = 0.6
						},
						{
							Name = "Bottellini",
							Chance = 3.3
						},
						{
							Name = "W or L",
							Chance = 22
						},
						{
							Name = "Bambu Sahur",
							Chance = 31
						},
						{
							Name = "Castlino Fortini",
							Chance = 43
						}
					},
					MutationChances = {
						{
							Name = "Phantom",
							Chance = 2
						},
						{
							Name = "Bacon",
							Chance = 5
						},
						{
							Name = "Alien",
							Chance = 12
						},
						{
							Name = "Wet",
							Chance = 37
						},
						{
							Name = "Enchanted",
							Chance = 44
						}
					}
				},
				Rainbow = {
					Rarity = "Exclusive",
					Image = "rbxassetid://70406848911981",
					Pool = {
						{
							Name = "Eternal",
							Pool = true,
							Chance = 0.5
						},
						{
							Name = "Chicleteira Bicicleteira",
							Chance = 1.5
						},
						{
							Name = "Los Nooo My Hotspotsitos",
							Chance = 2
						},
						{
							Name = "W or L",
							Chance = 22
						},
						{
							Name = "Bambu Sahur",
							Chance = 34
						},
						{
							Name = "Castlino Fortini",
							Chance = 40
						}
					},
					MutationChances = {
						{
							Name = "Rainbow",
							Chance = 100
						}
					}
				},
				Astral = {
					Rarity = "Exclusive",
					Image = "rbxassetid://82415163545012",
					Pool = {
						{
							Name = "Pulcino Pistoletti",
							Chance = 0.5
						},
						{
							Name = "Lucky Fella",
							Chance = 1.5
						},
						{
							Name = "Espresso Shockantoni",
							Chance = 2
						},
						{
							Name = "Matteo",
							Chance = 22
						},
						{
							Name = "Tralalero Tralala",
							Chance = 34
						},
						{
							Name = "Cavallo Virtuso",
							Chance = 40
						}
					},
					MutationChances = {
						{
							Name = "Astral",
							Chance = 100
						}
					}
				},
				Infinity = {
					Rarity = "Exclusive",
					Image = "rbxassetid://71503424456382",
					Pool = {
						{
							Name = "Infinity Omega",
							Pool = true,
							Chance = 0.4
						},
						{
							Name = "Kerbaros",
							Chance = 1.6
						},
						{
							Name = "Pulcino Pistoletti",
							Chance = 5
						},
						{
							Name = "Kicky",
							Chance = 15
						},
						{
							Name = "Cocofanto Elefanto",
							Chance = 33
						},
						{
							Name = "Bombardiro Crocodilo",
							Chance = 45
						}
					},
					MutationChances = {
						{
							Name = "Infinity",
							Chance = 100
						}
					}
				},
				["nil"] = {
					Rarity = "Exclusive",
					MutationChances = {}
				},
				Eternal = {
					Rarity = "Exclusive",
					Pool = {
						{
							Name = "Ketupat Kepat",
							Chance = 35
						},
						{
							Name = "Professora 67",
							Chance = 25
						},
						{
							Name = "Astro Tim",
							Chance = 20
						},
						{
							Name = "Baba Yaga",
							Chance = 10
						},
						{
							Name = "Kicky",
							Chance = 10
						}
					}
				},
				["Infinity Omega"] = {
					Rarity = "Exclusive",
					Pool = {
						{
							Name = "Scorpioni Disco",
							Chance = 20,
							Image = "rbxassetid://130321541428686"
						},
						{
							Name = "OctoDog",
							Chance = 18,
							Image = "rbxassetid://121253014328931"
						},
						{
							Name = "Gogo Gaga",
							Chance = 15,
							Image = "rbxassetid://103180995295799"
						},
						{
							Name = "Sumo Frog",
							Chance = 12,
							Image = "rbxassetid://134575605559324"
						},
						{
							Name = "Imparino",
							Chance = 10,
							Image = "rbxassetid://134490872259558"
						},
						{
							Name = "Bone Cabe",
							Chance = 8,
							Image = "rbxassetid://74800809286914"
						},
						{
							Name = "Gangster Sekolah",
							Chance = 6,
							Image = "rbxassetid://128976696134532"
						},
						{
							Name = "Dancing Cat",
							Chance = 4.5,
							Image = "rbxassetid://89068501992872"
						},
						{
							Name = "Duck Duck Chessini",
							Chance = 3,
							Image = "rbxassetid://106400438362121"
						},
						{
							Name = "Tacoledon",
							Chance = 2,
							Image = "rbxassetid://96007508168464"
						},
						{
							Name = "Meowcaroni",
							Chance = 1,
							Image = "rbxassetid://76263719215696"
						},
						{
							Name = "Kingston Bass",
							Chance = 0.5,
							Image = "rbxassetid://108261163400551"
						}
					}
				},
				RandomBrainrot = {
					Rarity = "Random",
					Pool = {
						{
							Name = "Pipi Kiwi",
							Chance = 15
						},
						{
							Name = "Fruli Frula",
							Chance = 13
						},
						{
							Name = "Gangster Footera",
							Chance = 10
						},
						{
							Name = "Bobrito Bandito",
							Chance = 8
						},
						{
							Name = "Ta Ta Ta Ta Sahur",
							Chance = 7
						},
						{
							Name = "Cappuccino Assassino",
							Chance = 7
						},
						{
							Name = "Brr Brr Patapim",
							Chance = 6
						},
						{
							Name = "Garamararam",
							Chance = 5
						},
						{
							Name = "Orcalero",
							Chance = 4
						},
						{
							Name = "John Pork",
							Chance = 4
						},
						{
							Name = "Gattatino Nyanino",
							Chance = 3
						},
						{
							Name = "Elefantucci Bananucci",
							Chance = 3
						},
						{
							Name = "Bananita Dolphinita",
							Chance = 2
						},
						{
							Name = "Salamino Pinguino",
							Chance = 2
						},
						{
							Name = "67",
							Chance = 1.9
						},
						{
							Name = "Burbaloni Luliloli",
							Chance = 1.5
						},
						{
							Name = "Chef Crabracadabra",
							Chance = 1.5
						},
						{
							Name = "Glorbo Fruttodrillo",
							Chance = 1
						},
						{
							Name = "Octopusini Bluberini",
							Chance = 1
						},
						{
							Name = "Frigo Camelo",
							Chance = 0.8
						},
						{
							Name = "Bombardiro Crocodilo",
							Chance = 0.7
						},
						{
							Name = "Zibra Zubra Zibralini",
							Chance = 0.7
						},
						{
							Name = "Gorillo Watermelondrillo",
							Chance = 0.6
						},
						{
							Name = "Tralalero Tralala",
							Chance = 0.4
						},
						{
							Name = "Espresso Signora",
							Chance = 0.4
						},
						{
							Name = "La Vacca Saturno Saturnita",
							Chance = 0.3
						},
						{
							Name = "Karkerkar Kurkur",
							Chance = 0.1
						},
						{
							Name = "Meowl",
							Chance = 0.04
						},
						{
							Name = "Strawberry Elephant",
							Chance = 0.03
						},
						{
							Name = "Spaghetti Tualetti",
							Chance = 0.02
						},
						{
							Name = "Dragon Cannelloni",
							Chance = 0.01
						}
					}
				}
			},
			Brainrots = {
				["Noobini Pizzanini"] = {
					Rarity = "Common",
					CPS = "2, 0",
					Image = "rbxassetid://75319480830335",
					BaconSize = Vector3.new(1.815, 1.529, 1.87),
					BrainSize = Vector3.new(0.912372, 0.515535, 0.774601),
					BrainRelative = CFrame.new(0.00088501, 0.517302, 0.170074, 0.999997, 4.0673e-05, 0.00233999, 0, 0.99985, -0.0173468, -0.00234035, 0.0173467, 0.999847),
					JungleModelScale = 0.6702,
					JungleModelRotation = Vector3.new(0, 63.3308, 0),
					JungleModelOffset = Vector3.new(0.0647, 0.7145, 0.1172)
				},
				["Lirili Larila"] = {
					Rarity = "Common",
					CPS = "3, 0",
					Image = "rbxassetid://131208566426643",
					BaconSize = Vector3.new(2.265, 1.32, 2.266),
					BrainSize = Vector3.new(0.954346, 0.538766, 0.891957),
					BrainRelative = CFrame.new(0.02948, 0.516959, 0.432968, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7734,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1074, 0.7352, 0.4895)
				},
				["Tim Cheese"] = {
					Rarity = "Common",
					CPS = "3, 0",
					Image = "rbxassetid://94884429890773",
					BaconSize = Vector3.new(1.634, 0.738, 1.071),
					BrainSize = Vector3.new(0.729211, 0.36783, 0.644427),
					BrainRelative = CFrame.new(0.0327759, 0.272938, 0.0906067, 0.999998, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.5329,
					JungleModelRotation = Vector3.new(0, 63.1966, 0),
					JungleModelOffset = Vector3.new(0.0845, 0.4482, 0.0777)
				},
				["Talpa Di Fero"] = {
					Rarity = "Common",
					CPS = "4, 0",
					Image = "rbxassetid://136375656116165",
					BaconSize = Vector3.new(1.862, 1.402, 2.062),
					BrainSize = Vector3.new(0.819089, 0.462826, 0.695404),
					BrainRelative = CFrame.new(0, 0.428102, 0.171417, 0.999999, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.999849),
					JungleModelScale = 0.6172,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0062, 0.6947, 0.1618)
				},
				["Svinina Bombardino"] = {
					Rarity = "Common",
					CPS = "5, 0",
					Image = "rbxassetid://121747010794034",
					BaconSize = Vector3.new(3.362, 2.498, 2.554),
					BrainSize = Vector3.new(1.03694, 0.586192, 0.703439),
					BrainRelative = CFrame.new(-0.0480957, 0.834084, -0.0686188, 1, 0, 0, 0, 0.99985, -0.0173468, 0, 0.0173468, 0.99985),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 69.756, 0),
					JungleModelOffset = Vector3.new(0.0267, 1.1924, 0.0168)
				},
				["Pipi Kiwi"] = {
					Rarity = "Common",
					CPS = "6, 0",
					Image = "rbxassetid://136784236098465",
					BaconSize = Vector3.new(1.577, 1.177, 1.21),
					BrainSize = Vector3.new(0.632447, 0.370199, 0.468828),
					BrainRelative = CFrame.new(-0.00311279, 0.682037, 0.017874, 0.999999, 0, 0, 0, 0.999999, 0, 0, 0, 1),
					JungleModelScale = 0.6291,
					JungleModelRotation = Vector3.new(0, 63.3203, 0),
					JungleModelOffset = Vector3.new(0.0418, 0.8533, 0.0234)
				},
				["Fruli Frula"] = {
					Rarity = "Common",
					CPS = "7, 0",
					Image = "rbxassetid://103369432974198",
					BaconSize = Vector3.new(1.5, 1.129, 1.66),
					BrainSize = Vector3.new(0.619367, 0.409634, 0.664384),
					BrainRelative = CFrame.new(0.0924988, 0.312604, 0.205994, 0.912253, 0.00710594, 0.409565, 0, 0.99985, -0.0173475, -0.409626, 0.0158254, 0.912117),
					JungleModelScale = 0.5602,
					JungleModelRotation = Vector3.new(0, 55.4543, 0),
					JungleModelOffset = Vector3.new(0.1445, 0.4709, 0.1631)
				},
				["Trippi Troppi"] = {
					Rarity = "Common",
					CPS = "7, 0",
					Image = "rbxassetid://80449561472357",
					BaconSize = Vector3.new(2.85, 1.618, 1.871),
					BrainSize = Vector3.new(0.909909, 0.502452, 0.661866),
					BrainRelative = CFrame.new(-0.010498, 0.603961, 0.270355, 0.999999, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.6647,
					JungleModelRotation = Vector3.new(0, 63.1966, 0),
					JungleModelOffset = Vector3.new(0.0721, 0.7905, 0.2012)
				},
				["Gangster Footera"] = {
					Rarity = "Rare",
					CPS = "15, 0",
					Image = "rbxassetid://76405129033440",
					BaconSize = Vector3.new(3.693, 1.705, 2.805),
					BrainSize = Vector3.new(2.32166, 0.873292, 1.60256),
					BrainRelative = CFrame.new(0, 1.16501, 0.263687, 0.999999, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.0782,
					JungleModelRotation = Vector3.new(0, 69.1259, 0),
					JungleModelOffset = Vector3.new(0.161, 1.562, 0.2017)
				},
				["Bobrito Bandito"] = {
					Rarity = "Rare",
					CPS = "17, 0",
					Image = "rbxassetid://110804993213767",
					BaconSize = Vector3.new(1.862, 1.318, 1.609),
					BrainSize = Vector3.new(0.535432, 0.302546, 0.45458),
					BrainRelative = CFrame.new(-0.0282288, 1.04654, 0.116844, 0.999203, -0.0398298, 0.00275347, 0.0395249, 0.996575, 0.0726378, -0.00563717, -0.0724709, 0.997353),
					JungleModelScale = 0.4353,
					JungleModelRotation = Vector3.new(-172.746, 68.9727, 163.719),
					JungleModelOffset = Vector3.new(0.0372, 1.157, 0.0178)
				},
				["Boneca Ambalabu"] = {
					Rarity = "Rare",
					CPS = "17, 0",
					Image = "rbxassetid://77324388882472",
					BaconSize = Vector3.new(1.79, 1.041, 1.61),
					BrainSize = Vector3.new(0.909909, 0.502452, 0.88947),
					BrainRelative = CFrame.new(0, 0.459707, 0.1138, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
					JungleModelScale = 0.6055,
					JungleModelRotation = Vector3.new(0.0006, 89.1762, -0.0006),
					JungleModelOffset = Vector3.new(0.0302, 0.6099, 0.1813)
				},
				["Ta Ta Ta Ta Sahur"] = {
					Rarity = "Rare",
					CPS = "18, 0",
					Image = "rbxassetid://98419701365463",
					BaconSize = Vector3.new(2.653, 1.765, 2.505),
					BrainSize = Vector3.new(1.49067, 0.823149, 1.54292),
					BrainRelative = CFrame.new(0, 0.995601, 0.229309, 0.999997, 0, 0, 0, 1, 0, 0, 0, 0.999997),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(179.9996, 88.6718, -179.9996),
					JungleModelOffset = Vector3.new(0.0207, 1.3439, 0.1832)
				},
				["Ballerina Cappuccina"] = {
					Rarity = "Rare",
					CPS = "19, 0",
					Image = "rbxassetid://105039839327842",
					BaconSize = Vector3.new(2.868, 1.838, 2.949),
					BrainSize = Vector3.new(1.72502, 0.784898, 1.72418),
					BrainRelative = CFrame.new(0.0632935, 0.60467, 0.239029, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.0072,
					JungleModelRotation = Vector3.new(180, -6.9467, -180),
					JungleModelOffset = Vector3.new(-0.0123, 0.9681, 0.2527)
				},
				["Cappuccino Assassino"] = {
					Rarity = "Rare",
					CPS = "22, 0",
					Image = "rbxassetid://119377920801566",
					BaconSize = Vector3.new(3.066, 2.135, 3.051),
					BrainSize = Vector3.new(1.74102, 0.763921, 1.66396),
					BrainRelative = CFrame.new(0.0088501, 1.53712, 0.193344, 1, 0, 0, 0, 1, 0, 0, 0, 0.999995),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0.0002, 88.2323, -0.0002),
					JungleModelOffset = Vector3.new(0.0757, 1.8185, 0.12)
				},
				["Brr Brr Patapim"] = {
					Rarity = "Rare",
					CPS = "22, 0",
					Image = "rbxassetid://139607625825642",
					BaconSize = Vector3.new(2.605, 1.885, 2.108),
					BrainSize = Vector3.new(1.78536, 0.609173, 1.19231),
					BrainRelative = CFrame.new(0.0159302, 0.652726, 0.275513, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.8998,
					JungleModelRotation = Vector3.new(0, 67.3182, 0),
					JungleModelOffset = Vector3.new(0.1198, 0.9849, 0.2847)
				},
				["Cacto Hipopotamo"] = {
					Rarity = "Rare",
					CPS = "26, 0",
					Image = "rbxassetid://91924062954297",
					BaconSize = Vector3.new(2.367, 1.667, 1.942),
					BrainSize = Vector3.new(1.27614, 0.755325, 0.752323),
					BrainRelative = CFrame.new(0, 0.592188, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.8861,
					JungleModelRotation = Vector3.new(0, 29.5957, 0),
					JungleModelOffset = Vector3.new(0.1801, 1.3843, 1.1265)
				},
				Garamararam = {
					Rarity = "Epic",
					CPS = "40, 0",
					Image = "rbxassetid://133450997727408",
					BaconSize = Vector3.new(2.524, 1.9, 2.794),
					BrainSize = Vector3.new(1.3934, 0.644316, 1.35982),
					BrainRelative = CFrame.new(0, 0.730525, 0.304184, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.8413,
					JungleModelRotation = Vector3.new(-180, 72.362, -180),
					JungleModelOffset = Vector3.new(0.0527, 1.0144, 0.2076)
				},
				Madung = {
					Rarity = "Epic",
					CPS = "44, 0",
					Image = "rbxassetid://115598577342600",
					BaconSize = Vector3.new(3.72, 2.278, 3.654),
					BrainSize = Vector3.new(2.12484, 1.07182, 2.03119),
					BrainRelative = CFrame.new(0.0646362, 0.888136, 0.452255, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.2175,
					JungleModelRotation = Vector3.new(0, 30.1564, 0),
					JungleModelOffset = Vector3.new(0.3026, 1.2532, 0.4149)
				},
				Waterdino = {
					Rarity = "Epic",
					CPS = "50, 0",
					Image = "rbxassetid://83009235126369",
					BaconSize = Vector3.new(2.714, 1.739, 2.665),
					BrainSize = Vector3.new(0.993405, 0.512445, 0.905079),
					BrainRelative = CFrame.new(0.0290527, 1.63926, 0.240448, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.6667,
					JungleModelRotation = Vector3.new(0, 79.8775, 0),
					JungleModelOffset = Vector3.new(0.0921, 1.8185, 0.1655)
				},
				["Pesto Mortioni"] = {
					Rarity = "Epic",
					CPS = "52, 0",
					Image = "rbxassetid://112772711091734",
					BaconSize = Vector3.new(3.134, 2.058, 3.203),
					BrainSize = Vector3.new(1.5195, 1.58906, 1.68623),
					BrainRelative = CFrame.new(0, 0.421385, 0.229706, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 1.2132,
					JungleModelRotation = Vector3.new(-180, -63.1968, 180),
					JungleModelOffset = Vector3.new(-0.113, 0.401, 0.243)
				},
				Pannaburro = {
					Rarity = "Epic",
					CPS = "62, 0",
					Image = "rbxassetid://117635196178276",
					BaconSize = Vector3.new(3.756, 2.159, 3.514),
					BrainSize = Vector3.new(1.66544, 0.705558, 1.43563),
					BrainRelative = CFrame.new(0, 1.84909, 0.444672, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.1662,
					JungleModelRotation = Vector3.new(0, 20.387, 0),
					JungleModelOffset = Vector3.new(0.1493, 2.3507, 0.3198)
				},
				Orcalero = {
					Rarity = "Epic",
					CPS = "64, 0",
					Image = "rbxassetid://77313751040026",
					BaconSize = Vector3.new(1.879, 1.234, 1.317),
					BrainSize = Vector3.new(0.817829, 0.462114, 0.694334),
					BrainRelative = CFrame.new(0, 0.434533, -0.080307, 1, 0, 0, 0, 0.999637, 0.0269445, 0, -0.0269445, 0.999637),
					JungleModelScale = 0.7725,
					JungleModelRotation = Vector3.new(-0.2947, 1.3217, 0),
					JungleModelOffset = Vector3.new(0.0822, 0.732, 0.0073)
				},
				["Mangolini Parrocini"] = {
					Rarity = "Epic",
					CPS = "64, 0",
					Image = "rbxassetid://70405039301652",
					BaconSize = Vector3.new(2.136, 1.587, 2.183),
					BrainSize = Vector3.new(1.09866, 0.586192, 1.12941),
					BrainRelative = CFrame.new(-0.0167542, 0.521006, 0.0731659, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.6924,
					JungleModelRotation = Vector3.new(-180, -63.1968, 180),
					JungleModelOffset = Vector3.new(-0.0677, 0.7243, 0.0851)
				},
				["John Pork"] = {
					Rarity = "Epic",
					CPS = "72, 0",
					Image = "rbxassetid://119948975277118",
					BaconSize = Vector3.new(2.195, 1.49, 2.188),
					BrainSize = Vector3.new(1.42775, 0.805813, 1.39118),
					BrainRelative = CFrame.new(0.00695801, 0.555851, 0.194504, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.7155,
					JungleModelRotation = Vector3.new(180, -63.1968, -180),
					JungleModelOffset = Vector3.new(-0.0543, 0.7587, 0.1408)
				},
				["Gattatino Nyanino"] = {
					Rarity = "Epic",
					CPS = "76, 0",
					Image = "rbxassetid://132830873664550",
					BaconSize = Vector3.new(1.816, 1.367, 2.01),
					BrainSize = Vector3.new(1.37578, 0.700689, 1.31447),
					BrainRelative = CFrame.new(0, 0.364948, 0.3181, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.6984,
					JungleModelRotation = Vector3.new(0.0001, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0482, 0.7382, 0.0871)
				},
				["Chimpanzini Bananini"] = {
					Rarity = "Legendary",
					CPS = "100, 0",
					Image = "rbxassetid://78514135677429",
					BaconSize = Vector3.new(1.961, 1.414, 1.99),
					BrainSize = Vector3.new(1.15875, 0.584499, 1.10768),
					BrainRelative = CFrame.new(0.0113525, 0.532112, 0.143585, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7066,
					JungleModelRotation = Vector3.new(180, 77.7864, -180),
					JungleModelOffset = Vector3.new(0.0591, 0.7447, 0.0843)
				},
				["Plan Red"] = {
					Rarity = "Legendary",
					CPS = "130, 0",
					Image = "rbxassetid://77022388889858",
					BaconSize = Vector3.new(2.609, 1.457, 1.596),
					BrainSize = Vector3.new(1.35817, 0.588588, 0.880342),
					BrainRelative = CFrame.new(-0.0414429, 3.29713, 0.263535, 0.999996, -0.00282443, 4.90031e-05, 0.00282486, 0.999846, -0.017347, 0, 0.0173471, 0.99985),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(-0.3204, 63.1963, 0.3589),
					JungleModelOffset = Vector3.new(0.1398, 0.7724, -0.0436)
				},
				["Plan Blue"] = {
					Rarity = "Legendary",
					CPS = "140, 0",
					Image = "rbxassetid://102179487513960",
					BaconSize = Vector3.new(1.896, 1.23, 1.994),
					BrainSize = Vector3.new(0.937271, 0.557965, 0.782801),
					BrainRelative = CFrame.new(-0.000732422, 0.259134, -0.00335693, 0.999996, -0.00282443, 4.90029e-05, 0.00282485, 0.999846, -0.017347, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.78,
					JungleModelRotation = Vector3.new(179.6796, -63.1963, 179.6411),
					JungleModelOffset = Vector3.new(-0.1262, 0.5659, 0.1421)
				},
				["Capi Taco"] = {
					Rarity = "Legendary",
					CPS = "150, 0",
					Image = "rbxassetid://93263414417208",
					BaconSize = Vector3.new(1.934, 1.184, 1.9),
					BrainSize = Vector3.new(0.926978, 0.528838, 0.765844),
					BrainRelative = CFrame.new(0, 1.52583, 0.216827, 1, 0, 0, 0, 1, -2.92063e-06, 0, 2.83122e-06, 1),
					JungleModelScale = 0.4092,
					JungleModelRotation = Vector3.new(0.0002, 15.158, 0),
					JungleModelOffset = Vector3.new(0.0477, 1.7178, 0.2212)
				},
				["Trulimero Trulicina"] = {
					Rarity = "Legendary",
					CPS = "160, 0",
					Image = "rbxassetid://93571654733093",
					BaconSize = Vector3.new(2.084, 1.367, 2.048),
					BrainSize = Vector3.new(1.26509, 0.644316, 1.17753),
					BrainRelative = CFrame.new(0, 0.394097, 0.274689, 1, 0, 0, 0, 0.999995, -0.003135, 0, 0.00313501, 0.999994),
					JungleModelScale = 0.7658,
					JungleModelRotation = Vector3.new(-179.8204, 52.5598, 180),
					JungleModelOffset = Vector3.new(0.1245, 0.6531, 0.3034)
				},
				["Bambini Crostini"] = {
					Rarity = "Legendary",
					CPS = "160, 0",
					Image = "rbxassetid://108229222006863",
					BaconSize = Vector3.new(1.674, 1.122, 1.177),
					BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
					BrainRelative = CFrame.new(0, 0.336517, -0.17923, 1, 0, 0, 0, 0.995877, 0.0907125, 0, -0.0907125, 0.995877),
					JungleModelScale = 0.7219,
					JungleModelRotation = Vector3.new(-4.8796, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0444, 0.6189, -0.0911)
				},
				["Elefantucci Bananucci"] = {
					Rarity = "Legendary",
					CPS = "170, 0",
					Image = "rbxassetid://82121449421529",
					BaconSize = Vector3.new(2.265, 1.32, 2.266),
					BrainSize = Vector3.new(1.03908, 0.479547, 0.902602),
					BrainRelative = CFrame.new(-0.0770874, 0.449631, 0.374756, 0.979497, 0, -0.201461, 0, 1, 1.23732e-06, 0.201461, -1.26322e-06, 0.979497),
					JungleModelScale = 0.7083,
					JungleModelRotation = Vector3.new(-0.0001, 81.6004, 0),
					JungleModelOffset = Vector3.new(-0.0074, 0.6846, 0.2808)
				},
				["Bananita Dolphinita"] = {
					Rarity = "Legendary",
					CPS = "235, 0",
					Image = "rbxassetid://139708491823898",
					BaconSize = Vector3.new(1.292, 1.04, 1.058),
					BrainSize = Vector3.new(0.591247, 0.314775, 0.555944),
					BrainRelative = CFrame.new(-0.00402832, 0.316528, 0.00242233, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
					JungleModelScale = 0.3859,
					JungleModelRotation = Vector3.new(0, -60.5533, 0),
					JungleModelOffset = Vector3.new(-0.0171, 0.4633, -0.0602)
				},
				["Salamino Pinguino"] = {
					Rarity = "Legendary",
					CPS = "280, 0",
					Image = "rbxassetid://90960024810702",
					BaconSize = Vector3.new(2.605, 1.885, 2.426),
					BrainSize = Vector3.new(1.66167, 0.670431, 1.37561),
					BrainRelative = CFrame.new(0.026123, 0.639887, 0.199112, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7992,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1204, 0.9025, 0.2082)
				},
				["Penguino Cocosino"] = {
					Rarity = "Mythic",
					CPS = "450, 0",
					Image = "rbxassetid://122582825336000",
					BaconSize = Vector3.new(3.804, 2.165, 3.724),
					BrainSize = Vector3.new(1.68813, 1.06662, 1.68185),
					BrainRelative = CFrame.new(0, 1.07624, 0.421432, 0.999997, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.999846),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(-180, -43.7855, 180),
					JungleModelOffset = Vector3.new(-0.1259, 1.4465, 0.2125)
				},
				["67"] = {
					Rarity = "Mythic",
					CPS = "500, 0",
					Image = "rbxassetid://120965422656755",
					SpecialBacon = {
						Bacon1 = Vector3.new(3.398, 1.634, 1.641),
						Bacon2 = Vector3.new(2.209, 1.449, 1.641)
					},
					BrainSize = Vector3.new(0.723289, 0.383888, 0.621124),
					BrainRelative = CFrame.new(0.819519, 0.436096, -0.0068512, 0.955381, 0.295377, 0, -0.276093, 0.893006, 0.355408, 0.104979, -0.33955, 0.934711),
					JungleModelScale = 0.661,
					JungleModelRotation = Vector3.new(23.9026, 66.2804, -47.2472),
					JungleModelOffset = Vector3.new(0.901, 0.5721, -0.0743)
				},
				["Burbaloni Luliloli"] = {
					Rarity = "Mythic",
					CPS = "550, 0",
					Image = "rbxassetid://97831196935215",
					BaconSize = Vector3.new(1.687, 1.4, 2.474),
					BrainSize = Vector3.new(0.924998, 0.515212, 1.02483),
					BrainRelative = CFrame.new(0.0223389, 0.503772, 0.353188, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7594,
					JungleModelRotation = Vector3.new(-180, 66.1783, 180),
					JungleModelOffset = Vector3.new(0.0871, 0.7428, 0.2872)
				},
				["Chef Crabracadabra"] = {
					Rarity = "Mythic",
					CPS = "600, 0",
					Image = "rbxassetid://128304336488191",
					BaconSize = Vector3.new(1.954, 1.421, 1.76),
					BrainSize = Vector3.new(1.38467, 0.665634, 1.2309),
					BrainRelative = CFrame.new(0, 0.514131, 0.0422974, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
					JungleModelScale = 0.827,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0891, 1.7879, 0.023)
				},
				["Capybara Eggplant"] = {
					Rarity = "Mythic",
					CPS = "650, 0",
					Image = "rbxassetid://82971116650305",
					BaconSize = Vector3.new(2.004, 1.152, 1.875),
					BrainSize = Vector3.new(0.750297, 0.398252, 0.741662),
					BrainRelative = CFrame.new(0, 0.341541, 0.26532, 1, 0, 0, 0, 0.934709, -0.355414, 0, 0.355413, 0.934709),
					JungleModelScale = 0.7229,
					JungleModelRotation = Vector3.new(20.8188, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0614, 0.5847, 0.4075)
				},
				Bangello = {
					Rarity = "Mythic",
					CPS = "725, 0",
					Image = "rbxassetid://133719663179972",
					BaconSize = Vector3.new(1.538, 1.046, 1.977),
					BrainSize = Vector3.new(0.874558, 0.460898, 0.920156),
					BrainRelative = CFrame.new(0, 0.468073, 0.0516968, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.608,
					JungleModelRotation = Vector3.new(-180, 17.7351, -180),
					JungleModelOffset = Vector3.new(-0.0493, 0.6313, 0.1376)
				},
				["Elefanto Frigo"] = {
					Rarity = "Mythic",
					CPS = "775, 0",
					Image = "rbxassetid://115266661443545",
					BaconSize = Vector3.new(2.289, 1.537, 2.433),
					BrainSize = Vector3.new(1.3934, 0.644316, 1.5299),
					BrainRelative = CFrame.new(0, 0.437675, 0.244659, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.814,
					JungleModelRotation = Vector3.new(0, 29.5373, 0),
					JungleModelOffset = Vector3.new(0.1575, 0.714, 0.2499)
				},
				["Rinooccio Verdini"] = {
					Rarity = "Mythic",
					CPS = "880, 0",
					Image = "rbxassetid://137234598789166",
					BaconSize = Vector3.new(2.306, 1.495, 2.425),
					BrainSize = Vector3.new(0.841025, 0.521851, 0.837898),
					BrainRelative = CFrame.new(0, 0.350481, 0.052063, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.8034,
					JungleModelRotation = Vector3.new(180, -63.1968, 180),
					JungleModelOffset = Vector3.new(-0.0536, 0.6784, 0.0398)
				},
				["Glorbo Fruttodrillo"] = {
					Rarity = "Mythic",
					CPS = "950, 0",
					Image = "rbxassetid://110154384300629",
					BaconSize = Vector3.new(1.536, 1.141, 1.57),
					BrainSize = Vector3.new(0.841792, 0.375072, 0.563552),
					BrainRelative = CFrame.new(0, 0.466848, -0.238953, 1, 0, 0, 0, 0.99059, 0.136864, 0, -0.136864, 0.99059),
					JungleModelScale = 0.6526,
					JungleModelRotation = Vector3.new(171.1396, -63.1967, -180),
					JungleModelOffset = Vector3.new(-0.0818, 0.6554, -0.1132)
				},
				["Udin Din Din Dun"] = {
					Rarity = "Godly",
					CPS = "1850, 0",
					Image = "rbxassetid://129428342569147",
					BaconSize = Vector3.new(3.086, 1.941, 3.154),
					BrainSize = Vector3.new(0.886322, 0.518694, 0.902113),
					BrainRelative = CFrame.new(0.00552368, 0.862738, 0.258682, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999849),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1027, 1.0196, 0.171)
				},
				["Pandaccini Bananini"] = {
					Rarity = "Godly",
					CPS = "2000, 0",
					Image = "rbxassetid://87758270364290",
					BaconSize = Vector3.new(2.154, 1.29, 1.337),
					BrainSize = Vector3.new(0.82011, 0.437445, 0.616266),
					BrainRelative = CFrame.new(-0.0307007, 0.428468, 0.142609, 1, 0.000208795, 0, -0.000208795, 1, 0, 0, 0, 1),
					JungleModelScale = 0.5198,
					JungleModelRotation = Vector3.new(0.0237, 63.1968, -0.0265),
					JungleModelOffset = Vector3.new(0.0413, 0.6016, 0.1567)
				},
				["Octopusini Bluberini"] = {
					Rarity = "Godly",
					CPS = "2150, 0",
					Image = "rbxassetid://131953444007514",
					BaconSize = Vector3.new(4.298, 1.99, 3.563),
					BrainSize = Vector3.new(1.1191, 0.668542, 1.02314),
					BrainRelative = CFrame.new(-0.0346375, 1.02989, 0.224915, 0.999998, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.999846),
					JungleModelScale = 1.3397,
					JungleModelRotation = Vector3.new(-180, -63.1965, 180),
					JungleModelOffset = Vector3.new(-0.2355, 1.1806, 0.2606)
				},
				["Strawberelli Flamingelli"] = {
					Rarity = "Godly",
					CPS = "2300, 0",
					Image = "rbxassetid://114384521389647",
					BaconSize = Vector3.new(1.277, 0.977, 1.473),
					BrainSize = Vector3.new(0.659059, 0.362441, 0.649172),
					BrainRelative = CFrame.new(0.0119019, 0.369934, 0.224167, 0.999998, 0, 0, 0, 0.998568, 0.0534945, 0, -0.0534946, 0.998566),
					JungleModelScale = 0.5094,
					JungleModelRotation = Vector3.new(176.9335, 69.4417, -179.9999),
					JungleModelOffset = Vector3.new(0.0265, 0.5243, 0.2722)
				},
				["Sigma Boy"] = {
					Rarity = "Godly",
					CPS = "2450, 0",
					Image = "rbxassetid://125522185470037",
					BaconSize = Vector3.new(1.884, 1.234, 1.617),
					BrainSize = Vector3.new(1.28541, 0.62025, 1.28863),
					BrainRelative = CFrame.new(-0.0471802, 0.692042, 0.102676, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.4026,
					JungleModelRotation = Vector3.new(0, 65.6372, 0),
					JungleModelOffset = Vector3.new(0.0337, 0.9333, 0.0634)
				},
				["Frigo Camelo"] = {
					Rarity = "Godly",
					CPS = "2600, 0",
					Image = "rbxassetid://113871185323223",
					BaconSize = Vector3.new(1.384, 1.044, 1.239),
					BrainSize = Vector3.new(0.625628, 0.31558, 0.598054),
					BrainRelative = CFrame.new(0.0178223, 0.306381, 0.152241, 1, -1.00448e-06, 0, 1.00448e-06, 1, 0, 0, 0, 1),
					JungleModelScale = 0.4437,
					JungleModelRotation = Vector3.new(-179.9999, 49.3533, 179.9999),
					JungleModelOffset = Vector3.new(0.0442, 0.4239, 0.0561)
				},
				["Orangutini Ananasini"] = {
					Rarity = "Godly",
					CPS = "2700, 0",
					Image = "rbxassetid://98626083830553",
					BaconSize = Vector3.new(1.542, 1.025, 1.357),
					BrainSize = Vector3.new(0.909909, 0.502452, 0.686852),
					BrainRelative = CFrame.new(0, 0.461722, 0.145775, 1, 0, 0, 0, 1, 0, 0, 0, 0.999999),
					JungleModelScale = 0.522,
					JungleModelRotation = Vector3.new(0.0001, 79.7193, -0.0001),
					JungleModelOffset = Vector3.new(0.0398, 0.5802, 0.0663)
				},
				["Rhino Toasterino"] = {
					Rarity = "Godly",
					CPS = "2950, 0",
					Image = "rbxassetid://81688891171688",
					BaconSize = Vector3.new(2.214, 1.4, 2.109),
					BrainSize = Vector3.new(1.29078, 0.654415, 1.1989),
					BrainRelative = CFrame.new(0.0562134, 0.485909, 0.126404, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(-180, 60.5533, 180),
					JungleModelOffset = Vector3.new(0.0847, 0.8315, 0.0633)
				},
				["Bombardiro Crocodilo"] = {
					Rarity = "Godly",
					CPS = "3100, 0",
					Image = "rbxassetid://80433611044755",
					BaconSize = Vector3.new(2.017, 1.308, 2.121),
					BrainSize = Vector3.new(0.82982, 0.494032, 0.831622),
					BrainRelative = CFrame.new(0, 0.376796, -0.0451202, 1, 0, 4.03656e-06, 0, 0.995902, 0.0904406, -4.05318e-06, -0.090441, 0.995899),
					JungleModelScale = 0.8538,
					JungleModelRotation = Vector3.new(173.8171, 53.5786, 180),
					JungleModelOffset = Vector3.new(0.0693, 0.7299, -0.0067)
				},
				["Bombini Gusini"] = {
					Rarity = "Secret",
					CPS = "4750, 0",
					Image = "rbxassetid://127508471476203",
					BaconSize = Vector3.new(1.216, 1.065, 1.708),
					BrainSize = Vector3.new(0.65446, 0.36783, 0.661866),
					BrainRelative = CFrame.new(0.00726318, 0.319237, 0.292328, 1, 2.38415e-06, 0, -2.38419e-06, 0.999983, 0.00589443, 0, -0.00589444, 0.999982),
					JungleModelScale = 0.5262,
					JungleModelRotation = Vector3.new(179.6622, 26.8033, -179.9998),
					JungleModelOffset = Vector3.new(0.0093, 0.5166, 0.0995)
				},
				["Castlino Fortini"] = {
					Rarity = "Exclusive",
					CPS = "5000, 0",
					Image = "rbxassetid://86632625079539",
					BaconSize = Vector3.new(5.316, 4.313, 5.561),
					BrainSize = Vector3.new(2.75262, 1.21993, 2.82463),
					BrainRelative = CFrame.new(0, 2.43508, 0.619812, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
					JungleModelScale = 1.8595,
					JungleModelRotation = Vector3.new(180, -36.6602, 180),
					JungleModelOffset = Vector3.new(-0.1959, 3.0365, 0.4376)
				},
				["Tuff Toucan"] = {
					Rarity = "Secret",
					CPS = "5300, 0",
					Image = "rbxassetid://106750871025072",
					BaconSize = Vector3.new(2.562, 1.4, 2.109),
					BrainSize = Vector3.new(1.391, 0.70172, 1.15374),
					BrainRelative = CFrame.new(0.0221558, 0.511369, 0.200531, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1665, 0.7913, 0.1321)
				},
				Fryuro = {
					Rarity = "Secret",
					CPS = "5850, 0",
					Image = "rbxassetid://87970702969272",
					BaconSize = Vector3.new(4.402, 3.271, 4.499),
					BrainSize = Vector3.new(2.78375, 1.21993, 2.98608),
					BrainRelative = CFrame.new(0, 1.03681, 0.295731, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 1.6212,
					JungleModelRotation = Vector3.new(180, -51.7285, 180),
					JungleModelOffset = Vector3.new(-0.1869, 1.2482, -0.3638)
				},
				Burguro = {
					Rarity = "Secret",
					CPS = "6250, 0",
					Image = "rbxassetid://133542826151202",
					BaconSize = Vector3.new(4.257, 3.163, 4.352),
					BrainSize = Vector3.new(2.6896, 1.12939, 2.49404),
					BrainRelative = CFrame.new(-0.000488281, 1.0486, 0.469147, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 1.3478,
					JungleModelRotation = Vector3.new(0, 80.0718, 0),
					JungleModelOffset = Vector3.new(0.0529, 1.5507, 0.2972)
				},
				Guest666 = {
					Rarity = "Secret",
					CPS = "7000, 0",
					Image = "rbxassetid://103302387237057",
					BaconSize = Vector3.new(1.877, 1.518, 2.068),
					BrainSize = Vector3.new(0.641266, 0.25831, 0.551615),
					BrainRelative = CFrame.new(0, 0.998893, 0.226425, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.686,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0556, 1.1264, 0.239)
				},
				["Zibra Zubra Zibralini"] = {
					Rarity = "Secret",
					CPS = "7750, 0",
					Image = "rbxassetid://93125744907787",
					BaconSize = Vector3.new(1.481, 1.177, 1.473),
					BrainSize = Vector3.new(0.439805, 0.409773, 0.558651),
					BrainRelative = CFrame.new(0.0211792, 0.79789, 0.245337, 0.999999, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.559,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.1127, 0.5437, 0.0094)
				},
				["Cavallo Virtuso"] = {
					Rarity = "Secret",
					CPS = "10000, 0",
					Image = "rbxassetid://93740446873911",
					BaconSize = Vector3.new(1.4, 1.041, 1.432),
					BrainSize = Vector3.new(0.714364, 0.472463, 0.766285),
					BrainRelative = CFrame.new(0, 0.364712, 0.0523224, 1, -1.42477e-06, 0, 1.43051e-06, 0.995985, -0.0895193, 0, 0.0895209, 0.995983),
					JungleModelScale = 0.504,
					JungleModelRotation = Vector3.new(4.0049, -26.8033, 0.0001),
					JungleModelOffset = Vector3.new(0.0183, 0.5243, 0.168)
				},
				["Gorillo Watermelondrillo"] = {
					Rarity = "Secret",
					CPS = "12000, 0",
					Image = "rbxassetid://81173491157809",
					BaconSize = Vector3.new(1.78, 1.184, 1.681),
					BrainSize = Vector3.new(0.938798, 0.494918, 0.957926),
					BrainRelative = CFrame.new(0.0201416, 0.428753, 0.155319, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.6168,
					JungleModelRotation = Vector3.new(-180, 84.1078, 180),
					JungleModelOffset = Vector3.new(0.087, 0.6586, 0.1213)
				},
				["Cocofanto Elefanto"] = {
					Rarity = "Secret",
					CPS = "14000, 0",
					Image = "rbxassetid://119319269287860",
					BaconSize = Vector3.new(2.237, 1.286, 2.094),
					BrainSize = Vector3.new(0.940057, 0.398252, 0.741662),
					BrainRelative = CFrame.new(0, 0.472308, 0.436188, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.8159,
					JungleModelRotation = Vector3.new(0, 30.134, 0),
					JungleModelOffset = Vector3.new(0.1152, 0.7784, 0.4165)
				},
				["Bambu Sahur"] = {
					Rarity = "Exclusive",
					CPS = "12500, 0",
					Image = "rbxassetid://96855159940187",
					BaconSize = Vector3.new(1.955, 1.4, 2.019),
					BrainSize = Vector3.new(1.55338, 1.01161, 1.42846),
					BrainRelative = CFrame.new(0.0296021, 1.3299, 0.211777, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7206,
					JungleModelRotation = Vector3.new(180, 9.9283, -180),
					JungleModelOffset = Vector3.new(-0.0328, 1.6259, 0.1976)
				},
				["W or L"] = {
					Rarity = "Exclusive",
					CPS = "15000, 0",
					Image = "rbxassetid://113778680971441",
					SpecialBacon = {
						Bacon1 = Vector3.new(2.363, 1.23, 2.049),
						Bacon2 = Vector3.new(1.896, 1.23, 1.994)
					},
					BrainSize = Vector3.new(0.959932, 0.542409, 0.81498),
					BrainRelative = CFrame.new(0.0336304, 0.592365, 0.183746, 0.999998, 0.000299562, 0.00223442, -0.000675111, 0.985444, 0.17, -0.00215096, -0.170001, 0.985442),
					JungleModelScale = 0.7966,
					JungleModelRotation = Vector3.new(171.9911, -63.1707, -177.2764),
					JungleModelOffset = Vector3.new(-0.0348, 0.7074, 0.1841)
				},
				["Girafa Celeste"] = {
					Rarity = "Divine",
					CPS = "16500, 0",
					Image = "rbxassetid://100744941229878",
					BaconSize = Vector3.new(1.843, 1.14, 1.553),
					BrainSize = Vector3.new(0.855164, 0.344471, 0.663004),
					BrainRelative = CFrame.new(0, 0.398623, 0.20784, 1, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.99985),
					JungleModelScale = 0.6298,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0392, 0.6349, 0.2106)
				},
				["Tralalero Tralala"] = {
					Rarity = "Divine",
					CPS = "17500, 0",
					Image = "rbxassetid://122504665940183",
					BaconSize = Vector3.new(2.425, 1.32, 2.274),
					BrainSize = Vector3.new(1.34755, 0.621911, 1.17056),
					BrainRelative = CFrame.new(0, 0.48421, -0.00689697, 1, 2.13779e-06, 0, -2.14578e-06, 0.996276, 0.0862165, 0, -0.0862165, 0.996276),
					JungleModelScale = 0.8074,
					JungleModelRotation = Vector3.new(-4.9458, 50.5515, -0.0002),
					JungleModelOffset = Vector3.new(0.1292, 0.6998, 0.1715)
				},
				["Tralalerita Tralala"] = {
					Rarity = "Divine",
					CPS = "18000, 0",
					Image = "rbxassetid://96020189567422",
					BaconSize = Vector3.new(1.877, 1.518, 2.068),
					BrainSize = Vector3.new(0.793435, 0.601317, 0.68251),
					BrainRelative = CFrame.new(0, 0.286711, -0.179672, 1, 0, 0, 0, 0.985637, -0.168877, 0, 0.168877, 0.985637),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(-19.3965, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1053, 0.8606, 0.386)
				},
				["Peant Jarro"] = {
					Rarity = "Divine",
					CPS = "19500, 0",
					Image = "rbxassetid://75499207885541",
					BaconSize = Vector3.new(4.187, 2.144, 4.174),
					BrainSize = Vector3.new(1.26632, 0.786014, 1.23389),
					BrainRelative = CFrame.new(0, 1.74577, 0.417366, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 1.4275,
					JungleModelRotation = Vector3.new(-180, -63.1968, -180),
					JungleModelOffset = Vector3.new(-0.1148, 2.226, 0.4288)
				},
				["Dipperi Chiperini"] = {
					Rarity = "Divine",
					CPS = "20000, 0",
					Image = "rbxassetid://86335946089302",
					BaconSize = Vector3.new(4.367, 2.702, 3.032),
					BrainSize = Vector3.new(1.02284, 0.687118, 1.15135),
					BrainRelative = CFrame.new(0, 2.95974, 0.342743, 1, 0, 0, 0, 0.99985, -0.0173474, 0, 0.0173474, 0.99985),
					JungleModelScale = 0.7248,
					JungleModelRotation = Vector3.new(-180, -23.0587, 180),
					JungleModelOffset = Vector3.new(-0.1161, 3.1342, 0.2957)
				},
				Rexosaurus = {
					Rarity = "Divine",
					CPS = "22500, 0",
					Image = "rbxassetid://85087051819173",
					BaconSize = Vector3.new(2.482, 1.844, 2.537),
					BrainSize = Vector3.new(0.98118, 0.395231, 0.844008),
					BrainRelative = CFrame.new(0, 0.553368, 0.23056, 1, 0, 0, 0, 0.988594, -0.150605, 0, 0.150605, 0.988594),
					JungleModelScale = 0.7714,
					JungleModelRotation = Vector3.new(7.668, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0897, 0.7222, 0.2012)
				},
				["1x1x1x1"] = {
					Rarity = "Divine",
					CPS = "25000, 0",
					Image = "rbxassetid://127294829208444",
					BaconSize = Vector3.new(2.306, 1.495, 2.425),
					BrainSize = Vector3.new(1.20061, 0.714732, 1.20314),
					BrainRelative = CFrame.new(0.0137939, 0.452177, 0.382706, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.8986,
					JungleModelRotation = Vector3.new(180, -63.1968, 180),
					JungleModelOffset = Vector3.new(-0.0534, 0.7712, 0.4109)
				},
				Matteo = {
					Rarity = "Divine",
					CPS = "30000, 0",
					Image = "rbxassetid://94596505702479",
					BaconSize = Vector3.new(2.231, 1.54, 2.04),
					BrainSize = Vector3.new(1.37114, 0.691635, 1.31071),
					BrainRelative = CFrame.new(0, 0.688465, 0.128983, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
					JungleModelScale = 0.5094,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0654, 2.0005, 0.1334)
				},
				["Espresso Signora"] = {
					Rarity = "Divine",
					CPS = "36500, 0",
					Image = "rbxassetid://109096303756869",
					BaconSize = Vector3.new(3.335, 2.137, 3.429),
					BrainSize = Vector3.new(1.96692, 1.0421, 1.91635),
					BrainRelative = CFrame.new(0.0404053, 0.696223, 0.228691, 0.999996, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.1306,
					JungleModelRotation = Vector3.new(-180, 76.9501, 180),
					JungleModelOffset = Vector3.new(0.1276, 1.0475, 0.0826)
				},
				Alessio = {
					Rarity = "Hacked",
					CPS = "27500, 0",
					Image = "rbxassetid://91086997984600",
					BaconSize = Vector3.new(3.802, 2.529, 3.59),
					BrainSize = Vector3.new(2.23924, 1.09267, 2.05734),
					BrainRelative = CFrame.new(0, 1.41279, 0.441406, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.2695,
					JungleModelRotation = Vector3.new(0, 52.7246, 0),
					JungleModelOffset = Vector3.new(0.12, 1.8719, 0.2613)
				},
				["Tripi Tropi Tropa Tripa"] = {
					Rarity = "Hacked",
					CPS = "28000, 0",
					Image = "rbxassetid://116296196115993",
					BaconSize = Vector3.new(1.492, 1.237, 1.873),
					BrainSize = Vector3.new(0.840061, 0.530163, 0.809421),
					BrainRelative = CFrame.new(-0.00994873, 0.377834, 0.195045, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.686,
					JungleModelRotation = Vector3.new(-180, 55.7401, -180),
					JungleModelOffset = Vector3.new(0.0482, 0.6071, 0.1604)
				},
				["SWAG SODA"] = {
					Rarity = "Hacked",
					CPS = "29000, 0",
					Image = "rbxassetid://120108935941635",
					BaconSize = Vector3.new(2.684, 1.922, 2.771),
					BrainSize = Vector3.new(1.28602, 0.726874, 1.1826),
					BrainRelative = CFrame.new(0, 0.814594, 0.232521, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(-180, 88.0254, -180),
					JungleModelOffset = Vector3.new(0.0917, 1.1209, 0.149)
				},
				["Stoppo Luminino"] = {
					Rarity = "Hacked",
					CPS = "30000, 0",
					Image = "rbxassetid://72251524505994",
					BaconSize = Vector3.new(1.896, 1.23, 1.994),
					BrainSize = Vector3.new(1.07744, 0.681293, 1.07343),
					BrainRelative = CFrame.new(-0.0103455, 0.471361, 0.159096, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.6563,
					JungleModelRotation = Vector3.new(0, -66.9721, 0),
					JungleModelOffset = Vector3.new(-0.0597, 0.664, 0.191)
				},
				["Torrtuginni Dragonfrutini"] = {
					Rarity = "Hacked",
					CPS = "32000, 0",
					Image = "rbxassetid://70697866232319",
					BaconSize = Vector3.new(1.344, 0.965, 1.082),
					BrainSize = Vector3.new(0.714912, 0.285914, 0.37301),
					BrainRelative = CFrame.new(0, 0.333277, 0.0601654, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.4622,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0356, 0.4929, 0.0394)
				},
				["Tictac Sahur"] = {
					Rarity = "Hacked",
					CPS = "38000, 0",
					Image = "rbxassetid://123921983062254",
					BaconSize = Vector3.new(2.265, 1.32, 1.253),
					BrainSize = Vector3.new(0.804993, 0.45445, 0.591796),
					BrainRelative = CFrame.new(0, 0.583127, 0.124168, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.5746,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0592, 0.7503, 0.122)
				},
				["Los Primos Blue"] = {
					Rarity = "Hacked",
					CPS = "44500, 0",
					Image = "rbxassetid://110967828886077",
					BaconSize = Vector3.new(3.196, 1.844, 2.954),
					BrainSize = Vector3.new(1.48505, 0.598196, 1.15135),
					BrainRelative = CFrame.new(0.628523, 0.0160217, -0.323395, 0, 0.99985, -0.0173471, 0.998778, 0.000857086, 0.0494163, 0.0494237, -0.0173259, -0.998628),
					JungleModelScale = 1.0803,
					JungleModelRotation = Vector3.new(99.8648, 0, -90),
					JungleModelOffset = Vector3.new(0.88, -0.083, -0.3649)
				},
				["Cactus Pingu"] = {
					Rarity = "Hacked",
					CPS = "55000, 0",
					Image = "rbxassetid://103411619627632",
					BaconSize = Vector3.new(1.916, 1.424, 1.959),
					BrainSize = Vector3.new(1.13239, 0.742085, 1.28366),
					BrainRelative = CFrame.new(0.000244141, 0.589092, 0.151077, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.7925,
					JungleModelRotation = Vector3.new(180, -63.1967, 180),
					JungleModelOffset = Vector3.new(-0.0781, 0.8141, 0.1999)
				},
				["La Vacca Saturno Saturnita"] = {
					Rarity = "Hacked",
					CPS = "70000, 0",
					Image = "rbxassetid://93119742533311",
					BaconSize = Vector3.new(1.496, 1.042, 1.488),
					BrainSize = Vector3.new(0.644702, 0.399524, 0.637283),
					BrainRelative = CFrame.new(0, 0.314529, 0.346931, 1, 0, 0, 0, 0.977036, -0.213074, 0, 0.213075, 0.977034),
					JungleModelScale = 0.5066,
					JungleModelRotation = Vector3.new(-164.5501, 84.9455, -179.9998),
					JungleModelOffset = Vector3.new(0.0354, 0.4693, 0.3144)
				},
				["Agarrini La Palini"] = {
					Rarity = "Hacked",
					CPS = "90000, 0",
					Image = "rbxassetid://99100981825168",
					BaconSize = Vector3.new(2.796, 1.237, 0.991),
					BrainSize = Vector3.new(1.70712, 0.833012, 0.418313),
					BrainRelative = CFrame.new(0, 0.604991, 0.123871, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
					JungleModelScale = 0.5065,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0667, 0.7802, 0.0793)
				},
				Bottellini = {
					Rarity = "Exclusive",
					CPS = "75000, 0",
					Image = "rbxassetid://98493921875130",
					BaconSize = Vector3.new(2.639, 1.858, 2.86),
					BrainSize = Vector3.new(1.13239, 0.456139, 1.00718),
					BrainRelative = CFrame.new(0, 2.16594, 0.283249, 1, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.99985),
					JungleModelScale = 0.836,
					JungleModelRotation = Vector3.new(-180, 4.5327, 180),
					JungleModelOffset = Vector3.new(-0.002, 2.4169, 0.1922)
				},
				["Karkerkar Kurkur"] = {
					Rarity = "OG",
					CPS = "120000, 0",
					Image = "rbxassetid://89348733379073",
					BaconSize = Vector3.new(3.179, 1.32, 0.834),
					BrainSize = Vector3.new(1.08235, 0.383888, 0.262388),
					BrainRelative = CFrame.new(0, 0.550356, 0.0765686, 1, 0, 0, 0, 1, 0, 0, 0, 0.999997),
					JungleModelScale = 1.1827,
					JungleModelRotation = Vector3.new(0, 63.1966, 0),
					JungleModelOffset = Vector3.new(0.0947, -1.5684, -1.3494)
				},
				["Blackhole Goat"] = {
					Rarity = "OG",
					CPS = "125000, 0",
					Image = "rbxassetid://79276133074299",
					BaconSize = Vector3.new(1.379, 0.804, 1.379),
					BrainSize = Vector3.new(0.753339, 0.387212, 0.540838),
					BrainRelative = CFrame.new(0, 0.304257, 0.164017, 1, 0, 0, 0, 1, 0, 0, 0, 1)
				},
				["Cappuccino Clownino"] = {
					Rarity = "OG",
					CPS = "135000, 0",
					Image = "rbxassetid://81454628038027",
					BaconSize = Vector3.new(2.735, 1.4, 2.907),
					BrainSize = Vector3.new(2.55297, 1.29481, 2.37211),
					BrainRelative = CFrame.new(0, 1.46946, 0.270889, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.192,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1311, 2.0165, 0.1554)
				},
				["Compactoroni Diskaloni"] = {
					Rarity = "OG",
					CPS = "135000, 0",
					Image = "rbxassetid://87977442598860",
					BaconSize = Vector3.new(2.425, 1.32, 0.697),
					BrainSize = Vector3.new(1.28001, 0.624581, 0.209968),
					BrainRelative = CFrame.new(0.00921631, 0.0431719, -0.0421295, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.4699,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0414, 0.5963, 0.0145)
				},
				["Nuclearo Dinossauro"] = {
					Rarity = "OG",
					CPS = "190000, 0",
					Image = "rbxassetid://101278278129268",
					BaconSize = Vector3.new(2.443, 1.815, 2.498),
					BrainSize = Vector3.new(0.734223, 0.485597, 0.787588),
					BrainRelative = CFrame.new(0, 0.435951, -0.148102, 1, 0, 0, 0, 0.919749, 0.392507, 0, -0.392507, 0.919749),
					JungleModelScale = 0.7924,
					JungleModelRotation = Vector3.new(157.4184, -63.1968, 180),
					JungleModelOffset = Vector3.new(-0.0708, 0.6843, -0.2968)
				},
				["Los Nooo My Hotspotsitos"] = {
					Rarity = "Exclusive",
					CPS = "200000, 0",
					Image = "rbxassetid://92911424911254",
					SpecialBacon = {
						Bacon1 = Vector3.new(3.017, 1.957, 3.173),
						Bacon2 = Vector3.new(3.017, 1.957, 3.173),
						Bacon3 = Vector3.new(3.017, 1.957, 3.173)
					},
					BrainSize = Vector3.new(1.37007, 0.815614, 1.37295),
					BrainRelative = CFrame.new(0, 1.04266, 0.355118, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
					JungleModelScale = 1.0495,
					JungleModelRotation = Vector3.new(180, -63.1968, 180),
					JungleModelOffset = Vector3.new(-0.095, 1.5978, 0.378)
				},
				["Chillin Chilli"] = {
					Rarity = "OG",
					CPS = "220000, 0",
					Image = "rbxassetid://96622835615184",
					BaconSize = Vector3.new(2.265, 1.32, 2.266),
					BrainSize = Vector3.new(1.12885, 0.465903, 1.08761),
					BrainRelative = CFrame.new(0.00238037, 0.733936, 0.219711, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.9267,
					JungleModelRotation = Vector3.new(0, 35.5101, 0),
					JungleModelOffset = Vector3.new(0.1034, 0.864, 0.2401)
				},
				["Crazylone Pizaione"] = {
					Rarity = "OG",
					CPS = "225000, 0",
					Image = "rbxassetid://70530192315271",
					BaconSize = Vector3.new(4, 1.583, 1.515),
					BrainSize = Vector3.new(1.74036, 0.752217, 0.719631),
					BrainRelative = CFrame.new(0, 1.32458, 0.237854, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.8562,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1699, 1.605, 0.2419)
				},
				["Corn Sahur"] = {
					Rarity = "OG",
					CPS = "225000, 0",
					Image = "rbxassetid://80736745480866",
					BaconSize = Vector3.new(2.298, 1.49, 2.563),
					BrainSize = Vector3.new(1.51239, 1.38235, 1.46819),
					BrainRelative = CFrame.new(0.0308533, 0.74651, 0.260788, 1, 0, 0, 0, 0.999849, -0.0173471, 0, 0.0173471, 0.999849),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 63.1969, 0),
					JungleModelOffset = Vector3.new(0.1859, 0.8468, 0.1227)
				},
				Meowl = {
					Rarity = "OG",
					CPS = "275000, 0",
					Image = "rbxassetid://123257811507033",
					BaconSize = Vector3.new(2.874, 1.739, 2.426),
					BrainSize = Vector3.new(1.08571, 0.568586, 1.03357),
					BrainRelative = CFrame.new(0, 0.740009, 0.208649, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1371, 0.9183, 0.1639)
				},
				["Strawberry Elephant"] = {
					Rarity = "OG",
					CPS = "420000, 0",
					Image = "rbxassetid://139276568556211",
					BaconSize = Vector3.new(2.794, 2.076, 2.855),
					BrainSize = Vector3.new(1.18879, 0.671723, 1.00928),
					BrainRelative = CFrame.new(0, 0.831353, 0.141998, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(180, -63.1967, 180),
					JungleModelOffset = Vector3.new(-0.0647, 1.1921, 0.1187)
				},
				["Dragonfrutina Dolphinita"] = {
					Rarity = "Celestial",
					CPS = "475000, 0",
					Image = "rbxassetid://75227072663667",
					BaconSize = Vector3.new(1.503, 1.088, 1.4),
					BrainSize = Vector3.new(1.05345, 0.492312, 0.977374),
					BrainRelative = CFrame.new(-0.0192871, 0.355253, 0.0572357, 1, 0, 0, 0, 0.994853, 0.101328, 0, -0.101328, 0.994853),
					JungleModelScale = 0.499,
					JungleModelRotation = Vector3.new(-3.5495, 10.0834, 0),
					JungleModelOffset = Vector3.new(0.028, 0.5264, 0.136)
				},
				["Guerriro Digitale"] = {
					Rarity = "Celestial",
					CPS = "490000, 0",
					Image = "rbxassetid://135723754991512",
					BaconSize = Vector3.new(2.11, 1.184, 1.317),
					BrainSize = Vector3.new(1.54246, 0.577769, 0.574685),
					BrainRelative = CFrame.new(0.0315552, 0.517138, 0.210495, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.6027,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0962, 0.6869, 0.1796)
				},
				["Chicleteira Bicicleteira"] = {
					Rarity = "Celestial",
					CPS = "500000, 0",
					Image = "rbxassetid://135748283315148",
					BaconSize = Vector3.new(1.753, 1.292, 1.703),
					BrainSize = Vector3.new(0.844679, 0.452408, 0.862391),
					BrainRelative = CFrame.new(0, 0.562741, 0.19603, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.5709,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0382, 0.7683, 0.1658)
				},
				["Pot Hotspot"] = {
					Rarity = "Celestial",
					CPS = "525000, 0",
					Image = "rbxassetid://122447804258070",
					BaconSize = Vector3.new(1.626, 1.039, 1.119),
					BrainSize = Vector3.new(0.82011, 0.437445, 0.616266),
					BrainRelative = CFrame.new(0, 0.508428, -0.000640869, 0.999999, -1.75613e-06, 0.00126213, 0, 0.999999, 0.00126213, -0.00126213, -0.00126213, 0.999998),
					JungleModelScale = 0.5825,
					JungleModelRotation = Vector3.new(-0.0725, 63.2691, 0.0002),
					JungleModelOffset = Vector3.new(0.0514, 0.9878, 0.1449)
				},
				["Krupuk Pagi Pagi"] = {
					Rarity = "Celestial",
					CPS = "540000, 0",
					Image = "rbxassetid://92163821312071",
					BaconSize = Vector3.new(2.732, 1.786, 1.183),
					BrainSize = Vector3.new(2.32166, 0.873292, 0.900287),
					BrainRelative = CFrame.new(0, 0.367566, 0.172562, 1, 0, 0, 0, 0.999964, -0.00847563, 0, 0.00847563, 0.999964),
					JungleModelScale = 0.5583,
					JungleModelRotation = Vector3.new(0.4856, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0981, 0.8232, 0.1611)
				},
				["Beluga Beluga"] = {
					Rarity = "Celestial",
					CPS = "575000, 0",
					Image = "rbxassetid://83715370946953",
					BaconSize = Vector3.new(2.633, 1.836, 2.548),
					BrainSize = Vector3.new(1.33522, 0.597653, 1.31985),
					BrainRelative = CFrame.new(0.0252075, 0.693729, 0.228729, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(179.9999, 87.3418, -179.9999),
					JungleModelOffset = Vector3.new(0.0946, 0.9801, 0.2079)
				},
				Tralaledon = {
					Rarity = "Celestial",
					CPS = "625000, 0",
					Image = "rbxassetid://84080914496805",
					BaconSize = Vector3.new(2.237, 1.286, 2.094),
					BrainSize = Vector3.new(0.940057, 0.398252, 0.741662),
					BrainRelative = CFrame.new(-0.0155029, 0.394892, -0.175354, 1, 0, 0, 0, 0.98883, 0.14905, 0, -0.14905, 0.98883),
					JungleModelScale = 0.7886,
					JungleModelRotation = Vector3.new(168.2871, 63.6485, -180),
					JungleModelOffset = Vector3.new(0.0301, 0.6899, -0.3155)
				},
				["Anpali Babel"] = {
					Rarity = "Celestial",
					CPS = "750000, 0",
					Image = "rbxassetid://119853900857283",
					BaconSize = Vector3.new(3.598, 2.203, 3.058),
					BrainSize = Vector3.new(2.184, 0.626543, 1.42844),
					BrainRelative = CFrame.new(0.045105, 0.792632, 0.350632, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.0644,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.1596, 1.087, 0.2646)
				},
				["Los Primos"] = {
					Rarity = "Celestial",
					CPS = "800000, 0",
					Image = "rbxassetid://118645174803168",
					BaconSize = Vector3.new(2.6, 1.4, 2.5),
					BrainSize = Vector3.new(1.69837, 0.553528, 1.11357),
					BrainRelative = CFrame.new(0, 0.481956, 0.22451, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.805,
					JungleModelRotation = Vector3.new(180, -40.6967, 180),
					JungleModelOffset = Vector3.new(-0.0105, 0.7375, 0.2468)
				},
				["Ketchuru Matsuru"] = {
					Rarity = "Exclusive",
					CPS = "800000, 0",
					Image = "rbxassetid://115906134809606",
					SpecialBacon = {
						Bacon1 = Vector3.new(3.093, 1.49, 2.563),
						Bacon2 = Vector3.new(2.703, 1.696, 2.521)
					},
					BrainSize = Vector3.new(2.15645, 1.07331, 1.85298),
					BrainRelative = CFrame.new(0.0317383, 0.648796, 0.30864, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(180, -39.0172, 180),
					JungleModelOffset = Vector3.new(-0.0998, 3.0492, 0.2632)
				},
				["Mastodontico Telepiedone"] = {
					Rarity = "Celestial",
					CPS = "850000, 0",
					Image = "rbxassetid://88270888447884",
					BaconSize = Vector3.new(3.994, 1.739, 2.446),
					BrainSize = Vector3.new(1.05323, 0.561792, 0.791445),
					BrainRelative = CFrame.new(0, 0.651345, 0.166229, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.084,
					JungleModelRotation = Vector3.new(0, 70.7699, 0),
					JungleModelOffset = Vector3.new(0.0828, 0.9712, 0.1381)
				},
				["Espresso Shockantoni"] = {
					Rarity = "Eternal",
					CPS = "1000000, 0",
					Image = "rbxassetid://86931409942918",
					BaconSize = Vector3.new(3.6, 3, 6),
					BrainSize = Vector3.new(3.37569, 2.09459, 3.36314),
					BrainRelative = CFrame.new(0.000793457, 1.39419, 0.649872, 1, 0, 0, 0, 0.99985, -0.0173473, 0, 0.0173473, 0.99985),
					JungleModelScale = 2.0951,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.2266, 1.7652, 0.5147)
				},
				["Ketupat Kepat"] = {
					Rarity = "Eternal",
					CPS = "1250000, 0",
					Image = "rbxassetid://94483582151513",
					BaconSize = Vector3.new(2.714, 1.739, 1.441),
					BrainSize = Vector3.new(1.71321, 0.732961, 0.599362),
					BrainRelative = CFrame.new(0.0283813, 0.496277, 0.0870361, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7351,
					JungleModelRotation = Vector3.new(0, 70.9847, 0),
					JungleModelOffset = Vector3.new(0.0305, 1.3702, 0.2103)
				},
				["Professora 67"] = {
					Rarity = "Eternal",
					CPS = "1400000, 0",
					Image = "rbxassetid://114094456812362",
					BaconSize = Vector3.new(4.8, 2, 2),
					BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
					BrainRelative = CFrame.new(0.0370483, 1.11802, 0.0944672, 0.999996, 0, 0, 0, 0.999846, -0.0173473, 0, 0.0173473, 0.99985),
					JungleModelScale = 1.157,
					JungleModelRotation = Vector3.new(0, 63.1963, 0),
					JungleModelOffset = Vector3.new(0.0966, 1.6008, 0.1564)
				},
				["Astro Tim"] = {
					Rarity = "Eternal",
					CPS = "1500000, 0",
					Image = "rbxassetid://96942169425973",
					BaconSize = Vector3.new(2, 1.4, 2.2),
					BrainSize = Vector3.new(0.886322, 0.586192, 0.708164),
					BrainRelative = CFrame.new(0.01297, 0.306839, 0.0632706, 1, 0, 0, 0, 0.999968, 0.00801402, 0, -0.00801402, 0.999968),
					JungleModelScale = 0.5896,
					JungleModelRotation = Vector3.new(0, 69.8731, 0),
					JungleModelOffset = Vector3.new(0.0533, 0.5636, 0.0372)
				},
				Dumbelloni = {
					Rarity = "Eternal",
					CPS = "1750000, 0",
					Image = "rbxassetid://91363012358278",
					BaconSize = Vector3.new(2.2, 2, 3.8),
					BrainSize = Vector3.new(1.26632, 0.786014, 1.23389),
					BrainRelative = CFrame.new(-0.0502625, 1.03085, 0.319016, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0424, 1.3016, 0.3208)
				},
				["Baba Yaga"] = {
					Rarity = "Eternal",
					CPS = "2000000, 0",
					Image = "rbxassetid://123674526631914",
					BaconSize = Vector3.new(1.6, 1, 2),
					BrainSize = Vector3.new(0.855164, 0.344471, 0.663004),
					BrainRelative = CFrame.new(0, 0.366631, 0.0172958, 0.999999, 0, 0, 0, 0.999848, -0.0173471, 0, 0.0173471, 0.99985),
					JungleModelScale = 0.4532,
					JungleModelRotation = Vector3.new(0, 63.1966, 0),
					JungleModelOffset = Vector3.new(0.0702, 0.5104, -0.0359)
				},
				["Don Tiramisotto"] = {
					Rarity = "Eternal",
					CPS = "2250000, 0",
					Image = "rbxassetid://72947839498702",
					BaconSize = Vector3.new(2.2, 1.8, 4),
					BrainSize = Vector3.new(2.3177, 1.23148, 2.44957),
					BrainRelative = CFrame.new(0, 0.958533, 0.242676, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.2892,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1118, 1.3103, 0.1024)
				},
				Kicky = {
					Rarity = "Eternal",
					CPS = "2500000, 0",
					Image = "rbxassetid://130504418378865",
					BaconSize = Vector3.new(4, 2.2, 3.8),
					BrainSize = Vector3.new(1.26587, 0.715485, 1.16407),
					BrainRelative = CFrame.new(0, 0.740039, 0.304482, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.4505,
					JungleModelRotation = Vector3.new(0, -9.6834, 0),
					JungleModelOffset = Vector3.new(0.166, 0.8388, 0.2809)
				},
				["Smelloni Papayoni"] = {
					Rarity = "Eternal",
					CPS = "2750000, 0",
					Image = "rbxassetid://114366151631331",
					BaconSize = Vector3.new(2.2, 1.8, 4),
					BrainSize = Vector3.new(1.34755, 0.621911, 1.17056),
					BrainRelative = CFrame.new(0, 1.06795, 0.151604, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.9339,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.1199, 1.3794, 0.1802)
				},
				["Barbelloni Gymrattoni"] = {
					Rarity = "Eternal",
					CPS = "3000000, 0",
					Image = "rbxassetid://132724438371001",
					BaconSize = Vector3.new(1.8, 1.8, 3.6),
					BrainSize = Vector3.new(1.17539, 0.742272, 1.26088),
					BrainRelative = CFrame.new(0, 0.925953, 0.329018, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985)
				},
				["Dribbloni Spaghetti"] = {
					Rarity = "Abyssal",
					CPS = "1.3, 7",
					Image = "rbxassetid://85384883468476",
					BaconSize = Vector3.new(1.607, 1.409, 3.115),
					BrainSize = Vector3.new(0.815, 0.415, 0.864),
					BrainRelative = CFrame.new(-0.026855, 1.930862, 0.26358, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.762,
					JungleModelRotation = Vector3.new(0, 72.8598, 0),
					JungleModelOffset = Vector3.new(0.016, 2.2122, 0.302)
				},
				["Coinator Baconator"] = {
					Rarity = "Abyssal",
					CPS = "6500000, 0",
					Image = "rbxassetid://97991569936421",
					BaconSize = Vector3.new(2.645, 2.32, 5.128),
					BrainSize = Vector3.new(2.119, 0.948, 2.129),
					BrainRelative = CFrame.new(0, 1.076244, 0.535889, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.3114,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.149, 1.7816, 0.3402)
				},
				["Lucky Fella"] = {
					Rarity = "Abyssal",
					CPS = "5000000, 0",
					Image = "rbxassetid://105689166037549",
					BaconSize = Vector3.new(1.982, 1.739, 3.843),
					BrainSize = Vector3.new(1.785, 0.701, 1.705),
					BrainRelative = CFrame.new(0, 0.982384, 0.319511, 1, 0, 0, 0, 0.999998, 0, 0, 0, 0.999998),
					JungleModelScale = 1.2989,
					JungleModelRotation = Vector3.new(0, 28.0142, 0),
					JungleModelOffset = Vector3.new(0.2081, 1.3441, 0.3217)
				},
				["Pulcino Pistoletti"] = {
					Rarity = "Abyssal",
					CPS = "1.8, 7",
					Image = "rbxassetid://130111397228984",
					BaconSize = Vector3.new(1.533, 1.274, 2.674),
					BrainSize = Vector3.new(1.217, 0.62, 1.195),
					BrainRelative = CFrame.new(0, 0.490501, 0.171623, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.6643,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0.0773, 0.7814, 0.1133)
				},
				["Divinello Starblock"] = {
					Rarity = "Abyssal",
					CPS = "1.5, 7",
					Image = "rbxassetid://94423483770295",
					BaconSize = Vector3.new(2.102, 1.611, 1.853),
					BrainSize = Vector3.new(2.831, 0.94, 0.547),
					BrainRelative = CFrame.new(0, 1.22184, 0.284676, 1, 0, 0, 0, 1, 0, 0, 0, 0.999999),
					JungleModelScale = 0.6699,
					JungleModelRotation = Vector3.new(-90, -87.7448, 0),
					JungleModelOffset = Vector3.new(-0.0083, 1.0875, -0.3235)
				},
				Cordraculo = {
					Rarity = "Abyssal",
					CPS = "10000000, 0",
					Image = "rbxassetid://92303473870544",
					BaconSize = Vector3.new(1.229, 1, 2.189),
					BrainSize = Vector3.new(0.848048, 0.431914, 0.810255),
					BrainRelative = CFrame.new(0.00041008, 0.506024, 0.27301, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.5525,
					JungleModelRotation = Vector3.new(0, 5.625, 0),
					JungleModelOffset = Vector3.new(0.0491, 0.7304, 0.1943)
				},
				["Harpini Goosini"] = {
					Rarity = "Abyssal",
					CPS = "11250000, 0",
					Image = "rbxassetid://99649666185124",
					BaconSize = Vector3.new(0.73, 0.594, 1.315),
					BrainSize = Vector3.new(0.535938, 0.272955, 0.512054),
					BrainRelative = CFrame.new(0.00379753, 0.304279, 0.251757, 1, 0, 0, 0, 0.998968, 0.0454246, 0, -0.0454246, 0.998968),
					JungleModelScale = 0.3469,
					JungleModelRotation = Vector3.new(-1.6343, 0, 0),
					JungleModelOffset = Vector3.new(0.0196, 0.4419, 0.1501)
				},
				OctoDJ = {
					Rarity = "Abyssal",
					CPS = "2.85, 7",
					Image = "rbxassetid://85720725050272",
					BaconSize = Vector3.new(2, 1.628, 3.563),
					BrainSize = Vector3.new(1.78545, 1.09772, 1.70588),
					BrainRelative = CFrame.new(0.0392799, 0.856257, 0.434803, 1, -0.0027263, 0, 0.0027263, 0.995185, -0.0979791, 0, 0.0979791, 0.995188),
					JungleModelScale = 0.9897,
					JungleModelRotation = Vector3.new(5.6228, 0.0077, 0.157),
					JungleModelOffset = Vector3.new(0.1199, 1.2195, 0.4328)
				},
				Tubafante = {
					Rarity = "Abyssal",
					CPS = "2.6, 7",
					Image = "rbxassetid://115400263927554",
					BaconSize = Vector3.new(2.143, 1.58, 3.247),
					BrainSize = Vector3.new(1.69466, 0.72972, 1.54666),
					BrainRelative = CFrame.new(0.00041199, 0.867444, 0.290943, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.7682,
					JungleModelRotation = Vector3.new(0, 50.625, 0),
					JungleModelOffset = Vector3.new(0.1713, 1.2124, 0.3758)
				},
				["Turtinella Melodica"] = {
					Rarity = "Abyssal",
					CPS = "3.1, 7",
					Image = "rbxassetid://133586655526127",
					BaconSize = Vector3.new(1.229, 1, 2.189),
					BrainSize = Vector3.new(1.12594, 0.7126, 1.20181),
					BrainRelative = CFrame.new(0.0446777, 0.275754, 0.263287, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 0.5869,
					JungleModelRotation = Vector3.new(0, 0, 0),
					JungleModelOffset = Vector3.new(0.0964, 0.6225, 0.2157)
				},
				["Dolla Dolla Bill"] = {
					Rarity = "Abyssal",
					CPS = "1.7, 7",
					Image = "rbxassetid://107220723315987",
					BaconSize = Vector3.new(1.562, 1.38, 1.761),
					BrainSize = Vector3.new(1.406872, 0.726364, 1.362633),
					BrainRelative = CFrame.new(0.121964, 1.362638, 0.202911, 0.986417, 0.029016, -0.161679, -0.008283, 0.991809, 0.127461, 0.164053, -0.12439, 0.978577),
					JungleModelScale = 1.1848,
					JungleModelRotation = Vector3.new(-11.5591, -89.6054, -91.965),
					JungleModelOffset = Vector3.new(-0.0895, -0.171, 1.0965)
				},
				["Los Computerinis"] = {
					Rarity = "Abyssal",
					CPS = "1.75, 7",
					Image = "rbxassetid://107303915867631",
					SpecialBacon = {
						Bacon1 = Vector3.new(1.989, 1.68, 3.561),
						Bacon2 = Vector3.new(1.989, 1.68, 3.561),
						Bacon3 = Vector3.new(1.989, 1.68, 3.561)
					},
					BrainSize = Vector3.new(1.575778, 0.80255, 1.505554),
					BrainRelative = CFrame.new(0, 1.030737, 0.300003, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.1848,
					JungleModelRotation = Vector3.new(0, 78.75, 0),
					JungleModelOffset = Vector3.new(0.0934, 1.0886, 0.35)
				},
				["Gorillone Formaggioso"] = {
					Rarity = "Cosmic",
					CPS = "2.5, 7",
					Image = "rbxassetid://118145980386705",
					BaconSize = Vector3.new(1.562, 1.68, 3.561),
					BrainSize = Vector3.new(1.635493, 1.50255, 1.518343),
					BrainRelative = CFrame.new(0.013748, 1.038313, 0.387573, 0.999603, 0.005661, 0.027618, -0.002764, 0.99459, -0.103839, -0.028056, 0.103721, 0.994211),
					JungleModelScale = 1.1848,
					JungleModelRotation = Vector3.new(1.3161, 80.4163, 28.3159),
					JungleModelOffset = Vector3.new(0.1769, 0.64, 1.1718)
				},
				["Hot Dawg"] = {
					Rarity = "Cosmic",
					CPS = "2.5, 7",
					Image = "rbxassetid://86591070634305",
					BaconSize = Vector3.new(1.989, 1.68, 3.561),
					BrainSize = Vector3.new(1.554433, 0.80255, 1.505554),
					BrainRelative = CFrame.new(0.042702, 0.90509, 0.090103, 1, 0, 0, 0, 0.997627, 0.06886, 0, -0.06886, 0.997627),
					JungleModelScale = 1.1848,
					JungleModelRotation = Vector3.new(3.3032, 117.8558, -3.0386),
					JungleModelOffset = Vector3.new(0.1382, 1.0568, -0.1266)
				},
				Triregnus = {
					Rarity = "Cosmic",
					CPS = "2.75, 7",
					Image = "rbxassetid://138113036157905",
					BaconSize = Vector3.new(1.338, 1.206, 2.258),
					BrainSize = Vector3.new(1.269, 0.927, 1.069),
					BrainRelative = CFrame.new(0.0408172607, 0.577112198, 0.176239014, 0.999602556, -0.00225990359, 0.0281016137, 4.30271029e-07, 0.996783257, 0.0801449493, -0.0281923413, -0.0801130533, 0.996387124),
					JungleModelScale = 1.101,
					JungleModelRotation = Vector3.new(0, -33.75, 0),
					JungleModelOffset = Vector3.new(0.255, 0.915, 0.042)
				},
				Rockokoko = {
					Rarity = "Cosmic",
					CPS = "2.75, 7",
					Image = "rbxassetid://109901800979362",
					BaconSize = Vector3.new(0.541, 0.861, 1.722),
					BrainSize = Vector3.new(0.575778, 1, 0.814467),
					BrainRelative = CFrame.new(0, 0.66308, -0.039932, 1, 0, 0, 0, 0.995185, 0.098016, 0, -0.098016, 0.995185),
					JungleModelScale = 0.5724,
					JungleModelRotation = Vector3.new(-5.5165, -11.303, 1.1008),
					JungleModelOffset = Vector3.new(0.0373, 0.6012, -0.0177)
				},
				["Pinecolo Gangsta"] = {
					Rarity = "Cosmic",
					CPS = "2.75, 7",
					Image = "rbxassetid://120178893850833",
					BaconSize = Vector3.new(3.662, 3.842, 5.873),
					BrainSize = Vector3.new(1.941806, 1.00255, 1.880747),
					BrainRelative = CFrame.new(6.1e-05, 2.686428, 0.308777, 1, 0, 0.000199, 0, 0.999801, 0.019931, -0.000199, -0.019931, 0.999801),
					JungleModelScale = 1.5169,
					JungleModelRotation = Vector3.new(-0.7245, 50.642, -0.8828),
					JungleModelOffset = Vector3.new(0.1435, 2.97, 0.4255)
				},
				["Test Test Test Sahur"] = {
					Rarity = "Cosmic",
					CPS = "3, 7",
					Image = "rbxassetid://77698797042116",
					BaconSize = Vector3.new(2.286, 2.061, 3.858),
					BrainSize = Vector3.new(2.8, 1.445732, 2.712142),
					BrainRelative = CFrame.new(0.0646820068, 0.929662704, 0.448577881, 1, -4.1984201e-08, 1.0325931e-06, 9.99745495e-08, 0.998418152, -0.0562237352, -1.028611e-06, 0.0562237352, 0.998418212),
					JungleModelScale = 1.442,
					JungleModelRotation = Vector3.new(0, -33.75, 0),
					JungleModelOffset = Vector3.new(0.312, 1.322, 0.09)
				},
				["Deer Misterioso"] = {
					Rarity = "Cosmic",
					CPS = "3, 7",
					Image = "rbxassetid://73976727690758",
					BaconSize = Vector3.new(0.876, 0.919, 1.605),
					BrainSize = Vector3.new(0.584721, 0.551446, 0.77215),
					BrainRelative = CFrame.new(0, 0.467312, 0.199051, 1, 0, 0, 0, 0.995185, 0.098017, 0, -0.098017, 0.995185),
					JungleModelScale = 0.753,
					JungleModelRotation = Vector3.new(0, 146.2499, 0),
					JungleModelOffset = Vector3.new(-0.0565, 0.6337, 0)
				},
				["Aswang Sahur"] = {
					Rarity = "Cosmic",
					CPS = "3.25, 7",
					Image = "rbxassetid://106771825918962",
					BaconSize = Vector3.new(1.862, 1.68, 2.861),
					BrainSize = Vector3.new(2.8, 1.445732, 2.712142),
					BrainRelative = CFrame.new(0.072281, 1.480465, 0.31395, 0.999568, 0.011287, 0.027152, -0.009108, 0.996826, -0.079093, -0.027958, 0.078812, 0.996498),
					JungleModelScale = 1.6165,
					JungleModelRotation = Vector3.new(1.618, 80.4036, 5.4685),
					JungleModelOffset = Vector3.new(0.2369, 1.7491, 0.2696)
				},
				["Moderrino Baninino"] = {
					Rarity = "Cosmic",
					CPS = "9.5, 7",
					Image = "rbxassetid://127648446931275",
					BaconSize = Vector3.new(1.562, 1.58, 3.061),
					BrainSize = Vector3.new(1.554433, 0.80255, 1.505554),
					BrainRelative = CFrame.new(0.010162, 0.907887, 0.273056, 0.999603, 0.002446, 0.028086, -0.002764, 0.999933, 0.01128, -0.028057, -0.011353, 0.999542),
					JungleModelScale = 1.1848,
					JungleModelRotation = Vector3.new(-2.8135, 35.4135, -2.0726),
					JungleModelOffset = Vector3.new(0.1581, 1.3073, 0.1921)
				},
				Moggatron = {
					Rarity = "Cosmic",
					CPS = "1.05, 8",
					Image = "rbxassetid://111443123617420",
					BaconSize = Vector3.new(1.711, 1.478, 3.121),
					BrainSize = Vector3.new(1.675778, 1.4, 1.614467),
					BrainRelative = CFrame.new(0, 1.124265, 0.25, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 1.2697,
					JungleModelRotation = Vector3.new(0, 45, 0),
					JungleModelOffset = Vector3.new(0.2243, 1.3996, 0.1624)
				},
				Kerbaros = {
					Rarity = "Cosmic",
					CPS = "1.15, 8",
					Image = "rbxassetid://102957347378491",
					SpecialBacon = {
						Bacon1 = Vector3.new(2.138, 1.928, 3.608),
						Bacon2 = Vector3.new(2.138, 1.928, 3.608),
						Bacon3 = Vector3.new(2.138, 1.928, 3.608)
					},
					BrainSize = Vector3.new(1.961, 1.427, 1.82),
					BrainRelative = CFrame.new(0.0302429199, 1.23227358, 0.162475586, 0.999939978, -0.0106726978, 0.00250532851, 0.0107125454, 0.999807119, -0.0164703354, -0.0023290622, 0.0164962169, 0.9998613),
					JungleModelScale = 1.242,
					JungleModelRotation = Vector3.new(0, 0, 0),
					JungleModelOffset = Vector3.new(0.328, 0.956, -0.045)
				},
				["Kingston Bass"] = {
					Rarity = "Omega",
					CPS = "5, 8",
					Image = "rbxassetid://109946727918603",
					BaconSize = Vector3.new(2.2, 1.5, 1.95),
					BrainSize = Vector3.new(0.891, 0.503, 0.784),
					BrainRelative = CFrame.new(0, 0.54, 0.1232, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 0.78,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.84, 0.088)
				},
				Meowcaroni = {
					Rarity = "Omega",
					CPS = "4, 8",
					Image = "rbxassetid://84422740165123",
					BaconSize = Vector3.new(3.41, 2.325, 2.2),
					BrainSize = Vector3.new(1.535, 0.867, 1.35),
					BrainRelative = CFrame.new(0, 0.93, 0.154, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1.2106,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.2788, 0.11)
				},
				Tacoledon = {
					Rarity = "Omega",
					CPS = "3.5, 8",
					Image = "rbxassetid://78530559422059",
					BaconSize = Vector3.new(2.53, 1.725, 4.4),
					BrainSize = Vector3.new(1.138, 0.643, 1.002),
					BrainRelative = CFrame.new(0, 0.69, 0.308, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 0.8981,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.9488, 0.22)
				},
				["Duck Duck Chessini"] = {
					Rarity = "Omega",
					CPS = "1.25, 8",
					Image = "rbxassetid://98110493645380",
					BaconSize = Vector3.new(1.815, 1.237, 1.43),
					BrainSize = Vector3.new(0.817, 0.461, 0.719),
					BrainRelative = CFrame.new(0, 0.4948, 0.1001, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 0.6443,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.6804, 0.0715)
				},
				["Dancing Cat"] = {
					Rarity = "Omega",
					CPS = "1.2, 8",
					Image = "rbxassetid://94325926686405",
					BaconSize = Vector3.new(4.4, 3, 3.355),
					BrainSize = Vector3.new(1.98, 1.119, 1.742),
					BrainRelative = CFrame.new(0, 1.2, 0.2349, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1.562,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.65, 0.1678)
				},
				["Gangster Sekolah"] = {
					Rarity = "Omega",
					CPS = "1.1, 8",
					Image = "rbxassetid://103365073459075",
					BaconSize = Vector3.new(3.3, 2.25, 2.97),
					BrainSize = Vector3.new(1.485, 0.839, 1.307),
					BrainRelative = CFrame.new(0, 0.9, 0.2079, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1.1715,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.2375, 0.1485)
				},
				["Bone Cabe"] = {
					Rarity = "Omega",
					CPS = "1, 8",
					Image = "rbxassetid://113658789407169",
					BaconSize = Vector3.new(1.54, 1.05, 1.485),
					BrainSize = Vector3.new(0.693, 0.392, 0.61),
					BrainRelative = CFrame.new(0, 0.42, 0.104, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 0.5467,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5775, 0.0743)
				},
				Imparino = {
					Rarity = "Omega",
					CPS = "9.25, 7",
					Image = "rbxassetid://114162710906334",
					BaconSize = Vector3.new(4.4, 3, 2.09),
					BrainSize = Vector3.new(1.98, 1.119, 1.742),
					BrainRelative = CFrame.new(0, 1.2, 0.1463, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1.562,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.65, 0.1045)
				},
				["Sumo Frog"] = {
					Rarity = "Omega",
					CPS = "8.5, 7",
					Image = "rbxassetid://129454650054514",
					BaconSize = Vector3.new(1.43, 0.975, 1.54),
					BrainSize = Vector3.new(0.643, 0.364, 0.566),
					BrainRelative = CFrame.new(0, 0.39, 0.1078, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 0.5076,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5363, 0.077)
				},
				["Gogo Gaga"] = {
					Rarity = "Omega",
					CPS = "7.75, 7",
					Image = "rbxassetid://78018462890366",
					BaconSize = Vector3.new(3.3, 2.25, 2.97),
					BrainSize = Vector3.new(1.485, 0.839, 1.307),
					BrainRelative = CFrame.new(0, 0.9, 0.2079, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1.1715,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.2375, 0.1485)
				},
				OctoDog = {
					Rarity = "Omega",
					CPS = "7, 7",
					Image = "rbxassetid://109287691287177",
					BaconSize = Vector3.new(4.29, 2.925, 3.135),
					BrainSize = Vector3.new(1.931, 1.091, 1.699),
					BrainRelative = CFrame.new(0, 1.17, 0.2195, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 1.523,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.6088, 0.1568)
				},
				["Scorpioni Disco"] = {
					Rarity = "Omega",
					CPS = "6.5, 7",
					Image = "rbxassetid://80130255925515",
					BaconSize = Vector3.new(2.4, 1.65, 2.4),
					BrainSize = Vector3.new(1.44, 0.814, 1.267),
					BrainRelative = CFrame.new(0, 0.88, 0.224, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
					JungleModelScale = 0.85,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 1.3, 0.16)
				},
				["Click Clack Lampadina"] = {
					Rarity = "Omega+",
					CPS = "5.75, 8",
					Image = "rbxassetid://83957054564228",
					BaconSize = Vector3.new(1.35, 1.013, 1.35),
					BrainSize = Vector3.new(0.837, 0.432, 0.783),
					BrainRelative = CFrame.new(0, 0.13, 0),
					JungleModelScale = 0.4402,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.3962, 0)
				},
				["Piangi Piangi Cipollina"] = {
					Rarity = "Omega+",
					CPS = "6.25, 8",
					Image = "rbxassetid://82923118884295",
					BaconSize = Vector3.new(1.05, 0.675, 0.9),
					BrainSize = Vector3.new(0.651, 0.336, 0.522),
					BrainRelative = CFrame.new(0, 0.101, 0),
					JungleModelScale = 0.4,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.36, 0)
				},
				["Gommolino Leopardino"] = {
					Rarity = "Omega+",
					CPS = "7, 8",
					Image = "rbxassetid://97491424713215",
					BaconSize = Vector3.new(2.7, 1.125, 1.5),
					BrainSize = Vector3.new(1.674, 0.864, 0.87),
					BrainRelative = CFrame.new(0, 0.259, 0),
					JungleModelScale = 0.8804,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7924, 0)
				},
				["Sfrigo Sfrigo Rospone"] = {
					Rarity = "Apex",
					CPS = "4, 8",
					Image = "rbxassetid://83080359630356",
					BaconSize = Vector3.new(1.8, 1.35, 2.7),
					BrainSize = Vector3.new(1.116, 0.576, 1.566),
					BrainRelative = CFrame.new(0, 0.173, 0),
					JungleModelScale = 0.587,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5283, 0)
				},
				["Scarabotta Pagnotta"] = {
					Rarity = "Apex",
					CPS = "4.5, 8",
					Image = "rbxassetid://132166713622071",
					BaconSize = Vector3.new(2.25, 1.688, 3.2),
					BrainSize = Vector3.new(1.395, 0.72, 1.856),
					BrainRelative = CFrame.new(0, 0.216, 0),
					JungleModelScale = 0.7337,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.6603, 0)
				},
				["Burrito Facocerito"] = {
					Rarity = "Apex",
					CPS = "5, 8",
					Image = "rbxassetid://81128706770549",
					BaconSize = Vector3.new(2.4, 1.8, 3),
					BrainSize = Vector3.new(1.488, 0.768, 1.74),
					BrainRelative = CFrame.new(0, 0.23, 0),
					JungleModelScale = 0.7826,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7043, 0)
				},
				["Piranhini Pistacchini"] = {
					Rarity = "Apex",
					CPS = "5.5, 8",
					Image = "rbxassetid://113314659388705",
					BaconSize = Vector3.new(2.55, 1.912, 3.2),
					BrainSize = Vector3.new(1.581, 0.816, 1.856),
					BrainRelative = CFrame.new(0, 0.245, 0),
					JungleModelScale = 0.8315,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7484, 0)
				},
				["Puff Puff Matitone"] = {
					Rarity = "Apex",
					CPS = "6, 8",
					Image = "rbxassetid://96160206520426",
					BaconSize = Vector3.new(0.9, 0.675, 2.1),
					BrainSize = Vector3.new(0.558, 0.288, 1.218),
					BrainRelative = CFrame.new(0, 0.086, 0),
					JungleModelScale = 0.4,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.36, 0)
				},
				["Lento Lento Bradipo"] = {
					Rarity = "Apex",
					CPS = "6.5, 8",
					Image = "rbxassetid://72347272742220",
					BaconSize = Vector3.new(2.55, 1.35, 1.8),
					BrainSize = Vector3.new(1.581, 0.816, 1.044),
					BrainRelative = CFrame.new(0, 0.245, 0),
					JungleModelScale = 0.8315,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7484, 0)
				},
				["Foca Foca Fragolina"] = {
					Rarity = "Apex",
					CPS = "8, 8",
					Image = "rbxassetid://95114757579460",
					BaconSize = Vector3.new(3, 1.688, 2.25),
					BrainSize = Vector3.new(1.86, 0.96, 1.305),
					BrainRelative = CFrame.new(0, 0.288, 0),
					JungleModelScale = 0.9783,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.8804, 0)
				},
				["Svita Svita Donnola"] = {
					Rarity = "Apex",
					CPS = "9, 8",
					Image = "rbxassetid://99374927882101",
					BaconSize = Vector3.new(1.95, 1.013, 1.35),
					BrainSize = Vector3.new(1.209, 0.624, 0.783),
					BrainRelative = CFrame.new(0, 0.187, 0),
					JungleModelScale = 0.6359,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5723, 0)
				},
				["Mamma Mia Pellicano"] = {
					Rarity = "Apex",
					CPS = "4, 9",
					Image = "rbxassetid://127651847081361",
					BaconSize = Vector3.new(1.35, 1.013, 1.95),
					BrainSize = Vector3.new(0.837, 0.432, 1.131),
					BrainRelative = CFrame.new(0, 0.13, 0),
					JungleModelScale = 0.4402,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.3962, 0)
				},
				["Cocomerino Cinghialino"] = {
					Rarity = "Apex",
					CPS = "5, 9",
					Image = "rbxassetid://109283037921481",
					BaconSize = Vector3.new(2.25, 1.688, 3),
					BrainSize = Vector3.new(1.395, 0.72, 1.74),
					BrainRelative = CFrame.new(0, 0.216, 0),
					JungleModelScale = 0.7337,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.6603, 0)
				},
				["Pok Pok Ragnone"] = {
					Rarity = "Apex",
					CPS = "6, 9",
					Image = "rbxassetid://109779903232796",
					BaconSize = Vector3.new(2.55, 1.8, 2.4),
					BrainSize = Vector3.new(1.581, 0.816, 1.392),
					BrainRelative = CFrame.new(0, 0.245, 0),
					JungleModelScale = 0.8315,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7484, 0)
				},
				["Lanternino Lemurino"] = {
					Rarity = "Paradox",
					CPS = "2.5, 9",
					Image = "rbxassetid://72165863618088",
					BaconSize = Vector3.new(2.85, 1.125, 1.5),
					BrainSize = Vector3.new(1.767, 0.912, 0.87),
					BrainRelative = CFrame.new(0, 0.274, 0),
					JungleModelScale = 0.9293,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.8364, 0)
				},
				["Broccolini Bufalini"] = {
					Rarity = "Paradox",
					CPS = "2.75, 9",
					Image = "rbxassetid://137079163350882",
					BaconSize = Vector3.new(3, 2.25, 3.2),
					BrainSize = Vector3.new(1.86, 0.96, 1.856),
					BrainRelative = CFrame.new(0, 0.288, 0),
					JungleModelScale = 0.9783,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.8804, 0)
				},
				["Gnocchi Gnocchi Dragone"] = {
					Rarity = "Paradox",
					CPS = "3, 9",
					Image = "rbxassetid://108364962329615",
					BaconSize = Vector3.new(3, 2.25, 3.2),
					BrainSize = Vector3.new(1.86, 0.96, 1.856),
					BrainRelative = CFrame.new(0, 0.288, 0),
					JungleModelScale = 0.9783,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.8804, 0)
				},
				["Pa Pa Pa Piccione"] = {
					Rarity = "Paradox",
					CPS = "3.25, 9",
					Image = "rbxassetid://115925638664852",
					BaconSize = Vector3.new(1.2, 0.9, 1.65),
					BrainSize = Vector3.new(0.744, 0.384, 0.957),
					BrainRelative = CFrame.new(0, 0.115, 0),
					JungleModelScale = 0.4,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.36, 0)
				},
				["Arietino Radiolino"] = {
					Rarity = "Paradox",
					CPS = "3.5, 9",
					Image = "rbxassetid://134131629014972",
					BaconSize = Vector3.new(2.4, 1.688, 2.25),
					BrainSize = Vector3.new(1.488, 0.768, 1.305),
					BrainRelative = CFrame.new(0, 0.23, 0),
					JungleModelScale = 0.7826,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7043, 0)
				},
				["Axolottini Maglioncini"] = {
					Rarity = "Paradox",
					CPS = "3.75, 9",
					Image = "rbxassetid://100794607473264",
					BaconSize = Vector3.new(3, 1.237, 1.65),
					BrainSize = Vector3.new(1.86, 0.96, 0.957),
					BrainRelative = CFrame.new(0, 0.288, 0),
					JungleModelScale = 0.9783,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.8804, 0)
				},
				["Tac Tac Cavalluccio"] = {
					Rarity = "Paradox",
					CPS = "4.5, 9",
					Image = "rbxassetid://98846346539165",
					BaconSize = Vector3.new(1.5, 0.675, 0.9),
					BrainSize = Vector3.new(0.93, 0.48, 0.522),
					BrainRelative = CFrame.new(0, 0.144, 0),
					JungleModelScale = 0.4891,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4402, 0)
				},
				["Mantidella Muffinella"] = {
					Rarity = "Paradox",
					CPS = "5, 9",
					Image = "rbxassetid://121806422176366",
					BaconSize = Vector3.new(2.4, 0.675, 0.9),
					BrainSize = Vector3.new(1.488, 0.768, 0.522),
					BrainRelative = CFrame.new(0, 0.23, 0),
					JungleModelScale = 0.7826,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7043, 0)
				},
				["Narvalino Nachino"] = {
					Rarity = "Paradox",
					CPS = "5.75, 9",
					Image = "rbxassetid://86936695669099",
					BaconSize = Vector3.new(2.1, 1.575, 3),
					BrainSize = Vector3.new(1.302, 0.672, 1.74),
					BrainRelative = CFrame.new(0, 0.202, 0),
					JungleModelScale = 0.6848,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.6163, 0)
				},
				["Drin Drin Alligatore"] = {
					Rarity = "Paradox",
					CPS = "1, 10",
					Image = "rbxassetid://88702208497826",
					BaconSize = Vector3.new(2.7, 1.688, 2.25),
					BrainSize = Vector3.new(1.674, 0.864, 1.305),
					BrainRelative = CFrame.new(0, 0.259, 0),
					JungleModelScale = 0.8804,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.7924, 0)
				},
				["DJ Zanzarini"] = {
					Rarity = "Paradox",
					CPS = "1.4, 10",
					Image = "rbxassetid://118349819108583",
					BaconSize = Vector3.new(3, 2.25, 3.2),
					BrainSize = Vector3.new(1.86, 0.96, 1.856),
					BrainRelative = CFrame.new(0, 0.288, 0),
					JungleModelScale = 0.9783,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.8804, 0)
				},
				["Re Pulcione"] = {
					Rarity = "Paradox",
					CPS = "2, 10",
					Image = "rbxassetid://136084242525024",
					BaconSize = Vector3.new(1.35, 0.788, 1.05),
					BrainSize = Vector3.new(0.837, 0.432, 0.609),
					BrainRelative = CFrame.new(0, 0.13, 0),
					JungleModelScale = 0.4402,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.3962, 0)
				},
				["Papera Phonona"] = {
					Rarity = "Nexus",
					CPS = "6.5, 9",
					Image = "rbxassetid://110564219773590",
					BaconSize = Vector3.new(1.5, 1.125, 1.5),
					BrainSize = Vector3.new(0.93, 0.48, 0.87),
					BrainRelative = CFrame.new(0, 0.144, 0),
					JungleModelScale = 0.4891,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4402, 0)
				},
				["Mucca Cartoncina"] = {
					Rarity = "Nexus",
					CPS = "7, 9",
					Image = "rbxassetid://77596217431618",
					BaconSize = Vector3.new(1.5, 0.675, 0.9),
					BrainSize = Vector3.new(0.93, 0.48, 0.522),
					BrainRelative = CFrame.new(0, 0.144, 0),
					JungleModelScale = 0.4891,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4402, 0)
				},
				["Cane Palloncino"] = {
					Rarity = "Nexus",
					CPS = "8, 9",
					Image = "rbxassetid://123553572664482",
					BaconSize = Vector3.new(1.5, 1.125, 1.5),
					BrainSize = Vector3.new(0.93, 0.48, 0.87),
					BrainRelative = CFrame.new(0, 0.144, 0),
					JungleModelScale = 0.4891,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4402, 0)
				},
				["Coniglio Ciabattino"] = {
					Rarity = "Nexus",
					CPS = "9, 9",
					Image = "rbxassetid://133438424044502",
					BaconSize = Vector3.new(1.65, 1.125, 1.5),
					BrainSize = Vector3.new(1.023, 0.528, 0.87),
					BrainRelative = CFrame.new(0, 0.158, 0),
					JungleModelScale = 0.538,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4842, 0)
				},
				["Topo Cliccone"] = {
					Rarity = "Nexus",
					CPS = "1.35, 10",
					Image = "rbxassetid://77499330382077",
					BaconSize = Vector3.new(1.65, 1.237, 1.65),
					BrainSize = Vector3.new(1.023, 0.528, 0.957),
					BrainRelative = CFrame.new(0, 0.158, 0),
					JungleModelScale = 0.538,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4842, 0)
				},
				["Dalmata Idrantino"] = {
					Rarity = "Nexus",
					CPS = "1.5, 10",
					Image = "rbxassetid://84732569219379",
					BaconSize = Vector3.new(1.8, 1.237, 1.65),
					BrainSize = Vector3.new(1.116, 0.576, 0.957),
					BrainRelative = CFrame.new(0, 0.173, 0),
					JungleModelScale = 0.587,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5283, 0)
				},
				["Gallina Stampantina"] = {
					Rarity = "Nexus",
					CPS = "1.75, 10",
					Image = "rbxassetid://75710760676518",
					BaconSize = Vector3.new(1.05, 0.788, 1.2),
					BrainSize = Vector3.new(0.651, 0.336, 0.696),
					BrainRelative = CFrame.new(0, 0.101, 0),
					JungleModelScale = 0.4,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.36, 0)
				},
				["Panda Televisore"] = {
					Rarity = "Nexus",
					CPS = "3, 10",
					Image = "rbxassetid://75830391882813",
					BaconSize = Vector3.new(1.8, 1.125, 1.5),
					BrainSize = Vector3.new(1.116, 0.576, 0.87),
					BrainRelative = CFrame.new(0, 0.173, 0),
					JungleModelScale = 0.587,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5283, 0)
				},
				["Scimmia Caricona"] = {
					Rarity = "Nexus",
					CPS = "4.25, 10",
					Image = "rbxassetid://86672421952886",
					BaconSize = Vector3.new(1.8, 1.013, 1.35),
					BrainSize = Vector3.new(1.116, 0.576, 0.783),
					BrainRelative = CFrame.new(0, 0.173, 0),
					JungleModelScale = 0.587,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.5283, 0)
				},
				["Canguro Torta Nuziale"] = {
					Rarity = "Nexus",
					CPS = "6, 10",
					Image = "rbxassetid://127637065026733",
					BaconSize = Vector3.new(1.65, 0.9, 1.2),
					BrainSize = Vector3.new(1.023, 0.528, 0.696),
					BrainRelative = CFrame.new(0, 0.158, 0),
					JungleModelScale = 0.538,
					JungleModelRotation = Vector3.new(0, 63.1967, 0),
					JungleModelOffset = Vector3.new(0, 0.4842, 0)
				},
				W = {
					Rarity = "Exclusive",
					Best = 0.75,
					Exclusive = true,
					Image = "rbxassetid://119378617331152"
				},
				["Dragon Cannelloni"] = {
					Rarity = "Exclusive",
					Best = 2,
					Exclusive = true,
					Image = "rbxassetid://98819253605646",
					BaconSize = Vector3.new(1.067, 0.858, 1.18),
					BrainSize = Vector3.new(0.525546, 0.347584, 0.563744),
					BrainRelative = CFrame.new(0, 0.284151, 0.0189819, 1, 0, 0, 0, 0.98322, 0.182425, 0, -0.182425, 0.98322),
					JungleModelScale = 0.3475,
					JungleModelRotation = Vector3.new(-11.25, -26.8033, 0),
					JungleModelOffset = Vector3.new(0.0123, 0.3551, 0.0004)
				},
				["Spaghetti Tualetti"] = {
					Rarity = "Exclusive",
					Best = 1.5,
					Exclusive = true,
					Image = "rbxassetid://122209550117388",
					BaconSize = Vector3.new(2.265, 1.32, 2.266),
					BrainSize = Vector3.new(1.79105, 0.73921, 1.28583),
					BrainRelative = CFrame.new(-0.0152588, 1.11007, 0.261887, -0.999999, 0, 0, 0, 1, 0, 0, 0, -0.999997),
					JungleModelScale = 1,
					JungleModelRotation = Vector3.new(0, 63.1966, 0),
					JungleModelOffset = Vector3.new(0.0884, 1.3539, 0.0974)
				},
				["Esok Sekolah"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://134998120855911",
					BaconSize = Vector3.new(3.851, 2.861, 3.936),
					BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
					BrainRelative = CFrame.new(0, 1.06652, -0.86055, 1, 0, 0, 0, 0.0173471, 0.99985, 0, -0.99985, 0.0173471),
					JungleModelScale = 0.7122,
					JungleModelRotation = Vector3.new(-90, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0259, 0.9042, -1.0326)
				},
				["Zombie Esok"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://97614855434294",
					BaconSize = Vector3.new(3.851, 2.861, 3.936),
					BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
					BrainRelative = CFrame.new(0, 1.06652, -0.86055, 1, 0, 0, 0, 0.0173471, 0.99985, 0, -0.99985, 0.0173471),
					JungleModelScale = 0.7122,
					JungleModelRotation = Vector3.new(-90, 63.1968, 0),
					JungleModelOffset = Vector3.new(0.0259, 0.9042, -1.0326)
				},
				["Job Job Job Sahur"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://86807856704410",
					BaconSize = Vector3.new(3.851, 2.861, 3.936)
				},
				["Yess My Examen"] = {
					Rarity = "Exclusive",
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://95826614057713",
					BaconSize = Vector3.new(3.851, 2.861, 3.936)
				},
				["Lucky Kick"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://140154887947325",
					BaconSize = Vector3.new(3.851, 2.861, 3.936)
				},
				Hippocopter = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://119512379419395",
					BaconSize = Vector3.new(3.851, 2.861, 3.936)
				},
				["Auto Grizzlioni"] = {
					Rarity = "Exclusive",
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://90622723872272",
					BaconSize = Vector3.new(3.851, 2.861, 3.936)
				},
				["Los Bombardinos"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://124726484717059",
					BaconSize = Vector3.new(3.851, 2.861, 3.936)
				},
				Rocky = {
					Rarity = "Exclusive",
					Best = 1.75,
					Exclusive = true,
					Image = "rbxassetid://77150659918116",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Hat Tricky"] = {
					Rarity = "Exclusive",
					Best = 1.75,
					Exclusive = true,
					Image = "rbxassetid://119925557193651",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				GOAT = {
					Rarity = "Exclusive",
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://89541623017845",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Bronze Block Medali"] = {
					Rarity = "Exclusive",
					Best = 1.25,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://104312374579703",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Golden Block Cuppy"] = {
					Rarity = "Exclusive",
					Best = 10,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://130654513389099",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Silver Block Cuppy"] = {
					Rarity = "Exclusive",
					Best = 5,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://114750076651685",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Bronze Block Cuppy"] = {
					Rarity = "Exclusive",
					Best = 3,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://92622598858090",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Golden Block Medali"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://140146516440626",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Silver Block Medali"] = {
					Rarity = "Exclusive",
					Best = 2,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://126950115673795",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Stadoini = {
					Rarity = "Exclusive",
					Best = 2,
					Exclusive = true,
					Image = "rbxassetid://139663789155635",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Cone Cone Cone Sahur"] = {
					Rarity = "Exclusive",
					Best = 3,
					Exclusive = true,
					Image = "rbxassetid://113525478553409",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Ballberto = {
					Rarity = "Exclusive",
					TradeLocked = true,
					Best = 1.25,
					Exclusive = true,
					Image = "rbxassetid://138549288748590",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Soccerdino = {
					Rarity = "Exclusive",
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://93702724542521",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Netini Goalini"] = {
					Rarity = "Exclusive",
					TradeLocked = true,
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://100701585346284",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Orangutango Supremo"] = {
					Rarity = "Exclusive",
					Best = 3.2,
					Exclusive = true,
					Image = "rbxassetid://128588732201515",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Croakumber = {
					Rarity = "Exclusive",
					Best = 0.75,
					Exclusive = true,
					Image = "rbxassetid://118741031390204",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Lampuccio Raccoonelli"] = {
					Rarity = "Exclusive",
					Best = 1.25,
					Exclusive = true,
					Image = "rbxassetid://103935501980979",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Tuki Tuki Taco"] = {
					Rarity = "Exclusive",
					Best = 1,
					Exclusive = true,
					Image = "rbxassetid://115019562224385",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Professor Tigrellini"] = {
					Rarity = "Exclusive",
					Best = 2,
					Exclusive = true,
					Image = "rbxassetid://129032846486840",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Patagotitan = {
					Rarity = "Exclusive",
					Best = 1.5,
					Exclusive = true,
					Image = "rbxassetid://95399484334874",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Frigorex = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://140510107418430",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Velacoraptor = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://134343704204255",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Bicletairussaurus = {
					Rarity = "Exclusive",
					Best = 3,
					Exclusive = true,
					Image = "rbxassetid://128634333588076",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Jet Jet Raptoret"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://135777441467735",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Tricerabob = {
					Rarity = "Exclusive",
					Best = 4,
					TradeLocked = true,
					Exclusive = true,
					Image = "rbxassetid://99662579764792",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Teacherrina = {
					Rarity = "Exclusive",
					Best = 4,
					Exclusive = true,
					Image = "rbxassetid://96330300340155",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Cucumbro Nerdino"] = {
					Rarity = "Exclusive",
					CPS = "2500000, 0",
					Exclusive = true,
					Image = "rbxassetid://138447493742702",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Locko Blocko"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://73411220343116",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Scuolabus Giraffini"] = {
					Rarity = "Exclusive",
					Best = 3,
					Exclusive = true,
					Image = "rbxassetid://107712608886917",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Donutello = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://76368044264724",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Professor Penneroni"] = {
					Rarity = "Exclusive",
					Best = 1.75,
					Exclusive = true,
					Image = "rbxassetid://86169638994036",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Brain Mogger"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://103075266423436",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Solarelli Girasolelli"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://92916071911685",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Moscaburro = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://86249237580180",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Cornicornio = {
					Rarity = "Exclusive",
					Best = 3.25,
					Exclusive = true,
					Image = "rbxassetid://77348035310757",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Bambino Sproutino"] = {
					Rarity = "Exclusive",
					Best = 4,
					Exclusive = true,
					Image = "rbxassetid://78502017105467",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Hay Bale Snail"] = {
					Rarity = "Exclusive",
					Best = 1.75,
					Exclusive = true,
					Image = "rbxassetid://74519250182141"
				},
				["Leafbrella Ribbit"] = {
					Rarity = "Exclusive",
					Best = 1.25,
					Exclusive = true,
					Image = "rbxassetid://85159497727037"
				},
				["Maple Moth"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://118789125792967"
				},
				["Chilly Nutkins"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://84401375556933"
				},
				["Leafie Gains"] = {
					Rarity = "Exclusive",
					Best = 3.25,
					Exclusive = true,
					Image = "rbxassetid://110203656195891"
				},
				["Cozy Otter"] = {
					Rarity = "Exclusive",
					Best = 3.5,
					Exclusive = true,
					Image = "rbxassetid://118364389161757"
				},
				Woody = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://131709057868913",
					BaconSize = Vector3.new(7, 4, 6),
					BrainSize = Vector3.new(3.5, 1.8, 3.35),
					BrainRelative = CFrame.new(0, 0.75, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
					JungleModelScale = 2.7,
					JungleModelRotation = Vector3.new(0, 63.1968, 0),
					JungleModelOffset = Vector3.new(0, 0.55, 0)
				},
				Sourpatchini = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://122111050282269",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Choccolato Bandito"] = {
					Rarity = "Exclusive",
					Best = 4,
					Exclusive = true,
					Image = "rbxassetid://70431080397824",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Jawbreakero = {
					Rarity = "Exclusive",
					Best = 3.25,
					Exclusive = true,
					Image = "rbxassetid://74140386370297",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Nonna Cotonella"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://85356792890754",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Cioccolino Coniglietto"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://114268815659956",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Gummiberto Orsetto"] = {
					Rarity = "Exclusive",
					Best = 1.75,
					Exclusive = true,
					Image = "rbxassetid://94634942013090",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Lantern Centaur"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://107337243504511",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Pumpkinowl = {
					Rarity = "Exclusive",
					Best = 1.5,
					Exclusive = true,
					Image = "rbxassetid://117647598782194",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Candle Bat"] = {
					Rarity = "Exclusive",
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://121606797418516",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Pumpkage = {
					Rarity = "Exclusive",
					Best = 4,
					Exclusive = true,
					Image = "rbxassetid://95282511208427",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Mushorino = {
					Rarity = "Exclusive",
					Best = 5,
					Exclusive = true,
					Image = "rbxassetid://76653835660805",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Vampire Teapot"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://96930365081631",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Coffin Crocodile"] = {
					Rarity = "Exclusive",
					Best = 3.75,
					Exclusive = true,
					Image = "rbxassetid://110102439518651",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Pumpkin Man"] = {
					Rarity = "Exclusive",
					Best = 5,
					Exclusive = true,
					Image = "rbxassetid://130596712868121",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Mammuttone Congelatone"] = {
					Rarity = "Exclusive",
					Best = 3.5,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://99970858295460",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Mecha Pizzone 3000"] = {
					Rarity = "Exclusive",
					Best = 3.25,
					Exclusive = true,
					TradeLocked = true,
					Image = "rbxassetid://82208653390937",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Boomboxone Neonato"] = {
					Rarity = "Exclusive",
					Best = 3,
					Exclusive = true,
					TradeLocked = true,
					Image = "",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["T-Rexone Braccino"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					TradeLocked = true,
					Exclusive = true,
					Image = "rbxassetid://76151643379462",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Stegosauro Skateboardo"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://91737947592436",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Bradipone Glaciale"] = {
					Rarity = "Exclusive",
					Best = 3.25,
					Exclusive = true,
					Image = "rbxassetid://112545013439830",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Leone Colosseone"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://96974616955752",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Cesarone Imperatore"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://137828674667600",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Reaper Duck"] = {
					Rarity = "Exclusive",
					Best = 2.25,
					Exclusive = true,
					Image = "rbxassetid://127902394195894",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Unlucky Fella"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://131045860348024",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				Lionubis = {
					Rarity = "Exclusive",
					Best = 3.25,
					Exclusive = true,
					Image = "rbxassetid://74366489889523",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Bradipo Biondone"] = {
					Rarity = "Exclusive",
					Best = 2.5,
					Exclusive = true,
					Image = "rbxassetid://105829275077989",
					BaconSize = Vector3.new(2.6, 2, 4)
				},
				["Ranapesce Codinone"] = {
					Rarity = "Exclusive",
					Best = 2.75,
					Exclusive = true,
					Image = "rbxassetid://106568147647572",
					BaconSize = Vector3.new(2.6, 2, 4)
				}
			}
		}
	end)()
	Modules["Data.EntitiesData.ChristmasIconicBrainrots"] = (function()
		return {
			["Tralalero Natalala"] = {
				Rarity = "Divine",
				CPS = "3.87429, 5",
				Image = "rbxassetid://127336834853778",
				BaconSize = Vector3.new(2.425, 1.32, 2.274),
				BrainSize = Vector3.new(1.34755, 0.621911, 1.17056),
				BrainRelative = CFrame.new(0, 0.48421, -0.00689697, 1, 2.13779e-06, 0, -2.14578e-06, 0.996276, 0.0862165, 0, -0.0862165, 0.996276),
				JungleModelScale = 0.8074,
				JungleModelRotation = Vector3.new(-4.9458, 50.5515, -0.0002),
				JungleModelOffset = Vector3.new(0.1292, 0.6998, 0.1715)
			},
			["Bombardiro Pallinillo"] = {
				Rarity = "Godly",
				CPS = "7.92, 4",
				Image = "rbxassetid://75022826348661",
				BaconSize = Vector3.new(2.017, 1.308, 2.121),
				BrainSize = Vector3.new(0.82982, 0.494032, 0.831622),
				BrainRelative = CFrame.new(0, 0.376796, -0.0451202, 1, 0, 4.03656e-06, 0, 0.995902, 0.0904406, -4.05318e-06, -0.090441, 0.995899),
				JungleModelScale = 0.8538,
				JungleModelRotation = Vector3.new(173.8171, 53.5786, 180),
				JungleModelOffset = Vector3.new(0.0693, 0.7299, -0.0067)
			},
			["Ballerina Stellina"] = {
				Rarity = "Rare",
				CPS = "4.83333, 2",
				Image = "rbxassetid://139491416840532",
				BaconSize = Vector3.new(2.868, 1.838, 2.949),
				BrainSize = Vector3.new(1.72502, 0.784898, 1.72418),
				BrainRelative = CFrame.new(0.0632935, 0.60467, 0.239029, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.0072,
				JungleModelRotation = Vector3.new(180, -6.9467, -180),
				JungleModelOffset = Vector3.new(-0.0123, 0.9681, 0.2527)
			},
			["Cappuccino Bastoncino"] = {
				Rarity = "Rare",
				CPS = "4.83333, 2",
				Image = "rbxassetid://90927790020807",
				BaconSize = Vector3.new(3.066, 2.135, 3.051),
				BrainSize = Vector3.new(1.74102, 0.763921, 1.66396),
				BrainRelative = CFrame.new(0.0088501, 1.53712, 0.193344, 1, 0, 0, 0, 1, 0, 0, 0, 0.999995),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0.0002, 88.2323, -0.0002),
				JungleModelOffset = Vector3.new(0.0757, 1.8185, 0.12)
			},
			["Brr Brr Pignapim"] = {
				Rarity = "Rare",
				CPS = "5.16667, 2",
				Image = "rbxassetid://93420764470424",
				BaconSize = Vector3.new(2.605, 1.885, 2.108),
				BrainSize = Vector3.new(1.78536, 0.609173, 1.19231),
				BrainRelative = CFrame.new(0.0159302, 0.652726, 0.275513, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.8998,
				JungleModelRotation = Vector3.new(0, 67.3182, 0),
				JungleModelOffset = Vector3.new(0.1198, 0.9849, 0.2847)
			},
			["Boneca Ghirlandabu"] = {
				Rarity = "Rare",
				CPS = "9, 1",
				Image = "rbxassetid://79310011434821",
				BaconSize = Vector3.new(1.79, 1.041, 1.61),
				BrainSize = Vector3.new(0.909909, 0.502452, 0.88947),
				BrainRelative = CFrame.new(0, 0.459707, 0.1138, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
				JungleModelScale = 0.6055,
				JungleModelRotation = Vector3.new(0.0006, 89.1762, -0.0006),
				JungleModelOffset = Vector3.new(0.0302, 0.6099, 0.1813)
			},
			["Lirili Abetila"] = {
				Rarity = "Common",
				CPS = "5.86667, 1",
				Image = "rbxassetid://116629694583421",
				BaconSize = Vector3.new(2.265, 1.32, 2.266),
				BrainSize = Vector3.new(0.954346, 0.538766, 0.891957),
				BrainRelative = CFrame.new(0.02948, 0.516959, 0.432968, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.7734,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1074, 0.7352, 0.4895)
			},
			["Trippi Vischtroppi"] = {
				Rarity = "Common",
				CPS = "7.66667, 1",
				Image = "rbxassetid://83466109581188",
				BaconSize = Vector3.new(2.85, 1.618, 1.871),
				BrainSize = Vector3.new(0.909909, 0.502452, 0.661866),
				BrainRelative = CFrame.new(-0.010498, 0.603961, 0.270355, 0.999999, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.6647,
				JungleModelRotation = Vector3.new(0, 63.1966, 0),
				JungleModelOffset = Vector3.new(0.0721, 0.7905, 0.2012)
			},
			["Tim Nevicin"] = {
				Rarity = "Common",
				CPS = "6.3, 1",
				Image = "rbxassetid://109874778872326",
				BaconSize = Vector3.new(1.634, 0.738, 1.071),
				BrainSize = Vector3.new(0.729211, 0.36783, 0.644427),
				BrainRelative = CFrame.new(0.0327759, 0.272938, 0.0906067, 0.999998, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.5329,
				JungleModelRotation = Vector3.new(0, 63.1966, 0),
				JungleModelOffset = Vector3.new(0.0845, 0.4482, 0.0777)
			},
			["Svinina Campanina"] = {
				Rarity = "Common",
				CPS = "7.2, 1",
				Image = "rbxassetid://90611241528309",
				BaconSize = Vector3.new(3.362, 2.498, 2.554),
				BrainSize = Vector3.new(1.03694, 0.586192, 0.703439),
				BrainRelative = CFrame.new(-0.0480957, 0.834084, -0.0686188, 1, 0, 0, 0, 0.99985, -0.0173468, 0, 0.0173468, 0.99985),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 69.756, 0),
				JungleModelOffset = Vector3.new(0.0267, 1.1924, 0.0168)
			},
			["Talpa Di Zenzero"] = {
				Rarity = "Common",
				CPS = "6.76667, 1",
				Image = "rbxassetid://94790365302957",
				BaconSize = Vector3.new(1.862, 1.402, 2.062),
				BrainSize = Vector3.new(0.819089, 0.462826, 0.695404),
				BrainRelative = CFrame.new(0, 0.428102, 0.171417, 0.999999, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.999849),
				JungleModelScale = 0.6172,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0062, 0.6947, 0.1618)
			},
			["Chimpanzini Fiocchini"] = {
				Rarity = "Legendary",
				CPS = "6.73333, 3",
				Image = "rbxassetid://82069094269601",
				BaconSize = Vector3.new(1.961, 1.414, 1.99),
				BrainSize = Vector3.new(1.15875, 0.584499, 1.10768),
				BrainRelative = CFrame.new(0.0113525, 0.532112, 0.143585, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.7066,
				JungleModelRotation = Vector3.new(180, 77.7864, -180),
				JungleModelOffset = Vector3.new(0.0591, 0.7447, 0.0843)
			},
			["Trulimero Calzettino"] = {
				Rarity = "Legendary",
				CPS = "8.06667, 3",
				Image = "rbxassetid://75523982223602",
				BaconSize = Vector3.new(2.084, 1.367, 2.048),
				BrainSize = Vector3.new(1.26509, 0.644316, 1.17753),
				BrainRelative = CFrame.new(0, 0.394097, 0.274689, 1, 0, 0, 0, 0.999995, -0.003135, 0, 0.00313501, 0.999994),
				JungleModelScale = 0.7658,
				JungleModelRotation = Vector3.new(-179.8204, 52.5598, 180),
				JungleModelOffset = Vector3.new(0.1245, 0.6531, 0.3034)
			},
			["Bananita Cometita"] = {
				Rarity = "Legendary",
				CPS = "3.24, 4",
				Image = "rbxassetid://105795557412421",
				BaconSize = Vector3.new(1.292, 1.04, 1.058),
				BrainSize = Vector3.new(0.591247, 0.314775, 0.555944),
				BrainRelative = CFrame.new(-0.00402832, 0.316528, 0.00242233, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
				JungleModelScale = 0.3859,
				JungleModelRotation = Vector3.new(0, -60.5533, 0),
				JungleModelOffset = Vector3.new(-0.0171, 0.4633, -0.0602)
			},
			["Glorbo Agrifoglillo"] = {
				Rarity = "Mythic",
				CPS = "5.4, 4",
				Image = "rbxassetid://135999878533557",
				BaconSize = Vector3.new(1.536, 1.141, 1.57),
				BrainSize = Vector3.new(0.841792, 0.375072, 0.563552),
				BrainRelative = CFrame.new(0, 0.466848, -0.238953, 1, 0, 0, 0, 0.99059, 0.136864, 0, -0.136864, 0.99059),
				JungleModelScale = 0.6526,
				JungleModelRotation = Vector3.new(171.1396, -63.1967, -180),
				JungleModelOffset = Vector3.new(-0.0818, 0.6554, -0.1132)
			},
			["Burbaloni Troncololi"] = {
				Rarity = "Mythic",
				CPS = "4.06667, 4",
				Image = "rbxassetid://134189260844812",
				BaconSize = Vector3.new(1.687, 1.4, 2.474),
				BrainSize = Vector3.new(0.924998, 0.515212, 1.02483),
				BrainRelative = CFrame.new(0.0223389, 0.503772, 0.353188, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.7594,
				JungleModelRotation = Vector3.new(-180, 66.1783, 180),
				JungleModelOffset = Vector3.new(0.0871, 0.7428, 0.2872)
			},
			["Frigo Regamelo"] = {
				Rarity = "Godly",
				CPS = "7.04, 4",
				Image = "rbxassetid://103802692959847",
				BaconSize = Vector3.new(1.384, 1.044, 1.239),
				BrainSize = Vector3.new(0.625628, 0.31558, 0.598054),
				BrainRelative = CFrame.new(0.0178223, 0.306381, 0.152241, 1, -1.00448e-06, 0, 1.00448e-06, 1, 0, 0, 0, 1),
				JungleModelScale = 0.4437,
				JungleModelRotation = Vector3.new(-179.9999, 49.3533, 179.9999),
				JungleModelOffset = Vector3.new(0.0442, 0.4239, 0.0561)
			},
			["Udin Din Din Canditin"] = {
				Rarity = "Godly",
				CPS = "5.28, 4",
				Image = "rbxassetid://102750531738437",
				BaconSize = Vector3.new(3.086, 1.941, 3.154),
				BrainSize = Vector3.new(0.886322, 0.518694, 0.902113),
				BrainRelative = CFrame.new(0.00552368, 0.862738, 0.258682, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999849),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1027, 1.0196, 0.171)
			},
			["Rhino Biscottino"] = {
				Rarity = "Godly",
				CPS = "7.92, 4",
				Image = "rbxassetid://137244487766912",
				BaconSize = Vector3.new(2.214, 1.4, 2.109),
				BrainSize = Vector3.new(1.29078, 0.654415, 1.1989),
				BrainRelative = CFrame.new(0.0562134, 0.485909, 0.126404, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(-180, 60.5533, 180),
				JungleModelOffset = Vector3.new(0.0847, 0.8315, 0.0633)
			},
			["Bombini Tintinnini"] = {
				Rarity = "Secret",
				CPS = "1.045, 5",
				Image = "rbxassetid://135757600104028",
				BaconSize = Vector3.new(1.216, 1.065, 1.708),
				BrainSize = Vector3.new(0.65446, 0.36783, 0.661866),
				BrainRelative = CFrame.new(0.00726318, 0.319237, 0.292328, 1, 2.38415e-06, 0, -2.38419e-06, 0.999983, 0.00589443, 0, -0.00589444, 0.999982),
				JungleModelScale = 0.5262,
				JungleModelRotation = Vector3.new(179.6622, 26.8033, -179.9998),
				JungleModelOffset = Vector3.new(0.0093, 0.5166, 0.0995)
			},
			["Cocofanto Panettonfanto"] = {
				Rarity = "Secret",
				CPS = "3.2, 5",
				Image = "rbxassetid://94388074566662",
				BaconSize = Vector3.new(2.237, 1.286, 2.094),
				BrainSize = Vector3.new(0.940057, 0.398252, 0.741662),
				BrainRelative = CFrame.new(0, 0.472308, 0.436188, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.8159,
				JungleModelRotation = Vector3.new(0, 30.134, 0),
				JungleModelOffset = Vector3.new(0.1152, 0.7784, 0.4165)
			},
			["Girafa Geleste"] = {
				Rarity = "Divine",
				CPS = "3.87429, 5",
				Image = "rbxassetid://132269012610314",
				BaconSize = Vector3.new(1.843, 1.14, 1.553),
				BrainSize = Vector3.new(0.855164, 0.344471, 0.663004),
				BrainRelative = CFrame.new(0, 0.398623, 0.20784, 1, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.99985),
				JungleModelScale = 0.6298,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0392, 0.6349, 0.2106)
			},
			["Espresso Panna Signora"] = {
				Rarity = "Divine",
				CPS = "1.22286, 5",
				Image = "rbxassetid://107113646832481",
				BaconSize = Vector3.new(3.335, 2.137, 3.429),
				BrainSize = Vector3.new(1.96692, 1.0421, 1.91635),
				BrainRelative = CFrame.new(0.0404053, 0.696223, 0.228691, 0.999996, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.1306,
				JungleModelRotation = Vector3.new(-180, 76.9501, 180),
				JungleModelOffset = Vector3.new(0.1276, 1.0475, 0.0826)
			},
			["La Vacca Saturno Festonita"] = {
				Rarity = "Hacked",
				CPS = "2.15714, 5",
				Image = "rbxassetid://115224090715628",
				BaconSize = Vector3.new(1.496, 1.042, 1.488),
				BrainSize = Vector3.new(0.644702, 0.399524, 0.637283),
				BrainRelative = CFrame.new(0, 0.314529, 0.346931, 1, 0, 0, 0, 0.977036, -0.213074, 0, 0.213075, 0.977034),
				JungleModelScale = 0.5066,
				JungleModelRotation = Vector3.new(-164.5501, 84.9455, -179.9998),
				JungleModelOffset = Vector3.new(0.0354, 0.4693, 0.3144)
			},
			["Garamararam Pupazzaram"] = {
				Rarity = "Epic",
				CPS = "5.86667, 2",
				Image = "rbxassetid://104821809983273",
				BaconSize = Vector3.new(2.524, 1.9, 2.794),
				BrainSize = Vector3.new(1.3934, 0.644316, 1.35982),
				BrainRelative = CFrame.new(0, 0.730525, 0.304184, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.8413,
				JungleModelRotation = Vector3.new(-180, 72.362, -180),
				JungleModelOffset = Vector3.new(0.0527, 1.0144, 0.2076)
			},
			["Madung Glassung"] = {
				Rarity = "Epic",
				CPS = "6.2, 2",
				Image = "rbxassetid://90721290491540",
				BaconSize = Vector3.new(3.72, 2.278, 3.654),
				BrainSize = Vector3.new(2.12484, 1.07182, 2.03119),
				BrainRelative = CFrame.new(0.0646362, 0.888136, 0.452255, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.2175,
				JungleModelRotation = Vector3.new(0, 30.1564, 0),
				JungleModelOffset = Vector3.new(0.3026, 1.2532, 0.4149)
			},
			["Orcalero Pattinero"] = {
				Rarity = "Epic",
				CPS = "5.36667, 3",
				Image = "rbxassetid://117411766966701",
				BaconSize = Vector3.new(1.879, 1.234, 1.317),
				BrainSize = Vector3.new(0.817829, 0.462114, 0.694334),
				BrainRelative = CFrame.new(0, 0.434533, -0.080307, 1, 0, 0, 0, 0.999637, 0.0269445, 0, -0.0269445, 0.999637),
				JungleModelScale = 0.7725,
				JungleModelRotation = Vector3.new(-0.2947, 1.3217, 0),
				JungleModelOffset = Vector3.new(0.0822, 0.732, 0.0073)
			},
			["Noobini Pizzettini"] = {
				Rarity = "Common",
				CPS = "5.4, 1",
				Image = "rbxassetid://103642774884463",
				BaconSize = Vector3.new(1.815, 1.529, 1.87),
				BrainSize = Vector3.new(0.912372, 0.515535, 0.774601),
				BrainRelative = CFrame.new(0.00088501, 0.517302, 0.170074, 0.999997, 4.0673e-05, 0.00233999, 0, 0.99985, -0.0173468, -0.00234035, 0.0173467, 0.999847),
				JungleModelScale = 0.6702,
				JungleModelRotation = Vector3.new(0, 63.3308, 0),
				JungleModelOffset = Vector3.new(0.0647, 0.7145, 0.1172)
			},
			["Ta Ta Ta Ta Cannasahur"] = {
				Rarity = "Rare",
				CPS = "4.46667, 2",
				Image = "rbxassetid://134142846702522",
				BaconSize = Vector3.new(2.653, 1.765, 2.505),
				BrainSize = Vector3.new(1.49067, 0.823149, 1.54292),
				BrainRelative = CFrame.new(0, 0.995601, 0.229309, 0.999997, 0, 0, 0, 1, 0, 0, 0, 0.999997),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(179.9996, 88.6718, -179.9996),
				JungleModelOffset = Vector3.new(0.0207, 1.3439, 0.1832)
			},
			["Gattatino Crostatino"] = {
				Rarity = "Epic",
				CPS = "6.26667, 3",
				Image = "rbxassetid://136185260662568",
				BaconSize = Vector3.new(1.816, 1.367, 2.01),
				BrainSize = Vector3.new(1.37578, 0.700689, 1.31447),
				BrainRelative = CFrame.new(0, 0.364948, 0.3181, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.6984,
				JungleModelRotation = Vector3.new(0.0001, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0482, 0.7382, 0.0871)
			},
			["Chef Granchiaccianoci"] = {
				Rarity = "Mythic",
				CPS = "4.33333, 4",
				Image = "rbxassetid://123877943246177",
				BaconSize = Vector3.new(1.954, 1.421, 1.76),
				BrainSize = Vector3.new(1.38467, 0.665634, 1.2309),
				BrainRelative = CFrame.new(0, 0.514131, 0.0422974, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
				JungleModelScale = 0.827,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0891, 1.7879, 0.023)
			},
			["Strawberelli Petalelli"] = {
				Rarity = "Godly",
				CPS = "6.16, 4",
				Image = "rbxassetid://90223868434270",
				BaconSize = Vector3.new(1.277, 0.977, 1.473),
				BrainSize = Vector3.new(0.659059, 0.362441, 0.649172),
				BrainRelative = CFrame.new(0.0119019, 0.369934, 0.224167, 0.999998, 0, 0, 0, 0.998568, 0.0534945, 0, -0.0534946, 0.998566),
				JungleModelScale = 0.5094,
				JungleModelRotation = Vector3.new(176.9335, 69.4417, -179.9999),
				JungleModelOffset = Vector3.new(0.0265, 0.5243, 0.2722)
			},
			["Matteo Camineo"] = {
				Rarity = "Divine",
				CPS = "9.77143, 4",
				Image = "rbxassetid://80828652273981",
				BaconSize = Vector3.new(2.231, 1.54, 2.04),
				BrainSize = Vector3.new(1.37114, 0.691635, 1.31071),
				BrainRelative = CFrame.new(0, 0.688465, 0.128983, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
				JungleModelScale = 0.5094,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0654, 2.0005, 0.1334)
			},
			["Tictac Rintoc"] = {
				Rarity = "Hacked",
				CPS = "1.15, 5",
				Image = "rbxassetid://80037203655438",
				BaconSize = Vector3.new(2.265, 1.32, 1.253),
				BrainSize = Vector3.new(0.804993, 0.45445, 0.591796),
				BrainRelative = CFrame.new(0, 0.583127, 0.124168, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.5746,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0592, 0.7503, 0.122)
			},
			["Torrtuginni Lumicini"] = {
				Rarity = "Hacked",
				CPS = "9.64286, 4",
				Image = "rbxassetid://126308906084287",
				BaconSize = Vector3.new(1.344, 0.965, 1.082),
				BrainSize = Vector3.new(0.714912, 0.285914, 0.37301),
				BrainRelative = CFrame.new(0, 0.333277, 0.0601654, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.4622,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0356, 0.4929, 0.0394)
			},
			["Agarrini Ceppolini"] = {
				Rarity = "Hacked",
				CPS = "2.78571, 5",
				Image = "rbxassetid://110460373380328",
				BaconSize = Vector3.new(2.796, 1.237, 0.991),
				BrainSize = Vector3.new(1.70712, 0.833012, 0.418313),
				BrainRelative = CFrame.new(0, 0.604991, 0.123871, 1, 0, 0, 0, 1, 0, 0, 0, 0.999996),
				JungleModelScale = 0.5065,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0667, 0.7802, 0.0793)
			},
			["Nuclearo Renosauro"] = {
				Rarity = "OG",
				CPS = "5.89091, 5",
				Image = "rbxassetid://91209606692811",
				BaconSize = Vector3.new(2.443, 1.815, 2.498),
				BrainSize = Vector3.new(0.734223, 0.485597, 0.787588),
				BrainRelative = CFrame.new(0, 0.435951, -0.148102, 1, 0, 0, 0, 0.919749, 0.392507, 0, -0.392507, 0.919749),
				JungleModelScale = 0.7924,
				JungleModelRotation = Vector3.new(157.4184, -63.1968, 180),
				JungleModelOffset = Vector3.new(-0.0708, 0.6843, -0.2968)
			},
			["Strawberry Elfantagrifoglio"] = {
				Rarity = "OG",
				CPS = "1.31818, 6",
				Image = "rbxassetid://140035991319923",
				BaconSize = Vector3.new(2.794, 2.076, 2.855),
				BrainSize = Vector3.new(1.18879, 0.671723, 1.00928),
				BrainRelative = CFrame.new(0, 0.831353, 0.141998, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(180, -63.1967, 180),
				JungleModelOffset = Vector3.new(-0.0647, 1.1921, 0.1187)
			},
			["Meowl Piumaneve"] = {
				Rarity = "OG",
				CPS = "8.48182, 5",
				Image = "rbxassetid://83819880677988",
				BaconSize = Vector3.new(2.874, 1.739, 2.426),
				BrainSize = Vector3.new(1.08571, 0.568586, 1.03357),
				BrainRelative = CFrame.new(0, 0.740009, 0.208649, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1371, 0.9183, 0.1639)
			},
			["Chicleteira Mentoleira"] = {
				Rarity = "Celestial",
				CPS = "1.58, 6",
				Image = "rbxassetid://102079833072399",
				BaconSize = Vector3.new(1.753, 1.292, 1.703),
				BrainSize = Vector3.new(0.844679, 0.452408, 0.862391),
				BrainRelative = CFrame.new(0, 0.562741, 0.19603, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.5709,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0382, 0.7683, 0.1658)
			},
			["Pot Nocciolot"] = {
				Rarity = "Celestial",
				CPS = "1.66, 6",
				Image = "rbxassetid://117958239419798",
				BaconSize = Vector3.new(1.626, 1.039, 1.119),
				BrainSize = Vector3.new(0.82011, 0.437445, 0.616266),
				BrainRelative = CFrame.new(0, 0.508428, -0.000640869, 0.999999, -1.75613e-06, 0.00126213, 0, 0.999999, 0.00126213, -0.00126213, -0.00126213, 0.999998),
				JungleModelScale = 0.5825,
				JungleModelRotation = Vector3.new(-0.0725, 63.2691, 0.0002),
				JungleModelOffset = Vector3.new(0.0514, 0.9878, 0.1449)
			},
			["Ketupat Intrecciat"] = {
				Rarity = "Eternal",
				CPS = "3.92, 6",
				Image = "rbxassetid://107793417856982",
				BaconSize = Vector3.new(2.714, 1.739, 1.441),
				BrainSize = Vector3.new(1.71321, 0.732961, 0.599362),
				BrainRelative = CFrame.new(0.0283813, 0.496277, 0.0870361, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.7351,
				JungleModelRotation = Vector3.new(0, 70.9847, 0),
				JungleModelOffset = Vector3.new(0.0305, 1.3702, 0.2103)
			},
			["Dragon Pandoroni"] = {
				Rarity = "Exclusive",
				Best = 2,
				Exclusive = true,
				Image = "rbxassetid://123323667554599",
				BaconSize = Vector3.new(1.067, 0.858, 1.18),
				BrainSize = Vector3.new(0.525546, 0.347584, 0.563744),
				BrainRelative = CFrame.new(0, 0.284151, 0.0189819, 1, 0, 0, 0, 0.98322, 0.182425, 0, -0.182425, 0.98322),
				JungleModelScale = 0.3475,
				JungleModelRotation = Vector3.new(-11.25, -26.8033, 0),
				JungleModelOffset = Vector3.new(0.0123, 0.3551, 0.0004)
			},
			["Esok Casettok"] = {
				Rarity = "Exclusive",
				Best = 2.5,
				Exclusive = true,
				Image = "rbxassetid://116673437293952",
				BaconSize = Vector3.new(3.851, 2.861, 3.936),
				BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
				BrainRelative = CFrame.new(0, 1.06652, -0.86055, 1, 0, 0, 0, 0.0173471, 0.99985, 0, -0.99985, 0.0173471),
				JungleModelScale = 0.7122,
				JungleModelRotation = Vector3.new(-90, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0259, 0.9042, -1.0326)
			},
			["Spaghetti Festonetti"] = {
				Rarity = "Exclusive",
				Best = 1.5,
				Exclusive = true,
				Image = "rbxassetid://84499873129640",
				BaconSize = Vector3.new(2.265, 1.32, 2.266),
				BrainSize = Vector3.new(1.79105, 0.73921, 1.28583),
				BrainRelative = CFrame.new(-0.0152588, 1.11007, 0.261887, -0.999999, 0, 0, 0, 1, 0, 0, 0, -0.999997),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 63.1966, 0),
				JungleModelOffset = Vector3.new(0.0884, 1.3539, 0.0974)
			},
			["Los Nooo My Tronquitos"] = {
				Rarity = "Exclusive",
				CPS = "200000, 0",
				Image = "rbxassetid://108650152691409",
				SpecialBacon = {
					Bacon1 = Vector3.new(3.017, 1.957, 3.173),
					Bacon2 = Vector3.new(3.017, 1.957, 3.173),
					Bacon3 = Vector3.new(3.017, 1.957, 3.173)
				},
				BrainSize = Vector3.new(1.37007, 0.815614, 1.37295),
				BrainRelative = CFrame.new(0, 1.04266, 0.355118, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
				JungleModelScale = 1.0495,
				JungleModelRotation = Vector3.new(180, -63.1968, 180),
				JungleModelOffset = Vector3.new(-0.095, 1.5978, 0.378)
			},
			["Job Job Job Buchett\\195\\178n"] = {
				Rarity = "Exclusive",
				Best = 2.5,
				Exclusive = true,
				Image = "rbxassetid://89616686549158",
				BaconSize = Vector3.new(3.851, 2.861, 3.936)
			},
			["67 Brinati"] = {
				Rarity = "Mythic",
				CPS = "3.76667, 4",
				Image = "rbxassetid://130876151086801",
				SpecialBacon = {
					Bacon1 = Vector3.new(3.398, 1.634, 1.641),
					Bacon2 = Vector3.new(2.209, 1.449, 1.641)
				},
				BrainSize = Vector3.new(0.723289, 0.383888, 0.621124),
				BrainRelative = CFrame.new(0.819519, 0.436096, -0.0068512, 0.955381, 0.295377, 0, -0.276093, 0.893006, 0.355408, 0.104979, -0.33955, 0.934711),
				JungleModelScale = 0.661,
				JungleModelRotation = Vector3.new(23.9026, 66.2804, -47.2472),
				JungleModelOffset = Vector3.new(0.901, 0.5721, -0.0743)
			},
			["John Pork Maglion"] = {
				Rarity = "Epic",
				CPS = "6.26667, 3",
				Image = "rbxassetid://98533434263096",
				BaconSize = Vector3.new(2.195, 1.49, 2.188),
				BrainSize = Vector3.new(1.42775, 0.805813, 1.39118),
				BrainRelative = CFrame.new(0.00695801, 0.555851, 0.194504, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.7155,
				JungleModelRotation = Vector3.new(180, -63.1968, -180),
				JungleModelOffset = Vector3.new(-0.0543, 0.7587, 0.1408)
			},
			["Sigma Boy Makinoel"] = {
				Rarity = "Godly",
				CPS = "6.6, 4",
				Image = "rbxassetid://87741516418578",
				BaconSize = Vector3.new(1.884, 1.234, 1.617),
				BrainSize = Vector3.new(1.28541, 0.62025, 1.28863),
				BrainRelative = CFrame.new(-0.0471802, 0.692042, 0.102676, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.4026,
				JungleModelRotation = Vector3.new(0, 65.6372, 0),
				JungleModelOffset = Vector3.new(0.0337, 0.9333, 0.0634)
			},
			["Guest666 Rubino"] = {
				Rarity = "Secret",
				CPS = "2.635, 5",
				Image = "rbxassetid://113595869277664",
				BaconSize = Vector3.new(1.877, 1.518, 2.068),
				BrainSize = Vector3.new(0.641266, 0.25831, 0.551615),
				BrainRelative = CFrame.new(0, 0.998893, 0.226425, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.686,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0556, 1.1264, 0.239)
			},
			["Pipi Slittini"] = {
				Rarity = "Common",
				CPS = "7.2, 1",
				Image = "rbxassetid://112293362494363",
				BaconSize = Vector3.new(1.577, 1.177, 1.21),
				BrainSize = Vector3.new(0.632447, 0.370199, 0.468828),
				BrainRelative = CFrame.new(-0.00311279, 0.682037, 0.017874, 0.999999, 0, 0, 0, 0.999999, 0, 0, 0, 1),
				JungleModelScale = 0.6291,
				JungleModelRotation = Vector3.new(0, 63.3203, 0),
				JungleModelOffset = Vector3.new(0.0418, 0.8533, 0.0234)
			},
			["Fruli Tombolula"] = {
				Rarity = "Common",
				CPS = "8.1, 1",
				Image = "rbxassetid://118625122015586",
				BaconSize = Vector3.new(1.5, 1.129, 1.66),
				BrainSize = Vector3.new(0.619367, 0.409634, 0.664384),
				BrainRelative = CFrame.new(0.0924988, 0.312604, 0.205994, 0.912253, 0.00710594, 0.409565, 0, 0.99985, -0.0173475, -0.409626, 0.0158254, 0.912117),
				JungleModelScale = 0.5602,
				JungleModelRotation = Vector3.new(0, 55.4543, 0),
				JungleModelOffset = Vector3.new(0.1445, 0.4709, 0.1631)
			},
			["Gangster Caldarrostera"] = {
				Rarity = "Rare",
				CPS = "8.56667, 1",
				Image = "rbxassetid://134183756615045",
				BaconSize = Vector3.new(3.693, 1.705, 2.805),
				BrainSize = Vector3.new(2.32166, 0.873292, 1.60256),
				BrainRelative = CFrame.new(0, 1.16501, 0.263687, 0.999999, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.0782,
				JungleModelRotation = Vector3.new(0, 69.1259, 0),
				JungleModelOffset = Vector3.new(0.161, 1.562, 0.2017)
			},
			["Bobrito Tamburito"] = {
				Rarity = "Rare",
				CPS = "4.13333, 2",
				Image = "rbxassetid://102519007887599",
				BaconSize = Vector3.new(1.862, 1.318, 1.609),
				BrainSize = Vector3.new(0.535432, 0.302546, 0.45458),
				BrainRelative = CFrame.new(-0.0282288, 1.04654, 0.116844, 0.999203, -0.0398298, 0.00275347, 0.0395249, 0.996575, 0.0726378, -0.00563717, -0.0724709, 0.997353),
				JungleModelScale = 0.4353,
				JungleModelRotation = Vector3.new(-172.746, 68.9727, 163.719),
				JungleModelOffset = Vector3.new(0.0372, 1.157, 0.0178)
			},
			["Cacto Addobbato"] = {
				Rarity = "Rare",
				CPS = "5.5, 2",
				Image = "rbxassetid://74835763245372",
				BaconSize = Vector3.new(2.367, 1.667, 1.942),
				BrainSize = Vector3.new(1.27614, 0.755325, 0.752323),
				BrainRelative = CFrame.new(0, 0.592188, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.8861,
				JungleModelRotation = Vector3.new(0, 29.5957, 0),
				JungleModelOffset = Vector3.new(0.1801, 1.3843, 1.1265)
			},
			["Waterdino Cristallino"] = {
				Rarity = "Epic",
				CPS = "6.2, 2",
				Image = "rbxassetid://133173492250446",
				BaconSize = Vector3.new(2.714, 1.739, 2.665),
				BrainSize = Vector3.new(0.993405, 0.512445, 0.905079),
				BrainRelative = CFrame.new(0.0290527, 1.63926, 0.240448, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.6667,
				JungleModelRotation = Vector3.new(0, 79.8775, 0),
				JungleModelOffset = Vector3.new(0.0921, 1.8185, 0.1655)
			},
			["Pesto Orchestrioni"] = {
				Rarity = "Epic",
				CPS = "6.53333, 2",
				Image = "rbxassetid://75583931654479",
				BaconSize = Vector3.new(3.134, 2.058, 3.203),
				BrainSize = Vector3.new(1.5195, 1.58906, 1.68623),
				BrainRelative = CFrame.new(0, 0.421385, 0.229706, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 1.2132,
				JungleModelRotation = Vector3.new(-180, -63.1968, 180),
				JungleModelOffset = Vector3.new(-0.113, 0.401, 0.243)
			},
			["Pannaburro Torronburro"] = {
				Rarity = "Epic",
				CPS = "6.9, 2",
				Image = "rbxassetid://71156982924202",
				BaconSize = Vector3.new(3.756, 2.159, 3.514),
				BrainSize = Vector3.new(1.66544, 0.705558, 1.43563),
				BrainRelative = CFrame.new(0, 1.84909, 0.444672, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.1662,
				JungleModelRotation = Vector3.new(0, 20.387, 0),
				JungleModelOffset = Vector3.new(0.1493, 2.3507, 0.3198)
			},
			["Mangolini Pralinini"] = {
				Rarity = "Epic",
				CPS = "5.83333, 3",
				Image = "rbxassetid://140464210411611",
				BaconSize = Vector3.new(2.136, 1.587, 2.183),
				BrainSize = Vector3.new(1.09866, 0.586192, 1.12941),
				BrainRelative = CFrame.new(-0.0167542, 0.521006, 0.0731659, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.6924,
				JungleModelRotation = Vector3.new(-180, -63.1968, 180),
				JungleModelOffset = Vector3.new(-0.0677, 0.7243, 0.0851)
			},
			["Plan Red Pepperm\\195\\168d"] = {
				Rarity = "Legendary",
				CPS = "7.16667, 3",
				Image = "rbxassetid://119998270283944",
				BaconSize = Vector3.new(2.609, 1.457, 1.596),
				BrainSize = Vector3.new(1.35817, 0.588588, 0.880342),
				BrainRelative = CFrame.new(-0.0414429, 3.29713, 0.263535, 0.999996, -0.00282443, 4.90031e-05, 0.00282486, 0.999846, -0.017347, 0, 0.0173471, 0.99985),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(-0.3204, 63.1963, 0.3589),
				JungleModelOffset = Vector3.new(0.1398, 0.7724, -0.0436)
			},
			["Plan Blue Igloo"] = {
				Rarity = "Legendary",
				CPS = "7.6, 3",
				Image = "rbxassetid://130643298890387",
				BaconSize = Vector3.new(1.896, 1.23, 1.994),
				BrainSize = Vector3.new(0.937271, 0.557965, 0.782801),
				BrainRelative = CFrame.new(-0.000732422, 0.259134, -0.00335693, 0.999996, -0.00282443, 4.90029e-05, 0.00282485, 0.999846, -0.017347, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.78,
				JungleModelRotation = Vector3.new(179.6796, -63.1963, 179.6411),
				JungleModelOffset = Vector3.new(-0.1262, 0.5659, 0.1421)
			},
			["Capi Tacchino"] = {
				Rarity = "Legendary",
				CPS = "8.06667, 3",
				Image = "rbxassetid://114176076920208",
				BaconSize = Vector3.new(1.934, 1.184, 1.9),
				BrainSize = Vector3.new(0.926978, 0.528838, 0.765844),
				BrainRelative = CFrame.new(0, 1.52583, 0.216827, 1, 0, 0, 0, 1, -2.92063e-06, 0, 2.83122e-06, 1),
				JungleModelScale = 0.4092,
				JungleModelRotation = Vector3.new(0.0002, 15.158, 0),
				JungleModelOffset = Vector3.new(0.0477, 1.7178, 0.2212)
			},
			["Bambini Struffolini"] = {
				Rarity = "Legendary",
				CPS = "8.5, 3",
				Image = "rbxassetid://74564331517576",
				BaconSize = Vector3.new(1.674, 1.122, 1.177),
				BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
				BrainRelative = CFrame.new(0, 0.336517, -0.17923, 1, 0, 0, 0, 0.995877, 0.0907125, 0, -0.0907125, 0.995877),
				JungleModelScale = 0.7219,
				JungleModelRotation = Vector3.new(-4.8796, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0444, 0.6189, -0.0911)
			},
			["Elefantucci Marzapucci"] = {
				Rarity = "Legendary",
				CPS = "8.96667, 3",
				Image = "rbxassetid://96600336520110",
				BaconSize = Vector3.new(2.265, 1.32, 2.266),
				BrainSize = Vector3.new(1.03908, 0.479547, 0.902602),
				BrainRelative = CFrame.new(-0.0770874, 0.449631, 0.374756, 0.979497, 0, -0.201461, 0, 1, 1.23732e-06, 0.201461, -1.26322e-06, 0.979497),
				JungleModelScale = 0.7083,
				JungleModelRotation = Vector3.new(-0.0001, 81.6004, 0),
				JungleModelOffset = Vector3.new(-0.0074, 0.6846, 0.2808)
			},
			["Salamino Cotechino"] = {
				Rarity = "Legendary",
				CPS = "3.5, 4",
				Image = "rbxassetid://123014600360058",
				BaconSize = Vector3.new(2.605, 1.885, 2.426),
				BrainSize = Vector3.new(1.66167, 0.670431, 1.37561),
				BrainRelative = CFrame.new(0.026123, 0.639887, 0.199112, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.7992,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1204, 0.9025, 0.2082)
			},
			["Penguino Cacaosino"] = {
				Rarity = "Mythic",
				CPS = "3.76667, 4",
				Image = "rbxassetid://113725347407765",
				BaconSize = Vector3.new(3.804, 2.165, 3.724),
				BrainSize = Vector3.new(1.68813, 1.06662, 1.68185),
				BrainRelative = CFrame.new(0, 1.07624, 0.421432, 0.999997, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.999846),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(-180, -43.7855, 180),
				JungleModelOffset = Vector3.new(-0.1259, 1.4465, 0.2125)
			},
			["Capybara Melagrana"] = {
				Rarity = "Mythic",
				CPS = "4.6, 4",
				Image = "rbxassetid://130863253316726",
				BaconSize = Vector3.new(2.004, 1.152, 1.875),
				BrainSize = Vector3.new(0.750297, 0.398252, 0.741662),
				BrainRelative = CFrame.new(0, 0.341541, 0.26532, 1, 0, 0, 0, 0.934709, -0.355414, 0, 0.355413, 0.934709),
				JungleModelScale = 0.7229,
				JungleModelRotation = Vector3.new(20.8188, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0614, 0.5847, 0.4075)
			},
			["Bangello Caramello"] = {
				Rarity = "Mythic",
				CPS = "4.86667, 4",
				Image = "rbxassetid://137897551754271",
				BaconSize = Vector3.new(1.538, 1.046, 1.977),
				BrainSize = Vector3.new(0.874558, 0.460898, 0.920156),
				BrainRelative = CFrame.new(0, 0.468073, 0.0516968, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.608,
				JungleModelRotation = Vector3.new(-180, 17.7351, -180),
				JungleModelOffset = Vector3.new(-0.0493, 0.6313, 0.1376)
			},
			["Elefanto Incanto"] = {
				Rarity = "Mythic",
				CPS = "4.86667, 4",
				Image = "rbxassetid://78665136844531",
				BaconSize = Vector3.new(2.289, 1.537, 2.433),
				BrainSize = Vector3.new(1.3934, 0.644316, 1.5299),
				BrainRelative = CFrame.new(0, 0.437675, 0.244659, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.814,
				JungleModelRotation = Vector3.new(0, 29.5373, 0),
				JungleModelOffset = Vector3.new(0.1575, 0.714, 0.2499)
			},
			["Rinooccio Carbonoccio"] = {
				Rarity = "Mythic",
				CPS = "5.13333, 4",
				Image = "rbxassetid://131485990978992",
				BaconSize = Vector3.new(2.306, 1.495, 2.425),
				BrainSize = Vector3.new(0.841025, 0.521851, 0.837898),
				BrainRelative = CFrame.new(0, 0.350481, 0.052063, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.8034,
				JungleModelRotation = Vector3.new(180, -63.1968, 180),
				JungleModelOffset = Vector3.new(-0.0536, 0.6784, 0.0398)
			},
			["Pandaccini Mandorlini"] = {
				Rarity = "Godly",
				CPS = "5.72, 4",
				Image = "rbxassetid://72479223370695",
				BaconSize = Vector3.new(2.154, 1.29, 1.337),
				BrainSize = Vector3.new(0.82011, 0.437445, 0.616266),
				BrainRelative = CFrame.new(-0.0307007, 0.428468, 0.142609, 1, 0.000208795, 0, -0.000208795, 1, 0, 0, 0, 1),
				JungleModelScale = 0.5198,
				JungleModelRotation = Vector3.new(0.0237, 63.1968, -0.0265),
				JungleModelOffset = Vector3.new(0.0413, 0.6016, 0.1567)
			},
			["Octopusini Confettini"] = {
				Rarity = "Godly",
				CPS = "6.16, 4",
				Image = "rbxassetid://129786418122246",
				BaconSize = Vector3.new(4.298, 1.99, 3.563),
				BrainSize = Vector3.new(1.1191, 0.668542, 1.02314),
				BrainRelative = CFrame.new(-0.0346375, 1.02989, 0.224915, 0.999998, 0, 0, 0, 0.99985, -0.0173472, 0, 0.0173472, 0.999846),
				JungleModelScale = 1.3397,
				JungleModelRotation = Vector3.new(-180, -63.1965, 180),
				JungleModelOffset = Vector3.new(-0.2355, 1.1806, 0.2606)
			},
			["Orangutini Mandarini"] = {
				Rarity = "Godly",
				CPS = "7.48, 4",
				Image = "rbxassetid://113352192000820",
				BaconSize = Vector3.new(1.542, 1.025, 1.357),
				BrainSize = Vector3.new(0.909909, 0.502452, 0.686852),
				BrainRelative = CFrame.new(0, 0.461722, 0.145775, 1, 0, 0, 0, 1, 0, 0, 0, 0.999999),
				JungleModelScale = 0.522,
				JungleModelRotation = Vector3.new(0.0001, 79.7193, -0.0001),
				JungleModelOffset = Vector3.new(0.0398, 0.5802, 0.0663)
			},
			["Tuff Toucan Panfruttan"] = {
				Rarity = "Secret",
				CPS = "1.1, 5",
				Image = "rbxassetid://115469119977452",
				BaconSize = Vector3.new(2.562, 1.4, 2.109),
				BrainSize = Vector3.new(1.391, 0.70172, 1.15374),
				BrainRelative = CFrame.new(0.0221558, 0.511369, 0.200531, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1665, 0.7913, 0.1321)
			},
			["Fryuro Panpepuro"] = {
				Rarity = "Secret",
				CPS = "2.26, 5",
				Image = "rbxassetid://138026812039981",
				BaconSize = Vector3.new(4.402, 3.271, 4.499),
				BrainSize = Vector3.new(2.78375, 1.21993, 2.98608),
				BrainRelative = CFrame.new(0, 1.03681, 0.295731, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 1.6212,
				JungleModelRotation = Vector3.new(180, -51.7285, 180),
				JungleModelOffset = Vector3.new(-0.1869, 1.2482, -0.3638)
			},
			["Burguro Zamp\\195\\178nuro"] = {
				Rarity = "Secret",
				CPS = "2.445, 5",
				Image = "rbxassetid://95284568058986",
				BaconSize = Vector3.new(4.257, 3.163, 4.352),
				BrainSize = Vector3.new(2.6896, 1.12939, 2.49404),
				BrainRelative = CFrame.new(-0.000488281, 1.0486, 0.469147, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 1.3478,
				JungleModelRotation = Vector3.new(0, 80.0718, 0),
				JungleModelOffset = Vector3.new(0.0529, 1.5507, 0.2972)
			},
			["Zibra Zubra Zuccherini"] = {
				Rarity = "Secret",
				CPS = "2.635, 5",
				Image = "rbxassetid://94350859341168",
				BaconSize = Vector3.new(1.481, 1.177, 1.473),
				BrainSize = Vector3.new(0.439805, 0.409773, 0.558651),
				BrainRelative = CFrame.new(0.0211792, 0.79789, 0.245337, 0.999999, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.559,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.1127, 0.5437, 0.0094)
			},
			["Cavallo Granballo"] = {
				Rarity = "Secret",
				CPS = "2.825, 5",
				Image = "rbxassetid://88410580756728",
				BaconSize = Vector3.new(1.4, 1.041, 1.432),
				BrainSize = Vector3.new(0.714364, 0.472463, 0.766285),
				BrainRelative = CFrame.new(0, 0.364712, 0.0523224, 1, -1.42477e-06, 0, 1.43051e-06, 0.995985, -0.0895193, 0, 0.0895209, 0.995983),
				JungleModelScale = 0.504,
				JungleModelRotation = Vector3.new(4.0049, -26.8033, 0.0001),
				JungleModelOffset = Vector3.new(0.0183, 0.5243, 0.168)
			},
			["Gorillo Croccantillo"] = {
				Rarity = "Secret",
				CPS = "3.01, 5",
				Image = "rbxassetid://116539711186502",
				BaconSize = Vector3.new(1.78, 1.184, 1.681),
				BrainSize = Vector3.new(0.938798, 0.494918, 0.957926),
				BrainRelative = CFrame.new(0.0201416, 0.428753, 0.155319, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.6168,
				JungleModelRotation = Vector3.new(-180, 84.1078, 180),
				JungleModelOffset = Vector3.new(0.087, 0.6586, 0.1213)
			},
			["Tralalerita Befanita"] = {
				Rarity = "Divine",
				CPS = "4.08571, 5",
				Image = "rbxassetid://93807524427696",
				BaconSize = Vector3.new(1.877, 1.518, 2.068),
				BrainSize = Vector3.new(0.793435, 0.601317, 0.68251),
				BrainRelative = CFrame.new(0, 0.286711, -0.179672, 1, 0, 0, 0, 0.985637, -0.168877, 0, 0.168877, 0.985637),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(-19.3965, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1053, 0.8606, 0.386)
			},
			["Peant Pinolant"] = {
				Rarity = "Divine",
				CPS = "4.30286, 5",
				Image = "rbxassetid://94707202174538",
				BaconSize = Vector3.new(4.187, 2.144, 4.174),
				BrainSize = Vector3.new(1.26632, 0.786014, 1.23389),
				BrainRelative = CFrame.new(0, 1.74577, 0.417366, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 1.4275,
				JungleModelRotation = Vector3.new(-180, -63.1968, -180),
				JungleModelOffset = Vector3.new(-0.1148, 2.226, 0.4288)
			},
			["Dipperi Anolini"] = {
				Rarity = "Divine",
				CPS = "6.05714, 4",
				Image = "rbxassetid://94609830417949",
				BaconSize = Vector3.new(4.367, 2.702, 3.032),
				BrainSize = Vector3.new(1.02284, 0.687118, 1.15135),
				BrainRelative = CFrame.new(0, 2.95974, 0.342743, 1, 0, 0, 0, 0.99985, -0.0173474, 0, 0.0173474, 0.99985),
				JungleModelScale = 0.7248,
				JungleModelRotation = Vector3.new(-180, -23.0587, 180),
				JungleModelOffset = Vector3.new(-0.1161, 3.1342, 0.2957)
			},
			["Rexosaurus Krampusaurus"] = {
				Rarity = "Divine",
				CPS = "6.8, 4",
				Image = "rbxassetid://95372444293242",
				BaconSize = Vector3.new(2.482, 1.844, 2.537),
				BrainSize = Vector3.new(0.98118, 0.395231, 0.844008),
				BrainRelative = CFrame.new(0, 0.553368, 0.23056, 1, 0, 0, 0, 0.988594, -0.150605, 0, 0.150605, 0.988594),
				JungleModelScale = 0.7714,
				JungleModelRotation = Vector3.new(7.668, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0897, 0.7222, 0.2012)
			},
			["1x1x1x1 Avventuno"] = {
				Rarity = "Divine",
				CPS = "7.6, 4",
				Image = "rbxassetid://87013822533651",
				BaconSize = Vector3.new(2.306, 1.495, 2.425),
				BrainSize = Vector3.new(1.20061, 0.714732, 1.20314),
				BrainRelative = CFrame.new(0.0137939, 0.452177, 0.382706, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.8986,
				JungleModelRotation = Vector3.new(180, -63.1968, 180),
				JungleModelOffset = Vector3.new(-0.0534, 0.7712, 0.4109)
			},
			["Alessio Presepio"] = {
				Rarity = "Hacked",
				CPS = "8.35714, 4",
				Image = "rbxassetid://98136031692479",
				BaconSize = Vector3.new(3.802, 2.529, 3.59),
				BrainSize = Vector3.new(2.23924, 1.09267, 2.05734),
				BrainRelative = CFrame.new(0, 1.41279, 0.441406, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.2695,
				JungleModelRotation = Vector3.new(0, 52.7246, 0),
				JungleModelOffset = Vector3.new(0.12, 1.8719, 0.2613)
			},
			["Tripi Tropi Tropa Sciroppa"] = {
				Rarity = "Hacked",
				CPS = "8.71429, 4",
				Image = "rbxassetid://107338807992641",
				BaconSize = Vector3.new(1.492, 1.237, 1.873),
				BrainSize = Vector3.new(0.840061, 0.530163, 0.809421),
				BrainRelative = CFrame.new(-0.00994873, 0.377834, 0.195045, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.686,
				JungleModelRotation = Vector3.new(-180, 55.7401, -180),
				JungleModelOffset = Vector3.new(0.0482, 0.6071, 0.1604)
			},
			["SWAG SODA Capodannoda"] = {
				Rarity = "Hacked",
				CPS = "9.21429, 4",
				Image = "rbxassetid://107224217079606",
				BaconSize = Vector3.new(2.684, 1.922, 2.771),
				BrainSize = Vector3.new(1.28602, 0.726874, 1.1826),
				BrainRelative = CFrame.new(0, 0.814594, 0.232521, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(-180, 88.0254, -180),
				JungleModelOffset = Vector3.new(0.0917, 1.1209, 0.149)
			},
			["Stoppo Luminino Lampioncino"] = {
				Rarity = "Hacked",
				CPS = "9.78571, 4",
				Image = "rbxassetid://136547241284061",
				BaconSize = Vector3.new(1.896, 1.23, 1.994),
				BrainSize = Vector3.new(1.07744, 0.681293, 1.07343),
				BrainRelative = CFrame.new(-0.0103455, 0.471361, 0.159096, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.6563,
				JungleModelRotation = Vector3.new(0, -66.9721, 0),
				JungleModelOffset = Vector3.new(-0.0597, 0.664, 0.191)
			},
			["Los Primos Blue Invern\\195\\185"] = {
				Rarity = "Hacked",
				CPS = "1.35714, 5",
				Image = "rbxassetid://114369403476407",
				BaconSize = Vector3.new(3.196, 1.844, 2.954),
				BrainSize = Vector3.new(1.48505, 0.598196, 1.15135),
				BrainRelative = CFrame.new(0.628523, 0.0160217, -0.323395, 0, 0.99985, -0.0173471, 0.998778, 0.000857086, 0.0494163, 0.0494237, -0.0173259, -0.998628),
				JungleModelScale = 1.0803,
				JungleModelRotation = Vector3.new(99.8648, 0, -90),
				JungleModelOffset = Vector3.new(0.88, -0.083, -0.3649)
			},
			["Cactus Pingu Alber\\195\\185"] = {
				Rarity = "Hacked",
				CPS = "1.68571, 5",
				Image = "rbxassetid://115932064038938",
				BaconSize = Vector3.new(1.916, 1.424, 1.959),
				BrainSize = Vector3.new(1.13239, 0.742085, 1.28366),
				BrainRelative = CFrame.new(0.000244141, 0.589092, 0.151077, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.7925,
				JungleModelRotation = Vector3.new(180, -63.1967, 180),
				JungleModelOffset = Vector3.new(-0.0781, 0.8141, 0.1999)
			},
			["Karkerkar Kurkur Pellicci\\195\\185r"] = {
				Rarity = "OG",
				CPS = "3.8, 5",
				Image = "rbxassetid://74430733418565",
				BaconSize = Vector3.new(3.179, 1.32, 0.834),
				BrainSize = Vector3.new(1.08235, 0.383888, 0.262388),
				BrainRelative = CFrame.new(0, 0.550356, 0.0765686, 1, 0, 0, 0, 1, 0, 0, 0, 0.999997),
				JungleModelScale = 1.1827,
				JungleModelRotation = Vector3.new(0, 63.1966, 0),
				JungleModelOffset = Vector3.new(0.0947, -1.5684, -1.3494)
			},
			["Blackhole Goat Panfortotto"] = {
				Rarity = "OG",
				CPS = "3.82727, 5",
				Image = "rbxassetid://99845322533852",
				BaconSize = Vector3.new(1.379, 0.804, 1.379),
				BrainSize = Vector3.new(0.753339, 0.387212, 0.540838),
				BrainRelative = CFrame.new(0, 0.304257, 0.164017, 1, 0, 0, 0, 1, 0, 0, 0, 1)
			},
			["Cappuccino Giocattolino"] = {
				Rarity = "OG",
				CPS = "4.14545, 5",
				Image = "rbxassetid://108080211617947",
				BaconSize = Vector3.new(2.735, 1.4, 2.907),
				BrainSize = Vector3.new(2.55297, 1.29481, 2.37211),
				BrainRelative = CFrame.new(0, 1.46946, 0.270889, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.192,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1311, 2.0165, 0.1554)
			},
			["Compactoroni Decoroni"] = {
				Rarity = "OG",
				CPS = "4.14545, 5",
				Image = "rbxassetid://70788570899155",
				BaconSize = Vector3.new(2.425, 1.32, 0.697),
				BrainSize = Vector3.new(1.28001, 0.624581, 0.209968),
				BrainRelative = CFrame.new(0.00921631, 0.0431719, -0.0421295, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.4699,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.0414, 0.5963, 0.0145)
			},
			["Chillin Chilli Frollilli"] = {
				Rarity = "OG",
				CPS = "6.80909, 5",
				Image = "rbxassetid://132356234836431",
				BaconSize = Vector3.new(2.265, 1.32, 2.266),
				BrainSize = Vector3.new(1.12885, 0.465903, 1.08761),
				BrainRelative = CFrame.new(0.00238037, 0.733936, 0.219711, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.9267,
				JungleModelRotation = Vector3.new(0, 35.5101, 0),
				JungleModelOffset = Vector3.new(0.1034, 0.864, 0.2401)
			},
			["Crazylone Cenone"] = {
				Rarity = "OG",
				CPS = "6.97273, 5",
				Image = "rbxassetid://136375472912042",
				BaconSize = Vector3.new(4, 1.583, 1.515),
				BrainSize = Vector3.new(1.74036, 0.752217, 0.719631),
				BrainRelative = CFrame.new(0, 1.32458, 0.237854, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.8562,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1699, 1.605, 0.2419)
			},
			["Corn Sahur Schiacciat\\195\\185r"] = {
				Rarity = "OG",
				CPS = "6.87273, 5",
				Image = "rbxassetid://121320657501801",
				BaconSize = Vector3.new(2.298, 1.49, 2.563),
				BrainSize = Vector3.new(1.51239, 1.38235, 1.46819),
				BrainRelative = CFrame.new(0.0308533, 0.74651, 0.260788, 1, 0, 0, 0, 0.999849, -0.0173471, 0, 0.0173471, 0.999849),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 63.1969, 0),
				JungleModelOffset = Vector3.new(0.1859, 0.8468, 0.1227)
			},
			["Dragonfrutina Poinsettina"] = {
				Rarity = "Celestial",
				CPS = "1.5, 6",
				Image = "rbxassetid://93999026683872",
				BaconSize = Vector3.new(1.503, 1.088, 1.4),
				BrainSize = Vector3.new(1.05345, 0.492312, 0.977374),
				BrainRelative = CFrame.new(-0.0192871, 0.355253, 0.0572357, 1, 0, 0, 0, 0.994853, 0.101328, 0, -0.101328, 0.994853),
				JungleModelScale = 0.499,
				JungleModelRotation = Vector3.new(-3.5495, 10.0834, 0),
				JungleModelOffset = Vector3.new(0.028, 0.5264, 0.136)
			},
			["Guerriro Canterino"] = {
				Rarity = "Celestial",
				CPS = "1.55, 6",
				Image = "rbxassetid://124251416074815",
				BaconSize = Vector3.new(2.11, 1.184, 1.317),
				BrainSize = Vector3.new(1.54246, 0.577769, 0.574685),
				BrainRelative = CFrame.new(0.0315552, 0.517138, 0.210495, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.6027,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0962, 0.6869, 0.1796)
			},
			["Krupuk Pagi Pagi Omaggi"] = {
				Rarity = "Celestial",
				CPS = "1.71, 6",
				Image = "rbxassetid://113308893034211",
				BaconSize = Vector3.new(2.732, 1.786, 1.183),
				BrainSize = Vector3.new(2.32166, 0.873292, 0.900287),
				BrainRelative = CFrame.new(0, 0.367566, 0.172562, 1, 0, 0, 0, 0.999964, -0.00847563, 0, 0.00847563, 0.999964),
				JungleModelScale = 0.5583,
				JungleModelRotation = Vector3.new(0.4856, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0981, 0.8232, 0.1611)
			},
			["Beluga Beluga Meringuga"] = {
				Rarity = "Celestial",
				CPS = "1.83, 6",
				Image = "rbxassetid://90655155873559",
				BaconSize = Vector3.new(2.633, 1.836, 2.548),
				BrainSize = Vector3.new(1.33522, 0.597653, 1.31985),
				BrainRelative = CFrame.new(0.0252075, 0.693729, 0.228729, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(179.9999, 87.3418, -179.9999),
				JungleModelOffset = Vector3.new(0.0946, 0.9801, 0.2079)
			},
			["Tralaledon Cappon"] = {
				Rarity = "Celestial",
				CPS = "1.99, 6",
				Image = "rbxassetid://81297633700434",
				BaconSize = Vector3.new(2.237, 1.286, 2.094),
				BrainSize = Vector3.new(0.940057, 0.398252, 0.741662),
				BrainRelative = CFrame.new(-0.0155029, 0.394892, -0.175354, 1, 0, 0, 0, 0.98883, 0.14905, 0, -0.14905, 0.98883),
				JungleModelScale = 0.7886,
				JungleModelRotation = Vector3.new(168.2871, 63.6485, -180),
				JungleModelOffset = Vector3.new(0.0301, 0.6899, -0.3155)
			},
			["Anpali Focolari"] = {
				Rarity = "Celestial",
				CPS = "2.41, 6",
				Image = "rbxassetid://120139903987957",
				BaconSize = Vector3.new(3.598, 2.203, 3.058),
				BrainSize = Vector3.new(2.184, 0.626543, 1.42844),
				BrainRelative = CFrame.new(0.045105, 0.792632, 0.350632, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.0644,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.1596, 1.087, 0.2646)
			},
			["Los Primos Pacchettinos"] = {
				Rarity = "Celestial",
				CPS = "2.57, 6",
				Image = "rbxassetid://96434582186564",
				BaconSize = Vector3.new(2.6, 1.4, 2.5),
				BrainSize = Vector3.new(1.69837, 0.553528, 1.11357),
				BrainRelative = CFrame.new(0, 0.481956, 0.22451, 1, 0, 0, 0, 0.99985, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.805,
				JungleModelRotation = Vector3.new(180, -40.6967, 180),
				JungleModelOffset = Vector3.new(-0.0105, 0.7375, 0.2468)
			},
			["Mastodontico Telecantico"] = {
				Rarity = "Celestial",
				CPS = "2.74, 6",
				Image = "rbxassetid://105525032045076",
				BaconSize = Vector3.new(3.994, 1.739, 2.446),
				BrainSize = Vector3.new(1.05323, 0.561792, 0.791445),
				BrainRelative = CFrame.new(0, 0.651345, 0.166229, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.084,
				JungleModelRotation = Vector3.new(0, 70.7699, 0),
				JungleModelOffset = Vector3.new(0.0828, 0.9712, 0.1381)
			},
			["Espresso Marronioni"] = {
				Rarity = "Eternal",
				CPS = "3.12, 6",
				Image = "rbxassetid://88046233717490",
				BaconSize = Vector3.new(3.6, 3, 6),
				BrainSize = Vector3.new(3.37569, 2.09459, 3.36314),
				BrainRelative = CFrame.new(0.000793457, 1.39419, 0.649872, 1, 0, 0, 0, 0.99985, -0.0173473, 0, 0.0173473, 0.99985),
				JungleModelScale = 2.0951,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.2266, 1.7652, 0.5147)
			},
			["Professora 67 Letterette"] = {
				Rarity = "Eternal",
				CPS = "4.4, 6",
				Image = "rbxassetid://93687637770179",
				BaconSize = Vector3.new(4.8, 2, 2),
				BrainSize = Vector3.new(0.886322, 0.586192, 0.950742),
				BrainRelative = CFrame.new(0.0370483, 1.11802, 0.0944672, 0.999996, 0, 0, 0, 0.999846, -0.0173473, 0, 0.0173473, 0.99985),
				JungleModelScale = 1.157,
				JungleModelRotation = Vector3.new(0, 63.1963, 0),
				JungleModelOffset = Vector3.new(0.0966, 1.6008, 0.1564)
			},
			["Astro Tim Cherubim"] = {
				Rarity = "Eternal",
				CPS = "4.72, 6",
				Image = "rbxassetid://75830438190239",
				BaconSize = Vector3.new(2, 1.4, 2.2),
				BrainSize = Vector3.new(0.886322, 0.586192, 0.708164),
				BrainRelative = CFrame.new(0.01297, 0.306839, 0.0632706, 1, 0, 0, 0, 0.999968, 0.00801402, 0, -0.00801402, 0.999968),
				JungleModelScale = 0.5896,
				JungleModelRotation = Vector3.new(0, 69.8731, 0),
				JungleModelOffset = Vector3.new(0.0533, 0.5636, 0.0372)
			},
			["Dumbelloni Pomponi"] = {
				Rarity = "Eternal",
				CPS = "5.53, 6",
				Image = "rbxassetid://127914516405379",
				BaconSize = Vector3.new(2.2, 2, 3.8),
				BrainSize = Vector3.new(1.26632, 0.786014, 1.23389),
				BrainRelative = CFrame.new(-0.0502625, 1.03085, 0.319016, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985),
				JungleModelScale = 1,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0424, 1.3016, 0.3208)
			},
			["Baba Yaga Epifaniaga"] = {
				Rarity = "Eternal",
				CPS = "6.33, 6",
				Image = "rbxassetid://111614045031449",
				BaconSize = Vector3.new(1.6, 1, 2),
				BrainSize = Vector3.new(0.855164, 0.344471, 0.663004),
				BrainRelative = CFrame.new(0, 0.366631, 0.0172958, 0.999999, 0, 0, 0, 0.999848, -0.0173471, 0, 0.0173471, 0.99985),
				JungleModelScale = 0.4532,
				JungleModelRotation = Vector3.new(0, 63.1966, 0),
				JungleModelOffset = Vector3.new(0.0702, 0.5104, -0.0359)
			},
			["Don Tiramisotto Ricciarellotto"] = {
				Rarity = "Eternal",
				CPS = "7.14, 6",
				Image = "rbxassetid://85677766301931",
				BaconSize = Vector3.new(2.2, 1.8, 4),
				BrainSize = Vector3.new(2.3177, 1.23148, 2.44957),
				BrainRelative = CFrame.new(0, 0.958533, 0.242676, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.2892,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1118, 1.3103, 0.1024)
			},
			["Kicky Frosticky"] = {
				Rarity = "Eternal",
				CPS = "7.95, 6",
				Image = "rbxassetid://89159152808078",
				BaconSize = Vector3.new(4, 2.2, 3.8),
				BrainSize = Vector3.new(1.26587, 0.715485, 1.16407),
				BrainRelative = CFrame.new(0, 0.740039, 0.304482, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.4505,
				JungleModelRotation = Vector3.new(0, -9.6834, 0),
				JungleModelOffset = Vector3.new(0.166, 0.8388, 0.2809)
			},
			["Smelloni Garofoloni"] = {
				Rarity = "Eternal",
				CPS = "8.76, 6",
				Image = "rbxassetid://138873463359594",
				BaconSize = Vector3.new(2.2, 1.8, 4),
				BrainSize = Vector3.new(1.34755, 0.621911, 1.17056),
				BrainRelative = CFrame.new(0, 1.06795, 0.151604, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.9339,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.1199, 1.3794, 0.1802)
			},
			["Barbelloni Ciondoloni"] = {
				Rarity = "Eternal",
				CPS = "9.57, 6",
				Image = "rbxassetid://109199435816018",
				BaconSize = Vector3.new(1.8, 1.8, 3.6),
				BrainSize = Vector3.new(1.17539, 0.742272, 1.26088),
				BrainRelative = CFrame.new(0, 0.925953, 0.329018, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.99985)
			},
			["Lucky Fella Lotterella"] = {
				Rarity = "Abyssal",
				CPS = "1.5, 7",
				Image = "rbxassetid://73608149485375",
				BaconSize = Vector3.new(1.982, 1.739, 3.843),
				BrainSize = Vector3.new(1.785, 0.701, 1.705),
				BrainRelative = CFrame.new(0, 0.982384, 0.319511, 1, 0, 0, 0, 0.999998, 0, 0, 0, 0.999998),
				JungleModelScale = 1.2989,
				JungleModelRotation = Vector3.new(0, 28.0142, 0),
				JungleModelOffset = Vector3.new(0.2081, 1.3441, 0.3217)
			},
			["Coinator Baconator Porchettator"] = {
				Rarity = "Abyssal",
				CPS = "1.96, 7",
				Image = "rbxassetid://84081495979087",
				BaconSize = Vector3.new(2.645, 2.32, 5.128),
				BrainSize = Vector3.new(2.119, 0.948, 2.129),
				BrainRelative = CFrame.new(0, 1.076244, 0.535889, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.3114,
				JungleModelRotation = Vector3.new(0, 63.1968, 0),
				JungleModelOffset = Vector3.new(0.149, 1.7816, 0.3402)
			},
			["Dribbloni Spaghetti Tortelletti"] = {
				Rarity = "Abyssal",
				CPS = "6.5, 7",
				Image = "rbxassetid://123022890311303",
				BaconSize = Vector3.new(1.607, 1.409, 3.115),
				BrainSize = Vector3.new(0.815, 0.415, 0.864),
				BrainRelative = CFrame.new(-0.026855, 1.930862, 0.26358, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.762,
				JungleModelRotation = Vector3.new(0, 72.8598, 0),
				JungleModelOffset = Vector3.new(0.016, 2.2122, 0.302)
			},
			["Divinello Arcangiello"] = {
				Rarity = "Abyssal",
				CPS = "7.5, 7",
				Image = "rbxassetid://74174439241412",
				BaconSize = Vector3.new(2.102, 1.611, 1.853),
				BrainSize = Vector3.new(2.831, 0.94, 0.547),
				BrainRelative = CFrame.new(0, 1.22184, 0.284676, 1, 0, 0, 0, 1, 0, 0, 0, 0.999999),
				JungleModelScale = 0.6699,
				JungleModelRotation = Vector3.new(-90, -87.7448, 0),
				JungleModelOffset = Vector3.new(-0.0083, 1.0875, -0.3235)
			},
			["Pulcino Coristino"] = {
				Rarity = "Abyssal",
				CPS = "9, 7",
				Image = "rbxassetid://129548550635058",
				BaconSize = Vector3.new(1.533, 1.274, 2.674),
				BrainSize = Vector3.new(1.217, 0.62, 1.195),
				BrainRelative = CFrame.new(0, 0.490501, 0.171623, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.6643,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0.0773, 0.7814, 0.1133)
			},
			["Cordraculo Miraculo"] = {
				Rarity = "Abyssal",
				CPS = "3.06, 7",
				Image = "rbxassetid://73429268395068",
				BaconSize = Vector3.new(1.229, 1, 2.189),
				BrainSize = Vector3.new(0.848048, 0.431914, 0.810255),
				BrainRelative = CFrame.new(0.00041008, 0.506024, 0.27301, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.5525,
				JungleModelRotation = Vector3.new(0, 5.625, 0),
				JungleModelOffset = Vector3.new(0.0491, 0.7304, 0.1943)
			},
			["Harpini Serafini"] = {
				Rarity = "Abyssal",
				CPS = "3.45, 7",
				Image = "rbxassetid://105555862705402",
				BaconSize = Vector3.new(0.73, 0.594, 1.315),
				BrainSize = Vector3.new(0.535938, 0.272955, 0.512054),
				BrainRelative = CFrame.new(0.00379753, 0.304279, 0.251757, 1, 0, 0, 0, 0.998968, 0.0454246, 0, -0.0454246, 0.998968),
				JungleModelScale = 0.3469,
				JungleModelRotation = Vector3.new(-1.6343, 0, 0),
				JungleModelOffset = Vector3.new(0.0196, 0.4419, 0.1501)
			},
			["Tubafante Fanfarante"] = {
				Rarity = "Abyssal",
				CPS = "1.3, 8",
				Image = "rbxassetid://110704218414860",
				BaconSize = Vector3.new(2.143, 1.58, 3.247),
				BrainSize = Vector3.new(1.69466, 0.72972, 1.54666),
				BrainRelative = CFrame.new(0.00041199, 0.867444, 0.290943, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.7682,
				JungleModelRotation = Vector3.new(0, 50.625, 0),
				JungleModelOffset = Vector3.new(0.1713, 1.2124, 0.3758)
			},
			["OctoDJ Remixmas"] = {
				Rarity = "Abyssal",
				CPS = "1.43, 8",
				Image = "rbxassetid://113495460408967",
				BaconSize = Vector3.new(2, 1.628, 3.563),
				BrainSize = Vector3.new(1.78545, 1.09772, 1.70588),
				BrainRelative = CFrame.new(0.0392799, 0.856257, 0.434803, 1, -0.0027263, 0, 0.0027263, 0.995185, -0.0979791, 0, 0.0979791, 0.995188),
				JungleModelScale = 0.9897,
				JungleModelRotation = Vector3.new(5.6228, 0.0077, 0.157),
				JungleModelOffset = Vector3.new(0.1199, 1.2195, 0.4328)
			},
			["Turtinella Carillonella"] = {
				Rarity = "Abyssal",
				CPS = "1.55, 8",
				Image = "rbxassetid://84451536645527",
				BaconSize = Vector3.new(1.229, 1, 2.189),
				BrainSize = Vector3.new(1.12594, 0.7126, 1.20181),
				BrainRelative = CFrame.new(0.0446777, 0.275754, 0.263287, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 0.5869,
				JungleModelRotation = Vector3.new(0, 0, 0),
				JungleModelOffset = Vector3.new(0.0964, 0.6225, 0.2157)
			},
			["Dolla Dolla Bill Scintill"] = {
				Rarity = "Abyssal",
				CPS = "5.28, 7",
				Image = "rbxassetid://79117917144363",
				BaconSize = Vector3.new(1.562, 1.38, 1.761),
				BrainSize = Vector3.new(1.406872, 0.726364, 1.362633),
				BrainRelative = CFrame.new(0.121964, 1.362638, 0.202911, 0.986417, 0.029016, -0.161679, -0.008283, 0.991809, 0.127461, 0.164053, -0.12439, 0.978577),
				JungleModelScale = 1.1848,
				JungleModelRotation = Vector3.new(-11.5591, -89.6054, -91.965),
				JungleModelOffset = Vector3.new(-0.0895, -0.171, 1.0965)
			},
			["Los Computerinis Follettinis"] = {
				Rarity = "Abyssal",
				CPS = "5.44, 7",
				Image = "rbxassetid://75537592906681",
				SpecialBacon = {
					Bacon1 = Vector3.new(1.989, 1.68, 3.561),
					Bacon2 = Vector3.new(1.989, 1.68, 3.561),
					Bacon3 = Vector3.new(1.989, 1.68, 3.561)
				},
				BrainSize = Vector3.new(1.575778, 0.80255, 1.505554),
				BrainRelative = CFrame.new(0, 1.030737, 0.300003, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.1848,
				JungleModelRotation = Vector3.new(0, 78.75, 0),
				JungleModelOffset = Vector3.new(0.0934, 1.0886, 0.35)
			},
			["Gorillone Formaggioso Budinoso"] = {
				Rarity = "Cosmic",
				CPS = "7.7, 7",
				Image = "rbxassetid://82547268096853",
				BaconSize = Vector3.new(1.562, 1.68, 3.561),
				BrainSize = Vector3.new(1.635493, 1.50255, 1.518343),
				BrainRelative = CFrame.new(0.013748, 1.038313, 0.387573, 0.999603, 0.005661, 0.027618, -0.002764, 0.99459, -0.103839, -0.028056, 0.103721, 0.994211),
				JungleModelScale = 1.1848,
				JungleModelRotation = Vector3.new(1.3161, 80.4163, 28.3159),
				JungleModelOffset = Vector3.new(0.1769, 0.64, 1.1718)
			},
			["Hot Dawg Yulehawg"] = {
				Rarity = "Cosmic",
				CPS = "7.7, 7",
				Image = "rbxassetid://138638742081095",
				BaconSize = Vector3.new(1.989, 1.68, 3.561),
				BrainSize = Vector3.new(1.554433, 0.80255, 1.505554),
				BrainRelative = CFrame.new(0.042702, 0.90509, 0.090103, 1, 0, 0, 0, 0.997627, 0.06886, 0, -0.06886, 0.997627),
				JungleModelScale = 1.1848,
				JungleModelRotation = Vector3.new(3.3032, 117.8558, -3.0386),
				JungleModelOffset = Vector3.new(0.1382, 1.0568, -0.1266)
			},
			["Triregnus Incensus"] = {
				Rarity = "Cosmic",
				CPS = "8.47, 7",
				Image = "rbxassetid://91291503048199",
				BaconSize = Vector3.new(1.338, 1.206, 2.258),
				BrainSize = Vector3.new(1.269, 0.927, 1.069),
				BrainRelative = CFrame.new(0.0408172607, 0.577112198, 0.176239014, 0.999602556, -0.00225990359, 0.0281016137, 4.30271029e-07, 0.996783257, 0.0801449493, -0.0281923413, -0.0801130533, 0.996387124),
				JungleModelScale = 1.101,
				JungleModelRotation = Vector3.new(0, -33.75, 0),
				JungleModelOffset = Vector3.new(0.255, 0.915, 0.042)
			},
			["Rockokoko Coccocoro"] = {
				Rarity = "Cosmic",
				CPS = "8.47, 7",
				Image = "rbxassetid://131729521613126",
				BaconSize = Vector3.new(0.541, 0.861, 1.722),
				BrainSize = Vector3.new(0.575778, 1, 0.814467),
				BrainRelative = CFrame.new(0, 0.66308, -0.039932, 1, 0, 0, 0, 0.995185, 0.098016, 0, -0.098016, 0.995185),
				JungleModelScale = 0.5724,
				JungleModelRotation = Vector3.new(-5.5165, -11.303, 1.1008),
				JungleModelOffset = Vector3.new(0.0373, 0.6012, -0.0177)
			},
			["Pinecolo Speziacolo"] = {
				Rarity = "Cosmic",
				CPS = "8.47, 7",
				Image = "rbxassetid://113722525382150",
				BaconSize = Vector3.new(3.662, 3.842, 5.873),
				BrainSize = Vector3.new(1.941806, 1.00255, 1.880747),
				BrainRelative = CFrame.new(6.1e-05, 2.686428, 0.308777, 1, 0, 0.000199, 0, 0.999801, 0.019931, -0.000199, -0.019931, 0.999801),
				JungleModelScale = 1.5169,
				JungleModelRotation = Vector3.new(-0.7245, 50.642, -0.8828),
				JungleModelOffset = Vector3.new(0.1435, 2.97, 0.4255)
			},
			["Test Test Test Post\\195\\168st"] = {
				Rarity = "Cosmic",
				CPS = "9.24, 7",
				Image = "rbxassetid://95548825959385",
				BaconSize = Vector3.new(2.286, 2.061, 3.858),
				BrainSize = Vector3.new(2.8, 1.445732, 2.712142),
				BrainRelative = CFrame.new(0.0646820068, 0.929662704, 0.448577881, 1, -4.1984201e-08, 1.0325931e-06, 9.99745495e-08, 0.998418152, -0.0562237352, -1.028611e-06, 0.0562237352, 0.998418212),
				JungleModelScale = 1.442,
				JungleModelRotation = Vector3.new(0, -33.75, 0),
				JungleModelOffset = Vector3.new(0.312, 1.322, 0.09)
			},
			["Deer Misterioso Solstizioso"] = {
				Rarity = "Cosmic",
				CPS = "9.24, 7",
				Image = "rbxassetid://73284124312512",
				BaconSize = Vector3.new(0.876, 0.919, 1.605),
				BrainSize = Vector3.new(0.584721, 0.551446, 0.77215),
				BrainRelative = CFrame.new(0, 0.467312, 0.199051, 1, 0, 0, 0, 0.995185, 0.098017, 0, -0.098017, 0.995185),
				JungleModelScale = 0.753,
				JungleModelRotation = Vector3.new(0, 146.2499, 0),
				JungleModelOffset = Vector3.new(-0.0565, 0.6337, 0)
			},
			["Aswang Sahur Zampogn\\195\\185r"] = {
				Rarity = "Cosmic",
				CPS = "1, 8",
				Image = "rbxassetid://129402748969829",
				BaconSize = Vector3.new(1.862, 1.68, 2.861),
				BrainSize = Vector3.new(2.8, 1.445732, 2.712142),
				BrainRelative = CFrame.new(0.072281, 1.480465, 0.31395, 0.999568, 0.011287, 0.027152, -0.009108, 0.996826, -0.079093, -0.027958, 0.078812, 0.996498),
				JungleModelScale = 1.6165,
				JungleModelRotation = Vector3.new(1.618, 80.4036, 5.4685),
				JungleModelOffset = Vector3.new(0.2369, 1.7491, 0.2696)
			},
			["Moderrino Soldatino"] = {
				Rarity = "Cosmic",
				CPS = "4.75, 8",
				Image = "rbxassetid://93244440742621",
				BaconSize = Vector3.new(1.562, 1.58, 3.061),
				BrainSize = Vector3.new(1.554433, 0.80255, 1.505554),
				BrainRelative = CFrame.new(0.010162, 0.907887, 0.273056, 0.999603, 0.002446, 0.028086, -0.002764, 0.999933, 0.01128, -0.028057, -0.011353, 0.999542),
				JungleModelScale = 1.1848,
				JungleModelRotation = Vector3.new(-2.8135, 35.4135, -2.0726),
				JungleModelOffset = Vector3.new(0.1581, 1.3073, 0.1921)
			},
			["Moggatron Zabagli\\195\\179n"] = {
				Rarity = "Cosmic",
				CPS = "5.25, 8",
				Image = "rbxassetid://135213341026913",
				BaconSize = Vector3.new(1.711, 1.478, 3.121),
				BrainSize = Vector3.new(1.675778, 1.4, 1.614467),
				BrainRelative = CFrame.new(0, 1.124265, 0.25, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				JungleModelScale = 1.2697,
				JungleModelRotation = Vector3.new(0, 45, 0),
				JungleModelOffset = Vector3.new(0.2243, 1.3996, 0.1624)
			},
			["Kerbaros Baltazaros"] = {
				Rarity = "Cosmic",
				CPS = "5.75, 8",
				Image = "rbxassetid://108563777370129",
				SpecialBacon = {
					Bacon1 = Vector3.new(2.138, 1.928, 3.608),
					Bacon2 = Vector3.new(2.138, 1.928, 3.608),
					Bacon3 = Vector3.new(2.138, 1.928, 3.608)
				},
				BrainSize = Vector3.new(1.961, 1.427, 1.82),
				BrainRelative = CFrame.new(0.0302429199, 1.23227358, 0.162475586, 0.999939978, -0.0106726978, 0.00250532851, 0.0107125454, 0.999807119, -0.0164703354, -0.0023290622, 0.0164962169, 0.9998613),
				JungleModelScale = 1.242,
				JungleModelRotation = Vector3.new(0, 0, 0),
				JungleModelOffset = Vector3.new(0.328, 0.956, -0.045)
			},
			["Scorpioni Disco Freddisco"] = {
				Rarity = "Omega",
				CPS = "2.01, 8",
				Image = "rbxassetid://102699935331179",
				BaconSize = Vector3.new(2.4, 1.65, 2.4),
				BrainSize = Vector3.new(1.44, 0.814, 1.267),
				BrainRelative = CFrame.new(0, 0.88, 0.224, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 0.85,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.3, 0.16)
			},
			["OctoDog Eggnog"] = {
				Rarity = "Omega",
				CPS = "2.17, 8",
				Image = "rbxassetid://106804064069645",
				BaconSize = Vector3.new(4.29, 2.925, 3.135),
				BrainSize = Vector3.new(1.931, 1.091, 1.699),
				BrainRelative = CFrame.new(0, 1.17, 0.2195, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1.523,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.6088, 0.1568)
			},
			["Gogo Gaga Melassaga"] = {
				Rarity = "Omega",
				CPS = "2.4, 8",
				Image = "rbxassetid://127459938835677",
				BaconSize = Vector3.new(3.3, 2.25, 2.97),
				BrainSize = Vector3.new(1.485, 0.839, 1.307),
				BrainRelative = CFrame.new(0, 0.9, 0.2079, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1.1715,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.2375, 0.1485)
			},
			["Sumo Frog Zoccol\\195\\178g"] = {
				Rarity = "Omega",
				CPS = "2.63, 8",
				Image = "rbxassetid://130463306549309",
				BaconSize = Vector3.new(1.43, 0.975, 1.54),
				BrainSize = Vector3.new(0.643, 0.364, 0.566),
				BrainRelative = CFrame.new(0, 0.39, 0.1078, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 0.5076,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5363, 0.077)
			},
			["Imparino Cappellino"] = {
				Rarity = "Omega",
				CPS = "2.86, 8",
				Image = "rbxassetid://120515046741229",
				BaconSize = Vector3.new(4.4, 3, 2.09),
				BrainSize = Vector3.new(1.98, 1.119, 1.742),
				BrainRelative = CFrame.new(0, 1.2, 0.1463, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1.562,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.65, 0.1045)
			},
			["Bone Cabe Baccal\\195\\168"] = {
				Rarity = "Omega",
				CPS = "3.1, 8",
				Image = "rbxassetid://138679368308181",
				BaconSize = Vector3.new(1.54, 1.05, 1.485),
				BrainSize = Vector3.new(0.693, 0.392, 0.61),
				BrainRelative = CFrame.new(0, 0.42, 0.104, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 0.5467,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5775, 0.0743)
			},
			["Gangster Sekolah Saccol\\195\\160"] = {
				Rarity = "Omega",
				CPS = "3.41, 8",
				Image = "rbxassetid://139233334916228",
				BaconSize = Vector3.new(3.3, 2.25, 2.97),
				BrainSize = Vector3.new(1.485, 0.839, 1.307),
				BrainRelative = CFrame.new(0, 0.9, 0.2079, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1.1715,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.2375, 0.1485)
			},
			["Dancing Cat Balletchat"] = {
				Rarity = "Omega",
				CPS = "3.72, 8",
				Image = "rbxassetid://103319494894188",
				BaconSize = Vector3.new(4.4, 3, 3.355),
				BrainSize = Vector3.new(1.98, 1.119, 1.742),
				BrainRelative = CFrame.new(0, 1.2, 0.2349, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1.562,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.65, 0.1678)
			},
			["Duck Duck Chessini Melchiorini"] = {
				Rarity = "Omega",
				CPS = "3.87, 8",
				Image = "rbxassetid://95978288480276",
				BaconSize = Vector3.new(1.815, 1.237, 1.43),
				BrainSize = Vector3.new(0.817, 0.461, 0.719),
				BrainRelative = CFrame.new(0, 0.4948, 0.1001, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 0.6443,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.6804, 0.0715)
			},
			["Tacoledon Mostaccion"] = {
				Rarity = "Omega",
				CPS = "1.75, 9",
				Image = "rbxassetid://133447192594443",
				BaconSize = Vector3.new(2.53, 1.725, 4.4),
				BrainSize = Vector3.new(1.138, 0.643, 1.002),
				BrainRelative = CFrame.new(0, 0.69, 0.308, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 0.8981,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.9488, 0.22)
			},
			["Meowcaroni Cannoloni"] = {
				Rarity = "Omega",
				CPS = "2, 9",
				Image = "rbxassetid://99348873272344",
				BaconSize = Vector3.new(3.41, 2.325, 2.2),
				BrainSize = Vector3.new(1.535, 0.867, 1.35),
				BrainRelative = CFrame.new(0, 0.93, 0.154, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 1.2106,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.2788, 0.11)
			},
			["Kingston Bass Valsbass"] = {
				Rarity = "Omega",
				CPS = "2.5, 9",
				Image = "rbxassetid://115687634854206",
				BaconSize = Vector3.new(2.2, 1.5, 1.95),
				BrainSize = Vector3.new(0.891, 0.503, 0.784),
				BrainRelative = CFrame.new(0, 0.54, 0.1232, 1, 0, 0, 0, 0.99985, -0.0173469, 0, 0.0173469, 0.999846),
				JungleModelScale = 0.78,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 1.84, 0.088)
			},
			["Click Clack Lampadina Candelina"] = {
				Rarity = "Omega+",
				CPS = "2.88, 9",
				Image = "rbxassetid://132145632729726",
				BaconSize = Vector3.new(1.35, 1.013, 1.35),
				BrainSize = Vector3.new(0.837, 0.432, 0.783),
				BrainRelative = CFrame.new(0, 0.13, 0),
				JungleModelScale = 0.4402,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.3962, 0)
			},
			["Piangi Piangi Cipollina Ghiacciolina"] = {
				Rarity = "Omega+",
				CPS = "3.13, 9",
				Image = "rbxassetid://70828521020963",
				BaconSize = Vector3.new(1.05, 0.675, 0.9),
				BrainSize = Vector3.new(0.651, 0.336, 0.522),
				BrainRelative = CFrame.new(0, 0.101, 0),
				JungleModelScale = 0.4,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.36, 0)
			},
			["Gommolino Leopardino Merinino"] = {
				Rarity = "Omega+",
				CPS = "3.5, 9",
				Image = "rbxassetid://129563345963598",
				BaconSize = Vector3.new(2.7, 1.125, 1.5),
				BrainSize = Vector3.new(1.674, 0.864, 0.87),
				BrainRelative = CFrame.new(0, 0.259, 0),
				JungleModelScale = 0.8804,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7924, 0)
			},
			["Sfrigo Sfrigo Rospone Mascarpone"] = {
				Rarity = "Apex",
				CPS = "1.27, 9",
				Image = "rbxassetid://128264891806534",
				BaconSize = Vector3.new(1.8, 1.35, 2.7),
				BrainSize = Vector3.new(1.116, 0.576, 1.566),
				BrainRelative = CFrame.new(0, 0.173, 0),
				JungleModelScale = 0.587,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5283, 0)
			},
			["Scarabotta Pagnotta Pignolata"] = {
				Rarity = "Apex",
				CPS = "1.43, 9",
				Image = "rbxassetid://82197329472687",
				BaconSize = Vector3.new(2.25, 1.688, 3.2),
				BrainSize = Vector3.new(1.395, 0.72, 1.856),
				BrainRelative = CFrame.new(0, 0.216, 0),
				JungleModelScale = 0.7337,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.6603, 0)
			},
			["Burrito Facocerito Farcito"] = {
				Rarity = "Apex",
				CPS = "1.59, 9",
				Image = "rbxassetid://111005104615224",
				BaconSize = Vector3.new(2.4, 1.8, 3),
				BrainSize = Vector3.new(1.488, 0.768, 1.74),
				BrainRelative = CFrame.new(0, 0.23, 0),
				JungleModelScale = 0.7826,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7043, 0)
			},
			["Piranhini Pistacchini Nastrini"] = {
				Rarity = "Apex",
				CPS = "1.75, 9",
				Image = "rbxassetid://92667289685367",
				BaconSize = Vector3.new(2.55, 1.912, 3.2),
				BrainSize = Vector3.new(1.581, 0.816, 1.856),
				BrainRelative = CFrame.new(0, 0.245, 0),
				JungleModelScale = 0.8315,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7484, 0)
			},
			["Puff Puff Matitone Bigliettone"] = {
				Rarity = "Apex",
				CPS = "1.91, 9",
				Image = "rbxassetid://117330561933567",
				BaconSize = Vector3.new(0.9, 0.675, 2.1),
				BrainSize = Vector3.new(0.558, 0.288, 1.218),
				BrainRelative = CFrame.new(0, 0.086, 0),
				JungleModelScale = 0.4,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.36, 0)
			},
			["Tartaruga Biscottina"] = {
				Rarity = "Exclusive",
				CPS = "2.97, 2",
				Exclusive = true,
				Image = "rbxassetid://132972820645149",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Cobrino Bastoncino"] = {
				Rarity = "Exclusive",
				CPS = "3.27, 2",
				Exclusive = true,
				Image = "rbxassetid://92973910588434",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Cacaobara Tazzina"] = {
				Rarity = "Exclusive",
				CPS = "2.28, 3",
				Exclusive = true,
				Image = "rbxassetid://131276287530980",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Mantina Mentuccina"] = {
				Rarity = "Exclusive",
				CPS = "2.51, 3",
				Exclusive = true,
				Image = "rbxassetid://121977608109879",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Budino Bullissimo"] = {
				Rarity = "Exclusive",
				CPS = "2.96, 4",
				Exclusive = true,
				Image = "rbxassetid://111076541890900",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Panettone Montonino"] = {
				Rarity = "Exclusive",
				CPS = "3.26, 4",
				Exclusive = true,
				Image = "rbxassetid://121189735051910",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Toucano Schiaccianoce"] = {
				Rarity = "Exclusive",
				CPS = "1.78, 5",
				Exclusive = true,
				Image = "rbxassetid://72662460542720",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Bruchino Espresso"] = {
				Rarity = "Exclusive",
				CPS = "1.96, 5",
				Exclusive = true,
				Image = "rbxassetid://116692721597312",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Rino Ticchettino"] = {
				Rarity = "Exclusive",
				CPS = "2.42, 5",
				Exclusive = true,
				Image = "rbxassetid://100947498816140",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Zebrilla Dondolina"] = {
				Rarity = "Exclusive",
				CPS = "2.66, 5",
				Exclusive = true,
				Image = "rbxassetid://120449626104887",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Squaletto Aviatore"] = {
				Rarity = "Exclusive",
				CPS = "8.28, 5",
				Exclusive = true,
				Image = "rbxassetid://100876344901704",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Tamburino Scimmiotto"] = {
				Rarity = "Exclusive",
				CPS = "9.11, 5",
				Exclusive = true,
				Image = "rbxassetid://131081619264652",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Iglo Orsino"] = {
				Rarity = "Exclusive",
				CPS = "2.66, 6",
				Exclusive = true,
				Image = "rbxassetid://107342172271889",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Tricheco Turbospala"] = {
				Rarity = "Exclusive",
				CPS = "2.93, 6",
				Exclusive = true,
				Image = "rbxassetid://101708669770787",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Calza Cangurina"] = {
				Rarity = "Exclusive",
				CPS = "6.59, 6",
				Exclusive = true,
				Image = "rbxassetid://97582649011931",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Pingu Pattinello"] = {
				Rarity = "Exclusive",
				CPS = "7.25, 6",
				Exclusive = true,
				Image = "rbxassetid://84469437396173",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Lincetta Motoneve"] = {
				Rarity = "Exclusive",
				CPS = "4.28, 7",
				Exclusive = true,
				Image = "rbxassetid://94371747143437",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Alcino Abetino"] = {
				Rarity = "Exclusive",
				CPS = "4.71, 7",
				Exclusive = true,
				Image = "rbxassetid://104337661688436",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Pavone Pinone"] = {
				Rarity = "Exclusive",
				CPS = "1.54, 8",
				Exclusive = true,
				Image = "rbxassetid://83019540836122",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Leone Ghirlandone"] = {
				Rarity = "Exclusive",
				CPS = "1.69, 8",
				Exclusive = true,
				Image = "rbxassetid://114729731462114",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Pallina Abissina"] = {
				Rarity = "Exclusive",
				CPS = "5.56, 8",
				Exclusive = true,
				Image = "rbxassetid://120606671256578",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Gufo Lucignolo"] = {
				Rarity = "Exclusive",
				CPS = "7.7, 8",
				Exclusive = true,
				Image = "rbxassetid://135762902131259",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Stellina Axolottina"] = {
				Rarity = "Exclusive",
				CPS = "3.38, 9",
				Exclusive = true,
				Image = "rbxassetid://109687169392833",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Camaleonte Luccicante"] = {
				Rarity = "Exclusive",
				CPS = "4.72, 9",
				Exclusive = true,
				Image = "rbxassetid://76310087760452",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Campanella Vampirina"] = {
				Rarity = "Exclusive",
				CPS = "6.6, 9",
				Exclusive = true,
				Image = "rbxassetid://89351480194490",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Fenicottero Fonofono"] = {
				Rarity = "Exclusive",
				CPS = "1.74, 10",
				Exclusive = true,
				Image = "rbxassetid://114043054725124",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Pungini Natalorgano"] = {
				Rarity = "Exclusive",
				CPS = "1.96, 10",
				Exclusive = true,
				Image = "rbxassetid://84879455412777",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Pappagallo Cantanatal"] = {
				Rarity = "Exclusive",
				CPS = "2.2, 10",
				Exclusive = true,
				Image = "rbxassetid://116729615842978",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Topina Carillon"] = {
				Rarity = "Exclusive",
				CPS = "4.62, 10",
				Exclusive = true,
				Image = "rbxassetid://109790066911388",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Giraffina Ticchettina"] = {
				Rarity = "Exclusive",
				CPS = "5.52, 10",
				Exclusive = true,
				Image = "rbxassetid://105312297663265",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Slittadrago Stellare"] = {
				Rarity = "Exclusive",
				CPS = "6.6, 10",
				Exclusive = true,
				Image = "rbxassetid://98389550224333",
				BaconSize = Vector3.new(2.6, 2, 4)
			},
			["Lento Lento Pacchetto"] = {
				Rarity = "Apex",
				CPS = "2.07, 9",
				Image = "rbxassetid://78718134832490",
				BaconSize = Vector3.new(2.55, 1.35, 1.8),
				BrainSize = Vector3.new(1.581, 0.816, 1.044),
				BrainRelative = CFrame.new(0, 0.245, 0),
				JungleModelScale = 0.8315,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7484, 0)
			},
			["Foca Foca Fragolosa"] = {
				Rarity = "Apex",
				CPS = "2.55, 9",
				Image = "rbxassetid://102748253825227",
				BaconSize = Vector3.new(3, 1.688, 2.25),
				BrainSize = Vector3.new(1.86, 0.96, 1.305),
				BrainRelative = CFrame.new(0, 0.288, 0),
				JungleModelScale = 0.9783,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.8804, 0)
			},
			["Svita Svita Candita"] = {
				Rarity = "Apex",
				CPS = "2.87, 9",
				Image = "rbxassetid://135153588655446",
				BaconSize = Vector3.new(1.95, 1.013, 1.35),
				BrainSize = Vector3.new(1.209, 0.624, 0.783),
				BrainRelative = CFrame.new(0, 0.187, 0),
				JungleModelScale = 0.6359,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5723, 0)
			},
			["Mamma Mia Pizzaneve"] = {
				Rarity = "Exclusive",
				CPS = "2, 10",
				Exclusive = true,
				Image = "rbxassetid://130979762521301",
				BaconSize = Vector3.new(1.35, 1.013, 1.95),
				BrainSize = Vector3.new(0.837, 0.432, 1.131),
				BrainRelative = CFrame.new(0, 0.13, 0),
				JungleModelScale = 0.4402,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.3962, 0)
			},
			["Cocomerino Abetino"] = {
				Rarity = "Exclusive",
				CPS = "2.5, 10",
				Exclusive = true,
				Image = "rbxassetid://127783653757357",
				BaconSize = Vector3.new(2.25, 1.688, 3),
				BrainSize = Vector3.new(1.395, 0.72, 1.74),
				BrainRelative = CFrame.new(0, 0.216, 0),
				JungleModelScale = 0.7337,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.6603, 0)
			},
			["Pok Pok Ponpone"] = {
				Rarity = "Exclusive",
				CPS = "3, 10",
				Exclusive = true,
				Image = "rbxassetid://105538663634410",
				BaconSize = Vector3.new(2.55, 1.8, 2.4),
				BrainSize = Vector3.new(1.581, 0.816, 1.392),
				BrainRelative = CFrame.new(0, 0.245, 0),
				JungleModelScale = 0.8315,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7484, 0)
			},
			["Lemurino Luminario"] = {
				Rarity = "Paradox",
				CPS = "7.99, 9",
				Image = "rbxassetid://119820500929455",
				BaconSize = Vector3.new(2.85, 1.125, 1.5),
				BrainSize = Vector3.new(1.767, 0.912, 0.87),
				BrainRelative = CFrame.new(0, 0.274, 0),
				JungleModelScale = 0.9293,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.8364, 0)
			},
			["Broccolini Natalini"] = {
				Rarity = "Paradox",
				CPS = "8.81, 9",
				Image = "rbxassetid://96637782818242",
				BaconSize = Vector3.new(3, 2.25, 3.2),
				BrainSize = Vector3.new(1.86, 0.96, 1.856),
				BrainRelative = CFrame.new(0, 0.288, 0),
				JungleModelScale = 0.9783,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.8804, 0)
			},
			["Gnocchi Gnocchi Fiocchi"] = {
				Rarity = "Paradox",
				CPS = "9.63, 9",
				Image = "rbxassetid://87680635450690",
				BaconSize = Vector3.new(3, 2.25, 3.2),
				BrainSize = Vector3.new(1.86, 0.96, 1.856),
				BrainRelative = CFrame.new(0, 0.288, 0),
				JungleModelScale = 0.9783,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.8804, 0)
			},
			["Pa Pa Pa Campanone"] = {
				Rarity = "Paradox",
				CPS = "1.04, 10",
				Image = "rbxassetid://90114438255830",
				BaconSize = Vector3.new(1.2, 0.9, 1.65),
				BrainSize = Vector3.new(0.744, 0.384, 0.957),
				BrainRelative = CFrame.new(0, 0.115, 0),
				JungleModelScale = 0.4,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.36, 0)
			},
			["Arietino Cantanatalino"] = {
				Rarity = "Paradox",
				CPS = "1.13, 10",
				Image = "rbxassetid://74369296957800",
				BaconSize = Vector3.new(2.4, 1.688, 2.25),
				BrainSize = Vector3.new(1.488, 0.768, 1.305),
				BrainRelative = CFrame.new(0, 0.23, 0),
				JungleModelScale = 0.7826,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7043, 0)
			},
			["Axolottini Festoncini"] = {
				Rarity = "Paradox",
				CPS = "1.21, 10",
				Image = "rbxassetid://82688498779535",
				BaconSize = Vector3.new(3, 1.237, 1.65),
				BrainSize = Vector3.new(1.86, 0.96, 0.957),
				BrainRelative = CFrame.new(0, 0.288, 0),
				JungleModelScale = 0.9783,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.8804, 0)
			},
			["Tac Tac Ricamino"] = {
				Rarity = "Paradox",
				CPS = "1.46, 10",
				Image = "rbxassetid://80566231791017",
				BaconSize = Vector3.new(1.5, 0.675, 0.9),
				BrainSize = Vector3.new(0.93, 0.48, 0.522),
				BrainRelative = CFrame.new(0, 0.144, 0),
				JungleModelScale = 0.4891,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4402, 0)
			},
			["Mantidella Cannella"] = {
				Rarity = "Paradox",
				CPS = "1.62, 10",
				Image = "rbxassetid://102397218750668",
				BaconSize = Vector3.new(2.4, 0.675, 0.9),
				BrainSize = Vector3.new(1.488, 0.768, 0.522),
				BrainRelative = CFrame.new(0, 0.23, 0),
				JungleModelScale = 0.7826,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7043, 0)
			},
			["Narvalino Natalino"] = {
				Rarity = "Paradox",
				CPS = "1.87, 10",
				Image = "rbxassetid://128578455944171",
				BaconSize = Vector3.new(2.1, 1.575, 3),
				BrainSize = Vector3.new(1.302, 0.672, 1.74),
				BrainRelative = CFrame.new(0, 0.202, 0),
				JungleModelScale = 0.6848,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.6163, 0)
			},
			["Drin Drin Mezzanotte"] = {
				Rarity = "Exclusive",
				CPS = "5, 10",
				Exclusive = true,
				Image = "rbxassetid://125478522289785",
				BaconSize = Vector3.new(2.7, 1.688, 2.25),
				BrainSize = Vector3.new(1.674, 0.864, 1.305),
				BrainRelative = CFrame.new(0, 0.259, 0),
				JungleModelScale = 0.8804,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.7924, 0)
			},
			["DJ Tintinnarini"] = {
				Rarity = "Exclusive",
				CPS = "7, 10",
				Exclusive = true,
				Image = "rbxassetid://125662606593603",
				BaconSize = Vector3.new(3, 2.25, 3.2),
				BrainSize = Vector3.new(1.86, 0.96, 1.856),
				BrainRelative = CFrame.new(0, 0.288, 0),
				JungleModelScale = 0.9783,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.8804, 0)
			},
			["Re Pulcione del Polo"] = {
				Rarity = "Exclusive",
				CPS = "1, 11",
				Exclusive = true,
				Image = "rbxassetid://85188794677855",
				BaconSize = Vector3.new(1.35, 0.788, 1.05),
				BrainSize = Vector3.new(0.837, 0.432, 0.609),
				BrainRelative = CFrame.new(0, 0.13, 0),
				JungleModelScale = 0.4402,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.3962, 0)
			},
			["Papera Soffianeve"] = {
				Rarity = "Nexus",
				CPS = "2.5, 10",
				Image = "rbxassetid://129482068905203",
				BaconSize = Vector3.new(1.5, 1.125, 1.5),
				BrainSize = Vector3.new(0.93, 0.48, 0.87),
				BrainRelative = CFrame.new(0, 0.144, 0),
				JungleModelScale = 0.4891,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4402, 0)
			},
			["Mucca Panettoncina"] = {
				Rarity = "Nexus",
				CPS = "2.7, 10",
				Image = "rbxassetid://128291950742944",
				BaconSize = Vector3.new(1.5, 0.675, 0.9),
				BrainSize = Vector3.new(0.93, 0.48, 0.522),
				BrainRelative = CFrame.new(0, 0.144, 0),
				JungleModelScale = 0.4891,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4402, 0)
			},
			["Cane Pallonatale"] = {
				Rarity = "Nexus",
				CPS = "3.1, 10",
				Image = "rbxassetid://71700280309272",
				BaconSize = Vector3.new(1.5, 1.125, 1.5),
				BrainSize = Vector3.new(0.93, 0.48, 0.87),
				BrainRelative = CFrame.new(0, 0.144, 0),
				JungleModelScale = 0.4891,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4402, 0)
			},
			["Coniglio Scintillino"] = {
				Rarity = "Nexus",
				CPS = "3.51, 10",
				Image = "rbxassetid://131749072226385",
				BaconSize = Vector3.new(1.65, 1.125, 1.5),
				BrainSize = Vector3.new(1.023, 0.528, 0.87),
				BrainRelative = CFrame.new(0, 0.158, 0),
				JungleModelScale = 0.538,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4842, 0)
			},
			["Topo Cliccanotte"] = {
				Rarity = "Nexus",
				CPS = "5.73, 10",
				Image = "rbxassetid://133161559537268",
				BaconSize = Vector3.new(1.65, 1.237, 1.65),
				BrainSize = Vector3.new(1.023, 0.528, 0.957),
				BrainRelative = CFrame.new(0, 0.158, 0),
				JungleModelScale = 0.538,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4842, 0)
			},
			["Dalmata Gelatino"] = {
				Rarity = "Nexus",
				CPS = "6.71, 10",
				Image = "rbxassetid://79272350559730",
				BaconSize = Vector3.new(1.8, 1.237, 1.65),
				BrainSize = Vector3.new(1.116, 0.576, 0.957),
				BrainRelative = CFrame.new(0, 0.173, 0),
				JungleModelScale = 0.587,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5283, 0)
			},
			["Gallina Letterina"] = {
				Rarity = "Nexus",
				CPS = "8.38, 10",
				Image = "rbxassetid://137928012293060",
				BaconSize = Vector3.new(1.05, 0.788, 1.2),
				BrainSize = Vector3.new(0.651, 0.336, 0.696),
				BrainRelative = CFrame.new(0, 0.101, 0),
				JungleModelScale = 0.4,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.36, 0)
			},
			["Panda Telecamino"] = {
				Rarity = "Exclusive",
				CPS = "1.5, 11",
				Exclusive = true,
				Image = "rbxassetid://120408313870883",
				BaconSize = Vector3.new(1.8, 1.125, 1.5),
				BrainSize = Vector3.new(1.116, 0.576, 0.87),
				BrainRelative = CFrame.new(0, 0.173, 0),
				JungleModelScale = 0.587,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5283, 0)
			},
			["Scimmia Schiaccianoci"] = {
				Rarity = "Exclusive",
				CPS = "2.12, 11",
				Exclusive = true,
				Image = "rbxassetid://116406024053827",
				BaconSize = Vector3.new(1.8, 1.013, 1.35),
				BrainSize = Vector3.new(1.116, 0.576, 0.783),
				BrainRelative = CFrame.new(0, 0.173, 0),
				JungleModelScale = 0.587,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.5283, 0)
			},
			["Canguro Torta di Natale"] = {
				Rarity = "Exclusive",
				CPS = "3, 11",
				Exclusive = true,
				Image = "rbxassetid://88522984251245",
				BaconSize = Vector3.new(1.65, 0.9, 1.2),
				BrainSize = Vector3.new(1.023, 0.528, 0.696),
				BrainRelative = CFrame.new(0, 0.158, 0),
				JungleModelScale = 0.538,
				JungleModelRotation = Vector3.new(0, 63.1967, 0),
				JungleModelOffset = Vector3.new(0, 0.4842, 0)
			}
		}
	end)()
	Modules["Data.EventData"] = (function()
		return {
			RewardImages = {
				luck = "rbxassetid://86708756925268",
				Cash = "rbxassetid://73656938727502",
				weight_speed = "rbxassetid://102337170718354",
				kick_speed = "rbxassetid://137373210970097",
				run_speed = "rbxassetid://136841894596828",
				block_multi = "rbxassetid://126958448946092",
				kick_tokens = "rbxassetid://109332270777080",
				cash_time = "rbxassetid://86132630666582"
			},
			Events = {
				{
					Name = "Random Events",
					SortNumber = 0,
					Date = "August 1st, 2026",
					Image = "rbxassetid://136307378213165",
					EventImage = "rbxassetid://90941674829898",
					EventID = "723767058034197042",
					Changes = { "- \240\159\146\171 New random events in the lobby", "- \240\159\153\130 Easier Abyssals", "- \240\159\155\160\239\184\143 Bug fixes" }
				},
				{
					Name = "QOL UPDATE",
					SortNumber = 1,
					Date = "August 12th, 2026",
					Image = "rbxassetid://122117982126037",
					EventImage = "rbxassetid://91801332665652",
					EventID = "8392262527513395978",
					Changes = {
						"- \240\159\152\129 New Mailbox System!",
						"- \226\154\153\239\184\143 Quality of life improvements!",
						"- \240\159\148\167 Late game rebalancing and fixes!"
					}
				},
				{
					Name = "METEOR SHOWER",
					SortNumber = 2,
					Date = "August 15th, 2026",
					Image = "rbxassetid://114242921990048",
					EventImage = "rbxassetid://107586817908553",
					EventID = "7843950231111729772",
					Changes = {
						"- \240\159\148\165 A huge Meteor Shower hits the map!",
						"- \240\159\140\160 Collect Meteors while kicking!",
						"- \240\159\164\145 Spend them to earn powerful limited rewards!"
					}
				},
				{
					Name = "METEOR SHOWER 2",
					SortNumber = 3,
					Date = "August 22nd, 2026",
					Image = "rbxassetid://106955947214006",
					EventImage = "rbxassetid://95271639088398",
					EventID = "2586061570371093144",
					Changes = {
						"- \240\159\152\181\226\128\141\240\159\146\171 A Giant meteor appears!",
						"- \240\159\166\181 Kick to destroy it before it hits the map!",
						"- \240\159\164\169 The faster you destroy, the more rewards you get!"
					},
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "BACK TO SCHOOL",
					SortNumber = 4,
					Date = "August 29th, 2026",
					Image = "rbxassetid://117940567693107",
					EventImage = "rbxassetid://110679738979120",
					EventID = "7058748194620048013",
					Changes = {
						"- \240\159\164\147 Unique school themed events",
						"- \240\159\164\145 Many exclusive rewards",
						"- \240\159\152\136 Become the best or worst student!"
					},
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "BACK TO SCHOOL 2!",
					SortNumber = 5,
					Date = "September 5th, 2026",
					Image = "rbxassetid://84429638133679",
					EventImage = "rbxassetid://78625659313238",
					EventID = "5736338153371992847",
					Changes = { "- \240\159\152\129 More Fun Events", "- \226\154\153\239\184\143 Bug fixes and balancing", "- \240\159\140\142 A new secret ?" },
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "TRADING WORLD!",
					SortNumber = 6,
					Date = "September 12th, 2026",
					Image = "rbxassetid://82705146798293",
					EventImage = "rbxassetid://91701233753509",
					EventID = "4830188157007954529",
					Changes = { "- \240\159\140\142 A new trading world", "- \240\159\164\157 Easier and better trading", "- \240\159\164\150 QoL & More!" },
					Rewards = {
						{
							Key = "weight_speed",
							Value = 2,
							Text = "x2 Weight Speed"
						}
					}
				},
				{
					Name = "CANDY & Fuse Machine!",
					SortNumber = 7,
					Date = "September 19th, 2026",
					Image = "rbxassetid://107256464617070",
					EventImage = "rbxassetid://128490230786764",
					EventID = "2716279139500950189",
					Changes = { "- \240\159\141\173 Find candies in the map!", "- \240\159\141\172 Feed Candyman for rewards!", "- \240\159\147\159 Fuse Machine!" },
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "New Content!",
					SortNumber = 8,
					Date = "September 26th, 2026",
					Image = "rbxassetid://105491148910959",
					EventImage = "rbxassetid://104923545794794",
					EventID = "5018788312924684956",
					Changes = { "- \240\159\147\141 New Area!", "- \240\159\143\139 New Weight", "- \240\159\164\171 Secret Content!" },
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "Fall Update!",
					SortNumber = 9,
					Date = "October 3rd, 2026",
					Image = "rbxassetid://121649309986320",
					EventImage = "rbxassetid://85836285851318",
					EventID = "6564193688145232495",
					Changes = {
						"- \240\159\141\130 Collect Leaves and Upgrade the Tree!",
						"- \240\159\152\135 Win OP Brainrots from Woody!",
						"- \240\159\164\160 Complete quests and claim rewards!"
					},
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "Fall Update P2!",
					SortNumber = 10,
					Date = "October 10th, 2026",
					Image = "rbxassetid://81672284693821",
					EventImage = "rbxassetid://87239038690773",
					EventID = "4738565981075538707",
					Changes = { "- \240\159\141\130 Tree Upgrades Ascension!", "- \240\159\152\135 New Quests!", "- \240\159\164\160 Now Goals!" },
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						}
					}
				},
				{
					Name = "Halloween Update! 1/3",
					SortNumber = 11,
					Date = "October 17th, 2026",
					Image = "rbxassetid://116940866174420",
					EventImage = "rbxassetid://70772386882740",
					EventID = "5367663739619377714",
					Changes = { "- \240\159\142\131 Spooky Season is here!", "- \240\159\164\161 New Battle Pass!", "- \240\159\145\187 New event every week!" },
					Rewards = {
						{
							Key = "luck",
							Value = 3,
							Text = "x3 Luck"
						}
					}
				},
				{
					Name = "Halloween Update! 2/3",
					SortNumber = 12,
					Date = "October 24th, 2026",
					Image = "rbxassetid://95774391650344",
					EventImage = "rbxassetid://95228659223074",
					EventID = "5745097671903937103",
					Changes = {
						"- \226\129\160\240\159\142\146 Gather logs and rare recipe items!",
						"- \240\159\145\183 Build the spooky house!",
						"- \240\159\164\169 Unlock new Spooky items :D"
					},
					Rewards = {
						{
							Key = "luck",
							Value = 3,
							Text = "x3 Luck"
						}
					}
				},
				{
					Name = "Halloween Update! 3/3",
					SortNumber = 13,
					Date = "October 31st, 2026",
					Image = "rbxassetid://137272605102814",
					EventImage = "rbxassetid://91560835705454",
					EventID = "8076304553139634796",
					Changes = {
						"- \240\159\154\170 Knock on doors to Trick or Treat!",
						"- \240\159\145\187 Escape the haunted houses with loot!",
						"- \240\159\164\169 Treats buff your brainrots \240\159\152\132",
						"+ \240\159\140\141\240\159\164\171"
					},
					Rewards = {
						{
							Key = "weight_speed",
							Value = 4,
							Text = "x4 Lift Speed"
						}
					}
				},
				{
					Name = "Surfs Up",
					SortNumber = 14,
					Date = "November 7th, 2026",
					Image = "rbxassetid://115748737594418",
					EventImage = "rbxassetid://136865261491439",
					EventID = "9072301928104460913",
					Changes = {
						"- \240\159\143\132 SURF, do tricks & dodge SHARKS! \240\159\166\136",
						"-\226\173\144 Earn points & UPGRADE your surfboard",
						"- \240\159\142\129 Collect surf items and spend them for exclusive rewards!"
					},
					Rewards = {
						{
							Key = "kick_tokens",
							Value = 50,
							Text = "+50 Kick Mastery"
						}
					}
				},
				{
					Name = "Community Contest!",
					SortNumber = 15,
					Date = "November 14th, 2026",
					Image = "rbxassetid://115748737594418",
					EventImage = "rbxassetid://136865261491439",
					EventID = "8267642002215142007",
					Changes = {
						"- \240\159\147\157 Submit your event idea in our community",
						"- \240\159\152\157 The best idea will be the next event in KALB!",
						"- \240\159\153\136 The winner will receive the best Brainrot!"
					},
					Rewards = {
						{
							Key = "kick_tokens",
							Value = 50,
							Text = "+50 Kick Mastery"
						}
					}
				},
				{
					Name = "Thanksgiving Part 1!",
					SortNumber = 16,
					Date = "November 21st, 2026",
					Image = "rbxassetid://71605187710241",
					EventImage = "rbxassetid://93029345576053",
					EventID = "4179474138347471474",
					Changes = {
						"- \240\159\166\131 Tacchino Pellegrino the turkey brainrot has arrived!",
						"- \240\159\165\167 Kick lucky blocks for a Thanksgiving feast of rewards!",
						"- \240\159\141\129 Happy Thanksgiving from the KALB team!"
					},
					Rewards = {
						{
							Key = "kick_tokens",
							Value = 50,
							Text = "+50 Kick Mastery"
						}
					}
				},
				{
					Name = "Thanksgiving Part 2!",
					SortNumber = 17,
					Date = "November 28th, 2026",
					Image = "rbxassetid://127755175218930",
					EventImage = "rbxassetid://128131538820851",
					EventID = "19826372132340275",
					Changes = {
						"- \240\159\166\180 Pull Wishbones with Tacchino or a friend for rare rewards!",
						"- \240\159\140\141 Kick your way into a brand new area in World 3!",
						"- \240\159\143\139\239\184\143\226\128\141\226\153\130\239\184\143 Squat the brand new weight for huge Kick Power!"
					},
					Rewards = {
						{
							Key = "kick_tokens",
							Value = 50,
							Text = "+50 Kick Mastery"
						}
					}
				},
				{
					Name = "Winter Update!",
					SortNumber = 18,
					Date = "December 5th, 2026",
					Image = "rbxassetid://124381086807764",
					EventImage = "rbxassetid://72956164302713",
					EventID = "313938860044321330",
					Changes = {
						"- \226\157\132\239\184\143 Play the brand new Winter gamemode!",
						"- \240\159\140\168\239\184\143 A new snowy weather is rolling in!",
						"- \226\155\132 Collect brand new Winter brainrots!"
					},
					Rewards = {
						{
							Key = "kick_tokens",
							Value = 50,
							Text = "+50 Kick Mastery"
						}
					}
				},
				{
					Name = "Elfify + Aurora Weather!",
					SortNumber = 19,
					Date = "December 12th, 2026",
					Image = "rbxassetid://102487499036373",
					EventImage = "rbxassetid://112229151369363",
					EventID = "5016103303891780242",
					Changes = {
						"- \240\159\167\157 Turn your brainrots into elves!",
						"- \240\159\140\140 NEW AURORA WEATHER!",
						"- \240\159\141\128 1 IN 5 MILLION chance at a 500% EXCLUSIVE!"
					},
					Rewards = {
						{
							Key = "weight_speed",
							Value = 3,
							Text = "+3 Weight Speed"
						}
					}
				},
				{
					Name = "\240\159\155\183 THE LUCKY BLOCK EXPRESS",
					SortNumber = 20,
					Date = "December 19th, 2026",
					Image = "rbxassetid://90252303814213",
					EventImage = "rbxassetid://135231642233112",
					EventID = "826688386229207634",
					Changes = {
						"- \240\159\155\183 Fly Santa\226\128\153s Sleigh & deliver gifts!",
						"- \240\159\142\129 Trade gifts for Lucky Gifts to give your kicks EXTRA LUCK!",
						"- \240\159\141\128 Every hour, a HUGE GIFT gives the whole server 1 hour of random luck"
					},
					Rewards = {
						{
							Key = "luck",
							Value = 4,
							Text = "+4 Luck"
						}
					}
				}
			}
		}
	end)()
	Modules["Data.Events.AdventCalendarData"] = (function()
		return {
			YEAR = 2026,
			MONTH = 12,
			FIRST_DAY = 5,
			LAST_DAY = 25,
			RECOVERY_PRODUCT_IDS = { 3739533077, 3739533195, 3739533292 },
			Milestones = {
				{
					Days = 3,
					Reward = {
						Type = "LuckyBlock",
						Name = "Christmas Pack",
						Value = 1
					}
				},
				{
					Days = 7,
					Reward = {
						Type = "Brainrot",
						Name = "Spike Star"
					}
				},
				{
					Days = 14,
					Reward = {
						Type = "Brainrot",
						Name = "Ice Coaled"
					}
				},
				{
					Days = 21,
					Reward = {
						Type = "Brainrot",
						Name = "Sacky Santa"
					}
				}
			},
			Tasks = {
				[5] = {
					Type = "Kick",
					Goal = 2
				},
				[6] = {
					Type = "Lift",
					Goal = 30
				},
				[7] = {
					Type = "CollectBrainrots",
					Goal = 2
				},
				[8] = {
					Type = "PerfectKicks",
					Goal = 1
				},
				[9] = {
					Type = "WinRuns",
					Goal = 1
				},
				[10] = {
					Type = "Lift",
					Goal = 40
				},
				[11] = {
					Type = "Kick",
					Goal = 2
				},
				[12] = {
					Type = "CollectBrainrots",
					Goal = 2
				},
				[13] = {
					Type = "PerfectKicks",
					Goal = 2
				},
				[14] = {
					Type = "WinRuns",
					Goal = 1
				},
				[15] = {
					Type = "Lift",
					Goal = 50
				},
				[16] = {
					Type = "Kick",
					Goal = 3
				},
				[17] = {
					Type = "CollectBrainrots",
					Goal = 2
				},
				[18] = {
					Type = "PerfectKicks",
					Goal = 2
				},
				[19] = {
					Type = "WinRuns",
					Goal = 1
				},
				[20] = {
					Type = "Lift",
					Goal = 60
				},
				[21] = {
					Type = "Kick",
					Goal = 3
				},
				[22] = {
					Type = "CollectBrainrots",
					Goal = 3
				},
				[23] = {
					Type = "PerfectKicks",
					Goal = 2
				},
				[24] = {
					Type = "WinRuns",
					Goal = 1
				},
				[25] = {
					Type = "Kick",
					Goal = 1
				}
			},
			TaskTitles = {},
			MissedCompensation = {
				Type = "KickTokens",
				Value = 10
			},
			Rewards = {
				[5] = {
					Type = "LuckyBlock",
					Name = "Christmas Pack",
					Value = 1
				},
				[6] = {
					Type = "Brainrot",
					Name = "Festive T"
				},
				[7] = {
					Type = "Boost",
					Name = "Luck",
					Value = 8,
					Duration = 600
				},
				[8] = {
					Type = "KickMastery",
					Value = 50
				},
				[9] = {
					Type = "Potion",
					Name = "Christmas Super Block Potion",
					Value = 1
				},
				[10] = {
					Type = "KickMastery",
					Value = 50
				},
				[11] = {
					Type = "CashTime",
					Value = 3600
				},
				[12] = {
					Type = "Potion",
					Name = "Christmas Super Farm Potion",
					Value = 1
				},
				[13] = {
					Type = "Brainrot",
					Name = "Candy Giraffe"
				},
				[14] = {
					Type = "LuckyBlock",
					Name = "Christmas Pack",
					Value = 1
				},
				[15] = {
					Type = "Boost",
					Name = "Luck",
					Value = 8,
					Duration = 600
				},
				[16] = {
					Type = "Potion",
					Name = "Christmas Mega Luck Potion",
					Value = 1
				},
				[17] = {
					Type = "KickMastery",
					Value = 100
				},
				[18] = {
					Type = "CashTime",
					Value = 10800
				},
				[19] = {
					Type = "Potion",
					Name = "Christmas Mega Block Potion",
					Value = 1
				},
				[20] = {
					Type = "Brainrot",
					Name = "Croco Ginger"
				},
				[21] = {
					Type = "KickMastery",
					Value = 150
				},
				[22] = {
					Type = "CashTime",
					Value = 21600
				},
				[23] = {
					Type = "Potion",
					Name = "Christmas Mega Luck Potion",
					Value = 2
				},
				[24] = {
					Type = "Brainrot",
					Name = "Cookie Smasher"
				},
				[25] = {
					Type = "Brainrot",
					Name = "Clawy Wreath"
				}
			}
		}
	end)()
	Modules["Data.Events.AuroraMutationsData"] = (function()
		return {
			WEATHER = "Aurora Night",
			CHANCE = 3,
			SHOWN_CHANCE = 3,
			TIERS = {
				{
					Name = "Mythical Aurora",
					Share = 1
				},
				{
					Name = "Dark Aurora",
					Share = 24
				},
				{
					Name = "Light Aurora",
					Share = 75
				}
			},
			ROLL_HOLD = 0.4,
			ROLL_SPIN = 2.6,
			ROLL_SHOW = 0.8,
			ROLL_TIME = 3.8000000000000003,
			PAVONE = "Pavone Boreale",
			PAVONE_ODDS = 1000000
		}
	end)()
	Modules["Data.Events.AuroraNightData"] = (function()
		return {
			ENABLED = false,
			WEATHER = "Aurora Night",
			EVERY = 3600,
			OFFSET = 0,
			DURATION = 900,
			MIN_LEFT = 30,
			NEXT_ATTRIBUTE = "AuroraNightNextAt",
			ENDS_ATTRIBUTE = "AuroraNightEndsAt",
			TITLE = "AURORA NIGHT",
			ANCHOR = "Pavone Boreale"
		}
	end)()
	Modules["Data.Events.AvalancheData"] = (function()
		return {
			ENABLED = true,
			WEATHER = "Avalanche",
			TITLE = "AVALANCHE!",
			ICON = "rbxassetid://102763510608545",
			COLOR = "#8fe3ff",
			GROUP = "Avalanche",
			EVERY = 3600,
			OFFSET = 0,
			DURATION = 600,
			MIN_LEFT = 30,
			LOOK_AHEAD = 48,
			INTRO = 13,
			QUAKE = 3,
			OUTRO = 6,
			MAP_RISE = 4,
			MAP_WAVE = 3,
			SNOW_FADE = 1.2,
			RISE_LEN = 450,
			HOLD_MAX = 300,
			NEXT_ATTRIBUTE = "AvalancheNextAt",
			ENDS_ATTRIBUTE = "AvalancheEndsAt",
			STARTED_ATTRIBUTE = "AvalancheStartedAt",
			LAST_END_ATTRIBUTE = "AvalancheLastEnd",
			SLOPE_ATTRIBUTE = "AvalancheSlopeRise",
			FRONT_ATTRIBUTE = "AvalancheFront",
			WORLDS = {
				{
					ORIGIN = Vector3.new(699.8, -10, 231.2),
					DOWN = Vector3.new(-1, 0, 0),
					WIDTH = 120,
					H = 800,
					P = 2.4,
					D = 3907,
					BASE = 0.8,
					START = 12,
					WALL_LEN = 150,
					WALL_H = 196
				},
				{
					ORIGIN = Vector3.new(699.8, -10, 231.2),
					DOWN = Vector3.new(-1, 0, 0),
					WIDTH = 120,
					H = 914,
					P = 2.4,
					D = 4462,
					BASE = 0.8,
					START = 12,
					WALL_LEN = 212,
					WALL_H = 277
				},
				{
					ORIGIN = Vector3.new(699.8, -10, 231.2),
					DOWN = Vector3.new(-1, 0, 0),
					WIDTH = 120,
					H = 693,
					P = 2.4,
					D = 3383,
					BASE = 0.8,
					START = 12,
					WALL_LEN = 222,
					WALL_H = 290
				}
			}
		}
	end)()
	Modules["Data.Events.CandyData"] = (function()
		return {
			SPAWN_COUNT = 2,
			MIN_DISTANCE = 50,
			CARRY_ATTRIBUTE = "CarriedCandy",
			DEFAULT_IMAGE = "rbxassetid://124535121416122",
			TOOL_ATTRIBUTE = "Candy",
			AREAS = {
				Common = {
					SpawnChance = 6,
					PityKicks = 8
				},
				Rare = {
					SpawnChance = 8,
					PityKicks = 7
				},
				Epic = {
					SpawnChance = 10,
					PityKicks = 7
				},
				Legendary = {
					SpawnChance = 12,
					PityKicks = 7
				},
				Mythic = {
					SpawnChance = 15,
					PityKicks = 6
				},
				Godly = {
					SpawnChance = 18,
					PityKicks = 6
				},
				Secret = {
					SpawnChance = 20,
					PityKicks = 6
				},
				Rainbow = {
					SpawnChance = 20,
					PityKicks = 6
				},
				Hacked = {
					SpawnChance = 22,
					PityKicks = 5
				},
				OG = {
					SpawnChance = 24,
					PityKicks = 5
				},
				Celestial = {
					SpawnChance = 25,
					PityKicks = 4
				},
				Eternal = {
					SpawnChance = 12,
					PityKicks = 6
				},
				["Eternal+"] = {
					SpawnChance = 15,
					PityKicks = 6
				},
				Abyssal = {
					SpawnChance = 20,
					PityKicks = 5
				},
				["Abyssal+"] = {
					SpawnChance = 25,
					PityKicks = 5
				},
				Cosmic = {
					SpawnChance = 28,
					PityKicks = 4
				}
			},
			Candy = {
				Cake = {
					Chance = 4,
					Image = "rbxassetid://129476633481646",
					Buff = {
						{
							Type = "block_multi",
							Value = 3,
							Duration = 600
						}
					}
				},
				Chocolate = {
					Chance = 30,
					Image = "rbxassetid://102668752104352",
					Buff = {
						{
							Type = "kick_speed",
							Value = 2,
							Duration = 600
						}
					}
				},
				["Gummy Worm"] = {
					Chance = 6,
					BuffText = "x4 Luck",
					Image = "rbxassetid://121148245721793",
					Buff = {
						{
							Type = "mutation",
							Value = 4,
							Duration = 600
						},
						{
							Type = "brainrot_luck",
							Value = 4,
							Duration = 600
						}
					}
				},
				["Gummy Bear"] = {
					Chance = 25,
					Image = "rbxassetid://77093102248846",
					Buff = {
						{
							Type = "Cash",
							Value = 5,
							Duration = 600
						}
					}
				},
				["Ice Cream"] = {
					Chance = 15,
					Image = "rbxassetid://74943771141525",
					Buff = {
						{
							Type = "run_speed",
							Value = 2,
							Duration = 600
						}
					}
				},
				Pancakes = {
					Chance = 20,
					Image = "rbxassetid://87264275719727",
					Buff = {
						{
							Type = "weight_speed",
							Value = 3,
							Duration = 600
						}
					}
				}
			}
		}
	end)()
	Modules["Data.Events.CauldronKickData"] = (function()
		return {
			EndAttribute = "CauldronKickEnd",
			LandingsAttribute = "CauldronLandings",
			XAttribute = "CauldronX",
			RewardAttribute = "CauldronReward",
			Radius = 10,
			EdgeMargin = 14,
			MinMove = 15,
			MaxRewards = 5,
			MinDistance = 100,
			ReportLate = 1.5,
			JamesChance = 0.1,
			Rewards = {
				{
					Id = "Blocks",
					Text = "x2 Lucky Blocks",
					Image = "rbxassetid://126958448946092",
					Reward = {
						Type = "Boost",
						Name = "block_multi",
						Value = 2,
						Duration = 300
					}
				},
				{
					Id = "Luck",
					Text = "x2 Luck",
					Image = "rbxassetid://133824459739024",
					Reward = {
						Type = "Boost",
						Name = "Luck",
						Value = 2,
						Duration = 300
					}
				},
				{
					Id = "RunSpeed",
					Text = "x2 Run Speed",
					Image = "rbxassetid://137373210970097",
					Reward = {
						Type = "Boost",
						Name = "run_speed",
						Value = 2,
						Duration = 300
					}
				},
				{
					Id = "KickSpeed",
					Text = "x2 Kick Speed",
					Image = "rbxassetid://137373210970097",
					Reward = {
						Type = "Boost",
						Name = "kick_speed",
						Value = 2,
						Duration = 300
					}
				},
				{
					Id = "SkipTime",
					Text = "30 Min Time Skip",
					Image = "rbxassetid://95398259767557",
					Reward = {
						Type = "CashTime",
						Value = 1800
					}
				},
				{
					Id = "James",
					Text = "James Mutation",
					Image = "rbxassetid://114400270773326",
					Mutation = "James"
				}
			}
		}
	end)()
	Modules["Data.Events.ChristmasPackData"] = (function()
		return {
			BLOCK = "Christmas Pack",
			TITLE = "CHRISTMAS BLOCK",
			SUBTITLE = "5 NEW Christmas Brainrots!",
			ENDS_AT = 1798848000,
			BRAINROTS = { "Gift Biter", "Tinsel Snake", "Minty Minotaur", "Candle Dragon", "Frosty Fists" },
			CHANCES = { 42, 38, 18, 1.5, 0.5 },
			IMAGE = "rbxassetid://92569333326430",
			PRODUCTS = {
				{
					Amount = 1,
					Key = "ChristmasPack1",
					Id = 3739747091,
					Robux = 299
				},
				{
					Amount = 3,
					Key = "ChristmasPack3",
					Id = 3739747133,
					Robux = 799
				},
				{
					Amount = 8,
					Key = "ChristmasPack8",
					Id = 3739747183,
					Robux = 1999
				}
			}
		}
	end)()
	Modules["Data.Events.ChristmasPass"] = (function()
		return {
			GROUP = "Christmas",
			KEY = "Pass",
			TEST_ATTRIBUTE = "ChristmasPassTest",
			SOURCES = {
				Ski = "Ski",
				Minigame = "Minigame"
			},
			DEFAULTS = {
				Enabled = true,
				SeasonId = 4,
				Name = "CHRISTMAS PASS",
				StartUnix = 1796468400,
				EndUnix = 4102444800,
				DurationDays = 28,
				ClaimGraceHours = 72,
				PremiumXPMultiplier = 1.25,
				Tiers = {
					100,
					250,
					450,
					700,
					1000,
					1450,
					2000,
					2700,
					3450,
					4300,
					5250,
					6300,
					7450,
					8700,
					10000,
					11350,
					12750,
					14150,
					15550,
					17000,
					18450,
					19900,
					21350,
					22800,
					24250,
					25700,
					27150,
					28600,
					30050,
					31500
				},
				BonusTiers = {},
				FreeRewards = {
					{
						Type = "Potion",
						Name = "Christmas Super Luck Potion",
						Value = 1
					},
					{
						Type = "KickTokens",
						Value = 50
					},
					{
						Type = "CashTime",
						Value = 900
					},
					{
						Type = "Potion",
						Name = "Christmas Super Block Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 3600
					},
					{
						Type = "KickTokens",
						Value = 75
					},
					{
						Type = "Potion",
						Name = "Christmas Super Farm Potion",
						Value = 1
					},
					{
						Type = "Brainrot",
						Name = "Pescepalla Addobbone"
					},
					{
						Type = "Potion",
						Name = "Christmas Super Luck Potion",
						Value = 1
					},
					{
						Type = "KickTokens",
						Value = 100
					},
					{
						Type = "Potion",
						Name = "Christmas Super Block Potion",
						Value = 1
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Luck Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 10800
					},
					{
						Type = "KickTokens",
						Value = 150
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Block Potion",
						Value = 1
					},
					{
						Type = "Potion",
						Name = "Christmas Super Farm Potion",
						Value = 1
					},
					{
						Type = "KickTokens",
						Value = 200
					},
					{
						Type = "CashTime",
						Value = 21600
					},
					{
						Type = "Brainrot",
						Name = "Capibara Cioccotazza"
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Luck Potion",
						Value = 1
					},
					{
						Type = "KickTokens",
						Value = 150
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Block Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 3600
					},
					{
						Type = "Potion",
						Name = "Christmas Super Farm Potion",
						Value = 1
					},
					{
						Type = "KickTokens",
						Value = 200
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Luck Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 10800
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Block Potion",
						Value = 1
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Luck Potion",
						Value = 2
					},
					{
						Type = "Brainrot",
						Name = "Re Schiaccianocione"
					}
				},
				PremiumRewards = {
					{
						Type = "Potion",
						Name = "Christmas Mega Luck Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 1800
					},
					{
						Type = "KickTokens",
						Value = 150
					},
					{
						Type = "CashTime",
						Value = 3600
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Block Potion",
						Value = 1
					},
					{
						Type = "Potion",
						Name = "Christmas Super Farm Potion",
						Value = 1
					},
					{
						Type = "KickStyle",
						Name = "Christmas"
					},
					{
						Type = "Brainrot",
						Name = "Medusa Sonaglina"
					},
					{
						Type = "CashTime",
						Value = 7200
					},
					{
						Type = "Potion",
						Name = "Christmas Kick Potion",
						Value = 1
					},
					{
						Type = "KickTokens",
						Value = 300
					},
					{
						Type = "Potion",
						Name = "Frost Luck Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 21600
					},
					{
						Type = "Potion",
						Name = "Frost Farm Potion",
						Value = 1
					},
					{
						Type = "BaseSkin",
						Name = "Christmas"
					},
					{
						Type = "Potion",
						Name = "Frost Weight Potion",
						Value = 2
					},
					{
						Type = "CashTime",
						Value = 43200
					},
					{
						Type = "KickTokens",
						Value = 500
					},
					{
						Type = "Brainrot",
						Name = "Canguro Calzettone"
					},
					{
						Type = "Potion",
						Name = "Frost Luck Potion",
						Value = 1
					},
					{
						Type = "Potion",
						Name = "Christmas Kick Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 86400
					},
					{
						Type = "Potion",
						Name = "Frost Luck Potion",
						Value = 2
					},
					{
						Type = "Brainrot",
						Name = "Campanone Reale"
					},
					{
						Type = "Potion",
						Name = "Christmas Mega Block Potion",
						Value = 2
					},
					{
						Type = "KickTokens",
						Value = 1000
					},
					{
						Type = "Potion",
						Name = "Santa Luck Potion",
						Value = 1
					},
					{
						Type = "CashTime",
						Value = 172800
					},
					{
						Type = "Potion",
						Name = "Santa Luck Potion",
						Value = 2
					},
					{
						Type = "Brainrot",
						Name = "Krampusso Campanaccio"
					}
				},
				BonusRewards = {},
				Chapters = {},
				NormalXP = {
					Won = 15,
					Lost = 6,
					MinRunSeconds = 6,
					MinSecondsBetween = 8,
					AutoKickMultiplier = 0.5,
					AutoKickDailyCap = 200,
					DailyCap = 450
				},
				EventXP = {
					DailyCap = 750
				},
				Quests = {
					Enabled = true,
					DailyCount = 3,
					DailyXP = { 60, 100, 160 },
					WeeklyCount = 5,
					WeeklyXP = 300,
					DailyRerolls = 1
				},
				LateWeeks = {
					Enabled = true,
					StartDay = 14,
					EventXPRate = 1.5,
					WeeklyXP = 400
				},
				CatchUp = {
					Enabled = true,
					PaceDays = 24,
					Multiplier = 1.5
				},
				Skips = {
					Enabled = true,
					Kinds = { "Tier", "Five", "All" }
				},
				LimitedShop = {
					Enabled = false,
					Items = {}
				},
				Skin = {
					Enabled = false
				}
			}
		}
	end)()
	Modules["Data.Events.ElfKitLook"] = (function()
		return {
			WIDTH = 1.2
		}
	end)()
	Modules["Data.Events.EraTripData"] = (function()
		return {
			ENABLED = false,
			EVERY = 3600,
			OFFSET = 0,
			ROLL = 10,
			OPEN = 600,
			GRACE = 20,
			CHARGE = 60,
			Order = { "IceAge", "Jurassic", "Roman", "Future" },
			Wheel = { "IceAge", "Jurassic", "Roman", "Eighties", "Future" },
			Eras = {
				IceAge = {
					Title = "ICE AGE",
					Color = Color3.fromRGB(111, 208, 255),
					Trader = "Grug",
					Chaser = "Avalanche",
					Brainrots = { "Pinguino Ghiacciolo", "Mammuttino Freddino", "Tigrotto Sciabolotto", "Bradipone Glaciale", "Mammuttone Congelatone" }
				},
				Jurassic = {
					Title = "JURASSIC",
					Color = Color3.fromRGB(62, 178, 58),
					Trader = "Ranger Rexa",
					Chaser = "Stampede",
					Brainrots = {
						"Uovosauro Crepato",
						"Pterodattilo Pizzaiolo",
						"Stegosauro Skateboardo",
						"Triceratopo Trombettista",
						"T-Rexone Braccino"
					}
				},
				Roman = {
					Title = "ROMAN EMPIRE",
					Color = Color3.fromRGB(239, 180, 70),
					Trader = "Mercator",
					Chaser = "Chariot",
					Brainrots = { "Gladiatorino Pomodoro", "Centurione Spaghettone", "Lupetta Capitolina", "Leone Colosseone", "Cesarone Imperatore" }
				},
				Eighties = {
					Title = "80s ARCADE",
					Color = Color3.fromRGB(255, 79, 200),
					Trader = "DJ Vinyl",
					Chaser = "DiscoBall",
					Brainrots = { "Cassettina Ballerina", "Joystickino Pixelato", "Walkmanno Rollerino", "Discobolo Specchiato", "Boomboxone Neonato" }
				},
				Future = {
					Title = "THE FUTURE",
					Color = Color3.fromRGB(123, 85, 255),
					Trader = "Unit 7",
					Chaser = "LaserWall",
					Brainrots = { "Robottino Bulloncino", "Alienino Hoverboard", "Droncello Laserello", "Cyborgatto Ologramma", "Mecha Pizzone 3000" }
				}
			},
			Twists = {
				IceAge = "ICE DIG: melt through the ice with your torch, grab ice shards (rarer colours = better relics) and bring them back to camp. The Yeti is coming!",
				Jurassic = "EGG HEIST: steal dino eggs from the nests and run them back to camp. Don't let the dinos catch you!",
				Roman = "VAULT RAID: beat the guards with your gladius and open their chests. More chests = more era boxes!",
				Future = "SNEAK LAB: sneak sci-fi crates back to camp. Crouch (C / Ctrl) past the robots and dodge the lasers!"
			},
			ICE_SPEED = 1.2,
			BEAT_SPEED = 1.4,
			BEAT = 0.5,
			LAVA_EVERY = 1,
			LAVA_RADIUS = 7,
			LAVA_STUN = 0.8,
			FUTURE_GRAVITY = 70,
			PARADOX_CAP = 500,
			STORM_CHANCE = 0.1,
			STORM_AT = 300,
			STORM_LENGTH = 120,
			BOX_UP = 0.15,
			BOX_BUFF = 0.08,
			TIER_NAMES = { "COMMON", "RARE", "EPIC", "LEGENDARY", "MYTHIC" },
			TIER_COLORS = {
				Color3.fromRGB(200, 200, 200),
				Color3.fromRGB(80, 170, 255),
				Color3.fromRGB(190, 90, 255),
				Color3.fromRGB(255, 190, 40),
				Color3.fromRGB(255, 70, 90)
			},
			ZONES = { 0, 120, 260, 420, 600 },
			LANE_LENGTH = 800,
			REACH_MIN = 0.56,
			REACH_FROM_KICK = 0.4,
			AIM_FLOOR = 0.1,
			SPREAD = { -0.05, 0.08 },
			SURGE_CHANCE = 0.06,
			SURGE = 0.4,
			TRADER_RANGE = 22,
			TRADES = {
				{
					{
						45,
						{
							Type = "Potion",
							Name = "Luck Potion",
							Value = 1
						}
					},
					{
						25,
						{
							Type = "Potion",
							Name = "Cash Potion",
							Value = 1
						}
					},
					{
						20,
						{
							Type = "CashTime",
							Value = 600
						}
					},
					{
						10,
						{
							Type = "Potion",
							Name = "Block Potion",
							Value = 1
						}
					}
				},
				{
					{
						30,
						{
							Type = "Potion",
							Name = "Super Luck Potion",
							Value = 1
						}
					},
					{
						20,
						{
							Type = "Potion",
							Name = "Super Cash Potion",
							Value = 1
						}
					},
					{
						20,
						{
							Type = "CashTime",
							Value = 1200
						}
					},
					{
						15,
						{
							Type = "Potion",
							Name = "Block Potion",
							Value = 1
						}
					},
					{
						15,
						{
							Type = "LuckyBlock",
							Name = "RandomBrainrot",
							Value = 1
						}
					}
				},
				{
					{
						25,
						{
							Type = "Potion",
							Name = "Super Luck Potion",
							Value = 2
						}
					},
					{
						20,
						{
							Type = "Potion",
							Name = "Super Block Potion",
							Value = 1
						}
					},
					{
						20,
						{
							Type = "CashTime",
							Value = 1800
						}
					},
					{
						20,
						{
							Type = "LuckyBlock",
							Name = "RandomBrainrot",
							Value = 2
						}
					},
					{
						15,
						{
							Type = "Boost",
							Name = "Luck",
							Value = 2,
							Duration = 900
						}
					}
				},
				{
					{
						25,
						{
							Type = "Potion",
							Name = "Mega Luck Potion",
							Value = 1
						}
					},
					{
						20,
						{
							Type = "Potion",
							Name = "Mega Block Potion",
							Value = 1
						}
					},
					{
						20,
						{
							Type = "CashTime",
							Value = 3600
						}
					},
					{
						25,
						{
							Type = "LuckyBlock",
							Name = "RandomBrainrot",
							Value = 3
						}
					},
					{
						10,
						{
							Type = "LuckyBlock",
							Name = "Weather",
							Value = 1
						}
					}
				},
				{
					{
						30,
						{
							Type = "Potion",
							Name = "Mega Luck Potion",
							Value = 2
						}
					},
					{
						25,
						{
							Type = "CashTime",
							Value = 7200
						}
					},
					{
						25,
						{
							Type = "LuckyBlock",
							Name = "Weather",
							Value = 1
						}
					},
					{
						15,
						{
							Type = "LuckyBlock",
							Name = "Volcanic",
							Value = 1
						}
					},
					{
						5,
						{
							Type = "LuckyBlock",
							Name = "Rainbow",
							Value = 1
						}
					}
				}
			},
			PRODUCTS = {
				ServerTrip = "TimeMachineServerTrip",
				Mythic = "TimeMachineMythic"
			},
			BUY_EXTEND = 300,
			SET_PRIZE = {
				{
					Type = "LuckyBlock",
					Name = "Weather",
					Value = 1
				},
				{
					Type = "Potion",
					Name = "Mega Luck Potion",
					Value = 2
				}
			},
			ALL_PRIZE = {
				{
					Type = "LuckyBlock",
					Name = "Rainbow",
					Value = 1
				},
				{
					Type = "Potion",
					Name = "Mega Luck Potion",
					Value = 5
				},
				{
					Type = "CashTime",
					Value = 14400
				}
			},
			Relics = {
				IceAge = {
					{
						Id = "IceAge1",
						Name = "Frozen Tooth",
						Rarity = 1,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "IceAge2",
						Name = "Mammoth Fur",
						Rarity = 2,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "IceAge3",
						Name = "Saber Fang",
						Rarity = 3,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "IceAge4",
						Name = "Glacier Heart",
						Rarity = 4,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "IceAge5",
						Name = "Yeti Crown",
						Rarity = 5,
						Weight = 1,
						Icon = ""
					}
				},
				Jurassic = {
					{
						Id = "Jurassic1",
						Name = "Amber Shard",
						Rarity = 1,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Jurassic2",
						Name = "Raptor Claw",
						Rarity = 2,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Jurassic3",
						Name = "Fossil Skull",
						Rarity = 3,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Jurassic4",
						Name = "Volcano Ember",
						Rarity = 4,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Jurassic5",
						Name = "Primal Egg",
						Rarity = 5,
						Weight = 1,
						Icon = ""
					}
				},
				Roman = {
					{
						Id = "Roman1",
						Name = "Bronze Coin",
						Rarity = 1,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Roman2",
						Name = "Laurel Wreath",
						Rarity = 2,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Roman3",
						Name = "Centurion Helm",
						Rarity = 3,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Roman4",
						Name = "Golden Eagle",
						Rarity = 4,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Roman5",
						Name = "Caesar Seal",
						Rarity = 5,
						Weight = 1,
						Icon = ""
					}
				},
				Future = {
					{
						Id = "Future1",
						Name = "Scrap Metal",
						Rarity = 1,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Future2",
						Name = "Robot Scraps",
						Rarity = 2,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Future3",
						Name = "Laser Goggles",
						Rarity = 3,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Future4",
						Name = "Plasma Core",
						Rarity = 4,
						Weight = 1,
						Icon = ""
					},
					{
						Id = "Future5",
						Name = "Quantum Chip",
						Rarity = 5,
						Weight = 1,
						Icon = ""
					}
				}
			},
			RELIC_TIER_SHIFT = {
				{ 75, 20, 4.5, 0.5, 0 },
				{ 60.5, 28, 9, 2.5, 0 },
				{ 45.9, 32, 16, 6, 0.1 },
				{ 33.7, 32, 22, 12, 0.3 },
				{ 24.4, 30, 28, 17, 0.6 }
			},
			Lootboxes = {
				Names = {
					IceAge = "Yeti Ice Chest",
					Jurassic = "Amber Fossil Chest",
					Roman = "Golden Legion Chest",
					Future = "Quantum Supply Crate"
				},
				Rarities = {
					{
						Name = "COMMON",
						Color = Color3.fromRGB(200, 200, 200),
						Weight = 70
					},
					{
						Name = "RARE",
						Color = Color3.fromRGB(80, 170, 255),
						Weight = 25
					},
					{
						Name = "LEGENDARY",
						Color = Color3.fromRGB(255, 190, 40),
						Weight = 5
					}
				},
				Pools = {
					{
						{
							30,
							{
								Type = "Potion",
								Name = "Luck Potion",
								Value = 1
							}
						},
						{
							25,
							{
								Type = "CashTime",
								Value = 600
							}
						},
						{
							20,
							{
								Type = "Potion",
								Name = "Block Potion",
								Value = 1
							}
						},
						{
							15,
							{
								Type = "KickTokens",
								Value = 5
							}
						},
						{
							10,
							{
								Type = "Potion",
								Name = "Farm Potion",
								Value = 1
							}
						}
					},
					{
						{
							25,
							{
								Type = "Potion",
								Name = "Super Luck Potion",
								Value = 1
							}
						},
						{
							25,
							{
								Type = "CashTime",
								Value = 1800
							}
						},
						{
							20,
							{
								Type = "KickTokens",
								Value = 15
							}
						},
						{
							15,
							{
								Type = "Potion",
								Name = "Super Block Potion",
								Value = 1
							}
						},
						{
							15,
							{
								Type = "Boost",
								Name = "Luck",
								Value = 3,
								Duration = 600
							}
						}
					},
					{
						{
							25,
							{
								Type = "Potion",
								Name = "Mega Luck Potion",
								Value = 1
							}
						},
						{
							20,
							{
								Type = "CashTime",
								Value = 3600
							}
						},
						{
							20,
							{
								Type = "KickTokens",
								Value = 50
							}
						},
						{
							20,
							{
								Type = "Boost",
								Name = "Luck",
								Value = 5,
								Duration = 600
							}
						},
						{
							15,
							{
								Type = "LuckyBlock",
								Name = "Rainbow",
								Value = 1
							}
						}
					}
				},
				SPAWN_EVERY = { 45, 75 },
				MAX = 3,
				STEAL_HOLD = 1.5,
				OPEN_RANGE = 22
			},
			Recipes = {
				{
					Id = "IceAgeMythic",
					Kind = "Brainrot",
					Name = "Mammuttone Congelatone",
					Era = "IceAge",
					Output = {
						Type = "Brainrot",
						Name = "Mammuttone Congelatone"
					},
					Cost = {
						IceAge1 = 45,
						IceAge2 = 25,
						IceAge3 = 14,
						IceAge4 = 7,
						IceAge5 = 1
					}
				},
				{
					Id = "IceAgeLuck8",
					Kind = "Potion",
					Name = "Yeti Brew (8x Luck, 5 min)",
					Era = "IceAge",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 8,
						Duration = 300
					},
					Cost = {
						IceAge2 = 3,
						IceAge3 = 2,
						IceAge4 = 1
					}
				},
				{
					Id = "IceAgeLuck4",
					Kind = "Potion",
					Name = "Glacier Tonic (4x Luck, 10 min)",
					Era = "IceAge",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 4,
						Duration = 600
					},
					Cost = {
						IceAge1 = 8,
						IceAge2 = 3
					}
				},
				{
					Id = "IceAgeMega",
					Kind = "Potion",
					Name = "Mega Luck Potion",
					Era = "IceAge",
					Output = {
						Type = "Potion",
						Name = "Mega Luck Potion",
						Value = 1
					},
					Cost = {
						IceAge1 = 5,
						IceAge3 = 1
					}
				},
				{
					Id = "JurassicMythic",
					Kind = "Brainrot",
					Name = "T-Rexone Braccino",
					Era = "Jurassic",
					Output = {
						Type = "Brainrot",
						Name = "T-Rexone Braccino"
					},
					Cost = {
						Jurassic1 = 45,
						Jurassic2 = 25,
						Jurassic3 = 14,
						Jurassic4 = 7,
						Jurassic5 = 1
					}
				},
				{
					Id = "JurassicLuck8",
					Kind = "Potion",
					Name = "Amber Elixir (8x Luck, 5 min)",
					Era = "Jurassic",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 8,
						Duration = 300
					},
					Cost = {
						Jurassic2 = 3,
						Jurassic3 = 2,
						Jurassic4 = 1
					}
				},
				{
					Id = "JurassicLuck4",
					Kind = "Potion",
					Name = "Fossil Tonic (4x Luck, 10 min)",
					Era = "Jurassic",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 4,
						Duration = 600
					},
					Cost = {
						Jurassic1 = 8,
						Jurassic2 = 3
					}
				},
				{
					Id = "JurassicMega",
					Kind = "Potion",
					Name = "Mega Luck Potion",
					Era = "Jurassic",
					Output = {
						Type = "Potion",
						Name = "Mega Luck Potion",
						Value = 1
					},
					Cost = {
						Jurassic1 = 5,
						Jurassic3 = 1
					}
				},
				{
					Id = "RomanMythic",
					Kind = "Brainrot",
					Name = "Leone Colosseone",
					Era = "Roman",
					Output = {
						Type = "Brainrot",
						Name = "Leone Colosseone"
					},
					Cost = {
						Roman1 = 45,
						Roman2 = 25,
						Roman3 = 14,
						Roman4 = 7,
						Roman5 = 1
					}
				},
				{
					Id = "RomanLuck8",
					Kind = "Potion",
					Name = "Legion Draught (8x Luck, 5 min)",
					Era = "Roman",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 8,
						Duration = 300
					},
					Cost = {
						Roman2 = 3,
						Roman3 = 2,
						Roman4 = 1
					}
				},
				{
					Id = "RomanLuck4",
					Kind = "Potion",
					Name = "Senate Tonic (4x Luck, 10 min)",
					Era = "Roman",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 4,
						Duration = 600
					},
					Cost = {
						Roman1 = 8,
						Roman2 = 3
					}
				},
				{
					Id = "RomanMega",
					Kind = "Potion",
					Name = "Mega Luck Potion",
					Era = "Roman",
					Output = {
						Type = "Potion",
						Name = "Mega Luck Potion",
						Value = 1
					},
					Cost = {
						Roman1 = 5,
						Roman3 = 1
					}
				},
				{
					Id = "FutureMythic",
					Kind = "Brainrot",
					Name = "Mecha Pizzone 3000",
					Era = "Future",
					Output = {
						Type = "Brainrot",
						Name = "Mecha Pizzone 3000"
					},
					Cost = {
						Future1 = 45,
						Future2 = 25,
						Future3 = 14,
						Future4 = 7,
						Future5 = 1
					}
				},
				{
					Id = "FutureLuck8",
					Kind = "Potion",
					Name = "Plasma Serum (8x Luck, 5 min)",
					Era = "Future",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 8,
						Duration = 300
					},
					Cost = {
						Future2 = 3,
						Future3 = 2,
						Future4 = 1
					}
				},
				{
					Id = "FutureLuck4",
					Kind = "Potion",
					Name = "Nano Tonic (4x Luck, 10 min)",
					Era = "Future",
					Output = {
						Type = "Boost",
						Name = "Luck",
						Value = 4,
						Duration = 600
					},
					Cost = {
						Future1 = 8,
						Future2 = 3
					}
				},
				{
					Id = "FutureMega",
					Kind = "Potion",
					Name = "Mega Luck Potion",
					Era = "Future",
					Output = {
						Type = "Potion",
						Name = "Mega Luck Potion",
						Value = 1
					},
					Cost = {
						Future1 = 5,
						Future3 = 1
					}
				}
			},
			BENCH_RANGE = 18,
			RELIC_SHEET = "rbxassetid://76305485080482",
			RELIC_CELL = 204
		}
	end)()
	Modules["Data.Events.FallData"] = (function()
		return {
			REBORN_TEMPLATES = "RebornLeafPiles",
			REBORN_LOOKS = {
				Normal = "Ghost",
				Gold = "Radioactive",
				Diamond = "Void",
				Rainbow = "Crimson"
			},
			REBORN_LEAF_VALUE = 2,
			PHASES = { 1, 4, 9, 17, 25 },
			BASE_COUNTS = { 1 },
			STACKS = { 25, 17, 9, 4 },
			MUTATIONS = {
				{
					Name = "Rainbow",
					Value = 10,
					Templates = "Diamond",
					Rainbow = true
				},
				{
					Name = "Diamond",
					Value = 5,
					Templates = "Diamond"
				},
				{
					Name = "Gold",
					Value = 2,
					Templates = "Gold"
				}
			},
			GROUPS_PER_AREA = {
				{
					Min = 1,
					Max = 2
				},
				{
					Min = 1,
					Max = 4
				}
			},
			VACUUM_RADIUS = 20,
			VACUUM_RATE = 10,
			SIDE_SPREAD = 28,
			START_DISTANCE = 120,
			LAND_MARGIN = 30,
			MIN_AREA_LENGTH = 30,
			GROUND_Y = -10,
			COMBO_UNLOCK = "Rate_06",
			COMBO_TIER = 100,
			FRENZY_DURATION = 5,
			FRENZY_VACUUM = 2,
			FRENZY_RUN = 1.5
		}
	end)()
	Modules["Data.Events.FallGoalsData"] = (function()
		return {
			SKIP_PRODUCT = "Skip Fall Goals",
			Goals = {
				{
					Leaves = 10,
					Reward = {
						Type = "KickTokens",
						Value = 15
					}
				},
				{
					Leaves = 50,
					Reward = {
						Type = "Potion",
						Name = "weight_speed",
						Value = 2,
						Duration = 600
					}
				},
				{
					Leaves = 100
				},
				{
					Leaves = 250,
					Reward = {
						Type = "Potion",
						Name = "block_multi",
						Value = 2,
						Duration = 600
					}
				},
				{
					Leaves = 500,
					Reward = {
						Type = "Potion",
						Name = "kick_speed",
						Value = 2,
						Duration = 600
					}
				},
				{
					Leaves = 1000,
					Reward = {
						Type = "Potion",
						Name = "Cash",
						Value = 3,
						Duration = 600
					}
				},
				{
					Leaves = 2000
				},
				{
					Leaves = 3000,
					Reward = {
						Type = "Potion",
						Name = "run_speed",
						Value = 2,
						Duration = 600
					}
				},
				{
					Leaves = 4000,
					Reward = {
						Type = "Potion",
						Name = "block_multi",
						Value = 3,
						Duration = 600
					}
				},
				{
					Leaves = 5000,
					Reward = {
						Type = "Brainrot",
						Name = "Leafbrella Ribbit"
					}
				},
				{
					Leaves = 12500,
					Reward = {
						Type = "KickTokens",
						Value = 100
					}
				},
				{
					Leaves = 25000
				},
				{
					Leaves = 37500,
					Reward = {
						Type = "Potion",
						Name = "weight_speed",
						Value = 4,
						Duration = 600
					}
				},
				{
					Leaves = 52500,
					Reward = {
						Type = "KickTokens",
						Value = 200
					}
				},
				{
					Leaves = 75000,
					Reward = {
						Type = "Brainrot",
						Name = "Hay Bale Snail"
					}
				},
				{
					Leaves = 90000,
					Reward = {
						Type = "Potion",
						Name = "Cash",
						Value = 5,
						Duration = 600
					}
				}
			}
		}
	end)()
	Modules["Data.Events.FallLeafPileData"] = (function()
		return {
			Enabled = false,
			AnimationId = "rbxassetid://86154646206380",
			Range = 12,
			Timings = {
				Walk = 0.6,
				Clip = 4.5,
				Reveal = 2.85,
				Outro = 1
			},
			Rewards = {
				["Leafbrella Ribbit"] = {
					Kind = "Brainrot",
					Name = "Leafbrella Ribbit"
				},
				["Hay Bale Snail"] = {
					Kind = "Brainrot",
					Name = "Hay Bale Snail"
				},
				["Cozy Otter"] = {
					Kind = "Brainrot",
					Name = "Cozy Otter",
					ShowBest = true
				}
			},
			Tiers = {
				Basic = {
					Order = 1,
					Display = "BASIC",
					Cost = 5000,
					Product = "Dig Leaf Pile",
					Odds = {
						{
							Reward = "30M Cash Skip",
							Rest = true
						},
						{
							Reward = "1H Cash Skip",
							Chance = 20
						},
						{
							Reward = "+10 Kick Mastery",
							Chance = 20
						},
						{
							Reward = "Luck Potion",
							Chance = 4
						},
						{
							Reward = "Weight Potion",
							Chance = 6
						},
						{
							Reward = "Farm Potion",
							Chance = 5
						},
						{
							Reward = "Block Potion",
							Chance = 3.9
						},
						{
							Reward = "+1 Speed",
							Chance = 0.3
						},
						{
							Reward = "Leafbrella Ribbit",
							Chance = 0.8
						}
					}
				},
				Advanced = {
					Order = 2,
					Display = "ADVANCED",
					Cost = 25000,
					Product = "Dig Leaf Pile Advanced",
					Odds = {
						{
							Reward = "1H Cash Skip",
							Rest = true
						},
						{
							Reward = "3H Cash Skip",
							Chance = 20
						},
						{
							Reward = "+25 Kick Mastery",
							Chance = 20
						},
						{
							Reward = "Super Luck Potion",
							Chance = 7
						},
						{
							Reward = "Super Weight Potion",
							Chance = 8
						},
						{
							Reward = "Super Farm Potion",
							Chance = 7
						},
						{
							Reward = "Super Block Potion",
							Chance = 5
						},
						{
							Reward = "+1 Speed",
							Chance = 1.5
						},
						{
							Reward = "Hay Bale Snail",
							Chance = 0.4
						}
					}
				},
				Reborn = {
					Order = 3,
					Display = "ASCENDED",
					Cost = 75000,
					Product = "Dig Leaf Pile Reborn",
					Reborn = true,
					Odds = {
						{
							Reward = "3H Cash Skip",
							Rest = true
						},
						{
							Reward = "12H Cash Skip",
							Chance = 15
						},
						{
							Reward = "+75 Kick Mastery",
							Chance = 20
						},
						{
							Reward = "Mega Luck Potion",
							Chance = 10
						},
						{
							Reward = "Mega Weight Potion",
							Chance = 8
						},
						{
							Reward = "Mega Farm Potion",
							Chance = 7
						},
						{
							Reward = "Mega Block Potion",
							Chance = 5
						},
						{
							Reward = "+2 Speed",
							Chance = 1.5
						},
						{
							Reward = "Hay Bale Snail",
							Chance = 1
						},
						{
							Reward = "Cozy Otter",
							Chance = 0.5
						}
					}
				}
			}
		}
	end)()
	Modules["Data.Events.FallQuestsData"] = (function()
		return {
			SKIP_PRODUCT_ID = 3716070115,
			DIFFICULTY_ORDER = { "Easy", "Normal", "Hard", "Extreme", "Insane" },
			Difficulties = {
				Easy = {
					Chance = 35,
					Rewards = {
						{
							Type = "Leaves",
							Value = 2,
							Min = 25,
							Chance = 4.75
						},
						{
							Type = "Potion",
							Name = "brainrot_luck",
							Value = 2,
							Duration = 120,
							Chance = 6
						},
						{
							Type = "Potion",
							Name = "Cash",
							Value = 2,
							Duration = 120,
							Chance = 16
						},
						{
							Type = "Potion",
							Name = "weight_speed",
							Value = 2,
							Duration = 120,
							Chance = 14
						},
						{
							Type = "Potion",
							Name = "weight_power",
							Value = 2,
							Duration = 120,
							Chance = 13
						},
						{
							Type = "Potion",
							Name = "kick_speed",
							Value = 1.5,
							Duration = 120,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "run_speed",
							Value = 1.5,
							Duration = 120,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "block_multi",
							Value = 2,
							Duration = 120,
							Chance = 8
						},
						{
							Type = "KickTokens",
							Value = 15,
							Chance = 14
						},
						{
							Type = "Speed",
							Value = 1,
							Chance = 0.25
						}
					}
				},
				Normal = {
					Chance = 28,
					Rewards = {
						{
							Type = "Leaves",
							Value = 3,
							Min = 75,
							Chance = 4.5
						},
						{
							Type = "Potion",
							Name = "brainrot_luck",
							Value = 2,
							Duration = 240,
							Chance = 6
						},
						{
							Type = "Potion",
							Name = "Cash",
							Value = 2,
							Duration = 240,
							Chance = 16
						},
						{
							Type = "Potion",
							Name = "weight_speed",
							Value = 2,
							Duration = 240,
							Chance = 14
						},
						{
							Type = "Potion",
							Name = "weight_power",
							Value = 2,
							Duration = 240,
							Chance = 13
						},
						{
							Type = "Potion",
							Name = "kick_speed",
							Value = 1.5,
							Duration = 240,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "run_speed",
							Value = 1.5,
							Duration = 240,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "block_multi",
							Value = 2,
							Duration = 240,
							Chance = 8
						},
						{
							Type = "KickTokens",
							Value = 50,
							Chance = 14
						},
						{
							Type = "Speed",
							Value = 1,
							Chance = 0.5
						}
					}
				},
				Hard = {
					Chance = 20,
					Rewards = {
						{
							Type = "Leaves",
							Value = 4,
							Min = 250,
							Chance = 4.25
						},
						{
							Type = "Potion",
							Name = "brainrot_luck",
							Value = 4,
							Duration = 180,
							Chance = 6
						},
						{
							Type = "Potion",
							Name = "Cash",
							Value = 4,
							Duration = 180,
							Chance = 16
						},
						{
							Type = "Potion",
							Name = "weight_speed",
							Value = 4,
							Duration = 180,
							Chance = 14
						},
						{
							Type = "Potion",
							Name = "weight_power",
							Value = 4,
							Duration = 180,
							Chance = 13
						},
						{
							Type = "Potion",
							Name = "kick_speed",
							Value = 2,
							Duration = 180,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "run_speed",
							Value = 2,
							Duration = 180,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "block_multi",
							Value = 4,
							Duration = 180,
							Chance = 8
						},
						{
							Type = "KickTokens",
							Value = 100,
							Chance = 14
						},
						{
							Type = "Speed",
							Value = 1,
							Chance = 0.75
						}
					}
				},
				Extreme = {
					Chance = 12,
					Rewards = {
						{
							Type = "Leaves",
							Value = 5,
							Min = 500,
							Chance = 4.5
						},
						{
							Type = "Potion",
							Name = "brainrot_luck",
							Value = 4,
							Duration = 300,
							Chance = 6
						},
						{
							Type = "Potion",
							Name = "Cash",
							Value = 4,
							Duration = 300,
							Chance = 16
						},
						{
							Type = "Potion",
							Name = "weight_speed",
							Value = 4,
							Duration = 300,
							Chance = 14
						},
						{
							Type = "Potion",
							Name = "weight_power",
							Value = 4,
							Duration = 300,
							Chance = 13
						},
						{
							Type = "Potion",
							Name = "kick_speed",
							Value = 2,
							Duration = 300,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "run_speed",
							Value = 2,
							Duration = 300,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "block_multi",
							Value = 4,
							Duration = 300,
							Chance = 8
						},
						{
							Type = "KickTokens",
							Value = 200,
							Chance = 14
						},
						{
							Type = "Speed",
							Value = 2,
							Chance = 0.5
						}
					}
				},
				Insane = {
					Chance = 5,
					Rewards = {
						{
							Type = "Leaves",
							Value = 6.25,
							Min = 625,
							Chance = 2
						},
						{
							Type = "Potion",
							Name = "brainrot_luck",
							Value = 5,
							Duration = 300,
							Chance = 6
						},
						{
							Type = "Potion",
							Name = "Cash",
							Value = 5,
							Duration = 300,
							Chance = 15
						},
						{
							Type = "Potion",
							Name = "weight_speed",
							Value = 5,
							Duration = 300,
							Chance = 16
						},
						{
							Type = "Potion",
							Name = "weight_power",
							Value = 5,
							Duration = 300,
							Chance = 14
						},
						{
							Type = "Potion",
							Name = "kick_speed",
							Value = 2.5,
							Duration = 300,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "run_speed",
							Value = 2.5,
							Duration = 300,
							Chance = 12
						},
						{
							Type = "Potion",
							Name = "block_multi",
							Value = 5,
							Duration = 300,
							Chance = 8
						},
						{
							Type = "KickTokens",
							Value = 250,
							Chance = 14
						},
						{
							Type = "Speed",
							Value = 2,
							Chance = 1
						}
					}
				}
			},
			Types = {
				Leaves = {
					Action = "Collect",
					Item = "Leaves",
					Goal = "Leaves",
					Values = {
						Easy = 1,
						Normal = 2,
						Hard = 5,
						Extreme = 10,
						Insane = 14
					}
				},
				GoldLeaves = {
					Action = "Collect",
					Item = "Gold Leaves",
					Goal = "Leaves",
					Mutation = "Gold",
					Values = {
						Easy = 1,
						Normal = 2,
						Hard = 5,
						Extreme = 9,
						Insane = 12
					}
				},
				DiamondLeaves = {
					Action = "Collect",
					Item = "Diamond Leaves",
					Goal = "Leaves",
					Mutation = "Diamond",
					Values = {
						Easy = 1,
						Normal = 2,
						Hard = 4,
						Extreme = 8,
						Insane = 11
					}
				},
				RainbowLeaves = {
					Action = "Collect",
					Item = "Rainbow Leaves",
					Goal = "Leaves",
					Mutation = "Rainbow",
					Values = {
						Easy = 0.75,
						Normal = 1.5,
						Hard = 3.5,
						Extreme = 7,
						Insane = 10
					}
				},
				TreeUpgrades = {
					Action = "Buy",
					Item = "Tree Upgrades",
					Goal = "Upgrades",
					Values = {
						Easy = 1,
						Normal = 2,
						Hard = 5,
						Extreme = 8,
						Insane = 10
					}
				},
				Kicks = {
					Action = "Kick",
					Item = "Times",
					Goal = "Count",
					Values = {
						Easy = 2,
						Normal = 5,
						Hard = 8,
						Extreme = 12,
						Insane = 16
					}
				},
				RunDistance = {
					Action = "Run",
					Item = "Studs",
					Goal = "Distance",
					Values = {
						Easy = 1.5,
						Normal = 2.5,
						Hard = 4,
						Extreme = 8,
						Insane = 11
					}
				},
				RareBrainrot = {
					Action = "Collect",
					Item = "Brainrot 1 in %s or above",
					Goal = "Chance",
					Values = {
						Easy = 7,
						Normal = 5,
						Hard = 2.5,
						Extreme = 1.5,
						Insane = 1
					}
				},
				Lifts = {
					Action = "Lift",
					Item = "Times",
					Goal = "Count",
					Values = {
						Easy = 30,
						Normal = 60,
						Hard = 120,
						Extreme = 240,
						Insane = 330
					}
				},
				MutatedBrainrot = {
					Action = "Get",
					Item = "Mutation 1 in %s or above",
					Goal = "Chance",
					Values = {
						Easy = 9,
						Normal = 6,
						Hard = 3,
						Extreme = 1,
						Insane = 0.7142857142857143
					}
				},
				FlyDistance = {
					Action = "Fly",
					Item = "Studs",
					Goal = "Distance",
					Values = {
						Easy = 2,
						Normal = 4,
						Hard = 8,
						Extreme = 12,
						Insane = 16
					}
				},
				PerfectKicks = {
					Action = "Hit",
					Item = "Perfect Kicks",
					Goal = "Count",
					Values = {
						Easy = 3,
						Normal = 6,
						Hard = 8,
						Extreme = 12,
						Insane = 16
					}
				},
				Brainrots = {
					Action = "Collect",
					Item = "Brainrots",
					Goal = "Count",
					Values = {
						Easy = 4,
						Normal = 8,
						Hard = 14,
						Extreme = 18,
						Insane = 25
					}
				}
			}
		}
	end)()
	Modules["Data.Events.FallUpgradesData"] = (function()
		return {
			Branches = {},
			ById = {},
			MAX_REBIRTHS = 1,
			REBORN_COST = 4.8,
			ASCEND_REFUND = 100000,
			SKIP_PRODUCT = "Skip Fall Tree",
			REBORN_SKIP_PRODUCT = "Skip Fall Tree Reborn",
			Buffs = {
				{
					Effect = "Luck",
					Types = { "brainrot_luck", "mutation" },
					Divisor = 100
				},
				{
					Effect = "SlowTsunami",
					Types = { "tsunami_speed" },
					Divisor = -100
				},
				{
					Effect = "KickSpeed",
					Types = { "kick_speed" },
					Divisor = 100
				},
				{
					Effect = "WeightLiftSpeed",
					Types = { "weight_speed" },
					Divisor = 100
				},
				{
					Effect = "BlockCount",
					Types = { "block_multi" },
					Divisor = 1
				}
			}
		}
	end)()
	Modules["Data.Events.FeastFallData"] = (function()
		return {
			DURATION = 180,
			BLOCK = "FeastFall",
			WALK_SPEED = 28,
			STUN = 1.2,
			SAFE = 2.2,
			CAP = 30,
			BOX_EVERY = 10,
			BOX_CAP = 0,
			TOP = 3,
			Remotes = {
				Sync = "ffSync",
				Act = "ffAct"
			},
			Attributes = {
				Stack = "FeastFallStack",
				Banked = "FeastFallBanked",
				End = "FeastFallEnd",
				Fixed = "WalkSpeedFixed"
			},
			Lane = {
				PlatterD = 2,
				PlatterX = 0,
				BankHalfD = 9,
				BankHalfX = 15,
				KickFloorUntil = 10,
				LaneFloorFrom = 24,
				FoodMinD = 34,
				FoodMaxD = 400,
				FoodSide = 46,
				HazardStartD = 440,
				HazardEndD = 30,
				HazardSide = 48,
				ForkD = 180,
				ForkX = 0,
				ForkHalfD = 4,
				ForkHalfX = 7,
				ReturnD = -8,
				ReturnSide = 16,
				OnLaneD = 12,
				LaneHalfX = 70
			},
			Food = {
				Fall = 1.5,
				Lead = 0.25,
				Life = 14,
				Height = 70,
				CatchRadius = 5,
				EarlyCatch = 0.35,
				BaseRate = 1.2,
				PerPlayer = 0.45,
				MaxRate = 9,
				Dish = NumberRange.new(0, 0.1),
				VisualScale = 1.6
			},
			Hazards = {
				Pumpkin = {
					Model = "GiantPumpkin",
					Radius = 6.1,
					HalfX = 5.2,
					Axle = "Up",
					Weight = 4
				},
				Peas = {
					Model = "GiantPea",
					Radius = 2.6,
					HalfX = 2.6,
					JumpClear = 7,
					Axle = "Any",
					Weight = 3,
					SpeedMult = 1.15
				},
				Pie = {
					Model = "RollingPie",
					Radius = 8.7,
					HalfX = 2.3,
					Axle = "Up",
					Weight = 2,
					Amp = 9,
					Wave = 70
				}
			},
			Telegraph = 1.2,
			HitShrink = 0.85,
			PlayerHalf = 1.1,
			STAGES = {
				{
					Name = "APPETIZER",
					From = 0,
					Every = 6,
					Speed = 30,
					Kinds = { "Pumpkin" },
					Double = 0,
					FoodMult = 1,
					Rich = 1,
					Sub = "Catch the falling food!"
				},
				{
					Name = "FIRST HELPINGS",
					From = 0.2,
					Every = 4.6,
					Speed = 36,
					Kinds = { "Pumpkin", "Peas" },
					Double = 0,
					FoodMult = 1.1,
					Rich = 1.1,
					Sub = "Peas incoming! Jump them!"
				},
				{
					Name = "SECOND HELPINGS",
					From = 0.4,
					Every = 3.6,
					Speed = 42,
					Kinds = { "Pumpkin", "Peas", "Pie" },
					Double = 0.15,
					FoodMult = 1.2,
					Rich = 1.2,
					Sub = "The pie is rolling!"
				},
				{
					Name = "THIRDS",
					From = 0.6,
					Every = 2.8,
					Speed = 48,
					Kinds = { "Pumpkin", "Peas", "Pie" },
					Double = 0.3,
					FoodMult = 1.3,
					Rich = 1.35,
					Sub = "Faster and faster!"
				},
				{
					Name = "FEAST FRENZY",
					From = 0.8,
					Every = 2,
					Speed = 55,
					Kinds = { "Pumpkin", "Peas", "Pie" },
					Double = 0.5,
					FoodMult = 1.5,
					Rich = 1.7,
					Sub = "More whole dishes! Bank them before the end!"
				}
			},
			ASSETS = { "Objects", "Thanksgiving", "FeastFall" }
		}
	end)()
	Modules["Data.Events.FeastPlateData"] = (function()
		return {
			Attributes = {
				Plate = "TGPlate",
				Seat = "TGSeat",
				Eating = "TGEating",
				PlateIndex = "PlateIndex"
			},
			PLATE_CAP = 99,
			GIVE_REACH = 16,
			LOBBY_REACH = 260,
			SOURCE = "FeastPlate",
			POINTS_NAME = "Turkey Points",
			Points = {
				CornBread = 1,
				MashedPotatoes = 1.25,
				CranberrySauce = 2,
				ApplePie = 1.75,
				PumpkinPie = 2.5
			},
			Ladders = {
				Luck = { "Luck Potion", "Super Luck Potion", "Feast Luck Potion" }
			},
			Pool = {
				{
					Weight = 15,
					Reward = {
						Type = "Potion",
						Name = "Luck Potion",
						Value = 1
					},
					Ladder = "Luck"
				},
				{
					Weight = 30,
					Reward = {
						Type = "Potion",
						Name = "Cash Potion",
						Value = 1
					}
				},
				{
					Weight = 7,
					Reward = {
						Type = "Potion",
						Name = "Block Potion",
						Value = 1
					}
				},
				{
					Weight = 10,
					Reward = {
						Type = "Potion",
						Name = "Weight Potion",
						Value = 1
					}
				},
				{
					Weight = 20,
					Reward = {
						Type = "KickTokens",
						Value = 25
					}
				},
				{
					Weight = 15,
					Reward = {
						Type = "CashTime",
						Value = 300
					}
				},
				{
					Weight = 3,
					Reward = {
						Type = "Potion",
						Name = "Harvest Kick Potion",
						Value = 1
					}
				},
				{
					Weight = 0.1,
					Reward = {
						Type = "FeastBox",
						Value = 1
					}
				}
			},
			MEAL_TOOL_ATTRIBUTE = "Meal",
			MEAL_TOOL_TAG = "MealTool",
			MEAL_COUNT_ATTRIBUTE = "Count",
			MEAL_TOOL_SIZE = 1.4,
			MEAL_TOOL_LIFT = 0.2
		}
	end)()
	Modules["Data.Events.GoodListData"] = (function()
		return {
			NAME = "Elves",
			ICON = "rbxassetid://125266770204396",
			MACHINE_NAME = "Elfify",
			MACHINE_TAG = "GnomeMachine",
			MACHINE_SPOT = "ElfMachineSpot",
			WORKER_SPOT = "ElfWorkerSpot",
			STAGING = "GoodList_Staging",
			FIELDS = { "Gnome", "GoodBuff", "XmasXP", "OutSeconds", "GnomeMachine" },
			Attributes = {
				GnomeGuid = "GnomeGuid",
				GnomeEntity = "GnomeEntity",
				GnomeMutation = "GnomeMutation",
				GnomeClass = "GnomeClass",
				GnomeXP = "GnomeXP",
				GnomeTraits = "GnomeTraits",
				MachineEndsAt = "GoodListMachineEndsAt",
				NeverMade = "GoodListNeverMade",
				HatchUntil = "GoodListHatchUntil",
				Busy = "GoodListBusy",
				SaveInStudio = "GoodListSaveInStudio",
				TestSkip = "GoodListTestSkip",
				TestSlot = "GoodListTestSlot"
			},
			Remotes = {
				Request = "GoodList_Request",
				Result = "GoodList_Result",
				State = "GoodList_State",
				Show = "GoodList_Show"
			},
			PROMPTS = {
				Insert = {
					ObjectText = "Brainrot",
					ActionText = "Insert"
				},
				Collect = {
					ObjectText = "Elves",
					ActionText = "Collect"
				},
				Open = {
					ObjectText = "Elves",
					ActionText = "Open"
				},
				MaxDistance = 12
			},
			SHOW = {
				Suck = 1.2,
				Shake = 0.8,
				Door = 0.35,
				Hop = 0.8,
				Reel = 2.4,
				Ding = 0.5
			},
			Classes = {
				{
					Id = "Cash",
					Name = "Cash",
					Weight = 24,
					Effect = "More coin income",
					Icon = "rbxassetid://89746779910086",
					Color = Color3.fromRGB(70, 190, 60)
				},
				{
					Id = "LiftSpeed",
					Name = "Lift Speed",
					Weight = 22,
					Effect = "Faster lifting",
					Icon = "rbxassetid://119478871518839",
					Color = Color3.fromRGB(255, 140, 30)
				},
				{
					Id = "KickSpeed",
					Name = "Kick Speed",
					Weight = 20,
					Effect = "Faster kick charge",
					Icon = "rbxassetid://102767825890174",
					Color = Color3.fromRGB(40, 170, 240)
				},
				{
					Id = "KickPower",
					Name = "Kick Power",
					Weight = 15,
					Effect = "Stronger kicks",
					Icon = "rbxassetid://134379768736405",
					Color = Color3.fromRGB(225, 50, 50)
				},
				{
					Id = "Luck",
					Name = "Luck",
					Weight = 16,
					Effect = "Better brainrot and mutation luck",
					Icon = "rbxassetid://73448386068272",
					Color = Color3.fromRGB(60, 200, 120)
				},
				{
					Id = "Blocks",
					Name = "Blocks",
					Weight = 2,
					Effect = "2x to 4x lucky blocks per kick",
					Icon = "rbxassetid://126958448946092",
					Color = Color3.fromRGB(160, 80, 230)
				},
				{
					Id = "SantasFavourite",
					Name = "Santa's Favourite",
					Weight = 1,
					Effect = "A smaller boost to all of them",
					Icon = "rbxassetid://72365155853939",
					Color = Color3.fromRGB(255, 195, 40)
				}
			},
			ById = {

			},
			SANTA_CLASS = "SantasFavourite",
			BLOCKS_CLASS = "Blocks",
			BLOCKS_BY_LEVEL = {
				{
					Level = 0,
					Blocks = 2
				},
				{
					Level = 5,
					Blocks = 3
				},
				{
					Level = 10,
					Blocks = 4
				}
			},
			GNOME_SCALE = 0.5625,
			MACHINE_SECONDS = 600,
			XP_PER_MINUTE = 1,
			XP_KICK_MULT = 2,
			XP_PER_BP_QUEST = 0,
			LEVEL_MINUTES = { 2, 5, 10, 20, 30, 30, 45, 45, 60, 90 },
			LEVEL_XP = {},
			SANTA_HAT_SECONDS = 7200,
			EARN_UNTIL = 1798848000,
			SKIP_PRODUCTS = {
				{
					MaxSeconds = math.huge,
					Price = 99,
					Id = 3741141666
				}
			},
			SLOT_PRODUCT = {
				Price = 499,
				Id = 3741640727
			},
			MAX_SLOTS = 2,
			Busy = {}
		}
	end)()
	Modules["Data.Events.HarvestMoonData"] = (function()
		return {
			WEATHER = "Harvest Moon",
			MUTATION = "Harvest",
			EVERY = 3600,
			OFFSET = 1800,
			DURATION = 600,
			MIN_LEFT = 30,
			NEXT_ATTRIBUTE = "HarvestMoonNextAt",
			ENDS_ATTRIBUTE = "HarvestMoonEndsAt",
			TITLE = "HARVEST MOON",
			ICON = "rbxassetid://109966417280848",
			COLOR = "#ffb347"
		}
	end)()
	Modules["Data.Events.HauntedLootData"] = (function()
		return {
			OFFERS = 3,
			RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary" },
			RARITY_COLORS = {
				Common = Color3.fromRGB(235, 235, 235),
				Uncommon = Color3.fromRGB(124, 255, 58),
				Rare = Color3.fromRGB(70, 170, 255),
				Epic = Color3.fromRGB(195, 105, 255),
				Legendary = Color3.fromRGB(255, 205, 55)
			},
			Items = {
				["15 Min Cash Skip"] = {
					Chance = 30,
					Rarity = "Common",
					Reward = {
						Type = "CashTime",
						Value = 900
					},
					Model = "CashTime"
				},
				["+20 Kick Mastery"] = {
					Chance = 25,
					Rarity = "Common",
					Reward = {
						Type = "KickTokens",
						Value = 20
					},
					Model = "Mastery"
				},
				["Luck Potion"] = {
					Chance = 14,
					Rarity = "Uncommon",
					Reward = {
						Type = "Potion",
						Name = "Luck Potion",
						Value = 1
					}
				},
				["Weight Potion"] = {
					Chance = 12,
					Rarity = "Uncommon",
					Reward = {
						Type = "Potion",
						Name = "Weight Potion",
						Value = 1
					}
				},
				["Farm Potion"] = {
					Chance = 10,
					Rarity = "Uncommon",
					Reward = {
						Type = "Potion",
						Name = "Farm Potion",
						Value = 1
					}
				},
				["Super Luck Potion"] = {
					Chance = 6,
					Rarity = "Rare",
					Reward = {
						Type = "Potion",
						Name = "Super Luck Potion",
						Value = 1
					}
				},
				["1 Hour Cash Skip"] = {
					Chance = 6,
					Rarity = "Rare",
					Reward = {
						Type = "CashTime",
						Value = 3600
					},
					Model = "CashTime"
				},
				["+1 Speed"] = {
					Chance = 2,
					Rarity = "Epic",
					Reward = {
						Type = "Speed",
						Value = 1
					},
					Model = "Speed"
				},
				["Candle Bat"] = {
					Chance = 0.1,
					Rarity = "Legendary",
					Reward = {
						Type = "Brainrot",
						Name = "Candle Bat"
					}
				}
			}
		}
	end)()
	Modules["Data.Events.HauntedTreatData"] = (function()
		return {
			Treats = {
				{
					Name = "5 Min Cash Skip",
					Rest = true,
					Reward = {
						Type = "CashTime",
						Value = 300
					},
					Model = "CashTime"
				},
				{
					Name = "+5 Kick Mastery",
					Chance = 22,
					Reward = {
						Type = "KickTokens",
						Value = 5
					},
					Model = "Mastery"
				},
				{
					Name = "Luck Potion",
					Chance = 12,
					Reward = {
						Type = "Potion",
						Name = "Luck Potion",
						Value = 1
					}
				},
				{
					Name = "Weight Potion",
					Chance = 12,
					Reward = {
						Type = "Potion",
						Name = "Weight Potion",
						Value = 1
					}
				},
				{
					Name = "Farm Potion",
					Chance = 10,
					Reward = {
						Type = "Potion",
						Name = "Farm Potion",
						Value = 1
					}
				},
				{
					Name = "Block Potion",
					Chance = 8,
					Reward = {
						Type = "Potion",
						Name = "Block Potion",
						Value = 1
					}
				},
				{
					Name = "+1 Speed",
					Chance = 2,
					Reward = {
						Type = "Speed",
						Value = 1
					},
					Model = "Speed"
				},
				{
					Name = "Candle Bat",
					Chance = 0.25,
					Reward = {
						Type = "Brainrot",
						Name = "Candle Bat"
					}
				}
			}
		}
	end)()
	Modules["Data.Events.HauntedVisitsData"] = (function()
		return {
			WEATHER = "HauntedVisits",
			TITLE = "Haunted Visits",
			GROUP = "HauntedVisits",
			CHAPTER = "HauntedVisits",
			REWARD_SOURCE = "HauntedVisits",
			PASS_SOURCE = "HauntedVisits",
			BUFF_SOURCE = "HauntedVisits",
			VARIANTS = { "Pumpkin", "Witch", "Bone", "Vampire", "Ghost", "Spider", "Candy" },
			HOUSE_START = 150,
			WALL_OFFSET = 59,
			GROUND_Y = -10,
			HOUSE_SCALE = 1.2,
			HOUSE_YAW = 20,
			HOUSE_HALF_WIDTH = 13,
			HOUSE_DEPTH = 20.5,
			KNOCK_CENTER = Vector3.new(0, 4, -9),
			KNOCK_SIZE = Vector3.new(16, 14, 14),
			KNOCK_PADDING = 10,
			KNOCK_WINDOW = 0.5,
			GRAB_TIME = 1.4,
			INTERIOR_ORIGIN = CFrame.new(700, 200, -2500),
			INTERIOR_SPACING = 220,
			STEAL_RADIUS = 8,
			EXIT_RADIUS = 6,
			TRAIL_STEP = 0.1,
			POSITION_PADDING = 6,
			VISIT_ATTRIBUTE = "InHauntedHouse",
			ITEM_ATTRIBUTE = "HauntedItem",
			VISIT_START_ATTRIBUTE = "HauntedVisitStart",
			ACTIVE_ATTRIBUTE = "HauntedVisitsActive",
			ENDS_ATTRIBUTE = "HauntedVisitsEndsAt",
			NEXT_ATTRIBUTE = "HauntedVisitsNextAt",
			DEFAULT_TSUNAMI_SPEED = 0.7,
			DEFAULT_HOUSES = {
				PerStuds = 350,
				Min = 1,
				Max = 3,
				LandMargin = 60,
				RiseRange = 300
			},
			DEFAULT_TRICK_CHANCE = 0.4,
			DEFAULT_MAX_TRICKS = 1,
			DEFAULT_WALK_SPEED = 26,
			DEFAULT_LAYOUTS = { "Parlor", "Library", "Nursery" },
			DEFAULT_WAKE_SECONDS = 1.5,
			DEFAULT_SLEEP_TIMEOUT = 20,
			DEFAULT_STAGE_SECONDS = 20,
			DEFAULT_STEPS = { 0.65, 0.75, 0.85 },
			DEFAULT_CATCH_RADIUS = 4,
			DEFAULT_PASS_XP = {
				Treat = 3,
				Escape = 12,
				EventCap = 150
			},
			DEFAULT_BUFF_SECONDS = 180
		}
	end)()
	Modules["Data.Events.HolidayGiftData"] = (function()
		return {
			Enabled = true,
			POPUP = true,
			POPUP_DELAY = 45,
			TITLE = "HOLIDAY GIFT",
			ATTRIBUTE = "HolidayGiftStep",
			OFFERS = {
				Little = {
					Title = "LITTLE GIFT",
					Subtitle = "Only for new buyers!",
					Key = "HolidayGiftLittle",
					Id = 3740631315,
					Robux = 19,
					Worth = 330,
					Rewards = {
						{
							Type = "Brainrot",
							Name = "Gift Biter"
						},
						{
							Type = "Potion",
							Name = "Christmas Super Luck Potion",
							Value = 1
						},
						{
							Type = "CashTime",
							Value = 900
						}
					}
				},
				Big = {
					Title = "BIG GIFT",
					Subtitle = "Unlocked! One time only!",
					Key = "HolidayGiftBig",
					Id = 3740631377,
					Robux = 99,
					Worth = 1000,
					Rewards = {
						{
							Type = "Brainrot",
							Name = "Tinsel Snake"
						},
						{
							Type = "Potion",
							Name = "Christmas Mega Luck Potion",
							Value = 3
						},
						{
							Type = "Potion",
							Name = "Christmas Mega Block Potion",
							Value = 2
						},
						{
							Type = "CashTime",
							Value = 7200
						},
						{
							Type = "KickTokens",
							Value = 300
						}
					}
				}
			},
			ORDER = { "Little", "Big" }
		}
	end)()
	Modules["Data.Events.LuckyGiftData"] = (function()
		return {
			ENABLED = true,
			TAG = "LuckyGift",
			EVERY = 3600,
			OFFSET = 1800,
			LEAD = 0.75,
			GROW = 1800,
			FALL = 2.4,
			VANISH = 0.8,
			QUICK_GROW = 4,
			SIZE_MIN = 1.6,
			SIZE_MAX = 2.8,
			LUCK_ENTRY = "LuckyGift",
			LUCK_DURATION = 3600,
			ODDS = {
				{
					Luck = 4,
					Weight = 55,
					Tier = "Low"
				},
				{
					Luck = 5,
					Weight = 20,
					Tier = "Mid"
				},
				{
					Luck = 7,
					Weight = 12,
					Tier = "Mid"
				},
				{
					Luck = 10,
					Weight = 8,
					Tier = "High"
				},
				{
					Luck = 15,
					Weight = 4,
					Tier = "High"
				},
				{
					Luck = 25,
					Weight = 1,
					Tier = "Super"
				}
			},
			PEAK_HOURS_UTC = { 11, 12, 13, 14 },
			PEAK_BOOST = 2.5,
			PEAK_FROM_LUCK = 10,
			TIERS = {
				Low = {
					Reveal = 1.6,
					Length = 5.4
				},
				Mid = {
					Reveal = 2.6,
					Length = 7
				},
				High = {
					Reveal = 4,
					Length = 8.8
				},
				Super = {
					Reveal = 6.2,
					Length = 12
				}
			},
			LAND_ATTRIBUTE = "LuckyGiftLandAt",
			NEXT_ATTRIBUTE = "LuckyGiftNextAt",
			SIZE_ATTRIBUTE = "LuckyGiftSize",
			OPENED_ATTRIBUTE = "LuckyGiftOpenedAt",
			TIER_ATTRIBUTE = "LuckyGiftTier",
			LUCK_ATTRIBUTE = "LuckyGiftLuck",
			LUCK_ENDS_ATTRIBUTE = "LuckyGiftLuckEndsAt",
			REST_ATTRIBUTE = "LuckyGiftRest",
			TITLE = "LUCKY GIFT",
			NEXT_TITLE = "NEXT GIFT"
		}
	end)()
	Modules["Data.Events.MegaFloodData"] = (function()
		return {
			ENABLED = false,
			WEATHER = "MegaFlood",
			WATER_Y = -4,
			BLOCK_SINK = 1.2,
			SPEED_ALLOWANCE = 2,
			FLOOD_WAVE = 0.9,
			RUN_ATTRIBUTE = "FloodRun",
			MIN_CRUISE = 18,
			MAX_CRUISE = 42,
			MIN_SPEED_ALLOWANCE = 36,
			SCHEDULED = true,
			EVERY = 3600,
			OFFSET = 0,
			DURATION = 600,
			START_TIME = 1794060000,
			NEXT_ATTRIBUTE = "MegaFloodNextAt",
			ENDS_ATTRIBUTE = "MegaFloodEndsAt",
			REMOTE = "MegaFloodSurf",
			TRAIT = "Surf",
			BOARD_COLORS = {
				Color3.fromRGB(255, 110, 90),
				Color3.fromRGB(40, 200, 200),
				Color3.fromRGB(255, 205, 60),
				Color3.fromRGB(255, 105, 180),
				Color3.fromRGB(120, 200, 80)
			},
			BOARD_PALETTES = {
				{
					Color3.fromRGB(255, 110, 90),
					Color3.fromRGB(39, 196, 216)
				},
				{
					Color3.fromRGB(39, 196, 216),
					Color3.fromRGB(255, 210, 60)
				},
				{
					Color3.fromRGB(255, 205, 60),
					Color3.fromRGB(255, 110, 90)
				},
				{
					Color3.fromRGB(255, 105, 180),
					Color3.fromRGB(39, 196, 216)
				},
				{
					Color3.fromRGB(120, 200, 80),
					Color3.fromRGB(255, 210, 60)
				}
			}
		}
	end)()
	Modules["Data.Events.NightfallData"] = (function()
		return {
			WEATHER = "Nightfall",
			MUTATION = "Spooky",
			EVERY = 1800,
			OFFSET = 900,
			DURATION = 300,
			MIN_LEFT = 30,
			NEXT_ATTRIBUTE = "NightfallNextAt",
			ENDS_ATTRIBUTE = "NightfallEndsAt"
		}
	end)()
	Modules["Data.Events.SantaAAData"] = (function()
		return {
			NAME = "Christmas Admin Abuse",
			SEQUENCE = "SantaAA",
			FILM_SEQUENCE = "SantaAAFilm",
			FILM_KEY = "SantaAAFilmKey",
			EPISODE = "SantaAA",
			PHASE = "SantaAAPhase",
			SCALE_ATTRIBUTE = "SantaAAScale",
			TEST_SCALE = "SantaAATestScale",
			TALK_UNTIL = "SantaAATalkUntil",
			REASON = "SantaAA",
			LUCK_ENTRY = "SantaAA",
			BUFF_SOURCE = "SantaAA",
			THEME = "Christmas",
			FILMS_MODULE = "SantaAA",
			FILMS = {
				Portal = {
					Length = 36,
					OpenAt = 17.2
				},
				Here = {
					Length = 35,
					BurstAt = 26.2
				},
				Empty = {
					Length = 20
				}
			},
			JOIN_MIN = 5,
			BUSY_SEQUENCES = {
				"WitchBoss",
				"TurkeyBoss",
				"GreatFeast",
				"TsunamiKing",
				"HalloweenNight",
				"IceBoss",
				"TimeMachine",
				"KingsRevenge",
				"KingsRevengeAA",
				"WinterAA",
				"ChristmasAA"
			},
			BUSY_ATTRIBUTES = {
				"WitchBossPhase",
				"TurkeyBossPhase",
				"TsunamiKingPhase",
				"GreatFeastPhase",
				"KingsRevengePhase",
				"WinterAAPhase",
				"ChristmasAAPhase"
			},
			PORTAL = {
				Ends = "XmasPortalEnds",
				StopZ = 4.25,
				Part = "XmasPortal",
				Gate = "SantaHatGate",
				Sign = "BillboardGui",
				World = "Xmas"
			},
			MESSAGE = "ENTER THE CHRISTMAS WORLD TO JOIN THE ADMIN ABUSE!",
			MESSAGE_TIME = 6,
			REMINDER = "ADMIN ABUSE IN THE CHRISTMAS WORLD \194\183 %s",
			TIMER = "CHRISTMAS ADMIN ABUSE \194\183 %s",
			ENVIRONMENT_ONLY = "EnvironmentOnly",
			WEATHERS = { "Frozen" },
			AURORA = "Aurora Night",
			DISCO = "Santa Disco",
			STEPS = { "Start", "Burst", "Pull1", "Pull2", "Pull3", "Aurora", "Pull4", "Pull5" },
			LUCK = { 5, 10, 12, 15, 18, 20, 25, 30 },
			BUFFS = {
				{
					cash = 1.5,
					block_multi = 1.1,
					kick_power = 1.05,
					kick_speed = 1.2,
					run_speed = 1.2,
					weight_power = 1.2,
					weight_speed = 1.2
				},
				{
					cash = 2,
					block_multi = 1.2,
					kick_power = 1.1,
					kick_speed = 1.3,
					run_speed = 1.3,
					weight_power = 1.3,
					weight_speed = 1.3
				},
				{
					cash = 2.5,
					block_multi = 1.3,
					kick_power = 1.15,
					kick_speed = 1.4,
					run_speed = 1.4,
					weight_power = 1.4,
					weight_speed = 1.4
				},
				{
					cash = 3,
					block_multi = 1.4,
					kick_power = 1.2,
					kick_speed = 1.5,
					run_speed = 1.5,
					weight_power = 1.5,
					weight_speed = 1.5
				},
				{
					cash = 3.5,
					block_multi = 1.5,
					kick_power = 1.25,
					kick_speed = 1.6,
					run_speed = 1.6,
					weight_power = 1.6,
					weight_speed = 1.6
				},
				{
					cash = 4,
					block_multi = 1.6,
					kick_power = 1.3,
					kick_speed = 1.7,
					run_speed = 1.7,
					weight_power = 1.7,
					weight_speed = 1.7
				},
				{
					cash = 4.5,
					block_multi = 1.8,
					kick_power = 1.4,
					kick_speed = 1.85,
					run_speed = 1.85,
					weight_power = 1.85,
					weight_speed = 1.85
				},
				{
					cash = 5,
					block_multi = 2,
					kick_power = 1.5,
					kick_speed = 2,
					run_speed = 2,
					weight_power = 2,
					weight_speed = 2
				}
			},
			BUFF_ORDER = { "cash", "block_multi", "kick_power", "kick_speed", "run_speed", "weight_power", "weight_speed" },
			EVENTS = {
				{
					Part = 1,
					Name = "LuckMachine",
					At = 0,
					Ends = 300
				},
				{
					Part = 1,
					Name = "LuckCircles",
					At = 0,
					Ends = 420
				},
				{
					Part = 1,
					Name = "MultiplierReactor",
					At = 300,
					Ends = 600
				},
				{
					Part = 1,
					Name = "Wandering Trader",
					At = 480,
					Ends = 840
				},
				{
					Part = 1,
					Name = "LightningEvent",
					At = 600,
					Ends = 900
				},
				{
					Part = 1,
					Name = "Pinata",
					At = 840,
					Ends = 1200
				},
				{
					Part = 1,
					Name = "LiftMachine",
					At = 900,
					Ends = 1200
				},
				{
					Part = 2,
					Name = "MutationPortal",
					At = 0,
					Ends = 300
				},
				{
					Part = 2,
					Name = "LuckMachine",
					At = 0,
					Ends = 300
				},
				{
					Part = 2,
					Name = "LightningEvent",
					At = 300,
					Ends = 600
				},
				{
					Part = 2,
					Name = "LuckCircles",
					At = 300,
					Ends = 600
				},
				{
					Part = 2,
					Name = "MultiplierReactor",
					At = 600,
					Ends = 900
				},
				{
					Part = 2,
					Name = "Pinata",
					At = 600,
					Ends = 900
				}
			},
			ROTATION = {
				Every = 120,
				Length = 420,
				Names = { "Volcano", "Candy", "Wet", "Bacon", "Jungle", "Heavenly", "Phantom", "Carnival", "Enchanted", "Alien", "Void", "Virus", "Zombie Apocalypse" }
			},
			FINALE = {
				"LuckMachine",
				"LiftMachine",
				"MultiplierReactor",
				"LightningEvent",
				"LuckCircles",
				"Pinata",
				"Wandering Trader",
				"MutationPortal",
				"MightyChest"
			},
			ADMIN = {
				Names = { "Miki", "James", "Shon" },
				Shown = 7.5,
				Chat = "<font color=\"#FF5A5A\">[ADMIN]</font> <font color=\"#FFD54A\">%s:</font> %s"
			},
			SACK = { "Full", "Half", "Empty" }
		}
	end)()
	Modules["Data.Events.SkiTuning"] = (function()
		return {
			Tiers = {
				Wood = {
					Speed = 0.8,
					Jump = 1
				},
				Red = {
					Speed = 0.9,
					Jump = 1.3
				},
				Ice = {
					Speed = 1,
					Jump = 1.65
				},
				CandyCane = {
					Speed = 1.08,
					Jump = 2
				},
				Racer = {
					Speed = 1.16,
					Jump = 2.4
				},
				Gold = {
					Speed = 1.25,
					Jump = 2.85
				},
				Diamond = {
					Speed = 1.35,
					Jump = 3.3
				},
				Aurora = {
					Speed = 1.45,
					Jump = 3.8
				}
			},
			MaxTierSpeed = 1.6,
			MaxTierJump = 4,
			Air = {
				Gravity = 85,
				OllieLaunch = 30,
				KickLaunch = 32,
				KickPop = 12,
				RiseCap = 56,
				KickerHeight = 4.5
			},
			JumpBoost = {
				Multi = 1.35,
				Seconds = 1.5
			},
			JumpArrows = {
				Color = Color3.fromRGB(40, 255, 70),
				Count = 3,
				From = 2,
				To = 13,
				Width = 10
			},
			SnowTrail = {
				Color = Color3.fromRGB(95, 105, 125),
				Transparency = 0.5,
				Seconds = 1.2,
				Lift = 0.1
			},
			AirTurn = 0.6,
			JumpCooldown = 0.3,
			Boost = {
				Multi = 1.8,
				Seconds = 2.5,
				Every = { 121.42857142857143, 185.71428571428572 },
				Chance = 0.8,
				Width = 12,
				Length = 14
			},
			Obstacles = false,
			Dark = {
				Tint = Color3.fromRGB(28, 36, 56),
				Amount = 0.85,
				Parts = {
					Kicker_Primary = 0.3
				}
			},
			More = {
				Kicker = 1.4,
				Ice = 1.4
			},
			Coins = {
				Worth = 8,
				Size = 6.75,
				Radius = 7.6,
				Outline = Color3.fromRGB(0, 0, 0),
				HaloGrow = 1.5,
				Period = {
					Base = 50,
					PerD = 0.15
				},
				Count = { 3, 6 },
				Gap = 9,
				Big = {
					Chance = 0.08,
					Size = 1.5,
					Worth = 3
				},
				Kicker = {
					Tier5 = 0.06,
					Tier4 = 0.1,
					Tier3 = 0.22,
					Tier2 = 0.35,
					Plain = 0.5,
					PlainHeight = 8
				},
				AirLift = 2,
				AirSpan = 320,
				Tier2 = {
					Worth = 31,
					Size = 8.25,
					Radius = 9.4,
					Height = 20,
					MinHeight = 17
				},
				Tier3 = {
					Worth = 125,
					Size = 9.75,
					Radius = 10.6,
					Height = 34,
					MinHeight = 30
				},
				Tier4 = {
					Worth = 300,
					Size = 11,
					Radius = 11.5,
					Height = 37,
					MinHeight = 34
				},
				Tier5 = {
					Worth = 750,
					Size = 12.5,
					Radius = 12.5,
					Height = 40.5,
					MinHeight = 38.5
				}
			},
			Alpine = {
				Chance = 0.005,
				Multi = 50,
				HudText = "0.5% to get Alpine Mutation (50x)",
				AutoKick = false
			},
			UpgradeFlake = {
				Chance = 0.1,
				Size = 14,
				Radius = 9,
				Height = 4,
				FromTop = { 0.25, 0.7 },
				MinRun = 120,
				Spin = {
					Seconds = 3,
					Hold = 1.5,
					Side = 9,
					Ahead = 2,
					Up = -1,
					Scale = 0.8
				}
			},
			PassXP = 40
		}
	end)()
	Modules["Data.Events.SpookyHouseData"] = (function()
		return {
			WEATHER = "SpookyHouse",
			TITLE = "Spooky House",
			BUFF_SOURCE = "SpookyHouse",
			PASS_SOURCE = "SpookyHouse",
			KIT = "SpookyHouseKit",
			STOREY_HEIGHT = 23.8,
			TREE_START = 120,
			LAND_MARGIN = 30,
			TREE_SPACING = 70,
			MAX_TREES = 14,
			SHORT_TREES = 8,
			SHORT_SPACING = 20,
			SHORT_LAND_MARGIN = 10,
			SHORT_SIDE = { 0.3, 0.65 },
			SIDE = { 0.25, 0.95 },
			SIDE_SPREAD = 26,
			TREE_COUNT = { 1.5, 1.875, 2.25, 2.625, 3 },
			PREVIEW_RANGE = 1000,
			PREVIEW_GAP = 20,
			GROUND_Y = -10,
			CHAPTER = "SpookyHouse",
			TREE_ORDER = { "Small", "Big", "Ghost", "Witch", "Cursed" },
			TreeKinds = {
				Small = {
					Name = "Small Tree",
					Model = "Tree_Small",
					HP = 1,
					Logs = { 2, 3 },
					Radius = 3,
					Scale = 1
				},
				Big = {
					Name = "Big Tree",
					Model = "Tree_Big",
					HP = 2.6,
					Logs = { 4, 5 },
					Radius = 5.6,
					Scale = 1.12
				},
				Ghost = {
					Name = "Ghost Tree",
					Model = "Tree_Ghost",
					HP = 5.5,
					Logs = { 8, 10 },
					Radius = 7.5,
					Scale = 1.25
				},
				Witch = {
					Name = "Witch Tree",
					Model = "Tree_Witch",
					HP = 10,
					Logs = { 16, 20 },
					Radius = 8.3,
					Scale = 1.38
				},
				Cursed = {
					Name = "Cursed Tree",
					Model = "Tree_Cursed",
					HP = 16,
					Logs = { 29, 36 },
					Radius = 10.5,
					Scale = 1.5
				}
			},
			BEST_TREE = 0.5,
			NEXT_TREE = 0.3,
			LUCKY_MULTIPLIER = 2,
			GOLDEN_MULTIPLIER = 5,
			AxeKinds = {
				{
					Name = "Wooden Axe",
					Model = "Axe_Wooden",
					Damage = 1
				},
				{
					Name = "Stone Axe",
					Model = "Axe_Stone",
					Damage = 2
				},
				{
					Name = "Iron Axe",
					Model = "Axe_Iron",
					Damage = 3
				},
				{
					Name = "Gold Axe",
					Model = "Axe_Gold",
					Damage = 5
				},
				{
					Name = "Witch Axe",
					Model = "Axe_Witch",
					Damage = 8
				},
				{
					Name = "Pumpkin Reaper",
					Model = "Axe_Pumpkin",
					Damage = 12
				}
			},
			CRIT_MULTIPLIER = 3,
			REHIT_TURN = 0.75,
			BASE_STATS = {
				Axes = 1,
				Axe = 1,
				Spin = 2,
				Reach = 12,
				Size = 1,
				Crit = 0,
				TreeKind = 1,
				LogBonus = 1,
				Lucky = 0,
				Golden = 0
			},
			EVERY = 3600,
			OFFSET = 0,
			DURATION = 600,
			MIN_LEFT = 30,
			NEXT_ATTRIBUTE = "SpookyHouseNextAt",
			ENDS_ATTRIBUTE = "SpookyHouseEndsAt",
			TSUNAMI_SPEED = 0.75,
			FILL_XP = 4,
			AUTO_LOGS = 0.5,
			AUTO_DAILY_CAP = 2500,
			FILLED_ATTRIBUTE = "HouseFilled",
			CLAIMED_ATTRIBUTE = "HouseClaimed",
			WALLET_ATTRIBUTE = "HouseWallet",
			UPGRADES_ATTRIBUTE = "HouseUpgrades",
			SKIP_HOUSE_PRODUCT = "Skip Spooky House",
			SKIP_UPGRADES_PRODUCT = "Skip Axe Upgrades",
			REWARD_SWAPS = {
				{
					Id = "CandleBat",
					Part = "FrontWall",
					Old = {
						Type = "Brainrot",
						Name = "Candle Bat"
					},
					NewText = "x4 Luck Potion"
				}
			},
			NOTICE_ATTRIBUTE = "HouseNotice",
			NOTICE_REMOTE = "houseNoticeSeen",
			BASE_SKIN = "SpookyHouse",
			SKIN_NOTICE_ATTRIBUTE = "HouseSkinNotice",
			SKIN_NOTICE_REMOTE = "houseSkinNoticeSeen",
			MILESTONES = { 0.1, 0.2, 0.4, 0.7, 1 },
			Sections = {
				{
					Name = "Frame",
					XP = 100,
					Buffs = {
						brainrot_luck = 2,
						mutation = 2
					},
					Perk = "x2 Luck"
				},
				{
					Name = "Walls",
					XP = 150,
					Buffs = {
						kick_speed = 1.5
					},
					Perk = "x1.5 Kick Speed"
				},
				{
					Name = "Roof",
					XP = 200,
					Buffs = {
						run_speed = 1.3
					},
					Perk = "x1.3 Run Speed"
				},
				{
					Name = "Decorations",
					XP = 300,
					Buffs = {
						block_multi = 3
					},
					Perk = "x3 Lucky Blocks"
				}
			},
			Parts = {
				{
					Id = "Foundation",
					Name = "Foundation",
					Section = 1,
					Logs = 36,
					Pieces = { "S1_01_StoneLip", "S1_02_PorchDeck", "S1_03_Steps" },
					Reward = {
						Type = "CashTime",
						Value = 300
					}
				},
				{
					Id = "Frame",
					Name = "Frame",
					Section = 1,
					Logs = 60,
					Pieces = { "S1_02_BaseBeams", "S1_01_CornerPosts", "S1_04_SidePosts", "S1_05_FrontPosts", "S1_03_TopBeams" },
					Reward = {
						Type = "Boost",
						Name = "Luck",
						Value = 2,
						Duration = 600
					}
				},
				{
					Id = "RoofFrame",
					Name = "Roof Frame",
					Section = 1,
					Logs = 96,
					Pieces = { "S1_01_WallPlate", "S1_02_RaftersFront", "S1_03_RaftersMiddle", "S1_04_RaftersBack", "S1_05_RidgeBeam" },
					Reward = {
						Type = "Potion",
						Name = "Spooky Super Luck Potion",
						Value = 2
					}
				},
				{
					Id = "LeftWall",
					Name = "Left Wall",
					Section = 2,
					Logs = 192,
					Pieces = { "S2_01_LeftLower", "S2_03_LeftUpper", "S2_09_LeftWindows" },
					Reward = {
						Type = "KickTokens",
						Value = 50
					}
				},
				{
					Id = "RightWall",
					Name = "Right Wall",
					Section = 2,
					Logs = 216,
					Pieces = { "S2_02_RightLower", "S2_04_RightUpper", "S2_10_RightWindows" },
					Reward = {
						Type = "Potion",
						Name = "Spooky Super Block Potion",
						Value = 1
					}
				},
				{
					Id = "BackWall",
					Name = "Back Wall",
					Section = 2,
					Logs = 252,
					Pieces = { "S2_05_BackLower", "S2_06_BackUpper", "S2_11_BackWindows" },
					Reward = {
						Type = "CashTime",
						Value = 900
					}
				},
				{
					Id = "FrontWall",
					Name = "Front Wall",
					Section = 2,
					Logs = 300,
					Pieces = { "S2_07_FrontLower", "S2_08_FrontUpper", "S2_12_FrontWindows" },
					Reward = {
						Type = "Potion",
						Name = "Spooky Mega Luck Potion",
						Value = 1
					}
				},
				{
					Id = "Gables",
					Name = "Gables",
					Section = 3,
					Logs = 720,
					Pieces = { "S3_01_Skirt", "S3_03_Brackets", "S3_02_GableBack", "S3_01_GableFace", "S3_14_Fascia" },
					Reward = {
						Type = "Boost",
						Name = "block_multi",
						Value = 2,
						Duration = 900
					}
				},
				{
					Id = "RoofTiles",
					Name = "Roof Tiles",
					Section = 3,
					Logs = 840,
					Pieces = {
						"S3_04_CourseLeft1",
						"S3_05_CourseRight1",
						"S3_06_CourseLeft2",
						"S3_07_CourseRight2",
						"S3_08_CourseLeft3",
						"S3_09_CourseRight3",
						"S3_10_CourseLeft4",
						"S3_11_CourseRight4",
						"S3_12_CourseLeft5",
						"S3_13_CourseRight5",
						"S3_15_Ridge"
					},
					Reward = {
						Type = "Potion",
						Name = "Spooky Super Farm Potion",
						Value = 1
					}
				},
				{
					Id = "WitchTower",
					Name = "Witch Tower",
					Section = 3,
					Logs = 1080,
					Pieces = {
						"S3_16_ChimneyLow",
						"S3_17_ChimneyHigh",
						"S3_22_Dormer",
						"S3_18_TowerBody",
						"S3_19_TowerWindows",
						"S3_20_TowerHat",
						"S3_21_TowerTip",
						"S3_P1_PumpkinLeft",
						"S3_P2_PumpkinRight"
					},
					Reward = {
						Type = "Brainrot",
						Name = "Pumpkinowl"
					}
				},
				{
					Id = "HauntedWalls",
					Name = "Haunted Walls",
					Section = 4,
					Logs = 6000,
					Pieces = { "S4_03_Boards", "S4_02_Shutters", "S4_05_Webs", "S4_04_Slime", "S4_01_Eyes" },
					Reward = {
						Type = "Potion",
						Name = "Spooky Mega Luck Potion",
						Value = 1
					}
				},
				{
					Id = "RoofHaunts",
					Name = "Roof Haunts",
					Section = 4,
					Logs = 7200,
					Pieces = { "S4_03_Slime", "S4_02_HoleEyes", "S4_01_Bats" },
					Reward = {
						Type = "KickTokens",
						Value = 150
					}
				},
				{
					Id = "Porch",
					Name = "Porch",
					Section = 4,
					Logs = 9000,
					Pieces = {
						"S4_01_Posts",
						"S4_02_Canopy",
						"S4_03_SignBoard",
						"S4_04_SignFace",
						"S4_06_Web",
						"S4_05_Lanterns",
						"S4_P1_Pumpkin",
						"S4_P2_Pumpkin",
						"S4_P3_Pumpkin",
						"S4_P4_Pumpkin",
						"S4_P5_Pumpkin"
					},
					Reward = {
						Type = "Potion",
						Name = "Spooky Kick Potion",
						Value = 1
					}
				},
				{
					Id = "Graveyard",
					Name = "Graveyard",
					Section = 4,
					Logs = 10200,
					Pieces = { "S4_07_FenceLeft", "S4_08_FenceRight", "S4_09_FenceBack", "S4_11_Puddle", "S4_10_Graves" },
					Reward = {
						Type = "Brainrot",
						Name = "Zombie Esok"
					}
				}
			},
			Upgrades = {
				{
					Id = "Axe",
					Name = "Axe",
					Branch = "Axe",
					Cost = 0,
					Hex = { 0, 0 },
					Icon = "Axe_Wooden",
					Effect = {},
					Text = "One wooden axe spins around you while you run"
				},
				{
					Id = "Axes2",
					Name = "2 Axes",
					Branch = "Axe",
					Cost = 20,
					Requires = { "Axe" },
					Hex = { -0.5, -1 },
					Icon = "Axes2",
					Effect = {
						Axes = 2
					},
					Text = "A second axe spins with the first"
				},
				{
					Id = "Axes3",
					Name = "3 Axes",
					Branch = "Axe",
					Cost = 450,
					Requires = { "Axes2" },
					Hex = { -1.5, -1 },
					Icon = "Axes3",
					Effect = {
						Axes = 3
					},
					Text = "Three axes"
				},
				{
					Id = "Axes4",
					Name = "4 Axes",
					Branch = "Axe",
					Cost = 1600,
					Requires = { "Axes3" },
					Hex = { -2.5, -1 },
					Icon = "Axes4",
					Effect = {
						Axes = 4
					},
					Text = "Four axes, the most you can have"
				},
				{
					Id = "Stone",
					Name = "Stone Axe",
					Branch = "Axe",
					Cost = 25,
					Requires = { "Axe" },
					Hex = { 0.5, -1 },
					Icon = "Axe_Stone",
					Effect = {
						Axe = 2
					},
					Text = "2 damage a hit, breaks big trees"
				},
				{
					Id = "Iron",
					Name = "Iron Axe",
					Branch = "Axe",
					Cost = 350,
					Requires = { "Stone" },
					Hex = { 1.5, -1 },
					Icon = "Axe_Iron",
					Effect = {
						Axe = 3
					},
					Text = "3 damage a hit, breaks ghost trees"
				},
				{
					Id = "Gold",
					Name = "Gold Axe",
					Branch = "Axe",
					Cost = 1000,
					Requires = { "Iron" },
					Hex = { 2.5, -1 },
					Icon = "Axe_Gold",
					Effect = {
						Axe = 4
					},
					Text = "5 damage a hit, breaks witch trees"
				},
				{
					Id = "Witch",
					Name = "Witch Axe",
					Branch = "Axe",
					Cost = 2600,
					Requires = { "Gold" },
					Hex = { 2, 0 },
					Icon = "Axe_Witch",
					Effect = {
						Axe = 5
					},
					Text = "8 damage a hit, breaks cursed trees"
				},
				{
					Id = "Reaper",
					Name = "Pumpkin Reaper",
					Branch = "Axe",
					Cost = 6000,
					Requires = { "Witch" },
					Hex = { 2.5, 1 },
					Icon = "Axe_Pumpkin",
					Effect = {
						Axe = 6
					},
					Text = "12 damage a hit, cursed trees in two hits"
				},
				{
					Id = "Spin1",
					Name = "Faster Spin I",
					Branch = "Axe",
					Cost = 90,
					Requires = { "Axes2", "Stone" },
					Hex = { 0, -2 },
					Icon = "Spin",
					Effect = {
						Spin = 0.5
					},
					Text = "Axes spin 25% faster"
				},
				{
					Id = "Spin2",
					Name = "Faster Spin II",
					Branch = "Axe",
					Cost = 600,
					Requires = { "Spin1" },
					Hex = { -1, -2 },
					Icon = "Spin",
					Effect = {
						Spin = 1
					},
					Text = "Axes spin 50% faster"
				},
				{
					Id = "Spin3",
					Name = "Faster Spin III",
					Branch = "Axe",
					Cost = 1900,
					Requires = { "Spin2" },
					Hex = { -2, -2 },
					Icon = "Spin",
					Effect = {
						Spin = 1.5
					},
					Text = "Axes spin 75% faster"
				},
				{
					Id = "Bigger1",
					Name = "Bigger Axes I",
					Branch = "Axe",
					Cost = 700,
					Requires = { "Spin1", "Iron" },
					Hex = { 1, -2 },
					Icon = "Bigger",
					Effect = {
						Reach = 2,
						Size = 0.3
					},
					Text = "Bigger axes, 2 studs more radius"
				},
				{
					Id = "Bigger2",
					Name = "Bigger Axes II",
					Branch = "Axe",
					Cost = 2200,
					Requires = { "Bigger1", "Gold" },
					Hex = { 2, -2 },
					Icon = "Bigger",
					Effect = {
						Reach = 4,
						Size = 0.6
					},
					Text = "Huge axes, 4 studs more radius"
				},
				{
					Id = "Radius1",
					Name = "Radius I",
					Branch = "Radius",
					Cost = 50,
					Requires = { "Axe" },
					Hex = { -0.5, 1 },
					Icon = "Radius",
					Effect = {
						Radius = 3
					},
					Text = "The axes sweep 3 studs wider"
				},
				{
					Id = "Radius2",
					Name = "Radius II",
					Branch = "Radius",
					Cost = 700,
					Requires = { "Radius1" },
					Hex = { -1, 2 },
					Icon = "Radius",
					Effect = {
						Radius = 6
					},
					Text = "The axes sweep 6 studs wider"
				},
				{
					Id = "Radius3",
					Name = "Radius III",
					Branch = "Radius",
					Cost = 2400,
					Requires = { "Radius2" },
					Hex = { -0.5, 3 },
					Icon = "Radius",
					Effect = {
						Radius = 9
					},
					Text = "The axes sweep 9 studs wider"
				},
				{
					Id = "Crit1",
					Name = "Critical Hits I",
					Branch = "Axe",
					Cost = 900,
					Requires = { "Bigger1", "Spin2" },
					Hex = { -0.5, -3 },
					Icon = "Crit",
					Effect = {
						Crit = 0.1
					},
					Text = "10% of hits are crits: x3 damage"
				},
				{
					Id = "Crit2",
					Name = "Critical Hits II",
					Branch = "Axe",
					Cost = 2800,
					Requires = { "Crit1", "Bigger2" },
					Hex = { 0.5, -3 },
					Icon = "Crit",
					Effect = {
						Crit = 0.2
					},
					Text = "20% of hits are crits: x3 damage"
				},
				{
					Id = "BigTrees",
					Name = "Bigger Trees",
					Branch = "Trees",
					Cost = 75,
					Requires = { "Axe" },
					Needs = { "Stone" },
					Hex = { -1, 0 },
					Icon = "Tree_Big",
					Effect = {
						TreeKind = 2
					},
					Text = "Big trees grow on your runs: more logs"
				},
				{
					Id = "GhostTrees",
					Name = "Ghost Trees",
					Branch = "Trees",
					Cost = 900,
					Requires = { "BigTrees" },
					Needs = { "Iron" },
					Hex = { -2, 0 },
					Icon = "Tree_Ghost",
					Effect = {
						TreeKind = 3
					},
					Text = "Mutated ghost trees: lots of logs"
				},
				{
					Id = "WitchTrees",
					Name = "Witch Trees",
					Branch = "Trees",
					Cost = 2600,
					Requires = { "GhostTrees" },
					Needs = { "Gold" },
					Hex = { -2.5, 1 },
					Icon = "Tree_Witch",
					Effect = {
						TreeKind = 4
					},
					Text = "Mutated witch trees: even more logs"
				},
				{
					Id = "CursedTrees",
					Name = "Cursed Trees",
					Branch = "Trees",
					Cost = 6000,
					Requires = { "WitchTrees" },
					Needs = { "Witch" },
					Hex = { -1.5, 1 },
					Icon = "Tree_Cursed",
					Effect = {
						TreeKind = 5
					},
					Text = "Mutated cursed trees: the most logs"
				},
				{
					Id = "LogBonus1",
					Name = "Log Bonus I",
					Branch = "Logs",
					Cost = 60,
					Requires = { "Axe" },
					Hex = { 1, 0 },
					Icon = "LogBonus",
					Effect = {
						LogBonus = 1.1
					},
					Text = "Every tree drops 10% more logs"
				},
				{
					Id = "LogBonus2",
					Name = "Log Bonus II",
					Branch = "Logs",
					Cost = 900,
					Requires = { "LogBonus1" },
					Hex = { 2, 2 },
					Icon = "LogBonus",
					Effect = {
						LogBonus = 1.25
					},
					Text = "Every tree drops 25% more logs"
				},
				{
					Id = "Lucky1",
					Name = "Lucky Logs I",
					Branch = "Logs",
					Cost = 450,
					Requires = { "LogBonus1" },
					Hex = { 0.5, 1 },
					Icon = "Lucky",
					Effect = {
						Lucky = 0.05
					},
					Text = "1 tree in 20 drops double logs"
				},
				{
					Id = "Lucky2",
					Name = "Lucky Logs II",
					Branch = "Logs",
					Cost = 1600,
					Requires = { "Lucky1" },
					Hex = { 0, 2 },
					Icon = "Lucky",
					Effect = {
						Lucky = 0.1
					},
					Text = "1 tree in 10 drops double logs"
				},
				{
					Id = "Golden",
					Name = "Golden Trees",
					Branch = "Logs",
					Cost = 650,
					Requires = { "LogBonus1" },
					Hex = { 1.5, 1 },
					Icon = "Golden",
					Effect = {
						Golden = 0.02
					},
					Text = "1 tree in 50 is golden: 5x logs"
				},
				{
					Id = "LogBonus3",
					Name = "Log Bonus III",
					Branch = "Logs",
					Cost = 3000,
					Requires = { "Golden", "Lucky1" },
					Hex = { 1, 2 },
					Icon = "LogBonus",
					Effect = {
						LogBonus = 1.5
					},
					Text = "Every tree drops 50% more logs"
				}
			}
		}
	end)()
	Modules["Data.Events.SpookySeason"] = (function()
		return {
			GROUP = "SpookySeason"
		}
	end)()
	Modules["Data.Events.SpookySurgeData"] = (function()
		return {
			WEATHER = "SpookySurge",
			TITLE = "Spooky Surge",
			GROUP = "SpookySurge",
			CHAPTER = "SpookySurge",
			REWARD_SOURCE = "SpookySurge",
			PORTAL_CHANCE = 1,
			PORTAL_START = 150,
			PORTAL_LAND_MARGIN = 60,
			PORTAL_SIDE = 30,
			GROUND_Y = -10,
			ENTER_RADIUS = 7,
			PICKUP_RADIUS = 6,
			EXIT_RADIUS = 8,
			WALK_SPEED = 24,
			MUSIC_SPEED = 0.75,
			DEPTH_ATTRIBUTE = "Depth",
			CLASSES = { "Near", "Mid", "Deep" },
			MAP_NAME = "SurgeArea",
			CARRIED_ATTRIBUTE = "SurgeCarried",
			REQUEST_ATTRIBUTE = "SurgeRequest",
			XP_ATTRIBUTE = "SurgeXP",
			TIER_ATTRIBUTE = "SurgeTier",
			TRIP_ATTRIBUTE = "SurgeTripStart",
			STAGE_ATTRIBUTE = "SurgeGhostStage",
			ACTIVE_ATTRIBUTE = "SurgeActive",
			ENDS_ATTRIBUTE = "SurgeEndsAt",
			NEXT_ATTRIBUTE = "SurgeNextAt",
			REQUEST_COUNTS = {
				Near = { 2, 3 },
				Mid = { 1, 2 },
				Deep = { 1, 1 }
			},
			REQUEST_WEIGHTS = {
				Near = 45,
				Mid = 35,
				Deep = 20
			},
			CATCH_RADIUS = 4,
			GHOST_HEIGHT = 3,
			MIN_GHOST_BASE = 4,
			Items = {
				{
					Name = "Zombie Hand",
					Rarity = "Common",
					Class = "Near"
				},
				{
					Name = "Eyeball",
					Rarity = "Uncommon",
					Class = "Near"
				},
				{
					Name = "Swamp Toad",
					Rarity = "Rare",
					Class = "Mid"
				},
				{
					Name = "Bat Wing",
					Rarity = "Epic",
					Class = "Mid"
				},
				{
					Name = "Crystal Skull",
					Rarity = "Legendary",
					Class = "Deep"
				}
			},
			DEFAULT_XP = {
				Near = 10,
				Mid = 20,
				Deep = 30
			},
			DEFAULT_SPOTS = {
				Near = 3,
				Mid = 2,
				Deep = 1
			},
			DEFAULT_CAPACITY = 3,
			DEFAULT_THRESHOLDS = { 39, 104, 182, 286, 416 },
			DEFAULT_TIER_SPEED_UP = 0.05,
			DEFAULT_MAX_SHARE = 0.9,
			DEFAULT_STAGE_SECONDS = 25,
			DEFAULT_STEPS = { 0.65 },
			DEFAULT_WARNINGS = { 60, 20 },
			DEFAULT_BUFF_SECONDS = 600,
			DEFAULT_WITCH = "Lantern Centaur"
		}
	end)()
	Modules["Data.Events.SurfEventData"] = (function()
		return {
			LIVEOPS_GROUP = "SurfEvent",
			REMOTE = "SurfEvent",
			ACTION_REMOTE = "SurfEventAction",
			STATE_ATTRIBUTE = "SurfEventState",
			ON_ATTRIBUTE = "SurfEventOn",
			ENDS_ATTRIBUTE = "SurfEventEndsAt",
			PROMPT_ATTRIBUTE = "SurfQuests",
			TOOL_ATTRIBUTE = "SurfFind",
			TOOL_TAG = "SurfFindTool",
			TOOL_SCALE = 0.55,
			BUFF_MINUTES = 10,
			ITEMS = {
				{
					Id = "Seashell",
					Name = "Seashell",
					Weight = 30,
					BuffText = "x2 Kick Speed",
					Color = Color3.fromRGB(255, 170, 150),
					Icon = "rbxassetid://124561983028811",
					Buff = {
						{
							Type = "kick_speed",
							Value = 2
						}
					}
				},
				{
					Id = "Starfish",
					Name = "Starfish",
					Weight = 25,
					BuffText = "x5 Cash",
					Color = Color3.fromRGB(255, 140, 50),
					Icon = "rbxassetid://106227631871472",
					Buff = {
						{
							Type = "Cash",
							Value = 5
						}
					}
				},
				{
					Id = "Coral",
					Name = "Coral",
					Weight = 20,
					BuffText = "x3 Lift Speed",
					Color = Color3.fromRGB(255, 90, 115),
					Icon = "rbxassetid://109243258952928",
					Buff = {
						{
							Type = "weight_speed",
							Value = 3
						}
					}
				},
				{
					Id = "Pearl",
					Name = "Pearl",
					Weight = 15,
					BuffText = "x2 Run Speed",
					Color = Color3.fromRGB(235, 230, 255),
					Icon = "rbxassetid://79950218367692",
					Buff = {
						{
							Type = "run_speed",
							Value = 2
						}
					}
				},
				{
					Id = "Bottle",
					Name = "Message in a Bottle",
					Weight = 6,
					Rare = true,
					BuffText = "x4 Luck",
					Color = Color3.fromRGB(90, 220, 160),
					Icon = "rbxassetid://93732756063515",
					Buff = {
						{
							Type = "mutation",
							Value = 4
						},
						{
							Type = "brainrot_luck",
							Value = 4
						}
					}
				},
				{
					Id = "GoldenShell",
					Name = "Golden Shell",
					Weight = 4,
					Rare = true,
					BuffText = "x3 Lucky Blocks",
					Color = Color3.fromRGB(255, 205, 50),
					Icon = "rbxassetid://130543549446891",
					Buff = {
						{
							Type = "block_multi",
							Value = 3
						}
					}
				}
			},
			ROLLS = 2,
			MIN_DISTANCE = 50,
			AREAS = {
				Common = {
					SpawnChance = 6,
					PityKicks = 8
				},
				Rare = {
					SpawnChance = 8,
					PityKicks = 7
				},
				Epic = {
					SpawnChance = 10,
					PityKicks = 7
				},
				Legendary = {
					SpawnChance = 12,
					PityKicks = 7
				},
				Mythic = {
					SpawnChance = 15,
					PityKicks = 6
				},
				Godly = {
					SpawnChance = 18,
					PityKicks = 6
				},
				Secret = {
					SpawnChance = 20,
					PityKicks = 6
				},
				Rainbow = {
					SpawnChance = 20,
					PityKicks = 6
				},
				Hacked = {
					SpawnChance = 22,
					PityKicks = 5
				},
				OG = {
					SpawnChance = 24,
					PityKicks = 5
				},
				Celestial = {
					SpawnChance = 25,
					PityKicks = 4
				},
				Eternal = {
					SpawnChance = 12,
					PityKicks = 6
				},
				["Eternal+"] = {
					SpawnChance = 15,
					PityKicks = 6
				},
				Abyssal = {
					SpawnChance = 20,
					PityKicks = 5
				},
				["Abyssal+"] = {
					SpawnChance = 25,
					PityKicks = 5
				},
				Cosmic = {
					SpawnChance = 28,
					PityKicks = 4
				}
			},
			BASE_RATE = 0.2,
			MAX_CHANCE = 0.95,
			PICKUP_RADIUS = 8,
			PICKUP_HEIGHT = 12,
			PICKUP_SLACK = 30,
			FLOAT = 4.5,
			HOME_CLEAR = 60,
			START_CLEAR = 40,
			LANE_SPREAD = 0.55,
			MAX_BAG = 9999,
			COURSE_SCALE = 3.5,
			TIERS = {
				{
					Id = "B",
					Name = "B TIER",
					Hint = "Easy",
					Color = Color3.fromRGB(70, 215, 110),
					Fallback = { "Seashell", "Starfish" },
					Asks = {
						{
							Count = 2,
							EachAbove = 14
						},
						{
							Count = 3,
							AverageAbove = 18
						}
					}
				},
				{
					Id = "A",
					Name = "A TIER",
					Hint = "Hard",
					Color = Color3.fromRGB(185, 105, 255),
					Fallback = { "Bottle", "GoldenShell" },
					Asks = {
						{
							Count = 3,
							AverageBelow = 18,
							AverageFrom = 12
						},
						{
							Count = 2,
							TotalBelow = 14
						}
					}
				},
				{
					Id = "S",
					Name = "S TIER",
					Hint = "Very hard",
					Color = Color3.fromRGB(255, 196, 40),
					Fallback = { "Bottle", "GoldenShell", "GoldenShell" },
					Asks = {
						{
							Count = 3,
							AverageBelow = 12
						}
					}
				}
			},
			POOLS = {
				S = {
					{
						Chance = 0.1,
						Reward = {
							Type = "Brainrot",
							Slot = "Hard"
						}
					},
					{
						Chance = 1,
						Reward = {
							Type = "Brainrot",
							Slot = "Easy"
						}
					},
					{
						Chance = 1,
						Reward = {
							Type = "Speed",
							Value = 1
						}
					},
					{
						Chance = 8,
						Reward = {
							Type = "Potion",
							Name = "Super Luck Potion",
							Value = 1
						}
					},
					{
						Chance = 10,
						Reward = {
							Type = "Potion",
							Name = "Super Farm Potion",
							Value = 1
						}
					},
					{
						Chance = 16,
						Reward = {
							Type = "Potion",
							Name = "Super Weight Potion",
							Value = 1
						}
					},
					{
						Chance = 17.9,
						Reward = {
							Type = "Potion",
							Name = "Super Cash Potion",
							Value = 1
						}
					},
					{
						Chance = 22,
						Reward = {
							Type = "KickTokens",
							Value = 75
						}
					},
					{
						Chance = 24,
						Reward = {
							Type = "CashTime",
							Value = 43200
						}
					}
				},
				A = {
					{
						Chance = 0.04,
						Reward = {
							Type = "Brainrot",
							Slot = "Hard"
						}
					},
					{
						Chance = 0.5,
						Reward = {
							Type = "Brainrot",
							Slot = "Easy"
						}
					},
					{
						Chance = 0.5,
						Reward = {
							Type = "Speed",
							Value = 1
						}
					},
					{
						Chance = 9,
						Reward = {
							Type = "Potion",
							Name = "Luck Potion",
							Value = 1
						}
					},
					{
						Chance = 10,
						Reward = {
							Type = "Potion",
							Name = "Farm Potion",
							Value = 1
						}
					},
					{
						Chance = 16,
						Reward = {
							Type = "Potion",
							Name = "Weight Potion",
							Value = 1
						}
					},
					{
						Chance = 17.96,
						Reward = {
							Type = "Potion",
							Name = "Cash Potion",
							Value = 1
						}
					},
					{
						Chance = 22,
						Reward = {
							Type = "KickTokens",
							Value = 50
						}
					},
					{
						Chance = 24,
						Reward = {
							Type = "CashTime",
							Value = 7200
						}
					}
				},
				B = {
					{
						Chance = 0.1,
						Reward = {
							Type = "Brainrot",
							Slot = "Easy"
						}
					},
					{
						Chance = 0.4,
						Reward = {
							Type = "Speed",
							Value = 1
						}
					},
					{
						Chance = 6.5,
						Reward = {
							Type = "Potion",
							Name = "Farm Potion",
							Value = 1
						}
					},
					{
						Chance = 8,
						Reward = {
							Type = "Potion",
							Name = "Weight Potion",
							Value = 1
						}
					},
					{
						Chance = 10,
						Reward = {
							Type = "Potion",
							Name = "Cash Potion",
							Value = 1
						}
					},
					{
						Chance = 15,
						Reward = {
							Type = "KickTokens",
							Value = 25
						}
					},
					{
						Chance = 18,
						Reward = {
							Type = "CashTime",
							Value = 3600
						}
					},
					{
						Chance = 20,
						Reward = {
							Type = "CashTime",
							Value = 1800
						}
					},
					{
						Chance = 22,
						Reward = {
							Type = "CashTime",
							Value = 900
						}
					}
				}
			},
			BRAINROTS = {
				Easy = {
					Name = "Pellicano Bagnino",
					Best = 1.5
				},
				Hard = {
					Name = "Iguana Cavalcaonde",
					Best = 2.75
				},
				Drop = {
					Name = "Orango Bermudone",
					Best = 4,
					OneIn = 5000000
				}
			},
			LIMITEDS = {
				{
					Podium = "Product 2",
					Name = "Cesarone Imperatore",
					Best = 2.5,
					Robux = 1000,
					Stock = 12500,
					ProductId = 3731201254
				},
				{
					Podium = "Product 1",
					Name = "Stegosauro Skateboardo",
					Best = 2.75,
					Robux = 1200,
					Stock = 10000,
					ProductId = 3731201141
				},
				{
					Podium = "Product 3",
					Name = "Bradipone Glaciale",
					Best = 3.25,
					Robux = 2000,
					Stock = 7500,
					ProductId = 3731201350
				}
			},
			ById = {},
			TierById = {}
		}
	end)()
	Modules["Data.Events.SurfTreeData"] = (function()
		return {
			BUY_REMOTE = "SurfUpgrade",
			POINTS_ATTRIBUTE = "SurfPoints",
			WALLET_ATTRIBUTE = "SurfPoints",
			UPGRADES_ATTRIBUTE = "SurfUpgrades",
			POINTS_PER_SECOND = 250,
			COST_SCALE = 10,
			ROOT = "Board",
			BoardKinds = {
				{
					Name = "Foam Board",
					Speed = 0
				},
				{
					Name = "Wood Board",
					Speed = 0.02,
					Color = Color3.fromRGB(201, 138, 75)
				},
				{
					Name = "Fiber Board",
					Speed = 0.04,
					Color = Color3.fromRGB(242, 246, 250)
				},
				{
					Name = "Carbon Board",
					Speed = 0.06,
					Color = Color3.fromRGB(58, 63, 74)
				},
				{
					Name = "Gold Board",
					Speed = 0.08,
					Color = Color3.fromRGB(255, 204, 51)
				},
				{
					Name = "Rainbow Board",
					Speed = 0.1,
					Rainbow = {
						Color3.fromRGB(255, 77, 77),
						Color3.fromRGB(255, 159, 26),
						Color3.fromRGB(255, 225, 26),
						Color3.fromRGB(61, 220, 90),
						Color3.fromRGB(47, 168, 255),
						Color3.fromRGB(155, 92, 255)
					}
				}
			},
			Branches = {
				{
					Name = "Board",
					Color = Color3.fromRGB(39, 196, 216)
				},
				{
					Name = "Tricks",
					Color = Color3.fromRGB(255, 200, 40)
				},
				{
					Name = "Balance",
					Color = Color3.fromRGB(255, 111, 145)
				},
				{
					Name = "Swim",
					Color = Color3.fromRGB(255, 70, 70)
				},
				{
					Name = "Rings",
					Color = Color3.fromRGB(63, 140, 232)
				},
				{
					Name = "Beach",
					Color = Color3.fromRGB(255, 176, 59)
				}
			},
			Upgrades = {
				{
					Id = "Board",
					Tile = "Axe",
					Branch = "Board",
					Name = "Foam Board",
					Cost = 0,
					Effect = {},
					Label = { "BOARD" },
					Icon = "board_foam",
					Text = "Your first surf board. Ride the Mega Flood!"
				},
				{
					Id = "Speed1",
					Tile = "Axes2",
					Branch = "Board",
					Name = "Top Speed I",
					Cost = 200,
					Requires = { "Board" },
					Effect = {
						Pump = 0.03
					},
					Label = { "SPEED I" },
					Icon = "speed",
					Text = "Surf 3% faster, top speed too"
				},
				{
					Id = "Speed2",
					Tile = "Axes3",
					Branch = "Board",
					Name = "Top Speed II",
					Cost = 4500,
					Requires = { "Speed1" },
					Effect = {
						Pump = 0.06
					},
					Label = { "SPEED II" },
					Icon = "speed",
					Text = "Surf 6% faster, top speed too"
				},
				{
					Id = "Speed3",
					Tile = "Axes4",
					Branch = "Board",
					Name = "Top Speed III",
					Cost = 16000,
					Requires = { "Speed2" },
					Effect = {
						Pump = 0.1
					},
					Label = { "SPEED III" },
					Icon = "speed",
					Text = "Surf 10% faster, top speed too"
				},
				{
					Id = "Wood",
					Tile = "Stone",
					Branch = "Board",
					Name = "Wood Board",
					Cost = 250,
					Requires = { "Board" },
					Effect = {
						Board = 2
					},
					Label = { "WOOD" },
					Icon = "board_wood",
					Text = "A wooden board: +2% top speed"
				},
				{
					Id = "Fiber",
					Tile = "Iron",
					Branch = "Board",
					Name = "Fiber Board",
					Cost = 3500,
					Requires = { "Wood" },
					Effect = {
						Board = 3
					},
					Label = { "FIBER" },
					Icon = "board_fiber",
					Text = "A shiny white board: +4% top speed"
				},
				{
					Id = "Carbon",
					Tile = "Gold",
					Branch = "Board",
					Name = "Carbon Board",
					Cost = 10000,
					Requires = { "Fiber" },
					Effect = {
						Board = 4
					},
					Label = { "CARBON" },
					Icon = "board_carbon",
					Text = "A black racing board: +6% top speed"
				},
				{
					Id = "GoldBoard",
					Tile = "Witch",
					Branch = "Board",
					Name = "Gold Board",
					Cost = 26000,
					Requires = { "Carbon" },
					Effect = {
						Board = 5
					},
					Label = { "GOLD" },
					Icon = "board_gold",
					Text = "A golden board: +8% top speed"
				},
				{
					Id = "Rainbow",
					Tile = "Reaper",
					Branch = "Board",
					Name = "Rainbow Board",
					Cost = 60000,
					Requires = { "GoldBoard" },
					Effect = {
						Board = 6
					},
					Label = { "RAINBOW", "BOARD" },
					Icon = "board_rainbow",
					Text = "The rainbow board: +10% top speed!"
				},
				{
					Id = "Spin1",
					Tile = "Spin1",
					Branch = "Tricks",
					Name = "Big Air I",
					Cost = 900,
					Requires = { "Speed1", "Wood" },
					Effect = {
						JumpHeight = 0.15,
						SpinRate = 0.15
					},
					Label = { "BIG", "AIR I" },
					Icon = "spin",
					Text = "Jump 15% higher and spin 15% faster"
				},
				{
					Id = "Spin2",
					Tile = "Spin2",
					Branch = "Tricks",
					Name = "Big Air II",
					Cost = 6000,
					Requires = { "Spin1" },
					Effect = {
						JumpHeight = 0.3,
						SpinRate = 0.25
					},
					Label = { "BIG", "AIR II" },
					Icon = "spin",
					Text = "Jump 30% higher and spin 25% faster"
				},
				{
					Id = "Spin3",
					Tile = "Spin3",
					Branch = "Tricks",
					Name = "Big Air III",
					Cost = 19000,
					Requires = { "Spin2" },
					Effect = {
						JumpHeight = 0.5,
						SpinRate = 0.35
					},
					Label = { "BIG", "AIR III" },
					Icon = "spin",
					Text = "Jump 50% higher and spin 35% faster"
				},
				{
					Id = "Score1",
					Tile = "Bigger1",
					Branch = "Tricks",
					Name = "Trick Bonus I",
					Cost = 7000,
					Requires = { "Spin1", "Fiber" },
					Effect = {
						TrickScore = 0.1
					},
					Label = { "TRICK", "BONUS I" },
					Icon = "star",
					Text = "+10% points for every trick"
				},
				{
					Id = "Score2",
					Tile = "Bigger2",
					Branch = "Tricks",
					Name = "Trick Bonus II",
					Cost = 22000,
					Requires = { "Score1", "Carbon" },
					Effect = {
						TrickScore = 0.25
					},
					Label = { "TRICK", "BONUS II" },
					Icon = "star",
					Text = "+25% points for every trick"
				},
				{
					Id = "Combo6",
					Tile = "Crit1",
					Branch = "Tricks",
					Name = "Big Combo I",
					Cost = 9000,
					Requires = { "Score1", "Spin2" },
					Effect = {
						ComboCap = 6
					},
					Label = { "BIG", "COMBO I" },
					Icon = "combo6",
					Text = "Your combo can climb to x6"
				},
				{
					Id = "Combo8",
					Tile = "Crit2",
					Branch = "Tricks",
					Name = "Big Combo II",
					Cost = 28000,
					Requires = { "Combo6", "Score2" },
					Effect = {
						ComboCap = 8
					},
					Label = { "BIG", "COMBO II" },
					Icon = "combo8",
					Text = "Your combo can climb to x8"
				},
				{
					Id = "Swim1",
					Tile = "Radius1",
					Branch = "Swim",
					Name = "Fast Swim I",
					Cost = 500,
					Requires = { "Board" },
					Effect = {
						SwimSpeed = 0.04
					},
					Label = { "SWIM I" },
					Icon = "swimring",
					Text = "Swim home 4% faster after a wipeout"
				},
				{
					Id = "Swim2",
					Tile = "Radius2",
					Branch = "Swim",
					Name = "Fast Swim II",
					Cost = 7000,
					Requires = { "Swim1" },
					Effect = {
						SwimSpeed = 0.08
					},
					Label = { "SWIM II" },
					Icon = "swimring",
					Text = "Swim home 8% faster after a wipeout"
				},
				{
					Id = "Swim3",
					Tile = "Radius3",
					Branch = "Swim",
					Name = "Fast Swim III",
					Cost = 24000,
					Requires = { "Swim2" },
					Effect = {
						SwimSpeed = 0.13
					},
					Label = { "SWIM III" },
					Icon = "swimring",
					Text = "Swim home 13% faster after a wipeout"
				},
				{
					Id = "Steady1",
					Tile = "BigTrees",
					Branch = "Balance",
					Name = "Steady Feet I",
					Cost = 750,
					Requires = { "Board" },
					Effect = {
						Slim = 0.15
					},
					Label = { "STEADY", "FEET I" },
					Icon = "flipflops",
					Text = "Slip past obstacles: 15% smaller hits"
				},
				{
					Id = "SecondWind",
					Tile = "GhostTrees",
					Branch = "Balance",
					Name = "Second Wind",
					Cost = 9000,
					Requires = { "Steady1" },
					Effect = {
						SecondWind = true
					},
					Label = { "SECOND", "WIND" },
					Icon = "second_wind",
					Text = "Wipe out once and still get the Surf trait"
				},
				{
					Id = "Steady2",
					Tile = "WitchTrees",
					Branch = "Balance",
					Name = "Steady Feet II",
					Cost = 26000,
					Requires = { "SecondWind" },
					Effect = {
						Slim = 0.3
					},
					Label = { "STEADY", "FEET II" },
					Icon = "flipflops",
					Text = "Slip past obstacles: 30% smaller hits"
				},
				{
					Id = "IronCore",
					Tile = "CursedTrees",
					Branch = "Balance",
					Name = "Iron Core",
					Cost = 60000,
					Requires = { "Steady2" },
					Effect = {
						IronCore = true
					},
					Label = { "IRON", "CORE" },
					Icon = "shield",
					Text = "Shrug off the first obstacle every run"
				},
				{
					Id = "Points1",
					Tile = "LogBonus1",
					Branch = "Rings",
					Name = "Point Boost I",
					Cost = 600,
					Requires = { "Board" },
					Effect = {
						AllPoints = 0.1
					},
					Label = { "POINT", "BOOST I" },
					Icon = "points_up",
					Text = "+10% Surf Points from every run"
				},
				{
					Id = "Points2",
					Tile = "LogBonus2",
					Branch = "Rings",
					Name = "Point Boost II",
					Cost = 9000,
					Requires = { "Points1" },
					Effect = {
						AllPoints = 0.25
					},
					Label = { "POINT", "BOOST II" },
					Icon = "points_up",
					Text = "+25% Surf Points from every run"
				},
				{
					Id = "Rings1",
					Tile = "Lucky1",
					Branch = "Rings",
					Name = "Ring Hunter I",
					Cost = 4500,
					Requires = { "Points1" },
					Effect = {
						RingPoints = 0.5
					},
					Label = { "RING", "HUNTER I" },
					Icon = "ring_hunter",
					Text = "+50% points for every ring"
				},
				{
					Id = "Rings2",
					Tile = "Lucky2",
					Branch = "Rings",
					Name = "Ring Hunter II",
					Cost = 16000,
					Requires = { "Rings1" },
					Effect = {
						RingPoints = 1
					},
					Label = { "RING", "HUNTER II" },
					Icon = "ring_hunter",
					Text = "Double points for every ring"
				},
				{
					Id = "Boost",
					Tile = "Golden",
					Branch = "Rings",
					Name = "Ring Rush",
					Cost = 6500,
					Requires = { "Points1" },
					Effect = {
						RingBoost = 1
					},
					Label = { "RING", "RUSH" },
					Icon = "ring_rush",
					Text = "Ring speed boosts last 1 second longer"
				},
				{
					Id = "Points3",
					Tile = "LogBonus3",
					Branch = "Rings",
					Name = "Point Boost III",
					Cost = 30000,
					Requires = { "Boost", "Rings1" },
					Effect = {
						AllPoints = 0.5
					},
					Label = { "POINT", "BOOST III" },
					Icon = "points_up",
					Text = "+50% Surf Points from every run"
				},
				{
					Id = "Finder1",
					Tile = "New",
					Branch = "Beach",
					Name = "Item Finder I",
					Cost = 3000,
					Requires = { "Swim2", "Swim3" },
					Effect = {
						FindRate = 0.2
					},
					Label = { "ITEM", "FINDER I" },
					Icon = "coin",
					Text = "+100% beach finds on surf runs"
				},
				{
					Id = "Finder2",
					Tile = "New",
					Branch = "Beach",
					Name = "Item Finder II",
					Cost = 15000,
					Requires = { "Finder1" },
					Effect = {
						FindRate = 0.5
					},
					Label = { "ITEM", "FINDER II" },
					Icon = "coin",
					Text = "+250% beach finds on surf runs"
				},
				{
					Id = "Finder3",
					Tile = "New",
					Branch = "Beach",
					Name = "Item Finder III",
					Cost = 45000,
					Requires = { "Finder2" },
					Effect = {
						FindRate = 0.9
					},
					Label = { "ITEM", "FINDER III" },
					Icon = "coin",
					Text = "+450% beach finds on surf runs"
				},
				{
					Id = "LuckyFind1",
					Tile = "New",
					Branch = "Beach",
					Name = "Lucky Finds I",
					Cost = 6000,
					Requires = { "Spin2", "Spin3", "Combo6" },
					Effect = {
						FindLuck = 0.25
					},
					Label = { "LUCKY", "FINDS I" },
					Icon = "heart",
					Text = "+125% beach finds on surf runs"
				},
				{
					Id = "LuckyFind2",
					Tile = "New",
					Branch = "Beach",
					Name = "Lucky Finds II",
					Cost = 25000,
					Requires = { "LuckyFind1" },
					Effect = {
						FindLuck = 0.65
					},
					Label = { "LUCKY", "FINDS II" },
					Icon = "heart",
					Text = "+325% beach finds on surf runs"
				},
				{
					Id = "RareFind1",
					Tile = "New",
					Branch = "Beach",
					Name = "Rare Finds I",
					Cost = 12000,
					Requires = { "Score1", "Score2", "Combo8" },
					Effect = {
						RareFinds = 1.5
					},
					Label = { "RARE", "FINDS I" },
					Icon = "star",
					Text = "Bottles and Golden Shells 1.5x as common"
				},
				{
					Id = "RareFind2",
					Tile = "New",
					Branch = "Beach",
					Name = "Rare Finds II",
					Cost = 40000,
					Requires = { "RareFind1" },
					Effect = {
						RareFinds = 2
					},
					Label = { "RARE", "FINDS II" },
					Icon = "star",
					Text = "Bottles and Golden Shells twice as common"
				},
				{
					Id = "Magnet",
					Tile = "New",
					Branch = "Beach",
					Name = "Magnet",
					Cost = 8000,
					Requires = { "Swim3", "Rings2", "Points3" },
					Effect = {
						Magnet = 0.5
					},
					Label = { "MAGNET" },
					Icon = "ring",
					Text = "Grab beach finds from 50% farther away"
				}
			},
			ById = {}
		}
	end)()
	Modules["Data.Events.SurgePresentationData"] = (function()
		return {
			GROUP = "SpookySurge",
			XP_ATTRIBUTE = "SurgeXP",
			TIER_ATTRIBUTE = "SurgeTier",
			CARRIED_ATTRIBUTE = "SurgeCarried",
			ACTIVE_ATTRIBUTE = "SurgeActive",
			ENDS_ATTRIBUTE = "SurgeEndsAt",
			LOOK_ATTRIBUTE = "CauldronLook",
			LOOK_ENDS_ATTRIBUTE = "CauldronLookEnds",
			DEFAULTS = {
				CarryCapacity = 3,
				IngredientXP = {
					Near = 10,
					Mid = 20,
					Deep = 30
				},
				TierThresholds = { 30, 80, 140, 220, 320 },
				Ghost = {
					StageSeconds = 25,
					SpeedSteps = { 0.65, 0.8, 0.95, 1.1, 1.2 }
				},
				Schedule = {
					DurationSeconds = 600
				},
				Rewards = {
					Pools = {},
					WitchChance = { 0, 0, 0, 0.0025, 0.01 },
					WitchName = "Lantern Centaur"
				},
				Cauldron = {
					Enabled = true,
					Seconds = 180,
					Cooldown = 30,
					ScaleMin = 0.75,
					ScaleMax = 1.35
				}
			},
			LOOK_COLORS = {
				Green = Color3.fromRGB(176, 240, 166),
				Purple = Color3.fromRGB(208, 174, 255)
			},
			LOOK_COLOR_ORDER = { "Green", "Purple" },
			LIMB_GROUPS = { "LeftArm", "RightArm", "LeftLeg", "RightLeg" },
			LIMB_GROUP_TEXT = {
				LeftArm = "Left Arm",
				RightArm = "Right Arm",
				LeftLeg = "Left Leg",
				RightLeg = "Right Leg"
			},
			LIMB_COUNT_MIN = 1,
			LIMB_COUNT_MAX = 2,
			LOOK_STYLES = {
				Chunky = {
					Min = 1.15,
					Max = math.huge,
					Thick = true,
					Ends = true,
					Text = "Chunky"
				},
				Noodle = {
					Min = 0,
					Max = 0.88,
					Thick = true,
					Ends = true,
					Text = "Noodle"
				},
				BigHands = {
					Min = 1.2,
					Max = math.huge,
					Thick = false,
					Ends = true,
					Text = "Big Hands"
				},
				Lopsided = {
					Min = 1.2,
					Max = math.huge,
					Thick = true,
					Ends = true,
					Lopsided = true,
					Text = "Lopsided"
				}
			},
			LOOK_STYLE_ORDER = { "Chunky", "Noodle", "BigHands", "Lopsided" },
			LIMBS = {
				LeftUpperArm = { "Left", "Thick", "LeftArm" },
				LeftLowerArm = { "Left", "Thick", "LeftArm" },
				LeftHand = { "Left", "Hand", "LeftArm" },
				RightUpperArm = { "Right", "Thick", "RightArm" },
				RightLowerArm = { "Right", "Thick", "RightArm" },
				RightHand = { "Right", "Hand", "RightArm" },
				LeftUpperLeg = { "Left", "Thick", "LeftLeg" },
				LeftLowerLeg = { "Left", "Thick", "LeftLeg" },
				LeftFoot = { "Left", "Foot", "LeftLeg" },
				RightUpperLeg = { "Right", "Thick", "RightLeg" },
				RightLowerLeg = { "Right", "Thick", "RightLeg" },
				RightFoot = { "Right", "Foot", "RightLeg" },
				["Left Arm"] = { "Left", "Thick", "LeftArm" },
				["Right Arm"] = { "Right", "Thick", "RightArm" },
				["Left Leg"] = { "Left", "Thick", "LeftLeg" },
				["Right Leg"] = { "Right", "Thick", "RightLeg" }
			}
		}
	end)()
	Modules["Data.Events.ThanksgivingData"] = (function()
		return {
			GROUP = "Thanksgiving",
			MEAL_CAP = 999,
			INGREDIENTS = { "Corn", "Potato", "Apple", "Pumpkin", "Cranberry", "Wheat" },
			GOLDEN = "GoldenCorn",
			KINDS = { "Corn", "Potato", "Apple", "Pumpkin", "Cranberry", "Wheat", "GoldenCorn" },
			DISH_ORDER = { "CornBread", "MashedPotatoes", "ApplePie", "CranberrySauce", "PumpkinPie" },
			FEAST_ITEMS = { "Stuffing", "CranberryTower", "RoastTurkey", "GravyBoat", "Cornucopia" },
			Ingredients = {
				Corn = {
					Display = "Corn",
					Color = Color3.fromRGB(247, 210, 62)
				},
				Potato = {
					Display = "Potato",
					Color = Color3.fromRGB(196, 150, 92)
				},
				Apple = {
					Display = "Apple",
					Color = Color3.fromRGB(214, 44, 44)
				},
				Pumpkin = {
					Display = "Pumpkin",
					Color = Color3.fromRGB(232, 116, 42)
				},
				Cranberry = {
					Display = "Cranberry",
					Color = Color3.fromRGB(184, 38, 58)
				},
				Wheat = {
					Display = "Wheat",
					Color = Color3.fromRGB(226, 186, 104)
				},
				GoldenCorn = {
					Display = "Golden Corn",
					Color = Color3.fromRGB(255, 196, 30)
				}
			},
			DishInfo = {
				CornBread = {
					Display = "Corn Bread",
					Color = Color3.fromRGB(242, 178, 51)
				},
				MashedPotatoes = {
					Display = "Mashed Potatoes",
					Color = Color3.fromRGB(243, 230, 196)
				},
				ApplePie = {
					Display = "Apple Pie",
					Color = Color3.fromRGB(214, 44, 44)
				},
				CranberrySauce = {
					Display = "Cranberry Sauce",
					Color = Color3.fromRGB(184, 38, 58)
				},
				PumpkinPie = {
					Display = "Pumpkin Pie",
					Color = Color3.fromRGB(232, 116, 42)
				}
			},
			FeastItemInfo = {
				RoastTurkey = {
					Display = "Roast Turkey",
					Color = Color3.fromRGB(196, 120, 52)
				},
				GravyBoat = {
					Display = "Gravy Boat",
					Color = Color3.fromRGB(138, 90, 50)
				},
				Stuffing = {
					Display = "Stuffing",
					Color = Color3.fromRGB(226, 186, 104)
				},
				Cornucopia = {
					Display = "Cornucopia",
					Color = Color3.fromRGB(242, 178, 51)
				},
				CranberryTower = {
					Display = "Cranberry Tower",
					Color = Color3.fromRGB(184, 38, 58)
				}
			},
			BUFF_NAMES = {
				kick_power = "Kick Power",
				kick_speed = "Kick Speed",
				Cash = "Cash",
				brainrot_luck = "Brainrot Luck",
				mutation = "Mutation Luck",
				block_multi = "Lucky Blocks",
				run_speed = "Run Speed",
				weight_speed = "Lift Speed",
				weight_power = "Lift Power",
				Luck = "Luck",
				Harvest = "Harvest"
			},
			HARVEST_BUFF = "Harvest",
			Remotes = {
				Spill = "tgSpill",
				Pick = "tgPick",
				Harvest = "tgHarvest",
				Feast = "tgFeast",
				State = "tgFeastState",
				Buffs = "tgBuffs"
			},
			Attributes = {
				Tower = "HarvestTower",
				FeastOwner = "FeastOwner",
				FeastCook = "FeastCook",
				Test = "ThanksgivingTest",
				SaveInStudio = "ThanksgivingSaveInStudio",
				FeastEvery = "ThanksgivingFeastEvery",
				FeastOn = "TGFeastOn",
				FeastOpenAt = "TGFeastOpenAt",
				FeastCloseAt = "TGFeastCloseAt",
				FeastId = "TGFeastId",
				FeastEaters = "TGFeastEaters"
			},
			Lane = {
				Start = 120,
				LandMargin = 20,
				MinSpan = 30,
				Side = 28,
				PickRadius = 14,
				HeadStart = 4
			},
			HubOven = {
				Hub = "ThanksgivingHub",
				Model = "TG_HubOven",
				Spot = "HubOvenSpot",
				Width = 10,
				Depth = 6
			},
			Oven = {
				Center = Vector3.new(-15.5, -9.5, 11.5),
				Depth = 5.9,
				Width = 9.4,
				Front = Vector3.new(0, 0, -1),
				Reach = 22
			}
		}
	end)()
	Modules["Data.Events.WinterAAData"] = (function()
		return {
			NAME = "The Winter Admin Abuse",
			SEQUENCE = "WinterAA",
			FILM_SEQUENCE = "WinterAAFilm",
			FILM_KEY = "WinterAAFilmKey",
			EPISODE = "WinterAA",
			PHASE = "WinterAAPhase",
			SCALE_ATTRIBUTE = "WinterAAScale",
			TEST_SCALE = "WinterAATestScale",
			TALK_UNTIL = "WinterAATalkUntil",
			ENVIRONMENT_ONLY = {
				Attribute = "EnvironmentOnly",
				Names = { "Winter Disco", "Disco", "Frozen" }
			},
			REASON = "WinterAA",
			LUCK_ENTRY = "WinterAA",
			BUFF_SOURCE = "WinterAA",
			THEME = "Christmas",
			BLOCK = 600,
			GATHER = 2,
			FILMS = {
				Avalanche = {
					Name = "WinterAAAvalanche",
					Length = 44,
					WeatherAt = 27,
					Title = "AVALANCHE!",
					Sub = "SKI TOGETHER!"
				},
				Party = {
					Name = "WinterAAParty",
					Length = 24,
					ThawAt = 12,
					Title = "WINTER PARTY!",
					Sub = "ADMIN ABUSE!"
				}
			},
			JOIN_MIN = 5,
			BUSY_SEQUENCES = { "WitchBoss", "TurkeyBoss", "GreatFeast", "TsunamiKing", "HalloweenNight", "IceBoss", "TimeMachine", "KingsRevenge", "KingsRevengeAA" },
			BUSY_ATTRIBUTES = { "WitchBossPhase", "TurkeyBossPhase", "TsunamiKingPhase", "GreatFeastPhase", "KingsRevengePhase" },
			OTHER_IN = { "WitchBossIn", "TurkeyBossIn", "TsunamiKingIn" },
			SLOPE_SPOTS = {
				Rows = { 694, 700, 706 },
				From = 181,
				To = 281,
				Step = 8,
				Y = 3.5,
				Face = Vector3.new(-1, 0, 0)
			},
			AVALANCHE = {
				Length = 600,
				Weather = "Avalanche",
				LUCK = {
					{
						At = 0,
						Luck = 8
					},
					{
						At = 300,
						Luck = 10
					}
				},
				BUFFS = {
					{
						At = 0,
						Values = {
							cash = 2,
							block_multi = 2,
							kick_power = 1.5,
							kick_speed = 1.5,
							run_speed = 1.25,
							weight_power = 2,
							weight_speed = 2
						}
					},
					{
						At = 300,
						Values = {
							cash = 3,
							block_multi = 2.5,
							kick_power = 1.75,
							kick_speed = 2,
							run_speed = 1.25,
							weight_power = 3,
							weight_speed = 2.5
						}
					}
				}
			},
			PARTY = {
				Length = 2400,
				Weathers = { "Winter Disco", "Frozen" },
				LUCK = {
					{
						At = 0,
						Luck = 15
					},
					{
						At = 480,
						Luck = 20
					},
					{
						At = 960,
						Luck = 25
					},
					{
						At = 1440,
						Luck = 30
					}
				},
				BUFFS = {
					{
						At = 0,
						Values = {
							cash = 3,
							block_multi = 2.5,
							kick_power = 1.75,
							kick_speed = 2,
							run_speed = 2,
							weight_power = 3,
							weight_speed = 2.5
						}
					},
					{
						At = 480,
						Values = {
							cash = 4,
							block_multi = 3,
							kick_power = 2,
							kick_speed = 2.5,
							run_speed = 2.5,
							weight_power = 4,
							weight_speed = 3
						}
					},
					{
						At = 960,
						Values = {
							cash = 5,
							block_multi = 3.5,
							kick_power = 2.25,
							kick_speed = 2.5,
							run_speed = 2.5,
							weight_power = 5,
							weight_speed = 3.5
						}
					},
					{
						At = 1440,
						Values = {
							cash = 6,
							block_multi = 4,
							kick_power = 2.5,
							kick_speed = 3,
							run_speed = 3,
							weight_power = 6,
							weight_speed = 4
						}
					}
				}
			},
			BUFF_ORDER = { "cash", "block_multi", "kick_power", "kick_speed", "run_speed", "weight_power", "weight_speed" },
			BUFF_LABELS = {
				cash = "Cash",
				block_multi = "Lucky Blocks",
				kick_power = "Kick Power",
				kick_speed = "Kick Speed",
				run_speed = "Run Speed",
				weight_power = "Lift Power",
				weight_speed = "Lift Speed"
			},
			BUFF_HEADLINE = 3,
			EVENTS = {
				{
					Name = "LuckMachine",
					At = 0,
					Ends = 300
				},
				{
					Name = "LuckCircles",
					At = 0,
					Ends = 480
				},
				{
					Name = "James's Gym",
					At = 120,
					Ends = 600
				},
				{
					Name = "MultiplierReactor",
					At = 300,
					Ends = 600
				},
				{
					Name = "LiftMachine",
					At = 600,
					Ends = 900
				},
				{
					Name = "Wandering Trader",
					At = 600,
					Ends = 960
				},
				{
					Name = "LightningEvent",
					At = 900,
					Ends = 1200
				},
				{
					Name = "Super Gym",
					At = 960,
					Ends = 1440
				},
				{
					Name = "Pinata",
					At = 960,
					Ends = 1440
				},
				{
					Name = "MutationPortal",
					At = 1200,
					Ends = 1500
				},
				{
					Name = "LuckMachine",
					At = 1500,
					Ends = 1800
				},
				{
					Name = "LuckCircles",
					At = 1500,
					Ends = 1980
				}
			},
			ROTATION = {
				Every = 120,
				Length = 480,
				Names = { "Volcano", "Candy", "Wet", "Bacon", "Jungle", "Heavenly", "Phantom", "Carnival", "Enchanted", "Alien", "Void", "Virus", "Zombie Apocalypse" }
			},
			FINALE = {
				Length = 300,
				Events = {
					"LuckMachine",
					"LiftMachine",
					"MultiplierReactor",
					"LightningEvent",
					"LuckCircles",
					"Pinata",
					"Wandering Trader",
					"MutationPortal",
					"MightyChest"
				}
			},
			PARTY_TIMER = "WINTER PARTY IN: %s",
			ADMINS = {
				Names = { "Miki", "James", "Shon" },
				Case = {
					Miki = "Upper",
					Shon = "Title",
					James = "Lower"
				},
				Gap = 8,
				Quiet = 70,
				Shown = 7.5,
				Chat = "<font color=\"#FF5A5A\">[ADMIN]</font> <font color=\"#FFD54A\">%s:</font> %s"
			},
			TALK = {
				Slope = { "Miki", "SKI TOGETHER!! x%d LUCK AND EVERY BUFF ON FOR THE WHOLE AVALANCHE!!" },
				SlopeBuffs = { "Shon", "%s! Kick up the slope and ski your brainrots home!" },
				SlopeStep = { "James", "luck's at x%d now, buffs went up too: %s" },
				PartySoon = { "Miki", "ONE MINUTE OF AVALANCHE LEFT!! THE WINTER PARTY IS NEXT!!" },
				Party = { "Miki", "WINTER PARTY TIME!! THE YETI IS ON THE DECKS!! x%d LUCK TILL THE END!!" },
				PartyBuffs = { "Shon", "%s, and they all get better every 8 minutes!" },
				PartyEvents = { "James", "christmas events all party long, and the finale has every one of them at once" },
				Step = { "James", "luck's at x%d now, buffs went up too: %s" },
				Rotation = {
					false,
					{
						Miki = "%s WEATHER IS ON!! NEW MUTATIONS, KEEP KICKING!!",
						Shon = "%s weather is on! New mutations, keep kicking!",
						James = "%s weather's on now, new mutations to grab"
					}
				},
				Finale = { "Miki", "GRAND FINALE!! EVERY CHRISTMAS EVENT AT ONCE FOR THE LAST %d MINUTES!!" },
				LastMinute = { "James", "one minute left guys, make those last kicks count" },
				Over = { "Miki", "THAT'S THE WINTER ADMIN ABUSE!! GG EVERYONE, MERRY CHRISTMAS!!" }
			},
			EVENT_TALK = {
				LuckMachine = { "James", "%s is on! squat to get more luck" },
				LuckCircles = { "Shon", "%s on! Kick through them for more luck!" },
				MultiplierReactor = { "Miki", "THE %s IS UP!! KICK THROUGH IT FOR MORE LUCKY BLOCKS!!" },
				LiftMachine = { "James", "%s is here, squat in it for more lift speed" },
				["Wandering Trader"] = { "Shon", "The %s is here! Check his shop before he leaves!" },
				LightningEvent = { "Miki", "%s INCOMING!! x2 KICK SPEED AND RUN SPEED!!" },
				Pinata = { "Shon", "%s time! Everyone go hit it!" },
				MutationPortal = { "James", "the %s is open, walk through it to reroll your mutation" },
				MightyChest = { "Miki", "THE %s IS HERE!! FIND THE KEY IN YOUR KICKS AND OPEN IT!!" },
				["James's Gym"] = { "James", "my gym's open, come train on the machines. the longer you train the stronger you get" },
				["Super Gym"] = { "Shon", "Super Gym is on! Jump in the circles for huge boosts!" }
			},
			EVENT_NAMES = {
				LuckyCocoa = "LUCKY COCOA",
				GingerbreadGym = "GINGERBREAD GYM",
				NutcrackerGate = "NUTCRACKER GATE",
				SnowStorm = "SNOW STORM",
				WreathRings = "WREATH RINGS",
				ReindeerPinata = "REINDEER PINATA",
				ElfTrader = "ELF TRADER",
				CandyCanePortal = "CANDY CANE PORTAL",
				MightyPresent = "MIGHTY PRESENT",
				LuckMachine = "LUCK MACHINE",
				LiftMachine = "LIFT MACHINE",
				MultiplierReactor = "MULTIPLIER REACTOR",
				LightningEvent = "LIGHTNING STORM",
				LuckCircles = "LUCK CIRCLES",
				Pinata = "PINATA",
				["Wandering Trader"] = "WANDERING TRADER",
				MutationPortal = "MUTATION PORTAL",
				MightyChest = "MIGHTY CHEST",
				["James's Gym"] = "JAMES'S GYM",
				["Super Gym"] = "SUPER GYM"
			},
			AVALANCHE_CHATTER = {
				{ "Shon", "Kick hard! The higher up the slope, the longer the ski run home!" },
				{ "James", "watch the avalanche behind you, it's fast" },
				{ "Miki", "SKI TOGETHER!! WHO'S GOT THE LONGEST RUN!!" },
				{ "James", "grab the snowflakes on the way down and don't crash" },
				{ "Shon", "Tuck to go faster, brake to carve!" },
				{ "Miki", "THE WINTER PARTY STARTS RIGHT AFTER THE AVALANCHE!!" }
			},
			CHATTER = {
				{
					While = "Climbing",
					[1] = "Miki",
					[2] = "KEEP KICKING!! THE LUCK GOES UP EVERY 8 MINUTES!!"
				},
				{ "Shon", "Who got a Frozen mutation? Show me!" },
				{
					While = "Climbing",
					[1] = "James",
					[2] = "don't leave yet, the buffs keep getting better"
				},
				{ "Miki", "INVITE YOUR FRIENDS, THE FRIENDS BOOST STACKS!!" },
				{ "James", "the yeti's on the decks, turn your music up" },
				{ "Shon", "Feed your snowflakes to the Yeti Machine!" },
				{ "James", "what's the best brainrot you got so far?" },
				{
					While = "BeforeFinale",
					[1] = "Miki",
					[2] = "GRAND FINALE AT THE END: EVERY CHRISTMAS EVENT AT ONCE!!"
				},
				{ "Shon", "Frozen is on the whole time, farm those mutations!" },
				{ "James", "that avalanche was crazy honestly" },
				{ "Miki", "MERRY CHRISTMAS EVERYONE!!" },
				{
					While = "Climbing",
					[1] = "Shon",
					[2] = "Stay till the end, it only gets better!"
				},
				{
					While = "Top",
					[1] = "Miki",
					[2] = "MAX LUCK IS ON!! THIS IS THE BEST TIME TO KICK!!"
				}
			}
		}
	end)()
	Modules["Data.Events.WishboneData"] = (function()
		return {
			SOURCE = "Wishbone",
			REMOTE = "tgWish",
			TOOL_NAME = "Wishbone",
			TOOL_TAG = "WishboneTool",
			TOOL_ATTRIBUTE = "Wishbone",
			COUNT_ATTRIBUTE = "Count",
			MODEL_NAME = "WishboneModel",
			TOOL_SCALE = 0.85,
			Odds = {
				Tacchino = 0.6,
				Player = 0.6
			},
			Cards = {
				Tacchino = {
					Show = 3,
					Pick = 1
				},
				Player = {
					Show = 5,
					Pick = 2
				}
			},
			TACCHINO_REACH = 60,
			PLAYER_REACH = 150,
			LOBBY_REACH = 260,
			OFFER_SECONDS = 15,
			TACCHINO_SECONDS = 16,
			PLAYERS_SECONDS = 5.2,
			PULL_LEAD = 0.35,
			PAIR_AHEAD = 6.6,
			PAIR_SIDE = 3,
			MEET_CLOSE = 1.5,
			MEET_SPARE = 2,
			APPEAR_SECONDS = 1.4,
			APPEAR_HEIGHT = 1.1,
			CUT_FOLDER = "WishboneCut",
			ARM_END = Vector3.new(-1.75, 0, 0),
			ARM_TOP = Vector3.new(-0.4, 1.3, 0),
			BREAK_AT = 0.35,
			BREAK_TOOTH = 0.14,
			BREAK_TOOTH_AT = 0.09,
			BREAK_COLOR = Color3.fromRGB(255, 236, 190),
			CardPool = {
				{
					Weight = 15,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 14,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Cash Potion",
						Value = 1
					}
				},
				{
					Weight = 13,
					Reward = {
						Type = "CashTime",
						Value = 7200
					}
				},
				{
					Weight = 13,
					Reward = {
						Type = "KickTokens",
						Value = 150
					}
				},
				{
					Weight = 13,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Block Potion",
						Value = 1
					}
				},
				{
					Weight = 11,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Lift Potion",
						Value = 1
					}
				},
				{
					Weight = 7,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Feast Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 5,
					Reward = {
						Type = "CashTime",
						Value = 21600
					}
				},
				{
					Weight = 5.34,
					Reward = {
						Type = "Potion",
						Name = "Turkey Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 1,
					Reward = {
						Type = "Potion",
						Name = "Golden Wishbone Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 1,
					Reward = {
						Type = "Potion",
						Name = "Golden Wishbone Block Potion",
						Value = 1
					}
				},
				{
					Weight = 1,
					Reward = {
						Type = "CashTime",
						Value = 86400
					}
				},
				{
					Weight = 0.33,
					Reward = {
						Type = "FeastBox",
						Value = 1
					}
				},
				{
					Weight = 0.33,
					Reward = {
						Type = "Speed",
						Value = 1
					}
				}
			},
			GiftPool = {
				{
					Weight = 15,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 14,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Cash Potion",
						Value = 1
					}
				},
				{
					Weight = 13,
					Reward = {
						Type = "CashTime",
						Value = 7200
					}
				},
				{
					Weight = 13,
					Reward = {
						Type = "KickTokens",
						Value = 150
					}
				},
				{
					Weight = 13,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Block Potion",
						Value = 1
					}
				},
				{
					Weight = 11,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Lift Potion",
						Value = 1
					}
				},
				{
					Weight = 7,
					Reward = {
						Type = "Potion",
						Name = "Wishbone Feast Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 5,
					Reward = {
						Type = "CashTime",
						Value = 21600
					}
				},
				{
					Weight = 5.34,
					Reward = {
						Type = "Potion",
						Name = "Turkey Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 1,
					Reward = {
						Type = "Potion",
						Name = "Golden Wishbone Luck Potion",
						Value = 1
					}
				},
				{
					Weight = 1,
					Reward = {
						Type = "Potion",
						Name = "Golden Wishbone Block Potion",
						Value = 1
					}
				},
				{
					Weight = 1,
					Reward = {
						Type = "CashTime",
						Value = 86400
					}
				},
				{
					Weight = 0.33,
					Reward = {
						Type = "FeastBox",
						Value = 1
					}
				},
				{
					Weight = 0.33,
					Reward = {
						Type = "Speed",
						Value = 1
					}
				}
			},
			HALF = 1.75
		}
	end)()
	Modules["Data.Events.WishboneQuestData"] = (function()
		return {
			MEALS_PER_WISHBONE = 7,
			MAX_WISHBONES = 50,
			SUBMIT = "QuestSubmit",
			OLD_ATTRIBUTE = "TGWishQuest"
		}
	end)()
	Modules["Data.Events.WitchBossData"] = (function()
		return {
			REMOTE = "witchBoss",
			SWING_REMOTE = "witchBossSwing",
			KICK_REMOTE = "witchBossKick",
			READY_REMOTE = "witchBossReady",
			PHASE = "WitchBossPhase",
			HP = "WitchBossHP",
			MAX_HP = "WitchBossMaxHP",
			BAR = "WitchBossBar",
			SHIELD = "WitchBossShield",
			MAX_SHIELD = "WitchBossMaxShield",
			END_TIME = "WitchBossEnd",
			FLOODED = "WitchBossFlooded",
			IN = "WitchBossIn",
			HEALTH = "WitchBossHealth",
			DOWN = "WitchBossDown",
			ARENA_NAME = "WitchBossArena",
			ARENA = {
				Center = Vector3.new(0, 2000, 0),
				Inner = 95,
				Floor = 125,
				Potion = -6,
				Flooded = 2,
				Sink = 10,
				Fence = 40
			},
			TIMES = {
				Gather = 3,
				Film = 62,
				Arena = 10,
				Entrance = 3,
				Fight = 300,
				Stun = 12,
				Fallen = 7,
				Ending = 7,
				Victory = 27,
				Spare = 10
			},
			STAGE_SECONDS = {
				Ground = 75,
				Shield = 50,
				Ground2 = 50,
				Comeback = 75
			},
			BARS = {
				{
					Name = "THE WITCH",
					Hits = 240
				},
				{
					Name = "WITCH QUEEN",
					Hits = 125
				}
			},
			CROWD = 0.5,
			REWARD = "Spooky Cursed Luck Potion",
			SHIELD_AT = 0.5,
			FLOOD_AT = 0.5,
			SHIELD_SHARE = 0.6,
			SWING = {
				Damage = 10,
				PerRank = 3,
				Cooldown = 0.55,
				Reach = 34,
				Stunned = 2
			},
			BLOCK = {
				First = 3,
				Every = 8,
				Fastest = 0.4,
				Slowest = 3,
				Most = 24,
				Most1 = 6,
				Life = 30,
				Fall = 1,
				Flight = 0.9,
				Reach = 14,
				Cooldown = 0.7,
				Min = 30,
				Max = 118,
				Size = 6,
				Kinds = {
					{
						Name = "Common",
						Multi = 8,
						Chance = 40
					},
					{
						Name = "Rare",
						Multi = 10,
						Chance = 28
					},
					{
						Name = "Epic",
						Multi = 13,
						Chance = 16
					},
					{
						Name = "Legendary",
						Multi = 18,
						Chance = 9
					},
					{
						Name = "Mythic",
						Multi = 25,
						Chance = 5
					},
					{
						Name = "Spooky",
						Multi = 40,
						Chance = 2
					}
				}
			},
			PLAYER = {
				Health = 100,
				RegenEvery = 4,
				Safe = 1.2,
				Down = 6,
				WalkSpeed = 30,
				JumpClear = 4.5
			},
			STAGES = {
				Ground = {
					Every = 7,
					Attacks = { "Slam", "Hex", "Wave" }
				},
				Shield = {
					Every = 6,
					Attacks = { "Rain" }
				},
				Ground2 = {
					Every = 5.5,
					Attacks = { "Slam", "Hex", "Wave", "Spin" }
				},
				Comeback = {
					Every = 4.5,
					Attacks = { "Slam", "Hex", "Wave", "Spin", "Rain" }
				}
			},
			ATTACKS = {
				Slam = {
					Telegraph = 1.6,
					Damage = 30,
					Length = 95,
					Width = 22,
					Clip = "Slam"
				},
				Hex = {
					Telegraph = 1.4,
					Damage = 25,
					Radius = 12,
					Most = 8,
					Clip = "Cast"
				},
				Rain = {
					Telegraph = 1.5,
					Damage = 20,
					Radius = 10,
					Count = 14
				},
				Wave = {
					Telegraph = 1.6,
					Damage = 20,
					Speed = 45,
					Thick = 4,
					Clip = "Slam"
				},
				Spin = {
					Telegraph = 1.5,
					Damage = 35,
					Inner = 14,
					Outer = 62,
					Clip = "Spin"
				}
			},
			FLOOD = {
				Damage = 8,
				Every = 1
			},
			FLY = {
				Radius = 55,
				Height = 55,
				Speed = 0.35,
				Bob = 3
			},
			BODY = {
				Ground = 22,
				Radius = 16
			},
			HITTABLE = {
				Ground = true,
				Stunned = true,
				Ground2 = true,
				Comeback = true
			}
		}
	end)()
	Modules["Data.Events.WitchCauldronData"] = (function()
		return {
			Enabled = false,
			Range = 12,
			MaxBrainrots = 3,
			Cooldown = 180,
			Walk = 0.6,
			Timings = {
				Laugh = 1.9,
				Throw = 1.5,
				Finale = 3.4,
				Reveal = 2.6
			},
			RarityPower = {
				Common = 1,
				Rare = 2,
				Epic = 3,
				Legendary = 5,
				Mythic = 8,
				Godly = 12,
				Secret = 18,
				Rainbow = 27,
				Divine = 27,
				Hacked = 40,
				OG = 60,
				Celestial = 90,
				Eternal = 135,
				["Eternal+"] = 200,
				Abyssal = 300,
				["Abyssal+"] = 450,
				Cosmic = 675,
				Omega = 1000
			},
			Grades = {
				{
					Name = "Basic",
					Display = "BASIC"
				},
				{
					Name = "Super",
					Display = "SUPER"
				},
				{
					Name = "Mega",
					Display = "MEGA"
				},
				{
					Name = "Cursed",
					Display = "CURSED"
				}
			},
			Bands = {
				{
					Name = "WEAK",
					Power = 0,
					Odds = { 80, 18, 2, 0 }
				},
				{
					Name = "BUBBLING",
					Power = 10,
					Odds = { 50, 40, 9, 1 }
				},
				{
					Name = "STRONG",
					Power = 40,
					Odds = { 20, 50, 26, 4 }
				},
				{
					Name = "POTENT",
					Power = 150,
					Odds = { 5, 40, 45, 10 }
				},
				{
					Name = "WICKED",
					Power = 500,
					Odds = { 0, 25, 55, 20 }
				},
				{
					Name = "CURSED",
					Power = 1500,
					Odds = { 0, 10, 55, 35 }
				}
			},
			Types = {
				{
					Name = "Luck",
					Weight = 25
				},
				{
					Name = "Weight",
					Weight = 30
				},
				{
					Name = "Farm",
					Weight = 27
				},
				{
					Name = "Block",
					Weight = 18
				}
			},
			Potions = {
				Luck = {
					Basic = "Luck Potion",
					Super = "Super Luck Potion",
					Mega = "Mega Luck Potion",
					Cursed = "Cursed Luck Potion"
				},
				Weight = {
					Basic = "Weight Potion",
					Super = "Super Weight Potion",
					Mega = "Mega Weight Potion",
					Cursed = "Cursed Weight Potion"
				},
				Farm = {
					Basic = "Farm Potion",
					Super = "Super Farm Potion",
					Mega = "Mega Farm Potion",
					Cursed = "Cursed Farm Potion"
				},
				Block = {
					Basic = "Block Potion",
					Super = "Super Block Potion",
					Mega = "Mega Block Potion",
					Cursed = "Cursed Block Potion"
				}
			},
			Products = {
				{
					Key = "Witch",
					Order = 1,
					Display = "WITCH BREW",
					Product = "Cauldron Witch Brew",
					Band = "POTENT"
				},
				{
					Key = "Wicked",
					Order = 2,
					Display = "WICKED BREW",
					Product = "Cauldron Wicked Brew",
					Band = "WICKED"
				},
				{
					Key = "Cursed",
					Order = 3,
					Display = "CURSED BREW",
					Product = "Cauldron Cursed Brew",
					Odds = { 0, 0, 0, 100 }
				}
			}
		}
	end)()
	Modules["Data.Events.XMasServerLuckData"] = (function()
		return {
			DURATION = 900,
			TIERS = {
				{
					Luck = 3,
					Robux = 199,
					Id = 3747191805,
					Template = "Tier1_Red"
				},
				{
					Luck = 7,
					Robux = 999,
					Id = 3747191843,
					Template = "Tier2_Blue"
				},
				{
					Luck = 15,
					Robux = 3899,
					Id = 3747191845,
					Template = "Tier3_Purple"
				},
				{
					Luck = 25,
					Robux = 6599,
					Id = 3747191851,
					Template = "Tier4_Gold"
				}
			}
		}
	end)()
	Modules["Data.ExclusiveStands"] = (function()
		return {
			PLACEHOLDER_IDS = false,
			Stands = {
				["Product 1"] = {
					Brainrot = "Jinglebell Mammutoni",
					ProductId = 3747202426,
					Stock = 2000
				},
				["Product 2"] = {
					Brainrot = "Frostbite Reindeer",
					ProductId = 3747202515,
					Stock = 1500
				},
				["Product 3"] = {
					Brainrot = "Jack Frostini",
					ProductId = 3747202517,
					Stock = 500
				}
			}
		}
	end)()
	Modules["Data.ForcedMutationLength"] = (function()
		return {
			Alien = 2.9,
			Bacon = 1.85,
			Wet = 2.25,
			Enchanted = 2.25,
			Phantom = 2.25,
			Void = 1.5,
			Virus = 1.5,
			Heavenly = 2.5,
			Volcanic = 1.5,
			Carnival = 3,
			["Block Cup"] = 1.5,
			Undead = 2.5,
			Jungle = 4,
			Frozen = 2,
			Candy = 4.5,
			Fall = 2,
			Spooky = 3,
			Roasted = 2,
			Harvest = 2,
			Aurora = 2
		}
	end)()
	Modules["Data.FuseAnimData"] = (function()
		return {
			FLY_UP = 0.8,
			DROP = 0.6,
			SHAKE = 1,
			OPEN = 2.5,
			SHOW = 1,
			FLY_TO_PLAYER = 0.8,
			BLOCK_START_SCALE = 0.1,
			BLOCK_MAGNITUDE = 3
		}
	end)()
	Modules["Data.FuseOutcomeData"] = (function()
		return {
			Multipliers = { 0.4, 0.55, 0.8 },
			Chances = { 60, 35, 5 }
		}
	end)()
	Modules["Data.Gamepasses"] = (function()
		return {
			Gamepasses = {
				x2Cash = 1789502862,
				x2KickPower = 1791583425,
				VIP = 1791261625,
				x2BrainrotLuck = 1789587101,
				x2MutationLuck = 1789958935,
				AutoKick = 1942045386
			},
			GamepassGifts = {
				[1789502862] = 3579749482,
				[1791583425] = 3579808381,
				[1791261625] = 3579807505,
				[1789587101] = 3579808667,
				[1789958935] = 3579809039
			},
			GamepassToName = {
				[1789502862] = "x2 Coins",
				[1791583425] = "x2 Kick Power",
				[1791261625] = "VIP",
				[1789587101] = "x2 Brainrot Luck",
				[1789958935] = "x2 Mutation Luck"
			}
		}
	end)()
	Modules["Data.KickStylesData"] = (function()
		return {
			Data = {},
			Shop = {}
		}
	end)()
	Modules["Data.KickStylesData.Acrobatic"] = (function()
		return {
			Multiplier = 1.6,
			ShopData = {
				Cost = 12500,
				ProductId = 3610310328
			},
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 1.8
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.73
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Ballerina"] = (function()
		return {
			Multiplier = 1.3,
			ShopData = {
				Cost = 1250,
				ProductId = 3610310230
			},
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 3.23
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 3.1
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Chest"] = (function()
		return {
			Multiplier = 1.5,
			Exclusive = true,
			Info = "Exclusive to the Block Cup Event",
			Entries = {
				Default = {
					Offset = CFrame.new(0.758, -0.095, -4.224),
					Length = 2.6
				},
				Perfect = {
					Offset = CFrame.new(0.758, -0.095, -4.224),
					Length = 2.48
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Christmas"] = (function()
		return {
			Exclusive = true,
			Multiplier = 1,
			PowerMultiplier = 1.35,
			Info = "Exclusive to the Christmas Pass",
			Image = "rbxassetid://100811880538988",
			Entries = {
				Default = {
					Offset = CFrame.new(0, -1.62, -2.2),
					Length = 2.15
				},
				Perfect = {
					Offset = CFrame.new(0, 0.92, -2.8),
					Length = 3.05
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Default"] = (function()
		return {
			Multiplier = 1,
			Entries = {
				Default = {
					Length = 3.6
				},
				Perfect = {
					Offset = CFrame.new(0, 3.3, -0.5),
					Length = 2.51
				},
				Cosmic = {
					Offset = CFrame.new(3.505, -1.218, -2.506),
					Length = 3.05
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Flip"] = (function()
		return {
			Multiplier = 1.5,
			Exclusive = true,
			Info = "Exclusive to the Block Cup Battle Pass",
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 1.66
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.77
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Karate"] = (function()
		return {
			Multiplier = 1.7,
			ShopData = {
				Cost = 17500,
				ProductId = 3610310348
			},
			Entries = {
				Default = {
					Offset = CFrame.new(0.726, 1.264, 3.095),
					Length = 2.02
				},
				Perfect = {
					Offset = CFrame.new(0.581, 2.254, 4.286),
					Length = 3.08
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Lava"] = (function()
		return {
			Exclusive = true,
			Multiplier = 1.25,
			Info = "Exclusive to the Volcano Event",
			Entries = {
				Default = {
					Length = 3.17
				},
				Cosmic = {
					Length = 3.17
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Meteor"] = (function()
		return {
			Exclusive = true,
			Multiplier = 1,
			PowerMultiplier = 1.25,
			Info = "Exclusive to the MeteorShop",
			Entries = {
				Default = {
					Offset = CFrame.new(-0.895, 3.012, -0.928),
					Length = 2.17
				},
				Perfect = {
					Offset = CFrame.new(-1.678, 4.815, -3.23),
					Length = 2.97
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Mule"] = (function()
		return {
			Multiplier = 1.2,
			ShopData = {
				Cost = 500,
				ProductId = 3610310192
			},
			Entries = {
				Default = {
					Offset = CFrame.new(-0.27, 1.358, -0.978),
					Length = 2.01
				},
				Perfect = {
					Offset = CFrame.new(-0.276, 1.694, -1.383),
					Length = 2.11
				},
				Cosmic = {
					Offset = CFrame.new(0, 3.3, -0.5),
					Length = 2.11
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Pumpkin"] = (function()
		return {
			Exclusive = true,
			Multiplier = 1,
			PowerMultiplier = 1.35,
			Info = "Exclusive to the Fall Goal Board",
			Entries = {
				Default = {
					Offset = CFrame.new(-3.716, 0.054, -0.237),
					Length = 3
				},
				Perfect = {
					Offset = CFrame.new(-3.716, 0.054, -0.237),
					Length = 3.07
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Rainbow"] = (function()
		return {
			Multiplier = 1.65,
			Exclusive = true,
			Info = "Exclusive to the Block Cup Event",
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 3.85
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.48
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Retro"] = (function()
		return {
			Multiplier = 1.5,
			ShopData = {
				Cost = 7500,
				ProductId = 3610310306
			},
			Entries = {
				Default = {
					Offset = CFrame.new(0.122, -0.62, -5.398),
					Length = 3.008
				},
				Perfect = {
					Offset = CFrame.new(0.129, 3.925, -2.97),
					Length = 3.003
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Spartan"] = (function()
		return {
			Multiplier = 1.4,
			ShopData = {
				Cost = 3000,
				ProductId = 3610310282
			},
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.6
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.53
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Stomp"] = (function()
		return {
			Multiplier = 1.1,
			ShopData = {
				Cost = 125,
				ProductId = 3610310172
			},
			Entries = {
				Default = {
					Offset = CFrame.new(0.625, 0.655, -4.795),
					Length = 2.24
				},
				Perfect = {
					Offset = CFrame.new(0.625, 0.655, -4.795),
					Length = 2.3
				},
				Cosmic = {
					Offset = CFrame.new(0, 3.3, -0.5),
					Length = 2.3
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Sugar"] = (function()
		return {
			Multiplier = 1,
			PowerMultiplier = 1.3,
			ShopData = {
				Cost = 20000,
				ProductId = 3713648301
			},
			Entries = {
				Default = {
					Offset = CFrame.new(-0.895, 3.012, -0.928),
					Length = 3
				},
				Perfect = {
					Offset = CFrame.new(-1.678, 4.815, -3.23),
					Length = 3.18
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Super"] = (function()
		return {
			Multiplier = 1.65,
			Exclusive = true,
			Info = "Exclusive to the Block Cup Premium Battle Pass",
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.1
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 2.37
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Tornado"] = (function()
		return {
			Exclusive = true,
			Multiplier = 1.7,
			Info = "Exclusive to the Block Cup Premium Battle Pass",
			Entries = {
				Default = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 3.15
				},
				Perfect = {
					Offset = CFrame.new(0.3, 7.291, -2.683),
					Length = 4.45
				}
			}
		}
	end)()
	Modules["Data.KickStylesData.Turkey"] = (function()
		return {
			Exclusive = true,
			Multiplier = 1,
			PowerMultiplier = 1.35,
			Info = "Exclusive to the Harvest Pass",
			Image = "rbxassetid://125771352491618",
			Entries = {
				Default = {
					Offset = CFrame.new(0, -2, -2.65),
					Length = 2.4
				},
				Perfect = {
					Offset = CFrame.new(0, 0.55, -2.4),
					Length = 3.05
				}
			}
		}
	end)()
	Modules["Data.LeaderboardData"] = (function()
		return {
			MAX_PLACEMENTS = 30,
			DataStores = { "Cash", "Score", "Trades", "Tokens", "KickMastery" },
			Settings = {
				Cash = {
					Title = "Most Cash",
					Icon = "rbxassetid://106254793390209",
					ValueColor = Color3.fromRGB(117, 255, 12)
				},
				Score = {
					Title = "Most Score",
					Icon = "rbxassetid://106254793390209",
					ValueColor = Color3.fromRGB(255, 255, 255)
				},
				Trades = {
					Title = "Most Trades",
					Icon = "rbxassetid://73261936516413",
					ValueColor = Color3.fromRGB(255, 255, 255)
				},
				Tokens = {
					Title = "Most Tokens",
					Icon = "rbxassetid://138193356502579",
					ValueColor = Color3.fromRGB(44, 255, 237)
				},
				KickMastery = {
					Title = "Current Kick Mastery",
					Icon = "rbxassetid://109332270777080",
					ValueColor = Color3.fromRGB(255, 255, 255)
				}
			},
			LoadGUI = {},
			ValueConvertions = {

			}
		}
	end)()
	Modules["Data.LiveOps"] = (function()
		return {
			TESTER_ATTRIBUTE = "TesterLiveOps"
		}
	end)()
	Modules["Data.LiveOps.Defaults.AdminAbuse"] = (function()
		return {
			Enabled = false,
			MaxLuck = math.huge,
			MaxMultipliers = {
				block_multi = 2,
				kick_power = 1.5,
				run_speed = 2,
				kick_speed = 2,
				weight_power = 2,
				weight_speed = 2,
				cash = 5
			},
			MaxGrantsPerPlayer = {
				Cosmic = 1,
				Omega = 1
			},
			Admin = {
				Chance = 0.01,
				MaxPerPlayer = 1,
				IndexVisible = true
			},
			Episode = {
				Enabled = true,
				Acts = {
					Brew = true,
					Graveyard = true,
					WitchFight = true,
					Party = true
				},
				Boosts = {
					run_speed = 1.25,
					kick_speed = 1.25
				},
				TimeScale = 1,
				WitchDistance = 100,
				WitchHeight = 35
			},
			LoggedCommands = { "GlobalBrainrot", "GlobalPack", "GlobalPotion", "GlobalLuck", "GlobalMulti", "AddBonusChance" }
		}
	end)()
	Modules["Data.LiveOps.Defaults.Ascension"] = (function()
		return {
			Enabled = true,
			MasteryRequirement = 10000,
			KickPowerRequirement = 10000000000000,
			Cash = 2,
			ResetStyles = false,
			Repeat = {
				KickPower = 10000000000000,
				Mastery = 10000
			},
			SkinWeights = {
				AscendedCherry = 41,
				AscendedCrystal = 30,
				AscendedVolcano = 18,
				AscendedNature = 9,
				AscendedRoyal = 2
			},
			DuplicateRefund = {
				AscendedCherry = 0.2,
				AscendedCrystal = 0.3,
				AscendedVolcano = 0.45,
				AscendedNature = 0.65,
				AscendedRoyal = 0.9
			}
		}
	end)()
	Modules["Data.LiveOps.Defaults.BuffStacking"] = (function()
		return {
			Enabled = true
		}
	end)()
	Modules["Data.LiveOps.Defaults.Christmas"] = (function()
		return {
			Enabled = true,
			StartUnix = 1796342400,
			EndUnix = 4102444800
		}
	end)()
	Modules["Data.LiveOps.Defaults.FuseSink"] = (function()
		return {
			Enabled = false
		}
	end)()
	Modules["Data.LiveOps.Defaults.GoodList"] = (function()
		return {
			Enabled = true,
			GNOME_SCALE = 0.5625,
			MACHINE_SECONDS = 600,
			XP_PER_MINUTE = 1,
			XP_KICK_MULT = 2,
			XP_PER_BP_QUEST = 0,
			XP_MAX = 337,
			MAX_LEVEL = 10,
			SANTA_HAT_SECONDS = 7200,
			EARN_UNTIL = 1798848000,
			BUFF_MIN = 1.5,
			BUFF_MAX = 3,
			SANTA_MIN = 1.1,
			SANTA_MAX = 1.5
		}
	end)()
	Modules["Data.LiveOps.Defaults.Graphics"] = (function()
		return {
			Enabled = false,
			Track = false,
			AutoLowFps = 30,
			WarmupSeconds = 15,
			CheckSeconds = 45,
			AfterSeconds = 120,
			DropFps = 25,
			DropSeconds = 60,
			Low = {
				ShowDistance = 100,
				AnimateDistance = 50,
				EffectsDistance = 50,
				Shadows = false,
				DecorParticles = false
			},
			High = {
				ShowDistance = 0,
				AnimateDistance = 150,
				EffectsDistance = 0
			}
		}
	end)()
	Modules["Data.LiveOps.Defaults.LuckStacking"] = (function()
		return {
			Enabled = true
		}
	end)()
	Modules["Data.LiveOps.Defaults.OfflineEarnings"] = (function()
		return {
			MaxHours = 24,
			BonusMultiplier = 0.5,
			ShowStorageFull = false
		}
	end)()
	Modules["Data.LiveOps.Defaults.RebirthHint"] = (function()
		return {
			Enabled = false,
			MaxLevel = 1,
			ShowSeconds = 15,
			RepeatSeconds = 180,
			MaxShows = 3
		}
	end)()
	Modules["Data.LiveOps.Defaults.RebirthUnlocks"] = (function()
		return {
			Enabled = false,
			Rewards = {}
		}
	end)()
	Modules["Data.LiveOps.Defaults.Rebirths"] = (function()
		return {
			Enabled = true,
			CurveFrom = 4,
			StepAfter = 7,
			MasteryCosts = { 3, 5, 10, 25, 150, 250, 400, 750, 1500, 5000 },
			LiftSpeedPerLevel = 0.25,
			WeightBonuses = {
				{
					FromRebirth = 3,
					Chance = 10,
					Multiplier = 5
				},
				{
					FromRebirth = 7,
					Chance = 15,
					Multiplier = 5
				},
				{
					FromRebirth = 7,
					Chance = 5,
					Multiplier = 10
				}
			}
		}
	end)()
	Modules["Data.LiveOps.Defaults.SpookySeason"] = (function()
		return {
			Enabled = true,
			SeasonId = 2,
			Name = "SPOOKY SEASON",
			StartUnix = 1792245600,
			DurationDays = 21,
			ClaimGraceHours = 72,
			PremiumXPMultiplier = 1.25,
			Tiers = { 125, 315, 565, 875, 1250, 2000, 2750, 3625, 4500, 5565, 6690, 7815, 9125, 10440, 11750, 13250, 14815, 16565, 18750, 20940 },
			BonusTiers = { 22375, 24000, 25750, 27875, 30500 },
			FreeRewards = {
				{
					Type = "Potion",
					Name = "Spooky Super Luck Potion",
					Value = 1
				},
				{
					Type = "KickTokens",
					Value = 50
				},
				{
					Type = "CashTime",
					Value = 900
				},
				{
					Type = "Potion",
					Name = "Spooky Super Luck Potion",
					Value = 1
				},
				{
					Type = "Potion",
					Name = "Spooky Super Block Potion",
					Value = 1
				},
				{
					Type = "KickTokens",
					Value = 75
				},
				{
					Type = "Potion",
					Name = "Spooky Super Block Potion",
					Value = 1
				},
				{
					Type = "KickTokens",
					Value = 100
				},
				{
					Type = "CashTime",
					Value = 3600
				},
				{
					Type = "Brainrot",
					Name = "Grave Snail"
				},
				{
					Type = "Potion",
					Name = "Spooky Super Luck Potion",
					Value = 1
				},
				{
					Type = "KickTokens",
					Value = 150
				},
				{
					Type = "Potion",
					Name = "Spooky Mega Block Potion",
					Value = 1
				},
				{
					Type = "Potion",
					Name = "Spooky Super Farm Potion",
					Value = 1
				},
				{
					Type = "BaseSkin",
					Name = "Skeleton"
				},
				{
					Type = "KickTokens",
					Value = 200
				},
				{
					Type = "CashTime",
					Value = 10800
				},
				{
					Type = "Potion",
					Name = "Spooky Mega Luck Potion",
					Value = 1
				},
				{
					Type = "CashTime",
					Value = 21600
				},
				{
					Type = "Brainrot",
					Name = "Ghost Cow"
				}
			},
			PremiumRewards = {
				{
					Type = "Potion",
					Name = "Spooky Mega Luck Potion",
					Value = 1
				},
				{
					Type = "CashTime",
					Value = 900
				},
				{
					Type = "KickTokens",
					Value = 150
				},
				{
					Type = "CashTime",
					Value = 3600
				},
				{
					Type = "Potion",
					Name = "Spooky Mega Block Potion",
					Value = 1
				},
				{
					Type = "Potion",
					Name = "Spooky Super Farm Potion",
					Value = 1
				},
				{
					Type = "Brainrot",
					Name = "Pumpkin Rizzler"
				},
				{
					Type = "CashTime",
					Value = 21600
				},
				{
					Type = "Potion",
					Name = "Spooky Mega Luck Potion",
					Value = 1
				},
				{
					Type = "KickTokens",
					Value = 300
				},
				{
					Type = "Potion",
					Name = "Spooky Cursed Luck Potion",
					Value = 1
				},
				{
					Type = "BaseSkin",
					Name = "Pumpkin"
				},
				{
					Type = "Potion",
					Name = "Spooky Cursed Farm Potion",
					Value = 1
				},
				{
					Type = "Brainrot",
					Name = "Zuccolino"
				},
				{
					Type = "CashTime",
					Value = 86400
				},
				{
					Type = "Potion",
					Name = "Ghost Luck Potion",
					Value = 1
				},
				{
					Type = "Potion",
					Name = "Spooky Kick Potion",
					Value = 1
				},
				{
					Type = "KickTokens",
					Value = 500
				},
				{
					Type = "Potion",
					Name = "Ghost Luck Potion",
					Value = 2
				},
				{
					Type = "Brainrot",
					Name = "Shadow Lucky Ghost"
				}
			},
			BonusRewards = {
				{
					Type = "Potion",
					Name = "Spooky Cursed Luck Potion",
					Value = 2
				},
				{
					Type = "CashTime",
					Value = 172800
				},
				{
					Type = "KickTokens",
					Value = 1000
				},
				{
					Type = "Potion",
					Name = "Spooky Mega Block Potion",
					Value = 2
				},
				{
					Type = "Potion",
					Name = "Spooky Cursed Weight Potion",
					Value = 3
				}
			},
			Chapters = {
				{
					Id = "SpookySurge",
					Name = "Spooky Surge",
					StartDay = 0
				},
				{
					Id = "SpookyHouse",
					Name = "Spooky House",
					StartDay = 7
				},
				{
					Id = "HauntedVisits",
					Name = "Haunted Visits",
					StartDay = 14
				}
			},
			NormalXP = {
				Won = 15,
				Lost = 6,
				MinRunSeconds = 6,
				MinSecondsBetween = 8,
				AutoKickMultiplier = 0.5,
				AutoKickDailyCap = 200,
				DailyCap = 450
			},
			EventXP = {
				SurgeXPRate = 0.2
			},
			Quests = {
				Enabled = true,
				DailyCount = 3,
				DailyXP = { 60, 100, 160 },
				WeeklyCount = 5,
				WeeklyXP = 300,
				DailyRerolls = 1
			},
			CatchUp = {
				Enabled = true,
				PaceDays = 18,
				Multiplier = 1.5
			},
			Skips = {
				Enabled = true
			},
			LimitedShop = {
				Enabled = true,
				Items = {
					{
						Name = "Vampire Teapot",
						ProductId = 3719225531,
						Stock = 1500
					},
					{
						Name = "Coffin Crocodile",
						ProductId = 3719225436,
						Stock = 500
					},
					{
						Name = "Pumpkin Man",
						ProductId = 3719225288,
						Stock = 150
					}
				}
			},
			Jackpots = {
				Enabled = true,
				Rolls = {
					{
						Name = "Pumpkage",
						OneIn = 1000000
					},
					{
						Name = "Mushorino",
						OneIn = 10000000
					}
				}
			}
		}
	end)()
	Modules["Data.LiveOps.Defaults.Thanksgiving"] = (function()
		return {
			Enabled = true,
			StartUnix = 1794700800,
			Part2Unix = 1795881600,
			EndUnix = 1796486400,
			ClaimGraceHours = 72,
			Spill = {
				Min = 0,
				Max = 0,
				Weights = {}
			},
			Tower = {
				Cap = 12,
				KeepOnCaught = 0.5
			},
			Auto = {
				Enabled = false,
				SpillMult = 0.5
			},
			Cook = {
				MinSeconds = 8,
				MaxSeconds = 25,
				PerfectGain = 0.085,
				MissGain = 0.015
			},
			Dishes = {
				CornBread = {
					Needs = {
						Corn = 6
					},
					XP = 40,
					Buff = {
						Name = "Cash",
						Value = 2,
						Seconds = 600
					}
				},
				MashedPotatoes = {
					Needs = {
						Potato = 6
					},
					XP = 60,
					Buff = {
						Name = "weight_speed",
						Value = 2,
						Seconds = 600
					}
				},
				ApplePie = {
					Needs = {
						Apple = 4,
						Wheat = 2
					},
					XP = 60,
					Buff = {
						Name = "block_multi",
						Value = 2,
						Seconds = 600
					}
				},
				CranberrySauce = {
					Needs = {
						Cranberry = 5
					},
					XP = 90,
					Buff = {
						Name = "Luck",
						Value = 2,
						Seconds = 600
					}
				},
				PumpkinPie = {
					Needs = {
						Pumpkin = 4,
						Wheat = 2
					},
					XP = 90,
					Buff = {
						Name = "kick_power",
						Value = 1.2,
						Seconds = 600
					}
				}
			},
			Feast = {
				Enabled = true,
				Every = 1800,
				Open = 180,
				Mult = 1.5,
				PerEater = 0,
				FriendWeight = 2,
				MaxBonus = 0,
				TableReach = 5,
				Box = 0,
				Wishbone = 0,
				Items = {
					RoastTurkey = {
						Buff = {
							Name = "Luck",
							Value = 2,
							Seconds = 300
						}
					},
					GravyBoat = {
						Buff = {
							Name = "run_speed",
							Value = 2,
							Seconds = 300
						}
					},
					Stuffing = {
						Buff = {
							Name = "weight_speed",
							Value = 2,
							Seconds = 300
						}
					},
					Cornucopia = {
						Buff = {
							Name = "Harvest",
							Value = 2,
							Seconds = 600
						}
					},
					CranberryTower = {
						Buff = {
							Name = "Cash",
							Value = 2,
							Seconds = 300
						}
					}
				}
			},
			FeastDay = {
				StartUnix = 1795669200,
				EndUnix = 1795766400,
				SpillMult = 2,
				OvenSpeed = 2
			},
			Leftovers = {
				Enabled = false,
				Reward = {
					Items = {
						{
							Type = "Boost",
							Name = "Luck",
							Value = 2,
							Duration = 1800
						}
					}
				}
			},
			XP = {
				PerItem = 1,
				FeastEaten = 150
			},
			FeastBox = {
				RoastedChance = 0,
				RoastedMutation = "Roasted",
				Fallback = {
					Type = "Brainrot",
					Name = "Criceto Ripieno"
				},
				Pool = {
					{
						Weight = 80,
						Reward = {
							Type = "Brainrot",
							Name = "Criceto Ripieno"
						}
					},
					{
						Weight = 17,
						Reward = {
							Type = "Brainrot",
							Name = "Leone Covone"
						}
					},
					{
						Weight = 3,
						Reward = {
							Type = "Brainrot",
							Name = "Ippopotamo Parata"
						}
					}
				}
			},
			Pass = {}
		}
	end)()
	Modules["Data.LiveOps.Defaults.WeatherCountdown"] = (function()
		return {
			Enabled = false
		}
	end)()
	Modules["Data.LiveOps.RewardInfo"] = (function()
		return {}
	end)()
	Modules["Data.MerchantData"] = (function()
		return {
			REQUIRED_BRAINROTS = 3,
			MIN_CPS = 1000,
			Tiers = {
				{
					Name = "D",
					RewardCount = 1,
					Valuation = "Bad",
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						},
						{
							Key = "Cash",
							Value = 2,
							Text = "x2 Cash"
						},
						{
							Key = "weight_speed",
							Value = 1.5,
							Text = "x1.5 Weight Speed"
						},
						{
							Key = "kick_speed",
							Value = 1.25,
							Text = "x1.25 Kick Speed"
						},
						{
							Key = "run_speed",
							Value = 1.25,
							Text = "x1.25 Run Speed"
						},
						{
							Key = "block_multi",
							Value = 2,
							Text = "x2 Lucky Blocks"
						},
						{
							Key = "kick_tokens",
							Value = 10,
							Text = "+10 Kick Tokens"
						},
						{
							Key = "cash_time",
							Value = 900,
							Text = "+15 Minutes Cash"
						}
					}
				},
				{
					Name = "C",
					RewardCount = 2,
					Valuation = "Eh",
					Rewards = {
						{
							Key = "luck",
							Value = 2,
							Text = "x2 Luck"
						},
						{
							Key = "Cash",
							Value = 2,
							Text = "x2 Cash"
						},
						{
							Key = "weight_speed",
							Value = 2,
							Text = "x2 Weight Speed"
						},
						{
							Key = "kick_speed",
							Value = 1.5,
							Text = "x1.5 Kick Speed"
						},
						{
							Key = "run_speed",
							Value = 1.5,
							Text = "x1.5 Run Speed"
						},
						{
							Key = "block_multi",
							Value = 2,
							Text = "x2 Lucky Blocks"
						},
						{
							Key = "kick_tokens",
							Value = 25,
							Text = "+25 Kick Tokens"
						},
						{
							Key = "cash_time",
							Value = 1800,
							Text = "+30 Minutes Cash"
						}
					}
				},
				{
					Name = "B",
					RewardCount = 2,
					Valuation = "Good",
					Rewards = {
						{
							Key = "luck",
							Value = 4,
							Text = "x4 Luck"
						},
						{
							Key = "Cash",
							Value = 3,
							Text = "x3 Cash"
						},
						{
							Key = "weight_speed",
							Value = 2,
							Text = "x2 Weight Speed"
						},
						{
							Key = "kick_speed",
							Value = 1.75,
							Text = "x1.75 Kick Speed"
						},
						{
							Key = "run_speed",
							Value = 1.75,
							Text = "x1.75 Run Speed"
						},
						{
							Key = "block_multi",
							Value = 2,
							Text = "x2 Lucky Blocks"
						},
						{
							Key = "kick_tokens",
							Value = 50,
							Text = "+50 Kick Tokens"
						},
						{
							Key = "cash_time",
							Value = 3600,
							Text = "+1 Hour Cash"
						}
					}
				},
				{
					Name = "A",
					RewardCount = 2,
					Valuation = "Powerful",
					Rewards = {
						{
							Key = "luck",
							Value = 6,
							Text = "x6 Luck"
						},
						{
							Key = "Cash",
							Value = 5,
							Text = "x5 Cash"
						},
						{
							Key = "weight_speed",
							Value = 3,
							Text = "x3 Weight Speed"
						},
						{
							Key = "kick_speed",
							Value = 2,
							Text = "x2 Kick Speed"
						},
						{
							Key = "run_speed",
							Value = 2,
							Text = "x2 Run Speed"
						},
						{
							Key = "block_multi",
							Value = 2,
							Text = "x2 Lucky Blocks"
						},
						{
							Key = "kick_tokens",
							Value = 100,
							Text = "+100 Kick Tokens"
						},
						{
							Key = "cash_time",
							Value = 43200,
							Text = "+12 Hours Cash"
						}
					}
				},
				{
					Name = "S",
					RewardCount = 3,
					Valuation = "Very Powerful",
					Rewards = {
						{
							Key = "luck",
							Value = 8,
							Text = "x8 Luck"
						},
						{
							Key = "Cash",
							Value = 15,
							Text = "x15 Cash"
						},
						{
							Key = "weight_speed",
							Value = 4,
							Text = "x4 Weight Speed"
						},
						{
							Key = "kick_speed",
							Value = 2.25,
							Text = "x2.25 Kick Speed"
						},
						{
							Key = "run_speed",
							Value = 2.25,
							Text = "x2.25 Run Speed"
						},
						{
							Key = "block_multi",
							Value = 3,
							Text = "x3 Lucky Blocks"
						},
						{
							Key = "kick_tokens",
							Value = 200,
							Text = "+200 Kick Tokens"
						},
						{
							Key = "cash_time",
							Value = 86400,
							Text = "+1 DAY Cash"
						}
					}
				},
				{
					Name = "S+",
					MaxPoints = math.huge,
					RewardCount = 4,
					Valuation = "Best in game",
					Rewards = {
						{
							Key = "luck",
							Value = 12,
							Text = "x12 Luck"
						},
						{
							Key = "Cash",
							Value = 25,
							Text = "x25 Cash"
						},
						{
							Key = "weight_speed",
							Value = 5,
							Text = "x5 Weight Speed"
						},
						{
							Key = "kick_speed",
							Value = 2.5,
							Text = "x2.5 Kick Speed"
						},
						{
							Key = "run_speed",
							Value = 2.5,
							Text = "x2.5 Run Speed"
						},
						{
							Key = "block_multi",
							Value = 4,
							Text = "x4 Lucky Blocks"
						},
						{
							Key = "kick_tokens",
							Value = 300,
							Text = "+300 Kick Tokens"
						},
						{
							Key = "cash_time",
							Value = 259200,
							Text = "+3 DAYS Cash"
						}
					}
				}
			}
		}
	end)()
	Modules["Data.MessageStyles"] = (function()
		return {
			Default = {
				Name = "Default",
				Time = 5,
				Stackable = true
			},
			Urgent = {
				Name = "Urgent",
				Time = 13
			},
			Steal = {
				Name = "Steal",
				Time = 4,
				Stackable = false
			},
			Typing = {
				Name = "Typing",
				Time = 4
			},
			Error = {
				Name = "Error",
				Time = 5,
				Stackable = true
			},
			Dev = {
				Name = "Dev",
				Time = 7,
				Stackable = false
			},
			GlobalLuck = {
				Name = "GlobalLuck",
				Type = "GlobalLuck",
				Time = 7,
				Stackable = false
			},
			Brainrot = {
				Name = "Brainrot",
				Type = "Brainrot",
				Time = 7,
				Stackable = false
			},
			Boss = {
				Name = "Boss",
				Time = 7,
				Stackable = false
			},
			Reward = {
				Name = "Reward",
				Time = 7
			},
			Info = {
				Name = "Info",
				Type = "Info",
				Time = 10
			},
			Alert = {
				Name = "Alert",
				Time = 5
			},
			Hacker = {
				Name = "Hacker",
				Type = "Hacker",
				Time = 7
			},
			Guest666 = {
				Name = "Guest666",
				Type = "Guest666",
				Time = 7
			},
			System = {
				Name = "System",
				Type = "System",
				Time = 5
			},
			Machine = {
				Name = "Machine",
				Type = "Machine",
				Time = 7
			},
			Restart = {
				Type = "Restart",
				Time = -1
			},
			Hint = {
				Name = "Hint",
				Time = -1,
				Stackable = false
			}
		}
	end)()
	Modules["Data.MutationData"] = (function()
		return {
			ValidMutations = {
				"Golden",
				"Diamond",
				"Plasma",
				"Radioactive",
				"Molten",
				"Void",
				"Shadow",
				"Electrified",
				"Rainbow",
				"Virus",
				"Volcanic",
				"Wet",
				"Alien",
				"Bacon",
				"Enchanted",
				"Phantom",
				"Astral",
				"Heavenly",
				"Carnival",
				"Block Cup",
				"Undead",
				"Jungle",
				"Frozen",
				"Infinity",
				"Nerd",
				"Candy",
				"Fall",
				"Spooky",
				"James",
				"Roasted",
				"Harvest",
				"Alpine",
				"Aurora",
				"Light Aurora",
				"Dark Aurora",
				"Mythical Aurora"
			},
			EventMutations = {
				Void = 8,
				Virus = 8,
				Wet = 10,
				Alien = 5,
				Bacon = 5,
				Enchanted = 8,
				Phantom = 3,
				Volcanic = 3,
				Heavenly = 3,
				Carnival = 3,
				Undead = 4,
				Jungle = 0.5,
				Frozen = 0.5,
				Candy = 0.5,
				Fall = 0.5,
				Spooky = 0.5,
				Harvest = 0.5,
				Aurora = 0
			},
			Mutations = {
				{
					Name = "Golden",
					Chance = 10
				},
				{
					Name = "Diamond",
					Chance = 4
				},
				{
					Name = "Plasma",
					Chance = 3
				},
				{
					Name = "Molten",
					Chance = 0.8
				},
				{
					Name = "Radioactive",
					Chance = 0.3
				},
				{
					Name = "Shadow",
					Chance = 0.05
				},
				{
					Name = "Electrified",
					Chance = 0.02
				},
				{
					Name = "Rainbow",
					Chance = 0.005
				},
				{
					Name = "Astral",
					Chance = 0.001
				},
				{
					Name = "Infinity",
					Chance = 5e-05
				}
			},
			SurfaceApearances = {
				Golden = Color3.fromRGB(255, 200, 0),
				Diamond = Color3.fromRGB(0, 229, 255),
				Plasma = Color3.fromRGB(255, 0, 212),
				Molten = Color3.fromRGB(255, 140, 0),
				Radioactive = Color3.fromRGB(153, 255, 0),
				Void = Color3.fromRGB(0, 0, 0),
				Shadow = Color3.fromRGB(67, 67, 67),
				Electrified = Color3.fromRGB(7, 111, 163),
				Rainbow = Color3.fromRGB(255, 255, 255),
				Virus = Color3.fromRGB(0, 0, 0),
				Wet = Color3.fromRGB(88, 213, 220),
				Alien = Color3.fromRGB(176, 143, 190),
				Bacon = Color3.fromRGB(255, 255, 255),
				Enchanted = Color3.fromRGB(102, 168, 101),
				Phantom = Color3.fromRGB(115, 158, 121),
				Astral = Color3.fromRGB(84, 59, 207),
				Infinity = Color3.fromRGB(255, 255, 255),
				Volcanic = Color3.fromRGB(94, 85, 73),
				Heavenly = Color3.fromRGB(165, 150, 113),
				Carnival = Color3.fromRGB(207, 65, 65),
				["Block Cup"] = Color3.fromRGB(0, 153, 84),
				Undead = Color3.fromRGB(55, 91, 31),
				Jungle = Color3.fromRGB(55, 81, 14),
				Frozen = Color3.fromRGB(159, 243, 233),
				Nerd = Color3.fromRGB(255, 255, 255),
				Candy = Color3.fromRGB(255, 255, 255),
				Fall = Color3.fromRGB(209, 111, 37),
				Spooky = Color3.fromRGB(255, 140, 40),
				Roasted = Color3.fromRGB(196, 120, 48),
				Alpine = Color3.fromRGB(236, 246, 255),
				Aurora = Color3.fromRGB(40, 190, 140),
				["Light Aurora"] = Color3.fromRGB(205, 255, 232),
				["Dark Aurora"] = Color3.fromRGB(36, 28, 78),
				["Mythical Aurora"] = Color3.fromRGB(110, 240, 205)
			},
			Buffs = {
				Golden = {
					Value = 1.5
				},
				Diamond = {
					Value = 2
				},
				Plasma = {
					Value = 4
				},
				Molten = {
					Value = 6
				},
				Radioactive = {
					Value = 8
				},
				Shadow = {
					Value = 12
				},
				Electrified = {
					Value = 16
				},
				Rainbow = {
					Value = 40
				},
				Astral = {
					Value = 50
				},
				Infinity = {
					Value = 75
				},
				Void = {
					Value = 12
				},
				Virus = {
					Value = 14
				},
				Wet = {
					Value = 16
				},
				Alien = {
					Value = 22
				},
				Bacon = {
					Value = 30
				},
				Enchanted = {
					Value = 12
				},
				Phantom = {
					Value = 35
				},
				Volcanic = {
					Value = 35
				},
				Heavenly = {
					Value = 36
				},
				Carnival = {
					Value = 37
				},
				["Block Cup"] = {
					Value = 38
				},
				Undead = {
					Value = 35
				},
				Jungle = {
					Value = 40
				},
				Frozen = {
					Value = 40
				},
				Nerd = {
					Value = 45
				},
				Candy = {
					Value = 45
				},
				Fall = {
					Value = 45
				},
				Spooky = {
					Value = 50
				},
				Harvest = {
					Value = 50
				},
				James = {
					Value = 30
				},
				Alpine = {

				},
				Aurora = {
					Value = 50
				},
				["Light Aurora"] = {
					Value = 50
				},
				["Dark Aurora"] = {
					Value = 100
				},
				["Mythical Aurora"] = {
					Value = 175
				}
			},
			Properties = {
				Diamond = {
					Color = Color3.fromRGB(4, 175, 236),
					Material = Enum.Material.Glacier
				},
				Golden = {
					Color = Color3.fromRGB(239, 184, 56),
					Material = Enum.Material.Glacier
				},
				Molten = {
					Color = Color3.fromRGB(170, 87, 32),
					Material = Enum.Material.Neon
				},
				Plasma = {
					Color = Color3.fromRGB(156, 45, 121),
					Material = Enum.Material.Neon
				},
				Radioactive = {
					Color = Color3.fromRGB(115, 163, 38),
					Material = Enum.Material.Neon
				},
				Void = {
					Color = Color3.fromRGB(0, 0, 0),
					Material = Enum.Material.Neon
				},
				Rainbow = {
					Color = Color3.fromRGB(255, 255, 255),
					Material = Enum.Material.Neon
				},
				Shadow = {
					Color = Color3.fromRGB(67, 67, 67),
					Material = Enum.Material.Neon
				},
				Electrified = {
					Color = Color3.fromRGB(7, 111, 163),
					Material = Enum.Material.Neon
				},
				Virus = {
					Color = Color3.fromRGB(0, 0, 0),
					Material = Enum.Material.Glacier
				},
				Wet = {
					Color = Color3.fromRGB(88, 213, 220),
					Material = Enum.Material.Glacier
				},
				Alien = {
					Color = Color3.fromRGB(176, 143, 190),
					Material = Enum.Material.Glacier
				},
				Bacon = {},
				Enchanted = {
					Color = Color3.fromRGB(102, 168, 101),
					Material = Enum.Material.Glacier
				},
				Phantom = {
					Color = Color3.fromRGB(115, 158, 121),
					Material = Enum.Material.Neon
				},
				Astral = {
					Color = Color3.fromRGB(84, 59, 207),
					Material = Enum.Material.Neon
				},
				Infinity = {
					Color = Color3.fromRGB(255, 255, 255),
					Material = Enum.Material.Glacier
				},
				Volcanic = {
					Color = Color3.fromRGB(79, 50, 0),
					Material = Enum.Material.Glacier
				},
				Heavenly = {
					Color = Color3.fromRGB(165, 150, 113),
					Material = Enum.Material.Neon
				},
				Carnival = {
					Color = Color3.fromRGB(207, 65, 65),
					Material = Enum.Material.Glacier
				},
				["Block Cup"] = {
					Color = Color3.fromRGB(0, 153, 84),
					Material = Enum.Material.Glacier
				},
				Undead = {
					Color = Color3.fromRGB(55, 91, 31),
					Material = Enum.Material.Glacier
				},
				Jungle = {
					Color = Color3.fromRGB(64, 107, 32),
					SecondColor = Color3.fromRGB(152, 102, 67),
					Material = Enum.Material.Glacier
				},
				Frozen = {
					Color = Color3.fromRGB(159, 243, 233),
					Material = Enum.Material.Glacier
				},
				Candy = {
					Color = Color3.fromRGB(255, 255, 255),
					SecondColor = Color3.fromRGB(242, 147, 239),
					Material = Enum.Material.Glacier
				},
				Fall = {
					Color = Color3.fromRGB(209, 111, 37),
					SecondColor = Color3.fromRGB(116, 65, 35),
					Material = Enum.Material.Glacier
				},
				Nerd = {},
				Spooky = {
					Color = Color3.fromRGB(32, 27, 34),
					SecondColor = Color3.fromRGB(255, 122, 24),
					Material = Enum.Material.Glacier
				},
				James = {},
				Roasted = {
					Color = Color3.fromRGB(196, 120, 48),
					SecondColor = Color3.fromRGB(110, 58, 24),
					Material = Enum.Material.Glacier
				},
				Harvest = {
					Color = Color3.fromRGB(236, 164, 52),
					SecondColor = Color3.fromRGB(150, 62, 30),
					Material = Enum.Material.Glacier
				},
				Alpine = {
					Color = Color3.fromRGB(236, 246, 255),
					SecondColor = Color3.fromRGB(54, 120, 190),
					Material = Enum.Material.Glacier
				},
				Aurora = {
					Color = Color3.fromRGB(40, 190, 140),
					SecondColor = Color3.fromRGB(120, 80, 210),
					Material = Enum.Material.Neon
				},
				["Light Aurora"] = {
					Color = Color3.fromRGB(205, 255, 232),
					SecondColor = Color3.fromRGB(255, 190, 226),
					Material = Enum.Material.Glacier
				},
				["Dark Aurora"] = {
					Color = Color3.fromRGB(36, 28, 78),
					SecondColor = Color3.fromRGB(25, 230, 150),
					Material = Enum.Material.Glacier
				},
				["Mythical Aurora"] = {
					Color = Color3.fromRGB(110, 240, 205),
					SecondColor = Color3.fromRGB(190, 120, 255),
					Material = Enum.Material.Glacier
				}
			},
			SpecialFunctions = {},
			Index = {
				Diamond = {
					Color = Color3.fromRGB(24, 236, 255)
				},
				Golden = {
					Color = Color3.fromRGB(255, 197, 21)
				},
				Molten = {
					Color = Color3.fromRGB(255, 99, 26)
				},
				Plasma = {
					Color = Color3.fromRGB(255, 48, 255)
				},
				Radioactive = {
					Color = Color3.fromRGB(78, 255, 75)
				},
				Void = {
					Color = Color3.fromRGB(186, 12, 255)
				},
				Virus = {
					Color = Color3.fromRGB(22, 255, 5)
				},
				Electrified = {
					Color = Color3.fromRGB(0, 229, 255)
				},
				Rainbow = {
					Color = Color3.fromRGB(255, 255, 255)
				},
				Shadow = {
					Color = Color3.fromRGB(52, 52, 52)
				},
				Wet = {
					Color = Color3.fromRGB(88, 213, 220)
				},
				Alien = {
					Color = Color3.fromRGB(176, 143, 190)
				},
				Bacon = {
					Color = Color3.fromRGB(243, 177, 23)
				},
				Enchanted = {
					Color = Color3.fromRGB(102, 168, 101)
				},
				Nerd = {
					Color = Color3.fromRGB(255, 255, 255)
				},
				Phantom = {
					Color = Color3.fromRGB(255, 244, 254)
				},
				Astral = {
					Color = Color3.fromRGB(255, 255, 255)
				},
				Infinity = {
					Color = Color3.fromRGB(0, 0, 0)
				},
				Volcanic = {
					Color = Color3.fromRGB(255, 255, 255)
				},
				Heavenly = {
					Color = Color3.fromRGB(223, 225, 133)
				},
				Carnival = {
					Color = Color3.fromRGB(207, 65, 65)
				},
				["Block Cup"] = {
					Color = Color3.fromRGB(0, 153, 84)
				},
				Undead = {
					Color = Color3.fromRGB(55, 91, 31)
				},
				Jungle = {
					Color = Color3.fromRGB(255, 255, 255)
				},
				Frozen = {
					Color = Color3.fromRGB(159, 243, 233)
				},
				Candy = {
					Color = Color3.fromRGB(230, 139, 242)
				},
				Fall = {
					Color = Color3.fromRGB(255, 140, 0)
				},
				Spooky = {
					Color = Color3.fromRGB(255, 122, 24)
				},
				James = {
					Color = Color3.fromRGB(255, 136, 40)
				},
				Roasted = {
					Color = Color3.fromRGB(226, 140, 56)
				},
				Harvest = {
					Color = Color3.fromRGB(255, 179, 71)
				},
				Alpine = {
					Color = Color3.fromRGB(120, 200, 255)
				},
				Aurora = {
					Color = Color3.fromRGB(124, 255, 178)
				},
				["Light Aurora"] = {
					Color = Color3.fromRGB(140, 255, 200)
				},
				["Dark Aurora"] = {
					Color = Color3.fromRGB(60, 255, 170)
				},
				["Mythical Aurora"] = {
					Color = Color3.fromRGB(200, 140, 255)
				}
			},
			LabelFunctions = {},
			Images = {
				Golden = "rbxassetid://72608381107533",
				Diamond = "rbxassetid://79370980783079",
				Plasma = "rbxassetid://108948024011701",
				Molten = "rbxassetid://99408234379711",
				Radioactive = "rbxassetid://86447559022564",
				Void = "rbxassetid://133685972029122",
				Shadow = "rbxassetid://135439458223843",
				Electrified = "rbxassetid://96579801260343",
				Rainbow = "rbxassetid://137926612609304",
				Virus = "rbxassetid://126225973227212",
				Wet = "rbxassetid://115218894315544",
				Bacon = "rbxassetid://108280271882625",
				Alien = "rbxassetid://130233388559569",
				Enchanted = "rbxassetid://123358210086901",
				Phantom = "rbxassetid://101689222190339",
				Astral = "rbxassetid://128873862266592",
				Volcanic = "rbxassetid://113806663391044",
				Heavenly = "rbxassetid://71415872965770",
				Carnival = "rbxassetid://97142035143790",
				["Block Cup"] = "rbxassetid://99359087555286",
				Undead = "rbxassetid://119217116402814",
				Jungle = "rbxassetid://78839058962597",
				Frozen = "rbxassetid://130256007673964",
				Infinity = "rbxassetid://102235670171044",
				Nerd = "rbxassetid://71507799032614",
				Candy = "rbxassetid://124535121416122",
				Fall = "rbxassetid://94359097783848",
				Spooky = "rbxassetid://89941606810785",
				James = "rbxassetid://114400270773326",
				Roasted = "rbxassetid://123856650001812",
				Harvest = "rbxassetid://124265069600115",
				Alpine = "rbxassetid://118589454249644",
				Aurora = "rbxassetid://115329329342690",
				["Light Aurora"] = "rbxassetid://115329329342690",
				["Dark Aurora"] = "rbxassetid://115329329342690",
				["Mythical Aurora"] = "rbxassetid://115329329342690"
			}
		}
	end)()
	Modules["Data.MutationSwitch"] = (function()
		return {}
	end)()
	Modules["Data.MutationSwitch.Alien"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Aurora"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Bacon"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Block Cup"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Candy"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Carnival"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Dark Aurora"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Enchanted"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Fall"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Frozen"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Harvest"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Heavenly"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Jungle"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Light Aurora"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Mythical Aurora"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Phantom"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Roasted"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Spooky"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Undead"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Virus"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Void"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Volcanic"] = (function()
		return nil
	end)()
	Modules["Data.MutationSwitch.Wet"] = (function()
		return nil
	end)()
	Modules["Data.NotificationStyles"] = (function()
		return {
			Styles = {
				Speed = {
					Image = "rbxassetid://86964499984867"
				},
				Weight = {

				},
				Brainrot = {

				},
				["Lucky Block"] = {

				},
				Banana = {
					Image = "rbxassetid://129530071861325"
				},
				["Kick Mastery"] = {
					Image = "rbxassetid://109332270777080"
				},
				Meteors = {
					Image = "rbxassetid://124097095995630"
				},
				Score = {
					Image = "rbxassetid://128188667106212"
				},
				Tokens = {
					Image = "rbxassetid://74793427169026"
				},
				Cash = {
					Image = "rbxassetid://106254793390209"
				},
				Leaves = {
					Image = "rbxassetid://94359097783848"
				},
				Logs = {
					Image = "rbxassetid://110323978046174"
				},
				["Leaf Pile"] = {

				},
				["Witch's Cauldron"] = {

				}
			}
		}
	end)()
	Modules["Data.PacksData"] = (function()
		return {
			Pity = {
				Virus = {
					{
						Name = "Castlino Fortini",
						Pity = 3
					},
					{
						Name = "Bambu Sahur",
						Pity = 11
					},
					{
						Name = "W or L",
						Pity = 24
					},
					{
						Name = "Bottellini",
						Pity = 36
					},
					{
						Name = "Los Nooo My Hotspotsitos",
						Pity = 78
					},
					{
						Name = "Ketchuru Matsuru",
						Pity = 124
					}
				},
				Volcanic = {
					{
						Name = "Castlino Fortini",
						Pity = 3
					},
					{
						Name = "Bambu Sahur",
						Pity = 11
					},
					{
						Name = "Bottellini",
						Pity = 24
					},
					{
						Name = "Beluga Beluga",
						Pity = 36
					},
					{
						Name = "Los Primos",
						Pity = 78
					},
					{
						Name = "Baba Yaga",
						Pity = 124
					}
				},
				Rainbow = {
					{
						Name = "Castlino Fortini",
						Pity = 3
					},
					{
						Name = "Bambu Sahur",
						Pity = 11
					},
					{
						Name = "W or L",
						Pity = 24
					},
					{
						Name = "Los Nooo My Hotspotsitos",
						Pity = 36
					},
					{
						Name = "Chicleteira Bicicleteira",
						Pity = 78
					},
					{
						Name = "Ketupat Kepat",
						Pity = 124
					}
				},
				["Block Cup"] = {
					{
						Name = "Castlino Fortini",
						Pity = 3
					},
					{
						Name = "Bambu Sahur",
						Pity = 11
					},
					{
						Name = "Bottellini",
						Pity = 24
					},
					{
						Name = "Beluga Beluga",
						Pity = 36
					},
					{
						Name = "Astro Tim",
						Pity = 78
					},
					{
						Name = "Smelloni Papayoni",
						Pity = 124
					}
				}
			}
		}
	end)()
	Modules["Data.PotionsData"] = (function()
		return {
			TOOL_ATTRIBUTE = "Potion",
			BUFF_SOURCE = "Potion:",
			Grades = {
				{
					Name = "Basic",
					Prefix = ""
				},
				{
					Name = "Super",
					Prefix = "Super "
				},
				{
					Name = "Mega",
					Prefix = "Mega "
				},
				{
					Name = "Cursed",
					Prefix = "Cursed "
				}
			},
			Types = {
				Luck = {
					Effects = { "mutation", "brainrot_luck" },
					Grades = {
						Basic = {
							Value = 2,
							Minutes = 2,
							Image = "rbxassetid://109263486432446"
						},
						Super = {
							Value = 4,
							Minutes = 3,
							Image = "rbxassetid://76669053849197"
						},
						Mega = {
							Value = 4,
							Minutes = 5,
							Image = "rbxassetid://78177811074365"
						},
						Cursed = {
							Value = 6,
							Minutes = 8,
							Image = "rbxassetid://129818352923331"
						}
					}
				},
				Weight = {
					Effects = { "weight_speed", "weight_power" },
					Grades = {
						Basic = {
							Value = 2,
							Minutes = 2,
							Image = "rbxassetid://72334763516443"
						},
						Super = {
							Value = 3,
							Minutes = 3,
							Image = "rbxassetid://79618324906890"
						},
						Mega = {
							Value = 5,
							Minutes = 5,
							Image = "rbxassetid://134935129866989"
						},
						Cursed = {
							Value = 8,
							Minutes = 8,
							Image = "rbxassetid://77999543771835"
						}
					}
				},
				Farm = {
					Effects = { "kick_speed", "run_speed" },
					Grades = {
						Basic = {
							Value = 1.5,
							Minutes = 2,
							Image = "rbxassetid://83766313675089"
						},
						Super = {
							Value = 1.75,
							Minutes = 3,
							Image = "rbxassetid://96446785943342"
						},
						Mega = {
							Value = 2,
							Minutes = 5,
							Image = "rbxassetid://130874402581205"
						},
						Cursed = {
							Value = 2.5,
							Minutes = 8,
							Image = "rbxassetid://122509040233565"
						}
					}
				},
				Block = {
					Effects = { "block_multi" },
					Grades = {
						Basic = {
							Value = 2,
							Minutes = 2,
							Image = "rbxassetid://89489229997319"
						},
						Super = {
							Value = 2,
							Minutes = 3,
							Image = "rbxassetid://99744564658470"
						},
						Mega = {
							Value = 3,
							Minutes = 5,
							Image = "rbxassetid://94868380012084"
						},
						Cursed = {
							Value = 4,
							Minutes = 8,
							Image = "rbxassetid://115309993397846"
						}
					}
				},
				Kick = {
					Effects = { "kick_power", "run_speed" },
					Grades = {}
				},
				Cash = {
					Effects = { "Cash" },
					Grades = {
						Basic = {
							Value = 3,
							Minutes = 10,
							Image = "rbxassetid://116932572910940"
						},
						Super = {
							Value = 6,
							Minutes = 10,
							Image = "rbxassetid://73434746398743"
						}
					}
				}
			},
			SeasonPotions = {
				{
					Name = "Spooky Super Luck Potion",
					Type = "Luck",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://78819561385948"
				},
				{
					Name = "Spooky Mega Luck Potion",
					Type = "Luck",
					Grade = "Mega",
					Value = 4,
					Minutes = 15,
					Image = "rbxassetid://76071077620062"
				},
				{
					Name = "Spooky Cursed Luck Potion",
					Type = "Luck",
					Grade = "Cursed",
					Value = 8,
					Minutes = 15,
					Image = "rbxassetid://77652857329686"
				},
				{
					Name = "Ghost Luck Potion",
					Type = "Luck",
					Grade = "Ghost",
					Value = 12,
					Minutes = 15,
					Image = "rbxassetid://134495751054867"
				},
				{
					Name = "Spooky Super Block Potion",
					Type = "Block",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://71448403604206"
				},
				{
					Name = "Spooky Mega Block Potion",
					Type = "Block",
					Grade = "Mega",
					Value = 4,
					Minutes = 15,
					Image = "rbxassetid://129657076526637"
				},
				{
					Name = "Spooky Super Farm Potion",
					Type = "Farm",
					Grade = "Super",
					Value = 1.5,
					Minutes = 15,
					Image = "rbxassetid://135529691793223"
				},
				{
					Name = "Spooky Cursed Farm Potion",
					Type = "Farm",
					Grade = "Cursed",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://82286575304082"
				},
				{
					Name = "Spooky Cursed Weight Potion",
					Type = "Weight",
					Grade = "Cursed",
					Value = 5,
					Minutes = 15,
					Image = "rbxassetid://132313056224990"
				},
				{
					Name = "Spooky Kick Potion",
					Type = "Kick",
					Grade = "Mega",
					Value = 1.2,
					Values = {
						run_speed = 2
					},
					Minutes = 15,
					Image = "rbxassetid://132530258999573"
				},
				{
					Name = "Harvest Super Luck Potion",
					Type = "Luck",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://137712914135481",
					Model = "Christmas Super Luck Potion"
				},
				{
					Name = "Harvest Mega Luck Potion",
					Type = "Luck",
					Grade = "Mega",
					Value = 4,
					Minutes = 15,
					Image = "rbxassetid://117816424238195",
					Model = "Christmas Mega Luck Potion"
				},
				{
					Name = "Feast Luck Potion",
					Type = "Luck",
					Grade = "Feast",
					Value = 8,
					Minutes = 15,
					Image = "rbxassetid://99837866839118",
					Model = "Frost Luck Potion"
				},
				{
					Name = "Turkey Luck Potion",
					Type = "Luck",
					Grade = "Turkey",
					Value = 12,
					Minutes = 15,
					Image = "rbxassetid://120869869352231",
					Model = "Santa Luck Potion"
				},
				{
					Name = "Harvest Super Block Potion",
					Type = "Block",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://82076014903359",
					Model = "Christmas Super Block Potion"
				},
				{
					Name = "Harvest Mega Block Potion",
					Type = "Block",
					Grade = "Mega",
					Value = 4,
					Minutes = 15,
					Image = "rbxassetid://117982422059774",
					Model = "Christmas Mega Block Potion"
				},
				{
					Name = "Harvest Super Farm Potion",
					Type = "Farm",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://126274116543111",
					Model = "Christmas Super Farm Potion"
				},
				{
					Name = "Harvest Kick Potion",
					Type = "Kick",
					Grade = "Mega",
					Value = 1.2,
					Values = {
						run_speed = 2
					},
					Minutes = 15,
					Image = "rbxassetid://128465785071414",
					Model = "Christmas Kick Potion"
				},
				{
					Name = "Wishbone Luck Potion",
					Type = "Luck",
					Grade = "Cursed",
					Value = 6,
					Minutes = 10,
					Image = "rbxassetid://117816424238195",
					Model = "Christmas Mega Luck Potion"
				},
				{
					Name = "Wishbone Feast Luck Potion",
					Type = "Luck",
					Grade = "Feast",
					Value = 8,
					Minutes = 10,
					Image = "rbxassetid://99837866839118",
					Model = "Frost Luck Potion"
				},
				{
					Name = "Wishbone Cash Potion",
					Type = "Cash",
					Grade = "Super",
					Value = 4,
					Minutes = 10,
					Image = "rbxassetid://73434746398743",
					Model = "Super Cash Potion"
				},
				{
					Name = "Wishbone Block Potion",
					Type = "Block",
					Grade = "Mega",
					Value = 3,
					Minutes = 10,
					Image = "rbxassetid://117982422059774",
					Model = "Christmas Mega Block Potion"
				},
				{
					Name = "Wishbone Lift Potion",
					Type = "Weight",
					Grade = "Mega",
					Value = 4,
					Minutes = 10,
					Image = "rbxassetid://134935129866989",
					Model = "Mega Weight Potion",
					Effects = { "weight_speed" }
				},
				{
					Name = "Golden Wishbone Luck Potion",
					Type = "Luck",
					Grade = "Golden",
					Value = 25,
					Minutes = 10,
					Image = "rbxassetid://135447925404594",
					Model = "Golden Christmas Luck Potion"
				},
				{
					Name = "Golden Wishbone Block Potion",
					Type = "Block",
					Grade = "Golden",
					Value = 5,
					Minutes = 10,
					Image = "rbxassetid://127322649656221",
					Model = "Golden Christmas Block Potion"
				},
				{
					Name = "Christmas Super Luck Potion",
					Type = "Luck",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://137712914135481"
				},
				{
					Name = "Christmas Mega Luck Potion",
					Type = "Luck",
					Grade = "Mega",
					Value = 4,
					Minutes = 15,
					Image = "rbxassetid://117816424238195"
				},
				{
					Name = "Frost Luck Potion",
					Type = "Luck",
					Grade = "Frost",
					Value = 8,
					Minutes = 15,
					Image = "rbxassetid://99837866839118"
				},
				{
					Name = "Santa Luck Potion",
					Type = "Luck",
					Grade = "Santa",
					Value = 12,
					Minutes = 15,
					Image = "rbxassetid://120869869352231"
				},
				{
					Name = "Christmas Super Block Potion",
					Type = "Block",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://82076014903359"
				},
				{
					Name = "Christmas Mega Block Potion",
					Type = "Block",
					Grade = "Mega",
					Value = 4,
					Minutes = 15,
					Image = "rbxassetid://117982422059774"
				},
				{
					Name = "Christmas Super Farm Potion",
					Type = "Farm",
					Grade = "Super",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://126274116543111"
				},
				{
					Name = "Frost Farm Potion",
					Type = "Farm",
					Grade = "Frost",
					Value = 2,
					Minutes = 15,
					Image = "rbxassetid://125063743524027"
				},
				{
					Name = "Frost Weight Potion",
					Type = "Weight",
					Grade = "Frost",
					Value = 5,
					Minutes = 15,
					Image = "rbxassetid://72270455757249"
				},
				{
					Name = "Christmas Kick Potion",
					Type = "Kick",
					Grade = "Mega",
					Value = 1.2,
					Values = {
						run_speed = 2
					},
					Minutes = 15,
					Image = "rbxassetid://128465785071414"
				}
			},
			Potions = {},
			Renamed = {
				["Luck Potion +"] = "Super Luck Potion",
				["Luck Potion ++"] = "Mega Luck Potion",
				["Weight Potion +"] = "Super Weight Potion",
				["Weight Potion ++"] = "Mega Weight Potion",
				["Farm Potion +"] = "Super Farm Potion",
				["Farm Potion ++"] = "Mega Farm Potion",
				["Block Potion +"] = "Super Block Potion",
				["Block Potion ++"] = "Mega Block Potion",
				["Cash Potion +"] = "Super Cash Potion"
			}
		}
	end)()
	Modules["Data.Products"] = (function()
		return {
			Products = {
				Pack_Starter = 3585750158,
				Pack_Pro = 3585750289,
				Pack_Insane = 3585750405,
				P_1 = 3639968833,
				P_2 = 3639974111,
				P_3 = 3639978244,
				P_4 = 3639980478,
				P_5 = 3639988467,
				TP_1 = 3596230597,
				TP_2 = 3596231487,
				TP_3 = 3596232108,
				TP_4 = 3596232778,
				TP_5 = 3596233460,
				S_1 = 3571980179,
				S_7 = 3571980584,
				x1Pack = 3585324189,
				x3Pack = 3585324251,
				x10Pack = 3585324298,
				["1Speed"] = 3571977912,
				["5Speed"] = 3571978279,
				["10Speed"] = 3571978190,
				x10OfflineClaim = 3572401905,
				randomBrainrot = 3571979621,
				randomBrainrotReal = 3571978707,
				Rebirth = 3571978914,
				Rebirth2 = 3591203521,
				Rebirth3 = 3591204201,
				Rebirth4 = 3591204465,
				Rebirth5 = 3591204541,
				Rebirth6 = 3591204699,
				Rebirth7 = 3591204836,
				Rebirth8 = 3591204978,
				Rebirth9 = 3591205125,
				Rebirth10 = 3591205226,
				BattlePassPremium = 3719021009,
				BattlePassSkipTier = 3719020772,
				BattlePassSkipFive = 3719141361,
				BattlePassSkipTwentyFive = 3719141403,
				BattlePassSkipAll = 3719020670,
				["Small Banana Pile"] = 3609286883,
				["Big Banana Pile"] = 3609286989,
				["Large Banana Pile"] = 3609287073,
				["Restock Meteor Shop"] = 3707988061,
				["Potion Tier 1"] = 3708138444,
				["Potion Tier 2"] = 3708138466,
				["Meteor Speed"] = 3708138488,
				["Meteor Kick Tokens"] = 3708138516,
				["Meteor Brainrot"] = 3708138558,
				["Meteor Kick"] = 3708138575,
				["Meteor Skip Cash 1H"] = 3708138753,
				["Start Claw Machine"] = 3710399031,
				["Start Nerd Machine"] = 3710781402,
				["Start All Weathers"] = 3710544595,
				["Start Fall Event"] = 3716238791,
				["Dig Leaf Pile"] = 3717141429,
				["Dig Leaf Pile Advanced"] = 3717292360,
				["Dig Leaf Pile Reborn"] = 3717292388,
				["Skip Fall Tree"] = 3717544969,
				["Skip Fall Tree Reborn"] = 3717545033,
				["Skip Fall Goals"] = 3717545093,
				["Skip Spooky House"] = 3721882689,
				["Skip Axe Upgrades"] = 3721882749,
				["Small Trade Token Pack"] = 3712283914,
				["Medium Trade Token Pack"] = 3712283942,
				["Big Trade Token Pack"] = 3712283965,
				["Huge Trade Token Pack"] = 3712283998,
				["Insane Trade Token Pack"] = 3712284044
			},
			Gifts = {
				[3585750158] = 3585750418,
				[3585750289] = 3585750754,
				[3585750405] = 3585751132,
				[3639968833] = 3640008126,
				[3639974111] = 3640011269,
				[3639978244] = 3640014922,
				[3639980478] = 3640099651,
				[3639988467] = 3640102618,
				[3585324189] = 3585770453,
				[3585324251] = 3585770255,
				[3585324298] = 3585770602,
				[3596230597] = 3596231084,
				[3596231487] = 3596231744,
				[3596232108] = 3596232413,
				[3596232778] = 3596233033,
				[3596233460] = 3596233734
			},
			ProductToName = {
				[3585750158] = "Starter Pack",
				[3585750289] = "Pro Pack",
				[3585750405] = "Godly Pack",
				[3639968833] = "Small Cash Pack",
				[3639974111] = "Medium Cash Pack",
				[3639978244] = "Big Cash Pack",
				[3639980478] = "Huge Cash Pack",
				[3639988467] = "Insane Cash Pack",
				[3596230597] = "Small Token Pack",
				[3596231487] = "Medium Token Pack",
				[3596232108] = "Big Token Pack",
				[3596232778] = "Large Token Pack",
				[3596233460] = "Insane Token Pack",
				[3609286883] = "Small Banana Pile",
				[3609286989] = "Big Banana Pile",
				[3609287073] = "Large Banana Pile"
			}
		}
	end)()
	Modules["Data.RarityData"] = (function()
		return {
			BrainrotPool = {
				Common = {
					{
						Name = "Noobini Pizzanini",
						Chance = 20
					},
					{
						Name = "Lirili Larila",
						Chance = 20
					},
					{
						Name = "Tim Cheese",
						Chance = 15
					},
					{
						Name = "Talpa Di Fero",
						Chance = 15
					},
					{
						Name = "Svinina Bombardino",
						Chance = 10
					},
					{
						Name = "Pipi Kiwi",
						Chance = 10
					},
					{
						Name = "Fruli Frula",
						Chance = 5
					},
					{
						Name = "Trippi Troppi",
						Chance = 5
					}
				},
				Rare = {
					{
						Name = "Gangster Footera",
						Chance = 20
					},
					{
						Name = "Bobrito Bandito",
						Chance = 20
					},
					{
						Name = "Boneca Ambalabu",
						Chance = 15
					},
					{
						Name = "Ta Ta Ta Ta Sahur",
						Chance = 15
					},
					{
						Name = "Ballerina Cappuccina",
						Chance = 12
					},
					{
						Name = "Cappuccino Assassino",
						Chance = 10
					},
					{
						Name = "Brr Brr Patapim",
						Chance = 5
					},
					{
						Name = "Cacto Hipopotamo",
						Chance = 3
					}
				},
				Epic = {
					{
						Name = "Garamararam",
						Chance = 25
					},
					{
						Name = "Madung",
						Chance = 19
					},
					{
						Name = "Waterdino",
						Chance = 15
					},
					{
						Name = "Pesto Mortioni",
						Chance = 13
					},
					{
						Name = "Pannaburro",
						Chance = 10
					},
					{
						Name = "Orcalero",
						Chance = 9
					},
					{
						Name = "Mangolini Parrocini",
						Chance = 5
					},
					{
						Name = "John Pork",
						Chance = 3
					},
					{
						Name = "Gattatino Nyanino",
						Chance = 1
					}
				},
				Legendary = {
					{
						Name = "Gattatino Nyanino",
						Chance = 24
					},
					{
						Name = "Chimpanzini Bananini",
						Chance = 18
					},
					{
						Name = "Plan Red",
						Chance = 15
					},
					{
						Name = "Plan Blue",
						Chance = 13
					},
					{
						Name = "Capi Taco",
						Chance = 10
					},
					{
						Name = "Trulimero Trulicina",
						Chance = 9
					},
					{
						Name = "Bambini Crostini",
						Chance = 7
					},
					{
						Name = "Elefantucci Bananucci",
						Chance = 2
					},
					{
						Name = "Bananita Dolphinita",
						Chance = 1.35
					},
					{
						Name = "Salamino Pinguino",
						Chance = 0.65
					}
				},
				Mythic = {
					{
						Name = "Bananita Dolphinita",
						Chance = 21
					},
					{
						Name = "Salamino Pinguino",
						Chance = 19
					},
					{
						Name = "Penguino Cocosino",
						Chance = 15
					},
					{
						Name = "67",
						Chance = 14
					},
					{
						Name = "Burbaloni Luliloli",
						Chance = 11
					},
					{
						Name = "Chef Crabracadabra",
						Chance = 8
					},
					{
						Name = "Capybara Eggplant",
						Chance = 6
					},
					{
						Name = "Bangello",
						Chance = 3
					},
					{
						Name = "Elefanto Frigo",
						Chance = 1.5
					},
					{
						Name = "Rinooccio Verdini",
						Chance = 1
					},
					{
						Name = "Glorbo Fruttodrillo",
						Chance = 0.5
					}
				},
				Godly = {
					{
						Name = "Elefanto Frigo",
						Chance = 22
					},
					{
						Name = "Rinooccio Verdini",
						Chance = 18
					},
					{
						Name = "Glorbo Fruttodrillo",
						Chance = 15
					},
					{
						Name = "Udin Din Din Dun",
						Chance = 12
					},
					{
						Name = "Pandaccini Bananini",
						Chance = 10
					},
					{
						Name = "Octopusini Bluberini",
						Chance = 8
					},
					{
						Name = "Strawberelli Flamingelli",
						Chance = 6
					},
					{
						Name = "Sigma Boy",
						Chance = 4
					},
					{
						Name = "Frigo Camelo",
						Chance = 2
					},
					{
						Name = "Orangutini Ananasini",
						Chance = 1.5
					},
					{
						Name = "Rhino Toasterino",
						Chance = 1
					},
					{
						Name = "Bombardiro Crocodilo",
						Chance = 0.5
					}
				},
				Secret = {
					{
						Name = "Frigo Camelo",
						Chance = 20
					},
					{
						Name = "Orangutini Ananasini",
						Chance = 17
					},
					{
						Name = "Rhino Toasterino",
						Chance = 14
					},
					{
						Name = "Bombardiro Crocodilo",
						Chance = 12
					},
					{
						Name = "Bombini Gusini",
						Chance = 10
					},
					{
						Name = "Tuff Toucan",
						Chance = 8
					},
					{
						Name = "Fryuro",
						Chance = 7
					},
					{
						Name = "Burguro",
						Chance = 5
					},
					{
						Name = "Guest666",
						Chance = 3
					},
					{
						Name = "Zibra Zubra Zibralini",
						Chance = 2.25
					},
					{
						Name = "Cavallo Virtuso",
						Chance = 1
					},
					{
						Name = "Gorillo Watermelondrillo",
						Chance = 0.5
					},
					{
						Name = "Cocofanto Elefanto",
						Chance = 0.25
					}
				},
				Rainbow = {
					{
						Name = "Guest666",
						Chance = 18
					},
					{
						Name = "Zibra Zubra Zibralini",
						Chance = 15
					},
					{
						Name = "Cavallo Virtuso",
						Chance = 13
					},
					{
						Name = "Gorillo Watermelondrillo",
						Chance = 11
					},
					{
						Name = "Cocofanto Elefanto",
						Chance = 10
					},
					{
						Name = "Girafa Celeste",
						Chance = 9
					},
					{
						Name = "Tralalero Tralala",
						Chance = 8
					},
					{
						Name = "Tralalerita Tralala",
						Chance = 6
					},
					{
						Name = "Peant Jarro",
						Chance = 4
					},
					{
						Name = "Dipperi Chiperini",
						Chance = 3
					},
					{
						Name = "Rexosaurus",
						Chance = 1.3
					},
					{
						Name = "1x1x1x1",
						Chance = 1
					},
					{
						Name = "Matteo",
						Chance = 0.5
					},
					{
						Name = "Espresso Signora",
						Chance = 0.2
					}
				},
				Hacked = {
					{
						Name = "Dipperi Chiperini",
						Chance = 20
					},
					{
						Name = "Rexosaurus",
						Chance = 18
					},
					{
						Name = "1x1x1x1",
						Chance = 16
					},
					{
						Name = "Matteo",
						Chance = 12
					},
					{
						Name = "Espresso Signora",
						Chance = 10
					},
					{
						Name = "Alessio",
						Chance = 7
					},
					{
						Name = "Tripi Tropi Tropa Tripa",
						Chance = 4
					},
					{
						Name = "SWAG SODA",
						Chance = 4
					},
					{
						Name = "Stoppo Luminino",
						Chance = 3
					},
					{
						Name = "Torrtuginni Dragonfrutini",
						Chance = 2
					},
					{
						Name = "Tictac Sahur",
						Chance = 2
					},
					{
						Name = "Los Primos Blue",
						Chance = 1.2
					},
					{
						Name = "Cactus Pingu",
						Chance = 0.5
					},
					{
						Name = "La Vacca Saturno Saturnita",
						Chance = 0.2
					},
					{
						Name = "Agarrini La Palini",
						Chance = 0.1
					}
				},
				OG = {
					{
						Name = "Torrtuginni Dragonfrutini",
						Chance = 22
					},
					{
						Name = "Tictac Sahur",
						Chance = 18
					},
					{
						Name = "Los Primos Blue",
						Chance = 16
					},
					{
						Name = "Cactus Pingu",
						Chance = 12
					},
					{
						Name = "La Vacca Saturno Saturnita",
						Chance = 10
					},
					{
						Name = "Agarrini La Palini",
						Chance = 6
					},
					{
						Name = "Karkerkar Kurkur",
						Chance = 5
					},
					{
						Name = "Blackhole Goat",
						Chance = 4
					},
					{
						Name = "Cappuccino Clownino",
						Chance = 3
					},
					{
						Name = "Compactoroni Diskaloni",
						Chance = 2
					},
					{
						Name = "Nuclearo Dinossauro",
						Chance = 1.1
					},
					{
						Name = "Chillin Chilli",
						Chance = 0.5
					},
					{
						Name = "Crazylone Pizaione",
						Chance = 0.21
					},
					{
						Name = "Corn Sahur",
						Chance = 0.12
					},
					{
						Name = "Meowl",
						Chance = 0.05
					},
					{
						Name = "Strawberry Elephant",
						Chance = 0.02
					}
				},
				Celestial = {
					{
						Name = "Blackhole Goat",
						Chance = 18
					},
					{
						Name = "Cappuccino Clownino",
						Chance = 17
					},
					{
						Name = "Compactoroni Diskaloni",
						Chance = 16
					},
					{
						Name = "Nuclearo Dinossauro",
						Chance = 15
					},
					{
						Name = "Chillin Chilli",
						Chance = 11
					},
					{
						Name = "Crazylone Pizaione",
						Chance = 6
					},
					{
						Name = "Corn Sahur",
						Chance = 5
					},
					{
						Name = "Meowl",
						Chance = 3.4
					},
					{
						Name = "Strawberry Elephant",
						Chance = 3
					},
					{
						Name = "Dragonfrutina Dolphinita",
						Chance = 3
					},
					{
						Name = "Guerriro Digitale",
						Chance = 2.2
					},
					{
						Name = "Chicleteira Bicicleteira",
						Chance = 0.3
					},
					{
						Name = "Pot Hotspot",
						Chance = 0.05
					},
					{
						Name = "Krupuk Pagi Pagi",
						Chance = 0.03
					},
					{
						Name = "Beluga Beluga",
						Chance = 0.008
					},
					{
						Name = "Tralaledon",
						Chance = 0.006
					},
					{
						Name = "Anpali Babel",
						Chance = 0.0025
					},
					{
						Name = "Los Primos",
						Chance = 0.002
					},
					{
						Name = "Mastodontico Telepiedone",
						Chance = 0.0015
					}
				},
				Eternal = {
					{
						Name = "Chillin Chilli",
						Chance = 16
					},
					{
						Name = "Crazylone Pizaione",
						Chance = 15
					},
					{
						Name = "Corn Sahur",
						Chance = 15
					},
					{
						Name = "Meowl",
						Chance = 14
					},
					{
						Name = "Strawberry Elephant",
						Chance = 12
					},
					{
						Name = "Dragonfrutina Dolphinita",
						Chance = 10
					},
					{
						Name = "Guerriro Digitale",
						Chance = 8
					},
					{
						Name = "Chicleteira Bicicleteira",
						Chance = 6
					},
					{
						Name = "Pot Hotspot",
						Chance = 2.5
					},
					{
						Name = "Krupuk Pagi Pagi",
						Chance = 0.73
					},
					{
						Name = "Beluga Beluga",
						Chance = 0.6
					},
					{
						Name = "Tralaledon",
						Chance = 0.075
					},
					{
						Name = "Anpali Babel",
						Chance = 0.05
					},
					{
						Name = "Los Primos",
						Chance = 0.02
					},
					{
						Name = "Mastodontico Telepiedone",
						Chance = 0.01
					},
					{
						Name = "Espresso Shockantoni",
						Chance = 0.0075
					},
					{
						Name = "Ketupat Kepat",
						Chance = 0.004
					},
					{
						Name = "Professora 67",
						Chance = 0.002
					},
					{
						Name = "Astro Tim",
						Chance = 0.001
					},
					{
						Name = "Dumbelloni",
						Chance = 0.0005
					}
				},
				["Eternal+"] = {
					{
						Name = "Corn Sahur",
						Chance = 15
					},
					{
						Name = "Meowl",
						Chance = 15
					},
					{
						Name = "Strawberry Elephant",
						Chance = 15
					},
					{
						Name = "Dragonfrutina Dolphinita",
						Chance = 14
					},
					{
						Name = "Guerriro Digitale",
						Chance = 11
					},
					{
						Name = "Chicleteira Bicicleteira",
						Chance = 9
					},
					{
						Name = "Pot Hotspot",
						Chance = 7
					},
					{
						Name = "Krupuk Pagi Pagi",
						Chance = 6
					},
					{
						Name = "Beluga Beluga",
						Chance = 5
					},
					{
						Name = "Tralaledon",
						Chance = 2.4
					},
					{
						Name = "Anpali Babel",
						Chance = 0.4
					},
					{
						Name = "Los Primos",
						Chance = 0.1
					},
					{
						Name = "Mastodontico Telepiedone",
						Chance = 0.055
					},
					{
						Name = "Espresso Shockantoni",
						Chance = 0.02
					},
					{
						Name = "Ketupat Kepat",
						Chance = 0.016
					},
					{
						Name = "Professora 67",
						Chance = 0.005
					},
					{
						Name = "Astro Tim",
						Chance = 0.002
					},
					{
						Name = "Dumbelloni",
						Chance = 0.0012
					},
					{
						Name = "Baba Yaga",
						Chance = 0.0004
					},
					{
						Name = "Don Tiramisotto",
						Chance = 0.0002
					},
					{
						Name = "Kicky",
						Chance = 0.00013
					},
					{
						Name = "Smelloni Papayoni",
						Chance = 5e-05
					},
					{
						Name = "Barbelloni Gymrattoni",
						Chance = 2e-05
					}
				},
				Abyssal = {
					{
						Name = "Strawberry Elephant",
						Chance = 16
					},
					{
						Name = "Dragonfrutina Dolphinita",
						Chance = 16
					},
					{
						Name = "Guerriro Digitale",
						Chance = 14
					},
					{
						Name = "Chicleteira Bicicleteira",
						Chance = 13
					},
					{
						Name = "Pot Hotspot",
						Chance = 12
					},
					{
						Name = "Krupuk Pagi Pagi",
						Chance = 12
					},
					{
						Name = "Beluga Beluga",
						Chance = 11
					},
					{
						Name = "Tralaledon",
						Chance = 4
					},
					{
						Name = "Anpali Babel",
						Chance = 1.3
					},
					{
						Name = "Los Primos",
						Chance = 0.25
					},
					{
						Name = "Mastodontico Telepiedone",
						Chance = 0.15
					},
					{
						Name = "Espresso Shockantoni",
						Chance = 0.15
					},
					{
						Name = "Ketupat Kepat",
						Chance = 0.08
					},
					{
						Name = "Professora 67",
						Chance = 0.04
					},
					{
						Name = "Astro Tim",
						Chance = 0.015
					},
					{
						Name = "Dumbelloni",
						Chance = 0.006
					},
					{
						Name = "Baba Yaga",
						Chance = 0.004
					},
					{
						Name = "Don Tiramisotto",
						Chance = 0.002
					},
					{
						Name = "Kicky",
						Chance = 0.001
					},
					{
						Name = "Smelloni Papayoni",
						Chance = 0.001
					},
					{
						Name = "Barbelloni Gymrattoni",
						Chance = 0.0004
					},
					{
						Name = "Lucky Fella",
						Chance = 0.00025
					},
					{
						Name = "Coinator Baconator",
						Chance = 0.0002
					},
					{
						Name = "Dribbloni Spaghetti",
						Chance = 8e-05
					},
					{
						Name = "Divinello Starblock",
						Chance = 5e-05
					},
					{
						Name = "Pulcino Pistoletti",
						Chance = 2e-05
					}
				},
				["Abyssal+"] = {
					{
						Name = "Dragonfrutina Dolphinita",
						Chance = 16
					},
					{
						Name = "Guerriro Digitale",
						Chance = 15
					},
					{
						Name = "Chicleteira Bicicleteira",
						Chance = 14
					},
					{
						Name = "Pot Hotspot",
						Chance = 13
					},
					{
						Name = "Krupuk Pagi Pagi",
						Chance = 12
					},
					{
						Name = "Beluga Beluga",
						Chance = 11
					},
					{
						Name = "Tralaledon",
						Chance = 8
					},
					{
						Name = "Anpali Babel",
						Chance = 4
					},
					{
						Name = "Los Primos",
						Chance = 2
					},
					{
						Name = "Mastodontico Telepiedone",
						Chance = 1.5
					},
					{
						Name = "Espresso Shockantoni",
						Chance = 1.5
					},
					{
						Name = "Ketupat Kepat",
						Chance = 1.35
					},
					{
						Name = "Professora 67",
						Chance = 0.4
					},
					{
						Name = "Astro Tim",
						Chance = 0.14
					},
					{
						Name = "Dumbelloni",
						Chance = 0.062
					},
					{
						Name = "Baba Yaga",
						Chance = 0.015
					},
					{
						Name = "Don Tiramisotto",
						Chance = 0.0125
					},
					{
						Name = "Kicky",
						Chance = 0.01
					},
					{
						Name = "Smelloni Papayoni",
						Chance = 0.004
					},
					{
						Name = "Barbelloni Gymrattoni",
						Chance = 0.0025
					},
					{
						Name = "Lucky Fella",
						Chance = 0.002
					},
					{
						Name = "Coinator Baconator",
						Chance = 0.001
					},
					{
						Name = "Dribbloni Spaghetti",
						Chance = 0.0005
					},
					{
						Name = "Divinello Starblock",
						Chance = 0.00025
					},
					{
						Name = "Pulcino Pistoletti",
						Chance = 0.00013
					},
					{
						Name = "Cordraculo",
						Chance = 5e-05
					},
					{
						Name = "Harpini Goosini",
						Chance = 2.5e-05
					},
					{
						Name = "Tubafante",
						Chance = 2.25e-05
					},
					{
						Name = "OctoDJ",
						Chance = 1.25e-05
					},
					{
						Name = "Turtinella Melodica",
						Chance = 1e-05
					}
				},
				Cosmic = {
					{
						Name = "Espresso Shockantoni",
						Chance = 16
					},
					{
						Name = "Ketupat Kepat",
						Chance = 15
					},
					{
						Name = "Professora 67",
						Chance = 15
					},
					{
						Name = "Astro Tim",
						Chance = 14
					},
					{
						Name = "Dumbelloni",
						Chance = 12
					},
					{
						Name = "Baba Yaga",
						Chance = 10
					},
					{
						Name = "Don Tiramisotto",
						Chance = 6
					},
					{
						Name = "Kicky",
						Chance = 5
					},
					{
						Name = "Smelloni Papayoni",
						Chance = 4
					},
					{
						Name = "Barbelloni Gymrattoni",
						Chance = 2.85
					},
					{
						Name = "Lucky Fella",
						Chance = 0.05
					},
					{
						Name = "Coinator Baconator",
						Chance = 0.03
					},
					{
						Name = "Dribbloni Spaghetti",
						Chance = 0.02
					},
					{
						Name = "Divinello Starblock",
						Chance = 0.02
					},
					{
						Name = "Pulcino Pistoletti",
						Chance = 0.01
					},
					{
						Name = "Cordraculo",
						Chance = 0.01
					},
					{
						Name = "Harpini Goosini",
						Chance = 0.004
					},
					{
						Name = "Tubafante",
						Chance = 0.004
					},
					{
						Name = "OctoDJ",
						Chance = 0.001
					},
					{
						Name = "Turtinella Melodica",
						Chance = 0.0004
					},
					{
						Name = "Dolla Dolla Bill",
						Chance = 0.0004
					},
					{
						Name = "Los Computerinis",
						Chance = 0.000165
					},
					{
						Name = "Gorillone Formaggioso",
						Chance = 1e-05
					},
					{
						Name = "Hot Dawg",
						Chance = 1e-05
					},
					{
						Name = "Triregnus",
						Chance = 5e-06
					},
					{
						Name = "Rockokoko",
						Chance = 4.7e-06
					},
					{
						Name = "Pinecolo Gangsta",
						Chance = 2e-06
					},
					{
						Name = "Test Test Test Sahur",
						Chance = 1e-06
					},
					{
						Name = "Deer Misterioso",
						Chance = 1e-06
					},
					{
						Name = "Aswang Sahur",
						Chance = 5e-07
					},
					{
						Name = "Moderrino Baninino",
						Chance = 5e-07
					},
					{
						Name = "Moggatron",
						Chance = 2e-07
					},
					{
						Name = "Kerbaros",
						Chance = 1e-07
					}
				},
				Omega = {
					{
						Name = "Lucky Fella",
						Chance = 16
					},
					{
						Name = "Coinator Baconator",
						Chance = 15
					},
					{
						Name = "Dribbloni Spaghetti",
						Chance = 15
					},
					{
						Name = "Divinello Starblock",
						Chance = 14
					},
					{
						Name = "Pulcino Pistoletti",
						Chance = 12
					},
					{
						Name = "Cordraculo",
						Chance = 10
					},
					{
						Name = "Harpini Goosini",
						Chance = 6
					},
					{
						Name = "Tubafante",
						Chance = 4
					},
					{
						Name = "OctoDJ",
						Chance = 3
					},
					{
						Name = "Turtinella Melodica",
						Chance = 2
					},
					{
						Name = "Dolla Dolla Bill",
						Chance = 2
					},
					{
						Name = "Los Computerinis",
						Chance = 0.93
					},
					{
						Name = "Gorillone Formaggioso",
						Chance = 0.02
					},
					{
						Name = "Hot Dawg",
						Chance = 0.02
					},
					{
						Name = "Triregnus",
						Chance = 0.01
					},
					{
						Name = "Rockokoko",
						Chance = 0.01
					},
					{
						Name = "Pinecolo Gangsta",
						Chance = 0.004
					},
					{
						Name = "Test Test Test Sahur",
						Chance = 0.004
					},
					{
						Name = "Deer Misterioso",
						Chance = 0.001
					},
					{
						Name = "Aswang Sahur",
						Chance = 0.0004
					},
					{
						Name = "Moderrino Baninino",
						Chance = 0.0004
					},
					{
						Name = "Moggatron",
						Chance = 0.000165
					},
					{
						Name = "Kerbaros",
						Chance = 1e-05
					},
					{
						Name = "Scorpioni Disco",
						Chance = 1e-05
					},
					{
						Name = "OctoDog",
						Chance = 5e-06
					},
					{
						Name = "Gogo Gaga",
						Chance = 4.7e-06
					},
					{
						Name = "Sumo Frog",
						Chance = 2e-06
					},
					{
						Name = "Imparino",
						Chance = 1e-06
					},
					{
						Name = "Bone Cabe",
						Chance = 1e-06
					},
					{
						Name = "Gangster Sekolah",
						Chance = 5e-07
					},
					{
						Name = "Dancing Cat",
						Chance = 4.4e-07
					},
					{
						Name = "Duck Duck Chessini",
						Chance = 2e-07
					},
					{
						Name = "Tacoledon",
						Chance = 1e-07
					},
					{
						Name = "Meowcaroni",
						Chance = 5e-08
					},
					{
						Name = "Kingston Bass",
						Chance = 1e-08
					}
				},
				["Omega+"] = {
					{
						Name = "Gommolino Leopardino",
						Chance = 4e-06
					},
					{
						Name = "Piangi Piangi Cipollina",
						Chance = 1e-05
					},
					{
						Name = "Click Clack Lampadina",
						Chance = 4e-05
					},
					{
						Name = "Duck Duck Chessini",
						Chance = 0.0008
					},
					{
						Name = "Dancing Cat",
						Chance = 0.007142857143
					},
					{
						Name = "Gangster Sekolah",
						Chance = 0.02857142857
					},
					{
						Name = "Bone Cabe",
						Chance = 0.1428571429
					},
					{
						Name = "Imparino",
						Chance = 0.1503759398
					},
					{
						Name = "Sumo Frog",
						Chance = 0.1690469255
					},
					{
						Name = "Gogo Gaga",
						Chance = 0.1900361391
					},
					{
						Name = "OctoDog",
						Chance = 0.2136314166
					},
					{
						Name = "Scorpioni Disco",
						Chance = 0.2401563322
					},
					{
						Name = "Pinecolo Gangsta",
						Chance = 12.35716598
					},
					{
						Name = "Rockokoko",
						Chance = 12.35716598
					},
					{
						Name = "Gorillone Formaggioso",
						Chance = 12.35716598
					},
					{
						Name = "Hot Dawg",
						Chance = 12.35716598
					},
					{
						Name = "Deer Misterioso",
						Chance = 12.35716598
					},
					{
						Name = "Aswang Sahur",
						Chance = 12.35716598
					},
					{
						Name = "Triregnus",
						Chance = 12.35716598
					},
					{
						Name = "Test Test Test Sahur",
						Chance = 12.35716598
					}
				},
				Apex = {
					{
						Name = "Pok Pok Ragnone",
						Chance = 4e-06
					},
					{
						Name = "Cocomerino Cinghialino",
						Chance = 1e-05
					},
					{
						Name = "Mamma Mia Pellicano",
						Chance = 4e-05
					},
					{
						Name = "Svita Svita Donnola",
						Chance = 0.0003636363636
					},
					{
						Name = "Foca Foca Fragolina",
						Chance = 0.0025
					},
					{
						Name = "Lento Lento Bradipo",
						Chance = 0.01
					},
					{
						Name = "Puff Puff Matitone",
						Chance = 0.05
					},
					{
						Name = "Piranhini Pistacchini",
						Chance = 0.05263157895
					},
					{
						Name = "Burrito Facocerito",
						Chance = 0.06972953891
					},
					{
						Name = "Scarabotta Pagnotta",
						Chance = 0.09238196334
					},
					{
						Name = "Sfrigo Sfrigo Rospone",
						Chance = 0.1223932824
					},
					{
						Name = "Gogo Gaga",
						Chance = 11.06666067
					},
					{
						Name = "Sumo Frog",
						Chance = 11.06666067
					},
					{
						Name = "Scorpioni Disco",
						Chance = 11.06666067
					},
					{
						Name = "OctoDog",
						Chance = 11.06666067
					},
					{
						Name = "Imparino",
						Chance = 11.06666067
					},
					{
						Name = "Dancing Cat",
						Chance = 11.06666067
					},
					{
						Name = "Duck Duck Chessini",
						Chance = 11.06666067
					},
					{
						Name = "Bone Cabe",
						Chance = 11.06666067
					},
					{
						Name = "Gangster Sekolah",
						Chance = 11.06666067
					}
				},
				Paradox = {
					{
						Name = "Re Pulcione",
						Chance = 4e-06
					},
					{
						Name = "DJ Zanzarini",
						Chance = 1e-05
					},
					{
						Name = "Drin Drin Alligatore",
						Chance = 4e-05
					},
					{
						Name = "Narvalino Nachino",
						Chance = 0.0003636363636
					},
					{
						Name = "Mantidella Muffinella",
						Chance = 0.0025
					},
					{
						Name = "Tac Tac Cavalluccio",
						Chance = 0.01
					},
					{
						Name = "Axolottini Maglioncini",
						Chance = 0.05
					},
					{
						Name = "Arietino Radiolino",
						Chance = 0.05263157895
					},
					{
						Name = "Pa Pa Pa Piccione",
						Chance = 0.05916642393
					},
					{
						Name = "Gnocchi Gnocchi Dragone",
						Chance = 0.06651264869
					},
					{
						Name = "Broccolini Bufalini",
						Chance = 0.07477099581
					},
					{
						Name = "Lanternino Lemurino",
						Chance = 0.08405471627
					},
					{
						Name = "Svita Svita Donnola",
						Chance = 4.918880942
					},
					{
						Name = "Foca Foca Fragolina",
						Chance = 4.988506794
					},
					{
						Name = "Lento Lento Bradipo",
						Chance = 5.113658774
					},
					{
						Name = "Puff Puff Matitone",
						Chance = 5.162737704
					},
					{
						Name = "Piranhini Pistacchini",
						Chance = 5.216624028
					},
					{
						Name = "Burrito Facocerito",
						Chance = 5.276295496
					},
					{
						Name = "Scarabotta Pagnotta",
						Chance = 5.343053884
					},
					{
						Name = "Sfrigo Sfrigo Rospone",
						Chance = 5.418683826
					},
					{
						Name = "Duck Duck Chessini",
						Chance = 6.225519476
					},
					{
						Name = "Dancing Cat",
						Chance = 6.255920894
					},
					{
						Name = "Gangster Sekolah",
						Chance = 6.32121737
					},
					{
						Name = "Bone Cabe",
						Chance = 6.393523964
					},
					{
						Name = "Imparino",
						Chance = 6.453283646
					},
					{
						Name = "Sumo Frog",
						Chance = 6.518730846
					},
					{
						Name = "Gogo Gaga",
						Chance = 6.590986402
					},
					{
						Name = "OctoDog",
						Chance = 6.671529866
					},
					{
						Name = "Scorpioni Disco",
						Chance = 6.730792086
					}
				},
				Nexus = {
					{
						Name = "Canguro Torta Nuziale",
						Chance = 4e-06
					},
					{
						Name = "Scimmia Caricona",
						Chance = 1e-05
					},
					{
						Name = "Panda Televisore",
						Chance = 4e-05
					},
					{
						Name = "Gallina Stampantina",
						Chance = 0.0003636363636
					},
					{
						Name = "Dalmata Idrantino",
						Chance = 0.0025
					},
					{
						Name = "Topo Cliccone",
						Chance = 0.01
					},
					{
						Name = "Coniglio Ciabattino",
						Chance = 0.085
					},
					{
						Name = "Cane Palloncino",
						Chance = 0.095
					},
					{
						Name = "Mucca Cartoncina",
						Chance = 0.105
					},
					{
						Name = "Papera Phonona",
						Chance = 0.115
					},
					{
						Name = "Narvalino Nachino",
						Chance = 4.4
					},
					{
						Name = "Mantidella Muffinella",
						Chance = 4.6
					},
					{
						Name = "Tac Tac Cavalluccio",
						Chance = 4.8
					},
					{
						Name = "Axolottini Maglioncini",
						Chance = 5
					},
					{
						Name = "Arietino Radiolino",
						Chance = 5.2
					},
					{
						Name = "Pa Pa Pa Piccione",
						Chance = 5.4
					},
					{
						Name = "Gnocchi Gnocchi Dragone",
						Chance = 5.6
					},
					{
						Name = "Broccolini Bufalini",
						Chance = 5.8
					},
					{
						Name = "Lanternino Lemurino",
						Chance = 6
					},
					{
						Name = "Svita Svita Donnola",
						Chance = 6.2
					},
					{
						Name = "Foca Foca Fragolina",
						Chance = 6.3
					},
					{
						Name = "Lento Lento Bradipo",
						Chance = 6.4
					},
					{
						Name = "Puff Puff Matitone",
						Chance = 6.5
					},
					{
						Name = "Piranhini Pistacchini",
						Chance = 6.6
					},
					{
						Name = "Burrito Facocerito",
						Chance = 6.7
					},
					{
						Name = "Scarabotta Pagnotta",
						Chance = 6.8
					},
					{
						Name = "Sfrigo Sfrigo Rospone",
						Chance = 7.2870823636364
					}
				}
			},
			AllRarities = {
				"Common",
				"Rare",
				"Epic",
				"Legendary",
				"Mythic",
				"Godly",
				"Secret",
				"Rainbow",
				"Hacked",
				"OG",
				"Celestial",
				"Eternal",
				"Eternal+",
				"Abyssal",
				"Abyssal+",
				"Cosmic",
				"Omega",
				"Omega+",
				"Apex",
				"Paradox",
				"Nexus"
			},
			Order = {},
			Index = {
				Common = {},
				Rare = {},
				Legendary = {},
				Epic = {},
				Mythic = {},
				Godly = {},
				Secret = {},
				Divine = {},
				OG = {},
				Exclusive = {},
				Celestial = {},
				Eternal = {},
				Abyssal = {},
				Cosmic = {},
				Omega = {},
				["Omega+"] = {},
				Apex = {},
				Paradox = {},
				Nexus = {},
				Rainbow = {},
				Hacked = {}
			},
			StealProducts = {
				Common = 3571979107,
				Rare = 3571979521,
				Epic = 3572012898,
				Legendary = 3571979381,
				Mythic = 3571979417,
				Godly = 3571979315,
				Secret = 3571979578,
				Divine = 3571979235,
				Hacked = 3577645893,
				OG = 3571979476,
				Celestial = 3581487487
			},
			StealTiers = {
				{
					Tier = 1,
					ProductId = 3571979107,
					MinCPS = 0,
					MinBaseCPS = 0
				},
				{
					Tier = 2,
					ProductId = 3571979521,
					MinCPS = 100,
					MinBaseCPS = 20
				},
				{
					Tier = 3,
					ProductId = 3572012898,
					MinCPS = 500,
					MinBaseCPS = 50
				},
				{
					Tier = 4,
					ProductId = 3571979381,
					MinCPS = 1000,
					MinBaseCPS = 150
				},
				{
					Tier = 5,
					ProductId = 3571979417,
					MinCPS = 5000,
					MinBaseCPS = 300
				},
				{
					Tier = 6,
					ProductId = 3571979315,
					MinCPS = 50000,
					MinBaseCPS = 1000
				},
				{
					Tier = 7,
					ProductId = 3571979578,
					MinCPS = 750000,
					MinBaseCPS = 2500
				},
				{
					Tier = 8,
					ProductId = 3571979235,
					MinCPS = 5000000,
					MinBaseCPS = 9000
				},
				{
					Tier = 9,
					ProductId = 3577645893,
					MinCPS = 75000000,
					MinBaseCPS = 25000
				},
				{
					Tier = 10,
					ProductId = 3571979476,
					MinCPS = 250000000,
					MinBaseCPS = 100000
				},
				{
					Tier = 11,
					ProductId = 3581487487,
					MinCPS = "5, 10",
					MinBaseCPS = 400000
				},
				{
					Tier = 12,
					ProductId = 3591205846,
					MinCPS = "1, 12",
					MinBaseCPS = 1250000
				},
				{
					Tier = 13,
					ProductId = 3591205892,
					MinCPS = "5, 12",
					MinBaseCPS = 3000000
				},
				{
					Tier = 14,
					ProductId = 3591205937,
					MinCPS = "25, 12",
					MinBaseCPS = 7500000
				},
				{
					Tier = 15,
					ProductId = 3591205994,
					MinCPS = "50, 12",
					MinBaseCPS = 10000000
				},
				{
					Tier = 16,
					ProductId = 3591206032,
					MinCPS = "100, 12",
					MinBaseCPS = 13000000
				},
				{
					Tier = 17,
					ProductId = 3591206105,
					MinCPS = "125, 12",
					MinBaseCPS = 17000000
				},
				{
					Tier = 18,
					ProductId = 3591206174,
					MinCPS = "150, 12",
					MinBaseCPS = 20000000
				},
				{
					Tier = 19,
					ProductId = 3591206247,
					MinCPS = "175, 12",
					MinBaseCPS = 25000000
				},
				{
					Tier = 20,
					ProductId = 3591206313,
					MinCPS = "200, 12",
					MinBaseCPS = 29000000
				}
			}
		}
	end)()
	Modules["Data.RebirthData"] = (function()
		return {
			MAX_REBIRTH = 10,
			CachedRequirement = {},
			StairsPerLevel = 2000,
			CachedMultipliers = {},
			MultiplierIncrement = 1,
			BASE_MULTIPLIER = 1,
			RebirthProducts = {
				3571978914,
				3591203521,
				3591204201,
				3591204465,
				3591204541,
				3591204699,
				3591204836,
				3591204978,
				3591205125,
				3591205226
			},
			RebirthPrices = { 99, 129, 149, 179, 199, 219, 239, 249, 279, 299 },
			UNLOCK_GROUP = "RebirthUnlocks",
			PERMANENT_BOOST = "PermanentBoost",
			REWORK_GROUP = "Rebirths"
		}
	end)()
	Modules["Data.SacrificeData"] = (function()
		return {
			Tiers = {
				{ "Carnival", "Heavenly", "Phantom", "Volcano" },
				{ "Zombie Apocalypse", "Bacon", "Alien" },
				{ "Wet", "Virus" },
				{ "Void", "Enchanted" }
			},
			Recipes = {
				Wet = {
					{
						Name = "Tripi Tropi Tropa Tripa",
						Mutation = "Any"
					},
					{
						Name = "Burguro",
						Mutation = "Any"
					},
					{
						Name = "Sigma Boy",
						Mutation = "Any"
					},
					{
						Name = "Bangello",
						Mutation = "Any"
					}
				},
				Bacon = {
					{
						Name = "Chicleteira Bicicleteira",
						Mutation = "Any"
					},
					{
						Name = "Agarrini La Palini",
						Mutation = "Any"
					},
					{
						Name = "Trippi Troppi",
						Mutation = "Any"
					},
					{
						Name = "Strawberry Elephant",
						Mutation = "Any"
					}
				},
				Enchanted = {
					{
						Name = "Guest666",
						Mutation = "Any"
					},
					{
						Name = "Meowl",
						Mutation = "Any"
					},
					{
						Name = "Tripi Tropi Tropa Tripa",
						Mutation = "Any"
					},
					{
						Name = "1x1x1x1",
						Mutation = "Any"
					}
				},
				Void = {
					{
						Name = "Sigma Boy",
						Mutation = "Any"
					},
					{
						Name = "Chef Crabracadabra",
						Mutation = "Any"
					},
					{
						Name = "Octopusini Bluberini",
						Mutation = "Any"
					},
					{
						Name = "Orcalero",
						Mutation = "Any"
					}
				},
				Alien = {
					{
						Name = "Girafa Celeste",
						Mutation = "Any"
					},
					{
						Name = "Guerriro Digitale",
						Mutation = "Any"
					},
					{
						Name = "SWAG SODA",
						Mutation = "Any"
					},
					{
						Name = "Cacto Hipopotamo",
						Mutation = "Any"
					}
				},
				Heavenly = {
					{
						Name = "Anpali Babel",
						Mutation = "Any"
					},
					{
						Name = "Los Primos",
						Mutation = "Any"
					},
					{
						Name = "Mastodontico Telepiedone",
						Mutation = "Any"
					},
					{
						Name = "Espresso Shockantoni",
						Mutation = "Any"
					}
				},
				["Zombie Apocalypse"] = {
					{
						Name = "Espresso Shockantoni",
						Mutation = "Any"
					},
					{
						Name = "Pot Hotspot",
						Mutation = "Any"
					},
					{
						Name = "Burguro",
						Mutation = "Any"
					},
					{
						Name = "Sigma Boy",
						Mutation = "Any"
					}
				},
				Phantom = {
					{
						Name = "Tralaledon",
						Mutation = "Any"
					},
					{
						Name = "Anpali Babel",
						Mutation = "Any"
					},
					{
						Name = "Los Primos",
						Mutation = "Any"
					},
					{
						Name = "Mastodontico Telepiedone",
						Mutation = "Any"
					}
				},
				Carnival = {
					{
						Name = "Tralaledon",
						Mutation = "Any"
					},
					{
						Name = "Anpali Babel",
						Mutation = "Any"
					},
					{
						Name = "Ketupat Kepat",
						Mutation = "Any"
					},
					{
						Name = "Espresso Shockantoni",
						Mutation = "Any"
					}
				},
				Volcano = {
					{
						Name = "Krupuk Pagi Pagi",
						Mutation = "Any"
					},
					{
						Name = "Beluga Beluga",
						Mutation = "Any"
					},
					{
						Name = "Anpali Babel",
						Mutation = "Any"
					},
					{
						Name = "Ketupat Kepat",
						Mutation = "Any"
					}
				},
				Virus = {
					{
						Name = "Elefantucci Bananucci",
						Mutation = "Any"
					},
					{
						Name = "Elefantucci Bananucci",
						Mutation = "Any"
					},
					{
						Name = "John Pork",
						Mutation = "Any"
					},
					{
						Name = "Cacto Hipopotamo",
						Mutation = "Any"
					}
				}
			},
			Rewards = {
				Wet = {
					ImageId = "rbxassetid://114236461797006",
					Title = "FLOOD EVENT",
					Description = "+10:00 MINS"
				},
				Alien = {
					ImageId = "rbxassetid://91694219139969",
					Title = "UFO EVENT",
					Description = "+10:00 MINS"
				},
				Bacon = {
					ImageId = "rbxassetid://132164297384314",
					Title = "BACON EVENT",
					Description = "+10:00 MINS"
				},
				Void = {
					ImageId = "rbxassetid://125440577779194",
					Title = "VOID EVENT",
					Description = "+10:00 MINS"
				},
				Enchanted = {
					ImageId = "rbxassetid://130166509865102",
					Title = "WITCH EVENT",
					Description = "+10:00 MINS"
				},
				Heavenly = {
					ImageId = "rbxassetid://114593626306486",
					Title = "HEAVENLY EVENT",
					Description = "+10:00 MINS"
				},
				Virus = {
					ImageId = "rbxassetid://104414735474903",
					Title = "VIRUS EVENT",
					Description = "+10:00 MINS"
				},
				Phantom = {
					ImageId = "rbxassetid://89181539099955",
					Title = "PHANTOM EVENT",
					Description = "+10:00 MINS"
				},
				Carnival = {
					ImageId = "rbxassetid://97912120222311",
					Title = "Carnival EVENT",
					Description = "+10:00 MINS"
				},
				["Zombie Apocalypse"] = {
					ImageId = "rbxassetid://110137769370852",
					Title = "Zombie Apocalypse",
					Description = "+10:00 MINS"
				},
				Volcano = {
					ImageId = "rbxassetid://82787036015199",
					Title = "Volcano",
					Description = "+10:00 MINS"
				}
			},
			DisplayLabels = {
				Wet = {
					MutationChance = "10% chance to get a 'Wet' lucky block!",
					BrainrotChance = ""
				},
				Bacon = {
					MutationChance = "6% chance to get a 'Bacon' lucky block!",
					BrainrotChance = ""
				},
				Enchanted = {
					MutationChance = "18% chance to get a 'Enchanted' lucky block!",
					BrainrotChance = ""
				},
				Alien = {
					MutationChance = "10% chance to get a 'Alien' lucky block!",
					BrainrotChance = ""
				},
				Heavenly = {
					MutationChance = "3% chance to get a 'Heavenly' lucky block!",
					BrainrotChance = ""
				},
				Phantom = {
					MutationChance = "3% chance to get a 'Phantom' lucky block!",
					BrainrotChance = ""
				},
				Void = {
					MutationChance = "8% chance to get a 'Void' lucky block!",
					BrainrotChance = ""
				},
				Virus = {
					MutationChance = "8% chance to get a 'Virus' lucky block!",
					BrainrotChance = ""
				},
				Volcano = {
					MutationChance = "3% chance to get a 'Volcanic' lucky block!",
					BrainrotChance = ""
				},
				Carnival = {
					MutationChance = "3% chance to get a 'Carnival' lucky block!",
					BrainrotChance = ""
				},
				["Zombie Apocalypse"] = {
					MutationChance = "4% chance to get a 'Zombie' lucky block!",
					BrainrotChance = ""
				}
			},
			ColoredParts = {
				Heavenly = {
					Color = Color3.fromRGB(166, 151, 103),
					Icon = "rbxassetid://71415872965770"
				},
				Alien = {
					Color = Color3.fromRGB(59, 98, 181),
					Icon = "rbxassetid://130233388559569"
				},
				Enchanted = {
					Color = Color3.fromRGB(94, 167, 111),
					Icon = "rbxassetid://123358210086901"
				},
				Void = {
					Color = Color3.fromRGB(144, 33, 255),
					Icon = "rbxassetid://133685972029122"
				},
				Phantom = {
					Color = Color3.fromRGB(113, 166, 102),
					Icon = "rbxassetid://101689222190339"
				},
				Wet = {
					Color = Color3.fromRGB(88, 213, 220),
					Icon = "rbxassetid://115218894315544"
				},
				Bacon = {
					Color = Color3.fromHex("#a87644"),
					Icon = "rbxassetid://108280271882625"
				},
				Virus = {
					Color = Color3.fromRGB(70, 168, 55),
					Icon = "rbxassetid://126225973227212"
				},
				Volcano = {
					Color = Color3.fromRGB(166, 125, 105),
					Icon = "rbxassetid://113806663391044"
				},
				Carnival = {
					Color = Color3.fromRGB(207, 65, 65),
					Icon = "rbxassetid://97142035143790"
				},
				["Zombie Apocalypse"] = {
					Color = Color3.fromRGB(55, 91, 31),
					Icon = "rbxassetid://119217116402814"
				}
			},
			Products = {
				Heavenly = 3603042799,
				Alien = 3603042887,
				Enchanted = 3603059396,
				Void = 3603059434,
				Phantom = 3603042932,
				Wet = 3603042827,
				Bacon = 3603042859,
				Virus = 3603059325,
				Volcano = 3603059584,
				Carnival = 3603782633,
				["Zombie Apocalypse"] = 3605205298
			},
			PromotedRecipes = {
				CosmicTrio = {
					Title = "COSMIC FUSION",
					Inputs = {
						{
							Rarity = "Cosmic",
							Count = 3
						}
					},
					Output = {
						Type = "Brainrot",
						Name = "Tricerabob"
					}
				}
			}
		}
	end)()
	Modules["Data.SacrificeTrigger"] = (function()
		return {}
	end)()
	Modules["Data.ServerMessages"] = (function()
		return {
			["30M"] = {
				Title = "KICK BATTLES ARE HERE!",
				Description = "Challenge your rivals and friends to a kick battle using the left panel of the screen!\nCollect brainrots that are added to a pool and rewarded to the player got the best brainrots!\nThank you for playing!"
			},
			["12SP"] = {
				Title = "INVENTORY CAP NOTICE",
				Description = "Starting next week, inventories will be capped at 1000 brainrots! You have 1 week to prepare and get below 1000. Players over the limit will not be able to kick until they make room. Thank you for playing!"
			}
		}
	end)()
	Modules["Data.SlotUpgradesData"] = (function()
		return {
			CachedPrices = {
				5000000,
				25000000,
				75000000,
				100000000,
				250000000,
				750000000,
				1000000000,
				2000000000,
				5000000000,
				10000000000,
				25000000000,
				50000000000,
				100000000000,
				200000000000,
				500000000000,
				1000000000000,
				5000000000000,
				10000000000000,
				25000000000000,
				50000000000000
			}
		}
	end)()
	Modules["Data.SpeedData"] = (function()
		return {
			cachedSpeeds = {},
			cachedCosts = {},
			LOBBY_SPEED = 22,
			BASE_SPEED = 13,
			FREE_LEVELS = 4,
			SPEED_INCREMENT = 1,
			BASE_COST = 50
		}
	end)()
	Modules["Data.Tags"] = (function()
		return {
			Entity = "Entity",
			PlacedPart = "PlacedPart",
			CustomPrompt = "CustomPrompt",
			DropShadow = "DropShadow",
			_CP = "_CP",
			ProductButton = "ProductButton",
			GamepassButton = "GamepassButton",
			PaidRandomItem = "PaidRandomItem",
			IcePart = "IcePart",
			PlotOwnerPart = "PlotOwnerPart",
			CoinMultiPart = "CoinMultiPart",
			FloorPart = "Floor",
			Button = "Button",
			Frame = "Frame",
			EntityGui = "EntityGui",
			ExitButton = "ExitButton",
			Guard = "Guard",
			NPCClass = "NPCClass",
			ModelClass = "ModelClass",
			EntityTool = "EntityTool",
			LuckyBlockTool = "LuckyBlockTool",
			SquatTool = "SquatTool",
			CandyTool = "CandyTool",
			PotionTool = "PotionTool"
		}
	end)()
	Modules["Data.TestingList"] = (function()
		return {
			UpdateId = "2026-11-21",
			Title = "Thanksgiving update (Saturday 21 Nov)",
			Items = {
				{
					Id = "feast",
					Title = "The Great Feast",
					How = "Give your cooked meals to Tacchino (Give Food): they go on your plate at the table, your name over your chair. Every 30 minutes the Feast opens for 2 minutes: press the orange EAT! button, you sit and eat your whole plate, every dish gives a reward (two 2x Luck potions become a 4x). SET IT UP opens it now.",
					Setup = {
						Kind = "Command",
						Command = "FeastNow 0"
					}
				},
				{
					Id = "harvest",
					Title = "Harvest, ovens and dishes",
					How = "Kick blocks: food drops and stacks on your head. Bring it back and cook it at the oven next to Tacchino in the middle. Nothing should get stuck or lost."
				},
				{
					Id = "turkey-boss",
					Title = "Turkey Boss (Tacchinone Furioso)",
					How = "Your weight becomes a bow. Fight the turkey and his parachuting minions. Is it fun, fair and clear what to do? SET IT UP starts it just for you.",
					Setup = {
						Kind = "Command",
						Command = "TurkeyBossFor ME"
					}
				},
				{
					Id = "launch-film",
					Title = "The Feast launch film",
					How = "About a minute long. Watch it start to end: does it play smoothly and look right? SET IT UP plays it just for you.",
					Setup = {
						Kind = "Command",
						Command = "FeastArrivalFor ME"
					}
				},
				{
					Id = "harvest-pass",
					Title = "Harvest Pass",
					How = "Talk to the turkey at the hub, open the pass, earn XP and claim tiers. Rewards should arrive. SET IT UP gives you 5000 XP.",
					Setup = {
						Kind = "Command",
						Command = "AddXP ME 5000"
					}
				},
				{
					Id = "limited-stands",
					Title = "Thanksgiving limited stands",
					How = "The 3 stands in the lobby show the new Thanksgiving brainrots. Look at them and press buy: the prompt should open (DON'T buy, they're testing products)."
				},
				{
					Id = "aa-timer",
					Title = "Admin Abuse timer",
					How = "Press ESC: 'ADMIN ABUSE IN ...' shows at the top of the screen with a chime and counts down, then fades 10 seconds after you close the menu."
				},
				{
					Id = "cheap-rebirths",
					Title = "Cheaper first rebirths",
					How = "Rebirth 1 costs 3 kick mastery, Rebirth 2 costs 5, Rebirth 3 costs 10, Rebirth 4 costs 25. SET IT UP gives you 25 mastery.",
					Setup = {
						Kind = "Command",
						Command = "AddKickMastery ME 25"
					}
				},
				{
					Id = "rebirth-hint",
					Title = "Rebirth hint",
					How = "When you can rebirth, a gold ring and a bubble point at the Rebirth button. SET IT UP turns it on for you at any rebirth level.",
					Setup = {
						Kind = "Switch",
						Switch = "Rebirth hint"
					}
				},
				{
					Id = "held-label",
					Title = "Held brainrot shows its label",
					How = "Hold a brainrot, put it away, walk far away, take it out again: its name and CP/s should show above it. SET IT UP gives you a brainrot.",
					Setup = {
						Kind = "Command",
						Command = "GiveBrainrot ME \"Noobini Pizzanini\""
					}
				},
				{
					Id = "w1-easier",
					Title = "World 1 is easier",
					How = "World 1 brainrots earn about 3x more (Common to Mythic), and level-ups cost more to match. Does World 1 feel faster but not too easy?"
				},
				{
					Id = "weights",
					Title = "New weight prices",
					How = "Check the weight shop: early weights (Wooden to Planet) are cheaper for their power, the top ones (Big Jupiter and up) cost a lot more."
				}
			}
		}
	end)()
	Modules["Data.TimedUpgradesData"] = (function()
		return {
			Index = {
				Speed = {
					Description = "Makes you player run faster!",
					Image = "rbxassetid://136841894596828"
				},
				Cash = {
					MultiplierName = "Cash",
					Description = "Makes you earn more cash!",
					Image = "rbxassetid://136230782614378"
				},
				mutation = {
					MultiplierName = "Mutation Luck",
					Description = "Give you better mutation luck!",
					Image = "rbxassetid://133824459739024"
				},
				weight_speed = {
					MultiplierName = "Lift Speed",
					Description = "Faster lift speed!",
					Image = "rbxassetid://102337170718354"
				},
				kick_power = {
					MultiplierName = "Kick Power",
					Description = "Stronger kick power!",
					Image = "rbxassetid://135296567981241"
				},
				kick_speed = {
					MultiplierName = "Kick Speed",
					Description = "Faster kick speed!",
					Image = "rbxassetid://137373210970097"
				},
				brainrot_luck = {
					MultiplierName = "Brainrot Luck",
					Description = "Give you better brainrot luck!",
					Image = "rbxassetid://133824459739024"
				},
				run_speed = {
					MultiplierName = "Run Speed",
					Description = "Faster run speed!",
					Image = "rbxassetid://137373210970097"
				},
				block_multi = {
					MultiplierName = "Lucky Blocks",
					Description = "More lucky blocks per kick!",
					Image = "rbxassetid://126958448946092"
				},
				tsunami_speed = {
					MultiplierName = "Tsunami Speed",
					Description = "Slower tsunami!",
					Image = "rbxassetid://137481788713824"
				}
			}
		}
	end)()
	Modules["Data.TraitData"] = (function()
		return {
			ATTRIBUTE = "Traits",
			Traits = {
				Surf = {
					Order = 1,
					Image = "rbxassetid://95495905441991",
					Color = Color3.fromRGB(42, 167, 232),
					FromMutation = "Surf"
				},
				Alpine = {
					Order = 2,
					Image = "rbxassetid://94007048611881",
					Color = Color3.fromRGB(120, 205, 255)
				},
				SantaHat = {
					Order = 3,
					Image = "rbxassetid://123201252991956",
					Color = Color3.fromRGB(214, 36, 42)
				}
			}
		}
	end)()
	Modules["Data.TsunamiMinigameData"] = (function()
		return {
			Attribute = "TsunamiMinigameEnd",
			DefaultDuration = 300,
			EpisodeAttribute = "ZombieHordeEnd",
			CutsceneTime = 4,
			HordeCutsceneTime = 6,
			FirstHatch = 2,
			BlockInterval = 2.5,
			WaitTime = 20,
			RunSpeed = 60,
			RunTime = NumberRange.new(6, 20),
			LagBuffer = 1,
			CatchReach = 4,
			WaveSpeed = 0.65,
			ClickBoost = 0.1,
			MaxBoost = 0.6,
			BoostDecay = 0.35,
			RunEase = 0.5,
			KickerLead = NumberRange.new(0.04, 0.1),
			LaneWidth = 45,
			ReferenceShare = 1.1,
			CatchShare = NumberRange.new(0.3, 0.75),
			BestCatchShare = 0.88,
			MinStart = 20,
			BestLuck = 3,
			FakeNames = {
				"xXKickMasterXx",
				"BlockBoi2012",
				"NoobKicker",
				"LuckyLegs",
				"SpeedyToes",
				"KickLord_99",
				"BrainrotHunter",
				"TsunamiDodger",
				"OofKick",
				"ProKicker777",
				"BigFootBob",
				"SneakySneaker",
				"CoolKid_Kicks",
				"BlockSmasher",
				"RunningRiley",
				"FastFeetFinn",
				"TheKickening",
				"KickItKaren"
			},
			NameWords = {
				"Shadow",
				"Pixel",
				"Noob",
				"Epic",
				"Cool",
				"Dark",
				"Super",
				"Mega",
				"Ultra",
				"Lil",
				"Big",
				"Sir",
				"Captain",
				"Ninja",
				"Dragon",
				"Wolf",
				"Fox",
				"Panda",
				"Bacon",
				"Pizza",
				"Taco",
				"Cookie",
				"Blox",
				"Robo",
				"Toxic",
				"Frost",
				"Blaze",
				"Storm",
				"Ghost",
				"Lucky",
				"Sneaky",
				"Crazy",
				"Silly",
				"Golden",
				"Crystal",
				"Turbo",
				"Hyper",
				"Moon",
				"Star",
				"Cyber",
				"Fluffy",
				"Spooky",
				"Derpy",
				"Mr",
				"Its",
				"Real",
				"Not",
				"Only",
				"Baby",
				"Angry"
			},
			NameNouns = {
				"Gamer",
				"Kid",
				"Boy",
				"Girl",
				"Master",
				"King",
				"Queen",
				"Lord",
				"Hunter",
				"Slayer",
				"Builder",
				"Player",
				"Runner",
				"Kicker",
				"Legend",
				"Warrior",
				"Knight",
				"Wizard",
				"Beast",
				"Dude",
				"Bro",
				"Cat",
				"Dog",
				"Bear",
				"Shark",
				"Bunny",
				"Potato",
				"Noodle",
				"Pro",
				"Boss",
				"Chief",
				"Toast",
				"Duck",
				"Frog"
			}
		}
	end)()
	Modules["Data.Types"] = (function()
		return {}
	end)()
	Modules["Data.ValidShops"] = (function()
		return { "WeightShop", "CupShop", "KickStyles", "MeteorShop" }
	end)()
	Modules["Data.WeatherData"] = (function()
		return {
			ValidEvents = {
				"Disco",
				"Void",
				"Virus",
				"Wet",
				"Alien",
				"Bacon",
				"Enchanted",
				"Phantom",
				"Fire",
				"Volcano",
				"Gym",
				"Heavenly",
				"Carnival",
				"Zombie Apocalypse",
				"Jungle",
				"MutationPortal",
				"Super Gym",
				"Frozen",
				"LightningEvent",
				"Wandering Trader",
				"LuckCircles",
				"MightyChest",
				"MultiplierReactor",
				"Pinata",
				"LuckMachine",
				"LiftMachine",
				"Candy",
				"Fall",
				"James's Gym",
				"Miki's Gym",
				"Shon's Gym",
				"SpookyHouse",
				"Nightfall",
				"LuckCauldron",
				"GraveyardGym",
				"HauntedGate",
				"SpookyStorm",
				"SpookyRings",
				"BatPinata",
				"PumpkinPeddler",
				"HauntedPortal",
				"MightyPumpkin",
				"LuckyPie",
				"HayBaleGym",
				"TurkeyGate",
				"GobbleStorm",
				"HarvestRings",
				"TurkeyPinata",
				"TurkeyTrader",
				"HarvestPortal",
				"MightyCornucopia",
				"LuckyCocoa",
				"GingerbreadGym",
				"NutcrackerGate",
				"SnowStorm",
				"WreathRings",
				"ReindeerPinata",
				"ElfTrader",
				"CandyCanePortal",
				"MightyPresent",
				"Harvest Moon",
				"HauntedVisits",
				"Thanksgiving Disco",
				"Winter Disco",
				"Avalanche",
				"Aurora Night"
			},
			FIXED_TIMES = {
				TrainingTime = 305.8
			}
		}
	end)()
	Modules["Data.WeightsData"] = (function()
		return {
			Weights = {
				["Wooden Stick"] = {
					PPS = 4,
					Rarity = "Common",
					Weight = 5,
					Cost = 0,
					Image = "rbxassetid://93026554403002"
				},
				["Bone Barbell"] = {
					PPS = 12,
					Rarity = "Rare",
					Cost = 7500,
					Weight = 10,
					Product = 3572000164,
					Image = "rbxassetid://126331976759800"
				},
				["Stone Block"] = {
					PPS = 30,
					Rarity = "Epic",
					Cost = 75000,
					Weight = 45,
					Product = 3572000339,
					Image = "rbxassetid://90647205545226"
				},
				["Copper Plate"] = {
					PPS = 120,
					Rarity = "Legendary",
					Cost = 500000,
					Weight = 135,
					Product = 3572000431,
					Image = "rbxassetid://116050030239698"
				},
				["Iron Plate"] = {
					PPS = 400,
					Rarity = "Mythic",
					Cost = 5000000,
					Weight = 225,
					Product = 3572000515,
					Image = "rbxassetid://136247807607088"
				},
				["Ice Barbell"] = {
					PPS = 1100,
					Rarity = "Godly",
					Cost = 100000000,
					Weight = 450,
					Product = 3572000611,
					Image = "rbxassetid://99724381915162"
				},
				["Donut Barbell"] = {
					PPS = 3000,
					Rarity = "Secret",
					Cost = 2000000000,
					Weight = 900,
					Product = 3572000753,
					Image = "rbxassetid://108720951519836"
				},
				["Golden Barbell"] = {
					PPS = 7500,
					Rarity = "Divine",
					Cost = 35000000000,
					Weight = 1800,
					Product = 3572000871,
					Image = "rbxassetid://116328669812442"
				},
				["Heaven Plate"] = {
					PPS = 20000,
					Rarity = "Rainbow",
					Cost = 600000000000,
					Weight = 4500,
					Product = 3572001040,
					Image = "rbxassetid://129255792866023"
				},
				["Mega Golden Barbell"] = {
					PPS = 50000,
					Rarity = "Hacked",
					Cost = 10000000000000,
					Weight = 9000,
					Product = 3572001119,
					Image = "rbxassetid://115807794882155"
				},
				["Neon Pulse"] = {
					PPS = 150000,
					Rarity = "Demon",
					Cost = 170000000000000,
					Weight = 22500,
					Product = 3572001257,
					Image = "rbxassetid://97519333822789"
				},
				["Giant Gold Star Barbell"] = {
					PPS = 400000,
					Rarity = "OG",
					Cost = "3e15",
					Weight = 99999,
					Product = 3572001425,
					Image = "rbxassetid://137920295864847"
				},
				["Emerald Barbell"] = {
					PPS = 1200000,
					Rarity = "Celestial",
					Cost = "5e16",
					Weight = 425000,
					Product = 3589026514,
					Image = "rbxassetid://71538655708733"
				},
				["Planet Barbell"] = {
					PPS = 3000000,
					Rarity = "Eternal",
					Cost = "1e18",
					Weight = "a lot of",
					Product = 3603020187,
					Image = "rbxassetid://115896421134609"
				},
				["Big Jupiter"] = {
					PPS = 5000000,
					Rarity = "Eternal",
					Cost = "5e19",
					Weight = "Its small, but REALLY heavy",
					Product = 3605697370,
					Image = "rbxassetid://138782162791193"
				},
				["Black Hole Barbell"] = {
					PPS = 30000000,
					Rarity = "Abyssal",
					Cost = "2.5e22",
					Weight = "\240\159\164\175",
					Product = 3610470055,
					Image = "rbxassetid://134308101097280"
				},
				["Cosmic Barbell"] = {
					PPS = 75000000,
					Rarity = "Cosmic",
					Cost = "5e23",
					Weight = "???",
					Product = 3711422761,
					Image = "rbxassetid://72392827467825"
				},
				["Elephant Plate"] = {
					PPS = 135000000,
					Rarity = "Omega",
					Cost = "5e26",
					Weight = "???",
					Product = 3714906250,
					Image = "rbxassetid://131467963255908"
				},
				["Lucky Block Barbell"] = {
					PPS = 500000000,
					Rarity = "Apex",
					Cost = "1e29",
					Weight = "\226\153\190\239\184\143",
					Product = 3724826287,
					Image = "rbxassetid://126627966305775"
				},
				["Tsunami Barbell"] = {
					PPS = 1250000000,
					Rarity = "Paradox",
					Cost = "5e30",
					Weight = "\240\159\140\138",
					Product = 3737291683,
					Image = "rbxassetid://122160938524692"
				}
			},
			Animations = {
				Default = "SquatBarbell",
				["Iron Plate"] = "SquatHold",
				["Copper Plate"] = "SquatHold",
				["Stone Block"] = "SquatHold",
				["Big Jupiter"] = "SquatHold"
			}
		}
	end)()
	Modules["Data.WheelData"] = (function()
		return {
			Rewards = {
				{
					Name = "Rainbow Lucky Block",
					Type = "Entity",
					Value = "Rainbow",
					Chance = 0.5
				},
				{
					Name = "+5 Speed [Perm]",
					Type = "Speed",
					Value = 5,
					Chance = 0.5
				},
				{
					Name = "x2 Mutation Luck",
					Type = "Upgrade",
					Subtype = "kick_speed",
					Value = 2,
					Duration = 600,
					Chance = 5
				},
				{
					Name = "x1.5 Kick Speed",
					Type = "Upgrade",
					Subtype = "kick_speed",
					Value = 1.5,
					Duration = 300,
					Chance = 7
				},
				{
					Name = "Cash Product",
					Type = "Cash",
					Value = 200000,
					Chance = 31
				},
				{
					Name = "Cash Product",
					Type = "Cash",
					Value = 50000,
					Chance = 56
				}
			},
			WheelOrder = { 1, 2, 3, 4, 5, 6 }
		}
	end)()
	Modules["Data.WorldData"] = (function()
		return {
			Requirements = { 0, 2000000000 },
			AscensionRequirements = {},
			Info = {
				{
					Name = "World 1",
					Image = "rbxassetid://120036901550176",
					Requirement = "Starting map of 'Kick a Lucky Block'"
				},
				{
					Name = "World 2",
					Image = "rbxassetid://117976414384747",
					Requirement = "Requires 2B+ Kick Power"
				}
			}
		}
	end)()
	Modules["PlaceData.ChasersData"] = (function()
		return {
			Data = {}
		}
	end)()
	Modules["PlaceData.ChasersData.Avalanche"] = (function()
		return nil
	end)()
	Modules["PlaceData.ChasersData.Default"] = (function()
		return nil
	end)()
	Modules["PlaceData.ChasersData.Default.Data"] = (function()
		return {
			Common = {
				CameraDistance = 120
			},
			Rare = {
				CameraDistance = 120
			},
			Epic = {
				CameraDistance = 120
			},
			Legendary = {
				CameraDistance = 120
			},
			Mythic = {
				CameraDistance = 120
			},
			Godly = {
				CameraDistance = 120
			},
			Secret = {
				CameraDistance = 120
			},
			Rainbow = {
				CameraDistance = 120
			},
			Hacked = {
				CameraDistance = 120
			},
			OG = {
				CameraDistance = 120
			},
			Celestial = {
				CameraDistance = 120
			}
		}
	end)()
	Modules["PlaceData.ChasersData.Tornado"] = (function()
		return nil
	end)()
	Modules["PlaceData.KickData"] = (function()
		return {
			cachedDistances = {},
			cachedCosts = {},
			BASE_DISTANCE = 75,
			DISTANCE_INCREMENT = 1,
			BASE_COST = 50,
			MIN_DISTANCE = 30,
			MAX_DISTANCE = 3907,
			MIN_SPEED = 12,
			MAX_SPEED = 550
		}
	end)()
	Modules["PlaceData.WaveData"] = (function()
		return {
			Data = {
				Common = {
					Speed = 11,
					Distance = 135
				},
				Rare = {
					Speed = 18,
					Distance = 305
				},
				Epic = {
					Speed = 32,
					Distance = 545
				},
				Legendary = {
					Speed = 45,
					Distance = 820
				},
				Mythic = {
					Speed = 55,
					Distance = 1140
				},
				Godly = {
					Speed = 68,
					Distance = 1487
				},
				Secret = {
					Speed = 80,
					Distance = 1866
				},
				Rainbow = {
					Speed = 90,
					Distance = 2301
				},
				Hacked = {
					Speed = 100,
					Distance = 2781
				},
				OG = {
					Speed = 110,
					Distance = 3241
				},
				Celestial = {
					Speed = 120,
					Distance = 3941
				}
			}
		}
	end)()
	Modules["PlaceData.XmasPortalData"] = (function()
		return {
			GOAL = 300
		}
	end)()

	GameData.Rebirth = Modules["Data.RebirthData"]
	GameData.Weights = Modules["Data.WeightsData"]
	GameData.Speed = Modules["Data.SpeedData"]
	GameData.Kick = Modules["PlaceData.KickData"]
	GameData.Wave = Modules["PlaceData.WaveData"]
	GameData.World = Modules["Data.WorldData"]
	GameData.Entities = Modules["Data.EntitiesData"]
	GameData.Rarity = Modules["Data.RarityData"]
	GameData.Tags = Modules["Data.Tags"]
	GameData.Attributes = Modules["Data.Attributes"]
	GameData.RarityOrder = {}
	for _, rarity in ipairs(GameData.Rarity.AllRarities) do
		table.insert(GameData.RarityOrder, rarity)
	end
	GameData.WeightOrder = {}
	for name in pairs(GameData.Weights.Weights) do
		table.insert(GameData.WeightOrder, name)
	end
	table.sort(GameData.WeightOrder, function(a, b)
		local costA = tonumber(GameData.Weights.Weights[a].Cost) or math.huge
		local costB = tonumber(GameData.Weights.Weights[b].Cost) or math.huge
		if costA ~= costB then
			return costA < costB
		end
		return a < b
	end)
	GameData.Paths = {
		KickReady = "Workspace.Areas.KickReady",
		CollectZone = "Workspace.Zones.CollectZone",
		WeightShop = "Workspace.Shops.WeightShop.TouchPart",
		SpeedShop = "Workspace.Shops.SpeedShop.TouchPart",
		WeightGuy = "Workspace.NPCs.WeightGuy",
		Plots = "Workspace.Plots",
		PlotSlots = "Plot.Slots.SlotN",
		PlotButtons = "Plot.Buttons.SlotN",
		Network = "ReplicatedStorage.Shared.Packages.Network",
	}
	GameData.PlayerAttributeNames = { TutorialStep = "TutorialStep", InGame = "InGame", KickPowerGoal = "KickPowerGoal", LastEquipBest = "LEB" }
	GameData.Progression = {
		Tutorial = {
			Attribute = "TutorialStep",
			Remote = "rev_TutorialStep",
			TotalSteps = 17,
			Rule = "d",
			Steps = {
				[1] = { Required = "Wait for the welcome text", Completion = "Timer of 4 seconds" },
				[2] = { Required = "Enter workspace.Areas.KickReady", Completion = "ZoneController.Zone equals KickReady" },
				[3] = { Required = "Press the kick button", Completion = "KickMinigameUI.InMinigame" },
				[4] = { Required = "Kick", Completion = "GameHandler.InGame" },
				[5] = { Required = "Survive the tsunami and collect", Completion = "GameHandler.GotResult true, false returns to step 2" },
				[6] = { Required = "Equip a brainrot tool", Completion = "Character holds a tool tagged EntityTool" },
				[7] = { Required = "Place the brainrot in Slot5", Completion = "PlacedVisualizer.BrainrotPlaced" },
				[8] = { Required = "Collect cash until the upgrade is affordable", Completion = "ClientBalanceService.Balance at least the upgrade cost" },
				[9] = { Required = "Buy a brainrot upgrade", Completion = "Upgrade button activated" },
				[10] = { Required = "Go to the weight shop", Completion = "WeightServiceClient.Owned contains Wooden Stick or touch workspace.Shops.WeightShop.TouchPart" },
				[11] = { Required = "Talk to the weight shop guy", Completion = "WeightServiceClient.Owned contains Wooden Stick or WeightUI visible" },
				[12] = { Required = "Buy a Wooden Stick", Completion = "WeightServiceClient.Owned contains Wooden Stick" },
				[13] = { Required = "Hold the lifting tool", Completion = "Tool tagged SquatTool is in the character" },
				[14] = { Required = "Reach the kick power goal while lifting", Completion = "KickServiceClient.Level at least the KickPowerGoal attribute, default 100" },
				[15] = { Required = "Go to the speed shop", Completion = "SpeedUpgrades frame visible" },
				[16] = { Required = "Buy speed upgrades", Completion = "SpeedServiceClient.Level at least 5" },
				[17] = { Required = "Return to the kick area", Completion = "ZoneController.Zone equals KickReady" },
			},
		},
		BattlePass = { Remote = "ref_BattlePassAttemptClaim", Rule = "d", Condition = "Tier reached, state Enabled and CanClaim true" },
		FreeGift = { Remotes = { "rev_CheckFree", "rev_ClaimFree" }, Rule = "a", Condition = "CheckFree reply is false" },
		AdventCalendar = { Remote = "rev_AdventCalendarClaim", Rule = "d", Status = "unverified" },
	}
	GameData.Inferred = {
		TutorialStepActions = {
			[2] = { Kick = true }, [3] = { Kick = true }, [4] = { Kick = true }, [5] = { Kick = true },
			[6] = { Place = true }, [7] = { Place = true }, [8] = { Collect = true }, [9] = { Upgrade = true },
			[10] = { BuyWeights = true }, [11] = { BuyWeights = true }, [12] = { BuyWeights = true },
			[13] = { Train = true }, [14] = { Train = true }, [15] = { Speed = true }, [16] = { Speed = true },
			[17] = { Kick = true },
		},
		PlacedModelAttributes = { "ID", "Level", "Coins" },
	}
	GameData.Formulas = {
		SpeedCostForLevel = function(level)
			local over = level - GameData.Speed.FREE_LEVELS
			if over <= 0 then
				return 0
			end
			return tonumber(GameData.Speed.BASE_COST) * 1.45 ^ (over - 1)
		end,
		KickCostForLevel = function(level)
			if level == 0 then
				return 0
			end
			return tonumber(GameData.Kick.BASE_COST) * 1.2 ^ (level - 1)
		end,
		KickDistanceForLevel = function(level)
			local exponent
			if level <= 80000000 then
				exponent = 0.215
			elseif level <= 3831966715 then
				exponent = (80000000 / level) ^ 0.03 * 0.215
			else
				exponent = (3831966715 / level) ^ (-0.007059) * 0.19143815835186814
			end
			return 60 * level ^ exponent
		end,
		RebirthKickRequirement = function(target)
			local config = Modules["Data.LiveOps.Defaults.Rebirths"]
			local curve = tonumber(config.CurveFrom)
			local step = tonumber(config.StepAfter)
			if curve and step and step > 0 and curve < target then
				return 10 ^ (curve + 2) * step ^ (target - curve)
			end
			return 10 ^ (target + 2)
		end,
		RebirthMasteryCost = function(target)
			local costs = Modules["Data.LiveOps.Defaults.Rebirths"].MasteryCosts
			local value = tonumber(costs and (costs[target] or costs[tostring(target)]))
			if not value or value <= 0 then
				return 0
			end
			return math.floor(value)
		end,
		RebirthMultiplier = function(level)
			return GameData.Rebirth.BASE_MULTIPLIER + GameData.Rebirth.MultiplierIncrement * level
		end,
		RebirthDamageRequirement = function(level)
			return GameData.Rebirth.StairsPerLevel * level
		end,
	}
	GameData.RemoteSchema = {
		KickEvent = { name = "ref_KickEvent", path = "ReplicatedStorage.Shared.Packages.Network.ref_KickEvent", kind = "RemoteFunction", params = { { name = "scale", type = "number", values = { 0.9297136906534433, 0.9136810787022114, 0.645012304186821 } }, { name = "percent", type = "number", values = { 1 } }, { name = "serverTime", type = "number", values = {} }, { name = "sleigh", type = "boolean", values = { false, true } } }, minInterval = 20, status = "partially verified" },
		KickCollect = { name = "rev_KickCollect", path = "ReplicatedStorage.Shared.Packages.Network.rev_KickCollect", kind = "RemoteEvent", params = {  }, minInterval = 1, status = "verified" },
		S_Interact = { name = "rev_S_Interact", path = "ReplicatedStorage.Shared.Packages.Network.rev_S_Interact", kind = "RemoteEvent", params = { { name = "slot", type = "number", values = {} } }, minInterval = 2, status = "verified" },
		B_Collect = { name = "rev_B_Collect", path = "ReplicatedStorage.Shared.Packages.Network.rev_B_Collect", kind = "RemoteEvent", params = { { name = "slot", type = "number", values = {} } }, minInterval = 1, status = "verified" },
		B_Upgrade = { name = "rev_B_Upgrade", path = "ReplicatedStorage.Shared.Packages.Network.rev_B_Upgrade", kind = "RemoteEvent", params = { { name = "slot", type = "number", values = {} } }, minInterval = 1, status = "verified" },
		Shop_Buy = { name = "rev_Shop_Buy", path = "ReplicatedStorage.Shared.Packages.Network.rev_Shop_Buy", kind = "RemoteEvent", params = { { name = "shopName", type = "string", values = { "WeightShop" } }, { name = "itemName", type = "string", values = {} } }, minInterval = 2, status = "verified" },
		WeightEquip = { name = "rev_WeightEquip", path = "ReplicatedStorage.Shared.Packages.Network.rev_WeightEquip", kind = "RemoteEvent", params = { { name = "weightName", type = "string", values = {} } }, minInterval = 2, status = "verified" },
		SPEED_UPGRADE = { name = "rev_SPEED_UPGRADE", path = "ReplicatedStorage.Shared.Packages.Network.rev_SPEED_UPGRADE", kind = "RemoteEvent", params = { { name = "amount", type = "number", values = { 1 } } }, minInterval = 1, status = "partially verified" },
		RebirthRequest = { name = "rev_RebirthRequest", path = "ReplicatedStorage.Shared.Packages.Network.rev_RebirthRequest", kind = "RemoteEvent", params = {  }, minInterval = 5, status = "verified" },
		TaviMishkal = { name = "rev_TaviMishkal", path = "ReplicatedStorage.Shared.Packages.Network.rev_TaviMishkal", kind = "RemoteEvent", params = {  }, minInterval = 10, status = "partially verified" },
		EBRequest = { name = "rev_EBRequest", path = "ReplicatedStorage.Shared.Packages.Network.rev_EBRequest", kind = "RemoteEvent", params = {  }, minInterval = 15, status = "verified" },
		BattlePassAttemptClaim = { name = "ref_BattlePassAttemptClaim", path = "ReplicatedStorage.Shared.Packages.Network.ref_BattlePassAttemptClaim", kind = "RemoteFunction", params = { { name = "tier", type = "number", values = { 1 } }, { name = "track", type = "string", values = { "Free" } } }, minInterval = 1, status = "partially verified" },
		ClaimFree = { name = "rev_ClaimFree", path = "ReplicatedStorage.Shared.Packages.Network.rev_ClaimFree", kind = "RemoteEvent", params = {  }, minInterval = 5, status = "verified" },
		CheckFree = { name = "rev_CheckFree", path = "ReplicatedStorage.Shared.Packages.Network.rev_CheckFree", kind = "RemoteEvent", params = {  }, minInterval = 5, status = "verified" },
		AdventCalendarClaim = { name = "rev_AdventCalendarClaim", path = "ReplicatedStorage.Shared.Packages.Network.rev_AdventCalendarClaim", kind = "RemoteEvent", params = { { name = "day", type = "number", values = { 21 } } }, minInterval = 1, status = "unverified" },
		GoodList_Request = { name = "rev_GoodList_Request", path = "ReplicatedStorage.Shared.Packages.Network.rev_GoodList_Request", kind = "RemoteEvent", params = { { name = "request", type = "table", values = {} } }, minInterval = 1, status = "unverified" },
	}
	return GameData
end

local function imToNumber(value)
	local kind = type(value)
	if kind == "number" then
		return value
	end
	if kind == "string" then
		local first, second = string.match(value, "^%s*([%-%d%.eE%+]+)%s*,%s*([%-%d%.eE%+]+)%s*$")
		if first then
			local a = tonumber(first)
			local b = tonumber(second)
			if a and b then
				return a * 10 ^ b
			end
			return nil
		end
		return tonumber(value)
	end
	if kind == "table" then
		local a = tonumber(value.first)
		local b = tonumber(value.second)
		if a and b then
			return a * 10 ^ b
		end
	end
	return nil
end

local function formatNumber(value)
	local n = imToNumber(value)
	if n == nil then
		return tostring(value)
	end
	if n ~= n then
		return "NaN"
	end
	if math.abs(n) >= 1e15 then
		return string.format("%.3e", n)
	end
	if n % 1 ~= 0 and math.abs(n) < 1000 then
		return string.format("%.2f", n)
	end
	local sign = n < 0 and "-" or ""
	local text = tostring(math.floor(math.abs(n)))
	local reversed = (string.gsub(string.reverse(text), "(%d%d%d)", "%1,"))
	local formatted = string.reverse(reversed)
	if string.sub(formatted, 1, 1) == "," then
		formatted = string.sub(formatted, 2)
	end
	return sign .. formatted
end

local function resolve(root, ...)
	local current = root
	for _, name in ipairs({ ... }) do
		if typeof(current) ~= "Instance" then
			return nil
		end
		current = current:FindFirstChild(name)
		if not current then
			return nil
		end
	end
	return current
end

local function describeValue(value)
	local kind = typeof(value)
	if kind == "string" or kind == "number" or kind == "boolean" then
		return tostring(value)
	end
	if kind == "nil" then
		return "nil"
	end
	return kind
end

function Framework.AddScript(Window, Gui)
	local Handle = { Tabs = {}, Tab = nil }
	local unloaded = false
	local cleanups = {}
	local connections = {}
	local generation = {}

	Handle.Unload = function()
		if unloaded then
			return
		end
		unloaded = true
		for name in pairs(generation) do
			generation[name] = (generation[name] or 0) + 1
		end
		local pending = cleanups
		cleanups = {}
		for index = #pending, 1, -1 do
			pcall(pending[index])
		end
		local pendingConnections = connections
		connections = {}
		for _, connection in ipairs(pendingConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
	end

	local function onCleanup(fn)
		table.insert(cleanups, fn)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	local function notify(title, content, duration)
		pcall(function()
			Gui:Notify({ Title = title, Content = content, Duration = duration or 4 })
		end)
	end

	local function setup()
		local Players = game:GetService("Players")
		local UserInputService = game:GetService("UserInputService")
		local TweenService = game:GetService("TweenService")
		local PathfindingService = game:GetService("PathfindingService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local Workspace = game:GetService("Workspace")
		local LocalPlayer = Players.LocalPlayer

		local envTable = nil
		pcall(function()
			if getgenv then
				envTable = getgenv()
			end
		end)
		envTable = envTable or _G
		pcall(function()
			local previous = envTable[GuardKey]
			if previous and previous ~= Handle and previous.Unload then
				previous.Unload()
			end
			envTable[GuardKey] = Handle
		end)
		onCleanup(function()
			pcall(function()
				if envTable[GuardKey] == Handle then
					envTable[GuardKey] = nil
				end
			end)
		end)

		local GameData = buildGameData()

		local FarmState = {
			Flags = {
				Master = false, Tutorial = false, Kick = false, Place = false, Collect = false, Upgrade = false,
				BuyWeights = false, Speed = false, Rebirth = false, Train = false, BattlePass = false,
				FreeGift = false, BonusTap = false, GoodList = false, ClickDestination = false,
				ShowMarker = true, UsePathfinding = false, AntiAfk = false,
			},
			Selections = {
				MovementMethod = "Click To Move",
				MinimumRarity = GameData.RarityOrder[1],
				TeleportTarget = "Kick Ready Area",
				WeightTarget = "Next Affordable",
			},
			Numbers = { TweenSpeedMultiplier = 1, ArrivalDistance = 4, MoveTimeout = 20 },
			AnimSkip = {},
			Status = {},
			CurrentAction = "Idle",
			Paused = {},
		}

		local ChainSet = {
			Tutorial = true, Kick = true, Place = true, Collect = true, Upgrade = true,
			BuyWeights = true, Speed = true, Rebirth = true, Train = true,
		}

		local Live = {
			Balance = nil, KickMastery = nil, RebirthLevel = nil, SpeedLevel = nil,
			WeightEquipped = nil, WeightOwned = {}, SlotCoins = {}, BattlePass = nil, FreeClaimed = nil, FreeCheckedAt = 0,
			Kick = { Phase2 = false, Ended = false, Success = false, Active = false },
			TutorialChangedAt = os.clock(), TutorialLastStep = nil, TutorialAttempts = 0,
			Counters = { Kicks = 0, Collects = 0, Places = 0, Upgrades = 0, Purchases = 0, Claims = 0 },
			LastError = nil, NotifiedOnce = {}, Blacklist = {}, SpeedStallAt = nil, SpeedStallLevel = nil,
		}

		local function notifyOnce(key, title, content)
			if Live.NotifiedOnce[key] then
				return
			end
			Live.NotifiedOnce[key] = true
			notify(title, content, 5)
		end

		local function setLoop(name, isActive, intervalFn, fn)
			generation[name] = (generation[name] or 0) + 1
			local myGeneration = generation[name]
			task.spawn(function()
				while generation[name] == myGeneration and not unloaded do
					local active = true
					if isActive then
						local okActive, resultActive = pcall(isActive)
						active = okActive and resultActive and true or false
					end
					if active then
						local okBody, errBody = pcall(fn)
						if not okBody then
							Live.LastError = tostring(errBody)
						end
					end
					local waitTime = 0.5
					if type(intervalFn) == "function" then
						local okInterval, intervalValue = pcall(intervalFn)
						if okInterval and type(intervalValue) == "number" then
							waitTime = intervalValue
						end
					elseif type(intervalFn) == "number" then
						waitTime = intervalFn
					end
					task.wait(math.max(waitTime, 0.05))
				end
			end)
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

		local ModulePaths = {
			ClientBalanceService = { "Client", "ServicesLoader", "ClientBalanceService" },
			KickServiceClient = { "Client", "ServicesLoader", "KickServiceClient" },
			SpeedServiceClient = { "Client", "ServicesLoader", "SpeedServiceClient" },
			RebirthServiceClient = { "Client", "ServicesLoader", "RebirthServiceClient" },
			WeightServiceClient = { "Client", "ServicesLoader", "WeightServiceClient" },
			ClientPlotService = { "Client", "ServicesLoader", "ClientPlotService" },
			GameHandler = { "Client", "HandlerLoader", "GameHandler" },
			ZoneController = { "Client", "ControllerLoader", "ZoneController" },
			EntitiesData = { "Shared", "Data", "EntitiesData" },
			RebirthData = { "Shared", "Data", "RebirthData" },
		}
		local moduleCache = {}
		local function getModule(name)
			local cached = moduleCache[name]
			if cached ~= nil then
				return cached or nil
			end
			local path = ModulePaths[name]
			if not path then
				return nil
			end
			local instance = resolve(ReplicatedStorage, table.unpack(path))
			if not instance or not instance:IsA("ModuleScript") then
				return nil
			end
			local okRequire, result = pcall(require, instance)
			if okRequire and type(result) == "table" then
				moduleCache[name] = result
				return result
			end
			moduleCache[name] = false
			return nil
		end

		local Remotes = {}
		local NetworkFolder = nil
		local RemoteSchema = GameData.RemoteSchema

		local function resolveRemotes()
			NetworkFolder = resolve(ReplicatedStorage, "Shared", "Packages", "Network")
			local found = 0
			local missing = {}
			for key, entry in pairs(RemoteSchema) do
				if not Remotes[key] and NetworkFolder then
					local remote = NetworkFolder:FindFirstChild(entry.name)
					if remote then
						Remotes[key] = remote
					end
				end
				if Remotes[key] then
					found = found + 1
				else
					table.insert(missing, entry.name)
				end
			end
			table.sort(missing)
			return found, missing
		end
		resolveRemotes()

		local function fire(remote, ...)
			if typeof(remote) ~= "Instance" then
				return false, "missing remote"
			end
			local args = table.pack(...)
			if remote:IsA("RemoteFunction") then
				local finished = false
				local outcome = nil
				task.spawn(function()
					local okInvoke, packed = pcall(function()
						return table.pack(remote:InvokeServer(table.unpack(args, 1, args.n)))
					end)
					outcome = { okInvoke, packed }
					finished = true
				end)
				local startedAt = os.clock()
				while not finished and os.clock() - startedAt < InvokeTimeout and not unloaded do
					task.wait(0.05)
				end
				if not finished then
					return false, "timeout"
				end
				return outcome[1], outcome[2]
			end
			local okFire, errFire = pcall(function()
				remote:FireServer(table.unpack(args, 1, args.n))
			end)
			return okFire, errFire
		end

		local lastFire = {}
		local function gateFire(key, ...)
			local entry = RemoteSchema[key]
			local remote = Remotes[key]
			if not entry then
				return false, "unknown remote"
			end
			if not remote then
				notifyOnce("missing_" .. key, "Missing Remote", entry.name .. " was not found")
				return false, "missing remote"
			end
			if entry.status == "unverified" then
				notifyOnce("unverified_" .. key, "Unverified", "Unverified: needs more data")
				return false, "unverified"
			end
			local now = os.clock()
			if lastFire[key] and now - lastFire[key] < entry.minInterval then
				return false, "rate limited"
			end
			lastFire[key] = now
			return fire(remote, ...)
		end

		local function listen(name, handler)
			local remote = NetworkFolder and NetworkFolder:FindFirstChild(name)
			if remote and remote:IsA("RemoteEvent") then
				track(remote.OnClientEvent:Connect(function(...)
					pcall(handler, ...)
				end))
				return true
			end
			return false
		end

		local ListenerSpecs = {
			rev_Weight_Update = function(equipped, owned)
				Live.WeightEquipped = equipped
				Live.WeightOwned = type(owned) == "table" and owned or {}
			end,
			rev_SPEED_UPDATE = function(level)
				if type(level) == "number" then
					Live.SpeedLevel = level
				end
			end,
			rev_RebirthUpdate = function(level)
				if type(level) == "number" then
					Live.RebirthLevel = level
				end
			end,
			rev_KickData = function(_, mastery)
				if type(mastery) == "number" then
					Live.KickMastery = mastery
				end
			end,
			rev_CoinsChanged = function(value)
				local n = imToNumber(value)
				if n then
					Live.Balance = n
				end
			end,
			rev_kickPhase2 = function()
				Live.Kick.Phase2 = true
			end,
			rev_KickEventEnded = function(success)
				Live.Kick.Ended = true
				Live.Kick.Success = success == true
			end,
			rev_BattlePassDataSend = function(state)
				if type(state) == "table" then
					Live.BattlePass = state
				end
			end,
			rev_SlotCoins = function(map)
				if type(map) == "table" then
					for key, value in pairs(map) do
						local slot = tonumber(key)
						if slot then
							Live.SlotCoins[slot] = value
						end
					end
				end
			end,
			rev_CheckFree = function(claimed)
				Live.FreeClaimed = claimed == true
			end,
		}
		local ListenerDone = {}
		local function attachListeners()
			for name, handler in pairs(ListenerSpecs) do
				if not ListenerDone[name] and listen(name, handler) then
					ListenerDone[name] = true
				end
			end
		end
		attachListeners()
		task.spawn(function()
			for _ = 1, 20 do
				task.wait(2)
				if unloaded then
					return
				end
				resolveRemotes()
				attachListeners()
			end
		end)

		local function getBalance()
			local service = getModule("ClientBalanceService")
			if service then
				local n = imToNumber(service.Balance)
				if n then
					return n
				end
			end
			return Live.Balance
		end

		local function getKickLevel()
			local service = getModule("KickServiceClient")
			if service and type(service.Level) == "number" then
				return service.Level
			end
			return nil
		end

		local function getKickMastery()
			local service = getModule("KickServiceClient")
			if service and type(service.KickMastery) == "number" then
				return service.KickMastery
			end
			return Live.KickMastery
		end

		local function getRebirthLevel()
			local service = getModule("RebirthServiceClient")
			if service and type(service.RebirthLevel) == "number" then
				return service.RebirthLevel
			end
			return Live.RebirthLevel
		end

		local function getSpeedLevel()
			local service = getModule("SpeedServiceClient")
			if service and type(service.Level) == "number" then
				return service.Level
			end
			return Live.SpeedLevel
		end

		local function getWeights()
			local service = getModule("WeightServiceClient")
			if service and type(service.Owned) == "table" then
				return service.Equipped, service.Owned
			end
			return Live.WeightEquipped, Live.WeightOwned
		end

		local function getPlot()
			local service = getModule("ClientPlotService")
			if service and typeof(service.Model) == "Instance" and service.Model.Parent then
				return service.Model
			end
			return nil
		end

		local function getRebirthRequirement(target)
			local rebirthData = getModule("RebirthData")
			if rebirthData and type(rebirthData.GetKickRequirement) == "function" then
				local okReq, req = pcall(function()
					return rebirthData:GetKickRequirement(target)
				end)
				if okReq and type(req) == "number" then
					return req, "live"
				end
			end
			return GameData.Formulas.RebirthKickRequirement(target), "default"
		end

		local function getRebirthMasteryCost(target)
			local rebirthData = getModule("RebirthData")
			if rebirthData and type(rebirthData.GetMasteryCost) == "function" then
				local okCost, cost = pcall(function()
					return rebirthData:GetMasteryCost(target)
				end)
				if okCost and type(cost) == "number" then
					return cost
				end
			end
			return GameData.Formulas.RebirthMasteryCost(target)
		end

		local Engine = { Tween = nil, Marker = nil, LastStepWasMove = false, Origin = nil }

		local function stopRequested(shouldStop)
			if unloaded then
				return true
			end
			if shouldStop and shouldStop() then
				return true
			end
			return getCharacter() == nil
		end

		local function waitSteps(seconds, shouldStop)
			local untilTime = os.clock() + seconds
			while os.clock() < untilTime do
				if stopRequested(shouldStop) then
					return false
				end
				task.wait(math.min(0.1, math.max(untilTime - os.clock(), 0.01)))
			end
			return true
		end

		local function standPosition(base)
			local _, humanoid, rootPart = getCharacter()
			if not humanoid then
				return base
			end
			return base + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2 + 0.5, 0)
		end

		local function getPosition(instance)
			if typeof(instance) ~= "Instance" then
				return nil
			end
			if instance:IsA("BasePart") then
				return instance.Position
			end
			if instance:IsA("Model") then
				local okPivot, pivot = pcall(function()
					return instance:GetPivot().Position
				end)
				if okPivot then
					return pivot
				end
			end
			return nil
		end

		local function groundAt(position)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local filter = {}
			if LocalPlayer.Character then
				table.insert(filter, LocalPlayer.Character)
			end
			params.FilterDescendantsInstances = filter
			local result = Workspace:Raycast(position + Vector3.new(0, 6, 0), Vector3.new(0, -40, 0), params)
			if result then
				return standPosition(result.Position)
			end
			return standPosition(position)
		end

		local function groundPoint(part)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local filter = {}
			if LocalPlayer.Character then
				table.insert(filter, LocalPlayer.Character)
			end
			params.FilterDescendantsInstances = filter
			local origin = part.Position + Vector3.new(0, part.Size.Y / 2, 0)
			local result = Workspace:Raycast(origin, Vector3.new(0, -(part.Size.Y + 60), 0), params)
			if result then
				return standPosition(result.Position)
			end
			return standPosition(part.Position)
		end

		local function inZone(part)
			local character = LocalPlayer.Character
			if not character or typeof(part) ~= "Instance" then
				return false
			end
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = { character }
			local okParts, parts = pcall(function()
				return Workspace:GetPartsInPart(part, params)
			end)
			return okParts and #parts > 0
		end

		local function flatDistance(a, b)
			return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
		end

		local function walkTo(position, shouldStop)
			local _, humanoid, rootPart = getCharacter()
			if not humanoid then
				return false
			end
			local targets = { position }
			if FarmState.Flags.UsePathfinding then
				local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
				local okPath = pcall(function()
					path:ComputeAsync(rootPart.Position, position)
				end)
				if okPath and path.Status == Enum.PathStatus.Success then
					local waypoints = path:GetWaypoints()
					if #waypoints > 0 then
						targets = {}
						for _, waypoint in ipairs(waypoints) do
							table.insert(targets, waypoint.Position)
						end
					end
				end
			end
			local deadline = os.clock() + FarmState.Numbers.MoveTimeout
			for index, target in ipairs(targets) do
				local lastIssue = 0
				local legStart = os.clock()
				while true do
					if stopRequested(shouldStop) then
						return false
					end
					local _, currentHumanoid, currentRoot = getCharacter()
					if not currentHumanoid then
						return false
					end
					local limit = index == #targets and FarmState.Numbers.ArrivalDistance or 3
					if flatDistance(currentRoot.Position, target) <= limit then
						break
					end
					if os.clock() > deadline then
						return false
					end
					if #targets > 1 and os.clock() - legStart > 8 then
						break
					end
					if os.clock() - lastIssue >= 1.5 then
						currentHumanoid:MoveTo(target)
						lastIssue = os.clock()
					end
					task.wait(0.1)
				end
			end
			local _, _, finalRoot = getCharacter()
			return finalRoot ~= nil and flatDistance(finalRoot.Position, position) <= FarmState.Numbers.ArrivalDistance + 2
		end

		local function releaseTween()
			if Engine.Tween then
				pcall(function()
					Engine.Tween:Cancel()
					Engine.Tween:Destroy()
				end)
				Engine.Tween = nil
			end
		end

		local function tweenTo(position, shouldStop)
			local deadline = os.clock() + FarmState.Numbers.MoveTimeout + 10
			while true do
				if stopRequested(shouldStop) then
					releaseTween()
					return false
				end
				local _, humanoid, rootPart = getCharacter()
				if not humanoid then
					return false
				end
				local remaining = position - rootPart.Position
				if remaining.Magnitude <= 0.5 then
					return true
				end
				if os.clock() > deadline then
					return false
				end
				local speed = humanoid.WalkSpeed
				if speed <= 0 then
					speed = 1
				end
				speed = speed * FarmState.Numbers.TweenSpeedMultiplier
				local stepDistance = math.min(speed, remaining.Magnitude)
				local nextPosition = rootPart.Position + remaining.Unit * stepDistance
				releaseTween()
				local tween = TweenService:Create(
					rootPart,
					TweenInfo.new(stepDistance / speed, Enum.EasingStyle.Linear),
					{ CFrame = CFrame.new(nextPosition) * rootPart.CFrame.Rotation }
				)
				Engine.Tween = tween
				local finished = false
				local completedConnection = tween.Completed:Connect(function()
					finished = true
				end)
				tween:Play()
				while not finished do
					if stopRequested(shouldStop) then
						completedConnection:Disconnect()
						releaseTween()
						return false
					end
					task.wait(0.03)
				end
				completedConnection:Disconnect()
				releaseTween()
			end
		end

		local function teleportTo(position)
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.CFrame = CFrame.new(position) * rootPart.CFrame.Rotation
			return true
		end

		local function moveTo(position, shouldStop)
			if not getCharacter() then
				return false
			end
			local method = FarmState.Selections.MovementMethod
			local arrived = false
			local jumped = false
			if method == "Click To Move" then
				arrived = walkTo(position, shouldStop)
				if not arrived and not stopRequested(shouldStop) then
					arrived = tweenTo(position, shouldStop)
					jumped = arrived
				end
			elseif method == "Tween" then
				arrived = tweenTo(position, shouldStop)
				jumped = arrived
			else
				arrived = teleportTo(position)
				jumped = arrived
			end
			if jumped then
				local completed = waitSteps(PostMoveDelay, shouldStop)
				Engine.LastStepWasMove = true
				return arrived and completed
			end
			Engine.LastStepWasMove = false
			return arrived
		end

		local function ensureMarker()
			if Engine.Marker and Engine.Marker.Parent then
				return Engine.Marker
			end
			local marker = Instance.new("Part")
			marker.Name = "KLBDestinationMarker"
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(0, 190, 210)
			marker.Transparency = 1
			marker.Parent = Workspace
			Engine.Marker = marker
			return marker
		end

		local function showMarker(position)
			if not FarmState.Flags.ShowMarker then
				return
			end
			local marker = ensureMarker()
			marker.Position = position
			marker.Transparency = 0.2
		end

		local function hideMarker()
			if Engine.Marker then
				Engine.Marker.Transparency = 1
			end
		end

		onCleanup(function()
			releaseTween()
			if Engine.Marker then
				pcall(function()
					Engine.Marker:Destroy()
				end)
				Engine.Marker = nil
			end
		end)

		local Sequencer = { Queue = {}, Current = nil, Seq = 0 }
		local ClassPriority = { Emergency = 4, Manual = 3, Progress = 2, Chain = 1 }
		local OriginalAnchored = setmetatable({}, { __mode = "k" })

		local function releaseCharacter()
			local _, humanoid, rootPart = getCharacter()
			if not humanoid then
				return
			end
			pcall(function()
				humanoid:UnequipTools()
			end)
			if rootPart.Anchored then
				if OriginalAnchored[rootPart] == nil then
					OriginalAnchored[rootPart] = true
				end
				rootPart.Anchored = false
			end
		end

		local function submitJob(job)
			for _, queued in ipairs(Sequencer.Queue) do
				if queued.owner == job.owner and queued.target == job.target then
					return false
				end
			end
			local current = Sequencer.Current
			if current and current.owner == job.owner and current.target == job.target then
				return false
			end
			Sequencer.Seq = Sequencer.Seq + 1
			job.id = Sequencer.Seq
			job.submittedAt = os.clock()
			table.insert(Sequencer.Queue, job)
			return true
		end

		local function effectivePriority(job)
			local base = ClassPriority[job.class] or 1
			if job.class == "Chain" then
				base = base + math.min((os.clock() - job.submittedAt) / 60, 0.9)
			end
			return base
		end

		local function emergencyQueued()
			for _, job in ipairs(Sequencer.Queue) do
				if job.class == "Emergency" then
					return true
				end
			end
			return false
		end

		local function clearQueue()
			Sequencer.Queue = {}
			if Sequencer.Current then
				Sequencer.Current.cancelled = true
				Sequencer.Current.requeueOnCancel = false
			end
		end
		onCleanup(clearQueue)

		local Actions = {}
		local function anyMovingActionEnabled()
			for _, action in ipairs(Actions) do
				if action.moves and action.isOn() then
					return true
				end
			end
			return false
		end

		local function runJob(job)
			Sequencer.Current = job
			FarmState.CurrentAction = job.owner
			job.cancelled = false
			local startedAt = os.clock()
			local function shouldStop()
				return job.cancelled or unloaded or os.clock() - startedAt > JobTimeout
			end
			local proceed = true
			if job.moves then
				local _, _, rootPart = getCharacter()
				if not rootPart then
					proceed = false
				else
					if not Engine.Origin then
						Engine.Origin = rootPart.Position
					end
					releaseCharacter()
				end
			end
			Engine.LastStepWasMove = false
			if proceed then
				local okRun, errRun = pcall(job.run, shouldStop)
				if not okRun then
					Live.LastError = tostring(errRun)
				end
			end
			if job.cancelled and job.requeueOnCancel and not job.requeued and not unloaded then
				job.requeued = true
				job.cancelled = false
				job.submittedAt = os.clock()
				table.insert(Sequencer.Queue, job)
			end
			Sequencer.Current = nil
			FarmState.CurrentAction = "Idle"
			if job.owner == "ManualClick" then
				hideMarker()
			end
			local delay = ActionDelay
			if Engine.LastStepWasMove then
				delay = math.max(ActionDelay - PostMoveDelay, 0)
			end
			local untilTime = os.clock() + delay
			while os.clock() < untilTime do
				if unloaded or not getCharacter() or emergencyQueued() then
					break
				end
				task.wait(0.05)
			end
		end

		local function sequencerStep()
			if #Sequencer.Queue == 0 then
				if Engine.Origin and not anyMovingActionEnabled() and getCharacter() then
					local originJob = {
						owner = "Origin", class = "Chain", moves = true, submittedAt = os.clock(),
						run = function(shouldStop)
							local target = Engine.Origin
							if target then
								moveTo(target, shouldStop)
							end
							Engine.Origin = nil
						end,
					}
					runJob(originJob)
					Engine.Origin = nil
				end
				return
			end
			local bestIndex = 1
			local bestScore = -1
			for index, job in ipairs(Sequencer.Queue) do
				local score = effectivePriority(job)
				if score > bestScore then
					bestScore = score
					bestIndex = index
				end
			end
			local job = table.remove(Sequencer.Queue, bestIndex)
			runJob(job)
		end

		setLoop("ActionSequencer", nil, 0.1, sequencerStep)

		local function tutorialActive()
			local step = LocalPlayer:GetAttribute("TutorialStep")
			if type(step) == "number" and step >= 1 and step <= GameData.Progression.Tutorial.TotalSteps then
				return true, step
			end
			return false, step
		end

		local function tutorialEnabled()
			return (FarmState.Flags.Tutorial or FarmState.Flags.Master) and not FarmState.Paused.Tutorial
		end

		local function tutorialNeeds(actionName)
			local active, step = tutorialActive()
			if not active then
				return false
			end
			local needs = GameData.Inferred.TutorialStepActions[step]
			return needs ~= nil and needs[actionName] == true
		end

		local function isEnabled(actionName)
			local flags = FarmState.Flags
			if flags[actionName] then
				return true
			end
			if flags.Master and ChainSet[actionName] then
				return true
			end
			if tutorialEnabled() and tutorialNeeds(actionName) then
				return true
			end
			return false
		end

		local function isBlacklisted(key)
			local untilTime = Live.Blacklist[key]
			if untilTime and os.clock() < untilTime then
				return true
			end
			return false
		end

		local function blacklist(key)
			Live.Blacklist[key] = os.clock() + BlacklistTime
		end

		local function rarityIndex(name)
			for index, rarity in ipairs(GameData.RarityOrder) do
				if rarity == name then
					return index
				end
			end
			return nil
		end

		local function rarityPasses(brainrotName)
			local minimumIndex = rarityIndex(FarmState.Selections.MinimumRarity) or 1
			if minimumIndex <= 1 then
				return true
			end
			local entry = GameData.Entities.Brainrots[brainrotName]
			if not entry then
				return false
			end
			local index = rarityIndex(entry.Rarity)
			if not index then
				return false
			end
			return index >= minimumIndex
		end

		local function scanPlot()
			local plot = getPlot()
			if not plot then
				return nil
			end
			local slotsFolder = plot:FindFirstChild("Slots")
			if not slotsFolder then
				return nil
			end
			local buttons = plot:FindFirstChild("Buttons")
			local result = { plot = plot, slots = {}, count = 0 }
			for _, part in ipairs(slotsFolder:GetChildren()) do
				local number = tonumber(string.match(part.Name, "^Slot(%d+)$"))
				if number then
					local model = nil
					for _, child in ipairs(part:GetChildren()) do
						if child:GetAttribute("ID") ~= nil then
							model = child
							break
						end
					end
					result.slots[number] = {
						number = number, part = part, model = model,
						button = buttons and buttons:FindFirstChild(part.Name) or nil,
					}
					result.count = result.count + 1
				end
			end
			return result
		end

		local function slotCoins(slot)
			local value = Live.SlotCoins[slot.number]
			local n = imToNumber(value)
			if n == nil and slot.model then
				n = imToNumber(slot.model:GetAttribute("Coins"))
			end
			return n or 0
		end

		local function toolBrainrotName(tool)
			for _, key in ipairs({ "ID", "Name" }) do
				local value = tool:GetAttribute(key)
				if type(value) == "string" and GameData.Entities.Brainrots[value] then
					return value
				end
			end
			if GameData.Entities.Brainrots[tool.Name] then
				return tool.Name
			end
			return nil
		end

		local function listTools(tagName)
			local tools = {}
			local function scan(container)
				if container then
					for _, child in ipairs(container:GetChildren()) do
						if child:IsA("Tool") and child:HasTag(tagName) then
							table.insert(tools, child)
						end
					end
				end
			end
			scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
			scan(LocalPlayer.Character)
			return tools
		end

		local function bestPlaceTool()
			local bestTool = nil
			local bestScore = -1
			for _, tool in ipairs(listTools(GameData.Tags.EntityTool)) do
				local name = toolBrainrotName(tool)
				if name and rarityPasses(name) then
					local score = imToNumber(GameData.Entities.Brainrots[name].CPS) or 0
					if score > bestScore then
						bestScore = score
						bestTool = tool
					end
				end
			end
			return bestTool
		end

		local function freeSlotNumber(scan)
			local best = nil
			for number, slot in pairs(scan.slots) do
				if not slot.model and not isBlacklisted("place" .. number) then
					if not best or number < best then
						best = number
					end
				end
			end
			return best
		end

		local function upgradeCandidate(scan)
			local entities = getModule("EntitiesData")
			if not entities or type(entities.GetCostForUpgrade) ~= "function" then
				return nil
			end
			local balance = getBalance()
			if not balance then
				return nil
			end
			local bestSlot = nil
			local bestCost = nil
			for number, slot in pairs(scan.slots) do
				if slot.model and not isBlacklisted("upgrade" .. number) then
					local level = tonumber(slot.model:GetAttribute("Level")) or 1
					local id = slot.model:GetAttribute("ID")
					if level < GameData.Entities.MAX_LEVEL and type(id) == "string" then
						local okCost, cost = pcall(entities.GetCostForUpgrade, id, level)
						local costNumber = okCost and imToNumber(cost) or nil
						if costNumber and costNumber <= balance and (not bestCost or costNumber < bestCost) then
							bestCost = costNumber
							bestSlot = slot
						end
					end
				end
			end
			return bestSlot
		end

		local function nextWeightTarget()
			local _, owned = getWeights()
			local ownedSet = {}
			for _, name in ipairs(owned or {}) do
				ownedSet[name] = true
			end
			local balance = getBalance()
			local selection = FarmState.Selections.WeightTarget
			local ordered = GameData.WeightOrder
			for _, name in ipairs(ordered) do
				local entry = GameData.Weights.Weights[name]
				local cost = entry and imToNumber(entry.Cost)
				if not ownedSet[name] and cost and not isBlacklisted("buy" .. name) then
					if selection == "Next Affordable" then
						if balance and cost <= balance then
							return name, cost
						end
					elseif selection == name then
						if balance and cost <= balance then
							return name, cost
						end
						return nil
					end
				end
			end
			return nil
		end

		local function bestOwnedWeight()
			local _, owned = getWeights()
			local bestName = nil
			local bestPps = -1
			for _, name in ipairs(owned or {}) do
				local entry = GameData.Weights.Weights[name]
				if entry and type(entry.PPS) == "number" and entry.PPS > bestPps then
					bestPps = entry.PPS
					bestName = name
				end
			end
			return bestName
		end

		local touchFunction = nil
		pcall(function()
			if firetouchinterest then
				touchFunction = firetouchinterest
			end
		end)

		local function gateFireWait(key, shouldStop, ...)
			local entry = RemoteSchema[key]
			while entry and lastFire[key] and os.clock() - lastFire[key] < entry.minInterval do
				if shouldStop() then
					return false
				end
				task.wait(0.05)
			end
			return gateFire(key, ...)
		end

		local function touchButton(button)
			if not touchFunction or typeof(button) ~= "Instance" or not button:IsA("BasePart") then
				return false
			end
			if not button:FindFirstChild("TouchInterest") then
				return false
			end
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			local okTouch = pcall(function()
				touchFunction(rootPart, button, 0)
				task.wait(0.1)
				touchFunction(rootPart, button, 1)
			end)
			return okTouch
		end

		local function reachButton(button, shouldStop)
			if touchButton(button) then
				return true, true
			end
			local position = getPosition(button)
			local _, _, rootPart = getCharacter()
			if not position or not rootPart then
				return false, false
			end
			if not Engine.Origin then
				Engine.Origin = rootPart.Position
			end
			releaseCharacter()
			local offset = 5
			if button:IsA("BasePart") then
				offset = button.Size.X / 2 + 3
			end
			return moveTo(groundAt(position + Vector3.new(offset, 0, 0)), shouldStop), false
		end

		local function killOnPause(name)
			FarmState.Paused[name] = true
		end

		local function addAction(def)
			table.insert(Actions, def)
		end

		addAction({
			name = "Kick", priority = 10, moves = true, class = "Chain",
			isOn = function() return isEnabled("Kick") end,
			canRun = function()
				if not isEnabled("Kick") or Live.Kick.Active or not getCharacter() then
					return false
				end
				local handler = getModule("GameHandler")
				if handler and handler.InGame then
					return false
				end
				if LocalPlayer:GetAttribute("InGame") then
					return false
				end
				local entry = RemoteSchema.KickEvent
				if lastFire.KickEvent and os.clock() - lastFire.KickEvent < entry.minInterval then
					return false
				end
				return true
			end,
			makeJob = function()
				return { owner = "Kick", target = "kick", class = "Chain", moves = true, requeueOnCancel = false,
					run = function(shouldStop)
						local readyZone = resolve(Workspace, "Areas", "KickReady")
						local collectZone = resolve(Workspace, "Zones", "CollectZone")
						if not readyZone or not collectZone then
							notifyOnce("kickzones", "Auto Kick", "Kick zones were not found in Workspace")
							return
						end
						if not inZone(readyZone) then
							if not moveTo(groundPoint(readyZone), shouldStop) then
								return
							end
							task.wait(0.5)
						end
						if not inZone(readyZone) then
							return
						end
						releaseCharacter()
						Live.Kick.Phase2 = false
						Live.Kick.Ended = false
						Live.Kick.Success = false
						Live.Kick.Active = true
						local scale = RemoteSchema.KickEvent.params[1].values[1]
						lastFire.KickEvent = os.clock()
						local started = false
						local handler = getModule("GameHandler")
						if handler and type(handler.Kick) == "function" then
							started = pcall(function()
								handler:Kick(scale, nil, false)
							end)
						end
						if not started then
							lastFire.KickEvent = nil
							local okFire, packed = gateFire("KickEvent", scale, RemoteSchema.KickEvent.params[2].values[1], Workspace:GetServerTimeNow(), false)
							started = okFire and type(packed) == "table" and packed[1] and true or false
						end
						if not started then
							Live.Kick.Active = false
							return
						end
						local startedAt = os.clock()
						local collectFired = false
						while not Live.Kick.Ended do
							if shouldStop() or unloaded then
								break
							end
							if not Live.Kick.Phase2 and os.clock() - startedAt > StallTimeout + 8 then
								break
							end
							if Live.Kick.Phase2 then
								local _, _, rootPart = getCharacter()
								if rootPart and not rootPart.Anchored then
									if not inZone(collectZone) then
										moveTo(groundPoint(collectZone), shouldStop)
									elseif not collectFired then
										collectFired = true
										task.wait(0.3)
										gateFire("KickCollect")
									end
								end
							end
							task.wait(0.25)
						end
						Live.Kick.Active = false
						if Live.Kick.Ended and Live.Kick.Success then
							Live.Counters.Kicks = Live.Counters.Kicks + 1
						end
						local settleUntil = os.clock() + 5
						while os.clock() < settleUntil and not shouldStop() do
							local _, _, settleRoot = getCharacter()
							if settleRoot and not settleRoot.Anchored then
								break
							end
							task.wait(0.2)
						end
						if not shouldStop() then
							local returnPosition = groundPoint(readyZone)
							if not walkTo(returnPosition, shouldStop) and not shouldStop() then
								moveTo(returnPosition, shouldStop)
							end
						end
					end }
			end,
		})

		addAction({
			name = "Place", priority = 20, moves = true, class = "Chain",
			isOn = function() return isEnabled("Place") end,
			canRun = function()
				if not isEnabled("Place") or Live.Kick.Active or not getCharacter() then
					return false
				end
				local scan = scanPlot()
				if not scan then
					return false
				end
				return freeSlotNumber(scan) ~= nil and bestPlaceTool() ~= nil
			end,
			makeJob = function()
				return { owner = "Place", target = "place", class = "Chain", moves = true, requeueOnCancel = true,
					run = function(shouldStop)
						local scan = scanPlot()
						if not scan then
							return
						end
						local slotNumber = freeSlotNumber(scan)
						local tool = bestPlaceTool()
						if not slotNumber or not tool then
							return
						end
						local slot = scan.slots[slotNumber]
						local _, humanoid = getCharacter()
						if not humanoid then
							return
						end
						pcall(function()
							humanoid:EquipTool(tool)
						end)
						local equipUntil = os.clock() + 2
						while tool.Parent ~= LocalPlayer.Character and os.clock() < equipUntil do
							task.wait(0.1)
						end
						local position = getPosition(slot.part)
						if not position or not moveTo(groundAt(position), shouldStop) then
							return
						end
						local okFire = gateFire("S_Interact", slotNumber)
						if not okFire then
							return
						end
						local waitUntil = os.clock() + StallTimeout
						local placed = false
						while os.clock() < waitUntil and not shouldStop() do
							local fresh = scanPlot()
							if fresh and fresh.slots[slotNumber] and fresh.slots[slotNumber].model then
								placed = true
								break
							end
							task.wait(0.2)
						end
						if placed then
							Live.Counters.Places = Live.Counters.Places + 1
						else
							blacklist("place" .. slotNumber)
						end
					end }
			end,
		})

		addAction({
			name = "Collect", priority = 30, moves = true, class = "Chain",
			isOn = function() return isEnabled("Collect") end,
			canRun = function()
				if not isEnabled("Collect") or Live.Kick.Active or not getCharacter() then
					return false
				end
				local scan = scanPlot()
				if not scan then
					return false
				end
				for number, slot in pairs(scan.slots) do
					if slot.model and slot.button and slotCoins(slot) > 0 and not isBlacklisted("collect" .. number) then
						return true
					end
				end
				return false
			end,
			makeJob = function()
				return { owner = "Collect", target = "collect", class = "Chain", moves = false, requeueOnCancel = true,
					run = function(shouldStop)
						local scan = scanPlot()
						if not scan then
							return
						end
						local list = {}
						for number, slot in pairs(scan.slots) do
							if slot.model and slot.button and slotCoins(slot) > 0 and not isBlacklisted("collect" .. number) then
								table.insert(list, slot)
							end
						end
						table.sort(list, function(a, b)
							return a.number < b.number
						end)
						for _, slot in ipairs(list) do
							if shouldStop() then
								break
							end
							local reached, touched = reachButton(slot.button, shouldStop)
							if reached then
								local needsRemote = true
								if touched then
									waitSteps(0.6, shouldStop)
									needsRemote = slotCoins(slot) > 0
								end
								if needsRemote then
									gateFireWait("B_Collect", shouldStop, slot.number)
								end
								Live.Counters.Collects = Live.Counters.Collects + 1
							end
							blacklist("collect" .. slot.number)
						end
					end }
			end,
		})

		addAction({
			name = "Upgrade", priority = 40, moves = true, class = "Chain",
			isOn = function() return isEnabled("Upgrade") end,
			canRun = function()
				if not isEnabled("Upgrade") or Live.Kick.Active or not getCharacter() then
					return false
				end
				local scan = scanPlot()
				return scan ~= nil and upgradeCandidate(scan) ~= nil
			end,
			makeJob = function()
				return { owner = "Upgrade", target = "upgrade", class = "Chain", moves = false, requeueOnCancel = true,
					run = function(shouldStop)
						while not shouldStop() do
							local scan = scanPlot()
							local slot = scan and upgradeCandidate(scan) or nil
							if not slot then
								break
							end
							local startLevel = tonumber(slot.model:GetAttribute("Level")) or 1
							local reached, touched = reachButton(slot.button or slot.part, shouldStop)
							if not reached then
								blacklist("upgrade" .. slot.number)
							else
								if touched then
									waitSteps(0.3, shouldStop)
								end
								if not gateFireWait("B_Upgrade", shouldStop, slot.number) then
									blacklist("upgrade" .. slot.number)
								else
									local waitUntil = os.clock() + StallTimeout
									local changed = false
									while os.clock() < waitUntil and not shouldStop() do
										if slot.model and slot.model.Parent and (tonumber(slot.model:GetAttribute("Level")) or 1) > startLevel then
											changed = true
											break
										end
										task.wait(0.2)
									end
									if changed then
										Live.Counters.Upgrades = Live.Counters.Upgrades + 1
										waitSteps(0.3, shouldStop)
									else
										blacklist("upgrade" .. slot.number)
									end
								end
							end
						end
					end }
			end,
		})

		addAction({
			name = "BuyWeights", priority = 50, moves = true, class = "Chain",
			isOn = function() return isEnabled("BuyWeights") end,
			canRun = function()
				if not isEnabled("BuyWeights") or Live.Kick.Active or not getCharacter() then
					return false
				end
				return nextWeightTarget() ~= nil
			end,
			makeJob = function()
				return { owner = "BuyWeights", target = "buy", class = "Chain", moves = true, requeueOnCancel = true,
					run = function(shouldStop)
						local name = nextWeightTarget()
						if not name then
							return
						end
						local touchPart = resolve(Workspace, "Shops", "WeightShop", "TouchPart")
						if not touchPart then
							notifyOnce("weightshop", "Weight Shop", "Weight shop touch part was not found")
							return
						end
						if not moveTo(groundAt(touchPart.Position), shouldStop) then
							return
						end
						if not gateFire("Shop_Buy", "WeightShop", name) then
							return
						end
						local waitUntil = os.clock() + StallTimeout
						local owned = false
						while os.clock() < waitUntil and not shouldStop() do
							local _, ownedList = getWeights()
							if table.find(ownedList or {}, name) then
								owned = true
								break
							end
							task.wait(0.2)
						end
						if owned then
							Live.Counters.Purchases = Live.Counters.Purchases + 1
						else
							blacklist("buy" .. name)
						end
					end }
			end,
		})

		addAction({
			name = "Speed", priority = 60, moves = true, class = "Chain",
			isOn = function() return isEnabled("Speed") end,
			canRun = function()
				if not isEnabled("Speed") or FarmState.Paused.Speed or Live.Kick.Active or not getCharacter() then
					return false
				end
				local level = getSpeedLevel()
				local balance = getBalance()
				if not level or not balance then
					return false
				end
				return GameData.Formulas.SpeedCostForLevel(level) <= balance
			end,
			makeJob = function()
				return { owner = "Speed", target = "speed", class = "Chain", moves = true, requeueOnCancel = true,
					run = function(shouldStop)
						local startLevel = getSpeedLevel()
						local touchPart = resolve(Workspace, "Shops", "SpeedShop", "TouchPart")
						if not startLevel or not touchPart then
							return
						end
						if not moveTo(groundAt(touchPart.Position), shouldStop) then
							return
						end
						if not gateFire("SPEED_UPGRADE", RemoteSchema.SPEED_UPGRADE.params[1].values[1]) then
							return
						end
						local waitUntil = os.clock() + StallTimeout
						while os.clock() < waitUntil and not shouldStop() do
							local level = getSpeedLevel()
							if level and level > startLevel then
								Live.Counters.Purchases = Live.Counters.Purchases + 1
								Live.SpeedStallLevel = nil
								return
							end
							task.wait(0.2)
						end
						if Live.SpeedStallLevel == startLevel then
							Live.SpeedStalls = (Live.SpeedStalls or 0) + 1
						else
							Live.SpeedStallLevel = startLevel
							Live.SpeedStalls = 1
						end
						if Live.SpeedStalls >= MaxStepAttempts then
							killOnPause("Speed")
							notify("Auto Speed Upgrade", "Paused: the speed level did not change after " .. MaxStepAttempts .. " attempts", 6)
						end
					end }
			end,
		})

		local function rebirthReady()
			local level = getRebirthLevel()
			local kickLevel = getKickLevel()
			local mastery = getKickMastery()
			if not level or not kickLevel or not mastery then
				return false, level
			end
			if level >= GameData.Rebirth.MAX_REBIRTH then
				return false, level
			end
			local requirement = getRebirthRequirement(level + 1)
			local masteryCost = getRebirthMasteryCost(level + 1)
			return kickLevel >= requirement and mastery >= masteryCost, level
		end

		local function rebirthJob(class)
			return { owner = "Rebirth", target = "rebirth", class = class, moves = false, requeueOnCancel = false,
				run = function(shouldStop)
					local ready, startLevel = rebirthReady()
					if not ready then
						return
					end
					if not gateFire("RebirthRequest") then
						return
					end
					local waitUntil = os.clock() + StallTimeout
					while os.clock() < waitUntil and not shouldStop() do
						local level = getRebirthLevel()
						if level and level > startLevel then
							return
						end
						task.wait(0.2)
					end
					Live.RebirthStalls = (Live.RebirthStalls or 0) + 1
					if Live.RebirthStalls >= MaxStepAttempts then
						killOnPause("Rebirth")
						notify("Auto Rebirth", "Paused: the rebirth level did not change after " .. MaxStepAttempts .. " attempts", 6)
					end
				end }
		end

		addAction({
			name = "Rebirth", priority = 70, moves = false, class = "Chain",
			isOn = function() return isEnabled("Rebirth") end,
			canRun = function()
				if not isEnabled("Rebirth") or FarmState.Paused.Rebirth or Live.Kick.Active then
					return false
				end
				local ready = rebirthReady()
				return ready
			end,
			makeJob = function()
				return rebirthJob("Chain")
			end,
		})

		addAction({
			name = "Train", priority = 80, moves = false, class = "Chain",
			isOn = function() return false end,
			canRun = function()
				if not isEnabled("Train") or Live.Kick.Active or not getCharacter() then
					return false
				end
				if #Sequencer.Queue > 0 or Sequencer.Current then
					return false
				end
				local handler = getModule("GameHandler")
				if handler and handler.InGame then
					return false
				end
				local readyZone = resolve(Workspace, "Areas", "KickReady")
				if readyZone and inZone(readyZone) then
					return false
				end
				local best = bestOwnedWeight()
				if not best then
					return false
				end
				local equipped = getWeights()
				if equipped ~= best then
					return true
				end
				local character = LocalPlayer.Character
				for _, tool in ipairs(listTools(GameData.Tags.SquatTool)) do
					if tool.Parent ~= character then
						return true
					end
				end
				return false
			end,
			makeJob = function()
				return { owner = "Train", target = "train", class = "Chain", moves = false, requeueOnCancel = false,
					run = function(shouldStop)
						local best = bestOwnedWeight()
						if not best then
							return
						end
						local equipped = getWeights()
						if equipped ~= best then
							gateFire("WeightEquip", best)
							local waitUntil = os.clock() + StallTimeout
							while os.clock() < waitUntil and not shouldStop() do
								if getWeights() == best then
									break
								end
								task.wait(0.2)
							end
						end
						local _, humanoid = getCharacter()
						if not humanoid then
							return
						end
						for _, tool in ipairs(listTools(GameData.Tags.SquatTool)) do
							if tool.Parent ~= LocalPlayer.Character then
								pcall(function()
									humanoid:EquipTool(tool)
								end)
								break
							end
						end
						task.wait(0.5)
					end }
			end,
		})

		local function tutorialWatch()
			local active, step = tutorialActive()
			if not active then
				Live.TutorialLastStep = nil
				return
			end
			if step ~= Live.TutorialLastStep then
				Live.TutorialLastStep = step
				Live.TutorialChangedAt = os.clock()
				Live.TutorialAttempts = 0
				return
			end
			if not tutorialEnabled() then
				Live.TutorialChangedAt = os.clock()
				return
			end
			local timeout = step == 14 and 600 or 120
			if os.clock() - Live.TutorialChangedAt > timeout then
				Live.TutorialAttempts = Live.TutorialAttempts + 1
				Live.TutorialChangedAt = os.clock()
				if Live.TutorialAttempts >= MaxStepAttempts then
					FarmState.Paused.Tutorial = true
					notify("Auto Tutorial", "Paused: tutorial step " .. tostring(step) .. " did not change after " .. MaxStepAttempts .. " attempts", 6)
				end
			end
		end

		local function orchestratorStep()
			tutorialWatch()
			if not getCharacter() then
				return
			end
			local gate = tutorialEnabled() and tutorialActive()
			local ordered = {}
			for _, action in ipairs(Actions) do
				table.insert(ordered, action)
			end
			table.sort(ordered, function(a, b)
				if a.priority ~= b.priority then
					return a.priority < b.priority
				end
				return a.name < b.name
			end)
			for _, action in ipairs(ordered) do
				local allowed = true
				if gate and not tutorialNeeds(action.name) then
					allowed = false
				end
				if allowed then
					local okCan, can = pcall(action.canRun)
					if okCan and can then
						local job = action.makeJob()
						if tutorialEnabled() and gate then
							job.class = "Progress"
						end
						submitJob(job)
					end
				end
			end
		end

		setLoop("FarmOrchestrator", nil, function()
			return 0.3 + math.random() * 0.2
		end, orchestratorStep)

		local function pruneQueue()
			for index = #Sequencer.Queue, 1, -1 do
				local job = Sequencer.Queue[index]
				if ChainSet[job.owner] and not isEnabled(job.owner) then
					table.remove(Sequencer.Queue, index)
				end
			end
		end

		local ClaimTried = {}
		setLoop("BattlePassClaim", function()
			return FarmState.Flags.BattlePass and Live.BattlePass ~= nil
		end, function()
			return RemoteSchema.BattlePassAttemptClaim.minInterval + math.random() * 0.5
		end, function()
			local state = Live.BattlePass
			if not (state.Enabled == true and state.CanClaim == true and state.Active ~= false) then
				return
			end
			local tier = tonumber(state.Tier) or 0
			local maxTier = tonumber(state.MaxTier) or tier
			local claimed = {}
			for _, field in ipairs({ "UnlockedFreeRewards", "ClaimedFree", "ClaimedFreeRewards" }) do
				local list = state[field]
				if type(list) == "table" then
					for key, value in pairs(list) do
						if type(value) == "number" then
							claimed[value] = true
						elseif value == true and tonumber(key) then
							claimed[tonumber(key)] = true
						end
					end
				end
			end
			for target = 1, math.min(tier, maxTier) do
				local retryAt = ClaimTried[target]
				if not claimed[target] and (not retryAt or os.clock() > retryAt) then
					ClaimTried[target] = os.clock() + BlacklistTime
					local okFire, packed = gateFire("BattlePassAttemptClaim", target, "Free")
					if okFire and type(packed) == "table" and packed[1] then
						Live.Counters.Claims = Live.Counters.Claims + 1
					end
					return
				end
			end
		end)

		setLoop("FreeGiftClaim", function()
			return FarmState.Flags.FreeGift
		end, function()
			return 5 + math.random() * 2
		end, function()
			if Live.FreeClaimed == true then
				if os.clock() - Live.FreeCheckedAt > 600 then
					Live.FreeClaimed = nil
				end
				return
			end
			if Live.FreeClaimed == false then
				if gateFire("ClaimFree") then
					Live.Counters.Claims = Live.Counters.Claims + 1
					Live.FreeClaimed = nil
					Live.FreeCheckedAt = os.clock()
				end
				return
			end
			if os.clock() - Live.FreeCheckedAt >= 30 then
				Live.FreeCheckedAt = os.clock()
				gateFire("CheckFree")
			end
		end)

		setLoop("BonusTap", function()
			if not FarmState.Flags.BonusTap or not getCharacter() then
				return false
			end
			for _, tool in ipairs(listTools(GameData.Tags.SquatTool)) do
				if tool.Parent == LocalPlayer.Character then
					return true
				end
			end
			return false
		end, function()
			return RemoteSchema.TaviMishkal.minInterval + math.random() * 2
		end, function()
			gateFire("TaviMishkal")
		end)

		local ClickState = { LastNotice = 0 }
		local GuiService = game:GetService("GuiService")
		local function handleClickDestination(viewportPosition)
			if not FarmState.Flags.ClickDestination or not getCharacter() then
				return
			end
			local camera = Workspace.CurrentCamera
			if not camera then
				return
			end
			local ray = camera:ViewportPointToRay(viewportPosition.X, viewportPosition.Y)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { LocalPlayer.Character }
			local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			if not result or result.Position.Y <= Workspace.FallenPartsDestroyHeight + 5 then
				if os.clock() - ClickState.LastNotice > 4 then
					ClickState.LastNotice = os.clock()
					notify("Click Destination", "No valid destination", 2)
				end
				return
			end
			local target = standPosition(result.Position)
			showMarker(target)
			for index = #Sequencer.Queue, 1, -1 do
				if Sequencer.Queue[index].owner == "ManualClick" then
					table.remove(Sequencer.Queue, index)
				end
			end
			local current = Sequencer.Current
			if current and current.class ~= "Manual" and current.class ~= "Emergency" then
				current.cancelled = true
				current.requeueOnCancel = true
			end
			submitJob({
				owner = "ManualClick", target = "click", class = "Manual", moves = true, requeueOnCancel = false,
				run = function(shouldStop)
					moveTo(target, shouldStop)
				end,
			})
		end

		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed or not FarmState.Flags.ClickDestination then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				pcall(handleClickDestination, UserInputService:GetMouseLocation())
			end
		end))
		track(UserInputService.TouchTapInWorld:Connect(function(position, processedByUI)
			if processedByUI or not FarmState.Flags.ClickDestination then
				return
			end
			local inset = GuiService:GetGuiInset()
			pcall(handleClickDestination, Vector2.new(position.X, position.Y + inset.Y))
		end))

		track(LocalPlayer.Idled:Connect(function()
			if FarmState.Flags.AntiAfk then
				pcall(function()
					local virtualUser = game:GetService("VirtualUser")
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new())
				end)
			end
		end))

		local Stats = { Dirty = true, Folder = nil, Connections = {}, Leader = nil, Attributes = nil }
		local function markDirty()
			Stats.Dirty = true
		end
		local function dropStatConnections()
			for _, connection in ipairs(Stats.Connections) do
				pcall(function()
					connection:Disconnect()
				end)
			end
			Stats.Connections = {}
		end
		local function hookStat(stat)
			if stat:IsA("ValueBase") then
				table.insert(Stats.Connections, stat.Changed:Connect(markDirty))
			end
		end
		local function hookFolder(folder)
			dropStatConnections()
			Stats.Folder = folder
			if folder then
				for _, stat in ipairs(folder:GetChildren()) do
					hookStat(stat)
				end
				table.insert(Stats.Connections, folder.ChildAdded:Connect(function(stat)
					hookStat(stat)
					markDirty()
				end))
				table.insert(Stats.Connections, folder.ChildRemoved:Connect(markDirty))
			end
			markDirty()
		end
		onCleanup(dropStatConnections)
		track(LocalPlayer.AttributeChanged:Connect(markDirty))
		track(LocalPlayer.ChildAdded:Connect(markDirty))
		task.spawn(function()
			LocalPlayer:WaitForChild("leaderstats", 30)
			markDirty()
		end)

		local function statValueText(value)
			local kind = type(value)
			if kind == "number" then
				return formatNumber(value)
			end
			if kind == "string" then
				if imToNumber(value) ~= nil then
					return formatNumber(value)
				end
				return value
			end
			return describeValue(value)
		end

		local function rebuildStatistics()
			local lines = {}
			if Stats.Folder then
				for _, stat in ipairs(Stats.Folder:GetChildren()) do
					if stat:IsA("ValueBase") then
						table.insert(lines, { stat.Name, statValueText(stat.Value) })
					end
				end
			end
			table.sort(lines, function(a, b)
				return a[1] < b[1]
			end)
			local leaderText = {}
			for _, line in ipairs(lines) do
				table.insert(leaderText, line[1] .. ": " .. line[2])
			end
			local attributeLines = {}
			for name, value in pairs(LocalPlayer:GetAttributes()) do
				table.insert(attributeLines, { name, statValueText(value) })
			end
			table.sort(attributeLines, function(a, b)
				return a[1] < b[1]
			end)
			local attributeText = {}
			for _, line in ipairs(attributeLines) do
				table.insert(attributeText, line[1] .. ": " .. line[2])
			end
			if Stats.Leader then
				Stats.Leader:SetContent(#leaderText > 0 and table.concat(leaderText, "\n") or "No data")
			end
			if Stats.Attributes then
				Stats.Attributes:SetContent(#attributeText > 0 and table.concat(attributeText, "\n") or "No data")
			end
		end

		setLoop("StatisticsRefresh", nil, 0.7, function()
			local folder = LocalPlayer:FindFirstChild("leaderstats")
			if folder ~= Stats.Folder then
				hookFolder(folder)
			end
			if Stats.Dirty then
				Stats.Dirty = false
				rebuildStatistics()
			end
		end)

		local Registry = {}
		local Panels = {}

		local function newTab(name)
			local tab = Window:CreateTab({ Name = name })
			table.insert(Handle.Tabs, tab)
			if not Handle.Tab then
				Handle.Tab = tab
			end
			return tab
		end

		local function flagToggle(tab, name, description, flagKey, default, automation)
			local object = tab:CreateToggle({
				Name = name,
				Description = description,
				Flag = FlagPrefix .. flagKey,
				CurrentValue = default,
				Callback = function(state)
					FarmState.Flags[flagKey] = state and true or false
					if state then
						FarmState.Paused[flagKey] = nil
						if flagKey == "Master" then
							FarmState.Paused.Tutorial = nil
							FarmState.Paused.Speed = nil
							FarmState.Paused.Rebirth = nil
						end
					else
						pruneQueue()
					end
				end,
			})
			FarmState.Flags[flagKey] = object.State() and true or false
			if automation ~= false then
				table.insert(Registry, object)
			end
			return object
		end

		local function selectionDropdown(tab, name, description, flagKey, options, default, selectionKey)
			local object = tab:CreateDropdown({
				Name = name,
				Description = description,
				Options = options,
				CurrentOption = default,
				Flag = FlagPrefix .. flagKey,
				Callback = function(option)
					if type(option) == "string" and table.find(options, option) then
						FarmState.Selections[selectionKey] = option
					end
				end,
			})
			local state = object.State()
			if type(state) ~= "string" or not table.find(options, state) then
				object:Set(default)
				state = default
			end
			FarmState.Selections[selectionKey] = state
			return object
		end

		local debounceUntil = {}
		local function debounced(key, fn)
			return function()
				if os.clock() < (debounceUntil[key] or 0) then
					return
				end
				debounceUntil[key] = os.clock() + 0.5
				fn()
			end
		end

		local function makePanel(tab, key, title)
			local _, _, _, controller = tab:CreateParagraph({ Title = title, Content = "No data" })
			Panels[key] = controller
			return controller
		end

		local function notifyOnlyToggle(tab, name, description, flagKey)
			return tab:CreateToggle({
				Name = name,
				Description = description,
				Flag = FlagPrefix .. flagKey,
				CurrentValue = false,
				Callback = function(state)
					if state then
						notify(name, "Unverified: needs more data", 4)
					end
				end,
			})
		end

		local function stopAll()
			for _, object in ipairs(Registry) do
				pcall(function()
					object.Set(false)
				end)
			end
			for _, key in ipairs({ "Master", "Tutorial", "Kick", "Place", "Collect", "Upgrade", "BuyWeights", "Speed", "Rebirth", "Train", "BattlePass", "FreeGift", "BonusTap" }) do
				FarmState.Flags[key] = false
			end
			clearQueue()
			local _, humanoid, rootPart = getCharacter()
			if humanoid and rootPart then
				pcall(function()
					humanoid:MoveTo(rootPart.Position)
				end)
			end
			releaseTween()
			hideMarker()
		end

		local function cancelManualMovement()
			for index = #Sequencer.Queue, 1, -1 do
				local owner = Sequencer.Queue[index].owner
				if owner == "ManualClick" or owner == "MoveToSelected" then
					table.remove(Sequencer.Queue, index)
				end
			end
			local current = Sequencer.Current
			if current and (current.owner == "ManualClick" or current.owner == "MoveToSelected") then
				current.cancelled = true
				current.requeueOnCancel = false
			end
			local _, humanoid, rootPart = getCharacter()
			if humanoid and rootPart then
				pcall(function()
					humanoid:MoveTo(rootPart.Position)
				end)
			end
			hideMarker()
		end

		local function teleportTargetPosition(name)
			if name == "Kick Ready Area" then
				local part = resolve(Workspace, "Areas", "KickReady")
				return part and groundPoint(part) or nil
			elseif name == "Collect Zone" then
				local part = resolve(Workspace, "Zones", "CollectZone")
				return part and groundPoint(part) or nil
			elseif name == "Weight Shop" then
				local part = resolve(Workspace, "Shops", "WeightShop", "TouchPart")
				return part and groundAt(part.Position) or nil
			elseif name == "Speed Shop" then
				local part = resolve(Workspace, "Shops", "SpeedShop", "TouchPart")
				return part and groundAt(part.Position) or nil
			elseif name == "My Plot" then
				local plot = getPlot()
				local position = plot and getPosition(plot) or nil
				return position and groundAt(position) or nil
			end
			return nil
		end

		local statsTab = newTab("Statistics")
		local _, _, _, leaderController = statsTab:CreateParagraph({ Title = "Leaderstats", Content = "No data" })
		local _, _, _, attributeController = statsTab:CreateParagraph({ Title = "Player Attributes", Content = "No data" })
		Stats.Leader = leaderController
		Stats.Attributes = attributeController

		local farmTab = newTab("Auto Farm")
		farmTab:CreateSection({ Name = "Master", Description = "Follows earn, spend, unlock, rebirth" })
		flagToggle(farmTab, "Auto Progress", "Runs the whole chain in order: tutorial, kick, place, collect, upgrade, buy weights, speed, rebirth and train. Rebirth runs only when its requirement is met. Individual toggles keep working when this is off.", "Master", false)
		farmTab:CreateSection({ Name = "Brainrots", Description = "Kick, place, collect, upgrade" })
		flagToggle(farmTab, "Auto Kick", "Walks to workspace.Areas.KickReady, kicks through the game's GameHandler or ref_KickEvent, runs to workspace.Zones.CollectZone, collects, then walks back to workspace.Areas.KickReady (GameHandler.lua).", "Kick", false)
		flagToggle(farmTab, "Auto Place Brainrots", "Equips the best held brainrot and places it in a free plot slot with rev_S_Interact (PlacementController.lua).", "Place", false)
		flagToggle(farmTab, "Auto Collect Cash", "Touches each slot button that holds cash with its TouchInterest when it exists, without stepping on it, then fires rev_B_Collect only if cash is still there (PlacedVisualizer.lua).", "Collect", false)
		flagToggle(farmTab, "Auto Upgrade Brainrots", "Keeps upgrading the cheapest affordable placed brainrot with rev_B_Upgrade until your cash is not enough, using the slot button TouchInterest when it exists and the game's GetCostForUpgrade (PlacedVisualizer.lua).", "Upgrade", false)
		selectionDropdown(farmTab, "Minimum Rarity", "Only brainrots at or above this rarity are placed. Order comes from RarityData.AllRarities. The lowest rarity means no filter.", "MinRarity", GameData.RarityOrder, GameData.RarityOrder[1], "MinimumRarity")
		farmTab:CreateButton({
			Name = "Equip Best", Description = "Fires rev_EBRequest, the game's own Equip Best button (NewInventory.lua). The game limits it to once per 15 seconds.", Interact = "Equip",
			Callback = debounced("EquipBest", function()
				submitJob({ owner = "EquipBest", target = "equipbest", class = "Manual", moves = false, requeueOnCancel = false,
					run = function()
						gateFire("EBRequest")
					end })
			end),
		})
		makePanel(farmTab, "Farm", "Farm Status")

		local trainTab = newTab("Training")
		flagToggle(trainTab, "Auto Train", "Equips the best owned weight with rev_WeightEquip and holds the lifting tool to gain kick power (WeightController.lua, SquatTool.lua).", "Train", false)
		makePanel(trainTab, "Training", "Training Status")

		local shopTab = newTab("Shop")
		local weightOptions = { "Next Affordable" }
		for _, name in ipairs(GameData.WeightOrder) do
			table.insert(weightOptions, name)
		end
		flagToggle(shopTab, "Auto Buy Weights", "Buys the next unowned weight you can afford at workspace.Shops.WeightShop with rev_Shop_Buy (ShopController.lua).", "BuyWeights", false)
		selectionDropdown(shopTab, "Weight To Buy", "Next Affordable buys the cheapest unowned weight you can pay for. A name targets only that weight. Prices come from WeightsData.", "WeightTarget", weightOptions, "Next Affordable", "WeightTarget")
		shopTab:CreateButton({
			Name = "Buy Selected Weight", Description = "Buys the selected weight once if it is unowned and affordable.", Interact = "Buy",
			Callback = debounced("BuyWeight", function()
				local name = nextWeightTarget()
				if not name then
					notify("Shop", "Nothing affordable to buy", 3)
					return
				end
				submitJob({ owner = "ManualBuy", target = name, class = "Manual", moves = true, requeueOnCancel = false,
					run = function(shouldStop)
						local touchPart = resolve(Workspace, "Shops", "WeightShop", "TouchPart")
						if touchPart and moveTo(groundAt(touchPart.Position), shouldStop) then
							gateFire("Shop_Buy", "WeightShop", name)
						end
					end })
			end),
		})
		makePanel(shopTab, "Shop", "Shop Status")

		local rebirthTab = newTab("Rebirth and Progress")
		flagToggle(rebirthTab, "Auto Speed Upgrade", "Buys one speed level at workspace.Shops.SpeedShop with rev_SPEED_UPGRADE when the cost from SpeedData is affordable (SpeedServiceClient.lua).", "Speed", false)
		local rebirthConfirmed = false
		local rebirthToggle = nil
		rebirthToggle = rebirthTab:CreateToggle({
			Name = "Auto Rebirth",
			Description = "Fires rev_RebirthRequest when kick level and kick mastery meet the requirement (RebirthServiceClient.lua). Rebirth can cost mastery and resets kick power.",
			Flag = FlagPrefix .. "Rebirth",
			CurrentValue = false,
			Callback = function(state)
				if state and not rebirthConfirmed then
					FarmState.Flags.Rebirth = false
					Gui:ConfirmationAction({
						Title = "Auto Rebirth",
						Message = "Rebirth can spend kick mastery and reset kick power. Enable automatic rebirth?",
						ConfirmText = "Enable",
						CancelText = "Cancel",
						OnConfirm = function()
							rebirthConfirmed = true
							if rebirthToggle then
								rebirthToggle.Set(true)
							end
						end,
						OnCancel = function()
							if rebirthToggle then
								rebirthToggle.Set(false)
							end
						end,
					})
					return
				end
				FarmState.Flags.Rebirth = state and true or false
				if state then
					FarmState.Paused.Rebirth = nil
				else
					pruneQueue()
				end
			end,
		})
		FarmState.Flags.Rebirth = false
		table.insert(Registry, rebirthToggle)
		rebirthTab:CreateButton({
			Name = "Rebirth Now", Description = "Fires rev_RebirthRequest once if the requirement is met. Uses a confirmation because rebirth resets progress.", Interact = "Rebirth",
			Callback = debounced("RebirthNow", function()
				Gui:ConfirmationAction({
					Title = "Rebirth",
					Message = "Rebirth now? This can spend kick mastery and reset kick power.",
					ConfirmText = "Rebirth",
					CancelText = "Cancel",
					OnConfirm = function()
						if rebirthReady() then
							submitJob(rebirthJob("Manual"))
						else
							notify("Rebirth", "Requirement not met yet", 3)
						end
					end,
				})
			end),
		})
		makePanel(rebirthTab, "NextGoal", "Next Goal")

		local progressTab = newTab("Progress Skip")
		local progressToggles = {}
		table.insert(progressToggles, flagToggle(progressTab, "Auto Tutorial", "Completes the tutorial by normal play in order: kick, place, collect, upgrade, buy a weight, train, speed upgrades (TutorialServiceClient.lua). It never sends TutorialStep itself.", "Tutorial", true))
		table.insert(progressToggles, flagToggle(progressTab, "Auto Claim Battle Pass", "Claims reached free tiers with ref_BattlePassAttemptClaim(tier, \"Free\") when the pass state allows it (BattlePassController.lua).", "BattlePass", true))
		table.insert(progressToggles, flagToggle(progressTab, "Auto Claim Free Gift", "Asks rev_CheckFree and claims with rev_ClaimFree when the game reports it unclaimed (FreeItem.lua).", "FreeGift", true))
		progressTab:CreateButton({
			Name = "Skip Tutorial", Description = "Not available: the game does not offer this skip.", Interact = "Skip",
			Callback = debounced("SkipTutorial", function()
				notify("Skip Tutorial", "Not available: the game does not offer this skip", 4)
			end),
		})
		makePanel(progressTab, "Progress", "Progress Status")

		local teleportTab = newTab("Teleport")
		local movementOptions = { "Click To Move", "Teleport", "Tween" }
		selectionDropdown(teleportTab, "Movement Method", "Click To Move walks with Humanoid:MoveTo, Teleport jumps instantly, Tween glides at your current walk speed.", "MovementMethod", movementOptions, "Click To Move", "MovementMethod")
		local clickToggle = teleportTab:CreateToggle({
			Name = "Click Destination", Description = "When on, the next click or tap in the world sends your character there with the selected method.",
			CurrentValue = false,
			Callback = function(state)
				FarmState.Flags.ClickDestination = state and true or false
				if not state then
					for index = #Sequencer.Queue, 1, -1 do
						if Sequencer.Queue[index].owner == "ManualClick" then
							table.remove(Sequencer.Queue, index)
						end
					end
				end
			end,
		})
		table.insert(Registry, clickToggle)
		flagToggle(teleportTab, "Show Destination Marker", "Shows a small marker at the clicked destination until the movement finishes.", "ShowMarker", true, false)
		flagToggle(teleportTab, "Use Pathfinding", "Follows PathfindingService waypoints when using Click To Move.", "UsePathfinding", false, false)
		teleportTab:CreateSlider({
			Name = "Tween Speed Multiplier", Description = "Multiplies your current walk speed for Tween moves.", Range = { 0.25, 4 }, Increment = 0.05,
			CurrentValue = 1, Suffix = "x", Flag = FlagPrefix .. "TweenSpeed",
			Callback = function(value)
				FarmState.Numbers.TweenSpeedMultiplier = value
			end,
		})
		teleportTab:CreateSlider({
			Name = "Arrival Distance", Description = "How close counts as arrived for Click To Move.", Range = { 2, 20 }, Increment = 1,
			CurrentValue = 4, Suffix = " studs", Flag = FlagPrefix .. "ArrivalDistance",
			Callback = function(value)
				FarmState.Numbers.ArrivalDistance = value
			end,
		})
		teleportTab:CreateSlider({
			Name = "Move Timeout", Description = "Seconds before a Click To Move gives up and falls back to Tween.", Range = { 5, 60 }, Increment = 1,
			CurrentValue = 20, Suffix = " s", Flag = FlagPrefix .. "MoveTimeout",
			Callback = function(value)
				FarmState.Numbers.MoveTimeout = value
			end,
		})
		selectionDropdown(teleportTab, "Teleport Target", "Verified locations from the game files: kick area, collect zone, shops and your plot.", "TeleportTarget", { "Kick Ready Area", "Collect Zone", "Weight Shop", "Speed Shop", "My Plot" }, "Kick Ready Area", "TeleportTarget")
		teleportTab:CreateButton({
			Name = "Move To Selected", Description = "Moves to the selected target with the selected Movement Method.", Interact = "Move",
			Callback = debounced("MoveSelected", function()
				local name = FarmState.Selections.TeleportTarget
				submitJob({ owner = "MoveToSelected", target = name, class = "Manual", moves = true, requeueOnCancel = false,
					run = function(shouldStop)
						local position = teleportTargetPosition(name)
						if not position then
							notify("Teleport", "Target not found: " .. tostring(name), 3)
							return
						end
						moveTo(position, shouldStop)
					end })
			end),
		})
		teleportTab:CreateButton({
			Name = "Cancel Movement", Description = "Cancels only the manual click or selected-target movement.", Interact = "Cancel",
			Callback = debounced("CancelMove", cancelManualMovement),
		})

		local utilsTab = newTab("Utils")
		utilsTab:CreateButton({
			Name = "Stop All Automation", Description = "Turns every automation toggle off, clears the job queue, cancels the running job and stops movement.", Interact = "Stop",
			Callback = debounced("StopAll", stopAll),
		})
		flagToggle(utilsTab, "Anti AFK", "Sends a small input when Roblox reports you idle.", "AntiAfk", false, false)

		local experimentalTab = newTab("Experimental")
		flagToggle(experimentalTab, "Auto Bonus Tap", "Warning: fires rev_TaviMishkal while a lifting tool is held. The bonus button trigger is not fully verified, so the server may ignore it (KickUpgradesUI.lua).", "BonusTap", false)
		notifyOnlyToggle(experimentalTab, "Auto Claim Advent Calendar", "Warning: rev_AdventCalendarClaim depends on daily task state that is not fully verified (AdventCalendarUI.lua).", "Advent")
		notifyOnlyToggle(experimentalTab, "Auto Collect Good List", "Warning: rev_GoodList_Request takes a table whose state fields are not fully verified (GoodListClient.lua).", "GoodList")

		local function farmText()
			local scan = scanPlot()
			local used = 0
			local total = 0
			if scan then
				total = scan.count
				for _, slot in pairs(scan.slots) do
					if slot.model then
						used = used + 1
					end
				end
			end
			local balance = getBalance()
			return table.concat({
				"Action: " .. FarmState.CurrentAction,
				"Queue: " .. #Sequencer.Queue,
				"Balance: " .. (balance and formatNumber(balance) or "No data"),
				"Slots used: " .. used .. "/" .. total,
				"Kicks: " .. Live.Counters.Kicks .. " | Places: " .. Live.Counters.Places,
				"Collects: " .. Live.Counters.Collects .. " | Upgrades: " .. Live.Counters.Upgrades,
				"Minimum Rarity: " .. FarmState.Selections.MinimumRarity,
			}, "\n")
		end

		local function trainText()
			local equipped, owned = getWeights()
			return table.concat({
				"Equipped weight: " .. tostring(equipped or "No data"),
				"Owned weights: " .. #(owned or {}),
				"Best owned: " .. tostring(bestOwnedWeight() or "None"),
				"Kick level: " .. (getKickLevel() and formatNumber(getKickLevel()) or "No data"),
			}, "\n")
		end

		local function shopText()
			local name, cost = nextWeightTarget()
			return table.concat({
				"Selection: " .. FarmState.Selections.WeightTarget,
				"Next buy: " .. (name and (name .. " for " .. formatNumber(cost)) or "Nothing affordable"),
				"Purchases: " .. Live.Counters.Purchases,
			}, "\n")
		end

		local function nextGoalText()
			local lines = {}
			local level = getRebirthLevel()
			local kickLevel = getKickLevel()
			if level then
				if level >= GameData.Rebirth.MAX_REBIRTH then
					table.insert(lines, "Rebirth: maximum reached")
				else
					local requirement = getRebirthRequirement(level + 1)
					local remaining = math.max(requirement - (kickLevel or 0), 0)
					local masteryCost = getRebirthMasteryCost(level + 1)
					table.insert(lines, "Next rebirth " .. (level + 1) .. ": kick level " .. formatNumber(kickLevel or 0) .. " / " .. formatNumber(requirement) .. ", remaining " .. formatNumber(remaining))
					table.insert(lines, "Mastery: " .. formatNumber(getKickMastery() or 0) .. " / " .. formatNumber(masteryCost))
				end
			else
				table.insert(lines, "Rebirth: No data")
			end
			local balance = getBalance()
			local _, owned = getWeights()
			local ownedSet = {}
			for _, name in ipairs(owned or {}) do
				ownedSet[name] = true
			end
			local nextName = nil
			for _, name in ipairs(GameData.WeightOrder) do
				if not ownedSet[name] then
					nextName = name
					break
				end
			end
			if nextName then
				local cost = imToNumber(GameData.Weights.Weights[nextName].Cost) or 0
				table.insert(lines, "Next weight " .. nextName .. ": cost " .. formatNumber(cost) .. ", have " .. formatNumber(balance or 0) .. ", remaining " .. formatNumber(math.max(cost - (balance or 0), 0)))
			else
				table.insert(lines, "Weights: all owned")
			end
			local speedLevel = getSpeedLevel()
			if speedLevel then
				local cost = GameData.Formulas.SpeedCostForLevel(speedLevel)
				table.insert(lines, "Next speed level " .. (speedLevel + 1) .. ": cost " .. formatNumber(cost) .. ", remaining " .. formatNumber(math.max(cost - (balance or 0), 0)))
			end
			return table.concat(lines, "\n")
		end

		local function progressText()
			local active, step = tutorialActive()
			local lines = {}
			if active then
				local needs = GameData.Inferred.TutorialStepActions[step]
				local names = {}
				for name in pairs(needs or {}) do
					table.insert(names, name)
				end
				table.sort(names)
				table.insert(lines, "Tutorial step: " .. step .. "/" .. GameData.Progression.Tutorial.TotalSteps)
				table.insert(lines, "Required action: " .. (#names > 0 and table.concat(names, ", ") or "Wait"))
			else
				table.insert(lines, "Tutorial: complete or not active")
			end
			table.insert(lines, "Available skips: none offered by the game")
			table.insert(lines, "Claims made: " .. Live.Counters.Claims)
			local blocked = {}
			for key, value in pairs(FarmState.Paused) do
				if value then
					table.insert(blocked, key)
				end
			end
			table.sort(blocked)
			table.insert(lines, "Paused: " .. (#blocked > 0 and table.concat(blocked, ", ") or "none"))
			return table.concat(lines, "\n")
		end

		setLoop("StatusRefresh", nil, 1, function()
			local texts = { Farm = farmText, Training = trainText, Shop = shopText, NextGoal = nextGoalText, Progress = progressText }
			for key, builder in pairs(texts) do
				local panel = Panels[key]
				if panel then
					local okText, text = pcall(builder)
					if okText then
						panel:SetContent(text)
					end
				end
			end
		end)

		for _, object in ipairs(progressToggles) do
			pcall(function()
				object.Set(true)
			end)
		end

		task.spawn(function()
			task.wait(3)
			if unloaded then
				return
			end
			local found, missing = resolveRemotes()
			local names = {}
			for index = 1, math.min(3, #missing) do
				table.insert(names, missing[index])
			end
			notify("Startup Check", "Remotes found: " .. found .. ", missing: " .. #missing .. (#names > 0 and (" (" .. table.concat(names, ", ") .. ")") or ""), 6)
		end)
	end

	local okSetup, errSetup = pcall(setup)
	if not okSetup then
		notify("Setup Error", tostring(errSetup), 8)
	end
	return Handle
end

return Framework