local Framework = {}

local function __set_list(target, start, values)
	table.move(values, 1, #values, start, target)
end

function Framework.AddScript(Window, Gui)
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local PathfindingService = game:GetService("PathfindingService")
	local LocalPlayer = Players.LocalPlayer

	local Factories = {}
	Factories["AbbreviateNumber"] = function(script, require)
local v_u_1 = {}
local v_u_2 = table.freeze({
	"",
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
	"Qtd",
	"Qid",
	"Sxd",
	"Spd",
	"Ocd",
	"Nvd",
	"V",
	"Uv",
	"Dv",
	"Tv",
	"Qtv",
	"Qiv",
	"Sxv",
	"Spv",
	"Ocv",
	"Nvv",
	"Tg",
	"Utg",
	"Dtg",
	"Ttg",
	"Qttg",
	"Qitg",
	"Sxtg",
	"Sptg",
	"Octg",
	"Nvtg",
	"Qag",
	"Uqag",
	"Dqag",
	"Tqag",
	"Qtqag",
	"Qiqag",
	"Sxqag",
	"Spqag",
	"Ocqag",
	"Nvqag",
	"Qig",
	"Uqig",
	"Dqig",
	"Tqig",
	"Qtqig",
	"Qiqig",
	"Sxqig",
	"Spqig",
	"Ocqig",
	"Nvqig",
	"Sxg",
	"Usxg",
	"Dsxg",
	"Tsxg",
	"Qtsxg",
	"Qisxg",
	"Sxsxg",
	"Spsxg",
	"Ocsxg",
	"Nvsxg",
	"Spg",
	"Uspg",
	"Dspg",
	"Tspg",
	"Qtspg",
	"Qispg",
	"Sxspg",
	"Spspg",
	"Ocspg",
	"Nvspg",
	"Ocg",
	"Uocg",
	"Docg",
	"Tocg",
	"Qtocg",
	"Qiocg",
	"Sxocg",
	"Spocg",
	"Ococg",
	"Nvocg",
	"Nog",
	"Unog",
	"Dnog",
	"Tnog",
	"Qtnog",
	"Qinog",
	"Sxnog",
	"Spnog",
	"Ocnog",
	"Nvnog",
	"Ce"
})
v_u_1.SUFFIXES = v_u_2
local v_u_3 = #v_u_2 - 1
local function v_u_12(p4, p5)
	local v6 = v_u_2[p5 + 1] or ""
	if p4 >= 1000000000000000 then
		return string.format("%.2e", p4) .. v6
	elseif p4 >= 100 then
		local v7 = string.format
		local v8 = p4 + 1e-6
		local v9 = math.floor(v8)
		return v7("%d", (math.min(v9, 999))) .. v6
	elseif p4 >= 10 then
		local v10 = string.format("%.1f", p4)
		if v10:find("%.") then
			v10 = v10:gsub("0+$", ""):gsub("%.$", "")
		end
		return v10 .. v6
	else
		local v11 = string.format("%.2f", p4)
		if v11:find("%.") then
			v11 = v11:gsub("0+$", ""):gsub("%.$", "")
		end
		return v11 .. v6
	end
end
function v_u_1.Abbreviate(p13)
	if p13 ~= p13 then
		return "NaN"
	end
	if p13 < 0 then
		return "-" .. v_u_1.Abbreviate(-p13)
	end
	if p13 == (1 / 0) then
		return "inf"
	end
	if p13 < 1000 then
		local v14 = p13 + 1e-9
		local v15 = math.floor(v14)
		return tostring(v15)
	end
	local v16 = math.log10(p13) / 3
	local v17 = math.floor(v16)
	local v18 = v_u_3
	local v19 = math.min(v17, v18)
	local v20 = p13 / 10 ^ (v19 * 3)
	if v20 >= 1000 and v19 < v_u_3 then
		v19 = v19 + 1
		v20 = v20 / 1000
	end
	return v_u_12(v20, v19)
end
function v_u_1.AbbreviateBigNumberClean(p21)
	if typeof(p21) == "number" then
		return v_u_1.Abbreviate(p21)
	end
	if typeof(p21) == "table" then
		local v22 = p21.m
		if type(v22) == "number" then
			local v23 = p21.e
			if type(v23) == "number" then
				local v24 = p21.m
				local v25 = p21.e
				if v24 == 0 then
					return "0"
				elseif v24 < 0 then
					return "-" .. v_u_1.AbbreviateBigNumberClean({
						["m"] = -v24,
						["e"] = v25
					})
				elseif v25 < 3 then
					return v_u_1.Abbreviate(v24 * 10 ^ v25)
				else
					local v26 = v25 / 3
					local v27 = math.floor(v26)
					local v28 = v_u_3
					local v29 = math.min(v27, v28)
					if v25 - v29 * 3 > 300 then
						return string.format("%.2fe%d", v24, v25)
					else
						return v_u_12(v24 * 10 ^ (v25 - v29 * 3), v29)
					end
				end
			end
		end
	end
	return "0"
end
v_u_1.AbbreviateBigNumber = v_u_1.AbbreviateBigNumberClean
function v_u_1.FormatPlaytime(p30)
	local v31 = math.floor(p30)
	local v32 = v31 / 3600
	local v33 = math.floor(v32)
	local v34 = v31 % 3600 / 60
	local v35 = math.floor(v34)
	local v36 = v31 % 60
	if v33 > 0 then
		return string.format("%dh %dm %ds", v33, v35, v36)
	elseif v35 > 0 then
		return string.format("%dm %ds", v35, v36)
	else
		return string.format("%ds", v36)
	end
end
function v_u_1.FormatWholeNumber(p37)
	local v38 = math.floor(p37)
	if v38 >= 1000 then
		return v_u_1.Abbreviate(v38)
	else
		return tostring(v38)
	end
end
function v_u_1.FormatDecimal(p39, p40)
	local v41 = string.format("%." .. tostring(p40 or 1) .. "f", p39)
	if v41:find("%.") then
		return v41:gsub("0+$", ""):gsub("%.$", "")
	else
		return v41
	end
end
function v_u_1.FormatMult(p42)
	local v43 = p42 or 1
	if v43 >= 1000 then
		return "x" .. v_u_1.Abbreviate(v43)
	else
		return "x" .. v_u_1.FormatDecimal(v43, 1)
	end
end
return v_u_1
	end
	Factories["Abbreviations"] = function(script, require)
local v1 = require(script.Parent.Parent:WaitForChild("AbbreviateNumber")).SUFFIXES
local v2 = {}
for v3 = 2, #v1 do
	local v4 = {
		["Suffix"] = v1[v3],
		["Power"] = (v3 - 1) * 3
	}
	table.insert(v2, v4)
end
return table.freeze(v2)
	end
	Factories["BigNumber"] = function(script, require)
local v_u_1 = require(script.Parent:WaitForChild("AbbreviateNumber"))
local v_u_2 = {}
for _, v3 in require(script:WaitForChild("Abbreviations")) do
	v_u_2[string.lower(v3.Suffix)] = v3.Power
end
local v_u_4 = {}
v_u_4.__index = v_u_4
local function v_u_16(p5, p6)
	if type(p5) ~= "number" or type(p6) ~= "number" then
		error(("BigNumber: invalid value (m=%s, e=%s)"):format(tostring(p5), (tostring(p6))), 3)
		if p5 == 0 then
			return 0, 0
		end
		v9 = math.floor(p6)
		if v9 == p6 then
			v9 = p6
		else
			p5 = p5 * 10 ^ (p6 - v9)
		end
		v10 = math.abs(p5)
		v11 = math.log10(v10)
		v12 = math.floor(v11)
		if v12 ~= 0 then
			p5 = p5 / 10 ^ v12
			v9 = v9 + v12
		end
		v13 = p5 * 10000000000000
		v14 = math.round(v13) / 10000000000000
		v15 = math.abs(v14)
		if v15 >= 10 then
			return v14 / 10, v9 + 1
		end
		if v15 < 1 then
			v14 = v14 * 10
			v9 = v9 - 1
		end
		return v14, v9
	end
	local v7
	if p5 == p5 and p5 ~= (1 / 0) then
		v7 = p5 ~= (-1 / 0)
	else
		v7 = false
	end
	if not v7 then
		error(("BigNumber: invalid value (m=%s, e=%s)"):format(tostring(p5), (tostring(p6))), 3)
		if p5 == 0 then
			return 0, 0
		end
		v9 = math.floor(p6)
		if v9 == p6 then
			v9 = p6
		else
			p5 = p5 * 10 ^ (p6 - v9)
		end
		v10 = math.abs(p5)
		v11 = math.log10(v10)
		v12 = math.floor(v11)
		if v12 ~= 0 then
			p5 = p5 / 10 ^ v12
			v9 = v9 + v12
		end
		v13 = p5 * 10000000000000
		v14 = math.round(v13) / 10000000000000
		v15 = math.abs(v14)
		if v15 >= 10 then
			return v14 / 10, v9 + 1
		end
		if v15 < 1 then
			v14 = v14 * 10
			v9 = v9 - 1
		end
		return v14, v9
	end
	local v8
	if p6 == p6 and p6 ~= (1 / 0) then
		v8 = p6 ~= (-1 / 0)
	else
		v8 = false
	end
	if v8 then
		if p5 == 0 then
			return 0, 0
		end
		v9 = math.floor(p6)
		if v9 == p6 then
			v9 = p6
		else
			p5 = p5 * 10 ^ (p6 - v9)
		end
		v10 = math.abs(p5)
		v11 = math.log10(v10)
		v12 = math.floor(v11)
		if v12 ~= 0 then
			p5 = p5 / 10 ^ v12
			v9 = v9 + v12
		end
		v13 = p5 * 10000000000000
		v14 = math.round(v13) / 10000000000000
		v15 = math.abs(v14)
		if v15 >= 10 then
			return v14 / 10, v9 + 1
		end
		if v15 < 1 then
			v14 = v14 * 10
			v9 = v9 - 1
		end
		return v14, v9
	end
	error(("BigNumber: invalid value (m=%s, e=%s)"):format(tostring(p5), (tostring(p6))), 3)
	if p5 == 0 then
		return 0, 0
	end
	local v9 = math.floor(p6)
	if v9 == p6 then
		v9 = p6
	else
		p5 = p5 * 10 ^ (p6 - v9)
	end
	local v10 = math.abs(p5)
	local v11 = math.log10(v10)
	local v12 = math.floor(v11)
	if v12 ~= 0 then
		p5 = p5 / 10 ^ v12
		v9 = v9 + v12
	end
	local v13 = p5 * 10000000000000
	local v14 = math.round(v13) / 10000000000000
	local v15 = math.abs(v14)
	if v15 >= 10 then
		return v14 / 10, v9 + 1
	end
	if v15 < 1 then
		v14 = v14 * 10
		v9 = v9 - 1
	end
	return v14, v9
end
function v_u_4.new(p17, p18)
	local v19, v20 = v_u_16(p17 or 0, p18 or 0)
	local v21 = v_u_4
	return setmetatable({
		["m"] = v19,
		["e"] = v20
	}, v21)
end
function v_u_4.from(p22)
	local v23 = typeof(p22)
	if v23 == "number" then
		return v_u_4.new(p22, 0)
	end
	if v23 == "table" then
		local v24 = p22.m
		if type(v24) == "number" then
			local v25 = p22.e
			if type(v25) == "number" then
				return v_u_4.new(p22.m, p22.e)
			end
		end
	end
	error("BigNumber.from: expected a number or an {m, e} table, got " .. v23, 2)
end
function v_u_4.parse(p26)
	local v27 = string.gsub(tostring(p26), "[%s,_]", "")
	local v28, v29 = string.match(v27, "^([%+%-]?[%d%.]+)[eE]%+?(%-?%d+)$")
	if v28 and tonumber(v28) then
		return v_u_4.new(tonumber(v28), (tonumber(v29)))
	end
	local v30, v31 = string.match(v27, "^([%+%-]?[%d%.]+)(%a+)$")
	local v32 = v30 and (tonumber(v30) and v_u_2[string.lower(v31)])
	if v32 then
		return v_u_4.new(tonumber(v30), v32)
	end
	local v33 = tonumber(v27)
	if v33 then
		return v_u_4.from(v33)
	end
	error("BigNumber.parse: invalid number format -> " .. tostring(p26), 2)
end
function v_u_4.easy(p34)
	local v35, v36 = string.match(tostring(p34), "^([%+%-]?[%d%.]+)[eE]%+?(%-?%d+)$")
	if v35 and tonumber(v35) then
		return v_u_4.new(tonumber(v35), (tonumber(v36)))
	end
	error("BigNumber.easy: expected scientific notation like 1e+50, got " .. tostring(p34), 2)
end
function v_u_4.easyString(p37)
	return v_u_4.from(p37):toString()
end
function v_u_4.normalize(p38)
	local v39, v40 = v_u_16(p38.m, p38.e)
	p38.m = v39
	p38.e = v40
	return p38
end
function v_u_4.clone(p41)
	local v42 = {
		["m"] = p41.m,
		["e"] = p41.e
	}
	local v43 = v_u_4
	return setmetatable(v42, v43)
end
function v_u_4.compare(p44, p45)
	if getmetatable(p45) ~= v_u_4 then
		p45 = v_u_4.from(p45)
	end
	local v46 = p44.m
	local v47 = p44.e
	local v48 = p45.m
	local v49 = p45.e
	if v46 == v48 and v47 == v49 then
		return 0
	else
		local v50 = v46 > 0 and 1 or (v46 < 0 and -1 or 0)
		local v51 = v48 > 0 and 1 or (v48 < 0 and -1 or 0)
		if v50 == v51 then
			local v52
			if v47 == v49 then
				v52 = math.abs(v46) > math.abs(v48)
			else
				v52 = v49 < v47
			end
			if v52 then
				return v50
			else
				return -v50
			end
		else
			return v51 < v50 and 1 or -1
		end
	end
end
function v_u_4.add(p53, p54)
	if getmetatable(p54) ~= v_u_4 then
		p54 = v_u_4.from(p54)
	end
	if p54.m == 0 then
		local v55 = {
			["m"] = p53.m,
			["e"] = p53.e
		}
		local v56 = v_u_4
		return setmetatable(v55, v56)
	elseif p53.m == 0 then
		local v57 = {
			["m"] = p54.m,
			["e"] = p54.e
		}
		local v58 = v_u_4
		return setmetatable(v57, v58)
	else
		local v59 = p53.e - p54.e
		if v59 > 20 then
			local v60 = {
				["m"] = p53.m,
				["e"] = p53.e
			}
			local v61 = v_u_4
			return setmetatable(v60, v61)
		elseif v59 < -20 then
			local v62 = {
				["m"] = p54.m,
				["e"] = p54.e
			}
			local v63 = v_u_4
			return setmetatable(v62, v63)
		elseif v59 >= 0 then
			return v_u_4.new(p53.m + p54.m * 10 ^ (-v59), p53.e)
		else
			return v_u_4.new(p53.m * 10 ^ v59 + p54.m, p54.e)
		end
	end
end
function v_u_4.sub(p64, p65)
	if getmetatable(p65) ~= v_u_4 then
		p65 = v_u_4.from(p65)
	end
	local v66 = {
		["m"] = -p65.m,
		["e"] = p65.e
	}
	local v67 = v_u_4
	return p64:add((setmetatable(v66, v67)))
end
function v_u_4.mul(p68, p69)
	if getmetatable(p69) ~= v_u_4 then
		p69 = v_u_4.from(p69)
	end
	return v_u_4.new(p68.m * p69.m, p68.e + p69.e)
end
function v_u_4.div(p70, p71)
	if getmetatable(p71) ~= v_u_4 then
		p71 = v_u_4.from(p71)
	end
	if p71.m == 0 then
		error("BigNumber:div: division by zero", 2)
	end
	return v_u_4.new(p70.m / p71.m, p70.e - p71.e)
end
function v_u_4.pow(p72, p73)
	if p73 == 0 then
		local v74 = v_u_4
		return setmetatable({
			["m"] = 1,
			["e"] = 0
		}, v74)
	end
	if p72.m == 0 then
		if p73 < 0 then
			error("BigNumber:pow: zero to a negative power", 2)
		end
		local v75 = v_u_4
		return setmetatable({
			["m"] = 0,
			["e"] = 0
		}, v75)
	end
	local v76 = p73 == math.floor(p73)
	if p72.m < 0 and not v76 then
		error("BigNumber:pow: negative number to a fractional power", 2)
	end
	if math.abs(p73) <= 300 then
		return v_u_4.new(p72.m ^ p73, p72.e * p73)
	end
	local v77 = p72.e
	local v78 = p72.m
	local v79 = math.abs(v78)
	local v80 = p73 * (v77 + math.log10(v79))
	local v81 = math.floor(v80)
	local v82 = 10 ^ (v80 - v81)
	if p72.m < 0 and p73 % 2 == 1 then
		v82 = -v82
	end
	return v_u_4.new(v82, v81)
end
function v_u_4.toString(p83)
	return v_u_1.AbbreviateBigNumberClean(p83)
end
function v_u_4.__add(p84, p85)
	if getmetatable(p84) ~= v_u_4 then
		p84 = v_u_4.from(p84)
	end
	return p84:add(p85)
end
function v_u_4.__sub(p86, p87)
	if getmetatable(p86) ~= v_u_4 then
		p86 = v_u_4.from(p86)
	end
	return p86:sub(p87)
end
function v_u_4.__mul(p88, p89)
	if getmetatable(p88) ~= v_u_4 then
		p88 = v_u_4.from(p88)
	end
	return p88:mul(p89)
end
function v_u_4.__div(p90, p91)
	if getmetatable(p90) ~= v_u_4 then
		p90 = v_u_4.from(p90)
	end
	return p90:div(p91)
end
function v_u_4.__unm(p92)
	local v93 = {
		["m"] = -p92.m,
		["e"] = p92.e
	}
	local v94 = v_u_4
	return setmetatable(v93, v94)
end
function v_u_4.__eq(p95, p96)
	if getmetatable(p95) ~= v_u_4 then
		p95 = v_u_4.from(p95)
	end
	return p95:compare(p96) == 0
end
function v_u_4.__lt(p97, p98)
	if getmetatable(p97) ~= v_u_4 then
		p97 = v_u_4.from(p97)
	end
	return p97:compare(p98) < 0
end
function v_u_4.__le(p99, p100)
	if getmetatable(p99) ~= v_u_4 then
		p99 = v_u_4.from(p99)
	end
	return p99:compare(p100) <= 0
end
function v_u_4.__tostring(p101)
	return p101:toString()
end
return v_u_4
	end
	Factories["CountryData"] = function(script, require)
local v_u_7 = {
	["UNKNOWN_CODE"] = "UK",
	["Countries"] = {
		["US"] = {
			["Name"] = "United States",
			["Emoji"] = "\240\159\135\186\240\159\135\184",
			["Decal"] = "rbxassetid://6764359716"
		},
		["GB"] = {
			["Name"] = "United Kingdom",
			["Emoji"] = "\240\159\135\172\240\159\135\167",
			["Decal"] = "rbxassetid://6764345672"
		},
		["CA"] = {
			["Name"] = "Canada",
			["Emoji"] = "\240\159\135\168\240\159\135\166",
			["Decal"] = "rbxassetid://6764337760"
		},
		["AF"] = {
			["Name"] = "Afghanistan",
			["Emoji"] = "\240\159\135\166\240\159\135\171",
			["Decal"] = "rbxassetid://6882819845"
		},
		["AX"] = {
			["Name"] = "Aland Islands",
			["Emoji"] = "\240\159\135\166\240\159\135\189",
			["Decal"] = "rbxassetid://6882819880"
		},
		["AL"] = {
			["Name"] = "Albania",
			["Emoji"] = "\240\159\135\166\240\159\135\177",
			["Decal"] = "rbxassetid://6763730547"
		},
		["DZ"] = {
			["Name"] = "Algeria",
			["Emoji"] = "\240\159\135\169\240\159\135\191",
			["Decal"] = "rbxassetid://6763744041"
		},
		["AS"] = {
			["Name"] = "American Samoa",
			["Emoji"] = "\240\159\135\166\240\159\135\184",
			["Decal"] = "rbxassetid://6882819853"
		},
		["AD"] = {
			["Name"] = "Andorra",
			["Emoji"] = "\240\159\135\166\240\159\135\169",
			["Decal"] = "rbxassetid://6882819843"
		},
		["AO"] = {
			["Name"] = "Angola",
			["Emoji"] = "\240\159\135\166\240\159\135\180",
			["Decal"] = "rbxassetid://6882819852"
		},
		["AI"] = {
			["Name"] = "Anguilla",
			["Emoji"] = "\240\159\135\166\240\159\135\174",
			["Decal"] = "rbxassetid://6882819846"
		},
		["AQ"] = {
			["Name"] = "Antarctica",
			["Emoji"] = "\240\159\135\166\240\159\135\182",
			["Decal"] = "rbxassetid://6882819858"
		},
		["AG"] = {
			["Name"] = "Antigua and Barbuda",
			["Emoji"] = "\240\159\135\166\240\159\135\172",
			["Decal"] = "rbxassetid://6882819871"
		},
		["AR"] = {
			["Name"] = "Argentina",
			["Emoji"] = "\240\159\135\166\240\159\135\183",
			["Decal"] = "rbxassetid://6882819949"
		},
		["AM"] = {
			["Name"] = "Armenia",
			["Emoji"] = "\240\159\135\166\240\159\135\178",
			["Decal"] = "rbxassetid://6763829736"
		},
		["AW"] = {
			["Name"] = "Aruba",
			["Emoji"] = "\240\159\135\166\240\159\135\188",
			["Decal"] = "rbxassetid://6882819905"
		},
		["AU"] = {
			["Name"] = "Australia",
			["Emoji"] = "\240\159\135\166\240\159\135\186",
			["Decal"] = "rbxassetid://6764334502"
		},
		["AT"] = {
			["Name"] = "Austria",
			["Emoji"] = "\240\159\135\166\240\159\135\185",
			["Decal"] = "rbxassetid://6764386265"
		},
		["AZ"] = {
			["Name"] = "Azerbaijan",
			["Emoji"] = "\240\159\135\166\240\159\135\191",
			["Decal"] = "rbxassetid://6763821734"
		},
		["BS"] = {
			["Name"] = "Bahamas",
			["Emoji"] = "\240\159\135\167\240\159\135\184",
			["Decal"] = "rbxassetid://6882819872"
		},
		["BH"] = {
			["Name"] = "Bahrain",
			["Emoji"] = "\240\159\135\167\240\159\135\173",
			["Decal"] = "rbxassetid://6883287140"
		},
		["BD"] = {
			["Name"] = "Bangladesh",
			["Emoji"] = "\240\159\135\167\240\159\135\169",
			["Decal"] = "rbxassetid://6763865775"
		},
		["BB"] = {
			["Name"] = "Barbados",
			["Emoji"] = "\240\159\135\167\240\159\135\167",
			["Decal"] = "rbxassetid://6882819930"
		},
		["BY"] = {
			["Name"] = "Belarus",
			["Emoji"] = "\240\159\135\167\240\159\135\190",
			["Decal"] = "rbxassetid://6763863746"
		},
		["BE"] = {
			["Name"] = "Belgium",
			["Emoji"] = "\240\159\135\167\240\159\135\170",
			["Decal"] = "rbxassetid://6764330905"
		},
		["BZ"] = {
			["Name"] = "Belize",
			["Emoji"] = "\240\159\135\167\240\159\135\191",
			["Decal"] = "rbxassetid://6764336206"
		},
		["BJ"] = {
			["Name"] = "Benin",
			["Emoji"] = "\240\159\135\167\240\159\135\175",
			["Decal"] = "rbxassetid://6883394870"
		},
		["BM"] = {
			["Name"] = "Bermuda",
			["Emoji"] = "\240\159\135\167\240\159\135\178",
			["Decal"] = "rbxassetid://6882819860"
		},
		["BT"] = {
			["Name"] = "Bhutan",
			["Emoji"] = "\240\159\135\167\240\159\135\185",
			["Decal"] = "rbxassetid://6882819931"
		},
		["BO"] = {
			["Name"] = "Bolivia",
			["Emoji"] = "\240\159\135\167\240\159\135\180",
			["Decal"] = "rbxassetid://6882819850"
		},
		["BQ"] = {
			["Name"] = "Bonaire, Saint Eustatius and Saba",
			["Emoji"] = "\240\159\135\167\240\159\135\182",
			["Decal"] = "rbxassetid://6764343453"
		},
		["BA"] = {
			["Name"] = "Bosnia and Herzegovina",
			["Emoji"] = "\240\159\135\167\240\159\135\166",
			["Decal"] = "rbxassetid://6763869498"
		},
		["BW"] = {
			["Name"] = "Botswana",
			["Emoji"] = "\240\159\135\167\240\159\135\188",
			["Decal"] = "rbxassetid://6882819856"
		},
		["BV"] = {
			["Name"] = "Bouvet Island",
			["Emoji"] = "\240\159\135\167\240\159\135\187",
			["Decal"] = "rbxassetid://6882819854"
		},
		["BR"] = {
			["Name"] = "Brazil",
			["Emoji"] = "\240\159\135\167\240\159\135\183",
			["Decal"] = "rbxassetid://6882819874"
		},
		["IO"] = {
			["Name"] = "British Indian Ocean Territory",
			["Emoji"] = "\240\159\135\174\240\159\135\180",
			["Decal"] = "rbxassetid://6882819898"
		},
		["BN"] = {
			["Name"] = "Brunei Darussalam",
			["Emoji"] = "\240\159\135\167\240\159\135\179",
			["Decal"] = "rbxassetid://6882819950"
		},
		["BG"] = {
			["Name"] = "Bulgaria",
			["Emoji"] = "\240\159\135\167\240\159\135\172",
			["Decal"] = "rbxassetid://6763874213"
		},
		["BF"] = {
			["Name"] = "Burkina Faso",
			["Emoji"] = "\240\159\135\167\240\159\135\171",
			["Decal"] = "rbxassetid://6883387659"
		},
		["BI"] = {
			["Name"] = "Burundi",
			["Emoji"] = "\240\159\135\167\240\159\135\174",
			["Decal"] = "rbxassetid://6882819851"
		},
		["KH"] = {
			["Name"] = "Cambodia",
			["Emoji"] = "\240\159\135\176\240\159\135\173",
			["Decal"] = "rbxassetid://6882819959"
		},
		["CM"] = {
			["Name"] = "Cameroon",
			["Emoji"] = "\240\159\135\168\240\159\135\178",
			["Decal"] = "rbxassetid://6882819868"
		},
		["CV"] = {
			["Name"] = "Cape Verde",
			["Emoji"] = "\240\159\135\168\240\159\135\187",
			["Decal"] = "rbxassetid://6882819876"
		},
		["KY"] = {
			["Name"] = "Cayman Islands",
			["Emoji"] = "\240\159\135\176\240\159\135\190",
			["Decal"] = "rbxassetid://6882819912"
		},
		["CF"] = {
			["Name"] = "Central African Republic",
			["Emoji"] = "\240\159\135\168\240\159\135\171",
			["Decal"] = "rbxassetid://6882819875"
		},
		["TD"] = {
			["Name"] = "Chad",
			["Emoji"] = "\240\159\135\185\240\159\135\169",
			["Decal"] = "rbxassetid://6883078733"
		},
		["CL"] = {
			["Name"] = "Chile",
			["Emoji"] = "\240\159\135\168\240\159\135\177",
			["Decal"] = "rbxassetid://6882819900"
		},
		["CN"] = {
			["Name"] = "China",
			["Emoji"] = "\240\159\135\168\240\159\135\179",
			["Decal"] = "rbxassetid://6763887664"
		},
		["CX"] = {
			["Name"] = "Christmas Island",
			["Emoji"] = "\240\159\135\168\240\159\135\189",
			["Decal"] = "rbxassetid://6882819863"
		},
		["CC"] = {
			["Name"] = "Cocos Islands",
			["Emoji"] = "\240\159\135\168\240\159\135\168",
			["Decal"] = "rbxassetid://6882819893"
		},
		["CO"] = {
			["Name"] = "Colombia",
			["Emoji"] = "\240\159\135\168\240\159\135\180",
			["Decal"] = "rbxassetid://6882819855"
		},
		["KM"] = {
			["Name"] = "Comoros",
			["Emoji"] = "\240\159\135\176\240\159\135\178",
			["Decal"] = "rbxassetid://6882819908"
		},
		["CG"] = {
			["Name"] = "Congo",
			["Emoji"] = "\240\159\135\168\240\159\135\172",
			["Decal"] = "rbxassetid://6882819864"
		},
		["CD"] = {
			["Name"] = "Congo (DRC)",
			["Emoji"] = "\240\159\135\168\240\159\135\169",
			["Decal"] = "rbxassetid://6882819859"
		},
		["CK"] = {
			["Name"] = "Cook Islands",
			["Emoji"] = "\240\159\135\168\240\159\135\176",
			["Decal"] = "rbxassetid://6882819867"
		},
		["CR"] = {
			["Name"] = "Costa Rica",
			["Emoji"] = "\240\159\135\168\240\159\135\183",
			["Decal"] = "rbxassetid://6882819866"
		},
		["CI"] = {
			["Name"] = "Ivory Coast",
			["Emoji"] = "\240\159\135\168\240\159\135\174",
			["Decal"] = "rbxassetid://6883449244"
		},
		["HR"] = {
			["Name"] = "Croatia",
			["Emoji"] = "\240\159\135\173\240\159\135\183",
			["Decal"] = "rbxassetid://6764319789"
		},
		["CU"] = {
			["Name"] = "Cuba",
			["Emoji"] = "\240\159\135\168\240\159\135\186",
			["Decal"] = "rbxassetid://6882819901"
		},
		["CW"] = {
			["Name"] = "Curacao",
			["Emoji"] = "\240\159\135\168\240\159\135\188",
			["Decal"] = "rbxassetid://6882819870"
		},
		["CY"] = {
			["Name"] = "Cyprus",
			["Emoji"] = "\240\159\135\168\240\159\135\190",
			["Decal"] = "rbxassetid://6882819889"
		},
		["CZ"] = {
			["Name"] = "Czech Republic",
			["Emoji"] = "\240\159\135\168\240\159\135\191",
			["Decal"] = "rbxassetid://6764323270"
		},
		["DK"] = {
			["Name"] = "Denmark",
			["Emoji"] = "\240\159\135\169\240\159\135\176",
			["Decal"] = "rbxassetid://6764325301"
		},
		["DJ"] = {
			["Name"] = "Djibouti",
			["Emoji"] = "\240\159\135\169\240\159\135\175",
			["Decal"] = "rbxassetid://6882819903"
		},
		["DM"] = {
			["Name"] = "Dominica",
			["Emoji"] = "\240\159\135\169\240\159\135\178",
			["Decal"] = "rbxassetid://6882819861"
		},
		["DO"] = {
			["Name"] = "Dominican Republic",
			["Emoji"] = "\240\159\135\169\240\159\135\180",
			["Decal"] = "rbxassetid://6882819886"
		},
		["EC"] = {
			["Name"] = "Ecuador",
			["Emoji"] = "\240\159\135\170\240\159\135\168",
			["Decal"] = "rbxassetid://6882819935"
		},
		["EG"] = {
			["Name"] = "Egypt",
			["Emoji"] = "\240\159\135\170\240\159\135\172",
			["Decal"] = "rbxassetid://6763767978"
		},
		["SV"] = {
			["Name"] = "El Salvador",
			["Emoji"] = "\240\159\135\184\240\159\135\187",
			["Decal"] = "rbxassetid://6883078883"
		},
		["GQ"] = {
			["Name"] = "Equatorial Guinea",
			["Emoji"] = "\240\159\135\172\240\159\135\182",
			["Decal"] = "rbxassetid://6882819958"
		},
		["ER"] = {
			["Name"] = "Eritrea",
			["Emoji"] = "\240\159\135\170\240\159\135\183",
			["Decal"] = "rbxassetid://6882819884"
		},
		["EE"] = {
			["Name"] = "Estonia",
			["Emoji"] = "\240\159\135\170\240\159\135\170",
			["Decal"] = "rbxassetid://6764361690"
		},
		["ET"] = {
			["Name"] = "Ethiopia",
			["Emoji"] = "\240\159\135\170\240\159\135\185",
			["Decal"] = "rbxassetid://6763735707"
		},
		["FK"] = {
			["Name"] = "Falkland Islands",
			["Emoji"] = "\240\159\135\171\240\159\135\176",
			["Decal"] = "rbxassetid://6882819922"
		},
		["FO"] = {
			["Name"] = "Faroe Islands",
			["Emoji"] = "\240\159\135\171\240\159\135\180",
			["Decal"] = "rbxassetid://6764366878"
		},
		["FJ"] = {
			["Name"] = "Fiji",
			["Emoji"] = "\240\159\135\171\240\159\135\175",
			["Decal"] = "rbxassetid://6882819887"
		},
		["FI"] = {
			["Name"] = "Finland",
			["Emoji"] = "\240\159\135\171\240\159\135\174",
			["Decal"] = "rbxassetid://6764375340"
		},
		["FR"] = {
			["Name"] = "France",
			["Emoji"] = "\240\159\135\171\240\159\135\183",
			["Decal"] = "rbxassetid://6764378677"
		},
		["GF"] = {
			["Name"] = "French Guiana",
			["Emoji"] = "\240\159\135\172\240\159\135\171",
			["Decal"] = "rbxassetid://6883398444"
		},
		["PF"] = {
			["Name"] = "French Polynesia",
			["Emoji"] = "\240\159\135\181\240\159\135\171",
			["Decal"] = "rbxassetid://6883078751"
		},
		["TF"] = {
			["Name"] = "French Southern Territories",
			["Emoji"] = "\240\159\135\185\240\159\135\171",
			["Decal"] = "rbxassetid://6883287143"
		},
		["GA"] = {
			["Name"] = "Gabon",
			["Emoji"] = "\240\159\135\172\240\159\135\166",
			["Decal"] = "rbxassetid://6882819915"
		},
		["GM"] = {
			["Name"] = "Gambia",
			["Emoji"] = "\240\159\135\172\240\159\135\178",
			["Decal"] = "rbxassetid://6882819869"
		},
		["GE"] = {
			["Name"] = "Georgia",
			["Emoji"] = "\240\159\135\172\240\159\135\170",
			["Decal"] = "rbxassetid://6882819897"
		},
		["DE"] = {
			["Name"] = "Germany",
			["Emoji"] = "\240\159\135\169\240\159\135\170",
			["Decal"] = "rbxassetid://6764388493"
		},
		["GH"] = {
			["Name"] = "Ghana",
			["Emoji"] = "\240\159\135\172\240\159\135\173",
			["Decal"] = "rbxassetid://6882819917"
		},
		["GI"] = {
			["Name"] = "Gibraltar",
			["Emoji"] = "\240\159\135\172\240\159\135\174",
			["Decal"] = "rbxassetid://6882819913"
		},
		["GR"] = {
			["Name"] = "Greece",
			["Emoji"] = "\240\159\135\172\240\159\135\183",
			["Decal"] = "rbxassetid://6882819891"
		},
		["GL"] = {
			["Name"] = "Greenland",
			["Emoji"] = "\240\159\135\172\240\159\135\177",
			["Decal"] = "rbxassetid://6882819939"
		},
		["GD"] = {
			["Name"] = "Grenada",
			["Emoji"] = "\240\159\135\172\240\159\135\169",
			["Decal"] = "rbxassetid://6882819879"
		},
		["GP"] = {
			["Name"] = "Guadeloupe",
			["Emoji"] = "\240\159\135\172\240\159\135\181",
			["Decal"] = "rbxassetid://6882819927"
		},
		["GU"] = {
			["Name"] = "Guam",
			["Emoji"] = "\240\159\135\172\240\159\135\186",
			["Decal"] = "rbxassetid://6882819911"
		},
		["GT"] = {
			["Name"] = "Guatemala",
			["Emoji"] = "\240\159\135\172\240\159\135\185",
			["Decal"] = "rbxassetid://6882819925"
		},
		["GG"] = {
			["Name"] = "Guernsey",
			["Emoji"] = "\240\159\135\172\240\159\135\172",
			["Decal"] = "rbxassetid://6882819920"
		},
		["GN"] = {
			["Name"] = "Guinea",
			["Emoji"] = "\240\159\135\172\240\159\135\179",
			["Decal"] = "rbxassetid://6882819888"
		},
		["GW"] = {
			["Name"] = "Guinea-Bissau",
			["Emoji"] = "\240\159\135\172\240\159\135\188",
			["Decal"] = "rbxassetid://6882819948"
		},
		["GY"] = {
			["Name"] = "Guyana",
			["Emoji"] = "\240\159\135\172\240\159\135\190",
			["Decal"] = "rbxassetid://6882819881"
		},
		["HT"] = {
			["Name"] = "Haiti",
			["Emoji"] = "\240\159\135\173\240\159\135\185",
			["Decal"] = "rbxassetid://6882819916"
		},
		["HM"] = {
			["Name"] = "Heard Island and the McDonald Islands",
			["Emoji"] = "\240\159\135\173\240\159\135\178",
			["Decal"] = "rbxassetid://6882819894"
		},
		["VA"] = {
			["Name"] = "Vatican City",
			["Emoji"] = "\240\159\135\187\240\159\135\166",
			["Decal"] = "rbxassetid://6883078805"
		},
		["HN"] = {
			["Name"] = "Honduras",
			["Emoji"] = "\240\159\135\173\240\159\135\179",
			["Decal"] = "rbxassetid://6882819895"
		},
		["HK"] = {
			["Name"] = "Hong Kong",
			["Emoji"] = "\240\159\135\173\240\159\135\176",
			["Decal"] = "rbxassetid://6763892416"
		},
		["HU"] = {
			["Name"] = "Hungary",
			["Emoji"] = "\240\159\135\173\240\159\135\186",
			["Decal"] = "rbxassetid://6883401545"
		},
		["IS"] = {
			["Name"] = "Iceland",
			["Emoji"] = "\240\159\135\174\240\159\135\184",
			["Decal"] = "rbxassetid://6882819902"
		},
		["IN"] = {
			["Name"] = "India",
			["Emoji"] = "\240\159\135\174\240\159\135\179",
			["Decal"] = "rbxassetid://6763825405"
		},
		["ID"] = {
			["Name"] = "Indonesia",
			["Emoji"] = "\240\159\135\174\240\159\135\169",
			["Decal"] = "rbxassetid://6882819883"
		},
		["IR"] = {
			["Name"] = "Iran",
			["Emoji"] = "\240\159\135\174\240\159\135\183",
			["Decal"] = "rbxassetid://6764372481"
		},
		["IQ"] = {
			["Name"] = "Iraq",
			["Emoji"] = "\240\159\135\174\240\159\135\182",
			["Decal"] = "rbxassetid://6883287152"
		},
		["IE"] = {
			["Name"] = "Ireland",
			["Emoji"] = "\240\159\135\174\240\159\135\170",
			["Decal"] = "rbxassetid://6764348841"
		},
		["IM"] = {
			["Name"] = "Isle of Man",
			["Emoji"] = "\240\159\135\174\240\159\135\178",
			["Decal"] = "rbxassetid://6882819919"
		},
		["IL"] = {
			["Name"] = "Israel",
			["Emoji"] = "\240\159\135\174\240\159\135\177",
			["Decal"] = "rbxassetid://6882819922"
		},
		["IT"] = {
			["Name"] = "Italy",
			["Emoji"] = "\240\159\135\174\240\159\135\185",
			["Decal"] = "rbxassetid://6882819890"
		},
		["JM"] = {
			["Name"] = "Jamaica",
			["Emoji"] = "\240\159\135\175\240\159\135\178",
			["Decal"] = "rbxassetid://6764350522"
		},
		["JP"] = {
			["Name"] = "Japan",
			["Emoji"] = "\240\159\135\175\240\159\135\181",
			["Decal"] = "rbxassetid://6882819910"
		},
		["JE"] = {
			["Name"] = "Jersey",
			["Emoji"] = "\240\159\135\175\240\159\135\170",
			["Decal"] = "rbxassetid://6882819918"
		},
		["JO"] = {
			["Name"] = "Jordan",
			["Emoji"] = "\240\159\135\175\240\159\135\180",
			["Decal"] = "rbxassetid://6763778342"
		},
		["KZ"] = {
			["Name"] = "Kazakhstan",
			["Emoji"] = "\240\159\135\176\240\159\135\191",
			["Decal"] = "rbxassetid://6883405050"
		},
		["KE"] = {
			["Name"] = "Kenya",
			["Emoji"] = "\240\159\135\176\240\159\135\170",
			["Decal"] = "rbxassetid://6882819924"
		},
		["KI"] = {
			["Name"] = "Kiribati",
			["Emoji"] = "\240\159\135\176\240\159\135\174",
			["Decal"] = "rbxassetid://6882819933"
		},
		["KP"] = {
			["Name"] = "North Korea",
			["Emoji"] = "\240\159\135\176\240\159\135\181",
			["Decal"] = "rbxassetid://6882819904"
		},
		["KR"] = {
			["Name"] = "South Korea",
			["Emoji"] = "\240\159\135\176\240\159\135\183",
			["Decal"] = "rbxassetid://6882819896"
		},
		["KW"] = {
			["Name"] = "Kuwait",
			["Emoji"] = "\240\159\135\176\240\159\135\188",
			["Decal"] = "rbxassetid://6763783022"
		},
		["KG"] = {
			["Name"] = "Kyrgyzstan",
			["Emoji"] = "\240\159\135\176\240\159\135\172",
			["Decal"] = "rbxassetid://6882819936"
		},
		["LA"] = {
			["Name"] = "Laos",
			["Emoji"] = "\240\159\135\177\240\159\135\166",
			["Decal"] = "rbxassetid://6882819932"
		},
		["LV"] = {
			["Name"] = "Latvia",
			["Emoji"] = "\240\159\135\177\240\159\135\187",
			["Decal"] = "rbxassetid://6882819926"
		},
		["LB"] = {
			["Name"] = "Lebanon",
			["Emoji"] = "\240\159\135\177\240\159\135\167",
			["Decal"] = "rbxassetid://6763785606"
		},
		["LS"] = {
			["Name"] = "Lesotho",
			["Emoji"] = "\240\159\135\177\240\159\135\184",
			["Decal"] = "rbxassetid://6882819960"
		},
		["LR"] = {
			["Name"] = "Liberia",
			["Emoji"] = "\240\159\135\177\240\159\135\183",
			["Decal"] = "rbxassetid://6883448815"
		},
		["LY"] = {
			["Name"] = "Libya",
			["Emoji"] = "\240\159\135\177\240\159\135\190",
			["Decal"] = "rbxassetid://6763789785"
		},
		["LI"] = {
			["Name"] = "Liechtenstein",
			["Emoji"] = "\240\159\135\177\240\159\135\174",
			["Decal"] = "rbxassetid://6883431715"
		},
		["LT"] = {
			["Name"] = "Lithuania",
			["Emoji"] = "\240\159\135\177\240\159\135\185",
			["Decal"] = "rbxassetid://6882819899"
		},
		["LU"] = {
			["Name"] = "Luxembourg",
			["Emoji"] = "\240\159\135\177\240\159\135\186",
			["Decal"] = "rbxassetid://6764380743"
		},
		["MO"] = {
			["Name"] = "Macao",
			["Emoji"] = "\240\159\135\178\240\159\135\180",
			["Decal"] = "rbxassetid://6763894285"
		},
		["MK"] = {
			["Name"] = "Macedonia",
			["Emoji"] = "\240\159\135\178\240\159\135\176",
			["Decal"] = "rbxassetid://6764364751"
		},
		["MG"] = {
			["Name"] = "Madagascar",
			["Emoji"] = "\240\159\135\178\240\159\135\172",
			["Decal"] = "rbxassetid://6883449535"
		},
		["MW"] = {
			["Name"] = "Malawi",
			["Emoji"] = "\240\159\135\178\240\159\135\188",
			["Decal"] = "rbxassetid://6883078754"
		},
		["MY"] = {
			["Name"] = "Malaysia",
			["Emoji"] = "\240\159\135\178\240\159\135\190",
			["Decal"] = "rbxassetid://6883078679"
		},
		["MV"] = {
			["Name"] = "Maldives",
			["Emoji"] = "\240\159\135\178\240\159\135\187",
			["Decal"] = "rbxassetid://6764328580"
		},
		["ML"] = {
			["Name"] = "Mali",
			["Emoji"] = "\240\159\135\178\240\159\135\177",
			["Decal"] = "rbxassetid://6882819956"
		},
		["MT"] = {
			["Name"] = "Malta",
			["Emoji"] = "\240\159\135\178\240\159\135\185",
			["Decal"] = "rbxassetid://6883078690"
		},
		["MH"] = {
			["Name"] = "Marshall Islands",
			["Emoji"] = "\240\159\135\178\240\159\135\173",
			["Decal"] = "rbxassetid://6882819962"
		},
		["MQ"] = {
			["Name"] = "Martinique",
			["Emoji"] = "\240\159\135\178\240\159\135\182",
			["Decal"] = "rbxassetid://6883078704"
		},
		["MR"] = {
			["Name"] = "Mauritania",
			["Emoji"] = "\240\159\135\178\240\159\135\183",
			["Decal"] = "rbxassetid://6883078882"
		},
		["MU"] = {
			["Name"] = "Mauritius",
			["Emoji"] = "\240\159\135\178\240\159\135\186",
			["Decal"] = "rbxassetid://6883078728"
		},
		["YT"] = {
			["Name"] = "Mayotte",
			["Emoji"] = "\240\159\135\190\240\159\135\185",
			["Decal"] = "rbxassetid://6883078714"
		},
		["MX"] = {
			["Name"] = "Mexico",
			["Emoji"] = "\240\159\135\178\240\159\135\189",
			["Decal"] = "rbxassetid://6883078747"
		},
		["FM"] = {
			["Name"] = "Micronesia",
			["Emoji"] = "\240\159\135\171\240\159\135\178",
			["Decal"] = "rbxassetid://6882819878"
		},
		["MD"] = {
			["Name"] = "Moldova",
			["Emoji"] = "\240\159\135\178\240\159\135\169",
			["Decal"] = "rbxassetid://6882819928"
		},
		["MC"] = {
			["Name"] = "Monaco",
			["Emoji"] = "\240\159\135\178\240\159\135\168",
			["Decal"] = "rbxassetid://6882819953"
		},
		["MN"] = {
			["Name"] = "Mongolia",
			["Emoji"] = "\240\159\135\178\240\159\135\179",
			["Decal"] = "rbxassetid://6882819973"
		},
		["ME"] = {
			["Name"] = "Montenegro",
			["Emoji"] = "\240\159\135\178\240\159\135\170",
			["Decal"] = "rbxassetid://6882819923"
		},
		["MS"] = {
			["Name"] = "Montserrat",
			["Emoji"] = "\240\159\135\178\240\159\135\184",
			["Decal"] = "rbxassetid://6883078694"
		},
		["MA"] = {
			["Name"] = "Morocco",
			["Emoji"] = "\240\159\135\178\240\159\135\166",
			["Decal"] = "rbxassetid://6763792275"
		},
		["MZ"] = {
			["Name"] = "Mozambique",
			["Emoji"] = "\240\159\135\178\240\159\135\191",
			["Decal"] = "rbxassetid://6883078713"
		},
		["MM"] = {
			["Name"] = "Myanmar",
			["Emoji"] = "\240\159\135\178\240\159\135\178",
			["Decal"] = "rbxassetid://6763879470"
		},
		["NA"] = {
			["Name"] = "Namibia",
			["Emoji"] = "\240\159\135\179\240\159\135\166",
			["Decal"] = "rbxassetid://6883078723"
		},
		["NR"] = {
			["Name"] = "Nauru",
			["Emoji"] = "\240\159\135\179\240\159\135\183",
			["Decal"] = "rbxassetid://6883078712"
		},
		["NP"] = {
			["Name"] = "Nepal",
			["Emoji"] = "\240\159\135\179\240\159\135\181",
			["Decal"] = "rbxassetid://6883078671"
		},
		["NL"] = {
			["Name"] = "Netherlands",
			["Emoji"] = "\240\159\135\179\240\159\135\177",
			["Decal"] = "rbxassetid://6764332889"
		},
		["AN"] = {
			["Name"] = "Netherlands Antilles",
			["Emoji"] = "\240\159\135\167\240\159\135\182",
			["Decal"] = "rbxassetid://6882819964"
		},
		["NC"] = {
			["Name"] = "New Caledonia",
			["Emoji"] = "\240\159\135\179\240\159\135\168",
			["Decal"] = "rbxassetid://6883078669"
		},
		["NZ"] = {
			["Name"] = "New Zealand",
			["Emoji"] = "\240\159\135\179\240\159\135\191",
			["Decal"] = "rbxassetid://6764352076"
		},
		["NI"] = {
			["Name"] = "Nicaragua",
			["Emoji"] = "\240\159\135\179\240\159\135\174",
			["Decal"] = "rbxassetid://6883078681"
		},
		["NE"] = {
			["Name"] = "Niger",
			["Emoji"] = "\240\159\135\179\240\159\135\170",
			["Decal"] = "rbxassetid://6883078691"
		},
		["NG"] = {
			["Name"] = "Nigeria",
			["Emoji"] = "\240\159\135\179\240\159\135\172",
			["Decal"] = "rbxassetid://6883410343"
		},
		["NU"] = {
			["Name"] = "Niue",
			["Emoji"] = "\240\159\135\179\240\159\135\186",
			["Decal"] = "rbxassetid://6883287141"
		},
		["NF"] = {
			["Name"] = "Norfolk Island",
			["Emoji"] = "\240\159\135\179\240\159\135\171",
			["Decal"] = "rbxassetid://6883078877"
		},
		["MP"] = {
			["Name"] = "Northern Mariana Islands",
			["Emoji"] = "\240\159\135\178\240\159\135\181",
			["Decal"] = "rbxassetid://6882819966"
		},
		["NO"] = {
			["Name"] = "Norway",
			["Emoji"] = "\240\159\135\179\240\159\135\180",
			["Decal"] = "rbxassetid://6883078675"
		},
		["OM"] = {
			["Name"] = "Oman",
			["Emoji"] = "\240\159\135\180\240\159\135\178",
			["Decal"] = "rbxassetid://6763795413"
		},
		["PK"] = {
			["Name"] = "Pakistan",
			["Emoji"] = "\240\159\135\181\240\159\135\176",
			["Decal"] = "rbxassetid://6883078700"
		},
		["PW"] = {
			["Name"] = "Palau",
			["Emoji"] = "\240\159\135\181\240\159\135\188",
			["Decal"] = "rbxassetid://6883078829"
		},
		["PS"] = {
			["Name"] = "Palestine",
			["Emoji"] = "\240\159\135\181\240\159\135\184",
			["Decal"] = "rbxassetid://6883078670"
		},
		["PA"] = {
			["Name"] = "Panama",
			["Emoji"] = "\240\159\135\181\240\159\135\166",
			["Decal"] = "rbxassetid://6883078686"
		},
		["PG"] = {
			["Name"] = "Papua New Guinea",
			["Emoji"] = "\240\159\135\181\240\159\135\172",
			["Decal"] = "rbxassetid://6883078677"
		},
		["PY"] = {
			["Name"] = "Paraguay",
			["Emoji"] = "\240\159\135\181\240\159\135\190",
			["Decal"] = "rbxassetid://6883078748"
		},
		["PE"] = {
			["Name"] = "Peru",
			["Emoji"] = "\240\159\135\181\240\159\135\170",
			["Decal"] = "rbxassetid://6883078663"
		},
		["PH"] = {
			["Name"] = "Philippines",
			["Emoji"] = "\240\159\135\181\240\159\135\173",
			["Decal"] = "rbxassetid://6764353797"
		},
		["PN"] = {
			["Name"] = "Pitcairn Islands",
			["Emoji"] = "\240\159\135\181\240\159\135\179",
			["Decal"] = "rbxassetid://6883414508"
		},
		["PL"] = {
			["Name"] = "Poland",
			["Emoji"] = "\240\159\135\181\240\159\135\177",
			["Decal"] = "rbxassetid://6883078678"
		},
		["PT"] = {
			["Name"] = "Portugal",
			["Emoji"] = "\240\159\135\181\240\159\135\185",
			["Decal"] = "rbxassetid://6883078731"
		},
		["PR"] = {
			["Name"] = "Puerto Rico",
			["Emoji"] = "\240\159\135\181\240\159\135\183",
			["Decal"] = "rbxassetid://6883078689"
		},
		["QA"] = {
			["Name"] = "Qatar",
			["Emoji"] = "\240\159\135\182\240\159\135\166",
			["Decal"] = "rbxassetid://6763797775"
		},
		["RE"] = {
			["Name"] = "Reunion",
			["Emoji"] = "\240\159\135\183\240\159\135\170",
			["Decal"] = "rbxassetid://6883078746"
		},
		["RO"] = {
			["Name"] = "Romania",
			["Emoji"] = "\240\159\135\183\240\159\135\180",
			["Decal"] = "rbxassetid://6883287147"
		},
		["RU"] = {
			["Name"] = "Russia",
			["Emoji"] = "\240\159\135\183\240\159\135\186",
			["Decal"] = "rbxassetid://6883078685"
		},
		["RW"] = {
			["Name"] = "Rwanda",
			["Emoji"] = "\240\159\135\183\240\159\135\188",
			["Decal"] = "rbxassetid://6883078717"
		},
		["BL"] = {
			["Name"] = "Saint Barthelemy",
			["Emoji"] = "\240\159\135\167\240\159\135\177",
			["Decal"] = "rbxassetid://6882819914"
		},
		["SH"] = {
			["Name"] = "Saint Helena",
			["Emoji"] = "\240\159\135\184\240\159\135\173",
			["Decal"] = "rbxassetid://6883078697"
		},
		["KN"] = {
			["Name"] = "Saint Kitts and Nevis",
			["Emoji"] = "\240\159\135\176\240\159\135\179",
			["Decal"] = "rbxassetid://6882819934"
		},
		["LC"] = {
			["Name"] = "Saint Lucia",
			["Emoji"] = "\240\159\135\177\240\159\135\168",
			["Decal"] = "rbxassetid://6882819907"
		},
		["MF"] = {
			["Name"] = "Saint Martin",
			["Emoji"] = "\240\159\135\178\240\159\135\171",
			["Decal"] = "rbxassetid://6882819955"
		},
		["PM"] = {
			["Name"] = "Saint Pierre and Miquelon",
			["Emoji"] = "\240\159\135\181\240\159\135\178",
			["Decal"] = "rbxassetid://6883078833"
		},
		["VC"] = {
			["Name"] = "Saint Vincent and the Grenadines",
			["Emoji"] = "\240\159\135\187\240\159\135\168",
			["Decal"] = "rbxassetid://6883078699"
		},
		["WS"] = {
			["Name"] = "Samoa",
			["Emoji"] = "\240\159\135\188\240\159\135\184",
			["Decal"] = "rbxassetid://6883078729"
		},
		["SM"] = {
			["Name"] = "San Marino",
			["Emoji"] = "\240\159\135\184\240\159\135\178",
			["Decal"] = "rbxassetid://6883078727"
		},
		["ST"] = {
			["Name"] = "Sao Tome and Principe",
			["Emoji"] = "\240\159\135\184\240\159\135\185",
			["Decal"] = "rbxassetid://6883078730"
		},
		["SA"] = {
			["Name"] = "Saudi Arabia",
			["Emoji"] = "\240\159\135\184\240\159\135\166",
			["Decal"] = "rbxassetid://6763800080"
		},
		["SN"] = {
			["Name"] = "Senegal",
			["Emoji"] = "\240\159\135\184\240\159\135\179",
			["Decal"] = "rbxassetid://6883078684"
		},
		["RS"] = {
			["Name"] = "Serbia",
			["Emoji"] = "\240\159\135\183\240\159\135\184",
			["Decal"] = "rbxassetid://6883078793"
		},
		["SC"] = {
			["Name"] = "Seychelles",
			["Emoji"] = "\240\159\135\184\240\159\135\168",
			["Decal"] = "rbxassetid://6883078696"
		},
		["SL"] = {
			["Name"] = "Sierra Leone",
			["Emoji"] = "\240\159\135\184\240\159\135\177",
			["Decal"] = "rbxassetid://6883078695"
		},
		["SG"] = {
			["Name"] = "Singapore",
			["Emoji"] = "\240\159\135\184\240\159\135\172",
			["Decal"] = "rbxassetid://6763897444"
		},
		["SX"] = {
			["Name"] = "Sint Maarten",
			["Emoji"] = "\240\159\135\184\240\159\135\189",
			["Decal"] = "rbxassetid://6883427132"
		},
		["SK"] = {
			["Name"] = "Slovakia",
			["Emoji"] = "\240\159\135\184\240\159\135\176",
			["Decal"] = "rbxassetid://6883078693"
		},
		["SI"] = {
			["Name"] = "Slovenia",
			["Emoji"] = "\240\159\135\184\240\159\135\174",
			["Decal"] = "rbxassetid://6883078715"
		},
		["SB"] = {
			["Name"] = "Solomon Islands",
			["Emoji"] = "\240\159\135\184\240\159\135\167",
			["Decal"] = "rbxassetid://6883078710"
		},
		["SO"] = {
			["Name"] = "Somalia",
			["Emoji"] = "\240\159\135\184\240\159\135\180",
			["Decal"] = "rbxassetid://6883078711"
		},
		["ZA"] = {
			["Name"] = "South Africa",
			["Emoji"] = "\240\159\135\191\240\159\135\166",
			["Decal"] = "rbxassetid://6763719636"
		},
		["GS"] = {
			["Name"] = "South Georgia and the South Sandwich Islands",
			["Emoji"] = "\240\159\135\172\240\159\135\184",
			["Decal"] = "rbxassetid://6882819882"
		},
		["SS"] = {
			["Name"] = "South Sudan",
			["Emoji"] = "\240\159\135\184\240\159\135\184",
			["Decal"] = "rbxassetid://6883078688"
		},
		["ES"] = {
			["Name"] = "Spain",
			["Emoji"] = "\240\159\135\170\240\159\135\184",
			["Decal"] = "rbxassetid://6882819969"
		},
		["LK"] = {
			["Name"] = "Sri Lanka",
			["Emoji"] = "\240\159\135\177\240\159\135\176",
			["Decal"] = "rbxassetid://6882819906"
		},
		["SR"] = {
			["Name"] = "Suriname",
			["Emoji"] = "\240\159\135\184\240\159\135\183",
			["Decal"] = "rbxassetid://6883078741"
		},
		["SJ"] = {
			["Name"] = "Svalbard and Jan Mayen",
			["Emoji"] = "\240\159\135\184\240\159\135\175",
			["Decal"] = "rbxassetid://6883078698"
		},
		["SZ"] = {
			["Name"] = "Swaziland",
			["Emoji"] = "\240\159\135\184\240\159\135\191",
			["Decal"] = "rbxassetid://6883078743"
		},
		["SE"] = {
			["Name"] = "Sweden",
			["Emoji"] = "\240\159\135\184\240\159\135\170",
			["Decal"] = "rbxassetid://6883078722"
		},
		["CH"] = {
			["Name"] = "Switzerland",
			["Emoji"] = "\240\159\135\168\240\159\135\173",
			["Decal"] = "rbxassetid://6764382165"
		},
		["SY"] = {
			["Name"] = "Syria",
			["Emoji"] = "\240\159\135\184\240\159\135\190",
			["Decal"] = "rbxassetid://6763802796"
		},
		["TW"] = {
			["Name"] = "Taiwan",
			["Emoji"] = "\240\159\135\185\240\159\135\188",
			["Decal"] = "rbxassetid://6764317688"
		},
		["TJ"] = {
			["Name"] = "Tajikistan",
			["Emoji"] = "\240\159\135\185\240\159\135\175",
			["Decal"] = "rbxassetid://6883078680"
		},
		["TZ"] = {
			["Name"] = "Tanzania",
			["Emoji"] = "\240\159\135\185\240\159\135\191",
			["Decal"] = "rbxassetid://6883078724"
		},
		["TH"] = {
			["Name"] = "Thailand",
			["Emoji"] = "\240\159\135\185\240\159\135\173",
			["Decal"] = "rbxassetid://6883078687"
		},
		["TL"] = {
			["Name"] = "Timor-Leste",
			["Emoji"] = "\240\159\135\185\240\159\135\177",
			["Decal"] = "rbxassetid://6883078683"
		},
		["TG"] = {
			["Name"] = "Togo",
			["Emoji"] = "\240\159\135\185\240\159\135\172",
			["Decal"] = "rbxassetid://6883287150"
		},
		["TK"] = {
			["Name"] = "Tokelau",
			["Emoji"] = "\240\159\135\185\240\159\135\176",
			["Decal"] = "rbxassetid://6883078706"
		},
		["TO"] = {
			["Name"] = "Tonga",
			["Emoji"] = "\240\159\135\185\240\159\135\180",
			["Decal"] = "rbxassetid://6883078735"
		},
		["TT"] = {
			["Name"] = "Trinidad and Tobago",
			["Emoji"] = "\240\159\135\185\240\159\135\185",
			["Decal"] = "rbxassetid://6764357869"
		},
		["TN"] = {
			["Name"] = "Tunisia",
			["Emoji"] = "\240\159\135\185\240\159\135\179",
			["Decal"] = "rbxassetid://6763805123"
		},
		["TR"] = {
			["Name"] = "Turkey",
			["Emoji"] = "\240\159\135\185\240\159\135\183",
			["Decal"] = "rbxassetid://6883078716"
		},
		["TM"] = {
			["Name"] = "Turkmenistan",
			["Emoji"] = "\240\159\135\185\240\159\135\178",
			["Decal"] = "rbxassetid://6883078839"
		},
		["TC"] = {
			["Name"] = "Turks and Caicos Islands",
			["Emoji"] = "\240\159\135\185\240\159\135\168",
			["Decal"] = "rbxassetid://6883078725"
		},
		["TV"] = {
			["Name"] = "Tuvalu",
			["Emoji"] = "\240\159\135\185\240\159\135\187",
			["Decal"] = "rbxassetid://6883287169"
		},
		["UG"] = {
			["Name"] = "Uganda",
			["Emoji"] = "\240\159\135\186\240\159\135\172",
			["Decal"] = "rbxassetid://6883078742"
		},
		["UA"] = {
			["Name"] = "Ukraine",
			["Emoji"] = "\240\159\135\186\240\159\135\166",
			["Decal"] = "rbxassetid://6883078709"
		},
		["AE"] = {
			["Name"] = "United Arab Emirates",
			["Emoji"] = "\240\159\135\166\240\159\135\170",
			["Decal"] = "rbxassetid://6763807529"
		},
		["UM"] = {
			["Name"] = "United States Minor Outlying Islands",
			["Emoji"] = "\240\159\135\186\240\159\135\178",
			["Decal"] = "rbxassetid://6764359716"
		},
		["UY"] = {
			["Name"] = "Uruguay",
			["Emoji"] = "\240\159\135\186\240\159\135\190",
			["Decal"] = "rbxassetid://6883078736"
		},
		["UZ"] = {
			["Name"] = "Uzbekistan",
			["Emoji"] = "\240\159\135\186\240\159\135\191",
			["Decal"] = "rbxassetid://6763818309"
		},
		["VU"] = {
			["Name"] = "Vanuatu",
			["Emoji"] = "\240\159\135\187\240\159\135\186",
			["Decal"] = "rbxassetid://6883078745"
		},
		["VE"] = {
			["Name"] = "Venezuela",
			["Emoji"] = "\240\159\135\187\240\159\135\170",
			["Decal"] = "rbxassetid://6883078740"
		},
		["VN"] = {
			["Name"] = "Vietnam",
			["Emoji"] = "\240\159\135\187\240\159\135\179",
			["Decal"] = "rbxassetid://75973907"
		},
		["VG"] = {
			["Name"] = "British Virgin Islands",
			["Emoji"] = "\240\159\135\187\240\159\135\172",
			["Decal"] = "rbxassetid://6883078737"
		},
		["VI"] = {
			["Name"] = "US Virgin Islands",
			["Emoji"] = "\240\159\135\187\240\159\135\174",
			["Decal"] = "rbxassetid://6883078718"
		},
		["WF"] = {
			["Name"] = "Wallis and Futuna",
			["Emoji"] = "\240\159\135\188\240\159\135\171",
			["Decal"] = "rbxassetid://6883078702"
		},
		["EH"] = {
			["Name"] = "Western Sahara",
			["Emoji"] = "\240\159\135\170\240\159\135\173",
			["Decal"] = "rbxassetid://6882819921"
		},
		["YE"] = {
			["Name"] = "Yemen",
			["Emoji"] = "\240\159\135\190\240\159\135\170",
			["Decal"] = "rbxassetid://6763809612"
		},
		["ZM"] = {
			["Name"] = "Zambia",
			["Emoji"] = "\240\159\135\191\240\159\135\178",
			["Decal"] = "rbxassetid://6883078721"
		},
		["ZW"] = {
			["Name"] = "Zimbabwe",
			["Emoji"] = "\240\159\135\191\240\159\135\188",
			["Decal"] = "rbxassetid://6883078720"
		},
		["UK"] = {
			["Name"] = "Unknown",
			["Emoji"] = "\240\159\143\179\239\184\143",
			["Decal"] = "rbxassetid://85340786904824"
		}
	},
	["Get"] = function(p1)
		if typeof(p1) == "string" then
			return v_u_7.Countries[p1:upper()] or v_u_7.Countries[v_u_7.UNKNOWN_CODE]
		else
			return v_u_7.Countries[v_u_7.UNKNOWN_CODE]
		end
	end,
	["GetName"] = function(p2)
		return v_u_7.Get(p2).Name
	end,
	["GetEmoji"] = function(p3)
		return v_u_7.Get(p3).Emoji
	end,
	["GetDecal"] = function(p4)
		return v_u_7.Get(p4).Decal
	end,
	["IsKnown"] = function(p5)
		local v6
		if typeof(p5) == "string" and p5:upper() ~= v_u_7.UNKNOWN_CODE then
			v6 = v_u_7.Countries[p5:upper()] ~= nil
		else
			v6 = false
		end
		return v6
	end
}
return v_u_7
	end
	Factories["FieldConfig"] = function(script, require)
local v_u_1 = {
	["UNIT"] = "YARDS",
	["UNIT_SHORT"] = "YD",
	["CENTER_X"] = -14,
	["START_Z"] = -64,
	["TURF_TOP_Y"] = 1.2,
	["TURF_WIDTH"] = 200,
	["STRIPE_DEPTH"] = 50,
	["BIOME_LENGTH"] = 2500,
	["BIOMES"] = {
		{
			["Name"] = "Stadium",
			["Icon"] = "\240\159\143\159\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(96, 186, 70),
			["TurfB"] = Color3.fromRGB(78, 164, 58),
			["TurfMaterial"] = Enum.Material.Grass,
			["Accent"] = Color3.fromRGB(255, 196, 64),
			["TopA"] = Color3.fromRGB(48, 66, 126),
			["FaceA"] = Color3.fromRGB(214, 168, 58),
			["TopB"] = Color3.fromRGB(36, 52, 106),
			["FaceB"] = Color3.fromRGB(184, 140, 44),
			["Tint"] = Color3.fromRGB(255, 255, 255)
		},
		{
			["Name"] = "Coastal Beach",
			["Icon"] = "\240\159\143\150\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(240, 218, 160),
			["TurfB"] = Color3.fromRGB(228, 202, 140),
			["TurfMaterial"] = Enum.Material.Sand,
			["Accent"] = Color3.fromRGB(40, 170, 230),
			["TopA"] = Color3.fromRGB(246, 226, 176),
			["FaceA"] = Color3.fromRGB(64, 190, 220),
			["TopB"] = Color3.fromRGB(236, 212, 156),
			["FaceB"] = Color3.fromRGB(36, 150, 200),
			["Tint"] = Color3.fromRGB(240, 250, 255)
		},
		{
			["Name"] = "Frozen",
			["Icon"] = "\226\157\132\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(196, 232, 248),
			["TurfB"] = Color3.fromRGB(172, 216, 240),
			["TurfMaterial"] = Enum.Material.Snow,
			["Accent"] = Color3.fromRGB(58, 142, 232),
			["TopA"] = Color3.fromRGB(240, 250, 255),
			["FaceA"] = Color3.fromRGB(118, 176, 226),
			["TopB"] = Color3.fromRGB(214, 238, 252),
			["FaceB"] = Color3.fromRGB(92, 150, 208),
			["Tint"] = Color3.fromRGB(226, 240, 255)
		},
		{
			["Name"] = "City",
			["Icon"] = "\240\159\143\153\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(92, 110, 118),
			["TurfB"] = Color3.fromRGB(78, 94, 102),
			["TurfMaterial"] = Enum.Material.Asphalt,
			["Accent"] = Color3.fromRGB(255, 208, 44),
			["TopA"] = Color3.fromRGB(150, 156, 164),
			["FaceA"] = Color3.fromRGB(84, 90, 104),
			["TopB"] = Color3.fromRGB(128, 134, 144),
			["FaceB"] = Color3.fromRGB(66, 72, 86),
			["Tint"] = Color3.fromRGB(235, 238, 255)
		},
		{
			["Name"] = "Volcano",
			["Icon"] = "\240\159\140\139",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(92, 56, 52),
			["TurfB"] = Color3.fromRGB(74, 44, 42),
			["TurfMaterial"] = Enum.Material.Basalt,
			["Accent"] = Color3.fromRGB(255, 110, 28),
			["TopA"] = Color3.fromRGB(70, 56, 56),
			["FaceA"] = Color3.fromRGB(150, 54, 34),
			["TopB"] = Color3.fromRGB(54, 44, 46),
			["FaceB"] = Color3.fromRGB(122, 42, 30),
			["Tint"] = Color3.fromRGB(255, 214, 190)
		},
		{
			["Name"] = "Sky Clouds",
			["Icon"] = "\226\152\129\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(134, 214, 255),
			["TurfB"] = Color3.fromRGB(110, 196, 250),
			["TurfMaterial"] = Enum.Material.SmoothPlastic,
			["Accent"] = Color3.fromRGB(255, 206, 84),
			["TopA"] = Color3.fromRGB(255, 255, 255),
			["FaceA"] = Color3.fromRGB(202, 228, 250),
			["TopB"] = Color3.fromRGB(238, 248, 255),
			["FaceB"] = Color3.fromRGB(176, 214, 244),
			["Tint"] = Color3.fromRGB(230, 246, 255)
		},
		{
			["Name"] = "Cyberpunk",
			["Icon"] = "\226\154\161",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = Color3.fromRGB(44, 30, 92),
			["TurfB"] = Color3.fromRGB(32, 22, 72),
			["TurfMaterial"] = Enum.Material.SmoothPlastic,
			["Accent"] = Color3.fromRGB(0, 240, 255),
			["TopA"] = Color3.fromRGB(52, 34, 110),
			["FaceA"] = Color3.fromRGB(190, 40, 210),
			["TopB"] = Color3.fromRGB(38, 26, 88),
			["FaceB"] = Color3.fromRGB(140, 28, 170),
			["Tint"] = Color3.fromRGB(226, 214, 255)
		}
	}
}
v_u_1.FIELD_YARDS = #v_u_1.BIOMES * v_u_1.BIOME_LENGTH
v_u_1.LAP_YARDS = v_u_1.FIELD_YARDS
local v2 = Color3.fromRGB
local v3 = Enum.Material
local v4 = {
	["MainZone"] = v_u_1.BIOMES,
	["Space"] = {
		{
			["Name"] = "Launch Pad",
			["Icon"] = "\240\159\154\128",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(120, 124, 132),
			["TurfB"] = v2(104, 108, 118),
			["TurfMaterial"] = v3.Concrete,
			["Accent"] = v2(255, 140, 40),
			["TopA"] = v2(70, 80, 96),
			["FaceA"] = v2(220, 226, 232),
			["TopB"] = v2(58, 66, 80),
			["FaceB"] = v2(190, 196, 204),
			["Tint"] = v2(235, 240, 255)
		},
		{
			["Name"] = "Moon Surface",
			["Icon"] = "\240\159\140\145",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(176, 176, 184),
			["TurfB"] = v2(156, 156, 166),
			["TurfMaterial"] = v3.Slate,
			["Accent"] = v2(120, 200, 255),
			["TopA"] = v2(90, 92, 104),
			["FaceA"] = v2(140, 142, 154),
			["TopB"] = v2(76, 78, 90),
			["FaceB"] = v2(120, 122, 134),
			["Tint"] = v2(225, 230, 245)
		},
		{
			["Name"] = "Mars Dunes",
			["Icon"] = "\240\159\170\144",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(196, 98, 60),
			["TurfB"] = v2(176, 82, 48),
			["TurfMaterial"] = v3.Sand,
			["Accent"] = v2(255, 200, 120),
			["TopA"] = v2(120, 56, 36),
			["FaceA"] = v2(160, 74, 44),
			["TopB"] = v2(100, 46, 30),
			["FaceB"] = v2(136, 62, 38),
			["Tint"] = v2(255, 225, 205)
		},
		{
			["Name"] = "Asteroid Belt",
			["Icon"] = "\226\152\132\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(88, 80, 76),
			["TurfB"] = v2(72, 66, 62),
			["TurfMaterial"] = v3.Basalt,
			["Accent"] = v2(255, 170, 60),
			["TopA"] = v2(60, 56, 58),
			["FaceA"] = v2(110, 98, 90),
			["TopB"] = v2(48, 44, 46),
			["FaceB"] = v2(92, 82, 76),
			["Tint"] = v2(240, 230, 220)
		},
		{
			["Name"] = "Nebula",
			["Icon"] = "\240\159\140\140",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(110, 60, 150),
			["TurfB"] = v2(92, 48, 130),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(255, 120, 220),
			["TopA"] = v2(60, 30, 100),
			["FaceA"] = v2(170, 80, 200),
			["TopB"] = v2(48, 24, 84),
			["FaceB"] = v2(140, 64, 172),
			["Tint"] = v2(235, 215, 255)
		},
		{
			["Name"] = "Ring Station",
			["Icon"] = "\240\159\155\176\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(210, 214, 224),
			["TurfB"] = v2(190, 196, 208),
			["TurfMaterial"] = v3.Metal,
			["Accent"] = v2(60, 200, 255),
			["TopA"] = v2(150, 160, 176),
			["FaceA"] = v2(80, 96, 120),
			["TopB"] = v2(130, 140, 156),
			["FaceB"] = v2(64, 78, 100),
			["Tint"] = v2(230, 240, 255)
		},
		{
			["Name"] = "Deep Space",
			["Icon"] = "\226\156\168",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(24, 26, 52),
			["TurfB"] = v2(16, 18, 40),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(140, 120, 255),
			["TopA"] = v2(30, 32, 70),
			["FaceA"] = v2(90, 80, 200),
			["TopB"] = v2(22, 24, 56),
			["FaceB"] = v2(70, 62, 170),
			["Tint"] = v2(210, 210, 255)
		}
	},
	["Cyber"] = {
		{
			["Name"] = "Neon Grid",
			["Icon"] = "\240\159\146\160",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(24, 30, 48),
			["TurfB"] = v2(18, 22, 38),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(0, 240, 255),
			["TopA"] = v2(30, 40, 70),
			["FaceA"] = v2(0, 180, 220),
			["TopB"] = v2(22, 30, 56),
			["FaceB"] = v2(0, 140, 180),
			["Tint"] = v2(220, 240, 255)
		},
		{
			["Name"] = "Synthwave",
			["Icon"] = "\240\159\140\134",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(70, 24, 90),
			["TurfB"] = v2(56, 18, 74),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(255, 90, 200),
			["TopA"] = v2(40, 16, 60),
			["FaceA"] = v2(255, 110, 60),
			["TopB"] = v2(30, 12, 48),
			["FaceB"] = v2(220, 80, 50),
			["Tint"] = v2(255, 220, 240)
		},
		{
			["Name"] = "Circuit Board",
			["Icon"] = "\240\159\148\140",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(24, 80, 48),
			["TurfB"] = v2(18, 64, 38),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(120, 255, 140),
			["TopA"] = v2(20, 50, 32),
			["FaceA"] = v2(200, 170, 60),
			["TopB"] = v2(14, 40, 24),
			["FaceB"] = v2(170, 140, 40),
			["Tint"] = v2(225, 255, 230)
		},
		{
			["Name"] = "Data Stream",
			["Icon"] = "\240\159\146\190",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(16, 40, 72),
			["TurfB"] = v2(12, 30, 58),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(60, 160, 255),
			["TopA"] = v2(14, 30, 56),
			["FaceA"] = v2(40, 120, 220),
			["TopB"] = v2(10, 22, 44),
			["FaceB"] = v2(30, 96, 186),
			["Tint"] = v2(215, 230, 255)
		},
		{
			["Name"] = "Glitch",
			["Icon"] = "\240\159\145\190",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(60, 60, 66),
			["TurfB"] = v2(46, 46, 52),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(255, 40, 80),
			["TopA"] = v2(36, 36, 42),
			["FaceA"] = v2(255, 60, 100),
			["TopB"] = v2(28, 28, 34),
			["FaceB"] = v2(210, 40, 80),
			["Tint"] = v2(255, 225, 230)
		},
		{
			["Name"] = "Hologram",
			["Icon"] = "\240\159\148\183",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(130, 220, 230),
			["TurfB"] = v2(110, 200, 214),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(255, 255, 255),
			["TopA"] = v2(180, 240, 250),
			["FaceA"] = v2(60, 180, 200),
			["TopB"] = v2(160, 226, 240),
			["FaceB"] = v2(44, 156, 178),
			["Tint"] = v2(225, 250, 255)
		},
		{
			["Name"] = "Mainframe",
			["Icon"] = "\240\159\150\165\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(36, 20, 60),
			["TurfB"] = v2(26, 14, 46),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(255, 220, 0),
			["TopA"] = v2(50, 30, 80),
			["FaceA"] = v2(140, 60, 220),
			["TopB"] = v2(38, 22, 64),
			["FaceB"] = v2(110, 44, 186),
			["Tint"] = v2(235, 220, 255)
		}
	},
	["Frozen"] = {
		{
			["Name"] = "Tundra",
			["Icon"] = "\240\159\140\178",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(214, 226, 232),
			["TurfB"] = v2(196, 210, 218),
			["TurfMaterial"] = v3.Snow,
			["Accent"] = v2(90, 160, 230),
			["TopA"] = v2(170, 186, 196),
			["FaceA"] = v2(120, 140, 156),
			["TopB"] = v2(150, 168, 180),
			["FaceB"] = v2(100, 120, 138),
			["Tint"] = v2(235, 245, 255)
		},
		{
			["Name"] = "Glacier",
			["Icon"] = "\240\159\167\138",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(170, 220, 245),
			["TurfB"] = v2(150, 206, 238),
			["TurfMaterial"] = v3.Ice,
			["Accent"] = v2(40, 120, 220),
			["TopA"] = v2(220, 240, 252),
			["FaceA"] = v2(90, 160, 220),
			["TopB"] = v2(198, 226, 246),
			["FaceB"] = v2(70, 138, 200),
			["Tint"] = v2(225, 240, 255)
		},
		{
			["Name"] = "Snowfield",
			["Icon"] = "\226\152\131\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(245, 248, 252),
			["TurfB"] = v2(228, 236, 244),
			["TurfMaterial"] = v3.Snow,
			["Accent"] = v2(255, 90, 90),
			["TopA"] = v2(255, 255, 255),
			["FaceA"] = v2(170, 200, 230),
			["TopB"] = v2(236, 242, 250),
			["FaceB"] = v2(146, 178, 212),
			["Tint"] = v2(240, 248, 255)
		},
		{
			["Name"] = "Ice Cave",
			["Icon"] = "\240\159\146\142",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(90, 150, 200),
			["TurfB"] = v2(74, 132, 184),
			["TurfMaterial"] = v3.Ice,
			["Accent"] = v2(180, 240, 255),
			["TopA"] = v2(60, 100, 150),
			["FaceA"] = v2(120, 180, 230),
			["TopB"] = v2(48, 84, 130),
			["FaceB"] = v2(100, 160, 212),
			["Tint"] = v2(210, 230, 255)
		},
		{
			["Name"] = "Frost Peak",
			["Icon"] = "\240\159\143\148\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(200, 210, 224),
			["TurfB"] = v2(184, 196, 212),
			["TurfMaterial"] = v3.Slate,
			["Accent"] = v2(255, 255, 255),
			["TopA"] = v2(140, 150, 170),
			["FaceA"] = v2(100, 112, 136),
			["TopB"] = v2(122, 132, 152),
			["FaceB"] = v2(84, 96, 120),
			["Tint"] = v2(230, 236, 250)
		},
		{
			["Name"] = "Aurora",
			["Icon"] = "\240\159\140\140",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(40, 60, 90),
			["TurfB"] = v2(30, 48, 76),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(90, 255, 170),
			["TopA"] = v2(30, 50, 80),
			["FaceA"] = v2(120, 90, 220),
			["TopB"] = v2(22, 40, 66),
			["FaceB"] = v2(96, 70, 190),
			["Tint"] = v2(215, 255, 240)
		},
		{
			["Name"] = "Blizzard",
			["Icon"] = "\240\159\140\168\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(232, 238, 246),
			["TurfB"] = v2(214, 224, 236),
			["TurfMaterial"] = v3.Snow,
			["Accent"] = v2(120, 200, 255),
			["TopA"] = v2(240, 246, 252),
			["FaceA"] = v2(196, 212, 230),
			["TopB"] = v2(224, 232, 244),
			["FaceB"] = v2(176, 194, 216),
			["Tint"] = v2(235, 242, 255)
		}
	},
	["Winter"] = {
		{
			["Name"] = "Pine Village",
			["Icon"] = "\240\159\140\178",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(236, 240, 244),
			["TurfB"] = v2(220, 228, 236),
			["TurfMaterial"] = v3.Snow,
			["Accent"] = v2(214, 60, 60),
			["TopA"] = v2(244, 236, 220),
			["FaceA"] = v2(150, 96, 64),
			["TopB"] = v2(228, 220, 204),
			["FaceB"] = v2(126, 80, 52),
			["Tint"] = v2(255, 246, 236)
		},
		{
			["Name"] = "Cocoa Market",
			["Icon"] = "\226\152\149",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(150, 104, 78),
			["TurfB"] = v2(132, 90, 66),
			["TurfMaterial"] = v3.Cobblestone,
			["Accent"] = v2(255, 200, 120),
			["TopA"] = v2(110, 72, 52),
			["FaceA"] = v2(220, 160, 110),
			["TopB"] = v2(92, 60, 44),
			["FaceB"] = v2(196, 138, 92),
			["Tint"] = v2(255, 236, 220)
		},
		{
			["Name"] = "Knit Meadow",
			["Icon"] = "\240\159\167\182",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(196, 72, 72),
			["TurfB"] = v2(176, 58, 58),
			["TurfMaterial"] = v3.Fabric,
			["Accent"] = v2(255, 240, 220),
			["TopA"] = v2(236, 226, 210),
			["FaceA"] = v2(60, 110, 90),
			["TopB"] = v2(216, 206, 190),
			["FaceB"] = v2(46, 92, 74),
			["Tint"] = v2(255, 238, 232)
		},
		{
			["Name"] = "Frozen Pond",
			["Icon"] = "\226\155\184\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(176, 220, 240),
			["TurfB"] = v2(156, 206, 232),
			["TurfMaterial"] = v3.Ice,
			["Accent"] = v2(255, 255, 255),
			["TopA"] = v2(226, 242, 252),
			["FaceA"] = v2(110, 170, 220),
			["TopB"] = v2(206, 230, 246),
			["FaceB"] = v2(86, 146, 200),
			["Tint"] = v2(232, 246, 255)
		},
		{
			["Name"] = "Hearth Lodge",
			["Icon"] = "\240\159\148\165",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(120, 78, 52),
			["TurfB"] = v2(104, 66, 44),
			["TurfMaterial"] = v3.WoodPlanks,
			["Accent"] = v2(255, 150, 60),
			["TopA"] = v2(150, 100, 66),
			["FaceA"] = v2(200, 70, 50),
			["TopB"] = v2(128, 84, 56),
			["FaceB"] = v2(170, 56, 40),
			["Tint"] = v2(255, 228, 200)
		},
		{
			["Name"] = "Candlelit Grove",
			["Icon"] = "\240\159\149\175\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(54, 74, 70),
			["TurfB"] = v2(44, 62, 58),
			["TurfMaterial"] = v3.Snow,
			["Accent"] = v2(255, 214, 120),
			["TopA"] = v2(70, 92, 84),
			["FaceA"] = v2(230, 220, 200),
			["TopB"] = v2(56, 76, 70),
			["FaceB"] = v2(200, 190, 170),
			["Tint"] = v2(255, 236, 210)
		},
		{
			["Name"] = "Starlit Chalet",
			["Icon"] = "\226\173\144",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(36, 44, 84),
			["TurfB"] = v2(28, 36, 70),
			["TurfMaterial"] = v3.Snow,
			["Accent"] = v2(255, 220, 110),
			["TopA"] = v2(48, 58, 104),
			["FaceA"] = v2(255, 200, 90),
			["TopB"] = v2(38, 46, 88),
			["FaceB"] = v2(220, 170, 70),
			["Tint"] = v2(225, 230, 255)
		}
	},
	["Gemstone"] = {
		{
			["Name"] = "Quartz Garden",
			["Icon"] = "\240\159\140\184",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(170, 222, 180),
			["TurfB"] = v2(150, 206, 162),
			["TurfMaterial"] = v3.Grass,
			["Accent"] = v2(255, 150, 200),
			["TopA"] = v2(250, 230, 236),
			["FaceA"] = v2(236, 170, 196),
			["TopB"] = v2(236, 214, 222),
			["FaceB"] = v2(214, 146, 176),
			["Tint"] = v2(255, 240, 246)
		},
		{
			["Name"] = "Emerald Falls",
			["Icon"] = "\240\159\140\191",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(40, 160, 100),
			["TurfB"] = v2(30, 140, 86),
			["TurfMaterial"] = v3.Grass,
			["Accent"] = v2(180, 255, 220),
			["TopA"] = v2(30, 110, 70),
			["FaceA"] = v2(60, 200, 130),
			["TopB"] = v2(24, 92, 58),
			["FaceB"] = v2(46, 170, 108),
			["Tint"] = v2(225, 255, 238)
		},
		{
			["Name"] = "Amethyst Grotto",
			["Icon"] = "\240\159\148\174",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(120, 72, 170),
			["TurfB"] = v2(102, 58, 150),
			["TurfMaterial"] = v3.Slate,
			["Accent"] = v2(230, 180, 255),
			["TopA"] = v2(80, 46, 120),
			["FaceA"] = v2(170, 110, 230),
			["TopB"] = v2(66, 36, 100),
			["FaceB"] = v2(146, 90, 206),
			["Tint"] = v2(240, 225, 255)
		},
		{
			["Name"] = "Crystal Cavern",
			["Icon"] = "\240\159\146\142",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(40, 48, 96),
			["TurfB"] = v2(30, 38, 80),
			["TurfMaterial"] = v3.Slate,
			["Accent"] = v2(120, 240, 255),
			["TopA"] = v2(52, 62, 120),
			["FaceA"] = v2(110, 200, 240),
			["TopB"] = v2(40, 50, 100),
			["FaceB"] = v2(86, 170, 214),
			["Tint"] = v2(220, 235, 255)
		},
		{
			["Name"] = "Sapphire Lagoon",
			["Icon"] = "\240\159\140\138",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(40, 90, 190),
			["TurfB"] = v2(30, 74, 168),
			["TurfMaterial"] = v3.SmoothPlastic,
			["Accent"] = v2(160, 220, 255),
			["TopA"] = v2(30, 60, 140),
			["FaceA"] = v2(80, 150, 240),
			["TopB"] = v2(24, 50, 120),
			["FaceB"] = v2(60, 126, 214),
			["Tint"] = v2(220, 232, 255)
		},
		{
			["Name"] = "Ruby Vault",
			["Icon"] = "\226\157\164\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(150, 26, 48),
			["TurfB"] = v2(128, 20, 40),
			["TurfMaterial"] = v3.Marble,
			["Accent"] = v2(255, 200, 90),
			["TopA"] = v2(110, 20, 36),
			["FaceA"] = v2(220, 60, 80),
			["TopB"] = v2(92, 16, 30),
			["FaceB"] = v2(190, 46, 66),
			["Tint"] = v2(255, 225, 228)
		},
		{
			["Name"] = "Crown Jewel",
			["Icon"] = "\240\159\145\145",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(240, 236, 246),
			["TurfB"] = v2(224, 218, 236),
			["TurfMaterial"] = v3.Marble,
			["Accent"] = v2(255, 210, 80),
			["TopA"] = v2(40, 48, 96),
			["FaceA"] = v2(230, 190, 70),
			["TopB"] = v2(32, 40, 82),
			["FaceB"] = v2(200, 160, 56),
			["Tint"] = v2(255, 248, 230)
		}
	},
	["Volcano"] = {
		{
			["Name"] = "Cinder Trail",
			["Icon"] = "\240\159\148\165",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(96, 70, 62),
			["TurfB"] = v2(80, 58, 52),
			["TurfMaterial"] = v3.Ground,
			["Accent"] = v2(255, 140, 40),
			["TopA"] = v2(70, 56, 52),
			["FaceA"] = v2(200, 90, 40),
			["TopB"] = v2(58, 46, 44),
			["FaceB"] = v2(170, 72, 32),
			["Tint"] = v2(255, 222, 200)
		},
		{
			["Name"] = "Ash Fields",
			["Icon"] = "\240\159\140\171\239\184\143",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(120, 116, 116),
			["TurfB"] = v2(104, 100, 102),
			["TurfMaterial"] = v3.Slate,
			["Accent"] = v2(255, 120, 60),
			["TopA"] = v2(84, 80, 82),
			["FaceA"] = v2(150, 146, 148),
			["TopB"] = v2(70, 66, 68),
			["FaceB"] = v2(126, 122, 124),
			["Tint"] = v2(236, 228, 224)
		},
		{
			["Name"] = "Lava Tubes",
			["Icon"] = "\240\159\140\139",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(80, 34, 30),
			["TurfB"] = v2(66, 26, 24),
			["TurfMaterial"] = v3.Basalt,
			["Accent"] = v2(255, 170, 40),
			["TopA"] = v2(60, 30, 30),
			["FaceA"] = v2(230, 90, 30),
			["TopB"] = v2(48, 24, 24),
			["FaceB"] = v2(200, 70, 24),
			["Tint"] = v2(255, 214, 180)
		},
		{
			["Name"] = "Magma River",
			["Icon"] = "\240\159\148\165",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(200, 70, 24),
			["TurfB"] = v2(176, 56, 18),
			["TurfMaterial"] = v3.CrackedLava,
			["Accent"] = v2(255, 220, 80),
			["TopA"] = v2(72, 30, 26),
			["FaceA"] = v2(255, 120, 30),
			["TopB"] = v2(58, 24, 22),
			["FaceB"] = v2(230, 96, 24),
			["Tint"] = v2(255, 206, 160)
		},
		{
			["Name"] = "Obsidian Caldera",
			["Icon"] = "\240\159\170\168",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(36, 28, 40),
			["TurfB"] = v2(28, 22, 32),
			["TurfMaterial"] = v3.Basalt,
			["Accent"] = v2(255, 100, 40),
			["TopA"] = v2(48, 38, 54),
			["FaceA"] = v2(150, 50, 40),
			["TopB"] = v2(38, 30, 44),
			["FaceB"] = v2(120, 40, 34),
			["Tint"] = v2(240, 214, 210)
		},
		{
			["Name"] = "Blueflame Forge",
			["Icon"] = "\240\159\148\165",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(40, 52, 80),
			["TurfB"] = v2(32, 42, 68),
			["TurfMaterial"] = v3.DiamondPlate,
			["Accent"] = v2(80, 220, 255),
			["TopA"] = v2(54, 62, 88),
			["FaceA"] = v2(70, 160, 230),
			["TopB"] = v2(42, 50, 74),
			["FaceB"] = v2(50, 130, 200),
			["Tint"] = v2(210, 236, 255)
		},
		{
			["Name"] = "Eruption Peak",
			["Icon"] = "\240\159\140\139",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(60, 36, 34),
			["TurfB"] = v2(48, 28, 28),
			["TurfMaterial"] = v3.CrackedLava,
			["Accent"] = v2(255, 190, 60),
			["TopA"] = v2(44, 30, 30),
			["FaceA"] = v2(255, 90, 30),
			["TopB"] = v2(34, 24, 24),
			["FaceB"] = v2(220, 70, 24),
			["Tint"] = v2(255, 220, 190)
		}
	},
	["Fruit"] = {
		{
			["Name"] = "Mango Grove",
			["Icon"] = "\240\159\165\173",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(120, 196, 72),
			["TurfB"] = v2(102, 178, 58),
			["TurfMaterial"] = v3.Grass,
			["Accent"] = v2(255, 170, 40),
			["TopA"] = v2(96, 150, 60),
			["FaceA"] = v2(255, 176, 64),
			["TopB"] = v2(80, 130, 48),
			["FaceB"] = v2(236, 150, 44),
			["Tint"] = v2(255, 246, 224)
		},
		{
			["Name"] = "Banana Beach",
			["Icon"] = "\240\159\141\140",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(246, 222, 150),
			["TurfB"] = v2(234, 206, 128),
			["TurfMaterial"] = v3.Sand,
			["Accent"] = v2(60, 190, 230),
			["TopA"] = v2(255, 236, 150),
			["FaceA"] = v2(250, 204, 60),
			["TopB"] = v2(240, 218, 130),
			["FaceB"] = v2(226, 180, 44),
			["Tint"] = v2(255, 250, 226)
		},
		{
			["Name"] = "Coconut Cabana",
			["Icon"] = "\240\159\165\165",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(150, 104, 70),
			["TurfB"] = v2(132, 90, 60),
			["TurfMaterial"] = v3.WoodPlanks,
			["Accent"] = v2(120, 220, 120),
			["TopA"] = v2(244, 236, 220),
			["FaceA"] = v2(128, 84, 56),
			["TopB"] = v2(228, 218, 200),
			["FaceB"] = v2(108, 70, 46),
			["Tint"] = v2(255, 242, 228)
		},
		{
			["Name"] = "Kiwi Meadow",
			["Icon"] = "\240\159\165\157",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(164, 206, 64),
			["TurfB"] = v2(144, 188, 50),
			["TurfMaterial"] = v3.Grass,
			["Accent"] = v2(90, 60, 40),
			["TopA"] = v2(130, 96, 62),
			["FaceA"] = v2(176, 216, 80),
			["TopB"] = v2(112, 82, 52),
			["FaceB"] = v2(152, 194, 62),
			["Tint"] = v2(246, 255, 224)
		},
		{
			["Name"] = "Berry Patch",
			["Icon"] = "\240\159\141\147",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(214, 64, 84),
			["TurfB"] = v2(192, 50, 70),
			["TurfMaterial"] = v3.Fabric,
			["Accent"] = v2(255, 236, 150),
			["TopA"] = v2(70, 150, 70),
			["FaceA"] = v2(236, 84, 104),
			["TopB"] = v2(56, 130, 58),
			["FaceB"] = v2(208, 66, 86),
			["Tint"] = v2(255, 232, 236)
		},
		{
			["Name"] = "Thornburst Jungle",
			["Icon"] = "\240\159\140\180",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(44, 110, 60),
			["TurfB"] = v2(34, 94, 50),
			["TurfMaterial"] = v3.Grass,
			["Accent"] = v2(220, 230, 90),
			["TopA"] = v2(36, 80, 48),
			["FaceA"] = v2(150, 170, 60),
			["TopB"] = v2(28, 66, 38),
			["FaceB"] = v2(128, 146, 48),
			["Tint"] = v2(232, 250, 226)
		},
		{
			["Name"] = "Pitaya Palace",
			["Icon"] = "\240\159\144\137",
			["TurfA"] = nil,
			["TurfB"] = nil,
			["TurfMaterial"] = nil,
			["Accent"] = nil,
			["TopA"] = nil,
			["FaceA"] = nil,
			["TopB"] = nil,
			["FaceB"] = nil,
			["Tint"] = nil,
			["TurfA"] = v2(226, 60, 140),
			["TurfB"] = v2(204, 46, 122),
			["TurfMaterial"] = v3.Marble,
			["Accent"] = v2(255, 214, 90),
			["TopA"] = v2(250, 240, 246),
			["FaceA"] = v2(110, 200, 90),
			["TopB"] = v2(234, 222, 232),
			["FaceB"] = v2(92, 178, 74),
			["Tint"] = v2(255, 232, 244)
		}
	}
}
v_u_1.WORLD_BIOMES = v4
function v_u_1.ZAt(p5)
	return v_u_1.START_Z - p5
end
function v_u_1.YardsAt(p6)
	return v_u_1.START_Z - p6
end
function v_u_1.BiomeAt(p7, p8)
	local v9 = v_u_1.YardsAt(p7) / v_u_1.BIOME_LENGTH
	local v10 = math.floor(v9) + 1
	local v11 = #v_u_1.BIOMES
	local v12 = math.clamp(v10, 1, v11)
	return v12, (p8 and v_u_1.WORLD_BIOMES[p8] or v_u_1.BIOMES)[v12]
end
return v_u_1
	end
	Factories["WorldConfig"] = function(script, require)
local v_u_1 = game:GetService("ReplicatedStorage")
local v_u_2 = game:GetService("Workspace")
local v3 = script.Parent
local v_u_4 = require(v3:WaitForChild("FieldConfig"))
local v_u_5 = require(v_u_1:WaitForChild("Packages"):WaitForChild("BigNumber"))
local v_u_6 = {
	["WORLDS"] = {
		{
			["id"] = "MainZone",
			["name"] = "Stadium",
			["card"] = "Stadium",
			["scale"] = 1000000
		},
		{
			["id"] = "Space",
			["name"] = "Space",
			["card"] = "Space",
			["scale"] = 80000000000
		},
		{
			["id"] = "Cyber",
			["name"] = "Cyber",
			["card"] = "Cyber",
			["scale"] = 1000000000000000
		},
		{
			["id"] = "Frozen",
			["name"] = "Frozen",
			["card"] = "Frozen",
			["scale"] = 1e19
		},
		{
			["id"] = "Winter",
			["name"] = "Winter",
			["card"] = "Winter",
			["scale"] = 1e23
		},
		{
			["id"] = "Gemstone",
			["name"] = "Gemstone",
			["card"] = "Gemstone",
			["scale"] = 1e27
		},
		{
			["id"] = "Volcano",
			["name"] = "Volcano",
			["card"] = "Volcano",
			["scale"] = 1e31
		},
		{
			["id"] = "Fruit",
			["name"] = "Fruit",
			["card"] = "Fruit",
			["scale"] = 1e35
		}
	},
	["FIRST"] = "MainZone",
	["TEMPLATES"] = "WorldTemplates"
}
local v_u_7 = {}
for v8, v9 in v_u_6.WORLDS do
	v9.index = v8
	v_u_7[v9.id] = v9
end
function v_u_6.Get(p10)
	if p10 then
		return v_u_7[p10]
	else
		return nil
	end
end
function v_u_6.Index(p11)
	if p11 then
		p11 = v_u_7[p11]
	end
	return not p11 and 1 or p11.index
end
function v_u_6.Next(p12)
	return v_u_6.WORLDS[v_u_6.Index(p12) + 1]
end
function v_u_6.Scale(p13)
	return (p13 and v_u_7[p13] or v_u_6.WORLDS[1]).scale or 1
end
function v_u_6.EndPower(p14)
	return v_u_5.from(v_u_4.FIELD_YARDS):mul(v_u_6.Scale(p14))
end
v_u_6.LEAD = 0.05
v_u_6.FIRST_START = 10
function v_u_6.StartPower(p15)
	local v16 = v_u_6.Index(p15)
	if v16 <= 1 then
		return v_u_6.FIRST_START
	end
	local v17 = v_u_6.WORLDS[v16 - 1]
	return v_u_4.FIELD_YARDS * (v17.scale or 1)
end
function v_u_6.Fraction(p18, p19)
	local v20 = v_u_5.from(p18)
	local v21
	if v20.m <= 0 then
		v21 = (-1 / 0)
	else
		local v22 = v20.m
		v21 = math.log10(v22) + v20.e
	end
	if v21 == (-1 / 0) then
		return 0
	end
	local v23 = v_u_6.StartPower(p19)
	local v24 = math.log10(v23)
	local v25 = v_u_6.EndPower(p19)
	local v26 = v_u_5.from(v25)
	local v27
	if v26.m <= 0 then
		v27 = (-1 / 0)
	else
		local v28 = v26.m
		v27 = math.log10(v28) + v26.e
	end
	if v27 <= v21 then
		return 1
	end
	if v21 > v24 then
		return v_u_6.LEAD + (1 - v_u_6.LEAD) * (v21 - v24) / (v27 - v24)
	end
	local v29 = v21 >= 15 and (1 / 0) or 10 ^ v21
	local v30 = v_u_6.LEAD
	local v31 = 1 + v29
	local v32 = math.log10(v31)
	local v33 = 10 ^ v24 + 1
	local v34 = v32 / math.log10(v33)
	return v30 * math.clamp(v34, 0, 1)
end
function v_u_6.PowerAt(p35, p36)
	local v37 = math.clamp(p35, 0, 1)
	local v38 = v_u_6.StartPower(p36)
	if v37 <= v_u_6.LEAD then
		return (1 + v38) ^ (v37 / v_u_6.LEAD) - 1
	end
	local v39 = math.log10(v38)
	local v40 = v_u_6.EndPower(p36)
	local v41 = v_u_5.from(v40)
	local v42
	if v41.m <= 0 then
		v42 = (-1 / 0)
	else
		local v43 = v41.m
		v42 = math.log10(v43) + v41.e
	end
	return 10 ^ (v39 + (v42 - v39) * (v37 - v_u_6.LEAD) / (1 - v_u_6.LEAD))
end
function v_u_6.Biomes(p44)
	return p44 and v_u_4.WORLD_BIOMES[p44] or v_u_4.BIOMES
end
function v_u_6.Current(p45)
	local v46 = p45:GetAttribute("CurrentWorld")
	if type(v46) == "string" and v_u_7[v46] then
		return v46
	else
		return v_u_6.FIRST
	end
end
function v_u_6.IsUnlocked(p47, p48)
	local v49 = p47:GetAttribute("WorldsUnlocked")
	if p48 == v_u_6.FIRST then
		return true
	end
	local v50
	if type(v49) == "string" then
		v50 = table.find(string.split(v49, ","), p48) ~= nil
	else
		v50 = false
	end
	return v50
end
function v_u_6.Template(p51)
	local v52 = v_u_1:FindFirstChild(v_u_6.TEMPLATES)
	if v52 then
		v52 = v52:FindFirstChild(p51)
	end
	if v52 then
		return v52
	else
		local v53 = v_u_2:FindFirstChild(p51)
		if v53 and not v53:GetAttribute("WorldClone") then
			return v53
		else
			return nil
		end
	end
end
function v_u_6.Folder(p54)
	local v55 = v_u_2:FindFirstChild(p54)
	if v55 and v55:GetAttribute("WorldClone") then
		return v55
	else
		return v_u_6.Template(p54)
	end
end
function v_u_6.Offset(p56)
	local v57 = v_u_6.Template(p56)
	if v57 then
		v57 = v57:FindFirstChild("Base")
	end
	if not (v57 and v57:IsA("BasePart")) then
		v57 = nil
	end
	local v58 = v_u_6.FIRST
	local v59 = v_u_6.Template(v58)
	if v59 then
		v59 = v59:FindFirstChild("Base")
	end
	if not (v59 and v59:IsA("BasePart")) then
		v59 = nil
	end
	if v57 and v59 then
		return v59.CFrame * v57.CFrame:Inverse()
	else
		return CFrame.identity
	end
end
function v_u_6.ToShared(p60, p61)
	return v_u_6.Offset(p60) * p61
end
return v_u_6
	end
	Factories["FootballConfig"] = function(script, require)
local v_u_1 = {
	["STARTER"] = "Starter",
	["DEFAULT_IMAGE"] = "rbxassetid://112766287260928",
	["Skins"] = {
		["World1"] = {
			["RefereeStripes"] = "83779434191210",
			["NavyStars"] = "114742137025976",
			["ColorfulFootballs"] = "136208593392865",
			["GrassField"] = "74933628175019",
			["BrownFootballsTan"] = "76214672447337",
			["Footballs3D"] = "85186159582330",
			["FootballLaces"] = "138864082225468",
			["Pigskin"] = "101581603294805",
			["BlueCreamStripes"] = "125822622705766",
			["FootballOutlinesRust"] = "110624086317103",
			["JerseyNumbers"] = "80094122064985",
			["RedStars"] = "122220310066008",
			["Base"] = "128190782498597",
			["RedWhiteStripes"] = "103343642126007",
			["TurfGrass"] = "78682437601215"
		},
		["World2"] = {
			["FullMoon"] = "81221226096760",
			["Constellations"] = "108326780251658",
			["NebulaGalaxy"] = "80568655806634",
			["ShootingStars"] = "71034963474113",
			["Saturn"] = "110419734473475",
			["Rockets"] = "101231496154776",
			["AstronautCat"] = "101196449901940",
			["SolarSystem"] = "115188397468889",
			["SpaceDoodle"] = "71063426407311",
			["UfoDoodle"] = "120918018376846",
			["Starfield"] = "107342968370907",
			["CrescentMoons"] = "114863168024027",
			["KawaiiPlanets"] = "96584082666215",
			["PastelNebula"] = "111589250666434",
			["Earth"] = "88582646838486"
		},
		["World3"] = {
			["ArcadeControllers"] = "92237437188519",
			["Holographic"] = "103420766355820",
			["ElectricLightning"] = "121615367570508",
			["NeonCar"] = "105335233586757",
			["OutrunSunset"] = "104601782770902",
			["CircuitBoard"] = "121885575056246",
			["Glitch"] = "132653514940672",
			["NeonStreet"] = "104745824025259",
			["NeonCity"] = "84771865529891",
			["SynthwaveGrid"] = "98772182814883",
			["NeonTriangles"] = "80991022730438",
			["MatrixCode"] = "71683413990411",
			["Robots"] = "91409714935858",
			["NeonSkulls"] = "110070297913019",
			["NeonHexagons"] = "134407477079821"
		},
		["World4"] = {
			["GlacierCave"] = "123863403394420",
			["Iceberg"] = "122211300498561",
			["Icicles"] = "104754813267598",
			["Aurora"] = "112143075360315",
			["FrostCrystal"] = "115592716254713",
			["PolarBears"] = "87824421667650",
			["Snowflakes"] = "117849309913671",
			["SnowyForest"] = "131435113018543",
			["ArcticFox"] = "89979202067852",
			["SnowTexture"] = "89597069143569",
			["FairIsleKnit"] = "92241062802497",
			["CrackedIce"] = "106653057877602",
			["Snowmen"] = "106157974604184",
			["SnowyMountains"] = "137776387615692",
			["Penguins"] = "131183287434865"
		},
		["World5"] = {
			["HotCocoa"] = "111592641908947",
			["CableKnit"] = "114354430972513",
			["Mittens"] = "134472362618354",
			["Scarves"] = "108728797763517",
			["CozyCabin"] = "92539983481470",
			["Mugs"] = "78075467461562",
			["CuteCats"] = "139553197853072",
			["CozySnowmen"] = "123866357990290",
			["Candles"] = "113687708600264",
			["CozyBooks"] = "96080505945990",
			["CinnamonRolls"] = "81615839550592",
			["WinterBerries"] = "86581709152611",
			["PineSprigs"] = "125971434338057",
			["CozyBears"] = "70756176788077",
			["FairyLights"] = "81834261412401"
		},
		["World6"] = {
			["Amethyst"] = "115513662182817",
			["Emerald"] = "107912420178984",
			["Ruby"] = "132156115006190",
			["Sapphire"] = "131636931964733",
			["Diamond"] = "86783887641324",
			["RoseQuartz"] = "115815178535024",
			["Geode"] = "108850574513012",
			["Opal"] = "125300566510849",
			["Citrine"] = "114061623138707",
			["Turquoise"] = "91058924330382",
			["Topaz"] = "116833508499528",
			["Agate"] = "133291971025757",
			["Quartz"] = "123215079527860",
			["Garnet"] = "125738914957268",
			["Moonstone"] = "106013108318441"
		},
		["World7"] = {
			["Molten"] = "84416289785617",
			["Eruption"] = "75564335770610",
			["Lava"] = "137124589404124",
			["Embers"] = "105301342935388",
			["Sunny"] = "96647586783546",
			["Obsidian"] = "125000595597005",
			["Blaze"] = "108659714039149",
			["Scorch"] = "82464142049255",
			["Pixel"] = "106737855124361",
			["Flames"] = "81129991645748",
			["Inferno"] = "97197676338495",
			["Cinders"] = "97378305063558",
			["Phoenix"] = "100087311193827",
			["Campfire"] = "75381568222015",
			["Dragons"] = "101932650834419"
		},
		["World8"] = {
			["Mango"] = "78312714659141",
			["Orange"] = "113511756249689",
			["Strawberry"] = "115696559413497",
			["Peach"] = "100353568882968",
			["Pineapple"] = "116923092005378",
			["Avocado"] = "109653744744915",
			["Watermelons"] = "138540139352908",
			["Coconut"] = "111080185662957",
			["Tropical"] = "78580169490393",
			["Grapes"] = "84624477954847",
			["Kiwi"] = "136021488194889",
			["Cherries"] = "121603007542665",
			["Lemons"] = "106924337272127",
			["Banana"] = "133953191304332",
			["Dragonfruit"] = "90656267755390"
		}
	},
	["Footballs"] = {
		{
			["id"] = "Starter",
			["kind"] = "starter",
			["name"] = "Rookie Football",
			["bonus"] = 1,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "Base"
		},
		{
			["id"] = "F1",
			["kind"] = "coin",
			["name"] = "Referee Stripes",
			["bonus"] = 2,
			["price"] = 100,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "RefereeStripes"
		},
		{
			["id"] = "F2",
			["kind"] = "coin",
			["name"] = "Navy Stars",
			["bonus"] = 4,
			["price"] = 800,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "NavyStars"
		},
		{
			["id"] = "F3",
			["kind"] = "coin",
			["name"] = "Colorful Footballs",
			["bonus"] = 8,
			["price"] = 6500,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "ColorfulFootballs"
		},
		{
			["id"] = "F4",
			["kind"] = "coin",
			["name"] = "Grass Field",
			["bonus"] = 15,
			["price"] = 50000,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "GrassField"
		},
		{
			["id"] = "F5",
			["kind"] = "coin",
			["name"] = "Tan Footballs",
			["bonus"] = 30,
			["price"] = 400000,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "BrownFootballsTan"
		},
		{
			["id"] = "F6",
			["kind"] = "coin",
			["name"] = "3D Footballs",
			["bonus"] = 75,
			["price"] = 3500000,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "Footballs3D"
		},
		{
			["id"] = "F7",
			["kind"] = "coin",
			["name"] = "Football Laces",
			["bonus"] = 200,
			["price"] = 25000000,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "FootballLaces"
		},
		{
			["id"] = "F8",
			["kind"] = "coin",
			["name"] = "Pigskin",
			["bonus"] = 500,
			["price"] = 200000000,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "Pigskin"
		},
		{
			["id"] = "F9",
			["kind"] = "coin",
			["name"] = "Blue Cream Stripes",
			["bonus"] = 1250,
			["price"] = 1500000000,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "BlueCreamStripes"
		},
		{
			["id"] = "W2F1",
			["kind"] = "coin",
			["name"] = "Full Moon",
			["bonus"] = 1600,
			["price"] = 13000000000000,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "FullMoon",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F2",
			["kind"] = "coin",
			["name"] = "Constellations",
			["bonus"] = 2100,
			["price"] = 20000000000000,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "Constellations",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F3",
			["kind"] = "coin",
			["name"] = "Nebula Galaxy",
			["bonus"] = 2800,
			["price"] = 29000000000000,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "NebulaGalaxy",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F4",
			["kind"] = "coin",
			["name"] = "Shooting Stars",
			["bonus"] = 3700,
			["price"] = 44000000000000,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "ShootingStars",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F5",
			["kind"] = "coin",
			["name"] = "Saturn",
			["bonus"] = 4800,
			["price"] = 63000000000000,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "Saturn",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F6",
			["kind"] = "coin",
			["name"] = "Rockets",
			["bonus"] = 6300,
			["price"] = 97000000000000,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "Rockets",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F7",
			["kind"] = "coin",
			["name"] = "Astronaut Cat",
			["bonus"] = 8300,
			["price"] = 140000000000000,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "AstronautCat",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F8",
			["kind"] = "coin",
			["name"] = "Solar System",
			["bonus"] = 11000,
			["price"] = 220000000000000,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "SolarSystem",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F9",
			["kind"] = "coin",
			["name"] = "Space Doodle",
			["bonus"] = 14000,
			["price"] = 330000000000000,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "SpaceDoodle",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W2F10",
			["kind"] = "coin",
			["name"] = "UFO Doodle",
			["bonus"] = 19000,
			["price"] = 490000000000000,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "UfoDoodle",
			["world"] = "World2",
			["worldId"] = "Space"
		},
		{
			["id"] = "W3F1",
			["kind"] = "coin",
			["name"] = "Arcade Controllers",
			["bonus"] = 22000,
			["price"] = 9.7e16,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "ArcadeControllers",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F2",
			["kind"] = "coin",
			["name"] = "Holographic",
			["bonus"] = 26000,
			["price"] = 1.6e17,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "Holographic",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F3",
			["kind"] = "coin",
			["name"] = "Electric Lightning",
			["bonus"] = 31000,
			["price"] = 2.7e17,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "ElectricLightning",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F4",
			["kind"] = "coin",
			["name"] = "Neon Car",
			["bonus"] = 36000,
			["price"] = 4.6e17,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "NeonCar",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F5",
			["kind"] = "coin",
			["name"] = "Outrun Sunset",
			["bonus"] = 43000,
			["price"] = 7.5e17,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "OutrunSunset",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F6",
			["kind"] = "coin",
			["name"] = "Circuit Board",
			["bonus"] = 50000,
			["price"] = 1.3e18,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "CircuitBoard",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F7",
			["kind"] = "coin",
			["name"] = "Glitch",
			["bonus"] = 59000,
			["price"] = 2.1e18,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "Glitch",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F8",
			["kind"] = "coin",
			["name"] = "Neon Street",
			["bonus"] = 70000,
			["price"] = 3.6e18,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "NeonStreet",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F9",
			["kind"] = "coin",
			["name"] = "Neon City",
			["bonus"] = 83000,
			["price"] = 5.9e18,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "NeonCity",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W3F10",
			["kind"] = "coin",
			["name"] = "Synthwave Grid",
			["bonus"] = 98000,
			["price"] = 9.9e18,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "SynthwaveGrid",
			["world"] = "World3",
			["worldId"] = "Cyber"
		},
		{
			["id"] = "W4F1",
			["kind"] = "coin",
			["name"] = "Glacier Cave",
			["bonus"] = 110000,
			["price"] = 4.2e21,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "GlacierCave",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F2",
			["kind"] = "coin",
			["name"] = "Iceberg",
			["bonus"] = 120000,
			["price"] = 6.7e21,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "Iceberg",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F3",
			["kind"] = "coin",
			["name"] = "Icicles",
			["bonus"] = 140000,
			["price"] = 1.1e22,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "Icicles",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F4",
			["kind"] = "coin",
			["name"] = "Aurora",
			["bonus"] = 160000,
			["price"] = 1.7e22,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "Aurora",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F5",
			["kind"] = "coin",
			["name"] = "Frost Crystal",
			["bonus"] = 180000,
			["price"] = 2.6e22,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "FrostCrystal",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F6",
			["kind"] = "coin",
			["name"] = "Polar Bears",
			["bonus"] = 200000,
			["price"] = 4.6e22,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "PolarBears",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F7",
			["kind"] = "coin",
			["name"] = "Snowflakes",
			["bonus"] = 230000,
			["price"] = 6.8e22,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "Snowflakes",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F8",
			["kind"] = "coin",
			["name"] = "Snowy Forest",
			["bonus"] = 260000,
			["price"] = 1.1e23,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "SnowyForest",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F9",
			["kind"] = "coin",
			["name"] = "Arctic Fox",
			["bonus"] = 290000,
			["price"] = 1.8e23,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "ArcticFox",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W4F10",
			["kind"] = "coin",
			["name"] = "Packed Snow",
			["bonus"] = 330000,
			["price"] = 2.8e23,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "SnowTexture",
			["world"] = "World4",
			["worldId"] = "Frozen"
		},
		{
			["id"] = "W5F1",
			["kind"] = "coin",
			["name"] = "Pine Sprigs",
			["bonus"] = 370000,
			["price"] = 4.2e25,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "PineSprigs",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F2",
			["kind"] = "coin",
			["name"] = "Winter Berries",
			["bonus"] = 410000,
			["price"] = 6.7e25,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "WinterBerries",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F3",
			["kind"] = "coin",
			["name"] = "Mittens",
			["bonus"] = 450000,
			["price"] = 1.1e26,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "Mittens",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F4",
			["kind"] = "coin",
			["name"] = "Scarves",
			["bonus"] = 500000,
			["price"] = 1.7e26,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "Scarves",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F5",
			["kind"] = "coin",
			["name"] = "Cable Knit",
			["bonus"] = 550000,
			["price"] = 2.6e26,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "CableKnit",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F6",
			["kind"] = "coin",
			["name"] = "Mugs",
			["bonus"] = 610000,
			["price"] = 4.6e26,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "Mugs",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F7",
			["kind"] = "coin",
			["name"] = "Hot Cocoa",
			["bonus"] = 670000,
			["price"] = 6.8e26,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "HotCocoa",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F8",
			["kind"] = "coin",
			["name"] = "Cozy Books",
			["bonus"] = 740000,
			["price"] = 1.1e27,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "CozyBooks",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F9",
			["kind"] = "coin",
			["name"] = "Fairy Lights",
			["bonus"] = 820000,
			["price"] = 1.8e27,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "FairyLights",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W5F10",
			["kind"] = "coin",
			["name"] = "Cozy Cabin",
			["bonus"] = 900000,
			["price"] = 2.8e27,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "CozyCabin",
			["world"] = "World5",
			["worldId"] = "Winter"
		},
		{
			["id"] = "W6F1",
			["kind"] = "coin",
			["name"] = "Quartz",
			["bonus"] = 980000,
			["price"] = 4.2e29,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "Quartz",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F2",
			["kind"] = "coin",
			["name"] = "Agate",
			["bonus"] = 1100000,
			["price"] = 6.7e29,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "Agate",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F3",
			["kind"] = "coin",
			["name"] = "Geode",
			["bonus"] = 1200000,
			["price"] = 1.1e30,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "Geode",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F4",
			["kind"] = "coin",
			["name"] = "Citrine",
			["bonus"] = 1300000,
			["price"] = 1.7e30,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "Citrine",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F5",
			["kind"] = "coin",
			["name"] = "Amethyst",
			["bonus"] = 1400000,
			["price"] = 2.6e30,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "Amethyst",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F6",
			["kind"] = "coin",
			["name"] = "Topaz",
			["bonus"] = 1500000,
			["price"] = 4.6e30,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "Topaz",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F7",
			["kind"] = "coin",
			["name"] = "Opal",
			["bonus"] = 1600000,
			["price"] = 6.8e30,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "Opal",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F8",
			["kind"] = "coin",
			["name"] = "Sapphire",
			["bonus"] = 1800000,
			["price"] = 1.1e31,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "Sapphire",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F9",
			["kind"] = "coin",
			["name"] = "Ruby",
			["bonus"] = 1900000,
			["price"] = 1.8e31,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "Ruby",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W6F10",
			["kind"] = "coin",
			["name"] = "Diamond",
			["bonus"] = 2100000,
			["price"] = 2.8e31,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "Diamond",
			["world"] = "World6",
			["worldId"] = "Gemstone"
		},
		{
			["id"] = "W7F1",
			["kind"] = "coin",
			["name"] = "Campfire",
			["bonus"] = 2300000,
			["price"] = 4.2e33,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "Campfire",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F2",
			["kind"] = "coin",
			["name"] = "Embers",
			["bonus"] = 2400000,
			["price"] = 6.7e33,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "Embers",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F3",
			["kind"] = "coin",
			["name"] = "Cinders",
			["bonus"] = 2600000,
			["price"] = 1.1e34,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "Cinders",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F4",
			["kind"] = "coin",
			["name"] = "Scorch",
			["bonus"] = 2800000,
			["price"] = 1.7e34,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "Scorch",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F5",
			["kind"] = "coin",
			["name"] = "Flames",
			["bonus"] = 3000000,
			["price"] = 2.6e34,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "Flames",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F6",
			["kind"] = "coin",
			["name"] = "Blaze",
			["bonus"] = 3200000,
			["price"] = 4.6e34,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "Blaze",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F7",
			["kind"] = "coin",
			["name"] = "Lava",
			["bonus"] = 3400000,
			["price"] = 6.8e34,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "Lava",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F8",
			["kind"] = "coin",
			["name"] = "Molten",
			["bonus"] = 3600000,
			["price"] = 1.1e35,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "Molten",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F9",
			["kind"] = "coin",
			["name"] = "Inferno",
			["bonus"] = 3900000,
			["price"] = 1.8e35,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "Inferno",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W7F10",
			["kind"] = "coin",
			["name"] = "Phoenix",
			["bonus"] = 4200000,
			["price"] = 2.8e35,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "Phoenix",
			["world"] = "World7",
			["worldId"] = "Volcano"
		},
		{
			["id"] = "W8F1",
			["kind"] = "coin",
			["name"] = "Orange",
			["bonus"] = 4500000,
			["price"] = 4.2e37,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal1",
			["skin"] = "Orange",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F2",
			["kind"] = "coin",
			["name"] = "Lemon",
			["bonus"] = 4700000,
			["price"] = 6.7e37,
			["rarity"] = "Common",
			["pedestal"] = "Pedestal2",
			["skin"] = "Lemons",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F3",
			["kind"] = "coin",
			["name"] = "Banana",
			["bonus"] = 5000000,
			["price"] = 1.1e38,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal3",
			["skin"] = "Banana",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F4",
			["kind"] = "coin",
			["name"] = "Strawberry",
			["bonus"] = 5300000,
			["price"] = 1.7e38,
			["rarity"] = "Rare",
			["pedestal"] = "Pedestal4",
			["skin"] = "Strawberry",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F5",
			["kind"] = "coin",
			["name"] = "Kiwi",
			["bonus"] = 5600000,
			["price"] = 2.6e38,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal5",
			["skin"] = "Kiwi",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F6",
			["kind"] = "coin",
			["name"] = "Mango",
			["bonus"] = 6000000,
			["price"] = 4.6e38,
			["rarity"] = "Epic",
			["pedestal"] = "Pedestal6",
			["skin"] = "Mango",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F7",
			["kind"] = "coin",
			["name"] = "Coconut",
			["bonus"] = 6300000,
			["price"] = 6.8e38,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal7",
			["skin"] = "Coconut",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F8",
			["kind"] = "coin",
			["name"] = "Watermelon",
			["bonus"] = 6700000,
			["price"] = 1.1e39,
			["rarity"] = "Legendary",
			["pedestal"] = "Pedestal8",
			["skin"] = "Watermelons",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F9",
			["kind"] = "coin",
			["name"] = "Pineapple",
			["bonus"] = 7100000,
			["price"] = 1.8e39,
			["rarity"] = "Mythic",
			["pedestal"] = "Pedestal9",
			["skin"] = "Pineapple",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "W8F10",
			["kind"] = "coin",
			["name"] = "Dragonfruit",
			["bonus"] = 7600000,
			["price"] = 2.8e39,
			["rarity"] = "Secret",
			["pedestal"] = "Pedestal10",
			["skin"] = "Dragonfruit",
			["world"] = "World8",
			["worldId"] = "Fruit"
		},
		{
			["id"] = "R1",
			["kind"] = "robux",
			["name"] = "Spade",
			["percent"] = 1.25,
			["productId"] = 3732087712,
			["rarity"] = "Divine",
			["pedestal"] = "Pedestal1",
			["model"] = "Spade",
			["image"] = "rbxassetid://105516573302620"
		},
		{
			["id"] = "R2",
			["kind"] = "robux",
			["name"] = "Bubble",
			["percent"] = 3,
			["productId"] = 3732087716,
			["rarity"] = "Ascendant",
			["pedestal"] = "Pedestal2",
			["model"] = "Bubble",
			["image"] = "rbxassetid://90390920539682"
		},
		{
			["id"] = "R3",
			["kind"] = "robux",
			["name"] = "Glitched",
			["percent"] = 10,
			["productId"] = 3732087721,
			["rarity"] = "Ethereal",
			["pedestal"] = "Pedestal3",
			["model"] = "Glitched",
			["image"] = "rbxassetid://112838131359805"
		},
		{
			["id"] = "Prismatic",
			["kind"] = "shop",
			["name"] = "Prismatic Football",
			["bonus"] = 1000,
			["rarity"] = "Secret",
			["productId"] = 3732614425,
			["giftId"] = 3732614430,
			["prismatic"] = true,
			["image"] = "rbxassetid://128190782498597"
		}
	}
}
local v_u_2 = {}
local v_u_3 = {}
local v_u_4 = {}
for _, v5 in v_u_1.Footballs do
	v_u_2[v5.id] = v5
	if v5.kind == "robux" then
		table.insert(v_u_4, v5)
	else
		if v5.kind ~= "shop" then
			continue
		end
		table.insert(v_u_3, v5)
	end
end
function v_u_1.Shop()
	return v_u_3
end
function v_u_1.OwnedAttribute(p6)
	return p6 .. "FootballOwned"
end
function v_u_1.WorldOf(p7)
	return p7.worldId or "MainZone"
end
function v_u_1.OnPedestal(p8, p9)
	for _, v10 in v_u_1.Footballs do
		if v10.kind ~= "coin" and v10.kind ~= "starter" or (v10.pedestal ~= p9 or v_u_1.WorldOf(v10) ~= p8) then
			continue
		end
		return v10
	end
	return nil
end
function v_u_1.Get(p11)
	if p11 then
		return v_u_2[p11]
	else
		return nil
	end
end
function v_u_1.Robux()
	return v_u_4
end
function v_u_1.ByProduct(p12)
	for _, v13 in v_u_4 do
		if v13.productId ~= p12 or p12 <= 0 then
			continue
		end
		return v13
	end
	return nil
end
function v_u_1.ParseOwned(p14)
	local v15 = {
		[v_u_1.STARTER] = true
	}
	for v16 in string.gmatch(p14 or "", "[^,]+") do
		if not v_u_2[v16] then
			continue
		end
		v15[v16] = true
	end
	return v15
end
function v_u_1.BestCoinBonus(p17)
	local v18 = 0
	for v19 in p17 do
		local v20 = v_u_2[v19]
		if not v20 or (v20.kind == "robux" or v18 >= v20.bonus) then
			continue
		end
		v18 = v20.bonus
	end
	local v21 = v_u_2[v_u_1.STARTER].bonus
	return math.max(v18, v21)
end
function v_u_1.Bonus(p22, p23)
	local v24 = v_u_2[p22]
	if not v24 then
		return v_u_2[v_u_1.STARTER].bonus
	end
	if v24.kind ~= "robux" then
		return v24.bonus
	end
	local v25 = v_u_1.BestCoinBonus(p23)
	local v26 = v25 + 1
	local v27 = v25 * v24.percent + 0.5
	local v28 = math.floor(v27)
	return math.max(v26, v28)
end
function v_u_1.Image(p29)
	local v30 = v_u_2[p29]
	return v30 and v30.image or (v_u_1.SkinIcon(p29) or v_u_1.DEFAULT_IMAGE)
end
function v_u_1.Skin(p31)
	if p31 then
		p31 = v_u_2[p31]
	end
	if p31 and p31.skin then
		return p31.world or "World1", p31.skin
	else
		return nil, nil
	end
end
function v_u_1.SkinIcon(p32)
	local v33, v34 = v_u_1.Skin(p32)
	if v33 then
		v33 = v_u_1.Skins[v33]
	end
	if v33 then
		v33 = v33[v34]
	end
	if v33 then
		return "rbxassetid://" .. v33
	else
		return nil
	end
end
return v_u_1
	end
	Factories["GamepassConfig"] = function(script, require)
local v1 = {
	["Passes"] = {
		{
			["key"] = "FastHatch",
			["attribute"] = "FastHatchGamepass",
			["name"] = "Fast Hatch",
			["id"] = 2089204832,
			["giftId"] = 3732087093
		},
		{
			["key"] = "Luck4x",
			["attribute"] = "4xLuckGamepass",
			["name"] = "4x Luck",
			["id"] = 2089540729,
			["giftId"] = 3732086983
		},
		{
			["key"] = "Luck2x",
			["attribute"] = "2xLuckGamepass",
			["name"] = "2x Luck",
			["id"] = 2088190828,
			["giftId"] = 3732086980
		},
		{
			["key"] = "MoreStorage",
			["attribute"] = "MoreStorageGamepass",
			["name"] = "+100 Storage",
			["id"] = 2089372809,
			["giftId"] = 3732087081
		},
		{
			["key"] = "Plus3Equip",
			["attribute"] = "Plus3EquipGamepass",
			["name"] = "+3 Equip",
			["id"] = 2089558848,
			["giftId"] = 3732086992
		},
		{
			["key"] = "Plus6Equip",
			["attribute"] = "Plus6EquipGamepass",
			["name"] = "+6 Equip",
			["id"] = 2088364827,
			["giftId"] = 3732086999
		},
		{
			["key"] = "TripleHatch",
			["attribute"] = "TripleHatchGamepass",
			["name"] = "Triple Hatch",
			["id"] = 2088058908,
			["giftId"] = 3732087086
		},
		{
			["key"] = "AutoHatch",
			["attribute"] = "AutoHatchGamepass",
			["name"] = "Auto Hatch",
			["id"] = 2089978819,
			["giftId"] = 3732087092
		},
		{
			["key"] = "MagicEggs",
			["attribute"] = "MagicEggsGamepass",
			["name"] = "Magic Eggs",
			["id"] = 2088202807,
			["giftId"] = 3732086988
		},
		{
			["key"] = "Coins2x",
			["attribute"] = "2xCoinsGamepass",
			["name"] = "2x Coins",
			["id"] = 2088148856,
			["giftId"] = 3732086973
		},
		{
			["key"] = "Power2x",
			["attribute"] = "2xPowerGamepass",
			["name"] = "2x Power",
			["id"] = 2089276771,
			["giftId"] = 3732086788
		},
		{
			["key"] = "Training2x",
			["attribute"] = "2xTrainingGamepass",
			["name"] = "2x Training",
			["id"] = 2088136769,
			["giftId"] = 3732087096
		},
		{
			["key"] = "AutoRebirth",
			["attribute"] = "AutoRebirthGamepass",
			["name"] = "Auto Rebirth",
			["id"] = 2098655330,
			["giftId"] = 3735904996
		}
	},
	["Bundle"] = {
		["key"] = "AllGamepasses",
		["attribute"] = "AllGamepassesOwned",
		["name"] = "All Gamepasses Bundle",
		["id"] = 2128233740,
		["giftId"] = 3747982240
	}
}
local v_u_2 = {}
for _, v3 in v1.Passes do
	v_u_2[v3.key] = v3
end
function v1.Get(p4)
	return v_u_2[p4]
end
return v1
	end
	Factories["LeaderboardConfig"] = function(script, require)
local v_u_8 = {
	["Order"] = {
		"CoinsEarned",
		"PowerGained",
		"Rebirths",
		"StudsTraveled",
		"Shots",
		"PetPower",
		"Playtime",
		"EggsHatched",
		"RobuxSpent"
	},
	["Boards"] = {
		["CoinsEarned"] = {
			["Button"] = "coins",
			["DisplayName"] = "Total Coins Earned",
			["Periods"] = true
		},
		["PowerGained"] = {
			["Button"] = "power",
			["DisplayName"] = "Total Power Gained",
			["Periods"] = true
		},
		["Rebirths"] = {
			["Button"] = "rebirths",
			["DisplayName"] = "Rebirths",
			["Periods"] = true
		},
		["StudsTraveled"] = {
			["Button"] = "studs",
			["DisplayName"] = "Yards Thrown",
			["Periods"] = true
		},
		["Shots"] = {
			["Button"] = "throws",
			["DisplayName"] = "Total Throws",
			["Periods"] = true
		},
		["PetPower"] = {
			["Button"] = "petPower",
			["DisplayName"] = "Pet Power",
			["Periods"] = false
		},
		["Playtime"] = {
			["Button"] = "playtime",
			["DisplayName"] = "Playtime",
			["Periods"] = true
		},
		["EggsHatched"] = {
			["Button"] = "hatches",
			["DisplayName"] = "Eggs Hatched",
			["Periods"] = true
		},
		["RobuxSpent"] = {
			["Button"] = "robux",
			["DisplayName"] = "Robux Spent",
			["Periods"] = true
		}
	},
	["Groups"] = {},
	["EventBoards"] = {},
	["eventBoardFor"] = function(_)
		return nil
	end,
	["groupOf"] = function(p1)
		local v2 = v_u_8.Boards[p1]
		return v2 and (v2.Group and v_u_8.Groups[v2.Group]) or nil
	end,
	["DefaultBoard"] = "CoinsEarned",
	["Periods"] = { "AllTime", "Weekly", "Daily" },
	["MaxRanks"] = 100,
	["RankScanLimit"] = 1000,
	["ProximityStuds"] = 45,
	["PodiumEmoteId"] = 101011728520473,
	["ChatTagBoards"] = {
		"CoinsEarned",
		"PowerGained",
		"Rebirths",
		"StudsTraveled",
		"Shots",
		"PetPower",
		"Playtime",
		"EggsHatched",
		"RobuxSpent"
	},
	["LOCAL_RANKED_ATTRIBUTE"] = "HasLeaderboardTag",
	["RankFrames"] = { "first", "second", "third" },
	["get"] = function(p3)
		return v_u_8.Boards[p3]
	end,
	["boardForButton"] = function(p4)
		local v5 = v_u_8.Groups[p4]
		if v5 then
			return v5.boards[1]
		end
		for v6, v7 in pairs(v_u_8.Boards) do
			if v7.Button ~= p4 then
				continue
			end
			return v6
		end
		return nil
	end
}
return v_u_8
	end
	Factories["LevelConfig"] = function(script, require)
local v1 = game:GetService("ReplicatedStorage")
local v_u_2 = require(v1:WaitForChild("Packages"):WaitForChild("BigNumber"))
local v_u_3 = {
	["FIRST_STEP"] = 5,
	["GROWTH"] = {
		{
			["below"] = 10,
			["rate"] = 1.82
		},
		{
			["below"] = 100,
			["rate"] = 1.15
		},
		{
			["below"] = (1 / 0),
			["rate"] = 1.06
		}
	},
	["FIRST_CAP"] = 10,
	["EARLY_STEP"] = 10,
	["EARLY_UNTIL"] = 100,
	["LATE_STEP"] = 20
}
local v_u_4 = { 0 }
local v_u_5 = { v_u_2.from(0) }
local v_u_6 = v_u_3.FIRST_STEP
local v_u_7 = 0
local v_u_8 = nil
local v_u_9 = nil
local function v_u_42(p10)
	while #v_u_5 < p10 do
		local v11 = #v_u_5
		if v_u_8 == nil and v_u_7 + v_u_6 < 1e300 then
			v_u_7 = v_u_7 + v_u_6
			local v12 = v_u_6
			local v13 = v11 + 1
			for _, v14 in v_u_3.GROWTH do
				if v13 >= v14.below then
					continue
				end
				v15 = v14.rate
			end
			local v15 = 1
			v_u_6 = v12 * v15
			local v16 = v_u_7
			local v17
			if v16 < 1000 then
				local v18 = v16 + 0.5
				v17 = math.floor(v18)
			else
				local v19 = math.log10(v16)
				local v20 = 10 ^ (math.floor(v19) - 2)
				local v21 = v16 / v20 + 0.5
				v17 = math.floor(v21) * v20
			end
			local v22 = v_u_4[v11] + 1
			local v23 = math.max(v17, v22)
			v_u_4[v11 + 1] = v23
			v_u_5[v11 + 1] = v_u_2.from(v23)
		else
			if v_u_8 == nil then
				local v24 = v_u_2.from(v_u_7)
				local v25 = v_u_2.from(v_u_6)
				v_u_8 = v24
				v_u_9 = v25
			end
			v_u_8 = v_u_8:add(v_u_9)
			local v26 = v_u_9
			local v27 = v11 + 1
			for _, v28 in v_u_3.GROWTH do
				if v27 >= v28.below then
					continue
				end
				v29 = v28.rate
			end
			local v29 = 1
			v_u_9 = v26:mul(v29)
			local v30 = v_u_8
			local v31
			if v30.e < 3 then
				local v32 = v_u_2.from
				local v33 = v30.m * 10 ^ v30.e
				local v34
				if v33 < 1000 then
					local v35 = v33 + 0.5
					v34 = math.floor(v35)
				else
					local v36 = math.log10(v33)
					local v37 = 10 ^ (math.floor(v36) - 2)
					local v38 = v33 / v37 + 0.5
					v34 = math.floor(v38) * v37
				end
				v31 = v32(v34)
			else
				local v39 = v_u_2.new
				local v40 = v30.m * 100 + 0.5
				v31 = v39(math.floor(v40) / 100, v30.e)
			end
			local v41 = v_u_5[v11]
			if v31:compare(v41) <= 0 then
				v31 = v_u_2.new(v41.m + 0.01, v41.e)
			end
			v_u_4[v11 + 1] = (1 / 0)
			v_u_5[v11 + 1] = v31
		end
	end
end
function v_u_3.Requirement(p43)
	local v44 = math.floor(p43)
	local v45 = math.max(1, v44)
	v_u_42(v45)
	return v_u_4[v45]
end
function v_u_3.RequirementBig(p46)
	local v47 = math.floor(p46)
	local v48 = math.max(1, v47)
	v_u_42(v48)
	return v_u_5[v48]:clone()
end
function v_u_3.MaxLevel(p49)
	local v50 = math.floor(p49 or 0)
	local v51 = math.max(0, v50)
	local v52 = v_u_3.FIRST_CAP + v_u_3.EARLY_STEP * v51
	if v52 <= v_u_3.EARLY_UNTIL then
		return v52
	end
	local v53 = (v_u_3.EARLY_UNTIL - v_u_3.FIRST_CAP) / v_u_3.EARLY_STEP
	return v_u_3.EARLY_UNTIL + v_u_3.LATE_STEP * (v51 - v53)
end
function v_u_3.Evaluate(p54, p55)
	local v56 = v_u_2.from
	local v57, v58 = pcall(v56, p54)
	if not v57 then
		v58 = v_u_2.from(0)
	end
	local v59 = v_u_3.MaxLevel(p55)
	v_u_42(v59)
	local v60 = v59
	local v61 = 1
	while v61 < v59 do
		local v62 = (v61 + v59 + 1) // 2
		if v_u_5[v62]:compare(v58) <= 0 then
			v61 = v62
		else
			v59 = v62 - 1
		end
	end
	if v60 <= v61 then
		return v60, v60, 1
	end
	local v63 = v_u_5[v61]
	local v64 = v_u_5[v61 + 1]
	local v65 = v58:sub(v63):div(v64:sub(v63))
	local v66
	if v65.e > 300 then
		v66 = v65.m > 0 and (1 / 0) or (-1 / 0)
	else
		v66 = v65.e < -300 and 0 or v65.m * 10 ^ v65.e
	end
	return v61, v60, math.clamp(v66, 0, 1)
end
function v_u_3.ShareOfLevel(p67, p68, p69)
	local v70 = v_u_3.RequirementBig(p67)
	local v71 = v_u_3.RequirementBig(p67 + 1)
	local v72 = v_u_3.RequirementBig(p69)
	if v72.m <= 0 then
		return 1
	end
	local v73 = v70:add(v71:sub(v70):mul((math.clamp(p68, 0, 1)))):div(v72)
	local v74
	if v73.e > 300 then
		v74 = v73.m > 0 and (1 / 0) or (-1 / 0)
	else
		v74 = v73.e < -300 and 0 or v73.m * 10 ^ v73.e
	end
	return v74 ~= v74 and 0 or math.clamp(v74, 0, 1)
end
return v_u_3
	end
	Factories["PetConfig"] = function(script, require)
local v_u_1 = {
	["Rarities"] = {
		{
			["name"] = "Common",
			["color"] = nil,
			["image"] = "rbxassetid://120689741165791",
			["card"] = "rbxassetid://78370438365497",
			["color"] = Color3.fromRGB(237, 113, 105)
		},
		{
			["name"] = "Rare",
			["color"] = nil,
			["image"] = "rbxassetid://76900645986942",
			["card"] = "rbxassetid://110989721016655",
			["color"] = Color3.fromRGB(237, 188, 105)
		},
		{
			["name"] = "Epic",
			["color"] = nil,
			["image"] = "rbxassetid://107045693444880",
			["card"] = "rbxassetid://132136002731714",
			["color"] = Color3.fromRGB(232, 230, 105)
		},
		{
			["name"] = "Legendary",
			["color"] = nil,
			["image"] = "rbxassetid://100417910109185",
			["card"] = "rbxassetid://113298093435441",
			["color"] = Color3.fromRGB(108, 237, 113)
		},
		{
			["name"] = "Mythic",
			["color"] = nil,
			["image"] = "rbxassetid://88429531082241",
			["card"] = "rbxassetid://113380620125710",
			["color"] = Color3.fromRGB(105, 227, 235)
		},
		{
			["name"] = "Secret",
			["color"] = nil,
			["image"] = "rbxassetid://111117691542734",
			["card"] = "rbxassetid://107454879462089",
			["color"] = Color3.fromRGB(105, 151, 237)
		},
		{
			["name"] = "Divine",
			["color"] = nil,
			["image"] = "rbxassetid://85030176816349",
			["card"] = "rbxassetid://121958802662182",
			["color"] = Color3.fromRGB(188, 105, 237)
		},
		{
			["name"] = "Ascendant",
			["color"] = nil,
			["image"] = "rbxassetid://134983428901865",
			["card"] = "rbxassetid://131622386671559",
			["color"] = Color3.fromRGB(236, 105, 227)
		},
		{
			["name"] = "Ethereal",
			["color"] = nil,
			["image"] = "rbxassetid://140230369897629",
			["card"] = "rbxassetid://108491931835120",
			["rainbow"] = true,
			["color"] = Color3.fromRGB(150, 170, 255)
		}
	},
	["LUCK_EXPONENT"] = {
		["Legendary"] = 0.18,
		["Mythic"] = 0.45,
		["Secret"] = 0.3,
		["Divine"] = 0.2,
		["Ascendant"] = 0.15,
		["Ethereal"] = 0.12
	},
	["BASE_MAX_PETS"] = 50,
	["STORAGE_GAMEPASS_BONUS"] = 100,
	["BASE_MAX_EQUIPPED"] = 3,
	["EQUIP_GAMEPASS_BONUS"] = 3,
	["EQUIP6_GAMEPASS_BONUS"] = 6,
	["INDEX_POWER_PER_PET"] = 0.01,
	["HATCH_TIME"] = 3.2,
	["FAST_HATCH_TIME"] = 1.6,
	["LUCK_GAMEPASS"] = 4,
	["LUCK2_GAMEPASS"] = 2,
	["EGG_RANGE"] = 12
}
local v2 = {
	["Gold"] = {
		["prefix"] = "Golden ",
		["mult"] = 3,
		["tint"] = nil,
		["tint"] = Color3.fromRGB(255, 215, 0)
	},
	["Rainbow"] = {
		["prefix"] = "Rainbow ",
		["mult"] = 6,
		["rainbow"] = true
	},
	["Void"] = {
		["prefix"] = "Void ",
		["mult"] = 12,
		["void"] = true,
		["tint"] = nil,
		["tint"] = Color3.fromRGB(120, 70, 200)
	}
}
v_u_1.Variants = v2
v_u_1.VOID_CYCLE = 8
v_u_1.VOID_PALETTE = {
	Color3.fromRGB(26, 8, 46),
	Color3.fromRGB(62, 20, 110),
	Color3.fromRGB(38, 12, 74),
	Color3.fromRGB(88, 34, 148)
}
v_u_1.VOID_ICON_PALETTE = {
	Color3.fromRGB(96, 52, 168),
	Color3.fromRGB(140, 82, 222),
	Color3.fromRGB(112, 62, 190),
	Color3.fromRGB(164, 104, 240)
}
v_u_1.MAGIC_VOID_CHANCE = 0.005
v_u_1.MAGIC_RAINBOW_CHANCE = 0.025
v_u_1.MAGIC_GOLD_CHANCE = 0.1
function v_u_1.RollMagic(p3)
	local v4 = p3 or 1
	local v5 = math.random()
	local v6 = v_u_1.MAGIC_VOID_CHANCE * v4
	local v7 = v6 + v_u_1.MAGIC_RAINBOW_CHANCE * v4
	return v5 < v6 and "Void" or (v5 < v7 and "Rainbow" or (v5 < v7 + v_u_1.MAGIC_GOLD_CHANCE * v4 and "Gold" or nil))
end
function v_u_1.VariantChance(p8)
	if p8 == "Void" then
		return v_u_1.MAGIC_VOID_CHANCE
	elseif p8 == "Rainbow" then
		return v_u_1.MAGIC_RAINBOW_CHANCE
	else
		return p8 ~= "Gold" and 1 or v_u_1.MAGIC_GOLD_CHANCE
	end
end
v_u_1.FUSION_MAX_INPUT = 5
v_u_1.FUSION_CHANCE_PER_PET = 0.2
v_u_1.FuseModes = {
	["Gold"] = {
		["source"] = nil
	},
	["Rainbow"] = {
		["source"] = "Gold"
	},
	["Void"] = {
		["source"] = "Rainbow"
	}
}
v_u_1.Eggs = {}
local function v18(p9, p10, p11, p12, p13, p14, p15, p16)
	local v17 = {
		["name"] = p9,
		["displayName"] = p10,
		["rarity"] = p11,
		["weight"] = p12,
		["percent"] = p13,
		["variantPercent"] = {
			["Gold"] = p14,
			["Rainbow"] = p15
		},
		["image"] = p16 or "",
		["model"] = p9
	}
	return v17
end
local v19 = v_u_1.Eggs
table.insert(v19, {
	["id"] = "MainZone_Egg1",
	["world"] = "MainZone",
	["model"] = "Egg1",
	["order"] = 1,
	["name"] = "Kickoff Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "Huddle",
			["displayName"] = "Huddle",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 9,
			["image"] = "rbxassetid://70528462882559",
			["model"] = "Huddle"
		},
		{
			["name"] = "Chirp",
			["displayName"] = "Chirp",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 12,
			["image"] = "rbxassetid://98310486681166",
			["model"] = "Chirp"
		},
		{
			["name"] = "BlitzBun",
			["displayName"] = "Blitz Bun",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 16,
			["image"] = "rbxassetid://94427577635982",
			["model"] = "BlitzBun"
		},
		{
			["name"] = "Scramble",
			["displayName"] = "Scramble",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 24,
			["image"] = "rbxassetid://96207384191739",
			["model"] = "Scramble"
		},
		{
			["name"] = "Tackle",
			["displayName"] = "Tackle",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 36,
			["image"] = "rbxassetid://105434870705155",
			["model"] = "Tackle"
		}
	},
	["price"] = 100
})
local v20 = v_u_1.Eggs
table.insert(v20, {
	["id"] = "MainZone_Egg2",
	["world"] = "MainZone",
	["model"] = "Egg2",
	["order"] = 2,
	["name"] = "Varsity Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "Snap",
			["displayName"] = "Snap",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 27,
			["image"] = "rbxassetid://123246632140338",
			["model"] = "Snap"
		},
		{
			["name"] = "Rush",
			["displayName"] = "Rush",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 36,
			["image"] = "rbxassetid://129787759377752",
			["model"] = "Rush"
		},
		{
			["name"] = "Skyback",
			["displayName"] = "Skyback",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 48,
			["image"] = "rbxassetid://72264886038271",
			["model"] = "Skyback"
		},
		{
			["name"] = "Hardline",
			["displayName"] = "Hardline",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 72,
			["image"] = "rbxassetid://140505113714088",
			["model"] = "Hardline"
		},
		{
			["name"] = "Gridiron",
			["displayName"] = "Gridiron",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 110,
			["image"] = "rbxassetid://117379679149613",
			["model"] = "Gridiron"
		}
	},
	["price"] = 5000
})
local v21 = v_u_1.Eggs
table.insert(v21, {
	["id"] = "MainZone_Egg3",
	["world"] = "MainZone",
	["model"] = "Egg3",
	["order"] = 3,
	["name"] = "Champion Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "TouchdownRex",
			["displayName"] = "Touchdown Rex",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 81,
			["image"] = "rbxassetid://120721616881349",
			["model"] = "TouchdownRex"
		},
		{
			["name"] = "Ironhorn",
			["displayName"] = "Ironhorn",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 110,
			["image"] = "rbxassetid://102159797925710",
			["model"] = "Ironhorn"
		},
		{
			["name"] = "Sunwing",
			["displayName"] = "Sunwing",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 140,
			["image"] = "rbxassetid://98639271022040",
			["model"] = "Sunwing"
		},
		{
			["name"] = "PolarBlitz",
			["displayName"] = "Polar Blitz",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 220,
			["image"] = "rbxassetid://125623936235847",
			["model"] = "PolarBlitz"
		},
		{
			["name"] = "CrownDrake",
			["displayName"] = "Crown Drake",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 1900,
			["image"] = "rbxassetid://94765160285123",
			["model"] = "CrownDrake"
		}
	},
	["price"] = 250000
})
local v22 = {
	["products"] = {
		[1] = 3732087447,
		[3] = 3732087451
	}
}
local v23 = {
	["id"] = "MainZone_Egg4",
	["world"] = "MainZone",
	["model"] = "Egg4",
	["order"] = 4,
	["name"] = "Overtime Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "Letterman",
			["displayName"] = "Letterman",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 240,
			["image"] = "rbxassetid://97379685515074",
			["model"] = "Letterman"
		},
		{
			["name"] = "Showtime",
			["displayName"] = "Showtime",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 320,
			["image"] = "rbxassetid://140619348761874",
			["model"] = "Showtime"
		},
		{
			["name"] = "Playbook",
			["displayName"] = "Playbook",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 430,
			["image"] = "rbxassetid://73809023138258",
			["model"] = "Playbook"
		},
		{
			["name"] = "Spotlight",
			["displayName"] = "Spotlight",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 650,
			["image"] = "rbxassetid://129711898722526",
			["model"] = "Spotlight"
		},
		{
			["name"] = "Encore",
			["displayName"] = "Encore",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 7800,
			["image"] = "rbxassetid://126620551936065",
			["model"] = "Encore"
		}
	}
}
if type(v22) == "table" then
	v23.products = v22.products
