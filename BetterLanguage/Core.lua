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

function ns.ItemName(id)
	if not id or not ns.db or not ns.db.enabled then return nil end
	return ns.db.items[id]
end

function ns.QuestName(id)
	if not id or not ns.db or not ns.db.enabled then return nil end
	return ns.db.quests[id]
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
	ns.Print(("mode %s, display %s, %d items, %d quests"):format(
		ns.mode, db.enabled and "on" or "off", Count(db.items), Count(db.quests)))
	if db.build ~= ns.CurrentBuild() then
		ns.Print("English data is missing or from an older build. Set text to English and run /bl harvest.")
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
