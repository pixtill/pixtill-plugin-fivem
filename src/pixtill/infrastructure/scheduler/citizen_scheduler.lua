local CitizenScheduler = {}
CitizenScheduler.__index = CitizenScheduler

function CitizenScheduler.new(createThread, wait, onError)
    return setmetatable({
        _createThread = createThread or CreateThread,
        _wait = wait or Wait,
        _onError = onError,
    }, CitizenScheduler)
end

function CitizenScheduler:scheduleRepeating(task, interval)
    local cancelled = false
    local millis = interval:toMillis()
    local onError = self._onError
    local wait = self._wait

    self._createThread(function()
        while not cancelled do
            local ok, err = pcall(task)
            if not ok and onError then
                onError("Polling task raised: " .. tostring(err))
            end
            wait(millis)
        end
    end)

    return { cancel = function() cancelled = true end }
end

return CitizenScheduler
