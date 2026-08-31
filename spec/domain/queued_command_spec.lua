local QueuedCommand = require("pixtill.domain.queued_command")
local CommandId = require("pixtill.domain.command_id")
local ConsoleCommand = require("pixtill.domain.console_command")
local PlayerIdentifier = require("pixtill.domain.player_identifier")
local errorContains = require("support.asserts").errorContains

local id = CommandId.of("cmd-1")
local command = ConsoleCommand.of("give money 100")
local player = PlayerIdentifier.of("license:abc123")

local function online() return true end
local function offline() return false end

describe("QueuedCommand", function()
    it("requires id and command", function()
        errorContains(function() QueuedCommand.new(nil, command, nil, false) end, "id must not be nil")
        errorContains(function() QueuedCommand.new(id, nil, nil, false) end, "command must not be nil")
    end)

    it("exposes its fields", function()
        local cmd = QueuedCommand.new(id, command, player, true)
        assert.equal(id, cmd:id())
        assert.equal(command, cmd:command())
        assert.equal(player, cmd:player())
        assert.is_true(cmd:requiresPlayerOnline())
    end)

    it("is never blocked when it does not require an online player", function()
        local cmd = QueuedCommand.new(id, command, player, false)
        assert.is_false(cmd:isBlockedBy(offline))
    end)

    it("is never blocked when it has no target player", function()
        local cmd = QueuedCommand.new(id, command, nil, true)
        assert.is_false(cmd:isBlockedBy(offline))
    end)

    it("is blocked only when a required player is offline", function()
        local cmd = QueuedCommand.new(id, command, player, true)
        assert.is_false(cmd:isBlockedBy(online))
        assert.is_true(cmd:isBlockedBy(offline))
    end)

    it("passes the player identifier to the presence probe", function()
        local seen
        QueuedCommand.new(id, command, player, true):isBlockedBy(function(p)
            seen = p
            return true
        end)
        assert.is_true(seen == player)
    end)
end)
