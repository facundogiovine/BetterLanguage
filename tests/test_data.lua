for _, name in ipairs({ "Build", "Items", "ItemLines", "Quests", "Spells", "Strings" }) do
	run.load("BetterLanguage/Data/" .. name .. ".lua")
end

local function Count(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end

test("built-in build", function() eq(ns.BUILTIN.build, "71139") end)
test("built-in item", function() eq(ns.BUILTIN.items[2589], "Linen Cloth") end)
test("built-in harvested quest", function() eq(ns.BUILTIN.quests[2], "Sharptalon's Claw") end)
test("built-in questie quest", function() eq(ns.BUILTIN.quests[7043], "You're a Mean One...") end)
test("server name wins", function() eq(ns.BUILTIN.quests[174], "Look to the Stars") end)
test("built-in counts", function()
	eq(Count(ns.BUILTIN.items) > 24000, true)
	eq(Count(ns.BUILTIN.quests) > 6000, true)
	eq(Count(ns.BUILTIN.spells) > 30000, true)
end)
test("built-in stat strings", function() eq(type(ns.BUILTIN.strings.ARMOR_TEMPLATE), "string") end)
