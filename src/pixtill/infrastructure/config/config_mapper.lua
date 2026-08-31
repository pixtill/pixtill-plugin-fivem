local PixtillConfiguration = require("pixtill.domain.pixtill_configuration")
local ApiUrl = require("pixtill.domain.api_url")
local ApiKey = require("pixtill.domain.api_key")
local ServerUuid = require("pixtill.domain.server_uuid")
local PollInterval = require("pixtill.domain.poll_interval")

local ConfigMapper = {}

ConfigMapper.DEFAULT_API_URL = "https://api.pixtill.com/v1"
ConfigMapper.DEFAULT_POLL_INTERVAL = "30s"

local function blankToNil(value)
    if type(value) ~= "string" then
        return value
    end
    local trimmed = value:match("^%s*(.-)%s*$")
    if trimmed == "" then
        return nil
    end
    return trimmed
end

local function truthy(value)
    if type(value) == "boolean" then
        return value
    end
    value = tostring(value or ""):lower()
    return value == "true" or value == "1" or value == "yes"
end

function ConfigMapper.fromRaw(raw)
    raw = raw or {}
    local apiKey = blankToNil(raw.apiKey)
    local serverUuid = blankToNil(raw.serverUuid)
    return PixtillConfiguration.new({
        apiUrl = ApiUrl.of(blankToNil(raw.apiUrl) or ConfigMapper.DEFAULT_API_URL),
        apiKey = apiKey and ApiKey.of(apiKey) or nil,
        serverUuid = serverUuid and ServerUuid.of(serverUuid) or nil,
        pollInterval = PollInterval.of(blankToNil(raw.pollInterval) or ConfigMapper.DEFAULT_POLL_INTERVAL),
        debug = truthy(raw.debug),
    })
end

return ConfigMapper
