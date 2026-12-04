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

test("replace plain no match", function()
	eq(ns.ReplacePlain("abc", "zz", "y"), "abc")
end)
