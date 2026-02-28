local QBCore = exports['qb-core']:GetCoreObject()

local function DebugPrint(message)
    if Config.debug then
        print(message)
    end
end

print('[PC-PEDMENU] Server script loaded')

-- Check if player is admin
local function IsPlayerAdmin(source)
    DebugPrint('[PC-PEDMENU DEBUG] Checking permissions for source: ' .. source)

    local identifiers = GetPlayerIdentifiers(source)
    DebugPrint('[PC-PEDMENU DEBUG] Identifiers: ' .. json.encode(identifiers))

    local aceCommandAll = IsPlayerAceAllowed(source, 'command')
    local acePedmenu = IsPlayerAceAllowed(source, 'command.pedmenu')
    DebugPrint('[PC-PEDMENU DEBUG] ACE command: ' .. tostring(aceCommandAll))
    DebugPrint('[PC-PEDMENU DEBUG] ACE command.pedmenu: ' .. tostring(acePedmenu))

    if aceCommandAll or acePedmenu then
        DebugPrint('[PC-PEDMENU DEBUG] Permission granted via ACE')
        return true
    end

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then 
            DebugPrint('[PC-PEDMENU DEBUG] Player not found!')
        return false 
    end
    
        DebugPrint('[PC-PEDMENU DEBUG] Player found: ' .. Player.PlayerData.citizenid)
    DebugPrint('[PC-PEDMENU DEBUG] PlayerData.permission: ' .. tostring(Player.PlayerData.permission))
        DebugPrint('[PC-PEDMENU DEBUG] Groups to check: ' .. json.encode(Config.AdminGroups))
    
        -- Method 1: Check Player.PlayerData.permission directly
    if Player.PlayerData.permission then
            DebugPrint('[PC-PEDMENU DEBUG] Permission found in PlayerData: ' .. Player.PlayerData.permission)
        for _, group in ipairs(Config.AdminGroups) do
            if Player.PlayerData.permission == group then
                    DebugPrint('[PC-PEDMENU DEBUG] Permission granted via PlayerData! Group: ' .. group)
                return true
            end
        end
    end
    
        -- Method 2: Check using QBCore.Functions.HasPermission
    for _, group in ipairs(Config.AdminGroups) do
            DebugPrint('[PC-PEDMENU DEBUG] Checking group with HasPermission: ' .. group)
        local hasPerm = QBCore.Functions.HasPermission(source, group)
            DebugPrint('[PC-PEDMENU DEBUG] HasPermission result for ' .. group .. ': ' .. tostring(hasPerm))
        if hasPerm then
                DebugPrint('[PC-PEDMENU DEBUG] Permission granted for group: ' .. group)
            return true
        end
    end
    
        DebugPrint('[PC-PEDMENU DEBUG] No permission found')
    return false
end

    -- Event to open menu (with admin check)
RegisterNetEvent('pc-pedmenu:server:checkPermission', function()
    local src = source
        DebugPrint('[PC-PEDMENU DEBUG] Event checkPermission received from source: ' .. src)
    
    if IsPlayerAdmin(src) then
            DebugPrint('[PC-PEDMENU DEBUG] Permission OK - Opening menu')
        TriggerClientEvent('pc-pedmenu:client:open', src)
    else
            DebugPrint('[PC-PEDMENU DEBUG] Permission DENIED')
            TriggerClientEvent('QBCore:Notify', src, 'You do not have permission to use this command', 'error')
    end
end)
