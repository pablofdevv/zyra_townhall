Config = {}

-- Precio por recuperar los papeles de un vehículo
Config.PaperRecoveryPrice = 500

-- Configuración del NPC del Ayuntamiento
Config.NPC = {
    Model = 's_f_y_airhostess_01', -- Modelo del NPC (funcionaria)
    Coords = vector4(-541.0001, -215.0671, 37.6498, 211.3648), -- Coordenadas del NPC
}

-- Configuración del Blip en el mapa
Config.Blip = {
    Coords = vector3(-541.0001, -215.0671, 37.6498),
    Sprite = 419, -- Icono de documento/oficina
    Color = 4,    -- Azul claro
    Scale = 0.7,
    Label = 'Ayuntamiento',
}

-- Trabajos que NO se mostrarán en la bolsa de empleo del ayuntamiento
Config.ExcludedJobs = {
    ['police'] = true,
    ['ambulance'] = true,
    ['mechanic'] = true,
    ['realestate'] = true,
    ['cardealer'] = true,
    ['admin'] = true
}

-- Documentos y licencias disponibles para comprar en el ayuntamiento
Config.Licenses = {
    { label = "DNI", name = "id_card", price = 50, description = "Documento Nacional de Identidad", icon = "fa-solid fa-id-card" },
    { label = "Licencia de Conducir", name = "driver_license", price = 150, description = "Permiso de conducción tipo B", icon = "fa-solid fa-car-side" },
    { label = "Licencia de Armas", name = "weaponlicense", price = 5000, description = "Permiso para portar armas de fuego", icon = "fa-solid fa-gun" }
}
