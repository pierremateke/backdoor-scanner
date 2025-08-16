ESX = exports["es_extended"]:getSharedObject()

local keywords = {
    "\\x68\\x65\\x6c\\x70\\x43\\x6f\\x64\\x65",
    "\\x61\\x73\\x73\\x65\\x72\\x74",
    "\\x52\\x65\\x67\\x69\\x73\\x74\\x65\\x72\\x4e\\x65\\x74\\x45\\x76\\x65\\x6e\\x74",
    "\\x50\\x65\\x72\\x66\\x6F\\x72\\x6d\\x48\\x74\\x74\\x70\\x52\\x65\\x71\\x75\\x65\\x73\\x74"
}

local resourceName = GetCurrentResourceName()

local function getAllResources()
    local resources = {}
    for i = 0, GetNumResources() - 1 do
        local resource = GetResourceByFindIndex(i)
        if resource and GetResourceState(resource) == "started" and resource ~= "_cfx_internal" and resource ~= resourceName then
            table.insert(resources, resource)
        end
    end
    return resources
end

local function getFileExtension(filename)
    return string.match(filename, "%.([^%.]+)$") or false
end

local function contains(table, element)
    for _, value in ipairs(table) do
        if value == element then
            return true
        end
    end
    return false
end

local function getDirectoryPath(path)
    local lastSlash = path:match(".*()/")
    if lastSlash then
        return path:sub(1, lastSlash - 1)
    end
    return path
end

local function scanDirectory(resource, basePath, subPath, foundFlag)
    local fullPath = basePath .. "/" .. subPath
    local files = exports[resourceName]:readDir(fullPath)
    for _, file in ipairs(files) do
        local filePath = fullPath .. "/" .. file
        if not exports[resourceName]:isDir(filePath) then
            local content = LoadResourceFile(resource, subPath .. "/" .. file)
            if content then
                local extension = getFileExtension(file)
                if extension == "lua" then
                    for _, keyword in ipairs(keywords) do
                        if content:find(keyword) then
                            foundFlag.found = true
                            print("")
                            print("ACHTUNG! Cipher gefunden in folgendem Ordner: " .. resource .. ", Datei: " .. file)
                            print("")
                        end
                    end
                end
            end
        else
            scanDirectory(resource, basePath, subPath .. "/" .. file, foundFlag)
        end
    end
end

local function startScanner()
    Citizen.Wait(15000)
    print("Starte den Cipher Scan")
    local resources = getAllResources()
    local foundSomething = { found = false }

    for _, resource in ipairs(resources) do
        local resourcePath = GetResourcePath(resource)
        local files = exports[resourceName]:readDir(resourcePath)
        for _, file in ipairs(files) do
            local filePath = resourcePath .. "/" .. file
            if not exports[resourceName]:isDir(filePath) then
                pcall(function()
                    local content = LoadResourceFile(resource, file)
                    if content then
                        local extension = getFileExtension(file)
                        if extension == "lua" then
                            for _, keyword in ipairs(keywords) do
                                if content:find(keyword) then
                                    foundSomething.found = true
                                    print("ACHTUNG! Cipher gefunden in Ordner: " .. resource .. ", Datei: " .. file)
                                end
                            end
                        end
                    end
                end)
            elseif file ~= "node_modules" and file ~= "stream" then
                scanDirectory(resource, resourcePath, file, foundSomething)
            end
        end
    end

    if not foundSomething.found then
        print("Nix gefunden, alles sauber.")
    end

    print("Scan abgeschlossen!")
end

CreateThread(function()
    Wait(100)
    startScanner()
end)

AddEventHandler("onResourceStart", function(resource)
    if GetCurrentResourceName() ~= resource then return end
    if GetCurrentResourceName() == resource then
      print("^0[^2" .. GetCurrentResourceName() .. "^0] ^2>^0 Script erfolgreich gestartet..^0")
    end
end)