local Framework = {}

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local player = Players.LocalPlayer

	local GameData = {}
	GameData.Foods = {{key="Carrot",name="Carrot",price=0,luck=1,rarity=1},{key="Apple",name="Apple",price=100,luck=1.2,rarity=1},{key="Banana",name="Banana",price=1200,luck=1.4,rarity=1},{key="Toast",name="Toast",price=4000,luck=1.6,rarity=1},{key="Croissant",name="Croissant",price=7000,luck=1.8,rarity=2},{key="Chocolate",name="Chocolate",price=15000,luck=2.1,rarity=2},{key="Mushroom",name="Mushroom",price=25000000,luck=2.4,rarity=2},{key="Bacon",name="Bacon",price=160000000,luck=2.7,rarity=2},{key="Burger",name="Burger",price=75000000000,luck=3.1,rarity=3},{key="Shank",name="Shank",price=560000000000,luck=3.5,rarity=3},{key="Fillet",name="Fillet",price=22000000000000,luck=4,rarity=3},{key="Steak",name="Steak",price=220000000000000,luck=4.6,rarity=3},{key="RoyalSteak",name="Royal Steak",price=1.1e16,luck=5.3,rarity=3},{key="GoldenApple",name="Golden Apple",price=1.5e18,luck=6,rarity=4},{key="CrystalMelon",name="Crystal Melon",price=2.5e19,luck=7,rarity=4},{key="EmberBacon",name="Ember Bacon",price=7.9e20,luck=8,rarity=4},{key="LavaSteak",name="Lava Steak",price=1.2e22,luck=9,rarity=4},{key="ElderStrawberry",name="Elder Strawberry",price=2.2e24,luck=10,rarity=5},{key="PhoenixFillet",name="Phoenix Fillet",price=1.1e25,luck=11,rarity=5},{key="StarJelly",name="Star Jelly",price=1e27,luck=12,rarity=5},{key="DragonsApple",name="Dragon's Apple",price=1.1e28,luck=13,rarity=5},{key="StarlightDonut",name="Starlight Donut",price=1.9e30,luck=14,rarity=5},{key="Glowshroom",name="Glowshroom",price=5.3e31,luck=15,rarity=6},{key="SundaeTower",name="Sundae Tower",price=2.6e33,luck=16,rarity=6},{key="GoldenCorn",name="Golden Corn",price=1.9e35,luck=17,rarity=6},{key="RoastTurkey",name="Roast Turkey",price=2.3e36,luck=18,rarity=6},{key="CaramelApple",name="Caramel Apple",price=3.5e38,luck=19,rarity=7},{key="CandyCorn",name="Candy Corn",price=5e39,luck=20,rarity=7},{key="HotCider",name="Hot Cider",price=5.5e41,luck=21,rarity=7},{key="GoldenPumpkin",name="Golden Pumpkin",price=2.8e42,luck=22,rarity=7},{key="GhostChowder",name="Ghost Chowder",price=1.4e44,luck=23,rarity=7},{key="CalamariRings",name="Calamari Rings",price=1.2e45,luck=25,rarity=8},{key="PhantomLobster",name="Phantom Lobster",price=1.3e47,luck=26,rarity=8},{key="ToxicDonut",name="Toxic Donut",price=1.1e48,luck=28,rarity=8},{key="MutantMelon",name="Mutant Melon",price=2e50,luck=30,rarity=8}}
	GameData.OldFoodPrice = {Carrot=0,Apple=100,Banana=300,BreadRoll=41000,Orange=140000000,Pear=240000000,Cheese=2100000000,BreadLoaf=120000000000000,Watermelon=1.1e18,Croissant=1.4e21,Chocolate=2.8e23,Mushroom=1.6e24,Bacon=1.2e26,Burger=6.4e28,Drumstick=2.1e29,Fillet=3.9e31,Steak=5.3e33,RoyalSteak=1.2e35,GoldenApple=1.5e36,GoldApple=1.5e36,CrystalMelon=1.1e38,EmberBacon=5.7e38,LavaSteak=6.1e40,ElderStrawberry=7.7e41,PhoenixFillet=2.9e42}
	GameData.RenamedFood = {GoldApple="GoldenApple"}
	GameData.Slots = {10,12,14,16,18,20,22}
	GameData.ExpandPrice = {500,39000000,66000000000,4.5e16,3.5e22,1.4e28}
	GameData.Economy = {FREE_FOOD="Carrot",FOOD_V=2,SELL_SECONDS=25,TRAIN_CLICK=0.3,TRAIN_AUTO=0.6,PUNCH_XP=2,TUTORIAL_TRAIN_MULT=3,STARTER_FULL_BIOME=3,STARTER_FADE_STRENGTH=1150,PUNCHES_NEW=1.5,MAX_PUNCHES=20,TRAIN_START_GROW=0.0454,PUNCHES_LATE={[11]=1.3,[12]=0.95,[13]=0.81,[14]=0.61,[15]=0.42,[16]=0.66,[17]=0.68,[18]=0.59},TRAIN_END_PUNCHES=5,BAG_STEP=8,BAG_MAX=35,INDEX_MONEY_SECONDS=600,INDEX_LEVELS=1,LUCK_CAP=90,ECON_V=5,BIG_UPDATE_V=2,RESET_GIFT_LUCKY=3}
	GameData.Biomes = {{key="NewYork",name="New York"},{key="Gotham",name="Gotham"},{key="Joker",name="Joker Carnival"},{key="Amazon",name="Amazon Island"},{key="Jungle",name="Wakanda Jungle"},{key="Atlantis",name="Atlantis"},{key="Ice",name="Ice Fortress"},{key="Asgard",name="Asgard"},{key="Space",name="Cosmic Station"},{key="Avengers",name="Avengers Tower"},{key="Multiverse",name="Multiverse"},{key="XMansion",name="X-Mansion"},{key="Titans",name="Titans Tower"},{key="SpeedForce",name="Speed Force"},{key="NegativeZone",name="Negative Zone"},{key="Infinity",name="Infinity Throne"},{key="Doomstadt",name="Doomstadt"},{key="Doomwood",name="Doomwood Forest"}}
	GameData.BiomeStrength = {10,150,550,1150,2000,2850,3650,6650,8975,14175,21675,35300,57800,97350,170700,312000,424500,560850,788000}
	GameData.Gain = {5,5,5,5,5,5,5,5,7,8,9,10,12,14,16,18,20,25}
	GameData.Throw = {TOP=64,EDGE=40,HALF=44,FREE=22,BIOME_LEN=192,OLD_LEN=96,STEP=4,FLOOR0=52,SEG_LEN=96,STAGES=3,STRENGTH_START=10,STRENGTH_OVER=330000,COOLDOWN=2.5,METER_SPEED=0.7,PERFECT=0.92,PERFECT_BONUS=1.2,GOOD_POWER=0.9,METER_SPREAD=0.125,GOAL_PERFECT_FROM=4,OLD_GAIN=5,OLD_MAX=9000,ZONE={xMax=47,zMin=31,zMax=40.5}}
	GameData.BiomeSegments = {2,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10}
	GameData.LegacyLevels = {V15_LEVELS={28,80,120,170,170,80,200,155,260,375,545,750,1130,1630,2355,1500,1515,2065},V15_GAIN={5,5,5,5,5,10,15,15,20,20,25,30,35,45,60,75,90,110},V13_LEVELS={28,40,60,85,85,80,200,155,260,375,545,750,1130,1630,2355,1500,1515,2065},V13_GAIN={5,10,10,10,10,10,15,15,20,20,25,30,35,45,60,75,90,110},OLD_STRENGTH_AT={10,150,320,530,650,825,1030,1230,1480,1730,2030,2380,2730,3230,4030,5130,6530}}
	GameData.Rarity = {{key="Common",name="Common",mult=1,weight=60},{key="Uncommon",name="Uncommon",mult=2.5,weight=25},{key="Rare",name="Rare",mult=6,weight=10},{key="Epic",name="Epic",mult=15,weight=4},{key="Legendary",name="Legendary",mult=40,weight=1},{key="Mythic",name="Mythic",mult=100,weight=0.25},{key="Secret",name="Secret",mult=250,weight=0.06},{key="Divine",name="Divine",mult=600,weight=0.015},{key="Celestial",name="Celestial",mult=1500,weight=0.004},{key="Eternal",name="Eternal",mult=3600,weight=0.001},{key="Cosmic",name="Cosmic",mult=9000,weight=0.00025},{key="Supreme",name="Supreme",mult=22000,weight=0.00006},{key="Sovereign",name="Sovereign",mult=55000,weight=0.000015},{key="Omega",name="Omega",mult=135000,weight=3.8e-6},{key="Primordial",name="Primordial",mult=330000,weight=1e-6}}
	GameData.RarityOrder = {"Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret","Divine","Celestial","Eternal","Cosmic","Supreme","Sovereign","Omega","Primordial"}
	GameData.Heroes = {NewYork={["Shocker"]=1,["Rhino"]=1,["Vulture"]=1,["Black Cat"]=2,["Green Goblin"]=2,["Daredevil"]=2,["Spider-Man"]=3,["Venom"]=4},Gotham={["Penguin"]=1,["Riddler"]=1,["Robin"]=2,["Catwoman"]=2,["Two-Face"]=2,["Nightwing"]=3,["Bane"]=3,["Batman"]=4},Joker={["Mad Hatter"]=1,["Killer Croc"]=2,["Clayface"]=2,["Deadshot"]=2,["Harley Quinn"]=3,["Scarecrow"]=3,["Joker"]=4,["The Batman Who Laughs"]=4},Amazon={["Steve Trevor"]=2,["Artemis"]=2,["Nubia"]=2,["Wonder Girl"]=3,["Cheetah"]=3,["Hippolyta"]=4,["Ares"]=4,["Wonder Woman"]=5},Jungle={["Okoye"]=2,["Nakia"]=2,["Klaue"]=3,["M'Baku"]=3,["Shuri"]=4,["White Wolf"]=4,["Killmonger"]=5,["Black Panther"]=5},Atlantis={["Aqualad"]=2,["Black Manta"]=3,["Ocean Master"]=3,["King Shark"]=4,["Tiger Shark"]=4,["Mera"]=5,["Aquaman"]=5,["Namor"]=6},Ice={["Krypto"]=3,["Bizarro"]=3,["Supergirl"]=4,["Superboy"]=4,["Lex Luthor"]=5,["General Zod"]=5,["Superman"]=6,["Doomsday"]=6},Asgard={["Valkyrie"]=3,["Heimdall"]=4,["Sif"]=4,["Loki"]=5,["Thor"]=5,["Hela"]=6,["Odin"]=6,["Surtur"]=7},Space={["Rocket"]=4,["Groot"]=4,["Star-Lord"]=5,["Gamora"]=5,["Captain Marvel"]=6,["Silver Surfer"]=6,["Green Lantern"]=7,["Adam Warlock"]=7},Avengers={["Hawkeye"]=4,["Black Widow"]=5,["Captain America"]=5,["Iron Man"]=6,["Hulk"]=6,["Scarlet Witch"]=7,["Ultron"]=7,["Thanos"]=8},Multiverse={["Deadpool"]=5,["Wolverine"]=5,["Doctor Strange"]=6,["Magneto"]=6,["Darkseid"]=7,["Dormammu"]=7,["Galactus"]=8,["Dark Phoenix"]=8},XMansion={["Iceman"]=6,["Beast"]=6,["Rogue"]=7,["Gambit"]=7,["Storm"]=8,["Cyclops"]=8,["Professor X"]=9,["Apocalypse"]=9},Titans={["Beast Boy"]=7,["Blue Beetle"]=7,["Starfire"]=8,["Cyborg"]=8,["Raven"]=9,["Deathstroke"]=9,["Trigon"]=10,["Black Adam"]=10},SpeedForce={["Kid Flash"]=8,["Reverse-Flash"]=8,["Zoom"]=9,["Martian Manhunter"]=9,["The Flash"]=10,["Shazam"]=10,["Doctor Fate"]=11,["Doctor Manhattan"]=11},NegativeZone={["Human Torch"]=9,["The Thing"]=9,["Invisible Woman"]=10,["Mister Fantastic"]=10,["Doctor Doom"]=11,["Kang"]=11,["Ego"]=12,["Knull"]=12},Infinity={["Mephisto"]=10,["Gorr"]=10,["Anti-Monitor"]=11,["Arishem"]=11,["The Beyonder"]=12,["Eternity"]=12,["Living Tribunal"]=13,["One Above All"]=13},Doomstadt={["Doombot"]=11,["Boris"]=11,["Sentinel"]=12,["Kristoff Vernard"]=12,["Dreadknight"]=13,["Master Mold"]=13,["Doombot Titan"]=14,["Molecule Man"]=14},Doomwood={["Amber Witch"]=12,["Violet Witch"]=12,["Verdant Witch"]=13,["Abomination"]=13,["Crimson Witch"]=14,["Maestro"]=14,["Masked Sorcerer"]=15,["Void"]=15},Doom={["Doom 2099"]=6,["Infamous Iron Man"]=7,["Juggernaut Doom"]=8,["Sorcerer Supreme Doom"]=9,["Doomactus"]=10,["God Emperor Doom"]=11},Limited={["Doomsday Doom"]=15}}
	GameData.BaseIncome = {3,590,120000,23000000,4400000000,870000000000,170000000000000,3.3e16,6.5e18,1.3e21,2.5e23,4.9e25,9.6e27,1.9e30,3.7e32,7.2e34,1.4e37,2.7e39}
	GameData.EggSets = {{key="Doom",name="Doom Egg",egg="Doom",k=15},{key="Limited",name="Limited",k=18}}
	GameData.LuckPull = {0,0.5,1,1.5,2,2.5,3,3.5,4,4.5,5,5.5,6,6.5,7}
	GameData.StagePull = {{1,0.35,0.15,0.08,0.05},{0.3,3,0.8,0.4,0.3},{0.08,0.6,6,6,2.5}}
	GameData.Sizes = {{name="Normal",scale=1,weight=80},{name="BIG",scale=1.5,weight=15},{name="BIG",scale=2.25,weight=3.5},{name="Huge",scale=3.375,weight=0.975},{name="Huge",scale=5.0625,weight=0.315},{name="Huge",scale=7.59375,weight=0.126},{name="TITANIC",scale=11.390625,weight=0.0504},{name="Monstrous",scale=17.0859375,weight=0.02016},{name="Cosmic",scale=25.62890625,weight=0.008064},{name="INFINITE",scale=38.443359375,weight=0.005376,open=true}}
	GameData.Mutations = {{key="Gold",weight=13,mult=1.5},{key="Diamond",weight=4,mult=3},{key="Emerald",weight=2,mult=5},{key="Ruby",weight=1,mult=10},{key="Rainbow",weight=0.5,mult=20},{key="Doom",weight=0.1,mult=50,untilT=1798174800}}
	GameData.SizeRules = {SIZE_INCOME_EXP=1.8,SIZE_SPREAD=0.1,SIZE_MAX=100,SIZE_LUCK_STEP=0.2}
	GameData.BagPrices = {[0]=0,1200,2500,6000,15000,29000000,140000000,32000000000,68000000000,8600000000000,500000000000000,9500000000000000,2e16,7.2e18,3.3e19,1.2e21,2.1e22,2.7e24,1.8e25,1.2e27,1.7e28,1.9e30,4.8e31,1.1e33,6.4e34,1.1e36,1.1e37,1.1e39,3.4e40,6e41,6.7e42,1e44,2.2e45,7.8e46,1.5e48,1.3e50}
	GameData.BagRules = {MAX=35,FIRST_PRICE=25,PRICE_SECONDS={1500,8000},MULT_BASE=8}
	GameData.BagFrames = {{"Steel Girder","steel"},{"Gothic Arch","gothic"},{"Big Top","circus"},{"Marble Temple","marble"},{"Vibranium Totem","totem"},{"Coral Gate","coral"},{"Ice Pillars","ice"},{"Golden Hall","gold"},{"Space Pylon","space"},{"Tower Rig","tech"},{"Portal Frame","portal"},{"Mansion Gate","steel"},{"Titan Rig","tech"},{"Lightning Frame","space"},{"Zone Portal","portal"},{"Infinity Throne","gold"},{"Latverian Gate","gothic"},{"Doomwood Arch","totem"}}
	GameData.Products = {Egg50={kind="egg",count=50,price=1799,was=2450,id=3732922114,giftId=0},Egg10={kind="egg",count=10,price=399,id=3732921863,giftId=0},Egg3={kind="egg",count=3,price=129,id=3732921829,giftId=0},Egg1={kind="egg",count=1,price=49,id=3732921779,giftId=0},DoomEgg1={kind="doomEgg",count=1,price=49,id=3749633141,giftId=0},DoomEgg3={kind="doomEgg",count=3,price=129,id=3749633440,giftId=0},DoomEgg10={kind="doomEgg",count=10,price=399,id=3749633460,giftId=0},DoomEgg50={kind="doomEgg",count=50,price=1799,id=3749633486,giftId=0},LimitedDoom={kind="limited",price=999,id=3749633496,giftId=0},StarterPack={kind="starter",price=19,luck=5,id=3733674903,giftId=0},ProPack={kind="pack",price=119,id=3743472596,giftId=0,flag="ProBought",luck=5},GodPack={kind="pack",price=389,id=3743472713,giftId=0,flag="GodBought",luck=10},ServerMoney={kind="serverBoost",price=99,seconds=900,id=3733674994,giftId=0},DailyPass={kind="dailyPass",price=99,id=3749611135,giftId=0},DailyMissed={kind="dailyMissed",price=27,id=3749611204,giftId=0},RainbowEgg1={kind="rainbowEgg",count=1,price=49,id=3732922164,giftId=0},RainbowEgg3={kind="rainbowEgg",count=3,price=129,id=3732922209,giftId=0},RainbowEgg10={kind="rainbowEgg",count=10,price=349,id=3749633512,giftId=0},HeroPack1={kind="heroPack",price=75,id=3749633538,giftId=0},HeroPack2={kind="heroPack",price=150,id=3749633551,giftId=0},HeroPack3={kind="heroPack",price=250,id=3749633565,giftId=0},HeroPack4={kind="heroPack",price=350,id=3749633588,giftId=0},HeroPack5={kind="heroPack",price=500,id=3749633616,giftId=0},Money2x={kind="pass",price=90,id=2094452979,giftId=0},Train2x={kind="pass",price=135,id=2092724989,giftId=0},AutoClick={kind="pass",price=79,id=2093870974,giftId=0},AutoClickOP={kind="pass",price=249,id=2093216959,giftId=0},LuckX3={kind="pass",luck=3,price=149,id=2120529719,giftId=0},BoostMoney={kind="boost",stat="Money",price=49,id=0,giftId=0},BoostStrength={kind="boost",stat="Strength",price=19,id=3732923622,giftId=0},BoostStr5={kind="boost",stat="Strength",seconds=300,price=9,id=3733674977,giftId=0},Cash1={kind="money",mult=1,price=9,id=3732923416,giftId=0},Cash2={kind="money",mult=6,price=39,id=3732923424,giftId=0},Cash3={kind="money",mult=12,price=69,id=3732923432,giftId=0},Cash4={kind="money",mult=36,price=179,id=3732923476,giftId=0},Str1={kind="strength",pct=0.005,price=9,id=3732923481,giftId=0},Str2={kind="strength",pct=0.018,price=29,id=3732923490,giftId=0},Str3={kind="strength",pct=0.055,price=79,id=3732923524,giftId=0},Luck1x={kind="luck",count=1,price=9,id=3732923532,giftId=0},Luck1={kind="luck",count=3,price=22,id=3732923537,giftId=0},Luck2={kind="luck",count=10,price=79,id=3732923569,giftId=0},Luck3={kind="luck",count=35,price=149,id=3732923579,giftId=0},Luck4={kind="luck",count=60,price=229,id=3732923585,giftId=0},Offline2x={kind="offline2x",price=19,id=3732923627,giftId=0}}
	GameData.TrainLadder = {ids={3733819606,3733819682,3733819690,3733819698,3733819704,3733819711,3733819717,3733819727},prices={9,18,27,36,45,54,576,1152},saleMax=6}
	GameData.Eggs = {Hero={name="Hero Egg",chance=89,mut=false,heroes={{name="Batman",chance=39},{name="Black Panther",chance=24},{name="Aquaman",chance=18},{name="Superman",chance=12},{name="Thor",chance=6.5},{name="Silver Surfer",chance=0.5}}},Golden={name="Golden Egg",chance=10,mutRolls=4,heroes={{name="Superman",chance=40,pct=350},{name="Thor",chance=35,pct=550},{name="Odin",chance=18,pct=900},{name="Silver Surfer",chance=7,pct=1200}}},Doom={name="Doom Egg",mutRolls=4,heroes={{name="Doom 2099",chance=39,pct=600},{name="Infamous Iron Man",chance=24,pct=700},{name="Juggernaut Doom",chance=18,pct=850},{name="Sorcerer Supreme Doom",chance=12,pct=1000},{name="Doomactus",chance=6.5,pct=1300},{name="God Emperor Doom",chance=0.5,pct=1500}}},Rainbow={name="Rainbow Egg",chance=1,mutRolls=8,mut="Rainbow",heroes={{name="Thor",chance=40,pct=550},{name="Odin",chance=40,pct=900},{name="Silver Surfer",chance=20,pct=1200}}},Diamond={name="Diamond Egg",mutRolls=5,heroes={{name="Superman",chance=25,pct=350},{name="Thor",chance=35,pct=550},{name="Odin",chance=28,pct=900},{name="Silver Surfer",chance=12,pct=1200}}},Emerald={name="Emerald Egg",mutRolls=6,heroes={{name="Thor",chance=35,pct=550},{name="Odin",chance=40,pct=900},{name="Silver Surfer",chance=25,pct=1200}}},Ruby={name="Ruby Egg",mutRolls=8,heroes={{name="Thor",chance=15,pct=550},{name="Odin",chance=40,pct=900},{name="Silver Surfer",chance=45,pct=1200}}}}
	GameData.WeekGoals = {{at=150,give={kind="lucky",n=2}},{at=600,give={kind="egg",egg="Doom",n=1}},{at=1500,give={kind="egg",egg="Doom",n=3}}}
	GameData.PackChests = {{at=2,give={kind="lucky",n=10}},{at=4,give={kind="egg",egg="Hero",n=1}},{at=5,give={kind="egg",egg="Hero",n=2}}}
	GameData.PlayGifts = {{min=1,kind="money",amount=500,name="$500"},{min=2,kind="strength",levels=1,name="+5 Strength"},{min=4,kind="money",amount=5000,name="$5K"},{min=6,kind="strength",levels=2,name="+10 Strength"},{min=8,kind="money",amount=50000,name="$50K"},{min=10,kind="strength",levels=3,name="+15 Strength"},{min=13,kind="money",amount=1000000,name="$1M"},{min=16,kind="strength",levels=4,name="+20 Strength"},{min=20,kind="money",amount=50000000,name="$50M"},{min=25,kind="luck",count=3,name="3 Lucky Throws"},{min=30,kind="money",amount=500000000,name="$500M"},{min=40,kind="strength",levels=7,name="+35 Strength"},{min=50,kind="money",amount=50000000000,name="$50B"},{min=60,kind="egg",count=1,name="Hero Egg"}}
	GameData.LoginRewards = {{items={{kind="luck",count=1}}},{items={{kind="boost",stat="Money",seconds=300,name="x2 Money (5 min)"}}},{items={{kind="strength",levels=2}}},{items={{kind="luck",count=2}}},{items={{kind="boost",stat="Strength",seconds=300,name="x2 Training (5 min)"}}},{items={{kind="boost",stat="Money",seconds=600,name="x2 Money (10 min)"}}},{jackpot=true,items={{kind="egg",count=1},{kind="luck",count=3}}}}
	GameData.PenSkins = {{key="Normal",name="Default"},{key="Superhero",name="Superhero Pen",own="DailyPen",get="DailyRewards"},{key="Doom",name="Doom Pen",own="DoomPen",get="ShopLimited"}}
	GameData.Limited = {key="LimitedDoom",hero="Doomsday Doom",stock=250,pct=2000,size=1,pen="Doom"}
	GameData.ShopOrders = {EGG_ORDER={"Hero","Golden","Rainbow"},EGG_BUY_ORDER={"Egg50","Egg10","Egg3","Egg1"},DOOM_BUY_ORDER={"DoomEgg1","DoomEgg3","DoomEgg10","DoomEgg50"},RAINBOW_ORDER={"RainbowEgg1","RainbowEgg3","RainbowEgg10"},PASS_ORDER={"Money2x","Train2x","AutoClick","AutoClickOP","LuckX3"},BOOST_ORDER={"BoostMoney","BoostStrength"},MONEY_ORDER={"Cash1","Cash2","Cash3","Cash4"},STRENGTH_ORDER={"Str1","Str2","Str3"},LUCK_ORDER={"Luck1","Luck2"},LUCK_SHOP_ORDER={"Luck1x","Luck1","Luck2"},PACK_ORDER={"StarterPack"}}
	GameData.ProductRules = {GROUP_ID=667989920,FREE_HERO="Nightwing",BOOST_SECONDS=900,HATCH_SECONDS=10,PEN_EGGS=10,WEEK=604800,PACK_LENGTH=5,STARTER_SECONDS=600,PACK_SECONDS=600,STARTER_RETURNING_DELAY=90,MONEY_SHARE=0.15,MONEY_MIN=500,PLAY_GIFTS_VERSION=4,FRIEND_BONUS=0.1,SUPPORTER_STEP=50,SUPPORTER_REWARD=1,TRAIN_SALE_MAX=6,DOOM_FIXED={name="Juggernaut Doom",pct=850}}
	GameData.DailyCalendar = {DAY=86400,LEN=14,START=1797915600,ROUND_BASE=100,PASS="DailyPass",MISSED="DailyMissed",DAYS={{free="Lucky Throws x2",pass="Lucky Throws x5"},{free="x2 Money 300s",pass="x2 Money 900s"},{free="Cash x1",pass="Hero Egg x1"},{free="x2 Training 300s",pass="x2 Training 900s"},{free="Lucky Throws x2",pass="Cash x3"},{free="Strength levels 2",pass="Lucky Throws x5"},{free="Hero Egg x1",pass="Golden Egg x1"},{free="Lucky Throws x2",pass="Hero Egg x1"},{free="x2 Money 600s",pass="x2 Money 900s"},{free="Cash x1",pass="Doom Egg x1"},{free="x2 Training 600s",pass="x2 Training 900s"},{free="Lucky Throws x3",pass="Cash x3"},{free="Strength levels 3",pass="Strength levels 5"},{free="Rainbow Egg x1",pass="Superhero Pen + Rainbow Egg x1"}},PEN_ALT={free="Rainbow Egg x1",pass="Rainbow Egg x2"}}
	GameData.Doomsday = {DAY=86400,END=1797570000,START=1796965200,CLOSE=1797915600,DOORS={"Lucky Throws x3","x2 Money 300s","x2 Training 300s","Hero Egg x1","Lucky Throws x3","x2 Money 600s","Strength levels 2","Doom Egg x1"}}
	GameData.LikeCodes = {LIVE_UNIVERSE=10776926519,REWARD=1,FIRST={250,500,1000,2500,5000,10000,20000,30000,40000,50000},STEP=10000}
	GameData.EggOffers = {Doom={egg="Doom",leavesAt=1798174800,row="doomegg"},Rainbow={egg="Rainbow",item="RainbowEgg1",row="rainbowegg"},PROMPT_RANGE=12,CLICK_RANGE=70}
	GameData.PowerTypes = {web="Web Swing",goo="Symbiote Goo",rocket="Rocket Boost",energy="Lightning Strike",smash="Ground Smash",spin="Warrior Spin",claws="Claw Slash",trick="Trick Shot",blaster="Blaster Shot",flight="Super Flight",fire="Fire Blast",water="Tidal Wave",magic="Mystic Orb",laser="Laser Eyes",speed="Speed Force",bat="Dark Knight",roots="Root Catapult",hammer="Mjolnir",shield="Shield Throw",construct="Lantern Construct"}
	GameData.PowerHeroes = {web={"Spider-Man","Black Cat","Daredevil"},goo={"Venom","Knull","Clayface"},rocket={"Iron Man","Infamous Iron Man","Ultron","Rocket","Blue Beetle","Green Goblin","Lex Luthor"},energy={"Storm","Shazam","Black Adam","Shocker"},bat={"Batman"},roots={"Groot"},hammer={"Thor"},shield={"Captain America"},construct={"Green Lantern"},smash={"Hulk","Rhino","Bane","Killer Croc","Ares","M'Baku","Superboy","Doomsday","Tiger Shark","King Shark","The Thing","Apocalypse","Bizarro","Beast","Juggernaut Doom"},spin={"Harley Quinn","Artemis","Nubia","Hippolyta","Wonder Woman","Okoye","Killmonger","Valkyrie","Sif","Gamora","Deadpool","Robin","Nightwing","Black Widow","Nakia","Deathstroke","Gorr"},claws={"Wolverine","Black Panther","Cheetah","Catwoman","White Wolf"},trick={"Joker","Riddler","Two-Face","Penguin","Mad Hatter","The Batman Who Laughs","Scarecrow","Mephisto","Mister Fantastic"},blaster={"Deadshot","Klaue","Star-Lord","Kang","Gambit","Hawkeye","Steve Trevor","Shuri","Cyborg","Doom 2099"},flight={"Superman","Supergirl","Captain Marvel","Silver Surfer","Adam Warlock","Starfire","Wonder Girl","Vulture","Rogue","Martian Manhunter","One Above All","Krypto","Beast Boy"},fire={"Human Torch","Dark Phoenix","Dormammu","Trigon","Surtur"},water={"Aquaman","Mera","Aqualad","Ocean Master","Namor","Iceman"},magic={"Doctor Strange","Scarlet Witch","Loki","Hela","Odin","Raven","Professor X","Doctor Fate","Doctor Doom","Invisible Woman","Magneto","Doctor Manhattan","Galactus","Arishem","Ego","The Beyonder","Living Tribunal","Eternity","Thanos","Heimdall","Sorcerer Supreme Doom","Doomactus","God Emperor Doom","Doomsday Doom"},laser={"Cyclops","General Zod","Darkseid","Black Manta","Anti-Monitor"},speed={"The Flash","Kid Flash","Zoom","Reverse-Flash"}}
	GameData.Trails = {{key="NewYork",name="Web Trail",kind="XP",pct=0.5},{key="Gotham",name="Bat Trail",kind="XP",pct=0.5},{key="Joker",name="Chaos Trail",kind="XP",pct=1},{key="Amazon",name="Amazon Trail",kind="Cash",pct=0.75},{key="Jungle",name="Vibranium Trail",kind="XP",pct=1.5},{key="Atlantis",name="Tide Trail",kind="Cash",pct=1},{key="Ice",name="Frost Trail",kind="XP",pct=2},{key="Asgard",name="Thunder Trail",kind="Cash",pct=1.25},{key="Space",name="Cosmic Trail",kind="XP",pct=2.5},{key="Avengers",name="Avengers Trail",kind="Cash",pct=1.5},{key="Multiverse",name="Multiverse Trail",kind="XP",pct=3,rainbow=true},{key="XMansion",name="Mutant Trail",kind="Cash",pct=1.75},{key="Titans",name="Starbolt Trail",kind="XP",pct=3.5},{key="SpeedForce",name="Lightning Trail",kind="Cash",pct=2},{key="NegativeZone",name="Zone Trail",kind="XP",pct=4},{key="Infinity",name="Infinity Trail",kind="Cash",pct=2.5,rainbow=true},{key="Doomstadt",name="Doom Trail",kind="XP",pct=4.5},{key="Doomwood",name="Witch Trail",kind="Cash",pct=3}}
	GameData.Attributes = {"Money","Earned","Income","Strength","TrainLevel","TrainXP","TrainCarry","TrainSpot","TrainBoostUntil","TrainTier","Punch","BagLevel","HasBag","Food","BestLuck","CaughtTotal","FarBiome","ReachBiome","PlotId","PlayDay","PlayStart","WeekNo","DailyMask","DailyRound","DailyPass","DailyReady","DailyDay","Tutorial","HudMode","HeroRev","PowerGift","CashPile","FreeHeroClaimed","LuckyThrows","StrengthPick","DoomDoors","Pref_AutoClick","Pref_Power","Pref_Trail","Pref_Hotbar"}
	GameData.Paths = {Map="HeroMap",Plots="HeroMap.Plots",SellPad="HeroMap.Stands.Sell.Pad",StallPad="OwnOnly.StallPad",BagModel="Bag",PenHeroes="Heroes",PenEggs="Eggs",PlotTraining="Training",PlotOrigin="Origin",PlotDepth="Depth",PlotSlots="Slots",PlotOwner="OwnerId",Remotes="HeroRemotes"}
	GameData.Inferred = {
		MapBounds = {minX = -600, maxX = 600, minY = -150, maxY = 400, minZ = -600, maxZ = 40000},
		PenPlacement = {halfWidth = 18, margin = 4, defaultDepth = 48},
		TrainOffsetZ = 3.2,
		BoostRepeatSeconds = 9
	}

	GameData.Formulas = {
		bagPrice = function(level)
			return GameData.BagPrices[level + 1]
		end,
		expandPrice = function(slots)
			local index = table.find(GameData.Slots, slots)
			return index and GameData.ExpandPrice[index] or nil
		end,
		biomeStart = function(index, long)
			local position = GameData.Throw.EDGE
			for i = 1, index - 1 do
				position = position + ((long and GameData.BiomeSegments[i]) or 2) * GameData.Throw.SEG_LEN
			end
			return position
		end,
		floorY = function(index)
			return GameData.Throw.FLOOR0 - GameData.Throw.STEP * (index - 1)
		end,
		likeGoal = function(index)
			local first = GameData.LikeCodes.FIRST
			if index <= #first then
				return first[index]
			end
			return first[#first] + (index - #first) * GameData.LikeCodes.STEP
		end,
		codeName = function(goal)
			if goal >= 1000000 then
				return (string.format("%.1f", goal / 1000000):gsub("%.0$", "")) .. "MLikes"
			elseif goal >= 1000 then
				return (string.format("%.1f", goal / 1000):gsub("%.0$", "")) .. "KLikes"
			end
			return tostring(goal) .. "Likes"
		end,
		maskOpened = function(mask, day)
			return bit32.band(math.floor(tonumber(mask) or 0), bit32.lshift(1, day - 1)) ~= 0
		end
	}

	local function signature(path, kind, params, minInterval, status)
		return {path = path, kind = kind, params = params, minInterval = minInterval, status = status or "verified"}
	end

	local function param(name, kind, values)
		return {name = name, type = kind, values = values}
	end

	local RemoteSchema = {
		Throw = signature("HeroRemotes.Throw", "RemoteFunction", {param("power", "number", "0..1"), param("strengthPick", "number?"), param("lucky", "boolean")}, 2.5),
		Place = signature("HeroRemotes.Place", "RemoteFunction", {param("tool", "Instance"), param("position", "Vector3")}, 0.6),
		Heroes = signature("HeroRemotes.Heroes", "RemoteFunction", {param("action", "string", {"list", "equip", "unequip", "best"}), param("heroId", "string?")}, 1),
		Shop = signature("HeroRemotes.Shop", "RemoteFunction", {param("action", "string", {"buy", "select", "sellList", "expand"}), param("target", "any"), param("amount", "number?")}, 0.5),
		BagBuy = signature("HeroRemotes.BagBuy", "RemoteEvent", {}, 0.6),
		TrainStop = signature("HeroRemotes.TrainStop", "RemoteEvent", {}, 0.4),
		TrainBoost = signature("HeroRemotes.TrainBoost", "RemoteEvent", {}, 9),
		Pref = signature("HeroRemotes.Pref", "RemoteEvent", {param("key", "string"), param("value", "string|number")}, 0.5),
		ClaimPlay = signature("HeroRemotes.ClaimPlay", "RemoteFunction", {param("index", "number", "1..14")}, 1),
		ClaimDaily = signature("HeroRemotes.ClaimDaily", "RemoteFunction", {}, 1),
		ClaimFree = signature("HeroRemotes.ClaimFree", "RemoteFunction", {}, 2),
		CashClaim = signature("HeroRemotes.CashClaim", "RemoteEvent", {}, 2),
		ClaimIndex = signature("HeroRemotes.ClaimIndex", "RemoteFunction", {param("biomeKey", "string")}, 1),
		OpenDailyDay = signature("HeroRemotes.OpenDailyDay", "RemoteFunction", {param("day", "number", "1..14")}, 2),
		OpenDoomDoor = signature("HeroRemotes.OpenDoomDoor", "RemoteFunction", {param("door", "number", "1..8")}, 2),
		RedeemCode = signature("HeroRemotes.RedeemCode", "RemoteFunction", {param("code", "string")}, 2),
		ShopWeek = signature("HeroRemotes.ShopWeek", "RemoteFunction", {param("action", "string", {"week", "packFree"}), param("index", "number?", "1..3")}, 1),
		PowerGiftTake = signature("HeroRemotes.PowerGiftTake", "RemoteEvent", {}, 2),
		Notice = signature("HeroRemotes.Notice", "RemoteEvent", {param("text", "string"), param("kind", "string"), param("extra", "string?")}, 0.1)
	}

	local generation = {}
	local connections = {}
	local alive = true
	local state = {
		master = false,
		power = 0.95,
		useLucky = false,
		throwsPerCycle = 3,
		trainSeconds = 60,
		loopDelay = 1,
		catchRarity = "Common",
		foodRarity = "Common",
		sellRarity = "Common",
		keepMutated = true,
		expandOnlyFull = true,
		movementMethod = "Teleport",
		tweenSpeed = 120,
		arrivalDistance = 4,
		moveTimeout = 15,
		destination = "Throw Line",
		biome = GameData.Biomes[1].name,
		clickDestination = false,
		showMarker = true,
		usePathfinding = false,
		walkSpeed = 32,
		code = "",
		weekGoal = "1",
		trail = GameData.Trails[1].name,
		lastNotice = "No data"
	}

	local rarityIndex = {}
	for index, name in ipairs(GameData.RarityOrder) do
		rarityIndex[name] = index
	end

	local heroRarity = {}
	for _, group in pairs(GameData.Heroes) do
		for name, rarity in pairs(group) do
			heroRarity[name] = rarity
		end
	end

	local function track(connection)
		table.insert(connections, connection)
		return connection
	end

	local function notify(title, content, duration)
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = duration or 3})
		end)
	end

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if not node then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function getCharacter()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and rootPart and humanoid.Health > 0 then
			return character, humanoid, rootPart
		end
		return nil
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local mine = generation[name]
		task.spawn(function()
			while alive and generation[name] == mine and isActive() do
				pcall(fn)
				task.wait(intervalFn())
			end
		end)
	end

	local function bump(name)
		generation[name] = (generation[name] or 0) + 1
	end

	local function fire(remote, ...)
		if not remote then
			return false
		end
		local arguments = table.pack(...)
		local results = table.pack(pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			remote:FireServer(table.unpack(arguments, 1, arguments.n))
			return true
		end))
		return table.unpack(results, 1, math.max(results.n, 4))
	end

	local remoteFolder = ReplicatedStorage:WaitForChild("HeroRemotes", 10)
	local remotes = {}
	local missing = {}
	local found = 0
	for name in pairs(RemoteSchema) do
		remotes[name] = remoteFolder and remoteFolder:WaitForChild(name, 1)
		if remotes[name] then
			found = found + 1
		else
			table.insert(missing, name)
		end
	end

	local lastFire = {}
	local warned = {}

	local function invoke(name, ...)
		if not alive then
			return false
		end
		if not remotes[name] then
			if not warned[name] then
				warned[name] = true
				notify("Missing Remote", name .. " was not found.")
			end
			return false
		end
		local now = os.clock()
		if now - (lastFire[name] or 0) < RemoteSchema[name].minInterval then
			return false
		end
		lastFire[name] = now
		return fire(remotes[name], ...)
	end

	local lastPurchase = 0
	local function purchaseReady()
		if os.clock() - lastPurchase < 1 then
			return false
		end
		lastPurchase = os.clock()
		return true
	end

	local function attribute(name, fallback)
		local value = player:GetAttribute(name)
		if value == nil then
			return fallback
		end
		return value
	end

	local function money()
		return tonumber(attribute("Money", 0)) or 0
	end

	local function serverNow()
		return workspace:GetServerTimeNow()
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if math.abs(value) >= 1e18 then
			return string.format("%.3e", value)
		end
		if value % 1 ~= 0 and math.abs(value) < 1000 then
			return string.format("%.2f", value)
		end
		local text = string.format("%.0f", value)
		local count
		repeat
			text, count = text:gsub("^(%-?%d+)(%d%d%d)", "%1,%2")
		until count == 0
		return text
	end

	local cachedPlot
	local function getPlot()
		if cachedPlot and cachedPlot.Parent and cachedPlot:GetAttribute("OwnerId") == player.UserId then
			return cachedPlot
		end
		local plots = resolve(workspace, "HeroMap", "Plots")
		if not plots then
			return nil
		end
		for _, plot in ipairs(plots:GetChildren()) do
			if plot:GetAttribute("OwnerId") == player.UserId then
				cachedPlot = plot
				return plot
			end
		end
		return nil
	end

	local function heroTools()
		local list = {}
		for _, holder in ipairs({player:FindFirstChildOfClass("Backpack"), player.Character}) do
			for _, tool in ipairs(holder:GetChildren()) do
				if tool:IsA("Tool") and tool:GetAttribute("HeroId") then
					table.insert(list, tool)
				end
			end
		end
		return list
	end

	local function eggTool()
		for _, holder in ipairs({player:FindFirstChildOfClass("Backpack"), player.Character}) do
			for _, tool in ipairs(holder:GetChildren()) do
				if tool:IsA("Tool") and tool:GetAttribute("EggId") then
					return tool
				end
			end
		end
		return nil
	end

	local function standingHeight()
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return 3
		end
		return humanoid.HipHeight + rootPart.Size.Y / 2
	end

	local function standOn(position)
		return position + Vector3.new(0, standingHeight(), 0)
	end

	local activeTween
	local walking = false
	local marker

	local function hideMarker()
		if marker then
			marker.Parent = nil
		end
	end

	local function showMarker(position)
		if not state.showMarker then
			return
		end
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "DestinationMarker"
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.6, 1.6, 1.6)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(0, 200, 220)
		end
		marker.Position = position
		marker.Parent = workspace
	end

	local function releaseMovement()
		if activeTween then
			activeTween:Cancel()
			activeTween:Destroy()
			activeTween = nil
		end
		if walking then
			walking = false
			local _, humanoid, rootPart = getCharacter()
			if humanoid then
				humanoid:MoveTo(rootPart.Position)
			end
		end
	end

	local function cancelled(job)
		return not alive or (job and job.cancelled) or not getCharacter()
	end

	local function teleportMove(position)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.CFrame = CFrame.new(position) * rootPart.CFrame.Rotation
		return true
	end

	local function tweenMove(position, job)
		local _, _, rootPart = getCharacter()
		if not rootPart then
			return false
		end
		releaseMovement()
		local duration = math.max((rootPart.Position - position).Magnitude / math.max(state.tweenSpeed, 1), 0.05)
		activeTween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position) * rootPart.CFrame.Rotation})
		local tween = activeTween
		tween:Play()
		while tween.PlaybackState == Enum.PlaybackState.Playing or tween.PlaybackState == Enum.PlaybackState.Begin do
			if cancelled(job) or activeTween ~= tween then
				releaseMovement()
				return false
			end
			task.wait()
		end
		releaseMovement()
		return true
	end

	local function walkMove(position, job)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then
			return false
		end
		local points = {{Position = position}}
		if state.usePathfinding then
			pcall(function()
				local path = PathfindingService:CreatePath()
				path:ComputeAsync(rootPart.Position, position)
				if path.Status == Enum.PathStatus.Success then
					points = path:GetWaypoints()
				end
			end)
		end
		local deadline = os.clock() + state.moveTimeout
		walking = true
		for _, point in ipairs(points) do
			local issued = 0
			while true do
				if cancelled(job) then
					releaseMovement()
					return false
				end
				local offset = (rootPart.Position - point.Position) * Vector3.new(1, 0, 1)
				if offset.Magnitude <= state.arrivalDistance then
					break
				end
				if os.clock() > deadline then
					releaseMovement()
					return false
				end
				if os.clock() - issued > 1.5 then
					issued = os.clock()
					humanoid:MoveTo(point.Position)
					if point.Action == Enum.PathWaypointAction.Jump then
						humanoid.Jump = true
					end
				end
				task.wait(0.1)
			end
		end
		releaseMovement()
		return true
	end

	local function moveTo(position, job)
		if cancelled(job) then
			return false
		end
		if state.movementMethod == "Tween" then
			return tweenMove(position, job)
		elseif state.movementMethod == "Click To Move" then
			if walkMove(position, job) then
				return true
			end
			if cancelled(job) then
				return false
			end
			return tweenMove(position, job)
		end
		return teleportMove(position)
	end

	local queue = {}
	local queuedKeys = {}
	local currentJob
	local sequence = 0
	local busy = false
	local originPosition
	local keepSession = false

	local function submitJob(owner, target, priority, run, options)
		local key = owner .. ":" .. target
		if queuedKeys[key] then
			return false
		end
		sequence = sequence + 1
		queuedKeys[key] = true
		table.insert(queue, {
			key = key,
			owner = owner,
			priority = priority,
			run = run,
			sequence = sequence,
			keep = options and options.keep or false,
			timeout = options and options.timeout or 30
		})
		return true
	end

	local function removeJobs(owner)
		for index = #queue, 1, -1 do
			if queue[index].owner == owner then
				queuedKeys[queue[index].key] = nil
				table.remove(queue, index)
			end
		end
		if currentJob and currentJob.owner == owner then
			currentJob.cancelled = true
			currentJob.requeue = false
		end
	end

	local function schedulerStep()
		if #queue == 0 or not getCharacter() then
			return
		end
		local best = 1
		for index = 2, #queue do
			local candidate, leader = queue[index], queue[best]
			if candidate.priority > leader.priority or (candidate.priority == leader.priority and candidate.sequence < leader.sequence) then
				best = index
			end
		end
		local job = table.remove(queue, best)
		if not busy then
			busy = true
			keepSession = false
			local _, _, rootPart = getCharacter()
			originPosition = rootPart.Position
		end
		keepSession = keepSession or job.keep
		currentJob = job
		job.cancelled = false
		local done = false
		local thread = task.spawn(function()
			pcall(job.run, job)
			done = true
		end)
		local started = os.clock()
		while alive and not done and not job.cancelled and os.clock() - started < job.timeout and getCharacter() do
			task.wait(0.05)
		end
		if not done then
			job.cancelled = true
			task.wait(0.1)
			if coroutine.status(thread) ~= "dead" then
				pcall(task.cancel, thread)
			end
		end
		releaseMovement()
		currentJob = nil
		if job.requeue then
			job.requeue = false
			table.insert(queue, job)
		else
			queuedKeys[job.key] = nil
		end
		if #queue == 0 and busy then
			busy = false
			if not keepSession and originPosition and getCharacter() then
				moveTo(originPosition)
				releaseMovement()
			end
		end
	end

	local function startScheduler()
		setLoop("MovementScheduler", function()
			return true
		end, function()
			return 0.1
		end, schedulerStep)
	end

	local function preemptForManual()
		removeJobs("ManualClick")
		if currentJob then
			currentJob.cancelled = true
			if not currentJob.requeued then
				currentJob.requeued = true
				currentJob.requeue = true
			end
		end
	end

	local characterWants = {}
	local originalWalkSpeed
	local function characterStep()
		local _, humanoid = getCharacter()
		if not humanoid then
			originalWalkSpeed = nil
			return
		end
		if attribute("HudMode") ~= nil then
			return
		end
		if characterWants.walkSpeed then
			originalWalkSpeed = originalWalkSpeed or humanoid.WalkSpeed
			humanoid.WalkSpeed = characterWants.walkSpeed
		elseif originalWalkSpeed then
			humanoid.WalkSpeed = originalWalkSpeed
			originalWalkSpeed = nil
		end
	end

	local function throwJob(job)
		if attribute("TrainSpot") ~= nil then
			invoke("TrainStop")
			local started = os.clock()
			while attribute("TrainSpot") ~= nil and os.clock() - started < 1.5 do
				task.wait(0.05)
			end
		end
		local _, humanoid = getCharacter()
		if not humanoid then
			return
		end
		humanoid:UnequipTools()
		local target = standOn(Vector3.new(0, GameData.Throw.TOP, GameData.Throw.EDGE - 4))
		if not moveTo(target, job) then
			return
		end
		task.wait(0.35)
		if job.cancelled then
			return
		end
		local lucky = state.useLucky and (tonumber(attribute("LuckyThrows", 0)) or 0) >= 1
		local ok, result = invoke("Throw", lucky and 1 or state.power, player:GetAttribute("StrengthPick"), lucky)
		if ok and type(result) == "table" and type(result.hero) == "table" then
			state.cycleThrows = (state.cycleThrows or 0) + 1
			local name = result.hero.name
			local rarity = heroRarity[name]
			if rarity and rarity >= rarityIndex[state.catchRarity] then
				notify("Hero Caught", name .. " (" .. GameData.RarityOrder[rarity] .. ")" .. (result.hero.mut and (" " .. tostring(result.hero.mut)) or ""))
			end
			task.wait(GameData.Throw.COOLDOWN)
		end
	end

	local function trainJob(job)
		local plot = getPlot()
		local spot = plot and plot:GetAttribute("Training")
		if typeof(spot) ~= "Vector3" or attribute("TrainSpot") ~= nil then
			return
		end
		local approach = standOn(Vector3.new(spot.X, GameData.Throw.TOP, spot.Z - GameData.Inferred.TrainOffsetZ))
		if not moveTo(approach, job) then
			return
		end
		local started = os.clock()
		while attribute("TrainSpot") == nil and os.clock() - started < 2 and not job.cancelled do
			task.wait(0.1)
		end
		if attribute("TrainSpot") == nil and not job.cancelled then
			moveTo(standOn(Vector3.new(spot.X, GameData.Throw.TOP, spot.Z)), job)
			task.wait(1)
		end
	end

	local function isOn(key)
		return state.master and key ~= "sell" or state[key] == true
	end

	local function farmStep()
		local throwing, training = isOn("throw"), isOn("train")
		if throwing and training then
			state.phase = state.phase or "throw"
			if state.phase == "throw" and (state.cycleThrows or 0) >= state.throwsPerCycle then
				state.phase = "train"
				state.phaseStarted = os.clock()
			elseif state.phase == "train" and os.clock() - (state.phaseStarted or 0) >= state.trainSeconds then
				state.phase = "throw"
				state.cycleThrows = 0
			end
		else
			state.phase = throwing and "throw" or "train"
		end
		if state.phase == "throw" then
			submitJob("farm", "throw", 30, throwJob, {timeout = 40})
		elseif attribute("TrainSpot") == nil then
			submitJob("farm", "train", 30, trainJob, {keep = true, timeout = 30})
		end
	end

	local function boostStep()
		if attribute("TrainSpot") ~= nil and (tonumber(attribute("TrainBoostUntil", 0)) or 0) <= serverNow() then
			invoke("TrainBoost")
		end
	end

	local function nextFood()
		local bestOwnedLuck = 0
		for _, food in ipairs(GameData.Foods) do
			if food.key == GameData.Economy.FREE_FOOD or (tonumber(attribute("Stock_" .. food.key, 0)) or 0) > 0 then
				bestOwnedLuck = math.max(bestOwnedLuck, food.luck)
			end
		end
		local affordable, upcoming
		for _, food in ipairs(GameData.Foods) do
			if food.luck > bestOwnedLuck and food.rarity >= rarityIndex[state.foodRarity] then
				upcoming = upcoming or food
				if food.price <= money() then
					affordable = food
				end
			end
		end
		return affordable, upcoming
	end

	local function buyFoodStep()
		if not nextFood() then
			return
		end
		submitJob("food", "buy", 50, function(job)
			local plot = getPlot()
			local pad = resolve(plot, "OwnOnly", "StallPad")
			if not pad or not moveTo(standOn(pad.Position), job) then
				return
			end
			task.wait(0.3)
			local food = nextFood()
			if food and not job.cancelled and purchaseReady() then
				local ok, success = invoke("Shop", "buy", food.key, 1)
				if ok and success then
					notify("Food Bought", food.name)
					invoke("Shop", "select", food.key)
				end
			end
		end)
	end

	local function selectFoodStep()
		local best
		for _, food in ipairs(GameData.Foods) do
			if (tonumber(attribute("Stock_" .. food.key, 0)) or 0) > 0 and (not best or food.luck > best.luck) then
				best = food
			end
		end
		if best and attribute("Food", GameData.Economy.FREE_FOOD) ~= best.key then
			invoke("Shop", "select", best.key)
		end
	end

	local function buyBagStep()
		if attribute("HasBag") ~= true then
			return
		end
		local level = tonumber(attribute("BagLevel", 0)) or 0
		local price = level < GameData.BagRules.MAX and GameData.Formulas.bagPrice(level + 1)
		if price and money() >= price and purchaseReady() then
			invoke("BagBuy")
		end
	end

	local function penHeroCount(plot)
		local folder = plot and plot:FindFirstChild("Heroes")
		return folder and #folder:GetChildren() or 0
	end

	local function expandStep()
		local plot = getPlot()
		if not plot then
			return
		end
		local slots = plot:GetAttribute("Slots") or GameData.Slots[1]
		local price = GameData.Formulas.expandPrice(slots)
		if not price or money() < price or (state.expandOnlyFull and penHeroCount(plot) < slots) then
			return
		end
		if purchaseReady() then
			invoke("Shop", "expand")
		end
	end

	local function equipBestStep()
		if #heroTools() > 0 then
			invoke("Heroes", "best")
		end
	end

	local function sellCandidates()
		local list = {}
		for _, tool in ipairs(heroTools()) do
			local rarity = heroRarity[tool:GetAttribute("Hero") or tool.Name]
			local mutated = tool:GetAttribute("Mutation") ~= nil and tool:GetAttribute("Mutation") ~= ""
			if rarity and rarity < rarityIndex[state.sellRarity] and not (state.keepMutated and mutated) then
				table.insert(list, tool)
			end
		end
		return list
	end

	local function submitSell()
		submitJob("sell", "sell", 45, function(job)
			local pad = resolve(workspace, "HeroMap", "Stands", "Sell", "Pad")
			if not pad or not moveTo(standOn(pad.Position), job) then
				return
			end
			task.wait(0.3)
			local list = sellCandidates()
			if #list > 0 and not job.cancelled then
				local ok, success, message = invoke("Shop", "sellList", list)
				if ok and success and type(message) == "string" then
					notify("Sold", message)
				end
			end
		end)
	end

	local function sellStep()
		if #sellCandidates() > 0 then
			submitSell()
		end
	end

	local function placeEggStep()
		local plot = getPlot()
		local eggs = plot and plot:FindFirstChild("Eggs")
		if not eggTool() or (eggs and #eggs:GetChildren() >= GameData.ProductRules.PEN_EGGS) then
			return
		end
		submitJob("eggs", "place", 60, function(job)
			local tool = eggTool()
			local origin = plot:GetAttribute("Origin")
			local _, humanoid = getCharacter()
			if not tool or typeof(origin) ~= "Vector3" or not humanoid then
				return
			end
			local rules = GameData.Inferred.PenPlacement
			local depth = math.floor(plot:GetAttribute("Depth") or rules.defaultDepth)
			local position = Vector3.new(origin.X + math.random(-rules.halfWidth, rules.halfWidth), GameData.Throw.TOP, origin.Z - math.random(rules.margin, depth - rules.margin))
			if not moveTo(standOn(position), job) then
				return
			end
			humanoid:EquipTool(tool)
			task.wait(0.4)
			if not job.cancelled then
				invoke("Place", tool, position)
			end
		end)
	end

	local function playGiftStep()
		local start = player:GetAttribute("PlayStart")
		if not start then
			return
		end
		local elapsed = serverNow() - start
		for index, gift in ipairs(GameData.PlayGifts) do
			if elapsed >= gift.min * 60 and player:GetAttribute("PlayGot_" .. index) ~= true then
				invoke("ClaimPlay", index)
				return
			end
		end
	end

	local function dailyLoginStep()
		if attribute("DailyReady") == true and attribute("Tutorial") == nil then
			invoke("ClaimDaily")
		end
	end

	local function calendarStep()
		local calendar = GameData.DailyCalendar
		local now = serverNow()
		if now < calendar.START or attribute("Tutorial") ~= nil then
			return
		end
		local passed = math.floor((now - calendar.START) / calendar.DAY)
		local round = passed // calendar.LEN + 1 + calendar.ROUND_BASE
		local day = passed % calendar.LEN + 1
		local mask = (tonumber(attribute("DailyRound", 0)) or 0) == round and attribute("DailyMask", 0) or 0
		if not GameData.Formulas.maskOpened(mask, day) then
			invoke("OpenDailyDay", day)
		end
	end

	local function indexStep()
		local index = player:FindFirstChild("Index")
		if not index then
			return
		end
		for _, biome in ipairs(GameData.Biomes) do
			local heroes = GameData.Heroes[biome.key]
			if heroes and player:GetAttribute("IndexClaimed_" .. biome.key) ~= true then
				local complete = true
				for name in pairs(heroes) do
					if not index:FindFirstChild(name) then
						complete = false
						break
					end
				end
				if complete then
					invoke("ClaimIndex", biome.key)
					return
				end
			end
		end
	end

	local function offlineStep()
		if (tonumber(attribute("CashPile", 0)) or 0) > 0 then
			invoke("CashClaim")
		end
	end

	local function powerStep()
		if attribute("PowerGift") then
			invoke("PowerGiftTake")
		end
	end

	local function doomStep()
		local event = GameData.Doomsday
		local now = serverNow()
		if now < event.START or now >= event.CLOSE or attribute("Tutorial") ~= nil then
			return
		end
		local day = math.min(#event.DOORS, math.floor((now - event.START) / event.DAY) + 1)
		if not GameData.Formulas.maskOpened(attribute("DoomDoors", 0), day) then
			invoke("OpenDoomDoor", day)
		end
	end

	local function fixed(seconds)
		return function()
			return seconds
		end
	end

	local function adjustable(minimum)
		return function()
			return math.max(state.loopDelay, minimum) + math.random() * 0.15
		end
	end

	local automations = {
		boost = {interval = fixed(1), step = boostStep},
		food = {interval = adjustable(2), step = buyFoodStep},
		selectFood = {interval = adjustable(2), step = selectFoodStep},
		bag = {interval = adjustable(1), step = buyBagStep},
		expand = {interval = adjustable(2), step = expandStep},
		equipBest = {interval = adjustable(8), step = equipBestStep},
		sell = {interval = adjustable(10), step = sellStep},
		eggs = {interval = adjustable(2), step = placeEggStep},
		gifts = {interval = adjustable(3), step = playGiftStep},
		login = {interval = fixed(15), step = dailyLoginStep},
		calendar = {interval = fixed(30), step = calendarStep},
		index = {interval = fixed(10), step = indexStep},
		offline = {interval = fixed(5), step = offlineStep},
		powerGift = {interval = fixed(5), step = powerStep},
		doom = {interval = fixed(30), step = doomStep}
	}

	local running = {}

	local function farmActive()
		return isOn("throw") or isOn("train")
	end

	local function refreshAutomation(key)
		if key == "throw" or key == "train" then
			if farmActive() then
				if not running.farm then
					running.farm = true
					setLoop("farm", farmActive, adjustable(0.5), farmStep)
				end
				if not isOn(key) then
					removeJobs("farm")
				end
			else
				running.farm = false
				state.phase = nil
				bump("farm")
				removeJobs("farm")
			end
			return
		end
		local automation = automations[key]
		if isOn(key) then
			if not running[key] then
				running[key] = true
				setLoop(key, function()
					return isOn(key)
				end, automation.interval, automation.step)
			end
		else
			running[key] = false
			bump(key)
			removeJobs(key)
		end
	end

	local function refreshAll()
		for key in pairs(automations) do
			refreshAutomation(key)
		end
		refreshAutomation("throw")
		refreshAutomation("train")
	end

	local tabs = {}
	local toggles = {}

	local function createTab(name)
		local tab = Window:CreateTab(name, 4483362458)
		table.insert(tabs, tab)
		return tab
	end

	local function automationToggle(tab, key, name, description)
		local control = tab:CreateToggle({Name = name, Description = description, Flag = "TFS_" .. key, CurrentValue = false, Callback = function(value)
			state[key] = value
			if key == "master" then
				refreshAll()
			else
				refreshAutomation(key)
			end
		end})
		table.insert(toggles, control)
		return control
	end

	local function slider(tab, key, name, description, range, increment, suffix)
		tab:CreateSlider({Name = name, Description = description, Range = range, Increment = increment, CurrentValue = state[key], Suffix = suffix, Flag = "TFS_" .. key, Callback = function(value)
			state[key] = value
		end})
	end

	local function dropdown(tab, key, name, description, options)
		local control = tab:CreateDropdown({Name = name, Description = description, Options = options, CurrentOption = state[key], Flag = "TFS_" .. key, Callback = function(value)
			state[key] = value
		end})
		local saved = control.State()
		if table.find(options, saved) then
			state[key] = saved
		end
		return control
	end

	local function option(tab, key, name, description, onChange)
		return tab:CreateToggle({Name = name, Description = description, Flag = "TFS_" .. key, CurrentValue = state[key], Callback = function(value)
			state[key] = value
			if onChange then
				onChange(value)
			end
		end})
	end

	local debounce = {}
	local function button(tab, name, description, interact, action)
		tab:CreateButton({Name = name, Description = description, Interact = interact, Callback = function()
			if debounce[name] then
				return
			end
			debounce[name] = true
			task.spawn(function()
				pcall(action)
				task.wait(0.5)
				debounce[name] = false
			end)
		end})
	end

	local function paragraph(tab, title)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = "No data"})
		return controller
	end

	local function report(title, ok, success, message)
		if not ok then
			notify(title, "No response.")
		elseif type(message) == "string" and message ~= "?" then
			notify(title, message)
		else
			notify(title, success and "Done." or "Not available.")
		end
	end

	local statisticsTab = createTab("Statistics")
	local leaderParagraph = paragraph(statisticsTab, "Leaderstats")
	local attributeParagraph = paragraph(statisticsTab, "Player Attributes")

	local farmTab = createTab("Auto Farm")
	farmTab:CreateSection({Name = "Master", Description = "Full progression"})
	automationToggle(farmTab, "master", "Auto Progress", "Runs claims, purchases, pen upkeep, throwing and training. Never sells heroes.")
	farmTab:CreateSection({Name = "Throwing", Description = "Throw food for heroes"})
	automationToggle(farmTab, "throw", "Auto Throw", "Moves to the throw line and throws.")
	slider(farmTab, "power", "Throw Power", "Meter value sent to the server. 0.92 or higher is perfect.", {0.1, 1}, 0.01, "")
	option(farmTab, "useLucky", "Use Lucky Throws", "Spends a lucky throw when you have one.")
	dropdown(farmTab, "catchRarity", "Minimum Rarity", "Only notify catches at or above this rarity.", GameData.RarityOrder)
	slider(farmTab, "throwsPerCycle", "Throws Per Cycle", "Used when throwing and training are both on.", {1, 25}, 1, "")
	farmTab:CreateSection({Name = "Pen", Description = "Heroes and eggs"})
	automationToggle(farmTab, "equipBest", "Auto Equip Best", "Places your best heroes in the pen.")
	automationToggle(farmTab, "eggs", "Auto Place Eggs", "Places held eggs inside your pen.")
	slider(farmTab, "loopDelay", "Loop Delay", "Delay between automation checks.", {0.5, 10}, 0.5, "s")

	local trainingTab = createTab("Training")
	trainingTab:CreateSection({Name = "Punching Bag", Description = "Strength training"})
	automationToggle(trainingTab, "train", "Auto Train", "Walks you to your own bag.")
	automationToggle(trainingTab, "boost", "Auto Train Boost", "Taps the 2X boost while training.")
	slider(trainingTab, "trainSeconds", "Train Seconds", "Training time per cycle when throwing is also on.", {10, 600}, 10, "s")
	button(trainingTab, "Stop Training", "Leaves the punching bag.", "Stop", function()
		invoke("TrainStop")
	end)
	button(trainingTab, "Toggle Game Auto Click", "Needs the game Auto Click pass.", "Toggle", function()
		if attribute("Pass_AutoClick") or attribute("Pass_AutoClickOP") then
			invoke("Pref", "AutoClick", attribute("Pref_AutoClick") == 0 and 1 or 0)
		else
			notify("Auto Click", "Pass not owned.")
		end
	end)

	local progressTab = createTab("Progress")
	local goalParagraph = paragraph(progressTab, "Next Goal")
	local statusParagraph = paragraph(progressTab, "Automation Status")
	progressTab:CreateSection({Name = "Upgrades", Description = "Bag and pen"})
	automationToggle(progressTab, "bag", "Auto Upgrade Bag", "Upgrades the bag when affordable. Buy the first bag in game.")
	automationToggle(progressTab, "expand", "Auto Expand Pen", "Buys the next pen size when affordable.")
	option(progressTab, "expandOnlyFull", "Expand Only When Full", "Waits for a full pen before expanding.")
	progressTab:CreateSection({Name = "Trails", Description = "Index rewards"})
	local trailNames = {}
	for _, trail in ipairs(GameData.Trails) do
		table.insert(trailNames, trail.name)
	end
	dropdown(progressTab, "trail", "Trail", "Trail unlocked by completing a biome index.", trailNames)
	button(progressTab, "Equip Trail", "Equips the selected trail if owned.", "Equip", function()
		for _, trail in ipairs(GameData.Trails) do
			if trail.name == state.trail then
				if player:GetAttribute("IndexClaimed_" .. trail.key) == true then
					invoke("Pref", "Trail", trail.key)
				else
					notify("Trail", "Claim that biome index first.")
				end
			end
		end
	end)

	local shopTab = createTab("Shop")
	shopTab:CreateSection({Name = "Food", Description = "Luck upgrades"})
	automationToggle(shopTab, "food", "Auto Buy Food", "Buys the best affordable food upgrade.")
	automationToggle(shopTab, "selectFood", "Auto Select Best Food", "Keeps the luckiest owned food selected.")
	dropdown(shopTab, "foodRarity", "Minimum Rarity", "Only buy food at or above this rarity.", GameData.RarityOrder)
	shopTab:CreateSection({Name = "Selling", Description = "Irreversible"})
	automationToggle(shopTab, "sell", "Auto Sell", "Sells held heroes below the keep rarity. Sold heroes are gone.")
	dropdown(shopTab, "sellRarity", "Minimum Rarity", "Heroes at or above this rarity are kept. Common sells nothing.", GameData.RarityOrder)
	option(shopTab, "keepMutated", "Keep Mutated Heroes", "Never sells mutated heroes.")
	button(shopTab, "Sell Now", "Sells held heroes below the keep rarity.", "Sell", function()
		local count = #sellCandidates()
		if count == 0 then
			notify("Sell", "Nothing matches the filter.")
			return
		end
		Gui:ConfirmationAction({Title = "Sell Heroes", Message = "Sell " .. count .. " heroes?", ConfirmText = "Sell", CancelText = "Cancel", OnConfirm = submitSell, OnCancel = function() end})
	end)

	local rewardsTab = createTab("Rewards")
	rewardsTab:CreateSection({Name = "Automatic Claims", Description = "Free rewards"})
	automationToggle(rewardsTab, "gifts", "Auto Playtime Gifts", "Claims each playtime gift when ready.")
	automationToggle(rewardsTab, "login", "Auto Daily Login", "Claims the daily login reward.")
	automationToggle(rewardsTab, "calendar", "Auto Daily Calendar", "Opens today's calendar day.")
	automationToggle(rewardsTab, "index", "Auto Claim Index", "Claims completed biome indexes.")
	automationToggle(rewardsTab, "offline", "Auto Offline Cash", "Collects the offline cash pile.")
	automationToggle(rewardsTab, "powerGift", "Auto Take Power Gift", "Accepts gifted powers.")
	automationToggle(rewardsTab, "doom", "Auto Doomsday Door", "Opens today's door while the event is running.")
	rewardsTab:CreateSection({Name = "Manual Claims", Description = "One time actions"})
	button(rewardsTab, "Free Hero", "Needs group membership and favorite.", "Claim", function()
		report("Free Hero", invoke("ClaimFree"))
	end)
	button(rewardsTab, "Free Pack Step", "Claims the next free hero pack step.", "Claim", function()
		report("Hero Pack", invoke("ShopWeek", "packFree"))
	end)
	dropdown(rewardsTab, "weekGoal", "Weekly Goal", "Goal chest to claim.", {"1", "2", "3"})
	button(rewardsTab, "Claim Weekly Goal", "Server checks your weekly total.", "Claim", function()
		report("Weekly Goal", invoke("ShopWeek", "week", tonumber(state.weekGoal)))
	end)
	rewardsTab:CreateSection({Name = "Codes", Description = "Like goal codes"})
	rewardsTab:CreateInput({Name = "Code", Description = "Code to redeem.", PlaceholderText = "1KLikes", CurrentValue = "", RemoveTextAfterFocusLost = false, Flag = "TFS_code", Callback = function(value)
		state.code = value
	end})
	button(rewardsTab, "Redeem Code", "Redeems the typed code.", "Redeem", function()
		if state.code ~= "" then
			report("Code", invoke("RedeemCode", state.code))
		end
	end)
	button(rewardsTab, "Redeem Like Codes", "Tries the first ten like goal codes.", "Try All", function()
		for index = 1, #GameData.LikeCodes.FIRST do
			if not alive then
				return
			end
			local goal = GameData.Formulas.likeGoal(index)
			if player:GetAttribute("CodeGot_" .. goal) ~= true then
				local ok, success = invoke("RedeemCode", GameData.Formulas.codeName(goal))
				if ok and success then
					notify("Code Redeemed", GameData.Formulas.codeName(goal))
				end
				task.wait(2.2)
			end
		end
		notify("Codes", "Finished.")
	end)

	local teleportTab = createTab("Teleport")
	local destinations = {"Throw Line", "Training Bag", "Food Stall", "Sell Stand", "My Pen", "Biome"}
	local biomeNames = {}
	for _, biome in ipairs(GameData.Biomes) do
		table.insert(biomeNames, biome.name)
	end

	local function destinationPosition()
		local plot = getPlot()
		local top = GameData.Throw.TOP
		if state.destination == "Throw Line" then
			return standOn(Vector3.new(0, top, GameData.Throw.EDGE - 4))
		elseif state.destination == "Training Bag" then
			local spot = plot and plot:GetAttribute("Training")
			return typeof(spot) == "Vector3" and standOn(Vector3.new(spot.X, top, spot.Z - GameData.Inferred.TrainOffsetZ)) or nil
		elseif state.destination == "Food Stall" then
			local pad = resolve(plot, "OwnOnly", "StallPad")
			return pad and standOn(pad.Position) or nil
		elseif state.destination == "Sell Stand" then
			local pad = resolve(workspace, "HeroMap", "Stands", "Sell", "Pad")
			return pad and standOn(pad.Position) or nil
		elseif state.destination == "My Pen" then
			local origin = plot and plot:GetAttribute("Origin")
			local depth = plot and plot:GetAttribute("Depth") or GameData.Inferred.PenPlacement.defaultDepth
			return typeof(origin) == "Vector3" and standOn(Vector3.new(origin.X, top, origin.Z - depth / 2)) or nil
		end
		local index = table.find(biomeNames, state.biome) or 1
		local long = workspace:GetAttribute("LongBiomes") == true
		return standOn(Vector3.new(0, GameData.Formulas.floorY(index), GameData.Formulas.biomeStart(index, long) + 8))
	end

	local function submitManual(position)
		preemptForManual()
		showMarker(position)
		submitJob("ManualClick", tostring(sequence), 100, function(job)
			moveTo(position, job)
			hideMarker()
		end, {keep = true, timeout = state.moveTimeout + 30})
	end

	local function cancelManual()
		removeJobs("ManualClick")
		hideMarker()
	end

	teleportTab:CreateSection({Name = "Destination", Description = "Where to go"})
	dropdown(teleportTab, "destination", "Target", "Destination used by Move To Selected.", destinations)
	dropdown(teleportTab, "biome", "Biome", "Used when the target is Biome.", biomeNames)
	dropdown(teleportTab, "movementMethod", "Movement Method", "How every movement is performed.", {"Teleport", "Tween", "Click To Move"})
	button(teleportTab, "Move To Selected", "Moves to the selected target.", "Move", function()
		local position = destinationPosition()
		if position then
			submitManual(position)
		else
			notify("Teleport", "Target is not available.")
		end
	end)
	button(teleportTab, "Cancel Movement", "Cancels the manual movement only.", "Cancel", cancelManual)
	teleportTab:CreateSection({Name = "Click Movement", Description = "Tap to move"})
	option(teleportTab, "clickDestination", "Click Destination", "The next click or tap sets a destination.", function(value)
		if not value then
			cancelManual()
		end
	end)
	option(teleportTab, "showMarker", "Show Destination Marker", "Shows where you are heading.", function(value)
		if not value then
			hideMarker()
		end
	end)
	option(teleportTab, "usePathfinding", "Use Pathfinding", "Affects Click To Move only.")
	slider(teleportTab, "tweenSpeed", "Tween Speed", "Studs per second.", {20, 500}, 5, "")
	slider(teleportTab, "arrivalDistance", "Arrival Distance", "How close counts as arrived.", {2, 12}, 1, "")
	slider(teleportTab, "moveTimeout", "Move Timeout", "Seconds before walking falls back to tween.", {3, 60}, 1, "s")

	local utilsTab = createTab("Utils")
	local antiAfk = false
	local idleConnection
	local function pulseInput()
		pcall(function()
			local virtualUser = game:GetService("VirtualUser")
			virtualUser:CaptureController()
			virtualUser:ClickButton2(Vector2.new(0, 0))
		end)
	end
	local antiToggle = utilsTab:CreateToggle({Name = "Anti AFK", Description = "Prevents idle kick and AFK rejoin.", Flag = "TFS_antiAfk", CurrentValue = false, Callback = function(value)
		antiAfk = value
		if idleConnection then
			idleConnection:Disconnect()
			idleConnection = nil
		end
		bump("antiAfk")
		if value then
			idleConnection = player.Idled:Connect(pulseInput)
			setLoop("antiAfk", function()
				return antiAfk
			end, fixed(240), pulseInput)
		end
	end})
	table.insert(toggles, antiToggle)
	button(utilsTab, "Stop All Automation", "Turns every automation off.", "Stop", function()
		for _, control in ipairs(toggles) do
			control.Set(false)
		end
		for name in pairs(generation) do
			bump(name)
		end
		running = {}
		queue = {}
		queuedKeys = {}
		if currentJob then
			currentJob.cancelled = true
			currentJob.requeue = false
		end
		characterWants = {}
		characterStep()
		hideMarker()
		startScheduler()
		state.dirty = true
		setLoop("StatisticsRefresh", function()
			return true
		end, fixed(0.75), state.refreshStatistics)
		setLoop("StatusRefresh", function()
			return true
		end, fixed(1), state.refreshStatus)
		setLoop("CharacterController", function()
			return true
		end, fixed(0.25), characterStep)
		notify("Automation", "Everything is stopped.")
	end)

	local experimentalTab = createTab("Experimental")
	local speedToggle = experimentalTab:CreateToggle({Name = "Custom Walk Speed", Description = "Warning: the server may correct this.", Flag = "TFS_speedOn", CurrentValue = false, Callback = function(value)
		characterWants.walkSpeed = value and state.walkSpeed or nil
		characterStep()
	end})
	table.insert(toggles, speedToggle)
	experimentalTab:CreateSlider({Name = "Walk Speed", Description = "Speed used by the toggle above.", Range = {16, 120}, Increment = 2, CurrentValue = state.walkSpeed, Suffix = "", Flag = "TFS_walkSpeed", Callback = function(value)
		state.walkSpeed = value
		if characterWants.walkSpeed then
			characterWants.walkSpeed = value
		end
	end})

	local statConnections = {}
	local statFolder

	local function markDirty()
		state.dirty = true
	end

	local function clearStatConnections()
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		statConnections = {}
	end

	local function watchStat(stat)
		if stat:IsA("ValueBase") then
			table.insert(statConnections, stat.Changed:Connect(markDirty))
		end
	end

	local function bindLeaderstats(folder)
		if folder == statFolder then
			return
		end
		statFolder = folder
		clearStatConnections()
		for _, stat in ipairs(folder:GetChildren()) do
			watchStat(stat)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(function(stat)
			watchStat(stat)
			markDirty()
		end))
		table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
		markDirty()
	end

	local function display(value)
		local kind = typeof(value)
		if kind == "number" then
			return formatNumber(value)
		elseif kind == "Instance" or kind == "table" then
			return kind
		end
		return tostring(value)
	end

	state.refreshStatistics = function()
		if not state.dirty then
			return
		end
		state.dirty = false
		local lines = {}
		if statFolder then
			for _, stat in ipairs(statFolder:GetChildren()) do
				if stat:IsA("ValueBase") then
					table.insert(lines, stat.Name .. ": " .. display(stat.Value))
				end
			end
		end
		table.sort(lines)
		leaderParagraph:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")
		local names = {}
		for name in pairs(player:GetAttributes()) do
			table.insert(names, name)
		end
		table.sort(names)
		for index, name in ipairs(names) do
			names[index] = name .. ": " .. display(player:GetAttribute(name))
		end
		attributeParagraph:SetContent(#names > 0 and table.concat(names, "\n") or "No data")
	end

	local function goalLine(label, current, target)
		return label .. ": " .. formatNumber(current) .. " / " .. formatNumber(target) .. " (need " .. formatNumber(math.max(target - current, 0)) .. ")"
	end

	state.refreshStatus = function()
		local lines = {}
		local strength = tonumber(attribute("Strength", GameData.Throw.STRENGTH_START)) or 0
		for index, biome in ipairs(GameData.Biomes) do
			if GameData.BiomeStrength[index] > strength then
				table.insert(lines, goalLine("Strength for " .. biome.name, strength, GameData.BiomeStrength[index]))
				break
			end
		end
		local level = tonumber(attribute("BagLevel", 0)) or 0
		if level < GameData.BagRules.MAX then
			local price = attribute("HasBag") == true and GameData.Formulas.bagPrice(level + 1) or GameData.BagRules.FIRST_PRICE
			table.insert(lines, goalLine("Next bag", money(), price))
		end
		local _, food = nextFood()
		if food then
			table.insert(lines, goalLine(food.name, money(), food.price))
		end
		local plot = getPlot()
		local price = plot and GameData.Formulas.expandPrice(plot:GetAttribute("Slots") or GameData.Slots[1])
		if price then
			table.insert(lines, goalLine("Next pen size", money(), price))
		end
		goalParagraph:SetContent(#lines > 0 and table.concat(lines, "\n") or "No data")
		local active = {}
		for name, value in pairs(running) do
			if value then
				table.insert(active, name)
			end
		end
		table.sort(active)
		statusParagraph:SetContent("Running: " .. (#active > 0 and table.concat(active, ", ") or "none") .. "\nMovement job: " .. (currentJob and currentJob.owner or "idle") .. "\nTraining: " .. (attribute("TrainSpot") ~= nil and "yes" or "no") .. "\nLast notice: " .. state.lastNotice)
	end

	track(player.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			bindLeaderstats(child)
		end
	end))
	task.spawn(function()
		local folder = player:WaitForChild("leaderstats", 10)
		if folder and alive then
			bindLeaderstats(folder)
		end
	end)
	track(player.AttributeChanged:Connect(markDirty))
	track(player.CharacterAdded:Connect(function()
		releaseMovement()
		originalWalkSpeed = nil
		busy = false
		originPosition = nil
		hideMarker()
	end))

	if remotes.Notice then
		track(remotes.Notice.OnClientEvent:Connect(function(text)
			if type(text) == "string" then
				state.lastNotice = text
			end
		end))
	end

	local lastInvalid = 0
	track(UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not state.clickDestination then
			return
		end
		local camera = workspace.CurrentCamera
		local ray
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local mouse = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		else
			return
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {player.Character, marker}
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		local bounds = GameData.Inferred.MapBounds
		local point = hit and hit.Position
		if not point or point.X < bounds.minX or point.X > bounds.maxX or point.Y < bounds.minY or point.Y > bounds.maxY or point.Z < bounds.minZ or point.Z > bounds.maxZ then
			if os.clock() - lastInvalid > 4 then
				lastInvalid = os.clock()
				notify("Click Destination", "No valid destination")
			end
			return
		end
		submitManual(standOn(point))
	end))

	state.dirty = true
	startScheduler()
	setLoop("StatisticsRefresh", function()
		return true
	end, fixed(0.75), state.refreshStatistics)
	setLoop("StatusRefresh", function()
		return true
	end, fixed(1), state.refreshStatus)
	setLoop("CharacterController", function()
		return true
	end, fixed(0.25), characterStep)

	local summary = found .. " remotes found, " .. #missing .. " missing"
	if #missing > 0 then
		summary = summary .. ": " .. table.concat(missing, ", ", 1, math.min(#missing, 3))
	end
	notify("Throw Food For Superheroes", summary, 5)

	local function unload()
		alive = false
		for name in pairs(generation) do
			bump(name)
		end
		if currentJob then
			currentJob.cancelled = true
			currentJob.requeue = false
		end
		queue = {}
		queuedKeys = {}
		releaseMovement()
		characterWants = {}
		characterStep()
		if idleConnection then
			idleConnection:Disconnect()
			idleConnection = nil
		end
		clearStatConnections()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		connections = {}
		if marker then
			marker:Destroy()
			marker = nil
		end
		for _, tab in ipairs(tabs) do
			for index = #Window.Tabs, 1, -1 do
				if Window.Tabs[index].Frame == tab.Frame then
					table.remove(Window.Tabs, index)
				end
			end
			tab.Frame:Destroy()
		end
	end

	return {Tabs = tabs, Unload = unload}
end

return Framework