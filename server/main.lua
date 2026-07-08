local QBCore = nil
local ESX = nil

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
        -- Qbox uses exports directly
    elseif Config.Framework == "esx" then
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        if not ESX then
            pcall(function()
                ESX = exports['es_extended']:getSharedObject()
            end)
        end
    end
end)

-- Notification Helper
local function Notify(src, message, msgType)
    if Config.Framework == "qb" then
        TriggerClientEvent('QBCore:Notify', src, message, msgType)
    elseif Config.Framework == "qbox" then
        exports.qbx_core:Notify(src, message, msgType)
    elseif Config.Framework == "esx" then
        TriggerClientEvent('esx:showNotification', src, message)
    else
        -- Standalone chat message fallback
        TriggerClientEvent('chat:addMessage', src, { args = { "SYSTEM", message } })
    end
end

-- Get Airport Data Helper
local function GetAirportData(airportId)
    for _, airport in ipairs(Config.Airports) do
        if airport.id == airportId then
            return airport
        end
    end
    return nil
end

-- Fund Validation & Charge Event
RegisterNetEvent("M-Westy_Fly:server:checkFunds", function(airportId, payType)
    local src = source
    local airport = GetAirportData(airportId)
    if not airport then return end

    local price = airport.price
    if Config.Framework == "standalone" or price <= 0 then
        TriggerClientEvent("M-Westy_Fly:client:travel", src, airportId)
        return
    end

    if Config.Framework == "qb" and QBCore then
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return end

        local balance = Player.PlayerData.money[payType]
        if balance and balance >= price then
            Player.Functions.RemoveMoney(payType, price, "airport-ticket-" .. airportId)
            Notify(src, ("You purchased a ticket for $%s using your %s."):format(price, payType), "success")
            TriggerClientEvent("M-Westy_Fly:client:travel", src, airportId)
        else
            Notify(src, "You do not have enough money for this ticket.", "error")
        end

    elseif Config.Framework == "qbox" then
        local Player = exports.qbx_core:GetPlayer(src)
        if not Player then return end

        local balance = Player.PlayerData.money[payType]
        if balance and balance >= price then
            Player.Functions.RemoveMoney(payType, price, "airport-ticket-" .. airportId)
            Notify(src, ("You purchased a ticket for $%s using your %s."):format(price, payType), "success")
            TriggerClientEvent("M-Westy_Fly:client:travel", src, airportId)
        else
            Notify(src, "You do not have enough money for this ticket.", "error")
        end

    elseif Config.Framework == "esx" and ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return end

        local accountName = (payType == "cash") and "money" or "bank"
        local balance = xPlayer.getAccount(accountName).money
        if balance and balance >= price then
            xPlayer.removeAccountMoney(accountName, price)
            Notify(src, ("You purchased a ticket for $%s using your %s."):format(price, payType == "cash" and "cash" or "bank"))
            TriggerClientEvent("M-Westy_Fly:client:travel", src, airportId)
        else
            Notify(src, "You do not have enough money for this ticket.")
        end
    end
end)

-- Refund Event if Canceled
RegisterNetEvent("M-Westy_Fly:server:refund", function(airportId)
    local src = source
    local airport = GetAirportData(airportId)
    if not airport then return end

    local price = airport.price
    if Config.Framework == "standalone" or price <= 0 then return end

    if Config.Framework == "qb" and QBCore then
        local Player = QBCore.Functions.GetPlayer(src)
        if not Player then return end
        Player.Functions.AddMoney("cash", price, "airport-ticket-refund")
        Notify(src, ("Ticket purchase cancelled. You were refunded $%s cash."):format(price), "success")

    elseif Config.Framework == "qbox" then
        local Player = exports.qbx_core:GetPlayer(src)
        if not Player then return end
        Player.Functions.AddMoney("cash", price, "airport-ticket-refund")
        Notify(src, ("Ticket purchase cancelled. You were refunded $%s cash."):format(price), "success")

    elseif Config.Framework == "esx" and ESX then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return end
        xPlayer.addAccountMoney("money", price)
        Notify(src, ("Ticket purchase cancelled. You were refunded $%s cash."):format(price))
    end
end)
