local QueuedCommand = require("pixtill.domain.queued_command")
local CommandId = require("pixtill.domain.command_id")
local ConsoleCommand = require("pixtill.domain.console_command")
local PlayerIdentifier = require("pixtill.domain.player_identifier")

local CommandCodec = {}

local function isBlank(value)
    return value == nil or (type(value) == "string" and value:match("^%s*$") ~= nil)
end

local function toQueuedCommand(item)
    local player = nil
    if not isBlank(item.playerIdentifier) then
        player = PlayerIdentifier.of(item.playerIdentifier)
    end
    local requiresOnline = item.requiresOnlinePlayer
    if requiresOnline == nil then
        requiresOnline = true
    end
    return QueuedCommand.new(
        CommandId.of(item.uuid),
        ConsoleCommand.of(item.command),
        player,
        requiresOnline)
end

function CommandCodec.decodeBatch(decoded, onError)
    local commands = {}
    if type(decoded) ~= "table" or type(decoded.commands) ~= "table" then
        return commands
    end
    for _, item in ipairs(decoded.commands) do
        local ok, result = pcall(toQueuedCommand, item)
        if ok then
            commands[#commands + 1] = result
        elseif onError then
            onError("Skipping malformed command from API: " .. tostring(result))
        end
    end
    return commands
end

function CommandCodec.encodeResults(results)
    local items = {}
    for _, result in ipairs(results) do
        local item = {
            uuid = result:id():value(),
            status = result:status().wire,
        }
        if result:error() ~= nil then
            item.error = result:error()
        end
        items[#items + 1] = item
    end
    return { results = items }
end

return CommandCodec
