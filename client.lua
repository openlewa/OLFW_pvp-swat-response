local lastSpawnAt = 0
local crew = {}

local function clearCrew()
    for i = 1, #crew do
        if DoesEntityExist(crew[i]) then
            DeleteEntity(crew[i])
        end
    end
    crew = {}
end

local function spawnSwat()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local vehicleModel = joaat('fbi2')
    local pedModel = joaat('s_m_y_swat_01')
    RequestModel(vehicleModel)
    RequestModel(pedModel)
    local timeout = GetGameTimer() + 4000
    while (not HasModelLoaded(vehicleModel) or not HasModelLoaded(pedModel)) and GetGameTimer() < timeout do
        Wait(0)
    end
    if not HasModelLoaded(vehicleModel) or not HasModelLoaded(pedModel) then
        return
    end

    clearCrew()
    local spawn = coords + vec3(40.0, 40.0, 0.0)
    local vehicle = CreateVehicle(vehicleModel, spawn.x, spawn.y, spawn.z, 0.0, true, true)
    SetVehicleSiren(vehicle, true)
    crew[#crew + 1] = vehicle
    local seats = { -1, 0, 1, 2 }
    for i = 1, #seats do
        local officer = CreatePedInsideVehicle(vehicle, 6, pedModel, seats[i], true, true)
        GiveWeaponToPed(officer, `WEAPON_CARBINERIFLE`, 200, false, true)
        if seats[i] == -1 then
            TaskVehicleChase(officer, playerPed)
        else
            TaskCombatPed(officer, playerPed, 0, 16)
        end
        crew[#crew + 1] = officer
    end
    SetModelAsNoLongerNeeded(vehicleModel)
    SetModelAsNoLongerNeeded(pedModel)
end

CreateThread(function()
    while true do
        if GetPlayerWantedLevel(PlayerId()) >= 4 then
            local now = GetGameTimer()
            if now - lastSpawnAt >= 60000 then
                lastSpawnAt = now
                spawnSwat()
            end
            Wait(1000)
        else
            if #crew > 0 then
                clearCrew()
            end
            Wait(1500)
        end
    end
end)
