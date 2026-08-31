local CommandResult = require("pixtill.domain.command_result")
local CommandStatus = require("pixtill.domain.command_status")
local CommandId = require("pixtill.domain.command_id")
local errorContains = require("support.asserts").errorContains

describe("CommandResult", function()
    local id = CommandId.of("cmd-1")

    it("builds a completed result", function()
        local result = CommandResult.completed(id)
        assert.equal(CommandStatus.COMPLETED, result:status())
        assert.is_nil(result:error())
    end)

    it("builds a failed result carrying the error", function()
        local result = CommandResult.failed(id, "boom")
        assert.equal(CommandStatus.FAILED, result:status())
        assert.equal("boom", result:error())
    end)

    it("builds a deferred result", function()
        local result = CommandResult.deferred(id)
        assert.equal(CommandStatus.DEFERRED, result:status())
        assert.is_nil(result:error())
    end)

    it("requires an id", function()
        errorContains(function() CommandResult.completed(nil) end, "id must not be nil")
    end)

    it("compares by id, status and error", function()
        assert.is_true(CommandResult.completed(id) == CommandResult.completed(id))
        assert.is_false(CommandResult.completed(id) == CommandResult.failed(id, "x"))
    end)

    it("exposes the wire status string", function()
        assert.equal("completed", CommandResult.completed(id):status().wire)
        assert.equal("failed", CommandResult.failed(id, "x"):status().wire)
        assert.equal("deferred", CommandResult.deferred(id):status().wire)
    end)
end)
