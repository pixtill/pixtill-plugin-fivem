local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local VALID_PATTERN = "^[%w_.:%-]+$"
local MIN_LENGTH = 3
local MAX_LENGTH = 128

local PlayerIdentifier, class = ValueObject.define({
    normalize = function(raw)
        if type(raw) ~= "string" then
            Errors.invalid("player identifier must be a string.")
        end
        local trimmed = raw:match("^%s*(.-)%s*$")
        if trimmed == "" then
            Errors.invalid("player identifier must not be empty.")
        end
        if #trimmed < MIN_LENGTH or #trimmed > MAX_LENGTH then
            Errors.invalid("player identifier has invalid length: " .. trimmed)
        end
        if not trimmed:match(VALID_PATTERN) then
            Errors.invalid("invalid player identifier: " .. trimmed)
        end
        return trimmed
    end,
})

function class:equalsIgnoreCase(other)
    return other ~= nil and self._value:lower() == other:value():lower()
end

return PlayerIdentifier
