local CitizenCommandDispatcher = {}
CitizenCommandDispatcher.__index = CitizenCommandDispatcher

function CitizenCommandDispatcher.new(executeCommand)
    return setmetatable({
        _execute = executeCommand or ExecuteCommand,
    }, CitizenCommandDispatcher)
end

function CitizenCommandDispatcher:dispatch(command)
    self._execute(command:value())
end

return CitizenCommandDispatcher
