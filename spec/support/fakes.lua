local PlayerIdentifier = require("pixtill.domain.player_identifier")

local Fakes = {}

function Fakes.logger()
    local self = { infos = {}, errors = {}, debugs = {}, debugEnabled = nil }
    function self:info(m) self.infos[#self.infos + 1] = m end
    function self:error(m) self.errors[#self.errors + 1] = m end
    function self:debug(m) self.debugs[#self.debugs + 1] = m end
    function self:setDebugEnabled(v) self.debugEnabled = v end
    return self
end

function Fakes.apiClient(opts)
    opts = opts or {}
    local self = { reported = {}, claimCalls = 0, closed = false }
    function self:claim(server, max)
        self.claimCalls = self.claimCalls + 1
        self.lastServer = server
        self.lastMax = max
        if opts.claimRaises then error(opts.claimRaises, 0) end
        return opts.claimReturns or {}
    end
    function self:report(server, results)
        if opts.reportRaises then error(opts.reportRaises, 0) end
        self.reported[#self.reported + 1] = results
    end
    function self:close() self.closed = true end
    return self
end

function Fakes.players(onlineValues)
    local online = {}
    for _, v in ipairs(onlineValues or {}) do online[v] = true end
    local self = {}
    function self:isOnline(player) return online[player:value()] == true end
    return self
end

function Fakes.dispatcher(opts)
    opts = opts or {}
    local self = { dispatched = {} }
    function self:dispatch(command)
        if opts.failOn and command:value() == opts.failOn then
            error("dispatch failed: " .. command:value(), 0)
        end
        self.dispatched[#self.dispatched + 1] = command:value()
    end
    return self
end

function Fakes.scheduler()
    local self = { cancelled = false }
    function self:scheduleRepeating(task, interval)
        self.task = task
        self.interval = interval
        local handle = { plugin = self }
        function handle:cancel() self.plugin.cancelled = true end
        return handle
    end
    function self:tick() self.task() end
    return self
end

function Fakes.configProvider(config, raises)
    local self = { loads = 0 }
    function self:load()
        self.loads = self.loads + 1
        if raises then error(raises, 0) end
        return config
    end
    return self
end

function Fakes.apiClientFactory(client)
    local self = { creates = 0 }
    function self:create(config, platform)
        self.creates = self.creates + 1
        self.lastConfig = config
        self.lastPlatform = platform
        return client
    end
    return self
end

function Fakes.platform()
    local self = {}
    function self:pluginVersion() return "1.0.0-test" end
    function self:engineName() return "FiveM" end
    function self:engineVersion() return "test-build" end
    return self
end

Fakes.player = PlayerIdentifier.of

return Fakes
