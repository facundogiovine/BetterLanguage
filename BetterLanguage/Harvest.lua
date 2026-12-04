local _, ns = ...

if ns.mode ~= "harvest" then return end

local MAX_ITEM_ID = 400000
local ITEM_EMPTY_GAP = 20000
local BATCH_SIZE = 500
local REQUESTS_PER_FRAME = 50
local BATCH_TIMEOUT = 5
local PROGRESS_EVERY = 10
local RETRY_BATCH_SIZE = 50
local RETRY_TIMEOUT = 15

local driver = CreateFrame("Frame")
local state

local scanTooltip
local function TooltipLines(id)
	local lines = {}
	if C_TooltipInfo and C_TooltipInfo.GetItemByID then
		local data = C_TooltipInfo.GetItemByID(id)
		for _, line in ipairs(data and data.lines or {}) do
			table.insert(lines, line.leftText)
		end
		return lines
	end
	if not scanTooltip then
		scanTooltip = CreateFrame("GameTooltip", "BetterLanguageScanTooltip", nil, "GameTooltipTemplate")
	end
	scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
	scanTooltip:SetHyperlink("item:" .. id)
	for i = 1, scanTooltip:NumLines() do
		local fs = _G["BetterLanguageScanTooltipTextLeft" .. i]
		table.insert(lines, fs and fs:GetText())
	end
	scanTooltip:Hide()
	return lines
end

local function StoreItem(id)
	local name = C_Item.GetItemNameByID(id)
	if not name then return false end
	ns.db.items[id] = name
	local special = {}
	for _, text in ipairs(TooltipLines(id)) do
		if ns.LineKind(text, _G) then table.insert(special, text) end
	end
	ns.db.itemLines[id] = #special > 0 and special or nil
	return true
end

local function QuestTitle(id)
	if C_QuestLog.GetTitleForQuestID then return C_QuestLog.GetTitleForQuestID(id) end
	if C_QuestLog.GetQuestInfo then return C_QuestLog.GetQuestInfo(id) end
end

local function StoreQuest(id)
	local title = QuestTitle(id)
	if not title or title == "" then return false end
	ns.db.quests[id] = title
	return true
end

local PHASES = {
	item = {
		max = MAX_ITEM_ID, gap = ITEM_EMPTY_GAP, store = StoreItem,
		exists = function(id)
			if C_Item.DoesItemExistByID then return C_Item.DoesItemExistByID(id) end
			return true
		end,
		request = function(id) C_Item.RequestLoadItemDataByID(id) end,
		idAt = function(pos) return pos end,
		kind = "item", size = BATCH_SIZE, timeout = BATCH_TIMEOUT,
	},
	-- Walk known quest IDs only
	quest = {
		max = #ns.QUEST_IDS, gap = math.huge, store = StoreQuest,
		exists = function() return true end,
		request = function(id) C_QuestLog.RequestLoadQuestByID(id) end,
		idAt = function(pos) return ns.QUEST_IDS[pos] end,
		kind = "quest", size = BATCH_SIZE, timeout = BATCH_TIMEOUT,
	},
	-- Missing quests, slowly
	retry = {
		max = 0, gap = math.huge, store = StoreQuest,
		exists = function() return true end,
		request = function(id) C_QuestLog.RequestLoadQuestByID(id) end,
		idAt = function(pos) return state.retryList[pos] end,
		kind = "quest", size = RETRY_BATCH_SIZE, timeout = RETRY_TIMEOUT,
	},
}