else
	v23.price = v22
end
local v24 = v_u_1.Eggs
table.insert(v24, v23)
local v25 = v_u_1.Eggs
table.insert(v25, {
	["id"] = "Space_Egg1",
	["world"] = "Space",
	["model"] = "Egg1",
	["order"] = 5,
	["name"] = "Moonbase Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "OrbitPup",
			["displayName"] = "Orbit Pup",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 320,
			["image"] = "rbxassetid://116792419909885",
			["model"] = "OrbitPup"
		},
		{
			["name"] = "CraterBun",
			["displayName"] = "Crater Bun",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 430,
			["image"] = "rbxassetid://128552015563780",
			["model"] = "CraterBun"
		},
		{
			["name"] = "LunarChick",
			["displayName"] = "Lunar Chick",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 580,
			["image"] = "rbxassetid://75906412198561",
			["model"] = "LunarChick"
		},
		{
			["name"] = "RoverRaccoon",
			["displayName"] = "Rover Raccoon",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 860,
			["image"] = "rbxassetid://136700789667459",
			["model"] = "RoverRaccoon"
		},
		{
			["name"] = "PebbleTortoise",
			["displayName"] = "Pebble Tortoise",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 1300,
			["image"] = "rbxassetid://76836120905494",
			["model"] = "PebbleTortoise"
		}
	},
	["price"] = 80000000000
})
local v26 = v_u_1.Eggs
table.insert(v26, {
	["id"] = "Space_Egg2",
	["world"] = "Space",
	["model"] = "Egg2",
	["order"] = 6,
	["name"] = "Mars Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "DustFennec",
			["displayName"] = "Dust Fennec",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 970,
			["image"] = "rbxassetid://81046757166604",
			["model"] = "DustFennec"
		},
		{
			["name"] = "CopperPangolin",
			["displayName"] = "Copper Pangolin",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 1300,
			["image"] = "rbxassetid://124842550629565",
			["model"] = "CopperPangolin"
		},
		{
			["name"] = "DuneGecko",
			["displayName"] = "Dune Gecko",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 1700,
			["image"] = "rbxassetid://89491658721685",
			["model"] = "DuneGecko"
		},
		{
			["name"] = "ScoutMeerkat",
			["displayName"] = "Scout Meerkat",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 2600,
			["image"] = "rbxassetid://108183523415231",
			["model"] = "ScoutMeerkat"
		},
		{
			["name"] = "QuarryRam",
			["displayName"] = "Quarry Ram",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 3900,
			["image"] = "rbxassetid://103941917557872",
			["model"] = "QuarryRam"
		}
	},
	["price"] = 4000000000000
})
local v27 = v_u_1.Eggs
table.insert(v27, {
	["id"] = "Space_Egg3",
	["world"] = "Space",
	["model"] = "Egg3",
	["order"] = 7,
	["name"] = "Starluxe Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "HelionLion",
			["displayName"] = "Helion Lion",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 2900,
			["image"] = "rbxassetid://90318285237484",
			["model"] = "HelionLion"
		},
		{
			["name"] = "CoronaGriffin",
			["displayName"] = "Corona Griffin",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 3900,
			["image"] = "rbxassetid://98998474061890",
			["model"] = "CoronaGriffin"
		},
		{
			["name"] = "EclipseWolf",
			["displayName"] = "Eclipse Wolf",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 5200,
			["image"] = "rbxassetid://83239761343388",
			["model"] = "EclipseWolf"
		},
		{
			["name"] = "NovaDrake",
			["displayName"] = "Nova Drake",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 7800,
			["image"] = "rbxassetid://110253503144442",
			["model"] = "NovaDrake"
		},
		{
			["name"] = "CometKirin",
			["displayName"] = "Comet Kirin",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 70000,
			["image"] = "rbxassetid://80766143340303",
			["model"] = "CometKirin"
		}
	},
	["price"] = 200000000000000
})
local v28 = {
	["products"] = {
		[1] = 3732087453,
		[3] = 3732087456
	}
}
local v29 = {
	["id"] = "Space_Egg4",
	["world"] = "Space",
	["model"] = "Egg4",
	["order"] = 8,
	["name"] = "Solar Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "PorterPanda",
			["displayName"] = "Porter Panda",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 8700,
			["image"] = "rbxassetid://119830014751409",
			["model"] = "PorterPanda"
		},
		{
			["name"] = "VelvetBat",
			["displayName"] = "Velvet Bat",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 12000,
			["image"] = "rbxassetid://96851796998833",
			["model"] = "VelvetBat"
		},
		{
			["name"] = "AstroOtter",
			["displayName"] = "Astro Otter",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 16000,
			["image"] = "rbxassetid://137917231838334",
			["model"] = "AstroOtter"
		},
		{
			["name"] = "PearlAxolotl",
			["displayName"] = "Pearl Axolotl",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 23000,
			["image"] = "rbxassetid://72121273296262",
			["model"] = "PearlAxolotl"
		},
		{
			["name"] = "CosmoOrca",
			["displayName"] = "Cosmo Orca",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 280000,
			["image"] = "rbxassetid://120036770937884",
			["model"] = "CosmoOrca"
		}
	}
}
if type(v28) == "table" then
	v29.products = v28.products
