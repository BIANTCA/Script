local Framework = {}

function Framework.AddScript(Window, Gui)
    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local PathfindingService = game:GetService("PathfindingService")
    local Workspace = game:GetService("Workspace")
    local localPlayer = Players.LocalPlayer

    local connections = {}
    local statConnections = {}
    local generation = {}
    local activeLoops = {}
    local toggleObjects = {}
    local notified = {}
    local notifiedAt = {}
    local lastFire = {}
    local remotes = {}
    local idleConn = nil
    local markerPart = nil
    local unloaded = false
    local statsFolder = nil
    local cachedPlot = nil

    local GameData = {
        Axes = {
            Tiers = {"WoodenAxe","ChippedStoneAxe","RustyIronAxe","SteelAxe","GoldenAxe","ObsidianAxe","CrystalAxe","EmeraldAxe","RubyAxe","IcyAxe","PoisonAxe","NecromancerAxe","DragonboneAxe","ShadowAxe","FuturisticAxe","SteampunkAxe","LavaAxe","CandyAxe","CosmicAxe","GodlyAxe","SerratedAxe","RitualAxe","ElvenAxe","LichsAxe","GalaxyAxe","BlazeshardAxe","ChromapulseAxe","WingblossomAxe","WindfallAxe","StardustAxe","FangAxe","ForestDevourerAxe","TotemAxe","LostAxe","HolyAxe","IceHardenedAxe","MastersAxe","CrossShapedAxe","OldMansAxe","VoidbreakerAxe","FangCrimsonTitanAxe","FrostsplitterAxe","HeartAncientSunAxe","SunsetDevourerAxe","EmberstrikeAxe","FrostwailAxe","StarfalledgeAxe","VoidcleaverAxe","MoonfangAxe","Acid_EtchedAxe","JadeAxe","MonksAxe","RazorAxe","StopAxe","HalloweenAxe","ReaperAxe","HorsemansAxe","DoubleSawAxe","TrentAxe","ApprenticeAxe","CandycaneAxe"},
            DisplayNamesByTier = {"Wood","Stone","Iron","Steel","Gold","Obsidian","Crystal","Emerald","Ruby","Icy","Poison","Necromancer","Dragonbone","Shadow","Futuristic","Steampunk","Lava","Candy","Cosmic","Godly","Serrated","Ritual","Elven","Lich's","Galaxy","Blazeshard","Chromapulse","Wingblossom","Windfall","Stardust","Fang","Forest Devourer","Totem","Lost","Holy","Ice-Hardened","Master's","Cross Shaped","Old Man's Axe","Void Breaker","Fang Crimson Titan","Frost Splitter","Heart Ancient Sun","Sunset Devourer","Ember Strike","Frostwail","Starfall Edge","Voidcleaver","Moonfang","Acid Etched","Jade","Monks","Razor","Stop","Halloween","Reaper","Horseman's Axe","Double Saw","Ent","Apprentice","Candy Cane"},
            DisplayNames = {WoodenAxe="Wood",ChippedStoneAxe="Stone",RustyIronAxe="Iron",SteelAxe="Steel",GoldenAxe="Gold",EmeraldAxe="Emerald",RubyAxe="Ruby",CrystalAxe="Crystal",ObsidianAxe="Obsidian",IcyAxe="Icy",PoisonAxe="Poison",LavaAxe="Lava",DragonboneAxe="Dragonbone",NecromancerAxe="Necro",SteampunkAxe="Steampunk",FuturisticAxe="Futuristic",CandyAxe="Candy",ShadowAxe="Shadow",CosmicAxe="Cosmic",GodlyAxe="Godly",SerratedAxe="Serrated",RitualAxe="Ritual",ElvenAxe="Elven",LichsAxe="Lich's",GalaxyAxe="Galaxy",BlazeshardAxe="Blazeshard",ChromapulseAxe="Chromapulse",WingblossomAxe="Wingblossom",WindfallAxe="Windfall",StardustAxe="Stardust",FangAxe="Fang",ForestDevourerAxe="Forest Devourer",TotemAxe="Totem",LostAxe="Lost",HolyAxe="Holy",IceHardenedAxe="Ice-Hardened",MastersAxe="Master's",CrossShapedAxe="Cross Shaped",OldMansAxe="Old Man's Axe",VoidbreakerAxe="Void Breaker",FangCrimsonTitanAxe="Fang Crimson Titan",FrostsplitterAxe="Frost Splitter",HeartAncientSunAxe="Heart Of Ancient Sun",SunsetDevourerAxe="Sunset Devourer",EmberstrikeAxe="Ember Strike",FrostwailAxe="Frostwail",StarfalledgeAxe="Starfall Edge",VoidcleaverAxe="Voidcleaver",MoonfangAxe="Moonfang",Acid_EtchedAxe="Acid-Etched",JadeAxe="Jade",MonksAxe="Monks",RazorAxe="Razor",StopAxe="Stop",HalloweenAxe="Halloween",ReaperAxe="Reaper",HorsemansAxe="Horseman's Axe",DoubleSawAxe="Double Saw",TrentAxe="Ent",ApprenticeAxe="Apprentice",CandycaneAxe="Candy Cane"},
            TierColors = {Color3.fromRGB(165,113,78),Color3.fromRGB(150,150,150),Color3.fromRGB(120,95,70),Color3.fromRGB(190,195,205),Color3.fromRGB(245,205,70),Color3.fromRGB(150,70,220),Color3.fromRGB(90,220,230),Color3.fromRGB(60,210,120),Color3.fromRGB(230,60,80),Color3.fromRGB(120,200,255),Color3.fromRGB(120,230,60),Color3.fromRGB(150,255,170),Color3.fromRGB(225,220,190),Color3.fromRGB(110,80,160),Color3.fromRGB(80,200,255),Color3.fromRGB(200,150,90),Color3.fromRGB(255,120,40),Color3.fromRGB(255,130,200),Color3.fromRGB(180,110,255),Color3.fromRGB(255,230,120),Color3.fromRGB(255,16,20),Color3.fromRGB(228,255,52),Color3.fromRGB(0,251,255),Color3.fromRGB(1,56,255),Color3.fromRGB(167,3,173),Color3.fromRGB(255,0,0),Color3.fromRGB(255,0,0),Color3.fromRGB(255,0,0),Color3.fromRGB(2,251,255),Color3.fromRGB(147,253,255),Color3.fromRGB(126,255,5),Color3.fromRGB(255,119,28),Color3.fromRGB(252,255,48),Color3.fromRGB(85,85,255),Color3.fromRGB(249,255,192),Color3.fromRGB(25,224,255),Color3.fromRGB(255,42,46),Color3.fromRGB(255,99,239),Color3.fromRGB(59,255,5),Color3.fromRGB(108,0,108),Color3.fromRGB(255,11,15),Color3.fromRGB(0,255,225),Color3.fromRGB(242,255,0),Color3.fromRGB(255,170,0),Color3.fromRGB(170,255,0),Color3.fromRGB(255,11,15),Color3.fromRGB(167,164,255),Color3.fromRGB(238,0,255),Color3.fromRGB(25,74,148),Color3.fromRGB(60,255,0),Color3.fromRGB(234,255,2),Color3.fromRGB(2,255,255),Color3.fromRGB(0,174,255),Color3.fromRGB(255,0,4),Color3.fromRGB(255,128,0),Color3.fromRGB(120,255,90),Color3.fromRGB(255,110,20),Color3.fromRGB(255,40,40),Color3.fromRGB(110,200,90),Color3.fromRGB(190,150,100),Color3.fromRGB(255,70,90)},
            Odds = {1,4,8,16,32,64,125,240,450,850,1500,2700,4500,7000,9500,12500,16000,20000,25000,30000,35000,40000,46000,52000,58000,10000000000000,10000000000000,10000000000000,65000,75000,85000,95000,100000,110000,120000,130000,140000,150000,10000000000000,160000,170000,180000,190000,200000,210000,220000,230000,240000,250000,260000,270000,280000,290000,300000,10000000000000,10000000000000,10000000000000,10000000000000,10000000000000,10000000000000,10000000000000},
            RarityNames = {"Common","Common","Common","Uncommon","Uncommon","Uncommon","Rare","Rare","Rare","Epic","Epic","Epic","Legendary","Legendary","Legendary","Mythic","Mythic","Divine","Celestial","Godly","Serrated","Ritual","Elven","Lich","GalaxyAxe","Limited","Limited","Limited","Windfall","StarDust","Fang","ForestDevourer","Totem","Lost","Holy","Ice-Hardened","Master's","Cross Shaped","Limited","Void Breaker","Fang Crimson Titan","Frost splitter","Heart Of Ancient Sun","Sunset Devourer","Ember Strike","Frostwail","Starfall Edge","Voidcleaver","Moonfang","Acid-Etched","Jade","Monks","Razor","Stop","Limited","Limited","Limited","Limited","Limited","Normal","Limited"},
            IndexIcons = {WoodenAxe="rbxassetid://89448118688541",ChippedStoneAxe="rbxassetid://74139707735554",RustyIronAxe="rbxassetid://111034209205772",SteelAxe="rbxassetid://82913496157287",GoldenAxe="rbxassetid://77854853714972",EmeraldAxe="rbxassetid://91661700808213",RubyAxe="rbxassetid://93258260258719",CrystalAxe="rbxassetid://82263320579105",ObsidianAxe="rbxassetid://97237673974033",IcyAxe="rbxassetid://92570620421409",PoisonAxe="rbxassetid://136472031253234",LavaAxe="rbxassetid://101079075037225",DragonboneAxe="rbxassetid://76871610005766",NecromancerAxe="rbxassetid://82843547728860",SteampunkAxe="rbxassetid://112793813590627",FuturisticAxe="rbxassetid://127775212391320",CandyAxe="rbxassetid://132472072733573",ShadowAxe="rbxassetid://136125395687912",CosmicAxe="rbxassetid://111820587177481",GodlyAxe="rbxassetid://125059852853335",SerratedAxe="rbxassetid://133753559228448",RitualAxe="rbxassetid://71942909795821",ElvenAxe="rbxassetid://79625048997421",LichsAxe="rbxassetid://71789871001488",GalaxyAxe="rbxassetid://100319170458461",BlazeshardAxe="rbxassetid://104283546354672",ChromapulseAxe="rbxassetid://125045459305188",WingblossomAxe="rbxassetid://116458851238711",WindfallAxe="rbxassetid://80135320496221",StardustAxe="rbxassetid://81473195870218",FangAxe="rbxassetid://80426983259845",ForestDevourerAxe="rbxassetid://108939846003037",TotemAxe="rbxassetid://117983789691134",LostAxe="rbxassetid://81972778760696",HolyAxe="rbxassetid://130824972654452",IceHardenedAxe="rbxassetid://73013467906159",MastersAxe="rbxassetid://126870347363775",CrossShapedAxe="rbxassetid://126297746233116",OldMansAxe="rbxassetid://105489927508215",VoidbreakerAxe="rbxassetid://116775950923445",FangCrimsonTitanAxe="rbxassetid://131694136555914",FrostsplitterAxe="rbxassetid://97546253847526",HeartAncientSunAxe="rbxassetid://118096885623444",SunsetDevourerAxe="rbxassetid://94128158183731",EmberstrikeAxe="rbxassetid://98099629106820",FrostwailAxe="rbxassetid://88847344987054",StarfalledgeAxe="rbxassetid://78046875141231",VoidcleaverAxe="rbxassetid://95608546838696",MoonfangAxe="rbxassetid://101341608419670",Acid_EtchedAxe="rbxassetid://112545510555527",JadeAxe="rbxassetid://87736584040212",MonksAxe="rbxassetid://98920662474020",RazorAxe="rbxassetid://106758530587818",StopAxe="rbxassetid://105453647777640",ReaperAxe="rbxassetid://76629644502250",HorsemansAxe="rbxassetid://96626346131903",DoubleSawAxe="rbxassetid://97643534488645"},
            Limited = {Blazeshard={Tier=26,MaxStock=800,ProductId=3611445865,DisplayName="(+150% OP) Blazeshard Axe",OPMultiplier=2.5,Price=0,Purchasable=false,Color=Color3.fromRGB(255,85,0)},Chromapulse={Tier=27,MaxStock=500,ProductId=3611445622,DisplayName="(+200% OP) Chromapulse Axe",OPMultiplier=3,Price=0,Purchasable=false,Color=Color3.fromRGB(180,60,255)},Wingblossom={Tier=28,MaxStock=1000,ProductId=3611445914,DisplayName="(+100% OP) Wingblossom Axe",OPMultiplier=2,Price=0,Purchasable=false,Color=Color3.fromRGB(255,150,220)},Reaper={Tier=56,MaxStock=500,ProductId=3724066609,DisplayName="(+200% OP) Reaper",OPMultiplier=3,Price=0,Color=Color3.fromRGB(120,255,90)},Horseman={Tier=57,MaxStock=800,ProductId=3724067194,DisplayName="(+150% OP) Horseman's Axe",OPMultiplier=2.5,Price=0,Color=Color3.fromRGB(255,110,20)},DoubleSaw={Tier=58,MaxStock=1000,ProductId=3724067450,DisplayName="(+100% OP) Double Saw",OPMultiplier=2,Price=0,Color=Color3.fromRGB(255,40,40)},OldMansAxe={Tier=39,MaxStock=0,ProductId=0,DisplayName="(+100% OP) Old Man's Axe",OPMultiplier=2,Price=0,Purchasable=false,Color=Color3.fromRGB(200,200,215)},HalloweenAxe={Tier=55,MaxStock=0,ProductId=0,DisplayName="(+100% OP) Halloween Axe",OPMultiplier=2,Price=0,Purchasable=false,Color=Color3.fromRGB(255,85,0)},TrentAxe={Tier=59,MaxStock=0,ProductId=0,DisplayName="Ent Axe",OPMultiplier=2,Price=0,Purchasable=false,Color=Color3.fromRGB(110,200,90)},CandycaneAxe={Tier=61,MaxStock=0,ProductId=0,DisplayName="(+100% OP) Candy Cane Axe",OPMultiplier=2,Price=0,Purchasable=false,Color=Color3.fromRGB(255,70,90)},ApprenticeAxe={Tier=60,MaxStock=0,ProductId=0,DisplayName="Apprentice Axe",OPMultiplier=1,Price=0,Purchasable=false,Color=Color3.fromRGB(190,150,100)}},
            MONEY_PER_WOOD = 1,
            STARTING_MONEY = 1300,
            STANDS_PER_PLATFORM = 8,
            STAND_COUNT = 88,
            ROLL_COOLDOWN = 3,
            CHEST_WEIGHTS = {60, 30, 10},
            CHEST_PRICE_FACTOR = 0.4666666666666666,
            STAND_BASE_PRICE = 80,
            STAND_PRICE_GROWTH = 1.6,
            LEVEL_MULT_BASE = 1.25,
            LEVEL_UP_WOOD_FACTOR = 9,
            LEVEL_UP_ADD = 25,
            LEVEL_UP_GROWTH = 1.55,
            WOOD_BASE = 2,
            WOOD_GROWTH = 1.85,
            BUY_BASE = 2,
            BUY_GROWTH = 1.6,
            BUY_FACTOR = 30,
            BUY_TIER_GROWTH = 1.92,
            APPRENTICE_WOOD_PER_SEC = 3,
            CHOP_INTERVAL_REDUCTION = 0.2,
            ROLL_CAP = 1500,
        },
        Chests = {{Name="Wood Chest",ProductId=3612197425},{Name="Iron Chest",ProductId=3612197470},{Name="Golden Chest",ProductId=3612197497},{Name="Diamond Chest",ProductId=3612197524},{Name="Lava Chest",ProductId=3612197551},{Name="Crystal Chest",ProductId=3612197610},{Name="Toxic Chest",ProductId=3612197643},{Name="Rainbow Chest",ProductId=3612197670},{Name="Void Chest",ProductId=3709189330},{Name="Angel Chest",ProductId=3711297128},{Name="Devil Chest",ProductId=3711297178},{Name="Dark Chest",ProductId=3713158454},{Name="White Chest",ProductId=3713158481},{Name="Tech Chest",ProductId=3714506753},{Name="Electro Chest",ProductId=3718350777},{Name="Magic Chest",ProductId=3718350797}},
        Stumps = {
            Data = {Stumps={"WoodStump","MossyStump","FirewoodStump","IcewoodStump","BronzeStump","SilverStump","GoldStump","DiamondStump","TrentStump"},Crafts={},WORKSHOP_ID=10},
            Multipliers = {1,1.25,1.75,2.5,3.5,5,7,9,10},
            DisplayNames = {WoodStump="Wood",MossyStump="Mossy",FirewoodStump="Firewood",IcewoodStump="Icewood",BronzeStump="Bronze",SilverStump="Silver",GoldStump="Gold",DiamondStump="Diamond",TrentStump="Ent"},
            Images = {"","rbxassetid://109495730886730","rbxassetid://135086392347831","rbxassetid://101489197038492","rbxassetid://138660288909025","rbxassetid://95228279282338","rbxassetid://123682084061090","rbxassetid://114044445347739",""},
            Craft = {[3]={cash=4000,stumps={2,2}},[4]={cash=29000,stumps={3,2}},[5]={cash=174000,stumps={4,3}},[6]={cash=1044000,stumps={5,4}},[7]={cash=6264000,stumps={6,5}},[8]={cash=37584000,stumps={7,6}}},
            TierColors = {Color3.fromRGB(165,113,78),Color3.fromRGB(95,150,60),Color3.fromRGB(230,130,50),Color3.fromRGB(170,210,235),Color3.fromRGB(190,120,62),Color3.fromRGB(200,208,216),Color3.fromRGB(240,200,70),Color3.fromRGB(120,220,235),Color3.fromRGB(110,200,90)},
            Stock = {[2]={chance=0.95,qmin=3,qmax=6},[3]={chance=0.8,qmin=2,qmax=5},[4]={chance=0.6,qmin=2,qmax=4},[5]={chance=0.4,qmin=1,qmax=3},[6]={chance=0.22,qmin=1,qmax=2},[7]={chance=0.1,qmin=1,qmax=2},[8]={chance=0.04,qmin=1,qmax=1}},
            ProductIds = {[2]=3605589393,[3]=3605589457,[4]=3605589492,[5]=3605589585,[6]=3605589661,[7]=3605589746,[8]=3605589819},
            Odds = {1,2,4,8,20,50,150,500},
            RarityNames = {"Common","Common","Uncommon","Uncommon","Rare","Epic","Legendary","Mythic","Boss"},
            Prices = {[2]=1000,[3]=6000,[4]=36000,[5]=216000,[6]=1296000,[7]=7776000,[8]=46656000},
            DEFAULT_ID = 1,
            PRICE_PAYBACK = 600,
            RESTOCK_INTERVAL = 300,
            ADMIN_ABUSE_RESTOCK_INTERVAL = 150,
            RESTOCK_PRODUCT_ID = 3605589347,
        },
        Mutations = {
            DEFAULT_MUTATION = "Normal",
            MAX_TOTAL_MUTATION_CHANCE = 0.9,
            VFX_FOLDER_NAME = "MutationVFX",
            Entries = {Normal={DisplayName="Normal",Multiplier=1,OneIn=0,Order=0,Color=Color3.fromRGB(255,255,255)},Golden={DisplayName="Golden",Multiplier=1.5,OneIn=20,Order=1,VFX="Golden",Color=Color3.fromRGB(255,210,70)},Frozen={DisplayName="Frozen",Multiplier=2,OneIn=50,Order=2,VFX="Frozen",Color=Color3.fromRGB(100,210,255)},Toxic={DisplayName="Toxic",Multiplier=3,OneIn=100,Order=3,VFX="Toxic",Color=Color3.fromRGB(115,255,80)},Void={DisplayName="Void",Multiplier=5,OneIn=200,Order=4,VFX="Void",Color=Color3.fromRGB(175,80,255)}},
        },
        Boss = {TEST_MODE=false,EVENT_START_MINUTE=30,EVENT_DURATION_MINUTES=10,BOSS_RESPAWN_DELAY=3,ATTACK_INTERVAL=5,PLAYER_ATTACK_COOLDOWN=0.5,SWING_COOLDOWN_LEEWAY=0.15,SWING_ANIM_SPEED=1,SWING_HIT_FRACTION=0.5,PLAYER_ATTACK_REACH=18,SWING_DAMAGE_MULT=1,LOW_HP_FRACTION=0.25,ACTIVE_WINDOW_SECONDS=120,FIGHT_ZONE_MARGIN=40,FALL_LIMIT=40,BOSS_MUSIC_VOLUME=0.3,HIT_SOUND_VOLUME=1.5,HIT_SOUND_MAX_DISTANCE=120,SHOCK_RAGDOLL_TIME=1.5,WAVE_AFTER_ANIM_FRACTION=0.5,BOSS_LOWER_PART="Trent_T2_Down",BOSS_PAIN_TILT=10,BOSS_PAIN_DIP=1,BOSS_PAIN_SHAKE=0.7,BOSS_PAIN_TWIST=5,BOSS_PAIN_KICK_TIME=0.07,BOSS_PAIN_RECOVER_TIME=0.85,BOSS_PAIN_FLASH_COLOR=Color3.fromRGB(255,70,70),BOSS_PAIN_FLASH_TRANSPARENCY=0.35,BOSS_PAIN_FLASH_TIME=0.3,ANIMATIONS={SWING="rbxassetid://99093329859990",BOSS_IDLE="rbxassetid://72199216772360",BOSS_ATTACK1="rbxassetid://81719965512853",BOSS_ATTACK2="rbxassetid://123430805915894"},REWARD_LEVELS={{minDamage=1,maxDamage=100,stump="WoodStump",axe="ObsidianAxe",cash=5000},{minDamage=100,maxDamage=15000,stump="WoodStump",axe="PoisonAxe",cash=10000},{minDamage=15000,maxDamage=350000,stump="MossyStump",axe="SteampunkAxe",cash=4500000},{minDamage=350000,maxDamage=7500000,stump="FirewoodStump",axe="SerratedAxe",cash=1500000000},{minDamage=7500000,maxDamage=150000000,stump="IcewoodStump",axe="WindfallAxe",cash=350000000000},{minDamage=150000000,maxDamage=3500000000,stump="BronzeStump",axe="LostAxe",cash=90000000000000},{minDamage=3500000000,maxDamage=75000000000,stump="SilverStump",axe="VoidbreakerAxe",cash=2.5e16},{minDamage=75000000000,maxDamage=1500000000000,stump="GoldStump",axe="EmberstrikeAxe",cash=6.5e18},{minDamage=1500000000000,maxDamage=35000000000000,stump="DiamondStump",axe="Acid_EtchedAxe",cash=2e21},{minDamage=35000000000000,maxDamage=750000000000000,stump="TrentStump",axe="TrentAxe",cash=5e23}},LASERS_ENABLED=false,HAND_BONES={"joint24_R","joint24_L"},HAND_HITBOX_SIZE=22,HAND_HITBOX_PADDING=1.1,HAND_MESH_RADIUS=14,HAND_DAMAGE=15,HAND_HIT_MIN_SPEED=30,LASER_DAMAGE=10,WAVE_DAMAGE={8,13,18},LASER_COUNT=16,LASER_WIDTH=0.45,LASER_HEIGHT=2.5,LASER_TELEGRAPH=0.5,LASER_HOLD=0.35,LASER_HIT_RADIUS=1.6,WAVE_SEGMENTS=96,WAVE_THICKNESS=0.9,WAVE_HEIGHT=1.2,WAVE_JUMP_MARGIN=0.3,WAVE_BAND=4,WAVE_START_RADIUS=3,WAVE_RADII={12,32,math.huge},WAVE_SPEED=33,WAVE_MIN_DURATION=1,WAVE_MAX_DURATION=5,BURST_COOLDOWN=10,BURST_RADIUS_FRACTION=0.5,BURST_SPEED=110,BURST_MIN_DURATION=0.3,BURST_MAX_DURATION=1.5,BURST_KNOCKBACK_SPEED=70,BURST_KNOCKBACK_UP=25,BURST_KNOCKBACK_TIME=0.2,WAVE_EDGE_FADE=3,WAVE_BURST_GAP=0.32,WAVE_MARGIN=1.2,TELEGRAPH_COLOR=Color3.fromRGB(255,180,60),LASER_COLOR=Color3.fromRGB(255,60,40),WAVE_COLOR=Color3.fromRGB(90,200,255),HIDE_SOURCE_VFX=true},
        BossRemotes = {Folder = "BossRemotes", Attack = "SwingAttack", Event = "BossEvent", EndsAtAttribute = "BossEndsAt", RequiredToolAttribute = "ItemKind", RequiredToolValue = "Axe"},
        CashPacks = {{name="Small",card="CashPack1",base=10000,pct=0.02,cap=20000000000000,productId=3605959965},{name="Medium",card="CashPack2",base=100000,pct=0.2,cap=200000000000000,productId=3605959992},{name="Big",card="CashPack3",base=500000,pct=1,cap=1000000000000000,productId=3605960039}},
        Christmas = {FIRST_DAY_START=1797033600,FINAL_DAY_START=1798156800,CLOSE_AT=1798329600,DAY_SECONDS=86400,FINAL_DAY=14,PAID_PRICE_ROBUX=29,PAID_PRODUCT_ID=3742743302,Rewards={{kind="cash",seconds=1800,pack="Small"},{kind="timeskip",seconds=300},{kind="cash",seconds=3600,pack="Medium"},{kind="stump",id=2},{kind="timeskip",seconds=1800},{kind="cash",seconds=7200,pack="Big"},{kind="axe",tier=2,mutation="Frozen"},{kind="cash",seconds=3600,pack="Medium"},{kind="cash",seconds=1800,pack="Small"},{kind="stump",id=4},{kind="timeskip",seconds=1800},{kind="axe",tier=3,mutation="Frozen"},{kind="timeskip",seconds=7200},{kind="axe",tier=61}}},
        DailyRewards = {DAY_SECONDS=86400,RESET_AFTER=172800,CYCLE=7,Rewards={{kind="cash",amount=500},{kind="axe",tier=10},{kind="timeskip",seconds=1800},{kind="axe",tier=15},{kind="timeskip",seconds=3600},{kind="timeskip",seconds=7200},{kind="axe",tier=20}}},
        DevProducts = {AUTO_COLLECT_PRODUCT_ID=3606113690,AUTO_PROCESS_PRODUCT_ID=3606113703,DOUBLE_WOOD_PRODUCT_ID=3606113733,OFFLINE_X2_PRODUCT_ID=3607252114,OFFLINE_X10_PRODUCT_ID=3607252269,DUST=3703746723,CHIPPER_INCOME_PRODUCTS={{ProductId=3621500638,MinLevel=1,MaxLevel=3},{ProductId=3621502865,MinLevel=4,MaxLevel=6},{ProductId=3621509149,MinLevel=7,MaxLevel=9},{ProductId=3621511074,MinLevel=10,MaxLevel=10}},WEATHER_PRODUCT_ID=3716863971,UPGRADE_PRODUCT_ID=3607473237},
        Economy = {SPIN_SLOT_BASE=300,SPIN_SLOT_GROWTH=9,SPIN_STAND_CAP=8,CHIPPER_BASE_RATE=5,CHIPPER_RATE_GROWTH=1.5,CHIPPER_BASE_COST=45,CHIPPER_COST_GROWTH=1.65,CHIPPER_INCOME_MAX_LEVEL=10,CHIPPER_INCOME_MAX_MULT=3,CHIPPER_INCOME_BASE_COST=10000000,CHIPPER_INCOME_COST_GROWTH=2,SECOND_ZONE_REQ_REBIRTH=2,AXE_SPEED_STEP=0.15,AXE_SPEED_BASE_COST=120,AXE_SPEED_COST_GROWTH=3.2,LUCK_BASE_COST=750,LUCK_COST_GROWTH=1.55,MUTATION_CHANCE_STEP=0.25,MUTATION_CHANCE_MAX_LEVEL=37,MUTATION_CHANCE_BASE_COST=2500,MUTATION_CHANCE_COST_GROWTH=1.4,FAST_REVEAL_DURATION=0.12,FAST_ROLL_COOLDOWN=0.35,LUCKY_ROLL_LUCK_MULT=5,LUCKY_ROLL_FLOOR_TIER=4,REVEAL_DURATION=1.4,SECRET_DROP_TIER_JUMP=5,SECRET_DROP_MIN_ODDS=10000,SECRET_DROP_DURATION=9,OFFLINE_MAX_SECONDS=28800,OFFLINE_RATE_FRACTION=0.6,NAV_COOLDOWN=0.25},
        Fuse = {INPUT_COUNT=4,DURATION=1200,SKIP_PRODUCT_ID=3609985824,RESULT_POWER_MULTIPLIER=0.5,MAX_INTERACTION_DISTANCE=22,ALLOW_MAX_TIER_INPUT=false,MUTATION_INHERIT_CHANCES={0.1,0.3,0.65,1},TierWeights={}},
        FuseStates = {"Idle", "Fusing", "Ready"},
        FuseActions = {"get", "start", "claim", "withdraw", "deposit"},
        GameSettings = {RESPAWN_DELAY=2,AUTOSAVE_INTERVAL=120,REMOTE_CLAIM_DEBOUNCE=0.3,FREE_ITEM_GROUP_ID=308844184,FREE_ITEM_DEFAULT_REWARD=2000,FREE_ITEM_REWARD_SECONDS=180},
        Leaderboard = {
            Base = {TOP_N=50,ROW_HEIGHT=86,FACE=Enum.NormalId.Left,PIXELS_PER_STUD=60,ACCENT=Color3.fromRGB(123,222,95)},
            Suffixes = {"","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc","UDe","DDe","TDe","QdDe","QnDe","SxDe","SpDe","OcDe","NoDe","Vt","UVt","DVt","TVt","QdVt","QnVt","SxVt","SpVt","OcVt","NoVt","Tg","UTg","DTg","TTg","QdTg","QnTg","SxTg","SpTg","OcTg","NoTg","qg","Uqg","Dqg","Tqg","Qdqg","Qnqg","Sxqg","Spqg","Ocqg","Noqg","Qg","UQg","DQg","TQg","QdQg","QnQg","SxQg","SpQg","OcQg","NoQg","sg","Usg","Dsg","Tsg","Qdsg","Qnsg","Sxsg","Spsg","Ocsg","Nosg","Sg","USg","DSg","TSg","QdSg","QnSg","SxSg","SpSg","OcSg","NoSg","Og","UOg","DOg","TOg","QdOg","QnOg","SxOg","SpOg","OcOg","NoOg","Ng","UNg","DNg","TNg","QdNg","QnNg","SxNg","SpNg","OcNg","NoNg","Ce","UCe","DCe","TCe","QdCe","QnCe","SxCe","SpCe","OcCe","NoCe","DeCe","UDeCe","DDeCe","TDeCe","QdDeCe","QnDeCe","SxDeCe","SpDeCe","OcDeCe","NoDeCe","VtCe","UVtCe","DVtCe","TVtCe","QdVtCe","QnVtCe","SxVtCe","SpVtCe","OcVtCe","NoVtCe","TgCe","UTgCe","DTgCe","TTgCe","QdTgCe","QnTgCe","SxTgCe","SpTgCe","OcTgCe","NoTgCe","qgCe","UqgCe","DqgCe","TqgCe","QdqgCe","QnqgCe","SxqgCe","SpqgCe","OcqgCe","NoqgCe","QgCe","UQgCe","DQgCe","TQgCe","QdQgCe","QnQgCe","SxQgCe","SpQgCe","OcQgCe","NoQgCe","sgCe","UsgCe","DsgCe","TsgCe","QdsgCe","QnsgCe","SxsgCe","SpsgCe","OcsgCe","NosgCe","SgCe","USgCe","DSgCe","TSgCe","QdSgCe","QnSgCe","SxSgCe","SpSgCe","OcSgCe","NoSgCe","OgCe","UOgCe","DOgCe","TOgCe","QdOgCe","QnOgCe","SxOgCe","SpOgCe","OcOgCe","NoOgCe","NgCe","UNgCe","DNgCe","TNgCe","QdNgCe","QnNgCe","SxNgCe","SpNgCe","OcNgCe","NoNgCe","Du","UDu","DDu","TDu","QdDu","QnDu","SxDu","SpDu","OcDu","NoDu","DeDu","UDeDu","DDeDu","TDeDu","QdDeDu","QnDeDu","SxDeDu","SpDeDu","OcDeDu","NoDeDu","VtDu","UVtDu","DVtDu","TVtDu","QdVtDu","QnVtDu","SxVtDu","SpVtDu","OcVtDu","NoVtDu","TgDu","UTgDu","DTgDu","TTgDu","QdTgDu","QnTgDu","SxTgDu","SpTgDu","OcTgDu","NoTgDu","qgDu","UqgDu","DqgDu","TqgDu","QdqgDu","QnqgDu","SxqgDu","SpqgDu","OcqgDu","NoqgDu","QgDu","UQgDu","DQgDu","TQgDu","QdQgDu","QnQgDu","SxQgDu","SpQgDu","OcQgDu","NoQgDu"},
            Categories = {
                {id = "Cash", board = "Cash", title = "Top Cash"},
                {id = "Spent", board = "TopSpent", title = "Top Robux Spent"},
                {id = "Playtime", board = "Playtime", title = "Top Time Played"},
                {id = "WoodRate", board = "Wood/s", title = "Top Wood/s"},
            },
        },
        MoneyPasses = {{productId=3604866421,mult=12,robux=999},{productId=3604866338,mult=10,robux=399},{productId=3604866271,mult=8,robux=199},{productId=3604866140,mult=6,robux=99},{productId=3604865946,mult=4,robux=27},{productId=3604865843,mult=2,robux=5}},
        OfferPacks = {{name="Timer5M",productId=3604878976,kind="timeskip",skipSeconds=300},{name="Timer30M",productId=3604879035,kind="timeskip",skipSeconds=1800},{name="Timer2H",productId=3604879081,kind="timeskip",skipSeconds=7200},{name="StarterPack",productId=3604881627,kind="pack",cashPack="Small",axeTier=5},{name="ProPack",productId=3604881644,kind="pack",cashPack="Medium",axeTier=7,skipSeconds=300},{name="ElitePack",productId=3608304348,kind="pack",cashPack="Big",axeTier=13,skipSeconds=7200},{name="MegaPack",productId=3608304400,kind="pack",cashPack="Big",cashMult=2,axeTier=19,skipSeconds=28800,perk="doublewood"}},
        PlaytimeRewards = {Slots = {{card="Gift1",seconds=180,kind="cash",minutes=0.5},{card="Gift2",seconds=600,kind="axe",belowStrongest=3,minRank=2},{card="Gift3",seconds=1200,kind="cash",minutes=1},{card="Gift4",seconds=2100,kind="cash",minutes=2},{card="Gift5",seconds=3000,kind="axe",belowStrongest=2,minRank=4},{card="Gift6",seconds=4200,kind="axe",belowStrongest=1,minRank=5},{card="FinalReward",seconds=7200,kind="combo",belowStrongest=0,minRank=6,minutes=3,limited=true}}},
        Rebirth = {
            SKIP_PRODUCT_ID = 3709957008,
            Info = {
                [1] = {Req = {Axe = 5, Cash = 10000}},
                [2] = {Req = {Axe = 10, Cash = 3000000}},
                [3] = {Req = {Axe = 15, Cash = 500000000}},
                [4] = {Req = {Axe = 20, Cash = 100000000000}},
                [5] = {Req = {Axe = 25, Cash = 50000000000000}},
                [6] = {Req = {Axe = 30, Cash = 1e16}},
            },
        },
        ServerLuck = {DURATION_SECONDS = 900, Tiers = {{mult=2,productId=3605960116},{mult=4,productId=3605960136},{mult=8,productId=3605960181},{mult=16,productId=3605960205},{mult=32,productId=3605960296}}},
        SpinProducts = {FAST_SPIN_PRODUCT_ID=3605594871,AUTO_SPIN_PRODUCT_ID=3605594955,LUCKY_ROLL_PRODUCT_ID=3605920356},
        BaseSkins = {Base = {DEFAULT_SKIN="Default",VFX_FOLDER_NAME="SkinVFX",Tags={TreeGrass="BaseSkinTreeGrass",TreeLeaf="BaseSkinTreeLeaf",PlatformPrimary="BaseSkinPlatformPrimary",PlatformSecondary="BaseSkinPlatformSecondary",VFXAnchor="BaseSkinVFXAnchor"}}, Skins = {YoungOakTree={DisplayName="Young Oak Tree",Description="Second Shift Set appearance",Image="rbxassetid://103261267809424",Order=6,OwnershipAttribute="SecondShiftOwnedTree",Colors={TreeGrass=Color3.fromRGB(188,155,93),TreeLeaf=Color3.fromRGB(132,154,78)}},Default={DisplayName="Default",Description="Original tree appearance",Mutation="Normal",Image="rbxassetid://103261267809424",Order=1,AlwaysUnlocked=true,RequiredFraction=0,Colors={TreeGrass=Color3.fromRGB(126,81,66),TreeLeaf=Color3.fromRGB(72,100,26),PlatformPrimary=Color3.fromRGB(108,78,57),PlatformSecondary=Color3.fromRGB(93,97,108)}},Golden={DisplayName="Golden Tree",Description="Unlock by discovering Golden Axes",Mutation="Golden",Image="rbxassetid://88387952084783",Order=2,AlwaysUnlocked=false,RequiredFraction=0.5,VFX="Golden",Colors={TreeGrass=Color3.fromRGB(213,115,61),TreeLeaf=Color3.fromRGB(239,148,2),PlatformPrimary=Color3.fromRGB(182,101,8),PlatformSecondary=Color3.fromRGB(239,148,2)}},Frozen={DisplayName="Frozen Tree",Description="Unlock by discovering Frozen Axes",Mutation="Frozen",Image="rbxassetid://111186384442094",Order=3,AlwaysUnlocked=false,RequiredFraction=0.5,VFX="Frozen",Colors={TreeGrass=Color3.fromRGB(13,105,172),TreeLeaf=Color3.fromRGB(128,187,219),PlatformPrimary=Color3.fromRGB(16,42,220),PlatformSecondary=Color3.fromRGB(51,88,130)}},Toxic={DisplayName="Toxic Tree",Description="Unlock by discovering Toxic Axes",Mutation="Toxic",Image="rbxassetid://114743563688325",Order=4,AlwaysUnlocked=false,RequiredFraction=0.5,VFX="Toxic",Colors={TreeGrass=Color3.fromRGB(93,106,12),TreeLeaf=Color3.fromRGB(139,166,3),PlatformPrimary=Color3.fromRGB(88,129,27),PlatformSecondary=Color3.fromRGB(44,101,29)}},Void={DisplayName="Void Tree",Description="Unlock by discovering Void Axes.",Mutation="Void",Image="rbxassetid://140439027519741",Order=5,AlwaysUnlocked=false,RequiredFraction=0.5,VFX="Void",Colors={TreeGrass=Color3.fromRGB(89,34,89),TreeLeaf=Color3.fromRGB(123,47,123),PlatformPrimary=Color3.fromRGB(49,35,77),PlatformSecondary=Color3.fromRGB(107,50,124)}}}},
        Sound = {MUSIC_LOOP="rbxassetid://1848354536",SFX_BUY="rbxassetid://131737037329240",SFX_COLLECT="rbxassetid://139575423158758",SFX_STACK="rbxassetid://135979575304551",SFX_PLACE_AXE="rbxassetid://135549838877133",SFX_REMOVE_AXE="rbxassetid://6496157434",SFX_CHOP="rbxassetid://90792318471902",SFX_TRASH="rbxassetid://103865555979173",SFX_CLAIM="rbxassetid://5613553529",CHIPPER_LOOP="rbxassetid://126499772628416",CHIPPER_LOOP_VOLUME=0.06,UI_CLICK="rbxassetid://88442833509532",ROBUX_PURCHASE="rbxassetid://10066947742",SPIN_WIN_CHIME="rbxassetid://135752246297550",SPIN_TICK="rbxassetid://87304646886977",SECRET_DROP_START="rbxassetid://117570443671176",SECRET_DROP_FALL="rbxassetid://137984723690096",SECRET_DROP_LAND="rbxassetid://6875009415",LUMBERJACK_TALK="rbxassetid://115142961669405",LUMBERJACK_TALK_VOLUME=0.2,ADMIN_TYPEWRITER="rbxassetid://12221967",ADMIN_CLICK="rbxassetid://876939830"},
        Animation = {CARRY_POSE="rbxassetid://78902050174111",SHOP_NPC_IDLE="rbxassetid://129270215151940"},
        Music = {Background = {Background={SoundId="rbxassetid://1846088038",Volume=0.2}}, Events = {money={SoundId="rbxassetid://1846088038",Volume=0.7,MusicFadeTime=1.5,ShakeIntensity=0.03,ShakeSpeedX=8,ShakeSpeedY=6,FlashHold=0.06,FlashFadeOut=2,FogEnabled=false,FogStart=0,FogEnd=600,TintTransparency=0.9,FlashColor=Color3.fromRGB(255,255,210),FogColor=Color3.fromRGB(60,55,15),Tint=Color3.fromRGB(255,225,110)},wood={SoundId="rbxassetid://1846088038",Volume=0.7,MusicFadeTime=1.5,ShakeIntensity=0.03,ShakeSpeedX=8,ShakeSpeedY=6,FlashHold=0.06,FlashFadeOut=2,FogEnabled=false,FogStart=0,FogEnd=600,TintTransparency=0.9,FlashColor=Color3.fromRGB(235,220,190),FogColor=Color3.fromRGB(50,35,15),Tint=Color3.fromRGB(180,130,70)},luck={SoundId="rbxassetid://1846088038",Volume=0.7,MusicFadeTime=1.5,ShakeIntensity=0.03,ShakeSpeedX=8,ShakeSpeedY=6,FlashHold=0.06,FlashFadeOut=2,FogEnabled=false,FogStart=0,FogEnd=600,TintTransparency=0.9,FlashColor=Color3.fromRGB(210,255,210),FogColor=Color3.fromRGB(20,55,25),Tint=Color3.fromRGB(120,235,130)},aura={SoundId="rbxassetid://109704054572293",Volume=0.7,MusicFadeTime=1.5,ShakeIntensity=0.15,ShakeSpeedX=10,ShakeSpeedY=7,FlashHold=0.08,FlashFadeOut=3,FogEnabled=true,FogStart=0,FogEnd=500,TintTransparency=0.85,FlashColor=Color3.fromRGB(255,255,255),FogColor=Color3.fromRGB(60,20,80),Tint=Color3.fromRGB(180,120,255)},hacker={SoundId="rbxassetid://108571599517729",Volume=0.7,MusicFadeTime=1,ShakeIntensity=0.06,ShakeSpeedX=12,ShakeSpeedY=9,FlashHold=0.05,FlashFadeOut=2.5,FogEnabled=true,FogStart=0,FogEnd=400,TintTransparency=0.9,FlashColor=Color3.fromRGB(255,255,255),FogColor=Color3.fromRGB(0,30,0),Tint=Color3.fromRGB(0,255,50)},candy={SoundId="rbxassetid://128345453452737",Volume=0.7,MusicFadeTime=1.5,ShakeIntensity=0.03,ShakeSpeedX=6,ShakeSpeedY=4,FlashHold=0.06,FlashFadeOut=2,FogEnabled=true,FogStart=50,FogEnd=600,TintTransparency=0.88,FlashColor=Color3.fromRGB(255,255,255),FogColor=Color3.fromRGB(80,20,50),Tint=Color3.fromRGB(255,180,220)},radioactive={SoundId="rbxassetid://1841477142",Volume=0.7,MusicFadeTime=1,ShakeIntensity=0.1,ShakeSpeedX=14,ShakeSpeedY=10,FlashHold=0.1,FlashFadeOut=3,FogEnabled=true,FogStart=0,FogEnd=350,TintTransparency=0.82,FlashColor=Color3.fromRGB(0,255,0),FogColor=Color3.fromRGB(10,40,0),Tint=Color3.fromRGB(80,255,30)},lava={SoundId="rbxassetid://108417581362835",Volume=0.7,MusicFadeTime=2,ShakeIntensity=0.12,ShakeSpeedX=9,ShakeSpeedY=6,FlashHold=0.1,FlashFadeOut=3.5,FogEnabled=true,FogStart=0,FogEnd=300,TintTransparency=0.8,FlashColor=Color3.fromRGB(255,255,255),FogColor=Color3.fromRGB(60,10,0),Tint=Color3.fromRGB(255,100,20)}}},
        DudeUpgrades = {
            Attributes = {offline = "DudeOfflineLevel", OPluck = "DudeluckLevel", mutation = "DudeMutationLevel", spin = "DudeSpinLevel"},
            MaxLevelDisplay = 11,
            CostBase = 1000000000000,
            CostGrowth = 1.55,
            PercentPerLevel = 10,
            RemoteName = "Upgrades",
        },
        Paths = {
            Plots = {"Map", "Plots"},
            Utility = "Utility",
            UpgradeStands = "UpgradeStands",
            UpgradeTree = "UpgradeTree",
            UpgradeStand = "UpgradeStand",
            UpgradeChipper = "UpgradeChipper",
            Platforms = "Platforms",
            Stands = "Stands",
            PlotOwnerAttribute = "OwnerUserId",
            SecondZoneUnlockedAttribute = "SecondZoneUnlocked",
            SecondZoneReqAttribute = "SecondZoneReqRebirth",
        },
        StationAttributes = {
            UpgradeTree = {"AxeSpeedMult", "AxeSpeedNextMult", "AxeSpeedCost", "StumpsOwned", "StumpTotal", "NextStumpCost", "StumpMaxed"},
            UpgradeStand = {"SpinStandsOwned", "SpinStandTotal", "NextSpinStandCost", "SpinStandMaxed", "LuckMult", "LuckNextMult", "LuckCost", "LuckMaxed", "MutationChanceMult", "MutationChanceNextMult", "MutationChanceCost", "MutationChanceMaxed"},
            UpgradeChipper = {"ChipperWood", "ChipperRate", "ChipperUpgradeCost", "ChipperConversion"},
        },
        Leaderstats = {"Best Axe", "Dusts", "Money", "bestNonLimitedTier"},
        PlayerAttributes = {"AutoSpinFilter", "AutoSpinOn", "AxeDex", "AxeMutationDex", "BaseSkinRevision", "ChipperIncomeLevel", "ChipperIncomeMaxLevel", "ChipperIncomeMaxed", "ChipperIncomeMult", "ChipperIncomeNextMult", "ChipperIncomeUpgradeCost", "DudeMutationLevel", "DudeOfflineLevel", "DudeSpinLevel", "DudeluckLevel", "EquippedBaseSkin", "FreeClaimed", "FreeInGroup", "FreeLikeDone", "FreeReward", "FriendBoostMult", "FriendBoostPercent", "FriendsInServer", "FuseFinishTime", "FuseRevision", "FuseSlotCount", "FuseState", "HasAutoCollect", "HasAutoProcess", "HasAutoSpin", "HasDoubleWood", "HasFastSpin", "HasPlus", "MaxFloor", "OfflineClaimable", "PlaytimeClaimed", "PlaytimeSeconds", "PlotName", "RP_ELIGIBILEFOR_CERAVEBIL", "RP_EXPERIMENT", "RP_NYXIL_TEST_GROUP", "RP_VIEW_COUNT_NYXIL", "Rebirth", "SecondShiftFirstRollDone", "SecondShiftFreeComplete", "SecondShiftSetPurchased", "SecondShiftStep", "SecondZoneUnlocked", "TopRarity", "TutorialDone", "UnlockedBaseSkins", "WoodRate", "loadingChests"},
        PriorityChain = {
            {stage = "earn", action = "offline"},
            {stage = "earn", action = "daily"},
            {stage = "earn", action = "advent"},
            {stage = "earn", action = "playtime"},
            {stage = "earn", action = "chipperFinish"},
            {stage = "earn", action = "equipBest"},
            {stage = "earn", action = "fuse"},
            {stage = "spend", action = "stumpShop"},
            {stage = "spend", action = "axeSpeed"},
            {stage = "spend", action = "buyStump"},
            {stage = "spend", action = "spinStand"},
            {stage = "spend", action = "luck"},
            {stage = "spend", action = "mutationChance"},
            {stage = "spend", action = "chipperUpgrade"},
            {stage = "spend", action = "chipperIncome"},
            {stage = "unlock", action = "secondZone"},
            {stage = "rebirth", action = "rebirth"},
        },
        Formulas = {},
        Inferred = {},
    }

    GameData.Stumps.Data.Stumps[GameData.Stumps.Data.WORKSHOP_ID] = "WorkshopStump"
    GameData.Stumps.Multipliers[GameData.Stumps.Data.WORKSHOP_ID] = 1.1
    GameData.Stumps.DisplayNames.WorkshopStump = "Workshop"
    GameData.Stumps.TierColors[GameData.Stumps.Data.WORKSHOP_ID] = Color3.fromRGB(199, 153, 103)
    GameData.Stumps.RarityNames[GameData.Stumps.Data.WORKSHOP_ID] = "Uncommon"
    GameData.Axes.MaxTier = #GameData.Axes.Tiers
    GameData.Stumps.MaxTier = 9
    GameData.Fuse.TierWeights = {}
    for tier = 1, GameData.Axes.MaxTier do
        GameData.Fuse.TierWeights[tier] = 2 ^ (tier - 1)
    end
    GameData.Axes.LimitedTierSet = {}
    GameData.Axes.LimitedOPMultipliers = {}
    for _, item in pairs(GameData.Axes.Limited) do
        GameData.Axes.LimitedTierSet[item.Tier] = true
        GameData.Axes.LimitedOPMultipliers[item.Tier] = item.OPMultiplier
        GameData.Axes.TierColors[item.Tier] = item.Color
    end
    GameData.Axes.NormalTierOrder = {}
    GameData.Axes.NormalIndex = {}
    for tier = 1, GameData.Axes.MaxTier do
        if not GameData.Axes.LimitedTierSet[tier] then
            table.insert(GameData.Axes.NormalTierOrder, tier)
            GameData.Axes.NormalIndex[tier] = #GameData.Axes.NormalTierOrder
        end
    end
    GameData.RarityOrder = {}
    GameData.RarityPosition = {}
    for _, rarityName in ipairs(GameData.Stumps.RarityNames) do
        if not GameData.RarityPosition[rarityName] then
            table.insert(GameData.RarityOrder, rarityName)
            GameData.RarityPosition[rarityName] = #GameData.RarityOrder
        end
    end
    GameData.Stumps.ShopIds = {}
    for id in pairs(GameData.Stumps.Prices) do
        table.insert(GameData.Stumps.ShopIds, id)
    end
    table.sort(GameData.Stumps.ShopIds, function(a, b) return a > b end)

    local axes = GameData.Axes
    function GameData.Formulas.normalIndexOf(tier)
        return axes.NormalIndex[tier] or tier
    end
    function GameData.Formulas.axeDisplayName(tier)
        local modelName = axes.Tiers[tier]
        if not modelName then return "Unknown" end
        return axes.DisplayNames[modelName] or modelName
    end
    function GameData.Formulas.woodPerSec(tier, override)
        if axes.Tiers[tier] == "ApprenticeAxe" then return axes.APPRENTICE_WOOD_PER_SEC end
        local multiplier = axes.LimitedOPMultipliers[tier]
        local index = GameData.Formulas.normalIndexOf(tier)
        local base = math.floor(axes.WOOD_BASE * axes.WOOD_GROWTH ^ (index - 1) + 0.5)
        if not multiplier then return base end
        if override then return math.floor(override * multiplier + 0.5) end
        return math.floor(base * multiplier + 0.5)
    end
    function GameData.Formulas.chopInterval(tier)
        local index = GameData.Formulas.normalIndexOf(tier)
        local span = axes.MaxTier - 1
        local fraction = span > 0 and (index - 1) / span or 0
        return 1 - axes.CHOP_INTERVAL_REDUCTION * math.clamp(fraction, 0, 1)
    end
    function GameData.Formulas.buyPrice(tier)
        local index = GameData.Formulas.normalIndexOf(tier)
        local factor = math.floor(axes.BUY_BASE * axes.BUY_GROWTH ^ (index - 1) + 0.5)
        return math.floor(factor * axes.BUY_FACTOR * axes.BUY_TIER_GROWTH ^ (index - 1) + 0.5)
    end
    function GameData.Formulas.levelMult(level)
        return axes.LEVEL_MULT_BASE ^ (math.max(1, math.floor(tonumber(level) or 1)) - 1)
    end
    function GameData.Formulas.levelUpCost(tier, level, override)
        local safeLevel = math.max(1, math.floor(tonumber(level) or 1))
        return math.floor((GameData.Formulas.woodPerSec(tier, override) * axes.LEVEL_UP_WOOD_FACTOR + axes.LEVEL_UP_ADD) * axes.LEVEL_UP_GROWTH ^ (safeLevel - 1) + 0.5)
    end
    function GameData.Formulas.standPrice(count)
        local safeCount = math.max(1, math.floor(tonumber(count) or 1))
        if safeCount <= 1 then return 0 end
        return math.floor(axes.STAND_BASE_PRICE * axes.STAND_PRICE_GROWTH ^ (safeCount - 1) + 0.5)
    end
    function GameData.Formulas.stumpPrice(id)
        local numeric = tonumber(id)
        if numeric and numeric >= 2 and numeric <= GameData.Stumps.MaxTier then
            return GameData.Stumps.Prices[numeric] or 0
        end
        return 0
    end
    function GameData.Formulas.cashPackAmount(pack, value)
        local amount = math.max(pack.base, math.floor(pack.pct * (tonumber(value) or 0) + 0.5))
        if pack.cap then amount = math.min(amount, pack.cap) end
        return amount
    end
    function GameData.Formulas.rebirthRequirement(nextRebirth)
        return GameData.Rebirth.Info[nextRebirth]
    end
    function GameData.Formulas.dudeUpgradeCost(level)
        return math.floor(GameData.DudeUpgrades.CostGrowth ^ (math.max(1, level) - 1) * GameData.DudeUpgrades.CostBase + 0.5)
    end
    GameData.Inferred.ChipperIncomeCost = function(level)
        return GameData.Economy.CHIPPER_INCOME_BASE_COST * GameData.Economy.CHIPPER_INCOME_COST_GROWTH ^ level
    end
    GameData.Inferred.DudeUpgradeCurrency = "Money"

    local RemoteSchema = {
        TreeAction = {path = {"TreeAction"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"axespeed", "buystump"}}}, minInterval = 0.1, status = "verified"},
        StandAction = {path = {"StandAction"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"buyspinstand", "luck", "mutationchance", "buysecondzone"}}}, minInterval = 0.1, status = "verified"},
        ChipperAction = {path = {"ChipperAction"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"upgrade", "finish", "income"}}}, minInterval = 0.1, status = "verified"},
        StumpShopBuy = {path = {"StumpShopBuy"}, kind = "RemoteEvent", params = {{name = "stumpId", type = "number"}, {name = "requestId", type = "number"}}, minInterval = 0.3, status = "verified"},
        StumpShopSync = {path = {"StumpShopSync"}, kind = "RemoteEvent", params = {}, minInterval = 1, status = "verified"},
        StumpShopRestocked = {path = {"StumpShopRestocked"}, kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "verified"},
        EquipBest = {path = {"EquipBest"}, kind = "RemoteEvent", params = {}, minInterval = 0.3, status = "verified"},
        DailyRewards = {path = {"DailyRewards"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"requestState", "claim"}}}, minInterval = 0.3, status = "verified"},
        ChristmasAdvent = {path = {"ChristmasAdvent"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"open", "requestState", "claim"}}, {name = "day", type = "number", optional = true}}, minInterval = 0.3, status = "verified"},
        PlaytimeClaim = {path = {"PlotRemotes", "PlaytimeClaim"}, kind = "RemoteEvent", params = {{name = "slot", type = "number"}}, minInterval = 0.3, status = "verified"},
        OfflineClaim = {path = {"PlotRemotes", "OfflineClaim"}, kind = "RemoteEvent", params = {}, minInterval = 0.3, status = "verified"},
        FuseRequest = {path = {"PlotRemotes", "FuseRequest"}, kind = "RemoteFunction", params = {{name = "action", type = "string", values = {"get", "start", "claim"}}}, minInterval = 0.5, status = "verified"},
        Rebirth = {path = {"PlotRemotes", "Rebirth"}, kind = "RemoteEvent", params = {}, minInterval = 1, status = "found in files, not in spy log"},
        PlotNav = {path = {"PlotNav"}, kind = "RemoteEvent", params = {{name = "direction", type = "string", values = {"Plot"}}}, minInterval = GameData.Economy.NAV_COOLDOWN, status = "found in files, not in spy log"},
        SpinFeature = {path = {"SpinFeature"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"auto"}}, {name = "enabled", type = "boolean"}}, minInterval = 0.3, status = "found in files, not in spy log"},
        AxeMenu = {path = {"PlotRemotes", "AxeMenu"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"level", "remove"}}, {name = "gi", type = "number"}}, minInterval = 0.1, status = "partially verified"},
        Upgrades = {path = {"PlotRemotes", "Upgrades"}, kind = "RemoteEvent", params = {{name = "upgradeName", type = "string"}}, minInterval = 0.1, status = "partially verified"},
        Craft = {path = {"PlotRemotes", "Craft"}, kind = "RemoteEvent", params = {{name = "stumpId", type = "number"}}, minInterval = 0.1, status = "partially verified"},
        ChestAction = {path = {"PlotRemotes", "ChestAction"}, kind = "RemoteEvent", params = {{name = "action", type = "string", values = {"Discard", "Unlock"}}, {name = "chestId", type = "number"}}, minInterval = 0.1, status = "unverified"},
        SwingAttack = {path = {"BossRemotes", "SwingAttack"}, kind = "RemoteEvent", params = {}, minInterval = GameData.Boss.PLAYER_ATTACK_COOLDOWN, status = "partially verified"},
        BossEvent = {path = {"BossRemotes", "BossEvent"}, kind = "RemoteEvent", params = {}, minInterval = 0.1, status = "partially verified"},
    }

     local function resolve(root, ...)
        local current = root
        for _, name in ipairs({...}) do
            if typeof(current) ~= "Instance" then return nil end
            current = current:FindFirstChild(name)
            if not current then return nil end
        end
        return current
    end

    local function fire(remote, ...)
        if typeof(remote) ~= "Instance" then return false, nil end
        local arguments = table.pack(...)
        if remote:IsA("RemoteFunction") then
            return pcall(function() return remote:InvokeServer(table.unpack(arguments, 1, arguments.n)) end)
        end
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            return pcall(function() remote:FireServer(table.unpack(arguments, 1, arguments.n)) end)
        end
        return false, nil
    end

    local function getCharacter()
        local character = localPlayer.Character
        if not character then return nil, nil, nil end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not rootPart or humanoid.Health <= 0 then return nil, nil, nil end
        return character, humanoid, rootPart
    end

    local function track(connection)
        table.insert(connections, connection)
        return connection
    end

    local function disconnectList(list)
        for index = #list, 1, -1 do
            pcall(function() list[index]:Disconnect() end)
            list[index] = nil
        end
    end

    local infrastructureLoops = {StatisticsRefresh = true, MovementScheduler = true, CharacterController = true, ProgressPanelRefresh = true}

    local function setLoop(name, isActive, intervalFn, fn)
        generation[name] = (generation[name] or 0) + 1
        local myGeneration = generation[name]
        activeLoops[name] = isActive and true or nil
        if not isActive then return end
        task.spawn(function()
            while generation[name] == myGeneration and not unloaded do
                pcall(fn)
                local interval = 0.1
                local ok, value = pcall(intervalFn)
                if ok and type(value) == "number" then interval = value end
                task.wait(math.max(interval, 0.05) + math.random() * 0.05)
            end
        end)
    end

    local function notify(title, content, duration)
        pcall(function() Gui:Notify({Title = title, Content = content, Duration = duration or 3}) end)
    end

    local function notifyOnce(key, title, content)
        if notified[key] then return end
        notified[key] = true
        notify(title, content)
    end

    local function notifyThrottled(key, interval, title, content)
        local now = os.clock()
        if notifiedAt[key] and now - notifiedAt[key] < interval then return end
        notifiedAt[key] = now
        notify(title, content)
    end

    local function remoteUsable(status)
        return status == "verified" or status == "found in files, not in spy log"
    end

    local function validateArguments(schema, ...)
        local arguments = table.pack(...)
        for index, param in ipairs(schema.params) do
            local value = arguments[index]
            if value == nil then
                if not param.optional then return false end
            else
                if type(value) ~= param.type then return false end
                if param.values and not table.find(param.values, value) then return false end
            end
        end
        return arguments.n <= #schema.params
    end

    local function sendRemote(key, ...)
        local schema = RemoteSchema[key]
        local remote = remotes[key]
        if not schema or not remoteUsable(schema.status) then
            notifyOnce("blocked:" .. key, key, "Unverified: needs more data")
            return false, nil
        end
        if not remote then
            notifyOnce("missing:" .. key, "Remote Missing", key .. " was not found")
            return false, nil
        end
        if not validateArguments(schema, ...) then return false, nil end
        local now = os.clock()
        if now - (lastFire[key] or -math.huge) < schema.minInterval then return false, nil end
        lastFire[key] = now
        return fire(remote, ...)
    end

    local foundCount, missingNames = 0, {}
    for key, schema in pairs(RemoteSchema) do
        remotes[key] = resolve(ReplicatedStorage, table.unpack(schema.path))
        if remotes[key] then
            foundCount = foundCount + 1
        else
            table.insert(missingNames, key)
        end
    end
    table.sort(missingNames)
    local missingText = ""
    for index = 1, math.min(#missingNames, 3) do
        missingText = missingText .. (index == 1 and " (" or ", ") .. missingNames[index]
    end
    if #missingNames > 0 then missingText = missingText .. ")" end
    notify("Startup Check", string.format("Remotes found: %d, missing: %d%s", foundCount, #missingNames, missingText), 4)

    local state = {
        movementMethod = "Teleport",
        clickDestination = false,
        showMarker = true,
        usePathfinding = false,
        tweenSpeed = 60,
        arrivalDistance = 4,
        moveTimeout = 8,
        moveTarget = "Upgrade Tree",
        upgradeDelay = 0.5,
        rewardDelay = 5,
        shopDelay = 1,
        rebirthDelay = 3,
        progressDelay = 1,
        minRarity = GameData.RarityOrder[1],
        stumpSelection = {},
        stumpStock = {},
        stockKnown = false,
        stockRequested = -math.huge,
        stumpRequestId = 0,
        dailyKnown = false,
        dailyClaimed = true,
        dailyRequested = -math.huge,
        advent = nil,
        adventRequested = -math.huge,
        adventSent = {},
        playtimeSent = {},
        purchaseStamp = -math.huge,
        rebirthArmed = false,
        serverAutoSpin = false,
        walkSpeed = 24,
        statsDirty = true,
        dudeSelection = "offline",
    }

    local function getMoney()
        local stats = localPlayer:FindFirstChild("leaderstats")
        local money = stats and stats:FindFirstChild("Money")
        if money and typeof(money.Value) == "number" then return money.Value end
        return 0
    end

    local function attrNumber(instance, name)
        if not instance then return 0 end
        local value = instance:GetAttribute(name)
        if type(value) == "number" then return value end
        return 0
    end

    local function getPlot()
        if cachedPlot and cachedPlot.Parent and cachedPlot:GetAttribute(GameData.Paths.PlotOwnerAttribute) == localPlayer.UserId then
            return cachedPlot
        end
        cachedPlot = nil
        local plots = resolve(Workspace, table.unpack(GameData.Paths.Plots))
        if not plots then return nil end
        for _, candidate in ipairs(plots:GetChildren()) do
            if candidate:GetAttribute(GameData.Paths.PlotOwnerAttribute) == localPlayer.UserId then
                cachedPlot = candidate
                return candidate
            end
        end
        return nil
    end

    local function getStation(name)
        local plot = getPlot()
        if not plot then return nil, nil end
        return resolve(plot, GameData.Paths.Utility, GameData.Paths.UpgradeStands, name), plot
    end

    local function discoveredTiers()
        local set = {}
        local dex = localPlayer:GetAttribute("AxeMutationDex")
        if type(dex) == "string" then
            for _, tierText in dex:gmatch("([^:,]+):(%d+)") do
                local tier = tonumber(tierText)
                if tier then set[tier] = true end
            end
        end
        return set
    end

    local function parseClaimedSlots()
        local claimed = {}
        local text = localPlayer:GetAttribute("PlaytimeClaimed")
        if type(text) == "string" then
            for number in text:gmatch("%d+") do
                claimed[tonumber(number)] = true
            end
        end
        return claimed
    end

    local function purchaseGate()
        local now = os.clock()
        if now - state.purchaseStamp < 0.15 then return false end
        state.purchaseStamp = now
        return true
    end

    local function formatNumber(value)
        if type(value) ~= "number" then return tostring(value) end
        if value ~= value or value == math.huge or value == -math.huge then return tostring(value) end
        local text
        if math.abs(value) >= 1e15 or value % 1 == 0 then
            text = string.format("%.0f", value)
        else
            text = string.format("%.3f", value)
        end
        local sign, integer, fraction = text:match("^(-?)(%d+)(%.?%d*)$")
        if not integer then return text end
        local reversed = integer:reverse():gsub("(%d%d%d)", "%1,")
        local joined = reversed:reverse():gsub("^,", "")
        return sign .. joined .. fraction
    end

    local function valueText(value)
        local kind = type(value)
        if kind == "number" then return formatNumber(value) end
        if kind == "string" or kind == "boolean" then return tostring(value) end
        return typeof(value)
    end

    local movement = {tween = nil, walking = false}
    local scheduler = {queue = {}, current = nil, busy = false, keep = false, origin = nil, lastOwner = nil}
    local JobPriority = {ManualClick = 100, MoveToSelected = 60, PlotNav = 50}
    local characterController = {requests = {}, originals = {}}

    local function stopMovement()
        if movement.tween then
            pcall(function() movement.tween:Cancel() end)
            pcall(function() movement.tween:Destroy() end)
            movement.tween = nil
        end
        if movement.walking then
            movement.walking = false
            local _, humanoid, rootPart = getCharacter()
            if humanoid and rootPart then humanoid:MoveTo(rootPart.Position) end
        end
    end

    local function tweenTo(rootPart, position, token)
        local distance = (rootPart.Position - position).Magnitude
        local duration = math.max(distance / math.max(state.tweenSpeed, 1), 0.05)
        if movement.tween then
            pcall(function() movement.tween:Cancel() end)
            pcall(function() movement.tween:Destroy() end)
            movement.tween = nil
        end
        local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position)})
        movement.tween = tween
        local completed = false
        local completedConn = tween.Completed:Connect(function() completed = true end)
        tween:Play()
        local startedAt = os.clock()
        while not completed and not token.cancelled and not unloaded and os.clock() - startedAt < duration + 2 do
            if not getCharacter() then break end
            task.wait()
        end
        completedConn:Disconnect()
        if movement.tween == tween then
            pcall(function() tween:Cancel() end)
            pcall(function() tween:Destroy() end)
            movement.tween = nil
        end
        local _, _, currentRoot = getCharacter()
        return currentRoot ~= nil and (currentRoot.Position - position).Magnitude <= state.arrivalDistance + 1
    end

    local function walkTo(humanoid, rootPart, position, token)
        movement.walking = true
        local reached = false
        local finishedConn = humanoid.MoveToFinished:Connect(function(didReach) reached = didReach end)
        local waypoints = nil
        if state.usePathfinding then
            local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
            local computed = pcall(function() path:ComputeAsync(rootPart.Position, position) end)
            if computed and path.Status == Enum.PathStatus.Success then waypoints = path:GetWaypoints() end
        end
        local waypointIndex = 1
        local startedAt = os.clock()
        local lastIssue = -math.huge
        local success = false
        while not token.cancelled and not unloaded and os.clock() - startedAt < state.moveTimeout do
            local character, currentHumanoid, currentRoot = getCharacter()
            if not character then break end
            if (currentRoot.Position - position).Magnitude <= state.arrivalDistance or (reached and not waypoints) then
                success = true
                break
            end
            local target = position
            if waypoints then
                local waypoint = waypoints[waypointIndex]
                if waypoint then
                    target = waypoint.Position
                    if (currentRoot.Position - target).Magnitude <= 3 then waypointIndex = waypointIndex + 1 end
                    if waypoint.Action == Enum.PathWaypointAction.Jump then currentHumanoid.Jump = true end
                end
            end
            if waypoints or os.clock() - lastIssue >= 1.5 then
                currentHumanoid:MoveTo(target)
                lastIssue = os.clock()
            end
            task.wait(0.1)
        end
        finishedConn:Disconnect()
        return success
    end

    local function moveTo(position, options)
        local token = (options and options.token) or {cancelled = false}
        local character, humanoid, rootPart = getCharacter()
        if not character then return false end
        local method = state.movementMethod
        local success = false
        if method == "Teleport" then
            rootPart.CFrame = CFrame.new(position)
            success = true
        elseif method == "Tween" then
            success = tweenTo(rootPart, position, token)
        else
            success = walkTo(humanoid, rootPart, position, token)
            if not success and not token.cancelled then
                local _, _, aliveRoot = getCharacter()
                if aliveRoot then
                    stopMovement()
                    success = tweenTo(aliveRoot, position, token)
                end
            end
        end
        stopMovement()
        return success
    end

    local function ensureMarker()
        if markerPart and markerPart.Parent then return markerPart end
        local part = Instance.new("Part")
        part.Name = "DestinationMarker"
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(1.5, 1.5, 1.5)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(0, 255, 200)
        part.Transparency = 1
        part.Parent = Workspace
        markerPart = part
        return part
    end

    local function showMarker(position)
        if not state.showMarker then return end
        local part = ensureMarker()
        part.Position = position
        part.Transparency = 0.25
    end

    local function hideMarker()
        if markerPart then markerPart.Transparency = 1 end
    end

    local function submitJob(owner, run, options)
        options = options or {}
        local key = owner .. ":" .. tostring(options.target or "")
        if scheduler.current and scheduler.current.key == key then return false end
        for _, queued in ipairs(scheduler.queue) do
            if queued.key == key then return false end
        end
        if owner == "ManualClick" then
            for index = #scheduler.queue, 1, -1 do
                if scheduler.queue[index].owner == owner then table.remove(scheduler.queue, index) end
            end
            local current = scheduler.current
            if current and current.token then
                if current.owner ~= owner then current.preempted = true end
                current.token.cancelled = true
            end
        end
        table.insert(scheduler.queue, {owner = owner, priority = JobPriority[owner] or 1, run = run, key = key, keepPosition = options.keepPosition, timeout = options.timeout})
        return true
    end

    local function removeJobs(owners)
        for index = #scheduler.queue, 1, -1 do
            if owners[scheduler.queue[index].owner] then table.remove(scheduler.queue, index) end
        end
        local current = scheduler.current
        if current and current.token and owners[current.owner] then current.token.cancelled = true end
    end

    local function pickJob()
        local bestIndex, bestScore = nil, nil
        for index, job in ipairs(scheduler.queue) do
            local score = job.priority * 2 + (job.owner ~= scheduler.lastOwner and 1 or 0)
            if not bestScore or score > bestScore then
                bestIndex, bestScore = index, score
            end
        end
        local job = table.remove(scheduler.queue, bestIndex)
        scheduler.lastOwner = job.owner
        return job
    end

    local function runJob(job)
        local token = {cancelled = false}
        job.token = token
        scheduler.current = job
        local finished = false
        task.spawn(function()
            pcall(job.run, token)
            finished = true
        end)
        local startedAt = os.clock()
        while not finished and not unloaded do
            if os.clock() - startedAt > (job.timeout or 20) then
                token.cancelled = true
                break
            end
            if not getCharacter() then
                token.cancelled = true
                break
            end
            task.wait(0.05)
        end
        stopMovement()
        scheduler.current = nil
        if job.preempted and not job.requeued then
            job.requeued = true
            job.preempted = false
            job.token = nil
            table.insert(scheduler.queue, job)
        end
    end

    local function schedulerTick()
        if #scheduler.queue == 0 then return end
        if not scheduler.busy then
            scheduler.busy = true
            scheduler.keep = false
            local _, _, rootPart = getCharacter()
            scheduler.origin = rootPart and rootPart.Position or nil
        end
        local job = pickJob()
        runJob(job)
        if job.keepPosition then scheduler.keep = true end
        if #scheduler.queue == 0 then
            scheduler.busy = false
            local origin = scheduler.origin
            scheduler.origin = nil
            if origin and not scheduler.keep then moveTo(origin, {}) end
        end
    end

    local function registerCharacterValue(owner, property, value)
        characterController.requests[owner] = characterController.requests[owner] or {}
        characterController.requests[owner][property] = value
    end

    local function unregisterCharacter(owner)
        characterController.requests[owner] = nil
    end

    local function applyCharacter()
        local _, humanoid = getCharacter()
        if not humanoid then return end
        local combined = {}
        for _, properties in pairs(characterController.requests) do
            for property, value in pairs(properties) do
                combined[property] = math.max(combined[property] or value, value)
            end
        end
        for property, value in pairs(combined) do
            if characterController.originals[property] == nil then characterController.originals[property] = humanoid[property] end
            if humanoid[property] ~= value then humanoid[property] = value end
        end
        for property, original in pairs(characterController.originals) do
            if combined[property] == nil then
                humanoid[property] = original
                characterController.originals[property] = nil
            end
        end
    end

    local function insideMap(position)
        local map = Workspace:FindFirstChild("Map")
        if map and map:IsA("Model") then
            local boxCFrame, boxSize = map:GetBoundingBox()
            local relative = boxCFrame:PointToObjectSpace(position)
            return math.abs(relative.X) <= boxSize.X / 2 + 50 and math.abs(relative.Z) <= boxSize.Z / 2 + 50
        end
        return true
    end

    local function listen(key, handler)
        local remote = remotes[key]
        if remote and remote:IsA("RemoteEvent") then
            track(remote.OnClientEvent:Connect(handler))
        end
    end

    listen("DailyRewards", function(kind, day, claimed)
        if kind == "state" then
            state.dailyKnown = true
            state.dailyClaimed = claimed == true
        end
    end)
    listen("ChristmasAdvent", function(kind, payload)
        if kind == "state" and type(payload) == "table" then state.advent = payload end
    end)
    listen("StumpShopSync", function(stock)
        if type(stock) == "table" then
            state.stumpStock = {}
            for id, count in pairs(stock) do
                state.stumpStock[tonumber(id)] = tonumber(count) or 0
            end
            state.stockKnown = true
        end
    end)
    listen("StumpShopRestocked", function()
        state.stockKnown = false
    end)

    local function stationPurchase(remoteKey, action, stationName, costAttribute, maxedAttribute, extraCheck)
        local station = getStation(stationName)
        if not station then return false end
        if maxedAttribute and station:GetAttribute(maxedAttribute) == true then return false end
        local cost = attrNumber(station, costAttribute)
        if cost <= 0 or getMoney() < cost then return false end
        if extraCheck and not extraCheck(station) then return false end
        if not purchaseGate() then return false end
        return sendRemote(remoteKey, action) and "purchase" or false
    end

    local Actions = {}

    Actions.axeSpeed = {remote = "TreeAction", step = function()
        return stationPurchase("TreeAction", "axespeed", GameData.Paths.UpgradeTree, "AxeSpeedCost", nil, function(station)
            return attrNumber(station, "AxeSpeedNextMult") > 0
        end)
    end}
    Actions.buyStump = {remote = "TreeAction", step = function()
        return stationPurchase("TreeAction", "buystump", GameData.Paths.UpgradeTree, "NextStumpCost", "StumpMaxed")
    end}
    Actions.spinStand = {remote = "StandAction", step = function()
        return stationPurchase("StandAction", "buyspinstand", GameData.Paths.UpgradeStand, "NextSpinStandCost", "SpinStandMaxed")
    end}
    Actions.luck = {remote = "StandAction", step = function()
        return stationPurchase("StandAction", "luck", GameData.Paths.UpgradeStand, "LuckCost", "LuckMaxed")
    end}
    Actions.mutationChance = {remote = "StandAction", step = function()
        return stationPurchase("StandAction", "mutationchance", GameData.Paths.UpgradeStand, "MutationChanceCost", "MutationChanceMaxed")
    end}
    Actions.chipperUpgrade = {remote = "ChipperAction", step = function()
        return stationPurchase("ChipperAction", "upgrade", GameData.Paths.UpgradeChipper, "ChipperUpgradeCost")
    end}
    Actions.chipperIncome = {remote = "ChipperAction", step = function()
        if localPlayer:GetAttribute("ChipperIncomeMaxed") == true then return false end
        local cost = attrNumber(localPlayer, "ChipperIncomeUpgradeCost")
        if cost <= 0 or getMoney() < cost then return false end
        if not purchaseGate() then return false end
        return sendRemote("ChipperAction", "income") and "purchase" or false
    end}
    Actions.chipperFinish = {remote = "ChipperAction", step = function()
        local station = getStation(GameData.Paths.UpgradeChipper)
        if not station or attrNumber(station, "ChipperWood") <= 0 then return false end
        return sendRemote("ChipperAction", "finish") and true or false
    end}
    Actions.secondZone = {remote = "StandAction", step = function()
        local plot = getPlot()
        if not plot or plot:GetAttribute(GameData.Paths.SecondZoneUnlockedAttribute) == true then return false end
        local required = tonumber(plot:GetAttribute(GameData.Paths.SecondZoneReqAttribute)) or 0
        local rebirth = tonumber(localPlayer:GetAttribute("Rebirth")) or 0
        if required <= 0 or rebirth < required then return false end
        if not purchaseGate() then return false end
        return sendRemote("StandAction", "buysecondzone") and "purchase" or false
    end}
    Actions.equipBest = {remote = "EquipBest", step = function()
        return sendRemote("EquipBest") and true or false
    end}
    Actions.offline = {remote = "OfflineClaim", step = function()
        if attrNumber(localPlayer, "OfflineClaimable") <= 0 then return false end
        return sendRemote("OfflineClaim") and true or false
    end}
    Actions.daily = {remote = "DailyRewards", step = function()
        local now = os.clock()
        if now - state.dailyRequested > 60 then
            state.dailyRequested = now
            sendRemote("DailyRewards", "requestState")
        end
        if state.dailyKnown and not state.dailyClaimed then
            return sendRemote("DailyRewards", "claim") and true or false
        end
        return false
    end}
    Actions.advent = {remote = "ChristmasAdvent", step = function()
        local now = os.clock()
        if now - state.adventRequested > 60 then
            state.adventRequested = now
            sendRemote("ChristmasAdvent", "requestState")
        end
        local advent = state.advent
        if not advent or advent.closed == true or type(advent.days) ~= "table" then return false end
        for _, entry in ipairs(advent.days) do
            if entry.state == "free" and type(entry.day) == "number" and now - (state.adventSent[entry.day] or -math.huge) > 5 then
                state.adventSent[entry.day] = now
                return sendRemote("ChristmasAdvent", "claim", entry.day) and true or false
            end
        end
        return false
    end}
    Actions.playtime = {remote = "PlaytimeClaim", step = function()
        local seconds = attrNumber(localPlayer, "PlaytimeSeconds")
        local claimed = parseClaimedSlots()
        local now = os.clock()
        for index, slot in ipairs(GameData.PlaytimeRewards.Slots) do
            if seconds >= slot.seconds and not claimed[index] and now - (state.playtimeSent[index] or -math.huge) > 3 then
                state.playtimeSent[index] = now
                return sendRemote("PlaytimeClaim", index) and true or false
            end
        end
        return false
    end}
    Actions.stumpShop = {remote = "StumpShopBuy", step = function()
        local now = os.clock()
        if not state.stockKnown and now - state.stockRequested > 5 or now - state.stockRequested > 45 then
            state.stockRequested = now
            sendRemote("StumpShopSync")
        end
        if not state.stockKnown then return false end
        local money = getMoney()
        local minimumPosition = GameData.RarityPosition[state.minRarity] or 1
        for _, id in ipairs(GameData.Stumps.ShopIds) do
            local rarityPosition = GameData.RarityPosition[GameData.Stumps.RarityNames[id]]
            local price = GameData.Formulas.stumpPrice(id)
            if state.stumpSelection[id] and rarityPosition and rarityPosition >= minimumPosition and (state.stumpStock[id] or 0) > 0 and price > 0 and money >= price then
                if not purchaseGate() then return false end
                state.stumpRequestId = state.stumpRequestId + 1
                local ok = sendRemote("StumpShopBuy", id, state.stumpRequestId)
                if ok then state.stumpStock[id] = state.stumpStock[id] - 1 end
                return ok and "purchase" or false
            end
        end
        return false
    end}
    Actions.rebirth = {remote = "Rebirth", step = function()
        if not state.rebirthArmed then return false end
        local rebirth = tonumber(localPlayer:GetAttribute("Rebirth")) or 0
        local info = GameData.Formulas.rebirthRequirement(rebirth + 1)
        if not info then return false end
        if getMoney() < info.Req.Cash or not discoveredTiers()[info.Req.Axe] then return false end
        if not purchaseGate() then return false end
        return sendRemote("Rebirth") and "purchase" or false
    end}
    Actions.fuse = {remote = "FuseRequest", step = function()
        local fuseState = localPlayer:GetAttribute("FuseState")
        local action = nil
        if fuseState == "Ready" then
            action = "claim"
        elseif fuseState == "Idle" and attrNumber(localPlayer, "FuseSlotCount") >= GameData.Fuse.INPUT_COUNT then
            action = "start"
        end
        if not action then return false end
        local ok, result = sendRemote("FuseRequest", action)
        if not ok or type(result) ~= "table" then return false end
        if result.Success ~= true and result.Reason ~= "Cooldown" and result.Reason ~= "ControllerUnavailable" then
            notifyThrottled("fuse:" .. tostring(result.Reason), 10, "Fuse Machine", "Rejected: " .. tostring(result.Reason))
        end
        return result.Success == true
    end}

    local function delayFor(sliderKey, remoteKey)
        local minimum = RemoteSchema[remoteKey] and RemoteSchema[remoteKey].minInterval or 0.1
        return math.max(state[sliderKey], minimum)
    end

    local function addActionToggle(tab, config)
        local action = Actions[config.Action]
        local toggleObject = tab:CreateToggle({
            Name = config.Name,
            Description = config.Description,
            Flag = "AXT_" .. config.Flag,
            CurrentValue = false,
            Callback = function(value)
                setLoop(config.Action, value, function() return delayFor(config.Delay, action.remote) end, action.step)
            end,
        })
        table.insert(toggleObjects, toggleObject)
        return toggleObject
    end

    local function addNotifyOnlyButton(tab, name, description, interact)
        tab:CreateButton({
            Name = name,
            Description = description,
            Interact = interact,
            Callback = function()
                notify(name, "Unverified: needs more data")
            end,
        })
    end

     local function getTargetPosition(targetName)
        local plot = getPlot()
        if not plot then return nil end
        local instance = plot
        if targetName ~= "My Plot" then
            instance = resolve(plot, GameData.Paths.Utility, GameData.Paths.UpgradeStands, targetName == "Upgrade Tree" and GameData.Paths.UpgradeTree or targetName == "Upgrade Stand" and GameData.Paths.UpgradeStand or GameData.Paths.UpgradeChipper)
        end
        if not instance then return nil end
        local ok, pivot = pcall(function() return instance:GetPivot() end)
        if not ok then return nil end
        return pivot.Position + Vector3.new(0, 5, 0)
    end

    local function buildLeaderLines()
        local lines = {}
        local stats = localPlayer:FindFirstChild("leaderstats")
        if stats then
            for _, child in ipairs(stats:GetChildren()) do
                if child:IsA("ValueBase") then
                    table.insert(lines, {name = child.Name, text = child.Name .. ": " .. valueText(child.Value)})
                else
                    table.insert(lines, {name = child.Name, text = child.Name .. ": " .. child.ClassName})
                end
            end
        end
        table.sort(lines, function(a, b) return a.name < b.name end)
        local output = {}
        for _, line in ipairs(lines) do table.insert(output, line.text) end
        return #output > 0 and table.concat(output, "\n") or "No data"
    end

    local function buildAttributeLines()
        local names = {}
        local attributes = localPlayer:GetAttributes()
        for name in pairs(attributes) do table.insert(names, name) end
        table.sort(names)
        local output = {}
        for _, name in ipairs(names) do
            table.insert(output, name .. ": " .. valueText(attributes[name]))
        end
        return #output > 0 and table.concat(output, "\n") or "No data"
    end

    local function markDirty()
        state.statsDirty = true
    end

    local function bindStats(folder)
        if folder == statsFolder then return end
        disconnectList(statConnections)
        statsFolder = folder
        markDirty()
        if not folder then return end
        local function watch(child)
            if child:IsA("ValueBase") then
                table.insert(statConnections, child.Changed:Connect(markDirty))
            end
        end
        for _, child in ipairs(folder:GetChildren()) do watch(child) end
        table.insert(statConnections, folder.ChildAdded:Connect(function(child)
            watch(child)
            markDirty()
        end))
        table.insert(statConnections, folder.ChildRemoved:Connect(markDirty))
    end

    local statisticsTab = Window:CreateTab("Statistics", 4483362458)
    local _, _, _, leaderController = statisticsTab:CreateParagraph({Title = "Leaderstats", Content = "No data"})
    local _, _, _, attributeController = statisticsTab:CreateParagraph({Title = "Player Attributes", Content = "No data"})

    track(localPlayer.ChildAdded:Connect(function(child)
        if child.Name == "leaderstats" then bindStats(child) end
    end))
    track(localPlayer.AttributeChanged:Connect(markDirty))
    task.spawn(function()
        local folder = localPlayer:WaitForChild("leaderstats", 15)
        if folder and not unloaded then bindStats(folder) end
    end)
    setLoop("StatisticsRefresh", true, function() return 0.75 end, function()
        if not state.statsDirty then return end
        state.statsDirty = false
        leaderController:SetContent(buildLeaderLines())
        attributeController:SetContent(buildAttributeLines())
    end)

    local upgradesTab = Window:CreateTab("Upgrades", 4483362458)
    upgradesTab:CreateSection({Name = "Upgrade Timing", Description = "Shared delay for all upgrade automations"})
    upgradesTab:CreateSlider({Name = "Upgrade Delay", Description = "Seconds between upgrade attempts", Range = {0.1, 10}, Increment = 0.1, CurrentValue = 0.5, Suffix = "s", Flag = "AXT_UpgradeDelay", Callback = function(value) state.upgradeDelay = value end})
    upgradesTab:CreateSection({Name = "Tree", Description = "Upgrade Tree station"})
    addActionToggle(upgradesTab, {Name = "Auto Axe Speed", Description = "Buys axe speed while the cost is affordable and a next multiplier exists", Flag = "AxeSpeed", Action = "axeSpeed", Delay = "upgradeDelay"})
    addActionToggle(upgradesTab, {Name = "Auto Buy Stump", Description = "Buys the next stump while not maxed and affordable", Flag = "BuyStump", Action = "buyStump", Delay = "upgradeDelay"})
    upgradesTab:CreateSection({Name = "Stand", Description = "Upgrade Stand station"})
    addActionToggle(upgradesTab, {Name = "Auto Spin Stand", Description = "Buys the next spin stand while not maxed and affordable", Flag = "SpinStand", Action = "spinStand", Delay = "upgradeDelay"})
    addActionToggle(upgradesTab, {Name = "Auto Luck", Description = "Buys luck upgrades while not maxed and affordable", Flag = "Luck", Action = "luck", Delay = "upgradeDelay"})
    addActionToggle(upgradesTab, {Name = "Auto Mutation Chance", Description = "Buys mutation chance upgrades while not maxed and affordable", Flag = "MutationChance", Action = "mutationChance", Delay = "upgradeDelay"})
    upgradesTab:CreateSection({Name = "Chipper", Description = "Upgrade Chipper station"})
    addActionToggle(upgradesTab, {Name = "Auto Chipper Upgrade", Description = "Upgrades the chipper when the cost is affordable", Flag = "ChipperUpgrade", Action = "chipperUpgrade", Delay = "upgradeDelay"})
    addActionToggle(upgradesTab, {Name = "Auto Chipper Income", Description = "Buys chipper income upgrades while not maxed and affordable", Flag = "ChipperIncome", Action = "chipperIncome", Delay = "upgradeDelay"})
    addActionToggle(upgradesTab, {Name = "Auto Chipper Finish", Description = "Finishes the chipper batch when wood is stored", Flag = "ChipperFinish", Action = "chipperFinish", Delay = "upgradeDelay"})
    upgradesTab:CreateSection({Name = "Axes", Description = "Equip actions"})
    addActionToggle(upgradesTab, {Name = "Auto Equip Best", Description = "Fires the Equip Best action repeatedly", Flag = "EquipBest", Action = "equipBest", Delay = "upgradeDelay"})

    local rewardsTab = Window:CreateTab("Rewards", 4483362458)
    rewardsTab:CreateSlider({Name = "Reward Check Delay", Description = "Seconds between reward checks", Range = {1, 60}, Increment = 1, CurrentValue = 5, Suffix = "s", Flag = "AXT_RewardDelay", Callback = function(value) state.rewardDelay = value end})
    addActionToggle(rewardsTab, {Name = "Auto Offline Claim", Description = "Claims offline earnings when available", Flag = "Offline", Action = "offline", Delay = "rewardDelay"})
    addActionToggle(rewardsTab, {Name = "Auto Daily Reward", Description = "Claims the daily reward when the server reports it as unclaimed", Flag = "Daily", Action = "daily", Delay = "rewardDelay"})
    addActionToggle(rewardsTab, {Name = "Auto Advent Calendar", Description = "Claims every advent day whose state is free", Flag = "Advent", Action = "advent", Delay = "rewardDelay"})
    addActionToggle(rewardsTab, {Name = "Auto Playtime Gifts", Description = "Claims playtime gifts whose required seconds are reached", Flag = "Playtime", Action = "playtime", Delay = "rewardDelay"})

    local shopTab = Window:CreateTab("Shop", 4483362458)
    local stumpOptions = {}
    local stumpOptionToId = {}
    for index = #GameData.Stumps.ShopIds, 1, -1 do
        local id = GameData.Stumps.ShopIds[index]
        local label = GameData.Stumps.DisplayNames[GameData.Stumps.Data.Stumps[id]] or tostring(id)
        table.insert(stumpOptions, label)
        stumpOptionToId[label] = id
    end
    shopTab:CreateSlider({Name = "Shop Delay", Description = "Seconds between stump shop purchase attempts", Range = {0.3, 10}, Increment = 0.1, CurrentValue = 1, Suffix = "s", Flag = "AXT_ShopDelay", Callback = function(value) state.shopDelay = value end})
    local function applyStumpSelection(selection)
        state.stumpSelection = {}
        if type(selection) == "table" then
            for label in pairs(selection) do
                local id = stumpOptionToId[label]
                if id then state.stumpSelection[id] = true end
            end
        end
    end
    local stumpDropdown = shopTab:CreateDropdown({Name = "Stumps To Buy", Description = "Stump types the auto buyer is allowed to purchase", Options = stumpOptions, CurrentOption = stumpOptions[1], MultipleOptions = true, Flag = "AXT_StumpTargets", Callback = applyStumpSelection})
    applyStumpSelection(stumpDropdown.State())
    local rarityDropdown = shopTab:CreateDropdown({Name = "Minimum Rarity", Description = "Skips stumps below this rarity before buying", Options = GameData.RarityOrder, CurrentOption = GameData.RarityOrder[1], Flag = "AXT_MinRarity", Callback = function(option)
        if type(option) == "string" then state.minRarity = option end
    end})
    local savedRarity = rarityDropdown.State()
    if type(savedRarity) == "string" then state.minRarity = savedRarity end
    addActionToggle(shopTab, {Name = "Auto Buy Stump Shop", Description = "Buys selected in-stock stumps that are affordable and meet the rarity filter", Flag = "StumpShop", Action = "stumpShop", Delay = "shopDelay"})

    local progressTab = Window:CreateTab("Rebirth and Progress", 4483362458)
    local _, _, _, goalController = progressTab:CreateParagraph({Title = "Next Goal", Content = "No data"})
    local _, _, _, statusController = progressTab:CreateParagraph({Title = "Automation Status", Content = "No data"})
    progressTab:CreateSlider({Name = "Rebirth Delay", Description = "Seconds between rebirth and fuse checks", Range = {1, 30}, Increment = 1, CurrentValue = 3, Suffix = "s", Flag = "AXT_RebirthDelay", Callback = function(value) state.rebirthDelay = value end})
    progressTab:CreateSlider({Name = "Auto Progress Delay", Description = "Seconds between master progress ticks", Range = {0.3, 10}, Increment = 0.1, CurrentValue = 1, Suffix = "s", Flag = "AXT_ProgressDelay", Callback = function(value) state.progressDelay = value end})

    local function progressTick()
        local purchased = false
        for _, entry in ipairs(GameData.PriorityChain) do
            local action = Actions[entry.action]
            if action then
                if not (purchased and (entry.stage == "spend" or entry.stage == "unlock" or entry.stage == "rebirth")) then
                    local result = action.step()
                    if result == "purchase" then purchased = true end
                end
            end
        end
    end

    local autoProgressToggle = progressTab:CreateToggle({Name = "Auto Progress", Description = "Runs earn, spend, unlock and rebirth in order with at most one purchase per tick", Flag = "AXT_AutoProgress", CurrentValue = false, Callback = function(value)
        setLoop("AutoProgress", value, function() return math.max(state.progressDelay, 0.15) end, progressTick)
    end})
    table.insert(toggleObjects, autoProgressToggle)

    local rebirthToggle
    rebirthToggle = progressTab:CreateToggle({Name = "Auto Rebirth", Description = "Rebirths when cash and axe requirements are met. Resets progress and asks for confirmation", Flag = "AXT_AutoRebirth", CurrentValue = false, Callback = function(value)
        if value and not state.rebirthArmed then
            Gui:ConfirmationAction({
                Title = "Auto Rebirth",
                Message = "Rebirth resets your progress each time the requirements are met. Enable it?",
                ConfirmText = "Enable",
                CancelText = "Cancel",
                OnConfirm = function()
                    state.rebirthArmed = true
                    setLoop("rebirth", true, function() return delayFor("rebirthDelay", "Rebirth") end, Actions.rebirth.step)
                end,
                OnCancel = function()
                    task.defer(function()
                        if rebirthToggle then rebirthToggle.Set(false) end
                    end)
                end,
            })
            return
        end
        if not value then
            state.rebirthArmed = false
            setLoop("rebirth", false, function() return 1 end, Actions.rebirth.step)
        end
    end})
    table.insert(toggleObjects, rebirthToggle)

    addActionToggle(progressTab, {Name = "Auto Second Zone", Description = "Unlocks the second zone once the rebirth requirement is met", Flag = "SecondZone", Action = "secondZone", Delay = "rebirthDelay"})
    addActionToggle(progressTab, {Name = "Auto Fuse Machine", Description = "Claims finished fusions and starts a full machine", Flag = "Fuse", Action = "fuse", Delay = "rebirthDelay"})

    local function buildGoalText()
        local rebirth = tonumber(localPlayer:GetAttribute("Rebirth")) or 0
        local lines = {}
        local info = GameData.Formulas.rebirthRequirement(rebirth + 1)
        if info then
            local money = getMoney()
            table.insert(lines, "Next Rebirth: " .. (rebirth + 1))
            table.insert(lines, "Cash: " .. formatNumber(money) .. " / " .. formatNumber(info.Req.Cash) .. " (remaining " .. formatNumber(math.max(info.Req.Cash - money, 0)) .. ")")
            table.insert(lines, "Axe: " .. GameData.Formulas.axeDisplayName(info.Req.Axe) .. " (" .. (discoveredTiers()[info.Req.Axe] and "discovered" or "not discovered") .. ")")
        else
            table.insert(lines, "Max rebirth reached")
        end
        local plot = getPlot()
        if plot and plot:GetAttribute(GameData.Paths.SecondZoneUnlockedAttribute) ~= true then
            local required = tonumber(plot:GetAttribute(GameData.Paths.SecondZoneReqAttribute)) or GameData.Economy.SECOND_ZONE_REQ_REBIRTH
            table.insert(lines, "Second Zone: rebirth " .. rebirth .. " / " .. required .. " (remaining " .. math.max(required - rebirth, 0) .. ")")
        end
        return table.concat(lines, "\n")
    end

    local function buildStatusText()
        local names = {}
        for name in pairs(activeLoops) do
            if not infrastructureLoops[name] then table.insert(names, name) end
        end
        table.sort(names)
        return #names > 0 and table.concat(names, ", ") or "No automation running"
    end

    setLoop("ProgressPanelRefresh", true, function() return 1 end, function()
        goalController:SetContent(buildGoalText())
        statusController:SetContent(buildStatusText())
    end)

    local teleportTab = Window:CreateTab("Teleport", 4483362458)
    local methodDropdown = teleportTab:CreateDropdown({Name = "Movement Method", Description = "How the character moves to a destination", Options = {"Teleport", "Tween", "Click To Move"}, CurrentOption = "Teleport", Flag = "AXT_MovementMethod", Callback = function(option)
        if type(option) == "string" then state.movementMethod = option end
    end})
    local savedMethod = methodDropdown.State()
    if type(savedMethod) == "string" then state.movementMethod = savedMethod end
    teleportTab:CreateToggle({Name = "Click Destination", Description = "When ON the next screen click or tap sets a destination", CurrentValue = false, Callback = function(value)
        state.clickDestination = value
        if not value then
            removeJobs({ManualClick = true})
            hideMarker()
        end
    end})
    teleportTab:CreateToggle({Name = "Show Destination Marker", Description = "Shows a marker at the clicked destination", Flag = "AXT_ShowMarker", CurrentValue = true, Callback = function(value)
        state.showMarker = value
        if not value then hideMarker() end
    end})
    teleportTab:CreateToggle({Name = "Use Pathfinding", Description = "Follows pathfinding waypoints when using Click To Move", Flag = "AXT_UsePathfinding", CurrentValue = false, Callback = function(value) state.usePathfinding = value end})
    teleportTab:CreateSlider({Name = "Tween Speed", Description = "Studs per second for the Tween method", Range = {10, 300}, Increment = 5, CurrentValue = 60, Suffix = " studs/s", Flag = "AXT_TweenSpeed", Callback = function(value) state.tweenSpeed = value end})
    teleportTab:CreateSlider({Name = "Arrival Distance", Description = "Distance in studs that counts as arrived", Range = {1, 20}, Increment = 1, CurrentValue = 4, Suffix = " studs", Flag = "AXT_ArrivalDistance", Callback = function(value) state.arrivalDistance = value end})
    teleportTab:CreateSlider({Name = "Move Timeout", Description = "Seconds before a walking move falls back to Tween", Range = {2, 30}, Increment = 1, CurrentValue = 8, Suffix = "s", Flag = "AXT_MoveTimeout", Callback = function(value) state.moveTimeout = value end})
    local targetDropdown = teleportTab:CreateDropdown({Name = "Move Target", Description = "Verified plot locations that Move To Selected can use", Options = {"My Plot", "Upgrade Tree", "Upgrade Stand", "Upgrade Chipper"}, CurrentOption = "Upgrade Tree", Flag = "AXT_MoveTarget", Callback = function(option)
        if type(option) == "string" then state.moveTarget = option end
    end})
    local savedTarget = targetDropdown.State()
    if type(savedTarget) == "string" then state.moveTarget = savedTarget end
    teleportTab:CreateButton({Name = "Move To Selected", Description = "Moves to the selected target with the selected method", Interact = "Move", Callback = function()
        local position = getTargetPosition(state.moveTarget)
        if not position then
            notifyThrottled("noTarget", 3, "Teleport", "No valid destination")
            return
        end
        showMarker(position)
        submitJob("MoveToSelected", function(token)
            moveTo(position, {token = token})
            hideMarker()
        end, {target = state.moveTarget, keepPosition = true})
    end})
    teleportTab:CreateButton({Name = "Server Teleport To Plot", Description = "Asks the game to move you to your plot", Interact = "Go", Callback = function()
        submitJob("PlotNav", function()
            sendRemote("PlotNav", "Plot")
            task.wait(GameData.Economy.NAV_COOLDOWN)
        end, {target = "Plot", keepPosition = true, timeout = 5})
    end})
    teleportTab:CreateButton({Name = "Cancel Movement", Description = "Cancels the manual click job and the current manual movement", Interact = "Cancel", Callback = function()
        removeJobs({ManualClick = true, MoveToSelected = true})
        hideMarker()
    end})

    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or not state.clickDestination then return end
        local inputType = input.UserInputType
        if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then return end
        local camera = Workspace.CurrentCamera
        local character, humanoid, rootPart = getCharacter()
        if not camera or not character then return end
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
        if not result or result.Position.Y < Workspace.FallenPartsDestroyHeight + 10 or not insideMap(result.Position) then
            notifyThrottled("noDestination", 4, "Click Destination", "No valid destination")
            return
        end
        local destination = result.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
        showMarker(destination)
        submitJob("ManualClick", function(token)
            moveTo(destination, {token = token})
            hideMarker()
        end, {target = string.format("%d,%d,%d", destination.X, destination.Y, destination.Z), keepPosition = true})
    end))
    track(localPlayer.CharacterRemoving:Connect(function()
        for index = #scheduler.queue, 1, -1 do table.remove(scheduler.queue, index) end
        if scheduler.current and scheduler.current.token then scheduler.current.token.cancelled = true end
        hideMarker()
    end))
    setLoop("MovementScheduler", true, function() return 0.1 end, schedulerTick)
    setLoop("CharacterController", true, function() return 0.25 end, applyCharacter)

    local utilsTab = Window:CreateTab("Utils", 4483362458)
    utilsTab:CreateToggle({Name = "Anti AFK", Description = "Prevents the idle kick using a virtual click", Flag = "AXT_AntiAfk", CurrentValue = false, Callback = function(value)
        if idleConn then
            idleConn:Disconnect()
            idleConn = nil
        end
        if value then
            idleConn = localPlayer.Idled:Connect(function()
                pcall(function()
                    local virtualUser = game:GetService("VirtualUser")
                    virtualUser:CaptureController()
                    virtualUser:ClickButton2(Vector2.new())
                end)
            end)
        end
    end})
    utilsTab:CreateSlider({Name = "Walk Speed", Description = "Walk speed applied while the override is ON", Range = {16, 120}, Increment = 1, CurrentValue = 24, Flag = "AXT_WalkSpeed", Callback = function(value)
        state.walkSpeed = value
        if characterController.requests.WalkSpeed then registerCharacterValue("WalkSpeed", "WalkSpeed", value) end
    end})
    utilsTab:CreateToggle({Name = "Walk Speed Override", Description = "Applies the Walk Speed slider through the character controller", Flag = "AXT_WalkSpeedOn", CurrentValue = false, Callback = function(value)
        if value then
            registerCharacterValue("WalkSpeed", "WalkSpeed", state.walkSpeed)
        else
            unregisterCharacter("WalkSpeed")
        end
    end})
    utilsTab:CreateButton({Name = "Stop All Automation", Description = "Turns every automation OFF and clears the movement queue", Interact = "Stop", Callback = function()
        for _, toggleObject in ipairs(toggleObjects) do
            pcall(function() toggleObject.Set(false) end)
        end
        state.rebirthArmed = false
        for name in pairs(generation) do
            if not infrastructureLoops[name] then
                generation[name] = generation[name] + 1
                activeLoops[name] = nil
            end
        end
        for index = #scheduler.queue, 1, -1 do table.remove(scheduler.queue, index) end
        if scheduler.current and scheduler.current.token then scheduler.current.token.cancelled = true end
        characterController.requests = {}
        notify("Automation", "All automation stopped")
    end})

    local experimentalTab = Window:CreateTab("Experimental", 4483362458)
    experimentalTab:CreateSection({Name = "Warning", Description = "Features here may desync or be rejected by the server"})
    local serverSpinToggle = experimentalTab:CreateToggle({Name = "Server Auto Spin", Description = "Requires the Auto Spin pass. May be rejected without it", Flag = "AXT_ServerAutoSpin", CurrentValue = false, Callback = function(value)
        state.serverAutoSpin = value
        setLoop("serverAutoSpin", value, function() return 1 end, function()
            if localPlayer:GetAttribute("HasAutoSpin") ~= true then
                notifyOnce("noAutoSpin", "Server Auto Spin", "Auto Spin pass not owned")
                return
            end
            if (localPlayer:GetAttribute("AutoSpinOn") == true) ~= state.serverAutoSpin then
                sendRemote("SpinFeature", "auto", state.serverAutoSpin)
            end
        end)
        if not value and localPlayer:GetAttribute("HasAutoSpin") == true and localPlayer:GetAttribute("AutoSpinOn") == true then
            sendRemote("SpinFeature", "auto", false)
        end
    end})
    table.insert(toggleObjects, serverSpinToggle)
    experimentalTab:CreateDropdown({Name = "Dude Upgrade", Description = "Selects a dude upgrade name from game data", Options = {"offline", "OPluck", "mutation", "spin"}, CurrentOption = "offline", Callback = function(option)
        if type(option) == "string" then state.dudeSelection = option end
    end})
    addNotifyOnlyButton(experimentalTab, "Upgrade Dude", "Unverified: the currency and ownership rules are not in the files", "Upgrade")
    addNotifyOnlyButton(experimentalTab, "Level Axe", "Unverified: the stand index mapping is not in the files", "Level")
    addNotifyOnlyButton(experimentalTab, "Craft Stump", "Unverified: stump inventory is not exposed to the client", "Craft")
    addNotifyOnlyButton(experimentalTab, "Chest Action", "Unverified: chest identifiers are not in the files", "Run")
    addNotifyOnlyButton(experimentalTab, "Boss Swing", "Unverified: the boss position and fight zone are not in the files", "Swing")

    local function unload()
        unloaded = true
        for name in pairs(generation) do
            generation[name] = generation[name] + 1
        end
        for index = #connections, 1, -1 do
            pcall(function() connections[index]:Disconnect() end)
            connections[index] = nil
        end
        disconnectList(statConnections)
        if idleConn then
            idleConn:Disconnect()
            idleConn = nil
        end
        for index = #scheduler.queue, 1, -1 do table.remove(scheduler.queue, index) end
        if scheduler.current and scheduler.current.token then scheduler.current.token.cancelled = true end
        stopMovement()
        characterController.requests = {}
        applyCharacter()
        if markerPart then
            markerPart:Destroy()
            markerPart = nil
        end
    end
 
    local TextService = game:GetService("TextService")
    local OWNER_ATTRIBUTE = "OwnerUserId"
    local PLOT_COUNT = 5

    local unloaded = false
    local delaySeconds = 1
    local groups = {Prompt = {}, Touch = {}}
    local master = {Prompt = false, Touch = false}
    local order = {Prompt = 10, Touch = 100000}
    local toggles = {}

    local tab = Window:CreateTab("Auto", 4483362458)

    local function alive()
        return not unloaded and tab.TabContent.Parent ~= nil
    end

    local function notify(content)
        pcall(function() Gui:Notify({Title = "Auto", Content = content, Duration = 3}) end)
    end

    local function getPlot()
        local map = Workspace:FindFirstChild("Map")
        local plots = map and map:FindFirstChild("Plots")
        if not plots then return nil end
        for index = 1, PLOT_COUNT do
            local plot = plots:FindFirstChild("Plot" .. index)
            if plot and plot:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId then
                return plot
            end
        end
        return nil
    end

    -- Path relatif dari plot, supaya flag tetap cocok walau nomor plot berubah
    local function relativePath(object, plot)
        local names = {}
        while object and object ~= plot do
            table.insert(names, 1, object.Name)
            object = object.Parent
        end
        return table.concat(names, ".")
    end

    -- Description BulbGui v3 hanya satu baris; dibuat wrap agar full path terlihat
    local function expandDescription(element)
        local face = element.Label.Parent
        local desc = face:FindFirstChild("Description")
        if not desc then return end
        local outer = face.Parent
        local baseHeight = outer.Size.Y.Offset
        desc.TextTruncate = Enum.TextTruncate.None
        desc.TextWrapped = true
        desc.TextYAlignment = Enum.TextYAlignment.Top

        local function resize()
            local width = desc.AbsoluteSize.X
            if width <= 0 then return end
            local bounds = TextService:GetTextSize(desc.Text, desc.TextSize, desc.Font, Vector2.new(width, 1000))
            local height = math.max(bounds.Y, 14)
            desc.Size = UDim2.new(desc.Size.X.Scale, desc.Size.X.Offset, 0, height)
            outer.Size = UDim2.new(1, 0, 0, baseHeight - 14 + height)
        end

        desc:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
        desc:GetPropertyChangedSignal("Text"):Connect(resize)
        resize()
    end

    tab:CreateSection({Name = "Auto", Description = "Hanya objek di plot milikmu (Plot1 - Plot5)"})

    local _, _, _, status = tab:CreateParagraph({Title = "Plot", Content = "Mencari plot..."})

    tab:CreateSlider({Name = "Delay", Description = "Jeda antar putaran", Range = {0.1, 10}, Increment = 0.1,
        CurrentValue = 1, Suffix = "s", Flag = "AXT_AutoDelay",
        Callback = function(value) delaySeconds = value end})

    local function addToggle(config)
        local toggle = tab:CreateToggle(config)
        table.insert(toggles, toggle)
        expandDescription(toggle)
        return toggle
    end

    addToggle({Name = "Auto Semua Proximity", Description = "Workspace.Map.Plots.<PlotMu> (semua ProximityPrompt)",
        Flag = "AXT_AutoAllPrompt", CurrentValue = false,
        Callback = function(value) master.Prompt = value end})
    addToggle({Name = "Auto Semua TouchInterest", Description = "Workspace.Map.Plots.<PlotMu> (semua TouchInterest)",
        Flag = "AXT_AutoAllTouch", CurrentValue = false,
        Callback = function(value) master.Touch = value end})

    tab:CreateButton({Name = "Matikan Semua Auto", Description = "Mematikan semua toggle di tab ini", Interact = "Stop",
        Callback = function()
            for _, toggle in ipairs(toggles) do
                if toggle.State() then toggle.Set(false) end
            end
        end})

    local promptSection = tab:CreateSection("Proximity")
    promptSection.LayoutOrder = order.Prompt
    local touchSection = tab:CreateSection("TouchInterest")
    touchSection.LayoutOrder = order.Touch

    -- Elemen di atas kedua section diberi urutan tetap
    local position = 0
    for _, child in ipairs(tab.TabContent:GetChildren()) do
        if child:IsA("GuiObject") and child ~= promptSection and child ~= touchSection then
            position = position + 1
            child.LayoutOrder = position - 10
        end
    end

    -- Objek dengan path yang sama digabung jadi satu toggle
    local function addGroup(kind, key, object)
        local group = {on = false, objects = {}, fullPath = object:GetFullName(), name = object.Parent.Name}
        groups[kind][key] = group
        order[kind] = order[kind] + 1
        local toggle = addToggle({
            Name = group.name,
            Description = group.fullPath,
            Flag = "AXT_Auto" .. kind .. ":" .. key,
            CurrentValue = false,
            Callback = function(value) group.on = value end,
        })
        toggle.Frame.LayoutOrder = order[kind]
        group.toggle = toggle
    end

    local function scan()
        for _, list in pairs(groups) do
            for _, group in pairs(list) do group.objects = {} end
        end

        local plot = getPlot()
        if not plot then
            status:SetContent("Plot pribadi belum ditemukan")
        else
            for _, object in ipairs(plot:GetDescendants()) do
                local kind = nil
                if object:IsA("ProximityPrompt") then
                    kind = "Prompt"
                elseif object:IsA("TouchTransmitter") then
                    kind = "Touch"
                end
                if kind then
                    local key = relativePath(object, plot)
                    if not groups[kind][key] then addGroup(kind, key, object) end
                    table.insert(groups[kind][key].objects, object)
                end
            end
        end

        local totals = {Prompt = 0, Touch = 0}
        for kind, list in pairs(groups) do
            for _, group in pairs(list) do
                local count = #group.objects
                totals[kind] = totals[kind] + count
                group.toggle.Label.Text = group.name .. " (x" .. count .. ")"
                -- Perbarui path jika pindah plot
                local first = group.objects[1]
                if first then
                    local desc = group.toggle.Label.Parent:FindFirstChild("Description")
                    if desc then desc.Text = first:GetFullName() end
                end
            end
        end

        if plot then
            status:SetContent(plot:GetFullName() .. "\nProximityPrompt: " .. totals.Prompt
                .. " | TouchInterest: " .. totals.Touch)
        end
    end

    local function firePrompt(prompt)
        if prompt.Parent and prompt.Enabled then
            fireproximityprompt(prompt)
        end
    end

    local function fireTouch(transmitter)
        local part = transmitter.Parent
        local character = localPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not part or not part:IsA("BasePart") then return end
        firetouchinterest(root, part, 0)
        task.wait()
        firetouchinterest(root, part, 1)
    end

    local supported = {
        Prompt = type(fireproximityprompt) == "function",
        Touch = type(firetouchinterest) == "function",
    }
    if not supported.Prompt then notify("Executor tidak mendukung fireproximityprompt") end
    if not supported.Touch then notify("Executor tidak mendukung firetouchinterest") end

    local function runKind(kind, fire)
        if not supported[kind] then return end
        for _, group in pairs(groups[kind]) do
            for _, object in ipairs(group.objects) do
                if not alive() then return end
                if master[kind] or group.on then
                    pcall(fire, object)
                    task.wait(0.05)
                end
            end
        end
    end

    -- Scan dan eksekusi dalam satu loop agar daftar tidak berubah saat diiterasi
    task.spawn(function()
        local lastScan = -math.huge
        while alive() do
            if os.clock() - lastScan >= 3 then
                lastScan = os.clock()
                local ok, err = pcall(scan)
                if not ok then warn("[AutoTab] scan gagal:", err) end
            end
            runKind("Prompt", firePrompt)
            runKind("Touch", fireTouch)
            task.wait(delaySeconds)
        end
    end)
 
    return {
        Tabs = {tab, statisticsTab, upgradesTab, rewardsTab, shopTab, progressTab, teleportTab, utilsTab, experimentalTab},
        Unload = unload,
    }
end

return Framework