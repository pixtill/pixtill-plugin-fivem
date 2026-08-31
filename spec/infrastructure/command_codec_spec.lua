local CommandCodec = require("pixtill.infrastructure.http.command_codec")
local CommandResult = require("pixtill.domain.command_result")
local CommandId = require("pixtill.domain.command_id")

describe("CommandCodec.decodeBatch", function()
    it("returns empty for nil or shapeless bodies", function()
        assert.same({}, CommandCodec.decodeBatch(nil))
        assert.same({}, CommandCodec.decodeBatch({}))
        assert.same({}, CommandCodec.decodeBatch({ commands = "nope" }))
    end)

    it("maps a well-formed command", function()
        local commands = CommandCodec.decodeBatch({
            commands = {
                { uuid = "c1", command = "give money 1", playerIdentifier = "license:abc", requiresOnlinePlayer = true },
            },
        })
        assert.equal(1, #commands)
        assert.equal("c1", commands[1]:id():value())
        assert.equal("give money 1", commands[1]:command():value())
        assert.equal("license:abc", commands[1]:player():value())
        assert.is_true(commands[1]:requiresPlayerOnline())
    end)

    it("treats a blank player identifier as none", function()
        local commands = CommandCodec.decodeBatch({
            commands = { { uuid = "c1", command = "say hi", playerIdentifier = "" } },
        })
        assert.is_nil(commands[1]:player())
    end)

    it("defaults requiresOnlinePlayer to true when absent", function()
        local commands = CommandCodec.decodeBatch({
            commands = { { uuid = "c1", command = "say hi" } },
        })
        assert.is_true(commands[1]:requiresPlayerOnline())
    end)

    it("skips malformed entries and reports them, keeping the good ones", function()
        local errors = {}
        local commands = CommandCodec.decodeBatch({
            commands = {
                { uuid = "c1", command = "ok" },
                { uuid = "", command = "bad-id" },
                { uuid = "c3", command = "" },
                { uuid = "c4", command = "also ok" },
            },
        }, function(m) errors[#errors + 1] = m end)
        assert.equal(2, #commands)
        assert.equal(2, #errors)
    end)
end)

describe("CommandCodec.encodeResults", function()
    it("encodes uuid and wire status", function()
        local payload = CommandCodec.encodeResults({ CommandResult.completed(CommandId.of("c1")) })
        assert.same({ results = { { uuid = "c1", status = "completed" } } }, payload)
    end)

    it("includes the error only for failed results", function()
        local payload = CommandCodec.encodeResults({
            CommandResult.failed(CommandId.of("c1"), "boom"),
            CommandResult.deferred(CommandId.of("c2")),
        })
        assert.equal("boom", payload.results[1].error)
        assert.equal("failed", payload.results[1].status)
        assert.is_nil(payload.results[2].error)
        assert.equal("deferred", payload.results[2].status)
    end)
end)