else
	v29.price = v28
end
local v30 = v_u_1.Eggs
table.insert(v30, v29)
local v31 = v_u_1.Eggs
table.insert(v31, {
	["id"] = "Cyber_Egg1",
	["world"] = "Cyber",
	["model"] = "Egg1",
	["order"] = 9,
	["name"] = "Neon Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "MetroPigeon",
			["displayName"] = "Metro Pigeon",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 12000,
			["image"] = "rbxassetid://75845281200969",
			["model"] = "MetroPigeon"
		},
		{
			["name"] = "BubbleBunny",
			["displayName"] = "Bubble Bunny",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 16000,
			["image"] = "rbxassetid://115905558600512",
			["model"] = "BubbleBunny"
		},
		{
			["name"] = "ByteHamster",
			["displayName"] = "Byte Hamster",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 21000,
			["image"] = "rbxassetid://71685496485465",
			["model"] = "ByteHamster"
		},
		{
			["name"] = "PixelCorgi",
			["displayName"] = "Pixel Corgi",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 31000,
			["image"] = "rbxassetid://97173927457414",
			["model"] = "PixelCorgi"
		},
		{
			["name"] = "SignalShiba",
			["displayName"] = "Signal Shiba",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 47000,
			["image"] = "rbxassetid://120210192864727",
			["model"] = "SignalShiba"
		}
	},
	["price"] = 5000000000000000
})
local v32 = v_u_1.Eggs
table.insert(v32, {
	["id"] = "Cyber_Egg2",
	["world"] = "Cyber",
	["model"] = "Egg2",
	["order"] = 10,
	["name"] = "Arcade Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "JoystickFerret",
			["displayName"] = "Joystick Ferret",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 35000,
			["image"] = "rbxassetid://123354593951352",
			["model"] = "JoystickFerret"
		},
		{
			["name"] = "RhythmBat",
			["displayName"] = "Rhythm Bat",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 47000,
			["image"] = "rbxassetid://119892372594754",
			["model"] = "RhythmBat"
		},
		{
			["name"] = "TokenTanuki",
			["displayName"] = "Token Tanuki",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 62000,
			["image"] = "rbxassetid://97470274881397",
			["model"] = "TokenTanuki"
		},
		{
			["name"] = "ComboGecko",
			["displayName"] = "Combo Gecko",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 93000,
			["image"] = "rbxassetid://80534512971547",
			["model"] = "ComboGecko"
		},
		{
			["name"] = "PrismPeacock",
			["displayName"] = "Prism Peacock",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 140000,
			["image"] = "rbxassetid://71010588871652",
			["model"] = "PrismPeacock"
		}
	},
	["price"] = 2.75e17
})
local v33 = v_u_1.Eggs
table.insert(v33, {
	["id"] = "Cyber_Egg3",
	["world"] = "Cyber",
	["model"] = "Egg3",
	["order"] = 11,
	["name"] = "Skyline Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "AuroraLynx",
			["displayName"] = "Aurora Lynx",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 100000,
			["image"] = "rbxassetid://98350457256454",
			["model"] = "AuroraLynx"
		},
		{
			["name"] = "CircuitKirin",
			["displayName"] = "Circuit Kirin",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 140000,
			["image"] = "rbxassetid://139128765124897",
			["model"] = "CircuitKirin"
		},
		{
			["name"] = "NeonGriffin",
			["displayName"] = "Neon Griffin",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 190000,
			["image"] = "rbxassetid://95588044378864",
			["model"] = "NeonGriffin"
		},
		{
			["name"] = "HoloDragon",
			["displayName"] = "Holo Dragon",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 280000,
			["image"] = "rbxassetid://113181035434902",
			["model"] = "HoloDragon"
		},
		{
			["name"] = "VoltTiger",
			["displayName"] = "Volt Tiger",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 2500000,
			["image"] = "rbxassetid://71838844654368",
			["model"] = "VoltTiger"
		}
	},
	["price"] = 1.5e19
})
local v34 = {
	["products"] = {
		[1] = 3732087564,
		[3] = 3732087566
	}
}
local v35 = {
	["id"] = "Cyber_Egg4",
	["world"] = "Cyber",
	["model"] = "Egg4",
	["order"] = 12,
	["name"] = "Afterhours Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "VelvetChinchilla",
			["displayName"] = "Velvet Chinchilla",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 310000,
			["image"] = "rbxassetid://139187423084068",
			["model"] = "VelvetChinchilla"
		},
		{
			["name"] = "MochiCapybara",
			["displayName"] = "Mochi Capybara",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 420000,
			["image"] = "rbxassetid://79301685215715",
			["model"] = "MochiCapybara"
		},
		{
			["name"] = "GlitchMoth",
			["displayName"] = "Glitch Moth",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 560000,
			["image"] = "rbxassetid://90331921514187",
			["model"] = "GlitchMoth"
		},
		{
			["name"] = "SatinSeal",
			["displayName"] = "Satin Seal",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 840000,
			["image"] = "rbxassetid://103746977565546",
			["model"] = "SatinSeal"
		},
		{
			["name"] = "DiscoPoodle",
			["displayName"] = "Disco Poodle",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 10000000,
			["image"] = "rbxassetid://73053943915878",
			["model"] = "DiscoPoodle"
		}
	}
}
if type(v34) == "table" then
	v35.products = v34.products
