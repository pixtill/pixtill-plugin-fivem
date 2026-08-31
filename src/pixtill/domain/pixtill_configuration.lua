local Errors = require("pixtill.domain.errors")

local PixtillConfiguration = {}
PixtillConfiguration.__index = PixtillConfiguration

function PixtillConfiguration.new(fields)
    if fields.apiUrl == nil then
        Errors.invalid("configuration: apiUrl is required.")
    end
    if fields.pollInterval == nil then
        Errors.invalid("configuration: pollInterval is required.")
    end
    return setmetatable({
        _apiUrl = fields.apiUrl,
        _apiKey = fields.apiKey,
        _serverUuid = fields.serverUuid,
        _pollInterval = fields.pollInterval,
        _debug = fields.debug and true or false,
    }, PixtillConfiguration)
end

function PixtillConfiguration:apiUrl() return self._apiUrl end
function PixtillConfiguration:apiKey() return self._apiKey end
function PixtillConfiguration:serverUuid() return self._serverUuid end
function PixtillConfiguration:pollInterval() return self._pollInterval end
function PixtillConfiguration:debug() return self._debug end

function PixtillConfiguration:isConfigured()
    return self._apiKey ~= nil and self._serverUuid ~= nil
end

function PixtillConfiguration:requireApiKey()
    if self._apiKey == nil then
        Errors.invalid("apiKey is missing in configuration.")
    end
    return self._apiKey
end

function PixtillConfiguration:requireServerUuid()
    if self._serverUuid == nil then
        Errors.invalid("serverUuid is missing in configuration.")
    end
    return self._serverUuid
end

return PixtillConfiguration
