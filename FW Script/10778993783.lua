local Framework = {}

local function buildConfig(GearTierData)
local v_u_1 = {}
local v2 = Color3.fromRGB
v_u_1.ZoneLength = 112
v_u_1.TrackY = -30
v_u_1.TrackHalf = 50
v_u_1.MaxArmy = 8
v_u_1.BaseArmyCap = 4
v_u_1.StartSlots = 6
v_u_1.MaxSlots = 20
v_u_1.FirstBagCost = 50
v_u_1.OfflineCap = 43200
v_u_1.Zones = {
	{
		["name"] = "Forest",
		["power"] = 0,
		["color"] = nil,
		["color"] = v2(60, 190, 60)
	},
	{
		["name"] = "Savanna",
		["power"] = 350,
		["color"] = nil,
		["color"] = v2(232, 170, 40)
	},
	{
		["name"] = "Desert",
		["power"] = 3000,
		["color"] = nil,
		["color"] = v2(232, 140, 60)
	},
	{
		["name"] = "Jungle",
		["power"] = 25000,
		["color"] = nil,
		["color"] = v2(30, 140, 70)
	},
	{
		["name"] = "Tundra",
		["power"] = 150000,
		["color"] = nil,
		["color"] = v2(120, 190, 255)
	},
	{
		["name"] = "Volcano",
		["power"] = 1000000,
		["color"] = nil,
		["color"] = v2(232, 80, 40)
	},
	{
		["name"] = "Crystal",
		["power"] = 7500000,
		["color"] = nil,
		["color"] = v2(170, 90, 240)
	},
	{
		["name"] = "Void",
		["power"] = 60000000,
		["color"] = nil,
		["color"] = v2(60, 220, 200)
	},
	{
		["name"] = "Dino Valley",
		["power"] = 350000000,
		["color"] = nil,
		["color"] = v2(120, 170, 70)
	},
	{
		["name"] = "Toy Land",
		["power"] = 2000000000,
		["color"] = nil,
		["color"] = v2(255, 200, 60)
	},
	{
		["name"] = "Robot Factory",
		["power"] = 12000000000,
		["color"] = nil,
		["color"] = v2(150, 160, 180)
	},
	{
		["name"] = "Candy",
		["power"] = 60000000000,
		["color"] = nil,
		["color"] = v2(255, 140, 200)
	},
	{
		["name"] = "Ocean",
		["power"] = 300000000000,
		["color"] = nil,
		["color"] = v2(60, 170, 230)
	},
	{
		["name"] = "Sky",
		["power"] = 1800000000000,
		["color"] = nil,
		["color"] = v2(170, 215, 255)
	},
	{
		["name"] = "Underworld",
		["power"] = 10000000000000,
		["color"] = nil,
		["color"] = v2(200, 50, 40)
	},
	{
		["name"] = "Galaxy",
		["power"] = 75000000000000,
		["color"] = nil,
		["color"] = v2(150, 90, 255)
	},
	{
		["name"] = "Heaven",
		["power"] = 2500000000000000,
		["color"] = nil,
		["color"] = v2(255, 214, 110)
	},
	{
		["name"] = "The Rift",
		["power"] = 4.5e16,
		["color"] = nil,
		["color"] = v2(255, 60, 200)
	},
	{
		["name"] = "Chrono Realm",
		["power"] = 2.3e17,
		["color"] = nil,
		["color"] = v2(0, 236, 214)
	},
	{
		["name"] = "Celestial Empire",
		["power"] = 1.9e18,
		["color"] = nil,
		["color"] = v2(200, 130, 255)
	},
	{
		["name"] = "Sewer Mutants",
		["power"] = 2.8e19,
		["color"] = nil,
		["color"] = v2(120, 230, 70)
	},
	{
		["name"] = "Medieval",
		["power"] = 2.4e20,
		["color"] = nil,
		["color"] = v2(214, 170, 90)
	},
	{
		["name"] = "Shogun Gardens",
		["power"] = 1.4e21,
		["color"] = nil,
		["color"] = v2(255, 150, 190)
	},
	{
		["name"] = "Astral Plane",
		["power"] = 4.5e21,
		["color"] = nil,
		["color"] = v2(170, 150, 255)
	},
	{
		["name"] = "Nightmare Carnival",
		["power"] = 6.2e22,
		["color"] = nil,
		["color"] = v2(176, 84, 214)
	},
	{
		["name"] = "Kaiju Coast",
		["power"] = 5.7e23,
		["color"] = nil,
		["color"] = v2(60, 168, 170)
	},
	{
		["name"] = "Mech Command",
		["power"] = 1.8e24,
		["color"] = nil,
		["color"] = v2(240, 130, 50)
	},
	{
		["name"] = "Duality",
		["power"] = 6e24,
		["color"] = nil,
		["color"] = v2(255, 214, 110)
	}
}
v_u_1.EndPower = 2.25e26
v_u_1.Gear = {
	{
		["name"] = "Fists",
		["cost"] = 0,
		["power"] = 1,
		["rarity"] = "Common",
		["mode"] = "punch",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 220, 80),
		["models"] = {}
	},
	{
		["name"] = "Clubs",
		["cost"] = 100,
		["power"] = 4,
		["rarity"] = "Common",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 255, 255),
		["models"] = { "Club" }
	},
	{
		["name"] = "Shields",
		["cost"] = 1400,
		["power"] = 14,
		["rarity"] = "Common",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 255, 255),
		["models"] = { "Club", "Shield" }
	},
	{
		["name"] = "Swords",
		["cost"] = 11000,
		["power"] = 55,
		["rarity"] = "Uncommon",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 255, 255),
		["models"] = { "Sword", "Shield" }
	},
	{
		["name"] = "Helmets",
		["cost"] = 75000,
		["power"] = 200,
		["rarity"] = "Uncommon",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 255, 255),
		["models"] = { "Sword", "Shield", "Helmet" }
	},
	{
		["name"] = "Knights",
		["cost"] = 400000,
		["power"] = 800,
		["rarity"] = "Rare",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 255, 255),
		["models"] = {
			"Sword",
			"SteelShield",
			"Armor",
			"ArmorShoulderR",
			"ArmorShoulderL",
			"Helmet"
		}
	},
	{
		["name"] = "Berserkers",
		["cost"] = 2400000,
		["power"] = 3000,
		["rarity"] = "Rare",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 255, 255),
		["models"] = {
			"Axe",
			"SteelShield",
			"BerserkArmor",
			"BerserkArmorShoulderR",
			"BerserkArmorShoulderL",
			"HornHelm"
		}
	},
	{
		["name"] = "Royal Guard",
		["cost"] = 16000000,
		["power"] = 12000,
		["rarity"] = "Rare",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 214, 60),
		["models"] = {
			"GoldSword",
			"GoldShield",
			"GoldArmor",
			"GoldArmorShoulderR",
			"GoldArmorShoulderL",
			"GoldHelm"
		}
	},
	{
		["name"] = "Blasters",
		["cost"] = 120000000,
		["power"] = 45000,
		["rarity"] = "Epic",
		["mode"] = "shoot",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(90, 225, 255),
		["models"] = {
			"Blaster",
			"TechArmor",
			"TechArmorShoulderR",
			"TechArmorShoulderL",
			"Visor"
		}
	},
	{
		["name"] = "Thunder Hammers",
		["cost"] = 1000000000,
		["power"] = 150000,
		["rarity"] = "Epic",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 235, 80),
		["models"] = {
			"ThunderHammer",
			"ShockArmor",
			"ShockArmorShoulderR",
			"ShockArmorShoulderL",
			"ShockHelm"
		}
	},
	{
		["name"] = "Laser Cannons",
		["cost"] = 7000000000,
		["power"] = 520000,
		["rarity"] = "Epic",
		["mode"] = "shoot",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 80, 110),
		["models"] = {
			"Laser",
			"EliteArmor",
			"EliteArmorShoulderR",
			"EliteArmorShoulderL",
			"EliteHelm"
		}
	},
	{
		["name"] = "Wreckers",
		["cost"] = 60000000000,
		["power"] = 1900000,
		["rarity"] = "Epic",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 200, 90),
		["models"] = {
			"MegaWrench",
			"GatlingArmor",
			"GatlingArmorShoulderR",
			"GatlingArmorShoulderL",
			"GatlingHelm"
		}
	},
	{
		["name"] = "Plasma Troopers",
		["cost"] = 500000000000,
		["power"] = 6500000,
		["rarity"] = "Legendary",
		["mode"] = "shoot",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(90, 255, 130),
		["models"] = {
			"PlasmaCannon",
			"PlasmaArmor",
			"PlasmaArmorShoulderR",
			"PlasmaArmorShoulderL",
			"PlasmaHelm"
		}
	},
	{
		["name"] = "Frost Axes",
		["cost"] = 3500000000000,
		["power"] = 24000000,
		["rarity"] = "Legendary",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(150, 225, 255),
		["models"] = {
			"FrostAxe",
			"FrostArmor",
			"FrostArmorShoulderR",
			"FrostArmorShoulderL",
			"FrostHelm"
		}
	},
	{
		["name"] = "Rocketeers",
		["cost"] = 28000000000000,
		["power"] = 90000000,
		["rarity"] = "Legendary",
		["mode"] = "shoot",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 150, 40),
		["models"] = {
			"RocketLauncher",
			"RocketArmor",
			"RocketArmorShoulderR",
			"RocketArmorShoulderL",
			"RocketHelm"
		}
	},
	{
		["name"] = "Void Blades",
		["cost"] = 200000000000000,
		["power"] = 360000000,
		["rarity"] = "Legendary",
		["mode"] = "swing",
		["fx"] = nil,
		["models"] = nil,
		["fx"] = v2(180, 90, 255),
		["models"] = {
			"VoidArmBladeR",
			"VoidArmBladeL",
			"VoidArmor",
			"VoidArmorShoulderR",
			"VoidArmorShoulderL",
			"VoidHelm"
		}
	},
	{
		["name"] = "Divine Legion",
		["cost"] = 1300000000000000,
		["power"] = 1500000000,
		["rarity"] = "Mythical",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 240, 150),
		["outfit"] = v2(238, 232, 214),
		["models"] = {
			"DivineSpear",
			"DivineArmor",
			"DivineArmorShoulderR",
			"DivineArmorShoulderL",
			"DivineHelm"
		}
	},
	{
		["name"] = "Solar Sentinels",
		["cost"] = 7500000000000000,
		["power"] = 7000000000,
		["rarity"] = "Mythical",
		["mode"] = "punch",
		["laser"] = true,
		["fx"] = nil,
		["outfit"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 190, 70),
		["outfit"] = v2(30, 26, 26),
		["models"] = {
			"SolarGauntletR",
			"SolarGauntletL",
			"SolarArmor",
			"SolarArmorShoulderR",
			"SolarArmorShoulderL",
			"SolarHelm"
		}
	},
	{
		["name"] = "Blade Masters",
		["cost"] = 3e16,
		["power"] = 56000000000,
		["rarity"] = "Mythical",
		["mode"] = "swing",
		["laser"] = true,
		["fx"] = nil,
		["outfit"] = nil,
		["models"] = nil,
		["fx"] = v2(255, 150, 40),
		["outfit"] = v2(24, 24, 30),
		["models"] = {
			"ArmBladeR",
			"ArmBladeL",
			"ApexArmor",
			"ApexArmorShoulderR",
			"ApexArmorShoulderL",
			"ApexHelm"
		}
	},
	{
		["name"] = "Reaper",
		["cost"] = 1.9e17,
		["power"] = 350000000000,
		["rarity"] = "Godly",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v2(170, 140, 255),
		["outfit"] = v2(16, 16, 20),
		["models"] = {
			"ReaperScythe",
			"ReaperArmor",
			"ReaperArmorShoulderR",
			"ReaperArmorShoulderL",
			"ReaperHood"
		}
	}
}
v_u_1.Foods = {
	{
		["name"] = "Apple",
		["cost"] = 0,
		["luck"] = 1,
		["area"] = 1,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 44, 48)
	},
	{
		["name"] = "Mushroom Skewer",
		["cost"] = 25,
		["luck"] = 2,
		["area"] = 1,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 54, 48)
	},
	{
		["name"] = "Acorn Pie",
		["cost"] = 80,
		["luck"] = 3,
		["area"] = 1,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 164, 88)
	},
	{
		["name"] = "Corn",
		["cost"] = 240,
		["luck"] = 4,
		["area"] = 2,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 190, 30)
	},
	{
		["name"] = "Watermelon",
		["cost"] = 700,
		["luck"] = 5,
		["area"] = 2,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 70, 84)
	},
	{
		["name"] = "Drumstick",
		["cost"] = 1800,
		["luck"] = 7,
		["area"] = 2,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(206, 120, 52)
	},
	{
		["name"] = "Cactus Fruit",
		["cost"] = 4000,
		["luck"] = 10,
		["area"] = 3,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(236, 56, 130)
	},
	{
		["name"] = "Date Cake",
		["cost"] = 8000,
		["luck"] = 13,
		["area"] = 3,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 86, 44)
	},
	{
		["name"] = "Taco",
		["cost"] = 18000,
		["luck"] = 16,
		["area"] = 3,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 160, 56)
	},
	{
		["name"] = "Banana",
		["cost"] = 35000,
		["luck"] = 20,
		["area"] = 4,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(250, 204, 40)
	},
	{
		["name"] = "Coconut",
		["cost"] = 70000,
		["luck"] = 25,
		["area"] = 4,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(126, 78, 46)
	},
	{
		["name"] = "Pineapple",
		["cost"] = 130000,
		["luck"] = 30,
		["area"] = 4,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(236, 156, 36)
	},
	{
		["name"] = "Ice Pop",
		["cost"] = 240000,
		["luck"] = 35,
		["area"] = 5,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(60, 150, 255)
	},
	{
		["name"] = "Frozen Fish",
		["cost"] = 450000,
		["luck"] = 40,
		["area"] = 5,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 222, 255)
	},
	{
		["name"] = "Snow Cone",
		["cost"] = 900000,
		["luck"] = 45,
		["area"] = 5,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(90, 180, 255)
	},
	{
		["name"] = "Chili Pepper",
		["cost"] = 1800000,
		["luck"] = 55,
		["area"] = 6,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 60, 30)
	},
	{
		["name"] = "Hot Wings",
		["cost"] = 3200000,
		["luck"] = 60,
		["area"] = 6,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 120, 30)
	},
	{
		["name"] = "Lava Burger",
		["cost"] = 6500000,
		["luck"] = 70,
		["area"] = 6,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 120, 20)
	},
	{
		["name"] = "Rock Candy",
		["cost"] = 13000000,
		["luck"] = 80,
		["area"] = 7,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(190, 90, 255)
	},
	{
		["name"] = "Crystal Berry",
		["cost"] = 26000000,
		["luck"] = 85,
		["area"] = 7,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(70, 210, 255)
	},
	{
		["name"] = "Gem Cake",
		["cost"] = 55000000,
		["luck"] = 95,
		["area"] = 7,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(120, 80, 210)
	},
	{
		["name"] = "Shadow Donut",
		["cost"] = 100000000,
		["luck"] = 110,
		["area"] = 8,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(140, 60, 255)
	},
	{
		["name"] = "Void Truffle",
		["cost"] = 200000000,
		["luck"] = 120,
		["area"] = 8,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(86, 48, 140)
	},
	{
		["name"] = "Black Hole Stew",
		["cost"] = 400000000,
		["luck"] = 130,
		["area"] = 8,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(90, 40, 200)
	},
	{
		["name"] = "Fossil Cookie",
		["cost"] = 800000000,
		["luck"] = 140,
		["area"] = 9,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(214, 160, 96)
	},
	{
		["name"] = "Dino Egg",
		["cost"] = 1500000000,
		["luck"] = 150,
		["area"] = 9,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(120, 200, 110)
	},
	{
		["name"] = "Dino Ribs",
		["cost"] = 3000000000,
		["luck"] = 160,
		["area"] = 9,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(176, 78, 44)
	},
	{
		["name"] = "Gummy Bear",
		["cost"] = 5500000000,
		["luck"] = 170,
		["area"] = 10,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 70, 110)
	},
	{
		["name"] = "Brick Waffle",
		["cost"] = 11000000000,
		["luck"] = 190,
		["area"] = 10,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(236, 164, 70)
	},
	{
		["name"] = "Toy Cupcake",
		["cost"] = 20000000000,
		["luck"] = 200,
		["area"] = 10,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 220, 60)
	},
	{
		["name"] = "Bolt Cookie",
		["cost"] = 38000000000,
		["luck"] = 210,
		["area"] = 11,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(206, 148, 88)
	},
	{
		["name"] = "Battery Soda",
		["cost"] = 75000000000,
		["luck"] = 230,
		["area"] = 11,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(70, 220, 90)
	},
	{
		["name"] = "Circuit Pizza",
		["cost"] = 130000000000,
		["luck"] = 240,
		["area"] = 11,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(214, 150, 80)
	},
	{
		["name"] = "Lollipop",
		["cost"] = 240000000000,
		["luck"] = 260,
		["area"] = 12,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 100, 180)
	},
	{
		["name"] = "Donut",
		["cost"] = 400000000000,
		["luck"] = 270,
		["area"] = 12,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(232, 170, 100)
	},
	{
		["name"] = "Candy Apple",
		["cost"] = 600000000000,
		["luck"] = 290,
		["area"] = 12,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(230, 16, 70)
	},
	{
		["name"] = "Shrimp",
		["cost"] = 800000000000,
		["luck"] = 310,
		["area"] = 13,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 130, 90)
	},
	{
		["name"] = "Sushi",
		["cost"] = 1300000000000,
		["luck"] = 320,
		["area"] = 13,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(190, 130, 76)
	},
	{
		["name"] = "Crab Cake",
		["cost"] = 1600000000000,
		["luck"] = 340,
		["area"] = 13,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 154, 72)
	},
	{
		["name"] = "Lobster",
		["cost"] = 2400000000000,
		["luck"] = 360,
		["area"] = 13,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 46, 36)
	},
	{
		["name"] = "Treasure Clam",
		["cost"] = 3500000000000,
		["luck"] = 380,
		["area"] = 13,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 110, 230)
	},
	{
		["name"] = "Cloud Bun",
		["cost"] = 4500000000000,
		["luck"] = 400,
		["area"] = 14,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(236, 200, 140)
	},
	{
		["name"] = "Cotton Candy",
		["cost"] = 6500000000000,
		["luck"] = 420,
		["area"] = 14,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 214, 255)
	},
	{
		["name"] = "Star Fruit",
		["cost"] = 9000000000000,
		["luck"] = 440,
		["area"] = 14,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 214, 50)
	},
	{
		["name"] = "Sun Pancakes",
		["cost"] = 13000000000000,
		["luck"] = 460,
		["area"] = 14,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(240, 180, 90)
	},
	{
		["name"] = "Rainbow Cake",
		["cost"] = 20000000000000,
		["luck"] = 480,
		["area"] = 14,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 150, 50)
	},
	{
		["name"] = "Bone Broth",
		["cost"] = 28000000000000,
		["luck"] = 500,
		["area"] = 15,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(236, 150, 50)
	},
	{
		["name"] = "Skull Cookie",
		["cost"] = 38000000000000,
		["luck"] = 525,
		["area"] = 15,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(120, 74, 50)
	},
	{
		["name"] = "Ghost Pepper",
		["cost"] = 55000000000000,
		["luck"] = 550,
		["area"] = 15,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(176, 220, 255)
	},
	{
		["name"] = "Hellfire Ribs",
		["cost"] = 75000000000000,
		["luck"] = 575,
		["area"] = 15,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 100, 20)
	},
	{
		["name"] = "Soul Stew",
		["cost"] = 110000000000000,
		["luck"] = 600,
		["area"] = 15,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(60, 255, 190)
	},
	{
		["name"] = "Moon Cheese",
		["cost"] = 150000000000000,
		["luck"] = 625,
		["area"] = 16,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(206, 218, 255)
	},
	{
		["name"] = "Comet Pop",
		["cost"] = 220000000000000,
		["luck"] = 650,
		["area"] = 16,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(90, 200, 255)
	},
	{
		["name"] = "Galaxy Donut",
		["cost"] = 280000000000000,
		["luck"] = 675,
		["area"] = 16,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(60, 40, 120)
	},
	{
		["name"] = "Planet Burger",
		["cost"] = 400000000000000,
		["luck"] = 700,
		["area"] = 16,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(80, 150, 255)
	},
	{
		["name"] = "Cosmic Feast",
		["cost"] = 550000000000000,
		["luck"] = 725,
		["area"] = 16,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 130, 60)
	},
	{
		["name"] = "Honey Jar",
		["cost"] = 700000000000000,
		["luck"] = 750,
		["area"] = 17,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 176, 30)
	},
	{
		["name"] = "Halo Donut",
		["cost"] = 900000000000000,
		["luck"] = 775,
		["area"] = 17,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 224, 150)
	},
	{
		["name"] = "Golden Apple",
		["cost"] = 1400000000000000,
		["luck"] = 800,
		["area"] = 17,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 206, 50)
	},
	{
		["name"] = "Angel Cake",
		["cost"] = 2200000000000000,
		["luck"] = 825,
		["area"] = 17,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 206, 50)
	},
	{
		["name"] = "Ambrosia",
		["cost"] = 3800000000000000,
		["luck"] = 850,
		["area"] = 17,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 222, 90)
	},
	{
		["name"] = "Glitch Candy",
		["cost"] = 6400000000000000,
		["luck"] = 875,
		["area"] = 18,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(50, 240, 255)
	},
	{
		["name"] = "Error Burger",
		["cost"] = 1.3e16,
		["luck"] = 900,
		["area"] = 18,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(74, 46, 140)
	},
	{
		["name"] = "Rift Ramen",
		["cost"] = 2.5e16,
		["luck"] = 950,
		["area"] = 18,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(90, 30, 170)
	},
	{
		["name"] = "Infinity Fruit",
		["cost"] = 4.9e16,
		["luck"] = 975,
		["area"] = 18,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(80, 200, 255)
	},
	{
		["name"] = "Reality Cake",
		["cost"] = 1.1e17,
		["luck"] = 1000,
		["area"] = 18,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(104, 60, 190)
	},
	{
		["name"] = "Gear Cookie",
		["cost"] = 2.2e17,
		["luck"] = 1050,
		["area"] = 19,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 172, 72)
	},
	{
		["name"] = "Pocketwatch Pie",
		["cost"] = 4.4e17,
		["luck"] = 1100,
		["area"] = 19,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(194, 106, 60)
	},
	{
		["name"] = "Hourglass Sundae",
		["cost"] = 8.8e17,
		["luck"] = 1150,
		["area"] = 19,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(0, 236, 214)
	},
	{
		["name"] = "Time Tart",
		["cost"] = 1.8e18,
		["luck"] = 1200,
		["area"] = 19,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(120, 140, 255)
	},
	{
		["name"] = "Eternity Cake",
		["cost"] = 3.5e18,
		["luck"] = 1250,
		["area"] = 19,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 214, 110)
	},
	{
		["name"] = "Stardust Macaron",
		["cost"] = 5.3e18,
		["luck"] = 1300,
		["area"] = 20,
		["odds"] = 0.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 170, 230)
	},
	{
		["name"] = "Nebula Mochi",
		["cost"] = 8e18,
		["luck"] = 1350,
		["area"] = 20,
		["odds"] = 0.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 100, 255)
	},
	{
		["name"] = "Constellation Pudding",
		["cost"] = 1.2e19,
		["luck"] = 1400,
		["area"] = 20,
		["odds"] = 1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(242, 192, 80)
	},
	{
		["name"] = "Supernova Souffle",
		["cost"] = 1.8e19,
		["luck"] = 1450,
		["area"] = 20,
		["odds"] = 1.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 150, 60)
	},
	{
		["name"] = "Starcrown Cake",
		["cost"] = 2.7e19,
		["luck"] = 1500,
		["area"] = 20,
		["odds"] = 1.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(196, 128, 255)
	},
	{
		["name"] = "Plasma Pretzel",
		["cost"] = 3.4e19,
		["luck"] = 1700,
		["area"] = 20,
		["odds"] = 1.35,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(60, 236, 255)
	},
	{
		["name"] = "Quantum Waffle",
		["cost"] = 4e19,
		["luck"] = 1900,
		["area"] = 20,
		["odds"] = 1.4,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 60, 200)
	},
	{
		["name"] = "Dark Matter Brownie",
		["cost"] = 4.7e19,
		["luck"] = 2100,
		["area"] = 20,
		["odds"] = 1.45,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 80, 255)
	},
	{
		["name"] = "Wormhole Noodles",
		["cost"] = 5.6e19,
		["luck"] = 2300,
		["area"] = 20,
		["odds"] = 1.5,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 90, 220)
	},
	{
		["name"] = "Big Bang Burger",
		["cost"] = 6.6e19,
		["luck"] = 2500,
		["area"] = 20,
		["odds"] = 1.55,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 150, 50)
	},
	{
		["name"] = "Omniverse Cake",
		["cost"] = 7.8e19,
		["luck"] = 2750,
		["area"] = 20,
		["odds"] = 1.6,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 220, 120)
	},
	{
		["name"] = "Sludge Smoothie",
		["cost"] = 9e19,
		["luck"] = 3100,
		["area"] = 21,
		["odds"] = 1.65,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(110, 230, 60)
	},
	{
		["name"] = "Toxic Donut",
		["cost"] = 1.3e20,
		["luck"] = 3500,
		["area"] = 21,
		["odds"] = 1.7,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(60, 232, 40)
	},
	{
		["name"] = "Radioactive Jelly",
		["cost"] = 1.9e20,
		["luck"] = 3850,
		["area"] = 21,
		["odds"] = 1.75,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 226, 50)
	},
	{
		["name"] = "Mutant Burger",
		["cost"] = 2.8e20,
		["luck"] = 4250,
		["area"] = 21,
		["odds"] = 1.8,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(160, 80, 220)
	},
	{
		["name"] = "Biohazard Cake",
		["cost"] = 4e20,
		["luck"] = 4600,
		["area"] = 21,
		["odds"] = 1.85,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 255, 96)
	},
	{
		["name"] = "Spiced Apple Tart",
		["cost"] = 5.1e20,
		["luck"] = 5000,
		["area"] = 22,
		["odds"] = 1.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(212, 46, 40)
	},
	{
		["name"] = "Honey Mead Cake",
		["cost"] = 6.9e20,
		["luck"] = 5400,
		["area"] = 22,
		["odds"] = 1.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 184, 40)
	},
	{
		["name"] = "Plum Crown Pudding",
		["cost"] = 9.3e20,
		["luck"] = 5800,
		["area"] = 22,
		["odds"] = 2,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 66, 130)
	},
	{
		["name"] = "Dragonfruit Pie",
		["cost"] = 1.3e21,
		["luck"] = 6200,
		["area"] = 22,
		["odds"] = 2.05,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(244, 92, 160)
	},
	{
		["name"] = "Royal Feast Pie",
		["cost"] = 1.7e21,
		["luck"] = 6600,
		["area"] = 22,
		["odds"] = 2.1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(250, 202, 70)
	},
	{
		["name"] = "Sakura Dango",
		["cost"] = 2.5e21,
		["luck"] = 7000,
		["area"] = 23,
		["odds"] = 2.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(238, 118, 160)
	},
	{
		["name"] = "Matcha Mochi",
		["cost"] = 4.4e21,
		["luck"] = 7400,
		["area"] = 23,
		["odds"] = 2.2,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(126, 178, 72)
	},
	{
		["name"] = "Koi Taiyaki",
		["cost"] = 7.6e21,
		["luck"] = 7800,
		["area"] = 23,
		["odds"] = 2.25,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(240, 170, 70)
	},
	{
		["name"] = "Samurai Ramen",
		["cost"] = 1.3e22,
		["luck"] = 8200,
		["area"] = 23,
		["odds"] = 2.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(220, 60, 40)
	},
	{
		["name"] = "Shogun Bento",
		["cost"] = 2.3e22,
		["luck"] = 8600,
		["area"] = 23,
		["odds"] = 2.35,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(248, 200, 70)
	},
	{
		["name"] = "Moonbeam Jelly",
		["cost"] = 2.8e22,
		["luck"] = 9000,
		["area"] = 24,
		["odds"] = 2.4,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(206, 170, 255)
	},
	{
		["name"] = "Wisp Dumplings",
		["cost"] = 3.6e22,
		["luck"] = 9400,
		["area"] = 24,
		["odds"] = 2.45,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(80, 240, 230)
	},
	{
		["name"] = "Prism Tart",
		["cost"] = 4.5e22,
		["luck"] = 9800,
		["area"] = 24,
		["odds"] = 2.5,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(150, 96, 240)
	},
	{
		["name"] = "Aurora Parfait",
		["cost"] = 8e22,
		["luck"] = 10200,
		["area"] = 24,
		["odds"] = 2.55,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(120, 255, 170)
	},
	{
		["name"] = "Astral Elixir Cake",
		["cost"] = 2.001e23,
		["luck"] = 10600,
		["area"] = 24,
		["odds"] = 2.6,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(250, 208, 90)
	},
	{
		["name"] = "Phantom Popcorn",
		["cost"] = 2.5e23,
		["luck"] = 11000,
		["area"] = 25,
		["odds"] = 2.65,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 214, 255)
	},
	{
		["name"] = "Hellfire Corn Dog",
		["cost"] = 3.2e23,
		["luck"] = 11400,
		["area"] = 25,
		["odds"] = 2.7,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 96, 22)
	},
	{
		["name"] = "Nightmare Candy Apple",
		["cost"] = 3.9e23,
		["luck"] = 11800,
		["area"] = 25,
		["odds"] = 2.75,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(222, 34, 48)
	},
	{
		["name"] = "Spooky Slushie",
		["cost"] = 6e23,
		["luck"] = 12200,
		["area"] = 25,
		["odds"] = 2.8,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(112, 50, 190)
	},
	{
		["name"] = "Big Top Cake",
		["cost"] = 2.3e24,
		["luck"] = 12600,
		["area"] = 25,
		["odds"] = 2.85,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(250, 190, 50)
	},
	{
		["name"] = "Harbor Fish Taco",
		["cost"] = 2.9e24,
		["luck"] = 13000,
		["area"] = 26,
		["odds"] = 2.9,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(240, 180, 90)
	},
	{
		["name"] = "Kraken Sushi",
		["cost"] = 3.7e24,
		["luck"] = 13400,
		["area"] = 26,
		["odds"] = 2.95,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(200, 70, 90)
	},
	{
		["name"] = "Lighthouse Swirl",
		["cost"] = 4.6e24,
		["luck"] = 13800,
		["area"] = 26,
		["odds"] = 3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 120, 110)
	},
	{
		["name"] = "Storm Chowder",
		["cost"] = 5.8e24,
		["luck"] = 14200,
		["area"] = 26,
		["odds"] = 3.05,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(90, 200, 210)
	},
	{
		["name"] = "Kaiju Cake",
		["cost"] = 1.6e25,
		["luck"] = 14600,
		["area"] = 26,
		["odds"] = 3.1,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(70, 170, 130)
	},
	{
		["name"] = "Rocket Hot Dog",
		["cost"] = 2e25,
		["luck"] = 15000,
		["area"] = 27,
		["odds"] = 3.15,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 120, 50)
	},
	{
		["name"] = "Fuel Can Shake",
		["cost"] = 2.5e25,
		["luck"] = 15400,
		["area"] = 27,
		["odds"] = 3.2,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(230, 60, 50)
	},
	{
		["name"] = "Piston Pops",
		["cost"] = 3.1e25,
		["luck"] = 15800,
		["area"] = 27,
		["odds"] = 3.25,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(160, 190, 215)
	},
	{
		["name"] = "Reactor Curry",
		["cost"] = 3.9e25,
		["luck"] = 16200,
		["area"] = 27,
		["odds"] = 3.3,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 200, 60)
	},
	{
		["name"] = "Colossus Cake",
		["cost"] = 1.1e26,
		["luck"] = 16600,
		["area"] = 27,
		["odds"] = 3.35,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(245, 140, 50)
	},
	{
		["name"] = "Seraph Cake",
		["cost"] = 1.4e26,
		["luck"] = 17000,
		["area"] = 28,
		["odds"] = 3.4,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 236, 170)
	},
	{
		["name"] = "Devil\'s Chili",
		["cost"] = 1.8e26,
		["luck"] = 17400,
		["area"] = 28,
		["odds"] = 3.45,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 70, 24)
	},
	{
		["name"] = "Black & White Cookie",
		["cost"] = 2.3e26,
		["luck"] = 17800,
		["area"] = 28,
		["odds"] = 3.5,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(206, 212, 236)
	},
	{
		["name"] = "Forbidden Apple",
		["cost"] = 2.9e26,
		["luck"] = 18200,
		["area"] = 28,
		["odds"] = 3.55,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(226, 28, 44)
	},
	{
		["name"] = "Judgement Cake",
		["cost"] = 7.1e26,
		["luck"] = 18600,
		["area"] = 28,
		["odds"] = 3.6,
		["aura"] = nil,
		["aura"] = Color3.fromRGB(255, 200, 60)
	}
}
v_u_1.Rarity = {
	["Common"] = v2(110, 225, 90),
	["Uncommon"] = v2(90, 235, 120),
	["Rare"] = v2(80, 150, 255),
	["Epic"] = v2(190, 110, 255),
	["Legendary"] = v2(255, 190, 40),
	["Mythical"] = v2(255, 60, 70),
	["Godly"] = v2(255, 255, 255),
	["Champion"] = v2(195, 28, 45),
	["Transcendent"] = v2(255, 242, 140),
	["Ultimate"] = v2(235, 95, 15),
	["Eternal"] = v2(60, 235, 205),
	["Immortal"] = v2(255, 64, 170),
	["Secret"] = v2(225, 190, 255),
	["Titan"] = v2(255, 130, 0),
	["Primordial"] = v2(255, 38, 38),
	["Exclusive"] = v2(255, 120, 215)
}
v_u_1.Animals = {}
v_u_1.AnimalOrder = {}
local v3 = {
	{
		"Common",
		4,
		60,
		0
	},
	{
		"Rare",
		7.5,
		28,
		0.6
	},
	{
		"Epic",
		13,
		10,
		0.8
	},
	{
		"Legendary",
		22,
		2,
		1
	},
	{
		"Mythical",
		40,
		0.4,
		1.1
	},
	{
		"Godly",
		70,
		0.0502,
		1.2
	},
	{
		"Secret",
		5000,
		0.00010048,
		1.2
	},
	{
		"Secret",
		12000,
		0.00002512,
		1.2
	}
}
local v4 = {
	["early"] = {
		"Common",
		"Rare",
		"Epic",
		"Legendary",
		"Mythical",
		"Godly"
	},
	[13] = {
		"Epic",
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent"
	},
	[14] = {
		"Epic",
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent"
	},
	[15] = {
		"Epic",
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent"
	},
	[16] = {
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate"
	},
	[17] = {
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate"
	},
	[18] = {
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate"
	},
	[19] = {
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate"
	},
	[20] = {
		"Legendary",
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate"
	},
	[21] = {
		"Mythical",
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate",
		"Eternal"
	},
	[22] = {
		"Godly",
		"Champion",
		"Transcendent",
		"Ultimate",
		"Eternal",
		"Immortal"
	},
	[23] = {
		"Champion",
		"Transcendent",
		"Ultimate",
		"Eternal",
		"Immortal",
		"Immortal"
	},
	[24] = {
		"Transcendent",
		"Transcendent",
		"Ultimate",
		"Ultimate",
		"Eternal",
		"Immortal"
	},
	[25] = {
		"Transcendent",
		"Ultimate",
		"Ultimate",
		"Eternal",
		"Immortal",
		"Immortal"
	},
	[26] = {
		"Ultimate",
		"Ultimate",
		"Eternal",
		"Eternal",
		"Immortal",
		"Immortal"
	},
	[27] = {
		"Ultimate",
		"Eternal",
		"Eternal",
		"Immortal",
		"Immortal",
		"Immortal"
	},
	[28] = {
		"Eternal",
		"Eternal",
		"Immortal",
		"Immortal",
		"Immortal",
		"Titan"
	}
}
local v5 = {
	["Anglerfish"] = 0.0490304,
	["Seahorse"] = 0.00980608,
	["Kraken"] = 0.00196122,
	["Griffin"] = 0.0326803,
	["Pegasus"] = 0.00653606,
	["Rainbow Serpent"] = 0.00163401,
	["Reaper"] = 0.0245077,
	["Gargoyle"] = 0.00490154,
	["Bone Dragon"] = 0.00130708,
	["Star Jelly"] = 0.0176046,
	["Cosmic Mantis"] = 0.00352092,
	["Meteor Turtle"] = 0.00110029,
	["Celestial Moth"] = 0.000586819,
	["Eclipse Hydra"] = 0.0000880229,
	["Golden Stag"] = 0.0125738,
	["Seraph Lion"] = 0.00251475,
	["Cloud Whale"] = 0.00097796,
	["Archangel Dragon"] = 0.000293388,
	["Seraphim"] = 0.0000586776,
	["Rift Wolf"] = 0.00880117,
	["Prism Serpent"] = 0.00176023,
	["Fractal Rhino"] = 0.000880117,
	["Neon Titan"] = 0.000176023,
	["Error 404"] = 0.0000440058,
	["Infinity Dragon"] = 0.0000176023,
	["Hourglass Behemoth"] = 0.00586719,
	["Pendulum Scorpion"] = 0.00117344,
	["Chrono Mammoth"] = 0.000586719,
	["Paradox Phoenix"] = 0.000117344,
	["Epoch Leviathan"] = 0.0000293359,
	["Chrono Dragon"] = 0.0000117344,
	["Singularity Wolf"] = 0.00440059,
	["Constellation Basilisk"] = 0.000880117,
	["Aurora Pegasus"] = 0.000440059,
	["Astral Colossus"] = 0.0000880117,
	["Empyrean Leviathan"] = 0.0000220029,
	["Emperor Dragon"] = 8.80117e-6,
	["Sludge Crab"] = 0.00352047,
	["Rust Snapper"] = 0.000704094,
	["Sludge Wyrm"] = 0.000352047,
	["Toxic Hydra"] = 0.0000704094,
	["Rat King"] = 0.0000176023,
	["Biohazard Kraken"] = 7.04094e-6,
	["Shield Beetle"] = 0.00281638,
	["Nightmare Destrier"] = 0.000563275,
	["Bastion Tortoise"] = 0.000281638,
	["Belfry Bat"] = 0.0000563275,
	["Crownfire Dragon"] = 0.0000140818,
	["Sunforged Phoenix"] = 5.63275e-6,
	["Blade Mantis"] = 0.0022531,
	["Phantom Shogun"] = 0.00045062,
	["Oni Boar"] = 0.00022531,
	["Guardian Lion"] = 0.000045062,
	["Nine-Tailed Kitsune"] = 0.0000112654,
	["Thunder Raiju"] = 4.5062e-6,
	["Prism Stag"] = 0.00180248,
	["Star Weaver"] = 0.000360496,
	["Oracle Owl"] = 0.000180248,
	["Aurora Whale"] = 0.0000360496,
	["Starfall Wyrm"] = 9.01232e-6,
	["Astral Archon"] = 3.60496e-6,
	["Hellfire Tiger"] = 0.00144198,
	["Ghost Train"] = 0.000288397,
	["Executioner Mantis"] = 0.000144198,
	["Nightmare Chimera"] = 0.0000288397,
	["Carnage Hydra"] = 7.20986e-6,
	["Wheel of Dread"] = 2.88397e-6,
	["Bonecrest"] = 0.00115358,
	["Towerbreaker"] = 0.000230718,
	["Stormspine"] = 0.000115358,
	["Dreadwing"] = 0.0000230718,
	["Trench Horror"] = 5.76789e-6,
	["Abyssal King"] = 2.30718e-6,
	["Railgun Raptor"] = 0.000922867,
	["Siege Mammoth"] = 0.000184574,
	["Turbine Wyvern"] = 0.0000922867,
	["Harbor Guardian"] = 0.0000184574,
	["Twin Hammer"] = 4.61431e-6,
	["Omega Colossus"] = 1.84574e-6,
	["Oathkeeper"] = 0.000738291,
	["Oathbreaker"] = 0.00014766,
	["Scales of Judgement"] = 0.0000738291,
	["Armageddon"] = 1.4766e-6,
	["Radiance"] = 1.4074e-7,
	["Ruin"] = 1.4074e-7
}
local v6 = {
	[16] = {
		4,
		7.5,
		15,
		30,
		70,
		220
	},
	[17] = {
		4,
		7.5,
		16,
		32,
		82,
		310
	},
	[18] = {
		4,
		7.5,
		17,
		35,
		96,
		440
	},
	[19] = {
		4,
		7.5,
		17.5,
		38,
		108,
		560
	},
	[20] = {
		4,
		7.5,
		18,
		40,
		120,
		700
	},
	[28] = {
		4,
		7.5,
		18,
		40,
		700,
		12000,
		80000,
		80000
	}
}
for v7, v8 in {
	{
		"Chicken",
		"Rabbit",
		"Fox",
		"Deer",
		"Bear",
		"Spirit Wolf"
	},
	{
		"Zebra",
		"Giraffe",
		"Lion",
		"Elephant",
		"Rhino",
		"Hippo"
	},
	{
		"Lizard",
		"Camel",
		"Scorpion",
		"Sphinx",
		"Vulture",
		"Sand Worm"
	},
	{
		"Frog",
		"Parrot",
		"Tiger",
		"Gorilla",
		"Toucan",
		"Anaconda"
	},
	{
		"Penguin",
		"Snow Owl",
		"Polar Bear",
		"Mammoth",
		"Walrus",
		"Yeti"
	},
	{
		"Lava Slime",
		"Magma Hound",
		"Phoenix",
		"Dragon",
		"Ember Bat",
		"Magma Golem"
	},
	{
		"Crystal Bunny",
		"Gem Turtle",
		"Unicorn",
		"Geode Titan",
		"Diamond Beetle",
		"Crystal Wyrm"
	},
	{
		"Star Slime",
		"Shadow Cat",
		"Space Whale",
		"Void Dragon",
		"Void Eye",
		"Singularity"
	},
	{
		"Dodo",
		"Raptor",
		"Triceratops",
		"Stegosaurus",
		"Pterodactyl",
		"T-Rex"
	},
	{
		"Rubber Duck",
		"Teddy Bear",
		"Rocking Horse",
		"Jack Box",
		"Brick Golem",
		"Plush Dragon"
	},
	{
		"Bolt Bug",
		"Robo Dog",
		"Scrap Crab",
		"Drone Owl",
		"Mecha Rhino",
		"Titan Mech"
	},
	{
		"Gummy Bear",
		"Candy Snail",
		"Cupcake Hog",
		"Ginger Rex",
		"Marshmallow Yak",
		"Gumball Golem"
	},
	{
		"Clownfish",
		"Octopus",
		"Shark",
		"Anglerfish",
		"Seahorse",
		"Kraken"
	},
	{
		"Cloud Sheep",
		"Sky Ray",
		"Thunder Ram",
		"Griffin",
		"Pegasus",
		"Rainbow Serpent"
	},
	{
		"Skull Spider",
		"Lava Snake",
		"Cerberus",
		"Reaper",
		"Gargoyle",
		"Bone Dragon"
	},
	{
		"Saucer",
		"Comet Fox",
		"Star Jelly",
		"Cosmic Mantis",
		"Meteor Turtle",
		"Celestial Moth",
		"Eclipse Hydra"
	},
	{
		"Halo Bunny",
		"Angel Dog",
		"Golden Stag",
		"Seraph Lion",
		"Cloud Whale",
		"Archangel Dragon",
		"Seraphim"
	},
	{
		"Pixel Cat",
		"Glitch Fox",
		"Rift Wolf",
		"Prism Serpent",
		"Fractal Rhino",
		"Neon Titan",
		"Error 404",
		"Infinity Dragon"
	},
	{
		"Clockwork Griffin",
		"Gearfang Sabertooth",
		"Hourglass Behemoth",
		"Pendulum Scorpion",
		"Chrono Mammoth",
		"Paradox Phoenix",
		"Epoch Leviathan",
		"Chrono Dragon"
	},
	{
		"Nebula Manta",
		"Imperial Wyvern",
		"Singularity Wolf",
		"Constellation Basilisk",
		"Aurora Pegasus",
		"Astral Colossus",
		"Empyrean Leviathan",
		"Emperor Dragon"
	},
	{
		"Sludge Rat",
		"Pipe Gator",
		"Sludge Crab",
		"Rust Snapper",
		"Sludge Wyrm",
		"Toxic Hydra",
		"Rat King",
		"Biohazard Kraken"
	},
	{
		"Tourney Ram",
		"Moat Serpent",
		"Shield Beetle",
		"Nightmare Destrier",
		"Bastion Tortoise",
		"Belfry Bat",
		"Crownfire Dragon",
		"Sunforged Phoenix"
	},
	{
		"Lantern Koi",
		"Ronin Crane",
		"Blade Mantis",
		"Phantom Shogun",
		"Oni Boar",
		"Guardian Lion",
		"Nine-Tailed Kitsune",
		"Thunder Raiju"
	},
	{
		"Wisp Fox",
		"Moonmoth",
		"Prism Stag",
		"Star Weaver",
		"Oracle Owl",
		"Aurora Whale",
		"Starfall Wyrm",
		"Astral Archon"
	},
	{
		"Dread Stallion",
		"Chainbreaker Bear",
		"Hellfire Tiger",
		"Ghost Train",
		"Executioner Mantis",
		"Nightmare Chimera",
		"Carnage Hydra",
		"Wheel of Dread"
	},
	{
		"Reefback",
		"Harbor Ripper",
		"Bonecrest",
		"Towerbreaker",
		"Stormspine",
		"Dreadwing",
		"Trench Horror",
		"Abyssal King"
	},
	{
		"Piston Lynx",
		"Dozer Rhino",
		"Railgun Raptor",
		"Siege Mammoth",
		"Turbine Wyvern",
		"Harbor Guardian",
		"Twin Hammer",
		"Omega Colossus"
	},
	{
		"Dawnhorn",
		"Duskmane",
		"Oathkeeper",
		"Oathbreaker",
		"Scales of Judgement",
		"Armageddon",
		"Radiance",
		"Ruin"
	}
} do
	v_u_1.Zones[v7].animals = v8
	for v9, v10 in v8 do
		if v_u_1.Animals[v10] then
			continue
		end
		local v11 = v3[v9][1] == "Secret" and "Secret" or (v4[v7] or v4.early)[v9]
		v_u_1.Animals[v10] = {
			["rarity"] = v11,
			["income"] = (v6[v7] or (v7 > 20 and (v6[20] or {}) or {}))[v9] or v3[v9][2],
			["weight"] = v5[v10] or v3[v9][3],
			["pull"] = v3[v9][4],
			["zone"] = v7
		}
		local v12 = v_u_1.AnimalOrder
		table.insert(v12, v10)
	end
