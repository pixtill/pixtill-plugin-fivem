local resource = GetCurrentResourceName()

local function loadPixtillModule(name)
    local path = "src/" .. name:gsub("%.", "/") .. ".lua"
    local source = LoadResourceFile(resource, path)
    if not source then
        return "\n\tno file '" .. path .. "' in resource " .. resource
    end
    local chunk, err = load(source, "@@" .. resource .. "/" .. path)
    if not chunk then
        error(err)
    end
    return chunk
end

local function handles(name)
    return name == "pixtill" or name:sub(1, 8) == "pixtill."
end

if package and (package.searchers or package.loaders) then
    local searchers = package.searchers or package.loaders
    table.insert(searchers, 1, function(name)
        if handles(name) then
            return loadPixtillModule(name)
        end
    end)
else
    local cache = {}
    function require(name)
        if cache[name] ~= nil then
            return cache[name]
        end
        assert(handles(name), "loader only serves 'pixtill.*' modules: " .. tostring(name))
        local chunk = loadPixtillModule(name)
        assert(type(chunk) == "function", chunk)
        local module = chunk()
        cache[name] = module
        return module
    end
end
