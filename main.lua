Bridge = {}

if Config.Framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
    
    Bridge.GetPlayerData = function()
        return ESX.GetPlayerData()
    end
    
    Bridge.GetPlayerJob = function()
        return ESX.PlayerData.job
    end
    
    Bridge.ShowNotification = function(message)
        ESX.ShowNotification(message)
    end
    
    RegisterNetEvent('esx:playerLoaded')
    AddEventHandler('esx:playerLoaded', function(xPlayer)
        ESX.PlayerData = xPlayer
    end)
    
    RegisterNetEvent('esx:setJob')
    AddEventHandler('esx:setJob', function(job)
        ESX.PlayerData.job = job
    end)
end

exports('GetPlayerData', function()
    return Bridge.GetPlayerData()
end)

exports('GetPlayerJob', function()
    return Bridge.GetPlayerJob()
end)

exports('ShowNotification', function(message)
    return Bridge.ShowNotification(message)
end)