end
v_u_1.Animals["Astral Archon"].rarity = "Titan"
for _, v13 in { "Abyssal King", "Omega Colossus" } do
	v_u_1.Animals[v13].rarity = "Titan"
end
v_u_1.Animals["Wheel of Dread"].rarity = "Titan"
for _, v14 in { "Radiance", "Ruin" } do
	if not v_u_1.Animals[v14] then
		continue
	end
	v_u_1.Animals[v14].rarity = "Primordial"
end
v_u_1.Primo = {
	["Ruin"] = {
		["burn"] = true,
		["col"] = nil,
		["deep"] = nil,
		["hot"] = nil,
		["glow"] = nil,
		["light"] = nil,
		["fx"] = nil,
		["col"] = v2(255, 34, 34),
		["deep"] = v2(140, 0, 20),
		["hot"] = v2(255, 176, 84),
		["glow"] = v2(255, 48, 20),
		["light"] = v2(255, 38, 38),
		["fx"] = { v2(255, 40, 40), v2(255, 130, 60), v2(150, 0, 20) }
	},
	["Radiance"] = {
		["col"] = v2(255, 252, 242),
		["deep"] = v2(255, 198, 72),
		["hot"] = v2(255, 255, 255),
		["glow"] = v2(255, 222, 140),
		["light"] = v2(255, 188, 74),
		["fx"] = { v2(255, 214, 120), v2(255, 250, 232), v2(255, 180, 60) }
	}
}
function v_u_1.RarityCol(p15)
	local v16 = not (v_u_1.Primo[p15] and v_u_1.Primo[p15].col) and v_u_1.Animals[p15]
	if v16 then
		v16 = v_u_1.Rarity[v_u_1.Animals[p15].rarity]
	end
	return v16
end
v_u_1.Exclusive = {
	"Neon Cobra",
	"Transcendent Dragon",
	"Luminescent Overseer",
	"Radiant Dragon",
	"Shiny Hydra",
	"Magic Glow Pencil",
	"Super Hippo",
	"Lucky Clover",
	"Celestial Dragon",
	"Derby Destroyer",
	"Jolly Warbear",
	"VIP Dragon",
	"Warp Mech",
	"Upgraded Warp Mech",
	"Frost Dragon",
	"Jolly Dragon",
	"Snowman",
	"Grand Calculus",
	"Gingerbread Man",
	"Nutcracker",
	"Rudolph",
	"Ornament",
	"Festive Leviathan",
	"Rubberband Ball"
}
v_u_1.Pencil = {
	["kind"] = "Magic Glow Pencil",
	["odds"] = 10000000,
	["income"] = -1
}
v_u_1.ExclusiveFrom = {
	["Neon Cobra"] = "Starter Pack",
	["Transcendent Dragon"] = "Rainbow Pack",
	["Luminescent Overseer"] = "Heavenly Pack",
	["Radiant Dragon"] = "Daily Rewards, day 7",
	["Shiny Hydra"] = "Spin the Wheel",
	["Magic Glow Pencil"] = "1 in 10M on any catch",
	["Super Hippo"] = "Join the group",
	["Lucky Clover"] = "Limited stock",
	["Celestial Dragon"] = "Limited stock",
	["Derby Destroyer"] = "Limited stock",
	["Jolly Warbear"] = "Limited stock"
}
v_u_1.ExclusiveFrom["VIP Dragon"] = "VIP gamepass"
v_u_1.ExclusiveFrom["Warp Mech"] = "Special offer"
v_u_1.ExclusiveFrom["Upgraded Warp Mech"] = "Upgrading your Warp Mech"
local v17 = v_u_1.ExclusiveFrom
local v18 = v_u_1.ExclusiveFrom
local v19 = v_u_1.ExclusiveFrom
local v20 = v_u_1.ExclusiveFrom
v17["Frost Dragon"] = "Festive Pass"
v18["Jolly Dragon"] = "Jolly Festive Pass"
v19.Snowman = "Festive Shop"
v20["Grand Calculus"] = "Festive Shop"
local v21 = v_u_1.ExclusiveFrom
local v22 = v_u_1.ExclusiveFrom
local v23 = v_u_1.ExclusiveFrom
v21["Gingerbread Man"] = "Festive Pass"
v22.Nutcracker = "Jolly Festive Pass"
v23.Rudolph = "Jolly Festive Pass"
local v24 = v_u_1.ExclusiveFrom
local v25 = v_u_1.ExclusiveFrom
v24.Ornament = "Santa\'s Sleigh"
v25["Festive Leviathan"] = "Santa\'s Sleigh"
local v26 = v_u_1.Exclusive
table.insert(v26, "Festive Mech")
v_u_1.ExclusiveFrom["Festive Mech"] = "Festive Raffle"
v_u_1.Raffle = {
	["ticketOdds"] = 75,
	["icon"] = "rbxassetid://91949399393453",
	["pet"] = "Festive Mech",
	["mult"] = 4.5,
	["triple"] = 3,
	["single"] = 6
}
v_u_1.ExclusiveFrom["Rubberband Ball"] = "Redeeming a code"
for _, v27 in v_u_1.Exclusive do
	v_u_1.Animals[v27] = {
		["rarity"] = "Exclusive",
		["income"] = 0,
		["weight"] = 0,
		["pull"] = 0,
		["zone"] = 1,
		["exclusive"] = true,
		["unsellable"] = true
	}
end
v_u_1.Animals[v_u_1.Pencil.kind].unsellable = true
v_u_1.Animals["Super Hippo"].unsellable = nil
v_u_1.Animals["Rubberband Ball"].unsellable = nil
v_u_1.OfferAfter = 180
v_u_1.Packs = {
	["StarterPack"] = {
		["order"] = 1,
		["name"] = "Starter Pack",
		["pet"] = "Neon Cobra",
		["income"] = 100000000,
		["minutes"] = 5,
		["potions"] = nil,
		["potions"] = {
			["Adrenaline"] = 1,
			["LuckPotion"] = 1,
			["CashPotion"] = 1
		}
	},
	["RainbowPack"] = {
		["order"] = 2,
		["name"] = "Rainbow Pack",
		["pet"] = "Transcendent Dragon",
		["mult"] = 2,
		["minutes"] = 10,
		["potions"] = nil,
		["potions"] = {
			["Adrenaline"] = 1,
			["LuckPotion"] = 1,
			["CashPotion"] = 1,
			["Insane"] = 1
		}
	},
	["HeavenlyPack"] = {
		["order"] = 3,
		["name"] = "Heavenly Pack",
		["pet"] = "Luminescent Overseer",
		["mult"] = 4,
		["minutes"] = 30,
		["potions"] = nil,
		["potions"] = {
			["Adrenaline"] = 5,
			["LuckPotion"] = 5,
			["CashPotion"] = 5,
			["Insane"] = 5
		}
	}
}
v_u_1.Limited = {
	["JollyWarbear"] = {
		["order"] = 1,
		["name"] = "Jolly Warbear",
		["pet"] = "Jolly Warbear",
		["mult"] = 2,
		["stock"] = 500
	},
	["DerbyDestroyer"] = {
		["order"] = 2,
		["name"] = "Derby Destroyer",
		["pet"] = "Derby Destroyer",
		["mult"] = 5,
		["stock"] = 500
	}
}
v_u_1.Retired = {
	["LuckyClover"] = {
		["name"] = "Lucky Clover",
		["pet"] = "Lucky Clover",
		["mult"] = 2,
		["stock"] = 500
	},
	["Grandmaster"] = {
		["name"] = "Celestial Dragon",
		["pet"] = "Celestial Dragon",
		["mult"] = 3.5,
		["stock"] = 250
	}
}
v_u_1.VIP = {
	["name"] = "VIP",
	["pet"] = "VIP Dragon",
	["mult"] = 3,
	["power"] = 1.2,
	["cash"] = 1.2,
	["spinRate"] = 2,
	["spinCap"] = 6
}
v_u_1.Mech = {
	["name"] = "Warp Mech",
	["pet"] = "Warp Mech",
	["mult"] = 1,
	["least"] = 1000000
}
v_u_1.MechUp = {
	["name"] = "Upgraded Warp Mech",
	["pet"] = "Upgraded Warp Mech",
	["mult"] = 1.25,
	["least"] = 1250000
}
v_u_1.Xmas = {
	["ends"] = 1799020800,
	["title"] = "ENDS JAN 3",
	["icons"] = nil,
	["snowyTime"] = 600,
	["tiers"] = 20,
	["tierCost"] = nil,
	["pets"] = nil,
	["again"] = nil,
	["calculusStock"] = 100,
	["questStars"] = nil,
	["quests"] = nil,
	["questText"] = nil,
	["shop"] = nil,
	["robux"] = nil,
	["icons"] = {
		["present"] = "rbxassetid://115353655644843",
		["snowy"] = "rbxassetid://82801879471196",
		["star"] = "rbxassetid://132638406940424"
	},
	["tierCost"] = {
		0,
		300,
		400,
		450,
		550,
		600,
		700,
		750,
		850,
		900,
		1000,
		1050,
		1150,
		1250,
		1350,
		1450,
		1550,
		1700,
		1900,
		2100
	},
	["pets"] = {
		["cheer"] = {
			["pet"] = "Frost Dragon",
			["mult"] = 2
		},
		["jolly"] = {
			["pet"] = "Jolly Dragon",
			["mult"] = 3.5
		},
		["snowman"] = {
			["pet"] = "Snowman",
			["mult"] = 1
		},
		["calculus"] = {
			["pet"] = "Grand Calculus",
			["mult"] = 6
		},
		["ginger"] = {
			["pet"] = "Gingerbread Man",
			["mult"] = 0.75,
			["again"] = 1
		},
		["nut"] = {
			["pet"] = "Nutcracker",
			["mult"] = 1,
			["again"] = 1
		},
		["rudolph"] = {
			["pet"] = "Rudolph",
			["mult"] = 1.25,
			["again"] = 1
		}
	},
	["again"] = {
		["cheer"] = 2,
		["jolly"] = 3
	},
	["questStars"] = {
		["h"] = 300,
		["d"] = 650
	},
	["quests"] = {
		["h"] = {
			{ "Launch", 6 },
			{ "Play", 10 },
			{ "Train", 200 },
			{ "Big", 1 },
			{ "Presents", 30 },
			{ "Catch", 5 }
		},
		["d"] = {
			{ "Launch", 20 },
			{ "Play", 25 },
			{ "Train", 600 },
			{ "Big", 3 },
			{ "Large", 1 },
			{ "Gold", 1 },
			{ "Presents", 100 },
			{ "Diamond", 1 }
		}
	},
	["questText"] = {
		["Launch"] = "Launch your army %d times",
		["Play"] = "Play for %d minutes",
		["Train"] = "Land %d training hits",
		["Big"] = "Catch %d Big or bigger animals",
		["Large"] = "Catch %d Large or bigger animals",
		["Gold"] = "Catch %d Gold or better animals",
		["Diamond"] = "Catch %d Diamond or better animals",
		["Presents"] = "Collect %d presents",
		["Catch"] = "Catch %d animals"
	},
	["shop"] = {
		{
			["id"] = "Snowy",
			["name"] = "Snowy Potion",
			["desc"] = "<font color=\"#8CFF4A\">2x</font> presents for 10 minutes",
			["cost"] = 500,
			["stock"] = 10
		},
		{
			["id"] = "Stars",
			["name"] = "500 Stars",
			["desc"] = "<font color=\"#8CFF4A\">+500</font> Festive Pass stars",
			["cost"] = 500,
			["stock"] = 10,
			["n"] = 500
		},
		{
			["id"] = "Insane",
			["name"] = "Infinity Potion",
			["desc"] = "<font color=\"#8CFF4A\">10x</font> luck, power and money",
			["cost"] = 1500,
			["stock"] = 3
		},
		{
			["id"] = "Snowman",
			["name"] = "Snowman",
			["desc"] = "<font color=\"#8CFF4A\">Same as</font> your best animal",
			["cost"] = 10000,
			["stock"] = 1,
			["pet"] = "snowman"
		},
		{
			["id"] = "Calculus",
			["name"] = "Grand Calculus",
			["desc"] = "<font color=\"#8CFF4A\">500% better</font> than your best animal",
			["cost"] = 50000,
			["stock"] = 1,
			["pet"] = "calculus",
			["global"] = true
		}
	},
	["robux"] = {
		["JollyPass"] = true,
		["PassSkip"] = true,
		["PassRestart"] = true,
		["PassSkipAll"] = true,
		["Presents1"] = 1000,
		["Presents2"] = 5000,
		["Presents3"] = 15000
	}
}
v_u_1.Xmas.pass = {
	["cheer"] = {
		{
			["kind"] = "Presents",
			["n"] = 100
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Snowy",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 150
		},
		{
			["kind"] = "Potion",
			["id"] = "LuckPotion",
			["n"] = 2
		},
		{
			["kind"] = "Presents",
			["n"] = 200
		},
		{
			["kind"] = "Snowy",
			["n"] = 1
		},
		{
			["kind"] = "Potion",
			["id"] = "CashPotion",
			["n"] = 2
		},
		{
			["kind"] = "Presents",
			["n"] = 300
		},
		{
			["kind"] = "Pet",
			["pet"] = "ginger"
		},
		{
			["kind"] = "Potion",
			["id"] = "Adrenaline",
			["n"] = 2
		},
		{
			["kind"] = "Presents",
			["n"] = 400
		},
		{
			["kind"] = "Snowy",
			["n"] = 2
		},
		{
			["kind"] = "Potion",
			["id"] = "MegaShot",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 500
		},
		{
			["kind"] = "Snowy",
			["n"] = 2
		},
		{
			["kind"] = "Potion",
			["id"] = "WarHorn",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 750
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Pet",
			["pet"] = "cheer"
		}
	},
	["jolly"] = {
		{
			["kind"] = "Presents",
			["n"] = 300
		},
		{
			["kind"] = "Snowy",
			["n"] = 2
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 500
		},
		{
			["kind"] = "Potion",
			["id"] = "LuckPotion",
			["n"] = 5
		},
		{
			["kind"] = "Pet",
			["pet"] = "nut"
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 750
		},
		{
			["kind"] = "Potion",
			["id"] = "CashPotion",
			["n"] = 5
		},
		{
			["kind"] = "Snowy",
			["n"] = 3
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 1000
		},
		{
			["kind"] = "Potion",
			["id"] = "MegaShot",
			["n"] = 3
		},
		{
			["kind"] = "Pet",
			["pet"] = "rudolph"
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Presents",
			["n"] = 1500
		},
		{
			["kind"] = "Potion",
			["id"] = "WarHorn",
			["n"] = 3
		},
		{
			["kind"] = "Snowy",
			["n"] = 5
		},
		{
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 1
		},
		{
			["kind"] = "Pet",
			["pet"] = "jolly"
		}
	}
}
v_u_1.Xmas.tierAt = {}
for v28, v29 in v_u_1.Xmas.tierCost do
	v_u_1.Xmas.tierAt[v28] = (v_u_1.Xmas.tierAt[v28 - 1] or 0) + v29
end
v_u_1.Xmas.total = v_u_1.Xmas.tierAt[v_u_1.Xmas.tiers]
function v_u_1.CharPose(p30, p31, p32, p33, p34, p35)
	local v36 = CFrame.Angles
	local v37 = math.sin
	local v38 = math.cos
	local v39 = math.max
	local v40 = 1 - p33
	local v41 = p34 and 1 or 0
	local v42 = {}
	if p30 == "Snowman" then
		local v43 = v39(0, (v37(p31 * 0.9))) ^ 6 * v40
		v42.Body = v36(0, v37(p31 * 0.7) * 0.15 * v40, v37(p31 * 2.2) * 0.05 + v37(p32 * 2) * 0.16 * p33 + v37(p31 * 9) * 0.06 * v41)
		v42.Head = v36(v37(p31 * 1.1) * 0.06, v37(p31 * 0.6) * 0.35 * v40, v37(p31 * 0.9 + 1) * 0.12 + v43 * 0.15)
		v42.ArmR = v36(0, v37(p32) * 0.5 * p33, v37(p31 * 1.7) * 0.08 + 0.1 + v43 * (v37(p31 * 14) * 0.35 + 0.85) + v41 * (v37(p31 * 10) * 0.2 + 0.9))
		v42.ArmL = v36(0, v37(p32) * 0.5 * p33, -(v37(p31 * 1.7 + 1) * 0.08 + 0.1) - v41 * (v37(p31 * 10 + 1) * 0.2 + 0.9))
		return v42
	end
	if p30 == "Ginger" then
		local v44 = p31 * 3
		v42.Body = v36(0, v37(p31 * 1.2) * 0.14 * v40, v37(v44) * 0.09 * v40 + v37(p32) * 0.1 * p33)
		v42.Head = v36(v37(v44 * 2) * 0.05 + -0.04, v37(p31 * 1.4) * 0.25 * v40, v37(v44 + 0.5) * 0.14)
		v42.LegR = v36(v37(p32) * 0.75 * p33 + v39(0, (v37(v44))) ^ 4 * 0.45 * v40, 0, 0)
		v42.LegL = v36(-v37(p32) * 0.75 * p33 + v39(0, -v37(v44)) ^ 4 * 0.45 * v40, 0, 0)
		v42.ArmR = v36(0, -v37(p32) * 0.6 * p33, v37(v44) * 0.4 * v40 + v41 * (v37(p31 * 12) * 0.3 + 0.8))
		v42.ArmL = v36(0, -v37(p32) * 0.6 * p33, v37(v44) * 0.4 * v40 - v41 * (v37(p31 * 12) * 0.3 + 0.8))
		return v42
	end
	if p30 == "Nutcracker" then
		local v45 = p31 * 0.8
		local v46 = math.floor(v45) % 4
		local v47 = p31 * 0.8 % 1 * 6
		local v48 = math.min(1, v47)
		local v49 = {
			0,
			0.35,
			0,
			-0.35
		}
		local v50 = v49[(v46 - 1) % 4 + 1] + (v49[v46 + 1] - v49[(v46 - 1) % 4 + 1]) * v48
		local v51 = (v37(p31 * 0.55) - 0.55) * 4
		local v52 = math.clamp(v51, 0, 1) * v40
		v42.Body = v36(v37(p32 * 2) * 0.03 * p33, 0, 0)
		v42.Head = v36(-0.05 * v52, v50 * v40, 0)
		v42.LegR = v36(v37(p32) * 0.8 * p33, 0, 0)
		v42.LegL = v36(-v37(p32) * 0.8 * p33, 0, 0)
		v42.ArmR = v36(0, 0, -0.55 * v52) * v36(-v37(p32) * 0.7 * p33 + 2.5 * v52 + v41 * 2.8, 0, 0)
		v42.ArmL = v36(v37(p32) * 0.7 * p33 + v41 * 2.8, 0, 0)
		return v42
	end
	if p30 ~= "Calculus" then
		if p30 ~= "Dragon" then
			if p30 ~= "Ball" then
				if p30 ~= "Ornament" then
					if p30 == "Rudolph" then
						local v53 = v39(0, (v37(p31 * 0.9))) ^ 8 * v40
						local v54 = v39(0, (v37(p31 * 0.53 + 2))) ^ 10 * v40 * (1 - v53)
						local v55 = v37(p32 * 2) * p33
						v42.Body = v36(0.22 * v53 + 0.04 * v55, 0, v37(p32) * 0.05 * p33)
						v42.Head = v36(v37(p31 * 1.2) * 0.06 + -0.06 - 0.15 * v53 - 0.1 * v55 - 0.15 * v54, v37(p31 * 0.6) * 0.4 * v40, v37(p31 * 0.8) * 0.1 + (p34 and (v37(p31 * 12) * 0.2 or 0) or 0))
						v42.LegFR = v36(v37(p32) * 0.8 * p33 + 0.7 * v53 + v37(p31 * 9) * 0.35 * v54 + 0.2 * v54, 0, 0)
						v42.LegFL = v36(-v37(p32) * 0.8 * p33 + 0.7 * v53, 0, 0)
						v42.LegBR = v36(-v37(p32) * 0.8 * p33 - 0.2 * v53, 0, 0)
						v42.LegBL = v36(v37(p32) * 0.8 * p33 - 0.2 * v53, 0, 0)
						v42.Tail = v36(-0.25 - 0.2 * v41, v37(p31 * (p34 and 16 or 7)) * 0.45, 0)
					end
					return v42
				end
				local v56 = v39(0, (v37(p31 * 1.1))) ^ 8 * v40
				v42.Body = v36(v37(p31 * 1.3) * 0.05 + 0.12 * v56, v37(p31 * 0.6) * 0.3 * v40, v37(p31 * 2) * 0.16 * (1 - v56) + v37(p32 * 2) * 0.2 * p33 + v37(p31 * 13) * 0.08 * v41)
				return v42
			end
			local v57 = v37(p31 * 3.2)
			local v58 = math.abs(v57)
			local v59 = CFrame.new
			local v60 = v58 * 1.6 * (1 - 0.5 * p33)
			local v61 = v37(p31 * 9)
			v42.Body = v59(0, v60 + v41 * math.abs(v61) * 1.2, 0) * v36(v37(p31 * 0.9) * 0.12, v37(p31 * 0.6) * 0.4 * v40, v37(p31 * 1.6) * 0.14 + v37(p32 * 2) * 0.2 * p33)
			return v42
		end
		local v62 = v37(p31 * 1.3)
		local v63 = v39(0, (v37(p31 * 0.6))) ^ 8 * v40
		local v64 = v37(p31 * 8)
		local v65 = v62 * 0.08 * v40 + v63 * (v64 * 0.3 + 0.35) + v41 * (v37(p31 * 14) * 0.4 + 0.3) - 0.18 * p33 * (1 - v41)
		v42.Body = v36(0.14 * v63 + v62 * 0.02, v37(p32) * 0.04 * p33, v37(p32) * 0.05 * p33)
		v42.Head = v36(v62 * 0.05 + 0.35 * v63 + v37(p31 * 0.9) * 0.06 - 0.08 * p33 - 0.1 * v41, v37(p31 * 0.5) * 0.3 * v40, v37(p31 * 0.43) * 0.08)
		v42.Jaw = v36(-(0.04 + 0.6 * v63 + v41 * (v37(p31 * 8) * 0.25 + 0.25)), 0, 0)
		v42.WingR = v36(0, 0, -v65)
		v42.WingL = v36(0, 0, v65)
		v42.LegFR = v36(v37(p32) * 0.6 * p33 - 0.25 * v63, 0, 0)
		v42.LegFL = v36(-v37(p32) * 0.6 * p33 - 0.25 * v63, 0, 0)
		v42.LegBR = v36(-v37(p32) * 0.6 * p33 + 0.1 * v63, 0, 0)
		v42.LegBL = v36(v37(p32) * 0.6 * p33 + 0.1 * v63, 0, 0)
		v42.Tail = v36(v37(p31 * 1.1) * 0.08 + -0.05, v37(p31 * 0.8) * 0.4 + v37(p32) * 0.2 * p33, v37(p31 * 0.8 - 0.8) * 0.06)
		return v42
	end
	local v66 = p31 % 9 / 9
	local v67 = (v66 - 0.32) / 0.2
	local v68 = math.clamp(v67, 0, 1)
	local v69 = v68 * v68 * (3 - 2 * v68)
	local v70 = (v66 - 0.56) / 0.05
	local v71 = math.clamp(v70, 0, 1)
	local v72 = v69 * (1 - v71 * v71 * (3 - 2 * v71)) * v40
	local v73 = (v66 - 0.56) / 0.05
	local v74 = math.clamp(v73, 0, 1)
	local v75 = v74 * v74 * (3 - 2 * v74)
	local v76 = (v66 - 0.7) / 0.22
	local v77 = math.clamp(v76, 0, 1)
	local v78 = v75 * (1 - v77 * v77 * (3 - 2 * v77)) * v40
	local v79 = v78 * v37(p31 * 40) * 0.03
	local v80 = (v37(p31 * 0.45) * 0.6 + v37(p31 * 1.1 + 2) * 0.4) * 0.5 * v40 * (1 - v72)
	local v81 = v37(p31 * 1.4)
	local v82 = p35 and (v39(0, (v37(p31 * 7))) or 0) or 0
	v42.Body = v36(-0.08 * v78, v37(p32) * 0.08 * p33, v37(p31 * 0.7) * 0.06 * v40 * (1 - v72 - v78) + v37(p32) * 0.05 * p33)
	v42.Torso = v36(v81 * 0.06 + 0.3 * v72 - 0.45 * v78 - 0.08 * p33 - 0.2 * v82 + v79, v80 * 0.45 + v37(p32) * 0.18 * p33, v37(p31 * 0.7 + 1) * 0.05 * v40)
	v42.Head = v36(v81 * -0.05 + 0.4 * v72 - 0.3 * v78 - 0.2 * v41, v80 * 0.8, v37(p31 * 0.9) * 0.06 * v40)
	v42.ArmR = v36(-v37(p32) * 0.6 * p33 + 2.9 * v72 + 0.95 * v78 + 1.6 * v82 + v41 * 2.6, 0, v81 * 0.12 * v40 + 0.2 * v72)
	v42.ArmL = v36(v37(p32) * 0.6 * p33 + 2.9 * v72 + 0.95 * v78 + 1.6 * v82 + v41 * 2.6, 0, v81 * -0.12 * v40 - 0.2 * v72)
	v42.ForeR = v36(0.35 + 0.3 * p33 * v39(0, (v37(p32))) + 0.7 * v72 + 0.15 * v78, 0, 0)
	v42.ForeL = v36(0.35 + 0.3 * p33 * v39(0, -v37(p32)) + 0.7 * v72 + 0.15 * v78, 0, 0)
	v42.LegR = v36(v37(p32) * 0.6 * p33 + 0.35 * v78, 0, 0)
	v42.LegL = v36(-v37(p32) * 0.6 * p33 + 0.35 * v78, 0, 0)
	v42.ShinR = v36(-v39(0, (v38(p32))) * 0.8 * p33 - 0.6 * v78, 0, 0)
	v42.ShinL = v36(-v39(0, -v38(p32)) * 0.8 * p33 - 0.6 * v78, 0, 0)
	return v42
