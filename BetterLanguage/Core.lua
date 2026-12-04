local addonName, ns = ...

ns.mode = GetLocale() == "enUS" and "harvest" or "display"
ns.slash = {}

local displayQueue = {}

function ns.Print(msg)
	print("|cff66ccffBetterLanguage:|r " .. msg)
end

function ns.OnDisplay(fn)
	table.insert(displayQueue, fn)
end

-- Harvest first, then built-in
local function Lookup(field, id)
	if not id or not ns.db or not ns.db.enabled then return nil end
	local builtin = ns.BUILTIN and ns.BUILTIN[field]
	return ns.db[field][id] or (builtin and builtin[id])
end

function ns.ItemName(id) return Lookup("items", id) end
function ns.QuestName(id) return Lookup("quests", id) end
function ns.SpellName(id) return Lookup("spells", id) end
function ns.ItemLines(id) return Lookup("itemLines", id) end

function ns.EnglishStrings()
	if next(ns.db.strings) then return ns.db.strings end
	return ns.BUILTIN and ns.BUILTIN.strings or {}
end

-- Build of the data in use
function ns.DataBuild()
	return ns.db.build or (ns.BUILTIN and ns.BUILTIN.build)
end

-- IDs known in either source
function ns.AllIDs(field)
	local ids = {}
	for id in pairs(ns.db[field]) do ids[id] = true end
	for id in pairs(ns.BUILTIN and ns.BUILTIN[field] or {}) do ids[id] = true end
	return ids
end

-- Spell name from client data
function ns.ClientSpellName(id)
	if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
	if GetSpellInfo then return (GetSpellInfo(id)) end
end

function ns.CurrentBuild()
	return select(2, GetBuildInfo())
end

-- Fill missing keys, keep data
local function InitDB()
	BetterLanguageDB = BetterLanguageDB or {}
	local db = BetterLanguageDB
	db.items = db.items or {}
	db.itemLines = db.itemLines or {}
	db.quests = db.quests or {}
	db.spells = db.spells or {}
	db.strings = db.strings or {}
	db.cursor = db.cursor or { item = 0, quest = 0 }
	if db.enabled == nil then db.enabled = true end
	ns.db = db
end

local function Count(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end

ns.slash[""] = function()
	local db = ns.db
	ns.Print(("mode %s, display %s, %d items, %d quests, %d spells"):format(
		ns.mode, db.enabled and "on" or "off",
		Count(ns.AllIDs("items")), Count(ns.AllIDs("quests")), Count(ns.AllIDs("spells"))))
	if ns.DataBuild() ~= ns.CurrentBuild() then
		ns.Print("English data is from another game build. New things may stay untranslated; set text to English and run /bl harvest.")
	end
end

ns.slash["on"] = function()
	ns.db.enabled = true
	ns.Print("display on")
end

ns.slash["off"] = function()
	ns.db.enabled = false
	ns.Print("display off")
end

ns.slash["harvest"] = function()
	ns.Print("set the game text to English first, then /bl harvest.")
end

-- Title and ID per log entry
function ns.QuestLogEntries()
	local out = {}
	if C_QuestLog and C_QuestLog.GetInfo then
		for i = 1, C_QuestLog.GetNumQuestLogEntries() do
			local info = C_QuestLog.GetInfo(i)
			if info and not info.isHeader and info.questID and info.questID > 0 then
				table.insert(out, { title = info.title, id = info.questID })
			end
		end
	elseif GetQuestLogTitle then
		for i = 1, GetNumQuestLogEntries() do
			local title, _, _, isHeader, _, _, _, questID = GetQuestLogTitle(i)
			if not isHeader and questID and questID > 0 then
				table.insert(out, { title = title, id = questID })
			end
		end
	end
	return out
end

-- Spanish name to ID
local itemIndex, questIndex, spellIndex = {}, {}, {}

function ns.SpanishItemToID(name)
	return name and itemIndex[name]
end

function ns.SpanishSpellToID(name)
	return name and spellIndex[name]
end

function ns.SpellFromSpanish(name)
	return ns.SpellName(ns.SpanishSpellToID(name))
end

-- English text for spell links
function ns.SpellLink(kind, id, shown)
	if kind == "talent" then return ns.SpellFromSpanish(shown) end
	local english = ns.SpellName(id)
	local spanish = ns.ClientSpellName(id)
	if not english or not spanish then return nil end
	return ns.TranslateProfessionText(shown, spanish, english, ns.SpellFromSpanish)
end

function ns.SpanishQuestToID(name)
	return name and questIndex[name]
end

function ns.RememberItem(id)
	local name = id and C_Item.GetItemNameByID(id)
	if name then itemIndex[name] = id end
end

function ns.RememberQuest(name, id)
	if name and id and id > 0 then questIndex[name] = id end
end

local function QuestTitle(id)
	if not C_QuestLog then return nil end
	if C_QuestLog.GetTitleForQuestID then return C_QuestLog.GetTitleForQuestID(id) end
	if C_QuestLog.GetQuestInfo then return C_QuestLog.GetQuestInfo(id) end
end

-- Build indexes a bit per frame
ns.OnDisplay(function()
	local ids = {}
	for id in pairs(ns.AllIDs("items")) do table.insert(ids, { "item", id }) end
	for id in pairs(ns.AllIDs("quests")) do table.insert(ids, { "quest", id }) end
	for id in pairs(ns.AllIDs("spells")) do table.insert(ids, { "spell", id }) end
	local i = 1
	local builder = CreateFrame("Frame")
	builder:SetScript("OnUpdate", function(self)
		for _ = 1, 2000 do
			local entry = ids[i]
			if not entry then
				self:SetScript("OnUpdate", nil)
				return
			end
			i = i + 1
			if entry[1] == "item" then
				local name = C_Item.GetItemNameByID(entry[2])
				if name then itemIndex[name] = entry[2] end
			elseif entry[1] == "spell" then
				local name = ns.ClientSpellName(entry[2])
				if name and not spellIndex[name] then spellIndex[name] = entry[2] end
			else
				local title = QuestTitle(entry[2])
				if title then questIndex[title] = entry[2] end
			end
		end
	end)
end)

SLASH_BETTERLANGUAGE1 = "/bl"
SlashCmdList["BETTERLANGUAGE"] = function(input)
	local sub, rest = (input or ""):match("^%s*(%S*)%s*(.-)%s*$")
	local fn = ns.slash[sub:lower()]
	if fn then fn(rest) else ns.Print("commands: /bl, /bl on, /bl off, /bl harvest, /bl probe") end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" and arg1 == addonName then
		InitDB()
	elseif event == "PLAYER_LOGIN" then
		if ns.mode == "display" then
			for _, fn in ipairs(displayQueue) do fn() end
		end
		if ns.OnLogin then ns.OnLogin() end
	end
end)
