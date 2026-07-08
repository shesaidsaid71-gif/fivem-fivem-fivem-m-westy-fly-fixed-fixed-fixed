local QBCore = nil
local ESX = nil
local spawnedPeds = {}
local spawnedBlips = {}
local isMenuOpen = false

-- Framework Initialization
Citizen.CreateThread(function()
    print("^3[M-Westy_Fly] Desenvolvido por M-Westy © 2026. Todos os direitos reservados^0")
    if Config.Framework == "qb" then
        local success, result = pcall(function()
            return exports[Config.Core]:GetCoreObject()
        end)
        if success then
            QBCore = result
        else
            QBCore = exports['qb-core']:GetCoreObject()
        end
    elseif Config.Framework == "qbox" then
        -- Qbox doesn't require importing a core object
    elseif Config.Framework == "esx" then
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        -- Fallback for newer ESX
        if not ESX then
            pcall(function()
                ESX = exports['es_extended']:getSharedObject()
            end)
        end
    end
end)

-- Notification Helper
local function Notify(message, msgType)
    if Config.Framework == "qb" and QBCore then
        QBCore.Functions.Notify(message, msgType)
    elseif Config.Framework == "qbox" then
        exports.qbx_core:Notify(message, msgType)
    elseif Config.Framework == "esx" and ESX then
        ESX.ShowNotification(message, msgType)
    else
        SetNotificationTextEntry("STRING")
        AddTextComponentString(message)
        DrawNotification(false, false)
    end
end

-- Open/Close UI Helper
local function ToggleUI(state)
    isMenuOpen = state
    SetNuiFocus(state, state)
    if state then
        SendNUIMessage({
            action = "open",
            airports = Config.Airports
        })
    else
        SendNUIMessage({
            action = "close"
        })
    end
end

-- Spawn Peds and Blips
Citizen.CreateThread(function()
    for _, airport in ipairs(Config.Airports) do
        -- Blip Creation
        if airport.blip then
            local blip = AddBlipForCoord(airport.pedCoords.x, airport.pedCoords.y, airport.pedCoords.z)
            SetBlipSprite(blip, airport.blip.sprite or 307)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, airport.blip.scale or 0.8)
            SetBlipColour(blip, airport.blip.color or 62)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(airport.blip.label or airport.label)
            EndTextCommandSetBlipName(blip)
            table.insert(spawnedBlips, blip)
        end

        -- Ped Spawning
        local model = GetHashKey(airport.pedModel or Config.DefaultPedModel)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end

        local ped = CreatePed(0, model, airport.pedCoords.x, airport.pedCoords.y, airport.pedCoords.z - 1.0, airport.pedCoords.w, false, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        TaskStartScenarioInPlace(ped, airport.pedScenario or Config.DefaultPedScenario, 0, true)
        FreezeEntityPosition(ped, true)
        
        spawnedPeds[airport.id] = ped

        -- Target Integration
        if Config.Target == "ox_target" then
            exports.ox_target:addLocalEntity(ped, {
                {
                    name = 'travel_' .. airport.id,
                    icon = 'fas fa-ticket-alt',
                    label = 'Buy Ticket To Travel',
                    onSelect = function()
                        ToggleUI(true)
                    end,
                    distance = 3.0
                }
            })
        elseif Config.Target == "qb-target" then
            exports['qb-target']:AddTargetModel(airport.pedModel or Config.DefaultPedModel, {
                options = {
                    {
                        type = "client",
                        event = "M-Westy_Fly:client:OpenMenu",
                        icon = "fas fa-ticket-alt",
                        label = "Buy Ticket To Travel",
                        canInteract = function(entity)
                            for _, spawnedPed in pairs(spawnedPeds) do
                                if spawnedPed == entity then
                                    return true
                                end
                            end
                            return false
                        end,
                    },
                },
                distance = 3.0
            })
        end
    end
end)

-- Radial or QB-Target event fallback
RegisterNetEvent("M-Westy_Fly:client:OpenMenu", function()
    ToggleUI(true)
end)

local function DrawText3D(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if onScreen then
        local px, py, pz = table.unpack(GetGameplayCamCoords())
        local dist = #(vector3(px, py, pz) - vector3(coords.x, coords.y, coords.z))
        
        local scale = (1 / dist) * 2
        local fov = (1 / GetGameplayCamFov()) * 100
        scale = scale * fov
        
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
        local factor = (string.len(text)) / 370
        DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 75)
    end
end