else
	v35.price = v34
end
local v36 = v_u_1.Eggs
table.insert(v36, v35)
local v37 = v_u_1.Eggs
table.insert(v37, {
	["id"] = "Frozen_Egg1",
	["world"] = "Frozen",
	["model"] = "Egg1",
	["order"] = 13,
	["name"] = "Snowdrift Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "PowderBunny",
			["displayName"] = "Powder Bunny",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 420000,
			["image"] = "rbxassetid://83821691712387",
			["model"] = "PowderBunny"
		},
		{
			["name"] = "TundraPup",
			["displayName"] = "Tundra Pup",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 560000,
			["image"] = "rbxassetid://119283914189269",
			["model"] = "TundraPup"
		},
		{
			["name"] = "PebblePenguin",
			["displayName"] = "Pebble Penguin",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 750000,
			["image"] = "rbxassetid://85617368625481",
			["model"] = "PebblePenguin"
		},
		{
			["name"] = "SnowcapBear",
			["displayName"] = "Snowcap Bear",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 1100000,
			["image"] = "rbxassetid://129606128131326",
			["model"] = "SnowcapBear"
		},
		{
			["name"] = "FrostyLemming",
			["displayName"] = "Frosty Lemming",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 1700000,
			["image"] = "rbxassetid://108321038014144",
			["model"] = "FrostyLemming"
		}
	},
	["price"] = 4e19
})
local v38 = v_u_1.Eggs
table.insert(v38, {
	["id"] = "Frozen_Egg2",
	["world"] = "Frozen",
	["model"] = "Egg2",
	["order"] = 14,
	["name"] = "Glacier Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "ShardFox",
			["displayName"] = "Shard Fox",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 1300000,
			["image"] = "rbxassetid://74953275451669",
			["model"] = "ShardFox"
		},
		{
			["name"] = "IcefinSeal",
			["displayName"] = "Icefin Seal",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 1700000,
			["image"] = "rbxassetid://91576684053163",
			["model"] = "IcefinSeal"
		},
		{
			["name"] = "CavernBat",
			["displayName"] = "Cavern Bat",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 2200000,
			["image"] = "rbxassetid://108487826376142",
			["model"] = "CavernBat"
		},
		{
			["name"] = "Tusklet",
			["displayName"] = "Tusklet",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 3400000,
			["image"] = "rbxassetid://105433161955717",
			["model"] = "Tusklet"
		},
		{
			["name"] = "CrystalAxolotl",
			["displayName"] = "Crystal Axolotl",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 5000000,
			["image"] = "rbxassetid://103338713334518",
			["model"] = "CrystalAxolotl"
		}
	},
	["price"] = 2.4e21
})
local v39 = v_u_1.Eggs
table.insert(v39, {
	["id"] = "Frozen_Egg3",
	["world"] = "Frozen",
	["model"] = "Egg3",
	["order"] = 15,
	["name"] = "Frost Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "SnowveilOwl",
			["displayName"] = "Snowveil Owl",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 3800000,
			["image"] = "rbxassetid://74464447849266",
			["model"] = "SnowveilOwl"
		},
		{
			["name"] = "RimeStag",
			["displayName"] = "Rime Stag",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 5000000,
			["image"] = "rbxassetid://86961336555350",
			["model"] = "RimeStag"
		},
		{
			["name"] = "GlacierSaber",
			["displayName"] = "Glacier Saber",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 6700000,
			["image"] = "rbxassetid://85985367229167",
			["model"] = "GlacierSaber"
		},
		{
			["name"] = "FrostmaneLion",
			["displayName"] = "Frostmane Lion",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 10000000,
			["image"] = "rbxassetid://102374405511332",
			["model"] = "FrostmaneLion"
		},
		{
			["name"] = "BorealDragon",
			["displayName"] = "Boreal Dragon",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 91000000,
			["image"] = "rbxassetid://123504620617161",
			["model"] = "BorealDragon"
		}
	},
	["price"] = 1.4e23
})
local v40 = {
	["products"] = {
		[1] = 3732087570,
		[3] = 3732087575
	}
}
local v41 = {
	["id"] = "Frozen_Egg4",
	["world"] = "Frozen",
	["model"] = "Egg4",
	["order"] = 16,
	["name"] = "Aurora Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "OpalPuffin",
			["displayName"] = "Opal Puffin",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 11000000,
			["image"] = "rbxassetid://139207650104380",
			["model"] = "OpalPuffin"
		},
		{
			["name"] = "VelvetErmine",
			["displayName"] = "Velvet Ermine",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 15000000,
			["image"] = "rbxassetid://71078102234946",
			["model"] = "VelvetErmine"
		},
		{
			["name"] = "AuroraAlpaca",
			["displayName"] = "Aurora Alpaca",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 20000000,
			["image"] = "rbxassetid://85345162319391",
			["model"] = "AuroraAlpaca"
		},
		{
			["name"] = "SolsticeKirin",
			["displayName"] = "Solstice Kirin",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 30000000,
			["image"] = "rbxassetid://84126409757038",
			["model"] = "SolsticeKirin"
		},
		{
			["name"] = "MoonlitMoth",
			["displayName"] = "Moonlit Moth",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 360000000,
			["image"] = "rbxassetid://119590020451339",
			["model"] = "MoonlitMoth"
		}
	}
}
if type(v40) == "table" then
	v41.products = v40.products
