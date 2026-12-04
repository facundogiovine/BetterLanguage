local _, ns = ...

local RACES = {
	[1] = "Human", [2] = "Orc", [3] = "Dwarf", [4] = "Night Elf", [5] = "Undead", [6] = "Tauren",
	[7] = "Gnome", [8] = "Troll", [9] = "Goblin", [10] = "Blood Elf", [11] = "Draenei",
}

local CLASSES = {
	WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
	SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid", DEATHKNIGHT = "Death Knight",
}

local TAG_GLOBALS = { n = "WHO_TAG_NAME", z = "WHO_TAG_ZONE", r = "WHO_TAG_RACE", c = "WHO_TAG_CLASS", g = "WHO_TAG_GUILD" }

local toSpanish = { r = {}, c = {}, z = {} }
local raceOrClassToEnglish, zoneToEnglish = {}, {}

local function Feminine(name)
	return (name:gsub("o(%f[%s%z])", "a%1"))
end

local function AddRace(english, spanish)
	toSpanish.r[english:lower()] = spanish
	raceOrClassToEnglish[spanish] = english
	raceOrClassToEnglish[Feminine(spanish)] = english
end

local function BuildNames()
	if C_CreatureInfo and C_CreatureInfo.GetRaceInfo then
		for id, english in pairs(RACES) do
			local info = C_CreatureInfo.GetRaceInfo(id)
			if info and info.raceName then AddRace(english, info.raceName) end
		end
	end
	for token, english in pairs(CLASSES) do
		local male = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token]
		local female = LOCALIZED_CLASS_NAMES_FEMALE and LOCALIZED_CLASS_NAMES_FEMALE[token]
		if male then
			toSpanish.c[english:lower()] = male
			raceOrClassToEnglish[male] = english
		end
		if female then raceOrClassToEnglish[female] = english end
	end
	local zones = ns.BUILTIN and ns.BUILTIN.zones or {}
	if C_Map and C_Map.GetAreaInfo then
		for id, english in pairs(zones) do
			local spanish = C_Map.GetAreaInfo(id)
			if spanish and spanish ~= "" then
				local key = english:lower()
				if not toSpanish.z[key] then toSpanish.z[key] = spanish end
				if not zoneToEnglish[spanish] then zoneToEnglish[spanish] = english end
			end
		end
	end
end

local function ToSpanish(value, kind)
	local key = value:lower()
	if kind then return toSpanish[kind] and toSpanish[kind][key] end
	return toSpanish.r[key] or toSpanish.c[key] or toSpanish.z[key]
end

local function RaceOrClass(name) return raceOrClassToEnglish[name] end
local function Zone(name) return zoneToEnglish[name] end
local function AnyToEnglish(name) return raceOrClassToEnglish[name] or zoneToEnglish[name] end

ns.WhoNameToEnglish = AnyToEnglish

ns.OnDisplay(function()
	BuildNames()

	local tags = {}
	for letter, global in pairs(TAG_GLOBALS) do tags[letter] = _G[global] or (letter .. "-") end

	local function Translate(filter)
		if not ns.db.enabled or type(filter) ~= "string" then return filter end
		return ns.TranslateWhoQuery(filter, tags, ToSpanish)
	end

	if C_FriendList and C_FriendList.SendWho then
		local send = C_FriendList.SendWho
		C_FriendList.SendWho = function(filter, ...) return send(Translate(filter), ...) end
	elseif SendWho then
		local send = SendWho
		SendWho = function(filter, ...) return send(Translate(filter), ...) end
	end

	ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(_, _, msg, ...)
		if not ns.db.enabled then return false end
		local translated = ns.TranslateWhoLine(msg, RaceOrClass, Zone)
		if translated ~= msg then return false, translated, ... end
		return false
	end)
end)
