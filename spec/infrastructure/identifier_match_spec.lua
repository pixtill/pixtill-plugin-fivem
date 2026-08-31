local IdentifierMatch = require("pixtill.infrastructure.player.identifier_match")
local PlayerIdentifier = require("pixtill.domain.player_identifier")

describe("IdentifierMatch.matches", function()
    local target = PlayerIdentifier.of("license:ABCdef")

    it("matches regardless of case", function()
        assert.is_true(IdentifierMatch.matches({ "steam:110", "license:abcdef" }, target))
    end)

    it("returns false when none match", function()
        assert.is_false(IdentifierMatch.matches({ "steam:110", "discord:1" }, target))
    end)

    it("handles empty or nil identifier lists", function()
        assert.is_false(IdentifierMatch.matches({}, target))
        assert.is_false(IdentifierMatch.matches(nil, target))
    end)
end)
