local CitizenApiClient = require("pixtill.infrastructure.http.citizen_api_client")

local CitizenApiClientFactory = {}
CitizenApiClientFactory.__index = CitizenApiClientFactory

function CitizenApiClientFactory.new(logger)
    return setmetatable({ _logger = logger }, CitizenApiClientFactory)
end

function CitizenApiClientFactory:create(config, platform)
    local headers = {
        ["Accept"] = "application/ld+json",
        ["Content-Type"] = "application/ld+json",
        ["X-API-Key"] = config:requireApiKey():value(),
        ["X-Plugin-Version"] = platform:pluginVersion(),
        ["X-Engine"] = platform:engineName(),
        ["X-Engine-Version"] = platform:engineVersion(),
    }
    return CitizenApiClient.new({
        apiUrl = config:apiUrl(),
        headers = headers,
        logger = self._logger,
        debug = config:debug(),
    })
end

return CitizenApiClientFactory
