local _, ns = ...

local FIXED = {
	"ARMOR_TEMPLATE", "DAMAGE_TEMPLATE", "DAMAGE_TEMPLATE_WITH_SCHOOL", "PLUS_DAMAGE_TEMPLATE",
	"PLUS_DAMAGE_TEMPLATE_WITH_SCHOOL", "DPS_TEMPLATE", "SHIELD_BLOCK_TEMPLATE", "ITEM_RESIST_SINGLE",
	"ITEM_RESIST_ALL", "ITEM_SET_BONUS", "ITEM_SET_BONUS_GRAY", "SPEED",
	"SPELL_SCHOOL1_CAP", "SPELL_SCHOOL2_CAP", "SPELL_SCHOOL3_CAP", "SPELL_SCHOOL4_CAP",
	"SPELL_SCHOOL5_CAP", "SPELL_SCHOOL6_CAP",
	"ITEM_SPELL_TRIGGER_ONEQUIP", "ITEM_SPELL_TRIGGER_ONUSE", "ITEM_SPELL_TRIGGER_ONPROC",
}
local FIXED_SET = {}
for _, name in ipairs(FIXED) do FIXED_SET[name] = true end

local TRIGGERS = { "ITEM_SPELL_TRIGGER_ONEQUIP", "ITEM_SPELL_TRIGGER_ONUSE", "ITEM_SPELL_TRIGGER_ONPROC" }
local SET_BONUS = { "ITEM_SET_BONUS", "ITEM_SET_BONUS_GRAY" }

-- Names that are not rules
local NOT_RULES = { SPEED = true }
for _, n in ipairs(TRIGGERS) do NOT_RULES[n] = true end
for _, n in ipairs(SET_BONUS) do NOT_RULES[n] = true end

function ns.CollectStatGlobals(G)
	local out = {}
	for name, value in pairs(G) do
		if type(name) == "string" and type(value) == "string"
			and (FIXED_SET[name] or name:match("^ITEM_MOD_")) then
			out[name] = value
		end
	end
	return out
end

local function Escape(s)
	return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

-- Split format into literals and tokens
local function Parse(format)
	local parts, argIndex, i = {}, 0, 1
	while i <= #format do
		local s, e, pos, conv = format:find("%%(%d*%$?)[-%d.]*([dsfcgi%%])", i)
		if not s then
			table.insert(parts, format:sub(i))
			break
		end
		if s > i then table.insert(parts, format:sub(i, s - 1)) end
		if conv == "%" then
			table.insert(parts, "%")
		else
			local index
			if pos ~= "" then
				index = tonumber(pos:match("%d+"))
			else
				argIndex = argIndex + 1
				index = argIndex
			end
			table.insert(parts, { conv = conv, index = index })
		end
		i = e + 1
	end
	return parts
end

local CAPTURE = {
	d = "([%d.,]*%d)", i = "([%d.,]*%d)", f = "([%d.,]*%d)", g = "([%d.,]*%d)",
	c = "([+-])", s = "(.-)",
}

local function BuildRule(es, en)
	local esParts, pattern, order, hasWord = Parse(es), { "^" }, {}, false
	for _, part in ipairs(esParts) do
		if type(part) == "string" then
			if part:find("%a") then hasWord = true end
			table.insert(pattern, Escape(part))
		else
			table.insert(pattern, CAPTURE[part.conv])
			table.insert(order, part.index)
		end
	end
	if #order == 0 or not hasWord then return nil end
	table.insert(pattern, "$")
	return { pattern = table.concat(pattern), order = order, english = Parse(en), length = #es }
end

function ns.BuildStatRules(spanish, english)
	local rules, schools = {}, {}
	for n = 1, 6 do
		local key = "SPELL_SCHOOL" .. n .. "_CAP"
		if spanish[key] and english[key] then schools[spanish[key]] = english[key] end
	end
	for name, es in pairs(spanish) do
		local en = english[name]
		if en and not NOT_RULES[name] and not name:match("^SPELL_SCHOOL") then
			local rule = BuildRule(es, en)
			if rule then table.insert(rules, rule) end
		end
	end
	table.sort(rules, function(a, b) return a.length > b.length end)
	return {
		list = rules,
		schools = schools,
		speed = spanish.SPEED and english.SPEED
			and { pattern = "^" .. Escape(spanish.SPEED) .. " ([%d.,]+)$", english = english.SPEED },
	}
end

local function Apply(rule, captures, schools)
	local args = {}
	for j, index in ipairs(rule.order) do args[index] = captures[j] end
	local out = {}
	for _, part in ipairs(rule.english) do
		if type(part) == "string" then
			table.insert(out, part)
		else
			local value = args[part.index]
			if value == nil then return nil end
			if part.conv == "s" then value = schools[value] or value end
			table.insert(out, value)
		end
	end
	return table.concat(out)
end

function ns.TranslateStatLine(line, rules)
	if not line or not rules then return nil end
	for _, rule in ipairs(rules.list) do
		local captures = { line:match(rule.pattern) }
		if captures[1] then
			local result = Apply(rule, captures, rules.schools)
			if result then return result end
		end
	end
	if rules.speed then
		local n = line:match(rules.speed.pattern)
		if n then return rules.speed.english .. " " .. n end
	end
	return nil
end

-- Equip, use, proc, set lines
function ns.LineKind(line, strings)
	if not line then return nil end
	for _, name in ipairs(TRIGGERS) do
		local prefix = strings[name]
		if prefix and line:sub(1, #prefix) == prefix then return "special" end
	end
	for _, name in ipairs(SET_BONUS) do
		local format = strings[name]
		if format then
			local pattern = "^" .. Escape(format):gsub("%%%%d", "%%d+"):gsub("%%%%s", ".+") .. "$"
			if line:match(pattern) then return "special" end
		end
	end
	return nil
end
