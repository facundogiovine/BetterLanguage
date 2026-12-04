local _, ns = ...

-- Windows drawn by other code
local ROOTS = { "AuctionFrame", "AuctionHouseFrame", "KPE_BandejaEntrada", "KPE_MarcoRedaccion" }
local INTERVAL = 0.5

local function Translate(text)
	if not text or text == "" then return nil end
	local open, core, close = text:match("^(|c%x%x%x%x%x%x%x%x)(.-)(|r)$")
	local english = ns.ItemName(ns.SpanishItemToID(core or text))
	if not english then return nil end
	return core and (open .. english .. close) or english
end

local function Sweep(frame)
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" and region:IsVisible() then
			local english = Translate(region:GetText())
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
			if root and root:IsVisible() then Sweep(root) end
		end
	end)
end)
