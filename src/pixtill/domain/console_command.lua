local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local ConsoleCommand = ValueObject.define({
    normalize = function(raw)
        if type(raw) ~= "string" then
            Errors.invalid("command must be a string.")
        end
        local normalized = raw:match("^%s*(.-)%s*$")
        if normalized == "" then
            Errors.invalid("command must not be empty.")
        end
        while normalized:sub(1, 1) == "/" do
            normalized = normalized:sub(2):match("^%s*(.-)%s*$")
        end
        if normalized == "" then
            Errors.invalid("command must not consist only of '/'.")
        end
        for index = 1, #normalized do
            local byte = normalized:byte(index)
            if byte < 0x20 or byte == 0x7F then
                Errors.invalid("command must not contain control characters.")
            end
        end
        return normalized
    end,
})

return ConsoleCommand
