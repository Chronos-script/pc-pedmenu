local QBCore = exports['qb-core']:GetCoreObject()
local currentPage = 1
local pedsPerPage = 50
local searchText = ""

local function DebugPrint(message)
    if Config.debug then
        print(message)
    end
end

print('[PC-PEDMENU] Client script loaded')

-- Filter peds based on search text
local function FilterPeds()
    if searchText == "" then
        return Config.Peds
    end
    
    local filtered = {}
    for _, ped in ipairs(Config.Peds) do
        if string.find(string.lower(ped), string.lower(searchText)) then
            table.insert(filtered, ped)
        end
    end
    return filtered
end

-- Change player ped
local function ChangePed(pedModel)
    local playerPed = PlayerPedId()
    local model = GetHashKey(pedModel)
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end
    
    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)
    
    QBCore.Functions.Notify('Ped changed: ' .. pedModel, 'success')
end

-- Reset player ped
local function ResetPed()
    ExecuteCommand('reloadskin')
end

-- Open main menu
local function OpenPedMenu()
    DebugPrint('[PC-PEDMENU DEBUG] Opening menu')
    local filteredPeds = FilterPeds()
    local totalPages = math.ceil(#filteredPeds / pedsPerPage)
    currentPage = math.min(currentPage, math.max(1, totalPages))
    
    local startIndex = (currentPage - 1) * pedsPerPage + 1
    local endIndex = math.min(startIndex + pedsPerPage - 1, #filteredPeds)
    
    local menu = {
        {
            header = "🎭 Admin Ped Menu",
            txt = "Page " .. currentPage .. "/" .. totalPages .. " | Total: " .. #filteredPeds .. " peds",
            isMenuHeader = true
        },
        {
            header = "🔍 Search",
            txt = searchText ~= "" and "Search: " .. searchText or "Click to search",
            params = {
                event = "pc-pedmenu:client:search"
            }
        },
        {
            header = "🔄 Reset Ped",
            txt = "Return to your default appearance",
            params = {
                event = "pc-pedmenu:client:resetped"
            }
        }
    }
    
    -- Add peds for current page
    for i = startIndex, endIndex do
        local ped = filteredPeds[i]
        table.insert(menu, {
            header = ped,
            txt = "Click to apply this ped",
            params = {
                event = "pc-pedmenu:client:changeped",
                args = {
                    ped = ped
                }
            }
        })
    end
    
    -- Navigation
    if currentPage > 1 then
        table.insert(menu, {
            header = "⬅️ Previous Page",
            txt = "Page " .. (currentPage - 1),
            params = {
                event = "pc-pedmenu:client:previouspage"
            }
        })
    end
    
    if currentPage < totalPages then
        table.insert(menu, {
            header = "➡️ Next Page",
            txt = "Page " .. (currentPage + 1),
            params = {
                event = "pc-pedmenu:client:nextpage"
            }
        })
    end
    
    table.insert(menu, {
        header = "❌ Close",
        params = {
            event = "qb-menu:client:closeMenu"
        }
    })
    
    exports['qb-menu']:openMenu(menu)
end

-- Events
RegisterNetEvent('pc-pedmenu:client:open', function()
    DebugPrint('[PC-PEDMENU DEBUG] Event client:open received')
    OpenPedMenu()
end)

RegisterNetEvent('pc-pedmenu:client:changeped', function(data)
    ChangePed(data.ped)
    OpenPedMenu()
end)

RegisterNetEvent('pc-pedmenu:client:resetped', function()
    ResetPed()
    OpenPedMenu()
end)

RegisterNetEvent('pc-pedmenu:client:search', function()
    local input = exports['qb-input']:ShowInput({
        header = "Search a Ped",
        submitText = "Search",
        inputs = {
            {
                type = 'text',
                isRequired = false,
                name = 'search',
                text = 'Ped name...'
            }
        }
    })
    
    if input then
        searchText = input.search or ""
        currentPage = 1
        OpenPedMenu()
    end
end)

RegisterNetEvent('pc-pedmenu:client:nextpage', function()
    currentPage = currentPage + 1
    OpenPedMenu()
end)

RegisterNetEvent('pc-pedmenu:client:previouspage', function()
    currentPage = currentPage - 1
    OpenPedMenu()
end)

-- Command to open menu (with server-side admin check)
RegisterCommand(Config.CommandName, function()
    DebugPrint('[PC-PEDMENU DEBUG] Command /' .. Config.CommandName .. ' executed')
    DebugPrint('[PC-PEDMENU DEBUG] Sending event to server')
    TriggerServerEvent('pc-pedmenu:server:checkPermission')
end, false)

-- Optional keybind
RegisterKeyMapping(Config.CommandName, 'Open Admin Ped Menu', 'keyboard', '')
