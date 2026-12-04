run.load("BetterLanguage/Links.lua")

local function items(id) return ({ [2589] = "Linen Cloth" })[id] end
local function quests(id) return ({ [783] = "A Threat Within" })[id] end

test("item link", function()
	eq(ns.RewriteLinks("|cffffffff|Hitem:2589::::::::60:::::|h[Paño de lino]|h|r", items, quests),
		"|cffffffff|Hitem:2589::::::::60:::::|h[Linen Cloth]|h|r")
end)

test("quest link", function()
	eq(ns.RewriteLinks("|cffffff00|Hquest:783:1|h[Una amenaza interna]|h|r", items, quests),
		"|cffffff00|Hquest:783:1|h[A Threat Within]|h|r")
end)

test("unknown id untouched", function()
	local s = "|Hitem:99999|h[Algo]|h"
	eq(ns.RewriteLinks(s, items, quests), s)
end)

test("two links and text kept", function()
	eq(ns.RewriteLinks("Recibes: |Hitem:2589|h[Paño de lino]|hx2 y |Hitem:2589|h[Paño de lino]|h.", items, quests),
		"Recibes: |Hitem:2589|h[Linen Cloth]|hx2 y |Hitem:2589|h[Linen Cloth]|h.")
end)

test("no links", function()
	eq(ns.RewriteLinks("hola", items, quests), "hola")
end)

test("other link types untouched", function()
	local s = "|Hspell:133|h[Bola de fuego]|h"
	eq(ns.RewriteLinks(s, items, quests), s)
end)

test("name with percent sign", function()
	local function weird() return "100% Cloth" end
	eq(ns.RewriteLinks("|Hitem:1|h[x]|h", weird, quests), "|Hitem:1|h[100% Cloth]|h")
end)

test("replace plain keeps surroundings", function()
	eq(ns.ReplacePlain("  [10] Paño (x)", "Paño (x)", "Cloth"), "  [10] Cloth")
end)

local function toEnglish(name) return ({ ["Colmillo de lobo"] = "Wolf Fang" })[name] end

test("objective item", function()
	eq(ns.TranslateObjective("Colmillo de lobo: 3/8", toEnglish), "Wolf Fang: 3/8")
end)

test("tracker objective with dash", function()
	eq(ns.TranslateObjective(" - Colmillo de lobo: 3/8", toEnglish), " - Wolf Fang: 3/8")
end)

test("objective completed suffix", function()
	eq(ns.TranslateObjective("Colmillo de lobo: 8/8 (Completado)", toEnglish), "Wolf Fang: 8/8 (Completado)")
end)

test("objective not an item", function()
	eq(ns.TranslateObjective("Lobo asesinado: 3/8", toEnglish), "Lobo asesinado: 3/8")
end)

test("objective plain text", function()
	eq(ns.TranslateObjective("Habla con Marshal", toEnglish), "Habla con Marshal")
end)

local function questToEnglish(name) return ({ ["Una amenaza interna"] = "A Threat Within" })[name] end

test("text exact item", function()
	eq(ns.TranslateText("Colmillo de lobo", toEnglish, questToEnglish), "Wolf Fang")
end)

test("text colored item", function()
	eq(ns.TranslateText("|cff1eff00Colmillo de lobo|r", toEnglish, questToEnglish), "|cff1eff00Wolf Fang|r")
end)

test("text quest title", function()
	eq(ns.TranslateText("Una amenaza interna", toEnglish, questToEnglish), "A Threat Within")
end)

test("text objective", function()
	eq(ns.TranslateText("3/8 Colmillo de lobo", toEnglish, questToEnglish), "3/8 Wolf Fang")
end)

test("text unrelated", function()
	eq(ns.TranslateText("Habla con el lobo", toEnglish, questToEnglish), nil)
end)

local function spellLink(kind, id, shown)
	if kind == "spell" and id == 133 then return "Fireball" end
	if kind == "talent" and shown == "Ira" then return "Wrath" end
