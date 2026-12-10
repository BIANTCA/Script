local baseLink = "https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/"

local data = {
 {"Homeless Simulator", 10773205357, 118697556586883, 1},
 {"Saber Simulator", 1312971993, 3823781113, 6},
 {"+1 Jutsu Evolution", 10772942575, 74346700213676, 6}, --DiahLaras
 {"WEAPON SIMULATOR", 9015856507, 109399716520867, 1},
 {"My Zombie Zoo",10766671102,112520004217275,1},
 {"+1 Cat Evolution",10772419911,83855269216949,6},
 {"Merge A Pet",10773816070,126966665845337,6},
 {"Snipe For Animals",10776692342,134649509355224,6},
 {"Throw An Egg Into Space",10775691788,128516664027669,1},
 {"Chop a GIANT Tree!",10771706392,115080437808566,6},
 {"Sell a Million Sushi",10770628276,125866884667103,1}, --Kocak@Yahoo
 {"Hire a Builder! Construction Tycoon",10768894927,103216309503071,1}, ----ayh87
}

local games = {}
for _, g in ipairs(data) do
    games[#games + 1] = {
        Name = g[1],
        GameId = g[2],
        PlaceId = g[3],
        Version = g[4],
        FrameworkUrl = baseLink .. g[2] .. ".lua",
    }
end

return games