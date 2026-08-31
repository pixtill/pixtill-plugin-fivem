local IdentifierMatch = {}

function IdentifierMatch.matches(identifiers, target)
    local wanted = target:value():lower()
    for _, identifier in ipairs(identifiers or {}) do
        if type(identifier) == "string" and identifier:lower() == wanted then
            return true
        end
    end
    return false
end

return IdentifierMatch
