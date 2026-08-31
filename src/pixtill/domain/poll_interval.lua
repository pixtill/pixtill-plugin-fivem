local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local MIN_MILLIS = 5000

local UNIT_MILLIS = {
    ms = 1,
    s = 1000,
    m = 60 * 1000,
    h = 60 * 60 * 1000,
}

local function parseToMillis(raw)
    if type(raw) == "number" then
        return math.floor(raw * 1000)
    end
    if type(raw) ~= "string" then
        Errors.invalid("pollInterval must be a string or number.")
    end

    local text = raw:match("^%s*(.-)%s*$"):lower()
    if text == "" then
        Errors.invalid("pollInterval must not be empty.")
    end

    if text:match("^%d+$") then
        return tonumber(text) * 1000
    end

    local total = 0
    local matched = false
    local cursor = 1
    while cursor <= #text do
        local amount, unit, nextCursor = text:match("^(%d+)(%a+)()", cursor)
        if not amount then
            Errors.invalid("pollInterval has invalid syntax: " .. raw)
        end
        local unitMillis = UNIT_MILLIS[unit]
        if not unitMillis then
            Errors.invalid("pollInterval has an unknown unit '" .. unit .. "': " .. raw)
        end
        total = total + tonumber(amount) * unitMillis
        matched = true
        cursor = nextCursor
    end

    if not matched then
        Errors.invalid("pollInterval has invalid syntax: " .. raw)
    end
    return total
end

local PollInterval, class = ValueObject.define({
    normalize = function(raw)
        local millis = parseToMillis(raw)
        if millis < MIN_MILLIS then
            return MIN_MILLIS
        end
        return millis
    end,
    tostring = function(value)
        return string.format("%dms", value)
    end,
})

PollInterval.MIN_MILLIS = MIN_MILLIS

function class:toMillis()
    return self._value
end

function class:toSeconds()
    return self._value / 1000
end

return PollInterval
