local _, ns = ...

local function SetFromLink(fs, link)
	if not fs or not link then return end
	local id = tonumber(link:match("item:(%d+)"))
	ns.RememberItem(id)
	local english = ns.ItemName(id)
	if english then fs:SetText(english) end
end

local function SafeHook(name, fn)
	if type(_G[name]) == "function" then hooksecurefunc(name, fn) end
end

local function UpdateLoot()
	if not ns.db.enabled then return end
	for i = 1, LOOTFRAME_NUMBUTTONS or 4 do
		local button = _G["LootButton" .. i]
		if button and button:IsShown() and button.slot then
			SetFromLink(_G["LootButton" .. i .. "Text"], GetLootSlotLink(button.slot))
		end
	end
end

local function UpdateRoll(frame)
	if not ns.db.enabled or not frame or not frame.rollID then return end
	local name = frame.Name or _G[frame:GetName() .. "Name"]
	SetFromLink(name, GetLootRollItemLink(frame.rollID))
end

local function UpdateMerchant()
	if not ns.db.enabled then return end
	local perPage = MERCHANT_ITEMS_PER_PAGE or 10
	local page = MerchantFrame and MerchantFrame.page or 1
	for i = 1, perPage do
		SetFromLink(_G["MerchantItem" .. i .. "Name"], GetMerchantItemLink((page - 1) * perPage + i))
	end
	SetFromLink(MerchantBuyBackItemName, GetBuybackItemLink(GetNumBuybackItems()))
end

local function UpdateBuyback()
	if not ns.db.enabled then return end
	for i = 1, BUYBACK_ITEMS_PER_PAGE or 12 do
		SetFromLink(_G["MerchantItem" .. i .. "Name"], GetBuybackItemLink(i))
	end
end

local function UpdateTradePlayer(id)
	if ns.db.enabled then SetFromLink(_G["TradePlayerItem" .. id .. "Name"], GetTradePlayerItemLink(id)) end
end

local function UpdateTradeTarget(id)
	if ns.db.enabled then SetFromLink(_G["TradeRecipientItem" .. id .. "Name"], GetTradeTargetItemLink(id)) end
end

-- Recipe list and reagents
local function UpdateTradeSkill()
	if not ns.db.enabled or not TradeSkillFrame then return end
	local offset = TradeSkillListScrollFrame and FauxScrollFrame_GetOffset(TradeSkillListScrollFrame) or 0
	for i = 1, TRADE_SKILLS_DISPLAYED or 8 do
		local button = _G["TradeSkillSkill" .. i]
		if button and button:IsShown() then
			local index = offset + i
			local name, kind = GetTradeSkillInfo(index)
			local link = kind ~= "header" and GetTradeSkillItemLink(index)
			local english = link and ns.ItemName(tonumber(link:match("item:(%d+)")))
			if english and name then button:SetText(ns.ReplacePlain(button:GetText(), name, english)) end
		end
	end
	local selected = GetTradeSkillSelectionIndex()
	if selected and selected > 0 then
		SetFromLink(TradeSkillSkillName, GetTradeSkillItemLink(selected))
		for i = 1, GetTradeSkillNumReagents(selected) do
			SetFromLink(_G["TradeSkillReagent" .. i .. "Name"], GetTradeSkillReagentItemLink(selected, i))
		end
	end
end

local function HookTradeSkill()
	SafeHook("TradeSkillFrame_Update", UpdateTradeSkill)
	SafeHook("TradeSkillFrame_SetSelection", UpdateTradeSkill)
end

ns.OnDisplay(function()
	SafeHook("LootFrame_Update", UpdateLoot)
	if LootFrame then LootFrame:HookScript("OnShow", UpdateLoot) end
	SafeHook("GroupLootFrame_OnShow", UpdateRoll)
	SafeHook("MerchantFrame_UpdateMerchantInfo", UpdateMerchant)
	SafeHook("MerchantFrame_UpdateBuybackInfo", UpdateBuyback)
	SafeHook("TradeFrame_UpdatePlayerItem", UpdateTradePlayer)
	SafeHook("TradeFrame_UpdateTargetItem", UpdateTradeTarget)

	-- Profession window loads later
	if TradeSkillFrame_Update then
		HookTradeSkill()
	else
		local waiter = CreateFrame("Frame")
		waiter:RegisterEvent("ADDON_LOADED")
		waiter:SetScript("OnEvent", function(self, _, name)
			if name == "Blizzard_TradeSkillUI" then
				HookTradeSkill()
				self:UnregisterAllEvents()
			end
		end)
	end
end)
