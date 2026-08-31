local CitizenConfigProvider = require("pixtill.infrastructure.config.citizen_config_provider")
local CitizenPlayerAccessor = require("pixtill.infrastructure.player.citizen_player_accessor")
local CitizenCommandDispatcher = require("pixtill.infrastructure.command.citizen_command_dispatcher")
local ConsoleCommand = require("pixtill.domain.console_command")
local PlayerIdentifier = require("pixtill.domain.player_identifier")

local function convarsFrom(map)
    return function(name, default)
        local v = map[name]
        if v == nil then return default end
        return v
    end
end

describe("CitizenConfigProvider", function()
    it("reads secrets from convars and applies defaults", function()
        local provider = CitizenConfigProvider.new(convarsFrom({
            pixtill_apiKey = "secret",
            pixtill_serverUuid = "3f2504e0-4f89-41d3-9a0c-0305e82c3301",
        }))
        local config = provider:load()
        assert.equal("secret", config:apiKey():value())
        assert.is_true(config:isConfigured())
        assert.equal(30000, config:pollInterval():toMillis())
    end)

    it("lets a convar override config.lua for non-secret settings", function()
        local provider = CitizenConfigProvider.new(
            convarsFrom({ pixtill_pollInterval = "2m" }),
            { apiUrl = "https://config.example/v1", pollInterval = "30s" })
        local config = provider:load()
        assert.equal("https://config.example/v1", config:apiUrl():value())
        assert.equal(120000, config:pollInterval():toMillis())
    end)

    it("is not configured when secret convars are empty", function()
        local provider = CitizenConfigProvider.new(convarsFrom({}))
        assert.is_false(provider:load():isConfigured())
    end)
end)

describe("CitizenPlayerAccessor", function()
    local identifiers = {
        ["1"] = { "steam:110", "license:aaa" },
        ["2"] = { "license:bbb", "discord:9" },
    }
    local accessor = CitizenPlayerAccessor.new(
        function() return { "1", "2" } end,
        function(source) return identifiers[source] end)

    it("finds a player by any identifier", function()
        assert.is_true(accessor:isOnline(PlayerIdentifier.of("license:bbb")))
        assert.is_true(accessor:isOnline(PlayerIdentifier.of("steam:110")))
    end)

    it("returns false when nobody matches", function()
        assert.is_false(accessor:isOnline(PlayerIdentifier.of("license:zzz")))
    end)
end)

describe("CitizenCommandDispatcher", function()
    it("passes the validated command string to the native", function()
        local seen
        local dispatcher = CitizenCommandDispatcher.new(function(cmd) seen = cmd end)
        dispatcher:dispatch(ConsoleCommand.of("/give money 100"))
        assert.equal("give money 100", seen)
    end)
end)
