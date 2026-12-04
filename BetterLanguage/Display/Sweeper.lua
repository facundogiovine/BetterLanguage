local _, ns = ...

-- Windows to check while shown
local ROOTS = {
	"ObjectiveTrackerFrame", "QuestMapFrame", "QuestLogFrame", "QuestFrame", "GossipFrame",
	"LootFrame", "GroupLootContainer", "MerchantFrame", "TradeFrame", "ProfessionsFrame",
	"TradeSkillFrame", "AuctionHouseFrame", "AuctionFrame", "MailFrame", "OpenMailFrame",
	"KPE_BandejaEntrada", "KPE_MarcoRedaccion",
}
local INTERVAL = 0.5

local function ItemToEnglish(name)
	return ns.ItemName(ns.SpanishItemToID(name))
end

local function QuestToEnglish(name)
	return ns.QuestName(ns.SpanishQuestToID(name))
end

local function Sweep(frame)
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" and region:IsVisible() then
			local english = ns.TranslateText(region:GetText(), ItemToEnglish, QuestToEnglish)
			if english then region:SetText(english) end
		end
	end
	for _, child in ipairs({ frame:GetChildren() }) do
		if child:IsVisible() and child:GetObjectType() ~= "EditBox" then Sweep(child) end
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
	end)
end)