end
local v_u_83 = setmetatable({}, {
	["__mode"] = "k"
})
function v_u_1.PoseModel(p84, p_u_85, p_u_86)
	local v_u_87 = v_u_83[p84]
	if not v_u_87 then
		v_u_87 = {
			["bones"] = {},
			["meshes"] = {}
		}
		for _, v88 in p84:GetDescendants() do
			if not (v88:IsA("BasePart") and v88:GetAttribute("Rest")) then
				continue
			end
			if v88:GetAttribute("Bone") then
				v_u_87.bones[v88.Name] = {
					["p"] = v88,
					["rest"] = v88:GetAttribute("Rest"),
					["parent"] = v88:GetAttribute("Parent")
				}
			else
				if not v88:GetAttribute("Parent") then
					continue
				end
				local v89 = v_u_87.meshes
				local v90 = {
					["p"] = v88,
					["rest"] = v88:GetAttribute("Rest"),
					["bone"] = v88:GetAttribute("Parent")
				}
				table.insert(v89, v90)
			end
		end
		v_u_83[p84] = v_u_87
	end
	local v_u_91 = {}
	local function v_u_97(p92)
		local v93 = v_u_87.bones[p92]
		if not v93 then
			return nil
		end
		if v_u_91[p92] then
			return v_u_91[p92]
		end
		local v94 = v93.parent
		if v94 then
			v94 = v_u_87.bones[v93.parent]
		end
		local v95
		if v94 then
			v95 = v_u_97(v93.parent) * (v94.rest:Inverse() * v93.rest)
		else
			v95 = p_u_85 * v93.rest
		end
		local v96 = v95 * (p_u_86[p92] or CFrame.identity)
		v_u_91[p92] = v96
		return v96
	end
	for v98 in v_u_87.bones do
		v_u_97(v98)
	end
	for _, v99 in v_u_87.meshes do
		local v100 = v_u_87.bones[v99.bone]
		if not (v100 and v_u_91[v99.bone]) then
			continue
		end
		v99.p.CFrame = v_u_91[v99.bone] * (v100.rest:Inverse() * v99.rest)
	end
end
v_u_1.Sleigh = {
	["every"] = 3600,
	["length"] = 180,
	["start"] = 9,
	["fly"] = 30,
	["drops"] = 5,
	["presents"] = 75,
	["rewards"] = nil,
	["pets"] = nil,
	["rewards"] = {
		{
			["w"] = 30,
			["kind"] = "Minutes",
			["minutes"] = 5
		},
		{
			["w"] = 40,
			["kind"] = "Potion",
			["pool"] = nil,
			["pool"] = { "Adrenaline", "LuckPotion", "CashPotion" }
		},
		{
			["w"] = 10,
			["kind"] = "Minutes",
			["minutes"] = 10
		},
		{
			["w"] = 10,
			["kind"] = "Potion",
			["pool"] = nil,
			["pool"] = { "WarHorn", "MegaShot" }
		},
		{
			["w"] = 6.5,
			["kind"] = "Minutes",
			["minutes"] = 15
		},
		{
			["w"] = 3,
			["kind"] = "Pet",
			["pet"] = "Ornament"
		},
		{
			["w"] = 0.45,
			["kind"] = "Infinity"
		},
		{
			["w"] = 0.05,
			["kind"] = "Pet",
			["pet"] = "Festive Leviathan"
		}
	},
	["pets"] = {
		["Ornament"] = {
			["mult"] = 0.5,
			["max"] = 1
		},
		["Festive Leviathan"] = {
			["mult"] = 3.5,
			["max"] = 2
		}
	}
}
function v_u_1.SleighNow()
	if os.time() >= v_u_1.Xmas.ends then
		return nil, nil, nil
	else
		local v101 = workspace:GetServerTimeNow()
		local v102 = not workspace:GetAttribute("SleighAt") and game:GetService("RunService"):IsStudio()
		if v102 then
			v102 = workspace:GetAttribute("SleighTest")
		end
		if type(v102) == "number" and (v102 > 0 and (v102 <= v101 and v101 - v102 < v_u_1.Sleigh.length)) then
			return math.floor(v102), v101 - v102, v_u_1.Sleigh.every
		else
			local v103 = v101 // v_u_1.Sleigh.every
			local v104 = v101 - v103 * v_u_1.Sleigh.every
			if v104 < v_u_1.Sleigh.length then
				return v103, v104, v_u_1.Sleigh.every - v104
			else
				return nil, nil, v_u_1.Sleigh.every - v104
			end
		end
	end
