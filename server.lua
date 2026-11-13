local Framework = 'none'
local QBCore = nil
local ESX = nil

if GetResourceState('qb-core') == 'started' then
    Framework = 'qb'
    QBCore = exports['qb-core']:GetCoreObject()
elseif GetResourceState('qbx_core') == 'started' then
    Framework = 'qbox'
    QBCore = exports['qb-core']:GetCoreObject()
elseif GetResourceState('es_extended') == 'started' then
    Framework = 'esx'
    ESX = exports['es_extended']:getSharedObject()
end

-- Funciones auxiliares
local function GetPlayerFromId(source)
    if Framework == 'qb' or Framework == 'qbox' then
        return QBCore.Functions.GetPlayer(source)
    elseif Framework == 'esx' then
        return ESX.GetPlayerFromId(source)
    end
end

local function GetIdentifier(Player)
    if Framework == 'qb' or Framework == 'qbox' then
        return Player.PlayerData.citizenid
    elseif Framework == 'esx' then
        return Player.identifier
    end
end

local function RemoveMoney(Player, amount)
    if Framework == 'qb' or Framework == 'qbox' then
        return Player.Functions.RemoveMoney('cash', amount, "townhall-papers") or Player.Functions.RemoveMoney('bank', amount, "townhall-papers")
    elseif Framework == 'esx' then
        if Player.getMoney() >= amount then
            Player.removeMoney(amount)
            return true
        elseif Player.getAccount('bank').money >= amount then
            Player.removeAccountMoney('bank', amount)
            return true
        end
        return false
    end
end

local function SetPlayerJob(Player, jobName)
    if Framework == 'qb' or Framework == 'qbox' then
        return Player.Functions.SetJob(jobName, 0)
    elseif Framework == 'esx' then
        Player.setJob(jobName, 0)
        return true
    end
end

-- Obtener todos los trabajos válidos
lib.callback.register('zyra_townhall:getAvailableJobs', function(source)
    local availableJobs = {}

    if Framework == 'qb' or Framework == 'qbox' then
        local jobs = QBCore.Shared.Jobs
        for k, v in pairs(jobs) do
            if not Config.ExcludedJobs[k] then
                table.insert(availableJobs, {
                    label = v.label,
                    name = k,
                    description = "Trabajar como " .. v.label
                })
            end
        end
    elseif Framework == 'esx' then
        local jobs = ESX.GetJobs()
        for k, v in pairs(jobs) do
            if not Config.ExcludedJobs[k] then
                table.insert(availableJobs, {
                    label = v.label,
                    name = k,
                    description = "Trabajar como " .. v.label
                })
            end
        end
    end

    table.sort(availableJobs, function(a, b)
        return a.label < b.label
    end)

    return availableJobs
end)

-- Obtener los vehículos del jugador
lib.callback.register('zyra_townhall:getPlayerVehicles', function(source)
    local src = source
    local Player = GetPlayerFromId(src)
    if not Player then return {} end

    local identifier = GetIdentifier(Player)
    local vehicles = {}

    if Framework == 'qb' or Framework == 'qbox' then
        local result = MySQL.query.await('SELECT * FROM player_vehicles WHERE citizenid = ?', {identifier})
        if result and #result > 0 then
            for i = 1, #result do
                table.insert(vehicles, {
                    model = result[i].vehicle or result[i].hash or 'Unknown',
                    plate = result[i].plate or 'Unknown'
                })
            end
        end
    elseif Framework == 'esx' then
        local result = MySQL.query.await('SELECT * FROM owned_vehicles WHERE owner = ?', {identifier})
        if result and #result > 0 then
            for i = 1, #result do
                local vehicleData = json.decode(result[i].vehicle)
                local model = vehicleData and vehicleData.model or 'Unknown'
                table.insert(vehicles, {
                    model = model,
                    plate = result[i].plate or 'Unknown'
                })
            end
        end
    end

    return vehicles
end)

-- Recuperar papeles (pagar)
lib.callback.register('zyra_townhall:recoverPapers', function(source, plate)
    local src = source
    local Player = GetPlayerFromId(src)
    if not Player then return false end

    local price = Config.PaperRecoveryPrice

    if RemoveMoney(Player, price) then
        return true
    end

    return false
end)

-- Evento para cambiar de trabajo
RegisterNetEvent('zyra_townhall:server:changeJob', function(jobName)
    local src = source
    local Player = GetPlayerFromId(src)
    if not Player then return end

    if Config.ExcludedJobs[jobName] then return end

    if SetPlayerJob(Player, jobName) then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Ayuntamiento',
            description = 'Has sido contratado',
            type = 'success',
            duration = 5000
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Ayuntamiento',
            description = 'Error al asignar el trabajo',
            type = 'error',
            duration = 5000
        })
    end
end)

local function GetPlayerMetadata(Player)
    if Framework == 'qb' or Framework == 'qbox' then
        if Player.PlayerData.charinfo then
            return {
                citizenid = Player.PlayerData.citizenid,
                firstname = Player.PlayerData.charinfo.firstname,
                lastname = Player.PlayerData.charinfo.lastname,
                birthdate = Player.PlayerData.charinfo.birthdate,
                gender = Player.PlayerData.charinfo.gender,
                nationality = Player.PlayerData.charinfo.nationality
            }
        end
        return {}
    elseif Framework == 'esx' then
        return {}
    end
end

local function GiveItem(Player, itemName, metadata)
    if Framework == 'qb' or Framework == 'qbox' then
        return Player.Functions.AddItem(itemName, 1, false, metadata)
    elseif Framework == 'esx' then
        Player.addInventoryItem(itemName, 1)
        return true
    end
end

-- Evento para comprar licencia
RegisterNetEvent('zyra_townhall:server:buyLicense', function(licenseName)
    local src = source
    local Player = GetPlayerFromId(src)
    if not Player then return end

    local licenseData = nil
    for _, v in ipairs(Config.Licenses) do
        if v.name == licenseName then
            licenseData = v
            break
        end
    end

    if not licenseData then return end

    local price = licenseData.price

    if RemoveMoney(Player, price) then
        local metadata = GetPlayerMetadata(Player)
        
        GiveItem(Player, licenseData.name, metadata)

        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Ayuntamiento',
            description = 'Has obtenido tu ' .. licenseData.label,
            type = 'success',
            duration = 5000
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Ayuntamiento',
            description = 'No tienes suficiente dinero',
            type = 'error',
            duration = 5000
        })
    end
end)
