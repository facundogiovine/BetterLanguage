local _, ns = ...

local SPELL_KINDS = { spell = true, enchant = true, talent = true }

function ns.RewriteLinks(text, itemName, questName, spellLink)
	if not text or not text:find("|H", 1, true) then return text end
	return (text:gsub("|H(%a+):(%d+)([^|]*)|h%[(.-)%]|h", function(kind, id, rest, name)
		local english
		if kind == "item" and itemName then
			english = itemName(tonumber(id))
		elseif kind == "quest" and questName then
			english = questName(tonumber(id))
		elseif SPELL_KINDS[kind] and spellLink then
			english = spellLink(kind, tonumber(id), name)
		end
		if not english then return nil end
		return "|H" .. kind .. ":" .. id .. rest .. "|h[" .. english .. "]|h"
	end))
end

function ns.TranslateObjective(text, toEnglish)
	if not text then return text end
	local lead, name, rest = text:match("^(%s*%-?%s*)(.-)(: %d+/%d+.*)$")
	local english = name and toEnglish(name)
	if not english then return text end
	return lead .. english .. rest
end

local function Escape(s)
	return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

function ns.TranslateProfessionText(shown, spanishName, english, prefixToEnglish)
	if shown == spanishName then return english end
	if shown:match("^" .. Escape(spanishName) .. "%s*%(.+%)$") then return english end
	local suffix = ": " .. spanishName
	if #shown <= #suffix or shown:sub(-#suffix) ~= suffix then return nil end
	local prefix = shown:sub(1, #shown - #suffix)
	return (prefixToEnglish(prefix) or prefix) .. ": " .. english
end

function ns.TranslateText(text, itemToEnglish, questToEnglish, spellToEnglish)
	if not text or text == "" then return nil end
	local open, core, close = text:match("^(|c%x%x%x%x%x%x%x%x)(.-)(|r)$")
	local plain = core or text
	local english = itemToEnglish(plain) or questToEnglish(plain) or (spellToEnglish and spellToEnglish(plain))
	if not english then
		local level, title = plain:match("^(%[%d+%a?%+?%] )(.+)$")
		local quest = title and questToEnglish(title)
		if quest then english = level .. quest end
	end
	if not english then
		local lead, name = plain:match("^(%s*%-?%s*%d+/%d+ )(.+)$")
		if not name then lead, name = plain:match("^(%s*%-?%s*%d+ x )(.+)$") end
		local item = name and itemToEnglish(name)
		if item then
			english = lead .. item
		else
			local translated = ns.TranslateObjective(plain, itemToEnglish)
			if translated ~= plain then english = translated end
		end
	end
	if not english then return nil end
	return core and (open .. english .. close) or english
end

function ns.ReplacePlain(text, old, new)
	if not text or not old or old == "" then return text end
	local s, e = text:find(old, 1, true)
	if not s then return text end
	return text:sub(1, s - 1) .. new .. text:sub(e + 1)
end