else
	v41.price = v40
end
local v42 = v_u_1.Eggs
table.insert(v42, v41)
local v43 = v_u_1.Eggs
table.insert(v43, {
	["id"] = "Winter_Egg1",
	["world"] = "Winter",
	["model"] = "Egg1",
	["order"] = 17,
	["name"] = "Hearthside Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "MittenMouse",
			["displayName"] = "Mitten Mouse",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 15000000,
			["image"] = "rbxassetid://71972061337680",
			["model"] = "MittenMouse"
		},
		{
			["name"] = "ScarfKitty",
			["displayName"] = "Scarf Kitty",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 20000000,
			["image"] = "rbxassetid://99874275951243",
			["model"] = "ScarfKitty"
		},
		{
			["name"] = "SlipperFerret",
			["displayName"] = "Slipper Ferret",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 27000000,
			["image"] = "rbxassetid://112725814793707",
			["model"] = "SlipperFerret"
		},
		{
			["name"] = "PatchworkLamb",
			["displayName"] = "Patchwork Lamb",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 40000000,
			["image"] = "rbxassetid://119110168088671",
			["model"] = "PatchworkLamb"
		},
		{
			["name"] = "HearthCorgi",
			["displayName"] = "Hearth Corgi",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 60000000,
			["image"] = "rbxassetid://138429195766072",
			["model"] = "HearthCorgi"
		}
	},
	["price"] = 3.4e23
})
local v44 = v_u_1.Eggs
table.insert(v44, {
	["id"] = "Winter_Egg2",
	["world"] = "Winter",
	["model"] = "Egg2",
	["order"] = 18,
	["name"] = "Snowday Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "EarmuffPenguin",
			["displayName"] = "Earmuff Penguin",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 45000000,
			["image"] = "rbxassetid://76472571554099",
			["model"] = "EarmuffPenguin"
		},
		{
			["name"] = "PufferSeal",
			["displayName"] = "Puffer Seal",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 60000000,
			["image"] = "rbxassetid://114592677932788",
			["model"] = "PufferSeal"
		},
		{
			["name"] = "SnowbootRedPanda",
			["displayName"] = "Snowboot Red Panda",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 81000000,
			["image"] = "rbxassetid://95298227486365",
			["model"] = "SnowbootRedPanda"
		},
		{
			["name"] = "FlurryFox",
			["displayName"] = "Flurry Fox",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 120000000,
			["image"] = "rbxassetid://121433472656273",
			["model"] = "FlurryFox"
		},
		{
			["name"] = "PolarBear",
			["displayName"] = "Polar Bear",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 180000000,
			["image"] = "rbxassetid://115533399899909",
			["model"] = "PolarBear"
		}
	},
	["price"] = 2.2e25
})
local v45 = v_u_1.Eggs
table.insert(v45, {
	["id"] = "Winter_Egg3",
	["world"] = "Winter",
	["model"] = "Egg3",
	["order"] = 19,
	["name"] = "Bakery Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "BiscuitBeaver",
			["displayName"] = "Biscuit Beaver",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 140000000,
			["image"] = "rbxassetid://77251945334280",
			["model"] = "BiscuitBeaver"
		},
		{
			["name"] = "CocoaTortoise",
			["displayName"] = "Cocoa Tortoise",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 180000000,
			["image"] = "rbxassetid://92904446470453",
			["model"] = "CocoaTortoise"
		},
		{
			["name"] = "CinnamonBat",
			["displayName"] = "Cinnamon Bat",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 240000000,
			["image"] = "rbxassetid://81125657995310",
			["model"] = "CinnamonBat"
		},
		{
			["name"] = "ToastyHedgehog",
			["displayName"] = "Toasty Hedgehog",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 360000000,
			["image"] = "rbxassetid://105458868059704",
			["model"] = "ToastyHedgehog"
		},
		{
			["name"] = "WaffleBadger",
			["displayName"] = "Waffle Badger",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 3300000000,
			["image"] = "rbxassetid://84559083510794",
			["model"] = "WaffleBadger"
		}
	},
	["price"] = 1.4e27
})
local v46 = {
	["products"] = {
		[1] = 3737132007,
		[3] = 3737132049
	}
}
local v47 = {
	["id"] = "Winter_Egg4",
	["world"] = "Winter",
	["model"] = "Egg4",
	["order"] = 20,
	["name"] = "Starlit Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "LanternOwl",
			["displayName"] = "Lantern Owl",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 410000000,
			["image"] = "rbxassetid://97637189203873",
			["model"] = "LanternOwl"
		},
		{
			["name"] = "QuiltLynx",
			["displayName"] = "Quilt Lynx",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 540000000,
			["image"] = "rbxassetid://105525853307681",
			["model"] = "QuiltLynx"
		},
		{
			["name"] = "NordicMuskOx",
			["displayName"] = "Nordic Musk Ox",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 730000000,
			["image"] = "rbxassetid://109742498947085",
			["model"] = "NordicMuskOx"
		},
		{
			["name"] = "ChaletReindeer",
			["displayName"] = "Chalet Reindeer",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 1100000000,
			["image"] = "rbxassetid://100386686180005",
			["model"] = "ChaletReindeer"
		},
		{
			["name"] = "HearthlightDragon",
			["displayName"] = "Hearthlight Dragon",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 13000000000,
			["image"] = "rbxassetid://99544459707507",
			["model"] = "HearthlightDragon"
		}
	}
}
if type(v46) == "table" then
	v47.products = v46.products
else
	v47.price = v46
end
local v48 = v_u_1.Eggs
table.insert(v48, v47)
local v49 = v_u_1.Eggs
table.insert(v49, {
	["id"] = "Gemstone_Egg1",
	["world"] = "Gemstone",
	["model"] = "Egg1",
	["order"] = 21,
	["name"] = "Quartz Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "CitrineKitty",
			["displayName"] = "Citrine Kitty",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 560000000,
			["image"] = "rbxassetid://92992993211116",
			["model"] = "CitrineKitty"
		},
		{
			["name"] = "QuartzMole",
			["displayName"] = "Quartz Mole",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 750000000,
			["image"] = "rbxassetid://112720245885890",
			["model"] = "QuartzMole"
		},
		{
			["name"] = "PeridotFrog",
			["displayName"] = "Peridot Frog",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 1000000000,
			["image"] = "rbxassetid://130551435324044",
			["model"] = "PeridotFrog"
		},
		{
			["name"] = "AmberSnail",
			["displayName"] = "Amber Snail",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 1500000000,
			["image"] = "rbxassetid://128047401177330",
			["model"] = "AmberSnail"
		},
		{
			["name"] = "TourmalineFinch",
			["displayName"] = "Tourmaline Finch",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 2200000000,
			["image"] = "rbxassetid://135323694211499",
			["model"] = "TourmalineFinch"
		}
	},
	["price"] = 2.9e27
})
local v50 = v_u_1.Eggs
table.insert(v50, {
	["id"] = "Gemstone_Egg2",
	["world"] = "Gemstone",
	["model"] = "Egg2",
	["order"] = 22,
	["name"] = "Crystal Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "SapphireGecko",
			["displayName"] = "Sapphire Gecko",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 1700000000,
			["image"] = "rbxassetid://119055230296357",
			["model"] = "SapphireGecko"
		},
		{
			["name"] = "AmethystBat",
			["displayName"] = "Amethyst Bat",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 2200000000,
			["image"] = "rbxassetid://110347903815897",
			["model"] = "AmethystBat"
		},
		{
			["name"] = "AquamarineCrab",
			["displayName"] = "Aquamarine Crab",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 3000000000,
			["image"] = "rbxassetid://138203731703545",
			["model"] = "AquamarineCrab"
		},
		{
			["name"] = "FluoriteRam",
			["displayName"] = "Fluorite Ram",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 4500000000,
			["image"] = "rbxassetid://105185777108148",
			["model"] = "FluoriteRam"
		},
		{
			["name"] = "MoonstoneSeal",
			["displayName"] = "Moonstone Seal",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 6700000000,
			["image"] = "rbxassetid://114142241937112",
			["model"] = "MoonstoneSeal"
		}
	},
	["price"] = 2e29
})
local v51 = v_u_1.Eggs
table.insert(v51, {
	["id"] = "Gemstone_Egg3",
	["world"] = "Gemstone",
	["model"] = "Egg3",
	["order"] = 23,
	["name"] = "Ruby Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "GarnetBoar",
			["displayName"] = "Garnet Boar",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 5000000000,
			["image"] = "rbxassetid://92731729927918",
			["model"] = "GarnetBoar"
		},
		{
			["name"] = "JasperPangolin",
			["displayName"] = "Jasper Pangolin",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 6700000000,
			["image"] = "rbxassetid://83819533989412",
			["model"] = "JasperPangolin"
		},
		{
			["name"] = "RubyTiger",
			["displayName"] = "Ruby Tiger",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 9000000000,
			["image"] = "rbxassetid://86523629612517",
			["model"] = "RubyTiger"
		},
		{
			["name"] = "OnyxRhino",
			["displayName"] = "Onyx Rhino",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 13000000000,
			["image"] = "rbxassetid://78243104618839",
			["model"] = "OnyxRhino"
		},
		{
			["name"] = "SpinelScorpion",
			["displayName"] = "Spinel Scorpion",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 120000000000,
			["image"] = "rbxassetid://78304550117230",
			["model"] = "SpinelScorpion"
		}
	},
	["price"] = 1.4e31
})
local v52 = {
	["products"] = {
		[1] = 3739979164,
		[3] = 3739979178
	}
}
local v53 = {
	["id"] = "Gemstone_Egg4",
	["world"] = "Gemstone",
	["model"] = "Egg4",
	["order"] = 24,
	["name"] = "Crown Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "OpalPeacock",
			["displayName"] = "Opal Peacock",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 15000000000,
			["image"] = "rbxassetid://99088552667946",
			["model"] = "OpalPeacock"
		},
		{
			["name"] = "DiamondStag",
			["displayName"] = "Diamond Stag",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 20000000000,
			["image"] = "rbxassetid://136133854862417",
			["model"] = "DiamondStag"
		},
		{
			["name"] = "LabradoriteWolf",
			["displayName"] = "Labradorite Wolf",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 27000000000,
			["image"] = "rbxassetid://105257678065738",
			["model"] = "LabradoriteWolf"
		},
		{
			["name"] = "AlexandriteKirin",
			["displayName"] = "Alexandrite Kirin",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 40000000000,
			["image"] = "rbxassetid://92610060954041",
			["model"] = "AlexandriteKirin"
		},
		{
			["name"] = "CrownPrismDragon",
			["displayName"] = "Crown Prism Dragon",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 480000000000,
			["image"] = "rbxassetid://116100319395414",
			["model"] = "CrownPrismDragon"
		}
	}
}
if type(v52) == "table" then
	v53.products = v52.products
else
	v53.price = v52
end
local v54 = v_u_1.Eggs
table.insert(v54, v53)
local v55 = v_u_1.Eggs
table.insert(v55, {
	["id"] = "Volcano_Egg1",
	["world"] = "Volcano",
	["model"] = "Egg1",
	["order"] = 25,
	["name"] = "Cinder Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "EmberKitten",
			["displayName"] = "Ember Kitten",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 20000000000,
			["image"] = "rbxassetid://125940564547688",
			["model"] = "EmberKitten"
		},
		{
			["name"] = "PumiceChinchilla",
			["displayName"] = "Pumice Chinchilla",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 27000000000,
			["image"] = "rbxassetid://122619927296924",
			["model"] = "PumiceChinchilla"
		},
		{
			["name"] = "MagmaNewt",
			["displayName"] = "Magma Newt",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 36000000000,
			["image"] = "rbxassetid://72619491325137",
			["model"] = "MagmaNewt"
		},
		{
			["name"] = "AshSparrow",
			["displayName"] = "Ash Sparrow",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 53000000000,
			["image"] = "rbxassetid://119674490460521",
			["model"] = "AshSparrow"
		},
		{
			["name"] = "CoalBeetle",
			["displayName"] = "Coal Beetle",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 80000000000,
			["image"] = "rbxassetid://125367078214364",
			["model"] = "CoalBeetle"
		}
	},
	["price"] = 2.5e31
})
local v56 = v_u_1.Eggs
table.insert(v56, {
	["id"] = "Volcano_Egg2",
	["world"] = "Volcano",
	["model"] = "Egg2",
	["order"] = 26,
	["name"] = "Lava Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "SootBat",
			["displayName"] = "Soot Bat",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 60000000000,
			["image"] = "rbxassetid://102813873564058",
			["model"] = "SootBat"
		},
		{
			["name"] = "CinderMole",
			["displayName"] = "Cinder Mole",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 80000000000,
			["image"] = "rbxassetid://122166042186153",
			["model"] = "CinderMole"
		},
		{
			["name"] = "EmberFennec",
			["displayName"] = "Ember Fennec",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 110000000000,
			["image"] = "rbxassetid://111179145503396",
			["model"] = "EmberFennec"
		},
		{
			["name"] = "MagmaSpider",
			["displayName"] = "Magma Spider",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 160000000000,
			["image"] = "rbxassetid://77494778780649",
			["model"] = "MagmaSpider"
		},
		{
			["name"] = "BasaltArmadillo",
			["displayName"] = "Basalt Armadillo",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 240000000000,
			["image"] = "rbxassetid://103412944538737",
			["model"] = "BasaltArmadillo"
		}
	},
	["price"] = 1.9e33
})
local v57 = v_u_1.Eggs
table.insert(v57, {
	["id"] = "Volcano_Egg3",
	["world"] = "Volcano",
	["model"] = "Egg3",
	["order"] = 27,
	["name"] = "Obsidian Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "ScoriaBoar",
			["displayName"] = "Scoria Boar",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 180000000000,
			["image"] = "rbxassetid://132943432171724",
			["model"] = "ScoriaBoar"
		},
		{
			["name"] = "FurnaceFalcon",
			["displayName"] = "Furnace Falcon",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 240000000000,
			["image"] = "rbxassetid://94034487529081",
			["model"] = "FurnaceFalcon"
		},
		{
			["name"] = "ObsidianIbex",
			["displayName"] = "Obsidian Ibex",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 320000000000,
			["image"] = "rbxassetid://120072860766268",
			["model"] = "ObsidianIbex"
		},
		{
			["name"] = "LavaPangolin",
			["displayName"] = "Lava Pangolin",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 480000000000,
			["image"] = "rbxassetid://102814043607051",
			["model"] = "LavaPangolin"
		},
		{
			["name"] = "CalderaRex",
			["displayName"] = "Caldera Rex",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 4300000000000,
			["image"] = "rbxassetid://109206400330102",
			["model"] = "CalderaRex"
		}
	},
	["price"] = 1.4e35
})
local v58 = {
	["products"] = {
		[1] = 3743864448,
		[3] = 3743864469
	}
}
local v59 = {
	["id"] = "Volcano_Egg4",
	["world"] = "Volcano",
	["model"] = "Egg4",
	["order"] = 28,
	["name"] = "Blueflame Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "KilnTanuki",
			["displayName"] = "Kiln Tanuki",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 540000000000,
			["image"] = "rbxassetid://114143663537341",
			["model"] = "KilnTanuki"
		},
		{
			["name"] = "CobaltMoth",
			["displayName"] = "Cobalt Moth",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 720000000000,
			["image"] = "rbxassetid://79833107756381",
			["model"] = "CobaltMoth"
		},
		{
			["name"] = "ForgeBison",
			["displayName"] = "Forge Bison",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 960000000000,
			["image"] = "rbxassetid://73895488891759",
			["model"] = "ForgeBison"
		},
		{
			["name"] = "BlazemaneLion",
			["displayName"] = "Blazemane Lion",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 1400000000000,
			["image"] = "rbxassetid://101434707827706",
			["model"] = "BlazemaneLion"
		},
		{
			["name"] = "RiftWyvern",
			["displayName"] = "Rift Wyvern",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 17000000000000,
			["image"] = "rbxassetid://79894128247376",
			["model"] = "RiftWyvern"
		}
	}
}
if type(v58) == "table" then
	v59.products = v58.products
else
	v59.price = v58
end
local v60 = v_u_1.Eggs
table.insert(v60, v59)
local v61 = v_u_1.Eggs
table.insert(v61, {
	["id"] = "Fruit_Egg1",
	["world"] = "Fruit",
	["model"] = "Egg1",
	["order"] = 29,
	["name"] = "Mango Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "MangoCapybara",
			["displayName"] = "Mango Capybara",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 720000000000,
			["image"] = "rbxassetid://127292094284730",
			["model"] = "MangoCapybara"
		},
		{
			["name"] = "LimeGecko",
			["displayName"] = "Lime Gecko",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 960000000000,
			["image"] = "rbxassetid://101368309122955",
			["model"] = "LimeGecko"
		},
		{
			["name"] = "GuavaParrot",
			["displayName"] = "Guava Parrot",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 1300000000000,
			["image"] = "rbxassetid://82618977792795",
			["model"] = "GuavaParrot"
		},
		{
			["name"] = "BananaMonkey",
			["displayName"] = "Banana Monkey",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 1900000000000,
			["image"] = "rbxassetid://81835437605317",
			["model"] = "BananaMonkey"
		},
		{
			["name"] = "PapayaTapir",
			["displayName"] = "Papaya Tapir",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 2900000000000,
			["image"] = "rbxassetid://139857328736616",
			["model"] = "PapayaTapir"
		}
	},
	["price"] = 2.2e35
})
local v62 = v_u_1.Eggs
table.insert(v62, {
	["id"] = "Fruit_Egg2",
	["world"] = "Fruit",
	["model"] = "Egg2",
	["order"] = 30,
	["name"] = "Coconut Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "CoconutSloth",
			["displayName"] = "Coconut Sloth",
			["rarity"] = "Common",
			["weight"] = 560,
			["mult"] = 2200000000000,
			["image"] = "rbxassetid://77311625848017",
			["model"] = "CoconutSloth"
		},
		{
			["name"] = "MelonToucan",
			["displayName"] = "Melon Toucan",
			["rarity"] = "Rare",
			["weight"] = 300,
			["mult"] = 2900000000000,
			["image"] = "rbxassetid://75964341006260",
			["model"] = "MelonToucan"
		},
		{
			["name"] = "PineapplePorcupine",
			["displayName"] = "Pineapple Porcupine",
			["rarity"] = "Epic",
			["weight"] = 110,
			["mult"] = 3800000000000,
			["image"] = "rbxassetid://81373910329246",
			["model"] = "PineapplePorcupine"
		},
		{
			["name"] = "PassionfruitFrog",
			["displayName"] = "Passionfruit Frog",
			["rarity"] = "Legendary",
			["weight"] = 25,
			["mult"] = 5800000000000,
			["image"] = "rbxassetid://105011217090281",
			["model"] = "PassionfruitFrog"
		},
		{
			["name"] = "LycheeFlyingFox",
			["displayName"] = "Lychee Flying Fox",
			["rarity"] = "Mythic",
			["weight"] = 5,
			["mult"] = 8600000000000,
			["image"] = "rbxassetid://74922354985290",
			["model"] = "LycheeFlyingFox"
		}
	},
	["price"] = 1.8e37
})
local v63 = v_u_1.Eggs
table.insert(v63, {
	["id"] = "Fruit_Egg3",
	["world"] = "Fruit",
	["model"] = "Egg3",
	["order"] = 31,
	["name"] = "Thornburst Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "RambutanOrangutan",
			["displayName"] = "Rambutan Orangutan",
			["rarity"] = "Rare",
			["weight"] = 65000,
			["mult"] = 6500000000000,
			["image"] = "rbxassetid://117966999695380",
			["model"] = "RambutanOrangutan"
		},
		{
			["name"] = "MangosteenPanther",
			["displayName"] = "Mangosteen Panther",
			["rarity"] = "Epic",
			["weight"] = 28000,
			["mult"] = 8600000000000,
			["image"] = "rbxassetid://98960506526248",
			["model"] = "MangosteenPanther"
		},
		{
			["name"] = "SalakCobra",
			["displayName"] = "Salak Cobra",
			["rarity"] = "Legendary",
			["weight"] = 6499,
			["mult"] = 12000000000000,
			["image"] = "rbxassetid://133214164096336",
			["model"] = "SalakCobra"
		},
		{
			["name"] = "DurianRhino",
			["displayName"] = "Durian Rhino",
			["rarity"] = "Mythic",
			["weight"] = 500,
			["mult"] = 17000000000000,
			["image"] = "rbxassetid://137993505401785",
			["model"] = "DurianRhino"
		},
		{
			["name"] = "StarfruitHornbill",
			["displayName"] = "Starfruit Hornbill",
			["rarity"] = "Secret",
			["weight"] = 1,
			["mult"] = 150000000000000,
			["image"] = "rbxassetid://130333543333753",
			["model"] = "StarfruitHornbill"
		}
	},
	["price"] = 1.4e39
})
local v64 = {
	["products"] = {
		[1] = 3747916382,
		[3] = 3747916396
	}
}
local v65 = {
	["id"] = "Fruit_Egg4",
	["world"] = "Fruit",
	["model"] = "Egg4",
	["order"] = 32,
	["name"] = "Pitaya Egg",
	["pets"] = nil,
	["pets"] = {
		{
			["name"] = "CarambolaCub",
			["displayName"] = "Carambola Cub",
			["rarity"] = "Rare",
			["weight"] = 650000,
			["mult"] = 19000000000000,
			["image"] = "rbxassetid://118139154188435",
			["model"] = "CarambolaCub"
		},
		{
			["name"] = "PitayaMantis",
			["displayName"] = "Pitaya Mantis",
			["rarity"] = "Epic",
			["weight"] = 280000,
			["mult"] = 26000000000000,
			["image"] = "rbxassetid://115073633090839",
			["model"] = "PitayaMantis"
		},
		{
			["name"] = "RambutanLion",
			["displayName"] = "Rambutan Lion",
			["rarity"] = "Legendary",
			["weight"] = 64999,
			["mult"] = 35000000000000,
			["image"] = "rbxassetid://136467887144909",
			["model"] = "RambutanLion"
		},
		{
			["name"] = "CoconutGriffin",
			["displayName"] = "Coconut Griffin",
			["rarity"] = "Mythic",
			["weight"] = 5000,
			["mult"] = 52000000000000,
			["image"] = "rbxassetid://72564353810215",
			["model"] = "CoconutGriffin"
		},
		{
			["name"] = "DragonfruitDrake",
			["displayName"] = "Dragonfruit Drake",
			["rarity"] = "Divine",
			["weight"] = 1,
			["mult"] = 620000000000000,
			["image"] = "rbxassetid://80661438687216",
			["model"] = "DragonfruitDrake"
		}
	}
}
if type(v64) == "table" then
	v65.products = v64.products
