local Contracts = {}

Contracts.ApiClient = { "claim", "report" }
Contracts.ApiClientFactory = { "create" }
Contracts.PlayerAccessor = { "isOnline" }
Contracts.CommandDispatcher = { "dispatch" }
Contracts.Scheduler = { "scheduleRepeating" }
Contracts.Logger = { "info", "error", "debug", "setDebugEnabled" }
Contracts.ConfigProvider = { "load" }
Contracts.PlatformInfo = { "pluginVersion", "engineName", "engineVersion" }

function Contracts.ensure(portName, impl)
    local methods = Contracts[portName]
    assert(methods, "unknown port: " .. tostring(portName))
    assert(type(impl) == "table", portName .. " adapter must be a table")
    for _, method in ipairs(methods) do
        assert(type(impl[method]) == "function",
            portName .. " adapter is missing method '" .. method .. "'")
    end
    return impl
end

return Contracts
