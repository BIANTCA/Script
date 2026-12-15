local Framework = {}

function Framework.AddScript(Window, Gui)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

local connections = {}
local generation = {}
local automationToggles = {}
local lastFired = {}
local actionStamp = {}
local notifyStamp = {}
local idleConn
local unloaded = false
local statsDirty = true
local statConnections = {}
local boundStatsFolder

local GameData = {}
GameData.Rarities = {{id="common",name="Common",announce=false},{id="rare",name="Uncommon",announce=false},{id="epic",name="Rare",announce=false},{id="legendary",name="Epic",announce=true},{id="mythic",name="Legendary",announce=true},{id="secret",name="Mythic",announce=true},{id="exotic",name="Exotic",announce=true},{id="extinct",name="Secret",announce=true},{id="eternal",name="Ancient",announce=true},{id="celestial",name="Extinct",announce=true},{id="solar",name="Eternal",announce=true},{id="inferno",name="Celestial",announce=true},{id="molten",name="Solar",announce=true},{id="magma",name="Inferno",announce=true},{id="primal",name="Magma",announce=true},{id="nova",name="Primal",announce=true},{id="void",name="Nova",announce=true},{id="astral",name="Void",announce=true},{id="galactic",name="Astral",announce=true},{id="quantum",name="Galactic",announce=true},{id="infinity",name="Quantum",announce=true},{id="carbon",name="Infinity",announce=true},{id="chrome",name="Chrome",announce=true},{id="neon",name="Neon",announce=true},{id="cyber",name="Cyber",announce=true},{id="plasma",name="Plasma",announce=true},{id="virus",name="Virus",announce=true},{id="corrupted",name="Corrupted",announce=true},{id="nightmare",name="Nightmare",announce=true},{id="chaos",name="Chaos",announce=true},{id="doomsday",name="Doomsday",announce=true}}
GameData.Blades = {{id="pocket_knife",name="Pocket Knife",rarity="common",power=1,price=0,world=1,slot=1},{id="lucky_knife",name="Lucky Knife",rarity="rare",power=2.55,price=150,robux=4,productId=3738051491,world=1,slot=2},{id="sun_sickle",name="Sun Sickle",rarity="epic",power=8.3,price=18000,robux=6,productId=3738077502,world=1,slot=3},{id="garden_shears",name="Garden Shears",rarity="epic",power=29.8,price=630000,robux=9,productId=3738077711,world=1,slot=4},{id="scythe",name="Scythe",rarity="legendary",power=110.5,price=47000000,robux=19,productId=3738077734,world=1,slot=5},{id="machete",name="Machete",rarity="legendary",power=467.5,price=120000000,robux=29,productId=3738077760,world=1,slot=6},{id="lumber_axe",name="Lumber Axe",rarity="mythic",power=6700,price=590000000,robux=49,productId=3738077841,world=1,slot=7},{id="chainsaw",name="Chainsaw",rarity="mythic",power=97000,price=9600000000,robux=79,productId=3738078007,world=1,slot=8},{id="hedge_trimmer",name="Hedge Trimmer",rarity="secret",power=1400000,price=12000000000,robux=99,productId=3738078026,world=1,slot=9},{id="brush_cutter",name="Brush Cutter",rarity="secret",power=20000000,price=15000000000,robux=149,productId=3738078034,world=1,slot=10},{id="twin_katanas",name="Twin Katanas",rarity="exotic",power=290000000,price=18000000000,robux=199,productId=3738078050,world=1,slot=11},{id="buzzsaw_core",name="Buzzsaw Core",rarity="exotic",power=4200000000,price=22000000000,robux=249,productId=3738078058,world=1,slot=12},{id="solar_reaper",name="Solar Reaper",rarity="extinct",power=61000000000,price=27000000000,robux=399,productId=3738078075,world=1,slot=13},{id="star_harvester",name="Star Harvester",rarity="extinct",power=880000000000,price=33000000000,robux=599,productId=3738078094,world=1,slot=14},{id="nova_cutter",name="Nova Cutter",rarity="eternal",power=13000000000000,price=40000000000,robux=899,productId=3738078106,world=1,slot=15},{id="world_cutter",name="World Cutter",rarity="infinity",power=183600000000000,price=49000000000,robux=1199,productId=3738078282,world=1,slot=16},{id="bone_shiv",name="Bone Shiv",productId=3741057954,rarity="secret",power=400000000000000,price=60000000000,robux=99,world=2,slot=1},{id="flint_dagger",name="Flint Dagger",productId=3741057958,rarity="exotic",power=820000000000000,price=210000000000,robux=119,world=2,slot=2},{id="cactus_sickle",name="Cactus Sickle",productId=3741057960,rarity="extinct",power=1700000000000000,price=280000000000,robux=139,world=2,slot=3},{id="tusk_machete",name="Tusk Machete",productId=3741057966,rarity="eternal",power=3400000000000000,price=340000000000,robux=169,world=2,slot=4},{id="dune_scimitar",name="Dune Scimitar",productId=3741057973,rarity="celestial",power=7000000000000000,price=410000000000,robux=199,world=2,slot=5},{id="mesa_cleaver",name="Mesa Cleaver",productId=3741057979,rarity="solar",power=1.4e+16,price=570000000000,robux=229,world=2,slot=6},{id="scorpion_sting",name="Scorpion Sting",productId=3741057981,rarity="inferno",power=2.9e+16,price=1100000000000,robux=279,world=2,slot=7},{id="ember_axe",name="Ember Axe",productId=3741057986,rarity="molten",power=5.9e+16,price=1500000000000,robux=329,world=2,slot=8},{id="rhino_glaive",name="Rhino Glaive",productId=3741058035,rarity="magma",power=1.2e+17,price=1900000000000,robux=399,world=2,slot=9},{id="totem_blade",name="Totem Blade",productId=3741058044,rarity="primal",power=2.5e+17,price=2300000000000,robux=469,world=2,slot=10},{id="vulture_scythe",name="Vulture Scythe",productId=3741058054,rarity="nova",power=5.1e+17,price=3800000000000,robux=549,world=2,slot=11},{id="pride_fang",name="Pride Fang",productId=3741058062,rarity="void",power=1e+18,price=6400000000000,robux=649,world=2,slot=12},{id="sandstorm_saw",name="Sandstorm Saw",productId=3741058067,rarity="astral",power=2.1e+18,price=8700000000000,robux=779,world=2,slot=13},{id="wildfire_reaper",name="Wildfire Reaper",productId=3741058075,rarity="galactic",power=4.3e+18,price=11000000000000,robux=899,world=2,slot=14},{id="mirage_katana",name="Mirage Katana",productId=3741058082,rarity="quantum",power=8.8e+18,price=13000000000000,robux=1099,world=2,slot=15},{id="sunbreaker",name="Sunbreaker",productId=3741058090,rarity="infinity",power=1.8e+19,price=21000000000000,robux=1299,world=2,slot=16},{id="moss_cleaver",name="Moss Cleaver",rarity="carbon",power=4e+19,price=45000000000000,robux=149,productId=3741058163,world=3,slot=1},{id="rail_saw",name="Rail Saw",rarity="carbon",power=8.2e+19,price=680000000000000,robux=179,productId=3741058170,world=3,slot=2},{id="neon_edge",name="Neon Edge",rarity="chrome",power=1.7e+20,price=1400000000000000,robux=219,productId=3741058180,world=3,slot=3},{id="anchor_reaper",name="Anchor Reaper",rarity="chrome",power=3.4e+20,price=2300000000000000,robux=259,productId=3741058186,world=3,slot=4},{id="skyline_blade",name="Skyline Blade",rarity="neon",power=7e+20,price=4600000000000000,robux=319,productId=3741058194,world=3,slot=5},{id="pipe_machete",name="Pipe Machete",productId=3741058206,rarity="neon",power=1.4e+21,price=8000000000000000,robux=379,world=3,slot=6},{id="graffiti_katana",name="Graffiti Katana",productId=3741058215,rarity="cyber",power=2.9e+21,price=9800000000000000,robux=459,world=3,slot=7},{id="stoplight_scythe",name="Stoplight Scythe",productId=3741058222,rarity="cyber",power=5.9e+21,price=1.2e+16,robux=559,world=3,slot=8},{id="crane_cleaver",name="Crane Cleaver",productId=3741058280,rarity="plasma",power=1.2e+22,price=2.3e+16,robux=669,world=3,slot=9},{id="rooftop_glaive",name="Rooftop Glaive",productId=3741058285,rarity="plasma",power=2.5e+22,price=3.9e+16,robux=799,world=3,slot=10},{id="hologram_blade",name="Hologram Blade",productId=3741058292,rarity="virus",power=5.1e+22,price=5e+16,robux=999,world=3,slot=11},{id="billboard_blade",name="Billboard Blade",productId=3741058295,rarity="virus",power=1e+23,price=7.3e+16,robux=1199,world=3,slot=12},{id="rootbreaker",name="Rootbreaker",productId=3741058298,rarity="corrupted",power=2.1e+23,price=1.4e+17,robux=1399,world=3,slot=13},{id="radio_reaper",name="Radio Reaper",productId=3741058303,rarity="nightmare",power=4.3e+23,price=2.1e+17,robux=1699,world=3,slot=14},{id="plasma_vine",name="Plasma Vine",productId=3741058310,rarity="chaos",power=8.8e+23,price=2.6e+17,robux=1999,world=3,slot=15},{id="neon_overlord",name="Neon Overlord",productId=3741058315,rarity="doomsday",power=1.8e+24,price=3.2e+17,robux=2499,world=3,slot=16},{id="thorn_katana",name="Thorn Katana",rarity="exotic",exclusive=true,bestPercent=125,robux=149,productId=3738081514},{id="seraph_scythe",name="Seraph Scythe",rarity="exotic",exclusive=true,bestPercent=175,robux=359,productId=3738081530},{id="reapers_scythe",name="Reaper's Scythe",rarity="exotic",exclusive=true,bestPercent=250,robux=1099,productId=3738081555}}
GameData.Upgrades = {{id="range",name="Range",productIdR19=3738414225,productIdR79=3738414351,effect="range",unit="percent",levels={{value=0,price=0},{value=0.075,price=5000,robux=19},{value=0.15,price=13000,robux=19},{value=0.225,price=33000,robux=19},{value=0.3,price=89000,robux=19},{value=0.375,price=250000,robux=19},{value=0.45,price=710000,robux=19},{value=0.525,price=2100000,robux=19},{value=0.6,price=6300000,robux=19},{value=0.675,price=20000000,robux=19},{value=0.75,price=64000000,robux=19},{value=0.825,price=210000000,robux=79},{value=0.9,price=730000000,robux=79},{value=0.975,price=2600000000,robux=79},{value=1.05,price=9300000000,robux=79},{value=1.125,price=35000000000,robux=79},{value=1.2,price=140000000000,robux=79},{value=1.275,price=540000000000,robux=79},{value=1.35,price=2200000000000,robux=79},{value=1.425,price=9400000000000,robux=79},{value=1.5,price=41000000000000,robux=79},{value=1.575,price=180000000000000,robux=79},{value=1.65,price=850000000000000,robux=79},{value=1.725,price=4100000000000000,robux=79},{value=1.8,price=2e+16,robux=79},{value=1.875,price=1e+17,robux=79},{value=1.95,price=5.3e+17,robux=79},{value=2.025,price=2.9e+18,robux=79},{value=2.1,price=1.6e+19,robux=79},{value=2.175,price=9.1e+19,robux=79},{value=2.25,price=5.3e+20,robux=79}}},{id="agility",name="Agility",productIdR19=3738414361,productIdR39=3738414372,productIdR79=3738414380,effect="agility",unit="percent",levels={{value=0,price=0},{value=0.1,price=12500,robux=19},{value=0.2,price=32000,robux=19},{value=0.3,price=85000,robux=19},{value=0.4,price=240000,robux=19},{value=0.5,price=690000,robux=19},{value=0.6,price=2100000,robux=19},{value=0.7,price=6700000,robux=39},{value=0.8,price=22000000,robux=39},{value=0.9,price=77000000,robux=39},{value=1,price=280000000,robux=39},{value=1.1,price=1100000000,robux=39},{value=1.2,price=4200000000,robux=79},{value=1.3,price=18000000000,robux=79},{value=1.4,price=77000000000,robux=79},{value=1.5,price=350000000000,robux=79},{value=1.6,price=1700000000000,robux=79},{value=1.7,price=8200000000000,robux=79},{value=1.8,price=43000000000000,robux=79},{value=1.9,price=230000000000000,robux=79},{value=2,price=1300000000000000,robux=79},{value=2.1,price=7800000000000000,robux=79},{value=2.2,price=4.8e+16,robux=79},{value=2.3,price=3.1e+17,robux=79},{value=2.4,price=2.1e+18,robux=79},{value=2.5,price=1.5e+19,robux=79},{value=2.6,price=1.1e+20,robux=79},{value=2.7,price=8.6e+20,robux=79},{value=2.8,price=7e+21,robux=79},{value=2.9,price=5.9e+22,robux=79},{value=3,price=5.2e+23,robux=79}}},{id="bag",name="Bag",productIdR39=3738414474,productIdR79=3738414487,effect="bag",unit="count",levels={{value=3,price=0},{value=4,price=16000,robux=39},{value=5,price=42000,robux=39},{value=6,price=110000,robux=39},{value=7,price=310000,robux=39},{value=8,price=880000,robux=39},{value=9,price=2600000,robux=79},{value=10,price=7700000,robux=79},{value=11,price=23000000,robux=79},{value=12,price=73000000,robux=79},{value=13,price=230000000,robux=79},{value=14,price=770000000,robux=79},{value=15,price=2600000000,robux=79},{value=16,price=8900000000,robux=79},{value=17,price=32000000000,robux=79},{value=18,price=110000000000,robux=79},{value=19,price=430000000000,robux=79},{value=20,price=1600000000000,robux=79},{value=21,price=6400000000000,robux=79},{value=22,price=26000000000000,robux=79},{value=23,price=100000000000000,robux=79},{value=24,price=440000000000000,robux=79},{value=25,price=1900000000000000,robux=79},{value=26,price=8400000000000000,robux=79},{value=27,price=3.8e+16,robux=79},{value=28,price=1.8e+17,robux=79},{value=29,price=8.5e+17,robux=79},{value=30,price=4.1e+18,robux=79},{value=31,price=2.1e+19,robux=79},{value=32,price=1.1e+20,robux=79},{value=33,price=5.6e+20,robux=79}}},{id="speed",name="Speed",productIdR5=3738414498,productIdR9=3738414514,productIdR19=3738414528,effect="speed",unit="count",levels={{value=20,price=0},{value=21,price=150,robux=5},{value=22,price=280,robux=5},{value=23,price=520,robux=5},{value=24,price=990,robux=5},{value=25,price=1900,robux=5},{value=26,price=3700,robux=5},{value=27,price=7200,robux=5},{value=28,price=14000,robux=5},{value=29,price=28000,robux=5},{value=30,price=57000,robux=5},{value=31,price=120000,robux=9},{value=32,price=240000,robux=9},{value=33,price=490000,robux=9},{value=34,price=1000000,robux=9},{value=35,price=2200000,robux=9},{value=36,price=4600000,robux=9},{value=37,price=9900000,robux=9},{value=38,price=22000000,robux=9},{value=39,price=47000000,robux=9},{value=40,price=100000000,robux=19},{value=41,price=230000000,robux=19},{value=42,price=530000000,robux=19},{value=43,price=1200000000,robux=19},{value=44,price=2800000000,robux=19},{value=45,price=6500000000,robux=19},{value=46,price=15000000000,robux=19},{value=47,price=36000000000,robux=19},{value=48,price=86000000000,robux=19},{value=49,price=210000000000,robux=19},{value=50,price=500000000000,robux=19},{value=51,price=1200000000000,robux=19},{value=52,price=3100000000000,robux=19},{value=53,price=7700000000000,robux=19},{value=54,price=20000000000000,robux=19},{value=55,price=50000000000000,robux=19},{value=56,price=130000000000000,robux=19},{value=57,price=340000000000000,robux=19},{value=58,price=890000000000000,robux=19},{value=59,price=2400000000000000,robux=19},{value=60,price=6300000000000000,robux=19},{value=61,price=1.7e+16,robux=19},{value=62,price=4.7e+16,robux=19},{value=63,price=1.3e+17,robux=19},{value=64,price=3.6e+17,robux=19},{value=65,price=1e+18,robux=19},{value=66,price=2.9e+18,robux=19},{value=67,price=8.3e+18,robux=19},{value=68,price=2.4e+19,robux=19},{value=69,price=7.1e+19,robux=19},{value=70,price=2.1e+20,robux=19}}},{id="magnet",name="Magnet",productIdR29=3738414541,effect="magnet",unit="percent",levels={{value=0,price=0},{value=0.125,price=150000000000,robux=29},{value=0.25,price=450000000000,robux=29},{value=0.375,price=1350000000000,robux=29},{value=0.5,price=4050000000000,robux=29},{value=0.625,price=12200000000000,robux=29},{value=0.75,price=36400000000000,robux=29},{value=0.875,price=109000000000000,robux=29},{value=1,price=328000000000000,robux=29},{value=1.125,price=720000000000000,robux=29},{value=1.25,price=1600000000000000,robux=29},{value=1.375,price=3500000000000000,robux=29},{value=1.5,price=7700000000000000,robux=29},{value=1.625,price=1.7e+16,robux=29},{value=1.75,price=3.7e+16,robux=29},{value=1.875,price=8.2e+16,robux=29},{value=2,price=1.8e+17,robux=29}}},{id="edge",name="Edge",effect="power",unit="percent",world=2,levels={{value=0,price=0},{value=0.01,price=580000000},{value=0.02,price=960000000},{value=0.03,price=1600000000},{value=0.04,price=2700000000},{value=0.05,price=4400000000},{value=0.06,price=7300000000},{value=0.07,price=12000000000},{value=0.08,price=20000000000},{value=0.09,price=34000000000},{value=0.1,price=56000000000},{value=0.11,price=93000000000},{value=0.12,price=160000000000},{value=0.13,price=2000000000000},{value=0.14,price=4200000000000},{value=0.15,price=9000000000000},{value=0.16,price=19000000000000},{value=0.17,price=41000000000000},{value=0.18,price=87000000000000},{value=0.19,price=190000000000000},{value=0.2,price=400000000000000},{value=0.21,price=840000000000000},{value=0.22,price=1800000000000000},{value=0.23,price=3800000000000000},{value=0.24,price=8200000000000000}}},{id="fortune",name="Fortune",effect="money",unit="percent",world=2,levels={{value=0,price=0},{value=0.01,price=740000000},{value=0.02,price=1200000000},{value=0.03,price=2100000000},{value=0.04,price=3400000000},{value=0.05,price=5700000000},{value=0.06,price=9500000000},{value=0.07,price=16000000000},{value=0.08,price=26000000000},{value=0.09,price=44000000000},{value=0.1,price=72000000000},{value=0.11,price=120000000000},{value=0.12,price=200000000000},{value=0.13,price=2900000000000},{value=0.14,price=6200000000000},{value=0.15,price=13000000000000},{value=0.16,price=28000000000000},{value=0.17,price=60000000000000},{value=0.18,price=130000000000000},{value=0.19,price=270000000000000},{value=0.2,price=580000000000000},{value=0.21,price=1200000000000000},{value=0.22,price=2600000000000000},{value=0.23,price=5600000000000000},{value=0.24,price=1.2e+16}}}}
GameData.Auras = {{id="white",name="White",rarity="common",power=1.2,price=9600},{id="green",name="Green",rarity="rare",power=1.4,price=48000,robux=39,productId=3738078366},{id="blue",name="Blue",rarity="epic",power=1.6,price=340000,robux=59,productId=3738078383},{id="purple",name="Purple",rarity="legendary",power=1.8,price=3400000,robux=89,productId=3738078398},{id="pink",name="Pink",rarity="mythic",power=3,price=48000000,robux=129,productId=3738078413},{id="red",name="Red",rarity="secret",power=3.5,price=950000000,robux=189,productId=3738080208},{id="black",name="Black",rarity="exotic",power=5,price=26000000000,robux=279,productId=3738080235},{id="golden",name="Golden",rarity="extinct",power=7,price=1000000000000,robux=399,productId=3738080248},{id="crimson",name="Crimson",rarity="primal",power=8,robux=600,productId=3738080272},{id="moss",name="Moss",rarity="eternal",power=4,price=2500000000,robux=99,productId=3741956909,world=2},{id="jade",name="Jade",rarity="celestial",power=4.5,price=10000000000,robux=129,productId=3741957012,world=2},{id="amber",name="Amber",rarity="solar",power=5.5,price=35000000000,robux=179,productId=3741957023,world=2},{id="frost",name="Frost",rarity="inferno",power=6,price=80000000000,robux=229,productId=3741957033,world=2},{id="storm",name="Storm",rarity="molten",power=6.5,price=200000000000,robux=279,productId=3741957194,world=2},{id="sunfire",name="Sunfire",rarity="magma",power=7.5,price=3000000000000,robux=349,productId=3741957046,world=2},{id="nebula",name="Nebula",rarity="void",power=8.5,price=15000000000000,robux=449,productId=3741957055,world=2},{id="neon",name="Neon",rarity="neon",power=9.5,price=60000000000000,robux=199,productId=3741957069,world=3},{id="plasma",name="Plasma",rarity="plasma",power=10.5,price=100000000000000,robux=249,productId=3741957081,world=3},{id="quantum",name="Quantum",rarity="virus",power=11.5,price=400000000000000,robux=299,productId=3741957093,world=3},{id="astral",name="Astral",rarity="corrupted",power=13,price=1500000000000000,robux=379,productId=3741957103,world=3},{id="cosmic",name="Cosmic",rarity="chaos",power=14.5,price=1e+16,robux=479,productId=3741957114,world=3},{id="divine",name="Divine",rarity="doomsday",power=16,price=2.2e+16,robux=599,productId=3741957125,world=3}}
GameData.Balls = {{id="seed_ball",name="Stone Ball",order=1,world=1,level=2,price=0,free=true},{id="leaf_ball",name="Leaf Ball",order=2,world=1,level=2.3,price=2000,robux=9,productId=3742121584},{id="bloom_ball",name="Lime Ball",order=3,world=1,level=2.6,price=20000,robux=19,productId=3742121658},{id="clover_ball",name="Clover Ball",order=4,world=1,level=3,price=500000,robux=29,productId=3742121662},{id="thorn_ball",name="Emerald Ball",order=5,world=1,level=3.3,price=15000000,robux=49,productId=3742121664},{id="lotus_ball",name="Lagoon Ball",order=6,world=1,level=3.6,price=75000000,robux=69,productId=3742121666},{id="bamboo_ball",name="Sky Ball",order=7,world=1,level=4,price=200000000,robux=89,productId=3742121669},{id="oak_ball",name="Ocean Ball",order=8,world=1,level=4.3,price=400000000,robux=119,productId=3742121771},{id="elder_ball",name="Sapphire Ball",order=9,world=1,level=4.6,price=750000000,robux=149,productId=3742121774},{id="amber_ball",name="Twilight Ball",order=10,world=2,level=5,price=400000000,robux=79,productId=3742121777},{id="quartz_ball",name="Amethyst Ball",order=11,world=2,level=5.5,price=1500000000,robux=99,productId=3742121778},{id="prism_ball",name="Orchid Ball",order=12,world=2,level=6,price=4000000000,robux=129,productId=3742121783},{id="crystal_ball",name="Topaz Ball",order=13,world=2,level=6.5,price=12000000000,robux=159,productId=3742121891},{id="frost_ball",name="Sunset Ball",order=14,world=2,level=7,price=30000000000,robux=199,productId=3742121898},{id="thunder_ball",name="Ember Ball",order=15,world=2,level=7.6,price=90000000000,robux=249,productId=3742121901},{id="tempest_ball",name="Ruby Ball",order=16,world=2,level=8.4,price=250000000000,robux=299,productId=3742121906},{id="star_ball",name="Star Ball",order=17,world=3,level=10,price=2000000000000,robux=129,productId=3742121911},{id="comet_ball",name="Comet Ball",order=18,world=3,level=10.8,price=12000000000000,robux=169,productId=3742122033},{id="eclipse_ball",name="Eclipse Ball",order=19,world=3,level=11.6,price=50000000000000,robux=219,productId=3742122037},{id="galaxy_ball",name="Galaxy Ball",order=20,world=3,level=12.4,price=250000000000000,robux=279,productId=3742122040},{id="halo_ball",name="Halo Ball",order=21,world=3,level=13.2,price=750000000000000,robux=349,productId=3742122044},{id="genesis_ball",name="Genesis Ball",order=22,world=3,level=14,price=1500000000000000,robux=449,productId=3742122046}}
GameData.Plants = {{id="tall_grass",name="Tall Grass"},{id="giant_clover",name="Giant Clover"},{id="blossom_bush",name="Blossom Bush"},{id="lavender_bramble",name="Lavender Bramble"},{id="bamboo",name="Bamboo"},{id="sunflower",name="Sunflower"},{id="crimson_vine",name="Crimson Vine"},{id="giant_mushroom",name="Swamp Vine"},{id="cactus",name="Cactus"},{id="mangrove_root",name="Mangrove Root"},{id="giant_fern",name="Twisted Root"},{id="black_thorn",name="Black Thorn"},{id="crystal_root",name="Crystal Root"},{id="ancient_vine",name="Ancient Vine"},{id="world_tree_root",name="World Tree Root"},{id="moss_carpet",name="Moss Carpet"},{id="subway_vine",name="Subway Vine"},{id="glow_fern",name="Glow Fern"},{id="rust_bramble",name="Rust Bramble"},{id="tower_root",name="Tower Root"}}
GameData.Zones = {{id="green_meadow",name="Green Meadow",perZone=13,shadowFrom="rare",shadowChance=0.5,world="wildgrass_valley",plant="tall_grass",luck=1,recommended=1,rarities={{id="common",weight=92},{id="rare",weight=8}}},{id="green_meadow_2",name="Green Meadow II",perZone=13,shadowFrom="rare",shadowChance=0.5,world="wildgrass_valley",plant="tall_grass",luck=2.4000000000000004,recommended=100,legacyRecommended=25,rarities={{id="common",weight=70},{id="rare",weight=27},{id="epic",weight=3}}},{id="clover_fields",name="Clover Fields",perZone=13,shadowFrom="rare",shadowChance=0.1,world="wildgrass_valley",plant="giant_clover",luck=6,recommended=2300,clearZoneRobux=49,clearZoneProductId=3738081649,legacyRecommended=800,rarities={{id="common",weight=30},{id="rare",weight=60},{id="epic",weight=10}}},{id="clover_fields_2",name="Clover Fields II",perZone=13,shadowFrom="rare",shadowChance=0,world="wildgrass_valley",plant="giant_clover",luck=12,recommended=1200000,clearZoneRobux=49,clearZoneProductId=3738081649,legacyRecommended=26000,rarities={{id="rare",weight=80},{id="epic",weight=20}}},{id="blossom_thicket",name="Blossom Thicket",perZone=13,shadowFrom="epic",shadowChance=0.13,world="wildgrass_valley",plant="blossom_bush",luck=25,recommended=150000000,clearZoneRobux=59,clearZoneProductId=3738081672,legacyRecommended=520000,rarities={{id="epic",weight=97},{id="legendary",weight=3}}},{id="blossom_thicket_2",name="Blossom Thicket II",perZone=13,shadowFrom="epic",shadowChance=0.04,world="wildgrass_valley",plant="blossom_bush",luck=50,recommended=19000000000,clearZoneRobux=59,clearZoneProductId=3738081672,legacyRecommended=2500000,rarities={{id="epic",weight=88},{id="legendary",weight=12}}},{id="lavender_brush",name="Lavender Brush",perZone=13,world="wildgrass_valley",plant="lavender_bramble",luck=100,recommended=2700000000000,clearZoneRobux=69,clearZoneProductId=3738081693,legacyRecommended=780000000,rarities={{id="epic",weight=76},{id="legendary",weight=24}}},{id="lavender_brush_2",name="Lavender Brush II",perZone=13,world="wildgrass_valley",plant="lavender_bramble",luck=170,recommended=410000000000000,clearZoneRobux=69,clearZoneProductId=3738081693,legacyRecommended=13000000000,rarities={{id="epic",weight=62},{id="legendary",weight=38}}},{id="bamboo_grove",name="Bamboo Grove",perZone=11,world="wildgrass_valley",plant="bamboo",luck=300,recommended=6.5e+16,clearZoneRobux=79,clearZoneProductId=3738082164,legacyRecommended=140000000000,rarities={{id="legendary",weight=82},{id="mythic",weight=18}}},{id="bamboo_grove_2",name="Bamboo Grove II",perZone=11,world="wildgrass_valley",plant="bamboo",luck=490,recommended=1.1e+19,clearZoneRobux=79,clearZoneProductId=3738082164,legacyRecommended=810000000000,rarities={{id="legendary",weight=72},{id="mythic",weight=28}}},{id="sunflower_plains",name="Sunflower Plains",perZone=11,world="scorched_savanna",plant="sunflower",luck=800,recommended=1.1e+21,clearZoneRobux=89,clearZoneProductId=3738082187,legacyRecommended=6700000000000,rarities={{id="mythic",weight=97},{id="secret",weight=3}}},{id="crimson_jungle",name="Crimson Jungle",perZone=11,world="scorched_savanna",plant="crimson_vine",luck=2000,recommended=4.4e+22,clearZoneRobux=89,clearZoneProductId=3738082205,legacyRecommended=71000000000000,rarities={{id="mythic",weight=77},{id="secret",weight=23}}},{id="mushroom_marsh",name="Vine Swamp",perZone=11,world="scorched_savanna",plant="giant_mushroom",luck=6000,recommended=5.3e+23,clearZoneRobux=99,clearZoneProductId=3738082224,legacyRecommended=770000000000000,rarities={{id="mythic",weight=70},{id="secret",weight=30}}},{id="cactus_canyon",name="Cactus Canyon",perZone=11,world="scorched_savanna",plant="cactus",luck=15000,recommended=3.2e+24,clearZoneRobux=99,clearZoneProductId=3738082239,legacyRecommended=2.1e+16,rarities={{id="secret",weight=93},{id="exotic",weight=7}}},{id="mangrove_maze",name="Mangrove Maze",perZone=8,world="scorched_savanna",plant="mangrove_root",luck=40000,recommended=1.4e+25,clearZoneRobux=119,clearZoneProductId=3738082265,legacyRecommended=8.5e+16,rarities={{id="secret",weight=71},{id="exotic",weight=29}}},{id="giant_ferns",name="Twisted Roots",perZone=8,world="scorched_savanna",plant="giant_fern",luck=150000,recommended=6e+25,clearZoneRobux=119,clearZoneProductId=3738082290,legacyRecommended=2.9e+17,rarities={{id="secret",weight=66},{id="exotic",weight=34}}},{id="thorn_wall",name="Thorn Wall",perZone=8,world="scorched_savanna",plant="black_thorn",luck=300000,recommended=2.4e+26,clearZoneRobux=129,clearZoneProductId=3738082304,legacyRecommended=2e+18,rarities={{id="exotic",weight=88},{id="extinct",weight=12}}},{id="crystal_roots",name="Crystal Roots",perZone=8,world="scorched_savanna",plant="crystal_root",luck=1000000,recommended=9.6e+26,clearZoneRobux=129,clearZoneProductId=3738082323,legacyRecommended=7.5e+18,rarities={{id="exotic",weight=75},{id="extinct",weight=25}}},{id="ancient_canopy",name="Ancient Canopy",perZone=7,world="scorched_savanna",plant="ancient_vine",luck=2500000,recommended=3.8e+27,clearZoneRobux=149,clearZoneProductId=3738082333,legacyRecommended=1.6e+19,rarities={{id="exotic",weight=62},{id="extinct",weight=38}}},{id="world_tree_gate",name="World Tree Gate",perZone=7,world="scorched_savanna",plant="world_tree_root",luck=4000000,recommended=1.5e+28,clearZoneRobux=149,clearZoneProductId=3738082342,legacyRecommended=6.5e+19,rarities={{id="extinct",weight=82},{id="eternal",weight=18}}},{id="mossy_streets",name="Mossy Streets",perZone=5,world="overgrown_city",plant="moss_carpet",luck=7000000,recommended=6.1e+28,clearZoneRobux=169,clearZoneProductId=3741058410,rarities={{id="celestial",weight=80},{id="solar",weight=20}}},{id="mossy_streets_2",name="Mossy Streets II",perZone=5,world="overgrown_city",plant="moss_carpet",luck=12000000,recommended=2.5e+29,clearZoneRobux=169,clearZoneProductId=3741058418,rarities={{id="celestial",weight=62},{id="solar",weight=38}}},{id="subway_jungle",name="Subway Jungle",perZone=5,world="overgrown_city",plant="subway_vine",luck=20000000,recommended=1e+30,clearZoneRobux=179,clearZoneProductId=3741058424,rarities={{id="solar",weight=80},{id="inferno",weight=20}}},{id="subway_jungle_2",name="Subway Jungle II",perZone=5,world="overgrown_city",plant="subway_vine",luck=35000000,recommended=4.1e+30,clearZoneRobux=179,clearZoneProductId=3741058429,rarities={{id="solar",weight=62},{id="inferno",weight=38}}},{id="billboard_square",name="Billboard Square",perZone=4,world="overgrown_city",plant="glow_fern",luck=60000000,recommended=1.7e+31,clearZoneRobux=199,clearZoneProductId=3741058436,rarities={{id="inferno",weight=80},{id="molten",weight=20}}},{id="billboard_square_2",name="Billboard Square II",perZone=4,world="overgrown_city",plant="glow_fern",luck=100000000,recommended=7.3e+31,clearZoneRobux=199,clearZoneProductId=3741058439,rarities={{id="inferno",weight=62},{id="molten",weight=38}}},{id="rust_docks",name="Rust Docks",perZone=4,world="overgrown_city",plant="rust_bramble",luck=170000000,recommended=3.1e+32,clearZoneRobux=229,clearZoneProductId=3741058442,rarities={{id="molten",weight=80},{id="magma",weight=20}}},{id="rust_docks_2",name="Rust Docks II",perZone=4,world="overgrown_city",plant="rust_bramble",luck=300000000,recommended=1.3e+33,clearZoneRobux=229,clearZoneProductId=3741058445,rarities={{id="molten",weight=62},{id="magma",weight=38}}},{id="skyline_heart",name="Skyline Heart",perZone=4,world="overgrown_city",plant="tower_root",luck=500000000,recommended=5.9e+33,clearZoneRobux=249,clearZoneProductId=3741058451,rarities={{id="magma",weight=80},{id="primal",weight=20}}},{id="skyline_heart_2",name="Skyline Heart II",perZone=4,world="overgrown_city",plant="tower_root",luck=800000000,recommended=2.7e+34,clearZoneRobux=249,clearZoneProductId=3741058457,rarities={{id="magma",weight=62},{id="primal",weight=38}}}}
GameData.Worlds = {{id="wildgrass_valley",name="Wildgrass Valley",firstZone=1,lastZone=10,unlock=""},{id="scorched_savanna",name="Scorched Savanna",firstZone=11,lastZone=20,unlock="Take the portal in Zone 10",locked=true,index=0,portalRobux=149,portalProductId=3741048998},{id="overgrown_city",name="Overgrown City",firstZone=21,lastZone=30,unlock="Take the portal in Zone 20",locked=true,index=0,portalRobux=599,portalProductId=3741049015}}
GameData.Animals = {{id="rabbit",name="Rabbit",rarity="common",incomeMin=19,incomeMax=21,index=true,zones={1,2,3}},{id="chicken",name="Chicken",rarity="common",incomeMin=21,incomeMax=24,index=true,zones={1,2,3}},{id="duck",name="Duck",rarity="common",incomeMin=24,incomeMax=27,index=true,zones={1,2,3}},{id="squirrel",name="Squirrel",rarity="common",incomeMin=27,incomeMax=30,index=true,zones={1,2,3}},{id="hedgehog",name="Hedgehog",rarity="common",incomeMin=30,incomeMax=34,index=true,zones={1,2,3}},{id="frog",name="Frog",rarity="common",incomeMin=34,incomeMax=38,index=true,zones={1,2,3}},{id="sheep",name="Sheep",rarity="common",incomeMin=38,incomeMax=43,index=true,zones={1,2,3}},{id="pig",name="Pig",rarity="common",incomeMin=43,incomeMax=48,index=true,zones={1,2,3}},{id="fox",name="Fox",rarity="rare",incomeMin=103,incomeMax=120,index=true,zones={1,2,3,4}},{id="deer",name="Deer",rarity="rare",incomeMin=120,incomeMax=140,index=true,zones={1,2,3,4}},{id="raccoon",name="Raccoon",rarity="rare",incomeMin=140,incomeMax=163,index=true,zones={1,2,3,4}},{id="beaver",name="Beaver",rarity="rare",incomeMin=163,incomeMax=190,index=true,zones={1,2,3,4}},{id="owl",name="Owl",rarity="rare",incomeMin=190,incomeMax=221,index=true,zones={1,2,3,4}},{id="goat",name="Goat",rarity="rare",incomeMin=221,incomeMax=258,index=true,zones={1,2,3,4}},{id="badger",name="Badger",rarity="epic",band="rare",incomeMin=258,incomeMax=300,index=true,weight=0.5,zones={1,2,3,4}},{id="otter",name="Otter",rarity="epic",band="rare",incomeMin=300,incomeMax=350,index=true,weight=0.5,zones={1,2,3,4}},{id="wolf",name="Wolf",rarity="epic",incomeMin=600,incomeMax=763,index=true,zones={2,3,4,5,6,7,8}},{id="boar",name="Boar",rarity="epic",incomeMin=763,incomeMax=971,index=true,zones={2,3,4,5,6,7,8}},{id="eagle",name="Eagle",rarity="epic",incomeMin=971,incomeMax=1240,index=true,zones={2,3,4,5,6,7,8}},{id="lynx",name="Lynx",rarity="legendary",band="epic",incomeMin=1240,incomeMax=1570,index=true,weight=0.5,zones={2,3,4,5,6,7,8}},{id="moose",name="Moose",rarity="legendary",band="epic",incomeMin=1570,incomeMax=2000,index=true,weight=0.5,zones={2,3,4,5,6,7,8}},{id="bear",name="Lava Bear",rarity="legendary",incomeMin=3600,incomeMax=4500,index=true,zones={5,6,7,8,9,10}},{id="tiger",name="Lava Tiger",rarity="legendary",incomeMin=4500,incomeMax=5630,index=true,zones={5,6,7,8,9,10}},{id="gorilla",name="Lava Gorilla",rarity="mythic",band="legendary",incomeMin=5630,incomeMax=7040,index=true,weight=0.5,zones={5,6,7,8,9,10}},{id="crocodile",name="Lava Drake",rarity="mythic",band="legendary",incomeMin=7040,incomeMax=8800,index=true,weight=0.5,zones={5,6,7,8,9,10}},{id="panda",name="Lava Panda",rarity="secret",band="legendary",incomeMin=8800,incomeMax=11000,index=true,weight=0.25,zones={5,6,7,8,9,10}},{id="alpha_lion",name="Alpha Lion",rarity="secret",band="mythic",incomeMin=22000,incomeMax=27200,index=true,weight=0.5,zones={9,10,11,12,13}},{id="alpha_wolf",name="Alpha Wolf",rarity="exotic",band="mythic",incomeMin=27200,incomeMax=33700,index=true,weight=0.25,zones={9,10,11,12,13}},{id="alpha_rhino",name="Alpha Rhino",rarity="exotic",band="mythic",incomeMin=33700,incomeMax=41800,index=true,weight=0.25,zones={9,10,11,12,13}},{id="alpha_elephant",name="Alpha Elephant",rarity="extinct",band="mythic",incomeMin=41800,incomeMax=51700,index=true,weight=0.125,zones={9,10,11,12,13}},{id="alpha_stag",name="Alpha Stag",rarity="eternal",band="mythic",incomeMin=51700,incomeMax=64000,index=true,weight=0.0625,zones={9,10,11,12,13}},{id="titan_bear",name="Titan Bear",rarity="eternal",band="secret",incomeMin=135000,incomeMax=160000,index=true,weight=0.125,zones={11,12,13,14,15,16}},{id="titan_gorilla",name="Titan Gorilla",rarity="eternal",band="secret",incomeMin=160000,incomeMax=191000,index=true,weight=0.125,zones={11,12,13,14,15,16}},{id="thunder_bison",name="Thunder Bison",rarity="celestial",band="secret",incomeMin=191000,incomeMax=227000,index=true,weight=0.0625,zones={11,12,13,14,15,16}},{id="war_rhino",name="War Rhino",rarity="celestial",band="secret",incomeMin=227000,incomeMax=269000,index=true,weight=0.0625,zones={11,12,13,14,15,16}},{id="shadow_panther",name="Shadow Panther",rarity="solar",band="secret",incomeMin=269000,incomeMax=320000,index=true,weight=0.03125,zones={11,12,13,14,15,16}},{id="hydra_cobra",name="Hydra Cobra",rarity="solar",band="exotic",incomeMin=680000,incomeMax=800000,index=true,weight=0.0625,zones={14,15,16,17,18,19}},{id="sky_giraffe",name="Storm Giraffe",rarity="inferno",band="exotic",incomeMin=800000,incomeMax=940000,index=true,weight=0.03125,zones={14,15,16,17,18,19}},{id="colossal_tortoise",name="Storm Tortoise",rarity="inferno",band="exotic",incomeMin=940000,incomeMax=1110000,index=true,weight=0.03125,zones={14,15,16,17,18,19}},{id="emperor_peacock",name="Emperor Peacock",rarity="molten",band="exotic",incomeMin=1110000,incomeMax=1300000,index=true,weight=0.015625,zones={14,15,16,17,18,19}},{id="dodo",name="Crystal Dodo",rarity="molten",band="extinct",incomeMin=3400000,incomeMax=4040000,index=true,weight=0.03125,zones={17,18,19,20}},{id="woolly_mammoth",name="Crystal Mammoth",rarity="magma",band="extinct",incomeMin=4040000,incomeMax=4810000,index=true,weight=0.015625,zones={17,18,19,20}},{id="sabertooth",name="Crystal Sabertooth",rarity="magma",band="extinct",incomeMin=4810000,incomeMax=5720000,index=true,weight=0.015625,zones={17,18,19,20}},{id="giant_sloth",name="Crystal Rex",rarity="magma",band="extinct",incomeMin=5720000,incomeMax=6800000,index=true,weight=0.015625,zones={17,18,19,20}},{id="phoenix_crane",name="Star Phoenix",rarity="primal",band="eternal",incomeMin=17000000,incomeMax=21400000,index=true,weight=0.015625,zones={20}},{id="jade_dragon_turtle",name="Cosmic Dragon Turtle",rarity="primal",band="eternal",incomeMin=21400000,incomeMax=27000000,index=true,weight=0.015625,zones={20}},{id="eternal_stag",name="Eternal Stag",rarity="primal",band="eternal",incomeMin=27000000,incomeMax=34000000,index=true,weight=0.015625,zones={20}},{id="star_fox",name="Nebula Fox",rarity="nova",band="celestial",incomeMin=85000000,incomeMax=107000000,index=true,weight=0.015625,zones={20,21,22}},{id="moon_rabbit",name="Moon Rabbit",rarity="nova",band="celestial",incomeMin=107000000,incomeMax=135000000,index=true,weight=0.015625,zones={20,21,22}},{id="sun_lion",name="Void Dragon",rarity="nova",band="celestial",incomeMin=135000000,incomeMax=170000000,index=true,weight=0.015625,zones={20,21,22}},{id="pony",name="Pony",rarity="epic",incomeMin=346,incomeMax=406,index=true,band="rare",weight=0.1527,farJewel=true,zones={4}},{id="jade_monkey",name="Jade Monkey",rarity="secret",incomeMin=10600,incomeMax=12400,index=true,band="legendary",weight=0.1165,farJewel=true,zones={9}},{id="bamboo_dragon",name="Bamboo Dragon",rarity="secret",incomeMin=10600,incomeMax=12400,index=true,band="legendary",weight=0.133,farJewel=true,zones={10}},{id="sunburst_parrot",name="Sunburst Parrot",rarity="eternal",incomeMin=60100,incomeMax=70600,index=true,band="mythic",weight=0.0481,farJewel=true,zones={11}},{id="crimson_chameleon",name="Crimson Chameleon",rarity="eternal",incomeMin=60100,incomeMax=70600,index=true,band="mythic",weight=0.0608,farJewel=true,zones={12}},{id="mushroom_snail",name="Mushroom Snail",rarity="eternal",incomeMin=60100,incomeMax=70600,index=true,band="mythic",weight=0.0671,farJewel=true,zones={13}},{id="koala",name="Koala",rarity="rare",incomeMin=166,incomeMax=195,index=true,zones={1,2,3,4}},{id="penguin",name="Penguin",rarity="epic",incomeMin=280,incomeMax=328,index=true,band="rare",weight=0.5,zones={1,2,3,4}},{id="blaze_trike",name="Blaze Trike",rarity="secret",incomeMin=22000,incomeMax=25200,index=true,band="mythic",weight=0.5,zones={9,10,11,12,13}},{id="ember_bull",name="Ember Bull",rarity="secret",incomeMin=22600,incomeMax=26600,index=true,band="mythic",weight=0.5,zones={9,10,11,12,13}},{id="flame_hyena",name="Flame Hyena",rarity="secret",incomeMin=23800,incomeMax=27200,index=true,band="mythic",weight=0.5,zones={9,10,11,12,13}},{id="cinder_bat",name="Cinder Bat",rarity="exotic",incomeMin=31700,incomeMax=37300,index=true,band="mythic",weight=0.25,zones={9,10,11,12,13}},{id="fire_phoenix",name="Fire Phoenix",rarity="extinct",incomeMin=43000,incomeMax=50500,index=true,band="mythic",weight=0.125,zones={9,10,11,12,13}},{id="lotus_capybara",name="Lotus Capybara",rarity="epic",incomeMin=748,incomeMax=878,index=true,zones={2,3,4,5,6,7,8}},{id="bubble_octopus",name="Bubble Octopus",rarity="epic",incomeMin=945,incomeMax=1110,index=true,zones={2,3,4,5,6,7,8}},{id="sakura_kirin",name="Sakura Kirin",rarity="legendary",incomeMin=1320,incomeMax=1540,index=true,band="epic",weight=0.5,zones={2,3,4,5,6,7,8}},{id="sky_tiger",name="Sky Tiger",rarity="legendary",incomeMin=1490,incomeMax=1750,index=true,band="epic",weight=0.5,zones={2,3,4,5,6,7,8}},{id="bloom_drake",name="Bloom Drake",rarity="legendary",incomeMin=1670,incomeMax=1950,index=true,band="epic",weight=0.5,zones={2,3,4,5,6,7,8}},{id="volcano_tortoise",name="Volcano Tortoise",rarity="legendary",incomeMin=3930,incomeMax=4620,index=true,zones={5,6,7,8,9,10}},{id="obsidian_rhino",name="Obsidian Rhino",rarity="legendary",incomeMin=4560,incomeMax=5350,index=true,zones={5,6,7,8,9,10}},{id="lava_kraken",name="Lava Kraken",rarity="mythic",incomeMin=6640,incomeMax=7790,index=true,band="legendary",weight=0.5,zones={5,6,7,8,9,10}},{id="titan_scorpion",name="Titan Scorpion",rarity="secret",incomeMin=8800,incomeMax=10300,index=true,band="legendary",weight=0.25,zones={5,6,7,8,9,10}},{id="cinder_hydra",name="Cinder Hydra",rarity="secret",incomeMin=9450,incomeMax=11000,index=true,legacy=true,band="legendary",weight=0.25,zones={}},{id="colossal_hydra",name="Colossal Cinder Hydra",rarity="celestial",incomeMin=192000,incomeMax=192000,index=false,farDrop=false,titan=true,modelOf="cinder_hydra",band="mythic",zones={}},{id="volt_wyrm",name="Volt Wyrm",rarity="eternal",incomeMin=137000,incomeMax=161000,index=true,band="secret",weight=0.125,zones={11,12,13,14,15,16}},{id="thunder_tiger",name="Thunder Tiger",rarity="eternal",incomeMin=150000,incomeMax=176000,index=true,band="secret",weight=0.125,zones={11,12,13,14,15,16}},{id="volt_shark",name="Volt Shark",rarity="eternal",incomeMin=163000,incomeMax=191000,index=true,band="secret",weight=0.125,zones={11,12,13,14,15,16}},{id="thunder_wyvern",name="Thunder Wyvern",rarity="celestial",incomeMin=212000,incomeMax=248000,index=true,band="secret",weight=0.0625,zones={11,12,13,14,15,16}},{id="lightning_hydra",name="Lightning Hydra",rarity="solar",incomeMin=271000,incomeMax=318000,index=true,band="secret",weight=0.03125,zones={11,12,13,14,15,16}},{id="hurricane_roc",name="Hurricane Roc",rarity="solar",incomeMin=708000,incomeMax=800000,index=true,band="exotic",weight=0.0625,zones={14,15,16,17,18,19}},{id="storm_leviathan",name="Storm Leviathan",rarity="inferno",incomeMin=926000,incomeMax=1090000,index=true,band="exotic",weight=0.03125,zones={14,15,16,17,18,19}},{id="seraph_lion",name="Seraph Lion",rarity="molten",incomeMin=1110000,incomeMax=1300000,index=true,band="exotic",weight=0.015625,zones={14,15,16,17,18,19}},{id="amethyst_spino",name="Amethyst Spino",rarity="magma",incomeMin=4220000,incomeMax=4960000,index=true,band="extinct",weight=0.015625,zones={17,18,19,20}},{id="crystal_kraken",name="Crystal Kraken",rarity="magma",incomeMin=5240000,incomeMax=6150000,index=true,band="extinct",weight=0.015625,zones={17,18,19,20}},{id="crystal_dragon",name="Crystal Dragon",rarity="magma",incomeMin=5750000,incomeMax=6750000,index=true,band="extinct",weight=0.015625,zones={17,18,19,20}},{id="black_hole_wolf",name="Black Hole Wolf",rarity="primal",incomeMin=21900000,incomeMax=25700000,index=true,band="eternal",weight=0.015625,zones={20}},{id="star_hydra",name="Star Hydra",rarity="primal",incomeMin=25000000,incomeMax=29400000,index=true,band="eternal",weight=0.015625,zones={20}},{id="heaven_lion",name="Heaven Lion",rarity="nova",incomeMin=93800000,incomeMax=110000000,index=true,band="celestial",weight=0.015625,zones={20,21,22}},{id="puffcloud_sheep",name="Puffcloud Sheep",rarity="rare",incomeMin=113,incomeMax=132,index=true,band="common",weight=0.1523,farJewel=true,zones={1}},{id="sakura_dragon",name="Sakura Dragon",rarity="legendary",incomeMin=1950,incomeMax=2290,index=true,band="epic",weight=0.1178,farJewel=true,zones={5}},{id="petal_phoenix",name="Petal Phoenix",rarity="legendary",incomeMin=1950,incomeMax=2290,index=true,band="epic",weight=0.1301,farJewel=true,zones={6}},{id="lavender_unicorn",name="Lavender Unicorn",rarity="legendary",incomeMin=1950,incomeMax=2290,index=true,band="epic",weight=0.151,farJewel=true,zones={7}},{id="lantern_wyvern",name="Lantern Wyvern",rarity="legendary",incomeMin=1950,incomeMax=2290,index=true,band="epic",weight=0.186,farJewel=true,zones={8}},{id="sandstorm_wyrm",name="Sandstorm Wyrm",rarity="solar",incomeMin=354000,incomeMax=415000,index=true,band="secret",weight=0.0143,farJewel=true,zones={14}},{id="swamp_hydra",name="Swamp Hydra",rarity="solar",incomeMin=354000,incomeMax=415000,index=true,band="secret",weight=0.0189,farJewel=true,zones={15}},{id="fern_colossus",name="Fern Colossus",rarity="solar",incomeMin=354000,incomeMax=415000,index=true,band="secret",weight=0.0203,farJewel=true,zones={16}},{id="thorn_dragon",name="Thorn Dragon",rarity="molten",incomeMin=1630000,incomeMax=1910000,index=true,band="exotic",weight=0.007,farJewel=true,zones={17}},{id="mecha_tiger",name="Mecha Tiger",rarity="exotic",bestPercent=225,incomeMin=4500000,incomeMax=4500000,stock=50,robux=1899,index=false,exclusive=true,productId=3738081576,zones={}},{id="griffin",name="Manticore",rarity="exotic",bestPercent=150,incomeMin=3000000,incomeMax=3000000,stock=500,robux=899,index=false,exclusive=true,productId=3738081593,zones={}},{id="forest_dragon",name="Dragon",rarity="extinct",incomeMin=2000000,incomeMax=2000000,robux=399,index=false,exclusive=true,productId=3738081612,zones={}},{id="three_headed_wolf",name="Cerberus",rarity="exotic",incomeMin=667000,incomeMax=667000,robux=199,index=false,exclusive=true,productId=3738081625,zones={}},{id="op_tiger",name="OP Tiger",rarity="mythic",bestPercent=100,index=false,exclusive=true,zones={}},{id="golden_stag",name="Golden Stag",rarity="secret",incomeMin=100000,incomeMax=100000,index=false,exclusive=true,zones={}},{id="death_abyss_dragon",name="Death Abyss Dragon",rarity="celestial",incomeMin=350000,incomeMax=350000,index=false,exclusive=true,zones={}},{id="doomsday_behemoth",name="Doomsday Behemoth",rarity="doomsday",incomeMin=13000000000000,incomeMax=16000000000000,index=false,farDrop=true,farBeyond=2,band="primal",weight=8.033e-08,zones={30}},{id="skyscraper_tortoise",name="Skyscraper Tortoise",rarity="void",incomeMin=460000000,incomeMax=540000000,index=true,band="solar",weight=0.015625,zones={21,22,23,24}},{id="subway_centipede",name="Subway Centipede",rarity="void",incomeMin=510000000,incomeMax=590000000,index=true,band="solar",weight=0.015625,zones={21,22,23,24}},{id="ivy_mammoth",name="Ivy Mammoth",rarity="void",incomeMin=550000000,incomeMax=650000000,index=true,band="solar",weight=0.015625,zones={21,22,23,24}},{id="bridge_python",name="Bridge Python",rarity="astral",incomeMin=640000000,incomeMax=760000000,index=true,band="solar",weight=0.0078125,zones={21,22,23,24}},{id="traffic_hydra",name="Traffic Hydra",rarity="astral",incomeMin=720000000,incomeMax=840000000,index=true,band="solar",weight=0.0078125,zones={21,22,23,24}},{id="garden_leviathan",name="Garden Leviathan",rarity="galactic",incomeMin=870000000,incomeMax=1000000000,index=true,band="solar",weight=0.00390625,zones={21,22,23,24}},{id="scrap_wolf",name="Scrap Wolf",rarity="quantum",incomeMin=2300000000,incomeMax=2700000000,index=true,band="inferno",weight=0.00390625,zones={23,24,25,26}},{id="crane_raptor",name="Crane Raptor",rarity="quantum",incomeMin=2500000000,incomeMax=3000000000,index=true,band="inferno",weight=0.00390625,zones={23,24,25,26}},{id="rust_gorilla",name="Rust Gorilla",rarity="quantum",incomeMin=2800000000,incomeMax=3200000000,index=true,band="inferno",weight=0.00390625,zones={23,24,25,26}},{id="engine_bull",name="Engine Bull",rarity="infinity",incomeMin=3200000000,incomeMax=3800000000,index=true,band="inferno",weight=0.001953125,zones={23,24,25,26}},{id="pipe_serpent",name="Pipe Serpent",rarity="infinity",incomeMin=3600000000,incomeMax=4200000000,index=true,band="inferno",weight=0.001953125,zones={23,24,25,26}},{id="excavator_dragon",name="Excavator Dragon",rarity="carbon",incomeMin=4400000000,incomeMax=5100000000,index=true,band="inferno",weight=0.0009765625,zones={23,24,25,26}},{id="billboard_peacock",name="Billboard Peacock",rarity="chrome",incomeMin=12000000000,incomeMax=14000000000,index=true,band="molten",weight=0.0009765625,zones={25,26,27,28}},{id="streetlight_moth",name="Streetlight Moth",rarity="chrome",incomeMin=13000000000,incomeMax=15000000000,index=true,band="molten",weight=0.0009765625,zones={25,26,27,28}},{id="graffiti_chameleon",name="Graffiti Chameleon",rarity="chrome",incomeMin=14000000000,incomeMax=16000000000,index=true,band="molten",weight=0.0009765625,zones={25,26,27,28}},{id="arcade_shark",name="Arcade Shark",rarity="neon",incomeMin=16000000000,incomeMax=19000000000,index=true,band="molten",weight=0.00048828125,zones={25,26,27,28}},{id="hover_whale",name="Hover Whale",rarity="neon",incomeMin=18000000000,incomeMax=21000000000,index=true,band="molten",weight=0.00048828125,zones={25,26,27,28}},{id="jukebox_dragon",name="Jukebox Dragon",rarity="cyber",incomeMin=22000000000,incomeMax=26000000000,index=true,band="molten",weight=0.000244140625,zones={25,26,27,28}},{id="hologram_whale",name="Hologram Whale",rarity="plasma",incomeMin=58000000000,incomeMax=68000000000,index=true,band="magma",weight=0.000244140625,zones={27,28,29,30}},{id="laser_raptor",name="Laser Raptor",rarity="plasma",incomeMin=63000000000,incomeMax=74000000000,index=true,band="magma",weight=0.000244140625,zones={27,28,29,30}},{id="drone_falcon",name="Drone Falcon",rarity="plasma",incomeMin=69000000000,incomeMax=81000000000,index=true,band="magma",weight=0.000244140625,zones={27,28,29,30}},{id="circuit_dragon",name="Circuit Dragon",rarity="virus",incomeMin=81000000000,incomeMax=95000000000,index=true,band="magma",weight=0.0001220703125,zones={27,28,29,30}},{id="glitch_cat",name="Glitch Cat",rarity="virus",incomeMin=90000000000,incomeMax=110000000000,index=true,band="magma",weight=0.0001220703125,zones={27,28,29,30}},{id="satellite_kraken",name="Satellite Kraken",rarity="corrupted",incomeMin=110000000000,incomeMax=130000000000,index=true,band="magma",weight=6.103515625e-05,zones={27,28,29,30}},{id="tower_tortoise",name="Tower Tortoise",rarity="nightmare",incomeMin=290000000000,incomeMax=340000000000,index=true,band="primal",weight=6.103515625e-05,zones={29,30}},{id="blackout_kraken",name="Blackout Kraken",rarity="nightmare",incomeMin=320000000000,incomeMax=370000000000,index=true,band="primal",weight=6.103515625e-05,zones={29,30}},{id="static_hydra",name="Static Hydra",rarity="nightmare",incomeMin=350000000000,incomeMax=410000000000,index=true,band="primal",weight=6.103515625e-05,zones={29,30}},{id="metro_leviathan",name="Metro Leviathan",rarity="nightmare",incomeMin=370000000000,incomeMax=440000000000,index=true,band="primal",weight=6.103515625e-05,zones={29,30}},{id="moon_eater",name="Moon Eater",rarity="chaos",incomeMin=460000000000,incomeMax=540000000000,index=true,band="primal",weight=3.0517578125e-05,zones={29,30}},{id="skyline_dragon",name="Skyline Dragon",rarity="chaos",incomeMin=580000000000,incomeMax=680000000000,index=true,band="primal",weight=3.0517578125e-05,zones={30}},{id="lamppost_giraffe",name="Lamppost Giraffe",rarity="nova",incomeMin=230000000,incomeMax=270000000,index=true,band="celestial",weight=0.00209,farJewel=true,zones={21}},{id="fountain_lion",name="Fountain Lion",rarity="nova",incomeMin=230000000,incomeMax=270000000,index=true,band="celestial",weight=0.002712,farJewel=true,zones={22}},{id="subway_wyrm",name="Subway Wyrm",rarity="galactic",incomeMin=1100000000,incomeMax=1300000000,index=true,band="solar",weight=0.001269,farJewel=true,zones={23}},{id="rail_scorpion",name="Rail Scorpion",rarity="galactic",incomeMin=1100000000,incomeMax=1300000000,index=true,band="solar",weight=0.001646,farJewel=true,zones={24}},{id="disco_dragon",name="Disco Dragon",rarity="carbon",incomeMin=5700000000,incomeMax=6700000000,index=true,band="inferno",weight=0.000317,farJewel=true,zones={25}},{id="hologram_jellyfish",name="Hologram Jellyfish",rarity="carbon",incomeMin=5700000000,incomeMax=6700000000,index=true,band="inferno",weight=0.000412,farJewel=true,zones={26}},{id="container_crab",name="Container Crab",rarity="cyber",incomeMin=29000000000,incomeMax=34000000000,index=true,band="molten",weight=7.9e-05,farJewel=true,zones={27}},{id="anchor_kraken",name="Anchor Kraken",rarity="cyber",incomeMin=29000000000,incomeMax=34000000000,index=true,band="molten",weight=0.000103,farJewel=true,zones={28}},{id="antenna_eagle",name="Antenna Eagle",rarity="corrupted",incomeMin=140000000000,incomeMax=170000000000,index=true,band="magma",weight=2e-05,farJewel=true,zones={29}},{id="skyline_phoenix",name="Skyline Phoenix",rarity="corrupted",incomeMin=140000000000,incomeMax=170000000000,index=true,band="magma",weight=2.6e-05,farJewel=true,zones={30}},{id="starhorn_narwhal",name="Starhorn Narwhal",rarity="mythic",incomeMin=7150,incomeMax=8350,index=true,band="legendary",weight=0.4,zones={7}},{id="cygnus_swan",name="Cygnus Swan",rarity="mythic",incomeMin=7300,incomeMax=8550,index=true,band="legendary",weight=0.5,zones={8}},{id="meteor_pangolin",name="Meteor Pangolin",rarity="inferno",incomeMin=950000,incomeMax=1100000,index=true,band="exotic",weight=0.03125,zones={14}},{id="skyshade_pterosaur",name="Skyshade Pterosaur",rarity="primal",incomeMin=23500000,incomeMax=27500000,index=true,band="eternal",weight=0.015625,zones={20}},{id="anubis_jackal",name="Anubis Jackal",rarity="neon",incomeMin=18500000000,incomeMax=21500000000,index=true,band="molten",weight=0.00048828125,zones={25}},{id="void_raven",name="Void Raven",rarity="nightmare",incomeMin=330000000000,incomeMax=390000000000,index=true,band="primal",weight=6.103515625e-05,zones={29}}}
GameData.Variants = {{id="normal",name="Normal",mult=1,chance=0,indexTab=true},{id="gold",name="Gold",mult=2,chance=4,indexTab=true},{id="diamond",name="Diamond",mult=3,chance=1,indexTab=true},{id="rainbow",name="Rainbow",mult=3.25,chance=0.5,indexTab=false},{id="toxic",name="Venom",mult=3.5,chance=0.4,indexTab=true},{id="ember",name="Meteor",mult=8,chance=0.15,indexTab=true},{id="galaxy",name="Galaxy",mult=15,chance=0.05,indexTab=true},{id="blossom",name="Sakura",mult=4,chance=3,weather="blossom",indexTab=false},{id="starfall",name="Alien",mult=6,chance=1.5,weather="starfall",indexTab=false},{id="eclipse",name="Eclipse",mult=8,chance=1,weather="eclipse",indexTab=false},{id="aurora",name="Aurora",mult=10,chance=0.8,weather="aurora",indexTab=false}}
GameData.Eggs = {{id="meadow_egg",name="Meadow Egg",price=30000,pets={{id="ladybug",weight=65},{id="bee",weight=30},{id="butterfly",weight=4.5},{id="golden_beetle",weight=0.5}}},{id="forest_egg",name="Forest Egg",price=900000000,pets={{id="snail",weight=65},{id="firefly",weight=30},{id="dragonfly",weight=4.5},{id="stag_beetle",weight=0.5}}},{id="jungle_egg",name="Jungle Egg",robux=79,productId=3738077786,pets={{id="tree_frog",weight=65},{id="chameleon",weight=30},{id="toucan",weight=4.5},{id="baby_jaguar",weight=0.5}}},{id="spirit_egg",name="Spirit Egg",robux=449,productId=3738078308,robuxX3=999,robuxX10=2999,productIdX3=3738078330,productIdX10=3738078351,pets={{id="wisp",weight=60},{id="bloom_spirit",weight=33},{id="grove_guardian",weight=6},{id="the_ancient_one",weight=1}}}}
GameData.Pets = {{id="ladybug",name="Ladybug",rarity="common",egg="meadow_egg",power=1.1},{id="bee",name="Bee",rarity="rare",egg="meadow_egg",power=1.5},{id="butterfly",name="Butterfly",rarity="epic",egg="meadow_egg",power=2},{id="golden_beetle",name="Golden Beetle",rarity="legendary",egg="meadow_egg",power=2.5},{id="snail",name="Snail",rarity="common",egg="forest_egg",power=2},{id="firefly",name="Firefly",rarity="rare",egg="forest_egg",power=3},{id="dragonfly",name="Dragonfly",rarity="epic",egg="forest_egg",power=4.5},{id="stag_beetle",name="Stag Beetle",rarity="legendary",egg="forest_egg",power=10},{id="tree_frog",name="Tree Frog",rarity="common",egg="jungle_egg",power=1.5},{id="chameleon",name="Chameleon",rarity="rare",egg="jungle_egg",power=2.5},{id="toucan",name="Toucan",rarity="legendary",egg="jungle_egg",power=4},{id="baby_jaguar",name="Baby Jaguar",rarity="mythic",egg="jungle_egg",power=8},{id="wisp",name="Wisp",rarity="epic",egg="spirit_egg",bestPercent=125},{id="bloom_spirit",name="Bloom Spirit",rarity="rare",egg="spirit_egg",bestPercent=200},{id="grove_guardian",name="Grove Guardian",rarity="mythic",egg="spirit_egg",bestPercent=250},{id="the_ancient_one",name="The Ancient One",rarity="secret",egg="spirit_egg",bestPercent=300}}
GameData.Rebirths = {{rebirth=1,level=25,power=1.5,money=1.2,skipRobux=50,productId=3738080635},{rebirth=2,level=50,power=2,money=1.4,skipRobux=70,productId=3738080648},{rebirth=3,level=75,power=2.5,money=1.6,skipRobux=90,productId=3738080667},{rebirth=4,level=100,power=3,money=1.8,skipRobux=125,productId=3738080686},{rebirth=5,level=125,power=3.5,money=2,skipRobux=175,productId=3738080704},{rebirth=6,level=150,power=4,money=2.2,skipRobux=225,productId=3738080725},{rebirth=7,level=175,power=4.5,money=2.4,skipRobux=300,productId=3738080741},{rebirth=8,level=200,power=5,money=2.6,skipRobux=400,productId=3738080755},{rebirth=9,level=225,power=5.5,money=2.8,skipRobux=499,productId=3738080775},{rebirth=10,level=250,power=6,money=3,skipRobux=599,productId=3738081024},{rebirth=11,level=275,power=6.5,money=3.2,skipRobux=699,productId=3738081030},{rebirth=12,level=300,power=7,money=3.4,skipRobux=799,productId=3738081041}}
GameData.PlotLevels = {{level=0,slots=5,price=0},{level=1,slots=6,price=150000},{level=2,slots=7,price=1500000},{level=3,slots=8,price=75000000},{level=4,slots=9,price=400000000},{level=5,slots=10,price=2000000000},{level=6,slots=11,price=10000000000},{level=7,slots=12,price=50000000000},{level=8,slots=13,price=250000000000},{level=9,slots=14,price=1200000000000}}
GameData.CashLevels = {{level=0,mult=1},{level=1,mult=2,robux=119,productId=3738051396,zone=1},{level=2,mult=4,robux=179,productId=3738051419,zone=1},{level=3,mult=8,robux=349,productId=3738051447,zone=12},{level=4,mult=16,productId=3738051462,robux=699,zone=16}}
GameData.Playtime = {{id="pt_00",minutes=0,rewards={{kind="cash",amount=500,incomeMinutes=2}}},{id="pt_03",minutes=3,rewards={{kind="animal",id="moose"}}},{id="pt_08",minutes=8,rewards={{kind="cash",amount=2000,incomeMinutes=15},{kind="spins",amount=1}}},{id="pt_13",minutes=12,rewards={{kind="animal",id="sakura_dragon"}}},{id="pt_18",minutes=16,rewards={{kind="cash",amount=5000,incomeMinutes=30},{kind="spins",amount=2}}},{id="pt_28",minutes=25,rewards={{kind="animal",id="bear"}}},{id="pt_33",minutes=29,rewards={{kind="cash",amount=10000,incomeMinutes=45},{kind="spins",amount=3}}},{id="pt_48",minutes=42,rewards={{kind="animal",id="alpha_lion"}}},{id="pt_58",minutes=51,rewards={{kind="cash",amount=20000,incomeMinutes=20},{kind="animal",id="death_abyss_dragon",once="playtime_death_abyss_dragon",instead={{kind="cash",amount=20000,incomeMinutes=20},{kind="spins",amount=3}}},{kind="cash",amount=20000,incomeMinutes=20},{kind="cash",amount=20000,incomeMinutes=20},{kind="spins",amount=5}}}}
GameData.Daily = {{id="day_1",day=1,rewards={{kind="power",amount=300}}},{id="day_2",day=2,rewards={{kind="animal",id="lava_kraken",once="daily_day2_animal",variant="galaxy",instead={{kind="boost",boost="luck",mult=10,minutes=15},{kind="spins",amount=5}}},{kind="egg",id="jungle_egg",count=3}}},{id="day_3",day=3,rewards={{kind="boost",boost="money",mult=3,minutes=15}}},{id="day_4",day=4,rewards={{kind="egg",id="spirit_egg",count=1,once="daily_spirit_egg",instead={{kind="spins",amount=5},{kind="cash",amount=20000,incomeMinutes=30}}}}},{id="day_5",day=5,rewards={{kind="aura",id="black"}}},{id="day_6",day=6,rewards={{kind="boost",boost="power",mult=8,minutes=15}}},{id="day_7",day=7,rewards={{kind="spins",count=10}}}}
GameData.Wheel = {{id="w_cash",name="Cash",weight=30.5,rewards={{kind="cash",amount=500,incomeMinutes=5}}},{id="w_power",name="Sharpness",weight=28,rewards={{kind="power",amount=100,trainingMinutes=2}}},{id="w_spin",name="+1 Spin",weight=20,rewards={{kind="spins",count=1}}},{id="w_mystery",name="Mystery",weight=19,rewards={{kind="mystery"}},pool={{id="m_cash",weight=40,rewards={{kind="cash",amount=2500,incomeMinutes=15}}},{id="m_power",weight=30,rewards={{kind="power",amount=500,trainingMinutes=6}}},{id="m_boost",weight=20,rewards={{kind="boost",boost="power",mult=2,minutes=15}}},{id="m_egg",weight=10,rewards={{kind="egg",id="jungle_egg",count=1}}}}},{id="w_exclusive",name="Exclusive Animal",weight=2,rewards={{kind="animal",id="golden_stag"}}},{id="w_spirit",name="Spirit Egg",weight=0.5,rewards={{kind="egg",id="spirit_egg",count=1}}}}
GameData.Quests = {{id="q_tap",period="daily",goal="swing",count=1500,coins=70},{id="q_event",period="daily",goal="event_animal",count=10,coins=70},{id="q_cut",period="daily",goal="cut_tile",count=2000,coins=70},{id="q_catch",period="daily",goal="pickup",count=25,coins=70},{id="q_sell",period="daily",goal="sell",count=50,coins=70},{id="q_eggs",period="daily",goal="egg",count=15,coins=70},{id="q_play",period="daily",goal="minutes",count=120,coins=70},{id="qw_1",period="weekly",goal="daily_quests",count=35,coins=400},{id="qw_2",period="weekly",goal="event_animal",count=120,coins=400},{id="qw_3",period="weekly",goal="pickup",count=250,coins=400},{id="qw_4",period="weekly",goal="egg",count=150,coins=400},{id="qw_5",period="weekly",goal="sell",count=600,coins=400},{id="qw_6",period="weekly",goal="hours",count=15,coins=400}}
GameData.QuestShop = {{id="qs_skin",name="Launch Base",coins=5000,once=true,tag="Tier Exclusive",rewards={{kind="skin",id="launch"}}},{id="qs_mystery",name="Mystery Animal",coins=2500,tag="Exclusive",rewards={{kind="animal",id="golden_stag"}}},{id="qs_boost_60",name="Launch Boost",coins=1200,rewards={{kind="boost",boost="money",mult=2,minutes=60},{kind="boost",boost="power",mult=2,minutes=60}}},{id="qs_boost_30",name="Launch Boost",coins=750,rewards={{kind="boost",boost="money",mult=2,minutes=30},{kind="boost",boost="power",mult=2,minutes=30}}},{id="qs_boost_15",name="Launch Boost",coins=450,rewards={{kind="boost",boost="money",mult=2,minutes=15},{kind="boost",boost="power",mult=2,minutes=15}}},{id="qs_money_15",name="Money Boost",coins=250,rewards={{kind="boost",boost="money",mult=2,minutes=15}}},{id="qs_power_15",name="Sharpness Boost",coins=250,rewards={{kind="boost",boost="power",mult=2,minutes=15}}}}
GameData.QuestLucky = {{id="ql_blade",name="Seraph Scythe",weight=0.5,big=true,rewards={{kind="blade",id="seraph_scythe"}}},{id="ql_animal",name="Manticore",weight=0.5,big=true,rewards={{kind="animal",id="griffin"}}},{id="ql_tickets",name="Lucky Tickets",weight=5,rewards={{kind="tickets",count=2}}},{id="ql_coins",name="Leaf Coins",weight=6,rewards={{kind="coins",amount=300}}},{id="ql_op",name="OP Potion",weight=16,rewards={{kind="boost",boost="power",mult=2,minutes=15},{kind="boost",boost="money",mult=2,minutes=15}}},{id="ql_money",name="Money Potion",weight=30,rewards={{kind="boost",boost="money",mult=2,minutes=15}}},{id="ql_power",name="Sharpness Potion",weight=42,rewards={{kind="boost",boost="power",mult=2,minutes=15}}}}
GameData.Weathers = {{id="blossom",name="Sakura",variant="blossom",chance=3,minutes=10,robux=199,productId=3738082547,sacrifice={{animal="rabbit",variant="gold"},{animal="beaver",variant="gold"},{animal="lynx",variant="gold"},{animal="boar",variant="diamond"}},recipes={{{animal="rabbit",variant="gold"},{animal="beaver",variant="gold"},{animal="lynx",variant="gold"},{animal="boar",variant="diamond"}},{{animal="blaze_trike",variant="gold"},{animal="titan_gorilla",variant="gold"},{animal="storm_leviathan",variant="gold"},{animal="hurricane_roc",variant="diamond"}},{{animal="star_fox",variant="gold"},{animal="ivy_mammoth",variant="gold"},{animal="arcade_shark",variant="gold"},{animal="streetlight_moth",variant="diamond"}}}},{id="starfall",name="Alien",variant="starfall",chance=1.5,minutes=10,robux=399,productId=3738082571,sacrifice={{animal="titan_gorilla",variant="diamond"},{animal="war_rhino",variant="gold"},{animal="sky_giraffe",variant="gold"},{animal="alpha_elephant",variant="diamond"}},recipes={{{animal="koala",variant="diamond"},{animal="badger",variant="gold"},{animal="eagle",variant="gold"},{animal="sheep",variant="diamond"}},{{animal="titan_gorilla",variant="diamond"},{animal="war_rhino",variant="gold"},{animal="sky_giraffe",variant="gold"},{animal="alpha_elephant",variant="diamond"}},{{animal="subway_centipede",variant="diamond"},{animal="traffic_hydra",variant="gold"},{animal="graffiti_chameleon",variant="gold"},{animal="sun_lion",variant="diamond"}}}},{id="eclipse",name="Eclipse",variant="eclipse",chance=1,minutes=10,robux=499,productId=3738082597,sacrifice={{animal="sky_giraffe",variant="diamond"},{animal="colossal_tortoise",variant="diamond"},{animal="war_rhino",variant="diamond"},{animal="colossal_tortoise",variant="gold"}},recipes={{{animal="eagle",variant="diamond"},{animal="sakura_kirin",variant="diamond"},{animal="badger",variant="diamond"},{animal="sakura_kirin",variant="gold"}},{{animal="sky_giraffe",variant="diamond"},{animal="colossal_tortoise",variant="diamond"},{animal="war_rhino",variant="diamond"},{animal="colossal_tortoise",variant="gold"}},{{animal="graffiti_chameleon",variant="diamond"},{animal="hover_whale",variant="diamond"},{animal="traffic_hydra",variant="diamond"},{animal="hover_whale",variant="gold"}}}},{id="aurora",name="Aurora",variant="aurora",chance=0.8,minutes=10,robux=599,productId=3738082617,sacrifice={{animal="dodo",variant="diamond"},{animal="phoenix_crane",variant="diamond"},{animal="woolly_mammoth",variant="gold"},{animal="star_fox",variant="gold"}},recipes={{{animal="volcano_tortoise",variant="diamond"},{animal="blaze_trike",variant="diamond"},{animal="obsidian_rhino",variant="gold"},{animal="fire_phoenix",variant="gold"}},{{animal="dodo",variant="diamond"},{animal="phoenix_crane",variant="diamond"},{animal="woolly_mammoth",variant="gold"},{animal="eternal_stag",variant="gold"}},{{animal="hologram_whale",variant="diamond"},{animal="tower_tortoise",variant="diamond"},{animal="drone_falcon",variant="gold"},{animal="moon_eater",variant="gold"}}}}}
GameData.Skins = {{id="classic",name="Classic",money=1,source="start"},{id="vip",name="VIP",money=2,source="pass:vip"},{id="rainbow",name="Rainbow",money=3.5,source="pass:rainbow_base"},{id="halloween",name="Halloween",money=1.15,source="event"},{id="thanksgiving",name="Thanksgiving",money=1.2,source="event"},{id="launch",name="Launch",money=1.2,source="event"}}
GameData.TrainingLevels = {{level=1,power=1.5,price=0},{level=2,power=1.51,price=50},{level=3,power=1.52,price=62},{level=4,power=1.535,price=76},{level=5,power=1.545,price=93},{level=6,power=1.555,price=120},{level=7,power=1.57,price=140},{level=8,power=1.58,price=180},{level=9,power=1.59,price=210},{level=10,power=1.605,price=250},{level=11,power=1.615,price=320},{level=12,power=1.63,price=390},{level=13,power=1.64,price=480},{level=14,power=1.655,price=590},{level=15,power=1.665,price=720},{level=16,power=1.68,price=880},{level=17,power=1.7,price=1100},{level=18,power=1.715,price=1300},{level=19,power=1.73,price=1600},{level=20,power=1.75,price=2000},{level=21,power=1.765,price=2500},{level=22,power=1.785,price=3000},{level=23,power=1.82,price=3700},{level=24,power=1.86,price=4400},{level=25,power=1.9,price=5300},{level=26,power=1.94,price=6300},{level=27,power=1.98,price=7600},{level=28,power=2.025,price=9300},{level=29,power=2.07,price=11000},{level=30,power=2.115,price=14000},{level=31,power=2.165,price=16000},{level=32,power=2.215,price=19000},{level=33,power=2.265,price=23000},{level=34,power=2.32,price=27000},{level=35,power=2.375,price=33000},{level=36,power=2.43,price=40000},{level=37,power=2.49,price=48000},{level=38,power=2.555,price=58000},{level=39,power=2.615,price=70000},{level=40,power=2.68,price=84000},{level=41,power=2.75,price=100000},{level=42,power=2.79,price=120000},{level=43,power=2.835,price=150000},{level=44,power=2.875,price=180000},{level=45,power=2.92,price=210000},{level=46,power=2.965,price=260000},{level=47,power=3.01,price=310000},{level=48,power=3.055,price=370000},{level=49,power=3.1,price=450000},{level=50,power=3.15,price=540000},{level=51,power=3.2,price=650000},{level=52,power=3.25,price=780000},{level=53,power=3.3,price=940000},{level=54,power=3.355,price=1200000},{level=55,power=3.405,price=1400000},{level=56,power=3.46,price=1700000},{level=57,power=3.515,price=2000000},{level=58,power=3.575,price=2400000},{level=59,power=3.63,price=2900000},{level=60,power=3.69,price=3500000},{level=61,power=3.75,price=4200000},{level=62,power=3.795,price=5000000},{level=63,power=3.84,price=6200000},{level=64,power=3.88,price=7600000},{level=65,power=3.93,price=9300000},{level=66,power=3.975,price=12000000},{level=67,power=4.02,price=14000000},{level=68,power=4.07,price=18000000},{level=69,power=4.115,price=21000000},{level=70,power=4.165,price=26000000},{level=71,power=4.215,price=32000000},{level=72,power=4.265,price=39000000},{level=73,power=4.315,price=48000000},{level=74,power=4.365,price=59000000},{level=75,power=4.42,price=72000000},{level=76,power=4.47,price=88000000},{level=77,power=4.525,price=110000000},{level=78,power=4.58,price=140000000},{level=79,power=4.635,price=170000000},{level=80,power=4.695,price=200000000},{level=81,power=4.75,price=250000000},{level=82,power=4.795,price=300000000},{level=83,power=4.84,price=380000000},{level=84,power=4.885,price=470000000},{level=85,power=4.935,price=590000000},{level=86,power=4.985,price=740000000},{level=87,power=5.035,price=920000000},{level=88,power=5.08,price=1100000000},{level=89,power=5.13,price=1400000000},{level=90,power=5.18,price=1800000000},{level=91,power=5.23,price=2200000000},{level=92,power=5.28,price=2800000000},{level=93,power=5.325,price=3500000000},{level=94,power=5.375,price=4300000000},{level=95,power=5.425,price=5400000000},{level=96,power=5.48,price=6700000000},{level=97,power=5.53,price=8300000000},{level=98,power=5.585,price=11000000000},{level=99,power=5.64,price=14000000000},{level=100,power=5.69,price=17000000000},{level=101,power=5.74,price=21000000000},{level=102,power=5.795,price=27000000000},{level=103,power=5.85,price=34000000000},{level=104,power=5.9,price=42000000000},{level=105,power=5.95,price=52000000000},{level=106,power=6.005,price=66000000000},{level=107,power=6.06,price=82000000000},{level=108,power=6.11,price=100000000000},{level=109,power=6.16,price=130000000000},{level=110,power=6.215,price=160000000000},{level=111,power=6.27,price=200000000000},{level=112,power=6.32,price=250000000000},{level=113,power=6.37,price=310000000000},{level=114,power=6.425,price=390000000000},{level=115,power=6.48,price=490000000000},{level=116,power=6.53,price=610000000000},{level=117,power=6.58,price=760000000000},{level=118,power=6.635,price=950000000000},{level=119,power=6.69,price=1200000000000},{level=120,power=6.74,price=1500000000000},{level=121,power=6.795,price=1900000000000},{level=122,power=6.845,price=2300000000000},{level=123,power=6.895,price=2900000000000},{level=124,power=6.95,price=3600000000000},{level=125,power=7,price=4500000000000},{level=126,power=7.055,price=5700000000000}}
GameData.Config = {Start={Cash=100,Power=0,Blade="pocket_knife",Skin="classic",WheelSpins=1},Cut={BasePower=1,Interval=0.5,Reach=10,MinDamage=1,ReachSlack=4,IntervalSlack=0.75,WarnEvery=2,ClickMaxPerSecond=4},Plants={RegrowSeconds=45},Level={Base=5.013,Growth=1.11153,Curve=3.413e-05,Max=3000},Rebirth={LevelStep=25,PowerBonus=0.5,CashBonus=0.2,SkipStep=100,Max=1000,TradeUnlock=10},Index={BonusPerEntry=0.1,SoftCap=80,BonusAfterCap=0.05,CountVariants=true},Pets={Equipped=3,Storage=50,PassSlots=1,PassStorage=100,Stack="product",FuseCount=3,FuseBonus=0.2,MaxSize=5},Eggs={Multi=3,SixOpen=6,HatchSeconds=2.5,FastHatchSeconds=1,AutoDelay=0.5},Boosts={MaxMult=32,LeaveGiftCooldownMinutes=60,Kinds={"power","money","luck"},LeaveGift={{boost="money",mult=2,minutes=10},{boost="power",mult=2,minutes=10}}},Perks={MoneyX2=2,SellX2=2,VipSkin="vip",AutoClickPerSecond=2},Training={StartMult=1.5,MaxLevel=200,AutoTicks=2.5,RobuxLevels=20,Curve={Slope=0.0235,Extra=0.0765,Soft=3.2,Knee=21.5}},Plot={Count=6,TickSeconds=1,CollectCooldown=0.5,ShowMax=5},Offline={Rate=0.18,MaxSeconds=79200,MinSeconds=120},Sell={IncomeSeconds=20},Friends={BonusPerFriend=0.1,MaxFriends=3},Upgrades={Curves={range={7.6261,0.884,0.01509},agility={8.5465,0.8685,0.02224},bag={8.7294,0.9303,0.01237},speed={4.3949,0.6074,0.00481}},MaxLevel={range=30,agility=30,bag=30,speed=50}},Animals={FreedSeconds=10,HiddenSeconds=120,PerZone=6,SpawnEvery=4,PickupDistance=10,CoverTiles=2,AnnounceCooldown=60,PaleWhileHidden=false,WildScale=1.2,GiantBox=true,WorldScale={1,1.3,1.15}},Luck={ServerMaxMult=8},Playtime={ResetEachDay=false},Daily={CooldownHours=24,ResetAfterDays=2,TzMin=-720,TzMax=840,TzStep=15,TzChangeDays=7,MinGapHours=20},Wheel={MaxSpins=10,MaxStored=100000,FreeEveryHours=24},Group={Id=389592252,Rewards={{kind="perk",id="auto_click"},{kind="animal",id="op_tiger"}}},Event={WaitMinutes=12,ActiveMinutes=3,VariantChance=0.1,Variants={"toxic","ember","galaxy"}},FarDrops={Enabled=true},EggRoll={MinRarity="epic",SkipZoneBase=true,HiddenLook="silhouette",StrikeNeedMult=1,EncounterHold=12,EscapeCooldown=4,SeenDistance=42,FleeSeconds=16,FleeAnim=1.3,NeedCut=true,CoverTiles=0,Surprise={Chance=0.08,ExtraSteps=2},PowerBar={Cycle=1.1,SpeedPerRarity=0.04,SpeedMax=1.25,AutoAfter=3,AutoTier="ok",MinTime=0.25,Slack=0.3,TapPingShare=0.25,TapSlackMin=0.03,TapSlackMax=0.06,TapAhead=0.02,ChargeAnim="",Charge={FastSpeed=1.6,Windup=0.16,SlowSpeed=0.03,HitSpeed=1.4,Fov=7,Blur=5,Dark=0.07,EaseIn=0.25,Snap=0.08},Tiers={{Id="perfect",Text="PERFECT!",From=0.96,Mult=2},{Id="great",Text="GREAT!",From=0.86,Mult=1.35},{Id="good",Text="GOOD!",From=0.7,Mult=1.15},{Id="ok",Text="OK",From=0.45,Mult=1.05},{Id="miss",Text="MISS",From=0,Mult=1}}},Tutorial={Enabled=true,Rarity="rare",Clear=10}},Catch={Enabled=true,Tries=3,Base=0.25,Decay=0.3,ShownWeight=0.5,ShownMax=1,MinChance=0.007,MaxChance=0.95,Fatigue=1.35,RevealLuck=1.25,ThrowSeconds=2.5,FastThrowSeconds=1.5,SecondChance=false,CaughtSeconds=1.2,IdleSeconds=90,GoldenOfferBelow=0.5,GoldenAlways=true,RobuxHiddenIfRestricted=true,Fallback="seed_ball",NeutralAsset=129341609488326,ModelAsset=71990692770007,MaxGolden=100000,BarMult={perfect=1.6,great=1.4,good=1.25,ok=1.1,miss=1},OnLeave={Tier="ok"}},Trade={Slots=9,Countdown=5,ReadyLock=5,RequestSeconds=20,LogKeep=50,LogStore="CutPlants_TradeLog",SaveAttempts=5,IntentExpiry=900,IntentRecheck=120,ZoneAhead=3},Gifting={Enabled=false,MaxPriceGap=0.2,Seconds=120,ReceiptSeconds=600},Fuse={Count=3,Minutes=5,MaxStars=5,StarBonus=0.5,StarIcon="rbxassetid://110952205227376"},Quests={EventName="Launch Quests",CoinName="Leaf Coins",CoinGlyph="\u00f0\u009f\u008d\u0083",EndsAt=1799020800,TicketMinutes=15,TicketsPerDay=3,TickSeconds=5,MaxTickets=99},FreeGift={Enabled=false,CooldownHours=24,Rewards={}},RewardCap={Enabled=true,CashMinutesDefault=5,CashFloor=500,CashIncomeFloor=26,PowerSwingsDefault=500,PowerFloor=100,CashMinutes={pt_00=1,pt_08=3,pt_18=5,pt_33=8,pt_58=4,w_cash=1,m_cash=5},PowerSwings={w_power=600,m_power=2000,day_1=300}},Streak={Enabled=true,FirstMinutes=0.5,MaxLuck=3,Keep=0.5,Minutes={5},Steps={{0.5,1.02},{1,1.04},{2,1.06},{3,1.08},{5,1.1},{8,1.13},{12,1.17},{15,1.2},{20,1.25},{30,1.32},{45,1.42},{60,1.5},{75,1.56},{90,1.62},{105,1.68},{120,1.73},{150,1.81},{180,1.88},{210,1.94},{240,2}},DayLuck={1,1.1,1.2,1.25,1.3,1.4,1.5}},Weather={Shown=4},World3Enabled=true,WorldsPerPlace=true,PlaceWorlds={["131229424545807"]=1,["74565627065408"]=2,["72971075819502"]=3},StealEnabled=true,StealProtectedSpecies={doomsday_behemoth=true,colossal_hydra=true},Tuning={Rate={Default=0.15,Buy=0.2,Equip=0.1,Pen=0.15,Sell=0.2,Index=0.1,Pets=0.1,Rebirth=1,Reward=0.5,Redeem=2,Settings=0.1,Robux=1,Training=0.3,Admin=0.05,Trade=0.15,TradeRequest=2,Steal=1,Gift=1,Weather=1,Fuse=0.5,Quest=0.3,Feedback=2,Strike=0.3,Meet=0.25,AutoClick=0.3,MaxId=64},Plot={PenReach=70,TrainingHeight=10,AtPlotMargin=4,PenTierFrom="legendary",PenTierStep=0.1,PenInset=1,FreePen=true,FullToastEvery=6,AutoCollectReport=20},Egg={HatchSlack=0.85},Reward={PlaytimeTick=10,MaxRewardAmount=1e+300},Boost={TickSeconds=1,MaxMinutes=1440}}}
GameData.Remotes = {"Cut","Training","Robux","PickUp","Pen","Buy","Equip","Egg","Pets","Sell","Index","Rebirth","Reward","Redeem","Settings","Admin","Notify","Effect","OpenWindow","Tutorial","Trade","Steal","Gift","Weather","Fuse","Quest","Feedback","Creator","Track","MiniGame","WatchAd","InviteNpc","Worlds","Catch"}
GameData.Attributes = {"AdAvailable","AdBoostUntil","AdBoostsLeft","AdReady","AtPlot","Aura","Auras","AutoClick","AutoDelete","Bag","BagCount","BagSize","BaseWalk","Blade","Blades","Boosts","BootProgress","Cash","CashLevel","CashMult","CashNext","CatchBall","Claimed","DailyDate","DailyDay","DailyNextDay","DailyTz","Encounter","Found","Income","IndexCount","IndexMult","Level","LevelNext","LevelStart","OnTraining","PenCount","PenSlots","Pens","PetSlots","PetStorage","PickupDistance","Plot","PlotLevel","PlotNext","PlayClaimed","PlayMinutes","Power","PowerMult","PowerPerClick","PowerPerSwing","Quests","Reach","RebirthLevel","RebirthProgress","RebirthSkip","Rebirths","Settings","Skin","Skins","SwingInterval","TrainingLevel","TrainingMult","TrainingNext","Tutorial","Uncollected","Upgrades","WheelNext","WheelSpins","WorldMax","Zone","ZoneMax","Weather","Event"}
GameData.Paths = {Remotes={"ReplicatedStorage","Remotes"},Plots={"Workspace","Map","Plots"},Plaza={"Workspace","Map","Plaza"},PlotPrefix="Plot",CollectPad="CollectPad",HomeTarget="HomeTarget",CircleBlades="CircleBlades",CircleSell="CircleSell",Spawn={0,3,-50}}
GameData.ClickMaxPerSecond = 4
GameData.Inferred = {RarityOrderSource="Data.Rarities array order",TrainingLevelsTruncatedAfter=126}
GameData.ById = {}
for _, categoryName in ipairs({"Rarities", "Blades", "Upgrades", "Auras", "Balls", "Plants", "Zones", "Worlds", "Animals", "Variants", "Eggs", "Pets", "Skins"}) do
	local map = {}
	for _, entry in ipairs(GameData[categoryName]) do
		map[entry.id] = entry
	end
	GameData.ById[categoryName] = map