else
	v65.price = v64
end
local v66 = v_u_1.Eggs
table.insert(v66, v65)
local function v76(p67, p68, p69, p70, p71, p72, p73, p74)
	local v75 = {
		["name"] = nil,
		["displayName"] = nil,
		["rarity"] = nil,
		["weight"] = nil,
		["percent"] = nil,
		["variantPercent"] = nil,
		["frozen"] = true,
		["floor"] = 1,
		["admin"] = true,
		["image"] = nil,
		["model"] = nil,
		["name"] = p67,
		["displayName"] = p68,
		["rarity"] = p69,
		["weight"] = p70,
		["percent"] = p71,
		["variantPercent"] = {
			["Gold"] = p72,
			["Rainbow"] = p73
		},
		["image"] = "rbxassetid://" .. p74,
		["model"] = p67
	}
	return v75
end
local v77 = {
	["id"] = "Event_AdminEgg",
	["world"] = "Event",
	["model"] = "AdminEgg",
	["order"] = 99,
	["name"] = "Admin Egg",
	["pets"] = nil,
	["pets"] = {
		v76("GlitchPanda", "Glitch Panda", "Rare", 56060, 0.7, 0.75, 0.8, "119780384561692"),
		v76("CrimsonLynx", "Crimson Lynx", "Epic", 30580, 0.75, 0.8, 0.85, "72892161248858"),
		v76("ArchiveRam", "Archive Ram", "Legendary", 13259, 0.8, 0.85, 0.9, "100811817713808"),
		v76("SignalMoth", "Signal Moth", "Mythic", 100, 1.15, 1.25, 1.35, "134287831761678"),
		(v76("RoyalRook", "Royal Rook", "Divine", 1, 2, 2.5, 3, "129316663637846"))
	},
	["price"] = 100
}
local v78 = v_u_1.Eggs
table.insert(v78, v77)
v77.admin = true
v77.holder = "AdminEgg"
v77.event = "AdminEggUntil"
local v79 = {
	["products"] = {
		[1] = 3732171377,
		[3] = 3732171381,
		[10] = 3732171384,
		[50] = 3732171388
	}
}
local v80 = {
	["id"] = "Shop_DiscoEgg",
	["world"] = "Shop",
	["model"] = "DiscoEgg",
	["order"] = 98,
	["name"] = "Disco Egg",
	["pets"] = nil,
	["pets"] = {
		v18("FunkFrog", "Funk Frog", "Epic", 500, 0.7, 0.725, 0.75, "rbxassetid://100585631269613"),
		v18("BoogieBeetle", "Boogie Beetle", "Legendary", 350, 0.8, 0.825, 0.85, "rbxassetid://120953488263526"),
		v18("VinylKitty", "Vinyl Kitty", "Mythic", 145, 0.9, 0.925, 0.95, "rbxassetid://71864936192036"),
		v18("GrooveGecko", "Groove Gecko", "Secret", 4, 1, 1.05, 1.1, "rbxassetid://113903462365733"),
		(v18("DiscoDragon", "Disco Dragon", "Divine", 1, 2, 2.5, 3, "rbxassetid://100614299328390"))
	}
}
if type(v79) == "table" then
	v80.products = v79.products
else
	v80.price = v79
end
local v81 = v_u_1.Eggs
table.insert(v81, v80)
v80.template = "DiscoEgg"
v80.shop = true
v80.giftProducts = {
	[1] = 3734964575,
	[3] = 3734964594,
	[10] = 3734964617,
	[50] = 3734964633
}
v80.image = "rbxassetid://133343142972399"
local function v91(p82, p83, p84, p85, p86, p87, p88, p89, p90)
	return {
		["name"] = nil,
		["displayName"] = nil,
		["rarity"] = nil,
		["weight"] = 0,
		["chance"] = nil,
		["percent"] = nil,
		["variantPercent"] = nil,
		["frozen"] = nil,
		["floor"] = nil,
		["ladder"] = nil,
		["image"] = nil,
		["model"] = nil,
		["name"] = p82,
		["displayName"] = p83,
		["rarity"] = p84,
		["chance"] = p85,
		["percent"] = p86,
		["variantPercent"] = {
			["Gold"] = p87,
			["Rainbow"] = p88
		},
		["frozen"] = p90 or nil,
		["floor"] = p90 and 1 or nil,
		["ladder"] = p90 or nil,
		["image"] = "rbxassetid://" .. p89,
		["model"] = p82
	}
end
local v92 = {
	["id"] = "Chase_Chase",
	["world"] = "Chase",
	["model"] = "Chase",
	["order"] = 97,
	["name"] = "Chase Pets",
	["pets"] = nil,
	["pets"] = {
		v91("Overdrive", "Overdrive", "Ascendant", 5000000, 5, 6.25, 7.5, "78366712690843", true),
		v91("Seraphine", "Seraphine", "Ascendant", 10000000, 10, 12.5, 15, "117157501675304", true),
		v91("CarnivalJester", "Carnival Jester", "Ascendant", 15000000, 15, 18.75, 22.5, "89615402709231", true),
		v91("Shogun", "Shogun", "Ethereal", 25000000, 2, 3, 4, "138218335864900", false),
		(v91("Stardrift", "Stardrift", "Ethereal", 50000000, 3, 4, 5, "132812258249683", false))
	},
	["price"] = 0
}
local v93 = v_u_1.Eggs
table.insert(v93, v92)
v92.hidden = true
v_u_1.ChasePets = v92.pets
v_u_1.SpecialPets = {
	{
		["name"] = "RegalLynx",
		["displayName"] = "Regal Lynx",
		["rarity"] = "Secret",
		["image"] = "rbxassetid://100489761458512",
		["model"] = "RegalLynx",
		["percent"] = 2.5,
		["variantPercent"] = nil,
		["frozen"] = true,
		["floor"] = 810,
		["variantPercent"] = {
			["Gold"] = 3,
			["Rainbow"] = 3.5
		}
	},
	{
		["name"] = "PrismDragon",
		["displayName"] = "Prism Dragon",
		["rarity"] = "Divine",
		["image"] = "rbxassetid://124460026219787",
		["model"] = "PrismDragon",
		["percent"] = 2.5,
		["variantPercent"] = nil,
		["frozen"] = true,
		["floor"] = 810,
		["retired"] = true,
		["variantPercent"] = {
			["Gold"] = 2.6,
			["Rainbow"] = 2.75
		}
	},
	{
		["name"] = "FrostfangWolf",
		["displayName"] = "Frostfang Wolf",
		["rarity"] = "Divine",
		["image"] = "rbxassetid://77346015493068",
		["model"] = "FrostfangWolf",
		["percent"] = 7,
		["variantPercent"] = nil,
		["frozen"] = true,
		["floor"] = 16000,
		["variantPercent"] = {
			["Gold"] = 8,
			["Rainbow"] = 9
		}
	},
	{
		["name"] = "CommandWolf",
		["displayName"] = "Command Wolf",
		["rarity"] = "Divine",
		["image"] = "rbxassetid://85084983179381",
		["model"] = "CommandWolf",
		["percent"] = 1.5,
		["variantPercent"] = nil,
		["frozen"] = true,
		["floor"] = 1,
		["variantPercent"] = {
			["Gold"] = 1.875,
			["Rainbow"] = 2.25
		}
	},
	{
		["name"] = "DevKitty",
		["displayName"] = "Dev Kitty",
		["rarity"] = "Ethereal",
		["image"] = "rbxassetid://107321431590076",
		["model"] = "DevKitty",
		["percent"] = 1,
		["variantPercent"] = nil,
		["variantPercent"] = {
			["Gold"] = 1.5,
			["Rainbow"] = 2
		}
	},
	{
		["name"] = "Catto",
		["displayName"] = "Catto",
		["rarity"] = "Legendary",
		["mult"] = 22,
		["image"] = "rbxassetid://70651666709616",
		["model"] = "Catto"
	},
	{
		["name"] = "Mochi",
		["displayName"] = "Mochi",
		["rarity"] = "Epic",
		["mult"] = 120,
		["image"] = "rbxassetid://99589542515682",
		["model"] = "Mochi"
	},
	{
		["name"] = "Noodles",
		["displayName"] = "Noodles",
		["rarity"] = "Legendary",
		["mult"] = 570,
		["image"] = "rbxassetid://117093819548277",
		["model"] = "Noodles"
	},
	{
		["name"] = "SirFluffington",
		["displayName"] = "Sir. Fluffington",
		["rarity"] = "Mythic",
		["mult"] = 1900,
		["image"] = "rbxassetid://86520636266644",
		["model"] = "SirFluffington"
	},
	{
		["name"] = "ProfessorPaws",
		["displayName"] = "Professor Paws",
		["rarity"] = "Mythic",
		["mult"] = 4500,
		["image"] = "rbxassetid://87350375671611",
		["model"] = "ProfessorPaws"
	},
	{
		["name"] = "LordFluffamus",
		["displayName"] = "Lord Fluffamus",
		["rarity"] = "Secret",
		["mult"] = 7800,
		["image"] = "rbxassetid://111607356996403",
		["model"] = "LordFluffamus"
	},
	{
		["name"] = "MrGato",
		["displayName"] = "Mr. Gato",
		["rarity"] = "Legendary",
		["image"] = "rbxassetid://78438362403245",
		["model"] = "MrGato",
		["percent"] = 1.05,
		["variantPercent"] = nil,
		["frozen"] = true,
		["floor"] = 1900,
		["variantPercent"] = {
			["Gold"] = 3.15,
			["Rainbow"] = 6.3
		}
	}
}
local v94 = v_u_1.SpecialPets
table.insert(v94, {
	["name"] = "PocketKitty",
	["displayName"] = "Pocket Kitty",
	["rarity"] = "Legendary",
	["mult"] = 30,
	["image"] = "rbxassetid://126879032264751",
	["model"] = "PocketKitty",
	["op"] = 1
})
local v95 = v_u_1.SpecialPets
table.insert(v95, {
	["name"] = "PuddleDuck",
	["displayName"] = "Puddle Duck",
	["rarity"] = "Legendary",
	["mult"] = 90,
	["image"] = "rbxassetid://71308469370613",
	["model"] = "PuddleDuck",
	["op"] = 2
})
local v96 = v_u_1.SpecialPets
table.insert(v96, {
	["name"] = "PatchPiglet",
	["displayName"] = "Patch Piglet",
	["rarity"] = "Mythic",
	["mult"] = 270,
	["image"] = "rbxassetid://140209302005967",
	["model"] = "PatchPiglet",
	["op"] = 3
})
local v97 = v_u_1.SpecialPets
table.insert(v97, {
	["name"] = "BanditFerret",
	["displayName"] = "Bandit Ferret",
	["rarity"] = "Mythic",
	["mult"] = 1100,
	["image"] = "rbxassetid://110733508109382",
	["model"] = "BanditFerret",
	["op"] = 4
})
local v98 = v_u_1.SpecialPets
table.insert(v98, {
	["name"] = "ScoutCapybara",
	["displayName"] = "Scout Capybara",
	["rarity"] = "Mythic",
	["mult"] = 3200,
	["image"] = "rbxassetid://98131565891576",
	["model"] = "ScoutCapybara",
	["op"] = 5
})
local v99 = v_u_1.SpecialPets
table.insert(v99, {
	["name"] = "TurboGecko",
	["displayName"] = "Turbo Gecko",
	["rarity"] = "Secret",
	["mult"] = 9700,
	["image"] = "rbxassetid://72449352492640",
	["model"] = "TurboGecko",
	["op"] = 6
})
local v100 = v_u_1.SpecialPets
table.insert(v100, {
	["name"] = "PilotPuffin",
	["displayName"] = "Pilot Puffin",
	["rarity"] = "Secret",
	["mult"] = 39000,
	["image"] = "rbxassetid://111507639204888",
	["model"] = "PilotPuffin",
	["op"] = 7
})
local v101 = v_u_1.SpecialPets
table.insert(v101, {
	["name"] = "GlacierRam",
	["displayName"] = "Glacier Ram",
	["rarity"] = "Secret",
	["mult"] = 120000,
	["image"] = "rbxassetid://131237692623267",
	["model"] = "GlacierRam",
	["op"] = 8
})
local v102 = v_u_1.SpecialPets
table.insert(v102, {
	["name"] = "StormJaguar",
	["displayName"] = "Storm Jaguar",
	["rarity"] = "Divine",
	["mult"] = 350000,
	["image"] = "rbxassetid://70877109850811",
	["model"] = "StormJaguar",
	["op"] = 9
})
local v103 = v_u_1.SpecialPets
table.insert(v103, {
	["name"] = "ObsidianGriffin",
	["displayName"] = "Obsidian Griffin",
	["rarity"] = "Divine",
	["mult"] = 1400000,
	["image"] = "rbxassetid://85181013257557",
	["model"] = "ObsidianGriffin",
	["op"] = 10
})
v_u_1.PremPets = {
	{
		["name"] = "SapphireSovereign",
		["displayName"] = "Sapphire Sovereign",
		["image"] = "rbxassetid://113801291958918"
	},
	{
		["name"] = "DreadveilStallion",
		["displayName"] = "Dreadveil Stallion",
		["image"] = "rbxassetid://120042898428943"
	}
}
local v_u_104 = {}
local v_u_105 = {}
local v_u_106 = {}
local v_u_107 = {}
for v108, v109 in v_u_1.Rarities do
	v_u_104[v109.name] = v108
	v_u_105[v109.name] = v109
end
for _, v110 in v_u_1.Eggs do
	v_u_106[v110.id] = v110
	for _, v111 in v110.pets do
		if v_u_107[v111.name] then
			warn(("[PetConfig] pet name \'%s\' is used twice; names must be unique"):format(v111.name))
		end
		if not v_u_104[v111.rarity] then
			local v112 = warn
			local v113 = v111.name
			local v114 = v111.rarity
			v112(("[PetConfig] pet \'%s\' has unknown rarity \'%s\'"):format(v113, (tostring(v114))))
		end
		v111.egg = v110.id
		v_u_107[v111.name] = v111
	end
end
for _, v115 in v_u_1.SpecialPets do
	if v_u_107[v115.name] then
		warn(("[PetConfig] pet name \'%s\' is used twice; names must be unique"):format(v115.name))
	end
	v115.special = true
	v_u_107[v115.name] = v115
end
function v_u_1.GetEgg(p116)
	if p116 then
		return v_u_106[p116]
	else
		return nil
	end
end
function v_u_1.EggHolder(p117)
	if p117.hidden then
		return nil
	end
	if p117.template then
		local v118 = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
		if v118 then
			v118 = v118:FindFirstChild("ShopEggs")
		end
		if v118 then
			v118 = v118:FindFirstChild(p117.template)
		end
		return v118
	end
	if p117.holder then
		return workspace:FindFirstChild(p117.holder)
	end
	local v119 = require(script.Parent:WaitForChild("WorldConfig")).Folder(p117.world)
	if v119 then
		v119 = v119:FindFirstChild("Base")
	end
	if v119 then
		v119 = v119:FindFirstChild("Eggs")
	end
	if v119 then
		v119 = v119:FindFirstChild(p117.model)
	end
	return v119
end
function v_u_1.EggOpen(p120)
	if not p120.event then
		return true
	end
	local v121 = workspace:GetAttribute(p120.event)
	local v122
	if type(v121) == "number" then
		v122 = workspace:GetServerTimeNow() < v121
	else
		v122 = false
	end
	return v122
end
function v_u_1.GetPet(p123)
	if p123 then
		return v_u_107[p123]
	else
		return nil
	end
end
function v_u_1.GetRarity(p124)
	if p124 then
		return v_u_105[p124]
	else
		return nil
	end
end
function v_u_1.RarityOrder(p125)
	return p125 and v_u_104[p125] or 0
end
function v_u_1.IndexPets()
	local v126 = v_u_1.AllPets()
	for _, v127 in v_u_1.SpecialPets do
		if v127.retired then
			continue
		end
		table.insert(v126, v127)
	end
	local v_u_128 = 1
	for _, v129 in v126 do
		if v129.percent or v_u_128 >= (v129.mult or 0) then
			continue
		end
		v_u_128 = v129.mult
	end
	table.sort(v126, function(p130, p131)
		local v132 = v_u_1.RarityOrder(p130.rarity)
		local v133 = v_u_1.RarityOrder(p131.rarity)
		if v132 == v133 then
			local v134
			if p130.percent then
				v134 = v_u_128 * p130.percent
			else
				v134 = p130.mult or 0
			end
			local v135
			if p131.percent then
				v135 = v_u_128 * p131.percent
			else
				v135 = p131.mult or 0
			end
			if v134 == v135 then
				return p130.name < p131.name
			else
				return v134 < v135
			end
		else
			return v132 < v133
		end
	end)
	return v126
end
function v_u_1.AllPets()
	local v136 = {}
	for _, v137 in v_u_1.Eggs do
		for _, v138 in v137.pets do
			table.insert(v136, v138)
		end
	end
	return v136
end
v_u_1.ROBUX_COUNTS = { 1, 3 }
function v_u_1.RobuxCounts(p139)
	local v140 = {}
	for v141 in p139 and p139.products or {} do
		table.insert(v140, v141)
	end
	table.sort(v140)
	return v140
end
function v_u_1.IsRobuxEgg(p142)
	local v143
	if p142 == nil then
		v143 = false
	else
		v143 = p142.products ~= nil
	end
	return v143
end
function v_u_1.RobuxProduct(p144, p145)
	local v146 = p144 and p144.products
	if v146 then
		v146 = p144.products[p145]
	end
	if type(v146) == "number" and v146 > 0 then
		return v146
	else
		return nil
	end
end
function v_u_1.GiftProduct(p147, p148)
	local v149 = p147 and p147.giftProducts
	if v149 then
		v149 = p147.giftProducts[p148]
	end
	if type(v149) == "number" then
		return v149
	else
		return nil
	end
end
function v_u_1.VariantMult(p150)
	if p150 then
		p150 = v_u_1.Variants[p150]
	end
	return not p150 and 1 or p150.mult
end
function v_u_1.PetMult(p151, p152)
	local v153 = v_u_107[p151]
	return not (v153 and v153.mult) and 0 or v153.mult * v_u_1.VariantMult(p152)
end
function v_u_1.IsSpecial(p154)
	if p154 then
		p154 = v_u_107[p154]
	end
	local v155
	if p154 == nil then
		v155 = false
	else
		v155 = p154.special == true
	end
	return v155
end
function v_u_1.PercentFor(p156, p157)
	local v158 = p157 and p156.variantPercent
	if v158 then
		v158 = p156.variantPercent[p157]
	end
	if v158 then
		return v158
	end
	if p157 == "Void" and p156.variantPercent then
		local v159 = p156.variantPercent.Gold
		local v160 = p156.variantPercent.Rainbow
		if v159 and (v160 and v159 > 0) then
			local v161 = (v160 + (v160 - v159)) * 1000 + 0.5
			return math.floor(v161) / 1000
		end
	end
	return p156.percent or 0
end
function v_u_1.BestBase(p162)
	local v163 = 0
	for _, v164 in p162 do
		local v165 = v_u_107[v164.id]
		if not v165 or v165.percent then
			continue
		end
		local v166 = v_u_1.PetMult
		local v167 = v164.id
		local v168 = v164.variant
		v163 = math.max(v163, v166(v167, v168))
	end
	return v163
end
function v_u_1.LiveBase(p169)
	local v170 = v_u_1.BestBase(p169)
	for _, v171 in p169 do
		local v172 = v_u_107[v171.id]
		if not (v172 and v172.frozen) then
			continue
		end
		local v173 = v171.mult
		if type(v173) ~= "number" then
			continue
		end
		local v174 = v171.mult
		v170 = math.max(v170, v174)
	end
	return v170
end
function v_u_1.FrozenMult(p175, p176, p177)
	local v178 = (p175.floor or 0) * v_u_1.VariantMult(p177)
	local v179 = p176 * v_u_1.PercentFor(p175, p177)
	local v180 = math.max(v178, v179)
	if v180 <= 0 then
		return 0
	end
	if v180 < 100 then
		local v181 = v180 + 0.5
		local v182 = math.floor(v181)
		return math.max(1, v182)
	end
	local v183 = math.log10(v180)
	local v184 = 10 ^ (math.floor(v183) - 2)
	local v185 = v180 / v184 + 0.5
	return math.floor(v185) * v184
end
function v_u_1.RecordMult(p186, p187, p188)
	local v189 = v_u_107[p186.id]
	if not v189 then
		return 0
	end
	if not v189.percent then
		return v_u_1.PetMult(p186.id, p186.variant)
	end
	if not v189.frozen then
		return (p188 or v_u_1.LiveBase(p187)) * v_u_1.PercentFor(v189, p186.variant)
	end
	local v190 = p186.mult
	return tonumber(v190) or v_u_1.FrozenMult(v189, 0, p186.variant)
end
v_u_1.ADMIN_EGG_DISCOUNT = 0.95
function v_u_1.IsCoinEgg(p191)
	local v192
	if type(p191) == "string" then
		v192 = v_u_106[p191]
	else
		v192 = false
	end
	local v193
	if v192 and not v192.admin then
		local v194 = v192.price
		if type(v194) == "number" and v192.price > 0 then
			v193 = v192.price
		else
			v193 = nil
		end
	else
		v193 = nil
	end
	return v193 ~= nil
end
local function v_u_208(p195)
	local v196 = nil
	for _, v197 in v_u_1.Eggs do
		if type(p195) ~= "table" or not p195[v197.world] then
			continue
		end
		local v198 = v197.id
		local v199
		if type(v198) == "string" then
			v199 = v_u_106[v198]
		else
			v199 = false
		end
		local v200
		if v199 and not v199.admin then
			local v201 = v199.price
			if type(v201) == "number" and v199.price > 0 then
				v200 = v199.price
			else
				v200 = nil
			end
		else
			v200 = nil
		end
		if not v200 or v196 ~= nil and v197.order <= v196.order then
			continue
		end
		v196 = v197
	end
	if not v196 then
		return v_u_1.Eggs[1].price
	end
	local v202 = v196
	for _, v203 in v_u_1.Eggs do
		if v203.world ~= v196.world then
			continue
		end
		local v204 = v203.id
		local v205
		if type(v204) == "string" then
			v205 = v_u_106[v204]
		else
			v205 = false
		end
		local v206
		if v205 and not v205.admin then
			local v207 = v205.price
			if type(v207) == "number" and v205.price > 0 then
				v206 = v205.price
			else
				v206 = nil
			end
		else
			v206 = nil
		end
		if not v206 or v203.order >= v202.order then
			continue
		end
		v202 = v203
	end
	return v202.price
end
local function v_u_217(p209)
	local v210 = -1
	local v211 = nil
	for _, v212 in p209 or {} do
		local v213 = v_u_107[v212.id]
		local v214 = v213 and (not v213.percent and v213.egg)
		if v214 then
			v214 = v_u_106[v213.egg]
		end
		if not v214 then
			continue
		end
		local v215 = v214.price
		if type(v215) ~= "number" or v214.price <= 0 then
			continue
		end
		local v216 = v_u_1.PetMult(v212.id, v212.variant)
		if v210 >= v216 and (v216 ~= v210 or (v211 or 0) >= v214.price) then
			continue
		end
		v211 = v214.price
		v210 = v216
	end
	return v211
end
function v_u_1.AdminEggPrice(p218)
	local v219 = type(p218) ~= "table" and {} or p218
	local v220 = v219.Worlds
	local v221
	if type(v220) == "table" then
		v221 = v219.Worlds.Unlocked or nil
	else
		v221 = nil
	end
	local v222 = v_u_208(v221)
	local v223 = v_u_217(v219.Pets) or v_u_1.Eggs[1].price
	local v224 = math.min(v223, v222)
	local v225 = v219.TopCoinEgg
	local v226
	if type(v225) == "string" then
		v226 = v_u_106[v225]
	else
		v226 = false
	end
	local v227
	if v226 and not v226.admin then
		local v228 = v226.price
		if type(v228) == "number" and v226.price > 0 then
			v227 = v226.price
		else
			v227 = nil
		end
	else
		v227 = nil
	end
	local v229 = math.max(v227 or 0, v224) * v_u_1.ADMIN_EGG_DISCOUNT + 0.5
	local v230 = math.floor(v229)
	return math.max(1, v230)
end
function v_u_1.AdminLadderStep(p231, p232, p233)
	local v234 = v_u_107[p231]
	if v234 and (v234.admin or v234.ladder) and v234.percent then
		local v235 = v_u_1.PercentFor(v234, p232)
		local v236 = v_u_1.PercentFor(v234, p233)
		if v235 > 0 then
			return v236 / v235
		else
			return nil
		end
	else
		return nil
	end
end
v_u_1.SERIAL_FROM_RARITY = "Secret"
function v_u_1.HasSerial(p237)
	if p237 then
		p237 = v_u_107[p237]
	end
	local v238
	if p237 == nil then
		v238 = false
	else
		v238 = v_u_1.RarityOrder(p237.rarity) >= v_u_1.RarityOrder(v_u_1.SERIAL_FROM_RARITY)
	end
	return v238
end
function v_u_1.SerialText(p239)
	return "#" .. tostring(p239)
end
function v_u_1.ExistCount(p240, p241)
	local v242 = game:GetService("ReplicatedStorage"):FindFirstChild("PetExists")
	local v243 = v_u_1.DiscoveryKey(p240, p241):gsub("#", "_")
	return v242 and tonumber(v242:GetAttribute(v243)) or 0
end
function v_u_1.DisplayName(p244, p245)
	local v246 = v_u_107[p244]
	if v246 then
		p244 = v246.displayName or p244
	end
	if p245 then
		p245 = v_u_1.Variants[p245]
	end
	if p245 then
		return p245.prefix .. p244
	else
		return p244
	end
end
function v_u_1.DiscoveryKey(p247, p248)
	if p248 then
		return p247 .. "#" .. p248
	else
		return p247
	end
end
function v_u_1.MaxPets(p249)
	return v_u_1.BASE_MAX_PETS + (p249:GetAttribute("MoreStorageGamepass") ~= true and 0 or v_u_1.STORAGE_GAMEPASS_BONUS)
end
function v_u_1.MaxEquipped(p250)
	return v_u_1.BASE_MAX_EQUIPPED + (p250:GetAttribute("Plus3EquipGamepass") ~= true and 0 or v_u_1.EQUIP_GAMEPASS_BONUS) + (p250:GetAttribute("Plus6EquipGamepass") ~= true and 0 or v_u_1.EQUIP6_GAMEPASS_BONUS)
end
function v_u_1.HatchTime(p251)
	local v252
	if p251:GetAttribute("FastHatchGamepass") == true then
		v252 = v_u_1.FAST_HATCH_TIME
	else
		v252 = v_u_1.HATCH_TIME
	end
	local v253 = tonumber(p251:GetAttribute("AdminBoost_Hatch")) or 1
	return v252 / math.max(1, v253)
end
function v_u_1.Odds(p254, p255)
	local v256 = p254.pets
	local v257 = 0
	for _, v258 in v256 do
		v257 = v257 + v258.weight
	end
	if v257 <= 0 then
		return {}
	end
	local v259 = tonumber(p255) or 1
	local v260 = math.max(v259, 1)
	local v261 = {}
	local v262 = 0
	local v263 = 0
	for v264, v265 in v256 do
		local v266 = v265.weight / v257
		local v267 = v_u_1.LUCK_EXPONENT[v265.rarity]
		if v267 then
			local v268 = v266 * v260 ^ v267
			v261[v264] = math.min(v268, 0.99)
			v262 = v262 + v261[v264]
		else
			v261[v264] = v266
			v263 = v263 + v266
		end
	end
	local v269
	if v263 > 0 then
		local v270 = 1 - v262
		v269 = math.max(0.001, v270) / v263
	else
		v269 = 1
	end
	local v271 = 0
	for v272, v273 in v256 do
		if not v_u_1.LUCK_EXPONENT[v273.rarity] then
			v261[v272] = v261[v272] * v269
		end
		v271 = v271 + v261[v272]
	end
	for v274 in v261 do
		v261[v274] = v261[v274] / v271
	end
	return v261
end
function v_u_1.RollChase(p275)
	local v276 = tonumber(p275) or 1
	local v277 = math.max(v276, 1)
	local v278 = table.clone(v_u_1.ChasePets or {})
	table.sort(v278, function(p279, p280)
		return p279.chance > p280.chance
	end)
	for _, v281 in v278 do
		if v277 ^ (v_u_1.LUCK_EXPONENT[v281.rarity] or 0) <= math.random() * v281.chance then
			continue
		end
		return v281
	end
	return nil
end
function v_u_1.Roll(p282, p283)
	local v284 = not p282.hidden and v_u_1.RollChase(p283)
	if v284 then
		return v284
	end
	local v285 = v_u_1.Odds(p282, p283)
	local v286 = math.random()
	local v287 = 0
	for v288, v289 in v285 do
		v287 = v287 + v289
		if v286 > v287 then
			continue
		end
		return p282.pets[v288]
	end
	return p282.pets[#p282.pets]
end
local v_u_290 = nil
function v_u_1.FormatOdds(p291, p292)
	if p292 and p291 > 0 then
		local v293 = 1 / p291
		if v293 < 10 then
			return "1 in " .. ("%.1f"):format(v293):gsub("%.0$", "")
		end
		if v293 < 999.5 then
			local v294 = v293 + 0.5
			return ("1 in %d"):format((math.floor(v294)))
		end
		if not v_u_290 then
			v_u_290 = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("AbbreviateNumber")).Abbreviate
		end
		local v295 = v_u_290
		local v296 = v293 + 0.5
		return "1 in " .. v295((math.floor(v296)))
	else
		local v297 = p291 * 100
		if v297 >= 10 then
			local v298 = v297 + 0.5
			return ("%d%%"):format((math.floor(v298)))
		end
		if v297 >= 0.1 then
			return ("%.1f"):format(v297):gsub("%.0$", "") .. "%"
		end
		if v297 <= 0 then
			return "0%"
		end
		local v299 = math.log10(v297)
		local v300 = 1 - math.floor(v299)
		return ("%." .. math.clamp(v300, 1, 10) .. "f"):format(v297):gsub("0+$", ""):gsub("%.$", "") .. "%"
	end
end
return v_u_1
	end
	Factories["PowerPacks"] = function(script, require)
local v_u_1 = require(script.Parent:WaitForChild("LevelConfig"))
local v_u_14 = {
	["Products"] = { 3732087859, 3732087862, 3732087869 },
	["MIN_EXPONENT"] = 6,
	["Exponent"] = function(p2, p3)
		local v4
		if type(p2) == "table" and p2.m ~= nil then
			v4 = p2.m <= 0 and (-1 / 0) or p2.e
		elseif type(p2) == "number" and p2 > 0 then
			local v5 = math.log10(p2) + 1e-9
			v4 = math.floor(v5)
		else
			v4 = (-1 / 0)
		end
		local v6 = v_u_1.RequirementBig(v_u_1.MaxLevel(p3)).e
		local v7 = v_u_14.MIN_EXPONENT
		local v8 = math.min(v4, v6)
		return math.max(v7, v8)
	end,
	["Amount"] = function(p9, p10)
		return {
			["m"] = 1,
			["e"] = nil,
			["e"] = p9 + p10 - 1
		}
	end,
	["TierOf"] = function(p11)
		for v12, v13 in v_u_14.Products do
			if v13 ~= p11 or v13 <= 0 then
				continue
			end
			return v12
		end
		return nil
	end
}
return v_u_14
	end
	Factories["RebirthConfig"] = function(script, require)
local v_u_11 = {
	["BOOST_PER"] = 1,
	["START_POWER"] = {
		["m"] = 0,
		["e"] = 0
	},
	["SkipProducts"] = {
		{
			["minRebirths"] = 0,
			["productId"] = 3732087214
		},
		{
			["minRebirths"] = 10,
			["productId"] = 3732087222
		},
		{
			["minRebirths"] = 30,
			["productId"] = 3732087225
		},
		{
			["minRebirths"] = 50,
			["productId"] = 3732087228
		},
		{
			["minRebirths"] = 70,
			["productId"] = 3732087235
		},
		{
			["minRebirths"] = 90,
			["productId"] = 3732087321
		},
		{
			["minRebirths"] = 110,
			["productId"] = 3732087323
		},
		{
			["minRebirths"] = 130,
			["productId"] = 3732087328
		},
		{
			["minRebirths"] = 150,
			["productId"] = 3732087331
		},
		{
			["minRebirths"] = 200,
			["productId"] = 3732087335
		}
	},
	["GetSkipProduct"] = function(p1)
		local v2 = math.max(0, p1 or 0)
		local v3 = v_u_11.SkipProducts[1]
		for _, v4 in v_u_11.SkipProducts do
			if v4.minRebirths > v2 then
				break
			end
			v3 = v4
		end
		return v3
	end,
	["GetSkipBandByProduct"] = function(p5)
		for v6, v7 in v_u_11.SkipProducts do
			if v7.productId ~= p5 then
				continue
			end
			return v7, v6
		end
		return nil, nil
	end,
	["GetBonus"] = function(p8)
		return v_u_11.BOOST_PER * math.max(0, p8 or 0)
	end,
	["GetBoostPercent"] = function(p9)
		local v10 = v_u_11.GetBonus(p9) * 100 + 0.5
		return math.floor(v10)
	end
}
return v_u_11
	end
	Factories["RewardConfig"] = function(script, require)
