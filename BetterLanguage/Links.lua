local _, ns = ...

-- Swap names inside item/quest links
function ns.RewriteLinks(text, itemName, questName)
	if not text or not text:find("|H", 1, true) then return text end
	return (text:gsub("|H(%a+):(%d+)([^|]*)|h%[(.-)%]|h", function(kind, id, rest, name)
		local lookup = (kind == "item" and itemName) or (kind == "quest" and questName)
		local english = lookup and lookup(tonumber(id))
		if not english then return nil end
		return "|H" .. kind .. ":" .. id .. rest .. "|h[" .. english .. "]|h"
	end))
end

-- Item name in "Name: x/y"
function ns.TranslateObjective(text, toEnglish)
	if not text then return text end
	local lead, name, rest = text:match("^(%s*%-?%s*)(.-)(: %d+/%d+.*)$")
	local english = name and toEnglish(name)
	if not english then return text end
	return lead .. english .. rest
end

-- Item, quest or objective text
function ns.TranslateText(text, itemToEnglish, questToEnglish)
	if not text or text == "" then return nil end
	local open, core, close = text:match("^(|c%x%x%x%x%x%x%x%x)(.-)(|r)$")
	local plain = core or text
	local english = itemToEnglish(plain) or questToEnglish(plain)
	if not english then
		local lead, name = plain:match("^(%s*%-?%s*%d+/%d+ )(.+)$")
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

-- Replace first plain substring
function ns.ReplacePlain(text, old, new)
	if not text or not old or old == "" then return text end
	local s, e = text:find(old, 1, true)
	if not s then return text end
	return text:sub(1, s - 1) .. new .. text:sub(e + 1)
end
