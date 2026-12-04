run.load("BetterLanguage/Who.lua")

local TAGS = { n = "n-", z = "z-", r = "r-", c = "c-", g = "h-" }
local SPANISH = {
	r = { undead = "No-muerto", ["night elf"] = "Elfo de la noche" },
	c = { rogue = "Pícaro", warrior = "Guerrero" },
	z = { ["the barrens"] = "Los Baldíos", orgrimmar = "Orgrimmar", ["stormwind city"] = "Ciudad de Ventormenta" },
}
local function toSpanish(value, kind)
	local key = value:lower()
	if kind then return SPANISH[kind] and SPANISH[kind][key] end
	return SPANISH.r[key] or SPANISH.c[key] or SPANISH.z[key]
end

test("who race quoted", function()
	eq(ns.TranslateWhoQuery('r-"undead"', TAGS, toSpanish), 'r-"No-muerto"')
end)

test("who race bare", function()
	eq(ns.TranslateWhoQuery("r-Undead", TAGS, toSpanish), "r-No-muerto")
end)

test("who zone and level", function()
	eq(ns.TranslateWhoQuery('z-"The Barrens" 10-20', TAGS, toSpanish), 'z-"Los Baldíos" 10-20')
end)

test("who class and race together", function()
	eq(ns.TranslateWhoQuery('60 c-"Rogue" r-"Night Elf"', TAGS, toSpanish), '60 c-"Pícaro" r-"Elfo de la noche"')
end)

test("who bare word any kind", function()
	eq(ns.TranslateWhoQuery("warrior", TAGS, toSpanish), "Guerrero")
end)

test("who bare word becoming two words gets quotes", function()
	eq(ns.TranslateWhoQuery("r-nightelf", TAGS, toSpanish), "r-nightelf")
	eq(ns.TranslateWhoQuery('z-"stormwind city"', TAGS, toSpanish), 'z-"Ciudad de Ventormenta"')
end)

test("who name filter untouched", function()
	eq(ns.TranslateWhoQuery('n-"Undead"', TAGS, toSpanish), 'n-"Undead"')
end)

test("who guild tag localized", function()
	eq(ns.TranslateWhoQuery('g-"Rogue Squad"', TAGS, toSpanish), 'h-"Rogue Squad"')
end)

test("who race tag only matches races", function()
	eq(ns.TranslateWhoQuery("r-warrior", TAGS, toSpanish), "r-warrior")
end)

test("who spanish input untouched", function()
	eq(ns.TranslateWhoQuery('r-"no-muerto"', TAGS, toSpanish), 'r-"no-muerto"')
end)

test("who empty", function()
	eq(ns.TranslateWhoQuery("", TAGS, toSpanish), "")
end)

local ENGLISH = {
	["No-muerto"] = "Undead", ["No-muerta"] = "Undead", ["Elfo de la noche"] = "Night Elf",
	["Guerrero"] = "Warrior", ["Pícaro"] = "Rogue",
}
local ZONES = { ["Los Baldíos"] = "The Barrens" }
local function raceOrClass(s) return ENGLISH[s] end
local function zone(s) return ZONES[s] end

test("who result line", function()
	eq(ns.TranslateWhoLine("|Hplayer:Taziko|h[Taziko]|h: Nivel 60 No-muerto Guerrero - Los Baldíos", raceOrClass, zone),
		"|Hplayer:Taziko|h[Taziko]|h: Nivel 60 Undead Warrior - The Barrens")
end)

test("who result line with guild and multiword race", function()
	eq(ns.TranslateWhoLine("|Hplayer:Ana|h[Ana]|h: Nivel 12 Elfo de la noche Pícaro <No-muerto Club> - Los Baldíos", raceOrClass, zone),
		"|Hplayer:Ana|h[Ana]|h: Nivel 12 Night Elf Rogue <No-muerto Club> - The Barrens")
end)

test("who result line unknown zone kept", function()
	eq(ns.TranslateWhoLine("|Hplayer:A|h[A]|h: Nivel 5 No-muerta Guerrero - Sitio raro", raceOrClass, zone),
		"|Hplayer:A|h[A]|h: Nivel 5 Undead Warrior - Sitio raro")
end)

test("who result ignores lines without level", function()
	local s = "|Hplayer:A|h[A]|h se ha conectado."
	eq(ns.TranslateWhoLine(s, raceOrClass, zone), s)
end)

test("who result ignores plain lines", function()
	eq(ns.TranslateWhoLine("3 jugadores en total", raceOrClass, zone), "3 jugadores en total")
end)
