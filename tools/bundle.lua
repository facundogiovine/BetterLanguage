-- Build Data files from harvest
-- usage: lua tools/bundle.lua <SavedVariables file> <questie_quests.lua>
local savedPath, questiePath = arg[1], arg[2]
dofile(savedPath)
local db = BetterLanguageDB
local questie = dofile(questiePath)

local function SortedKeys(t)
	local keys = {}
	for k in pairs(t) do keys[#keys + 1] = k end
	table.sort(keys, function(a, b)
		if type(a) == type(b) then return a < b end
		return type(a) == "number"
	end)
	return keys
end

local function Value(v)
	if type(v) == "string" then return ("%q"):format(v):gsub("\\\n", "\\n") end
	if type(v) == "number" then return tostring(v) end
	local parts = {}
	for _, item in ipairs(v) do parts[#parts + 1] = Value(item) end
	return "{ " .. table.concat(parts, ", ") .. " }"
end

local function Key(k)
	if type(k) == "number" then return "[" .. k .. "]" end
	return "[" .. ("%q"):format(k) .. "]"
end

local function Write(path, field, t)
	local f = assert(io.open(path, "wb"))
	f:write("local _, ns = ...\n\n")
	f:write("ns.BUILTIN = ns.BUILTIN or {}\n")
	f:write("ns.BUILTIN." .. field .. " = {\n")
	local n = 0
	for _, k in ipairs(SortedKeys(t)) do
		f:write("\t", Key(k), " = ", Value(t[k]), ",\n")
		n = n + 1
	end
	f:write("}\n")
	f:close()
	print(("%s: %d entries"):format(path, n))
end

-- Server names win over Questie
local quests, filled = {}, 0
for id, name in pairs(db.quests) do quests[id] = name end
for id, name in pairs(questie) do
	if not quests[id] then
		quests[id] = name
		filled = filled + 1
	end
end
print(("quests filled from QuestieDB: %d"):format(filled))

local dir = "BetterLanguage/Data/"
Write(dir .. "Items.lua", "items", db.items)
Write(dir .. "ItemLines.lua", "itemLines", db.itemLines)
Write(dir .. "Quests.lua", "quests", quests)
Write(dir .. "Spells.lua", "spells", db.spells)
Write(dir .. "Strings.lua", "strings", db.strings)

local f = assert(io.open(dir .. "Build.lua", "wb"))
f:write("local _, ns = ...\n\nns.BUILTIN = ns.BUILTIN or {}\nns.BUILTIN.build = ", ("%q"):format(db.build or ""), "\n")
f:close()
print("build " .. tostring(db.build))
