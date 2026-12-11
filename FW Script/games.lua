local baseLink = "https://raw.githubusercontent.com/BIANTCA/Script/refs/heads/main/FW%20Script/"

local data = {
 {"HS", 10773205357, 118697556586883, 0},
 {"GP", 1312971993, 3823781113, 6},
 {"MB", 10772942575, 74346700213676, 6}, --DiahLaras
 {"SB", 9015856507, 109399716520867, 0},
 {"2P",10766671102,112520004217275,0},
 {"+/",10772419911,83855269216949,6},
 {"GS",10773816070,126966665845337,6},
 {"WP",10776692342,134649509355224,6},
 {"CG",10771706392,115080437808566,6},
 {"ZL",10770628276,125866884667103,6}, --Kocak@Yahoo
 {"HP",10768894927,103216309503071,6}, --ayh87
 {"S+",10777897914,81368083719558,6}, --Kocak@Yahoo
 {"19",10775927607,99651772496388,0},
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