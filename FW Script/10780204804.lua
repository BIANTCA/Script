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

local GameData = {}
GameData.Inferred = {}
GameData.Formulas = {}
GameData.Zones = {Gauge={Max=20,Min=0},List={{Emoji="🌼",Ground={nil,nil},Id="Z01",Length=200,Name="Meadow",Power=0},{Emoji="🍂",Ground={nil,nil},Id="Z02",Length=200,Name="Autumn Woods",Power=25},{Emoji="🏡",Ground={nil,nil},Id="Z03",Length=200,Name="Lakeside Town",Power=75},{Emoji="🏙️",Ground={nil,nil},Id="Z04",Length=200,Name="Big City",Power=140},{Emoji="🏖️",Ground={nil,nil},Id="Z05",Length=200,Name="Coral Beach",Power=225},{Emoji="🌵",Ground={nil,nil},Id="Z06",Length=200,Name="Dusty Dunes",Power=330},{Emoji="🏔️",Ground={nil,nil},Id="Z07",Length=200,Name="Snowy Peaks",Power=460},{Emoji="🌴",Ground={nil,nil},Id="Z08",Length=200,Name="Lost Jungle",Power=615},{Emoji="👻",Ground={nil,nil},Id="Z09",Length=200,Name="Haunted Swamp",Power=800},{Emoji="🌋",Ground={nil,nil},Id="Z10",Length=200,Name="Volcano",Power=1015},{Emoji="☁️",Ground={nil,nil},Id="Z11",Length=200,Name="Sky Kingdom",Power=1260},{Emoji="🚀",Ground={nil,nil},Id="Z12",Length=200,Name="Outer Space",Power=1540},{Emoji="🌃",Ground={nil,nil},Id="Z13",Length=200,Name="Neon City",Power=1850},{Emoji="🔱",Ground={nil,nil},Id="Z14",Length=200,Name="Atlantis",Power=2195},{Emoji="⚡",Ground={nil,nil},Id="Z15",Length=200,Name="Realm of Gods",Power=2575}},MaxPower=2990,Order={Z01=1,Z02=2,Z03=3,Z04=4,Z05=5,Z06=6,Z07=7,Z08=8,Z09=9,Z10=10,Z11=11,Z12=12,Z13=13,Z14=14,Z15=15},Spread=0.02}
GameData.Buildings = {Daily={Footprint=24,Id="DL01",Name="Daybreak Tower",Rarity=8},DailyList={{Footprint=24,Id="DL01",Name="Daybreak Tower",Rarity=8},{Footprint=24,Id="DL02",Name="Treasure Keep",Rarity=8},{Footprint=24,Id="DL03",Name="Legend Skyscraper",Rarity=9}},Footprints={8,8,12,12,16,16,16,16,16,16},List={{Footprint=8,Id="B001",Income=10,Name="Gingerbread House",Rarity=1,Weight=100,Zone="Z01"},{Footprint=8,Id="B002",Income=11,Name="Wizard Tower",Rarity=1,Weight=100,Zone="Z01"},{Footprint=8,Id="B003",Income=13,Name="Pirate Hideout",Rarity=1,Weight=100,Zone="Z01"},{Footprint=8,Id="B004",Income=22,Name="Ninja Dojo",Rarity=2,Weight=50,Zone="Z01"},{Footprint=8,Id="B005",Income=25,Name="Robot Workshop",Rarity=2,Weight=50,Zone="Z01"},{Footprint=8,Id="B006",Income=28,Name="Viking Longhouse",Rarity=2,Weight=50,Zone="Z01"},{Footprint=12,Id="B007",Income=48,Name="Hero HQ",Rarity=3,Weight=25,Zone="Z01"},{Footprint=12,Id="B008",Income=106,Name="Carousel",Rarity=4,Weight=12,Zone="Z01"},{Footprint=8,Id="B009",Income=400,Name="Archery Lodge",Rarity=1,Weight=100,Zone="Z02"},{Footprint=8,Id="B010",Income=448,Name="Owl Post Tower",Rarity=1,Weight=100,Zone="Z02"},{Footprint=8,Id="B011",Income=880,Name="Spy Cabin",Rarity=2,Weight=47,Zone="Z02"},{Footprint=8,Id="B012",Income=986,Name="Paintball Fort",Rarity=2,Weight=47,Zone="Z02"},{Footprint=8,Id="B013",Income=1100,Name="Bigfoot Station",Rarity=2,Weight=47,Zone="Z02"},{Footprint=12,Id="B014",Income=1940,Name="Clock Tower",Rarity=3,Weight=22,Zone="Z02"},{Footprint=12,Id="B015",Income=2170,Name="Train Station",Rarity=3,Weight=22,Zone="Z02"},{Footprint=12,Id="B016",Income=4260,Name="Log Flume",Rarity=4,Weight=11,Zone="Z02"},{Footprint=8,Id="B017",Income=16000,Name="Ice Cream Parlor",Rarity=1,Weight=100,Zone="Z03"},{Footprint=8,Id="B018",Income=35200,Name="Candy Shop",Rarity=2,Weight=45,Zone="Z03"},{Footprint=8,Id="B019",Income=39400,Name="Donut Shop",Rarity=2,Weight=45,Zone="Z03"},{Footprint=8,Id="B020",Income=44200,Name="Boathouse",Rarity=2,Weight=45,Zone="Z03"},{Footprint=12,Id="B021",Income=77400,Name="Toy Shop",Rarity=3,Weight=20,Zone="Z03"},{Footprint=12,Id="B022",Income=86700,Name="Fire Station",Rarity=3,Weight=20,Zone="Z03"},{Footprint=12,Id="B023",Income=170000,Name="Popcorn Cinema",Rarity=4,Weight=9,Zone="Z03"},{Footprint=12,Id="B024",Income=191000,Name="Bumper Cars",Rarity=4,Weight=9,Zone="Z03"},{Footprint=8,Id="B025",Income=640000,Name="Pizzeria",Rarity=2,Weight=100,Zone="Z04"},{Footprint=8,Id="B026",Income=717000,Name="Bank",Rarity=2,Weight=100,Zone="Z04"},{Footprint=8,Id="B027",Income=803000,Name="Police Station",Rarity=2,Weight=100,Zone="Z04"},{Footprint=12,Id="B028",Income=1410000,Name="Burger Joint",Rarity=3,Weight=43,Zone="Z04"},{Footprint=12,Id="B029",Income=1580000,Name="Arcade",Rarity=3,Weight=43,Zone="Z04"},{Footprint=12,Id="B030",Income=3100000,Name="Hospital",Rarity=4,Weight=18,Zone="Z04"},{Footprint=12,Id="B031",Income=3470000,Name="Skate Park",Rarity=4,Weight=18,Zone="Z04"},{Footprint=16,Id="B032",Income=6810000,Name="Sky Tower",Rarity=5,Weight=8,Zone="Z04"},{Footprint=8,Id="B033",Income=25600000,Name="Lifeguard Tower",Rarity=2,Weight=100,Zone="Z05"},{Footprint=8,Id="B034",Income=28700000,Name="Diving Center",Rarity=2,Weight=100,Zone="Z05"},{Footprint=12,Id="B035",Income=56300000,Name="Surf Shop",Rarity=3,Weight=41,Zone="Z05"},{Footprint=12,Id="B036",Income=63100000,Name="Swinging Ship",Rarity=3,Weight=41,Zone="Z05"},{Footprint=12,Id="B037",Income=124000000,Name="Ferris Wheel",Rarity=4,Weight=17,Zone="Z05"},{Footprint=12,Id="B038",Income=139000000,Name="Aquarium",Rarity=4,Weight=17,Zone="Z05"},{Footprint=16,Id="B039",Income=273000000,Name="Water Park",Rarity=5,Weight=7,Zone="Z05"},{Footprint=16,Id="B040",Income=305000000,Name="Lighthouse",Rarity=5,Weight=7,Zone="Z05"},{Footprint=8,Id="B041",Income=1020000000,Name="Adobe House",Rarity=2,Weight=100,Zone="Z06"},{Footprint=12,Id="B042",Income=2250000000,Name="Saloon",Rarity=3,Weight=39,Zone="Z06"},{Footprint=12,Id="B043",Income=2520000000,Name="Gas Station",Rarity=3,Weight=39,Zone="Z06"},{Footprint=12,Id="B044",Income=4960000000,Name="Oil Derrick",Rarity=4,Weight=15,Zone="Z06"},{Footprint=12,Id="B045",Income=5550000000,Name="Rodeo Arena",Rarity=4,Weight=15,Zone="Z06"},{Footprint=16,Id="B046",Income=10900000000,Name="Sphinx",Rarity=5,Weight=6,Zone="Z06"},{Footprint=16,Id="B047",Income=12200000000,Name="Desert Temple",Rarity=5,Weight=6,Zone="Z06"},{Footprint=16,Id="B048",Income=24000000000,Name="Great Pyramid",Rarity=6,Weight=2,Zone="Z06"},{Footprint=12,Id="B049",Income=41000000000,Name="Igloo",Rarity=3,Weight=100,Zone="Z07"},{Footprint=12,Id="B050",Income=45900000000,Name="Ski Lodge",Rarity=3,Weight=100,Zone="Z07"},{Footprint=12,Id="B051",Income=90100000000,Name="Hot Cocoa Cafe",Rarity=4,Weight=38,Zone="Z07"},{Footprint=12,Id="B052",Income=101000000000,Name="Ice Rink",Rarity=4,Weight=38,Zone="Z07"},{Footprint=16,Id="B053",Income=198000000000,Name="Polar Station",Rarity=5,Weight=14,Zone="Z07"},{Footprint=16,Id="B054",Income=222000000000,Name="Santa's Workshop",Rarity=5,Weight=14,Zone="Z07"},{Footprint=16,Id="B055",Income=436000000000,Name="Ski Jump",Rarity=6,Weight=5,Zone="Z07"},{Footprint=16,Id="B056",Income=488000000000,Name="Ice Hotel",Rarity=6,Weight=5,Zone="Z07"},{Footprint=12,Id="B057",Income=1640000000000,Name="Stilt Hut",Rarity=3,Weight=100,Zone="Z08"},{Footprint=12,Id="B058",Income=3600000000000,Name="Tiki Totem",Rarity=4,Weight=36,Zone="Z08"},{Footprint=12,Id="B059",Income=4040000000000,Name="Rope Bridge",Rarity=4,Weight=36,Zone="Z08"},{Footprint=16,Id="B060",Income=7930000000000,Name="Dino Museum",Rarity=5,Weight=13,Zone="Z08"},{Footprint=16,Id="B061",Income=8880000000000,Name="Waterfall Temple",Rarity=5,Weight=13,Zone="Z08"},{Footprint=16,Id="B062",Income=17400000000000,Name="Jungle Coaster",Rarity=6,Weight=5,Zone="Z08"},{Footprint=16,Id="B063",Income=19500000000000,Name="Banana Factory",Rarity=6,Weight=5,Zone="Z08"},{Footprint=16,Id="B064",Income=38400000000000,Name="Golden Gorilla",Rarity=7,Weight=2,Zone="Z08"},{Footprint=12,Id="B065",Income=65500000000000,Name="Potion Shop",Rarity=4,Weight=100,Zone="Z09"},{Footprint=12,Id="B066",Income=73400000000000,Name="Spooky Crypt",Rarity=4,Weight=100,Zone="Z09"},{Footprint=16,Id="B067",Income=144000000000000,Name="Haunted House",Rarity=5,Weight=35,Zone="Z09"},{Footprint=16,Id="B068",Income=161000000000000,Name="Ghost Train",Rarity=5,Weight=35,Zone="Z09"},{Footprint=16,Id="B069",Income=317000000000000,Name="Haunted Circus",Rarity=6,Weight=12,Zone="Z09"},{Footprint=16,Id="B070",Income=355000000000000,Name="Mad Lab",Rarity=6,Weight=12,Zone="Z09"},{Footprint=16,Id="B071",Income=698000000000000,Name="Monster Hotel",Rarity=7,Weight=4,Zone="Z09"},{Footprint=16,Id="B072",Income=782000000000000,Name="Haunted Library",Rarity=7,Weight=4,Zone="Z09"},{Footprint=12,Id="B073",Income=2620000000000000,Name="Lava Forge",Rarity=4,Weight=100,Zone="Z10"},{Footprint=16,Id="B074",Income=5770000000000000,Name="Gem Mine",Rarity=5,Weight=34,Zone="Z10"},{Footprint=16,Id="B075",Income=6460000000000000,Name="Volcano Observatory",Rarity=5,Weight=34,Zone="Z10"},{Footprint=16,Id="B076",Income=1.27e16,Name="Dragon Temple",Rarity=6,Weight=11,Zone="Z10"},{Footprint=16,Id="B077",Income=1.42e16,Name="Lava Power Plant",Rarity=6,Weight=11,Zone="Z10"},{Footprint=16,Id="B078",Income=2.79e16,Name="Obsidian Tower",Rarity=7,Weight=4,Zone="Z10"},{Footprint=16,Id="B079",Income=3.13e16,Name="Lava Arena",Rarity=7,Weight=4,Zone="Z10"},{Footprint=16,Id="B080",Income=6.14e16,Name="Volcano Lair",Rarity=8,Weight=1,Zone="Z10"},{Footprint=16,Id="B081",Income=1.05e17,Name="Rainbow Slide",Rarity=5,Weight=100,Zone="Z11"},{Footprint=16,Id="B082",Income=1.17e17,Name="Balloon House",Rarity=5,Weight=100,Zone="Z11"},{Footprint=16,Id="B083",Income=2.31e17,Name="Wind Farm",Rarity=6,Weight=32,Zone="Z11"},{Footprint=16,Id="B084",Income=2.58e17,Name="Unicorn Stable",Rarity=6,Weight=32,Zone="Z11"},{Footprint=16,Id="B085",Income=5.08e17,Name="Cloud Stage",Rarity=7,Weight=10,Zone="Z11"},{Footprint=16,Id="B086",Income=5.68e17,Name="Sky Fountain",Rarity=7,Weight=10,Zone="Z11"},{Footprint=16,Id="B087",Income=1.12e18,Name="Sky Train Station",Rarity=8,Weight=3,Zone="Z11"},{Footprint=16,Id="B088",Income=1.25e18,Name="Sky Port",Rarity=8,Weight=3,Zone="Z11"},{Footprint=16,Id="B089",Income=4.19e18,Name="Moon Base",Rarity=5,Weight=100,Zone="Z12"},{Footprint=16,Id="B090",Income=9.23e18,Name="Radio Telescope",Rarity=6,Weight=31,Zone="Z12"},{Footprint=16,Id="B091",Income=1.03e19,Name="Launch Pad",Rarity=6,Weight=31,Zone="Z12"},{Footprint=16,Id="B092",Income=2.03e19,Name="Alien Embassy",Rarity=7,Weight=10,Zone="Z12"},{Footprint=16,Id="B093",Income=2.27e19,Name="Space Station",Rarity=7,Weight=10,Zone="Z12"},{Footprint=16,Id="B094",Income=4.47e19,Name="Space Elevator",Rarity=8,Weight=3,Zone="Z12"},{Footprint=16,Id="B095",Income=5e19,Name="Planetarium",Rarity=8,Weight=3,Zone="Z12"},{Footprint=16,Id="B096",Income=9.83e19,Name="Galaxy Tower",Rarity=9,Weight=1,Zone="Z12"},{Footprint=16,Id="B097",Income=1.68e20,Name="Neon Ramen Bar",Rarity=6,Weight=100,Zone="Z13"},{Footprint=16,Id="B098",Income=1.88e20,Name="Hover Garage",Rarity=6,Weight=100,Zone="Z13"},{Footprint=16,Id="B099",Income=2.1e20,Name="Drone Tower",Rarity=6,Weight=100,Zone="Z13"},{Footprint=16,Id="B100",Income=3.69e20,Name="Cyber Club",Rarity=7,Weight=28.6,Zone="Z13"},{Footprint=16,Id="B101",Income=4.13e20,Name="Mecha Hangar",Rarity=7,Weight=28.6,Zone="Z13"},{Footprint=16,Id="B102",Income=4.63e20,Name="Hologram Tower",Rarity=7,Weight=28.6,Zone="Z13"},{Footprint=16,Id="B103",Income=8.12e20,Name="Neon Speedway",Rarity=8,Weight=8.2,Zone="Z13"},{Footprint=16,Id="B104",Income=1.79e21,Name="Cyber Citadel",Rarity=9,Weight=2.3,Zone="Z13"},{Footprint=16,Id="B105",Income=6.71e21,Name="Pearl Market",Rarity=6,Weight=100,Zone="Z14"},{Footprint=16,Id="B106",Income=7.52e21,Name="Submarine Dock",Rarity=6,Weight=100,Zone="Z14"},{Footprint=16,Id="B107",Income=1.48e22,Name="Jellyfish Dome",Rarity=7,Weight=26.3,Zone="Z14"},{Footprint=16,Id="B108",Income=1.65e22,Name="Shipwreck Museum",Rarity=7,Weight=26.3,Zone="Z14"},{Footprint=16,Id="B109",Income=1.85e22,Name="Whirlpool Coaster",Rarity=7,Weight=26.3,Zone="Z14"},{Footprint=16,Id="B110",Income=3.25e22,Name="Trident Temple",Rarity=8,Weight=6.9,Zone="Z14"},{Footprint=16,Id="B111",Income=3.64e22,Name="Kraken Tower",Rarity=8,Weight=6.9,Zone="Z14"},{Footprint=16,Id="B112",Income=7.15e22,Name="Atlantis Core",Rarity=9,Weight=1.8,Zone="Z14"},{Footprint=16,Id="B113",Income=2.68e23,Name="Oracle Shrine",Rarity=6,Weight=100,Zone="Z15"},{Footprint=16,Id="B114",Income=5.91e23,Name="Hero Colosseum",Rarity=7,Weight=25,Zone="Z15"},{Footprint=16,Id="B115",Income=6.61e23,Name="Hades Gate",Rarity=7,Weight=25,Zone="Z15"},{Footprint=16,Id="B116",Income=7.41e23,Name="Medusa's Temple",Rarity=7,Weight=25,Zone="Z15"},{Footprint=16,Id="B117",Income=1.3e24,Name="Minotaur Labyrinth",Rarity=8,Weight=6.2,Zone="Z15"},{Footprint=16,Id="B118",Income=1.46e24,Name="Phoenix Tower",Rarity=8,Weight=6.2,Zone="Z15"},{Footprint=16,Id="B119",Income=2.86e24,Name="Colossus Gate",Rarity=9,Weight=1.6,Zone="Z15"},{Footprint=16,Id="B120",Income=3.2e24,Name="Mount Olympus",Rarity=9,Weight=1.6,Zone="Z15"}},Night={{Drop=1,Id="N01",Name="Crimson Windmill",Zone="Z01"},{Drop=2,Id="N02",Name="Blood Moon Barn",Zone="Z01"},{Drop=1,Id="N03",Name="Scarlet Treehouse",Zone="Z02"},{Drop=2,Id="N04",Name="Midnight Clock Tower",Zone="Z02"},{Drop=1,Id="N05",Name="Bloodwater Fountain",Zone="Z03"},{Drop=2,Id="N06",Name="Bloodsweet Candy Factory",Zone="Z03"},{Drop=1,Id="N07",Name="Red Moon Theater",Zone="Z04"},{Drop=2,Id="N08",Name="Nightfall Tower",Zone="Z04"},{Drop=1,Id="N09",Name="Red Tide Drop Tower",Zone="Z05"},{Drop=2,Id="N10",Name="Kraken Lighthouse",Zone="Z05"},{Drop=1,Id="N11",Name="Phantom Mission",Zone="Z06"},{Drop=2,Id="N12",Name="Eclipse Gate of Anubis",Zone="Z06"},{Drop=1,Id="N13",Name="Frostbite Swing Ride",Zone="Z07"},{Drop=2,Id="N14",Name="Frostfire Palace",Zone="Z07"},{Drop=1,Id="N15",Name="Venom Pendulum",Zone="Z08"},{Drop=2,Id="N16",Name="Temple of the Blood Faces",Zone="Z08"},{Drop=1,Id="N17",Name="Phantom Carousel",Zone="Z09"},{Drop=2,Id="N18",Name="Blood Moon Cathedral",Zone="Z09"},{Drop=1,Id="N19",Name="Inferno Drop Tower",Zone="Z10"},{Drop=2,Id="N20",Name="Inferno Foundry",Zone="Z10"},{Drop=1,Id="N21",Name="Storm Swinger",Zone="Z11"},{Drop=2,Id="N22",Name="Eye of the Storm Temple",Zone="Z11"},{Drop=1,Id="N23",Name="Crimson Warp Gate",Zone="Z12"},{Drop=2,Id="N24",Name="Eclipse Reactor",Zone="Z12"},{Drop=1,Id="N25",Name="Bloodlight Grid Tower",Zone="Z13"},{Drop=2,Id="N26",Name="Crimson Cyber Core",Zone="Z13"},{Drop=1,Id="N27",Name="Red Abyss Gate",Zone="Z14"},{Drop=2,Id="N28",Name="Blood Tide Temple",Zone="Z14"},{Drop=1,Id="N29",Name="Blood Eclipse Arena",Zone="Z15"},{Drop=2,Id="N30",Name="Crimson Throne of Titans",Zone="Z15"}},NightEvent="BloodMoon",NightRarity=10,Rarities={{Name="Common"},{Name="Uncommon"},{Name="Rare"},{Name="Epic"},{Name="Legendary"},{Name="Mythic"},{Name="Exotic"},{Name="Eternal"},{Name="Galactic"},{Name="Blood Moon",NeverSold=true}},SizeScales={0.6,0.87,1.27,1.84,2.25,2.76,3.37,4.13,5.06,6.2}}
GameData.Rolls = {BlueprintBox={{Share=1.15,Weight=42},{Share=1.7,Weight=26},{Share=2.4,Weight=17},{Share=3.6,Weight=10},{Share=5.6,Weight=4},{Share=12.5,Weight=1}},EggSizeBonus={1,1,1,1.15,1.3,1.6,2.35,3.5,5.25,7.85},LuckyFrom=25,Mutations={{Multiplier=1,Name="",Weight=80},{Multiplier=1.5,Name="Gold",Weight=12.5},{Multiplier=3,Name="Diamond",Weight=4.4},{Multiplier=5,Name="Emerald",Weight=2},{Multiplier=10,Name="Ruby",Weight=0.75},{Multiplier=20,Name="Rainbow",Weight=0.35}},RainbowBlueprint={FirstZone={{Shift=0,Weight=90},{Shift=1,Weight=10}},LastZone={{Shift=-1,Weight=50},{Shift=0,Weight=50}},Mutation=6,SizeRolls=100,Zones={{Shift=-1,Weight=45},{Shift=0,Weight=45},{Shift=1,Weight=10}}},RainbowBrickRolls=100,Sizes={{Multiplier=1,Name="Normal",Weight=80},{Multiplier=1.5,Name="Big",Weight=15},{Multiplier=2.25,Name="Large",Weight=3.5},{Multiplier=3.38,Name="Huge",Weight=1},{Multiplier=5.06,Name="Colossal",Weight=0.3},{Multiplier=7.59,Name="Gigantic",Weight=0.12},{Multiplier=11.39,Name="Monumental",Weight=0.05},{Multiplier=17.09,Name="Sky-High",Weight=0.02},{Multiplier=25.63,Name="Planetary",Weight=0.008},{Multiplier=38.44,Name="Endless",Weight=0.005}}}
GameData.Bricks = {Default="BR01",List={{Id="BR01",Luck=1,Name="Clay Brick",Price=0,Rarity=1,Tier=1},{Id="BR02",Luck=1.02,Name="Cinder Block",Price=8,Rarity=1,Tier=1},{Id="BR03",Luck=1.04,Name="Cobblestone",Price=57,Rarity=1,Tier=1},{Id="BR04",Luck=1.06,Name="ABC Block",Price=410,Rarity=2,Tier=2},{Id="BR05",Luck=1.08,Name="Toy Brick",Price=3000,Rarity=2,Tier=2},{Id="BR06",Luck=1.1,Name="Glass Block",Price=22000,Rarity=2,Tier=3},{Id="BR07",Luck=1.12,Name="Marble Block",Price=160000,Rarity=3,Tier=3},{Id="BR08",Luck=1.14,Name="Ice Block",Price=1200000,Rarity=3,Tier=4},{Id="BR09",Luck=1.16,Name="Copper Ingot",Price=8400000,Rarity=3,Tier=4},{Id="BR10",Luck=1.18,Name="Jade Brick",Price=61000000,Rarity=4,Tier=5},{Id="BR11",Luck=1.2,Name="Sandstone Glyph",Price=440000000,Rarity=4,Tier=5},{Id="BR12",Luck=1.22,Name="Obsidian Brick",Price=3200000000,Rarity=4,Tier=6},{Id="BR13",Luck=1.24,Name="Treasure Brick",Price=24000000000,Rarity=5,Tier=6},{Id="BR14",Luck=1.26,Name="Lava Brick",Price=170000000000,Rarity=5,Tier=7},{Id="BR15",Luck=1.28,Name="Thunder Brick",Price=1200000000000,Rarity=5,Tier=7},{Id="BR16",Luck=1.3,Name="Royal Brick",Price=9100000000000,Rarity=6,Tier=8},{Id="BR17",Luck=1.32,Name="Moon Rock",Price=66000000000000,Rarity=6,Tier=8},{Id="BR18",Luck=1.34,Name="Dragon Scale Brick",Price=480000000000000,Rarity=6,Tier=9},{Id="BR19",Luck=1.36,Name="Ghost Brick",Price=3500000000000000,Rarity=7,Tier=9},{Id="BR20",Luck=1.38,Name="Aurora Brick",Price=2.5e16,Rarity=7,Tier=10},{Id="BR21",Luck=1.4,Name="Meteor Brick",Price=1.8e17,Rarity=7,Tier=10},{Id="BR22",Luck=1.42,Name="Phoenix Brick",Price=1.3e18,Rarity=8,Tier=11},{Id="BR23",Luck=1.44,Name="Pegasus Brick",Price=9.7e18,Rarity=8,Tier=11},{Id="BR24",Luck=1.46,Name="Sun Brick",Price=7.1e19,Rarity=8,Tier=12},{Id="BR25",Luck=1.48,Name="Nebula Brick",Price=5.2e20,Rarity=9,Tier=12},{Id="BR26",Luck=1.5,Name="Black Hole Brick",Price=3.7e21,Rarity=9,Tier=13},{Id="BR27",Luck=1.52,Name="Supernova Brick",Price=2.7e22,Rarity=9,Tier=13},{Id="BR28",Luck=1.54,Name="Big Bang Brick",Price=2e23,Rarity=9,Tier=13},{Id="BR29",Luck=1.56,Name="Hologram Brick",Price=2.6e23,Rarity=9,Tier=14},{Id="BR30",Luck=1.58,Name="Cyber Brick",Price=9.6e23,Rarity=9,Tier=14},{Id="BR31",Luck=1.6,Name="Pearl Brick",Price=8.5e24,Rarity=9,Tier=15},{Id="BR32",Luck=1.62,Name="Leviathan Brick",Price=7.6e25,Rarity=9,Tier=15},{Id="BR33",Luck=1.64,Name="Titan Brick",Price=6.7e26,Rarity=9,Tier=16},{Id="BR34",Luck=1.66,Name="Olympus Brick",Price=6e27,Rarity=9,Tier=16}},Order={BR01=1,BR02=2,BR03=3,BR04=4,BR05=5,BR06=6,BR07=7,BR08=8,BR09=9,BR10=10,BR11=11,BR12=12,BR13=13,BR14=14,BR15=15,BR16=16,BR17=17,BR18=18,BR19=19,BR20=20,BR21=21,BR22=22,BR23=23,BR24=24,BR25=25,BR26=26,BR27=27,BR28=28,BR29=29,BR30=30,BR31=31,BR32=32,BR33=33,BR34=34}}
GameData.Training = {Bars={{Price=0,XP=1},{Price=7,XP=2},{Price=59,XP=4},{Price=490,XP=8},{Price=4200,XP=16},{Price=35000,XP=32},{Price=290000,XP=64},{Price=2500000,XP=128},{Price=21000000,XP=256},{Price=180000000,XP=512},{Price=1500000000,XP=1024},{Price=12000000000,XP=2048},{Price=100000000000,XP=4096},{Price=880000000000,XP=8192},{Price=7400000000000,XP=16384},{Price=63000000000000,XP=32768},{Price=530000000000000,XP=65536},{Price=4400000000000000,XP=131072},{Price=3.7e16,XP=262144},{Price=3.1e17,XP=524288},{Price=2.6e18,XP=1048576},{Price=2.2e19,XP=2097152},{Price=1.9e20,XP=4194304},{Price=1.6e21,XP=8388608},{Price=2e22,XP=16777216},{Price=1.4e23,XP=33554432},{Price=9.2e23,XP=67108864},{Price=6.2e24,XP=134217728},{Price=4.2e25,XP=268435456},{Price=2.9e26,XP=536870912}},Levels={Anchors={{Level=1,XP=1},{Level=15,XP=6},{Level=65,XP=9},{Level=130,XP=100},{Level=215,XP=160},{Level=320,XP=2000},{Level=450,XP=4700},{Level=605,XP=74800},{Level=790,XP=323000},{Level=1005,XP=1580000},{Level=1250,XP=42200000},{Level=1530,XP=57400000},{Level=1840,XP=1040000000},{Level=2185,XP=3290000000},{Level=2565,XP=19200000000},{Level=2990,XP=138000000000}},Growth=1.00466},PullUpEvery=1,StartLevel=1,Style="Bag"}
GameData.Throw = {Arc={Max=40,Share=0.05},BrickScale=1.5,ClickTolerance=0.25,Cooldown=0.5,DoneTimeout=75,EndMargin=40,FlightSpeed={End=0.6,SlowFrom=0.85},FlightTime={Max=4.1875,Min=2,Reference=3.5,ReferenceZone=4},GaugeEase={Edge=0.1,Slow=0.5},GaugeTime=1.1,Landing={AutoBack=20,ButtonsAfter=0.5,LevelShow={1.6,2.2,2.8,3.8,4.7,5.6},MinShow=1.6},Platform={Catch=0.75,Near=12,Retry=0.5,Speed=0.5,Stop={"walk","run"},Trust=8,Wait=0.35},ReleaseGrace=0.3,ShakeReach=6}
GameData.BuildSite = {Auto={Speed=1.8,Turns=2},Bonus={Most=1.15,Per=0.05},Check={Late=0.5,Seeds=2147483646},Count={Climb=0.05,From=1,Last=1,Rise=0.35,Roll=0.45,Stop=0.45,Tick=0.03},Default="Build",Flow={Band=0.25,Pause=0.15,Shine=0.6,Time=0.75},Grow={Over=0.03,Time=0.6},Hit={Back=105,Every=0.55,Follow=8,Impact=0.22,Rest=30},Hits={3,3,4,5,6,7,8,8,9,10},KeepEvery=20,KeepMost=900,Ring={Ahead={120,290},First={130,250},Green=80,Least=30,Orange=0,Shrink=0.8875,Start=0,Turns=0.7},Rise={From=1},Settle=3}
GameData.AutoThrow = {Afk={Hold=12,Latest=45,Resume=1},AgainDelay=1.5,BonusMax=20,BonusMin=20,GiveUpAfter=4.4,Lead=0.02,MinAim=0.8,OffRetry=0.5,OffTries=3,Pass="AutoThrow",PassBonus=20,Platform={Every=2,Height=3,SpawnWait=3},SetEvery=0.2}
GameData.AutoPlace = {Every=0.1,Kinds={Placed="Success",Stored="Info",Swapped="Success"}}
GameData.Placement = {Arrival={Check=1,Hold=1.5,Near=4,Retries=1,Tolerance=30,Wait=10},AutoSpot={Step=2},Circle={MinDiameter=4,Transparency=0.35},HotbarSlots=10,IncomeTick=1,NearPlot=12,PhoneSlots=8,RemoteEvery=0.15,YawStep=90}
GameData.Plot = {BuildPerFrame=1,PerServer=5,SellSeconds=20,StartSlots=10,StartingMoney=0,UpgradeEvery=0.15,Upgrades={{Price=950,Slots=11},{Price=22000,Slots=12},{Price=510000,Slots=13},{Price=12000000,Slots=14},{Price=270000000,Slots=15},{Price=6200000000,Slots=16},{Price=140000000000,Slots=17},{Price=3300000000000,Slots=18},{Price=77000000000000,Slots=19},{Price=1800000000000000,Slots=20},{Price=4.1e16,Slots=21},{Price=9.4e17,Slots=22},{Price=2.2e19,Slots=23},{Price=5e20,Slots=24},{Price=1.2e22,Slots=25}}}
GameData.Backpack = {BannerEvery=6,Max=1000,RetryEvery=2}
GameData.Luck = {Attribute="Luck",Pass="x2Luck",Stat="Luck",UpdateEvery=1}
GameData.Packs = {MoneyMinutes={5,20,45,120},Power={50,150,300},RainbowBricks={3,10,35,60}}
GameData.GameConfig = {AutoSaveInterval=60,AutoSaveSkipRecent=30,CloseTimeout=25,DataStoreName="PlayerData",LockRetries=5,LockRetryWait=5,ReceiptsKept=50,RejoinWait=30,RemoteMinInterval=0.05,RemoteWaitWarning=10,SaveNowEvery=7,SessionLockTimeout=600,StoreRetries=3,StudioFreshSave=true}
GameData.SellShop = {CheapestFirst=true,MaxPerSale=5000,Pad={Height=6,Leave=4,Margin=0.5,Reach=24}}
GameData.Store = {BuyEvery=0.5,ByKey={Cash1={Key="Cash1",Kind="Cash",Pack=1,ProductId=3733552927,Robux=24},Cash2={Key="Cash2",Kind="Cash",Pack=2,ProductId=3733552933,Robux=59,Tag="Good"},Cash3={Key="Cash3",Kind="Cash",Pack=3,ProductId=3733552977,Robux=79,Tag="Great"},Cash4={Key="Cash4",Kind="Cash",Pack=4,ProductId=3733552994,Robux=199,Tag="Most"},Egg1={Count=1,Key="Egg1",Kind="Egg",ProductId=3733552676,Robux=79},Egg10={Count=10,Key="Egg10",Kind="Egg",ProductId=3733552826,Robux=649},Egg3={Count=3,Key="Egg3",Kind="Egg",ProductId=3733552802,Robux=199},Egg50={Count=50,Key="Egg50",Kind="Egg",ProductId=3736096035,Robux=2399},GiftAutoThrow={Key="GiftAutoThrow",Kind="PassGift",Pass="AutoThrow",ProductId=3741999007,Robux=119},GiftX2Income={Key="GiftX2Income",Kind="PassGift",Pass="x2Income",ProductId=3733553231,Robux=99},GiftX2Luck={Key="GiftX2Luck",Kind="PassGift",Pass="x2Luck",ProductId=3736096021,Robux=199},GiftX2Training={Key="GiftX2Training",Kind="PassGift",Pass="x2Training",ProductId=3733553252,Robux=149},LuckPotion={Boost="LuckPotion",Key="LuckPotion",Kind="Potion",ProductId=3736096011,Robux=29,Seconds=900,Text="x2 Luck for 15 minutes!"},RainbowBlueprint1={Count=1,Key="RainbowBlueprint1",Kind="RainbowBlueprint",ProductId=3733552847,Robux=99},RainbowBlueprint3={Count=3,Key="RainbowBlueprint3",Kind="RainbowBlueprint",ProductId=3733552903,Robux=249},RainbowBricks1={Key="RainbowBricks1",Kind="RainbowBricks",Pack=1,ProductId=3733553084,Robux=27,Tag="Good"},RainbowBricks2={Key="RainbowBricks2",Kind="RainbowBricks",Pack=2,ProductId=3733553118,Robux=69,Tag="Better"},RainbowBricks3={Key="RainbowBricks3",Kind="RainbowBricks",Pack=3,ProductId=3733553146,Robux=299,Tag="Great"},RainbowBricks4={Key="RainbowBricks4",Kind="RainbowBricks",Pack=4,ProductId=3733553175,Robux=499,Tag="Most"},StarterPack={Bricks=10,Key="StarterPack",Kind="Starter",Potions={{Boost="LuckPotion",Seconds=900},{Boost="Training",Seconds=900}},ProductId=3744949962,Robux=49,Worth=127},StationEgg={Count=1,Key="StationEgg",Kind="StationEgg",ProductId=0,Robux=99},Strength1={Key="Strength1",Kind="Strength",Pack=1,ProductId=3733553009,Robux=39},Strength2={Key="Strength2",Kind="Strength",Pack=2,ProductId=3733553043,Robux=99,Tag="Good"},Strength3={Key="Strength3",Kind="Strength",Pack=3,ProductId=3733553059,Robux=179,Tag="Most"},TrainingPotion={Boost="Training",Key="TrainingPotion",Kind="Potion",ProductId=3736096017,Robux=29,Seconds=900,Text="x2 Training for 15 minutes!"}},CashMinIncome=10,EventMinBest=10,FreeBuilding="B013",GiftTimeout=300,PassByKey={AutoThrow={Badge="AUTO",Gift="GiftAutoThrow",Image="Brick",Key="AutoThrow",Multiplier=1,Name="Auto Throw",PassId=2114117529,Robux=119,Text="Throws by itself, PERFECT every time!"},x2Income={Gift="GiftX2Income",Image="Cash",Key="x2Income",Multiplier=2,Name="x2 Money",PassId=2093302080,Robux=99,Text="Double cash from every building!"},x2Luck={Gift="GiftX2Luck",Image="Clover",Key="x2Luck",Multiplier=2,Name="x2 Luck",PassId=2099297647,Robux=199,Text="Double Luck on every throw!"},x2Training={Gift="GiftX2Training",Image="Strength",Key="x2Training",Multiplier=2,Name="x2 Training",PassId=2094574101,Robux=149,Text="Double XP on every hit!"}},Passes={{Gift="GiftX2Income",Image="Cash",Key="x2Income",Multiplier=2,Name="x2 Money",PassId=2093302080,Robux=99,Text="Double cash from every building!"},{Gift="GiftX2Training",Image="Strength",Key="x2Training",Multiplier=2,Name="x2 Training",PassId=2094574101,Robux=149,Text="Double XP on every hit!"},{Gift="GiftX2Luck",Image="Clover",Key="x2Luck",Multiplier=2,Name="x2 Luck",PassId=2099297647,Robux=199,Text="Double Luck on every throw!"},{Badge="AUTO",Gift="GiftAutoThrow",Image="Brick",Key="AutoThrow",Multiplier=1,Name="Auto Throw",PassId=2114117529,Robux=119,Text="Throws by itself, PERFECT every time!"}}}
GameData.Boosts = {IconStandIns={LuckPotion="Clover"},List={Cash={Effect="x2 Cash",Icon="Cash",MaxSeconds=86400,Multiplier=2,Name="2x Cash",Potion="Cash Potion",PotionIcon="PotionCash",Stat="Money",Tag="x2",Text="Every building earns DOUBLE cash for a while!"},LuckPotion={Effect="x2 Luck",Icon="LuckPotion",MaxSeconds=86400,Multiplier=2,Name="Luck Potion",Potion="Luck Potion",PotionIcon="LuckPotion",Stat="Luck",Tag="x2",Text="Every throw is TWICE as lucky for a while!"},Training={Effect="x2 Training",Icon="Strength",MaxSeconds=86400,Multiplier=2,Name="2x Training",Potion="Training Potion",PotionIcon="PotionTraining",Stat="XP",Tag="x2",Text="Every hit gives DOUBLE XP for a while!"}},MaxSeconds=3600,Order={"Training","LuckPotion","Cash"},PotionOrder={"LuckPotion","Training","Cash"},Stats={Luck=true,Money=true,XP=true},Video={Boost="Training",CheckEvery=30,Cooldown=300,FreeWithoutAd=false,Gift=false,ProductId=3733553316,Seconds=30,StudioFree=true}}
GameData.Codes = {Every=2,List={FROSTFALL={Ends=1797721199,Rewards={{Count=1,Kind="RainbowBricks"}}},RELEASE={Rewards={{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=900}}},SNOWLUCK={Ends=1797721199,Rewards={{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=600}}}},MaxLength=24}
GameData.Advent = {DayLength=86400,Days={{{Kind="Cash",Minutes=5}},{{Boost="Training",Count=1,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=5}},{{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=8}},{{Count=1,Kind="RainbowBricks"}},{{Boost="Training",Count=1,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=10}},{{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=10}},{{Boost="Training",Count=1,Kind="Potion",Seconds=180}},{{Count=1,Kind="RainbowBricks"}},{{Kind="Cash",Minutes=12}},{{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=15}},{{Boost="Training",Count=2,Kind="Potion",Seconds=180}},{{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=180}},{{Count=1,Kind="RainbowBricks"}},{{Kind="Cash",Minutes=15}},{{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=180},{Boost="Training",Count=1,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=20}},{{Boost="LuckPotion",Count=2,Kind="Potion",Seconds=180}},{{Kind="Cash",Minutes=20}},{{Count=2,Kind="RainbowBricks"}},{{Kind="Skin",Skin="Christmas"}}},First=1796083200,Id="Advent2026",LastExtra=1,TestAttribute="AdventClockShift"}
GameData.Daily = {Big={[14]={Rewards={{Count=2,Kind="RainbowBricks"}}},[21]={Rewards={{Count=1,Kind="Blueprint"}}},[28]={Rewards={{Id="DL03",Kind="Building"}}}},Buildings={DL01={Share=0.75},DL02={Share=0.75},DL03={Share=1.25}},Cooldown=72000,DayAttribute="DailyDay",Days={{Rewards={{Kind="Cash",Minutes=10},{Boost="Training",Count=1,Kind="Potion",Seconds=900}}},{Rewards={{Count=3,Kind="RainbowBricks"}}},{Rewards={{Boost="LuckPotion",Count=2,Kind="Potion",Seconds=900}}},{Rewards={{Kind="Cash",Minutes=30}}},{Rewards={{Count=1,Kind="Blueprint"}}},{Rewards={{Boost="Training",Count=2,Kind="Potion",Seconds=900},{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=900}}},{Rewards={{Id="DL02",Kind="Building"}}}},FirstDelay=3,Forever={{Rewards={{Kind="Cash",Minutes=10}}},{Rewards={{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=300}}},{Rewards={{Kind="Cash",Minutes=15}}},{Rewards={{Boost="Training",Count=1,Kind="Potion",Seconds=300}}},{Rewards={{Kind="Cash",Minutes=10}}},{Rewards={{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=300}}},{Rewards={{Kind="Cash",Minutes=20}}}},Month=28,ShowDelay=10,Small={{Rewards={{Kind="Cash",Minutes=10}}},{Rewards={{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=300}}},{Rewards={{Kind="Cash",Minutes=15}}},{Rewards={{Boost="Training",Count=1,Kind="Potion",Seconds=300}}},{Rewards={{Kind="Cash",Minutes=20}}},{Rewards={{Boost="LuckPotion",Count=1,Kind="Potion",Seconds=300},{Boost="Training",Count=1,Kind="Potion",Seconds=300}}}},Week=7}
GameData.Events = {BuildingPrize={BP01=1,BP02=2,BP03=3,BP04=4,BP05=5,BP06=6},EggOnSale=true,List={{Buildings={{Footprint=8,Id="BP01",Name="Crimson Lantern Shrine",Rarity=1},{Footprint=8,Id="BP02",Name="Bat Belfry",Rarity=2},{Footprint=8,Id="BP03",Name="Eclipse Observatory",Rarity=3},{Footprint=12,Id="BP04",Name="Storm Spire",Rarity=4},{Footprint=12,Id="BP05",Name="Doom Wheel",Rarity=5},{Footprint=12,Id="BP06",Name="Blood Moon Altar",Rarity=6}},Currency={Icon="BloodShard",Name="Blood Shards"},Decor="EventBloodMoon",EggSize="RainbowBrick",Ends=1797087600,Id="BloodMoon",Image="EggBloodMoon",Infinite={Count=1,Kind="RainbowBricks",Price=2500},Lit={{From=1,Shards=20,To=4},{From=5,Shards=40,To=8},{From=9,Shards=60,To=12},{From=13,Hidden=true,Shards=80,To=15}},Look={DecorTransparency=0.45,Title="BLOOD MOON EGG",TitleFill={nil,nil,nil},TwoLines=true},Name="Blood Moon",Night={Every=900,Length=180,Offset=0},NightDrops={{OneIn=400,Rank=5},{OneIn=2000,Rank=8}},Seed=2311,ShardOdds={{Chance=0.15,From=0,To=0},{Chance=0.45,From=0.3,To=0.6},{Chance=0.3,From=0.6,To=0.9},{Chance=0.1,From=1,To=1}},Starts=0,Tiers={{Boost="Training",Kind="Boost",Price=40,Seconds=300},{Count=1,Kind="RainbowBricks",Price=200},{Boost="Cash",Kind="Boost",Price=400,Seconds=600},{Count=2,Kind="RainbowBricks",Price=800},{Boost="LuckPotion",Kind="Boost",Price=1300,Seconds=600},{Count=3,Kind="RainbowBricks",Price=2300},{Kind="Egg",Price=4000}}},{Blizzard=true,Buildings={{Footprint=8,Id="BP07",Name="Hot Cocoa Café",Rarity=1},{Footprint=8,Id="BP08",Name="Ice Skating Rink",Rarity=2},{Footprint=8,Id="BP09",Name="Candy Cane Carousel",Rarity=3},{Footprint=12,Id="BP10",Name="Snow Globe Village",Rarity=4},{Footprint=12,Id="BP11",Name="Toy Factory",Rarity=5},{Footprint=12,Id="BP12",Name="Grand Christmas Tree Tower",Rarity=6}},Decor="EventFrostfall",EggSize="RainbowBrick",Ends=1797692400,Id="Frostfall",Image="EggFrostfall",Look={DecorTransparency=0.45,Title="FROSTFALL EGG",TitleFill={nil,nil,nil},TwoLines=true},Name="Frostfall",Night={Every=900,Length=180,Offset=0},NightName="BLIZZARD",Parts={Building={Footprint=12,Id="FX01",Name="North Pole Express Station",Rarity=9,Share=1.5,Shares={1.5,1.5,1.5,1.75,1.75,1.75,2,2,5,12.5},Size="RainbowBrick"},Chance=0.04,Flight=8.5,PerDay=9,Pieces={{Name="Rails"},{Name="Platform"},{Name="Station Hall"},{Name="Clock Tower"},{Name="Giant Tree"},{Name="Golden Star"},{Name="Locomotive"},{Name="Wagons"},{Name="Garland Lamps"},{Name="Gift Pile"}},Pity=30,Rewards={{Kind="Cash",Minutes=5},{Count=1,Kind="RainbowBricks"},{Kind="Cash",Minutes=8},{Kind="Cash",Minutes=10},{Count=1,Kind="RainbowBricks"},{Kind="Cash",Minutes=12},{Kind="Cash",Minutes=15},{Count=1,Kind="RainbowBricks"},{Kind="Cash",Minutes=20},{Kind="Building"}}},Starts=1797087600}},PartBuilding={}}
GameData.Map = {Ground={MaxX=104,MaxZ=76,MinX=-104,MinZ=-24},Platform={Edge=0.6,Glide=0,HoldMiddle=true,ThrowAreaHeight=10},Plots={FrontGap=4,FrontZ=30,Grow={Depth=0.66666666666666663,Width=0.16},Raise=0.01,SignHeight=16,Size=36,Spacing=41},Spawn={PlotHeight=3,PlotWait=10,Size=8},Track={FirstDrop=20,GroundDepth=10,LineWidth=1.2,StepDown=2,Wall={Height=44,Thickness=6},Width=64}}
GameData.Movement = {MaxZoom=65,WalkSpeed=20}
GameData.TrainingPad = {Height=6,Margin=0.5,Retry=0.5,ServerMargin=3,Tries=8,Trust=8}
GameData.Gifts = {AnswerTime=15,MaxDistance=16,MinPlayTime=900,OfferEvery=3,ShopBuildings=false}
GameData.WelcomeBack = {AskTimeout=60,Double=2}
GameData.Afk = {InPrivateServers=false,MinIdle=960,RejoinAfter=1020,RejoinWindow=120,RequestEvery=30,Retries=2,RetryWait=20,ReturnDelay=1,ReturnHeight=3,ReturnTimeout=30,StudioSimulate=true}