local function showInteractionText(text)
    if Config.DrawText == "qb" then
        exports['qb-core']:DrawText(text, 'left')
    elseif Config.DrawText == "ox" then
        exports.ox_lib:showTextUI(text, { position = 'left' })
    end
end

local function hideInteractionText()
    if Config.DrawText == "qb" then
        exports['qb-core']:HideText()
    elseif Config.DrawText == "ox" then
        exports.ox_lib:hideTextUI()
    end
end

-- Standalone proximity interaction loop if target is disabled
Citizen.CreateThread(function()
    if Config.Target ~= "none" then return end
    local inRange = false

    while true do
        local sleep = 500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local found = false

        for _, airport in ipairs(Config.Airports) do
            local ped = spawnedPeds[airport.id]
            if ped and DoesEntityExist(ped) then
                local pedCoords = GetEntityCoords(ped)
                local dist = #(playerCoords - pedCoords)
                if dist < 2.0 then
                    found = true
                    sleep = 0
                    
                    if Config.DrawText == "native" then
                        -- Render GTA standard floating 3D text every frame
                        DrawText3D(vector3(pedCoords.x, pedCoords.y, pedCoords.z + 1.0), "~g~[E]~w~ Buy Ticket")
                    else
                        if not inRange then
                            inRange = true
                            showInteractionText("[E] Buy Ticket")
                        end
                    end
                    
                    if IsControlJustPressed(0, 38) then -- E key
                        if Config.DrawText ~= "native" then
                            hideInteractionText()
                        end
                        inRange = false
                        ToggleUI(true)
                    end
                    break
                end
            end
        end

        if not found and inRange then
            hideInteractionText()
            inRange = false
        end

        Wait(sleep)
    end
end)


-- NUI Callbacks
RegisterNuiCallback("close", function(data, cb)
    ToggleUI(false)
    cb("ok")
end)

RegisterNuiCallback("purchaseTicket", function(data, cb)
    ToggleUI(false)
    TriggerServerEvent("M-Westy_Fly:server:checkFunds", data.airportId, data.payType)
    cb("ok")
end)


local function PlayFlightCutscene(destinationLabel, destinationCoords, callback)
    DoScreenFadeOut(1000)
    while not IsScreenFadedOut() do Wait(100) end

    -- Hide player and freeze
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, false, false)
    SetEntityCoords(ped, 0.0, 0.0, 500.0, false, false, false, true)

    -- Spawn private jet plane
    local model = GetHashKey(Config.CutscenePlane or "luxor")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end

    -- Spawn plane flying towards the destination coordinates at high altitude
    local spawnCoords = vector3(destinationCoords.x - 1200.0, destinationCoords.y - 1200.0, 480.0)
    local flightPlane = CreateVehicle(model, spawnCoords.x, spawnCoords.y, spawnCoords.z, 45.0, false, false)
    SetVehicleEngineOn(flightPlane, true, true, false)
    SetEntityVelocity(flightPlane, 55.0, 55.0, 0.0)
    ControlLandingGear(flightPlane, 3) -- Retract gear

    -- Sound effect
    PlaySoundFromEntity(-1, "flight_sound", flightPlane, "DLC_Biker_Mission_Sounds", 0, 0)

    -- Cinematic camera with hand shake
    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    local startOffset = vector3(-12.0, -12.0, 2.5) -- Start closer to the jet
    local endOffset = vector3(-32.0, -48.0, 14.0)  -- Pan out wide
    
    local offsetCoords = GetOffsetFromEntityInWorldCoords(flightPlane, startOffset.x, startOffset.y, startOffset.z)
    SetCamCoord(cam, offsetCoords.x, offsetCoords.y, offsetCoords.z)
    PointCamAtEntity(cam, flightPlane, 0.0, 0.0, 0.0, true)
    SetCamFov(cam, 50.0) -- cinematic focal length
    ShakeCam(cam, "HAND_SHAKE", 0.15) -- subtle turbulence
    RenderScriptCams(true, false, 0, true, true)

    DoScreenFadeIn(1200)

    local duration = 7500 -- Slightly longer (7.5 seconds) for a grander feel
    local timer = GetGameTimer()

    while GetGameTimer() - timer < duration do
        Wait(0)
        local timeElapsed = GetGameTimer() - timer
        local t = timeElapsed / duration

        -- Linear interpolation for smooth panning
        local currentOffset = startOffset + (endOffset - startOffset) * t
        local camOffset = GetOffsetFromEntityInWorldCoords(flightPlane, currentOffset.x, currentOffset.y, currentOffset.z)
        SetCamCoord(cam, camOffset.x, camOffset.y, camOffset.z)
        PointCamAtEntity(cam, flightPlane, 0.0, 0.0, 0.0, true)

        -- Cinematic Widescreen Letterbox Bars (Top and Bottom)
        DrawRect(0.5, 0.04, 1.0, 0.08, 0, 0, 0, 255)
        DrawRect(0.5, 0.96, 1.0, 0.08, 0, 0, 0, 255)

        -- Subtitle Text inside the bottom bar
        SetTextFont(0)
        SetTextScale(0.38, 0.38)
        SetTextColour(255, 255, 255, 220)
        SetTextDropShadow()
        SetTextEntry("STRING")
        SetTextCentre(true)
        -- Using gold/amber styling code '~y~' matching our Westy Fly accent
        AddTextComponentString("~y~WESTY FLY~w~  |  FLYING TO ~y~" .. string.upper(destinationLabel) .. "~w~...")
        DrawText(0.5, 0.945)
    end

    DoScreenFadeOut(1000)
    while not IsScreenFadedOut() do Wait(100) end

    -- Cleanup entities
    DeleteVehicle(flightPlane)
    DestroyCam(cam, true)
    RenderScriptCams(false, false, 0, true, true)
    SetEntityVisible(ped, true, false)
    FreezeEntityPosition(ped, false)
    SetModelAsNoLongerNeeded(model)

    callback()
