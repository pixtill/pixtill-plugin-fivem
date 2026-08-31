local ConfigMapper = require("pixtill.infrastructure.config.config_mapper")

local CitizenConfigProvider = {}
CitizenConfigProvider.__index = CitizenConfigProvider

function CitizenConfigProvider.new(getConvar, config)
    return setmetatable({
        _getConvar = getConvar or GetConvar,
        _config = config or {},
    }, CitizenConfigProvider)
end

function CitizenConfigProvider:_convar(name)
    local value = self._getConvar(name, "")
    if value ~= nil and value ~= "" then
        return value
    end
    return nil
end

function CitizenConfigProvider:_pick(convarName, configKey)
    return self:_convar(convarName) or self._config[configKey]
end

function CitizenConfigProvider:load()
    return ConfigMapper.fromRaw({
        apiUrl = self:_pick("pixtill_apiUrl", "apiUrl"),
        apiKey = self:_convar("pixtill_apiKey"),
        serverUuid = self:_convar("pixtill_serverUuid"),
        pollInterval = self:_pick("pixtill_pollInterval", "pollInterval"),
        debug = self:_pick("pixtill_debug", "debug"),
    })
end

return CitizenConfigProvider
