local Contracts = require("pixtill.port.contracts")
local PixtillPlugin = require("pixtill.application.pixtill_plugin")
local PrintLogger = require("pixtill.infrastructure.logging.print_logger")
local CitizenConfigProvider = require("pixtill.infrastructure.config.citizen_config_provider")
local CitizenScheduler = require("pixtill.infrastructure.scheduler.citizen_scheduler")
local CitizenPlayerAccessor = require("pixtill.infrastructure.player.citizen_player_accessor")
local CitizenCommandDispatcher = require("pixtill.infrastructure.command.citizen_command_dispatcher")
local CitizenPlatform = require("pixtill.infrastructure.platform.citizen_platform")
local CitizenApiClientFactory = require("pixtill.infrastructure.http.citizen_api_client_factory")

local resource = GetCurrentResourceName()
local logger = PrintLogger.new()

local configTable = rawget(_G, "Config")

local plugin = PixtillPlugin.new({
    platform = Contracts.ensure("PlatformInfo", CitizenPlatform.new(resource)),
    logger = Contracts.ensure("Logger", logger),
    configProvider = Contracts.ensure("ConfigProvider", CitizenConfigProvider.new(GetConvar, configTable)),
    scheduler = Contracts.ensure("Scheduler", CitizenScheduler.new(nil, nil, function(m) logger:error(m) end)),
    players = Contracts.ensure("PlayerAccessor", CitizenPlayerAccessor.new()),
    dispatcher = Contracts.ensure("CommandDispatcher", CitizenCommandDispatcher.new()),
    apiClientFactory = Contracts.ensure("ApiClientFactory", CitizenApiClientFactory.new(logger)),
})

AddEventHandler("onResourceStart", function(startedResource)
    if startedResource == resource then
        plugin:onEnable()
    end
end)

AddEventHandler("onResourceStop", function(stoppedResource)
    if stoppedResource == resource then
        plugin:onDisable()
    end
end)

RegisterCommand("pixtill", function(source, args)
    if source ~= 0 and not IsPlayerAceAllowed(source, "command.pixtill") then
        return
    end
    if args[1] == "reload" then
        plugin:reload()
    else
        logger:info("Usage: pixtill reload")
    end
end, false)