end
function v_u_1.SleighDist(p105)
	local v106 = (p105 - v_u_1.Sleigh.start) / v_u_1.Sleigh.fly
	local v107 = math.clamp(v106, 0, 1)
	return v_u_1.ZoneStart(#v_u_1.Zones + 1) * v107 ^ 1.6
end
function v_u_1.SleighDropAt(p108)
	local v109 = v_u_1.ZoneStart(p108) + v_u_1.ZoneLen(p108) / 2
	return v_u_1.Sleigh.start + v_u_1.Sleigh.fly * (v109 / v_u_1.ZoneStart(#v_u_1.Zones + 1)) ^ 0.625
end
function v_u_1.XmasOn()
	return os.time() < v_u_1.Xmas.ends
end
function v_u_1.XmasData(p110)
	local v111 = p110.Xmas
	if type(v111) ~= "table" then
		v111 = {}
		p110.Xmas = v111
	end
	local v112 = v111.presents or 0
	local v113 = v111.stars or 0
	local v114 = v111.snowyN or 0
	local v115 = v111.snowyT or 0
	local v116 = v111.runs or 0
	v111.presents = v112
	v111.stars = v113
	v111.snowyN = v114
	v111.snowyT = v115
	v111.runs = v116
	v111.tickets = v111.tickets or 0
	local v117 = v111.cheer or {}
	local v118 = v111.jolly or {}
	local v119 = v111.pets or {}
	local v120 = v111.bought or {}
	local v121 = v111.q or {}
	v111.cheer = v117
	v111.jolly = v118
	v111.pets = v119
	v111.bought = v120
	v111.q = v121
	for _, v122 in { "cheer", "jolly" } do
		local v123 = nil
		for v124 in v111[v122] do
			if type(v124) ~= "number" then
				continue
			end
			v123 = {}
		end
		if not v123 then
			break
		end
		for v125, v126 in v111[v122] do
			v123[tostring(v125)] = v126
		end
		v111[v122] = v123
	end
	return v111
end
function v_u_1.XmasTier(p127)
	local v128 = 0
	for v129 = 1, v_u_1.Xmas.tiers do
		if p127.stars < v_u_1.Xmas.tierAt[v129] then
			continue
		end
		v128 = v129
	end
	return v128
end
local v_u_130 = {}
function v_u_1.XmasQuests(p131)
	local v132 = os.time() // (p131 == "h" and 3600 or 86400)
	local v133 = v_u_130[p131]
	if v133 and v133.p == v132 then
		return v133.list, v132
	end
	local v134 = table.clone(v_u_1.Xmas.quests[p131])
	Random.new(v132 * 7 + (p131 == "h" and 1 or 2)):Shuffle(v134)
	v_u_130[p131] = {
		["p"] = v132,
		["list"] = { v134[1], v134[2], v134[3] }
	}
	return v_u_130[p131].list, v132
end
function v_u_1.XmasReward(p135, p136, p137)
	return p135.kind == "Pet" and p136.pets[v_u_1.Xmas.pets[p135.pet].pet] and {
		["kind"] = "Potion",
		["id"] = "Insane",
		["n"] = nil,
		["n"] = v_u_1.Xmas.pets[p135.pet].again or v_u_1.Xmas.again[p137]
	} or p135
end
v_u_1.ServerLuck = {
	["tiers"] = nil,
	["time"] = 900,
	["cap"] = 1800,
	["tiers"] = {
		2,
		4,
		8,
		16,
		32,
		64
	}
}
function v_u_1.ServerLuckAdds()
	local _, v138 = v_u_1.ServerLuckNow()
	local v139 = (workspace:GetAttribute("ServerLuckPaid") and v138 and v138 or 0) + (v138 > 0 and workspace:GetAttribute("ServerLuckWait") or 0)
	local v140 = v_u_1.ServerLuck.cap - v139
	local v141 = v_u_1.ServerLuck.time
	return math.clamp(v140, 0, v141)
end
function v_u_1.ServerLuckNow()
	local v142 = (workspace:GetAttribute("ServerLuckEnd") or 0) - os.time()
	if v142 <= 0 then
		return 1, 0
	end
	local v143 = workspace:GetAttribute("ServerLuck") or 1
	if workspace:GetAttribute("ServerLuckThen") == v143 then
		v142 = v142 + (workspace:GetAttribute("ServerLuckThenFor") or 0)
	end
	return v143, v142
end
function v_u_1.ServerLuckNext()
	local v144 = v_u_1.ServerLuckNow()
	for _, v145 in v_u_1.ServerLuck.tiers do
		if v144 >= v145 then
			continue
		end
		return v145
	end
	return v_u_1.ServerLuck.tiers[#v_u_1.ServerLuck.tiers]
end
function v_u_1.CashMult(p146)
	return (p146.Cash2x and 2 or 1) * (p146.VIP and v_u_1.VIP.cash or 1)
end
function v_u_1.SpinCapOf(p147)
	return p147.VIP and v_u_1.VIP.spinCap or v_u_1.SpinCap
end
function v_u_1.SpinRate(p148)
	return p148.VIP and v_u_1.VIP.spinRate or 1
end
function v_u_1.Better(p149)
	local v150 = (p149 - 1) * 100 + 0.5
	return math.floor(v150) .. "% better"
end
v_u_1.PetImage = {
	["Neon Cobra"] = "rbxassetid://121083254287981",
	["Transcendent Dragon"] = "rbxassetid://117832712415785",
	["Luminescent Overseer"] = "rbxassetid://86698753631175",
	["Radiant Dragon"] = "rbxassetid://121299696314772",
	["Shiny Hydra"] = "rbxassetid://97048672383750",
	["Hippo"] = "rbxassetid://83725217776791"
}
v_u_1.FreeAnimal = {
	["kind"] = "Super Hippo",
	["income"] = 10000
}
v_u_1.GroupId = 1055043211
v_u_1.Daily = {
	{
		["kind"] = "Cash",
		["minutes"] = 30,
		["name"] = "30 Min Cash"
	},
	{
		["kind"] = "Potion",
		["id"] = "LuckPotion",
		["n"] = 1,
		["name"] = "Luck Potion"
	},
	{
		["kind"] = "Potion",
		["id"] = "Adrenaline",
		["n"] = 2,
		["name"] = "x2 Training Potion"
	},
	{
		["kind"] = "Cash",
		["minutes"] = 120,
		["name"] = "2 Hours Cash"
	},
	{
		["kind"] = "Lucky",
		["id"] = "Gold",
		["n"] = 1,
		["name"] = "Gold Catch"
	},
	{
		["kind"] = "Spins",
		["n"] = 3,
		["name"] = "x3 Spins"
	},
	{
		["kind"] = "Pet",
		["pet"] = "Radiant Dragon",
		["mult"] = 2,
		["name"] = "Radiant Dragon",
		["again"] = nil,
		["again"] = {
			["kind"] = "Potion",
			["id"] = "Insane",
			["n"] = 3,
			["name"] = "x3 Infinity Potion"
		}
	}
}
function v_u_1.DailyReward(p151, p152)
	if p151 and (p151.again and (p151.kind == "Pet" and (p152.Excl and p152.Excl[p151.pet]))) then
		return p151.again
	else
		return p151
	end
end
v_u_1.DailyCooldown = 72000
v_u_1.Wheel = {
	{
		["id"] = "Hydra",
		["name"] = "Shiny Hydra",
		["w"] = 0.5,
		["mult"] = 1.25,
		["alt"] = nil,
		["alt"] = {
			["name"] = "1 Hour Cash",
			["minutes"] = 60
		}
	},
	{
		["id"] = "Cash",
		["name"] = "5 Min Cash",
		["w"] = 30,
		["minutes"] = 5
	},
	{
		["id"] = "Potion",
		["potion"] = "Adrenaline",
		["name"] = "Training Potion",
		["w"] = 14
	},
	{
		["id"] = "Cash",
		["name"] = "15 Min Cash",
		["w"] = 23.5,
		["minutes"] = 15
	},
	{
		["id"] = "Potion",
		["potion"] = "LuckPotion",
		["name"] = "Luck Potion",
		["w"] = 12
	},
	{
		["id"] = "Potion",
		["potion"] = "CashPotion",
		["name"] = "Cash Potion",
		["w"] = 14
	},
	{
		["id"] = "Potion",
		["potion"] = "MegaShot",
		["name"] = "Mega Training",
		["w"] = 5
	},
	{
		["id"] = "Infinity",
		["name"] = "Infinity Potion",
		["w"] = 1,
		["alt"] = nil,
		["alt"] = {
			["name"] = "30 Min Cash",
			["minutes"] = 30
		}
	}
}
v_u_1.SpinEvery = 1800
v_u_1.SpinCap = 3
v_u_1.InfinityEvery = 86400
v_u_1.AnimalScale = {
	["Chicken"] = 0.62,
	["Rabbit"] = 0.58,
	["Fox"] = 1.07,
	["Deer"] = 1.63,
	["Bear"] = 2.98,
	["Spirit Wolf"] = 1.78,
	["Zebra"] = 2.03,
	["Giraffe"] = 3.63,
	["Lion"] = 1.9,
	["Elephant"] = 5.11,
	["Rhino"] = 3.26,
	["Hippo"] = 3.11,
	["Lizard"] = 0.98,
	["Camel"] = 2.94,
	["Scorpion"] = 0.85,
	["Sphinx"] = 3.34,
	["Vulture"] = 1.05,
	["Sand Worm"] = 3.97,
	["Frog"] = 0.68,
	["Parrot"] = 0.56,
	["Tiger"] = 1.95,
	["Gorilla"] = 2.68,
	["Toucan"] = 0.68,
	["Anaconda"] = 3.77,
	["Penguin"] = 1.18,
	["Snow Owl"] = 0.73,
	["Polar Bear"] = 3.1,
	["Mammoth"] = 5.31,
	["Walrus"] = 2.41,
	["Yeti"] = 3.8,
	["Lava Slime"] = 1.12,
	["Magma Hound"] = 1.51,
	["Phoenix"] = 1.98,
	["Dragon"] = 3.95,
	["Ember Bat"] = 0.7,
	["Magma Golem"] = 4.27,
	["Crystal Bunny"] = 0.55,
	["Gem Turtle"] = 1.13,
	["Unicorn"] = 2.3,
	["Geode Titan"] = 4.48,
	["Diamond Beetle"] = 0.88,
	["Crystal Wyrm"] = 3.71,
	["Star Slime"] = 0.95,
	["Shadow Cat"] = 0.92,
	["Space Whale"] = 6.38,
	["Void Dragon"] = 3.72,
	["Void Eye"] = 1.42,
	["Singularity"] = 2.76,
	["Dodo"] = 1.06,
	["Raptor"] = 1.83,
	["Triceratops"] = 4.09,
	["Stegosaurus"] = 4.23,
	["Pterodactyl"] = 2.05,
	["T-Rex"] = 5.32,
	["Rubber Duck"] = 0.79,
	["Teddy Bear"] = 0.98,
	["Rocking Horse"] = 1.7,
	["Jack Box"] = 1.18,
	["Brick Golem"] = 3.72,
	["Plush Dragon"] = 2.02,
	["Bolt Bug"] = 0.73,
	["Robo Dog"] = 1.19,
	["Scrap Crab"] = 1.2,
	["Drone Owl"] = 0.97,
	["Mecha Rhino"] = 4.11,
	["Titan Mech"] = 4.78,
	["Gummy Bear"] = 0.92,
	["Candy Snail"] = 0.71,
	["Cupcake Hog"] = 1.16,
	["Ginger Rex"] = 4.87,
	["Marshmallow Yak"] = 3.17,
	["Gumball Golem"] = 3.99,
	["Clownfish"] = 0.65,
	["Octopus"] = 1.37,
	["Shark"] = 4.88,
	["Anglerfish"] = 1.62,
	["Seahorse"] = 0.82,
	["Kraken"] = 3.95,
	["Cloud Sheep"] = 1.54,
	["Sky Ray"] = 2.83,
	["Thunder Ram"] = 2.23,
	["Griffin"] = 2.85,
	["Pegasus"] = 3.15,
	["Rainbow Serpent"] = 3.42,
	["Skull Spider"] = 0.96,
	["Lava Snake"] = 2.72,
	["Cerberus"] = 3.19,
	["Reaper"] = 2.69,
	["Gargoyle"] = 2.38,
	["Bone Dragon"] = 4.18,
	["Saucer"] = 1.07,
	["Comet Fox"] = 1.15,
	["Star Jelly"] = 1.48,
	["Cosmic Mantis"] = 2.2,
	["Meteor Turtle"] = 2.02,
	["Celestial Moth"] = 2,
	["Eclipse Hydra"] = 3.86
}
local v153 = v_u_1.AnimalScale
local v154 = v_u_1.AnimalScale
local v155 = v_u_1.AnimalScale
local v156 = v_u_1.AnimalScale
local v157 = v_u_1.AnimalScale
v153["Neon Cobra"] = 4.1
v154["Transcendent Dragon"] = 3.95
v155["Radiant Dragon"] = 3.95
v156["Shiny Hydra"] = 3.86
v157["Luminescent Overseer"] = 4.2
v_u_1.AnimalScale["Magic Glow Pencil"] = 1.4
v_u_1.AnimalScale["Super Hippo"] = 3.11
local v158 = v_u_1.AnimalScale
local v159 = v_u_1.AnimalScale
v158["Derby Destroyer"] = 0.64
v159["Jolly Warbear"] = 0.75
local v160 = v_u_1.AnimalScale
local v161 = v_u_1.AnimalScale
v160["Lucky Clover"] = 1.25
v161["Celestial Dragon"] = 0.625
local v162 = v_u_1.AnimalScale
local v163 = v_u_1.AnimalScale
local v164 = v_u_1.AnimalScale
local v165 = v_u_1.AnimalScale
local v166 = v_u_1.AnimalScale
local v167 = v_u_1.AnimalScale
local v168 = v_u_1.AnimalScale
v162["Halo Bunny"] = 1.4
v163["Angel Dog"] = 1.8
v164["Golden Stag"] = 1.7
v165["Seraph Lion"] = 2.3
v166["Cloud Whale"] = 2.6
v167["Archangel Dragon"] = 3
v168.Seraphim = 4
local v169 = v_u_1.AnimalScale
local v170 = v_u_1.AnimalScale
local v171 = v_u_1.AnimalScale
local v172 = v_u_1.AnimalScale
local v173 = v_u_1.AnimalScale
local v174 = v_u_1.AnimalScale
local v175 = v_u_1.AnimalScale
local v176 = v_u_1.AnimalScale
v169["Pixel Cat"] = 1.7
v170["Glitch Fox"] = 1.8
v171["Rift Wolf"] = 2.2
v172["Prism Serpent"] = 2.4
v173["Fractal Rhino"] = 2.6
v174["Neon Titan"] = 3.2
v175["Error 404"] = 3.6
v176["Infinity Dragon"] = 4.4
for v177, v178 in {
	["Clockwork Griffin"] = 0.5,
	["Gearfang Sabertooth"] = 0.9,
	["Hourglass Behemoth"] = 0.93,
	["Pendulum Scorpion"] = 0.8,
	["Chrono Mammoth"] = 0.97,
	["Paradox Phoenix"] = 0.67,
	["Epoch Leviathan"] = 1.43,
	["Chrono Dragon"] = 0.91
} do
	v_u_1.AnimalScale[v177] = v178
end
for v179, v180 in {
	["Nebula Manta"] = 0.96,
	["Imperial Wyvern"] = 0.93,
	["Singularity Wolf"] = 0.99,
	["Constellation Basilisk"] = 0.96,
	["Aurora Pegasus"] = 1.21,
	["Astral Colossus"] = 2.33,
	["Empyrean Leviathan"] = 0.95,
	["Emperor Dragon"] = 1.21
} do
	v_u_1.AnimalScale[v179] = v180
end
for v181, v182 in {
	["Sludge Rat"] = 1.12,
	["Pipe Gator"] = 1.04,
	["Sludge Crab"] = 1.75,
	["Rust Snapper"] = 1.32,
	["Sludge Wyrm"] = 1.06,
	["Toxic Hydra"] = 2.07,
	["Rat King"] = 2.47,
	["Biohazard Kraken"] = 1.82
} do
	v_u_1.AnimalScale[v181] = v182
end
for v183, v184 in {
	["Tourney Ram"] = 2.24,
	["Moat Serpent"] = 1.3,
	["Shield Beetle"] = 1.57,
	["Nightmare Destrier"] = 1.9,
	["Bastion Tortoise"] = 2.75,
	["Belfry Bat"] = 1.39,
	["Crownfire Dragon"] = 1.39,
	["Sunforged Phoenix"] = 2.06
} do
	v_u_1.AnimalScale[v183] = v184
end
for v185, v186 in {
	["Lantern Koi"] = 2.05,
	["Ronin Crane"] = 1.96,
	["Blade Mantis"] = 2.73,
	["Phantom Shogun"] = 2,
	["Oni Boar"] = 2.31,
	["Guardian Lion"] = 3.39,
	["Nine-Tailed Kitsune"] = 2.57,
	["Thunder Raiju"] = 2.4
} do
	v_u_1.AnimalScale[v185] = v186
end
for v187, v188 in {
	["Wisp Fox"] = 1.5,
	["Moonmoth"] = 1.3,
	["Prism Stag"] = 1.45,
	["Star Weaver"] = 1.55,
	["Oracle Owl"] = 1.15,
	["Aurora Whale"] = 1.15,
	["Starfall Wyrm"] = 0.95,
	["Astral Archon"] = 1.15
} do
	v_u_1.AnimalScale[v187] = v188
end
for v189, v190 in {
	["Dread Stallion"] = 1.9,
	["Chainbreaker Bear"] = 2.15,
	["Hellfire Tiger"] = 2.1,
	["Ghost Train"] = 2.15,
	["Executioner Mantis"] = 1.95,
	["Nightmare Chimera"] = 2.1,
	["Carnage Hydra"] = 3.25,
	["Wheel of Dread"] = 2.5
} do
	v_u_1.AnimalScale[v189] = v190
end
for v191, v192 in {
	["Luminescent Overseer"] = 0.75,
	["Titan Mech"] = 0.86,
	["Radiant Dragon"] = 0.75,
	["Space Whale"] = 1.24,
	["Infinity Dragon"] = 0.88,
	["Transcendent Dragon"] = 0.85,
	["Dragon"] = 0.87,
	["Shiny Hydra"] = 0.91,
	["Eclipse Hydra"] = 0.92,
	["Bone Dragon"] = 1.01,
	["Void Dragon"] = 0.92,
	["Seraphim"] = 1.14,
	["T-Rex"] = 1.55,
	["Crystal Wyrm"] = 1.1,
	["Mammoth"] = 1.72,
	["Archangel Dragon"] = 0.99,
	["Cloud Whale"] = 0.97,
	["Geode Titan"] = 1.67,
	["Rainbow Serpent"] = 1.29,
	["Giraffe"] = 1.37,
	["Magma Golem"] = 1.68,
	["Pegasus"] = 1.31,
	["Ginger Rex"] = 2.06,
	["Anaconda"] = 1.6,
	["Kraken"] = 1.71,
	["Mecha Rhino"] = 1.84,
	["Stegosaurus"] = 1.94,
	["Yeti"] = 1.76,
	["Sand Worm"] = 1.85,
	["Elephant"] = 2.39,
	["Triceratops"] = 1.93,
	["Gumball Golem"] = 1.89,
	["Shark"] = 2.32,
	["Error 404"] = 1.77,
	["Griffin"] = 1.42,
	["Lava Snake"] = 1.36,
	["Seraph Lion"] = 1.18,
	["Brick Golem"] = 1.95,
	["Neon Titan"] = 1.71,
	["Rift Wolf"] = 1.19,
	["Reaper"] = 1.53,
	["Fractal Rhino"] = 1.5,
	["Neon Cobra"] = 2.43,
	["Pterodactyl"] = 1.24,
	["Singularity"] = 1.72,
	["Sphinx"] = 2.1,
	["Camel"] = 1.87,
	["Prism Serpent"] = 1.54,
	["Gargoyle"] = 1.51,
	["Sky Ray"] = 1.84,
	["Golden Stag"] = 1.13,
	["Rhino"] = 2.22,
	["Cerberus"] = 2.21,
	["Angel Dog"] = 1.26,
	["Hippo"] = 2.26,
	["Super Hippo"] = 2.26,
	["Phoenix"] = 1.44,
	["Glitch Fox"] = 1.31,
	["Polar Bear"] = 2.27,
	["Walrus"] = 1.77,
	["Celestial Moth"] = 1.48,
	["Marshmallow Yak"] = 2.37,
	["Unicorn"] = 1.75,
	["Gorilla"] = 2.12,
	["Pixel Cat"] = 1.4,
	["Lion"] = 1.59,
	["Zebra"] = 1.7,
	["Raptor"] = 1.54,
	["Bear"] = 2.53,
	["Rocking Horse"] = 1.44,
	["Cosmic Mantis"] = 1.87,
	["Halo Bunny"] = 1.21,
	["Tiger"] = 1.7,
	["Deer"] = 1.51,
	["Plush Dragon"] = 1.91,
	["Meteor Turtle"] = 1.93,
	["Spirit Wolf"] = 1.72,
	["Octopus"] = 1.34,
	["Thunder Ram"] = 2.18,
	["Magma Hound"] = 1.49
} do
	v_u_1.AnimalScale[v191] = v192
end
v_u_1.RevealFit = {
	["Titan Mech"] = 0.62,
	["Luminescent Overseer"] = 0.63,
	["Radiant Dragon"] = 0.63,
	["Space Whale"] = 0.63,
	["Infinity Dragon"] = 0.63,
	["Transcendent Dragon"] = 0.64,
	["Dragon"] = 0.64,
	["Shiny Hydra"] = 0.64,
	["Eclipse Hydra"] = 0.64,
	["Bone Dragon"] = 0.64,
	["Void Dragon"] = 0.65,
	["Seraphim"] = 0.66,
	["Crystal Wyrm"] = 0.66,
	["Archangel Dragon"] = 0.67,
	["Cloud Whale"] = 0.68,
	["Rainbow Serpent"] = 0.68,
	["Pegasus"] = 0.69,
	["Giraffe"] = 0.7,
	["Seraph Lion"] = 0.7,
	["Rift Wolf"] = 0.71,
	["Pterodactyl"] = 0.72,
	["Lava Snake"] = 0.72,
	["Golden Stag"] = 0.72,
	["Angel Dog"] = 0.73,
	["T-Rex"] = 0.73,
	["Griffin"] = 0.74,
	["Glitch Fox"] = 0.75,
	["Fractal Rhino"] = 0.78,
	["Anaconda"] = 0.78,
	["Reaper"] = 0.78,
	["Geode Titan"] = 0.79,
	["Gargoyle"] = 0.79,
	["Mammoth"] = 0.79,
	["Phoenix"] = 0.8,
	["Magma Golem"] = 0.8,
	["Prism Serpent"] = 0.8,
	["Kraken"] = 0.81,
	["Celestial Moth"] = 0.81,
	["Halo Bunny"] = 0.82,
	["Neon Titan"] = 0.83,
	["Pixel Cat"] = 0.83,
	["Yeti"] = 0.83,
	["Error 404"] = 0.84,
	["Singularity"] = 0.85,
	["Mecha Rhino"] = 0.85,
	["Sand Worm"] = 0.86,
	["Rocking Horse"] = 0.86,
	["Gumball Golem"] = 0.87,
	["Comet Fox"] = 0.88,
	["Octopus"] = 0.88,
	["Triceratops"] = 0.88,
	["Stegosaurus"] = 0.88,
	["Sky Ray"] = 0.89,
	["Raptor"] = 0.89,
	["Camel"] = 0.89,
	["Brick Golem"] = 0.9,
	["Walrus"] = 0.9,
	["Ginger Rex"] = 0.91,
	["Lion"] = 0.91,
	["Unicorn"] = 0.91,
	["Deer"] = 0.92,
	["Magma Hound"] = 0.94,
	["Zebra"] = 0.94,
	["Sphinx"] = 0.96,
	["Tiger"] = 0.96,
	["Void Eye"] = 0.96,
	["Jack Box"] = 0.97,
	["Shark"] = 0.99,
	["Rhino"] = 1
}
for v193, v194 in {
	["Clockwork Griffin"] = 0.76,
	["Gearfang Sabertooth"] = 0.75,
	["Hourglass Behemoth"] = 0.74,
	["Pendulum Scorpion"] = 0.72,
	["Chrono Mammoth"] = 0.69,
	["Paradox Phoenix"] = 0.67,
	["Epoch Leviathan"] = 0.74,
	["Chrono Dragon"] = 0.59
} do
	v_u_1.RevealFit[v193] = v194
end
for v195, v196 in {
	["Nebula Manta"] = 0.7,
	["Imperial Wyvern"] = 0.68,
	["Singularity Wolf"] = 0.68,
	["Constellation Basilisk"] = 0.67,
	["Aurora Pegasus"] = 0.65,
	["Astral Colossus"] = 1.19,
	["Empyrean Leviathan"] = 0.63,
	["Emperor Dragon"] = 0.58
} do
	v_u_1.RevealFit[v195] = v196
end
for v197, v198 in {
	["Sludge Rat"] = 0.64,
	["Pipe Gator"] = 0.6,
	["Sludge Crab"] = 0.84,
	["Rust Snapper"] = 0.61,
	["Sludge Wyrm"] = 0.56,
	["Toxic Hydra"] = 0.92,
	["Rat King"] = 1.07,
	["Biohazard Kraken"] = 0.75
} do
	v_u_1.RevealFit[v197] = v198
end
for v199, v200 in {
	["Tourney Ram"] = 1.19,
	["Moat Serpent"] = 0.61,
	["Shield Beetle"] = 0.77,
	["Nightmare Destrier"] = 0.9,
	["Bastion Tortoise"] = 1.25,
	["Belfry Bat"] = 0.57,
	["Crownfire Dragon"] = 0.54,
	["Sunforged Phoenix"] = 0.79
} do
	v_u_1.RevealFit[v199] = v200
end
for v201, v202 in {
	["Lantern Koi"] = 1.02,
	["Ronin Crane"] = 0.95,
	["Blade Mantis"] = 1.33,
	["Phantom Shogun"] = 0.92,
	["Oni Boar"] = 1.06,
	["Guardian Lion"] = 1.34,
	["Nine-Tailed Kitsune"] = 0.95,
	["Thunder Raiju"] = 0.87
} do
	v_u_1.RevealFit[v201] = v202
end
for v203, v204 in {
	["Wisp Fox"] = 0.62,
	["Moonmoth"] = 0.55,
	["Prism Stag"] = 0.58,
	["Star Weaver"] = 0.64,
	["Oracle Owl"] = 0.45,
	["Aurora Whale"] = 0.48,
	["Starfall Wyrm"] = 0.46,
	["Astral Archon"] = 0.475
} do
	v_u_1.RevealFit[v203] = v204
end
for v205, v206 in {
	["Dread Stallion"] = 0.83,
	["Chainbreaker Bear"] = 0.94,
	["Hellfire Tiger"] = 0.9,
	["Ghost Train"] = 0.93,
	["Executioner Mantis"] = 0.83,
	["Nightmare Chimera"] = 0.7,
	["Carnage Hydra"] = 1.08,
	["Wheel of Dread"] = 0.83
} do
	v_u_1.RevealFit[v205] = v206
end
for v207, v208 in {
	["Reefback"] = 1.04,
	["Harbor Ripper"] = 0.88,
	["Bonecrest"] = 1.1,
	["Towerbreaker"] = 1.02,
	["Stormspine"] = 1.11,
	["Dreadwing"] = 0.935,
	["Trench Horror"] = 1.055,
	["Abyssal King"] = 0.915,
	["Piston Lynx"] = 1.355,
	["Dozer Rhino"] = 1.325,
	["Railgun Raptor"] = 1.195,
	["Siege Mammoth"] = 0.88,
	["Turbine Wyvern"] = 1.14,
	["Harbor Guardian"] = 1.17,
	["Twin Hammer"] = 1.18,
	["Omega Colossus"] = 1.28
} do
	v_u_1.AnimalScale[v207] = v208
end
for v209, v210 in {
	["Reefback"] = 0.655,
	["Harbor Ripper"] = 0.5,
	["Bonecrest"] = 0.73,
	["Towerbreaker"] = 0.455,
	["Stormspine"] = 0.5,
	["Dreadwing"] = 0.52,
	["Trench Horror"] = 0.475,
	["Abyssal King"] = 0.46,
	["Piston Lynx"] = 0.72,
	["Dozer Rhino"] = 0.72,
	["Railgun Raptor"] = 0.515,
	["Siege Mammoth"] = 0.36,
	["Turbine Wyvern"] = 0.465,
	["Harbor Guardian"] = 0.495,
	["Twin Hammer"] = 0.53,
	["Omega Colossus"] = 0.43
} do
	v_u_1.RevealFit[v209] = v210
end
for v211, v212 in {
	["Dawnhorn"] = 1.45,
	["Duskmane"] = 1.4,
	["Oathkeeper"] = 1.5,
	["Oathbreaker"] = 1.55,
	["Scales of Judgement"] = 1.2,
	["Armageddon"] = 1.42
} do
	v_u_1.AnimalScale[v211] = v212
end
for v213, v214 in {
	["Dawnhorn"] = 0.6,
	["Duskmane"] = 0.55,
	["Oathkeeper"] = 0.58,
	["Oathbreaker"] = 0.6,
	["Scales of Judgement"] = 0.5,
	["Armageddon"] = 0.5
} do
	v_u_1.RevealFit[v213] = v214
end
local v215 = v_u_1.AnimalScale
local v216 = v_u_1.AnimalScale
v215.Radiance = 1.333
v216.Ruin = 1.333
local v217 = v_u_1.RevealFit
local v218 = v_u_1.RevealFit
v217.Radiance = 0.58
v218.Ruin = 0.58
for v219, v220 in v_u_1.Animals do
	local v221 = (v219:find("Dragon") or v219 == "Luminescent Overseer") and 1.6 or (v220.zone >= 17 and 1.5 or false)
	if not v221 then
		continue
	end
	local v222 = v_u_1.AnimalScale[v219] or 1
	local v223 = v222 * v221
	v_u_1.AnimalScale[v219] = v223
	local v224 = v_u_1.RevealFit
	local v225 = v_u_1.RevealFit[v219] or 1
	local v226 = v223 / 1.3
	local v227 = v225 * math.max(1, v226)
	local v228 = v222 / 1.3
	v224[v219] = v227 / math.max(1, v228)
end
for v229, v230 in {
	["Frog"] = 1.2,
	["Crystal Bunny"] = 0.92,
	["Clownfish"] = 1.08,
	["Chicken"] = 0.96,
	["Candy Snail"] = 1.1,
	["Rubber Duck"] = 1.22,
	["Parrot"] = 0.86,
	["Toucan"] = 1.04,
	["Bolt Bug"] = 1.11,
	["Rabbit"] = 0.85,
	["Star Slime"] = 1.35,
	["Diamond Beetle"] = 1.21,
	["Seahorse"] = 1.12,
	["Snow Owl"] = 0.98,
	["Gummy Bear"] = 1.2,
	["Lava Slime"] = 1.45,
	["Dodo"] = 1.35,
	["Cupcake Hog"] = 1.46,
	["Saucer"] = 1.34,
	["Teddy Bear"] = 1.21,
	["Shadow Cat"] = 1.1,
	["Scorpion"] = 1.01,
	["Gem Turtle"] = 1.34,
	["Lizard"] = 1.13,
	["Vulture"] = 1.2,
	["Robo Dog"] = 1.36,
	["Anglerfish"] = 1.82,
	["Drone Owl"] = 1.08,
	["Penguin"] = 1.31,
	["Fox"] = 1.18,
	["Scrap Crab"] = 1.32,
	["Skull Spider"] = 1.04,
	["Ember Bat"] = 0.74,
	["Magic Glow Pencil"] = 1.47,
	["Cloud Sheep"] = 1.61,
	["Star Jelly"] = 1.53,
	["Jack Box"] = 1.19
} do
	v_u_1.AnimalScale[v229] = v230
end
for v231, v232 in {
	["Angel Dog"] = 0.602,
	["Archangel Dragon"] = 0.52,
	["Cloud Whale"] = 0.577,
	["Golden Stag"] = 0.588,
	["Halo Bunny"] = 0.522,
	["Seraph Lion"] = 0.496,
	["Seraphim"] = 0.408,
	["Shadow Cat"] = 0.385,
	["Singularity"] = 0.444,
	["Space Whale"] = 0.635,
	["Star Slime"] = 0.284,
	["Void Dragon"] = 0.685,
	["Void Eye"] = 0.457
} do
	local v233 = v_u_1.AnimalScale[v231] or 1
	local v234 = v233 / 1.3
	local v235 = v233 / math.max(1, v234) * (v_u_1.RevealFit[v231] or 1)
	local v236 = v233 * v232
	v_u_1.AnimalScale[v231] = v236
	local v237 = v_u_1.RevealFit
	local v238 = v235 * v232
	local v239 = v236 / 1.3
	v237[v231] = v238 / (v236 / math.max(1, v239))
end
v_u_1.PenScale = {
	["Celestial Dragon"] = 2.5,
	["Derby Destroyer"] = 2.5,
	["Jolly Warbear"] = 1.8,
	["Radiance"] = 1.6,
	["Ruin"] = 1.6
}
v_u_1.Joy = {}
for v240, v241 in {
	["hop"] = {
		"Chicken",
		"Rabbit",
		"Fox",
		"Deer",
		"Spirit Wolf",
		"Rudolph",
		"Gingerbread Man",
		"Nutcracker",
		"Rubberband Ball",
		"Zebra",
		"Lizard",
		"Frog",
		"Tiger",
		"Penguin",
		"Snow Owl",
		"Magma Hound",
		"Lava Slime",
		"Crystal Bunny",
		"Diamond Beetle",
		"Unicorn",
		"Star Slime",
		"Shadow Cat",
		"Dodo",
		"Raptor",
		"Rubber Duck",
		"Teddy Bear",
		"Jack Box",
		"Plush Dragon",
		"Bolt Bug",
		"Robo Dog",
		"Scrap Crab",
		"Gummy Bear",
		"Cupcake Hog",
		"Cloud Sheep",
		"Thunder Ram",
		"Skull Spider",
		"Comet Fox",
		"Halo Bunny",
		"Angel Dog",
		"Golden Stag",
		"Pixel Cat",
		"Glitch Fox",
		"Rift Wolf",
		"Sludge Rat",
		"Tourney Ram",
		"Nine-Tailed Kitsune"
	},
	["drift"] = {
		"Magic Glow Pencil",
		"Luminescent Overseer",
		"Ornament",
		"Vulture",
		"Parrot",
		"Toucan",
		"Phoenix",
		"Ember Bat",
		"Space Whale",
		"Void Eye",
		"Singularity",
		"Pterodactyl",
		"Drone Owl",
		"Clownfish",
		"Octopus",
		"Shark",
		"Anglerfish",
		"Seahorse",
		"Kraken",
		"Sky Ray",
		"Reaper",
		"Saucer",
		"Star Jelly",
		"Celestial Moth",
		"Cloud Whale",
		"Seraphim",
		"Error 404",
		"Paradox Phoenix",
		"Nebula Manta",
		"Belfry Bat",
		"Sunforged Phoenix",
		"Lantern Koi",
		"Moonmoth",
		"Aurora Whale"
	}
} do
	for _, v242 in v241 do
		v_u_1.Joy[v242] = v240
	end
end
function v_u_1.PenSize(p243)
	local v244 = v_u_1.Sizes[p243.size].scale
	local v245 = (v_u_1.PenScale[p243.kind] or 1) * math.sqrt(v244)
	return math.max(v244, v245)
end
function v_u_1.RevealScale(p246)
	local v247 = 0.75 * v_u_1.Sizes[p246.size].scale
	local v248 = (v_u_1.AnimalScale[p246.kind] or 1) / 1.3
	return v247 / math.max(1, v248) * (v_u_1.RevealFit[p246.kind] or 1)
end
v_u_1.TrainSfx = {
	"Punch",
	"Hit",
	"Hit",
	"SwordSound1",
	"SwordSound2",
	"SwordSlash",
	"AxeChop",
	"SwordSound1",
	"LaserShort",
	"HammerSmash",
	"LaserGun",
	"HammerSmash",
	"PlasmaShot",
	"AxeChop",
	"Boom",
	"BladeMastersHit",
	"SwordSlash",
	"PunchSound",
	"BladeMastersHit",
	"SwordSlash"
}
for _, v249 in GearTierData.list do
	v_u_1.Gear[v249.tier] = v249.gear
	v_u_1.TrainSfx[v249.tier] = v249.sfx or v_u_1.TrainSfx[v249.like]
end
v_u_1.Mutations = {
	["Normal"] = {
		["mult"] = 1,
		["weight"] = 100
	},
	["Gold"] = {
		["mult"] = 2,
		["weight"] = 6,
		["color"] = nil,
		["color"] = v2(255, 205, 40)
	},
	["Diamond"] = {
		["mult"] = 3,
		["weight"] = 1.5,
		["color"] = nil,
		["color"] = v2(120, 225, 255)
	},
	["Rainbow"] = {
		["mult"] = 10,
		["weight"] = 0.375,
		["color"] = nil,
		["color"] = v2(255, 120, 235)
	}
}
v_u_1.MutationOrder = {
	"Normal",
	"Gold",
	"Diamond",
	"Rainbow"
}
function v_u_1.Super(p250)
	local v251 = v_u_1.Animals[p250]
	local v252
	if v251 == nil then
		v252 = false
	else
		v252 = v251.rarity == "Titan" and true or v251.rarity == "Primordial"
	end
	return v252
end
v_u_1.NoMut = {
	["Ruin"] = true,
	["Radiance"] = true
}
v_u_1.Once = {
	["Ruin"] = true,
	["Radiance"] = true
}
v_u_1.OnceMult = 7
for v253 in v_u_1.Once do
	if not v_u_1.Animals[v253] then
		continue
	end
	v_u_1.Animals[v253].unsellable = true
end
function v_u_1.Owns(p254, p255)
	for _, v256 in p254.Animals do
		if v256.kind ~= p255 then
			continue
		end
		return true
	end
	return false
end
function v_u_1.IndexPets(p257, p258)
	local v259 = {}
	for _, v260 in v_u_1.Zones[p257].animals do
		if p258 ~= "Normal" and v_u_1.NoMut[v260] then
			continue
		end
		table.insert(v259, v260)
	end
	return v259
end
function v_u_1.IndexTotal()
	local v261 = #v_u_1.AnimalOrder * #v_u_1.MutationOrder + #v_u_1.Exclusive
	for _, v262 in v_u_1.AnimalOrder do
		v261 = v261 - (v_u_1.NoMut[v262] and #v_u_1.MutationOrder - 1 or 0)
	end
	return math.max(1, v261)
end
v_u_1.Sizes = {
	["Normal"] = {
		["mult"] = 1,
		["weight"] = 100,
		["scale"] = 1
	},
	["Big"] = {
		["mult"] = 1.5,
		["weight"] = 15,
		["scale"] = 1.25,
		["color"] = nil,
		["color"] = v2(110, 230, 120)
	},
	["Large"] = {
		["mult"] = 2,
		["weight"] = 9,
		["scale"] = 1.6,
		["color"] = nil,
		["color"] = v2(90, 170, 255)
	},
	["Huge"] = {
		["mult"] = 3.5,
		["weight"] = 1.2,
		["scale"] = 3,
		["color"] = nil,
		["color"] = v2(200, 110, 255)
	},
	["Ginormous"] = {
		["mult"] = 8,
		["weight"] = 0.01102,
		["scale"] = 4,
		["color"] = nil,
		["color"] = v2(255, 90, 60)
	},
	["Titanic"] = {
		["mult"] = 8,
		["weight"] = 0.01102,
		["scale"] = 4,
		["color"] = nil,
		["color"] = v2(255, 90, 60)
	}
}
v_u_1.SizeOrder = {
	"Normal",
	"Big",
	"Large",
	"Huge",
	"Ginormous"
}
v_u_1.Deals = {
	{
		["id"] = "Adrenaline",
		["name"] = "Training Potion",
		["desc"] = "2x Power gain",
		["buff"] = "Power",
		["mult"] = 2,
		["time"] = 300,
		["costMult"] = 40,
		["icon"] = "rbxassetid://98683806666105"
	},
	{
		["id"] = "LuckPotion",
		["name"] = "Luck Potion",
		["desc"] = "2x Luck",
		["buff"] = "Luck",
		["mult"] = 2,
		["time"] = 300,
		["costMult"] = 60,
		["icon"] = "rbxassetid://134821076901556"
	},
	{
		["id"] = "CashPotion",
		["name"] = "Cash Potion",
		["desc"] = "2x Animal cash",
		["buff"] = "Cash",
		["mult"] = 2,
		["time"] = 300,
		["costMult"] = 50,
		["icon"] = "rbxassetid://90241216947893"
	},
	{
		["id"] = "WarHorn",
		["name"] = "Mega Cash Potion",
		["desc"] = "3x Animal cash",
		["buff"] = "Cash",
		["mult"] = 3,
		["time"] = 180,
		["costMult"] = 90,
		["icon"] = "rbxassetid://119811034351970"
	},
	{
		["id"] = "MegaShot",
		["name"] = "Mega Training Potion",
		["desc"] = "3x Power gain",
		["buff"] = "Power",
		["mult"] = 3,
		["time"] = 180,
		["costMult"] = 90,
		["icon"] = "rbxassetid://133614115705284"
	}
}
v_u_1.DealPeriod = 480
v_u_1.Badges = {
	["Welcome"] = 3977249872740282
}
v_u_1.Passes = {
	["SuperTank"] = 2098477150,
	["Juggernaut"] = 2100973216,
	["Train2x"] = 2098951226,
	["Cash2x"] = 2098645069
}
v_u_1.PassField = {
	["SuperTank"] = "Tank",
	["Juggernaut"] = "Jug",
	["Train2x"] = "Train2x",
	["Cash2x"] = "Cash2x"
}
v_u_1.PassPrice = {
	["SuperTank"] = 699,
	["Juggernaut"] = 299,
	["Train2x"] = 79,
	["Cash2x"] = 59,
	["VIP"] = 299,
	["AutoBubble"] = 49,
	["Luck2x"] = 99,
	["BigBag"] = 99
}
local v263 = v_u_1.Passes
local v264 = v_u_1.Passes
local v265 = v_u_1.Passes
v263.VIP = 2107532324
v264.AutoBubble = 2110480243
v265.Luck2x = 2109457196
v_u_1.PassExtra = {
	["VIP"] = "VIP",
	["AutoBubble"] = "AutoBubble",
	["Luck2x"] = "Luck2x",
	["BigBag"] = "BigBag"
}
v_u_1.Passes.BigBag = 2122340972
function v_u_1.CatchTier(p266)
	local v267 = p266 and v_u_1.ZoneAt(v_u_1.Reach(p266.Power or 0)) or 1
	return v267 <= 5 and 1 or (v267 <= 10 and 2 or (v267 <= 15 and 3 or (v267 <= 18 and 4 or 5)))
end
function v_u_1.BagCap(p268)
	return p268 and p268.BigBag and 160 or 80
end
v_u_1.Products = {
	["ArmySkip1"] = {
		["id"] = 3736910850,
		["price"] = 49
	},
	["ArmySkip2"] = {
		["id"] = 3736910872,
		["price"] = 199
	},
	["ArmySkip3"] = {
		["id"] = 3736910897,
		["price"] = 399
	},
	["PenSkip1"] = {
		["id"] = 3736910926,
		["price"] = 49
	},
	["PenSkip2"] = {
		["id"] = 3736910943,
		["price"] = 199
	},
	["PenSkip3"] = {
		["id"] = 3736910963,
		["price"] = 399
	},
	["GearSkip1"] = {
		["id"] = 3736910974,
		["price"] = 49
	},
	["GearSkip2"] = {
		["id"] = 3736910998,
		["price"] = 199
	},
	["GearSkip3"] = {
		["id"] = 3736911018,
		["price"] = 399
	},
	["GearSkip4"] = {
		["id"] = 3736911042,
		["price"] = 999
	},
	["GearSkip5"] = {
		["id"] = 3736911357,
		["price"] = 1999
	},
	["FoodSkip1"] = {
		["id"] = 3736911382,
		["price"] = 49
	},
	["FoodSkip2"] = {
		["id"] = 3736911402,
		["price"] = 199
	},
	["FoodSkip3"] = {
		["id"] = 3736911421,
		["price"] = 399
	},
	["FoodSkip4"] = {
		["id"] = 3736911446,
		["price"] = 999
	},
	["FoodSkip5"] = {
		["id"] = 3736911458,
		["price"] = 1999
	},
	["OfflineDouble"] = {
		["id"] = 3736911479,
		["price"] = 39
	},
	["DealPotion"] = {
		["id"] = 3736911501,
		["price"] = 39
	},
	["Insane1"] = {
		["id"] = 3736911521,
		["price"] = 99
	},
	["Insane10"] = {
		["id"] = 3736911536,
		["price"] = 899
	},
	["Insane100"] = {
		["id"] = 3736911831,
		["price"] = 7999
	},
	["Bubble25"] = {
		["id"] = 3736910520,
		["price"] = 3
	},
	["Bubble30"] = {
		["id"] = 3742555990,
		["price"] = 13
	},
	["CelestialMech"] = {
		["id"] = 3742556396,
		["price"] = 5
	},
	["UpgradeMech"] = {
		["id"] = 3746266387,
		["price"] = 9
	},
	["JollyPass"] = {
		["id"] = 3742983764,
		["price"] = 299
	},
	["PassSkip"] = {
		["id"] = 3742983776,
		["price"] = 29
	},
	["PassRestart"] = {
		["id"] = 3742983793,
		["price"] = 399
	},
	["PassSkipAll"] = {
		["id"] = 3742983807,
		["price"] = 999
	},
	["Presents1"] = {
		["id"] = 3742983857,
		["price"] = 79
	},
	["Presents2"] = {
		["id"] = 3742983873,
		["price"] = 349
	},
	["Presents3"] = {
		["id"] = 3742983884,
		["price"] = 899
	},
	["HackerTrain"] = {
		["id"] = 3742584944,
		["price"] = 199
	},
	["HeavenlyTrain"] = {
		["id"] = 3742584956,
		["price"] = 699
	},
	["GoldenPet"] = {
		["id"] = 3737818379,
		["price"] = 39
	},
	["DiamondPet"] = {
		["id"] = 3737818386,
		["price"] = 139
	},
	["RainbowPet"] = {
		["id"] = 3741663593,
		["price"] = 599
	},
	["MultiSkip1"] = {
		["id"] = 3741663180,
		["price"] = 49
	},
	["MultiSkip2"] = {
		["id"] = 3741680844,
		["price"] = 199
	},
	["MultiSkip3"] = {
		["id"] = 3741680983,
		["price"] = 399
	},
	["ChargeSkip1"] = {
		["id"] = 3748649272,
		["price"] = 149
	},
	["ChargeSkip2"] = {
		["id"] = 3748649276,
		["price"] = 249
	},
	["ChargeSkip3"] = {
		["id"] = 3748649280,
		["price"] = 449
	},
	["MutMasterSkip"] = {
		["id"] = 3748846463,
		["price"] = 499
	},
	["RadiantSkip"] = {
		["id"] = 3748846472,
		["price"] = 499
	},
	["LuckyClover"] = {
		["id"] = 3738131507,
		["price"] = 99
	},
	["Grandmaster"] = {
		["id"] = 3738131660,
		["price"] = 299
	},
	["DerbyDestroyer"] = {
		["id"] = 3748029798,
		["price"] = 499
	},
	["JollyWarbear"] = {
		["id"] = 3748801296,
		["price"] = 99
	},
	["GoldCatch3"] = {
		["id"] = 3743709136,
		["price"] = 29
	},
	["TopCatch1"] = {
		["id"] = 3743709280,
		["price"] = 49
	},
	["TopCatch2"] = {
		["id"] = 3743719468,
		["price"] = 99
	},
	["TopCatch3"] = {
		["id"] = 3743719478,
		["price"] = 199
	},
	["TopCatch4"] = {
		["id"] = 3743719485,
		["price"] = 399
	},
	["TopCatch5"] = {
		["id"] = 3743719589,
		["price"] = 799
	},
	["JackpotCatch1"] = {
		["id"] = 3743709291,
		["price"] = 249
	},
	["JackpotCatch2"] = {
		["id"] = 3743719598,
		["price"] = 499
	},
	["JackpotCatch3"] = {
		["id"] = 3743719608,
		["price"] = 999
	},
	["JackpotCatch4"] = {
		["id"] = 3743719682,
		["price"] = 1999
	},
	["JackpotCatch5"] = {
		["id"] = 3743719693,
		["price"] = 3999
	},
	["LuckyBundle"] = {
		["id"] = 3743709299,
		["price"] = 399
	},
	["ServerLuck2"] = {
		["id"] = 3740164942,
		["price"] = 39
	},
	["ServerLuck4"] = {
		["id"] = 3740164967,
		["price"] = 139
	},
	["ServerLuck8"] = {
		["id"] = 3740164984,
		["price"] = 399
	},
	["ServerLuck16"] = {
		["id"] = 3740165004,
		["price"] = 899
	},
	["ServerLuck32"] = {
		["id"] = 3740165018,
		["price"] = 2249
	},
	["ServerLuck64"] = {
		["id"] = 3740165032,
		["price"] = 4999
	},
	["StarterPack"] = {
		["id"] = 3737285466,
		["price"] = 39
	},
	["RainbowPack"] = {
		["id"] = 3737285490,
		["price"] = 99
	},
	["HeavenlyPack"] = {
		["id"] = 3737285507,
		["price"] = 499
	},
	["Spin1"] = {
		["id"] = 3737285613,
		["price"] = 19
	},
	["Spin10"] = {
		["id"] = 3737285628,
		["price"] = 189
	},
	["Cash1"] = {
		["id"] = 3736911856,
		["price"] = 19
	},
	["Cash2"] = {
		["id"] = 3736911874,
		["price"] = 179
	},
	["Cash3"] = {
		["id"] = 3736911888,
		["price"] = 399
	},
	["Power1"] = {
		["id"] = 3736911911,
		["price"] = 19
	},
	["Power2"] = {
		["id"] = 3736911934,
		["price"] = 179
	},
	["Power3"] = {
		["id"] = 3736911957,
		["price"] = 399
	},
	["GiftSuperTank"] = {
		["id"] = 3736911985,
		["price"] = 699
	},
	["GiftJuggernaut"] = {
		["id"] = 3736912008,
		["price"] = 299
	},
	["GiftTrain2x"] = {
		["id"] = 3736912024,
		["price"] = 79
	},
	["GiftCash2x"] = {
		["id"] = 3736912263,
		["price"] = 59
	},
	["GiftInsane1"] = {
		["id"] = 3736912287,
		["price"] = 99
	},
	["GiftInsane10"] = {
		["id"] = 3736912300,
		["price"] = 899
	},
	["GiftInsane100"] = {
		["id"] = 3736912323,
		["price"] = 7999
	},
	["GiftCash1"] = {
		["id"] = 3736912342,
		["price"] = 19
	},
	["GiftCash2"] = {
		["id"] = 3736912366,
		["price"] = 179
	},
	["GiftCash3"] = {
		["id"] = 3736912387,
		["price"] = 399
	},
	["GiftPower1"] = {
		["id"] = 3736912413,
		["price"] = 19
	},
	["GiftPower2"] = {
		["id"] = 3736912430,
		["price"] = 179
	},
	["GiftPower3"] = {
		["id"] = 3736912455,
		["price"] = 399
	}
}
v_u_1.PackMinutes = { 1, 10, 30 }
v_u_1.TrainRate = 240
v_u_1.Insane = {
	["id"] = "Insane",
	["name"] = "Infinity Potion",
	["desc"] = "10x cash, training and luck for 10 minutes",
	["mult"] = 10,
	["time"] = 600,
	["icon"] = "rbxassetid://116435955587443"
}
v_u_1.Insane.mutLuck = 3.8
v_u_1.ShadowTris = 5000
v_u_1.Bubble25Time = 3
v_u_1.LuckyCatchesOn = false
v_u_1.LuckyBundle = {
	["insane"] = 3,
	["top"] = 0,
	["gold"] = 9,
	["minutes"] = 30
}
v_u_1.Bubble30Time = 5
v_u_1.Bubble30Every = 300
v_u_1.TrainSkins = {
	["Hacker"] = {
		["order"] = 1,
		["name"] = "Hacker Training",
		["field"] = "HackerTrain",
		["product"] = "HackerTrain",
		["mult"] = 4
	},
	["Heavenly"] = {
		["order"] = 2,
		["name"] = "Heavenly Training",
		["field"] = "HeavenlyTrain",
		["product"] = "HeavenlyTrain",
		["mult"] = 10
	}
}
function v_u_1.SkinBoost(p269)
	return (workspace:GetAttribute("SkinEnd_" .. p269) or 0) > os.time()
end
function v_u_1.TrainSkinOf(p270)
	local v271 = p270.HackerTrain or v_u_1.SkinBoost("Hacker")
	local v272 = p270.HeavenlyTrain or v_u_1.SkinBoost("Heavenly")
	return v272 and v271 and "HeavenlyHacker" or (v272 and "Heavenly" or (v271 and "Hacker" or nil))
end
function v_u_1.TrainMult(p273, p274)
	local v275 = not (p273.HackerTrain or p274)
	if v275 then
		v275 = v_u_1.SkinBoost("Hacker")
	end
	local v276 = not (p273.HeavenlyTrain or p274)
	if v276 then
		v276 = v_u_1.SkinBoost("Heavenly")
	end
	local v277 = (v275 and v_u_1.TrainSkins.Hacker.mult or 0) + (v276 and v_u_1.TrainSkins.Heavenly.mult or 0)
	return v277 > 0 and v277 and v277 or 1
end
v_u_1.SkinFX = {
	["glyphs"] = "rbxassetid://122917541987439",
	["code"] = "rbxassetid://122873959127467",
	["halo"] = "rbxassetid://133084026463847",
	["feather"] = "rbxassetid://72220456295969",
	["ray"] = "rbxassetid://113989912181457"
}
function v_u_1.SkinTrain(p278, p279, p280)
	local v281 = Color3.fromRGB
	local v282 = p279 ~= "Heavenly"
	local v283 = p279 ~= "Hacker"
	local v284 = {}
	for _, v285 in p278:GetDescendants() do
		if not v285:IsA("BasePart") or v285.Transparency >= 1 then
			continue
		end
		local _, v286, v287 = v285.Color:ToHSV()
		if v285.Material == Enum.Material.Neon or v286 > 0.45 and v287 > 0.5 then
			v285.Color = v282 and v281(60, 255, 120) or v281(255, 232, 140)
			v285.Material = Enum.Material.Neon
		elseif v287 > 0.55 then
			v285.Color = v282 and v283 and v281(240, 196, 84) or (v283 and v281(255, 252, 240) or v281(16, 58, 34))
		else
			v285.Color = v282 and v281(7, 11, 9) or v281(236, 188, 78)
			v285.Reflectance = v282 and 0 or 0.15
			if not v282 or (v285.Size.Magnitude <= 3 or (not v285:IsA("Part") or #v284 >= 24)) then
				continue
			end
			table.insert(v284, v285)
		end
	end
	local v288 = p278:FindFirstChild("Bag")
	if v288 then
		local v289 = v_u_1.SkinFX
		for _, v290 in v284 do
			for _, v291 in {
				Enum.NormalId.Front,
				Enum.NormalId.Back,
				Enum.NormalId.Left,
				Enum.NormalId.Right
			} do
				local v292 = Instance.new("Texture")
				v292.Name = "CodeSkin"
				v292.Texture = v289.code
				v292.Face = v291
				v292.Color3 = v281(90, 255, 140)
				v292.StudsPerTileU = 2.6
				v292.StudsPerTileV = 2.6
				v292.Transparency = 0.1
				v292.Parent = v290
			end
		end
		if p280 then
			local v293 = v282 and v283 and 0.75 or 1
			local v294 = Instance.new("Attachment")
			v294.Name = "SkinTop"
			local v295 = v288.Size.Y / 2 + 2.4
			v294.Position = Vector3.new(0, v295, 0)
			v294.Parent = v288
			local v296 = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, 0.1),
				NumberSequenceKeypoint.new(0.8, 0.1),
				NumberSequenceKeypoint.new(1, 1)
			})
			local v297 = Instance.new("PointLight")
			v297.Name = "SkinLight"
			v297.Range = 12
			v297.Brightness = 1.3
			v297.Color = v282 and v283 and v281(200, 255, 170) or (v282 and v281(70, 255, 130) or v281(255, 236, 170))
			if v282 then
				for v298 = 1, 4 do
					local v299 = Instance.new("Attachment")
					v299.Name = "CodeTop"
					local v300 = v298 % 2 == 0 and 2 or -2
					local v301 = v288.Size.Y / 2 + 0.6
					local v302 = v298 > 2 and 2 or -2
					v299.Position = Vector3.new(v300, v301, v302)
					v299.Parent = v288
					local v303 = {
						["Texture"] = nil,
						["FlipbookLayout"] = nil,
						["FlipbookMode"] = nil,
						["FlipbookFramerate"] = nil,
						["FlipbookStartRandom"] = true,
						["Color"] = nil,
						["Rate"] = 5,
						["Lifetime"] = nil,
						["Speed"] = nil,
						["EmissionDirection"] = nil,
						["SpreadAngle"] = nil,
						["Size"] = nil,
						["Transparency"] = nil,
						["Rotation"] = nil,
						["Texture"] = v289.glyphs,
						["FlipbookLayout"] = Enum.ParticleFlipbookLayout.Grid4x4,
						["FlipbookMode"] = Enum.ParticleFlipbookMode.Loop,
						["FlipbookFramerate"] = NumberRange.new(5, 9),
						["Color"] = ColorSequence.new(v281(200, 255, 210), v281(40, 255, 110)),
						["Lifetime"] = NumberRange.new(1.2, 1.6),
						["Speed"] = NumberRange.new(5, 6),
						["EmissionDirection"] = Enum.NormalId.Bottom,
						["SpreadAngle"] = Vector2.new(0, 0),
						["Size"] = NumberSequence.new(0.8),
						["Transparency"] = v296,
						["Rotation"] = NumberRange.new(0)
					}
					local v304 = Instance.new("ParticleEmitter")
					v304.Name = "Code"
					v304.LightEmission = 1
					v304.LightInfluence = 0
					for v305, v306 in v303 do
						v304[v305] = v306
					end
					v304.Rate = v304.Rate * v293
					v304.Parent = v299
				end
				local v307 = {
					["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
					["Color"] = nil,
					["Rate"] = 6,
					["Lifetime"] = nil,
					["Speed"] = nil,
					["SpreadAngle"] = nil,
					["Size"] = nil,
					["Transparency"] = nil,
					["Color"] = ColorSequence.new(v281(180, 255, 200)),
					["Lifetime"] = NumberRange.new(0.3, 0.5),
					["Speed"] = NumberRange.new(0.5, 2),
					["SpreadAngle"] = Vector2.new(180, 180),
					["Size"] = NumberSequence.new(0.3),
					["Transparency"] = v296
				}
				local v308 = Instance.new("ParticleEmitter")
				v308.Name = "Bits"
				v308.LightEmission = 1
				v308.LightInfluence = 0
				for v309, v310 in v307 do
					v308[v309] = v310
				end
				v308.Rate = v308.Rate * v293
				v308.Parent = v288
				local v311 = Instance.new("SelectionBox")
				v311.Name = "SkinWire"
				v311.Adornee = p278:FindFirstChild("Target") or v288
				v311.Color3 = v281(70, 255, 130)
				v311.LineThickness = 0.03
				v311.Transparency = 0.15
				v311.SurfaceTransparency = 1
				v311.Parent = v288
			end
			if v283 then
				local v312 = {
					["Texture"] = nil,
					["Color"] = nil,
					["Rate"] = 1.4,
					["Lifetime"] = nil,
					["Speed"] = nil,
					["Size"] = nil,
					["LockedToPart"] = true,
					["Transparency"] = nil,
					["Rotation"] = nil,
					["ZOffset"] = 1,
					["Texture"] = v289.halo,
					["Color"] = ColorSequence.new(v281(255, 226, 120)),
					["Lifetime"] = NumberRange.new(2),
					["Speed"] = NumberRange.new(0),
					["Size"] = NumberSequence.new(4.4),
					["Transparency"] = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.3, 0.05),
						NumberSequenceKeypoint.new(0.7, 0.05),
						NumberSequenceKeypoint.new(1, 1)
					}),
					["Rotation"] = NumberRange.new(0)
				}
				local v313 = Instance.new("ParticleEmitter")
				v313.Name = "Halo"
				v313.LightEmission = 1
				v313.LightInfluence = 0
				for v314, v315 in v312 do
					v313[v314] = v315
				end
				v313.Rate = v313.Rate * v293
				v313.Parent = v294
				local v316 = {
					["Texture"] = nil,
					["LightEmission"] = 0.35,
					["Color"] = nil,
					["Rate"] = 2.4,
					["Lifetime"] = nil,
					["Speed"] = nil,
					["EmissionDirection"] = nil,
					["SpreadAngle"] = nil,
					["Drag"] = 1,
					["Acceleration"] = Vector3.new(0, -1.2, 0),
					["Rotation"] = nil,
					["RotSpeed"] = nil,
					["Size"] = nil,
					["Transparency"] = nil,
					["Texture"] = v289.feather,
					["Color"] = ColorSequence.new(v281(255, 255, 255)),
					["Lifetime"] = NumberRange.new(2.6, 3.6),
					["Speed"] = NumberRange.new(1, 2.2),
					["EmissionDirection"] = Enum.NormalId.Bottom,
					["SpreadAngle"] = Vector2.new(50, 50),
					["Rotation"] = NumberRange.new(0, 360),
					["RotSpeed"] = NumberRange.new(-90, 90),
					["Size"] = NumberSequence.new(0.95),
					["Transparency"] = v296
				}
				local v317 = Instance.new("ParticleEmitter")
				v317.Name = "Feathers"
				v317.LightEmission = 1
				v317.LightInfluence = 0
				for v318, v319 in v316 do
					v317[v318] = v319
				end
				v317.Rate = v317.Rate * v293
				v317.Parent = v294
				local v320 = {
					["Texture"] = "rbxasset://textures/particles/sparkles_main.dds",
					["Color"] = nil,
					["Rate"] = 9,
					["Lifetime"] = nil,
					["Speed"] = nil,
					["EmissionDirection"] = nil,
					["SpreadAngle"] = nil,
					["Size"] = nil,
					["Transparency"] = nil,
					["RotSpeed"] = nil,
					["Color"] = ColorSequence.new(v281(255, 232, 150)),
					["Lifetime"] = NumberRange.new(1.4, 2.2),
					["Speed"] = NumberRange.new(2, 3.5),
					["EmissionDirection"] = Enum.NormalId.Top,
					["SpreadAngle"] = Vector2.new(25, 25),
					["Size"] = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) }),
					["Transparency"] = v296,
					["RotSpeed"] = NumberRange.new(-60, 60)
				}
				local v321 = Instance.new("ParticleEmitter")
				v321.Name = "Glory"
				v321.LightEmission = 1
				v321.LightInfluence = 0
				for v322, v323 in v320 do
					v321[v322] = v323
				end
				v321.Rate = v321.Rate * v293
				v321.Parent = v288
				local v324 = {
					["Texture"] = nil,
					["Color"] = nil,
					["Rate"] = 2.5,
					["Lifetime"] = nil,
					["Speed"] = nil,
					["EmissionDirection"] = nil,
					["SpreadAngle"] = nil,
					["Size"] = nil,
					["Squash"] = nil,
					["Rotation"] = nil,
					["Transparency"] = nil,
					["Texture"] = v289.ray,
					["Color"] = ColorSequence.new(v281(255, 248, 215)),
					["Lifetime"] = NumberRange.new(1.8, 2.4),
					["Speed"] = NumberRange.new(1, 2),
					["EmissionDirection"] = Enum.NormalId.Top,
					["SpreadAngle"] = Vector2.new(5, 5),
					["Size"] = NumberSequence.new(4.5),
					["Squash"] = NumberSequence.new(1.2),
					["Rotation"] = NumberRange.new(0),
					["Transparency"] = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.55), NumberSequenceKeypoint.new(1, 1) })
				}
				local v325 = Instance.new("ParticleEmitter")
				v325.Name = "Rays"
				v325.LightEmission = 1
				v325.LightInfluence = 0
				for v326, v327 in v324 do
					v325[v326] = v327
				end
				v325.Rate = v325.Rate * v293
				v325.Parent = v288
			end
			v297.Parent = v288
		end
	else
		return
	end
end
function v_u_1.ArmySkipTier(p328)
	local v329 = p328 + 1
	return v_u_1.MaxArmy >= v329 and (v329 <= 5 and 1 or (v329 <= 7 and 2 or 3)) or nil
end
function v_u_1.PenSkipTier(p330)
	return v_u_1.MaxSlots > p330 and (p330 <= 10 and 1 or (p330 <= 14 and 2 or 3)) or nil
end
function v_u_1.GearSkipTier(p331)
	local v332 = p331 + 1
	return #v_u_1.Gear > v332 and (v332 <= 5 and 1 or (v332 <= 9 and 2 or (v332 <= 13 and 3 or (v332 <= 15 and 4 or 5)))) or nil
end
function v_u_1.FoodSkipTier(p333)
	local v334 = p333 + 1
	if #v_u_1.Foods <= v334 then
		return nil
	end
	local v335 = v_u_1.Foods[v334].area
	return v335 <= 4 and 1 or (v335 <= 8 and 2 or (v335 <= 12 and 3 or (v335 <= 15 and 4 or 5)))
end
local v_u_336 = {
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
	"Dc",
	"Ud",
	"Dd",
	"Td",
	"Qad",
	"Qid",
	"Sxd",
	"Spd",
	"Ocd",
	"Nod",
	"Vg"
}
function v_u_1.Format(p337)
	local v338 = p337 + 0.5
	local v339 = math.floor(v338)
	if v339 < 1000 then
		return tostring(v339)
	end
	local v340 = #v_u_336
	local v341 = math.log10(v339) / 3
	local v342 = math.floor(v341)
	local v343 = math.min(v340, v342)
	local v344 = v339 / 10 ^ (v343 * 3)
	return (v344 >= 100 and string.format("%d", v344) or (v344 >= 10 and string.format("%.1f", v344) or string.format("%.2f", v344))):gsub("(%..-)0+$", "%1"):gsub("%.$", "") .. v_u_336[v343]
end
function v_u_1.DummyMult(p345)
	return 1.35 ^ (p345 - 1)
end
function v_u_1.DummyCost(p346)
	local v347 = 100 * 2.3 ^ (p346 - 1)
	return math.floor(v347)
end
local v_u_348 = {
	150,
	1800,
	22000,
	450000,
	25000000,
	2000000000,
	450000000000
}
function v_u_1.ArmyCost(p349)
	return v_u_348[p349]
end
local v_u_350 = {
	240,
	5500,
	260000,
	25000000,
	15000000000,
	5500000000000,
	1300000000000000
}
function v_u_1.PenCost(p351)
	return v_u_350[(p351 - v_u_1.StartSlots) / 2 + 1]
end
v_u_1.Multi = {
	["zone"] = 10,
	["step"] = 0.01,
	["costs"] = nil,
	["costs"] = {
		5000000000,
		400000000000,
		30000000000000,
		2000000000000000,
		1.5e17
	}
}
function v_u_1.MultiOpen(p352)
	local v353 = (p352.Multi or 0) <= 0 and (p352.Power < v_u_1.Zones[v_u_1.Multi.zone].power and game:GetService("RunService"):IsStudio())
	if v353 then
		v353 = workspace:GetAttribute("MultiTest") == true
	end
	return v353
end
function v_u_1.MultiCost(p354)
	return v_u_1.Multi.costs[p354 + 1]
end
function v_u_1.MultiChance(p355)
	local v356 = game:GetService("RunService"):IsStudio()
	if v356 then
		v356 = workspace:GetAttribute("MultiTest") == true
	end
	if v356 then
		return 1
	end
	local v357 = p355.Multi or 0
	local v358 = #v_u_1.Multi.costs
	return math.min(v357, v358) * v_u_1.Multi.step
end
function v_u_1.MultiSkipTier(p359)
	local v360 = p359.Multi or 0
	if not v_u_1.MultiOpen(p359) or #v_u_1.Multi.costs <= v360 then
		return nil
	end
	local v361 = v360 < 1 and 1 or (v360 < 3 and 2 or 3)
	return v_u_1.Products["MultiSkip" .. v361].id > 0 and v361 and v361 or nil
