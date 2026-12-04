local _, ns = ...

local ROOTS = {
	"ObjectiveTrackerFrame", "QuestMapFrame", "QuestLogFrame", "QuestFrame", "GossipFrame",
	"LootFrame", "GroupLootContainer", "MerchantFrame", "TradeFrame", "AuctionHouseFrame",
	"AuctionFrame", "MailFrame", "OpenMailFrame", "KPE_BandejaEntrada", "KPE_MarcoRedaccion",
}

local SPELL_ROOTS = {
	"SpellBookFrame", "PlayerSpellsFrame", "PlayerTalentFrame", "TalentFrame", "ClassTalentFrame",
	"ProfessionsFrame", "TradeSkillFrame", "CraftFrame", "ClassTrainerFrame",
}
local WHO_ROOTS = { "WhoFrame" }
local INTERVAL = 0.5

local function ItemToEnglish(name)
	return ns.ItemName(ns.SpanishItemToID(name))
end

local function QuestToEnglish(name)
	return ns.QuestName(ns.SpanishQuestToID(name))
end

local hooked = setmetatable({}, { __mode = "k" })
local busy = false

local function Translate(region, text)
	if busy or not ns.db.enabled then return end
	local english = ns.TranslateText(text, ItemToEnglish, QuestToEnglish, hooked[region])
	if not english then return end
	busy = true
	region:SetText(english)
	busy = false
end

local function Watch(region, spells)
	if hooked[region] == nil then
		hooksecurefunc(region, "SetText", Translate)
	end
	hooked[region] = spells or false
end

local function Sweep(frame, spells)
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" and region:IsVisible() then
			Watch(region, spells)
			Translate(region, region:GetText())
		end
	end
	for _, child in ipairs({ frame:GetChildren() }) do
		if child:IsVisible() and child:GetObjectType() ~= "EditBox" then Sweep(child, spells) end
	end
end

ns.OnDisplay(function()
	local elapsed = 0
	local timer = CreateFrame("Frame")
	timer:SetScript("OnUpdate", function(_, delta)
		elapsed = elapsed + delta
		if elapsed < INTERVAL then return end
		elapsed = 0
		if not ns.db.enabled then return end
		for _, name in ipairs(ROOTS) do
			local root = _G[name]
			if root and root.IsVisible and root:IsVisible() then Sweep(root) end
		end
		for _, name in ipairs(SPELL_ROOTS) do
			local root = _G[name]
			if root and root.IsVisible and root:IsVisible() then Sweep(root, ns.SpellFromSpanish) end
		end
		for _, name in ipairs(WHO_ROOTS) do
			local root = _G[name]
			if root and root.IsVisible and root:IsVisible() then Sweep(root, ns.WhoNameToEnglish) end
		end
	end)
end)
