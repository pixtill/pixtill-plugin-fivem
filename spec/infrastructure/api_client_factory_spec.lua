local CitizenApiClientFactory = require("pixtill.infrastructure.http.citizen_api_client_factory")
local ConfigMapper = require("pixtill.infrastructure.config.config_mapper")
local Contracts = require("pixtill.port.contracts")
local Fakes = require("support.fakes")

describe("CitizenApiClientFactory", function()
    local function config()
        return ConfigMapper.fromRaw({
            apiKey = "secret",
            serverUuid = "3f2504e0-4f89-41d3-9a0c-0305e82c3301",
        })
    end

    it("creates a client satisfying the ApiClient contract", function()
        local factory = CitizenApiClientFactory.new(Fakes.logger())
        local client = factory:create(config(), Fakes.platform())
        assert.has_no.errors(function() Contracts.ensure("ApiClient", client) end)
    end)

    it("requires an api key to build the client", function()
        local factory = CitizenApiClientFactory.new(Fakes.logger())
        local unconfigured = ConfigMapper.fromRaw({})
        assert.has_error(function() factory:create(unconfigured, Fakes.platform()) end)
    end)
end)