GameData.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Exotic", "Eternal", "Galactic", "Blood Moon" }

GameData.Paths = {
	Plots = { "Map", "Plots" },
	ThrowArea = { "Map", "Platform", "ThrowArea" },
	TrackStart = { "Map", "Track", "Start" },
	SellPad = { "Map", "SellShop", "Pad" },
	PlotTraining = { "PullUpBar", "Pad" },
	PlotBuyBar = { "PullUpBar", "BuyPad" },
	PlotBrickPad = { "BrickShop", "Pad" },
	PlotGround = { "Ground" },
	Scripts = {
		Data = { "Client", "Controllers", "DataController" },
		Throw = { "Client", "Controllers", "ThrowController" },
		BuildSite = { "Client", "Controllers", "Throw", "BuildSite" },
		Reveal = { "Client", "Controllers", "Throw", "Reveal" }
	}
}

GameData.Attributes = {
	PlotIndex = "Plot",
	Training = "Training",
	Tutorial = "TutorialOn",
	AutoThrowPass = "Pass_AutoThrow"
}

GameData.Inferred.PowerSource = "Level"
GameData.Inferred.AimClock = "Workspace:GetServerTimeNow() minus ThrowController.AimStart()"
GameData.Inferred.SiteLeadSeconds = { 7.7, 8.5 }
GameData.Inferred.ProgressPriority = { "Earn", "Spend", "Unlock", "Rebirth" }
GameData.Inferred.RebirthPresent = false
GameData.Inferred.JobPriority = { Manual = 100, Earn = 90, Spend = 70, Unlock = 50, Rebirth = 30 }
GameData.Inferred.BackpackIsUnplaced = true
GameData.Inferred.StandHeight = 3
GameData.Inferred.MasterCycleSeconds = 120
GameData.Inferred.GlobalRemoteFloor = 0.05
GameData.Inferred.DefaultMinInterval = 0.1

