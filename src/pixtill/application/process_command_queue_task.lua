local CommandResult = require("pixtill.domain.command_result")

local ProcessCommandQueueTask = {}
ProcessCommandQueueTask.__index = ProcessCommandQueueTask

local CLAIM_BATCH_SIZE = 100

function ProcessCommandQueueTask.new(deps)
    return setmetatable({
        _logger = deps.logger,
        _apiClient = deps.apiClient,
        _players = deps.players,
        _dispatcher = deps.dispatcher,
        _server = deps.server,
        _announcedWaiting = {},
    }, ProcessCommandQueueTask)
end

function ProcessCommandQueueTask:run()
    local ok, claimed = pcall(function()
        return self._apiClient:claim(self._server, CLAIM_BATCH_SIZE)
    end)
    if not ok then
        self._logger:error("Failed to claim commands from API: " .. tostring(claimed))
        return
    end

    if claimed == nil or #claimed == 0 then
        self._logger:debug("No commands claimed.")
        self._announcedWaiting = {}
        return
    end

    local results = {}
    local waitingThisCycle = {}
    for _, command in ipairs(claimed) do
        if command:isBlockedBy(function(player) return self:_isOnline(player) end) then
            results[#results + 1] = CommandResult.deferred(command:id())
            self:_announceDeferral(command, waitingThisCycle)
        else
            results[#results + 1] = self:_execute(command)
        end
    end
    self._announcedWaiting = waitingThisCycle

    local reported = pcall(function()
        self._apiClient:report(self._server, results)
    end)
    if not reported then
        self._logger:error(
            "Failed to report command results to API "
            .. "(leased commands will be retried after the lease expires).")
    end
end

function ProcessCommandQueueTask:_execute(command)
    local id = command:id():value()
    local who = self:_playerLabel(command)

    local ok, err = pcall(function()
        self._dispatcher:dispatch(command:command())
    end)
    if not ok then
        self._logger:error("Failed to execute command " .. id .. " (player " .. who .. "): " .. tostring(err))
        return CommandResult.failed(command:id(), tostring(err))
    end

    self._logger:info("Executed command for player " .. who .. " (id " .. id .. "): " .. command:command():value())
    return CommandResult.completed(command:id())
end

function ProcessCommandQueueTask:_announceDeferral(command, waitingThisCycle)
    local id = command:id():value()
    local who = self:_playerLabel(command)
    waitingThisCycle[id] = true

    if self._announcedWaiting[id] then
        self._logger:debug("Still waiting for player " .. who .. " to come online (command " .. id .. ").")
    else
        self._logger:info("Command " .. id .. " deferred until player " .. who .. " comes online.")
    end
end

function ProcessCommandQueueTask:_isOnline(player)
    return self._players:isOnline(player)
end

function ProcessCommandQueueTask:_playerLabel(command)
    local player = command:player()
    if player == nil then
        return "-"
    end
    return player:value()
end

ProcessCommandQueueTask.CLAIM_BATCH_SIZE = CLAIM_BATCH_SIZE

return ProcessCommandQueueTask
