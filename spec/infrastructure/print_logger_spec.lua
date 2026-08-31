local PrintLogger = require("pixtill.infrastructure.logging.print_logger")

local function capturing()
    local lines = {}
    return lines, function(line) lines[#lines + 1] = line end
end

describe("PrintLogger", function()
    it("prefixes info and error lines", function()
        local lines, sink = capturing()
        local logger = PrintLogger.new(sink)
        logger:info("hello")
        logger:error("oops")
        assert.equal("[Pixtill] hello", lines[1])
        assert.equal("[Pixtill] ERROR: oops", lines[2])
    end)

    it("suppresses debug lines until enabled", function()
        local lines, sink = capturing()
        local logger = PrintLogger.new(sink)
        logger:debug("quiet")
        assert.equal(0, #lines)
        logger:setDebugEnabled(true)
        logger:debug("loud")
        assert.equal("[Pixtill] DEBUG: loud", lines[1])
    end)
end)