local v_u_1 = require(script.Parent:WaitForChild("LevelConfig"))
local v_u_2 = require(game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("BigNumber"))
local v_u_3 = require(script.Parent:WaitForChild("PetConfig"))
local v_u_4 = {
	["SCALE_POWER"] = 0.98,
	["DAILY_GAP"] = 86400,
	["DAILY_GRACE"] = 259200,
	["DAILY_SKIP_PRODUCT"] = 3732660568,
	["DAILY_CLAIM_ALL_PRODUCT"] = 3732660655,
	["DAILY_NOTIFY_MESSAGE_ID"] = "0f04cb36-9d96-8a46-97c1-ce78a5a59c18"
}
local v5 = {}
local v6 = {
	["type"] = "gamepass",
	["key"] = "Luck2x",
	["fallback"] = nil,
	["fallback"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 6,
		["potions"] = { "Luck" }
	}
}
local v7 = {
	["type"] = "gamepass",
	["key"] = "Coins2x",
	["fallback"] = nil,
	["fallback"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 8,
		["potions"] = { "Coins" }
	}
}
__set_list(v5, 1, {{
	["type"] = "coins",
	["throws"] = 2,
	["min"] = 500
}, {
	["type"] = "egg",
	["egg"] = "Shop_DiscoEgg",
	["count"] = 1,
	["name"] = "Disco Egg"
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 1,
	["potions"] = { "Coins" }
}, {
	["type"] = "spins",
	["amount"] = 5
}, {
	["type"] = "pet",
	["name"] = "Mochi"
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 1,
	["potions"] = { "Power" }
}, v6, {
	["type"] = "egg",
	["egg"] = "Shop_DiscoEgg",
	["count"] = 3,
	["name"] = "Disco Eggs"
}, {
	["type"] = "power",
	["share"] = 0.5,
	["min"] = 300
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 3,
	["potions"] = { "Luck" }
}, {
	["type"] = "pet",
	["name"] = "Noodles"
}, {
	["type"] = "spins",
	["amount"] = 10
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 3,
	["potions"] = { "Power" }
}, v7, {
	["type"] = "coins",
	["throws"] = 25,
	["min"] = 10000
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 5,
	["potions"] = { "Coins" }
}})
local v8 = {
	["type"] = "gamepass",
	["key"] = "Power2x",
	["fallback"] = nil,
	["fallback"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 15,
		["potions"] = { "Power" }
	}
}
local v9 = {
	["type"] = "gamepass",
	["key"] = "Training2x",
	["fallback"] = nil,
	["fallback"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 10,
		["potions"] = { "Coins", "Power", "Luck" }
	}
}
__set_list(v5, 17, {{
	["type"] = "egg",
	["egg"] = "Shop_DiscoEgg",
	["count"] = 3,
	["name"] = "Disco Eggs"
}, {
	["type"] = "spins",
	["amount"] = 15
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 5,
	["potions"] = { "Luck" }
}, {
	["type"] = "pet",
	["name"] = "SirFluffington"
}, v8, {
	["type"] = "spins",
	["amount"] = 20
}, {
	["type"] = "egg",
	["egg"] = "Shop_DiscoEgg",
	["count"] = 3,
	["name"] = "Disco Eggs"
}, {
	["type"] = "potion",
	["potions"] = nil,
	["count"] = 3,
	["potions"] = { "Coins", "Power", "Luck" }
}, {
	["type"] = "power",
	["share"] = 2,
	["min"] = 2500
}, {
	["type"] = "pet",
	["name"] = "ProfessorPaws"
}, {
	["type"] = "pet",
	["name"] = "LordFluffamus"
}, v9})
v_u_4.Daily = v5
v_u_4.TIMED_CLAIM_ALL_PRODUCT = 3732660659
v_u_4.Timed = {
	{
		["minutes"] = 3,
		["reward"] = nil,
		["reward"] = {
			["type"] = "coins",
			["throws"] = 1,
			["min"] = 300
		}
	},
	{
		["minutes"] = 7,
		["reward"] = nil,
		["reward"] = {
			["type"] = "power",
			["share"] = 0.1,
			["min"] = 100
		}
	},
	{
		["minutes"] = 11,
		["reward"] = nil,
		["reward"] = {
			["type"] = "spins",
			["amount"] = 1
		}
	},
	{
		["minutes"] = 16,
		["reward"] = nil,
		["reward"] = {
			["type"] = "coins",
			["throws"] = 3,
			["min"] = 800
		}
	},
	{
		["minutes"] = 24,
		["reward"] = nil,
		["reward"] = {
			["type"] = "power",
			["share"] = 0.25,
			["min"] = 250
		}
	},
	{
		["minutes"] = 35,
		["reward"] = nil,
		["reward"] = {
			["type"] = "spins",
			["amount"] = 2
		}
	},
	{
		["minutes"] = 46,
		["reward"] = nil,
		["reward"] = {
			["type"] = "coins",
			["throws"] = 6,
			["min"] = 1500
		}
	},
	{
		["minutes"] = 60,
		["reward"] = nil,
		["reward"] = {
			["type"] = "power",
			["share"] = 0.5,
			["min"] = 500
		}
	},
	{
		["minutes"] = 120,
		["reward"] = nil,
		["reward"] = {
			["type"] = "egg",
			["egg"] = "Shop_DiscoEgg",
			["count"] = 1,
			["name"] = "Disco Egg"
		}
	}
}
v_u_4.FREE_SPIN_MINUTES = 15
v_u_4.SPIN_PRODUCTS = {
	["one"] = 3732660666,
	["ten"] = 3732660670,
	["giftOne"] = 3732660671,
	["giftTen"] = 3732660674
}
local v10 = {}
local v11 = {
	["weight"] = 14.9,
	["title"] = "Power Potion",
	["reward"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 1,
		["potions"] = { "Power" }
	}
}
local v12 = {
	["weight"] = 5,
	["title"] = "All Potions",
	["reward"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 1,
		["potions"] = { "Coins", "Power", "Luck" }
	}
}
local v13 = {
	["weight"] = 15,
	["title"] = "Coin Potion",
	["reward"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 1,
		["potions"] = { "Coins" }
	}
}
__set_list(v10, 1, {{
	["weight"] = 0.1,
	["title"] = "Mr. Gato",
	["reward"] = nil,
	["reward"] = {
		["type"] = "pet",
		["name"] = "MrGato"
	}
}, {
	["weight"] = 30,
	["title"] = nil,
	["reward"] = nil,
	["reward"] = {
		["type"] = "power",
		["share"] = 0.1,
		["min"] = 100
	}
}, v11, v12, v13, {
	["weight"] = 35,
	["title"] = nil,
	["reward"] = nil,
	["reward"] = {
		["type"] = "coins",
		["throws"] = 1,
		["min"] = 300
	}
}})
v_u_4.Spin = v10
local v14 = {}
local v15 = {
	["weight"] = 14.9,
	["title"] = "3 Power Potions",
	["reward"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 3,
		["potions"] = { "Power" }
	}
}
local v16 = {
	["weight"] = 5,
	["title"] = "3x All Potions",
	["reward"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 3,
		["potions"] = { "Coins", "Power", "Luck" }
	}
}
local v17 = {
	["weight"] = 15,
	["title"] = "3 Coin Potions",
	["reward"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 3,
		["potions"] = { "Coins" }
	}
}
__set_list(v14, 1, {{
	["weight"] = 0.1,
	["title"] = "Command Wolf",
	["reward"] = nil,
	["reward"] = {
		["type"] = "pet",
		["name"] = "CommandWolf"
	}
}, {
	["weight"] = 30,
	["title"] = nil,
	["reward"] = nil,
	["reward"] = {
		["type"] = "power",
		["share"] = 0.2,
		["min"] = 200
	}
}, v15, v16, v17, {
	["weight"] = 35,
	["title"] = nil,
	["reward"] = nil,
	["reward"] = {
		["type"] = "coins",
		["throws"] = 2,
		["min"] = 600
	}
}})
v_u_4.AdminSpin = v14
v_u_4.CHEST_COOLDOWN = 43200
v_u_4.Chest = {
	{
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 1,
		["activate"] = true,
		["minutes"] = 15,
		["potions"] = { "Power", "Coins", "Luck" }
	}
}
v_u_4.Group = {
	{
		["type"] = "power",
		["share"] = 0.5,
		["min"] = 5000
	},
	{
		["type"] = "pet",
		["name"] = "Catto"
	}
}
local v18 = {}
local v19 = {
	["code"] = "potions",
	["reward"] = nil,
	["expires"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 3,
		["potions"] = { "Coins", "Power", "Luck" }
	}
}
local v20 = {
	["code"] = "community",
	["reward"] = nil,
	["expires"] = nil,
	["reward"] = {
		["type"] = "potion",
		["potions"] = nil,
		["count"] = 3,
		["potions"] = { "Coins", "Power", "Luck" }
	}
}
__set_list(v18, 1, {{
	["code"] = "release",
	["reward"] = nil,
	["expires"] = nil,
	["reward"] = {
		{
			["type"] = "coins",
			["throws"] = 5,
			["min"] = 2500
		},
		{
			["type"] = "spins",
			["amount"] = 3
		}
	}
}, {
	["code"] = "touchdown",
	["reward"] = nil,
	["expires"] = nil,
	["reward"] = {
		["type"] = "coins",
		["throws"] = 0,
		["min"] = 2500
	}
}, v19, {
	["code"] = "lotsofspins",
	["reward"] = nil,
	["expires"] = nil,
	["reward"] = {
		["type"] = "spins",
		["amount"] = 10
	}
}, v20})
v_u_4.Codes = v18
function v_u_4.Reference(p21)
	return v_u_1.Requirement(v_u_1.MaxLevel(p21))
end
local function v_u_36(p22, p23, p24)
	local v25 = v_u_4.Reference(p24)
	if v25 < (1 / 0) then
		local v26 = p23 or 0
		local v27 = p22 * v25 ^ v_u_4.SCALE_POWER
		local v28
		if v27 < 1000 then
			local v29 = v27 + 0.5
			v28 = math.floor(v29)
		else
			local v30 = math.log10(v27)
			local v31 = 10 ^ (math.floor(v30) - 2)
			local v32 = v27 / v31 + 0.5
			v28 = math.floor(v32) * v31
		end
		return math.max(v26, v28)
	else
		local v33 = v_u_1.RequirementBig(v_u_1.MaxLevel(p24)):pow(v_u_4.SCALE_POWER):mul(p22)
		local v34 = v_u_2.new
		local v35 = v33.m * 100 + 0.5
		return v34(math.floor(v35) / 100, v33.e)
	end
end
function v_u_4.Amount(p37, p38)
	if p37.type == "coins" then
		return v_u_36(p37.throws, p37.min, p38)
	elseif p37.type == "power" then
		return v_u_36(p37.share, p37.min, p38)
	else
		return p37.type ~= "spins" and 0 or p37.amount
	end
end
function v_u_4.List(p39)
	return p39.type and { p39 } or p39
end
v_u_4.BOOST_NAMES = {
	["Power"] = "2x Power",
	["Coins"] = "2x Coins",
	["Luck"] = "2x Luck"
}
v_u_4.POTION_NAMES = {
	["Power"] = "Power Potion",
	["Coins"] = "Coin Potion",
	["Luck"] = "Luck Potion"
}
v_u_4.GAMEPASS_NAMES = {
	["Luck4x"] = "4x Luck",
	["Luck2x"] = "2x Luck",
	["FastHatch"] = "Fast Hatch",
	["Coins2x"] = "2x Coins",
	["Power2x"] = "2x Power",
	["Training2x"] = "2x Training"
}
function v_u_4.Describe(p40, p41, p42)
	if p40.type == "coins" then
		return "+" .. p42(v_u_4.Amount(p40, p41)) .. " Coins"
	end
	if p40.type == "power" then
		return "+" .. p42(v_u_4.Amount(p40, p41)) .. " Power"
	end
	if p40.type == "spins" then
		return ("+%d Spin%s"):format(p40.amount, p40.amount == 1 and "" or "s")
	end
	if p40.type == "boost" then
		return ("%s (%dm)"):format(v_u_4.BOOST_NAMES[p40.boost] or p40.boost, p40.minutes)
	end
	if p40.type == "gamepass" then
		return (v_u_4.GAMEPASS_NAMES[p40.key] or p40.key) .. " Gamepass"
	end
	if p40.type == "pet" then
		return not p40.name and "Pet" or v_u_3.DisplayName(p40.name)
	end
	if p40.type == "egg" then
		return ("%dx %s"):format(p40.count, p40.name or "Egg")
	end
	if p40.type ~= "potion" then
		return "?"
	end
	if p40.activate then
		return #p40.potions > 1 and "All Potions Activated!" or (v_u_4.POTION_NAMES[p40.potions[1]] or p40.potions[1]) .. " Activated!"
	end
	if #p40.potions > 1 then
		return ("+%d of each Potion"):format(p40.count)
	end
	local v43 = v_u_4.POTION_NAMES[p40.potions[1]] or p40.potions[1]
	return ("+%d %s%s"):format(p40.count, v43, p40.count == 1 and "" or "s")
end
return v_u_4
	end
	Factories["ServerPowerConfig"] = function(script, require)
local v_u_1 = {
	["Tiers"] = {
		{
			["multiplier"] = 2,
			["minutes"] = 30,
			["productId"] = 3732171287
		},
		{
			["multiplier"] = 3,
			["minutes"] = 45,
			["productId"] = 3732171291
		},
		{
			["multiplier"] = 4,
			["minutes"] = 60,
			["productId"] = 3732171293
		},
		{
			["multiplier"] = 5,
			["minutes"] = 90,
			["productId"] = 3732171295
		},
		{
			["multiplier"] = 6,
			["minutes"] = 120,
			["productId"] = 3732171303
		},
		{
			["multiplier"] = 8,
			["minutes"] = 150,
			["productId"] = 3732171307
		},
		{
			["multiplier"] = 10,
			["minutes"] = 180,
			["productId"] = 3732171311
		}
	}
}
v_u_1.MAX_TIER = #v_u_1.Tiers
v_u_1.TIER_ATTRIBUTE = "ServerPowerTier"
v_u_1.ENDS_AT_ATTRIBUTE = "ServerPowerEndsAt"
function v_u_1.Get(p2)
	return v_u_1.Tiers[p2]
end
function v_u_1.MultiplierFor(p3)
	if p3 then
		p3 = v_u_1.Tiers[p3]
	end
	return p3 and p3.multiplier or 1
end
function v_u_1.NextTier(p4)
	local v5 = (p4 or 0) + 1
	local v6 = v_u_1.MAX_TIER
	return math.min(v5, v6)
end
function v_u_1.CurrentTier()
	local v7 = workspace
	local v8 = v_u_1.TIER_ATTRIBUTE
	local v9 = tonumber(v7:GetAttribute(v8)) or 0
	local v10 = workspace
	local v11 = v_u_1.ENDS_AT_ATTRIBUTE
	local v12 = tonumber(v10:GetAttribute(v11)) or 0
	return (v9 <= 0 or v12 <= workspace:GetServerTimeNow()) and 0 or v9
end
function v_u_1.SecondsLeft()
	local v13 = workspace
	local v14 = v_u_1.ENDS_AT_ATTRIBUTE
	local v15 = (tonumber(v13:GetAttribute(v14)) or 0) - workspace:GetServerTimeNow()
	return math.max(0, v15)
end
function v_u_1.FormatDuration(p16)
	if p16 < 60 then
		return ("%d minutes"):format(p16)
	else
		local v17 = p16 / 60
		local v18 = math.floor(v17)
		local v19 = p16 % 60
		if v19 == 0 then
			return v18 == 1 and "1 hour" or ("%d hours"):format(v18)
		else
			return ("%dh %dm"):format(v18, v19)
		end
	end
end
function v_u_1.FormatClock(p20)
	local v21 = math.floor(p20)
	local v22 = math.max(0, v21)
	local v23 = v22 / 3600
	local v24 = math.floor(v23)
	local v25 = v22 % 3600 / 60
	local v26 = math.floor(v25)
	local v27 = v22 % 60
	if v24 > 0 then
		return ("%d:%02d:%02d"):format(v24, v26, v27)
	else
		return ("%d:%02d"):format(v26, v27)
	end
end
function v_u_1.TransitionText(p28)
	return ("%dx \226\134\146 %dx"):format(v_u_1.MultiplierFor(p28), v_u_1.MultiplierFor(v_u_1.NextTier(p28)))
end
return v_u_1
	end
	Factories["ShopConfig"] = function(script, require)
local v1 = game:GetService("ReplicatedStorage")
local v2 = require(script.Parent:WaitForChild("GamepassConfig"))
local v_u_3 = require(script.Parent:WaitForChild("WorldConfig"))
local v_u_4 = require(v1:WaitForChild("Packages"):WaitForChild("BigNumber"))
local v_u_19 = {
	["RobuxPets"] = {
		["PrismDragon"] = {
			["pet"] = "RegalLynx",
			["name"] = "Regal Lynx",
			["productId"] = 3732087724,
			["giftId"] = 3732087728
		},
		["FrostfangWolf"] = {
			["pet"] = "FrostfangWolf",
			["name"] = "Frostfang Wolf",
			["productId"] = 3732087732,
			["giftId"] = 3734964551
		}
	},
	["Stock"] = {},
	["OPPets"] = {
		{
			["pet"] = "PocketKitty",
			["productId"] = 3732558629
		},
		{
			["pet"] = "PuddleDuck",
			["productId"] = 3732558710
		},
		{
			["pet"] = "PatchPiglet",
			["productId"] = 3732558719
		},
		{
			["pet"] = "BanditFerret",
			["productId"] = 3732558723
		},
		{
			["pet"] = "ScoutCapybara",
			["productId"] = 3732558726
		},
		{
			["pet"] = "TurboGecko",
			["productId"] = 3732558881
		},
		{
			["pet"] = "PilotPuffin",
			["productId"] = 3732558887
		},
		{
			["pet"] = "GlacierRam",
			["productId"] = 3732558893
		},
		{
			["pet"] = "StormJaguar",
			["productId"] = 3732558896
		},
		{
			["pet"] = "ObsidianGriffin",
			["productId"] = 3732558901
		}
	},
	["NextOPTier"] = function(p5)
		local v6 = (tonumber(p5) or 0) + 1
		local v7 = #v_u_19.OPPets
		return math.min(v6, v7)
	end,
	["ROBUX_ICON"] = "rbxassetid://134253512031713",
	["POTION_SECONDS"] = 240,
	["Potions"] = {
		["Coins"] = {
			["name"] = "Coin Potion",
			["productId"] = 3732171029,
			["giftId"] = 3732171043,
			["adProductId"] = 3737691690
		},
		["Power"] = {
			["name"] = "Power Potion",
			["productId"] = 3732171034,
			["giftId"] = 3732171048,
			["adProductId"] = 3737691723
		},
		["Luck"] = {
			["name"] = "Luck Potion",
			["productId"] = 3732171037,
			["giftId"] = 3732171051,
			["adProductId"] = 3737691755
		}
	},
	["CoinPacks"] = {
		{
			["name"] = "Coin Pack 1",
			["productId"] = 3732171159,
			["giftId"] = 3732171170
		},
		{
			["name"] = "Coin Pack 2",
			["productId"] = 3732171163,
			["giftId"] = 3732171173
		},
		{
			["name"] = "Coin Pack 3",
			["productId"] = 3732171166,
			["giftId"] = 3732171176
		}
	},
	["COIN_PACK_SHARES"] = { 0.0025, 0.05, 0.5 },
	["COIN_PACK_DIVISORS"] = {
		1,
		3,
		5,
		5
	},
	["HomeWorld"] = function(p8)
		local v9 = p8:GetAttribute("WorldsUnlocked")
		local v10 = v_u_3.FIRST
		if type(v9) == "string" then
			for _, v11 in string.split(v9, ",") do
				if not v_u_3.Get(v11) or v_u_3.Index(v11) <= v_u_3.Index(v10) then
					continue
				end
				v10 = v11
			end
		end
		return v10
	end,
	["CoinPackAmount"] = function(p12, p13)
		local v14 = v_u_3.Index(p12)
		local v15 = v_u_19.COIN_PACK_DIVISORS
		local v16 = #v_u_19.COIN_PACK_DIVISORS
		local v17 = v15[math.min(v14, v16)]
		local v18 = (v_u_19.COIN_PACK_SHARES[p13] or 0) / v17
		return v_u_4.from(v_u_3.EndPower(p12)):mul(v18)
	end
}
local v_u_20 = {}
local v_u_21 = {}
for _, v22 in v2.Passes do
	local v23 = {
		["key"] = nil,
		["kind"] = "pass",
		["pass"] = nil,
		["name"] = nil,
		["giftId"] = nil,
		["passId"] = nil,
		["key"] = "pass:" .. v22.key,
		["pass"] = v22.key,
		["name"] = v22.name,
		["giftId"] = v22.giftId or 0,
		["passId"] = v22.id
	}
	v_u_20[v23.key] = v23
	table.insert(v_u_21, v23)
end
local v24 = v2.Bundle
local v25 = {
	["key"] = nil,
	["kind"] = "bundle",
	["name"] = nil,
	["giftId"] = nil,
	["passId"] = nil,
	["key"] = "bundle:" .. v24.key,
	["name"] = v24.name,
	["giftId"] = v24.giftId,
	["passId"] = v24.id
}
v_u_20[v25.key] = v25
table.insert(v_u_21, v25)
for v26, v27 in v_u_19.RobuxPets do
	if v27.giftId == nil then
		continue
	end
	local v28 = {
		["key"] = nil,
		["kind"] = "pet",
		["pet"] = nil,
		["name"] = nil,
		["giftId"] = nil,
		["productId"] = nil,
		["key"] = "pet:" .. v26,
		["pet"] = v27.pet,
		["name"] = v27.name,
		["giftId"] = v27.giftId,
		["productId"] = v27.productId
	}
	v_u_20[v28.key] = v28
	table.insert(v_u_21, v28)
end
for v29, v30 in v_u_19.Potions do
	local v31 = {
		["key"] = nil,
		["kind"] = "potion",
		["potion"] = nil,
		["name"] = nil,
		["giftId"] = nil,
		["productId"] = nil,
		["key"] = "potion:" .. v29,
		["potion"] = v29,
		["name"] = v30.name,
		["giftId"] = v30.giftId,
		["productId"] = v30.productId
	}
	v_u_20[v31.key] = v31
	table.insert(v_u_21, v31)
end
for v32, v33 in v_u_19.CoinPacks do
	local v34 = {
		["key"] = nil,
		["kind"] = "coins",
		["tier"] = nil,
		["name"] = nil,
		["giftId"] = nil,
		["productId"] = nil,
		["key"] = "coins:" .. v32,
		["tier"] = v32,
		["name"] = v33.name,
		["giftId"] = v33.giftId,
		["productId"] = v33.productId
	}
	v_u_20[v34.key] = v34
	table.insert(v_u_21, v34)
end
local v35 = require(script.Parent:WaitForChild("PetConfig"))
for _, v36 in v35.Eggs do
	for _, v37 in v35.RobuxCounts(v36) do
		local v38 = v35.GiftProduct(v36, v37)
		if not v38 then
			continue
		end
		local v39 = {
			["key"] = nil,
			["kind"] = "egg",
			["egg"] = nil,
			["count"] = nil,
			["name"] = nil,
			["giftId"] = nil,
			["productId"] = nil,
			["key"] = ("egg:%s:%d"):format(v36.id, v37),
			["egg"] = v36.id,
			["count"] = v37,
			["name"] = ("%d %s%s"):format(v37, v36.name, v37 == 1 and "" or "s"),
			["giftId"] = v38,
			["productId"] = v35.RobuxProduct(v36, v37)
		}
		v_u_20[v39.key] = v39
		table.insert(v_u_21, v39)
	end
end
for _, v40 in require(script.Parent:WaitForChild("FootballConfig")).Shop() do
	if (v40.giftId or 0) <= 0 then
		continue
	end
	local v41 = {
		["key"] = nil,
		["kind"] = "football",
		["football"] = nil,
		["name"] = nil,
		["giftId"] = nil,
		["productId"] = nil,
		["key"] = "football:" .. v40.id,
		["football"] = v40.id,
		["name"] = v40.name,
		["giftId"] = v40.giftId,
		["productId"] = v40.productId
	}
	v_u_20[v41.key] = v41
	table.insert(v_u_21, v41)
end
function v_u_19.Gift(p42)
	if p42 then
		return v_u_20[p42]
	else
		return nil
	end
end
local v43 = require(script.Parent:WaitForChild("RewardConfig"))
for _, v44 in {
	{
		["amount"] = 1,
		["giftId"] = nil,
		["productId"] = nil,
		["giftId"] = v43.SPIN_PRODUCTS.giftOne,
		["productId"] = v43.SPIN_PRODUCTS.one
	},
	{
		["amount"] = 10,
		["giftId"] = nil,
		["productId"] = nil,
		["giftId"] = v43.SPIN_PRODUCTS.giftTen,
		["productId"] = v43.SPIN_PRODUCTS.ten
	}
} do
	local v45 = {
		["key"] = nil,
		["kind"] = "spins",
		["amount"] = nil,
		["name"] = nil,
		["giftId"] = nil,
		["productId"] = nil,
		["key"] = "spins:" .. v44.amount,
		["amount"] = v44.amount,
		["name"] = ("%d Spin%s"):format(v44.amount, v44.amount == 1 and "" or "s"),
		["giftId"] = v44.giftId or 0,
		["productId"] = v44.productId
	}
	v_u_20[v45.key] = v45
	table.insert(v_u_21, v45)
end
function v_u_19.Gifts()
	return v_u_21
end
function v_u_19.GiftForId(p46)
	if not p46 then
		return nil
	end
	for _, v47 in v_u_21 do
		if v47.giftId ~= p46 and (v47.productId ~= p46 and v47.passId ~= p46) then
			continue
		end
		return v47
	end
	return nil
end
return v_u_19
	end
	Factories["TradeConfig"] = function(script, require)
local v_u_2 = {
	["MIN_REBIRTHS"] = 3,
	["MAX_OFFER"] = 9,
	["REQUEST_TIMEOUT"] = 15,
	["ACCEPT_COUNTDOWN"] = 5,
	["LOG_SIZE"] = 20,
	["Unlocked"] = function(p1)
		return (tonumber(p1) or 0) >= v_u_2.MIN_REBIRTHS
	end,
	["LockedMessage"] = function()
		return ("Reach %d rebirths to unlock trading!"):format(v_u_2.MIN_REBIRTHS)
	end
}
return v_u_2
	end
	Factories["TrainingConfig"] = function(script, require)
local v_u_10 = {
	["Pads"] = {
		["01_Backyard_Rookie"] = {
			["order"] = 1,
			["mult"] = 1
		},
		["02_Desert_Camp"] = {
			["order"] = 2,
			["mult"] = 5
		},
		["03_Frozen_Field"] = {
			["order"] = 3,
			["mult"] = 15
		},
		["04_Urban_Pro"] = {
			["order"] = 4,
			["mult"] = 30
		},
		["05_Sky_Allstar"] = {
			["order"] = 5,
			["mult"] = 40,
			["productId"] = 3732087876,
			["name"] = "Heavenly Training Zone"
		},
		["06_Volcano_Champion"] = {
			["order"] = 6,
			["mult"] = 60,
			["productId"] = 3732087880,
			["name"] = "Volcano Training Zone"
		},
		["07_Cyber_Legend"] = {
			["order"] = 7,
			["mult"] = 100,
			["productId"] = 3732087884,
			["name"] = "Admin Training Zone"
		}
	},
	["WorldFactor"] = {
		["MainZone"] = 1,
		["Space"] = 30,
		["Cyber"] = 900,
		["Frozen"] = 27000,
		["Winter"] = 810000,
		["Gemstone"] = 24300000,
		["Volcano"] = 729000000,
		["Fruit"] = 21870000000
	},
	["MultFor"] = function(p1, p2)
		local v3 = v_u_10.Pads[p1]
		return not v3 and 0 or v3.mult * (v_u_10.WorldFactor[p2 or "MainZone"] or 1)
	end,
	["RebirthsByWorld"] = {
		["MainZone"] = {
			0,
			2,
			4,
			6
		},
		["Space"] = {
			0,
			12,
			15,
			17
		},
		["Cyber"] = {
			0,
			22,
			24,
			26
		},
		["Frozen"] = {
			0,
			30,
			32,
			34
		},
		["Winter"] = {
			0,
			38,
			40,
			42
		},
		["Gemstone"] = {
			0,
			46,
			48,
			50
		},
		["Volcano"] = {
			0,
			53,
			55,
			57
		},
		["Fruit"] = {
			0,
			61,
			63,
			65
		}
	},
	["RequiredRebirths"] = function(p4, p5)
		local v6 = v_u_10.Pads[p4]
		return v6 and v6.productId == nil and ((p5 and v_u_10.RebirthsByWorld[p5] or v_u_10.RebirthsByWorld.MainZone)[v6.order] or 0) or 0
	end,
	["PadForProduct"] = function(p7)
		if p7 <= 0 then
			return nil
		end
		for v8, v9 in v_u_10.Pads do
			if v9.productId ~= p7 then
				continue
			end
			return v8
		end
		return nil
	end,
	["Animations"] = {
		["Idle"] = {
			["id"] = "rbxassetid://128240424791144",
			["looped"] = true
		},
		["Kick"] = {
			["id"] = "rbxassetid://130262754318384",
			["contact"] = 0.42524999999999996,
			["speed"] = 1.3333333333333333
		},
		["Boom"] = {
			["id"] = "rbxassetid://130262754318384",
			["contact"] = 0.42524999999999996,
			["speed"] = 1.3333333333333333
		}
	},
	["Kick"] = {
		["interval"] = 1,
		["firstKick"] = 0.6,
		["flight"] = 0.62,
		["throughAt"] = 0.72,
		["boomChance"] = 0.2
	},
	["PopupTravel"] = 0.8
}
v_u_10.GrantDelay = v_u_10.Animations.Kick.contact + v_u_10.Kick.flight * v_u_10.Kick.throughAt + v_u_10.PopupTravel
function v_u_10.GetSpeed(p11)
	local v12 = p11:GetAttribute("2xTrainingGamepass") == true and 2 or 1
	local v13 = tonumber(p11:GetAttribute("AdminBoost_Training")) or 1
	if v13 > 1 then
		v12 = v12 * v13
	end
	return math.min(v12, 10)
end
return v_u_10
	end
	Factories["WeatherConfig"] = function(script, require)
local v_u_1 = game:GetService("ReplicatedStorage")
local v_u_2 = game:GetService("Workspace")
local v_u_23 = {
	["WEATHER_ATTRIBUTE"] = "Weather",
	["UNTIL_ATTRIBUTE"] = "WeatherUntil",
	["NEXT_ATTRIBUTE"] = "WeatherNextAt",
	["NATURAL_INTERVAL"] = 1800,
	["NATURAL_DURATION"] = 300,
	["NaturalWeights"] = {
		["Rain"] = 25,
		["Snow"] = 25,
		["Storm"] = 25,
		["Sand"] = 25
	},
	["RAIN_FREE_SPIN_CHANCE"] = 0.5,
	["SNOW_BONUS_EGGS"] = 2,
	["STORM_DUPLICATE_CHANCE"] = 0.1,
	["SAND_CHARGE_CAP"] = 500,
	["SAND_MAX_POWER"] = 2.3,
	["GALAXY_OWNER_ODDS_MULT"] = 2,
	["Order"] = {
		"Rain",
		"Snow",
		"Storm",
		"Sand",
		"Galaxy"
	},
	["Types"] = {
		["Rain"] = {
			["displayName"] = "Rain",
			["desc"] = "50% chance to refund your spins!"
		},
		["Snow"] = {
			["displayName"] = "Snow",
			["desc"] = "+2 free eggs per hatch!"
		},
		["Storm"] = {
			["displayName"] = "Storm",
			["desc"] = "10% chance to copy hatched pets!"
		},
		["Sand"] = {
			["displayName"] = "Sandstorm",
			["desc"] = "Charge throws up to 500%!"
		},
		["Galaxy"] = {
			["displayName"] = "Galaxy",
			["desc"] = "Hatch fused pets!"
		}
	},
	["Get"] = function(p3)
		if p3 then
			return v_u_23.Types[p3]
		else
			return nil
		end
	end,
	["IsValid"] = function(p4)
		local v5
		if type(p4) == "string" then
			v5 = v_u_23.Types[p4] ~= nil
		else
			v5 = false
		end
		return v5
	end,
	["SecondsLeft"] = function()
		local v6 = v_u_2:GetAttribute(v_u_23.UNTIL_ATTRIBUTE)
		if type(v6) ~= "number" then
			return 0
		end
		local v7 = v6 - v_u_2:GetServerTimeNow()
		return math.max(0, v7)
	end,
	["Current"] = function()
		local v8 = v_u_2:GetAttribute(v_u_23.WEATHER_ATTRIBUTE)
		if v_u_23.IsValid(v8) and v_u_23.SecondsLeft() > 0 then
			return v8
		else
			return nil
		end
	end,
	["IsActive"] = function(p9)
		return v_u_23.Current() == p9
	end,
	["ChargeCap"] = function()
		return not v_u_23.IsActive("Sand") and 100 or v_u_23.SAND_CHARGE_CAP
	end,
	["ChargeMultiplier"] = function(p10)
		if p10 <= 100 then
			return p10 / 100 * 0.4 + 0.6
		end
		local v11 = (p10 - 100) / (v_u_23.SAND_CHARGE_CAP - 100)
		return 1 + math.clamp(v11, 0, 1) * (v_u_23.SAND_MAX_POWER - 1)
	end,
	["PickNatural"] = function(p12)
		local v13 = 0
		for _, v14 in v_u_23.Order do
			v13 = v13 + (v_u_23.NaturalWeights[v14] or 0)
		end
		local v15 = p12:NextNumber() * v13
		local v16 = "Rain"
		for _, v17 in v_u_23.Order do
			local v18 = v_u_23.NaturalWeights[v17] or 0
			if v18 <= 0 then
				continue
			end
			v15 = v15 - v18
			if v15 < 0 then
				return v17
			end
			v16 = v17
		end
		return v16
	end,
	["Title"] = function(p19)
		local v20 = v_u_23.Get(p19)
		if v20 then
			return v20.displayName .. " weather"
		else
			return tostring(p19)
		end
	end,
	["Assets"] = function()
		return v_u_1:WaitForChild("Weather")
	end,
	["IconImage"] = function(p21)
		local v22 = v_u_23.Assets():FindFirstChild("Icons")
		if v22 then
			v22 = v22:FindFirstChild(p21)
		end
		return not (v22 and (v22:IsA("ImageLabel") or v22:IsA("ImageButton"))) and "" or v22.Image
	end
}
return v_u_23
	end
	Factories["BoostEvents"] = function(script, require)
