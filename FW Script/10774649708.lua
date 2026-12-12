local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local CollectionService = game:GetService("CollectionService")
	local HttpService = game:GetService("HttpService")
	local player = Players.LocalPlayer

	local connections = {}
	local statConnections = {}
	local generation = {}
	local automationToggles = {}
	local lastNotify = {}
	local lastFire = {}
	local busyActions = {}
	local jobQueue = {}
	local tabs = {}
	local marker = nil
	local unloaded = false

	local GameData = {
		Axes={List={{Bonus=1.2,Key="Lumberjack",Name="Lumberjack Axe",Price=15},{Bonus=1.3,Key="Bronze",Name="Bronze Axe",Price=25},{Bonus=1.4,Key="Jungle",Name="Jungle Axe",Price=40},{Bonus=1.5,Key="Frost",Name="Frost Axe",Price=80},{Bonus=1.6,Key="Magma",Name="Magma Axe",Price=160},{Bonus=1.75,Key="Crystal",Name="Crystal Axe",Price=300},{Bonus=1.9,Key="Shadow",Name="Shadow Axe",Price=600},{Bonus=2.1,Key="Storm",Name="Storm Axe",Price=1200},{Bonus=2.4,Key="Celestial",Name="Celestial Axe",Price=2600},{Bonus=2.75,Key="Spirit",Name="Spirit Axe",Price=5060}},Special={Christmas={Bonus=2.1,Event="Christmas",Key="Christmas",Name="Candy Cane Axe"}},Symbol="₱"},
		Carry={DropSpread=5,GroundFruitSeconds=45,PickupHoldSeconds=0.5},
		DivineFeed={CometAppear=0.6,CometScale=2.8,CueWait=12,End=8.5,Feather="rbxassetid://92963191127381",FromHeight=420,FromSide=40,HoverAbove=13,Impact={Id="rbxassetid://4612374036",Volume=0.25},ImpactAt=4.5,PillarWidth=26,Show={Hush=0.6,Open=1,Sounds={Boom={Id="rbxassetid://1837830182",Seconds=3,Volume=0.25},Note={Id="rbxassetid://4612374393",Volume=0.2},Swell={From=0.4,Id="rbxassetid://9120704341",Seconds=2.6,Volume=0.25}}},Silence=0.3,Sink=0.6,Sky={Bk="rbxassetid://116467127007423",Dn="rbxassetid://90654252875077",Ft="rbxassetid://113347740655766",Lf="rbxassetid://96337010725563",Rt="rbxassetid://99981905491517",Up="rbxassetid://75822507080327"},SkyIn=1.2,SkyOut=2,SkyOutAt=6.2,Sound={Id="rbxassetid://1841173394",Volume=0.25}},
		EggKeys={"Orchard","Seaside","Petal","Vineyard","Thornwood","Sakura","LostIdol","Canyon","Lagoon","Harvest","Dragonfire","Sanctum","Cloudspire","Starfall","Imperial","Crystal","Spirit","Thunder","Coral","Ember","Glacier","Nova"},
		Fruits={{Level=1,Name="Apple",Price=25,Weight=16,XP=7800},{Level=2,Name="Banana",Price=150,Weight=15,XP=180000},{Level=3,Name="Strawberry",Price=1000,Weight=14,XP=950000},{Level=4,Name="Grapes",Price=6500,Weight=13,XP=2400000},{Level=5,Name="Blackberry",Price=108000,Weight=12,XP=6700000},{Level=6,Name="Pear",Price=3750000,Weight=11,XP=18000000},{Level=7,Name="Mango",Price=208000000,Weight=10,XP=42000000},{Level=8,Name="Pepper",Price=2100000000,Weight=9,XP=170000000},{Level=9,Name="Pineapple",Price=25000000000,Weight=8,XP=2100000000},{Level=10,Name="Watermelon",Price=1310000000000,Weight=7,XP=4900000000},{Level=11,Name="Dragonfruit",Price=90000000000000,Weight=6,XP=10000000000},{Level=12,Name="Golden Apple",Price=800000000000000,Weight=5,XP=20000000000},{Level=13,Name="Golden Pepper",Price=9800000000000000.0,Weight=4,XP=2100000000000},{Level=14,Name="Starfruit",Price=1.2e17,Weight=3,XP=20000000000000},{Level=15,Name="Durian",Price=1.5e18,Weight=2,XP=4000000000000000.0},{Level=16,Name="Crystal Pomegranate",Price=2e19,Weight=1,XP=1e17},{Level=17,Name="Spirit Plum",Price=4e20,Weight=1,XP=2e18},{Level=18,Name="Storm Cherry",Price=8e20,Weight=1,XP=8e19},{Level=19,Name="Coral Kiwi",Price=3.2e22,Weight=1,XP=3.2e21},{Level=20,Name="Ember Fig",Price=1.28e24,Weight=1,XP=1.28e23},{Level=21,Name="Frost Peach",Price=5.1e25,Weight=1,XP=5.1e24},{Level=22,Name="Star Coconut",Price=2e27,Weight=1,XP=2.05e26}},
		Garden={CallGap=0.25,Enabled=true,Luck={{Price=1000,Times=1.5},{Price=3000,Times=2},{Price=6000,Times=2.5}},ModelPath="ServerStorage/Assets/Machines/MutationGarden",PivotBack=6,PlaceholderPath="ServerStorage/GardenModels/MutationGarden",RollSeconds=300,Speed={{Price=800,Seconds=240},{Price=2500,Seconds=180},{Price=6500,Seconds=120}},UnlockPrice=50},
		Giant={AnnounceFrom=800,Chance=0.03,FruitVisualShare=1,MaxPercent=1000,MinPercent=100,PriceExponent=1.5,RarerPer100=2.1,Step=10},
		HatchBlendMax=0,
		HatchRevealSeconds=6.5,
		HatchSeconds=5,
		HatchTable={Canyon={1.49992500374981,6.99965001749912,21.9989000549973,44.9977501124944,20.9989500524974,2.99985000749963,0.449977501124944,0.0499975001249938,0.00499975001249938,0},Celestial={0.02,0.1,0.5,2,6,15,30,31.38,15},Cloudspire={0.07,0.516,2.228,7.24,18.84,33.216,28.8,8.66,0.43,0},Common={80,17,2.5,0.4,0.08,0.015,0.004,0.001,0.0001},Coral={0,0,0,0,0.5,2.5,13,33.5,49.5,1},Crystal={0.01,0.05,0.3,1.2,4,11,28,33.44,22,0},Dragonfire={0.3359700029997,1.7718500149985,6.5994600539946,18.758500149985,36.237300269973,24.6310400959904,11.0798920107989,0.55998800119988,0.025999400059994,0},Ember={0,0,0,0,0,1.5,8,29.5,59,2},Epic={5,18,44,28,4.2,0.7,0.09,0.01,0.001},Glacier={0,0,0,0,0,0.5,4.5,25,66,4},Harvest={0.4999500049995,2.4997500249975,8.999100089991,24.997500249975,44.995500449955,15.998400159984,1.7998200179982,0.1999800019998,0.00999900009999,0},Imperial={0.02,0.1,0.5,2,6,15,30,31.38,15,0},Lagoon={1.09993500424969,5.19969002049847,16.7989800689948,36.9976501674866,30.5975702114804,8.19927006849337,0.989914507874246,0.109990500874916,0.00699945004749563,0},Legendary={1.5,7,22,45,21,3,0.45,0.05,0.005},LostIdol={3.59994000179992,13.5997520080796,35.1992960246389,34.7989320466777,10.9195548212509,1.61993580304185,0.233990460455377,0.0259989400505975,0.00259989400505975,0},Mythic={0.5,2.5,9,25,45,16,1.8,0.2,0.01},Nova={0,0,0,0,0,0,3,21,61,15},Orchard={79.99992000008,16.999983000017,2.4999975000025,0.3999996000004,0.07999992000008,0.014999985000015,0.003999996000004,0.000999999000001,9.99999000001e-5,0},Petal={29.999622018245,45.9990600485173,20.2991538459979,3.03987096702049,0.549977701210533,0.0919962122057847,0.0167993304363172,0.00319988760605447,0.000319988760605447,0},Rare={15,40,38,5.8,1,0.17,0.03,0.005,0.0005},Sakura={4.99995000049999,17.9998200018,43.9995600043999,27.9997200028,4.19995800042,0.699993000069999,0.0899991000089999,0.00999990000099999,0.000999990000099999,0},Sanctum={0.09,0.68,3,9.4,23.1,37.58,25,1.1,0.05,0},Seaside={39.99992000016,49.9999000002,8.499983000034,1.1999976000048,0.249999500001,0.03999992000016,0.007999984000032,0.001999996000008,0.0001999996000008,0},Secret={0.09,0.68,3,9.4,23.1,37.58,25,1.1,0.05},Spirit={0,0,0.1,0.4,2,7.5,25,35,30,0},Starfall={0.04,0.27,1.07,4,12.45,26.67,34.5,20,1,0},Supreme={0.04,0.27,1.07,4,12.45,26.67,34.5,20,1},Thornwood={10.9994850274235,31.198608073316,40.3985700707262,14.6796966116464,2.2799502019829,0.381991590336533,0.053998650058047,0.0069997950094745,0.00069997950094745,0},Thunder={0,0,0,0.2,1,4,18,35,41.3,0.5},Uncommon={40,50,8.5,1.2,0.25,0.04,0.008,0.002,0.0002},Vineyard={14.9991750453725,39.9978001209933,37.9979101149437,5.79968101754404,0.999945003024834,0.169990650514222,0.029998350090745,0.00499972501512417,0.000499972501512417,0}},
		HatchTimeGiant=1.15,
		HatchTimes={Canyon=1800,Celestial=28800,Cloudspire=17636,Common=10,Coral=36000,Cosmic=43200,Crystal=32400,Dragonfire=10182,Ember=36000,Epic=300,Glacier=36000,Harvest=7200,Imperial=28800,Lagoon=3600,Legendary=1800,LostIdol=735,Mythic=7200,Nova=36000,Orchard=10,Petal=43,Rare=75,Sakura=300,Sanctum=14400,Seaside=25,Secret=14400,Spirit=36000,Starfall=21600,Supreme=21600,Thornwood=150,Thunder=36000,Uncommon=25,Vineyard=75},
		Income={Celestial=1000000000000,Common=10,Cosmic=25000000000000,Epic=120000,Legendary=2500000,Mythic=60000000,Rare=6000,Secret=1500000000,Supreme=40000000000,Uncommon=250},
		IncubatorMaxLevel=40,
		IncubatorPrices={0,540000,1500000000,71000000000000},
		IncubatorUpgradePrices={310000,110000000,530000000,83000000000000,95000000000000,110000000000000,2400000000000000.0,2800000000000000.0,2.1e16,2.4e16,2.8e16,3.2e16,3.7e16,4.3e16,4.9e16,5.6e16,6.4e16,7.4e16,8.5e16,4.4e17,1.3e18,2.1e18,3.4e18,5.4e18,3e21,4e21,5e21,5.9e21,7.9e21,2e26,3.5e26,6e26,1e27,1.7e27,3e27,5e27,8.5e27,1.4e28,2.4e28},
		IncubatorXP={1,1150,36500,75000,800000,1100000,1400000,6000000,8500000,30500000,39000000,50000000,60000000,65000000,70000000,75000000,80000000,85000000,90000000,95000000,105000000,115000000,125000000,135000000,145000000,155000000,165000000,180000000,195000000,210000000,1.7e16,8.7e16,4.4e17,2.3e18,1.2e19,6e19,3e20,1.6e21,8e21,4e22},
		IndexRewardSeconds=3600,
		Inventory={Delete=true,Display=true,Layout=true,Lock=true,TouchScale=true,Undo=true},
		InventoryMax={Eggs=100,Equipment=100,Fruits=200,Pets=100},
		Mutations={{Chance=0,IncomeMultiplier=1,Name="Normal",PriceMultiplier=1,XPMultiplier=1},{Chance=0.02,HatchTime=1.009,IncomeMultiplier=1.4,Look="Aura",Name="Shiny",PriceMultiplier=5.2,XPMultiplier=1.4},{Chance=0.0166666666666667,HatchTime=1.009,IncomeMultiplier=1.4,Look="Aura",Name="Wet",PriceMultiplier=5.2,XPMultiplier=1.4},{Chance=0.0133333333333333,HatchTime=1.012,IncomeMultiplier=1.8,Look="Aura",Name="Electric",PriceMultiplier=7.9,XPMultiplier=1.8},{Chance=0.01625,HatchTime=1.012,IncomeMultiplier=1.9,Limited=true,Look="Texture",Name="Chocolate",PriceMultiplier=8.6,TintBlend=0.92,XPMultiplier=1.9},{Chance=0.008,HatchTime=1.015,IncomeMultiplier=2,Look="Texture",Name="Gold",PriceMultiplier=9.4,XPMultiplier=2},{Chance=0.01,HatchTime=1.018,IncomeMultiplier=2.5,Look="Aura",Name="Toxic",PriceMultiplier=14,XPMultiplier=2.5},{Chance=0.00333333333333333,HatchTime=1.024,IncomeMultiplier=4,Look="Texture",Name="Diamond",PriceMultiplier=30,XPMultiplier=4},{Announce=true,Chance=0.00166666666666667,HatchTime=1.03,IncomeMultiplier=6,Look="Texture",Name="Rainbow",PriceMultiplier=58,XPMultiplier=6},{Chance=0.004,HatchTime=1.036,IncomeMultiplier=10,Look="Aura",Name="Volcanic",PriceMultiplier=134,XPMultiplier=10},{Announce=true,Chance=0.00136363636363636,HatchTime=1.045,IncomeMultiplier=10,Look="Texture",Name="Dark Matter",PriceMultiplier=134,XPMultiplier=10},{Chance=0.00333333333333333,HatchTime=1.039,IncomeMultiplier=12,Look="Aura",Name="Frozen",PriceMultiplier=175,XPMultiplier=12},{Announce=true,Chance=0.00104166666666667,HatchTime=1.06,IncomeMultiplier=20,Look="Texture",Name="Void",PriceMultiplier=420,XPMultiplier=20},{Announce=true,Chance=8.68055555555556e-5,HatchTime=1.069,IncomeMultiplier=40,Look="Aura",Name="Astral",PriceMultiplier=1319,XPMultiplier=40},{Announce=true,Chance=4.34027777777778e-5,HatchTime=1.075,IncomeMultiplier=50,Look="Texture",Name="Divine",PriceMultiplier=1907,XPMultiplier=50}},
		Offline={CashShare=0.5,MaxSeconds=28800,MinSeconds=300,XPShare=0.5},
		PenEggsMax=4,
		PenPetLimit=5,
		PenUpgradePets=2,
		PenUpgradePrices={1200000,1500000000,16000000000000,280000000000000,9800000000000000.0,3e21},
		PetPools={Celestial={"Azure Dragon","White Tiger","Vermilion Bird","Black Tortoise","Qilin","Yellow Dragon"},Common={"Chicken","Pigeon","Hamster","Bunny","Frog","Hedgehog"},Cosmic={"Void Megalodon","Nebula Serpent","Solar Scarab","Eclipse Dragon","Aurora Mantis","Galaxy Colossus"},Epic={"Bear","Gorilla","Tiger","Lion","Crocodile","Rhino"},Legendary={"Elephant","Mamoth","Spinosaurus","T-rex","Triceratops","Saber Tiger"},Mythic={"Kitsune","Unicorn","Pegasus","Griffin","Sphinx","Yeti"},Rare={"Llama","Zebra","Kangaroo","Wolf","Capybara","Panda"},Secret={"Minotaur","Manticore","Cerberus","Hydra","Kraken","Basilisk"},Supreme={"Thunderbird","Simurgh","Firephoenix","Classicdragon","Leviathan","Fenrir"},Uncommon={"Goat","Cow","Cat","Goldenretriver","Pig","Sheep"}},
		SellSeconds=300,
		SellShop={CheckSeconds=0.1,CloseDistance=13,ConfirmIncome=6,ConfirmTier="Mythic",PadEdge=0.7,PadRadius=6,Reach=6,ServerReach=30,SignHeight=7,StallBack=13},
		SpeciesChances={1,1,1,1,1,1},
		SpeciesIncome={1,1.15,1.35,1.6,1.9,2.25},
		StartCash=100,
		TakeEggAfterFeed=1,
		TakeEggHoldMutated=2,
		TakeEggHoldSeconds=1.5,
		TierXP={Canyon=62500000000,Cloudspire=110000000000000,Common=1000,Coral=7.7e24,Crystal=1e20,Dragonfire=2800000000000,Ember=4.3e26,Epic=2500000000,Glacier=2.5e28,Harvest=2800000000000,Imperial=1e19,Lagoon=62500000000,Legendary=125000000000,LostIdol=1250000000,Mythic=5600000000000,Orchard=1000,Petal=270000,Rare=18000000,Sakura=1250000000,Sanctum=110000000000000,Seaside=270000,Secret=220000000000000,Spirit=2.4e21,Starfall=1.2e18,Supreme=1.2e18,Thornwood=9000000,Thunder=1.35e23,Uncommon=540000,Vineyard=9000000},
		Tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret","Supreme","Celestial","Cosmic"},
		Training={HitCooldown=0.35,Levels={{Gain=1,Price=0},{Gain=30,Price=2200},{Gain=90,Price=25000},{Gain=240,Price=350000},{Gain=450,Price=5300000},{Gain=900,Price=440000000},{Gain=1800,Price=9900000000},{Gain=4500,Price=220000000000},{Gain=12000,Price=4900000000000},{Gain=24000,Price=110000000000000},{Gain=48000,Price=2500000000000000.0},{Gain=480000,Price=4.3e16},{Gain=4800000,Price=2e20},{Gain=48000000,Price=7e20},{Gain=480000000,Price=3e21},{Gain=5000000000,Price=1.5e24},{Gain=40000000000,Price=1.5e25},{Gain=200000000000,Price=5e25},{Gain=1000000000000,Price=1.5e26},{Gain=5000000000000,Price=3e26},{Gain=2500000000000000.0,Price=5e27},{Gain=4e18,Price=2e28},{Gain=5e21,Price=6e28},{Gain=7e24,Price=1.3e29},{Gain=1e28,Price=2.6e29}},Range=5,StartForce=1,TrailForce={Blue=2.5,Celestial=30,Galaxy=7,Green=2,Grey=1.5,Lava=14,Purple=3,Rainbow=10,Red=5,Void=20,Yellow=4}},
		Eggs={{Blend=0,Chances={79.99992000008,16.999983000017,2.4999975000025,0.3999996000004,0.07999992000008,0.014999985000015,0.003999996000004,0.000999999000001,9.99999000001e-5,0},From="Common",Hatch=10,Index=1,Key="Orchard",Name="Moss Egg",XP=1000,Zone=1},{Blend=0,Chances={39.99992000016,49.9999000002,8.499983000034,1.1999976000048,0.249999500001,0.03999992000016,0.007999984000032,0.001999996000008,0.0001999996000008,0},From="Uncommon",Hatch=25,Index=2,Key="Seaside",Name="Sand Egg",XP=270000,Zone=2},{Blend=0.4,Chances={29.999622018245,45.9990600485173,20.2991538459979,3.03987096702049,0.549977701210533,0.0919962122057847,0.0167993304363172,0.00319988760605447,0.000319988760605447,0},From="Uncommon",Hatch=43,Index=3,Key="Petal",Name="Stone Egg",XP=270000,Zone=3},{Blend=0,Chances={14.9991750453725,39.9978001209933,37.9979101149437,5.79968101754404,0.999945003024834,0.169990650514222,0.029998350090745,0.00499972501512417,0.000499972501512417,0},From="Rare",Hatch=75,Index=4,Key="Vineyard",Name="Wood Egg",XP=9000000,Zone=4},{Blend=0.4,Chances={10.9994850274235,31.198608073316,40.3985700707262,14.6796966116464,2.2799502019829,0.381991590336533,0.053998650058047,0.0069997950094745,0.00069997950094745,0},From="Rare",Hatch=150,Index=5,Key="Thornwood",Name="Water Egg",XP=9000000,Zone=5},{Blend=0,Chances={4.99995000049999,17.9998200018,43.9995600043999,27.9997200028,4.19995800042,0.699993000069999,0.0899991000089999,0.00999990000099999,0.000999990000099999,0},From="Epic",Hatch=300,Index=6,Key="Sakura",Name="Ice Egg",XP=1250000000,Zone=6},{Blend=0.4,Chances={3.59994000179992,13.5997520080796,35.1992960246389,34.7989320466777,10.9195548212509,1.61993580304185,0.233990460455377,0.0259989400505975,0.00259989400505975,0},From="Epic",Hatch=735,Index=7,Key="LostIdol",Name="Slime Egg",XP=1250000000,Zone=7},{Blend=0,Chances={1.49992500374981,6.99965001749912,21.9989000549973,44.9977501124944,20.9989500524974,2.99985000749963,0.449977501124944,0.0499975001249938,0.00499975001249938,0},From="Legendary",Hatch=1800,Index=8,Key="Canyon",Name="Cloud Egg",XP=62500000000,Zone=8},{Blend=0.4,Chances={1.09993500424969,5.19969002049847,16.7989800689948,36.9976501674866,30.5975702114804,8.19927006849337,0.989914507874246,0.109990500874916,0.00699945004749563,0},From="Legendary",Hatch=3600,Index=9,Key="Lagoon",Name="Amethyst Egg",XP=62500000000,Zone=9},{Blend=0,Chances={0.4999500049995,2.4997500249975,8.999100089991,24.997500249975,44.995500449955,15.998400159984,1.7998200179982,0.1999800019998,0.00999900009999,0},From="Mythic",Hatch=7200,Index=10,Key="Harvest",Name="Storm Egg",XP=2800000000000,Zone=10},{Blend=0.4,Chances={0.3359700029997,1.7718500149985,6.5994600539946,18.758500149985,36.237300269973,24.6310400959904,11.0798920107989,0.55998800119988,0.025999400059994,0},From="Mythic",Hatch=10182,Index=11,Key="Dragonfire",Name="Lava Egg",XP=2800000000000,Zone=11},{Blend=0,Chances={0.09,0.68,3,9.4,23.1,37.58,25,1.1,0.05,0},From="Secret",Hatch=14400,Index=12,Key="Sanctum",Name="Obsidian Egg",XP=110000000000000,Zone=12},{Blend=0.4,Chances={0.07,0.516,2.228,7.24,18.84,33.216,28.8,8.66,0.43,0},From="Secret",Hatch=17636,Index=13,Key="Cloudspire",Name="Aurora Egg",XP=110000000000000,Zone=13},{Blend=0,Chances={0.04,0.27,1.07,4,12.45,26.67,34.5,20,1,0},From="Supreme",Hatch=21600,Index=14,Key="Starfall",Name="Abyss Egg",XP=1.2e18,Zone=14},{Blend=0,Chances={0.02,0.1,0.5,2,6,15,30,31.38,15,0},From="Celestial",Hatch=28800,Index=15,Key="Imperial",Name="Astral Egg",XP=1e19,Zone=15},{Blend=0,Chances={0.01,0.05,0.3,1.2,4,11,28,33.44,22,0},From="Celestial",Hatch=32400,Index=16,Key="Crystal",Name="Crystal Egg",XP=1e20,Zone=16},{Blend=0,Chances={0,0,0.1,0.4,2,7.5,25,35,30,0},From="Celestial",Hatch=36000,Index=17,Key="Spirit",Name="Spirit Egg",XP=2.4e21,Zone=17},{Blend=0,Chances={0,0,0,0.2,1,4,18,35,41.3,0.5},From="Celestial",Hatch=36000,Index=18,Key="Thunder",Name="Thunder Egg",XP=1.35e23,Zone=18},{Blend=0,Chances={0,0,0,0,0.5,2.5,13,33.5,49.5,1},From="Celestial",Hatch=36000,Index=19,Key="Coral",Name="Coral Egg",XP=7.7e24,Zone=19},{Blend=0,Chances={0,0,0,0,0,1.5,8,29.5,59,2},From="Celestial",Hatch=36000,Index=20,Key="Ember",Name="Ember Egg",XP=4.3e26,Zone=20},{Blend=0,Chances={0,0,0,0,0,0.5,4.5,25,66,4},From="Celestial",Hatch=36000,Index=21,Key="Glacier",Name="Glacier Egg",XP=2.5e28,Zone=21},{Blend=0,Chances={0,0,0,0,0,0,3,21,61,15},From="Celestial",Hatch=36000,Index=22,Key="Nova",Name="Nova Egg",Zone=22}},
		Trees={CritChance=0.1,CritMultiplier=2,Curtain={ClosedSeconds=10,CycleSeconds=300,MoveSeconds=1.5,WarnAt={30,10}},Damage=1,FallbackModel="AppleTree",HitCooldown=0.35,PerZone=5,Reach=12,RecommendSeconds=30,Zones={{Fruit="Apple",Health=225,MaxHits=3,Model="AppleTree",Name="Apple Orchard"},{Fruit="Banana",Health=450,Model="BananaTree",Name="Banana Beach",Recommended=900},{Fruit="Strawberry",Health=940000,Model="StrawberryTree",Name="Strawberry Garden"},{Fruit="Grapes",Health=3700000,Model="GrapeTree",Name="Grape Vineyard"},{Fruit="Blackberry",Health=16000000,Model="BlackberryTree",Name="Bramble Woods"},{Fruit="Pear",Health=65500000,Model="PearTree",Name="Zen Garden"},{Fruit="Mango",Health=230000000,Model="MangoTree",Name="Mango Jungle"},{Fruit="Pepper",Health=1690000000,Model="PepperTree",Name="Pepper Canyon"},{Fruit="Pineapple",Health=65500000000,Model="PineappleTree",Name="Pineapple Island"},{Fruit="Watermelon",Health=230000000000,Model="WatermelonTree",Name="Watermelon Farm"},{Fruit="Dragonfruit",Health=655000000000,Model="DragonfruitTree",Name="Dragon Volcano"},{Fruit="Golden Apple",Health=1800000000000,Model="GoldenAppleTree",Name="Golden Temple"},{Fruit="Golden Pepper",Health=37000000000000,Model="GoldenPepperTree",Name="Sky Kingdom"},{Fruit="Starfruit",Health=10000000000000000,Model="StarfruitTree",Name="Starfall Orchard"},{Fruit="Durian",Health=1e17,Model="DurianTree",Name="Celestial Palace"},{Fruit="Crystal Pomegranate",Health=1.4e19,Model="CrystalPomegranateTree",Name="Crystal Roots"},{Fruit="Spirit Plum",Health=2.35e21,Model="SpiritPlumTree",Name="Spirit Forest"},{Fruit="Storm Cherry",Health=3.5e24,Model="StormCherryTree",Name="Thunder Peaks"},{Fruit="Coral Kiwi",Health=5.3e27,Model="CoralKiwiTree",Name="Abyssal Reef"},{Fruit="Ember Fig",Health=8e30,Model="EmberFigTree",Name="Ember Wastes"},{Fruit="Frost Peach",Health=1.2e34,Model="FrostPeachTree",Name="Frozen Throne"},{Fruit="Star Coconut",Health=1.8e37,Model="StarCoconutTree",Name="Cosmic Gate"}}},
		Quests={{Goal=3,Id="Log3",Kind="Log",Reward=15000,Text="Upgrade your training to Lv 3"},{Fruit="Banana",Goal=1,Id="Zone2",Kind="ZoneFruit",Reward=15000,Text="Feed a Banana to your egg (Zone 2)",Zone=2},{Goal=1,Id="FedMutated",Kind="FedMutated",Reward=15000,Text="Feed a mutated fruit to your egg"},{Goal=1,Id="HatchRare",Kind="HatchEgg",MinMutations=0,Reward=20000,Text="Hatch a Wood Egg",Tier="Vineyard"},{Fruit="Strawberry",Goal=1,Id="Zone3",Kind="ZoneFruit",Reward=15000,Text="Feed a Strawberry to your egg (Zone 3)",Zone=3},{Goal=2,Id="EggMutations2",Kind="EggMutations",Reward=30000,Text="Get an egg with 2 mutations"},{Fruit="Grapes",Goal=1,Id="Zone4",Kind="ZoneFruit",Reward=30000,Text="Feed Grapes to your egg (Zone 4)",Zone=4},{Goal=4,Id="Log4",Kind="Log",Reward=75000,Text="Upgrade your training to Lv 4"},{Goal=2,Id="IncubatorLv2",Kind="IncubatorLevel",Reward=100000,Text="Upgrade all your incubators to Lv 2"},{Goal=2,Id="Incubators2",Kind="Incubators",Reward=150000,Text="Unlock your 2nd incubator"},{Goal=1,Id="FedGiant100",Kind="FedGiant",MinGiant=100,Reward=150000,Text="Feed a Giant fruit to your egg"},{Goal=1,Id="Pen1",Kind="Pen",Reward=250000,Text="Upgrade your pen"},{Goal=1,Id="NewMutation",Kind="NewMutation",Reward=250000,Text="Give your egg a new mutation"},{Goal=1,Id="HatchEpic",Kind="PenEgg",Reward=300000,Text="Put an Ice Egg in your pen",Tier="Sakura"},{Goal=3,Id="EggMutations3",Kind="EggMutations",Reward=300000,Text="Get an egg with 3 mutations"},{Fruit="Blackberry",Goal=3,Id="Zone5",Kind="ZoneFruit",Reward=300000,Text="Feed 3 Blackberries to your egg (Zone 5)",Zone=5},{Goal=5,Id="Log5",Kind="Log",Reward=1000000,Text="Upgrade your training to Lv 5"},{Goal=1,Id="Sell",Kind="Sell",Reward=1000000,Text="Sell a pet at the market"},{Goal=1,Id="FedElectric",Kind="FedMutation",Mutations={"Electric"},Reward=1000000,Text="Feed an Electric fruit to your egg"},{Goal=1,Id="TrailGreen",Key="Green",Kind="Trail",Reward=7500000,Text="Buy the Green trail"},{Goal=3,Id="PetMutations3",Kind="PetMutations",Reward=10000000,Text="Get a pet with 3 mutations"},{Goal=1,Id="FedGold",Kind="FedMutation",Mutations={"Gold"},Reward=10000000,Text="Feed a Gold fruit to your egg"},{Goal=4,Id="EggMutations4",Kind="EggMutations",Reward=10000000,Text="Get an egg with 4 mutations"},{Fruit="Pear",Goal=3,Id="Zone6",Kind="ZoneFruit",Reward=10000000,Text="Feed 3 Pears to your egg (Zone 6)",Zone=6},{Goal=3,Id="IncubatorLv3",Kind="IncubatorLevel",Reward=20000000,Text="Upgrade all your incubators to Lv 3"},{Goal=1,Id="FedGiant300",Kind="FedGiant",MinGiant=300,Reward=20000000,Text="Feed a Giant +300% fruit to your egg"},{Goal=1,Id="TrailBlue",Key="Blue",Kind="Trail",Reward=50000000,Text="Buy the Blue trail"},{Goal=4,Id="PetMutations4",Kind="PetMutations",Reward=50000000,Text="Get a pet with 4 mutations"},{Goal=6,Id="Log6",Kind="Log",Reward=100000000,Text="Upgrade your training to Lv 6"},{Goal=4,Id="IncubatorLv4",Kind="IncubatorLevel",Reward=100000000,Text="Upgrade all your incubators to Lv 4"},{Goal=1,Id="FedVolcanicFrozen",Kind="FedMutation",Mutations={"Volcanic","Frozen"},Reward=100000000,Text="Feed a Volcanic or Frozen fruit to your egg"},{Fruit="Mango",Goal=3,Id="Zone7",Kind="ZoneFruit",Reward=100000000,Text="Feed 3 Mangoes to your egg (Zone 7)",Zone=7},{Goal=5,Id="EggMutations5",Kind="EggMutations",Reward=100000000,Text="Get an egg with 5 mutations"},{Goal=3,Id="Incubators3",Kind="Incubators",Reward=200000000,Text="Unlock your 3rd incubator"},{Goal=1,Id="FedDiamond",Kind="FedMutation",Mutations={"Diamond"},Reward=200000000,Text="Feed a Diamond fruit to your egg"},{Goal=2,Id="Pen2",Kind="Pen",Reward=400000000,Text="Upgrade your pen 2 times"},{Goal=1,Id="TrailPurple",Key="Purple",Kind="Trail",Reward=500000000,Text="Buy the Purple trail"},{Goal=7,Id="EggMutations7",Kind="EggMutations",Reward=600000000,Text="Get an egg with 7 mutations"},{Goal=7,Id="Log7",Kind="Log",Reward=800000000,Text="Upgrade your training to Lv 7"},{Goal=1,Id="HatchLegendary",Kind="HatchEgg",MinMutations=5,Reward=1000000000,Text="Hatch a Cloud Egg with 5 mutations",Tier="Canyon"},{Fruit="Pepper",Goal=3,Id="Zone8",Kind="ZoneFruit",Reward=1000000000,Text="Feed 3 Peppers to your egg (Zone 8)",Zone=8},{Goal=1,Id="TrailYellow",Key="Yellow",Kind="Trail",Reward=3000000000,Text="Buy the Yellow trail"},{Goal=8,Id="Log8",Kind="Log",Reward=20000000000,Text="Upgrade your training to Lv 8"},{Goal=1,Id="TrailRed",Key="Red",Kind="Trail",Reward=400000000000,Text="Buy the Red trail"},{Goal=9,Id="Log9",Kind="Log",Reward=2000000000000,Text="Upgrade your training to Lv 9"},{Goal=3,Id="Pen3",Kind="Pen",Reward=6000000000000,Text="Upgrade your pen 3 times"},{Goal=1,Id="TrailGalaxy",Key="Galaxy",Kind="Trail",Reward=10000000000000,Text="Buy the Galaxy trail"},{Goal=4,Id="Incubators4",Kind="Incubators",Reward=15000000000000,Text="Unlock your 4th incubator"},{Goal=5,Id="IncubatorLv5",Kind="IncubatorLevel",Reward=15000000000000,Text="Upgrade all your incubators to Lv 5"},{Fruit="Pineapple",Goal=3,Id="Zone9",Kind="ZoneFruit",Reward=15000000000000,Text="Feed 3 Pineapples to your egg (Zone 9)",Zone=9},{Goal=10,Id="Log10",Kind="Log",Reward=30000000000000,Text="Upgrade your training to Lv 10"},{Goal=7,Id="IncubatorLv7",Kind="IncubatorLevel",Reward=30000000000000,Text="Upgrade all your incubators to Lv 7"},{Goal=1,Id="HatchMythic",Kind="HatchEgg",MinMutations=7,Reward=30000000000000,Text="Hatch a Storm Egg with 7 mutations",Tier="Harvest"},{Goal=4,Id="Pen4",Kind="Pen",Reward=50000000000000,Text="Upgrade your pen 4 times"},{Goal=1,Id="TrailRainbow",Key="Rainbow",Kind="Trail",Reward=150000000000000,Text="Buy the Rainbow trail"},{Fruit="Watermelon",Goal=3,Id="Zone10",Kind="ZoneFruit",Reward=150000000000000,Text="Feed 3 Watermelons to your egg (Zone 10)",Zone=10},{Goal=8,Id="IncubatorLv8",Kind="IncubatorLevel",Reward=150000000000000,Text="Upgrade all your incubators to Lv 8"},{Goal=11,Id="Log11",Kind="Log",Reward=300000000000000,Text="Upgrade your training to Lv 11"},{Fruit="Dragonfruit",Goal=3,Id="Zone11",Kind="ZoneFruit",Reward=1000000000000000.0,Text="Feed 3 Dragonfruits to your egg (Zone 11)",Zone=11},{Goal=5,Id="Pen5",Kind="Pen",Reward=1500000000000000.0,Text="Upgrade your pen 5 times"},{Goal=12,Id="IncubatorLv12",Kind="IncubatorLevel",Reward=5000000000000000.0,Text="Upgrade all your incubators to Lv 12"},{Fruit="Golden Apple",Goal=3,Id="Zone12",Kind="ZoneFruit",Reward=5000000000000000.0,Text="Feed 3 Golden Apples to your egg (Zone 12)",Zone=12},{Goal=12,Id="Log12",Kind="Log",Reward=1e16,Text="Upgrade your training to Lv 12"},{Goal=1,Id="HatchSecret",Kind="HatchEgg",MinMutations=0,Reward=3e16,Text="Hatch an Obsidian Egg",Tier="Sanctum"},{Goal=1,Id="PetSecret",Kind="PetTier",Reward=6e16,Text="Get a Secret pet",Tier="Secret"}},
		Mounts={{Bonus=1.1,DisplayName="Pony",Icon="rbxassetid://84155052746595",Key="Pony",Price=50000,Source="Shop",Tier="Common",Weight=18},{Bonus=1.3,DisplayName="Ostrich",Icon="rbxassetid://86587451115920",Key="Ostrich",Price=5000000,Source="Shop",Tier="Uncommon",Weight=16},{Bonus=1.5,DisplayName="Stag",Icon="rbxassetid://96794939986888",Key="Stag",Price=500000000,Source="Shop",Tier="Rare",Weight=14},{Bonus=1.7,DisplayName="War Boar",Icon="rbxassetid://97328215993067",Key="WarBoar",Price=50000000000,Source="Shop",Tier="Epic",Weight=12},{Bonus=1.9,DisplayName="Shadow Panther",Icon="rbxassetid://124711041701481",Key="ShadowPanther",Price=5000000000000,Source="Shop",Tier="Legendary",Weight=10},{Bonus=2.1,DisplayName="Flame Steed",Icon="rbxassetid://117214487995090",Key="FlameSteed",Price=500000000000000,Source="Shop",Tier="Mythic",Weight=9},{Bonus=2.3,DisplayName="Abyss Scorpion",Icon="rbxassetid://82908583059584",Key="AbyssScorpion",Price=5e16,Source="Shop",Tier="Secret",Weight=7},{Bonus=2.5,DisplayName="Frost Sabertooth",Icon="rbxassetid://99603354359293",Key="FrostSabertooth",Price=5e19,Source="Shop",Tier="Secret",Weight=6},{Bonus=2.75,DisplayName="Magma Drake",Icon="rbxassetid://127967503764231",Key="MagmaDrake",Price=5e21,Source="Shop",Tier="Supreme",Weight=5},{Bonus=3,DisplayName="Celestial Alicorn",Icon="rbxassetid://71995688318546",Key="CelestialAlicorn",Price=2e25,Source="Shop",Tier="Celestial",Weight=3},{Bonus=4,DisplayName="Yule Reindeer",Icon="rbxassetid://114969117315541",Key="ChristmasReindeer",Source="Christmas",Tier="Mythic"},{Bonus=30,DisplayName="Midnight Krampus",Icon="rbxassetid://84876706361309",Key="MidnightKrampus",Limited=50,ProductId=3737786345,Robux=749,Source="Christmas",Tier="Supreme"},{Bonus=5,DisplayName="Storm Raptor",Icon="rbxassetid://82301785336429",Key="StormRaptor",PassId=2098981284,Robux=199,Source="Robux",Tier="Mythic"},{Bonus=10,DisplayName="Frost Behemoth",Icon="rbxassetid://99547230331668",Key="FrostBehemoth",PassId=2099917365,Robux=299,Source="Robux",Tier="Secret"},{Bonus=15,DisplayName="Venom Chimera",Icon="rbxassetid://133567259598934",Key="VenomChimera",PassId=2099881330,Robux=449,Source="Robux",Tier="Secret"},{Bonus=25,DisplayName="Abyss Drake",Icon="rbxassetid://120939144259908",Key="AbyssDrake",PassId=2102244515,Robux=649,Source="Robux",Tier="Supreme"},{Bonus=50,DisplayName="Shadow Wyvern",Icon="rbxassetid://82945581384232",Key="ShadowWyvern",PassId=2099239378,Robux=999,Source="Robux",Tier="Supreme"},{Bonus=100,DisplayName="Infernal Dragon",Icon="rbxassetid://131503072982112",Key="InfernalDragon",PassId=2101884638,Robux=1999,Source="Robux",Tier="Celestial"}},
		MountShopRotation={SHOP_SECONDS=300,SHOP_COUNT=3},
		ShopForceFloor=10,
		ShopHatchOne={Effect="HatchOne",Id=3729198668,Key="HatchOne",Kind="Product",Name="Hatch 1 Egg Now",Robux=49},
		ShopHatchOneFreeSeconds=60,
		ShopHatchOneTiered=true,
		ShopIncomeMultiplier=2,
		ShopOfflineX2={Effect="OfflineX2",Id=3728798894,Key="OfflineX2",Kind="Product",Name="Claim x2",Robux=32},
		ShopPenSlots=5,
		ShopQuickHatchSpeed=2,
		ShopShieldMinPlayers=2,
		SharedBase={ClassicLook=true,PlotCount=8},
		SharedBoosts={Blink=10,CheckSeconds=0.5,Fly=0.6,Hold=2.4},
		SharedCodes={CloseAfter=1,MaxLength=20,TryEvery=1},
		SharedDaily={CloseAfterClaim=2.5,FirstAfterPlaySeconds=600,Hours=20,OpenDelay=1.5,PetMax="Secret",Rewards={{Kind="Product",Product="Cash4h"},{Kind="Product",Product="Force4h"},{Glow="Light",Kind="NextEgg",Mutation="Rainbow"},{Kind="Product",Product="Cash12h"},{Boost={Cash=2,Minutes=30,Train=1},Kind="Product",Once=true,Product="HatchNow"},{Kind="Product",Product="Force1d"},{Glow="Dark",Kind="Limited",Mutation="Rainbow",Product="Cash1d"}},ShowAfterClaim=1.6,WeekTimes=2},
		SharedData={LoadTimeout=60,RetrySeconds=1},
		SharedForceGate={CheckSeconds=0.2,FirstZone=2,Height=24,HintAt=6,HintHeight=2.6,Inside=3,PixelsPerStud=20,Stroke=5,TextWidth=0.7,Thickness=0.2,TitleAt=10,TitleHeight=5,Transparency=0.6},
		SharedFreeGift={Band=0.6,CheckSeconds=0.1,ChestBack=6,ChestScale=1.56,CloseDistance=22,Gift={Fruit="Banana",Giant=500,Mutation="Normal"},GroupId=53272871,PadEdge=1,PadRadius=14.3,Reach=8,SignHeight=3,Sparkles=5,StepImages={"rbxassetid://140550414147042","rbxassetid://95544993829165","rbxassetid://128633712817670"}},
		SharedFriendBoost={AskAgain={10,30,90,240},Max=30,PerFriend=10},
		SharedFruitRun={Alarm="rbxassetid://9118805665",AlarmBlasts=2,AlarmEnd=0.6,AlarmGap=0.65,AlarmOctave=0.5,AlarmStart=0.08,AlarmVolume=0.45,CarrySpeed=0.9,CornerRadius=4,EndGap=3,FadeIn=3,FadeSeconds=0.6,Grabbed="rbxassetid://9045807976",GrabbedVolume=0.45,Height=0.3,Music="rbxassetid://1847683499",RibbonBrightness=1.4,RibbonImage="rbxassetid://101265402424465",RibbonSpeed=22,RibbonWidth=5,RingPulse=1.1,RingRadius=3,Secured="rbxassetid://9040476898",SecuredVolume=0.6,SparkleSeconds=0.7,SparkleSize=0.5,SparkleSpeed=9,Sparkles=16,StartGap=1.5,TrunkClear=6,TrunkSide=6.5,Volume=0.05},
		SharedLimited={Pets={{Move="Swim",Power={Kind="Cash",Value=50},Species="Megalodon"},{Move="Fly",Power={Kind="Force",Value=100},Species="Wyvern"},{Move="Run",Power={Kind="Cash",Value=15},Species="Velicoraptor"},{Move="Swim",Power={Kind="Cash",Value=10},Species="Mosasaurus"},{Move="Fly",Power={Kind="Cash",Value=10},Species="Garuda"},{Move="Swim",Power={Kind="Cash",Value=10},Species="Whale"},{Move="Fly",Power={Kind="Cash",Value=10},Species="Roc"},{Move="Fly",Power={Kind="Cash",Value=10},Species="Pteranodon"}},Start=1794787200,WeekSeconds=604800},
		SharedMoonEgg={AfterPlaySeconds=300,CountdownDistance=120,Egg="Starfall",Float=0.35,FloatSeconds=2.6,Height=5,Hours=12,Odds={Epic=85,Legendary=13,Mythic=2},Pedestal={Gap=0.8,Glow=0.6,Height=1.8,Radius=2.3,Rim=0.35},Reach=14,Spot={Depth=136.5,X=12},TurnSpeed=18},
		SharedPetSteps={FadeSeconds=0.05,Heavy={Hear=120,HearFull=40,Segments={{0,1.76}},Stride=4.25,Volume=1.25},HeavyFrom=10,Light={Hear=55,HearFull=25,Segments={{0,0.35},{0.4,0.52},{0.55,0.8},{0.85,1.4}},Stride=1.1,Volume=1.25},LightUnder=4,MaxPets=12,Medium={Hear=75,HearFull=30,Segments={{0,0.35},{0.4,0.6},{0.65,0.9},{0.95,1.38}},Stride=2,Volume=1.25},PitchSpread=0.1,ScanSeconds=0.5},
		SharedRarityOrder={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret"},
		SharedTrainBoost={Multiplier=3,Quest="Zone4",Seconds=180,Step="Train"},
		SharedTrap={CheckSeconds=0.1,Count=3,GroundRay=12,MaxPlaced=3,Radius=2,Reach=6,SoundDistance=60,StunSeconds=1.5,Volume=0.75},
		SharedTravel={CheckSeconds=0.25,CooldownSeconds=0.5,HintStuds=60,Lift=3.5,TreesBack=12},
		SharedAutoSwing={CheckSeconds=0.2,EquipGrace=0.5,Gap=6,Height=70,Width=250},
		SharedQuestPanel={ClaimRetry=4,Gap=8,HoldCheck=0.25,IntroDelay=0.6,IntroFly=0.5,IntroHold=1,IntroScreen=0.6,IntroZoom=1.8,Margin=12,MinFit=0.8,Top=4}
	}

	GameData.RarityOrder = GameData.Tiers
	GameData.QuestById = {}
	for _, quest in ipairs(GameData.Quests) do
		GameData.QuestById[quest.Id] = quest
	end
	GameData.EggByKey = {}
	for _, egg in ipairs(GameData.Eggs) do
		GameData.EggByKey[egg.Key] = egg
	end
	GameData.MountByKey = {}
	for _, mount in ipairs(GameData.Mounts) do
		GameData.MountByKey[mount.Key] = mount
	end
	GameData.Inferred = {
		TreeStandOffset = 5,
		TreeStandHeight = 3,
		SignStandHeight = 3,
		ZoneRule = "Force attribute >= recommendedForce(zone)",
		ForceAttributeOwner = "LocalPlayer",
	}

	function GameData.tierIndex(tier)
		for index, name in ipairs(GameData.RarityOrder) do
			if name == tier then
				return index
			end
		end
		return nil
	end

	function GameData.trainingLevel(level)
		local levels = GameData.Training.Levels
		local clamped = math.clamp(math.floor(level or 1), 1, #levels)
		return levels[clamped]
	end

	function GameData.trainingForcePerSecond(level, trailForce, boost)
		local gain = GameData.trainingLevel(level).Gain
		return gain * (trailForce or 1) * (boost or 1) / GameData.Training.HitCooldown
	end

	function GameData.penPets(upgrades)
		return GameData.PenPetLimit + upgrades * GameData.PenUpgradePets
	end

	function GameData.penUpgradePrice(upgrades)
		return GameData.PenUpgradePrices[upgrades + 1]
	end

	function GameData.recommendedForce(zone)
		local trees = GameData.Trees
		if type(zone) == "number" then
			zone = trees.Zones[zone]
		end
		if type(zone) == "table" and type(zone.Health) == "number" then
			if type(zone.Recommended) == "number" then
				return zone.Recommended
			end
			local swings = trees.RecommendSeconds / trees.HitCooldown
			local critFactor = 1 + trees.CritChance * (trees.CritMultiplier - 1)
			local needed = zone.Health / (swings * critFactor)
			if needed <= 1 then
				return 1
			end
			local magnitude = math.log10(needed)
			local step = math.max(10 ^ (math.floor(magnitude) - 1), 1)
			return math.ceil(needed / step - 1e-9) * step
		end
		return 1
	end

	local RemoteSchema = {
		TreeChop = {path = "ReplicatedStorage.EggGame.Remotes.TreeChop", kind = "RemoteEvent", params = {{name = "tree", type = "Instance", values = "Standing tree model under Workspace.Lobby.TreeZones.ZoneN.Trees"}}, minInterval = GameData.Trees.HitCooldown, status = "verified"},
		Travel = {path = "ReplicatedStorage.EggGame.Remotes.Travel", kind = "RemoteEvent", params = {{name = "destination", type = "string", values = {"Base", "Trees"}}}, minInterval = GameData.SharedTravel.CooldownSeconds, status = "verified"},
		TrainUpgrade = {path = "ReplicatedStorage.EggGame.Remotes.TrainUpgrade", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
		UpgradeIncubator = {path = "ReplicatedStorage.EggGame.Remotes.UpgradeIncubator", kind = "RemoteEvent", params = {{name = "slot", type = "number", values = "Slot attribute of an owned IncubatorSign"}}, minInterval = 0.1, status = "verified"},
		UpgradePen = {path = "ReplicatedStorage.EggGame.Remotes.UpgradePen", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
		ClaimQuest = {path = "ReplicatedStorage.EggGame.Remotes.ClaimQuest", kind = "RemoteEvent", params = {{name = "questId", type = "string", values = "GameData.QuestById keys"}}, minInterval = 0.1, status = "verified"},
		HatchEgg = {path = "ReplicatedStorage.EggGame.Remotes.HatchEgg", kind = "RemoteEvent", params = {{name = "eggId", type = "string", values = "EggId attribute of a Ready egg model"}}, minInterval = 0.1, status = "verified"},
		EquipBestPets = {path = "ReplicatedStorage.EggGame.Remotes.EquipBestPets", kind = "RemoteEvent", params = {}, minInterval = 1.5, status = "verified"},
		MountShop = {path = "ReplicatedStorage.EggGame.Remotes.MountShop", kind = "RemoteFunction", params = {{name = "action", type = "string", values = {"Buy", "Equip"}}, {name = "mountKey", type = "string", values = "GameData.MountByKey keys"}}, minInterval = 4, status = "verified"},
		TakePet = {path = "ReplicatedStorage.EggGame.Remotes.TakePet", kind = "RemoteEvent", params = {{name = "petId", type = "string", values = "Id of an entry in the PenPets attribute"}}, minInterval = 0.1, status = "partially verified"},
		Inventory = {path = "ReplicatedStorage.EggGame.Remotes.Inventory", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"layout"}}, {name = "layout", type = "table", values = "Slots and Sort"}}, minInterval = 0.1, status = "unverified"},
		IndexSeen = {path = "ReplicatedStorage.EggGame.Remotes.IndexSeen", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "unverified"},
		MoonEgg = {path = "ReplicatedStorage.EggGame.Remotes.MoonEgg", kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"seen"}}}, minInterval = 0.1, status = "unverified"},
		QuitTrack = {path = "ReplicatedStorage.EggGame.Remotes.QuitTrack", kind = "RemoteEvent", params = {{name = "event", type = "string", values = "telemetry"}}, minInterval = 0.1, status = "unverified"},
		FunnelReport = {path = "ReplicatedStorage.EggGame.Remotes.FunnelReport", kind = "RemoteEvent", params = {{name = "event", type = "string", values = "telemetry"}}, minInterval = 0.1, status = "unverified"},
		JoinReport = {path = "ReplicatedStorage.EggGame.Remotes.JoinReport", kind = "RemoteEvent", params = {{name = "report", type = "table", values = "telemetry"}}, minInterval = 0.1, status = "unverified"},
		Memory = {path = "ReplicatedStorage.EggGame.Remotes.Memory", kind = "RemoteEvent", params = {{name = "megabytes", type = "number", values = "telemetry"}}, minInterval = 0.1, status = "unverified"},
	}

	local ProgressChain = {"Chop", "Upgrade"}
	local JobPriority = {ManualClick = 90, MoveSelected = 50, Travel = 30}
	for index, name in ipairs(ProgressChain) do
		JobPriority[name] = 20 * index
	end

	local state = {
		movementMethod = "Teleport",
		tweenSpeed = 80,
		arrivalDistance = 5,
		moveTimeout = 15,
		usePathfinding = false,
		showMarker = true,
		clickDestination = false,
		returnToOrigin = false,
		chopZone = "Auto",
		upgradeKinds = {Training = true, Incubator = true, Pen = true},
		minRarity = GameData.RarityOrder[1],
		selectedMount = GameData.Mounts[1].Key,
		teleportTarget = "My Plot",
		delays = {Claim = 1, EquipBest = 30, Hatch = 0.5, Upgrade = 1, Chop = 0.5},
		master = false,
		on = {},
		antiAfk = false,
		walkSpeedEnabled = false,
		walkSpeed = 24,
		statsDirty = true,
	}

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
			if not node then
				return nil
			end
		end
		return node
	end

	local function fire(remote, ...)
		if typeof(remote) ~= "Instance" then
			return false, nil
		end
		local args = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args, 1, args.n))
			end
			if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
				remote:FireServer(table.unpack(args, 1, args.n))
				return true
			end
			error("unsupported remote class")
		end)
	end

	local function getCharacter()
		local character = player.Character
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

	local function notifyEvery(key, content, seconds)
		local now = os.clock()
		if lastNotify[key] and now - lastNotify[key] < seconds then
			return
		end
		lastNotify[key] = now
		Gui:Notify({Title = "Egg Farm", Content = content, Duration = 3})
	end

	local function notifyOnce(key, content)
		notifyEvery(key, content, math.huge)
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value then
			return "NaN"
		end
		if math.abs(value) == math.huge then
			return value > 0 and "inf" or "-inf"
		end
		if value % 1 ~= 0 and math.abs(value) < 1e15 then
			return tostring(math.floor(value * 1000 + 0.5) / 1000)
		end
		local text = string.format("%.0f", value)
		local sign, digits = string.match(text, "^(-?)(%d+)$")
		if not digits then
			return text
		end
		digits = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
		digits = digits:gsub("^,", "")
		return sign .. digits
	end

	local function describeValue(value)
		local kind = typeof(value)
		local text
		if kind == "number" then
			text = formatNumber(value)
		elseif kind == "string" or kind == "boolean" then
			text = tostring(value)
		elseif value == nil then
			text = "nil"
		else
			text = kind
		end
		if #text > 80 then
			text = string.sub(text, 1, 77) .. "..."
		end
		return text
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
				local okInterval, interval = pcall(intervalFn)
				if not okInterval or type(interval) ~= "number" then
					interval = 1
				end
				task.wait(math.max(interval, 0.05) + math.random() * 0.03)
			end
		end)
	end

	local remotesFolder = nil
	local eggGameFolder = ReplicatedStorage:WaitForChild("EggGame", 10)
	if eggGameFolder then
		remotesFolder = eggGameFolder:WaitForChild("Remotes", 10)
	end
	local remotes = {}
	local foundCount = 0
	local missingNames = {}
	for name in pairs(RemoteSchema) do
		remotes[name] = remotesFolder and resolve(remotesFolder, name) or nil
		if remotes[name] then
			foundCount += 1
		else
			table.insert(missingNames, name)
		end
	end
	table.sort(missingNames)

	local function fireSchema(name, ...)
		local schema = RemoteSchema[name]
		if not schema or schema.status == "unverified" then
			notifyOnce("unverified_" .. tostring(name), "Unverified: needs more data")
			return false, nil
		end
		local remote = remotes[name]
		if not remote then
			notifyOnce("missing_" .. name, "Remote missing: " .. name)
			return false, nil
		end
		local now = os.clock()
		if lastFire[name] and now - lastFire[name] < schema.minInterval then
			return false, nil
		end
		lastFire[name] = now
		return fire(remote, ...)
	end

	local function readCash()
		local wallet = player:FindFirstChild("Wallet")
		local cash = wallet and wallet:FindFirstChild("Cash")
		if cash and (cash:IsA("IntValue") or cash:IsA("NumberValue")) then
			return cash.Value
		end
		return nil
	end

	local function readJsonAttribute(name)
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

	local function debounced(name, fn)
		if busyActions[name] then
			return
		end
		busyActions[name] = true
		task.spawn(function()
			pcall(fn)
			task.wait(0.5)
			busyActions[name] = nil
		end)
	end

	local movementTween = nil

	local function releaseMovement()
		if movementTween then
			pcall(function()
				movementTween:Cancel()
			end)
			pcall(function()
				movementTween:Destroy()
			end)
			movementTween = nil
		end
	end

	local function stopWalking()
		local _, humanoid, rootPart = getCharacter()
		if humanoid and rootPart then
			pcall(function()
				humanoid:MoveTo(rootPart.Position)
			end)
		end
	end

	local function tweenTo(position, isCancelled, timeout)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		local distance = (rootPart.Position - position).Magnitude
		local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
		releaseMovement()
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
		movementTween = tween
		local finished = false
		local completedConnection = tween.Completed:Connect(function()
			finished = true
		end)
		tween:Play()
		local startedAt = os.clock()
		while not finished do
			if isCancelled() or not getCharacter() or os.clock() - startedAt > math.max(timeout, duration + 1) then
				break
			end
			task.wait(0.05)
		end
		completedConnection:Disconnect()
		releaseMovement()
		return finished and not isCancelled() and getCharacter() ~= nil
	end

	local function walkTo(position, isCancelled, timeout)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return false
		end
		local targets = {}
		if state.usePathfinding then
			local path = PathfindingService:CreatePath()
			local okPath = pcall(function()
				path:ComputeAsync(rootPart.Position, position)
			end)
			if okPath and path.Status == Enum.PathStatus.Success then
				for _, waypoint in ipairs(path:GetWaypoints()) do
					table.insert(targets, waypoint)
				end
			end
		end
		table.insert(targets, {Position = position, Action = Enum.PathWaypointAction.Walk})
		local startedAt = os.clock()
		for index, target in ipairs(targets) do
			local tolerance = index == #targets and state.arrivalDistance or 3
			local lastIssue = -10
			while true do
				if isCancelled() or os.clock() - startedAt > timeout then
					return false
				end
				local _, currentHumanoid, currentRoot = getCharacter()
				if not currentHumanoid then
					return false
				end
				if (currentRoot.Position - target.Position).Magnitude <= tolerance then
					break
				end
				if os.clock() - lastIssue >= 1.5 then
					lastIssue = os.clock()
					if target.Action == Enum.PathWaypointAction.Jump then
						currentHumanoid.Jump = true
					end
					currentHumanoid:MoveTo(target.Position)
				end
				task.wait(0.1)
			end
		end
		return true
	end

	local function moveTo(position, options)
		options = options or {}
		local isCancelled = options.isCancelled or function()
			return false
		end
		local timeout = options.timeout or state.moveTimeout
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		local method = state.movementMethod
		if method == "Teleport" then
			rootPart.CFrame = CFrame.new(position)
			rootPart.AssemblyLinearVelocity = Vector3.zero
			return true
		end
		if method == "Tween" then
			return tweenTo(position, isCancelled, timeout)
		end
		if walkTo(position, isCancelled, timeout) then
			return true
		end
		if isCancelled() or not getCharacter() then
			stopWalking()
			return false
		end
		stopWalking()
		return tweenTo(position, isCancelled, timeout)
	end

	local scheduler = {current = nil, busy = false, origin = nil, lastOwner = nil, lastServed = {}}

	local function hasJob(owner)
		for _, job in ipairs(jobQueue) do
			if job.owner == owner then
				return true
			end
		end
		return scheduler.current ~= nil and scheduler.current.owner == owner
	end

	local function removeJobs(owner)
		for index = #jobQueue, 1, -1 do
			if jobQueue[index].owner == owner then
				table.remove(jobQueue, index)
			end
		end
		local current = scheduler.current
		if current and current.owner == owner then
			current.cancelled = true
			current.preempted = false
		end
	end

	local function clearJobs()
		table.clear(jobQueue)
		if scheduler.current then
			scheduler.current.cancelled = true
			scheduler.current.preempted = false
		end
	end

	local function submitJob(job)
		job.timeout = job.timeout or 30
		job.cancelled = false
		for _, queued in ipairs(jobQueue) do
			if queued.owner == job.owner and queued.key == job.key then
				return false
			end
		end
		local current = scheduler.current
		if current and current.owner == job.owner and current.key == job.key and not current.cancelled then
			return false
		end
		table.insert(jobQueue, job)
		if current and not current.cancelled and job.priority > current.priority and job.preempts then
			current.cancelled = true
			current.preempted = true
		end
		return true
	end

	local function pickJob()
		local bestIndex = nil
		for index, job in ipairs(jobQueue) do
			if not bestIndex then
				bestIndex = index
			else
				local best = jobQueue[bestIndex]
				local served = scheduler.lastServed[job.owner] or 0
				local bestServed = scheduler.lastServed[best.owner] or 0
				if job.priority > best.priority or (job.priority == best.priority and served < bestServed) then
					bestIndex = index
				end
			end
		end
		if bestIndex then
			return table.remove(jobQueue, bestIndex)
		end
		return nil
	end

	local function schedulerStep()
		if scheduler.current then
			return
		end
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return
		end
		local job = pickJob()
		if not job then
			if scheduler.busy then
				scheduler.busy = false
				local origin = scheduler.origin
				scheduler.origin = nil
				if state.returnToOrigin and origin and scheduler.lastOwner ~= "ManualClick" and scheduler.lastOwner ~= "Travel" then
					moveTo(origin)
				end
			end
			return
		end
		if not scheduler.busy then
			scheduler.busy = true
			scheduler.origin = rootPart.Position
		end
		scheduler.current = job
		scheduler.lastOwner = job.owner
		scheduler.lastServed[job.owner] = os.clock()
		local watchdog = task.delay(job.timeout, function()
			job.cancelled = true
		end)
		pcall(job.run, job)
		pcall(task.cancel, watchdog)
		scheduler.current = nil
		if job.preempted and not job.requeued then
			job.requeued = true
			job.preempted = false
			job.cancelled = false
			table.insert(jobQueue, 1, job)
		end
	end

	local controller = {registrations = {}, original = nil}

	local function registerCharacterValue(owner, property, value)
		controller.registrations[owner] = controller.registrations[owner] or {}
		controller.registrations[owner][property] = value
	end

	local function clearRegistrations(owner)
		controller.registrations[owner] = nil
	end

	local function applyCharacter()
		local _, humanoid = getCharacter()
		if not humanoid then
			controller.original = nil
			return
		end
		local wanted = nil
		for _, properties in pairs(controller.registrations) do
			if properties.WalkSpeed then
				wanted = math.max(wanted or 0, properties.WalkSpeed)
			end
		end
		if wanted then
			if controller.original == nil then
				controller.original = humanoid.WalkSpeed
			end
			if humanoid.WalkSpeed ~= wanted then
				humanoid.WalkSpeed = wanted
			end
		elseif controller.original ~= nil then
			humanoid.WalkSpeed = controller.original
			controller.original = nil
		end
	end

	local function ensureMarker()
		if marker and marker.Parent then
			return marker
		end
		marker = Instance.new("Part")
		marker.Name = "EggFarmDestination"
		marker.Shape = Enum.PartType.Ball
		marker.Size = Vector3.new(1.5, 1.5, 1.5)
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(80, 220, 255)
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Transparency = 1
		marker.Parent = workspace
		return marker
	end

	local function showMarker(position)
		if not state.showMarker then
			return
		end
		local part = ensureMarker()
		part.Position = position
		part.Transparency = 0.2
	end

	local function hideMarker()
		if marker then
			marker.Transparency = 1
		end
	end

	local function submitMove(owner, position, priority, preempts)
		return submitJob({
			owner = owner,
			key = owner,
			priority = priority,
			preempts = preempts,
			timeout = state.moveTimeout + 5,
			run = function(job)
				showMarker(position)
				moveTo(position, {isCancelled = function()
					return job.cancelled
				end})
				hideMarker()
			end,
		})
	end

	local function onClickInput(input, processed)
		if processed or not state.clickDestination then
			return
		end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isMouse and not isTouch then
			return
		end
		local character, humanoid, rootPart = getCharacter()
		local camera = workspace.CurrentCamera
		if not character or not camera then
			return
		end
		local ray
		if isTouch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			local location = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(location.X, location.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		local limit = workspace.FallenPartsDestroyHeight
		if not result or result.Position.Y < limit + 10 or result.Position.Magnitude > 20000 then
			notifyEvery("noDestination", "No valid destination", 4)
			return
		end
		local lift = humanoid.HipHeight + rootPart.Size.Y / 2
		local target = result.Position + Vector3.new(0, lift, 0)
		removeJobs("ManualClick")
		submitMove("ManualClick", target, JobPriority.ManualClick, true)
	end

	local function readStandingTrees(zoneIndex)
		local folder = resolve(workspace, "Lobby", "TreeZones", "Zone" .. tostring(zoneIndex), "Trees")
		local trees = {}
		if folder then
			for _, tree in ipairs(folder:GetChildren()) do
				if tree:GetAttribute("State") == "Standing" then
					table.insert(trees, tree)
				end
			end
		end
		return trees
	end

	local function chooseChopZone()
		if state.chopZone ~= "Auto" then
			local index = string.match(state.chopZone, "^Zone (%d+)")
			return tonumber(index) or 1
		end
		local force = player:GetAttribute("Force")
		local best = 1
		if type(force) == "number" then
			for index in ipairs(GameData.Trees.Zones) do
				if GameData.recommendedForce(index) <= force and resolve(workspace, "Lobby", "TreeZones", "Zone" .. tostring(index), "Trees") then
					best = index
				end
			end
		end
		return best
	end

	local function nearestTree(zoneIndex)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return nil
		end
		local bestTree, bestDistance = nil, math.huge
		for _, tree in ipairs(readStandingTrees(zoneIndex)) do
			local distance = (tree:GetPivot().Position - rootPart.Position).Magnitude
			if distance < bestDistance then
				bestTree, bestDistance = tree, distance
			end
		end
		return bestTree
	end

	local function findAxe()
		local function scan(container)
			if not container then
				return nil
			end
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and CollectionService:HasTag(item, "EggGameAxe") then
					return item
				end
			end
			return nil
		end
		return scan(player.Character) or scan(player:FindFirstChild("Backpack"))
	end

	local function equipAxe()
		local character, humanoid = getCharacter()
		if not humanoid then
			return false
		end
		local axe = findAxe()
		if not axe then
			return false
		end
		if axe.Parent ~= character then
			pcall(function()
				humanoid:EquipTool(axe)
			end)
		end
		return true
	end

	local function submitChop()
		if hasJob("Chop") then
			return
		end
		local tree = nearestTree(chooseChopZone())
		if not tree then
			notifyEvery("noTree", "No standing tree found in the selected zone", 15)
			return
		end
		submitJob({
			owner = "Chop",
			key = tree:GetFullName(),
			priority = JobPriority.Chop,
			timeout = 45,
			run = function(job)
				local pivot = tree:GetPivot().Position
				local stand = pivot + Vector3.new(GameData.Inferred.TreeStandOffset, GameData.Inferred.TreeStandHeight, 0)
				if not moveTo(stand, {isCancelled = function()
					return job.cancelled
				end}) then
					return
				end
				if not equipAxe() then
					notifyEvery("noAxe", "No axe found in Backpack", 15)
					return
				end
				local startedAt = os.clock()
				while not job.cancelled and tree.Parent and tree:GetAttribute("State") == "Standing" and os.clock() - startedAt < 40 do
					if not getCharacter() then
						return
					end
					fireSchema("TreeChop", tree)
					task.wait(RemoteSchema.TreeChop.minInterval + 0.02 + math.random() * 0.03)
				end
			end,
		})
	end

	local function signKind(sign)
		local kind = sign:GetAttribute("Kind")
		if kind == "Training" or kind == "Pen" then
			return kind
		end
		return "Incubator"
	end

	local function signPrice(sign)
		local price = sign:GetAttribute("Price")
		if type(price) == "number" and price >= 0 then
			return price
		end
		return nil
	end

	local function signUsable(sign, cash)
		if sign:GetAttribute("OwnerUserId") ~= player.UserId or sign:GetAttribute("Locked") == true then
			return false
		end
		local price = signPrice(sign)
		if not price or not cash or price > cash then
			return false
		end
		local kind = signKind(sign)
		if not state.upgradeKinds[kind] then
			return false
		end
		if kind == "Incubator" and type(sign:GetAttribute("Slot")) ~= "number" then
			return false
		end
		return true
	end

	local function cheapestUsableSign()
		local cash = readCash()
		local best, bestPrice = nil, math.huge
		for _, sign in ipairs(CollectionService:GetTagged("IncubatorSign")) do
			if signUsable(sign, cash) then
				local price = signPrice(sign)
				if price < bestPrice then
					best, bestPrice = sign, price
				end
			end
		end
		return best
	end

	local function submitUpgrade()
		if hasJob("Upgrade") then
			return
		end
		local sign = cheapestUsableSign()
		if not sign then
			return
		end
		submitJob({
			owner = "Upgrade",
			key = sign:GetFullName(),
			priority = JobPriority.Upgrade,
			timeout = 30,
			run = function(job)
				local board = sign:FindFirstChild("Board")
				local anchor = board and board:IsA("BasePart") and board.Position or sign:GetPivot().Position
				local stand = anchor + Vector3.new(0, GameData.Inferred.SignStandHeight, 0)
				if not moveTo(stand, {isCancelled = function()
					return job.cancelled
				end}) then
					return
				end
				if job.cancelled or not signUsable(sign, readCash()) then
					return
				end
				local kind = signKind(sign)
				if kind == "Training" then
					fireSchema("TrainUpgrade")
				elseif kind == "Pen" then
					fireSchema("UpgradePen")
				else
					fireSchema("UpgradeIncubator", sign:GetAttribute("Slot"))
				end
				task.wait(0.4)
			end,
		})
	end

	local claimedAt = {}

	local function claimTick()
		for _, quest in ipairs(readJsonAttribute("Quests")) do
			if type(quest) == "table" and quest.done == true and type(quest.id) == "string" and GameData.QuestById[quest.id] then
				local now = os.clock()
				if not claimedAt[quest.id] or now - claimedAt[quest.id] >= GameData.SharedQuestPanel.ClaimRetry then
					claimedAt[quest.id] = now
					if fireSchema("ClaimQuest", quest.id) then
						return
					end
				end
			end
		end
	end

	local function equipBestTick()
		local pets = readJsonAttribute("PenPets")
		if #pets > 0 then
			fireSchema("EquipBestPets")
		end
	end

	local function hatchTick()
		local plots = workspace:FindFirstChild("Plots")
		if not plots then
			return
		end
		local minIndex = GameData.tierIndex(state.minRarity) or 1
		for _, plot in ipairs(plots:GetChildren()) do
			local eggs = plot:FindFirstChild("Eggs")
			if eggs then
				for _, egg in ipairs(eggs:GetChildren()) do
					local eggId = egg:GetAttribute("EggId")
					if egg:IsA("Model") and egg:GetAttribute("OwnerUserId") == player.UserId and egg:GetAttribute("Ready") == true and type(eggId) == "string" then
						local entry = GameData.EggByKey[egg:GetAttribute("EggTier")]
						local tierIndex = entry and GameData.tierIndex(entry.From)
						if tierIndex and tierIndex >= minIndex then
							if fireSchema("HatchEgg", eggId) then
								return
							end
						end
					end
				end
			end
		end
	end

	local features = {}

	local function defineFeature(name, intervalFn, tick, owner)
		features[name] = {interval = intervalFn, tick = tick, owner = owner}
	end

	local function featureActive(name)
		return state.master or state.on[name] == true
	end

	local function applyFeature(name)
		local feature = features[name]
		if not feature then
			return
		end
		local active = featureActive(name)
		setLoop("Feature_" .. name, active, feature.interval, feature.tick)
		if not active and feature.owner then
			removeJobs(feature.owner)
		end
	end

	local function applyAllFeatures()
		for name in pairs(features) do
			applyFeature(name)
		end
	end

	defineFeature("Claim", function()
		return math.max(state.delays.Claim, RemoteSchema.ClaimQuest.minInterval)
	end, claimTick, nil)
	defineFeature("EquipBest", function()
		return math.max(state.delays.EquipBest, RemoteSchema.EquipBestPets.minInterval)
	end, equipBestTick, nil)
	defineFeature("Hatch", function()
		return math.max(state.delays.Hatch, RemoteSchema.HatchEgg.minInterval)
	end, hatchTick, nil)
	defineFeature("Upgrade", function()
		return math.max(state.delays.Upgrade, 0.1)
	end, submitUpgrade, "Upgrade")
	defineFeature("Chop", function()
		return math.max(state.delays.Chop, RemoteSchema.TreeChop.minInterval)
	end, submitChop, "Chop")

	local function mountPriceOk(key)
		local mount = GameData.MountByKey[key]
		local cash = readCash()
		return mount ~= nil and cash ~= nil and type(mount.Price) == "number" and cash >= mount.Price
	end

	local function nextGoalText()
		local lines = {}
		local cash = readCash()
		local cashText = cash and formatNumber(cash) or "No data"
		local level = player:GetAttribute("TrainingLevel")
		if type(level) ~= "number" then
			level = 1
		end
		local nextLevel = GameData.Training.Levels[level + 1]
		if nextLevel then
			local remaining = cash and formatNumber(math.max(nextLevel.Price - cash, 0)) or "No data"
			table.insert(lines, string.format("Training Lv %d to Lv %d: cost %s, cash %s, remaining %s", level, level + 1, formatNumber(nextLevel.Price), cashText, remaining))
		else
			table.insert(lines, string.format("Training Lv %d: max level", level))
		end
		local sign = nil
		local bestPrice = math.huge
		for _, candidate in ipairs(CollectionService:GetTagged("IncubatorSign")) do
			local price = signPrice(candidate)
			if candidate:GetAttribute("OwnerUserId") == player.UserId and candidate:GetAttribute("Locked") ~= true and price and signKind(candidate) ~= "Training" and price < bestPrice then
				sign, bestPrice = candidate, price
			end
		end
		if sign then
			local remaining = cash and formatNumber(math.max(bestPrice - cash, 0)) or "No data"
			table.insert(lines, string.format("%s upgrade: cost %s, cash %s, remaining %s", signKind(sign), formatNumber(bestPrice), cashText, remaining))
		end
		for _, quest in ipairs(readJsonAttribute("Quests")) do
			if type(quest) == "table" and type(quest.id) == "string" and GameData.QuestById[quest.id] and quest.done ~= true then
				local info = GameData.QuestById[quest.id]
				table.insert(lines, string.format("Quest: %s (%s/%s), reward %s", info.Text, describeValue(quest.p), describeValue(quest.g), formatNumber(info.Reward)))
				break
			end
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function buildLeaderstatsText()
		local folder = player:FindFirstChild("leaderstats")
		if not folder then
			return "No data"
		end
		local entries = {}
		for _, stat in ipairs(folder:GetChildren()) do
			local value = nil
			if stat:IsA("ValueBase") then
				value = stat.Value
			end
			table.insert(entries, {name = stat.Name, text = describeValue(value)})
		end
		if #entries == 0 then
			return "No data"
		end
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.name .. ": " .. entry.text)
		end
		return table.concat(lines, "\n")
	end

	local function buildAttributesText()
		local entries = {}
		for name, value in pairs(player:GetAttributes()) do
			table.insert(entries, {name = name, text = describeValue(value)})
		end
		if #entries == 0 then
			return "No data"
		end
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.name .. ": " .. entry.text)
		end
		return table.concat(lines, "\n")
	end

	local function markStatsDirty()
		state.statsDirty = true
	end

	local boundFolder = nil

	local function bindLeaderstats()
		local folder = player:FindFirstChild("leaderstats")
		if folder == boundFolder then
			return
		end
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		table.clear(statConnections)
		boundFolder = folder
		markStatsDirty()
		if not folder then
			return
		end
		local function watch(stat)
			if stat:IsA("ValueBase") then
				table.insert(statConnections, stat.Changed:Connect(markStatsDirty))
			end
		end
		for _, stat in ipairs(folder:GetChildren()) do
			watch(stat)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(function(child)
			watch(child)
			markStatsDirty()
		end))
		table.insert(statConnections, folder.ChildRemoved:Connect(markStatsDirty))
	end

	local leaderController = nil
	local attributeController = nil
	local goalController = nil

	local function statisticsTick()
		if not state.statsDirty then
			return
		end
		state.statsDirty = false
		if leaderController then
			leaderController:SetContent(buildLeaderstatsText())
		end
		if attributeController then
			attributeController:SetContent(buildAttributesText())
		end
	end

	local function goalTick()
		if goalController then
			goalController:SetContent(nextGoalText())
		end
	end

	local function startInfrastructure()
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerStep)
		setLoop("CharacterController", true, function()
			return 0.25
		end, applyCharacter)
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, statisticsTick)
		setLoop("NextGoalRefresh", true, function()
			return 1
		end, goalTick)
	end

	local function stopAll()
		for _, toggle in ipairs(automationToggles) do
			pcall(function()
				toggle:Set(false)
			end)
		end
		state.master = false
		for name in pairs(generation) do
			generation[name] += 1
		end
		clearJobs()
		table.clear(controller.registrations)
		releaseMovement()
		hideMarker()
		startInfrastructure()
	end

	local function unload()
		unloaded = true
		for name in pairs(generation) do
			generation[name] += 1
		end
		clearJobs()
		releaseMovement()
		table.clear(controller.registrations)
		applyCharacter()
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		for _, connection in ipairs(statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		table.clear(statConnections)
		if marker then
			marker:Destroy()
			marker = nil
		end
	end

	table.insert(connections, UserInputService.InputBegan:Connect(onClickInput))
	table.insert(connections, player.CharacterRemoving:Connect(function()
		if scheduler.current then
			scheduler.current.cancelled = true
		end
		releaseMovement()
		controller.original = nil
	end))
	table.insert(connections, player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats()
		end
	end))
	table.insert(connections, player.AttributeChanged:Connect(markStatsDirty))

	local virtualUser = nil
	pcall(function()
		virtualUser = game:GetService("VirtualUser")
	end)
	table.insert(connections, player.Idled:Connect(function()
		if not state.antiAfk or not virtualUser then
			return
		end
		pcall(function()
			virtualUser:CaptureController()
			virtualUser:ClickButton2(Vector2.new(0, 0))
		end)
	end))

	bindLeaderstats()
	task.spawn(function()
		if player:WaitForChild("leaderstats", 3) then
			bindLeaderstats()
		end
	end)
	startInfrastructure()

	local healthText = string.format("Remotes found: %d, missing: %d", foundCount, #missingNames)
	if #missingNames > 0 then
		healthText = healthText .. " (" .. table.concat(missingNames, ", ", 1, math.min(3, #missingNames)) .. ")"
	end
	Gui:Notify({Title = "Egg Farm", Content = healthText, Duration = 5})

	local function registerToggle(toggle)
		if toggle then
			table.insert(automationToggles, toggle)
		end
		return toggle
	end

	local function teleportTargetPosition(name)
		if name == "My Plot" then
			local plot = resolve(workspace, "Plots", "Plot" .. tostring(player:GetAttribute("PlotId")))
			if plot then
				return plot:GetPivot().Position + Vector3.new(0, 4, 0)
			end
			return nil
		end
		if name == "Mount Shop" then
			local shop = resolve(workspace, "Lobby", "MountShop")
			if shop then
				return shop:GetPivot().Position + Vector3.new(0, 4, 0)
			end
			return nil
		end
		local zoneIndex = string.match(name, "^Trees Zone (%d+)$")
		if zoneIndex then
			local ground = resolve(workspace, "Lobby", "TreeZones", "Zone" .. zoneIndex, "Ground")
			if ground and ground:IsA("BasePart") then
				return ground.Position + Vector3.new(0, ground.Size.Y / 2 + 4, 0)
			end
		end
		return nil
	end

	local function submitTravel(destination)
		submitJob({
			owner = "Travel",
			key = destination,
			priority = JobPriority.Travel,
			timeout = 10,
			run = function()
				fireSchema("Travel", destination)
				task.wait(1)
			end,
		})
	end

	local statsTab = Window:CreateTab("Statistics", 4483362458)
	tabs.Statistics = statsTab
	statsTab:CreateSection({Name = "Live Data", Description = "Read-only view of leaderstats and player attributes."})
	local _, _, _, leaderParagraph = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	leaderController = leaderParagraph
	local _, _, _, attributeParagraph = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})
	attributeController = attributeParagraph
	markStatsDirty()

	local farmTab = Window:CreateTab("Auto Farm", 10723434711)
	tabs.AutoFarm = farmTab
	farmTab:CreateSection({Name = "Trees", Description = "Chops standing trees to collect fruit."})
	local zoneOptions = {"Auto"}
	for index, zone in ipairs(GameData.Trees.Zones) do
		table.insert(zoneOptions, "Zone " .. index .. " " .. zone.Name)
	end
	farmTab:CreateDropdown({
		Name = "Chop Zone",
		Description = "Auto picks the highest zone whose recommended force is not above your Force attribute.",
		Options = zoneOptions,
		CurrentOption = "Auto",
		Flag = "EGGF_ChopZone",
		Callback = function(option)
			if type(option) == "string" then
				state.chopZone = option
			end
		end,
	})
	farmTab:CreateSlider({
		Name = "Chop Loop Delay",
		Description = "Seconds between chop job submissions. Never below the tree hit cooldown.",
		Range = {0.35, 5},
		Increment = 0.05,
		CurrentValue = 0.5,
		Suffix = "s",
		Flag = "EGGF_ChopDelay",
		Callback = function(value)
			state.delays.Chop = value
		end,
	})
	registerToggle(farmTab:CreateToggle({
		Name = "Auto Chop",
		Description = "Moves to the nearest standing tree and chops it with the axe. Movement job.",
		Flag = "EGGF_AutoChop",
		CurrentValue = false,
		Callback = function(value)
			state.on.Chop = value
			applyFeature("Chop")
		end,
	}))
	farmTab:CreateSection({Name = "Upgrades", Description = "Buys training, incubator and pen upgrades you can afford."})
	farmTab:CreateDropdown({
		Name = "Upgrade Targets",
		Description = "Which owned upgrade signs the auto upgrade may use.",
		Options = {"Training", "Incubator", "Pen"},
		CurrentOption = "Training",
		MultipleOptions = true,
		Flag = "EGGF_UpgradeKinds",
		Callback = function(selection)
			if type(selection) == "table" then
				state.upgradeKinds = {Training = selection.Training == true, Incubator = selection.Incubator == true, Pen = selection.Pen == true}
			end
		end,
	})
	registerToggle(farmTab:CreateToggle({
		Name = "Auto Upgrade",
		Description = "Walks to the cheapest affordable owned upgrade sign and buys it. Movement job.",
		Flag = "EGGF_AutoUpgrade",
		CurrentValue = false,
		Callback = function(value)
			state.on.Upgrade = value
			applyFeature("Upgrade")
		end,
	}))
	farmTab:CreateSection({Name = "Remote Only", Description = "Automations that never move the character."})
	registerToggle(farmTab:CreateToggle({
		Name = "Auto Claim Quests",
		Description = "Claims quests that the Quests attribute reports as done.",
		Flag = "EGGF_AutoClaim",
		CurrentValue = false,
		Callback = function(value)
			state.on.Claim = value
			applyFeature("Claim")
		end,
	}))
	farmTab:CreateSlider({
		Name = "Equip Best Interval",
		Description = "Seconds between equip best pets requests.",
		Range = {2, 300},
		Increment = 1,
		CurrentValue = 30,
		Suffix = "s",
		Flag = "EGGF_EquipBestDelay",
		Callback = function(value)
			state.delays.EquipBest = value
		end,
	})
	registerToggle(farmTab:CreateToggle({
		Name = "Auto Equip Best Pets",
		Description = "Equips the best pets whenever your pen holds pets.",
		Flag = "EGGF_AutoEquipBest",
		CurrentValue = false,
		Callback = function(value)
			state.on.EquipBest = value
			applyFeature("EquipBest")
		end,
	}))

	local progressTab = Window:CreateTab("Progress", 10723407389)
	tabs.Progress = progressTab
	progressTab:CreateSection({Name = "Auto Progress", Description = "Runs every automation in the earn then spend order."})
	registerToggle(progressTab:CreateToggle({
		Name = "Auto Progress",
		Description = "Enables chop, upgrade, quest claim, hatch and equip best together using the same jobs as the single toggles.",
		Flag = "EGGF_AutoProgress",
		CurrentValue = false,
		Callback = function(value)
			state.master = value
			applyAllFeatures()
		end,
	}))
	local _, _, _, goalParagraph = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	goalController = goalParagraph

	local shopTab = Window:CreateTab("Shop and Eggs", 4483362458)
	tabs.ShopAndEggs = shopTab
	shopTab:CreateSection({Name = "Hatching", Description = "Hatches ready eggs in your incubators."})
	shopTab:CreateDropdown({
		Name = "Minimum Rarity",
		Description = "Only eggs whose base tier is at or above this rarity are hatched.",
		Options = GameData.RarityOrder,
		CurrentOption = GameData.RarityOrder[1],
		Flag = "EGGF_MinRarity",
		Callback = function(option)
			if type(option) == "string" then
				state.minRarity = option
			end
		end,
	})
	registerToggle(shopTab:CreateToggle({
		Name = "Auto Hatch Ready Eggs",
		Description = "Fires the hatch request for your ready eggs that pass the rarity filter.",
		Flag = "EGGF_AutoHatch",
		CurrentValue = false,
		Callback = function(value)
			state.on.Hatch = value
			applyFeature("Hatch")
		end,
	}))
	shopTab:CreateSection({Name = "Mounts", Description = "Buy or equip mounts through the mount shop."})
	local mountOptions = {}
	for _, mount in ipairs(GameData.Mounts) do
		table.insert(mountOptions, mount.Key)
	end
	shopTab:CreateDropdown({
		Name = "Mount",
		Description = "Mount used by the buy and equip buttons.",
		Options = mountOptions,
		CurrentOption = mountOptions[1],
		Flag = "EGGF_Mount",
		Callback = function(option)
			if type(option) == "string" then
				state.selectedMount = option
			end
		end,
	})
	shopTab:CreateButton({
		Name = "Buy Selected Mount",
		Description = "Buys the selected mount if it is in the current shop rotation and you can afford it.",
		Interact = "Buy",
		Callback = function()
			local key = state.selectedMount
			local mount = GameData.MountByKey[key]
			if not mount or not mountPriceOk(key) then
				notifyEvery("mountCash", "Not enough cash or unknown mount", 3)
				return
			end
			Gui:ConfirmationAction({
				Title = "Buy Mount",
				Message = "Buy " .. key .. " for " .. formatNumber(mount.Price) .. "?",
				ConfirmText = "Buy",
				CancelText = "Cancel",
				OnConfirm = function()
					debounced("buyMount", function()
						local ok, result = fireSchema("MountShop", "Buy", key)
						if ok and result == true then
							Gui:Notify({Title = "Mount", Content = "Bought " .. key, Duration = 3})
						else
							Gui:Notify({Title = "Mount", Content = type(result) == "string" and result or "Purchase failed", Duration = 3})
						end
					end)
				end,
			})
		end,
	})
	shopTab:CreateButton({
		Name = "Equip Selected Mount",
		Description = "Equips the selected mount if you own it.",
		Interact = "Equip",
		Callback = function()
			debounced("equipMount", function()
				local ok, result = fireSchema("MountShop", "Equip", state.selectedMount)
				if not (ok and result == true) then
					Gui:Notify({Title = "Mount", Content = type(result) == "string" and result or "Equip failed", Duration = 3})
				end
			end)
		end,
	})

	local moveTab = Window:CreateTab("Teleport", 10723434711)
	tabs.Teleport = moveTab
	moveTab:CreateSection({Name = "Movement", Description = "Every movement job uses the selected method."})
	moveTab:CreateDropdown({
		Name = "Movement Method",
		Description = "Teleport is instant, Tween glides, Click To Move walks with Humanoid:MoveTo.",
		Options = {"Teleport", "Tween", "Click To Move"},
		CurrentOption = "Teleport",
		Flag = "EGGF_MoveMethod",
		Callback = function(option)
			if type(option) == "string" then
				state.movementMethod = option
			end
		end,
	})
	moveTab:CreateToggle({
		Name = "Click Destination",
		Description = "When on, the next screen click or tap sets a destination. Off by default so game clicks are never hijacked.",
		Flag = "EGGF_ClickDestination",
		CurrentValue = false,
		Callback = function(value)
			state.clickDestination = value
			if not value then
				removeJobs("ManualClick")
				hideMarker()
			end
		end,
	})
	moveTab:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Shows a small marker at the active destination.",
		Flag = "EGGF_ShowMarker",
		CurrentValue = true,
		Callback = function(value)
			state.showMarker = value
			if not value then
				hideMarker()
			end
		end,
	})
	moveTab:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Click To Move follows pathfinding waypoints. Does not affect Teleport or Tween.",
		Flag = "EGGF_UsePathfinding",
		CurrentValue = false,
		Callback = function(value)
			state.usePathfinding = value
		end,
	})
	moveTab:CreateToggle({
		Name = "Return To Origin",
		Description = "After all queued jobs finish, goes back to where the first job started. Skipped after manual clicks and travel.",
		Flag = "EGGF_ReturnOrigin",
		CurrentValue = false,
		Callback = function(value)
			state.returnToOrigin = value
		end,
	})
	moveTab:CreateSlider({
		Name = "Tween Speed",
		Description = "Studs per second used by Tween.",
		Range = {16, 400},
		Increment = 1,
		CurrentValue = 80,
		Suffix = " studs/s",
		Flag = "EGGF_TweenSpeed",
		Callback = function(value)
			state.tweenSpeed = value
		end,
	})
	moveTab:CreateSlider({
		Name = "Arrival Distance",
		Description = "How close counts as arrived. Keep below the 10 stud prompt distance.",
		Range = {1, 9},
		Increment = 1,
		CurrentValue = 5,
		Suffix = " studs",
		Flag = "EGGF_ArrivalDistance",
		Callback = function(value)
			state.arrivalDistance = value
		end,
	})
	moveTab:CreateSlider({
		Name = "Move Timeout",
		Description = "Seconds before a movement attempt gives up.",
		Range = {3, 60},
		Increment = 1,
		CurrentValue = 15,
		Suffix = "s",
		Flag = "EGGF_MoveTimeout",
		Callback = function(value)
			state.moveTimeout = value
		end,
	})
	moveTab:CreateSection({Name = "Targets", Description = "One shot moves and server travel."})
	local targetOptions = {"My Plot", "Mount Shop"}
	for index in ipairs(GameData.Trees.Zones) do
		table.insert(targetOptions, "Trees Zone " .. index)
	end
	moveTab:CreateDropdown({
		Name = "Selected Target",
		Description = "Destination used by Move To Selected.",
		Options = targetOptions,
		CurrentOption = "My Plot",
		Flag = "EGGF_TeleportTarget",
		Callback = function(option)
			if type(option) == "string" then
				state.teleportTarget = option
			end
		end,
	})
	moveTab:CreateButton({
		Name = "Move To Selected",
		Description = "Moves to the selected target with the selected method.",
		Interact = "Move",
		Callback = function()
			local position = teleportTargetPosition(state.teleportTarget)
			if not position then
				notifyEvery("noTarget", "Target not found in the workspace", 3)
				return
			end
			removeJobs("MoveSelected")
			submitMove("MoveSelected", position, JobPriority.MoveSelected, false)
		end,
	})
	moveTab:CreateButton({
		Name = "Cancel Movement",
		Description = "Cancels the manual click job and the manual move only.",
		Interact = "Cancel",
		Callback = function()
			removeJobs("ManualClick")
			removeJobs("MoveSelected")
			hideMarker()
		end,
	})
	moveTab:CreateButton({
		Name = "Travel To Base",
		Description = "Uses the game travel request to go to your base.",
		Interact = "Travel",
		Callback = function()
			submitTravel("Base")
		end,
	})
	moveTab:CreateButton({
		Name = "Travel To Trees",
		Description = "Uses the game travel request to go to the tree area.",
		Interact = "Travel",
		Callback = function()
			submitTravel("Trees")
		end,
	})

	local utilsTab = Window:CreateTab("Utils", 10723407389)
	tabs.Utils = utilsTab
	utilsTab:CreateSection({Name = "Utilities", Description = "General switches."})
	registerToggle(utilsTab:CreateToggle({
		Name = "Anti AFK",
		Description = "Sends a virtual click when Roblox reports the player idle.",
		Flag = "EGGF_AntiAfk",
		CurrentValue = false,
		Callback = function(value)
			state.antiAfk = value
		end,
	}))
	utilsTab:CreateSlider({
		Name = "Walk Speed Value",
		Description = "Walk speed applied while the walk speed toggle is on.",
		Range = {16, 120},
		Increment = 1,
		CurrentValue = 24,
		Flag = "EGGF_WalkSpeedValue",
		Callback = function(value)
			state.walkSpeed = value
			if state.walkSpeedEnabled then
				registerCharacterValue("WalkSpeedFeature", "WalkSpeed", value)
			end
		end,
	})
	registerToggle(utilsTab:CreateToggle({
		Name = "Walk Speed",
		Description = "Registers the walk speed value with the shared character controller.",
		Flag = "EGGF_WalkSpeed",
		CurrentValue = false,
		Callback = function(value)
			state.walkSpeedEnabled = value
			if value then
				registerCharacterValue("WalkSpeedFeature", "WalkSpeed", state.walkSpeed)
			else
				clearRegistrations("WalkSpeedFeature")
			end
		end,
	}))
	utilsTab:CreateButton({
		Name = "Stop All Automation",
		Description = "Turns off every automation toggle, clears queued jobs and releases character changes.",
		Interact = "Stop",
		Callback = function()
			stopAll()
		end,
	})

	local experimentalTab = Window:CreateTab("Experimental", 10723407389)
	tabs.Experimental = experimentalTab
	experimentalTab:CreateSection({Name = "Unverified", Description = "No verified remote exists in the provided files for these actions."})
	registerToggle(experimentalTab:CreateToggle({
		Name = "Auto Feed Egg",
		Description = "Unverified: feeding appears to use a proximity prompt, no remote was found. Notify only.",
		Flag = "EGGF_AutoFeed",
		CurrentValue = false,
		Callback = function(value)
			if value then
				notifyEvery("feedUnverified", "Unverified: needs more data", 5)
			end
		end,
	}))
	registerToggle(experimentalTab:CreateToggle({
		Name = "Auto Sell Pets",
		Description = "Unverified: the sell remote is not in the spy log. Notify only.",
		Flag = "EGGF_AutoSell",
		CurrentValue = false,
		Callback = function(value)
			if value then
				notifyEvery("sellUnverified", "Unverified: needs more data", 5)
			end
		end,
	}))
	registerToggle(experimentalTab:CreateToggle({
		Name = "Auto Take Pets",
		Description = "Unverified: effect of the take pet request on income is not confirmed. Notify only.",
		Flag = "EGGF_AutoTakePets",
		CurrentValue = false,
		Callback = function(value)
			if value then
				notifyEvery("takeUnverified", "Unverified: needs more data", 5)
			end
		end,
	}))

	return {Tabs = tabs, Unload = unload}
end

return Framework