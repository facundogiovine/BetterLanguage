run.load("BetterLanguage/Stats.lua")

local es = {
	ITEM_MOD_STAMINA = "%c%d Aguante",
	ARMOR_TEMPLATE = "%d armadura",
	DAMAGE_TEMPLATE = "%1$d - %2$d de daño",
	DPS_TEMPLATE = "(%.1f de daño por segundo)",
	ITEM_RESIST_SINGLE = "%c%d de resistencia a %s",
	SPELL_SCHOOL2_CAP = "Fuego",
	SPEED = "Velocidad",
	ITEM_SPELL_TRIGGER_ONEQUIP = "Equipar:",
	ITEM_SET_BONUS = "Bonif.: %s",
	ITEM_SET_BONUS_GRAY = "(%d) Bonif.: %s",
}
local en = {
	ITEM_MOD_STAMINA = "%c%d Stamina",
	ARMOR_TEMPLATE = "%d Armor",
	DAMAGE_TEMPLATE = "%d - %d Damage",
	DPS_TEMPLATE = "(%.1f damage per second)",
	ITEM_RESIST_SINGLE = "%c%d %s Resistance",
	SPELL_SCHOOL2_CAP = "Fire",
	SPEED = "Speed",
	ITEM_SPELL_TRIGGER_ONEQUIP = "Equip:",
	ITEM_SET_BONUS = "Set: %s",
	ITEM_SET_BONUS_GRAY = "(%d) Set: %s",
}
local r = ns.BuildStatRules(es, en)

test("sign and number", function() eq(ns.TranslateStatLine("+15 Aguante", r), "+15 Stamina") end)
test("negative", function() eq(ns.TranslateStatLine("-3 Aguante", r), "-3 Stamina") end)
test("plain", function() eq(ns.TranslateStatLine("120 armadura", r), "120 Armor") end)
test("positional", function() eq(ns.TranslateStatLine("41 - 77 de daño", r), "41 - 77 Damage") end)
test("decimal", function() eq(ns.TranslateStatLine("(23.4 de daño por segundo)", r), "(23.4 damage per second)") end)
test("decimal comma", function() eq(ns.TranslateStatLine("(23,4 de daño por segundo)", r), "(23,4 damage per second)") end)
test("school name", function() eq(ns.TranslateStatLine("+10 de resistencia a Fuego", r), "+10 Fire Resistance") end)
test("speed", function() eq(ns.TranslateStatLine("Velocidad 2.60", r), "Speed 2.60") end)
test("no match", function() eq(ns.TranslateStatLine("Ligado al recogerlo", r), nil) end)
test("whole line only", function() eq(ns.TranslateStatLine("Equipar: +15 Aguante extra", r), nil) end)
test("set bonus not a rule", function() eq(ns.TranslateStatLine("Bonif.: algo", r), nil) end)

test("template without words ignored", function()
	local rules = ns.BuildStatRules({ ITEM_MOD_X = "%s", ITEM_MOD_Y = "%s %s" }, { ITEM_MOD_X = "%s!", ITEM_MOD_Y = "%s - %s" })
	eq(ns.TranslateStatLine("Ligado al recogerlo", rules), nil)
end)

test("line kind trigger", function() eq(ns.LineKind("Equipar: Aumenta algo.", es), "special") end)
test("line kind set", function() eq(ns.LineKind("Bonif.: algo", es), "special") end)
test("line kind set gray", function() eq(ns.LineKind("(3) Bonif.: algo", es), "special") end)
test("line kind other", function() eq(ns.LineKind("+15 Aguante", es), nil) end)

test("collect stat globals", function()
	local got = ns.CollectStatGlobals({ ITEM_MOD_AGILITY = "%c%d Agility", ARMOR_TEMPLATE = "%d Armor", FOO = "x", ITEM_MOD_X = 5 })
	eq(got.ITEM_MOD_AGILITY, "%c%d Agility")
	eq(got.ARMOR_TEMPLATE, "%d Armor")
	eq(got.FOO, nil)
	eq(got.ITEM_MOD_X, nil)
end)
