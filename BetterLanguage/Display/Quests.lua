local _, ns = ...

local function EnglishItemFromSpanish(name)
	return ns.ItemName(ns.SpanishItemToID(name))
end

local function ItemIDFromLink(link)
	return link and tonumber(link:match("item:(%d+)"))
end

local function SetObjective(fs)
	if not fs or not fs:IsShown() then return end
	local text = fs:GetText()
	local translated = ns.TranslateObjective(text, EnglishItemFromSpanish)
	if translated ~= text then fs:SetText(translated) end
end

local function SetItemName(fs, link)
	local english = ns.ItemName(ItemIDFromLink(link))
	if fs and english then fs:SetText(english) end
end

local function SafeHook(name, fn)
	if type(_G[name]) == "function" then hooksecurefunc(name, fn) end
end

-- Quest log list and details
local function UpdateQuestLog()
	if not ns.db.enabled then return end
	for i = 1, QUESTS_DISPLAYED or 0 do
		local button = _G["QuestLogTitle" .. i]
		if button and button:IsShown() then
			local title, _, _, isHeader, _, _, _, questID = GetQuestLogTitle(button:GetID())
			if title and not isHeader then
				ns.RememberQuest(title, questID)
				local english = ns.QuestName(questID)
				if english then button:SetText(ns.ReplacePlain(button:GetText(), title, english)) end
			end
		end
	end
end

local function UpdateQuestLogDetails()
	if not ns.db.enabled then return end
	local index = GetQuestLogSelection and GetQuestLogSelection()
	if not index or index == 0 then return end
	local _, _, _, _, _, _, _, questID = GetQuestLogTitle(index)
	local english = ns.QuestName(questID)
	if english and QuestLogQuestTitle then QuestLogQuestTitle:SetText(english) end
	for i = 1, 10 do SetObjective(_G["QuestLogObjective" .. i]) end
	for i = 1, 10 do
		local button = _G["QuestLogItem" .. i]
		if button and button:IsShown() and button.type then
			SetItemName(_G["QuestLogItem" .. i .. "Name"], GetQuestLogItemLink(button.type, button:GetID()))
		end
	end
end

-- Tracker lines
local function UpdateTracker()
	if not ns.db.enabled then return end
	for i = 1, 50 do
		local fs = _G["QuestWatchLine" .. i]
		if not fs then break end
		if fs:IsShown() then
			local text = fs:GetText()
			local english = ns.QuestName(ns.SpanishQuestToID(text))
			if english then fs:SetText(english) else SetObjective(fs) end
		end
	end
end

-- Quest dialog: detail, reward
local function UpdateQuestInfo()
	if not ns.db.enabled then return end
	local questID = GetQuestID and GetQuestID()
	ns.RememberQuest(GetTitleText and GetTitleText(), questID)
	local english = ns.QuestName(questID)
	if english then
		for _, name in ipairs({ "QuestInfoTitleHeader", "QuestTitleText" }) do
			if _G[name] then _G[name]:SetText(english) end
		end
	end
	local buttons = QuestInfoRewardsFrame and QuestInfoRewardsFrame.RewardButtons
	for _, button in ipairs(buttons or {}) do
		if button:IsShown() and button.type and button.objectType ~= "currency" then
			SetItemName(button.Name, GetQuestItemLink(button.type, button:GetID()))
		end
	end
end

local function UpdateQuestProgress()
	if not ns.db.enabled then return end
	local english = ns.QuestName(GetQuestID and GetQuestID())
	if english and QuestProgressTitleText then QuestProgressTitleText:SetText(english) end
	for i = 1, (GetNumQuestItems and GetNumQuestItems() or 0) do
		SetItemName(_G["QuestProgressItem" .. i .. "Name"], GetQuestItemLink("required", i))
	end
end

-- Title buttons without quest IDs
local function SetTitleButton(button)
	if not button or not button:IsShown() then return end
	local text = button:GetText()
	local english = ns.QuestName(ns.SpanishQuestToID(text))
	if english then button:SetText(english) end
end

local function UpdateGreeting()
	if not ns.db.enabled then return end
	for i = 1, 32 do SetTitleButton(_G["QuestTitleButton" .. i]) end
end

local function UpdateGossip()
	if not ns.db.enabled then return end
	local scroll = GossipFrame and GossipFrame.GreetingPanel and GossipFrame.GreetingPanel.ScrollBox
	if scroll and scroll.ForEachFrame then
		scroll:ForEachFrame(function(button)
			local data = button.GetElementData and button:GetElementData()
			local info = data and data.info
			local english = info and ns.QuestName(info.questID)
			if english and button.GetText then
				button:SetText(ns.ReplacePlain(button:GetText(), info.title, english))
				if button.Resize then button:Resize() end
			end
		end)
	end
	for i = 1, 32 do SetTitleButton(_G["GossipTitleButton" .. i]) end
end

-- Learn log titles for tracker
local function ScanLog()
	for i = 1, GetNumQuestLogEntries() do
		local title, _, _, isHeader, _, _, _, questID = GetQuestLogTitle(i)
		if not isHeader then ns.RememberQuest(title, questID) end
	end
	UpdateTracker()
end

ns.OnDisplay(function()
	local events = CreateFrame("Frame")
	events:RegisterEvent("QUEST_LOG_UPDATE")
	events:SetScript("OnEvent", ScanLog)
	ScanLog()
	SafeHook("QuestLog_Update", UpdateQuestLog)
	SafeHook("QuestLog_UpdateQuestDetails", UpdateQuestLogDetails)
	SafeHook("QuestWatch_Update", UpdateTracker)
	SafeHook("QuestInfo_Display", UpdateQuestInfo)
	SafeHook("QuestFrameProgressItems_Update", UpdateQuestProgress)
	if QuestFrameGreetingPanel then QuestFrameGreetingPanel:HookScript("OnShow", UpdateGreeting) end
	if QuestFrameProgressPanel then QuestFrameProgressPanel:HookScript("OnShow", UpdateQuestProgress) end
	if GossipFrame then
		if GossipFrame.Update then hooksecurefunc(GossipFrame, "Update", UpdateGossip) end
		GossipFrame:HookScript("OnShow", UpdateGossip)
	end
	SafeHook("GossipFrameUpdate", UpdateGossip)
end)
