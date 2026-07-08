Config = {}

-- Framework Settings
-- Options:
--   "qb"          - QBCore Framework
--   "qbox"        - Qbox Framework (Uses qbx_core and ox_lib progress bar/notifications)
--   "esx"         - ESX Framework
--   "standalone"  - No framework (free travels, no ticket charge, teleport only)
Config.Framework = "qbox" 

-- Core Resource Name
-- Set to the resource folder name of your core:
--   - "qb-core"     for QBCore ("qb")
--   - "qbx_core"    for Qbox ("qbox")
--   - "es_extended" for ESX ("esx")
Config.Core = "qbx_core"

-- Target System
-- Options: "ox_target", "qb-target", or "none" (interact using E key / marker)
Config.Target = "ox_target"

-- DrawText System (Only active if Config.Target = "none")
-- Options: "qb" (QBCore exports), "ox" (ox_lib drawtext), or "native" (Help text notification)
Config.DrawText = "ox_lib"

-- Ped Settings (Defaults if not specified in airport table)
Config.DefaultPedModel = "cs_bankman"
Config.DefaultPedScenario = "WORLD_HUMAN_CLIPBOARD_FACILITY"

-- Progressbar Settings
Config.ProgressbarLabel = "Buying Ticket..."
Config.ProgressbarTime = 5000 -- 5 seconds

-- Flight Cutscene Settings
Config.EnableCutscene = true -- Show cinematic plane flight cutscene
Config.CutscenePlane = "luxor" -- Model of the plane shown in cutscene (luxor, nimbus, shamal, etc.)

-- Airports Configuration
Config.Airports = {
    {
        id = "los_santos",
        label = "LOS SANTOS",
        subLabel = "LOS SANTOS",
        description = "Voe para o coração de Los Santos. A cidade que nunca para.",
        price = 2500,
        status = "safe", -- used for styling
        statusLabel = "SEGURO",
        services = "DISPONÍVEL",
        servicesStatus = "success", -- "success", "warning", "danger"
        image = "LosSantos.jpg",
        
        -- Locations
        pedModel = "cs_bankman",
        pedScenario = "WORLD_HUMAN_CLIPBOARD_FACILITY",
        pedCoords = vector4(-1042.5, -2745.6, 21.36, 328.6),
        teleportCoords = vector4(-1042.36, -2745.01, 21.36, 332.78),
        blip = {
            sprite = 307,
            color = 62,
            scale = 0.8,
            label = "Los Santos Airport"
        }
    },
    {
        id = "sandy_shores",
        label = "SANDY SHORES",
        subLabel = "SANDY SHORES",
        description = "Desfrute da tranquilidade de Sandy Shores. Simples, rústico e acolhedor.",
        price = 500,
        status = "danger",
        statusLabel = "NÃO SEGURO",
        services = "LIMITADOS",
        servicesStatus = "danger",
        image = "SandyShore.jpg",
        
        -- Locations
        pedModel = "cs_bankman",
        pedScenario = "WORLD_HUMAN_CLIPBOARD_FACILITY",
        pedCoords = vector4(1755.37, 3296.38, 41.15, 145.6),
        teleportCoords = vector4(1748.92, 3292.54, 41.11, 167.1),
        blip = {
            sprite = 307,
            color = 62,
            scale = 0.8,
            label = "Sandy Shores Airport"
        }
    },
    {
        id = "paleto_bay",
        label = "PALETO BAY",
        subLabel = "PALETO BAY",
        description = "Voe até Paleto Bay. Natureza, paz e sossego.",
        price = 1500,
        status = "safe",
        statusLabel = "SEGURO",
        services = "ACEITÁVEL",
        servicesStatus = "warning",
        image = "Paleto.jpg",
        
        -- Locations
        pedModel = "cs_bankman",
        pedScenario = "WORLD_HUMAN_CLIPBOARD_FACILITY",
        pedCoords = vector4(-323.49, 6659.41, 6.73, 94.74),
        teleportCoords = vector4(-327.09, 6659.09, 6.66, 95.6),
        blip = {
            sprite = 307,
            color = 62,
            scale = 0.8,
            label = "Paleto Bay Airport"
        }
    }
}
