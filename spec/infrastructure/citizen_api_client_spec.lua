local CitizenApiClient = require("pixtill.infrastructure.http.citizen_api_client")
local ApiUrl = require("pixtill.domain.api_url")
local ServerUuid = require("pixtill.domain.server_uuid")
local CommandResult = require("pixtill.domain.command_result")
local CommandId = require("pixtill.domain.command_id")
local Fakes = require("support.fakes")

local SERVER = ServerUuid.of("3f2504e0-4f89-41d3-9a0c-0305e82c3301")

local lastRequest, response, decoded

local function installGlobals()
    _G.json = {
        encode = function(t) lastRequest.bodyTable = t; return "<encoded>" end,
        decode = function() if decoded == nil then error("decode failed") end return decoded end,
    }
    _G.promise = {
        new = function() return {} end,
    }
    _G.Citizen = { Await = function() return response end }
    _G.PerformHttpRequest = function(url, cb, method, body, headers)
        lastRequest.url = url
        lastRequest.method = method
        lastRequest.body = body
        lastRequest.headers = headers
    end
end

local function client(debug)
    return CitizenApiClient.new({
        apiUrl = ApiUrl.of("https://api.pixtill.com/v1"),
        headers = { ["X-API-Key"] = "k" },
        logger = Fakes.logger(),
        debug = debug or false,
    })
end

describe("CitizenApiClient", function()
    before_each(function()
        lastRequest = {}
        response = { status = 200, body = "" }
        decoded = nil
        installGlobals()
    end)

    after_each(function()
        _G.json, _G.promise, _G.Citizen, _G.PerformHttpRequest = nil, nil, nil, nil
    end)

    describe("claim", function()
        it("POSTs to the claims endpoint with the batch size", function()
            response = { status = 200, body = "" }
            client():claim(SERVER, 100)
            assert.equal("POST", lastRequest.method)
            assert.equal(
                "https://api.pixtill.com/v1/servers/3f2504e0-4f89-41d3-9a0c-0305e82c3301/command-executions/claims",
                lastRequest.url)
            assert.same({ max = 100 }, lastRequest.bodyTable)
        end)

        it("decodes returned commands", function()
            response = { status = 200, body = "{...}" }
            decoded = { commands = { { uuid = "c1", command = "give money 1", requiresOnlinePlayer = false } } }
            local commands = client():claim(SERVER, 100)
            assert.equal(1, #commands)
            assert.equal("c1", commands[1]:id():value())
        end)

        it("returns empty on an empty body", function()
            response = { status = 200, body = "" }
            assert.same({}, client():claim(SERVER, 100))
        end)

        it("raises on a non-2xx status", function()
            response = { status = 500, body = "err" }
            assert.has_error(function() client():claim(SERVER, 100) end)
        end)

        it("raises on a malformed body", function()
            response = { status = 200, body = "not json" }
            decoded = nil
            assert.has_error(function() client():claim(SERVER, 100) end)
        end)
    end)

    it("logs request and response when debug is on, and closes cleanly", function()
        local logger = Fakes.logger()
        local c = CitizenApiClient.new({
            apiUrl = ApiUrl.of("https://api.pixtill.com/v1"),
            headers = {}, logger = logger, debug = true,
        })
        response = { status = 200, body = "" }
        c:claim(SERVER, 100)
        assert.is_true(#logger.debugs >= 2)
        assert.has_no.errors(function() c:close() end)
    end)

    describe("report", function()
        it("skips the request entirely for no results", function()
            client():report(SERVER, {})
            assert.is_nil(lastRequest.url)
        end)

        it("POSTs results to the results endpoint", function()
            response = { status = 204, body = "" }
            client():report(SERVER, { CommandResult.completed(CommandId.of("c1")) })
            assert.equal(
                "https://api.pixtill.com/v1/servers/3f2504e0-4f89-41d3-9a0c-0305e82c3301/command-executions/results",
                lastRequest.url)
            assert.same({ results = { { uuid = "c1", status = "completed" } } }, lastRequest.bodyTable)
        end)

        it("raises on a non-2xx status", function()
            response = { status = 500, body = "" }
            assert.has_error(function()
                client():report(SERVER, { CommandResult.completed(CommandId.of("c1")) })
            end)
        end)
    end)
end)
