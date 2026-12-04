local passed, failed = 0, 0
local current = "?"

ns = {}
run = {}

function run.load(path)
	local chunk = assert(loadfile(path))
	chunk("BetterLanguage", ns)
end

function test(name, fn)
	current = name
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
	else
		failed = failed + 1
		print("FAIL " .. name .. ": " .. tostring(err))
	end
end

function eq(actual, expected)
	if actual ~= expected then
		error(("expected %q, got %q"):format(tostring(expected), tostring(actual)), 2)
	end
end

test("runner works", function() eq(1 + 1, 2) end)

local files = { "tests/test_links.lua", "tests/test_stats.lua", "tests/test_data.lua", "tests/test_who.lua", "tests/test_macros.lua" }
for _, f in ipairs(files) do
	local chunk = loadfile(f)
	if chunk then chunk() end
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
