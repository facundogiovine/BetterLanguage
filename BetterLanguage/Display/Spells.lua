local _, ns = ...

local function SetFirstLine(tooltip, english)
	local prefix = tooltip.GetName and tooltip:GetName()
	local first = prefix and _G[prefix .. "TextLeft1"]
	if english and first then
		first:SetText(english)
		if tooltip:IsShown() then tooltip:Show() end
	end
end

local function CastSpellID(bar)
	local unit = bar and bar.unit
	if not unit then return nil end
	local id = select(9, UnitCastingInfo(unit))
	if not id and UnitChannelInfo then id = select(8, UnitChannelInfo(unit)) end
	return id
end

local function HookCastText(fs, bar)
	if not fs or not fs.SetText then return end
	hooksecurefunc(fs, "SetText", function(self, text)
		if not ns.db.enabled then return end
		local english = ns.SpellName(CastSpellID(bar)) or ns.SpellFromSpanish(text)
		if english and english ~= text then self:SetText(english) end
	end)
end

ns.OnDisplay(function()
	if TooltipDataProcessor and Enum and Enum.TooltipDataType then
		for _, kind in ipairs({ "Spell", "UnitAura", "Macro" }) do
			local dataType = Enum.TooltipDataType[kind]
			if dataType then
				TooltipDataProcessor.AddTooltipPostCall(dataType, function(tooltip, data)
					if ns.db.enabled and data and data.id then SetFirstLine(tooltip, ns.SpellName(data.id)) end
				end)
			end
		end
	end

	if GameTooltip.SetTalent then
		hooksecurefunc(GameTooltip, "SetTalent", function(tooltip)
			if not ns.db.enabled then return end
			local first = GameTooltipTextLeft1
			SetFirstLine(tooltip, ns.SpellFromSpanish(first and first:GetText()))
		end)
	end

	for _, name in ipairs({ "PlayerCastingBarFrame", "CastingBarFrame", "PetCastingBarFrame",
		"TargetFrameSpellBar", "FocusFrameSpellBar" }) do
		local bar = _G[name]
		if bar then HookCastText(bar.Text or _G[name .. "Text"], bar) end
	end
end)
