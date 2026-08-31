local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local ApiKey, class = ValueObject.define({
    normalize = function(raw)
        if type(raw) ~= "string" then
            Errors.invalid("apiKey must be a string.")
        end
        local trimmed = raw:match("^%s*(.-)%s*$")
        if trimmed == "" then
            Errors.invalid("apiKey must not be empty.")
        end
        return trimmed
    end,
    tostring = function()
        return "ApiKey{****}"
    end,
})

function class:masked()
    local value = self._value
    if #value <= 4 then
        return "****"
    end
    return "****" .. value:sub(-4)
end

return ApiKey
