local _, ns = ...

local CHECKS = {
	"TooltipDataProcessor", "C_TooltipInfo.GetItemByID", "C_Item.RequestLoadItemDataByID",
	"C_Item.GetItemNameByID", "C_Item.IsItemDataCachedByID", "C_QuestLog.RequestLoadQuestByID",
	"C_QuestLog.GetTitleForQuestID", "C_QuestLog.GetQuestInfo", "C_QuestLog.GetQuestIDForLogIndex",
	"GetQuestLogTitle", "C_GossipInfo.GetAvailableQuests", "GetQuestID", "QuestLog_Update",
	"QuestLog_UpdateQuestDetails", "QuestWatch_Update", "QuestInfo_Display", "LootFrame_Update",
	"MerchantFrame_UpdateMerchantInfo", "TradeFrame_UpdatePlayerItem", "GroupLootFrame_OnShow",
	"QuestWatchFrame", "ObjectiveTrackerFrame", "QuestLogFrame", "QuestLogTitle1",
	"QuestLogObjective1", "QuestInfoRewardsFrame", "QuestInfoRewardsFrame.RewardButtons",
	"GossipFrame", "GossipFrame.GreetingPanel", "GossipTitleButton1", "QuestTitleButton1",
	"LootFrame", "LootButton1", "MerchantFrame", "MerchantItem1Name", "TradeFrame",
	"TradePlayerItem1Name", "InboxFrame", "OpenMailFrame", "GroupLootFrame1",
	"AuctionFrameBrowse", "AuctionHouseFrame", "TradeSkillFrame", "CraftFrame", "Auctionator",
}

local function Lookup(path)
	local value = _G
	for part in path:gmatch("[^%.]+") do
		if type(value) ~= "table" then return nil end
		value = value[part]
	end
	return value
end

ns.slash["probe"] = function()
	local version, build, _, toc = GetBuildInfo()
	ns.Print(("probe: %s build %s toc %s locale %s"):format(version, build, tostring(toc), GetLocale()))
	local yes, no = {}, {}
	for _, path in ipairs(CHECKS) do
		table.insert(Lookup(path) ~= nil and yes or no, path)
	end
	ns.Print("yes: " .. table.concat(yes, ", "))
	ns.Print("no: " .. table.concat(no, ", "))
end
