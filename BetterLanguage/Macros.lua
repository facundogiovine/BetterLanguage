local _, ns = ...

function ns.WithRank(name, lookup, fromWord, toWord)
	local base, word, number = name:match("^(.-)%s*%((%S+) (%d+)%)$")
	if base and word == fromWord then
		local translated = lookup(base)
		return translated and (translated .. "(" .. toWord .. " " .. number .. ")")
	end
	return lookup(name)
end

local function TranslateItem(item, lookup)
	local lead, name, trail = item:match("^(%s*!?%s*)(.-)(%s*)$")
	if name == "" then return item end
	local translated = lookup(name)
	return translated and (lead .. translated .. trail) or item
end

local function TranslateClause(clause, lookup)
	local pos = 1
	while true do
		local cond = clause:match("^%s*%b[]%s*", pos)
		if not cond then break end
		pos = pos + #cond
	end
	local reset = clause:match("^%s*reset=%S+%s*", pos)
	if reset then pos = pos + #reset end
	local rest = clause:sub(pos):gsub("[^,]+", function(item) return TranslateItem(item, lookup) end)
	return clause:sub(1, pos - 1) .. rest
end

local function TranslateLine(line, commands, lookup)
	local command, args = line:match("^(%s*[#/]%S+)(.*)$")
	if not command or not commands[command:match("%S+"):lower()] then return line end
	local cr = args:match("\r$") or ""
	if cr ~= "" then args = args:sub(1, -2) end
	return command .. args:gsub("[^;]+", function(clause) return TranslateClause(clause, lookup) end) .. cr
end

function ns.TranslateMacro(body, commands, lookup)
	if not body then return body end
	return (body:gsub("[^\n]+", function(line) return TranslateLine(line, commands, lookup) end))
end
