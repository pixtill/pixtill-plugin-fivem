local PixtillPlugin = require("pixtill.application.pixtill_plugin")
local PixtillConfiguration = require("pixtill.domain.pixtill_configuration")
local Fakes = require("support.fakes")
local ApiKey = require("pixtill.domain.api_key")
local ApiUrl = require("pixtill.domain.api_url")
local ServerUuid = require("pixtill.domain.server_uuid")
local PollInterval = require("pixtill.domain.poll_interval")

local function config(overrides)
    overrides = overrides or {}
    return PixtillConfiguration.new({
        apiUrl = ApiUrl.of(overrides.apiUrl or "https://api.pixtill.com/v1"),
        apiKey = overrides.apiKey == nil and ApiKey.of("secret") or overrides.apiKey or nil,
        serverUuid = overrides.serverUuid == nil
            and ServerUuid.of("3f2504e0-4f89-41d3-9a0c-0305e82c3301") or overrides.serverUuid or nil,
        pollInterval = PollInterval.of(overrides.pollInterval or "30s"),
        debug = overrides.debug or false,
    })
end

local function build(cfg, raises)
    local logger = Fakes.logger()
    local scheduler = Fakes.scheduler()
    local client = Fakes.apiClient()
    local factory = Fakes.apiClientFactory(client)
    local plugin = PixtillPlugin.new({
        platform = Fakes.platform(),
        logger = logger,
        configProvider = Fakes.configProvider(cfg, raises),
        scheduler = scheduler,
        players = Fakes.players(),
        dispatcher = Fakes.dispatcher(),
        apiClientFactory = factory,
    })
    return plugin, { logger = logger, scheduler = scheduler, client = client, factory = factory }
end

local function hasMatch(list, needle)
    for _, m in ipairs(list) do if m:find(needle, 1, true) then return true end end
    return false
end

describe("PixtillPlugin lifecycle", function()
    it("schedules polling with the configured interval when fully configured", function()
        local plugin, ctx = build(config())
        plugin:onEnable()
        assert.equal(1, ctx.factory.creates)
        assert.equal(30000, ctx.scheduler.interval:toMillis())
        assert.is_not_nil(ctx.scheduler.task)
    end)

    it("propagates debug setting to the logger", function()
        local plugin, ctx = build(config({ debug = true }))
        plugin:onEnable()
        assert.is_true(ctx.logger.debugEnabled)
    end)

    it("does not start polling when credentials are missing", function()
        local plugin, ctx = build(config({ apiKey = false }))
        plugin:onEnable()
        assert.equal(0, ctx.factory.creates)
        assert.is_nil(ctx.scheduler.task)
        assert.is_true(hasMatch(ctx.logger.errors, "requires configuration"))
    end)

    it("warns when the API URL is not HTTPS", function()
        local plugin, ctx = build(config({ apiUrl = "http://api.pixtill.com/v1" }))
        plugin:onEnable()
        assert.is_true(hasMatch(ctx.logger.errors, "SECURITY WARNING"))
    end)

    it("does not warn for loopback HTTP", function()
        local plugin, ctx = build(config({ apiUrl = "http://127.0.0.1:30120" }))
        plugin:onEnable()
        assert.is_false(hasMatch(ctx.logger.errors, "SECURITY WARNING"))
    end)

    it("reports a configuration error and idles when loading fails", function()
        local plugin, ctx = build(nil, "[pixtill:invalid] serverUuid is not a valid UUID: x")
        plugin:onEnable()
        assert.is_nil(ctx.scheduler.task)
        assert.is_true(hasMatch(ctx.logger.errors, "configuration error"))
    end)

    it("cancels the task and closes the client on disable", function()
        local plugin, ctx = build(config())
        plugin:onEnable()
        plugin:onDisable()
        assert.is_true(ctx.scheduler.cancelled)
        assert.is_true(ctx.client.closed)
    end)

    it("restarts polling on reload", function()
        local plugin, ctx = build(config())
        plugin:onEnable()
        plugin:reload()
        assert.is_true(ctx.scheduler.cancelled)
        assert.equal(2, ctx.factory.creates)
    end)

    it("runs a poll cycle when the scheduler ticks", function()
        local plugin, ctx = build(config())
        plugin:onEnable()
        ctx.scheduler:tick()
        assert.equal(1, ctx.client.claimCalls)
    end)
end)