end
v_u_1.Charge = {
	["step"] = 0.01,
	["costs"] = nil,
	["speed"] = 1.5,
	["luck"] = 1.5,
	["mut"] = 1.25,
	["size"] = 1.25,
	["seconds"] = 10,
	["costs"] = {
		3e17,
		7e17,
		1.5e18,
		4e18,
		1e19
	}
}
v_u_1.MutMaster = {
	["step"] = 0.04,
	["costs"] = nil,
	["costs"] = {
		3e19,
		1.5e20,
		7e20,
		3e21,
		1e22
	}
}
v_u_1.Radiant = {
	["cost"] = 5e28,
	["chance"] = 0.005,
	["length"] = 9,
	["outcomes"] = nil,
	["outcomes"] = {
		{ 30, "Diamond", "Large" },
		{ 40, "Normal", "Huge" },
		{ 15, "Gold", "Huge" },
		{ 10, "Rainbow", "Normal" },
		{ 4, "Rainbow", "Huge" },
		{ 1, "Rainbow", "Ginormous" }
	}
}
function v_u_1.ChargeOpen(p362)
	return (p362.Charge or 0) > 0 and true or (p362.Multi or 0) >= #v_u_1.Multi.costs
end
function v_u_1.MutMasterOpen(p363)
	return (p363.MutMaster or 0) > 0 and true or (p363.Charge or 0) >= #v_u_1.Charge.costs
end
function v_u_1.RadiantOpen(p364)
	return (p364.Radiant or 0) > 0 and true or (p364.MutMaster or 0) >= #v_u_1.MutMaster.costs
end
function v_u_1.ChargeChance(p365)
	local v366 = game:GetService("RunService"):IsStudio()
	if v366 then
		v366 = workspace:GetAttribute("ChargeTest") == true
	end
	if v366 then
		return 1
	end
	local v367 = p365.Charge or 0
	local v368 = #v_u_1.Charge.costs
	return math.min(v367, v368) * v_u_1.Charge.step
end
function v_u_1.MutMasterMult(p369)
	local v370 = p369.MutMaster or 0
	local v371 = #v_u_1.MutMaster.costs
	return 1 + math.min(v370, v371) * v_u_1.MutMaster.step
end
function v_u_1.RadiantChance(p372)
	local v373 = game:GetService("RunService"):IsStudio()
	if v373 then
		v373 = workspace:GetAttribute("RadiantTest") == true
	end
	return v373 and 1 or ((p372.Radiant or 0) >= 1 and v_u_1.Radiant.chance or 0)
end
function v_u_1.ChargeSkipTier(p374)
	local v375 = p374.Charge or 0
	if not v_u_1.ChargeOpen(p374) or #v_u_1.Charge.costs <= v375 then
		return nil
	end
	local v376 = v375 < 1 and 1 or (v375 < 3 and 2 or 3)
	return v_u_1.Products["ChargeSkip" .. v376].id > 0 and v376 and v376 or nil
end
function v_u_1.MutMasterSkipOpen(p377)
	local v378 = v_u_1.MutMasterOpen(p377)
	if v378 then
		v378 = (p377.MutMaster or 0) < #v_u_1.MutMaster.costs
	end
	return v378
end
function v_u_1.RadiantSkipOpen(p379)
	local v380 = v_u_1.RadiantOpen(p379)
	if v380 then
		v380 = (p379.Radiant or 0) < 1
	end
	return v380
end
v_u_1.FriendBoost = 0.1
v_u_1.FriendMax = 5
function v_u_1.FriendMult(p381)
	local v382 = v_u_1.FriendBoost
	local v383 = v_u_1.FriendMax
	local v384 = p381:GetAttribute("FriendsHere") or 0
	return 1 + v382 * math.min(v383, v384)
end
function v_u_1.BuffMult(p385, p386)
	local v387 = 1
	local v388 = p385.Buffs
	if v388 then
		v388 = p385.Buffs[p386]
	end
	if v388 and v388.t > os.time() then
		v387 = v388.m
	end
	local v389 = workspace:GetAttribute("BoostEnd_" .. p386)
	if v389 and os.time() < v389 then
		v387 = v387 * (workspace:GetAttribute("Boost_" .. p386) or 1)
	end
	if p386 == "Luck" then
		if p385.Luck2x then
			v387 = v387 * 2
		end
		v387 = v387 * v_u_1.ServerLuckNow()
	end
	return v387
end
function v_u_1.StreakMult(p390)
	local v391 = (p390.Streak or 0) // 10
	return math.min(100, v391) * 0.01 + 1
end
function v_u_1.PowerPerHit(p392, p393)
	local v394 = v_u_1.Gear[p392.Gear].power * v_u_1.DummyMult(p392.Dummy) * (1 + 0.5 * (p392.Army - 1) + (p392.Jug and 1 or 0) + (p392.Tank and 3 or 0)) * v_u_1.StreakMult(p392)
	if p392.Train2x then
		v394 = v394 * 2
	end
	if p392.VIP then
		v394 = v394 * v_u_1.VIP.power
	end
	local v395 = v394 * v_u_1.TrainMult(p392, p393) * (p393 and 1 or v_u_1.BuffMult(p392, "Power")) + 0.5
	local v396 = math.floor(v395)
	return math.max(1, v396)
end
function v_u_1.PowerMinutes(p397, p398)
	return v_u_1.PowerPerHit(p397, true) * 80 * p398
end
function v_u_1.Reach(p399)
	local _ = v_u_1.ZoneLength
	local v400 = 1
	for v401, v402 in v_u_1.Zones do
		if v402.power > p399 then
			continue
		end
		v400 = v401
	end
	local v403 = v_u_1.Zones[v400].power
	local v404 = math.max(v403, 10)
	local v405 = v_u_1.Zones[v400 + 1] and v_u_1.Zones[v400 + 1].power or v_u_1.EndPower
	local v406 = math.clamp(p399, v404, v405) / v404
	local v407 = math.log(v406)
	local v408 = v405 / v404
	local v409 = v407 / math.log(v408)
	local v410 = v_u_1.ZoneStart(v400)
	local v411 = v409 * 0.86 + 0.14
	return v410 + math.clamp(v411, 0.14, 0.999) * v_u_1.ZoneLen(v400)
end
v_u_1.DayCycle = 960
v_u_1.NightLength = 300
v_u_1.NightLuck = 1.25
function v_u_1.NightLeft()
	local v412 = workspace:GetServerTimeNow() % v_u_1.DayCycle
	local v413 = v_u_1.DayCycle - v_u_1.NightLength
	if v413 <= v412 then
		return v_u_1.DayCycle - v412
	else
		return nil, v413 - v412
	end
end
v_u_1.TrackScale = 1.6
v_u_1.TrackLead = 12
function v_u_1.ZoneLen(p414)
	return (p414 >= 13 and v_u_1.ZoneLength * 3 or v_u_1.ZoneLength) * v_u_1.TrackScale + (p414 == 1 and (v_u_1.TrackLead or 0) or 0)
end
function v_u_1.ZoneStart(p415)
	local v416 = 0
	for v417 = 1, p415 - 1 do
		v416 = v416 + v_u_1.ZoneLen(v417)
	end
	return v416
end
function v_u_1.ZoneAt(p418)
	local v419 = 1
	while v419 < #v_u_1.Zones and v_u_1.ZoneStart(v419 + 1) <= p418 do
		v419 = v419 + 1
	end
	return v419
end
v_u_1.ZoneDrop = 2.5
function v_u_1.TrackYAt(p420)
	return v_u_1.TrackY - (v_u_1.ZoneAt(p420) - 1) * v_u_1.ZoneDrop
end
function v_u_1.Luck(p421)
	local v422 = v_u_1.ZoneAt(p421)
	local v423 = (p421 - v_u_1.ZoneStart(v422)) / v_u_1.ZoneLen(v422)
	return math.clamp(v423, 0, 1) + 1 + (v422 - 1) * 0.1
end
function v_u_1.Depth(p424)
	local v425 = v_u_1.ZoneAt(p424)
	local v426 = (p424 - v_u_1.ZoneStart(v425)) / v_u_1.ZoneLen(v425)
	return math.clamp(v426, 0, 1) + 1
end
v_u_1.FoodBest = 1.3
v_u_1.FoodOldArea = 0.8
v_u_1.AreaBoost = {
	1.1,
	1.49,
	2.04,
	2.64,
	3.67,
	4.8,
	6.44,
	8.65,
	11.5,
	15.2,
	20,
	27.73,
	36,
	48.53,
	61.87,
	82,
	109.53,
	147.2,
	198,
	266,
	357,
	479,
	643,
	863,
	1158,
	1554,
	2085,
	2798
}
v_u_1.ZoneEmoji = {
	"\240\159\140\178",
	"\240\159\166\129",
	"\240\159\143\156\239\184\143",
	"\240\159\140\180",
	"\226\157\132\239\184\143",
	"\240\159\140\139",
	"\240\159\146\142",
	"\240\159\140\140",
	"\240\159\166\150",
	"\240\159\167\184",
	"\240\159\164\150",
	"\240\159\141\173",
	"\240\159\140\138",
	"\226\152\129\239\184\143",
	"\240\159\146\128",
	"\240\159\170\144",
	"\240\159\145\188",
	"\240\159\140\128",
	"\226\143\179",
	"\240\159\145\145",
	"\226\152\163\239\184\143",
	"\240\159\143\176",
	"\226\155\169\239\184\143",
	"\240\159\140\160",
	"\240\159\142\170",
	"\240\159\166\145",
	"\240\159\166\190",
	"\226\154\150\239\184\143"
}
v_u_1.LateCommons = { 0.5, 0.6 }
v_u_1.ShownP = {}
for v427 = 13, #v_u_1.Zones do
	local v428 = v_u_1.Zones[v427].animals
	local v429 = 0
	for _, v430 in v428 do
		v429 = v429 + v_u_1.Animals[v430].weight
	end
	local v431 = #v428 >= 7 and 2 or 3
	for v432 = 1, v431 do
		v_u_1.ShownP[v428[v432]] = v_u_1.Animals[v428[v432]].weight / v429
	end
	local v433 = v_u_1.AreaBoost[v427] * 1.5
	local v434 = v429
	for v435 = v431, 2, -1 do
		v_u_1.Animals[v428[v435]].weight = v_u_1.LateCommons[v431 - v435 + 1] / v433 * v429
		v434 = v434 - v_u_1.Animals[v428[v435]].weight
	end
	for v436 = v431 + 1, #v428 do
		v434 = v434 - v_u_1.Animals[v428[v436]].weight
	end
	v_u_1.Animals[v428[1]].weight = v434
end
function v_u_1.ShownChance(p437, p438)
	return v_u_1.ShownP[p437] or p438
end
v_u_1.OddsShow = {
	[13] = 4,
	[14] = 16,
	[15] = 60,
	[16] = 250,
	[17] = 1000,
	[18] = 4000,
	[19] = 16000,
	[20] = 64000,
	[21] = 256000,
	[22] = 1024000,
	[23] = 4096000,
	[24] = 16384000,
	[25] = 65536000,
	[26] = 262144000,
	[27] = 1048576000,
	[28] = 4194304000
}
function v_u_1.OddsShown(p439)
	if p439 then
		p439 = v_u_1.Animals[p439]
	end
	return p439 and (not p439.exclusive and v_u_1.OddsShow[p439.zone] or 1) or 1
end
function v_u_1.FoodOdds(p440, p441)
	local v442 = v_u_1.Foods
	local v443 = p440.FoodEq or (p440.Food or 1)
	local v444 = p440.Food or 1
	local v445 = v442[math.min(v443, v444)]
	if v445 and v445.area >= p441 then
		return p441 < v445.area and v_u_1.FoodBest or v445.odds
	else
		return v_u_1.FoodOldArea
	end
end
function v_u_1.FoodLuck(p446)
	local v447 = v_u_1.Foods
	local v448 = p446.FoodEq or (p446.Food or 1)
	local v449 = p446.Food or 1
	local v450 = v447[math.min(v448, v449)]
	return v450 and v450.luck or 1
end
function v_u_1.ZoneMult(p451)
	return 5 ^ (p451 - 1)
end
function v_u_1.BestCaught(p452)
	local v453 = 0
	for _, v454 in p452.Animals do
		local v455 = v_u_1.Animals[v454.kind]
		if not v455 or (v455.exclusive or v_u_1.Once[v454.kind]) then
			continue
		end
		local v456 = v_u_1.Income
		v453 = math.max(v453, v456(v454))
	end
	return v453
end
function v_u_1.OwnIncome(p457)
	return v_u_1.Animals[p457.kind].income * v_u_1.Mutations[p457.mut].mult * v_u_1.Sizes[p457.size].mult * v_u_1.ZoneMult(p457.zone)
end
function v_u_1.Income(p458)
	if p458.inc then
		return p458.inc
	else
		return v_u_1.OwnIncome(p458)
	end
end
function v_u_1.CanSell(p459)
	local v460 = not p459.lock
	if v460 then
		v460 = not v_u_1.Animals[p459.kind].unsellable
	end
	return v460
end
function v_u_1.SellPrice(p461)
	return v_u_1.Income(p461) * 45
end
function v_u_1.AnimalName(p462)
	return p462.kind
end
v_u_1.FightLen = {
	["full"] = 6,
	["again"] = 4.5,
	["land"] = 1
}
v_u_1.ManualFights = false
v_u_1.StompAt = 10
function v_u_1.FightKind(p463, _, p464, p465)
	local v466 = v_u_1.Zones[p463 + 1]
	if p465 and (v466 and v466.power * v_u_1.StompAt <= p465) or game:GetService("RunService"):IsStudio() and workspace:GetAttribute("StompTest") == true then
		return "quick", 2
	else
		return "full", p464 and v_u_1.FightLen.full or v_u_1.FightLen.again
	end
