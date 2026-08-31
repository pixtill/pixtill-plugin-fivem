local ConfigMapper = require("pixtill.infrastructure.config.config_mapper")
local errorContains = require("support.asserts").errorContains

describe("ConfigMapper.fromRaw", function()
    it("builds a fully configured object", function()
        local config = ConfigMapper.fromRaw({
            apiUrl = "https://example.com/v1",
            apiKey = "secret",
            serverUuid = "3f2504e0-4f89-41d3-9a0c-0305e82c3301",
            pollInterval = "1m",
            debug = "true",
        })
        assert.equal("https://example.com/v1", config:apiUrl():value())
        assert.equal("secret", config:apiKey():value())
        assert.equal(60000, config:pollInterval():toMillis())
        assert.is_true(config:debug())
        assert.is_true(config:isConfigured())
    end)

    it("applies defaults for apiUrl and pollInterval", function()
        local config = ConfigMapper.fromRaw({ apiKey = "k", serverUuid = "3f2504e0-4f89-41d3-9a0c-0305e82c3301" })
        assert.equal(ConfigMapper.DEFAULT_API_URL, config:apiUrl():value())
        assert.equal(30000, config:pollInterval():toMillis())
    end)

    it("treats blank credentials as not configured", function()
        local config = ConfigMapper.fromRaw({ apiKey = "   ", serverUuid = "" })
        assert.is_nil(config:apiKey())
        assert.is_nil(config:serverUuid())
        assert.is_false(config:isConfigured())
    end)

    it("parses common truthy debug spellings", function()
        assert.is_true(ConfigMapper.fromRaw({ debug = "1" }):debug())
        assert.is_true(ConfigMapper.fromRaw({ debug = "yes" }):debug())
        assert.is_true(ConfigMapper.fromRaw({ debug = true }):debug())
        assert.is_false(ConfigMapper.fromRaw({ debug = "false" }):debug())
        assert.is_false(ConfigMapper.fromRaw({}):debug())
    end)

    it("propagates domain validation errors for malformed values", function()
        errorContains(function()
            ConfigMapper.fromRaw({ apiKey = "k", serverUuid = "not-a-uuid" })
        end, "not a valid UUID")
    end)
end)
