local _, ns = ...

local MAX_LENGTH = 255
local SLASH_GROUPS = { "CAST", "USE", "CASTSEQUENCE", "CASTRANDOM", "USERANDOM", "EQUIP" }

local commands = {
	["#showtooltip"] = true, ["#show"] = true, ["/cast"] = true, ["/use"] = true, ["/castsequence"] = true,
	["/castrandom"] = true, ["/userandom"] = true, ["/equip"] = true,
}

local function LocalRankWord()
	return RANK or "Rank"
end

local function ToLocal(name)
	return ns.WithRank(name, function(base)
		return ns.EnglishSpellToLocal(base) or ns.EnglishItemToLocal(base)
	end, "Rank", LocalRankWord())
end

local function ToEnglish(name)
	return ns.WithRank(name, function(base)
		return ns.SpellFromSpanish(base) or ns.ItemName(ns.SpanishItemToID(base))
	end, LocalRankWord(), "Rank")
end

ns.OnDisplay(function()
	for _, group in ipairs(SLASH_GROUPS) do
		local i = 1
		while _G["SLASH_" .. group .. i] do
			commands[_G["SLASH_" .. group .. i]:lower()] = true
			i = i + 1
		end
	end

	local busy = false

	hooksecurefunc("EditMacro", function(index, _, _, body)
		if busy or not ns.db.enabled or type(body) ~= "string" or InCombatLockdown() then return end
		local translated = ns.TranslateMacro(body, commands, ToLocal)
		if translated == body or #translated > MAX_LENGTH then return end
		busy = true
		EditMacro(index, nil, nil, translated)
		busy = false
	end)

	local function HookEditor()
		local editBox = _G.MacroFrameText
		if not editBox or editBox.betterLanguageHooked then return end
		editBox.betterLanguageHooked = true
		hooksecurefunc(editBox, "SetText", function(self, text)
			if busy or not ns.db.enabled or type(text) ~= "string" then return end
			local english = ns.TranslateMacro(text, commands, ToEnglish)
			if english == text then return end
			busy = true
			self:SetText(english)
			busy = false
		end)
	end

	HookEditor()
	local loader = CreateFrame("Frame")
	loader:RegisterEvent("ADDON_LOADED")
	loader:SetScript("OnEvent", function(_, _, name)
		if name == "Blizzard_MacroUI" then HookEditor() end
	end)
end)