local function EnterRetry()
	local list = {}
	for _, id in ipairs(ns.QUEST_IDS) do
		if not ns.db.quests[id] then table.insert(list, id) end
	end
	state.phase = "retry"
	state.retryList = list
	state.batch = nil
	state.answers, state.ok, state.saved = 0, 0, 0
	ns.db.cursor.retry = 0
	PHASES.retry.max = #list
	ns.Print(("retrying %d missing quests slowly"):format(#list))
end

local function CanRequestQuests()
	return C_QuestLog and C_QuestLog.RequestLoadQuestByID and (C_QuestLog.GetTitleForQuestID or C_QuestLog.GetQuestInfo)
end

local function Count(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end

local function Finish()
	driver:SetScript("OnUpdate", nil)
	ns.db.build = ns.CurrentBuild()
	ns.db.strings = ns.CollectStatGlobals(_G)
	state = nil
	ns.Print(("harvest done: %d items, %d quests. Switch text back to Spanish."):format(
		Count(ns.db.items), Count(ns.db.quests)))
	if not CanRequestQuests() then
		ns.Print("this client cannot look up quests by ID; quest names are saved as you see them in English.")
	end
end

local function NextPhase()
	if state.phase == "item" then ns.db.cursor.itemDone = true end
	if state.phase == "item" and CanRequestQuests() then
		state.phase = "quest"
		state.lastFound = ns.db.cursor.quest
		state.batch = nil
		state.answers, state.ok, state.saved = 0, 0, 0
	elseif state.phase == "quest" then
		EnterRetry()
	else
		Finish()
	end
end

local function StartBatch(phase)
	local cursor = ns.db.cursor[state.phase]
	local gap = ns.db.cursor.full and math.huge or phase.gap
	if cursor >= phase.max or cursor - state.lastFound > gap then
		NextPhase()
		return
	end
	state.batch = { first = cursor + 1, last = math.min(cursor + phase.size, phase.max), pending = {} }
	state.batch.next = state.batch.first
	state.batch.started = GetTime()
end

local function OnUpdate()
	local phase = PHASES[state.phase]
	if not state.batch then
		StartBatch(phase)
		return
	end
	local batch = state.batch
	local sent = 0
	while batch.next <= batch.last and sent < REQUESTS_PER_FRAME do
		local id = phase.idAt(batch.next)
		batch.next = batch.next + 1
		if phase.exists(id) then
			sent = sent + 1
			if phase.store(id) then
				state.lastFound = id
			else
				batch.pending[id] = true
				phase.request(id)
			end
		end
	end
	local done = batch.next > batch.last and (next(batch.pending) == nil or GetTime() - batch.started > phase.timeout)
	if done then
		ns.db.cursor[state.phase] = batch.last
		state.batch = nil
	end
	if GetTime() - state.lastPrint > PROGRESS_EVERY then
		state.lastPrint = GetTime()
		ns.Print(("harvest %s %d / %d (answers %d, found %d, saved %d)"):format(
			state.phase, ns.db.cursor[state.phase], phase.max, state.answers, state.ok, state.saved))
	end
end

-- Late answers still get saved
local function Resolve(kind, id, ok)
	local current = state and PHASES[state.phase].kind == kind
	if current and state.batch then state.batch.pending[id] = nil end
	local saved = ok and PHASES[kind].store(id)
	if current then
		state.answers = state.answers + 1
		if ok then state.ok = state.ok + 1 end
		if saved then
			state.saved = state.saved + 1
			if id > state.lastFound then state.lastFound = id end
		end
	end
end

local function Start(rest)
	if rest == "retry" then
		if state then
			ns.Print("harvest already running")
			return
		end
		state = { lastFound = 0, lastPrint = GetTime(), answers = 0, ok = 0, saved = 0 }
		EnterRetry()
		driver:SetScript("OnUpdate", OnUpdate)
		return
	end
	local full = rest == "full"
	if full then
		ns.db.cursor.full = true
		ns.db.cursor.itemDone = false
		ns.db.build = nil
		ns.Print("full scan: every item ID up to " .. MAX_ITEM_ID .. ", no early stop.")
	end
	if state then
		if full and state.phase == "quest" then
			state.phase = "item"
			state.batch = nil
			state.lastFound = ns.db.cursor.item
		elseif not full then
			ns.Print("harvest already running")
		end
		return
	end
	local build = ns.CurrentBuild()
	if ns.db.cursor.build ~= build then
		ns.db.cursor = { item = 0, quest = 0, build = build, full = ns.db.cursor.full }
	end
	ns.db.strings = ns.CollectStatGlobals(_G)
	-- Redo after limit or fix
	if ns.db.cursor.itemDone and ns.db.cursor.item < MAX_ITEM_ID then ns.db.cursor.itemDone = false end
	if (ns.db.cursor.questVersion or 1) < 3 then
		ns.db.cursor.quest = 0
		ns.db.cursor.questVersion = 3
	end
	state = { phase = "item", lastFound = ns.db.cursor.item, lastPrint = GetTime(), answers = 0, ok = 0, saved = 0 }
	if ns.db.cursor.itemDone then
		if not CanRequestQuests() then
			state = nil
			Finish()
			return
		end
		state.phase = "quest"
		state.lastFound = ns.db.cursor.quest
	end
	ns.Print("harvest started; you can keep playing.")
	driver:SetScript("OnUpdate", OnUpdate)
end

driver:RegisterEvent("ITEM_DATA_LOAD_RESULT")
driver:RegisterEvent("QUEST_DATA_LOAD_RESULT")
driver:RegisterEvent("QUEST_LOG_UPDATE")
driver:RegisterEvent("QUEST_DETAIL")
driver:SetScript("OnEvent", function(_, event, id, ok)
	if event == "ITEM_DATA_LOAD_RESULT" then
		Resolve("item", id, ok)
	elseif event == "QUEST_DATA_LOAD_RESULT" then
		Resolve("quest", id, ok)
	elseif event == "QUEST_DETAIL" then
		local questID = GetQuestID and GetQuestID()
		if questID and questID > 0 then ns.db.quests[questID] = GetTitleText() end
	elseif event == "QUEST_LOG_UPDATE" and ns.db then
		-- Save titles seen in log
		for _, entry in ipairs(ns.QuestLogEntries()) do ns.db.quests[entry.id] = entry.title end
	end
end)

-- Spells are local, scan fast
local MAX_SPELL_ID = 1500000
local SPELLS_PER_FRAME = 5000
local spellDriver = CreateFrame("Frame")

local function StartSpells()
	local build = ns.CurrentBuild()
	if ns.db.spellsBuild == build then return end
	local id = ns.db.spellCursor or 0
	ns.Print("collecting spell names...")
	spellDriver:SetScript("OnUpdate", function(self)
		for _ = 1, SPELLS_PER_FRAME do
			id = id + 1
			if id > MAX_SPELL_ID then
				self:SetScript("OnUpdate", nil)
				ns.db.spellsBuild = build
				ns.db.spellCursor = nil
				ns.Print(("spell names done: %d"):format(Count(ns.db.spells)))
				return
			end
			local name = ns.ClientSpellName(id)
			if name and name ~= "" then ns.db.spells[id] = name end
		end
		ns.db.spellCursor = id
	end)
end

ns.slash["harvest"] = function(rest)
	StartSpells()
	Start(rest)
end

function ns.OnLogin()
	StartSpells()
	if ns.DataBuild() ~= ns.CurrentBuild() then Start() end
end
