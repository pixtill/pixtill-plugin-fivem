local CitizenPlatform = {}
CitizenPlatform.__index = CitizenPlatform

function CitizenPlatform.new(resourceName, getMetadata, getConvar)
    return setmetatable({
        _resource = resourceName,
        _getMetadata = getMetadata or GetResourceMetadata,
        _getConvar = getConvar or GetConvar,
    }, CitizenPlatform)
end

function CitizenPlatform:pluginVersion()
    return self._getMetadata(self._resource, "version", 0) or "unknown"
end

function CitizenPlatform:engineName()
    return "FiveM"
end

function CitizenPlatform:engineVersion()
    return self._getConvar("version", "unknown")
end

return CitizenPlatform
