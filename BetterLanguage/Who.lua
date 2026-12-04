local _, ns = ...

local MAX_WORDS = 5

function ns.TranslateWhoQuery(text, tags, toSpanish)
	local out, i = {}, 1
	while i <= #text do
		local space = text:match("^%s+", i)
		if space then
			table.insert(out, space)
			i = i + #space
		else
			local tag = text:match("^(%a)%-", i)
			local kind = tag and tags[tag:lower()] and tag:lower()
			if kind then i = i + 2 end
			local value, quoted
			if text:sub(i, i) == '"' then
				local close = text:find('"', i + 1, true) or (#text + 1)
				value, quoted = text:sub(i + 1, close - 1), true
				i = close + 1
			else
				value = text:match('^[^%s"]*', i)
				i = i + math.max(#value, 1)
				if value == "" then value = text:sub(i - 1, i - 1) end
			end
			local spanish
			if value ~= "" and kind ~= "n" and kind ~= "g" then spanish = toSpanish(value, kind) end
			local shown = spanish or value
			if quoted or shown:find("%s") then shown = '"' .. shown .. '"' end
			table.insert(out, (kind and tags[kind] or "") .. shown)
		end
	end
	return table.concat(out)
end

local function TranslateWords(segment, toEnglish)
	local words = {}
	for word in segment:gmatch("%S+") do table.insert(words, word) end
	local out, i = {}, 1
	while i <= #words do
		local found
		for n = math.min(MAX_WORDS, #words - i + 1), 1, -1 do
			local english = toEnglish(table.concat(words, " ", i, i + n - 1))
			if english then
				found = n
				table.insert(out, english)
				break
			end
		end
		if found then
			i = i + found
		else
			table.insert(out, words[i])
			i = i + 1
		end
	end
	return table.concat(out, " ")
end

function ns.TranslateWhoLine(text, raceOrClassToEnglish, zoneToEnglish)
	if not text or not text:find("|Hplayer:", 1, true) then return text end
	local head, body = text:match("^(.*|Hplayer:.-|h.-|h)(.*)$")
	if not body or not body:find("%d") then return text end
	local lead, middle, rest = body:match("^(%p*%s*)(.-)( <.*)$")
	if not middle then lead, middle, rest = body:match("^(%p*%s*)(.-)( %- .*)$") end
	if not middle then return text end
	local before, zone = rest:match("^(.* %- )(.-)$")
	if before then rest = before .. (zoneToEnglish(zone) or zone) end
	return head .. lead .. TranslateWords(middle, raceOrClassToEnglish) .. rest
end
