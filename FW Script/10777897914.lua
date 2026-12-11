local Framework = {}

function Framework.AddScript(Window, Gui)
	Gui = Gui or Window
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local Workspace = game:GetService("Workspace")
	local RunService = game:GetService("RunService")
	local LocalPlayer = Players.LocalPlayer

local GameData = {
Economy = {NewCurve=false,Movement={BaseWalkSpeed=24,SpeedScale=3,Lead=1,SignEgg=0.2,LateSlope=32.4,TopSpeed=999000000000000,TrailPerDecade=0,JumpPower=52,StartZoom={Touch=24,Other=18}},
Dig={GrowChance=0,GrowMin=0.2,GrowMax=0.5,LuckMaxSteps=8,PickupHold=1,TutorialPickupHold=0.5,PickupRange=12,AwakenChance={Common=0,Uncommon=0,Rare=0,Epic=0,Legendary=0,Ancient=0,Astral=0,Arcane=0,Omega=0,Flawless=0},Boost={Below="Ancient"}},
Progress={Speed={0,900,10000,40000,170000,700000,2500000,18000000,700000000,2500000000,7000000000,20000000000,50000000000}},
Rarity={Place={[4]={0.6804,0.228,0.0696,0.022},[5]={0.6944,0.2,0.072,0.0256,0.008},[6]={0.695,0.2,0.072,0.0256,0.0064,0.001}},PlaceLate={0.8558,0.096,0.0336,0.0104,0.0032,0.001}},
Camps={{Pets={"Chick","Puppy","Bluebird","Bunny","Piglet","Lamb","Calf","Pony"},Share={0.34,0.24,0.17,0.1,0.07,0.045,0.025,0.01},Income={1,2,8,35,45,180,240,1800},Seconds={10,15,25,40,50,90,120,300},Index={420,460,500,560,620,720,820,1000},Kg={8,25,5,8,19,28,220,800}},{Pets={"Frog","Duck","Crab","Otter","Seal","Octopus","Orca","TempleTurtle"},Share={0.292743,0.232174,0.171607,0.121134,0.080756,0.05552,0.040378,0.005688},Income={3,4,12,60,260,320,2800,220000},Seconds={15,20,30,50,90,120,300,1500},Index={2000,2300,2500,2800,3000,3500,4000,5000},Kg={3,3,35,100,140,22,28,5000}},{Pets={"Monkey","Parrot","Zebra","Giraffe","Rhino","Tiger","Lion","SacredElephant"},Share={0.265856,0.204503,0.153377,0.122702,0.092026,0.081801,0.066464,0.013271},Income={6,18,75,325,3600,16000,18500,280000},Seconds={20,30,45,75,150,240,300,1800},Index={7200,8100,9000,9900,10800,12600,14400,18000},Kg={2,8,700,700,45,120,75,4000}},{Pets={"Dodo","Archaeopteryx","Parasaurolophus","Stegosaurus","Triceratops","Brachiosaurus","Therizinosaurus","GardenTitan"},Share={0.260068,0.200052,0.170044,0.130034,0.110029,0.07852,0.050013,0.00124},Income={90,110,420,4800,5500,22000,28000,3500000},Seconds={30,40,60,120,150,270,360,5400},Index={7200,8100,9000,9900,10800,12600,14400,18000},Kg={65,5,400,190,140,120,260,10000}},{Pets={"Penguin","Walrus","MuskOx","GiantSloth","Sabertooth","Mammoth","Yeti","AuroraMoose"},Share={0.294442,0.215707,0.183351,0.14021,0.118639,0.04171,0.003719,0.002222},Income={140,600,7000,35000,42000,400000,5000000,65000000},Seconds={45,60,120,240,300,900,6300,14400},Index={12800,14400,16000,17600,19200,22400,25600,32000},Kg={16,200,650,350,2000,25000,1500,8500}},{Pets={"Marmot","Goat","Llama","RedPanda","Wolf","SnowLeopard","CloudYak","StormEagle"},Share={0.268132,0.220509,0.180416,0.170393,0.150347,0.006201,0.002223,0.001779},Income={180,850,9500,55000,11000,8000000,85000000,100000000},Seconds={60,90,180,420,240,7200,16200,18000},Index={24000,27000,30000,33000,36000,42000,48000,60000},Kg={14,4,450,30,400,9000,2500,14000}},{Pets={"Microraptor","Dimetrodon","Styracosaurus","Pteranodon","Allosaurus","TRex","ClockworkRaptor","MechaRex"},Share={0.347556,0.246653,0.190596,0.14575,0.034127,0.026164,0.008265,0.000889},Income={220,1100,15000,80000,700000,850000,15000000,130000000},Seconds={75,120,240,360,600,720,8100,19800},Index={72000,81000,90000,99000,108000,126000,144000,180000},Kg={5,250,450,1800,2000,5000,18000,90000}},{Pets={"Koi","LuckyCat","Crane","Tanuki","Kitsune","Qilin","CloudWhale","JadeDragon"},Share={0.390661,0.26044,0.208352,0.06996,0.049294,0.009917,0.008265,0.003111},Income={280,22000,120000,1500000,1200000,25000000,32000000,180000000},Seconds={90,180,300,660,480,9000,10800,21600},Index={240000,270000,330000,300000,360000,420000,480000,600000},Kg={20,180,2500,35000,3500,7500,1000,30000}},{Pets={"Salamander","FlameBoar","LavaGolem","Phoenix","MagmaWyvern","FireGenie","FireHydra","VolcanoDragon"},Share={0.398697,0.343874,0.196188,0.045501,0.007438,0.004959,0.003111,0.000232},Income={1500,30000,180000,2200000,60000000,45000000,250000000,1000000000},Seconds={120,240,420,780,10800,9000,25200,43200},Index={960000,1100000,1200000,1300000,1400000,1700000,1900000,2400000},Kg={6,18,450,740,15000,1000,60000,1200}},{Pets={"VampireBat","Werewolf","Treant","Gargoyle","ShadowPanther","Nightmare","BloodMoonDragon","Autumnhart"},Share={0.3751,0.2627,0.1683,0.1396,0.0436,0.0074,0.0031,0.0002},Income={4000,74000,450000,7500000,12000000,145000000,600000000,1800000000},Seconds={180,300,480,900,1500,10800,28800,50400},Index={2700000,3100000,3400000,3800000,4100000,4800000,5500000,6900000},Kg={22,30,25,20,120,180,300,260}},{Pets={"ThunderBison","LightningJaguar","Thunderbird","VoltWyvern","StormTitan","SkySerpent","StormBehemoth","Thundraco"},Share={0.3751,0.2627,0.1683,0.1396,0.0436,0.0074,0.0031,0.0002},Income={95000,130000,750000,11000000,17500000,215000000,880000000,3000000000},Seconds={240,360,540,1020,1740,10800,32400,57600},Index={3800000,2700000,4800000,3400000,3100000,4100000,5500000,6900000},Kg={600,1000,1700,1500,35000,60000,100000,160000}},{Pets={"Imp","EmberScorpion","Cerberus","Minotaur","BoneDragon","Volcanorex","DemonKing","InfernalHydra"},Share={0.33759,0.23643,0.19793,0.16418,0.05128,0.0087,0.00365,0.00024},Income={225000,1300000,16000000,25000000,225000000,350000000,1300000000,5000000000},Seconds={300,480,900,1200,10800,12600,36000,64800},Index={3000000,4000000,8000000,20000000,30000000,90000000,200000000,600000000},Kg={45000,72000,9000,9000,10000,12000,65000,120000}},{Pets={"SunHawk","StarSeahorse","Valkyrie","HaloGriffin","ConstellationBear","SolarPhoenix","Cosmolyre","GenesisDragon"},Share={0.3751,0.2627,0.1683,0.1396,0.0436,0.0074,0.0031,0.0002},Income={350000,1200000,2500000,30000000,90000000,750000000,2000000000,8000000000},Seconds={300,480,900,1200,10800,12600,36000,64800},Index={6000000,6000000,6000000,16000000,16000000,32000000,120000000,60000000},Kg={150,900,120,650,2000,1500,17000,190000}},{Pets={"GingerPup","CandyKitten","MittenMouse","CocoaCub","MallowLamb","JinglePiglet","CookieHog","SugarPony"},Share={0.34,0.24,0.17,0.1,0.07,0.045,0.025,0.01},Income={1,2,8,35,45,180,240,1800},Seconds={10,15,25,40,50,90,120,300},Index={420,460,500,560,620,720,820,1000},Kg={8,25,5,8,19,28,220,800}},{Pets={"ScarfSquirrel","SnowyOwl","WinterFox","PineBadger","ReindeerCalf","FrostLynx","EvergreenElk","MistletoeStag"},Share={0.265856,0.204503,0.153377,0.122702,0.092026,0.081801,0.066464,0.013271},Income={6,18,75,325,3600,16000,18500,280000},Seconds={20,30,45,75,150,240,300,1800},Index={7200,8100,9000,9900,10800,12600,14400,18000},Kg={2,8,700,700,45,120,75,4000}},{Pets={"WindupMouse","DrumBunny","RockingHorse","TeddyBear","NutcrackerPup","ClockworkOwl","ToyRobotDragon","MusicBoxSwan"},Share={0.268132,0.220509,0.180416,0.170393,0.150347,0.006201,0.002223,0.001779},Income={180,850,9500,55000,11000,8000000,85000000,100000000},Seconds={60,90,180,420,240,7200,16200,18000},Index={24000,27000,30000,33000,36000,42000,48000,60000},Kg={14,4,450,30,400,9000,2500,14000}},{Pets={"SkatePenguin","EarmuffSeal","FrostHeron","FrostNarwhal","PolarBear","CrystalWalrus","AuroraOrca","GlacierTurtle"},Share={0.390661,0.26044,0.208352,0.06996,0.049294,0.009917,0.008265,0.003111},Income={280,22000,120000,1500000,1200000,25000000,32000000,180000000},Seconds={90,180,300,660,480,9000,10800,21600},Index={240000,270000,330000,300000,360000,420000,480000,600000},Kg={20,180,2500,35000,3500,7500,1000,30000}},{Pets={"AuroraHare","CometHusky","SnowflakeFox","AuroraOwl","CrystalStag","BlizzardWyvern","AuroraWhale","AuroraDragon"},Share={0.3751,0.2627,0.1683,0.1396,0.0436,0.0074,0.0031,0.0002},Income={95000,130000,750000,11000000,17500000,215000000,880000000,3000000000},Seconds={240,360,540,1020,1740,10800,32400,57600},Index={3800000,2700000,4800000,3400000,3100000,4100000,5500000,6900000},Kg={600,1000,1700,1500,35000,60000,100000,160000}},{Pets={"BellBird","AngelCat","WinterUnicorn","SleighGriffin","YulePhoenix","GingerGolem","ReindeerKing","NorthStarDragon"},Share={0.3751,0.2627,0.1683,0.1396,0.0436,0.0074,0.0031,0.0002},Income={350000,1200000,2500000,30000000,90000000,750000000,2000000000,8000000000},Seconds={300,480,900,1200,10800,12600,36000,64800},Index={6000000,6000000,6000000,16000000,16000000,32000000,120000000,60000000},Kg={150,900,120,650,2000,1500,17000,190000}}},
Size={Min=0.1,Max=150,Doubling=0.01,PayPower=1.85,PayKnee=5,PayLate=1.2,GrowFrom=2,GrowPower=1.389,GrowKnee=6,GrowLate=0.72,GrowMax=20,KgPower=1,DefaultKg=100,Bands={{0.85,1.05,2000},{1.45,1.55,250},{1.9,2.1,125},{2.85,3.15,62.5},{3.8,4.2,31.25},{0.3,0.45,18},{0.1,0.2,5},{5.8,6.2,15.625},{9.5,12.5,3},{12,17,0.05},{20,35,0.0001}},TierKg={Common=5,Uncommon=10,Rare=20,Epic=100,Legendary=300,Ancient=1000,Astral=3000,Arcane=10000,Omega=30000,Flawless=100000},Nest={Grow=1.25,From=0.9615384615384615,Power=0.3,PenGrow=2},Draw={PerKg=0.14423076923076922,KgPower=0.3333333333333333,KgKnee=800,KgLate=0.16,Offset=0.15384615384615385,Knee=4,Power=0.6,Min=0.09615384615384615,SoftFrom=4.8076923076923075,SoftPower=0.45,SpecialScale=0.85},Pet={Normal=0.8,Knee=4,Power=0.6,Min=0.3,Max=5}},
Quality={Range={Common={0,100},Uncommon={0,100},Rare={0,100},Epic={0,100},Legendary={0,100},Ancient={0,100},Astral={0,100},Arcane={0,100},Omega={0,100},Flawless={0,100}}},
Fuse={FloorShare=0.92,TopMult=2.5,LuckPower=1.7,CostSeconds=180,MutationCost=2,MultiMutationCost=3},
Escape={CarrySlow={Cap=1,Base=0.15,Power=1.2,MinSize=0.1,Min=0.04,Need={{1.05,1.1},{1.5,1.4},{2,1.7},{3,2.2},{6,3},{30,4.5},{150,6}}},GuardianContactRadius=7.5,LagContactSeconds=0.3,LagContactMax=8,LagContactKeep=0.4,LagLead=true,LagLeadBuffer=0.15,LagLeadMax=0.35,RushFromCamp=3,CatchUp="smooth",SmoothCatchMult=4,SoftCatchFromCamp=2,SoftCatchMult=2,RushDelay=0.85,RushSeconds=0.75,RushGap=18,SlowGapFrom=0.7,RushMaxRatio=2,RushMaxSpeed=1500,ShadowCatch=2.5,ShadowGapRatio=1.5,LaunchUp=40,LaunchForward=30,LaunchScalePerCamp=0.36,KickSpeedGain=0.9,KickSpeedMax=2.5,LaunchUpMax=330,LandRise=14,LandGrace=0.8,LandWindow=8,PickupGrace=0,SlowCatchExtra=0.25,SlowCatchBelow=0.995,RetreatMin=60,RetreatMax=90,RetreatMult=10,RetreatMaxSpeed=1500,RetreatMaxSeconds=8,RetreatFarSeconds=2,RoamBack={0.5,0.3333333333333333},RoamShort=90,RoamLong=190},
Shovel={Cooldown=0.6,CooldownSlack=0.2,Range=15,ReachPerTier=1.875,TopTier=12,LagExtra=0.1,LagSeconds=0.4,LagStudsMax=14,HitGrace=1.2,KnockForward=50,KnockUp=45,FlingGrowth=1.1,KnockSpinTier=10},
Trap={Max=3,Cooldown=0,Gap=10,DigSeconds=0.4,CloseReach=9,Radius=3.2,Look=2.32,HoldSeconds=7,Sink=2.6,EggAhead=5,Grace=2},
Base={StartPedestals=5,MaxPedestals=20,PayoutSeconds=1,OfflineCapSeconds=86400,OfflineShare=0.1,OfflineWindowSeconds=0,OfflineX2Seconds=0,CashBoostMult=2,TickSeconds=0.25},
Nest={Count=5,DaySeconds=290,NightSeconds=10,NightHatch=30,NewsPlace=1,RareChance=0,BedShortField=150,BedLongField=450,BedEndGap=30,FirstCampForward=50,WallGap=6,WallReach=0.45,Ring=5.5,Spacing=10.5,Arc=1.5,SpreadGap=1,Rows=8,TutorialAhead=6,BedFromEnd={0.15,0.35}},
Tutorial={HatchSeconds=5,ChaseSpeed=18,Quality=31.49,DrawMin=0.5,CarrySeconds=600,TrainSeconds=5,StartTest="Gate",GateBack=12},
TutorialGift={Tier="Legendary",Camp=2,Quality=55.98,Seconds=600},
Hatch={EarlyStep=0.28,FullLevel=11,MinSeconds=30,MaxSeconds=604800,CampGrowth=1.21,CampMinSeconds=10,MinGap=5,PenMargin=3,Step={40,150,480,1600,4800,12940}},
Sell={IncomeSeconds=100,EggSeconds=80,EggShare=0.8},
Boosts={Hatch=2,Train=2,Speed=1.25},
Rescue={Ahead=0,RecMult=1.5,ShowSeconds=9,SpeedEvery=3,NextDelay=3.5,TierFrom={1,5,7,8,9},Steps={600,1200,2400,4800,9600}},
Sale={Percent=25,MinLevel=3,Weekday=6,Hour=15,Hours=60,MinDrop=0.05,Refresh=300,StudioPreview=true},
Packs={MoneyCap=0.6,SpeedAmounts={150000,1000000,10000000,50000000,500000000,1000000000},MoneyAmounts={24000,200000,800000,4000000,8000000}},
Income={TickSeconds=1,Camp={1,3,6,90,140,180,220,280,1500,4000,95000,225000,350000},Step={1,3,25,250,1500,20000},StepFlat={1,2,4,10,30,150}},
Training={TickSeconds=1,Pops=1,ShowPops=6,Rates={2,5,12,30,80,120,250,500,1000,2000,4000,8500,12000,15000,18000,22000,26000,32000},PadArea={In=7,Out=10,Front=13,Back=10},Boost={Show=2,Grace=0.4,Last=1,Mult=2,Every={3,5}}},
AdminTread={Spot=Vector2.new(0,-87),BeltHalf=Vector2.new(13.5,7),Mult=8,DefaultMinutes=10,Delay=1.2,Fall=2.6,Leave=2.5,BeltTop=1.45,Minutes={5,10,15,20},Mults={2,4,8,16,32,64},Spots={-10.5,-7,-3.5,0,3.5,7,10.5}},
Trails={{name="Common Trail",tier="Common",mult=1.5,cost=100,colors={"D6DAE0","8A909A"}},{name="Uncommon Trail",tier="Uncommon",mult=2,cost=2000,colors={"9CFF6A","2EA84A"}},{name="Rare Trail",tier="Rare",mult=2.5,cost=30000,fx="bubble",colors={"BFF3FF","3A8CFF"}},{name="Epic Trail",tier="Epic",mult=3,cost=500000,fx="spark",colors={"E3A8FF","9B3DFF"}},{name="Legendary Trail",tier="Legendary",mult=4,cost=10000000,fx="fire",colors={"FFF2A0","FFB21A","FF6A1A"}},{name="Ancient Trail",tier="Ancient",mult=5,cost=200000000,fx="spark",colors={"7DFFD4","1FA88A","E8C25A"}},{name="Astral Trail",tier="Astral",mult=6,cost=3000000000,fx="star",colors={"9FF6FF","6A7CFF","B86BFF"}},{name="Arcane Trail",tier="Arcane",mult=8,cost=50000000000,fx="frost",colors={"FF7AF0","B03DFF","4A1A9C"}},{name="Omega Trail",tier="Omega",mult=10,cost=1000000000000,fx="fire",colors={"FF3A3A","9C0A1E","1A0A10"}},{name="Flawless Trail",tier="Flawless",mult=14,cost=50000000000000,fx="star",colors={"FF4D4D","FFB13D","FFF23D","4DFF6A","3DB8FF","B06BFF"}},{name="Moonbloom Trail",tier="Flawless",mult=20,cost=2000000000000000,fx="star",colors={"FFFFFF","FFC8F0","B9A8FF","6FE8FF"}},{name="Thunder Trail",tier="Flawless",art="Thunder",mult=25,cost=5e16,width=1.25,colors={"FFFFFF","FFF27A","FFD21A","8A5CFF"},fx={"zap","spark"}},{name="Galaxy Trail",tier="Flawless",art="Galaxy",mult=30,cost=1e18,width=1.35,colors={"5FE7FF","B06BFF","FF4FD8","2A1257"},fx={"nebula","star"}},{name="Void Trail",tier="Flawless",art="Void",mult=35,cost=3e19,width=1.45,colors={"FF2BD6","8A2BE2","3A1466","0B0814"},fx={"void","wisp"}},{name="Angel Trail",tier="Flawless",art="Divine",mult=40,cost=1e21,width=1.6,rainbow=true,colors={"FFFFFF","FFE27A","FF9AE6","8AF0FF","FFFFFF"},fx={"feather","star"}}},
Friends={Boost=0.1,Max=6,AvatarGap=20},
Events={PollGap=3,NewsFrom="Arcane",RainPerCamp=4,MaxMinutes=120,CountdownMaxMinutes=480,SpawnMax=200,Mults={2,4,8,16},Soft={},Lucky={Mult=8,Power=0.9},Money={Mult=2},Hatch={Mult=8},Rare={Mult=4,Low=0.2,Top=0.7},Bigger={Mult=4},SpeedRush={Mult=2},Sleepy={Mult=1,Flag=true,Mults={1}},RunFaster={Mult=2,MaxWalk=1000,Mults={2,4}},PollHype={{10,50},{50,100},{100,500},{100,1000},{1000,5000}},Rain={Seconds=30,Opener=4.6,Fall=2.3,Heroes=3,HeroGap=1.5,Budget={LowShare=0.7,Flawless={1,2},Omega={2,3}}},EggLevels={Low={Top=0.33,Max=2},Mid={Top=0.8},High={Top=1}},EggLevelNames={"Low","Mid","High"},NightNow={Lead=5},Minutes={5,10,15,30,45,60}},
Party={MaxMinutes=60},
Notify={Secret="NotifyKey",Map="WildboundNotify_v1",MinAway=1200,MaxAway=72000,DailyAway=21600,DailyHourUtc=16,Expire=259200,Stale=21600,Tick=60,PerTick=20,PlanEvery=30,PromptAfter=600,PromptEgg=600,Messages={EggReady="36eee8ad-5f09-894c-9f95-d5bc64d731b6",Daily="973d8dce-abe9-5a4c-8c1c-999c8d34bcc8"}},
Favorite={AfterHatches=3,Delay=4,Gap=60},
Upgrades={SpeedStation={StoredMax=17,Label="Speed Treadmill",MaxStage=11,Costs={15000,250000,5000000,120000000,3000000000,75000000000,2000000000000,50000000000000,1000000000000000,2500000000000000,7500000000000000},NewCurveMaxStage=17,NewCurveCosts={5000,40000,300000,2000000,15000000,100000000,700000000,5000000000,30000000000,200000000000,1200000000000,10000000000000,200000000000000,3000000000000000,4e16,5e17,6e18}},Pen={MaxCapacity=20,Label="Pen Capacity",Costs={100,200,300,400,500,1000,30000,1000000,75000000,500000000,1000000000,50000000000,500000000000,1000000000000,25000000000000,100000000000000,500000000000000,5000000000000000,2.5e16}}}},
Species = {Tiers={"Common","Uncommon","Rare","Epic","Legendary","Ancient","Astral","Arcane","Omega","Flawless"},RarityRank={Common=1,Uncommon=2,Rare=3,Epic=4,Legendary=5,Ancient=6,Astral=7,Arcane=8,Omega=9,Flawless=10},TierNames={Ancient="Mythic",Astral="Cosmic",Arcane="Secret",Omega="Eternal",Flawless="Divine"}},
RarityOrder = {"Common","Uncommon","Rare","Epic","Legendary","Ancient","Astral","Arcane","Omega","Flawless"},
Roster = {{key="Chick",name="Chick",camp=1,tier="Common",move="waddle",family="bird",height=3.384},{key="Puppy",name="Puppy",camp=1,tier="Common",move="trot",family="quad",height=3.151},{key="Bluebird",name="Bluebird",camp=1,tier="Uncommon",move="hop",family="bird",height=3.378},{key="Bunny",name="Bunny",camp=1,tier="Rare",move="hop",family="quad",height=4.022},{key="Piglet",name="Piglet",camp=1,tier="Rare",move="trot",family="quad",height=2.688},{key="Lamb",name="Lamb",camp=1,tier="Epic",move="trot",family="quad",height=2.76},{key="Calf",name="Calf",camp=1,tier="Epic",move="trot",family="quad",height=3.128},{key="Pony",name="Pony",camp=1,tier="Legendary",move="trot",family="horse",height=4.747},{key="Frog",name="Frog",camp=2,tier="Common",move="hop",family="quad",height=2.701},{key="Duck",name="Duck",camp=2,tier="Common",move="waddle",family="bird",height=3.258},{key="Crab",name="Crab",camp=2,tier="Uncommon",move="scuttle",family="crab",height=1.891},{key="Otter",name="Otter",camp=2,tier="Rare",move="trot",family="quad",height=2.27},{key="Seal",name="Seal",camp=2,tier="Epic",move="waddle",family="seal",height=3.8},{key="Octopus",name="Octopus",camp=2,tier="Epic",move="swim",family="octopus",height=4.213},{key="Orca",name="Orca",camp=2,tier="Legendary",move="swim",family="whale",height=3},{key="TempleTurtle",name="Temple Turtle",camp=2,tier="Astral",move="stomp",family="turtle",height=4.74},{key="Monkey",name="Monkey",camp=3,tier="Common",move="walk",family="ape",height=4.555},{key="Parrot",name="Parrot",camp=3,tier="Uncommon",move="waddle",family="bird",height=4.239},{key="Zebra",name="Zebra",camp=3,tier="Rare",move="trot",family="horse",height=5.502},{key="Giraffe",name="Giraffe",camp=3,tier="Epic",move="trot",family="horse",height=10.108},{key="Rhino",name="Rhino",camp=3,tier="Legendary",move="stomp",family="quad",height=4.882},{key="Tiger",name="Tiger",camp=3,tier="Ancient",move="trot",family="cat",height=5.657},{key="Lion",name="Lion",camp=3,tier="Ancient",move="trot",family="cat",height=4.857},{key="SacredElephant",name="Sacred Elephant",camp=3,tier="Astral",move="stomp",family="elephant",height=6.95},{key="Dodo",name="Dodo",camp=4,tier="Rare",move="waddle",family="bird",height=3.817},{key="Archaeopteryx",name="Archaeopteryx",camp=4,tier="Rare",move="walk",family="dino",height=4.005},{key="Parasaurolophus",name="Parasaurolophus",camp=4,tier="Epic",move="walk",family="dino",height=5.906},{key="Stegosaurus",name="Stegosaurus",camp=4,tier="Legendary",move="stomp",family="dino",height=4.734},{key="Triceratops",name="Triceratops",camp=4,tier="Legendary",move="stomp",family="dino",height=4.6},{key="Brachiosaurus",name="Brachiosaurus",camp=4,tier="Ancient",move="stomp",family="dino",height=8.9},{key="Therizinosaurus",name="Therizinosaurus",camp=4,tier="Ancient",move="walk",family="dino",height=5.604},{key="GardenTitan",name="Garden Titan",camp=4,tier="Arcane",move="stomp",family="dino",height=7.46},{key="Penguin",name="Penguin",camp=5,tier="Rare",move="waddle",family="bird",height=4.919},{key="Walrus",name="Walrus",camp=5,tier="Epic",move="waddle",family="seal",height=3.175},{key="MuskOx",name="Musk Ox",camp=5,tier="Legendary",move="stomp",family="yak",height=3.396},{key="GiantSloth",name="Giant Sloth",camp=5,tier="Ancient",move="walk",family="ape",height=5.917},{key="Sabertooth",name="Sabertooth",camp=5,tier="Ancient",move="trot",family="cat",height=4.34},{key="Mammoth",name="Mammoth",camp=5,tier="Astral",move="stomp",family="elephant",height=6.293},{key="Yeti",name="Yeti",camp=5,tier="Arcane",move="stomp",family="ape",height=6.526},{key="AuroraMoose",name="Aurora Moose",camp=5,tier="Omega",move="trot",family="horse",height=8.084},{key="Marmot",name="Marmot",camp=6,tier="Rare",move="walk",family="ape",height=4.088},{key="Goat",name="Goat",camp=6,tier="Epic",move="trot",family="horse",height=4.225},{key="Llama",name="Llama",camp=6,tier="Legendary",move="trot",family="horse",height=6.043},{key="RedPanda",name="Red Panda",camp=6,tier="Ancient",move="trot",family="cat",height=4.95},{key="Wolf",name="Wolf",camp=6,tier="Legendary",move="trot",family="cat",height=4.427},{key="SnowLeopard",name="Snow Leopard",camp=6,tier="Arcane",move="trot",family="cat",height=4.601},{key="CloudYak",name="Cloud Yak",camp=6,tier="Omega",move="stomp",family="yak",height=6.397},{key="StormEagle",name="Storm Eagle",camp=6,tier="Omega",move="fly",family="flyer",height=4.297},{key="Microraptor",name="Microraptor",camp=7,tier="Rare",move="walk",family="dino",height=3.599},{key="Dimetrodon",name="Dimetrodon",camp=7,tier="Epic",move="scuttle",family="dino",height=3.72},{key="Styracosaurus",name="Styracosaurus",camp=7,tier="Legendary",move="stomp",family="dino",height=4.608},{key="Pteranodon",name="Pteranodon",camp=7,tier="Ancient",move="fly",family="flyer",height=3.646},{key="Allosaurus",name="Allosaurus",camp=7,tier="Astral",move="walk",family="dino",height=5.681},{key="TRex",name="T-Rex",camp=7,tier="Astral",move="stomp",family="dino",height=6.188},{key="ClockworkRaptor",name="Clockwork Raptor",camp=7,tier="Arcane",move="walk",family="robot",height=4.169},{key="MechaRex",name="Mecha Rex",camp=7,tier="Omega",move="stomp",family="robot",height=6.969},{key="Koi",name="Koi",camp=8,tier="Rare",move="swim",family="fish",height=2.38},{key="LuckyCat",name="Lucky Cat",camp=8,tier="Legendary",move="walk",family="cat",height=6.24},{key="Crane",name="Crane",camp=8,tier="Ancient",move="walk",family="bird",height=5.865},{key="Tanuki",name="Tanuki",camp=8,tier="Astral",move="walk",family="ape",height=7.577},{key="Kitsune",name="Kitsune",camp=8,tier="Astral",move="trot",family="cat",height=4.975},{key="Qilin",name="Qilin",camp=8,tier="Arcane",move="trot",family="horse",height=6.979},{key="CloudWhale",name="Cloud Whale",camp=8,tier="Arcane",move="float",family="whale",height=6.154},{key="JadeDragon",name="Jade Dragon",camp=8,tier="Omega",move="float",family="serpent",height=3.768},{key="Salamander",name="Salamander",camp=9,tier="Epic",move="walk",family="lizard",height=2.47},{key="FlameBoar",name="Flame Boar",camp=9,tier="Legendary",move="trot",family="quad",height=4.375},{key="LavaGolem",name="Lava Golem",camp=9,tier="Ancient",move="stomp",family="golem",height=6.402},{key="Phoenix",name="Phoenix",camp=9,tier="Astral",move="fly",family="flyer",height=4.315},{key="MagmaWyvern",name="Magma Wyvern",camp=9,tier="Arcane",move="stomp",family="dragon",height=6.122},{key="FireGenie",name="Fire Genie",camp=9,tier="Arcane",move="float",family="spirit",height=6.712},{key="FireHydra",name="Fire Hydra",camp=9,tier="Omega",move="stomp",family="hydra",height=5.742},{key="VolcanoDragon",name="Volcano Dragon",camp=9,tier="Flawless",move="stomp",family="dragon",height=8.931},{key="VampireBat",name="Vampire Bat",camp=10,tier="Epic",move="fly",family="bat",height=5.275},{key="Werewolf",name="Werewolf",camp=10,tier="Legendary",move="walk",family="ape",height=5.824},{key="Treant",name="Treant",camp=10,tier="Ancient",move="stomp",family="tree",height=8.423},{key="Gargoyle",name="Gargoyle",camp=10,tier="Astral",move="walk",family="ape",height=5.468},{key="ShadowPanther",name="Shadow Panther",camp=10,tier="Astral",move="trot",family="cat",height=4.222},{key="Nightmare",name="Nightmare",camp=10,tier="Arcane",move="trot",family="horse",height=6.478},{key="BloodMoonDragon",name="Blood Moon Dragon",camp=10,tier="Omega",move="stomp",family="dragon",height=7.218},{key="Autumnhart",name="Autumnhart",camp=10,tier="Flawless",move="waddle",family="ape",height=7.207},{key="ThunderBison",name="Thunder Bison",camp=11,tier="Legendary",move="stomp",family="yak",height=5.094},{key="LightningJaguar",name="Lightning Jaguar",camp=11,tier="Legendary",move="trot",family="cat",height=3.144},{key="Thunderbird",name="Thunderbird",camp=11,tier="Ancient",move="fly",family="flyer",height=4.46},{key="VoltWyvern",name="Volt Wyvern",camp=11,tier="Astral",move="stomp",family="dragon",height=5.118},{key="StormTitan",name="Storm Titan",camp=11,tier="Astral",move="stomp",family="golem",height=7.075},{key="SkySerpent",name="Sky Serpent",camp=11,tier="Arcane",move="float",family="serpent",height=5.923},{key="StormBehemoth",name="Storm Behemoth",camp=11,tier="Omega",move="stomp",family="quad",height=6.058},{key="Thundraco",name="Thundraco",camp=11,tier="Flawless",move="trot",family="dragon",height=7.319},{key="Imp",name="Imp",camp=12,tier="Legendary",move="hop",family="imp",height=3.421},{key="EmberScorpion",name="Ember Scorpion",camp=12,tier="Ancient",move="scuttle",family="crab",height=4.082},{key="Cerberus",name="Cerberus",camp=12,tier="Astral",move="trot",family="dog",height=4.063},{key="Minotaur",name="Minotaur",camp=12,tier="Astral",move="stomp",family="giant",height=5.7},{key="BoneDragon",name="Bone Dragon",camp=12,tier="Arcane",move="stomp",family="dragon",height=5.167},{key="Volcanorex",name="Volcanorex",camp=12,tier="Arcane",move="waddle",family="dragon",height=6.59},{key="DemonKing",name="Demon King",camp=12,tier="Omega",move="stomp",family="demon",height=7.628},{key="InfernalHydra",name="Infernal Hydra",camp=12,tier="Flawless",move="slither",family="dragon",height=8.32},{key="SunHawk",name="Sun Hawk",camp=13,tier="Legendary",move="walk",family="bird",height=5.349},{key="StarSeahorse",name="Star Seahorse",camp=13,tier="Ancient",move="float",family="seahorse",height=5.852},{key="Valkyrie",name="Valkyrie",camp=13,tier="Ancient",move="walk",family="hero",height=5.25},{key="HaloGriffin",name="Halo Griffin",camp=13,tier="Astral",move="trot",family="griffin",height=5.733},{key="ConstellationBear",name="Constellation Bear",camp=13,tier="Astral",move="stomp",family="bear",height=3.977},{key="SolarPhoenix",name="Solar Phoenix",camp=13,tier="Arcane",move="fly",family="flyer",height=5.551},{key="GenesisDragon",name="Genesis Dragon",camp=13,tier="Flawless",move="stomp",family="dragon",height=6.915},{key="Cosmolyre",name="Cosmolyre",camp=13,tier="Omega",move="waddle",family="ape",height=5.655},{key="GingerPup",name="Ginger Pup",camp=14,tier="Common",move="trot",family="dog",height=3.666},{key="CandyKitten",name="Candy Kitten",camp=14,tier="Common",move="trot",family="cat",height=3.376},{key="MittenMouse",name="Mitten Mouse",camp=14,tier="Uncommon",move="scuttle",family="quad",height=3.613},{key="CocoaCub",name="Cocoa Cub",camp=14,tier="Rare",move="walk",family="bear",height=3.961},{key="MallowLamb",name="Mallow Lamb",camp=14,tier="Rare",move="trot",family="quad",height=2.928},{key="JinglePiglet",name="Jingle Piglet",camp=14,tier="Epic",move="trot",family="quad",height=3.133},{key="CookieHog",name="Cookie Hog",camp=14,tier="Epic",move="scuttle",family="quad",height=3.275},{key="SugarPony",name="Sugarplum Pony",camp=14,tier="Legendary",move="trot",family="horse",height=5.102},{key="ScarfSquirrel",name="Scarf Squirrel",camp=15,tier="Common",move="hop",family="quad",height=4.4},{key="SnowyOwl",name="Snowy Owl",camp=15,tier="Uncommon",move="fly",family="bird",height=4.15},{key="WinterFox",name="Winter Fox",camp=15,tier="Rare",move="trot",family="dog",height=5},{key="PineBadger",name="Pine Badger",camp=15,tier="Epic",move="walk",family="quad",height=5.3},{key="ReindeerCalf",name="Reindeer Calf",camp=15,tier="Legendary",move="trot",family="quad",height=5.5},{key="FrostLynx",name="Frost Lynx",camp=15,tier="Ancient",move="trot",family="cat",height=6},{key="EvergreenElk",name="Evergreen Elk",camp=15,tier="Ancient",move="trot",family="quad",height=6.15},{key="MistletoeStag",name="Mistletoe Stag",camp=15,tier="Astral",move="trot",family="quad",height=7.8},{key="WindupMouse",name="Wind-Up Mouse",camp=16,tier="Rare",move="scuttle",family="robot",height=3.702},{key="DrumBunny",name="Drum Bunny",camp=16,tier="Epic",move="hop",family="quad",height=4.537},{key="RockingHorse",name="Rocking Horse",camp=16,tier="Legendary",move="trot",family="horse",height=6.097},{key="TeddyBear",name="Teddy Bear",camp=16,tier="Ancient",move="walk",family="bear",height=5.171},{key="NutcrackerPup",name="Nutcracker Pup",camp=16,tier="Legendary",move="trot",family="dog",height=4.404},{key="ClockworkOwl",name="Clockwork Owl",camp=16,tier="Arcane",move="fly",family="bird",height=5.2},{key="ToyRobotDragon",name="Toy Robot Dragon",camp=16,tier="Omega",move="walk",family="dragon",height=6.587},{key="MusicBoxSwan",name="Music Box Swan",camp=16,tier="Omega",move="float",family="bird",height=4.961},{key="SkatePenguin",name="Skate Penguin",camp=17,tier="Rare",move="waddle",family="bird",height=3.031},{key="EarmuffSeal",name="Earmuff Seal",camp=17,tier="Legendary",move="waddle",family="seal",height=5.615},{key="FrostHeron",name="Frost Heron",camp=17,tier="Ancient",move="walk",family="bird",height=5.909},{key="FrostNarwhal",name="Frost Narwhal",camp=17,tier="Astral",move="swim",family="whale",height=6.632},{key="PolarBear",name="Polar Bear",camp=17,tier="Astral",move="walk",family="bear",height=4.688},{key="CrystalWalrus",name="Crystal Walrus",camp=17,tier="Arcane",move="walk",family="seal",height=6.048},{key="AuroraOrca",name="Aurora Orca",camp=17,tier="Arcane",move="swim",family="whale",height=5.382},{key="GlacierTurtle",name="Glacier Turtle",camp=17,tier="Omega",move="walk",family="turtle",height=4.64},{key="AuroraHare",name="Aurora Hare",camp=18,tier="Legendary",move="hop",family="quad",height=5},{key="CometHusky",name="Comet Husky",camp=18,tier="Legendary",move="trot",family="dog",height=4.4},{key="SnowflakeFox",name="Snowflake Fox",camp=18,tier="Ancient",move="trot",family="dog",height=5.2},{key="AuroraOwl",name="Aurora Owl",camp=18,tier="Astral",move="fly",family="bird",height=5.6},{key="CrystalStag",name="Crystal Stag",camp=18,tier="Astral",move="trot",family="quad",height=6.5},{key="BlizzardWyvern",name="Blizzard Wyvern",camp=18,tier="Arcane",move="fly",family="dragon",height=6.8},{key="AuroraWhale",name="Aurora Whale",camp=18,tier="Omega",move="float",family="whale",height=7.1},{key="AuroraDragon",name="Aurora Dragon",camp=18,tier="Flawless",move="fly",family="dragon",height=8.2},{key="BellBird",name="Golden Bell Bird",camp=19,tier="Legendary",move="fly",family="bird",height=5.3},{key="AngelCat",name="Snow Angel Cat",camp=19,tier="Ancient",move="trot",family="cat",height=5.9},{key="WinterUnicorn",name="Winter Unicorn",camp=19,tier="Ancient",move="trot",family="horse",height=5.95},{key="SleighGriffin",name="Sleigh Griffin",camp=19,tier="Astral",move="fly",family="griffin",height=6.3},{key="YulePhoenix",name="Yule Phoenix",camp=19,tier="Astral",move="fly",family="bird",height=6.2},{key="GingerGolem",name="Gingerbread Golem",camp=19,tier="Arcane",move="stomp",family="golem",height=6.6},{key="NorthStarDragon",name="North Star Dragon",camp=19,tier="Flawless",move="fly",family="dragon",height=7.6},{key="ReindeerKing",name="Reindeer King",camp=19,tier="Omega",move="trot",family="quad",height=7.2}},
Regions = {Home={Home={TopY=20,Half=250,HalfZ=111,SafeHalf=250,SafeHalfZ=111,Plaza=2,ColGap=2,SideGap=8,SideMargin=3,BackSpace=4}},XmasHome={TopY=20,Half=96,HalfZ=48,SafeHalf=96,SafeHalfZ=48,xmas=true,map="xmas"},List={{key="Meadow",bat=1,length=80,name="Meadow",theme="meadow",guardian={name="MegaHen",size=0.92,family="bird"}},{key="Ruins",bat=2,length=96,name="Ruins",theme="ruins",guardian={name="Tidewarden",grow=1.2,family="serpent"}},{key="Amber",bat=3,length=106,name="Amberwood",theme="amber",guardian={name="Oakenward",grow=1.3,family="biped"}},{key="Bloom",bat=5,length=118,name="Bloomveil",theme="bloom",guardian={name="Thornqueen",grow=1.4,family="bug"}},{key="Frost",bat=6,length=172,name="Frostfield",theme="frost",guardian={name="Glacius",grow=1.35,family="quad"}},{key="Storm",bat=4,length=188,name="Stormspire",theme="storm",guardian={name="Voltaros",grow=1.35,family="bird"}},{key="Copper",bat=7,length=208,name="Canyon",theme="copper",guardian={name="Gearjaw",size=0.95,grow=1.55,family="biped"}},{key="Jade",bat=8,length=252,name="Skyreach",theme="jade",guardian={name="Jadeclaw",size=0.95,grow=1.5,family="serpent"}},{key="Ember",bat=9,length=276,name="Volcano",theme="ember",guardian={name="Magmaroth",size=0.88,grow=2,family="quad"}},{key="Crimson",bat=11,length=368,name="Crimson Grove",theme="amber",guardian={name="Autumnhart",species="Autumnhart",scale=7.1,family="ape"}},{key="Thunder",bat=12,length=404,name="Thunder Throne",theme="storm",guardian={name="Thundraco",size=0.88,species="Thundraco",scale=7.3,family="dragon"}},{key="Inferno",bat=13,length=444,name="Inferno Abyss",theme="ember",guardian={name="Volcanorex",size=0.88,species="Volcanorex",scale=9.2,family="ape"}},{key="Starfall",bat=14,length=490,name="Starfall Heaven",theme="cosmic",guardian={name="Cosmolyre",size=0.88,species="Cosmolyre",scale=9.8,family="ape"}},{key="Candy",name="Candy Village",theme="frost",guardian={name="GingerGiant"}},{key="Pines",name="Snowy Pines",theme="frost",guardian={name="SnowBrute"}},{key="Toys",name="Toy Workshop",theme="frost",guardian={name="NutcrackerKing"}},{key="Lake",name="Frozen Lake",theme="frost",guardian={name="FrostYeti"}},{key="Aurora",name="Northern Lights",theme="frost",guardian={name="Krampus"}},{key="SkyCastle",name="Santa\'s Sky Castle",theme="cosmic",guardian={name="Santa"}}},LevelSpeed={16,35,62,82,98,113,130,152,200,222,229.5,244.8,251.1}},
Rewards = {SessionGifts={{minutes=1,kind="Coins",floor=10,incomeSeconds=45},{minutes=3,kind="Speed",floor=45,trainSeconds=30},{minutes=5,kind="Cash",boost=10,mult=2},{minutes=8,kind="Coins",floor=30,incomeSeconds=90},{minutes=11,kind="Speed",floor=105,trainSeconds=60},{minutes=15,kind="Egg",tier="Legendary",sx="Demon"},{minutes=22,kind="Speed",floor=270,trainSeconds=90},{minutes=30,kind="Coins",floor=80,incomeSeconds=150},{minutes=45,kind="Speed",floor=900,trainSeconds=150},{minutes=60,kind="Coins",floor=700,incomeSeconds=420},{minutes=90,kind="Speed",floor=2700,trainSeconds=300}},SessionEvery=30,SessionMax=2000,Daily={{kind="OG",fallback={kind="Coins",floor=50,incomeSeconds=4320}},{kind="Egg",tier="Legendary",sx="Mix"},{kind="Speed",floor=150,trainSeconds=300},{kind="Cash",minutes=60,mult=2},{kind="Egg",tier="Legendary"},{kind="Speed",floor=150,trainSeconds=300},{kind="Egg",tier="Ancient"},{kind="Speed",floor=360,trainSeconds=450},{kind="Cash",minutes=90,mult=2},{kind="Egg",tier="Legendary"},{kind="Speed",floor=360,trainSeconds=450},{kind="Coins",floor=800,incomeSeconds=8640},{kind="Speed",floor=900,trainSeconds=600},{kind="Egg",tier="Astral"},{kind="Egg",tier="Ancient"},{kind="Speed",floor=900,trainSeconds=600},{kind="Coins",floor=2000,incomeSeconds=10800},{kind="Egg",tier="Legendary"},{kind="Speed",floor=2100,trainSeconds=900},{kind="Cash",minutes=120,mult=2},{kind="Cash",minutes=120,mult=2},{kind="Coins",floor=5000,incomeSeconds=12960},{kind="Egg",tier="Legendary"},{kind="Speed",floor=4500,trainSeconds=1200},{kind="Cash",minutes=180,mult=2},{kind="Speed",floor=4500,trainSeconds=1200},{kind="Coins",floor=12000,incomeSeconds=17280},{kind="Egg",tier="Legendary"},{kind="Speed",floor=9000,trainSeconds=1800},{kind="Egg",tier="Omega",look="Secret"}},DailyEgg={kind="Egg",roll=true},DailyEggTiers={{"Legendary",8000},{"Ancient",1500},{"Astral",400},{"Arcane",80},{"Omega",19},{"Flawless",1}},Discovery={RefSeconds=100,IncomeSeconds=300,CoinFloor=25,StatFraction=0.0025,StatFloor=15,Step={1,1.4,2,2.8,4,6}}},
Mutations = {Silver={Name="Silver",Income=1.2,Chance=0.06,TintMix=0.55},Golden={Name="Golden",Income=2.5,Chance=0.04,TintMix=0.6},Rainbow={Name="Rainbow",Income=3.5,Chance=0.01,TintMix=0.5,Rainbow=true},Disco={Name="Disco",Income=2,Fx=true},Storm={Name="Storm",Income=2,Fx=true},Snowy={Name="Snow",Income=2,Fx=true},Gift={Name="",Income=0.000556,Scale=true,NoFuse=true}},
SnowShop = {Title="Snow Shop",Currency="Snowflakes",Active=3,SkipEvery=600,QuestWait=300,MaxFlakes=1000000000,Bank={Per=8,Need={3,5}},Level={Base=15,PerLevel=5,Need={1,2}}},
SpecialPets = {Rigs={SeraphKnight={move="float",pace=0.8,unit=2.104,height=6.311,radius=4.314,bones="root,,0,0,0;arm_50_12_1,root,-0.833,3.018,0;wing_0_30_1,root,-0.357,3.272,0.527;wing_0_34_2,root,-0.323,2.507,0.527;arm_0_12_2,root,0.833,3.018,0;wing_0_30_3,root,0.357,3.272,0.527;wing_0_34_4,root,0.323,2.507,0.527;head_0_10_1,root,0,3.357,0;bob_0_5_1,head_0_10_1,0,3.953,0.51"},InfernoLord={move="float",pace=0.8,unit=1.995,height=5.984,radius=3.177,bones="root,,0,0,0;arm_50_12_1,root,-0.833,3.018,0;wing_0_30_1,root,-0.357,3.272,0.527;wing_0_34_2,root,-0.323,2.507,0.527;arm_0_12_2,root,0.833,3.018,0;wing_0_30_3,root,0.357,3.272,0.527;wing_0_34_4,root,0.323,2.507,0.527;head_0_10_1,root,0,3.357,0;bob_0_5_1,head_0_10_1,0,3.953,0.51"},EquinoxWarden={move="float",pace=0.8,unit=2.104,height=6.311,radius=3.746,bones="root,,0,0,0;arm_50_12_1,root,-0.833,3.018,0;wing_0_30_1,root,-0.357,3.272,0.527;wing_0_34_2,root,-0.323,2.507,0.527;arm_0_12_2,root,0.833,3.018,0;wing_0_30_3,root,0.357,3.272,0.527;wing_0_34_4,root,0.323,2.507,0.527;head_0_10_1,root,0,3.357,0;bob_0_5_1,head_0_10_1,0,3.953,0.51"}},Roster={{key="SeraphKnight",name="Seraph Knight",egg="Angel",tier="Legendary",move="float",family="spirit",body="f6f2e8",belly="fffaf0",accent="ffcf4a",height=6.311},{key="InfernoLord",name="Inferno Lord",egg="Demon",tier="Legendary",move="float",family="spirit",body="2b2230",belly="4a1018",accent="c0202e",height=5.984},{key="EquinoxWarden",name="Equinox Warden",egg="Mix",tier="Legendary",move="float",family="spirit",body="f6f2e8",belly="2b2230",accent="ffcf4a",height=6.311}},Bodies={SeraphKnight={},InfernoLord={},EquinoxWarden={}}},
SpecialEggs = {Angel={name="Angel Egg",fx="Royal",value={}},Demon={name="Demon Egg",seconds=21600,fx="Royal",value={ahead=0,below=3}},Mix={name="Ultra Rare Egg",seconds=900,fx="Lightning",value={ahead=1,below=2}}},
WorldSlots = {Meadow=1,Ruins=3,Amber=4,Bloom=5,Frost=9,Storm=10,Copper=11,Jade=13,Ember=14,Crimson=17,Thunder=18,Inferno=19,Starfall=20,Candy=1,Pines=3,Toys=4,Lake=5,Aurora=9,SkyCastle=10},
Xmas = {Year=2026,Month=12,LastDay=24,GiftCooldown=600,Unlimited={[7182077149]=true},PerPlayer=3,InboxMax=40,FreePerDay=3,FreeCooldown=900,DevBots={"TestBot 1","TestBot 2","TestBot 3"},CoinPct={lo=1,hi=10,power=2.5},SpeedPct={lo=10,hi=20,power=2.5},SpeedWindow=1800,SenderSeconds=300,BoostMinutes=5,SenderSteps={{"Cash"},{"Train"},{"Hatch"},{"Coins","Speed"},{"Cash"},{"Train"}},Loot={{kind="Coins",weight=5817},{kind="Speed",weight=3428},{kind="Egg",weight=510,tiers={{"Legendary",400},{"Ancient",100},{"Astral",10}}},{kind="Pet",weight=170,tiers={{"Legendary",150},{"Ancient",20}}},{kind="Pen",weight=20},{kind="Trail",weight=20},{kind="Treadmill",weight=20},{kind="SpeedPass",weight=10},{kind="VipPass",weight=5}},Special={}},
Admins = {GroupRankMin=254,AllowInStudio=true,UserIds={7182077149},Testers={}},
Monetization = {Enabled=true,MockPurchasesInStudio=true,UniverseId=10777897914,MoneyPass={Id=2092973549,RefPrice=299,Verified=true,Multiplier=2},HatchSpeedPass={Id=2093357648,RefPrice=349,Verified=true,Multiplier=2},VipPass={Id=2095886266,RefPrice=399,Verified=true,Money=0.5,Hatch=0.5},VipGift={HatchMinutes=10,TrainMinutes=10},MoneyLadder={{Mult=1.25,Id=3740802567,RefPrice=9},{Mult=1.5,Id=3740802591,RefPrice=29},{Mult=1.75,Id=3740802625,RefPrice=79},{Mult=2,Id=3740802661,RefPrice=179}},GrowthLadder={{Mult=1.25,Id=3740802693,RefPrice=9},{Mult=1.5,Id=3740802957,RefPrice=29},{Mult=1.75,Id=3740802764,RefPrice=99},{Mult=2,Id=3740802791,RefPrice=199}},LaddersVerified=true,SnowPass={Id=2108673055,RefPrice=299,Verified=true,Multiplier=2},TrainingMultipliers={2,4,8,16,32,64,128,256,512,1024,2048,4096},SpeedPasses={{Id=2096743548,RefPrice=3},{Id=2094125650,RefPrice=7},{Id=2093663558,RefPrice=20},{Id=2094599697,RefPrice=29},{Id=2093291635,RefPrice=59},{Id=2096845547,RefPrice=99},{Id=2093969601,RefPrice=149},{Id=2097095412,RefPrice=225},{Id=2093255630,RefPrice=375},{Id=2092805580,RefPrice=489},{Id=2096443629,RefPrice=715},{Id=2093699492,RefPrice=1035}},TrainingPassVerified=true,Treadmill={{Id=3734410850,RefPrice=15},{Id=3734410874,RefPrice=29},{Id=3734410895,RefPrice=55},{Id=3734410919,RefPrice=89},{Id=3734410939,RefPrice=149},{Id=3734410962,RefPrice=225},{Id=3734410982,RefPrice=375},{Id=3734411001,RefPrice=599},{Id=3734411020,RefPrice=975},{Id=3734411041,RefPrice=1170},{Id=3734411059,RefPrice=1315},{Id=3741755096,RefPrice=1495},{Id=3741755105,RefPrice=1695},{Id=3741755114,RefPrice=1895},{Id=3741755126,RefPrice=2195},{Id=3741755138,RefPrice=2495},{Id=3741755162,RefPrice=2995}},StationProductsVerified=true,Pen={{Capacity=2,Id=0,RefPrice=9},{Capacity=3,Id=0,RefPrice=15},{Capacity=4,Id=0,RefPrice=25},{Capacity=5,Id=0,RefPrice=35},{Capacity=6,Id=3734411083,RefPrice=49},{Capacity=7,Id=3734411104,RefPrice=65},{Capacity=8,Id=3734411126,RefPrice=85},{Capacity=9,Id=3734411145,RefPrice=109},{Capacity=10,Id=3734411163,RefPrice=139},{Capacity=11,Id=3734411183,RefPrice=179},{Capacity=12,Id=3734411206,RefPrice=229},{Capacity=13,Id=3734411222,RefPrice=279},{Capacity=14,Id=3734411241,RefPrice=349},{Capacity=15,Id=3734411259,RefPrice=429},{Capacity=16,Id=3734411271,RefPrice=529},{Capacity=17,Id=3734411288,RefPrice=649},{Capacity=18,Id=3734411297,RefPrice=799},{Capacity=19,Id=3734412573,RefPrice=999},{Capacity=20,Id=3734411320,RefPrice=1199}},PenProductsVerified=true,Packs={Speed={{Id=3734411535,RefPrice=79},{Id=3734411552,RefPrice=249},{Id=3734411575,RefPrice=699},{Id=3734411589,RefPrice=1499},{Id=3734411612,RefPrice=1999},{Id=3734411630,RefPrice=2999}},Money={{Id=3734411653,RefPrice=49},{Id=3734411674,RefPrice=99},{Id=3734411693,RefPrice=249},{Id=3734411715,RefPrice=499},{Id=3734411739,RefPrice=799}}},PacksVerified=true,Rescue={Speed={{Id=3734411763,RefPrice=49},{Id=3734411788,RefPrice=249},{Id=3734411815,RefPrice=449},{Id=3734411842,RefPrice=999},{Id=3734411874,RefPrice=2999}}},RescueVerified=true,Potions={Disco={{Id=3734411896,Count=1,RefPrice=49},{Id=3734411912,Count=20,RefPrice=699},{Id=3734411939,Count=50,RefPrice=1499}},Golden={{Id=0,Count=1,RefPrice=79}},Rainbow={{Id=0,Count=1,RefPrice=149}},Storm={{Id=3741942690,Count=1,RefPrice=89}}},PotionsVerified=true,PotionDeal={Id=3741584512,RefPrice=39,Kind="Disco",Seconds=30,MinTier="Legendary"},Trails={{Id=3734411335,RefPrice=9},{Id=3734411351,RefPrice=15},{Id=3734411366,RefPrice=25},{Id=3734411389,RefPrice=39},{Id=3734411406,RefPrice=59},{Id=3734411422,RefPrice=89},{Id=3734411440,RefPrice=149},{Id=3734411456,RefPrice=265},{Id=3734411476,RefPrice=449},{Id=3734411497,RefPrice=749},{Id=3734411514,RefPrice=899},{Id=3741755175,RefPrice=999},{Id=3741755189,RefPrice=1199},{Id=3741755204,RefPrice=1499},{Id=3741755215,RefPrice=1799}},TrailsVerified=true,InstantHatch={{Id=3734411959,MaxSeconds=300,RefPrice=5},{Id=3734411975,MaxSeconds=900,RefPrice=9},{Id=3734411995,MaxSeconds=1800,RefPrice=19},{Id=3734412018,MaxSeconds=3600,RefPrice=29},{Id=3734412038,MaxSeconds=7200,RefPrice=39},{Id=3734412066,MaxSeconds=14400,RefPrice=99},{Id=3734412091,MaxSeconds=28800,RefPrice=199},{Id=3734412116,MaxSeconds=43200,RefPrice=299},{Id=3734412131,MaxSeconds=86400,RefPrice=399},{Id=3734412153,MaxSeconds=604800,RefPrice=449}},GrowAll={Id=3734412177,RefPrice=199},InstantHatchVerified=true,StarterPack={Id=3734412199,RefPrice=19,Verified=true,InShop=false,Hours=72,Egg="Legendary",EggQuality=33.13,CashMinutes=30,Coins=100000,SpeedTier=1},XmasPack={Id=3740188824,RefPrice=39,Verified=true,InShop=false,Special="Mix",Egg="Legendary",EggQuality=35.44,CashMinutes=60,MoneyPack=1},XmasPass={Id=3741068049,RefPrice=89,Verified=true},OfflineX2={Id=3734412221,RefPrice=45,Verified=true},GrowthBoost={Id=3734412246,RefPrice=19,Verified=true,Minutes=5,Placement=0},TrainBoost={Id=3737230173,RefPrice=19,Verified=true,Minutes=5,Placement=0}},
Titles = {Stats={"cps","speed"},Words={cps="RICHEST",speed="FASTEST"},Icons={og="crown",vip="vip",xmas="gift",cps="cash",speed="speed",admin="bolt"},XmasText="XMAS 2026",AdminText="ADMIN",Default="auto"},
Potions = {Mutation={Disco="Disco",Storm="Storm",Snow="Snowy",Golden="Golden",Rainbow="Rainbow"},Chance={Snow=0.1},DisplayName={Storm="Storm Mutation",Snow="Snow Mutation",Disco="Disco Mutation"},nil,"has_mutation","weaker_potion",nil,"bad_potion"},
Boosts = {KINDS={"Hatch","Train","Speed"}},
Difficulty = {CELL=96,COLUMNS=4,Steps={{name="Easy"},{name="Normal"},{name="Hard"},{name="Brutal"},{name="Insane"},{name="Nightmare"},{name="Impossible"}}},
Bats = {Names={"Wooden Club","Ruin Mace","Amber Branch","Lightning Rod","Rose Thorn","Frost Club","Steam Bat","Jade Dragon","Magma Club","Galaxy Bat","Crimson Axe","Thunder Hammer","Infernal Club","Star Scepter"},2,-1},
PortalDrop = {Leap=0.5,Tunnel=1.3,Sky=140,Back=45,Fall=1.4,Land=1,Spread=6,ImpactNear=600,0,0,0,nil,nil},
OfferSlots = {Groups={"A","B","C","D","E"},ROTATE=30,MAX_LOOKS=4,MAX_PARTIES=2,Kinds={Growth=true,Money=true,Speed=true,Trail=true,Treadmill=true,Pen=true,Look=true,Vip=true,Party=true}},
SnowMissions = {KINDS={"bank","level","tier","train","hit","trap"}}
}

	GameData.Economy.TrailsForSale = 11
	GameData.Inferred = {}

	GameData.Formulas = {
		Round = function(value)
			if type(value) ~= "number" or value ~= value or value < 0 then
				return 0
			end
			if value >= 9000000000000000 then
				return value
			end
			return math.floor(value + 0.5)
		end,
		PenCost = function(capacity)
			local pen = GameData.Economy.Upgrades.Pen
			if type(capacity) ~= "number" or capacity < 2 or pen.MaxCapacity < capacity then
				return math.huge
			end
			return pen.Costs[math.floor(capacity) - 1] or math.huge
		end,
		StageCost = function(family, stage)
			local upgrade = GameData.Economy.Upgrades[family]
			if not upgrade or type(stage) ~= "number" or stage < 1 or upgrade.MaxStage < stage then
				return math.huge
			end
			return upgrade.Costs[math.floor(stage)] or math.huge
		end,
		NextUpgrade = function(family, current)
			local upgrades = GameData.Economy.Upgrades
			current = tonumber(current) or 0
			if family == "Pen" then
				if upgrades.Pen.MaxCapacity <= current then
					return nil, nil
				end
				return current + 1, GameData.Formulas.PenCost(current + 1)
			end
			local upgrade = upgrades[family]
			if not upgrade or upgrade.MaxStage <= current then
				return nil, nil
			end
			return current + 1, GameData.Formulas.StageCost(family, current + 1)
		end,
		UtcDate = function(now)
			return os.date("!%Y-%m-%d", math.floor(now))
		end,
		CanClaimDaily = function(daily, now)
			if type(daily) ~= "table" then
				return false
			end
			return daily.last ~= GameData.Formulas.UtcDate(now)
		end,
		SessionGift = function(index)
			local gifts = GameData.Rewards.SessionGifts
			if gifts[index] then
				return gifts[index]
			end
			local extra = index - #gifts
			return {minutes = gifts[#gifts].minutes + GameData.Rewards.SessionEvery * extra}
		end,
		EffectiveNeed = function(orb)
			return tonumber(orb.need) or 0
		end,
		Progress = function(orb, now)
			local value = tonumber(orb.acc) or 0
			if tonumber(orb.start) then
				value += math.max(0, now - orb.start) * (tonumber(orb.rate) or 1)
			end
			return value
		end,
		IsReady = function(orb, now)
			return GameData.Formulas.Progress(orb, now) >= GameData.Formulas.EffectiveNeed(orb)
		end,
		Key = function(kind, species, uid)
			return kind .. ":" .. species .. "|" .. tostring(uid or "")
		end,
		RankOf = function(tier)
			return GameData.Species.RarityRank[tier]
		end
	}

	local RemoteSchema = {
		Remotes = {
			Action = {path = "ReplicatedStorage.WildboundNet.Action", kind = "RemoteFunction", params = {{name = "action", type = "string"}, {name = "arguments", type = "variadic"}}, minInterval = 0.1, status = "verified"},
			State = {path = "ReplicatedStorage.WildboundNet.State", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
			Fx = {path = "ReplicatedStorage.WildboundNet.Fx", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
			Plots = {path = "ReplicatedStorage.WildboundNet.Plots", kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"}
		},
		Actions = {
			PickUp = {params = {{name = "creatureId", type = "string"}}, minInterval = 0.25, status = "verified"},
			Hold = {params = {{name = "itemKey", type = "string?"}}, minInterval = 0.25, status = "verified"},
			PlaceItem = {params = {{name = "itemKey", type = "string?"}, {name = "x", type = "number"}, {name = "z", type = "number"}}, minInterval = 0.25, status = "verified"},
			Hatch = {params = {{name = "orbUid", type = "string"}}, minInterval = 0.25, status = "verified"},
			EquipBest = {params = {{name = "unused", type = "nil"}}, minInterval = 1, status = "verified"},
			Upgrade = {params = {{name = "family", type = "string", values = {"Pen", "SpeedStation"}}}, minInterval = 0.5, status = "verified"},
			TrainStart = {params = {{name = "station", type = "string", values = {"Speed", "Admin"}}}, minInterval = 0.5, status = "verified"},
			TrainStop = {params = {}, minInterval = 0.5, status = "verified"},
			ClaimDaily = {params = {}, minInterval = 1, status = "verified"},
			ClaimGift = {params = {{name = "giftIndex", type = "number"}}, minInterval = 1, status = "verified"},
			ClaimAll = {params = {}, minInterval = 1, status = "verified"},
			TrainTap = {params = {{name = "tapId", type = "unknown"}}, minInterval = 0.1, status = "unverified"},
			Fuse = {params = {{name = "a", type = "unknown"}, {name = "b", type = "unknown"}, {name = "c", type = "unknown"}}, minInterval = 0.5, status = "unverified"},
			SellMany = {params = {{name = "uids", type = "table<string>"}}, minInterval = 1, status = "verified"},
			BuyTrail = {params = {{name = "trailIndex", type = "number"}}, minInterval = 0.5, status = "verified"},
			EventAsk = {params = {}, minInterval = 1, status = "unverified"},
			XmasDoor = {params = {{name = "day", type = "number"}}, minInterval = 1, status = "unverified"}
		}
	}

	local Config = {
		MaxPlacePerJob = 6,
		PlaceAttempts = 6,
		SpotSpacingExtra = 3,
		PickupStandOffset = 3,
		JobTimeout = 40,
		PickupJobTimeout = 120,
		ChaseSeconds = 30,
		PickupReach = 8,
		PickupAttempts = 4,
		MaxMethodSwitches = 5,
		MinTweenSpeed = 16
	}

	local Priority = {ManualClick = 100, ManualButton = 90, Place = 60, Hatch = 50, Pickup = 40, Train = 10}

	local MovementMethods = {"Teleport", "Tween", "Click To Move"}
	local TeleportTargets = {"Own Pen", "Speed Pad"}

	local connections = {}
	local generation = {}
	local toggleObjects = {}
	local notified = {}
	local lastFire = {}
	local unloaded = false
	local statsDirty = true
	local statConnections = {}
	local leaderstatsFolder = nil
	local heldKey = nil
	local spotCursor = 0
	local blacklist = {}
	local queue = {}
	local currentJob = nil
	local originCFrame = nil
	local lastServed = {}
	local marker = nil
	local lastInvalidNotify = 0
	local selectedTarget = "Own Pen"
	local masterApplied = {}
	local idleConn = nil
	local storeModule = nil
	local remotes = {}
	local missingRemotes = {}

	local state = {
		method = "Teleport",
		clickDestination = false,
		showMarker = true,
		pathfinding = false,
		tweenSpeed = 60,
		arriveDistance = 4,
		moveTimeout = 15,
		returnToOrigin = false,
		pickupRarity = "Astral",
		sellRarity = nil,
		pickupStatus = "Idle",
		lastPickupError = "None",
		sellOnlyWhenFull = true,
		useWalkSpeed = true,
		maxLoose = 3,
		trainSeconds = 30,
		farmDelay = 1,
		equipDelay = 20,
		upgradeDelay = 2,
		claimDelay = 5,
		placePets = true,
		claimedGifts = {},
		giftCursor = 1,
		lastClaimAll = 0,
		dailyRetryAt = 0
	}

	local function resolve(root, ...)
		local node = root
		for _, name in ipairs({...}) do
			if typeof(node) ~= "Instance" then
				return nil
			end
			node = node:FindFirstChild(name)
		end
		return node
	end

	local function resolvePath(path)
		local parts = string.split(path, ".")
		local node = game
		for index, name in ipairs(parts) do
			if index == 1 and name == "ReplicatedStorage" then
				node = ReplicatedStorage
			else
				node = node:FindFirstChild(name)
			end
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
		local packed = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(packed, 1, packed.n))
			end
			remote:FireServer(table.unpack(packed, 1, packed.n))
			return true
		end)
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then
			return nil, nil, nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			return character, humanoid, root
		end
		return nil, nil, nil
	end

	local function notify(title, content, duration)
		pcall(function()
			Gui:Notify({Title = title, Content = content, Duration = duration or 3})
		end)
	end

	local function notifyOnce(key, title, content)
		if notified[key] then
			return
		end
		notified[key] = true
		notify(title, content, 4)
	end

	local function setParagraph(paragraph, text)
		if type(paragraph) ~= "table" or type(paragraph.SetContent) ~= "function" then
			return
		end
		pcall(paragraph.SetContent, paragraph, text)
	end

	local function act(name, ...)
		local schema = RemoteSchema.Actions[name]
		if not schema or schema.status ~= "verified" then
			notifyOnce("unverified_" .. tostring(name), "Unverified", "Unverified: needs more data")
			return false, {ok = false, err = "unverified"}
		end
		if not remotes.Action or not remotes.Action.Parent then
			remotes.Action = resolvePath(RemoteSchema.Remotes.Action.path)
			if not remotes.Action then
				notifyOnce("missing_Action", "Remote Missing", "WildboundNet.Action was not found")
				return false, {ok = false, err = "missing_remote"}
			end
		end
		local remaining = schema.minInterval - (os.clock() - (lastFire[name] or 0))
		if remaining > 0 then
			task.wait(remaining)
		end
		lastFire[name] = os.clock()
		local okCall, result = fire(remotes.Action, name, ...)
		if not okCall then
			return false, {ok = false, err = "server_error"}
		end
		if type(result) == "table" then
			local success = result.ok == true or (result.ok == nil and result.err == nil)
			return success, result
		end
		if result == nil or result == false then
			return false, {ok = false, err = "rejected"}
		end
		return true, {ok = true, value = result}
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local myGeneration = generation[name]
		if not isActive then
			return
		end
		task.spawn(function()
			while generation[name] == myGeneration and not unloaded do
				pcall(fn)
				local okInterval, interval = pcall(intervalFn)
				interval = okInterval and tonumber(interval) or 0.5
				task.wait(math.max(0.05, interval) + math.random() * 0.05)
			end
		end)
	end

	local function getStore()
		if storeModule then
			return storeModule
		end
		local ok, module = pcall(function()
			local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
			local client = scripts and scripts:FindFirstChild("WildboundClient")
			local store = client and client:FindFirstChild("Store")
			return store and require(store) or nil
		end)
		if ok and type(module) == "table" then
			storeModule = module
		end
		return storeModule
	end

	local function getData()
		local store = getStore()
		if store and type(store.data) == "table" then
			return store.data, store
		end
		return nil, store
	end

	for name, schema in pairs(RemoteSchema.Remotes) do
		local remote = resolvePath(schema.path)
		if remote then
			remotes[name] = remote
		else
			table.insert(missingRemotes, name)
		end
	end

	local rosterByKey = {}
	for _, pet in ipairs(GameData.Roster) do
		rosterByKey[pet.key] = pet
	end

	local function formatNumber(value)
		if type(value) ~= "number" then
			return tostring(value)
		end
		if value ~= value or value == math.huge or value == -math.huge then
			return tostring(value)
		end
		if math.abs(value) >= 1e15 then
			return string.format("%.3e", value)
		end
		local text
		if value == math.floor(value) then
			text = string.format("%d", value)
		else
			text = string.format("%.2f", value)
		end
		local sign, whole, rest = string.match(text, "^(-?)(%d+)(.*)$")
		if not whole then
			return text
		end
		local grouped = (string.gsub(string.reverse(whole), "(%d%d%d)", "%1,"))
		whole = string.reverse(grouped)
		if string.sub(whole, 1, 1) == "," then
			whole = string.sub(whole, 2)
		end
		return sign .. whole .. rest
	end

	local tierLookup = {}
	for _, tier in ipairs(GameData.Species.Tiers) do
		tierLookup[string.lower(tier)] = tier
	end
	for internal, display in pairs(GameData.Species.TierNames) do
		tierLookup[string.lower(display)] = internal
	end

	local function normalizeTier(value)
		if type(value) == "number" then
			return GameData.Species.Tiers[math.floor(value)]
		end
		if type(value) == "string" then
			return tierLookup[string.lower(value)]
		end
		return nil
	end

	local function tierDisplay(tier)
		if not tier then
			return "Any"
		end
		return GameData.Species.TierNames[tier] or tier
	end

	local PickupRarityOptions = {"Any"}
	local SellRarityOptions = {"None"}
	for _, tier in ipairs(GameData.Species.Tiers) do
		table.insert(PickupRarityOptions, tierDisplay(tier))
		table.insert(SellRarityOptions, tierDisplay(tier))
	end

	local function singleOption(option)
		if type(option) ~= "table" then
			return option
		end
		if option[1] ~= nil then
			return option[1]
		end
		for key, selected in pairs(option) do
			if selected == true then
				return key
			end
		end
		return nil
	end

	local function firstOption(option, allowed, fallback)
		local value = singleOption(option)
		if type(value) == "string" and table.find(allowed, value) then
			return value
		end
		return fallback
	end

	local function tierFromOption(option)
		return normalizeTier(singleOption(option))
	end

	local tierAttributes = {"Rarity", "Tier", "rarity", "tier", "Rar", "rar"}

	local function creatureTier(creature)
		for _, attribute in ipairs(tierAttributes) do
			local tier = normalizeTier(creature:GetAttribute(attribute))
			if tier then
				return tier
			end
		end
		local species = creature:GetAttribute("Species") or creature:GetAttribute("species") or creature:GetAttribute("Sp")
		local pet = rosterByKey[species]
		if pet then
			return normalizeTier(pet.tier)
		end
		return nil
	end

	local function petTier(pet)
		local tier = normalizeTier(pet.rar) or normalizeTier(pet.rarity) or normalizeTier(pet.tier)
		if tier then
			return tier
		end
		local roster = rosterByKey[pet.sp]
		return roster and normalizeTier(roster.tier) or nil
	end

	local function tierRank(tier)
		return tier and GameData.Species.RarityRank[tier] or 0
	end

	local function rarityAllowed(creature)
		if not state.pickupRarity then
			return true
		end
		return tierRank(creatureTier(creature)) >= tierRank(state.pickupRarity)
	end

	local function travelSpeed(humanoid)
		local speed = state.tweenSpeed
		if state.useWalkSpeed and humanoid then
			speed = humanoid.WalkSpeed
		end
		return math.max(Config.MinTweenSpeed, tonumber(speed) or Config.MinTweenSpeed)
	end

	local function creatureFolder()
		return resolve(ReplicatedStorage, "WildboundState", "Creatures")
	end

	local function pickupStillValid(name)
		local folder = creatureFolder()
		local creature = folder and folder:FindFirstChild(name)
		if not creature then
			return false
		end
		if creature:GetAttribute("Fetched") == true then
			return false
		end
		return rarityAllowed(creature)
	end

	local function getOwnPen()
		local plots = resolve(Workspace, "WildboundWorld", "Home", "Plots")
		if not plots then
			return nil, nil
		end
		for _, plot in ipairs(plots:GetChildren()) do
			if plot:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
				local area = plot:FindFirstChild("PenArea", true)
				if area and area:IsA("BasePart") then
					return plot, area
				end
				return plot, nil
			end
		end
		return nil, nil
	end

	local function penTop(area)
		return area.CFrame * CFrame.new(0, area.Size.Y / 2, 0)
	end

	local function insidePen(area)
		local _, _, root = getCharacter()
		if not root then
			return false
		end
		local localPosition = penTop(area):PointToObjectSpace(root.Position)
		return math.abs(localPosition.X) <= area.Size.X / 2 and math.abs(localPosition.Z) <= area.Size.Z / 2 and localPosition.Y >= -4 and localPosition.Y <= 30
	end

	local function standOffset()
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			return humanoid.HipHeight + root.Size.Y / 2
		end
		return 3
	end

	local function nextSpot(area)
		local hatch = GameData.Economy.Hatch
		local margin = hatch.PenMargin + 0.5
		local halfX = area.Size.X / 2
		local halfZ = area.Size.Z / 2
		local limitX = math.max(0, halfX - math.min(margin, halfX * 0.8))
		local limitZ = math.max(0, halfZ - math.min(margin, halfZ * 0.8))
		local spacing = hatch.MinGap + Config.SpotSpacingExtra
		for _ = 1, 400 do
			spotCursor += 1
			local radius = spacing * math.sqrt(spotCursor)
			local angle = spotCursor * 2.399963
			local x = radius * math.cos(angle)
			local z = radius * math.sin(angle)
			if math.abs(x) <= limitX and math.abs(z) <= limitZ then
				return x, z
			end
		end
		spotCursor = 0
		return 0, 0
	end

	local function creaturePosition(creature)
		local from = creature:GetAttribute("From")
		local target = creature:GetAttribute("To")
		if typeof(target) ~= "Vector3" then
			return nil
		end
		local startedAt = tonumber(creature:GetAttribute("T0")) or 0
		local duration = tonumber(creature:GetAttribute("Dur")) or 0
		if typeof(from) == "Vector3" and duration > 0 then
			local alpha = (Workspace:GetServerTimeNow() - startedAt) / duration
			if alpha < 1 then
				return from:Lerp(target, math.max(0, alpha))
			end
		end
		return target
	end

	local function setMarker(position)
		if not state.showMarker then
			return
		end
		if not marker or not marker.Parent then
			marker = Instance.new("Part")
			marker.Name = "DestinationMarker"
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Material = Enum.Material.Neon
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Color = Color3.fromRGB(0, 150, 170)
			marker.Transparency = 1
			marker.Parent = Workspace
		end
		marker.Position = position
		marker.Transparency = 0.2
	end

	local function hideMarker()
		if marker and marker.Parent then
			marker.Transparency = 1
		end
	end

	local movementToken = 0
	local pickupOrigin = nil
	local activeTween = nil

	local function stopMovement()
		movementToken += 1
		if activeTween then
			local tween = activeTween
			activeTween = nil
			pcall(function()
				tween:Cancel()
			end)
		end
		local _, humanoid, root = getCharacter()
		if humanoid and root then
			pcall(function()
				humanoid:MoveTo(root.Position)
			end)
		end
	end

	local function moveOnce(position, options, method)
		local job = options.job
		local arrive = options.arrive or state.arriveDistance
		local forced = options.method ~= nil
		local _, _, startRoot = getCharacter()
		if not startRoot then
			return false, false
		end
		local switched = false
		local function aborted()
			if unloaded or (job and job.cancelled) then
				return true
			end
			if not forced and state.method ~= method then
				switched = true
				return true
			end
			return false
		end
		local function reached()
			local _, _, currentRoot = getCharacter()
			return currentRoot ~= nil and (currentRoot.Position - position).Magnitude <= arrive
		end
		stopMovement()
		local token = movementToken
		local function tweenTo()
			local _, currentHumanoid, currentRoot = getCharacter()
			if not currentRoot then
				return false
			end
			local distance = (currentRoot.Position - position).Magnitude
			local speed = travelSpeed(currentHumanoid)
			local duration = math.max(0.05, distance / speed)
			local orientation = currentRoot.CFrame - currentRoot.CFrame.Position
			local tween = TweenService:Create(currentRoot, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position) * orientation})
			activeTween = tween
			local finished = false
			local completedConn = tween.Completed:Connect(function(playbackState)
				if playbackState == Enum.PlaybackState.Completed then
					finished = true
				end
			end)
			tween:Play()
			local startedAt = os.clock()
			while not finished and not aborted() and token == movementToken and os.clock() - startedAt < duration + 2 do
				task.wait(0.03)
			end
			completedConn:Disconnect()
			if not finished then
				pcall(function()
					tween:Cancel()
				end)
			end
			if activeTween == tween then
				activeTween = nil
			end
			pcall(function()
				tween:Destroy()
			end)
			local _, _, endRoot = getCharacter()
			if endRoot then
				pcall(function()
					endRoot.AssemblyLinearVelocity = Vector3.zero
				end)
			end
			return finished and reached()
		end
		local function walkTo()
			local deadline = os.clock() + state.moveTimeout
			local waypoints = nil
			if state.pathfinding then
				local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
				local _, _, pathRoot = getCharacter()
				local okPath = pathRoot and pcall(function()
					path:ComputeAsync(pathRoot.Position, position)
				end)
				if okPath and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
				end
			end
			local lastIssue = 0
			local waypointIndex = 1
			while os.clock() < deadline and not aborted() and token == movementToken do
				local _, currentHumanoid, currentRoot = getCharacter()
				if not currentRoot then
					return false
				end
				if reached() then
					return true
				end
				local goal = position
				if waypoints and waypoints[waypointIndex] then
					goal = waypoints[waypointIndex].Position
					if (currentRoot.Position - goal).Magnitude < 4 then
						if waypoints[waypointIndex].Action == Enum.PathWaypointAction.Jump then
							currentHumanoid.Jump = true
						end
						waypointIndex += 1
						lastIssue = 0
					end
				end
				if os.clock() - lastIssue >= 1.5 then
					lastIssue = os.clock()
					currentHumanoid:MoveTo(goal)
				end
				task.wait(0.1)
			end
			return reached()
		end
		local result = false
		if method == "Teleport" then
			local _, _, currentRoot = getCharacter()
			if currentRoot then
				local orientation = currentRoot.CFrame - currentRoot.CFrame.Position
				currentRoot.CFrame = CFrame.new(position) * orientation
				currentRoot.AssemblyLinearVelocity = Vector3.zero
				task.wait(0.05)
			end
			result = reached()
		elseif method == "Tween" then
			result = tweenTo()
		else
			result = walkTo()
			if not result and not aborted() and token == movementToken then
				result = tweenTo()
			end
		end
		if token == movementToken then
			local _, humanoid, root = getCharacter()
			if humanoid and root then
				pcall(function()
					humanoid:MoveTo(root.Position)
				end)
			end
		end
		return result, switched
	end

	local function moveTo(position, options)
		options = options or {}
		local result = false
		for _ = 1, Config.MaxMethodSwitches do
			local method = options.method or state.method
			local switched
			result, switched = moveOnce(position, options, method)
			if not switched or unloaded or (options.job and options.job.cancelled) then
				break
			end
		end
		return result
	end

	local function submitJob(job)
		local dedupeKey = job.owner .. ":" .. tostring(job.key or "")
		if currentJob and currentJob.dedupe == dedupeKey and not currentJob.cancelled then
			return false
		end
		for _, queued in ipairs(queue) do
			if queued.dedupe == dedupeKey then
				return false
			end
		end
		job.dedupe = dedupeKey
		job.cancelled = false
		job.requeued = job.requeued or false
		job.timeout = job.timeout or Config.JobTimeout
		table.insert(queue, job)
		if job.owner == "ManualClick" then
			for index = #queue - 1, 1, -1 do
				if queue[index].owner == "ManualClick" then
					table.remove(queue, index)
				end
			end
			if currentJob and not currentJob.cancelled then
				local interrupted = currentJob
				interrupted.cancelled = true
				if interrupted.owner ~= "ManualClick" and not interrupted.requeued then
					local copy = {}
					for field, value in pairs(interrupted) do
						copy[field] = value
					end
					copy.requeued = true
					copy.cancelled = false
					table.insert(queue, copy)
				end
			end
		end
		return true
	end

	local function removeJobs(owner)
		for index = #queue, 1, -1 do
			if queue[index].owner == owner then
				table.remove(queue, index)
			end
		end
		if currentJob and currentJob.owner == owner then
			currentJob.cancelled = true
		end
	end

	local function higherJobQueued(priority)
		for _, queued in ipairs(queue) do
			if queued.priority > priority then
				return true
			end
		end
		return false
	end

	local function pickJob()
		local best = nil
		for _, job in ipairs(queue) do
			if not best or job.priority > best.priority then
				best = job
			elseif job.priority == best.priority and (lastServed[job.owner] or 0) < (lastServed[best.owner] or 0) then
				best = job
			end
		end
		if best then
			local index = table.find(queue, best)
			if index then
				table.remove(queue, index)
			end
		end
		return best
	end

	local function schedulerTick()
		if currentJob then
			return
		end
		local job = pickJob()
		if not job then
			return
		end
		local _, _, root = getCharacter()
		if not root then
			table.insert(queue, job)
			return
		end
		if not originCFrame then
			originCFrame = root.CFrame
		end
		currentJob = job
		lastServed[job.owner] = os.clock()
		local finished = false
		task.spawn(function()
			pcall(job.run, job)
			finished = true
		end)
		local startedAt = os.clock()
		while not finished and not job.cancelled and not unloaded and os.clock() - startedAt < job.timeout and getCharacter() do
			task.wait(0.05)
		end
		if not finished then
			job.cancelled = true
			stopMovement()
			local grace = os.clock()
			while not finished and os.clock() - grace < 0.6 do
				task.wait(0.05)
			end
		end
		currentJob = nil
		if #queue == 0 and originCFrame then
			if state.returnToOrigin and not job.keepPosition and getCharacter() and not unloaded then
				moveTo(originCFrame.Position, {arrive = 3})
			end
			originCFrame = nil
		end
		hideMarker()
	end

	local function clearAllJobs()
		table.clear(queue)
		if currentJob then
			currentJob.cancelled = true
		end
		stopMovement()
		hideMarker()
	end

	local function looseCount(data)
		local set = {}
		for _, uid in ipairs(type(data.pen) == "table" and data.pen or {}) do
			set[uid] = true
		end
		local count = 0
		for uid, orb in pairs(type(data.orbs) == "table" and data.orbs or {}) do
			if not set[uid] and type(orb) == "table" then
				count += 1
			end
		end
		return count, set
	end

	local function nextLooseItem()
		local data, store = getData()
		if not data then
			return nil
		end
		if store.carry == true then
			return {kind = "carry"}
		end
		local _, set = looseCount(data)
		for uid, orb in pairs(type(data.orbs) == "table" and data.orbs or {}) do
			if not set[uid] and type(orb) == "table" and type(orb.sp) == "string" then
				return {kind = "e", key = GameData.Formulas.Key("e", orb.sp, uid)}
			end
		end
		if state.placePets and type(data.wildlings) == "table" then
			local capacity = type(data.stages) == "table" and data.stages.penCapacity or 0
			local inPen = 0
			for uid in pairs(set) do
				if data.wildlings[uid] then
					inPen += 1
				end
			end
			if inPen < capacity then
				local bestUid, bestPet, bestIncome = nil, nil, -1
				for uid, pet in pairs(data.wildlings) do
					local income = type(pet) == "table" and tonumber(pet.cps) or 0
					if not set[uid] and type(pet) == "table" and type(pet.sp) == "string" and income > bestIncome then
						bestUid, bestPet, bestIncome = uid, pet, income
					end
				end
				if bestUid then
					return {kind = "w", key = GameData.Formulas.Key("w", bestPet.sp, bestUid)}
				end
			end
		end
		return nil
	end

	local placeFailUntil = 0
	local hatchFailUntil = 0

	local function tryPlace(item, area)
		for _ = 1, Config.PlaceAttempts do
			local x, z = nextSpot(area)
			if item.key and heldKey ~= item.key then
				local okHold = act("Hold", item.key)
				if okHold then
					heldKey = item.key
				end
			end
			local ok, result = act("PlaceItem", item.key, x, z)
			if ok then
				heldKey = nil
				return true
			end
			local err = result and result.err
			if err ~= "too_close" and err ~= "bad_spot" and err ~= "on_egg" then
				return false
			end
		end
		return false
	end

	local function goToPen(job, area)
		if insidePen(area) then
			return true
		end
		local top = penTop(area)
		return moveTo(top.Position + Vector3.new(0, standOffset(), 0), {job = job, arrive = 6}) or insidePen(area)
	end

	local function placeJobRun(job)
		local _, area = getOwnPen()
		if not area then
			notifyOnce("no_pen", "Pen Missing", "Your pen area was not found")
			return false
		end
		if not goToPen(job, area) or job.cancelled then
			return false
		end
		local placed = 0
		while placed < Config.MaxPlacePerJob and not job.cancelled do
			local item = nextLooseItem()
			if not item then
				break
			end
			if not tryPlace(item, area) then
				placeFailUntil = os.clock() + 8
				break
			end
			placed += 1
			task.wait(0.35)
		end
		return placed > 0
	end

	local function hatchJobRun(job)
		local _, area = getOwnPen()
		if not area then
			return false
		end
		if not goToPen(job, area) or job.cancelled then
			return false
		end
		local data = getData()
		if not data then
			return false
		end
		local hatched = 0
		local now = os.time()
		for _, uid in ipairs(type(data.pen) == "table" and data.pen or {}) do
			if hatched >= 4 or job.cancelled then
				break
			end
			local orb = type(data.orbs) == "table" and data.orbs[uid]
			if type(orb) == "table" and orb.start and GameData.Formulas.IsReady(orb, now) then
				local ok, result = act("Hatch", uid)
				if ok then
					hatched += 1
					task.wait(0.4)
				elseif result and result.err ~= "not_ready" then
					hatchFailUntil = os.clock() + 8
					break
				end
			end
		end
		return hatched > 0
	end

	local function findEggTarget()
		local folder = creatureFolder()
		local _, _, root = getCharacter()
		if not folder or not root then
			return nil, 0
		end
		local best, bestRank, bestDistance = nil, -1, math.huge
		for _, creature in ipairs(folder:GetChildren()) do
			local owner = creature:GetAttribute("Owner")
			local tutorial = creature:GetAttribute("Tutorial")
			if creature:GetAttribute("Fetched") ~= true and (owner == nil or owner == LocalPlayer.UserId) and (tutorial == nil or tutorial == LocalPlayer.UserId) and (blacklist[creature.Name] or 0) < os.clock() then
				local position = creaturePosition(creature)
				if position and rarityAllowed(creature) then
					local rank = tierRank(creatureTier(creature))
					local distance = (position - root.Position).Magnitude
					if rank > bestRank or (rank == bestRank and distance < bestDistance) then
						best, bestRank, bestDistance = creature.Name, rank, distance
					end
				end
			end
		end
		return best, bestRank
	end

	local function targetPosition(name)
		local plot, area = getOwnPen()
		if name == "Own Pen" and area then
			return penTop(area).Position + Vector3.new(0, standOffset(), 0)
		end
		if name == "Speed Pad" and plot then
			local pad = resolve(plot, "SpeedStation", "Pad")
			if pad and pad:IsA("BasePart") then
				return pad.Position + Vector3.new(0, pad.Size.Y / 2 + standOffset(), 0)
			end
		end
		return nil
	end

	local function settleOnGround(job)
		local deadline = os.clock() + 2.5
		while os.clock() < deadline and not job.cancelled do
			local _, humanoid, root = getCharacter()
			if not humanoid then
				return false
			end
			if humanoid.FloorMaterial ~= Enum.Material.Air then
				task.wait(0.15)
				return true
			end
			root.AssemblyLinearVelocity = Vector3.zero
			task.wait(0.1)
		end
		return false
	end

	local function horizontalDistance(a, b)
		return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
	end

	local function stepToward(root, goal, speed, deltaTime)
		local offset = goal - root.Position
		local distance = offset.Magnitude
		if distance < 0.05 then
			return
		end
		local step = math.min(distance, speed * deltaTime)
		local orientation = root.CFrame - root.CFrame.Position
		root.CFrame = CFrame.new(root.Position + offset.Unit * step) * orientation
		root.AssemblyLinearVelocity = Vector3.zero
	end

	local function chaseCreature(job, name)
		stopMovement()
		local token = movementToken
		local deadline = os.clock() + Config.ChaseSeconds
		local lastIssue = 0
		local lastProgress = os.clock()
		local bestDistance = math.huge
		local fallbackTween = false
		local lastScan = os.clock()
		while os.clock() < deadline and not job.cancelled and not unloaded and token == movementToken do
			local folder = creatureFolder()
			local creature = folder and folder:FindFirstChild(name)
			if not creature or creature:GetAttribute("Fetched") == true then
				return false, "gone"
			end
			if not rarityAllowed(creature) then
				return false, "filtered"
			end
			if os.clock() - lastScan >= 0.4 then
				lastScan = os.clock()
				local better, betterRank = findEggTarget()
				if better and better ~= name and betterRank > tierRank(creatureTier(creature)) then
					return false, "better"
				end
			end
			local position = creaturePosition(creature)
			local _, humanoid, root = getCharacter()
			if not position or not root then
				return false, "lost"
			end
			local flat = horizontalDistance(root.Position, position)
			if flat <= Config.PickupReach and math.abs(root.Position.Y - position.Y) <= 12 then
				pcall(function()
					humanoid:MoveTo(root.Position)
				end)
				return true
			end
			if flat < bestDistance - 1 then
				bestDistance = flat
				lastProgress = os.clock()
			end
			local goal = position + Vector3.new(0, standOffset(), 0)
			local method = state.method
			if method == "Teleport" then
				local orientation = root.CFrame - root.CFrame.Position
				root.CFrame = CFrame.new(goal) * orientation
				root.AssemblyLinearVelocity = Vector3.zero
				RunService.Heartbeat:Wait()
			elseif method == "Tween" or fallbackTween then
				local deltaTime = RunService.Heartbeat:Wait()
				stepToward(root, goal, travelSpeed(humanoid), math.min(deltaTime, 0.1))
			else
				if os.clock() - lastIssue >= 0.2 then
					lastIssue = os.clock()
					humanoid:MoveTo(position)
				end
				if os.clock() - lastProgress > state.moveTimeout then
					fallbackTween = true
				end
				RunService.Heartbeat:Wait()
			end
		end
		return false, "timeout"
	end

	local function deliverCarried(job)
		local _, area = getOwnPen()
		if not area then
			notifyOnce("no_pen", "Pen Missing", "Your pen area was not found")
			return false
		end
		if not goToPen(job, area) or job.cancelled then
			return false
		end
		local data, store = getData()
		if data and store and store.carry == false then
			return true
		end
		local placed = tryPlace({kind = "carry"}, area)
		if not placed then
			placeFailUntil = os.clock() + 8
		end
		return placed
	end

	local function pickupCycle(job)
		job.phase = "chase"
		if not pickupStillValid(job.key) then
			return false
		end
		local picked = false
		local attempts = 0
		while not picked and not job.cancelled and attempts < Config.PickupAttempts do
			state.pickupStatus = "Chasing " .. tostring(job.key)
			local near, reason = chaseCreature(job, job.key)
			if not near then
				if reason == "timeout" or reason == "lost" then
					blacklist[job.key] = os.clock() + 10
				end
				state.pickupStatus = "Target " .. tostring(reason)
				return false
			end
			attempts += 1
			local _, humanoid = getCharacter()
			if humanoid and humanoid.FloorMaterial == Enum.Material.Air then
				settleOnGround(job)
			end
			if job.cancelled then
				return false
			end
			local ok, result = act("PickUp", job.key)
			if ok then
				picked = true
			else
				local err = tostring(result and result.err or "unknown")
				state.lastPickupError = err
				if err ~= "too_far" and err ~= "in_air" then
					blacklist[job.key] = os.clock() + 15
					state.pickupStatus = "Pickup refused"
					return false
				end
				task.wait(0.15)
			end
		end
		if not picked then
			blacklist[job.key] = os.clock() + 10
			return false
		end
		blacklist[job.key] = os.clock() + 5
		job.phase = "deliver"
		state.pickupStatus = "Delivering to pen"
		stopMovement()
		local delivered = deliverCarried(job)
		state.pickupStatus = delivered and "Delivered" or "Delivery pending"
		return true
	end

	local function pickupJobRun(job)
		if not pickupOrigin then
			local _, _, root = getCharacter()
			if root then
				pickupOrigin = root.Position
			end
		end
		local result = pickupCycle(job)
		if pickupOrigin and not job.cancelled and not unloaded and not higherJobQueued(job.priority) then
			state.pickupStatus = "Returning to origin"
			moveTo(pickupOrigin, {job = job, arrive = 3})
		end
		return result
	end

	local function trainJobRun(job)
		local plot = getOwnPen()
		local pad = plot and resolve(plot, "SpeedStation", "Pad")
		if not pad or not pad:IsA("BasePart") then
			notifyOnce("no_pad", "Pad Missing", "Your Speed Station pad was not found")
			return false
		end
		local target = pad.Position + Vector3.new(0, pad.Size.Y / 2 + standOffset(), 0)
		if not moveTo(target, {job = job, arrive = 3}) or job.cancelled then
			return false
		end
		task.wait(0.6)
		if job.cancelled or higherJobQueued(job.priority) then
			return false
		end
		local started, result = act("TrainStart", "Speed")
		if not started and not (result and (result.err == "already_training" or result.err == "training")) then
			return false
		end
		local untilAt = os.clock() + state.trainSeconds
		while os.clock() < untilAt and not job.cancelled and not unloaded and not higherJobQueued(job.priority) do
			task.wait(0.25)
		end
		if job.cancelled or higherJobQueued(job.priority) then
			act("TrainStop")
		end
		return true
	end

	local function pickupTick()
		local data, store = getData()
		if not data then
			notifyOnce("no_store", "Game Data", "Client store not readable; pickup runs without carry and loose-egg checks")
		elseif store.carry == true or looseCount(data) >= state.maxLoose then
			if os.clock() >= placeFailUntil and nextLooseItem() then
				state.pickupStatus = store.carry == true and "Delivering carried egg" or "Placing loose eggs"
				submitJob({owner = "Place", key = "place", priority = Priority.Place, run = placeJobRun})
			else
				state.pickupStatus = "Waiting: pen full or place failed"
			end
			return
		end
		local id = findEggTarget()
		if id then
			submitJob({owner = "Pickup", key = id, priority = Priority.Pickup, keepPosition = true, timeout = Config.PickupJobTimeout, run = pickupJobRun})
		elseif not (currentJob and currentJob.owner == "Pickup") then
			state.pickupStatus = "No egg found for " .. tierDisplay(state.pickupRarity)
		end
	end

	local function placeTick()
		if os.clock() < placeFailUntil or not nextLooseItem() then
			return
		end
		submitJob({owner = "Place", key = "place", priority = Priority.Place, run = placeJobRun})
	end

	local function hatchTick()
		local data = getData()
		if not data or os.clock() < hatchFailUntil then
			return
		end
		local now = os.time()
		for _, uid in ipairs(type(data.pen) == "table" and data.pen or {}) do
			local orb = type(data.orbs) == "table" and data.orbs[uid]
			if type(orb) == "table" and orb.start and GameData.Formulas.IsReady(orb, now) then
				submitJob({owner = "Hatch", key = "hatch", priority = Priority.Hatch, run = hatchJobRun})
				return
			end
		end
	end

	local function trainTick()
		local data, store = getData()
		if not data or store.carry == true or higherJobQueued(Priority.Train) then
			return
		end
		submitJob({owner = "Train", key = "train", priority = Priority.Train, keepPosition = true, timeout = state.trainSeconds + 20, run = trainJobRun})
	end

	local function equipTick()
		local data = getData()
		if data and type(data.wildlings) == "table" and next(data.wildlings) ~= nil then
			act("EquipBest", nil)
		end
	end

	local upgradeFlags = {Pen = false, SpeedStation = false, Trail = false}

	local function upgradeTick()
		local data = getData()
		if not data or type(data.coins) ~= "number" or type(data.stages) ~= "table" then
			return
		end
		local levels = {Pen = tonumber(data.stages.penCapacity) or 0, SpeedStation = tonumber(data.stages.speedStation) or 0}
		for _, family in ipairs({"Pen", "SpeedStation"}) do
			if upgradeFlags[family] then
				local nextLevel, cost = GameData.Formulas.NextUpgrade(family, levels[family])
				if nextLevel and cost and cost ~= math.huge and data.coins >= cost then
					act("Upgrade", family)
					return
				end
			end
		end
		if upgradeFlags.Trail then
			local owned = {}
			for _, index in ipairs(type(data.stages.trails) == "table" and data.stages.trails or {}) do
				if type(index) == "number" then
					owned[index] = true
				end
			end
			local limit = math.min(#GameData.Economy.Trails, GameData.Economy.TrailsForSale)
			for index = 1, limit do
				if not owned[index] then
					local trail = GameData.Economy.Trails[index]
					if trail and data.coins >= trail.cost then
						act("BuyTrail", index)
					end
					return
				end
			end
		end
	end

	local function sellAllowed(pet)
		if not state.sellRarity then
			return false
		end
		return petTier(pet) == state.sellRarity
	end

	local function collectSellList()
		local data = getData()
		local list = {}
		if not data or type(data.wildlings) ~= "table" then
			return list
		end
		local _, set = looseCount(data)
		if state.sellOnlyWhenFull then
			local inPen = 0
			for uid in pairs(set) do
				if data.wildlings[uid] then
					inPen += 1
				end
			end
			if inPen < (type(data.stages) == "table" and data.stages.penCapacity or 0) then
				return list
			end
		end
		for uid, pet in pairs(data.wildlings) do
			if #list < 50 and not set[uid] and type(pet) == "table" and type(pet.sp) == "string" and sellAllowed(pet) then
				table.insert(list, uid)
			end
		end
		return list
	end

	local function sellTick()
		local list = collectSellList()
		if #list > 0 then
			act("SellMany", list)
		end
	end

	local function claimTick()
		local data, store = getData()
		if not data then
			return
		end
		local now = Workspace:GetServerTimeNow()
		if GameData.Formulas.CanClaimDaily(data.daily, now) then
			if os.clock() >= state.dailyRetryAt then
				local ok = act("ClaimDaily")
				if not ok then
					state.dailyRetryAt = os.clock() + 60
				end
				return
			end
		end
		while state.claimedGifts[state.giftCursor] do
			state.giftCursor += 1
		end
		local online = 0
		if store and type(store.OnlineSeconds) == "function" then
			local okOnline, value = pcall(store.OnlineSeconds)
			online = okOnline and tonumber(value) or 0
		end
		local gift = GameData.Formulas.SessionGift(state.giftCursor)
		if online >= gift.minutes * 60 then
			local ok, result = act("ClaimGift", state.giftCursor)
			if ok or (result and (result.err == "already_claimed" or result.err == "claimed")) then
				state.claimedGifts[state.giftCursor] = true
			end
			return
		end
		if os.clock() - state.lastClaimAll >= 120 then
			state.lastClaimAll = os.clock()
			act("ClaimAll")
		end
	end

	local function intervalOf(actionName, sliderValue)
		return function()
			return math.max(tonumber(sliderValue()) or 1, RemoteSchema.Actions[actionName].minInterval)
		end
	end

	local function applyPickup(active)
		pickupOrigin = nil
		if active then
			local _, _, root = getCharacter()
			if root then
				pickupOrigin = root.Position
			end
		end
		setLoop("AutoPickup", active, intervalOf("PickUp", function() return state.farmDelay end), pickupTick)
		if not active then
			removeJobs("Pickup")
		end
	end

	local function applyPlace(active)
		setLoop("AutoPlace", active, intervalOf("PlaceItem", function() return state.farmDelay end), placeTick)
		if not active then
			removeJobs("Place")
		end
	end

	local function applyHatch(active)
		setLoop("AutoHatch", active, intervalOf("Hatch", function() return state.farmDelay end), hatchTick)
		if not active then
			removeJobs("Hatch")
		end
	end

	local function applyEquip(active)
		setLoop("AutoEquip", active, intervalOf("EquipBest", function() return state.equipDelay end), equipTick)
	end

	local function applyTrain(active)
		setLoop("AutoTrain", active, intervalOf("TrainStart", function() return 1 end), trainTick)
		if not active then
			removeJobs("Train")
		end
	end

	local function applySell(active)
		setLoop("AutoSell", active, intervalOf("SellMany", function() return state.claimDelay end), sellTick)
	end

	local function applyUpgrades()
		local active = upgradeFlags.Pen or upgradeFlags.SpeedStation or upgradeFlags.Trail
		setLoop("AutoUpgrade", active, intervalOf("Upgrade", function() return state.upgradeDelay end), upgradeTick)
	end

	local function applyClaim(active)
		setLoop("AutoClaim", active, intervalOf("ClaimGift", function() return state.claimDelay end), claimTick)
	end

	local function applyAntiAfk(active)
		if idleConn then
			idleConn:Disconnect()
			idleConn = nil
		end
		if not active then
			return
		end
		idleConn = LocalPlayer.Idled:Connect(function()
			pcall(function()
				local virtualUser = game:GetService("VirtualUser")
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new())
			end)
		end)
	end

	local function applyMovementMethod(option)
		state.method = firstOption(option, MovementMethods, "Teleport")
	end

	local function applyTeleportTarget(option)
		selectedTarget = firstOption(option, TeleportTargets, "Own Pen")
	end

	local function applyPickupRarity(option)
		state.pickupRarity = tierFromOption(option)
		for index = #queue, 1, -1 do
			local job = queue[index]
			if job.owner == "Pickup" and not pickupStillValid(job.key) then
				table.remove(queue, index)
			end
		end
		if currentJob and currentJob.owner == "Pickup" and currentJob.phase ~= "deliver" and not currentJob.cancelled and not pickupStillValid(currentJob.key) then
			currentJob.cancelled = true
		end
	end

	local function applySellRarity(option)
		state.sellRarity = tierFromOption(option)
	end

	local function lineList(entries)
		table.sort(entries, function(a, b)
			return a.name < b.name
		end)
		local lines = {}
		for _, entry in ipairs(entries) do
			table.insert(lines, entry.name .. ": " .. entry.value)
		end
		if #lines == 0 then
			return "No data"
		end
		return table.concat(lines, "\n")
	end

	local function describeValue(value)
		local kind = typeof(value)
		if kind == "number" then
			return formatNumber(value)
		end
		if kind == "string" or kind == "boolean" then
			return tostring(value)
		end
		return kind
	end

	local function buildLeaderstatsText()
		local entries = {}
		if leaderstatsFolder and leaderstatsFolder.Parent then
			for _, stat in ipairs(leaderstatsFolder:GetChildren()) do
				local value = stat:IsA("ValueBase") and stat.Value or typeof(stat)
				table.insert(entries, {name = stat.Name, value = describeValue(value)})
			end
		end
		return lineList(entries)
	end

	local function buildAttributesText()
		local entries = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(entries, {name = name, value = describeValue(value)})
		end
		return lineList(entries)
	end

	local function attachLeaderstats(folder)
		if folder == leaderstatsFolder then
			return
		end
		for _, connection in ipairs(statConnections) do
			connection:Disconnect()
		end
		table.clear(statConnections)
		leaderstatsFolder = folder
		statsDirty = true
		if not folder then
			return
		end
		local function watchStat(stat)
			if stat:IsA("ValueBase") then
				table.insert(statConnections, stat.Changed:Connect(function()
					statsDirty = true
				end))
			end
		end
		for _, stat in ipairs(folder:GetChildren()) do
			watchStat(stat)
		end
		table.insert(statConnections, folder.ChildAdded:Connect(function(stat)
			watchStat(stat)
			statsDirty = true
		end))
		table.insert(statConnections, folder.ChildRemoved:Connect(function()
			statsDirty = true
		end))
	end

	table.insert(connections, LocalPlayer.ChildAdded:Connect(function(child)
		if child.Name == "leaderstats" then
			attachLeaderstats(child)
		end
	end))
	table.insert(connections, LocalPlayer.AttributeChanged:Connect(function()
		statsDirty = true
	end))
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and not unloaded then
			attachLeaderstats(folder)
		end
	end)

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not state.clickDestination or unloaded then
			return
		end
		local inputType = input.UserInputType
		if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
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
		local ignore = {}
		if LocalPlayer.Character then
			table.insert(ignore, LocalPlayer.Character)
		end
		if marker then
			table.insert(ignore, marker)
		end
		params.FilterDescendantsInstances = ignore
		local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 10 then
			if os.clock() - lastInvalidNotify > 4 then
				lastInvalidNotify = os.clock()
				notify("Click Destination", "No valid destination", 2)
			end
			return
		end
		local destination = result.Position + Vector3.new(0, standOffset(), 0)
		setMarker(result.Position)
		submitJob({
			owner = "ManualClick",
			priority = Priority.ManualClick,
			key = "click",
			keepPosition = true,
			timeout = state.moveTimeout + 5,
			run = function(job)
				return moveTo(destination, {job = job})
			end
		})
	end))

	local startCoreLoops

	local function addDropdown(tab, config, apply)
		config.Callback = function(option)
			local ok, err = pcall(apply, option)
			if not ok then
				notifyOnce("dropdown_" .. tostring(config.Name), "Dropdown", tostring(err))
			end
		end
		local object = tab:CreateDropdown(config)
		local initial = config.CurrentOption
		if type(object) == "table" and type(object.State) == "function" then
			local okState, value = pcall(object.State)
			if okState and value ~= nil then
				initial = value
			end
		end
		if not table.find(config.Options, singleOption(initial)) then
			initial = config.CurrentOption
			if type(object) == "table" and type(object.Set) == "function" then
				pcall(object.Set, object, initial)
			end
		end
		pcall(apply, initial)
		return object
	end

	local statsTab = Window:CreateTab("Statistics", 4483362458)
	local _, _, _, leaderParagraph = statsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
	local _, _, _, attributeParagraph = statsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})

	local farmTab = Window:CreateTab("Auto Farm", 4483362458)
	local trainTab = Window:CreateTab("Training", 4483362458)
	local progressTab = Window:CreateTab("Progress", 4483362458)
	local teleportTab = Window:CreateTab("Teleport", 4483362458)
	local utilsTab = Window:CreateTab("Utils", 4483362458)
	local experimentalTab = Window:CreateTab("Experimental", 4483362458)

	local function addToggle(tab, key, config)
		local object = tab:CreateToggle(config)
		toggleObjects[key] = object
		return object
	end

	farmTab:CreateSection({Name = "Egg Cycle", Description = "Steal eggs, bring them home, place and hatch them"})
	local _, _, _, farmParagraph = farmTab:CreateParagraph({Title = "Farm Status", Content = "No data"})
	addToggle(farmTab, "AutoPickup", {Name = "Auto Pick Up Eggs", Description = "Picks up one egg, brings it to your base, and only then picks up the next. Guardians may attack you near nests.", Flag = "wb_auto_pickup", CurrentValue = false, Callback = function(value)
		applyPickup(value)
	end})
	addToggle(farmTab, "AutoPlace", {Name = "Auto Place In Pen", Description = "Carries held eggs and pets to your pen and places them on free spots.", Flag = "wb_auto_place", CurrentValue = false, Callback = function(value)
		applyPlace(value)
	end})
	addToggle(farmTab, "AutoHatch", {Name = "Auto Hatch Ready Eggs", Description = "Opens eggs in your pen once their incubation is finished.", Flag = "wb_auto_hatch", CurrentValue = false, Callback = function(value)
		applyHatch(value)
	end})
	addToggle(farmTab, "AutoEquip", {Name = "Auto Equip Best Pets", Description = "Sends the game's own Equip Best action at the chosen interval.", Flag = "wb_auto_equip", CurrentValue = false, Callback = function(value)
		applyEquip(value)
	end})
	farmTab:CreateToggle({Name = "Place Pets Too", Description = "Also places loose hatched pets while the pen has free capacity.", Flag = "wb_place_pets", CurrentValue = true, Callback = function(value)
		state.placePets = value == true
	end})
	addDropdown(farmTab, {Name = "Minimum Pickup Rarity", Description = "Minimum rarity to pick up. Higher rarities are always picked first. Any picks up every rarity.", Options = PickupRarityOptions, CurrentOption = "Cosmic", MultipleOptions = false, Flag = "wb_pickup_rarity_v2"}, applyPickupRarity)
	farmTab:CreateSlider({Name = "Farm Delay", Description = "Seconds between farm decisions.", Range = {0.25, 5}, Increment = 0.25, CurrentValue = 1, Suffix = "s", Flag = "wb_farm_delay", Callback = function(value)
		state.farmDelay = tonumber(value) or 1
	end})
	farmTab:CreateSlider({Name = "Max Loose Eggs", Description = "Stop picking up eggs while this many unplaced eggs are held.", Range = {1, 8}, Increment = 1, CurrentValue = 3, Flag = "wb_max_loose", Callback = function(value)
		state.maxLoose = tonumber(value) or 3
	end})
	farmTab:CreateSlider({Name = "Equip Interval", Description = "Seconds between Equip Best requests.", Range = {5, 120}, Increment = 5, CurrentValue = 20, Suffix = "s", Flag = "wb_equip_delay", Callback = function(value)
		state.equipDelay = tonumber(value) or 20
	end})

	trainTab:CreateSection({Name = "Speed Treadmill", Description = "Stand on your Speed Station pad"})
	addToggle(trainTab, "AutoTrain", {Name = "Auto Train Speed", Description = "Walks to your Speed Station pad and trains while no other job is waiting.", Flag = "wb_auto_train", CurrentValue = false, Callback = function(value)
		applyTrain(value)
	end})
	trainTab:CreateSlider({Name = "Training Session", Description = "Seconds spent on the pad per session.", Range = {10, 120}, Increment = 5, CurrentValue = 30, Suffix = "s", Flag = "wb_train_seconds", Callback = function(value)
		state.trainSeconds = tonumber(value) or 30
	end})

	progressTab:CreateSection({Name = "Next Goal", Description = "Live requirement tracker"})
	local _, _, _, goalParagraph = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
	progressTab:CreateSection({Name = "Spending And Claims", Description = "Upgrades and rewards"})
	addToggle(progressTab, "AutoUpgradePen", {Name = "Auto Upgrade Pen", Description = "Buys the next pen capacity level when affordable.", Flag = "wb_up_pen", CurrentValue = false, Callback = function(value)
		upgradeFlags.Pen = value == true
		applyUpgrades()
	end})
	addToggle(progressTab, "AutoUpgradeSpeed", {Name = "Auto Upgrade Speed Station", Description = "Buys the next Speed Treadmill stage when affordable.", Flag = "wb_up_speed", CurrentValue = false, Callback = function(value)
		upgradeFlags.SpeedStation = value == true
		applyUpgrades()
	end})
	addToggle(progressTab, "AutoClaim", {Name = "Auto Claim Rewards", Description = "Claims the daily reward, session gifts and discovery rewards when available.", Flag = "wb_auto_claim", CurrentValue = false, Callback = function(value)
		applyClaim(value)
	end})
	addToggle(progressTab, "AutoBuyTrail", {Name = "Auto Buy Trails", Description = "Buys the cheapest trail you do not own yet when affordable.", Flag = "wb_up_trail", CurrentValue = false, Callback = function(value)
		upgradeFlags.Trail = value == true
		applyUpgrades()
	end})
	progressTab:CreateSection({Name = "Selling", Description = "Irreversible: sells loose pets that are not in your pen"})
	addDropdown(progressTab, {Name = "Sell Rarity", Description = "Only loose pets of this rarity are sold. None sells nothing.", Options = SellRarityOptions, CurrentOption = "None", MultipleOptions = false, Flag = "wb_sell_rarity_single"}, applySellRarity)
	progressTab:CreateToggle({Name = "Only Sell When Pen Full", Description = "Sells only while your pen has no free capacity.", Flag = "wb_sell_full", CurrentValue = true, Callback = function(value)
		state.sellOnlyWhenFull = value == true
	end})
	local sellToggle
	sellToggle = addToggle(progressTab, "AutoSell", {Name = "Auto Sell Loose Pets", Description = "Warning: sells pets permanently. Asks for confirmation each time it is turned on.", CurrentValue = false, Callback = function(value)
		if not value then
			applySell(false)
			return
		end
		Gui:ConfirmationAction({Title = "Auto Sell", Message = "Sell loose pets of the selected rarities automatically? This cannot be undone.", ConfirmText = "Enable", CancelText = "Cancel", OnConfirm = function()
			applySell(true)
		end, OnCancel = function()
			if sellToggle and sellToggle.State() then
				pcall(sellToggle.Set, false)
			end
		end})
	end})
	local sellDebounce = 0
	progressTab:CreateButton({Name = "Sell Loose Pets Now", Description = "Sells loose pets of the selected rarities once, after confirmation.", Interact = "Sell", Callback = function()
		if os.clock() - sellDebounce < 2 then
			return
		end
		sellDebounce = os.clock()
		Gui:ConfirmationAction({Title = "Sell Pets", Message = "Sell loose pets of the selected rarities now? This cannot be undone.", ConfirmText = "Sell", CancelText = "Cancel", OnConfirm = function()
			task.spawn(sellTick)
		end})
	end})
	progressTab:CreateSlider({Name = "Upgrade Delay", Description = "Seconds between upgrade checks.", Range = {1, 30}, Increment = 1, CurrentValue = 2, Suffix = "s", Flag = "wb_up_delay", Callback = function(value)
		state.upgradeDelay = tonumber(value) or 2
	end})
	progressTab:CreateSlider({Name = "Claim Delay", Description = "Seconds between reward checks.", Range = {2, 60}, Increment = 1, CurrentValue = 5, Suffix = "s", Flag = "wb_claim_delay", Callback = function(value)
		state.claimDelay = tonumber(value) or 5
	end})

	local moduleOrder = {"AutoClaim", "AutoUpgradePen", "AutoUpgradeSpeed", "AutoBuyTrail", "AutoHatch", "AutoPlace", "AutoPickup", "AutoEquip", "AutoTrain"}

	local function applyMaster(active)
		for _, key in ipairs(moduleOrder) do
			local object = toggleObjects[key]
			if object then
				if active then
					if not object.State() then
						masterApplied[key] = true
						pcall(object.Set, true)
					end
				elseif masterApplied[key] then
					masterApplied[key] = nil
					pcall(object.Set, false)
				end
			end
		end
	end

	progressTab:CreateSection({Name = "Master", Description = "Follows claim, spend, hatch, place, pick up, train"})
	local masterToggle = progressTab:CreateToggle({Name = "Auto Progress", Description = "Turns on every farm, upgrade, claim and training module in game order.", Flag = "wb_auto_progress", CurrentValue = false, Callback = function(value)
		applyMaster(value == true)
	end})
	toggleObjects.AutoProgress = masterToggle

	teleportTab:CreateSection({Name = "Movement", Description = "How the character travels"})
	addDropdown(teleportTab, {Name = "Movement Method", Description = "Teleport moves instantly, Tween glides, Click To Move walks. Changes apply to the move in progress.", Options = MovementMethods, CurrentOption = "Teleport", Flag = "wb_move_method_v2"}, applyMovementMethod)
	teleportTab:CreateToggle({Name = "Click Destination", Description = "The next screen click or tap sets a destination. Off by default so game clicks are never taken.", Flag = "wb_click_destination", CurrentValue = false, Callback = function(value)
		state.clickDestination = value == true
		if not value then
			removeJobs("ManualClick")
			hideMarker()
		end
	end})
	teleportTab:CreateToggle({Name = "Show Destination Marker", Description = "Shows a small marker at the chosen destination.", Flag = "wb_show_marker", CurrentValue = true, Callback = function(value)
		state.showMarker = value == true
		if not value then
			hideMarker()
		end
	end})
	teleportTab:CreateToggle({Name = "Use Pathfinding", Description = "Applies to the Click To Move method only.", Flag = "wb_pathfinding", CurrentValue = false, Callback = function(value)
		state.pathfinding = value == true
	end})
	teleportTab:CreateToggle({Name = "Use Current Walk Speed", Description = "Tween travels at your character's current walk speed, read fresh on every move. Off uses the Tween Speed slider.", Flag = "wb_use_walkspeed", CurrentValue = true, Callback = function(value)
		state.useWalkSpeed = value == true
	end})
	teleportTab:CreateSlider({Name = "Tween Speed", Description = "Studs per second for the Tween method.", Range = {10, 2000}, Increment = 10, CurrentValue = 60, Flag = "wb_tween_speed", Callback = function(value)
		state.tweenSpeed = tonumber(value) or 60
	end})
	teleportTab:CreateSlider({Name = "Arrival Distance", Description = "How close counts as arrived.", Range = {1, 15}, Increment = 1, CurrentValue = 4, Flag = "wb_arrive", Callback = function(value)
		state.arriveDistance = tonumber(value) or 4
	end})
	teleportTab:CreateSlider({Name = "Move Timeout", Description = "Seconds before a walking move falls back to a tween.", Range = {3, 60}, Increment = 1, CurrentValue = 15, Suffix = "s", Flag = "wb_move_timeout", Callback = function(value)
		state.moveTimeout = tonumber(value) or 15
	end})
	addDropdown(teleportTab, {Name = "Teleport Target", Description = "Destination used by Move To Selected.", Options = TeleportTargets, CurrentOption = "Own Pen", Flag = "wb_move_target"}, applyTeleportTarget)
	local moveDebounce = 0
	teleportTab:CreateButton({Name = "Move To Selected", Description = "Moves to the selected target with the chosen method.", Interact = "Go", Callback = function()
		if os.clock() - moveDebounce < 1 then
			return
		end
		moveDebounce = os.clock()
		local target = selectedTarget
		if not targetPosition(target) then
			notify("Teleport", "Target not found", 2)
			return
		end
		submitJob({owner = "ManualButton", priority = Priority.ManualButton, key = target, keepPosition = true, timeout = state.moveTimeout + 5, run = function(job)
			local position = targetPosition(target)
			if not position then
				return false
			end
			return moveTo(position, {job = job})
		end})
	end})
	teleportTab:CreateButton({Name = "Cancel Movement", Description = "Cancels only manual click and manual button movement.", Interact = "Cancel", Callback = function()
		local wasManual = currentJob and (currentJob.owner == "ManualClick" or currentJob.owner == "ManualButton")
		removeJobs("ManualClick")
		removeJobs("ManualButton")
		if wasManual then
			stopMovement()
		end
		hideMarker()
	end})

	utilsTab:CreateToggle({Name = "Anti AFK", Description = "Prevents the idle kick using a virtual click.", Flag = "wb_anti_afk", CurrentValue = false, Callback = function(value)
		applyAntiAfk(value == true)
	end})
	utilsTab:CreateToggle({Name = "Return To Origin", Description = "After a busy period of jobs, walks back to where the first job started.", Flag = "wb_return_origin", CurrentValue = false, Callback = function(value)
		state.returnToOrigin = value == true
	end})
	utilsTab:CreateButton({Name = "Stop All Automation", Description = "Turns off every automation, clears queued jobs and stops movement.", Interact = "Stop", Callback = function()
		for _, object in pairs(toggleObjects) do
			if object.State() then
				pcall(object.Set, false)
			end
		end
		for key in pairs(generation) do
			generation[key] += 1
		end
		table.clear(masterApplied)
		clearAllJobs()
		startCoreLoops()
		notify("Automation", "All automation stopped", 2)
	end})

	local unverifiedNote = "Unverified: needs more data"
	experimentalTab:CreateSection({Name = "Unverified", Description = "Actions whose arguments are not fully known"})
	for _, entry in ipairs({
		{"Auto Train Tap", "Needs tap ids from server events; not verified."},
		{"Auto Fuse", "Fuse arguments are not fully verified."},
		{"Auto Event Ask", "EventAsk purpose and arguments are not found in the files."},
		{"Auto Xmas Doors", "Door availability rules are not fully verified."}
	}) do
		experimentalTab:CreateToggle({Name = entry[1], Description = "Warning: " .. entry[2] .. " Notify only.", CurrentValue = false, Callback = function(value)
			if value then
				notify(entry[1], unverifiedNote, 3)
			end
		end})
	end

	startCoreLoops = function()
		setLoop("MovementScheduler", true, function()
			return 0.1
		end, schedulerTick)
		setLoop("StatisticsRefresh", true, function()
			return 0.75
		end, function()
			if not statsDirty then
				return
			end
			statsDirty = false
			setParagraph(leaderParagraph, buildLeaderstatsText())
			setParagraph(attributeParagraph, buildAttributesText())
		end)
		setLoop("FarmStatus", true, function()
			return 1
		end, function()
			local data, store = getData()
			if not data then
				setParagraph(farmParagraph, "No data")
				return
			end
			local loose, set = looseCount(data)
			local pets, penPets = 0, 0
			for uid in pairs(type(data.wildlings) == "table" and data.wildlings or {}) do
				pets += 1
				if set[uid] then
					penPets += 1
				end
			end
			local ready = 0
			local now = os.time()
			for _, uid in ipairs(type(data.pen) == "table" and data.pen or {}) do
				local orb = type(data.orbs) == "table" and data.orbs[uid]
				if type(orb) == "table" and orb.start and GameData.Formulas.IsReady(orb, now) then
					ready += 1
				end
			end
			local capacity = type(data.stages) == "table" and data.stages.penCapacity or 0
			setParagraph(farmParagraph, "Carrying: " .. tostring(store.carry == true) .. "\nLoose eggs: " .. loose .. "\nReady eggs: " .. ready .. "\nPets: " .. pets .. " (in pen " .. penPets .. "/" .. tostring(capacity) .. ")\nPickup rarity: " .. tierDisplay(state.pickupRarity) .. "\nPickup: " .. state.pickupStatus .. "\nLast pickup error: " .. state.lastPickupError .. "\nMovement: " .. state.method .. "\nQueued jobs: " .. #queue .. "\nCurrent job: " .. (currentJob and currentJob.owner or "Idle"))
		end)
		setLoop("NextGoalRefresh", true, function()
			return 1
		end, function()
			local data = getData()
			if not data or type(data.coins) ~= "number" or type(data.stages) ~= "table" then
				setParagraph(goalParagraph, "No data")
				return
			end
			local lines = {"Coins: " .. formatNumber(data.coins)}
			local penLevel, penCost = GameData.Formulas.NextUpgrade("Pen", tonumber(data.stages.penCapacity) or 0)
			if penLevel and penCost and penCost ~= math.huge then
				table.insert(lines, "Pen capacity " .. penLevel .. ": cost " .. formatNumber(penCost) .. ", remaining " .. formatNumber(math.max(0, penCost - data.coins)))
			else
				table.insert(lines, "Pen capacity: no further upgrade")
			end
			local speedLevel, speedCost = GameData.Formulas.NextUpgrade("SpeedStation", tonumber(data.stages.speedStation) or 0)
			if speedLevel and speedCost and speedCost ~= math.huge then
				table.insert(lines, "Speed Station stage " .. speedLevel .. ": cost " .. formatNumber(speedCost) .. ", remaining " .. formatNumber(math.max(0, speedCost - data.coins)))
			else
				table.insert(lines, "Speed Station: maxed")
			end
			setParagraph(goalParagraph, table.concat(lines, "\n"))
		end)
	end
	startCoreLoops()

	if #missingRemotes > 0 then
		table.sort(missingRemotes)
		local names = {}
		for index = 1, math.min(3, #missingRemotes) do
			table.insert(names, missingRemotes[index])
		end
		notify("Remote Check", (#missingRemotes) .. " missing: " .. table.concat(names, ", "), 5)
	else
		notify("Remote Check", "All remotes found", 3)
	end

	if masterToggle.State() then
		task.defer(applyMaster, true)
	end

	local function unload()
		unloaded = true
		for key in pairs(generation) do
			generation[key] += 1
		end
		clearAllJobs()
		for _, connection in ipairs(connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(connections)
		for _, connection in ipairs(statConnections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(statConnections)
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
		Tabs = {statsTab, farmTab, trainTab, progressTab, teleportTab, utilsTab, experimentalTab},
		Unload = unload
	}
end

return Framework