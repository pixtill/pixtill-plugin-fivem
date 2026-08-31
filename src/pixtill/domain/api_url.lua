local ValueObject = require("pixtill.support.value_object")
local Errors = require("pixtill.domain.errors")

local function stripTrailingSlashes(url)
    return (url:gsub("/+$", ""))
end

local ApiUrl, class = ValueObject.define({
    normalize = function(raw)
        if type(raw) ~= "string" then
            Errors.invalid("apiUrl must be a string.")
        end
        local trimmed = raw:match("^%s*(.-)%s*$")
        if trimmed == "" then
            Errors.invalid("apiUrl must not be empty.")
        end
        local scheme, rest = trimmed:match("^(%a[%w+.-]*)://(.+)$")
        if not scheme then
            Errors.invalid("apiUrl is not a valid URL: " .. trimmed)
        end
        local lower = scheme:lower()
        if lower ~= "http" and lower ~= "https" then
            Errors.invalid("apiUrl must use http or https: " .. trimmed)
        end
        if rest == "" then
            Errors.invalid("apiUrl is missing a host: " .. trimmed)
        end
        return stripTrailingSlashes(trimmed)
    end,
})

function class:isSecure()
    return self._value:lower():sub(1, #"https://") == "https://"
end

function class:isLoopback()
    local lower = self._value:lower()
    return lower:find("://localhost", 1, true) ~= nil
        or lower:find("://127.", 1, true) ~= nil
        or lower:find("://[::1]", 1, true) ~= nil
end

function class:resolve(path)
    if path == nil or path == "" then
        return self._value
    end
    if path:sub(1, 1) == "/" then
        return self._value .. path
    end
    return self._value .. "/" .. path
end

return ApiUrl
