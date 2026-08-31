local Errors = require("pixtill.domain.errors")
local CommandStatus = require("pixtill.domain.command_status")

local CommandResult = {}
CommandResult.__index = CommandResult

local function new(id, status, errorMessage)
    if id == nil then
        Errors.invalid("CommandResult: id must not be nil.")
    end
    if status == nil then
        Errors.invalid("CommandResult: status must not be nil.")
    end
    return setmetatable({ _id = id, _status = status, _error = errorMessage }, CommandResult)
end

function CommandResult.completed(id)
    return new(id, CommandStatus.COMPLETED, nil)
end

function CommandResult.failed(id, errorMessage)
    return new(id, CommandStatus.FAILED, errorMessage)
end

function CommandResult.deferred(id)
    return new(id, CommandStatus.DEFERRED, nil)
end

function CommandResult:id()
    return self._id
end

function CommandResult:status()
    return self._status
end

function CommandResult:error()
    return self._error
end

CommandResult.__eq = function(a, b)
    return a._id == b._id and a._status == b._status and a._error == b._error
end

CommandResult.__tostring = function(self)
    return string.format(
        "CommandResult{id=%s, status=%s, error=%s}",
        tostring(self._id), self._status.name, tostring(self._error))
end

return CommandResult