local Formulas = GameData.Formulas
local buildingById = {}
for _, entry in ipairs(GameData.Buildings.List) do
	buildingById[entry.Id] = entry
end
local brickById = {}
for _, entry in ipairs(GameData.Bricks.List) do
	brickById[entry.Id] = entry
end

function Formulas.Finite(value)
	if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
		return 0
	end
	return value
end

function Formulas.BuildingIncome(id, mutation, size)
	local building = buildingById[id]
	local mutationEntry = GameData.Rolls.Mutations[mutation]
	local sizeEntry = GameData.Rolls.Sizes[size]
	if not (building and mutationEntry and sizeEntry) then
		return 0
	end
	return building.Income * mutationEntry.Multiplier * sizeEntry.Multiplier
end

function Formulas.Income(entry)
	local building = buildingById[entry.Id]
	if building and (building.Event or building.Daily) then
		local stored = entry.Income
		if type(stored) ~= "number" or stored ~= stored or stored < 0 or stored >= math.huge then
			return 0
		end
		return stored
	end
	return Formulas.BuildingIncome(entry.Id, entry.Mutation, entry.Size)
end

function Formulas.SellPrice(entry)
	return Formulas.Income(entry) * GameData.Plot.SellSeconds
end

function Formulas.Capacity(upgrades)
	local count = math.clamp(math.floor(Formulas.Finite(upgrades)), 0, #GameData.Plot.Upgrades)
	if count == 0 then
		return GameData.Plot.StartSlots
	end
	return GameData.Plot.Upgrades[count].Slots
end

function Formulas.NextUpgrade(upgrades)
	return GameData.Plot.Upgrades[math.max(0, math.floor(Formulas.Finite(upgrades))) + 1]
end

function Formulas.PlacedCount(buildings)
	local count = 0
	for _, entry in pairs(buildings) do
		if type(entry) == "table" and entry.Placed then
			count = count + 1
		end
	end
	return count
end

function Formulas.Rank(buildings)
	local uids = {}
	local income = {}
	for uid, entry in pairs(buildings) do
		if type(entry) == "table" then
			table.insert(uids, uid)
			income[uid] = Formulas.Income(entry)
		end
	end
	table.sort(uids, function(first, second)
		if income[first] == income[second] then
			local firstPlaced = buildings[first].Placed and true or false
			local secondPlaced = buildings[second].Placed and true or false
			if firstPlaced == secondPlaced then
				local firstNumber = tonumber(first) or math.huge
				local secondNumber = tonumber(second) or math.huge
				if firstNumber == secondNumber then
					return tostring(first) < tostring(second)
				end
				return firstNumber < secondNumber
			end
			return firstPlaced
		end
		return income[first] > income[second]
	end)
	return uids, income
end

function Formulas.XPToNext(level)
	local anchors = GameData.Training.Levels.Anchors
	local first = anchors[1]
	if level <= first.Level then
		return math.max(1, math.ceil(first.XP * 0.999999999999))
	end
	for index = 2, #anchors do
		local low = anchors[index - 1]
		local high = anchors[index]
		if level <= high.Level then
			local share = (level - low.Level) / (high.Level - low.Level)
			return math.max(1, math.ceil(low.XP * (high.XP / low.XP) ^ share * 0.999999999999))
		end
	end
	local last = anchors[#anchors]
	return math.max(1, math.ceil(last.XP * GameData.Training.Levels.Growth ^ (level - last.Level) * 0.999999999999))
end

local function wayHeight(progress)
	local ease = GameData.Throw.GaugeEase
	local edge = math.clamp(ease.Edge, 0, 0.5)
	local slow = math.clamp(ease.Slow, 0.05, 1)
	if edge <= 0 or slow >= 1 then
		return progress
	end
	local middle = 1 - edge * 2 + edge * 4 / (slow + 1)
	local lead = edge * 2 / (middle * (slow + 1))
	if progress < lead then
		return slow * middle * progress + middle * (1 - slow) / (lead * 2) * progress * progress
	end
	if 1 - lead >= progress then
		return edge + (progress - lead) * middle
	end
	local rest = 1 - progress
	return 1 - (slow * middle * rest + middle * (1 - slow) / (lead * 2) * rest * rest)
end

function Formulas.GaugeHeight(elapsed)
	local phase = math.max(0, elapsed) / GameData.Throw.GaugeTime % 2
	if phase > 1 then
		phase = 2 - phase
	end
	return math.clamp(wayHeight(phase), 0, 1)
end

function Formulas.GaugeBonus(elapsed)
	local gauge = GameData.Zones.Gauge
	return math.floor(gauge.Min + (gauge.Max - gauge.Min) * Formulas.GaugeHeight(elapsed) + 0.5)
end

function Formulas.AutoFire(elapsed, target)
	local config = GameData.AutoThrow
	if elapsed ~= elapsed or elapsed == math.huge or elapsed < config.MinAim then
		return false
	end
	local now = Formulas.GaugeBonus(elapsed)
	local ahead = Formulas.GaugeBonus(elapsed + config.Lead)
	if now == target and ahead == target then
		return true
	end
	if config.GiveUpAfter <= elapsed then
		return now >= config.BonusMin and now <= config.BonusMax and ahead >= config.BonusMin and ahead <= config.BonusMax
	end
	return false
end

function Formulas.Landing(power)
	local list = GameData.Zones.List
	local distance = 0
	for index, zone in ipairs(list) do
		local upper = list[index + 1] and list[index + 1].Power or GameData.Zones.MaxPower
		if power < upper or index == #list then
			local share = math.clamp((power - zone.Power) / (upper - zone.Power), 0, 1)
			local length = zone.Length
			if index >= #list then
				length = math.clamp(length - GameData.Throw.EndMargin, 0, length)
			end
			return distance + share * length, index
		end
		distance = distance + zone.Length
	end
	return distance, #list
end

function Formulas.ZoneOfPower(power)
	local _, index = Formulas.Landing(power)
	return index
end

function Formulas.BoostRemaining(boosts, key, now)
	local value = type(boosts) == "table" and boosts[key] or nil
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
		return 0
	end
	return math.max(0, value - now)
end

function Formulas.PotionParse(key)
	if type(key) ~= "string" then
		return nil, nil
	end
	local boost, seconds = string.match(key, "^(%w+)_(%d+)$")
	if boost and GameData.Boosts.List[boost] and GameData.Boosts.List[boost].Potion then
		return boost, tonumber(seconds)
	end
	return nil, nil
end

function Formulas.BrickIsBetter(candidate, reference)
	local candidateOrder = GameData.Bricks.Order[candidate]
	local referenceOrder = GameData.Bricks.Order[reference]
	if candidateOrder == nil then
		return false
	end
	if referenceOrder == nil then
		return true
	end
	return referenceOrder < candidateOrder
end

function Formulas.BrickAffordable(owned, equipped, money)
	local list = GameData.Bricks.List
	for index = #list, 1, -1 do
		local entry = list[index]
		if not Formulas.BrickIsBetter(entry.Id, equipped) then
			return nil
		end
		if not (owned[entry.Id] or entry.Price > money) then
			return entry
		end
	end
	return nil
end

function Formulas.BrickNext(owned)
	for _, entry in ipairs(GameData.Bricks.List) do
		if not owned[entry.Id] then
			return entry
		end
	end
	return nil
end

function Formulas.DailyReady(daily, now)
	local day = type(daily) == "table" and Formulas.Finite(daily.Day) or 0
	local last = type(daily) == "table" and Formulas.Finite(daily.Last) or 0
	if day == 0 or last <= 0 then
		return true, 0
	end
	local elapsed = math.max(0, now - last)
	if GameData.Daily.Cooldown <= elapsed then
		return true, 0
	end
	return false, math.ceil(GameData.Daily.Cooldown - elapsed)
end

function Formulas.AdventOpens(day)
	return GameData.Advent.First + (day - 1) * GameData.Advent.DayLength
end

function Formulas.AdventCloses(day)
	local extra = day ~= #GameData.Advent.Days and 0 or GameData.Advent.LastExtra
	return GameData.Advent.First + (day + extra) * GameData.Advent.DayLength
end

function Formulas.AdventStates(advent, now)
	local taken = {}
	if type(advent) == "table" and advent.Id == GameData.Advent.Id and type(advent.Taken) == "table" then
		taken = advent.Taken
	end
	local states = {}
	for day = 1, #GameData.Advent.Days do
		local value = taken[tostring(day)]
		if type(value) == "number" and value > 0 then
			states[day] = "Taken"
		elseif now < Formulas.AdventOpens(day) then
			states[day] = "Future"
		elseif now < Formulas.AdventCloses(day) then
			states[day] = "Ready"
		else
			states[day] = "Missed"
		end
	end
	return states
end

function Formulas.CodeClean(text)
	if type(text) ~= "string" then
		return ""
	end
	return string.sub(string.upper((string.gsub(text, "%s+", ""))), 1, GameData.Codes.MaxLength + 1)
end

function Formulas.CodeCheck(used, text, now)
	local code = Formulas.CodeClean(text)
	if code == "" or #code > GameData.Codes.MaxLength then
		return nil, "Unknown"
	end
	local entry = GameData.Codes.List[code]
	if not entry then
		return nil, "Unknown"
	end
	if type(used) == "table" and used[code] ~= nil then
		return nil, "Used"
	end
	if entry.Ends and entry.Ends < now then
		return nil, "Expired"
	end
	return code, entry
end

function Formulas.CashMinutes(minutes, best)
	local floorIncome = GameData.Store.CashMinIncome
	local income = (best == best and best < math.huge) and math.max(best, floorIncome) or floorIncome
	return math.floor(income * math.max(0, Formulas.Finite(minutes)) * 60)
end

function Formulas.RarityPosition(name)
	for index, value in ipairs(GameData.RarityOrder) do
		if value == name then
			return index
		end
	end
	return 1
end

local RemoteSchema = {}

local function param(name, kind, values)
	return { name = name, type = kind, values = values }
end

local VERIFIED = "verified"
local PARTIAL = "partially verified"
local UNVERIFIED = "unverified"
local FILES = "found in files, not in spy log"

local function define(system, name, kind, direction, params, minInterval, status)
	local key = system .. "." .. name
	RemoteSchema[key] = {
		path = "ReplicatedStorage.Remotes." .. key,
		kind = kind,
		direction = direction,
		params = params,
		minInterval = minInterval or GameData.Inferred.DefaultMinInterval,
		status = status
	}
end

local FN = "RemoteFunction"
local EV = "RemoteEvent"
local TO_SERVER = "Client to Server"
local TO_CLIENT = "Server to Client"
local uidParam = param("uid", "string", "key of Data.Buildings")
local noParams = {}

define("Throw", "Aim", FN, TO_SERVER, { param("position", "Vector3", "HumanoidRootPart position") }, 0.5, VERIFIED)
define("Throw", "Throw", FN, TO_SERVER, { param("serverTime", "number", "Workspace:GetServerTimeNow()") }, 0.5, VERIFIED)
define("Throw", "Site", FN, TO_SERVER, { param("startTime", "number", "server time"), param("hitTimes", "table", "list of server times") }, 0.5, VERIFIED)
define("Throw", "Done", EV, TO_SERVER, noParams, 0.5, PARTIAL)
define("Throw", "Again", FN, TO_SERVER, noParams, 0.5, FILES)
define("Throw", "Cancel", EV, TO_SERVER, noParams, 0.5, FILES)
define("Throw", "Building", EV, TO_SERVER, noParams, 0.5, FILES)
define("Throw", "SetRainbow", FN, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Carry", "Hold", EV, TO_SERVER, noParams, 0.1, PARTIAL)
define("Metrics", "Report", EV, TO_SERVER, noParams, 0.1, PARTIAL)
define("Plot", "Auto", FN, TO_SERVER, { uidParam }, 0.15, VERIFIED)
define("Plot", "Upgrade", FN, TO_SERVER, noParams, 0.15, VERIFIED)
define("Plot", "Place", FN, TO_SERVER, { uidParam, param("x", "number", "plot local X"), param("z", "number", "plot local Z"), param("yaw", "number", "degrees") }, 0.15, FILES)
define("Plot", "PickUp", FN, TO_SERVER, { uidParam }, 0.15, FILES)
define("Plot", "Equip", FN, TO_SERVER, { uidParam }, 0.15, FILES)
define("Plot", "EquipBest", FN, TO_SERVER, noParams, 1, FILES)
define("PlotSkin", "Wear", FN, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Training", "Start", FN, TO_SERVER, { param("position", "Vector3", "HumanoidRootPart position") }, 0.5, FILES)
define("Training", "BuyBar", FN, TO_SERVER, noParams, 0.5, VERIFIED)
define("Training", "Double", FN, TO_SERVER, { param("index", "number", "first argument of Training.Offer") }, 0.1, VERIFIED)
define("Training", "Stop", EV, TO_SERVER, noParams, 0.5, VERIFIED)
define("Training", "SetPower", FN, TO_SERVER, { param("power", "number", "chosen throw power") }, 0.5, UNVERIFIED)
define("Training", "Offer", EV, TO_CLIENT, { param("index", "number", "offer index"), param("window", "number", "seconds") }, 0.1, FILES)
define("Training", "PulledUp", EV, TO_CLIENT, { param("count", "number", "pull ups"), param("flag", "boolean", "unknown meaning") }, 0.1, VERIFIED)
define("BrickShop", "Buy", FN, TO_SERVER, { param("id", "string", "key of Config.Bricks") }, 0.5, VERIFIED)
define("BrickShop", "Equip", FN, TO_SERVER, { param("id", "string", "owned brick id") }, 0.5, FILES)
define("SellShop", "Sell", FN, TO_SERVER, { param("uids", "table", "list of building uid strings") }, 0.5, VERIFIED)
define("Inventory", "Sell", FN, TO_SERVER, { uidParam }, 0.5, FILES)
define("Inventory", "Assign", FN, TO_SERVER, noParams, 0.2, UNVERIFIED)
define("Inventory", "Lock", FN, TO_SERVER, noParams, 0.2, UNVERIFIED)
define("Inventory", "Slots", EV, TO_SERVER, noParams, 0.2, UNVERIFIED)
define("Daily", "Preview", FN, TO_SERVER, noParams, 1, VERIFIED)
define("Daily", "Claim", FN, TO_SERVER, noParams, 2, VERIFIED)
define("Daily", "Open", EV, TO_CLIENT, noParams, 0.1, VERIFIED)
define("Advent", "Preview", FN, TO_SERVER, noParams, 1, VERIFIED)
define("Advent", "Claim", FN, TO_SERVER, { param("day", "number", "1 to " .. tostring(#GameData.Advent.Days)) }, 2, VERIFIED)
define("Potion", "Use", FN, TO_SERVER, { param("key", "string", "key of Data.Potions, Boost_Seconds") }, 0.5, FILES)
define("Codes", "Redeem", FN, TO_SERVER, { param("code", "string", "key of Config.Codes.List") }, 2, FILES)
define("Store", "ClaimFree", FN, TO_SERVER, noParams, 1, FILES)
define("Store", "Buy", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Store", "Granted", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Data", "Get", FN, TO_SERVER, noParams, 1, FILES)
define("Data", "Changed", EV, TO_CLIENT, { param("path", "table", "list of keys"), param("value", "any", "new value") }, 0.1, VERIFIED)
define("Leaderboard", "Get", FN, TO_SERVER, noParams, 1, FILES)
define("Leaderboard", "Updated", EV, TO_CLIENT, noParams, 0.1, VERIFIED)
define("AutoThrow", "Set", FN, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("AutoThrow", "ToPlatform", FN, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("AutoSell", "Sold", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Boost", "Watch", FN, TO_SERVER, noParams, 1, FILES)
define("Boost", "Activated", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("WelcomeBack", "Get", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("WelcomeBack", "Claim", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("WelcomeBack", "Double", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("WelcomeBack", "Done", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("WelcomeBack", "Test", EV, TO_SERVER, noParams, 1, UNVERIFIED)
define("MenuLuck", "Ask", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("MenuLuck", "Claim", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("MenuLuck", "Close", EV, TO_SERVER, noParams, 1, UNVERIFIED)
define("Gifts", "Offer", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Gifts", "Answer", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Gifts", "Offered", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Gifts", "Answered", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Gifts", "Closed", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Index", "Equip", FN, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Index", "TrailWon", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Event", "Buy", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Event", "Bought", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Event", "FrostAdd", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Event", "FrostClaim", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Event", "FrostOwed", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Settings", "Set", EV, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Tutorial", "Done", EV, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Tutorial", "Set", EV, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Unlock", "GoTo", FN, TO_SERVER, noParams, 0.5, UNVERIFIED)
define("Afk", "Rejoin", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Feedback", "Send", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Feedback", "Recent", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Invite", "Ask", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Invite", "Rewarded", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("SecretRoom", "Taken", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Admin", "Action", FN, TO_SERVER, noParams, 1, UNVERIFIED)
define("Admin", "Message", EV, TO_CLIENT, noParams, 0.1, UNVERIFIED)
define("Admin", "Overview", FN, TO_SERVER, noParams, 1, UNVERIFIED)

local generation = {}
local connections = {}
local statsConnections = {}
local enabled = {}
local toggles = {}
local lastFired = {}
local notified = {}
local remotes = {}
local buttonBusy = {}
local usedFlags = {}
local unloaded = false
local statsDirty = true
local moveEpoch = 0
local activeTween = nil
local markerPart = nil
local markerHideAt = 0
local noDestinationAt = 0
local idleConnection = nil
local cachedData = nil
local freeBuildingTries = 0
local lastPotionUse = {}
local codeAttempts = {}

local settings = {
	delay = 1,
	targetBonus = GameData.AutoThrow.BonusMax,
	trainShare = 30,
	sellThreshold = 20,
	minRarity = GameData.RarityOrder[1],
	potionFilter = "All",
	selectedTarget = "Throw Platform",
	code = "",
	walkSpeed = 0,
	jumpPower = 0
}

local movement = {
	method = "Teleport",
	clickEnabled = false,
	marker = true,
	pathfinding = true,
	tweenSpeed = 80,
	arrival = 4,
	timeout = 15
}

local scheduler = { queue = {}, current = nil, busy = false, origin = nil, served = {}, counter = 0 }
local controller = { requests = {}, original = nil, humanoid = nil }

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
		return false, nil
	end
	local arguments = table.pack(...)
	local output = table.pack(pcall(function()
		if remote:IsA("RemoteFunction") then
			return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
		end
		remote:FireServer(table.unpack(arguments, 1, arguments.n))
		return true
	end))
	return output[1], output[2], output[3], output[4]
end

local function getCharacter()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if character and humanoid and rootPart and humanoid.Health > 0 then
		return character, humanoid, rootPart
	end
	return nil
end

local function notify(title, content)
	pcall(function()
		Gui:Notify({ Title = title, Content = content, Duration = 4 })
	end)
end

local function notifyOnce(key, title, content)
	if not notified[key] then
		notified[key] = true
		notify(title, content)
	end
end

local function notifyUnverified()
	notify("Unverified", "Unverified: needs more data")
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

local function flatDistance(first, second)
	return math.sqrt((first.X - second.X) ^ 2 + (first.Z - second.Z) ^ 2)
end

local function serverNow()
	return Workspace:GetServerTimeNow()
end

local function markDirty()
	statsDirty = true
end

local remotesRoot = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 5)
local remoteFound = 0
local remoteTotal = 0
local remoteMissing = {}
for key in pairs(RemoteSchema) do
	local system, name = key:match("^(%w+)%.(%w+)$")
	local remote = remotesRoot and system and resolve(remotesRoot, system, name) or nil
	if remote then
		remotes[key] = remote
	end
	if system ~= "Admin" then
		remoteTotal = remoteTotal + 1
		if remote then
			remoteFound = remoteFound + 1
		else
			table.insert(remoteMissing, key)
		end
	end
end
table.sort(remoteMissing)

local function callRemote(key, ...)
	local schema = RemoteSchema[key]
	if unloaded or not schema then
		return false, nil
	end
	if schema.status == UNVERIFIED then
		notifyUnverified()
		return false, nil
	end
	local remote = remotes[key]
	if not remote then
		notifyOnce("missing" .. key, "Remote Missing", schema.path)
		return false, nil
	end
	local now = os.clock()
	if now - (lastFired[key] or -math.huge) < schema.minInterval then
		return false, nil
	end
	lastFired[key] = now
	return fire(remote, ...)
end

local function requireScript(path)
	local ok, result = pcall(function()
		local node = player:FindFirstChild("PlayerScripts") or player:WaitForChild("PlayerScripts", 5)
		for _, name in ipairs(path) do
			node = node and (node:FindFirstChild(name) or node:WaitForChild(name, 3))
		end
		if not node then
			return nil
		end
		return require(node)
	end)
	if ok and type(result) == "table" then
		return result
	end
	return nil
end

local modules = {
	Data = requireScript(GameData.Paths.Scripts.Data),
	Throw = requireScript(GameData.Paths.Scripts.Throw),
	BuildSite = requireScript(GameData.Paths.Scripts.BuildSite),
	Reveal = requireScript(GameData.Paths.Scripts.Reveal)
}

local function modCall(target, name, ...)
	local fn = type(target) == "table" and target[name] or nil
	if type(fn) ~= "function" then
		return false, nil
	end
	local arguments = table.pack(...)
	local output = table.pack(pcall(fn, table.unpack(arguments, 1, arguments.n)))
	return output[1], output[2], output[3]
end

local function getData()
	if modules.Data then
		local ok, data = modCall(modules.Data, "Get")
		if ok and type(data) == "table" then
			return data
		end
	end
	return cachedData
end

local function pollData()
	local ok, data = callRemote("Data.Get")
	if ok and type(data) == "table" then
		cachedData = data
	end
end

local function dataNumber(data, key)
	return data and Formulas.Finite(data[key]) or 0
end

local function tutorialActive()
	return player:GetAttribute(GameData.Attributes.Tutorial) == true
end

local function applyController()
	local _, humanoid = getCharacter()
	if not humanoid then
		return
	end
	if not controller.original or controller.humanoid ~= humanoid then
		controller.humanoid = humanoid
		controller.original = { WalkSpeed = humanoid.WalkSpeed, JumpPower = humanoid.JumpPower, AutoRotate = humanoid.AutoRotate }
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

local MovementEngine = {}

function MovementEngine.Teleport(position)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	rootPart.CFrame = CFrame.new(position)
	return true
end

function MovementEngine.Tween(position, epoch, deadline)
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return false
	end
	local distance = (rootPart.Position - position).Magnitude
	local duration = math.max(0.05, distance / math.max(1, movement.tweenSpeed))
	local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = CFrame.new(position) })
	activeTween = tween
	local finished = false
	local completed = tween.Completed:Connect(function()
		finished = true
	end)
	tween:Play()
	while not unloaded and not finished and epoch == moveEpoch and os.clock() < deadline do
		rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		task.wait()
	end
	completed:Disconnect()
	cancelTween()
	return finished
end

function MovementEngine.Walk(position, epoch, deadline, arrival)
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
		while not unloaded and epoch == moveEpoch and os.clock() < deadline do
			local _, currentHumanoid, currentRoot = getCharacter()
			if currentRoot ~= rootPart or not currentHumanoid then
				controllerClear("Movement")
				return false
			end
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				currentHumanoid.Jump = true
			end
			currentHumanoid:MoveTo(waypoint.Position)
			local limit = waypoint.Position == position and arrival or 3
			if flatDistance(rootPart.Position, waypoint.Position) <= limit then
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
		if unloaded or epoch ~= moveEpoch or os.clock() >= deadline then
			break
		end
	end
	local reached = false
	local _, finalHumanoid, finalRoot = getCharacter()
	if finalHumanoid and finalRoot then
		reached = flatDistance(finalRoot.Position, position) <= arrival + 1
		finalHumanoid:MoveTo(finalRoot.Position)
	end
	controllerClear("Movement")
	return reached
end

function MovementEngine.MoveTo(position, options)
	options = options or {}
	local method = options.method or movement.method
	local epoch = options.epoch or moveEpoch
	local arrival = options.arrival or movement.arrival
	local deadline = os.clock() + (options.timeout or movement.timeout)
	if typeof(position) ~= "Vector3" or not getCharacter() then
		return false
	end
	local reached
	if method == "Teleport" then
		reached = MovementEngine.Teleport(position)
	elseif method == "Tween" then
		reached = MovementEngine.Tween(position, epoch, deadline)
	else
		reached = MovementEngine.Walk(position, epoch, deadline, arrival)
	end
	return reached and epoch == moveEpoch
end

local function showMarker(position)
	if not movement.marker or unloaded then
		return
	end
	if not markerPart or not markerPart.Parent then
		markerPart = Instance.new("Part")
		markerPart.Name = "LCX_DestinationMarker"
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

local MovementScheduler = {}

function MovementScheduler.Next()
	local best = nil
	for _, job in ipairs(scheduler.queue) do
		if not best or job.priority > best.priority or (job.priority == best.priority and (scheduler.served[job.owner] or 0) < (scheduler.served[best.owner] or 0)) then
			best = job
		end
	end
	return best
end

function MovementScheduler.Loop()
	if scheduler.busy then
		return
	end
	scheduler.busy = true
	task.spawn(function()
		local restore = true
		local _, _, rootPart = getCharacter()
		scheduler.origin = rootPart and rootPart.CFrame or nil
		while not unloaded do
			local job = MovementScheduler.Next()
			if not job then
				break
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
			if job.keepPosition then
				restore = false
			end
			local epoch = moveEpoch
			local finished = false
			task.spawn(function()
				pcall(job.run, epoch)
				finished = true
			end)
			local limit = os.clock() + (job.timeout or 30)
			while not unloaded and not finished and os.clock() < limit and epoch == moveEpoch do
				task.wait(0.05)
			end
			if not finished then
				moveEpoch = moveEpoch + 1
			end
			scheduler.current = nil
		end
		local _, _, currentRoot = getCharacter()
		if restore and scheduler.origin and currentRoot and not unloaded then
			pcall(function()
				currentRoot.CFrame = scheduler.origin
			end)
		end
		scheduler.origin = nil
		scheduler.busy = false
		if #scheduler.queue > 0 and not unloaded then
			MovementScheduler.Loop()
		end
	end)
end

function MovementScheduler.Submit(job)
	if unloaded then
		return
	end
	local key = job.owner .. "|" .. tostring(job.target or "")
	for index = #scheduler.queue, 1, -1 do
		if scheduler.queue[index].key == key then
			table.remove(scheduler.queue, index)
		end
	end
	if scheduler.current and scheduler.current.key == key then
		return
	end
	job.key = key
	table.insert(scheduler.queue, job)
	MovementScheduler.Loop()
end

function MovementScheduler.Cancel()
	moveEpoch = moveEpoch + 1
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

local function myPlot()
	local folder = resolve(Workspace, table.unpack(GameData.Paths.Plots))
	local index = player:GetAttribute(GameData.Attributes.PlotIndex)
	if not folder or index == nil then
		return nil
	end
	for _, plot in ipairs(folder:GetChildren()) do
		if plot:GetAttribute("Index") == index then
			return plot
		end
	end
	return nil
end

local function plotPart(pathKey)
	local plot = myPlot()
	if not plot then
		return nil
	end
	return resolve(plot, table.unpack(GameData.Paths[pathKey]))
end

local function standAt(part)
	if not part then
		return nil
	end
	if part:IsA("BasePart") then
		return part.Position + Vector3.new(0, part.Size.Y / 2 + GameData.Inferred.StandHeight, 0)
	end
	local position = positionOf(part)
	return position and position + Vector3.new(0, GameData.Inferred.StandHeight, 0) or nil
end

local function platformStand()
	local area = resolve(Workspace, table.unpack(GameData.Paths.ThrowArea))
	if not area then
		return nil
	end
	if area:IsA("BasePart") then
		return Vector3.new(area.Position.X, area.Position.Y - area.Size.Y / 2 + GameData.Inferred.StandHeight, area.Position.Z)
	end
	local position = positionOf(area)
	return position and position + Vector3.new(0, GameData.Inferred.StandHeight, 0) or nil
end

local TARGETS = { "Throw Platform", "Sell Shop", "My Plot", "Training Pad", "Training Buy Pad", "Brick Shop", "Track Start" }

local function targetStand(label)
	if label == "Throw Platform" then
		return platformStand()
	elseif label == "Sell Shop" then
		return standAt(resolve(Workspace, table.unpack(GameData.Paths.SellPad)))
	elseif label == "My Plot" then
		local ground = plotPart("PlotGround")
		local position = ground and positionOf(ground) or positionOf(myPlot())
		return position and position + Vector3.new(0, GameData.Inferred.StandHeight + 2, 0) or nil
	elseif label == "Training Pad" then
		return standAt(plotPart("PlotTraining"))
	elseif label == "Training Buy Pad" then
		return standAt(plotPart("PlotBuyBar"))
	elseif label == "Brick Shop" then
		return standAt(plotPart("PlotBrickPad"))
	elseif label == "Track Start" then
		return standAt(resolve(Workspace, table.unpack(GameData.Paths.TrackStart)))
	end
	return nil
end

local function submitMove(owner, priority, label, afterArrive, keepPosition)
	MovementScheduler.Submit({
		owner = owner,
		priority = priority,
		target = label,
		keepPosition = keepPosition,
		timeout = movement.timeout + 10,
		run = function(epoch)
			local stand = targetStand(label)
			if not stand then
				return
			end
			if MovementEngine.MoveTo(stand, { epoch = epoch }) and afterArrive then
				afterArrive(epoch)
			end
		end
	})
end

local function clickDestination(input, processed)
	if processed or unloaded or not movement.clickEnabled then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local character, humanoid, rootPart = getCharacter()
	local camera = Workspace.CurrentCamera
	if not character or not camera then
		return
	end
	local screen = input.UserInputType == Enum.UserInputType.Touch and Vector2.new(input.Position.X, input.Position.Y) or UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(screen.X, screen.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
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
	MovementScheduler.Submit({
		owner = "ManualClick",
		priority = GameData.Inferred.JobPriority.Manual,
		target = tostring(destination),
		keepPosition = true,
		timeout = movement.timeout + 5,
		run = function(epoch)
			MovementEngine.MoveTo(destination, { epoch = epoch })
			hideMarker()
		end
	})
end

table.insert(connections, UserInputService.InputBegan:Connect(clickDestination))
table.insert(connections, RunService.Heartbeat:Connect(function()
	if markerPart and markerPart.Transparency < 1 and os.clock() > markerHideAt then
		hideMarker()
	end
end))
table.insert(connections, player.CharacterAdded:Connect(function()
	moveEpoch = moveEpoch + 1
	controller.original = nil
	controller.humanoid = nil
	table.clear(scheduler.queue)
	markDirty()
	task.defer(function()
		if not unloaded then
			task.wait(0.5)
			applyController()
		end
	end)
end))
if remotes["Data.Changed"] then
	table.insert(connections, remotes["Data.Changed"].OnClientEvent:Connect(markDirty))
end

local function backpackCount(data)
	local count = 0
	if type(data.Buildings) == "table" then
		for _, entry in pairs(data.Buildings) do
			if type(entry) == "table" and not entry.Placed then
				count = count + 1
			end
		end
	end
	return count
end

local function backpackFull(data)
	return data ~= nil and backpackCount(data) >= GameData.Backpack.Max
end

local function activityMode()
	local data = getData()
	local full = backpackFull(data)
	if enabled.Master then
		if not modules.Throw or full then
			return "Train"
		end
		local share = settings.trainShare / 100
		if share <= 0 then
			return "Throw"
		end
		if share >= 1 then
			return "Train"
		end
		local cycle = GameData.Inferred.MasterCycleSeconds
		return (os.clock() % cycle) / cycle < share and "Train" or "Throw"
	end
	if enabled.Throw and enabled.Train then
		return full and "Train" or "Throw"
	end
	if enabled.Train then
		return "Train"
	end
	if enabled.Throw and not full then
		return "Throw"
	end
	return nil
end

local function throwPhase()
	local ok, phase = modCall(modules.Throw, "Phase")
	if ok then
		return phase
	end
	return nil
end

local function stepThrow()
	if not modules.Throw then
		notifyOnce("noThrow", "Auto Throw", "Game throw module not found")
		return
	end
	local phase = throwPhase()
	if phase == "Aiming" then
		local ok, startTime = modCall(modules.Throw, "AimStart")
		if ok and type(startTime) == "number" and Formulas.AutoFire(serverNow() - startTime, settings.targetBonus) then
			modCall(modules.Throw, "Click")
		end
		return
	end
	if phase == "Building" then
		modCall(modules.BuildSite, "AutoTap")
		return
	end
	if phase == "Reveal" then
		local ok, waiting = modCall(modules.Reveal, "Waiting")
		if ok and waiting then
			modCall(modules.Reveal, "Choose", "Again", "Auto")
		end
		return
	end
	if phase ~= "Idle" or activityMode() ~= "Throw" or tutorialActive() then
		return
	end
	if player:GetAttribute(GameData.Attributes.Training) == true then
		callRemote("Training.Stop")
	end
	local ok, onPlatform = modCall(modules.Throw, "OnPlatform")
	if ok and not onPlatform then
		submitMove("Throw", GameData.Inferred.JobPriority.Earn, "Throw Platform", nil, true)
	end
end

local function throwInterval()
	local phase = throwPhase()
	if phase == "Aiming" or phase == "Building" then
		return 0
	end
	return 0.25
end

local function stepTrain()
	if activityMode() ~= "Train" or tutorialActive() then
		return
	end
	if modules.Throw and throwPhase() ~= "Idle" then
		return
	end
	local pad = plotPart("PlotTraining")
	if not pad then
		notifyOnce("noPad", "Auto Train", "Training pad not found")
		return
	end
	local _, _, rootPart = getCharacter()
	if not rootPart then
		return
	end
	local padPosition = positionOf(pad)
	local size = pad:IsA("BasePart") and pad.Size or Vector3.new(4, 1, 4)
	local reach = math.max(size.X, size.Y, size.Z) / 2 + GameData.TrainingPad.Margin
	local offset = rootPart.Position - padPosition
	local onPad = math.sqrt(offset.X * offset.X + offset.Z * offset.Z) <= reach and offset.Y >= -2 and offset.Y <= GameData.TrainingPad.Height
	if not onPad then
		submitMove("Train", GameData.Inferred.JobPriority.Earn, "Training Pad", nil, true)
		return
	end
	if player:GetAttribute(GameData.Attributes.Training) ~= true then
		callRemote("Training.Start", rootPart.Position)
	end
end

local function bestUnplaced(data)
	local buildings = data.Buildings
	if type(buildings) ~= "table" then
		return nil
	end
	local ranked, income = Formulas.Rank(buildings)
	local capacity = Formulas.Capacity(dataNumber(data, "PlotUpgrades"))
	local placed = Formulas.PlacedCount(buildings)
	local worstPlaced = nil
	for index = #ranked, 1, -1 do
		local entry = buildings[ranked[index]]
		if entry.Placed then
			worstPlaced = income[ranked[index]]
			break
		end
	end
	for _, uid in ipairs(ranked) do
		local entry = buildings[uid]
		if not entry.Placed and not entry.Locked then
			if placed < capacity or (worstPlaced and income[uid] > worstPlaced) then
				return uid
			end
			return nil
		end
	end
	return nil
end

local function stepPlace()
	local data = getData()
	if not data or tutorialActive() then
		return
	end
	local uid = bestUnplaced(data)
	if uid then
		callRemote("Plot.Auto", uid)
	end
end

local function stepEquipBest()
	local data = getData()
	if data and not tutorialActive() then
		callRemote("Plot.EquipBest")
	end
end

local function stepPlotUpgrade()
	local data = getData()
	if not data or tutorialActive() then
		return
	end
	local nextUpgrade = Formulas.NextUpgrade(dataNumber(data, "PlotUpgrades"))
	if nextUpgrade and dataNumber(data, "Money") >= nextUpgrade.Price then
		callRemote("Plot.Upgrade")
	end
end

local function sellList(data)
	local buildings = data.Buildings
	if type(buildings) ~= "table" then
		return {}
	end
	local ranked = Formulas.Rank(buildings)
	local capacity = Formulas.Capacity(dataNumber(data, "PlotUpgrades"))
	local keep = {}
	for index = 1, math.min(capacity, #ranked) do
		keep[ranked[index]] = true
	end
	local minPosition = Formulas.RarityPosition(settings.minRarity)
	local candidates = {}
	for uid, entry in pairs(buildings) do
		if type(entry) == "table" and not entry.Placed and not entry.Locked and not keep[uid] then
			local building = buildingById[entry.Id]
			local rarity = building and building.Rarity or 1
			local info = GameData.Buildings.Rarities[rarity]
			if rarity < minPosition and not (info and info.NeverSold) then
				table.insert(candidates, uid)
			end
		end
	end
	table.sort(candidates, function(first, second)
		local firstPrice = Formulas.SellPrice(buildings[first])
		local secondPrice = Formulas.SellPrice(buildings[second])
		if firstPrice == secondPrice then
			return tostring(first) < tostring(second)
		end
		return firstPrice < secondPrice
	end)
	local limited = {}
	for index = 1, math.min(#candidates, GameData.SellShop.MaxPerSale) do
		limited[index] = tostring(candidates[index])
	end
	return limited
end

local function stepSell()
	local data = getData()
	if not data or tutorialActive() then
		return
	end
	if backpackCount(data) < settings.sellThreshold and not backpackFull(data) then
		return
	end
	if #sellList(data) == 0 then
		return
	end
	submitMove("Sell", GameData.Inferred.JobPriority.Spend, "Sell Shop", function()
		task.wait(0.4)
		local fresh = getData()
		local list = fresh and sellList(fresh) or {}
		if #list > 0 then
			callRemote("SellShop.Sell", list)
		end
		task.wait(0.3)
	end, false)
end

local function spendPending(data)
	local nextUpgrade = Formulas.NextUpgrade(dataNumber(data, "PlotUpgrades"))
	if nextUpgrade and dataNumber(data, "Money") >= nextUpgrade.Price then
		return true
	end
	return bestUnplaced(data) ~= nil
end

local function stepBrick()
	local data = getData()
	if not data or tutorialActive() or type(data.Bricks) ~= "table" then
		return
	end
	if enabled.Master and spendPending(data) then
		return
	end
	local entry = Formulas.BrickAffordable(data.Bricks, data.EquippedBrick, dataNumber(data, "Money"))
	if not entry then
		return
	end
	submitMove("Brick", GameData.Inferred.JobPriority.Unlock, "Brick Shop", function()
		task.wait(0.4)
		local ok, result = callRemote("BrickShop.Buy", entry.Id)
		task.wait(0.3)
		local fresh = getData()
		if ok and result == true and fresh and Formulas.BrickIsBetter(entry.Id, fresh.EquippedBrick) then
			callRemote("BrickShop.Equip", entry.Id)
		end
	end, false)
end

local function stepBuyBar()
	local data = getData()
	if not data or tutorialActive() then
		return
	end
	local nextBar = GameData.Training.Bars[math.floor(dataNumber(data, "Bar")) + 1]
	if not nextBar or dataNumber(data, "Money") < nextBar.Price then
		return
	end
	if enabled.Master and spendPending(data) then
		return
	end
	submitMove("BuyBar", GameData.Inferred.JobPriority.Unlock, "Training Buy Pad", function()
		task.wait(0.4)
		callRemote("Training.BuyBar")
		task.wait(0.3)
	end, false)
end

local function stepClaims()
	local data = getData()
	if not data or tutorialActive() then
		return
	end
	local now = serverNow()
	local ready = Formulas.DailyReady(data.Daily, now)
	if ready then
		callRemote("Daily.Claim")
	end
	local states = Formulas.AdventStates(data.Advent, now)
	for day = 1, #states do
		if states[day] == "Ready" then
			callRemote("Advent.Claim", day)
			break
		end
	end
	local purchases = data.Purchases
	if type(purchases) == "table" and not purchases.FreeBuilding and freeBuildingTries < 3 then
		freeBuildingTries = freeBuildingTries + 1
		callRemote("Store.ClaimFree")
	end
end

local function stepPotions()
	local data = getData()
	if not data or type(data.Potions) ~= "table" or tutorialActive() then
		return
	end
	local now = serverNow()
	local keys = {}
	for key, count in pairs(data.Potions) do
		if type(count) == "number" and count > 0 then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	for _, key in ipairs(keys) do
		local boost = Formulas.PotionParse(key)
		if boost and (settings.potionFilter == "All" or settings.potionFilter == boost) then
			local active = Formulas.BoostRemaining(data.Boosts, boost, now) > 0
			if not active and os.clock() - (lastPotionUse[boost] or -math.huge) > 5 then
				lastPotionUse[boost] = os.clock()
				callRemote("Potion.Use", key)
				return
			end
		end
	end
end

local function redeemKnownCodes()
	local data = getData()
	local used = data and data.Codes or nil
	local names = {}
	for name in pairs(GameData.Codes.List) do
		table.insert(names, name)
	end
	table.sort(names)
	local sent = 0
	for _, name in ipairs(names) do
		local code = Formulas.CodeCheck(used, name, serverNow())
		if code and (codeAttempts[code] or 0) < 2 then
			codeAttempts[code] = (codeAttempts[code] or 0) + 1
			local ok, result = fire(remotes["Codes.Redeem"], code)
			if ok and result == true then
				sent = sent + 1
			end
			task.wait(GameData.Codes.Every)
		end
	end
	notify("Codes", tostring(sent) .. " redeemed")
end

local function doubleOffer(index)
	if unloaded or not (enabled.Double or enabled.Master) then
		return
	end
	task.spawn(function()
		callRemote("Training.Double", index)
	end)
end

if remotes["Training.Offer"] then
	table.insert(connections, remotes["Training.Offer"].OnClientEvent:Connect(doubleOffer))
end

local loopSpecs = {
	Throw = { active = function() return enabled.Throw or enabled.Master end, interval = throwInterval, step = stepThrow },
	Train = { active = function() return enabled.Train or enabled.Master end, interval = function() return 0.5 end, step = stepTrain },
	BuyBar = { active = function() return enabled.BuyBar or enabled.Master end, interval = function() return math.max(settings.delay, 1.5) end, step = stepBuyBar },
	Place = { active = function() return enabled.Place or enabled.Master end, interval = function() return math.max(settings.delay * 0.5, GameData.Placement.RemoteEvery * 2) end, step = stepPlace },
	EquipBest = { active = function() return enabled.EquipBest end, interval = function() return math.max(settings.delay, 5) end, step = stepEquipBest },
	PlotUpgrade = { active = function() return enabled.PlotUpgrade or enabled.Master end, interval = function() return math.max(settings.delay, 1.5) end, step = stepPlotUpgrade },
	Sell = { active = function() return enabled.Sell or enabled.Master end, interval = function() return math.max(settings.delay, 3) end, step = stepSell },
	Brick = { active = function() return enabled.Brick or enabled.Master end, interval = function() return math.max(settings.delay, 2) end, step = stepBrick },
	Claims = { active = function() return enabled.Claims or enabled.Master end, interval = function() return math.max(settings.delay, 5) end, step = stepClaims },
	Potions = { active = function() return enabled.Potions or enabled.Master end, interval = function() return math.max(settings.delay, 3) end, step = stepPotions },
	DataPoll = { active = function() return modules.Data == nil end, interval = function() return 2 end, step = pollData }
}

local function applyLoops()
	for name, spec in pairs(loopSpecs) do
		setLoop(name, spec.active, spec.interval, spec.step)
	end
end

local function setAutomation(name, value)
	enabled[name] = value and true or false
	applyLoops()
end

local function setToggle(control, value)
	if control and control.Set then
		local ok = pcall(control.Set, value)
		if not ok then
			pcall(control.Set, control, value)
		end
	end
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

local function flagOf(name)
	usedFlags[name] = true
	return "LCX_" .. name
end

local function section(tab, name)
	pcall(function()
		tab:CreateSection(name)
	end)
end

local function addToggle(tab, name, title, description, default, callback)
	local control = tab:CreateToggle({ Name = title, Description = description, Flag = flagOf(name), CurrentValue = default or false, Callback = callback })
	toggles[name] = control
	return control
end

local function addAutomation(tab, name, title, description)
	return addToggle(tab, name, title, description, false, function(value)
		setAutomation(name, value)
	end)
end

local function addSlider(tab, name, title, description, range, increment, default, suffix, callback)
	return tab:CreateSlider({ Name = title, Description = description, Range = range, Increment = increment, CurrentValue = default, Suffix = suffix or "", Flag = flagOf(name), Callback = callback })
end

local function addDropdown(tab, name, title, description, options, default, callback)
	return tab:CreateDropdown({
		Name = title,
		Description = description,
		Options = options,
		CurrentOption = default,
		Flag = flagOf(name),
		Callback = function(option)
			if type(option) == "table" then
				option = option[1]
			end
			if option ~= nil then
				callback(option)
			end
		end
	})
end

local function addButton(tab, title, description, interact, callback)
	return tab:CreateButton({ Name = title, Description = description, Interact = interact, Callback = callback })
end

local function paragraph(tab, title, initial)
	local first, _, third, fourth = tab:CreateParagraph({ Title = title, Content = initial, Description = title })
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
	if target.label and target.label.Parent then
		target.label.Text = text
		return
	end
	local object = target.controller
	if object then
		if object.SetContent then
			pcall(object.SetContent, object, text)
		elseif object.Set then
			pcall(object.Set, object, nil, text)
		end
	end
end

local statisticsTab = Window:CreateTab("Statistics", 4483362458)
local farmTab = Window:CreateTab("Auto Farm", 4483362458)
local trainingTab = Window:CreateTab("Training", 4483362458)
local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
local shopTab = Window:CreateTab("Shop and Eggs", 4483362458)
local teleportTab = Window:CreateTab("Teleport", 4483362458)
local utilsTab = Window:CreateTab("Utils", 4483362458)
local experimentalTab = Window:CreateTab("Experimental", 4483362458)

local leaderParagraph = paragraph(statisticsTab, "Leaderstats", "No data")
local attributeParagraph = paragraph(statisticsTab, "Player Attributes", "No data")

section(farmTab, "Throwing")
addAutomation(farmTab, "Throw", "Auto Throw", "Walks to the throw platform, releases at the gauge peak, taps the build ring and starts the next throw")
addSlider(farmTab, "TargetBonus", "Target Gauge Bonus", "Gauge value the release waits for. Higher means stronger throws", { GameData.AutoThrow.BonusMin, GameData.AutoThrow.BonusMax }, 1, GameData.AutoThrow.BonusMax, "", function(value)
	settings.targetBonus = value
end)
section(farmTab, "Rewards")
addAutomation(farmTab, "Claims", "Auto Claim Rewards", "Claims the daily reward, ready advent days and the free building when available")
addAutomation(farmTab, "Potions", "Auto Use Potions", "Drinks stored potions whenever that boost is not already active")
addDropdown(farmTab, "PotionFilter", "Potion Type", "Which stored potions Auto Use Potions may drink", { "All", "LuckPotion", "Training", "Cash" }, "All", function(option)
	settings.potionFilter = option
end)
addSlider(farmTab, "Delay", "Loop Delay", "Minimum delay between slow automation steps", { 0.5, 10 }, 0.5, 1, "s", function(value)
	settings.delay = value
end)

section(trainingTab, "Strength")
addAutomation(trainingTab, "Train", "Auto Train", "Stands on your training pad so the game keeps training and starts it when needed")
addAutomation(trainingTab, "Double", "Auto Double Offer", "Accepts every double reward offer the moment it appears")
addAutomation(trainingTab, "BuyBar", "Auto Buy Bar", "Walks to the bar buy pad and buys the next bar when you can afford it")
local trainingStatus = paragraph(trainingTab, "Training Status", "No data")

section(progressTab, "Master")
addToggle(progressTab, "Master", "Auto Progress", "Earn, then spend, then unlock. Throws or trains, places and sells buildings, upgrades the plot, buys bricks and bars", false, function(value)
	setAutomation("Master", value)
end)
addSlider(progressTab, "TrainShare", "Training Share", "Percent of each cycle Auto Progress spends training instead of throwing", { 0, 100 }, 5, 30, "%", function(value)
	settings.trainShare = value
end)
local goalParagraph = paragraph(progressTab, "Next Goal", "No data")

section(shopTab, "Buildings")
addAutomation(shopTab, "Place", "Auto Place Best", "Places your best unplaced building and swaps out weaker ones")
addAutomation(shopTab, "EquipBest", "Auto Equip Best", "Asks the server to put your best buildings on the plot")
addAutomation(shopTab, "PlotUpgrade", "Auto Upgrade Plot", "Buys the next plot upgrade when you can afford it")
addAutomation(shopTab, "Sell", "Auto Sell", "Walks to the sell shop and sells unplaced buildings below the minimum rarity")
addDropdown(shopTab, "MinRarity", "Minimum Rarity", "Buildings at or above this rarity are never sold", GameData.RarityOrder, GameData.RarityOrder[1], function(option)
	settings.minRarity = option
end)
addSlider(shopTab, "SellThreshold", "Sell Threshold", "Unplaced buildings needed before a sell trip starts", { 1, GameData.Backpack.Max }, 1, 20, "", function(value)
	settings.sellThreshold = value
end)
section(shopTab, "Bricks")
addAutomation(shopTab, "Brick", "Auto Buy Brick", "Walks to the brick shop and buys then equips the best affordable brick")
section(shopTab, "Actions")
addButton(shopTab, "Sell Now", "Runs one sell trip now", "Sell", debounced("sellNow", function()
	stepSell()
end))
addButton(shopTab, "Place Best Now", "Places the best unplaced building once", "Place", debounced("placeNow", function()
	stepPlace()
end))
addButton(shopTab, "Upgrade Plot Now", "Buys the next plot upgrade once if affordable", "Upgrade", debounced("upgradeNow", function()
	stepPlotUpgrade()
end))
addButton(shopTab, "Buy Best Brick Now", "Runs one brick purchase trip now", "Buy", debounced("brickNow", function()
	stepBrick()
end))
addButton(shopTab, "Claim Free Building", "Asks the store for the free building", "Claim", debounced("freeBuilding", function()
	callRemote("Store.ClaimFree")
end))
addButton(shopTab, "Redeem Known Codes", "Tries every code found in the game files that is not used or expired", "Redeem", debounced("redeemKnown", redeemKnownCodes))

section(teleportTab, "Movement")
addDropdown(teleportTab, "MoveMethod", "Movement Method", "Teleport jumps, Tween glides, Click To Move walks", { "Teleport", "Tween", "Click To Move" }, "Teleport", function(option)
	movement.method = option
end)
addToggle(teleportTab, "ClickDestination", "Click Destination", "Click or tap the world to move there with the chosen method", false, function(value)
	movement.clickEnabled = value and true or false
end)
addToggle(teleportTab, "ShowMarker", "Show Destination Marker", "Shows a marker at the click destination", true, function(value)
	movement.marker = value and true or false
	if not value then
		hideMarker()
	end
end)
addToggle(teleportTab, "UsePathfinding", "Use Pathfinding", "Click To Move follows computed paths around obstacles", true, function(value)
	movement.pathfinding = value and true or false
end)
addSlider(teleportTab, "TweenSpeed", "Tween Speed", "Studs per second while tweening", { 16, 300 }, 2, 80, "", function(value)
	movement.tweenSpeed = value
end)
addSlider(teleportTab, "ArrivalDistance", "Arrival Distance", "How close counts as arrived", { 1, 20 }, 1, 4, "", function(value)
	movement.arrival = value
end)
addSlider(teleportTab, "MoveTimeout", "Move Timeout", "Seconds before a movement gives up", { 3, 60 }, 1, 15, "s", function(value)
	movement.timeout = value
end)
section(teleportTab, "Destinations")
addDropdown(teleportTab, "Destination", "Destination", "Fixed place to move to", TARGETS, TARGETS[1], function(option)
	settings.selectedTarget = option
end)
addButton(teleportTab, "Move To Selected", "Moves to the selected destination using the chosen method", "Move", debounced("moveSelected", function()
	local label = settings.selectedTarget
	local stand = targetStand(label)
	if not stand then
		notify("Move", "Destination not found")
		return
	end
	showMarker(stand)
	submitMove("MoveSelected", GameData.Inferred.JobPriority.Manual, label, function()
		hideMarker()
	end, true)
end))
addButton(teleportTab, "Cancel Movement", "Stops the current movement and clears queued ones", "Cancel", function()
	MovementScheduler.Cancel()
end)

local statusParagraph = paragraph(utilsTab, "Automation Status", "No data")
addToggle(utilsTab, "AntiAfk", "Anti AFK", "Prevents the Roblox idle kick", false, function(value)
	if idleConnection then
		idleConnection:Disconnect()
		idleConnection = nil
	end
	if value and not unloaded then
		idleConnection = player.Idled:Connect(function()
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new(0, 0))
			end)
		end)
	end
end)
addSlider(utilsTab, "WalkSpeed", "Walk Speed", "Sets your walk speed. Zero keeps the game value", { 0, 200 }, 1, 0, "", function(value)
	settings.walkSpeed = value
	if value > 0 then
		controllerSet("Utils", "WalkSpeed", value)
	else
		controllerClear("Utils")
	end
end)
addButton(utilsTab, "Stop All Automation", "Turns every automation off and cancels movement", "Stop", function()
	for name, control in pairs(toggles) do
		if loopSpecs[name] or name == "Master" or name == "Double" then
			setToggle(control, false)
			enabled[name] = false
		end
	end
	applyLoops()
	MovementScheduler.Cancel()
	notify("Automation", "All automation stopped")
end)

section(experimentalTab, "Codes")
experimentalTab:CreateInput({ Name = "Code", Description = "Type a code, then press Redeem Code", PlaceholderText = "Code", CurrentValue = "", RemoveTextAfterFocusLost = false, Flag = flagOf("Code"), Callback = function(text)
	settings.code = tostring(text or "")
end })
addButton(experimentalTab, "Redeem Code", "The server decides whether the code is valid", "Redeem", debounced("redeem", function()
	local data = getData()
	local code, reason = Formulas.CodeCheck(data and data.Codes or nil, settings.code, serverNow())
	if not code then
		notify("Code", tostring(reason))
		return
	end
	callRemote("Codes.Redeem", code)
end))
section(experimentalTab, "Unverified")
for _, spec in ipairs({
	{ "Welcome Back Claim", "WelcomeBack.Claim", "welcomeBack" },
	{ "Menu Luck Claim", "MenuLuck.Claim", "menuLuck" },
	{ "Index Equip", "Index.Equip", "indexEquip" },
	{ "Unlock Go To", "Unlock.GoTo", "unlockGo" }
}) do
	addButton(experimentalTab, spec[1], spec[2] .. ". Unverified: needs more data", "Info", debounced(spec[3], function()
		callRemote(spec[2])
	end))
end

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
	local function watch(stat)
		if stat:IsA("ValueBase") then
			table.insert(statsConnections, stat.Changed:Connect(markDirty))
		end
	end
	for _, stat in ipairs(folder:GetChildren()) do
		watch(stat)
	end
	table.insert(statsConnections, folder.ChildAdded:Connect(function(stat)
		watch(stat)
		markDirty()
	end))
	table.insert(statsConnections, folder.ChildRemoved:Connect(markDirty))
	markDirty()
end

table.insert(connections, player.ChildAdded:Connect(function(child)
	if child.Name == "leaderstats" then
		watchLeaderstats(child)
	end
end))
table.insert(connections, player.AttributeChanged:Connect(markDirty))
task.spawn(function()
	local folder = player:FindFirstChild("leaderstats") or player:WaitForChild("leaderstats", 10)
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
		for _, stat in ipairs(folder:GetChildren()) do
			if stat:IsA("ValueBase") then
				stats[stat.Name] = formatValue(stat.Value)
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

local function goalLine(label, current, required)
	return label .. ": " .. commas(current) .. " / " .. commas(required) .. " (remaining " .. commas(math.max(0, required - current)) .. ")"
end

local function refreshPanels()
	local data = getData()
	local lines = {}
	if data then
		local money = dataNumber(data, "Money")
		local level = dataNumber(data, "Level")
		local upgrade = Formulas.NextUpgrade(dataNumber(data, "PlotUpgrades"))
		if upgrade then
			table.insert(lines, goalLine("Plot upgrade (" .. tostring(upgrade.Slots) .. " slots)", money, upgrade.Price))
		end
		if type(data.Bricks) == "table" then
			local brick = Formulas.BrickNext(data.Bricks)
			if brick then
				table.insert(lines, goalLine("Next brick " .. tostring(brick.Id), money, brick.Price))
			end
		end
		local nextBar = GameData.Training.Bars[math.floor(dataNumber(data, "Bar")) + 1]
		if nextBar then
			table.insert(lines, goalLine("Next training bar", money, nextBar.Price))
		end
		table.insert(lines, goalLine("Level " .. commas(level + 1), dataNumber(data, "XP"), Formulas.XPToNext(level)))
		local zoneIndex = Formulas.ZoneOfPower(level)
		local nextZone = GameData.Zones.List[zoneIndex + 1]
		if nextZone then
			table.insert(lines, goalLine("Zone " .. tostring(nextZone.Name or nextZone.Id) .. " power", level, nextZone.Power))
		else
			table.insert(lines, "Final zone reached")
		end
		table.insert(lines, goalLine("Backpack", backpackCount(data), GameData.Backpack.Max))
	end
	setParagraph(goalParagraph, #lines > 0 and table.concat(lines, "\n") or "No data")
	local trainingLines = {}
	if data then
		table.insert(trainingLines, "Level: " .. commas(dataNumber(data, "Level")))
		table.insert(trainingLines, "XP: " .. commas(dataNumber(data, "XP")) .. " / " .. commas(Formulas.XPToNext(dataNumber(data, "Level"))))
		table.insert(trainingLines, "Bar: " .. commas(dataNumber(data, "Bar")))
		table.insert(trainingLines, "Training: " .. tostring(player:GetAttribute(GameData.Attributes.Training) == true))
	end
	setParagraph(trainingStatus, #trainingLines > 0 and table.concat(trainingLines, "\n") or "No data")
	local running = {}
	for name, value in pairs(enabled) do
		if value then
			table.insert(running, name)
		end
	end
	table.sort(running)
	local job = scheduler.current and scheduler.current.owner or "Idle"
	local mode = activityMode() or "None"
	setParagraph(statusParagraph, "Movement: " .. movement.method .. "\nJob: " .. job .. "\nQueued: " .. tostring(#scheduler.queue) .. "\nMode: " .. mode .. "\nRunning: " .. (#running > 0 and table.concat(running, ", ") or "None"))
end

local function alive()
	return not unloaded
end

setLoop("StatisticsRefresh", alive, function()
	return 0.75
end, refreshStatistics)
setLoop("PanelRefresh", alive, function()
	return 1
end, refreshPanels)
applyLoops()

local missingText = ""
if #remoteMissing > 0 then
	missingText = ": " .. table.concat(remoteMissing, ", ", 1, math.min(3, #remoteMissing))
end
notify("Remote Check", tostring(remoteFound) .. " found, " .. tostring(#remoteMissing) .. " missing" .. missingText)
if not modules.Throw then
	notify("Game Modules", "Throw module not found. Auto Throw is limited")
end

local function unload()
	unloaded = true
	moveEpoch = moveEpoch + 1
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
	clearStatsConnections()
	if idleConnection then
		idleConnection:Disconnect()
		idleConnection = nil
	end
	if markerPart then
		markerPart:Destroy()
		markerPart = nil
	end
end

return {
	Tabs = { statisticsTab, farmTab, trainingTab, progressTab, shopTab, teleportTab, utilsTab, experimentalTab },
	Unload = unload
}
end

return Framework