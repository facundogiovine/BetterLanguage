local _, ns = ...

local EVENTS = {
	"CHAT_MSG_LOOT", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
	"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING", "CHAT_MSG_GUILD",
	"CHAT_MSG_OFFICER", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_CHANNEL",
	"CHAT_MSG_SYSTEM", "CHAT_MSG_TRADESKILLS", "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE",
	"CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM", "CHAT_MSG_INSTANCE_CHAT",
	"CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_WHISPER",
}

ns.OnDisplay(function()
	local function Filter(_, _, msg, ...)
		if not ns.db.enabled then return false end
		local rewritten = ns.RewriteLinks(msg, ns.ItemName, ns.QuestName, ns.SpellLink)
		if rewritten ~= msg then return false, rewritten, ... end
		return false
	end
	for _, event in ipairs(EVENTS) do
		ChatFrame_AddMessageEventFilter(event, Filter)
	end

	-- Outgoing links in English
	local function OnTextChanged(editBox)
		if not ns.db.enabled then return end
		local text = editBox:GetText()
		local rewritten = ns.RewriteLinks(text, ns.ItemName, ns.QuestName, ns.SpellLink)
		if rewritten == text then return end
		local cursor = editBox:GetCursorPosition()
		editBox:SetText(rewritten)
		editBox:SetCursorPosition(math.max(0, cursor + #rewritten - #text))
	end
	for i = 1, NUM_CHAT_WINDOWS or 10 do
		local editBox = _G["ChatFrame" .. i .. "EditBox"]
		if editBox then editBox:HookScript("OnTextChanged", OnTextChanged) end
	end
end)
