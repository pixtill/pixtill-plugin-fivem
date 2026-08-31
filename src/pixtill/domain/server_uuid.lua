local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local UUID_PATTERN =
    "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"

local ServerUuid = ValueObject.define({
    normalize = function(raw)
        if type(raw) ~= "string" then
            Errors.invalid("serverUuid must be a string.")
        end
        local trimmed = raw:match("^%s*(.-)%s*$")
        if trimmed == "" then
            Errors.invalid("serverUuid must not be empty.")
        end
        local lower = trimmed:lower()
        if not lower:match(UUID_PATTERN) then
            Errors.invalid("serverUuid is not a valid UUID: " .. trimmed)
        end
        return lower
    end,
})

return ServerUuid
