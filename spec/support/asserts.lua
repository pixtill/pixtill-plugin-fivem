local ok, luassert = pcall(require, "luassert")
local assert = ok and luassert or assert

local Asserts = {}

function Asserts.errorContains(fn, needle)
    local ok, err = pcall(fn)
    assert.is_false(ok, "expected an error, but none was raised")
    assert.is_true(
        tostring(err):find(needle, 1, true) ~= nil,
        "error did not contain '" .. needle .. "':\n  " .. tostring(err))
end

return Asserts
