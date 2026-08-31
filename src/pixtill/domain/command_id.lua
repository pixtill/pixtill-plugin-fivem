local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local VALID_PATTERN = "^[%w:_.%-]+$"
local MAX_LENGTH = 128

local CommandId = ValueObject.define({
    normalize = function(raw)
        if type(raw) ~= "string" then
            Errors.invalid("command id must be a string.")
        end
        local trimmed = raw:match("^%s*(.-)%s*$")
        if trimmed == "" then
            Errors.invalid("command id must not be empty.")
        end
        if #trimmed > MAX_LENGTH or not trimmed:match(VALID_PATTERN) then
            Errors.invalid("invalid command id: " .. trimmed)
        end
        return trimmed
    end,
})

return CommandId