end

-- Teleport & Travel Sequence
RegisterNetEvent("M-Westy_Fly:client:travel", function(airportId)
    local airport = nil
    for _, val in ipairs(Config.Airports) do
        if val.id == airportId then
            airport = val
            break
        end
    end

    if not airport then return end

    local performTeleport = function()
        local ped = PlayerPedId()
        SetEntityCoords(ped, airport.teleportCoords.x, airport.teleportCoords.y, airport.teleportCoords.z, false, false, false, true)
        SetEntityHeading(ped, airport.teleportCoords.w)

        Wait(1000)
        DoScreenFadeIn(1200)
        Notify("You have successfully traveled to " .. airport.label .. "!", "success")
    end

    local progressbarCallback = function()
        -- Success
        if Config.EnableCutscene then
            PlayFlightCutscene(airport.label, airport.teleportCoords, performTeleport)
        else
            DoScreenFadeOut(1000)
            while not IsScreenFadedOut() do Wait(100) end
            performTeleport()
        end
    end

    local progressbarCancel = function()
        -- Cancelled
        Notify("Travel cancelled.", "error")
        TriggerServerEvent("M-Westy_Fly:server:refund", airportId)
    end

    -- Run progress bar based on framework
    if Config.Framework == "qb" and QBCore then
        QBCore.Functions.Progressbar("airport_travel", Config.ProgressbarLabel, Config.ProgressbarTime, false, true, {
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        }, {
            animDict = "missheistdockssetup1clipboard@base",
            anim = "base",
            flags = 49,
        }, {}, {}, progressbarCallback, progressbarCancel)
    elseif Config.Framework == "qbox" or GetResourceState('ox_lib') == 'started' then
        -- ox_lib progress bar (highly integrated with Qbox)
        if exports.ox_lib:progressBar({
            duration = Config.ProgressbarTime,
            label = Config.ProgressbarLabel,
            useWhileDead = false,
            canCancel = true,
            disable = {
                car = true,
                move = true,
                combat = true
            },
            anim = {
                dict = 'missheistdockssetup1clipboard@base',
                clip = 'base',
                flag = 49
            }
        }) then
            progressbarCallback()
        else
            progressbarCancel()
        end
    else
        -- Simple fallback wait if no exports are present
        local canceled = false
        -- In a real scenario, could implement a basic native keypress check to cancel
        Wait(Config.ProgressbarTime)
        progressbarCallback()
    end
end)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        hideInteractionText()
        for _, ped in pairs(spawnedPeds) do
            if DoesEntityExist(ped) then
                if Config.Target == "ox_target" then
                    exports.ox_target:removeLocalEntity(ped)
                end
                DeleteEntity(ped)
            end
        end
        if Config.Target == "qb-target" then
            for _, airport in ipairs(Config.Airports) do
                exports['qb-target']:RemoveTargetModel(airport.pedModel or Config.DefaultPedModel, "Buy Ticket To Travel")
            end
        end
        for _, blip in ipairs(spawnedBlips) do
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
    end
end)

