local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local HttpService = game:GetService("HttpService")
	local LocalPlayer = Players.LocalPlayer

	local FlagPrefix = "CTY_"
	local connections = {}
	local generation = {}
	local automationToggles = {}
	local notified = {}
	local lastFired = {}
	local unloaded = false
	local idleConn = nil

	local GameData = {}
	GameData.Buildings={{id="SmallHouse",name="Small House",materials=10,materialsPerStep=0.16666666666666666,reward=750,firmLevel=1},{id="CornerShop",name="Corner Shop",materials=50,materialsPerStep=0.5,reward=1600,firmLevel=1},{id="FamilyHouse",name="Family House",materials=110,materialsPerStep=0.5,reward=3200,firmLevel=1},{id="FireStation",name="Fire Station",materials=220,materialsPerStep=2,reward=6000,firmLevel=1},{id="School",name="School",materials=380,materialsPerStep=2,reward=10500,firmLevel=1},{id="PizzaPlace",name="Pizza Place",materials=650,materialsPerStep=5,reward=13400,firmLevel=1},{id="ApartmentBlock",name="Apartment Block",materials=900,materialsPerStep=5,reward=17000,firmLevel=1},{id="GasStation",name="Gas Station",materials=1100,materialsPerStep=10,reward=21400,firmLevel=1},{id="Hospital",name="Hospital",materials=1300,materialsPerStep=5,reward=27000,firmLevel=1},{id="BowlingAlley",name="Bowling Alley",materials=1600,materialsPerStep=10,reward=33700,firmLevel=1},{id="OfficeTower",name="Office Tower",materials=1850,materialsPerStep=5,reward=42000,firmLevel=1},{id="WaterTower",name="Water Tower",materials=2200,materialsPerStep=10,reward=52200,firmLevel=1},{id="TownHall",name="Town Hall",materials=2600,materialsPerStep=10,reward=65000,firmLevel=1},{id="Carousel",name="Carousel",materials=3100,materialsPerStep=20,reward=80600,firmLevel=1},{id="Skyscraper",name="Skyscraper",materials=3600,materialsPerStep=10,reward=100000,firmLevel=1},{id="ShoppingMall",name="Shopping Mall",materials=4200,materialsPerStep=15,reward=130000,firmLevel=1},{id="PirateShip",name="Pirate Ship",materials=4550,materialsPerStep=25,reward=148000,firmLevel=1},{id="TrainStation",name="Train Station",materials=4900,materialsPerStep=20,reward=168000,firmLevel=1},{id="PoliceHQ",name="Police HQ",materials=5800,materialsPerStep=25,reward=219000,firmLevel=1},{id="RobotStatue",name="Giant Robot Statue",materials=6200,materialsPerStep=40,reward=250000,firmLevel=1},{id="Museum",name="Museum",materials=6700,materialsPerStep=25,reward=286000,firmLevel=1},{id="GrandTheater",name="Grand Theater",materials=7900,materialsPerStep=50,reward=372000,firmLevel=1},{id="VolcanoLab",name="Volcano Lab",materials=8500,materialsPerStep=50,reward=423000,firmLevel=1},{id="Hotel",name="Hotel",materials=9200,materialsPerStep=40,reward=482000,firmLevel=1},{id="DriveInCinema",name="Drive-In Cinema",materials=10000,materialsPerStep=50,reward=554000,firmLevel=1},{id="Bakery",name="Bakery",materials=10530,materialsPerStep=117,reward=603000,firmLevel=1},{id="Lighthouse",name="Lighthouse",materials=10800,materialsPerStep=40,reward=629000,firmLevel=1},{id="IceRink",name="Ice Rink",materials=11700,materialsPerStep=60,reward=709000,firmLevel=1},{id="IceCreamParlour",name="Ice Cream Parlour",materials=11990,materialsPerStep=109,reward=738000,firmLevel=1},{id="TVTower",name="TV Tower",materials=12600,materialsPerStep=50,reward=799000,firmLevel=1},{id="VikingLonghouse",name="Viking Longhouse",materials=13700,materialsPerStep=100,reward=930000,firmLevel=1},{id="FlowerShop",name="Flower Shop",materials=14040,materialsPerStep=90,reward=972000,firmLevel=1},{id="SportsArena",name="Sports Arena",materials=14800,materialsPerStep=80,reward=1070000,firmLevel=1},{id="WaterPark",name="Water Park",materials=16000,materialsPerStep=80,reward=1220000,firmLevel=1},{id="Treehouse",name="Treehouse",materials=16000,materialsPerStep=160,reward=1220000,firmLevel=1},{id="Castle",name="Castle",materials=17300,materialsPerStep=100,reward=1400000,firmLevel=1},{id="PostOffice",name="Post Office",materials=18480,materialsPerStep=154,reward=1520000,firmLevel=1},{id="GreekTemple",name="Greek Temple",materials=18600,materialsPerStep=100,reward=1530000,firmLevel=1},{id="AirportTerminal",name="Airport Terminal",materials=20000,materialsPerStep=80,reward=1680000,firmLevel=1},{id="Library",name="Library",materials=21025,materialsPerStep=145,reward=1780000,firmLevel=1},{id="Cathedral",name="Cathedral",materials=24000,materialsPerStep=100,reward=2080000,firmLevel=1},{id="VetClinic",name="Vet Clinic",materials=24500,materialsPerStep=245,reward=2130000,firmLevel=1},{id="JapanesePagoda",name="Japanese Pagoda",materials=26000,materialsPerStep=125,reward=2290000,firmLevel=1},{id="Arcade",name="Arcade",materials=27960,materialsPerStep=233,reward=2510000,firmLevel=1},{id="Observatory",name="Observatory",materials=28000,materialsPerStep=125,reward=2510000,firmLevel=1},{id="BrickPyramid",name="Brick Pyramid",materials=32000,materialsPerStep=100,reward=2970000,firmLevel=1},{id="BankVault",name="Bank Vault",materials=32490,materialsPerStep=285,reward=3030000,firmLevel=1},{id="RollerCoaster",name="Roller Coaster",materials=35000,materialsPerStep=200,reward=3310000,firmLevel=1},{id="MiniGolfCourse",name="Mini Golf Course",materials=37520,materialsPerStep=280,reward=3600000,firmLevel=1},{id="ClockTower",name="Clock Tower",materials=38000,materialsPerStep=200,reward=3650000,firmLevel=1},{id="Windmill",name="Windmill",materials=43524,materialsPerStep=279,reward=4320000,firmLevel=1},{id="Colosseum",name="Colosseum",materials=44000,materialsPerStep=200,reward=4380000,firmLevel=1},{id="GreatWallGate",name="Great Wall Gate",materials=48000,materialsPerStep=250,reward=4860000,firmLevel=1},{id="Aquarium",name="Aquarium",materials=50032,materialsPerStep=472,reward=5110000,firmLevel=1},{id="SpaceCenter",name="Space Center",materials=52000,materialsPerStep=250,reward=5350000,firmLevel=1},{id="StandingStones",name="Standing Stones Circle",materials=56000,materialsPerStep=250,reward=5860000,firmLevel=1},{id="CircusBigTop",name="Circus Big Top",materials=57962,materialsPerStep=397,reward=6110000,firmLevel=1},{id="SuspensionBridge",name="Suspension Bridge",materials=61000,materialsPerStep=250,reward=6500000,firmLevel=1},{id="DinoPark",name="Dino Park",materials=66000,materialsPerStep=400,reward=7160000,firmLevel=1},{id="MegaTower",name="Mega Tower",materials=71000,materialsPerStep=500,reward=7830000,firmLevel=1},{id="GoldenMegascraper",name="Golden Megascraper",materials=83000,materialsPerStep=500,reward=9470000,firmLevel=1},{id="GlassOfficeTower",name="Glass Office Tower",materials=92000,materialsPerStep=400,reward=10900000,firmLevel=1},{id="WizardAcademy",name="Wizard Academy",materials=97000,materialsPerStep=500,reward=11700000,firmLevel=1},{id="TwinTowers",name="Twin Towers",materials=102000,materialsPerStep=400,reward=12500000,firmLevel=1},{id="SpiralTower",name="Spiral Tower",materials=113000,materialsPerStep=500,reward=14300000,firmLevel=1},{id="SpaceNeedle",name="Space Needle",materials=125000,materialsPerStep=500,reward=16400000,firmLevel=1},{id="NeonTower",name="Neon Tower",materials=139000,materialsPerStep=500,reward=18800000,firmLevel=1},{id="MushroomVillage",name="Mushroom Village",materials=146000,materialsPerStep=1000,reward=20100000,firmLevel=1},{id="LeaningTower",name="Leaning Tower",materials=154000,materialsPerStep=700,reward=21600000,firmLevel=1},{id="SkyBridgeTowers",name="Sky Bridge Towers",materials=171000,materialsPerStep=750,reward=24800000,firmLevel=1},{id="EiffelTower",name="Eiffel Tower",materials=190000,materialsPerStep=1000,reward=28600000,firmLevel=1},{id="CrownTower",name="Crown Tower",materials=211000,materialsPerStep=1000,reward=32800000,firmLevel=1},{id="CandyFactory",name="Candy Factory",materials=222000,materialsPerStep=1000,reward=35100000,firmLevel=1},{id="MarinaSkyHotel",name="Marina Sky Hotel",materials=234000,materialsPerStep=1000,reward=37700000,firmLevel=1},{id="StackedBlockTower",name="Stacked Block Tower",materials=260000,materialsPerStep=1000,reward=43300000,firmLevel=1},{id="GiantFerrisWheel",name="Giant Ferris Wheel",materials=288000,materialsPerStep=1200,reward=49700000,firmLevel=1},{id="IglooVillage",name="Igloo Village",materials=304000,materialsPerStep=2000,reward=53400000,firmLevel=1},{id="BurjMegatower",name="Burj Megatower",materials=320000,materialsPerStep=1250,reward=57100000,firmLevel=1},{id="BuilderRushmore",name="Builder Rushmore",materials=355000,materialsPerStep=1250,reward=65600000,firmLevel=1},{id="RocketLaunchPad",name="Rocket Launch Pad",materials=394000,materialsPerStep=2000,reward=75400000,firmLevel=1},{id="SkyGardenTower",name="Sky Garden Tower",materials=437000,materialsPerStep=1900,reward=86500000,firmLevel=1},{id="FloatingSkyCastle",name="Floating Sky Castle",materials=485000,materialsPerStep=2500,reward=99400000,firmLevel=1},{id="HyperTower",name="Hyper Tower",materials=538000,materialsPerStep=2000,reward=114000000,firmLevel=1},{id="RoyalPalace",name="Royal Palace",materials=600000,materialsPerStep=2500,reward=132000000,firmLevel=1},{id="OrbitalMegaStation",name="Orbital Mega Station",materials=663000,materialsPerStep=3000,reward=151000000,firmLevel=1},{id="MoonBase",name="Moon Base",materials=736000,materialsPerStep=3200,reward=173000000,firmLevel=1},{id="UnderwaterDomeCity",name="Underwater Dome City",materials=817000,materialsPerStep=3800,reward=199000000,firmLevel=1},{id="CrystalPalace",name="Crystal Palace",materials=910000,materialsPerStep=3500,reward=229000000,firmLevel=1},{id="DragonMountainFortress",name="Dragon Mountain Fortress",materials=1010000,materialsPerStep=5000,reward=263000000,firmLevel=1},{id="DiamondSpire",name="Diamond Spire",materials=1120000,materialsPerStep=4000,reward=302000000,firmLevel=1},{id="CloudCitadel",name="Cloud Citadel",materials=1240000,materialsPerStep=5000,reward=347000000,firmLevel=1},{id="TitanMechHangar",name="Titan Mech Hangar",materials=1380000,materialsPerStep=6000,reward=399000000,firmLevel=1},{id="VolcanoThrone",name="Volcano Throne",materials=1530000,materialsPerStep=6000,reward=458000000,firmLevel=1},{id="GalaxyGate",name="Galaxy Gate",materials=1700000,materialsPerStep=6800,reward=527000000,firmLevel=1},{id="CosmicCrownTower",name="Cosmic Crown Tower",materials=1890000,materialsPerStep=7000,reward=606000000,firmLevel=1},{id="SteampunkZeppelinPort",name="Steampunk Zeppelin Port",materials=2100000,materialsPerStep=7000,reward=697000000,firmLevel=1},{id="MarsColony",name="Mars Colony",materials=2330000,materialsPerStep=10000,reward=801000000,firmLevel=1},{id="UFOMothershipDock",name="UFO Mothership Dock",materials=2590000,materialsPerStep=10000,reward=922000000,firmLevel=1},{id="SkyWhaleHarbour",name="Sky Whale Harbour",materials=2870000,materialsPerStep=10000,reward=1060000000,firmLevel=1},{id="BlackHoleStation",name="Black Hole Research Station",materials=3190000,materialsPerStep=10000,reward=1220000000,firmLevel=1},{id="PumpkinCottage",name="Pumpkin Cottage",materials=450,materialsPerStep=5,reward=12200,firmLevel=1,seasonal="Halloween",rarity="Uncommon",halloweenShare=0.45},{id="HauntedHouse",name="Haunted House",materials=1000,materialsPerStep=10,reward=20100,firmLevel=1,seasonal="Halloween",rarity="Rare",halloweenShare=0.3},{id="WitchTower",name="Witch\'s Tower",materials=2000,materialsPerStep=10,reward=48600,firmLevel=1,seasonal="Halloween",rarity="Epic",halloweenShare=0.15},{id="GraveyardChapel",name="Graveyard Chapel",materials=3300,materialsPerStep=20,reward=92600,firmLevel=1,seasonal="Halloween",rarity="Legendary",halloweenShare=0.08},{id="VampireCastle",name="Vampire Castle",materials=6000,materialsPerStep=20,reward=246000,firmLevel=1,seasonal="Halloween",rarity="Mythic",halloweenShare=0.02},{id="TuguYogyakarta",name="Tugu Yogyakarta",materials=650,materialsPerStep=13,reward=14100,firmLevel=1,seasonal="Landmark",rarity="Rare",country="ID"},{id="Alamo",name="The Alamo",materials=1300,materialsPerStep=13,reward=28400,firmLevel=1,seasonal="Landmark",rarity="Rare",country="US"},{id="IndiaGate",name="India Gate",materials=4900,materialsPerStep=98,reward=176000,firmLevel=1,seasonal="Landmark",rarity="Rare",country="IN"},{id="BrandenburgGate",name="Brandenburg Gate",materials=6700,materialsPerStep=67,reward=300000,firmLevel=1,seasonal="Landmark",rarity="Rare",country="DE"},{id="SaintBasils",name="Saint Basil\'s Cathedral",materials=12600,materialsPerStep=126,reward=839000,firmLevel=1,seasonal="Landmark",rarity="Rare",country="RU"},{id="ChichenItza",name="Chich\195\169n Itz\195\161",materials=2600,materialsPerStep=26,reward=68300,firmLevel=1,seasonal="Landmark",rarity="Rare"},{id="TuguYogyakartaStarter",name="Tugu Yogyakarta",materials=50,materialsPerStep=1,reward=2000,firmLevel=1,seasonal="Landmark",starter=true,completesAs="TuguYogyakarta"},{id="AlamoStarter",name="The Alamo",materials=50,materialsPerStep=0.5,reward=2000,firmLevel=1,seasonal="Landmark",starter=true,completesAs="Alamo"},{id="IndiaGateStarter",name="India Gate",materials=50,materialsPerStep=1,reward=2000,firmLevel=1,seasonal="Landmark",starter=true,completesAs="IndiaGate"},{id="BrandenburgGateStarter",name="Brandenburg Gate",materials=50,materialsPerStep=0.5,reward=2000,firmLevel=1,seasonal="Landmark",starter=true,completesAs="BrandenburgGate"},{id="SaintBasilsStarter",name="Saint Basil\'s Cathedral",materials=50,materialsPerStep=0.5,reward=2000,firmLevel=1,seasonal="Landmark",starter=true,completesAs="SaintBasils"},{id="ChichenItzaStarter",name="Chich\195\169n Itz\195\161",materials=50,materialsPerStep=0.5,reward=2000,firmLevel=1,seasonal="Landmark",starter=true,completesAs="ChichenItza",article=""}}
	GameData.Strength={{carry=2,points=0},{carry=3,points=25},{carry=5,points=200},{carry=8,points=800},{carry=12,points=2500},{carry=20,points=7000},{carry=30,points=20000},{carry=45,points=60000},{carry=70,points=150000},{carry=100,points=400000},{carry=150,points=1000000}}
	GameData.Speed={{mult=1,points=0},{mult=1.05,points=25},{mult=1.1,points=250},{mult=1.15,points=1000},{mult=1.2,points=3000},{mult=1.25,points=8000},{mult=1.3,points=30000},{mult=1.35,points=100000},{mult=1.4,points=300000}}
	GameData.HQ={boardName="BuildersBoard",levels={{teamSize=3,price=0},{teamSize=5,price=1000},{teamSize=10,price=25000},{teamSize=15,price=400000},{teamSize=20,price=2500000},{teamSize=24,price=8000000},{teamSize=28,price=30000000},{teamSize=32,price=100000000},{teamSize=36,price=300000000}}}
	GameData.RollBoosts={{id="Reroll",name="Free Hire",color=Color3.fromRGB(70, 190, 255)},{id="Luck",name="Luck",color=Color3.fromRGB(70, 215, 110)},{id="DoubleRoll",name="2-for-1 Hire",color=Color3.fromRGB(255, 170, 40)}}
	GameData.Roll={luckPerStack=0.25,maxLuckStacks=8,luckSpins=20,maxFreeHires=10,maxDoubleHires=3}
	GameData.Rarities={{id="Common",weight=60,carry=4,speed=0.45,color=Color3.fromRGB(205, 205, 210)},{id="Uncommon",weight=25,carry=5,speed=0.6,color=Color3.fromRGB(80, 210, 90)},{id="Rare",weight=10,carry=6,speed=0.75,color=Color3.fromRGB(60, 150, 255)},{id="Epic",weight=4,carry=7,speed=1,color=Color3.fromRGB(180, 90, 255)},{id="Legendary",weight=1,carry=8,speed=1.35,color=Color3.fromRGB(255, 200, 40)},{id="Mythic",weight=0.5,carry=12,speed=1.5,color=Color3.fromRGB(40, 230, 255)},{id="Titan",weight=0.2,carry=17,speed=1.65,color=Color3.fromRGB(255, 120, 20)},{id="Sweetheart",weight=0.08,carry=26,speed=1.8,color=Color3.fromRGB(255, 105, 190)},{id="Inferno",weight=0.03,carry=37,speed=2,color=Color3.fromRGB(255, 50, 50)},{id="Overseer",weight=0.01,carry=54,speed=2.2,color=Color3.fromRGB(205, 255, 30)},{id="Truck",weight=0.008,carry=157,speed=1.2,workerScale=1.6,color=Color3.fromRGB(255, 70, 55)},{id="Robot",weight=0.005,carry=1000,speed=0.3,workerScale=1.6,color=Color3.fromRGB(80, 235, 255)}}
	GameData.Podium={startSlots=1,maxSlots=3,slotModels={ "RollPodium2", "RollPodium", "RollPodium3" },announceFrom="Mythic",slotPrices={ 500, 8000 },rollLock={freeLocks=1,maxLocks=2,extraLockPrice=500000,extraLockRobux=99,extraLockProductId=3721596801,minInterval=0.4},luckUpgrade={maxLevel=21,basePrice=1000,priceGrowth=2,bonuses={0.05,0.12,0.22,0.35,0.5,0.7,0.95,1.25,1.65,2.15,2.75,3.55,4.55,5.8,7.4,9.4,11.9,15.1,19.1,23.9,30},prices={100,2000,6000,8000,16000,32000,64000,128000,256000,512000,1500000,2500000,4000000,6500000,10000000,17000000,28000000,45000000,75000000,120000000,200000000}},recruiterStages={{name="I",price=0,shifts={}},{name="II",price=5000000,shifts={{from="Common",share=1,to={Uncommon=0.85,Rare=0.15}}}},{name="III",price=50000000,shifts={{from="Uncommon",share=1,to={Rare=0.85,Epic=0.15}}}},{name="IV",price=500000000,shifts={{from="Rare",share=0.5,to={Epic=0.85,Legendary=0.15}}}}},luckyRoll={enabled=true,spin=15,rarity="Mythic",classicLook=true},upgradeInterval=0.5,boardDistance=24,recruiterDistance=10,oddsBoardRecruiterOffset={x=-5.5,y=4.4,z=0.5},recruiterLooks={{level=0,id="Rookie",name="Rookie"},{level=2,id="SiteLead",name="Site Lead"},{level=4,id="Manager",name="Manager"},{level=7,id="Director",name="Director"},{level=10,id="Tycoon",name="Tycoon"}},prices={Common=200,Uncommon=300,Rare=800,Epic=2500,Legendary=12000,Mythic=75000,Titan=500000,Sweetheart=3000000,Inferno=15000000,Overseer=60000000,Truck=120000000,Robot=250000000},priceGrowth=1.1,priceGrowthByRarity={},maxPriceMultiplier=20,priceTickSeconds=3,priceRounding=10,couponMaxRarity="Legendary",spinInterval=1.2,buyInterval=0.5,useDistance=12,serverDistance=24,spinSeconds=2.6,spinTicks=16,rerollCooldown=1,leaveSeconds=2.9,figureScale=1.15,animateDistance=320,waypointSeconds=8,oddsBoard=false,oddsBoardOffset={x=7.6,y=3.4,z=-2.5},oddsBoardDistance=70,chanceSeconds=6,position={x=40,z=-25}}
	GameData.AutoRoll={gamePassId=2048818440,interval=1,defaultStopAt="Mythic",minInterval=0.2,stopRarities={"Rare","Epic","Legendary","Mythic","Titan","Sweetheart","Inferno","Overseer","Truck","Robot"},stopLooks={ "SystemsEngineer", "HeartCaptain", "SupplyCommander" }}
	GameData.Sleep={enabled=true,minMinutes=5,maxMinutes=8,maxShare=0.3333333333333333,graceMinutes=4,retrySeconds=60,checkInterval=0.5,wakeDistance=16,promptDistance=9,minInterval=0.3,wakeBoostSeconds=10,wakeBoostMultiplier=1.5,roosterGamePassId=2049940390,roosterCrowSeconds=4,roosterCrowSound="rbxassetid://117258272952237",roosterFlapSound="rbxassetid://9113444620",wakeSlapSound="rbxassetid://511340819",wakeSlapVolume=0.9,roosterCluckSounds={ "rbxassetid://77584650945481", "rbxassetid://131137853843046" }}
	GameData.Conveyor={minInterval=1,promptDistance=14,extendSeconds=1.1,stages={{price=3000,gamePassId=2049286412,signLine="Bricks come halfway\nto your plot"},{price=15000,gamePassId=2049868388,signLine="Bricks come to\nyour plot\'s road"}}}
	GameData.RewardChest={enabled=true,autoOpenUpTo=3,autoOpenDelay=2.6,fromBuilding=true,spitDelay=0.9,firstHouseCollectSeconds=0,offset=Vector3.new(-16, 0, -50),coins=12,scatterMin=5,scatterMax=13,lift=1.2,buildupSeconds=3.6,autoCollectSeconds=25,pickupRadius=5,serverRadius=30,frontBand={x=32,zFar=-37,zNear=-20,padHalf=12,padFrom=-26},hardHat={enabled=true,base=0.08333333333333333,refBricks=40000,refChance=0.3333333333333333,maxChance=0.5,minRarity="Rare",always={CornerShop=true}}}
	GameData.DailyReward={enabled=true,claimHours=20,graceHours=48,minCash=250,minInterval=2,firstWinOpen=true,firstWinAfter=2,comeBackCard=true,days={{cashShare=0.25},{cashShare=0.35,epicRoll="Epic"},{cashShare=0.35,hats=1},{cashShare=0.5},{cashShare=0.6},{cashShare=0.75},{cashShare=1,hats=2,luck=0.5}}}
	GameData.Contracts={enabled=true,refreshHours=20,minInterval=0.5,crateMinRarity="Rare",fallbackPack=1,tierNames={ "EASY", "MEDIUM", "HARD" },cashShare={ 0.3, 0.6, 1 },minCash={ 250, 500, 1000 },skipTiers={{productId=3737071265,robux=29},{productId=3737101452,robux=58},{productId=3737101491,robux=116}},skipAll={productId=3737071123,robux=200},kinds={{id="deliverOwn",title="Carry {n} bricks yourself",growth=1.06,maxScale=15,tiers={ 20, 50, 120 }},{id="bricks",title="Put {n} bricks in buildings",growth=1.12,maxScale=2000,tiers={ 50, 150, 400 }},{id="finish",title="Finish {n} building(s)",group="building",tiers={ 1, 2, 3 }},{id="hire",title="Hire {n} builders",growth=1.03,maxScale=3,tiers={ 3, 6, 12 }},{id="agents",title="Answer {n} real estate agent(s)",group="market",tiers={ 1, 2, 4 }},{id="training",title="Earn {n} training points",growth=1.15,maxScale=60,tiers={ 300, 1200, 3000 }},{id="chests",title="Collect {n} reward chest(s)",group="building",tiers={ 1, 2, 3 }},{id="wake",title="Wake {n} sleeping builders",tiers={ 2, 4, 8 }},{id="spin",title="Spin the podium {n} times",tiers={ 5, 10, 20 }},{id="earn",title="Earn ${n}",rewardShare=true,tiers={ 0.5, 1, 2 },minTarget={ 1000, 2500, 5000 }},{id="sell",title="Sell {n} mini(s) to agents",group="market",tiers={ 1, 2, 3 }},{id="play",title="Play for {n} minutes",tiers={ 10, 20, 40 }}}}
	GameData.Training={passive=true,basePerSecond=5,tapBonus=1,maxTapsPerSecond=5,afkSeconds=60,afkReleaseSeconds=120,tickInterval=1,promptDistance=9,cooldown=1,waypointSeconds=6,prestigeFromTier=2,maxGymGamePassId=2049364407,upgradeInterval=0.5,boardDistance=40,combo={max=1.5,perTap=0.04,grace=0.4,decayPerSecond=0.4,publishInterval=0.2},roadGymLevels={{name="Starter Gym",multiplier=1,price=0,look="Level1",benchIncline=0,benchOffset=Vector3.new(0, 0, 0)},{name="Pro Gym",multiplier=1.25,price=2500,look="Level2",benchIncline=0,benchOffset=Vector3.new(0, 0, 0)},{name="Elite Gym",multiplier=1.5,price=75000,look="Level3",benchIncline=30,benchOffset=Vector3.new(0, 0.545, 0.26)},{name="Titan Gym",multiplier=2,price=15000000,look="Level4",benchIncline=30,benchOffset=Vector3.new(0, 0.545, 0.26)}},gyms={{name="Training Yard",multiplier=1,buildings=0},{name="Gym 2",multiplier=2,buildings=3},{name="Gym 3",multiplier=5,buildings=8},{name="Gym 4",multiplier=10,buildings=15},{name="Gym 5",multiplier=25,buildings=25},{name="Gym 6",multiplier=50,buildings=30}}}
	GameData.StatBoosts={effect="training",maxBoostedWalkSpeed=60,minInterval=1,receiptsKept=50,loadWait=30,Speed={{productId=3721145076,robux=9},{productId=3721145109,robux=19},{productId=3721145177,robux=39},{productId=3721145230,robux=79},{productId=3721145290,robux=149},{productId=3721145351,robux=299},{productId=3721145402,robux=499}},Strength={{productId=3721145453,robux=9},{productId=3721145503,robux=19},{productId=3721145581,robux=39},{productId=3721145668,robux=79},{productId=3721145729,robux=149},{productId=3721145784,robux=299},{productId=3721145857,robux=499}}}
	GameData.AutoTrain={gamePassId=0,speed=1.5,sessionMinutes=0}
	GameData.AutoCollect={gamePassId=2050198415,rate=20,fillSeconds=0.8,maxRate=400,checkInterval=0.25}
	GameData.Offline={enabled=true,efficiency=0.25,maxHours=4,minSeconds=120,maxBuildingShare=0.25,overtime={enabled=true,levels={{hours=2,share=0.25,price=0},{hours=3,share=0.3,price=250},{hours=4,share=0.35,price=12000},{hours=5,share=0.4,price=200000},{hours=6,share=0.45,price=1500000},{hours=8,share=0.5,price=10000000},{hours=10,share=0.55,price=25000000},{hours=12,share=0.65,price=60000000},{hours=16,share=0.8,price=150000000},{hours=24,share=1,price=400000000}}},boost={enabled=true,multiplier=3,productId=3721146594,robux=29,fallbackCash=5000,minInterval=1}}
	GameData.InstantUpgrade={enabled=true,minInterval=1,tiers={{maxCash=1000,productId=3721146032,robux=5},{maxCash=5000,productId=3721146081,robux=9},{maxCash=30000,productId=3721146132,robux=19},{maxCash=100000,productId=3721146195,robux=39},{maxCash=500000,productId=3721146242,robux=79},{maxCash=2500000,productId=3721146300,robux=149},{maxCash=15000000,productId=3721146339,robux=299},{maxCash=50000000,productId=3721146394,robux=499},{maxCash=150000000,productId=3721146437,robux=799},{maxCash=(1 / 0),productId=3721146527,robux=1199,cashValue=400000000}}}
	GameData.Builders={maxOwned=400,teamSize=10,scale=0.7,tripTime=24,conveyorTripTimes={ 21.5, 18 },animations={Common={carry="",empty=""},Uncommon={carry="",empty=""},Rare={carry="",empty=""},Epic={carry="",empty=""},Legendary={carry="",empty=""},Mythic={carry="",empty=""},Titan={carry="",empty=""},Sweetheart={carry="",empty=""},Inferno={carry="",empty=""},Overseer={carry="",empty=""},Truck={carry="",empty=""},Robot={carry="",empty=""}}}
	GameData.Coop={maxGuests=1,rewardShare=0.5,speedBonus=0.2,walkSpeedBonus=0.1,inviteTimeout=30,declineCooldown=120,inviteInterval=2,launchInviteWindow=600}
	GameData.RealEstate={enabled=true,queueSize=3,intervalMin=60,intervalMax=120,firstMin=15,firstMax=30,patienceSeconds=300,guideVisits=3,scale=0.85,walkSpeed=9,spawnOutside=5,arriveDistance=45,standOffset=3.5,queueStart=7,queueSpacing=5,groundRay=30,acceptDistance=40,promptDistance=12,panelCloseDistance=32,minInterval=0.5,gestureSeconds=1.8,meter={min=0.5,max=2.5,step=0.05,sweepSeconds=2,sweepPeriod=0.45,settleSeconds=0.9,highAt=1.3,lowAt=0.9,buckets={{from=0.5,to=0.75,weight=12},{from=0.75,to=0.9,weight=13},{from=0.9,to=1.4,weight=55},{from=1.4,to=2,weight=15},{from=2,to=2.5,weight=5}},ticks={0.5,1,1.5,2,2.5},low=Color3.fromRGB(235, 75, 70),middle=Color3.fromRGB(255, 214, 60),high=Color3.fromRGB(80, 200, 90)},friends={enabled=true,cap=200,minFriends=1,height=4.6,minScale=0.6,maxScale=1.2},lesson={enabled=true,look="Investor",multiplier=1.5,startDelay=3,afterDelivery=true},roaming={enabled=true,count=0,loopStep=8,walkSpeed=7,pauseMin=4,pauseMax=9,gatesMin=1,gatesMax=3,resync=2,hideDistance=80,redrawEvery=240},looks={{id="Lowballer",name="Larry"},{id="Fair",name="Fiona"},{id="Investor",name="Ivan"},{id="Tycoon",name="Tessa"}},texts={role="REAL ESTATE",queued="Waiting in line",wants="Wants your {building}",offer="${price} for your {building}",sold="SOLD!",notify="A real estate agent is waiting at your market!",panelTitle="REAL ESTATE OFFER",panelLine="wants to buy your {building}.",valueLine="Value now: ${value}",rolling="Rolling the offer...",offerLine="Offer: ${price}",sell="SELL",keep="KEEP",prompt="Talk",promptObject="Real estate agent",soldToast="Sold the {building} for ${price}!",keptToast="You kept the {building}.",refusedSell="Real estate agents buy the buildings on your market. One will come by soon!",buildingsNote="Its value grows over time. Real estate agents visit buildings on the market."}}
	GameData.Foreman={enabled=true,id="Foreman",carry=2,speed=0.9,scale=0.89,name="Bob",tag="Bob",awardAtTutorialEnd=false,awardToast="BOB joined your team: \"I\'m gonna help you from now on!\"",color=Color3.fromRGB(255, 205, 60)}
	GameData.BossRace={enabled=false,buildingsBefore=1,crewFactor=0.6,carryFactor=0.3,maxSeconds=900,bandGap=0.25,catchUp=1,easeOff=0.8,startFallback=60,prizeCash=500,hat=true,bossName="THE BOSS",winLine="Haha... beginner\'s luck! Enjoy it while it lasts.",loseLine="Too slow, rookie! Back to stacking toy blocks.",gap=3,areaHalf=40,margin=2,introLines={ "Well, well, well... look who opened a firm!", "YOU? Running a building company? Don\'t make me laugh.", "My crew builds right next to yours. First one done wins!" }}
	GameData.Scalars = {MaxPlots = 6, BaseWalkSpeed = 16, MaxWalkSpeed = 24, CashPerMaterial = 5, StartingCash = 0}
	GameData.Carry = {holdRate = 6, tapMaxPerSecond = 10, tapBurst = 2, holdDelay = 0.22, zoneMargin = 2.5, zoneHeadroom = 12, zonePollRate = 12, travelCheck = {enabled = true, speedSlack = 1.6, marginSeconds = 1}}
	GameData.RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Titan", "Sweetheart", "Inferno", "Overseer", "Truck", "Robot"}
	GameData.Paths = {PlotsFolder = "Plots", PlotPrefix = "Plot", MapFolder = "Map", SharedPickupZone = "SharedPickupZone", PickupZoneByConveyorLevel = {"MidPalletPickupZone", "PalletPickupZone"}, DepositZone = "DepositZone"}
	GameData.Attributes = {
		Player = {"PlotId", "DataLoaded", "TutorialDone", "Cash", "Carrying", "StrengthLevel", "StrengthPoints", "StrengthBoostTier", "SpeedLevel", "SpeedPoints", "SpeedBoostTier", "BuildingsCompleted", "ConveyorLevel", "TrainingStation", "TrainingPaused", "AutoTrainPass", "AutoRollPass", "AutoRollOn", "AutoRollStopAt", "GymPass", "DailyEnabled", "DailyNextAt", "DailyStreak", "Contracts", "LuckLevel", "RollSlots", "RecruiterStage", "HqLevel", "OvertimeLevel", "HqMaxLevel", "FreeHires", "DoubleHires", "LuckStacks", "Builders", "TeamSize", "WorkPlotId", "OfferCoupon", "MarketExpansions", "OfflineBricks", "VipPass"},
		Plot = {"OwnerUserId", "PlotIndex", "GymLevel", "AwaitingNext", "Delivered", "BuildingIndex", "Offer", "OfferRarity", "OfferVariant", "OfferPrice", "OfferFree", "OfferLocked", "OfferCanReroll", "OfferSpin", "OfferStage", "OfferLuck", "SleepingSlots", "LocksUsed", "LockLimit"}
	}
	GameData.Formulas = {
		carryCapacity = function(strengthLevel)
			local index = math.clamp(math.floor(strengthLevel), 1, #GameData.Strength)
			return GameData.Strength[index].carry
		end,
		luckUpgradePrice = function(level)
			local upgrade = GameData.Podium.luckUpgrade
			local listed = upgrade.prices[level]
			if listed then
				return listed
			end
			return math.floor(upgrade.basePrice * upgrade.priceGrowth ^ (level - 1) + 0.5)
		end,
		slotAttribute = function(base, slot)
			if slot <= 1 then
				return base
			end
			return base .. slot
		end,
		nextHq = function(level, maxLevel)
			local levels = GameData.HQ.levels
			if math.min(#levels, maxLevel) <= level then
				return nil
			end
			return levels[level + 1]
		end,
		nextOvertime = function(level)
			local overtime = GameData.Offline.overtime
			if not overtime.enabled or #overtime.levels - 1 <= level then
				return nil
			end
			return overtime.levels[level + 2]
		end,
		nextRecruiter = function(stage)
			return GameData.Podium.recruiterStages[stage + 1]
		end,
		nextSlot = function(slots)
			local price = GameData.Podium.slotPrices[slots]
			if GameData.Podium.maxSlots > slots and type(price) == "number" then
				return price
			end
			return nil
		end,
		nextConveyor = function(level)
			return GameData.Conveyor.stages[math.max(math.floor(level), 0) + 1]
		end,
		nextGym = function(level)
			return GameData.Training.roadGymLevels[math.floor(level) + 1]
		end
	}
	GameData.Inferred = {MapBoundLimit = 5000, ChestStandOff = 4, UpgradeBoardDistanceAssumed = false, AttributeHolderFallback = "Player attributes first, then own plot attributes"}

	local RarityRank = {}
	for index, rarityName in ipairs(GameData.RarityOrder) do
		RarityRank[rarityName] = index
	end

	local RemoteSchema = {
		GrabBricks = {path = "ReplicatedStorage.Remotes.GrabBricks", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"tap", "hold", "release"}}}, minInterval = 0.12, status = "verified"},
		PodiumSpin = {path = "ReplicatedStorage.Remotes.PodiumSpin", kind = "RemoteEvent", params = {}, minInterval = GameData.Podium.spinInterval, status = "verified"},
		PodiumBuy = {path = "ReplicatedStorage.Remotes.PodiumBuy", kind = "RemoteEvent", params = {{name = "slot", type = "number"}, {name = "useCoupon", type = "boolean"}}, minInterval = GameData.Podium.buyInterval, status = "verified"},
		ClaimDaily = {path = "ReplicatedStorage.Remotes.ClaimDaily", kind = "RemoteEvent", params = {}, minInterval = GameData.DailyReward.minInterval, status = "verified"},
		StartNextBuilding = {path = "ReplicatedStorage.Remotes.StartNextBuilding", kind = "RemoteEvent", params = {}, minInterval = 1, status = "verified"},
		RewardChestCollect = {path = "ReplicatedStorage.Remotes.RewardChestCollect", kind = "RemoteEvent", params = {{name = "id", type = "number"}}, minInterval = 0.1, status = "verified"},
		BuyRollUpgrade = {path = "ReplicatedStorage.Remotes.BuyRollUpgrade", kind = "RemoteEvent", params = {{name = "kind", type = "string", values = {"Hq", "Overtime", "Luck", "Slots", "Recruiter"}}}, minInterval = GameData.Podium.upgradeInterval, status = "verified"},
		UpgradeGym = {path = "ReplicatedStorage.Remotes.UpgradeGym", kind = "RemoteEvent", params = {{name = "payment", type = "string", values = {"cash", "pass"}}, {name = "plotIndex", type = "number"}}, minInterval = GameData.Training.upgradeInterval, status = "verified"},
		TrainTap = {path = "ReplicatedStorage.Remotes.TrainTap", kind = "RemoteEvent", params = {}, minInterval = 1 / GameData.Training.maxTapsPerSecond, status = "verified"},
		TrainLeave = {path = "ReplicatedStorage.Remotes.TrainLeave", kind = "RemoteEvent", params = {}, minInterval = 0.5, status = "verified"},
		Contracts = {path = "ReplicatedStorage.Remotes.Contracts", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"claim"}}, {name = "slot", type = "number"}, {name = "stateId", type = "number"}}, minInterval = GameData.Contracts.minInterval, status = "verified"},
		BuyConveyor = {path = "ReplicatedStorage.Remotes.BuyConveyor", kind = "RemoteEvent", params = {{name = "payment", type = "string", values = {"cash"}}}, minInterval = GameData.Conveyor.minInterval, status = "verified"},
		AutoBestTeam = {path = "ReplicatedStorage.Remotes.AutoBestTeam", kind = "RemoteEvent", params = {}, minInterval = 1, status = "verified"},
		AutoRoll = {path = "ReplicatedStorage.Remotes.AutoRoll", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"toggle", "stopAt"}}, {name = "value", type = "boolean or string"}}, minInterval = GameData.AutoRoll.minInterval, status = "verified"},
		WakeBuilder = {path = "ReplicatedStorage.Remotes.WakeBuilder", kind = "RemoteEvent", params = {{name = "slot", type = "number"}}, minInterval = GameData.Sleep.minInterval, status = "unverified"},
		RealEstateRespond = {path = "ReplicatedStorage.Remotes.RealEstateRespond", kind = "RemoteEvent", params = {{name = "visitId", type = "number"}, {name = "choice", type = "string", values = {"open", "sell", "keep"}}}, minInterval = 0.5, status = "unverified"},
		MiniAction = {path = "ReplicatedStorage.Remotes.MiniAction", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"showcase", "takeBack"}}, {name = "miniId", type = "string"}}, minInterval = 0.5, status = "unverified"},
		CityEdit = {path = "ReplicatedStorage.Remotes.CityEdit", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"place", "move", "remove", "clear"}}}, minInterval = 0.5, status = "unverified"},
		RewardChest = {path = "ReplicatedStorage.Remotes.RewardChest", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"}
	}

	local Remotes = {}
	local missingRemotes = {}
	local remoteCount = 0
	local foundCount = 0
	local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 10)
	for remoteName in pairs(RemoteSchema) do
		remoteCount = remoteCount + 1
		local remote = remotesFolder and remotesFolder:FindFirstChild(remoteName)
		if remote then
			Remotes[remoteName] = remote
			foundCount = foundCount + 1
		else
			table.insert(missingRemotes, remoteName)
		end
	end
	table.sort(missingRemotes)

	local State = {
		movementMethod = "Teleport",
		tweenSpeed = 20,
		arrivalDistance = 4,
		moveTimeout = 10,
		usePathfinding = false,
		showMarker = true,
		clickDestination = false,
		selectedLocation = "Deposit Zone",
		minRarity = GameData.RarityOrder[1],
		upgradeSelection = {},
		trainDelay = 0.25,
		grabDelay = 0.15,
		loopDelay = 1,
		walkSpeed = GameData.Scalars.MaxWalkSpeed,
		walkSpeedOn = false,
		master = false,
		toggles = {}
	}

	-- Modul yang menggerakkan karakter (dipakai scheduler agar tidak bolak-balik ke origin)
	local MovementModules = {"Grab", "Chests", "Podium"}
	local function movementModulesActive()
		if State.master then
			return true
		end
		for _, moduleName in ipairs(MovementModules) do
			if State.toggles[moduleName] == true then
				return true
			end
		end
		return false
	end

	local function notifyOnce(key, title, content)
		if notified[key] then
			return
		end
		notified[key] = true
		Gui:Notify({Title = title, Content = content, Duration = 4})
	end

	local function resolve(root, ...)
		local current = root
		for _, childName in ipairs({...}) do
			if typeof(current) ~= "Instance" then
				return nil
			end
			current = current:FindFirstChild(childName)
			if not current then
				return nil
			end
		end
		return current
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
			if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(arguments, 1, arguments.n))
				return true
			end
			return nil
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

	local function fireRemote(remoteName, ...)
		local schema = RemoteSchema[remoteName]
		local remote = Remotes[remoteName]
		if not schema or not remote then
			notifyOnce("missing_" .. tostring(remoteName), "Missing Remote", tostring(remoteName) .. " was not found")
			return false
		end
		if schema.status ~= "verified" then
			notifyOnce("unverified_" .. remoteName, "Unverified", "Unverified: needs more data")
			return false
		end
		local now = os.clock()
		if lastFired[remoteName] and now - lastFired[remoteName] < schema.minInterval then
			return false
		end
		lastFired[remoteName] = now
		local ok = fire(remote, ...)
		return ok
	end

	local function clampInterval(remoteName, interval)
		local schema = RemoteSchema[remoteName]
		return math.max(interval, schema and schema.minInterval or 0.1)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		if not isActive or unloaded then
			return
		end
		local myGeneration = generation[name]
		task.spawn(function()
			while not unloaded and generation[name] == myGeneration do
				pcall(fn)
				local interval = 0.5
				local ok, value = pcall(intervalFn)
				if ok and type(value) == "number" then
					interval = value
				end
				task.wait(math.max(interval, 0.05) + math.random() * 0.05)
			end
		end)
	end

	local function readNumber(name, default)
		local value = LocalPlayer:GetAttribute(name)
		if type(value) ~= "number" then
			local plot = nil
			local plotId = LocalPlayer:GetAttribute("PlotId")
			if type(plotId) == "number" and plotId ~= 0 then
				plot = resolve(Workspace, GameData.Paths.PlotsFolder, GameData.Paths.PlotPrefix .. plotId)
			end
			value = plot and plot:GetAttribute(name)
		end
		if type(value) ~= "number" then
			return default
		end
		return value
	end

	local function getPlot()
		local plotId = LocalPlayer:GetAttribute("PlotId")
		if type(plotId) ~= "number" or plotId == 0 then
			return nil
		end
		return resolve(Workspace, GameData.Paths.PlotsFolder, GameData.Paths.PlotPrefix .. plotId)
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		local sign = value < 0 and "-" or ""
		local absolute = math.abs(value)
		local text
		if absolute % 1 ~= 0 then
			text = string.format("%.2f", absolute)
		else
			text = string.format("%.0f", absolute)
		end
		local whole, fraction = text:match("^(%d+)(%.?%d*)$")
		if not whole then
			return sign .. text
		end
		local grouped = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return sign .. grouped .. fraction
	end

	local function partPosition(instance)
		if typeof(instance) ~= "Instance" then
			return nil
		end
		if instance:IsA("BasePart") then
			return instance.Position + Vector3.new(0, instance.Size.Y / 2 + 3, 0)
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position + Vector3.new(0, 4, 0)
		end
		return nil
	end

	local MovementState = {activeTween = nil, marker = nil}
	local Scheduler = {queue = {}, current = nil, busy = false, origin = nil, served = {}, counter = 0}
	local Priority = {ManualClick = 90, MoveToSelected = 80, Chests = 60, Grab = 50, Podium = 40}

	local function ensureMarker()
		if MovementState.marker and MovementState.marker.Parent then
			return MovementState.marker
		end
		local marker = Instance.new("Part")
		marker.Name = "DestinationMarker"
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.5, 1.5, 1.5)
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(0, 200, 220)
		marker.Transparency = 1
		marker.Parent = Workspace
		MovementState.marker = marker
		return marker
	end

	local function showMarker(position)
		if not State.showMarker then
			return
		end
		local marker = ensureMarker()
		marker.Position = position
		marker.Transparency = 0.2
	end

	local function hideMarker()
		if MovementState.marker then
			MovementState.marker.Transparency = 1
		end
	end

	local function releaseMovement()
		if MovementState.activeTween then
			pcall(function()
				MovementState.activeTween:Cancel()
				MovementState.activeTween:Destroy()
			end)
			MovementState.activeTween = nil
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
	end

	local function moveTo(position, options)
		options = options or {}
		local method = options.method or State.movementMethod
		local timeout = options.timeout or State.moveTimeout
		local isCancelled = options.isCancelled or function()
			return false
		end
		local _, _, startRoot = getCharacter()
		if not startRoot then
			return false
		end
		local function aborted()
			return unloaded or isCancelled() or getCharacter() == nil
		end
		local function arrived()
			local _, _, root = getCharacter()
			return root ~= nil and (root.Position - position).Magnitude <= State.arrivalDistance
		end
		local function tweenTo()
			local _, _, root = getCharacter()
			if not root then
				return false
			end
			local distance = (root.Position - position).Magnitude
			local duration = math.max(distance / math.max(State.tweenSpeed, 1), 0.05)
			if MovementState.activeTween then
				pcall(function()
					MovementState.activeTween:Cancel()
					MovementState.activeTween:Destroy()
				end)
				MovementState.activeTween = nil
			end
			local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
			MovementState.activeTween = tween
			local finished = false
			local completedConn = tween.Completed:Connect(function()
				finished = true
			end)
			tween:Play()
			local startedAt = os.clock()
			while not finished do
				if aborted() or os.clock() - startedAt > math.max(timeout, duration + 1) then
					break
				end
				task.wait(0.05)
			end
			completedConn:Disconnect()
			pcall(function()
				tween:Cancel()
				tween:Destroy()
			end)
			if MovementState.activeTween == tween then
				MovementState.activeTween = nil
			end
			return finished and arrived()
		end
		local function walkTo()
			local _, humanoid, root = getCharacter()
			if not humanoid or not root then
				return false
			end
			local startedAt = os.clock()
			local waypoints = nil
			if State.usePathfinding then
				local path = PathfindingService:CreatePath()
				local computed = pcall(function()
					path:ComputeAsync(root.Position, position)
				end)
				if computed and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end
			if waypoints then
				for _, waypoint in ipairs(waypoints) do
					if waypoint.Action == Enum.PathWaypointAction.Jump then
						humanoid.Jump = true
					end
					humanoid:MoveTo(waypoint.Position)
					local waypointStart = os.clock()
					while true do
						if aborted() or os.clock() - startedAt > timeout then
							return false
						end
						local _, _, currentRoot = getCharacter()
						if currentRoot and (currentRoot.Position - waypoint.Position).Magnitude <= 3.5 then
							break
						end
						if os.clock() - waypointStart > 1.5 then
							humanoid:MoveTo(waypoint.Position)
							waypointStart = os.clock()
						end
						task.wait(0.1)
					end
				end
				return arrived()
			end
			local lastIssue = 0
			while not arrived() do
				if aborted() or os.clock() - startedAt > timeout then
					break
				end
				if os.clock() - lastIssue >= 1.5 then
					humanoid:MoveTo(position)
					lastIssue = os.clock()
				end
				task.wait(0.1)
			end
			return arrived()
		end
		local success = false
		if method == "Teleport" then
			startRoot.CFrame = CFrame.new(position)
			success = true
		elseif method == "Tween" then
			success = tweenTo()
		else
			success = walkTo()
			releaseMovement()
			if not success and not aborted() then
				success = tweenTo()
			end
		end
		return success
	end

	local function removeJobs(owner)
		for index = #Scheduler.queue, 1, -1 do
			if Scheduler.queue[index].owner == owner then
				table.remove(Scheduler.queue, index)
			end
		end
		if Scheduler.current and Scheduler.current.owner == owner then
			Scheduler.current.cancelled = true
			Scheduler.current.requeue = false
		end
	end

	local function clearScheduler()
		Scheduler.queue = {}
		if Scheduler.current then
			Scheduler.current.cancelled = true
			Scheduler.current.requeue = false
		end
	end

	local function submitJob(job)
		job.dedupe = job.owner .. ":" .. tostring(job.key)
		if job.owner == "ManualClick" then
			removeJobs("ManualClick")
		end
		for _, queued in ipairs(Scheduler.queue) do
			if queued.dedupe == job.dedupe then
				return false
			end
		end
		if Scheduler.current and Scheduler.current.dedupe == job.dedupe and not Scheduler.current.cancelled then
			return false
		end
		job.timeout = job.timeout or 40
		job.cancelled = false
		job.requeue = true
		job.requeued = false
		table.insert(Scheduler.queue, job)
		local running = Scheduler.current
		if running and job.priority > running.priority and job.preempts then
			running.cancelled = true
		end
		return true
	end

	local function pickJob()
		local bestIndex = nil
		for index, job in ipairs(Scheduler.queue) do
			if not bestIndex then
				bestIndex = index
			else
				local best = Scheduler.queue[bestIndex]
				local jobServed = Scheduler.served[job.owner] or 0
				local bestServed = Scheduler.served[best.owner] or 0
				if job.priority > best.priority or (job.priority == best.priority and jobServed < bestServed) then
					bestIndex = index
				end
			end
		end
		if bestIndex then
			return table.remove(Scheduler.queue, bestIndex)
		end
		return nil
	end

	local function schedulerStep()
		if Scheduler.current then
			return
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			Scheduler.busy = false
			Scheduler.origin = nil
			return
		end
		local job = pickJob()
		if not job then
			if Scheduler.busy then
				-- Jangan kembali ke origin selama modul gerak masih aktif (mencegah bolak-balik tiap siklus)
				if movementModulesActive() then
					return
				end
				local origin = Scheduler.origin
				Scheduler.busy = false
				Scheduler.origin = nil
				if origin and (rootPart.Position - origin).Magnitude > State.arrivalDistance then
					moveTo(origin, {timeout = State.moveTimeout})
				end
			end
			return
		end
		if not Scheduler.busy then
			Scheduler.busy = true
			Scheduler.origin = rootPart.Position
		end
		Scheduler.current = job
		Scheduler.counter = Scheduler.counter + 1
		Scheduler.served[job.owner] = Scheduler.counter
		job.deadline = os.clock() + job.timeout
		local function isCancelled()
			return job.cancelled or unloaded or os.clock() > job.deadline or getCharacter() == nil
		end
		pcall(job.run, isCancelled)
		releaseMovement()
		hideMarker()
		-- Gerakan manual: posisi tujuan menjadi origin baru (tidak ditarik balik)
		if job.stay then
			local _, _, currentRoot = getCharacter()
			if currentRoot then
				Scheduler.origin = currentRoot.Position
			end
		end
		Scheduler.current = nil
		if job.cancelled and job.requeue and not job.requeued and getCharacter() ~= nil and not unloaded then
			job.requeued = true
			job.cancelled = false
			table.insert(Scheduler.queue, job)
		end
	end

	local CharacterController = {registrations = {}, original = nil}

	local function registerWalkSpeed(owner, value)
		CharacterController.registrations[owner] = value
	end

	local function applyCharacter()
		local _, humanoid = getCharacter()
		if not humanoid then
			CharacterController.original = nil
			return
		end
		local wanted = nil
		for _, value in pairs(CharacterController.registrations) do
			if wanted == nil or value > wanted then
				wanted = value
			end
		end
		if wanted ~= nil then
			if CharacterController.original == nil then
				CharacterController.original = humanoid.WalkSpeed
			end
			humanoid.WalkSpeed = wanted
		elseif CharacterController.original ~= nil then
			humanoid.WalkSpeed = CharacterController.original
			CharacterController.original = nil
		end
	end

	local function restoreCharacter()
		CharacterController.registrations = {}
		applyCharacter()
	end

	local function getPickupZone()
		local plot = getPlot()
		local conveyorLevel = math.floor(readNumber("ConveyorLevel", 0))
		local zoneName = GameData.Paths.PickupZoneByConveyorLevel[conveyorLevel]
		if plot and zoneName then
			local zone = plot:FindFirstChild(zoneName)
			if zone and zone:IsA("BasePart") then
				return zone
			end
		end
		local map = Workspace:FindFirstChild(GameData.Paths.MapFolder)
		local shared = map and map:FindFirstChild(GameData.Paths.SharedPickupZone)
		if shared and shared:IsA("BasePart") then
			return shared
		end
		return nil
	end

	local podiumDeskCache = nil
	local function getPodiumDesk()
		local plot = getPlot()
		if not plot then
			return nil
		end
		if podiumDeskCache and podiumDeskCache:IsDescendantOf(plot) then
			return podiumDeskCache
		end
		for _, modelName in ipairs(GameData.Podium.slotModels) do
			local found = plot:FindFirstChild(modelName, true)
			if found then
				podiumDeskCache = found
				return found
			end
		end
		return nil
	end

	local LocationResolvers = {
		["Deposit Zone"] = function()
			local plot = getPlot()
			return plot and plot:FindFirstChild(GameData.Paths.DepositZone)
		end,
		["Pickup Zone"] = getPickupZone,
		["Shared Pickup Zone"] = function()
			local map = Workspace:FindFirstChild(GameData.Paths.MapFolder)
			return map and map:FindFirstChild(GameData.Paths.SharedPickupZone)
		end,
		["Podium Desk"] = getPodiumDesk
	}
	local LocationNames = {"Deposit Zone", "Pickup Zone", "Shared Pickup Zone", "Podium Desk"}

	-- Delivery tanpa teleport: picu TouchInterest di Workspace.Plots.PlotN.DepositZone
	local function touchDeposit(deposit, isCancelled)
		if type(firetouchinterest) ~= "function" then
			notifyOnce("nofiretouch", "Auto Deliver", "firetouchinterest tidak tersedia, memakai pergerakan biasa")
			return false
		end
		if typeof(deposit) ~= "Instance" or not deposit:IsA("BasePart") then
			return false
		end
		local touchInterest = deposit:FindFirstChild("TouchInterest") or deposit:FindFirstChildOfClass("TouchTransmitter")
		if not touchInterest then
			notifyOnce("notouchinterest", "Auto Deliver", "DepositZone tidak punya TouchInterest, memakai pergerakan biasa")
			return false
		end
		local waitStart = os.clock()
		while not isCancelled() and readNumber("Carrying", 0) > 0 and os.clock() - waitStart < 4 do
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return false
			end
			pcall(firetouchinterest, rootPart, deposit, 0)
			task.wait(0.05)
			pcall(firetouchinterest, rootPart, deposit, 1)
			task.wait(0.25)
		end
		return readNumber("Carrying", 0) <= 0
	end

	local function grabJobRun(isCancelled)
		local zone = getPickupZone()
		local plot = getPlot()
		if not zone or not plot then
			return
		end

		-- 1) Ambil brick di pickup zone (tetap perlu berada di sana)
		local zonePosition = partPosition(zone)
		if not zonePosition or not moveTo(zonePosition, {isCancelled = isCancelled}) then
			return
		end
		local capacity = GameData.Formulas.carryCapacity(readNumber("StrengthLevel", 1))
		while not isCancelled() and readNumber("Carrying", 0) < capacity do
			fireRemote("GrabBricks", "tap")
			task.wait(math.max(State.grabDelay, RemoteSchema.GrabBricks.minInterval))
		end
		if isCancelled() then
			return
		end
		if readNumber("Carrying", 0) <= 0 then
			return
		end

		-- 2) Deliver lewat TouchInterest DepositZone (tanpa teleport)
		local deposit = plot:FindFirstChild(GameData.Paths.DepositZone)
		if not deposit then
			return
		end
		if touchDeposit(deposit, isCancelled) then
			return
		end
		if isCancelled() then
			return
		end

		-- 3) Fallback: jalan/teleport ke DepositZone seperti sebelumnya
		local depositPosition = partPosition(deposit)
		if not depositPosition or not moveTo(depositPosition, {isCancelled = isCancelled}) then
			return
		end
		local waitStart = os.clock()
		while not isCancelled() and readNumber("Carrying", 0) > 0 and os.clock() - waitStart < 4 do
			task.wait(0.2)
		end
	end

	local PendingChests = {}
	local chestConnection = nil

	local function collectChestEntries(value, depth)
		if type(value) ~= "table" or depth > 2 then
			return
		end
		if typeof(value.position) == "Vector3" and type(value.id) == "number" then
			PendingChests[value.id] = {id = value.id, position = value.position, hat = value.hat == true, seenAt = os.clock()}
			return
		end
		for _, child in pairs(value) do
			collectChestEntries(child, depth + 1)
		end
	end

	local function connectChests()
		if chestConnection or not Remotes.RewardChest then
			return
		end
		chestConnection = Remotes.RewardChest.OnClientEvent:Connect(function(...)
			if not (State.master or State.toggles.Chests == true) then
				return
			end
			for _, argument in ipairs({...}) do
				collectChestEntries(argument, 0)
			end
		end)
		table.insert(connections, chestConnection)
	end

	local function chestJobRun(chest)
		return function(isCancelled)
			local _, _, rootPart = getCharacter()
			if not rootPart then
				return
			end
			if (rootPart.Position - chest.position).Magnitude > GameData.RewardChest.pickupRadius then
				local target = chest.position + Vector3.new(0, GameData.Inferred.ChestStandOff, 0)
				if not moveTo(target, {isCancelled = isCancelled}) then
					return
				end
			end
			if fireRemote("RewardChestCollect", chest.id) then
				PendingChests[chest.id] = nil
			end
		end
	end

	local function podiumDecision()
		local plot = getPlot()
		if not plot then
			return nil, nil
		end
		local cash = readNumber("Cash", 0)
		local slots = math.floor(readNumber("RollSlots", GameData.Podium.startSlots))
		local minRank = RarityRank[State.minRarity] or 1
		local spinNeeded = false
		for slot = 1, slots do
			local rarity = plot:GetAttribute(GameData.Formulas.slotAttribute("OfferRarity", slot))
			local locked = plot:GetAttribute(GameData.Formulas.slotAttribute("OfferLocked", slot)) == true
			if type(rarity) == "string" and rarity ~= "" then
				local rank = RarityRank[rarity]
				local price = plot:GetAttribute(GameData.Formulas.slotAttribute("OfferPrice", slot))
				local free = plot:GetAttribute(GameData.Formulas.slotAttribute("OfferFree", slot)) == true
				if rank and rank >= minRank and (free or (type(price) == "number" and price <= cash)) then
					return "buy", slot
				end
				if rank and rank < minRank and not locked and plot:GetAttribute(GameData.Formulas.slotAttribute("OfferCanReroll", slot)) == true then
					spinNeeded = true
				end
			elseif not locked then
				spinNeeded = true
			end
		end
		if spinNeeded then
			return "spin", nil
		end
		return nil, nil
	end

	local function podiumJobRun(isCancelled)
		local desk = getPodiumDesk()
		local deskPosition = desk and partPosition(desk)
		if not deskPosition or not moveTo(deskPosition, {isCancelled = isCancelled}) then
			return
		end
		for _ = 1, 12 do
			if isCancelled() then
				return
			end
			local action, slot = podiumDecision()
			if not action then
				return
			end
			if action == "buy" then
				fireRemote("PodiumBuy", slot, false)
				task.wait(RemoteSchema.PodiumBuy.minInterval + 0.1)
			else
				fireRemote("PodiumSpin")
				task.wait(GameData.Podium.spinSeconds + 0.3)
			end
		end
	end

	local function buildUpgradeCandidates()
		local candidates = {}
		local gymLevel = math.floor(readNumber("GymLevel", 1))
		local nextGym = GameData.Formulas.nextGym(gymLevel)
		if nextGym then
			table.insert(candidates, {name = "Gym", price = nextGym.price, label = "Gym Level " .. (gymLevel + 1) .. " (" .. nextGym.name .. ")", fire = function()
				local plot = getPlot()
				local plotIndex = plot and plot:GetAttribute("PlotIndex")
				if type(plotIndex) ~= "number" then
					notifyOnce("plotindex", "Gym Upgrade", "Plot index not available yet")
					return false
				end
				return fireRemote("UpgradeGym", "cash", plotIndex)
			end})
		end
		local hqLevel = math.floor(readNumber("HqLevel", 1))
		local nextHq = GameData.Formulas.nextHq(hqLevel, math.floor(readNumber("HqMaxLevel", #GameData.HQ.levels)))
		if nextHq then
			table.insert(candidates, {name = "HQ", price = nextHq.price, label = "HQ Level " .. (hqLevel + 1) .. " (team " .. nextHq.teamSize .. ")", fire = function()
				return fireRemote("BuyRollUpgrade", "Hq")
			end})
		end
		local overtimeLevel = math.floor(readNumber("OvertimeLevel", 0))
		local nextOvertime = GameData.Formulas.nextOvertime(overtimeLevel)
		if nextOvertime then
			table.insert(candidates, {name = "Overtime", price = nextOvertime.price, label = "Overtime Level " .. (overtimeLevel + 1) .. " (" .. nextOvertime.hours .. "h)", fire = function()
				return fireRemote("BuyRollUpgrade", "Overtime")
			end})
		end
		local luckLevel = math.floor(readNumber("LuckLevel", 0))
		if luckLevel < GameData.Podium.luckUpgrade.maxLevel then
			table.insert(candidates, {name = "Luck", price = GameData.Formulas.luckUpgradePrice(luckLevel + 1), label = "Luck Level " .. (luckLevel + 1), fire = function()
				return fireRemote("BuyRollUpgrade", "Luck")
			end})
		end
		local slots = math.floor(readNumber("RollSlots", GameData.Podium.startSlots))
		local slotPrice = GameData.Formulas.nextSlot(slots)
		if slotPrice then
			table.insert(candidates, {name = "Slots", price = slotPrice, label = "Roll Slot " .. (slots + 1), fire = function()
				return fireRemote("BuyRollUpgrade", "Slots")
			end})
		end
		local recruiterStage = math.clamp(math.floor(readNumber("RecruiterStage", 1)), 1, #GameData.Podium.recruiterStages)
		local nextRecruiter = GameData.Formulas.nextRecruiter(recruiterStage)
		if nextRecruiter then
			table.insert(candidates, {name = "Recruiter", price = nextRecruiter.price, label = "Recruiter Stage " .. nextRecruiter.name, fire = function()
				return fireRemote("BuyRollUpgrade", "Recruiter")
			end})
		end
		local conveyorLevel = math.floor(readNumber("ConveyorLevel", 0))
		local nextConveyor = GameData.Formulas.nextConveyor(conveyorLevel)
		if nextConveyor then
			table.insert(candidates, {name = "Conveyor", price = nextConveyor.price, label = "Conveyor Stage " .. (conveyorLevel + 1), fire = function()
				return fireRemote("BuyConveyor", "cash")
			end})
		end
		table.sort(candidates, function(left, right)
			return left.price < right.price
		end)
		return candidates
	end

	local function upgradeAllowed(name)
		if type(State.upgradeSelection) ~= "table" or next(State.upgradeSelection) == nil then
			return true
		end
		return State.upgradeSelection[name] == true
	end

	local function upgradeStep()
		local cash = readNumber("Cash", 0)
		for _, candidate in ipairs(buildUpgradeCandidates()) do
			if upgradeAllowed(candidate.name) and candidate.price <= cash then
				candidate.fire()
				return
			end
		end
	end

	local function dailyStep()
		if LocalPlayer:GetAttribute("DailyEnabled") ~= true then
			return
		end
		local nextAt = readNumber("DailyNextAt", 0)
		if nextAt <= 0 or nextAt - Workspace:GetServerTimeNow() <= 0 then
			fireRemote("ClaimDaily")
		end
	end

	local function startNextStep()
		local plot = getPlot()
		if plot and plot:GetAttribute("AwaitingNext") == true and plot:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
			fireRemote("StartNextBuilding")
		end
	end

	local function contractsStep()
		local raw = LocalPlayer:GetAttribute("Contracts")
		if type(raw) ~= "string" or raw == "" then
			return
		end
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not ok or type(decoded) ~= "table" or type(decoded.list) ~= "table" or type(decoded.id) ~= "number" then
			return
		end
		for slot, entry in ipairs(decoded.list) do
			if type(entry) == "table" and entry.c ~= true and type(entry.p) == "number" and type(entry.n) == "number" and entry.p >= entry.n then
				fireRemote("Contracts", "claim", slot, decoded.id)
				return
			end
		end
	end

	local function trainStep()
		local station = LocalPlayer:GetAttribute("TrainingStation")
		if station == nil or station == "" or station == false or LocalPlayer:GetAttribute("TrainingPaused") == true then
			return
		end
		fireRemote("TrainTap")
	end

	local function bestTeamStep()
		fireRemote("AutoBestTeam")
	end

	local function grabStep()
		local _, _, rootPart = getCharacter()
		if rootPart and getPickupZone() then
			submitJob({owner = "Grab", key = "cycle", priority = Priority.Grab, preempts = false, timeout = 60, run = grabJobRun})
		end
	end

	local function chestStep()
		local now = os.clock()
		for id, chest in pairs(PendingChests) do
			if now - chest.seenAt > GameData.RewardChest.autoCollectSeconds then
				PendingChests[id] = nil
			else
				submitJob({owner = "Chests", key = id, priority = Priority.Chests, preempts = false, timeout = 20, run = chestJobRun(chest)})
			end
		end
	end

	local function podiumStep()
		local action = podiumDecision()
		if action then
			submitJob({owner = "Podium", key = "hire", priority = Priority.Podium, preempts = false, timeout = 60, run = podiumJobRun})
		end
	end

	local Modules = {
		Daily = {step = dailyStep, interval = function()
			return clampInterval("ClaimDaily", math.max(State.loopDelay, 5))
		end},
		StartNext = {step = startNextStep, interval = function()
			return clampInterval("StartNextBuilding", State.loopDelay)
		end},
		Contracts = {step = contractsStep, interval = function()
			return clampInterval("Contracts", State.loopDelay)
		end},
		Train = {step = trainStep, interval = function()
			return clampInterval("TrainTap", State.trainDelay)
		end},
		Upgrades = {step = upgradeStep, interval = function()
			return clampInterval("BuyRollUpgrade", math.max(State.loopDelay, 1))
		end},
		BestTeam = {step = bestTeamStep, interval = function()
			return clampInterval("AutoBestTeam", math.max(State.loopDelay, 5))
		end},
		Grab = {step = grabStep, interval = function()
			return 0.5
		end, onStop = function()
			removeJobs("Grab")
		end},
		Chests = {step = chestStep, interval = function()
			return 0.5
		end, onStart = connectChests, onStop = function()
			removeJobs("Chests")
			PendingChests = {}
		end},
		Podium = {step = podiumStep, interval = function()
			return math.max(State.loopDelay, 1)
		end, onStop = function()
			removeJobs("Podium")
		end}
	}

	local function refreshModule(moduleName)
		local module = Modules[moduleName]
		local active = State.master or State.toggles[moduleName] == true
		if active and module.onStart then
			module.onStart()
		end
		setLoop("Module_" .. moduleName, active, module.interval, module.step)
		if not active and module.onStop then
			module.onStop()
		end
	end

	local ModuleOrder = {"Daily", "StartNext", "Contracts", "Train", "Upgrades", "BestTeam", "Grab", "Chests", "Podium"}

	local function refreshAllModules()
		for _, moduleName in ipairs(ModuleOrder) do
			refreshModule(moduleName)
		end
	end

	local leaderstatsFolder = nil
	local statConnections = {}
	local statsDirty = true
	local leaderParagraph = nil
	local attributeParagraph = nil
	local nextGoalParagraph = nil
	local runningParagraph = nil

	local function markDirty()
		statsDirty = true
	end

	local function bindLeaderstats(folder)
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		statConnections = {}
		leaderstatsFolder = folder
		markDirty()
		if not folder then
			return
		end
		local function bindStat(stat)
			if stat:IsA("ValueBase") then
				table.insert(statConnections, stat.Changed:Connect(markDirty))
			end
		end
		for _, stat in ipairs(folder:GetChildren()) do
			bindStat(stat)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(function(child)
			bindStat(child)
			markDirty()
		end))
		table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
	end

	local function valueText(value)
		local kind = type(value)
		if kind == "number" then
			return formatNumber(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return typeof(value)
	end

	local function rebuildStatistics()
		if not statsDirty then
			return
		end
		statsDirty = false
		local leaderLines = {}
		if leaderstatsFolder and leaderstatsFolder.Parent then
			for _, stat in ipairs(leaderstatsFolder:GetChildren()) do
				local value = stat:IsA("ValueBase") and stat.Value or nil
				table.insert(leaderLines, {name = stat.Name, text = stat.Name .. ": " .. valueText(value)})
			end
		end
		table.sort(leaderLines, function(left, right)
			return left.name < right.name
		end)
		local attributeLines = {}
		for attributeName, attributeValue in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributeLines, {name = attributeName, text = attributeName .. ": " .. valueText(attributeValue)})
		end
		table.sort(attributeLines, function(left, right)
			return left.name < right.name
		end)
		local function join(lines)
			if #lines == 0 then
				return "No data"
			end
			local texts = {}
			for _, line in ipairs(lines) do
				table.insert(texts, line.text)
			end
			return table.concat(texts, "\n")
		end
		if leaderParagraph then
			leaderParagraph:SetContent(join(leaderLines))
		end
		if attributeParagraph then
			attributeParagraph:SetContent(join(attributeLines))
		end
	end

	local function rebuildProgress()
		local cash = readNumber("Cash", 0)
		local candidates = buildUpgradeCandidates()
		local goalText = "All upgrades complete"
		if #candidates > 0 then
			local goal = candidates[1]
			goalText = goal.label .. "\nCost: " .. formatNumber(goal.price) .. "\nCurrent Cash: " .. formatNumber(cash) .. "\nRemaining: " .. formatNumber(math.max(goal.price - cash, 0))
		end
		local completed = math.floor(readNumber("BuildingsCompleted", 0))
		local nextBuilding = GameData.Buildings[completed + 1]
		if nextBuilding then
			goalText = goalText .. "\nNext Building: " .. tostring(nextBuilding.name) .. " (" .. formatNumber(nextBuilding.materials) .. " bricks, reward " .. formatNumber(nextBuilding.reward) .. ")"
		end
		if nextGoalParagraph then
			nextGoalParagraph:SetContent(goalText)
		end
		local running = {}
		for _, moduleName in ipairs(ModuleOrder) do
			if State.master or State.toggles[moduleName] == true then
				table.insert(running, moduleName)
			end
		end
		if runningParagraph then
			runningParagraph:SetContent(#running > 0 and table.concat(running, ", ") or "No data")
		end
	end

	local function startInfrastructure()
		setLoop("StatisticsRefresh", true, function()
			return 0.7
		end, rebuildStatistics)
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerStep)
		setLoop("CharacterController", true, function()
			return 0.2
		end, applyCharacter)
		setLoop("ProgressPanel", true, function()
			return 1
		end, rebuildProgress)
	end

	local function bindLeaderstatsWhenReady()
		local folder = LocalPlayer:FindFirstChild("leaderstats")
		if folder then
			bindLeaderstats(folder)
		end
	end
	bindLeaderstatsWhenReady()
	table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))
	table.insert(connections, LocalPlayer.ChildRemoved:Connect(function(child)
		if child == leaderstatsFolder then
			bindLeaderstats(nil)
		end
	end))
	table.insert(connections, LocalPlayer.AttributeChanged:Connect(markDirty))

	table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
		podiumDeskCache = nil
		Scheduler.busy = false
		Scheduler.origin = nil
		CharacterController.original = nil
	end))

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or not State.clickDestination then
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
		local ray = nil
		if inputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local mouse = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		local limit = GameData.Inferred.MapBoundLimit
		if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 5 or math.abs(result.Position.X) > limit or math.abs(result.Position.Z) > limit then
			local now = os.clock()
			if not notified.lastInvalidClick or now - notified.lastInvalidClick > 4 then
				notified.lastInvalidClick = now
				Gui:Notify({Title = "Click Destination", Content = "No valid destination", Duration = 2})
			end
			return
		end
		local target = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		showMarker(target)
		submitJob({owner = "ManualClick", key = "click", priority = Priority.ManualClick, preempts = true, stay = true, timeout = State.moveTimeout + 5, run = function(isCancelled)
			moveTo(target, {isCancelled = isCancelled})
			hideMarker()
		end})
	end))

	local StatisticsTab = Window:CreateTab("Statistics", 4483362458)
	local _, _, _, leaderController = StatisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	leaderParagraph = leaderController
	local _, _, _, attributeController = StatisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
	attributeParagraph = attributeController

	local FarmTab = Window:CreateTab("Auto Farm", 4483362458)

	local function addModuleToggle(tab, moduleName, displayName, description, flagName)
		local toggle = tab:CreateToggle({
			Name = displayName,
			Description = description,
			Flag = FlagPrefix .. flagName,
			CurrentValue = false,
			Callback = function(state)
				State.toggles[moduleName] = state
				refreshModule(moduleName)
			end
		})
		table.insert(automationToggles, toggle)
		return toggle
	end

	FarmTab:CreateSection({Name = "Bricks", Description = "Carry bricks from the pickup zone to your deposit zone"})
	addModuleToggle(FarmTab, "Grab", "Auto Grab and Deliver", "Moves to the pickup zone, grabs bricks until full, then delivers by touching your deposit zone (no teleport). Falls back to moving there if touch is unavailable", "AutoGrab")
	FarmTab:CreateSlider({Name = "Grab Tap Delay", Description = "Seconds between grab taps", Range = {0.12, 1}, Increment = 0.01, CurrentValue = 0.15, Suffix = "s", Flag = FlagPrefix .. "GrabDelay", Callback = function(value)
		State.grabDelay = value
	end})
	addModuleToggle(FarmTab, "Chests", "Auto Collect Chests", "Collects reward chest coins and hats announced by the server", "AutoChests")
	FarmTab:CreateSection({Name = "Training", Description = "Training tap automation"})
	addModuleToggle(FarmTab, "Train", "Auto Train Tap", "Taps while you are standing at a training station", "AutoTrain")
	FarmTab:CreateSlider({Name = "Train Tap Delay", Description = "Seconds between training taps", Range = {0.2, 2}, Increment = 0.05, CurrentValue = 0.25, Suffix = "s", Flag = FlagPrefix .. "TrainDelay", Callback = function(value)
		State.trainDelay = value
	end})
	FarmTab:CreateButton({Name = "Leave Training", Description = "Leaves the current training station", Interact = "Leave", Callback = function()
		fireRemote("TrainLeave")
	end})
	FarmTab:CreateSection({Name = "Rewards", Description = "Daily reward, building start and contracts"})
	addModuleToggle(FarmTab, "Daily", "Auto Claim Daily", "Claims the daily reward when it is ready", "AutoDaily")
	addModuleToggle(FarmTab, "StartNext", "Auto Start Next Building", "Starts the next building when the plot is waiting", "AutoStartNext")
	addModuleToggle(FarmTab, "Contracts", "Auto Claim Contracts", "Claims completed construction contracts", "AutoContracts")
	FarmTab:CreateSlider({Name = "Loop Delay", Description = "Base delay for reward, contract and upgrade loops", Range = {0.5, 10}, Increment = 0.5, CurrentValue = 1, Suffix = "s", Flag = FlagPrefix .. "LoopDelay", Callback = function(value)
		State.loopDelay = value
	end})

	local ShopTab = Window:CreateTab("Shop and Hire", 4483362458)
	ShopTab:CreateSection({Name = "Upgrades", Description = "Cash upgrades bought cheapest first"})
	local upgradeNames = {"Gym", "HQ", "Overtime", "Luck", "Slots", "Recruiter", "Conveyor"}
	local upgradeDropdown = ShopTab:CreateDropdown({
		Name = "Upgrade Selection",
		Description = "Which upgrades Auto Upgrade may buy. Empty means all",
		Options = upgradeNames,
		CurrentOption = upgradeNames[1],
		MultipleOptions = true,
		Flag = FlagPrefix .. "UpgradeSelection",
		Callback = function(selection)
			State.upgradeSelection = selection
		end
	})
	State.upgradeSelection = upgradeDropdown.State() or {}
	addModuleToggle(ShopTab, "Upgrades", "Auto Upgrade", "Buys one affordable selected upgrade per tick using cash", "AutoUpgrade")
	ShopTab:CreateSection({Name = "Podium Hiring", Description = "Spin and hire builders at the podium"})
	local rarityDropdown = ShopTab:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Only offers at or above this rarity are bought",
		Options = GameData.RarityOrder,
		CurrentOption = GameData.RarityOrder[1],
		MultipleOptions = false,
		Flag = FlagPrefix .. "MinRarity",
		Callback = function(option)
			State.minRarity = option
		end
	})
	State.minRarity = rarityDropdown.State() or GameData.RarityOrder[1]
	addModuleToggle(ShopTab, "Podium", "Auto Hire at Podium", "Moves to the podium, buys offers that meet the rarity filter and spins when needed", "AutoPodium")
	addModuleToggle(ShopTab, "BestTeam", "Auto Best Team", "Arranges your builder team into the best lineup", "AutoBestTeam")
	ShopTab:CreateSection({Name = "Auto Roll", Description = "Server side auto roll that needs the Auto Roll pass"})
	local stopDropdown = ShopTab:CreateDropdown({
		Name = "Auto Roll Stop At",
		Description = "Rarity at which the server auto roll stops",
		Options = GameData.AutoRoll.stopRarities,
		CurrentOption = GameData.AutoRoll.defaultStopAt,
		MultipleOptions = false,
		Flag = FlagPrefix .. "AutoRollStop",
		Callback = function(option)
			if LocalPlayer:GetAttribute("AutoRollPass") == true then
				fireRemote("AutoRoll", "stopAt", option)
			end
		end
	})
	local autoRollToggle = ShopTab:CreateToggle({
		Name = "Server Auto Roll",
		Description = "Turns the game's own auto roll on or off. Requires the Auto Roll pass",
		Flag = FlagPrefix .. "ServerAutoRoll",
		CurrentValue = false,
		Callback = function(state)
			if LocalPlayer:GetAttribute("AutoRollPass") ~= true then
				if state then
					notifyOnce("autorollpass", "Auto Roll", "The Auto Roll pass is required")
				end
				return
			end
			if state then
				fireRemote("AutoRoll", "stopAt", stopDropdown.State() or GameData.AutoRoll.defaultStopAt)
				task.wait(GameData.AutoRoll.minInterval)
			end
			fireRemote("AutoRoll", "toggle", state)
		end
	})
	table.insert(automationToggles, autoRollToggle)

	local ProgressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
	ProgressTab:CreateSection({Name = "Master", Description = "Runs every verified automation in dependency order"})
	local masterToggle = ProgressTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Enables every farm, reward, hiring and upgrade module together",
		Flag = FlagPrefix .. "AutoProgress",
		CurrentValue = false,
		Callback = function(state)
			State.master = state
			refreshAllModules()
		end
	})
	table.insert(automationToggles, masterToggle)
	ProgressTab:CreateSection({Name = "Status", Description = "Next goal and running modules"})
	local _, _, _, goalController = ProgressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	nextGoalParagraph = goalController
	local _, _, _, runningController = ProgressTab:CreateParagraph({Title = "Running Automations", Content = "No data"})
	runningParagraph = runningController

	local TeleportTab = Window:CreateTab("Teleport", 4483362458)
	TeleportTab:CreateSection({Name = "Movement", Description = "Shared by every automation that moves the character"})
	local movementOptions = {"Teleport", "Tween", "Click To Move"}
	local movementDropdown = TeleportTab:CreateDropdown({
		Name = "Movement Method",
		Description = "How the character travels",
		Options = movementOptions,
		CurrentOption = "Teleport",
		MultipleOptions = false,
		Flag = FlagPrefix .. "MovementMethod",
		Callback = function(option)
			State.movementMethod = option
		end
	})
	-- Terapkan nilai tersimpan (dropdown tidak memanggil callback saat dibuat)
	do
		local saved = movementDropdown.State()
		if type(saved) == "string" and table.find(movementOptions, saved) then
			State.movementMethod = saved
		end
	end
	TeleportTab:CreateSlider({Name = "Tween Speed", Description = "Studs per second for the Tween method", Range = {8, 80}, Increment = 1, CurrentValue = 20, Suffix = " sps", Flag = FlagPrefix .. "TweenSpeed", Callback = function(value)
		State.tweenSpeed = value
	end})
	TeleportTab:CreateSlider({Name = "Arrival Distance", Description = "Studs from the target that count as arrived", Range = {2, 20}, Increment = 1, CurrentValue = 4, Suffix = " st", Flag = FlagPrefix .. "ArrivalDistance", Callback = function(value)
		State.arrivalDistance = value
	end})
	TeleportTab:CreateSlider({Name = "Move Timeout", Description = "Seconds before a movement attempt gives up", Range = {3, 30}, Increment = 1, CurrentValue = 10, Suffix = "s", Flag = FlagPrefix .. "MoveTimeout", Callback = function(value)
		State.moveTimeout = value
	end})
	TeleportTab:CreateToggle({Name = "Use Pathfinding", Description = "Click To Move follows pathfinding waypoints", Flag = FlagPrefix .. "UsePathfinding", CurrentValue = false, Callback = function(state)
		State.usePathfinding = state
	end})
	TeleportTab:CreateSection({Name = "Click Destination", Description = "Click or tap the world to move there"})
	TeleportTab:CreateToggle({Name = "Click Destination", Description = "The next screen click or tap sets a destination. Game clicks are untouched while off", CurrentValue = false, Callback = function(state)
		State.clickDestination = state
		if not state then
			removeJobs("ManualClick")
			hideMarker()
		end
	end})
	TeleportTab:CreateToggle({Name = "Show Destination Marker", Description = "Shows a marker at the click destination", Flag = FlagPrefix .. "ShowMarker", CurrentValue = true, Callback = function(state)
		State.showMarker = state
		if not state then
			hideMarker()
		end
	end})
	TeleportTab:CreateSection({Name = "Locations", Description = "Verified places in the game"})
	local locationDropdown = TeleportTab:CreateDropdown({
		Name = "Target Location",
		Description = "Location used by Move To Selected",
		Options = LocationNames,
		CurrentOption = "Deposit Zone",
		MultipleOptions = false,
		Flag = FlagPrefix .. "TargetLocation",
		Callback = function(option)
			State.selectedLocation = option
		end
	})
	do
		local saved = locationDropdown.State()
		if type(saved) == "string" and table.find(LocationNames, saved) then
			State.selectedLocation = saved
		end
	end
	TeleportTab:CreateButton({Name = "Move To Selected", Description = "Moves to the selected location with the selected method", Interact = "Move", Callback = function()
		local resolver = LocationResolvers[State.selectedLocation]
		local target = resolver and resolver()
		local position = target and partPosition(target)
		if not position then
			Gui:Notify({Title = "Teleport", Content = "Location not found", Duration = 2})
			return
		end
		showMarker(position)
		submitJob({owner = "MoveToSelected", key = State.selectedLocation, priority = Priority.MoveToSelected, preempts = true, stay = true, timeout = State.moveTimeout + 5, run = function(isCancelled)
			moveTo(position, {isCancelled = isCancelled})
			hideMarker()
		end})
	end})
	TeleportTab:CreateButton({Name = "Cancel Movement", Description = "Cancels the manual click and manual move jobs only", Interact = "Cancel", Callback = function()
		removeJobs("ManualClick")
		removeJobs("MoveToSelected")
		hideMarker()
	end})

	local UtilsTab = Window:CreateTab("Utils", 4483362458)
	UtilsTab:CreateSection({Name = "Safety", Description = "Idle protection and global stop"})
	UtilsTab:CreateToggle({Name = "Anti AFK", Description = "Prevents the idle kick", Flag = FlagPrefix .. "AntiAfk", CurrentValue = false, Callback = function(state)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if not state then
			return
		end
		local ok, virtualUser = pcall(function()
			return game:GetService("VirtualUser")
		end)
		if not ok or not virtualUser then
			notifyOnce("novirtualuser", "Anti AFK", "VirtualUser is not available")
			return
		end
		idleConn = LocalPlayer.Idled:Connect(function()
			pcall(function()
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end)
		table.insert(connections, idleConn)
	end})
	UtilsTab:CreateButton({Name = "Stop All Automation", Description = "Turns off every automation toggle and clears queued movement jobs", Interact = "Stop", Callback = function()
		for _, toggle in ipairs(automationToggles) do
			toggle.Set(false)
		end
		State.master = false
		for _, moduleName in ipairs(ModuleOrder) do
			State.toggles[moduleName] = false
		end
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		clearScheduler()
		PendingChests = {}
		restoreCharacter()
		startInfrastructure()
		Gui:Notify({Title = "Automation", Content = "All automation stopped", Duration = 2})
	end})
	UtilsTab:CreateSection({Name = "Character", Description = "Shared character properties"})
	UtilsTab:CreateToggle({Name = "Walk Speed", Description = "Overrides walk speed. The game may reset it", Flag = FlagPrefix .. "WalkSpeedOn", CurrentValue = false, Callback = function(state)
		State.walkSpeedOn = state
		if state then
			registerWalkSpeed("WalkSpeed", State.walkSpeed)
		else
			CharacterController.registrations.WalkSpeed = nil
		end
	end})
	UtilsTab:CreateSlider({Name = "Walk Speed Value", Description = "Desired walk speed", Range = {16, 60}, Increment = 1, CurrentValue = GameData.Scalars.MaxWalkSpeed, Flag = FlagPrefix .. "WalkSpeedValue", Callback = function(value)
		State.walkSpeed = value
		if State.walkSpeedOn then
			registerWalkSpeed("WalkSpeed", value)
		end
	end})

	local ExperimentalTab = Window:CreateTab("Experimental", 4483362458)
	ExperimentalTab:CreateSection({Name = "Unverified", Description = "Warning: these need more data and only notify"})
	local function unverifiedButton(name, description)
		ExperimentalTab:CreateButton({Name = name, Description = description, Interact = "Run", Callback = function()
			Gui:Notify({Title = name, Content = "Unverified: needs more data", Duration = 3})
		end})
	end
	unverifiedButton("Wake Sleeping Builders", "Warning: sleeping slot format is not verified")
	unverifiedButton("Answer Real Estate Agent", "Warning: agent visit location is not verified")
	unverifiedButton("Showcase Mini", "Warning: mini ids are not verified")
	unverifiedButton("Edit City", "Warning: city layout arguments are not verified")

	startInfrastructure()

	local missingText = "none"
	if #missingRemotes > 0 then
		local shown = {}
		for index = 1, math.min(3, #missingRemotes) do
			table.insert(shown, missingRemotes[index])
		end
		missingText = table.concat(shown, ", ")
	end
	Gui:Notify({Title = "Remote Check", Content = foundCount .. " of " .. remoteCount .. " remotes found. Missing: " .. missingText, Duration = 5})

	local function unload()
		unloaded = true
		for name in pairs(generation) do
			generation[name] = generation[name] + 1
		end
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		connections = {}
		chestConnection = nil
		for _, connection in ipairs(statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		statConnections = {}
		if idleConn then
			pcall(function()
				idleConn:Disconnect()
			end)
			idleConn = nil
		end
		clearScheduler()
		releaseMovement()
		restoreCharacter()
		if MovementState.marker then
			MovementState.marker:Destroy()
			MovementState.marker = nil
		end
	end

	return {
		Tabs = {StatisticsTab, FarmTab, ShopTab, ProgressTab, TeleportTab, UtilsTab, ExperimentalTab},
		Unload = unload
	}
end

return Framework