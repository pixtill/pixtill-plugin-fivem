local ApiError = {}

ApiError.PREFIX = "[pixtill:api] "

function ApiError.raise(message)
    error(ApiError.PREFIX .. tostring(message), 0)
end

function ApiError.is(message)
    return type(message) == "string" and message:sub(1, #ApiError.PREFIX) == ApiError.PREFIX
end

return ApiError
