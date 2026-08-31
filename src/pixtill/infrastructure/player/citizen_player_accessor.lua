local IdentifierMatch = require("pixtill.infrastructure.player.identifier_match")

local CitizenPlayerAccessor = {}
CitizenPlayerAccessor.__index = CitizenPlayerAccessor

function CitizenPlayerAccessor.new(getPlayers, getIdentifiers)
    return setmetatable({
        _getPlayers = getPlayers or GetPlayers,
        _getIdentifiers = getIdentifiers or GetPlayerIdentifiers,
    }, CitizenPlayerAccessor)
end

function CitizenPlayerAccessor:isOnline(player)
    for _, source in ipairs(self._getPlayers()) do
        if IdentifierMatch.matches(self._getIdentifiers(source), player) then
            return true
        end
    end
    return false
end

return CitizenPlayerAccessor
