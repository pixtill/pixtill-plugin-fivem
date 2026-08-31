local Errors = require("pixtill.domain.errors")
local ProcessCommandQueueTask = require("pixtill.application.process_command_queue_task")

local PixtillPlugin = {}
PixtillPlugin.__index = PixtillPlugin

function PixtillPlugin.new(deps)
    return setmetatable({
        _platform = deps.platform,
        _logger = deps.logger,
        _configProvider = deps.configProvider,
        _scheduler = deps.scheduler,
        _players = deps.players,
        _dispatcher = deps.dispatcher,
        _apiClientFactory = deps.apiClientFactory,
        _handle = nil,
        _client = nil,
        _configuration = nil,
    }, PixtillPlugin)
end

function PixtillPlugin:onEnable()
    self:_start()
end

function PixtillPlugin:onDisable()
    self:_stop()
end

function PixtillPlugin:reload()
    self._logger:info("Reloading Pixtill configuration...")
    self:_stop()
    self:_start()
end

function PixtillPlugin:configuration()
    return self._configuration
end

function PixtillPlugin:_start()
    local ok, configOrErr = pcall(function()
        return self._configProvider:load()
    end)
    if not ok then
        if Errors.isInvalid(configOrErr) then
            self._logger:error("Pixtill configuration error: " .. tostring(configOrErr) .. " Polling not started.")
        else
            self._logger:error("Pixtill failed to load configuration: " .. tostring(configOrErr) .. " Polling not started.")
        end
        return
    end

    local config = configOrErr
    self._configuration = config
    self._logger:setDebugEnabled(config:debug())

    local serverLabel = config:serverUuid() and config:serverUuid():value() or "<none>"
    self._logger:info("Configuration loaded: apiUrl=" .. config:apiUrl():value()
        .. ", serverUuid=" .. serverLabel
        .. ", pollInterval=" .. config:pollInterval():toSeconds() .. "s"
        .. ", debug=" .. tostring(config:debug()))

    if not config:isConfigured() then
        self._logger:error("Pixtill requires configuration - set apiKey and serverUuid "
            .. "(convars pixtill_apiKey / pixtill_serverUuid). Polling not started.")
        return
    end

    if not config:apiUrl():isSecure() and not config:apiUrl():isLoopback() then
        self._logger:error("SECURITY WARNING: apiUrl is not HTTPS. The API key and console commands "
            .. "are sent in plaintext and can be intercepted or forged. Use https:// in production.")
    end

    self._client = self._apiClientFactory:create(config, self._platform)
    local task = ProcessCommandQueueTask.new({
        logger = self._logger,
        apiClient = self._client,
        players = self._players,
        dispatcher = self._dispatcher,
        server = config:requireServerUuid(),
    })

    self._handle = self._scheduler:scheduleRepeating(function() task:run() end, config:pollInterval())
    self._logger:info("Pixtill started - polling API every " .. config:pollInterval():toSeconds()
        .. "s for server " .. config:requireServerUuid():value() .. ".")
end

function PixtillPlugin:_stop()
    if self._handle ~= nil then
        self._handle:cancel()
        self._handle = nil
        self._logger:debug("Polling task stopped.")
    end
    if self._client ~= nil then
        if type(self._client.close) == "function" then
            self._client:close()
        end
        self._client = nil
    end
end

return PixtillPlugin
