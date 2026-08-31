local Errors = require("pixtill.domain.errors")

local QueuedCommand = {}
QueuedCommand.__index = QueuedCommand

function QueuedCommand.new(id, command, player, requiresPlayerOnline)
    if id == nil then
        Errors.invalid("QueuedCommand: id must not be nil.")
    end
    if command == nil then
        Errors.invalid("QueuedCommand: command must not be nil.")
    end
    return setmetatable({
        _id = id,
        _command = command,
        _player = player,
        _requiresPlayerOnline = requiresPlayerOnline and true or false,
    }, QueuedCommand)
end

function QueuedCommand:id()
    return self._id
end

function QueuedCommand:command()
    return self._command
end

function QueuedCommand:player()
    return self._player
end

function QueuedCommand:requiresPlayerOnline()
    return self._requiresPlayerOnline
end

function QueuedCommand:isBlockedBy(isOnline)
    if not self._requiresPlayerOnline or self._player == nil then
        return false
    end
    return not isOnline(self._player)
end

return QueuedCommand