end
GameData.RarityOrder = {}
GameData.RarityRank = {}
GameData.RarityRankByName = {}
GameData.RarityNames = {}
for index, entry in ipairs(GameData.Rarities) do
	GameData.RarityOrder[index] = entry.id
	GameData.RarityRank[entry.id] = index
	GameData.RarityRankByName[entry.name] = index
	GameData.RarityNames[index] = entry.name
end

local Formulas = {}
GameData.Formulas = Formulas

function Formulas.round2(value)
	if value == value and value > 0 and value ~= math.huge then
		local magnitude = math.log(value) / 2.302585092994046 + 1e-9
		local unit = 10 ^ (math.floor(magnitude) - 1)
		return math.floor(value / unit + 0.5) * unit
	end
	if value ~= math.huge then
		return 0
	end
	return value
end

function Formulas.clickInterval()
	return 1 / math.max(1, GameData.ClickMaxPerSecond)
end

function Formulas.rebirthLevel(rebirths)
	return GameData.Config.Rebirth.LevelStep * (rebirths + 1)
end

function Formulas.worldReached(worldMax)
	local reached = math.floor(tonumber(worldMax) or 1)
	return math.clamp(reached, 1, math.max(1, #GameData.Worlds))
end

function Formulas.upgradeMax(id)
	local upgrade = GameData.ById.Upgrades[id]
	if not upgrade then
		return 0
	end
	local base = #upgrade.levels - 1
	local upgradeConfig = GameData.Config.Upgrades
	if not upgradeConfig.Curves[id] then
		return base
	end
	return math.max(base, upgradeConfig.MaxLevel[id] or base)
end

function Formulas.upgradeLine(id, level)
	local upgrade = GameData.ById.Upgrades[id]
	if not upgrade or level < 0 or Formulas.upgradeMax(id) < level then
		return nil
	end
	local line = upgrade.levels[level + 1]
	if line then
		return line
	end
	local curve = GameData.Config.Upgrades.Curves[id]
	if not curve then
		return nil
	end
	local count = #upgrade.levels
	local last = upgrade.levels[count]
	local previous = upgrade.levels[count - 1] or last
	local exponent = curve[1] + curve[2] * level + curve[3] * level * level
	return {
		value = last.value + (last.value - previous.value) * (level - (count - 1)),
		price = Formulas.round2(math.exp(exponent)),
		robux = last.robux
	}
end

function Formulas.upgradeCost(id, level)
	local line = Formulas.upgradeLine(id, level + 1)
	if line then
		return line.price
	end
	return nil
end

function Formulas.upgradeInWorld(id, worldMax)
	local upgrade = GameData.ById.Upgrades[id]
	if not upgrade then
		return false
	end
	return (tonumber(upgrade.world) or 1) <= (tonumber(worldMax) or 1)
end

function Formulas.itemOpen(item, worldMax)
	local required = tonumber(item.world)
	if required then
		return required <= Formulas.worldReached(worldMax)
	end
	return true
end

function Formulas.eggCost(id, count)
	local egg = GameData.ById.Eggs[id]
	if egg and egg.price then
		return egg.price * (count or 1)
	end
	return nil
end

function Formulas.plotUpgradeCost(plotLevel)
	local entry = GameData.PlotLevels[plotLevel + 2]
	if entry then
		return entry.price
	end
	return nil
end

function Formulas.trainingCost(level)
	if GameData.Config.Training.MaxLevel <= level then
		return nil
	end
	if level <= 0 then
		return 0
	end
	local entry = GameData.TrainingLevels[level + 1]
	if entry then
		return entry.price
	end
	local last = GameData.TrainingLevels[#GameData.TrainingLevels]
	return Formulas.round2(last.price * 1.25 ^ (level + 1 - #GameData.TrainingLevels))
end

local RemoteSchema = {}
local function schemaEntry(name, kind, direction, params, minInterval, status, automate)
	RemoteSchema[name] = {
		path = "ReplicatedStorage.Remotes." .. name,
		kind = kind,
		direction = direction,
		params = params,
		minInterval = minInterval,
		status = status,
		automate = automate,
		instance = nil
	}
end
local rate = GameData.Config.Tuning.Rate
local function param(name, paramType, values)
	return {name = name, type = paramType, values = values}
end
schemaEntry("Cut", "RemoteEvent", "Client>Server", {param("mode", "string", {"auto"}), param("enabled", "boolean")}, Formulas.clickInterval(), "verified", true)
schemaEntry("Training", "RemoteEvent", "Client>Server", {param("action", "string", {"stop", "x2"})}, rate.Training, "verified", false)
schemaEntry("Robux", "RemoteEvent", "Client>Server", {param("productKey", "string")}, rate.Robux, "unverified", false)
schemaEntry("PickUp", "RemoteEvent", "Client>Server", {param("model", "Instance"), param("action", "string", {"meet", "leave", "bar"}), param("strength", "number")}, rate.Meet, "partially verified", false)
schemaEntry("Pen", "RemoteEvent", "Client>Server", {param("action", "string", {"place", "pin", "equipBest", "unequipAll"}), param("slot", "number")}, rate.Pen, "verified", true)
schemaEntry("Buy", "RemoteEvent", "Client>Server", {param("category", "string", {"training", "blade", "aura", "upgrade", "plot"}), param("id", "string")}, rate.Buy, "verified", true)
schemaEntry("Equip", "RemoteEvent", "Client>Server", {param("category", "string", {"blade", "aura", "skin", "pet", "unpet", "petsBest", "petsNone"}), param("id", "string")}, rate.Equip, "found in files, not in spy log", false)
schemaEntry("Egg", "RemoteEvent", "Client>Server", {param("eggId", "string"), param("count", "number", {1, GameData.Config.Eggs.Multi, GameData.Config.Eggs.SixOpen})}, rate.Default, "found in files, not in spy log", true)
schemaEntry("Pets", "RemoteEvent", "Client>Server", {param("action", "string", {"fuseAll", "delete", "lock", "autoDelete"}), param("target", "string")}, rate.Pets, "found in files, not in spy log", false)
schemaEntry("Sell", "RemoteEvent", "Client>Server", {param("action", "string", {"lock", "all"}), param("id", "string")}, rate.Sell, "unverified", false)
schemaEntry("Index", "RemoteEvent", "Client>Server", {param("action", "string", {"claim", "claimAll"}), param("variant", "string")}, rate.Index, "verified", true)
schemaEntry("Rebirth", "RemoteEvent", "Client>Server", {}, rate.Rebirth, "verified", true)
schemaEntry("Reward", "RemoteEvent", "Client>Server", {param("kind", "string", {"daily", "wheel", "playtime", "group", "offline", "tz", "leave"}), param("id", "string")}, rate.Reward, "verified", true)
schemaEntry("Redeem", "RemoteEvent", "Client>Server", {param("code", "string")}, rate.Redeem, "unverified", false)
schemaEntry("Settings", "RemoteEvent", "Client>Server", {param("key", "string"), param("value", "boolean")}, rate.Settings, "verified", false)
schemaEntry("Admin", "RemoteEvent", "Client>Server", {param("action", "string"), param("value", "string")}, rate.Admin, "unverified", false)
schemaEntry("Notify", "RemoteEvent", "Server>Client", {param("payload", "table")}, 0.1, "verified", false)
schemaEntry("Effect", "RemoteEvent", "Server>Client", {param("payload", "table")}, 0.1, "verified", false)
schemaEntry("OpenWindow", "RemoteEvent", "Server>Client", {param("windowName", "string")}, 0.1, "verified", false)
schemaEntry("Tutorial", "RemoteEvent", "Client>Server", {param("step", "string", {"introDone", "windowClosed"})}, rate.Default, "verified", false)
schemaEntry("Trade", "RemoteEvent", "Client>Server", {param("args", "variadic")}, rate.Trade, "unverified", false)
schemaEntry("Steal", "RemoteEvent", "Client>Server", {param("ownerId", "number"), param("slot", "number")}, rate.Steal, "found in files, not in spy log", false)
schemaEntry("Gift", "RemoteEvent", "Client>Server", {param("action", "string", {"choose", "cancel"}), param("target", "number")}, rate.Gift, "found in files, not in spy log", false)
schemaEntry("Weather", "RemoteEvent", "Client>Server", {param("action", "string", {"sacrifice"}), param("id", "string")}, rate.Weather, "found in files, not in spy log", false)
schemaEntry("Fuse", "RemoteEvent", "Client>Server", {param("action", "string", {"start", "claim"}), param("payload", "table")}, rate.Fuse, "partially verified", false)
schemaEntry("Quest", "RemoteEvent", "Client>Server", {param("action", "string", {"claim", "buy", "roll", "freeGift"}), param("id", "string")}, rate.Quest, "unverified", false)
schemaEntry("Feedback", "RemoteEvent", "Client>Server", {param("message", "string")}, rate.Feedback, "found in files, not in spy log", false)
schemaEntry("Creator", "RemoteEvent", "Client>Server", {param("action", "string", {"stats"})}, rate.Default, "found in files, not in spy log", false)
schemaEntry("Track", "RemoteEvent", "Client>Server", {param("event", "string", {"intro", "buy"}), param("detail", "string")}, rate.Default, "verified", false)
schemaEntry("MiniGame", "RemoteEvent", "Client>Server", {param("action", "string", {"start", "score", "lost", "top"}), param("id", "string"), param("score", "number")}, rate.Default, "found in files, not in spy log", false)
schemaEntry("WatchAd", "RemoteEvent", "Client>Server", {param("payload", "unknown")}, rate.Default, "unverified", false)
schemaEntry("InviteNpc", "RemoteEvent", "Client>Server", {param("payload", "unknown")}, rate.Default, "unverified", false)
schemaEntry("Worlds", "RemoteEvent", "Client>Server", {param("action", "string", {"go"}), param("world", "number", {1, 2, 3})}, rate.Default, "found in files, not in spy log", true)
schemaEntry("Catch", "RemoteEvent", "Client>Server", {param("action", "string", {"buy", "bar", "throw", "run", "auto", "wild"}), param("ballId", "string"), param("strength", "number")}, rate.Default, "partially verified", false)

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 8)
local remotesFound, remotesMissing = 0, {}
for name, schema in pairs(RemoteSchema) do
	local instance = remotesFolder and remotesFolder:FindFirstChild(name)
	if instance then
		schema.instance = instance
		remotesFound = remotesFound + 1
	else
		table.insert(remotesMissing, name)
	end
end

local function resolve(root, ...)
	local node = root
	for _, name in ipairs({...}) do
		if node == nil then
			return nil
		end
		local ok, child = pcall(function()
			return node:FindFirstChild(name)
		end)
		if not ok then
			return nil
		end
		node = child
	end
	return node
end

local function fire(remote, ...)
	if not remote then
		return false, nil
	end
	local args = table.pack(...)
	return pcall(function()
		if remote:IsA("RemoteFunction") then
			return remote:InvokeServer(table.unpack(args, 1, args.n))
		end
		remote:FireServer(table.unpack(args, 1, args.n))
		return true
	end)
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

local function notifyOnce(key, title, content, cooldown)
	local now = os.clock()
	if now - (notifyStamp[key] or -1000) < (cooldown or 8) then
		return
	end
	notifyStamp[key] = now
	Gui:Notify({Title = title, Content = content, Duration = 3})
end

local function sendRemote(name, ...)
	local schema = RemoteSchema[name]
	if not schema or not schema.automate then
		notifyOnce("unverified_" .. tostring(name), "Unverified", "Unverified: needs more data", 6)
		return false
	end
	if not schema.instance then
		notifyOnce("missing_" .. name, "Remote Missing", name .. " remote was not found", 10)
		return false
	end
	local now = os.clock()
	if now - (lastFired[name] or -1000) < schema.minInterval then
		return false
	end
	lastFired[name] = now
	local ok = fire(schema.instance, ...)
	return ok
end

local function setLoop(name, isActive, intervalFn, fn)
	generation[name] = (generation[name] or 0) + 1
	local myGeneration = generation[name]
	if not isActive or unloaded then
		return
	end
	task.spawn(function()
		while generation[name] == myGeneration and not unloaded do
			pcall(fn)
			local ok, interval = pcall(intervalFn)
			if not ok or type(interval) ~= "number" then
				interval = 0.5
			end
			task.wait(math.max(interval, 0.03))
		end
	end)
end

local function loopInterval(remoteName, getValue)
	return function()
		local floor = RemoteSchema[remoteName].minInterval
		local value = getValue and getValue() or 0
		return math.max(value, floor) + math.random() * 0.05
	end
end

local function attr(name, default)
	local value = player:GetAttribute(name)
	if value == nil then
		return default
	end
	return value
end

local function csvSet(text)
	local set = {}
	if type(text) == "string" then
		for item in string.gmatch(text, "[^,]+") do
			set[item] = true
		end
	end
	return set
end

local function readJson(name)
	local raw = player:GetAttribute(name)
	if type(raw) ~= "string" or raw == "" then
		return {}
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return {}
end

local function upgradeLevels()
	local levels = {}
	local raw = attr("Upgrades", "")
	if type(raw) == "string" then
		for id, level in string.gmatch(raw, "([%w_]+):(%d+)") do
			levels[id] = tonumber(level)
		end
	end
	return levels
end

local function throttled(name, interval)
	local now = os.clock()
	if now - (actionStamp[name] or -1000) < interval then
		return false
	end
	actionStamp[name] = now
	return true
end

local function formatNumber(value)
	if type(value) ~= "number" then
		return tostring(value)
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return tostring(value)
	end
	local text
	if math.abs(value) >= 1e15 or value % 1 == 0 then
		text = string.format("%.0f", value)
	else
		text = string.format("%.3f", value)
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
	end
	local sign, integer, fraction = string.match(text, "^(-?)(%d+)(.*)$")
	if not integer then
		return text
	end
	local reversed = string.reverse(integer)
	reversed = string.gsub(reversed, "(%d%d%d)", "%1,")
	integer = string.reverse(reversed)
	if string.sub(integer, 1, 1) == "," then
		integer = string.sub(integer, 2)
	end
	return sign .. integer .. fraction
end

local settings = {
	clickDelay = Formulas.clickInterval(),
	collectThreshold = 10000,
	minRarity = 1,
	upgradeSelection = {},
	indexVariant = "normal",
	includeRebirth = false,
	movementMethod = "Teleport",
	teleportTarget = "Collect Pad",
	tweenSpeed = 80,
	arrivalDistance = 4,
	moveTimeout = 12,
	usePathfinding = false,
	showMarker = true,
	clickDestination = false,
	eggId = GameData.Eggs[1].id,
	eggCount = 1,
	worldIndex = 1,
	walkSpeed = 32
}

local PRIORITY = {ManualClick = 90, ManualMove = 50, Collect = 30}
local movement = {token = 0, tween = nil}
local scheduler = {queue = {}, current = nil, busy = false, origin = nil, served = {}, keepPosition = false}
local characterController = {registrations = {}, original = nil}
local marker

local MovementEngine = {}

function MovementEngine.cancel()
	movement.token = movement.token + 1
	if movement.tween then
		pcall(function()
			movement.tween:Cancel()
			movement.tween:Destroy()
		end)
		movement.tween = nil
	end
	local _, humanoid, rootPart = getCharacter()
	if humanoid and rootPart then
		pcall(function()
			humanoid:MoveTo(rootPart.Position)
		end)
	end
end

local function jobAlive(job, token)
	if token ~= movement.token then
		return false
	end
	if job and job.cancelled then
		return false
	end
	return getCharacter() ~= nil
end

local function tweenTo(position, job, token)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	local distance = (rootPart.Position - position).Magnitude
	local duration = math.max(distance / math.max(settings.tweenSpeed, 1), 0.05)
	local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
	movement.tween = tween
	local finished = false
	local completedConnection = tween.Completed:Connect(function()
		finished = true
	end)
	tween:Play()
	local startedAt = os.clock()
	while not finished and jobAlive(job, token) and os.clock() - startedAt < duration + 2 do
		task.wait(0.05)
	end
	completedConnection:Disconnect()
	pcall(function()
		tween:Cancel()
		tween:Destroy()
	end)
	if movement.tween == tween then
		movement.tween = nil
	end
	if not jobAlive(job, token) then
		return false
	end
	local _, _, currentRoot = getCharacter()
	return currentRoot ~= nil and (currentRoot.Position - position).Magnitude <= settings.arrivalDistance + 2
end

local function walkTo(position, job, token)
	local _, humanoid, rootPart = getCharacter()
	if not humanoid then
		return false
	end
	local startedAt = os.clock()
	local lastIssue = 0
	local waypoints
	if settings.usePathfinding then
		local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
		local ok = pcall(function()
			path:ComputeAsync(rootPart.Position, position)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			waypoints = path:GetWaypoints()
		end
	end
	local waypointIndex = 1
	while jobAlive(job, token) and os.clock() - startedAt < settings.moveTimeout do
		local _, currentHumanoid, currentRoot = getCharacter()
		if not currentHumanoid then
			return false
		end
		if (currentRoot.Position - position).Magnitude <= settings.arrivalDistance then
			return true
		end
		local goal = position
		if waypoints and waypoints[waypointIndex] then
			local waypoint = waypoints[waypointIndex]
			goal = waypoint.Position
			if (currentRoot.Position - goal).Magnitude <= 3 then
				waypointIndex = waypointIndex + 1
				lastIssue = 0
				if waypoint.Action == Enum.PathWaypointAction.Jump then
					currentHumanoid.Jump = true
				end
			end
		end
		if os.clock() - lastIssue >= 1.5 or lastIssue == 0 then
			lastIssue = os.clock()
			currentHumanoid:MoveTo(goal)
		end
		task.wait(0.1)
	end
	return false
end

function MovementEngine.moveTo(position, options)
	options = options or {}
	local job = options.job
	local method = options.method or settings.movementMethod
	local character, _, rootPart = getCharacter()
	if not character then
		return false
	end
	movement.token = movement.token + 1
	local token = movement.token
	if movement.tween then
		pcall(function()
			movement.tween:Cancel()
			movement.tween:Destroy()
		end)
		movement.tween = nil
	end
	if method == "Teleport" then
		rootPart.CFrame = CFrame.new(position)
		return true
	end
	if method == "Tween" then
		return tweenTo(position, job, token)
	end
	if walkTo(position, job, token) then
		return true
	end
	if not jobAlive(job, token) then
		return false
	end
	return tweenTo(position, job, token)
end

local function removeJobs(predicate)
	for index = #scheduler.queue, 1, -1 do
		if predicate(scheduler.queue[index]) then
			table.remove(scheduler.queue, index)
		end
	end
end

local function cancelCurrentJob()
	if scheduler.current then
		scheduler.current.cancelled = true
	end
	MovementEngine.cancel()
end

local function submitJob(job)
	if unloaded then
		return false
	end
	if job.owner == "ManualClick" then
		removeJobs(function(queued)
			return queued.owner == "ManualClick"
		end)
	end
	for _, queued in ipairs(scheduler.queue) do
		if queued.owner == job.owner and queued.key == job.key then
			return false
		end
	end
	local current = scheduler.current
	if current and current.owner == job.owner and current.key == job.key and not current.cancelled then
		return false
	end
	table.insert(scheduler.queue, job)
	if current and not current.cancelled and job.priority > current.priority then
		if not current.requeued then
			current.requeued = true
			current.cancelled = true
			table.insert(scheduler.queue, {
				owner = current.owner,
				key = current.key,
				priority = current.priority,
				run = current.run,
				timeout = current.timeout,
				keepPosition = current.keepPosition,
				requeued = true
			})
		else
			current.cancelled = true
		end
		MovementEngine.cancel()
	end
	return true
end

local function pickJob()
	local best, bestIndex
	for index, job in ipairs(scheduler.queue) do
		if not best or job.priority > best.priority or (job.priority == best.priority and (scheduler.served[job.owner] or 0) < (scheduler.served[best.owner] or 0)) then
			best = job
			bestIndex = index
		end
	end
	if bestIndex then
		table.remove(scheduler.queue, bestIndex)
	end
	return best
end

local function schedulerTick()
	local job = pickJob()
	if not job then
		if scheduler.busy then
			scheduler.busy = false
			local origin = scheduler.origin
			scheduler.origin = nil
			if origin and not scheduler.keepPosition and getCharacter() then
				MovementEngine.moveTo(origin, {method = "Teleport"})
			end
			scheduler.keepPosition = false
		end
		return
	end
	if not scheduler.busy then
		scheduler.busy = true
		scheduler.keepPosition = false
		local _, _, rootPart = getCharacter()
		scheduler.origin = rootPart and rootPart.Position or nil
	end
	if job.keepPosition then
		scheduler.keepPosition = true
	end
	scheduler.current = job
	scheduler.served[job.owner] = os.clock()
	local done = false
	task.spawn(function()
		pcall(function()
			job.run(job)
		end)
		done = true
	end)
	local startedAt = os.clock()
	while not done and not unloaded and getCharacter() and os.clock() - startedAt < (job.timeout or 20) do
		task.wait(0.05)
	end
	if not done then
		job.cancelled = true
		MovementEngine.cancel()
	end
	scheduler.current = nil
	if marker and not scheduler.current then
		marker.Transparency = 1
	end
end

local function clearScheduler()
	scheduler.queue = {}
	cancelCurrentJob()
end

local function applyCharacterController()
	local _, humanoid = getCharacter()
	if not humanoid then
		return
	end
	local wanted
	for _, value in pairs(characterController.registrations) do
		if not wanted or value > wanted then
			wanted = value
		end
	end
	if wanted then
		if not characterController.original then
			characterController.original = humanoid.WalkSpeed
		end
		if humanoid.WalkSpeed ~= wanted then
			humanoid.WalkSpeed = wanted
		end
	elseif characterController.original then
		humanoid.WalkSpeed = characterController.original
		characterController.original = nil
	end
end

local function getTargetPosition(name)
	local plotName = GameData.Paths.PlotPrefix .. tostring(attr("Plot", 0))
	local plots = resolve(Workspace, "Map", "Plots")
	local plot = plots and plots:FindFirstChild(plotName)
	local plaza = resolve(Workspace, "Map", "Plaza")
	local part
	if name == "Collect Pad" then
		part = plot and plot:FindFirstChild(GameData.Paths.CollectPad)
	elseif name == "Home" then
		part = plot and plot:FindFirstChild(GameData.Paths.HomeTarget)
	elseif name == "Blades Circle" then
		part = plaza and plaza:FindFirstChild(GameData.Paths.CircleBlades, true)
	elseif name == "Sell Circle" then
		part = plaza and plaza:FindFirstChild(GameData.Paths.CircleSell, true)
	elseif name == "Lobby Spawn" then
		local spawn = GameData.Paths.Spawn
		return Vector3.new(spawn[1], spawn[2] + 3, spawn[3])
	end
	if part and part:IsA("BasePart") then
		return part.Position + Vector3.new(0, 3, 0)
	end
	return nil
end

local TELEPORT_TARGETS = {"Collect Pad", "Home", "Blades Circle", "Sell Circle", "Lobby Spawn"}

local Actions = {}

function Actions.click()
	if not getCharacter() then
		return false
	end
	return sendRemote("Cut")
end

function Actions.collect()
	if attr("Uncollected", 0) < settings.collectThreshold then
		return false
	end
	return submitJob({
		owner = "Collect",
		key = "pad",
		priority = PRIORITY.Collect,
		timeout = 25,
		run = function(job)
			local position = getTargetPosition("Collect Pad")
			if not position then
				notifyOnce("nopad", "Collect", "Collect pad was not found", 10)
				return false
			end
			if not MovementEngine.moveTo(position, {job = job}) then
				return false
			end
			task.wait(GameData.Config.Plot.CollectCooldown + 0.6)
			return true
		end
	})
end

function Actions.claim()
	local fired = false
	local now = os.time()
	local dailyDate = attr("DailyDate", 0)
	if now >= dailyDate + GameData.Config.Daily.CooldownHours * 3600 and throttled("claimDaily", 30) then
		fired = sendRemote("Reward", "daily") or fired
	end
	if (attr("WheelSpins", 0) > 0 or (attr("WheelNext", 0) > 0 and now >= attr("WheelNext", 0))) and throttled("claimWheel", 10) then
		fired = sendRemote("Reward", "wheel") or fired
	end
	local claimed = csvSet(attr("PlayClaimed", ""))
	local minutes = attr("PlayMinutes", 0)
	for _, entry in ipairs(GameData.Playtime) do
		if entry.minutes <= minutes and not claimed[entry.id] and throttled("claim_" .. entry.id, 15) then
			fired = sendRemote("Reward", "playtime", entry.id) or fired
			break
		end
	end
	return fired
end

function Actions.index()
	local found = readJson("Found")[settings.indexVariant]
	local claimed = readJson("Claimed")[settings.indexVariant]
	local foundCount = type(found) == "table" and #found or 0
	local claimedCount = type(claimed) == "table" and #claimed or 0
	if foundCount > claimedCount and throttled("claimIndex", 5) then
		return sendRemote("Index", "claimAll", settings.indexVariant)
	end
	return false
end

function Actions.buyTraining()
	local level = attr("TrainingLevel", 0)
	if level >= GameData.Config.Training.MaxLevel then
		return false
	end
	local cost = attr("TrainingNext", nil)
	if type(cost) ~= "number" then
		cost = Formulas.trainingCost(level)
	end
	if type(cost) ~= "number" or cost <= 0 or cost > attr("Cash", 0) then
		return false
	end
	return sendRemote("Buy", "training")
end

function Actions.buyPlot()
	local cost = attr("PlotNext", nil)
	if type(cost) ~= "number" then
		cost = Formulas.plotUpgradeCost(attr("PlotLevel", 0))
	end
	if type(cost) ~= "number" or cost <= 0 or cost > attr("Cash", 0) then
		return false
	end
	return sendRemote("Buy", "plot")
end

function Actions.buyUpgrade()
	local levels = upgradeLevels()
	local worldMax = attr("WorldMax", 1)
	local cash = attr("Cash", 0)
	local chosenId, chosenCost
	local hasSelection = next(settings.upgradeSelection) ~= nil
	for _, upgrade in ipairs(GameData.Upgrades) do
		local id = upgrade.id
		if not hasSelection or settings.upgradeSelection[upgrade.name] then
			local level = levels[id] or 0
			if level < Formulas.upgradeMax(id) and Formulas.upgradeInWorld(id, worldMax) then
				local cost = Formulas.upgradeCost(id, level)
				if cost and cost <= cash and (not chosenCost or cost < chosenCost) then
					chosenId, chosenCost = id, cost
				end
			end
		end
	end
	if not chosenId then
		return false
	end
	return sendRemote("Buy", "upgrade", chosenId)
end

local function bestShopItem(list, ownedSet, currentId, byId)
	local worldMax = attr("WorldMax", 1)
	local cash = attr("Cash", 0)
	local currentPower = (byId[currentId] and byId[currentId].power) or 0
	local best
	for _, item in ipairs(list) do
		local rank = GameData.RarityRank[item.rarity]
		if rank and rank >= settings.minRarity and not ownedSet[item.id] and type(item.price) == "number" and item.price > 0 and item.price <= cash and type(item.power) == "number" and item.power > currentPower and Formulas.itemOpen(item, worldMax) and not item.exclusive then
			if not best or item.power > best.power then
				best = item
			end
		end
	end
	return best
end

function Actions.buyBlade()
	local best = bestShopItem(GameData.Blades, csvSet(attr("Blades", "")), attr("Blade", ""), GameData.ById.Blades)
	if best then
		return sendRemote("Buy", "blade", best.id)
	end
	return false
end

function Actions.buyAura()
	local best = bestShopItem(GameData.Auras, csvSet(attr("Auras", "")), attr("Aura", ""), GameData.ById.Auras)
	if best then
		return sendRemote("Buy", "aura", best.id)
	end
	return false
end

function Actions.rebirth()
	local rebirths = attr("Rebirths", 0)
	if rebirths >= GameData.Config.Rebirth.Max then
		return false
	end
	local needed = attr("RebirthLevel", Formulas.rebirthLevel(rebirths))
	if attr("Level", 1) < needed then
		return false
	end
	return sendRemote("Rebirth")
end

function Actions.hatch()
	local cost = Formulas.eggCost(settings.eggId, settings.eggCount)
	if not cost or cost > attr("Cash", 0) then
		return false
	end
	return sendRemote("Egg", settings.eggId, settings.eggCount)
end

local PURCHASE_CHAIN = {Actions.buyTraining, Actions.buyUpgrade, Actions.buyBlade, Actions.buyAura, Actions.buyPlot}

function Actions.progressTick()
	Actions.claim()
	Actions.index()
	Actions.click()
	Actions.collect()
	for _, action in ipairs(PURCHASE_CHAIN) do
		if action() then
			return
		end
	end
	if settings.includeRebirth then
		Actions.rebirth()
	end
end

local function registerToggle(name, toggleObject)
	automationToggles[name] = toggleObject
	return toggleObject
end

local function hideMarker()
	if marker then
		marker.Transparency = 1
	end
end

local function showMarker(position)
	if not settings.showMarker then
		return
	end
	if not marker then
		marker = Instance.new("Part")
		marker.Name = "BulbDestinationMarker"
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.6, 1.6, 1.6)
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(0, 200, 220)
		marker.Parent = Workspace
	end
	marker.Position = position
	marker.Transparency = 0.2
end

connections[#connections + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not settings.clickDestination or unloaded then
		return
	end
	local inputType = input.UserInputType
	if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
		return
	end
	local camera = Workspace.CurrentCamera
	local character, humanoid, rootPart = getCharacter()
	if not camera or not character then
		return
	end
	local ray
	if inputType == Enum.UserInputType.Touch then
		ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
	else
		local location = UserInputService:GetMouseLocation()
		ray = camera:ViewportPointToRay(location.X, location.Y)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 5 then
		notifyOnce("nodest", "Click Destination", "No valid destination", 4)
		return
	end
	local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
	showMarker(result.Position + Vector3.new(0, 1, 0))
	submitJob({
		owner = "ManualClick",
		key = "click",
		priority = PRIORITY.ManualClick,
		timeout = settings.moveTimeout + 8,
		keepPosition = true,
		run = function(job)
			local arrived = MovementEngine.moveTo(destination, {job = job})
			hideMarker()
			return arrived
		end
	})
end)

connections[#connections + 1] = player.CharacterAdded:Connect(function()
	movement.token = movement.token + 1
	characterController.original = nil
	scheduler.origin = nil
end)

if RemoteSchema.Effect.instance then
	connections[#connections + 1] = RemoteSchema.Effect.instance.OnClientEvent:Connect(function(payload)
		if type(payload) == "table" and (payload.kind == "rebirth" or payload.kind == "bought" or payload.kind == "collect") then
			statsDirty = true
		end
	end)
end

local function sortedLines(entries)
	table.sort(entries, function(a, b)
		return a.name < b.name
	end)
	local lines = {}
	for _, entry in ipairs(entries) do
		table.insert(lines, entry.name .. ": " .. entry.text)
	end
	return table.concat(lines, "\n")
end

local function valueText(value)
	local kind = typeof(value)
	if kind == "number" then
		return formatNumber(value)
	end
	if kind == "string" then
		if #value > 90 then
			return string.sub(value, 1, 90) .. "..."
		end
		return value
	end
	if kind == "boolean" then
		return tostring(value)
	end
	return kind
end

local function bindLeaderstats()
	local folder = player:FindFirstChild("leaderstats")
	if folder == boundStatsFolder then
		return
	end
	for _, connection in ipairs(statConnections) do
		connection:Disconnect()
	end
	statConnections = {}
	boundStatsFolder = folder
	statsDirty = true
	if not folder then
		return
	end
	local function bindStat(stat)
		if stat:IsA("ValueBase") then
			table.insert(statConnections, stat.Changed:Connect(function()
				statsDirty = true
			end))
		end
	end
	for _, stat in ipairs(folder:GetChildren()) do
		bindStat(stat)
	end
	table.insert(statConnections, folder.ChildAdded:Connect(function(stat)
		bindStat(stat)
		statsDirty = true
	end))
	table.insert(statConnections, folder.ChildRemoved:Connect(function()
		statsDirty = true
	end))
end

task.spawn(function()
	player:WaitForChild("leaderstats", 10)
	if not unloaded then
		bindLeaderstats()
	end
end)
connections[#connections + 1] = player.ChildAdded:Connect(function(child)
	if child.Name == "leaderstats" then
		bindLeaderstats()
	end
end)
connections[#connections + 1] = player.AttributeChanged:Connect(function()
	statsDirty = true
end)

local function goalLines()
	local lines = {}
	local rebirths = attr("Rebirths", 0)
	local level = attr("Level", 1)
	local needLevel = attr("RebirthLevel", Formulas.rebirthLevel(rebirths))
	table.insert(lines, "Rebirth: Level " .. formatNumber(level) .. " / " .. formatNumber(needLevel) .. " (remaining " .. formatNumber(math.max(needLevel - level, 0)) .. ")")
	local cash = attr("Cash", 0)
	local trainingCost = attr("TrainingNext", nil)
	if type(trainingCost) ~= "number" then
		trainingCost = Formulas.trainingCost(attr("TrainingLevel", 0))
	end
	if type(trainingCost) == "number" then
		table.insert(lines, "Training: cost " .. formatNumber(trainingCost) .. ", cash " .. formatNumber(cash) .. " (remaining " .. formatNumber(math.max(trainingCost - cash, 0)) .. ")")
	end
	local plotCost = attr("PlotNext", nil)
	if type(plotCost) == "number" and plotCost > 0 then
		table.insert(lines, "Plot: cost " .. formatNumber(plotCost) .. ", cash " .. formatNumber(cash) .. " (remaining " .. formatNumber(math.max(plotCost - cash, 0)) .. ")")
	end
	local levels = upgradeLevels()
	local nextUpgrade, nextCost
	for _, upgrade in ipairs(GameData.Upgrades) do
		local current = levels[upgrade.id] or 0
		if current < Formulas.upgradeMax(upgrade.id) and Formulas.upgradeInWorld(upgrade.id, attr("WorldMax", 1)) then
			local cost = Formulas.upgradeCost(upgrade.id, current)
			if cost and (not nextCost or cost < nextCost) then
				nextUpgrade, nextCost = upgrade.name, cost
			end
		end
	end
	if nextUpgrade then
		table.insert(lines, "Upgrade " .. nextUpgrade .. ": cost " .. formatNumber(nextCost) .. " (remaining " .. formatNumber(math.max(nextCost - cash, 0)) .. ")")
	end
	local owned = csvSet(attr("Blades", ""))
	for _, blade in ipairs(GameData.Blades) do
		if not owned[blade.id] and type(blade.price) == "number" and blade.price > 0 and not blade.exclusive then
			local open = Formulas.itemOpen(blade, attr("WorldMax", 1))
			table.insert(lines, "Next blade " .. blade.name .. ": cost " .. formatNumber(blade.price) .. (open and "" or " (world locked)") .. " (remaining " .. formatNumber(math.max(blade.price - cash, 0)) .. ")")
			break
		end
	end
	local worldMax = Formulas.worldReached(attr("WorldMax", 1))
	local nextWorld = GameData.Worlds[worldMax + 1]
	if nextWorld then
		local previous = GameData.Worlds[worldMax]
		local zoneNeed = previous and previous.lastZone or (nextWorld.firstZone - 1)
		local zoneNow = attr("ZoneMax", 1)
		table.insert(lines, "World " .. nextWorld.name .. ": zone " .. formatNumber(zoneNow) .. " / " .. formatNumber(zoneNeed) .. " (remaining " .. formatNumber(math.max(zoneNeed - zoneNow, 0)) .. ")")
	end
	return table.concat(lines, "\n")
end

local function confirmThen(title, message, confirmText, action)
	Gui:ConfirmationAction({
		Title = title,
		Message = message,
		ConfirmText = confirmText,
		CancelText = "Cancel",
		OnConfirm = action
	})
end

if remotesFolder then
	local missingText = #remotesMissing > 0 and (" Missing: " .. table.concat(remotesMissing, ", ", 1, math.min(3, #remotesMissing))) or ""
	Gui:Notify({Title = "Startup Check", Content = "Remotes found: " .. remotesFound .. ", missing: " .. #remotesMissing .. "." .. missingText, Duration = 4})
else
	Gui:Notify({Title = "Startup Check", Content = "Remotes folder not found. Controls will do nothing.", Duration = 4})
end

local function createDropdown(tab, config)
	local dropdown = tab:CreateDropdown(config)
	local ok, selected = pcall(function()
		return dropdown.State()
	end)
	if ok and selected ~= nil then
		pcall(config.Callback, selected)
	end
	return dropdown
end

local statsTab = Window:CreateTab("Statistics", 4483362458)
local _, _, _, leaderParagraph = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
local _, _, _, attributeParagraph = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})

local farmTab = Window:CreateTab("Auto Farm", 4483362458)
farmTab:CreateSection({Name = "Farming", Description = "Cut plants and collect cash"})
registerToggle("AutoClick", farmTab:CreateToggle({
	Name = "Auto Click (Cut)",
	Description = "Fires the Cut remote at the game's click rate. Stand inside a farm zone.",
	Flag = "CP_AutoClick",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoClick", state, loopInterval("Cut", function() return settings.clickDelay end), Actions.click)
	end
}))
farmTab:CreateSlider({
	Name = "Click Delay",
	Description = "Seconds between cuts. Never below the game's 4 clicks per second limit.",
	Range = {0.25, 2},
	Increment = 0.05,
	CurrentValue = settings.clickDelay,
	Suffix = "s",
	Flag = "CP_ClickDelay",
	Callback = function(value)
		settings.clickDelay = value
	end
})
registerToggle("AutoCollect", farmTab:CreateToggle({
	Name = "Auto Collect",
	Description = "Moves to your collect pad when uncollected cash passes the threshold. Proximity activation is not fully verified.",
	Flag = "CP_AutoCollect",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoCollect", state, function() return 1.5 end, Actions.collect)
		if not state then
			removeJobs(function(job)
				return job.owner == "Collect"
			end)
		end
	end
}))
farmTab:CreateSlider({
	Name = "Collect Threshold",
	Description = "Minimum uncollected cash before a collect trip is queued.",
	Range = {0, 100000000},
	Increment = 10000,
	CurrentValue = settings.collectThreshold,
	Flag = "CP_CollectThreshold",
	Callback = function(value)
		settings.collectThreshold = value
	end
})
farmTab:CreateSection({Name = "Rewards", Description = "Daily, wheel, playtime and index"})
registerToggle("AutoClaim", farmTab:CreateToggle({
	Name = "Auto Claim Rewards",
	Description = "Claims daily, wheel spins and playtime rewards when ready.",
	Flag = "CP_AutoClaim",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoClaim", state, loopInterval("Reward", function() return 2 end), Actions.claim)
	end
}))
local variantOptions = {}
for _, variant in ipairs(GameData.Variants) do
	if variant.indexTab then
		table.insert(variantOptions, variant.id)
	end
end
createDropdown(farmTab, {
	Name = "Index Variant",
	Description = "Variant tab used by Auto Claim Index.",
	Options = variantOptions,
	CurrentOption = "normal",
	Flag = "CP_IndexVariant",
	Callback = function(option)
		settings.indexVariant = option
	end
})
registerToggle("AutoIndex", farmTab:CreateToggle({
	Name = "Auto Claim Index",
	Description = "Claims all index bonuses for the selected variant when new entries are found.",
	Flag = "CP_AutoIndex",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoIndex", state, loopInterval("Index", function() return 3 end), Actions.index)
	end
}))

local shopTab = Window:CreateTab("Shop and Eggs", 4483362458)
shopTab:CreateSection({Name = "Purchases", Description = "Buys only what you can afford and have unlocked"})
createDropdown(shopTab, {
	Name = "Minimum Rarity",
	Description = "Blades and auras below this rarity are skipped before buying.",
	Options = GameData.RarityNames,
	CurrentOption = GameData.RarityNames[1],
	Flag = "CP_MinRarity",
	Callback = function(option)
		settings.minRarity = GameData.RarityRankByName[option] or 1
	end
})
local upgradeNames = {}
for _, upgrade in ipairs(GameData.Upgrades) do
	table.insert(upgradeNames, upgrade.name)
end
createDropdown(shopTab, {
	Name = "Upgrade Selection",
	Description = "Upgrades to auto buy. Leave empty to include all.",
	Options = upgradeNames,
	MultipleOptions = true,
	Flag = "CP_UpgradeSelection",
	Callback = function(selection)
		local copy = {}
		for name, chosen in pairs(selection) do
			if chosen then
				copy[name] = true
			end
		end
		settings.upgradeSelection = copy
	end
})
registerToggle("AutoUpgrades", shopTab:CreateToggle({
	Name = "Auto Buy Upgrades",
	Description = "Buys the cheapest affordable upgrade level.",
	Flag = "CP_AutoUpgrades",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoUpgrades", state, loopInterval("Buy", function() return 0.5 end), Actions.buyUpgrade)
	end
}))
registerToggle("AutoBlades", shopTab:CreateToggle({
	Name = "Auto Buy Blades",
	Description = "Buys the strongest affordable unlocked blade that beats your current one.",
	Flag = "CP_AutoBlades",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoBlades", state, loopInterval("Buy", function() return 0.8 end), Actions.buyBlade)
	end
}))
registerToggle("AutoAuras", shopTab:CreateToggle({
	Name = "Auto Buy Auras",
	Description = "Buys the strongest affordable unlocked aura that beats your current one.",
	Flag = "CP_AutoAuras",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoAuras", state, loopInterval("Buy", function() return 0.8 end), Actions.buyAura)
	end
}))
registerToggle("AutoPlot", shopTab:CreateToggle({
	Name = "Auto Upgrade Plot",
	Description = "Buys the next plot level when you can afford it.",
	Flag = "CP_AutoPlot",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoPlot", state, loopInterval("Buy", function() return 1 end), Actions.buyPlot)
	end
}))

local trainingTab = Window:CreateTab("Training", 4483362458)
trainingTab:CreateSection({Name = "Training", Description = "Farm zone training levels"})
registerToggle("AutoTraining", trainingTab:CreateToggle({
	Name = "Auto Buy Training",
	Description = "Buys the next training level using the live TrainingNext price.",
	Flag = "CP_AutoTraining",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoTraining", state, loopInterval("Buy", function() return 0.5 end), Actions.buyTraining)
	end
}))
trainingTab:CreateButton({
	Name = "Stop Training",
	Description = "Sends the stop command the game uses when you leave the training seat.",
	Interact = "Stop",
	Callback = function()
		RemoteSchema.Training.automate = true
		sendRemote("Training", "stop")
		RemoteSchema.Training.automate = false
	end
})

local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
progressTab:CreateSection({Name = "Progress", Description = "Follows earn, spend, unlock, rebirth"})
registerToggle("AutoProgress", progressTab:CreateToggle({
	Name = "Auto Progress",
	Description = "Runs claims, clicking, collecting and one purchase per tick in game order.",
	Flag = "CP_AutoProgress",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoProgress", state, loopInterval("Cut", function() return settings.clickDelay end), Actions.progressTick)
	end
}))
progressTab:CreateToggle({
	Name = "Include Rebirth In Auto Progress",
	Description = "When ON, Auto Progress also rebirths once the level requirement is met.",
	Flag = "CP_IncludeRebirth",
	CurrentValue = false,
	Callback = function(state)
		settings.includeRebirth = state
	end
})
registerToggle("AutoRebirth", progressTab:CreateToggle({
	Name = "Auto Rebirth",
	Description = "Rebirths as soon as your level reaches the requirement.",
	Flag = "CP_AutoRebirth",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoRebirth", state, loopInterval("Rebirth", function() return 2 end), Actions.rebirth)
	end
}))
progressTab:CreateButton({
	Name = "Rebirth Now",
	Description = "Rebirth once if the level requirement is met.",
	Interact = "Rebirth",
	Callback = function()
		confirmThen("Rebirth", "Rebirth now? Progress resets according to the game rules.", "Rebirth", function()
			if not Actions.rebirth() then
				Gui:Notify({Title = "Rebirth", Content = "Requirement not met yet", Duration = 3})
			end
		end)
	end
})
local _, _, _, goalParagraph = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})

local teleportTab = Window:CreateTab("Teleport", 4483362458)
teleportTab:CreateSection({Name = "Movement", Description = "All movement goes through one scheduler"})
createDropdown(teleportTab, {
	Name = "Movement Method",
	Description = "How the character travels to destinations.",
	Options = {"Teleport", "Tween", "Click To Move"},
	CurrentOption = "Teleport",
	Flag = "CP_MovementMethod",
	Callback = function(option)
		settings.movementMethod = option
	end
})
createDropdown(teleportTab, {
	Name = "Teleport Target",
	Description = "Destination used by Move To Selected.",
	Options = TELEPORT_TARGETS,
	CurrentOption = "Collect Pad",
	Flag = "CP_TeleportTarget",
	Callback = function(option)
		settings.teleportTarget = option
	end
})
teleportTab:CreateToggle({
	Name = "Click Destination",
	Description = "When ON, your next click or tap sets a destination. OFF by default so game clicks are never hijacked.",
	Flag = "CP_ClickDestination",
	CurrentValue = false,
	Callback = function(state)
		settings.clickDestination = state
		if not state then
			removeJobs(function(job)
				return job.owner == "ManualClick"
			end)
			hideMarker()
		end
	end
})
teleportTab:CreateToggle({
	Name = "Show Destination Marker",
	Description = "Shows a small marker at the clicked destination.",
	Flag = "CP_ShowMarker",
	CurrentValue = true,
	Callback = function(state)
		settings.showMarker = state
		if not state then
			hideMarker()
		end
	end
})
teleportTab:CreateToggle({
	Name = "Use Pathfinding",
	Description = "Click To Move follows pathfinding waypoints instead of a straight line.",
	Flag = "CP_UsePathfinding",
	CurrentValue = false,
	Callback = function(state)
		settings.usePathfinding = state
	end
})
teleportTab:CreateSlider({
	Name = "Tween Speed",
	Description = "Studs per second for Tween and fallback movement.",
	Range = {10, 300},
	Increment = 5,
	CurrentValue = settings.tweenSpeed,
	Flag = "CP_TweenSpeed",
	Callback = function(value)
		settings.tweenSpeed = value
	end
})
teleportTab:CreateSlider({
	Name = "Arrival Distance",
	Description = "How close counts as arrived.",
	Range = {1, 20},
	Increment = 1,
	CurrentValue = settings.arrivalDistance,
	Suffix = " studs",
	Flag = "CP_ArrivalDistance",
	Callback = function(value)
		settings.arrivalDistance = value
	end
})
teleportTab:CreateSlider({
	Name = "Move Timeout",
	Description = "Seconds before a walking move falls back to Tween.",
	Range = {3, 60},
	Increment = 1,
	CurrentValue = settings.moveTimeout,
	Suffix = "s",
	Flag = "CP_MoveTimeout",
	Callback = function(value)
		settings.moveTimeout = value
	end
})
teleportTab:CreateButton({
	Name = "Move To Selected",
	Description = "Moves to the selected target with the selected method.",
	Interact = "Go",
	Callback = function()
		local target = settings.teleportTarget
		if not getTargetPosition(target) then
			Gui:Notify({Title = "Teleport", Content = target .. " was not found", Duration = 3})
			return
		end
		submitJob({
			owner = "ManualMove",
			key = target,
			priority = PRIORITY.ManualMove,
			timeout = settings.moveTimeout + 8,
			keepPosition = true,
			run = function(job)
				local position = getTargetPosition(target)
				if not position then
					return false
				end
				return MovementEngine.moveTo(position, {job = job})
			end
		})
	end
})
teleportTab:CreateButton({
	Name = "Cancel Movement",
	Description = "Cancels the manual click job and the current manual movement.",
	Interact = "Cancel",
	Callback = function()
		removeJobs(function(job)
			return job.owner == "ManualClick" or job.owner == "ManualMove"
		end)
		local current = scheduler.current
		if current and (current.owner == "ManualClick" or current.owner == "ManualMove") then
			cancelCurrentJob()
		end
		hideMarker()
	end
})

local utilsTab = Window:CreateTab("Utils", 4483362458)
utilsTab:CreateSection({Name = "Utilities", Description = "Anti AFK and global stop"})
utilsTab:CreateToggle({
	Name = "Anti AFK",
	Description = "Prevents idle kicks using the executor's VirtualUser when available.",
	Flag = "CP_AntiAfk",
	CurrentValue = false,
	Callback = function(state)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if state then
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				idleConn = player.Idled:Connect(function()
					virtualUser:CaptureController()
					virtualUser:ClickButton2(Vector2.new())
				end)
			end)
		end
	end
})
utilsTab:CreateButton({
	Name = "Stop All Automation",
	Description = "Turns off every automation, clears the movement queue and releases character overrides.",
	Interact = "Stop",
	Callback = function()
		for _, toggleObject in pairs(automationToggles) do
			pcall(function()
				toggleObject.Set(false)
			end)
		end
		for name in pairs(generation) do
			if name ~= "MovementScheduler" and name ~= "CharacterController" and name ~= "StatisticsRefresh" and name ~= "GoalRefresh" and name ~= "StatisticsHeartbeat" then
				generation[name] = generation[name] + 1
			end
		end
		clearScheduler()
		characterController.registrations = {}
		hideMarker()
	end
})

local experimentalTab = Window:CreateTab("Experimental", 4483362458)
experimentalTab:CreateSection({Name = "Warning", Description = "May desync or be rejected by the server"})
experimentalTab:CreateToggle({
	Name = "Walk Speed Override",
	Description = "Experimental: the server may reset WalkSpeed. Applied through the character controller.",
	Flag = "CP_WalkOverride",
	CurrentValue = false,
	Callback = function(state)
		characterController.registrations.WalkSpeed = state and settings.walkSpeed or nil
	end
})
experimentalTab:CreateSlider({
	Name = "Walk Speed",
	Description = "Desired WalkSpeed while the override is ON.",
	Range = {16, 120},
	Increment = 1,
	CurrentValue = settings.walkSpeed,
	Flag = "CP_WalkSpeed",
	Callback = function(value)
		settings.walkSpeed = value
		if characterController.registrations.WalkSpeed then
			characterController.registrations.WalkSpeed = value
		end
	end
})
experimentalTab:CreateToggle({
	Name = "Server Auto Click",
	Description = "Experimental: asks the server to auto click (may need a game perk).",
	Flag = "CP_ServerAutoClick",
	CurrentValue = false,
	Callback = function(state)
		sendRemote("Cut", "auto", state)
	end
})
local eggNames, eggIdByName = {}, {}
for _, egg in ipairs(GameData.Eggs) do
	table.insert(eggNames, egg.name)
	eggIdByName[egg.name] = egg.id
end
createDropdown(experimentalTab, {
	Name = "Egg",
	Description = "Egg used by Auto Hatch.",
	Options = eggNames,
	CurrentOption = eggNames[1],
	Flag = "CP_Egg",
	Callback = function(option)
		settings.eggId = eggIdByName[option] or settings.eggId
	end
})
createDropdown(experimentalTab, {
	Name = "Egg Count",
	Description = "How many eggs per hatch (values from game config).",
	Options = {"1", tostring(GameData.Config.Eggs.Multi), tostring(GameData.Config.Eggs.SixOpen)},
	CurrentOption = "1",
	Flag = "CP_EggCount",
	Callback = function(option)
		settings.eggCount = tonumber(option) or 1
	end
})
registerToggle("AutoHatch", experimentalTab:CreateToggle({
	Name = "Auto Hatch",
	Description = "Experimental: the server may require you to stand near the egg stand.",
	Flag = "CP_AutoHatch",
	CurrentValue = false,
	Callback = function(state)
		setLoop("AutoHatch", state, loopInterval("Egg", function() return 1.5 end), Actions.hatch)
	end
}))
local worldNames = {}
for _, world in ipairs(GameData.Worlds) do
	table.insert(worldNames, world.name)
end
createDropdown(experimentalTab, {
	Name = "World",
	Description = "World used by Go To World.",
	Options = worldNames,
	CurrentOption = worldNames[1],
	Flag = "CP_World",
	Callback = function(option)
		for index, name in ipairs(worldNames) do
			if name == option then
				settings.worldIndex = index
			end
		end
	end
})
experimentalTab:CreateButton({
	Name = "Go To World",
	Description = "Experimental: travels to a world you have already reached.",
	Interact = "Go",
	Callback = function()
		if settings.worldIndex > Formulas.worldReached(attr("WorldMax", 1)) then
			Gui:Notify({Title = "World", Content = "World not unlocked yet", Duration = 3})
			return
		end
		confirmThen("Go To World", "Travel to " .. worldNames[settings.worldIndex] .. "?", "Go", function()
			sendRemote("Worlds", "go", settings.worldIndex)
		end)
	end
})
experimentalTab:CreateButton({
	Name = "Equip Best Animals",
	Description = "Sends the pen equip best command seen in the game log.",
	Interact = "Equip",
	Callback = function()
		sendRemote("Pen", "equipBest")
	end
})
for _, label in ipairs({"Auto Catch", "Auto Sell", "Auto Quests"}) do
	experimentalTab:CreateButton({
		Name = label,
		Description = "Unverified: argument semantics are not fully known, so this does nothing.",
		Interact = "Run",
		Callback = function()
			Gui:Notify({Title = label, Content = "Unverified: needs more data", Duration = 3})
		end
	})
end

setLoop("MovementScheduler", true, function() return 0.1 end, schedulerTick)
setLoop("CharacterController", true, function() return 0.25 end, applyCharacterController)
setLoop("StatisticsRefresh", true, function() return 0.7 end, function()
	if not statsDirty then
		return
	end
	statsDirty = false
	local stats = {}
	local folder = player:FindFirstChild("leaderstats")
	if folder then
		for _, stat in ipairs(folder:GetChildren()) do
			if stat:IsA("ValueBase") then
				table.insert(stats, {name = stat.Name, text = valueText(stat.Value)})
			end
		end
	end
	leaderParagraph:SetContent(#stats > 0 and sortedLines(stats) or "No data")
	local attributes = {}
	for name, value in pairs(player:GetAttributes()) do
		table.insert(attributes, {name = name, text = valueText(value)})
	end
	attributeParagraph:SetContent(#attributes > 0 and sortedLines(attributes) or "No data")
end)
setLoop("GoalRefresh", true, function() return 1 end, function()
	goalParagraph:SetContent(goalLines())
end)
setLoop("StatisticsHeartbeat", true, function() return 2 end, function()
	statsDirty = true
	bindLeaderstats()
end)

local function unload()
	unloaded = true
	for name in pairs(generation) do
		generation[name] = generation[name] + 1
	end
	clearScheduler()
	characterController.registrations = {}
	applyCharacterController()
	for _, connection in ipairs(connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	connections = {}
	for _, connection in ipairs(statConnections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	statConnections = {}
	if idleConn then
		idleConn:Disconnect()
		idleConn = nil
	end
	if marker then
		marker:Destroy()
		marker = nil
	end
end

return {
	Tabs = {statsTab, farmTab, shopTab, trainingTab, progressTab, teleportTab, utilsTab, experimentalTab},
	Unload = unload
}
end

return Framework