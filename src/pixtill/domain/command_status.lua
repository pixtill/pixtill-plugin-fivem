local CommandStatus = {}

local function make(name, wire)
    return { name = name, wire = wire }
end

CommandStatus.COMPLETED = make("COMPLETED", "completed")
CommandStatus.FAILED = make("FAILED", "failed")
CommandStatus.DEFERRED = make("DEFERRED", "deferred")

return CommandStatus
