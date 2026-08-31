local Task = require("pixtill.application.process_command_queue_task")
local Fakes = require("support.fakes")
local QueuedCommand = require("pixtill.domain.queued_command")
local CommandId = require("pixtill.domain.command_id")
local ConsoleCommand = require("pixtill.domain.console_command")
local PlayerIdentifier = require("pixtill.domain.player_identifier")
local ServerUuid = require("pixtill.domain.server_uuid")
local CommandStatus = require("pixtill.domain.command_status")

local SERVER = ServerUuid.of("3f2504e0-4f89-41d3-9a0c-0305e82c3301")

local function command(id, cmd, player, requiresOnline)
    return QueuedCommand.new(
        CommandId.of(id),
        ConsoleCommand.of(cmd),
        player and PlayerIdentifier.of(player) or nil,
        requiresOnline or false)
end

local function build(overrides)
    overrides = overrides or {}
    local logger = overrides.logger or Fakes.logger()
    local apiClient = overrides.apiClient or Fakes.apiClient()
    local players = overrides.players or Fakes.players()
    local dispatcher = overrides.dispatcher or Fakes.dispatcher()
    local task = Task.new({
        logger = logger, apiClient = apiClient, players = players,
        dispatcher = dispatcher, server = SERVER,
    })
    return task, { logger = logger, apiClient = apiClient, players = players, dispatcher = dispatcher }
end

describe("ProcessCommandQueueTask", function()
    it("claims with the batch size and the configured server", function()
        local task, ctx = build()
        task:run()
        assert.equal(1, ctx.apiClient.claimCalls)
        assert.equal(SERVER, ctx.apiClient.lastServer)
        assert.equal(Task.CLAIM_BATCH_SIZE, ctx.apiClient.lastMax)
    end)

    it("does nothing but log when the API returns no commands", function()
        local task, ctx = build()
        task:run()
        assert.equal(0, #ctx.dispatcher.dispatched)
        assert.equal(0, #ctx.apiClient.reported)
    end)

    it("executes an unconditional command and reports completed", function()
        local apiClient = Fakes.apiClient({ claimReturns = { command("a", "give money 100") } })
        local task, ctx = build({ apiClient = apiClient })
        task:run()
        assert.same({ "give money 100" }, ctx.dispatcher.dispatched)
        assert.equal(1, #ctx.apiClient.reported)
        assert.equal(CommandStatus.COMPLETED, ctx.apiClient.reported[1][1]:status())
    end)

    it("executes a command whose required player is online", function()
        local apiClient = Fakes.apiClient({ claimReturns = { command("a", "kick foo", "license:abc", true) } })
        local task, ctx = build({ apiClient = apiClient, players = Fakes.players({ "license:abc" }) })
        task:run()
        assert.same({ "kick foo" }, ctx.dispatcher.dispatched)
        assert.equal(CommandStatus.COMPLETED, ctx.apiClient.reported[1][1]:status())
    end)

    it("defers a command whose required player is offline", function()
        local apiClient = Fakes.apiClient({ claimReturns = { command("a", "kick foo", "license:abc", true) } })
        local task, ctx = build({ apiClient = apiClient, players = Fakes.players({}) })
        task:run()
        assert.equal(0, #ctx.dispatcher.dispatched)
        assert.equal(CommandStatus.DEFERRED, ctx.apiClient.reported[1][1]:status())
    end)

    it("reports failed when the dispatcher raises", function()
        local apiClient = Fakes.apiClient({ claimReturns = { command("a", "boom") } })
        local task, ctx = build({ apiClient = apiClient, dispatcher = Fakes.dispatcher({ failOn = "boom" }) })
        task:run()
        local result = ctx.apiClient.reported[1][1]
        assert.equal(CommandStatus.FAILED, result:status())
        assert.is_not_nil(result:error())
    end)

    it("swallows a claim failure and skips reporting", function()
        local apiClient = Fakes.apiClient({ claimRaises = "network down" })
        local task, ctx = build({ apiClient = apiClient })
        task:run()
        assert.equal(1, #ctx.logger.errors)
        assert.equal(0, #ctx.apiClient.reported)
    end)

    it("swallows a report failure without raising", function()
        local apiClient = Fakes.apiClient({ claimReturns = { command("a", "give money 1") }, reportRaises = "500" })
        local task, ctx = build({ apiClient = apiClient })
        assert.has_no.errors(function() task:run() end)
        assert.equal(1, #ctx.logger.errors)
    end)

    it("announces a deferral once, then drops to debug on repeat", function()
        local apiClient = Fakes.apiClient({ claimReturns = { command("a", "kick foo", "license:abc", true) } })
        local task, ctx = build({ apiClient = apiClient, players = Fakes.players({}) })
        task:run()
        task:run()
        local infoDeferrals = 0
        for _, m in ipairs(ctx.logger.infos) do
            if m:find("deferred until") then infoDeferrals = infoDeferrals + 1 end
        end
        assert.equal(1, infoDeferrals)
        local debugWaits = 0
        for _, m in ipairs(ctx.logger.debugs) do
            if m:find("Still waiting") then debugWaits = debugWaits + 1 end
        end
        assert.equal(1, debugWaits)
    end)
end)
