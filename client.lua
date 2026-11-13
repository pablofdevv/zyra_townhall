local npcPed = nil
local interactionPoint = nil

-- Crear Blip en el mapa
local function CreateBlip()
    local blipCfg = Config.Blip
    local blip = AddBlipForCoord(blipCfg.Coords)
    SetBlipSprite(blip, blipCfg.Sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, blipCfg.Scale)
    SetBlipColour(blip, blipCfg.Color)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(blipCfg.Label)
    EndTextCommandSetBlipName(blip)
end

-- Crear NPC
local function CreateNPC()
    if npcPed and DoesEntityExist(npcPed) then
        DeleteEntity(npcPed)
        npcPed = nil
    end

    local npcCfg = Config.NPC

    lib.requestModel(npcCfg.Model)

    npcPed = CreatePed(4, GetHashKey(npcCfg.Model),
        npcCfg.Coords.x,
        npcCfg.Coords.y,
        npcCfg.Coords.z - 1.0,
        npcCfg.Coords.w,
        false, true)

    FreezeEntityPosition(npcPed, true)
    SetEntityInvincible(npcPed, true)
    SetBlockingOfNonTemporaryEvents(npcPed, true)
    SetPedDiesWhenInjured(npcPed, false)
    SetPedCanPlayAmbientAnims(npcPed, true)
    SetPedCanRagdollFromPlayerImpact(npcPed, false)
    SetEntityCanBeDamaged(npcPed, false)
end

-- Obtener el nombre "bonito" de un modelo de vehículo usando natives de GTA
local function GetVehicleLabel(model)
    local hash = GetHashKey(model)
    local displayName = GetDisplayNameFromVehicleModel(hash)
    local label = GetLabelText(displayName)
    if label and label ~= 'NULL' and label ~= '' then
        return label
    end
    -- Fallback: capitalizar el nombre del modelo
    return model:sub(1, 1):upper() .. model:sub(2)
end

-- Abrir el menú de recuperación de papeles (NUI propio estilo Zyra)
local function OpenRecoveryMenu()
    -- Pedir al servidor la lista de vehículos del jugador
    local vehicles = lib.callback.await('zyra_townhall:getPlayerVehicles', false)

    if not vehicles or #vehicles == 0 then
        lib.notify({
            title = 'Ayuntamiento',
            description = 'No tienes ningún vehículo registrado a tu nombre.',
            type = 'error',
            duration = 5000,
        })
        SetNuiFocus(false, false)
        SendNUIMessage({ action = 'hideAll' })
        return
    end

    -- Resolver labels bonitos en el cliente
    local vehicleData = {}
    for _, vehicle in ipairs(vehicles) do
        table.insert(vehicleData, {
            model = vehicle.model,
            plate = vehicle.plate,
            label = GetVehicleLabel(vehicle.model),
        })
    end

    -- Activar NUI
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'showVehicleList',
        vehicles = vehicleData,
        price = Config.PaperRecoveryPrice,
    })
end

-- Abrir menú de trabajos
local function OpenJobMenu()
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'showJobList',
        jobs = Config.AvailableJobs
    })
end

-- NUI Callbacks
RegisterNUICallback('closeMenu', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('confirmRecover', function(data, cb)
    SetNuiFocus(false, false)

    if data and data.plate then
        local success = lib.callback.await('zyra_townhall:recoverPapers', false, data.plate)

        if success then
            lib.notify({
                title = 'Ayuntamiento',
                description = ('Papeles del vehículo %s recuperados correctamente.'):format(data.label or ''),
                type = 'success',
                duration = 5000,
            })
        else
            lib.notify({
                title = 'Ayuntamiento',
                description = 'No se pudieron recuperar los papeles. Verifica que tengas suficiente dinero.',
                type = 'error',
                duration = 5000,
            })
        end
    end

    cb('ok')
end)

RegisterNUICallback('confirmJob', function(data, cb)
    SetNuiFocus(false, false)

    if data and data.name then
        TriggerServerEvent('zyra_townhall:server:changeJob', data.name)
    end

    cb('ok')
end)

-- Abrir menú principal del ayuntamiento
local function OpenTownhallMenu()
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'showMainMenu'
    })
end

-- NUI callback para obtener trabajos
RegisterNUICallback('getJobs', function(_, cb)
    local jobs = lib.callback.await('zyra_townhall:getAvailableJobs', false)
    cb(jobs)
end)

-- NUI callback para abrir recuperación de papeles
RegisterNUICallback('openRecovery', function(_, cb)
    OpenRecoveryMenu()
    cb('ok')
end)

-- NUI callback para obtener licencias
RegisterNUICallback('getLicenses', function(_, cb)
    cb(Config.Licenses)
end)

-- NUI callback para comprar licencia
RegisterNUICallback('confirmLicense', function(data, cb)
    SetNuiFocus(false, false)
    if data and data.name then
        TriggerServerEvent('zyra_townhall:server:buyLicense', data.name)
    end
    cb('ok')
end)

-- Crear punto de interacción
local function CreateInteractionPoint()
    local coords = Config.NPC.Coords

    interactionPoint = lib.points.new({
        coords = vec3(coords.x, coords.y, coords.z),
        distance = 2.0,
    })

    function interactionPoint:onEnter()
        lib.showTextUI('[E] - Ayuntamiento')
    end

    function interactionPoint:onExit()
        lib.hideTextUI()
    end

    function interactionPoint:nearby()
        if IsControlJustPressed(0, 38) then -- Tecla E
            OpenTownhallMenu()
        end
    end
end

-- Inicializar cuando el jugador carga
CreateThread(function()
    Wait(1000)
    CreateBlip()
    CreateNPC()
    CreateInteractionPoint()
    print('^2[Zyra TownHall] ^7Inicializado correctamente')
end)

-- Limpieza al detener el recurso
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    if npcPed and DoesEntityExist(npcPed) then
        DeleteEntity(npcPed)
    end

    if interactionPoint then
        interactionPoint:remove()
    end
end)
