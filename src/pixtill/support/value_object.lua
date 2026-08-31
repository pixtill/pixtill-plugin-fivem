local ValueObject = {}

function ValueObject.define(opts)
    assert(type(opts) == "table" and type(opts.normalize) == "function",
        "ValueObject.define requires opts.normalize")

    local class = {}
    class.__index = class

    class.__eq = function(a, b)
        return getmetatable(a) == getmetatable(b) and a._value == b._value
    end

    class.__tostring = function(self)
        if opts.tostring then
            return opts.tostring(self._value)
        end
        return tostring(self._value)
    end

    function class:value()
        return self._value
    end

    local Module = {}

    function Module.of(raw)
        local value = opts.normalize(raw)
        return setmetatable({ _value = value }, class)
    end

    Module.class = class
    return Module, class
end

return ValueObject