end
v_u_1.Boss = {
	[18] = "Star Eater",
	[19] = "Grandfather Clock Titan",
	[20] = "The Last Emperor",
	[21] = "Sludge Overlord",
	[22] = "The Black Knight",
	[23] = "The Oni Daimyo",
	[24] = "The Astral Sovereign",
	[25] = "The Ringmaster",
	[26] = "The Tidecaller",
	[27] = "The Overmind",
	[28] = "The Two-Faced King"
}
v_u_1.Armies = {
	{
		["ranged"] = "Briarbow",
		["normal"] = nil,
		["large"] = "Rotwood King",
		["normal"] = { "Gourdreaper", "Stumpbrute", "Thornblade" }
	},
	{
		["ranged"] = "Fusewick",
		["normal"] = nil,
		["large"] = "Wagonbreaker",
		["normal"] = { "Dustblade", "Ironfist", "Wheelguard" }
	},
	{
		["ranged"] = "Sandcaster",
		["normal"] = nil,
		["large"] = "Tomb Colossus",
		["normal"] = { "Tombwrap", "Scarab Knight", "Sandfang" }
	},
	{
		["ranged"] = "Boomcap",
		["normal"] = nil,
		["large"] = "Bog Titan",
		["normal"] = { "Fangbloom", "Vinelash", "Mosscrusher" }
	},
	{
		["ranged"] = "Icicle Archer",
		["normal"] = nil,
		["large"] = "Glacier Warlord",
		["normal"] = { "Frostguard", "Icebreaker", "Snowmaul" }
	},
	{
		["ranged"] = "Cinderling",
		["normal"] = nil,
		["large"] = "Dreadforge",
		["normal"] = { "Magma Brute", "Ashblade", "Chainsmelter" }
	},
	{
		["ranged"] = "Prism Caster",
		["normal"] = nil,
		["large"] = "Shard Colossus",
		["normal"] = { "Shardblade", "Geode Guard", "Crystal Stalker" }
	},
	{
		["ranged"] = "Void Caster",
		["normal"] = nil,
		["large"] = "Abyss Warden",
		["normal"] = { "Nightblade", "Husk Knight", "Shadow Twin" }
	},
	{
		["ranged"] = "Bone Slinger",
		["normal"] = nil,
		["large"] = "Rex Warlord",
		["normal"] = { "Tuskraider", "Skullbasher", "Clawhunter" }
	},
	{
		["ranged"] = "Pop Cannoneer",
		["normal"] = nil,
		["large"] = "Toybox Tyrant",
		["normal"] = { "Wicked Nutcracker", "Stitchmaul", "Block Bruiser" }
	},
	{
		["ranged"] = "Railgunner",
		["normal"] = nil,
		["large"] = "Scrap Overlord",
		["normal"] = { "Sawbot", "Shockfist", "Drillhead" }
	},
	{
		["ranged"] = "Gumball Gunner",
		["normal"] = nil,
		["large"] = "Caramel Crusher",
		["normal"] = { "Gingerbrute", "Licorice Lasher", "Jawbreaker" }
	},
	{
		["ranged"] = "Cannon Corsair",
		["normal"] = nil,
		["large"] = "Captain Dreadtide",
		["normal"] = { "Barnacle Brute", "Anchor Reaver", "Hookblade" }
	},
	{
		["ranged"] = "Storm Archer",
		["normal"] = nil,
		["large"] = "Tempest King",
		["normal"] = { "Thunder Knight", "Cloud Cutthroat", "Galeblade" }
	},
	{
		["ranged"] = "Soulcaster",
		["normal"] = nil,
		["large"] = "Lich Colossus",
		["normal"] = { "Grimskull", "Grave Ghoul", "Chain Phantom" }
	},
	{
		["ranged"] = "Rayblaster",
		["normal"] = nil,
		["large"] = "Planet Crusher",
		["normal"] = { "Meteor Brute", "Starblade", "Tentacle Trooper" }
	},
	{
		["ranged"] = "Sunlance",
		["normal"] = nil,
		["large"] = "Fallen Titan",
		["normal"] = { "Goldguard", "Shatterwing", "Dawnblade" }
	},
	{
		["ranged"] = "Glitch Caster",
		["normal"] = nil,
		["normal"] = { "Rift Stalker", "Mirror Knight", "Warpmaw" }
	},
	{
		["ranged"] = "Hourglass Mage",
		["normal"] = nil,
		["large"] = "Clocktower Golem",
		["normal"] = { "Cogsoldier", "Springblade", "Gearbrute" }
	},
	{
		["ranged"] = "Astral Archmage",
		["normal"] = nil,
		["large"] = "Starforged Juggernaut",
		["normal"] = { "Star Guard", "Imperial Knight", "Crownbreaker" }
	},
	{
		["ranged"] = "Toxic Spitter",
		["normal"] = nil,
		["large"] = "Pipe Golem",
		["normal"] = { "Sewer Grunt", "Hazmat Mutant", "Sludge Brute" }
	},
	{
		["ranged"] = "Crossbowman",
		["normal"] = nil,
		["large"] = "Siege Ogre",
		["normal"] = { "Pikeman", "Shieldbearer", "Flail Knight" }
	},
	{
		["ranged"] = "Yumi Archer",
		["normal"] = nil,
		["large"] = "Lantern Golem",
		["normal"] = { "Ashigaru Spearman", "Shadow Ninja", "Tetsubo Brute" }
	},
	{
		["ranged"] = "Wisp Caster",
		["normal"] = nil,
		["large"] = "Crystal Colossus",
		["normal"] = { "Phantom Blade", "Mirror Sentinel", "Void Stalker" }
	},
	{
		["ranged"] = "Knife Thrower",
		["normal"] = nil,
		["large"] = "Cannonball Colossus",
		["normal"] = {
			"Creepy Clown",
			"Strongman",
			"Skullhoof",
			"Stilt Stalker"
		}
	},
	{
		["ranged"] = "Reef Harpooner",
		["normal"] = nil,
		["large"] = "Wreckback",
		["normal"] = { "Buoy Brute", "Razorfin", "Shellguard" }
	},
	{
		["ranged"] = "Rocket Trooper",
		["normal"] = nil,
		["large"] = "Siege Walker",
		["normal"] = { "Shock Lancer", "Breach Hammer", "Blade Unit" }
	},
	{
		["ranged"] = "Halo Archer",
		["normal"] = nil,
		["large"] = "Fallen Angel",
		["normal"] = { "Paladin", "Hellbrand", "Warlock" }
	}
}
v_u_1.Beasts = {
	"Bramble Spider",
	"Dust Bull",
	"Dune Cobra",
	"Vine Constrictor",
	"Frost Crab",
	"Cinderhorn",
	"Prism Crawler",
	"Void Serpent",
	"Ramskull",
	"Wind-Up Rhino",
	"Scrap Crawler",
	"Licorice Viper",
	"Reef Crusher",
	"Storm Roc",
	"Crypt Weaver",
	"Meteor Crab",
	"Gilded Roc",
	"Rift Crawler",
	"Clockwork Crab",
	"Imperial Charger",
	"Sewer Serpent",
	"Siege Boar",
	"Jade Serpent",
	"Astral Roc",
	"Carnival Bull",
	"Wreck Crab",
	"Siege Crawler",
	"Judgement Roc"
}
function v_u_1.FightEnemies(p467, p468, p469)
	local v470 = {}
	local v471 = v_u_1.Armies[p467]
	local v472 = p468 >= 7 and 2 or (p468 >= 3 and 1 or 0)
	local v473 = {}
	local v474 = v471.normal
	local v475 = math.random()
	if p468 >= 4 and v475 < 0.3 then
		v474 = { v471.normal[math.random(1, #v471.normal)] }
		v472 = 0
	elseif p468 >= 4 and v475 < 0.5 then
		local v476 = (p468 - 1) / 2
		v472 = math.floor(v476)
	end
	for v477 = 2, p468 do
		if v477 <= v472 + 1 then
			v470[v477] = v471.ranged
		else
			if #v473 == 0 then
				v473 = table.clone(v474)
			end
			v470[v477] = table.remove(v473, math.random(1, #v473))
		end
	end
	for v478 = p468, 3, -1 do
		local v479 = math.random(2, v478)
		local v480 = v470[v479]
		local v481 = v470[v478]
		v470[v478] = v480
		v470[v479] = v481
	end
	local v482
	if p468 >= 3 then
		v482 = v_u_1.Beasts[p467] or nil
	else
		v482 = nil
	end
	if v_u_1.Boss[p467] and (p469 or not v471.large and (not v482 or math.random() < 0.5)) then
		v470[1] = v_u_1.Boss[p467]
	elseif v482 and (not v471.large or math.random() < 0.5) then
		v470[1] = v482
	else
		v470[1] = v471.large
	end
	local v483 = game:GetService("RunService"):IsStudio()
	if v483 then
		v483 = workspace:GetAttribute("FightLarge")
	end
	if not v483 then
		if p468 >= 6 and (v471.large and (v482 and (not p469 and math.random() < 0.25))) then
			if v470[1] == v482 then
				v482 = v471.large or v482
			end
			v470[2] = v482
		end
		return v470
	end
	v470[1] = v483 == "first" and (v471.large or v_u_1.Boss[p467]) or v_u_1.Beasts[p467]
	if v483 == "both" and p468 >= 2 then
		v470[2] = v471.large or v_u_1.Boss[p467]
	end
	return v470
end
v_u_1.GoldNeon = Color3.fromRGB(255, 236, 60)
function v_u_1.PetModel(p484, p485, p486)
	local v487 = p486 and p484.Mutations:FindFirstChild(p486)
	if v487 then
		v487 = p484.Tinted:FindFirstChild(p485)
	end
	local v488 = v487 or p484.Animals:FindFirstChild(p485)
	if v488 then
		v488 = v488:Clone()
	end
	if v487 then
		for _, v489 in v488:GetChildren() do
			if (p486 ~= "Gold" or not v489:GetAttribute("NotGold")) and (p486 == "Gold" or not v489:GetAttribute("OnlyGold")) then
				continue
			end
			v489:Destroy()
		end
	end
	return v488
end
function v_u_1.RainbowTag(p490)
	game:GetService("CollectionService"):AddTag(p490, "Rainbow")
end
v_u_1.Plating = {
	["Gold"] = { Color3.fromRGB(255, 208, 48), 0.1 },
	["Diamond"] = { Color3.fromRGB(160, 236, 255), 0.14 },
	["Rainbow"] = { nil, 0.06 }
}
function v_u_1.TintBaked(p491, p492, p493)
	if p491.Transparency >= 1 then
		return
	else
		local v494 = p491.Parent and p491.Parent:GetAttribute("Robot")
		if v494 then
			v494 = v_u_1.Plating[p492]
		end
		if v494 then
			if not p491.Name:find("Glow") then
				local v495 = v494[1] or p493
				local v496 = v494[2]
				p491.Color = v495
				p491.Reflectance = v496
				if p491.Name:find("Smooth") then
					p491.Material = Enum.Material.Foil
				end
				if p492 == "Rainbow" then
					v_u_1.RainbowTag(p491)
				end
			end
			return
		elseif p492 == "Gold" and p491:GetAttribute("Accent") then
			local v497 = Enum.Material.Neon
			local v498 = v_u_1.GoldNeon
			p491.Material = v497
			p491.MaterialVariant = ""
			p491.Color = v498
		elseif not (p491.Name:find("Smooth") or p491.Name:find("Glow")) then
			p491.Color = p493
			p491.Reflectance = 0.2
			if p492 == "Rainbow" then
				v_u_1.RainbowTag(p491)
			end
		end
	end
end
local v_u_499 = {
	0.125,
	0.18,
	0.25,
	0.35,
	0.5,
	0.71,
	1,
	1.41,
	2,
	2.83,
	4,
	5.66
}
function v_u_1.ScaleStuds(p500, p501)
	local v502 = (1 / 0)
	local v503 = 1
	for _, v504 in v_u_499 do
		local v505 = v504 / p501
		local v506 = math.log(v505)
		local v507 = math.abs(v506)
		if v507 >= v502 then
			continue
		end
		v503 = v504
		v502 = v507
	end
	local v508 = v503 == 1 and "Stud" or "Stud_" .. v503
	for _, v509 in p500:GetDescendants() do
		if not v509:IsA("BasePart") or v509.MaterialVariant ~= "Stud" and v509.MaterialVariant:sub(1, 5) ~= "Stud_" then
			continue
		end
		v509.MaterialVariant = v508
	end
end
local v_u_510 = setmetatable({}, {
	["__mode"] = "k"
})
function v_u_1.PenBox(p511)
	local v512 = p511:FindFirstChild("Pen")
	if v512 then
		v512 = p511.Pen:FindFirstChild("Grown")
	end
	if not v512 then
		return nil
	end
	local v513 = v_u_510[p511]
	if v513 and (v513.g == v512 and v513.n == #v512:GetChildren()) then
		return v513.c, v513.h
	end
	local v514 = Vector3.new(1000000000, 1000000000, 1000000000)
	local v515 = Vector3.new(-1000000000, -1000000000, -1000000000)
	for _, v516 in v512:GetChildren() do
		if not v516:IsA("BasePart") then
			continue
		end
		local v517 = v516.CFrame:VectorToWorldSpace(v516.Size)
		local v518 = v517.X
		local v519 = math.abs(v518)
		local v520 = v517.Y
		local v521 = math.abs(v520)
		local v522 = v517.Z
		local v523 = math.abs(v522)
		local v524 = Vector3.new(v519, v521, v523) / 2
		v514 = v514:Min(v516.Position - v524)
		v515 = v515:Max(v516.Position + v524)
	end
	if v515.X < v514.X then
		return nil
	end
	local v525 = (v514 + v515) / 2 * Vector3.new(1, 0, 1)
	local v526 = (v515.X - v514.X) / 2 - 2.5
	local v527 = math.max(0.5, v526)
	local v528 = (v515.Z - v514.Z) / 2 - 2.5
	local v529 = math.max(0.5, v528)
	local v530 = Vector3.new(v527, 0, v529)
	v_u_510[p511] = {
		["g"] = v512,
		["n"] = #v512:GetChildren(),
		["c"] = v525,
		["h"] = v530
	}
	return v525, v530
end
v_u_1.Grows = {}
v_u_1.AnimalScale["VIP Dragon"] = v_u_1.AnimalScale.Dragon
local v531 = v_u_1.AnimalScale
local v532 = v_u_1.RevealFit
local v533 = v_u_1.AnimalScale["Titan Mech"]
local v534 = v_u_1.RevealFit["Titan Mech"]
v531["Warp Mech"] = v533
v532["Warp Mech"] = v534
local v535 = v_u_1.Mech.pet
local v536 = v_u_1.Mech.mult
local v537 = v_u_1.Mech.least
local v538 = v_u_1.Grows[v535]
if v_u_1.Animals[v535] and (v536 and (not v538 or v538.mult < v536)) then
	v_u_1.Grows[v535] = {
		["mult"] = v536,
		["least"] = v537
	}
end
local v539 = v_u_1.AnimalScale
local v540 = v_u_1.MechUp.pet
local v541 = v_u_1.RevealFit
local v542 = v_u_1.MechUp.pet
local v543 = v_u_1.AnimalScale["Titan Mech"]
local v544 = v_u_1.RevealFit["Titan Mech"]
v539[v540] = v543
v541[v542] = v544
local v545 = v_u_1.MechUp.pet
local v546 = v_u_1.MechUp.mult
local v547 = v_u_1.MechUp.least
local v548 = v_u_1.Grows[v545]
if v_u_1.Animals[v545] and (v546 and (not v548 or v548.mult < v546)) then
	v_u_1.Grows[v545] = {
		["mult"] = v546,
		["least"] = v547
	}
end
for _, v549 in v_u_1.Xmas.pets do
	local v550 = v549.pet
	local v551 = v549.mult
	local v552 = 10000 * v549.mult
	local v553 = v_u_1.Grows[v550]
	if not v_u_1.Animals[v550] or (not v551 or v553 and v553.mult >= v551) then
		continue
	end
	v_u_1.Grows[v550] = {
		["mult"] = v551,
		["least"] = v552
	}
end
for v554, v555 in v_u_1.Sleigh.pets do
	local v556 = v555.mult
	local v557 = 10000 * v555.mult
	local v558 = v_u_1.Grows[v554]
	if not v_u_1.Animals[v554] or (not v556 or v558 and v558.mult >= v556) then
		continue
	end
	v_u_1.Grows[v554] = {
		["mult"] = v556,
		["least"] = v557
	}
end
local v559 = v_u_1.Raffle.pet
local v560 = v_u_1.Raffle.mult
local v561 = 10000 * v_u_1.Raffle.mult
local v562 = v_u_1.Grows[v559]
if v_u_1.Animals[v559] and (v560 and (not v562 or v562.mult < v560)) then
	v_u_1.Grows[v559] = {
		["mult"] = v560,
		["least"] = v561
	}
end
local v563 = v_u_1.AnimalScale
local v564 = v_u_1.Raffle.pet
local v565 = v_u_1.RevealFit
local v566 = v_u_1.Raffle.pet
local v567 = v_u_1.AnimalScale["Titan Mech"]
local v568 = v_u_1.RevealFit["Titan Mech"]
v563[v564] = v567
v565[v566] = v568
local v569 = v_u_1.AnimalScale
local v570 = v_u_1.AnimalScale
local v571 = v_u_1.AnimalScale.Deer
local v572 = v_u_1.AnimalScale["Empyrean Leviathan"]
v569.Ornament = v571
v570["Festive Leviathan"] = v572
v_u_1.AnimalScale["Rubberband Ball"] = v_u_1.AnimalScale.Deer
v_u_1.RevealFit["Festive Leviathan"] = v_u_1.RevealFit["Empyrean Leviathan"]
local v573 = v_u_1.AnimalScale
local v574 = v_u_1.AnimalScale
local v575 = v_u_1.AnimalScale.Dragon
local v576 = v_u_1.AnimalScale.Dragon
v573["Frost Dragon"] = v575
v574["Jolly Dragon"] = v576
local v577 = v_u_1.AnimalScale
local v578 = v_u_1.AnimalScale
local v579 = v_u_1.AnimalScale["Titan Mech"] * 1.14
local v580 = v_u_1.AnimalScale["Titan Mech"] * 1.22
v577.Snowman = v579
v578["Grand Calculus"] = v580
local v581 = v_u_1.AnimalScale
local v582 = v_u_1.AnimalScale
local v583 = v_u_1.AnimalScale
local v584 = v_u_1.AnimalScale.Yeti
local v585 = v_u_1.AnimalScale.Yeti
local v586 = v_u_1.AnimalScale.Deer
v581["Gingerbread Man"] = v584
v582.Nutcracker = v585
v583.Rudolph = v586
for v587 in v_u_1.Once do
	local v588 = v_u_1.OnceMult
	local v589 = v_u_1.Grows[v587]
	if not v_u_1.Animals[v587] or (not v588 or v589 and v589.mult >= v588) then
		continue
	end
	v_u_1.Grows[v587] = {
		["mult"] = nil,
		["least"] = 1,
		["mult"] = v588
	}
end
for _, v590 in {
	v_u_1.Packs,
	v_u_1.Limited,
	v_u_1.Retired,
	{ v_u_1.VIP }
} do
	for _, v591 in v590 do
		if v591.income then
			continue
		end
		local v592 = v591.pet
		local v593 = v591.mult
		local v594 = v591.mult
		if v594 then
			v594 = 10000 * v591.mult
		end
		local v595 = v_u_1.Grows[v592]
		if not v_u_1.Animals[v592] or (not v593 or v595 and v595.mult >= v593) then
			continue
		end
		v_u_1.Grows[v592] = {
			["mult"] = v593,
			["least"] = v594
		}
	end
end
for _, v596 in v_u_1.Daily do
	if v596.kind ~= "Pet" then
		continue
	end
	local v597 = v596.pet
	local v598 = v596.mult
	local v599 = v_u_1.Grows[v597]
	if not v_u_1.Animals[v597] or (not v598 or v599 and v599.mult >= v598) then
		continue
	end
	v_u_1.Grows[v597] = {
		["mult"] = nil,
		["least"] = 150,
		["mult"] = v598
	}
end
for _, v600 in v_u_1.Wheel do
	local v601 = v600.name
	local v602 = v600.mult
	local v603 = v_u_1.Grows[v601]
	if not v_u_1.Animals[v601] or (not v602 or v603 and v603.mult >= v602) then
		continue
	end
	v_u_1.Grows[v601] = {
		["mult"] = nil,
		["least"] = 150,
		["mult"] = v602
	}
end
return v_u_1
end

local GearTierBuilders = {
["21 Clockwork Knights"] = function()
local v_u_1 = Color3.fromRGB
local v_u_2 = v_u_1(226, 172, 72)
local v_u_3 = v_u_1(170, 114, 44)
local v_u_4 = v_u_1(38, 46, 92)
local v_u_5 = v_u_1(22, 26, 56)
local v_u_6 = v_u_1(0, 236, 214)
local v38 = {
	["gear"] = {
		["name"] = "Clockwork Knights",
		["cost"] = 1.4e18,
		["power"] = 2000000000000,
		["rarity"] = "Champion",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_1(255, 196, 90),
		["outfit"] = v_u_5,
		["models"] = {
			"ClockBlade",
			"ClockArmor",
			"ClockArmorShoulderR",
			"ClockArmorShoulderL",
			"ClockHelm"
		}
	},
	["sfx"] = "SwordSound2",
	["clips"] = 14,
	["train"] = function(_)
		return {
			["rate"] = 1.35,
			["S"] = nil,
			["a"] = nil,
			["b"] = nil,
			["S"] = {
				["rs"] = 0.75,
				["re"] = 0.7,
				["rz"] = 0.15,
				["rw"] = 0.1,
				["ls"] = 0.95,
				["le"] = 0.95,
				["lz"] = -0.45,
				["bob"] = -0.18,
				["wx"] = -0.05
			},
			["a"] = {
				{
					["t"] = 0.3,
					["rs"] = 2.3,
					["ry"] = 0.25,
					["re"] = 0.35,
					["rw"] = 0.1,
					["ls"] = 2.1,
					["le"] = 0.5,
					["lz"] = -0.45,
					["wx"] = 0.28,
					["ox"] = 0.1,
					["bob"] = 0.2,
					["rk"] = -0.15,
					["lk"] = -0.1
				},
				{
					["t"] = 0.46,
					["hit"] = true,
					["rs"] = 0.95,
					["ry"] = 0.5,
					["re"] = 0.1,
					["rw"] = -0.7,
					["ls"] = 1,
					["le"] = 0.3,
					["lz"] = -0.45,
					["wx"] = -0.32,
					["ox"] = -0.06,
					["bob"] = -0.32,
					["rk"] = -0.7,
					["lk"] = -0.75,
					["lh"] = 0.7,
					["rh"] = -0.2
				}
			},
			["b"] = {
				{
					["t"] = 0.3,
					["rs"] = 0.55,
					["re"] = 0.55,
					["rz"] = 1.2,
					["ry"] = -0.35,
					["rw"] = 0.1,
					["ls"] = 1.1,
					["le"] = 0.9,
					["lz"] = -0.2,
					["wy"] = -0.7,
					["oy"] = -0.45,
					["bob"] = -0.2,
					["rk"] = -0.45,
					["lk"] = -0.4
				},
				{
					["t"] = 0.46,
					["hit"] = true,
					["rs"] = 0.4,
					["re"] = 0.05,
					["rz"] = 0.05,
					["ry"] = -0.06,
					["rw"] = 0.15,
					["ls"] = 0.6,
					["le"] = 0.9,
					["lz"] = 0.1,
					["wy"] = 0.3,
					["oy"] = 0.2,
					["wx"] = -0.18,
					["ox"] = -0.04,
					["bob"] = -0.28,
					["lh"] = 0.8,
					["lk"] = -0.75,
					["rh"] = -0.55
				}
			}
		}
	end,
	["show"] = function(p7, p8)
		local v9 = math.floor(p7) % 4
		local v10 = p8(p7 % 1 / 0.12)
		local v11 = {
			-0.12,
			-0.04,
			0.04,
			0.12
		}
		local v12 = v11[v9 % 4 + 1]
		local v13 = v11[(v9 - 1) % 4 + 1]
		return {
			["rs"] = 0.6,
			["re"] = 0.95,
			["rf"] = 0.3,
			["ls"] = 0.55,
			["le"] = 1.4,
			["lf"] = -0.1,
			["wy"] = nil,
			["wx"] = 0.05,
			["rh"] = -0.2,
			["lh"] = 0.25,
			["rk"] = -0.1,
			["lk"] = -0.1,
			["bob"] = -0.06,
			["wy"] = 0.15 + (v13 + (v12 - v13) * v10)
		}
	end,
	["fight"] = function(p14)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.45,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSound2",
			["weapon"] = "ClockBlade",
			["likes"] = nil,
			["head"] = p14.V(0, 0, -4.4),
			["trails"] = p14.edge("ClockBlade", 1.4, 6),
			["likes"] = {
				["chop"] = 2,
				["smash"] = 1.8,
				["sweep"] = 1.8
			}
		}
	end,
	["roam"] = function(p_u_15)
		local v16 = {
			["rs"] = 0.3,
			["re"] = 0.05,
			["rz"] = 0.12,
			["rw"] = -0.3,
			["ls"] = 0.05,
			["le"] = 0.2,
			["lz"] = 0.12,
			["hx"] = 0.05
		}
		local v_u_17 = 0.35
		local v18 = {
			{ 0.35, v16 }
		}
		for v19 = 1, 5 do
			local v20 = v_u_17 + 0.12
			v18[#v18 + 1] = { v20, p_u_15.over(v16, {
					["rs"] = v19 * 0.32 + 0.3,
					["hx"] = v19 * 0.04 + 0.05
				}) }
			v_u_17 = v20 + 0.38
			v18[#v18 + 1] = { v_u_17 }
		end
		p_u_15.over(v16, {
			["rs"] = 1.9,
			["hx"] = 0.25
		})
		v18[#v18 + 1] = { v_u_17 + 0.7 }
		v18[#v18 + 1] = { v_u_17 + 1.1, p_u_15.over(v16, {
				["rs"] = 0.35,
				["re"] = 0.6,
				["rw"] = -0.2,
				["wx"] = -0.45,
				["ox"] = -0.1,
				["hx"] = -0.4
			}) }
		v18[#v18 + 1] = { v_u_17 + 1.8 }
		v18[#v18 + 1] = { v_u_17 + 2.2, v16 }
		local v25 = p_u_15.act(v_u_17 + 2.5, v18, function(p21, p22)
			local v23 = p21.hy
			local v24 = p22 * 2
			p21.hy = v23 + (math.floor(v24) % 2 == 0 and 0.06 or -0.06) * p_u_15.during(p22, 0.3, v_u_17 + 0.7, 0.05)
		end)
		v25.name = "Clockwork"
		return v25
	end,
	["carry"] = function(p26)
		return p26.over(p26.RELAX, p26.UPRIGHT)
	end,
	["greet"] = { "present", "r" },
	["catapult"] = function(p27)
		local v28 = p27.tech(v_u_6, {
			["body"] = v_u_2,
			["dark"] = v_u_5,
			["metal"] = v_u_3,
			["trim"] = v_u_1(240, 214, 150),
			["cloth"] = v_u_4,
			["rope"] = v_u_3,
			["pad"] = v_u_6,
			["extras"] = { "strips" }
		})
		function v28.decorate(p29, _)
			local v30 = p29.V
			local v31 = p29.CF
			local v32 = p29.ANG
			local v33 = v31(0, p29.SY + 3.3, -11) * v32(0, 1.5707963267948966, 0)
			p29.part(p29.main, "ClockRim", v30(0.36, 4.4, 4.4), v33, v_u_3, "cyl")
			p29.part(p29.main, "ClockFace", v30(0.4, 3.7, 3.7), v33 * v31(0.06, 0, 0), v_u_1(242, 236, 220), "cyl")
			p29.part(p29.main, "ClockGlow", v30(0.42, 0.5, 0.5), v33 * v31(0.12, 0, 0), v_u_6, "glowcyl")
			for v34 = 0, 11 do
				p29.part(p29.main, "Hour", v30(0.1, v34 % 3 == 0 and 0.55 or 0.3, 0.12), v31(0, p29.SY + 3.3, -11.3) * v32(0, 0, v34 * 3.141592653589793 / 6) * v31(0, 1.5, 0), v_u_5)
			end
			p29.part(p29.main, "HourHand", v30(0.18, 1.1, 0.1), v31(0, p29.SY + 3.3, -11.36) * v32(0, 0, -1.0471975511965976) * v31(0, 0.5, 0), v_u_5)
			p29.part(p29.main, "MinuteHand", v30(0.14, 1.55, 0.1), v31(0, p29.SY + 3.3, -11.39) * v31(0, 0.72, 0), v_u_5)
			for v35 = -1, 1, 2 do
				local v36 = v31(v35 * 5.55, p29.DY + 3.6, 0)
				p29.part(p29.main, "Cog", v30(0.3, 2.6, 2.6), v36, v_u_3, "cyl")
				p29.part(p29.main, "CogHub", v30(0.4, 0.9, 0.9), v36, v_u_6, "glowcyl")
				for v37 = 0, 9 do
					p29.part(p29.main, "CogTooth", v30(0.3, 0.42, 0.5), v36 * v32(v37 * 3.141592653589793 / 5, 0, 0) * v31(0, 1.45, 0), v_u_3)
				end
			end
		end
		return v28
	end
}
return v38
end,
["22 Timelords"] = function()
local v_u_1 = Color3.fromRGB
local v_u_2 = v_u_1(36, 42, 88)
local v_u_3 = v_u_1(18, 20, 44)
local v_u_4 = v_u_1(240, 222, 160)
local v_u_5 = v_u_1(196, 168, 100)
local v_u_6 = v_u_1(0, 236, 214)
local v34 = {
	["gear"] = {
		["name"] = "Timelords",
		["cost"] = 3.9e18,
		["power"] = 12000000000000,
		["rarity"] = "Transcendent",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_6,
		["outfit"] = v_u_3,
		["models"] = {
			"EpochGlaive",
			"EpochArmor",
			"EpochArmorShoulderR",
			"EpochArmorShoulderL",
			"EpochHelm"
		}
	},
	["sfx"] = "SwordSlash",
	["clips"] = 20,
	["train"] = function(p7)
		return {
			["rate"] = 1.3,
			["reach"] = 4.6,
			["S"] = nil,
			["a"] = nil,
			["b"] = nil,
			["S"] = p7.TWOHAND,
			["a"] = {
				{
					["t"] = 0.3,
					["rs"] = -0.55,
					["re"] = 0.95,
					["rz"] = 0.25,
					["ls"] = 0.6,
					["le"] = 1.2,
					["lz"] = -0.7,
					["wy"] = -0.5,
					["oy"] = -0.3,
					["bob"] = -0.15
				},
				{
					["t"] = 0.46,
					["hit"] = true,
					["rs"] = 1.3,
					["re"] = 0,
					["rw"] = -1,
					["ls"] = 1.2,
					["le"] = 0.4,
					["lz"] = -0.5,
					["wy"] = 0.15,
					["oy"] = 0.1,
					["wx"] = -0.3,
					["bob"] = -0.35,
					["lh"] = 0.85,
					["lk"] = -0.85,
					["rh"] = -0.6
				}
			},
			["b"] = { p7.K(0.26, p7.REAP_R), p7.K(0.47, p7.REAP_L, true) }
		}
	end,
	["show"] = function(p8, _)
		local v9 = p8 * 1.3
		return {
			["rs"] = 0.45,
			["re"] = 1.05,
			["rf"] = 0.2,
			["ls"] = 1.25,
			["le"] = 0.5,
			["lf"] = 0.35,
			["wy"] = -0.2,
			["wx"] = 0.06,
			["rh"] = -0.15,
			["lh"] = 0.2,
			["rk"] = -0.1,
			["lk"] = -0.1,
			["bob"] = nil,
			["bob"] = math.sin(v9) * 0.05 + 0.06
		}
	end,
	["showYaw"] = 0.35,
	["fight"] = function(p10)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.45,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSlash",
			["weapon"] = "EpochGlaive",
			["likes"] = nil,
			["head"] = p10.V(0, -0.06, -6.1),
			["trails"] = p10.edge("EpochGlaive", 4.9, 7.3),
			["likes"] = {
				["bash"] = 3,
				["sweep"] = 2.2,
				["spin"] = 2,
				["leap"] = 1.5
			}
		}
	end,
	["roam"] = function(p_u_11)
		local v12 = p_u_11.over(p_u_11.SPLIT, {
			["rs"] = 0.6,
			["re"] = 0.6,
			["rz"] = 0.55,
			["ry"] = -0.4,
			["rw"] = -0.1,
			["ls"] = 0.3,
			["le"] = 0.6,
			["lz"] = 0.35,
			["wy"] = -0.7,
			["oy"] = -0.3,
			["hx"] = -0.05
		})
		local v13 = p_u_11.over(p_u_11.LUNGE, {
			["rs"] = 0.9,
			["re"] = 0.3,
			["rz"] = 0.2,
			["ry"] = 0.7,
			["rw"] = -0.2,
			["ls"] = 0.8,
			["le"] = 0.4,
			["lz"] = 0.4,
			["wy"] = 0.7,
			["oy"] = 0.35,
			["wx"] = -0.2,
			["hx"] = 0.1
		})
		local v19 = p_u_11.act(5, {
			{ 0.7, v12 },
			{ 1 },
			{ 1.9, v13 },
			{ 3 },
			{ 3.25, v12 },
			{ 3.35 },
			{ 3.9, p_u_11.over(p_u_11.UPRIGHT, {
					["ls"] = 0.9,
					["le"] = 0.6,
					["lz"] = 0.25,
					["hx"] = 0.1
				}) },
			{ 4.5 }
		}, function(p14, p15)
			local v16 = p_u_11.during(p15, 1.9, 3, 0.05)
			local v17 = p14.wz
			local v18 = p15 * 40
			p14.wz = v17 + math.sin(v18) * 0.01 * v16
		end)
		v19.name = "Rewind"
		return v19
	end,
	["carry"] = function(p20)
		return p20.over(p20.RELAX, p20.UPRIGHT)
	end,
	["greet"] = { "bless", "l" },
	["catapult"] = function(p21)
		local v22 = {
			["body"] = v_u_2,
			["dark"] = v_u_3,
			["metal"] = v_u_5,
			["trim"] = v_u_4,
			["cloth"] = v_u_2,
			["rope"] = v_u_5,
			["pad"] = v_u_6,
			["extras"] = { "strips" }
		}
		local v23 = p21.tech(v_u_6, v22)
		function v23.decorate(p24, _)
			local v25 = p24.V
			local v26 = p24.CF
			local v27 = p24.ANG
			local v28 = v26(0, p24.SY + 3.3, -11) * v27(0, 1.5707963267948966, 0)
			p24.part(p24.main, "Halo", v25(0.3, 5.2, 5.2), v28 * v26(0.1, 0, 0), v_u_6, "glowcyl")
			p24.part(p24.main, "ClockRim", v25(0.36, 4.5, 4.5), v28, v_u_4, "cyl")
			p24.part(p24.main, "ClockFace", v25(0.4, 3.8, 3.8), v28 * v26(0.06, 0, 0), v_u_3, "cyl")
			for v29 = 0, 11 do
				p24.part(p24.main, "Hour", v25(0.1, v29 % 3 == 0 and 0.55 or 0.3, 0.12), v26(0, p24.SY + 3.3, -11.3) * v27(0, 0, v29 * 3.141592653589793 / 6) * v26(0, 1.55, 0), v_u_4)
			end
			for v30 = 0, 11 do
				p24.part(p24.main, "HaloTooth", v25(0.3, 0.5, 0.6), v28 * v27(v30 * 3.141592653589793 / 6 + 0.2617993877991494, 0, 0) * v26(0.1, 2.75, 0), v_u_5)
			end
			p24.part(p24.main, "HourHand", v25(0.18, 1.1, 0.1), v26(0, p24.SY + 3.3, -11.36) * v27(0, 0, 1.3089969389957472) * v26(0, 0.5, 0), v_u_6, "glow")
			p24.part(p24.main, "MinuteHand", v25(0.14, 1.6, 0.1), v26(0, p24.SY + 3.3, -11.39) * v27(0, 0, -0.3490658503988659) * v26(0, 0.75, 0), v_u_6, "glow")
			for v31 = -1, 1, 2 do
				local v32 = v26(v31 * 2.6, p24.SY + 1.08, -8.4)
				p24.part(p24.main, "GlassFoot", v25(0.3, 1.5, 1.5), v32 * v26(0, 0.15, 0) * v27(0, 0, 1.5707963267948966), v_u_4, "cyl")
				p24.part(p24.main, "GlassTop", v25(0.3, 1.5, 1.5), v32 * v26(0, 2.45, 0) * v27(0, 0, 1.5707963267948966), v_u_4, "cyl")
				p24.part(p24.main, "Sand", v25(0.95, 0.95, 0.95), v32 * v26(0, 0.85, 0), v_u_6, "glow").Shape = Enum.PartType.Ball
				p24.part(p24.main, "Glass", v25(0.95, 0.95, 0.95), v32 * v26(0, 1.75, 0), v_u_1(200, 240, 250), "ball").Transparency = 0.45
				for v33 = 0, 2 do
					p24.part(p24.main, "GlassPost", v25(0.14, 2.2, 0.14), v32 * v27(0, v33 * 2 * 3.141592653589793 / 3, 0) * v26(0, 1.3, 0.62), v_u_5)
				end
			end
		end
		return v23
	end
}
return v34
end,
["23 Canals"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(58, 62, 70)
local v_u_3 = v1(32, 35, 41)
local v_u_4 = v1(176, 184, 196)
local v_u_5 = v1(158, 80, 38)
local v_u_6 = v1(196, 122, 66)
local v_u_7 = v1(255, 198, 32)
local v_u_8 = v1(120, 255, 70)
local v50 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Canals",
		["cost"] = 1.2e19,
		["power"] = 75000000000000,
		["rarity"] = "Ultimate",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_8,
		["outfit"] = v_u_3,
		["models"] = {
			"CanalHalberd",
			"CanalArmor",
			"CanalArmorShoulderR",
			"CanalArmorShoulderL",
			"CanalArmR",
			"CanalArmL",
			"CanalLegR",
			"CanalLegL",
			"CanalShinR",
			"CanalShinL",
			"CanalHelm"
		}
	},
	["sfx"] = "AxeChop",
	["clips"] = 20,
	["train"] = function(_)
		return {
			["rate"] = 1.15,
			["reach"] = 4.9,
			["S"] = nil,
			["a"] = nil,
			["b"] = nil,
			["S"] = {
				["rs"] = 0.6,
				["re"] = 0.75,
				["rw"] = -0.4,
				["rz"] = 0.15,
				["ls"] = 0.95,
				["le"] = 0.8,
				["lz"] = -0.45,
				["wy"] = -0.15,
				["oy"] = -0.1,
				["bob"] = -0.2,
				["rh"] = -0.45,
				["lh"] = 0.55,
				["rk"] = -0.4,
				["lk"] = -0.4
			},
			["a"] = {
				{
					["t"] = 0.12,
					["rs"] = 0.7,
					["re"] = 0.85,
					["rw"] = -0.3,
					["wx"] = -0.12,
					["bob"] = -0.34,
					["rk"] = -0.65,
					["lk"] = -0.65
				},
				{
					["t"] = 0.34,
					["rs"] = 2.15,
					["re"] = 0.75,
					["rw"] = 0.25,
					["rz"] = 0.35,
					["ls"] = 2,
					["le"] = 0.85,
					["lz"] = -0.15,
					["wy"] = -0.35,
					["oy"] = -0.2,
					["wx"] = 0.3,
					["ox"] = 0.08,
					["bob"] = 0.25,
					["rk"] = -0.1,
					["lk"] = -0.1,
					["lh"] = 0.35
				},
				{
					["t"] = 0.49,
					["hit"] = true,
					["rs"] = 1.15,
					["re"] = 0.05,
					["rw"] = -0.7,
					["ls"] = 1.1,
					["le"] = 0.3,
					["lz"] = -0.5,
					["wy"] = 0.45,
					["oy"] = 0.3,
					["wx"] = -0.45,
					["ox"] = -0.08,
					["bob"] = -0.42,
					["lh"] = 0.85,
					["lk"] = -0.9,
					["rk"] = -0.7,
					["rh"] = -0.25
				},
				{
					["t"] = 0.74,
					["rs"] = 0.95,
					["re"] = 0.15,
					["rw"] = -0.7,
					["ls"] = 0.95,
					["le"] = 0.4,
					["lz"] = -0.5,
					["wy"] = 0.3,
					["oy"] = 0.2,
					["wx"] = -0.32,
					["bob"] = -0.36,
					["lh"] = 0.75,
					["lk"] = -0.8,
					["rk"] = -0.6
				}
			},
			["b"] = {
				{
					["t"] = 0.3,
					["rs"] = 0.3,
					["rz"] = 1.35,
					["ry"] = -0.95,
					["re"] = 0.4,
					["rw"] = 0,
					["ls"] = 0.95,
					["le"] = 1.1,
					["lz"] = -0.9,
					["wy"] = -1.05,
					["oy"] = -0.7,
					["bob"] = -0.3,
					["wx"] = -0.05,
					["rk"] = -0.55,
					["lk"] = -0.5
				},
				{
					["t"] = 0.47,
					["hit"] = true,
					["rs"] = 0.2,
					["rz"] = 1.3,
					["ry"] = 1.15,
					["re"] = 0.1,
					["rw"] = 0,
					["ls"] = 0.7,
					["le"] = 0.55,
					["lz"] = -0.1,
					["wy"] = 0.95,
					["oy"] = 0.7,
					["bob"] = -0.35,
					["wx"] = -0.2,
					["lh"] = 0.8,
					["lk"] = -0.8,
					["rh"] = -0.55
				},
				{
					["t"] = 0.7,
					["rs"] = 0.25,
					["rz"] = 1.25,
					["ry"] = 1.35,
					["re"] = 0.15,
					["ls"] = 0.65,
					["le"] = 0.6,
					["lz"] = -0.05,
					["wy"] = 1.15,
					["oy"] = 0.85,
					["bob"] = -0.28,
					["wx"] = -0.15,
					["lh"] = 0.7,
					["lk"] = -0.7,
					["rh"] = -0.5
				}
			}
		}
	end,
	["show"] = function(p9, _)
		local v10 = p9 * 0.27 % 1
		local v11
		if v10 < 0.09 then
			local v12 = v10 / 0.09 * 3.141592653589793
			v11 = math.sin(v12) or 0
		else
			v11 = 0
		end
		local v13 = p9 * 1.6
		local v14 = math.sin(v13)
		local v15 = {
			["rs"] = 0.5,
			["re"] = 1.25,
			["rf"] = 0.34,
			["ls"] = -0.3,
			["le"] = 2,
			["lf"] = 0.85,
			["wx"] = nil,
			["wy"] = 0.15,
			["rh"] = -0.2,
			["lh"] = 0.25,
			["rk"] = -0.08,
			["lk"] = -0.12,
			["oz"] = nil,
			["bob"] = nil,
			["wx"] = v14 * 0.02 + -0.1 - v11 * 0.06
		}
		local v16 = p9 * 38
		v15.oz = math.sin(v16) * 0.02 * v11
		v15.bob = v14 * 0.025 + v11 * 0.04
		return v15
	end,
	["showYaw"] = 0.35,
	["fight"] = function(p17)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.7,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "AxeChop",
			["weapon"] = "CanalHalberd",
			["likes"] = nil,
			["head"] = p17.V(0, -0.7, -6),
			["trails"] = {},
			["likes"] = {
				["chop"] = 3,
				["leap"] = 2,
				["spin"] = 1.6,
				["bash"] = 1.5,
				["sweep"] = 1.5
			}
		}
	end,
	["roam"] = function(p_u_18)
		local v19 = p_u_18.over(p_u_18.UPRIGHT, {})
		local v20 = p_u_18.over(v19, {
			["ls"] = 1.15,
			["le"] = 1.3,
			["lz"] = -0.15,
			["ly"] = 0.35,
			["hx"] = -0.3,
			["hy"] = 0.15,
			["wx"] = -0.08
		})
		local v21 = p_u_18.over(v19, {
			["ls"] = 0.6,
			["le"] = 0.6,
			["lz"] = 0.6,
			["ly"] = 0,
			["wx"] = 0.3,
			["hx"] = 0.35,
			["hy"] = 0,
			["bob"] = 0.05
		})
		local v22 = p_u_18.over(p_u_18.CROUCH, {
			["rs"] = 0.85,
			["re"] = 0.05,
			["rw"] = -0.6,
			["rz"] = 0.15,
			["ry"] = 0,
			["ls"] = 0.95,
			["le"] = 0.3,
			["lz"] = -0.5,
			["ly"] = 0,
			["wx"] = -0.45,
			["hx"] = -0.15
		})
		local v36 = p_u_18.act(5.4, {
			{ 0.45, v20 },
			{ 1.95 },
			{ 2.08, v21 },
			{ 2.35 },
			{ 2.6, p_u_18.over(v19, {
					["hx"] = -0.1
				}) },
			{ 3.05 },
			{
				3.45,
				{
					["rs"] = 2.2,
					["re"] = 0.65,
					["rw"] = 0.25,
					["rz"] = 0.35,
					["ry"] = 0,
					["ls"] = 2.05,
					["le"] = 0.75,
					["lz"] = -0.15,
					["ly"] = 0,
					["wx"] = 0.28,
					["hx"] = 0.25,
					["bob"] = 0.12,
					["ra"] = -0.4,
					["la"] = -0.4
				}
			},
			{ 3.6 },
			{ 3.78, v22 },
			{ 4.2 },
			{ 4.65, p_u_18.over(v19, {
					["hx"] = -0.3,
					["wx"] = -0.05
				}) },
			{ 4.85, p_u_18.over(v19, {
					["hx"] = 0.08
				}) },
			{ 5.1 }
		}, function(p23, p24)
			local v25 = p_u_18.during(p24, 0.45, 1.95, 0.12)
			local v26 = p23.ls
			local v27 = (p24 - 0.45) * 7
			p23.ls = v26 + math.sin(v27) * 0.28 * v25
			local v28 = p23.lz
			local v29 = (p24 - 0.45) * 7
			p23.lz = v28 + math.cos(v29) * 0.22 * v25
			local v30 = p23.wz
			local v31 = p24 * 45
			p23.wz = v30 + math.sin(v31) * 0.012 * v25
			local v32 = p_u_18.kick(p24 - 2.05)
			p23.wx = p23.wx + v32 * 0.2
			p23.bob = p23.bob - v32 * 0.08
			local v33 = p23.hy
			local v34 = (p24 - 2.6) * 22
			p23.hy = v33 + math.sin(v34) * 0.3 * p_u_18.during(p24, 2.55, 3, 0.08)
			local v35 = p_u_18.kick(p24 - 3.78)
			p23.bob = p23.bob - v35 * 0.12
			p23.wx = p23.wx - v35 * 0.08
		end)
		v36.name = "Pressure Purge"
		return v36
	end,
	["carry"] = function(p37)
		return p37.over(p37.RELAX, p37.SHOULDER)
	end,
	["greet"] = { "wiper", "l" },
	["catapult"] = function(p38)
		local v39 = {
			["body"] = v_u_2,
			["dark"] = v_u_3,
			["metal"] = v_u_4,
			["trim"] = v_u_7,
			["cloth"] = v_u_5,
			["rope"] = v_u_6,
			["pad"] = v_u_8,
			["extras"] = { "strips" }
		}
		local v40 = p38.tech(v_u_8, v39)
		function v40.decorate(p41, _)
			local v42 = p41.V
			local v43 = p41.CF
			local v44 = p41.ANG
			local v45 = v43(0, p41.SY + 3.3, -11) * v44(0, 1.5707963267948966, 0)
			p41.part(p41.main, "WheelGlow", v42(0.3, 4.6, 4.6), v45 * v43(0.1, 0, 0), v_u_8, "glowcyl")
			p41.part(p41.main, "WheelBack", v42(0.36, 4, 4), v45, v_u_3, "cyl")
			p41.part(p41.main, "WheelHub", v42(0.6, 1.1, 1.1), v45 * v43(0.3, 0, 0), v_u_7, "cyl")
			for v46 = 0, 5 do
				p41.part(p41.main, "Spoke", v42(0.18, 3.6, 0.3), v43(0, p41.SY + 3.3, -11.25) * v44(0, 0, v46 * 3.141592653589793 / 6), v_u_5)
			end
			for v47 = 0, 11 do
				p41.part(p41.main, "Knuckle", v42(0.45, 0.55, 0.55), v45 * v44(v47 * 3.141592653589793 / 6, 0, 0) * v43(0.15, 1.95, 0), v_u_6)
			end
			for v48 = -1, 1, 2 do
				local v49 = v43(v48 * 2.6, p41.SY + 1.08, -8.4)
				p41.part(p41.main, "Barrel", v42(2.1, 1.4, 1.4), v49 * v43(0, 1.05, 0) * v44(0, 0, 1.5707963267948966), v_u_2, "cyl")
				p41.part(p41.main, "BarrelBand", v42(0.22, 1.5, 1.5), v49 * v43(0, 0.45, 0) * v44(0, 0, 1.5707963267948966), v_u_7, "cyl")
				p41.part(p41.main, "BarrelBand", v42(0.22, 1.5, 1.5), v49 * v43(0, 1.65, 0) * v44(0, 0, 1.5707963267948966), v_u_7, "cyl")
				p41.part(p41.main, "Ooze", v42(0.25, 1.15, 1.15), v49 * v43(0, 2.14, 0) * v44(0, 0, 1.5707963267948966), v_u_8, "glowcyl")
			end
		end
		return v40
	end
}
return v50
end,
["24 Sabre"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(240, 242, 246)
local v_u_3 = v1(46, 48, 58)
local v_u_4 = v1(70, 255, 110)
local v_u_5 = v1(190, 196, 206)
local v9 = {
	["like"] = 21,
	["gear"] = {
		["name"] = "Sabre",
		["cost"] = 1.2e20,
		["power"] = 250000000000000,
		["rarity"] = "Ultimate",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_4,
		["outfit"] = v_u_3,
		["models"] = {
			"SabreBlade",
			"SabreArmor",
			"SabreArmorShoulderR",
			"SabreArmorShoulderL",
			"SabreHelm"
		}
	},
	["sfx"] = "SwordSlash",
	["clips"] = 14,
	["fight"] = function(p6)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.4,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSlash",
			["weapon"] = "SabreBlade",
			["likes"] = nil,
			["head"] = p6.V(0, 0, -4.6),
			["trails"] = p6.edge("SabreBlade", 0.9, 7.1),
			["likes"] = {
				["chop"] = 1.6,
				["sweep"] = 2.4,
				["spin"] = 2,
				["leap"] = 1.4
			}
		}
	end,
	["catapult"] = function(p7)
		local v8 = {
			["body"] = v_u_2,
			["dark"] = v_u_3,
			["metal"] = v_u_5,
			["trim"] = v_u_5,
			["cloth"] = v_u_3,
			["rope"] = v_u_5,
			["pad"] = v_u_4,
			["extras"] = { "strips" }
		}
		return p7.tech(v_u_4, v8)
	end
}
return v9
end,
["25 Glitched Warriors"] = function()
local v_u_1 = Color3.fromRGB
local v_u_2 = v_u_1(22, 20, 32)
local v_u_3 = v_u_1(46, 40, 66)
local v_u_4 = v_u_1(255, 40, 200)
local v_u_5 = v_u_1(40, 240, 255)
local v8 = {
	["like"] = 21,
	["gear"] = {
		["name"] = "Glitched Warriors",
		["cost"] = 2.7e20,
		["power"] = 1000000000000000,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_4,
		["outfit"] = v_u_2,
		["models"] = {
			"GlitchKatana",
			"GlitchArmor",
			"GlitchArmorShoulderR",
			"GlitchArmorShoulderL",
			"GlitchHelm"
		}
	},
	["sfx"] = "SwordSlash",
	["clips"] = 14,
	["fight"] = function(p6)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.45,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSlash",
			["weapon"] = "GlitchKatana",
			["likes"] = nil,
			["head"] = p6.V(0, 0, -4.4),
			["trails"] = p6.edge("GlitchKatana", 0.9, 6.6),
			["likes"] = {
				["chop"] = 2,
				["sweep"] = 2,
				["spin"] = 1.6
			}
		}
	end,
	["catapult"] = function(p7)
		return p7.tech(v_u_4, {
			["body"] = v_u_2,
			["dark"] = v_u_1(10, 10, 16),
			["metal"] = v_u_3,
			["trim"] = v_u_5,
			["cloth"] = v_u_3,
			["rope"] = v_u_4,
			["pad"] = v_u_5,
			["extras"] = { "strips" }
		})
	end
}
return v8
end,
["26 Doombringer"] = function()
local v_u_1 = Color3.fromRGB
local v_u_2 = v_u_1(22, 16, 18)
local v_u_3 = v_u_1(70, 16, 20)
local v_u_4 = v_u_1(255, 64, 20)
local v_u_5 = v_u_1(236, 226, 204)
local v8 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Doombringer",
		["cost"] = 4.3e21,
		["power"] = 8000000000000000,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_4,
		["outfit"] = v_u_2,
		["models"] = {
			"DoomCleaver",
			"DoomArmor",
			"DoomArmorShoulderR",
			"DoomArmorShoulderL",
			"DoomHelm"
		}
	},
	["sfx"] = "SwordSlash",
	["clips"] = 20,
	["fight"] = function(p6)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.6,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSlash",
			["weapon"] = "DoomCleaver",
			["likes"] = nil,
			["head"] = p6.V(0, 0.8, -5.4),
			["trails"] = p6.edge("DoomCleaver", 4, 7),
			["likes"] = {
				["bash"] = 3,
				["sweep"] = 2.2,
				["spin"] = 2,
				["leap"] = 1.6
			}
		}
	end,
	["catapult"] = function(p7)
		return p7.tech(v_u_4, {
			["body"] = v_u_2,
			["dark"] = v_u_1(10, 8, 8),
			["metal"] = v_u_3,
			["trim"] = v_u_5,
			["cloth"] = v_u_3,
			["rope"] = v_u_1(80, 70, 74),
			["pad"] = v_u_4,
			["extras"] = { "strips" }
		})
	end
}
return v8
end,
["27 Excalibur"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(244, 246, 250)
local v_u_3 = v1(236, 186, 84)
local v_u_4 = v1(18, 28, 84)
local v_u_5 = v1(110, 210, 255)
local v9 = {
	["like"] = 21,
	["gear"] = {
		["name"] = "Excalibur",
		["cost"] = 6.7e22,
		["power"] = 5.6e16,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_5,
		["outfit"] = v_u_4,
		["models"] = {
			"ExcaliburSword",
			"ExcaliburArmor",
			"ExcaliburArmorShoulderR",
			"ExcaliburArmorShoulderL",
			"ExcaliburArmR",
			"ExcaliburArmL",
			"ExcaliburLegR",
			"ExcaliburLegL",
			"ExcaliburShinR",
			"ExcaliburShinL",
			"ExcaliburHelm"
		}
	},
	["sfx"] = "SwordSlash",
	["clips"] = 14,
	["fight"] = function(p6)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.7,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSlash",
			["weapon"] = "ExcaliburSword",
			["likes"] = nil,
			["head"] = p6.V(0, 0, -5.6),
			["trails"] = p6.edge("ExcaliburSword", 1.2, 9.4),
			["likes"] = {
				["chop"] = 2.2,
				["sweep"] = 2.2,
				["spin"] = 1.6,
				["leap"] = 2
			}
		}
	end,
	["catapult"] = function(p7)
		local v8 = {
			["body"] = v_u_2,
			["dark"] = v_u_4,
			["metal"] = v_u_3,
			["trim"] = v_u_3,
			["cloth"] = v_u_4,
			["rope"] = v_u_3,
			["pad"] = v_u_5,
			["extras"] = { "strips" }
		}
		return p7.tech(v_u_5, v8)
	end
}
return v9
end,
["28 Astral"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(16, 14, 40)
local v_u_3 = v1(40, 34, 120)
local v_u_4 = v1(214, 220, 245)
local v_u_5 = v1(124, 70, 230)
local v_u_6 = v1(245, 248, 255)
local v10 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Astral",
		["cost"] = 3.2e23,
		["power"] = 4e17,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_6,
		["outfit"] = v_u_2,
		["models"] = {
			"AstralTrident",
			"AstralArmor",
			"AstralArmorShoulderR",
			"AstralArmorShoulderL",
			"AstralArmR",
			"AstralArmL",
			"AstralLegR",
			"AstralLegL",
			"AstralShinR",
			"AstralShinL",
			"AstralHelm"
		}
	},
	["sfx"] = "SwordSlash",
	["clips"] = 20,
	["fight"] = function(p7)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.6,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "SwordSlash",
			["weapon"] = "AstralTrident",
			["likes"] = nil,
			["head"] = p7.V(0, 0, -6.4),
			["trails"] = p7.edge("AstralTrident", 5.2, 7.9),
			["likes"] = {
				["bash"] = 2,
				["sweep"] = 2.4,
				["spin"] = 2.4,
				["leap"] = 1.8
			}
		}
	end,
	["catapult"] = function(p8)
		local v9 = {
			["body"] = v_u_3,
			["dark"] = v_u_2,
			["metal"] = v_u_4,
			["trim"] = v_u_4,
			["cloth"] = v_u_5,
			["rope"] = v_u_4,
			["pad"] = v_u_6,
			["extras"] = { "strips" }
		}
		return p8.tech(v_u_6, v9)
	end
}
return v10
end,
["29 Ringmasters"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(216, 28, 44)
local v_u_3 = v1(146, 14, 32)
local v_u_4 = v1(28, 22, 34)
local v_u_5 = v1(255, 194, 48)
local v_u_6 = v1(255, 96, 16)
local v10 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Ringmasters",
		["cost"] = 1.1e24,
		["power"] = 1e18,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_6,
		["outfit"] = v_u_4,
		["models"] = {
			"HellfireGreataxe",
			"RingArmor",
			"RingHips",
			"RingArmorShoulderR",
			"RingArmorShoulderL",
			"RingArmR",
			"RingArmL",
			"RingLegR",
			"RingLegL",
			"RingShinR",
			"RingShinL",
			"RingHat"
		}
	},
	["sfx"] = "AxeChop",
	["clips"] = 20,
	["fight"] = function(p7)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.6,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "AxeChop",
			["weapon"] = "HellfireGreataxe",
			["likes"] = nil,
			["head"] = p7.V(0, 0, -5.8),
			["trails"] = p7.edge("HellfireGreataxe", 4.4, 7.4),
			["likes"] = {
				["bash"] = 2,
				["sweep"] = 2.4,
				["spin"] = 2.4,
				["leap"] = 2.2
			}
		}
	end,
	["catapult"] = function(p8)
		local v9 = {
			["body"] = nil,
			["dark"] = nil,
			["metal"] = nil,
			["trim"] = nil,
			["cloth"] = nil,
			["rope"] = nil,
			["pad"] = nil,
			["launcher"] = "cannon",
			["extras"] = nil,
			["body"] = v_u_2,
			["dark"] = v_u_4,
			["metal"] = v_u_5,
			["trim"] = v_u_5,
			["cloth"] = v_u_3,
			["rope"] = v_u_5,
			["pad"] = v_u_6,
			["extras"] = { "strips" }
		}
		return p8.tech(v_u_6, v9)
	end
}
return v10
end,
["30 Kaiju Hunters"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(34, 84, 92)
local v_u_3 = v1(26, 34, 42)
local v_u_4 = v1(206, 194, 164)
local v_u_5 = v1(190, 140, 60)
local v_u_6 = v1(130, 220, 225)
local v_u_7 = v1(176, 62, 46)
local v11 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Kaiju Hunters",
		["cost"] = 1e25,
		["power"] = 2.5e18,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_6,
		["outfit"] = v1(22, 28, 36),
		["models"] = {
			"HunterHarpoon",
			"HunterArmor",
			"HunterHips",
			"HunterArmorShoulderR",
			"HunterArmorShoulderL",
			"HunterArmR",
			"HunterArmL",
			"HunterLegR",
			"HunterLegL",
			"HunterShinR",
			"HunterShinL",
			"HunterHelm"
		}
	},
	["sfx"] = "AxeChop",
	["clips"] = 20,
	["fight"] = function(p8)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.6,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "AxeChop",
			["weapon"] = "HunterHarpoon",
			["likes"] = nil,
			["head"] = p8.V(0, 0, -6),
			["trails"] = p8.edge("HunterHarpoon", 3.6, 7),
			["likes"] = {
				["bash"] = 1.8,
				["sweep"] = 2.4,
				["spin"] = 2.4,
				["leap"] = 2.6
			}
		}
	end,
	["catapult"] = function(p9)
		local v10 = {
			["body"] = nil,
			["dark"] = nil,
			["metal"] = nil,
			["trim"] = nil,
			["cloth"] = nil,
			["rope"] = nil,
			["pad"] = nil,
			["launcher"] = "harpoon",
			["body"] = v_u_2,
			["dark"] = v_u_3,
			["metal"] = v_u_5,
			["trim"] = v_u_4,
			["cloth"] = v_u_7,
			["rope"] = v_u_4,
			["pad"] = v_u_6
		}
		return p9.tech(v_u_6, v10)
	end
}
return v11
end,
["31 Mech Pilots"] = function()
local v1 = Color3.fromRGB
local v_u_2 = v1(82, 90, 101)
local v_u_3 = v1(34, 40, 48)
local v_u_4 = v1(196, 197, 192)
local v_u_5 = v1(140, 148, 158)
local v_u_6 = v1(222, 106, 32)
local v_u_7 = v1(255, 170, 90)
local v11 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Mech Pilots",
		["cost"] = 6.8e25,
		["power"] = 6e18,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["models"] = nil,
		["fx"] = v_u_7,
		["outfit"] = v1(30, 34, 41),
		["models"] = {
			"PilotCutter",
			"PilotArmor",
			"PilotHips",
			"PilotArmorShoulderR",
			"PilotArmorShoulderL",
			"PilotArmR",
			"PilotArmL",
			"PilotLegR",
			"PilotLegL",
			"PilotShinR",
			"PilotShinL",
			"PilotHelm"
		}
	},
	["sfx"] = "AxeChop",
	["clips"] = 20,
	["fight"] = function(p8)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.6,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "AxeChop",
			["weapon"] = "PilotCutter",
			["likes"] = nil,
			["head"] = p8.V(0, 0, -6),
			["trails"] = p8.edge("PilotCutter", 3.4, 7),
			["likes"] = {
				["bash"] = 2,
				["sweep"] = 2.6,
				["spin"] = 2.4,
				["leap"] = 2.2
			}
		}
	end,
	["catapult"] = function(p9)
		local v10 = {
			["body"] = nil,
			["dark"] = nil,
			["metal"] = nil,
			["trim"] = nil,
			["cloth"] = nil,
			["rope"] = nil,
			["pad"] = nil,
			["launcher"] = "rail",
			["body"] = v_u_4,
			["dark"] = v_u_3,
			["metal"] = v_u_5,
			["trim"] = v_u_6,
			["cloth"] = v_u_2,
			["rope"] = v_u_5,
			["pad"] = v_u_7
		}
		return p9.tech(v_u_7, v10)
	end
}
return v11
end,
["32 Arbiters"] = function()
local v_u_1 = Color3.fromRGB
local v_u_2 = v_u_1(214, 219, 235)
local v_u_3 = v_u_1(234, 170, 44)
local v_u_4 = v_u_1(36, 30, 44)
local v_u_5 = v_u_1(200, 26, 38)
local v_u_6 = v_u_1(255, 214, 120)
local v9 = {
	["like"] = 22,
	["gear"] = {
		["name"] = "Arbiters",
		["cost"] = 5e27,
		["power"] = 1.5e19,
		["rarity"] = "Secret",
		["mode"] = "swing",
		["fx"] = nil,
		["outfit"] = nil,
		["gloves"] = true,
		["otherSet"] = "Dark",
		["models"] = nil,
		["fx"] = v_u_6,
		["outfit"] = v_u_1(34, 32, 52),
		["models"] = {
			"ArbiterBlades",
			"ArbiterArmor",
			"ArbiterHips",
			"ArbiterArmorShoulderR",
			"ArbiterArmorShoulderL",
			"ArbiterArmR",
			"ArbiterArmL",
			"ArbiterLegR",
			"ArbiterLegL",
			"ArbiterShinR",
			"ArbiterShinL",
			"ArbiterHelm"
		}
	},
	["sfx"] = "AxeChop",
	["clips"] = 20,
	["fight"] = function(p7)
		return {
			["set"] = "armed",
			["head"] = nil,
			["thick"] = 0.6,
			["trails"] = nil,
			["swing"] = "SwordSwing",
			["hit"] = "AxeChop",
			["weapon"] = "ArbiterBlades",
			["likes"] = nil,
			["head"] = p7.V(0, 0, -6),
			["trails"] = p7.edge("ArbiterBlades", 3, 7.2),
			["likes"] = {
				["bash"] = 1.6,
				["sweep"] = 2.4,
				["spin"] = 2.8,
				["leap"] = 2.2
			}
		}
	end,
	["catapult"] = function(p8)
		return p8.tech(v_u_6, {
			["body"] = nil,
			["dark"] = nil,
			["metal"] = nil,
			["trim"] = nil,
			["cloth"] = nil,
			["rope"] = nil,
			["pad"] = nil,
			["launcher"] = "gate",
			["body"] = v_u_2,
			["dark"] = v_u_4,
			["metal"] = v_u_3,
			["trim"] = v_u_5,
			["cloth"] = v_u_1(150, 18, 40),
			["rope"] = v_u_3,
			["pad"] = v_u_6
		})
	end
}
return v9
end,
}


