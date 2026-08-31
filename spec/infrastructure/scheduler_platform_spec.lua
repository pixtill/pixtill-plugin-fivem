local CitizenScheduler = require("pixtill.infrastructure.scheduler.citizen_scheduler")
local CitizenPlatform = require("pixtill.infrastructure.platform.citizen_platform")
local PollInterval = require("pixtill.domain.poll_interval")

local INTERVAL = PollInterval.of("10s")

describe("CitizenScheduler", function()
    it("runs the task on its thread and stops when cancelled", function()
        local ran = 0
        local captured
        local handle
        local scheduler = CitizenScheduler.new(
            function(fn) captured = fn end,
            function() handle.cancel() end)
        handle = scheduler:scheduleRepeating(function() ran = ran + 1 end, INTERVAL)
        captured()
        assert.equal(1, ran)
    end)

    it("surfaces a task fault without stopping the loop on that tick", function()
        local errors = {}
        local captured
        local handle
        local scheduler = CitizenScheduler.new(
            function(fn) captured = fn end,
            function() handle.cancel() end,
            function(m) errors[#errors + 1] = m end)
        handle = scheduler:scheduleRepeating(function() error("boom", 0) end, INTERVAL)
        captured()
        assert.equal(1, #errors)
        assert.is_true(errors[1]:find("boom", 1, true) ~= nil)
    end)
end)

describe("CitizenPlatform", function()
    it("resolves plugin and engine identity from the natives", function()
        local platform = CitizenPlatform.new(
            "pixtill",
            function() return "1.2.3" end,
            function(name, default) if name == "version" then return "fx-6683" end return default end)
        assert.equal("1.2.3", platform:pluginVersion())
        assert.equal("FiveM", platform:engineName())
        assert.equal("fx-6683", platform:engineVersion())
    end)

    it("falls back to 'unknown' when metadata is absent", function()
        local platform = CitizenPlatform.new("pixtill", function() return nil end, function(_, d) return d end)
        assert.equal("unknown", platform:pluginVersion())
    end)
end)
