Bridge = {}

if Config.Framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
    
    Bridge.GetPlayer = function(source)
        return ESX.GetPlayerFromId(source)
    end
    
    Bridge.GetPlayerJob = function(source)
        local xPlayer = Bridge.GetPlayer(source)
        if xPlayer then
            return xPlayer.job
        end
        return nil
    end
    
    Bridge.GetPlayerIdentifier = function(source)
        local xPlayer = Bridge.GetPlayer(source)
        if xPlayer then
            return xPlayer.identifier
        end
        return nil
    end
    
    Bridge.AddMoney = function(source, account, amount)
        local xPlayer = Bridge.GetPlayer(source)
        if xPlayer then
            xPlayer.addAccountMoney(account, amount)
        end
    end
    
    Bridge.RemoveMoney = function(source, account, amount)
        local xPlayer = Bridge.GetPlayer(source)
        if xPlayer then
            xPlayer.removeAccountMoney(account, amount)
        end
    end
    
    Bridge.GetMoney = function(source, account)
        local xPlayer = Bridge.GetPlayer(source)
        if xPlayer then
            return xPlayer.getAccount(account).money
        end
        return 0
    end
end

exports('GetPlayer', function(source)
    return Bridge.GetPlayer(source)
end)

exports('GetPlayerJob', function(source)
    return Bridge.GetPlayerJob(source)
end)

exports('GetPlayerIdentifier', function(source)
    return Bridge.GetPlayerIdentifier(source)
end)

exports('AddMoney', function(source, account, amount)
    return Bridge.AddMoney(source, account, amount)
end)

exports('RemoveMoney', function(source, account, amount)
    return Bridge.RemoveMoney(source, account, amount)
end)

exports('GetMoney', function(source, account)
    return Bridge.GetMoney(source, account)
end)

local registeredResources = {}

RegisterServerEvent('fscripts-bridge:registerResource')
AddEventHandler('fscripts-bridge:registerResource', function(resourceName, version)
    registeredResources[resourceName] = {
        name = resourceName,
        version = version,
        registered = os.time()
    }
end)

exports('RegisterResource', function(resourceName, version)
    registeredResources[resourceName] = {
        name = resourceName,
        version = version,
        registered = os.time()
    }
end)

exports('GetRegisteredResources', function()
    return registeredResources
end)

if Config.VersionCheck.Enabled then
    local GITHUB_URL = "https://raw.githubusercontent.com/" .. Config.VersionCheck.GithubRepo .. "/main/versions.md"
    
    local function ParseVersionsFile(content)
        local versions = {}
        for line in content:gmatch("[^\r\n]+") do
            if line and line ~= "" then
                local scriptName, version = line:match("^([^=]+)%s*=%s*(.+)$")
                if scriptName and version then
                    scriptName = scriptName:gsub("^%s*(.-)%s*$", "%1")
                    version = version:gsub("^%s*(.-)%s*$", "%1")
                    versions[scriptName] = version
                end
            end
        end
        return versions
    end
    
    local function CompareVersions(current, latest)
        if current == latest then
            return 0
        end
        
        local currentParts = {}
        for part in current:gmatch("[^.]+") do
            table.insert(currentParts, tonumber(part) or 0)
        end
        
        local latestParts = {}
        for part in latest:gmatch("[^.]+") do
            table.insert(latestParts, tonumber(part) or 0)
        end
        
        local maxLength = math.max(#currentParts, #latestParts)
        for i = 1, maxLength do
            local currentPart = currentParts[i] or 0
            local latestPart = latestParts[i] or 0
            
            if currentPart < latestPart then
                return -1
            elseif currentPart > latestPart then
                return 1
            end
        end
        
        return 0
    end
    
    local function CheckResourceVersion(resourceName, currentVersion)
        PerformHttpRequest(GITHUB_URL, function(statusCode, response, headers)
            if statusCode ~= 200 then
                print("[" .. resourceName .. " - Version Check] Failed to fetch version data from GitHub (Status: " .. statusCode .. ")")
                return
            end
            
            local versions = ParseVersionsFile(response)
            local latestVersion = versions[resourceName]
            
            if not latestVersion then
                print("[" .. resourceName .. " - Version Check] Could not find version information for " .. resourceName)
                return
            end
            
            local comparison = CompareVersions(currentVersion, latestVersion)
            
            if comparison == 0 then
                print("You are running the latest version!")
            elseif comparison < 0 then
                print("You are using an outdated version! Current version: " .. currentVersion .. "; latest version: " .. latestVersion .. ". To download the latest version, open a ticket on our Discord.")
            end
        end, "GET")
    end
    
    exports('CheckVersion', function(resourceName, currentVersion)
        print("[" .. resourceName .. " - Version Check] Checking for updates...")
        print("Current version: " .. currentVersion)
        CheckResourceVersion(resourceName, currentVersion)
    end)
    
    CreateThread(function()
        Wait(Config.VersionCheck.CheckDelay)
        
        for resourceName, data in pairs(registeredResources) do
            CheckResourceVersion(resourceName, data.version)
        end
    end)
end