local RarityOrderList = {
	"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Godly", "Champion",
	"Transcendent", "Ultimate", "Eternal", "Immortal", "Secret", "Titan", "Primordial", "Exclusive",
}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local LocalPlayer = Players.LocalPlayer

	local ActionDelay = 1
	local PostMoveDelay = 1
	local FlagPrefix = "LAFA_"
	local PriorityChain = 1
	local PriorityManual = 2
	local LaunchRatingValue = 20

	local Handle = {Tabs = {}, Tab = nil}
	local connections = {}
	local cleanups = {}
	local generation = {}
	local jobQueue = {}
	local unloaded = false

	local function onCleanup(restoreFunction)
		table.insert(cleanups, restoreFunction)
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	Handle.Unload = function()
		if unloaded then
			return
		end
		unloaded = true
		for name in pairs(generation) do
			generation[name] += 1
		end
		table.clear(jobQueue)
		for index = #cleanups, 1, -1 do
			pcall(cleanups[index])
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(cleanups)
		table.clear(connections)
	end

	local sharedEnvironment = _G
	if typeof(getgenv) == "function" then
		local okEnvironment, environmentTable = pcall(getgenv)
		if okEnvironment and type(environmentTable) == "table" then
			sharedEnvironment = environmentTable
		end
	end
	local previousUnload = sharedEnvironment.LaunchArmyAnimalsUnload
	if type(previousUnload) == "function" then
		pcall(previousUnload)
	end
	sharedEnvironment.LaunchArmyAnimalsUnload = Handle.Unload
	onCleanup(function()
		if sharedEnvironment.LaunchArmyAnimalsUnload == Handle.Unload then
			sharedEnvironment.LaunchArmyAnimalsUnload = nil
		end
	end)

	local FarmState = {
		flags = {
			AutoProgress = false, AutoTrain = false, AutoLaunch = false, AutoPlaceBest = false, AutoSpin = false,
			AutoClaim = false, AutoBuyGear = false, AutoBuyFood = false, AutoBuyArmy = false, AutoBuyPen = false,
			AutoBubble = false, ClickDestination = false, ShowMarker = true, UsePathfinding = false,
			AntiAfk = false, WalkSpeedOverride = false, LineGlowLock = false,
		},
		selections = {
			MovementMethod = "Click To Move", Destination = "Training Spot", MinRarity = RarityOrderList[1],
		},
		numbers = {
			LaunchDelay = 4, PlaceBestDelay = 15, BuyDelay = 2, SpinDelay = 3, ClaimDelay = 30, BubbleDelay = 6,
			TweenSpeedMultiplier = 1, ArrivalDistance = 4, MoveTimeout = 15, WalkSpeedValue = 32,
		},
		AnimSkip = {Effects = false, Potato = false, HideOthers = false},
		statusText = "Idle",
		currentAction = "None",
		lastResult = "None",
		skippedCount = 0,
		lastSkipped = "None",
	}

	local GameData = {Inferred = {}}
	local toggleObjects = {}
	local gateNotified = {}

	local function notifyOnce(key, title, content)
		if gateNotified[key] then
			return
		end
		gateNotified[key] = true
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = 4})
		end)
	end

	local function notifyThrottled(key, title, content, interval)
		local now = os.clock()
		if gateNotified[key] and now - gateNotified[key] < interval then
			return
		end
		gateNotified[key] = now
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = 3})
		end)
	end

	local function setLoop(name, isActive, intervalFunction, bodyFunction)
		generation[name] = (generation[name] or 0) + 1
		local token = generation[name]
		task.spawn(function()
			while not unloaded and generation[name] == token do
				local okActive, active = pcall(isActive)
				if okActive and active then
					pcall(bodyFunction)
				end
				local okInterval, interval = pcall(intervalFunction)
				task.wait(math.max(okInterval and tonumber(interval) or 0.5, 0.05))
			end
		end)
	end

	local function resolve(root, ...)
		local current = root
		for _, childName in ipairs({...}) do
			if typeof(current) ~= "Instance" then
				return nil
			end
			current = current:FindFirstChild(childName)
		end
		return current
	end

	local function groupDigits(digits)
		local reversed = string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")
		local result = string.reverse(reversed)
		if string.sub(result, 1, 1) == "," then
			result = string.sub(result, 2)
		end
		return result
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value or value == math.huge or value == -math.huge then
			return tostring(value)
		end
		local sign = value < 0 and "-" or ""
		local absolute = math.abs(value)
		local whole = math.floor(absolute)
		local text = groupDigits(string.format("%.0f", whole))
		local fraction = absolute - whole
		if fraction > 0.004 and whole < 1e9 then
			text = text .. string.sub(string.format("%.2f", fraction), 2)
		end
		return sign .. text
	end

	local function stringify(value)
		local valueType = typeof(value)
		if valueType == "number" then
			return formatNumber(value)
		elseif valueType == "string" or valueType == "boolean" then
			return tostring(value)
		end
		return valueType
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

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false, nil
		end
		local arguments = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			remote:FireServer(table.unpack(arguments, 1, arguments.n))
			return true
		end)
	end

	local function interruptibleWait(seconds, keepWaiting)
		local endAt = os.clock() + seconds
		while os.clock() < endAt do
			if unloaded or not getCharacter() or (keepWaiting and not keepWaiting()) then
				return false
			end
			task.wait(math.min(0.05, math.max(endAt - os.clock(), 0.01)))
		end
		return true
	end

	local function param(name, valueType, values)
		return {name = name, type = valueType, values = values}
	end

	local function fixedParam(name, value)
		return {name = name, type = type(value), values = {value}, fixed = true}
	end

	local RemoteSchema = {
		Remotes = {
			Event = {path = "ReplicatedStorage.Remotes.Event", kind = "RemoteEvent", minInterval = 0.1, status = "verified"},
			Func = {path = "ReplicatedStorage.Remotes.Func", kind = "RemoteFunction", minInterval = 0.1, status = "verified"},
			LeaderboardClientUpdate = {
				path = "ReplicatedStorage.LeaderboardClientUpdate", kind = "RemoteEvent", minInterval = 0.1,
				status = "found in spy log only",
			},
		},
		Actions = {
			Sync = {remote = "Event", params = {fixedParam("action", "Sync")}, minInterval = 1, status = "verified"},
			BuyGear = {
				remote = "Event", minInterval = 0.5, status = "verified",
				params = {fixedParam("action", "Buy"), fixedParam("kind", "Gear"), param("index", "number")},
			},
			BuyFood = {
				remote = "Event", minInterval = 0.5, status = "verified",
				params = {fixedParam("action", "Buy"), fixedParam("kind", "Food"), param("index", "number")},
			},
			BuyBag = {
				remote = "Event", minInterval = 0.5, status = "verified",
				params = {fixedParam("action", "Buy"), fixedParam("kind", "Bag")},
			},
			BuyArmy = {
				remote = "Event", minInterval = 0.5, status = "verified",
				params = {fixedParam("action", "Buy"), fixedParam("kind", "Army")},
			},
			BuyPen = {
				remote = "Event", minInterval = 0.5, status = "verified",
				params = {fixedParam("action", "Buy"), fixedParam("kind", "Pen")},
			},
			PlaceBest = {remote = "Event", params = {fixedParam("action", "PlaceBest")}, minInterval = 2, status = "verified"},
			Sell = {
				remote = "Event", minInterval = 0.3, status = "partially verified",
				params = {fixedParam("action", "Sell"), param("animalId", "string")},
			},
			SellAll = {remote = "Event", params = {fixedParam("action", "SellAll")}, minInterval = 1, status = "verified"},
			ClaimDaily = {remote = "Event", params = {fixedParam("action", "ClaimDaily")}, minInterval = 2, status = "verified"},
			Setting = {
				remote = "Event", minInterval = 0.5, status = "verified",
				params = {fixedParam("action", "Setting"), param("setting", "table")},
			},
			Training = {
				remote = "Event", minInterval = 0.5, status = "partially verified",
				params = {fixedParam("action", "Training"), param("active", "boolean", {true, false})},
			},
			Train = {remote = "Event", params = {fixedParam("action", "Train")}, minInterval = 0.5, status = "partially verified"},
			Bubble5 = {remote = "Event", params = {fixedParam("action", "Bubble5")}, minInterval = 3, status = "partially verified"},
			Spin = {remote = "Func", params = {fixedParam("action", "Spin")}, minInterval = 1, status = "verified"},
			Launch = {
				remote = "Func", minInterval = 1, status = "partially verified",
				params = {fixedParam("action", "Launch"), param("rating", "number", {12, 18, 20})},
			},
			Intro = {remote = "Event", params = {fixedParam("action", "Intro")}, minInterval = 1, status = "unverified"},
			FightDone = {remote = "Event", params = {fixedParam("action", "FightDone")}, minInterval = 1, status = "unverified"},
		},
	}

	local resolvedRemotes = {}
	local lastFiredAt = {}

	local RemoteGate = {}

	function RemoteGate.prepare(actionKey, ...)
		local action = RemoteSchema.Actions[actionKey]
		if not action then
			return nil, "Unknown action"
		end
		if action.status == "unverified" then
			notifyOnce("unverified_" .. actionKey, "Unverified", "Unverified: needs more data")
			return nil, "Unverified"
		end
		if not resolvedRemotes[action.remote] then
			notifyOnce("missing_" .. action.remote, "Remote Missing", action.remote .. " was not found")
			return nil, "Remote missing"
		end
		local provided = {...}
		local providedIndex = 0
		local arguments = {}
		for index, schemaParam in ipairs(action.params) do
			local value
			if schemaParam.fixed then
				value = schemaParam.values[1]
			else
				providedIndex += 1
				value = provided[providedIndex]
				if type(value) ~= schemaParam.type then
					return nil, "Bad argument type"
				end
				if schemaParam.values and not table.find(schemaParam.values, value) then
					return nil, "Bad argument value"
				end
			end
			arguments[index] = value
		end
		if providedIndex ~= select("#", ...) then
			return nil, "Wrong argument count"
		end
		return action, arguments
	end

	function RemoteGate.remaining(actionKey, action)
		local remoteInfo = RemoteSchema.Remotes[action.remote]
		local now = os.clock()
		local actionGap = math.max(action.minInterval, remoteInfo.minInterval)
		local waitAction = (lastFiredAt[actionKey] or 0) + actionGap - now
		local waitRemote = (lastFiredAt["remote_" .. action.remote] or 0) + remoteInfo.minInterval - now
		return math.max(waitAction, waitRemote, 0)
	end

	function RemoteGate.send(actionKey, action, arguments)
		local now = os.clock()
		lastFiredAt[actionKey] = now
		lastFiredAt["remote_" .. action.remote] = now
		return fire(resolvedRemotes[action.remote], table.unpack(arguments))
	end

	function RemoteGate.call(actionKey, ...)
		local action, arguments = RemoteGate.prepare(actionKey, ...)
		if not action then
			return false, arguments
		end
		if RemoteGate.remaining(actionKey, action) > 0 then
			return false, "Rate limited"
		end
		return RemoteGate.send(actionKey, action, arguments)
	end

	function RemoteGate.callWait(actionKey, ...)
		local action, arguments = RemoteGate.prepare(actionKey, ...)
		if not action then
			return false, arguments
		end
		local remaining = RemoteGate.remaining(actionKey, action)
		if remaining > 0 then
			task.wait(remaining)
		end
		return RemoteGate.send(actionKey, action, arguments)
	end

	local liveData = nil
	local statsDirty = true

	local function leaderValue(name)
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		local stat = leaderstats and leaderstats:FindFirstChild(name)
		if stat and stat:IsA("ValueBase") then
			return stat.Value
		end
		return nil
	end

	local function getCash()
		return (liveData and tonumber(liveData.Cash)) or tonumber(leaderValue("Money")) or 0
	end

	local function getPower()
		return (liveData and tonumber(liveData.Power)) or tonumber(leaderValue("Strength")) or 0
	end

	local function getMainGui()
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		return playerGui and playerGui:FindFirstChild("Main")
	end

	local function isTraining()
		local exitButton = resolve(getMainGui(), "ExitTraining")
		return exitButton ~= nil and exitButton:IsA("GuiObject") and exitButton.Visible
	end

	local function fireClientCommand(commandName)
		local command = ReplicatedStorage:FindFirstChild("ClientCmd")
		if command and command:IsA("BindableEvent") then
			local ok = pcall(function()
				command:Fire(commandName)
			end)
			return ok
		end
		return false
	end

	local function setupGameData()
		local tierList, tierMap = {}, {}
		for moduleName, builder in pairs(GearTierBuilders) do
			local okTier, tierModule = pcall(builder)
			local tierNumber = tonumber(string.match(moduleName, "^%d+"))
			if okTier and type(tierModule) == "table" and tierNumber then
				tierModule.tier = tierNumber
				tierModule.like = tierModule.like or tierNumber - 1
				table.insert(tierList, tierModule)
			end
		end
		table.sort(tierList, function(left, right)
			return left.tier < right.tier
		end)
		for _, tierModule in ipairs(tierList) do
			tierMap[tierModule.tier] = tierModule
		end
		GameData.GearTiers = {list = tierList, by = tierMap}
		GameData.Config = buildConfig(GameData.GearTiers)
		GameData.RarityOrder = RarityOrderList
		GameData.RarityRank = {}
		for index, rarityName in ipairs(RarityOrderList) do
			GameData.RarityRank[rarityName] = index
		end
		GameData.ChainOrder = {
			"Claim Daily", "Train", "Launch", "Place Best", "Spin", "Buy Gear", "Buy Food", "Buy Army", "Buy Pen",
		}
		GameData.SpyObserved = {
			TrainingPosition = Vector3.new(-11.0749941, 2.98254824, 50.5999985),
			LaunchRatings = {12, 18},
			SessionPlaceId = 84484905459364,
			SessionGameId = 10778993783,
		}
		GameData.UserSpecified = {LaunchRating = LaunchRatingValue, LineGlowPath = {"Map", "Terrain", "LineGlow", "LineGlowStrip"},
			LaunchLinePath = {"Map", "Terrain", "LaunchLine"},
		}
		GameData.SettingKeys = {"Music", "Sfx", "Fx", "HideOthers", "HideAll", "Potato"}
		GameData.Animations = {
			Effects = {
				category = "Effect", method = "Game Setting", settingKey = "Fx", skipValue = false, remote = "Setting",
				source = "Players.PlayerScripts.Client2", serverTimed = false,
			},
			Potato = {
				category = "Effect", method = "Game Setting", settingKey = "Potato", skipValue = true, remote = "Setting",
				source = "Players.PlayerScripts.Client2", serverTimed = false,
			},
			HideOthers = {
				category = "Effect", method = "Game Setting", settingKey = "HideOthers", skipValue = true, remote = "Setting",
				source = "Players.PlayerScripts.Client2", serverTimed = false,
			},
		}
		GameData.Destinations = {
			["Training Spot"] = {position = GameData.SpyObserved.TrainingPosition},
			["Sell Stand"] = {path = {"Map", "Stands", "SellStand", "Counter"}},
			["Festive Shop"] = {path = {"Map", "Stands", "XmasShop", "Counter"}},
			["Deal Stand"] = {path = {"Map", "Stands", "DealStand", "Counter"}},
		}
		GameData.DestinationOrder = {"Training Spot", "Sell Stand", "Festive Shop", "Deal Stand"}
		GameData.Leaderstats = {"Money", "Strength"}
		GameData.ValuesFolder = {"BaseIncome", "LuckiestCatch", "PetsCollected", "TimePlayed", "TotalMoney"}
		GameData.PlayerAttributes = {
			"BagCap", "BoostMul", "Carried", "DailyAt", "DailyDay", "DailyDragon", "FavAsked", "FightAnimal",
			"FightOver", "FriendsHere", "Intro", "IntroOn", "Lite", "NoPaidRandom", "OfflineDay", "PowerHeld", "Rep",
			"RepGain", "TutHits", "Tutorial", "VIP", "XmasGot",
		}
		GameData.WorkspaceAttributes = {
			"RaffleTotal", "SleighAt", "SleighTest", "ServerLuck", "ServerLuckPaid", "ServerLuckEnd", "ServerLuckThen",
			"ServerLuckThenFor", "MultiTest", "ChargeTest", "RadiantTest", "FightLarge", "AutoPotatoTest",
		}
		GameData.DataKeys = {
			"Animals", "Army", "AutoBubble", "Bag", "BestIncome", "BestOdds", "BuffQ", "Buffs", "Cash", "Cash2x", "Charge",
			"Codes", "Daily", "Deals", "DebutSeen", "Dummy", "Excl", "Firsts", "Food", "FoodBest", "FoodOld", "FoodV2",
			"FreeAnimal", "Gear", "GearRefund", "GearV2", "GearV3", "HackerTrain", "HeavenlyTrain", "Index", "IndexClaims",
			"InfT", "IntroSeen", "Jug", "LastSeen", "Launches", "Limited", "LockTip", "Luck2x", "Lucky", "Mech", "MechUp",
			"Multi", "MutMaster", "Packs", "Pen", "Playtime", "Potions", "Power", "Radiant", "Settings", "SizeIndex", "Slots",
			"SpinT", "Spins", "StarterT", "Streak", "SuperHippo", "Tank", "TotalCash", "Train2x", "TutV", "Tutorial", "V4",
			"VIP", "VipPet", "WheelHydra", "Wipe", "Xmas",
		}
		GameData.Tags = {Rainbow = "CollectionService tag added by Config.RainbowTag"}
		GameData.Paths = {
			Remotes = "ReplicatedStorage.Remotes", ClientCommand = "ReplicatedStorage.ClientCmd",
			MainGui = "Players.LocalPlayer.PlayerGui.Main", ExitTraining = "Players.LocalPlayer.PlayerGui.Main.ExitTraining",
			Bubble5 = "Players.LocalPlayer.PlayerGui.Main.Bubble5", Stands = "Workspace.Map.Stands",
		}
		GameData.ProductAndPassIds = {
			Passes = GameData.Config.Passes, Products = GameData.Config.Products, GroupId = GameData.Config.GroupId,
		}
		GameData.Inferred.DailyReadyRule = "os.time() minus Daily.last must reach Config.DailyCooldown"
		GameData.Inferred.LaunchRatingNames = {GREAT = 12, PERFECT = 18}
		GameData.Inferred.PadBuyKinds = {"Pen", "Army", "Multi", "Charge", "MutMaster", "Radiant"}
	end

	local movementState = {tween = nil, marker = nil}
	local sequencer = {busy = false, origin = nil, running = nil, delayCredit = false}
	local MovementEngine = {}

	local function currentSpeed(humanoid)
		local speed = humanoid.WalkSpeed
		if speed <= 0 then
			return 1
		end
		return speed
	end

	local function horizontalDistance(first, second)
		return Vector3.new(first.X - second.X, 0, first.Z - second.Z).Magnitude
	end

	local function cancelTween()
		if movementState.tween then
			pcall(function()
				movementState.tween:Cancel()
				movementState.tween:Destroy()
			end)
			movementState.tween = nil
		end
	end

	local function showMarker(position)
		if not FarmState.flags.ShowMarker then
			return
		end
		if not movementState.marker then
			local marker = Instance.new("Part")
			marker.Name = "LaunchArmyDestinationMarker"
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(0, 200, 255)
			movementState.marker = marker
		end
		movementState.marker.Position = position
		movementState.marker.Parent = Workspace
	end

	local function hideMarker()
		if movementState.marker then
			movementState.marker.Parent = nil
		end
	end

	onCleanup(function()
		cancelTween()
		if movementState.marker then
			pcall(function()
				movementState.marker:Destroy()
			end)
			movementState.marker = nil
		end
	end)

	local function walkTo(position, alive, timeout)
		local deadline = os.clock() + timeout
		local arrival = FarmState.numbers.ArrivalDistance
		local waypoints = {position}
		local _, _, startRoot = getCharacter()
		if FarmState.flags.UsePathfinding and startRoot then
			local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
			local okPath = pcall(function()
				path:ComputeAsync(startRoot.Position, position)
			end)
			if okPath and path.Status == Enum.PathStatus.Success then
				waypoints = {}
				for _, waypoint in ipairs(path:GetWaypoints()) do
					table.insert(waypoints, waypoint.Position)
				end
				table.insert(waypoints, position)
			end
		end
		for _, waypoint in ipairs(waypoints) do
			local lastIssued = 0
			local limit = (waypoint == position) and arrival or 3
			while alive() and os.clock() < deadline do
				local _, humanoid, rootPart = getCharacter()
				if not humanoid then
					return false
				end
				if horizontalDistance(rootPart.Position, waypoint) <= limit then
					break
				end
				if os.clock() - lastIssued >= 1.5 then
					humanoid:MoveTo(waypoint)
					lastIssued = os.clock()
				end
				task.wait(0.1)
			end
			if not alive() or os.clock() >= deadline then
				break
			end
		end
		local _, humanoid, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		local reached = horizontalDistance(rootPart.Position, position) <= arrival
		if not reached then
			humanoid:MoveTo(rootPart.Position)
		end
		return reached
	end

	local function tweenTo(position, alive, timeout)
		local deadline = os.clock() + timeout
		local arrival = FarmState.numbers.ArrivalDistance
		while alive() and os.clock() < deadline do
			local _, humanoid, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			local offset = position - rootPart.Position
			local distance = offset.Magnitude
			if distance <= arrival then
				return true
			end
			local speed = currentSpeed(humanoid) * math.max(FarmState.numbers.TweenSpeedMultiplier, 0.05)
			local segment = math.min(distance, speed)
			local duration = segment / speed
			local goal = rootPart.Position + offset.Unit * segment
			cancelTween()
			local tween = TweenService:Create(
				rootPart,
				TweenInfo.new(duration, Enum.EasingStyle.Linear),
				{CFrame = CFrame.new(goal) * rootPart.CFrame.Rotation}
			)
			movementState.tween = tween
			tween:Play()
			local giveUpAt = os.clock() + duration + 0.5
			while tween.PlaybackState == Enum.PlaybackState.Playing and os.clock() < giveUpAt and alive() do
				task.wait()
			end
			cancelTween()
		end
		local _, _, finalRoot = getCharacter()
		return finalRoot ~= nil and (finalRoot.Position - position).Magnitude <= arrival
	end

	local function teleportTo(position)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		rootPart.CFrame = CFrame.new(position) * rootPart.CFrame.Rotation
		return true
	end

	function MovementEngine.moveTo(position, options)
		options = options or {}
		local alive = options.alive or function()
			return not unloaded
		end
		local method = options.method or FarmState.selections.MovementMethod
		local timeout = FarmState.numbers.MoveTimeout
		if not getCharacter() then
			return false
		end
		showMarker(position)
		local reached = false
		local instantMove = false
		if method == "Teleport" then
			reached = teleportTo(position)
			instantMove = reached
		elseif method == "Tween" then
			reached = tweenTo(position, alive, timeout)
			instantMove = reached
		else
			reached = walkTo(position, alive, timeout)
			if not reached and alive() then
				reached = tweenTo(position, alive, timeout)
				instantMove = reached
			end
		end
		if instantMove then
			interruptibleWait(PostMoveDelay, alive)
			sequencer.delayCredit = true
		end
		hideMarker()
		return reached
	end

	local CharacterController = {requests = {}, applied = setmetatable({}, {__mode = "k"})}

	function CharacterController.request(owner, property, value, targetName)
		CharacterController.requests[owner] = {property = property, value = value, target = targetName or "Humanoid"}
	end

	function CharacterController.release(owner)
		CharacterController.requests[owner] = nil
	end

	function CharacterController.restoreAll()
		for instance, saved in pairs(CharacterController.applied) do
			for property, original in pairs(saved) do
				pcall(function()
					instance[property] = original
				end)
			end
		end
		table.clear(CharacterController.applied)
	end

	function CharacterController.apply()
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return
		end
		local targets = {Humanoid = humanoid, RootPart = rootPart}
		local desired = {Humanoid = {}, RootPart = {}}
		for _, request in pairs(CharacterController.requests) do
			desired[request.target][request.property] = request.value
		end
		for targetName, instance in pairs(targets) do
			local saved = CharacterController.applied[instance]
			if not saved then
				saved = {}
				CharacterController.applied[instance] = saved
			end
			for property, value in pairs(desired[targetName]) do
				if saved[property] == nil then
					saved[property] = instance[property]
				end
				if instance[property] ~= value then
					instance[property] = value
				end
			end
			for property, original in pairs(saved) do
				if desired[targetName][property] == nil then
					instance[property] = original
					saved[property] = nil
				end
			end
		end
	end

	onCleanup(CharacterController.restoreAll)

	local lineGlowState = {base = nil, lockedRoot = nil}

	onCleanup(function()
		local base = lineGlowState.base
		lineGlowState.base = nil
		lineGlowState.lockedRoot = nil
		local _, _, rootPart = getCharacter()
		if base and rootPart then
			pcall(function()
				rootPart.Anchored = false
				rootPart.CFrame = base
			end)
		end
	end)

	local function removeJobsOf(owner)
		for index = #jobQueue, 1, -1 do
			if jobQueue[index].owner == owner then
				table.remove(jobQueue, index)
			end
		end
		if sequencer.running and sequencer.running.owner == owner then
			sequencer.running.cancelled = true
		end
	end

	local function submitJob(job)
		job.timeout = job.timeout or 60
		job.targetKey = job.targetKey or ""
		for _, queued in ipairs(jobQueue) do
			if queued.owner == job.owner and queued.targetKey == job.targetKey then
				return false
			end
		end
		local running = sequencer.running
		if running and running.owner == job.owner and running.targetKey == job.targetKey and not running.cancelled then
			return false
		end
		if job.owner == "ManualClick" then
			for index = #jobQueue, 1, -1 do
				if jobQueue[index].owner == "ManualClick" then
					table.remove(jobQueue, index)
				end
			end
			if running and running.owner == "ManualClick" then
				running.cancelled = true
			end
		end
		table.insert(jobQueue, job)
		if job.priority == PriorityManual and running and running.priority == PriorityChain and not running.cancelled then
			running.cancelled = true
			if not running.requeued then
				table.insert(jobQueue, {
					owner = running.owner, priority = running.priority, run = running.run, timeout = running.timeout,
					keepPosition = running.keepPosition, targetKey = running.targetKey, requeued = true,
				})
			end
		end
		return true
	end

	local trainingStartedByUs = false

	local function stopTraining()
		fireClientCommand("stopTraining")
		local endAt = os.clock() + 3
		while isTraining() and os.clock() < endAt and not unloaded do
			task.wait(0.1)
		end
		if isTraining() then
			RemoteGate.callWait("Training", false)
		end
		trainingStartedByUs = false
	end

	local function nextJob()
		local bestIndex = nil
		for index, job in ipairs(jobQueue) do
			if not bestIndex or job.priority > jobQueue[bestIndex].priority then
				bestIndex = index
			end
		end
		if bestIndex then
			return table.remove(jobQueue, bestIndex)
		end
		return nil
	end

	local function runJob(job)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return
		end
		if not sequencer.busy then
			sequencer.busy = true
			sequencer.origin = rootPart.CFrame
		end
		if isTraining() and job.owner ~= "Train" then
			stopTraining()
		end
		sequencer.running = job
		sequencer.delayCredit = false
		local startedAt = os.clock()
		local function alive()
			if unloaded or job.cancelled then
				return false
			end
			if os.clock() - startedAt > job.timeout then
				job.cancelled = true
				return false
			end
			return getCharacter() ~= nil
		end
		FarmState.currentAction = job.owner
		pcall(job.run, alive)
		sequencer.running = nil
		FarmState.currentAction = "None"
		if job.keepPosition then
			sequencer.origin = nil
		end
		if not sequencer.delayCredit then
			interruptibleWait(ActionDelay)
		end
		sequencer.delayCredit = false
	end

	local function sequencerStep()
		local job = nextJob()
		if job then
			runJob(job)
			return
		end
		if sequencer.busy then
			local origin = sequencer.origin
			sequencer.busy = false
			sequencer.origin = nil
			if origin and getCharacter() then
				MovementEngine.moveTo(origin.Position)
				sequencer.delayCredit = false
			end
		end
	end

	local Actions = {}

	local function addAction(definition)
		table.insert(Actions, definition)
		return definition
	end

	local function configValue(name)
		return GameData.Config and GameData.Config[name]
	end

	local function safeCost(costFunctionName, argument)
		local costFunction = configValue(costFunctionName)
		if type(costFunction) ~= "function" then
			return nil
		end
		local ok, cost = pcall(costFunction, argument)
		if ok and type(cost) == "number" then
			return cost
		end
		return nil
	end

	local function recordResult(label, ok, result)
		FarmState.lastResult = label .. (ok and " sent" or " failed")
		if type(result) == "string" and not ok then
			FarmState.lastResult = label .. ": " .. result
		end
	end

	addAction({
		name = "Claim Daily", flag = "AutoClaim", chain = true, priority = 1, mode = "direct", resources = {"remote"},
		interval = function()
			return FarmState.numbers.ClaimDelay
		end,
		canRun = function()
			local daily = liveData and liveData.Daily
			local cooldown = configValue("DailyCooldown")
			return type(daily) == "table" and cooldown ~= nil and os.time() - (tonumber(daily.last) or 0) >= cooldown
		end,
		run = function()
			recordResult("Claim Daily", RemoteGate.call("ClaimDaily"))
		end,
	})

	addAction({
		name = "Train", flag = "AutoTrain", chain = true, priority = 2, mode = "job", resources = {"character"},
		canRun = function()
			return getCharacter() ~= nil and not isTraining() and not FarmState.flags.LineGlowLock
				and not (FarmState.flags.AutoLaunch or FarmState.flags.AutoProgress)
		end,
		run = function(alive)
			fireClientCommand("startTraining")
			local endAt = os.clock() + 10
			while alive() and os.clock() < endAt and not isTraining() do
				task.wait(0.2)
			end
			if isTraining() then
				trainingStartedByUs = true
				FarmState.lastResult = "Training started"
			else
				notifyThrottled("train_failed", "Auto Train", "Training did not start", 30)
			end
		end,
		keepPosition = true,
		timeout = 20,
		onDisable = function()
			if trainingStartedByUs then
				task.spawn(stopTraining)
			end
		end,
	})

	local function standPosition(pathList)
		local target = resolve(Workspace, table.unpack(pathList))
		local _, humanoid, rootPart = getCharacter()
		if not target or not rootPart then
			return nil
		end
		local standHeight = humanoid.HipHeight + rootPart.Size.Y / 2
		if target:IsA("BasePart") then
			return target.Position + Vector3.new(0, target.Size.Y / 2 + standHeight, 0)
		end
		if target:IsA("Model") then
			return target:GetPivot().Position + Vector3.new(0, standHeight, 0)
		end
		return nil
	end

	local function lineGlowTarget()
		return standPosition(GameData.UserSpecified.LineGlowPath)
	end

	addAction({
		name = "Line Glow Lock", flag = "LineGlowLock", chain = false, priority = 0, mode = "job", resources = {"character"},
		canRun = function()
			local _, _, rootPart = getCharacter()
			return rootPart ~= nil and lineGlowState.lockedRoot ~= rootPart
		end,
		run = function(alive)
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return
			end
			local target = lineGlowTarget()
			if not target then
				notifyThrottled("lineglow_missing", "Line Glow", "Workspace.Map.Terrain.LineGlow.LineGlowStrip was not found", 10)
				return
			end
			CharacterController.release("LineGlowLock")
			if not lineGlowState.base then
				lineGlowState.base = rootPart.CFrame
			end
			local reached = MovementEngine.moveTo(target, {alive = alive, method = "Teleport"})
			local _, _, currentRoot = getCharacter()
			if reached and currentRoot then
				lineGlowState.lockedRoot = currentRoot
				CharacterController.request("LineGlowLock", "Anchored", true, "RootPart")
				FarmState.lastResult = "Locked at Line Glow"
			end
		end,
		keepPosition = true,
		timeout = 20,
		onDisable = function()
			CharacterController.release("LineGlowLock")
			lineGlowState.lockedRoot = nil
			local base = lineGlowState.base
			lineGlowState.base = nil
			if base then
				submitJob({
					owner = "LineGlowReturn", priority = PriorityManual, keepPosition = true, timeout = 20,
					run = function(alive)
						CharacterController.apply()
						MovementEngine.moveTo(base.Position, {alive = alive, method = "Teleport"})
					end,
				})
			end
		end,
	})

	addAction({
		name = "Launch Position", flag = "AutoLaunch", chain = true, priority = 1, mode = "job", resources = {"character"},
		canRun = function()
			if FarmState.flags.LineGlowLock then
				return false
			end
			local _, _, rootPart = getCharacter()
			local target = standPosition(GameData.UserSpecified.LaunchLinePath)
			if not rootPart then
				return false
			end
			if not target then
				notifyThrottled("launchline_missing", "Auto Launch", "Workspace.Map.Terrain.LaunchLine was not found", 15)
				return false
			end
			return horizontalDistance(rootPart.Position, target) > 6
		end,
		run = function(alive)
			local target = standPosition(GameData.UserSpecified.LaunchLinePath)
			if target and alive() then
				if MovementEngine.moveTo(target, {alive = alive, method = "Teleport"}) then
					FarmState.lastResult = "Teleported to LaunchLine"
				end
			end
		end,
		keepPosition = true,
		timeout = 20,
	})

	addAction({
		name = "Launch", flag = "AutoLaunch", chain = true, priority = 3, mode = "direct", resources = {"remote"},
		interval = function()
			return FarmState.numbers.LaunchDelay
		end,
		canRun = function()
			return liveData ~= nil
		end,
		run = function()
			recordResult("Launch", RemoteGate.call("Launch", LaunchRatingValue))
		end,
	})

	addAction({
		name = "Place Best", flag = "AutoPlaceBest", chain = true, priority = 4, mode = "direct", resources = {"remote"},
		interval = function()
			return FarmState.numbers.PlaceBestDelay
		end,
		canRun = function()
			local animals = liveData and liveData.Animals
			if type(animals) ~= "table" then
				return false
			end
			local slots = tonumber(liveData.Slots) or configValue("StartSlots") or 6
			local placedCount, hasUnplaced = 0, false
			local weakestPlaced, strongestUnplaced = math.huge, 0
			for _, animal in ipairs(animals) do
				local okIncome, income = pcall(configValue("Income"), animal)
				income = okIncome and tonumber(income) or 0
				if (tonumber(animal.slot) or 0) > 0 then
					placedCount += 1
					weakestPlaced = math.min(weakestPlaced, income)
				else
					hasUnplaced = true
					strongestUnplaced = math.max(strongestUnplaced, income)
				end
			end
			return hasUnplaced and (placedCount < slots or strongestUnplaced > weakestPlaced)
		end,
		run = function()
			recordResult("Place Best", RemoteGate.call("PlaceBest"))
		end,
	})

	addAction({
		name = "Spin", flag = "AutoSpin", chain = true, priority = 5, mode = "direct", resources = {"remote"},
		interval = function()
			return FarmState.numbers.SpinDelay
		end,
		canRun = function()
			return liveData ~= nil and (tonumber(liveData.Spins) or 0) >= 1
		end,
		run = function()
			recordResult("Spin", RemoteGate.call("Spin"))
		end,
	})

	local function buyInterval()
		return FarmState.numbers.BuyDelay
	end

	addAction({
		name = "Buy Gear", flag = "AutoBuyGear", chain = true, priority = 6, mode = "direct", resources = {"remote"},
		interval = buyInterval,
		canRun = function()
			if not liveData or not GameData.Config then
				return false
			end
			if liveData.Bag ~= true then
				return getCash() >= (configValue("FirstBagCost") or math.huge)
			end
			local entry = GameData.Config.Gear[(tonumber(liveData.Gear) or 1) + 1]
			return entry ~= nil and getCash() >= entry.cost
		end,
		run = function()
			if liveData.Bag ~= true then
				recordResult("Buy Bag", RemoteGate.call("BuyBag"))
			else
				recordResult("Buy Gear", RemoteGate.call("BuyGear", (tonumber(liveData.Gear) or 1) + 1))
			end
		end,
	})

	addAction({
		name = "Buy Food", flag = "AutoBuyFood", chain = true, priority = 7, mode = "direct", resources = {"remote"},
		interval = buyInterval,
		canRun = function()
			if not liveData or not GameData.Config then
				return false
			end
			local entry = GameData.Config.Foods[(tonumber(liveData.Food) or 1) + 1]
			return entry ~= nil and getCash() >= entry.cost
		end,
		run = function()
			recordResult("Buy Food", RemoteGate.call("BuyFood", (tonumber(liveData.Food) or 1) + 1))
		end,
	})

	addAction({
		name = "Buy Army", flag = "AutoBuyArmy", chain = true, priority = 8, mode = "direct", resources = {"remote"},
		interval = buyInterval,
		canRun = function()
			if not liveData or not GameData.Config then
				return false
			end
			local army = tonumber(liveData.Army) or 1
			local cost = safeCost("ArmyCost", army)
			return army < GameData.Config.MaxArmy and cost ~= nil and getCash() >= cost
		end,
		run = function()
			recordResult("Buy Army", RemoteGate.call("BuyArmy"))
		end,
	})

	addAction({
		name = "Buy Pen", flag = "AutoBuyPen", chain = true, priority = 9, mode = "direct", resources = {"remote"},
		interval = buyInterval,
		canRun = function()
			if not liveData or not GameData.Config then
				return false
			end
			local slots = tonumber(liveData.Slots) or GameData.Config.StartSlots
			local cost = safeCost("PenCost", slots)
			return slots < GameData.Config.MaxSlots and cost ~= nil and getCash() >= cost
		end,
		run = function()
			recordResult("Buy Pen", RemoteGate.call("BuyPen"))
		end,
	})

	addAction({
		name = "Bubble Boost", flag = "AutoBubble", chain = false, priority = 10, mode = "direct", resources = {"remote"},
		interval = function()
			return FarmState.numbers.BubbleDelay
		end,
		canRun = function()
			local bubble = resolve(getMainGui(), "Bubble5")
			return bubble ~= nil and bubble:IsA("GuiObject") and bubble.Visible and isTraining()
		end,
		run = function()
			recordResult("Bubble Boost", RemoteGate.call("Bubble5"))
		end,
	})

	local function isEnabled(action)
		local flags = FarmState.flags
		return flags[action.flag] == true or (action.chain == true and flags.AutoProgress == true)
	end

	local previousEnabled = {}
	local rotation = 0

	local function startActionLoops()
		for _, action in ipairs(Actions) do
			if action.mode == "direct" then
				setLoop("Direct_" .. action.name, function()
					return isEnabled(action)
				end, action.interval, function()
					if action.canRun() then
						action.run(function()
							return not unloaded
						end)
					end
				end)
			end
		end
		setLoop("FarmOrchestrator", function()
			return true
		end, function()
			return 0.3
		end, function()
			rotation += 1
			local ordered = {}
			for _, action in ipairs(Actions) do
				if action.mode == "job" then
					table.insert(ordered, action)
				end
			end
			table.sort(ordered, function(left, right)
				if left.priority ~= right.priority then
					return left.priority < right.priority
				end
				return (left.priority + rotation) % 2 < (right.priority + rotation) % 2
			end)
			for _, action in ipairs(ordered) do
				local enabled = isEnabled(action)
				if previousEnabled[action.name] and not enabled then
					removeJobsOf(action.name)
					if action.onDisable then
						action.onDisable()
					end
				end
				previousEnabled[action.name] = enabled
				if enabled and action.canRun() then
					submitJob({
						owner = action.name, priority = PriorityChain, run = action.run, timeout = action.timeout,
						keepPosition = action.keepPosition,
					})
				end
			end
		end)
		setLoop("ActionSequencer", function()
			return true
		end, function()
			return 0.1
		end, sequencerStep)
	end

	local AnimationSkipEngine = {applied = {}, originals = {}}

	local function currentSettingValue(category)
		local spec = GameData.Animations[category]
		local settings = liveData and liveData.Settings
		if type(settings) ~= "table" then
			return nil
		end
		if spec.settingKey == "Fx" then
			return settings.Fx ~= false
		end
		return settings[spec.settingKey] == true
	end

	local function sendSetting(key, value)
		local okSend = RemoteGate.callWait("Setting", {key = key, on = value})
		return okSend
	end

	function AnimationSkipEngine.step()
		for category, spec in pairs(GameData.Animations) do
			local wanted = FarmState.AnimSkip[category] == true
			local applied = AnimationSkipEngine.applied[category] == true
			if wanted and not applied then
				local original = currentSettingValue(category)
				if original ~= nil then
					AnimationSkipEngine.originals[category] = original
					if original ~= spec.skipValue and sendSetting(spec.settingKey, spec.skipValue) then
						FarmState.skippedCount += 1
						FarmState.lastSkipped = category
					end
					AnimationSkipEngine.applied[category] = true
				end
			elseif applied and not wanted then
				local original = AnimationSkipEngine.originals[category]
				if original ~= nil and currentSettingValue(category) ~= original then
					sendSetting(spec.settingKey, original)
				end
				AnimationSkipEngine.applied[category] = nil
				AnimationSkipEngine.originals[category] = nil
			end
		end
	end

	onCleanup(function()
		task.spawn(function()
			for category, spec in pairs(GameData.Animations or {}) do
				local original = AnimationSkipEngine.originals[category]
				if AnimationSkipEngine.applied[category] and original ~= nil then
					sendSetting(spec.settingKey, original)
				end
			end
		end)
	end)

	local leaderConnections = {}
	local paragraphControllers = {}

	local function disconnectLeaderConnections()
		for _, connection in ipairs(leaderConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(leaderConnections)
	end

	onCleanup(disconnectLeaderConnections)

	local function rebuildStatListeners()
		disconnectLeaderConnections()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		if not leaderstats then
			statsDirty = true
			return
		end
		local function watch(stat)
			if stat:IsA("ValueBase") then
				table.insert(leaderConnections, stat.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end
		for _, stat in ipairs(leaderstats:GetChildren()) do
			watch(stat)
		end
		table.insert(leaderConnections, leaderstats.ChildAdded:Connect(function(stat)
			watch(stat)
			statsDirty = true
		end))
		table.insert(leaderConnections, leaderstats.ChildRemoved:Connect(function()
			statsDirty = true
		end))
		statsDirty = true
	end

	local function joinSortedLines(entries)
		if #entries == 0 then
			return "No data"
		end
		table.sort(entries, function(left, right)
			return string.lower(left[1]) < string.lower(right[1])
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry[1] .. ": " .. entry[2])
		end
		return table.concat(lines, "\n")
	end

	local function buildLeaderText()
		local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
		if not leaderstats then
			return "No data"
		end
		local entries = {}
		for _, stat in ipairs(leaderstats:GetChildren()) do
			local value = stat:IsA("ValueBase") and stringify(stat.Value) or stat.ClassName
			table.insert(entries, {stat.Name, value})
		end
		return joinSortedLines(entries)
	end

	local function buildAttributeText()
		local entries = {}
		for attributeName, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(entries, {attributeName, stringify(value)})
		end
		return joinSortedLines(entries)
	end

	local function setParagraph(key, content)
		local controller = paragraphControllers[key]
		if controller and content ~= "" then
			pcall(function()
				controller:SetContent(content)
			end)
		end
	end

	local function refreshStatistics()
		if not statsDirty then
			return
		end
		statsDirty = false
		setParagraph("Leaderstats", buildLeaderText())
		setParagraph("Attributes", buildAttributeText())
	end

	local function buildNextGoalText()
		if not liveData or not GameData.Config then
			return "Status: Waiting for data"
		end
		local config = GameData.Config
		local cash = getCash()
		local power = getPower()
		local lines = {}
		local function addGoal(label, itemName, cost)
			table.insert(lines, label .. ": " .. tostring(itemName))
			table.insert(lines, label .. " Cost: " .. formatNumber(cost))
			table.insert(lines, label .. " Remaining: " .. formatNumber(math.max(cost - cash, 0)))
		end
		if liveData.Bag ~= true then
			addGoal("Next Bag", "Bag", config.FirstBagCost)
		else
			local gear = config.Gear[(tonumber(liveData.Gear) or 1) + 1]
			if gear then
				addGoal("Next Gear", gear.name, gear.cost)
			end
		end
		local food = config.Foods[(tonumber(liveData.Food) or 1) + 1]
		if food then
			addGoal("Next Food", food.name, food.cost)
		end
		local army = tonumber(liveData.Army) or 1
		local armyCost = safeCost("ArmyCost", army)
		if army < config.MaxArmy and armyCost then
			addGoal("Next Army Unit", army + 1, armyCost)
		end
		local slots = tonumber(liveData.Slots) or config.StartSlots
		local penCost = safeCost("PenCost", slots)
		if slots < config.MaxSlots and penCost then
			addGoal("Next Pen Upgrade", slots + 2, penCost)
		end
		for _, zone in ipairs(config.Zones) do
			if zone.power > power then
				table.insert(lines, "Next Zone: " .. zone.name)
				table.insert(lines, "Zone Power Needed: " .. formatNumber(zone.power))
				table.insert(lines, "Zone Power Remaining: " .. formatNumber(zone.power - power))
				break
			end
		end
		if #lines == 0 then
			return "Status: Everything unlocked"
		end
		return table.concat(lines, "\n")
	end

	local function buildAutomationText()
		local active = {}
		for flagName, value in pairs(FarmState.flags) do
			if value and string.sub(flagName, 1, 4) == "Auto" then
				table.insert(active, flagName)
			end
		end
		table.sort(active)
		return table.concat({
			"Running: " .. (#active > 0 and table.concat(active, ", ") or "None"),
			"Current Action: " .. FarmState.currentAction,
			"Last Result: " .. FarmState.lastResult,
			"Training: " .. (isTraining() and "On" or "Off"),
			"Queued Jobs: " .. tostring(#jobQueue),
			"Cash: " .. formatNumber(getCash()),
			"Power: " .. formatNumber(getPower()),
		}, "\n")
	end

	local function buildAnimationText()
		local active = 0
		for _, value in pairs(FarmState.AnimSkip) do
			if value then
				active += 1
			end
		end
		return table.concat({
			"Active Skips: " .. tostring(active),
			"Skipped Sequences: " .. tostring(FarmState.skippedCount),
			"Last Skipped: " .. FarmState.lastSkipped,
		}, "\n")
	end

	local function destinationPosition(name)
		local entry = GameData.Destinations and GameData.Destinations[name]
		if not entry then
			return nil
		end
		if entry.position then
			return entry.position
		end
		local target = resolve(Workspace, table.unpack(entry.path))
		local targetCFrame = nil
		if target and target:IsA("BasePart") then
			targetCFrame = target.CFrame
		elseif target and target:IsA("Model") then
			targetCFrame = target:GetPivot()
		end
		if targetCFrame then
			return (targetCFrame * CFrame.new(0, 0, 6)).Position + Vector3.new(0, 3, 0)
		end
		return nil
	end

	local remoteStatusReported = false

	local function resolveRemotes()
		local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
		if remotesFolder then
			for _, remoteName in ipairs({"Event", "Func"}) do
				local remote = remotesFolder:WaitForChild(remoteName, 10)
				if remote then
					resolvedRemotes[remoteName] = remote
				end
			end
		end
		local leaderboardRemote = ReplicatedStorage:FindFirstChild("LeaderboardClientUpdate")
		if leaderboardRemote then
			resolvedRemotes.LeaderboardClientUpdate = leaderboardRemote
		end
		local found, missing = 0, {}
		for remoteName in pairs(RemoteSchema.Remotes) do
			if resolvedRemotes[remoteName] then
				found += 1
			elseif #missing < 3 then
				table.insert(missing, remoteName)
			end
		end
		if not remoteStatusReported then
			remoteStatusReported = true
			local summary = "Remotes found: " .. found .. " of 3."
			if #missing > 0 then
				summary = summary .. " Missing: " .. table.concat(missing, ", ")
			end
			pcall(function()
				Gui:Notify({Title = "Startup Check", Content = summary, Duration = 5})
			end)
		end
		local eventRemote = resolvedRemotes.Event
		if eventRemote then
			track(eventRemote.OnClientEvent:Connect(function(action, payload)
				if action == "Data" and type(payload) == "table" then
					liveData = payload
					statsDirty = true
				elseif action == "Tick" and liveData and type(payload) == "table" then
					liveData.Cash = payload.Cash
					liveData.Power = payload.Power
					liveData.Streak = payload.Streak
				end
			end))
			RemoteGate.callWait("Sync")
		end
	end

	local function startInput()
		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed or not FarmState.flags.ClickDestination then
				return
			end
			if FarmState.flags.LineGlowLock then
				notifyThrottled("locked_click", "Click Destination", "Movement is locked by Line Glow Lock", 5)
				return
			end
			local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
			local isTouch = input.UserInputType == Enum.UserInputType.Touch
			if not (isMouse or isTouch) then
				return
			end
			local camera = Workspace.CurrentCamera
			local character, humanoid, rootPart = getCharacter()
			if not camera or not rootPart then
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
			if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight or result.Position.Magnitude > 20000 then
				notifyThrottled("no_destination", "Click Destination", "No valid destination", 5)
				return
			end
			local target = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
			submitJob({
				owner = "ManualClick", priority = PriorityManual, keepPosition = true,
				timeout = FarmState.numbers.MoveTimeout * 2 + PostMoveDelay * 3 + 5,
				run = function(alive)
					MovementEngine.moveTo(target, {alive = alive})
				end,
			})
		end))
		track(LocalPlayer.Idled:Connect(function()
			if not FarmState.flags.AntiAfk then
				return
			end
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end))
		track(LocalPlayer.AttributeChanged:Connect(function()
			statsDirty = true
		end))
		track(LocalPlayer.ChildAdded:Connect(function(child)
			if child.Name == "leaderstats" then
				rebuildStatListeners()
			end
		end))
	end

	local function startAllLoops()
		startActionLoops()
		setLoop("StatisticsRefresh", function()
			return true
		end, function()
			return 0.75
		end, refreshStatistics)
		setLoop("StatusRefresh", function()
			return true
		end, function()
			return 1
		end, function()
			setParagraph("Automation", buildAutomationText())
			setParagraph("NextGoal", buildNextGoalText())
			setParagraph("Animation", buildAnimationText())
		end)
		setLoop("AnimationSkip", function()
			return liveData ~= nil and GameData.Animations ~= nil
		end, function()
			return 0.3
		end, AnimationSkipEngine.step)
		setLoop("CharacterController", function()
			return true
		end, function()
			return 0.25
		end, CharacterController.apply)
		setLoop("WalkSpeedRequest", function()
			return true
		end, function()
			return 0.25
		end, function()
			if FarmState.flags.WalkSpeedOverride and not isTraining() then
				CharacterController.request("WalkSpeedOverride", "WalkSpeed", FarmState.numbers.WalkSpeedValue)
			else
				CharacterController.release("WalkSpeedOverride")
			end
		end)
	end

	local automationFlagNames = {
		"AutoProgress", "AutoTrain", "AutoLaunch", "AutoPlaceBest", "AutoSpin", "AutoClaim", "AutoBuyGear", "AutoBuyFood",
		"AutoBuyArmy", "AutoBuyPen", "AutoBubble", "ClickDestination", "LineGlowLock",
	}

	local function stopAll()
		for _, toggleObject in ipairs(toggleObjects) do
			pcall(function()
				toggleObject:Set(false)
			end)
		end
		for _, flagName in ipairs(automationFlagNames) do
			FarmState.flags[flagName] = false
		end
		table.clear(jobQueue)
		if sequencer.running then
			sequencer.running.cancelled = true
		end
		cancelTween()
		hideMarker()
		startAllLoops()
		pcall(function()
			Gui:Notify({Title = "Stop All", Content = "All automation stopped", Duration = 3})
		end)
	end

	local function sellBelowRarityJob(alive)
		local minimumRank = GameData.RarityRank[FarmState.selections.MinRarity]
		local animals = liveData and liveData.Animals
		if not minimumRank or type(animals) ~= "table" or not GameData.Config then
			return
		end
		local sold = 0
		for _, animal in ipairs(animals) do
			if not alive() or sold >= 50 then
				break
			end
			local info = GameData.Config.Animals[animal.kind]
			local rank = info and GameData.RarityRank[info.rarity]
			local okSell, canSell = pcall(GameData.Config.CanSell, animal)
			if rank and rank < minimumRank and okSell and canSell and (tonumber(animal.slot) or 0) == 0 and type(animal.id) == "string" then
				RemoteGate.callWait("Sell", animal.id)
				sold += 1
			end
		end
		FarmState.lastResult = "Sold " .. sold .. " below " .. FarmState.selections.MinRarity
	end

	local debounceAt = {}

	local function debounced(key, seconds)
		local now = os.clock()
		if debounceAt[key] and now - debounceAt[key] < seconds then
			return false
		end
		debounceAt[key] = now
		return true
	end

	local function createTab(name, description)
		local tab = (Window or Gui):CreateTab({Name = name, Description = description})
		table.insert(Handle.Tabs, tab)
		if not Handle.Tab then
			Handle.Tab = tab
		end
		return tab
	end

	local function addToggle(tab, name, description, flagName, registerForStop)
		local object = tab:CreateToggle({
			Name = name, Description = description, Flag = FlagPrefix .. flagName,
			CurrentValue = FarmState.flags[flagName] == true,
			Callback = function(state)
				FarmState.flags[flagName] = state == true
			end,
		})
		if registerForStop then
			table.insert(toggleObjects, object)
		end
		return object
	end

	local function addSlider(tab, name, description, numberName, range, increment, suffix)
		return tab:CreateSlider({
			Name = name, Description = description, Range = range, Increment = increment,
			CurrentValue = FarmState.numbers[numberName], Suffix = suffix or "", Flag = FlagPrefix .. numberName,
			Callback = function(value)
				FarmState.numbers[numberName] = tonumber(value) or FarmState.numbers[numberName]
			end,
		})
	end

	local function addDropdown(tab, name, description, selectionName, options, current)
		return tab:CreateDropdown({
			Name = name, Description = description, Options = options, CurrentOption = current,
			Flag = FlagPrefix .. selectionName,
			Callback = function(option)
				if type(option) == "string" then
					FarmState.selections[selectionName] = option
				end
			end,
		})
	end

	local function buildInterface()
		local statisticsTab = createTab("Statistics", "Live read-only player data")
		statisticsTab:CreateSection({Name = "Live Data", Description = "Updated at most once per second when something changes"})
		local _, _, _, leaderController = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
		paragraphControllers.Leaderstats = leaderController
		local _, _, _, attributeController = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
		paragraphControllers.Attributes = attributeController

		local farmTab = createTab("Auto Farm", "State-driven earning automation")
		farmTab:CreateSection({Name = "Master", Description = "Follows the full earn, spend and unlock chain"})
		toggleObjects[#toggleObjects + 1] = addToggle(
			farmTab, "Auto Progress",
			"Runs Claim Daily, Train, Launch, Place Best, Spin and every buy step in game order. Same flags as the individual toggles.",
			"AutoProgress", false
		)
		farmTab:CreateSection({Name = "Earning", Description = "Each toggle only sets a flag; one orchestrator executes the work"})
		addToggle(
			farmTab, "Auto Train",
			"Uses the game's own startTraining command (found in IdleRejoin) and confirms by PlayerGui.Main.ExitTraining. Moves the character through the game.",
			"AutoTrain", true
		)
		addToggle(
			farmTab, "Auto Launch",
			"Teleports to Workspace.Map.Terrain.LaunchLine (path supplied by you), then invokes Remotes.Func Launch with rating 20. Takes priority over Auto Train. Partially verified: the spy log only shows 12 and 18, so the server may reject 20.",
			"AutoLaunch", true
		)
		addSlider(farmTab, "Launch Delay", "Seconds between launches. Never below the remote minimum interval.", "LaunchDelay", {1, 30}, 0.5, "s")
		addToggle(farmTab, "Auto Place Best", "Fires PlaceBest when an unplaced animal can fill a slot or beats a placed one. Verified in Client.", "AutoPlaceBest", true)
		addSlider(farmTab, "Place Best Delay", "Seconds between PlaceBest checks.", "PlaceBestDelay", {2, 120}, 1, "s")
		addToggle(farmTab, "Auto Spin", "Invokes Remotes.Func Spin whenever Data.Spins is at least 1. Verified in Client2.", "AutoSpin", true)
		addSlider(farmTab, "Spin Delay", "Seconds between spin checks.", "SpinDelay", {1, 30}, 1, "s")
		addToggle(farmTab, "Auto Claim Daily", "Fires ClaimDaily once Config.DailyCooldown has passed since Data.Daily.last. Verified in Client2.", "AutoClaim", true)
		addSlider(farmTab, "Claim Check Delay", "Seconds between daily reward checks.", "ClaimDelay", {5, 300}, 5, "s")
		farmTab:CreateSection({Name = "Status", Description = "Live automation state"})
		local _, _, _, automationController = farmTab:CreateParagraph({Title = "Automation Status", Content = "No data"})
		paragraphControllers.Automation = automationController

		local progressTab = createTab("Progress and Shop", "Spending chain computed from Config")
		progressTab:CreateSection({Name = "Purchases", Description = "Each buy checks live cash against the Config cost first"})
		addToggle(progressTab, "Auto Buy Gear", "Buys the Bag first, then the next Gear tier when cash covers Config.Gear cost. Verified in PadUI and Client3.", "AutoBuyGear", true)
		addToggle(progressTab, "Auto Buy Food", "Buys the next Food tier when cash covers Config.Foods cost. Verified in Client.", "AutoBuyFood", true)
		addToggle(progressTab, "Auto Buy Army", "Buys one army unit using Config.ArmyCost and MaxArmy. Verified in PadUI.", "AutoBuyArmy", true)
		addToggle(progressTab, "Auto Buy Pen", "Buys one pen upgrade using Config.PenCost and MaxSlots. Verified in PadUI.", "AutoBuyPen", true)
		addSlider(progressTab, "Buy Delay", "Seconds between purchase checks.", "BuyDelay", {1, 30}, 0.5, "s")
		progressTab:CreateSection({Name = "Goals", Description = "Computed from live data and Config"})
		local _, _, _, goalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
		paragraphControllers.NextGoal = goalController

		local animationTab = createTab("Animations", "Game settings that reduce visual load")
		animationTab:CreateSection({Name = "Skips", Description = "Uses the game's own Setting remote and restores the original value"})
		local animationToggleObjects = {}
		for _, entry in ipairs({
			{"Effects", "Skip Effects", "Turns the game's Fx setting off through the Setting remote (Client2 settings). Visual only, no server timer involved."},
			{"Potato", "Potato Mode", "Turns the game's Potato setting on for lighter visuals (Client2 settings). Visual only."},
			{"HideOthers", "Hide Other Players", "Turns the game's HideOthers setting on (Client2 settings). Visual only."},
		}) do
			local category = entry[1]
			local animationToggle = animationTab:CreateToggle({
				Name = entry[2], Description = entry[3], Flag = FlagPrefix .. "Anim" .. category, CurrentValue = false,
				Callback = function(state)
					FarmState.AnimSkip[category] = state == true
				end,
			})
			table.insert(animationToggleObjects, animationToggle)
		end
		local _, _, _, animationController = animationTab:CreateParagraph({Title = "Animation Status", Content = "No data"})
		paragraphControllers.Animation = animationController
		animationTab:CreateButton({
			Name = "Restore Animations", Description = "Turns every skip off and restores the original setting values.", Interact = "Restore",
			Callback = function()
				if not debounced("restore_animations", 1) then
					return
				end
				for _, toggleObject in ipairs(animationToggleObjects) do
					pcall(function()
						toggleObject:Set(false)
					end)
				end
			end,
		})

		local teleportTab = createTab("Teleport", "Movement engine and destinations")
		teleportTab:CreateSection({Name = "Movement", Description = "All movement runs through one engine inside the action sequencer"})
		addDropdown(
			teleportTab, "Movement Method", "Click To Move walks, Teleport is instant, Tween glides at your current speed.",
			"MovementMethod", {"Click To Move", "Teleport", "Tween"}, "Click To Move"
		)
		addToggle(
			teleportTab, "Line Glow Lock",
			"Teleports to Workspace.Map.Terrain.LineGlow.LineGlowStrip and anchors the character there. Turning it off unanchors and returns to the base position. Path supplied by you, not found in the files.",
			"LineGlowLock", true
		)
		addToggle(teleportTab, "Click Destination", "When on, the next screen click or tap sets a destination. Ignores clicks on UI.", "ClickDestination", true)
		addToggle(teleportTab, "Show Destination Marker", "Shows a marker until the move and its post-move delay finish.", "ShowMarker", false)
		addToggle(teleportTab, "Use Pathfinding", "Click To Move follows PathfindingService waypoints.", "UsePathfinding", false)
		addSlider(teleportTab, "Tween Speed Multiplier", "Multiplies your current WalkSpeed for Tween moves.", "TweenSpeedMultiplier", {0.25, 4}, 0.05, "x")
		addSlider(teleportTab, "Arrival Distance", "How close counts as arrived.", "ArrivalDistance", {1, 15}, 0.5, " studs")
		addSlider(teleportTab, "Move Timeout", "Seconds before a move gives up.", "MoveTimeout", {3, 60}, 1, "s")
		addDropdown(
			teleportTab, "Destination", "Verified locations: Training Spot comes from the spy log, stands from the Interact log.",
			"Destination", GameData.DestinationOrder or {"Training Spot"}, "Training Spot"
		)
		teleportTab:CreateButton({
			Name = "Move To Selected", Description = "Submits a manual movement job to the selected destination.", Interact = "Move",
			Callback = function()
				if not debounced("move_selected", 1) then
					return
				end
				if FarmState.flags.LineGlowLock then
					notifyThrottled("locked_move", "Teleport", "Movement is locked by Line Glow Lock", 5)
					return
				end
				local name = FarmState.selections.Destination
				local position = destinationPosition(name)
				if not position then
					notifyThrottled("missing_destination", "Teleport", "Destination not found: " .. tostring(name), 4)
					return
				end
				submitJob({
					owner = "MoveToSelected", priority = PriorityManual, keepPosition = true, targetKey = name,
					timeout = FarmState.numbers.MoveTimeout * 2 + PostMoveDelay * 3 + 5,
					run = function(alive)
						MovementEngine.moveTo(position, {alive = alive})
					end,
				})
			end,
		})
		teleportTab:CreateButton({
			Name = "Cancel Movement", Description = "Cancels only manual click and selected-destination movement.", Interact = "Cancel",
			Callback = function()
				removeJobsOf("ManualClick")
				removeJobsOf("MoveToSelected")
				cancelTween()
				hideMarker()
			end,
		})

		local utilsTab = createTab("Utils", "Safety and helpers")
		utilsTab:CreateSection({Name = "Control", Description = "Global switches"})
		utilsTab:CreateButton({
			Name = "Stop All Automation", Description = "Turns every automation off, clears the job queue and restarts all loops.", Interact = "Stop",
			Callback = function()
				if debounced("stop_all", 1) then
					stopAll()
				end
			end,
		})
		utilsTab:CreateButton({
			Name = "Refresh Data", Description = "Requests a fresh Data packet with the verified Sync action.", Interact = "Sync",
			Callback = function()
				if not debounced("refresh_data", 2) then
					return
				end
				submitJob({
					owner = "RefreshData", priority = PriorityManual, keepPosition = true,
					run = function()
						RemoteGate.callWait("Sync")
					end,
				})
			end,
		})
		addToggle(utilsTab, "Anti AFK", "Sends a virtual click when Roblox reports idle. Needs VirtualUser from the executor.", "AntiAfk", false)

		local experimentalTab = createTab("Experimental", "Partially verified or risky features")
		experimentalTab:CreateSection({Name = "Warning", Description = "These may desync or be rejected by the server"})
		addToggle(experimentalTab, "Auto Bubble Boost", "Fires Bubble5 while training and the Bubble5 button is visible. Spy log only, call site not in the files.", "AutoBubble", true)
		addToggle(experimentalTab, "Walk Speed Override", "Applies the slider value through the character controller. The game may reset or flag it.", "WalkSpeedOverride", false)
		addSlider(experimentalTab, "Walk Speed Value", "Target WalkSpeed while the override is on.", "WalkSpeedValue", {16, 100}, 1, "")
		addSlider(experimentalTab, "Bubble Delay", "Seconds between Bubble5 attempts.", "BubbleDelay", {3, 60}, 1, "s")
		addDropdown(
			experimentalTab, "Minimum Rarity", "Sell Below Rarity sells unplaced animals ranked lower than this, by the game's rarity order.",
			"MinRarity", GameData.RarityOrder or RarityOrderList, RarityOrderList[1]
		)
		experimentalTab:CreateButton({
			Name = "Sell Below Rarity", Description = "Sells unplaced, unlocked animals below the minimum rarity. The Sell call site is in SellChat; the server may require a held animal.",
			Interact = "Sell",
			Callback = function()
				if not debounced("sell_below", 2) then
					return
				end
				Gui:ConfirmationAction({
					Title = "Sell Below Rarity", Message = "Sell unplaced animals below " .. FarmState.selections.MinRarity .. "?",
					ConfirmText = "Sell", CancelText = "Cancel",
					OnConfirm = function()
						submitJob({owner = "SellBelowRarity", priority = PriorityManual, keepPosition = true, run = sellBelowRarityJob})
					end,
				})
			end,
		})
		experimentalTab:CreateButton({
			Name = "Sell All Animals", Description = "Fires SellAll. This sells animals and cannot be undone.", Interact = "Sell All",
			Callback = function()
				if not debounced("sell_all", 2) then
					return
				end
				Gui:ConfirmationAction({
					Title = "Sell All", Message = "Sell every sellable animal?", ConfirmText = "Sell All", CancelText = "Cancel",
					OnConfirm = function()
						submitJob({
							owner = "SellAll", priority = PriorityManual, keepPosition = true,
							run = function()
								RemoteGate.callWait("SellAll")
							end,
						})
					end,
				})
			end,
		})
	end

	local function runSetup(label, setupFunction)
		local ok, errorMessage = pcall(setupFunction)
		if not ok then
			pcall(function()
				Gui:Notify({Title = "Setup Error: " .. label, Content = tostring(errorMessage), Duration = 6})
			end)
		end
		return ok
	end

	runSetup("GameData", setupGameData)
	runSetup("Interface", buildInterface)
	runSetup("Input", startInput)
	runSetup("Loops", startAllLoops)
	task.spawn(function()
		runSetup("Remotes", resolveRemotes)
		runSetup("Leaderstats", function()
			LocalPlayer:WaitForChild("leaderstats", 20)
			rebuildStatListeners()
		end)
	end)

	return Handle
end

return Framework