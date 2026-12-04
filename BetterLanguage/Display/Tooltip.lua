local _, ns = ...

ns.OnDisplay(function()
	local spanish = ns.CollectStatGlobals(_G)
	local rules = ns.BuildStatRules(spanish, ns.EnglishStrings())

	local function Rewrite(tooltip, id)
		if not id or not ns.db.enabled then return end
		ns.RememberItem(id)
		local prefix = tooltip.GetName and tooltip:GetName()
		if not prefix then return end

		local english = ns.ItemName(id)
		local first = _G[prefix .. "TextLeft1"]
		if english and first then first:SetText(english) end

		local englishSpecial = ns.ItemLines(id)
		local special = {}
		for i = 2, tooltip:NumLines() do
			local fs = _G[prefix .. "TextLeft" .. i]
			local text = fs and fs:GetText()
			if text then
				if ns.LineKind(text, spanish) then
					table.insert(special, fs)
				else
					local translated = ns.TranslateStatLine(text, rules)
					if translated then fs:SetText(translated) end
				end
			end
		end
		-- Swap only when counts match
		if englishSpecial and #englishSpecial == #special then
			for i, fs in ipairs(special) do fs:SetText(englishSpecial[i]) end
		end
		if tooltip:IsShown() then tooltip:Show() end
	end

	if TooltipDataProcessor and Enum and Enum.TooltipDataType then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
			Rewrite(tooltip, data and data.id)
		end)
		return
	end

	local function OnSetItem(tooltip)
		local _, link = tooltip:GetItem()
		Rewrite(tooltip, link and tonumber(link:match("item:(%d+)")))
	end
	for _, name in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }) do
		local tooltip = _G[name]
		if tooltip then tooltip:HookScript("OnTooltipSetItem", OnSetItem) end
	end
end)
