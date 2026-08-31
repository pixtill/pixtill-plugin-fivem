local Errors = {}

Errors.INVALID_PREFIX = "[pixtill:invalid] "

function Errors.invalid(message)
    error(Errors.INVALID_PREFIX .. tostring(message), 0)
end

function Errors.isInvalid(message)
    return type(message) == "string" and message:sub(1, #Errors.INVALID_PREFIX) == Errors.INVALID_PREFIX
end

return Errors