end

test("spell link", function()
	eq(ns.RewriteLinks("|cff71d5ff|Hspell:133:0|h[Bola de fuego]|h|r", items, quests, spellLink),
		"|cff71d5ff|Hspell:133:0|h[Fireball]|h|r")
end)

test("talent link uses shown name", function()
	eq(ns.RewriteLinks("|Htalent:999:1|h[Ira]|h", items, quests, spellLink), "|Htalent:999:1|h[Wrath]|h")
end)

test("spell link without handler untouched", function()
	local s = "|Hspell:133|h[Bola de fuego]|h"
	eq(ns.RewriteLinks(s, items, quests), s)
end)

test("profession link keeps prefix shape", function()
	local prefix = function(p) return ({ ["Alquimia"] = "Alchemy" })[p] end
	eq(ns.TranslateProfessionText("Alquimia: Transmutar: arcanita", "Transmutar: arcanita", "Transmute: Arcanite", prefix),
		"Alchemy: Transmute: Arcanite")
end)

test("profession link no prefix", function()
	eq(ns.TranslateProfessionText("Transmutar: arcanita", "Transmutar: arcanita", "Transmute: Arcanite", function() end),
		"Transmute: Arcanite")
end)

test("profession link unknown prefix kept", function()
	eq(ns.TranslateProfessionText("Foo: Transmutar: arcanita", "Transmutar: arcanita", "Transmute: Arcanite", function() end),
		"Foo: Transmute: Arcanite")
end)

test("profession link name mismatch", function()
	eq(ns.TranslateProfessionText("Algo distinto", "Transmutar: arcanita", "Transmute: Arcanite", function() end), nil)
end)

local function noPrefix() end

test("spell with rank dropped", function()
	eq(ns.TranslateProfessionText("Tiro Arcano (Rango 2)", "Tiro Arcano", "Arcane Shot", noPrefix), "Arcane Shot")
end)

test("spell with rank no space", function()
	eq(ns.TranslateProfessionText("Tiro Arcano(Rango 2)", "Tiro Arcano", "Arcane Shot", noPrefix), "Arcane Shot")
end)

test("spell with other subtext dropped", function()
	eq(ns.TranslateProfessionText("Regeneración (Pasivo racial)", "Regeneración", "Regeneration", noPrefix), "Regeneration")
end)

test("spell name with magic chars", function()
	eq(ns.TranslateProfessionText("Golpe (x) (Rango 1)", "Golpe (x)", "Strike (x)", noPrefix), "Strike (x)")
end)

test("text quest with level prefix", function()
	eq(ns.TranslateText("[15] Una amenaza interna", toEnglish, questToEnglish), "[15] A Threat Within")
end)

test("text quest with dungeon level prefix", function()
	eq(ns.TranslateText("[60D] Una amenaza interna", toEnglish, questToEnglish), "[60D] A Threat Within")
end)

test("text colored quest with level prefix", function()
	eq(ns.TranslateText("|cff00ff00[15] Una amenaza interna|r", toEnglish, questToEnglish), "|cff00ff00[15] A Threat Within|r")
end)

test("text tracker objective with dash", function()
	eq(ns.TranslateText("- Colmillo de lobo: 0/15", toEnglish, questToEnglish), "- Wolf Fang: 0/15")
end)

test("text quest requirement count", function()
	eq(ns.TranslateText(" - 1 x Colmillo de lobo", toEnglish, questToEnglish), " - 1 x Wolf Fang")
end)

test("text spell name", function()
	local function spells(name) return ({ ["Bola de fuego"] = "Fireball" })[name] end
	eq(ns.TranslateText("Bola de fuego", toEnglish, questToEnglish, spells), "Fireball")
end)

test("replace plain no match", function()
	eq(ns.ReplacePlain("abc", "zz", "y"), "abc")
end)