local v_u_1 = {
	["ENABLED"] = false,
	["COOLDOWN"] = 900,
	["ACTIVE"] = 150
}
v_u_1.CYCLE = v_u_1.COOLDOWN + v_u_1.ACTIVE
v_u_1.MULTIPLIER = 3
v_u_1.ORDER = { "Coins", "Power" }
v_u_1.Attributes = {
	["Coins"] = {
		["active"] = "CoinEventActive",
		["multiplier"] = "CoinEventMultiplier"
	},
	["Power"] = {
		["active"] = "PowerEventActive",
		["multiplier"] = "PowerEventMultiplier"
	}
}
function v_u_1.Info(p2)
	local v3 = p2 % v_u_1.CYCLE
	local v4 = v_u_1.ORDER
	local v5 = p2 / v_u_1.CYCLE
	local v6 = v4[math.floor(v5) % #v_u_1.ORDER + 1]
	return v3 < v_u_1.COOLDOWN and {
		["active"] = false,
		["kind"] = nil,
		["remaining"] = nil,
		["kind"] = v6,
		["remaining"] = v_u_1.COOLDOWN - v3
	} or {
		["active"] = true,
		["kind"] = nil,
		["remaining"] = nil,
		["kind"] = v6,
		["remaining"] = v_u_1.CYCLE - v3
	}
end
return v_u_1
	end

	local loadedModules = {}
	local function loadModule(instance)
		local factory = Factories[instance.Name]
		if not factory then return require(instance) end
		if loadedModules[instance.Name] == nil then
			loadedModules[instance.Name] = factory(instance, loadModule)
		end
		return loadedModules[instance.Name]
	end

	local function capture(folderName, moduleName)
		local ok, result = pcall(function()
			local folder = ReplicatedStorage:WaitForChild(folderName, 10)
			return loadModule(folder:WaitForChild(moduleName, 10))
		end)
		if ok and result then return result end
		warn("[TAF] Failed to load " .. moduleName .. ": " .. tostring(result))
		return {}
	end

	local GameData = {
		AbbreviateNumber = capture("Packages", "AbbreviateNumber"),
		BigNumber = capture("Packages", "BigNumber"),
		CountryData = capture("Packages", "CountryData"),
		Field = capture("Shared", "FieldConfig"),
		World = capture("Shared", "WorldConfig"),
		Footballs = capture("Shared", "FootballConfig"),
		Gamepasses = capture("Shared", "GamepassConfig"),
		Leaderboard = capture("Shared", "LeaderboardConfig"),
		Level = capture("Shared", "LevelConfig"),
		Pets = capture("Shared", "PetConfig"),
		PowerPacks = capture("Shared", "PowerPacks"),
		Rebirth = capture("Shared", "RebirthConfig"),
		Rewards = capture("Shared", "RewardConfig"),
		ServerPower = capture("Shared", "ServerPowerConfig"),
		Shop = capture("Shared", "ShopConfig"),
		Trade = capture("Shared", "TradeConfig"),
		Training = capture("Shared", "TrainingConfig"),
		Weather = capture("Shared", "WeatherConfig"),
		BoostEvents = capture("Shared", "BoostEvents"),
		Constants = {
			GameName = "+1 Throw a Football",
			PlaceId = 87699134909613,
			GameId = 10774449334,
			AfkHopSeconds = 960,
			Codes = {"touchdown", "potions", "lotsofspins"},
			ThrowLinePath = {"FootballField", "ThrowZone", "CautionLine"},
			TrainingFolder = "TrainingPads",
			PedestalFolder = "FootballPedestals",
			Attributes = {
				"Rebirths", "Level", "MaxLevel", "LevelProgress", "TrainingPad", "IsTrainMode", "ShotInFlight",
				"CurrentWorld", "WorldsUnlocked", "WorldLoaded", "FootballsOwned", "EquippedFootball", "Spins",
				"NextFreeSpinAt", "DailyNextAt", "DailyDay", "TimedStart", "TimedBonus", "TimedClaimed", "GroupClaimed",
				"TripleHatchGamepass", "FastHatchGamepass",
			},
		},
		Inferred = {
			LandingDelaySeconds = 4,
		},
		RarityOrder = {},
	}
	for _, rarity in ipairs(GameData.Pets.Rarities or {}) do
		table.insert(GameData.RarityOrder, rarity.name)
	end

	if not (GameData.Training.Pads and GameData.Pets.Eggs and GameData.Footballs.Footballs and GameData.World.WORLDS) then
		Gui:Notify({Title = "+1 Throw a Football", Content = "Game data failed to load. Run this inside the game.", Duration = 8})
		return {Tabs = {}, Unload = function() end}
	end

	local function param(name, kind, values)
		return {name = name, type = kind, values = values}
	end
	local function entry(name, kind, params, minInterval, status)
		return {path = {"Net", name}, kind = kind, params = params, minInterval = minInterval, status = status or "verified"}
	end

	local RemoteSchema = {
		Training_RequestStart = entry("Training_RequestStart", "RemoteEvent", {param("padId", "string")}, 1),
		Training_Cancel = entry("Training_Cancel", "RemoteEvent", {}, 0.5),
		RequestShot = entry("RequestShot", "RemoteFunction", {param("chargePercent", "number")}, 2),
		BallLanded = entry("BallLanded", "RemoteEvent", {param("shotId", "number")}, 1),
		World_Request = entry("World_Request", "RemoteFunction", {param("action", "string", {"enter", "portal"}), param("worldId", "string")}, 1),
		Rebirth_Request = entry("Rebirth_Request", "RemoteFunction", {}, 1),
		Football_Request = entry("Football_Request", "RemoteFunction", {param("action", "string", {"buy", "equip", "teleport"}), param("footballId", "string")}, 0.5),
		Egg_Hatch = entry("Egg_Hatch", "RemoteFunction", {param("eggId", "string"), param("count", "number", {1, 3}), param("autoDelete", "table"), param("isAuto", "boolean")}, 1.6),
		Pets_Request = entry("Pets_Request", "RemoteFunction", {param("action", "string", {"get", "equipBest", "unequipAll", "delete", "fuse"}), param("uuids", "table")}, 0.5),
		Potion_Use = entry("Potion_Use", "RemoteFunction", {param("kind", "string", {"Coins", "Power", "Luck"})}, 1),
		Rewards_Request = entry("Rewards_Request", "RemoteFunction", {param("action", "string", {"daily", "timed", "spin", "group", "code"}), param("argument", "any")}, 1.5),
		Pets_Updated = entry("Pets_Updated", "RemoteEvent", {param("state", "table")}, 0.1),
		Training_Denied = entry("Training_Denied", "RemoteEvent", {}, 0.1, "partially verified"),
	}

	local unloaded = false
	local connections = {}
	local generation = {}
	local running = {}
	local flags = {}
	local toggles = {}
	local lastFire = {}
	local notified = {}
	local cooldowns = {}
	local petState = nil
	local trainUntil = 0
	local state = {
		loopDelay = 1,
		minCharge = 85,
		landingDelay = GameData.Inferred.LandingDelaySeconds,
		trainSeconds = 60,
		pad = "Best Available",
		egg = "Best Affordable",
		hatchCount = "1",
		saveForBall = true,
		minRarity = GameData.RarityOrder[1],
		potions = {},
		world = GameData.World.FIRST,
		destination = "Throw Line",
		movement = "Teleport",
		tweenSpeed = 60,
		arrival = 4,
		moveTimeout = 10,
		pathfinding = false,
		showMarker = true,
		clickMove = false,
		customCode = "",
	}

	local function connect(signal, handler)
		local connection = signal:Connect(handler)
		table.insert(connections, connection)
		return connection
	end

	local function notify(content, duration)
		Gui:Notify({Title = "+1 Throw a Football", Content = content, Duration = duration or 3})
	end

	local function notifyOnce(key, content)
		if notified[key] then return end
		notified[key] = true
		notify(content, 4)
	end

	local function resolve(root, ...)
		local current = root
		for index = 1, select("#", ...) do
			if not current then return nil end
			current = current:FindFirstChild((select(index, ...)))
		end
		return current
	end

	local function getCharacter()
		local character = LocalPlayer.Character
		if not character then return nil end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart or humanoid.Health <= 0 then return nil end
		return character, humanoid, rootPart
	end

	local function fire(remote, ...)
		local arguments = table.pack(...)
		return pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
			end
			remote:FireServer(table.unpack(arguments, 1, arguments.n))
			return true
		end)
	end

	local Remotes = {}
	local netFolder = ReplicatedStorage:WaitForChild("Net", 10)
	local missing = {}
	local foundCount = 0
	for name in pairs(RemoteSchema) do
		local remote = netFolder and netFolder:WaitForChild(name, 3)
		if remote then
			Remotes[name] = remote
			foundCount += 1
		else
			table.insert(missing, name)
		end
	end

	local function call(name, ...)
		local remote = Remotes[name]
		if not remote then
			notifyOnce("missing_" .. name, "Remote missing: " .. name)
			return false, nil
		end
		while os.clock() < (lastFire[name] or 0) + RemoteSchema[name].minInterval do
			task.wait(0.05)
		end
		if unloaded then return false, nil end
		lastFire[name] = os.clock()
		return fire(remote, ...)
	end

	local function setLoop(name, isActive, intervalFn, fn)
		generation[name] = (generation[name] or 0) + 1
		local mine = generation[name]
		task.spawn(function()
			while not unloaded and generation[name] == mine and isActive() do
				local ok, err = pcall(fn)
				if not ok then warn("[TAF] " .. name .. ": " .. tostring(err)) end
				task.wait(math.max(intervalFn(), 0.1) + math.random() * 0.05)
			end
		end)
	end

	local function attribute(name)
		return LocalPlayer:GetAttribute(name)
	end

	local function parseAmount(value)
		if type(value) == "number" then return value end
		local text = tostring(value):gsub("[^%w%.]", "")
		local mantissa, exponent = text:match("^([%d%.]+)e(%d+)$")
		if mantissa then return (tonumber(mantissa) or 0) * 10 ^ tonumber(exponent) end
		local digits, suffix = text:match("^([%d%.]+)(%a*)$")
		if not digits then return 0 end
		local index = table.find(GameData.AbbreviateNumber.SUFFIXES or {""}, suffix) or 1
		return (tonumber(digits) or 0) * 1000 ^ (index - 1)
	end

	local function coins()
		local stats = LocalPlayer:FindFirstChild("leaderstats")
		for _, child in ipairs(stats and stats:GetChildren() or {}) do
			if child.Name:sub(1, 5) == "Coins" then return parseAmount(child.Value) end
		end
		return 0
	end

	local function currentWorld()
		return GameData.World.Current(LocalPlayer)
	end

	local function sortedPads()
		local list = {}
		for id, pad in pairs(GameData.Training.Pads) do
			if not pad.productId then table.insert(list, id) end
		end
		table.sort(list, function(a, b) return GameData.Training.Pads[a].order < GameData.Training.Pads[b].order end)
		return list
	end

	local function padRequirement(id)
		return GameData.Training.RequiredRebirths(id, currentWorld())
	end

	local function targetPad()
		local rebirths = tonumber(attribute("Rebirths")) or 0
		if state.pad ~= "Best Available" then
			if GameData.Training.Pads[state.pad] and rebirths >= padRequirement(state.pad) then return state.pad end
			return nil
		end
		local best = nil
		for _, id in ipairs(sortedPads()) do
			if rebirths >= padRequirement(id) then best = id end
		end
		return best
	end

	local function ownedFootballs()
		return GameData.Footballs.ParseOwned(attribute("FootballsOwned"))
	end

	local function nextFootball()
		local owned = ownedFootballs()
		local world = currentWorld()
		local best = nil
		for _, ball in ipairs(GameData.Footballs.Footballs) do
			if ball.kind == "coin" and not owned[ball.id] and GameData.Footballs.WorldOf(ball) == world then
				if not best or ball.price < best.price then best = ball end
			end
		end
		return best
	end

	local function worldEggs()
		local list = {}
		local world = currentWorld()
		for _, egg in ipairs(GameData.Pets.Eggs) do
			if egg.world == world and GameData.Pets.IsCoinEgg(egg.id) and not egg.hidden and not GameData.Pets.IsRobuxEgg(egg) then
				table.insert(list, egg)
			end
		end
		return list
	end

	local Movement = {tween = nil}

	function Movement.stop()
		if Movement.tween then
			Movement.tween:Cancel()
			Movement.tween:Destroy()
			Movement.tween = nil
		end
		local _, humanoid, rootPart = getCharacter()
		if humanoid then humanoid:MoveTo(rootPart.Position) end
	end

	function Movement.teleport(position)
		local _, _, rootPart = getCharacter()
		if not rootPart then return false end
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.CFrame = CFrame.new(position) * rootPart.CFrame.Rotation
		return true
	end

	function Movement.tweenTo(position, cancelled)
		local _, _, rootPart = getCharacter()
		if not rootPart then return false end
		Movement.stop()
		local duration = (rootPart.Position - position).Magnitude / state.tweenSpeed
		local tween = TweenService:Create(rootPart, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(position) * rootPart.CFrame.Rotation})
		Movement.tween = tween
		tween:Play()
		local finish = os.clock() + duration
		while os.clock() < finish and not cancelled() do
			task.wait(0.05)
		end
		local arrived = not cancelled()
		tween:Cancel()
		tween:Destroy()
		if Movement.tween == tween then Movement.tween = nil end
		return arrived
	end

	function Movement.walk(position, cancelled)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then return false end
		local points = {position}
		if state.pathfinding then
			local path = PathfindingService:CreatePath()
			local ok = pcall(function() path:ComputeAsync(rootPart.Position, position) end)
			if ok and path.Status == Enum.PathStatus.Success then
				points = {}
				for _, waypoint in ipairs(path:GetWaypoints()) do
					table.insert(points, waypoint.Position + Vector3.new(0, rootPart.Size.Y / 2, 0))
				end
			end
		end
		local deadline = os.clock() + state.moveTimeout
		for _, point in ipairs(points) do
			local issued = 0
			while not cancelled() and os.clock() < deadline do
				local offset = point - rootPart.Position
				if Vector3.new(offset.X, 0, offset.Z).Magnitude <= state.arrival then break end
				if os.clock() - issued > 1.5 then
					issued = os.clock()
					humanoid:MoveTo(point)
				end
				task.wait(0.1)
			end
		end
		local offset = position - rootPart.Position
		local arrived = Vector3.new(offset.X, 0, offset.Z).Magnitude <= state.arrival
		if humanoid.Parent then humanoid:MoveTo(rootPart.Position) end
		return arrived
	end

	function Movement.moveTo(position, cancelled)
		if cancelled() then return false end
		if state.movement == "Tween" then return Movement.tweenTo(position, cancelled) end
		if state.movement == "Click To Move" then
			return Movement.walk(position, cancelled) or (not cancelled() and Movement.tweenTo(position, cancelled))
		end
		return Movement.teleport(position)
	end

	local marker = nil
	local function hideMarker()
		if marker then marker.Parent = nil end
	end
	local function showMarker(position)
		if not state.showMarker then return end
		if not marker then
			marker = Instance.new("Part")
			marker.Name = "DestinationMarker"
			marker.Shape = Enum.PartType.Ball
			marker.Size = Vector3.new(1.5, 1.5, 1.5)
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.Material = Enum.Material.Neon
			marker.Color = Color3.fromRGB(6, 182, 212)
		end
		marker.Position = position
		marker.Parent = Workspace
	end

	local queue = {}
	local activeJob = nil
	local origin = nil
	local movementKeys = {"train", "throw", "buyBall", "hatch"}

	local function removeJobs(owner)
		for index = #queue, 1, -1 do
			if queue[index].owner == owner then table.remove(queue, index) end
		end
		if activeJob and activeJob.owner == owner then
			activeJob.stop = true
			activeJob.requeue = false
		end
	end

	local function submit(owner, priority, target, timeout, run, stay)
		local key = owner .. ":" .. tostring(target)
		if owner == "manual" then
			removeJobs("manual")
		else
			if activeJob and activeJob.key == key then return end
			for _, job in ipairs(queue) do
				if job.key == key then return end
			end
		end
		table.insert(queue, {owner = owner, priority = priority, key = key, timeout = timeout, run = run, stay = stay})
		if owner == "manual" and activeJob and activeJob.owner ~= "manual" then
			activeJob.stop = true
			activeJob.requeue = true
		end
	end

	local function anyMovementEnabled()
		for _, key in ipairs(movementKeys) do
			if running[key] then return true end
		end
		return false
	end

	local function processQueue()
		if #queue == 0 or not getCharacter() then return end
		local bestIndex = 1
		for index, job in ipairs(queue) do
			if job.priority > queue[bestIndex].priority then bestIndex = index end
		end
		local job = table.remove(queue, bestIndex)
		if not origin and not job.stay then
			local _, _, rootPart = getCharacter()
			origin = rootPart.Position
		end
		activeJob = job
		job.stop = false
		local deadline = os.clock() + job.timeout
		local function cancelled()
			return unloaded or job.stop or os.clock() > deadline or not getCharacter()
		end
		local ok, err = pcall(job.run, cancelled)
		if not ok then warn("[TAF] Job " .. job.key .. ": " .. tostring(err)) end
		Movement.stop()
		activeJob = nil
		if job.requeue and not unloaded then
			job.requeue = false
			table.insert(queue, job)
		elseif job.stay then
			origin = nil
		end
		if #queue == 0 and origin and not anyMovementEnabled() then
			Movement.teleport(origin)
			origin = nil
		end
	end

	local function standAbove(part)
		local _, humanoid, rootPart = getCharacter()
		if not humanoid then return nil end
		return part.Position + Vector3.new(0, part.Size.Y / 2 + humanoid.HipHeight + rootPart.Size.Y / 2, 0)
	end

	local function stopTraining()
		local pad = attribute("TrainingPad")
		if type(pad) == "string" and pad ~= "" then
			call("Training_Cancel")
			task.wait(0.6)
		end
	end

	local function throwDue()
		if not running.throw then return false end
		if not running.train or not targetPad() then return true end
		return trainUntil > 0 and os.clock() >= trainUntil
	end

	local Actions = {}

	function Actions.train()
		local pad = targetPad()
		if not pad then
			notifyOnce("pad", "No training pad meets your rebirth requirement.")
			return
		end
		if throwDue() then return end
		if attribute("TrainingPad") == pad then
			if trainUntil == 0 then trainUntil = os.clock() + state.trainSeconds end
			return
		end
		submit("train", 40, pad, 30, function(cancelled)
			local plate = resolve(Workspace, GameData.Constants.TrainingFolder, pad, "PassPad", "plate")
			if not plate then
				notifyOnce("plate", "Training pad not found: " .. pad)
				return
			end
			stopTraining()
			local position = standAbove(plate)
			if position and Movement.moveTo(position, cancelled) then
				task.wait(0.3)
				call("Training_RequestStart", pad)
				trainUntil = os.clock() + state.trainSeconds
				task.wait(1)
			end
		end)
	end

	function Actions.throw()
		if not throwDue() or attribute("ShotInFlight") == true then return end
		submit("throw", 50, "line", 45, function(cancelled)
			local line = resolve(Workspace, table.unpack(GameData.Constants.ThrowLinePath))
			if not line then
				notifyOnce("line", "Throw line not found.")
				return
			end
			stopTraining()
			local position = standAbove(line)
			if not position or not Movement.moveTo(position, cancelled) then return end
			task.wait(0.4)
			if cancelled() then return end
			local cap = GameData.Weather.ChargeCap()
			local percent = math.random(state.minCharge, 99)
			local ok, shot = call("RequestShot", percent * cap / 100)
			if not ok or type(shot) ~= "table" or not shot.shotId then return end
			task.wait(state.landingDelay)
			call("BallLanded", shot.shotId)
			trainUntil = 0
			if type(shot.nextWorld) == "string" and not unloaded then
				call("World_Request", "portal")
			end
		end)
	end

	function Actions.rebirth()
		local level = tonumber(attribute("Level"))
		local maxLevel = tonumber(attribute("MaxLevel"))
		if level and maxLevel and level >= maxLevel then
			local ok, result = call("Rebirth_Request")
			if ok and type(result) == "table" and result.ok then notify("Rebirth completed.") end
		end
	end

	function Actions.buyBall()
		local ball = nextFootball()
		if not ball or coins() < ball.price then return end
		submit("buyBall", 70, ball.id, 25, function(cancelled)
			local pedestal = resolve(Workspace, GameData.Constants.PedestalFolder, ball.pedestal)
			stopTraining()
			if pedestal and pedestal:IsA("PVInstance") then
				if not Movement.moveTo(pedestal:GetPivot().Position + Vector3.new(0, 4, 5), cancelled) then return end
				task.wait(0.3)
			end
			if cancelled() or coins() < ball.price then return end
			local ok, result = call("Football_Request", "buy", ball.id)
			if ok and type(result) == "table" and result.ok then notify("Bought " .. ball.name .. ".") end
		end)
	end

	function Actions.equipBall()
		local owned = ownedFootballs()
		local bestId, bestBonus = nil, 0
		for id in pairs(owned) do
			local bonus = GameData.Footballs.Bonus(id, owned)
			if bonus > bestBonus then bestId, bestBonus = id, bonus end
		end
		if bestId and attribute("EquippedFootball") ~= bestId then
			call("Football_Request", "equip", bestId)
		end
	end

	local function hatchCount()
		if state.hatchCount == "3" and attribute("TripleHatchGamepass") == true then return 3 end
		return 1
	end

	local function targetEgg()
		local wallet = coins()
		local count = hatchCount()
		local ball = state.saveForBall and nextFootball() or nil
		local reserve = ball and ball.price or 0
		local best = nil
		for _, egg in ipairs(worldEggs()) do
			local wanted = state.egg == "Best Affordable" or state.egg == egg.id
			if wanted and wallet - egg.price * count >= reserve and (not best or egg.price > best.price) then
				best = egg
			end
		end
		return best
	end

	local function rarityBelowMinimum(rarity)
		local position = table.find(GameData.RarityOrder, rarity)
		local minimum = table.find(GameData.RarityOrder, state.minRarity)
		return position ~= nil and minimum ~= nil and position < minimum
	end

	function Actions.hatch()
		local egg = targetEgg()
		if not egg then return end
		local count = hatchCount()
		if petState and petState.maxPets - #petState.pets < count then
			notifyOnce("space", "Pet storage is full.")
			return
		end
		submit("hatch", 60, egg.id, 25, function(cancelled)
			local holder = GameData.Pets.EggHolder(egg)
			if not holder or not holder:IsA("PVInstance") then
				notifyOnce("egg_" .. egg.id, "Egg not found: " .. egg.name)
				return
			end
			stopTraining()
			if not Movement.moveTo(holder:GetPivot().Position + Vector3.new(0, 3, 7), cancelled) then return end
			task.wait(0.3)
			if cancelled() or coins() < egg.price * count then return end
			local discard = {}
			for _, pet in ipairs(egg.pets) do
				if rarityBelowMinimum(pet.rarity) then table.insert(discard, pet.name) end
			end
			local ok, result = call("Egg_Hatch", egg.id, count, discard, false)
			if ok and type(result) == "table" then
				if result.ok then
					task.wait(attribute("FastHatchGamepass") == true and GameData.Pets.FAST_HATCH_TIME or GameData.Pets.HATCH_TIME)
				elseif result.message then
					notifyOnce("hatch_" .. result.message, result.message)
				end
			end
		end)
	end

	function Actions.equipPets()
		if os.clock() < (cooldowns.equipPets or 0) or not petState or #petState.pets == 0 then return end
		cooldowns.equipPets = os.clock() + 30
		call("Pets_Request", "equipBest")
	end

	function Actions.rewards()
		local now = Workspace:GetServerTimeNow()
		local dailyAt = tonumber(attribute("DailyNextAt"))
		if dailyAt and now >= dailyAt and os.clock() >= (cooldowns.daily or 0) then
			cooldowns.daily = os.clock() + 30
			call("Rewards_Request", "daily")
			return
		end
		local start = tonumber(attribute("TimedStart"))
		if start then
			local claimed = {}
			for index in tostring(attribute("TimedClaimed") or ""):gmatch("%d+") do
				claimed[tonumber(index)] = true
			end
			local elapsed = now - start + (tonumber(attribute("TimedBonus")) or 0)
			for index, reward in ipairs(GameData.Rewards.Timed) do
				if not claimed[index] and elapsed >= reward.minutes * 60 then
					call("Rewards_Request", "timed", index)
					return
				end
			end
		end
		local freeAt = tonumber(attribute("NextFreeSpinAt"))
		if (tonumber(attribute("Spins")) or 0) > 0 or (freeAt and now >= freeAt) then
			if os.clock() >= (cooldowns.spin or 0) then
				cooldowns.spin = os.clock() + 8
				call("Rewards_Request", "spin")
				return
			end
		end
		if attribute("GroupClaimed") ~= true and os.clock() >= (cooldowns.group or 0) then
			cooldowns.group = os.clock() + 600
			call("Rewards_Request", "group")
		end
	end

	function Actions.potions()
		for kind in pairs(state.potions) do
			if (tonumber(attribute("Potions_" .. kind)) or 0) > 0 and os.clock() >= (cooldowns[kind] or 0) then
				cooldowns[kind] = os.clock() + GameData.Shop.POTION_SECONDS
				call("Potion_Use", kind)
				return
			end
		end
	end

	local masterMembers = {train = true, throw = true, rebirth = true, buyBall = true, equipBall = true, hatch = true, equipPets = true, rewards = true}

	local function refreshLoop(key)
		local wanted = flags[key] == true or (flags.master == true and masterMembers[key] == true)
		if wanted and not running[key] then
			running[key] = true
			setLoop(key, function() return running[key] == true end, function() return state.loopDelay end, Actions[key])
		elseif not wanted and running[key] then
			running[key] = false
			generation[key] += 1
			removeJobs(key)
			if key == "train" then
				trainUntil = 0
				task.spawn(stopTraining)
			end
		end
	end

	local tabs = {
		Statistics = Window:CreateTab("Statistics", 4483362458),
		Farm = Window:CreateTab("Auto Farm", 4483362458),
		Progress = Window:CreateTab("Rebirth and Progress", 4483362458),
		Shop = Window:CreateTab("Shop and Eggs", 4483362458),
		Rewards = Window:CreateTab("Rewards", 4483362458),
		Teleport = Window:CreateTab("Teleport", 4483362458),
		Utils = Window:CreateTab("Utils", 4483362458),
	}

	local function automation(tab, key, name, description)
		toggles[key] = tab:CreateToggle({
			Name = name,
			Description = description,
			Flag = "taf_" .. key,
			CurrentValue = false,
			Callback = function(value)
				flags[key] = value
				if key == "master" then
					for member in pairs(masterMembers) do refreshLoop(member) end
				else
					refreshLoop(key)
				end
			end,
		})
	end

	local function slider(tab, field, name, description, range, increment, suffix)
		tab:CreateSlider({
			Name = name,
			Description = description,
			Range = range,
			Increment = increment,
			Suffix = suffix,
			CurrentValue = state[field],
			Flag = "taf_" .. field,
			Callback = function(value) state[field] = value end,
		})
	end

	local function dropdown(tab, field, name, description, options)
		local control = tab:CreateDropdown({
			Name = name,
			Description = description,
			Options = options,
			CurrentOption = state[field],
			Flag = "taf_" .. field,
			Callback = function(value) state[field] = value end,
		})
		local saved = control:State()
		if table.find(options, saved) then state[field] = saved end
	end

	local function button(tab, name, description, interact, callback)
		local busy = false
		tab:CreateButton({
			Name = name,
			Description = description,
			Interact = interact,
			Callback = function()
				if busy then return end
				busy = true
				task.spawn(function()
					local ok, err = pcall(callback)
					if not ok then warn("[TAF] " .. name .. ": " .. tostring(err)) end
					task.wait(0.3)
					busy = false
				end)
			end,
		})
	end

	local function confirm(title, message, action)
		Gui:ConfirmationAction({
			Title = title,
			Message = message,
			ConfirmText = "Confirm",
			CancelText = "Cancel",
			OnConfirm = function() task.spawn(action) end,
		})
	end

	local function paragraph(tab, title)
		local _, _, _, controller = tab:CreateParagraph({Title = title, Content = "No data", NoTranslate = true})
		return controller
	end

	local leaderPanel = paragraph(tabs.Statistics, "Leaderstats")
	local attributePanel = paragraph(tabs.Statistics, "Player Attributes")

	local padOptions = sortedPads()
	table.insert(padOptions, 1, "Best Available")

	tabs.Farm:CreateSection({Name = "Automation", Description = "Master and farming loops"})
	automation(tabs.Farm, "master", "Auto Progress", "Train, throw, buy, hatch, rebirth and claim in order")
	automation(tabs.Farm, "train", "Auto Train", "Train on the selected pad")
	automation(tabs.Farm, "throw", "Auto Throw", "Throw from the line and collect the payout")
	dropdown(tabs.Farm, "pad", "Training Pad", "Pad used by Auto Train", padOptions)
	slider(tabs.Farm, "trainSeconds", "Train Time", "Training time between throws when both loops run", {10, 600}, 10, "s")
	slider(tabs.Farm, "minCharge", "Minimum Charge", "Lowest random throw charge", {50, 99}, 1, "%")
	slider(tabs.Farm, "landingDelay", "Landing Delay", "Wait before reporting the landing, raise if payouts fail", {3, 10}, 0.5, "s")
	slider(tabs.Farm, "loopDelay", "Loop Delay", "Delay between automation checks", {0.5, 10}, 0.5, "s")

	tabs.Progress:CreateSection({Name = "Rebirth", Description = "Rebirth when your level is maxed"})
	automation(tabs.Progress, "rebirth", "Auto Rebirth", "Rebirth as soon as Level reaches MaxLevel")
	button(tabs.Progress, "Rebirth Now", "Rebirth once if the requirement is met", "Rebirth", function()
		if (tonumber(attribute("Level")) or 0) < (tonumber(attribute("MaxLevel")) or math.huge) then
			notify("Your level is not maxed yet.")
			return
		end
		confirm("Rebirth", "Rebirth now?", Actions.rebirth)
	end)
	local goalPanel = paragraph(tabs.Progress, "Next Goal")

	tabs.Shop:CreateSection({Name = "Footballs", Description = "Buy and equip footballs"})
	automation(tabs.Shop, "buyBall", "Auto Buy Football", "Buy the next affordable football in your world")
	automation(tabs.Shop, "equipBall", "Auto Equip Best Football", "Keep the strongest owned football equipped")

	tabs.Shop:CreateSection({Name = "Eggs", Description = "Hatch eggs and manage pets"})
	local eggOptions = {"Best Affordable"}
	for _, egg in ipairs(GameData.Pets.Eggs) do
		if GameData.Pets.IsCoinEgg(egg.id) and egg.world and not egg.hidden then table.insert(eggOptions, egg.id) end
	end
	automation(tabs.Shop, "hatch", "Auto Hatch", "Hatch the selected egg in your current world")
	dropdown(tabs.Shop, "egg", "Egg", "Egg used by Auto Hatch", eggOptions)
	dropdown(tabs.Shop, "hatchCount", "Hatch Amount", "3 requires the Triple Hatch gamepass", {"1", "3"})
	dropdown(tabs.Shop, "minRarity", "Minimum Rarity", "Hatched or deleted pets below this rarity are discarded", GameData.RarityOrder)
	local savedReserve = tabs.Shop:CreateToggle({
		Name = "Save For Next Football",
		Description = "Hatch only with coins above the next football price",
		Flag = "taf_saveForBall",
		CurrentValue = true,
		Callback = function(value) state.saveForBall = value end,
	})
	state.saveForBall = savedReserve:State()
	automation(tabs.Shop, "equipPets", "Auto Equip Best Pets", "Equip your best pets every 30 seconds")
	button(tabs.Shop, "Unequip All Pets", "Remove every equipped pet", "Unequip", function()
		call("Pets_Request", "unequipAll")
	end)
	button(tabs.Shop, "Delete Low Pets", "Delete unlocked, unequipped pets below Minimum Rarity", "Delete", function()
		local uuids = {}
		for _, pet in ipairs(petState and petState.pets or {}) do
			local info = GameData.Pets.GetPet(pet.id)
			if info and not pet.equipped and not pet.locked and not pet.trading and rarityBelowMinimum(info.rarity) then
				table.insert(uuids, pet.uuid)
			end
		end
		if #uuids == 0 then
			notify("No pets match the filter.")
			return
		end
		confirm("Delete Pets", "Delete " .. #uuids .. " pets permanently?", function()
			call("Pets_Request", "delete", uuids)
		end)
	end)
	button(tabs.Shop, "Fuse Golden Pet", "Use 5 identical normal pets for a full golden chance", "Fuse", function()
		local groups = {}
		for _, pet in ipairs(petState and petState.pets or {}) do
			if not pet.variant and not pet.equipped and not pet.locked and not pet.trading and GameData.Pets.GetPet(pet.id) then
				groups[pet.id] = groups[pet.id] or {}
				table.insert(groups[pet.id], pet.uuid)
				if #groups[pet.id] == GameData.Pets.FUSION_MAX_INPUT then
					local chosen, id = groups[pet.id], pet.id
					confirm("Fuse Pets", "Fuse 5 " .. id .. " pets?", function()
						call("Pets_Request", "fuse", chosen)
					end)
					return
				end
			end
		end
		notify("You need 5 identical unequipped, unlocked pets.")
	end)

	tabs.Shop:CreateSection({Name = "Potions", Description = "Use owned potions"})
	local potionControl = tabs.Shop:CreateDropdown({
		Name = "Potion Types",
		Description = "Potions used by Auto Potions",
		Options = {"Coins", "Power", "Luck"},
		MultipleOptions = true,
		Flag = "taf_potionTypes",
		Callback = function(value) state.potions = value end,
	})
	state.potions = potionControl:State()
	automation(tabs.Shop, "potions", "Auto Potions", "Use the selected potions when their timer ends")

	tabs.Rewards:CreateSection({Name = "Claims", Description = "Daily, timed, spin and group rewards"})
	automation(tabs.Rewards, "rewards", "Auto Claim Rewards", "Claim every ready reward")
	button(tabs.Rewards, "Redeem All Codes", "Redeem the codes listed by the game page", "Redeem", function()
		for _, code in ipairs(GameData.Constants.Codes) do
			call("Rewards_Request", "code", code)
		end
		notify("Codes submitted.")
	end)
	local codeInput = tabs.Rewards:CreateInput({
		Name = "Custom Code",
		Description = "Code to redeem",
		PlaceholderText = "Enter code",
		CurrentValue = "",
		Flag = "taf_customCode",
		Callback = function(value) state.customCode = value end,
	})
	state.customCode = codeInput:Get()
	button(tabs.Rewards, "Redeem Custom Code", "Submit the typed code", "Redeem", function()
		if state.customCode ~= "" then call("Rewards_Request", "code", state.customCode) end
	end)

	local worldOptions = {}
	for _, world in ipairs(GameData.World.WORLDS) do
		table.insert(worldOptions, world.id)
	end
	local destinations = {"Throw Line"}
	for _, id in ipairs(sortedPads()) do
		table.insert(destinations, id)
	end

	tabs.Teleport:CreateSection({Name = "Worlds", Description = "Travel to unlocked worlds"})
	dropdown(tabs.Teleport, "world", "World", "World to travel to", worldOptions)
	button(tabs.Teleport, "Travel To World", "Enter the selected world if unlocked", "Travel", function()
		if not GameData.World.IsUnlocked(LocalPlayer, state.world) then
			notify("World is locked: " .. state.world)
			return
		end
		call("World_Request", "enter", state.world)
	end)

	tabs.Teleport:CreateSection({Name = "Movement", Description = "Movement method and destinations"})
	dropdown(tabs.Teleport, "movement", "Movement Method", "How your character travels", {"Teleport", "Tween", "Click To Move"})
	dropdown(tabs.Teleport, "destination", "Destination", "Target for Move To Selected", destinations)
	button(tabs.Teleport, "Move To Selected", "Move to the chosen destination", "Move", function()
		local part
		if state.destination == "Throw Line" then
			part = resolve(Workspace, table.unpack(GameData.Constants.ThrowLinePath))
		else
			part = resolve(Workspace, GameData.Constants.TrainingFolder, state.destination, "PassPad", "plate")
		end
		local position = part and standAbove(part)
		if not position then
			notify("Destination not available.")
			return
		end
		submit("manual", 100, state.destination, 30, function(cancelled)
			showMarker(position)
			Movement.moveTo(position, cancelled)
			hideMarker()
		end, true)
	end)
	button(tabs.Teleport, "Cancel Movement", "Cancel the manual movement", "Cancel", function()
		removeJobs("manual")
		hideMarker()
	end)
	toggles.clickMove = tabs.Teleport:CreateToggle({
		Name = "Click Destination",
		Description = "Click or tap the ground to move there",
		Flag = "taf_clickMove",
		CurrentValue = false,
		Callback = function(value)
			state.clickMove = value
			if not value then
				removeJobs("manual")
				hideMarker()
			end
		end,
	})
	local markerToggle = tabs.Teleport:CreateToggle({
		Name = "Show Destination Marker",
		Description = "Show where you are heading",
		Flag = "taf_showMarker",
		CurrentValue = true,
		Callback = function(value)
			state.showMarker = value
			if not value then hideMarker() end
		end,
	})
	state.showMarker = markerToggle:State()
	local pathToggle = tabs.Teleport:CreateToggle({
		Name = "Use Pathfinding",
		Description = "Walk around obstacles with Click To Move",
		Flag = "taf_pathfinding",
		CurrentValue = false,
		Callback = function(value) state.pathfinding = value end,
	})
	state.pathfinding = pathToggle:State()
	slider(tabs.Teleport, "tweenSpeed", "Tween Speed", "Studs per second", {16, 200}, 4, " studs/s")
	slider(tabs.Teleport, "arrival", "Arrival Distance", "Distance that counts as arrived", {2, 12}, 1, " studs")
	slider(tabs.Teleport, "moveTimeout", "Move Timeout", "Walking time limit", {3, 30}, 1, "s")

	automation(tabs.Utils, "antiAfk", "Anti AFK", "Send periodic input to avoid idle kicks and server hops")
	button(tabs.Utils, "Stop All Automation", "Turn off every automation", "Stop", function()
		for _, control in pairs(toggles) do
			control:Set(false)
		end
		table.clear(queue)
		if activeJob then
			activeJob.stop = true
			activeJob.requeue = false
		end
		hideMarker()
		notify("All automation stopped.")
	end)

	local function sendInput()
		pcall(function()
			local virtualUser = game:GetService("VirtualUser")
			virtualUser:CaptureController()
			virtualUser:ClickButton2(Vector2.new())
		end)
	end
	Actions.antiAfk = function()
		if os.clock() < (cooldowns.antiAfk or 0) then return end
		cooldowns.antiAfk = os.clock() + 120
		sendInput()
	end
	connect(LocalPlayer.Idled, function()
		if flags.antiAfk then sendInput() end
	end)

	connect(UserInputService.InputBegan, function(input, gameProcessed)
		if not state.clickMove or gameProcessed then return end
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		if not isMouse and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local camera = Workspace.CurrentCamera
		local character, humanoid, rootPart = getCharacter()
		if not camera or not character then return end
		local ray
		if isMouse then
			local pointer = UserInputService:GetMouseLocation()
			ray = camera:ViewportPointToRay(pointer.X, pointer.Y)
		else
			ray = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {character}
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if not hit or hit.Position.Y <= Workspace.FallenPartsDestroyHeight then
			if os.clock() >= (cooldowns.click or 0) then
				cooldowns.click = os.clock() + 4
				notify("No valid destination")
			end
			return
		end
		local position = hit.Position + Vector3.new(0, humanoid.HipHeight + rootPart.Size.Y / 2, 0)
		showMarker(position)
		submit("manual", 100, "click", 30, function(cancelled)
			Movement.moveTo(position, cancelled)
			hideMarker()
		end, true)
	end)

	if Remotes.Pets_Updated then
		connect(Remotes.Pets_Updated.OnClientEvent, function(payload)
			if type(payload) == "table" and type(payload.pets) == "table" then petState = payload end
		end)
	end
	if Remotes.Training_Denied then
		connect(Remotes.Training_Denied.OnClientEvent, function()
			if running.train then notifyOnce("denied", "The server denied training on this pad.") end
		end)
	end
	task.spawn(function()
		local ok, result = call("Pets_Request", "get")
		if ok and type(result) == "table" and type(result.pets) == "table" then petState = result end
	end)

	local dirty = true
	local statFolder = nil
	local statConnections = {}

	local function watchStats(folder)
		if folder == statFolder then return end
		statFolder = folder
		for _, connection in ipairs(statConnections) do connection:Disconnect() end
		table.clear(statConnections)
		local function watch(child)
			local ok, signal = pcall(function() return child.Changed end)
			if ok then
				table.insert(statConnections, connect(signal, function() dirty = true end))
			end
		end
		for _, child in ipairs(folder:GetChildren()) do watch(child) end
		table.insert(statConnections, connect(folder.ChildAdded, function(child)
			watch(child)
			dirty = true
		end))
		table.insert(statConnections, connect(folder.ChildRemoved, function() dirty = true end))
		dirty = true
	end

	local function commas(value)
		if type(value) ~= "number" then
			local kind = typeof(value)
			if kind == "Instance" or kind == "table" then return kind end
			return tostring(value)
		end
		local text = tostring(value)
		local sign, whole, rest = text:match("^(%-?)(%d+)(.*)$")
		if not whole or rest:find("e") then return text end
		whole = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
		return sign .. whole .. rest
	end

	local function lines(list)
		table.sort(list)
		return #list > 0 and table.concat(list, "\n") or "No data"
	end

	local function goalText()
		local list = {}
		local level = tonumber(attribute("Level"))
		local maxLevel = tonumber(attribute("MaxLevel"))
		if level and maxLevel then
			table.insert(list, "Rebirth Level: " .. level .. " / " .. maxLevel)
			table.insert(list, "Levels Remaining: " .. math.max(0, maxLevel - level))
		end
		local ball = nextFootball()
		if ball then
			table.insert(list, "Next Football: " .. ball.name)
			table.insert(list, "Football Price: " .. commas(ball.price))
			table.insert(list, "Coins Remaining: " .. commas(math.max(0, math.floor(ball.price - coins()))))
		end
		local rebirths = tonumber(attribute("Rebirths")) or 0
		for _, id in ipairs(sortedPads()) do
			local required = padRequirement(id)
			if rebirths < required then
				table.insert(list, "Next Pad: " .. id)
				table.insert(list, "Rebirths: " .. rebirths .. " / " .. required)
				break
			end
		end
		local nextWorld = GameData.World.Next(currentWorld())
		if nextWorld then
			table.insert(list, "Next World: " .. nextWorld.name)
			table.insert(list, "World Unlocked: " .. tostring(GameData.World.IsUnlocked(LocalPlayer, nextWorld.id)))
		end
		return #list > 0 and table.concat(list, "\n") or "No data"
	end

	connect(LocalPlayer.AttributeChanged, function() dirty = true end)
	connect(LocalPlayer.ChildAdded, function(child)
		if child.Name == "leaderstats" then watchStats(child) end
	end)
	task.spawn(function()
		local folder = LocalPlayer:WaitForChild("leaderstats", 10)
		if folder and not unloaded then watchStats(folder) end
	end)

	setLoop("StatisticsRefresh", function() return true end, function() return 0.75 end, function()
		if not dirty then return end
		dirty = false
		local stats = {}
		for _, child in ipairs(statFolder and statFolder:GetChildren() or {}) do
			if child:IsA("ValueBase") then
				table.insert(stats, child.Name .. ": " .. commas(child.Value))
			end
		end
		leaderPanel:SetContent(lines(stats))
		local attributes = {}
		for name, value in pairs(LocalPlayer:GetAttributes()) do
			table.insert(attributes, name .. ": " .. commas(value))
		end
		attributePanel:SetContent(lines(attributes))
		goalPanel:SetContent(goalText())
	end)

	setLoop("MovementScheduler", function() return true end, function() return 0.1 end, processQueue)

	local summary = "Remotes found: " .. foundCount .. ", missing: " .. #missing
	if #missing > 0 then
		summary = summary .. " (" .. table.concat(missing, ", ", 1, math.min(3, #missing)) .. ")"
	end
	notify(summary, 5)

	local function unload()
		if unloaded then return end
		unloaded = true
		for key in pairs(generation) do generation[key] += 1 end
		table.clear(queue)
		if activeJob then activeJob.stop = true end
		for _, connection in ipairs(connections) do connection:Disconnect() end
		table.clear(connections)
		Movement.stop()
		if marker then marker:Destroy() end
	end

	return {Tabs = tabs, Unload = unload}
end

return Framework