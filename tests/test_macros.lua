run.load("BetterLanguage/Macros.lua")

local COMMANDS = { ["#showtooltip"] = true, ["#show"] = true, ["/cast"] = true, ["/use"] = true, ["/castsequence"] = true }
local NAMES = {
	["Arcane Shot"] = "Tiro Arcano", ["Serpent Sting"] = "Picadura de serpiente", ["Auto Shot"] = "Disparo automático",
	["Hearthstone"] = "Piedra de hogar",
}
local function toLocal(name) return NAMES[name] end

test("macro basic lines", function()
	eq(ns.TranslateMacro("#showtooltip Arcane Shot\n/cast Arcane Shot\n/petattack", COMMANDS, toLocal),
		"#showtooltip Tiro Arcano\n/cast Tiro Arcano\n/petattack")
end)

test("macro conditions and alternatives", function()
	eq(ns.TranslateMacro("/cast [mod:shift,@focus] Arcane Shot; Serpent Sting", COMMANDS, toLocal),
		"/cast [mod:shift,@focus] Tiro Arcano; Picadura de serpiente")
end)

test("macro several condition blocks", function()
	eq(ns.TranslateMacro("/cast [harm][@target] Arcane Shot", COMMANDS, toLocal), "/cast [harm][@target] Tiro Arcano")
end)

test("macro castsequence with reset", function()
	eq(ns.TranslateMacro("/castsequence reset=target/5 Serpent Sting, Arcane Shot", COMMANDS, toLocal),
		"/castsequence reset=target/5 Picadura de serpiente, Tiro Arcano")
end)

test("macro bang prefix", function()
	eq(ns.TranslateMacro("/cast !Auto Shot", COMMANDS, toLocal), "/cast !Disparo automático")
end)

test("macro use item and slot", function()
	eq(ns.TranslateMacro("/use Hearthstone\n/use 13", COMMANDS, toLocal), "/use Piedra de hogar\n/use 13")
end)

test("macro other commands untouched", function()
	eq(ns.TranslateMacro("/say Arcane Shot", COMMANDS, toLocal), "/say Arcane Shot")
end)

test("macro unknown name kept", function()
	eq(ns.TranslateMacro("/cast Tiro Arcano", COMMANDS, toLocal), "/cast Tiro Arcano")
end)

test("macro command case insensitive", function()
	eq(ns.TranslateMacro("/CAST Arcane Shot", COMMANDS, toLocal), "/CAST Tiro Arcano")
end)

test("macro crlf kept", function()
	eq(ns.TranslateMacro("/cast Arcane Shot\r\n/cast Auto Shot", COMMANDS, toLocal), "/cast Tiro Arcano\r\n/cast Disparo automático")
end)

test("rank translated", function()
	eq(ns.WithRank("Arcane Shot(Rank 2)", toLocal, "Rank", "Rango"), "Tiro Arcano(Rango 2)")
end)

test("rank with space", function()
	eq(ns.WithRank("Arcane Shot (Rank 2)", toLocal, "Rank", "Rango"), "Tiro Arcano(Rango 2)")
end)

test("rank plain name", function()
	eq(ns.WithRank("Arcane Shot", toLocal, "Rank", "Rango"), "Tiro Arcano")
end)

test("rank unknown", function()
	eq(ns.WithRank("Nada(Rank 2)", toLocal, "Rank", "Rango"), nil)
end)
