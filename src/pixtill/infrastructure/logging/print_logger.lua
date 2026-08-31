local PrintLogger = {}
PrintLogger.__index = PrintLogger

local PREFIX = "[Pixtill] "

function PrintLogger.new(sink)
    return setmetatable({
        _sink = sink or print,
        _debugEnabled = false,
    }, PrintLogger)
end

function PrintLogger:info(message)
    self._sink(PREFIX .. message)
end

function PrintLogger:error(message)
    self._sink(PREFIX .. "ERROR: " .. message)
end

function PrintLogger:debug(message)
    if self._debugEnabled then
        self._sink(PREFIX .. "DEBUG: " .. message)
    end
end

function PrintLogger:setDebugEnabled(enabled)
    self._debugEnabled = enabled and true or false
end

return PrintLogger
