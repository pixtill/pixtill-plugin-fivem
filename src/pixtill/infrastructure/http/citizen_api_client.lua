local CommandCodec = require("pixtill.infrastructure.http.command_codec")
local ApiError = require("pixtill.support.api_error")

local CitizenApiClient = {}
CitizenApiClient.__index = CitizenApiClient

function CitizenApiClient.new(deps)
    return setmetatable({
        _apiUrl = deps.apiUrl,
        _headers = deps.headers,
        _logger = deps.logger,
        _debug = deps.debug and true or false,
    }, CitizenApiClient)
end

function CitizenApiClient:_endpoint(server, action)
    return self._apiUrl:value()
        .. "/servers/" .. server:value()
        .. "/command-executions/" .. action
end

function CitizenApiClient:_request(method, url, bodyTable)
    local body = bodyTable ~= nil and json.encode(bodyTable) or ""
    if self._debug then
        self._logger:debug(method .. " " .. url .. " " .. body)
    end

    local pending = promise.new()
    PerformHttpRequest(url, function(status, responseBody)
        pending:resolve({ status = status, body = responseBody })
    end, method, body, self._headers)

    local response = Citizen.Await(pending)
    if self._debug then
        self._logger:debug("Response " .. tostring(response.status) .. ": " .. tostring(response.body))
    end
    return response
end

function CitizenApiClient:claim(server, max)
    local response = self:_request("POST", self:_endpoint(server, "claims"), { max = max })
    if response.status < 200 or response.status >= 300 then
        ApiError.raise("Unexpected HTTP status " .. tostring(response.status) .. " while claiming commands.")
    end
    if response.body == nil or response.body == "" then
        return {}
    end

    local ok, decoded = pcall(json.decode, response.body)
    if not ok or decoded == nil then
        ApiError.raise("Malformed API response while claiming commands.")
    end
    return CommandCodec.decodeBatch(decoded, function(message)
        self._logger:error(message)
    end)
end

function CitizenApiClient:report(server, results)
    if #results == 0 then
        return
    end
    local payload = CommandCodec.encodeResults(results)
    local response = self:_request("POST", self:_endpoint(server, "results"), payload)
    if response.status < 200 or response.status >= 300 then
        ApiError.raise("Unexpected HTTP status " .. tostring(response.status) .. " while reporting results.")
    end
end

function CitizenApiClient:close()
end

return CitizenApiClient
